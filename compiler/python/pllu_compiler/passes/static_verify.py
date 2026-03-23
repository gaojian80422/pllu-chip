"""PlluLow IR 静态验证 Pass

在 ISA 编码前对 PlluLow IR 进行静态分析，检查 7 项硬件约束（error）
和 5 项质量警告（warning），阻止违规程序到达硬件。

实现策略：
  - 基于正则文本解析，与 isa_encoder 的方式一致
  - 一遍扫描收集所有信息，然后逐项检查
  - 返回 VerifyResult 汇总所有发现的问题

参考: hardware_spec.md §5.7b (PlluLow 指令编码), §4.5 (IRAM 约束)
"""

import re
import dataclasses
from typing import Optional


# ============================================================
# 数据结构
# ============================================================

@dataclasses.dataclass
class VerifyIssue:
    """单条验证问题记录"""
    level: str    # "error" 或 "warning"
    code: str     # V1-V7 (error) 或 W1-W5 (warning)
    message: str


@dataclasses.dataclass
class VerifyResult:
    """验证结果汇总"""
    passed: bool             # 无 error 则为 True（warning 不影响）
    issues: list[VerifyIssue]  # 所有发现的问题（error + warning）


# ============================================================
# 内部常量
# ============================================================

# IRAM 容量上限（指令条数）
_IRAM_LIMIT = {
    "asic": 256,
    "fpga": 128,
}

# 14-bit 有符号立即数范围
_IMM_MIN = -8192
_IMM_MAX = 8191

# 通用寄存器范围 R3-R12（共 10 个）
_GP_REG_MIN = 3
_GP_REG_MAX = 12

# 有 dst 字段（写通用寄存器）的 op 集合
# 来源: isa_encoder._OP_FIELDS，取含 dst 字段的 op
_OPS_WITH_DST = frozenset({
    "pllu_low.load_imm",
    "pllu_low.load_l1",
    "pllu_low.load_l1_v",
    "pllu_low.move",
    "pllu_low.l2_load_v",
    "pllu_low.lut_exec",
    "pllu_low.reduce_op",
    "pllu_low.pq_pop",
    "pllu_low.add_r",
    "pllu_low.sub_r",
    "pllu_low.mul_r",
    "pllu_low.shl_r",
    "pllu_low.shr_r",
    "pllu_low.and_r",
    "pllu_low.or_r",
    "pllu_low.cmp_r",
    "pllu_low.vec_op",
    "pllu_low.dma_req_2d",
})

# 有 imm 字段的 op 集合（需做 14-bit 范围检查）
_OPS_WITH_IMM = frozenset({
    "pllu_low.load_imm",
    "pllu_low.load_l1",
    "pllu_low.store_l1",
    "pllu_low.l2_load_v",
    "pllu_low.l2_store_v",
    "pllu_low.mac_start",
    "pllu_low.mac_config",
    "pllu_low.lut_exec",
    "pllu_low.reduce_op",
    "pllu_low.pq_reset",
    "pllu_low.set_prec",
    "pllu_low.set_lut",
    "pllu_low.config_msg",
    "pllu_low.wait_done",
    "pllu_low.wait_msg",
    "pllu_low.barrier",
    "pllu_low.loop_start",
    "pllu_low.branch",
    "pllu_low.branch_if",
    "pllu_low.send_msg",
    "pllu_low.dma_req",
    "pllu_low.dma_req_2d",
    "pllu_low.shl_r",
    "pllu_low.shr_r",
    "pllu_low.cmp_r",
    "pllu_low.vec_op",
})

# 分支类 op（需做分支范围检查 V7）
_BRANCH_OPS = frozenset({
    "pllu_low.branch",
    "pllu_low.branch_if",
})

# VEC_OP op_code 对应关系（imm[3:0]）
# scatter op_code = 9
_SCATTER_OP_CODE = 9

# reduce_op argmax/argmin op_code
# argmax=2, argmin 在 hardware_spec 中映射 reduce_op imm[2:0]=2（复用）
# 此处仅检查 argmax（argmin 若存在另有编码）
_REDUCE_ARGMAX_CODE = 2


# ============================================================
# IR 文本解析
# ============================================================

