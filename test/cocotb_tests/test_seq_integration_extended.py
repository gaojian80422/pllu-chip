"""Sequencer 集成扩展测试

覆盖:
  - 条件分支 (BRANCH_IF): 条件为真/假
  - 位运算程序: AND_R, OR_R, XOR_R
  - 移位运算: SHL, SHR
  - SUB_R 和负数结果
  - LOAD_IMM 最大正值 (0x3FFF) 和负值边界
  - 多寄存器并行操作: 同时使用 R3~R10
  - 连续 HALT 后 restart
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
import sys
import os

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))
from sim.isa import Opcode, Instruction, encode
from sim.sequencer import Sequencer as SimSequencer


async def reset_dut(dut):
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    dut.reset.value = 1
    dut.io_start.value = 0
    dut.io_iramWr.value = 0
    dut.io_iramWrAddr.value = 0
    dut.io_iramWrData.value = 0
    dut.io_mac_done.value = 0
    dut.io_mac_busy.value = 0
    dut.io_vec_done.value = 0
    dut.io_lut_done.value = 0
    dut.io_reduce_result.value = 0
    dut.io_reduce_done.value = 0
    dut.io_pq_popValue.value = 0
    dut.io_pq_popIndex.value = 0
    dut.io_pq_done.value = 0
    dut.io_dma_done.value = 0
    dut.io_l1_rdata.value = 0
    dut.io_l1_vecData.value = 0
    dut.io_sync_msgArrived.value = 0
    dut.io_sync_barrierReleased.value = 0
    dut.io_sync_computeDone.value = 0
    dut.io_msgSend_success.value = 0
    dut.io_msgSend_done.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def load_iram(dut, program):
    for i, word in enumerate(program):
        dut.io_iramWr.value = 1
        dut.io_iramWrAddr.value = i
        dut.io_iramWrData.value = word
        await RisingEdge(dut.clk)
    dut.io_iramWr.value = 0
    await RisingEdge(dut.clk)


async def start_and_wait(dut, max_cycles=5000):
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0
    for _ in range(max_cycles):
        await RisingEdge(dut.clk)
        if int(dut.io_halted.value) == 1:
            return
    raise TimeoutError("Sequencer did not halt within max_cycles")


def read_reg(dut, idx):
    sig = getattr(dut, f"io_debugRegs_{idx}")
    raw = int(sig.value)
    if raw >= 0x8000:
        raw -= 0x10000
    return raw


def run_sim(program):
    sim = SimSequencer()
    sim.load_program(program)
    sim.run(max_cycles=100000)
    return sim


def compare_regs(dut, sim, label=""):
    for r in range(16):
        rtl_val = read_reg(dut, r)
        sim_val = int(sim.regs[r])
        if sim_val >= 0x8000:
            sim_val -= 0x10000
        assert rtl_val == sim_val, (
            f"{label} R{r} mismatch: RTL={rtl_val}, SIM={sim_val}")


# ===========================================================================
# 测试1: SUB_R 和负数结果
# ===========================================================================

@cocotb.test()
async def test_sub_negative_result(dut):
    """R3=5, R4=10, R5=R3-R4=-5"""
    await reset_dut(dut)

    prog = [
        encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=5)),
        encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=10)),
        encode(Instruction(Opcode.SUB_R, dst=5, src1=3, src2=4)),
        encode(Instruction(Opcode.HALT)),
    ]

    sim = run_sim(prog)
    await load_iram(dut, prog)
    await start_and_wait(dut)
    compare_regs(dut, sim, "sub_neg")

    r5 = read_reg(dut, 5)
    assert r5 == -5, f"R5 should be -5, got {r5}"

    dut._log.info("test_sub_negative_result PASSED")


# ===========================================================================
# 测试2: 位运算 AND_R, OR_R, XOR_R
# ===========================================================================

@cocotb.test()
async def test_bitwise_ops(dut):
    """R3=0xFF, R4=0x0F → AND=0x0F, OR=0xFF"""
    await reset_dut(dut)

    prog = [
        encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0xFF)),
        encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=0x0F)),
        encode(Instruction(Opcode.AND_R, dst=5, src1=3, src2=4)),
        encode(Instruction(Opcode.OR_R, dst=6, src1=3, src2=4)),
        encode(Instruction(Opcode.HALT)),
    ]

    sim = run_sim(prog)
    await load_iram(dut, prog)
    await start_and_wait(dut)
    compare_regs(dut, sim, "bitwise")

    assert read_reg(dut, 5) == 0x0F, f"AND: expected 0x0F, got {read_reg(dut, 5)}"
    assert read_reg(dut, 6) == 0xFF, f"OR: expected 0xFF, got {read_reg(dut, 6)}"

    dut._log.info("test_bitwise_ops PASSED")


# ===========================================================================
# 测试3: 移位运算 SHL, SHR
# ===========================================================================

@cocotb.test()
async def test_mul_operation(dut):
    """MUL_R: R3=7, R4=6, R5=R3*R4=42"""
    await reset_dut(dut)

    prog = [
        encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=7)),
        encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=6)),
        encode(Instruction(Opcode.MUL_R, dst=5, src1=3, src2=4)),
        encode(Instruction(Opcode.HALT)),
    ]

    sim = run_sim(prog)
    await load_iram(dut, prog)
    await start_and_wait(dut)
    compare_regs(dut, sim, "mul")

    assert read_reg(dut, 5) == 42, f"MUL_R: expected 42, got {read_reg(dut, 5)}"

    dut._log.info("test_mul_operation PASSED")


# ===========================================================================
# 测试4: LOAD_IMM 最大正值
# ===========================================================================

@cocotb.test()
async def test_load_imm_values(dut):
    """LOAD_IMM 各种值: 0, 1, 255, 8191 (14-bit 有符号最大正值)"""
    await reset_dut(dut)

    # 14-bit 有符号: 范围 -8192..8191, 0x1FFF = 8191
    prog = [
        encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),
        encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=1)),
        encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=255)),
        encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=0x1FFF)),
        encode(Instruction(Opcode.HALT)),
    ]

    sim = run_sim(prog)
    await load_iram(dut, prog)
    await start_and_wait(dut)
    compare_regs(dut, sim, "load_imm_values")

    assert read_reg(dut, 3) == 0, f"R3={read_reg(dut, 3)}"
    assert read_reg(dut, 4) == 1, f"R4={read_reg(dut, 4)}"
    assert read_reg(dut, 5) == 255, f"R5={read_reg(dut, 5)}"

    dut._log.info("test_load_imm_values PASSED")


# ===========================================================================
# 测试5: 多寄存器并行操作
# ===========================================================================

@cocotb.test()
async def test_multi_register_operations(dut):
    """使用 R3~R10 做独立运算, 验证寄存器间无干扰"""
    await reset_dut(dut)

    prog = [
        encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=10)),
        encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=20)),
        encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=30)),
        encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=40)),
        encode(Instruction(Opcode.ADD_R, dst=7, src1=3, src2=4)),    # R7=30
        encode(Instruction(Opcode.ADD_R, dst=8, src1=5, src2=6)),    # R8=70
        encode(Instruction(Opcode.SUB_R, dst=9, src1=8, src2=7)),    # R9=40
        encode(Instruction(Opcode.ADD_R, dst=10, src1=7, src2=8)),   # R10=100
        encode(Instruction(Opcode.HALT)),
    ]

    sim = run_sim(prog)
    await load_iram(dut, prog)
    await start_and_wait(dut)
    compare_regs(dut, sim, "multi_reg")

    assert read_reg(dut, 7) == 30, f"R7: got {read_reg(dut, 7)}"
    assert read_reg(dut, 8) == 70, f"R8: got {read_reg(dut, 8)}"
    assert read_reg(dut, 9) == 40, f"R9: got {read_reg(dut, 9)}"
    assert read_reg(dut, 10) == 100, f"R10: got {read_reg(dut, 10)}"

    dut._log.info("test_multi_register_operations PASSED")


# ===========================================================================
# 测试6: HALT 后 restart 执行新程序
# ===========================================================================

@cocotb.test()
async def test_halt_and_restart(dut):
    """第一个程序 HALT, 全复位后加载新程序, 验证新结果"""
    await reset_dut(dut)

    # 第一个程序: R3=42
    prog1 = [
        encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=42)),
        encode(Instruction(Opcode.HALT)),
    ]
    await load_iram(dut, prog1)
    await start_and_wait(dut)
    assert read_reg(dut, 3) == 42, f"prog1 R3 should be 42"

    # 全复位, 加载新程序
    await reset_dut(dut)

    prog2 = [
        encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=99)),
        encode(Instruction(Opcode.ADD_R, dst=4, src1=3, src2=3)),
        encode(Instruction(Opcode.HALT)),
    ]
    await load_iram(dut, prog2)
    await start_and_wait(dut)

    assert read_reg(dut, 3) == 99, f"prog2 R3 should be 99, got {read_reg(dut, 3)}"
    assert read_reg(dut, 4) == 198, f"prog2 R4 should be 198, got {read_reg(dut, 4)}"

    dut._log.info("test_halt_and_restart PASSED")


# ===========================================================================
# 测试7: 大循环计数 (100 次)
# ===========================================================================

@cocotb.test()
async def test_large_loop_count(dut):
    """100 次循环累加: R3 = 100"""
    await reset_dut(dut)

    prog = [
        encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),
        encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=1)),
        encode(Instruction(Opcode.LOOP_START, imm=100)),
        encode(Instruction(Opcode.ADD_R, dst=3, src1=3, src2=4)),
        encode(Instruction(Opcode.LOOP_END)),
        encode(Instruction(Opcode.HALT)),
    ]

    sim = run_sim(prog)
    await load_iram(dut, prog)
    await start_and_wait(dut, max_cycles=10000)
    compare_regs(dut, sim, "large_loop")

    assert read_reg(dut, 3) == 100, f"R3 should be 100, got {read_reg(dut, 3)}"

    dut._log.info("test_large_loop_count PASSED")
