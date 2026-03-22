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
    dut.io_rvWrMask.value = 0xFFFF  # 初始化写掩码(Icarus需要,避免X传播)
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
    dut.io_rvWrMask.value = 0xFFFF  # 全字节写入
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

    # 等待forceRvGrant激活 (阈值=0xC8=200)
    # forceRvGrant是一次性脉冲: 激活1周期后计数器被rvGrant复位
    # 所以我们在循环中检测rvGrant脉冲
    rv_grant_seen = False
    for cycle in range(250):
        await RisingEdge(dut.clk)
        await FallingEdge(dut.clk)
        try:
            rv_grant = int(dut.io_rvGrant.value)
        except ValueError:
            continue
        if rv_grant == 1:
            rv_grant_seen = True
            # 在forceRvGrant活跃时同时发起DMA请求
            dut.io_dmaReq.value = 1
            dut.io_dmaWr.value = 0
            dut.io_dmaAddr.value = 0
            await RisingEdge(dut.clk)
            await FallingEdge(dut.clk)

            # DMA应仍然获得grant (无条件最高优先级)
            dma_grant = int(dut.io_dmaGrant.value)
            assert dma_grant == 1, \
                f"DMA should get grant even when forceRvGrant active, got dmaGrant={dma_grant}"
            break

    assert rv_grant_seen, "forceRvGrant应在250周期内激活(阈值=200)"

    # 清除请求
    dut.io_dmaReq.value = 0
    dut.io_rvReq.value = 0
    dut.io_plluReq.value = 0
    await RisingEdge(dut.clk)

    dut._log.info("test_dma_priority_unconditional PASSED")


# ---------------------------------------------------------------------------
# T35: 地址 0 和最大地址读写
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_address_boundary(dut):
    """T35: 地址边界测试 — 地址 0 和最大有效地址的读写

    L2SramSim: 1 bank, 16384 个 128-bit word, 最大字节地址 = 0x3FFF0。
    sramAddr = addr[17:4], 14 bit 范围 [0, 16383]。
    """
    await reset_dut(dut)

    # 地址 0 写入读回
    addr_min = 0x000000
    data_min = 0xAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
    await dma_write(dut, addr_min, data_min)
    read_min = await dma_read(dut, addr_min)
    assert read_min == data_min, (
        f"地址 0 写读不一致: 写入 {data_min:#034x}, 读出 {read_min:#034x}"
    )

    # 最大有效地址 (0x3FFF0 → sramAddr = 0x3FFF)
    addr_max = 0x3FFF0
    data_max = 0x55555555555555555555555555555555
    await dma_write(dut, addr_max, data_max)
    read_max = await dma_read(dut, addr_max)
    assert read_max == data_max, (
        f"最大地址写读不一致: 写入 {data_max:#034x}, 读出 {read_max:#034x}"
    )

    # 确认两个地址独立
    read_min_again = await dma_read(dut, addr_min)
    assert read_min_again == data_min, (
        f"最大地址写入不应影响地址 0: 期望 {data_min:#034x}, 实际 {read_min_again:#034x}"
    )

    dut._log.info("test_address_boundary PASSED")


# ---------------------------------------------------------------------------
# T36: 三端口同时访问
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_three_port_same_bank(dut):
    """T36: DMA/PLLU/RISC-V 三端口同时请求, 验证仲裁正确性

    三端口同时请求时, 仲裁应满足优先级: DMA > PLLU > RV,
    且同一周期最多一个 grant。
    使用 DMA 预写数据, 然后三端口同时发起读请求验证仲裁。
    """
    await reset_dut(dut)

    # 用 DMA 预写 3 个不同地址 (同 bank)
    dma_addr = 0x000010
    pllu_addr = 0x000020
    rv_addr = 0x000030

    dma_data = 0x11111111111111111111111111111111
    pllu_data = 0x22222222222222222222222222222222
    rv_data = 0x33333333333333333333333333333333

    await dma_write(dut, dma_addr, dma_data)
    await dma_write(dut, pllu_addr, pllu_data)
    await dma_write(dut, rv_addr, rv_data)

    # 三端口同时发起读请求 — 仲裁保证一次只有一个获 grant
    dut.io_dmaReq.value = 1
    dut.io_dmaWr.value = 0
    dut.io_dmaAddr.value = dma_addr
    dut.io_plluReq.value = 1
    dut.io_plluWr.value = 0
    dut.io_plluAddr.value = pllu_addr
    dut.io_rvReq.value = 1
    dut.io_rvWr.value = 0
    dut.io_rvAddr.value = rv_addr

    await FallingEdge(dut.clk)
    dma_grant = int(dut.io_dmaGrant.value)
    pllu_grant = int(dut.io_plluGrant.value)
    rv_grant = int(dut.io_rvGrant.value)

    total_grant = dma_grant + pllu_grant + rv_grant
    assert total_grant <= 1, \
        f"三端口同时请求应最多 1 个 grant, 实际 {total_grant}"
    assert dma_grant == 1, \
        f"三端口同时请求时 DMA 应获 grant, 实际 dma={dma_grant}"

    # 清除所有请求
    await RisingEdge(dut.clk)
    dut.io_dmaReq.value = 0
    dut.io_plluReq.value = 0
    dut.io_rvReq.value = 0
    await RisingEdge(dut.clk)

    # 通过 DMA 逐个读回验证数据完整性
    read_dma = await dma_read(dut, dma_addr)
    read_pllu = await dma_read(dut, pllu_addr)
    read_rv = await dma_read(dut, rv_addr)

    assert read_dma == dma_data, \
        f"DMA 数据不一致: {read_dma:#034x} != {dma_data:#034x}"
    assert read_pllu == pllu_data, \
        f"PLLU 地址数据不一致: {read_pllu:#034x} != {pllu_data:#034x}"
    assert read_rv == rv_data, \
        f"RV 地址数据不一致: {read_rv:#034x} != {rv_data:#034x}"

    dut._log.info("test_three_port_same_bank PASSED")


