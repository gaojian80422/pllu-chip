"""LutUnit FP32 输出模式扩展 cocotb 测试

覆盖:
  - GELU 表 FP32 输出
  - Exp 表 FP32 输出
  - Tanh 表 FP32 输出
  - FP32 输出 vs FP16 输出一致性 (截断)
  - FP32 输出边界 clamp
  - FP32 连续查表不同值
  - FP32 输出重复查同值
"""
import os
import sys
import struct
import numpy as np
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))
from sim.lut import (LutUnit as SimLutUnit, make_silu_table, make_sigmoid_table,
                     make_gelu_table, make_exp_table, make_tanh_table)


def fp16_to_bits(f) -> int:
    return struct.unpack('H', struct.pack('e', float(f)))[0]

def bits_to_fp16(b: int) -> float:
    return struct.unpack('e', struct.pack('H', b & 0xFFFF))[0]

def fp32_to_bits(f) -> int:
    return struct.unpack('I', struct.pack('f', float(f)))[0]

def bits_to_fp32(b: int) -> float:
    return struct.unpack('f', struct.pack('I', b & 0xFFFFFFFF))[0]

def np_fp16_to_bits(x) -> int:
    return int(np.float16(x).view(np.uint16))

def compute_range_inv_fp32(r_min, r_max):
    inv = np.float32(1.0 / (float(r_max) - float(r_min)))
    return fp32_to_bits(float(inv))


async def reset_dut(dut):
    dut.io_load_en.value = 0
    dut.io_load_addr.value = 0
    dut.io_load_data.value = 0
    dut.io_range_min.value = 0
    dut.io_range_max.value = 0
    dut.io_range_inv.value = 0
    dut.io_exec_en.value = 0
    dut.io_exec_in.value = 0
    dut.io_output_fp32.value = 0
    dut.reset.value = 1
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def load_table(dut, table_fp16, r_min, r_max):
    assert len(table_fp16) == 256
    dut.io_range_min.value = fp32_to_bits(float(r_min))
    dut.io_range_max.value = fp32_to_bits(float(r_max))
    dut.io_range_inv.value = compute_range_inv_fp32(r_min, r_max)
    for i in range(256):
        dut.io_load_en.value = 1
        dut.io_load_addr.value = i
        dut.io_load_data.value = np_fp16_to_bits(table_fp16[i])
        await RisingEdge(dut.clk)
    dut.io_load_en.value = 0
    await RisingEdge(dut.clk)


async def lut_lookup_fp32(dut, x_fp16) -> float:
    """FP32 输出模式查表"""
    x_bits = np_fp16_to_bits(np.float16(x_fp16))
    dut.io_output_fp32.value = 1
    dut.io_exec_en.value = 1
    dut.io_exec_in.value = x_bits
    await RisingEdge(dut.clk)
    dut.io_exec_en.value = 0
    await RisingEdge(dut.clk)
    await Timer(1, unit="ns")
    assert int(dut.io_exec_done.value) == 1, "exec_done should be high"
    return bits_to_fp32(int(dut.io_exec_out_fp32.value))


async def lut_lookup_fp16(dut, x_fp16) -> float:
    """FP16 输出模式查表"""
    x_bits = np_fp16_to_bits(np.float16(x_fp16))
    dut.io_output_fp32.value = 0
    dut.io_exec_en.value = 1
    dut.io_exec_in.value = x_bits
    await RisingEdge(dut.clk)
    dut.io_exec_en.value = 0
    await RisingEdge(dut.clk)
    await Timer(1, unit="ns")
    assert int(dut.io_exec_done.value) == 1
    return bits_to_fp16(int(dut.io_exec_out.value))


# ===========================================================================

@cocotb.test()
async def test_gelu_fp32_output(dut):
    """GELU 表 FP32 输出 vs Python 仿真器"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    vals, r_min, r_max = make_gelu_table()
    fp16_table = np.asarray(vals, dtype=np.float16)
    await load_table(dut, fp16_table, r_min, r_max)

    sim = SimLutUnit()
    sim.load_table(fp16_table, r_min, r_max)

    for x in [0.0, 0.5, -0.5, 1.0, -1.0, 2.0]:
        rtl = await lut_lookup_fp32(dut, x)
        sim_result = float(sim.lookup(np.float16(x)))
        assert abs(rtl - sim_result) < 0.2, (
            f"gelu({x}): FP32 RTL={rtl}, SIM={sim_result}")

    dut._log.info("test_gelu_fp32_output PASSED")


@cocotb.test()
async def test_exp_fp32_output(dut):
    """Exp 表 FP32 输出"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    vals, r_min, r_max = make_exp_table()
    fp16_table = np.asarray(vals, dtype=np.float16)
    await load_table(dut, fp16_table, r_min, r_max)

    sim = SimLutUnit()
    sim.load_table(fp16_table, r_min, r_max)

    for x in [0.0, 0.5, -0.5, 1.0, -1.0]:
        rtl = await lut_lookup_fp32(dut, x)
        sim_result = float(sim.lookup(np.float16(x)))
        assert abs(rtl - sim_result) < 0.3, (
            f"exp({x}): FP32 RTL={rtl}, SIM={sim_result}")

    dut._log.info("test_exp_fp32_output PASSED")


