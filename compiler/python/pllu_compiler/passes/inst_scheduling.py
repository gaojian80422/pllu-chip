"""PlluLow IR 指令调度 Pass

处理 PLLU-T1 Sequencer 2级流水线引入的数据冒险与控制冒险。
Phase 4 务实实现——只做 NOP 插入，不做指令重排（重排需依赖分析，留 Phase 5）。

硬件延迟约束（来源: hardware_spec.md §3.2）：
  控制冒险：
    BRANCH / BRANCH_IF 后有 1 周期延迟槽（flushNext）
    LOOP_END 后有 1 周期延迟槽（flushNext）
  数据冒险（写后读 WAR）：
    VEC_OP 输出延迟 2 周期（紧跟读同一寄存器的指令需插 1 NOP）
    LUT_EXEC 输出延迟 3 周期（紧跟读同一寄存器的指令需插 2 NOP）
  结构冒险：
    LOOP_END 后不能有目的寄存器写回（单写端口竞争，需插 1 NOP）

参考: hardware_spec.md §3.2 (ISA编码表), §5.2 (Sequencer 流水线)
"""

import re
import dataclasses
from typing import Optional


# ============================================================
# 数据结构
# ============================================================

@dataclasses.dataclass
class ScheduleReport:
    """指令调度 Pass 报告"""
    nops_inserted: int              # 插入的 NOP 数量
    delay_slots_filled: int         # 成功利用延迟槽（填入独立指令）的次数
                                    # Phase 4 仅插 NOP，此字段暂为 0
    total_instructions_before: int  # 调度前指令总数（不含 return/func 声明等）
    total_instructions_after: int   # 调度后指令总数


# ============================================================
# 指令解析工具
# ============================================================

def _parse_inst(line: str) -> Optional[dict]:
    """解析单行 PlluLow 指令，返回结构化字典。

    返回格式：
      {
        "indent":    str,       # 前置缩进
        "op":        str,       # 完整 op 名（如 "pllu_low.vec_op"）
        "mnemonic":  str,       # 助记符（如 "vec_op"）
        "args":      list,      # 参数列表（整数或字符串）
        "raw":       str,       # 原始行
        "comment":   str,       # 行尾注释（不含 //）
      }
    非 pllu_low 指令行返回 None。
    """
    # 剥离行尾注释
    comment_m = re.search(r'//(.*)$', line)
    comment   = comment_m.group(1).strip() if comment_m else ""
    clean     = re.sub(r'//.*$', '', line).strip()

    if not clean or not clean.startswith('pllu_low.'):
        return None

    m = re.match(r'^(pllu_low\.(\w+))\s*(.*?)\s*$', clean)
    if not m:
        return None

    op       = m.group(1)
    mnemonic = m.group(2)
    args_str = m.group(3).strip()

    args = []
    if args_str:
        for tok in re.split(r'[\s,]+', args_str):
            tok = tok.strip()
            if not tok:
                continue
            try:
                args.append(int(tok))
            except ValueError:
                args.append(tok)

    indent_m = re.match(r'^(\s*)', line)
    indent   = indent_m.group(1) if indent_m else "        "

    return {
        "indent":   indent,
        "op":       op,
        "mnemonic": mnemonic,
        "args":     args,
        "raw":      line,
        "comment":  comment,
    }


def _fmt_nop(indent: str, comment: str = "") -> str:
    """生成一行 NOP 指令文本。"""
    base = f"{indent}pllu_low.nop"
    if comment:
        base = f"{base}  // {comment}"
    return base


def _count_insts(body: list) -> int:
    """统计 body 中 PlluLow 指令行数（不含注释/空行/return）。"""
    return sum(1 for line in body if _parse_inst(line) is not None)


# ============================================================
# IR 结构拆分 / 重组
# ============================================================

