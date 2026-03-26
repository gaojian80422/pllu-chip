"""TileExpansion pass 测试 — prologue/loop/epilogue K 维结构

K 维策略:
  K_tiles=1: 单 TiledGemmOp (is_first_k=1, is_last_k=1)
  K_tiles=2: prologue + epilogue（两个 TiledGemmOp，无 K 循环）
  K_tiles≥3: prologue + TileLoopOp(dim="k", count=K_tiles-2)
             + 循环体 TiledGemmOp + TileLoopEndOp + epilogue
"""
import pytest
from mlir.ir import Context, Location, InsertionPoint, Module, IntegerAttr, IntegerType
from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import (
    GemmOp, TileLoopOp, TileLoopEndOp, TiledGemmOp, StoreTileResultOp,
    ElementwiseOp, SwapBufferHighOp,
)


# ============================================================
# 公共辅助
# ============================================================

def _make_ctx():
    ctx = Context()
    register_pllu_dialects(ctx)
    ctx.allow_unregistered_dialects = True
    return ctx


def _i32_attr(val):
    return IntegerAttr.get(IntegerType.get_signless(32), int(val))


def _attach_tile_attrs_inline(op, k: int, m: int, precision: int):
    """直接计算并附加 tile.* attributes，不依赖 tile_analysis_pass"""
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
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                op = GemmOp.build(m=m, k=k, n=1, precision=precision)
            _attach_tile_attrs_inline(op, k=k, m=m, precision=precision)
            return mod


def _all_ops(module):
    """返回 module body 中的所有 op 列表"""
    return list(module.body.operations)


def _ops_of(module, op_cls):
    """返回 module body 中某类 op 的列表"""
    return [op for op in module.body.operations if op_cls.isa(op)]


def _count_ops(module, op_cls):
    """统计 module 中某种 op 的数量"""
    return len(_ops_of(module, op_cls))


# ============================================================
# TestKTilesOne: K_tiles=1 → 单 TiledGemmOp，无任何循环
# ============================================================

