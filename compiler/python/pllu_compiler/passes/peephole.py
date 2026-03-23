"""PlluLow IR Peephole 优化 Pass

在 IR 文本层面做局部窗口优化，减少冗余指令。
Phase 3 务实实现——直接操作文本行，不依赖 C++ MLIR pass infrastructure。

优化规则（共 6 条）：
  规则1: 重复 load_imm 消除 → move
  规则2: 冗余 mac_config 消除
  规则3: 双 swap_buffer 消除（连续两次=无操作）
  规则4: vec_op ADD(x, R0) 标记（数据拷贝识别，暂不删除）
  规则5: MUL by 2^n → SHL 强度削减
  规则6: 常量折叠（add_r/sub_r/mul_r 两操作数均为已知常量）

参考: hardware_spec.md §5.7b (PlluLow 指令编码)
"""

import re
import math
from typing import Optional

# ============================================================
# 指令解析工具
# ============================================================

# 匹配一行 pllu_low 指令，捕获：(缩进, op名, 参数字符串)
_INST_RE = re.compile(
    r'^(\s*)(pllu_low\.(\w+))\s*(.*?)\s*(?://.*)?$'
)


def _parse_inst(line: str) -> Optional[dict]:
    """解析单行 pllu_low 指令，返回结构化字典或 None（非指令行）。

    返回格式：
      {
        "indent": str,     # 前置空白（保留原始缩进）
        "op": str,         # 完整 op 名（如 "pllu_low.load_imm"）
        "mnemonic": str,   # 助记符（如 "load_imm"）
        "args": list[int], # 参数列表（已解析为整数）
        "raw": str,        # 原始行（含注释）
        "comment": str,    # 行尾注释（不含 //），无则 ""
      }
    或 None（空行/非 pllu_low 行/return/func 声明等）
    """
    # 先剥离行尾注释，保留注释内容
    comment_m = re.search(r'//(.*)$', line)
    comment = comment_m.group(1).strip() if comment_m else ""
    clean_line = re.sub(r'//.*$', '', line).strip()

    if not clean_line or not clean_line.startswith('pllu_low.'):
        return None

    m = re.match(r'^(pllu_low\.(\w+))\s*(.*?)\s*$', clean_line)
    if not m:
        return None

    op = m.group(1)
    mnemonic = m.group(2)
    args_str = m.group(3).strip()

    # 解析参数（逗号或空格分隔的整数）
    args = []
    if args_str:
        for tok in re.split(r'[\s,]+', args_str):
            tok = tok.strip()
            if tok:
                try:
                    args.append(int(tok))
                except ValueError:
                    # 非整数参数（如字符串参数），原样保留为字符串
                    args.append(tok)

    # 原始行的前置缩进
    indent_m = re.match(r'^(\s*)', line)
    indent = indent_m.group(1) if indent_m else "    "

    return {
        "indent": indent,
        "op": op,
        "mnemonic": mnemonic,
        "args": args,
        "raw": line,
        "comment": comment,
    }


def _fmt_inst(indent: str, mnemonic: str, args: list, comment: str = "") -> str:
    """将解析后的指令重新格式化为字符串。"""
    args_parts = []
    for a in args:
        args_parts.append(str(a))
    args_str = ", ".join(args_parts)
    base = f"{indent}pllu_low.{mnemonic}"
    if args_str:
        base = f"{base} {args_str}"
    if comment:
        base = f"{base}  // {comment}"
    return base


def _is_power_of_two(n: int) -> bool:
    """检查 n 是否为 2 的正整数幂（n >= 2）。"""
    return isinstance(n, int) and n >= 2 and (n & (n - 1)) == 0


def _log2(n: int) -> int:
    """返回 log2(n)，仅在 _is_power_of_two(n)==True 时调用。"""
    return int(math.log2(n))


# ============================================================
# IR 结构解析 / 重组
# ============================================================

def _split_ir(low_ir: str):
    """将 PlluLow IR 文本拆分为：(前缀行列表, 指令行列表, 后缀行列表)。

    前缀：func.func @name() { 之前及该行本身
    指令：func body 内部各行（含 return）
    后缀：最后的 } 及其后内容
    """
    lines = low_ir.splitlines()
    # 找 func.func @xxx() { 所在行
    func_start = None
    for i, line in enumerate(lines):
        if re.search(r'func\.func\s+@\w+\s*\(\s*\)\s*\{', line):
            func_start = i
            break

    if func_start is None:
        # 无 func 结构，全部作为指令行处理
        return [], lines, []

    # 找对应的 } 结束（括号平衡）
    depth = 0
    func_end = None
    for i in range(func_start, len(lines)):
        for ch in lines[i]:
            if ch == '{':
                depth += 1
            elif ch == '}':
                depth -= 1
        if depth == 0:
            func_end = i
            break

    if func_end is None:
        func_end = len(lines) - 1

    prefix = lines[:func_start + 1]   # 含 func.func @...() { 行
    body = lines[func_start + 1:func_end]  # func body
    suffix = lines[func_end:]          # } 及之后

    return prefix, body, suffix


