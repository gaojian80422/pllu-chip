"""PriorityQueue RTL cocotb 测试

硬件行为:
  - io_k 是 3-bit，实际 k = io_k + 1（0→1, 3→4, 7→8）
  - push：插入排序，维护升序数组，entries[0] 是最小值
  - pop：弹出 entries[0]（最小值），其余前移
  - full：count >= kReg 时忽略 push
  - empty：count == 0 时忽略 pop
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
import struct
import numpy as np
from sim.priority_queue import PriorityQueue as SimPQ


def fp16_to_bits(f):
    """float -> FP16 bit pattern"""
    return struct.unpack('H', struct.pack('e', float(f)))[0]


def bits_to_fp16(b):
    """FP16 bit pattern -> float"""
    return struct.unpack('e', struct.pack('H', b & 0xFFFF))[0]


async def reset_dut(dut, k):
    """复位 DUT，设置 k 值（传实际 k 值，内部转换为 k-1）"""
    dut.io_reset_k.value = 1
    dut.io_k.value = k - 1   # 3-bit: io_k + 1 = k，所以传 k-1
    dut.io_push.value = 0
    dut.io_pop.value = 0
    dut.io_push_value.value = 0
    dut.io_push_index.value = 0
    await RisingEdge(dut.clk)
    dut.io_reset_k.value = 0
    await RisingEdge(dut.clk)


async def push_value(dut, value, index):
    """push 一个值（单周期）"""
    dut.io_push.value = 1
    dut.io_push_value.value = fp16_to_bits(value)
    dut.io_push_index.value = index
    await RisingEdge(dut.clk)
    dut.io_push.value = 0


async def pop_value(dut):
    """pop 一个值，返回 (value, index)"""
    # 读取当前 entries[0]（pop 前的值）
    val = bits_to_fp16(int(dut.io_pop_value.value))
    idx = int(dut.io_pop_index.value)
    dut.io_pop.value = 1
    await RisingEdge(dut.clk)
    dut.io_pop.value = 0
    await RisingEdge(dut.clk)
    return val, idx


@cocotb.test()
async def test_push_pop_basic(dut):
    """push 4 个值, pop 得到升序序列（最小值优先）"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())

    await reset_dut(dut, k=4)

    # push 4 个值: 3.0, 1.0, 4.0, 2.0
    values = [3.0, 1.0, 4.0, 2.0]
    for i, v in enumerate(values):
        await push_value(dut, v, i)
    await RisingEdge(dut.clk)

    # 检查 full 标志
    assert int(dut.io_full.value) == 1, "full 标志应为 1"

    # pop 应得到升序: 1.0, 2.0, 3.0, 4.0
    expected = sorted(values)
    results = []
    for _ in expected:
        val, idx = await pop_value(dut)
        results.append(val)

    # 检查 empty 标志
    assert int(dut.io_empty.value) == 1, "empty 标志应为 1"

    for i, (got, exp) in enumerate(zip(results, expected)):
        assert abs(got - exp) < 0.05, f"pop[{i}]: 期望 {exp}, 得到 {got}"

    dut._log.info(f"test_push_pop_basic 通过，pop 序列: {results}")


@cocotb.test()
async def test_full_ignore(dut):
    """超过 k 个 push 应被忽略"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())

    await reset_dut(dut, k=3)

    # push 5 个值，只有前 3 个被接受（k=3）
    values = [5.0, 2.0, 8.0, 1.0, 9.0]
    for i, v in enumerate(values):
        await push_value(dut, v, i)
    await RisingEdge(dut.clk)

    # pop 3 个，应得到前 3 个值排序后的结果
    expected = sorted(values[:3])  # [2.0, 5.0, 8.0]
    results = []
    for _ in expected:
        val, idx = await pop_value(dut)
        results.append(val)

    for i, (got, exp) in enumerate(zip(results, expected)):
        assert abs(got - exp) < 0.05, f"pop[{i}]: 期望 {exp}, 得到 {got}"

    dut._log.info(f"test_full_ignore 通过，pop 序列: {results}")


@cocotb.test()
async def test_empty_flag(dut):
    """空队列不应 pop"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())

    await reset_dut(dut, k=4)

    # 初始应为空
    assert int(dut.io_empty.value) == 1, "初始 empty 应为 1"

    # push 一个
    await push_value(dut, 3.0, 0)
    await RisingEdge(dut.clk)
    assert int(dut.io_empty.value) == 0, "push 后 empty 应为 0"

    # pop 一个
    val, idx = await pop_value(dut)
    assert abs(val - 3.0) < 0.05, f"pop 期望 3.0，得到 {val}"
    assert int(dut.io_empty.value) == 1, "pop 后 empty 应为 1"

    dut._log.info("test_empty_flag 通过")


