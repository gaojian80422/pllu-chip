"""PriorityQueue 扩展 RTL cocotb 测试

覆盖:
  - 交替 push+pop (插入与弹出交织)
  - 全相同值排序
  - 负数值
  - 大量 push (k=8, push 50 个)
  - 不同 k 值切换
  - 连续 reset 稳定性
  - 随机 30 轮 vs sim
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
import struct
import numpy as np
from sim.priority_queue import PriorityQueue as SimPQ


def fp16_to_bits(f):
    return struct.unpack('H', struct.pack('e', float(f)))[0]


def bits_to_fp16(b):
    return struct.unpack('e', struct.pack('H', b & 0xFFFF))[0]


async def reset_dut(dut, k):
    dut.io_reset_k.value = 1
    dut.io_k.value = k - 1
    dut.io_push.value = 0
    dut.io_pop.value = 0
    dut.io_push_value.value = 0
    dut.io_push_index.value = 0
    await RisingEdge(dut.clk)
    dut.io_reset_k.value = 0
    await RisingEdge(dut.clk)


async def push_value(dut, value, index):
    dut.io_push.value = 1
    dut.io_push_value.value = fp16_to_bits(value)
    dut.io_push_index.value = index
    await RisingEdge(dut.clk)
    dut.io_push.value = 0


async def pop_value(dut):
    val = bits_to_fp16(int(dut.io_pop_value.value))
    idx = int(dut.io_pop_index.value)
    dut.io_pop.value = 1
    await RisingEdge(dut.clk)
    dut.io_pop.value = 0
    await RisingEdge(dut.clk)
    return val, idx


# ===========================================================================
# 交替 push + pop
# ===========================================================================

@cocotb.test()
async def test_interleaved_push_pop(dut):
    """push → pop → push → pop, 验证每次 pop 正确"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    await reset_dut(dut, k=4)

    # push 5.0
    await push_value(dut, 5.0, 0)
    await RisingEdge(dut.clk)

    # pop → 应得 5.0
    val, _ = await pop_value(dut)
    assert abs(val - 5.0) < 0.1, f"pop1: {val}"
    assert int(dut.io_empty.value) == 1

    # push 3.0, 7.0
    await push_value(dut, 3.0, 1)
    await push_value(dut, 7.0, 2)
    await RisingEdge(dut.clk)

    # pop → 3.0 (最小)
    val, _ = await pop_value(dut)
    assert abs(val - 3.0) < 0.1, f"pop2: {val}"

    # push 1.0
    await push_value(dut, 1.0, 3)
    await RisingEdge(dut.clk)

    # pop → 1.0 (新最小)
    val, _ = await pop_value(dut)
    assert abs(val - 1.0) < 0.1, f"pop3: {val}"

    # pop → 7.0 (剩余)
    val, _ = await pop_value(dut)
    assert abs(val - 7.0) < 0.1, f"pop4: {val}"

    assert int(dut.io_empty.value) == 1
    dut._log.info("test_interleaved_push_pop PASSED")


# ===========================================================================
# 全相同值
# ===========================================================================

@cocotb.test()
async def test_all_same_values(dut):
    """push 4 个相同值, pop 应得 4 个相同值"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    await reset_dut(dut, k=4)

    for i in range(4):
        await push_value(dut, 5.0, i)
    await RisingEdge(dut.clk)

    assert int(dut.io_full.value) == 1

    for i in range(4):
        val, _ = await pop_value(dut)
        assert abs(val - 5.0) < 0.1, f"pop[{i}]: {val}"

    assert int(dut.io_empty.value) == 1
    dut._log.info("test_all_same_values PASSED")


# ===========================================================================
# 负数
# ===========================================================================

@cocotb.test()
async def test_negative_values(dut):
    """push 负数, pop 应得升序 (最小负数优先)"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    await reset_dut(dut, k=4)

    values = [-1.0, -5.0, -2.0, -8.0]
    for i, v in enumerate(values):
        await push_value(dut, v, i)
    await RisingEdge(dut.clk)

    expected = sorted(values)  # [-8, -5, -2, -1]
    for i, exp in enumerate(expected):
        val, _ = await pop_value(dut)
        assert abs(val - exp) < 0.1, f"pop[{i}]: 期望 {exp}, 得到 {val}"

    dut._log.info("test_negative_values PASSED")


# ===========================================================================
# 混合正负
# ===========================================================================

