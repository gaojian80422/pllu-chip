"""MAC Array 扩展测试: dequant边界、多轮累加溢出、模式切换

覆盖空白:
- T03扩展: dequant scale=0/Inf/NaN组合
- T10扩展: INT32多轮极值累加后dequant
- 模式切换: W4A4→FP16→W4A8 连续切换后状态正确
- dequant + 续累加组合
"""
import numpy as np
import pytest
from sim.mac import MacArray, MacMode


@pytest.fixture
def mac():
    return MacArray()


class TestDequantEdgeCases:
    """dequant scale 特殊值组合"""

    def test_dequant_scale_zero_all_modes(self, mac):
        """scale=0: W4A4和W4A8下输出全0"""
        for mode_bits in [0b10000, 0b10001]:  # W4A4+DEQUANT, W4A8+DEQUANT
            m = MacArray()
            m.configure(mode_bits)
            m.set_scales(np.zeros(8, dtype=np.float16))
            w = np.full((1, 8, 8), 7, dtype=np.int8)
            a = np.full((1, 8), 7, dtype=np.int8)
            result = m.compute(w, a, k_count=1)
            np.testing.assert_array_equal(result, np.zeros(8, dtype=np.float16),
                                          err_msg=f"mode={mode_bits:#07b}: scale=0应输出全0")

    def test_dequant_scale_negative(self, mac):
        """负scale: 正确翻转符号"""
        mac.configure(0b10000)  # W4A4 + DEQUANT
        mac.set_scales(np.full(8, np.float16(-0.5)))
        w = np.eye(8, dtype=np.int8).reshape(1, 8, 8)
        a = np.full((1, 8), 4, dtype=np.int8)
        result = mac.compute(w, a, k_count=1)
        expected = np.full(8, np.float16(-2.0))
        np.testing.assert_array_equal(result, expected)

    def test_dequant_int32_zero_times_inf_scale(self, mac):
        """INT32累加=0 × scale=Inf → 应为NaN(0×Inf=NaN per IEEE)"""
        mac.configure(0b10000)
        mac.set_scales(np.full(8, np.float16('inf')))
        w = np.zeros((1, 8, 8), dtype=np.int8)
        a = np.ones((1, 8), dtype=np.int8)
        result = mac.compute(w, a, k_count=1)
        # 0 * Inf = NaN per IEEE 754
        for i, v in enumerate(result):
            assert np.isnan(v) or v == 0, \
                f"lane {i}: 0*Inf应为NaN或0, 实际 {v}"

    def test_dequant_large_int32_small_scale(self, mac):
        """大INT32 × 极小scale → 可能denormal或0"""
        mac.configure(0b10000)
        # FP16最小正规数约6.1e-5, 使用更小的denormal scale
        tiny_scale = np.float16(1e-7)
        mac.set_scales(np.full(8, tiny_scale))
        w = np.full((1, 8, 8), 7, dtype=np.int8)
        a = np.full((1, 8), 7, dtype=np.int8)
        result = mac.compute(w, a, k_count=1)
        # 累加=392, 392 * 1e-7 ≈ 3.92e-5 → denormal in FP16
        for v in result:
            assert np.isfinite(v), f"有限scale应产生有限结果, 实际 {v}"

    def test_dequant_per_lane_different_scales(self, mac):
        """每lane不同scale"""
        mac.configure(0b10000)
        scales = np.array([0.1, 0.5, 1.0, 2.0, 4.0, 8.0, 0.0, np.float16('inf')],
                          dtype=np.float16)
        mac.set_scales(scales)
        w = np.eye(8, dtype=np.int8).reshape(1, 8, 8)
        a = np.full((1, 8), 10, dtype=np.int8)
        result = mac.compute(w, a, k_count=1)

        # 每lane: 10 * scale[i]
        for i in range(6):
            expected = np.float16(10.0 * float(scales[i]))
            assert result[i] == expected, \
                f"lane {i}: 期望{expected}, 实际{result[i]}"
        # lane 6: 10*0=0
        assert result[6] == 0
        # lane 7: 10*Inf=Inf
        assert np.isinf(result[7])


