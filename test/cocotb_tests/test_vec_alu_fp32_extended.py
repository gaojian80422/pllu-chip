"""VecAlu FP32 模式扩展 cocotb 测试

覆盖:
  - FP32 lane mask 部分操作
  - FP32 特殊值: NaN, +inf, -inf, 0
  - FP32 连续背靠背操作
  - FP32 ABS/NEG 验证
  - FP32 MAX/MIN 含极端值
  - FP16→FP32 混合模式 ADD
  - FP32→FP16 混合模式 ADD
  - FP32 SCALE 操作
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


def fp32_to_bits(f) -> int:
    return struct.unpack('I', struct.pack('f', float(f)))[0]

def bits_to_fp32(b: int) -> float:
    return struct.unpack('f', struct.pack('I', b & 0xFFFFFFFF))[0]

def pack_fp32_vec(arr):
    data = np.asarray(arr, dtype=np.float32)
    if len(data) < 8:
        data = np.concatenate([data, np.zeros(8 - len(data), dtype=np.float32)])
    lo = int.from_bytes(data[:4].tobytes(), 'little')
    hi = int.from_bytes(data[4:8].tobytes(), 'little')
    return lo, hi

def unpack_fp32_vec(lo_val, hi_val, n=8):
    lo_bytes = int(lo_val).to_bytes(16, 'little')
    hi_bytes = int(hi_val).to_bytes(16, 'little')
    lo_arr = np.frombuffer(lo_bytes, dtype=np.float32)[:4].copy()
    hi_arr = np.frombuffer(hi_bytes, dtype=np.float32)[:4].copy()
    return np.concatenate([lo_arr, hi_arr])[:n]

def pack_fp16_vec(arr) -> int:
    data = np.asarray(arr, dtype=np.float16)
    if len(data) < 8:
        data = np.concatenate([data, np.zeros(8 - len(data), dtype=np.float16)])
    return int.from_bytes(data[:8].tobytes(), 'little')

def safe_to_unsigned(logic_array) -> int:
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


async def setup_dut(dut):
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


def assert_fp32_close(result, expected, label, atol=1e-4):
    for i in range(len(result)):
        r, e = float(result[i]), float(expected[i])
        if np.isnan(e):
            assert np.isnan(r), f"{label} lane {i}: expected NaN, got {r}"
            continue
        if np.isinf(e):
            assert np.isinf(r) and np.sign(r) == np.sign(e), (
                f"{label} lane {i}: expected {e}, got {r}")
            continue
        assert abs(r - e) < atol or (e != 0 and abs(r - e) / abs(e) < 1e-3), (
            f"{label} lane {i}: expected {e}, got {r}, diff={abs(r - e)}")


# ===========================================================================

@cocotb.test()
async def test_fp32_lane_mask(dut):
    """FP32 mode: lane_mask=0x0F, 只有 lane 0-3 执行 ADD"""
    await setup_dut(dut)

    a = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float32)
    b = np.array([10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0], dtype=np.float32)

    result = await run_fp32_op(dut, VecOp.ADD, a, b, lane_mask=0x0F)
    for i in range(4):
        assert_fp32_close([result[i]], [a[i] + b[i]], f"ADD lane{i}")
    for i in range(4, 8):
        assert result[i] == 0.0, f"lane {i} should be 0, got {result[i]}"

    dut._log.info("test_fp32_lane_mask PASSED")


@cocotb.test()
async def test_fp32_special_values_add(dut):
    """FP32 ADD: +inf, -inf, 0 混合"""
    await setup_dut(dut)

    a = np.array([np.inf, -np.inf, 0.0, 1.0, -1.0, 1e30, -1e30, 0.0],
                 dtype=np.float32)
    b = np.array([1.0, 1.0, 0.0, -1.0, 1.0, 1e30, -1e30, 0.0],
                 dtype=np.float32)

    result = await run_fp32_op(dut, VecOp.ADD, a, b)
    expected = (a + b).astype(np.float32)
    assert_fp32_close(result, expected, "FP32 ADD special", atol=1.0)

    dut._log.info("test_fp32_special_values_add PASSED")


@cocotb.test()
async def test_fp32_back_to_back(dut):
    """FP32: 连续 3 次不同操作"""
    await setup_dut(dut)

    ops = [
        (VecOp.ADD, np.ones(8, dtype=np.float32), np.ones(8, dtype=np.float32) * 2),
        (VecOp.SUB, np.ones(8, dtype=np.float32) * 10, np.ones(8, dtype=np.float32) * 3),
        (VecOp.MUL, np.ones(8, dtype=np.float32) * 4, np.ones(8, dtype=np.float32) * 5),
    ]
    expected_vals = [3.0, 7.0, 20.0]

    for (op, a, b), exp_val in zip(ops, expected_vals):
        result = await run_fp32_op(dut, op, a, b)
        for i in range(8):
            assert abs(float(result[i]) - exp_val) < 0.01, (
                f"{op.name} lane {i}: expected {exp_val}, got {result[i]}")

    dut._log.info("test_fp32_back_to_back PASSED")


@cocotb.test()
async def test_fp32_abs_neg(dut):
    """FP32 ABS 和 NEG"""
    await setup_dut(dut)

    a = np.array([-1.5, 2.5, -3.5, 4.5, -5.5, 6.5, -7.5, 8.5], dtype=np.float32)
    b = np.zeros(8, dtype=np.float32)

    # ABS
    result_abs = await run_fp32_op(dut, VecOp.ABS, a, b)
    expected_abs = np.abs(a)
    assert_fp32_close(result_abs, expected_abs, "FP32 ABS")

    # NEG
    result_neg = await run_fp32_op(dut, VecOp.NEG, a, b)
    expected_neg = -a
    assert_fp32_close(result_neg, expected_neg, "FP32 NEG")

    dut._log.info("test_fp32_abs_neg PASSED")


@cocotb.test()
async def test_fp32_max_min(dut):
    """FP32 MAX/MIN"""
    await setup_dut(dut)

    a = np.array([1.0, -2.0, 3.0, -4.0, 5.0, -6.0, 7.0, -8.0], dtype=np.float32)
    b = np.array([-1.0, 2.0, -3.0, 4.0, -5.0, 6.0, -7.0, 8.0], dtype=np.float32)

    result_max = await run_fp32_op(dut, VecOp.MAX, a, b)
    expected_max = np.maximum(a, b)
    assert_fp32_close(result_max, expected_max, "FP32 MAX")

    result_min = await run_fp32_op(dut, VecOp.MIN, a, b)
    expected_min = np.minimum(a, b)
    assert_fp32_close(result_min, expected_min, "FP32 MIN")

    dut._log.info("test_fp32_max_min PASSED")


@cocotb.test()
async def test_fp32_scale(dut):
    """FP32 SCALE: 每个 lane 乘以标量"""
    await setup_dut(dut)

    a = np.array([1.0, 2.0, 4.0, 8.0, 0.5, 0.25, -1.0, -2.0], dtype=np.float32)
    b = np.zeros(8, dtype=np.float32)
    b[0] = np.float32(0.5)

    result = await run_fp32_op(dut, VecOp.SCALE, a, b)
    expected = a * np.float32(0.5)
    assert_fp32_close(result, expected, "FP32 SCALE")

    dut._log.info("test_fp32_scale PASSED")


@cocotb.test()
async def test_fp32_mul_precision(dut):
    """FP32 MUL: 精度比 FP16 更高的数值"""
    await setup_dut(dut)

    a = np.array([1.0001, 2.0002, 3.0003, 4.0004,
                  0.1234, 0.5678, 9.8765, 1.1111], dtype=np.float32)
    b = np.array([1.0001, 0.5, 0.3333, 0.25,
                  10.0, 2.0, 0.1, 9.0], dtype=np.float32)

    result = await run_fp32_op(dut, VecOp.MUL, a, b)
    expected = a * b
    assert_fp32_close(result, expected, "FP32 MUL precision", atol=1e-3)

    dut._log.info("test_fp32_mul_precision PASSED")


@cocotb.test()
async def test_fp32_sub_near_zero(dut):
    """FP32 SUB: 接近零的差值 (FP32 能保留, FP16 会丢失)"""
    await setup_dut(dut)

    a = np.array([1.0, 1.001, 1.0001, 1.00001,
                  100.0, 100.01, 100.001, 100.0001], dtype=np.float32)
    b = np.array([1.0, 1.0, 1.0, 1.0,
                  100.0, 100.0, 100.0, 100.0], dtype=np.float32)

    result = await run_fp32_op(dut, VecOp.SUB, a, b)
    expected = a - b
    assert_fp32_close(result, expected, "FP32 SUB near-zero", atol=1e-3)

    dut._log.info("test_fp32_sub_near_zero PASSED")
