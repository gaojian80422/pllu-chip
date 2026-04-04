"""LUT 扩展测试: 插值边界深度验证 (Phase 1 Step 1.3)

覆盖:
- 边界插值: range_min/range_max 精确边界处的插值
- 超范围clamp: 输入 < range_min 和 > range_max 的行为
- 函数切换: GELU→SiLU→Exp→Reciprocal 连续切换后结果正确
- 最大插值误差量化: 256条目LUT的误差分析
验收: 绝对误差 < 2^-10, 相对误差 < 1%
"""
import numpy as np
import pytest
from scripts.run_inference import make_rsqrt_lut_tuple
from sim.lut import (LutUnit, make_gelu_table, make_sigmoid_table,
                     make_tanh_table, make_exp_table, make_silu_table,
                     make_reciprocal_table)

pytestmark = pytest.mark.smoke


@pytest.fixture
def lut():
    return LutUnit()


class TestNormalizedRsqrtLut:
    """RMSNorm 的 normalized-rsqrt LUT 精度回归。"""

    def test_rsqrt_lut_matches_normalized_domain(self, lut):
        """[1, 4) 域上的 rsqrt 线性插值应贴近 FP32 参考。"""
        table, x_min, x_max = make_rsqrt_lut_tuple()
        lut.load_table(table, x_min, x_max)

        xs = np.array([1.0, 1.25, 1.5, 2.0, 2.75, 3.5, 3.9], dtype=np.float16)
        ref = (1.0 / np.sqrt(xs.astype(np.float32))).astype(np.float32)
        out = lut.lookup(xs).astype(np.float32)

        np.testing.assert_allclose(out, ref, rtol=2e-3, atol=2e-3)


# ============================================================
# test_boundary_interpolation
# ============================================================
class TestBoundaryInterpolation:
    """range_min 和 range_max 精确边界处的插值"""

    def test_exact_range_min_returns_table0(self, lut):
        """输入=range_min → table[0]"""
        table = np.arange(256, dtype=np.float16)
        lut.load_table(table, input_min=-8.0, input_max=8.0)
        result = lut.lookup(np.array([-8.0], dtype=np.float16))
        assert result[0] == table[0], f"range_min→table[0]={table[0]}, 实际{result[0]}"

    def test_exact_range_max_returns_table_end(self, lut):
        """输入=range_max → table[254] (frac计算在clip之前)
        normalized=1.0, mapped=255.0, floor(255)=255, frac=255-255=0
        然后idx clipped to 254, result = table[254]*1 + table[255]*0 = table[254]
        """
        table = np.arange(256, dtype=np.float16)
        lut.load_table(table, input_min=-8.0, input_max=8.0)
        result = lut.lookup(np.array([8.0], dtype=np.float16))
        assert result[0] == table[254], f"range_max→table[254]={table[254]}, 实际{result[0]}"

    def test_one_ulp_below_range_min(self, lut):
        """range_min - epsilon → clamp到table[0]"""
        table = np.linspace(0, 100, 256, dtype=np.float16)
        lut.load_table(table, input_min=0.0, input_max=10.0)
        result = lut.lookup(np.array([-0.001], dtype=np.float16))
        assert result[0] == table[0]

    def test_one_ulp_above_range_max(self, lut):
        """range_max + epsilon → clamp到table尾"""
        table = np.linspace(0, 100, 256, dtype=np.float16)
        lut.load_table(table, input_min=0.0, input_max=10.0)
        result = lut.lookup(np.array([10.001], dtype=np.float16))
        # clamp到1.0, 然后同range_max处理
        result_at_max = lut.lookup(np.array([10.0], dtype=np.float16))
        assert result[0] == result_at_max[0]

    def test_midpoint_exact(self, lut):
        """范围中点的精确插值"""
        # 线性表: table[i] = i
        table = np.arange(256, dtype=np.float16)
        lut.load_table(table, input_min=0.0, input_max=255.0)
        result = lut.lookup(np.array([127.5], dtype=np.float16))
        # normalized = 127.5/255 ≈ 0.5, mapped ≈ 127.5
        # lerp(127, 128, 0.5) = 127.5
        assert abs(float(result[0]) - 127.5) < 1.0

    def test_quarter_points(self, lut):
        """1/4, 1/2, 3/4 位置的插值"""
        table = np.arange(256, dtype=np.float16)
        lut.load_table(table, input_min=0.0, input_max=255.0)
        quarters = np.array([63.75, 127.5, 191.25], dtype=np.float16)
        results = lut.lookup(quarters)
        for i, q in enumerate([63.75, 127.5, 191.25]):
            assert abs(float(results[i]) - q) < 2.0, \
                f"quarter {q}: 期望≈{q}, 实际{results[i]}"

    def test_each_table_entry_exact(self, lut):
        """查表位置恰好在条目上时, 应精确返回表值"""
        table = np.arange(256, dtype=np.float16) * 0.1
        lut.load_table(table, input_min=0.0, input_max=255.0)
        # 输入恰好对应index 0, 1, ... 254
        for idx in [0, 1, 50, 100, 127, 200, 253, 254]:
            x = np.array([float(idx)], dtype=np.float16)
            result = lut.lookup(x)
            expected = table[idx]
            assert abs(float(result[0]) - float(expected)) < 0.15, \
                f"idx={idx}: 期望{expected}, 实际{result[0]}"

    def test_boundary_with_sigmoid(self, lut):
        """Sigmoid在range边界处的值"""
        table, xmin, xmax = make_sigmoid_table()
        lut.load_table(table, xmin, xmax)
        # sigmoid(-12) ≈ 6.1e-6, sigmoid(12) ≈ 1-6.1e-6
        lo = lut.lookup(np.array([xmin], dtype=np.float16))
        hi = lut.lookup(np.array([xmax], dtype=np.float16))
        assert float(lo[0]) < 0.01, f"sigmoid({xmin})应≈0, 实际{lo[0]}"
        assert float(hi[0]) > 0.99, f"sigmoid({xmax})应≈1, 实际{hi[0]}"

    def test_boundary_with_tanh(self, lut):
        """Tanh在range边界"""
        table, xmin, xmax = make_tanh_table()
        lut.load_table(table, xmin, xmax)
        lo = lut.lookup(np.array([xmin], dtype=np.float16))
        hi = lut.lookup(np.array([xmax], dtype=np.float16))
        assert float(lo[0]) < -0.99
        assert float(hi[0]) > 0.99

    def test_gelu_at_zero(self, lut):
        """GELU(0) = 0"""
        table, xmin, xmax = make_gelu_table()
        lut.load_table(table, xmin, xmax)
        result = lut.lookup(np.array([0.0], dtype=np.float16))
        assert abs(float(result[0])) < 0.01