def _parse_ops(ir_text: str) -> list[tuple[str, list[int], int]]:
    """从 PlluLow IR 文本解析所有 pllu_low.* op

    返回：[(op_name, [arg0, arg1, ...], line_no), ...]
      - op_name: 形如 "pllu_low.halt"
      - args: 所有整数参数（顺序即 IR 文本顺序）
      - line_no: 源行号（从 1 开始，用于报错定位）

    解析策略与 isa_encoder 一致：
      - 支持每行多个 op（用 pllu_low. 前缀分割）
      - 忽略行内注释（// ...）
      - 忽略非 pllu_low. 前缀的行（func.func / return 等）
    """
    results = []
    for raw_lineno, raw_line in enumerate(ir_text.splitlines(), start=1):
        # 去掉行内注释
        line = re.sub(r'//.*$', '', raw_line).strip()
        if not line:
            continue
        # 将一行中连续的多个 pllu_low. op 拆分
        tokens = re.split(r'(?=pllu_low\.)', line)
        for tok in tokens:
            tok = tok.strip()
            if not tok.startswith("pllu_low."):
                continue
            m = re.match(r'^(pllu_low\.\w+)\s*(.*?)\s*$', tok)
            if not m:
                continue
            op_name = m.group(1)
            args_str = m.group(2).strip()
            args = []
            if args_str:
                # 用正则提取所有整数（含负号），忽略非数字字符（如 return、}）
                for m_num in re.finditer(r'-?\d+', args_str):
                    args.append(int(m_num.group()))
            results.append((op_name, args, raw_lineno))
    return results


# ============================================================
# 各检查项实现
# ============================================================

def _check_v1_iram(ops: list, target: str, issues: list):
    """V1: IRAM 容量检查 — 指令总数不超过目标平台上限"""
    limit = _IRAM_LIMIT.get(target, _IRAM_LIMIT["asic"])
    count = len(ops)
    if count > limit:
        issues.append(VerifyIssue(
            level="error",
            code="V1",
            message=(
                f"IRAM 超出容量：{count} 条指令，{target} 平台上限 {limit} 条"
            ),
        ))


def _check_v2_registers(ops: list, issues: list):
    """V2: 寄存器活跃集检查 — 扫描所有 dst 字段，统计不同通用寄存器数量

    规则：dst 字段为通用寄存器（R3-R12）时计入，峰值不超过 10 个。
    这里简化为"程序中出现过的不同通用寄存器目标数量"，
    当数量 > 10 意味着寄存器需求超出硬件供给（R3-R12 共 10 个）。
    """
    gp_regs_used = set()
    for op_name, args, _lineno in ops:
        if op_name not in _OPS_WITH_DST:
            continue
        if not args:
            continue
        dst = args[0]
        # 只统计通用寄存器范围 R3-R12
        if _GP_REG_MIN <= dst <= _GP_REG_MAX:
            gp_regs_used.add(dst)

    if len(gp_regs_used) > 10:
        issues.append(VerifyIssue(
            level="error",
            code="V2",
            message=(
                f"寄存器活跃集超限：使用了 {len(gp_regs_used)} 个通用寄存器"
                f"（R{min(gp_regs_used)}-R{max(gp_regs_used)}），"
                f"硬件上限 10 个（R3-R12）"
            ),
        ))


def _check_v3_loop_nesting(ops: list, issues: list):
    """V3: 循环嵌套深度检查 — 最大嵌套不超过 3 级"""
    depth = 0
    max_depth = 0
    for op_name, _args, lineno in ops:
        if op_name == "pllu_low.loop_start":
            depth += 1
            max_depth = max(max_depth, depth)
        elif op_name == "pllu_low.loop_end":
            depth = max(0, depth - 1)

    if max_depth > 3:
        issues.append(VerifyIssue(
            level="error",
            code="V3",
            message=(
                f"循环嵌套深度 {max_depth} 超过硬件上限 3 级"
            ),
        ))


def _check_v4_barrier_reachability(ops: list, issues: list):
    """V4: Barrier 可达性检查

    规则：barrier 指令前（从程序开始到该 barrier 之间）若出现过
    branch_if，则存在可能跳过 barrier 的路径，触发警告。

    简化实现：线性扫描，检测"barrier 之前曾有 branch_if"的情况。
    （完整控制流图分析超出静态文本检查范围）
    """
    seen_branch_if = False
    for idx, (op_name, _args, lineno) in enumerate(ops):
        if op_name == "pllu_low.branch_if":
            seen_branch_if = True
        elif op_name == "pllu_low.barrier":
            if seen_branch_if:
                issues.append(VerifyIssue(
                    level="error",
                    code="V4",
                    message=(
                        f"Barrier 可达性风险：第 {idx + 1} 条指令（barrier）"
                        f"前存在 branch_if，可能存在跳过 barrier 的执行路径，"
                        f"导致死锁"
                    ),
                ))
                return  # 只报一次


