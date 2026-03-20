"""
Sequencer 集成测试: 执行完整微程序，对比 Python sim.sequencer.Sequencer 最终寄存器状态
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
import sys
import os

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))
from sim.isa import Opcode, Instruction, encode
from sim.sequencer import Sequencer as SimSequencer


# ==================== 辅助函数 ====================

async def reset_dut(dut):
    """复位 DUT"""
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
    """加载微程序到 IRAM"""
    for i, word in enumerate(program):
        dut.io_iramWr.value = 1
        dut.io_iramWrAddr.value = i
        dut.io_iramWrData.value = word
        await RisingEdge(dut.clk)
    dut.io_iramWr.value = 0
    await RisingEdge(dut.clk)


async def start_and_wait(dut, max_cycles=5000):
    """启动 sequencer 并等待 HALT"""
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0
    for _ in range(max_cycles):
        await RisingEdge(dut.clk)
        if int(dut.io_halted.value) == 1:
            return
    raise TimeoutError("Sequencer did not halt within max_cycles")


def read_reg(dut, idx):
    """读取寄存器值 (有符号 16-bit)"""
    sig = getattr(dut, f"io_debugRegs_{idx}")
    raw = int(sig.value)
    if raw >= 0x8000:
        raw -= 0x10000
    return raw


def run_sim(program):
    """在 Python 仿真器中执行程序，返回 Sequencer 实例"""
    sim = SimSequencer()
    sim.load_program(program)
    sim.run(max_cycles=100000)
    return sim


# ==================== 程序构造 ====================

def make_fibonacci_program(n=10):
    """fib(n): 迭代 n 次后 R3 为 fib(n), R4 为 fib(n+1)
    初始: R3=0(a), R4=1(b), R5=0(temp)
    每次: temp=a+b, a=b, b=temp
    迭代10次后: R3=fib(10)=55, R4=fib(11)=89
    """
    return [
        encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),       # R3 = a = 0
        encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=1)),       # R4 = b = 1
        encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=0)),       # R5 = temp
        encode(Instruction(Opcode.LOOP_START, imm=n)),             # loop n 次
        encode(Instruction(Opcode.ADD_R, dst=5, src1=3, src2=4)), # temp = a + b
        encode(Instruction(Opcode.MOVE, dst=3, src1=4)),           # a = b
        encode(Instruction(Opcode.MOVE, dst=4, src1=5)),           # b = temp
        encode(Instruction(Opcode.LOOP_END)),
        encode(Instruction(Opcode.HALT)),
    ]


def make_nested_loop_program():
    """3级嵌套循环 10×5×3=150 次
    R3 = counter (每次内层循环 +1)
    预期: R3 = 150
    """
    return [
        encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),       # R3 = counter = 0
        encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=1)),       # R4 = 1
        encode(Instruction(Opcode.LOOP_START, imm=10)),            # 外层 10
        encode(Instruction(Opcode.LOOP_START, imm=5)),             # 中层 5
        encode(Instruction(Opcode.LOOP_START, imm=3)),             # 内层 3
        encode(Instruction(Opcode.ADD_R, dst=3, src1=3, src2=4)), # counter++
        encode(Instruction(Opcode.LOOP_END)),                      # end 内层
        encode(Instruction(Opcode.LOOP_END)),                      # end 中层
        encode(Instruction(Opcode.LOOP_END)),                      # end 外层
        encode(Instruction(Opcode.HALT)),
    ]


def make_sum_1_to_10_program():
    """计算 1+2+...+10 = 55
    R3=sum, R4=i (从1累加到10), R5=步长1
    预期: R3 = 55, R4 = 10
    """
    return [
        encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),       # R3 = sum = 0
        encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=0)),       # R4 = i = 0
        encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=1)),       # R5 = 1
        encode(Instruction(Opcode.LOOP_START, imm=10)),            # loop 10 次
        encode(Instruction(Opcode.ADD_R, dst=4, src1=4, src2=5)), # i += 1
        encode(Instruction(Opcode.ADD_R, dst=3, src1=3, src2=4)), # sum += i
        encode(Instruction(Opcode.LOOP_END)),
        encode(Instruction(Opcode.HALT)),
    ]


# ==================== 测试用例 ====================

@cocotb.test()
async def test_fibonacci_vs_sim(dut):
    """计算 fib(10)，对比 Python 仿真器最终寄存器状态"""
    await reset_dut(dut)
    prog = make_fibonacci_program(10)

    # Python 仿真器执行
    sim = run_sim(prog)

    # RTL 执行
    await load_iram(dut, prog)
    await start_and_wait(dut, max_cycles=5000)

    # 对比所有寄存器
    for r in range(16):
        rtl_val = read_reg(dut, r)
        sim_val = int(sim.regs[r])
        # sim 寄存器为 int16, 需符号处理一致
        if sim_val >= 0x8000:
            sim_val -= 0x10000
        assert rtl_val == sim_val, \
            f"R{r} mismatch: RTL={rtl_val}, SIM={sim_val}"

    # 验证 fib(10)=55 在 R3（a 经10次迭代后的值）
    r3 = read_reg(dut, 3)
    assert r3 == 55, f"fib(10) should be 55 in R3, got {r3}"


@cocotb.test()
async def test_nested_loop_150(dut):
    """3级嵌套循环 10×5×3=150 次，对比 Python 仿真器"""
    await reset_dut(dut)
    prog = make_nested_loop_program()

    # Python 仿真器执行
    sim = run_sim(prog)

    # RTL 执行
    await load_iram(dut, prog)
    await start_and_wait(dut, max_cycles=5000)

    # 对比所有寄存器
    for r in range(16):
        rtl_val = read_reg(dut, r)
        sim_val = int(sim.regs[r])
        if sim_val >= 0x8000:
            sim_val -= 0x10000
        assert rtl_val == sim_val, \
            f"R{r} mismatch: RTL={rtl_val}, SIM={sim_val}"

    # R3 = 150
    r3 = read_reg(dut, 3)
    assert r3 == 150, f"nested loop counter should be 150, got {r3}"


@cocotb.test()
async def test_sum_1_to_10(dut):
    """计算 1+2+...+10=55，对比 Python 仿真器"""
    await reset_dut(dut)
    prog = make_sum_1_to_10_program()

    # Python 仿真器执行
    sim = run_sim(prog)

    # RTL 执行
    await load_iram(dut, prog)
    await start_and_wait(dut, max_cycles=5000)

    # 对比所有寄存器
    for r in range(16):
        rtl_val = read_reg(dut, r)
        sim_val = int(sim.regs[r])
        if sim_val >= 0x8000:
            sim_val -= 0x10000
        assert rtl_val == sim_val, \
            f"R{r} mismatch: RTL={rtl_val}, SIM={sim_val}"

    # R3 = 55, R4 = 10
    r3 = read_reg(dut, 3)
    r4 = read_reg(dut, 4)
    assert r3 == 55, f"sum(1..10) should be 55, got {r3}"
    assert r4 == 10, f"i should be 10, got {r4}"
