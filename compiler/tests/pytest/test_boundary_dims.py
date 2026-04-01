"""边界维度测试 — 验证 tile_analysis 和 tile_expansion 对极端维度的处理

覆盖场景:
  - M=1（单 token decode）
  - K=1（极小 K 维度）
  - N=1（单输出，含 num_pllus 路径）
  - 超大 K（FP16 需要 k_tiles>=3，含硬件循环）
  - 非对齐 K 值（7, 15, 17, 33 — 不是 MAC_K_WIDTH=8 的整数倍）

每个测试验证:
  - tile_analysis 不崩溃，生成合理的 tile 参数
  - k_tiles / m_tiles / k_remainder / m_remainder 均 > 0
  - tile_expansion 展开后 TiledGemmOp 数量 > 0
  - 当 k_tiles >= 3 时存在 TileLoopOp（硬件 K 循环）
"""
import pytest
from mlir.ir import Context, Location, InsertionPoint, Module, IntegerAttr, IntegerType
from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import GemmOp, TiledGemmOp, TileLoopOp


# ============================================================
# 公共辅助
# ============================================================

def _make_ctx():
    ctx = Context()
    register_pllu_dialects(ctx)
    ctx.allow_unregistered_dialects = True
    return ctx


def _build_and_analyze(m: int, k: int, n: int, precision: int,
                       num_pllus: int = 0, **gemm_kwargs):
    """构建 GemmOp + 运行 tile_analysis_pass，返回 (module, analyzed_op)"""
    from pllu_compiler.passes.tile_analysis import tile_analysis_pass
    with _make_ctx() as ctx, Location.unknown():
        mod = Module.create()
        with InsertionPoint(mod.body):
            GemmOp.build(m=m, k=k, n=n, precision=precision, **gemm_kwargs)
        mod = tile_analysis_pass(mod, num_pllus=num_pllus)
        op = list(mod.body.operations)[0]
        return mod, op


def _get_tile(op, name: str) -> int:
    return IntegerAttr(op.attributes[f"tile.{name}"]).value


def _expand(mod):
    """运行 tile_expansion_pass，返回展开后的 module"""
    from pllu_compiler.passes.tile_expansion import tile_expansion_pass
    return tile_expansion_pass(mod)


def _count(module, op_cls) -> int:
    return sum(1 for op in module.body.operations if op_cls.isa(op))


def _assert_tile_params_valid(op):
    """断言 tile.* 参数均 > 0，确保无零次循环"""
    assert _get_tile(op, "k_tiles") > 0, "k_tiles 不能为 0"
    assert _get_tile(op, "k_remainder") > 0, "k_remainder 不能为 0"
    assert _get_tile(op, "m_tiles") > 0, "m_tiles 不能为 0"
    assert _get_tile(op, "m_remainder") > 0, "m_remainder 不能为 0"


def _assert_expansion_valid(mod, k_tiles: int):
    """断言 tile_expansion 生成有效结构"""
    expanded = _expand(mod)
    tiled_count = _count(expanded, TiledGemmOp)
    loop_count = _count(expanded, TileLoopOp)

    assert tiled_count > 0, f"展开后应有至少 1 个 TiledGemmOp，实际为 {tiled_count}"
    if k_tiles >= 3:
        assert loop_count > 0, (
            f"k_tiles={k_tiles} >= 3 应生成 TileLoopOp，实际为 {loop_count}"
        )
    return tiled_count, loop_count


# ============================================================
# TestBoundaryM: M 维边界
# ============================================================

