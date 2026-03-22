# test/cocotb_tests/test_watchdog.py
"""WatchdogSim cocotb验证测试

RTL端口 (来自WatchdogSim.v, SpinalHDL生成):
  io_reload  — in  Bool  — 高有效喂狗信号
  io_timeout — out Bool  — 计数器归零时拉高
  clk        — 时钟
  reset      — 高有效同步复位

使用 WatchdogSim (width=8, maxVal=255) 进行测试，
避免 width=29 需要 2^29 ≈ 537M 周期才能超时。
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge


# ---------------------------------------------------------------------------
# 本地辅助函数
# ---------------------------------------------------------------------------

async def reset_dut(dut):
    """高有效复位：拉高 reset 3周期后释放"""
    dut.reset.value = 1
    dut.io_reload.value = 0
    for _ in range(3):
        await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


# ---------------------------------------------------------------------------
# 测试1: 正常喂狗→不超时
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_normal_reload(dut):
    """运行100周期后喂狗→不超时"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 运行100周期，不喂狗（WatchdogSim width=8, maxVal=255，100周期不会超时）
    dut.io_reload.value = 0
    for _ in range(100):
        await RisingEdge(dut.clk)

    # 此时 timeout 应为0（计数器从255递减到155，还未归零）
    assert int(dut.io_timeout.value) == 0, \
        f"100周期后（计数器约为155）timeout应为0，实际={int(dut.io_timeout.value)}"

    # 喂狗：拉高 reload 一周期
    dut.io_reload.value = 1
    await RisingEdge(dut.clk)
    dut.io_reload.value = 0

    # 等一周期让计数器重载
    await RisingEdge(dut.clk)

    # 再运行100周期，timeout 仍应为0
    for _ in range(100):
        await RisingEdge(dut.clk)

    assert int(dut.io_timeout.value) == 0, \
        f"喂狗后再运行100周期 timeout应为0，实际={int(dut.io_timeout.value)}"


# ---------------------------------------------------------------------------
# 测试2: 不喂狗→计数到0→timeout拉高
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_timeout_fires(dut):
    """不喂狗→计数到0→timeout拉高。width=8, maxVal=255周期"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 复位后计数器=255，不喂狗，等待255周期让计数器递减到0
    dut.io_reload.value = 0
    for _ in range(255):
        await RisingEdge(dut.clk)

    # 计数器此时应为0，timeout应拉高
    assert int(dut.io_timeout.value) == 1, \
        f"255周期后 timeout应为1，实际={int(dut.io_timeout.value)}"

    # 继续等待：计数器在0时不再递减，timeout持续拉高
    await RisingEdge(dut.clk)
    assert int(dut.io_timeout.value) == 1, \
        f"超时后 timeout应持续为1，实际={int(dut.io_timeout.value)}"


# ---------------------------------------------------------------------------
# 测试3: 接近超时时喂狗→计数器重置→不超时
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_reload_resets_counter(dut):
    """接近超时时喂狗→计数器重置→不超时"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 等待250周期，计数器递减到约5（255-250=5），接近超时
    dut.io_reload.value = 0
    for _ in range(250):
        await RisingEdge(dut.clk)

    # 此时 timeout 应仍为0（计数器=5）
    assert int(dut.io_timeout.value) == 0, \
        f"250周期后 timeout应为0（计数器=5），实际={int(dut.io_timeout.value)}"

    # 在超时前喂狗，重置计数器到255
    dut.io_reload.value = 1
    await RisingEdge(dut.clk)
    dut.io_reload.value = 0

    # 再运行100周期：计数器从255递减到155，不超时
    for _ in range(100):
        await RisingEdge(dut.clk)

    assert int(dut.io_timeout.value) == 0, \
        f"喂狗重置后再运行100周期 timeout应为0，实际={int(dut.io_timeout.value)}"


# ---------------------------------------------------------------------------
# 测试4: 复位后计数器立即开始递减，不超时
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_counter_decrements(dut):
    """复位后计数器立即开始递减，不超时"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 复位释放后计数器=255，timeout应为0
    dut.io_reload.value = 0
    assert int(dut.io_timeout.value) == 0, \
        f"复位后 timeout应立即为0，实际={int(dut.io_timeout.value)}"

    # 运行10周期，验证计数器在递减（未超时）
    for i in range(10):
        await RisingEdge(dut.clk)
        assert int(dut.io_timeout.value) == 0, \
            f"第{i+1}周期 timeout应为0，实际={int(dut.io_timeout.value)}"

    # 运行到第128周期，计数器约为127，仍不超时
    for _ in range(118):
        await RisingEdge(dut.clk)

    assert int(dut.io_timeout.value) == 0, \
        f"128周期后（计数器约127） timeout应为0，实际={int(dut.io_timeout.value)}"


# ---------------------------------------------------------------------------
# T92: 精确超时周期验证
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_exact_timeout_cycles(dut):
    """T92: 精确超时周期验证

    WatchdogSim width=8, maxVal=255。
    复位后计数器=255, 每周期减1, 第255周期时计数器=0, timeout拉高。

    精确验证:
      - 第254周期: timeout=0 (计数器=1)
      - 第255周期: timeout=1 (计数器=0)
    """
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    dut.io_reload.value = 0

    # 运行 254 周期, 计数器应为 255-254=1, timeout=0
    for _ in range(254):
        await RisingEdge(dut.clk)

    timeout_at_254 = int(dut.io_timeout.value)
    assert timeout_at_254 == 0, (
        f"第254周期(计数器=1) timeout应为0, 实际={timeout_at_254}"
    )

    # 再运行 1 周期 (总计255), 计数器=0, timeout=1
    await RisingEdge(dut.clk)

    timeout_at_255 = int(dut.io_timeout.value)
    assert timeout_at_255 == 1, (
        f"第255周期(计数器=0) timeout应为1, 实际={timeout_at_255}"
    )

    # 验证: timeout 后喂狗可以清除超时
    dut.io_reload.value = 1
    await RisingEdge(dut.clk)
    dut.io_reload.value = 0
    await RisingEdge(dut.clk)

    # 喂狗后 timeout 应回到 0 (计数器重载为255)
    timeout_after_reload = int(dut.io_timeout.value)
    assert timeout_after_reload == 0, (
        f"喂狗后 timeout应回到0, 实际={timeout_after_reload}"
    )

    # 再次验证: 运行 10 周期不超时
    for _ in range(10):
        await RisingEdge(dut.clk)
    assert int(dut.io_timeout.value) == 0, \
        "喂狗重载后10周期 timeout应为0"

    cocotb.log.info("test_exact_timeout_cycles PASSED")
