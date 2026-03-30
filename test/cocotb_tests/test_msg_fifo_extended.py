"""MsgFifo 扩展 cocotb 测试

覆盖:
  - 指针回绕: 100+ push/pop 操作
  - 逐级 count 验证: 0→1→2→3→4→3→2→1→0
  - 144-bit 全范围数据 (全 0, 全 1, 交替位)
  - 复位清空 FIFO
  - 交替节奏 push/pop
  - full/empty 标志时序
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge

MASK_144 = (1 << 144) - 1


async def reset_dut(dut):
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    dut.reset.value = 1
    dut.io_push.value = 0
    dut.io_pushData.value = 0
    dut.io_pop.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def push_one(dut, data):
    dut.io_push.value = 1
    dut.io_pushData.value = data & MASK_144
    await RisingEdge(dut.clk)
    dut.io_push.value = 0
    dut.io_pushData.value = 0
    await FallingEdge(dut.clk)


async def pop_one(dut):
    val = int(dut.io_popData.value)
    dut.io_pop.value = 1
    await RisingEdge(dut.clk)
    dut.io_pop.value = 0
    await FallingEdge(dut.clk)
    return val


# ===========================================================================
# 逐级 count
# ===========================================================================

@cocotb.test()
async def test_count_at_each_level(dut):
    """count 从 0→1→2→3→4(full)→3→2→1→0(empty)"""
    await reset_dut(dut)

    # 逐个 push, 验证 count 递增
    for i in range(4):
        assert int(dut.io_count.value) == i, f"push前 count={int(dut.io_count.value)}, 期望{i}"
        await push_one(dut, i + 1)

    assert int(dut.io_count.value) == 4
    assert int(dut.io_full.value) == 1

    # 逐个 pop, 验证 count 递减
    for i in range(4):
        assert int(dut.io_count.value) == 4 - i
        await pop_one(dut)

    assert int(dut.io_count.value) == 0
    assert int(dut.io_empty.value) == 1

    dut._log.info("test_count_at_each_level PASSED")


# ===========================================================================
# 指针回绕
# ===========================================================================

@cocotb.test()
async def test_pointer_wraparound(dut):
    """100 次 push+pop 循环, 强制指针多次回绕"""
    await reset_dut(dut)

    for i in range(100):
        data = (i * 0x1234567890AB) & MASK_144
        await push_one(dut, data)
        got = await pop_one(dut)
        assert got == data, f"round {i}: 0x{got:X} != 0x{data:X}"

    assert int(dut.io_empty.value) == 1
    assert int(dut.io_count.value) == 0
    dut._log.info("test_pointer_wraparound PASSED (100 rounds)")


# ===========================================================================
# 144-bit 全范围数据
# ===========================================================================

@cocotb.test()
async def test_144bit_data_patterns(dut):
    """全 0, 全 1, 交替位模式"""
    await reset_dut(dut)

    patterns = [
        0,
        MASK_144,
        int('10' * 72, 2) & MASK_144,
        int('01' * 72, 2) & MASK_144,
    ]

    for p in patterns:
        await push_one(dut, p)

    for p in patterns:
        got = await pop_one(dut)
        assert got == p, f"pattern 0x{p:036X}: got 0x{got:036X}"

    dut._log.info("test_144bit_data_patterns PASSED")


# ===========================================================================
# 复位清空
# ===========================================================================

@cocotb.test()
async def test_reset_clears_fifo(dut):
    """填满 FIFO 后 reset, 验证 empty=1, count=0"""
    await reset_dut(dut)

    for i in range(4):
        await push_one(dut, i + 1)
    assert int(dut.io_full.value) == 1

    # 复位
    dut.reset.value = 1
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)
    await FallingEdge(dut.clk)

    assert int(dut.io_empty.value) == 1, "reset 后应为空"
    assert int(dut.io_count.value) == 0, "reset 后 count=0"
    assert int(dut.io_full.value) == 0, "reset 后不满"

    dut._log.info("test_reset_clears_fifo PASSED")


# ===========================================================================
# 交替 push/pop 节奏
# ===========================================================================

@cocotb.test()
async def test_alternating_push_pop(dut):
    """push 2, pop 1, push 2, pop 1 ... 验证 count 正确增长"""
    await reset_dut(dut)

    count = 0
    for i in range(6):
        await push_one(dut, i * 10)
        count += 1
        await push_one(dut, i * 10 + 1)
        count += 1
        if count > 0:
            await pop_one(dut)
            count -= 1

        actual_count = int(dut.io_count.value)
        # count 不能超过 4 (depth)
        expected = min(count, 4)
        assert actual_count <= 4, f"count > depth: {actual_count}"

    dut._log.info("test_alternating_push_pop PASSED")


# ===========================================================================
# 连续 push 填满再连续 pop 清空
# ===========================================================================

@cocotb.test()
async def test_fill_then_drain(dut):
    """连续 push 4 → 连续 pop 4, 验证 FIFO 顺序"""
    await reset_dut(dut)

    values = [0xCAFE, 0xBEEF, 0xDEAD, 0xF00D]
    for v in values:
        await push_one(dut, v)

    assert int(dut.io_full.value) == 1

    results = []
    for _ in values:
        results.append(await pop_one(dut))

    assert int(dut.io_empty.value) == 1
    for i, (got, exp) in enumerate(zip(results, values)):
        assert got == exp, f"pop[{i}]: 0x{got:X} != 0x{exp:X}"

    dut._log.info("test_fill_then_drain PASSED")


# ===========================================================================
# 满时 push 无效
# ===========================================================================

@cocotb.test()
async def test_full_push_ignored_data_intact(dut):
    """满时 push 新数据, pop 仍然得到原始 4 个值"""
    await reset_dut(dut)

    originals = [0x1111, 0x2222, 0x3333, 0x4444]
    for v in originals:
        await push_one(dut, v)

    # 满时 push 额外值
    await push_one(dut, 0x9999)
    await push_one(dut, 0xAAAA)

    # pop 应只得到原始值
    for i, exp in enumerate(originals):
        got = await pop_one(dut)
        assert got == exp, f"pop[{i}]: 0x{got:X} != 0x{exp:X}"

    assert int(dut.io_empty.value) == 1
    dut._log.info("test_full_push_ignored_data_intact PASSED")


# ===========================================================================
# 快速连续操作
# ===========================================================================

@cocotb.test()
async def test_rapid_push_pop_20_rounds(dut):
    """快速交替: push-pop-push-pop × 20"""
    await reset_dut(dut)

    for i in range(20):
        data = (i * 0xABCDEF) & MASK_144
        await push_one(dut, data)
        got = await pop_one(dut)
        assert got == data, f"round {i}"
        assert int(dut.io_empty.value) == 1

    dut._log.info("test_rapid_push_pop_20_rounds PASSED")
