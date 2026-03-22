# test/cocotb_tests/test_interrupt_ctrl.py
"""InterruptCtrl cocotb验证测试

RTL端口 (来自InterruptCtrl.v, SpinalHDL生成):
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
    io_sources[8:0] — 中断源输入 (9源: bit0-7原有 + bit8 UART)
    io_irq          — 中断输出
    clk / reset     — 时钟/复位(高有效)

寄存器映射:
  0x00 INT_PENDING (RO)
  0x04 INT_ENABLE  (RW)
  0x08 INT_CLEAR   (W1C)
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer
from axi_helpers import axi_write, axi_read


# ---------------------------------------------------------------------------
# 本地复位辅助函数（reset高有效，与reset_dut不同）
# ---------------------------------------------------------------------------
async def reset_dut(dut):
    """高有效复位：拉高reset 3周期"""
    dut.reset.value = 1
    dut.io_sources.value = 0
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


# ---------------------------------------------------------------------------
# 覆盖axi_helpers的write/read以使用"io_axi"前缀（与axi_helpers默认一致）
# ---------------------------------------------------------------------------
async def write_reg(dut, addr, data):
    """写InterruptCtrl寄存器"""
    await axi_write(dut, addr, data, strb=0xF, prefix="io_axi")


async def read_reg(dut, addr):
    """读InterruptCtrl寄存器，返回值"""
    return await axi_read(dut, addr, prefix="io_axi")


# ---------------------------------------------------------------------------
# 测试1: 单个中断源触发→pending置位→irq拉高
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_single_source_trigger(dut):
    """单个中断源触发→pending置位→irq拉高"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 先使能所有中断
    await write_reg(dut, 0x04, 0xFF)

    # 触发第0个中断源（拉高一周期）
    dut.io_sources.value = 0x01
    await RisingEdge(dut.clk)
    dut.io_sources.value = 0

    # 等一周期让pending更新
    await RisingEdge(dut.clk)

    # 读pending
    pending = await read_reg(dut, 0x00)
    assert pending & 0x01, f"pending bit0应为1，实际={hex(pending)}"

    # irq应拉高
    await RisingEdge(dut.clk)
    assert int(dut.io_irq.value) == 1, f"irq应为1，实际={int(dut.io_irq.value)}"


# ---------------------------------------------------------------------------
# 测试2: 使能掩码屏蔽→source触发但irq不拉高
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_enable_mask(dut):
    """使能掩码屏蔽→source触发但irq不拉高"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # enable=0x00（全屏蔽）
    await write_reg(dut, 0x04, 0x00)

    # 触发第2个中断源
    dut.io_sources.value = 0x04
    await RisingEdge(dut.clk)
    dut.io_sources.value = 0
    await RisingEdge(dut.clk)

    # pending应置位
    pending = await read_reg(dut, 0x00)
    assert pending & 0x04, f"pending bit2应为1，实际={hex(pending)}"

    # irq应为0（被掩码屏蔽）
    await RisingEdge(dut.clk)
    assert int(dut.io_irq.value) == 0, f"irq应为0（掩码屏蔽），实际={int(dut.io_irq.value)}"


# ---------------------------------------------------------------------------
# 测试3: W1C清除→写1清除对应pending位
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_w1c_clear(dut):
    """W1C清除→写1清除对应pending位"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 使能所有，触发第1个中断源
    await write_reg(dut, 0x04, 0xFF)
    dut.io_sources.value = 0x02
    await RisingEdge(dut.clk)
    dut.io_sources.value = 0
    await RisingEdge(dut.clk)

    # 确认pending bit1已置位
    pending = await read_reg(dut, 0x00)
    assert pending & 0x02, f"清除前pending bit1应为1，实际={hex(pending)}"

    # 写INT_CLEAR清除bit1
    await write_reg(dut, 0x08, 0x02)
    await RisingEdge(dut.clk)

    # 读pending应为0
    pending = await read_reg(dut, 0x00)
    assert not (pending & 0x02), f"清除后pending bit1应为0，实际={hex(pending)}"

    # irq应为0
    assert int(dut.io_irq.value) == 0, f"清除后irq应为0，实际={int(dut.io_irq.value)}"


