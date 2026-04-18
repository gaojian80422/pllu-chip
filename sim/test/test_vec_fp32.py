"""VEC ALU FP32 模式测试

验证 vec_execute 的 input_fp32/output_fp32 参数组合:
- FP32→FP32: 全 FP32 通路 (2 slot 读 → 运算 → 2 slot 写)
- FP16→FP32: 输入 FP16 upcast, 输出保留 FP32 精度
- FP32→FP16: 输入 FP32, 输出截断为 FP16
- FP32 支持操作: ADD/SUB/MUL/MAX/MIN/ABS/NEG/SCALE
- 特殊值: NaN/Inf/denormal 在 FP32 精度下的行为
- lane_mask 在 FP32 模式下的正确性
"""
import numpy as np
import pytest
from sim.vec import vec_execute, VecOp, LANES


def _fp32(vals):
    return np.array(vals, dtype=np.float32)


def _fp16(vals):
    return np.array(vals, dtype=np.float16)


def _zeros32():
    return np.zeros(LANES, dtype=np.float32)


# FP32 支持的操作
FP32_OPS = [VecOp.ADD, VecOp.SUB, VecOp.MUL, VecOp.MAX, VecOp.MIN,
            VecOp.ABS, VecOp.NEG, VecOp.SCALE]

# FP32 特殊值
FP32_SPECIALS = [
    (np.float32(0.0), "+0"),
    (np.float32(-0.0), "-0"),
    (np.float32('inf'), "+Inf"),
    (np.float32('-inf'), "-Inf"),
    (np.float32('nan'), "NaN"),
    (np.float32(1.175e-38), "denormal"),  # 接近 FP32 最小正规数
]


# ============================================================
# FP32 输入 + FP32 输出: 基本运算
# ============================================================

