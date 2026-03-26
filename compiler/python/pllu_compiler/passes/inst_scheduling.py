"""PlluLow IR 指令调度 Pass

处理 PLLU-T1 Sequencer 2级流水线引入的数据冒险与控制冒险。
只做 NOP 插入，不做指令重排。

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

import dataclasses


# ============================================================
# 数据结构
# ============================================================

@dataclasses.dataclass
class ScheduleReport:
    """指令调度 Pass 报告"""
    nops_inserted: int              # 插入的 NOP 数量
    delay_slots_filled: int         # 成功利用延迟槽（填入独立指令）的次数
    total_instructions_before: int  # 调度前指令总数（不含 return/func 声明等）
    total_instructions_after: int   # 调度后指令总数


# ============================================================
# 对外主接口（文本版 — 薄包装）
# ============================================================

def schedule_instructions(low_ir: str) -> tuple:
    """对 PlluLow IR 执行指令调度（文本接口，内部调用 Module 版）"""
    from mlir.ir import Context
    from pllu import register_pllu_dialects
    from pllu_compiler.backend.ir_format import simple_ir_to_module, module_to_simple_ir
    ctx = Context()
    register_pllu_dialects(ctx)
    module = simple_ir_to_module(ctx, low_ir)
    result_module, report = schedule_instructions_module(module)
    return module_to_simple_ir(result_module), report


# ============================================================
# Module 版共享工具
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


def _fix_branch_offsets_after_nop(result: list) -> list:
    """NOP 插入后修复 BRANCH/BRANCH_IF 的相对偏移。

    每条原始指令带有 _orig_idx 标签，新插入的 NOP 没有。
    通过建立 旧索引→新索引 映射，重新计算分支偏移。
    最后清除 _orig_idx 标签。

    Args:
        result: [(op_name, attrs), ...] 含 _orig_idx 标签的指令列表

    Returns:
        同一列表（原地修改），_orig_idx 已清除
    """
    # 建立旧→新索引映射
    old_to_new = {}
    for new_idx, (_name, attrs) in enumerate(result):
        orig = attrs.get('_orig_idx')
        if orig is not None:
            old_to_new[orig] = new_idx

    # 修复分支偏移
    for new_idx, (op_name, attrs) in enumerate(result):
        mnemonic = op_name.split(".", 1)[1] if "." in op_name else ""
        if mnemonic in ("branch", "branch_if"):
            orig_idx = attrs.get('_orig_idx')
            old_imm = attrs.get('imm', 0)
            if orig_idx is not None:
                old_target = orig_idx + old_imm
                if old_target in old_to_new:
                    attrs['imm'] = old_to_new[old_target] - new_idx

    # 清除内部标签
    for _name, attrs in result:
        attrs.pop('_orig_idx', None)

    return result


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

            # 标记每条指令的原始索引（NOP 插入后用于重算分支偏移）
            for _tag_i, (_tag_name, _tag_attrs) in enumerate(result):
                _tag_attrs['_orig_idx'] = _tag_i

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

            # NOP 插入后修复 BRANCH/BRANCH_IF 相对偏移
            result = _fix_branch_offsets_after_nop(result)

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


