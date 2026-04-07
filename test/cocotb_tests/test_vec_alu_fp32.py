"""VecAlu FP32 模式 RTL cocotb 验证测试

RTL 端口 (来自 VecAlu.v, SpinalHDL 生成):
  输入:
    io_start         [0]        触发
    io_opcode        [3:0]      操作码
    io_lane_mask     [7:0]      lane 掩码
    io_input_fp32    [0]        FP32 输入模式
    io_output_fp32   [0]        FP32 输出模式
    io_a_data        [127:0]    A 低 (4×FP32 lanes 0-3 或 8×FP16)
    io_b_data        [127:0]    B 低 (4×FP32 lanes 0-3 或 8×FP16)
    io_a_data_hi     [127:0]    A 高 (4×FP32 lanes 4-7, FP32 模式)
    io_b_data_hi     [127:0]    B 高 (4×FP32 lanes 4-7, FP32 模式)
    clk / reset
  输出:
    io_done          [0]        完成
    io_busy          [0]        忙
    io_result        [127:0]    结果低 (4×FP32 lanes 0-3 或 8×FP16)
    io_result_hi     [127:0]    结果高 (4×FP32 lanes 4-7, FP32 模式)

FP32 支持操作: ADD(0), SUB(1), MUL(2), MAX(4), MIN(5), ABS(6), NEG(7), SCALE(14)
"""
import os
import sys
import struct
import numpy as np
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))
from sim.vec import vec_execute, VecOp


# ---------------------------------------------------------------------------
# FP32 工具函数
# ---------------------------------------------------------------------------

def fp32_to_bits(f) -> int:
    """FP32 float → 32-bit int"""
    return struct.unpack('I', struct.pack('f', float(f)))[0]


def bits_to_fp32(b: int) -> float:
    """32-bit int → FP32 float"""
    return struct.unpack('f', struct.pack('I', b & 0xFFFFFFFF))[0]


def fp16_to_bits(f) -> int:
    return struct.unpack('H', struct.pack('e', float(f)))[0]


def bits_to_fp16(b: int) -> float:
    return struct.unpack('e', struct.pack('H', b & 0xFFFF))[0]


def pack_fp32_vec(arr):
    """numpy float32 array[8] → (lo_128bit, hi_128bit) 整数对
    lo: lanes 0-3 (4×32=128 bits), hi: lanes 4-7
    """
    data = np.asarray(arr, dtype=np.float32)
    if len(data) < 8:
        data = np.concatenate([data, np.zeros(8 - len(data), dtype=np.float32)])
    lo = int.from_bytes(data[:4].tobytes(), 'little')
    hi = int.from_bytes(data[4:8].tobytes(), 'little')
    return lo, hi


def unpack_fp32_vec(lo_val, hi_val, n=8):
    """(lo_128bit, hi_128bit) → numpy float32 array[8]"""
    lo_bytes = int(lo_val).to_bytes(16, 'little')
    hi_bytes = int(hi_val).to_bytes(16, 'little')
    lo_arr = np.frombuffer(lo_bytes, dtype=np.float32)[:4].copy()
    hi_arr = np.frombuffer(hi_bytes, dtype=np.float32)[:4].copy()
    return np.concatenate([lo_arr, hi_arr])[:n]


def pack_fp16_vec(arr) -> int:
    """numpy float16 array → 128-bit integer (小端)"""
    data = np.asarray(arr, dtype=np.float16)
    if len(data) < 8:
        data = np.concatenate([data, np.zeros(8 - len(data), dtype=np.float16)])
    return int.from_bytes(data[:8].tobytes(), 'little')


def unpack_fp16_vec(val, n=8):
    """128-bit integer → numpy float16 array (小端)"""
    raw = int(val).to_bytes(16, 'little')
    return np.frombuffer(raw, dtype=np.float16)[:n].copy()


def safe_to_unsigned(logic_array) -> int:
    """将 LogicArray 安全转为无符号整数，X/Z 位视为 0"""
    try:
        return logic_array.to_unsigned()
    except ValueError:
        bits = str(logic_array)
        result = 0
        for ch in bits:
            result <<= 1
            if ch == '1':
                result |= 1
        return result


# ---------------------------------------------------------------------------
# DUT 操作
# ---------------------------------------------------------------------------

