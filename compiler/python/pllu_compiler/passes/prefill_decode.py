"""PlluHigh IR Prefill/Decode 特化 Pass

将通用 Transformer IR 特化为两个变体：
  - decode 变体 (seq_len=1)：保持原逻辑，函数名加 _decode 后缀
  - prefill 变体 (seq_len=N)：在 attention 相关 ops 前插入 layer_loop 占位，
                              函数名加 _prefill 后缀

背景:
  LLM 推理有两个阶段：
    Prefill: 处理提示词，seq_len = 输入长度（几百到几千 token）
    Decode:  逐 token 生成，seq_len = 1

  两阶段计算模式不同：
    Decode  — 单行向量 GEMM，KV Cache 查表，L1 时隙利用率低
    Prefill — 批量矩阵 GEMM，需遍历 seq_len 个位置，L1 双缓冲高效

实现策略（文本级变换，不依赖 C++ MLIR pass infrastructure）：
  1. 解析函数名和 body
  2. Decode: 重命名函数，原样保留 body
  3. Prefill: 重命名函数，在 softmax 前插入 layer_loop 占位指令（seq_len 运行时由
              RISC-V 从 L1 参数表读取并写入 PLLU 寄存器）

注意：layer_loop 在 lowering 阶段展开为 loop_start + loop_end 对，
实际循环次数由 RISC-V 在每个 batch 开始前通过 MMIO 写入 R3（约定寄存器）。

参考: hardware_spec.md §3.2 (Prefill/Decode 模式), §4.5 (PlluHigh ops)
"""

import re
from typing import Optional


# ============================================================
# 内部工具
# ============================================================

def _extract_func_name(high_ir: str) -> Optional[str]:
    """从 IR 文本中提取 func.func 的函数名。"""
    m = re.search(r'func\.func\s+@(\w+)\s*\(\s*\)', high_ir)
    return m.group(1) if m else None


def _rename_func(high_ir: str, new_name: str) -> str:
    """将 IR 中的 func.func @oldname 替换为 func.func @new_name。

    只替换第一个匹配（一个 IR 文本只含一个顶层函数）。
    """
    return re.sub(
        r'(func\.func\s+@)\w+(\s*\(\s*\))',
        lambda m: m.group(1) + new_name + m.group(2),
        high_ir,
        count=1,
    )


def _find_softmax_line(lines: list[str]) -> int:
    """在 body 行列表中找到第一个 softmax 指令的行索引。

    返回索引，若不存在返回 -1。
    """
    for i, line in enumerate(lines):
        # 去掉注释后检查
        clean = re.sub(r'//.*$', '', line).strip()
        if re.match(r'^pllu_high\.softmax\b', clean):
            return i
    return -1


def _find_attention_line(lines: list[str]) -> int:
    """在 body 行列表中找到第一个 attention 指令的行索引。

    返回索引，若不存在返回 -1。
    """
    for i, line in enumerate(lines):
        clean = re.sub(r'//.*$', '', line).strip()
        if re.match(r'^pllu_high\.attention\b', clean):
            return i
    return -1


def _split_ir_body(high_ir: str) -> tuple[str, list[str], str]:
    """拆分 IR 为 (func_header, body_lines, footer)，与 operator_fusion 同逻辑。"""
    func_m = re.search(r'(func\.func\s+@\w+\s*\(\s*\)\s*\{)', high_ir)
    if not func_m:
        return ("", [high_ir], "")

    func_header = func_m.group(1)
    before_func = high_ir[:func_m.start()]
    after_open = high_ir[func_m.end():]

    depth = 1
    pos = 0
    while pos < len(after_open) and depth > 0:
        if after_open[pos] == '{':
            depth += 1
        elif after_open[pos] == '}':
            depth -= 1
        pos += 1

    func_body = after_open[:pos - 1]
    after_func = after_open[pos - 1:]

    body_lines = func_body.split('\n')
    full_header = before_func + func_header
    return (full_header, body_lines, after_func)


def _rebuild_ir(header: str, body_lines: list[str], footer: str) -> str:
    """重新组装 IR 文本。"""
    return header + '\n'.join(body_lines) + footer


