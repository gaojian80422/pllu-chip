"""
PlluUnit 冒烟测试 — 验证顶层集成模块的基本连线正确性

PlluUnit 包含: Sequencer + MacArray + VecAlu + LutUnit + ReduceUnit
              + FeedbackMux + PriorityQueue + L1Sram + MsgInterface

通过 debug 端口进行 IRAM 写入和寄存器读取。
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
import sys
import os

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))
from sim.isa import Opcode, Instruction, encode


# ==================== 辅助函数 ====================

async def reset_dut(dut):
    """复位 PlluUnit，将所有输入信号驱动为安全值"""
    clock = Clock(dut.clk, 2, unit="ns")
    cocotb.start_soon(clock.start())

    # 复位有效
    dut.reset.value = 1

    # 控制信号
    dut.io_start.value = 0
    dut.io_stop.value = 0

    # Debug 端口
    dut.io_debugAddr.value = 0
    dut.io_debugWrData.value = 0
    dut.io_debugWrEn.value = 0

    # DMA 接口
    dut.io_dmaDone.value = 0
    dut.io_dmaL1Req.value = 0
    dut.io_dmaL1Wr.value = 0
    dut.io_dmaL1Addr.value = 0
    dut.io_dmaL1WrData.value = 0

    # 消息接口 TX ready（4端口）
    dut.io_txReady_0.value = 0
    dut.io_txReady_1.value = 0
    dut.io_txReady_2.value = 0
    dut.io_txReady_3.value = 0

    # 消息接口 RX valid（4端口）
    dut.io_rxValid_0.value = 0
    dut.io_rxValid_1.value = 0
    dut.io_rxValid_2.value = 0
    dut.io_rxValid_3.value = 0

    # 消息接口 RX data（4端口）
    dut.io_rxData_0.value = 0
    dut.io_rxData_1.value = 0
    dut.io_rxData_2.value = 0
    dut.io_rxData_3.value = 0

    # Barrier
    dut.io_barrierDone.value = 0

    # 保持2个时钟周期的复位
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def write_iram(dut, addr, word):
    """通过 debug 端口写入一条 IRAM 指令

    硬件寄存器映射:
      0x80 = IRAM_ADDR (设置写入地址)
      0x84 = IRAM_DATA (写入数据 + 地址自动递增)
    """
    # 设置 IRAM 写入地址
    dut.io_debugAddr.value = 0x80
    dut.io_debugWrData.value = addr
    dut.io_debugWrEn.value = 1
    await RisingEdge(dut.clk)
    # 写入指令数据（地址自动递增）
    dut.io_debugAddr.value = 0x84
    dut.io_debugWrData.value = word
    await RisingEdge(dut.clk)
    dut.io_debugWrEn.value = 0
    await RisingEdge(dut.clk)


async def load_program(dut, program, start_addr=0):
    """加载整个微程序到 IRAM

    先设置起始地址，然后逐条写入（利用地址自动递增）
    """
    # 设置起始地址
    dut.io_debugAddr.value = 0x80
    dut.io_debugWrData.value = start_addr
    dut.io_debugWrEn.value = 1
    await RisingEdge(dut.clk)
    # 逐条写入指令
    for word in program:
        dut.io_debugAddr.value = 0x84
        dut.io_debugWrData.value = word
        await RisingEdge(dut.clk)
    dut.io_debugWrEn.value = 0
    await RisingEdge(dut.clk)


async def start_and_wait(dut, max_cycles=500):
    """启动执行并等待 halted"""
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0
    for _ in range(max_cycles):
        await RisingEdge(dut.clk)
        if int(dut.io_halted.value) == 1:
            return
    raise TimeoutError("PlluUnit 未在最大周期内 halt")


def read_debug_reg(dut, reg_idx):
    """通过 debug 端口读取寄存器值（组合逻辑，设地址即可读）

    寄存器地址映射: R[i] = 0x10 + i*2
    返回16-bit有符号值
    """
    addr = 0x10 + reg_idx * 2
    dut.io_debugAddr.value = addr
    # dbgRdData 是组合逻辑，直接读 io_debugRdData
    raw = int(dut.io_debugRdData.value)
    if raw >= 0x8000:
        raw -= 0x10000
    return raw


async def read_debug_reg_sync(dut, reg_idx):
    """通过 debug 端口读取寄存器值（先设地址，等1拍后读）

    某些仿真器需要等一个delta cycle才能读到组合逻辑输出
    """
    addr = 0x10 + reg_idx * 2
    dut.io_debugAddr.value = addr
    dut.io_debugWrEn.value = 0
    await RisingEdge(dut.clk)
    raw = int(dut.io_debugRdData.value) & 0xFFFF
    if raw >= 0x8000:
        raw -= 0x10000
    return raw


def make_inst(opcode, dst=0, src1=0, src2=0, imm=0):
    """构造指令并编码"""
    return encode(Instruction(opcode, dst, src1, src2, imm))


# ==================== 测试用例 ====================

@cocotb.test()
async def test_reset_state(dut):
    """复位后: halted=0 (idle态, 非halted), busy=1, error=0

    Sequencer 复位后 running=0, haltedReg=0 — 处于 idle 状态。
    io_halted = haltedReg = 0, io_busy = !haltedReg = 1。
    只有执行 HALT 指令后 haltedReg 才置1。
    """
    await reset_dut(dut)

    halted = int(dut.io_halted.value)
    busy = int(dut.io_busy.value)
    error = int(dut.io_error.value)

    assert halted == 0, f"复位后 halted 应为 0 (idle态), 实际 {halted}"
    assert busy == 1, f"复位后 busy 应为 1 (!halted), 实际 {busy}"
    assert error == 0, f"复位后 error 应为 0, 实际 {error}"


@cocotb.test()
async def test_nop_halt(dut):
    """加载 [NOP, HALT] 微程序, 启动后验证 halted"""
    await reset_dut(dut)

    nop = make_inst(Opcode.NOP)
    halt = make_inst(Opcode.HALT)
    await load_program(dut, [nop, halt])

    await start_and_wait(dut)

    halted = int(dut.io_halted.value)
    assert halted == 1, f"执行 NOP+HALT 后 halted 应为 1, 实际 {halted}"


@cocotb.test()
async def test_load_imm_read_reg(dut):
    """LOAD_IMM R3,42 + HALT, 通过 debug 端口读 R3=42"""
    await reset_dut(dut)

    load_imm = make_inst(Opcode.LOAD_IMM, dst=3, imm=42)
    halt = make_inst(Opcode.HALT)
    await load_program(dut, [load_imm, halt])

    await start_and_wait(dut)

    val = await read_debug_reg_sync(dut, 3)
    assert val == 42, f"R3 应为 42, 实际 {val}"


@cocotb.test()
async def test_load_program_iram(dut):
    """写入多条 NOP + HALT, 验证执行完成"""
    await reset_dut(dut)

    nop = make_inst(Opcode.NOP)
    halt = make_inst(Opcode.HALT)
    # 5条NOP + 1条HALT
    program = [nop] * 5 + [halt]
    await load_program(dut, program)

    await start_and_wait(dut)

    halted = int(dut.io_halted.value)
    busy = int(dut.io_busy.value)
    assert halted == 1, f"执行 5xNOP+HALT 后 halted 应为 1, 实际 {halted}"
    assert busy == 0, f"执行 5xNOP+HALT 后 busy 应为 0, 实际 {busy}"
