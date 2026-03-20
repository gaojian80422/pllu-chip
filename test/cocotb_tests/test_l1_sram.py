"""L1Sram cocotb 测试
64KB 单端口 SRAM + 固定 8 周期时隙调度 + 双缓冲

RTL 端口 (asic config, 16-bit addr):
  io_slotCounter : out [2:0]   时隙计数器
  io_swap        : in          SWAP_BUFFER
  io_activeBuf   : out         当前 active_buf

  io_macRdReq    : in          MAC 读请求
  io_macRdAddr   : in  [15:0]  MAC 读字节地址
  io_macRdData   : out [127:0] MAC 读数据
  io_macGrant    : out         MAC grant

  io_dmaReq      : in          DMA 请求
  io_dmaWr       : in          DMA 方向 (0=读, 1=写)
  io_dmaAddr     : in  [15:0]  DMA 字节地址
  io_dmaWrData   : in  [127:0] DMA 写数据
  io_dmaRdData   : out [127:0] DMA 读数据
  io_dmaGrant    : out         DMA grant

  io_seqRdReq    : in          Seq 读请求
  io_seqWrReq    : in          Seq 写请求
  io_seqAddr     : in  [15:0]  Seq 字节地址
  io_seqWrData   : in  [15:0]  Seq 写数据 (16-bit)
  io_seqRdData   : out [15:0]  Seq 读数据 (16-bit)
  io_seqGrant    : out         Seq grant

  io_dbgRdReq    : in          Debug 读请求
  io_dbgRdAddr   : in  [15:0]  Debug 读字节地址
  io_dbgRdData   : out [127:0] Debug 读数据
  io_dbgGrant    : out         Debug grant

重要: readSync 数据在下一个时钟沿才可用。
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge


async def reset_dut(dut):
    """复位 DUT 并启动时钟"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    # 拉高复位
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
    dut.io_seqAddr.value = 0
    dut.io_seqWrData.value = 0
    dut.io_dbgRdReq.value = 0
    dut.io_dbgRdAddr.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


def get_slot(dut):
    """读取当前 slotCounter"""
    return int(dut.io_slotCounter.value)


async def advance_to_slot(dut, target_slot):
    """等到 slotCounter == target_slot
    注意: 检查当前值，如果已经是目标就直接返回，否则最多等 8 周期
    """
    for _ in range(9):
        await FallingEdge(dut.clk)
        if get_slot(dut) == target_slot:
            return
        await RisingEdge(dut.clk)
    raise RuntimeError(f"无法到达 slot {target_slot}")


async def dma_write_128(dut, byte_addr, data_128):
    """在 DMA 写时隙 (slot 3 或 5) 写入 128-bit 数据"""
    # 等到 slot 3 (DMA 写)
    await advance_to_slot(dut, 3)
    # 设置信号
    dut.io_dmaReq.value = 1
    dut.io_dmaWr.value = 1
    dut.io_dmaAddr.value = byte_addr
    dut.io_dmaWrData.value = data_128
    await RisingEdge(dut.clk)  # 时钟沿采样
    dut.io_dmaReq.value = 0
    dut.io_dmaWr.value = 0


async def dma_read_128(dut, byte_addr):
    """在 slot 6 读取 128-bit 数据 (DMA 读)
    readSync 时序: RisingEdge 采样地址 -> 同周期 FallingEdge 数据稳定
    """
    await advance_to_slot(dut, 6)
    dut.io_dmaReq.value = 1
    dut.io_dmaWr.value = 0
    dut.io_dmaAddr.value = byte_addr
    await RisingEdge(dut.clk)  # 地址采样, readSync 发起
    dut.io_dmaReq.value = 0
    await FallingEdge(dut.clk)  # NBA 更新完成, 数据稳定
    return int(dut.io_dmaRdData.value)


async def mac_read_128(dut, byte_addr, slot=0):
    """在 MAC 时隙读取 128-bit (slot 0/1/2/4)
    readSync 时序: RisingEdge 采样地址 -> 同周期 FallingEdge 数据稳定
    """
    await advance_to_slot(dut, slot)
    dut.io_macRdReq.value = 1
    dut.io_macRdAddr.value = byte_addr
    await RisingEdge(dut.clk)  # 地址采样
    dut.io_macRdReq.value = 0
    await FallingEdge(dut.clk)  # 数据稳定
    return int(dut.io_macRdData.value)


