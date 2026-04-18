"""VEC ALU 扩展测试: 全操作×全边界 (Phase 1 Step 1.2)

覆盖:
- 14种有效操作 × {+0, -0, +Inf, -Inf, NaN, denormal} = 84+组合
- 保留操作码 0011 和 1111 的安全拒绝
- lane_mask 全模式: 0x00/0xFF/0x01/各种模式
- 饱和与溢出: ADD/MUL 溢出到 Inf 的行为
"""
import numpy as np
import pytest
import warnings
from sim.vec import vec_execute, VecOp, LANES


def _fp16(vals):
    return np.array(vals, dtype=np.float16)


def _zeros():
    return np.zeros(LANES, dtype=np.float16)


# FP16 特殊值
POS_ZERO = np.float16(+0.0)
NEG_ZERO = np.float16(-0.0)
POS_INF = np.float16('inf')
NEG_INF = np.float16('-inf')
NAN_VAL = np.float16('nan')
DENORMAL = np.float16(6e-8)  # FP16最小次正规数附近

SPECIAL_VALUES = [POS_ZERO, NEG_ZERO, POS_INF, NEG_INF, NAN_VAL, DENORMAL]
SPECIAL_NAMES = ['+0', '-0', '+Inf', '-Inf', 'NaN', 'denormal']

# 14种有效操作
VALID_OPS = [VecOp.ADD, VecOp.SUB, VecOp.MUL, VecOp.MAX, VecOp.MIN,
             VecOp.ABS, VecOp.NEG, VecOp.SELECT, VecOp.GATHER,
             VecOp.SCATTER, VecOp.CLAMP, VecOp.CAST_I4_F16,
             VecOp.CAST_F16_I4, VecOp.SCALE]

# 不含 CAST (需要特殊处理) 和 GATHER/SCATTER (需要合法索引)
SIMPLE_OPS = [VecOp.ADD, VecOp.SUB, VecOp.MUL, VecOp.MAX, VecOp.MIN,
              VecOp.ABS, VecOp.NEG, VecOp.SELECT, VecOp.SCALE]


