"""Watchdog 扩展 cocotb 测试

覆盖:
  - 连续 reload: 每 50 周期喂狗, 跑 500 周期不超时
  - 不同时刻 reload: 在 counter=200,100,50,10 各喂一次
  - timeout 持续性: 超时后 timeout 保持高直到 reload
  - reload 在 timeout 后立即恢复
  - 连续两次超时: 超时-reload-再超时
  - 复位清除 timeout: 超时后复位应清除
  - reload 持续多周期: 验证只需 1 周期脉冲
  - 每周期都 reload: 计数器始终为 255, 不超时
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge

MAX_VAL = 255  # WatchdogSim width=8


async def reset_dut(dut):
    dut.reset.value = 1
    dut.io_reload.value = 0
    for _ in range(3):
        await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def run_cycles(dut, n):
    for _ in range(n):
        await RisingEdge(dut.clk)


async def reload_once(dut):
    dut.io_reload.value = 1
    await RisingEdge(dut.clk)
    dut.io_reload.value = 0


# ===========================================================================
# 连续 reload: 周期性喂狗不超时
# ===========================================================================

@cocotb.test()
async def test_periodic_reload_no_timeout(dut):
    """每 50 周期喂狗一次, 跑 500 周期不超时"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    for cycle in range(10):
        # 跑 50 周期
        await run_cycles(dut, 50)
        assert int(dut.io_timeout.value) == 0, (
            f"cycle {cycle}: 50 周期后 timeout 应为 0")

        # 喂狗
        await reload_once(dut)

    dut._log.info("test_periodic_reload_no_timeout PASSED (500 cycles)")


# ===========================================================================
# 不同时刻 reload
# ===========================================================================

@cocotb.test()
async def test_reload_at_various_counts(dut):
    """在 counter 不同值时喂狗, 验证计数器重置"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 在不同 counter 值喂狗
    reload_at = [55, 155, 205, 245]  # counter 递减到 200, 100, 50, 10

    for cycles in reload_at:
        await run_cycles(dut, cycles)
        assert int(dut.io_timeout.value) == 0, (
            f"跑 {cycles} 周期后 timeout 应为 0")

        # 喂狗重置到 255
        await reload_once(dut)

    # 最后: 从 255 开始跑 100 周期, 不应超时
    await run_cycles(dut, 100)
    assert int(dut.io_timeout.value) == 0, "最后 100 周期不应超时"

    dut._log.info("test_reload_at_various_counts PASSED")


# ===========================================================================
# timeout 持续性
# ===========================================================================

@cocotb.test()
async def test_timeout_persists_until_reload(dut):
    """超时后 timeout 保持高, 直到 reload 才清除"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 等待超时
    await run_cycles(dut, MAX_VAL)
    assert int(dut.io_timeout.value) == 1, "255 周期后应超时"

    # 超时后继续跑 20 周期, timeout 应持续
    for i in range(20):
        await RisingEdge(dut.clk)
        assert int(dut.io_timeout.value) == 1, (
            f"超时后 +{i+1} 周期: timeout 应持续为 1")

    # reload 清除
    await reload_once(dut)
    await RisingEdge(dut.clk)
    assert int(dut.io_timeout.value) == 0, "reload 后 timeout 应为 0"

    dut._log.info("test_timeout_persists_until_reload PASSED")


# ===========================================================================
# 连续两次超时
# ===========================================================================

@cocotb.test()
async def test_double_timeout_cycle(dut):
    """超时 → reload → 再次超时: 验证 watchdog 可重复工作"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    for cycle in range(2):
        # 等待超时
        await run_cycles(dut, MAX_VAL)
        assert int(dut.io_timeout.value) == 1, (
            f"cycle {cycle}: 应超时")

        # reload 恢复
        await reload_once(dut)
        await RisingEdge(dut.clk)
        assert int(dut.io_timeout.value) == 0, (
            f"cycle {cycle}: reload 后应恢复")

    dut._log.info("test_double_timeout_cycle PASSED")


# ===========================================================================
# 复位清除 timeout
# ===========================================================================

@cocotb.test()
async def test_reset_clears_timeout(dut):
    """超时后执行复位, timeout 应被清除"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 等待超时
    await run_cycles(dut, MAX_VAL)
    assert int(dut.io_timeout.value) == 1, "应超时"

    # 复位
    await reset_dut(dut)
    assert int(dut.io_timeout.value) == 0, "复位后 timeout 应为 0"

    # 复位后 watchdog 仍正常工作
    await run_cycles(dut, 100)
    assert int(dut.io_timeout.value) == 0, "复位后 100 周期不应超时"

    dut._log.info("test_reset_clears_timeout PASSED")


# ===========================================================================
# reload 持续多周期
# ===========================================================================

@cocotb.test()
async def test_reload_held_multiple_cycles(dut):
    """reload 信号保持 5 周期: 功能等同于单周期脉冲"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 跑 200 周期 (counter=55)
    await run_cycles(dut, 200)
    assert int(dut.io_timeout.value) == 0, "200 周期不应超时"

    # 保持 reload 高 5 周期
    dut.io_reload.value = 1
    await run_cycles(dut, 5)
    dut.io_reload.value = 0

    # 从 255 开始, 跑 200 周期不超时
    await run_cycles(dut, 200)
    assert int(dut.io_timeout.value) == 0, "多周期 reload 后应从 255 重新计数"

    dut._log.info("test_reload_held_multiple_cycles PASSED")


# ===========================================================================
# 每周期都 reload
# ===========================================================================

@cocotb.test()
async def test_continuous_reload(dut):
    """reload 持续拉高 300 周期: 计数器始终为 255, 永不超时"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    dut.io_reload.value = 1
    for i in range(300):
        await RisingEdge(dut.clk)
        assert int(dut.io_timeout.value) == 0, (
            f"持续 reload 周期 {i}: timeout 应为 0")

    dut.io_reload.value = 0

    # 停止 reload 后正常倒计时
    await run_cycles(dut, 100)
    assert int(dut.io_timeout.value) == 0, "停止 reload 后 100 周期不应超时"

    dut._log.info("test_continuous_reload PASSED (300 cycles)")


# ===========================================================================
# 恰好在 counter=1 时 reload
# ===========================================================================

@cocotb.test()
async def test_reload_at_last_moment(dut):
    """在 counter=1 (超时前 1 周期) 喂狗, 刚好避免超时"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 跑 254 周期, counter=1
    await run_cycles(dut, 254)
    assert int(dut.io_timeout.value) == 0, "254 周期后 (counter=1) 不应超时"

    # 紧急喂狗
    await reload_once(dut)
    await RisingEdge(dut.clk)
    assert int(dut.io_timeout.value) == 0, "紧急喂狗后不应超时"

    # 再跑 200 周期确认正常
    await run_cycles(dut, 200)
    assert int(dut.io_timeout.value) == 0, "紧急喂狗后 200 周期不应超时"

    dut._log.info("test_reload_at_last_moment PASSED")