def _split_ir(low_ir: str):
    """将 PlluLow IR 文本拆分为 (prefix, body, suffix)。

    prefix: func.func @name() { 行（含）之前
    body:   func body 内部各行（不含开括号行与闭括号行）
    suffix: 最后的 } 及其后内容
    """
    lines      = low_ir.splitlines()
    func_start = None
    for i, line in enumerate(lines):
        if re.search(r'func\.func\s+@\w+\s*\(\s*\)\s*\{', line):
            func_start = i
            break

    if func_start is None:
        return [], lines, []

    depth    = 0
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

    prefix = lines[:func_start + 1]
    body   = lines[func_start + 1:func_end]
    suffix = lines[func_end:]
    return prefix, body, suffix


def _reassemble_ir(prefix: list, body: list, suffix: list) -> str:
    """将拆分的行重新拼合为 IR 文本。"""
    return "\n".join(prefix + body + suffix)


# ============================================================
# 寄存器使用分析工具
# ============================================================

# 助记符 → 目的寄存器参数下标（None 表示无写回）
_DST_ARG_IDX: dict = {
    "load_imm":    0,
    "load_l1":     0,
    "load_l1_v":   0,
    "l2_load_v":   0,
    "move":        0,
    "vec_op":      0,
    "lut_exec":    0,
    "reduce_op":   0,
    "pq_pop":      0,
    "add_r":       0,
    "sub_r":       0,
    "mul_r":       0,
    "shl_r":       0,
    "shr_r":       0,
    "and_r":       0,
    "or_r":        0,
    "cmp_r":       0,
    # 无写回
    "nop":         None,
    "store_l1":    None,
    "l2_store_v":  None,
    "mac_start":   None,
    "mac_config":  None,
    "set_route":   None,
    "set_lut":     None,
    "set_prec":    None,
    "config_msg":  None,
    "mac_set_scale": None,
    "dma_req":     None,
    "dma_req_2d":  None,
    "swap_buffer": None,
    "dma_wait":    None,
    "wait_done":   None,
    "wait_msg":    None,
    "barrier":     None,
    "send_msg":    None,
    "loop_start":  None,
    "loop_end":    None,
    "branch_if":   None,
    "branch":      None,
    "halt":        None,
    "pq_push":     None,
    "pq_reset":    None,
}


def _get_dst(inst: dict) -> Optional[int]:
    """返回指令目的寄存器编号，无则返回 None。"""
    idx  = _DST_ARG_IDX.get(inst["mnemonic"])
    if idx is None:
        return None
    args = inst["args"]
    if idx < len(args) and isinstance(args[idx], int):
        return args[idx]
    return None


def _has_dst_write(inst: dict) -> bool:
    """判断指令是否写目的寄存器。"""
    return _get_dst(inst) is not None


def _uses_register(inst: dict, reg: int) -> bool:
    """判断指令是否将 reg 作为源操作数读取。

    策略：遍历所有参数，跳过 dst 参数位置，若其余整数参数等于 reg 则返回 True。
    """
    mnemonic = inst["mnemonic"]
    args     = inst["args"]
    dst_idx  = _DST_ARG_IDX.get(mnemonic)

    for i, a in enumerate(args):
        if not isinstance(a, int):
            continue
        if i == dst_idx:
            # 跳过目的寄存器字段（写，不是读）
            continue
        if a == reg:
            return True
    return False


# ============================================================
# 核心调度逻辑
# ============================================================

def _find_next_insts(result: list, start: int, count: int) -> list[tuple[int, dict]]:
    """从 result[start] 开始，收集接下来 count 条 pllu_low 指令的 (下标, inst) 对。

    跳过非指令行（空行、注释、return 等）。
    若不足 count 条则返回实际找到的数量。
    """
    found = []
    j     = start
    while j < len(result) and len(found) < count:
        inst = _parse_inst(result[j])
        if inst is not None:
            found.append((j, inst))
        j += 1
    return found


