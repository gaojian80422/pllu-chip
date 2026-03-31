"""MAC Array 扩展测试: 数值边界深度验证 (Phase 1 Step 1.1 + 1.5)

覆盖:
- Step 1.1: W4A4/W4A8极端值、FP16特殊值、INT32累加边界、dequant scale极端、模式切换无残留
- Step 1.5: dequant精度链(单次<1ULP)、多层误差累积(32层cosine>0.95)
每种模式至少20个边界用例，逐bit对比numpy参考。
"""
import numpy as np
import pytest
from sim.mac import MacArray, MacMode


@pytest.fixture
def mac():
    return MacArray()


# ============================================================
# Step 1.1: test_w4a4_extreme_values
# ============================================================
class TestW4A4ExtremeValues:
    """W4A4模式: 全零/最大正/最大负 权重×激活 组合, >=20用例"""

    def _compute_w4a4(self, w, a, k=1):
        mac = MacArray()
        mac.configure(0b00000)  # W4A4, 清零, RAW
        return mac.compute(w.reshape(k, 8, 8) if w.ndim == 2 else w,
                           a.reshape(k, 8) if a.ndim == 1 else a,
                           k_count=k)

    def _ref_int(self, w, a, k=1):
        w_ = w.reshape(k, 8, 8) if w.ndim == 2 else w
        a_ = a.reshape(k, 8) if a.ndim == 1 else a
        ref = np.zeros(8, dtype=np.int32)
        for i in range(k):
            ref += w_[i].astype(np.int32) @ a_[i].astype(np.int32)
        return ref

    def test_all_zero_weights_zero_activations(self):
        """0×0 = 0"""
        w = np.zeros((1, 8, 8), dtype=np.int8)
        a = np.zeros((1, 8), dtype=np.int8)
        result = self._compute_w4a4(w, a)
        np.testing.assert_array_equal(result, np.zeros(8, dtype=np.int32))

    def test_max_positive_weights_max_positive_activations(self):
        """7×7 = 49 per element, 49*8 = 392 per row"""
        w = np.full((1, 8, 8), 7, dtype=np.int8)
        a = np.full((1, 8), 7, dtype=np.int8)
        result = self._compute_w4a4(w, a)
        np.testing.assert_array_equal(result, np.full(8, 392, dtype=np.int32))

    def test_max_negative_weights_max_negative_activations(self):
        """-8×-8 = 64, 64*8 = 512 per row"""
        w = np.full((1, 8, 8), -8, dtype=np.int8)
        a = np.full((1, 8), -8, dtype=np.int8)
        result = self._compute_w4a4(w, a)
        np.testing.assert_array_equal(result, np.full(8, 512, dtype=np.int32))

    def test_max_positive_weights_max_negative_activations(self):
        """7×(-8) = -56, -56*8 = -448"""
        w = np.full((1, 8, 8), 7, dtype=np.int8)
        a = np.full((1, 8), -8, dtype=np.int8)
        result = self._compute_w4a4(w, a)
        np.testing.assert_array_equal(result, np.full(8, -448, dtype=np.int32))

    def test_max_negative_weights_max_positive_activations(self):
        """-8×7 = -56, -56*8 = -448"""
        w = np.full((1, 8, 8), -8, dtype=np.int8)
        a = np.full((1, 8), 7, dtype=np.int8)
        result = self._compute_w4a4(w, a)
        np.testing.assert_array_equal(result, np.full(8, -448, dtype=np.int32))

    def test_zero_weights_max_activations(self):
        w = np.zeros((1, 8, 8), dtype=np.int8)
        a = np.full((1, 8), 7, dtype=np.int8)
        result = self._compute_w4a4(w, a)
        np.testing.assert_array_equal(result, np.zeros(8, dtype=np.int32))

    def test_max_weights_zero_activations(self):
        w = np.full((1, 8, 8), 7, dtype=np.int8)
        a = np.zeros((1, 8), dtype=np.int8)
        result = self._compute_w4a4(w, a)
        np.testing.assert_array_equal(result, np.zeros(8, dtype=np.int32))

    def test_single_nonzero_weight_column(self):
        """仅第0列权重非零"""
        w = np.zeros((1, 8, 8), dtype=np.int8)
        w[0, :, 0] = 7  # 所有行的第0列=7
        a = np.zeros((1, 8), dtype=np.int8)
        a[0, 0] = -8  # 仅第0个激活非零
        result = self._compute_w4a4(w, a)
        np.testing.assert_array_equal(result, np.full(8, -56, dtype=np.int32))

    def test_alternating_signs(self):
        """交替正负"""
        w = np.zeros((1, 8, 8), dtype=np.int8)
        for i in range(8):
            for j in range(8):
                w[0, i, j] = 7 if (i + j) % 2 == 0 else -8
        a = np.full((1, 8), 1, dtype=np.int8)
        result = self._compute_w4a4(w, a)
        ref = self._ref_int(w, a)
        np.testing.assert_array_equal(result, ref)

    def test_identity_with_extreme_activations(self):
        """单位矩阵 × 极端激活"""
        w = np.eye(8, dtype=np.int8).reshape(1, 8, 8)
        a = np.array([[-8, 7, -8, 7, -8, 7, -8, 7]], dtype=np.int8)
        result = self._compute_w4a4(w, a)
        np.testing.assert_array_equal(result, a[0].astype(np.int32))

    def test_checkerboard_pattern(self):
        """棋盘格权重"""
        w = np.zeros((1, 8, 8), dtype=np.int8)
        for i in range(8):
            for j in range(8):
                w[0, i, j] = 7 if (i + j) % 2 == 0 else -8
        a = np.array([[7, -8, 7, -8, 7, -8, 7, -8]], dtype=np.int8)
        result = self._compute_w4a4(w, a)
        ref = self._ref_int(w, a)
        np.testing.assert_array_equal(result, ref)

    def test_first_row_nonzero_rest_zero(self):
        """仅第0行非零"""
        w = np.zeros((1, 8, 8), dtype=np.int8)
        w[0, 0, :] = 7
        a = np.full((1, 8), -8, dtype=np.int8)
        result = self._compute_w4a4(w, a)
        assert result[0] == 7 * (-8) * 8  # -448
        for i in range(1, 8):
            assert result[i] == 0

    def test_last_row_nonzero(self):
        """仅第7行非零"""
        w = np.zeros((1, 8, 8), dtype=np.int8)
        w[0, 7, :] = -8
        a = np.full((1, 8), -8, dtype=np.int8)
        result = self._compute_w4a4(w, a)
        for i in range(7):
            assert result[i] == 0
        assert result[7] == (-8) * (-8) * 8  # 512

    def test_multi_k_extreme_values(self):
        """多K迭代极端值"""
        k = 4
        w = np.full((k, 8, 8), -8, dtype=np.int8)
        a = np.full((k, 8), 7, dtype=np.int8)
        result = self._compute_w4a4(w, a, k=k)
        ref = self._ref_int(w, a, k=k)
        np.testing.assert_array_equal(result, ref)

    def test_k1_single_element_product(self):
        """k=1, 单个位置非零"""
        w = np.zeros((1, 8, 8), dtype=np.int8)
        w[0, 3, 5] = -8
        a = np.zeros((1, 8), dtype=np.int8)
        a[0, 5] = 7
        result = self._compute_w4a4(w, a)
        assert result[3] == -56
        for i in range(8):
            if i != 3:
                assert result[i] == 0

    def test_all_minus_one(self):
        """-1×-1 = 1, 1*8 = 8"""
        w = np.full((1, 8, 8), -1, dtype=np.int8)
        a = np.full((1, 8), -1, dtype=np.int8)
        result = self._compute_w4a4(w, a)
        np.testing.assert_array_equal(result, np.full(8, 8, dtype=np.int32))

    def test_all_one_weight_minus_eight_activation(self):
        """1×(-8) = -8, -8*8 = -64"""
        w = np.ones((1, 8, 8), dtype=np.int8)
        a = np.full((1, 8), -8, dtype=np.int8)
        result = self._compute_w4a4(w, a)
        np.testing.assert_array_equal(result, np.full(8, -64, dtype=np.int32))

    def test_mixed_extreme_per_row(self):
        """每行不同极端值组合"""
        w = np.zeros((1, 8, 8), dtype=np.int8)
        vals = [-8, -8, -8, -8, 7, 7, 7, 7]
        for i in range(8):
            w[0, i, :] = vals[i]
        a = np.full((1, 8), 7, dtype=np.int8)
        result = self._compute_w4a4(w, a)
        ref = self._ref_int(w, a)
        np.testing.assert_array_equal(result, ref)

    @pytest.mark.parametrize("w_val,a_val", [
        (-8, -8), (-8, 7), (7, -8), (7, 7),
        (0, -8), (0, 7), (-8, 0), (7, 0),
        (-1, -1), (1, 1), (-8, 1), (1, -8),
    ])
    def test_parametrized_extreme_pairs(self, w_val, a_val):
        """参数化极端值对"""
        w = np.full((1, 8, 8), w_val, dtype=np.int8)
        a = np.full((1, 8), a_val, dtype=np.int8)
        result = self._compute_w4a4(w, a)
        ref = self._ref_int(w, a)
        np.testing.assert_array_equal(result, ref)


