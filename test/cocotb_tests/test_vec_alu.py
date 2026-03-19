"""VecAlu RTL cocotb 验证测试

RTL 端口 (来自 VecAlu.v, SpinalHDL 生成, 纯组合逻辑):
  输入:
    io_start      [0]        触发
    io_opcode     [3:0]      操作码
    io_lane_mask  [7:0]      lane 掩码
    io_a_data     [127:0]    8 x FP16 输入A
    io_b_data     [127:0]    8 x FP16 输入B
  输出:
    io_done       [0]        完成 (= start, 纯组合)
    io_result     [127:0]    8 x FP16 结果

操作码:
  0=ADD, 1=SUB, 2=MUL, 4=MAX, 5=MIN, 6=ABS, 7=NEG
  8=SELECT, 9=GATHER, 10=SCATTER, 11=CLAMP
  12=CAST_I4_F16, 13=CAST_F16_I4, 14=SCALE
"""
import os
import sys
import struct
import numpy as np
import cocotb
from cocotb.triggers import Timer

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))
from sim.vec import vec_execute, VecOp


# ---------------------------------------------------------------------------
# 工具函数
# ---------------------------------------------------------------------------

def fp16_to_bits(f) -> int:
    return struct.unpack('H', struct.pack('e', float(f)))[0]


def bits_to_fp16(b: int) -> float:
    return struct.unpack('e', struct.pack('H', b & 0xFFFF))[0]


def pack_vec(arr) -> int:
    """numpy float16 array -> 128-bit integer (小端)"""
    data = np.asarray(arr, dtype=np.float16)
    if len(data) < 8:
        data = np.concatenate([data, np.zeros(8 - len(data), dtype=np.float16)])
    return int.from_bytes(data[:8].tobytes(), 'little')


def unpack_vec(val, n=8):
    """128-bit integer -> numpy float16 array (小端)"""
    raw = int(val).to_bytes(16, 'little')
    return np.frombuffer(raw, dtype=np.float16)[:n].copy()


async def run_vec_op(dut, opcode, a, b, lane_mask=0xFF):
    """执行一次向量操作并返回结果"""
    dut.io_opcode.value = int(opcode)
    dut.io_lane_mask.value = int(lane_mask)
    dut.io_a_data.value = pack_vec(a)
    dut.io_b_data.value = pack_vec(b)
    dut.io_start.value = 1
    await Timer(1, unit="ns")
    return unpack_vec(dut.io_result.value.to_unsigned())


def assert_fp16_close(result, expected, op_name, atol=0.01):
    """比较 FP16 数组, 允许微小误差"""
    result = np.asarray(result, dtype=np.float16)
    expected = np.asarray(expected, dtype=np.float16)
    for i in range(len(result)):
        r = float(result[i])
        e = float(expected[i])
        if np.isnan(e):
            assert np.isnan(r), (
                f"{op_name} lane {i}: expected NaN, got {r}")
            continue
        if np.isinf(e):
            assert np.isinf(r) and np.sign(r) == np.sign(e), (
                f"{op_name} lane {i}: expected {e}, got {r}")
            continue
        assert abs(r - e) <= atol or (e != 0 and abs(r - e) / abs(e) < 0.01), (
            f"{op_name} lane {i}: expected {e}, got {r}, diff={abs(r-e)}")


# ---------------------------------------------------------------------------
# 测试: NEG
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_neg(dut):
    a = np.array([1.0, -2.0, 3.0, 0.0, -1.5, 0.5, -0.5, 100.0], dtype=np.float16)
    b = np.zeros(8, dtype=np.float16)
    result = await run_vec_op(dut, VecOp.NEG, a, b)
    expected = vec_execute(VecOp.NEG, a, b)
    np.testing.assert_array_equal(result, expected)
    dut._log.info("test_neg PASSED")


