"""VEC ALU测试

验收标准 (dev_guide.md §4 Step 4):
- 16种操作码各3个测试用例, 含边界值
- GATHER/SCATTER索引正确
- SCALE广播乘正确
"""
import numpy as np
import pytest
from sim.vec import vec_execute, VecOp, LANES

pytestmark = pytest.mark.smoke


def _fp16(vals):
    return np.array(vals, dtype=np.float16)


def _zeros():
    return np.zeros(LANES, dtype=np.float16)


# === ADD ===

def test_add_basic():
    a = _fp16([1, 2, 3, 4, 5, 6, 7, 8])
    b = _fp16([8, 7, 6, 5, 4, 3, 2, 1])
    np.testing.assert_array_equal(vec_execute(VecOp.ADD, a, b), _fp16([9]*8))

def test_add_negative():
    a = _fp16([1, -1, 0, 5, -5, 10, -10, 0])
    b = _fp16([-1, 1, 0, -5, 5, -10, 10, 0])
    np.testing.assert_array_equal(vec_execute(VecOp.ADD, a, b), _zeros())

def test_add_zero():
    a = _fp16([1, 2, 3, 4, 5, 6, 7, 8])
    np.testing.assert_array_equal(vec_execute(VecOp.ADD, a, _zeros()), a)


# === SUB ===

def test_sub_basic():
    a = _fp16([10, 20, 30, 40, 50, 60, 70, 80])
    b = _fp16([1, 2, 3, 4, 5, 6, 7, 8])
    np.testing.assert_array_equal(vec_execute(VecOp.SUB, a, b),
                                   _fp16([9, 18, 27, 36, 45, 54, 63, 72]))

def test_sub_self():
    a = _fp16([3, 5, 7, 9, 11, 13, 15, 17])
    np.testing.assert_array_equal(vec_execute(VecOp.SUB, a, a), _zeros())

def test_sub_negative_result():
    a = _fp16([1, 1, 1, 1, 1, 1, 1, 1])
    b = _fp16([2, 2, 2, 2, 2, 2, 2, 2])
    np.testing.assert_array_equal(vec_execute(VecOp.SUB, a, b),
                                   _fp16([-1]*8))


# === MUL ===

def test_mul_basic():
    a = _fp16([2, 3, 4, 5, 6, 7, 8, 9])
    b = _fp16([3, 3, 3, 3, 3, 3, 3, 3])
    np.testing.assert_array_equal(vec_execute(VecOp.MUL, a, b),
                                   _fp16([6, 9, 12, 15, 18, 21, 24, 27]))

def test_mul_zero():
    a = _fp16([1, 2, 3, 4, 5, 6, 7, 8])
    np.testing.assert_array_equal(vec_execute(VecOp.MUL, a, _zeros()), _zeros())

def test_mul_negative():
    a = _fp16([-1, -2, -3, -4, 1, 2, 3, 4])
    b = _fp16([2, 2, 2, 2, -2, -2, -2, -2])
    np.testing.assert_array_equal(vec_execute(VecOp.MUL, a, b),
                                   _fp16([-2, -4, -6, -8, -2, -4, -6, -8]))


# === DIV (保留，不实现) ===

def test_div_reserved():
    """VEC DIV(opcode 3)已保留, 应抛出错误"""
    a = _fp16([1, 2, 3, 4, 5, 6, 7, 8])
    b = _fp16([2, 2, 2, 2, 2, 2, 2, 2])
    with pytest.raises(ValueError, match="已保留"):
        vec_execute(3, a, b)


# === MAX/MIN ===

def test_max_basic():
    a = _fp16([1, 5, 3, 7, 2, 8, 4, 6])
    b = _fp16([4, 2, 6, 1, 8, 3, 7, 5])
    np.testing.assert_array_equal(vec_execute(VecOp.MAX, a, b),
                                   _fp16([4, 5, 6, 7, 8, 8, 7, 6]))

def test_max_same():
    a = _fp16([5]*8)
    np.testing.assert_array_equal(vec_execute(VecOp.MAX, a, a), a)

def test_max_negative():
    a = _fp16([-1, -5, -3, -7, 0, 0, 0, 0])
    b = _fp16([-2, -1, -4, -3, -1, 1, 0, 0])
    np.testing.assert_array_equal(vec_execute(VecOp.MAX, a, b),
                                   _fp16([-1, -1, -3, -3, 0, 1, 0, 0]))

