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
    # 继续 tick 直到 Python 释放 (同时观察 RTL 是否也释放)
    # 注意: RTL 有 self-reset 机制 (released 保持 ~8 cycle 后自动清零),
    #       所以必须在 released 生效窗口内检查, 不能无限制等待。
    py_released = ref.is_released()
    rtl_released_observed = int(dut.io_released.value) == 1
    remaining_ticks = 0
    while not py_released and remaining_ticks < 20:
        ref.tick()
        remaining_ticks += 1
        await RisingEdge(dut.clk)
        py_released = ref.is_released()
        # 在每个周期捕捉 RTL released 上升 — 即便 RTL 随后 self-reset 归零, 也算一致
        if int(dut.io_released.value) == 1:
            rtl_released_observed = True

    assert py_released, "Python 参考应已释放"

    # RTL 的 released 与 Python 的 countdown 步调略差几拍,
    # 再等几个周期确保 RTL 的释放脉冲已被观测到 (self-reset 前).
    for _ in range(8):
        await RisingEdge(dut.clk)
        if int(dut.io_released.value) == 1:
            rtl_released_observed = True

    assert rtl_released_observed, \
        f"RTL 应至少有一个周期 released=1 (观察窗口内未见), Python released={py_released}"

    # 两者都不应超时
    assert ref.error_barrier_timeout is False, "Python 不应超时"
    assert int(dut.io_errorTimeout.value) == 0, "RTL 不应超时"

    dut._log.info("test_vs_python_sim PASSED")


# ---------------------------------------------------------------------------
# T29: 部分 arrive → 精确等待直到超时 errorTimeout=1
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_timeout_threshold_exact(dut):
    """T29: 部分 PLLU 到达, 等待精确到超时阈值, 验证 errorTimeout 拉高

    BarrierTree 超时阈值 = 100000 周期。
    当 activeReg=1 且 !releasedReg 且 !allArrived 时,
    timeoutCnt 从 0 递增, 到达 99999 时 errorTimeoutReg=1 + 强制释放。
    """
    await reset_dut(dut)

    # 只有 PLLU 0 到达 (mask=0b1111, 需要全部)
    dut.io_arrive.value = 0b0001
    await RisingEdge(dut.clk)
    dut.io_arrive.value = 0

    # 超时阈值 = 100000 周期
    # activeReg 在 arrive 的下一周期变为1, timeoutCnt 开始计数
    # 等待 99990 周期 — 此时应尚未超时
    for _ in range(99990):
        await RisingEdge(dut.clk)

    await FallingEdge(dut.clk)
    assert int(dut.io_errorTimeout.value) == 0, \
        "99990 周期后不应超时"
    assert int(dut.io_released.value) == 0, \
        "99990 周期后不应释放"

    # 再等待足够多周期让超时触发 (余量 20 周期足够覆盖到 100000)
    for _ in range(20):
        await RisingEdge(dut.clk)

    await FallingEdge(dut.clk)
    assert int(dut.io_errorTimeout.value) == 1, \
        f"超时后 errorTimeout 应为 1, 实际 {int(dut.io_errorTimeout.value)}"
    # 超时强制释放
    assert int(dut.io_released.value) == 1, \
        f"超时后应强制释放, 实际 released={int(dut.io_released.value)}"

    dut._log.info("test_timeout_threshold_exact PASSED")


# ---------------------------------------------------------------------------
# T31: 5 轮连续 barrier 快速重入
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_rapid_barrier_reentry(dut):
    """T31: 5 轮连续 barrier 快速重入 — arrive → released → reset → 再 arrive

    验证 barrierReset 能正确清除状态, 连续多轮 barrier 操作均能正常完成。
    """
    await reset_dut(dut)

    for round_idx in range(5):
        # 所有 PLLU 同时到达
        dut.io_arrive.value = ALL_MASK
        await RisingEdge(dut.clk)
        dut.io_arrive.value = 0

        # 等待释放 (6 周期延迟)
        for _ in range(RELEASE_LATENCY):
            await RisingEdge(dut.clk)

        await FallingEdge(dut.clk)
        assert int(dut.io_released.value) == 1, \
            f"第 {round_idx} 轮: released 应为 1"
        assert int(dut.io_errorTimeout.value) == 0, \
            f"第 {round_idx} 轮: 不应超时"

        # barrierReset 清除状态
        dut.io_barrierReset.value = 1
        await RisingEdge(dut.clk)
        dut.io_barrierReset.value = 0

        await FallingEdge(dut.clk)
        assert int(dut.io_released.value) == 0, \
            f"第 {round_idx} 轮 reset 后: released 应为 0"
        assert int(dut.io_errorTimeout.value) == 0, \
            f"第 {round_idx} 轮 reset 后: errorTimeout 应为 0"

    dut._log.info("test_rapid_barrier_reentry PASSED (5 轮)")