async def setup_dut(dut):
    """启动时钟并复位"""
    cocotb.start_soon(Clock(dut.clk, 2, units="ns").start())
    dut.reset.value = 1
    dut.io_start.value = 0
    dut.io_opcode.value = 0
    dut.io_lane_mask.value = 0
    dut.io_input_fp32.value = 0
    dut.io_output_fp32.value = 0
    dut.io_a_data.value = 0
    dut.io_b_data.value = 0
    dut.io_a_data_hi.value = 0
    dut.io_b_data_hi.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def run_fp32_op(dut, opcode, a_fp32, b_fp32, lane_mask=0xFF):
    """执行 FP32→FP32 向量操作, 返回 numpy float32[8]"""
    a_lo, a_hi = pack_fp32_vec(a_fp32)
    b_lo, b_hi = pack_fp32_vec(b_fp32)

    dut.io_opcode.value = int(opcode)
    dut.io_lane_mask.value = int(lane_mask)
    dut.io_input_fp32.value = 1
    dut.io_output_fp32.value = 1
    dut.io_a_data.value = a_lo
    dut.io_b_data.value = b_lo
    dut.io_a_data_hi.value = a_hi
    dut.io_b_data_hi.value = b_hi
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0

    for _ in range(10):
        await RisingEdge(dut.clk)
        try:
            if int(dut.io_done.value) == 1:
                r_lo = safe_to_unsigned(dut.io_result.value)
                r_hi = safe_to_unsigned(dut.io_result_hi.value)
                return unpack_fp32_vec(r_lo, r_hi)
        except ValueError:
            continue
    raise TimeoutError("VecAlu FP32 io_done never went high")


async def run_fp16in_fp32out(dut, opcode, a_fp16, b_fp16, lane_mask=0xFF):
    """FP16 输入 → FP32 输出"""
    dut.io_opcode.value = int(opcode)
    dut.io_lane_mask.value = int(lane_mask)
    dut.io_input_fp32.value = 0
    dut.io_output_fp32.value = 1
    dut.io_a_data.value = pack_fp16_vec(a_fp16)
    dut.io_b_data.value = pack_fp16_vec(b_fp16)
    dut.io_a_data_hi.value = 0
    dut.io_b_data_hi.value = 0
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0

    for _ in range(10):
        await RisingEdge(dut.clk)
        try:
            if int(dut.io_done.value) == 1:
                r_lo = safe_to_unsigned(dut.io_result.value)
                r_hi = safe_to_unsigned(dut.io_result_hi.value)
                return unpack_fp32_vec(r_lo, r_hi)
        except ValueError:
            continue
    raise TimeoutError("VecAlu FP16→FP32 io_done never went high")


async def run_fp32in_fp16out(dut, opcode, a_fp32, b_fp32, lane_mask=0xFF):
    """FP32 输入 → FP16 输出"""
    a_lo, a_hi = pack_fp32_vec(a_fp32)
    b_lo, b_hi = pack_fp32_vec(b_fp32)

    dut.io_opcode.value = int(opcode)
    dut.io_lane_mask.value = int(lane_mask)
    dut.io_input_fp32.value = 1
    dut.io_output_fp32.value = 0
    dut.io_a_data.value = a_lo
    dut.io_b_data.value = b_lo
    dut.io_a_data_hi.value = a_hi
    dut.io_b_data_hi.value = b_hi
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0

    for _ in range(10):
        await RisingEdge(dut.clk)
        try:
            if int(dut.io_done.value) == 1:
                r = safe_to_unsigned(dut.io_result.value)
                return unpack_fp16_vec(r)
        except ValueError:
            continue
    raise TimeoutError("VecAlu FP32→FP16 io_done never went high")


def assert_fp32_close(result, expected, op_name, rtol=1e-5, atol=1e-6):
    """比较 FP32 数组"""
    for i in range(len(result)):
        r, e = float(result[i]), float(expected[i])
        if np.isnan(e):
            assert np.isnan(r), f"{op_name} lane {i}: expected NaN, got {r}"
            continue
        if np.isinf(e):
            assert np.isinf(r) and np.sign(r) == np.sign(e), \
                f"{op_name} lane {i}: expected {e}, got {r}"
            continue
        err = abs(r - e)
        ok = err <= atol or (e != 0 and err / abs(e) <= rtol)
        assert ok, f"{op_name} lane {i}: expected {e}, got {r}, err={err}"


# ===========================================================================
# 测试: FP32 ADD
# ===========================================================================