class TestFP32InOut:
    """FP32 全通路: input_fp32=True, output_fp32=True"""

    def test_add_basic(self):
        a = _fp32([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0])
        b = _fp32([0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8])
        result = vec_execute(VecOp.ADD, a, b, input_fp32=True, output_fp32=True)
        expected = a + b
        assert result.dtype == np.float32
        np.testing.assert_array_almost_equal(result, expected, decimal=6)

    def test_add_large_values(self):
        """FP32 可以精确表示 FP16 会溢出的大数"""
        a = _fp32([100000.0, -100000.0, 50000.0, -50000.0,
                   65536.0, -65536.0, 1e10, -1e10])
        b = _fp32([1.0] * LANES)
        result = vec_execute(VecOp.ADD, a, b, input_fp32=True, output_fp32=True)
        np.testing.assert_array_almost_equal(result, a + b, decimal=0)

    def test_add_small_diff(self):
        """FP32 精度: 1.0 + 1e-7 在 FP32 中可区分, FP16 中不行"""
        a = _fp32([1.0] * LANES)
        b = _fp32([1e-7] * LANES)
        result = vec_execute(VecOp.ADD, a, b, input_fp32=True, output_fp32=True)
        # FP32 精度约 7 位有效数字
        for i in range(LANES):
            assert result[i] != 1.0, f"lane {i}: FP32 应能区分 1.0+1e-7"

    def test_sub_basic(self):
        a = _fp32([10.5, 20.3, 30.7, 40.1, 50.9, 60.2, 70.6, 80.4])
        b = _fp32([0.5, 0.3, 0.7, 0.1, 0.9, 0.2, 0.6, 0.4])
        result = vec_execute(VecOp.SUB, a, b, input_fp32=True, output_fp32=True)
        np.testing.assert_array_almost_equal(result, a - b, decimal=6)

    def test_sub_cancel(self):
        """相减消去: FP32 精度"""
        a = _fp32([1.0000001] * LANES)
        b = _fp32([1.0000000] * LANES)
        result = vec_execute(VecOp.SUB, a, b, input_fp32=True, output_fp32=True)
        for i in range(LANES):
            assert result[i] > 0, f"lane {i}: 应大于 0"
            assert abs(result[i] - 1e-7) < 1e-6

    def test_mul_basic(self):
        a = _fp32([2.0, 3.0, 4.0, 5.0, 1.5, 2.5, 3.5, 0.5])
        b = _fp32([3.0, 2.0, 1.5, 0.5, 4.0, 2.0, 1.0, 8.0])
        result = vec_execute(VecOp.MUL, a, b, input_fp32=True, output_fp32=True)
        np.testing.assert_array_almost_equal(result, a * b, decimal=6)

    def test_mul_large_small(self):
        """大数 × 小数: FP32 精度优势"""
        a = _fp32([1e15, 1e-15, 1e10, 1e-10, 1e20, 1e-20, 1e5, 1e-5])
        b = _fp32([1e-15, 1e15, 1e-10, 1e10, 1e-20, 1e20, 1e-5, 1e5])
        result = vec_execute(VecOp.MUL, a, b, input_fp32=True, output_fp32=True)
        for i in range(LANES):
            np.testing.assert_allclose(result[i], 1.0, rtol=1e-6,
                                       err_msg=f"lane {i}")

    def test_max_basic(self):
        a = _fp32([1.0, -2.0, 3.0, -4.0, 5.0, -6.0, 7.0, -8.0])
        b = _fp32([-1.0, 2.0, -3.0, 4.0, -5.0, 6.0, -7.0, 8.0])
        result = vec_execute(VecOp.MAX, a, b, input_fp32=True, output_fp32=True)
        np.testing.assert_array_equal(result, np.maximum(a, b))

    def test_min_basic(self):
        a = _fp32([1.0, -2.0, 3.0, -4.0, 5.0, -6.0, 7.0, -8.0])
        b = _fp32([-1.0, 2.0, -3.0, 4.0, -5.0, 6.0, -7.0, 8.0])
        result = vec_execute(VecOp.MIN, a, b, input_fp32=True, output_fp32=True)
        np.testing.assert_array_equal(result, np.minimum(a, b))

    def test_abs_basic(self):
        a = _fp32([-1.0, 2.0, -3.0, 0.0, -0.5, 0.5, -100.0, 1.0])
        b = _zeros32()
        result = vec_execute(VecOp.ABS, a, b, input_fp32=True, output_fp32=True)
        np.testing.assert_array_equal(result, np.abs(a))

    def test_neg_basic(self):
        a = _fp32([1.0, -2.0, 0.0, 3.14, -2.718, 100.0, -0.001, 0.001])
        b = _zeros32()
        result = vec_execute(VecOp.NEG, a, b, input_fp32=True, output_fp32=True)
        np.testing.assert_array_equal(result, -a)

    def test_scale_basic(self):
        a = _fp32([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0])
        b = _fp32([0.5] + [0.0] * 7)  # B[0] 广播
        result = vec_execute(VecOp.SCALE, a, b, input_fp32=True, output_fp32=True)
        expected = a * np.float32(0.5)
        np.testing.assert_array_almost_equal(result, expected, decimal=6)

    def test_scale_small_factor(self):
        """SCALE 用小因子: FP32 不丢精度"""
        a = _fp32([1.0] * LANES)
        b = _fp32([1e-7] + [0.0] * 7)
        result = vec_execute(VecOp.SCALE, a, b, input_fp32=True, output_fp32=True)
        for i in range(LANES):
            assert result[i] != 0.0, f"lane {i}: FP32 scale by 1e-7 不应为 0"
            np.testing.assert_allclose(result[i], 1e-7, rtol=1e-5)


# ============================================================
# FP16 输入 + FP32 输出: upcast 通路
# ============================================================