@cocotb.test()
async def test_neg_special(dut):
    """NEG 特殊值: inf, -inf, -0"""
    a = np.array([np.inf, -np.inf, 0.0, -0.0, 1.0, -1.0, 0.5, -0.5], dtype=np.float16)
    b = np.zeros(8, dtype=np.float16)
    result = await run_vec_op(dut, VecOp.NEG, a, b)
    expected = vec_execute(VecOp.NEG, a, b)
    # -0 和 +0 在 numpy 中的行为
    for i in range(8):
        r_bits = fp16_to_bits(result[i])
        e_bits = fp16_to_bits(expected[i])
        assert r_bits == e_bits, (
            f"NEG lane {i}: result=0x{r_bits:04X}, expected=0x{e_bits:04X}")
    dut._log.info("test_neg_special PASSED")


# ---------------------------------------------------------------------------
# 测试: ABS
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_abs(dut):
    a = np.array([-1.0, 2.0, -3.0, 0.0, -0.5, 0.5, -100.0, 1.0], dtype=np.float16)
    b = np.zeros(8, dtype=np.float16)
    result = await run_vec_op(dut, VecOp.ABS, a, b)
    expected = vec_execute(VecOp.ABS, a, b)
    np.testing.assert_array_equal(result, expected)
    dut._log.info("test_abs PASSED")


# ---------------------------------------------------------------------------
# 测试: MAX
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_max(dut):
    a = np.array([1.0, -2.0, 3.0, -4.0, 5.0, -6.0, 7.0, -8.0], dtype=np.float16)
    b = np.array([-1.0, 2.0, -3.0, 4.0, -5.0, 6.0, -7.0, 8.0], dtype=np.float16)
    result = await run_vec_op(dut, VecOp.MAX, a, b)
    expected = vec_execute(VecOp.MAX, a, b)
    np.testing.assert_array_equal(result, expected)
    dut._log.info("test_max PASSED")


@cocotb.test()
async def test_max_equal(dut):
    """MAX: 两个相等的值"""
    a = np.array([3.0, 3.0, 3.0, 3.0, 3.0, 3.0, 3.0, 3.0], dtype=np.float16)
    b = np.array([3.0, 3.0, 3.0, 3.0, 3.0, 3.0, 3.0, 3.0], dtype=np.float16)
    result = await run_vec_op(dut, VecOp.MAX, a, b)
    expected = vec_execute(VecOp.MAX, a, b)
    np.testing.assert_array_equal(result, expected)
    dut._log.info("test_max_equal PASSED")


# ---------------------------------------------------------------------------
# 测试: MIN
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_min(dut):
    a = np.array([1.0, -2.0, 3.0, -4.0, 5.0, -6.0, 7.0, -8.0], dtype=np.float16)
    b = np.array([-1.0, 2.0, -3.0, 4.0, -5.0, 6.0, -7.0, 8.0], dtype=np.float16)
    result = await run_vec_op(dut, VecOp.MIN, a, b)
    expected = vec_execute(VecOp.MIN, a, b)
    np.testing.assert_array_equal(result, expected)
    dut._log.info("test_min PASSED")


# ---------------------------------------------------------------------------
# 测试: SELECT
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_select(dut):
    a = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float16)
    b = np.array([1.0, 0.0, 1.0, 0.0, 1.0, 0.0, 1.0, 0.0], dtype=np.float16)
    result = await run_vec_op(dut, VecOp.SELECT, a, b)
    expected = vec_execute(VecOp.SELECT, a, b)
    np.testing.assert_array_equal(result, expected)
    dut._log.info("test_select PASSED")


@cocotb.test()
async def test_select_all_zero_mask(dut):
    """SELECT: b 全为 0, 结果应全为 0"""
    a = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float16)
    b = np.zeros(8, dtype=np.float16)
    result = await run_vec_op(dut, VecOp.SELECT, a, b)
    expected = vec_execute(VecOp.SELECT, a, b)
    np.testing.assert_array_equal(result, expected)
    dut._log.info("test_select_all_zero_mask PASSED")


# ---------------------------------------------------------------------------
# 测试: GATHER
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_gather(dut):
    a = np.array([10, 20, 30, 40, 50, 60, 70, 80], dtype=np.float16)
    # 索引用整数表示为 FP16
    idx = np.array([3, 1, 4, 0, 7, 2, 5, 6], dtype=np.float16)
    result = await run_vec_op(dut, VecOp.GATHER, a, idx)
    expected = vec_execute(VecOp.GATHER, a, idx)
    np.testing.assert_array_equal(result, expected)
    dut._log.info("test_gather PASSED")