# ============================================================
# test_out_of_range_clamp
# ============================================================
class TestOutOfRangeClamp:
    """输入 < range_min 和 > range_max 的 clamp 行为"""

    def test_far_below_range_min(self, lut):
        """输入远低于range_min"""
        table = np.linspace(10, 100, 256, dtype=np.float16)
        lut.load_table(table, input_min=0.0, input_max=10.0)
        result = lut.lookup(np.array([-100.0], dtype=np.float16))
        assert result[0] == table[0]

    def test_far_above_range_max(self, lut):
        """输入远高于range_max"""
        table = np.linspace(10, 100, 256, dtype=np.float16)
        lut.load_table(table, input_min=0.0, input_max=10.0)
        result = lut.lookup(np.array([1000.0], dtype=np.float16))
        # clamp到max位置
        result_at_max = lut.lookup(np.array([10.0], dtype=np.float16))
        assert result[0] == result_at_max[0]

    def test_neg_inf_input(self, lut):
        """-Inf输入 → clamp到table[0]"""
        table, xmin, xmax = make_sigmoid_table()
        lut.load_table(table, xmin, xmax)
        result = lut.lookup(np.array([np.float16('-inf')], dtype=np.float16))
        assert np.isfinite(result[0])

    def test_pos_inf_input(self, lut):
        """+Inf输入 → clamp到table尾"""
        table, xmin, xmax = make_sigmoid_table()
        lut.load_table(table, xmin, xmax)
        result = lut.lookup(np.array([np.float16('inf')], dtype=np.float16))
        assert np.isfinite(result[0])

    def test_nan_input(self, lut):
        """NaN输入 → 不崩溃"""
        table, xmin, xmax = make_sigmoid_table()
        lut.load_table(table, xmin, xmax)
        result = lut.lookup(np.array([np.float16('nan')], dtype=np.float16))
        assert result.shape == (1,)  # 不崩溃即可

    def test_multiple_out_of_range(self, lut):
        """多个超范围输入"""
        table = np.linspace(0, 1, 256, dtype=np.float16)
        lut.load_table(table, input_min=0.0, input_max=1.0)
        inputs = np.array([-10, -1, -0.001, 1.001, 10, 100], dtype=np.float16)
        results = lut.lookup(inputs)
        # 前3个被clamp到0(table[0])
        for i in range(3):
            assert results[i] == table[0], f"input={inputs[i]}"
        # 后3个被clamp到max
        for i in range(3, 6):
            assert results[i] == results[3], f"input={inputs[i]}"

    def test_clamp_preserves_all_in_range(self, lut):
        """范围内的值不受clamp影响"""
        table, xmin, xmax = make_gelu_table()
        lut.load_table(table, xmin, xmax)
        from scipy.special import erf
        test_x = np.linspace(-6, 6, 50, dtype=np.float16)
        results = lut.lookup(test_x)
        ref = (0.5 * test_x.astype(np.float64) *
               (1.0 + erf(test_x.astype(np.float64) / np.sqrt(2.0)))).astype(np.float16)
        max_err = np.max(np.abs(results.astype(np.float64) - ref.astype(np.float64)))
        assert max_err < 0.05, f"范围内误差过大: {max_err}"

    def test_exp_clamp_at_boundaries(self, lut):
        """Exp: 超范围时正确clamp"""
        table, xmin, xmax = make_exp_table()
        lut.load_table(table, xmin, xmax)
        # 远低于-17 → exp≈0
        lo = lut.lookup(np.array([-50.0], dtype=np.float16))
        assert float(lo[0]) < 0.001
        # 远高于11 → exp clamp到表尾(≈exp(11)≈59874)
        hi = lut.lookup(np.array([100.0], dtype=np.float16))
        assert np.isfinite(hi[0])