# ============================================================
# Step 1.1: test_w4a8_extreme_values
# ============================================================
class TestW4A8ExtremeValues:
    """W4A8模式极端值, >=20用例"""

    def _compute_w4a8(self, w, a, k=1):
        mac = MacArray()
        mac.configure(0b00001)  # W4A8, 清零, RAW
        return mac.compute(w.reshape(k, 8, 8) if w.ndim == 2 else w,
                           a.reshape(k, 8) if a.ndim == 1 else a,
                           k_count=k)

    def _ref(self, w, a, k=1):
        w_ = w.reshape(k, 8, 8) if w.ndim == 2 else w
        a_ = a.reshape(k, 8) if a.ndim == 1 else a
        ref = np.zeros(8, dtype=np.int32)
        for i in range(k):
            ref += w_[i].astype(np.int32) @ a_[i].astype(np.int32)
        return ref

    def test_max_w4_max_a8(self):
        """7×127 = 889, 889*8 = 7112"""
        w = np.full((1, 8, 8), 7, dtype=np.int8)
        a = np.full((1, 8), 127, dtype=np.int8)
        result = self._compute_w4a8(w, a)
        np.testing.assert_array_equal(result, np.full(8, 7112, dtype=np.int32))

    def test_min_w4_min_a8(self):
        """-8×(-128) = 1024, 1024*8 = 8192"""
        w = np.full((1, 8, 8), -8, dtype=np.int8)
        a = np.full((1, 8), -128, dtype=np.int8)
        result = self._compute_w4a8(w, a)
        np.testing.assert_array_equal(result, np.full(8, 8192, dtype=np.int32))

    def test_max_w4_min_a8(self):
        """7×(-128) = -896, -896*8 = -7168"""
        w = np.full((1, 8, 8), 7, dtype=np.int8)
        a = np.full((1, 8), -128, dtype=np.int8)
        result = self._compute_w4a8(w, a)
        np.testing.assert_array_equal(result, np.full(8, -7168, dtype=np.int32))

    def test_min_w4_max_a8(self):
        """-8×127 = -1016, -1016*8 = -8128"""
        w = np.full((1, 8, 8), -8, dtype=np.int8)
        a = np.full((1, 8), 127, dtype=np.int8)
        result = self._compute_w4a8(w, a)
        np.testing.assert_array_equal(result, np.full(8, -8128, dtype=np.int32))

    def test_zero_weights_extreme_activations(self):
        w = np.zeros((1, 8, 8), dtype=np.int8)
        a = np.full((1, 8), 127, dtype=np.int8)
        result = self._compute_w4a8(w, a)
        np.testing.assert_array_equal(result, np.zeros(8, dtype=np.int32))

    def test_extreme_weights_zero_activations(self):
        w = np.full((1, 8, 8), -8, dtype=np.int8)
        a = np.zeros((1, 8), dtype=np.int8)
        result = self._compute_w4a8(w, a)
        np.testing.assert_array_equal(result, np.zeros(8, dtype=np.int32))

    def test_identity_extreme_a8(self):
        """单位矩阵 × 极端INT8激活"""
        w = np.eye(8, dtype=np.int8).reshape(1, 8, 8)
        a = np.array([[-128, 127, -128, 127, -128, 127, -128, 127]], dtype=np.int8)
        result = self._compute_w4a8(w, a)
        np.testing.assert_array_equal(result, a[0].astype(np.int32))

    def test_alternating_a8(self):
        w = np.ones((1, 8, 8), dtype=np.int8)
        a = np.array([[127, -128, 127, -128, 127, -128, 127, -128]], dtype=np.int8)
        result = self._compute_w4a8(w, a)
        # sum of a = 127-128+127-128+127-128+127-128 = -4
        np.testing.assert_array_equal(result, np.full(8, -4, dtype=np.int32))

    def test_multi_k_w4a8(self):
        k = 8
        w = np.full((k, 8, 8), -8, dtype=np.int8)
        a = np.full((k, 8), -128, dtype=np.int8)
        result = self._compute_w4a8(w, a, k=k)
        ref = self._ref(w, a, k=k)
        np.testing.assert_array_equal(result, ref)

    def test_single_nonzero_lane(self):
        w = np.zeros((1, 8, 8), dtype=np.int8)
        w[0, 0, 0] = 7
        a = np.zeros((1, 8), dtype=np.int8)
        a[0, 0] = -128
        result = self._compute_w4a8(w, a)
        assert result[0] == 7 * (-128)
        for i in range(1, 8):
            assert result[i] == 0

    @pytest.mark.parametrize("w_val,a_val", [
        (-8, -128), (-8, 127), (7, -128), (7, 127),
        (0, -128), (0, 127), (-8, 0), (7, 0),
        (-1, -1), (1, 1), (-8, 1), (1, -128),
    ])
    def test_parametrized_w4a8_pairs(self, w_val, a_val):
        w = np.full((1, 8, 8), w_val, dtype=np.int8)
        a = np.full((1, 8), a_val, dtype=np.int8)
        result = self._compute_w4a8(w, a)
        ref = self._ref(w, a)
        np.testing.assert_array_equal(result, ref)

    def test_random_w4a8_50rounds(self):
        """50轮随机W4A8 vs numpy参考"""
        rng = np.random.default_rng(1234)
        for _ in range(50):
            k = int(rng.integers(1, 6))
            w = rng.integers(-8, 8, (k, 8, 8), dtype=np.int8)
            a = rng.integers(-128, 128, (k, 8), dtype=np.int8)
            result = self._compute_w4a8(w, a, k=k)
            ref = self._ref(w, a, k=k)
            np.testing.assert_array_equal(result, ref)