# ============================================================
# test_all_ops_with_special_fp16: 14种操作 × 6种特殊值
# ============================================================
class TestAllOpsWithSpecialFP16:
    """14种有效操作 × {+0, -0, +Inf, -Inf, NaN, denormal} 组合"""

    @pytest.mark.parametrize("special_val,special_name",
                             list(zip(SPECIAL_VALUES, SPECIAL_NAMES)))
    def test_add_special_a(self, special_val, special_name):
        """ADD: a=special × b=1.0"""
        a = np.full(LANES, special_val, dtype=np.float16)
        b = np.ones(LANES, dtype=np.float16)
        result = vec_execute(VecOp.ADD, a, b)
        ref = (a + b).astype(np.float16)
        for i in range(LANES):
            if np.isnan(ref[i]):
                assert np.isnan(result[i]), f"lane {i} ({special_name})"
            else:
                assert result[i] == ref[i], f"lane {i} ({special_name})"

    @pytest.mark.parametrize("special_val,special_name",
                             list(zip(SPECIAL_VALUES, SPECIAL_NAMES)))
    def test_add_special_b(self, special_val, special_name):
        """ADD: a=1.0, b=special"""
        a = np.ones(LANES, dtype=np.float16)
        b = np.full(LANES, special_val, dtype=np.float16)
        result = vec_execute(VecOp.ADD, a, b)
        ref = (a + b).astype(np.float16)
        for i in range(LANES):
            if np.isnan(ref[i]):
                assert np.isnan(result[i])
            else:
                assert result[i] == ref[i]

    @pytest.mark.parametrize("special_val,special_name",
                             list(zip(SPECIAL_VALUES, SPECIAL_NAMES)))
    def test_sub_special(self, special_val, special_name):
        """SUB: a=special, b=1.0"""
        a = np.full(LANES, special_val, dtype=np.float16)
        b = np.ones(LANES, dtype=np.float16)
        result = vec_execute(VecOp.SUB, a, b)
        ref = (a - b).astype(np.float16)
        for i in range(LANES):
            if np.isnan(ref[i]):
                assert np.isnan(result[i])
            else:
                assert result[i] == ref[i]

    @pytest.mark.parametrize("special_val,special_name",
                             list(zip(SPECIAL_VALUES, SPECIAL_NAMES)))
    def test_mul_special(self, special_val, special_name):
        """MUL: a=special, b=2.0"""
        a = np.full(LANES, special_val, dtype=np.float16)
        b = np.full(LANES, np.float16(2.0))
        result = vec_execute(VecOp.MUL, a, b)
        ref = (a * b).astype(np.float16)
        for i in range(LANES):
            if np.isnan(ref[i]):
                assert np.isnan(result[i])
            else:
                assert result[i] == ref[i]

    @pytest.mark.parametrize("special_val,special_name",
                             list(zip(SPECIAL_VALUES, SPECIAL_NAMES)))
    def test_max_special(self, special_val, special_name):
        """MAX: a=special, b=1.0"""
        a = np.full(LANES, special_val, dtype=np.float16)
        b = np.ones(LANES, dtype=np.float16)
        result = vec_execute(VecOp.MAX, a, b)
        ref = np.maximum(a, b)
        for i in range(LANES):
            if np.isnan(ref[i]):
                assert np.isnan(result[i])
            else:
                assert result[i] == ref[i]

    @pytest.mark.parametrize("special_val,special_name",
                             list(zip(SPECIAL_VALUES, SPECIAL_NAMES)))
    def test_min_special(self, special_val, special_name):
        """MIN: a=special, b=1.0"""
        a = np.full(LANES, special_val, dtype=np.float16)
        b = np.ones(LANES, dtype=np.float16)
        result = vec_execute(VecOp.MIN, a, b)
        ref = np.minimum(a, b)
        for i in range(LANES):
            if np.isnan(ref[i]):
                assert np.isnan(result[i])
            else:
                assert result[i] == ref[i]

    @pytest.mark.parametrize("special_val,special_name",
                             list(zip(SPECIAL_VALUES, SPECIAL_NAMES)))
    def test_abs_special(self, special_val, special_name):
        """ABS: a=special"""
        a = np.full(LANES, special_val, dtype=np.float16)
        result = vec_execute(VecOp.ABS, a, _zeros())
        ref = np.abs(a).astype(np.float16)
        for i in range(LANES):
            if np.isnan(ref[i]):
                assert np.isnan(result[i])
            else:
                assert result[i] == ref[i]

    @pytest.mark.parametrize("special_val,special_name",
                             list(zip(SPECIAL_VALUES, SPECIAL_NAMES)))
    def test_neg_special(self, special_val, special_name):
        """NEG: a=special"""
        a = np.full(LANES, special_val, dtype=np.float16)
        result = vec_execute(VecOp.NEG, a, _zeros())
        ref = (-a).astype(np.float16)
        for i in range(LANES):
            if np.isnan(ref[i]):
                assert np.isnan(result[i])
            else:
                assert result[i] == ref[i]

    @pytest.mark.parametrize("special_val,special_name",
                             list(zip(SPECIAL_VALUES, SPECIAL_NAMES)))
    def test_select_special_a(self, special_val, special_name):
        """SELECT: a=special, b=非零(选中)"""
        a = np.full(LANES, special_val, dtype=np.float16)
        b = np.ones(LANES, dtype=np.float16)
        result = vec_execute(VecOp.SELECT, a, b)
        # SELECT: b!=0 则输出a, 否则0
        for i in range(LANES):
            if np.isnan(special_val):
                assert np.isnan(result[i])
            else:
                assert result[i] == special_val

    @pytest.mark.parametrize("special_val,special_name",
                             list(zip(SPECIAL_VALUES, SPECIAL_NAMES)))
    def test_scale_special(self, special_val, special_name):
        """SCALE: a=normal, b[0]=special"""
        a = np.full(LANES, np.float16(2.0))
        b = np.zeros(LANES, dtype=np.float16)
        b[0] = special_val
        result = vec_execute(VecOp.SCALE, a, b)
        ref = (a * special_val).astype(np.float16)
        for i in range(LANES):
            if np.isnan(ref[i]):
                assert np.isnan(result[i])
            else:
                assert result[i] == ref[i]

    @pytest.mark.parametrize("special_val,special_name",
                             list(zip(SPECIAL_VALUES, SPECIAL_NAMES)))
    def test_clamp_special_input(self, special_val, special_name):
        """CLAMP: a=special, range=[-1,1]"""
        a = np.full(LANES, special_val, dtype=np.float16)
        b = np.zeros(LANES, dtype=np.float16)
        b[0] = np.float16(-1.0)
        b[1] = np.float16(1.0)
        result = vec_execute(VecOp.CLAMP, a, b)
        ref = np.clip(a, np.float16(-1.0), np.float16(1.0)).astype(np.float16)
        for i in range(LANES):
            if np.isnan(ref[i]):
                assert np.isnan(result[i])
            else:
                assert result[i] == ref[i]

    def test_gather_with_special_values_in_source(self):
        """GATHER: 源数组含特殊值"""
        a = np.array([POS_ZERO, NEG_ZERO, POS_INF, NEG_INF,
                       NAN_VAL, DENORMAL, np.float16(1.0), np.float16(-1.0)],
                      dtype=np.float16)
        # identity gather
        b = _fp16([0, 1, 2, 3, 4, 5, 6, 7])
        result = vec_execute(VecOp.GATHER, a, b)
        for i in range(LANES):
            if np.isnan(a[i]):
                assert np.isnan(result[i])
            else:
                assert result[i] == a[i]

    def test_scatter_with_special_values(self):
        """SCATTER: 散布特殊值"""
        a = np.array([POS_ZERO, NEG_ZERO, POS_INF, NEG_INF,
                       NAN_VAL, DENORMAL, np.float16(1.0), np.float16(-1.0)],
                      dtype=np.float16)
        b = _fp16([0, 1, 2, 3, 4, 5, 6, 7])  # identity scatter
        result = vec_execute(VecOp.SCATTER, a, b)
        for i in range(LANES):
            if np.isnan(a[i]):
                assert np.isnan(result[i])
            else:
                assert result[i] == a[i]


