# test/cocotb_tests/test_uart_ctrl.py
"""UartCtrl cocotb验证测试

RTL端口 (来自UartCtrl.v, SpinalHDL生成):
  AXI-Lite输入:
    io_axi_aw_valid / io_axi_aw_payload_addr[7:0] / io_axi_aw_payload_prot[2:0]
    io_axi_w_valid / io_axi_w_payload_data[31:0] / io_axi_w_payload_strb[3:0]
    io_axi_b_ready
    io_axi_ar_valid / io_axi_ar_payload_addr[7:0] / io_axi_ar_payload_prot[2:0]
    io_axi_r_ready
  AXI-Lite输出:
    io_axi_aw_ready / io_axi_w_ready
    io_axi_b_valid / io_axi_b_payload_resp[1:0]
    io_axi_ar_ready
    io_axi_r_valid / io_axi_r_payload_data[31:0] / io_axi_r_payload_resp[1:0]
  其他:
    io_uart_tx — 串口发送输出
    io_uart_rx — 串口接收输入
    io_irq     — 中断输出（RX FIFO非空时拉高）
    clk / reset — 时钟/复位(高有效)

寄存器映射:
  0x00 UART_TX_DATA  (W)  — 写入发送字节
  0x04 UART_RX_DATA  (R)  — 读取接收字节
  0x08 UART_STATUS   (R)  — [0]=tx_ready, [1]=rx_valid
  0x0C UART_BAUD_DIV (RW) — 波特率分频器
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer
from axi_helpers import axi_write, axi_read


# ---------------------------------------------------------------------------
# 本地复位辅助函数（reset高有效）
# ---------------------------------------------------------------------------
async def reset_dut(dut):
    """高有效复位：拉高reset 3周期后释放"""
    dut.reset.value = 1
    dut.io_uart_rx.value = 1  # RX空闲为高
    # 初始化AXI信号
    dut.io_axi_aw_valid.value = 0
    dut.io_axi_aw_payload_addr.value = 0
    dut.io_axi_aw_payload_prot.value = 0
    dut.io_axi_w_valid.value = 0
    dut.io_axi_w_payload_data.value = 0
    dut.io_axi_w_payload_strb.value = 0xF
    dut.io_axi_b_ready.value = 0
    dut.io_axi_ar_valid.value = 0
    dut.io_axi_ar_payload_addr.value = 0
    dut.io_axi_ar_payload_prot.value = 0
    dut.io_axi_r_ready.value = 0
    for _ in range(3):
        await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def write_reg(dut, addr, data):
    """写UartCtrl寄存器"""
    await axi_write(dut, addr, data, strb=0xF, prefix="io_axi")


async def read_reg(dut, addr):
    """读UartCtrl寄存器，返回值"""
    return await axi_read(dut, addr, prefix="io_axi")


async def send_uart_byte(dut, byte_val, bit_period):
    """从uart_rx引脚注入一个UART字节（start + 8数据位LSB优先 + stop）

    bit_period: 每位持续的时钟周期数
    """
    # start bit (低)
    dut.io_uart_rx.value = 0
    for _ in range(bit_period):
        await RisingEdge(dut.clk)
    # 8个数据位（LSB first）
    for i in range(8):
        bit = (byte_val >> i) & 1
        dut.io_uart_rx.value = bit
        for _ in range(bit_period):
            await RisingEdge(dut.clk)
    # stop bit (高)
    dut.io_uart_rx.value = 1
    for _ in range(bit_period):
        await RisingEdge(dut.clk)


# ---------------------------------------------------------------------------
# 测试1: test_baud_div_config — 配置波特率分频器→读回验证
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_baud_div_config(dut):
    """配置波特率分频器寄存器→读回验证"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 复位后BAUD_DIV默认值为1084（115200@125MHz）
    val = await read_reg(dut, 0x0C)
    assert (val & 0xFFFF) == 1084, \
        f"复位后BAUD_DIV应为1084，实际={val & 0xFFFF}"

    # 写入新的波特率分频器值（对应9600波特率: 125MHz/9600-1=13020）
    await write_reg(dut, 0x0C, 13020)
    val = await read_reg(dut, 0x0C)
    assert (val & 0xFFFF) == 13020, \
        f"BAUD_DIV写入13020后读回应为13020，实际={val & 0xFFFF}"

    # 写入最小值1（除以2）
    await write_reg(dut, 0x0C, 1)
    val = await read_reg(dut, 0x0C)
    assert (val & 0xFFFF) == 1, \
        f"BAUD_DIV写入1后读回应为1，实际={val & 0xFFFF}"

    # 写入最大16位值0xFFFF
    await write_reg(dut, 0x0C, 0xFFFF)
    val = await read_reg(dut, 0x0C)
    assert (val & 0xFFFF) == 0xFFFF, \
        f"BAUD_DIV写入0xFFFF后读回应为0xFFFF，实际={val & 0xFFFF}"


