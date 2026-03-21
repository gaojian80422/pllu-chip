"""L2Sram cocotb 测试
8MB (sim: 256KB) 三端口优先级仲裁 SRAM

RTL 端口 (L2Sram.v, sim 配置 256KB):
  io_dmaReq    : in          DMA 请求
  io_dmaWr     : in          DMA 方向 (0=读, 1=写)
  io_dmaAddr   : in  [22:0]  DMA 字节地址
  io_dmaWrData : in  [127:0] DMA 写数据
  io_dmaRdData : out [127:0] DMA 读数据
  io_dmaGrant  : out         DMA grant

  io_plluReq    : in          PLLU 请求
  io_plluWr     : in          PLLU 方向 (0=读, 1=写)
  io_plluAddr   : in  [22:0]  PLLU 字节地址
  io_plluWrData : in  [127:0] PLLU 写数据
  io_plluRdData : out [127:0] PLLU 读数据
  io_plluGrant  : out         PLLU grant

  io_rvReq    : in          RISC-V 请求
  io_rvWr     : in          RISC-V 方向 (0=读, 1=写)
  io_rvAddr   : in  [22:0]  RISC-V 字节地址
  io_rvWrData : in  [127:0] RISC-V 写数据
  io_rvRdData : out [127:0] RISC-V 读数据
  io_rvGrant  : out         RISC-V grant

重要: readSync 数据在下一个时钟沿才可用。
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge


async def reset_dut(dut):
    """复位 DUT 并启动时钟"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    dut.reset.value = 1
    # 初始化所有输入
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
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def dma_write(dut, byte_addr, data_128):
    """DMA 写入一个 128-bit word"""
    dut.io_dmaReq.value = 1
    dut.io_dmaWr.value = 1
    dut.io_dmaAddr.value = byte_addr
    dut.io_dmaWrData.value = data_128
    await RisingEdge(dut.clk)   # 地址/数据在上升沿采样
    dut.io_dmaReq.value = 0
    dut.io_dmaWr.value = 0


async def dma_read(dut, byte_addr):
    """DMA 读取一个 128-bit word
    readSync: 地址在上升沿采样, 数据在下一个时钟沿可用, FallingEdge 采样稳定值
    """
    dut.io_dmaReq.value = 1
    dut.io_dmaWr.value = 0
    dut.io_dmaAddr.value = byte_addr
    await RisingEdge(dut.clk)   # 地址采样
    dut.io_dmaReq.value = 0
    await FallingEdge(dut.clk)  # 数据稳定
    return int(dut.io_dmaRdData.value)


async def pllu_write(dut, byte_addr, data_128):
    """PLLU 写入一个 128-bit word"""
    dut.io_plluReq.value = 1
    dut.io_plluWr.value = 1
    dut.io_plluAddr.value = byte_addr
    dut.io_plluWrData.value = data_128
    await RisingEdge(dut.clk)
    dut.io_plluReq.value = 0
    dut.io_plluWr.value = 0


async def pllu_read(dut, byte_addr):
    """PLLU 读取一个 128-bit word"""
    dut.io_plluReq.value = 1
    dut.io_plluWr.value = 0
    dut.io_plluAddr.value = byte_addr
    await RisingEdge(dut.clk)
    dut.io_plluReq.value = 0
    await FallingEdge(dut.clk)
    return int(dut.io_plluRdData.value)


async def rv_write(dut, byte_addr, data_128):
    """RISC-V 写入一个 128-bit word"""
    dut.io_rvReq.value = 1
    dut.io_rvWr.value = 1
    dut.io_rvAddr.value = byte_addr
    dut.io_rvWrData.value = data_128
    await RisingEdge(dut.clk)
    dut.io_rvReq.value = 0
    dut.io_rvWr.value = 0


async def rv_read(dut, byte_addr):
    """RISC-V 读取一个 128-bit word"""
    dut.io_rvReq.value = 1
    dut.io_rvWr.value = 0
    dut.io_rvAddr.value = byte_addr
    await RisingEdge(dut.clk)
    dut.io_rvReq.value = 0
    await FallingEdge(dut.clk)
    return int(dut.io_rvRdData.value)