class TestFP16InFP32Out:
    """input_fp32=False, output_fp32=True: FP16 输入 upcast 后 FP32 输出"""

    def test_add_preserves_fp16_input(self):
        """输入 FP16, 输出 FP32 — 结果精度不超过 FP16 输入精度"""
        a = _fp16([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0])
        b = _fp16([0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5])
        result = vec_execute(VecOp.ADD, a, b, input_fp32=False, output_fp32=True)
        assert result.dtype == np.float32
        expected = a.astype(np.float32) + b.astype(np.float32)
        np.testing.assert_array_almost_equal(result, expected, decimal=3)

    def test_mul_upcast(self):
        a = _fp16([2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0])
        b = _fp16([0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8])
        result = vec_execute(VecOp.MUL, a, b, input_fp32=False, output_fp32=True)
        assert result.dtype == np.float32
        # 内部 FP32 计算, 但输入精度受 FP16 限制
        ref = a.astype(np.float32) * b.astype(np.float32)
        np.testing.assert_allclose(result, ref, rtol=1e-3)

    def test_sub_upcast(self):
        a = _fp16([10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0])
        b = _fp16([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0])
        result = vec_execute(VecOp.SUB, a, b, input_fp32=False, output_fp32=True)
        assert result.dtype == np.float32
        ref = a.astype(np.float32) - b.astype(np.float32)
        np.testing.assert_array_almost_equal(result, ref, decimal=3)

    def test_abs_upcast(self):
        a = _fp16([-1.0, 2.0, -3.0, 0.0, -0.5, 0.5, -100.0, 1.0])
        b = _fp16([0] * LANES)
        result = vec_execute(VecOp.ABS, a, b, input_fp32=False, output_fp32=True)
        assert result.dtype == np.float32
        np.testing.assert_array_almost_equal(result, np.abs(a.astype(np.float32)))

    def test_neg_upcast(self):
        a = _fp16([1.0, -2.0, 0.0, 3.0, -5.0, 100.0, -0.5, 0.5])
        b = _fp16([0] * LANES)
        result = vec_execute(VecOp.NEG, a, b, input_fp32=False, output_fp32=True)
        assert result.dtype == np.float32
        np.testing.assert_array_equal(result, -a.astype(np.float32))

    @pytest.mark.parametrize("op", [VecOp.MAX, VecOp.MIN])
    def test_max_min_upcast(self, op):
        a = _fp16([1.0, -2.0, 3.0, -4.0, 5.0, -6.0, 7.0, -8.0])
        b = _fp16([-1.0, 2.0, -3.0, 4.0, -5.0, 6.0, -7.0, 8.0])
        result = vec_execute(op, a, b, input_fp32=False, output_fp32=True)
        assert result.dtype == np.float32
        ref_fn = np.maximum if op == VecOp.MAX else np.minimum
        np.testing.assert_array_equal(result, ref_fn(a.astype(np.float32),
                                                     b.astype(np.float32)))


# ============================================================
# FP32 输入 + FP16 输出: downcast 通路
# ============================================================

