"""寄存器分配 Pass — RegisterAllocationPass

对 PlluLow IR 做活跃性分析（Liveness Analysis），计算峰值寄存器压力，
并验证寄存器使用约束。Phase 4 实现策略：只报告，不自动插入 spill 代码。

PLLU-T1 寄存器约定（来源: hardware_spec.md §关键设计约束 #16）：
  R0  = 零寄存器（只读，硬件保持为 0）
  R1  = pllu_id（固件初始化，不可修改）
  R2  = current_position（RISC-V 每 token 更新，不可修改）
  R3–R12 = 10 个通用寄存器（编译器可自由分配）
  R13–R15 = 循环计数器（LOOP_START/END 自动管理，不可普通写入）

活跃区间定义：
  - 定义点 (def)：dst 字段写入该寄存器的指令序号
  - 使用点 (use)：src1/src2 字段读取该寄存器的指令序号
  - 活跃区间：[first_def, last_use]（闭区间）

峰值寄存器压力：对每条指令，统计该时刻"已定义且未超过最后使用点"的通用寄存器数。

约束检查（5 条）：
  C1: R0 不能作为 dst（写操作无效但浪费指令）
  C2: R1/R2 不能作为 dst（破坏固定值）
  C3: R13–R15 只能出现在 LOOP 相关指令中（loop_start/loop_end）
  C4: ARGMAX/ARGMIN(reduce_op imm[2:0]==2 or 3) 的 dst ≤ 11（dst+1 不能冲突 R13）
  C5: LOOP_END 后紧跟寄存器写指令，产生单写端口竞争警告
"""

import re
import dataclasses
from typing import Optional

# ============================================================
# 数据结构
# ============================================================

@dataclasses.dataclass
class RegAllocReport:
    """寄存器分配分析报告"""
    total_instructions: int        # IR 中的指令总数（pllu_low.* 行数）
    registers_used: set            # 使用过的通用寄存器号集合（R3–R12）
    peak_live_registers: int       # 同时活跃的最大通用寄存器数
    spill_count: int               # 溢出次数（Phase 4 始终为 0，只报告不修复）
    issues: list                   # 问题描述字符串列表


# ============================================================
# 内部常量
# ============================================================

# 通用寄存器范围
_GP_REG_MIN = 3
_GP_REG_MAX = 12

# 循环计数器寄存器范围
_LOOP_CTR_MIN = 13
_LOOP_CTR_MAX = 15

# 受保护的固定用途寄存器（不能被普通 dst 写入）
_FIXED_REGS = {0, 1, 2}  # R0=零, R1=pllu_id, R2=cur_pos

# 与 LOOP 相关的 op（循环计数器在此出现合法）
_LOOP_OPS = frozenset({"loop_start", "loop_end"})

# 有 dst 字段（写寄存器）的 op 集合，字段顺序与 IR 文本参数位置一致
# 来源: isa_encoder._OP_FIELDS，取 fields[0]=="dst" 的 op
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

