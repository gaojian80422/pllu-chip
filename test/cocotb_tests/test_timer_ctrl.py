# test/cocotb_tests/test_timer_ctrl.py
"""TimerCtrl cocotb验证测试

RTL端口 (来自TimerCtrl.v, SpinalHDL生成):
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
    io_irq  — 中断输出
    clk / reset — 时钟/复位(高有效)

寄存器映射:
  0x00 TIMER_COUNT (RO) — 自由运行计数器
  0x04 TIMER_CMP   (RW) — 比较值
  0x08 TIMER_CTRL  (RW) — [0]=使能, [1]=自动重装, [2]=matched (W1C)
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from axi_helpers import axi_write, axi_read


# ---------------------------------------------------------------------------
# 复位辅助函数（reset高有效）
# ---------------------------------------------------------------------------
async def reset_dut(dut):
    """高有效复位：拉高reset 3周期后释放"""
    dut.reset.value = 1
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
    """写TimerCtrl寄存器"""
    await axi_write(dut, addr, data, strb=0xF, prefix="io_axi")


async def read_reg(dut, addr):
    """读TimerCtrl寄存器，返回值"""
    return await axi_read(dut, addr, prefix="io_axi")


# ---------------------------------------------------------------------------
# 测试1: 使能后计数器递增
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_count_increments(dut):
    """使能后计数器递增"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 复位后计数器应为0
    count = await read_reg(dut, 0x00)
    assert count == 0, f"复位后count应为0，实际={count}"

    # 设置CMP为较大值（不会很快触发），使能计数器
    await write_reg(dut, 0x04, 0xFFFFFFFF)  # CMP=max
    await write_reg(dut, 0x08, 0x1)          # enable=1, autoRld=0

    # 等待几个周期，count应递增
    for _ in range(5):
        await RisingEdge(dut.clk)

    count = await read_reg(dut, 0x00)
    assert count > 0, f"使能后count应大于0，实际={count}"

    # 再等几个周期，count应继续增大
    prev = count
    for _ in range(5):
        await RisingEdge(dut.clk)
    count2 = await read_reg(dut, 0x00)
    assert count2 > prev, f"count应继续递增，前值={prev}，后值={count2}"


# ---------------------------------------------------------------------------
# 测试2: CMP=5，使能后等待→irq触发
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_compare_interrupt(dut):
    """CMP=5，使能后等待→irq触发"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 设置CMP=5
    await write_reg(dut, 0x04, 5)
    # 使能，不自动重装
    await write_reg(dut, 0x08, 0x1)

    # irq初始应为0
    assert int(dut.io_irq.value) == 0, f"使能初始irq应为0，实际={int(dut.io_irq.value)}"

    # 等待足够周期让count到达CMP
    # count从0开始，每周期+1，到5需要约5+几个周期（含AXI延迟）
    for _ in range(20):
        await RisingEdge(dut.clk)
        if int(dut.io_irq.value) == 1:
            break

    assert int(dut.io_irq.value) == 1, f"count到达CMP后irq应为1，实际={int(dut.io_irq.value)}"

    # 验证TIMER_CTRL读回包含matched位 (I15: V2审查修复)
    ctrl_val = await read_reg(dut, 0x08)
    assert ctrl_val & 0x4, f"matched bit (bit[2]) should be set after compare, got 0x{ctrl_val:x}"

    # count应已停在CMP处（非autoRld模式不回零）
    count = await read_reg(dut, 0x00)
    assert count == 5, f"非autoRld模式count应停在CMP=5处，实际={count}"


# ---------------------------------------------------------------------------
# 测试3: CMP=5 + auto_reload → 计数器到5后回0，irq触发
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_auto_reload(dut):
    """CMP=5 + auto_reload → 计数器到达CMP后回0，irq触发"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 设置CMP=5，使能+自动重装
    await write_reg(dut, 0x04, 5)
    await write_reg(dut, 0x08, 0x3)  # enable=1, autoRld=1

    # 等待irq触发
    irq_seen = False
    for _ in range(30):
        await RisingEdge(dut.clk)
        if int(dut.io_irq.value) == 1:
            irq_seen = True
            break

    assert irq_seen, "auto_reload模式下irq应触发"

    # 读取count，应为0（回零后重新开始计数）
    count = await read_reg(dut, 0x00)
    # count可能已经从0开始计数几个周期了，应为较小值
    assert count < 5, f"auto_reload后count应从0重新开始，实际={count}"


# ---------------------------------------------------------------------------
# 测试4: 不使能→计数器保持0
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_disabled_no_count(dut):
    """不使能→计数器保持0"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 不写CTRL，默认未使能
    # 等待多个周期
    for _ in range(10):
        await RisingEdge(dut.clk)

    # count应仍为0
    count = await read_reg(dut, 0x00)
    assert count == 0, f"未使能时count应保持0，实际={count}"

    # irq也应为0
    assert int(dut.io_irq.value) == 0, f"未使能时irq应为0，实际={int(dut.io_irq.value)}"

    # 显式写enable=0验证
    await write_reg(dut, 0x08, 0x0)
    for _ in range(5):
        await RisingEdge(dut.clk)
    count = await read_reg(dut, 0x00)
    assert count == 0, f"enable=0时count应保持0，实际={count}"


# ---------------------------------------------------------------------------
# 测试5: W1C机制 — 写TIMER_CTRL bit[2]=1 清除matched
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_timer_w1c_clear(dut):
    """I15: W1C机制 — 写TIMER_CTRL bit[2]=1 清除matched"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 使能计数器, 设置CMP=较大值避免W1C后快速重新匹配
    await write_reg(dut, 0x08, 0x01)
    await write_reg(dut, 0x04, 50)

    # 等待足够周期让count到达CMP
    for _ in range(200):
        await RisingEdge(dut.clk)
        try:
            if int(dut.io_irq.value) == 1:
                break
        except ValueError:
            continue

    assert int(dut.io_irq.value) == 1, "irq should be high after match"

    # 验证matched位已置位
    ctrl = await read_reg(dut, 0x08)
    assert ctrl & 0x4, f"matched bit should be set, got 0x{ctrl:x}"

    # W1C: 写bit[2]=1清除matched, 同时禁止计数器防止重新匹配
    await write_reg(dut, 0x08, 0x04)  # bit[2]=1 (W1C) + bit[0]=0 (disable)
    # 等待足够周期让W1C传播
    for _ in range(5):
        await RisingEdge(dut.clk)

    # irq应已清除
    assert int(dut.io_irq.value) == 0, "irq should be low after W1C clear"

    # 再次读CTRL确认matched位已清除
    ctrl2 = await read_reg(dut, 0x08)
    assert not (ctrl2 & 0x4), f"matched bit should be cleared after W1C, got 0x{ctrl2:x}"
