# test/cocotb_tests/test_liteeth.py
"""LiteEthBlackBox cocotb行为模型验证测试

RTL端口 (来自 external/liteeth/build/liteeth_core.v):
  时钟/复位:
    clk / rst — 时钟/复位（高有效）
  AXI-Lite写地址通道:
    axi_awvalid / axi_awready / axi_awaddr[11:0]
  AXI-Lite写数据通道:
    axi_wvalid / axi_wready / axi_wdata[31:0] / axi_wstrb[3:0]
  AXI-Lite写响应通道:
    axi_bvalid / axi_bready
  AXI-Lite读地址通道:
    axi_arvalid / axi_arready / axi_araddr[11:0]
  AXI-Lite读数据通道:
    axi_rvalid / axi_rready / axi_rdata[31:0]
  中断:
    irq_rx / irq_tx — 接收/发送中断（高有效）

寄存器映射:
  0x000 CTRL      (RW) — [0]=rx_irq_en, [1]=tx_irq_en, [2]=loopback_en
  0x004 TX_DATA   (W)  — 写入触发TX
  0x008 RX_DATA   (R)  — 读取RX缓冲
  0x00C STATUS    (R)  — [0]=rx_valid, [1]=tx_ready
  0x010 IRQ_CTRL  (RW) — [0]=手动置位rx_irq, [1]=手动置位tx_irq
  0x014 IRQ_CLR   (W)  — [0]=清除rx_irq, [1]=清除tx_irq
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge


# ---------------------------------------------------------------------------
# AXI-Lite辅助函数（直连端口，无前缀）
# ---------------------------------------------------------------------------

async def reset_dut(dut):
    """高有效复位：拉高rst 4周期后释放，同时初始化所有AXI信号"""
    dut.rst.value = 1
    dut.axi_awvalid.value = 0
    dut.axi_awaddr.value  = 0
    dut.axi_wvalid.value  = 0
    dut.axi_wdata.value   = 0
    dut.axi_wstrb.value   = 0xF
    dut.axi_bready.value  = 0
    dut.axi_arvalid.value = 0
    dut.axi_araddr.value  = 0
    dut.axi_rready.value  = 0
    for _ in range(4):
        await RisingEdge(dut.clk)
    dut.rst.value = 0
    await RisingEdge(dut.clk)


async def axi_write(dut, addr, data, strb=0xF):
    """AXI-Lite写事务"""
    dut.axi_awvalid.value = 1
    dut.axi_awaddr.value  = addr & 0xFFF  # 12位地址截断
    dut.axi_wvalid.value  = 1
    dut.axi_wdata.value   = data
    dut.axi_wstrb.value   = strb
    dut.axi_bready.value  = 1
    while True:
        await RisingEdge(dut.clk)
        aw_done = int(dut.axi_awready.value) and int(dut.axi_awvalid.value)
        w_done  = int(dut.axi_wready.value)  and int(dut.axi_wvalid.value)
        if aw_done:
            dut.axi_awvalid.value = 0
        if w_done:
            dut.axi_wvalid.value = 0
        if aw_done and w_done:
            break
    for _ in range(20):
        await RisingEdge(dut.clk)
        if int(dut.axi_bvalid.value):
            break
    dut.axi_bready.value = 0
    await RisingEdge(dut.clk)


async def axi_read(dut, addr):
    """AXI-Lite读事务，返回数据值"""
    dut.axi_arvalid.value = 1
    dut.axi_araddr.value  = addr & 0xFFF  # 12位地址截断
    dut.axi_rready.value  = 1
    while True:
        await RisingEdge(dut.clk)
        if int(dut.axi_arready.value) and int(dut.axi_arvalid.value):
            dut.axi_arvalid.value = 0
            break
    for _ in range(20):
        await RisingEdge(dut.clk)
        if int(dut.axi_rvalid.value):
            break
    data = int(dut.axi_rdata.value)
    dut.axi_rready.value = 0
    await RisingEdge(dut.clk)
    return data


# ---------------------------------------------------------------------------
# 测试1: test_mmio_write_read — MMIO寄存器读写验证
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_mmio_write_read(dut):
    """写CTRL寄存器，读回验证；TX_DATA写入后读回"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 复位后CTRL应为0
    ctrl = await axi_read(dut, 0x000)
    assert ctrl == 0, f"复位后CTRL应为0，实际={hex(ctrl)}"

    # 写CTRL = 0x3 (rx_irq_en=1, tx_irq_en=1)
    await axi_write(dut, 0x000, 0x3)
    ctrl = await axi_read(dut, 0x000)
    assert (ctrl & 0x3) == 0x3, \
        f"CTRL写0x3后读回应包含0x3，实际={hex(ctrl)}"

    # 写TX_DATA = 0xCAFE_BABE
    await axi_write(dut, 0x004, 0xCAFEBABE)
    tx_data = await axi_read(dut, 0x004)
    assert tx_data == 0xCAFEBABE, \
        f"TX_DATA写0xCAFEBABE后读回应为0xCAFEBABE，实际={hex(tx_data)}"

    # STATUS[1]=tx_ready应为1
    status = await axi_read(dut, 0x00C)
    assert (status >> 1) & 1 == 1, \
        f"STATUS[1]=tx_ready应为1，实际STATUS={hex(status)}"


