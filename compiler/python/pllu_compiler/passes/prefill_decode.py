"""PlluHigh IR Prefill/Decode 特化 Pass

将通用 Transformer IR 特化为两个变体：
  - decode 变体 (seq_len=1)：保持原逻辑，函数名加 _decode 后缀
  - prefill 变体 (seq_len=N)：在 attention 相关 ops 前插入 layer_loop 占位，
                              函数名加 _prefill 后缀

参考: hardware_spec.md §3.2 (Prefill/Decode 模式), §4.5 (PlluHigh ops)
"""

import re


# ============================================================
# 文本接口（薄包装）
# ============================================================

def specialize_prefill_decode(
    high_ir: str,
    mode: str = "both",
) -> dict[str, str]:
    """PlluHigh IR Prefill/Decode 特化（文本接口，内部调用 Module 版）"""
    from mlir.ir import Context
    from pllu import register_pllu_dialects
    from pllu_compiler.backend.ir_format import simple_high_ir_to_module

    valid_modes = {"decode", "prefill", "both"}
    if mode not in valid_modes:
        raise ValueError(
            f"mode 参数不合法: {mode!r}，必须是 {valid_modes} 之一"
        )

    ctx = Context()
    register_pllu_dialects(ctx)

    if mode == "both":
        modes = ["decode", "prefill"]
    else:
        modes = [mode]

    result = {}
    for m in modes:
        high_module = simple_high_ir_to_module(ctx, high_ir)
        result_module = specialize_prefill_decode_module(high_module, mode=m)
        # 使用 generic assembly 输出（str(module)）
        result[m] = str(result_module)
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
