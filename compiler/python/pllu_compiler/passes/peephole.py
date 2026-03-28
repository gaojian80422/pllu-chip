"""PlluLow IR Peephole 优化 Pass

优化规则（共 6 条）：
  规则1: 重复 load_imm 消除 → move
  规则2: 冗余 mac_config 消除
  规则3: 双 swap_buffer 消除（连续两次=无操作）
  规则4: vec_op ADD(x, R0) 标记（数据拷贝识别，暂不删除）— Module 版跳过
  规则5: MUL by 2^n → SHL 强度削减
  规则6: 常量折叠（add_r/sub_r/mul_r 两操作数均为已知常量）

参考: hardware_spec.md §5.7b (PlluLow 指令编码)
"""

import math


# 最大迭代轮数（防止无限循环）
_MAX_PASSES = 10


def _is_power_of_two(n: int) -> bool:
    """检查 n 是否为 2 的正整数幂（n >= 2）。"""
    return isinstance(n, int) and n >= 2 and (n & (n - 1)) == 0


def _log2(n: int) -> int:
    """返回 log2(n)，仅在 _is_power_of_two(n)==True 时调用。"""
    return int(math.log2(n))


def peephole_optimize(low_ir: str) -> str:
    """对 PlluLow IR 文本执行 Peephole 优化（文本接口，内部调用 Module 版）"""
    from mlir.ir import Context
    from pllu import register_pllu_dialects
    from pllu_compiler.backend.ir_format import simple_ir_to_module, module_to_simple_ir
    ctx = Context()
    register_pllu_dialects(ctx)
    module = simple_ir_to_module(ctx, low_ir)
    result = peephole_module(module)
    return module_to_simple_ir(result)


# ============================================================
# Module 版 Peephole 优化（直接操作 MLIR Module 对象）
# ============================================================

# 写寄存器的助记符集合（目标字段为 dst 的 ops）
_WRITE_MNEMONICS = {
    "load_imm", "load_imm16", "move", "add_r", "sub_r", "mul_r", "shl_r", "shr_r",
    "vec_op", "reduce_op", "lut_exec", "pq_pop",
    "and_r", "or_r", "cmp_r", "load_l1", "load_l1_v", "l2_load_v",
    "dma_req_2d", "load_l1_r", "pop",
}

# 可折叠的算术 ops
_FOLD_MNEMONICS = {"add_r", "sub_r", "mul_r"}
_CONTROL_FLOW_BARRIER_MNEMONICS = {
    "loop_start", "loop_end", "branch", "branch_if", "call", "ret",
}


def _get_mnemonic(op_name: str) -> str:
    """从完整 op 名（pllu_low.xxx）中提取助记符"""
    return op_name.split(".", 1)[1]


def _is_control_flow_barrier(mnemonic: str) -> bool:
    """控制流边界会让寄存器常量/立即数映射失效。"""
    return mnemonic in _CONTROL_FLOW_BARRIER_MNEMONICS


def _extract_op_list(module):
    """从 Module 中提取 op 列表为中间表示

    Returns:
        (func_name, ops) 其中 ops 为 list[tuple[str, dict]]
        每个 tuple 为 (op_name, attrs_dict)
    """
    from mlir.ir import IntegerAttr, StringAttr

    func_name = "unknown"
    ops = []
    for func_op in module.body.operations:
        func_name = StringAttr(func_op.attributes["sym_name"]).value
        for op in func_op.regions[0].blocks[0].operations:
            op_name = str(op.name)
            if not op_name.startswith("pllu_low."):
                continue
            attrs = {}
            for field in ("dst", "src1", "src2", "imm", "imm16"):
                try:
                    attrs[field] = IntegerAttr(op.attributes[field]).value
                except (KeyError, IndexError):
                    pass
            ops.append((op_name, attrs))
    return func_name, ops


def _build_module(ctx, func_name, ops):
    """从 op 列表构建新 MLIR Module"""
    from mlir.ir import (Module as MLIRModule, Location, InsertionPoint,
                         IntegerAttr, IntegerType, StringAttr, FunctionType,
                         TypeAttr, Operation)

    with ctx, Location.unknown():
        i32 = IntegerType.get_signless(32)
        new_module = MLIRModule.create()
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
        with InsertionPoint(block):
            for op_name, attrs in ops:
                mlir_attrs = {k: IntegerAttr.get(i32, v)
                              for k, v in attrs.items()}
                Operation.create(op_name, attributes=mlir_attrs)
            Operation.create("func.return")
    return new_module