def _schedule_body(body: list) -> tuple[list, int]:
    """对 func body 执行 NOP 插入，返回 (new_body, nops_inserted)。

    采用单次顺序扫描：
      每处理一条指令时，向后窗口检查是否需要插入 NOP。
      插入后下标相应后移，确保不遗漏已插入的 NOP。
    """
    nops_inserted = 0
    result        = list(body)  # 可变副本
    i             = 0

    while i < len(result):
        line = result[i]
        inst = _parse_inst(line)
        if inst is None:
            i += 1
            continue

        mnemonic = inst["mnemonic"]
        indent   = inst["indent"]

        # --------------------------------------------------------------
        # 规则A：控制流延迟槽（BRANCH / BRANCH_IF / LOOP_END flushNext）
        #
        # 约束：这些指令之后必须有 1 条指令（可以是 NOP）充当延迟槽。
        # 若下一条 pllu_low 指令不是 NOP，则在其前插入 NOP。
        # --------------------------------------------------------------
        if mnemonic in ("branch", "branch_if", "loop_end"):
            nexts = _find_next_insts(result, i + 1, 1)
            if nexts:
                next_j, next_inst = nexts[0]
                if next_inst["mnemonic"] != "nop":
                    nop_line = _fmt_nop(indent,
                                        comment=f"sched: delay slot after {mnemonic}")
                    result.insert(next_j, nop_line)
                    nops_inserted += 1
                    # 插入后继续从 i+1 处理（NOP 自身不需要额外检查）
                    i += 1
                    continue

        # --------------------------------------------------------------
        # 规则B：LOOP_END 后写端口竞争
        #
        # 约束：LOOP_END 之后下一条指令不能写寄存器（单写端口争用）。
        # 若规则A已插入 NOP，此时下一条是 NOP，不会触发规则B。
        # 因此规则A和规则B互不冲突，可顺序判断。
        # --------------------------------------------------------------
        if mnemonic == "loop_end":
            nexts = _find_next_insts(result, i + 1, 1)
            if nexts:
                next_j, next_inst = nexts[0]
                # NOP 本身不写寄存器，不会触发此规则
                if next_inst["mnemonic"] != "nop" and _has_dst_write(next_inst):
                    nop_line = _fmt_nop(indent,
                                        comment="sched: loop_end write port conflict")
                    result.insert(next_j, nop_line)
                    nops_inserted += 1
                    i += 1
                    continue

        # --------------------------------------------------------------
        # 规则C：VEC_OP 输出延迟 2 周期
        #
        # 约束：VEC_OP 写回 dst 后，消费者需等待 2 个周期。
        # 即生产者 VEC_OP 与消费者之间至少需要 1 条其他指令（间隔 >= 2 条指令）。
        # 若间隔不足，在消费者前补充 NOP。
        #
        # 检查窗口：VEC_OP 之后紧接的 1 条指令（pllu_count=1，需 gap=2，缺 1 个 NOP）。
        # 若 pllu_count=1 的指令读 dst → 插 1 个 NOP。
        # pllu_count=2 时已满足，无需处理。
        # --------------------------------------------------------------
        if mnemonic == "vec_op":
            dst = _get_dst(inst)
            if dst is not None:
                added = _fix_data_hazard(result, i, dst,
                                         required_gap=2, indent=indent,
                                         comment=f"sched: vec_op stall R{dst}")
                nops_inserted += added

        # --------------------------------------------------------------
        # 规则D：LUT_EXEC 输出延迟 3 周期
        #
        # 约束：LUT_EXEC 写回 dst 后，消费者需等待 3 个周期。
        # 即生产者与消费者之间至少需要 2 条其他指令（间隔 >= 3 条指令）。
        # 检查窗口：之后 2 条指令（pllu_count 1 和 2）。
        # --------------------------------------------------------------
        if mnemonic == "lut_exec":
            dst = _get_dst(inst)
            if dst is not None:
                added = _fix_data_hazard(result, i, dst,
                                         required_gap=3, indent=indent,
                                         comment=f"sched: lut_exec stall R{dst}")
                nops_inserted += added

        i += 1

    return result, nops_inserted


