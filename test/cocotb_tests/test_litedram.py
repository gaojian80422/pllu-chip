# test/cocotb_tests/test_litedram.py
"""LiteDramBlackBox cocotb行为模型验证测试

RTL端口 (来自 external/litedram/build/litedram_core.v):
  时钟/复位:
    clk / rst — 时钟/复位（高有效）
  AXI4写地址通道:
    axi_awvalid / axi_awready / axi_awaddr[31:0]
  AXI4写数据通道:
    axi_wvalid / axi_wready / axi_wdata[31:0] / axi_wstrb[3:0]
  AXI4写响应通道:
    axi_bvalid / axi_bready
  AXI4读地址通道:
    axi_arvalid / axi_arready / axi_araddr[31:0]
  AXI4读数据通道:
    axi_rvalid / axi_rready / axi_rdata[31:0]

内存: 256×32位 = 1KB，地址[9:2]作为字索引
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge


# ---------------------------------------------------------------------------
# AXI4辅助函数（直连端口，无前缀）
# ---------------------------------------------------------------------------

async def reset_dut(dut):
    """高有效复位：拉高rst 4周期后释放，同时初始化所有AXI信号"""
    dut.rst.value = 1
    dut.axi_awvalid.value = 0
    dut.axi_awaddr.value  = 0
    dut.axi_wvalid.value  = 0
    dut.axi_wdata.value   = 0
    dut.axi_wstrb.value   = 0xF
    dut.axi_bready.value  = 0
    dut.axi_arvalid.value = 0
    dut.axi_araddr.value  = 0
    dut.axi_rready.value  = 0
    for _ in range(4):
        await RisingEdge(dut.clk)
    dut.rst.value = 0
    await RisingEdge(dut.clk)


async def axi_write(dut, addr, data, strb=0xF):
    """AXI4写事务: 同时驱动AW+W通道，等待B响应"""
    dut.axi_awvalid.value = 1
    dut.axi_awaddr.value  = addr
    dut.axi_wvalid.value  = 1
    dut.axi_wdata.value   = data
    dut.axi_wstrb.value   = strb
    dut.axi_bready.value  = 1
    # 等待AW和W都被接受
    while True:
        await RisingEdge(dut.clk)
        aw_done = int(dut.axi_awready.value) and int(dut.axi_awvalid.value)
        w_done  = int(dut.axi_wready.value)  and int(dut.axi_wvalid.value)
        if aw_done:
            dut.axi_awvalid.value = 0
        if w_done:
            dut.axi_wvalid.value = 0
        if aw_done and w_done:
            break
    # 等待B响应
    for _ in range(20):
        await RisingEdge(dut.clk)
        if int(dut.axi_bvalid.value):
            break
    dut.axi_bready.value = 0
    await RisingEdge(dut.clk)


async def axi_read(dut, addr):
    """AXI4读事务: 驱动AR通道，等待R数据，返回数据值"""
    dut.axi_arvalid.value = 1
    dut.axi_araddr.value  = addr
    dut.axi_rready.value  = 1
    while True:
        await RisingEdge(dut.clk)
        if int(dut.axi_arready.value) and int(dut.axi_arvalid.value):
            dut.axi_arvalid.value = 0
            break
    for _ in range(20):
        await RisingEdge(dut.clk)
        if int(dut.axi_rvalid.value):
            break
    data = int(dut.axi_rdata.value)
    dut.axi_rready.value = 0
    await RisingEdge(dut.clk)
    return data


# ---------------------------------------------------------------------------
# 测试1: test_axi_write_read — 写数据后读回验证
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_axi_write_read(dut):
    """写单个地址，读回验证数据一致"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 写地址0x00，数据0xDEAD_BEEF
    await axi_write(dut, 0x00, 0xDEADBEEF)
    val = await axi_read(dut, 0x00)
    assert val == 0xDEADBEEF, \
        f"地址0x00写0xDEADBEEF后读回应为0xDEADBEEF，实际={hex(val)}"

    # 写地址0x04，数据0x12345678
    await axi_write(dut, 0x04, 0x12345678)
    val = await axi_read(dut, 0x04)
    assert val == 0x12345678, \
        f"地址0x04写0x12345678后读回应为0x12345678，实际={hex(val)}"

    # 验证0x00地址数据未被覆盖
    val = await axi_read(dut, 0x00)
    assert val == 0xDEADBEEF, \
        f"地址0x00数据应保持0xDEADBEEF，实际={hex(val)}"