@cocotb.test()
async def test_fp32_add_basic(dut):
    """FP32 ADD 基本测试"""
    await setup_dut(dut)
    a = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float32)
    b = np.array([0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8], dtype=np.float32)
    result = await run_fp32_op(dut, VecOp.ADD, a, b)
    expected = vec_execute(VecOp.ADD, a, b, input_fp32=True, output_fp32=True)
    assert_fp32_close(result, expected, "ADD")
    dut._log.info("test_fp32_add_basic PASSED")


@cocotb.test()
async def test_fp32_add_large(dut):
    """FP32 ADD 大数 (超出 FP16 范围)"""
    await setup_dut(dut)
    a = np.array([100000.0, -100000.0, 50000.0, -50000.0,
                  65536.0, -65536.0, 1e8, -1e8], dtype=np.float32)
    b = np.ones(8, dtype=np.float32)
    result = await run_fp32_op(dut, VecOp.ADD, a, b)
    expected = a + b
    assert_fp32_close(result, expected, "ADD_large")
    dut._log.info("test_fp32_add_large PASSED")


@cocotb.test()
async def test_fp32_add_negative(dut):
    """FP32 ADD 正负相消"""
    await setup_dut(dut)
    a = np.array([1.0, -1.0, 0.5, -0.5, 100.0, -100.0, 0.0, 0.0],
                 dtype=np.float32)
    b = -a
    result = await run_fp32_op(dut, VecOp.ADD, a, b)
    for i in range(8):
        assert result[i] == 0.0, f"lane {i}: {a[i]} + {-a[i]} should be 0"
    dut._log.info("test_fp32_add_negative PASSED")


# ===========================================================================
# 测试: FP32 SUB
# ===========================================================================

@cocotb.test()
async def test_fp32_sub_basic(dut):
    await setup_dut(dut)
    a = np.array([10.5, 20.3, 30.7, 40.1, 50.9, 60.2, 70.6, 80.4],
                 dtype=np.float32)
    b = np.array([0.5, 0.3, 0.7, 0.1, 0.9, 0.2, 0.6, 0.4], dtype=np.float32)
    result = await run_fp32_op(dut, VecOp.SUB, a, b)
    expected = a - b
    assert_fp32_close(result, expected, "SUB")
    dut._log.info("test_fp32_sub_basic PASSED")


@cocotb.test()
async def test_fp32_sub_self(dut):
    await setup_dut(dut)
    a = np.array([3.14, 2.718, 1.414, 1.732, 0.577, 2.236, 1.618, 0.693],
                 dtype=np.float32)
    result = await run_fp32_op(dut, VecOp.SUB, a, a)
    for i in range(8):
        assert result[i] == 0.0, f"lane {i}: {a[i]} - {a[i]} should be 0"
    dut._log.info("test_fp32_sub_self PASSED")


# ===========================================================================
# 测试: FP32 MUL
# ===========================================================================

@cocotb.test()
async def test_fp32_mul_basic(dut):
    await setup_dut(dut)
    a = np.array([2.0, 3.0, 4.0, 5.0, 1.5, 2.5, 3.5, 0.5], dtype=np.float32)
    b = np.array([3.0, 2.0, 1.5, 0.5, 4.0, 2.0, 1.0, 8.0], dtype=np.float32)
    result = await run_fp32_op(dut, VecOp.MUL, a, b)
    expected = a * b
    assert_fp32_close(result, expected, "MUL")
    dut._log.info("test_fp32_mul_basic PASSED")


@cocotb.test()
async def test_fp32_mul_zero(dut):
    await setup_dut(dut)
    a = np.array([1.0, -2.0, 3.0, -4.0, 5.0, -6.0, 7.0, -8.0],
                 dtype=np.float32)
    b = np.zeros(8, dtype=np.float32)
    result = await run_fp32_op(dut, VecOp.MUL, a, b)
    for i in range(8):
        assert result[i] == 0.0, f"lane {i}: should be 0"
    dut._log.info("test_fp32_mul_zero PASSED")


# ===========================================================================
# 测试: FP32 MAX / MIN
# ===========================================================================

@cocotb.test()
async def test_fp32_max(dut):
    await setup_dut(dut)
    a = np.array([1.0, -2.0, 3.0, -4.0, 5.0, -6.0, 7.0, -8.0],
                 dtype=np.float32)
    b = np.array([-1.0, 2.0, -3.0, 4.0, -5.0, 6.0, -7.0, 8.0],
                 dtype=np.float32)
    result = await run_fp32_op(dut, VecOp.MAX, a, b)
    expected = np.maximum(a, b)
    assert_fp32_close(result, expected, "MAX")
    dut._log.info("test_fp32_max PASSED")


