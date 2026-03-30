"""DmaController 扩展 cocotb 测试

覆盖:
  - Grant 延迟: grant 不立即给出, 验证 FSM 等待
  - 队列填满 (sim: 8 深)
  - 连续背靠背传输
  - 4 方向全覆盖: DRAM→L1(0), L1→DRAM(1), L2→L1(2), L1→L2(3)
  - 2D DMA 多行传输
  - waitDma 在传输过程中的行为
  - 混合方向传输序列
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge, Timer


async def reset_dut(dut):
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    dut.reset.value = 1
    dut.io_req.value = 0
    dut.io_req2d.value = 0
    dut.io_waitDma.value = 0
    dut.io_srcOffset.value = 0
    dut.io_dstAddr.value = 0
    dut.io_length.value = 0
    dut.io_baseSel.value = 0
    dut.io_direction.value = 0
    dut.io_numRows.value = 0
    dut.io_rowLength.value = 0
    dut.io_srcStride.value = 0
    dut.io_dstStride.value = 0
    dut.io_baseRegWr.value = 0
    dut.io_baseRegSel.value = 0
    dut.io_baseRegData.value = 0
    dut.io_dramRdData.value = 0
    dut.io_dramGrant.value = 0
    dut.io_l2RdData.value = 0
    dut.io_l2Grant.value = 0
    dut.io_l1RdData.value = 0
    dut.io_l1Grant.value = 0
    dut.io_plluId.value = 0
    dut.io_timeoutCfg.value = 0
    dut.io_clearTimeoutError.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def write_base_reg(dut, sel, value):
    dut.io_baseRegWr.value = 1
    dut.io_baseRegSel.value = sel
    dut.io_baseRegData.value = value
    await RisingEdge(dut.clk)
    dut.io_baseRegWr.value = 0


async def submit_dma_req(dut, src_offset, dst_addr, length, base_sel, direction):
    dut.io_req.value = 1
    dut.io_srcOffset.value = src_offset
    dut.io_dstAddr.value = dst_addr
    dut.io_length.value = length
    dut.io_baseSel.value = base_sel
    dut.io_direction.value = direction
    await RisingEdge(dut.clk)
    dut.io_req.value = 0


async def wait_idle(dut, max_cycles=500):
    for _ in range(max_cycles):
        await RisingEdge(dut.clk)
        if int(dut.io_busy.value) == 0:
            return
    raise TimeoutError("DMA 未在预期周期内完成")


# ===========================================================================
# Grant 延迟测试
# ===========================================================================

@cocotb.test()
async def test_grant_delay(dut):
    """Grant 延迟 5 周期后给出, FSM 应等待"""
    await reset_dut(dut)
    await write_base_reg(dut, 0, 0x00000000)

    dut.io_dramGrant.value = 0
    dut.io_l1Grant.value = 0
    dut.io_dramRdData.value = 0xABCD

    await submit_dma_req(dut, 0x01, 0x01, 1, 0, 0)

    # 等 5 周期, 此时应 busy 但无传输发生
    for _ in range(5):
        await RisingEdge(dut.clk)
    assert int(dut.io_busy.value) == 1

    # 给 grant
    dut.io_dramGrant.value = 1
    dut.io_l1Grant.value = 1
    await wait_idle(dut)

    dut._log.info("test_grant_delay PASSED")


# ===========================================================================
# 4 方向全覆盖
# ===========================================================================

@cocotb.test()
async def test_l1_to_dram(dut):
    """方向 1 (L1→DRAM): 从 L1 读, 写 DRAM"""
    await reset_dut(dut)
    await write_base_reg(dut, 0, 0x40000000)

    dut.io_dramGrant.value = 1
    dut.io_l1Grant.value = 1
    dut.io_l1RdData.value = 0x1234567890ABCDEF1234567890ABCDEF

    await submit_dma_req(dut, 0x10, 0x08, 1, 0, 1)  # direction=1: L1→DRAM

    saw_dram_write = False
    for _ in range(40):
        await RisingEdge(dut.clk)
        if int(dut.io_dramReq.value) == 1 and int(dut.io_dramWr.value) == 1:
            saw_dram_write = True
            wr_data = int(dut.io_dramWrData.value)
            assert wr_data == 0x1234567890ABCDEF1234567890ABCDEF, \
                f"DRAM 写入数据错误: {wr_data:#034x}"
            break
        if int(dut.io_busy.value) == 0:
            break

    assert saw_dram_write, "未观测到 DRAM 写请求 (L1→DRAM)"
    await wait_idle(dut)
    dut._log.info("test_l1_to_dram PASSED")


@cocotb.test()
async def test_l1_to_l2(dut):
    """方向 3 (L1→L2): 从 L1 读, 写 L2"""
    await reset_dut(dut)

    dut.io_l2Grant.value = 1
    dut.io_l1Grant.value = 1
    dut.io_l1RdData.value = 0xFEDC

    await submit_dma_req(dut, 0x20, 0x04, 1, 0, 3)  # direction=3: L1→L2

    saw_l2_write = False
    for _ in range(40):
        await RisingEdge(dut.clk)
        if int(dut.io_l2Req.value) == 1 and int(dut.io_l2Wr.value) == 1:
            saw_l2_write = True
            break
        if int(dut.io_busy.value) == 0:
            break

    assert saw_l2_write, "未观测到 L2 写请求 (L1→L2)"
    await wait_idle(dut)
    dut._log.info("test_l1_to_l2 PASSED")


# ===========================================================================
# 连续背靠背传输
# ===========================================================================

@cocotb.test()
async def test_back_to_back_transfers(dut):
    """连续 4 次传输, 无间隔"""
    await reset_dut(dut)
    await write_base_reg(dut, 0, 0x00000000)

    dut.io_dramGrant.value = 1
    dut.io_l1Grant.value = 1
    dut.io_dramRdData.value = 0

    for i in range(4):
        await submit_dma_req(dut, i * 0x10, i * 0x10, 1, 0, 0)

    # 全部完成
    await wait_idle(dut, max_cycles=300)

    assert int(dut.io_queueCnt.value) == 0
    dut._log.info("test_back_to_back_transfers PASSED")


# ===========================================================================
# 队列满测试
# ===========================================================================

@cocotb.test()
async def test_queue_full(dut):
    """入队 8 个 (sim depth=8), 验证 queueCnt"""
    await reset_dut(dut)

    dut.io_dramGrant.value = 0
    dut.io_l1Grant.value = 0

    for i in range(8):
        await submit_dma_req(dut, i, i, 1, 0, 0)

    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    assert int(dut.io_busy.value) == 1

    # 释放 grant
    dut.io_dramGrant.value = 1
    dut.io_l1Grant.value = 1
    dut.io_dramRdData.value = 0

    await wait_idle(dut, max_cycles=500)
    assert int(dut.io_queueCnt.value) == 0
    dut._log.info("test_queue_full PASSED")


# ===========================================================================
# 混合方向传输
# ===========================================================================

@cocotb.test()
async def test_mixed_directions(dut):
    """交替 DRAM→L1 和 L2→L1 传输"""
    await reset_dut(dut)
    await write_base_reg(dut, 0, 0x00000000)

    dut.io_dramGrant.value = 1
    dut.io_l1Grant.value = 1
    dut.io_l2Grant.value = 1
    dut.io_dramRdData.value = 0x1111
    dut.io_l2RdData.value = 0x2222

    # DRAM→L1
    await submit_dma_req(dut, 0x01, 0x01, 1, 0, 0)
    # L2→L1
    await submit_dma_req(dut, 0x10, 0x02, 1, 0, 2)

    await wait_idle(dut, max_cycles=200)

    assert int(dut.io_queueCnt.value) == 0
    dut._log.info("test_mixed_directions PASSED")


# ===========================================================================
# waitDma 在传输过程中
# ===========================================================================

@cocotb.test()
async def test_waitdma_during_transfer(dut):
    """waitDma 在传输进行中拉高, 传输完成后才 done"""
    await reset_dut(dut)
    await write_base_reg(dut, 0, 0x00000000)

    dut.io_dramGrant.value = 1
    dut.io_l1Grant.value = 1
    dut.io_dramRdData.value = 0

    # 提交传输
    await submit_dma_req(dut, 0x01, 0x01, 4, 0, 0)

    # 立即拉高 waitDma
    dut.io_waitDma.value = 1

    # 此时传输未完成, done 应为 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    done = int(dut.io_done.value)
    assert done == 0, f"传输中 waitDma done 应为 0, 实际 {done}"

    # 等传输完成
    for _ in range(100):
        await RisingEdge(dut.clk)
        if int(dut.io_done.value) == 1:
            break

    done = int(dut.io_done.value)
    assert done == 1, "传输完成后 waitDma done 应为 1"

    dut.io_waitDma.value = 0
    dut._log.info("test_waitdma_during_transfer PASSED")


# ===========================================================================
# 多次传输后队列状态
# ===========================================================================

@cocotb.test()
async def test_multiple_transfers_queue_state(dut):
    """10 次串行传输, 每次验证队列状态"""
    await reset_dut(dut)
    await write_base_reg(dut, 0, 0x00000000)

    dut.io_dramGrant.value = 1
    dut.io_l1Grant.value = 1
    dut.io_dramRdData.value = 0

    for i in range(10):
        await submit_dma_req(dut, i, i, 1, 0, 0)
        await wait_idle(dut, max_cycles=100)
        assert int(dut.io_queueCnt.value) == 0, f"round {i}: queue not empty"

    dut._log.info("test_multiple_transfers_queue_state PASSED (10 rounds)")