# ============================================================
# Module 版规则实现（操作 list[tuple[str, dict]]）
# ============================================================

def _mrule1_duplicate_load_imm(ops):
    """规则1: 重复 load_imm 消除 → move"""
    reg_const = {}   # reg -> imm_value
    imm_to_reg = {}  # imm_value -> reg
    changed = False
    result = []

    for op_name, attrs in ops:
        mnemonic = _get_mnemonic(op_name)

        if _is_control_flow_barrier(mnemonic):
            reg_const.clear()
            imm_to_reg.clear()
            result.append((op_name, attrs))
            continue

        if mnemonic == "load_imm" and "dst" in attrs and "imm" in attrs:
            dst_reg = attrs["dst"]
            imm_val = attrs["imm"]
            old_val = reg_const.get(dst_reg)
            if old_val is not None and old_val != imm_val:
                if imm_to_reg.get(old_val) == dst_reg:
                    del imm_to_reg[old_val]

            if imm_val in imm_to_reg:
                src_reg = imm_to_reg[imm_val]
                result.append(("pllu_low.move", {"dst": dst_reg, "src1": src_reg}))
                changed = True
                reg_const[dst_reg] = imm_val
            else:
                result.append((op_name, attrs))
                reg_const[dst_reg] = imm_val
                imm_to_reg[imm_val] = dst_reg

        elif mnemonic in _WRITE_MNEMONICS and "dst" in attrs:
            dst_reg = attrs["dst"]
            old_val = reg_const.pop(dst_reg, None)
            if old_val is not None:
                if imm_to_reg.get(old_val) == dst_reg:
                    del imm_to_reg[old_val]
            result.append((op_name, attrs))
        else:
            result.append((op_name, attrs))

    return result, changed


def _mrule2_redundant_mac_config(ops):
    """规则2: 冗余 mac_config 消除"""
    last_mac_cfg = None
    changed = False
    result = []

    for op_name, attrs in ops:
        mnemonic = _get_mnemonic(op_name)

        if mnemonic == "mac_config" and "imm" in attrs:
            cfg_val = attrs["imm"]
            if cfg_val == last_mac_cfg:
                changed = True
                continue
            else:
                last_mac_cfg = cfg_val
                result.append((op_name, attrs))
        else:
            result.append((op_name, attrs))

    return result, changed


def _mrule3_double_swap_buffer(ops):
    """规则3: 双 swap_buffer 消除（连续两条=无操作）"""
    changed = False
    result = []
    i = 0

    while i < len(ops):
        op_name, attrs = ops[i]
        mnemonic = _get_mnemonic(op_name)

        if mnemonic == "swap_buffer":
            # 查看下一条 op（op list 中不含非指令行，所以直接看 i+1）
            if i + 1 < len(ops):
                next_name, _ = ops[i + 1]
                next_mnemonic = _get_mnemonic(next_name)
                if next_mnemonic == "swap_buffer":
                    changed = True
                    i += 2  # 跳过两条
                    continue

        result.append((op_name, attrs))
        i += 1

    return result, changed