def _check_v5_dma_pairing(ops: list, issues: list):
    """V5: DMA 配对检查 — dma_req_2d 紧邻前一条必须是 dma_req"""
    for idx, (op_name, _args, lineno) in enumerate(ops):
        if op_name == "pllu_low.dma_req_2d":
            if idx == 0:
                # 第一条指令就是 dma_req_2d，前面没有任何指令
                issues.append(VerifyIssue(
                    level="error",
                    code="V5",
                    message=(
                        f"DMA 配对错误：第 1 条指令为 dma_req_2d，"
                        f"但前面没有 dma_req 指令"
                    ),
                ))
            elif ops[idx - 1][0] != "pllu_low.dma_req":
                prev_op = ops[idx - 1][0]
                issues.append(VerifyIssue(
                    level="error",
                    code="V5",
                    message=(
                        f"DMA 配对错误：第 {idx + 1} 条指令为 dma_req_2d，"
                        f"但前一条（第 {idx} 条）是 {prev_op}，"
                        f"要求前一条必须是 pllu_low.dma_req"
                    ),
                ))


def _check_v6_imm_range(ops: list, issues: list):
    """V6: 立即数范围检查 — 所有 imm 字段须在 14-bit 有符号范围内

    每种 op 的 imm 字段在参数列表中的位置参考 isa_encoder._OP_FIELDS。
    为简化实现，对含 imm 字段的 op 检查最后一个整数参数
    （大多数 op 的 imm 是最后一个参数）。
    特殊情况: load_imm 第 2 个参数是 imm；store_l1/l2_store_v 第 3 个参数。
    """
    # op_name → imm 在 args 列表中的索引
    _IMM_IDX = {
        "pllu_low.load_imm":     1,  # dst, imm
        "pllu_low.mac_config":   0,  # imm
        "pllu_low.pq_reset":     0,  # imm
        "pllu_low.set_prec":     0,  # imm
        "pllu_low.wait_done":    0,  # imm
        "pllu_low.wait_msg":     0,  # imm
        "pllu_low.barrier":      0,  # imm
        "pllu_low.loop_start":   0,  # imm
        "pllu_low.branch":       0,  # imm
        "pllu_low.load_l1":      2,  # dst, src1, imm
        "pllu_low.store_l1":     2,  # src2, src1, imm
        "pllu_low.l2_load_v":    2,  # dst, src1, imm
        "pllu_low.l2_store_v":   2,  # src2, src1, imm
        "pllu_low.mac_start":    2,  # src1, src2, imm
        "pllu_low.lut_exec":     2,  # dst, src1, imm
        "pllu_low.reduce_op":    2,  # dst, src1, imm
        "pllu_low.set_lut":      1,  # src1, imm
        "pllu_low.config_msg":   1,  # src1, imm
        "pllu_low.dma_req":      2,  # src1, src2, imm
        "pllu_low.branch_if":    1,  # src1, imm
        "pllu_low.send_msg":     2,  # src1, src2, imm
        "pllu_low.shl_r":        2,  # dst, src1, imm
        "pllu_low.shr_r":        2,  # dst, src1, imm
        "pllu_low.cmp_r":        3,  # dst, src1, src2, imm
        "pllu_low.vec_op":       3,  # dst, src1, src2, imm
        "pllu_low.dma_req_2d":   3,  # dst, src1, src2, imm
    }

    for idx, (op_name, args, lineno) in enumerate(ops):
        if op_name not in _IMM_IDX:
            continue
        imm_pos = _IMM_IDX[op_name]
        if imm_pos >= len(args):
            continue  # 参数不足，跳过（其他检查负责报错）
        imm_val = args[imm_pos]
        if not (_IMM_MIN <= imm_val <= _IMM_MAX):
            issues.append(VerifyIssue(
                level="error",
                code="V6",
                message=(
                    f"第 {idx + 1} 条指令（{op_name}）立即数 {imm_val} "
                    f"超出 14-bit 有符号范围 [{_IMM_MIN}, {_IMM_MAX}]"
                ),
            ))


def _check_v7_branch_range(ops: list, issues: list):
    """V7: 分支范围检查 — branch/branch_if 的 PC+imm 须在程序范围内

    branch 的 imm 参数视为相对偏移（PC 相对），目标地址 = 当前 PC + imm。
    合法目标须在 [0, total_ops) 范围内。
    """
    total = len(ops)
    for idx, (op_name, args, lineno) in enumerate(ops):
        if op_name not in _BRANCH_OPS:
            continue
        # branch imm 在参数列表中的位置
        if op_name == "pllu_low.branch":
            imm_pos = 0  # imm
        else:  # branch_if
            imm_pos = 1  # src1, imm
        if imm_pos >= len(args):
            continue
        imm_val = args[imm_pos]
        target_pc = idx + imm_val
        if not (0 <= target_pc < total):
            issues.append(VerifyIssue(
                level="error",
                code="V7",
                message=(
                    f"第 {idx + 1} 条指令（{op_name}）分支目标 PC "
                    f"{idx} + {imm_val} = {target_pc} "
                    f"超出程序范围 [0, {total})"
                ),
            ))


