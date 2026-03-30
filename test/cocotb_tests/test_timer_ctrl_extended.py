"""TimerCtrl 扩展 cocotb 测试

覆盖:
  - 复位后默认状态: count=0, cmp=0xFFFFFFFF, enable=0
  - CMP=0 即时匹配: 使能后下一周期 irq
  - auto-reload 快速循环: CMP=3, 多次匹配和重载
  - 运行中修改 CMP: 计数中途改目标值
  - 禁用清除 count 和 matched
  - W1C 保持 enable: 写 bit2 清 matched, 不影响 enable
  - 大 CMP 值长时间计数
  - enable-disable 快速切换
  - auto-reload 连续匹配计数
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


async def wait_irq(dut, max_cycles=500):
    """等待 irq 拉高"""
    for _ in range(max_cycles):
        await RisingEdge(dut.clk)
        if int(dut.io_irq.value) == 1:
            return True
    raise TimeoutError("TimerCtrl: irq 超时未触发")


# ===========================================================================
# 复位后默认状态
# ===========================================================================

@cocotb.test()
async def test_reset_defaults(dut):
    """复位后: count=0, cmp=0xFFFFFFFF, ctrl=0, irq=0"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    count = await read_reg(dut, 0x00)
    assert count == 0, f"复位后 count 应为 0, 实际={count}"

    cmp = await read_reg(dut, 0x04)
    assert cmp == 0xFFFFFFFF, f"复位后 cmp 应为 0xFFFFFFFF, 实际={hex(cmp)}"

    ctrl = await read_reg(dut, 0x08)
    assert (ctrl & 0x7) == 0, f"复位后 ctrl 应为 0, 实际={hex(ctrl)}"

    assert int(dut.io_irq.value) == 0, "复位后 irq 应为 0"

    dut._log.info("test_reset_defaults PASSED")


# ===========================================================================
# CMP=0 即时匹配
# ===========================================================================

@cocotb.test()
async def test_cmp_zero_immediate_match(dut):
    """CMP=0: 使能后 count 从 0 开始, 立即匹配"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    await write_reg(dut, 0x04, 0)  # CMP=0
    await write_reg(dut, 0x08, 0x01)  # enable, no auto-reload

    # 几个周期内应匹配
    await wait_irq(dut, max_cycles=10)

    count = await read_reg(dut, 0x00)
    assert count == 0, f"CMP=0 匹配时 count 应为 0, 实际={count}"

    dut._log.info("test_cmp_zero_immediate_match PASSED")


# ===========================================================================
# auto-reload 快速循环
# ===========================================================================

@cocotb.test()
async def test_auto_reload_rapid_cycling(dut):
    """CMP=3 + auto-reload: 验证多次匹配和自动重载"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    await write_reg(dut, 0x04, 3)  # CMP=3
    await write_reg(dut, 0x08, 0x03)  # enable + autoRld

    # 等待第一次匹配
    await wait_irq(dut, max_cycles=20)

    # 清除 matched, 验证 count 已重载
    await write_reg(dut, 0x08, 0x07)  # W1C bit2 + enable + autoRld
    await RisingEdge(dut.clk)

    count = await read_reg(dut, 0x00)
    assert count < 3, f"auto-reload 后 count 应 <3, 实际={count}"

    # 等待第二次匹配
    await wait_irq(dut, max_cycles=20)

    # 再次清除
    await write_reg(dut, 0x08, 0x07)
    await RisingEdge(dut.clk)

    count2 = await read_reg(dut, 0x00)
    assert count2 < 3, f"第二次 auto-reload 后 count 应 <3, 实际={count2}"

    dut._log.info("test_auto_reload_rapid_cycling PASSED")


# ===========================================================================
# 运行中修改 CMP
# ===========================================================================