class TestKTilesOne:
    """K_tiles=1: 单个 TiledGemmOp，无 TileLoopOp"""

    def test_single_tile_no_loop(self):
        """K=64 W4A4 → k_tiles=1 → 只有 1 个 TiledGemmOp，无 TileLoopOp"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        # K=64, precision=0 → k_tiles=1
        mod = _build_and_analyze(m=8, k=64, precision=0)
        result = tile_expansion_pass(mod)

        assert _count_ops(result, TileLoopOp) == 0, "k_tiles=1 不应生成任何 TileLoopOp"
        assert _count_ops(result, TiledGemmOp) == 1, "k_tiles=1 应只有 1 个 TiledGemmOp"

    def test_single_tile_flags(self):
        """K_tiles=1 的 TiledGemmOp 应有 is_first_k=1, is_last_k=1"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        mod = _build_and_analyze(m=8, k=64, precision=0)
        result = tile_expansion_pass(mod)

        tg = _ops_of(result, TiledGemmOp)[0]
        assert TiledGemmOp.is_first_k(tg) == 1, "k_tiles=1: is_first_k 应为 1"
        assert TiledGemmOp.is_last_k(tg) == 1, "k_tiles=1: is_last_k 应为 1"

    def test_single_tile_k_size(self):
        """K_tiles=1 时 k_size 等于 k_remainder（即完整 K）"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        mod = _build_and_analyze(m=8, k=64, precision=0)
        result = tile_expansion_pass(mod)

        layout = L1Layout()
        k_result = layout.compute_k_tiling(64, 0)
        tg = _ops_of(result, TiledGemmOp)[0]
        assert TiledGemmOp.k_size(tg) == k_result.k_remainder


# ============================================================
# TestKTilesTwo: K_tiles=2 → prologue + epilogue，无 K 循环
# ============================================================

class TestKTilesTwo:
    """K_tiles=2: 2 个 TiledGemmOp，无 TileLoopOp(dim="k")"""

    def test_two_tiles_no_k_loop(self):
        """K=4096 W4A4 → k_tiles=2 → 无 K 循环"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        # K=4096, precision=0 → k_tiles=2
        mod = _build_and_analyze(m=8, k=4096, precision=0)
        result = tile_expansion_pass(mod)

        k_loops = [op for op in _ops_of(result, TileLoopOp) if TileLoopOp.dim(op) == "k"]
        assert len(k_loops) == 0, "k_tiles=2 不应生成 K 硬件循环"

    def test_two_tiles_count(self):
        """K_tiles=2 → 恰好 2 个 TiledGemmOp"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        mod = _build_and_analyze(m=8, k=4096, precision=0)
        result = tile_expansion_pass(mod)

        assert _count_ops(result, TiledGemmOp) == 2, "k_tiles=2 应有 2 个 TiledGemmOp"

    def test_two_tiles_prologue_flags(self):
        """第一个 TiledGemmOp: is_first_k=1, is_last_k=0"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        mod = _build_and_analyze(m=8, k=4096, precision=0)
        result = tile_expansion_pass(mod)

        gemms = _ops_of(result, TiledGemmOp)
        assert TiledGemmOp.is_first_k(gemms[0]) == 1, "prologue: is_first_k 应为 1"
        assert TiledGemmOp.is_last_k(gemms[0]) == 0, "prologue: is_last_k 应为 0"

    def test_two_tiles_epilogue_flags(self):
        """第二个 TiledGemmOp: is_first_k=0, is_last_k=1"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        mod = _build_and_analyze(m=8, k=4096, precision=0)
        result = tile_expansion_pass(mod)

        gemms = _ops_of(result, TiledGemmOp)
        assert TiledGemmOp.is_first_k(gemms[1]) == 0, "epilogue: is_first_k 应为 0"
        assert TiledGemmOp.is_last_k(gemms[1]) == 1, "epilogue: is_last_k 应为 1"

    def test_two_tiles_k_sizes(self):
        """prologue k_size=k_tile，epilogue k_size=k_remainder"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        mod = _build_and_analyze(m=8, k=4096, precision=0)
        result = tile_expansion_pass(mod)

        layout = L1Layout()
        k_result = layout.compute_k_tiling(4096, 0)
        gemms = _ops_of(result, TiledGemmOp)
        assert TiledGemmOp.k_size(gemms[0]) == k_result.k_tile, "prologue k_size 应为 k_tile"
        assert TiledGemmOp.k_size(gemms[1]) == k_result.k_remainder, "epilogue k_size 应为 k_remainder"


# ============================================================
# TestKTilesThreePlus: K_tiles≥3 → prologue + loop + epilogue
# ============================================================