@cocotb.test()
async def test_tanh_fp32_output(dut):
    """Tanh 表 FP32 输出"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    vals, r_min, r_max = make_tanh_table()
    fp16_table = np.asarray(vals, dtype=np.float16)
    await load_table(dut, fp16_table, r_min, r_max)

    sim = SimLutUnit()
    sim.load_table(fp16_table, r_min, r_max)

    for x in [0.0, 0.5, -0.5, 1.0, -1.0, 2.0]:
        rtl = await lut_lookup_fp32(dut, x)
        sim_result = float(sim.lookup(np.float16(x)))
        assert abs(rtl - sim_result) < 0.2, (
            f"tanh({x}): FP32 RTL={rtl}, SIM={sim_result}")

    dut._log.info("test_tanh_fp32_output PASSED")


@cocotb.test()
async def test_fp32_vs_fp16_consistency(dut):
    """FP32 输出截断到 FP16 后应与 FP16 输出近似"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    vals, r_min, r_max = make_sigmoid_table()
    fp16_table = np.asarray(vals, dtype=np.float16)
    await load_table(dut, fp16_table, r_min, r_max)

    for x in [0.0, 0.5, -0.5, 1.0]:
        fp32_out = await lut_lookup_fp32(dut, x)
        fp16_out = await lut_lookup_fp16(dut, x)
        # FP32→FP16 截断
        fp32_as_fp16 = float(np.float16(fp32_out))
        assert abs(fp32_as_fp16 - float(fp16_out)) < 0.1, (
            f"x={x}: FP32→FP16={fp32_as_fp16}, FP16={fp16_out}")

    dut._log.info("test_fp32_vs_fp16_consistency PASSED")


@cocotb.test()
async def test_fp32_boundary_clamp(dut):
    """FP32 输出边界 clamp"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    vals, r_min, r_max = make_silu_table()
    fp16_table = np.asarray(vals, dtype=np.float16)
    await load_table(dut, fp16_table, r_min, r_max)

    sim = SimLutUnit()
    sim.load_table(fp16_table, r_min, r_max)

    # 超出范围
    x_low = float(np.float16(r_min - 5.0))
    rtl_low = await lut_lookup_fp32(dut, x_low)
    sim_low = float(sim.lookup(np.float16(x_low)))
    assert abs(rtl_low - sim_low) < 0.5, (
        f"clamp low: FP32 RTL={rtl_low}, SIM={sim_low}")

    x_high = float(np.float16(r_max + 5.0))
    rtl_high = await lut_lookup_fp32(dut, x_high)
    sim_high = float(sim.lookup(np.float16(x_high)))
    assert abs(rtl_high - sim_high) < 0.5, (
        f"clamp high: FP32 RTL={rtl_high}, SIM={sim_high}")

    dut._log.info("test_fp32_boundary_clamp PASSED")


@cocotb.test()
async def test_fp32_consecutive_different_values(dut):
    """FP32 输出: 连续查 8 个不同值"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    vals, r_min, r_max = make_sigmoid_table()
    fp16_table = np.asarray(vals, dtype=np.float16)
    await load_table(dut, fp16_table, r_min, r_max)

    sim = SimLutUnit()
    sim.load_table(fp16_table, r_min, r_max)

    xs = np.linspace(float(r_min) + 0.1, float(r_max) - 0.1, 8, dtype=np.float16)
    for x in xs:
        rtl = await lut_lookup_fp32(dut, float(x))
        sim_result = float(sim.lookup(x))
        assert abs(rtl - sim_result) < 0.2, (
            f"sigmoid({x}): FP32 RTL={rtl}, SIM={sim_result}")

    dut._log.info("test_fp32_consecutive_different_values PASSED")


@cocotb.test()
async def test_fp32_repeated_same_value(dut):
    """FP32 输出: 重复查同一个值 5 次, 结果一致"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    vals, r_min, r_max = make_sigmoid_table()
    fp16_table = np.asarray(vals, dtype=np.float16)
    await load_table(dut, fp16_table, r_min, r_max)

    results = []
    for _ in range(5):
        r = await lut_lookup_fp32(dut, 0.5)
        results.append(fp32_to_bits(r))

    assert len(set(results)) == 1, (
        f"repeated FP32 lookup differ: {[hex(r) for r in results]}")

    dut._log.info("test_fp32_repeated_same_value PASSED")
