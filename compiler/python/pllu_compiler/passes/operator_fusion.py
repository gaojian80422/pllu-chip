"""PlluHigh IR 算子融合 Pass

在 lowering 之前执行，识别相邻算子对并注入融合标记注释。
当前实现采用文本级变换（不依赖 C++ MLIR pass infrastructure），
lowering pass 跳过注释行，所以融合标记对下游透明且无副作用。

融合规则（共 4 条，来源 hardware_spec.md §5.2）：
  规则1: GEMM + Activation       → gemm 行保留，activation 替换为融合注释
  规则2: LayerNorm/RMSNorm + GEMM → 两行之间插入 norm_gemm 融合注释
  规则3: Elementwise Add + RMSNorm/LayerNorm → 两行之间插入 residual_norm 注释
  规则4: Softmax                  → 行尾追加原子序列注释

输出 IR 仍是合法 PlluHigh IR（注释行被 lowering 忽略），
融合统计通过返回值的头部注释行携带（不影响解析）。

参考: hardware_spec.md §5.2, §4.5
"""

import re
from typing import Optional


# ============================================================
# 常量：op 类别集合
# ============================================================

# 可参与融合的 norm op 名称
_NORM_OPS = {"pllu_high.rms_norm", "pllu_high.layer_norm"}

# 激活函数 op
_ACTIVATION_OPS = {"pllu_high.activation"}

# elementwise op（规则3中需要是 add 类型）
_ELEMENTWISE_OPS = {"pllu_high.elementwise"}


# ============================================================
# 内部工具函数
# ============================================================

def _parse_op_name(line: str) -> Optional[str]:
    """从一行文本中提取 pllu_high.<op> 名称，忽略注释行和空行。

    返回完整 op 名（如 "pllu_high.gemm"）或 None。
    注意：仅解析 pllu_high 前缀的指令行，注释行返回 None。
    """
    # 先判断是否是注释行（以 // 开头，忽略空白）
    stripped = line.strip()
    if not stripped or stripped.startswith('//'):
        return None

    # 去掉行内注释后提取 op 名
    clean = re.sub(r'//.*$', '', line).strip()
    m = re.match(r'^(pllu_high\.\w+)', clean)
    return m.group(1) if m else None


def _is_elementwise_add(line: str) -> bool:
    """判断一行是否是 elementwise "add" 指令。"""
    clean = re.sub(r'//.*$', '', line).strip()
    return bool(re.match(r'^pllu_high\.elementwise\s+"add"', clean))


def _extract_activation_name(line: str) -> Optional[str]:
    """从 activation 行提取激活函数名称（如 "silu"）。"""
    clean = re.sub(r'//.*$', '', line).strip()
    m = re.match(r'^pllu_high\.activation\s+"(\w+)"', clean)
    return m.group(1) if m else None


def _split_func_body(high_ir: str) -> tuple[str, list[str], str]:
    """将 IR 文本拆分为函数头、body 行列表、函数尾。

    返回 (func_header, body_lines, func_footer)
    body_lines 包含所有行（含空行和注释行），保留原始格式。
    若找不到 func，返回 ("", [high_ir], "")。
    """
    # 找到 func.func @name() {
    func_m = re.search(r'(func\.func\s+@\w+\s*\(\s*\)\s*\{)', high_ir)
    if not func_m:
        return ("", [high_ir], "")

    func_header = func_m.group(1)
    # header 前的内容（如 module { 等）
    before_func = high_ir[:func_m.start()]
    # func { 之后的内容
    after_open = high_ir[func_m.end():]

    # 用括号平衡找到对应的 }
    depth = 1
    pos = 0
    while pos < len(after_open) and depth > 0:
        if after_open[pos] == '{':
            depth += 1
        elif after_open[pos] == '}':
            depth -= 1
        pos += 1

    func_body = after_open[:pos - 1]  # 不含末尾的 }
    after_func = after_open[pos - 1:]  # 从 } 开始

    # body 按行拆分，保留空行以维持格式
    body_lines = func_body.split('\n')

    # 构造 header（含 before_func 和函数签名）
    full_header = before_func + func_header
    return (full_header, body_lines, after_func)