def test_min_basic():
    a = _fp16([1, 5, 3, 7, 2, 8, 4, 6])
    b = _fp16([4, 2, 6, 1, 8, 3, 7, 5])
    np.testing.assert_array_equal(vec_execute(VecOp.MIN, a, b),
                                   _fp16([1, 2, 3, 1, 2, 3, 4, 5]))

def test_min_negative():
    a = _fp16([-1, -5, 0, 0, 0, 0, 0, 0])
    b = _fp16([-2, -1, 0, 0, 0, 0, 0, 0])
    np.testing.assert_array_equal(vec_execute(VecOp.MIN, a, b),
                                   _fp16([-2, -5, 0, 0, 0, 0, 0, 0]))


# === ABS ===

def test_abs_basic():
    a = _fp16([-1, 2, -3, 4, -5, 6, -7, 8])
    np.testing.assert_array_equal(vec_execute(VecOp.ABS, a, _zeros()),
                                   _fp16([1, 2, 3, 4, 5, 6, 7, 8]))

def test_abs_zero():
    np.testing.assert_array_equal(vec_execute(VecOp.ABS, _zeros(), _zeros()), _zeros())

def test_abs_positive():
    a = _fp16([1, 2, 3, 4, 5, 6, 7, 8])
    np.testing.assert_array_equal(vec_execute(VecOp.ABS, a, _zeros()), a)


# === NEG ===

def test_neg_basic():
    a = _fp16([1, -2, 3, -4, 5, -6, 7, -8])
    np.testing.assert_array_equal(vec_execute(VecOp.NEG, a, _zeros()),
                                   _fp16([-1, 2, -3, 4, -5, 6, -7, 8]))

def test_neg_zero():
    result = vec_execute(VecOp.NEG, _zeros(), _zeros())
    # -0.0 == 0.0 in float comparison
    np.testing.assert_array_equal(result, _zeros())

def test_neg_double():
    a = _fp16([1, 2, 3, 4, 5, 6, 7, 8])
    np.testing.assert_array_equal(
        vec_execute(VecOp.NEG, vec_execute(VecOp.NEG, a, _zeros()), _zeros()), a)


# === SELECT ===

def test_select_all_true():
    a = _fp16([1, 2, 3, 4, 5, 6, 7, 8])
    b = _fp16([1, 1, 1, 1, 1, 1, 1, 1])
    np.testing.assert_array_equal(vec_execute(VecOp.SELECT, a, b), a)

def test_select_all_false():
    a = _fp16([1, 2, 3, 4, 5, 6, 7, 8])
    np.testing.assert_array_equal(vec_execute(VecOp.SELECT, a, _zeros()), _zeros())

def test_select_mixed():
    a = _fp16([10, 20, 30, 40, 50, 60, 70, 80])
    b = _fp16([1, 0, 1, 0, 1, 0, 1, 0])
    np.testing.assert_array_equal(vec_execute(VecOp.SELECT, a, b),
                                   _fp16([10, 0, 30, 0, 50, 0, 70, 0]))


# === GATHER ===

def test_gather_identity():
    a = _fp16([10, 20, 30, 40, 50, 60, 70, 80])
    b = _fp16([0, 1, 2, 3, 4, 5, 6, 7])
    np.testing.assert_array_equal(vec_execute(VecOp.GATHER, a, b), a)

def test_gather_reverse():
    a = _fp16([10, 20, 30, 40, 50, 60, 70, 80])
    b = _fp16([7, 6, 5, 4, 3, 2, 1, 0])
    np.testing.assert_array_equal(vec_execute(VecOp.GATHER, a, b),
                                   _fp16([80, 70, 60, 50, 40, 30, 20, 10]))

def test_gather_broadcast():
    a = _fp16([10, 20, 30, 40, 50, 60, 70, 80])
    b = _fp16([3, 3, 3, 3, 3, 3, 3, 3])
    np.testing.assert_array_equal(vec_execute(VecOp.GATHER, a, b),
                                   _fp16([40]*8))


# === SCATTER ===

def test_scatter_identity():
    a = _fp16([10, 20, 30, 40, 50, 60, 70, 80])
    b = _fp16([0, 1, 2, 3, 4, 5, 6, 7])
    np.testing.assert_array_equal(vec_execute(VecOp.SCATTER, a, b), a)

