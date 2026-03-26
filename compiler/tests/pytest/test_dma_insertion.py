"""DmaInsertion pass 测试 — 按 K 结构（prologue/loop/epilogue）插入 DMA ops

测试输入手动构造 TiledGemmOp 序列，带正确的 is_first_k/is_last_k 标志
和 TileLoopOp/TileLoopEndOp 标记（对应 K 硬件循环结构）。
"""
import pytest
from mlir.ir import Context, Location, InsertionPoint, Module, IntegerAttr, IntegerType, StringAttr
from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import (
    TiledGemmOp, TileLoopOp, TileLoopEndOp,
    DmaLoadWeightOp, DmaPrefetchHighOp,
    DmaWaitHighOp, SwapBufferHighOp, ElementwiseOp,
    InputLoadOp,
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


# ============================================================
# K_tiles=1: 单块
# ============================================================

class TestSingleTile:
    """K_tiles=1: is_first_k=1, is_last_k=1 — 前插 dma_load + dma_wait"""

    def test_k1_has_load_wait(self):
        """单块: 生成 dma_load_weight + dma_wait_high 在 tiled_gemm 前"""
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
        assert DmaLoadWeightOp.OPERATION_NAME in names
        assert DmaWaitHighOp.OPERATION_NAME in names
        # 顺序: dma_load_weight → dma_wait_high → tiled_gemm
        load_idx = names.index(DmaLoadWeightOp.OPERATION_NAME)
        wait_idx = names.index(DmaWaitHighOp.OPERATION_NAME)
        gemm_idx = names.index(TiledGemmOp.OPERATION_NAME)
        assert load_idx < wait_idx < gemm_idx

    def test_k1_no_prefetch_has_swap(self):
        """单块: 不生成 dma_prefetch，但有 swap_buffer (DMA侧→计算侧)"""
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
        # prologue DMA 后需要 swap_buffer 使计算侧能读取 DMA 加载的数据
        assert SwapBufferHighOp.OPERATION_NAME in names

    def test_k1_default_layout(self):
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
        assert DmaWaitHighOp.OPERATION_NAME in names


# ============================================================
# K_tiles=2: prologue + epilogue，无 K 循环
# ============================================================

class TestTwoTiles:
    """K_tiles=2: prologue 有 load+wait，epilogue 前有 prefetch+wait+swap"""

    def test_k2_prologue_has_load_wait(self):
        """两块: prologue(is_first_k=1) 生成 dma_load + dma_wait"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                # prologue
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=511,
                                  precision=0, is_first_k=1, is_last_k=0)
                # epilogue
                TiledGemmOp.build(m_offset=0, k_offset=511, m_size=8, k_size=385,
                                  precision=0, is_first_k=0, is_last_k=1)
        result = dma_insertion_pass(mod, layout)
        names = _names(result)
        assert DmaLoadWeightOp.OPERATION_NAME in names
        assert DmaWaitHighOp.OPERATION_NAME in names

    def test_k2_epilogue_has_prefetch_wait_swap(self):
        """两块: epilogue(is_last_k=1) 前生成 prefetch + dma_wait + swap"""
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
        assert DmaPrefetchHighOp.OPERATION_NAME in names
        assert SwapBufferHighOp.OPERATION_NAME in names
        assert names.count(DmaWaitHighOp.OPERATION_NAME) >= 2

    def test_k2_order(self):
        """验证两块顺序: load→wait→gemm[0]→prefetch→wait→swap→gemm[1]"""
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
        gemm_indices = [i for i, n in enumerate(names) if n == TiledGemmOp.OPERATION_NAME]
        prefetch_idx = names.index(DmaPrefetchHighOp.OPERATION_NAME)
        swap_idx = names.index(SwapBufferHighOp.OPERATION_NAME)
        assert len(gemm_indices) == 2
        # prologue: load 在 gemm[0] 前
        assert load_idx < gemm_indices[0]
        # epilogue: prefetch + swap 在 gemm[1] 前
        assert prefetch_idx < gemm_indices[1]
        assert swap_idx < gemm_indices[1]


# ============================================================
# K_tiles>=3: prologue + TileLoopOp(k) + loop body + TileLoopEndOp(k) + epilogue
# ============================================================

class TestThreePlusTiles:
    """K_tiles>=3: loop body 前有 prefetch，后有 wait+swap；epilogue 前有 prefetch+wait+swap"""

    def _make_k3_module(self):
        """构造 K_tiles=3 的模块结构:
        TiledGemmOp(is_first_k=1)
        TileLoopOp(dim="k", count=1)
        TiledGemmOp(is_first_k=0, is_last_k=0)
        TileLoopEndOp(dim="k")
        TiledGemmOp(is_last_k=1)
        """
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                # prologue
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=400,
                                  precision=0, is_first_k=1, is_last_k=0)
                # K loop (count=1, body = 1 TiledGemmOp)
                TileLoopOp.build(dim="k", count=1, tile_size=400, remainder=200)
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=400,
                                  precision=0, is_first_k=0, is_last_k=0)
                TileLoopEndOp.build(dim="k")
                # epilogue
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=200,
                                  precision=0, is_first_k=0, is_last_k=1)
        return mod

    def test_k3_loop_body_has_prefetch(self):
        """loop body TiledGemmOp 前有 dma_prefetch"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        mod = self._make_k3_module()
        result = dma_insertion_pass(mod, L1Layout())
        names = _names(result)
        assert DmaPrefetchHighOp.OPERATION_NAME in names

    def test_k3_loop_body_has_wait_swap_after(self):
        """loop body TiledGemmOp 后有 dma_wait + swap_buffer"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        mod = self._make_k3_module()
        result = dma_insertion_pass(mod, L1Layout())
        names = _names(result)
        assert DmaWaitHighOp.OPERATION_NAME in names
        assert SwapBufferHighOp.OPERATION_NAME in names

    def test_k3_epilogue_has_prefetch_wait_swap(self):
        """epilogue(is_last_k=1) 前有 prefetch + wait + swap"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        mod = self._make_k3_module()
        result = dma_insertion_pass(mod, L1Layout())
        names = _names(result)
        # 总计: prologue 有 1 load, loop body 有 1 prefetch + wait + swap,
        #        epilogue 有 1 prefetch + wait + swap → 共 2 prefetch, 2+ wait, 2 swap
        assert names.count(DmaPrefetchHighOp.OPERATION_NAME) >= 2
        assert names.count(DmaWaitHighOp.OPERATION_NAME) >= 2
        assert names.count(SwapBufferHighOp.OPERATION_NAME) >= 2

    def test_k3_prologue_has_load_wait(self):
        """prologue(is_first_k=1) 生成 dma_load + dma_wait"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        mod = self._make_k3_module()
        result = dma_insertion_pass(mod, L1Layout())
        names = _names(result)
        assert DmaLoadWeightOp.OPERATION_NAME in names
        # load 在所有 gemm 之前
        load_idx = names.index(DmaLoadWeightOp.OPERATION_NAME)
        first_gemm_idx = names.index(TiledGemmOp.OPERATION_NAME)
        assert load_idx < first_gemm_idx

    def test_k8_structure(self):
        """K_tiles=8: prologue + loop(count=6) + epilogue"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                # prologue
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=512,
                                  precision=0, is_first_k=1, is_last_k=0)
                # K loop (count=6, body = 1 TiledGemmOp)
                TileLoopOp.build(dim="k", count=6, tile_size=512, remainder=384)
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=512,
                                  precision=0, is_first_k=0, is_last_k=0)
                TileLoopEndOp.build(dim="k")
                # epilogue
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=384,
                                  precision=0, is_first_k=0, is_last_k=1)
        result = dma_insertion_pass(mod, L1Layout())
        names = _names(result)
        # 必须有 load (prologue) + prefetch (loop body + epilogue) + swap
        assert DmaLoadWeightOp.OPERATION_NAME in names
        assert DmaPrefetchHighOp.OPERATION_NAME in names
        assert SwapBufferHighOp.OPERATION_NAME in names
        assert DmaWaitHighOp.OPERATION_NAME in names


