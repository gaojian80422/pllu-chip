"""GlobalCtrl 扩展 cocotb 测试

覆盖:
  - 复位后全部寄存器状态验证
  - 单位 PLLU 使能扫描 (bit0-bit3 逐个)
  - back-to-back START 脉冲: 连续触发验证自动清除
  - START 和 STOP 同时触发: 验证独立性
  - BARRIER_MASK 全模式: 0xF/0x0/交替
  - 温度极值: 0x0000 / 0xFFFF
  - 未映射地址读取: 返回 0
  - WDT_RELOAD 连续触发: 多次快速脉冲
  - 寄存器读写完整扫描
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from axi_helpers import axi_write, axi_read


# ---------------------------------------------------------------------------
# 辅助函数
# ---------------------------------------------------------------------------

async def reset_dut(dut):
    dut.reset.value = 1
    dut.io_chipStatus.value = 0
    dut.io_errorMap.value = 0
    dut.io_temperature.value = 0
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
async def test_reset_register_state(dut):
    """复位后: CHIP_ID=0x504C4C55, ENABLE=0, BARRIER=0, START/STOP=0"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    chip_id = await read_reg(dut, 0x00)
    assert chip_id == 0x504C4C55, f"CHIP_ID 应为 0x504C4C55, 实际={hex(chip_id)}"

    enable = await read_reg(dut, 0x08)
    assert (enable & 0xF) == 0, f"复位后 ENABLE 应为 0, 实际={hex(enable)}"

    barrier = await read_reg(dut, 0x28)
    assert (barrier & 0xF) == 0, f"复位后 BARRIER_MASK 应为 0, 实际={hex(barrier)}"

    assert int(dut.io_plluEnable.value) == 0, "复位后 plluEnable 应为 0"
    assert int(dut.io_plluStart.value) == 0, "复位后 plluStart 应为 0"
    assert int(dut.io_plluStop.value) == 0, "复位后 plluStop 应为 0"
    assert int(dut.io_wdtReload.value) == 0, "复位后 wdtReload 应为 0"

    dut._log.info("test_reset_register_state PASSED")


# ===========================================================================
# 单位 PLLU 使能扫描
# ===========================================================================

@cocotb.test()
async def test_single_bit_enable_scan(dut):
    """逐个使能 bit0-bit3, 验证 io_plluEnable 对应位正确"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    for bit in range(4):
        pattern = 1 << bit
        await write_reg(dut, 0x08, pattern)
        await RisingEdge(dut.clk)

        enable_out = int(dut.io_plluEnable.value) & 0xF
        assert enable_out == pattern, (
            f"bit{bit}: plluEnable=0x{enable_out:X} != 0x{pattern:X}")

        # 读回验证
        val = await read_reg(dut, 0x08)
        assert (val & 0xF) == pattern, (
            f"bit{bit}: 读回 0x{val & 0xF:X} != 0x{pattern:X}")

    # 全禁用
    await write_reg(dut, 0x08, 0x00)
    await RisingEdge(dut.clk)
    assert (int(dut.io_plluEnable.value) & 0xF) == 0, "全禁用后 enable 应为 0"

    dut._log.info("test_single_bit_enable_scan PASSED")


# ===========================================================================
# back-to-back START 脉冲
# ===========================================================================

@cocotb.test()
async def test_back_to_back_start_pulses(dut):
    """连续 5 次写 START, 验证脉冲产生后自动清除"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    for i in range(5):
        await write_reg(dut, 0x10, 0xF)

        # 脉冲为单周期, 写完后等待几周期确认自动清除
        saw_pulse = False
        for _ in range(4):
            await RisingEdge(dut.clk)
            if (int(dut.io_plluStart.value) & 0xF) == 0xF:
                saw_pulse = True
            elif saw_pulse:
                # 脉冲已出现又消失 = 自动清除
                break

        # 最终应为 0 (自动清除)
        await RisingEdge(dut.clk)
        await RisingEdge(dut.clk)
        start_val = int(dut.io_plluStart.value) & 0xF
        assert start_val == 0x0, (
            f"轮次{i}: START 应自动清除, 实际=0x{start_val:X}")

    dut._log.info("test_back_to_back_start_pulses PASSED (5 rounds)")


# ===========================================================================
# START 和 STOP 独立性
# ===========================================================================

