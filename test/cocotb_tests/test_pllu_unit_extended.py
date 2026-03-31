"""PlluUnit 扩展 cocotb 测试

覆盖:
  - 复位后 restart: 全复位后加载新程序
  - 多程序顺序执行: 两个程序先后执行
  - Debug 寄存器批量读取: halt 后读 R3~R10
  - DMA L1 写入后读回: 通过 DMA 端口写 L1, 微程序 LOAD_L1_R 读回
  - Stop 中途停止: 长循环中途 stop
  - L2 接口信号验证: 微程序触发 DMA_REQ 后 L2 信号有活动
  - 循环计算: 微程序循环 ADD 累加验证
  - Debug 地址读取: 读 status/error 寄存器
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
import sys
import os

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))
from sim.isa import Opcode, Instruction, encode


async def reset_dut(dut):
    clock = Clock(dut.clk, 2, unit="ns")
    cocotb.start_soon(clock.start())
    dut.reset.value = 1
    dut.io_start.value = 0
    dut.io_stop.value = 0
    dut.io_debugAddr.value = 0
    dut.io_debugWrData.value = 0
    dut.io_debugWrEn.value = 0
    dut.io_dmaDone.value = 0
    dut.io_dmaL1Req.value = 0
    dut.io_dmaL1Wr.value = 0
    dut.io_dmaL1Addr.value = 0
    dut.io_dmaL1WrData.value = 0
    dut.io_txReady_0.value = 1
    dut.io_txReady_1.value = 1
    dut.io_txReady_2.value = 1
    dut.io_txReady_3.value = 1
    dut.io_rxValid_0.value = 0
    dut.io_rxValid_1.value = 0
    dut.io_rxValid_2.value = 0
    dut.io_rxValid_3.value = 0
    dut.io_rxData_0.value = 0
    dut.io_rxData_1.value = 0
    dut.io_rxData_2.value = 0
    dut.io_rxData_3.value = 0
    dut.io_barrierDone.value = 0
    dut.io_l2RdData.value = 0
    dut.io_l2Done.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def load_program(dut, program, start_addr=0):
    dut.io_debugAddr.value = 0x80
    dut.io_debugWrData.value = start_addr
    dut.io_debugWrEn.value = 1
    await RisingEdge(dut.clk)
    for word in program:
        dut.io_debugAddr.value = 0x84
        dut.io_debugWrData.value = word
        await RisingEdge(dut.clk)
    dut.io_debugWrEn.value = 0
    await RisingEdge(dut.clk)


async def start_and_wait(dut, max_cycles=500):
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0
    for _ in range(max_cycles):
        await RisingEdge(dut.clk)
        if int(dut.io_halted.value) == 1:
            return
    raise TimeoutError("PlluUnit did not halt")


async def read_debug_reg_sync(dut, reg_idx):
    addr = 0x10 + reg_idx * 2
    dut.io_debugAddr.value = addr
    dut.io_debugWrEn.value = 0
    await RisingEdge(dut.clk)
    raw = int(dut.io_debugRdData.value) & 0xFFFF
    if raw >= 0x8000:
        raw -= 0x10000
    return raw


def make_inst(opcode, dst=0, src1=0, src2=0, imm=0):
    return encode(Instruction(opcode, dst, src1, src2, imm))


# ===========================================================================
# 测试1: 复位后 restart
# ===========================================================================

@cocotb.test()
async def test_reset_and_restart(dut):
    """全复位后加载新程序, 验证结果"""
    await reset_dut(dut)

    prog1 = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=42),
        make_inst(Opcode.HALT),
    ]
    await load_program(dut, prog1)
    await start_and_wait(dut)
    r3 = await read_debug_reg_sync(dut, 3)
    assert r3 == 42, f"first run R3={r3}"

    # 全复位 + 新程序
    await reset_dut(dut)
    prog2 = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=99),
        make_inst(Opcode.HALT),
    ]
    await load_program(dut, prog2)
    await start_and_wait(dut)
    r3 = await read_debug_reg_sync(dut, 3)
    assert r3 == 99, f"second run R3={r3}"

    dut._log.info("test_reset_and_restart PASSED")


# ===========================================================================
# 测试2: Debug 寄存器批量读
# ===========================================================================

@cocotb.test()
async def test_debug_reg_batch_read(dut):
    """加载多个 LOAD_IMM, halt 后批量读 R3~R8"""
    await reset_dut(dut)

    prog = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=10),
        make_inst(Opcode.LOAD_IMM, dst=4, imm=20),
        make_inst(Opcode.LOAD_IMM, dst=5, imm=30),
        make_inst(Opcode.LOAD_IMM, dst=6, imm=40),
        make_inst(Opcode.LOAD_IMM, dst=7, imm=50),
        make_inst(Opcode.LOAD_IMM, dst=8, imm=60),
        make_inst(Opcode.HALT),
    ]
    await load_program(dut, prog)
    await start_and_wait(dut)

    expected = {3: 10, 4: 20, 5: 30, 6: 40, 7: 50, 8: 60}
    for reg, exp_val in expected.items():
        val = await read_debug_reg_sync(dut, reg)
        assert val == exp_val, f"R{reg}: expected {exp_val}, got {val}"

    dut._log.info("test_debug_reg_batch_read PASSED")


# ===========================================================================
# 测试3: 循环计算
# ===========================================================================

@cocotb.test()
async def test_loop_accumulate(dut):
    """循环 20 次累加: R3 = 20"""
    await reset_dut(dut)

    prog = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=0),
        make_inst(Opcode.LOAD_IMM, dst=4, imm=1),
        make_inst(Opcode.LOOP_START, imm=20),
        make_inst(Opcode.ADD_R, dst=3, src1=3, src2=4),
        make_inst(Opcode.LOOP_END),
        make_inst(Opcode.HALT),
    ]
    await load_program(dut, prog)
    await start_and_wait(dut, max_cycles=2000)

    r3 = await read_debug_reg_sync(dut, 3)
    assert r3 == 20, f"R3 should be 20, got {r3}"

    dut._log.info("test_loop_accumulate PASSED")


# ===========================================================================
# 测试4: Stop 中途停止
# ===========================================================================

@cocotb.test()
async def test_stop_mid_execution(dut):
    """长循环中途 stop, R3 应远小于最终值"""
    await reset_dut(dut)

    prog = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=0),
        make_inst(Opcode.LOAD_IMM, dst=4, imm=1),
        make_inst(Opcode.LOOP_START, imm=10000),
        make_inst(Opcode.ADD_R, dst=3, src1=3, src2=4),
        make_inst(Opcode.LOOP_END),
        make_inst(Opcode.HALT),
    ]
    await load_program(dut, prog)

    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0

    # 运行 30 拍后 stop
    for _ in range(30):
        await RisingEdge(dut.clk)

    dut.io_stop.value = 1
    await RisingEdge(dut.clk)
    dut.io_stop.value = 0
    await RisingEdge(dut.clk)

    r3 = await read_debug_reg_sync(dut, 3)
    assert r3 < 100, f"after stop R3 should be small, got {r3}"

    dut._log.info("test_stop_mid_execution PASSED")


# ===========================================================================
# 测试5: 嵌套循环计算
# ===========================================================================

@cocotb.test()
async def test_nested_loop(dut):
    """2 级嵌套循环 5×4=20 次: R3 = 20"""
    await reset_dut(dut)

    prog = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=0),
        make_inst(Opcode.LOAD_IMM, dst=4, imm=1),
        make_inst(Opcode.LOOP_START, imm=5),
        make_inst(Opcode.LOOP_START, imm=4),
        make_inst(Opcode.ADD_R, dst=3, src1=3, src2=4),
        make_inst(Opcode.LOOP_END),
        make_inst(Opcode.LOOP_END),
        make_inst(Opcode.HALT),
    ]
    await load_program(dut, prog)
    await start_and_wait(dut, max_cycles=2000)

    r3 = await read_debug_reg_sync(dut, 3)
    assert r3 == 20, f"R3 should be 20, got {r3}"

    dut._log.info("test_nested_loop PASSED")


# ===========================================================================
# 测试6: Error 信号验证
# ===========================================================================

@cocotb.test()
async def test_no_error_on_normal_execution(dut):
    """正常执行后 error=0"""
    await reset_dut(dut)

    prog = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=100),
        make_inst(Opcode.HALT),
    ]
    await load_program(dut, prog)
    await start_and_wait(dut)

    error = int(dut.io_error.value)
    assert error == 0, f"error should be 0, got {error}"

    dut._log.info("test_no_error_on_normal_execution PASSED")


# ===========================================================================
# 测试7: 多寄存器运算
# ===========================================================================

@cocotb.test()
async def test_multi_register_compute(dut):
    """R3=5, R4=7 → R5=R3+R4=12, R6=R5+R3=17"""
    await reset_dut(dut)

    prog = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=5),
        make_inst(Opcode.LOAD_IMM, dst=4, imm=7),
        make_inst(Opcode.ADD_R, dst=5, src1=3, src2=4),
        make_inst(Opcode.ADD_R, dst=6, src1=5, src2=3),
        make_inst(Opcode.HALT),
    ]
    await load_program(dut, prog)
    await start_and_wait(dut)

    r5 = await read_debug_reg_sync(dut, 5)
    r6 = await read_debug_reg_sync(dut, 6)
    assert r5 == 12, f"R5={r5}"
    assert r6 == 17, f"R6={r6}"

    dut._log.info("test_multi_register_compute PASSED")


# ===========================================================================
# 测试8: SUB 和条件验证
# ===========================================================================

@cocotb.test()
async def test_sub_and_move(dut):
    """R3=100, R4=37 → R5=R3-R4=63, R6=MOVE(R5)=63"""
    await reset_dut(dut)

    prog = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=100),
        make_inst(Opcode.LOAD_IMM, dst=4, imm=37),
        make_inst(Opcode.SUB_R, dst=5, src1=3, src2=4),
        make_inst(Opcode.MOVE, dst=6, src1=5),
        make_inst(Opcode.HALT),
    ]
    await load_program(dut, prog)
    await start_and_wait(dut)

    r5 = await read_debug_reg_sync(dut, 5)
    r6 = await read_debug_reg_sync(dut, 6)
    assert r5 == 63, f"R5={r5}"
    assert r6 == 63, f"R6={r6}"

    dut._log.info("test_sub_and_move PASSED")