# ============================================================
# 非 Gemm ops 直通
# ============================================================

class TestNonGemm:
    """非 gemm ops 不插入 DMA，原样通过"""

    def test_passthrough_elementwise(self):
        """ElementwiseOp 不受 DmaInsertion 影响"""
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
        assert SwapBufferHighOp.OPERATION_NAME not in names

    def test_empty_module(self):
        """空 module 不报错"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        with _make_ctx(), Location.unknown():
            mod = Module.create()
        result = dma_insertion_pass(mod, L1Layout())
        assert result is not None
        assert _names(result) == []


# ============================================================
# 多投影独立性
# ============================================================

class TestMultiProjection:
    """多个独立投影各有自己的 DMA 冷启动"""

    def test_two_single_tile_projections(self):
        """两个单块投影各自生成独立 dma_load"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                # 投影 A (proj_idx=0)
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=64,
                                  precision=0, is_first_k=1, is_last_k=1, proj_idx=0)
                # 投影 B (proj_idx=1)
                TiledGemmOp.build(m_offset=0, k_offset=64, m_size=8, k_size=64,
                                  precision=0, is_first_k=1, is_last_k=1, proj_idx=1)
        result = dma_insertion_pass(mod, layout)
        names = _names(result)
        # 每个投影一个 dma_load_weight
        assert names.count(DmaLoadWeightOp.OPERATION_NAME) == 2
        assert names.count(DmaWaitHighOp.OPERATION_NAME) == 2

    def test_two_two_tile_projections(self):
        """两个两块投影各自有 load + prefetch"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                # 投影 A: 两块
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=511,
                                  precision=0, is_first_k=1, is_last_k=0, proj_idx=0)
                TiledGemmOp.build(m_offset=0, k_offset=511, m_size=8, k_size=385,
                                  precision=0, is_first_k=0, is_last_k=1, proj_idx=0)
                # 投影 B: 两块
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=511,
                                  precision=0, is_first_k=1, is_last_k=0, proj_idx=1)
                TiledGemmOp.build(m_offset=0, k_offset=511, m_size=8, k_size=385,
                                  precision=0, is_first_k=0, is_last_k=1, proj_idx=1)
        result = dma_insertion_pass(mod, layout)
        names = _names(result)
        # 每个投影一个 dma_load + 一个 prefetch
        assert names.count(DmaLoadWeightOp.OPERATION_NAME) == 2
        assert names.count(DmaPrefetchHighOp.OPERATION_NAME) == 2


# ============================================================
# InputLoadOp 插入测试 (分布式 matmul L2→L1 输入加载)
# ============================================================

class TestInputLoadInsertion:
    """InputLoadOp 应在每个 K-tile 的权重 DMA 前插入"""

    def test_k1_input_load_before_weight_load(self):
        """单块: InputLoadOp 在 DmaLoadWeightOp 前"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=64,
                                  precision=2, is_first_k=1, is_last_k=1)
        result = dma_insertion_pass(mod, layout)
        names = _names(result)
        assert InputLoadOp.OPERATION_NAME in names
        il_idx = names.index(InputLoadOp.OPERATION_NAME)
        load_idx = names.index(DmaLoadWeightOp.OPERATION_NAME)
        assert il_idx < load_idx, "InputLoadOp must precede DmaLoadWeightOp"

    def test_k1_input_load_size(self):
        """InputLoadOp size = k_size * 2 (FP16 bytes)"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=64,
                                  precision=2, is_first_k=1, is_last_k=1)
        result = dma_insertion_pass(mod, layout)
        ops = list(result.body.operations)
        input_loads = [op for op in ops if InputLoadOp.isa(op)]
        assert len(input_loads) == 1
        assert InputLoadOp.size(input_loads[0]) == 64 * 2  # FP16

    def test_k2_input_load_per_tile(self):
        """两块: 每个 K-tile 一个 InputLoadOp"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=511,
                                  precision=2, is_first_k=1, is_last_k=0)
                TiledGemmOp.build(m_offset=0, k_offset=511, m_size=8, k_size=385,
                                  precision=2, is_first_k=0, is_last_k=1)
        result = dma_insertion_pass(mod, layout)
        names = _names(result)
        assert names.count(InputLoadOp.OPERATION_NAME) == 2

    def test_k3_input_load_in_loop_body(self):
        """三块: loop body 中也有 InputLoadOp"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=400,
                                  precision=2, is_first_k=1, is_last_k=0)
                TileLoopOp.build(dim="k", count=1, tile_size=400, remainder=200)
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=400,
                                  precision=2, is_first_k=0, is_last_k=0)
                TileLoopEndOp.build(dim="k")
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=200,
                                  precision=2, is_first_k=0, is_last_k=1)
        result = dma_insertion_pass(mod, L1Layout())
        names = _names(result)
        # 3 tiles → 3 InputLoadOps
        assert names.count(InputLoadOp.OPERATION_NAME) == 3

    def test_symbolic_gemm_skips_generic_dma_wrapper(self):
        """symbolic gemm 由 lowering 自己发 DMA，dma_insertion 不应再包 generic DMA。"""
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                InputLoadOp.build(l2_offset=0, size=1024, kv_read=1)
                gemm = TiledGemmOp.build(
                    m_offset=0, k_offset=0, m_size=8, k_size=64,
                    precision=2, is_first_k=1, is_last_k=1, proj_idx=3,
                )
                gemm.attributes["symbolic_reg"] = _i32_attr(2)
                gemm.attributes["symbolic_dim"] = StringAttr.get("m")
                gemm.attributes["dma_direction"] = _i32_attr(2)
                gemm.attributes["dma_base_sel"] = _i32_attr(1)
        result = dma_insertion_pass(mod, L1Layout())
        names = _names(result)
        assert names.count(InputLoadOp.OPERATION_NAME) == 1
        assert DmaLoadWeightOp.OPERATION_NAME not in names
        assert DmaPrefetchHighOp.OPERATION_NAME not in names
        assert DmaWaitHighOp.OPERATION_NAME not in names
        assert SwapBufferHighOp.OPERATION_NAME not in names