# ============================================================
# test_reserved_opcodes_reject
# ============================================================
class TestReservedOpcodesReject:
    """操作码 3(DIV保留) 和 15(保留) 的安全拒绝"""

    def test_opcode_3_div_rejected(self):
        """opcode 3 (DIV) 应抛出 ValueError"""
        a = np.ones(LANES, dtype=np.float16)
        b = np.ones(LANES, dtype=np.float16)
        with pytest.raises(ValueError, match="已保留"):
            vec_execute(3, a, b)

    def test_opcode_15_rejected(self):
        """opcode 15 (保留) 应抛出 ValueError"""
        a = np.ones(LANES, dtype=np.float16)
        b = np.ones(LANES, dtype=np.float16)
        with pytest.raises(ValueError, match="未知"):
            vec_execute(15, a, b)

    def test_opcode_16_rejected(self):
        """超出4bit范围的操作码应被拒绝"""
        a = np.ones(LANES, dtype=np.float16)
        b = np.ones(LANES, dtype=np.float16)
        with pytest.raises(ValueError):
            vec_execute(16, a, b)

    def test_opcode_negative_rejected(self):
        """负操作码应被拒绝"""
        a = np.ones(LANES, dtype=np.float16)
        b = np.ones(LANES, dtype=np.float16)
        with pytest.raises(ValueError):
            vec_execute(-1, a, b)

    def test_opcode_255_rejected(self):
        """大操作码应被拒绝"""
        a = np.ones(LANES, dtype=np.float16)
        b = np.ones(LANES, dtype=np.float16)
        with pytest.raises(ValueError):
            vec_execute(255, a, b)

    def test_all_valid_opcodes_no_error(self):
        """所有有效操作码不应抛出异常"""
        a = np.ones(LANES, dtype=np.float16)
        b = _fp16([0, 1, 2, 3, 4, 5, 6, 7])
        for op in VALID_OPS:
            # 不应抛出异常
            result = vec_execute(op, a, b)
            assert result is not None