class TestKTilesThreePlus:
    """K_tiles≥3: prologue + TileLoopOp(dim="k") + body + TileLoopEndOp + epilogue"""

    def test_three_plus_has_k_loop(self):
        """K=2048 FP16 → k_tiles=3 → 生成 K 硬件循环"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        # K=2048, precision=2 → k_tiles=3
        mod = _build_and_analyze(m=8, k=2048, precision=2)
        result = tile_expansion_pass(mod)

        k_loops = [op for op in _ops_of(result, TileLoopOp) if TileLoopOp.dim(op) == "k"]
        assert len(k_loops) == 1, "k_tiles≥3 应恰好有 1 个 K 硬件循环"

    def test_loop_count_is_k_tiles_minus_2(self):
        """K 循环 count 应为 K_tiles-2"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        mod = _build_and_analyze(m=8, k=2048, precision=2)
        result = tile_expansion_pass(mod)

        layout = L1Layout()
        k_result = layout.compute_k_tiling(2048, 2)
        assert k_result.k_tiles == 3, "前提：k_tiles 应为 3"

        k_loop = next(op for op in _ops_of(result, TileLoopOp) if TileLoopOp.dim(op) == "k")
        assert TileLoopOp.count(k_loop) == k_result.k_tiles - 2, \
            f"K 循环 count 应为 {k_result.k_tiles - 2}"

    def test_three_tiled_gemms(self):
        """K_tiles=3 → prologue + 循环体 + epilogue = 3 个 TiledGemmOp"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        mod = _build_and_analyze(m=8, k=2048, precision=2)
        result = tile_expansion_pass(mod)

        assert _count_ops(result, TiledGemmOp) == 3, \
            "K_tiles≥3 应有 3 个 TiledGemmOp (prologue, loop body, epilogue)"

    def test_prologue_flags(self):
        """prologue TiledGemmOp: is_first_k=1, is_last_k=0"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        mod = _build_and_analyze(m=8, k=2048, precision=2)
        result = tile_expansion_pass(mod)

        gemms = _ops_of(result, TiledGemmOp)
        assert TiledGemmOp.is_first_k(gemms[0]) == 1, "prologue: is_first_k 应为 1"
        assert TiledGemmOp.is_last_k(gemms[0]) == 0, "prologue: is_last_k 应为 0"

    def test_loop_body_flags(self):
        """循环体 TiledGemmOp: is_first_k=0, is_last_k=0"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        mod = _build_and_analyze(m=8, k=2048, precision=2)
        result = tile_expansion_pass(mod)

        ops = _all_ops(result)
        # 找到 K TileLoopOp 的位置，其后第一个 TiledGemmOp 为循环体
        k_loop_idx = next(
            i for i, op in enumerate(ops)
            if TileLoopOp.isa(op) and TileLoopOp.dim(op) == "k"
        )
        # 循环体 TiledGemmOp 紧接在 TileLoopOp 之后
        body_gemm = next(
            op for op in ops[k_loop_idx + 1:] if TiledGemmOp.isa(op)
        )
        assert TiledGemmOp.is_first_k(body_gemm) == 0, "循环体: is_first_k 应为 0"
        assert TiledGemmOp.is_last_k(body_gemm) == 0, "循环体: is_last_k 应为 0"

    def test_epilogue_flags(self):
        """epilogue TiledGemmOp: is_first_k=0, is_last_k=1"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        mod = _build_and_analyze(m=8, k=2048, precision=2)
        result = tile_expansion_pass(mod)

        gemms = _ops_of(result, TiledGemmOp)
        # 最后一个 TiledGemmOp 是 epilogue
        assert TiledGemmOp.is_first_k(gemms[-1]) == 0, "epilogue: is_first_k 应为 0"
        assert TiledGemmOp.is_last_k(gemms[-1]) == 1, "epilogue: is_last_k 应为 1"

    def test_has_tile_loop_end(self):
        """K_tiles≥3 应有 TileLoopEndOp(dim="k")"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        mod = _build_and_analyze(m=8, k=2048, precision=2)
        result = tile_expansion_pass(mod)

        k_ends = [op for op in _ops_of(result, TileLoopEndOp) if TileLoopEndOp.dim(op) == "k"]
        assert len(k_ends) == 1, "K_tiles≥3 应恰好有 1 个 TileLoopEndOp(dim='k')"

    def test_op_order_prologue_loop_epilogue(self):
        """op 顺序: prologue gemm → K loop → loop body gemm → K loop_end → epilogue gemm"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        mod = _build_and_analyze(m=8, k=2048, precision=2)
        result = tile_expansion_pass(mod)

        ops = _all_ops(result)
        idxs = {}
        k_loop_count = 0
        k_end_count = 0
        for i, op in enumerate(ops):
            if TiledGemmOp.isa(op):
                n = len([o for o in ops[:i] if TiledGemmOp.isa(o)])
                idxs[f"gemm_{n}"] = i
            elif TileLoopOp.isa(op) and TileLoopOp.dim(op) == "k":
                idxs["k_loop"] = i
            elif TileLoopEndOp.isa(op) and TileLoopEndOp.dim(op) == "k":
                idxs["k_end"] = i

        assert idxs["gemm_0"] < idxs["k_loop"], "prologue 应在 K loop 之前"
        assert idxs["k_loop"] < idxs["gemm_1"], "K loop 应在循环体 gemm 之前"
        assert idxs["gemm_1"] < idxs["k_end"], "循环体 gemm 应在 K loop_end 之前"
        assert idxs["k_end"] < idxs["gemm_2"], "K loop_end 应在 epilogue 之前"


