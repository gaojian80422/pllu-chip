"""DmaInsertion pass 测试 — 插入 DMA ops 并安排双缓冲流水"""
import pytest
from mlir.ir import Context, Location, InsertionPoint, Module, IntegerAttr, IntegerType
from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import (
    TiledGemmOp, TileLoopOp, DmaLoadWeightOp, DmaPrefetchHighOp,
    DmaWaitHighOp, SwapBufferHighOp, ElementwiseOp,
)


def _make_ctx():
    ctx = Context()
    register_pllu_dialects(ctx)
    ctx.allow_unregistered_dialects = True
    return ctx


def _i32_attr(val):
    return IntegerAttr.get(IntegerType.get_signless(32), int(val))


def _names(module):
    """返回 module 顶层 ops 的名称列表"""
    return [str(op.name) for op in module.body.operations]


class TestSingleTileSyncDma:
    """单 K 块: dma_load_weight → dma_wait_high → tiled_gemm"""

    def test_single_tile_has_dma(self):
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=64,
                                  precision=0, is_first_k=1, is_last_k=1)
        result = dma_insertion_pass(mod, layout)
        names = _names(result)
        # 必须包含 dma_load_weight 和 dma_wait_high
        assert DmaLoadWeightOp.OPERATION_NAME in names
        assert DmaWaitHighOp.OPERATION_NAME in names
        # 顺序: dma_load_weight → dma_wait_high → tiled_gemm
        dma_idx = names.index(DmaLoadWeightOp.OPERATION_NAME)
        wait_idx = names.index(DmaWaitHighOp.OPERATION_NAME)
        gemm_idx = names.index(TiledGemmOp.OPERATION_NAME)
        assert dma_idx < wait_idx < gemm_idx

    def test_single_tile_no_prefetch(self):
        """单块不需要 prefetch 和 swap"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=64,
                                  precision=0, is_first_k=1, is_last_k=1)
        result = dma_insertion_pass(mod, layout)
        names = _names(result)
        assert DmaPrefetchHighOp.OPERATION_NAME not in names
        assert SwapBufferHighOp.OPERATION_NAME not in names


class TestTwoTilePipeline:
    """2 K 块: 冷启动 + 流水"""

    def test_has_prefetch_and_swap(self):
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                # 模拟 TileExpansion 的输出: 2 个 TiledGemmOp
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=511,
                                  precision=0, is_first_k=1, is_last_k=0)
                TiledGemmOp.build(m_offset=0, k_offset=511, m_size=8, k_size=385,
                                  precision=0, is_first_k=0, is_last_k=1)
        result = dma_insertion_pass(mod, layout)
        names = _names(result)
        assert DmaLoadWeightOp.OPERATION_NAME in names
        assert DmaPrefetchHighOp.OPERATION_NAME in names
        assert SwapBufferHighOp.OPERATION_NAME in names
        assert names.count(DmaWaitHighOp.OPERATION_NAME) >= 2

    def test_two_tile_order(self):
        """验证两块的顺序: load → wait → gemm[0] → prefetch → wait → swap → gemm[1]"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=511,
                                  precision=0, is_first_k=1, is_last_k=0)
                TiledGemmOp.build(m_offset=0, k_offset=511, m_size=8, k_size=385,
                                  precision=0, is_first_k=0, is_last_k=1)
        result = dma_insertion_pass(mod, layout)
        names = _names(result)
        load_idx = names.index(DmaLoadWeightOp.OPERATION_NAME)
        first_wait_idx = names.index(DmaWaitHighOp.OPERATION_NAME)
        prefetch_idx = names.index(DmaPrefetchHighOp.OPERATION_NAME)
        swap_idx = names.index(SwapBufferHighOp.OPERATION_NAME)
        gemm_indices = [i for i, n in enumerate(names) if n == TiledGemmOp.OPERATION_NAME]
        assert len(gemm_indices) == 2
        # 冷启动: load → wait → gemm[0]
        assert load_idx < first_wait_idx < gemm_indices[0]
        # 流水: prefetch 在 gemm[0] 之前或之后皆可，但 wait+swap 在 gemm[1] 之前
        assert swap_idx < gemm_indices[1]


class TestThreeTilePipeline:
    """3 K 块: 冷启动 + 2轮流水"""

    def test_three_tiles_wait_count(self):
        """3块需要 >= 3 个 dma_wait"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=400,
                                  precision=0, is_first_k=1, is_last_k=0)
                TiledGemmOp.build(m_offset=0, k_offset=400, m_size=8, k_size=400,
                                  precision=0, is_first_k=0, is_last_k=0)
                TiledGemmOp.build(m_offset=0, k_offset=800, m_size=8, k_size=200,
                                  precision=0, is_first_k=0, is_last_k=1)
        result = dma_insertion_pass(mod, layout)
        names = _names(result)
        # 冷启动 1 次 wait + 流水 2 次 wait
        assert names.count(DmaWaitHighOp.OPERATION_NAME) >= 3
        assert names.count(DmaPrefetchHighOp.OPERATION_NAME) >= 2
        assert names.count(SwapBufferHighOp.OPERATION_NAME) >= 2


class TestNonGemmPassthrough:
    """非 gemm ops 不插入 DMA"""

    def test_elementwise_no_dma(self):
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                ElementwiseOp.build("add")
        result = dma_insertion_pass(mod, L1Layout())
        names = _names(result)
        assert DmaLoadWeightOp.OPERATION_NAME not in names
        assert DmaPrefetchHighOp.OPERATION_NAME not in names
        assert DmaWaitHighOp.OPERATION_NAME not in names

    def test_empty_module(self):
        """空 module 不报错"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        with _make_ctx(), Location.unknown():
            mod = Module.create()
        result = dma_insertion_pass(mod, L1Layout())
        assert result is not None
        assert _names(result) == []


class TestDefaultLayout:
    """不传 layout 时使用默认 L1Layout"""

    def test_no_layout_arg(self):
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=64,
                                  precision=0, is_first_k=1, is_last_k=1)
        result = dma_insertion_pass(mod)
        names = _names(result)
        assert DmaLoadWeightOp.OPERATION_NAME in names
        assert DmaWaitHighOp.OPERATION_NAME in names


class TestMultiProjection:
    """多个独立投影（每个各有自己的 DMA 冷启动）"""

    def test_two_projections_each_has_load(self):
        """两个不相关的投影（各自 is_first_k=1, is_last_k=1）各生成独立 dma_load"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                # 投影 A
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=64,
                                  precision=0, is_first_k=1, is_last_k=1)
                # 投影 B
                TiledGemmOp.build(m_offset=0, k_offset=64, m_size=8, k_size=64,
                                  precision=0, is_first_k=1, is_last_k=1)
        result = dma_insertion_pass(mod, layout)
        names = _names(result)
        # 每个投影一个 dma_load_weight
        assert names.count(DmaLoadWeightOp.OPERATION_NAME) == 2
        assert names.count(DmaWaitHighOp.OPERATION_NAME) == 2
