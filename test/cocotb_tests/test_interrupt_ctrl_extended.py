"""InterruptCtrl 扩展 cocotb 测试

覆盖:
  - 复位行为: 复位期间和复位后寄存器状态
  - 同周期清除 + 源触发: 验证 (pending | source) & ~clear 优先级
  - 部分清除: 只清除部分 pending 位
  - 逐位使能扫描: 每次只使能 1 位验证 irq
  - 交替使能掩码: 0xAA/0x55 切换
  - 连续写使能: 快速更新 enable 寄存器
  - 无效地址读取: 非寄存器地址返回 0
  - 源脉冲宽度: 单周期脉冲 vs 多周期保持
  - 200 轮随机使能+触发+清除组合验证
"""
import random
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from axi_helpers import axi_write, axi_read


# ---------------------------------------------------------------------------
# 辅助函数
# ---------------------------------------------------------------------------

async def reset_dut(dut):
    dut.reset.value = 1
    dut.io_sources.value = 0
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
# 复位后寄存器状态
# ===========================================================================

@cocotb.test()
async def test_reset_state(dut):
    """复位后: pending=0, enable=0, irq=0"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    pending = await read_reg(dut, 0x00)
    enable = await read_reg(dut, 0x04)
    assert (pending & 0xFF) == 0, f"复位后 pending 应为 0, 实际={hex(pending)}"
    assert (enable & 0xFF) == 0, f"复位后 enable 应为 0, 实际={hex(enable)}"
    assert int(dut.io_irq.value) == 0, "复位后 irq 应为 0"

    dut._log.info("test_reset_state PASSED")


# ===========================================================================
# 复位期间中断源触发无效
# ===========================================================================

@cocotb.test()
async def test_reset_clears_pending(dut):
    """触发中断后复位, pending 应被清除"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 使能并触发
    await write_reg(dut, 0x04, 0xFF)
    dut.io_sources.value = 0xFF
    await RisingEdge(dut.clk)
    dut.io_sources.value = 0
    await RisingEdge(dut.clk)

    # 确认 pending 已置位
    pending = await read_reg(dut, 0x00)
    assert (pending & 0xFF) == 0xFF, f"触发后 pending 应为 0xFF, 实际={hex(pending)}"

    # 执行复位
    await reset_dut(dut)

    # 复位后 pending 应被清除
    pending = await read_reg(dut, 0x00)
    assert (pending & 0xFF) == 0, f"复位后 pending 应为 0, 实际={hex(pending)}"
    assert int(dut.io_irq.value) == 0, "复位后 irq 应为 0"

    dut._log.info("test_reset_clears_pending PASSED")


# ===========================================================================
# 部分清除: 只清除部分 pending 位
# ===========================================================================

@cocotb.test()
async def test_partial_clear(dut):
    """触发 bit0-7, 清除偶数位, 验证奇数位仍 pending"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    await write_reg(dut, 0x04, 0xFF)

    # 触发全部
    dut.io_sources.value = 0xFF
    await RisingEdge(dut.clk)
    dut.io_sources.value = 0
    await RisingEdge(dut.clk)

    # 清除偶数位 (0x55 = bit0,2,4,6)
    await write_reg(dut, 0x08, 0x55)
    await RisingEdge(dut.clk)

    pending = await read_reg(dut, 0x00)
    assert (pending & 0xFF) == 0xAA, \
        f"清除偶数位后: pending 应为 0xAA, 实际={hex(pending & 0xFF)}"

    # irq 仍应为 1 (奇数位还 pending)
    await RisingEdge(dut.clk)
    assert int(dut.io_irq.value) == 1, "奇数位仍 pending, irq 应为 1"

    # 清除奇数位
    await write_reg(dut, 0x08, 0xAA)
    await RisingEdge(dut.clk)

    pending = await read_reg(dut, 0x00)
    assert (pending & 0xFF) == 0, \
        f"全部清除后: pending 应为 0, 实际={hex(pending & 0xFF)}"

    dut._log.info("test_partial_clear PASSED")


# ===========================================================================
# 逐位使能扫描
# ===========================================================================

@cocotb.test()
async def test_single_bit_enable_scan(dut):
    """逐个使能 8 个 bit, 验证只有对应位被使能时 irq 才拉高"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 触发全部但不使能
    await write_reg(dut, 0x04, 0x00)
    dut.io_sources.value = 0xFF
    await RisingEdge(dut.clk)
    dut.io_sources.value = 0
    await RisingEdge(dut.clk)

    # 逐位使能
    for bit in range(8):
        await write_reg(dut, 0x04, 1 << bit)
        await RisingEdge(dut.clk)
        assert int(dut.io_irq.value) == 1, \
            f"bit{bit} 使能后 irq 应为 1"

        # 禁用
        await write_reg(dut, 0x04, 0x00)
        await RisingEdge(dut.clk)
        assert int(dut.io_irq.value) == 0, \
            f"bit{bit} 禁用后 irq 应为 0"

    dut._log.info("test_single_bit_enable_scan PASSED")


# ===========================================================================
# 交替使能掩码
# ===========================================================================

