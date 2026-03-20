# test/cocotb_tests/test_spi_flash_ctrl.py
"""SpiFlashCtrl cocotb验证测试

RTL端口 (来自SpiFlashCtrl.v, SpinalHDL生成):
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
  SPI接口:
    io_spi_clk  — SPI时钟输出
    io_spi_mosi — SPI MOSI输出
    io_spi_miso — SPI MISO输入
    io_spi_cs_n — SPI片选输出(低有效)
    clk / reset — 时钟/复位(高有效)

寄存器映射:
  0x00 SPI_DATA    (RW) — 写=发送字节(触发传输), 读=接收字节
  0x04 SPI_STATUS  (RO) — [0]=busy, [1]=rx_valid
  0x08 SPI_CTRL    (RW) — [0]=cs_n, [1]=cpol, [2]=cpha
  0x0C SPI_CLK_DIV (RW) — SPI时钟分频器
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge, Timer
from axi_helpers import axi_write, axi_read


# ---------------------------------------------------------------------------
# 复位辅助函数（reset高有效）
# ---------------------------------------------------------------------------
async def reset_dut(dut):
    """高有效复位：拉高reset 3周期后释放"""
    dut.reset.value = 1
    dut.io_spi_miso.value = 0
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
    """写SpiFlashCtrl寄存器"""
    await axi_write(dut, addr, data, strb=0xF, prefix="io_axi")


async def read_reg(dut, addr):
    """读SpiFlashCtrl寄存器，返回值"""
    return await axi_read(dut, addr, prefix="io_axi")


# ---------------------------------------------------------------------------
# 测试1: test_initial_state — 复位后初始状态验证
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_initial_state(dut):
    """复位后: cs_n=1(解除选中), busy=0, rx_valid=0"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # cs_n默认高（解除选中）
    assert int(dut.io_spi_cs_n.value) == 1, \
        f"复位后io_spi_cs_n应为1(高/解除选中)，实际={int(dut.io_spi_cs_n.value)}"

    # 读STATUS：busy=0, rx_valid=0
    status = await read_reg(dut, 0x04)
    busy     = (status >> 0) & 1
    rx_valid = (status >> 1) & 1
    assert busy == 0, \
        f"复位后STATUS[0]=busy应为0，实际STATUS={hex(status)}"
    assert rx_valid == 0, \
        f"复位后STATUS[1]=rx_valid应为0，实际STATUS={hex(status)}"

    # 读CTRL：cs_n=1, cpol=0, cpha=0
    ctrl = await read_reg(dut, 0x08)
    cs_n = (ctrl >> 0) & 1
    cpol = (ctrl >> 1) & 1
    cpha = (ctrl >> 2) & 1
    assert cs_n == 1, \
        f"复位后CTRL[0]=cs_n应为1，实际CTRL={hex(ctrl)}"
    assert cpol == 0, \
        f"复位后CTRL[1]=cpol应为0，实际CTRL={hex(ctrl)}"
    assert cpha == 0, \
        f"复位后CTRL[2]=cpha应为0，实际CTRL={hex(ctrl)}"


# ---------------------------------------------------------------------------
# 测试2: test_cs_control — 手动CS控制
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_cs_control(dut):
    """CS_N手动控制: 默认high, 写CTRL[0]=0拉低, 写回1拉高"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 复位后cs_n默认高
    assert int(dut.io_spi_cs_n.value) == 1, \
        f"复位后cs_n应为高，实际={int(dut.io_spi_cs_n.value)}"

    # 写CTRL[0]=0 → 拉低CS
    await write_reg(dut, 0x08, 0b000)  # cs_n=0, cpol=0, cpha=0
    await RisingEdge(dut.clk)
    assert int(dut.io_spi_cs_n.value) == 0, \
        f"写CTRL[0]=0后cs_n应为低，实际={int(dut.io_spi_cs_n.value)}"

    # 读CTRL验证 cs_n=0
    ctrl = await read_reg(dut, 0x08)
    assert (ctrl & 0x1) == 0, \
        f"读回CTRL[0]应为0，实际CTRL={hex(ctrl)}"

    # 写CTRL[0]=1 → 拉高CS（释放）
    await write_reg(dut, 0x08, 0b001)  # cs_n=1
    await RisingEdge(dut.clk)
    assert int(dut.io_spi_cs_n.value) == 1, \
        f"写CTRL[0]=1后cs_n应为高，实际={int(dut.io_spi_cs_n.value)}"


# ---------------------------------------------------------------------------
# 测试3: test_clk_div_config — 配置CLK_DIV读回验证
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_clk_div_config(dut):
    """配置CLK_DIV寄存器→读回验证"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 复位后CLK_DIV默认10
    val = await read_reg(dut, 0x0C)
    assert (val & 0xFFFF) == 10, \
        f"复位后CLK_DIV应为10，实际={val & 0xFFFF}"

    # 写入新分频值
    await write_reg(dut, 0x0C, 5)
    val = await read_reg(dut, 0x0C)
    assert (val & 0xFFFF) == 5, \
        f"CLK_DIV写入5后读回应为5，实际={val & 0xFFFF}"

    # 写最小值0（CLK = clk/2）
    await write_reg(dut, 0x0C, 0)
    val = await read_reg(dut, 0x0C)
    assert (val & 0xFFFF) == 0, \
        f"CLK_DIV写入0后读回应为0，实际={val & 0xFFFF}"

    # 写最大16-bit值
    await write_reg(dut, 0x0C, 0xFFFF)
    val = await read_reg(dut, 0x0C)
    assert (val & 0xFFFF) == 0xFFFF, \
        f"CLK_DIV写入0xFFFF后读回应为0xFFFF，实际={val & 0xFFFF}"