@cocotb.test()
async def test_gather_identity(dut):
    """GATHER: 索引 0,1,2,...,7 应该是恒等变换"""
    a = np.array([10, 20, 30, 40, 50, 60, 70, 80], dtype=np.float16)
    idx = np.array([0, 1, 2, 3, 4, 5, 6, 7], dtype=np.float16)
    result = await run_vec_op(dut, VecOp.GATHER, a, idx)
    expected = vec_execute(VecOp.GATHER, a, idx)
    np.testing.assert_array_equal(result, expected)
    dut._log.info("test_gather_identity PASSED")


# ---------------------------------------------------------------------------
# 测试: SCATTER
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_scatter(dut):
    a = np.array([10, 20, 30, 40, 50, 60, 70, 80], dtype=np.float16)
    idx = np.array([3, 1, 4, 0, 7, 2, 5, 6], dtype=np.float16)
    result = await run_vec_op(dut, VecOp.SCATTER, a, idx)
    expected = vec_execute(VecOp.SCATTER, a, idx)
    np.testing.assert_array_equal(result, expected)
    dut._log.info("test_scatter PASSED")


@cocotb.test()
async def test_scatter_identity(dut):
    """SCATTER: 索引 0,1,...,7 应该是恒等变换"""
    a = np.array([10, 20, 30, 40, 50, 60, 70, 80], dtype=np.float16)
    idx = np.array([0, 1, 2, 3, 4, 5, 6, 7], dtype=np.float16)
    result = await run_vec_op(dut, VecOp.SCATTER, a, idx)
    expected = vec_execute(VecOp.SCATTER, a, idx)
    np.testing.assert_array_equal(result, expected)
    dut._log.info("test_scatter_identity PASSED")


# ---------------------------------------------------------------------------
# 测试: MUL
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_mul_basic(dut):
    a = np.array([1.0, 2.0, 3.0, 4.0, 0.5, -1.0, -2.0, 0.0], dtype=np.float16)
    b = np.array([2.0, 3.0, 0.5, 0.25, 4.0, -2.0, 3.0, 5.0], dtype=np.float16)
    result = await run_vec_op(dut, VecOp.MUL, a, b)
    expected = vec_execute(VecOp.MUL, a, b)
    assert_fp16_close(result, expected, "MUL_basic")
    dut._log.info("test_mul_basic PASSED")


@cocotb.test()
async def test_mul_powers_of_two(dut):
    """MUL: 2 的幂次乘法应该精确"""
    a = np.array([1.0, 2.0, 4.0, 8.0, 0.5, 0.25, 0.125, 16.0], dtype=np.float16)
    b = np.array([2.0, 2.0, 2.0, 2.0, 2.0, 2.0, 2.0, 0.5], dtype=np.float16)
    result = await run_vec_op(dut, VecOp.MUL, a, b)
    expected = vec_execute(VecOp.MUL, a, b)
    np.testing.assert_array_equal(result, expected)
    dut._log.info("test_mul_powers_of_two PASSED")


@cocotb.test()
async def test_mul_negative(dut):
    """MUL: 负数乘法"""
    a = np.array([-1.0, -2.0, 3.0, -4.0, 5.0, -6.0, -7.0, 8.0], dtype=np.float16)
    b = np.array([1.0, -2.0, -3.0, -4.0, 5.0, 6.0, -7.0, -8.0], dtype=np.float16)
    result = await run_vec_op(dut, VecOp.MUL, a, b)
    expected = vec_execute(VecOp.MUL, a, b)
    assert_fp16_close(result, expected, "MUL_negative")
    dut._log.info("test_mul_negative PASSED")


# ---------------------------------------------------------------------------
# 测试: ADD
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_add_basic(dut):
    a = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float16)
    b = np.array([0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5], dtype=np.float16)
    result = await run_vec_op(dut, VecOp.ADD, a, b)
    expected = vec_execute(VecOp.ADD, a, b)
    assert_fp16_close(result, expected, "ADD_basic")
    dut._log.info("test_add_basic PASSED")


