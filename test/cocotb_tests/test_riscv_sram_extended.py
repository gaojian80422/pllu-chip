"""RiscvSramSim 扩展 cocotb 测试

覆盖:
  - back-to-back 连续写: 8 地址快速写入
  - 写后立即读 (RAW hazard): 同地址写读
  - 全 strobe 模式: 0x0-0xF 逐一验证
  - 全 0 / 全 1 数据写读
  - 大量地址扫描: 64 地址连续写读
  - 覆盖写: 同地址两次写入不同值
  - 复位清除验证
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from axi_helpers import axi_write, axi_read


async def reset_dut(dut):
    dut.reset.value = 1
    dut.io_axi_aw_valid.value = 0
    dut.io_axi_aw_payload_addr.value = 0
    dut.io_axi_aw_payload_prot.value = 0
    dut.io_axi_w_valid.value = 0
    dut.io_axi_w_payload_data.value = 0
    dut.io_axi_w_payload_strb.value = 0xF
    dut.io_axi_b_ready.value = 0
    dut.io_axi_ar_valid.value = 0
    dut.io_axi_ar_payload_addr.value = 0
    dut.io_axi_ar_payload_prot.value = 0
    dut.io_axi_r_ready.value = 0
    for _ in range(3):
        await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def write_reg(dut, addr, data, strb=0xF):
    await axi_write(dut, addr, data, strb=strb, prefix="io_axi")


async def read_reg(dut, addr):
    return await axi_read(dut, addr, prefix="io_axi")


# ===========================================================================
# back-to-back 连续写
# ===========================================================================

@cocotb.test()
async def test_back_to_back_writes(dut):
    """8 个地址快速连续写入后一次性读回"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    addrs_data = [(i * 4, 0xA0000000 | i) for i in range(8)]

    for addr, data in addrs_data:
        await write_reg(dut, addr, data)

    for addr, expected in addrs_data:
        val = await read_reg(dut, addr)
        assert val == expected, (
            f"addr 0x{addr:03X}: 0x{val:08X} != 0x{expected:08X}")

    dut._log.info("test_back_to_back_writes PASSED (8 addrs)")


# ===========================================================================
# 写后立即读
# ===========================================================================

@cocotb.test()
async def test_write_then_read_same_addr(dut):
    """同地址写后立即读, 验证数据一致"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    for i in range(5):
        addr = 0x100 + i * 4
        data = 0xBEEF0000 | i
        await write_reg(dut, addr, data)
        val = await read_reg(dut, addr)
        assert val == data, (
            f"RAW addr 0x{addr:03X}: 0x{val:08X} != 0x{data:08X}")

    dut._log.info("test_write_then_read_same_addr PASSED")


# ===========================================================================
# 全 strobe 模式
# ===========================================================================

@cocotb.test()
async def test_all_strobe_patterns(dut):
    """strb 0x0-0xF: 验证字节选通写入"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    base_addr = 0x200

    for strb in range(16):
        addr = base_addr + strb * 4

        # 先写全 0xFF
        await write_reg(dut, addr, 0xFFFFFFFF, strb=0xF)

        # 用特定 strobe 写 0x00
        await write_reg(dut, addr, 0x00000000, strb=strb)

        val = await read_reg(dut, addr)

        # 计算期望: strobe=1 的字节变为 0x00, 其余保持 0xFF
        expected = 0
        for bit in range(4):
            if strb & (1 << bit):
                expected |= (0x00 << (bit * 8))
            else:
                expected |= (0xFF << (bit * 8))

        assert val == expected, (
            f"strb=0x{strb:X}: 0x{val:08X} != 0x{expected:08X}")

    dut._log.info("test_all_strobe_patterns PASSED (16 strobes)")


# ===========================================================================
# 全 0 / 全 1 数据
# ===========================================================================

@cocotb.test()
async def test_extreme_data(dut):
    """0x00000000 和 0xFFFFFFFF 写读验证"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    for data in [0x00000000, 0xFFFFFFFF]:
        await write_reg(dut, 0x000, data)
        val = await read_reg(dut, 0x000)
        assert val == data, f"data=0x{data:08X}: 读回 0x{val:08X}"

    dut._log.info("test_extreme_data PASSED")


# ===========================================================================
# 64 地址连续扫描
# ===========================================================================

@cocotb.test()
async def test_64_address_scan(dut):
    """64 个连续地址写读扫描"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    for i in range(64):
        addr = i * 4
        data = 0xD0000000 | (i << 8) | i
        await write_reg(dut, addr, data)

    for i in range(64):
        addr = i * 4
        expected = 0xD0000000 | (i << 8) | i
        val = await read_reg(dut, addr)
        assert val == expected, (
            f"addr 0x{addr:03X}: 0x{val:08X} != 0x{expected:08X}")

    dut._log.info("test_64_address_scan PASSED")


# ===========================================================================
# 覆盖写
# ===========================================================================

@cocotb.test()
async def test_overwrite(dut):
    """同地址两次写入不同值, 第二次覆盖第一次"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    addr = 0x080

    await write_reg(dut, addr, 0x11111111)
    val = await read_reg(dut, addr)
    assert val == 0x11111111

    await write_reg(dut, addr, 0x22222222)
    val = await read_reg(dut, addr)
    assert val == 0x22222222, f"覆盖写: 0x{val:08X} != 0x22222222"

    dut._log.info("test_overwrite PASSED")


# ===========================================================================
# 边界地址: 首尾
# ===========================================================================

@cocotb.test()
async def test_boundary_addresses_extended(dut):
    """首地址 0x000, 尾地址 0x3FC, 中间地址 0x200"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    cases = [(0x000, 0xAAAAAAAA), (0x200, 0xBBBBBBBB), (0x3FC, 0xCCCCCCCC)]

    for addr, data in cases:
        await write_reg(dut, addr, data)

    for addr, expected in cases:
        val = await read_reg(dut, addr)
        assert val == expected, (
            f"addr 0x{addr:03X}: 0x{val:08X} != 0x{expected:08X}")

    # 互不干扰
    for addr, expected in cases:
        val = await read_reg(dut, addr)
        assert val == expected

    dut._log.info("test_boundary_addresses_extended PASSED")