# ---------------------------------------------------------------------------
# 测试 1: slotCounter 自由运行 0-7
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_slot_counter_free_running(dut):
    """验证 slotCounter 从 0 到 7 循环"""
    await reset_dut(dut)

    # 采样 24 个周期 (3 个完整轮次)
    slots = []
    for _ in range(24):
        await FallingEdge(dut.clk)
        slots.append(get_slot(dut))
        await RisingEdge(dut.clk)

    # 验证周期性
    expected_pattern = list(range(8)) * 3
    # 找到第一个 0 的位置对齐
    try:
        first_zero = slots.index(0)
    except ValueError:
        # 如果 24 个里没有 0，则从起始位置取一个完整的 8 周期
        first_zero = 0

    # 验证从 first_zero 开始的 16 个值
    for i in range(min(16, len(slots) - first_zero)):
        expected = (i) % 8
        actual = slots[first_zero + i]
        assert actual == expected, f"slot[{i}]: 期望 {expected}, 实际 {actual}"

    dut._log.info("test_slot_counter_free_running PASSED")


# ---------------------------------------------------------------------------
# 测试 2: MAC grant 只在正确时隙
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_mac_grant_in_correct_slots(dut):
    """MAC 只在 slot 0,1,2,4 获得 grant"""
    await reset_dut(dut)

    mac_slots = {0, 1, 2, 4}

    # 持续请求 MAC，观察 grant
    dut.io_macRdReq.value = 1
    dut.io_macRdAddr.value = 0

    for cycle in range(24):  # 3 个完整轮次
        await FallingEdge(dut.clk)
        slot = get_slot(dut)
        grant = int(dut.io_macGrant.value)
        if slot in mac_slots:
            assert grant == 1, f"slot {slot}: MAC 应该获得 grant"
        else:
            assert grant == 0, f"slot {slot}: MAC 不应获得 grant"
        await RisingEdge(dut.clk)

    dut.io_macRdReq.value = 0
    dut._log.info("test_mac_grant_in_correct_slots PASSED")


# ---------------------------------------------------------------------------
# 测试 3: DMA 写入 -> 读出 roundtrip
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_dma_write_read_roundtrip(dut):
    """DMA 在 slot 3 写入 -> slot 6 读出，验证数据一致"""
    await reset_dut(dut)

    # 写入测试数据: 地址 0x0000, 数据 0xDEADBEEF_CAFEBABE_12345678_AABBCCDD
    test_data = 0xDEADBEEFCAFEBABE12345678AABBCCDD
    test_addr = 0x0000  # 字节地址

    # DMA 写 (slot 3)
    await dma_write_128(dut, test_addr, test_data)

    # DMA 读 (slot 6)
    read_data = await dma_read_128(dut, test_addr)

    assert read_data == test_data, (
        f"DMA roundtrip 失败: 写入 {test_data:#034x}, 读出 {read_data:#034x}"
    )

    dut._log.info("test_dma_write_read_roundtrip PASSED")


# ---------------------------------------------------------------------------
# 测试 4: 双缓冲 swap 后地址映射翻转
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_double_buffer_swap(dut):
    """swap 后 DMA 和计算侧地址映射翻转"""
    await reset_dut(dut)

    # 确认初始 activeBuf = 0
    await FallingEdge(dut.clk)
    assert int(dut.io_activeBuf.value) == 0, "初始 activeBuf 应为 0"

    # === 阶段 1: activeBuf=0 ===
    # DMA 写地址 0x0000 (DMA 侧, activeBuf=0 -> XOR bit15 with NOT 0 = 1)
    # 物理地址 = 0x8000 (高半区)
    data_a = 0x11111111222222223333333344444444
    await dma_write_128(dut, 0x0000, data_a)

    # DMA 写地址 0x8000 (DMA 侧, activeBuf=0 -> XOR bit15 with 1)
    # 物理地址 = 0x8000 XOR 0x8000 = 0x0000 (低半区)
    data_b = 0xAAAAAAAABBBBBBBBCCCCCCCCDDDDDDDD
    # 在 slot 5 写
    await advance_to_slot(dut, 5)
    dut.io_dmaReq.value = 1
    dut.io_dmaWr.value = 1
    dut.io_dmaAddr.value = 0x8000
    dut.io_dmaWrData.value = data_b
    await RisingEdge(dut.clk)
    dut.io_dmaReq.value = 0
    dut.io_dmaWr.value = 0

    # MAC 读地址 0x0000 (计算侧, activeBuf=0 -> XOR bit15 with 0)
    # 物理地址 = 0x0000 (低半区) -> 应该读到 data_b
    mac_data = await mac_read_128(dut, 0x0000, slot=0)
    assert mac_data == data_b, (
        f"activeBuf=0, MAC 读 0x0000 应为低半区(data_b): {mac_data:#034x} != {data_b:#034x}"
    )

    # === 阶段 2: swap ===
    await advance_to_slot(dut, 7)  # 在任意时隙 swap
    dut.io_swap.value = 1
    await RisingEdge(dut.clk)
    dut.io_swap.value = 0
    await FallingEdge(dut.clk)
    assert int(dut.io_activeBuf.value) == 1, "swap 后 activeBuf 应为 1"

    # MAC 读地址 0x0000 (计算侧, activeBuf=1 -> XOR bit15 with 1)
    # 物理地址 = 0x8000 (高半区) -> 应该读到 data_a
    mac_data2 = await mac_read_128(dut, 0x0000, slot=0)
    assert mac_data2 == data_a, (
        f"activeBuf=1, MAC 读 0x0000 应为高半区(data_a): {mac_data2:#034x} != {data_a:#034x}"
    )

    dut._log.info("test_double_buffer_swap PASSED")