def _rebuild_ir(header: str, body_lines: list[str], footer: str) -> str:
    """将拆分后的 IR 重新组装为文本。"""
    body_text = '\n'.join(body_lines)
    return header + body_text + footer


# ============================================================
# 融合规则应用函数
# ============================================================

def _apply_fusion_rules(body_lines: list[str]) -> tuple[list[str], dict[str, int]]:
    """对 body 行列表应用全部 4 条融合规则，返回 (新行列表, 融合统计)。

    统计格式：{'gemm_act': n, 'norm_gemm': n, 'residual_norm': n, 'softmax_atomic': n}
    算法：单遍扫描，使用滑动窗口匹配相邻 op 对。
    """
    stats = {
        'gemm_act': 0,
        'norm_gemm': 0,
        'residual_norm': 0,
        'softmax_atomic': 0,
    }

    # 提取所有有效 op 行的索引（跳过空行、注释行）
    # 格式：[(行索引, op名)] — 用于窗口匹配
    op_indices = []
    for i, line in enumerate(body_lines):
        op_name = _parse_op_name(line)
        if op_name is not None:
            op_indices.append((i, op_name))

    # 记录需要修改/跳过/插入的行
    # modified_lines[i] = 新行内容（替换第 i 行）
    # deleted_lines: set(行索引) — 被融合消除的行
    modified_lines: dict[int, str] = {}
    deleted_lines: set[int] = set()
    # insert_after[i] = 插入在第 i 行后面的注释行列表
    insert_after: dict[int, list[str]] = {}

    # 已被当前窗口消费的 op 行索引（避免重复融合）
    consumed: set[int] = set()

    # 遍历相邻 op 对
    for pair_idx in range(len(op_indices) - 1):
        i_idx, i_op = op_indices[pair_idx]
        j_idx, j_op = op_indices[pair_idx + 1]

        if i_idx in consumed or j_idx in consumed:
            continue

        # ---- 规则1: GEMM + Activation → fused_gemm_act ----
        if i_op == "pllu_high.gemm" and j_op in _ACTIVATION_OPS:
            act_name = _extract_activation_name(body_lines[j_idx])
            act_label = act_name if act_name else "unknown"
            # gemm 行尾追加融合注释
            gemm_line = body_lines[i_idx].rstrip()
            modified_lines[i_idx] = gemm_line + f"  // fused: {act_label}"
            # activation 行替换为注释（lowering 跳过注释行）
            indent = re.match(r'^(\s*)', body_lines[j_idx]).group(1)
            modified_lines[j_idx] = (
                f'{indent}// fused: activation "{act_label}" into previous gemm'
            )
            consumed.add(j_idx)
            stats['gemm_act'] += 1

        # ---- 规则2: Norm + GEMM → fused_norm_gemm ----
        elif i_op in _NORM_OPS and j_op == "pllu_high.gemm":
            # 在两条指令之间插入融合注释（插在 norm 行之后）
            indent = re.match(r'^(\s*)', body_lines[j_idx]).group(1)
            comment = f'{indent}// fused: norm_gemm (skip intermediate DMA)'
            insert_after.setdefault(i_idx, []).append(comment)
            stats['norm_gemm'] += 1

        # ---- 规则3: Elementwise Add + Norm → fused_residual_norm ----
        elif (i_op in _ELEMENTWISE_OPS
              and _is_elementwise_add(body_lines[i_idx])
              and j_op in _NORM_OPS):
            indent = re.match(r'^(\s*)', body_lines[j_idx]).group(1)
            comment = f'{indent}// fused: residual_norm (elementwise_add + norm)'
            insert_after.setdefault(i_idx, []).append(comment)
            stats['residual_norm'] += 1

    # ---- 规则4: Softmax → 原子序列标记 ----
    for i_idx, i_op in op_indices:
        if i_op == "pllu_high.softmax":
            line = body_lines[i_idx].rstrip()
            # 避免重复添加
            if '// atomic:' not in line:
                modified_lines[i_idx] = (
                    line + '  // atomic: reduce_max+exp+reduce_sum+reciprocal+mul'
                )
                stats['softmax_atomic'] += 1

    # 重建行列表（按顺序应用插入和修改）
    result_lines = []
    for i, line in enumerate(body_lines):
        # 应用行修改
        actual_line = modified_lines.get(i, line)
        result_lines.append(actual_line)
        # 在该行之后插入注释行
        for extra in insert_after.get(i, []):
            result_lines.append(extra)

    return result_lines, stats