@cocotb.test()
async def test_add_negative(dut):
    """ADD: 负数加法"""
    a = np.array([-1.0, -2.0, 3.0, -4.0, 5.0, -6.0, 7.0, -8.0], dtype=np.float16)
    b = np.array([1.0, 2.0, -3.0, 4.0, -5.0, 6.0, -7.0, 8.0], dtype=np.float16)
    result = await run_vec_op(dut, VecOp.ADD, a, b)
    expected = vec_execute(VecOp.ADD, a, b)
    assert_fp16_close(result, expected, "ADD_negative")
    dut._log.info("test_add_negative PASSED")


@cocotb.test()
async def test_add_same_sign(dut):
    """ADD: 同符号加法"""
    a = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float16)
    b = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float16)
    result = await run_vec_op(dut, VecOp.ADD, a, b)
    expected = vec_execute(VecOp.ADD, a, b)
    assert_fp16_close(result, expected, "ADD_same_sign")
    dut._log.info("test_add_same_sign PASSED")


@cocotb.test()
async def test_add_cancel(dut):
    """ADD: 相互抵消 (a + (-a) = 0)"""
    a = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float16)
    b = np.array([-1.0, -2.0, -3.0, -4.0, -5.0, -6.0, -7.0, -8.0], dtype=np.float16)
    result = await run_vec_op(dut, VecOp.ADD, a, b)
    expected = vec_execute(VecOp.ADD, a, b)
    assert_fp16_close(result, expected, "ADD_cancel")
    dut._log.info("test_add_cancel PASSED")


# ---------------------------------------------------------------------------
# 测试: SUB
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_sub_basic(dut):
    a = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float16)
    b = np.array([0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5], dtype=np.float16)
    result = await run_vec_op(dut, VecOp.SUB, a, b)
    expected = vec_execute(VecOp.SUB, a, b)
    assert_fp16_close(result, expected, "SUB_basic")
    dut._log.info("test_sub_basic PASSED")


@cocotb.test()
async def test_sub_self(dut):
    """SUB: a - a = 0"""
    a = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float16)
    result = await run_vec_op(dut, VecOp.SUB, a, a)
    expected = vec_execute(VecOp.SUB, a, a)
    assert_fp16_close(result, expected, "SUB_self")
    dut._log.info("test_sub_self PASSED")


# ---------------------------------------------------------------------------
# 测试: SCALE
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_scale(dut):
    a = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float16)
    b = np.array([0.5, 0, 0, 0, 0, 0, 0, 0], dtype=np.float16)
    result = await run_vec_op(dut, VecOp.SCALE, a, b)
    expected = vec_execute(VecOp.SCALE, a, b)
    assert_fp16_close(result, expected, "SCALE")
    dut._log.info("test_scale PASSED")


@cocotb.test()
async def test_scale_by_two(dut):
    """SCALE: 所有元素乘以 2"""
    a = np.array([1.0, 2.0, 3.0, 4.0, 0.5, 0.25, -1.0, -2.0], dtype=np.float16)
    b = np.array([2.0, 0, 0, 0, 0, 0, 0, 0], dtype=np.float16)
    result = await run_vec_op(dut, VecOp.SCALE, a, b)
    expected = vec_execute(VecOp.SCALE, a, b)
    np.testing.assert_array_equal(result, expected)
    dut._log.info("test_scale_by_two PASSED")


# ---------------------------------------------------------------------------
# 测试: CLAMP
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_clamp(dut):
    a = np.array([-5.0, -1.0, 0.0, 1.0, 3.0, 5.0, 10.0, -10.0], dtype=np.float16)
    b = np.array([-2.0, 4.0, 0, 0, 0, 0, 0, 0], dtype=np.float16)  # low=-2, high=4
    result = await run_vec_op(dut, VecOp.CLAMP, a, b)
    expected = vec_execute(VecOp.CLAMP, a, b)
    np.testing.assert_array_equal(result, expected)
    dut._log.info("test_clamp PASSED")