# ============================================================
# 变体生成函数
# ============================================================

def _make_decode_ir(high_ir: str, orig_func_name: str) -> str:
    """生成 decode 变体 IR（seq_len=1）。

    变换：
    - 函数名重命名为 <name>_decode
    - 在函数体头部插入 decode 标记注释
    - 原有 ops 保持不变
    """
    decode_name = f"{orig_func_name}_decode"

    # 重命名函数
    renamed = _rename_func(high_ir, decode_name)

    # 在函数体第一条有效指令前插入 decode 注释
    header, body_lines, footer = _split_ir_body(renamed)

    # 确定缩进
    indent = "    "
    for line in body_lines:
        m = re.match(r'^(\s+)\S', line)
        if m:
            indent = m.group(1)
            break

    # 找到第一个非空行插入注释
    first_nonempty = 0
    for i, line in enumerate(body_lines):
        if line.strip():
            first_nonempty = i
            break

    decode_comment = f'{indent}// decode mode: seq_len=1, single-token inference'
    body_lines.insert(first_nonempty, decode_comment)

    return _rebuild_ir(header, body_lines, footer)


def _make_prefill_ir(high_ir: str, orig_func_name: str) -> str:
    """生成 prefill 变体 IR（seq_len=N）。

    变换：
    - 函数名重命名为 <name>_prefill
    - 在 softmax/attention 指令前插入 layer_loop 占位（seq_len 由 RISC-V 运行时配置）
    - 添加 prefill 模式说明注释
    """
    prefill_name = f"{orig_func_name}_prefill"

    # 重命名函数
    renamed = _rename_func(high_ir, prefill_name)

    # 拆分 body
    header, body_lines, footer = _split_ir_body(renamed)

    # 确定缩进
    indent = "    "
    for line in body_lines:
        m = re.match(r'^(\s+)\S', line)
        if m:
            indent = m.group(1)
            break

    # 在函数体头部插入 prefill 总注释
    first_nonempty = 0
    for i, line in enumerate(body_lines):
        if line.strip():
            first_nonempty = i
            break

    prefill_comment = (
        f'{indent}// prefill mode: seq_len from L1 param table'
        f' (RISC-V writes seq_len to R3 before execution)'
    )
    body_lines.insert(first_nonempty, prefill_comment)

    # 在 softmax 或 attention 前插入 layer_loop 占位指令
    # layer_loop 1 是占位——实际 seq_len 由 RISC-V MMIO 写入 R3 后通过 loop_start 读取
    # 优先在 attention 之前（attention 内含 softmax）；若无 attention，则找 softmax
    insert_before = -1
    for i, line in enumerate(body_lines):
        clean = re.sub(r'//.*$', '', line).strip()
        if re.match(r'^pllu_high\.(attention|softmax)\b', clean):
            insert_before = i
            break

    if insert_before >= 0:
        loop_line = (
            f'{indent}pllu_high.layer_loop 1'
            f'  // prefill: seq_len loop placeholder (runtime: R3=seq_len)'
        )
        body_lines.insert(insert_before, loop_line)

    return _rebuild_ir(header, body_lines, footer)


# ============================================================
# 主入口函数
# ============================================================