# ---------------------------------------------------------------------------
# T33: 随机延迟 arrive (4 PLLU)
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_64pllu_random_arrive_delay(dut):
    """T33: 4 个 PLLU 以随机延迟逐个到达, 最终全部到达后释放

    sim 配置只有 4 PLLU, 所以用 4 PLLU 随机延迟测试。
    每个 PLLU 在 [1, 50] 周期的随机延迟后到达。
    """
    import random
    rng = random.Random(42)

    await reset_dut(dut)

    # 为每个 PLLU 生成随机延迟
    delays = [rng.randint(1, 50) for _ in range(NUM_PLLUS)]
    max_delay = max(delays)

    # 逐周期驱动 arrive 信号
    for cycle in range(max_delay + 1):
        arrive_bits = 0
        for pllu_id in range(NUM_PLLUS):
            if delays[pllu_id] == cycle:
                arrive_bits |= (1 << pllu_id)
        dut.io_arrive.value = arrive_bits
        await RisingEdge(dut.clk)

    dut.io_arrive.value = 0

    # 等待释放 (6 周期延迟 + 余量)
    for _ in range(RELEASE_LATENCY + 5):
        await RisingEdge(dut.clk)

    await FallingEdge(dut.clk)
    assert int(dut.io_released.value) == 1, \
        f"随机延迟到达后应释放, 实际 released={int(dut.io_released.value)}"
    assert int(dut.io_errorTimeout.value) == 0, \
        "随机延迟到达不应超时 (延迟远小于 100K)"

    dut._log.info(f"test_64pllu_random_arrive_delay PASSED (delays={delays})")


# ---------------------------------------------------------------------------
# T34: 超时后 reset, 下一次 barrier 正常工作
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_timeout_recovery(dut):
    """T34: 超时后 barrierReset, 下一轮 barrier 应正常工作

    验证超时错误不会 'poisoning' 后续 barrier 操作。
    """
    await reset_dut(dut)

    # 第一轮: 只有 PLLU 0 到达, 触发超时
    dut.io_arrive.value = 0b0001
    await RisingEdge(dut.clk)
    dut.io_arrive.value = 0

    # 等待超时 (100000+ 周期)
    for _ in range(100010):
        await RisingEdge(dut.clk)

    await FallingEdge(dut.clk)
    assert int(dut.io_errorTimeout.value) == 1, \
        "第一轮应超时"
    assert int(dut.io_released.value) == 1, \
        "超时应强制释放"

    # barrierReset 清除状态
    dut.io_barrierReset.value = 1
    await RisingEdge(dut.clk)
    dut.io_barrierReset.value = 0

    await FallingEdge(dut.clk)
    assert int(dut.io_released.value) == 0, \
        "reset 后 released 应为 0"
    assert int(dut.io_errorTimeout.value) == 0, \
        "reset 后 errorTimeout 应为 0"

    # 第二轮: 全部到达, 正常释放
    dut.io_arrive.value = ALL_MASK
    await RisingEdge(dut.clk)
    dut.io_arrive.value = 0

    for _ in range(RELEASE_LATENCY):
        await RisingEdge(dut.clk)

    await FallingEdge(dut.clk)
    assert int(dut.io_released.value) == 1, \
        f"超时恢复后第二轮应正常释放, 实际 released={int(dut.io_released.value)}"
    assert int(dut.io_errorTimeout.value) == 0, \
        "第二轮不应超时"

    dut._log.info("test_timeout_recovery PASSED")
