"""LutUnit FP32 输出模式 RTL cocotb 验证测试

RTL 端口 (来自 LutUnit.v, SpinalHDL 生成):
  输入:
    io_load_en       [0]        表加载使能
    io_load_addr     [7:0]      加载地址 (0~255)
    io_load_data     [15:0]     FP16 表数据
    io_range_min     [31:0]     FP32 范围最小值
    io_range_max     [31:0]     FP32 范围最大值
    io_range_inv     [31:0]     FP32 1/(max-min)
    io_exec_en       [0]        执行使能
    io_exec_in       [15:0]     FP16 输入值
    io_output_fp32   [0]        FP32 输出模式
  输出:
    io_exec_done     [0]        完成标志
    io_exec_out      [15:0]     FP16 输出值
    io_exec_out_fp32 [31:0]     FP32 输出值

测试:
  1. FP32 输出精度 vs Python 仿真器
  2. FP32 输出 vs FP16 输出一致性 (截断)
  3. 6种函数 FP32 精度验证
  4. 边界 clamp FP32 输出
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
                     make_gelu_table, make_exp_table, make_tanh_table,
                     make_reciprocal_table)


# ---------------------------------------------------------------------------
# 工具函数
# ---------------------------------------------------------------------------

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


def compute_range_inv_fp32(r_min: float, r_max: float) -> int:
    """计算 range_inv = FP32(1.0 / (r_max - r_min)) 并返回 32-bit int"""
    inv = np.float32(1.0 / (float(r_max) - float(r_min)))
    return fp32_to_bits(float(inv))


async def reset_dut(dut):
    """复位 DUT"""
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


async def load_table_fp32(dut, table_fp16: np.ndarray,
                          r_min: float, r_max: float):
    """加载 256 条目 FP16 查找表, 配置 FP32 范围参数"""
    assert len(table_fp16) == 256

    r_min_bits = fp32_to_bits(float(r_min))
    r_max_bits = fp32_to_bits(float(r_max))
    r_inv_bits = compute_range_inv_fp32(r_min, r_max)

    dut.io_range_min.value = r_min_bits
    dut.io_range_max.value = r_max_bits
    dut.io_range_inv.value = r_inv_bits

    for i in range(256):
        dut.io_load_en.value = 1
        dut.io_load_addr.value = i
        dut.io_load_data.value = np_fp16_to_bits(table_fp16[i])
        await RisingEdge(dut.clk)

    dut.io_load_en.value = 0
    await RisingEdge(dut.clk)


async def lut_lookup_fp32(dut, x_fp16) -> tuple:
    """查一个值, 返回 (fp16_result, fp32_result)"""
    x_bits = np_fp16_to_bits(np.float16(x_fp16))
    dut.io_exec_en.value = 1
    dut.io_exec_in.value = x_bits
    dut.io_output_fp32.value = 1
    await RisingEdge(dut.clk)
    dut.io_exec_en.value = 0
    await RisingEdge(dut.clk)
    await Timer(1, unit="ns")

    assert int(dut.io_exec_done.value) == 1, "exec_done should be high"
    fp16_bits = int(dut.io_exec_out.value)
    fp32_bits = int(dut.io_exec_out_fp32.value)
    return bits_to_fp16(fp16_bits), bits_to_fp32(fp32_bits)


async def lut_lookup_fp16_only(dut, x_fp16) -> float:
    """FP16-only 查表 (output_fp32=0)"""
    x_bits = np_fp16_to_bits(np.float16(x_fp16))
    dut.io_exec_en.value = 1
    dut.io_exec_in.value = x_bits
    dut.io_output_fp32.value = 0
    await RisingEdge(dut.clk)
    dut.io_exec_en.value = 0
    await RisingEdge(dut.clk)
    await Timer(1, unit="ns")

    assert int(dut.io_exec_done.value) == 1, "exec_done should be high"
    fp16_bits = int(dut.io_exec_out.value)
    return bits_to_fp16(fp16_bits)


# ---------------------------------------------------------------------------
# 测试: FP32 基本功能
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_fp32_silu_basic(dut):
    """SiLU FP32 输出基本测试"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    silu_vals, r_min, r_max = make_silu_table()
    silu_fp16 = np.asarray(silu_vals, dtype=np.float16)
    await load_table_fp32(dut, silu_fp16, r_min, r_max)

    sim = SimLutUnit()
    sim.load_table(silu_fp16, r_min, r_max)

    test_inputs = [-5.0, -2.0, -1.0, 0.0, 1.0, 2.0, 5.0, 10.0]
    for x in test_inputs:
        fp16_out, fp32_out = await lut_lookup_fp32(dut, x)
        sim_fp32 = float(sim.lookup(np.array([x], dtype=np.float32),
                                    output_fp32=True)[0])
        sim_fp16 = float(sim.lookup(np.array([x], dtype=np.float32))[0])

        # FP32 精度
        assert abs(fp32_out - sim_fp32) <= 0.15 or (
            abs(sim_fp32) > 0.01 and abs(fp32_out - sim_fp32) / abs(sim_fp32) < 0.1
        ), f"SiLU FP32 x={x}: RTL={fp32_out:.6f}, sim={sim_fp32:.6f}"

        # FP16 仍然正确
        assert abs(fp16_out - sim_fp16) <= 0.15 or (
            abs(sim_fp16) > 0.01 and abs(fp16_out - sim_fp16) / abs(sim_fp16) < 0.1
        ), f"SiLU FP16 x={x}: RTL={fp16_out:.4f}, sim={sim_fp16:.4f}"

    dut._log.info("test_fp32_silu_basic PASSED")