class TestFP32InFP16Out:
    """input_fp32=True, output_fp32=False: FP32 计算后截断为 FP16"""

    def test_add_downcast(self):
        a = _fp32([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0])
        b = _fp32([0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5])
        result = vec_execute(VecOp.ADD, a, b, input_fp32=True, output_fp32=False)
        assert result.dtype == np.float16
        expected = (a + b).astype(np.float16)
        np.testing.assert_array_equal(result, expected)

    def test_mul_downcast_overflow(self):
        """FP32 乘积在 FP16 范围外 → Inf or saturated ±65504"""
        a = _fp32([1000.0] * LANES)
        b = _fp32([1000.0] * LANES)
        result = vec_execute(VecOp.MUL, a, b, input_fp32=True, output_fp32=False)
        assert result.dtype == np.float16
        # 1000*1000=1e6 > FP16 max(65504) → Inf or saturated to 65504
        for i in range(LANES):
            assert np.isinf(result[i]) or abs(float(result[i])) >= 65504, \
                f"lane {i}: 应溢出为 Inf 或饱和为 ±65504"

    def test_sub_downcast_precision_loss(self):
        """FP32 差值太小 → FP16 截断为 0"""
        a = _fp32([1.0] * LANES)
        b = _fp32([1.0 - 1e-7] * LANES)
        result = vec_execute(VecOp.SUB, a, b, input_fp32=True, output_fp32=False)
        assert result.dtype == np.float16
        # 差值 ~1e-7, FP16 最小正规数 ~6e-8, 可能为 0 或非常小
        for i in range(LANES):
            assert abs(float(result[i])) < 0.001

    def test_scale_downcast(self):
        a = _fp32([100.0, 200.0, 300.0, 400.0, 500.0, 600.0, 700.0, 800.0])
        b = _fp32([0.01] + [0.0] * 7)
        result = vec_execute(VecOp.SCALE, a, b, input_fp32=True, output_fp32=False)
        assert result.dtype == np.float16
        expected = (a * np.float32(0.01)).astype(np.float16)
        np.testing.assert_allclose(result.astype(float), expected.astype(float),
                                   rtol=0.01)


# ============================================================
# 特殊值: NaN / Inf / denormal
# ============================================================

class TestFP32SpecialValues:
    """FP32 精度下的特殊值行为"""

    @pytest.mark.parametrize("val,name", FP32_SPECIALS)
    def test_add_special_a(self, val, name):
        a = np.full(LANES, val, dtype=np.float32)
        b = np.ones(LANES, dtype=np.float32)
        result = vec_execute(VecOp.ADD, a, b, input_fp32=True, output_fp32=True)
        ref = a + b
        for i in range(LANES):
            if np.isnan(ref[i]):
                assert np.isnan(result[i]), f"lane {i} ({name})"
            else:
                assert result[i] == ref[i], f"lane {i} ({name}): {result[i]} != {ref[i]}"

    @pytest.mark.parametrize("val,name", FP32_SPECIALS)
    def test_mul_special(self, val, name):
        a = np.full(LANES, val, dtype=np.float32)
        b = np.full(LANES, np.float32(2.0), dtype=np.float32)
        result = vec_execute(VecOp.MUL, a, b, input_fp32=True, output_fp32=True)
        ref = a * b
        for i in range(LANES):
            if np.isnan(ref[i]):
                assert np.isnan(result[i]), f"lane {i} ({name})"
            else:
                assert result[i] == ref[i], f"lane {i} ({name})"

    def test_inf_minus_inf(self):
        """Inf - Inf = NaN"""
        a = np.full(LANES, np.float32('inf'), dtype=np.float32)
        b = np.full(LANES, np.float32('inf'), dtype=np.float32)
        result = vec_execute(VecOp.SUB, a, b, input_fp32=True, output_fp32=True)
        for i in range(LANES):
            assert np.isnan(result[i]), f"lane {i}: Inf-Inf should be NaN"

    def test_zero_mul_inf(self):
        """0 * Inf = NaN"""
        a = _zeros32()
        b = np.full(LANES, np.float32('inf'), dtype=np.float32)
        result = vec_execute(VecOp.MUL, a, b, input_fp32=True, output_fp32=True)
        for i in range(LANES):
            assert np.isnan(result[i]), f"lane {i}: 0*Inf should be NaN"

    def test_neg_preserves_sign_of_zero(self):
        """-0 → +0, +0 → -0"""
        a = _fp32([0.0, -0.0, 0.0, -0.0, 0.0, -0.0, 0.0, -0.0])
        b = _zeros32()
        result = vec_execute(VecOp.NEG, a, b, input_fp32=True, output_fp32=True)
        for i in range(LANES):
            assert result[i] == 0.0  # 数值相等
            # 检查符号位
            r_sign = np.signbit(result[i])
            a_sign = np.signbit(a[i])
            assert r_sign != a_sign, f"lane {i}: NEG 应翻转符号"

    def test_abs_neg_inf(self):
        a = np.full(LANES, np.float32('-inf'), dtype=np.float32)
        b = _zeros32()
        result = vec_execute(VecOp.ABS, a, b, input_fp32=True, output_fp32=True)
        for i in range(LANES):
            assert result[i] == np.float32('inf')

    def test_max_nan_propagation(self):
        """MAX(NaN, x) = NaN (IEEE 754)"""
        a = np.full(LANES, np.float32('nan'), dtype=np.float32)
        b = np.ones(LANES, dtype=np.float32)
        result = vec_execute(VecOp.MAX, a, b, input_fp32=True, output_fp32=True)
        ref = np.maximum(a, b)
        for i in range(LANES):
            if np.isnan(ref[i]):
                assert np.isnan(result[i])
            else:
                assert result[i] == ref[i]

    def test_denormal_add(self):
        """次正规数加法: FP32 精度"""
        tiny = np.float32(1.175e-38)  # 接近 FP32 最小正规数
        a = np.full(LANES, tiny, dtype=np.float32)
        b = np.full(LANES, tiny, dtype=np.float32)
        result = vec_execute(VecOp.ADD, a, b, input_fp32=True, output_fp32=True)
        expected = a + b
        np.testing.assert_array_almost_equal(result, expected, decimal=44)