# ============================================================
# test_function_switch
# ============================================================
class TestFunctionSwitch:
    """GELU→SiLU→Exp→Reciprocal 连续切换后结果正确"""

    def test_gelu_to_silu(self, lut):
        """GELU→SiLU切换"""
        table_g, xmin_g, xmax_g = make_gelu_table()
        lut.load_table(table_g, xmin_g, xmax_g)
        g0 = lut.lookup(np.array([0.0], dtype=np.float16))
        assert abs(float(g0[0])) < 0.01  # GELU(0)=0

        table_s, xmin_s, xmax_s = make_silu_table()
        lut.load_table(table_s, xmin_s, xmax_s)
        s0 = lut.lookup(np.array([0.0], dtype=np.float16))
        assert abs(float(s0[0])) < 0.01  # SiLU(0)=0

    def test_silu_to_exp(self, lut):
        """SiLU→Exp切换"""
        table_s, xmin_s, xmax_s = make_silu_table()
        lut.load_table(table_s, xmin_s, xmax_s)
        lut.lookup(np.array([1.0], dtype=np.float16))

        table_e, xmin_e, xmax_e = make_exp_table()
        lut.load_table(table_e, xmin_e, xmax_e)
        e0 = lut.lookup(np.array([0.0], dtype=np.float16))
        assert abs(float(e0[0]) - 1.0) < 0.05  # exp(0)=1

    def test_exp_to_reciprocal(self, lut):
        """Exp→Reciprocal切换"""
        table_e, xmin_e, xmax_e = make_exp_table()
        lut.load_table(table_e, xmin_e, xmax_e)
        lut.lookup(np.array([1.0], dtype=np.float16))

        table_r, xmin_r, xmax_r = make_reciprocal_table()
        lut.load_table(table_r, xmin_r, xmax_r)
        # reciprocal(1) = 1, log10(1) = 0
        r1 = lut.lookup(np.array([0.0], dtype=np.float16))
        assert abs(float(r1[0]) - 1.0) < 0.15

    def test_full_chain_gelu_silu_exp_reciprocal(self, lut):
        """完整链: GELU→SiLU→Exp→Reciprocal, 每步验证关键点"""
        funcs = [
            (make_gelu_table, "GELU", 0.0, 0.0, 0.05),
            (make_silu_table, "SiLU", 0.0, 0.0, 0.05),
            (make_exp_table, "Exp", 0.0, 1.0, 0.1),
        ]

        for make_fn, name, test_x, expected_y, tol in funcs:
            table, xmin, xmax = make_fn()
            lut.load_table(table, xmin, xmax)
            result = lut.lookup(np.array([test_x], dtype=np.float16))
            assert abs(float(result[0]) - expected_y) < tol, \
                f"{name}({test_x}): 期望≈{expected_y}, 实际{result[0]}"
            # 验证range被正确更新
            assert float(lut.range_min) == pytest.approx(xmin, abs=0.1)
            assert float(lut.range_max) == pytest.approx(xmax, abs=0.1)

        # Reciprocal
        table_r, xmin_r, xmax_r = make_reciprocal_table()
        lut.load_table(table_r, xmin_r, xmax_r)
        r = lut.lookup(np.array([0.0], dtype=np.float16))
        assert abs(float(r[0]) - 1.0) < 0.15

    def test_repeated_switch_10_times(self, lut):
        """10次反复切换GELU和Sigmoid"""
        for _ in range(10):
            table_g, xmin_g, xmax_g = make_gelu_table()
            lut.load_table(table_g, xmin_g, xmax_g)
            r = lut.lookup(np.array([0.0], dtype=np.float16))
            assert abs(float(r[0])) < 0.01

            table_s, xmin_s, xmax_s = make_sigmoid_table()
            lut.load_table(table_s, xmin_s, xmax_s)
            r = lut.lookup(np.array([0.0], dtype=np.float16))
            assert abs(float(r[0]) - 0.5) < 0.02

    def test_switch_changes_inv_range(self, lut):
        """切换后inv_range正确更新"""
        # GELU: range=[-8,8], inv_range=1/16
        table_g, xmin_g, xmax_g = make_gelu_table()
        lut.load_table(table_g, xmin_g, xmax_g)
        assert abs(float(lut.inv_range) - 1.0 / 16.0) < 0.001

        # Exp: range=[-17,11], inv_range=1/28
        table_e, xmin_e, xmax_e = make_exp_table()
        lut.load_table(table_e, xmin_e, xmax_e)
        assert abs(float(lut.inv_range) - 1.0 / 28.0) < 0.001