def _reassemble_ir(prefix: list, body: list, suffix: list) -> str:
    """将拆分的行重新拼合为 IR 文本。"""
    all_lines = prefix + body + suffix
    return "\n".join(all_lines)


# ============================================================
# 规则实现
# ============================================================

def _apply_rule1_duplicate_load_imm(body: list) -> tuple:
    """规则1: 重复 load_imm 消除。

    如果后一条 load_imm 的立即数值与前面某条 load_imm 相同，
    且那个目标寄存器在中间未被修改，则替换为 move。

    示例：
      load_imm 3, 42
      load_imm 5, 42   →  move 5, 3
    """
    # 寄存器常量表：reg_id → (imm_value, line_index)
    # 当某寄存器被任何写指令修改时，从表中移除
    known_imm: dict = {}  # reg -> (value, source_reg)
    # 这里 source_reg 存的是"哪个寄存器保存了这个值"

    # 写寄存器的 op 集合（目标操作数为第一个参数的 ops）
    WRITE_OPS = {
        "load_imm", "move", "add_r", "sub_r", "mul_r", "shl_r",
        "vec_op", "reduce_op", "lut_exec", "pq_pop",
        "and_r", "or_r", "xor_r",
    }

    changed = False
    result = []

    # 追踪每个寄存器当前持有的常量值：reg -> imm_value
    reg_const: dict = {}
    # 追踪每个常量值最近一次由哪个 load_imm 存入了哪个寄存器
    # imm_value -> reg（只保留最后一次，且该 reg 值未被修改）
    imm_to_reg: dict = {}

    for line in body:
        inst = _parse_inst(line)
        if inst is None:
            result.append(line)
            continue

        mnemonic = inst["mnemonic"]
        args = inst["args"]

        if mnemonic == "load_imm" and len(args) >= 2:
            dst_reg = args[0]
            imm_val = args[1]
            if not isinstance(imm_val, int):
                result.append(line)
                continue

            # 检查该 imm 值是否已由某寄存器保存
            if imm_val in imm_to_reg:
                src_reg = imm_to_reg[imm_val]
                # 替换为 move
                new_line = _fmt_inst(
                    inst["indent"], "move", [dst_reg, src_reg],
                    comment=f"peephole: dup load_imm {imm_val}"
                )
                result.append(new_line)
                changed = True
                # 更新常量追踪（move 后 dst_reg 也有该值）
                reg_const[dst_reg] = imm_val
                # 注意：imm_to_reg 中保留 src_reg，不更新为 dst_reg
                # （保留最早的来源，避免链式 move）
            else:
                result.append(line)
                # 记录该寄存器持有的常量值
                reg_const[dst_reg] = imm_val
                imm_to_reg[imm_val] = dst_reg

        elif mnemonic in WRITE_OPS and args:
            dst_reg = args[0]
            # 该寄存器被覆写，清除其常量记录
            old_val = reg_const.pop(dst_reg, None)
            if old_val is not None:
                # 如果 imm_to_reg 中该 imm 值对应的就是 dst_reg，也清除
                if imm_to_reg.get(old_val) == dst_reg:
                    del imm_to_reg[old_val]
            result.append(line)
        else:
            result.append(line)

    return result, changed


def _apply_rule2_redundant_mac_config(body: list) -> tuple:
    """规则2: 冗余 mac_config 消除。

    跟踪最后的 mac_config 值，如果新值相同则删除该行。

    示例：
      mac_config 2
      ... (无 mac_config)
      mac_config 2   →  删除第二条
    """
    last_mac_cfg: Optional[int] = None
    changed = False
    result = []

    for line in body:
        inst = _parse_inst(line)
        if inst is None:
            result.append(line)
            continue

        if inst["mnemonic"] == "mac_config" and inst["args"]:
            cfg_val = inst["args"][0]
            if isinstance(cfg_val, int) and cfg_val == last_mac_cfg:
                # 冗余 mac_config，删除
                changed = True
                # 插入注释行替代（便于调试），但保持行数稳定
                # 实际实现：跳过该行（不加入 result）
                continue
            else:
                last_mac_cfg = cfg_val
                result.append(line)
        else:
            result.append(line)

    return result, changed