# ---------------------------------------------------------------------------
# 测试 1: DMA 写入 -> 读出一致
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_dma_write_read(dut):
    """DMA 写入 -> 读出数据一致"""
    await reset_dut(dut)

    test_addr = 0x000010  # 字节地址 16, word 1
    test_data = 0xDEADBEEFCAFEBABE12345678AABBCCDD

    # 写入
    await dma_write(dut, test_addr, test_data)

    # 读出
    read_data = await dma_read(dut, test_addr)

    assert read_data == test_data, (
        f"DMA 写读不一致: 写入 {test_data:#034x}, 读出 {read_data:#034x}"
    )
    dut._log.info("test_dma_write_read PASSED")


# ---------------------------------------------------------------------------
# 测试 2: DMA 和 PLLU 同时请求 -> DMA 获 grant
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_priority_dma_over_pllu(dut):
    """DMA 和 PLLU 同时请求时, DMA 获得 grant (最高优先级)"""
    await reset_dut(dut)

    # 同时拉高 DMA 和 PLLU 请求
    dut.io_dmaReq.value = 1
    dut.io_dmaWr.value = 0
    dut.io_dmaAddr.value = 0
    dut.io_plluReq.value = 1
    dut.io_plluWr.value = 0
    dut.io_plluAddr.value = 0

    await FallingEdge(dut.clk)  # 等待组合逻辑稳定

    dma_grant = int(dut.io_dmaGrant.value)
    pllu_grant = int(dut.io_plluGrant.value)
    rv_grant = int(dut.io_rvGrant.value)

    assert dma_grant == 1, f"DMA 应获得 grant, 实际 dmaGrant={dma_grant}"
    assert pllu_grant == 0, f"PLLU 不应获得 grant, 实际 plluGrant={pllu_grant}"
    assert rv_grant == 0, f"RISC-V 不应获得 grant, 实际 rvGrant={rv_grant}"

    # 验证同一周期最多一个 grant
    total_grants = dma_grant + pllu_grant + rv_grant
    assert total_grants <= 1, f"同一周期多个 grant: {total_grants}"

    # 清除请求
    await RisingEdge(dut.clk)
    dut.io_dmaReq.value = 0
    dut.io_plluReq.value = 0

    dut._log.info("test_priority_dma_over_pllu PASSED")


# ---------------------------------------------------------------------------
# 测试 3: PLLU 和 RISC-V 同时请求 -> PLLU 获 grant
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_priority_pllu_over_rv(dut):
    """PLLU 和 RISC-V 同时请求时, PLLU 获得 grant (中优先级)"""
    await reset_dut(dut)

    # 同时拉高 PLLU 和 RISC-V 请求, DMA 不请求
    dut.io_dmaReq.value = 0
    dut.io_plluReq.value = 1
    dut.io_plluWr.value = 0
    dut.io_plluAddr.value = 0
    dut.io_rvReq.value = 1
    dut.io_rvWr.value = 0
    dut.io_rvAddr.value = 0

    await FallingEdge(dut.clk)  # 等待组合逻辑稳定

    dma_grant = int(dut.io_dmaGrant.value)
    pllu_grant = int(dut.io_plluGrant.value)
    rv_grant = int(dut.io_rvGrant.value)

    assert dma_grant == 0, f"DMA 未请求不应获得 grant, 实际 dmaGrant={dma_grant}"
    assert pllu_grant == 1, f"PLLU 应获得 grant, 实际 plluGrant={pllu_grant}"
    assert rv_grant == 0, f"RISC-V 不应获得 grant, 实际 rvGrant={rv_grant}"

    total_grants = dma_grant + pllu_grant + rv_grant
    assert total_grants <= 1, f"同一周期多个 grant: {total_grants}"

    # 清除请求
    await RisingEdge(dut.clk)
    dut.io_plluReq.value = 0
    dut.io_rvReq.value = 0

    dut._log.info("test_priority_pllu_over_rv PASSED")