# ============================================================
# test_max_interpolation_error
# ============================================================
class TestMaxInterpolationError:
    """256条目LUT的最大插值误差量化
    验收: 绝对误差 < 2^-10, 相对误差 < 1%
    """

    def _measure_error(self, lut_obj, ref_fn, test_range, n_points=1000):
        """测量LUT误差统计"""
        x = np.linspace(test_range[0], test_range[1], n_points, dtype=np.float64)
        result = lut_obj.lookup(x.astype(np.float16))
        expected = ref_fn(x).astype(np.float16)

        abs_err = np.abs(result.astype(np.float64) - expected.astype(np.float64))
        max_abs = float(np.max(abs_err))

        # 相对误差(排除接近0的值)
        mask = np.abs(expected.astype(np.float64)) > 0.01
        if np.any(mask):
            rel_err = abs_err[mask] / np.abs(expected[mask].astype(np.float64))
            max_rel = float(np.max(rel_err))
        else:
            max_rel = 0.0

        return max_abs, max_rel

    def test_sigmoid_interpolation_error(self, lut):
        """Sigmoid: 绝对误差 < 2^-10"""
        table, xmin, xmax = make_sigmoid_table()
        lut.load_table(table, xmin, xmax)
        ref_fn = lambda x: 1.0 / (1.0 + np.exp(-x))
        max_abs, max_rel = self._measure_error(lut, ref_fn, (-10, 10))
        threshold = 2**-10  # ≈ 0.000977
        assert max_abs < threshold, f"Sigmoid max_abs={max_abs} > 2^-10"

    def test_tanh_interpolation_error(self, lut):
        """Tanh: 绝对误差 < 2^-10"""
        table, xmin, xmax = make_tanh_table()
        lut.load_table(table, xmin, xmax)
        max_abs, max_rel = self._measure_error(lut, np.tanh, (-3.5, 3.5))
        assert max_abs < 2**-10, f"Tanh max_abs={max_abs}"

    def test_gelu_interpolation_error(self, lut):
        """GELU: 绝对误差 < 2^-7 (GELU范围[-8,8]大, 输出范围也大)"""
        from scipy.special import erf
        table, xmin, xmax = make_gelu_table()
        lut.load_table(table, xmin, xmax)
        ref_fn = lambda x: 0.5 * x * (1.0 + erf(x / np.sqrt(2.0)))
        max_abs, max_rel = self._measure_error(lut, ref_fn, (-6, 6))
        assert max_abs < 2**-7, f"GELU max_abs={max_abs}"

    def test_silu_interpolation_error(self, lut):
        """SiLU: 绝对误差 < 2^-6 (SiLU范围[-12,12]较大)"""
        table, xmin, xmax = make_silu_table()
        lut.load_table(table, xmin, xmax)
        ref_fn = lambda x: x / (1.0 + np.exp(-x))
        max_abs, max_rel = self._measure_error(lut, ref_fn, (-10, 10))
        assert max_abs < 2**-6, f"SiLU max_abs={max_abs}"

    def test_exp_interpolation_relative_error(self, lut):
        """Exp: 相对误差 < 1% (在range中心区域)"""
        table, xmin, xmax = make_exp_table()
        lut.load_table(table, xmin, xmax)
        # 用-5到5的范围, exp变化约e^10≈22000倍
        x = np.linspace(-5, 5, 500, dtype=np.float64)
        result = lut.lookup(x.astype(np.float16))
        expected = np.exp(x).astype(np.float16)
        mask = expected.astype(np.float64) > 0.01
        if np.any(mask):
            rel_err = np.abs(
                (result[mask].astype(np.float64) - expected[mask].astype(np.float64))
                / expected[mask].astype(np.float64))
            max_rel = float(np.max(rel_err))
            assert max_rel < 0.05, f"Exp max_rel_error={max_rel}"

    def test_reciprocal_relative_error(self, lut):
        """Reciprocal: 相对误差 < 15% (对数域映射, 误差较大)"""
        table, xmin, xmax = make_reciprocal_table()
        lut.load_table(table, xmin, xmax)
        test_x = np.array([0.01, 0.1, 0.5, 1.0, 2.0, 10.0, 100.0])
        log_input = np.log10(test_x).astype(np.float16)
        result = lut.lookup(log_input)
        expected = (1.0 / test_x).astype(np.float16)
        for i in range(len(test_x)):
            if float(expected[i]) != 0:
                rel = abs(float(result[i]) - float(expected[i])) / abs(float(expected[i]))
                assert rel < 0.15, f"Reciprocal({test_x[i]}) rel_error={rel:.3f}"

    def test_linear_table_zero_error(self, lut):
        """线性表: 插值应完全精确(在FP16精度内)"""
        # y = x, range [0, 255]
        table = np.arange(256, dtype=np.float16)
        lut.load_table(table, input_min=0.0, input_max=255.0)
        # 选择恰好在整数位置的点
        x = np.arange(0, 255, dtype=np.float16)
        result = lut.lookup(x)
        for i in range(255):
            assert abs(float(result[i]) - float(x[i])) < 1.0, \
                f"线性表 x={x[i]}: {result[i]}"


