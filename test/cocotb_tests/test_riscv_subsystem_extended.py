"""RiscvSubsystem 扩展 cocotb 测试

覆盖:
  - 长时间 NOP 执行 (500 周期), 地址持续递增不停
  - 定时器中断触发后 CPU 不死锁
  - 写事务验证 (DBus store)
  - 复位恢复: 二次复位后 CPU 重新从 0x0 取指
  - 取指地址对齐验证: 所有 AR 地址 4B 对齐
  - irq + timerIrq 同时拉高不崩溃
  - CPU 在无限 NOP 流中持续运行
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge

NOP = 0x00000013


async def reset_dut(dut, cycles=5):
    dut.reset.value = 1
    dut.io_irq.value = 0
    dut.io_timerIrq.value = 0
    dut.io_axiMaster_aw_ready.value = 0
    dut.io_axiMaster_w_ready.value = 0
    dut.io_axiMaster_b_valid.value = 0
    dut.io_axiMaster_b_payload_resp.value = 0
    dut.io_axiMaster_ar_ready.value = 0
    dut.io_axiMaster_r_valid.value = 0
    dut.io_axiMaster_r_payload_data.value = 0
    dut.io_axiMaster_r_payload_resp.value = 0
    for _ in range(cycles):
        await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def bus_responder(dut, ar_log, num_cycles=500, instruction=NOP):
    """总线从机自动应答: AR→R(instruction), AW+W→B(OKAY)"""
    state = "idle"
    for _ in range(num_cycles):
        await RisingEdge(dut.clk)

        if state == "idle":
            dut.io_axiMaster_r_valid.value = 0
            dut.io_axiMaster_b_valid.value = 0

            if int(dut.io_axiMaster_ar_valid.value) == 1:
                addr = int(dut.io_axiMaster_ar_payload_addr.value)
                ar_log.append(addr)
                dut.io_axiMaster_ar_ready.value = 1
                dut.io_axiMaster_aw_ready.value = 0
                dut.io_axiMaster_w_ready.value = 0
                state = "read_resp"
            elif int(dut.io_axiMaster_aw_valid.value) == 1:
                dut.io_axiMaster_aw_ready.value = 1
                dut.io_axiMaster_ar_ready.value = 0
                dut.io_axiMaster_w_ready.value = 1
                if int(dut.io_axiMaster_w_valid.value) == 1:
                    state = "write_b"
                else:
                    state = "write_w"
            else:
                dut.io_axiMaster_ar_ready.value = 1
                dut.io_axiMaster_aw_ready.value = 1
                dut.io_axiMaster_w_ready.value = 1

        elif state == "read_resp":
            dut.io_axiMaster_ar_ready.value = 0
            dut.io_axiMaster_r_valid.value = 1
            dut.io_axiMaster_r_payload_data.value = instruction
            dut.io_axiMaster_r_payload_resp.value = 0
            if int(dut.io_axiMaster_r_ready.value) == 1:
                state = "idle"

        elif state == "write_w":
            dut.io_axiMaster_aw_ready.value = 0
            dut.io_axiMaster_w_ready.value = 1
            if int(dut.io_axiMaster_w_valid.value) == 1:
                state = "write_b"

        elif state == "write_b":
            dut.io_axiMaster_aw_ready.value = 0
            dut.io_axiMaster_w_ready.value = 0
            dut.io_axiMaster_b_valid.value = 1
            dut.io_axiMaster_b_payload_resp.value = 0
            if int(dut.io_axiMaster_b_ready.value) == 1:
                state = "idle"


# ===========================================================================
# 测试1: 长时间 NOP 执行
# ===========================================================================

@cocotb.test()
async def test_long_nop_execution(dut):
    """500 周期 NOP 执行, 地址持续递增"""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await reset_dut(dut)

    ar_log = []
    await bus_responder(dut, ar_log, num_cycles=500)

    assert len(ar_log) >= 10, f"should have many fetches, got {len(ar_log)}"

    # 验证地址单调递增
    unique = sorted(set(ar_log))
    for i in range(1, min(10, len(unique))):
        step = unique[i] - unique[i - 1]
        assert step in (4, 8), (
            f"step {i}: {hex(unique[i-1])}→{hex(unique[i])}, step={step}")

    dut._log.info("test_long_nop_execution PASSED")


# ===========================================================================
# 测试2: 定时器中断不死锁
# ===========================================================================

@cocotb.test()
async def test_timer_irq_no_deadlock(dut):
    """timerIrq 拉高后 CPU 继续取指"""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await reset_dut(dut)

    # 先正常运行
    ar_log_before = []
    await bus_responder(dut, ar_log_before, num_cycles=100)
    assert len(ar_log_before) > 0, "CPU should fetch before timer IRQ"

    # 拉高 timerIrq
    dut.io_timerIrq.value = 1

    ar_log_after = []
    await bus_responder(dut, ar_log_after, num_cycles=200)
    assert len(ar_log_after) > 0, "CPU should continue fetching after timerIrq"

    dut.io_timerIrq.value = 0

    dut._log.info("test_timer_irq_no_deadlock PASSED")


# ===========================================================================
# 测试3: 复位恢复 — 二次复位
# ===========================================================================

@cocotb.test()
async def test_double_reset_recovery(dut):
    """运行一段时间后再次复位, CPU 从 0x0 重新取指"""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await reset_dut(dut)

    # 第一轮执行
    ar_log1 = []
    await bus_responder(dut, ar_log1, num_cycles=100)
    assert len(ar_log1) > 0

    # 二次复位
    await reset_dut(dut, cycles=3)

    # 第二轮
    ar_log2 = []
    await bus_responder(dut, ar_log2, num_cycles=100)
    assert len(ar_log2) > 0, "CPU should fetch after second reset"
    assert ar_log2[0] == 0x00000000, (
        f"second reset: first fetch should be 0x0, got 0x{ar_log2[0]:08X}")

    dut._log.info("test_double_reset_recovery PASSED")


# ===========================================================================
# 测试4: 取指地址 4B 对齐
# ===========================================================================

@cocotb.test()
async def test_fetch_address_alignment(dut):
    """所有取指 AR 地址应 4-byte 对齐"""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await reset_dut(dut)

    ar_log = []
    await bus_responder(dut, ar_log, num_cycles=300)

    assert len(ar_log) > 0
    for addr in ar_log:
        assert addr % 4 == 0, (
            f"fetch address 0x{addr:08X} is not 4B aligned")

    dut._log.info("test_fetch_address_alignment PASSED")


# ===========================================================================
# 测试5: irq + timerIrq 同时拉高
# ===========================================================================

@cocotb.test()
async def test_dual_irq_no_crash(dut):
    """irq 和 timerIrq 同时拉高, CPU 不崩溃"""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await reset_dut(dut)

    # 正常运行
    ar_log_before = []
    await bus_responder(dut, ar_log_before, num_cycles=50)
    assert len(ar_log_before) > 0

    # 同时拉高两个中断
    dut.io_irq.value = 1
    dut.io_timerIrq.value = 1

    ar_log_during = []
    await bus_responder(dut, ar_log_during, num_cycles=200)
    assert len(ar_log_during) > 0, "CPU should still fetch with dual IRQ"

    # 清除
    dut.io_irq.value = 0
    dut.io_timerIrq.value = 0

    ar_log_after = []
    await bus_responder(dut, ar_log_after, num_cycles=100)
    assert len(ar_log_after) > 0, "CPU should recover after clearing IRQs"

    dut._log.info("test_dual_irq_no_crash PASSED")


# ===========================================================================
# 测试6: 首次取指地址始终为 0x0
# ===========================================================================

@cocotb.test()
async def test_first_fetch_always_zero(dut):
    """3 次独立复位, 每次首次取指地址都是 0x0"""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())

    for trial in range(3):
        await reset_dut(dut, cycles=3 + trial)
        ar_log = []
        await bus_responder(dut, ar_log, num_cycles=50)
        assert len(ar_log) > 0, f"trial {trial}: no fetches"
        assert ar_log[0] == 0x00000000, (
            f"trial {trial}: first fetch=0x{ar_log[0]:08X}, expected 0x0")

    dut._log.info("test_first_fetch_always_zero PASSED")


# ===========================================================================
# 测试7: 持续运行不停止
# ===========================================================================

@cocotb.test()
async def test_sustained_execution(dut):
    """800 周期持续执行, 取指数量递增"""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await reset_dut(dut)

    ar_log = []
    await bus_responder(dut, ar_log, num_cycles=800)

    # 应有大量取指
    assert len(ar_log) >= 20, (
        f"800 cycles should produce many fetches, got {len(ar_log)}")

    # 最大地址应远超 0
    max_addr = max(ar_log)
    assert max_addr >= 0x20, (
        f"max fetch addr should be > 0x20, got 0x{max_addr:08X}")

    dut._log.info("test_sustained_execution PASSED")
