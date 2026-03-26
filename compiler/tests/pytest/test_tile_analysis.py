"""TileAnalysis pass 测试 — 分析 PlluHigh ops 并附加 tile attributes"""
import pytest
from mlir.ir import Context, Location, InsertionPoint, Module
from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import GemmOp, AttentionOp, FfnOp, ElementwiseOp


def _make_ctx():
    ctx = Context()
    register_pllu_dialects(ctx)
    ctx.allow_unregistered_dialects = True
    return ctx


def _build_module_with_ops(ops_builder):
    """构建包含指定 ops 的 MLIR Module"""
    with _make_ctx() as ctx, Location.unknown():
        m = Module.create()
        with InsertionPoint(m.body):
            ops_builder()
        return m


class TestGemmTiling:
    """GemmOp 分块分析"""

    def test_small_k_no_tiling(self):
        """K=64 W4A4: 不需要 K 分块"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        m = _build_module_with_ops(lambda: GemmOp.build(m=8, k=64, n=1, precision=0))
        result = tile_analysis_pass(m)
        op = list(result.body.operations)[0]
        assert op.attributes["tile.k_tiles"].value == 1
        assert op.attributes["tile.m_tiles"].value == 1

    def test_large_k_needs_tiling(self):
        """K=4096 W4A4: 需要 K 分块 (k_tile_max=4088)"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        m = _build_module_with_ops(lambda: GemmOp.build(m=14, k=4096, n=1, precision=0))
        result = tile_analysis_pass(m)
        op = list(result.body.operations)[0]
        assert op.attributes["tile.k_tiles"].value == 2
        assert op.attributes["tile.k_tile"].value == 4088
        assert op.attributes["tile.k_remainder"].value == 8
        assert op.attributes["tile.m_tiles"].value == 2
        assert op.attributes["tile.m_remainder"].value == 6

    def test_fp16_tiling(self):
        """K=4096 FP16: K_tile_max=1016"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        m = _build_module_with_ops(lambda: GemmOp.build(m=8, k=4096, n=1, precision=2))
        result = tile_analysis_pass(m)
        op = list(result.body.operations)[0]
        assert op.attributes["tile.k_tile"].value == 1016
        # ceil(4096/1016) = 5
        assert op.attributes["tile.k_tiles"].value == 5

    def test_num_pllus_small_n_clamped_to_one(self):
        """num_pllus > n 时，per-PLLU M 维不能塌成 0。"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        m = _build_module_with_ops(
            lambda: GemmOp.build(m=32768, k=64, n=1, precision=2, m_symbolic=2)
        )
        result = tile_analysis_pass(m, num_pllus=64)
        op = list(result.body.operations)[0]
        assert op.attributes["tile.m_tiles"].value == 1
        assert op.attributes["tile.m_remainder"].value == 1

    def test_attention_value_head_local_marks_full_output(self):
        """head-local `score@V` 应显式保留完整 output_elems。"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        m = _build_module_with_ops(
            lambda: GemmOp.build(
                m=1, k=512, n=64, precision=2,
                k_symbolic=2, dma_direction=2, dma_base_sel=1,
                activation_source=1,
            )
        )
        result = tile_analysis_pass(m, num_pllus=64)
        op = list(result.body.operations)[0]
        assert op.attributes["tile.attn_value_head_local"].value == 1
        assert op.attributes["tile.output_elems"].value == 64


class TestNonGemmPassthrough:
    """非 gemm ops 不附加 tile attributes"""

    def test_elementwise_no_tiling(self):
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        m = _build_module_with_ops(lambda: ElementwiseOp.build("add"))
        result = tile_analysis_pass(m)
        op = list(result.body.operations)[0]
        assert "tile.k_tiles" not in op.attributes
