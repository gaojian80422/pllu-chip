"""LUT查找表测试

验收标准 (dev_guide.md §4 Step 5, R9更新):
- 实现带范围配置的LUT (range_min, range_max, inv_range预计算)
- 预置表: GELU/SiLU/Sigmoid/Exp/Tanh/Reciprocal
- 每种函数查表+插值 vs numpy, 精度达标
- 边界测试: 超range输入clamp到边界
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


# === 基本功能 ===

def test_identity_table(lut):
    """线性表: y=x"""
    x_min, x_max = -1.0, 1.0
    table = np.linspace(x_min, x_max, 256, dtype=np.float16)
    lut.load_table(table, x_min, x_max)

    inputs = np.array([0.0, 0.5, -0.5, 1.0, -1.0], dtype=np.float16)
    result = lut.lookup(inputs)
    np.testing.assert_allclose(result, inputs, atol=0.01)


def test_constant_table(lut):
    table = np.full(256, 42.0, dtype=np.float16)
    lut.load_table(table)
    inputs = np.array([-5, 0, 5, -8, 8], dtype=np.float16)
    result = lut.lookup(inputs)
    np.testing.assert_array_equal(result, np.float16(42.0))


def test_clamp_out_of_range(lut):
    table = np.linspace(0, 1, 256, dtype=np.float16)
    lut.load_table(table, 0.0, 1.0)
    result = lut.lookup(np.array([-1.0, 2.0], dtype=np.float16))
    assert result[0] == np.float16(0.0)
    np.testing.assert_allclose(result[1], 1.0, atol=0.01)


def test_inv_range_precomputed(lut):
    """验证inv_range在load_table时预计算"""
    lut.load_table(np.zeros(256, dtype=np.float16), -4.0, 4.0)
    np.testing.assert_allclose(float(lut.inv_range), 1.0 / 8.0, rtol=1e-3)


# === GELU: range [-8, 8] ===

def _gelu_ref(x):
    from scipy.special import erf
    x64 = x.astype(np.float64)
    return (0.5 * x64 * (1.0 + erf(x64 / np.sqrt(2.0)))).astype(np.float16)


def test_gelu_precision(lut):
    table, x_min, x_max = make_gelu_table()
    lut.load_table(table, x_min, x_max)
    test_x = np.linspace(-6, 6, 100, dtype=np.float16)
    result = lut.lookup(test_x)
    expected = _gelu_ref(test_x)
    max_err = np.max(np.abs(result.astype(np.float64) - expected.astype(np.float64)))
    assert max_err < 2**-8, f"GELU max error: {max_err}"


def test_gelu_key_points(lut):
    table, x_min, x_max = make_gelu_table()
    lut.load_table(table, x_min, x_max)
    result = lut.lookup(np.array([0.0, 4.0], dtype=np.float16))
    assert abs(float(result[0])) < 0.01
    assert abs(float(result[1]) - 4.0) < 0.01


# === SiLU: range [-12, 12] (R9扩展) ===

def _silu_ref(x):
    x64 = x.astype(np.float64)
    return (x64 / (1.0 + np.exp(-x64))).astype(np.float16)


def test_silu_precision(lut):
    table, x_min, x_max = make_silu_table()
    assert x_min == -12.0 and x_max == 12.0  # R9范围
    lut.load_table(table, x_min, x_max)
    test_x = np.linspace(-10, 10, 100, dtype=np.float16)
    result = lut.lookup(test_x)
    expected = _silu_ref(test_x)
    max_err = np.max(np.abs(result.astype(np.float64) - expected.astype(np.float64)))
    assert max_err < 2**-6, f"SiLU max error: {max_err}"


def test_silu_key_points(lut):
    table, x_min, x_max = make_silu_table()
    lut.load_table(table, x_min, x_max)
    result = lut.lookup(np.array([0.0], dtype=np.float16))
    assert abs(float(result[0])) < 0.01


# === Sigmoid: range [-12, 12] (R9扩展) ===

def _sigmoid_ref(x):
    x64 = x.astype(np.float64)
    return (1.0 / (1.0 + np.exp(-x64))).astype(np.float16)


def test_sigmoid_precision(lut):
    table, x_min, x_max = make_sigmoid_table()
    assert x_min == -12.0 and x_max == 12.0
    lut.load_table(table, x_min, x_max)
    test_x = np.linspace(-10, 10, 100, dtype=np.float16)
    result = lut.lookup(test_x)
    expected = _sigmoid_ref(test_x)
    max_err = np.max(np.abs(result.astype(np.float64) - expected.astype(np.float64)))
    assert max_err < 2**-8, f"Sigmoid max error: {max_err}"


def test_sigmoid_key_points(lut):
    table, x_min, x_max = make_sigmoid_table()
    lut.load_table(table, x_min, x_max)
    result = lut.lookup(np.array([0.0, -10.0, 10.0], dtype=np.float16))
    assert abs(float(result[0]) - 0.5) < 0.01
    assert float(result[1]) < 0.01
    assert float(result[2]) > 0.99


# === Exp: range [-17, 11] (R9新增) ===

def test_exp_precision(lut):
    table, x_min, x_max = make_exp_table()
    assert x_min == -17.0 and x_max == 11.0
    lut.load_table(table, x_min, x_max)
    test_x = np.linspace(-10, 10, 100, dtype=np.float16)
    result = lut.lookup(test_x)
    expected = np.exp(test_x.astype(np.float64)).astype(np.float16)
    # 指数函数动态范围大, 用相对误差
    mask = expected > 0
    rel_err = np.abs((result[mask].astype(np.float64) - expected[mask].astype(np.float64))
                     / expected[mask].astype(np.float64))
    assert np.max(rel_err) < 0.05, f"Exp max rel error: {np.max(rel_err)}"


def test_exp_key_points(lut):
    table, x_min, x_max = make_exp_table()
    lut.load_table(table, x_min, x_max)
    result = lut.lookup(np.array([0.0], dtype=np.float16))
    np.testing.assert_allclose(float(result[0]), 1.0, atol=0.05)


# === Tanh: range [-4, 4] (R9新增) ===

def test_tanh_precision(lut):
    table, x_min, x_max = make_tanh_table()
    assert x_min == -4.0 and x_max == 4.0
    lut.load_table(table, x_min, x_max)
    test_x = np.linspace(-3.5, 3.5, 100, dtype=np.float16)
    result = lut.lookup(test_x)
    expected = np.tanh(test_x.astype(np.float64)).astype(np.float16)
    max_err = np.max(np.abs(result.astype(np.float64) - expected.astype(np.float64)))
    assert max_err < 2**-8, f"Tanh max error: {max_err}"


def test_tanh_key_points(lut):
    table, x_min, x_max = make_tanh_table()
    lut.load_table(table, x_min, x_max)
    result = lut.lookup(np.array([0.0, 3.0, -3.0], dtype=np.float16))
    assert abs(float(result[0])) < 0.01
    assert float(result[1]) > 0.99
    assert float(result[2]) < -0.99


# === Reciprocal: range [0.001, 1000], 对数间距 (R9新增) ===

def test_reciprocal_precision(lut):
    """Reciprocal表: 输入log10(x), 输出1/x"""
    table, log_min, log_max = make_reciprocal_table()
    lut.load_table(table, log_min, log_max)
    # 输入需先取log10
    test_x = np.array([0.1, 0.5, 1.0, 2.0, 10.0, 100.0], dtype=np.float64)
    log_input = np.log10(test_x).astype(np.float16)
    result = lut.lookup(log_input)
    expected = (1.0 / test_x).astype(np.float16)
    for i in range(len(test_x)):
        if float(expected[i]) != 0:
            rel = abs(float(result[i]) - float(expected[i])) / abs(float(expected[i]))
            assert rel < 0.15, f"Reciprocal({test_x[i]}) error: {rel:.2%}"


def test_reciprocal_key_points(lut):
    table, log_min, log_max = make_reciprocal_table()
    lut.load_table(table, log_min, log_max)
    # 1/1 = 1, log10(1) = 0
    result = lut.lookup(np.array([0.0], dtype=np.float16))
    np.testing.assert_allclose(float(result[0]), 1.0, rtol=0.1)


# === 边界 ===

def test_single_element(lut):
    table, x_min, x_max = make_sigmoid_table()
    lut.load_table(table, x_min, x_max)
    result = lut.lookup(np.array([0.0], dtype=np.float16))
    assert result.shape == (1,)


def test_large_batch(lut):
    table, x_min, x_max = make_gelu_table()
    lut.load_table(table, x_min, x_max)
    inputs = np.random.default_rng(42).standard_normal(1000).astype(np.float16)
    result = lut.lookup(inputs)
    assert result.shape == (1000,)
    assert result.dtype == np.float16