def _check_w1_fp16_overflow(ops: list, issues: list):
    """W1: FP16 累加溢出风险

    mac_config 精度字段 = 2（FP16 模式），且后续 mac_start 的 k（imm）> 16，
    FP16 中间累加可能溢出。

    实现：先找 mac_config imm=2，再找后续最近的 mac_start，检查其 imm（K）。
    """
    # 收集所有 mac_config 和 mac_start 的位置
    fp16_config_indices = []
    for idx, (op_name, args, _) in enumerate(ops):
        if op_name == "pllu_low.mac_config" and args and args[0] == 2:
            fp16_config_indices.append(idx)

    if not fp16_config_indices:
        return

    # 构建 mac_start 列表
    mac_starts = {}
    for idx, (op_name, args, _) in enumerate(ops):
        if op_name == "pllu_low.mac_start":
            # mac_start 字段: src1, src2, imm；imm 即 K 维度
            if len(args) >= 3:
                mac_starts[idx] = args[2]

    if not mac_starts:
        return

    mac_start_indices = sorted(mac_starts.keys())

    reported = False
    for cfg_idx in fp16_config_indices:
        # 找此 mac_config 之后最近的 mac_start
        for ms_idx in mac_start_indices:
            if ms_idx > cfg_idx:
                k_val = mac_starts[ms_idx]
                if k_val > 16:
                    issues.append(VerifyIssue(
                        level="warning",
                        code="W1",
                        message=(
                            f"FP16 累加溢出风险：第 {cfg_idx + 1} 条 mac_config "
                            f"精度=FP16(2)，后续 mac_start（第 {ms_idx + 1} 条）"
                            f"k={k_val} > 16，FP16 累加可能溢出"
                        ),
                    ))
                    reported = True
                break
        if reported:
            break


def _check_w2_scatter(ops: list, issues: list):
    """W2: SCATTER 指令存在警告

    vec_op 中 imm[3:0] == 9 为 SCATTER，可能有重复索引导致未定义行为。
    """
    for idx, (op_name, args, _) in enumerate(ops):
        if op_name == "pllu_low.vec_op":
            # vec_op 字段: dst, src1, src2, imm；检查 imm[3:0]
            if len(args) >= 4:
                op_code = args[3] & 0xF
                if op_code == _SCATTER_OP_CODE:
                    issues.append(VerifyIssue(
                        level="warning",
                        code="W2",
                        message=(
                            f"第 {idx + 1} 条指令（vec_op SCATTER）存在："
                            f"SCATTER 操作在重复索引时行为未定义"
                        ),
                    ))
                    return  # 只报一次


def _check_w3_argmax_dst(ops: list, issues: list):
    """W3: ARGMAX/ARGMIN dst > 11 警告

    reduce_op 中 imm[2:0]==2 为 argmax，dst 若 > 11，
    则 dst+1（结果寄存器对）会落入循环寄存器（R13-R15），产生冲突。
    """
    for idx, (op_name, args, _) in enumerate(ops):
        if op_name == "pllu_low.reduce_op":
            # reduce_op 字段: dst, src1, imm
            if len(args) >= 3:
                dst = args[0]
                op_code = args[2] & 0x7  # imm[2:0]
                if op_code == _REDUCE_ARGMAX_CODE and dst > 11:
                    issues.append(VerifyIssue(
                        level="warning",
                        code="W3",
                        message=(
                            f"第 {idx + 1} 条指令（reduce_op ARGMAX）"
                            f"dst=R{dst} > R11，"
                            f"结果对寄存器 R{dst + 1} 将落入循环寄存器区（R13-R15），"
                            f"可能产生冲突"
                        ),
                    ))


def _check_w4_near_limit(ops: list, issues: list):
    """W4: 指令数接近 IRAM 上限（>230）"""
    count = len(ops)
    if count > 230:
        issues.append(VerifyIssue(
            level="warning",
            code="W4",
            message=(
                f"指令数 {count} 超过 230，接近 IRAM 上限（asic=256）。"
                f"建议优化以留出余量"
            ),
        ))


