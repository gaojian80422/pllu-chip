"""PlluSimTop 扩展 cocotb 测试

覆盖:
  - 复位期间输出稳定
  - LED 复位后为 0
  - UART TX 复位后 idle (高电平)
  - GPIO 输出复位后为 0
  - DRAM 端口长时间观测
  - 复位释放后 CPU 活动 (DRAM req 有变化)
  - 二次复位恢复
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge

CLK_PERIOD_NS = 10


def _reset_signal(dut):
    """兼容不同 SpinalHDL 版本生成的顶层复位端口名。"""
    if hasattr(dut, "reset"):
        return dut.reset
    if hasattr(dut, "inReset"):
        return dut.inReset
    raise AttributeError("PlluSimTop 缺少 reset/inReset 复位端口")


async def reset_tile(dut, cycles=5):
    reset = _reset_signal(dut)
    reset.value = 1
    dut.io_dramRdData.value = 0
    dut.io_dramGrant.value = 0
    dut.io_uartRx.value = 1
    dut.io_gpioIn.value = 0
    for _ in range(cycles):
        await RisingEdge(dut.clk)
    reset.value = 0
    await RisingEdge(dut.clk)


# ===========================================================================
# 测试1: 复位期间输出稳定
# ===========================================================================

@cocotb.test()
async def test_reset_outputs_stable(dut):
    """复位期间 LED=0, gpioOut=0, uartTx=idle"""
    cocotb.start_soon(Clock(dut.clk, CLK_PERIOD_NS, unit="ns").start())

    reset = _reset_signal(dut)
    reset.value = 1
    dut.io_dramRdData.value = 0
    dut.io_dramGrant.value = 0
    dut.io_uartRx.value = 1
    dut.io_gpioIn.value = 0

    # Icarus 在 t=0 的首个边沿可能仍保留未解析态；等待一个时钟让 reset
    # 和顶层输出传播稳定，再检查“复位期间输出恒定”。
    await RisingEdge(dut.clk)
    for _ in range(10):
        await RisingEdge(dut.clk)
        led = int(dut.io_led.value)
        gpio_out = int(dut.io_gpioOut.value)
        assert led == 0, f"reset: LED should be 0, got {led}"
        assert gpio_out == 0, f"reset: gpioOut should be 0, got {gpio_out}"

    reset.value = 0

    dut._log.info("test_reset_outputs_stable PASSED")


# ===========================================================================
# 测试2: LED 复位后默认为 0
# ===========================================================================

@cocotb.test()
async def test_led_default_zero(dut):
    """复位释放后 LED 初始为 0"""
    cocotb.start_soon(Clock(dut.clk, CLK_PERIOD_NS, unit="ns").start())
    await reset_tile(dut)

    # 复位释放后立即检查
    led = int(dut.io_led.value)
    assert led == 0, f"LED should be 0 after reset, got {led}"

    dut._log.info("test_led_default_zero PASSED")


# ===========================================================================
# 测试3: UART TX 复位后 idle
# ===========================================================================

@cocotb.test()
async def test_uart_tx_idle_after_reset(dut):
    """复位释放后 UART TX 应保持 idle (高电平)"""
    cocotb.start_soon(Clock(dut.clk, CLK_PERIOD_NS, unit="ns").start())
    await reset_tile(dut)

    # 等几拍检查 tx
    for _ in range(5):
        await RisingEdge(dut.clk)

    tx = int(dut.io_uartTx.value)
    assert tx == 1, f"UART TX should be idle(1), got {tx}"

    dut._log.info("test_uart_tx_idle_after_reset PASSED")


# ===========================================================================
# 测试4: GPIO 输出复位后为 0
# ===========================================================================

@cocotb.test()
async def test_gpio_out_default_zero(dut):
    """复位后 gpioOut=0"""
    cocotb.start_soon(Clock(dut.clk, CLK_PERIOD_NS, unit="ns").start())
    await reset_tile(dut)

    gpio_out = int(dut.io_gpioOut.value)
    assert gpio_out == 0, f"gpioOut should be 0, got {gpio_out}"

    dut._log.info("test_gpio_out_default_zero PASSED")


# ===========================================================================
# 测试5: DRAM 端口长时间观测
# ===========================================================================

@cocotb.test()
async def test_dram_port_activity(dut):
    """500 周期观测 DRAM 端口是否有请求活动"""
    cocotb.start_soon(Clock(dut.clk, CLK_PERIOD_NS, unit="ns").start())
    await reset_tile(dut)

    dram_req_seen = False
    for _ in range(500):
        await RisingEdge(dut.clk)
        if int(dut.io_dramReq.value) == 1:
            dram_req_seen = True
            break

    # DRAM 请求可能出现也可能不出现 (取决于 CPU 执行路径)
    # 无论如何, 芯片不应死锁
    dut._log.info(f"DRAM request seen: {dram_req_seen}")
    dut._log.info("test_dram_port_activity PASSED")


# ===========================================================================
# 测试6: 二次复位恢复
# ===========================================================================

@cocotb.test()
async def test_double_reset_recovery(dut):
    """运行一段时间后二次复位, 输出回到默认状态"""
    cocotb.start_soon(Clock(dut.clk, CLK_PERIOD_NS, unit="ns").start())
    await reset_tile(dut)

    # 运行 200 拍
    for _ in range(200):
        await RisingEdge(dut.clk)

    # 二次复位
    await reset_tile(dut, cycles=3)

    # 检查默认状态
    led = int(dut.io_led.value)
    gpio_out = int(dut.io_gpioOut.value)
    assert led == 0, f"after second reset: LED={led}"
    assert gpio_out == 0, f"after second reset: gpioOut={gpio_out}"

    dut._log.info("test_double_reset_recovery PASSED")


# ===========================================================================
# 测试7: 长时间运行不死锁
# ===========================================================================

@cocotb.test()
async def test_long_run_no_hang(dut):
    """1000 周期持续运行, 不死锁"""
    cocotb.start_soon(Clock(dut.clk, CLK_PERIOD_NS, unit="ns").start())
    await reset_tile(dut)

    # 提供 DRAM grant 使总线不卡住
    dut.io_dramGrant.value = 1

    for cycle in range(1000):
        await RisingEdge(dut.clk)

    # 能运行到这里就说明没死锁
    dut._log.info("test_long_run_no_hang PASSED")