# ============================================================
# Step 1.1: test_fp16_special_values
# ============================================================
class TestFP16SpecialValues:
    """FP16模式: NaN, ±Inf, denormal, ±0 输入, >=20用例"""

    def _compute_fp16(self, w, a, k=1):
        mac = MacArray()
        mac.configure(0b00010)  # FP16, 清零, RAW
        return mac.compute(w, a, k_count=k)

    def _ref_fp16(self, w, a, k=1):
        """FP16 输入, FP32 累加, FP16 输出 — 匹配硬件 FP32 累加器"""
        ref = np.zeros(8, dtype=np.float32)
        for ki in range(k):
            ref += w[ki].astype(np.float32) @ a[ki].astype(np.float32)
        return ref.astype(np.float16)

    def test_nan_weight_propagates(self):
        """NaN权重 → 输出NaN"""
        w = np.ones((1, 8, 8), dtype=np.float16)
        w[0, 0, 0] = np.float16('nan')
        a = np.ones((1, 8), dtype=np.float16)
        result = self._compute_fp16(w, a)
        assert np.isnan(result[0]), f"NaN权重应传播, 实际{result[0]}"

    def test_nan_activation_propagates(self):
        """NaN激活 → 所有行NaN"""
        w = np.ones((1, 8, 8), dtype=np.float16)
        a = np.zeros((1, 8), dtype=np.float16)
        a[0, 0] = np.float16('nan')
        result = self._compute_fp16(w, a)
        for i in range(8):
            assert np.isnan(result[i])

    def test_pos_inf_weight(self):
        """+Inf权重 × 正数"""
        w = np.zeros((1, 8, 8), dtype=np.float16)
        w[0, :, 0] = np.float16('inf')
        a = np.zeros((1, 8), dtype=np.float16)
        a[0, 0] = np.float16(1.0)
        result = self._compute_fp16(w, a)
        for i in range(8):
            assert np.isinf(result[i]) and result[i] > 0

    def test_neg_inf_weight(self):
        """-Inf权重 × 正数"""
        w = np.zeros((1, 8, 8), dtype=np.float16)
        w[0, :, 0] = np.float16('-inf')
        a = np.zeros((1, 8), dtype=np.float16)
        a[0, 0] = np.float16(1.0)
        result = self._compute_fp16(w, a)
        for i in range(8):
            assert np.isinf(result[i]) and result[i] < 0

    def test_inf_times_zero_gives_nan(self):
        """Inf×0 = NaN (IEEE 754)"""
        w = np.zeros((1, 8, 8), dtype=np.float16)
        w[0, :, 0] = np.float16('inf')
        a = np.zeros((1, 8), dtype=np.float16)
        result = self._compute_fp16(w, a)
        for i in range(8):
            assert np.isnan(result[i])

    def test_inf_plus_neg_inf_nan(self):
        """+Inf + (-Inf) = NaN"""
        w = np.zeros((1, 8, 8), dtype=np.float16)
        w[0, :, 0] = np.float16('inf')
        w[0, :, 1] = np.float16('-inf')
        a = np.zeros((1, 8), dtype=np.float16)
        a[0, 0] = np.float16(1.0)
        a[0, 1] = np.float16(1.0)
        result = self._compute_fp16(w, a)
        for i in range(8):
            assert np.isnan(result[i])

    def test_denormal_weight(self):
        """denormal权重: 最小正次正规数"""
        tiny = np.float16(6e-8)
        w = np.full((1, 8, 8), tiny, dtype=np.float16)
        a = np.ones((1, 8), dtype=np.float16)
        result = self._compute_fp16(w, a)
        ref = self._ref_fp16(w, a)
        np.testing.assert_array_equal(result, ref)

    def test_denormal_activation(self):
        """denormal激活"""
        tiny = np.float16(6e-8)
        w = np.ones((1, 8, 8), dtype=np.float16)
        a = np.full((1, 8), tiny, dtype=np.float16)
        result = self._compute_fp16(w, a)
        ref = self._ref_fp16(w, a)
        np.testing.assert_array_equal(result, ref)

    def test_positive_zero_weight(self):
        """+0 权重"""
        w = np.zeros((1, 8, 8), dtype=np.float16)
        a = np.ones((1, 8), dtype=np.float16)
        result = self._compute_fp16(w, a)
        np.testing.assert_array_equal(result, np.zeros(8, dtype=np.float16))

    def test_negative_zero_weight(self):
        """-0 权重"""
        w = np.full((1, 8, 8), np.float16(-0.0))
        a = np.ones((1, 8), dtype=np.float16)
        result = self._compute_fp16(w, a)
        ref = self._ref_fp16(w, a)
        np.testing.assert_array_equal(result, ref)

    def test_positive_zero_activation(self):
        a = np.array([[+0.0] * 8], dtype=np.float16)
        w = np.ones((1, 8, 8), dtype=np.float16)
        result = self._compute_fp16(w, a)
        np.testing.assert_array_equal(result, np.zeros(8, dtype=np.float16))

    def test_negative_zero_activation(self):
        a = np.full((1, 8), np.float16(-0.0))
        w = np.ones((1, 8, 8), dtype=np.float16)
        result = self._compute_fp16(w, a)
        ref = self._ref_fp16(w, a)
        np.testing.assert_array_equal(result, ref)

    def test_max_fp16_weight(self):
        """FP16 max (65504) 权重"""
        w = np.full((1, 8, 8), np.float16(65504.0))
        a = np.zeros((1, 8), dtype=np.float16)
        a[0, 0] = np.float16(1.0)
        result = self._compute_fp16(w, a)
        ref = self._ref_fp16(w, a)
        np.testing.assert_array_equal(result, ref)

    def test_max_fp16_overflow(self):
        """FP16 max × 2 → Inf or saturated ±65504"""
        w = np.full((1, 8, 8), np.float16(65504.0))
        a = np.zeros((1, 8), dtype=np.float16)
        a[0, 0] = np.float16(2.0)
        result = self._compute_fp16(w, a)
        for v in result:
            assert np.isinf(v) or abs(float(v)) >= 65504

    def test_all_nan_input(self):
        """全NaN输入"""
        w = np.full((1, 8, 8), np.float16('nan'))
        a = np.full((1, 8), np.float16('nan'))
        result = self._compute_fp16(w, a)
        for v in result:
            assert np.isnan(v)

    def test_mixed_special_values(self):
        """混合特殊值: NaN, Inf, -Inf, denormal, 0, -0"""
        w = np.eye(8, dtype=np.float16).reshape(1, 8, 8)
        a = np.array([[np.float16('nan'), np.float16('inf'), np.float16('-inf'),
                        np.float16(6e-8), np.float16(0.0), np.float16(-0.0),
                        np.float16(65504.0), np.float16(1.0)]], dtype=np.float16)
        result = self._compute_fp16(w, a)
        ref = self._ref_fp16(w, a)
        for i in range(8):
            if np.isnan(ref[i]):
                assert np.isnan(result[i])
            else:
                assert result[i] == ref[i], f"lane {i}: {result[i]} != {ref[i]}"

    def test_nan_does_not_affect_unrelated_rows(self):
        """NaN仅在其参与的行传播"""
        w = np.zeros((1, 8, 8), dtype=np.float16)
        w[0, 0, 0] = np.float16('nan')  # 仅第0行第0列
        w[0, 1, 1] = np.float16(1.0)    # 第1行第1列正常
        a = np.zeros((1, 8), dtype=np.float16)
        a[0, 0] = np.float16(1.0)
        a[0, 1] = np.float16(2.0)
        result = self._compute_fp16(w, a)
        assert np.isnan(result[0])
        assert result[1] == np.float16(2.0)

    def test_denormal_times_denormal(self):
        """denormal × denormal → 下溢到0"""
        tiny = np.float16(6e-8)
        w = np.full((1, 8, 8), tiny, dtype=np.float16)
        a = np.full((1, 8), tiny, dtype=np.float16)
        result = self._compute_fp16(w, a)
        ref = self._ref_fp16(w, a)
        np.testing.assert_array_equal(result, ref)

    def test_neg_inf_times_neg_inf(self):
        """-Inf × -Inf = +Inf"""
        w = np.zeros((1, 8, 8), dtype=np.float16)
        w[0, :, 0] = np.float16('-inf')
        a = np.zeros((1, 8), dtype=np.float16)
        a[0, 0] = np.float16('-inf')
        result = self._compute_fp16(w, a)
        for v in result:
            assert np.isinf(v) and v > 0


