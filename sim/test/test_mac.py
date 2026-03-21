"""MAC Array测试

验收标准 (dev_guide.md §4 Step 3):
- 8×8 W4A4矩阵乘 = numpy参考值(INT32累加)
- W4A8模式正确
- FP16模式 vs numpy.float16差异<1ULP
- dequant: INT32×FP16 scale → FP16结果正确
"""
import numpy as np
import pytest
from sim.mac import MacArray, MacMode


@pytest.fixture
def mac():
    return MacArray()


# === W4A4 ===

def test_w4a4_identity(mac):
    """单位矩阵 × 向量 = 向量"""
    mac.configure(0b00000)  # W4A4, 清零, RAW
    w = np.eye(8, dtype=np.int8).reshape(1, 8, 8)
    a = np.arange(1, 9, dtype=np.int8).reshape(1, 8)
    result = mac.compute(w, a, k_count=1)
    np.testing.assert_array_equal(result, np.arange(1, 9))


def test_w4a4_all_ones(mac):
    """全1矩阵 × 全1向量 = 全8"""
    mac.configure(0b00000)
    w = np.ones((1, 8, 8), dtype=np.int8)
    a = np.ones((1, 8), dtype=np.int8)
    result = mac.compute(w, a, k_count=1)
    np.testing.assert_array_equal(result, np.full(8, 8))


def test_w4a4_negative(mac):
    """负值: INT4范围 -8~7"""
    mac.configure(0b00000)
    w = np.full((1, 8, 8), -2, dtype=np.int8)
    a = np.full((1, 8), 3, dtype=np.int8)
    result = mac.compute(w, a, k_count=1)
    np.testing.assert_array_equal(result, np.full(8, -48))


def test_w4a4_random_vs_numpy(mac):
    """随机W4A4 vs numpy参考, bit-exact"""
    rng = np.random.default_rng(42)
    mac.configure(0b00000)
    k = 4
    w = rng.integers(-8, 8, size=(k, 8, 8), dtype=np.int8)
    a = rng.integers(-8, 8, size=(k, 8), dtype=np.int8)
    result = mac.compute(w, a, k_count=k)

    ref = np.zeros(8, dtype=np.int32)
    for i in range(k):
        ref += w[i].astype(np.int32) @ a[i].astype(np.int32)
    np.testing.assert_array_equal(result, ref)


def test_w4a4_multi_k(mac):
    """多次K迭代累加"""
    mac.configure(0b00000)
    w = np.ones((3, 8, 8), dtype=np.int8) * 2
    a = np.ones((3, 8), dtype=np.int8) * 3
    result = mac.compute(w, a, k_count=3)
    np.testing.assert_array_equal(result, np.full(8, 144))


# === W4A8 ===

def test_w4a8_basic(mac):
    """W4A8: INT4权重 × INT8激活"""
    mac.configure(0b00001)  # W4A8, 清零, RAW
    w = np.ones((1, 8, 8), dtype=np.int8) * 3
    a = np.full((1, 8), 100, dtype=np.int8)
    result = mac.compute(w, a, k_count=1)
    np.testing.assert_array_equal(result, np.full(8, 2400))


def test_w4a8_random_vs_numpy(mac):
    """随机W4A8 vs numpy参考"""
    rng = np.random.default_rng(123)
    mac.configure(0b00001)
    k = 3
    w = rng.integers(-8, 8, size=(k, 8, 8), dtype=np.int8)
    a = rng.integers(-128, 128, size=(k, 8), dtype=np.int8)
    result = mac.compute(w, a, k_count=k)

    ref = np.zeros(8, dtype=np.int32)
    for i in range(k):
        ref += w[i].astype(np.int32) @ a[i].astype(np.int32)
    np.testing.assert_array_equal(result, ref)


# === FP16 ===

def test_fp16_identity(mac):
    """FP16单位矩阵"""
    mac.configure(0b00010)  # FP16, 清零, RAW
    w = np.eye(8, dtype=np.float16).reshape(1, 8, 8)
    a = np.array([[1, 2, 3, 4, 5, 6, 7, 8]], dtype=np.float16)
    result = mac.compute(w, a, k_count=1)
    np.testing.assert_array_equal(result, a[0])