@pytest.mark.nightly
class TestBoundaryM:
    """M 维边界 — M=1（单 token decode）"""

    def test_m1_tile_analysis(self):
        """M=1: m_tiles=1, m_remainder=1"""
        mod, op = _build_and_analyze(m=1, k=64, n=1, precision=0)
        _assert_tile_params_valid(op)
        assert _get_tile(op, "m_tiles") == 1
        assert _get_tile(op, "m_remainder") == 1

    def test_m1_tile_expansion(self):
        """M=1: 展开后无 M-TileLoopOp"""
        mod, op = _build_and_analyze(m=1, k=64, n=1, precision=0)
        expanded = _expand(mod)
        # M=1 不应有 M 维循环（m_tiles=1）
        # 注意: TileLoopOp 含 dim 属性，此处只检查总数
        tiled = _count(expanded, TiledGemmOp)
        assert tiled == 1, f"M=1,K=64 应展开为 1 个 TiledGemmOp，实际为 {tiled}"

    def test_m1_large_k_fp16(self):
        """M=1, K=1024, FP16 — 确保 m_tiles=1 且 k_tiles 合理"""
        mod, op = _build_and_analyze(m=1, k=1024, n=1, precision=2)
        _assert_tile_params_valid(op)
        assert _get_tile(op, "m_tiles") == 1
        assert _get_tile(op, "m_remainder") == 1
        k_tiles = _get_tile(op, "k_tiles")
        assert k_tiles >= 1

    def test_m7_partial_tile(self):
        """M=7 (< MAC_WIDTH=8): m_tiles=1, m_remainder=7"""
        mod, op = _build_and_analyze(m=7, k=64, n=1, precision=0)
        _assert_tile_params_valid(op)
        assert _get_tile(op, "m_tiles") == 1
        assert _get_tile(op, "m_remainder") == 7

    def test_m9_two_tiles(self):
        """M=9 (> MAC_WIDTH=8): m_tiles=2, m_remainder=1"""
        mod, op = _build_and_analyze(m=9, k=64, n=1, precision=0)
        _assert_tile_params_valid(op)
        assert _get_tile(op, "m_tiles") == 2
        assert _get_tile(op, "m_remainder") == 1


# ============================================================
# TestBoundaryK: K 维边界
# ============================================================

@pytest.mark.nightly
class TestBoundaryK:
    """K 维边界 — K=1 极小值"""

    def test_k1_tile_analysis(self):
        """K=1: k_tiles=1, k_remainder=1，不崩溃"""
        mod, op = _build_and_analyze(m=8, k=1, n=1, precision=0)
        _assert_tile_params_valid(op)
        assert _get_tile(op, "k_tiles") == 1
        assert _get_tile(op, "k_tile") == 1
        assert _get_tile(op, "k_remainder") == 1

    def test_k1_tile_expansion(self):
        """K=1: 展开后为单个 TiledGemmOp，is_first_k=is_last_k=1"""
        mod, op = _build_and_analyze(m=8, k=1, n=1, precision=0)
        expanded = _expand(mod)
        tiled = [o for o in expanded.body.operations if TiledGemmOp.isa(o)]
        assert len(tiled) == 1, f"K=1 应展开为 1 个 TiledGemmOp，实际为 {len(tiled)}"
        op0 = tiled[0]
        assert IntegerAttr(op0.attributes["is_first_k"]).value == 1
        assert IntegerAttr(op0.attributes["is_last_k"]).value == 1

    def test_k1_fp16(self):
        """K=1 FP16: 同样 k_tiles=1，无循环"""
        mod, op = _build_and_analyze(m=8, k=1, n=1, precision=2)
        _assert_tile_params_valid(op)
        assert _get_tile(op, "k_tiles") == 1

    def test_k8_aligned(self):
        """K=8 (== MAC_K_WIDTH): k_tiles=1，完美对齐"""
        mod, op = _build_and_analyze(m=8, k=8, n=1, precision=0)
        _assert_tile_params_valid(op)
        assert _get_tile(op, "k_tiles") == 1
        assert _get_tile(op, "k_tile") == 8
        assert _get_tile(op, "k_remainder") == 8


# ============================================================
# TestBoundaryN: N 维边界（含 num_pllus 路径）
# ============================================================

@pytest.mark.nightly
class TestBoundaryN:
    """N=1 边界 — 单输出维度，含 num_pllus clamping"""

    def test_n1_no_pllus(self):
        """N=1, num_pllus=0: 走 m=GemmOp.m 路径"""
        mod, op = _build_and_analyze(m=8, k=64, n=1, precision=0)
        _assert_tile_params_valid(op)

    def test_n1_num_pllus_clamped(self):
        """N=1, num_pllus=64: per-PLLU n_local = max(1, 1/64) = 1，
        m_tiles=1, m_remainder=1（不能塌成 0）"""
        mod, op = _build_and_analyze(m=32768, k=64, n=1, precision=2,
                                     num_pllus=64, m_symbolic=2)
        _assert_tile_params_valid(op)
        assert _get_tile(op, "m_tiles") == 1
        assert _get_tile(op, "m_remainder") == 1

    def test_n1_expansion_no_crash(self):
        """N=1 展开不崩溃"""
        mod, op = _build_and_analyze(m=8, k=64, n=1, precision=0)
        _assert_expansion_valid(mod, k_tiles=_get_tile(op, "k_tiles"))


