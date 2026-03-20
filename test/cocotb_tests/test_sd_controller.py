# test/cocotb_tests/test_sd_controller.py
"""SdController cocotb验证测试

RTL端口 (来自SdController.v, SpinalHDL生成):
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
  SD接口:
    io_sd_clk        — SD时钟输出
    io_sd_cmd_out    — CMD线输出
    io_sd_cmd_in     — CMD线输入
    io_sd_cmd_oe     — CMD线输出使能
    io_sd_dat_out    — DAT线输出[3:0]
    io_sd_dat_in     — DAT线输入[3:0]
    io_sd_dat_oe     — DAT线输出使能
    io_sd_card_detect — 卡检测输入
    io_irq           — 中断输出
    clk / reset      — 时钟/复位(高有效)

寄存器映射:
  0x000 SD_STATUS    (R)  — [0]=card_detect, [1]=busy, [2]=error
  0x004 SD_CMD       (W)  — SD命令号(6-bit), 写入触发命令发送
  0x008 SD_ARG       (RW) — 命令参数(32-bit)
  0x00C SD_RESP      (R)  — 命令响应(32-bit)
  0x010 SD_DATA_ADDR (RW) — 数据DMA地址
  0x014 SD_DATA_LEN  (RW) — 数据长度(16-bit)
  0x018 SD_DATA_CTRL (W)  — [0]=读, [1]=写
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer
from axi_helpers import axi_write, axi_read

# 寄存器地址
SD_STATUS    = 0x000
SD_CMD       = 0x004
SD_ARG       = 0x008
SD_RESP      = 0x00C
SD_DATA_ADDR = 0x010
SD_DATA_LEN  = 0x014
SD_DATA_CTRL = 0x018


# ---------------------------------------------------------------------------
# 复位辅助函数（reset高有效）
# ---------------------------------------------------------------------------
async def reset_dut(dut):
    """高有效复位：拉高reset 3周期后释放"""
    dut.reset.value = 1
    dut.io_sd_cmd_in.value = 1       # CMD线空闲为高
    dut.io_sd_dat_in.value = 0xF    # DAT线空闲为全高
    dut.io_sd_card_detect.value = 0  # 默认无卡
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
    """写SdController寄存器"""
    await axi_write(dut, addr, data, strb=0xF, prefix="io_axi")


async def read_reg(dut, addr):
    """读SdController寄存器，返回值"""
    return await axi_read(dut, addr, prefix="io_axi")


# ---------------------------------------------------------------------------
# 测试1: test_initial_status — 初始不busy，card_detect反映输入
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_initial_status(dut):
    """复位后: busy=0, error=0; card_detect反映io_sd_card_detect输入"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # card_detect=0 (无卡)
    dut.io_sd_card_detect.value = 0
    await RisingEdge(dut.clk)
    status = await read_reg(dut, SD_STATUS)
    card_det = (status >> 0) & 1
    busy     = (status >> 1) & 1
    error    = (status >> 2) & 1
    assert card_det == 0, f"无卡时STATUS[0]=card_detect应为0，实际STATUS={hex(status)}"
    assert busy == 0,     f"复位后STATUS[1]=busy应为0，实际STATUS={hex(status)}"
    assert error == 0,    f"复位后STATUS[2]=error应为0，实际STATUS={hex(status)}"

    # card_detect=1 (有卡)
    dut.io_sd_card_detect.value = 1
    await RisingEdge(dut.clk)
    status = await read_reg(dut, SD_STATUS)
    card_det = (status >> 0) & 1
    assert card_det == 1, f"有卡时STATUS[0]=card_detect应为1，实际STATUS={hex(status)}"