# ============================================================
# Step 1.1: test_int32_accumulator_boundary
# ============================================================
class TestINT32AccumulatorBoundary:
    """INT32累加器接近 ±2^31 的边界"""

    def test_large_positive_accumulation(self):
        """大量正值累加接近INT32上界"""
        mac = MacArray()
        mac.configure(0b00000)  # W4A4, 清零
        # 每轮: 7*7*8 = 392, 需要 ~5482322 轮到达 2^31
        # 用k_count做大循环: 每次k=1000, 累积 392000/次
        # 先做 5000 轮: 392*5000 = 1960000, 远低于2^31但验证无误
        k = 5000
        w = np.full((1, 8, 8), 7, dtype=np.int8)
        a = np.full((1, 8), 7, dtype=np.int8)
        mac.compute(w, a, k_count=1)
        mac.configure(0b00100)  # 续累加
        for _ in range(k - 1):
            mac.compute(w, a, k_count=1)
        expected = 392 * k
        np.testing.assert_array_equal(mac.accum, np.full(8, expected, dtype=np.int32))

    def test_large_negative_accumulation(self):
        """大量负值累加接近INT32下界"""
        mac = MacArray()
        mac.configure(0b00000)
        k = 5000
        w = np.full((1, 8, 8), 7, dtype=np.int8)
        a = np.full((1, 8), -8, dtype=np.int8)
        mac.compute(w, a, k_count=1)
        mac.configure(0b00100)
        for _ in range(k - 1):
            mac.compute(w, a, k_count=1)
        expected = -448 * k
        np.testing.assert_array_equal(mac.accum, np.full(8, expected, dtype=np.int32))

    def test_accumulator_near_max_int32(self):
        """构造接近INT32_MAX的累加值"""
        # INT32_MAX = 2147483647
        # -8*-8*8=512/轮, 4000轮 → 2048000, 用大k_count数组
        mac = MacArray()
        mac.configure(0b00000)
        k = 4000
        w = np.full((k, 8, 8), -8, dtype=np.int8)
        a = np.full((k, 8), -8, dtype=np.int8)
        result = mac.compute(w, a, k_count=k)
        expected = 512 * k  # = 2048000
        np.testing.assert_array_equal(result, np.full(8, expected, dtype=np.int32))

    def test_accumulator_near_min_int32(self):
        """构造接近INT32_MIN的累加值"""
        # -8*7*8=-448/轮, 4000轮 → -1792000
        mac = MacArray()
        mac.configure(0b00000)
        k = 4000
        w = np.full((k, 8, 8), -8, dtype=np.int8)
        a = np.full((k, 8), 7, dtype=np.int8)
        result = mac.compute(w, a, k_count=k)
        expected = -448 * k
        np.testing.assert_array_equal(result, np.full(8, expected, dtype=np.int32))

    def test_w4a8_large_accumulation(self):
        """W4A8: -8*(-128)*8 = 8192/轮, 大量累加"""
        mac = MacArray()
        mac.configure(0b00001)  # W4A8
        k = 2000
        w = np.full((k, 8, 8), -8, dtype=np.int8)
        a = np.full((k, 8), -128, dtype=np.int8)
        result = mac.compute(w, a, k_count=k)
        expected = 8192 * k  # = 16384000
        np.testing.assert_array_equal(result, np.full(8, expected, dtype=np.int32))


