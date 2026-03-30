"""LUT FP32 输出模式测试

验证 LutUnit.lookup(output_fp32=True) 的行为:
- FP32 输出精度高于 FP16 输出
- 6种激活函数的 FP32 精度
- FP32 输出 vs numpy 参考值
- FP32 vs FP16 输出一致性 (FP32 截断 = FP16)
"""
import numpy as np
import pytest
from sim.lut import (
    LutUnit, make_gelu_table, make_silu_table, make_sigmoid_table,
    make_exp_table, make_tanh_table, make_reciprocal_table,
)


@pytest.fixture
def lut():
    return LutUnit()


# 6种函数的 (生成器, 名称, numpy 参考函数)
def _gelu_ref(x):
    from scipy.special import erf
    return 0.5 * x * (1.0 + erf(x / np.sqrt(2.0)))


def _silu_ref(x):
    return x / (1.0 + np.exp(-x))


def _sigmoid_ref(x):
    return 1.0 / (1.0 + np.exp(-x))


def _exp_ref(x):
    return np.exp(x)


def _tanh_ref(x):
    return np.tanh(x)


FUNCTIONS = [
    (make_gelu_table, "GELU", _gelu_ref),
    (make_silu_table, "SiLU", _silu_ref),
    (make_sigmoid_table, "Sigmoid", _sigmoid_ref),
    (make_exp_table, "Exp", _exp_ref),
    (make_tanh_table, "Tanh", _tanh_ref),
]


# ============================================================
# FP32 输出基本功能
# ============================================================

class TestFP32OutputBasic:
    """output_fp32=True 的基本功能验证"""

    def test_identity_table_fp32(self, lut):
        """线性表: y=x, FP32 输出"""
        x_min, x_max = -1.0, 1.0
        table = np.linspace(x_min, x_max, 256, dtype=np.float16)
        lut.load_table(table, x_min, x_max)

        inputs = np.array([0.0, 0.5, -0.5], dtype=np.float16)
        result = lut.lookup(inputs, output_fp32=True)
        assert result.dtype == np.float32
        np.testing.assert_allclose(result, inputs.astype(np.float32), atol=0.01)

    def test_constant_table_fp32(self, lut):
        """常数表: y=42.0"""
        table = np.full(256, 42.0, dtype=np.float16)
        lut.load_table(table)
        inputs = np.array([-5, 0, 5], dtype=np.float16)
        result = lut.lookup(inputs, output_fp32=True)
        assert result.dtype == np.float32
        np.testing.assert_allclose(result, 42.0, atol=0.01)

    def test_fp32_output_type(self, lut):
        """确认 output_fp32=True 返回 float32"""
        table = np.zeros(256, dtype=np.float16)
        lut.load_table(table)
        result = lut.lookup(np.array([0.0], dtype=np.float16), output_fp32=True)
        assert result.dtype == np.float32

    def test_fp16_output_type(self, lut):
        """确认 output_fp32=False 返回 float16"""
        table = np.zeros(256, dtype=np.float16)
        lut.load_table(table)
        result = lut.lookup(np.array([0.0], dtype=np.float16), output_fp32=False)
        assert result.dtype == np.float16


# ============================================================
# FP32 vs FP16 输出一致性
# ============================================================

class TestFP32FP16Consistency:
    """FP32 输出截断后应等于 FP16 输出"""

    @pytest.mark.parametrize("make_fn,name,ref_fn", FUNCTIONS)
    def test_fp32_truncated_equals_fp16(self, lut, make_fn, name, ref_fn):
        """FP32 输出 cast 到 FP16 后应与直接 FP16 输出一致"""
        table, x_min, x_max = make_fn()
        lut.load_table(table, x_min, x_max)

        xs = np.linspace(float(x_min) * 0.9, float(x_max) * 0.9, 50,
                         dtype=np.float16)

        result_fp32 = lut.lookup(xs, output_fp32=True)
        result_fp16 = lut.lookup(xs, output_fp32=False)

        # FP32 截断为 FP16 应等于直接 FP16 输出
        fp32_as_fp16 = result_fp32.astype(np.float16)
        np.testing.assert_array_equal(
            fp32_as_fp16, result_fp16,
            err_msg=f"{name}: FP32→FP16 截断与 FP16 输出不一致")


# ============================================================
# 6种函数 FP32 精度验证
# ============================================================