def specialize_prefill_decode(
    high_ir: str,
    mode: str = "both",
) -> dict[str, str]:
    """将 PlluHigh IR 特化为 Prefill 和/或 Decode 变体。

    Args:
        high_ir: 包含 pllu_high.* ops 的 MLIR 函数文本
        mode:    特化模式，取值之一：
                   "decode"  — 仅返回 decode 变体
                   "prefill" — 仅返回 prefill 变体
                   "both"    — 返回两个变体（默认）

    Returns:
        字典，键为 "decode" 和/或 "prefill"，值为对应的 IR 文本。
        例：{"decode": decode_ir, "prefill": prefill_ir}

    Raises:
        ValueError: mode 参数不合法时抛出

    Notes:
        - Decode 变体：函数名加 _decode 后缀，body 不变（seq_len=1）
        - Prefill 变体：函数名加 _prefill 后缀，在 attention/softmax 前插入
          layer_loop 占位指令，实际 seq_len 由 RISC-V 运行时写入
        - 两个变体都是合法 PlluHigh IR，可直接送入 lower_high_to_low
    """
    valid_modes = {"decode", "prefill", "both"}
    if mode not in valid_modes:
        raise ValueError(
            f"mode 参数不合法: {mode!r}，必须是 {valid_modes} 之一"
        )

    # 提取原始函数名（用于构造变体名）
    orig_name = _extract_func_name(high_ir)
    if orig_name is None:
        # 无法解析函数名，使用默认名
        orig_name = "pllu_main"

    # 去掉已有的 _decode/_prefill 后缀，避免重复特化时名称累积
    base_name = re.sub(r'_(decode|prefill)$', '', orig_name)

    result: dict[str, str] = {}

    if mode in ("decode", "both"):
        result["decode"] = _make_decode_ir(high_ir, base_name)

    if mode in ("prefill", "both"):
        result["prefill"] = _make_prefill_ir(high_ir, base_name)

    return result


# ============================================================
# Module 版 Prefill/Decode 特化
# ============================================================

def specialize_prefill_decode_module(module, mode="decode"):
    """Module 版 Prefill/Decode 特化

    Args:
        module: PlluHigh MLIR Module
        mode: "decode" 或 "prefill"

    Returns:
        特化后的新 MLIR Module

    行为：
      - decode: 克隆 Module，函数名加 _decode 后缀
      - prefill: 克隆 Module，函数名加 _prefill 后缀，
                 在 attention/softmax op 前插入 layer_loop 1 占位
    """
    from mlir.ir import (
        Module as MLIRModule, Location, InsertionPoint,
        IntegerAttr, IntegerType, StringAttr, FunctionType,
        TypeAttr, Operation,
    )

    if mode not in ("decode", "prefill"):
        raise ValueError(
            f"mode 参数不合法: {mode!r}，必须是 'decode' 或 'prefill'"
        )

    ctx = module.context

    # 遍历源 Module 的 func op，提取函数名和所有 ops 的快照
    func_name = "unknown"
    ops_snapshot = []  # list of (op_name, {attr_name: attr_value})
    for func_op in module.body.operations:
        func_name = StringAttr(func_op.attributes["sym_name"]).value
        for op in func_op.regions[0].blocks[0].operations:
            op_name = str(op.name)
            if op_name == "func.return":
                continue
            attrs = {}
            for attr_name in op.attributes:
                attrs[str(attr_name)] = op.attributes[str(attr_name)]
            ops_snapshot.append((op_name, attrs))

    # 去掉已有后缀避免累积
    base_name = re.sub(r'_(decode|prefill)$', '', func_name)
    new_name = f"{base_name}_{mode}"

    # 为 prefill 模式在 attention/softmax 前插入 layer_loop
    new_ops = []
    if mode == "prefill":
        layer_loop_inserted = False
        for op_name, attrs in ops_snapshot:
            if (not layer_loop_inserted
                    and op_name in ("pllu_high.attention", "pllu_high.softmax")):
                i32 = IntegerType.get_signless(32)
                new_ops.append((
                    "pllu_high.layer_loop",
                    {"num_layers": IntegerAttr.get(i32, 1)},
                ))
                layer_loop_inserted = True
            new_ops.append((op_name, attrs))
    else:
        new_ops = list(ops_snapshot)

    # 构建新 Module
    with ctx, Location.unknown():
        new_module = MLIRModule.create()
        func_type = FunctionType.get([], [])
        new_func = Operation.create(
            "func.func",
            attributes={
                "sym_name": StringAttr.get(new_name),
                "function_type": TypeAttr.get(func_type),
            },
            regions=1,
        )
        new_module.body.append(new_func)
        block = new_func.regions[0].blocks.append()
        with InsertionPoint(block):
            for op_name, attrs in new_ops:
                Operation.create(op_name, attributes=dict(attrs))
            Operation.create("func.return")

    return new_module
