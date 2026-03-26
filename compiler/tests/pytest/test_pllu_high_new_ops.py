"""PlluHigh 新增 ops 构造与属性读取测试"""
import pytest
from mlir.ir import Context, Location, InsertionPoint, Module
from pllu import register_pllu_dialects


def _make_ctx():
    ctx = Context()
    register_pllu_dialects(ctx)
    ctx.allow_unregistered_dialects = True
    return ctx


class TestTileLoopOp:
    def test_build_and_read(self):
        from pllu.dialects.pllu_high import TileLoopOp
        with _make_ctx(), Location.unknown():
            m = Module.create()
            with InsertionPoint(m.body):
                op = TileLoopOp.build(dim="k", count=2, tile_size=511, remainder=385)
            assert TileLoopOp.isa(op)
            assert TileLoopOp.dim(op) == "k"
            assert TileLoopOp.count(op) == 2
            assert TileLoopOp.tile_size(op) == 511
            assert TileLoopOp.remainder(op) == 385

    def test_m_dim(self):
        from pllu.dialects.pllu_high import TileLoopOp
        with _make_ctx(), Location.unknown():
            m = Module.create()
            with InsertionPoint(m.body):
                op = TileLoopOp.build(dim="m", count=4, tile_size=8, remainder=6)
            assert TileLoopOp.dim(op) == "m"
            assert TileLoopOp.count(op) == 4


class TestTileLoopEndOp:
    def test_build_and_read(self):
        from pllu.dialects.pllu_high import TileLoopEndOp
        with _make_ctx(), Location.unknown():
            m = Module.create()
            with InsertionPoint(m.body):
                op = TileLoopEndOp.build(dim="k")
            assert TileLoopEndOp.isa(op)
            assert TileLoopEndOp.dim(op) == "k"

    def test_m_dim(self):
        from pllu.dialects.pllu_high import TileLoopEndOp
        with _make_ctx(), Location.unknown():
            m = Module.create()
            with InsertionPoint(m.body):
                op = TileLoopEndOp.build(dim="m")
            assert TileLoopEndOp.dim(op) == "m"


class TestTiledGemmOp:
    def test_build_and_read(self):
        from pllu.dialects.pllu_high import TiledGemmOp
        with _make_ctx(), Location.unknown():
            m = Module.create()
            with InsertionPoint(m.body):
                op = TiledGemmOp.build(
                    m_offset=0, k_offset=0, m_size=8, k_size=511,
                    precision=0, is_first_k=1, is_last_k=0,
                )
            assert TiledGemmOp.isa(op)
            assert TiledGemmOp.m_offset(op) == 0
            assert TiledGemmOp.k_offset(op) == 0
            assert TiledGemmOp.m_size(op) == 8
            assert TiledGemmOp.k_size(op) == 511
            assert TiledGemmOp.precision(op) == 0
            assert TiledGemmOp.is_first_k(op) == 1
            assert TiledGemmOp.is_last_k(op) == 0

    def test_last_k_tile(self):
        from pllu.dialects.pllu_high import TiledGemmOp
        with _make_ctx(), Location.unknown():
            m = Module.create()
            with InsertionPoint(m.body):
                op = TiledGemmOp.build(
                    m_offset=8, k_offset=511, m_size=6, k_size=385,
                    precision=1, is_first_k=0, is_last_k=1,
                )
            assert TiledGemmOp.m_offset(op) == 8
            assert TiledGemmOp.k_offset(op) == 511
            assert TiledGemmOp.is_last_k(op) == 1
            assert TiledGemmOp.precision(op) == 1

    def test_proj_idx(self):
        from pllu.dialects.pllu_high import TiledGemmOp
        with _make_ctx(), Location.unknown():
            m = Module.create()
            with InsertionPoint(m.body):
                op = TiledGemmOp.build(
                    m_offset=0, k_offset=0, m_size=8, k_size=64,
                    precision=0, is_first_k=1, is_last_k=1, proj_idx=5,
                )
            assert TiledGemmOp.proj_idx(op) == 5


class TestStoreTileResultOp:
    def test_build_and_read(self):
        from pllu.dialects.pllu_high import StoreTileResultOp
        with _make_ctx(), Location.unknown():
            m = Module.create()
            with InsertionPoint(m.body):
                op = StoreTileResultOp.build(m_offset=8, size=6)
            assert StoreTileResultOp.isa(op)
            assert StoreTileResultOp.m_offset(op) == 8
            assert StoreTileResultOp.size(op) == 6

    def test_zero_offset(self):
        from pllu.dialects.pllu_high import StoreTileResultOp
        with _make_ctx(), Location.unknown():
            m = Module.create()
            with InsertionPoint(m.body):
                op = StoreTileResultOp.build(m_offset=0, size=8)
            assert StoreTileResultOp.m_offset(op) == 0
            assert StoreTileResultOp.size(op) == 8


class TestDmaLoadWeightOp:
    def test_build_and_read(self):
        from pllu.dialects.pllu_high import DmaLoadWeightOp
        with _make_ctx(), Location.unknown():
            m = Module.create()
            with InsertionPoint(m.body):
                op = DmaLoadWeightOp.build(
                    src_offset=0, dst_addr=0x2000, size=16352, base_sel=0,
                )
            assert DmaLoadWeightOp.isa(op)
            assert DmaLoadWeightOp.src_offset(op) == 0
            assert DmaLoadWeightOp.dst_addr(op) == 0x2000
            assert DmaLoadWeightOp.size(op) == 16352
            assert DmaLoadWeightOp.base_sel(op) == 0

    def test_nonzero_base_sel(self):
        from pllu.dialects.pllu_high import DmaLoadWeightOp
        with _make_ctx(), Location.unknown():
            m = Module.create()
            with InsertionPoint(m.body):
                op = DmaLoadWeightOp.build(
                    src_offset=4096, dst_addr=0x4000, size=8192, base_sel=1,
                )
            assert DmaLoadWeightOp.src_offset(op) == 4096
            assert DmaLoadWeightOp.base_sel(op) == 1