@cocotb.test()
async def test_change_cmp_while_counting(dut):
    """计数中途修改 CMP 到更大值, 验证新 CMP 生效"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    await write_reg(dut, 0x04, 100)  # CMP=100
    await write_reg(dut, 0x08, 0x01)  # enable

    # 等 20 周期 (count≈20), 还没匹配
    for _ in range(20):
        await RisingEdge(dut.clk)
    assert int(dut.io_irq.value) == 0, "20 周期时不应匹配 (CMP=100)"

    # 改 CMP 到 30
    await write_reg(dut, 0x04, 30)

    # 等待匹配 (count 继续递增到 30)
    await wait_irq(dut, max_cycles=50)

    count = await read_reg(dut, 0x00)
    assert count == 30, f"修改 CMP 后匹配 count 应为 30, 实际={count}"

    dut._log.info("test_change_cmp_while_counting PASSED")


# ===========================================================================
# 禁用清除 count 和 matched
# ===========================================================================

@cocotb.test()
async def test_disable_clears_state(dut):
    """使能计数到匹配后禁用, count 和 matched 应被清除"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    await write_reg(dut, 0x04, 5)  # CMP=5
    await write_reg(dut, 0x08, 0x01)  # enable

    # 等待匹配
    await wait_irq(dut, max_cycles=20)
    assert int(dut.io_irq.value) == 1, "匹配后 irq 应为 1"

    # 禁用
    await write_reg(dut, 0x08, 0x00)
    for _ in range(3):
        await RisingEdge(dut.clk)

    count = await read_reg(dut, 0x00)
    assert count == 0, f"禁用后 count 应为 0, 实际={count}"

    assert int(dut.io_irq.value) == 0, "禁用后 irq 应为 0"

    dut._log.info("test_disable_clears_state PASSED")


# ===========================================================================
# W1C 保持 enable
# ===========================================================================

@cocotb.test()
async def test_w1c_preserves_enable(dut):
    """W1C 清除 matched (bit2) 时, enable (bit0) 保持不变"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 使用 auto-reload, 这样匹配后 count 重置为 0, W1C 清除 matched 后不会立即重匹配
    await write_reg(dut, 0x04, 10)  # CMP=10
    await write_reg(dut, 0x08, 0x03)  # enable + autoRld

    await wait_irq(dut, max_cycles=30)

    # W1C: 写 bit2=1 清 matched, bit0=1 和 bit1=1 保持 enable+autoRld
    await write_reg(dut, 0x08, 0x07)
    for _ in range(3):
        await RisingEdge(dut.clk)

    # auto-reload 后 count 已重置, 不会立即重匹配
    assert int(dut.io_irq.value) == 0, "W1C 后 irq 应为 0"

    # enable 应仍为 1
    ctrl = await read_reg(dut, 0x08)
    assert ctrl & 0x01, f"W1C 后 enable 应保持, ctrl={hex(ctrl)}"

    # 等 count 继续到达 CMP 再次触发
    await wait_irq(dut, max_cycles=30)
    assert int(dut.io_irq.value) == 1, "W1C 后计数器继续, 应再次匹配"

    dut._log.info("test_w1c_preserves_enable PASSED")


# ===========================================================================
# 大 CMP 值
# ===========================================================================

@cocotb.test()
async def test_large_cmp_value(dut):
    """CMP=500: 验证大计数值匹配"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    await write_reg(dut, 0x04, 500)  # CMP=500
    await write_reg(dut, 0x08, 0x01)  # enable

    # 等 200 周期: 不应匹配
    for _ in range(200):
        await RisingEdge(dut.clk)
    assert int(dut.io_irq.value) == 0, "200 周期不应匹配 (CMP=500)"

    # 等待匹配
    await wait_irq(dut, max_cycles=400)

    count = await read_reg(dut, 0x00)
    assert count == 500, f"匹配时 count 应为 500, 实际={count}"

    dut._log.info("test_large_cmp_value PASSED")


# ===========================================================================
# enable-disable 快速切换
# ===========================================================================

@cocotb.test()
async def test_enable_disable_toggle(dut):
    """快速切换 enable 5 次, 验证禁用时 count 归零"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    await write_reg(dut, 0x04, 1000)  # CMP 大到不会匹配

    for i in range(5):
        # 使能
        await write_reg(dut, 0x08, 0x01)
        for _ in range(10):
            await RisingEdge(dut.clk)

        count = await read_reg(dut, 0x00)
        assert count > 0, f"轮次{i}: 使能 10 周期后 count 应>0, 实际={count}"

        # 禁用
        await write_reg(dut, 0x08, 0x00)
        for _ in range(3):
            await RisingEdge(dut.clk)

        count = await read_reg(dut, 0x00)
        assert count == 0, f"轮次{i}: 禁用后 count 应为 0, 实际={count}"

    dut._log.info("test_enable_disable_toggle PASSED (5 rounds)")