# ============================================================
# Lane Mask 在 FP32 模式下
# ============================================================

class TestFP32LaneMask:
    """FP32 模式下 lane_mask 的正确性"""

    def test_mask_all_zero(self):
        """mask=0x00 在硬件中等同 0xFF（全启用）"""
        a = _fp32([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0])
        b = _fp32([1.0] * LANES)
        result = vec_execute(VecOp.ADD, a, b, lane_mask=0x00,
                             input_fp32=True, output_fp32=True)
        np.testing.assert_array_almost_equal(result, a + b, decimal=6)

    def test_mask_all_one(self):
        a = _fp32([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0])
        b = _fp32([1.0] * LANES)
        result = vec_execute(VecOp.ADD, a, b, lane_mask=0xFF,
                             input_fp32=True, output_fp32=True)
        np.testing.assert_array_almost_equal(result, a + b, decimal=6)

    def test_mask_alternating(self):
        """交替掩码 0xAA = 10101010: lanes 1,3,5,7 活跃"""
        a = _fp32([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0])
        b = _fp32([10.0] * LANES)
        result = vec_execute(VecOp.ADD, a, b, lane_mask=0xAA,
                             input_fp32=True, output_fp32=True)
        for i in range(LANES):
            if (0xAA >> i) & 1:
                assert result[i] == a[i] + b[i], f"lane {i} active"
            else:
                assert result[i] == 0.0, f"lane {i} masked"

    def test_mask_single_lane(self):
        """只有 lane 3 活跃"""
        a = _fp32([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0])
        b = _fp32([100.0] * LANES)
        result = vec_execute(VecOp.MUL, a, b, lane_mask=0x08,
                             input_fp32=True, output_fp32=True)
        for i in range(LANES):
            if i == 3:
                assert result[i] == 400.0, f"lane 3 should be 4*100=400"
            else:
                assert result[i] == 0.0, f"lane {i} should be masked to 0"

    def test_mask_fp32_output_zeros_correct_dtype(self):
        """掩码后的零值应为 FP32 零"""
        a = _fp32([1.0] * LANES)
        b = _fp32([1.0] * LANES)
        result = vec_execute(VecOp.ADD, a, b, lane_mask=0x01,
                             input_fp32=True, output_fp32=True)
        assert result.dtype == np.float32
        assert result[0] == 2.0
        for i in range(1, LANES):
            assert result[i] == np.float32(0.0)


# ============================================================
# FP32 vs FP16 精度对比
# ============================================================

