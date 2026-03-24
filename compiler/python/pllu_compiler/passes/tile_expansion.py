"""Pass 2: TileExpansion — 将带 tile attrs 的 PlluHigh ops 展开为循环结构

输入: 带 tile.* attributes 的 PlluHigh Module (来自 TileAnalysis)
输出: 展开后的 PlluHigh Module (含 tile_loop + tiled_gemm + store_tile_result)
"""
from mlir.ir import Module, InsertionPoint, IntegerAttr, Location

from pllu.dialects.pllu_high import (
    GemmOp, TileLoopOp, TileLoopEndOp, TiledGemmOp, StoreTileResultOp,
)
from pllu_compiler.core.l1_layout import MAC_WIDTH


def _get_tile_attr(op, name: str, default: int = 0) -> int:
    key = f"tile.{name}"
    if key in op.attributes:
        return IntegerAttr(op.attributes[key]).value
    return default


def _walk_ops(module):
    """遍历 module 中的 ops，处理 func.FuncOp 包装"""
    for op in module.body.operations:
        op_kind = str(op.operation.name) if hasattr(op, 'operation') else str(op.name)
        if op_kind == "func.func" and len(op.regions) > 0:
            yield from op.regions[0].blocks[0].operations
        else:
            yield op


def _expand_gemm(op, ip: InsertionPoint):
    """将带 tile attrs 的 GemmOp 展开为 tile_loop/tile_loop_end 配对 + tiled_gemm

    循环结构使用配对标记:
      TileLoopOp(dim="m") → body → TileLoopEndOp(dim="m")
      TileLoopOp(dim="k") → body → TileLoopEndOp(dim="k")

    K 维全展开（每个 K 块有不同的 is_first_k/is_last_k/DMA 策略）。
    M 维用 TileLoopOp/TileLoopEndOp 配对 + 单个模板 TiledGemmOp
    （M 循环体内 ops 相同，仅 m_offset 不同，由寄存器运算处理）。
    """
    k_tile = _get_tile_attr(op, "k_tile")
    k_tiles = _get_tile_attr(op, "k_tiles")
    k_remainder = _get_tile_attr(op, "k_remainder")
    m_tile = _get_tile_attr(op, "m_tile")
    m_tiles = _get_tile_attr(op, "m_tiles")
    m_remainder = _get_tile_attr(op, "m_remainder")
    precision = GemmOp.precision(op)

    if m_tiles == 1 and k_tiles == 1:
        # 无需循环，直接生成单个 TiledGemmOp
        with ip:
            TiledGemmOp.build(
                m_offset=0, k_offset=0,
                m_size=m_remainder, k_size=k_remainder,
                precision=precision, is_first_k=1, is_last_k=1,
            )
        return

    # M 外层循环（硬件循环，体内用寄存器运算 m_offset）
    if m_tiles > 1:
        with ip:
            TileLoopOp.build(dim="m", count=m_tiles, tile_size=m_tile, remainder=m_remainder)

    # K 维展开（标记循环范围，体内每块独立 TiledGemmOp，各有不同 is_first_k/is_last_k）
    if k_tiles > 1:
        with ip:
            TileLoopOp.build(dim="k", count=k_tiles, tile_size=k_tile, remainder=k_remainder)

    for k_idx in range(k_tiles):
        cur_k = k_remainder if k_idx == k_tiles - 1 else k_tile
        with ip:
            TiledGemmOp.build(
                m_offset=0,  # M 循环内由寄存器运算
                k_offset=k_idx * k_tile,
                m_size=m_tile,  # 模板值
                k_size=cur_k,
                precision=precision,
                is_first_k=1 if k_idx == 0 else 0,
                is_last_k=1 if k_idx == k_tiles - 1 else 0,
            )

    if k_tiles > 1:
        with ip:
            TileLoopEndOp.build(dim="k")

    # M 块写回 + M 循环结束
    if m_tiles > 1:
        with ip:
            StoreTileResultOp.build(m_offset=0, size=m_tile)
            TileLoopEndOp.build(dim="m")


def tile_expansion_pass(module: Module) -> Module:
    """遍历 module，展开带 tile attrs 的 GemmOp"""
    # 收集需要展开的 ops（不能在遍历中修改）
    ops_to_expand = []
    for op in _walk_ops(module):
        if GemmOp.isa(op) and "tile.k_tiles" in op.attributes:
            ops_to_expand.append(op)

    # 逐个展开（在 module 的 context 内构造新 op）
    with module.context, Location.unknown():
        for op in ops_to_expand:
            ip = InsertionPoint(op)
            _expand_gemm(op, ip)
            op.erase()

    return module
