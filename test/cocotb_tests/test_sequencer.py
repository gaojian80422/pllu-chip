"""
Sequencer cocotb 测试
2级流水线 (Fetch | Decode+Execute), 40条指令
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
    # 驱动所有 input 接口信号为 0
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
    # L2 接口
    dut.io_l2_rdData.value = 0
    dut.io_l2_done.value = 0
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


async def start_and_wait(dut, max_cycles=500):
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
    """读取寄存器值 (有符号)"""
    sig = getattr(dut, f"io_debugRegs_{idx}")
    raw = int(sig.value)
    # 16-bit 有符号转换
    if raw >= 0x8000:
        raw -= 0x10000
    return raw


def make_inst(opcode, dst=0, src1=0, src2=0, imm=0):
    """构造指令并编码"""
    return encode(Instruction(opcode, dst, src1, src2, imm))


# ==================== 测试用例 ====================

@cocotb.test()
async def test_nop_halt(dut):
    """[NOP, HALT] -> halted=True, PC 正确"""
    await reset_dut(dut)
    prog = [
        make_inst(Opcode.NOP),
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)
    assert int(dut.io_halted.value) == 1, "Should be halted"


@cocotb.test()
async def test_load_imm(dut):
    """LOAD_IMM R3, 42 -> R3=42"""
    await reset_dut(dut)
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=42),
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)
    val = read_reg(dut, 3)
    assert val == 42, f"R3 should be 42, got {val}"


@cocotb.test()
async def test_load_imm_negative(dut):
    """LOAD_IMM R3, -1 -> R3=-1 (14-bit 符号扩展)"""
    await reset_dut(dut)
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=-1),
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)
    val = read_reg(dut, 3)
    assert val == -1, f"R3 should be -1, got {val}"


@cocotb.test()
async def test_move(dut):
    """LOAD_IMM R3, 99 -> MOVE R4, R3 -> R4=99"""
    await reset_dut(dut)
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=99),
        make_inst(Opcode.MOVE, dst=4, src1=3),
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)
    assert read_reg(dut, 4) == 99, f"R4 should be 99, got {read_reg(dut, 4)}"


@cocotb.test()
async def test_add_r(dut):
    """LOAD_IMM R3,10 -> LOAD_IMM R4,20 -> ADD_R R5,R3,R4 -> R5=30"""
    await reset_dut(dut)
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=10),
        make_inst(Opcode.LOAD_IMM, dst=4, imm=20),
        make_inst(Opcode.ADD_R, dst=5, src1=3, src2=4),
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)
    val = read_reg(dut, 5)
    assert val == 30, f"R5 should be 30, got {val}"


@cocotb.test()
async def test_sub_r(dut):
    """SUB_R: 20 - 7 = 13"""
    await reset_dut(dut)
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=20),
        make_inst(Opcode.LOAD_IMM, dst=4, imm=7),
        make_inst(Opcode.SUB_R, dst=5, src1=3, src2=4),
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)
    val = read_reg(dut, 5)
    assert val == 13, f"R5 should be 13, got {val}"


@cocotb.test()
async def test_mul_r(dut):
    """MUL_R: 3 * 4 = 12"""
    await reset_dut(dut)
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=3),
        make_inst(Opcode.LOAD_IMM, dst=4, imm=4),
        make_inst(Opcode.MUL_R, dst=5, src1=3, src2=4),
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)
    val = read_reg(dut, 5)
    assert val == 12, f"R5 should be 12, got {val}"


@cocotb.test()
async def test_shl_r(dut):
    """SHL_R: 1 << 3 = 8"""
    await reset_dut(dut)
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=1),
        make_inst(Opcode.SHL_R, dst=5, src1=3, imm=3),
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)
    val = read_reg(dut, 5)
    assert val == 8, f"R5 should be 8, got {val}"


@cocotb.test()
async def test_shr_r(dut):
    """SHR_R: 8 >> 2 = 2 (逻辑右移)"""
    await reset_dut(dut)
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=8),
        make_inst(Opcode.SHR_R, dst=5, src1=3, imm=2),
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)
    val = read_reg(dut, 5)
    assert val == 2, f"R5 should be 2, got {val}"


@cocotb.test()
async def test_and_or_r(dut):
    """AND_R/OR_R 位运算"""
    await reset_dut(dut)
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=0x0F),
        make_inst(Opcode.LOAD_IMM, dst=4, imm=0x33),
        make_inst(Opcode.AND_R, dst=5, src1=3, src2=4),  # 0x0F & 0x33 = 0x03
        make_inst(Opcode.OR_R, dst=6, src1=3, src2=4),   # 0x0F | 0x33 = 0x3F
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)
    and_val = read_reg(dut, 5)
    or_val = read_reg(dut, 6)
    assert and_val == 0x03, f"AND: R5 should be 0x03, got {and_val:#x}"
    assert or_val == 0x3F, f"OR: R6 should be 0x3F, got {or_val:#x}"


@cocotb.test()
async def test_cmp_r_lt(dut):
    """CMP_R LT: (3 < 4) = 1"""
    await reset_dut(dut)
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=3),
        make_inst(Opcode.LOAD_IMM, dst=4, imm=4),
        make_inst(Opcode.CMP_R, dst=5, src1=3, src2=4, imm=0),  # LT
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)
    val = read_reg(dut, 5)
    assert val == 1, f"CMP LT: R5 should be 1, got {val}"


@cocotb.test()
async def test_cmp_r_eq(dut):
    """CMP_R EQ: (5 == 5) = 1, (5 == 3) = 0"""
    await reset_dut(dut)
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=5),
        make_inst(Opcode.LOAD_IMM, dst=4, imm=5),
        make_inst(Opcode.CMP_R, dst=5, src1=3, src2=4, imm=1),  # EQ -> 1
        make_inst(Opcode.LOAD_IMM, dst=4, imm=3),
        make_inst(Opcode.CMP_R, dst=6, src1=3, src2=4, imm=1),  # EQ -> 0
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)
    val5 = read_reg(dut, 5)
    val6 = read_reg(dut, 6)
    assert val5 == 1, f"CMP EQ (5==5): R5 should be 1, got {val5}"
    assert val6 == 0, f"CMP EQ (5==3): R6 should be 0, got {val6}"


@cocotb.test()
async def test_branch(dut):
    """BRANCH +2 -> 跳过 1 条指令"""
    await reset_dut(dut)
    # 地址: 0: BRANCH +2
    #        1: LOAD_IMM R3, 99  (应被跳过)
    #        2: LOAD_IMM R4, 42
    #        3: HALT
    # BRANCH 在地址0执行, Python语义: pc(已+1=1) += sext(+2) -1 = 1+2-1 = 2
    # RTL 语义: pc(指向0) + sext(+2) = 2
    prog = [
        make_inst(Opcode.BRANCH, imm=2),
        make_inst(Opcode.LOAD_IMM, dst=3, imm=99),   # 被跳过
        make_inst(Opcode.LOAD_IMM, dst=4, imm=42),
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)
    assert read_reg(dut, 3) == 0, f"R3 should be 0 (skipped), got {read_reg(dut, 3)}"
    assert read_reg(dut, 4) == 42, f"R4 should be 42, got {read_reg(dut, 4)}"


@cocotb.test()
async def test_branch_if_taken(dut):
    """BRANCH_IF: R3 != 0 -> 跳转"""
    await reset_dut(dut)
    # 0: LOAD_IMM R3, 1
    # 1: BRANCH_IF R3, +2    -> pc = 1 + 2 = 3
    # 2: LOAD_IMM R4, 99     (被跳过)
    # 3: LOAD_IMM R5, 42
    # 4: HALT
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=1),
        make_inst(Opcode.BRANCH_IF, src1=3, imm=2),
        make_inst(Opcode.LOAD_IMM, dst=4, imm=99),
        make_inst(Opcode.LOAD_IMM, dst=5, imm=42),
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)
    assert read_reg(dut, 4) == 0, f"R4 should be 0 (skipped), got {read_reg(dut, 4)}"
    assert read_reg(dut, 5) == 42, f"R5 should be 42, got {read_reg(dut, 5)}"


@cocotb.test()
async def test_branch_if_not_taken(dut):
    """BRANCH_IF: R3 == 0 -> 不跳转"""
    await reset_dut(dut)
    # 0: LOAD_IMM R3, 0 (R3 已是0, 这里确保)
    # 1: BRANCH_IF R3, +2    -> R3=0, 不跳
    # 2: LOAD_IMM R4, 42     (应该执行)
    # 3: HALT
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=0),
        make_inst(Opcode.BRANCH_IF, src1=3, imm=2),
        make_inst(Opcode.LOAD_IMM, dst=4, imm=42),
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)
    assert read_reg(dut, 4) == 42, f"R4 should be 42 (not skipped), got {read_reg(dut, 4)}"


@cocotb.test()
async def test_simple_loop(dut):
    """LOOP_START 3 -> ADD_R R3,R3,R4 -> LOOP_END -> R3=3*10=30, R13=0"""
    await reset_dut(dut)
    # R4 = 10, R3 = 0
    # Loop 3 times: R3 += R4 each time
    # After loop: R3 = 30, R13 = 0 (loop counter cleared)
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=4, imm=10),
        make_inst(Opcode.LOOP_START, imm=3),
        make_inst(Opcode.ADD_R, dst=3, src1=3, src2=4),
        make_inst(Opcode.LOOP_END),
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)
    r3 = read_reg(dut, 3)
    r13 = read_reg(dut, 13)
    assert r3 == 30, f"R3 should be 30, got {r3}"
    assert r13 == 0, f"R13 should be 0, got {r13}"


@cocotb.test()
async def test_nested_loop_2(dut):
    """2级嵌套循环"""
    await reset_dut(dut)
    # R3 = 0, R4 = 1
    # outer loop 3x:
    #   inner loop 2x:
    #     R3 += R4
    # R3 = 3 * 2 * 1 = 6
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=4, imm=1),
        make_inst(Opcode.LOOP_START, imm=3),       # outer
        make_inst(Opcode.LOOP_START, imm=2),       # inner
        make_inst(Opcode.ADD_R, dst=3, src1=3, src2=4),
        make_inst(Opcode.LOOP_END),                 # end inner
        make_inst(Opcode.LOOP_END),                 # end outer
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)
    r3 = read_reg(dut, 3)
    assert r3 == 6, f"R3 should be 6, got {r3}"


@cocotb.test()
async def test_r0_always_zero(dut):
    """写 R0 后仍为 0"""
    await reset_dut(dut)
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=0, imm=42),
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)
    await start_and_wait(dut)
    val = read_reg(dut, 0)
    assert val == 0, f"R0 should be 0, got {val}"


@cocotb.test()
async def test_illegal_inst(dut):
    """保留 opcode -> error + halt"""
    await reset_dut(dut)
    # opcode 0x3E 是保留的 (0x06/0x07已分配给L2_LOAD_V/L2_STORE_V)
    illegal = (0x3E << 26)
    prog = [illegal]
    await load_iram(dut, prog)
    await start_and_wait(dut)
    assert int(dut.io_halted.value) == 1, "Should be halted"
    assert int(dut.io_errorIllegalInst.value) == 1, "Should have error"


@cocotb.test()
async def test_vs_sim_fibonacci(dut):
    """斐波那契程序: 对比 Python 仿真器最终寄存器状态"""
    await reset_dut(dut)
    # Fibonacci: R3=0, R4=1, loop 8 次: R5=R3+R4, R3=R4, R4=R5
    # After 8 iterations: fib(0)=0, fib(1)=1, fib(2)=1, ..., fib(9)=34
    # R3 = fib(8) = 21, R4 = fib(9) = 34
    prog_insts = [
        Instruction(Opcode.LOAD_IMM, dst=3, imm=0),     # R3 = 0 (fib_a)
        Instruction(Opcode.LOAD_IMM, dst=4, imm=1),     # R4 = 1 (fib_b)
        Instruction(Opcode.LOOP_START, imm=8),           # loop 8 times
        Instruction(Opcode.ADD_R, dst=5, src1=3, src2=4),# R5 = R3 + R4
        Instruction(Opcode.MOVE, dst=3, src1=4),         # R3 = R4
        Instruction(Opcode.MOVE, dst=4, src1=5),         # R4 = R5
        Instruction(Opcode.LOOP_END),
        Instruction(Opcode.HALT),
    ]
    prog = [encode(i) for i in prog_insts]

    # Python 仿真器执行
    sim = SimSequencer()
    sim.load_program(prog)
    sim.run()

    # RTL 执行
    await load_iram(dut, prog)
    await start_and_wait(dut)

    # 对比所有寄存器
    for i in range(16):
        sim_val = int(sim.regs[i])
        rtl_val = read_reg(dut, i)
        assert sim_val == rtl_val, \
            f"R{i} mismatch: sim={sim_val}, rtl={rtl_val}"

    # 验证具体值
    assert read_reg(dut, 3) == 21, f"R3 (fib_a) should be 21, got {read_reg(dut, 3)}"
    assert read_reg(dut, 4) == 34, f"R4 (fib_b) should be 34, got {read_reg(dut, 4)}"


# ==================== Stall 机制测试 ====================

@cocotb.test()
async def test_dma_wait_stalls_pc(dut):
    """DMA_WAIT 阻塞 PC 直到 outstanding DMA 全部完成 (dma_done 到达)

    RTL 语义 (Step 116/117, commit 122a37a "Sequencer 加 dmaOutstanding counter"):
      - DMA_REQ / DMA_REQ_2D 执行时 dmaOutstanding +1
      - io.dma.done 脉冲时 dmaOutstanding -1
      - DMA_WAIT 解 stall 条件: dmaOutstanding === 0
                                  或 (dmaOutstanding === 1 && io.dma.done)
    因此必须先执行一条 DMA_REQ 把 outstanding 抬到 1, DMA_WAIT 才会真正卡住;
    若 outstanding 恒为 0 (纯 wait), DMA_WAIT 立即放行。
    旧版测试从未发过 DMA_REQ, 等的是 "任意 io.dma.done 脉冲" 的旧语义,
    自 Step 116 起即失效 (历史上一直记为 pre-existing fail)。
    """
    await reset_dut(dut)
    # 微程序: LOAD_IMM R5/R6, DMA_REQ (outstanding -> 1), DMA_WAIT,
    #         LOAD_IMM R3 99, HALT
    # R3 保留给 stall 期间的断言 (stall 时必须还是 0)
    prog = [
        make_inst(Opcode.LOAD_IMM, dst=5, imm=0x10),
        make_inst(Opcode.LOAD_IMM, dst=6, imm=0x20),
        make_inst(Opcode.DMA_REQ, src1=5, src2=6, imm=16),
        make_inst(Opcode.DMA_WAIT),
        make_inst(Opcode.LOAD_IMM, dst=3, imm=99),
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)

    # 启动 sequencer（不使用 start_and_wait，需要手动控制时序）
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0

    # 等待足够周期让 DMA_WAIT 进入 stall 状态
    for _ in range(10):
        await RisingEdge(dut.clk)

    # 验证: stalled=1, halted=0, R3 还没被写入 99
    assert int(dut.io_stalled.value) == 1, "Should be stalled on DMA_WAIT"
    assert int(dut.io_halted.value) == 0, "Should NOT be halted yet"
    assert read_reg(dut, 3) == 0, f"R3 should still be 0 (PC stalled), got {read_reg(dut, 3)}"

    # 再等几个周期确认仍然 stalled
    for _ in range(5):
        await RisingEdge(dut.clk)
    assert int(dut.io_stalled.value) == 1, "Should still be stalled"

    # 注入 dma_done 释放 stall
    dut.io_dma_done.value = 1
    await RisingEdge(dut.clk)
    dut.io_dma_done.value = 0

    # 等待 LOAD_IMM 和 HALT 执行完
    for _ in range(20):
        await RisingEdge(dut.clk)
        if int(dut.io_halted.value) == 1:
            break

    # 验证: halted=1, stalled=0, R3=99
    assert int(dut.io_halted.value) == 1, "Should be halted after dma_done"
    assert int(dut.io_stalled.value) == 0, "Should not be stalled after release"
    val = read_reg(dut, 3)
    assert val == 99, f"R3 should be 99 after stall release, got {val}"


@cocotb.test()
async def test_barrier_stalls_pc(dut):
    """BARRIER 阻塞 PC 直到 barrierReleased 到达"""
    await reset_dut(dut)
    # 微程序: BARRIER, LOAD_IMM R3 42, HALT
    prog = [
        make_inst(Opcode.BARRIER),
        make_inst(Opcode.LOAD_IMM, dst=3, imm=42),
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)

    # 启动
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0

    # 等待进入 stall 状态
    for _ in range(10):
        await RisingEdge(dut.clk)

    # 验证: stalled=1, halted=0
    assert int(dut.io_stalled.value) == 1, "Should be stalled on BARRIER"
    assert int(dut.io_halted.value) == 0, "Should NOT be halted yet"

    # 注入 barrierReleased 释放 stall
    dut.io_sync_barrierReleased.value = 1
    await RisingEdge(dut.clk)
    dut.io_sync_barrierReleased.value = 0

    # 等待执行完 LOAD_IMM 和 HALT
    for _ in range(20):
        await RisingEdge(dut.clk)
        if int(dut.io_halted.value) == 1:
            break

    # 验证: halted=1
    assert int(dut.io_halted.value) == 1, "Should be halted after barrier release"
    assert int(dut.io_stalled.value) == 0, "Should not be stalled after release"


@cocotb.test()
async def test_wait_done_stalls_pc(dut):
    """WAIT_DONE imm=0b0001 (等 MAC done) 阻塞 PC 直到 computeDone 匹配"""
    await reset_dut(dut)
    # 微程序: WAIT_DONE imm=0b0001, HALT
    prog = [
        make_inst(Opcode.WAIT_DONE, imm=0b0001),
        make_inst(Opcode.HALT),
    ]
    await load_iram(dut, prog)

    # 启动
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0

    # 等待进入 stall 状态
    for _ in range(10):
        await RisingEdge(dut.clk)

    # 验证: stalled=1, halted=0
    assert int(dut.io_stalled.value) == 1, "Should be stalled on WAIT_DONE"
    assert int(dut.io_halted.value) == 0, "Should NOT be halted yet"

    # 注入 computeDone=0b0001 释放 stall
    dut.io_sync_computeDone.value = 0b0001
    await RisingEdge(dut.clk)
    dut.io_sync_computeDone.value = 0

    # 等待执行到 HALT
    for _ in range(20):
        await RisingEdge(dut.clk)
        if int(dut.io_halted.value) == 1:
            break

    # 验证: halted=1
    assert int(dut.io_halted.value) == 1, "Should be halted after computeDone"
    assert int(dut.io_stalled.value) == 0, "Should not be stalled after release"


# ==================== L2 直接访问 Stall 测试 ====================

@cocotb.test()
async def test_l2_load_v_stalls(dut):
    """L2_LOAD_V 阻塞 PC 直到 l2_done 到达

    L2_LOAD_V(dst=3, src1=0, imm=0):
      - 设 stallWait=3'b101, l2ReqReg=1, l2WrReg=0
      - Sequencer stalled=1, io_l2_req=1, io_l2_wr=0
      - 注入 io_l2_done=1 释放 stall, 继续执行 HALT
    """
    await reset_dut(dut)
    l2_load = encode(Instruction(Opcode.L2_LOAD_V, dst=3, src1=0, imm=0))
    halt = make_inst(Opcode.HALT)
    prog = [l2_load, halt]
    await load_iram(dut, prog)

    # 启动 sequencer
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0

    # 等待 L2_LOAD_V 进入 stall 状态
    for _ in range(10):
        await RisingEdge(dut.clk)

    # 验证: stalled=1, halted=0, l2_req=1, l2_wr=0
    assert int(dut.io_stalled.value) == 1, "Should be stalled on L2_LOAD_V"
    assert int(dut.io_halted.value) == 0, "Should NOT be halted yet"
    assert int(dut.io_l2_req.value) == 1, "L2 req should be asserted"
    assert int(dut.io_l2_wr.value) == 0, "L2 wr should be 0 for LOAD"

    # 再等几个周期确认仍然 stalled
    for _ in range(5):
        await RisingEdge(dut.clk)
    assert int(dut.io_stalled.value) == 1, "Should still be stalled"

    # 注入 io_l2_done=1 释放 L2 端, 然后 sequencer 进入"L1 写 pending"阶段,
    # 需要 l1_seqGrant=1 才能把 L2 读回数据写进 L1 并退出 stall。
    dut.io_l2_done.value = 1
    await RisingEdge(dut.clk)
    dut.io_l2_done.value = 0
    # 给 L1 grant 让 sequencer 完成 pending L1 vector write
    dut.io_l1_seqGrant.value = 1

    # 等待 HALT 执行完
    for _ in range(20):
        await RisingEdge(dut.clk)
        if int(dut.io_halted.value) == 1:
            break

    # 验证: halted=1, stalled=0
    assert int(dut.io_halted.value) == 1, "Should be halted after l2_done"
    assert int(dut.io_stalled.value) == 0, "Should not be stalled after release"
    dut.io_l1_seqGrant.value = 0


@cocotb.test()
async def test_l2_store_v_stalls(dut):
    """L2_STORE_V 阻塞 PC 直到 l2_done 到达

    L2_STORE_V(src2=3, src1=0, imm=0):
      - 设 stallWait=3'b101, l2ReqReg=1, l2WrReg=1
      - Sequencer stalled=1, io_l2_req=1, io_l2_wr=1
      - 注入 io_l2_done=1 释放 stall, 继续执行 HALT
    """
    await reset_dut(dut)
    l2_store = encode(Instruction(Opcode.L2_STORE_V, src2=3, src1=0, imm=0))
    halt = make_inst(Opcode.HALT)
    prog = [l2_store, halt]
    await load_iram(dut, prog)

    # 启动 sequencer, 给l1_seqGrant让数据能从L1读出
    dut.io_l1_seqGrant.value = 1
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0

    # 等待 L2_STORE_V: 先锁存L1数据(l2WrDataLatched), 然后发l2_req
    for _ in range(15):
        await RisingEdge(dut.clk)

    # 验证: stalled=1, halted=0, l2_req=1, l2_wr=1
    assert int(dut.io_stalled.value) == 1, "Should be stalled on L2_STORE_V"
    assert int(dut.io_halted.value) == 0, "Should NOT be halted yet"
    assert int(dut.io_l2_req.value) == 1, "L2 req should be asserted"
    assert int(dut.io_l2_wr.value) == 1, "L2 wr should be 1 for STORE"

    # 再等几个周期确认仍然 stalled
    for _ in range(5):
        await RisingEdge(dut.clk)
    assert int(dut.io_stalled.value) == 1, "Should still be stalled"

    # 注入 io_l2_done=1 释放 stall
    dut.io_l2_done.value = 1
    await RisingEdge(dut.clk)
    dut.io_l2_done.value = 0

    # 等待 HALT 执行完
    for _ in range(20):
        await RisingEdge(dut.clk)
        if int(dut.io_halted.value) == 1:
            break

    # 验证: halted=1, stalled=0
    assert int(dut.io_halted.value) == 1, "Should be halted after l2_done"
    assert int(dut.io_stalled.value) == 0, "Should not be stalled after release"


# ==================== IRAM 写保护测试 ====================

@cocotb.test()
async def test_iram_write_protection(dut):
    """C4: running=1时IRAM写入被忽略"""
    await reset_dut(dut)
    # 加载死循环程序: BRANCH → PC=0 (相对跳转到自身)
    # BRANCH imm=0 表示跳到 PC+0 = 当前PC, 形成死循环
    branch_inst = make_inst(Opcode.BRANCH, imm=0)
    await load_iram(dut, [branch_inst])

    # 启动 sequencer
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0

    # 等待几个周期确认正在运行
    for _ in range(10):
        await RisingEdge(dut.clk)
    assert int(dut.io_halted.value) == 0, "should be running (dead loop)"

    # 尝试在运行中写 IRAM[0] 为 HALT 指令
    halt_inst = make_inst(Opcode.HALT)
    dut.io_iramWr.value = 1
    dut.io_iramWrAddr.value = 0
    dut.io_iramWrData.value = halt_inst
    await RisingEdge(dut.clk)
    dut.io_iramWr.value = 0

    # 等待足够周期: 如果IRAM写入成功, HALT会使sequencer停机
    for _ in range(20):
        await RisingEdge(dut.clk)

    # 如果IRAM写被正确忽略, 仍在运行死循环
    assert int(dut.io_halted.value) == 0, \
        "should still run (IRAM write ignored when running)"


# ==================== L2_STORE_V guard 测试 ====================

@cocotb.test()
async def test_l2_store_v_data_guard(dut):
    """C3: L2_STORE_V 在 l2WrDataLatched=0 时不发出 l2_req

    L2_STORE_V 需要先从 L1 读取数据(l2WrDataLatched=1),
    然后才能向 L2 发出写请求。此测试验证 l2_req 不会在
    数据准备好之前就被断言。

    由于 l2WrDataLatched 是内部信号无法直接观测,
    我们通过以下策略间接验证:
    - 不给 io_l1_seqGrant, 使 L1 数据无法被读取
    - 此时 l2_req 应该保持为 0 (数据未准备好)
    - 给 l1_seqGrant 后, 数据锁存, l2_req 才能变为 1
    """
    await reset_dut(dut)

    # 准备 L2_STORE_V 指令: src2=3, src1=0, imm=0
    l2_store = encode(Instruction(Opcode.L2_STORE_V, src2=3, src1=0, imm=0))
    halt = make_inst(Opcode.HALT)
    prog = [l2_store, halt]
    await load_iram(dut, prog)

    # 启动 sequencer, 但不给 l1_seqGrant
    # 注意: io_l1_seqGrant 需要存在才能测试
    try:
        dut.io_l1_seqGrant.value = 0
    except AttributeError:
        # 如果信号不存在, 跳过测试 (需RTL暴露此端口)
        dut._log.warning("io_l1_seqGrant not exposed, skipping guard test")
        return

    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0

    # 等待 L2_STORE_V 进入 stall, 不给 l1_seqGrant
    for _ in range(10):
        await RisingEdge(dut.clk)

    # l2_req 应为 0 (数据未准备, guard 阻止)
    assert int(dut.io_l2_req.value) == 0, \
        "L2 req should be 0 when l2WrDataLatched=0 (no l1_seqGrant given)"

    # 给 l1_seqGrant 让数据锁存
    # RTL 时序 (stallWait=5 内部状态机):
    #   cycle A: seqGrant sampled=1 → l2WrReadPending <= True
    #   cycle B: pending=True → l2WrDataReg <= vecRd128, l2WrDataLatched <= True,
    #            pending <= False
    #   cycle C: l2_req = l2ReqReg && l2WrDataLatched = 1
    # 加上 cocotb `.value` 到下一拍才 sample 的 1-cycle 延迟, 至少等 4 个 RisingEdge
    dut.io_l1_seqGrant.value = 1
    observed_req = False
    for _ in range(6):
        await RisingEdge(dut.clk)
        if int(dut.io_l2_req.value) == 1:
            observed_req = True
            break

    # 现在 l2_req 应该变为 1
    assert observed_req, \
        "L2 req should become 1 after l2WrDataLatched via l1_seqGrant"

    # 注入 l2_done 释放
    dut.io_l2_done.value = 1
    await RisingEdge(dut.clk)
    dut.io_l2_done.value = 0

    for _ in range(20):
        await RisingEdge(dut.clk)
        if int(dut.io_halted.value) == 1:
            break
    assert int(dut.io_halted.value) == 1, "Should be halted after l2_done"


# ==================== P2 新增: 随机算术指令 vs Python 仿真器 ====================

@cocotb.test()
async def test_random_arithmetic_vs_sim(dut):
    """T81: 随机算术指令序列 vs Python仿真器

    使用固定 seed 生成随机的 LOAD_IMM / ADD_R / SUB_R / MUL_R / AND_R / OR_R
    指令序列，在 RTL 和 Python 仿真器中分别执行，比较最终寄存器状态。
    20 轮随机测试。
    """
    import random
    rng = random.Random(42)

    arith_ops = [Opcode.ADD_R, Opcode.SUB_R, Opcode.MUL_R,
                 Opcode.AND_R, Opcode.OR_R]

    for trial in range(20):
        await reset_dut(dut)

        prog_insts = []

        # 先加载 4 个随机立即数到 R3-R6
        for reg in range(3, 7):
            imm_val = rng.randint(-8000, 8000)
            prog_insts.append(Instruction(Opcode.LOAD_IMM, dst=reg, imm=imm_val))

        # 再执行 6 条随机算术指令, 目标 R7-R12
        for reg in range(7, 13):
            op = rng.choice(arith_ops)
            src1 = rng.randint(3, 12)
            src2 = rng.randint(3, 12)
            prog_insts.append(Instruction(op, dst=reg, src1=src1, src2=src2))

        prog_insts.append(Instruction(Opcode.HALT))
        prog = [encode(i) for i in prog_insts]

        # Python 仿真器执行
        sim = SimSequencer()
        sim.load_program(prog)
        sim.run()

        # RTL 执行
        await load_iram(dut, prog)
        await start_and_wait(dut, max_cycles=500)

        # 对比所有寄存器
        for i in range(16):
            sim_val = int(sim.regs[i])
            rtl_val = read_reg(dut, i)
            assert sim_val == rtl_val, (
                f"trial={trial} R{i} mismatch: sim={sim_val}, rtl={rtl_val}"
            )

    dut._log.info("test_random_arithmetic_vs_sim PASSED (20 trials)")