# 从 isa_encoder._OP_FIELDS 复制的完整字段映射
# 格式: op_name → [字段名列表]，字段名取 "dst"/"src1"/"src2"/"imm"
_OP_FIELDS = {
    # 无操作数
    "pllu_low.nop":          [],
    "pllu_low.swap_buffer":  [],
    "pllu_low.dma_wait":     [],
    "pllu_low.loop_end":     [],
    "pllu_low.halt":         [],

    # 单/双操作数
    "pllu_low.load_imm":     ["dst", "imm"],
    "pllu_low.mac_config":   ["imm"],
    "pllu_low.pq_push":      ["src1"],
    "pllu_low.pq_pop":       ["dst"],
    "pllu_low.pq_reset":     ["imm"],
    "pllu_low.set_prec":     ["imm"],
    "pllu_low.wait_done":    ["imm"],
    "pllu_low.wait_msg":     ["imm"],
    "pllu_low.barrier":      ["imm"],
    "pllu_low.loop_start":   ["imm"],
    "pllu_low.branch":       ["imm"],
    "pllu_low.load_l1":      ["dst", "src1", "imm"],
    "pllu_low.store_l1":     ["src2", "src1", "imm"],
    "pllu_low.load_l1_v":    ["dst", "src1"],
    "pllu_low.move":         ["dst", "src1"],
    "pllu_low.l2_load_v":    ["dst", "src1", "imm"],
    "pllu_low.l2_store_v":   ["src2", "src1", "imm"],
    "pllu_low.mac_start":    ["src1", "src2", "imm"],
    "pllu_low.lut_exec":     ["dst", "src1", "imm"],
    "pllu_low.reduce_op":    ["dst", "src1", "imm"],
    "pllu_low.set_route":    ["src1"],
    "pllu_low.set_lut":      ["src1", "imm"],
    "pllu_low.config_msg":   ["src1", "imm"],
    "pllu_low.mac_set_scale": ["src1"],
    "pllu_low.dma_req":      ["src1", "src2", "imm"],
    "pllu_low.branch_if":    ["src1", "imm"],
    "pllu_low.send_msg":     ["src1", "src2", "imm"],
    "pllu_low.add_r":        ["dst", "src1", "src2"],
    "pllu_low.sub_r":        ["dst", "src1", "src2"],
    "pllu_low.mul_r":        ["dst", "src1", "src2"],
    "pllu_low.shl_r":        ["dst", "src1", "imm"],
    "pllu_low.shr_r":        ["dst", "src1", "imm"],
    "pllu_low.and_r":        ["dst", "src1", "src2"],
    "pllu_low.or_r":         ["dst", "src1", "src2"],
    "pllu_low.cmp_r":        ["dst", "src1", "src2", "imm"],
    "pllu_low.vec_op":       ["dst", "src1", "src2", "imm"],
    "pllu_low.dma_req_2d":   ["dst", "src1", "src2", "imm"],
}


# ============================================================
# IR 解析工具（与 peephole.py 方式一致）
# ============================================================

def _parse_inst_line(line: str) -> Optional[dict]:
    """解析单行 pllu_low 指令，返回结构化字典或 None。

    返回格式：
      {
        "op":       str,        # 完整 op 名 "pllu_low.xxx"
        "mnemonic": str,        # 助记符 "xxx"
        "args":     list[int],  # 解析出的整数参数列表
        "raw":      str,        # 原始行
      }
    非 pllu_low 行（return, func 声明, 空行, 注释）返回 None。
    """
    # 剥离行内注释
    clean = re.sub(r'//.*$', '', line).strip()
    if not clean or not clean.startswith('pllu_low.'):
        return None

    m = re.match(r'^(pllu_low\.(\w+))\s*(.*?)\s*$', clean)
    if not m:
        return None

    op = m.group(1)
    mnemonic = m.group(2)
    args_str = m.group(3).strip()

    args = []
    if args_str:
        for tok in re.split(r'[\s,]+', args_str):
            tok = tok.strip()
            if tok:
                try:
                    args.append(int(tok))
                except ValueError:
                    # 字符串属性（如 "add"），忽略
                    pass

    return {"op": op, "mnemonic": mnemonic, "args": args, "raw": line.strip()}


def _extract_instructions(low_ir: str) -> list[dict]:
    """从 PlluLow IR 文本按行顺序提取所有指令。

    支持单行多 op 格式（用 pllu_low. 为分隔符拆分）。
    返回指令字典列表，每条含 idx（0-based 行号）字段。
    """
    instructions = []
    idx = 0
    for raw_line in low_ir.splitlines():
        # 去注释后按 pllu_low. 边界拆分（支持单行多指令格式）
        clean = re.sub(r'//.*$', '', raw_line).strip()
        if not clean:
            continue
        tokens = re.split(r'(?=pllu_low\.)', clean)
        for tok in tokens:
            tok = tok.strip()
            if not tok:
                continue
            inst = _parse_inst_line(tok)
            if inst is not None:
                inst["idx"] = idx
                instructions.append(inst)
                idx += 1

    return instructions


def _get_reg_fields(inst: dict) -> tuple[Optional[int], list[int]]:
    """根据 _OP_FIELDS 提取指令中的 dst 和 src 寄存器号。

    返回 (dst_reg, [src_regs...])
      dst_reg: dst 字段的寄存器号，无则 None
      src_regs: src1/src2 字段的寄存器号列表（按出现顺序）

    对于 store_l1 / l2_store_v 等"src2 在第一位"的特殊格式，
    通过 _OP_FIELDS 字段名准确提取，不依赖参数位置。
    """
    op = inst["op"]
    args = inst["args"]
    fields = _OP_FIELDS.get(op, [])

    dst_reg = None
    src_regs = []

    for i, field in enumerate(fields):
        if i >= len(args):
            break
        val = args[i]
        if not isinstance(val, int):
            continue
        if field == "dst":
            dst_reg = val
        elif field in ("src1", "src2"):
            src_regs.append(val)
        # imm 字段不是寄存器，跳过

    return dst_reg, src_regs