# ---------------------------------------------------------------------------
# 测试2: test_multiple_addresses — 多地址写后读回全部验证
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_multiple_addresses(dut):
    """向多个地址写入不同数据，逐一读回验证"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 向8个不同地址写入递增数据
    test_cases = [
        (0x000, 0xAAAA_AAAA),
        (0x004, 0xBBBB_BBBB),
        (0x008, 0xCCCC_CCCC),
        (0x00C, 0xDDDD_DDDD),
        (0x010, 0x1111_1111),
        (0x020, 0x2222_2222),
        (0x040, 0x4444_4444),
        (0x080, 0x8888_8888),
    ]

    for addr, data in test_cases:
        await axi_write(dut, addr, data)

    # 逐一读回验证
    for addr, expected in test_cases:
        val = await axi_read(dut, addr)
        assert val == expected, \
            f"地址{hex(addr)}应为{hex(expected)}，实际={hex(val)}"


# ---------------------------------------------------------------------------
# 测试3: test_byte_strobe — 字节选通写入验证
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_byte_strobe(dut):
    """验证字节选通(wstrb)：只更新被选通的字节"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 初始化目标地址为0xFFFF_FFFF
    await axi_write(dut, 0x100, 0xFFFF_FFFF, strb=0xF)
    val = await axi_read(dut, 0x100)
    assert val == 0xFFFF_FFFF, f"初始化应为0xFFFFFFFF，实际={hex(val)}"

    # strb=0x1 (只写byte0): 只更新[7:0]为0x00
    await axi_write(dut, 0x100, 0x0000_0000, strb=0x1)
    val = await axi_read(dut, 0x100)
    assert (val & 0xFF) == 0x00, \
        f"strb=0x1后byte0应为0x00，实际={hex(val & 0xFF)}"
    assert (val >> 8) == 0xFF_FFFF, \
        f"strb=0x1后byte[3:1]应保持0xFFFFFF，实际={hex(val >> 8)}"

    # strb=0x6 (写byte1+byte2): 更新[23:8]为0x00
    await axi_write(dut, 0x100, 0x0000_0000, strb=0x6)
    val = await axi_read(dut, 0x100)
    assert (val & 0x00FF_FF00) == 0x00, \
        f"strb=0x6后byte[2:1]应为0，实际={hex(val)}"
    assert (val >> 24) == 0xFF, \
        f"strb=0x6后byte3应保持0xFF，实际={hex(val >> 24)}"

    # strb=0x8 (只写byte3): 更新[31:24]为0xAB
    await axi_write(dut, 0x100, 0xAB00_0000, strb=0x8)
    val = await axi_read(dut, 0x100)
    assert (val >> 24) == 0xAB, \
        f"strb=0x8后byte3应为0xAB，实际={hex(val >> 24)}"


# ---------------------------------------------------------------------------
# 测试4: test_sequential_burst — 顺序连续写后读验证
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_sequential_burst(dut):
    """连续顺序写入16个地址，然后顺序读回全部验证"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    base = 0x200
    count = 16
    # 连续写入: 数据 = 地址索引 × 0x11111111
    for i in range(count):
        await axi_write(dut, base + i * 4, (i + 1) * 0x11111111 & 0xFFFF_FFFF)

    # 顺序读回验证
    for i in range(count):
        expected = (i + 1) * 0x11111111 & 0xFFFF_FFFF
        val = await axi_read(dut, base + i * 4)
        assert val == expected, \
            f"顺序地址{hex(base + i * 4)}应为{hex(expected)}，实际={hex(val)}"