# ---------------------------------------------------------------------------
# 测试: FP32 vs FP16 输出一致性
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_fp32_truncated_equals_fp16(dut):
    """FP32 输出截断为 FP16 应与 FP16 输出一致"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    sig_vals, r_min, r_max = make_sigmoid_table()
    sig_fp16 = np.asarray(sig_vals, dtype=np.float16)
    await load_table_fp32(dut, sig_fp16, r_min, r_max)

    test_xs = np.linspace(float(r_min) * 0.8, float(r_max) * 0.8, 20)

    for x in test_xs:
        fp16_out, fp32_out = await lut_lookup_fp32(dut, x)
        # FP32→FP16 截断
        fp32_as_fp16 = float(np.float16(fp32_out))
        assert abs(fp16_out - fp32_as_fp16) <= 0.01, (
            f"x={x:.3f}: FP16={fp16_out:.4f}, FP32→FP16={fp32_as_fp16:.4f}")

    dut._log.info("test_fp32_truncated_equals_fp16 PASSED")


# ---------------------------------------------------------------------------
# 测试: FP32 精度优于 FP16
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_fp32_more_precise(dut):
    """FP32 输出精度应不低于 FP16"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    silu_vals, r_min, r_max = make_silu_table()
    silu_fp16 = np.asarray(silu_vals, dtype=np.float16)
    await load_table_fp32(dut, silu_fp16, r_min, r_max)

    sim = SimLutUnit()
    sim.load_table(silu_fp16, r_min, r_max)

    xs = np.linspace(float(r_min) * 0.7, float(r_max) * 0.7, 30)

    total_err_fp32 = 0.0
    total_err_fp16 = 0.0

    for x in xs:
        fp16_out, fp32_out = await lut_lookup_fp32(dut, x)
        sim_fp32 = float(sim.lookup(np.array([x], dtype=np.float32),
                                    output_fp32=True)[0])
        total_err_fp32 += abs(fp32_out - sim_fp32)
        total_err_fp16 += abs(fp16_out - sim_fp32)

    avg_fp32 = total_err_fp32 / len(xs)
    avg_fp16 = total_err_fp16 / len(xs)

    dut._log.info(f"avg FP32 err: {avg_fp32:.6f}, avg FP16 err: {avg_fp16:.6f}")
    assert avg_fp32 <= avg_fp16 + 0.001, \
        f"FP32 ({avg_fp32:.6f}) should not be worse than FP16 ({avg_fp16:.6f})"

    dut._log.info("test_fp32_more_precise PASSED")


# ---------------------------------------------------------------------------
# 测试: 边界 clamp FP32
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_fp32_clamp_below(dut):
    """x < range_min → FP32 输出也 clamp"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    silu_vals, r_min, r_max = make_silu_table()
    silu_fp16 = np.asarray(silu_vals, dtype=np.float16)
    await load_table_fp32(dut, silu_fp16, r_min, r_max)

    expected = float(silu_fp16[0])

    for x in [-100.0, -50.0, float(r_min) - 1.0]:
        _, fp32_out = await lut_lookup_fp32(dut, x)
        assert abs(fp32_out - expected) <= 0.01, (
            f"clamp below x={x}: FP32={fp32_out:.4f}, expected={expected:.4f}")

    dut._log.info("test_fp32_clamp_below PASSED")


@cocotb.test()
async def test_fp32_clamp_above(dut):
    """x > range_max → FP32 输出 clamp"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    silu_vals, r_min, r_max = make_silu_table()
    silu_fp16 = np.asarray(silu_vals, dtype=np.float16)
    await load_table_fp32(dut, silu_fp16, r_min, r_max)

    expected = float(silu_fp16[255])

    for x in [100.0, 50.0, float(r_max) + 1.0]:
        _, fp32_out = await lut_lookup_fp32(dut, x)
        assert abs(fp32_out - expected) <= 1.0, (
            f"clamp above x={x}: FP32={fp32_out:.4f}, expected={expected:.4f}")

    dut._log.info("test_fp32_clamp_above PASSED")