# ============================================================
# TestProjIdx: proj_idx 跨 GemmOp 递增
# ============================================================

class TestProjIdx:
    """proj_idx 应跨 GemmOp 全局递增"""

    def test_single_gemm_proj_idx_zero(self):
        """单个 GemmOp → proj_idx=0"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        mod = _build_and_analyze(m=8, k=64, precision=0)
        result = tile_expansion_pass(mod)

        gemms = _ops_of(result, TiledGemmOp)
        assert len(gemms) == 1
        assert TiledGemmOp.proj_idx(gemms[0]) == 0

    def test_two_consecutive_gemms_increment(self):
        """两个连续 GemmOp → 第一个 proj_idx=0，第二个 proj_idx=1"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        from pllu_compiler.core.l1_layout import L1Layout

        layout = L1Layout()
        k_result = layout.compute_k_tiling(64, 0)

        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                op1 = GemmOp.build(m=8, k=64, n=1, precision=0)
                op2 = GemmOp.build(m=8, k=64, n=1, precision=0)

            def _attach(op):
                op.attributes["tile.k_tile"] = _i32_attr(k_result.k_tile)
                op.attributes["tile.k_tiles"] = _i32_attr(k_result.k_tiles)
                op.attributes["tile.k_remainder"] = _i32_attr(k_result.k_remainder)
                op.attributes["tile.weight_bytes_per_tile"] = _i32_attr(k_result.weight_bytes_per_tile)
                op.attributes["tile.m_tile"] = _i32_attr(8)
                op.attributes["tile.m_tiles"] = _i32_attr(1)
                op.attributes["tile.m_remainder"] = _i32_attr(8)

            _attach(op1)
            _attach(op2)

        result = tile_expansion_pass(mod)
        gemms = _ops_of(result, TiledGemmOp)
        assert len(gemms) == 2, "两个 GemmOp 展开后应有 2 个 TiledGemmOp"
        assert TiledGemmOp.proj_idx(gemms[0]) == 0, "第一个 GemmOp → proj_idx=0"
        assert TiledGemmOp.proj_idx(gemms[1]) == 1, "第二个 GemmOp → proj_idx=1"

    def test_k_tiles2_same_proj_idx(self):
        """k_tiles=2 时 prologue 和 epilogue 共享同一 proj_idx"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        mod = _build_and_analyze(m=8, k=4096, precision=0)
        result = tile_expansion_pass(mod)

        gemms = _ops_of(result, TiledGemmOp)
        assert len(gemms) == 2
        # 两个 TiledGemmOp 属于同一 GemmOp，proj_idx 应相同
        assert TiledGemmOp.proj_idx(gemms[0]) == TiledGemmOp.proj_idx(gemms[1]), \
            "同一 GemmOp 的 prologue/epilogue 应共享 proj_idx"

    def test_k_tiles3_all_same_proj_idx(self):
        """k_tiles≥3 时 prologue/body/epilogue 共享同一 proj_idx"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        mod = _build_and_analyze(m=8, k=2048, precision=2)
        result = tile_expansion_pass(mod)

        gemms = _ops_of(result, TiledGemmOp)
        assert len(gemms) == 3
        proj_idxs = [TiledGemmOp.proj_idx(g) for g in gemms]
        assert proj_idxs[0] == proj_idxs[1] == proj_idxs[2], \
            "同一 GemmOp 的所有 TiledGemmOp 应共享 proj_idx"

    def test_dynamic_attention_gemms_do_not_consume_projection_slots(self):
        """cache/L2 驱动的 dynamic gemm 不应挤占 projection proj_idx。"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass

        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=1, k=64, n=64, precision=2)  # q_proj-like
                GemmOp.build(  # qk dynamic
                    m=512, k=64, n=1, precision=2,
                    m_symbolic=2, dma_direction=2, dma_base_sel=1,
                    activation_source=0,
                )
                GemmOp.build(  # score@V dynamic
                    m=1, k=512, n=64, precision=2,
                    k_symbolic=2, dma_direction=2, dma_base_sel=1,
                    activation_source=1,
                )
                GemmOp.build(m=1, k=64, n=64, precision=2)  # o_proj-like

        mod = tile_analysis_pass(mod, num_pllus=64)
        result = tile_expansion_pass(mod)
        gemms = _ops_of(result, TiledGemmOp)
        assert len(gemms) == 4
        assert TiledGemmOp.proj_idx(gemms[0]) == 0
        assert TiledGemmOp.proj_idx(gemms[1]) == 0
        assert TiledGemmOp.proj_idx(gemms[2]) == 0
        assert TiledGemmOp.proj_idx(gemms[3]) == 1


# ============================================================
# TestMTiling: M 维分块（不变）
# ============================================================

class TestMTiling:
    """M 维分块：仍使用 TileLoopOp/TileLoopEndOp 包裹"""

    def test_m_loop_generated(self):
        """M=14 → 生成 M 维循环"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        mod = _build_and_analyze(m=14, k=64, precision=0)
        result = tile_expansion_pass(mod)

        m_loops = [op for op in _ops_of(result, TileLoopOp) if TileLoopOp.dim(op) == "m"]
        assert len(m_loops) == 1
        assert TileLoopOp.count(m_loops[0]) == 2, "M=14 → m_tiles=2"

    def test_m_loop_has_store_and_end(self):
        """M 循环后应有 StoreTileResultOp + TileLoopEndOp(dim='m')"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        mod = _build_and_analyze(m=14, k=64, precision=0)
        result = tile_expansion_pass(mod)

        assert _count_ops(result, StoreTileResultOp) >= 1
        m_ends = [op for op in _ops_of(result, TileLoopEndOp) if TileLoopEndOp.dim(op) == "m"]
        assert len(m_ends) == 1


# ============================================================
# TestMKNested: M 外层 × K 内层嵌套（K_tiles≥3）
# ============================================================

class TestMKNested:
    """M 外层 × K 内层嵌套（K_tiles≥3）"""

    def test_m_loop_before_k_loop(self):
        """M 循环应在 K 循环之前"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        mod = _build_and_analyze(m=14, k=2048, precision=2)
        result = tile_expansion_pass(mod)

        ops = _all_ops(result)
        m_idx = next(
            i for i, op in enumerate(ops)
            if TileLoopOp.isa(op) and TileLoopOp.dim(op) == "m"
        )
        k_idx = next(
            i for i, op in enumerate(ops)
            if TileLoopOp.isa(op) and TileLoopOp.dim(op) == "k"
        )
        assert m_idx < k_idx, "M 循环应在 K 循环之前"


