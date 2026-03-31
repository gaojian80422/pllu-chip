"""GpioCtrl 扩展 cocotb 测试

覆盖:
  - 复位后全部寄存器状态
  - GPIO_DIR 方向寄存器读写
  - GPIO_OUT 位掩码: 写 0xFF 只保留低 3 位
  - GPIO_IN 只读验证: 多种写尝试不影响
  - 无效地址读取返回 0
  - 快速交替写 GPIO_OUT
  - GPIO_IN 随外部输入实时变化
  - temp_adc 全 16-bit 范围直通
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from axi_helpers import axi_write, axi_read


async def reset_dut(dut):
    dut.reset.value = 1
    dut.io_gpio_in.value = 0
    dut.io_temp_adc.value = 0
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
    await axi_write(dut, addr, data, strb=0xF, prefix="io_axi")


async def read_reg(dut, addr):
    return await axi_read(dut, addr, prefix="io_axi")


# ===========================================================================
# 复位后全部寄存器状态
# ===========================================================================

@cocotb.test()
async def test_reset_state(dut):
    """复位后: GPIO_OUT=0, GPIO_IN=0, GPIO_DIR=0, gpio_out=0, temp_out=0"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    out_val = await read_reg(dut, 0x00)
    assert (out_val & 0x7) == 0, f"复位后 GPIO_OUT 应为 0, 实际={hex(out_val)}"

    in_val = await read_reg(dut, 0x04)
    assert (in_val & 0x3) == 0, f"复位后 GPIO_IN 应为 0, 实际={hex(in_val)}"

    dir_val = await read_reg(dut, 0x08)
    assert (dir_val & 0x7) == 0, f"复位后 GPIO_DIR 应为 0, 实际={hex(dir_val)}"

    assert int(dut.io_gpio_out.value) == 0, "复位后 io_gpio_out 应为 0"
    assert int(dut.io_temp_out.value) == 0, "复位后 io_temp_out 应为 0"

    dut._log.info("test_reset_state PASSED")


# ===========================================================================
# GPIO_DIR 方向寄存器
# ===========================================================================

@cocotb.test()
async def test_dir_register_rw(dut):
    """GPIO_DIR 寄存器读写: 多种模式验证"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    patterns = [0x7, 0x0, 0x5, 0x3, 0x1, 0x6, 0x4, 0x2]

    for pat in patterns:
        await write_reg(dut, 0x08, pat)
        await RisingEdge(dut.clk)
        val = await read_reg(dut, 0x08)
        assert (val & 0x7) == pat, (
            f"GPIO_DIR 写 0x{pat:X} 读回 0x{val & 0x7:X}")

    dut._log.info("test_dir_register_rw PASSED (8 patterns)")


# ===========================================================================
# GPIO_OUT 位掩码
# ===========================================================================

@cocotb.test()
async def test_output_bit_masking(dut):
    """GPIO_OUT 写 0xFF 只保留低 3 位, 高位忽略"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    await write_reg(dut, 0x00, 0xFF)
    await RisingEdge(dut.clk)
    val = await read_reg(dut, 0x00)
    assert (val & 0x7) == 0x7, f"写 0xFF 后 GPIO_OUT 低 3 位应为 0x7, 实际={hex(val & 0x7)}"
    assert int(dut.io_gpio_out.value) == 0x7, (
        f"io_gpio_out 应为 0x7, 实际={int(dut.io_gpio_out.value)}")

    await write_reg(dut, 0x00, 0xFFFFFFFF)
    await RisingEdge(dut.clk)
    val = await read_reg(dut, 0x00)
    assert (val & 0x7) == 0x7, "写 0xFFFFFFFF 后低 3 位应为 0x7"

    dut._log.info("test_output_bit_masking PASSED")


# ===========================================================================
# GPIO_IN 只读验证
# ===========================================================================

@cocotb.test()
async def test_input_readonly_robust(dut):
    """GPIO_IN 只读: 多种写入尝试均不影响, 值跟随外部输入"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    dut.io_gpio_in.value = 0x3
    await RisingEdge(dut.clk)

    # 尝试写入 GPIO_IN 多种值
    for write_val in [0x0, 0x1, 0x2, 0xFF]:
        await write_reg(dut, 0x04, write_val)
        await RisingEdge(dut.clk)
        val = await read_reg(dut, 0x04)
        assert (val & 0x3) == 0x3, (
            f"GPIO_IN 写 {hex(write_val)} 后仍应为 0x3, 实际={hex(val & 0x3)}")

    dut._log.info("test_input_readonly_robust PASSED")


# ===========================================================================
# 无效地址读取
# ===========================================================================

@cocotb.test()
async def test_invalid_address_read(dut):
    """读取未定义地址应返回 0"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    for addr in [0x0C, 0x10, 0x20, 0xFC]:
        val = await read_reg(dut, addr)
        assert val == 0, f"未定义地址 0x{addr:02X} 应返回 0, 实际=0x{val:08X}"

    dut._log.info("test_invalid_address_read PASSED")


# ===========================================================================
# 快速交替写 GPIO_OUT
# ===========================================================================

@cocotb.test()
async def test_rapid_output_writes(dut):
    """快速连续写 GPIO_OUT 8 种模式, 每次引脚输出正确"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    for pat in range(8):  # 0x0 到 0x7
        await write_reg(dut, 0x00, pat)
        await RisingEdge(dut.clk)
        assert int(dut.io_gpio_out.value) == pat, (
            f"GPIO_OUT={pat}: io_gpio_out={int(dut.io_gpio_out.value)}")

    dut._log.info("test_rapid_output_writes PASSED (8 patterns)")


# ===========================================================================
# GPIO_IN 随外部输入实时变化
# ===========================================================================

@cocotb.test()
async def test_input_tracks_external(dut):
    """GPIO_IN 逐位切换跟随外部输入"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    for pattern in [0x0, 0x1, 0x2, 0x3, 0x2, 0x1, 0x0]:
        dut.io_gpio_in.value = pattern
        await RisingEdge(dut.clk)
        val = await read_reg(dut, 0x04)
        assert (val & 0x3) == pattern, (
            f"GPIO_IN 外部={pattern}: 读回={val & 0x3}")

    dut._log.info("test_input_tracks_external PASSED")


# ===========================================================================
# temp_adc 全范围直通
# ===========================================================================

@cocotb.test()
async def test_temp_adc_full_range(dut):
    """temp_adc → temp_out 全 16-bit 范围直通验证"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    test_vals = [0x0000, 0x0001, 0x00FF, 0x0100, 0x1234, 0x7FFF, 0x8000, 0xFFFE, 0xFFFF]

    for temp in test_vals:
        dut.io_temp_adc.value = temp
        await RisingEdge(dut.clk)
        assert int(dut.io_temp_out.value) == temp, (
            f"temp_adc=0x{temp:04X}: temp_out=0x{int(dut.io_temp_out.value):04X}")

    dut._log.info("test_temp_adc_full_range PASSED (9 values)")