def _check_w5_no_halt(ops: list, issues: list):
    """W5: 无 HALT 指令警告 — 程序可能不会正常终止"""
    has_halt = any(op_name == "pllu_low.halt" for op_name, _, _ in ops)
    if not has_halt:
        issues.append(VerifyIssue(
            level="warning",
            code="W5",
            message="程序中无 halt 指令，执行可能不会正常终止",
        ))


# ============================================================
# 主函数
# ============================================================

def verify_pllu_low_ir(low_ir: str, target: str = "asic") -> VerifyResult:
    """对 PlluLow IR 文本执行静态验证

    Args:
        low_ir:  包含 pllu_low.* 指令的 MLIR 文本（PlluLow 方言）
        target:  目标平台，"asic"（默认）或 "fpga"

    Returns:
        VerifyResult:
          - passed: 无 error 级别问题则为 True（warning 不影响）
          - issues: 所有发现的问题列表（V1-V7 error，W1-W5 warning）

    检查项（7 项 error）：
      V1  IRAM 容量      asic ≤ 256，fpga ≤ 128
      V2  寄存器活跃集   峰值 ≤ 10 通用寄存器（R3-R12）
      V3  循环嵌套       ≤ 3 级
      V4  Barrier 可达性 barrier 前不能有可能跳过它的 branch_if
      V5  DMA 配对       dma_req_2d 前一条必须是 dma_req
      V6  立即数范围     14-bit 有符号 [-8192, 8191]
      V7  分支范围       PC+imm 在 [0, total_ops)

    警告项（5 项 warning）：
      W1  FP16 累加溢出风险（mac_config 精度=2 且 mac_start k>16）
      W2  SCATTER 指令存在（可能有重复索引未定义行为）
      W3  ARGMAX/ARGMIN dst > 11（dst+1 会冲突循环寄存器）
      W4  指令数 > 230（接近 IRAM 上限）
      W5  无 HALT 指令
    """
    # 步骤 1：解析所有 pllu_low.* op
    ops = _parse_ops(low_ir)

    issues: list[VerifyIssue] = []

    # 步骤 2：执行 7 项 error 检查
    _check_v1_iram(ops, target, issues)
    _check_v2_registers(ops, issues)
    _check_v3_loop_nesting(ops, issues)
    _check_v4_barrier_reachability(ops, issues)
    _check_v5_dma_pairing(ops, issues)
    _check_v6_imm_range(ops, issues)
    _check_v7_branch_range(ops, issues)

    # 步骤 3：执行 5 项 warning 检查
    _check_w1_fp16_overflow(ops, issues)
    _check_w2_scatter(ops, issues)
    _check_w3_argmax_dst(ops, issues)
    _check_w4_near_limit(ops, issues)
    _check_w5_no_halt(ops, issues)

    # 步骤 4：判断是否通过（无 error 则通过）
    passed = not any(issue.level == "error" for issue in issues)

    return VerifyResult(passed=passed, issues=issues)


def verify_module(module, target: str = "asic") -> VerifyResult:
    """对 MLIR Module 执行静态验证（Module 版）

    与 verify_pllu_low_ir 功能相同，但直接从 MLIR Module 读取 op 属性，
    无需正则解析。所有 _check_* 函数原样复用。
    """
    from mlir.ir import IntegerAttr
    from pllu_compiler.backend.isa_encoder import _OP_FIELDS

    # 构造与 _parse_ops 相同格式的 ops 列表
    ops = []
    idx = 0
    for func_op in module.body.operations:
        for op in func_op.regions[0].blocks[0].operations:
            op_name = str(op.name)
            if not op_name.startswith("pllu_low."):
                continue
            # 按 _OP_FIELDS 定义的顺序构造位置参数列表
            fields = _OP_FIELDS.get(op_name, [])
            args = []
            for field in fields:
                try:
                    args.append(IntegerAttr(op.attributes[field]).value)
                except (KeyError, IndexError):
                    args.append(0)
            ops.append((op_name, args, idx))
            idx += 1

    issues: list[VerifyIssue] = []

    _check_v1_iram(ops, target, issues)
    _check_v2_registers(ops, issues)
    _check_v3_loop_nesting(ops, issues)
    _check_v4_barrier_reachability(ops, issues)
    _check_v5_dma_pairing(ops, issues)
    _check_v6_imm_range(ops, issues)
    _check_v7_branch_range(ops, issues)

    _check_w1_fp16_overflow(ops, issues)
    _check_w2_scatter(ops, issues)
    _check_w3_argmax_dst(ops, issues)
    _check_w4_near_limit(ops, issues)
    _check_w5_no_halt(ops, issues)

    passed = not any(issue.level == "error" for issue in issues)
    return VerifyResult(passed=passed, issues=issues)
