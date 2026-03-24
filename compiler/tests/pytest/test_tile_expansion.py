"""TileExpansion pass 测试 — 将带 tile attrs 的 ops 展开为循环结构"""
import pytest
from mlir.ir import Context, Location, InsertionPoint, Module, IntegerAttr, IntegerType
from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import (
    GemmOp, TileLoopOp, TiledGemmOp, StoreTileResultOp,
    ElementwiseOp, SwapBufferHighOp,
)


def _make_ctx():
    ctx = Context()
    register_pllu_dialects(ctx)
    ctx.allow_unregistered_dialects = True
    return ctx


def _i32_attr(val):
    return IntegerAttr.get(IntegerType.get_signless(32), int(val))


def _attach_tile_attrs_inline(op, k: int, m: int, precision: int):
    """直接计算并附加 tile.* attributes，不依赖 tile_analysis_pass"""
    import math
    from pllu_compiler.core.l1_layout import L1Layout
    layout = L1Layout()
    k_result = layout.compute_k_tiling(k, precision)
    m_result = layout.compute_m_tiling(m)

    op.attributes["tile.k_tile"] = _i32_attr(k_result.k_tile)
    op.attributes["tile.k_tiles"] = _i32_attr(k_result.k_tiles)
    op.attributes["tile.k_remainder"] = _i32_attr(k_result.k_remainder)
    op.attributes["tile.weight_bytes_per_tile"] = _i32_attr(k_result.weight_bytes_per_tile)
    op.attributes["tile.m_tile"] = _i32_attr(m_result.m_tile)
    op.attributes["tile.m_tiles"] = _i32_attr(m_result.m_tiles)
    op.attributes["tile.m_remainder"] = _i32_attr(m_result.m_remainder)


def _build_and_analyze(m, k, precision):
    """构建 GemmOp 并附加 tile attrs（优先使用 TileAnalysis，否则本地实现）"""
    try:
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=m, k=k, n=1, precision=precision)
            return tile_analysis_pass(mod)
    except ImportError:
        # TileAnalysis 尚未实现，使用本地 helper
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                op = GemmOp.build(m=m, k=k, n=1, precision=precision)
            _attach_tile_attrs_inline(op, k=k, m=m, precision=precision)
            return mod


def _count_ops(module, op_cls):
    """统计 module 中某种 op 的数量"""
    return sum(1 for op in module.body.operations if op_cls.isa(op))


class TestNoTiling:
    """K/M 都不需要分块时，直接生成单个 TiledGemmOp"""

    def test_small_gemm_no_loop(self):
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        mod = _build_and_analyze(m=8, k=64, precision=0)
        result = tile_expansion_pass(mod)
        assert _count_ops(result, TileLoopOp) == 0
        assert _count_ops(result, TiledGemmOp) == 1
        # 单块: is_first_k=1, is_last_k=1
        tg = next(op for op in result.body.operations if TiledGemmOp.isa(op))
        assert TiledGemmOp.is_first_k(tg) == 1
        assert TiledGemmOp.is_last_k(tg) == 1


class TestKTiling:
    """K 维分块"""

    def test_k_loop_generated(self):
        """K=896 W4A4: 生成 K 维循环"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        mod = _build_and_analyze(m=8, k=896, precision=0)
        result = tile_expansion_pass(mod)
        assert _count_ops(result, TileLoopOp) >= 1
        # 找到 K 循环
        k_loop = next(op for op in result.body.operations
                      if TileLoopOp.isa(op) and TileLoopOp.dim(op) == "k")
        assert TileLoopOp.count(k_loop) == 2


class TestMTiling:
    """M 维分块"""

    def test_m_loop_generated(self):
        """M=14: 生成 M 维循环"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        mod = _build_and_analyze(m=14, k=64, precision=0)
        result = tile_expansion_pass(mod)
        assert _count_ops(result, TileLoopOp) >= 1
        m_loop = next(op for op in result.body.operations
                      if TileLoopOp.isa(op) and TileLoopOp.dim(op) == "m")
        assert TileLoopOp.count(m_loop) == 2
        # M 循环后应有 StoreTileResultOp
        assert _count_ops(result, StoreTileResultOp) >= 1


class TestMKNested:
    """M 外层 × K 内层嵌套"""

    def test_nested_loops(self):
        """M=14, K=896: M 外层 + K 内层"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        mod = _build_and_analyze(m=14, k=896, precision=0)
        result = tile_expansion_pass(mod)
        ops = list(result.body.operations)
        op_names = [str(op.name) for op in ops]
        # M 循环在 K 循环之前
        m_idx = next(i for i, n in enumerate(op_names) if n == TileLoopOp.OPERATION_NAME
                     and TileLoopOp.dim(ops[i]) == "m")
        k_idx = next(i for i, n in enumerate(op_names) if n == TileLoopOp.OPERATION_NAME
                     and TileLoopOp.dim(ops[i]) == "k")
        assert m_idx < k_idx


class TestNonGemmPassthrough:
    """非 gemm ops 原样传递"""

    def test_elementwise_passthrough(self):
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                ElementwiseOp.build("add")
                SwapBufferHighOp.build()
        result = tile_expansion_pass(mod)
        ops = list(result.body.operations)
        assert len(ops) == 2
        assert ElementwiseOp.isa(ops[0])
        assert SwapBufferHighOp.isa(ops[1])