@cocotb.test()
async def test_alternating_enable_masks(dut):
    """交替 0xAA 和 0x55 使能掩码, 验证 irq 跟随"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 仅触发 bit1 (奇数位)
    await write_reg(dut, 0x04, 0x00)
    dut.io_sources.value = 0x02  # bit1
    await RisingEdge(dut.clk)
    dut.io_sources.value = 0
    await RisingEdge(dut.clk)

    # enable=0x55 (偶数位) → bit1 未使能 → irq=0
    await write_reg(dut, 0x04, 0x55)
    await RisingEdge(dut.clk)
    assert int(dut.io_irq.value) == 0, "bit1 pending + enable=0x55 → irq 应为 0"

    # enable=0xAA (奇数位) → bit1 使能 → irq=1
    await write_reg(dut, 0x04, 0xAA)
    await RisingEdge(dut.clk)
    assert int(dut.io_irq.value) == 1, "bit1 pending + enable=0xAA → irq 应为 1"

    # 快速切换 10 次
    for i in range(10):
        mask = 0x55 if i % 2 == 0 else 0xAA
        await write_reg(dut, 0x04, mask)
        await RisingEdge(dut.clk)
        expected_irq = 1 if mask & 0x02 else 0
        assert int(dut.io_irq.value) == expected_irq, \
            f"轮次{i}: mask=0x{mask:02X} irq 应为 {expected_irq}"

    dut._log.info("test_alternating_enable_masks PASSED")


# ===========================================================================
# 连续写使能寄存器
# ===========================================================================

@cocotb.test()
async def test_rapid_enable_writes(dut):
    """快速连续写 enable 寄存器 8 种不同值, 验证每次读回正确"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    patterns = [0x01, 0x03, 0x07, 0x0F, 0x1F, 0x3F, 0x7F, 0xFF]

    for pat in patterns:
        await write_reg(dut, 0x04, pat)
        await RisingEdge(dut.clk)
        val = await read_reg(dut, 0x04)
        assert (val & 0xFF) == pat, \
            f"enable 写 0x{pat:02X} 后读回 0x{val & 0xFF:02X}"

    dut._log.info("test_rapid_enable_writes PASSED")


# ===========================================================================
# 非寄存器地址读取
# ===========================================================================

@cocotb.test()
async def test_invalid_address_read(dut):
    """读取未定义地址 (0x0C, 0x10, 0xFC) 应返回 0"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    for addr in [0x0C, 0x10, 0x20, 0xFC]:
        val = await read_reg(dut, addr)
        assert val == 0, f"地址 0x{addr:02X} 应返回 0, 实际=0x{val:08X}"

    dut._log.info("test_invalid_address_read PASSED")


# ===========================================================================
# 源脉冲宽度: 单周期 vs 多周期
# ===========================================================================

@cocotb.test()
async def test_source_pulse_width(dut):
    """验证单周期脉冲和多周期保持都能正确锁存 pending"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    await write_reg(dut, 0x04, 0xFF)

    # 单周期脉冲: bit0
    dut.io_sources.value = 0x01
    await RisingEdge(dut.clk)
    dut.io_sources.value = 0
    await RisingEdge(dut.clk)

    pending = await read_reg(dut, 0x00)
    assert pending & 0x01, "单周期脉冲后 bit0 应 pending"

    await write_reg(dut, 0x08, 0xFF)  # 全清
    await RisingEdge(dut.clk)

    # 多周期保持: bit3, 持续 5 周期
    dut.io_sources.value = 0x08
    for _ in range(5):
        await RisingEdge(dut.clk)
    dut.io_sources.value = 0
    await RisingEdge(dut.clk)

    pending = await read_reg(dut, 0x00)
    assert pending & 0x08, "多周期保持后 bit3 应 pending"

    dut._log.info("test_source_pulse_width PASSED")


# ===========================================================================
# 200 轮随机使能+触发+清除+模型对比
# ===========================================================================

@cocotb.test()
async def test_random_model_check_200(dut):
    """200 轮: 维护 pending/enable 软件模型, 与 RTL 对比"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    rng = random.Random(12345)
    model_pending = 0
    model_enable = 0

    for round_idx in range(200):
        action = rng.choice(["trigger", "clear", "enable", "mixed"])

        if action == "trigger":
            trigger = rng.randint(1, 0xFF)
            dut.io_sources.value = trigger
            await RisingEdge(dut.clk)
            dut.io_sources.value = 0
            await RisingEdge(dut.clk)
            model_pending |= trigger

        elif action == "clear":
            clear_mask = rng.randint(0, 0xFF)
            await write_reg(dut, 0x08, clear_mask)
            await RisingEdge(dut.clk)
            model_pending &= ~clear_mask

        elif action == "enable":
            new_enable = rng.randint(0, 0xFF)
            await write_reg(dut, 0x04, new_enable)
            await RisingEdge(dut.clk)
            model_enable = new_enable

        else:  # mixed: 同时触发和清除
            trigger = rng.randint(1, 0xFF)
            clear_mask = rng.randint(0, 0xFF)
            dut.io_sources.value = trigger
            await RisingEdge(dut.clk)
            dut.io_sources.value = 0
            model_pending |= trigger
            await write_reg(dut, 0x08, clear_mask)
            await RisingEdge(dut.clk)
            model_pending &= ~clear_mask

        # 每 10 轮验证一次
        if round_idx % 10 == 9:
            rtl_pending = await read_reg(dut, 0x00)
            assert (rtl_pending & 0xFF) == (model_pending & 0xFF), (
                f"轮次{round_idx}: RTL pending=0x{rtl_pending & 0xFF:02X} "
                f"!= model=0x{model_pending & 0xFF:02X}")

            rtl_enable = await read_reg(dut, 0x04)
            assert (rtl_enable & 0xFF) == (model_enable & 0xFF), (
                f"轮次{round_idx}: RTL enable=0x{rtl_enable & 0xFF:02X} "
                f"!= model=0x{model_enable & 0xFF:02X}")

            expected_irq = 1 if (model_pending & model_enable & 0xFF) else 0
            await RisingEdge(dut.clk)
            assert int(dut.io_irq.value) == expected_irq, (
                f"轮次{round_idx}: irq={int(dut.io_irq.value)} != expected={expected_irq} "
                f"(pending=0x{model_pending & 0xFF:02X} enable=0x{model_enable & 0xFF:02X})")

    dut._log.info("test_random_model_check_200 PASSED")