# ============================================================
# 活跃性分析
# ============================================================

def _compute_liveness(instructions: list[dict]) -> dict:
    """计算每个寄存器的活跃区间（线性扫描）。

    返回字典：reg_id → {"first_def": int, "last_use": int}
      - first_def: 该寄存器第一次被定义的指令序号
      - last_use:  该寄存器最后一次被使用的指令序号
      - 只有被定义或使用过的寄存器才出现在结果中

    注：若某寄存器只被读取但从未定义（如 R0/R1/R2），
        first_def 设为 -1（表示程序入口前已定义）。
    """
    # 分别记录每个寄存器的所有定义点和使用点
    defs: dict[int, list[int]] = {}   # reg -> [指令idx, ...]
    uses: dict[int, list[int]] = {}   # reg -> [指令idx, ...]

    for inst in instructions:
        dst_reg, src_regs = _get_reg_fields(inst)
        idx = inst["idx"]

        if dst_reg is not None:
            defs.setdefault(dst_reg, []).append(idx)

        for s in src_regs:
            uses.setdefault(s, []).append(idx)

    # 合并为活跃区间
    all_regs = set(defs.keys()) | set(uses.keys())
    liveness = {}
    for reg in all_regs:
        def_list = defs.get(reg, [])
        use_list = uses.get(reg, [])

        first_def = min(def_list) if def_list else -1
        last_use = max(use_list) if use_list else (min(def_list) if def_list else -1)

        liveness[reg] = {
            "first_def": first_def,
            "last_use": last_use,
            "all_defs": def_list,
            "all_uses": use_list,
        }

    return liveness


def _compute_peak_pressure(instructions: list[dict], liveness: dict) -> int:
    """计算峰值寄存器压力（只统计通用寄存器 R3–R12）。

    对每条指令 idx，统计满足以下条件的通用寄存器数：
      first_def <= idx <= last_use
    即"已定义且尚未最后使用完毕"的寄存器。
    """
    if not instructions:
        return 0

    # 只考虑通用寄存器 R3–R12
    gp_regs = [
        (reg, info)
        for reg, info in liveness.items()
        if _GP_REG_MIN <= reg <= _GP_REG_MAX
    ]

    if not gp_regs:
        return 0

    peak = 0
    n = len(instructions)
    for idx in range(n):
        # 在指令 idx 处活跃的通用寄存器数
        live_count = sum(
            1 for reg, info in gp_regs
            if info["first_def"] <= idx <= info["last_use"]
        )
        if live_count > peak:
            peak = live_count

    return peak


# ============================================================
# 约束检查
# ============================================================