def _fix_data_hazard(result: list, producer_idx: int, dst: int,
                     required_gap: int, indent: str, comment: str) -> int:
    """检查并修复数据冒险：生产者 result[producer_idx] 写 dst，
    要求消费者与生产者之间至少有 required_gap 条 pllu_low 指令间隔。

    若发现间隔不足的消费者，在消费者前插入足够的 NOP。
    返回插入的 NOP 数量。
    """
    added      = 0
    j          = producer_idx + 1
    pllu_count = 0  # 已遇到的 pllu_low 指令条数（含新插入的 NOP）

    while j < len(result):
        inst = _parse_inst(result[j])
        if inst is None:
            j += 1
            continue

        pllu_count += 1

        if pllu_count >= required_gap:
            # 已满足间隔要求，后续不会有冒险
            break

        if _uses_register(inst, dst):
            # 冒险：需补足 (required_gap - pllu_count) 个 NOP
            nops_needed = required_gap - pllu_count
            for _ in range(nops_needed):
                nop_line = _fmt_nop(indent, comment=comment)
                result.insert(j, nop_line)
                added      += 1
                j          += 1  # 跳过刚插入的 NOP（下次循环会读到 NOP，pllu_count 递增）
                pllu_count += 1   # 记录刚插入的 NOP 已占用一个间隔位
            break  # 该冒险已修复

        j += 1

    return added


# ============================================================
# 对外主接口
# ============================================================

def _uses_register_attrs(op_name: str, attrs: dict, reg: int) -> bool:
    """判断指令是否将 reg 作为源操作数读取（Module 版）。

    与 _uses_register 逻辑一致：遍历 _OP_FIELDS 中该 op 的所有字段，
    跳过 dst 字段，若其余字段值等于 reg 则返回 True。
    """
    from pllu_compiler.backend.isa_encoder import _OP_FIELDS
    fields = _OP_FIELDS.get(op_name, [])
    for field in fields:
        if field == "dst":
            continue
        val = attrs.get(field)
        if val is not None and val == reg:
            return True
    return False


def _has_dst_write_attrs(attrs: dict) -> bool:
    """判断指令是否写目的寄存器（Module 版）。"""
    return "dst" in attrs


def _fix_data_hazard_list(ops: list, producer_idx: int, dst: int,
                          required_gap: int) -> int:
    """对 ops 列表执行数据冒险修复，与 _fix_data_hazard 逻辑一致。

    ops 为 [(op_name, attrs), ...] 的可变列表，直接 insert。
    返回插入的 NOP 数量。
    """
    added = 0
    j = producer_idx + 1
    pllu_count = 0

    while j < len(ops):
        op_name, attrs = ops[j]
        if not op_name.startswith("pllu_low."):
            j += 1
            continue

        pllu_count += 1

        if pllu_count >= required_gap:
            break

        if _uses_register_attrs(op_name, attrs, dst):
            nops_needed = required_gap - pllu_count
            for _ in range(nops_needed):
                ops.insert(j, ("pllu_low.nop", {}))
                added += 1
                j += 1
                pllu_count += 1
            break

        j += 1

    return added


