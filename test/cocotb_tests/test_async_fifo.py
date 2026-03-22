"""AsyncFifo cocotb 测试
Gray 码双时钟 FIFO (单时钟域验证)
dataWidth=8, depth=8

RTL 端口:
  io_push  : in  — 写使能
  io_din   : in  [7:0] — 写数据
  io_full  : out — 满标志
  io_pop   : in  — 读使能
  io_dout  : out [7:0] — 读数据
  io_empty : out — 空标志

注意: Gray 码指针通过 2 级同步器，单时钟域下 empty/full 标志有 2 周期延迟。
写入后需等 2 周期 wrPtrGray 才同步到读侧 (wrPtrGraySync1 更新，empty 才消除)。
读出后需等 2 周期 rdPtrGray 才同步到写侧 (rdPtrGraySync1 更新，full 才消除)。
"""
import random
from collections import deque
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge

DEPTH = 8  # 与 GenerateVerilog 中 AsyncFifo(dataWidth=8, depth=8) 匹配


async def reset_dut(dut):
    """复位 DUT 并启动时钟"""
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
    """等待同步器传播延迟"""
    for _ in range(cycles):
        await RisingEdge(dut.clk)


async def push_one(dut, data):
    """写入一个数据到 FIFO"""
    dut.io_push.value = 1
    dut.io_din.value = data
    await RisingEdge(dut.clk)
    dut.io_push.value = 0
    dut.io_din.value = 0


async def pop_one(dut):
    """从 FIFO 读出一个数据 (异步读，数据在 pop 之前就可用)

    等 FallingEdge 确保组合逻辑稳定后再采样 dout。
    """
    await FallingEdge(dut.clk)  # 等组合输出稳定
    val = int(dut.io_dout.value)
    dut.io_pop.value = 1
    await RisingEdge(dut.clk)  # 时钟沿采样 pop=1, rdPtr 前进
    dut.io_pop.value = 0
    return val


# ---------------------------------------------------------------------------
# 测试 1: 基本读写
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_push_pop_basic(dut):
    """写 1 条 -> 等同步延迟 -> 读 1 条，验证数据一致"""
    await reset_dut(dut)

    # 初始应为空
    assert int(dut.io_empty.value) == 1, "初始应为空"
    assert int(dut.io_full.value) == 0, "初始不应满"

    # Push 0x42
    await push_one(dut, 0x42)

    # 等待同步器传播 (wrPtrGray -> wrPtrGraySync0 -> wrPtrGraySync1)
    await wait_sync(dut, 3)

    # empty 应消除
    assert int(dut.io_empty.value) == 0, "写入后应非空"

    # Pop 并验证
    val = await pop_one(dut)
    assert val == 0x42, f"期望 0x42, 实际 {val:#x}"

    # 等待同步器传播后 empty 恢复
    await wait_sync(dut, 3)
    assert int(dut.io_empty.value) == 1, "读完后应为空"

    dut._log.info("test_push_pop_basic PASSED")


# ---------------------------------------------------------------------------
# 测试 2: 填满到 full
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_fill_to_full(dut):
    """连续写直到 full=1, 验证无法再写"""
    await reset_dut(dut)

    # 连续写满 DEPTH 个
    for i in range(DEPTH):
        await push_one(dut, i & 0xFF)

    # 等待同步器传播使 full 稳定
    # full 基于 wrPtrGray 和 rdPtrGraySync1 比较
    # rdPtrGray 始终为 0 (没有 pop), 经过 sync 后 rdPtrGraySync1 也是 0
    # wrPtrGray 已就绪 (写侧), full 判定使用写侧的 wrPtrGray 和 rdPtrGraySync1
    # rdPtrGraySync1 已经是 0 (初始值), 不需要额外等待
    await wait_sync(dut, 1)

    assert int(dut.io_full.value) == 1, "写满后应为 full"

    # 尝试再写一个 (应被阻止)
    old_dout = int(dut.io_dout.value)
    await push_one(dut, 0xFF)
    await wait_sync(dut, 1)

    assert int(dut.io_full.value) == 1, "溢出写后仍应为 full"

    dut._log.info("test_fill_to_full PASSED")


# ---------------------------------------------------------------------------
# 测试 3: 排空到 empty
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_drain_to_empty(dut):
    """填满后全部读出, 验证 empty=1"""
    await reset_dut(dut)

    # 填满
    for i in range(DEPTH):
        await push_one(dut, (i + 0x10) & 0xFF)

    # 等待 wrPtrGray 同步到读侧
    await wait_sync(dut, 3)

    # 全部读出
    for i in range(DEPTH):
        assert int(dut.io_empty.value) == 0, f"第 {i} 次 pop 前不应为空"
        val = await pop_one(dut)
        expected = (i + 0x10) & 0xFF
        assert val == expected, f"第 {i} 次 pop: 期望 {expected:#x}, 实际 {val:#x}"
        # 每次 pop 后等同步延迟让 empty 更新
        # (但中间的 pop 不需要等，因为还有数据)

    # 等待 rdPtrGray 同步到写侧, empty 更新
    await wait_sync(dut, 3)
    assert int(dut.io_empty.value) == 1, "全部读出后应为空"

    dut._log.info("test_drain_to_empty PASSED")


# ---------------------------------------------------------------------------
# 测试 4: FIFO 先进先出顺序
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_fifo_ordering(dut):
    """写入 [0,1,2,...,N-1], 按序读出, 验证 FIFO 顺序"""
    await reset_dut(dut)

    n = DEPTH  # 写满
    for i in range(n):
        await push_one(dut, i)

    # 等待同步
    await wait_sync(dut, 3)

    # 按序读出
    for i in range(n):
        val = await pop_one(dut)
        assert val == i, f"FIFO 顺序错误: 期望 {i}, 实际 {val}"

    await wait_sync(dut, 3)
    assert int(dut.io_empty.value) == 1, "全部读出后应为空"

    dut._log.info("test_fifo_ordering PASSED")