# ============================================================
# TestNonGemmPassthrough: 非 gemm ops 原样传递
# ============================================================

class TestNonGemmPassthrough:
    """非 gemm ops 原样传递，不受 tile expansion 影响"""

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


# ============================================================
# Per-PLLU M-tiling (num_pllus 驱动)
# ============================================================

class TestPerPlluMTiling:
    """num_pllus > 0 时，M-tiling 基于 n / num_pllus"""

    def test_tile_analysis_with_num_pllus(self):
        """tile_analysis_pass(num_pllus=64) 使 n=896 → M-tiles=2 (14/8)"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=1, k=896, n=896, precision=2)
        result = tile_analysis_pass(mod, num_pllus=64)
        ops = list(result.body.operations)
        assert len(ops) == 1
        op = ops[0]
        # n_local = 896/64 = 14, m_tiles = ceil(14/8) = 2
        m_tiles = IntegerAttr(op.attributes["tile.m_tiles"]).value
        m_remainder = IntegerAttr(op.attributes["tile.m_remainder"]).value
        assert m_tiles == 2, f"expected m_tiles=2, got {m_tiles}"
        assert m_remainder == 6, f"expected m_remainder=6, got {m_remainder}"

    def test_tile_analysis_no_num_pllus(self):
        """不传 num_pllus 时，M-tiling 基于 GemmOp.m (向后兼容)"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=1, k=896, n=896, precision=2)
        result = tile_analysis_pass(mod)
        ops = list(result.body.operations)
        m_tiles = IntegerAttr(ops[0].attributes["tile.m_tiles"]).value
        assert m_tiles == 1, f"without num_pllus, m_tiles should be 1, got {m_tiles}"

    def test_expansion_generates_m_loop_with_num_pllus(self):
        """pipeline 中 num_pllus=64 产生 M-loop 包裹 K 结构"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=1, k=896, n=896, precision=2)
        mod = tile_analysis_pass(mod, num_pllus=64)
        mod = tile_expansion_pass(mod)
        names = [str(op.name) for op in mod.body.operations]
        # 应有 M-loop
        assert TileLoopOp.OPERATION_NAME in names
        m_loops = [op for op in mod.body.operations
                   if TileLoopOp.isa(op) and TileLoopOp.dim(op) == "m"]
        assert len(m_loops) == 1
        assert TileLoopOp.count(m_loops[0]) == 2  # m_tiles=2

    def test_small_n_no_m_loop(self):
        """n_local <= 8 时不产生 M-loop"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=1, k=64, n=64, precision=2)  # n_local=64/8=8
        mod = tile_analysis_pass(mod, num_pllus=8)
        mod = tile_expansion_pass(mod)
        names = [str(op.name) for op in mod.body.operations]
        m_loops = [op for op in mod.body.operations
                   if TileLoopOp.isa(op) and TileLoopOp.dim(op) == "m"]
        assert len(m_loops) == 0  # n_local=8, 1 M-tile, no loop