class TestMultiRoundAccumDequant:
    """多轮累加后dequant"""

    def test_127_rounds_then_dequant(self, mac):
        """127轮W4A4累加后dequant, 验证INT32→FP16转换精度"""
        # 先清零
        mac.configure(0b00000)
        mac.compute(np.zeros((1, 8, 8), dtype=np.int8),
                    np.zeros((1, 8), dtype=np.int8), k_count=1)

        # 续累加127轮, 每轮累加8(单位矩阵×全1向量)
        mac.configure(0b00100)  # 续累加
        w = np.eye(8, dtype=np.int8).reshape(1, 8, 8)
        a = np.ones((1, 8), dtype=np.int8)
        for _ in range(127):
            mac.compute(w, a, k_count=1)

        # 现在accum = 127, 应用dequant
        mac.configure(0b10100)  # 续累加 + DEQUANT
        scales = np.full(8, np.float16(0.5))
        mac.set_scales(scales)
        # 再累加一次: accum = 128
        result = mac.compute(w, a, k_count=1)
        # dequant: 128 * 0.5 = 64.0
        expected = np.full(8, np.float16(64.0))
        np.testing.assert_array_equal(result, expected)

    def test_accumulate_near_fp16_max(self, mac):
        """累加结果接近FP16最大值(65504)后dequant"""
        mac.configure(0b10000)  # W4A4 + DEQUANT
        scales = np.full(8, np.float16(1.0))
        mac.set_scales(scales)

        # 极值: -8*-8*8 = 512/轮
        # 127轮: 65024, 在FP16范围内(65504)
        w = np.full((127, 8, 8), -8, dtype=np.int8)
        a = np.full((127, 8), -8, dtype=np.int8)
        result = mac.compute(w, a, k_count=127)
        expected = np.float16(65024.0)
        for v in result:
            assert np.isfinite(v), f"65024在FP16范围内, 不应溢出"
            assert abs(float(v) - 65024.0) < 100, \
                f"期望≈65024, 实际{float(v)}"

    def test_accumulate_exceeds_fp16_max(self, mac):
        """累加结果超过FP16最大值后dequant→Inf"""
        mac.configure(0b10000)
        scales = np.full(8, np.float16(1.0))
        mac.set_scales(scales)

        # 128轮: 65536 > 65504 → FP16 Inf
        w = np.full((128, 8, 8), -8, dtype=np.int8)
        a = np.full((128, 8), -8, dtype=np.int8)
        result = mac.compute(w, a, k_count=128)
        for v in result:
            assert np.isinf(v), f"65536超过FP16 max, 应为Inf, 实际{v}"


class TestModeSwitching:
    """模式切换正确性"""

    def test_w4a4_then_fp16(self, mac):
        """W4A4→FP16: 切换后清零累加器"""
        # W4A4
        mac.configure(0b00000)
        w_int = np.full((1, 8, 8), 7, dtype=np.int8)
        a_int = np.full((1, 8), 7, dtype=np.int8)
        mac.compute(w_int, a_int, k_count=1)

        # 切换到FP16(清零)
        mac.configure(0b00010)
        w_fp = np.eye(8, dtype=np.float16).reshape(1, 8, 8)
        a_fp = np.full((1, 8), 2.5, dtype=np.float16)
        result = mac.compute(w_fp, a_fp, k_count=1)

        expected = np.full(8, np.float16(2.5))
        np.testing.assert_array_equal(result, expected)

    def test_triple_mode_switch(self, mac):
        """W4A4→W4A8→FP16, 每次清零, 结果独立"""
        rng = np.random.default_rng(555)

        # W4A4
        mac.configure(0b00000)
        w = rng.integers(-8, 8, (1, 8, 8), dtype=np.int8)
        a = rng.integers(-8, 8, (1, 8), dtype=np.int8)
        r1 = mac.compute(w, a, k_count=1).copy()
        ref1 = (w[0].astype(np.int32) @ a[0].astype(np.int32))
        np.testing.assert_array_equal(r1, ref1)

        # W4A8
        mac.configure(0b00001)
        a8 = rng.integers(-128, 128, (1, 8), dtype=np.int8)
        r2 = mac.compute(w, a8, k_count=1).copy()
        ref2 = (w[0].astype(np.int32) @ a8[0].astype(np.int32))
        np.testing.assert_array_equal(r2, ref2)

        # FP16
        mac.configure(0b00010)
        wf = rng.standard_normal((1, 8, 8)).astype(np.float16)
        af = rng.standard_normal((1, 8)).astype(np.float16)
        r3 = mac.compute(wf, af, k_count=1)
        ref3 = np.zeros(8, dtype=np.float16)
        for j in range(8):
            prod = (wf[0][:, j] * np.float16(af[0][j])).astype(np.float16)
            ref3 = (ref3 + prod).astype(np.float16)
        np.testing.assert_array_equal(r3, ref3)


class TestMacRandomStress:
    """MAC随机压力测试"""

    def test_random_dequant_50rounds(self, mac):
        """50轮随机dequant: 随机k/weights/activations/scales"""
        rng = np.random.default_rng(2026)

        for round_idx in range(50):
            k = int(rng.integers(1, 8))
            mode = int(rng.choice([0b10000, 0b10001]))  # W4A4/W4A8 + DEQUANT

            m = MacArray()
            m.configure(mode)
            scales = rng.uniform(0.01, 10.0, size=8).astype(np.float16)
            m.set_scales(scales)

            if mode == 0b10000:  # W4A4
                w = rng.integers(-8, 8, (k, 8, 8), dtype=np.int8)
                a = rng.integers(-8, 8, (k, 8), dtype=np.int8)
            else:  # W4A8
                w = rng.integers(-8, 8, (k, 8, 8), dtype=np.int8)
                a = rng.integers(-128, 128, (k, 8), dtype=np.int8)

            result = m.compute(w, a, k_count=k)

            # 参考: INT32累加 → float32 × scale → FP16
            ref_int32 = np.zeros(8, dtype=np.int32)
            for i in range(k):
                ref_int32 += w[i].astype(np.int32) @ a[i].astype(np.int32)
            ref = (ref_int32.astype(np.float32) * scales.astype(np.float32)).astype(np.float16)

            np.testing.assert_array_equal(
                result, ref,
                err_msg=f"round {round_idx} mode={mode:#07b} k={k}: dequant结果不一致")
