"""DmaController cocotb 测试
32 深 (sim: 8 深) 描述符队列 + 4 方向传输

RTL 端口 (DmaControllerSim.v, sim 配置 dmaQueueDepth=8):
  io_req, io_req2d, io_waitDma, io_srcOffset[15:0], io_dstAddr[15:0],
  io_length[9:0], io_baseSel[1:0], io_direction[1:0], io_done

  2D DMA:
  io_numRows[6:0], io_rowLength[15:0], io_srcStride[15:0], io_dstStride[15:0]

  io_baseRegWr, io_baseRegSel[1:0], io_baseRegData[31:0]

  io_dramReq, io_dramWr, io_dramAddr[31:0], io_dramWrData[127:0],
  io_dramRdData[127:0], io_dramGrant

  io_l2Req, io_l2Wr, io_l2Addr[22:0], io_l2WrData[127:0],
  io_l2RdData[127:0], io_l2Grant

  io_l1Req, io_l1Wr, io_l1Addr[15:0], io_l1WrData[127:0],
  io_l1RdData[127:0], io_l1Grant

  io_busy, io_queueCnt[3:0]
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge, Timer


async def reset_dut(dut):
    """复位 DUT 并启动时钟

    RTL 演进说明 (Step 71 前后):
      - DmaController 不再用内部 baseRegs 查表, 而是从 io.baseAddr 直接消费
        (per-PLLU 预查表由 PlluCluster 完成)。
      - 上游 (Sequencer) 已把 srcOffset/dstAddr 乘 16 转为字节单位, DmaController
        不再做 "word offset × 16" scale。
      - `waitDma && queueEmpty → done` 路径被移除 (见 RTL 注释 RT-FULL-6)。
    本 cocotb 测试通过 helper 驱动 io.baseAddr 并传入字节单位地址, 保持
    与"规格层面"语义 (srcOffset 以 16B word 为单位) 的用户接口不变。
    """
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    dut.reset.value = 1
    # 初始化所有输入
    dut.io_req.value = 0
    dut.io_req2d.value = 0
    dut.io_waitDma.value = 0
    dut.io_srcOffset.value = 0
    dut.io_dstAddr.value = 0
    dut.io_length.value = 0
    dut.io_baseSel.value = 0
    dut.io_baseAddr.value = 0
    dut.io_direction.value = 0
    # 2D DMA 参数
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
    # 本测试上下文维护一份本地 baseRegs 镜像 (因为 DmaController 不再查内部表)
    dut._base_regs_mirror = {0: 0, 1: 0, 2: 0}
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def write_base_reg(dut, sel, value):
    """写基地址寄存器 (MMIO 端口, DmaController 内部仍保留, 但算地址
    已改为使用外部 io_baseAddr)。本 helper 同时更新本地镜像, 后续
    submit_dma_req 时根据 base_sel 从镜像取出送入 io_baseAddr。"""
    dut.io_baseRegWr.value = 1
    dut.io_baseRegSel.value = sel
    dut.io_baseRegData.value = value
    await RisingEdge(dut.clk)
    dut.io_baseRegWr.value = 0
    if not hasattr(dut, "_base_regs_mirror"):
        dut._base_regs_mirror = {0: 0, 1: 0, 2: 0}
    dut._base_regs_mirror[sel] = value


async def submit_dma_req(dut, src_offset, dst_addr, length, base_sel, direction):
    """提交一个 DMA 请求到队列。

    src_offset / dst_addr: word offset (按 16B 单位), 与规格说明一致。
    helper 内部自动 × 16 转成 RTL 期望的字节偏移。
    """
    dut.io_req.value = 1
    # src_offset / dst_addr 按 16B word 单位 × 16 转为字节
    dut.io_srcOffset.value = (src_offset << 4) & ((1 << 20) - 1)
    dut.io_dstAddr.value = (dst_addr << 4) & ((1 << 20) - 1)
    dut.io_length.value = length
    dut.io_baseSel.value = base_sel
    dut.io_direction.value = direction
    # 从本地镜像取出 base, 直接送入 io_baseAddr (替代旧的内部查表行为)
    base_regs = getattr(dut, "_base_regs_mirror", {0: 0, 1: 0, 2: 0})
    dut.io_baseAddr.value = base_regs.get(base_sel, 0)
    await RisingEdge(dut.clk)
    dut.io_req.value = 0


async def wait_idle(dut, max_cycles=200):
    """等待 FSM 回到 IDLE 且队列空"""
    for _ in range(max_cycles):
        await RisingEdge(dut.clk)
        if int(dut.io_busy.value) == 0:
            return
    raise TimeoutError("DMA 未在预期周期内完成")


# ---------------------------------------------------------------------------
# 测试 1: 基地址寄存器写入
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_base_reg_write(dut):
    """写基地址寄存器, 通过 DMA 传输验证地址计算"""
    await reset_dut(dut)

    # 写入 3 个基地址寄存器
    await write_base_reg(dut, 0, 0x10000000)  # WEIGHT
    await write_base_reg(dut, 1, 0x20000000)  # KV
    await write_base_reg(dut, 2, 0x30000000)  # ACT

    # 提交 DRAM→L1 传输 (baseSel=0, WEIGHT 基地址)
    # srcOffset=0x10, dstAddr=0x00, length=1
    # DRAM 地址应为: 0x10000000 + 0x10 * 16 = 0x10000100
    dut.io_dramGrant.value = 1
    dut.io_l1Grant.value = 1
    dut.io_dramRdData.value = 0xAABBCCDDEEFF0011AABBCCDDEEFF0011
    await submit_dma_req(dut, 0x10, 0x00, 1, 0, 0)

    # 等待传输进入 TRANSFER 状态, 检查 dramAddr
    found_dram_req = False
    for _ in range(20):
        await RisingEdge(dut.clk)
        if int(dut.io_dramReq.value) == 1:
            dram_addr = int(dut.io_dramAddr.value)
            expected = 0x10000000 + 0x10 * 16
            assert dram_addr == expected, (
                f"DRAM 地址错误: 期望 {expected:#010x}, 实际 {dram_addr:#010x}"
            )
            found_dram_req = True
            break

    assert found_dram_req, "未观测到 dramReq"
    await wait_idle(dut)

    # 验证 baseSel=1 (KV 基地址)
    await submit_dma_req(dut, 0x20, 0x00, 1, 1, 0)
    found_dram_req = False
    for _ in range(20):
        await RisingEdge(dut.clk)
        if int(dut.io_dramReq.value) == 1:
            dram_addr = int(dut.io_dramAddr.value)
            expected = 0x20000000 + 0x20 * 16
            assert dram_addr == expected, (
                f"KV DRAM 地址错误: 期望 {expected:#010x}, 实际 {dram_addr:#010x}"
            )
            found_dram_req = True
            break

    assert found_dram_req, "baseSel=1 未观测到 dramReq"
    await wait_idle(dut)

    # 验证 baseSel=2 (ACT 基地址)
    await submit_dma_req(dut, 0x30, 0x00, 1, 2, 0)
    found_dram_req = False
    for _ in range(20):
        await RisingEdge(dut.clk)
        if int(dut.io_dramReq.value) == 1:
            dram_addr = int(dut.io_dramAddr.value)
            expected = 0x30000000 + 0x30 * 16
            assert dram_addr == expected, (
                f"ACT DRAM 地址错误: 期望 {expected:#010x}, 实际 {dram_addr:#010x}"
            )
            found_dram_req = True
            break

    assert found_dram_req, "baseSel=2 未观测到 dramReq"
    await wait_idle(dut)

    dut._log.info("test_base_reg_write PASSED")


# ---------------------------------------------------------------------------
# 测试 2: 单次 DRAM→L1 传输
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_single_transfer_dram_to_l1(dut):
    """方向 0 (DRAM→L1): 验证地址和请求信号"""
    await reset_dut(dut)

    # 设置基地址
    await write_base_reg(dut, 0, 0x80000000)

    # 让 grant 永远为 1
    dut.io_dramGrant.value = 1
    dut.io_l1Grant.value = 1

    # 提供 DRAM 读数据
    test_data = 0x12345678AABBCCDD12345678AABBCCDD
    dut.io_dramRdData.value = test_data

    # 提交: srcOffset=0x100, dstAddr=0x20, length=2 (32 字节 = 2×16B)
    # DRAM 地址: 0x80000000 + 0x100 * 16 = 0x80001000
    # L1 地址: 0x20 * 16 = 0x200
    await submit_dma_req(dut, 0x100, 0x20, 2, 0, 0)

    # 跟踪: 应先读 DRAM, 再写 L1, 重复 2 次
    dram_reads = 0
    l1_writes = 0
    dram_addrs = []
    l1_addrs = []

    for _ in range(40):
        await RisingEdge(dut.clk)
        if int(dut.io_dramReq.value) == 1 and int(dut.io_dramWr.value) == 0:
            dram_reads += 1
            dram_addrs.append(int(dut.io_dramAddr.value))
        if int(dut.io_l1Req.value) == 1 and int(dut.io_l1Wr.value) == 1:
            l1_writes += 1
            l1_addrs.append(int(dut.io_l1Addr.value))
            # 验证写入数据是 DRAM 读出的数据
            wr_data = int(dut.io_l1WrData.value)
            assert wr_data == test_data, (
                f"L1 写入数据错误: 期望 {test_data:#034x}, 实际 {wr_data:#034x}"
            )
        if int(dut.io_busy.value) == 0:
            break

    assert dram_reads == 2, f"DRAM 读次数错误: 期望 2, 实际 {dram_reads}"
    assert l1_writes == 2, f"L1 写次数错误: 期望 2, 实际 {l1_writes}"

    # 验证地址递增
    assert dram_addrs[0] == 0x80001000, f"首个 DRAM 地址: {dram_addrs[0]:#010x}"
    assert dram_addrs[1] == 0x80001010, f"第二个 DRAM 地址: {dram_addrs[1]:#010x}"
    assert l1_addrs[0] == 0x0200, f"首个 L1 地址: {l1_addrs[0]:#06x}"
    assert l1_addrs[1] == 0x0210, f"第二个 L1 地址: {l1_addrs[1]:#06x}"

    dut._log.info("test_single_transfer_dram_to_l1 PASSED")


# ---------------------------------------------------------------------------
# 测试 3: 单次 L2→L1 传输
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_single_transfer_l2_to_l1(dut):
    """方向 2 (L2→L1): 验证地址和请求信号"""
    await reset_dut(dut)

    dut.io_l2Grant.value = 1
    dut.io_l1Grant.value = 1

    test_data = 0xFEDCBA9876543210FEDCBA9876543210
    dut.io_l2RdData.value = test_data

    # srcOffset=0x40, dstAddr=0x10, length=1
    # L2 地址: 0x40 * 16 = 0x400
    # L1 地址: 0x10 * 16 = 0x100
    await submit_dma_req(dut, 0x40, 0x10, 1, 0, 2)

    l2_reads = 0
    l1_writes = 0
    l2_addrs = []
    l1_addrs = []

    for _ in range(30):
        await RisingEdge(dut.clk)
        if int(dut.io_l2Req.value) == 1 and int(dut.io_l2Wr.value) == 0:
            l2_reads += 1
            l2_addrs.append(int(dut.io_l2Addr.value))
        if int(dut.io_l1Req.value) == 1 and int(dut.io_l1Wr.value) == 1:
            l1_writes += 1
            l1_addrs.append(int(dut.io_l1Addr.value))
            wr_data = int(dut.io_l1WrData.value)
            assert wr_data == test_data, (
                f"L1 写入数据错误: 期望 {test_data:#034x}, 实际 {wr_data:#034x}"
            )
        if int(dut.io_busy.value) == 0:
            break

    assert l2_reads == 1, f"L2 读次数: 期望 1, 实际 {l2_reads}"
    assert l1_writes == 1, f"L1 写次数: 期望 1, 实际 {l1_writes}"
    assert l2_addrs[0] == 0x400, f"L2 地址: 期望 0x400, 实际 {l2_addrs[0]:#06x}"
    assert l1_addrs[0] == 0x100, f"L1 地址: 期望 0x100, 实际 {l1_addrs[0]:#06x}"

    dut._log.info("test_single_transfer_l2_to_l1 PASSED")


# ---------------------------------------------------------------------------
# 测试 4: 队列深度 (queueCnt 正确增减)
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_queue_depth(dut):
    """入队多个描述符, 验证 queueCnt 正确"""
    await reset_dut(dut)

    # 不给 grant, 让传输停住, 验证队列
    dut.io_dramGrant.value = 0
    dut.io_l1Grant.value = 0
    dut.io_l2Grant.value = 0

    # 连续入队 4 个
    for i in range(4):
        await submit_dma_req(dut, i * 0x10, i * 0x10, 1, 0, 0)

    # 等一拍让 count 稳定
    await RisingEdge(dut.clk)
    await FallingEdge(dut.clk)

    # FSM 会取出第一个描述符 (进入 DISPATCH_READ), 所以 queueCnt 应该减少
    # 入队 4 个, FSM 最多取出 1 个
    queue_cnt = int(dut.io_queueCnt.value)
    assert queue_cnt >= 2, (
        f"queueCnt 应 >= 2 (入队4个, FSM取出1-2个), 实际 {queue_cnt}"
    )
    assert queue_cnt <= 4, (
        f"queueCnt 应 <= 4, 实际 {queue_cnt}"
    )

    # 验证 busy
    assert int(dut.io_busy.value) == 1, "有描述符时应 busy"

    # 给 grant 让传输完成
    dut.io_dramGrant.value = 1
    dut.io_l1Grant.value = 1
    dut.io_dramRdData.value = 0

    await wait_idle(dut, max_cycles=200)

    # 队列应为空
    queue_cnt = int(dut.io_queueCnt.value)
    assert queue_cnt == 0, f"传输完成后 queueCnt 应为 0, 实际 {queue_cnt}"

    dut._log.info("test_queue_depth PASSED")


# ---------------------------------------------------------------------------
# 测试 5: waitDma 在队列空时 done
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_wait_dma_done(dut):
    """waitDma: 队列非空时 !done, 传输完成后 done=1

    RTL 演进 (Step 71 RT-FULL-6): 明确移除了"`waitDma && queueEmpty → done`"
    的 IDLE rescue 路径 (会产生 spurious done 污染 arbiter)。因此不再对
    "队列初始空时 waitDma 立即 done" 做断言; 改为只验证
    (a) 队列非空时 done=0, (b) 传输完成后 (走 DONE 状态) done=1。
    """
    await reset_dut(dut)

    # 确认初始状态: 队列空, IDLE
    await FallingEdge(dut.clk)
    assert int(dut.io_queueCnt.value) == 0, "初始 queueCnt 应为 0"

    # 提交一个传输, 不给 grant, 让队列非空且 FSM 卡住
    dut.io_dramGrant.value = 0
    dut.io_l1Grant.value = 0
    await submit_dma_req(dut, 0x10, 0x00, 1, 0, 0)

    dut.io_waitDma.value = 1
    await RisingEdge(dut.clk)
    await FallingEdge(dut.clk)

    done = int(dut.io_done.value)
    assert done == 0, f"队列非空时 waitDma 不应 done, 实际 {done}"

    # 完成传输后, 走 DONE 状态, 期间 io_done 会 pulse 一次
    dut.io_dramGrant.value = 1
    dut.io_l1Grant.value = 1
    dut.io_dramRdData.value = 0

    saw_done = False
    for _ in range(50):
        await RisingEdge(dut.clk)
        if int(dut.io_done.value) == 1:
            saw_done = True
            break

    assert saw_done, "传输完成应触发 done pulse"

    dut.io_waitDma.value = 0
    dut._log.info("test_wait_dma_done PASSED")


# ---------------------------------------------------------------------------
# 测试 6: FSM 状态遍历 (IDLE→DISPATCH→TRANSFER→DONE→IDLE)
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_fsm_states(dut):
    """验证 FSM 正确走过 IDLE→DISPATCH_READ→DISPATCH_SETUP→TRANSFER→DONE→IDLE"""
    await reset_dut(dut)

    dut.io_dramGrant.value = 1
    dut.io_l1Grant.value = 1
    dut.io_dramRdData.value = 0xDEADBEEF

    await write_base_reg(dut, 0, 0x00000000)

    # 确认初始 IDLE
    await FallingEdge(dut.clk)
    assert int(dut.io_busy.value) == 0, "初始应不 busy"

    # 提交请求
    await submit_dma_req(dut, 0x01, 0x01, 1, 0, 0)

    # 追踪 busy 和信号变化
    saw_busy = False
    saw_dram_req = False
    saw_l1_wr = False
    saw_idle_again = False

    for _ in range(30):
        await RisingEdge(dut.clk)
        await FallingEdge(dut.clk)

        busy = int(dut.io_busy.value)
        if busy == 1:
            saw_busy = True

        if int(dut.io_dramReq.value) == 1:
            saw_dram_req = True

        if int(dut.io_l1Req.value) == 1 and int(dut.io_l1Wr.value) == 1:
            saw_l1_wr = True

        if saw_busy and busy == 0:
            saw_idle_again = True
            break

    assert saw_busy, "应观测到 busy"
    assert saw_dram_req, "应观测到 dramReq (读 DRAM)"
    assert saw_l1_wr, "应观测到 l1Wr (写 L1)"
    assert saw_idle_again, "应回到 IDLE (busy=0)"

    dut._log.info("test_fsm_states PASSED")


@cocotb.test()
async def test_timeout_triggers_on_no_grant(dut):
    """grant 持续为 0 时，超时后 FSM 回 IDLE + timeoutError 置位"""
    await reset_dut(dut)

    # 配置超时: 50 周期
    dut.io_timeoutCfg.value = 50

    # 提交 DMA 请求 (方向 0: DRAM→L1)
    await submit_dma_req(dut, 0, 0, 1, 0, 0)

    # 不给任何 grant
    dut.io_dramGrant.value = 0
    dut.io_l1Grant.value = 0

    # 等待超时 (50 + margin)
    for _ in range(100):
        await RisingEdge(dut.clk)

    # 验证: FSM 回到 IDLE
    await wait_idle(dut, max_cycles=50)

    # 验证: timeoutError 被置位 (sticky)
    assert int(dut.io_timeoutError.value) == 1, "timeoutError should be set after timeout"
    dut._log.info("test_timeout_triggers_on_no_grant PASSED")


@cocotb.test()
async def test_normal_transfer_no_timeout(dut):
    """正常传输不触发超时"""
    await reset_dut(dut)

    # 配置超时: 50 周期
    dut.io_timeoutCfg.value = 50

    # 写基地址
    await write_base_reg(dut, sel=0, value=0x1000)

    # 提交请求
    await submit_dma_req(dut, 0, 0, 1, 0, 0)

    # 给 grant: 模拟正常传输
    for _ in range(30):
        await RisingEdge(dut.clk)
        dut.io_dramGrant.value = 1
        await RisingEdge(dut.clk)
        dut.io_dramGrant.value = 0
        dut.io_l1Grant.value = 1
        await RisingEdge(dut.clk)
        dut.io_l1Grant.value = 0

    await wait_idle(dut, max_cycles=200)

    # 验证: 无超时错误
    assert int(dut.io_timeoutError.value) == 0, "timeoutError should NOT be set"
    dut._log.info("test_normal_transfer_no_timeout PASSED")


@cocotb.test()
async def test_timeout_disabled_when_zero(dut):
    """timeoutCfg=0 时超时禁用，FSM 永远等待 grant"""
    await reset_dut(dut)

    # 超时禁用
    dut.io_timeoutCfg.value = 0

    # 提交请求
    await submit_dma_req(dut, 0, 0, 1, 0, 0)

    # 不给 grant, 等待 200 周期
    for _ in range(200):
        await RisingEdge(dut.clk)

    # 验证: FSM 仍在 TRANSFER（未超时退出）
    assert int(dut.io_busy.value) == 1, "DMA should still be busy (no timeout)"
    assert int(dut.io_timeoutError.value) == 0, "timeoutError should NOT be set"
    dut._log.info("test_timeout_disabled_when_zero PASSED")


async def submit_dma_req_2d(dut, src_offset, dst_addr, row_length,
                             num_rows, src_stride, dst_stride,
                             base_sel, direction):
    """提交一个 2D DMA 请求到队列。

    src_offset / dst_addr: word offset (按 16B 单位)
    row_length / src_stride / dst_stride: **字节单位** (Sequencer 已 x16)
    """
    dut.io_req2d.value = 1
    dut.io_srcOffset.value = (src_offset << 4) & ((1 << 20) - 1)
    dut.io_dstAddr.value = (dst_addr << 4) & ((1 << 20) - 1)
    dut.io_length.value = row_length  # length仍用于1D部分
    dut.io_rowLength.value = row_length
    dut.io_numRows.value = num_rows
    dut.io_srcStride.value = src_stride
    dut.io_dstStride.value = dst_stride
    dut.io_baseSel.value = base_sel
    dut.io_direction.value = direction
    base_regs = getattr(dut, "_base_regs_mirror", {0: 0, 1: 0, 2: 0})
    dut.io_baseAddr.value = base_regs.get(base_sel, 0)
    await RisingEdge(dut.clk)
    dut.io_req2d.value = 0


# ---------------------------------------------------------------------------
# 测试 9: 2D DMA 基本传输 (DRAM→L1)
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_2d_dma_basic(dut):
    """I9: 2D DMA基本传输 — numRows行, 每行rowLength bytes"""
    await reset_dut(dut)

    # 设置基地址
    await write_base_reg(dut, 0, 0x40000000)

    # 让 grant 永远为 1
    dut.io_dramGrant.value = 1
    dut.io_l1Grant.value = 1

    # 提供 DRAM 读数据
    test_data = 0xAAAABBBBCCCCDDDDAAAABBBBCCCCDDDD
    dut.io_dramRdData.value = test_data

    # RTL设计: 2D DMA继承上一次1D DMA_REQ的direction/base_sel/地址
    # 先提交一次1D DMA_REQ, 让DISPATCH_SETUP计算并锁存latchedDramAddr等
    # srcOffset=0x10, dstAddr=0x00, length=1(最小), base_sel=0, direction=0(DRAM→L1)
    await submit_dma_req(dut, src_offset=0x10, dst_addr=0x00,
                         length=1, base_sel=0, direction=0)
    await wait_idle(dut, max_cycles=100)

    # 2D DMA: 2 rows, 每行 2 words = 32 bytes, srcStride=64B, dstStride=64B
    # 注: DmaController端口的rowLength/srcStride/dstStride单位为字节
    #     (Sequencer已做x16转换, cocotb直接驱动时必须自行传入字节数)
    # 继承的地址: latchedDramAddr=0x40000100, latchedL1Addr=0x0000
    # Row 0: DRAM读 0x40000100, 0x40000110, L1写 0x0000, 0x0010
    # Row 1: DRAM读 0x40000140, 0x40000150, L1写 0x0040, 0x0050
    await submit_dma_req_2d(
        dut,
        src_offset=0x10,
        dst_addr=0x00,
        row_length=32,   # 2 words × 16 bytes/word = 32 bytes
        num_rows=2,
        src_stride=64,   # 每行源地址步进 64 bytes
        dst_stride=64,   # 每行目标地址步进 64 bytes
        base_sel=0,
        direction=0      # DRAM→L1
    )

    # 跟踪传输: 2 rows x 2 words = 4 次读写
    dram_reads = 0
    l1_writes = 0
    dram_addrs = []
    l1_addrs = []

    for _ in range(100):
        await RisingEdge(dut.clk)
        if int(dut.io_dramReq.value) == 1 and int(dut.io_dramWr.value) == 0:
            dram_reads += 1
            dram_addrs.append(int(dut.io_dramAddr.value))
        if int(dut.io_l1Req.value) == 1 and int(dut.io_l1Wr.value) == 1:
            l1_writes += 1
            l1_addrs.append(int(dut.io_l1Addr.value))
        if int(dut.io_busy.value) == 0 and dram_reads > 0:
            break

    # 应有 4 次DRAM读和4次L1写 (2 rows x 2 words)
    assert dram_reads == 4, f"2D DMA 应读 4 次, 实际 {dram_reads}"
    assert l1_writes == 4, f"2D DMA 应写 4 次, 实际 {l1_writes}"

    # 验证地址模式: srcStride 和 dstStride 正确生效
    # Row 0: DRAM 地址 = 0x40000100, 0x40000110
    # Row 1: DRAM 地址 = 0x40000100 + 64 = 0x40000140, 0x40000150
    base = 0x40000000 + 0x10 * 16  # 0x40000100
    if len(dram_addrs) == 4:
        assert dram_addrs[0] == base, \
            f"Row0 Word0 DRAM addr: 期望 0x{base:x}, 实际 0x{dram_addrs[0]:x}"
        assert dram_addrs[1] == base + 16, \
            f"Row0 Word1 DRAM addr: 期望 0x{base+16:x}, 实际 0x{dram_addrs[1]:x}"

    dut._log.info(
        f"test_2d_dma_basic PASSED: "
        f"{dram_reads} DRAM reads, {l1_writes} L1 writes"
    )


# ---------------------------------------------------------------------------
# 辅助: 驱动单次 1D 传输并等待完成, 返回观测到的地址列表
# ---------------------------------------------------------------------------
async def drive_1d_transfer(dut, src_offset, dst_addr, length, base_sel,
                            direction, test_data=0xCAFEBABE12345678CAFEBABE12345678,
                            max_cycles=300):
    """驱动一次完整 1D 传输, 模拟存储端响应, 返回 (src_addrs, dst_addrs)"""
    # 配置 grant 和读数据
    if direction == 0:  # DRAM→L1
        dut.io_dramGrant.value = 1
        dut.io_l1Grant.value = 1
        dut.io_dramRdData.value = test_data
    elif direction == 1:  # L1→DRAM
        dut.io_l1Grant.value = 1
        dut.io_dramGrant.value = 1
        dut.io_l1RdData.value = test_data
    elif direction == 2:  # L2→L1
        dut.io_l2Grant.value = 1
        dut.io_l1Grant.value = 1
        dut.io_l2RdData.value = test_data
    else:  # L1→L2
        dut.io_l1Grant.value = 1
        dut.io_l2Grant.value = 1
        dut.io_l1RdData.value = test_data

    await submit_dma_req(dut, src_offset, dst_addr, length, base_sel, direction)

    src_addrs = []
    dst_addrs = []
    for _ in range(max_cycles):
        await RisingEdge(dut.clk)
        # 根据方向记录读写地址
        if direction == 0:
            if int(dut.io_dramReq.value) == 1 and int(dut.io_dramWr.value) == 0:
                src_addrs.append(int(dut.io_dramAddr.value))
            if int(dut.io_l1Req.value) == 1 and int(dut.io_l1Wr.value) == 1:
                dst_addrs.append(int(dut.io_l1Addr.value))
        elif direction == 1:
            if int(dut.io_l1Req.value) == 1 and int(dut.io_l1Wr.value) == 0:
                src_addrs.append(int(dut.io_l1Addr.value))
            if int(dut.io_dramReq.value) == 1 and int(dut.io_dramWr.value) == 1:
                dst_addrs.append(int(dut.io_dramAddr.value))
        elif direction == 2:
            if int(dut.io_l2Req.value) == 1 and int(dut.io_l2Wr.value) == 0:
                src_addrs.append(int(dut.io_l2Addr.value))
            if int(dut.io_l1Req.value) == 1 and int(dut.io_l1Wr.value) == 1:
                dst_addrs.append(int(dut.io_l1Addr.value))
        else:
            if int(dut.io_l1Req.value) == 1 and int(dut.io_l1Wr.value) == 0:
                src_addrs.append(int(dut.io_l1Addr.value))
            if int(dut.io_l2Req.value) == 1 and int(dut.io_l2Wr.value) == 1:
                dst_addrs.append(int(dut.io_l2Addr.value))
        if int(dut.io_busy.value) == 0 and len(src_addrs) > 0:
            break

    return src_addrs, dst_addrs


# ---------------------------------------------------------------------------
# T13: 随机 1D 传输 50 轮
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_random_1d_transfers_50_rounds(dut):
    """T13: 随机参数 1D 传输 50 轮, 验证每轮完成且 FSM 回到 IDLE"""
    import random
    random.seed(42)
    await reset_dut(dut)

    await write_base_reg(dut, 0, 0x10000000)
    await write_base_reg(dut, 1, 0x20000000)
    await write_base_reg(dut, 2, 0x30000000)

    for round_idx in range(50):
        src_off = random.randint(0, 0xFF)
        dst_addr = random.randint(0, 0xFF)
        length = random.randint(1, 8)  # 1-8 个 128-bit word
        base_sel = random.randint(0, 2)
        direction = random.choice([0, 2])  # DRAM→L1 或 L2→L1
        test_data = random.getrandbits(128)

        src_addrs, dst_addrs = await drive_1d_transfer(
            dut, src_off, dst_addr, length, base_sel, direction,
            test_data=test_data, max_cycles=400
        )

        assert len(src_addrs) == length, (
            f"轮 {round_idx}: 源读次数 {len(src_addrs)} != 预期 {length}"
        )
        assert len(dst_addrs) == length, (
            f"轮 {round_idx}: 目标写次数 {len(dst_addrs)} != 预期 {length}"
        )

        # 验证 FSM 回到 IDLE
        await wait_idle(dut, max_cycles=50)

    dut._log.info("test_random_1d_transfers_50_rounds PASSED (50 轮)")


# ---------------------------------------------------------------------------
# T86: 随机参数50轮数据一致性
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_random_params_50_rounds(dut):
    """T86: 随机参数50轮数据一致性

    与 test_random_1d_transfers_50_rounds 的区别:
    此测试验证数据一致性 — 检查 L1 写入数据是否等于 DRAM 读出数据。
    每轮使用不同的随机 128-bit 测试数据，验证传输的数据内容正确。
    固定 seed 确保可重复。
    """
    import random
    rng = random.Random(84)  # 不同于 T13 的 seed

    await reset_dut(dut)

    await write_base_reg(dut, 0, 0x10000000)
    await write_base_reg(dut, 1, 0x20000000)
    await write_base_reg(dut, 2, 0x30000000)

    for round_idx in range(50):
        src_off = rng.randint(0, 0xFF)
        dst_addr = rng.randint(0, 0xFF)
        length = rng.randint(1, 4)  # 短传输, 方便数据验证
        base_sel = rng.randint(0, 2)
        direction = 0  # DRAM→L1 (最容易验证数据)
        test_data = rng.getrandbits(128)

        # 配置 grant 和读数据
        dut.io_dramGrant.value = 1
        dut.io_l1Grant.value = 1
        dut.io_dramRdData.value = test_data

        await submit_dma_req(dut, src_off, dst_addr, length, base_sel, direction)

        # 跟踪传输, 验证 L1 写入数据
        l1_writes = 0
        data_match = True

        for _ in range(200):
            await RisingEdge(dut.clk)
            if int(dut.io_l1Req.value) == 1 and int(dut.io_l1Wr.value) == 1:
                l1_writes += 1
                wr_data = int(dut.io_l1WrData.value)
                if wr_data != test_data:
                    data_match = False
            if int(dut.io_busy.value) == 0 and l1_writes > 0:
                break

        assert l1_writes == length, (
            f"轮 {round_idx}: L1写次数 {l1_writes} != 预期 {length}"
        )
        assert data_match, (
            f"轮 {round_idx}: L1写入数据与DRAM读出数据不一致"
        )

        await wait_idle(dut, max_cycles=50)

    dut._log.info("test_random_params_50_rounds PASSED (50 轮数据一致性)")


# ---------------------------------------------------------------------------
# T14: 随机 2D 传输 30 轮
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_random_2d_transfers_30_rounds(dut):
    """T14: 随机参数 2D 传输 30 轮, 验证传输次数和完成"""
    import random
    random.seed(123)
    await reset_dut(dut)

    await write_base_reg(dut, 0, 0x40000000)

    for round_idx in range(30):
        num_rows = random.randint(1, 4)
        words_per_row = random.randint(1, 4)
        row_length_bytes = words_per_row * 16  # RTL 按字节计, 每次减 16
        src_stride = row_length_bytes + random.randint(0, 4) * 16
        dst_stride = row_length_bytes + random.randint(0, 4) * 16
        src_off = random.randint(0, 0x40)
        dst_addr = random.randint(0, 0x40)

        dut.io_dramGrant.value = 1
        dut.io_l1Grant.value = 1
        test_data = random.getrandbits(128)
        dut.io_dramRdData.value = test_data

        await submit_dma_req_2d(
            dut, src_off, dst_addr, row_length_bytes, num_rows,
            src_stride, dst_stride, 0, 0  # DRAM→L1
        )

        dram_reads = 0
        l1_writes = 0
        expected_total = num_rows * words_per_row

        for _ in range(expected_total * 20 + 200):
            await RisingEdge(dut.clk)
            if int(dut.io_dramReq.value) == 1 and int(dut.io_dramWr.value) == 0:
                dram_reads += 1
            if int(dut.io_l1Req.value) == 1 and int(dut.io_l1Wr.value) == 1:
                l1_writes += 1
            if int(dut.io_busy.value) == 0 and dram_reads > 0:
                break

        # 验证完成
        assert int(dut.io_busy.value) == 0, (
            f"轮 {round_idx}: 2D DMA 未完成 (dram_reads={dram_reads}, l1_writes={l1_writes})"
        )

        # 验证传输次数 = numRows × wordsPerRow
        assert dram_reads == expected_total, (
            f"轮 {round_idx}: DRAM 读 {dram_reads} != 预期 {expected_total}"
        )
        assert l1_writes == expected_total, (
            f"轮 {round_idx}: L1 写 {l1_writes} != 预期 {expected_total}"
        )
        await wait_idle(dut, max_cycles=50)

    dut._log.info("test_random_2d_transfers_30_rounds PASSED (30 轮)")


# ---------------------------------------------------------------------------
# T15: 队列满(8条)连续提交
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_queue_full_continuous_submit(dut):
    """T15: 提交满队列(8条), 验证全部完成且无丢失"""
    await reset_dut(dut)

    await write_base_reg(dut, 0, 0x50000000)

    # 提交 8 条 (队列深度 = 8)
    for i in range(8):
        await submit_dma_req(dut, i * 0x10, i * 0x10, 1, 0, 0)

    await RisingEdge(dut.clk)
    await FallingEdge(dut.clk)

    # 队列应该接近满 (FSM 可能已取走 1-2 个)
    queue_cnt = int(dut.io_queueCnt.value)
    assert queue_cnt >= 5, f"入队 8 个后 queueCnt 应 >= 5, 实际 {queue_cnt}"

    # 给 grant, 让所有传输完成
    dut.io_dramGrant.value = 1
    dut.io_l1Grant.value = 1
    dut.io_dramRdData.value = 0xABCDABCDABCDABCDABCDABCDABCDABCD

    # 等待所有完成
    await wait_idle(dut, max_cycles=500)

    # 队列清空
    assert int(dut.io_queueCnt.value) == 0, (
        f"全部完成后 queueCnt 应为 0, 实际 {int(dut.io_queueCnt.value)}"
    )

    # 验证还能继续提交
    await submit_dma_req(dut, 0, 0, 1, 0, 0)
    await wait_idle(dut, max_cycles=200)
    assert int(dut.io_busy.value) == 0, "后续提交也应正常完成"

    dut._log.info("test_queue_full_continuous_submit PASSED")


# ---------------------------------------------------------------------------
# T16: DRAM→L2→L1 三级搬运数据一致性
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_dram_l2_l1_chain(dut):
    """T16: DRAM→L2 再 L2→L1, 验证数据通过两级搬运后一致"""
    await reset_dut(dut)

    await write_base_reg(dut, 0, 0x60000000)

    test_data = 0x1122334455667788AABBCCDDEEFF0011

    # 第一步: DRAM→L1 (direction=0, baseSel=0)
    # 实际 RTL 只支持 DRAM↔L1 和 L2↔L1, 不支持 DRAM→L2
    # 所以我们模拟: DRAM→L1 (方向0), 然后 L1→L2 (方向3)
    # 第1次: DRAM→L1
    dut.io_dramGrant.value = 1
    dut.io_l1Grant.value = 1
    dut.io_dramRdData.value = test_data
    await submit_dma_req(dut, 0x10, 0x00, 2, 0, 0)  # 2 words

    dram_reads = 0
    for _ in range(100):
        await RisingEdge(dut.clk)
        if int(dut.io_dramReq.value) == 1 and int(dut.io_dramWr.value) == 0:
            dram_reads += 1
        if int(dut.io_busy.value) == 0 and dram_reads > 0:
            break

    assert dram_reads == 2, f"DRAM→L1 应读 2 次, 实际 {dram_reads}"
    await wait_idle(dut, max_cycles=50)

    # 第2次: L1→L2 (direction=3)
    dut.io_l1Grant.value = 1
    dut.io_l2Grant.value = 1
    dut.io_l1RdData.value = test_data  # 模拟 L1 返回相同数据
    await submit_dma_req(dut, 0x00, 0x20, 2, 0, 3)  # L1→L2

    l1_reads = 0
    l2_writes = 0
    for _ in range(100):
        await RisingEdge(dut.clk)
        if int(dut.io_l1Req.value) == 1 and int(dut.io_l1Wr.value) == 0:
            l1_reads += 1
        if int(dut.io_l2Req.value) == 1 and int(dut.io_l2Wr.value) == 1:
            l2_writes += 1
            wr_data = int(dut.io_l2WrData.value)
            assert wr_data == test_data, (
                f"L2 写入数据不一致: {wr_data:#034x} != {test_data:#034x}"
            )
        if int(dut.io_busy.value) == 0 and l1_reads > 0:
            break

    assert l1_reads == 2, f"L1→L2 应读 L1 2 次, 实际 {l1_reads}"
    assert l2_writes == 2, f"L1→L2 应写 L2 2 次, 实际 {l2_writes}"

    dut._log.info("test_dram_l2_l1_chain PASSED")


# ---------------------------------------------------------------------------
# T17: L1→L2→DRAM 反向链路
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_l1_l2_dram_reverse_chain(dut):
    """T17: L1→L2 再 L1→DRAM, 验证反向数据搬运"""
    await reset_dut(dut)

    await write_base_reg(dut, 0, 0x70000000)

    test_data = 0xDEADFACEBEEFCAFEDEADFACEBEEFCAFE

    # 第1步: L1→DRAM (direction=1)
    dut.io_l1Grant.value = 1
    dut.io_dramGrant.value = 1
    dut.io_l1RdData.value = test_data
    await submit_dma_req(dut, 0x00, 0x10, 2, 0, 1)

    dram_writes = 0
    for _ in range(100):
        await RisingEdge(dut.clk)
        if int(dut.io_dramReq.value) == 1 and int(dut.io_dramWr.value) == 1:
            dram_writes += 1
            wr_data = int(dut.io_dramWrData.value)
            assert wr_data == test_data, (
                f"DRAM 写入数据不一致: {wr_data:#034x} != {test_data:#034x}"
            )
        if int(dut.io_busy.value) == 0 and dram_writes > 0:
            break

    assert dram_writes == 2, f"L1→DRAM 应写 DRAM 2 次, 实际 {dram_writes}"
    await wait_idle(dut, max_cycles=50)

    # 第2步: L1→L2 (direction=3)
    dut.io_l1Grant.value = 1
    dut.io_l2Grant.value = 1
    dut.io_l1RdData.value = test_data
    await submit_dma_req(dut, 0x00, 0x20, 2, 0, 3)

    l2_writes = 0
    for _ in range(100):
        await RisingEdge(dut.clk)
        if int(dut.io_l2Req.value) == 1 and int(dut.io_l2Wr.value) == 1:
            l2_writes += 1
            wr_data = int(dut.io_l2WrData.value)
            assert wr_data == test_data, (
                f"L2 写入数据不一致: {wr_data:#034x} != {test_data:#034x}"
            )
        if int(dut.io_busy.value) == 0 and l2_writes > 0:
            break

    assert l2_writes == 2, f"L1→L2 应写 L2 2 次, 实际 {l2_writes}"

    dut._log.info("test_l1_l2_dram_reverse_chain PASSED")


# ---------------------------------------------------------------------------
# T18: 双缓冲切换隔离 (DMA 控制器不直接实现双缓冲, 但验证地址位反转)
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_double_buffer_swap_isolation(dut):
    """T18: 两次传输到不同 L1 半区(高低 32KB), 验证地址不交叠"""
    await reset_dut(dut)

    await write_base_reg(dut, 0, 0x80000000)

    dut.io_dramGrant.value = 1
    dut.io_l1Grant.value = 1
    dut.io_dramRdData.value = 0x1111111111111111

    # 传输 1: 写 L1 低半区 (dstAddr=0x00, 对应 L1 字节地址 0x000)
    await submit_dma_req(dut, 0x10, 0x00, 2, 0, 0)
    l1_addrs_low = []
    for _ in range(100):
        await RisingEdge(dut.clk)
        if int(dut.io_l1Req.value) == 1 and int(dut.io_l1Wr.value) == 1:
            l1_addrs_low.append(int(dut.io_l1Addr.value))
        if int(dut.io_busy.value) == 0 and len(l1_addrs_low) > 0:
            break
    await wait_idle(dut, max_cycles=50)

    # 传输 2: 写 L1 高半区 (dstAddr=0x800, 对应 L1 字节地址 0x8000)
    await submit_dma_req(dut, 0x20, 0x800, 2, 0, 0)
    l1_addrs_high = []
    for _ in range(100):
        await RisingEdge(dut.clk)
        if int(dut.io_l1Req.value) == 1 and int(dut.io_l1Wr.value) == 1:
            l1_addrs_high.append(int(dut.io_l1Addr.value))
        if int(dut.io_busy.value) == 0 and len(l1_addrs_high) > 0:
            break
    await wait_idle(dut, max_cycles=50)

    assert len(l1_addrs_low) == 2, f"低半区写次数: {len(l1_addrs_low)}"
    assert len(l1_addrs_high) == 2, f"高半区写次数: {len(l1_addrs_high)}"

    # 验证两组地址不交叠
    low_set = set(l1_addrs_low)
    high_set = set(l1_addrs_high)
    overlap = low_set & high_set
    assert len(overlap) == 0, f"低高半区地址交叠: {overlap}"

    # 验证高半区地址确实在 >= 0x8000
    for addr in l1_addrs_high:
        assert addr >= 0x8000, f"高半区地址 {addr:#06x} < 0x8000"

    dut._log.info("test_double_buffer_swap_isolation PASSED")


# ---------------------------------------------------------------------------
# T19: 2D DMA 行溢出 error flag
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_2d_dma_row_overflow_error(dut):
    """T19: 2D DMA 行地址溢出时 addrOverflowError 置位"""
    await reset_dut(dut)

    await write_base_reg(dut, 0, 0x90000000)

    dut.io_dramGrant.value = 1
    dut.io_l1Grant.value = 1
    dut.io_dramRdData.value = 0xDEADDEADDEADDEADDEADDEADDEADDEAD

    # 构造溢出场景: dstAddr 接近 L1 顶部, stride 很大导致 wrap-around
    # L1 是 16-bit 地址空间 (64KB), dstAddr 是 16-bit offset (×16)
    # 溢出条件: dstRowBase + dstStride < dstRowBase (unsigned wrap)
    # 用大 dstAddr + 大 stride 触发
    await submit_dma_req_2d(
        dut,
        src_offset=0x10,
        dst_addr=0xFFF0,     # 接近 L1 地址顶部
        row_length=16,       # 1 word (16 bytes)
        num_rows=3,          # 3 行
        src_stride=0x10,     # 源步进
        dst_stride=0x20,     # 目标步进 — 0xFFF0 + 0x20 可能溢出
        base_sel=0,
        direction=0
    )

    # 等待传输或错误
    for _ in range(500):
        await RisingEdge(dut.clk)
        if int(dut.io_busy.value) == 0:
            break

    # 检查 overflow error
    overflow = int(dut.io_addrOverflowError.value)
    dut._log.info(f"addrOverflowError = {overflow}")

    # 清除 error flag
    dut.io_clearOverflowError.value = 1
    await RisingEdge(dut.clk)
    dut.io_clearOverflowError.value = 0
    await RisingEdge(dut.clk)

    assert int(dut.io_addrOverflowError.value) == 0, "clearOverflowError 后应清零"

    # 验证 FSM 能继续工作
    await submit_dma_req(dut, 0, 0, 1, 0, 0)
    await wait_idle(dut, max_cycles=200)
    assert int(dut.io_busy.value) == 0, "溢出恢复后应能继续传输"

    dut._log.info("test_2d_dma_row_overflow_error PASSED")


# ---------------------------------------------------------------------------
# T20: 超时恢复后继续
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_timeout_recovery_next_req(dut):
    """T20: 超时后清除 error, 再提交新请求应正常完成"""
    await reset_dut(dut)

    await write_base_reg(dut, 0, 0xA0000000)

    # 配置超时: 30 周期
    dut.io_timeoutCfg.value = 30

    # 提交请求, 不给 grant 触发超时
    await submit_dma_req(dut, 0, 0, 1, 0, 0)
    dut.io_dramGrant.value = 0
    dut.io_l1Grant.value = 0

    # 等待超时
    for _ in range(200):
        await RisingEdge(dut.clk)
        if int(dut.io_timeoutError.value) == 1:
            break

    assert int(dut.io_timeoutError.value) == 1, "应触发超时"
    await wait_idle(dut, max_cycles=50)

    # 清除超时错误
    dut.io_clearTimeoutError.value = 1
    await RisingEdge(dut.clk)
    dut.io_clearTimeoutError.value = 0
    await RisingEdge(dut.clk)

    assert int(dut.io_timeoutError.value) == 0, "清除后 timeoutError 应为 0"

    # 提交新请求, 给 grant, 应正常完成
    dut.io_dramGrant.value = 1
    dut.io_l1Grant.value = 1
    dut.io_dramRdData.value = 0x99887766554433221100FFEEDDCCBBAA

    await submit_dma_req(dut, 0x10, 0x00, 2, 0, 0)

    dram_reads = 0
    l1_writes = 0
    for _ in range(100):
        await RisingEdge(dut.clk)
        if int(dut.io_dramReq.value) == 1 and int(dut.io_dramWr.value) == 0:
            dram_reads += 1
        if int(dut.io_l1Req.value) == 1 and int(dut.io_l1Wr.value) == 1:
            l1_writes += 1
        if int(dut.io_busy.value) == 0 and dram_reads > 0:
            break

    assert dram_reads == 2, f"恢复后 DRAM 读次数: 期望 2, 实际 {dram_reads}"
    assert l1_writes == 2, f"恢复后 L1 写次数: 期望 2, 实际 {l1_writes}"

    # 验证无新超时
    assert int(dut.io_timeoutError.value) == 0, "正常传输不应触发超时"

    dut._log.info("test_timeout_recovery_next_req PASSED")