# ---------------------------------------------------------------------------
# 测试: 零值输入 FP32
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_fp32_zero_input(dut):
    """x=0 SiLU FP32"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    silu_vals, r_min, r_max = make_silu_table()
    silu_fp16 = np.asarray(silu_vals, dtype=np.float16)
    await load_table_fp32(dut, silu_fp16, r_min, r_max)

    _, fp32_out = await lut_lookup_fp32(dut, 0.0)
    assert abs(fp32_out) <= 0.1, f"SiLU(0) FP32: {fp32_out:.6f}"

    dut._log.info("test_fp32_zero_input PASSED")


# ---------------------------------------------------------------------------
# 测试: 6种函数 FP32 随机 50 轮
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_6_functions_fp32_random(dut):
    """6种函数, 各 50 个随机点 FP32 精度验证"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())

    rng = np.random.default_rng(42)

    table_makers = [
        (make_silu_table, "SiLU"),
        (make_sigmoid_table, "Sigmoid"),
        (make_gelu_table, "GELU"),
        (make_exp_table, "Exp"),
        (make_tanh_table, "Tanh"),
        (make_reciprocal_table, "Reciprocal"),
    ]

    for make_fn, fn_name in table_makers:
        await reset_dut(dut)

        table_vals, r_min, r_max = make_fn()
        table_fp16 = np.asarray(table_vals, dtype=np.float16)
        await load_table_fp32(dut, table_fp16, r_min, r_max)

        sim = SimLutUnit()
        sim.load_table(table_fp16, r_min, r_max)

        xs = rng.uniform(float(r_min), float(r_max), size=50).astype(np.float32)

        max_err = 0.0
        for x in xs:
            _, fp32_out = await lut_lookup_fp32(dut, x)
            sim_out = float(sim.lookup(np.array([x], dtype=np.float32),
                                       output_fp32=True)[0])

            err = abs(fp32_out - sim_out)
            max_err = max(max_err, err)

            ok = err <= 0.15 or (abs(sim_out) > 0.01 and err / abs(sim_out) < 0.1)
            assert ok, (
                f"{fn_name} x={x:.4f}: RTL_FP32={fp32_out:.6f}, "
                f"sim_FP32={sim_out:.6f}, err={err:.6f}")

        dut._log.info(f"{fn_name}: 50 FP32 points PASSED (max_err={max_err:.6f})")

    dut._log.info("test_6_functions_fp32_random PASSED")


# ---------------------------------------------------------------------------
# 测试: FP32 流水线连续查表
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_fp32_pipeline(dut):
    """连续 FP32 查表验证流水线无错"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    silu_vals, r_min, r_max = make_silu_table()
    silu_fp16 = np.asarray(silu_vals, dtype=np.float16)
    await load_table_fp32(dut, silu_fp16, r_min, r_max)

    sim = SimLutUnit()
    sim.load_table(silu_fp16, r_min, r_max)

    xs = np.linspace(-8.0, 8.0, 16).astype(np.float32)

    for i, x in enumerate(xs):
        _, fp32_out = await lut_lookup_fp32(dut, x)
        sim_out = float(sim.lookup(np.array([x], dtype=np.float32),
                                   output_fp32=True)[0])
        assert abs(fp32_out - sim_out) <= 0.15, (
            f"pipeline[{i}] x={x:.2f}: RTL={fp32_out:.6f}, sim={sim_out:.6f}")

    dut._log.info("test_fp32_pipeline PASSED")


# ---------------------------------------------------------------------------
# 测试: 切换 FP16/FP32 输出模式
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_fp32_fp16_mode_switch(dut):
    """切换 output_fp32, 验证无状态残留"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    silu_vals, r_min, r_max = make_silu_table()
    silu_fp16 = np.asarray(silu_vals, dtype=np.float16)
    await load_table_fp32(dut, silu_fp16, r_min, r_max)

    sim = SimLutUnit()
    sim.load_table(silu_fp16, r_min, r_max)

    x = 2.0

    # FP32 模式
    _, fp32_out1 = await lut_lookup_fp32(dut, x)
    # FP16 模式
    fp16_out = await lut_lookup_fp16_only(dut, x)
    # 再次 FP32 模式
    _, fp32_out2 = await lut_lookup_fp32(dut, x)

    sim_fp32 = float(sim.lookup(np.array([x], dtype=np.float32),
                                output_fp32=True)[0])
    sim_fp16 = float(sim.lookup(np.array([x], dtype=np.float32))[0])

    assert abs(fp32_out1 - sim_fp32) <= 0.15
    assert abs(fp16_out - sim_fp16) <= 0.15
    assert abs(fp32_out2 - sim_fp32) <= 0.15

    dut._log.info("test_fp32_fp16_mode_switch PASSED")