# ============================================================
# TestLargeK: 超大 K 值
# ============================================================

@pytest.mark.nightly
class TestLargeK:
    """超大 K — 需要多 K-tile，验证 prologue/loop/epilogue 正确生成"""

    def test_k4096_w4a4(self):
        """K=4096 W4A4: k_tile_max=4088，k_tiles=2 (prologue + epilogue)"""
        mod, op = _build_and_analyze(m=8, k=4096, n=1, precision=0)
        _assert_tile_params_valid(op)
        assert _get_tile(op, "k_tiles") == 2
        assert _get_tile(op, "k_tile") == 4088
        assert _get_tile(op, "k_remainder") == 8

    def test_k4096_w4a4_expansion(self):
        """K=4096 W4A4: k_tiles=2 → prologue + epilogue，无 K-TileLoopOp"""
        mod, op = _build_and_analyze(m=8, k=4096, n=1, precision=0)
        k_tiles = _get_tile(op, "k_tiles")
        tiled_count, loop_count = _assert_expansion_valid(mod, k_tiles)
        assert tiled_count == 2, f"k_tiles=2 应生成 2 个 TiledGemmOp，实际为 {tiled_count}"
        assert loop_count == 0, f"k_tiles=2 不应生成 TileLoopOp，实际为 {loop_count}"

    def test_k_large_fp16_three_tiles(self):
        """K=3056 FP16: k_tile_max=1016，k_tiles=4 >= 3 → 生成 K-TileLoopOp"""
        mod, op = _build_and_analyze(m=8, k=3056, n=1, precision=2)
        _assert_tile_params_valid(op)
        k_tiles = _get_tile(op, "k_tiles")
        assert k_tiles == 4, f"K=3056 FP16 应有 k_tiles=4，实际为 {k_tiles}"
        _assert_expansion_valid(mod, k_tiles)

    def test_k_large_fp16_loop_count(self):
        """K=3056 FP16 k_tiles=4: TileLoopOp count=1（K 循环），
        TiledGemmOp count=3 (prologue + loop_body + epilogue)"""
        mod, op = _build_and_analyze(m=8, k=3056, n=1, precision=2)
        expanded = _expand(mod)
        tiled = _count(expanded, TiledGemmOp)
        loops = _count(expanded, TileLoopOp)
        assert tiled == 3, f"k_tiles=4 应有 3 个 TiledGemmOp，实际为 {tiled}"
        assert loops == 1, f"k_tiles=4 应有 1 个 TileLoopOp，实际为 {loops}"

    def test_k_very_large_w4a4(self):
        """K=8000 W4A4: 验证 k_tiles 和 remainder 正确"""
        mod, op = _build_and_analyze(m=8, k=8000, n=1, precision=0)
        _assert_tile_params_valid(op)
        k_tile = _get_tile(op, "k_tile")
        k_tiles = _get_tile(op, "k_tiles")
        k_rem = _get_tile(op, "k_remainder")
        # 验证: k_tile * (k_tiles - 1) + k_rem == 8000
        recon = k_tile * (k_tiles - 1) + k_rem
        assert recon == 8000, (
            f"K 重建错误: k_tile={k_tile}*(k_tiles={k_tiles}-1)+k_rem={k_rem}={recon} != 8000"
        )


# ============================================================
# TestNonAlignedK: 非对齐 K 值
# ============================================================