# ============================================================
# 符号维度 tile 属性传递
# ============================================================

class TestSymbolicTileAttrs:
    """tile_analysis 传递 m_symbolic/k_symbolic 到 tile.* attrs"""

    def test_k_symbolic_propagated(self):
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=1, k=512, n=64, precision=2, k_symbolic=2)
        result = tile_analysis_pass(mod)
        op = list(result.body.operations)[0]
        assert IntegerAttr(op.attributes["tile.k_symbolic"]).value == 2
        assert IntegerAttr(op.attributes["tile.m_symbolic"]).value == 0

    def test_m_symbolic_propagated(self):
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=512, k=64, n=1, precision=2, m_symbolic=2)
        result = tile_analysis_pass(mod)
        op = list(result.body.operations)[0]
        assert IntegerAttr(op.attributes["tile.m_symbolic"]).value == 2

    def test_static_gemm_symbolic_zero(self):
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=1, k=64, n=8, precision=2)
        result = tile_analysis_pass(mod)
        op = list(result.body.operations)[0]
        assert IntegerAttr(op.attributes["tile.k_symbolic"]).value == 0
        assert IntegerAttr(op.attributes["tile.m_symbolic"]).value == 0


# ============================================================
# 符号维度展开 (动态循环)
# ============================================================

class TestSymbolicExpansion:
    """symbolic > 0 时生成带 symbolic_reg 标记的 TiledGemmOp"""

    def test_k_symbolic_no_tile_loop(self):
        """k_symbolic > 0 时不生成 TileLoopOp(dim=k)，即使 k 很大需要多块"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                # k=4096 在静态下会产生 K-loop (k_tiles>=3)
                GemmOp.build(m=1, k=4096, n=64, precision=2, k_symbolic=2)
        mod = tile_analysis_pass(mod)
        mod = tile_expansion_pass(mod)
        k_loops = [op for op in mod.body.operations
                   if TileLoopOp.isa(op) and TileLoopOp.dim(op) == "k"]
        assert len(k_loops) == 0

    def test_k_symbolic_has_symbolic_reg(self):
        """k_symbolic > 0 时 TiledGemmOp 携带 symbolic_reg 属性"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=1, k=4096, n=64, precision=2, k_symbolic=2)
        mod = tile_analysis_pass(mod)
        mod = tile_expansion_pass(mod)
        gemms = [op for op in mod.body.operations if TiledGemmOp.isa(op)]
        assert len(gemms) >= 1
        assert IntegerAttr(gemms[0].attributes["symbolic_reg"]).value == 2

    def test_static_gemm_no_symbolic_reg(self):
        """k_symbolic=0 的 GemmOp 展开后无 symbolic_reg (对比: 同 k=4096 但静态)"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=1, k=4096, n=64, precision=2)  # 静态，应有 K-loop
        mod = tile_analysis_pass(mod)
        mod = tile_expansion_pass(mod)
        gemms = [op for op in mod.body.operations if TiledGemmOp.isa(op)]
        for g in gemms:
            assert "symbolic_reg" not in g.attributes

    def test_m_symbolic_has_symbolic_reg(self):
        """m_symbolic > 0 时 TiledGemmOp 携带 symbolic_reg + symbolic_dim=m"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        from mlir.ir import StringAttr
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=512, k=64, n=1, precision=2, m_symbolic=2)
        mod = tile_analysis_pass(mod)
        mod = tile_expansion_pass(mod)
        gemms = [op for op in mod.body.operations if TiledGemmOp.isa(op)]
        assert len(gemms) >= 1
        assert IntegerAttr(gemms[0].attributes["symbolic_reg"]).value == 2
        assert StringAttr(gemms[0].attributes["symbolic_dim"]).value == "m"

    def test_m_symbolic_single_tile_uses_remainder(self):
        """m_symbolic 且单 tile 时，TiledGemmOp.m_size 应取 remainder 而非固定 8。"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=32768, k=64, n=1, precision=2, m_symbolic=2)
        mod = tile_analysis_pass(mod, num_pllus=64)
        mod = tile_expansion_pass(mod)
        gemms = [op for op in mod.body.operations if TiledGemmOp.isa(op)]
        assert len(gemms) == 1
        assert TiledGemmOp.m_size(gemms[0]) == 1

    def test_symbolic_gemm_preserves_activation_source(self):
        """activation_source 应从 GemmOp 透传到 TiledGemmOp。"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(
                    m=1, k=512, n=64, precision=2,
                    k_symbolic=2, dma_direction=2, dma_base_sel=1,
                    activation_source=1,
                )
        mod = tile_analysis_pass(mod)
        mod = tile_expansion_pass(mod)
        gemms = [op for op in mod.body.operations if TiledGemmOp.isa(op)]
        assert len(gemms) == 1
        assert TiledGemmOp.activation_source(gemms[0]) == 1

    def test_attention_value_head_local_attrs_propagated(self):
        """head-local value 额外属性应透传到 TiledGemmOp。"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(
                    m=1, k=512, n=64, precision=2,
                    k_symbolic=2, dma_direction=2, dma_base_sel=1,
                    activation_source=1,
                )
        mod = tile_analysis_pass(mod, num_pllus=64)
        mod = tile_expansion_pass(mod)
        gemms = [op for op in mod.body.operations if TiledGemmOp.isa(op)]
        assert len(gemms) == 1
        assert IntegerAttr(gemms[0].attributes["attn_value_head_local"]).value == 1
        assert IntegerAttr(gemms[0].attributes["output_elems"]).value == 64