class TestFP32Precision:
    """FP32 输出 vs numpy 参考值精度"""

    @pytest.mark.parametrize("make_fn,name,ref_fn", FUNCTIONS)
    def test_precision_100_points(self, lut, make_fn, name, ref_fn):
        """100个点 FP32 精度 vs numpy (atol < 0.05, rtol < 5%)"""
        table, x_min, x_max = make_fn()
        lut.load_table(table, x_min, x_max)

        # 在有效范围内均匀采样
        xs = np.linspace(float(x_min) * 0.8, float(x_max) * 0.8, 100)
        result = lut.lookup(xs.astype(np.float16), output_fp32=True)
        ref = ref_fn(xs)

        for i in range(len(xs)):
            err = abs(float(result[i]) - float(ref[i]))
            ok = err < 0.05 or (abs(ref[i]) > 0.01 and err / abs(ref[i]) < 0.05)
            assert ok, (
                f"{name} x={xs[i]:.4f}: FP32={result[i]:.6f}, "
                f"ref={ref[i]:.6f}, err={err:.6f}")

    @pytest.mark.parametrize("make_fn,name,ref_fn", FUNCTIONS)
    def test_fp32_more_precise_than_fp16(self, lut, make_fn, name, ref_fn):
        """FP32 输出平均误差应小于等于 FP16 输出"""
        table, x_min, x_max = make_fn()
        lut.load_table(table, x_min, x_max)

        xs = np.linspace(float(x_min) * 0.7, float(x_max) * 0.7, 200)
        result_fp32 = lut.lookup(xs.astype(np.float16), output_fp32=True)
        result_fp16 = lut.lookup(xs.astype(np.float16), output_fp32=False)
        ref = ref_fn(xs).astype(np.float64)

        err_fp32 = np.mean(np.abs(result_fp32.astype(np.float64) - ref))
        err_fp16 = np.mean(np.abs(result_fp16.astype(np.float64) - ref))

        # FP32 插值精度不低于 FP16 (允许微小差异: 表数据本身是 FP16 量化)
        assert err_fp32 <= err_fp16 * 1.2, (
            f"{name}: FP32 avg err ({err_fp32:.6f}) >> FP16 avg err ({err_fp16:.6f})")


# ============================================================
# 边界和 clamp FP32
# ============================================================

class TestFP32Boundary:
    """FP32 模式下的边界行为"""

    def test_clamp_below_range_fp32(self, lut):
        """x < range_min → FP32 输出也 clamp 到 table[0]"""
        table, x_min, x_max = make_silu_table()
        lut.load_table(table, x_min, x_max)

        result = lut.lookup(np.array([-100.0], dtype=np.float16), output_fp32=True)
        expected = float(table[0])
        assert abs(float(result[0]) - expected) < 0.01

    def test_clamp_above_range_fp32(self, lut):
        """x > range_max → FP32 输出也 clamp"""
        table, x_min, x_max = make_silu_table()
        lut.load_table(table, x_min, x_max)

        result = lut.lookup(np.array([100.0], dtype=np.float16), output_fp32=True)
        # 会 clamp 到 normalized=1.0 → 接近 table[254] 或 table[255]
        expected_hi = float(table[254])
        assert abs(float(result[0]) - expected_hi) < 1.0

    def test_zero_input_fp32(self, lut):
        """x=0 各函数的 FP32 输出"""
        for make_fn, name, ref_fn in FUNCTIONS:
            table, x_min, x_max = make_fn()
            lut.load_table(table, x_min, x_max)
            result = lut.lookup(np.array([0.0], dtype=np.float16), output_fp32=True)
            ref = ref_fn(np.array([0.0]))[0]
            assert abs(float(result[0]) - float(ref)) < 0.05, \
                f"{name}(0): FP32={result[0]:.6f}, ref={ref:.6f}"


# ============================================================
# 随机测试
# ============================================================

class TestFP32Random:
    """FP32 输出随机对比"""

    @pytest.mark.parametrize("make_fn,name,ref_fn", FUNCTIONS)
    def test_random_200_points(self, lut, make_fn, name, ref_fn):
        """200 个随机点 FP32 精度"""
        table, x_min, x_max = make_fn()
        lut.load_table(table, x_min, x_max)

        rng = np.random.default_rng(42)
        xs = rng.uniform(float(x_min), float(x_max), size=200)

        result = lut.lookup(xs.astype(np.float16), output_fp32=True)
        ref = ref_fn(xs)

        max_err = 0.0
        for i in range(200):
            err = abs(float(result[i]) - float(ref[i]))
            max_err = max(max_err, err)
            ok = err < 0.1 or (abs(ref[i]) > 0.01 and err / abs(ref[i]) < 0.1)
            assert ok, (
                f"{name} x={xs[i]:.4f}: FP32={result[i]:.6f}, "
                f"ref={ref[i]:.6f}, err={err:.6f}")


# ============================================================
# Reciprocal 函数 FP32 (特殊: 对数空间输入)
# ============================================================

class TestReciprocalFP32:
    """Reciprocal LUT FP32 精度"""

    def test_reciprocal_fp32_basic(self, lut):
        table, x_min, x_max = make_reciprocal_table()
        lut.load_table(table, x_min, x_max)

        # 输入是 log10(x), 输出是 1/x
        test_x = np.array([0.01, 0.1, 1.0, 10.0, 100.0])
        log_x = np.log10(test_x).astype(np.float16)
        result = lut.lookup(log_x, output_fp32=True)

        for i, x in enumerate(test_x):
            expected = 1.0 / x
            err = abs(float(result[i]) - expected)
            ok = err < 0.1 or err / expected < 0.1
            assert ok, f"1/{x}: FP32={result[i]:.6f}, expected={expected:.6f}"

    def test_reciprocal_fp32_random(self, lut):
        table, x_min, x_max = make_reciprocal_table()
        lut.load_table(table, x_min, x_max)

        rng = np.random.default_rng(99)
        # 生成 log 空间的随机输入
        log_xs = rng.uniform(float(x_min), float(x_max), size=50)
        result = lut.lookup(log_xs.astype(np.float16), output_fp32=True)

        for i, lx in enumerate(log_xs):
            x = 10.0 ** lx
            expected = 1.0 / x
            err = abs(float(result[i]) - expected)
            ok = err < 0.5 or (expected > 0.01 and err / expected < 0.2)
            assert ok, (
                f"1/10^{lx:.2f}: FP32={result[i]:.6f}, expected={expected:.6f}")
