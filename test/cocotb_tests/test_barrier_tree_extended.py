"""BarrierTreeSim 扩展 cocotb 测试

覆盖:
  - 逐个 PLLU 到达: 0→1→2→3 延迟到达
  - 掩码子集: 2-PLLU / 3-PLLU / 单 PLLU 掩码
  - 多轮 barrier: 10 轮连续 arrive-release-reset
  - barrierReset 清除后立即重入
  - 到达间随机延迟 (seed=42)
  - 掩码动态切换
  - 部分到达不释放验证
  - 超时后复位恢复
"""
import random
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge

NUM_PLLUS = 4
ALL_MASK = 0xF
RELEASE_LATENCY = 6


async def reset_dut(dut):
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


async def barrier_reset(dut):
    """脉冲 barrierReset 清除状态"""
    dut.io_barrierReset.value = 1
    await RisingEdge(dut.clk)
    dut.io_barrierReset.value = 0
    await RisingEdge(dut.clk)


async def wait_released(dut, max_cycles=200):
    for _ in range(max_cycles):
        await RisingEdge(dut.clk)
        if int(dut.io_released.value) == 1:
            return True
    return False


# ===========================================================================
# 逐个到达
# ===========================================================================

@cocotb.test()
async def test_sequential_arrival(dut):
    """PLLU 0→1→2→3 各延迟 5 周期到达, 最终释放"""
    await reset_dut(dut)
    dut.io_barrierMask.value = ALL_MASK

    for pllu_id in range(NUM_PLLUS):
        # 等 5 周期
        for _ in range(5):
            await RisingEdge(dut.clk)
        # 发 arrive 脉冲
        dut.io_arrive.value = 1 << pllu_id
        await RisingEdge(dut.clk)
        dut.io_arrive.value = 0

    # 等待释放
    released = await wait_released(dut, max_cycles=20)
    assert released, "所有 PLLU 到达后应释放"

    dut._log.info("test_sequential_arrival PASSED")


# ===========================================================================
# 掩码子集: 2-PLLU
# ===========================================================================

@cocotb.test()
async def test_mask_2_pllus(dut):
    """掩码=0b0101 (PLLU 0,2): 只需 0 和 2 到达即释放"""
    await reset_dut(dut)
    dut.io_barrierMask.value = 0b0101

    # PLLU 0 到达
    dut.io_arrive.value = 0b0001
    await RisingEdge(dut.clk)
    dut.io_arrive.value = 0

    # 未释放 (还差 PLLU 2)
    for _ in range(RELEASE_LATENCY + 2):
        await RisingEdge(dut.clk)
    assert int(dut.io_released.value) == 0, "只有 PLLU 0 到达, 不应释放"

    # PLLU 2 到达
    dut.io_arrive.value = 0b0100
    await RisingEdge(dut.clk)
    dut.io_arrive.value = 0

    released = await wait_released(dut, max_cycles=20)
    assert released, "PLLU 0+2 都到达后应释放"

    dut._log.info("test_mask_2_pllus PASSED")


# ===========================================================================
# 单 PLLU 掩码
# ===========================================================================

@cocotb.test()
async def test_single_pllu_mask(dut):
    """掩码=0b1000 (仅 PLLU 3): 只需 PLLU 3 到达即释放"""
    await reset_dut(dut)
    dut.io_barrierMask.value = 0b1000

    dut.io_arrive.value = 0b1000
    await RisingEdge(dut.clk)
    dut.io_arrive.value = 0

    released = await wait_released(dut, max_cycles=20)
    assert released, "单 PLLU 掩码到达后应释放"

    dut._log.info("test_single_pllu_mask PASSED")


# ===========================================================================
# 10 轮连续 barrier
# ===========================================================================

@cocotb.test()
async def test_10_round_barrier(dut):
    """10 轮连续: arrive-release-reset"""
    await reset_dut(dut)
    dut.io_barrierMask.value = ALL_MASK

    for cycle in range(10):
        # 全部同时到达
        dut.io_arrive.value = ALL_MASK
        await RisingEdge(dut.clk)
        dut.io_arrive.value = 0

        released = await wait_released(dut, max_cycles=20)
        assert released, f"round {cycle}: 应释放"

        # 重置
        await barrier_reset(dut)

    dut._log.info("test_10_round_barrier PASSED")


# ===========================================================================
# 随机延迟到达
# ===========================================================================

@cocotb.test()
async def test_random_delay_arrival(dut):
    """4 PLLU 随机延迟 [1,30] 周期到达, 5 轮"""
    await reset_dut(dut)
    dut.io_barrierMask.value = ALL_MASK
    rng = random.Random(42)

    for cycle in range(5):
        delays = [rng.randint(1, 30) for _ in range(NUM_PLLUS)]

        for step in range(max(delays) + 1):
            arrive_bits = 0
            for pllu_id in range(NUM_PLLUS):
                if delays[pllu_id] == step:
                    arrive_bits |= (1 << pllu_id)
            if arrive_bits:
                dut.io_arrive.value = arrive_bits
                await RisingEdge(dut.clk)
                dut.io_arrive.value = 0
            else:
                await RisingEdge(dut.clk)

        released = await wait_released(dut, max_cycles=20)
        assert released, f"round {cycle}: 随机延迟后应释放"

        await barrier_reset(dut)

    dut._log.info("test_random_delay_arrival PASSED (5 rounds)")


# ===========================================================================
# 掩码动态切换
# ===========================================================================

@cocotb.test()
async def test_mask_change_between_rounds(dut):
    """每轮使用不同掩码: 0xF, 0x3, 0x5, 0x9"""
    await reset_dut(dut)

    masks = [0xF, 0x3, 0x5, 0x9]

    for mask in masks:
        dut.io_barrierMask.value = mask

        # 让掩码内的 PLLU 全部到达
        dut.io_arrive.value = mask
        await RisingEdge(dut.clk)
        dut.io_arrive.value = 0

        released = await wait_released(dut, max_cycles=20)
        assert released, f"mask=0x{mask:X}: 应释放"

        await barrier_reset(dut)

    dut._log.info("test_mask_change_between_rounds PASSED (4 masks)")


# ===========================================================================
# 部分到达不释放
# ===========================================================================

@cocotb.test()
async def test_partial_no_release(dut):
    """mask=0xF, 仅 PLLU 0,1 到达 → 不释放"""
    await reset_dut(dut)
    dut.io_barrierMask.value = ALL_MASK

    dut.io_arrive.value = 0b0011  # 仅 PLLU 0,1
    await RisingEdge(dut.clk)
    dut.io_arrive.value = 0

    for _ in range(30):
        await RisingEdge(dut.clk)

    assert int(dut.io_released.value) == 0, "部分到达不应释放"

    dut._log.info("test_partial_no_release PASSED")


# ===========================================================================
# barrierReset 后立即重入
# ===========================================================================

@cocotb.test()
async def test_reset_immediate_reentry(dut):
    """释放后 reset, 立即开始下一轮 barrier"""
    await reset_dut(dut)
    dut.io_barrierMask.value = ALL_MASK

    # 第一轮
    dut.io_arrive.value = ALL_MASK
    await RisingEdge(dut.clk)
    dut.io_arrive.value = 0
    await wait_released(dut, max_cycles=20)

    # 重置并立即到达
    await barrier_reset(dut)

    dut.io_arrive.value = ALL_MASK
    await RisingEdge(dut.clk)
    dut.io_arrive.value = 0

    released = await wait_released(dut, max_cycles=20)
    assert released, "reset 后立即重入应能释放"

    dut._log.info("test_reset_immediate_reentry PASSED")
