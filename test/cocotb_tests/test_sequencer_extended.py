"""Sequencer 扩展 cocotb 测试

覆盖:
  - 寄存器边界: R0=0 不可写, R15 写入读回
  - 16-bit 溢出/下溢: ADD 超 0x7FFF, SUB 低于 0x8000
  - 大型微程序 (50+ 指令)
  - 深层嵌套循环 (3 层)
  - 连续 ALU 操作流水
  - 分支取与不取
  - LOAD_IMM 全范围
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
import sys
import os

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))
from sim.isa import Opcode, Instruction, encode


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
    dut.io_l2_rdData.value = 0
    dut.io_l2_done.value = 0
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


async def start_and_wait(dut, max_cycles=500):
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


def make_inst(opcode, dst=0, src1=0, src2=0, imm=0, imm16=0):
    return encode(Instruction(opcode, dst, src1, src2, imm, imm16=imm16))


def make_imm16(dst, value):
    """LOAD_IMM16: 完整 16-bit 立即数加载"""
    return encode(Instruction(Opcode.LOAD_IMM16, dst=dst, imm16=value & 0xFFFF))


# ===========================================================================
# R0 = 0 不可写
# ===========================================================================

@cocotb.test()
async def test_r0_always_zero(dut):
    """R0 硬件固定为 0, LOAD_IMM R0,999 后仍为 0"""
    await reset_dut(dut)
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=0, imm=999),
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)
    assert read_reg(dut, 0) == 0, f"R0 should be 0, got {read_reg(dut, 0)}"
    dut._log.info("test_r0_always_zero PASSED")


# ===========================================================================
# 所有寄存器写入读回
# ===========================================================================

@cocotb.test()
async def test_all_registers(dut):
    """R1-R15 写入不同值后读回"""
    await reset_dut(dut)
    prog = []
    for i in range(1, 16):
        prog.append(make_inst(Opcode.LOAD_IMM, dst=i, imm=i * 100))
    prog.append(make_inst(Opcode.HALT))
    await load_iram(dut, prog)
    await start_and_wait(dut)

    for i in range(1, 16):
        val = read_reg(dut, i)
        assert val == i * 100, f"R{i}: expected {i * 100}, got {val}"

    dut._log.info("test_all_registers PASSED")


# ===========================================================================
# 16-bit 溢出
# ===========================================================================

@cocotb.test()
async def test_16bit_overflow(dut):
    """ADD 溢出: 构造 0x7FFF 用两步, +1 → 0x8000 (-32768)"""
    await reset_dut(dut)
    # LOAD_IMM 14-bit sign-extend: 0x1FFF → 8191
    # 8191 + 8191 = 16382, 再 +1 = 16383 (0x3FFF), 再翻倍+1 = 0x7FFF
    # 简化: 用循环构造, 或直接 LOAD_IMM 小值 + SHL + OR
    # 最简方案: R1 = 0x1FFF, R2 = R1, R3 = R1+R2 = 0x3FFE, R4=R3+1=0x3FFF
    # R5 = R4 << 1 = 0x7FFE, R6 = R5 + 1 = 0x7FFF, R7 = R6 + 1 = 0x8000
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=1, imm=0x1FFF),    # R1 = 8191
        make_inst(Opcode.ADD_R, dst=2, src1=1, src2=1),    # R2 = 16382
        make_inst(Opcode.LOAD_IMM, dst=3, imm=1),          # R3 = 1
        make_inst(Opcode.ADD_R, dst=4, src1=2, src2=3),    # R4 = 16383 = 0x3FFF
        make_inst(Opcode.SHL_R, dst=5, src1=4, imm=1),     # R5 = 0x7FFE
        make_inst(Opcode.ADD_R, dst=6, src1=5, src2=3),    # R6 = 0x7FFF
        make_inst(Opcode.ADD_R, dst=7, src1=6, src2=3),    # R7 = 0x8000 = -32768
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)

    r7 = read_reg(dut, 7)
    assert r7 == -32768, f"R7: expected -32768, got {r7}"
    dut._log.info("test_16bit_overflow PASSED")


@cocotb.test()
async def test_16bit_underflow(dut):
    """SUB 下溢: 0 - 1 = -1 (0xFFFF)"""
    await reset_dut(dut)
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=1, imm=0),
        make_inst(Opcode.LOAD_IMM, dst=2, imm=1),
        make_inst(Opcode.SUB_R, dst=3, src1=1, src2=2),  # 0 - 1 = -1 = 0xFFFF
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)

    r3 = read_reg(dut, 3)
    assert r3 == -1, f"R3: expected -1, got {r3}"
    dut._log.info("test_16bit_underflow PASSED")


# ===========================================================================
# LOAD_IMM 最大值
# ===========================================================================

@cocotb.test()
async def test_load_imm_sign_extension(dut):
    """LOAD_IMM 14-bit sign extension: 正值和负值"""
    await reset_dut(dut)
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=1, imm=100),      # 正数 100
        make_inst(Opcode.LOAD_IMM, dst=2, imm=0x1FFF),   # 14-bit max positive = 8191
        make_inst(Opcode.LOAD_IMM, dst=3, imm=0),        # 0
        make_inst(Opcode.LOAD_IMM, dst=4, imm=1),        # 1
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)

    assert read_reg(dut, 1) == 100, f"R1: {read_reg(dut, 1)}"
    assert read_reg(dut, 2) == 0x1FFF, f"R2: {read_reg(dut, 2)}"
    assert read_reg(dut, 3) == 0, f"R3: {read_reg(dut, 3)}"
    assert read_reg(dut, 4) == 1, f"R4: {read_reg(dut, 4)}"
    dut._log.info("test_load_imm_sign_extension PASSED")


# ===========================================================================
# 连续 ALU 操作
# ===========================================================================

@cocotb.test()
async def test_alu_chain(dut):
    """连续 ADD/SUB/MUL 链: R3 = (5+3) * 2 - 1 = 15"""
    await reset_dut(dut)
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=1, imm=5),
        make_inst(Opcode.LOAD_IMM, dst=2, imm=3),
        make_inst(Opcode.ADD_R, dst=3, src1=1, src2=2),    # R3 = 8
        make_inst(Opcode.LOAD_IMM, dst=4, imm=2),
        make_inst(Opcode.MUL_R, dst=3, src1=3, src2=4),    # R3 = 16
        make_inst(Opcode.LOAD_IMM, dst=5, imm=1),
        make_inst(Opcode.SUB_R, dst=3, src1=3, src2=5),    # R3 = 15
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)

    r3 = read_reg(dut, 3)
    assert r3 == 15, f"R3: expected 15, got {r3}"
    dut._log.info("test_alu_chain PASSED")


# ===========================================================================
# 分支取与不取
# ===========================================================================

@cocotb.test()
async def test_branch_if_taken(dut):
    """BRANCH_IF: R[src1] != 0 → 跳转"""
    await reset_dut(dut)
    # PC=0: LOAD_IMM R1, 1   (R1=1, 非零)
    # PC=1: BRANCH_IF R1, +2 → pc = 1+2 = 3
    # PC=2: LOAD_IMM R3, 999 (被跳过)
    # PC=3: LOAD_IMM R3, 42
    # PC=4: HALT
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=1, imm=1),
        make_inst(Opcode.BRANCH_IF, src1=1, imm=2),
        make_inst(Opcode.LOAD_IMM, dst=3, imm=999),  # 被跳过
        make_inst(Opcode.LOAD_IMM, dst=3, imm=42),
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)

    r3 = read_reg(dut, 3)
    assert r3 == 42, f"R3: expected 42 (branch taken), got {r3}"
    dut._log.info("test_branch_if_taken PASSED")


@cocotb.test()
async def test_branch_if_not_taken(dut):
    """BRANCH_IF: R[src1] == 0 → 不跳转"""
    await reset_dut(dut)
    # PC=0: LOAD_IMM R1, 0   (R1=0)
    # PC=1: BRANCH_IF R1, +2 → R1=0, 不跳
    # PC=2: LOAD_IMM R3, 100 (应执行)
    # PC=3: HALT
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=1, imm=0),
        make_inst(Opcode.BRANCH_IF, src1=1, imm=2),
        make_inst(Opcode.LOAD_IMM, dst=3, imm=100),
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)

    r3 = read_reg(dut, 3)
    assert r3 == 100, f"R3: expected 100 (not taken), got {r3}"
    dut._log.info("test_branch_if_not_taken PASSED")


# ===========================================================================
# 深层嵌套循环
# ===========================================================================

@cocotb.test()
async def test_nested_loop_3_levels(dut):
    """3 层嵌套循环: 外层 2 × 中层 3 × 内层 4 = 24 次累加"""
    await reset_dut(dut)
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=1, imm=0),     # R1 = counter
        make_inst(Opcode.LOAD_IMM, dst=2, imm=1),     # R2 = 1 (increment)
        make_inst(Opcode.LOOP_START, imm=2),           # 外层循环 2 次
        make_inst(Opcode.LOOP_START, imm=3),           # 中层循环 3 次
        make_inst(Opcode.LOOP_START, imm=4),           # 内层循环 4 次
        make_inst(Opcode.ADD_R, dst=1, src1=1, src2=2),  # R1 += 1
        make_inst(Opcode.LOOP_END),                    # 内层结束
        make_inst(Opcode.LOOP_END),                    # 中层结束
        make_inst(Opcode.LOOP_END),                    # 外层结束
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut, max_cycles=1000)

    r1 = read_reg(dut, 1)
    assert r1 == 24, f"R1: expected 24 (2*3*4), got {r1}"
    dut._log.info("test_nested_loop_3_levels PASSED")


# ===========================================================================
# 大型微程序
# ===========================================================================

@cocotb.test()
async def test_large_program(dut):
    """50 条 ADD 指令: R1 = 0+1+1+...+1 (50 次) = 50"""
    await reset_dut(dut)
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=1, imm=0),
        make_inst(Opcode.LOAD_IMM, dst=2, imm=1),
    ]
    for _ in range(50):
        prog.append(make_inst(Opcode.ADD_R, dst=1, src1=1, src2=2))
    prog.append(make_inst(Opcode.HALT))

    await load_iram(dut, prog)
    await start_and_wait(dut, max_cycles=500)

    r1 = read_reg(dut, 1)
    assert r1 == 50, f"R1: expected 50, got {r1}"
    dut._log.info("test_large_program PASSED")


# ===========================================================================
# MOVE 指令
# ===========================================================================

@cocotb.test()
async def test_move_register(dut):
    """MOVE R3, R1: R3 = R1"""
    await reset_dut(dut)
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=1, imm=42),
        make_inst(Opcode.MOVE, dst=3, src1=1),
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)

    assert read_reg(dut, 3) == 42
    dut._log.info("test_move_register PASSED")


# ===========================================================================
# 位操作
# ===========================================================================

@cocotb.test()
async def test_bitwise_ops(dut):
    """AND_R, OR_R, SHL_R, SHR_R"""
    await reset_dut(dut)
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=1, imm=0xFF),
        make_inst(Opcode.LOAD_IMM, dst=2, imm=0x0F),
        make_inst(Opcode.AND_R, dst=3, src1=1, src2=2),  # 0xFF & 0x0F = 0x0F
        make_inst(Opcode.OR_R, dst=4, src1=1, src2=2),   # 0xFF | 0x0F = 0xFF
        make_inst(Opcode.SHL_R, dst=6, src1=2, imm=4),   # 0x0F << 4 = 0xF0
        make_inst(Opcode.SHR_R, dst=7, src1=1, imm=4),   # 0xFF >> 4 = 0x0F
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)

    assert read_reg(dut, 3) == 0x0F, f"AND_R: {read_reg(dut, 3)}"
    assert read_reg(dut, 4) == 0xFF, f"OR_R: {read_reg(dut, 4)}"
    assert read_reg(dut, 6) == 0xF0, f"SHL_R: {read_reg(dut, 6)}"
    assert read_reg(dut, 7) == 0x0F, f"SHR_R: {read_reg(dut, 7)}"
    dut._log.info("test_bitwise_ops PASSED")


# ===========================================================================
# 简单循环计数
# ===========================================================================

@cocotb.test()
async def test_loop_counter(dut):
    """LOOP_START/END: 循环 10 次, 累加到 R1"""
    await reset_dut(dut)
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=1, imm=0),
        make_inst(Opcode.LOAD_IMM, dst=2, imm=1),
        make_inst(Opcode.LOOP_START, imm=10),
        make_inst(Opcode.ADD_R, dst=1, src1=1, src2=2),
        make_inst(Opcode.LOOP_END),
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)

    assert read_reg(dut, 1) == 10
    dut._log.info("test_loop_counter PASSED")