def test_scatter_reverse():
    a = _fp16([10, 20, 30, 40, 50, 60, 70, 80])
    b = _fp16([7, 6, 5, 4, 3, 2, 1, 0])
    np.testing.assert_array_equal(vec_execute(VecOp.SCATTER, a, b),
                                   _fp16([80, 70, 60, 50, 40, 30, 20, 10]))

def test_scatter_to_zero():
    """所有值scatter到位置0, 最后写入的A[7]留存"""
    a = _fp16([10, 20, 30, 40, 50, 60, 70, 80])
    b = _fp16([0, 0, 0, 0, 0, 0, 0, 0])
    result = vec_execute(VecOp.SCATTER, a, b)
    assert result[0] == np.float16(80)  # 最后写入


# === CLAMP ===

def test_clamp_basic():
    a = _fp16([-5, -1, 0, 3, 5, 10, 15, 20])
    b = _fp16([0, 10, 0, 0, 0, 0, 0, 0])  # low=0, high=10
    np.testing.assert_array_equal(vec_execute(VecOp.CLAMP, a, b),
                                   _fp16([0, 0, 0, 3, 5, 10, 10, 10]))

def test_clamp_no_effect():
    a = _fp16([1, 2, 3, 4, 5, 6, 7, 8])
    b = _fp16([0, 10, 0, 0, 0, 0, 0, 0])
    np.testing.assert_array_equal(vec_execute(VecOp.CLAMP, a, b), a)

def test_clamp_negative_range():
    a = _fp16([-10, -5, 0, 5, 10, 0, 0, 0])
    b = _fp16([-3, 3, 0, 0, 0, 0, 0, 0])
    np.testing.assert_array_equal(vec_execute(VecOp.CLAMP, a, b),
                                   _fp16([-3, -3, 0, 3, 3, 0, 0, 0]))


# === CAST_I4_F16 ===

def test_cast_i4_f16_positive():
    # INT4值0-7存在FP16的低4位
    raw = np.array([0, 1, 2, 3, 4, 5, 6, 7], dtype=np.uint16)
    a = raw.view(np.float16)
    result = vec_execute(VecOp.CAST_I4_F16, a, _zeros())
    np.testing.assert_array_equal(result, _fp16([0, 1, 2, 3, 4, 5, 6, 7]))

def test_cast_i4_f16_negative():
    # INT4值-8~-1编码为8-15
    raw = np.array([8, 9, 10, 11, 12, 13, 14, 15], dtype=np.uint16)
    a = raw.view(np.float16)
    result = vec_execute(VecOp.CAST_I4_F16, a, _zeros())
    np.testing.assert_array_equal(result, _fp16([-8, -7, -6, -5, -4, -3, -2, -1]))

def test_cast_i4_f16_mixed():
    raw = np.array([0, 7, 8, 15, 3, 12, 1, 14], dtype=np.uint16)
    a = raw.view(np.float16)
    result = vec_execute(VecOp.CAST_I4_F16, a, _zeros())
    np.testing.assert_array_equal(result, _fp16([0, 7, -8, -1, 3, -4, 1, -2]))


# === CAST_F16_I4 ===

def test_cast_f16_i4_basic():
    a = _fp16([0, 1, -1, 7, -8, 3, -3, 5])
    result = vec_execute(VecOp.CAST_F16_I4, a, _zeros())
    np.testing.assert_array_equal(result, [0, 1, -1, 7, -8, 3, -3, 5])

def test_cast_f16_i4_clamp():
    """超出INT4范围被截断"""
    a = _fp16([10, -10, 20, -20, 100, -100, 0, 0])
    result = vec_execute(VecOp.CAST_F16_I4, a, _zeros())
    np.testing.assert_array_equal(result, [7, -8, 7, -8, 7, -8, 0, 0])

def test_cast_f16_i4_rounding():
    """FP16→INT4四舍五入"""
    a = _fp16([0.5, 1.5, 2.5, -0.5, -1.5, 3.7, -3.7, 0.1])
    result = vec_execute(VecOp.CAST_F16_I4, a, _zeros())
    # np.round使用banker's rounding
    expected = np.clip(np.round(a).astype(np.int16), -8, 7).astype(np.int8)
    np.testing.assert_array_equal(result, expected)


# === SCALE ===

def test_scale_basic():
    a = _fp16([1, 2, 3, 4, 5, 6, 7, 8])
    b = _fp16([3, 0, 0, 0, 0, 0, 0, 0])  # B[0]=3
    np.testing.assert_array_equal(vec_execute(VecOp.SCALE, a, b),
                                   _fp16([3, 6, 9, 12, 15, 18, 21, 24]))