@cocotb.test()
async def test_insertion_order(dut):
    """验证插入排序正确性：逆序插入，pop 应得到升序"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())

    await reset_dut(dut, k=8)

    # 逆序插入 8 个值
    values = [8.0, 7.0, 6.0, 5.0, 4.0, 3.0, 2.0, 1.0]
    for i, v in enumerate(values):
        await push_value(dut, v, i)
    await RisingEdge(dut.clk)

    # pop 8 个，应得到升序 1.0..8.0
    expected = list(range(1, 9))
    results = []
    for _ in expected:
        val, idx = await pop_value(dut)
        results.append(val)

    for i, (got, exp) in enumerate(zip(results, expected)):
        assert abs(got - exp) < 0.05, f"pop[{i}]: 期望 {exp}, 得到 {got}"

    dut._log.info(f"test_insertion_order 通过，pop 序列: {results}")


@cocotb.test()
async def test_vs_python_sim(dut):
    """RTL 与 Python 仿真器行为对比

    RTL pop 最小值（升序），Python sim pop 最大值（降序）。
    两者持有相同的 k 个元素，排序后比较应一致。
    """
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())

    K = 4
    sim_pq = SimPQ()
    sim_pq.reset(K)

    # reset RTL
    await reset_dut(dut, k=K)

    # 同时向 RTL 和 Python sim push 相同的值
    # RTL 只保留前 k 个（full 后忽略）
    # Python sim 保留最大的 k 个
    values = [5.5, 2.0, 8.0, 1.5]  # 只 push k=4 个，确保两者一致
    for i, v in enumerate(values):
        sim_pq.push(v, i)
        await push_value(dut, v, i)
    await RisingEdge(dut.clk)

    # 收集 Python sim 的所有值（pop 顺序不同，但集合相同）
    sim_vals = []
    for _ in range(K):
        sv, _ = sim_pq.pop()
        sim_vals.append(float(sv))
    sim_vals_sorted = sorted(sim_vals)

    # 收集 RTL 的所有值（升序）
    rtl_vals = []
    for _ in range(K):
        rv, ri = await pop_value(dut)
        rtl_vals.append(rv)

    # 两者排序后应相同
    for i, (rtl, sim) in enumerate(zip(rtl_vals, sim_vals_sorted)):
        assert abs(rtl - sim) < 0.1, f"排序后[{i}]: RTL={rtl}, SIM={sim}"

    dut._log.info(f"test_vs_python_sim 通过，RTL: {rtl_vals}, SIM sorted: {sim_vals_sorted}")


@cocotb.test()
async def test_reset_clears(dut):
    """reset_k 应清空队列并更新 k"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())

    await reset_dut(dut, k=4)

    # push 3 个
    for i, v in enumerate([1.0, 2.0, 3.0]):
        await push_value(dut, v, i)
    await RisingEdge(dut.clk)
    assert int(dut.io_empty.value) == 0, "push 后不应为空"

    # reset
    await reset_dut(dut, k=2)
    assert int(dut.io_empty.value) == 1, "reset 后应为空"

    # push 3 个，新的 k=2，第 3 个应被忽略
    for i, v in enumerate([5.0, 3.0, 9.0]):
        await push_value(dut, v, i)
    await RisingEdge(dut.clk)

    assert int(dut.io_full.value) == 1, "k=2 push 2 个后应 full"

    expected = [3.0, 5.0]
    for i, exp in enumerate(expected):
        val, _ = await pop_value(dut)
        assert abs(val - exp) < 0.05, f"pop[{i}]: 期望 {exp}, 得到 {val}"

    dut._log.info("test_reset_clears 通过")
