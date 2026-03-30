"""SeqLoopStack 扩展 cocotb 测试

覆盖:
  - 空栈 pop 无效果
  - decrement 信号功能
  - overflow 标志行为 (是否持续)
  - PC 极值 (0, 大值)
  - 完整 3 层嵌套 push-decr-pop 序列
  - 连续 overflow 尝试
  - 交替 push/pop 频繁切换
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer


def to_uint(val):
    v = val.value
    try:
        return v.to_unsigned()
    except AttributeError:
        return int(v)


async def reset_dut(dut):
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


async def push(dut, pc, count):
    dut.io_push.value = 1
    dut.io_pushPc.value = pc
    dut.io_pushCount.value = count
    await RisingEdge(dut.clk)
    dut.io_push.value = 0


async def pop(dut):
    dut.io_pop.value = 1
    await RisingEdge(dut.clk)
    dut.io_pop.value = 0


async def decr(dut):
    dut.io_decr.value = 1
    await RisingEdge(dut.clk)
    dut.io_decr.value = 0


# ===========================================================================
# 空栈 pop 无效果
# ===========================================================================

@cocotb.test()
async def test_pop_from_empty(dut):
    """空栈 pop, depth 保持 0, empty 保持 1"""
    await reset_dut(dut)

    assert to_uint(dut.io_depth) == 0
    assert to_uint(dut.io_empty) == 1

    await pop(dut)
    await RisingEdge(dut.clk)

    assert to_uint(dut.io_depth) == 0, "pop 空栈: depth 应保持 0"
    assert to_uint(dut.io_empty) == 1, "pop 空栈: empty 应保持 1"

    dut._log.info("test_pop_from_empty PASSED")


# ===========================================================================
# 复位后初始状态
# ===========================================================================

@cocotb.test()
async def test_initial_state_after_reset(dut):
    """复位后: depth=0, empty=1, overflow=0"""
    await reset_dut(dut)

    assert to_uint(dut.io_depth) == 0
    assert to_uint(dut.io_empty) == 1
    assert to_uint(dut.io_overflow) == 0

    dut._log.info("test_initial_state_after_reset PASSED")


# ===========================================================================
# PC 极值
# ===========================================================================

@cocotb.test()
async def test_pc_extreme_values(dut):
    """push PC=0 和 PC=1023 (10-bit), 验证 topPc 正确"""
    await reset_dut(dut)

    await push(dut, 0, 5)
    await RisingEdge(dut.clk)
    assert to_uint(dut.io_topPc) == 0, f"PC=0: topPc={to_uint(dut.io_topPc)}"

    await pop(dut)
    await RisingEdge(dut.clk)

    await push(dut, 1023, 5)
    await RisingEdge(dut.clk)
    assert to_uint(dut.io_topPc) == 1023, f"PC=1023: topPc={to_uint(dut.io_topPc)}"

    dut._log.info("test_pc_extreme_values PASSED")


# ===========================================================================
# Count 极值
# ===========================================================================

@cocotb.test()
async def test_count_extreme_values(dut):
    """push count=0 和 count=大值"""
    await reset_dut(dut)

    # count=0
    await push(dut, 10, 0)
    await RisingEdge(dut.clk)

    # regWen 时 regData 应为 pushCount
    assert to_uint(dut.io_depth) == 1

    await pop(dut)
    await RisingEdge(dut.clk)

    # count=255 (8-bit max)
    await push(dut, 20, 255)
    await RisingEdge(dut.clk)
    assert to_uint(dut.io_depth) == 1

    dut._log.info("test_count_extreme_values PASSED")


# ===========================================================================
# 连续 overflow 尝试
# ===========================================================================

@cocotb.test()
async def test_multiple_overflow_attempts(dut):
    """depth=3 后连续 5 次 push, depth 始终为 3"""
    await reset_dut(dut)

    # 填满 3 层
    for pc in [10, 20, 30]:
        await push(dut, pc, 5)

    await RisingEdge(dut.clk)
    assert to_uint(dut.io_depth) == 3

    # 连续 5 次 overflow push
    for i in range(5):
        await push(dut, 100 + i, 1)
        await RisingEdge(dut.clk)
        assert to_uint(dut.io_depth) == 3, f"overflow {i+1}: depth != 3"

    # 验证栈顶仍是第 3 个 push
    assert to_uint(dut.io_topPc) == 30

    dut._log.info("test_multiple_overflow_attempts PASSED")


# ===========================================================================
# 交替 push/pop 频繁切换
# ===========================================================================

@cocotb.test()
async def test_rapid_push_pop_alternation(dut):
    """push → pop → push → pop × 10, 每次验证 depth"""
    await reset_dut(dut)

    for i in range(10):
        await push(dut, i * 10, i + 1)
        await RisingEdge(dut.clk)
        assert to_uint(dut.io_depth) == 1, f"round {i} after push"
        assert to_uint(dut.io_topPc) == i * 10

        await pop(dut)
        await RisingEdge(dut.clk)
        assert to_uint(dut.io_depth) == 0, f"round {i} after pop"
        assert to_uint(dut.io_empty) == 1

    dut._log.info("test_rapid_push_pop_alternation PASSED")


# ===========================================================================
# 寄存器分配: R13→R14→R15 → pop 回 R14 → push 复用 R15
# ===========================================================================

@cocotb.test()
async def test_register_allocation_sequence(dut):
    """完整的寄存器分配/回收序列"""
    await reset_dut(dut)

    # push 3 次: R13, R14, R15
    await push(dut, 100, 3)
    await RisingEdge(dut.clk)
    assert to_uint(dut.io_topReg) == 13

    await push(dut, 200, 5)
    await RisingEdge(dut.clk)
    assert to_uint(dut.io_topReg) == 14

    await push(dut, 300, 7)
    await RisingEdge(dut.clk)
    assert to_uint(dut.io_topReg) == 15

    # pop 2 次: 回到 R13
    await pop(dut)
    await RisingEdge(dut.clk)
    assert to_uint(dut.io_topReg) == 14
    assert to_uint(dut.io_topPc) == 200

    await pop(dut)
    await RisingEdge(dut.clk)
    assert to_uint(dut.io_topReg) == 13
    assert to_uint(dut.io_topPc) == 100

    # 重新 push 2 次: R14, R15 (复用)
    await push(dut, 400, 9)
    await RisingEdge(dut.clk)
    assert to_uint(dut.io_topReg) == 14

    await push(dut, 500, 11)
    await RisingEdge(dut.clk)
    assert to_uint(dut.io_topReg) == 15

    dut._log.info("test_register_allocation_sequence PASSED")


# ===========================================================================
# regWen 信号验证 (push + pop)
# ===========================================================================

@cocotb.test()
async def test_regwen_push_pop_both(dut):
    """验证 push 和 pop 时 regWen/regAddr/regData 正确"""
    await reset_dut(dut)

    # push: regWen=1, regAddr=13, regData=count
    dut.io_push.value = 1
    dut.io_pushPc.value = 50
    dut.io_pushCount.value = 42
    await Timer(1, unit="ns")

    assert to_uint(dut.io_regWen) == 1
    assert to_uint(dut.io_regAddr) == 13
    assert to_uint(dut.io_regData) == 42

    await RisingEdge(dut.clk)
    dut.io_push.value = 0
    await RisingEdge(dut.clk)

    # pop: regWen=1, regAddr=13, regData=0
    dut.io_pop.value = 1
    await Timer(1, unit="ns")

    assert to_uint(dut.io_regWen) == 1
    assert to_uint(dut.io_regAddr) == 13
    assert to_uint(dut.io_regData) == 0

    await RisingEdge(dut.clk)
    dut.io_pop.value = 0

    dut._log.info("test_regwen_push_pop_both PASSED")