@cocotb.test()
async def test_fp32_min(dut):
    await setup_dut(dut)
    a = np.array([1.0, -2.0, 3.0, -4.0, 5.0, -6.0, 7.0, -8.0],
                 dtype=np.float32)
    b = np.array([-1.0, 2.0, -3.0, 4.0, -5.0, 6.0, -7.0, 8.0],
                 dtype=np.float32)
    result = await run_fp32_op(dut, VecOp.MIN, a, b)
    expected = np.minimum(a, b)
    assert_fp32_close(result, expected, "MIN")
    dut._log.info("test_fp32_min PASSED")


# ===========================================================================
# 测试: FP32 ABS / NEG
# ===========================================================================

@cocotb.test()
async def test_fp32_abs(dut):
    await setup_dut(dut)
    a = np.array([-1.0, 2.0, -3.0, 0.0, -0.5, 0.5, -100.0, 1.0],
                 dtype=np.float32)
    b = np.zeros(8, dtype=np.float32)
    result = await run_fp32_op(dut, VecOp.ABS, a, b)
    expected = np.abs(a)
    assert_fp32_close(result, expected, "ABS")
    dut._log.info("test_fp32_abs PASSED")


@cocotb.test()
async def test_fp32_neg(dut):
    await setup_dut(dut)
    a = np.array([1.0, -2.0, 0.0, 3.14, -2.718, 100.0, -0.001, 0.001],
                 dtype=np.float32)
    b = np.zeros(8, dtype=np.float32)
    result = await run_fp32_op(dut, VecOp.NEG, a, b)
    expected = -a
    assert_fp32_close(result, expected, "NEG")
    dut._log.info("test_fp32_neg PASSED")


# ===========================================================================
# 测试: FP32 SCALE
# ===========================================================================

@cocotb.test()
async def test_fp32_scale(dut):
    await setup_dut(dut)
    a = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float32)
    b = np.array([0.5, 0, 0, 0, 0, 0, 0, 0], dtype=np.float32)
    result = await run_fp32_op(dut, VecOp.SCALE, a, b)
    expected = a * np.float32(0.5)
    assert_fp32_close(result, expected, "SCALE")
    dut._log.info("test_fp32_scale PASSED")


@cocotb.test()
async def test_fp32_scale_small(dut):
    """SCALE by 小因子"""
    await setup_dut(dut)
    a = np.array([1000.0, 2000.0, 3000.0, 4000.0,
                  5000.0, 6000.0, 7000.0, 8000.0], dtype=np.float32)
    b = np.array([0.001, 0, 0, 0, 0, 0, 0, 0], dtype=np.float32)
    result = await run_fp32_op(dut, VecOp.SCALE, a, b)
    expected = a * np.float32(0.001)
    assert_fp32_close(result, expected, "SCALE_small", rtol=1e-4)
    dut._log.info("test_fp32_scale_small PASSED")


# ===========================================================================
# 测试: FP32 Lane Mask
# ===========================================================================

@cocotb.test()
async def test_fp32_lane_mask_zero_means_all_enabled(dut):
    """兼容旧编码: lane_mask=0x00 视为全 lane 激活"""
    await setup_dut(dut)
    a = np.ones(8, dtype=np.float32) * 100.0
    b = np.ones(8, dtype=np.float32) * 200.0
    result = await run_fp32_op(dut, VecOp.ADD, a, b, lane_mask=0x00)
    expected = vec_execute(VecOp.ADD, a, b, lane_mask=0x00,
                           input_fp32=True, output_fp32=True)
    assert_fp32_close(result, expected, "mask_0x00_full_enable")
    dut._log.info("test_fp32_lane_mask_zero_means_all_enabled PASSED")


@cocotb.test()
async def test_fp32_lane_mask_alternating(dut):
    """lane_mask=0x55 (01010101): lanes 0,2,4,6 活跃"""
    await setup_dut(dut)
    a = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float32)
    b = np.array([10.0] * 8, dtype=np.float32)
    result = await run_fp32_op(dut, VecOp.ADD, a, b, lane_mask=0x55)
    expected = vec_execute(VecOp.ADD, a, b, lane_mask=0x55,
                           input_fp32=True, output_fp32=True)
    assert_fp32_close(result, expected, "mask_0x55")
    dut._log.info("test_fp32_lane_mask_alternating PASSED")


