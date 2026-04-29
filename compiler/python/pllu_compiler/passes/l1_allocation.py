"""Pass 3: L1Allocation — 为每个 op 分配 L1 地址

输入: 展开后的 PlluHigh Module (含 TiledGemmOp 等)
输出: 每个 op 附加 l1.* 地址 attributes
"""
from mlir.ir import Module, IntegerAttr, IntegerType

from pllu.dialects.pllu_high import (
    TiledGemmOp, ElementwiseOp, BiasAddOp, ActivationOp, SoftmaxOp,
    RmsNormOp, LayerNormOp, ReduceHighOp, StoreTileResultOp,
)
from pllu_compiler.core.l1_layout import L1Layout


def _i32_attr(val):
    return IntegerAttr.get(IntegerType.get_signless(32), int(val))


def _walk_ops(module):
    """遍历 module 中的 ops，处理 func.FuncOp 包装"""
    for op in module.body.operations:
        op_kind = str(op.operation.name) if hasattr(op, 'operation') else str(op.name)
        if op_kind == "func.func" and len(op.regions) > 0:
            yield from op.regions[0].blocks[0].operations
        else:
            yield op


def l1_allocation_pass(module: Module, layout: L1Layout | None = None) -> Module:
    """遍历 module，为每个 op 附加 L1 地址 attributes"""
    if layout is None:
        layout = L1Layout()

    with module.context:
        lut_index = 0
        for op in _walk_ops(module):
            if TiledGemmOp.isa(op):
                op.attributes["l1.weight_addr"] = _i32_attr(layout.weight_start)
                op.attributes["l1.activation_addr"] = _i32_attr(layout.activation_start)
                op.attributes["l1.output_addr"] = _i32_attr(layout.output_start)

            elif ElementwiseOp.isa(op) or BiasAddOp.isa(op):
                op.attributes["l1.input_addr"] = _i32_attr(layout.output_start)
                op.attributes["l1.output_addr"] = _i32_attr(layout.output_start)

            elif ActivationOp.isa(op):
                op.attributes["l1.input_addr"] = _i32_attr(layout.output_start)
                op.attributes["l1.output_addr"] = _i32_attr(layout.output_start)
                op.attributes["l1.lut_addr"] = _i32_attr(layout.lut_addr_for(lut_index))
                lut_index += 1

            elif SoftmaxOp.isa(op):
                # Softmax 内部 lower 为 exp + reciprocal 两次 SET_LUT, 占两个 LUT slot
                op.attributes["l1.input_addr"] = _i32_attr(layout.output_start)
                op.attributes["l1.output_addr"] = _i32_attr(layout.output_start)
                op.attributes["l1.lut_addr"] = _i32_attr(layout.lut_addr_for(lut_index))
                op.attributes["l1.lut_addr_2"] = _i32_attr(layout.lut_addr_for(lut_index + 1))
                lut_index += 2

            elif RmsNormOp.isa(op) or LayerNormOp.isa(op):
                op.attributes["l1.input_addr"] = _i32_attr(layout.output_start)
                op.attributes["l1.output_addr"] = _i32_attr(layout.output_start)
                op.attributes["l1.lut_addr"] = _i32_attr(layout.lut_addr_for(lut_index))
                lut_index += 1

            elif ReduceHighOp.isa(op):
                op.attributes["l1.input_addr"] = _i32_attr(layout.output_start)
                op.attributes["l1.output_addr"] = _i32_attr(layout.output_start)

            elif StoreTileResultOp.isa(op):
                op.attributes["l1.src_addr"] = _i32_attr(layout.output_start)
                op.attributes["l1.dst_addr"] = _i32_attr(layout.activation_start)

    return module