def _check_constraints(instructions: list[dict], liveness: dict) -> list[str]:
    """执行 5 项寄存器使用约束检查，返回问题描述字符串列表。

    C1: R0 不能作为 dst
    C2: R1/R2 不能作为 dst（第 0 条 load_imm R1 作为 pllu_id 占位合法）
    C3: R13–R15 只能出现在 LOOP 相关指令中
    C4: ARGMAX/ARGMIN（reduce_op imm[2:0] ∈ {2,3}）的 dst ≤ 11
    C5: LOOP_END 后紧跟寄存器写指令（单写端口竞争）
    """
    issues = []

    # C1/C2: 保护寄存器写检查
    # 第 0 条指令写 R1 是合法的 pllu_id 占位加载，豁免一次
    r1_first_write_exempted = False

    for inst in instructions:
        dst_reg, src_regs = _get_reg_fields(inst)
        idx = inst["idx"]
        mnemonic = inst["mnemonic"]
        op = inst["op"]

        # C1: R0 写检查
        if dst_reg == 0:
            issues.append(
                f"[C1] 指令#{idx} ({op}): dst=R0 (零寄存器只读，写操作无效)"
            )

        # C2: R1/R2 写检查
        if dst_reg == 1:
            # 豁免：第一次出现的写 R1 指令（pllu_id 初始化占位）
            if not r1_first_write_exempted and mnemonic == "load_imm" and idx == 0:
                r1_first_write_exempted = True
            else:
                issues.append(
                    f"[C2] 指令#{idx} ({op}): dst=R1 (pllu_id 固定寄存器，不可修改)"
                )
        if dst_reg == 2:
            issues.append(
                f"[C2] 指令#{idx} ({op}): dst=R2 (current_position 固定寄存器，不可修改)"
            )

        # C3: R13–R15 只能出现在 loop 相关指令
        if mnemonic not in _LOOP_OPS:
            # 检查 dst
            if dst_reg is not None and _LOOP_CTR_MIN <= dst_reg <= _LOOP_CTR_MAX:
                issues.append(
                    f"[C3] 指令#{idx} ({op}): dst=R{dst_reg} 是循环计数器，"
                    f"只能由 LOOP_START/END 管理"
                )
            # 检查 src
            for s in src_regs:
                if _LOOP_CTR_MIN <= s <= _LOOP_CTR_MAX:
                    issues.append(
                        f"[C3] 指令#{idx} ({op}): src=R{s} 是循环计数器，"
                        f"只能由 LOOP_START/END 管理"
                    )

        # C4: ARGMAX/ARGMIN 的 dst 约束
        # reduce_op 的 imm 编码：[2:0]=op_code；op_code 2=argmax, 3=argmin
        # （参照 lowering.py _REDUCE_OP_CODE: argmax=2, prefix_scan=3）
        if mnemonic == "reduce_op":
            fields = _OP_FIELDS.get(op, [])
            args = inst["args"]
            # 找 imm 字段位置
            imm_val = None
            for i, field in enumerate(fields):
                if field == "imm" and i < len(args):
                    imm_val = args[i]
                    break
            if imm_val is not None and isinstance(imm_val, int):
                reduce_op_code = imm_val & 0x7  # imm[2:0]
                # op_code 2=argmax, 3=argmin（与 lowering.py _REDUCE_OP_CODE 一致）
                if reduce_op_code in (2, 3) and dst_reg is not None:
                    op_name_str = "ARGMAX" if reduce_op_code == 2 else "ARGMIN"
                    if dst_reg > 11:
                        issues.append(
                            f"[C4] 指令#{idx} ({op}): {op_name_str} dst=R{dst_reg} > 11，"
                            f"dst+1=R{dst_reg+1} 会与循环计数器 R13+ 冲突"
                        )

    # C5: LOOP_END 后紧跟寄存器写（单写端口竞争）
    for i in range(len(instructions) - 1):
        if instructions[i]["mnemonic"] == "loop_end":
            next_inst = instructions[i + 1]
            next_dst, _ = _get_reg_fields(next_inst)
            if next_dst is not None:
                issues.append(
                    f"[C5] 指令#{instructions[i]['idx']} (loop_end) 后紧跟"
                    f" 指令#{next_inst['idx']} ({next_inst['op']}): "
                    f"写 R{next_dst}——LOOP_END 与寄存器写单端口竞争"
                )

    return issues


# ============================================================
# 主入口
# ============================================================