def _apply_rule3_double_swap_buffer(body: list) -> tuple:
    """规则3: 双 swap_buffer 消除。

    连续两条 swap_buffer = 无操作，两条都删除。
    使用滑动窗口：找到连续的 swap_buffer 对后同时删除。

    示例：
      swap_buffer
      swap_buffer   →  (两条都删除)
    """
    changed = False
    result = []
    i = 0

    while i < len(body):
        line = body[i]
        inst = _parse_inst(line)

        if inst and inst["mnemonic"] == "swap_buffer":
            # 向后找下一条非空的 pllu_low 指令
            j = i + 1
            while j < len(body):
                next_inst = _parse_inst(body[j])
                if next_inst is not None:
                    break
                j += 1

            if j < len(body):
                next_inst = _parse_inst(body[j])
                if next_inst and next_inst["mnemonic"] == "swap_buffer":
                    # 找到连续 swap_buffer 对，跳过两条（连同中间的空行/注释行）
                    # 实际：跳过 i 到 j（含）的行
                    # 但中间可能有注释等非指令行需要保留
                    # 策略：仅删除两条 swap_buffer 指令行，保留中间非指令行
                    changed = True
                    # 跳过 line i（第一条 swap_buffer）
                    # 输出 i+1 到 j-1 的中间行（若有注释等）
                    for k in range(i + 1, j):
                        result.append(body[k])
                    # 跳过 j（第二条 swap_buffer）
                    i = j + 1
                    continue

        result.append(line)
        i += 1

    return result, changed


def _apply_rule4_vec_add_zero(body: list) -> tuple:
    """规则4: vec_op ADD(x, R0) 识别并标记。

    R0=零寄存器。若 vec_op 的 src2=0 且 op=ADD(0)，
    这实际是拷贝操作。Phase 3 先添加注释标记，不删除指令。

    示例：
      vec_op 5, 3, 0, 0   →  保留，添加注释 // copy: R5 = R3
    """
    changed = False
    result = []

    for line in body:
        inst = _parse_inst(line)
        if inst is None:
            result.append(line)
            continue

        if inst["mnemonic"] == "vec_op" and len(inst["args"]) >= 4:
            dst, src1, src2, op_code = inst["args"][:4]
            if (isinstance(src2, int) and src2 == 0
                    and isinstance(op_code, int) and op_code == 0
                    and not inst["comment"]):  # 未已标记
                # 添加注释标记
                new_line = _fmt_inst(
                    inst["indent"], "vec_op", [dst, src1, src2, op_code],
                    comment=f"copy: R{dst} = R{src1}"
                )
                result.append(new_line)
                changed = True
                continue

        result.append(line)

    return result, changed


def _apply_rule5_mul_to_shl(body: list) -> tuple:
    """规则5: MUL by 2^n → SHL 强度削减。

    如果 mul_r 的某个源操作数是已知的 2 的幂（通过追踪 load_imm 值），
    替换为 shl_r，移位量为 log2(n)。

    示例：
      load_imm 4, 16
      mul_r 3, 1, 4   →  shl_r 3, 1, 4  (其中 R4 持有 2^4=16，移位量=4)
    注：R4 的 load_imm 若不再被其他指令使用，可由后续 pass 删除（本 pass 保留）。
    """
    # 追踪寄存器持有的常量值（load_imm 来源）
    WRITE_OPS = {
        "load_imm", "move", "add_r", "sub_r", "mul_r", "shl_r",
        "vec_op", "reduce_op", "lut_exec", "pq_pop",
        "and_r", "or_r", "xor_r",
    }

    reg_const: dict = {}  # reg -> int
    changed = False
    result = []

    for line in body:
        inst = _parse_inst(line)
        if inst is None:
            result.append(line)
            continue

        mnemonic = inst["mnemonic"]
        args = inst["args"]

        if mnemonic == "load_imm" and len(args) >= 2:
            dst, imm = args[0], args[1]
            if isinstance(imm, int):
                reg_const[dst] = imm
            result.append(line)

        elif mnemonic == "mul_r" and len(args) >= 3:
            dst, src1, src2 = args[0], args[1], args[2]
            # 检查 src2 是否为 2^n
            src2_val = reg_const.get(src2) if isinstance(src2, int) else None
            src1_val = reg_const.get(src1) if isinstance(src1, int) else None

            replaced = False
            if isinstance(src2_val, int) and _is_power_of_two(src2_val):
                # R{dst} = R{src1} << log2(src2_val)
                shift_amt = _log2(src2_val)
                new_line = _fmt_inst(
                    inst["indent"], "shl_r", [dst, src1, shift_amt],
                    comment=f"peephole: mul R{src2}={src2_val} → shl {shift_amt}"
                )
                result.append(new_line)
                changed = True
                replaced = True
                # mul_r 的目标寄存器不再是已知常量
                reg_const.pop(dst, None)
            elif isinstance(src1_val, int) and _is_power_of_two(src1_val):
                # 交换律：R{dst} = R{src2} << log2(src1_val)
                shift_amt = _log2(src1_val)
                new_line = _fmt_inst(
                    inst["indent"], "shl_r", [dst, src2, shift_amt],
                    comment=f"peephole: mul R{src1}={src1_val} → shl {shift_amt}"
                )
                result.append(new_line)
                changed = True
                replaced = True
                reg_const.pop(dst, None)

            if not replaced:
                result.append(line)
                # mul_r 输出不再是常量
                reg_const.pop(dst, None)

        else:
            # 其他写指令：清除目标寄存器的常量记录
            if mnemonic in WRITE_OPS and args:
                dst = args[0]
                reg_const.pop(dst, None)
            result.append(line)

    return result, changed