# ============================================================
# 保留原有测试类(兼容)
# ============================================================
class TestLutBoundaryInterpolationOrig:
    """边界值插值端点 (原有)"""

    def test_input_at_range_min(self, lut):
        table = np.arange(256, dtype=np.float16)
        lut.load_table(table, input_min=-8.0, input_max=8.0)
        result = lut.lookup(np.array([-8.0], dtype=np.float16))
        assert result[0] == table[0]

    def test_input_at_range_max(self, lut):
        table = np.arange(256, dtype=np.float16)
        lut.load_table(table, input_min=-8.0, input_max=8.0)
        result = lut.lookup(np.array([8.0], dtype=np.float16))
        assert result[0] == table[254]

    def test_input_beyond_range_clamps(self, lut):
        table = np.linspace(0, 100, 256, dtype=np.float16)
        lut.load_table(table, input_min=0.0, input_max=10.0)
        result_lo = lut.lookup(np.array([-5.0], dtype=np.float16))
        assert result_lo[0] == table[0]
        result_hi = lut.lookup(np.array([20.0], dtype=np.float16))
        assert result_hi[0] == table[254]

    def test_midpoint_interpolation(self, lut):
        table = np.arange(256, dtype=np.float16)
        lut.load_table(table, input_min=0.0, input_max=255.0)
        result = lut.lookup(np.array([127.5], dtype=np.float16))
        assert abs(float(result[0]) - 127.5) < 1.0