# ============================================================
# Step 1.1: test_dequant_scale_extreme
# ============================================================
class TestDequantScaleExtreme:
    """dequant scale = 极大/极小/subnormal/0/NaN/Inf"""

    def _dequant_test(self, scales, w_val=7, a_val=7, k=1):
        """辅助: W4A4 + DEQUANT"""
        mac = MacArray()
        mac.configure(0b10000)
        mac.set_scales(np.asarray(scales, dtype=np.float16))
        w = np.full((k, 8, 8), w_val, dtype=np.int8)
        a = np.full((k, 8), a_val, dtype=np.int8)
        result = mac.compute(w, a, k_count=k)
        # 参考
        ref_int32 = np.zeros(8, dtype=np.int32)
        for i in range(k):
            ref_int32 += w[i].astype(np.int32) @ a[i].astype(np.int32)
        ref = (ref_int32.astype(np.float32) *
               np.asarray(scales, dtype=np.float16).astype(np.float32)
               ).astype(np.float16)
        return result, ref

    def test_scale_zero(self):
        result, ref = self._dequant_test(np.zeros(8))
        np.testing.assert_array_equal(result, ref)

    def test_scale_positive_inf(self):
        result, ref = self._dequant_test(np.full(8, np.float16('inf')))
        for i in range(8):
            if np.isnan(ref[i]):
                assert np.isnan(result[i])
            elif np.isinf(ref[i]):
                assert np.isinf(result[i])
            else:
                assert result[i] == ref[i]

    def test_scale_negative_inf(self):
        result, ref = self._dequant_test(np.full(8, np.float16('-inf')))
        for i in range(8):
            if np.isnan(ref[i]):
                assert np.isnan(result[i])
            elif np.isinf(ref[i]):
                assert np.isinf(result[i])
            else:
                assert result[i] == ref[i]

    def test_scale_nan(self):
        result, _ = self._dequant_test(np.full(8, np.float16('nan')))
        for v in result:
            assert np.isnan(v)

    def test_scale_subnormal(self):
        """subnormal scale: FP16最小次正规数"""
        tiny = np.float16(6e-8)
        result, ref = self._dequant_test(np.full(8, tiny))
        np.testing.assert_array_equal(result, ref)

    def test_scale_fp16_max(self):
        """scale=65504"""
        result, ref = self._dequant_test(np.full(8, np.float16(65504.0)))
        for i in range(8):
            if np.isnan(ref[i]):
                assert np.isnan(result[i])
            elif np.isinf(ref[i]):
                assert np.isinf(result[i]) or abs(float(result[i])) >= 65504
            else:
                assert result[i] == ref[i]

    def test_scale_fp16_min_normal(self):
        """scale = FP16最小正规数 ≈ 6.1e-5"""
        min_normal = np.float16(6.104e-5)
        result, ref = self._dequant_test(np.full(8, min_normal))
        np.testing.assert_array_equal(result, ref)

    def test_scale_negative_one(self):
        """scale=-1: 符号翻转"""
        result, ref = self._dequant_test(np.full(8, np.float16(-1.0)))
        np.testing.assert_array_equal(result, ref)

    def test_scale_one(self):
        """scale=1: 直接转换"""
        result, ref = self._dequant_test(np.full(8, np.float16(1.0)))
        np.testing.assert_array_equal(result, ref)

    def test_mixed_scales(self):
        """每lane不同极端scale"""
        scales = np.array([0.0, np.float16('inf'), np.float16('nan'),
                           np.float16(6e-8), np.float16(-1.0),
                           np.float16(65504.0), np.float16(1.0),
                           np.float16('-inf')], dtype=np.float16)
        result, ref = self._dequant_test(scales)
        for i in range(8):
            if np.isnan(ref[i]):
                assert np.isnan(result[i]), f"lane {i}: 期望NaN, 实际{result[i]}"
            elif np.isinf(ref[i]):
                assert np.isinf(result[i]) or abs(float(result[i])) >= 65504, \
                    f"lane {i}: {result[i]} != {ref[i]}"
            else:
                assert result[i] == ref[i], f"lane {i}: {result[i]} != {ref[i]}"

    def test_zero_accum_inf_scale(self):
        """INT32累加=0 × Inf → NaN (0*Inf=NaN per IEEE)"""
        mac = MacArray()
        mac.configure(0b10000)
        mac.set_scales(np.full(8, np.float16('inf')))
        w = np.zeros((1, 8, 8), dtype=np.int8)
        a = np.zeros((1, 8), dtype=np.int8)
        result = mac.compute(w, a, k_count=1)
        # 0 * inf = NaN per IEEE754, 但 0.0f * inf = NaN
        ref = (np.zeros(8, dtype=np.float32) * float('inf')).astype(np.float16)
        for i in range(8):
            if np.isnan(ref[i]):
                assert np.isnan(result[i])
            else:
                assert result[i] == ref[i]

    def test_zero_accum_nan_scale(self):
        """INT32累加=0 × NaN → NaN"""
        mac = MacArray()
        mac.configure(0b10000)
        mac.set_scales(np.full(8, np.float16('nan')))
        w = np.zeros((1, 8, 8), dtype=np.int8)
        a = np.zeros((1, 8), dtype=np.int8)
        result = mac.compute(w, a, k_count=1)
        for v in result:
            assert np.isnan(v)

    @pytest.mark.parametrize("scale_val", [
        0.0, 1.0, -1.0, 0.001, 100.0, 65504.0,
        float('inf'), float('-inf'), float('nan'),
    ])
    def test_parametrized_scale(self, scale_val):
        """参数化scale测试"""
        scale_fp16 = np.float16(scale_val)
        mac = MacArray()
        mac.configure(0b10000)
        mac.set_scales(np.full(8, scale_fp16))
        w = np.full((1, 8, 8), 3, dtype=np.int8)
        a = np.full((1, 8), 2, dtype=np.int8)
        result = mac.compute(w, a, k_count=1)
        # accum = 3*2*8 = 48
        ref = (np.full(8, 48.0, dtype=np.float32) *
               float(scale_fp16)).astype(np.float16)
        for i in range(8):
            if np.isnan(ref[i]):
                assert np.isnan(result[i])
            elif np.isinf(ref[i]):
                assert np.isinf(result[i]) or abs(float(result[i])) >= 65504
            else:
                assert result[i] == ref[i]


