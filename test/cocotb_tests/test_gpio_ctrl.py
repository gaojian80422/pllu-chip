# test/cocotb_tests/test_gpio_ctrl.py
"""GpioCtrl cocotb验证测试

RTL端口 (来自GpioCtrl.v, SpinalHDL生成):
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
  其他输入:
    io_gpio_in[1:0]   — card_detect + reset_button
    io_temp_adc[15:0] — 温度ADC输入
  其他输出:
    io_gpio_out[2:0]  — LED×3输出
    io_temp_out[15:0] — 温度ADC直通输出
    clk / reset       — 时钟/复位(高有效)

寄存器映射:
  0x00 GPIO_OUT (RW, 3-bit) — LED×3
  0x04 GPIO_IN  (RO, 2-bit) — card_detect + reset_button
  0x08 GPIO_DIR (RW, 3-bit) — 方向控制
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from axi_helpers import axi_write, axi_read


# ---------------------------------------------------------------------------
# 本地复位辅助（reset高有效）
# ---------------------------------------------------------------------------
async def reset_dut(dut):
    """高有效复位：拉高 reset 3周期后释放"""
    dut.reset.value = 1
    dut.io_gpio_in.value = 0
    dut.io_temp_adc.value = 0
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
    """写GpioCtrl寄存器"""
    await axi_write(dut, addr, data, strb=0xF, prefix="io_axi")


async def read_reg(dut, addr):
    """读GpioCtrl寄存器"""
    return await axi_read(dut, addr, prefix="io_axi")


# ---------------------------------------------------------------------------
# 测试1: test_output_write_readback — 写GPIO_OUT→读回验证→检查io_gpio_out输出
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_output_write_readback(dut):
    """写GPIO_OUT寄存器→读回验证→检查io_gpio_out引脚输出"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 复位后GPIO_OUT应为0，io_gpio_out应为0
    out_val = await read_reg(dut, 0x00)
    assert (out_val & 0x7) == 0, \
        f"复位后GPIO_OUT应为0，实际={hex(out_val & 0x7)}"
    assert int(dut.io_gpio_out.value) == 0, \
        f"复位后io_gpio_out应为0，实际={int(dut.io_gpio_out.value)}"

    # 写入0x7（全部3个LED亮）
    await write_reg(dut, 0x00, 0x7)
    await RisingEdge(dut.clk)

    # 读回验证
    out_val = await read_reg(dut, 0x00)
    assert (out_val & 0x7) == 0x7, \
        f"GPIO_OUT读回应为0x7，实际={hex(out_val & 0x7)}"

    # io_gpio_out引脚应为0x7
    assert int(dut.io_gpio_out.value) == 0x7, \
        f"io_gpio_out应为0x7，实际={int(dut.io_gpio_out.value)}"

    # 写入0x5（LED0和LED2亮，LED1灭）
    await write_reg(dut, 0x00, 0x5)
    await RisingEdge(dut.clk)

    out_val = await read_reg(dut, 0x00)
    assert (out_val & 0x7) == 0x5, \
        f"GPIO_OUT读回应为0x5，实际={hex(out_val & 0x7)}"
    assert int(dut.io_gpio_out.value) == 0x5, \
        f"io_gpio_out应为0x5，实际={int(dut.io_gpio_out.value)}"

    # 写入0x0（全部LED灭）
    await write_reg(dut, 0x00, 0x0)
    await RisingEdge(dut.clk)

    out_val = await read_reg(dut, 0x00)
    assert (out_val & 0x7) == 0x0, \
        f"GPIO_OUT读回应为0x0，实际={hex(out_val & 0x7)}"
    assert int(dut.io_gpio_out.value) == 0x0, \
        f"io_gpio_out应为0x0，实际={int(dut.io_gpio_out.value)}"


# ---------------------------------------------------------------------------
# 测试2: test_input_sampling — 驱动gpio_in→读GPIO_IN寄存器验证
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_input_sampling(dut):
    """驱动gpio_in引脚→读GPIO_IN寄存器验证只读行为"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 初始gpio_in=0，读GPIO_IN应为0
    in_val = await read_reg(dut, 0x04)
    assert (in_val & 0x3) == 0, \
        f"初始GPIO_IN应为0，实际={hex(in_val & 0x3)}"

    # 驱动gpio_in = 0x3（card_detect=1, reset_button=1）
    dut.io_gpio_in.value = 0x3
    await RisingEdge(dut.clk)

    in_val = await read_reg(dut, 0x04)
    assert (in_val & 0x3) == 0x3, \
        f"GPIO_IN应反映外部输入0x3，实际={hex(in_val & 0x3)}"

    # 驱动gpio_in = 0x1（只有card_detect=1）
    dut.io_gpio_in.value = 0x1
    await RisingEdge(dut.clk)

    in_val = await read_reg(dut, 0x04)
    assert (in_val & 0x3) == 0x1, \
        f"GPIO_IN应为0x1，实际={hex(in_val & 0x3)}"

    # 尝试写入GPIO_IN（只读，写入应被忽略）
    await write_reg(dut, 0x04, 0x0)
    await RisingEdge(dut.clk)

    # gpio_in仍为0x1，读回应仍为0x1
    in_val = await read_reg(dut, 0x04)
    assert (in_val & 0x3) == 0x1, \
        f"GPIO_IN只读，写入后仍应为0x1，实际={hex(in_val & 0x3)}"

    # 驱动gpio_in = 0x2（只有reset_button=1）
    dut.io_gpio_in.value = 0x2
    await RisingEdge(dut.clk)

    in_val = await read_reg(dut, 0x04)
    assert (in_val & 0x3) == 0x2, \
        f"GPIO_IN应跟随输入变为0x2，实际={hex(in_val & 0x3)}"


# ---------------------------------------------------------------------------
# 测试3: test_temp_adc_passthrough — 驱动temp_adc→检查temp_out直通输出
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_temp_adc_passthrough(dut):
    """驱动temp_adc引脚→验证temp_out直通输出"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 初始temp_adc=0，temp_out应为0
    assert int(dut.io_temp_out.value) == 0, \
        f"初始io_temp_out应为0，实际={int(dut.io_temp_out.value)}"

    # 温度 = 25°C × 16 = 400 = 0x190
    dut.io_temp_adc.value = 400
    await RisingEdge(dut.clk)

    assert int(dut.io_temp_out.value) == 400, \
        f"io_temp_out应为400（25°C×16），实际={int(dut.io_temp_out.value)}"

    # 温度 = 85°C × 16 = 1360 = 0x550
    dut.io_temp_adc.value = 1360
    await RisingEdge(dut.clk)

    assert int(dut.io_temp_out.value) == 1360, \
        f"io_temp_out应为1360（85°C×16），实际={int(dut.io_temp_out.value)}"

    # 最大温度测试: 65535
    dut.io_temp_adc.value = 0xFFFF
    await RisingEdge(dut.clk)

    assert int(dut.io_temp_out.value) == 0xFFFF, \
        f"io_temp_out应为0xFFFF（最大值），实际={hex(int(dut.io_temp_out.value))}"

    # 回到0
    dut.io_temp_adc.value = 0
    await RisingEdge(dut.clk)

    assert int(dut.io_temp_out.value) == 0, \
        f"io_temp_out应回到0，实际={int(dut.io_temp_out.value)}"