class TestFP32PrecisionAdvantage:
    """验证 FP32 模式相比 FP16 的精度优势"""

    def test_accumulation_precision(self):
        """连续累加: FP32 不丢精度, FP16 可能丢"""
        # 1024 + 0.001 * 8 = 1024.008
        a = _fp32([1024.0] * LANES)
        b = _fp32([0.001] * LANES)
        result_fp32 = vec_execute(VecOp.ADD, a, b,
                                  input_fp32=True, output_fp32=True)
        result_fp16 = vec_execute(VecOp.ADD, a, b,
                                  input_fp32=True, output_fp32=False)
        # FP32 结果精确
        for i in range(LANES):
            assert abs(float(result_fp32[i]) - 1024.001) < 1e-4
        # FP16 结果可能丢失 0.001 的信息 (FP16 在 1024 附近精度为 1.0)
        for i in range(LANES):
            assert float(result_fp16[i]) == 1024.0 or \
                   abs(float(result_fp16[i]) - 1024.0) <= 1.0

    def test_mul_dynamic_range(self):
        """FP32 动态范围: 1e-30 * 1e30 = 1.0"""
        a = _fp32([1e-30] * LANES)
        b = _fp32([1e30] * LANES)
        result = vec_execute(VecOp.MUL, a, b, input_fp32=True, output_fp32=True)
        for i in range(LANES):
            np.testing.assert_allclose(result[i], 1.0, rtol=1e-5)


# ============================================================
# 随机对比测试
# ============================================================

class TestFP32Random:
    """随机输入对比 numpy 参考"""

    @pytest.mark.parametrize("op", FP32_OPS)
    def test_random_50_rounds(self, op):
        """50 轮随机 FP32 对比"""
        rng = np.random.default_rng(42 + int(op))
        for _ in range(50):
            a = rng.uniform(-100, 100, size=LANES).astype(np.float32)
            b = rng.uniform(-100, 100, size=LANES).astype(np.float32)

            result = vec_execute(op, a, b, input_fp32=True, output_fp32=True)

            if op == VecOp.ADD:
                ref = a + b
            elif op == VecOp.SUB:
                ref = a - b
            elif op == VecOp.MUL:
                ref = a * b
            elif op == VecOp.MAX:
                ref = np.maximum(a, b)
            elif op == VecOp.MIN:
                ref = np.minimum(a, b)
            elif op == VecOp.ABS:
                ref = np.abs(a)
            elif op == VecOp.NEG:
                ref = -a
            elif op == VecOp.SCALE:
                ref = a * b[0]
            else:
                continue

            np.testing.assert_allclose(result, ref, rtol=1e-6,
                                       err_msg=f"op={op.name}")

    def test_random_mixed_modes(self):
        """随机测试不同 input/output FP32 组合"""
        rng = np.random.default_rng(123)
        modes = [
            (True, True),
            (True, False),
            (False, True),
            (False, False),
        ]
        for in_fp32, out_fp32 in modes:
            for _ in range(20):
                if in_fp32:
                    a = rng.uniform(-10, 10, size=LANES).astype(np.float32)
                    b = rng.uniform(-10, 10, size=LANES).astype(np.float32)
                else:
                    a = rng.uniform(-10, 10, size=LANES).astype(np.float16)
                    b = rng.uniform(-10, 10, size=LANES).astype(np.float16)

                result = vec_execute(VecOp.ADD, a, b,
                                     input_fp32=in_fp32, output_fp32=out_fp32)

                if out_fp32:
                    assert result.dtype == np.float32
                else:
                    assert result.dtype == np.float16

                # 参考值
                a32 = np.asarray(a, dtype=np.float32)
                b32 = np.asarray(b, dtype=np.float32)
                ref = a32 + b32
                if not out_fp32:
                    ref = ref.astype(np.float16)

                np.testing.assert_allclose(
                    result.astype(float), ref.astype(float),
                    rtol=0.01 if not out_fp32 else 1e-6,
                    err_msg=f"in_fp32={in_fp32}, out_fp32={out_fp32}")