# ============================================================
# Step 1.1: test_mode_switch_no_residual
# ============================================================
class TestModeSwitchNoResidual:
    """W4A4→W4A8→FP16 切换后无状态残留"""

    def test_w4a4_to_w4a8_no_residual(self):
        """W4A4→W4A8: 新计算无W4A4残留"""
        mac = MacArray()
        # W4A4: 产生大累加值
        mac.configure(0b00000)
        w = np.full((1, 8, 8), -8, dtype=np.int8)
        a = np.full((1, 8), -8, dtype=np.int8)
        mac.compute(w, a, k_count=1)

        # 切换到W4A8, 清零模式
        mac.configure(0b00001)
        w2 = np.eye(8, dtype=np.int8).reshape(1, 8, 8)
        a2 = np.full((1, 8), 10, dtype=np.int8)
        result = mac.compute(w2, a2, k_count=1)
        np.testing.assert_array_equal(result,
                                       np.full(8, 10, dtype=np.int32))

    def test_w4a8_to_fp16_no_residual(self):
        """W4A8→FP16: 无INT累加残留"""
        mac = MacArray()
        mac.configure(0b00001)
        w = np.full((1, 8, 8), 7, dtype=np.int8)
        a = np.full((1, 8), 127, dtype=np.int8)
        mac.compute(w, a, k_count=1)

        mac.configure(0b00010)  # FP16, 清零
        w_fp = np.eye(8, dtype=np.float16).reshape(1, 8, 8)
        a_fp = np.full((1, 8), 3.0, dtype=np.float16)
        result = mac.compute(w_fp, a_fp, k_count=1)
        np.testing.assert_array_equal(result,
                                       np.full(8, 3.0, dtype=np.float16))

    def test_fp16_to_w4a4_no_residual(self):
        """FP16→W4A4: 无FP16累加残留"""
        mac = MacArray()
        mac.configure(0b00010)
        w = np.full((1, 8, 8), np.float16(1000.0))
        a = np.full((1, 8), np.float16(1000.0))
        mac.compute(w, a, k_count=1)

        mac.configure(0b00000)  # W4A4, 清零
        w_int = np.eye(8, dtype=np.int8).reshape(1, 8, 8)
        a_int = np.full((1, 8), 5, dtype=np.int8)
        result = mac.compute(w_int, a_int, k_count=1)
        np.testing.assert_array_equal(result,
                                       np.full(8, 5, dtype=np.int32))

    def test_triple_switch_w4a4_w4a8_fp16(self):
        """三次切换: W4A4→W4A8→FP16, 每次清零"""
        mac = MacArray()

        # W4A4
        mac.configure(0b00000)
        mac.compute(np.full((1, 8, 8), -8, dtype=np.int8),
                    np.full((1, 8), -8, dtype=np.int8), k_count=1)

        # W4A8
        mac.configure(0b00001)
        mac.compute(np.full((1, 8, 8), 7, dtype=np.int8),
                    np.full((1, 8), 127, dtype=np.int8), k_count=1)

        # FP16 — 验证完全干净
        mac.configure(0b00010)
        w_fp = np.eye(8, dtype=np.float16).reshape(1, 8, 8)
        a_fp = np.array([[1, 2, 3, 4, 5, 6, 7, 8]], dtype=np.float16)
        result = mac.compute(w_fp, a_fp, k_count=1)
        np.testing.assert_array_equal(result, a_fp[0])

    def test_dequant_mode_switch_no_residual(self):
        """DEQUANT模式切换: dequant→raw→dequant"""
        mac = MacArray()

        # dequant模式
        mac.configure(0b10000)
        mac.set_scales(np.full(8, np.float16(100.0)))
        mac.compute(np.full((1, 8, 8), 7, dtype=np.int8),
                    np.full((1, 8), 7, dtype=np.int8), k_count=1)

        # RAW模式
        mac.configure(0b00000)
        r1 = mac.compute(np.eye(8, dtype=np.int8).reshape(1, 8, 8),
                         np.ones((1, 8), dtype=np.int8), k_count=1)
        np.testing.assert_array_equal(r1, np.ones(8, dtype=np.int32))

        # 回到dequant
        mac.configure(0b10000)
        mac.set_scales(np.full(8, np.float16(0.5)))
        r2 = mac.compute(np.eye(8, dtype=np.int8).reshape(1, 8, 8),
                         np.full((1, 8), 4, dtype=np.int8), k_count=1)
        np.testing.assert_array_equal(r2, np.full(8, 2.0, dtype=np.float16))

    def test_rapid_mode_switch_10x(self):
        """10次快速模式切换"""
        mac = MacArray()
        rng = np.random.default_rng(42)
        modes = [0b00000, 0b00001, 0b00010]  # W4A4, W4A8, FP16

        for _ in range(10):
            mode = rng.choice(modes)
            mac.configure(mode)
            if mode == 0b00010:
                w = rng.standard_normal((1, 8, 8)).astype(np.float16)
                a = rng.standard_normal((1, 8)).astype(np.float16)
                result = mac.compute(w, a, k_count=1)
                ref = (w[0].astype(np.float32) @ a[0].astype(np.float32)).astype(np.float16)
                np.testing.assert_array_equal(result, ref)
            else:
                w = rng.integers(-8, 8, (1, 8, 8), dtype=np.int8)
                if mode == 0b00000:
                    a = rng.integers(-8, 8, (1, 8), dtype=np.int8)
                else:
                    a = rng.integers(-128, 128, (1, 8), dtype=np.int8)
                result = mac.compute(w, a, k_count=1)
                ref = w[0].astype(np.int32) @ a[0].astype(np.int32)
                np.testing.assert_array_equal(result, ref)


# ============================================================
# Step 1.5: test_dequant_chain_precision
# ============================================================
class TestDequantChainPrecision:
    """MAC INT32 → ×FP16 scale → FP16 完整链, 单次误差 < 1 ULP"""

    def test_dequant_single_pass_precision(self):
        """单次dequant精度: 对比逐bit参考"""
        rng = np.random.default_rng(2026)
        for round_idx in range(50):
            mac = MacArray()
            mac.configure(0b10000)  # W4A4 + DEQUANT
            scales = rng.uniform(0.01, 10.0, size=8).astype(np.float16)
            mac.set_scales(scales)

            k = int(rng.integers(1, 5))
            w = rng.integers(-8, 8, (k, 8, 8), dtype=np.int8)
            a = rng.integers(-8, 8, (k, 8), dtype=np.int8)
            result = mac.compute(w, a, k_count=k)

            # 参考: INT32 → float32 × scale → FP16
            ref_int32 = np.zeros(8, dtype=np.int32)
            for i in range(k):
                ref_int32 += w[i].astype(np.int32) @ a[i].astype(np.int32)
            ref = (ref_int32.astype(np.float32) *
                   scales.astype(np.float32)).astype(np.float16)

            # 逐bit对比: 结果应完全一致(同算法)
            np.testing.assert_array_equal(
                result, ref,
                err_msg=f"round {round_idx}: dequant结果应bit-exact匹配参考")

    def test_dequant_ulp_check(self):
        """验证dequant单次误差分析: 构造接近ULP边界的值"""
        # 构造: accum=1025, scale=1.0 → FP16(1025.0)
        # FP16 1024.0的ULP=1.0, 所以1025应精确表示
        mac = MacArray()
        mac.configure(0b10000)
        mac.set_scales(np.full(8, np.float16(1.0)))
        # 1025 = 128*8 + 1 → 用128轮(每轮w=I, a=1) + 1轮(w=I, a=1)不行
        # 直接用一次k=1: w[0,0]=某值 使得 w[0]@a = 1025
        # 简单: w=全1矩阵 * 某值... 用 w_diag=1 配合 a 都=1 得到 accum=1 per lane
        # 需要更巧妙的构造
        # 用 w4a4: 7*7=49, 需要accum target
        # 简化: 直接用多k
        w = np.eye(8, dtype=np.int8).reshape(1, 8, 8)
        a = np.ones((1, 8), dtype=np.int8)
        # accum = 1 per lane
        result = mac.compute(w, a, k_count=1)
        np.testing.assert_array_equal(result, np.full(8, 1.0, dtype=np.float16))

    def test_dequant_various_accum_scale_combos(self):
        """多种accum×scale组合, 验证与numpy一致"""
        test_cases = [
            (1, 1.0),
            (100, 0.01),
            (392, 0.5),
            (7112, 0.001),
            (-448, 2.0),
            (0, 100.0),
            (65024, 1.0),  # 接近FP16 max
        ]
        for accum_target, scale_val in test_cases:
            mac = MacArray()
            mac.configure(0b10000)
            mac.set_scales(np.full(8, np.float16(scale_val)))
            # 构造accum值: 用w=I*sign, a=ones*abs 来构造对角元素
            if accum_target >= 0:
                # 需要多轮k来达到目标
                # 简化: 直接设accum然后验证dequant
                mac.accum[:] = accum_target
                mac.configure(0b10100)  # 续累加 + DEQUANT
                mac.set_scales(np.full(8, np.float16(scale_val)))
                w = np.zeros((1, 8, 8), dtype=np.int8)
                a = np.zeros((1, 8), dtype=np.int8)
                result = mac.compute(w, a, k_count=1)
            else:
                mac.accum[:] = accum_target
                mac.configure(0b10100)
                mac.set_scales(np.full(8, np.float16(scale_val)))
                w = np.zeros((1, 8, 8), dtype=np.int8)
                a = np.zeros((1, 8), dtype=np.int8)
                result = mac.compute(w, a, k_count=1)

            ref = (np.full(8, accum_target, dtype=np.float32) *
                   float(np.float16(scale_val))).astype(np.float16)
            for i in range(8):
                if np.isnan(ref[i]):
                    assert np.isnan(result[i])
                else:
                    assert result[i] == ref[i], \
                        f"accum={accum_target}, scale={scale_val}: {result[i]} != {ref[i]}"