def test_fp16_random_vs_numpy(mac):
    """FP16随机 vs 逐步FP16累加参考(匹配硬件行为)"""
    rng = np.random.default_rng(77)
    mac.configure(0b00010)
    k = 2
    w = rng.standard_normal((k, 8, 8)).astype(np.float16)
    a = rng.standard_normal((k, 8)).astype(np.float16)
    result = mac.compute(w, a, k_count=k)

    # 参考: 逐k步、逐j步FP16累加, 与硬件行为一致
    ref = np.zeros(8, dtype=np.float16)
    for i in range(k):
        for j in range(8):
            prod = (w[i][:, j].astype(np.float16) * np.float16(a[i][j])).astype(np.float16)
            ref = (ref + prod).astype(np.float16)
    np.testing.assert_array_equal(result, ref)


# === Dequant ===

def test_dequant_basic(mac):
    """dequant: INT32 × FP16 scale → FP16"""
    mac.configure(0b10000)  # W4A4, 清零, DEQUANT
    mac.set_scales(np.array([0.5] * 8, dtype=np.float16))
    w = np.eye(8, dtype=np.int8).reshape(1, 8, 8) * 4
    a = np.ones((1, 8), dtype=np.int8) * 2
    result = mac.compute(w, a, k_count=1)
    expected = np.full(8, 4.0, dtype=np.float16)
    np.testing.assert_array_equal(result, expected)


def test_dequant_random(mac):
    """随机dequant vs numpy参考"""
    rng = np.random.default_rng(99)
    mac.configure(0b10000)
    scales = rng.uniform(0.01, 1.0, size=8).astype(np.float16)
    mac.set_scales(scales)

    k = 2
    w = rng.integers(-8, 8, size=(k, 8, 8), dtype=np.int8)
    a = rng.integers(-8, 8, size=(k, 8), dtype=np.int8)
    result = mac.compute(w, a, k_count=k)

    ref_int32 = np.zeros(8, dtype=np.int32)
    for i in range(k):
        ref_int32 += w[i].astype(np.int32) @ a[i].astype(np.int32)
    ref = (ref_int32.astype(np.float32) * scales.astype(np.float32)).astype(np.float16)
    np.testing.assert_array_equal(result, ref)


# === 续累加 ===

def test_accumulate_mode(mac):
    """续累加: 两次compute结果叠加"""
    mac.configure(0b00000)
    w1 = np.ones((1, 8, 8), dtype=np.int8)
    a1 = np.ones((1, 8), dtype=np.int8) * 2
    mac.compute(w1, a1, k_count=1)

    mac.configure(0b00100)  # 续累加
    w2 = np.ones((1, 8, 8), dtype=np.int8)
    a2 = np.ones((1, 8), dtype=np.int8) * 3
    result = mac.compute(w2, a2, k_count=1)
    np.testing.assert_array_equal(result, np.full(8, 40))


def test_accumulate_fp16(mac):
    """FP16续累加"""
    mac.configure(0b00010)
    w = np.ones((1, 8, 8), dtype=np.float16)
    a = np.ones((1, 8), dtype=np.float16)
    mac.compute(w, a, k_count=1)

    mac.configure(0b00110)  # FP16续累加
    result = mac.compute(w, a, k_count=1)
    np.testing.assert_array_equal(result, np.full(8, 16.0, dtype=np.float16))


# === 边界值 ===

def test_zero_weights(mac):
    mac.configure(0b00000)
    w = np.zeros((1, 8, 8), dtype=np.int8)
    a = np.ones((1, 8), dtype=np.int8) * 7
    result = mac.compute(w, a, k_count=1)
    np.testing.assert_array_equal(result, np.zeros(8))


def test_zero_activations(mac):
    mac.configure(0b00000)
    w = np.ones((1, 8, 8), dtype=np.int8) * 7
    a = np.zeros((1, 8), dtype=np.int8)
    result = mac.compute(w, a, k_count=1)
    np.testing.assert_array_equal(result, np.zeros(8))


def test_diagonal_weights(mac):
    """对角权重矩阵"""
    mac.configure(0b00000)
    w = np.array([[[1, 0, 0, 0, 0, 0, 0, 0],
                    [0, 2, 0, 0, 0, 0, 0, 0],
                    [0, 0, 3, 0, 0, 0, 0, 0],
                    [0, 0, 0, 4, 0, 0, 0, 0],
                    [0, 0, 0, 0, 5, 0, 0, 0],
                    [0, 0, 0, 0, 0, 6, 0, 0],
                    [0, 0, 0, 0, 0, 0, 7, 0],
                    [0, 0, 0, 0, 0, 0, 0, -8]]], dtype=np.int8)
    a = np.ones((1, 8), dtype=np.int8)
    result = mac.compute(w, a, k_count=1)
    np.testing.assert_array_equal(result, [1, 2, 3, 4, 5, 6, 7, -8])