@cocotb.test()
async def test_clamp_all_in_range(dut):
    """CLAMP: 所有值在范围内, 不变"""
    a = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float16)
    b = np.array([0.0, 10.0, 0, 0, 0, 0, 0, 0], dtype=np.float16)
    result = await run_vec_op(dut, VecOp.CLAMP, a, b)
    expected = vec_execute(VecOp.CLAMP, a, b)
    np.testing.assert_array_equal(result, expected)
    dut._log.info("test_clamp_all_in_range PASSED")


# ---------------------------------------------------------------------------
# 测试: CAST_I4_F16
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_cast_i4_f16(dut):
    """CAST_I4_F16: INT4 (-8~7) -> FP16"""
    # 构造 a 使得低 4 位代表 INT4 值
    # INT4 值: 0, 1, 2, 3, 4, 5, 6, 7
    vals = [0, 1, 2, 3, 4, 5, 6, 7]
    a = np.array(vals, dtype=np.float16)
    b = np.zeros(8, dtype=np.float16)
    result = await run_vec_op(dut, VecOp.CAST_I4_F16, a, b)
    expected = vec_execute(VecOp.CAST_I4_F16, a, b)
    np.testing.assert_array_equal(result, expected)
    dut._log.info("test_cast_i4_f16 PASSED")


@cocotb.test()
async def test_cast_i4_f16_negative(dut):
    """CAST_I4_F16: 负数 INT4"""
    # INT4 负数的 bit pattern:
    # -1 -> 0xF (15), -2 -> 0xE (14), ..., -8 -> 0x8 (8)
    # 作为 FP16 的低 4 位: 需要构造 FP16 使低 4 位是这些值
    # 简单方式: 直接用整数构造
    # 8 = 0x4800, 低4位 = 0 (不对)
    # 用 fp16 bit pattern 来构造
    # 让我们直接用 Python 仿真器验证小正整数
    # 对于负数 INT4: raw4 = {8,9,10,11,12,13,14,15} -> signed = {-8,-7,-6,-5,-4,-3,-2,-1}
    # 需要构造 FP16 其低4位分别是这些值

    # 简单方法: 用 uint16 构造，低 4 位设置为 8~15
    a_bits = np.array([8, 9, 10, 11, 12, 13, 14, 15], dtype=np.uint16)
    a = a_bits.view(np.float16)
    b = np.zeros(8, dtype=np.float16)
    result = await run_vec_op(dut, VecOp.CAST_I4_F16, a, b)
    expected = vec_execute(VecOp.CAST_I4_F16, a, b)
    np.testing.assert_array_equal(result, expected)
    dut._log.info("test_cast_i4_f16_negative PASSED")


# ---------------------------------------------------------------------------
# 测试: CAST_F16_I4
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_cast_f16_i4(dut):
    """CAST_F16_I4: FP16 -> INT4 (-8~7)"""
    a = np.array([0.0, 1.0, 2.0, 3.0, -1.0, -2.0, 7.0, -8.0], dtype=np.float16)
    b = np.zeros(8, dtype=np.float16)
    result = await run_vec_op(dut, VecOp.CAST_F16_I4, a, b)
    expected = vec_execute(VecOp.CAST_F16_I4, a, b)
    # expected 是 int8, result 是 FP16 bit pattern 的 int16
    # 需要将 result 的 bit pattern 解释为有符号整数
    result_raw = dut.io_result.value.to_unsigned()
    result_bytes = result_raw.to_bytes(16, 'little')
    # 每个 lane 是 16-bit, 取低 8 位作为有符号 int8
    for i in range(8):
        lo = result_bytes[i * 2]
        hi = result_bytes[i * 2 + 1]
        val16 = lo | (hi << 8)
        # 解释为有符号 16-bit
        if val16 >= 0x8000:
            val16 -= 0x10000
        exp_val = int(expected[i])
        assert val16 == exp_val, (
            f"CAST_F16_I4 lane {i}: got {val16}, expected {exp_val}")
    dut._log.info("test_cast_f16_i4 PASSED")