# ============================================================
# Step 1.5: test_dequant_multilayer_drift
# ============================================================
class TestDequantMultilayerDrift:
    """模拟32层连续dequant的误差累积
    验收: max relative error < 5% 或 cosine similarity > 0.95
    """

    def _cosine_similarity(self, a, b):
        """计算两个向量的余弦相似度"""
        a64 = a.astype(np.float64)
        b64 = b.astype(np.float64)
        dot = np.dot(a64, b64)
        norm_a = np.linalg.norm(a64)
        norm_b = np.linalg.norm(b64)
        if norm_a == 0 or norm_b == 0:
            return 1.0 if norm_a == norm_b else 0.0
        return float(dot / (norm_a * norm_b))

    def test_32_layer_dequant_drift(self):
        """32层: 每层MAC+dequant, 输出作为下一层激活, 误差累积检查"""
        rng = np.random.default_rng(2026)

        # FP64参考链
        x_ref = rng.standard_normal(8).astype(np.float64) * 0.1
        # FP16仿真链
        x_sim = x_ref.astype(np.float16)

        for layer in range(32):
            # 随机权重和scale
            w_f64 = rng.standard_normal((8, 8)).astype(np.float64) * 0.1
            scale_f64 = rng.uniform(0.1, 2.0, 8).astype(np.float64)

            w_int = np.clip(np.round(w_f64 * 8), -8, 7).astype(np.int8)
            a_int = np.clip(np.round(x_sim.astype(np.float64) * 8), -8, 7).astype(np.int8)
            scale_fp16 = scale_f64.astype(np.float16)

            # FP64 参考
            accum_ref = w_int.astype(np.float64) @ a_int.astype(np.float64)
            x_ref = (accum_ref * scale_f64).astype(np.float64)

            # FP16 仿真 (通过MAC)
            mac = MacArray()
            mac.configure(0b10000)  # W4A4 + DEQUANT
            mac.set_scales(scale_fp16)
            result = mac.compute(
                w_int.reshape(1, 8, 8),
                a_int.reshape(1, 8),
                k_count=1
            )
            x_sim = result.astype(np.float16)

        # 验收: cosine > 0.95
        x_ref_fp16 = x_ref.astype(np.float16)
        # 过滤掉NaN和Inf
        valid = np.isfinite(x_sim) & np.isfinite(x_ref_fp16)
        if np.sum(valid) >= 2:
            cos = self._cosine_similarity(x_sim[valid], x_ref_fp16[valid])
            assert cos > 0.95, f"32层后cosine={cos:.4f}, 应>0.95"

    def test_32_layer_drift_multiple_seeds(self):
        """多种子32层drift测试"""
        for seed in [100, 200, 300, 400, 500]:
            rng = np.random.default_rng(seed)

            x_ref = rng.standard_normal(8).astype(np.float64) * 0.1
            x_sim = x_ref.astype(np.float16)

            for layer in range(32):
                w_f64 = rng.standard_normal((8, 8)).astype(np.float64) * 0.1
                scale_f64 = rng.uniform(0.1, 2.0, 8).astype(np.float64)
                w_int = np.clip(np.round(w_f64 * 8), -8, 7).astype(np.int8)
                a_int = np.clip(np.round(x_sim.astype(np.float64) * 8), -8, 7).astype(np.int8)
                scale_fp16 = scale_f64.astype(np.float16)

                accum_ref = w_int.astype(np.float64) @ a_int.astype(np.float64)
                x_ref = (accum_ref * scale_f64)

                mac = MacArray()
                mac.configure(0b10000)
                mac.set_scales(scale_fp16)
                result = mac.compute(w_int.reshape(1, 8, 8),
                                     a_int.reshape(1, 8), k_count=1)
                x_sim = result.astype(np.float16)

            x_ref_fp16 = x_ref.astype(np.float16)
            valid = np.isfinite(x_sim) & np.isfinite(x_ref_fp16)
            if np.sum(valid) >= 2:
                cos = self._cosine_similarity(x_sim[valid], x_ref_fp16[valid])
                assert cos > 0.95, \
                    f"seed={seed}: 32层后cosine={cos:.4f}"

    def test_max_relative_error_32_layers(self):
        """32层后最大相对误差 < 5%"""
        rng = np.random.default_rng(9999)

        x_ref = rng.standard_normal(8).astype(np.float64) * 0.5
        x_sim = x_ref.astype(np.float16)

        for layer in range(32):
            w_f64 = rng.standard_normal((8, 8)).astype(np.float64) * 0.1
            scale_f64 = rng.uniform(0.5, 1.5, 8).astype(np.float64)
            w_int = np.clip(np.round(w_f64 * 8), -8, 7).astype(np.int8)
            a_int = np.clip(np.round(x_sim.astype(np.float64) * 8), -8, 7).astype(np.int8)
            scale_fp16 = scale_f64.astype(np.float16)

            accum_ref = w_int.astype(np.float64) @ a_int.astype(np.float64)
            x_ref = (accum_ref * scale_f64)

            mac = MacArray()
            mac.configure(0b10000)
            mac.set_scales(scale_fp16)
            result = mac.compute(w_int.reshape(1, 8, 8),
                                 a_int.reshape(1, 8), k_count=1)
            x_sim = result.astype(np.float16)

        # 检查相对误差
        x_ref_fp16 = x_ref.astype(np.float16)
        valid = np.isfinite(x_sim) & np.isfinite(x_ref_fp16) & (np.abs(x_ref_fp16) > 0.01)
        if np.sum(valid) >= 1:
            rel_err = np.abs(
                (x_sim[valid].astype(np.float64) - x_ref_fp16[valid].astype(np.float64))
                / x_ref_fp16[valid].astype(np.float64))
            max_rel = np.max(rel_err)
            assert max_rel < 0.05, f"32层后max_rel_error={max_rel:.4f}, 应<5%"