# ---------------------------------------------------------------------------
# T37: 大块写入读回一致性
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_full_write_readback(dut):
    """T37: 连续写入 64 个 128-bit word, 全部读回验证一致性

    测试 SRAM 大块连续地址的读写正确性。
    """
    await reset_dut(dut)

    num_words = 64
    base_addr = 0x001000  # 起始字节地址

    # 写入阶段
    for i in range(num_words):
        addr = base_addr + i * 16
        # 生成可区分的数据: 高 64 位 = 地址, 低 64 位 = 索引模式
        data = ((addr & 0xFFFFFFFFFFFFFFFF) << 64) | (i * 0x0101010101010101)
        data &= (1 << 128) - 1
        await dma_write(dut, addr, data)

    # 读回验证阶段
    for i in range(num_words):
        addr = base_addr + i * 16
        expected = ((addr & 0xFFFFFFFFFFFFFFFF) << 64) | (i * 0x0101010101010101)
        expected &= (1 << 128) - 1
        read_data = await dma_read(dut, addr)
        assert read_data == expected, (
            f"word {i} addr={addr:#08x}: 期望 {expected:#034x}, "
            f"读出 {read_data:#034x}"
        )

    dut._log.info(f"test_full_write_readback PASSED ({num_words} words)")


# ---------------------------------------------------------------------------
# T40: 随机并发 50 轮优先级验证
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_priority_random_concurrent(dut):
    """T40: 50 轮随机并发请求, 验证优先级仲裁规则

    优先级: DMA > PLLU > RISC-V。
    每轮随机选择 1~3 个端口同时请求, 验证获 grant 的端口符合优先级。
    """
    import random
    rng = random.Random(123)

    await reset_dut(dut)

    for trial in range(50):
        # 随机选择请求的端口组合
        dma_req = rng.choice([0, 1])
        pllu_req = rng.choice([0, 1])
        rv_req = rng.choice([0, 1])

        # 至少要有一个请求
        if dma_req == 0 and pllu_req == 0 and rv_req == 0:
            dma_req = 1

        dut.io_dmaReq.value = dma_req
        dut.io_dmaWr.value = 0
        dut.io_dmaAddr.value = 0
        dut.io_plluReq.value = pllu_req
        dut.io_plluWr.value = 0
        dut.io_plluAddr.value = 0
        dut.io_rvReq.value = rv_req
        dut.io_rvWr.value = 0
        dut.io_rvAddr.value = 0

        await FallingEdge(dut.clk)

        dma_grant = int(dut.io_dmaGrant.value)
        pllu_grant = int(dut.io_plluGrant.value)
        rv_grant = int(dut.io_rvGrant.value)

        total_grant = dma_grant + pllu_grant + rv_grant

        # 最多 1 个 grant
        assert total_grant <= 1, (
            f"trial {trial}: 多个 grant — "
            f"dma={dma_grant} pllu={pllu_grant} rv={rv_grant}"
        )

        # 如果 DMA 请求, DMA 应获 grant
        if dma_req:
            assert dma_grant == 1, (
                f"trial {trial}: DMA 请求时应获 grant, "
                f"dma_req={dma_req} dma_grant={dma_grant}"
            )
        # 否则如果 PLLU 请求, PLLU 应获 grant (不考虑 forceRvGrant)
        elif pllu_req:
            # 注: forceRvGrant 可能覆盖, 但此测试每轮独立, 不会触发饥饿
            assert pllu_grant == 1, (
                f"trial {trial}: PLLU 请求时应获 grant (无 DMA), "
                f"pllu_req={pllu_req} pllu_grant={pllu_grant}"
            )
        # 否则 RV 请求
        elif rv_req:
            assert rv_grant == 1, (
                f"trial {trial}: RV 请求时应获 grant (无 DMA/PLLU), "
                f"rv_req={rv_req} rv_grant={rv_grant}"
            )

        # 清除请求
        await RisingEdge(dut.clk)
        dut.io_dmaReq.value = 0
        dut.io_plluReq.value = 0
        dut.io_rvReq.value = 0

    dut._log.info("test_priority_random_concurrent PASSED (50 轮)")