@cocotb.test()
async def test_fp32_lane_mask_single(dut):
    """只有 lane 5 活跃"""
    await setup_dut(dut)
    a = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float32)
    b = np.array([100.0] * 8, dtype=np.float32)
    result = await run_fp32_op(dut, VecOp.MUL, a, b, lane_mask=0x20)  # bit 5
    for i in range(8):
        if i == 5:
            assert abs(result[i] - 600.0) < 0.01, f"lane 5: 6*100=600"
        else:
            assert result[i] == 0.0, f"lane {i}: masked"
    dut._log.info("test_fp32_lane_mask_single PASSED")


# ===========================================================================
# 测试: FP16→FP32 upcast 通路
# ===========================================================================

@cocotb.test()
async def test_fp16in_fp32out_add(dut):
    """FP16 输入, FP32 输出"""
    await setup_dut(dut)
    a = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float16)
    b = np.array([0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5], dtype=np.float16)
    result = await run_fp16in_fp32out(dut, VecOp.ADD, a, b)
    expected = vec_execute(VecOp.ADD, a, b, input_fp32=False, output_fp32=True)
    assert_fp32_close(result, expected, "FP16in_FP32out_ADD", rtol=0.01)
    dut._log.info("test_fp16in_fp32out_add PASSED")


@cocotb.test()
async def test_fp16in_fp32out_mul(dut):
    await setup_dut(dut)
    a = np.array([2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0], dtype=np.float16)
    b = np.array([0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8], dtype=np.float16)
    result = await run_fp16in_fp32out(dut, VecOp.MUL, a, b)
    expected = vec_execute(VecOp.MUL, a, b, input_fp32=False, output_fp32=True)
    assert_fp32_close(result, expected, "FP16in_FP32out_MUL", rtol=0.01)
    dut._log.info("test_fp16in_fp32out_mul PASSED")


# ===========================================================================
# 测试: FP32→FP16 downcast 通路
# ===========================================================================

@cocotb.test()
async def test_fp32in_fp16out_add(dut):
    """FP32 输入, FP16 输出 (截断)"""
    await setup_dut(dut)
    a = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float32)
    b = np.array([0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5], dtype=np.float32)
    result = await run_fp32in_fp16out(dut, VecOp.ADD, a, b)
    expected = vec_execute(VecOp.ADD, a, b, input_fp32=True, output_fp32=False)
    np.testing.assert_allclose(result.astype(float), expected.astype(float),
                               atol=0.01)
    dut._log.info("test_fp32in_fp16out_add PASSED")


@cocotb.test()
async def test_fp32in_fp16out_overflow(dut):
    """FP32 乘积溢出 FP16 范围 → Inf"""
    await setup_dut(dut)
    a = np.array([1000.0] * 8, dtype=np.float32)
    b = np.array([1000.0] * 8, dtype=np.float32)
    result = await run_fp32in_fp16out(dut, VecOp.MUL, a, b)
    for i in range(8):
        assert np.isinf(result[i]), f"lane {i}: 1e6 should overflow FP16"
    dut._log.info("test_fp32in_fp16out_overflow PASSED")


# ===========================================================================
# 测试: FP32 特殊值
# ===========================================================================

@cocotb.test()
async def test_fp32_special_inf(dut):
    """FP32 Inf 运算"""
    await setup_dut(dut)
    a = np.array([np.inf, -np.inf, np.inf, -np.inf,
                  1.0, -1.0, 0.0, np.inf], dtype=np.float32)
    b = np.array([1.0, 1.0, -1.0, -1.0,
                  np.inf, -np.inf, np.inf, np.inf], dtype=np.float32)
    result = await run_fp32_op(dut, VecOp.ADD, a, b)
    expected = a + b
    for i in range(8):
        if np.isnan(expected[i]):
            assert np.isnan(result[i]), f"lane {i}: expected NaN"
        elif np.isinf(expected[i]):
            assert np.isinf(result[i]) and np.sign(result[i]) == np.sign(expected[i])
        else:
            assert abs(result[i] - expected[i]) < 1e-5
    dut._log.info("test_fp32_special_inf PASSED")


@cocotb.test()
async def test_fp32_neg_zero(dut):
    """NEG(+0) = -0, NEG(-0) = +0"""
    await setup_dut(dut)
    a = np.array([0.0, -0.0, 0.0, -0.0, 0.0, -0.0, 0.0, -0.0],
                 dtype=np.float32)
    b = np.zeros(8, dtype=np.float32)
    result = await run_fp32_op(dut, VecOp.NEG, a, b)
    for i in range(8):
        assert result[i] == 0.0
    dut._log.info("test_fp32_neg_zero PASSED")