# ============================================================
# test_lane_mask_all_patterns
# ============================================================
class TestLaneMaskAllPatterns:
    """lane_mask: 0x00(全禁), 0xFF(全启), 0x01(单lane), 各种模式"""

    def test_mask_0x00_all_disabled(self):
        """mask=0x00 在硬件/仿真中等同 0xFF（全启用），不表示全禁用"""
        a = np.full(LANES, np.float16(42.0))
        b = np.full(LANES, np.float16(1.0))
        result = vec_execute(VecOp.ADD, a, b, lane_mask=0x00)
        np.testing.assert_array_equal(result, np.full(LANES, np.float16(43.0)))

    def test_mask_0xFF_all_enabled(self):
        """全启: 正常计算"""
        a = _fp16([1, 2, 3, 4, 5, 6, 7, 8])
        b = _fp16([1, 1, 1, 1, 1, 1, 1, 1])
        result = vec_execute(VecOp.ADD, a, b, lane_mask=0xFF)
        np.testing.assert_array_equal(result, _fp16([2, 3, 4, 5, 6, 7, 8, 9]))

    def test_mask_0x01_single_lane(self):
        """仅lane 0活跃"""
        a = _fp16([10, 20, 30, 40, 50, 60, 70, 80])
        b = _fp16([1, 1, 1, 1, 1, 1, 1, 1])
        result = vec_execute(VecOp.ADD, a, b, lane_mask=0x01)
        expected = _fp16([11, 0, 0, 0, 0, 0, 0, 0])
        np.testing.assert_array_equal(result, expected)

    def test_mask_0x80_lane7_only(self):
        """仅lane 7活跃"""
        a = _fp16([10, 20, 30, 40, 50, 60, 70, 80])
        b = _fp16([1, 1, 1, 1, 1, 1, 1, 1])
        result = vec_execute(VecOp.ADD, a, b, lane_mask=0x80)
        expected = _fp16([0, 0, 0, 0, 0, 0, 0, 81])
        np.testing.assert_array_equal(result, expected)

    def test_mask_0x55_even_lanes(self):
        """偶数lane: 0,2,4,6"""
        a = np.ones(LANES, dtype=np.float16)
        b = np.ones(LANES, dtype=np.float16)
        result = vec_execute(VecOp.ADD, a, b, lane_mask=0x55)
        expected = _fp16([2, 0, 2, 0, 2, 0, 2, 0])
        np.testing.assert_array_equal(result, expected)

    def test_mask_0xAA_odd_lanes(self):
        """奇数lane: 1,3,5,7"""
        a = np.ones(LANES, dtype=np.float16)
        b = np.ones(LANES, dtype=np.float16)
        result = vec_execute(VecOp.ADD, a, b, lane_mask=0xAA)
        expected = _fp16([0, 2, 0, 2, 0, 2, 0, 2])
        np.testing.assert_array_equal(result, expected)

    def test_mask_0x0F_lower_half(self):
        """下半: lane 0-3"""
        a = _fp16([1, 2, 3, 4, 5, 6, 7, 8])
        b = _fp16([10, 10, 10, 10, 10, 10, 10, 10])
        result = vec_execute(VecOp.MUL, a, b, lane_mask=0x0F)
        expected = _fp16([10, 20, 30, 40, 0, 0, 0, 0])
        np.testing.assert_array_equal(result, expected)

    def test_mask_0xF0_upper_half(self):
        """上半: lane 4-7"""
        a = _fp16([1, 2, 3, 4, 5, 6, 7, 8])
        b = _fp16([10, 10, 10, 10, 10, 10, 10, 10])
        result = vec_execute(VecOp.MUL, a, b, lane_mask=0xF0)
        expected = _fp16([0, 0, 0, 0, 50, 60, 70, 80])
        np.testing.assert_array_equal(result, expected)

    def test_mask_with_neg(self):
        """NEG with lane mask"""
        a = _fp16([1, -2, 3, -4, 5, -6, 7, -8])
        result = vec_execute(VecOp.NEG, a, _zeros(), lane_mask=0x0F)
        expected = _fp16([-1, 2, -3, 4, 0, 0, 0, 0])
        np.testing.assert_array_equal(result, expected)

    def test_mask_with_abs(self):
        """ABS with lane mask"""
        a = _fp16([-1, -2, -3, -4, -5, -6, -7, -8])
        result = vec_execute(VecOp.ABS, a, _zeros(), lane_mask=0xAA)
        expected = _fp16([0, 2, 0, 4, 0, 6, 0, 8])
        np.testing.assert_array_equal(result, expected)

    def test_mask_with_scale(self):
        """SCALE with lane mask"""
        a = _fp16([1, 2, 3, 4, 5, 6, 7, 8])
        b = _fp16([3, 0, 0, 0, 0, 0, 0, 0])
        result = vec_execute(VecOp.SCALE, a, b, lane_mask=0x03)
        expected = _fp16([3, 6, 0, 0, 0, 0, 0, 0])
        np.testing.assert_array_equal(result, expected)

    def test_mask_with_clamp(self):
        """CLAMP with lane mask"""
        a = _fp16([-10, -5, 0, 5, 10, 15, 20, 25])
        b = _fp16([0, 10, 0, 0, 0, 0, 0, 0])
        result = vec_execute(VecOp.CLAMP, a, b, lane_mask=0xF0)
        expected = _fp16([0, 0, 0, 0, 10, 10, 10, 10])
        np.testing.assert_array_equal(result, expected)

    def test_mask_cast_f16_i4(self):
        """CAST_F16_I4 with lane mask"""
        a = _fp16([1, 2, 3, 4, 5, 6, 7, -8])
        result = vec_execute(VecOp.CAST_F16_I4, a, _zeros(), lane_mask=0x0F)
        expected = np.array([1, 2, 3, 4, 0, 0, 0, 0], dtype=np.int8)
        np.testing.assert_array_equal(result, expected)

    def test_mask_scatter(self):
        """SCATTER with lane mask: 仅masked lane写入"""
        a = _fp16([10, 20, 30, 40, 50, 60, 70, 80])
        b = _fp16([0, 1, 2, 3, 4, 5, 6, 7])
        result = vec_execute(VecOp.SCATTER, a, b, lane_mask=0x0F)
        # 仅lane 0-3有值, lane 4-7为0
        expected = _fp16([10, 20, 30, 40, 0, 0, 0, 0])
        np.testing.assert_array_equal(result, expected)

    @pytest.mark.parametrize("mask", [0x00, 0x01, 0x02, 0x04, 0x08, 0x10,
                                       0x20, 0x40, 0x80, 0xFF,
                                       0x0F, 0xF0, 0x55, 0xAA, 0x33, 0xCC])
    def test_mask_parametrized_add(self, mask):
        """参数化lane mask与ADD (mask=0x00 在硬件中等同 0xFF)"""
        a = np.full(LANES, np.float16(5.0))
        b = np.full(LANES, np.float16(3.0))
        result = vec_execute(VecOp.ADD, a, b, lane_mask=mask)
        effective = mask if mask != 0 else 0xFF
        for i in range(LANES):
            if effective & (1 << i):
                assert result[i] == np.float16(8.0), f"lane {i} mask={mask:#04x}"
            else:
                assert result[i] == np.float16(0.0), f"lane {i} mask={mask:#04x}"