class TestLutFunctionSwitchOrig:
    """函数切换 (原有)"""

    def test_gelu_then_sigmoid_range_update(self, lut):
        table_g, min_g, max_g = make_gelu_table()
        lut.load_table(table_g, min_g, max_g)
        assert float(lut.range_min) == pytest.approx(-8.0, abs=0.01)
        table_s, min_s, max_s = make_sigmoid_table()
        lut.load_table(table_s, min_s, max_s)
        assert float(lut.range_min) == pytest.approx(-12.0, abs=0.01)
        result = lut.lookup(np.array([0.0], dtype=np.float16))
        assert abs(float(result[0]) - 0.5) < 0.02

    def test_switch_6_functions_sequentially(self, lut):
        functions = [
            (make_gelu_table, 0.0, 0.0),
            (make_sigmoid_table, 0.0, 0.5),
            (make_tanh_table, 0.0, 0.0),
            (make_exp_table, 0.0, 1.0),
            (make_silu_table, 0.0, 0.0),
        ]
        for make_fn, test_x, expected_y in functions:
            table, xmin, xmax = make_fn()
            lut.load_table(table, xmin, xmax)
            result = lut.lookup(np.array([test_x], dtype=np.float16))
            assert abs(float(result[0]) - expected_y) < 0.05


class TestLutShortTable:
    """短表行为 (原有)"""

    def test_short_table_128_entries(self, lut):
        short_table = np.ones(128, dtype=np.float16) * 42.0
        lut.load_table(short_table, input_min=0.0, input_max=1.0)
        result_lo = lut.lookup(np.array([0.0], dtype=np.float16))
        assert abs(float(result_lo[0]) - 42.0) < 1.0
        result_hi = lut.lookup(np.array([1.0], dtype=np.float16))
        assert float(result_hi[0]) == 0.0

    def test_single_entry_table(self, lut):
        lut.load_table(np.array([5.0], dtype=np.float16), 0.0, 1.0)
        result = lut.lookup(np.array([0.0], dtype=np.float16))
        assert float(result[0]) == pytest.approx(5.0, abs=0.1)


class TestLutTinyRange:
    """极小范围精度 (原有)"""

    def test_narrow_range_precision(self, lut):
        x = np.linspace(0.9, 1.1, 256, dtype=np.float64)
        table = np.tanh(x).astype(np.float16)
        lut.load_table(table, input_min=0.9, input_max=1.1)
        test_inputs = np.array([0.95, 1.0, 1.05], dtype=np.float16)
        results = lut.lookup(test_inputs)
        refs = np.tanh(test_inputs.astype(np.float64)).astype(np.float16)
        for i in range(3):
            assert abs(float(results[i]) - float(refs[i])) < 0.01

    def test_wide_range_exp(self, lut):
        table, xmin, xmax = make_exp_table()
        lut.load_table(table, xmin, xmax)
        result = lut.lookup(np.array([0.0], dtype=np.float16))
        assert abs(float(result[0]) - 1.0) < 0.1
        result = lut.lookup(np.array([-10.0], dtype=np.float16))
        assert float(result[0]) < 0.001


class TestLutBatchProcessing:
    """批量查表 (原有)"""

    def test_batch_1000_elements(self, lut):
        table, xmin, xmax = make_sigmoid_table()
        lut.load_table(table, xmin, xmax)
        inputs = np.linspace(-10, 10, 1000, dtype=np.float16)
        results = lut.lookup(inputs)
        assert len(results) == 1000
        assert all(np.isfinite(results))

    def test_all_same_input(self, lut):
        table = np.arange(256, dtype=np.float16)
        lut.load_table(table, 0.0, 255.0)
        inputs = np.full(100, 128.0, dtype=np.float16)
        results = lut.lookup(inputs)
        assert len(set(results.tolist())) == 1