# ---------------------------------------------------------------------------
# 测试 5: 双缓冲隔离 — DMA 写半区 A, MAC 读半区 B 不受影响
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_double_buffer_isolation(dut):
    """DMA 写入一个半区, MAC 从另一个半区读取不同数据"""
    await reset_dut(dut)

    # activeBuf = 0:
    #   计算侧 addr=0x0010 -> phys bit15 XOR 0 -> 低半区 (buffer A)
    #   DMA 侧  addr=0x0010 -> phys bit15 XOR 1 -> 高半区 (buffer B)
    # 使用偏移 0x0010 (第 1 个 128-bit word 之后) 避免与前序测试冲突

    test_addr = 0x0010  # 字节地址 16, 即 word 1

    # 1) 先写 buffer A (计算侧): 使用 DMA 写物理低半区
    #    DMA 侧 addr=0x8010 (activeBuf=0): bit15=1 XOR 1=0 -> phys=0x0010 (低半区)
    buf_a_data = 0x11111111111111111111111111111111
    await advance_to_slot(dut, 5)
    dut.io_dmaReq.value = 1
    dut.io_dmaWr.value = 1
    dut.io_dmaAddr.value = 0x8010
    dut.io_dmaWrData.value = buf_a_data
    await RisingEdge(dut.clk)
    dut.io_dmaReq.value = 0
    dut.io_dmaWr.value = 0

    # 2) 写 buffer B (DMA 侧): DMA addr=0x0010 -> phys=0x8010 (高半区)
    dma_data = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
    await dma_write_128(dut, test_addr, dma_data)

    # 3) MAC 读 addr=0x0010 (计算侧 -> 低半区, buffer A)
    # 应该读到 buf_a_data, 不应被 DMA 写的 dma_data 影响
    mac_data = await mac_read_128(dut, test_addr, slot=0)
    assert mac_data == buf_a_data, (
        f"buffer A 应为 {buf_a_data:#034x}, 实际 {mac_data:#034x}"
    )

    # 4) DMA 读 addr=0x0010 (DMA 侧 -> 高半区, buffer B)
    # 应该读到 dma_data
    dma_read = await dma_read_128(dut, test_addr)
    assert dma_read == dma_data, (
        f"buffer B 应为 {dma_data:#034x}, 实际 {dma_read:#034x}"
    )

    dut._log.info("test_double_buffer_isolation PASSED")


# ---------------------------------------------------------------------------
# 测试 6: 任何周期最多一个 grant
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_no_dual_grant(dut):
    """所有端口同时请求, 验证任何周期最多一个 grant"""
    await reset_dut(dut)

    # 全部端口持续请求
    dut.io_macRdReq.value = 1
    dut.io_macRdAddr.value = 0
    dut.io_dmaReq.value = 1
    dut.io_dmaWr.value = 1
    dut.io_dmaAddr.value = 0
    dut.io_dmaWrData.value = 0
    dut.io_seqRdReq.value = 1
    dut.io_seqAddr.value = 0
    dut.io_dbgRdReq.value = 1
    dut.io_dbgRdAddr.value = 0

    for cycle in range(24):  # 3 个完整轮次
        await FallingEdge(dut.clk)
        mac_g = int(dut.io_macGrant.value)
        dma_g = int(dut.io_dmaGrant.value)
        seq_g = int(dut.io_seqGrant.value)
        dbg_g = int(dut.io_dbgGrant.value)
        total = mac_g + dma_g + seq_g + dbg_g
        slot = get_slot(dut)
        assert total <= 1, (
            f"slot {slot}, cycle {cycle}: 多个 grant! "
            f"mac={mac_g} dma={dma_g} seq={seq_g} dbg={dbg_g}"
        )
        # 也验证每个 slot 确实有一个 grant (因为所有端口都在请求)
        if slot in (0, 1, 2, 4):
            assert mac_g == 1, f"slot {slot}: 应有 MAC grant"
        elif slot in (3, 5):
            assert dma_g == 1, f"slot {slot}: 应有 DMA grant"
        elif slot == 6:
            # DMA 优先于 Seq
            assert dma_g == 1, f"slot {slot}: DMA 请求时应有 DMA grant"
        elif slot == 7:
            assert dbg_g == 1, f"slot {slot}: 应有 Debug grant"
        await RisingEdge(dut.clk)

    # 清除请求
    dut.io_macRdReq.value = 0
    dut.io_dmaReq.value = 0
    dut.io_dmaWr.value = 0
    dut.io_seqRdReq.value = 0
    dut.io_dbgRdReq.value = 0

    dut._log.info("test_no_dual_grant PASSED")