def schedule_instructions_module(module):
    """对 MLIR Module 执行指令调度（NOP 插入），返回新 Module 和报告。

    与 schedule_instructions（文本版）逻辑完全一致，但直接操作 MLIR Module 对象，
    避免文本序列化/反序列化开销。

    Args:
        module: 包含 pllu_low.* ops 的 MLIR Module 对象

    Returns:
        (new_module, report): 新 Module 和 ScheduleReport
    """
    from mlir.ir import (Module as MLIRModule, Location, InsertionPoint,
                         IntegerAttr, IntegerType, StringAttr, FunctionType,
                         TypeAttr, Operation)
    from pllu_compiler.backend.isa_encoder import _OP_FIELDS

    ctx = module.context
    nops_inserted = 0
    total_before = 0

    with ctx, Location.unknown():
        new_module = MLIRModule.create()

        for func_op in module.body.operations:
            func_name = StringAttr(func_op.attributes["sym_name"]).value

            # 收集旧 func 中所有 pllu_low ops 及属性
            old_ops = []
            for op in func_op.regions[0].blocks[0].operations:
                op_name = str(op.name)
                if not op_name.startswith("pllu_low."):
                    continue
                attrs = {}
                fields = _OP_FIELDS.get(op_name, [])
                for field in fields:
                    try:
                        attrs[field] = IntegerAttr(op.attributes[field]).value
                    except (KeyError, IndexError):
                        pass
                old_ops.append((op_name, attrs))

            total_before += len(old_ops)

            # 对 ops 列表执行调度（与 _schedule_body 一致的逻辑）
            result = list(old_ops)
            i = 0
            while i < len(result):
                op_name, attrs = result[i]
                if not op_name.startswith("pllu_low."):
                    i += 1
                    continue

                mnemonic = op_name.split(".", 1)[1]

                # 规则A：控制流延迟槽（BRANCH / BRANCH_IF / LOOP_END）
                if mnemonic in ("branch", "branch_if", "loop_end"):
                    if i + 1 < len(result):
                        next_name, _next_attrs = result[i + 1]
                        next_mnem = next_name.split(".", 1)[1]
                        if next_mnem != "nop":
                            result.insert(i + 1, ("pllu_low.nop", {}))
                            nops_inserted += 1
                            i += 1
                            continue

                # 规则B：LOOP_END 后写端口竞争
                if mnemonic == "loop_end":
                    if i + 1 < len(result):
                        next_name, next_attrs = result[i + 1]
                        next_mnem = next_name.split(".", 1)[1]
                        if next_mnem != "nop" and _has_dst_write_attrs(next_attrs):
                            result.insert(i + 1, ("pllu_low.nop", {}))
                            nops_inserted += 1
                            i += 1
                            continue

                # 规则C：VEC_OP 输出延迟 2 周期
                if mnemonic == "vec_op":
                    dst = attrs.get("dst")
                    if dst is not None:
                        added = _fix_data_hazard_list(
                            result, i, dst, required_gap=2)
                        nops_inserted += added

                # 规则D：LUT_EXEC 输出延迟 3 周期
                if mnemonic == "lut_exec":
                    dst = attrs.get("dst")
                    if dst is not None:
                        added = _fix_data_hazard_list(
                            result, i, dst, required_gap=3)
                        nops_inserted += added

                i += 1

            # 构建新 func op
            func_type = FunctionType.get([], [])
            new_func = Operation.create(
                "func.func",
                attributes={
                    "sym_name": StringAttr.get(func_name),
                    "function_type": TypeAttr.get(func_type),
                },
                regions=1,
            )
            new_module.body.append(new_func)
            block = new_func.regions[0].blocks.append()
            i32 = IntegerType.get_signless(32)

            with InsertionPoint(block):
                for r_op_name, r_attrs in result:
                    mlir_attrs = {}
                    for k, v in r_attrs.items():
                        mlir_attrs[k] = IntegerAttr.get(i32, v)
                    Operation.create(r_op_name, attributes=mlir_attrs)
                Operation.create("func.return")

    total_after = total_before + nops_inserted
    report = ScheduleReport(
        nops_inserted=nops_inserted,
        delay_slots_filled=0,
        total_instructions_before=total_before,
        total_instructions_after=total_after,
    )
    return new_module, report


def schedule_instructions(low_ir: str) -> tuple:
    """对 PlluLow IR 执行指令调度（NOP 插入），返回 (优化后IR, 报告)。

    Args:
        low_ir: 合法的 PlluLow IR 文本（func.func @name() { ... return } 包装）

    Returns:
        (new_ir, report):
          new_ir  — 已插入 NOP 的 PlluLow IR 文本
          report  — ScheduleReport 统计信息
    """
    prefix, body, suffix = _split_ir(low_ir)

    total_before = _count_insts(body)

    new_body, nops_inserted = _schedule_body(body)

    total_after = _count_insts(new_body)

    new_ir = _reassemble_ir(prefix, new_body, suffix)
    report = ScheduleReport(
        nops_inserted=nops_inserted,
        delay_slots_filled=0,       # Phase 4 不做重排
        total_instructions_before=total_before,
        total_instructions_after=total_after,
    )
    return new_ir, report