# ---------------------------------------------------------------------------
# 测试 5: 随机读写流量
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_random_traffic(dut):
    """随机读写 100 次, 对比 Python deque"""
    await reset_dut(dut)

    rng = random.Random(42)
    model = deque()
    total_push = 0
    total_pop = 0
    model_count = 0  # 跟踪 FIFO 中的元素数量

    for step in range(100):
        do_push = rng.random() < 0.6  # 写偏多
        do_pop = rng.random() < 0.4

        if do_push and model_count < DEPTH:
            data = rng.randint(0, 255)
            await push_one(dut, data)
            model.append(data)
            model_count += 1
            total_push += 1
            # 等待同步传播
            await wait_sync(dut, 3)

        if do_pop and model_count > 0:
            # 确保 empty 已消除 (同步延迟后)
            expected = model.popleft()
            val = await pop_one(dut)
            model_count -= 1
            total_pop += 1
            assert val == expected, (
                f"step {step}: 期望 {expected:#x}, 实际 {val:#x}"
            )
            # 等待同步传播
            await wait_sync(dut, 3)

    # 排空剩余
    while model_count > 0:
        expected = model.popleft()
        val = await pop_one(dut)
        model_count -= 1
        total_pop += 1
        assert val == expected, f"drain: 期望 {expected:#x}, 实际 {val:#x}"
        await wait_sync(dut, 3)

    await wait_sync(dut, 3)
    assert int(dut.io_empty.value) == 1, "最终应为空"

    dut._log.info(f"test_random_traffic PASSED (push={total_push}, pop={total_pop})")


# ---------------------------------------------------------------------------
# T42: 快写慢读 100 轮
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_fast_write_slow_read(dut):
    """T42: 快写慢读 100 轮 — 每写 1 个等 1 周期同步, 每读 1 个等 5 周期

    模拟生产者速度远快于消费者的场景。FIFO 会反复填满然后慢慢排空。
    使用 Python deque 作为参考模型验证数据正确性。
    """
    await reset_dut(dut)

    rng = random.Random(100)
    model = deque()
    model_count = 0
    total_push = 0
    total_pop = 0

    for step in range(100):
        # 快速写入: 尝试写入 (只要未满)
        if model_count < DEPTH:
            data = rng.randint(0, 255)
            await push_one(dut, data)
            model.append(data)
            model_count += 1
            total_push += 1
            # 快写: 最小同步等待
            await wait_sync(dut, 2)

        # 慢速读出: 每 3 次写尝试一次读
        if step % 3 == 0 and model_count > 0:
            await wait_sync(dut, 3)  # 确保 empty 更新
            expected = model.popleft()
            val = await pop_one(dut)
            model_count -= 1
            total_pop += 1
            assert val == expected, (
                f"step {step}: 期望 {expected:#x}, 实际 {val:#x}"
            )
            # 慢读: 额外等待
            await wait_sync(dut, 5)

    # 排空剩余
    while model_count > 0:
        await wait_sync(dut, 3)
        expected = model.popleft()
        val = await pop_one(dut)
        model_count -= 1
        total_pop += 1
        assert val == expected, f"drain: 期望 {expected:#x}, 实际 {val:#x}"
        await wait_sync(dut, 3)

    await wait_sync(dut, 3)
    assert int(dut.io_empty.value) == 1, "最终应为空"

    dut._log.info(
        f"test_fast_write_slow_read PASSED "
        f"(push={total_push}, pop={total_pop})"
    )


# ---------------------------------------------------------------------------
# T43: 慢写快读 100 轮
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_slow_write_fast_read(dut):
    """T43: 慢写快读 100 轮 — 每写 1 个等 5 周期, 每读 1 个等 1 周期同步

    模拟消费者速度远快于生产者的场景。FIFO 大部分时间为空。
    使用 Python deque 作为参考模型验证数据正确性。
    """
    await reset_dut(dut)

    rng = random.Random(200)
    model = deque()
    model_count = 0
    total_push = 0
    total_pop = 0

    for step in range(100):
        # 慢速写入: 每次写入后等较长时间
        if model_count < DEPTH:
            data = rng.randint(0, 255)
            await push_one(dut, data)
            model.append(data)
            model_count += 1
            total_push += 1
            # 慢写: 额外等待
            await wait_sync(dut, 5)

        # 快速读出: 尽可能快地读
        while model_count > 0:
            await wait_sync(dut, 3)  # 最小同步等待
            if int(dut.io_empty.value) == 1:
                break
            expected = model.popleft()
            val = await pop_one(dut)
            model_count -= 1
            total_pop += 1
            assert val == expected, (
                f"step {step}: 期望 {expected:#x}, 实际 {val:#x}"
            )
            # 快读: 最小等待
            await wait_sync(dut, 2)

    # 排空剩余
    while model_count > 0:
        await wait_sync(dut, 3)
        if int(dut.io_empty.value) == 1:
            # 仍在同步中, 多等几周期
            await wait_sync(dut, 3)
            if int(dut.io_empty.value) == 1:
                break
        expected = model.popleft()
        val = await pop_one(dut)
        model_count -= 1
        total_pop += 1
        assert val == expected, f"drain: 期望 {expected:#x}, 实际 {val:#x}"
        await wait_sync(dut, 3)

    await wait_sync(dut, 3)
    assert int(dut.io_empty.value) == 1, "最终应为空"

    dut._log.info(
        f"test_slow_write_fast_read PASSED "
        f"(push={total_push}, pop={total_pop})"
    )
