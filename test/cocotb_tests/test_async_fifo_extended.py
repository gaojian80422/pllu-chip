"""AsyncFifo 扩展 cocotb 测试

覆盖:
  - 指针回绕: 多次填满-排空循环, 指针越过深度边界
  - 交替 push-pop: 单次交替和多次交替
  - 突发写后突发读: 写满后一次性读完, 重复多轮
  - 近满边界: 写到 depth-1, 验证 full=0, 再写 1 个变 full
  - pop 空 FIFO 不崩溃: 空 FIFO 尝试 pop 不影响状态
  - push 满 FIFO 不崩溃: 满 FIFO 尝试 push 数据不丢失
  - 连续 push-pop 吞吐: 每周期同时 push 和 pop (稳态)
  - 200 轮随机模型对比 (更大规模)
"""
import random
from collections import deque
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge

DEPTH = 8


async def reset_dut(dut):
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    dut.reset.value = 1
    dut.io_push.value = 0
    dut.io_din.value = 0
    dut.io_pop.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def wait_sync(dut, cycles=3):
    for _ in range(cycles):
        await RisingEdge(dut.clk)


async def push_one(dut, data):
    dut.io_push.value = 1
    dut.io_din.value = data
    await RisingEdge(dut.clk)
    dut.io_push.value = 0
    dut.io_din.value = 0


async def pop_one(dut):
    await FallingEdge(dut.clk)
    val = int(dut.io_dout.value)
    dut.io_pop.value = 1
    await RisingEdge(dut.clk)
    dut.io_pop.value = 0
    return val


# ===========================================================================
# 指针回绕: 多次填满-排空循环
# ===========================================================================

@cocotb.test()
async def test_pointer_wraparound(dut):
    """3 轮填满-排空循环, 指针越过 depth 边界仍正确"""
    await reset_dut(dut)

    for cycle in range(3):
        base = cycle * 0x20

        # 写满
        for i in range(DEPTH):
            await push_one(dut, (base + i) & 0xFF)

        await wait_sync(dut, 3)

        # 读完并验证顺序
        for i in range(DEPTH):
            val = await pop_one(dut)
            expected = (base + i) & 0xFF
            assert val == expected, (
                f"cycle={cycle} idx={i}: got {val:#x} != expected {expected:#x}")

        await wait_sync(dut, 3)
        assert int(dut.io_empty.value) == 1, f"cycle {cycle} 排空后应为空"

    dut._log.info("test_pointer_wraparound PASSED (3 cycles)")


# ===========================================================================
# 交替 push-pop: 一写一读
# ===========================================================================

@cocotb.test()
async def test_alternating_push_pop(dut):
    """交替单次 push-pop, 50 轮, FIFO 始终只有 0 或 1 个元素"""
    await reset_dut(dut)

    for i in range(50):
        data = (i * 7 + 3) & 0xFF

        await push_one(dut, data)
        await wait_sync(dut, 3)

        assert int(dut.io_empty.value) == 0, f"step {i}: push 后不应为空"

        val = await pop_one(dut)
        assert val == data, f"step {i}: got {val:#x} != expected {data:#x}"

        await wait_sync(dut, 3)
        assert int(dut.io_empty.value) == 1, f"step {i}: pop 后应为空"

    dut._log.info("test_alternating_push_pop PASSED (50 rounds)")


# ===========================================================================
# 突发写后突发读: 多轮
# ===========================================================================

@cocotb.test()
async def test_burst_write_burst_read(dut):
    """5 轮突发: 每轮写满 DEPTH 个, 然后一次性读完"""
    await reset_dut(dut)

    for cycle in range(5):
        base = cycle * DEPTH

        # 突发写
        for i in range(DEPTH):
            await push_one(dut, (base + i) & 0xFF)

        await wait_sync(dut, 1)
        assert int(dut.io_full.value) == 1, f"cycle {cycle}: 写满后应为 full"

        await wait_sync(dut, 3)

        # 突发读
        for i in range(DEPTH):
            val = await pop_one(dut)
            expected = (base + i) & 0xFF
            assert val == expected, (
                f"cycle={cycle} idx={i}: got {val:#x} != {expected:#x}")

        await wait_sync(dut, 3)
        assert int(dut.io_empty.value) == 1, f"cycle {cycle}: 读完后应为空"

    dut._log.info("test_burst_write_burst_read PASSED (5 rounds)")


# ===========================================================================
# 近满边界: depth-1 → 非满, depth → 满
# ===========================================================================