def _apply_rule6_constant_fold(body: list) -> tuple:
    """规则6: 常量折叠。

    如果 add_r/sub_r/mul_r 的两个源操作数都是已知常量，
    直接计算结果，替换为 load_imm。

    示例：
      load_imm 3, 10
      load_imm 4, 5
      add_r 5, 3, 4   →  load_imm 5, 15
    注：前两条 load_imm 若 R3/R4 不再被使用，可由后续 pass 删除（本 pass 保留）。
    """
    WRITE_OPS = {
        "load_imm", "move", "add_r", "sub_r", "mul_r", "shl_r",
        "vec_op", "reduce_op", "lut_exec", "pq_pop",
        "and_r", "or_r", "xor_r",
    }
    FOLD_OPS = {"add_r", "sub_r", "mul_r"}

    reg_const: dict = {}  # reg -> int
    changed = False
    result = []

    for line in body:
        inst = _parse_inst(line)
        if inst is None:
            result.append(line)
            continue

        mnemonic = inst["mnemonic"]
        args = inst["args"]

        if mnemonic == "load_imm" and len(args) >= 2:
            dst, imm = args[0], args[1]
            if isinstance(imm, int):
                reg_const[dst] = imm
            result.append(line)

        elif mnemonic in FOLD_OPS and len(args) >= 3:
            dst, src1, src2 = args[0], args[1], args[2]
            val1 = reg_const.get(src1) if isinstance(src1, int) else None
            val2 = reg_const.get(src2) if isinstance(src2, int) else None

            if isinstance(val1, int) and isinstance(val2, int):
                # 两个操作数都是已知常量，可以折叠
                if mnemonic == "add_r":
                    folded = val1 + val2
                elif mnemonic == "sub_r":
                    folded = val1 - val2
                elif mnemonic == "mul_r":
                    folded = val1 * val2
                else:
                    folded = None

                if folded is not None:
                    new_line = _fmt_inst(
                        inst["indent"], "load_imm", [dst, folded],
                        comment=f"peephole: fold {val1} {mnemonic[:-2]} {val2}"
                    )
                    result.append(new_line)
                    changed = True
                    reg_const[dst] = folded
                    continue

            # 无法折叠，原样保留
            result.append(line)
            reg_const.pop(dst, None)

        else:
            # 其他写指令：清除目标寄存器的常量记录
            if mnemonic in WRITE_OPS and args:
                dst = args[0]
                reg_const.pop(dst, None)
            result.append(line)

    return result, changed


# ============================================================
# 主优化函数
# ============================================================

# 所有规则按顺序组成列表（rule_name, apply_fn）
_RULES = [
    ("rule6_constant_fold", _apply_rule6_constant_fold),
    ("rule5_mul_to_shl", _apply_rule5_mul_to_shl),
    ("rule2_redundant_mac_config", _apply_rule2_redundant_mac_config),
    ("rule3_double_swap_buffer", _apply_rule3_double_swap_buffer),
    ("rule1_duplicate_load_imm", _apply_rule1_duplicate_load_imm),
    ("rule4_vec_add_zero", _apply_rule4_vec_add_zero),
]

# 最大迭代轮数（防止无限循环）
_MAX_PASSES = 10


def peephole_optimize(low_ir: str) -> str:
    """对 PlluLow IR 文本执行 Peephole 优化，返回优化后的 IR 文本。

    Args:
        low_ir: 合法的 PlluLow IR 文本（func.func @name() { ... return } 包装）

    Returns:
        优化后的 PlluLow IR 文本。若无可优化内容则原样返回。

    注：采用固定点迭代，直到无变化为止（最多 _MAX_PASSES 轮）。
    规则应用顺序：常量折叠 → 强度削减 → 冗余配置消除 → 双缓冲消除
                → 重复立即数消除 → 数据拷贝标记
    """
    prefix, body, suffix = _split_ir(low_ir)

    for _pass_num in range(_MAX_PASSES):
        any_changed = False

        for _rule_name, apply_fn in _RULES:
            body, changed = apply_fn(body)
            if changed:
                any_changed = True

        if not any_changed:
            break  # 已到固定点，无更多优化可做

    return _reassemble_ir(prefix, body, suffix)