def _mrule5_mul_to_shl(ops):
    """规则5: MUL by 2^n → SHL 强度削减"""
    reg_const = {}  # reg -> int
    changed = False
    result = []

    for op_name, attrs in ops:
        mnemonic = _get_mnemonic(op_name)

        if _is_control_flow_barrier(mnemonic):
            reg_const.clear()
            result.append((op_name, attrs))
            continue

        if mnemonic == "load_imm" and "dst" in attrs and "imm" in attrs:
            reg_const[attrs["dst"]] = attrs["imm"]
            result.append((op_name, attrs))

        elif mnemonic == "mul_r" and "dst" in attrs and "src1" in attrs and "src2" in attrs:
            dst = attrs["dst"]
            src1 = attrs["src1"]
            src2 = attrs["src2"]
            src2_val = reg_const.get(src2)
            src1_val = reg_const.get(src1)

            replaced = False
            if isinstance(src2_val, int) and _is_power_of_two(src2_val):
                shift_amt = _log2(src2_val)
                result.append(("pllu_low.shl_r",
                               {"dst": dst, "src1": src1, "imm": shift_amt}))
                changed = True
                replaced = True
                reg_const.pop(dst, None)
            elif isinstance(src1_val, int) and _is_power_of_two(src1_val):
                shift_amt = _log2(src1_val)
                result.append(("pllu_low.shl_r",
                               {"dst": dst, "src1": src2, "imm": shift_amt}))
                changed = True
                replaced = True
                reg_const.pop(dst, None)

            if not replaced:
                result.append((op_name, attrs))
                reg_const.pop(dst, None)

        else:
            if mnemonic in _WRITE_MNEMONICS and "dst" in attrs:
                reg_const.pop(attrs["dst"], None)
            result.append((op_name, attrs))

    return result, changed


def _mrule6_constant_fold(ops):
    """规则6: 常量折叠（add_r/sub_r/mul_r 两操作数均为已知常量）"""
    reg_const = {}  # reg -> int
    changed = False
    result = []

    for op_name, attrs in ops:
        mnemonic = _get_mnemonic(op_name)

        if _is_control_flow_barrier(mnemonic):
            reg_const.clear()
            result.append((op_name, attrs))
            continue

        if mnemonic == "load_imm" and "dst" in attrs and "imm" in attrs:
            reg_const[attrs["dst"]] = attrs["imm"]
            result.append((op_name, attrs))

        elif mnemonic in _FOLD_MNEMONICS and "dst" in attrs and "src1" in attrs and "src2" in attrs:
            dst = attrs["dst"]
            src1 = attrs["src1"]
            src2 = attrs["src2"]
            val1 = reg_const.get(src1)
            val2 = reg_const.get(src2)

            # 跳过自增/自减模式 (dst == src1 或 dst == src2)，
            # 这些通常是循环计数器，常量值仅在首次迭代有效
            if isinstance(val1, int) and isinstance(val2, int) and dst != src1 and dst != src2:
                if mnemonic == "add_r":
                    folded = val1 + val2
                elif mnemonic == "sub_r":
                    folded = val1 - val2
                elif mnemonic == "mul_r":
                    folded = val1 * val2
                else:
                    folded = None

                if folded is not None:
                    result.append(("pllu_low.load_imm",
                                   {"dst": dst, "imm": folded}))
                    changed = True
                    reg_const[dst] = folded
                    continue

            result.append((op_name, attrs))
            reg_const.pop(dst, None)

        else:
            if mnemonic in _WRITE_MNEMONICS and "dst" in attrs:
                reg_const.pop(attrs["dst"], None)
            result.append((op_name, attrs))

    return result, changed


# Module 版规则列表（与文本版相同顺序，跳过 Rule 4 仅标注注释）
_MODULE_RULES = [
    _mrule6_constant_fold,
    _mrule5_mul_to_shl,
    _mrule2_redundant_mac_config,
    _mrule3_double_swap_buffer,
    _mrule1_duplicate_load_imm,
    # Rule 4 (vec_add_zero) 跳过：仅添加注释标记，Module 版无法表示注释
]


def peephole_module(module):
    """对 MLIR Module 执行 Peephole 优化，返回优化后的新 Module

    与 peephole_optimize（文本版）功能等价，但直接操作 Module 对象，
    无需 text→Module→text 往返转换。

    Args:
        module: 包含 pllu_low.* ops 的 MLIR Module

    Returns:
        优化后的新 MLIR Module
    """
    ctx = module.context

    # Step 1: 提取 ops 到中间表示
    func_name, ops = _extract_op_list(module)

    # Step 2: 固定点迭代
    for _ in range(_MAX_PASSES):
        any_changed = False
        for rule_fn in _MODULE_RULES:
            ops, changed = rule_fn(ops)
            if changed:
                any_changed = True
        if not any_changed:
            break

    # Step 3: 从 op list 构建新 Module
    return _build_module(ctx, func_name, ops)