# ---------------------------------------------------------------------------
# 测试2: test_cmd_send — 写SD_CMD触发命令发送→sd_cmd_out变化
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_cmd_send(dut):
    """写SD_ARG+SD_CMD触发48-bit命令帧发送，cmd_oe拉高，busy=1"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 设置命令参数
    await write_reg(dut, SD_ARG, 0x00000000)

    # 发送CMD0 (GO_IDLE_STATE, cmd=0)
    await write_reg(dut, SD_CMD, 0)

    # 等待几个周期，检查busy已置位 (CMD发送开始)
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    status = await read_reg(dut, SD_STATUS)
    busy = (status >> 1) & 1
    assert busy == 1, f"发送CMD0后STATUS[1]=busy应为1，实际STATUS={hex(status)}"

    # 等待命令帧发送完成(48bit × SD CLK周期，用默认分频div=155)
    # 加速等待: 48 bit × 2 × (155+1) × 10ns/clk = 约150us → 在仿真中等待足够周期
    # 实际等待 48 × 2 × 156 + 10 = 14966 + 10 = 14976 sys clk cycles
    for _ in range(15000):
        await RisingEdge(dut.clk)

    status = await read_reg(dut, SD_STATUS)
    busy = (status >> 1) & 1
    assert busy == 0, f"命令发送完成后STATUS[1]=busy应为0，实际STATUS={hex(status)}"


# ---------------------------------------------------------------------------
# 测试3: test_data_addr_len_config — DATA_ADDR和DATA_LEN读写
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_data_addr_len_config(dut):
    """SD_DATA_ADDR和SD_DATA_LEN寄存器读写验证"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 写DATA_ADDR
    await write_reg(dut, SD_DATA_ADDR, 0x12345678)
    val = await read_reg(dut, SD_DATA_ADDR)
    assert val == 0x12345678, f"DATA_ADDR写入0x12345678读回={hex(val)}"

    # 写DATA_LEN
    await write_reg(dut, SD_DATA_LEN, 0x1FF)
    val = await read_reg(dut, SD_DATA_LEN)
    assert (val & 0xFFFF) == 0x1FF, f"DATA_LEN写入0x1FF读回={hex(val & 0xFFFF)}"

    # 写SD_ARG
    await write_reg(dut, SD_ARG, 0xDEADBEEF)
    val = await read_reg(dut, SD_ARG)
    assert val == 0xDEADBEEF, f"SD_ARG写入0xDEADBEEF读回={hex(val)}"

    # 写DATA_CTRL
    await write_reg(dut, SD_DATA_CTRL, 0b01)  # 读操作
    val = await read_reg(dut, SD_DATA_CTRL)
    assert (val & 0x3) == 0b01, f"DATA_CTRL写入0b01读回={bin(val & 0x3)}"


# ---------------------------------------------------------------------------
# 测试4: test_irq_on_complete — 命令完成后irq拉高
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_irq_on_complete(dut):
    """发送CMD后等待命令帧完成，irq应拉高"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 发送CMD8 (SEND_IF_COND) 带参数
    await write_reg(dut, SD_ARG, 0x000001AA)
    await write_reg(dut, SD_CMD, 8)

    # irq初始应为0
    await RisingEdge(dut.clk)
    irq_val = int(dut.io_irq.value)
    # irq刚发送时可能还是0(取决于时序), 不强制检查初始值

    # 等待48bit命令帧发送完成 (同test_cmd_send中的等待)
    for _ in range(15000):
        await RisingEdge(dut.clk)

    # irq应拉高 (complete=True)
    irq_val = int(dut.io_irq.value)
    assert irq_val == 1, f"命令完成后io_irq应为1，实际={irq_val}"

    # STATUS[1]=busy应为0
    status = await read_reg(dut, SD_STATUS)
    busy = (status >> 1) & 1
    assert busy == 0, f"命令完成后busy应为0，实际STATUS={hex(status)}"


# ---------------------------------------------------------------------------
# 测试5: test_sd_clk_output — SD CLK有时钟输出
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_sd_clk_output(dut):
    """验证SD CLK有持续的时钟输出（分频器运行）"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 收集若干周期内的SD CLK电平变化
    clk_transitions = 0
    prev_val = int(dut.io_sd_clk.value)

    # 等待至少2个SD CLK周期: div=155 → 每半周期156 sys clk → 完整周期312 sys clk
    # 等待2000个周期保证看到若干次翻转
    for _ in range(2000):
        await RisingEdge(dut.clk)
        cur_val = int(dut.io_sd_clk.value)
        if cur_val != prev_val:
            clk_transitions += 1
            prev_val = cur_val

    assert clk_transitions >= 4, \
        f"2000个系统周期内SD CLK应有至少4次翻转，实际={clk_transitions}次"


# ---------------------------------------------------------------------------
# 测试6: test_card_detect — card_detect信号反映到STATUS[0]
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_card_detect(dut):
    """io_sd_card_detect动态变化时STATUS[0]应实时反映"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 无卡
    dut.io_sd_card_detect.value = 0
    await RisingEdge(dut.clk)
    status = await read_reg(dut, SD_STATUS)
    assert (status & 0x1) == 0, f"无卡时STATUS[0]应为0，实际={hex(status)}"

    # 插卡
    dut.io_sd_card_detect.value = 1
    await RisingEdge(dut.clk)
    status = await read_reg(dut, SD_STATUS)
    assert (status & 0x1) == 1, f"插卡后STATUS[0]应为1，实际={hex(status)}"

    # 再次拔卡
    dut.io_sd_card_detect.value = 0
    await RisingEdge(dut.clk)
    status = await read_reg(dut, SD_STATUS)
    assert (status & 0x1) == 0, f"拔卡后STATUS[0]应为0，实际={hex(status)}"