# ---------------------------------------------------------------------------
# 测试4: 8个中断源全部触发和清除
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_all_8_sources(dut):
    """8个中断源全部触发和清除"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 使能全部
    await write_reg(dut, 0x04, 0xFF)

    # 一次性触发所有8个源
    dut.io_sources.value = 0xFF
    await RisingEdge(dut.clk)
    dut.io_sources.value = 0
    await RisingEdge(dut.clk)

    # pending应全部置位
    pending = await read_reg(dut, 0x00)
    assert pending == 0xFF, f"全部pending应为0xFF，实际={hex(pending)}"
    assert int(dut.io_irq.value) == 1, "所有源触发后irq应为1"

    # 清除全部
    await write_reg(dut, 0x08, 0xFF)
    await RisingEdge(dut.clk)

    # pending应全部清除
    pending = await read_reg(dut, 0x00)
    assert pending == 0x00, f"全清后pending应为0，实际={hex(pending)}"
    assert int(dut.io_irq.value) == 0, "全清后irq应为0"


# ---------------------------------------------------------------------------
# 测试5: 多源逐个触发，pending位独立维护
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_priority_maintained(dut):
    """多源逐个触发，pending位独立维护"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    await write_reg(dut, 0x04, 0xFF)

    # 依次触发第0、3、7个中断源
    for bit in [0, 3, 7]:
        dut.io_sources.value = 1 << bit
        await RisingEdge(dut.clk)
    dut.io_sources.value = 0
    await RisingEdge(dut.clk)

    # pending应有bit0、bit3、bit7
    expected = (1 << 0) | (1 << 3) | (1 << 7)
    pending = await read_reg(dut, 0x00)
    assert (pending & expected) == expected, f"pending应包含bit0/3/7，实际={hex(pending)}"

    # 逐个清除bit0
    await write_reg(dut, 0x08, 0x01)
    await RisingEdge(dut.clk)
    pending = await read_reg(dut, 0x00)
    assert not (pending & 0x01), f"清除bit0后pending[0]应为0，实际={hex(pending)}"
    assert pending & (1 << 3), f"bit3应仍然置位，实际={hex(pending)}"
    assert pending & (1 << 7), f"bit7应仍然置位，实际={hex(pending)}"


# ---------------------------------------------------------------------------
# 测试6: 源持续拉高→清除后立即重新pending
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_source_held_high(dut):
    """源持续拉高→清除后立即重新pending"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    await write_reg(dut, 0x04, 0xFF)

    # 源bit5持续拉高
    dut.io_sources.value = 0x20
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    # 确认pending已置位
    pending = await read_reg(dut, 0x00)
    assert pending & 0x20, f"持续源pending bit5应为1，实际={hex(pending)}"

    # 写清除（源仍然拉高）
    await write_reg(dut, 0x08, 0x20)
    # 清除和源置位同周期发生，pending应维持
    await RisingEdge(dut.clk)

    # 由于源持续高，清除后应立即重新pending
    pending = await read_reg(dut, 0x00)
    assert pending & 0x20, f"源持续高时清除后应立即重新pending，实际={hex(pending)}"

    # 停止源
    dut.io_sources.value = 0
    # 再次清除
    await write_reg(dut, 0x08, 0x20)
    await RisingEdge(dut.clk)
    pending = await read_reg(dut, 0x00)
    assert not (pending & 0x20), f"源停止后清除，pending bit5应为0，实际={hex(pending)}"


# ---------------------------------------------------------------------------
# 测试7: 动态切换enable→irq实时反映
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_enable_toggle(dut):
    """动态切换enable→irq实时反映"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 触发bit4，enable=0（屏蔽）
    await write_reg(dut, 0x04, 0x00)
    dut.io_sources.value = 0x10
    await RisingEdge(dut.clk)
    dut.io_sources.value = 0
    await RisingEdge(dut.clk)

    # irq应为0
    await RisingEdge(dut.clk)
    assert int(dut.io_irq.value) == 0, "enable=0时irq应为0"

    # 打开enable bit4
    await write_reg(dut, 0x04, 0x10)
    await RisingEdge(dut.clk)

    # irq应为1
    assert int(dut.io_irq.value) == 1, "enable bit4打开后irq应为1"

    # 关闭enable bit4
    await write_reg(dut, 0x04, 0x00)
    await RisingEdge(dut.clk)

    # irq应为0
    assert int(dut.io_irq.value) == 0, "enable bit4关闭后irq应为0"