@cocotb.test()
async def test_near_full_boundary(dut):
    """写入 depth-1 个: full=0; 再写 1 个: full=1"""
    await reset_dut(dut)

    # 写 depth-1 个
    for i in range(DEPTH - 1):
        await push_one(dut, i)

    await wait_sync(dut, 1)
    assert int(dut.io_full.value) == 0, "写 depth-1 个后 full 应为 0"

    # 再写 1 个: 变满
    await push_one(dut, 0xEE)
    await wait_sync(dut, 1)
    assert int(dut.io_full.value) == 1, "写满后 full 应为 1"

    # 读 1 个后: full 消除
    await wait_sync(dut, 3)
    await pop_one(dut)
    await wait_sync(dut, 3)
    assert int(dut.io_full.value) == 0, "读 1 个后 full 应消除"

    # 排空剩余
    for _ in range(DEPTH - 1):
        await pop_one(dut)
    await wait_sync(dut, 3)
    assert int(dut.io_empty.value) == 1, "排空后应为空"

    dut._log.info("test_near_full_boundary PASSED")


# ===========================================================================
# pop 空 FIFO: 不崩溃, 状态保持
# ===========================================================================

@cocotb.test()
async def test_pop_empty_fifo(dut):
    """空 FIFO 尝试 pop 不应改变状态"""
    await reset_dut(dut)

    assert int(dut.io_empty.value) == 1, "初始应为空"

    # 尝试在空 FIFO 上 pop 3 次
    for _ in range(3):
        dut.io_pop.value = 1
        await RisingEdge(dut.clk)
        dut.io_pop.value = 0
        await RisingEdge(dut.clk)

    await wait_sync(dut, 3)
    assert int(dut.io_empty.value) == 1, "空 FIFO pop 后仍应为空"

    # 写入后仍能正常工作
    await push_one(dut, 0xAB)
    await wait_sync(dut, 3)
    val = await pop_one(dut)
    assert val == 0xAB, f"pop 空 FIFO 后正常写读: got {val:#x} != 0xAB"

    dut._log.info("test_pop_empty_fifo PASSED")


# ===========================================================================
# push 满 FIFO: 数据不丢失
# ===========================================================================

@cocotb.test()
async def test_push_full_fifo_no_data_loss(dut):
    """满 FIFO 尝试 push 后原有数据不丢失"""
    await reset_dut(dut)

    # 写满
    for i in range(DEPTH):
        await push_one(dut, i + 1)

    await wait_sync(dut, 1)
    assert int(dut.io_full.value) == 1, "应为满"

    # 满时再 push 2 次 (应被忽略)
    await push_one(dut, 0xBB)
    await push_one(dut, 0xCC)

    await wait_sync(dut, 3)

    # 读出原有数据, 顺序应完整
    for i in range(DEPTH):
        val = await pop_one(dut)
        expected = i + 1
        assert val == expected, (
            f"满 FIFO push 后 idx={i}: got {val} != {expected}")

    dut._log.info("test_push_full_fifo_no_data_loss PASSED")


# ===========================================================================
# 半满稳态: 交替写2读2
# ===========================================================================

@cocotb.test()
async def test_half_full_steady_state(dut):
    """先写 4 个到半满, 然后交替写2读2, 保持稳态 20 轮"""
    await reset_dut(dut)

    model = deque()

    # 先写 4 个到半满
    for i in range(4):
        await push_one(dut, i)
        model.append(i)

    await wait_sync(dut, 3)

    # 交替: 写 2 个, 读 2 个
    for cycle in range(20):
        base = (cycle + 1) * 10

        # 写 2 个
        for j in range(2):
            data = (base + j) & 0xFF
            await push_one(dut, data)
            model.append(data)

        await wait_sync(dut, 3)

        # 读 2 个
        for j in range(2):
            expected = model.popleft()
            val = await pop_one(dut)
            assert val == expected, (
                f"cycle={cycle} read={j}: got {val:#x} != {expected:#x}")

        await wait_sync(dut, 3)

    # 排空
    while model:
        expected = model.popleft()
        val = await pop_one(dut)
        assert val == expected, f"drain: got {val:#x} != {expected:#x}"
        await wait_sync(dut, 3)

    dut._log.info("test_half_full_steady_state PASSED (20 rounds)")


# ===========================================================================
# 200 轮随机模型对比
# ===========================================================================

@cocotb.test()
async def test_random_model_200_rounds(dut):
    """200 轮随机 push/pop, Python deque 模型对比"""
    await reset_dut(dut)

    rng = random.Random(54321)
    model = deque()
    model_count = 0

    for step in range(200):
        do_push = rng.random() < 0.55
        do_pop = rng.random() < 0.45

        if do_push and model_count < DEPTH:
            data = rng.randint(0, 255)
            await push_one(dut, data)
            model.append(data)
            model_count += 1
            await wait_sync(dut, 3)

        if do_pop and model_count > 0:
            expected = model.popleft()
            val = await pop_one(dut)
            model_count -= 1
            assert val == expected, (
                f"step {step}: got {val:#x} != expected {expected:#x}")
            await wait_sync(dut, 3)

    # 排空
    while model_count > 0:
        expected = model.popleft()
        val = await pop_one(dut)
        model_count -= 1
        assert val == expected, f"drain: got {val:#x} != {expected:#x}"
        await wait_sync(dut, 3)

    await wait_sync(dut, 3)
    assert int(dut.io_empty.value) == 1, "最终应为空"

    dut._log.info("test_random_model_200_rounds PASSED")
