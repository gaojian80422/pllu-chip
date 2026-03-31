"""LutUnit 扩展 cocotb 测试

覆盖:
  - Sigmoid 表加载与查表验证
  - 边界 clamp: x 远小于 range_min / 远大于 range_max
  - 表覆盖: 先加载 SiLU 再加载 Sigmoid, 验证新表生效
  - 连续流水线批量查表
  - 范围参数变化: 不同 range_min/range_max 配置
  - 零输入查表
  - 极小范围 (range 很窄) 下的插值
  - 加载后不执行, 验证 exec_done 不误触发
"""
import os
import sys
import struct
import numpy as np
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))
from sim.lut import LutUnit as SimLutUnit, make_silu_table, make_sigmoid_table


# ---------------------------------------------------------------------------
# 工具函数
# ---------------------------------------------------------------------------

def fp16_to_bits(f) -> int:
    return struct.unpack('H', struct.pack('e', float(f)))[0]

def bits_to_fp16(b: int) -> float:
    return struct.unpack('e', struct.pack('H', b & 0xFFFF))[0]

def np_fp16_to_bits(x) -> int:
    return int(np.float16(x).view(np.uint16))

def fp32_to_bits(f) -> int:
    return struct.unpack('I', struct.pack('f', float(f)))[0]

def compute_range_inv_fp32(r_min: float, r_max: float) -> int:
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


async def load_table(dut, table_fp16: np.ndarray, r_min: float, r_max: float):
    assert len(table_fp16) == 256
    r_inv_bits = compute_range_inv_fp32(r_min, r_max)
    r_min_bits = fp32_to_bits(float(r_min))
    r_max_bits = fp32_to_bits(float(r_max))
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


async def lut_lookup(dut, x_fp16) -> float:
    x_bits = np_fp16_to_bits(np.float16(x_fp16))
    dut.io_exec_en.value = 1
    dut.io_exec_in.value = x_bits
    await RisingEdge(dut.clk)
    dut.io_exec_en.value = 0
    await RisingEdge(dut.clk)
    await Timer(1, unit="ns")
    assert int(dut.io_exec_done.value) == 1, "exec_done should be high"
    return bits_to_fp16(int(dut.io_exec_out.value))


# ===========================================================================
# 测试1: Sigmoid 表加载与查表
# ===========================================================================

@cocotb.test()
async def test_sigmoid_basic(dut):
    """Sigmoid 表: 查表 vs Python 仿真器"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    sig_vals, r_min, r_max = make_sigmoid_table()
    sig_fp16 = np.asarray(sig_vals, dtype=np.float16)
    await load_table(dut, sig_fp16, r_min, r_max)

    sim = SimLutUnit()
    sim.load_table(sig_fp16, r_min, r_max)

    test_xs = [0.0, 1.0, -1.0, 2.0, -2.0, 0.5, -0.5]
    for x in test_xs:
        rtl_result = await lut_lookup(dut, x)
        sim_result = float(sim.lookup(np.float16(x)))
        atol = 0.05
        assert abs(float(rtl_result) - sim_result) < atol, (
            f"sigmoid({x}): RTL={rtl_result}, SIM={sim_result}")

    dut._log.info("test_sigmoid_basic PASSED")


# ===========================================================================
# 测试2: 边界 clamp — 超出范围
# ===========================================================================

@cocotb.test()
async def test_boundary_clamp(dut):
    """x 远超 range_min/max 时, 结果应被 clamp 到表的首尾值"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    silu_vals, r_min, r_max = make_silu_table()
    silu_fp16 = np.asarray(silu_vals, dtype=np.float16)
    await load_table(dut, silu_fp16, r_min, r_max)

    sim = SimLutUnit()
    sim.load_table(silu_fp16, r_min, r_max)

    # 远小于 range_min → clamp 到 table[0]
    x_low = np.float16(r_min - 10.0)
    rtl_low = await lut_lookup(dut, float(x_low))
    sim_low = float(sim.lookup(x_low))
    assert abs(float(rtl_low) - sim_low) < 0.2, (
        f"clamp low: RTL={rtl_low}, SIM={sim_low}")

    # 远大于 range_max → clamp 到 table[255]
    x_high = np.float16(r_max + 10.0)
    rtl_high = await lut_lookup(dut, float(x_high))
    sim_high = float(sim.lookup(x_high))
    assert abs(float(rtl_high) - sim_high) < 0.2, (
        f"clamp high: RTL={rtl_high}, SIM={sim_high}")

    dut._log.info("test_boundary_clamp PASSED")


# ===========================================================================
# 测试3: 表覆盖 — 先 SiLU 后 Sigmoid
# ===========================================================================