# ---------------------------------------------------------------------------
# 测试2: test_irq_signals — IRQ信号通过MMIO控制
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_irq_signals(dut):
    """通过IRQ_CTRL寄存器手动置位/清除中断，验证irq_rx/irq_tx输出"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 复位后中断应为0
    assert int(dut.irq_rx.value) == 0, \
        f"复位后irq_rx应为0，实际={int(dut.irq_rx.value)}"
    assert int(dut.irq_tx.value) == 0, \
        f"复位后irq_tx应为0，实际={int(dut.irq_tx.value)}"

    # 通过IRQ_CTRL[0]置位rx_irq
    await axi_write(dut, 0x010, 0x1)
    await RisingEdge(dut.clk)
    assert int(dut.irq_rx.value) == 1, \
        f"写IRQ_CTRL[0]=1后irq_rx应为1，实际={int(dut.irq_rx.value)}"
    assert int(dut.irq_tx.value) == 0, \
        f"仅置位rx_irq时irq_tx应保持0，实际={int(dut.irq_tx.value)}"

    # 通过IRQ_CLR[0]清除rx_irq
    await axi_write(dut, 0x014, 0x1)
    await RisingEdge(dut.clk)
    assert int(dut.irq_rx.value) == 0, \
        f"写IRQ_CLR[0]=1后irq_rx应清零，实际={int(dut.irq_rx.value)}"

    # 通过IRQ_CTRL[1]置位tx_irq
    await axi_write(dut, 0x010, 0x2)
    await RisingEdge(dut.clk)
    assert int(dut.irq_tx.value) == 1, \
        f"写IRQ_CTRL[1]=1后irq_tx应为1，实际={int(dut.irq_tx.value)}"

    # 通过IRQ_CLR[1]清除tx_irq
    await axi_write(dut, 0x014, 0x2)
    await RisingEdge(dut.clk)
    assert int(dut.irq_tx.value) == 0, \
        f"写IRQ_CLR[1]=1后irq_tx应清零，实际={int(dut.irq_tx.value)}"

    # 同时置位两个中断
    await axi_write(dut, 0x010, 0x3)
    await RisingEdge(dut.clk)
    assert int(dut.irq_rx.value) == 1, \
        f"同时置位后irq_rx应为1，实际={int(dut.irq_rx.value)}"
    assert int(dut.irq_tx.value) == 1, \
        f"同时置位后irq_tx应为1，实际={int(dut.irq_tx.value)}"

    # 通过IRQ_CTRL读回中断状态
    irq_status = await axi_read(dut, 0x010)
    assert (irq_status & 0x3) == 0x3, \
        f"IRQ_CTRL读回应为0x3，实际={hex(irq_status)}"


# ---------------------------------------------------------------------------
# 测试3: test_loopback — 内部环回功能验证
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_loopback(dut):
    """使能loopback后，写TX_DATA可从RX_DATA读回，且rx_valid置位"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 初始rx_valid应为0
    status = await axi_read(dut, 0x00C)
    assert (status & 1) == 0, \
        f"复位后STATUS[0]=rx_valid应为0，实际={hex(status)}"

    # 使能loopback (CTRL[2]=1) 和 rx_irq (CTRL[0]=1)
    await axi_write(dut, 0x000, 0x5)  # loopback_en=1, rx_irq_en=1
    ctrl = await axi_read(dut, 0x000)
    assert (ctrl & 0x5) == 0x5, f"CTRL应为0x5，实际={hex(ctrl)}"

    # 写TX_DATA — loopback模式下自动写入RX缓冲
    test_data = 0xA5A5_5A5A
    await axi_write(dut, 0x004, test_data)

    # STATUS[0]=rx_valid应置位
    status = await axi_read(dut, 0x00C)
    assert (status & 1) == 1, \
        f"loopback写TX后STATUS[0]=rx_valid应为1，实际={hex(status)}"

    # irq_rx应置位（因为rx_irq_en=1且loopback触发了接收）
    assert int(dut.irq_rx.value) == 1, \
        f"loopback后irq_rx应为1，实际={int(dut.irq_rx.value)}"

    # 从RX_DATA读回，应与TX_DATA相同
    rx_val = await axi_read(dut, 0x008)
    assert rx_val == test_data, \
        f"loopback RX_DATA应为{hex(test_data)}，实际={hex(rx_val)}"

    # 再次loopback不同数据
    test_data2 = 0x1234_5678
    await axi_write(dut, 0x004, test_data2)
    rx_val2 = await axi_read(dut, 0x008)
    assert rx_val2 == test_data2, \
        f"第二次loopback RX_DATA应为{hex(test_data2)}，实际={hex(rx_val2)}"