# ---------------------------------------------------------------------------
# 测试2: test_tx_sends_byte — 发送0x55→验证uart_tx波形
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_tx_sends_byte(dut):
    """写TX_DATA=0x55→验证uart_tx输出正确的帧（start+8data+stop）"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 使用快速波特率: div=3 → 每位4个时钟周期（div+1=4）
    BIT_PERIOD = 4
    await write_reg(dut, 0x0C, BIT_PERIOD - 1)  # baudDiv=3

    # 注意：reset后baudCnt初始化为0，第一个tick立即触发，
    # 之后baudCnt加载旧baudDiv=1084并开始倒计时。
    # 写入baudDiv=3需要若干周期，之后baudCnt仍在按旧值倒计时。
    # 必须等待旧baudCnt耗尽（最多~1090周期）后新baudDiv才生效。
    # 等待足够长时间让baudCnt在新baudDiv下完成同步。
    for _ in range(1200):
        await RisingEdge(dut.clk)

    # 此时uart_tx应为idle高
    assert int(dut.io_uart_tx.value) == 1, \
        f"发送前uart_tx应为高（idle），实际={int(dut.io_uart_tx.value)}"

    # 写入TX_DATA = 0x55 (0b01010101)
    await write_reg(dut, 0x00, 0x55)

    # 等待start bit出现（uart_tx变低）
    # 最多等待BIT_PERIOD + 少量额外周期
    timeout = BIT_PERIOD + 10
    while int(dut.io_uart_tx.value) != 0 and timeout > 0:
        await RisingEdge(dut.clk)
        timeout -= 1
    assert timeout > 0, "等待start bit超时，uart_tx未变低"

    # 在start bit期间应持续为低
    for _ in range(BIT_PERIOD - 1):
        assert int(dut.io_uart_tx.value) == 0, \
            f"start bit期间uart_tx应保持低，实际={int(dut.io_uart_tx.value)}"
        await RisingEdge(dut.clk)

    # 采样8个数据位（0x55 = 0b01010101，LSB first: 1,0,1,0,1,0,1,0）
    expected_bits = [(0x55 >> i) & 1 for i in range(8)]
    for i, expected in enumerate(expected_bits):
        await RisingEdge(dut.clk)  # 进入数据位
        # 在当前数据位中间采样（等到BIT_PERIOD/2处）
        for _ in range(BIT_PERIOD // 2 - 1):
            await RisingEdge(dut.clk)
        actual = int(dut.io_uart_tx.value)
        assert actual == expected, \
            f"数据位{i}应为{expected}，实际={actual}（字节0x55）"
        # 等到该位结束
        for _ in range(BIT_PERIOD - BIT_PERIOD // 2):
            await RisingEdge(dut.clk)

    # 等待stop bit
    await RisingEdge(dut.clk)
    assert int(dut.io_uart_tx.value) == 1, \
        f"stop bit应为高，实际={int(dut.io_uart_tx.value)}"


# ---------------------------------------------------------------------------
# 测试3: test_rx_receives_byte — 从uart_rx注入0xA3→读RX_DATA验证
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_rx_receives_byte(dut):
    """从uart_rx注入字节0xA3→等待接收完成→读STATUS→读RX_DATA验证"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 使用快速波特率: div=3 → 每位4个时钟周期
    BIT_PERIOD = 4
    await write_reg(dut, 0x0C, BIT_PERIOD - 1)

    # 等几周期让分频器稳定
    for _ in range(5):
        await RisingEdge(dut.clk)

    # 通过uart_rx引脚注入字节0xA3
    await send_uart_byte(dut, 0xA3, BIT_PERIOD)

    # 额外等待几个周期确保接收完成
    for _ in range(BIT_PERIOD * 2):
        await RisingEdge(dut.clk)

    # 读STATUS，检查rx_valid(bit1)置位
    status = await read_reg(dut, 0x08)
    assert (status & 0x2) != 0, \
        f"接收0xA3后STATUS[1]=rx_valid应为1，实际STATUS={hex(status)}"

    # 读RX_DATA，应该得到0xA3
    rx_data = await read_reg(dut, 0x04)
    assert (rx_data & 0xFF) == 0xA3, \
        f"RX_DATA应为0xA3，实际={hex(rx_data & 0xFF)}"

    # 读后rx_valid应清除（FIFO已弹出）
    for _ in range(2):
        await RisingEdge(dut.clk)
    status = await read_reg(dut, 0x08)
    assert (status & 0x2) == 0, \
        f"读RX_DATA后STATUS[1]=rx_valid应清零，实际STATUS={hex(status)}"


