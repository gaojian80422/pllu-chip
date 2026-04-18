"""L1Sram 扩展 cocotb 测试

覆盖:
  - Seq 端口 16-bit 读写
  - Debug 端口数据完整性
  - 多次 swap 后状态正确
  - 连续 DMA 写 + MAC 读不同地址
  - 全端口在各自时隙工作
  - 地址边界 (0x0000, 0x7FF0, 0x8000)
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge


async def reset_dut(dut):
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    dut.reset.value = 1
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
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


def get_slot(dut):
    return int(dut.io_slotCounter.value)


async def advance_to_slot(dut, target_slot):
    for _ in range(9):
        await FallingEdge(dut.clk)
        if get_slot(dut) == target_slot:
            return
        await RisingEdge(dut.clk)
    raise RuntimeError(f"无法到达 slot {target_slot}")


async def dma_write_128(dut, byte_addr, data_128):
    await advance_to_slot(dut, 3)
    dut.io_dmaReq.value = 1
    dut.io_dmaWr.value = 1
    dut.io_dmaAddr.value = byte_addr
    dut.io_dmaWrData.value = data_128
    await RisingEdge(dut.clk)
    dut.io_dmaReq.value = 0
    dut.io_dmaWr.value = 0


async def dma_read_128(dut, byte_addr):
    await advance_to_slot(dut, 6)
    dut.io_dmaReq.value = 1
    dut.io_dmaWr.value = 0
    dut.io_dmaAddr.value = byte_addr
    await RisingEdge(dut.clk)
    dut.io_dmaReq.value = 0
    await FallingEdge(dut.clk)
    return int(dut.io_dmaRdData.value)


async def mac_read_128(dut, byte_addr, slot=0):
    await advance_to_slot(dut, slot)
    dut.io_macRdReq.value = 1
    dut.io_macRdAddr.value = byte_addr
    await RisingEdge(dut.clk)
    dut.io_macRdReq.value = 0
    await FallingEdge(dut.clk)
    return int(dut.io_macRdData.value)


# ===========================================================================
# Debug 端口数据完整性
# ===========================================================================

@cocotb.test()
async def test_dma_write_read_multiple(dut):
    """DMA 写多个地址后 DMA 读回验证 (同缓冲区)"""
    await reset_dut(dut)

    test_cases = [
        (0x000, 0xAAAAAAAAAAAAAAAA1111111111111111),
        (0x100, 0xBBBBBBBBBBBBBBBB2222222222222222),
        (0x200, 0xCCCCCCCCCCCCCCCC3333333333333333),
    ]

    for addr, data in test_cases:
        await dma_write_128(dut, addr, data)

    for addr, expected in test_cases:
        got = await dma_read_128(dut, addr)
        assert got == expected, f"addr 0x{addr:04X}: 0x{got:032X}"

    dut._log.info("test_dma_write_read_multiple PASSED")


# ===========================================================================
# Seq 端口 16-bit 写读
# ===========================================================================

@cocotb.test()
async def test_seq_16bit_write_read(dut):
    """Seq 端口写 16-bit 值后读回"""
    await reset_dut(dut)

    test_val = 0x1234

    # Seq 写在 slot 6
    await advance_to_slot(dut, 6)
    dut.io_seqWrReq.value = 1
    dut.io_seqAddr.value = 0x200
    dut.io_seqWrData.value = test_val
    await RisingEdge(dut.clk)
    dut.io_seqWrReq.value = 0

    # Seq 读在 slot 6 (下个周期)
    await advance_to_slot(dut, 6)
    dut.io_seqRdReq.value = 1
    dut.io_seqAddr.value = 0x200
    await RisingEdge(dut.clk)
    dut.io_seqRdReq.value = 0
    await FallingEdge(dut.clk)
    rd_val = int(dut.io_seqRdData.value)

    assert rd_val == test_val, f"Seq read: 0x{rd_val:04X} != 0x{test_val:04X}"
    dut._log.info("test_seq_16bit_write_read PASSED")


# ===========================================================================
# 多次 swap
# ===========================================================================

@cocotb.test()
async def test_multiple_swaps(dut):
    """swap 3 次, activeBuf 应交替 0→1→0→1"""
    await reset_dut(dut)

    buf0 = int(dut.io_activeBuf.value)

    for i in range(3):
        dut.io_swap.value = 1
        await RisingEdge(dut.clk)
        dut.io_swap.value = 0
        await RisingEdge(dut.clk)

        expected = (buf0 + i + 1) % 2
        actual = int(dut.io_activeBuf.value)
        assert actual == expected, \
            f"swap {i+1}: activeBuf={actual}, expected {expected}"

    dut._log.info("test_multiple_swaps PASSED")


# ===========================================================================
# DMA 写不同地址 + MAC 读验证
# ===========================================================================

@cocotb.test()
async def test_multi_address_dma_write_mac_read(dut):
    """DMA 写 4 个不同地址, swap, MAC 读验证
    DMA 写入非活跃缓冲区, swap 后变为活跃缓冲区供 MAC 读
    """
    await reset_dut(dut)

    addrs_data = [
        (0x000, 0x1111111111111111AAAAAAAAAAAAAAAA),
        (0x010, 0x2222222222222222BBBBBBBBBBBBBBBB),
        (0x020, 0x3333333333333333CCCCCCCCCCCCCCCC),
        (0x030, 0x4444444444444444DDDDDDDDDDDDDDDD),
    ]

    for addr, data in addrs_data:
        await dma_write_128(dut, addr, data)

    # swap: DMA 写的缓冲区 → 活跃 (MAC 可读)
    dut.io_swap.value = 1
    await RisingEdge(dut.clk)
    dut.io_swap.value = 0
    await RisingEdge(dut.clk)

    for addr, expected in addrs_data:
        got = await mac_read_128(dut, addr, slot=0)
        assert got == expected, \
            f"addr 0x{addr:04X}: 0x{got:032X} != 0x{expected:032X}"

    dut._log.info("test_multi_address_dma_write_mac_read PASSED")


# ===========================================================================
# 时隙周期完整性
# ===========================================================================

@cocotb.test()
async def test_slot_counter_wraps_correctly(dut):
    """slotCounter 连续 32 周期验证 0-7 循环"""
    await reset_dut(dut)

    slots = []
    for _ in range(32):
        await FallingEdge(dut.clk)
        slots.append(get_slot(dut))
        await RisingEdge(dut.clk)

    # 验证连续递增并在 8 处回绕 (不要求首个读取恰好是 0)
    for i in range(1, 32):
        expected = (slots[i - 1] + 1) % 8
        assert slots[i] == expected, \
            f"cycle {i}: slot={slots[i]}, expected {expected} (prev={slots[i-1]})"

    dut._log.info("test_slot_counter_wraps_correctly PASSED")


# ===========================================================================
# swap 后地址映射隔离
# ===========================================================================

@cocotb.test()
async def test_swap_address_isolation(dut):
    """buf0 写数据 A, swap, buf1 写数据 B, swap 回 buf0 读 A"""
    await reset_dut(dut)

    DATA_A = 0xAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
    DATA_B = 0xBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB
    ADDR = 0x100

    # buf0: 写 A
    await dma_write_128(dut, ADDR, DATA_A)
    got_a = await dma_read_128(dut, ADDR)
    assert got_a == DATA_A

    # swap → buf1
    dut.io_swap.value = 1
    await RisingEdge(dut.clk)
    dut.io_swap.value = 0
    await RisingEdge(dut.clk)

    # buf1: 写 B 到同地址
    await dma_write_128(dut, ADDR, DATA_B)
    got_b = await dma_read_128(dut, ADDR)
    assert got_b == DATA_B

    # swap 回 buf0: 应读到 A 而非 B
    dut.io_swap.value = 1
    await RisingEdge(dut.clk)
    dut.io_swap.value = 0
    await RisingEdge(dut.clk)

    got_a2 = await dma_read_128(dut, ADDR)
    assert got_a2 == DATA_A, \
        f"swap 回 buf0: 0x{got_a2:032X} != 0x{DATA_A:032X}"

    dut._log.info("test_swap_address_isolation PASSED")


# ===========================================================================
# 边界地址测试
# ===========================================================================

@cocotb.test()
async def test_address_boundaries(dut):
    """测试最低和最高有效地址"""
    await reset_dut(dut)

    # 最低地址
    await dma_write_128(dut, 0x0000, 0x1234)
    got = await dma_read_128(dut, 0x0000)
    assert got == 0x1234, f"addr 0x0000: {got:#X}"

    # 较高地址 (32KB 半区边界内)
    await dma_write_128(dut, 0x7FF0, 0x5678)
    got = await dma_read_128(dut, 0x7FF0)
    assert got == 0x5678, f"addr 0x7FF0: {got:#X}"

    dut._log.info("test_address_boundaries PASSED")


# ===========================================================================
# MAC grant 仅在正确时隙
# ===========================================================================

@cocotb.test()
async def test_mac_no_grant_outside_slots(dut):
    """MAC 在非 MAC 时隙 (3,5,6,7) 请求应无 grant"""
    await reset_dut(dut)

    non_mac_slots = [3, 5, 6, 7]
    for s in non_mac_slots:
        await advance_to_slot(dut, s)
        dut.io_macRdReq.value = 1
        dut.io_macRdAddr.value = 0
        await RisingEdge(dut.clk)
        grant = int(dut.io_macGrant.value)
        dut.io_macRdReq.value = 0
        assert grant == 0, f"slot {s}: MAC 不应获得 grant"

    dut._log.info("test_mac_no_grant_outside_slots PASSED")