@pytest.mark.nightly
class TestNonAlignedK:
    """非对齐 K 值 — 不是 MAC_K_WIDTH=8 的整数倍"""

    @pytest.mark.parametrize("k,expected_k_tiles,expected_k_rem", [
        (7,  1, 7),   # 小于 MAC_K_WIDTH，单块
        (15, 2, 7),   # k_tile=8，余 7
        (17, 2, 1),   # k_tile=16（对齐到8），余1
        (33, 2, 1),   # k_tile=32，余1
        (65, 2, 1),   # k_tile=64，余1
    ])
    def test_non_aligned_k_tile_analysis(self, k, expected_k_tiles, expected_k_rem):
        """非对齐 K: tile_analysis 给出正确 k_tiles 和 k_remainder"""
        mod, op = _build_and_analyze(m=8, k=k, n=1, precision=0)
        _assert_tile_params_valid(op)
        k_tiles = _get_tile(op, "k_tiles")
        k_rem = _get_tile(op, "k_remainder")
        assert k_tiles == expected_k_tiles, (
            f"K={k}: 期望 k_tiles={expected_k_tiles}，实际 {k_tiles}"
        )
        assert k_rem == expected_k_rem, (
            f"K={k}: 期望 k_remainder={expected_k_rem}，实际 {k_rem}"
        )

    @pytest.mark.parametrize("k", [7, 15, 17, 33, 65])
    def test_non_aligned_k_expansion(self, k):
        """非对齐 K: tile_expansion 不崩溃，TiledGemmOp 数量 > 0"""
        mod, op = _build_and_analyze(m=8, k=k, n=1, precision=0)
        k_tiles = _get_tile(op, "k_tiles")
        _assert_tile_params_valid(op)
        # 验证 K 重建正确性
        k_tile = _get_tile(op, "k_tile")
        k_rem = _get_tile(op, "k_remainder")
        recon = k_tile * (k_tiles - 1) + k_rem
        assert recon == k, (
            f"K={k} 重建失败: k_tile={k_tile}*(k_tiles={k_tiles}-1)+k_rem={k_rem}={recon}"
        )
        _assert_expansion_valid(mod, k_tiles)

    def test_k15_two_tiled_gemms(self):
        """K=15: k_tiles=2 → prologue + epilogue 各 1 个 TiledGemmOp"""
        mod, op = _build_and_analyze(m=8, k=15, n=1, precision=0)
        expanded = _expand(mod)
        tiled = _count(expanded, TiledGemmOp)
        assert tiled == 2, f"K=15 应展开为 2 个 TiledGemmOp，实际为 {tiled}"

    def test_k7_single_tiled_gemm(self):
        """K=7: k_tiles=1 → 单个 TiledGemmOp，is_first_k=is_last_k=1"""
        mod, op = _build_and_analyze(m=8, k=7, n=1, precision=0)
        expanded = _expand(mod)
        tiled = [o for o in expanded.body.operations if TiledGemmOp.isa(o)]
        assert len(tiled) == 1
        assert IntegerAttr(tiled[0].attributes["is_first_k"]).value == 1
        assert IntegerAttr(tiled[0].attributes["is_last_k"]).value == 1

    @pytest.mark.parametrize("precision", [0, 1, 2])
    def test_k33_all_precisions(self, precision):
        """K=33 在所有精度模式下 tile_analysis 不崩溃"""
        mod, op = _build_and_analyze(m=8, k=33, n=1, precision=precision)
        _assert_tile_params_valid(op)
        k_tile = _get_tile(op, "k_tile")
        k_tiles = _get_tile(op, "k_tiles")
        k_rem = _get_tile(op, "k_remainder")
        recon = k_tile * (k_tiles - 1) + k_rem
        assert recon == 33, f"precision={precision}: K=33 重建错误，得 {recon}"


# ============================================================
# TestKTileReconstruction: K tile 参数数学一致性
# ============================================================

@pytest.mark.nightly
class TestKTileReconstruction:
    """通用数学一致性: k_tile*(k_tiles-1)+k_remainder == K"""

    @pytest.mark.parametrize("k,precision", [
        (1, 0), (1, 2),
        (7, 0), (8, 0), (9, 0),
        (64, 0), (64, 2),
        (128, 0), (256, 1),
        (1024, 2), (2048, 2), (4096, 0), (4096, 2),
        (8192, 0),
    ])
    def test_k_reconstructs(self, k, precision):
        """tile 参数反推回原始 K 必须精确"""
        mod, op = _build_and_analyze(m=8, k=k, n=1, precision=precision)
        _assert_tile_params_valid(op)
        k_tile = _get_tile(op, "k_tile")
        k_tiles = _get_tile(op, "k_tiles")
        k_rem = _get_tile(op, "k_remainder")
        recon = k_tile * (k_tiles - 1) + k_rem
        assert recon == k, (
            f"K={k} precision={precision}: "
            f"k_tile={k_tile}*(k_tiles={k_tiles}-1)+k_rem={k_rem}={recon} != {k}"
        )
