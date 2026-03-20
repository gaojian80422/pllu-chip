"""
MsgFifo cocotb 测试
dataWidth=144, depth=4 的同步 FIFO
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge


async def reset_dut(dut):
    """复位 DUT"""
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
    """push 一个数据 — 在上升沿前设置，上升沿后清除"""
    dut.io_push.value = 1
    dut.io_pushData.value = data
    await RisingEdge(dut.clk)  # 时钟沿采样 push=1
    dut.io_push.value = 0
    dut.io_pushData.value = 0
    await FallingEdge(dut.clk)  # 等组合输出稳定


async def pop_one(dut):
    """pop 一个数据 — 读取 popData 后 pop"""
    val = int(dut.io_popData.value)
    dut.io_pop.value = 1
    await RisingEdge(dut.clk)  # 时钟沿采样 pop=1
    dut.io_pop.value = 0
    await FallingEdge(dut.clk)  # 等组合输出稳定
    return val


@cocotb.test()
async def test_push_pop(dut):
    """push 3 个值, pop 得到相同值 (FIFO 顺序)"""
    await reset_dut(dut)

    # 验证初始状态
    assert int(dut.io_empty.value) == 1, "初始应为空"
    assert int(dut.io_full.value) == 0, "初始不应满"

    # push 三个值
    await push_one(dut, 0xAABBCC)
    await push_one(dut, 0x112233)
    await push_one(dut, 0xDEADBEEF)

    assert int(dut.io_count.value) == 3, f"count 应为 3, 实际 {int(dut.io_count.value)}"
    assert int(dut.io_empty.value) == 0, "非空"

    # pop 三个值, 验证 FIFO 顺序
    v0 = await pop_one(dut)
    assert v0 == 0xAABBCC, f"第1个应为 0xAABBCC, 实际 {v0:#x}"

    v1 = await pop_one(dut)
    assert v1 == 0x112233, f"第2个应为 0x112233, 实际 {v1:#x}"

    v2 = await pop_one(dut)
    assert v2 == 0xDEADBEEF, f"第3个应为 0xDEADBEEF, 实际 {v2:#x}"

    assert int(dut.io_empty.value) == 1, "pop 完后应为空"
    assert int(dut.io_count.value) == 0, "count 应为 0"


@cocotb.test()
async def test_full(dut):
    """push 到满, 再 push 无效"""
    await reset_dut(dut)

    # depth=4, 推入 4 个
    for i in range(4):
        assert int(dut.io_full.value) == 0, f"push {i} 前不应满"
        await push_one(dut, i + 1)

    assert int(dut.io_full.value) == 1, "4个后应满"
    assert int(dut.io_count.value) == 4, f"count 应为 4, 实际 {int(dut.io_count.value)}"

    # 再 push 一个 (应被忽略)
    await push_one(dut, 0xFF)

    assert int(dut.io_full.value) == 1, "溢出 push 后仍应满"
    assert int(dut.io_count.value) == 4, "count 不应超过 4"

    # pop 第一个，验证数据正确
    v = await pop_one(dut)
    assert v == 1, f"第1个应为 1, 实际 {v}"


@cocotb.test()
async def test_empty_pop(dut):
    """空时 pop 无效, rdPtr 不移动"""
    await reset_dut(dut)

    assert int(dut.io_empty.value) == 1, "初始应为空"

    # 空时 pop (应被忽略)
    dut.io_pop.value = 1
    await RisingEdge(dut.clk)
    dut.io_pop.value = 0
    await FallingEdge(dut.clk)

    assert int(dut.io_empty.value) == 1, "空 pop 后仍应为空"
    assert int(dut.io_count.value) == 0, "count 不应变化"

    # 推入一个后能正常 pop
    await push_one(dut, 0x42)
    v = await pop_one(dut)
    assert v == 0x42, f"应为 0x42, 实际 {v:#x}"


@cocotb.test()
async def test_simultaneous(dut):
    """满时同时 push+pop — RTL 语义: full 时 push 被阻止, 仅 pop 生效"""
    await reset_dut(dut)

    # 先填满 FIFO (4个值: 10, 20, 30, 40)
    for val in [10, 20, 30, 40]:
        await push_one(dut, val)

    assert int(dut.io_full.value) == 1, "应满"
    assert int(dut.io_count.value) == 4, "count 应为 4"

    # 满时同时 push+pop: push 被 full 阻止, 只有 pop 生效 → count 变 3
    dut.io_push.value = 1
    dut.io_pushData.value = 99
    dut.io_pop.value = 1
    await RisingEdge(dut.clk)
    dut.io_push.value = 0
    dut.io_pop.value = 0
    await FallingEdge(dut.clk)

    # count 应为 3 (只有 pop 生效)
    assert int(dut.io_count.value) == 3, f"count 应为 3, 实际 {int(dut.io_count.value)}"
    assert int(dut.io_full.value) == 0, "不满了"

    # 弹出剩余 3 个: 顺序 20, 30, 40
    v1 = await pop_one(dut)
    v2 = await pop_one(dut)
    v3 = await pop_one(dut)

    assert v1 == 20, f"应为 20, 实际 {v1}"
    assert v2 == 30, f"应为 30, 实际 {v2}"
    assert v3 == 40, f"应为 40, 实际 {v3}"
    assert int(dut.io_empty.value) == 1, "最终应为空"

    # 非满时同时 push+pop → 真正一进一出, count 不变
    await push_one(dut, 100)
    await push_one(dut, 200)
    assert int(dut.io_count.value) == 2, "count 应为 2"

    dut.io_push.value = 1
    dut.io_pushData.value = 300
    dut.io_pop.value = 1
    await RisingEdge(dut.clk)
    dut.io_push.value = 0
    dut.io_pop.value = 0
    await FallingEdge(dut.clk)

    # count 不变 (一进一出)
    assert int(dut.io_count.value) == 2, f"非满同步: count 应仍为 2, 实际 {int(dut.io_count.value)}"

    v_a = await pop_one(dut)
    v_b = await pop_one(dut)
    assert v_a == 200, f"应为 200, 实际 {v_a}"
    assert v_b == 300, f"应为 300 (同步入队的), 实际 {v_b}"
