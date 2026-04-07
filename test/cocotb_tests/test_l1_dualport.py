"""L1SramDualPort cocotb 单元测试

验证:
  1. 端口 B 独立读写
  2. 双端口并发 (A读 + B写 同 cycle)
  3. 双缓冲 (A 和 B 访问不同半区)
  4. 端口 B grant 时序 (req 后 1 拍)
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge


async def reset(dut):
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    dut.reset.value = 1
    # 初始化所有输入
    dut.io_swap.value = 0
    dut.io_macRdReq.value = 0
    dut.io_macRdAddr.value = 0
    dut.io_dmaReq.value = 0
    dut.io_dmaWr.value = 0
    dut.io_dmaAddr.value = 0
    dut.io_dmaWrData.value = 0
    dut.io_seqRdReq.value = 0
    dut.io_seqWrReq.value = 0
    dut.io_seqWrVec.value = 0
    dut.io_seqAddr.value = 0
    dut.io_seqWrData.value = 0
    dut.io_seqWrVecData.value = 0
    dut.io_dbgRdReq.value = 0
    dut.io_dbgWrReq.value = 0
    dut.io_dbgAddr.value = 0
    dut.io_dbgWrData.value = 0
    dut.io_dmaB_req.value = 0
    dut.io_dmaB_wr.value = 0
    dut.io_dmaB_addr.value = 0
    dut.io_dmaB_wrData.value = 0
    for _ in range(4):
        await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


@cocotb.test(timeout_time=1000, timeout_unit="ns")
async def test_portB_write_read(dut):
    """端口 B: 独立写入 → 读回验证"""
    await reset(dut)

    # 写入 (端口 B, DMA 侧)
    test_addr = 0x0100  # 256 bytes offset = word 16
    test_data = 0xDEADBEEF_CAFEBABE_12345678_9ABCDEF0
    dut.io_dmaB_req.value = 1
    dut.io_dmaB_wr.value = 1
    dut.io_dmaB_addr.value = test_addr
    dut.io_dmaB_wrData.value = test_data
    await RisingEdge(dut.clk)

    # grant 应该在下一拍
    dut.io_dmaB_req.value = 0
    dut.io_dmaB_wr.value = 0
    await RisingEdge(dut.clk)
    assert int(dut.io_dmaB_grant.value) == 1, "grant should be 1 one cycle after req"

    # 读回 (端口 B)
    dut.io_dmaB_req.value = 1
    dut.io_dmaB_wr.value = 0
    dut.io_dmaB_addr.value = test_addr
    await RisingEdge(dut.clk)
    dut.io_dmaB_req.value = 0
    await RisingEdge(dut.clk)  # readSync 延迟 1 拍
    readback = int(dut.io_dmaB_rdData.value)
    assert readback == test_data, f"readback mismatch: {readback:#034x} != {test_data:#034x}"
    cocotb.log.info("portB write/read PASS")


@cocotb.test(timeout_time=1000, timeout_unit="ns")
async def test_portB_grant_timing(dut):
    """端口 B: grant = RegNext(req) 验证"""
    await reset(dut)

    # grant 初始为 0
    assert int(dut.io_dmaB_grant.value) == 0

    # req=1
    dut.io_dmaB_req.value = 1
    dut.io_dmaB_wr.value = 1
    dut.io_dmaB_addr.value = 0
    dut.io_dmaB_wrData.value = 0
    await RisingEdge(dut.clk)
    # 同拍: grant 还是 0 (RegNext)
    # 下一拍: grant = 1
    await RisingEdge(dut.clk)
    assert int(dut.io_dmaB_grant.value) == 1, "grant should be 1 after 1 cycle"

    # req=0 → grant 在下一拍变 0 (RegNext)
    dut.io_dmaB_req.value = 0
    await RisingEdge(dut.clk)
    # 这拍 grant 还是 1 (RegNext of 上一拍 req=1)
    await RisingEdge(dut.clk)
    assert int(dut.io_dmaB_grant.value) == 0, "grant should be 0 two cycles after req deasserted"
    cocotb.log.info("portB grant timing PASS")


@cocotb.test(timeout_time=2000, timeout_unit="ns")
async def test_dual_port_concurrent(dut):
    """双端口并发: 端口 A (MAC 读) + 端口 B (DMA 写) 同 cycle"""
    await reset(dut)

    # 先通过端口 B 写入两个不同地址的数据
    for addr, data in [(0x0000, 0x1111_2222_3333_4444_5555_6666_7777_8888),
                       (0x0010, 0xAAAA_BBBB_CCCC_DDDD_EEEE_FFFF_0000_1111)]:
        dut.io_dmaB_req.value = 1
        dut.io_dmaB_wr.value = 1
        dut.io_dmaB_addr.value = addr
        dut.io_dmaB_wrData.value = data
        await RisingEdge(dut.clk)
    dut.io_dmaB_req.value = 0
    dut.io_dmaB_wr.value = 0
    await RisingEdge(dut.clk)

    # 现在同时: 端口 A MAC 读 addr=0x0000, 端口 B 写新数据到 addr=0x0020
    # 等到 MAC slot (slot 0)
    for _ in range(16):
        await RisingEdge(dut.clk)
        slot = int(dut.io_slotCounter.value)
        if slot == 7:  # 下一个 cycle 是 slot 0
            break

    # slot 0: MAC 读
    dut.io_macRdReq.value = 1
    dut.io_macRdAddr.value = 0x0000
    # 同时端口 B 写入
    dut.io_dmaB_req.value = 1
    dut.io_dmaB_wr.value = 1
    dut.io_dmaB_addr.value = 0x0020
    dut.io_dmaB_wrData.value = 0xFFFF_FFFF_FFFF_FFFF_FFFF_FFFF_FFFF_FFFF
    await RisingEdge(dut.clk)

    # MAC 应该 grant
    assert int(dut.io_macGrant.value) == 1, f"MAC should grant on slot 0, got slot={int(dut.io_slotCounter.value)}"
    dut.io_macRdReq.value = 0
    dut.io_dmaB_req.value = 0
    dut.io_dmaB_wr.value = 0

    await RisingEdge(dut.clk)
    # MAC 读数据 (readSync 1 拍延迟)
    mac_data = int(dut.io_macRdData.value)
    cocotb.log.info(f"concurrent: MAC read={mac_data:#034x}")

    # 验证端口 B 写入的数据
    dut.io_dmaB_req.value = 1
    dut.io_dmaB_wr.value = 0
    dut.io_dmaB_addr.value = 0x0020
    await RisingEdge(dut.clk)
    dut.io_dmaB_req.value = 0
    await RisingEdge(dut.clk)
    portb_readback = int(dut.io_dmaB_rdData.value)
    assert portb_readback == 0xFFFF_FFFF_FFFF_FFFF_FFFF_FFFF_FFFF_FFFF, \
        f"portB write during concurrent failed: {portb_readback:#034x}"

    cocotb.log.info("dual port concurrent PASS")


@cocotb.test(timeout_time=1000, timeout_unit="ns")
async def test_portB_no_slot_limit(dut):
    """端口 B: 连续多 cycle 写入 (不受时隙限制)"""
    await reset(dut)

    # 连续写 8 个 word (覆盖完整 8 时隙周期)
    for i in range(8):
        dut.io_dmaB_req.value = 1
        dut.io_dmaB_wr.value = 1
        dut.io_dmaB_addr.value = i * 16  # word i
        dut.io_dmaB_wrData.value = (i + 1) * 0x1111_1111_1111_1111_1111_1111_1111_1111
        await RisingEdge(dut.clk)

    dut.io_dmaB_req.value = 0
    dut.io_dmaB_wr.value = 0
    await RisingEdge(dut.clk)

    # 所有 8 个 grant 应该都返回 (连续 8 拍)
    # grant 延迟 1 拍, 所以第 2-9 拍应该 grant=1
    # 这里简单验证: 读回所有数据
    for i in range(8):
        dut.io_dmaB_req.value = 1
        dut.io_dmaB_wr.value = 0
        dut.io_dmaB_addr.value = i * 16
        await RisingEdge(dut.clk)
        dut.io_dmaB_req.value = 0
        await RisingEdge(dut.clk)
        readback = int(dut.io_dmaB_rdData.value)
        expected = (i + 1) * 0x1111_1111_1111_1111_1111_1111_1111_1111
        assert readback == expected, f"word {i}: {readback:#034x} != {expected:#034x}"

    cocotb.log.info("portB no slot limit PASS (8 consecutive writes)")