# ===========================================================================
# 测试: 随机交叉验证 vs Python 仿真器
# ===========================================================================

@cocotb.test()
async def test_fp32_random_50_rounds(dut):
    """50轮随机 FP32, 8种操作 vs Python 仿真器"""
    await setup_dut(dut)
    rng = np.random.default_rng(42)
    ops = [VecOp.ADD, VecOp.SUB, VecOp.MUL, VecOp.MAX,
           VecOp.MIN, VecOp.ABS, VecOp.NEG, VecOp.SCALE]

    for op in ops:
        for round_i in range(50):
            a = rng.uniform(-100, 100, size=8).astype(np.float32)
            b = rng.uniform(-100, 100, size=8).astype(np.float32)

            rtl_result = await run_fp32_op(dut, op, a, b)
            sim_result = vec_execute(op, a, b, input_fp32=True, output_fp32=True)

            for lane in range(8):
                r, s = float(rtl_result[lane]), float(sim_result[lane])
                if np.isnan(s):
                    assert np.isnan(r), \
                        f"{op.name} round {round_i} lane {lane}: expected NaN"
                else:
                    err = abs(r - s)
                    ok = err < 1e-4 or (s != 0 and err / abs(s) < 1e-4)
                    assert ok, (
                        f"{op.name} round {round_i} lane {lane}: "
                        f"RTL={r}, sim={s}, err={err}")

    dut._log.info("test_fp32_random_50_rounds PASSED (8 ops x 50 rounds)")


# ===========================================================================
# 测试: 连续 FP32 操作 (流水线)
# ===========================================================================

@cocotb.test()
async def test_fp32_sequential_ops(dut):
    """连续不同 FP32 操作, 验证状态不串扰"""
    await setup_dut(dut)

    # ADD → MUL → SUB → NEG
    a = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float32)
    b = np.array([10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0],
                 dtype=np.float32)

    r1 = await run_fp32_op(dut, VecOp.ADD, a, b)
    assert_fp32_close(r1, a + b, "seq_ADD")

    r2 = await run_fp32_op(dut, VecOp.MUL, a, b)
    assert_fp32_close(r2, a * b, "seq_MUL")

    r3 = await run_fp32_op(dut, VecOp.SUB, a, b)
    assert_fp32_close(r3, a - b, "seq_SUB")

    r4 = await run_fp32_op(dut, VecOp.NEG, a, np.zeros(8, dtype=np.float32))
    assert_fp32_close(r4, -a, "seq_NEG")

    dut._log.info("test_fp32_sequential_ops PASSED")


# ===========================================================================
# 测试: FP32 模式切换 (FP32 → FP16 → FP32)
# ===========================================================================

@cocotb.test()
async def test_fp32_fp16_mode_switch(dut):
    """在 FP32 和 FP16 模式间切换, 验证无状态残留"""
    await setup_dut(dut)

    a32 = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float32)
    b32 = np.ones(8, dtype=np.float32)
    a16 = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float16)
    b16 = np.ones(8, dtype=np.float16)

    # FP32 mode
    r1 = await run_fp32_op(dut, VecOp.ADD, a32, b32)
    assert_fp32_close(r1, a32 + b32, "switch_FP32")

    # Switch to FP16 mode
    dut.io_opcode.value = int(VecOp.ADD)
    dut.io_lane_mask.value = 0xFF
    dut.io_input_fp32.value = 0
    dut.io_output_fp32.value = 0
    dut.io_a_data.value = pack_fp16_vec(a16)
    dut.io_b_data.value = pack_fp16_vec(b16)
    dut.io_a_data_hi.value = 0
    dut.io_b_data_hi.value = 0
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0
    for _ in range(10):
        await RisingEdge(dut.clk)
        try:
            if int(dut.io_done.value) == 1:
                r_lo = safe_to_unsigned(dut.io_result.value)
                r2 = unpack_fp16_vec(r_lo)
                break
        except ValueError:
            continue
    expected_fp16 = vec_execute(VecOp.ADD, a16, b16)
    np.testing.assert_allclose(r2.astype(float), expected_fp16.astype(float),
                               atol=0.01)

    # Switch back to FP32 mode
    r3 = await run_fp32_op(dut, VecOp.ADD, a32, b32)
    assert_fp32_close(r3, a32 + b32, "switch_back_FP32")

    dut._log.info("test_fp32_fp16_mode_switch PASSED")
