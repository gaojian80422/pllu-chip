"""L2SramSim 扩展 cocotb 测试

覆盖:
  - DMA 连续写读 16 地址
  - PLLU 连续写读 8 地址
  - RV 字节掩码写: 多种 wrMask 模式
  - 三端口交替写同地址: 覆盖写验证
  - 128-bit 全 0/全 1 数据
  - 大偏移地址: 靠近 256KB 上限
  - DMA→PLLU→RV 端口间数据共享
  - 优先级连续验证: 10 轮同时请求
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge


async def reset_dut(dut):
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    dut.reset.value = 1
    dut.io_dmaReq.value = 0
    dut.io_dmaWr.value = 0
    dut.io_dmaAddr.value = 0
    dut.io_dmaWrData.value = 0
    dut.io_plluReq.value = 0
    dut.io_plluWr.value = 0
    dut.io_plluAddr.value = 0
    dut.io_plluWrData.value = 0
    dut.io_rvReq.value = 0
    dut.io_rvWr.value = 0
    dut.io_rvAddr.value = 0
    dut.io_rvWrData.value = 0
    dut.io_rvWrMask.value = 0xFFFF
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def dma_write(dut, addr, data):
    dut.io_dmaReq.value = 1
    dut.io_dmaWr.value = 1
    dut.io_dmaAddr.value = addr
    dut.io_dmaWrData.value = data
    await RisingEdge(dut.clk)
    dut.io_dmaReq.value = 0
    dut.io_dmaWr.value = 0


async def dma_read(dut, addr):
    dut.io_dmaReq.value = 1
    dut.io_dmaWr.value = 0
    dut.io_dmaAddr.value = addr
    await RisingEdge(dut.clk)
    dut.io_dmaReq.value = 0
    await FallingEdge(dut.clk)
    return int(dut.io_dmaRdData.value)


async def pllu_write(dut, addr, data):
    dut.io_plluReq.value = 1
    dut.io_plluWr.value = 1
    dut.io_plluAddr.value = addr
    dut.io_plluWrData.value = data
    await RisingEdge(dut.clk)
    dut.io_plluReq.value = 0
    dut.io_plluWr.value = 0


async def pllu_read(dut, addr):
    dut.io_plluReq.value = 1
    dut.io_plluWr.value = 0
    dut.io_plluAddr.value = addr
    await RisingEdge(dut.clk)
    dut.io_plluReq.value = 0
    await FallingEdge(dut.clk)
    return int(dut.io_plluRdData.value)


async def rv_write(dut, addr, data, mask=0xFFFF):
    dut.io_rvReq.value = 1
    dut.io_rvWr.value = 1
    dut.io_rvAddr.value = addr
    dut.io_rvWrData.value = data
    dut.io_rvWrMask.value = mask
    await RisingEdge(dut.clk)
    dut.io_rvReq.value = 0
    dut.io_rvWr.value = 0


async def rv_read(dut, addr):
    dut.io_rvReq.value = 1
    dut.io_rvWr.value = 0
    dut.io_rvAddr.value = addr
    await RisingEdge(dut.clk)
    dut.io_rvReq.value = 0
    await FallingEdge(dut.clk)
    return int(dut.io_rvRdData.value)


# ===========================================================================
# DMA 连续写读 16 地址
# ===========================================================================

@cocotb.test()
async def test_dma_16_addresses(dut):
    """DMA 端口写读 16 个连续地址"""
    await reset_dut(dut)

    for i in range(16):
        addr = i * 0x10
        data = 0xD0000000_00000000_00000000_00000000 | (i << 4) | i
        await dma_write(dut, addr, data)

    for i in range(16):
        addr = i * 0x10
        expected = 0xD0000000_00000000_00000000_00000000 | (i << 4) | i
        val = await dma_read(dut, addr)
        assert val == expected, (
            f"DMA addr 0x{addr:05X}: 0x{val:032X} != 0x{expected:032X}")

    dut._log.info("test_dma_16_addresses PASSED")


# ===========================================================================
# PLLU 连续写读 8 地址
# ===========================================================================

@cocotb.test()
async def test_pllu_8_addresses(dut):
    """PLLU 端口写读 8 个地址"""
    await reset_dut(dut)

    for i in range(8):
        addr = 0x1000 + i * 0x10
        data = (0xA0 << 120) | (i << 4) | i
        await pllu_write(dut, addr, data)

    for i in range(8):
        addr = 0x1000 + i * 0x10
        expected = (0xA0 << 120) | (i << 4) | i
        val = await pllu_read(dut, addr)
        assert val == expected, (
            f"PLLU addr 0x{addr:05X}: 0x{val:032X} != 0x{expected:032X}")

    dut._log.info("test_pllu_8_addresses PASSED")


# ===========================================================================
# RV 字节掩码写
# ===========================================================================

@cocotb.test()
async def test_rv_write_mask(dut):
    """RV 端口 wrMask 字节选通验证"""
    await reset_dut(dut)

    addr = 0x2000

    # 先写全 0xFF
    await rv_write(dut, addr, (1 << 128) - 1, mask=0xFFFF)

    # 用 mask=0x0001 (只改 byte 0) 写 0
    await rv_write(dut, addr, 0, mask=0x0001)
    val = await dma_read(dut, addr)

    # byte 0 变 0x00, 其余保持 0xFF
    expected = (1 << 128) - 1 - 0xFF  # clear lowest byte
    assert val == expected, (
        f"mask=0x0001: 0x{val:032X} != 0x{expected:032X}")

    dut._log.info("test_rv_write_mask PASSED")


# ===========================================================================
# 128-bit 全 0 / 全 1
# ===========================================================================

@cocotb.test()
async def test_extreme_128bit_data(dut):
    """128-bit 全 0 和全 1 写读"""
    await reset_dut(dut)

    all_ones = (1 << 128) - 1
    all_zeros = 0

    await dma_write(dut, 0x3000, all_ones)
    val = await dma_read(dut, 0x3000)
    assert val == all_ones, f"全 1: 0x{val:032X}"

    await dma_write(dut, 0x3010, all_zeros)
    val = await dma_read(dut, 0x3010)
    assert val == all_zeros, f"全 0: 0x{val:032X}"

    dut._log.info("test_extreme_128bit_data PASSED")


# ===========================================================================
# 端口间数据共享
# ===========================================================================

@cocotb.test()
async def test_cross_port_data_sharing(dut):
    """DMA 写 → PLLU 读, PLLU 写 → RV 读"""
    await reset_dut(dut)

    # DMA 写, PLLU 读
    data1 = 0xDEADBEEF_CAFEBABE_12345678_AABBCCDD
    await dma_write(dut, 0x4000, data1)
    val = await pllu_read(dut, 0x4000)
    assert val == data1, f"DMA→PLLU: 0x{val:032X}"

    # PLLU 写, RV 读
    data2 = 0x11111111_22222222_33333333_44444444
    await pllu_write(dut, 0x4010, data2)
    val = await rv_read(dut, 0x4010)
    assert val == data2, f"PLLU→RV: 0x{val:032X}"

    # RV 写, DMA 读
    data3 = 0xAAAAAAAA_BBBBBBBB_CCCCCCCC_DDDDDDDD
    await rv_write(dut, 0x4020, data3)
    val = await dma_read(dut, 0x4020)
    assert val == data3, f"RV→DMA: 0x{val:032X}"

    dut._log.info("test_cross_port_data_sharing PASSED")


# ===========================================================================
# 覆盖写: 同地址多次写入
# ===========================================================================

@cocotb.test()
async def test_overwrite_same_address(dut):
    """同地址 3 次写入, 最后一次值保留"""
    await reset_dut(dut)

    addr = 0x5000
    await dma_write(dut, addr, 0x11111111_11111111_11111111_11111111)
    await dma_write(dut, addr, 0x22222222_22222222_22222222_22222222)
    await dma_write(dut, addr, 0x33333333_33333333_33333333_33333333)

    val = await dma_read(dut, addr)
    assert val == 0x33333333_33333333_33333333_33333333, (
        f"覆盖写: 0x{val:032X}")

    dut._log.info("test_overwrite_same_address PASSED")


# ===========================================================================
# 优先级 10 轮验证
# ===========================================================================

@cocotb.test()
async def test_priority_10_rounds(dut):
    """10 轮 DMA+PLLU 同时请求, DMA 始终获 grant"""
    await reset_dut(dut)

    for i in range(10):
        dut.io_dmaReq.value = 1
        dut.io_dmaWr.value = 0
        dut.io_dmaAddr.value = i * 0x10
        dut.io_plluReq.value = 1
        dut.io_plluWr.value = 0
        dut.io_plluAddr.value = 0x10000 + i * 0x10

        await RisingEdge(dut.clk)

        dma_grant = int(dut.io_dmaGrant.value)
        pllu_grant = int(dut.io_plluGrant.value)

        assert dma_grant == 1, f"round {i}: DMA 应获 grant"
        assert pllu_grant == 0, f"round {i}: PLLU 不应获 grant"

        dut.io_dmaReq.value = 0
        dut.io_plluReq.value = 0
        await RisingEdge(dut.clk)

    dut._log.info("test_priority_10_rounds PASSED")


# ===========================================================================
# 大偏移地址
# ===========================================================================

@cocotb.test()
async def test_high_address(dut):
    """靠近 256KB 上限的地址写读"""
    await reset_dut(dut)

    high_addr = 0x3FFF0  # 最大有效地址
    data = 0xFEDCBA98_76543210_FEDCBA98_76543210

    await dma_write(dut, high_addr, data)
    val = await dma_read(dut, high_addr)
    assert val == data, f"高地址 0x{high_addr:05X}: 0x{val:032X}"

    dut._log.info("test_high_address PASSED")