@cocotb.test()
async def test_mixed_sign_values(dut):
    """正负混合, 验证排序"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    await reset_dut(dut, k=8)

    values = [3.0, -1.0, 0.0, -5.0, 2.0, -3.0, 4.0, -2.0]
    for i, v in enumerate(values):
        await push_value(dut, v, i)
    await RisingEdge(dut.clk)

    expected = sorted(values)
    for i, exp in enumerate(expected):
        val, _ = await pop_value(dut)
        assert abs(val - exp) < 0.1, f"pop[{i}]: 期望 {exp}, 得到 {val}"

    dut._log.info("test_mixed_sign_values PASSED")


# ===========================================================================
# 大量 push (超出 k)
# ===========================================================================

@cocotb.test()
async def test_many_pushes(dut):
    """k=4, push 20 个值, 只保留前 4 个"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    await reset_dut(dut, k=4)

    rng = np.random.default_rng(42)
    values = rng.uniform(-10, 10, size=20).astype(np.float16)

    for i, v in enumerate(values):
        await push_value(dut, float(v), i % 256)
    await RisingEdge(dut.clk)

    # full 后忽略, 所以只有前 4 个
    expected = sorted(values[:4].astype(float))
    for i, exp in enumerate(expected):
        val, _ = await pop_value(dut)
        assert abs(val - exp) < 0.5, f"pop[{i}]: 期望 {exp:.2f}, 得到 {val:.2f}"

    dut._log.info("test_many_pushes PASSED")


# ===========================================================================
# 不同 k 值
# ===========================================================================

@cocotb.test()
async def test_different_k_values(dut):
    """测试 k=1, 2, 4, 8"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())

    for k in [1, 2, 4, 8]:
        await reset_dut(dut, k=k)

        values = list(range(k, 0, -1))  # [k, k-1, ..., 1]
        for i, v in enumerate(values):
            await push_value(dut, float(v), i)
        await RisingEdge(dut.clk)

        assert int(dut.io_full.value) == 1, f"k={k}: full 应为 1"

        expected = sorted(values)
        for i, exp in enumerate(expected):
            val, _ = await pop_value(dut)
            assert abs(val - exp) < 0.1, \
                f"k={k} pop[{i}]: 期望 {exp}, 得到 {val}"

        assert int(dut.io_empty.value) == 1, f"k={k}: empty 应为 1"

    dut._log.info("test_different_k_values PASSED (k=1,2,4,8)")


# ===========================================================================
# 连续 reset
# ===========================================================================

@cocotb.test()
async def test_consecutive_resets(dut):
    """连续 reset 3 次, 验证状态干净"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())

    for k in [3, 5, 2]:
        await reset_dut(dut, k=k)
        assert int(dut.io_empty.value) == 1, f"k={k}: reset 后应为空"

        await push_value(dut, 42.0, 0)
        await RisingEdge(dut.clk)
        assert int(dut.io_empty.value) == 0

    # 最终 reset 清空
    await reset_dut(dut, k=4)
    assert int(dut.io_empty.value) == 1

    dut._log.info("test_consecutive_resets PASSED")


# ===========================================================================
# 索引保持
# ===========================================================================

@cocotb.test()
async def test_index_preserved(dut):
    """push 时 index 随值一起存储, pop 时正确返回"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    await reset_dut(dut, k=4)

    # (value, index) 对
    pairs = [(5.0, 100), (1.0, 200), (3.0, 300), (2.0, 400)]
    for v, idx in pairs:
        await push_value(dut, v, idx)
    await RisingEdge(dut.clk)

    # pop 升序: 1.0(200), 2.0(400), 3.0(300), 5.0(100)
    expected = [(1.0, 200), (2.0, 400), (3.0, 300), (5.0, 100)]
    for i, (exp_val, exp_idx) in enumerate(expected):
        val, idx = await pop_value(dut)
        assert abs(val - exp_val) < 0.1, f"pop[{i}] value: {val} vs {exp_val}"
        assert idx == exp_idx, f"pop[{i}] index: {idx} vs {exp_idx}"

    dut._log.info("test_index_preserved PASSED")


# ===========================================================================
# 随机 30 轮
# ===========================================================================

@cocotb.test()
async def test_random_30_rounds(dut):
    """30 轮随机 push+pop, 对比排序结果"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())

    rng = np.random.default_rng(2024)

    for trial in range(30):
        k = int(rng.integers(1, 9))
        await reset_dut(dut, k=k)

        n = int(rng.integers(k, k + 5))  # push k ~ k+4 个
        values = rng.uniform(-50, 50, size=n).astype(np.float16)

        for i, v in enumerate(values):
            await push_value(dut, float(v), i)
        await RisingEdge(dut.clk)

        # RTL pop (升序, 前 k 个)
        rtl_vals = []
        for _ in range(k):
            val, _ = await pop_value(dut)
            rtl_vals.append(val)

        # 参考: 前 k 个值排序
        expected = sorted(values[:k].astype(float))

        for i in range(k):
            assert abs(rtl_vals[i] - expected[i]) < 0.5, (
                f"trial={trial} k={k} pop[{i}]: RTL={rtl_vals[i]:.2f}, "
                f"expected={expected[i]:.2f}")

    dut._log.info("test_random_30_rounds PASSED")