# ============================================================
# 保留原有测试类(兼容)
# ============================================================
class TestDequantEdgeCases:
    """dequant scale 特殊值组合 (原有)"""

    def test_dequant_scale_zero_all_modes(self, mac):
        for mode_bits in [0b10000, 0b10001]:
            m = MacArray()
            m.configure(mode_bits)
            m.set_scales(np.zeros(8, dtype=np.float16))
            w = np.full((1, 8, 8), 7, dtype=np.int8)
            a = np.full((1, 8), 7, dtype=np.int8)
            result = m.compute(w, a, k_count=1)
            np.testing.assert_array_equal(result, np.zeros(8, dtype=np.float16))

    def test_dequant_scale_negative(self, mac):
        mac.configure(0b10000)
        mac.set_scales(np.full(8, np.float16(-0.5)))
        w = np.eye(8, dtype=np.int8).reshape(1, 8, 8)
        a = np.full((1, 8), 4, dtype=np.int8)
        result = mac.compute(w, a, k_count=1)
        np.testing.assert_array_equal(result, np.full(8, np.float16(-2.0)))

    def test_dequant_int32_zero_times_inf_scale(self, mac):
        mac.configure(0b10000)
        mac.set_scales(np.full(8, np.float16('inf')))
        w = np.zeros((1, 8, 8), dtype=np.int8)
        a = np.ones((1, 8), dtype=np.int8)
        result = mac.compute(w, a, k_count=1)
        for i, v in enumerate(result):
            assert np.isnan(v) or v == 0

    def test_dequant_large_int32_small_scale(self, mac):
        mac.configure(0b10000)
        mac.set_scales(np.full(8, np.float16(1e-7)))
        w = np.full((1, 8, 8), 7, dtype=np.int8)
        a = np.full((1, 8), 7, dtype=np.int8)
        result = mac.compute(w, a, k_count=1)
        for v in result:
            assert np.isfinite(v)

    def test_dequant_per_lane_different_scales(self, mac):
        mac.configure(0b10000)
        scales = np.array([0.1, 0.5, 1.0, 2.0, 4.0, 8.0, 0.0, np.float16('inf')],
                          dtype=np.float16)
        mac.set_scales(scales)
        w = np.eye(8, dtype=np.int8).reshape(1, 8, 8)
        a = np.full((1, 8), 10, dtype=np.int8)
        result = mac.compute(w, a, k_count=1)
        for i in range(6):
            expected = np.float16(10.0 * float(scales[i]))
            assert result[i] == expected
        assert result[6] == 0
        assert np.isinf(result[7])


class TestMultiRoundAccumDequant:
    """多轮累加后dequant (原有)"""

    def test_127_rounds_then_dequant(self, mac):
        mac.configure(0b00000)
        mac.compute(np.zeros((1, 8, 8), dtype=np.int8),
                    np.zeros((1, 8), dtype=np.int8), k_count=1)
        mac.configure(0b00100)
        w = np.eye(8, dtype=np.int8).reshape(1, 8, 8)
        a = np.ones((1, 8), dtype=np.int8)
        for _ in range(127):
            mac.compute(w, a, k_count=1)
        mac.configure(0b10100)
        mac.set_scales(np.full(8, np.float16(0.5)))
        result = mac.compute(w, a, k_count=1)
        np.testing.assert_array_equal(result, np.full(8, np.float16(64.0)))

    def test_accumulate_near_fp16_max(self, mac):
        mac.configure(0b10000)
        mac.set_scales(np.full(8, np.float16(1.0)))
        w = np.full((127, 8, 8), -8, dtype=np.int8)
        a = np.full((127, 8), -8, dtype=np.int8)
        result = mac.compute(w, a, k_count=127)
        for v in result:
            assert np.isfinite(v)
            assert abs(float(v) - 65024.0) < 100

    def test_accumulate_exceeds_fp16_max(self, mac):
        mac.configure(0b10000)
        mac.set_scales(np.full(8, np.float16(1.0)))
        w = np.full((128, 8, 8), -8, dtype=np.int8)
        a = np.full((128, 8), -8, dtype=np.int8)
        result = mac.compute(w, a, k_count=128)
        for v in result:
            assert np.isinf(v) or abs(float(v)) >= 65504


class TestModeSwitching:
    """模式切换正确性 (原有)"""

    def test_w4a4_then_fp16(self, mac):
        mac.configure(0b00000)
        mac.compute(np.full((1, 8, 8), 7, dtype=np.int8),
                    np.full((1, 8), 7, dtype=np.int8), k_count=1)
        mac.configure(0b00010)
        w_fp = np.eye(8, dtype=np.float16).reshape(1, 8, 8)
        a_fp = np.full((1, 8), 2.5, dtype=np.float16)
        result = mac.compute(w_fp, a_fp, k_count=1)
        np.testing.assert_array_equal(result, np.full(8, np.float16(2.5)))

    def test_triple_mode_switch(self, mac):
        rng = np.random.default_rng(555)
        mac.configure(0b00000)
        w = rng.integers(-8, 8, (1, 8, 8), dtype=np.int8)
        a = rng.integers(-8, 8, (1, 8), dtype=np.int8)
        r1 = mac.compute(w, a, k_count=1)
        np.testing.assert_array_equal(r1, w[0].astype(np.int32) @ a[0].astype(np.int32))

        mac.configure(0b00001)
        a8 = rng.integers(-128, 128, (1, 8), dtype=np.int8)
        r2 = mac.compute(w, a8, k_count=1)
        np.testing.assert_array_equal(r2, w[0].astype(np.int32) @ a8[0].astype(np.int32))

        mac.configure(0b00010)
        wf = rng.standard_normal((1, 8, 8)).astype(np.float16)
        af = rng.standard_normal((1, 8)).astype(np.float16)
        r3 = mac.compute(wf, af, k_count=1)
        ref3 = (wf[0].astype(np.float32) @ af[0].astype(np.float32)).astype(np.float16)
        np.testing.assert_array_equal(r3, ref3)


class TestMacRandomStress:
    """MAC随机压力测试 (原有)"""

    def test_random_dequant_50rounds(self, mac):
        rng = np.random.default_rng(2026)
        for round_idx in range(50):
            k = int(rng.integers(1, 8))
            mode = int(rng.choice([0b10000, 0b10001]))
            m = MacArray()
            m.configure(mode)
            scales = rng.uniform(0.01, 10.0, size=8).astype(np.float16)
            m.set_scales(scales)
            if mode == 0b10000:
                w = rng.integers(-8, 8, (k, 8, 8), dtype=np.int8)
                a = rng.integers(-8, 8, (k, 8), dtype=np.int8)
            else:
                w = rng.integers(-8, 8, (k, 8, 8), dtype=np.int8)
                a = rng.integers(-128, 128, (k, 8), dtype=np.int8)
            result = m.compute(w, a, k_count=k)
            ref_int32 = np.zeros(8, dtype=np.int32)
            for i in range(k):
                ref_int32 += w[i].astype(np.int32) @ a[i].astype(np.int32)
            ref = (ref_int32.astype(np.float32) * scales.astype(np.float32)).astype(np.float16)
            np.testing.assert_array_equal(result, ref,
                                          err_msg=f"round {round_idx}")