# ---------------------------------------------------------------------------
# 测试8: 读回enable寄存器值
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_read_enable_register(dut):
    """读回enable寄存器值"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 写不同模式并读回
    test_patterns = [0x00, 0xFF, 0xA5, 0x55, 0xAA, 0x0F, 0xF0, 0x01]
    for pattern in test_patterns:
        await write_reg(dut, 0x04, pattern)
        await RisingEdge(dut.clk)
        val = await read_reg(dut, 0x04)
        assert (val & 0xFF) == pattern, f"enable读回应为{hex(pattern)}，实际={hex(val & 0xFF)}"


# ---------------------------------------------------------------------------
# 测试9: 第9源(bit8, UART)正确触发pending
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_int_ctrl_9_sources(dut):
    """I17: 第9源(bit8, UART)正确触发pending"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 使能全部9源 (0x1FF = 9 bits all set)
    await write_reg(dut, 0x04, 0x1FF)

    # 触发第9个中断源 (bit8 = UART)
    dut.io_sources.value = 0x100
    await RisingEdge(dut.clk)
    dut.io_sources.value = 0
    await RisingEdge(dut.clk)

    # 读pending, bit8应置位
    pending = await read_reg(dut, 0x00)
    assert pending & 0x100, f"bit8 should be pending, got 0x{pending:x}"

    # irq应拉高
    await RisingEdge(dut.clk)
    assert int(dut.io_irq.value) == 1, f"irq应为1 (bit8 enabled+pending)"

    # W1C清除bit8
    await write_reg(dut, 0x08, 0x100)
    await RisingEdge(dut.clk)

    # pending bit8应清除
    pending2 = await read_reg(dut, 0x00)
    assert not (pending2 & 0x100), f"bit8 should be cleared, got 0x{pending2:x}"

    # 验证: 同时触发bit0和bit8, 两者都独立管理
    dut.io_sources.value = 0x101  # bit0 + bit8
    await RisingEdge(dut.clk)
    dut.io_sources.value = 0
    await RisingEdge(dut.clk)

    pending3 = await read_reg(dut, 0x00)
    assert (pending3 & 0x101) == 0x101, \
        f"bit0+bit8 should both be pending, got 0x{pending3:x}"

    # 只清除bit0, bit8应保留
    await write_reg(dut, 0x08, 0x01)
    await RisingEdge(dut.clk)
    pending4 = await read_reg(dut, 0x00)
    assert not (pending4 & 0x01), f"bit0 should be cleared, got 0x{pending4:x}"
    assert pending4 & 0x100, f"bit8 should still be pending, got 0x{pending4:x}"


# ---------------------------------------------------------------------------
# 测试10: T59 — 8源同时触发优先级
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_all_8_sources_simultaneous(dut):
    """T59: 8个中断源同时触发, 验证pending位全部置位且irq正确"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 使能全部8源
    await write_reg(dut, 0x04, 0xFF)

    # 同时触发全部8源(单周期脉冲)
    dut.io_sources.value = 0xFF
    await RisingEdge(dut.clk)
    dut.io_sources.value = 0
    await RisingEdge(dut.clk)

    # 读pending — 应全部置位
    pending = await read_reg(dut, 0x00)
    assert (pending & 0xFF) == 0xFF, \
        f"8源同时触发: pending应为0xFF, 实际={hex(pending & 0xFF)}"

    # irq应拉高
    await RisingEdge(dut.clk)
    assert int(dut.io_irq.value) == 1, "8源同时触发: irq应为1"

    # 逐个清除, 验证优先级独立性
    for bit in range(8):
        await write_reg(dut, 0x08, 1 << bit)
        await RisingEdge(dut.clk)
        p = await read_reg(dut, 0x00)
        expected_remaining = 0xFF & ~((1 << (bit + 1)) - 1)
        assert (p & (1 << bit)) == 0, \
            f"清除bit{bit}后该位应为0, pending={hex(p)}"

    # 全部清除后irq应为0
    pending_final = await read_reg(dut, 0x00)
    assert (pending_final & 0xFF) == 0, \
        f"全部清除后pending应为0, 实际={hex(pending_final & 0xFF)}"
    assert int(dut.io_irq.value) == 0, "全部清除后irq应为0"


# ---------------------------------------------------------------------------
# 测试11: T60 — 清除后立即再触发
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_rapid_clear_retrigger(dut):
    """T60: 清除pending后立即再触发同一源, 验证能重新锁存"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    await write_reg(dut, 0x04, 0xFF)  # 使能全部

    for iteration in range(5):
        # 触发bit3
        dut.io_sources.value = 0x08
        await RisingEdge(dut.clk)
        dut.io_sources.value = 0
        await RisingEdge(dut.clk)

        # 确认pending
        pending = await read_reg(dut, 0x00)
        assert pending & 0x08, \
            f"轮次{iteration}: 触发后bit3应pending, 实际={hex(pending)}"

        # 清除bit3
        await write_reg(dut, 0x08, 0x08)
        await RisingEdge(dut.clk)

        # 确认已清除
        pending = await read_reg(dut, 0x00)
        assert not (pending & 0x08), \
            f"轮次{iteration}: 清除后bit3应为0, 实际={hex(pending)}"

    # 最后一轮验证irq恢复
    assert int(dut.io_irq.value) == 0, "最终清除后irq应为0"