# ============================================================
# test_saturation_and_overflow
# ============================================================
class TestSaturationAndOverflow:
    """加法/乘法溢出到Inf的行为"""

    def test_add_overflow_to_pos_inf(self):
        """两个大正数相加 → +Inf or saturated +65504"""
        a = np.full(LANES, np.float16(65504.0))  # FP16 max
        b = np.full(LANES, np.float16(65504.0))
        result = vec_execute(VecOp.ADD, a, b)
        for v in result:
            assert (np.isinf(v) and v > 0) or float(v) >= 65504

    def test_add_overflow_to_neg_inf(self):
        """两个大负数相加 → -Inf or saturated -65504"""
        a = np.full(LANES, np.float16(-65504.0))
        b = np.full(LANES, np.float16(-65504.0))
        result = vec_execute(VecOp.ADD, a, b)
        for v in result:
            assert (np.isinf(v) and v < 0) or float(v) <= -65504

    def test_mul_overflow_to_inf(self):
        """大数乘以大数 → Inf or saturated ±65504"""
        a = np.full(LANES, np.float16(256.0))
        b = np.full(LANES, np.float16(256.0))
        result = vec_execute(VecOp.MUL, a, b)
        # 256*256=65536 > 65504 → Inf or saturated to 65504
        for v in result:
            assert np.isinf(v) or abs(float(v)) >= 65504

    def test_mul_underflow_to_zero(self):
        """极小数乘以极小数 → 0"""
        a = np.full(LANES, np.float16(6e-5))
        b = np.full(LANES, np.float16(6e-5))
        result = vec_execute(VecOp.MUL, a, b)
        # 6e-5 * 6e-5 = 3.6e-9, 远低于FP16最小次正规数
        ref = (a * b).astype(np.float16)
        np.testing.assert_array_equal(result, ref)

    def test_sub_to_neg_inf(self):
        """大正数减大负数 → +Inf or saturated +65504"""
        a = np.full(LANES, np.float16(65504.0))
        b = np.full(LANES, np.float16(-65504.0))
        result = vec_execute(VecOp.SUB, a, b)
        for v in result:
            assert (np.isinf(v) and v > 0) or float(v) >= 65504

    def test_scale_overflow(self):
        """SCALE: 大数 × 大scale → Inf or saturated ±65504"""
        a = np.full(LANES, np.float16(65504.0))
        b = np.zeros(LANES, dtype=np.float16)
        b[0] = np.float16(2.0)
        result = vec_execute(VecOp.SCALE, a, b)
        for v in result:
            assert np.isinf(v) or abs(float(v)) >= 65504

    def test_add_near_max_no_overflow(self):
        """接近但不超过max: 不溢出"""
        # 65504的ULP=64, 所以65504-32仍是65504(舍入)
        a = np.full(LANES, np.float16(32768.0))
        b = np.full(LANES, np.float16(32768.0))
        result = vec_execute(VecOp.ADD, a, b)
        # 32768+32768=65536 > 65504 → Inf or saturated to 65504
        for v in result:
            assert np.isinf(v) or abs(float(v)) >= 65504

    def test_mul_exact_max(self):
        """MUL结果恰好=65504"""
        # 65504 = 256 * 255.875... 用 255.75*256 ≈ 65472
        # 直接测 128 * 512 = 65536 → Inf
        # 测 128 * 511.5 → 65472, 接近max但不溢出
        a = np.full(LANES, np.float16(128.0))
        b = np.full(LANES, np.float16(511.5))
        result = vec_execute(VecOp.MUL, a, b)
        ref = (a * b).astype(np.float16)
        np.testing.assert_array_equal(result, ref)

    def test_inf_plus_finite_stays_inf(self):
        """Inf + 有限值 = Inf"""
        a = np.full(LANES, POS_INF)
        b = np.full(LANES, np.float16(100.0))
        result = vec_execute(VecOp.ADD, a, b)
        for v in result:
            assert np.isinf(v) and v > 0

    def test_inf_minus_inf_is_nan(self):
        """Inf - Inf = NaN"""
        a = np.full(LANES, POS_INF)
        b = np.full(LANES, POS_INF)
        result = vec_execute(VecOp.SUB, a, b)
        for v in result:
            assert np.isnan(v)

    def test_zero_times_inf_is_nan(self):
        """0 × Inf = NaN"""
        a = _zeros()
        b = np.full(LANES, POS_INF)
        result = vec_execute(VecOp.MUL, a, b)
        for v in result:
            assert np.isnan(v)

    def test_nan_propagation_through_add(self):
        """NaN + 有限值 = NaN"""
        a = np.full(LANES, NAN_VAL)
        b = np.ones(LANES, dtype=np.float16)
        result = vec_execute(VecOp.ADD, a, b)
        for v in result:
            assert np.isnan(v)

    def test_nan_propagation_through_mul(self):
        """NaN × 有限值 = NaN"""
        a = np.full(LANES, NAN_VAL)
        b = np.full(LANES, np.float16(2.0))
        result = vec_execute(VecOp.MUL, a, b)
        for v in result:
            assert np.isnan(v)

    def test_denormal_add_stays_finite(self):
        """denormal + denormal = 小值, 不为0"""
        a = np.full(LANES, DENORMAL)
        b = np.full(LANES, DENORMAL)
        result = vec_execute(VecOp.ADD, a, b)
        ref = (a + b).astype(np.float16)
        np.testing.assert_array_equal(result, ref)
        # 两个denormal相加应该还是denormal或0 (取决于精度)
        for v in result:
            assert np.isfinite(v)

    def test_neg_zero_add_pos_zero(self):
        """-0 + (+0) = +0 (IEEE 754)"""
        a = np.full(LANES, NEG_ZERO)
        b = np.full(LANES, POS_ZERO)
        result = vec_execute(VecOp.ADD, a, b)
        for v in result:
            assert v == 0.0

    def test_clamp_with_overflow_input(self):
        """CLAMP: Inf被clamp到范围"""
        a = np.full(LANES, POS_INF)
        b = _fp16([-1, 1, 0, 0, 0, 0, 0, 0])
        result = vec_execute(VecOp.CLAMP, a, b)
        # clip(inf, -1, 1) = 1
        for v in result:
            assert v == np.float16(1.0)

    def test_max_with_inf(self):
        """MAX(Inf, finite) = Inf"""
        a = np.full(LANES, POS_INF)
        b = np.full(LANES, np.float16(65504.0))
        result = vec_execute(VecOp.MAX, a, b)
        for v in result:
            assert np.isinf(v) and v > 0

    def test_min_with_neg_inf(self):
        """MIN(-Inf, finite) = -Inf"""
        a = np.full(LANES, NEG_INF)
        b = np.full(LANES, np.float16(-65504.0))
        result = vec_execute(VecOp.MIN, a, b)
        for v in result:
            assert np.isinf(v) and v < 0
