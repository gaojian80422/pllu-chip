"""
SeqLoopStack cocotb 测试
3级硬件循环栈：LOOP_START/LOOP_END PC保存 + 计数器寄存器分配
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer


def to_uint(val):
    """兼容Bool/UInt的读取，统一转int"""
    v = val.value
    try:
        return v.to_unsigned()
    except AttributeError:
        return int(v)


async def reset_dut(dut):
    """复位DUT"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    dut.reset.value = 1
    dut.io_push.value = 0
    dut.io_pop.value = 0
    dut.io_decr.value = 0
    dut.io_pushPc.value = 0
    dut.io_pushCount.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


@cocotb.test()
async def test_single_loop(dut):
    """push(pc=5, count=3) → depth=1, topPc=5, topReg=13 → pop → depth=0"""
    await reset_dut(dut)

    # push: pc=5, count=3
    dut.io_push.value = 1
    dut.io_pushPc.value = 5
    dut.io_pushCount.value = 3
    await RisingEdge(dut.clk)
    dut.io_push.value = 0
    await RisingEdge(dut.clk)

    depth   = to_uint(dut.io_depth)
    top_pc  = to_uint(dut.io_topPc)
    top_reg = to_uint(dut.io_topReg)
    empty   = to_uint(dut.io_empty)

    assert depth == 1,   f"depth 应为1, 实际={depth}"
    assert top_pc == 5,  f"topPc 应为5, 实际={top_pc}"
    assert top_reg == 13, f"topReg 应为13(R13), 实际={top_reg}"
    assert empty == 0,   f"empty 应为0, 实际={empty}"

    # pop
    dut.io_pop.value = 1
    await RisingEdge(dut.clk)
    dut.io_pop.value = 0
    await RisingEdge(dut.clk)

    depth = to_uint(dut.io_depth)
    empty = to_uint(dut.io_empty)

    assert depth == 0, f"pop后depth应为0, 实际={depth}"
    assert empty == 1, f"pop后empty应为1, 实际={empty}"


@cocotb.test()
async def test_nested_2(dut):
    """两次push → depth=2, 寄存器分别是R13, R14"""
    await reset_dut(dut)

    # push 第1次: pc=10, count=5
    dut.io_push.value = 1
    dut.io_pushPc.value = 10
    dut.io_pushCount.value = 5
    await RisingEdge(dut.clk)

    # push 第2次: pc=20, count=8
    dut.io_pushPc.value = 20
    dut.io_pushCount.value = 8
    await RisingEdge(dut.clk)
    dut.io_push.value = 0
    await RisingEdge(dut.clk)

    depth   = to_uint(dut.io_depth)
    top_pc  = to_uint(dut.io_topPc)
    top_reg = to_uint(dut.io_topReg)

    assert depth == 2,    f"depth 应为2, 实际={depth}"
    assert top_pc == 20,  f"topPc 应为20(第2个), 实际={top_pc}"
    assert top_reg == 14, f"topReg 应为14(R14), 实际={top_reg}"


@cocotb.test()
async def test_nested_3(dut):
    """三次push → depth=3, R13, R14, R15"""
    await reset_dut(dut)

    # push 3次
    dut.io_push.value = 1
    for pc, count in [(5, 3), (15, 7), (25, 10)]:
        dut.io_pushPc.value = pc
        dut.io_pushCount.value = count
        await RisingEdge(dut.clk)
    dut.io_push.value = 0
    await RisingEdge(dut.clk)

    depth    = to_uint(dut.io_depth)
    top_pc   = to_uint(dut.io_topPc)
    top_reg  = to_uint(dut.io_topReg)
    overflow = to_uint(dut.io_overflow)

    assert depth == 3,    f"depth 应为3, 实际={depth}"
    assert top_pc == 25,  f"topPc 应为25(第3个), 实际={top_pc}"
    assert top_reg == 15, f"topReg 应为15(R15), 实际={top_reg}"
    assert overflow == 0, "depth=3时不应overflow"


@cocotb.test()
async def test_overflow(dut):
    """第4次push → depth保持3不变"""
    await reset_dut(dut)

    # push 3次合法
    dut.io_push.value = 1
    for pc, count in [(1, 2), (3, 4), (5, 6)]:
        dut.io_pushPc.value = pc
        dut.io_pushCount.value = count
        await RisingEdge(dut.clk)
    dut.io_push.value = 0
    await RisingEdge(dut.clk)

    assert to_uint(dut.io_depth) == 3, "push 3次后 depth 应为3"

    # 第4次push
    dut.io_push.value = 1
    dut.io_pushPc.value = 99
    dut.io_pushCount.value = 1
    await RisingEdge(dut.clk)
    dut.io_push.value = 0
    await RisingEdge(dut.clk)

    depth = to_uint(dut.io_depth)
    assert depth == 3, f"overflow后depth应仍为3, 实际={depth}"