# ---------------------------------------------------------------------------
# 测试4: test_reset_state — 复位后所有寄存器为默认值
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_reset_state(dut):
    """验证复位后所有寄存器均为0，中断输出也为0"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # CTRL应为0
    ctrl = await axi_read(dut, 0x000)
    assert ctrl == 0, f"复位后CTRL应为0，实际={hex(ctrl)}"

    # TX_DATA应为0
    tx = await axi_read(dut, 0x004)
    assert tx == 0, f"复位后TX_DATA应为0，实际={hex(tx)}"

    # RX_DATA应为0
    rx = await axi_read(dut, 0x008)
    assert rx == 0, f"复位后RX_DATA应为0，实际={hex(rx)}"

    # STATUS: rx_valid=0, tx_ready=1
    status = await axi_read(dut, 0x00C)
    assert (status & 0x1) == 0, \
        f"复位后STATUS[0]=rx_valid应为0，实际={hex(status)}"
    assert (status & 0x2) != 0, \
        f"复位后STATUS[1]=tx_ready应为1，实际={hex(status)}"

    # 中断输出应为0
    assert int(dut.irq_rx.value) == 0, \
        f"复位后irq_rx应为0，实际={int(dut.irq_rx.value)}"
    assert int(dut.irq_tx.value) == 0, \
        f"复位后irq_tx应为0，实际={int(dut.irq_tx.value)}"

    # 写入一些数据后重新复位，验证清零
    await axi_write(dut, 0x000, 0xFF)
    await axi_write(dut, 0x004, 0xDEAD_BEEF)

    # 重新触发复位
    dut.rst.value = 1
    for _ in range(4):
        await RisingEdge(dut.clk)
    dut.rst.value = 0
    await RisingEdge(dut.clk)

    # 验证复位后寄存器清零
    ctrl_after = await axi_read(dut, 0x000)
    assert ctrl_after == 0, \
        f"重新复位后CTRL应清零，实际={hex(ctrl_after)}"
    assert int(dut.irq_rx.value) == 0, \
        f"重新复位后irq_rx应为0，实际={int(dut.irq_rx.value)}"
    assert int(dut.irq_tx.value) == 0, \
        f"重新复位后irq_tx应为0，实际={int(dut.irq_tx.value)}"