# ---------------------------------------------------------------------------
# 测试12: T61 — 动态切换enable掩码
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_enable_mask_dynamic_toggle(dut):
    """T61: 动态切换enable掩码, 验证irq实时跟随"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 触发bit0和bit7(enable=0, 不产生irq)
    await write_reg(dut, 0x04, 0x00)
    dut.io_sources.value = 0x81  # bit0 + bit7
    await RisingEdge(dut.clk)
    dut.io_sources.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    # pending应置位但irq为0
    pending = await read_reg(dut, 0x00)
    assert (pending & 0x81) == 0x81, \
        f"bit0+bit7应pending, 实际={hex(pending)}"
    assert int(dut.io_irq.value) == 0, "enable=0时irq应为0"

    # 只使能bit0 → irq应拉高
    await write_reg(dut, 0x04, 0x01)
    await RisingEdge(dut.clk)
    assert int(dut.io_irq.value) == 1, "使能bit0后irq应为1"

    # 改为只使能bit7 → irq仍为1(bit7也pending)
    await write_reg(dut, 0x04, 0x80)
    await RisingEdge(dut.clk)
    assert int(dut.io_irq.value) == 1, "使能bit7后irq应为1(bit7也pending)"

    # 全部禁用 → irq=0
    await write_reg(dut, 0x04, 0x00)
    await RisingEdge(dut.clk)
    assert int(dut.io_irq.value) == 0, "全禁用后irq应为0"

    # 使能未pending的bit(bit4) → irq仍为0
    await write_reg(dut, 0x04, 0x10)
    await RisingEdge(dut.clk)
    assert int(dut.io_irq.value) == 0, "使能未pending的bit时irq应为0"


# ---------------------------------------------------------------------------
# 测试13: T62 — 随机中断风暴100轮
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_random_interrupt_storm_100(dut):
    """T62: 随机中断风暴 — 100轮随机触发/清除, 验证一致性"""
    import random
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    rng = random.Random(42)  # 固定种子保证可重现

    # 使能全部
    await write_reg(dut, 0x04, 0xFF)

    for round_idx in range(100):
        # 随机触发1-8个源
        trigger = rng.randint(1, 0xFF)
        dut.io_sources.value = trigger
        await RisingEdge(dut.clk)
        dut.io_sources.value = 0
        await RisingEdge(dut.clk)

        # 读pending
        pending = await read_reg(dut, 0x00)

        # 触发的位应该在pending中(可能还有之前未清除的)
        assert (pending & trigger) == trigger, \
            f"轮次{round_idx}: 触发={hex(trigger)}, pending={hex(pending)}, " \
            f"缺失={hex(trigger & ~pending)}"

        # irq应为1(pending & enable != 0)
        if pending & 0xFF:
            await RisingEdge(dut.clk)
            assert int(dut.io_irq.value) == 1, \
                f"轮次{round_idx}: pending非零时irq应为1"

        # 随机清除部分位
        clear_mask = rng.randint(0, 0xFF)
        await write_reg(dut, 0x08, clear_mask)
        await RisingEdge(dut.clk)

    # 最终清除全部
    await write_reg(dut, 0x08, 0xFF)
    await RisingEdge(dut.clk)
    final_pending = await read_reg(dut, 0x00)
    assert (final_pending & 0xFF) == 0, \
        f"最终全清后pending应为0, 实际={hex(final_pending & 0xFF)}"
