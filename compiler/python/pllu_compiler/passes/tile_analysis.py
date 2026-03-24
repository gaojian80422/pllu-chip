"""Pass 1: TileAnalysis — 分析每个 op 的维度，计算分块参数

输入: PlluHigh Module
输出: 同一 Module，gemm 类 ops 附加 tile.* attributes
"""
from mlir.ir import IntegerAttr, IntegerType, Module

from pllu.dialects.pllu_high import (
    GemmOp, AttentionOp, FfnOp, MoeFfnOp,
)
from pllu_compiler.core.l1_layout import L1Layout


def _i32_attr(val):
    return IntegerAttr.get(IntegerType.get_signless(32), int(val))


def _attach_tile_attrs(op, k: int, m: int, precision: int, layout: L1Layout):
    """给 op 附加 tile.* attributes"""
    k_result = layout.compute_k_tiling(k, precision)
    m_result = layout.compute_m_tiling(m)

    op.attributes["tile.k_tile"] = _i32_attr(k_result.k_tile)
    op.attributes["tile.k_tiles"] = _i32_attr(k_result.k_tiles)
    op.attributes["tile.k_remainder"] = _i32_attr(k_result.k_remainder)
    op.attributes["tile.weight_bytes_per_tile"] = _i32_attr(k_result.weight_bytes_per_tile)
    op.attributes["tile.m_tile"] = _i32_attr(m_result.m_tile)
    op.attributes["tile.m_tiles"] = _i32_attr(m_result.m_tiles)
    op.attributes["tile.m_remainder"] = _i32_attr(m_result.m_remainder)


def _walk_ops(module):
    """遍历 module 中的 ops，处理 func.FuncOp 包装"""
    for op in module.body.operations:
        op_kind = str(op.operation.name) if hasattr(op, 'operation') else str(op.name)
        if op_kind == "func.func" and len(op.regions) > 0:
            yield from op.regions[0].blocks[0].operations
        else:
            yield op


def tile_analysis_pass(module: Module, layout: L1Layout | None = None) -> Module:
    """遍历 module 中所有 ops，为 gemm 类 ops 附加分块信息"""
    if layout is None:
        layout = L1Layout()

    with module.context:
        for op in _walk_ops(module):
            if GemmOp.isa(op):
                _attach_tile_attrs(op, GemmOp.k(op), GemmOp.m(op), GemmOp.precision(op), layout)
            # AttentionOp 和 FfnOp: TileExpansion 先分解为多个 GemmOp 再分块

    return module