def allocate_registers(low_ir: str) -> tuple[str, RegAllocReport]:
    """对 PlluLow IR 执行寄存器分配分析。

    Phase 4 策略：分析 + 验证，不自动插入 spill 代码。

    Args:
        low_ir: PlluLow IR 文本（func.func @name() { ... } 包装格式）

    Returns:
        (new_ir, report)
          new_ir:   与输入相同的 IR（Phase 4 不修改 IR，仅做分析）
          report:   RegAllocReport 包含活跃性分析与约束检查结果

    活跃性分析方法：线性扫描
      - 正向扫描所有指令，记录每个寄存器的定义点和使用点
      - 活跃区间 = [first_def, last_use]（闭区间，指令序号）
      - 峰值压力 = 最大时刻同时活跃的 R3–R12 数量

    溢出判断：峰值 > 10 时标记 spill 候选（活跃区间最长者）
      Phase 4 只记录 spill_count=候选数，不插入实际 spill 代码
    """
    # 步骤 1：解析 IR，提取指令序列
    instructions = _extract_instructions(low_ir)
    total = len(instructions)

    if total == 0:
        return low_ir, RegAllocReport(
            total_instructions=0,
            registers_used=set(),
            peak_live_registers=0,
            spill_count=0,
            issues=[],
        )

    # 步骤 2：活跃性分析
    liveness = _compute_liveness(instructions)

    # 步骤 3：统计使用的通用寄存器集合
    regs_used: set[int] = set()
    for reg in liveness:
        if _GP_REG_MIN <= reg <= _GP_REG_MAX:
            regs_used.add(reg)

    # 步骤 4：计算峰值寄存器压力
    peak = _compute_peak_pressure(instructions, liveness)

    # 步骤 5：溢出分析（Phase 4 只报告不修复）
    spill_count = 0
    spill_issues = []
    if peak > 10:
        # 找活跃区间最长的通用寄存器作为溢出候选
        gp_liveness = [
            (reg, info)
            for reg, info in liveness.items()
            if _GP_REG_MIN <= reg <= _GP_REG_MAX
        ]
        # 按活跃区间长度降序排列
        gp_liveness.sort(
            key=lambda x: x[1]["last_use"] - x[1]["first_def"],
            reverse=True
        )
        overflow = peak - 10
        spill_count = overflow
        candidates = [f"R{reg}" for reg, _ in gp_liveness[:overflow]]
        spill_issues.append(
            f"[SPILL] 峰值寄存器压力 {peak} > 10，需溢出 {overflow} 个寄存器；"
            f"候选（活跃区间最长）: {', '.join(candidates)}"
        )

    # 步骤 6：约束检查
    constraint_issues = _check_constraints(instructions, liveness)

    # 合并所有问题
    all_issues = constraint_issues + spill_issues

    report = RegAllocReport(
        total_instructions=total,
        registers_used=regs_used,
        peak_live_registers=peak,
        spill_count=spill_count,
        issues=all_issues,
    )

    # Phase 4：不修改 IR，原样返回
    return low_ir, report


def allocate_registers_module(module) -> RegAllocReport:
    """对 MLIR Module 执行寄存器分配分析（不修改 Module）

    与 allocate_registers 功能相同，但直接从 MLIR Module 读取 op 属性。
    内部复用 _compute_liveness, _compute_peak_pressure, _check_constraints。
    """
    from mlir.ir import IntegerAttr

    # 构造与 _extract_instructions 兼容的指令列表
    instructions = []
    idx = 0
    for func_op in module.body.operations:
        for op in func_op.regions[0].blocks[0].operations:
            op_name = str(op.name)
            if not op_name.startswith("pllu_low."):
                continue
            mnemonic = op_name.split(".", 1)[1]

            # 按 _OP_FIELDS 顺序构造 args（与 _parse_inst_line 格式一致）
            fields = _OP_FIELDS.get(op_name, [])
            args = []
            for field in fields:
                try:
                    args.append(IntegerAttr(op.attributes[field]).value)
                except (KeyError, IndexError):
                    args.append(0)

            instructions.append({
                "op": op_name,
                "mnemonic": mnemonic,
                "args": args,
                "idx": idx,
            })
            idx += 1

    total = len(instructions)
    if total == 0:
        return RegAllocReport(
            total_instructions=0, registers_used=set(),
            peak_live_registers=0, spill_count=0, issues=[],
        )

    # 复用现有分析函数
    liveness = _compute_liveness(instructions)

    regs_used = set()
    for reg in liveness:
        if _GP_REG_MIN <= reg <= _GP_REG_MAX:
            regs_used.add(reg)

    peak = _compute_peak_pressure(instructions, liveness)

    spill_count = 0
    spill_issues = []
    if peak > 10:
        gp_liveness = [
            (reg, info) for reg, info in liveness.items()
            if _GP_REG_MIN <= reg <= _GP_REG_MAX
        ]
        gp_liveness.sort(
            key=lambda x: x[1]["last_use"] - x[1]["first_def"],
            reverse=True,
        )
        spill_count = peak - 10
        for reg, info in gp_liveness[:spill_count]:
            spill_issues.append(
                f"spill candidate R{reg} (live [{info['first_def']}, {info['last_use']}])"
            )

    issues = _check_constraints(instructions, liveness) + spill_issues

    return RegAllocReport(
        total_instructions=total,
        registers_used=regs_used,
        peak_live_registers=peak,
        spill_count=spill_count,
        issues=issues,
    )