# ---------------------------------------------------------------------------
# 测试 4: RISC-V 单独请求可获 grant
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_rv_gets_grant_when_alone(dut):
    """RISC-V 单独请求时可以获得 grant"""
    await reset_dut(dut)

    # 只有 RISC-V 请求
    dut.io_dmaReq.value = 0
    dut.io_plluReq.value = 0
    dut.io_rvReq.value = 1
    dut.io_rvWr.value = 0
    dut.io_rvAddr.value = 0

    await FallingEdge(dut.clk)  # 等待组合逻辑稳定

    dma_grant = int(dut.io_dmaGrant.value)
    pllu_grant = int(dut.io_plluGrant.value)
    rv_grant = int(dut.io_rvGrant.value)

    assert dma_grant == 0, f"DMA 未请求不应获得 grant"
    assert pllu_grant == 0, f"PLLU 未请求不应获得 grant"
    assert rv_grant == 1, f"RISC-V 单独请求应获得 grant, 实际 rvGrant={rv_grant}"

    # 验证 RISC-V 写入读回
    await RisingEdge(dut.clk)  # 把当前这个读请求完成
    dut.io_rvReq.value = 0

    # 写入一个值
    rv_addr = 0x000020  # word 2
    rv_data = 0x11223344556677889900AABBCCDDEEFF
    await rv_write(dut, rv_addr, rv_data)

    # 读回
    read_data = await rv_read(dut, rv_addr)
    assert read_data == rv_data, (
        f"RISC-V 写读不一致: 写入 {rv_data:#034x}, 读出 {read_data:#034x}"
    )

    dut._log.info("test_rv_gets_grant_when_alone PASSED")


# ---------------------------------------------------------------------------
# 测试 5: 写入多个地址后逐一读回
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_write_read_different_addresses(dut):
    """用三个端口写入不同地址, 然后逐一读回验证"""
    await reset_dut(dut)

    # 测试数据: 地址 -> (写入端口, 数据)
    test_cases = [
        (0x000000, "dma",  0xAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA),
        (0x000010, "pllu", 0xBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB),
        (0x000020, "rv",   0xCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC),
        (0x000030, "dma",  0xDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDD),
        (0x000040, "pllu", 0xEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEE),
        (0x000050, "rv",   0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF),
    ]

    # 写入阶段
    for addr, port, data in test_cases:
        if port == "dma":
            await dma_write(dut, addr, data)
        elif port == "pllu":
            await pllu_write(dut, addr, data)
        else:
            await rv_write(dut, addr, data)

    # 读回阶段 (所有端口都用 DMA 读)
    for addr, port, expected in test_cases:
        read_data = await dma_read(dut, addr)
        assert read_data == expected, (
            f"addr={addr:#08x} (写入端口={port}): "
            f"期望 {expected:#034x}, 读出 {read_data:#034x}"
        )

    dut._log.info("test_write_read_different_addresses PASSED")


# ---------------------------------------------------------------------------
# 测试 6: DMA 在 forceRvGrant 激活时仍获得 grant
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_dma_priority_unconditional(dut):
    """I10: DMA在forceRvGrant激活时仍获得grant

    L2Sram bank仲裁: forceRvGrant在RV请求饥饿200+周期后激活,
    此时PLLU被让路给RV, 但DMA始终保持最高优先级(无条件grant)。
    """
    await reset_dut(dut)

    # RV持续请求, PLLU也持续请求, 让RV饥饿计数器增长
    dut.io_rvReq.value = 1
    dut.io_rvWr.value = 0
    dut.io_rvAddr.value = 0
    dut.io_plluReq.value = 1
    dut.io_plluWr.value = 0
    dut.io_plluAddr.value = 0

    # 等待超过200周期让forceRvGrant激活 (阈值=0xC8=200)
    for _ in range(210):
        await RisingEdge(dut.clk)

    # 此时forceRvGrant应已激活, RV应获得grant
    await FallingEdge(dut.clk)
    rv_grant = int(dut.io_rvGrant.value)
    assert rv_grant == 1, f"forceRvGrant应已激活, rvGrant应为1, 实际={rv_grant}"

    # 同时发起DMA请求
    dut.io_dmaReq.value = 1
    dut.io_dmaWr.value = 0
    dut.io_dmaAddr.value = 0
    await RisingEdge(dut.clk)
    await FallingEdge(dut.clk)

    # DMA应仍然获得grant (无条件最高优先级)
    dma_grant = int(dut.io_dmaGrant.value)
    assert dma_grant == 1, \
        f"DMA should get grant even when forceRvGrant active, got dmaGrant={dma_grant}"

    # 清除请求
    dut.io_dmaReq.value = 0
    dut.io_rvReq.value = 0
    dut.io_plluReq.value = 0
    await RisingEdge(dut.clk)

    dut._log.info("test_dma_priority_unconditional PASSED")