@cocotb.test()
async def test_cast_f16_i4_clamp(dut):
    """CAST_F16_I4: 超出范围的值应被截断到 -8~7"""
    a = np.array([100.0, -100.0, 7.6, -8.6, 3.5, -3.5, 0.4, -0.4], dtype=np.float16)
    b = np.zeros(8, dtype=np.float16)
    result_raw = (await run_vec_op(dut, VecOp.CAST_F16_I4, a, b))
    expected = vec_execute(VecOp.CAST_F16_I4, a, b)
    raw_int = dut.io_result.value.to_unsigned()
    raw_bytes = raw_int.to_bytes(16, 'little')
    for i in range(8):
        lo = raw_bytes[i * 2]
        hi = raw_bytes[i * 2 + 1]
        val16 = lo | (hi << 8)
        if val16 >= 0x8000:
            val16 -= 0x10000
        exp_val = int(expected[i])
        assert val16 == exp_val, (
            f"CAST_F16_I4_clamp lane {i}: got {val16}, expected {exp_val}")
    dut._log.info("test_cast_f16_i4_clamp PASSED")


# ---------------------------------------------------------------------------
# 测试: lane_mask
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_lane_mask(dut):
    """lane_mask: 被禁用的 lane 应输出 0"""
    a = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float16)
    b = np.zeros(8, dtype=np.float16)
    # mask = 0b10101010: 只有 lane 1,3,5,7 活跃
    result = await run_vec_op(dut, VecOp.NEG, a, b, lane_mask=0b10101010)
    # 偶数 lane 应为 0, 奇数 lane 应为 -a
    for i in range(8):
        if i % 2 == 0:
            assert result[i] == 0.0, f"lane {i} should be 0, got {result[i]}"
        else:
            assert result[i] == -a[i], f"lane {i} should be {-a[i]}, got {result[i]}"
    dut._log.info("test_lane_mask PASSED")


# ---------------------------------------------------------------------------
# 测试: done 信号
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_done_signal(dut):
    """done 应等于 start"""
    dut.io_start.value = 0
    dut.io_opcode.value = 0
    dut.io_lane_mask.value = 0xFF
    dut.io_a_data.value = 0
    dut.io_b_data.value = 0
    await Timer(1, unit="ns")
    assert dut.io_done.value == 0, "done should be 0 when start is 0"

    dut.io_start.value = 1
    await Timer(1, unit="ns")
    assert dut.io_done.value == 1, "done should be 1 when start is 1"
    dut._log.info("test_done_signal PASSED")


# ---------------------------------------------------------------------------
# 测试: 随机对比 Python 仿真器
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_vs_python_sim_bitwise(dut):
    """随机数据 bit-exact 对比 (NEG, ABS, MAX, MIN, SELECT)"""
    rng = np.random.default_rng(42)

    for trial in range(20):
        a = rng.uniform(-10.0, 10.0, size=8).astype(np.float16)
        b = rng.uniform(-10.0, 10.0, size=8).astype(np.float16)

        for op in [VecOp.NEG, VecOp.ABS, VecOp.MAX, VecOp.MIN]:
            result = await run_vec_op(dut, op, a, b)
            expected = vec_execute(op, a, b)
            np.testing.assert_array_equal(result, expected,
                err_msg=f"trial={trial} op={op.name}")

    dut._log.info("test_vs_python_sim_bitwise PASSED (20 trials x 4 ops)")


@cocotb.test()
async def test_vs_python_sim_arith(dut):
    """随机数据 对比 ADD/SUB/MUL (允许微小误差)"""
    rng = np.random.default_rng(123)

    for trial in range(20):
        a = rng.uniform(-5.0, 5.0, size=8).astype(np.float16)
        b = rng.uniform(-5.0, 5.0, size=8).astype(np.float16)

        for op in [VecOp.ADD, VecOp.SUB, VecOp.MUL]:
            result = await run_vec_op(dut, op, a, b)
            expected = vec_execute(op, a, b)
            assert_fp16_close(result, expected,
                f"trial={trial} {op.name}", atol=np.float16(0.02))

    dut._log.info("test_vs_python_sim_arith PASSED (20 trials x 3 ops)")
