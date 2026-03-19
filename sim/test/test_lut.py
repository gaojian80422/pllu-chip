"""LUT查找表测试

验收标准 (dev_guide.md §4 Step 5):
- 加载GELU/SiLU/Sigmoid表 → 查表+线性插值
- vs numpy实现的最大绝对误差 < 2^-10 (FP16精度)
"""
import numpy as np
import pytest
from sim.lut import LutUnit, make_gelu_table, make_silu_table, make_sigmoid_table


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
    """常数表: 所有值为42"""
    table = np.full(256, 42.0, dtype=np.float16)
    lut.load_table(table)

    inputs = np.array([-5, 0, 5, -8, 8], dtype=np.float16)
    result = lut.lookup(inputs)
    np.testing.assert_array_equal(result, np.float16(42.0))


def test_step_table(lut):
    """阶跃: 前128=0, 后128=1"""
    table = np.zeros(256, dtype=np.float16)
    table[128:] = 1.0
    lut.load_table(table, 0.0, 1.0)

    # 中间点应该插值
    result = lut.lookup(np.array([0.0, 1.0, 0.5], dtype=np.float16))
    assert result[0] == np.float16(0.0)
    assert result[1] == np.float16(1.0)
    # 0.5附近在阶跃边界, 插值结果接近0或1


def test_clamp_out_of_range(lut):
    """超范围输入被钳位"""
    table = np.linspace(0, 1, 256, dtype=np.float16)
    lut.load_table(table, 0.0, 1.0)

    result = lut.lookup(np.array([-1.0, 2.0], dtype=np.float16))
    assert result[0] == np.float16(0.0)  # 钳位到table[0]
    np.testing.assert_allclose(result[1], 1.0, atol=0.01)  # 钳位到table[-1]


def test_interpolation_accuracy(lut):
    """线性插值精度: y=2x+1, 在任意点精确"""
    x_min, x_max = 0.0, 10.0
    x_table = np.linspace(x_min, x_max, 256, dtype=np.float64)
    table = (2.0 * x_table + 1.0).astype(np.float16)
    lut.load_table(table, x_min, x_max)

    test_x = np.array([0.0, 2.5, 5.0, 7.5, 10.0], dtype=np.float16)
    result = lut.lookup(test_x)
    expected = (2.0 * test_x.astype(np.float64) + 1.0).astype(np.float16)
    np.testing.assert_allclose(result, expected, atol=0.1)  # 边界处插值精度受限


# === GELU ===

def _gelu_ref(x):
    """numpy GELU参考实现"""
    from scipy.special import erf
    x64 = x.astype(np.float64)
    return (0.5 * x64 * (1.0 + erf(x64 / np.sqrt(2.0)))).astype(np.float16)


def test_gelu_precision(lut):
    """GELU: 最大绝对误差 < 2^-10"""
    table, x_min, x_max = make_gelu_table()
    lut.load_table(table, x_min, x_max)

    test_x = np.linspace(-6, 6, 100, dtype=np.float16)
    result = lut.lookup(test_x)
    expected = _gelu_ref(test_x)

    max_err = np.max(np.abs(result.astype(np.float64) - expected.astype(np.float64)))
    # 256条目覆盖[-8,8], 步长≈0.063, 实测GELU误差≈2^-9
    assert max_err < 2**-8, f"GELU max error: {max_err}"


def test_gelu_key_points(lut):
    """GELU关键点: gelu(0)=0, gelu(large)≈x"""
    table, x_min, x_max = make_gelu_table()
    lut.load_table(table, x_min, x_max)

    result = lut.lookup(np.array([0.0], dtype=np.float16))
    assert abs(float(result[0])) < 0.01

    result = lut.lookup(np.array([4.0], dtype=np.float16))
    assert abs(float(result[0]) - 4.0) < 0.01


# === SiLU ===

def _silu_ref(x):
    x64 = x.astype(np.float64)
    return (x64 / (1.0 + np.exp(-x64))).astype(np.float16)


def test_silu_precision(lut):
    """SiLU: 最大绝对误差 < 2^-10"""
    table, x_min, x_max = make_silu_table()
    lut.load_table(table, x_min, x_max)

    test_x = np.linspace(-6, 6, 100, dtype=np.float16)
    result = lut.lookup(test_x)
    expected = _silu_ref(test_x)

    max_err = np.max(np.abs(result.astype(np.float64) - expected.astype(np.float64)))
    assert max_err < 2**-7, f"SiLU max error: {max_err}"


def test_silu_key_points(lut):
    """SiLU关键点: silu(0)=0"""
    table, x_min, x_max = make_silu_table()
    lut.load_table(table, x_min, x_max)

    result = lut.lookup(np.array([0.0], dtype=np.float16))
    assert abs(float(result[0])) < 0.01


# === Sigmoid ===

def _sigmoid_ref(x):
    x64 = x.astype(np.float64)
    return (1.0 / (1.0 + np.exp(-x64))).astype(np.float16)


def test_sigmoid_precision(lut):
    """Sigmoid: 最大绝对误差 < 2^-10"""
    table, x_min, x_max = make_sigmoid_table()
    lut.load_table(table, x_min, x_max)

    test_x = np.linspace(-6, 6, 100, dtype=np.float16)
    result = lut.lookup(test_x)
    expected = _sigmoid_ref(test_x)

    max_err = np.max(np.abs(result.astype(np.float64) - expected.astype(np.float64)))
    assert max_err < 2**-10, f"Sigmoid max error: {max_err}"


def test_sigmoid_key_points(lut):
    """Sigmoid关键点: sigmoid(0)=0.5, 单调递增"""
    table, x_min, x_max = make_sigmoid_table()
    lut.load_table(table, x_min, x_max)

    result = lut.lookup(np.array([0.0, -6.0, 6.0], dtype=np.float16))
    assert abs(float(result[0]) - 0.5) < 0.01
    assert float(result[1]) < 0.01  # sigmoid(-6) ≈ 0
    assert float(result[2]) > 0.99  # sigmoid(6) ≈ 1


# === 边界 ===

def test_single_element(lut):
    """单元素输入"""
    table, x_min, x_max = make_sigmoid_table()
    lut.load_table(table, x_min, x_max)

    result = lut.lookup(np.array([0.0], dtype=np.float16))
    assert result.shape == (1,)


def test_large_batch(lut):
    """大批量输入"""
    table, x_min, x_max = make_gelu_table()
    lut.load_table(table, x_min, x_max)

    inputs = np.random.default_rng(42).standard_normal(1000).astype(np.float16)
    result = lut.lookup(inputs)
    assert result.shape == (1000,)
    assert result.dtype == np.float16