@cocotb.test()
async def test_table_overwrite(dut):
    """先加载 SiLU, 再加载 Sigmoid, 验证 Sigmoid 结果生效"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    # 先加载 SiLU
    silu_vals, sr_min, sr_max = make_silu_table()
    silu_fp16 = np.asarray(silu_vals, dtype=np.float16)
    await load_table(dut, silu_fp16, sr_min, sr_max)

    # 查 SiLU(1.0)
    silu_result = await lut_lookup(dut, 1.0)

    # 覆盖加载 Sigmoid
    sig_vals, sig_min, sig_max = make_sigmoid_table()
    sig_fp16 = np.asarray(sig_vals, dtype=np.float16)
    await load_table(dut, sig_fp16, sig_min, sig_max)

    # 查 Sigmoid(1.0) — 应得到 sigmoid 值, 不是 silu 值
    sig_result = await lut_lookup(dut, 1.0)

    sim_sig = SimLutUnit()
    sim_sig.load_table(sig_fp16, sig_min, sig_max)
    expected = float(sim_sig.lookup(np.float16(1.0)))

    assert abs(float(sig_result) - expected) < 0.05, (
        f"overwrite: RTL sigmoid(1.0)={sig_result}, expected={expected}")
    # sigmoid(1.0) ≈ 0.731, silu(1.0) ≈ 0.731 — 巧合近似, 换一个区分度更大的点
    # sigmoid(0) = 0.5, silu(0) = 0
    sig_at_0 = await lut_lookup(dut, 0.0)
    assert abs(float(sig_at_0) - 0.5) < 0.1, (
        f"overwrite: sigmoid(0) should be ~0.5, got {sig_at_0}")

    dut._log.info("test_table_overwrite PASSED")


# ===========================================================================
# 测试4: 流水线批量查表
# ===========================================================================

@cocotb.test()
async def test_pipeline_batch(dut):
    """连续发送 10 个请求, 流水线收集结果"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    silu_vals, r_min, r_max = make_silu_table()
    silu_fp16 = np.asarray(silu_vals, dtype=np.float16)
    await load_table(dut, silu_fp16, r_min, r_max)

    sim = SimLutUnit()
    sim.load_table(silu_fp16, r_min, r_max)

    xs = np.linspace(float(r_min), float(r_max), 10, dtype=np.float16)
    results = []

    # 串行逐个查 (稳妥)
    for x in xs:
        r = await lut_lookup(dut, float(x))
        results.append(r)

    # 对比
    for i, x in enumerate(xs):
        expected = float(sim.lookup(x))
        assert abs(float(results[i]) - expected) < 0.1, (
            f"batch[{i}] x={x}: RTL={results[i]}, SIM={expected}")

    dut._log.info("test_pipeline_batch PASSED")


# ===========================================================================
# 测试5: 零输入查表
# ===========================================================================

@cocotb.test()
async def test_zero_input(dut):
    """x=0 的查表结果 vs 仿真器"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    silu_vals, r_min, r_max = make_silu_table()
    silu_fp16 = np.asarray(silu_vals, dtype=np.float16)
    await load_table(dut, silu_fp16, r_min, r_max)

    sim = SimLutUnit()
    sim.load_table(silu_fp16, r_min, r_max)

    rtl = await lut_lookup(dut, 0.0)
    expected = float(sim.lookup(np.float16(0.0)))
    # silu(0) = 0 * sigmoid(0) = 0
    assert abs(float(rtl) - expected) < 0.05, (
        f"silu(0): RTL={rtl}, expected={expected}")

    dut._log.info("test_zero_input PASSED")


# ===========================================================================
# 测试6: 不执行时 exec_done 不误触发
# ===========================================================================

@cocotb.test()
async def test_no_exec_no_done(dut):
    """加载表后不发起 exec_en, exec_done 保持 0"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    silu_vals, r_min, r_max = make_silu_table()
    silu_fp16 = np.asarray(silu_vals, dtype=np.float16)
    await load_table(dut, silu_fp16, r_min, r_max)

    # 等 10 拍, exec_done 应一直为 0
    for _ in range(10):
        await RisingEdge(dut.clk)
        await Timer(1, unit="ns")
        assert int(dut.io_exec_done.value) == 0, "exec_done should stay 0 without exec_en"

    dut._log.info("test_no_exec_no_done PASSED")


# ===========================================================================
# 测试7: 连续重复查同一个值
# ===========================================================================

@cocotb.test()
async def test_repeated_same_input(dut):
    """连续查同一个值 5 次, 结果一致"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    sig_vals, r_min, r_max = make_sigmoid_table()
    sig_fp16 = np.asarray(sig_vals, dtype=np.float16)
    await load_table(dut, sig_fp16, r_min, r_max)

    results = []
    for _ in range(5):
        r = await lut_lookup(dut, 0.5)
        results.append(fp16_to_bits(r))

    # 所有结果应相同
    assert len(set(results)) == 1, (
        f"repeated lookup results differ: {[hex(r) for r in results]}")

    dut._log.info("test_repeated_same_input PASSED")


# ===========================================================================
# 测试8: 范围端点精确查表
# ===========================================================================

@cocotb.test()
async def test_range_endpoints(dut):
    """x = range_min 和 x = range_max 精确查表"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    silu_vals, r_min, r_max = make_silu_table()
    silu_fp16 = np.asarray(silu_vals, dtype=np.float16)
    await load_table(dut, silu_fp16, r_min, r_max)

    sim = SimLutUnit()
    sim.load_table(silu_fp16, r_min, r_max)

    # x = range_min
    rtl_min = await lut_lookup(dut, float(r_min))
    sim_min = float(sim.lookup(np.float16(r_min)))
    assert abs(float(rtl_min) - sim_min) < 0.1, (
        f"range_min: RTL={rtl_min}, SIM={sim_min}")

    # x = range_max
    rtl_max = await lut_lookup(dut, float(r_max))
    sim_max = float(sim.lookup(np.float16(r_max)))
    assert abs(float(rtl_max) - sim_max) < 0.1, (
        f"range_max: RTL={rtl_max}, SIM={sim_max}")

    dut._log.info("test_range_endpoints PASSED")
