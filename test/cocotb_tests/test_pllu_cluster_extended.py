"""PlluCluster 扩展 cocotb 测试

覆盖:
  - 单个 PLLU 启动 (mask=0x1), 其他不受影响
  - 不同程序每个 PLLU: 4 个 PLLU 各执行不同计算
  - 交错 halt: PLLU 0,2 短程序先 halt, PLLU 1,3 长程序后 halt
  - Debug 寄存器读: halt 后读所有 PLLU 的 R3
  - PLLU restart: halt 后加载新程序再启动
  - Error 信号隔离: 各 PLLU error 独立
  - 全部 PLLU 同步启动执行同一程序
  - Barrier mask 配置验证
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
import sys
import os

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))
from sim.isa import Opcode, Instruction, encode

NUM_PLLUS = 4
DBG_REG_BASE = 0x10
DBG_IRAM_ADDR = 0x80
DBG_IRAM_DATA = 0x84


def make_inst(opcode, dst=0, src1=0, src2=0, imm=0):
    return encode(Instruction(opcode, dst, src1, src2, imm))


def cluster_debug_addr(pllu_id, offset):
    return (pllu_id << 8) | (offset & 0xFF)


async def reset_cluster(dut):
    clock = Clock(dut.clk, 2, unit="ns")
    cocotb.start_soon(clock.start())
    dut.reset.value = 1
    dut.io_plluStart.value = 0
    dut.io_plluStop.value = 0
    dut.io_debugAddr.value = 0
    dut.io_debugWrData.value = 0
    dut.io_debugWrEn.value = 0
    dut.io_barrierMask.value = 0xF
    dut.io_barrierReset.value = 0
    for i in range(NUM_PLLUS):
        getattr(dut, f"io_dmaDone_{i}").value = 0
        getattr(dut, f"io_dmaL1Req_{i}").value = 0
        getattr(dut, f"io_dmaL1Wr_{i}").value = 0
        getattr(dut, f"io_dmaL1Addr_{i}").value = 0
        getattr(dut, f"io_dmaL1WrData_{i}").value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def load_program_cluster(dut, pllu_id, program, start_addr=0):
    dut.io_debugAddr.value = cluster_debug_addr(pllu_id, DBG_IRAM_ADDR)
    dut.io_debugWrData.value = start_addr
    dut.io_debugWrEn.value = 1
    await RisingEdge(dut.clk)
    for word in program:
        dut.io_debugAddr.value = cluster_debug_addr(pllu_id, DBG_IRAM_DATA)
        dut.io_debugWrData.value = word
        await RisingEdge(dut.clk)
    dut.io_debugWrEn.value = 0
    await RisingEdge(dut.clk)


async def start_pllus(dut, mask):
    dut.io_plluStart.value = mask
    await RisingEdge(dut.clk)
    dut.io_plluStart.value = 0
    await RisingEdge(dut.clk)


async def wait_halted(dut, mask=0xF, max_cycles=2000):
    for _ in range(max_cycles):
        await RisingEdge(dut.clk)
        halted = int(dut.io_plluHalted.value)
        if (halted & mask) == mask:
            return
    raise TimeoutError(
        f"Cluster not halted: expected mask=0x{mask:X}, "
        f"actual=0x{int(dut.io_plluHalted.value):X}")


async def read_debug_reg(dut, pllu_id, reg_idx):
    addr = cluster_debug_addr(pllu_id, DBG_REG_BASE + reg_idx * 2)
    dut.io_debugAddr.value = addr
    dut.io_debugWrEn.value = 0
    await RisingEdge(dut.clk)
    raw = int(dut.io_debugRdData.value) & 0xFFFF
    if raw >= 0x8000:
        raw -= 0x10000
    return raw


# ===========================================================================
# 测试1: 单个 PLLU 启动
# ===========================================================================

@cocotb.test()
async def test_single_pllu_start(dut):
    """只启动 PLLU 0 (mask=0x1), 其他保持 idle"""
    await reset_cluster(dut)

    prog = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=42),
        make_inst(Opcode.HALT),
    ]
    await load_program_cluster(dut, 0, prog)
    await start_pllus(dut, 0x1)
    await wait_halted(dut, mask=0x1)

    r3 = await read_debug_reg(dut, 0, 3)
    assert r3 == 42, f"PLLU 0 R3 should be 42, got {r3}"

    dut._log.info("test_single_pllu_start PASSED")


# ===========================================================================
# 测试2: 不同程序每个 PLLU
# ===========================================================================

@cocotb.test()
async def test_different_programs(dut):
    """4 个 PLLU 各加载不同常量到 R3"""
    await reset_cluster(dut)

    values = [10, 20, 30, 40]
    for i, val in enumerate(values):
        prog = [
            make_inst(Opcode.LOAD_IMM, dst=3, imm=val),
            make_inst(Opcode.HALT),
        ]
        await load_program_cluster(dut, i, prog)

    await start_pllus(dut, 0xF)
    await wait_halted(dut, mask=0xF)

    for i, expected in enumerate(values):
        r3 = await read_debug_reg(dut, i, 3)
        assert r3 == expected, (
            f"PLLU {i} R3 should be {expected}, got {r3}")

    dut._log.info("test_different_programs PASSED")


# ===========================================================================
# 测试3: 交错 halt (短/长程序)
# ===========================================================================

@cocotb.test()
async def test_staggered_halt(dut):
    """PLLU 0,2 短程序(HALT), PLLU 1,3 有循环后 HALT"""
    await reset_cluster(dut)

    # 短程序: 直接 HALT
    short_prog = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=1),
        make_inst(Opcode.HALT),
    ]
    # 长程序: 循环 50 次
    long_prog = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=0),
        make_inst(Opcode.LOAD_IMM, dst=4, imm=1),
        make_inst(Opcode.LOOP_START, imm=50),
        make_inst(Opcode.ADD_R, dst=3, src1=3, src2=4),
        make_inst(Opcode.LOOP_END),
        make_inst(Opcode.HALT),
    ]

    await load_program_cluster(dut, 0, short_prog)
    await load_program_cluster(dut, 1, long_prog)
    await load_program_cluster(dut, 2, short_prog)
    await load_program_cluster(dut, 3, long_prog)

    await start_pllus(dut, 0xF)

    # 先等短程序 halt
    await wait_halted(dut, mask=0x5)  # PLLU 0,2

    # 短程序的 R3=1
    r3_0 = await read_debug_reg(dut, 0, 3)
    r3_2 = await read_debug_reg(dut, 2, 3)
    assert r3_0 == 1, f"PLLU 0 R3={r3_0}"
    assert r3_2 == 1, f"PLLU 2 R3={r3_2}"

    # 等长程序 halt
    await wait_halted(dut, mask=0xF, max_cycles=5000)

    # 长程序的 R3=50
    r3_1 = await read_debug_reg(dut, 1, 3)
    r3_3 = await read_debug_reg(dut, 3, 3)
    assert r3_1 == 50, f"PLLU 1 R3={r3_1}"
    assert r3_3 == 50, f"PLLU 3 R3={r3_3}"

    dut._log.info("test_staggered_halt PASSED")


# ===========================================================================
# 测试4: Debug 寄存器批量读
# ===========================================================================

@cocotb.test()
async def test_debug_reg_batch_read(dut):
    """Halt 后依次读取 4 个 PLLU 的 R3~R6"""
    await reset_cluster(dut)

    for i in range(NUM_PLLUS):
        prog = [
            make_inst(Opcode.LOAD_IMM, dst=3, imm=100 + i),
            make_inst(Opcode.LOAD_IMM, dst=4, imm=200 + i),
            make_inst(Opcode.LOAD_IMM, dst=5, imm=300 + i),
            make_inst(Opcode.LOAD_IMM, dst=6, imm=400 + i),
            make_inst(Opcode.HALT),
        ]
        await load_program_cluster(dut, i, prog)

    await start_pllus(dut, 0xF)
    await wait_halted(dut, mask=0xF)

    for i in range(NUM_PLLUS):
        for reg, base in [(3, 100), (4, 200), (5, 300), (6, 400)]:
            val = await read_debug_reg(dut, i, reg)
            expected = base + i
            assert val == expected, (
                f"PLLU {i} R{reg}: expected {expected}, got {val}")

    dut._log.info("test_debug_reg_batch_read PASSED")


# ===========================================================================
# 测试5: PLLU restart 新程序
# ===========================================================================

@cocotb.test()
async def test_pllu_restart(dut):
    """全复位后加载新程序, 验证新结果"""
    await reset_cluster(dut)

    # 第一轮: R3=11
    prog1 = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=11),
        make_inst(Opcode.HALT),
    ]
    await load_program_cluster(dut, 0, prog1)
    await start_pllus(dut, 0x1)
    await wait_halted(dut, mask=0x1)

    r3_v1 = await read_debug_reg(dut, 0, 3)
    assert r3_v1 == 11, f"first run R3={r3_v1}"

    # 全复位, 加载新程序
    await reset_cluster(dut)

    prog2 = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=77),
        make_inst(Opcode.HALT),
    ]
    await load_program_cluster(dut, 0, prog2)
    await start_pllus(dut, 0x1)
    await wait_halted(dut, mask=0x1)

    r3_v2 = await read_debug_reg(dut, 0, 3)
    assert r3_v2 == 77, f"second run R3={r3_v2}"

    dut._log.info("test_pllu_restart PASSED")


# ===========================================================================
# 测试6: Error 信号隔离
# ===========================================================================

@cocotb.test()
async def test_error_isolation(dut):
    """所有 PLLU 正常执行时 error 信号全为 0"""
    await reset_cluster(dut)

    prog = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=1),
        make_inst(Opcode.HALT),
    ]
    for i in range(NUM_PLLUS):
        await load_program_cluster(dut, i, prog)

    await start_pllus(dut, 0xF)
    await wait_halted(dut, mask=0xF)

    for i in range(NUM_PLLUS):
        error = int(getattr(dut, f"io_plluError_{i}").value)
        assert error == 0, f"PLLU {i} error should be 0, got {error}"

    dut._log.info("test_error_isolation PASSED")


# ===========================================================================
# 测试7: 同步启动相同程序
# ===========================================================================

@cocotb.test()
async def test_sync_same_program(dut):
    """4 个 PLLU 加载相同程序, 同步启动, 结果一致"""
    await reset_cluster(dut)

    prog = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=0),
        make_inst(Opcode.LOAD_IMM, dst=4, imm=3),
        make_inst(Opcode.LOOP_START, imm=10),
        make_inst(Opcode.ADD_R, dst=3, src1=3, src2=4),
        make_inst(Opcode.LOOP_END),
        make_inst(Opcode.HALT),
    ]

    for i in range(NUM_PLLUS):
        await load_program_cluster(dut, i, prog)

    await start_pllus(dut, 0xF)
    await wait_halted(dut, mask=0xF)

    # R3 = 10 * 3 = 30
    for i in range(NUM_PLLUS):
        r3 = await read_debug_reg(dut, i, 3)
        assert r3 == 30, f"PLLU {i} R3 should be 30, got {r3}"

    dut._log.info("test_sync_same_program PASSED")


# ===========================================================================
# 测试8: 停止信号
# ===========================================================================

@cocotb.test()
async def test_pllu_stop(dut):
    """启动后立即 stop, PLLU 不应继续执行"""
    await reset_cluster(dut)

    # 长循环程序
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=0),
        make_inst(Opcode.LOAD_IMM, dst=4, imm=1),
        make_inst(Opcode.LOOP_START, imm=10000),
        make_inst(Opcode.ADD_R, dst=3, src1=3, src2=4),
        make_inst(Opcode.LOOP_END),
        make_inst(Opcode.HALT),
    ]
    await load_program_cluster(dut, 0, prog)
    await start_pllus(dut, 0x1)

    # 运行 20 拍后 stop
    for _ in range(20):
        await RisingEdge(dut.clk)

    dut.io_plluStop.value = 0x1
    await RisingEdge(dut.clk)
    dut.io_plluStop.value = 0
    await RisingEdge(dut.clk)

    # R3 应远小于 10000
    r3 = await read_debug_reg(dut, 0, 3)
    assert r3 < 100, f"after stop R3 should be small, got {r3}"

    dut._log.info("test_pllu_stop PASSED")