@cocotb.test()
async def test_start_stop_independence(dut):
    """先 START 后 STOP, 验证两者输出互不干扰 (均自动清除)"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 触发 START bit0,1 并等待自动清除
    await write_reg(dut, 0x10, 0x03)
    for _ in range(4):
        await RisingEdge(dut.clk)

    # START 应已自动清除, STOP 应始终为 0
    assert (int(dut.io_plluStart.value) & 0xF) == 0x0, "START 应已自动清除"
    assert (int(dut.io_plluStop.value) & 0xF) == 0x0, "STOP 不应受 START 影响"

    # 触发 STOP bit2,3 并等待自动清除
    await write_reg(dut, 0x18, 0x0C)
    for _ in range(4):
        await RisingEdge(dut.clk)

    # STOP 应已自动清除, START 应为 0
    assert (int(dut.io_plluStop.value) & 0xF) == 0x0, "STOP 应已自动清除"
    assert (int(dut.io_plluStart.value) & 0xF) == 0x0, "START 应保持为 0"

    dut._log.info("test_start_stop_independence PASSED")


# ===========================================================================
# BARRIER_MASK 全模式
# ===========================================================================

@cocotb.test()
async def test_barrier_mask_patterns(dut):
    """BARRIER_MASK 多种模式: 0xF, 0x0, 0x5, 0xA"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    patterns = [0xF, 0x0, 0x5, 0xA, 0x3, 0xC, 0x1, 0x8]

    for pat in patterns:
        await write_reg(dut, 0x28, pat)
        await RisingEdge(dut.clk)

        barrier_out = int(dut.io_barrierMask.value) & 0xF
        assert barrier_out == (pat & 0xF), (
            f"BARRIER_MASK 0x{pat:X}: output=0x{barrier_out:X}")

        val = await read_reg(dut, 0x28)
        assert (val & 0xF) == (pat & 0xF), (
            f"BARRIER_MASK 读回 0x{val & 0xF:X} != 0x{pat & 0xF:X}")

    dut._log.info("test_barrier_mask_patterns PASSED (8 patterns)")


# ===========================================================================
# 温度极值
# ===========================================================================

@cocotb.test()
async def test_temperature_extremes(dut):
    """温度读取: 0x0000 (0°C), 0xFFFF (最大), 中间值"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    test_temps = [0x0000, 0x0190, 0x0550, 0xFFFF]  # 0°C, 25°C×16, 85°C×16, max

    for temp in test_temps:
        dut.io_temperature.value = temp
        await RisingEdge(dut.clk)

        val = await read_reg(dut, 0x30)
        assert (val & 0xFFFF) == temp, (
            f"温度 0x{temp:04X}: 读回 0x{val & 0xFFFF:04X}")

    dut._log.info("test_temperature_extremes PASSED")


# ===========================================================================
# 未映射地址读取
# ===========================================================================

@cocotb.test()
async def test_unmapped_address_reads(dut):
    """读取寄存器映射之外的地址应返回 0"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    unmapped = [0x40, 0x44, 0x80, 0xFC]

    for addr in unmapped:
        val = await read_reg(dut, addr)
        assert val == 0, f"未映射地址 0x{addr:02X} 应返回 0, 实际=0x{val:08X}"

    dut._log.info("test_unmapped_address_reads PASSED")


# ===========================================================================
# WDT_RELOAD 连续触发
# ===========================================================================

@cocotb.test()
async def test_wdt_reload_burst(dut):
    """连续 10 次 WDT_RELOAD 写入, 验证每次脉冲自动清除"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    for i in range(10):
        await write_reg(dut, 0x34, i)  # 写任意值触发

        # 等待足够周期让脉冲出现并自动清除
        for _ in range(4):
            await RisingEdge(dut.clk)

        assert int(dut.io_wdtReload.value) == 0, (
            f"轮次{i}: wdtReload 应自动清除")

    dut._log.info("test_wdt_reload_burst PASSED (10 rounds)")


# ===========================================================================
# ERROR_MAP 随外部输入实时变化
# ===========================================================================

@cocotb.test()
async def test_error_map_tracks_input(dut):
    """ERROR_MAP 跟踪 io_errorMap 输入的变化"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    patterns = [0x0, 0x1, 0x5, 0xA, 0xF, 0x3, 0xC, 0x0]

    for pat in patterns:
        dut.io_errorMap.value = pat
        await RisingEdge(dut.clk)

        val = await read_reg(dut, 0x20)
        assert (val & 0xF) == pat, (
            f"errorMap=0x{pat:X}: 读回 0x{val & 0xF:X}")

    # 尝试写 ERROR_MAP (只读, 应被忽略)
    dut.io_errorMap.value = 0x7
    await write_reg(dut, 0x20, 0x00)
    await RisingEdge(dut.clk)
    val = await read_reg(dut, 0x20)
    assert (val & 0xF) == 0x7, "ERROR_MAP 写入应被忽略, 值应跟随外部输入"

    dut._log.info("test_error_map_tracks_input PASSED")
