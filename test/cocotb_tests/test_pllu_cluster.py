"""
PlluCluster cocotb 测试 — 验证4个PlluUnit + MeshInterconnect + BarrierTree集成

PlluCluster 包含:
  - 4个 PlluUnit (pllus_0 ~ pllus_3)
  - MeshInterconnect (2x2 mesh)
  - BarrierTree (sim配置, 4-port)

通过 debug 端口对各 PLLU 进行 IRAM 写入和寄存器读取。
debug 地址解码: io_debugAddr[9:8] = plluSel, io_debugAddr[7:0] = plluOffset
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
import sys
import os

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))
from sim.isa import Opcode, Instruction, encode


# ==================== 常量 ====================

NUM_PLLUS = 4
PLLU_ADDR_SPACE = 256  # 每个PLLU 256字节地址空间 (8-bit offset)

# debug 寄存器偏移 (PlluUnit 内部)
DBG_REG_BASE = 0x10    # R[i] = 0x10 + i*2
DBG_IRAM_ADDR = 0x80
DBG_IRAM_DATA = 0x84


# ==================== 辅助函数 ====================

def make_inst(opcode, dst=0, src1=0, src2=0, imm=0):
    """构造指令并编码"""
    return encode(Instruction(opcode, dst, src1, src2, imm))


async def reset_cluster(dut):
    """复位 PlluCluster，将所有输入信号驱动为安全值"""
    clock = Clock(dut.clk, 2, unit="ns")
    cocotb.start_soon(clock.start())

    # 复位有效
    dut.reset.value = 1

    # 控制信号
    dut.io_plluStart.value = 0
    dut.io_plluStop.value = 0

    # Debug 端口
    dut.io_debugAddr.value = 0
    dut.io_debugWrData.value = 0
    dut.io_debugWrEn.value = 0

    # Barrier
    dut.io_barrierMask.value = 0xF   # 4个PLLU都参与
    dut.io_barrierReset.value = 0

    # DMA 输入信号（每个 PLLU 独立）
    for i in range(NUM_PLLUS):
        getattr(dut, f"io_dmaDone_{i}").value = 0
        getattr(dut, f"io_dmaL1Req_{i}").value = 0
        getattr(dut, f"io_dmaL1Wr_{i}").value = 0
        getattr(dut, f"io_dmaL1Addr_{i}").value = 0
        getattr(dut, f"io_dmaL1WrData_{i}").value = 0

    # 保持2个时钟周期的复位
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


def cluster_debug_addr(pllu_id, offset):
    """计算 PlluCluster 的 debug 地址

    io_debugAddr[9:8] = pllu_id, io_debugAddr[7:0] = offset
    """
    return (pllu_id << 8) | (offset & 0xFF)


async def write_iram_cluster(dut, pllu_id, iram_addr, word):
    """通过 debug 端口向指定 PLLU 的 IRAM 写入一条指令

    步骤:
    1. 写 IRAM_ADDR (offset 0x80) 设置写入地址
    2. 写 IRAM_DATA (offset 0x84) 写入数据（地址自动递增）
    """
    # 设置 IRAM 写入地址
    dut.io_debugAddr.value = cluster_debug_addr(pllu_id, DBG_IRAM_ADDR)
    dut.io_debugWrData.value = iram_addr
    dut.io_debugWrEn.value = 1
    await RisingEdge(dut.clk)
    # 写入指令数据
    dut.io_debugAddr.value = cluster_debug_addr(pllu_id, DBG_IRAM_DATA)
    dut.io_debugWrData.value = word
    await RisingEdge(dut.clk)
    dut.io_debugWrEn.value = 0
    await RisingEdge(dut.clk)


async def load_program_cluster(dut, pllu_id, program, start_addr=0):
    """向指定 PLLU 加载整个微程序到 IRAM

    先设置起始地址，然后逐条写入（利用地址自动递增）
    """
    # 设置起始地址
    dut.io_debugAddr.value = cluster_debug_addr(pllu_id, DBG_IRAM_ADDR)
    dut.io_debugWrData.value = start_addr
    dut.io_debugWrEn.value = 1
    await RisingEdge(dut.clk)
    # 逐条写入指令
    for word in program:
        dut.io_debugAddr.value = cluster_debug_addr(pllu_id, DBG_IRAM_DATA)
        dut.io_debugWrData.value = word
        await RisingEdge(dut.clk)
    dut.io_debugWrEn.value = 0
    await RisingEdge(dut.clk)


async def start_pllus(dut, mask):
    """启动指定的 PLLU（mask 为 4-bit 位掩码）"""
    dut.io_plluStart.value = mask
    await RisingEdge(dut.clk)
    dut.io_plluStart.value = 0
    await RisingEdge(dut.clk)


async def wait_all_halted(dut, mask=0xF, max_cycles=1000):
    """等待指定 PLLU 全部 halted

    mask: 需要等待的 PLLU 位掩码
    """
    for _ in range(max_cycles):
        await RisingEdge(dut.clk)
        halted = int(dut.io_plluHalted.value)
        if (halted & mask) == mask:
            return
    raise TimeoutError(
        f"PlluCluster 未在 {max_cycles} 周期内全部 halt, "
        f"期望 mask=0x{mask:X}, 实际 halted=0x{int(dut.io_plluHalted.value):X}"
    )


async def read_debug_reg_cluster(dut, pllu_id, reg_idx):
    """通过 debug 端口读取指定 PLLU 的寄存器值

    寄存器地址映射: R[i] = 0x10 + i*2
    设置地址后等1拍再读（icarus 需要等 delta cycle）
    返回 16-bit 有符号值
    """
    addr = cluster_debug_addr(pllu_id, DBG_REG_BASE + reg_idx * 2)
    dut.io_debugAddr.value = addr
    dut.io_debugWrEn.value = 0
    await RisingEdge(dut.clk)
    raw = int(dut.io_debugRdData.value) & 0xFFFF
    if raw >= 0x8000:
        raw -= 0x10000
    return raw


# ==================== 测试用例 ====================

@cocotb.test()
async def test_cluster_reset(dut):
    """复位后验证所有 PLLU 状态

    Sequencer 复位后 running=0, haltedReg=0 (idle 态):
      - io_plluHalted = 0x0 (4个PLLU均未halted)
      - io_plluBusy   = 0xF (4个PLLU均busy, 因为 busy = !halted)
      - io_plluError_N = 0x00
    """
    await reset_cluster(dut)

    halted = int(dut.io_plluHalted.value)
    busy = int(dut.io_plluBusy.value)

    assert halted == 0x0, (
        f"复位后 plluHalted 应为 0x0 (idle态), 实际 0x{halted:X}"
    )
    assert busy == 0xF, (
        f"复位后 plluBusy 应为 0xF (!halted), 实际 0x{busy:X}"
    )

    # 检查所有 PLLU 的 error 信号
    for i in range(NUM_PLLUS):
        error = int(getattr(dut, f"io_plluError_{i}").value)
        assert error == 0, (
            f"复位后 plluError_{i} 应为 0, 实际 {error}"
        )


@cocotb.test()
async def test_all_run_halt(dut):
    """所有 PLLU 加载 NOP+HALT -> 批量启动(plluStart=0xF) -> 全 halted

    验证:
    1. 4个 PLLU 同时加载程序
    2. 一次性启动所有 PLLU
    3. 所有 PLLU 都能独立执行并 halt
    """
    await reset_cluster(dut)

    nop = make_inst(Opcode.NOP)
    halt = make_inst(Opcode.HALT)
    program = [nop, halt]

    # 向4个 PLLU 加载相同的程序
    for pllu_id in range(NUM_PLLUS):
        await load_program_cluster(dut, pllu_id, program)

    # 批量启动所有 PLLU
    await start_pllus(dut, 0xF)

    # 等待全部 halted
    await wait_all_halted(dut, mask=0xF, max_cycles=500)

    halted = int(dut.io_plluHalted.value)
    busy = int(dut.io_plluBusy.value)

    assert halted == 0xF, (
        f"全部执行 NOP+HALT 后 plluHalted 应为 0xF, 实际 0x{halted:X}"
    )
    assert busy == 0x0, (
        f"全部执行 NOP+HALT 后 plluBusy 应为 0x0, 实际 0x{busy:X}"
    )


@cocotb.test()
async def test_barrier_sync(dut):
    """所有 PLLU 执行 BARRIER+HALT -> BarrierTree 自动同步释放 -> 全 halted

    BarrierTree 工作原理:
    1. 每个 PLLU 执行 BARRIER 指令时发出 barrierReq
    2. BarrierTree 收集所有 arrive 信号
    3. 当 (arrivedReg & barrierMask) == barrierMask 时 allArrived
    4. 经过 releasePipe (5级) 后 released=1
    5. 所有 PLLU 收到 barrierDone 后继续执行

    注意: barrierReset 需要在开始前脉冲一下，清除可能的残留状态
    """
    await reset_cluster(dut)

    # 清除 barrier 残留状态
    dut.io_barrierReset.value = 1
    await RisingEdge(dut.clk)
    dut.io_barrierReset.value = 0
    await RisingEdge(dut.clk)

    # 确保 barrierMask 覆盖4个 PLLU
    dut.io_barrierMask.value = 0xF

    barrier = make_inst(Opcode.BARRIER)
    halt = make_inst(Opcode.HALT)
    program = [barrier, halt]

    # 向4个 PLLU 加载相同的程序
    for pllu_id in range(NUM_PLLUS):
        await load_program_cluster(dut, pllu_id, program)

    # 批量启动所有 PLLU
    await start_pllus(dut, 0xF)

    # 等待全部 halted (barrier 同步 + HALT)
    # 给更多时间，因为 barrier 需要 releasePipe 延迟
    await wait_all_halted(dut, mask=0xF, max_cycles=1000)

    halted = int(dut.io_plluHalted.value)
    assert halted == 0xF, (
        f"BARRIER+HALT 后 plluHalted 应为 0xF, 实际 0x{halted:X}"
    )


@cocotb.test()
async def test_debug_pllu_select(dut):
    """PLLU[0] 加载 LOAD_IMM R3,10; PLLU[1] 加载 LOAD_IMM R3,20
    通过 debug 端口分别读 R3 值，验证 debug 地址解码正确

    验证:
    1. 不同 PLLU 能加载不同程序
    2. debug 端口能正确选择目标 PLLU 读取
    3. 各 PLLU 的寄存器状态独立
    """
    await reset_cluster(dut)

    halt = make_inst(Opcode.HALT)

    # PLLU[0]: LOAD_IMM R3, 10 -> HALT
    load_r3_10 = make_inst(Opcode.LOAD_IMM, dst=3, imm=10)
    await load_program_cluster(dut, 0, [load_r3_10, halt])

    # PLLU[1]: LOAD_IMM R3, 20 -> HALT
    load_r3_20 = make_inst(Opcode.LOAD_IMM, dst=3, imm=20)
    await load_program_cluster(dut, 1, [load_r3_20, halt])

    # PLLU[2]: LOAD_IMM R3, 30 -> HALT
    load_r3_30 = make_inst(Opcode.LOAD_IMM, dst=3, imm=30)
    await load_program_cluster(dut, 2, [load_r3_30, halt])

    # PLLU[3]: LOAD_IMM R3, 40 -> HALT
    load_r3_40 = make_inst(Opcode.LOAD_IMM, dst=3, imm=40)
    await load_program_cluster(dut, 3, [load_r3_40, halt])

    # 启动所有 PLLU
    await start_pllus(dut, 0xF)
    await wait_all_halted(dut, mask=0xF, max_cycles=500)

    # 通过 debug 端口分别读取各 PLLU 的 R3
    expected = {0: 10, 1: 20, 2: 30, 3: 40}
    for pllu_id, exp_val in expected.items():
        val = await read_debug_reg_cluster(dut, pllu_id, 3)
        assert val == exp_val, (
            f"PLLU[{pllu_id}] R3 应为 {exp_val}, 实际 {val}"
        )


@cocotb.test()
async def test_barrier_stall_sync(dut):
    """BARRIER stall 同步测试 — 验证 BARRIER 真正阻塞后由 BarrierTree 释放

    与 test_barrier_sync 的区别:
      stall 修复后 BARRIER 真正阻塞 Sequencer (stallWait=3'b100),
      不是 fire-and-forget。所有 PLLU 必须都 arrive 后 BarrierTree 才会
      allArrived → releasePipe(5级) → released=1 → 各 PLLU 的 barrierDone=1
      → Sequencer 解除 stall → 继续执行 LOAD_IMM R5,1 → HALT。

    微程序: BARRIER → LOAD_IMM R5,1 → HALT

    验证:
      1. 批量启动后被 BARRIER 阻塞
      2. BarrierTree 自动检测所有 arrive 后释放
      3. 全部 halted=0xF
      4. 各 PLLU R5=1 证明 BARRIER 后续指令被执行
    """
    await reset_cluster(dut)

    # 清除 barrier 残留状态
    dut.io_barrierReset.value = 1
    await RisingEdge(dut.clk)
    dut.io_barrierReset.value = 0
    await RisingEdge(dut.clk)

    # 确保 barrierMask 覆盖4个 PLLU
    dut.io_barrierMask.value = 0xF

    barrier = make_inst(Opcode.BARRIER)
    load_r5_1 = make_inst(Opcode.LOAD_IMM, dst=5, imm=1)
    halt = make_inst(Opcode.HALT)
    program = [barrier, load_r5_1, halt]

    # 向4个 PLLU 加载相同的程序
    for pllu_id in range(NUM_PLLUS):
        await load_program_cluster(dut, pllu_id, program)

    # 批量启动所有 PLLU
    await start_pllus(dut, 0xF)

    # 等待全部 halted (barrier stall + BarrierTree释放 + LOAD_IMM + HALT)
    await wait_all_halted(dut, mask=0xF, max_cycles=1000)

    halted = int(dut.io_plluHalted.value)
    assert halted == 0xF, (
        f"BARRIER stall 同步后 plluHalted 应为 0xF, 实际 0x{halted:X}"
    )

    # 验证各 PLLU 的 R5=1, 证明 BARRIER 后续指令被正确执行
    for pllu_id in range(NUM_PLLUS):
        val = await read_debug_reg_cluster(dut, pllu_id, 5)
        assert val == 1, (
            f"PLLU[{pllu_id}] R5 应为 1 (BARRIER 后续指令), 实际 {val}"
        )


@cocotb.test()
async def test_pllu_error_detection(dut):
    """PLLU 错误检测测试 — 验证非法指令导致 error 信号

    PLLU[0] 加载非法指令 (opcode=0x3F, 即 RESERVED), 其他 PLLU 加载 NOP+HALT。
    Sequencer 解码非法 opcode 时: isHalt=1 + isReserved=1 → haltedReg=1, errorReg=1。
    PlluUnit 的 errorReg[0] 对应 seq_io_errorIllegalInst。

    验证:
      1. PLLU[0] 的 io_plluError_0 非零
      2. 其他 PLLU 正常 halted 且无错误
    """
    await reset_cluster(dut)

    nop = make_inst(Opcode.NOP)
    halt = make_inst(Opcode.HALT)
    normal_program = [nop, halt]

    # PLLU[0]: 非法指令 (opcode=0x3F → 编码: 0x3F << 26 = 0xFC000000)
    illegal_inst = 0xFC000000
    await load_program_cluster(dut, 0, [illegal_inst])

    # 其他 PLLU: NOP + HALT
    for pllu_id in range(1, NUM_PLLUS):
        await load_program_cluster(dut, pllu_id, normal_program)

    # 启动全部
    await start_pllus(dut, 0xF)

    # 等待所有 PLLU halted (非法指令也会导致 halt)
    await wait_all_halted(dut, mask=0xF, max_cycles=500)

    # 验证 PLLU[0] 的 error 非零
    error_0 = int(dut.io_plluError_0.value)
    assert error_0 != 0, (
        f"PLLU[0] 执行非法指令后 plluError_0 应非零, 实际 {error_0}"
    )

    # 验证其他 PLLU 正常 halted 且无错误
    for i in range(1, NUM_PLLUS):
        error_i = int(getattr(dut, f"io_plluError_{i}").value)
        assert error_i == 0, (
            f"PLLU[{i}] 执行正常程序后 plluError_{i} 应为 0, 实际 {error_i}"
        )


# ==================== P2 新增测试 ====================

@cocotb.test()
async def test_single_pllu_error_isolation(dut):
    """T75: 单PLLU error不影响其余 — PLLU[0]执行非法指令, 其余正常执行并产生正确结果

    与 test_pllu_error_detection 的区别:
      此测试额外验证其他 PLLU 的寄存器结果正确,
      证明一个 PLLU 的 error 完全隔离，不会影响其他 PLLU 的计算。
    """
    await reset_cluster(dut)

    halt = make_inst(Opcode.HALT)

    # PLLU[0]: 非法指令 → error + halt
    illegal_inst = 0xFC000000  # opcode=0x3F (RESERVED)
    await load_program_cluster(dut, 0, [illegal_inst])

    # PLLU[1]: LOAD_IMM R3,11 → ADD_R R3,R3,R3 → HALT → R3=22
    prog1 = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=11),
        make_inst(Opcode.ADD_R, dst=3, src1=3, src2=3),
        halt,
    ]
    await load_program_cluster(dut, 1, prog1)

    # PLLU[2]: LOAD_IMM R3,33 → HALT → R3=33
    prog2 = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=33),
        halt,
    ]
    await load_program_cluster(dut, 2, prog2)

    # PLLU[3]: LOAD_IMM R3,44 → HALT → R3=44
    prog3 = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=44),
        halt,
    ]
    await load_program_cluster(dut, 3, prog3)

    # 启动所有 PLLU
    await start_pllus(dut, 0xF)
    await wait_all_halted(dut, mask=0xF, max_cycles=500)

    # PLLU[0] 应有 error
    error_0 = int(dut.io_plluError_0.value)
    assert error_0 != 0, f"PLLU[0] 执行非法指令后 error 应非零, 实际 {error_0}"

    # 其他 PLLU 不应有 error, 且寄存器结果正确
    expected_r3 = {1: 22, 2: 33, 3: 44}
    for pllu_id, exp_val in expected_r3.items():
        error_i = int(getattr(dut, f"io_plluError_{pllu_id}").value)
        assert error_i == 0, (
            f"PLLU[{pllu_id}] error 应为 0 (不受 PLLU[0] 影响), 实际 {error_i}"
        )
        val = await read_debug_reg_cluster(dut, pllu_id, 3)
        assert val == exp_val, (
            f"PLLU[{pllu_id}] R3 应为 {exp_val}, 实际 {val} — error 隔离失败"
        )


@cocotb.test()
async def test_partial_pllu_startup(dut):
    """T78: 部分PLLU启动(mask控制) — 仅启动 PLLU[0] 和 PLLU[2], 验证 PLLU[1/3] 不受影响

    PlluCluster 通过 io_plluStart 的 4-bit 掩码选择性启动 PLLU。
    未启动的 PLLU 应保持 idle 状态 (halted=0, busy=1)。
    """
    await reset_cluster(dut)

    halt = make_inst(Opcode.HALT)

    # 仅向 PLLU[0] 和 PLLU[2] 加载程序
    prog0 = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=55),
        halt,
    ]
    await load_program_cluster(dut, 0, prog0)

    prog2 = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=77),
        halt,
    ]
    await load_program_cluster(dut, 2, prog2)

    # 仅启动 PLLU[0] 和 PLLU[2] (mask=0b0101=0x5)
    await start_pllus(dut, 0x5)

    # 等待 PLLU[0] 和 PLLU[2] halted
    await wait_all_halted(dut, mask=0x5, max_cycles=500)

    halted = int(dut.io_plluHalted.value)

    # PLLU[0] 和 PLLU[2] 应 halted (bit 0 和 bit 2)
    assert (halted & 0x5) == 0x5, (
        f"PLLU[0] 和 PLLU[2] 应 halted, halted=0x{halted:X}"
    )

    # PLLU[1] 和 PLLU[3] 未启动, 仍应处于 idle 态 (halted=0)
    assert (halted & 0xA) == 0x0, (
        f"PLLU[1] 和 PLLU[3] 未启动, 应保持 idle (halted=0), "
        f"但 halted=0x{halted:X}"
    )

    # 验证已启动 PLLU 的寄存器正确
    val0 = await read_debug_reg_cluster(dut, 0, 3)
    assert val0 == 55, f"PLLU[0] R3 应为 55, 实际 {val0}"

    val2 = await read_debug_reg_cluster(dut, 2, 3)
    assert val2 == 77, f"PLLU[2] R3 应为 77, 实际 {val2}"


@cocotb.test()
async def test_debug_pllu_running_state(dut):
    """T79: debug bridge读取运行中PLLU — 在PLLU执行死循环时, debug端口仍可读寄存器

    验证:
    1. PLLU[0] 执行死循环 (BRANCH 0), 保持 running 状态
    2. PLLU[1] 加载并执行 LOAD_IMM R3,42 → HALT
    3. 在 PLLU[0] 运行期间, 通过 debug 读 PLLU[1] R3=42
    4. 在 PLLU[0] 运行期间, 通过 debug 读 PLLU[0] R3 不崩溃
    """
    await reset_cluster(dut)

    # PLLU[0]: LOAD_IMM R3,11 → BRANCH 回自身 (死循环)
    # BRANCH imm=1 → pc = 1 (回到自身, 因为 BRANCH 在地址 1)
    prog0 = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=11),
        make_inst(Opcode.BRANCH, imm=1),  # 跳转到地址 1 (死循环)
    ]
    await load_program_cluster(dut, 0, prog0)

    # PLLU[1]: LOAD_IMM R3,42 → HALT
    halt = make_inst(Opcode.HALT)
    prog1 = [
        make_inst(Opcode.LOAD_IMM, dst=3, imm=42),
        halt,
    ]
    await load_program_cluster(dut, 1, prog1)

    # 启动 PLLU[0] 和 PLLU[1]
    await start_pllus(dut, 0x3)

    # 等待 PLLU[1] halted (PLLU[0] 不会 halt)
    await wait_all_halted(dut, mask=0x2, max_cycles=500)

    # PLLU[0] 应仍在运行 (not halted)
    halted = int(dut.io_plluHalted.value)
    assert (halted & 0x1) == 0, (
        f"PLLU[0] 应在运行 (死循环, halted=0), 实际 halted=0x{halted:X}"
    )

    # 在 PLLU[0] 运行时, debug 读 PLLU[1] R3
    val1 = await read_debug_reg_cluster(dut, 1, 3)
    assert val1 == 42, (
        f"运行中 debug 读 PLLU[1] R3 应为 42, 实际 {val1}"
    )

    # 在 PLLU[0] 运行时, debug 读 PLLU[0] R3 (不应崩溃)
    val0 = await read_debug_reg_cluster(dut, 0, 3)
    # PLLU[0] 已经执行了 LOAD_IMM R3,11, R3 应为 11
    assert val0 == 11, (
        f"运行中 debug 读 PLLU[0] R3 应为 11, 实际 {val0}"
    )