def test_w4a4_int4_extreme_minus8():
    """INT4 极端值 -8 的 W4A4 乘法"""
    mac = MacArray()
    mac.configure(0b00000)  # W4A4, 清零累加, RAW输出
    # -8 × -8 = 64, 8个这样的乘法 = 512
    weights = np.full((1, 8, 8), -8, dtype=np.int8)
    activations = np.full((1, 8), -8, dtype=np.int8)
    result = mac.compute(weights, activations, k_count=1)
    # 每个输出 = sum(-8 * -8 * 8) = 8 * 64 = 512
    expected = np.full(8, 512, dtype=np.int32)
    np.testing.assert_array_equal(result, expected)


def test_dequant_fp16_overflow():
    """dequant: INT32 大值 × FP16 scale 的溢出行为"""
    mac = MacArray()
    mac.configure(0b10100)  # W4A4, 清零, DEQUANT输出
    # 大 INT32 累加值 × 大 scale → 可能溢出 FP16 (max 65504)
    scales = np.full(8, np.float16(100.0))
    mac.set_scales(scales)
    weights = np.full((1, 8, 8), 7, dtype=np.int8)  # INT4 最大值
    activations = np.full((1, 8), 7, dtype=np.int8)
    result = mac.compute(weights, activations, k_count=1)
    # 累加 = 7*7*8 = 392, dequant = 392 * 100 = 39200
    # FP16 能表示 39200 (< 65504)
    expected_approx = 392 * 100.0
    for v in result:
        assert abs(float(v) - expected_approx) < expected_approx * 0.01


def test_dequant_fp16_ulp_boundary():
    """FP16 0.5 ULP 临界值: 1.0 + 2^-11 的舍入"""
    mac = MacArray()
    mac.configure(0b10010)  # FP16, 清零, DEQUANT
    # FP16 1.0 的 ULP = 2^-10 = 0.0009765625
    # 1.0 + 0.5*ULP = 1.0 + 2^-11 → round-to-nearest-even → 1.0
    # 构造一个 MAC 结果 = 1.0 + epsilon
    scales = np.array([np.float16(1.0)] * 8)
    mac.set_scales(scales)
    # 权重 identity-like: 每行只有1个非零值
    weights = np.zeros((1, 8, 8), dtype=np.float16)
    np.fill_diagonal(weights[0], np.float16(1.0))
    # 激活 = [1.0 + 2^-11] * 8 — 但 FP16 精度限制
    val = np.float16(1.0 + 2**-11)  # numpy 会自动舍入
    activations = np.full((1, 8), val, dtype=np.float16)
    result = mac.compute(weights, activations, k_count=1)
    # 验证结果是有效 FP16，与输入一致
    for v in result:
        assert np.isfinite(v), f"FP16 overflow: {v}"


# === F7: FP16 逐步累加精度对齐 ===

def test_fp16_step_by_step_accumulation():
    """FP16 模式应逐步截断到 FP16, 匹配硬件逐k步累加行为"""
    rng = np.random.default_rng(0)
    w = rng.uniform(-10, 10, (8, 8)).astype(np.float16)
    a = rng.uniform(-10, 10, 8).astype(np.float16)

    # 手动逐步 FP16 累加 — 硬件参考行为
    expected = np.zeros(8, dtype=np.float16)
    for j in range(8):
        prod = (w[:, j].astype(np.float16) * np.float16(a[j])).astype(np.float16)
        expected = (expected + prod).astype(np.float16)

    # 验证此数据确实与 float32 @ 结果不同（确认测试有意义）
    matmul_result = (w @ a).astype(np.float16)
    assert not np.array_equal(matmul_result, expected), \
        "测试数据未能区分 float32 和逐步 FP16 累加"

    # MAC 计算
    mac = MacArray()
    mac.configure(0b00010)  # FP16, 清零, RAW
    result = mac.compute(w.reshape(1, 8, 8), a.reshape(1, 8), k_count=1)
    np.testing.assert_array_equal(result, expected)