class TestDmaPrefetchHighOp:
    def test_build_and_read(self):
        from pllu.dialects.pllu_high import DmaPrefetchHighOp
        with _make_ctx(), Location.unknown():
            m = Module.create()
            with InsertionPoint(m.body):
                op = DmaPrefetchHighOp.build(
                    src_offset=16352, dst_addr=0x2000, size=12320, base_sel=0,
                )
            assert DmaPrefetchHighOp.isa(op)
            assert DmaPrefetchHighOp.src_offset(op) == 16352
            assert DmaPrefetchHighOp.dst_addr(op) == 0x2000
            assert DmaPrefetchHighOp.size(op) == 12320
            assert DmaPrefetchHighOp.base_sel(op) == 0

    def test_base_sel_1(self):
        from pllu.dialects.pllu_high import DmaPrefetchHighOp
        with _make_ctx(), Location.unknown():
            m = Module.create()
            with InsertionPoint(m.body):
                op = DmaPrefetchHighOp.build(
                    src_offset=0, dst_addr=0x8000, size=4096, base_sel=1,
                )
            assert DmaPrefetchHighOp.base_sel(op) == 1


class TestDmaWaitHighOp:
    def test_build_and_read(self):
        from pllu.dialects.pllu_high import DmaWaitHighOp
        with _make_ctx(), Location.unknown():
            m = Module.create()
            with InsertionPoint(m.body):
                op = DmaWaitHighOp.build()
            assert DmaWaitHighOp.isa(op)

    def test_isa_negative(self):
        from pllu.dialects.pllu_high import DmaWaitHighOp, DmaLoadWeightOp
        with _make_ctx(), Location.unknown():
            m = Module.create()
            with InsertionPoint(m.body):
                other = DmaLoadWeightOp.build(
                    src_offset=0, dst_addr=0, size=64, base_sel=0,
                )
            assert not DmaWaitHighOp.isa(other)


class TestDmaStoreResultOp:
    def test_build_and_read(self):
        from pllu.dialects.pllu_high import DmaStoreResultOp
        with _make_ctx(), Location.unknown():
            m = Module.create()
            with InsertionPoint(m.body):
                op = DmaStoreResultOp.build(
                    src_addr=0x1000, dst_offset=512, size=256, base_sel=0,
                )
            assert DmaStoreResultOp.isa(op)
            assert DmaStoreResultOp.src_addr(op) == 0x1000
            assert DmaStoreResultOp.dst_offset(op) == 512
            assert DmaStoreResultOp.size(op) == 256
            assert DmaStoreResultOp.base_sel(op) == 0

    def test_nonzero_base_sel(self):
        from pllu.dialects.pllu_high import DmaStoreResultOp
        with _make_ctx(), Location.unknown():
            m = Module.create()
            with InsertionPoint(m.body):
                op = DmaStoreResultOp.build(
                    src_addr=0x2000, dst_offset=0, size=1024, base_sel=2,
                )
            assert DmaStoreResultOp.base_sel(op) == 2


class TestAllNewOpsInRegistry:
    def test_all_registered(self):
        from pllu.dialects.pllu_high import ALL_OPS
        expected = [
            "pllu_high.tile_loop",
            "pllu_high.tile_loop_end",
            "pllu_high.tiled_gemm",
            "pllu_high.store_tile_result",
            "pllu_high.dma_load_weight",
            "pllu_high.dma_prefetch",
            "pllu_high.dma_wait_high",
            "pllu_high.dma_store_result",
        ]
        for name in expected:
            assert name in ALL_OPS, f"{name} 未注册到 ALL_OPS"

    def test_existing_ops_still_registered(self):
        """确认新增 ops 不影响原有 20 个 ops 的注册"""
        from pllu.dialects.pllu_high import ALL_OPS
        existing = [
            "pllu_high.gemm",
            "pllu_high.attention",
            "pllu_high.ffn",
            "pllu_high.moe_ffn",
            "pllu_high.layer_norm",
            "pllu_high.rms_norm",
            "pllu_high.softmax",
            "pllu_high.activation",
            "pllu_high.elementwise",
            "pllu_high.rope",
            "pllu_high.reduce",
            "pllu_high.topk",
            "pllu_high.dma_load",
            "pllu_high.dma_store",
            "pllu_high.all_gather",
            "pllu_high.swap_buffer",
            "pllu_high.barrier",
            "pllu_high.layer_loop",
            "pllu_high.cond_branch",
            "pllu_high.quantize",
        ]
        for name in existing:
            assert name in ALL_OPS, f"原有 op {name} 丢失"

    def test_bias_add_registered(self):
        """显式 bias add op 应注册到 ALL_OPS。"""
        from pllu.dialects.pllu_high import ALL_OPS
        assert "pllu_high.bias_add" in ALL_OPS

    def test_total_op_count(self):
        """ALL_OPS 应包含 30 个 ops（29 旧有 + BiasAdd）"""
        from pllu.dialects.pllu_high import ALL_OPS
        assert len(ALL_OPS) == 30