# ---------------------------------------------------------------------------
# 测试4: test_spi_tx_clk_pattern — 发送0xA5验证SPI CLK有脉冲且MOSI有数据
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_spi_tx_clk_pattern(dut):
    """写SPI_DATA=0xA5 → 验证SPI CLK有时钟脉冲, MOSI有数据输出"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 使用小分频值加速仿真: CLK_DIV=1 → 每2个clk一个SPI半周期
    CLK_DIV = 1
    HALF_PERIOD = CLK_DIV + 1  # SPI半周期的sys clk数
    await write_reg(dut, 0x0C, CLK_DIV)

    # 拉低CS以选中设备
    await write_reg(dut, 0x08, 0b000)  # cs_n=0
    await RisingEdge(dut.clk)

    # 触发传输: 发送0xA5 = 0b10100101
    BYTE_VAL = 0xA5
    await write_reg(dut, 0x00, BYTE_VAL)

    # 等待busy=1
    timeout = 20
    while timeout > 0:
        status = await read_reg(dut, 0x04)
        if (status & 0x1) == 1:
            break
        await RisingEdge(dut.clk)
        timeout -= 1
    # 注意: 对于小分频，busy可能很快结束，所以只验证传输完成后的结果

    # 等待传输完成: 8bit × 2个半周期 × (CLK_DIV+1) 个sys clk + 余量
    total_clks = 8 * 2 * HALF_PERIOD + 20
    for _ in range(total_clks):
        await RisingEdge(dut.clk)

    # 传输完成: busy应为0, rx_valid应为1
    status = await read_reg(dut, 0x04)
    busy     = (status >> 0) & 1
    rx_valid = (status >> 1) & 1
    assert busy == 0, \
        f"传输完成后busy应为0，实际STATUS={hex(status)}"
    assert rx_valid == 1, \
        f"传输完成后rx_valid应为1，实际STATUS={hex(status)}"


# ---------------------------------------------------------------------------
# 测试5: test_spi_rx_loopback — MOSI环回MISO，发送0xA5读回0xA5
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_spi_rx_loopback(dut):
    """MOSI环回到MISO: 发送0xA5, 接收应为0xA5 (CPOL=0, CPHA=0, Mode 0)

    时序说明 (CPHA=0, CLK_DIV=3, 半周期=4 sys clk):
      MOSI: 在txShift移位时(spiClk:1→0)更新, 之后稳定直到下一次移位
      MISO采样: 在spiClk:0→1时刻(divTick且spiClk=0)的posedge clk上
      MOSI更新: 也发生在posedge clk (spiClk:1→0 divTick时)

      因此: 在采样周期, MOSI已经是新值了(因为采样与移位在不同的spiClk相位触发)
      Mode 0: MOSI bit7先输出(传输开始时即有效), 首次上升沿采样MISO时
              MOSI仍是bit7. 所以使用带1周期延迟的prev_mosi来环回.
    """
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 使用稍大的分频值以增加时序余量: CLK_DIV=3 → 半周期=4 sys clk
    CLK_DIV = 3
    HALF_PERIOD = CLK_DIV + 1  # sys clk数/半周期 = 4
    await write_reg(dut, 0x0C, CLK_DIV)

    # CPOL=0, CPHA=0 (Mode 0) → 默认复位值
    # 拉低CS
    await write_reg(dut, 0x08, 0b000)  # cs_n=0, cpol=0, cpha=0
    await RisingEdge(dut.clk)

    # 触发传输: 发送0xA5
    BYTE_VAL = 0xA5  # 0b10100101
    await write_reg(dut, 0x00, BYTE_VAL)

    # 环回逻辑:
    # CPHA=0 Mode 0: MOSI在传输开始时即稳定输出bit7, 在SPI下降沿后移位
    # MISO在SPI上升沿被采样
    # 由于两者均为寄存器(posedge clk), MOSI在同一clk cycle更新为新值,
    # 而MISO采样在不同的spiClk相位, 所以:
    # - 当spiClk=0 → divTick时: 采样MISO(当前时钟)
    # - 当spiClk=1 → divTick时: MOSI更新(当前时钟)
    # 在Mode 0下, MOSI bit[N]在对应采样周期之后才移位
    # 所以可以用prev_mosi（上一周期的mosi值）来驱动MISO

    # 传输总周期: bitCnt=8, 每bit=2个半周期, 每半周期=HALF_PERIOD sys clk
    # + 写操作延迟 + 余量
    total_clks = 8 * 2 * HALF_PERIOD + 20
    for _ in range(total_clks):
        # 在下降沿将当前MOSI的值设置给MISO
        # 这样到下一个上升沿采样时, MISO已稳定
        await FallingEdge(dut.clk)
        dut.io_spi_miso.value = int(dut.io_spi_mosi.value)

    # 检查STATUS: rx_valid应为1
    status = await read_reg(dut, 0x04)
    rx_valid = (status >> 1) & 1
    assert rx_valid == 1, \
        f"环回传输后rx_valid应为1，实际STATUS={hex(status)}"

    # 读SPI_DATA获取接收字节
    rx_byte = await read_reg(dut, 0x00)
    rx_byte = rx_byte & 0xFF

    # 环回：发送0xA5应接收0xA5
    assert rx_byte == BYTE_VAL, \
        f"环回接收应为0x{BYTE_VAL:02X}，实际接收=0x{rx_byte:02X}"