@cocotb.test()
async def test_overflow_signal_combinational(dut):
    """当depth=3时拉高push，同一周期内overflow应为高"""
    await reset_dut(dut)

    # push 3次合法
    dut.io_push.value = 1
    for pc, count in [(1, 2), (3, 4), (5, 6)]:
        dut.io_pushPc.value = pc
        dut.io_pushCount.value = count
        await RisingEdge(dut.clk)
    dut.io_push.value = 0
    await RisingEdge(dut.clk)

    assert to_uint(dut.io_depth) == 3

    # 拉高push，观察overflow组合输出
    dut.io_push.value = 1
    dut.io_pushPc.value = 99
    dut.io_pushCount.value = 1
    await Timer(1, unit="ns")
    overflow = to_uint(dut.io_overflow)
    assert overflow == 1, f"depth=3时push应触发overflow=1, 实际={overflow}"
    dut.io_push.value = 0


@cocotb.test()
async def test_push_pop_sequence(dut):
    """push→push→pop→push (复用R14)"""
    await reset_dut(dut)

    # push 第1次: depth=1, R13
    dut.io_push.value = 1
    dut.io_pushPc.value = 10
    dut.io_pushCount.value = 5
    await RisingEdge(dut.clk)
    dut.io_push.value = 0
    await RisingEdge(dut.clk)

    assert to_uint(dut.io_depth) == 1
    assert to_uint(dut.io_topReg) == 13

    # push 第2次: depth=2, R14
    dut.io_push.value = 1
    dut.io_pushPc.value = 20
    dut.io_pushCount.value = 3
    await RisingEdge(dut.clk)
    dut.io_push.value = 0
    await RisingEdge(dut.clk)

    assert to_uint(dut.io_depth) == 2
    assert to_uint(dut.io_topReg) == 14

    # pop: depth=1, 栈顶变回 R13/pc=10
    dut.io_pop.value = 1
    await RisingEdge(dut.clk)
    dut.io_pop.value = 0
    await RisingEdge(dut.clk)

    assert to_uint(dut.io_depth) == 1
    assert to_uint(dut.io_topPc) == 10
    assert to_uint(dut.io_topReg) == 13

    # push 第3次: depth=2，新条目在栈位置1，分配R14(复用)
    dut.io_push.value = 1
    dut.io_pushPc.value = 30
    dut.io_pushCount.value = 7
    await RisingEdge(dut.clk)
    dut.io_push.value = 0
    await RisingEdge(dut.clk)

    depth   = to_uint(dut.io_depth)
    top_pc  = to_uint(dut.io_topPc)
    top_reg = to_uint(dut.io_topReg)

    assert depth == 2,    f"depth 应为2, 实际={depth}"
    assert top_pc == 30,  f"topPc 应为30, 实际={top_pc}"
    assert top_reg == 14, f"topReg 应为14(复用R14), 实际={top_reg}"


@cocotb.test()
async def test_regwen_on_push(dut):
    """push时regWen应为高，regAddr=13，regData=pushCount"""
    await reset_dut(dut)

    # 先让push=1，检查组合输出
    dut.io_push.value = 1
    dut.io_pushPc.value = 7
    dut.io_pushCount.value = 100
    await Timer(1, unit="ns")
    reg_wen  = to_uint(dut.io_regWen)
    reg_addr = to_uint(dut.io_regAddr)
    reg_data = to_uint(dut.io_regData)
    assert reg_wen  == 1,   f"push时regWen应为1, 实际={reg_wen}"
    assert reg_addr == 13,  f"push时regAddr应为13, 实际={reg_addr}"
    assert reg_data == 100, f"push时regData应为100, 实际={reg_data}"

    await RisingEdge(dut.clk)
    dut.io_push.value = 0
    await RisingEdge(dut.clk)
    assert to_uint(dut.io_depth) == 1


@cocotb.test()
async def test_regwen_on_pop(dut):
    """pop时regWen应为高，写0到对应寄存器"""
    await reset_dut(dut)

    # 先push
    dut.io_push.value = 1
    dut.io_pushPc.value = 5
    dut.io_pushCount.value = 4
    await RisingEdge(dut.clk)
    dut.io_push.value = 0
    await RisingEdge(dut.clk)

    assert to_uint(dut.io_depth) == 1

    # pop：检查regWen=1, regAddr=13, regData=0
    dut.io_pop.value = 1
    await Timer(1, unit="ns")
    reg_wen  = to_uint(dut.io_regWen)
    reg_addr = to_uint(dut.io_regAddr)
    reg_data = to_uint(dut.io_regData)
    assert reg_wen  == 1,  f"pop时regWen应为1, 实际={reg_wen}"
    assert reg_addr == 13, f"pop时regAddr应为13, 实际={reg_addr}"
    assert reg_data == 0,  f"pop时regData应为0, 实际={reg_data}"

    await RisingEdge(dut.clk)
    dut.io_pop.value = 0
    await RisingEdge(dut.clk)
    assert to_uint(dut.io_depth) == 0
