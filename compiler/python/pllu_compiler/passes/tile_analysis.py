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

    # 传递符号维度属性 (0=静态, >0=寄存器号)
    op.attributes["tile.m_symbolic"] = _i32_attr(GemmOp.m_symbolic(op))
    op.attributes["tile.k_symbolic"] = _i32_attr(GemmOp.k_symbolic(op))

    # 传递 DMA 方向属性 (用于 KV cache L2→L1 动态循环)
    op.attributes["tile.dma_direction"] = _i32_attr(GemmOp.dma_direction(op))
    op.attributes["tile.dma_base_sel"] = _i32_attr(GemmOp.dma_base_sel(op))


def _walk_ops(module):
    """遍历 module 中的 ops，处理 func.FuncOp 包装"""
    for op in module.body.operations:
        op_kind = str(op.operation.name) if hasattr(op, 'operation') else str(op.name)
        if op_kind == "func.func" and len(op.regions) > 0:
            yield from op.regions[0].blocks[0].operations
        else:
            yield op


def tile_analysis_pass(module: Module, layout: L1Layout | None = None,
                       num_pllus: int = 0) -> Module:
    """遍历 module 中所有 ops，为 gemm 类 ops 附加分块信息

    Args:
        num_pllus: 当 > 0 时，M-tiling 基于 n/num_pllus (per-PLLU 输出行数)
                   而非 GemmOp.m (seq_len)。用于分布式 matmul。
    """
    if layout is None:
        layout = L1Layout()

    with module.context:
        for op in _walk_ops(module):
            if GemmOp.isa(op):
                k = GemmOp.k(op)
                precision = GemmOp.precision(op)
                if num_pllus > 0:
                    # 分布式 matmul: M-tiling 基于 per-PLLU 输出行数
                    n_local = GemmOp.n(op) // num_pllus
                    _attach_tile_attrs(op, k, n_local, precision, layout)
                else:
                    _attach_tile_attrs(op, k, GemmOp.m(op), precision, layout)

    return module