def test_scale_zero():
    a = _fp16([1, 2, 3, 4, 5, 6, 7, 8])
    np.testing.assert_array_equal(vec_execute(VecOp.SCALE, a, _zeros()), _zeros())

def test_scale_negative():
    a = _fp16([1, 2, 3, 4, 5, 6, 7, 8])
    b = _fp16([-2, 0, 0, 0, 0, 0, 0, 0])
    np.testing.assert_array_equal(vec_execute(VecOp.SCALE, a, b),
                                   _fp16([-2, -4, -6, -8, -10, -12, -14, -16]))


def test_add_fp16_ulp_rounding():
    """FP16 ADD 舍入: 大数 + 小数的精度丢失"""
    # FP16 max normal = 65504, 加一个小数
    a = np.array([np.float16(65504)] * 8)
    b = np.array([np.float16(1.0)] * 8)
    result = vec_execute(VecOp.ADD, a, b)
    # 65504 + 1 在 FP16 中: 65504 的 ULP = 64, 所以 +1 被舍入
    for v in result:
        assert v == np.float16(65504), f"Expected 65504, got {v}"


def test_mul_fp16_subnormal():
    """FP16 MUL 次正规数行为"""
    # FP16 最小次正规数 ≈ 6e-8
    a = np.array([np.float16(6e-5)] * 8)
    b = np.array([np.float16(1e-3)] * 8)
    result = vec_execute(VecOp.MUL, a, b)
    ref = (a.astype(np.float32) * b.astype(np.float32)).astype(np.float16)
    np.testing.assert_array_equal(result, ref)


def test_scale_fp16_inf_handling():
    """FP16 SCALE 溢出产生 inf or saturated ±65504"""
    a = np.array([np.float16(65504)] * 8)
    b = np.array([np.float16(2.0)] * 8)  # b[0] 用于 SCALE 广播
    result = vec_execute(VecOp.SCALE, a, b)
    # 65504 * 2 > 65504 → inf or saturated to 65504
    for v in result:
        assert np.isinf(v) or abs(float(v)) >= 65504, f"Expected inf or >=65504, got {v}"


def test_lane_mask_8bit():
    """Test full 8-bit lane mask including upper 4 lanes"""
    a = np.ones(8, dtype=np.float16)
    b = np.ones(8, dtype=np.float16) * 2
    # mask = 0xF0: only lanes 4-7 active
    result = vec_execute(VecOp.ADD, a, b, lane_mask=0xF0)
    expected = np.array([0, 0, 0, 0, 3, 3, 3, 3], dtype=np.float16)
    np.testing.assert_array_equal(result, expected)


# === T04: Inf传播 ===

def test_vec_inf_propagation():
    """T04: ADD/MUL中Inf的传播行为"""
    inf = np.float16('inf')
    ninf = np.float16('-inf')

    # ADD: x + inf = inf
    a = _fp16([1, 2, 3, 4, 5, 6, 7, 8])
    b = np.full(8, inf, dtype=np.float16)
    result = vec_execute(VecOp.ADD, a, b)
    for v in result:
        assert np.isinf(v) and v > 0, f"期望+inf, 实际 {v}"

    # ADD: inf + (-inf) = NaN
    a = np.full(8, inf, dtype=np.float16)
    b = np.full(8, ninf, dtype=np.float16)
    result = vec_execute(VecOp.ADD, a, b)
    for v in result:
        assert np.isnan(v), f"inf+(-inf)应为NaN, 实际 {v}"

    # MUL: x * inf = inf (x>0)
    a = _fp16([1, 2, 3, 4, 5, 6, 7, 8])
    b = np.full(8, inf, dtype=np.float16)
    result = vec_execute(VecOp.MUL, a, b)
    for v in result:
        assert np.isinf(v) and v > 0, f"正数*inf应为+inf, 实际 {v}"

    # MUL: 0 * inf = NaN
    a = _zeros()
    b = np.full(8, inf, dtype=np.float16)
    result = vec_execute(VecOp.MUL, a, b)
    for v in result:
        assert np.isnan(v), f"0*inf应为NaN, 实际 {v}"


# === T05: denormal精度 ===