# ============================================================
# 主入口函数
# ============================================================

def fuse_operators(high_ir: str) -> str:
    """对 PlluHigh IR 应用算子融合优化，返回融合后的 IR 文本。

    融合规则（4条）：
      1. GEMM + Activation → 激活行替换为注释，gemm 行追加融合标记
      2. Norm + GEMM       → 两行间插入 norm_gemm 融合注释
      3. ElementwiseAdd + Norm → 两行间插入 residual_norm 融合注释
      4. Softmax           → 追加原子序列注释（标记 lowering 不可拆分）

    Args:
        high_ir: 包含 pllu_high.* ops 的 MLIR 函数文本

    Returns:
        融合优化后的 IR 文本（仍为合法 PlluHigh IR，注释行被 lowering 跳过）

    融合统计嵌入在返回 IR 的头部注释中（格式: // fusion: ...）。
    """
    # 拆分 func 结构
    header, body_lines, footer = _split_func_body(high_ir)

    # 若无法识别 func 结构，直接返回原 IR
    if not header:
        return high_ir

    # 应用融合规则
    fused_lines, stats = _apply_fusion_rules(body_lines)

    # 计算总融合次数
    total_fused = sum(stats.values())

    # 在 footer 前（函数体末尾）插入融合统计注释
    # 找到最后一条有内容的行，在其后插入统计
    # 实际上统计行追加到 footer 起始位置（即 } 之前）
    # 做法：在 fused_lines 末尾、return 行之前追加统计注释
    # 更简单：直接拼接到 header 与函数签名之间的一行注释

    # 构造融合统计注释（放在函数体第一行缩进位置）
    # 找出 body 中的缩进风格
    indent = "    "
    for line in fused_lines:
        m = re.match(r'^(\s+)\S', line)
        if m:
            indent = m.group(1)
            break

    stats_comment = (
        f'{indent}// fusion stats: gemm_act={stats["gemm_act"]}, '
        f'norm_gemm={stats["norm_gemm"]}, '
        f'residual_norm={stats["residual_norm"]}, '
        f'softmax_atomic={stats["softmax_atomic"]}, '
        f'total={total_fused}'
    )

    # 找到 body 中第一个非空行的位置，在其前插入统计注释
    first_nonempty = 0
    for i, line in enumerate(fused_lines):
        if line.strip():
            first_nonempty = i
            break
    fused_lines.insert(first_nonempty, stats_comment)

    # 重建 IR
    result = _rebuild_ir(header, fused_lines, footer)
    return result


# ============================================================
# 便捷函数：获取融合统计数字
# ============================================================

def count_fusions(high_ir: str) -> dict[str, int]:
    """对给定 IR 执行融合分析，仅返回统计字典（不修改 IR）。

    用于测试和调试场景，避免重复解析。
    """
    _, body_lines, _ = _split_func_body(high_ir)
    _, stats = _apply_fusion_rules(body_lines)
    return stats


# ============================================================
# Module 版算子融合
# ============================================================

def fuse_operators_module(module):
    """Module 版算子融合 — 当前直接返回（融合标记在 Module 中暂不表示）

    文本版通过注释行注入融合标记，但 lowering_module 不消费这些标记
    （它逐个遍历 PlluHigh op 并 1:1 映射为 PlluLow ops）。
    后续可通过 op 属性实现真正的融合优化。

    Args:
        module: 包含 pllu_high.* ops 的 MLIR Module

    Returns:
        原 Module（未修改）
    """
    return module
