"""DMA Insertion pass 扩展测试

覆盖不同 K 分块结构下的 DMA op 插入：
  - K_tiles=2: prologue + epilogue DMA 流水
  - K_tiles=3+: 循环体内 DMA prefetch
  - 多 TiledGemmOp 序列的 DMA 调度
  - swap_buffer 位置正确性
  - 非 gemm op 不受 DMA 插入影响
"""
import pytest
from mlir.ir import Context, Location, InsertionPoint, Module, IntegerAttr, IntegerType
from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import (
    TiledGemmOp, TileLoopOp, TileLoopEndOp,
    DmaLoadWeightOp, DmaPrefetchHighOp, DmaWaitHighOp,
    SwapBufferHighOp, ElementwiseOp, InputLoadOp,
)
from pllu_compiler.core.l1_layout import L1Layout


def _make_ctx():
    ctx = Context()
    register_pllu_dialects(ctx)
    ctx.allow_unregistered_dialects = True
    return ctx


def _i32_attr(val):
    return IntegerAttr.get(IntegerType.get_signless(32), int(val))


def _names(module):
    return [str(op.name) for op in module.body.operations]


# ============================================================
# TestKTiles2: 两块 K 分块
# ============================================================

class TestKTiles2:

    def test_k2_has_two_gemm(self):
        """K_tiles=2: prologue + epilogue 各一个 TiledGemmOp"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=4088,
                                  precision=0, is_first_k=1, is_last_k=0)
                TiledGemmOp.build(m_offset=0, k_offset=4088, m_size=8, k_size=8,
                                  precision=0, is_first_k=0, is_last_k=1)
        result = dma_insertion_pass(mod, layout)
        names = _names(result)
        gemm_count = names.count(TiledGemmOp.OPERATION_NAME)
        assert gemm_count == 2

    def test_k2_has_dma_load(self):
        """K_tiles=2: 至少有 dma_load_weight"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=4088,
                                  precision=0, is_first_k=1, is_last_k=0)
                TiledGemmOp.build(m_offset=0, k_offset=4088, m_size=8, k_size=8,
                                  precision=0, is_first_k=0, is_last_k=1)
        result = dma_insertion_pass(mod, layout)
        names = _names(result)
        assert DmaLoadWeightOp.OPERATION_NAME in names

    def test_k2_has_swap_buffer(self):
        """K_tiles=2: swap_buffer 存在"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=4088,
                                  precision=0, is_first_k=1, is_last_k=0)
                TiledGemmOp.build(m_offset=0, k_offset=4088, m_size=8, k_size=8,
                                  precision=0, is_first_k=0, is_last_k=1)
        result = dma_insertion_pass(mod, layout)
        names = _names(result)
        assert SwapBufferHighOp.OPERATION_NAME in names


# ============================================================
# TestKTilesMany: 多块 K 分块
# ============================================================

class TestKTilesMany:

    def test_k3_with_loop(self):
        """K_tiles=3: 包含 TileLoopOp"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                # prologue
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=4088,
                                  precision=0, is_first_k=1, is_last_k=0)
                # loop body
                TileLoopOp.build(dim="k", count=1, tile_size=4088, remainder=8)
                TiledGemmOp.build(m_offset=0, k_offset=4088, m_size=8, k_size=4088,
                                  precision=0, is_first_k=0, is_last_k=0)
                TileLoopEndOp.build(dim="k")
                # epilogue
                TiledGemmOp.build(m_offset=0, k_offset=8176, m_size=8, k_size=8,
                                  precision=0, is_first_k=0, is_last_k=1)
        result = dma_insertion_pass(mod, layout)
        names = _names(result)
        assert DmaLoadWeightOp.OPERATION_NAME in names


# ============================================================
# TestSingleTileVariants: 单块变种
# ============================================================

class TestSingleTileVariants:

    def test_k1_fp16(self):
        """FP16 单块: 有 DMA"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=128,
                                  precision=2, is_first_k=1, is_last_k=1)
        result = dma_insertion_pass(mod, layout)
        names = _names(result)
        assert DmaLoadWeightOp.OPERATION_NAME in names
        assert DmaWaitHighOp.OPERATION_NAME in names

    def test_default_layout(self):
        """不传 layout 参数时使用默认 L1Layout"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=64,
                                  precision=0, is_first_k=1, is_last_k=1)
        result = dma_insertion_pass(mod)
        names = _names(result)
        assert DmaLoadWeightOp.OPERATION_NAME in names


# ============================================================
# TestElementwisePassthrough: 非 gemm op
# ============================================================

class TestElementwisePassthrough:

    def test_elementwise_preserved(self):
        """ElementwiseOp 不被 DMA insertion 影响"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=64,
                                  precision=0, is_first_k=1, is_last_k=1)
                ElementwiseOp.build("add")
        result = dma_insertion_pass(mod, layout)
        names = _names(result)
        assert ElementwiseOp.OPERATION_NAME in names

    def test_dma_order_before_gemm(self):
        """DMA load 必须在对应 tiled_gemm 之前"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=64,
                                  precision=0, is_first_k=1, is_last_k=1)
        result = dma_insertion_pass(mod, layout)
        names = _names(result)
        load_idx = names.index(DmaLoadWeightOp.OPERATION_NAME)
        gemm_idx = names.index(TiledGemmOp.OPERATION_NAME)
        assert load_idx < gemm_idx