def test_vec_denormal_precision():
    """T05: denormal最小正数运算, 验证FP16次正规数处理"""
    # FP16 最小次正规数 = 2^-24 ≈ 5.96e-8
    tiny = np.float16(6e-8)
    a = np.full(8, tiny, dtype=np.float16)
    b = np.full(8, tiny, dtype=np.float16)

    # ADD: tiny + tiny = 2*tiny
    result = vec_execute(VecOp.ADD, a, b)
    expected = np.float16(float(tiny) * 2)
    for i in range(8):
        assert result[i] == expected, f"lane {i}: {result[i]} != {expected}"

    # MUL: tiny * 1.0 = tiny (保持)
    ones = np.ones(8, dtype=np.float16)
    result = vec_execute(VecOp.MUL, a, ones)
    for i in range(8):
        assert result[i] == tiny, f"lane {i}: {result[i]} != {tiny}"

    # SUB: tiny - tiny = 0
    result = vec_execute(VecOp.SUB, a, a)
    np.testing.assert_array_equal(result, _zeros())


# === T11: LUT reciprocal超范围clamp ===

def test_vec_div_by_zero_via_lut():
    """T11: LUT reciprocal超范围输入的clamp行为, reciprocal是log10域"""
    from sim.lut import LutUnit, make_reciprocal_table

    lut = LutUnit()
    table, log_min, log_max = make_reciprocal_table()
    lut.load_table(table, log_min, log_max)

    # 超范围: log10(0.0001) = -4, 超出[-3, 3]范围, 应被clamp到边界
    # log_min=-3 对应 x=0.001, 1/0.001 = 1000
    extreme_low = np.array([np.float16(-10.0)], dtype=np.float16)
    result = lut.lookup(extreme_low)
    # clamp到range_min, 得到table[0]的值 ≈ 1/0.001 = 1000
    assert np.isfinite(result[0]), f"超范围输入应返回有限值, 实际 {result[0]}"

    # 超范围高值: log10(10000) = 4, 超出上界
    extreme_high = np.array([np.float16(10.0)], dtype=np.float16)
    result = lut.lookup(extreme_high)
    assert np.isfinite(result[0]), f"超范围输入应返回有限值, 实际 {result[0]}"

    # 正常范围内: log10(1)=0, 期望 1/1 ≈ 1.0
    normal = np.array([np.float16(0.0)], dtype=np.float16)
    result = lut.lookup(normal)
    np.testing.assert_allclose(float(result[0]), 1.0, rtol=0.1)


# === T83(T78): 全操作码随机50轮 ===

def test_vec_all_opcodes_random_50rounds():
    """T83: 全部有效VEC操作码随机数据50轮验证"""
    rng = np.random.default_rng(2026)

    # 可以无条件测试的操作码 (排除DIV=3, CAST特殊处理)
    simple_ops = [VecOp.ADD, VecOp.SUB, VecOp.MUL, VecOp.MAX, VecOp.MIN,
                  VecOp.ABS, VecOp.NEG, VecOp.SCALE]

    for _ in range(50):
        a = (rng.standard_normal(8) * 5).astype(np.float16)
        b = (rng.standard_normal(8) * 5).astype(np.float16)

        for op in simple_ops:
            result = vec_execute(op, a, b)
            assert result.shape == (8,), f"op={op.name}: 输出shape错误"
            assert result.dtype == np.float16, f"op={op.name}: 输出dtype错误"

            # 逐操作码验证
            if op == VecOp.ADD:
                np.testing.assert_array_equal(result, (a + b).astype(np.float16))
            elif op == VecOp.SUB:
                np.testing.assert_array_equal(result, (a - b).astype(np.float16))
            elif op == VecOp.MUL:
                np.testing.assert_array_equal(result, (a * b).astype(np.float16))
            elif op == VecOp.MAX:
                np.testing.assert_array_equal(result, np.maximum(a, b))
            elif op == VecOp.MIN:
                np.testing.assert_array_equal(result, np.minimum(a, b))
            elif op == VecOp.ABS:
                np.testing.assert_array_equal(result, np.abs(a).astype(np.float16))
            elif op == VecOp.NEG:
                np.testing.assert_array_equal(result, (-a).astype(np.float16))
            elif op == VecOp.SCALE:
                np.testing.assert_array_equal(result, (a * b[0]).astype(np.float16))

    # SELECT 测试
    for _ in range(50):
        a = (rng.standard_normal(8) * 5).astype(np.float16)
        mask = (rng.integers(0, 2, size=8)).astype(np.float16)
        result = vec_execute(VecOp.SELECT, a, mask)
        expected = np.where(mask != 0, a, np.float16(0))
        np.testing.assert_array_equal(result, expected.astype(np.float16))