# ---------------------------------------------------------------------------
# 测试4: test_tx_fifo_full — 连续写超过FIFO深度→tx_ready变0
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_tx_fifo_full(dut):
    """连续写超过TX FIFO深度(8)→STATUS[0]=tx_ready应变0"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 使用很大的波特率分频（减慢TX发送速度，确保FIFO能被填满）
    await write_reg(dut, 0x0C, 0xFFFF)

    # 初始STATUS[0]=tx_ready应为1（FIFO空）
    status = await read_reg(dut, 0x08)
    assert (status & 0x1) == 1, \
        f"初始tx_ready应为1，实际STATUS={hex(status)}"

    # 连续写入8个字节（填满FIFO，注意TX在发送第一个时FIFO深度减1）
    # fifoDepth=8：可以写8个字节到FIFO
    # 写第1个时TX开始发送（FIFO从1降为0），所以需要写9个才能填满
    # 但实际上TX FSM在baudTick时才从FIFO弹出，我们用超大baudDiv阻止这一点
    # baudDiv=0xFFFF → 65536个时钟周期才tick一次，远长于写8个AXI事务的时间
    for i in range(8):
        await write_reg(dut, 0x00, 0x41 + i)  # 'A'到'H'
        await RisingEdge(dut.clk)

    # 等一会儿确认状态稳定
    for _ in range(4):
        await RisingEdge(dut.clk)

    # STATUS[0]=tx_ready应为0（FIFO满）
    status = await read_reg(dut, 0x08)
    assert (status & 0x1) == 0, \
        f"TX FIFO满后tx_ready应为0，实际STATUS={hex(status)}"


# ---------------------------------------------------------------------------
# 测试5: test_irq_on_rx — RX接收后irq拉高
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_irq_on_rx(dut):
    """RX接收数据后io_irq拉高，读取后恢复"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 使用快速波特率
    BIT_PERIOD = 4
    await write_reg(dut, 0x0C, BIT_PERIOD - 1)

    # 等稳定
    for _ in range(5):
        await RisingEdge(dut.clk)

    # 初始irq应为0（RX FIFO空）
    assert int(dut.io_irq.value) == 0, \
        f"初始io_irq应为0，实际={int(dut.io_irq.value)}"

    # 注入字节0x5A
    await send_uart_byte(dut, 0x5A, BIT_PERIOD)

    # 额外等待确保接收完成
    for _ in range(BIT_PERIOD * 2):
        await RisingEdge(dut.clk)

    # irq应拉高
    assert int(dut.io_irq.value) == 1, \
        f"接收0x5A后io_irq应为1，实际={int(dut.io_irq.value)}"

    # 读RX_DATA弹出数据
    _ = await read_reg(dut, 0x04)
    for _ in range(3):
        await RisingEdge(dut.clk)

    # irq应恢复为0
    assert int(dut.io_irq.value) == 0, \
        f"读出RX数据后io_irq应恢复为0，实际={int(dut.io_irq.value)}"


# ---------------------------------------------------------------------------
# 测试6: test_status_bits — STATUS寄存器各位正确
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_status_bits(dut):
    """验证STATUS寄存器初始状态：tx_ready=1, rx_valid=0"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 初始状态：TX FIFO空→tx_ready=1, RX FIFO空→rx_valid=0
    status = await read_reg(dut, 0x08)
    tx_ready = (status >> 0) & 1
    rx_valid = (status >> 1) & 1
    assert tx_ready == 1, \
        f"初始STATUS[0]=tx_ready应为1，实际STATUS={hex(status)}"
    assert rx_valid == 0, \
        f"初始STATUS[1]=rx_valid应为0，实际STATUS={hex(status)}"

    # 写一个TX字节，tx_ready仍为1（FIFO未满）
    await write_reg(dut, 0x00, 0xAA)
    await RisingEdge(dut.clk)
    status = await read_reg(dut, 0x08)
    tx_ready = (status >> 0) & 1
    assert tx_ready == 1, \
        f"写1字节后tx_ready仍应为1（FIFO未满），实际STATUS={hex(status)}"

    # rx_valid应仍为0（未接收任何数据）
    rx_valid = (status >> 1) & 1
    assert rx_valid == 0, \
        f"未接收时rx_valid应为0，实际STATUS={hex(status)}"

    # 使用快速波特率接收一个字节
    BIT_PERIOD = 4
    await write_reg(dut, 0x0C, BIT_PERIOD - 1)
    for _ in range(5):
        await RisingEdge(dut.clk)

    await send_uart_byte(dut, 0x42, BIT_PERIOD)
    for _ in range(BIT_PERIOD * 2):
        await RisingEdge(dut.clk)

    # rx_valid应置位
    status = await read_reg(dut, 0x08)
    rx_valid = (status >> 1) & 1
    assert rx_valid == 1, \
        f"接收字节后STATUS[1]=rx_valid应为1，实际STATUS={hex(status)}"
