"""BarrierTree cocotb 测试
树形归约同步模块, sim 配置 (numPllus=4)

RTL 端口 (BarrierTreeSim.v):
  io_arrive       : in  [3:0]  — 每 bit 一个 PLLU 到达脉冲
  io_barrierMask  : in  [3:0]  — 参与者掩码
  io_released     : out        — 释放信号 (粘性)
  io_errorTimeout : out        — 超时错误
  io_barrierReset : in         — 多轮同步重置
"""
import sys
import os
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge

# 导入 Python 黄金参考
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..', 'sim'))
from barrier import BarrierUnit

NUM_PLLUS = 4
ALL_MASK = (1 << NUM_PLLUS) - 1
RELEASE_LATENCY = 6


async def reset_dut(dut):
    """复位 DUT 并启动时钟"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    dut.reset.value = 1
    dut.io_arrive.value = 0
    dut.io_barrierMask.value = ALL_MASK
    dut.io_barrierReset.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


@cocotb.test()
async def test_all_arrive_release(dut):
    """4 个 PLLU 全部到达 -> 6 周期后 released=1"""
    await reset_dut(dut)

    # 确认初始状态
    await FallingEdge(dut.clk)
    assert int(dut.io_released.value) == 0, "初始 released 应为 0"
    assert int(dut.io_errorTimeout.value) == 0, "初始 errorTimeout 应为 0"

    # 所有 PLLU 同时到达 (单周期脉冲)
    dut.io_arrive.value = ALL_MASK
    await RisingEdge(dut.clk)
    dut.io_arrive.value = 0  # 脉冲结束

    # 等待 6 个周期
    for i in range(RELEASE_LATENCY):
        await RisingEdge(dut.clk)

    # 检查 released
    await FallingEdge(dut.clk)
    assert int(dut.io_released.value) == 1, \
        f"6 周期后 released 应为 1, 实际 {int(dut.io_released.value)}"
    assert int(dut.io_errorTimeout.value) == 0, "不应超时"
    dut._log.info("test_all_arrive_release PASSED")


@cocotb.test()
async def test_release_latency_exact(dut):
    """精确验证 6 周期延迟: 第 5 周期仍为 0, 第 6 周期变为 1"""
    await reset_dut(dut)

    # 所有 PLLU 同时到达
    dut.io_arrive.value = ALL_MASK
    await RisingEdge(dut.clk)
    dut.io_arrive.value = 0

    # 第 1~5 周期: released 应为 0
    for cycle in range(1, RELEASE_LATENCY):
        await RisingEdge(dut.clk)
        await FallingEdge(dut.clk)
        assert int(dut.io_released.value) == 0, \
            f"第 {cycle} 周期 released 应为 0, 实际 {int(dut.io_released.value)}"

    # 第 6 周期: released 应为 1
    await RisingEdge(dut.clk)
    await FallingEdge(dut.clk)
    assert int(dut.io_released.value) == 1, \
        f"第 6 周期 released 应为 1, 实际 {int(dut.io_released.value)}"

    dut._log.info("test_release_latency_exact PASSED")


@cocotb.test()
async def test_masked_barrier(dut):
    """mask=0b0011, 只等 PLLU 0,1 到达即可释放"""
    await reset_dut(dut)

    mask = 0b0011
    dut.io_barrierMask.value = mask

    await RisingEdge(dut.clk)

    # 只有 PLLU 0 和 1 到达
    dut.io_arrive.value = 0b0011
    await RisingEdge(dut.clk)
    dut.io_arrive.value = 0

    # 等 6 周期
    for _ in range(RELEASE_LATENCY):
        await RisingEdge(dut.clk)

    await FallingEdge(dut.clk)
    assert int(dut.io_released.value) == 1, \
        f"masked barrier: released 应为 1, 实际 {int(dut.io_released.value)}"

    dut._log.info("test_masked_barrier PASSED")


@cocotb.test()
async def test_partial_arrive_no_release(dut):
    """只有部分 PLLU 到达, 不释放 (在合理周期内)"""
    await reset_dut(dut)

    # 只有 PLLU 0 和 2 到达 (mask = 0b1111, 需要全部)
    dut.io_arrive.value = 0b0101
    await RisingEdge(dut.clk)
    dut.io_arrive.value = 0

    # 等待 20 个周期 (远超 6 周期延迟)
    for _ in range(20):
        await RisingEdge(dut.clk)

    await FallingEdge(dut.clk)
    assert int(dut.io_released.value) == 0, \
        f"部分到达不应释放, 实际 released={int(dut.io_released.value)}"

    dut._log.info("test_partial_arrive_no_release PASSED")


@cocotb.test()
async def test_reset_clears_state(dut):
    """barrierReset 后重新计数"""
    await reset_dut(dut)

    # 第一轮: 全部到达
    dut.io_arrive.value = ALL_MASK
    await RisingEdge(dut.clk)
    dut.io_arrive.value = 0

    for _ in range(RELEASE_LATENCY):
        await RisingEdge(dut.clk)

    await FallingEdge(dut.clk)
    assert int(dut.io_released.value) == 1, "第一轮应释放"

    # barrierReset
    dut.io_barrierReset.value = 1
    await RisingEdge(dut.clk)
    dut.io_barrierReset.value = 0

    await FallingEdge(dut.clk)
    assert int(dut.io_released.value) == 0, \
        f"reset 后 released 应为 0, 实际 {int(dut.io_released.value)}"
    assert int(dut.io_errorTimeout.value) == 0, \
        f"reset 后 errorTimeout 应为 0, 实际 {int(dut.io_errorTimeout.value)}"

    # 第二轮: 全部到达 — 应再次正常释放
    dut.io_arrive.value = ALL_MASK
    await RisingEdge(dut.clk)
    dut.io_arrive.value = 0

    for _ in range(RELEASE_LATENCY):
        await RisingEdge(dut.clk)

    await FallingEdge(dut.clk)
    assert int(dut.io_released.value) == 1, \
        f"第二轮应释放, 实际 released={int(dut.io_released.value)}"

    dut._log.info("test_reset_clears_state PASSED")


@cocotb.test()
async def test_vs_python_sim(dut):
    """对比 Python barrier.py 黄金参考行为"""
    await reset_dut(dut)

    # 创建 Python 参考模型 (小 timeout 无关, 我们不测超时)
    ref = BarrierUnit(num_pllus=NUM_PLLUS, timeout_threshold=100_000)

    # 场景: PLLU 逐个到达 (0, 1, 2, 3), 每隔 2 周期
    for pllu_id in range(NUM_PLLUS):
        # RTL: 对应 bit 置 1
        dut.io_arrive.value = 1 << pllu_id
        # Python: arrive
        ref.arrive(pllu_id, 0)

        await RisingEdge(dut.clk)
        dut.io_arrive.value = 0
        ref.tick()

        # 多等一个周期
        await RisingEdge(dut.clk)
        ref.tick()

    # 此时 Python ref 应处于 release_countdown 阶段
    # 继续 tick 直到 Python 释放
    py_released = ref.is_released()
    remaining_ticks = 0
    while not py_released and remaining_ticks < 20:
        ref.tick()
        remaining_ticks += 1
        await RisingEdge(dut.clk)
        py_released = ref.is_released()

    assert py_released, "Python 参考应已释放"

    # 多等几个周期让 RTL 也完成
    for _ in range(10):
        await RisingEdge(dut.clk)

    await FallingEdge(dut.clk)
    rtl_released = int(dut.io_released.value)
    assert rtl_released == 1, \
        f"RTL released={rtl_released}, Python released={py_released} — 应一致"

    # 两者都不应超时
    assert ref.error_barrier_timeout is False, "Python 不应超时"
    assert int(dut.io_errorTimeout.value) == 0, "RTL 不应超时"

    dut._log.info("test_vs_python_sim PASSED")
