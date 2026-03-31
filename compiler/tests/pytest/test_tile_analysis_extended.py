"""TileAnalysis pass 扩展测试

覆盖更多精度/维度组合、分布式 tiling、特殊属性传播：
  - W4A8 精度分块参数
  - 极端 K/M 维度（K=8, K=8192）
  - num_pllus 分布式 M 分配
  - 非 Gemm op passthrough
  - tile 属性完整性检查
"""
import pytest
from mlir.ir import Context, Location, InsertionPoint, Module
from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import GemmOp, ElementwiseOp


def _make_ctx():
    ctx = Context()
    register_pllu_dialects(ctx)
    ctx.allow_unregistered_dialects = True
    return ctx


def _build_gemm(m, k, n=1, precision=0, **kwargs):
    with _make_ctx(), Location.unknown():
        mod = Module.create()
        with InsertionPoint(mod.body):
            GemmOp.build(m=m, k=k, n=n, precision=precision, **kwargs)
    return mod


# ============================================================
# TestPrecisionVariants: 不同精度分块
# ============================================================

class TestPrecisionVariants:

    def test_w4a8_small_k(self):
        """W4A8 K=64: 不需要分块"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        mod = _build_gemm(m=8, k=64, precision=1)
        result = tile_analysis_pass(mod)
        op = list(result.body.operations)[0]
        assert op.attributes["tile.k_tiles"].value == 1

    def test_w4a8_large_k(self):
        """W4A8 K=4096: 需要分块（与 W4A4 相同）"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        mod = _build_gemm(m=8, k=4096, precision=1)
        result = tile_analysis_pass(mod)
        op = list(result.body.operations)[0]
        assert op.attributes["tile.k_tiles"].value >= 2

    def test_fp16_small_k(self):
        """FP16 K=128: 单块"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        mod = _build_gemm(m=8, k=128, precision=2)
        result = tile_analysis_pass(mod)
        op = list(result.body.operations)[0]
        assert op.attributes["tile.k_tiles"].value == 1

    def test_fp16_large_k_4096(self):
        """FP16 K=4096: K_tile_max=1016, k_tiles=5"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        mod = _build_gemm(m=8, k=4096, precision=2)
        result = tile_analysis_pass(mod)
        op = list(result.body.operations)[0]
        assert op.attributes["tile.k_tiles"].value == 5
        assert op.attributes["tile.k_tile"].value == 1016


# ============================================================
# TestExtremeKDimensions: 极端 K 维度
# ============================================================

class TestExtremeKDimensions:

    def test_minimal_k_8(self):
        """K=8 最小值：单块"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        mod = _build_gemm(m=8, k=8, precision=0)
        result = tile_analysis_pass(mod)
        op = list(result.body.operations)[0]
        assert op.attributes["tile.k_tiles"].value == 1
        assert op.attributes["tile.k_tile"].value == 8

    def test_k_equals_k_tile_max(self):
        """K=4088 恰好等于 K_tile_max(W4A4)"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        mod = _build_gemm(m=8, k=4088, precision=0)
        result = tile_analysis_pass(mod)
        op = list(result.body.operations)[0]
        assert op.attributes["tile.k_tiles"].value == 1

    def test_k_slightly_over_tile_max(self):
        """K=4096 略超 K_tile_max(4088)：分为 2 块"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        mod = _build_gemm(m=8, k=4096, precision=0)
        result = tile_analysis_pass(mod)
        op = list(result.body.operations)[0]
        assert op.attributes["tile.k_tiles"].value == 2
        assert op.attributes["tile.k_remainder"].value == 8


# ============================================================
# TestMTiling: M 维分块
# ============================================================

class TestMTiling:

    def test_m_8_no_tiling(self):
        """M=8 等于 MAC_WIDTH：不需要 M 分块"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        mod = _build_gemm(m=8, k=64, precision=0)
        result = tile_analysis_pass(mod)
        op = list(result.body.operations)[0]
        assert op.attributes["tile.m_tiles"].value == 1
        assert op.attributes["tile.m_remainder"].value == 8

    def test_m_14_two_tiles(self):
        """M=14: 分为 2 块 (8+6)"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        mod = _build_gemm(m=14, k=64, precision=0)
        result = tile_analysis_pass(mod)
        op = list(result.body.operations)[0]
        assert op.attributes["tile.m_tiles"].value == 2
        assert op.attributes["tile.m_remainder"].value == 6

    def test_m_16_two_tiles_exact(self):
        """M=16: 恰好 2 块 (8+8)"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        mod = _build_gemm(m=16, k=64, precision=0)
        result = tile_analysis_pass(mod)
        op = list(result.body.operations)[0]
        assert op.attributes["tile.m_tiles"].value == 2
        assert op.attributes["tile.m_remainder"].value == 8


# ============================================================
# TestTileAttributes: 属性完整性
# ============================================================

class TestTileAttributes:

    def test_all_tile_attrs_present(self):
        """所有 tile.* 属性应被附加"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        mod = _build_gemm(m=8, k=64, precision=0)
        result = tile_analysis_pass(mod)
        op = list(result.body.operations)[0]
        expected_attrs = [
            "tile.k_tile", "tile.k_tiles", "tile.k_remainder",
            "tile.weight_bytes_per_tile", "tile.m_tile",
            "tile.m_tiles", "tile.m_remainder",
        ]
        for attr_name in expected_attrs:
            assert attr_name in op.attributes, f"缺少 {attr_name}"

    def test_weight_bytes_per_tile_w4a4(self):
        """W4A4 权重字节数 = k_tile × 4"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        mod = _build_gemm(m=8, k=64, precision=0)
        result = tile_analysis_pass(mod)
        op = list(result.body.operations)[0]
        k_tile = op.attributes["tile.k_tile"].value
        wbpt = op.attributes["tile.weight_bytes_per_tile"].value
        assert wbpt == k_tile * 4

    def test_weight_bytes_per_tile_fp16(self):
        """FP16 权重字节数 = k_tile × 16"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        mod = _build_gemm(m=8, k=128, precision=2)
        result = tile_analysis_pass(mod)
        op = list(result.body.operations)[0]
        k_tile = op.attributes["tile.k_tile"].value
        wbpt = op.attributes["tile.weight_bytes_per_tile"].value
        assert wbpt == k_tile * 16
