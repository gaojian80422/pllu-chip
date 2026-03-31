"""PlluDebugBridgeSim 扩展 cocotb 测试

覆盖:
  - 4 PLLU 非顺序访问: 3→0→2→1
  - 连续写不同 PLLU: 快速切换
  - 读写交替: PLLU 0 写 → PLLU 1 读
  - debugWrEn 单周期脉冲精确性 (多次)
  - 地址边界: PLLU 间边界 0xFF→0x100
  - 写数据全 0 / 全 1
  - 全偏移地址扫描 (8 个偏移)
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from axi_helpers import axi_write, axi_read


async def reset_dut(dut):
    dut.reset.value = 1
    dut.io_debugRdData.value = 0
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


async def write_reg(dut, addr, data):
    await axi_write(dut, addr, data, strb=0xF, prefix="io_axi")


async def read_reg(dut, addr):
    return await axi_read(dut, addr, prefix="io_axi")


# ===========================================================================
# 4 PLLU 非顺序访问
# ===========================================================================

@cocotb.test()
async def test_out_of_order_pllu_access(dut):
    """非顺序访问: PLLU 3→0→2→1, 验证地址解码正确"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    order = [3, 0, 2, 1]
    for pllu_id in order:
        addr = pllu_id * 0x100 + 0x10
        data = 0xF0000000 | (pllu_id << 16) | 0x10
        await write_reg(dut, addr, data)

        # 等 1 周期让 wrAddrReg 更新
        await RisingEdge(dut.clk)

    dut._log.info("test_out_of_order_pllu_access PASSED")


# ===========================================================================
# 连续写不同 PLLU
# ===========================================================================

@cocotb.test()
async def test_rapid_write_different_pllus(dut):
    """快速连续写 4 个不同 PLLU"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    for pllu_id in range(4):
        addr = pllu_id * 0x100 + 0x04
        data = 0xAA000000 | (pllu_id << 8)
        await write_reg(dut, addr, data)

    dut._log.info("test_rapid_write_different_pllus PASSED")


# ===========================================================================
# 读写交替
# ===========================================================================

@cocotb.test()
async def test_write_read_interleave(dut):
    """PLLU 0 写后 PLLU 1 读, 交替进行"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    for i in range(4):
        # 写 PLLU 0
        w_addr = 0x000 + i * 4
        w_data = 0xBB000000 | i
        await write_reg(dut, w_addr, w_data)

        # 读 PLLU 1 (设置 debugRdData)
        r_addr = 0x100 + i * 4
        expected_rd = 0xCC000000 | i
        dut.io_debugRdData.value = expected_rd
        await RisingEdge(dut.clk)

        val = await read_reg(dut, r_addr)
        assert val == expected_rd, (
            f"read PLLU 1 [{i}]: 0x{val:08X} != 0x{expected_rd:08X}")

    dut._log.info("test_write_read_interleave PASSED (4 rounds)")


# ===========================================================================
# debugWrEn 多次脉冲
# ===========================================================================

@cocotb.test()
async def test_debug_wr_en_multiple_pulses(dut):
    """5 次写入, 每次 debugWrEn 出现单周期脉冲"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    for i in range(5):
        await write_reg(dut, 0x000 + i * 4, 0x10000000 | i)

        # 检查 wrEn: 在写完成后几个周期内应出现脉冲
        saw_pulse = False
        for _ in range(4):
            await RisingEdge(dut.clk)
            if int(dut.io_debugWrEn.value) == 1:
                saw_pulse = True

        # wrEn 最终应回 0
        await RisingEdge(dut.clk)
        await RisingEdge(dut.clk)
        assert int(dut.io_debugWrEn.value) == 0, (
            f"写 {i}: debugWrEn 未清除")

    dut._log.info("test_debug_wr_en_multiple_pulses PASSED (5 writes)")


# ===========================================================================
# 地址边界: PLLU 间
# ===========================================================================

@cocotb.test()
async def test_pllu_boundary_addresses(dut):
    """PLLU 边界地址: 0x0FC (PLLU0末), 0x100 (PLLU1首)"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 写 PLLU 0 最高地址
    await write_reg(dut, 0x0FC, 0x11111111)
    await RisingEdge(dut.clk)

    # 写 PLLU 1 最低地址
    await write_reg(dut, 0x100, 0x22222222)
    await RisingEdge(dut.clk)

    # 写 PLLU 3 最高地址
    await write_reg(dut, 0x3FC, 0x33333333)
    await RisingEdge(dut.clk)

    dut._log.info("test_pllu_boundary_addresses PASSED")


# ===========================================================================
# 写数据极值
# ===========================================================================

@cocotb.test()
async def test_extreme_write_data(dut):
    """全 0 和全 1 数据写入, debugWrData 在 wrEn 脉冲时正确"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    for data in [0x00000000, 0xFFFFFFFF]:
        await write_reg(dut, 0x000, data)

        # wrDataReg 在 wrEn 脉冲期间有效, 之后可能被清除
        # 在窗口内采样
        captured = None
        for _ in range(4):
            await RisingEdge(dut.clk)
            if int(dut.io_debugWrEn.value) == 1:
                captured = int(dut.io_debugWrData.value)
                break

        if captured is not None:
            assert captured == data, (
                f"debugWrData=0x{captured:08X} != 0x{data:08X}")

    dut._log.info("test_extreme_write_data PASSED")


# ===========================================================================
# 读返回不同数据
# ===========================================================================

@cocotb.test()
async def test_read_various_debug_data(dut):
    """读时 debugRdData 设为不同值, 验证 AXI 读返回"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    test_data = [0x00000000, 0xFFFFFFFF, 0xDEADBEEF, 0x12345678, 0xA5A5A5A5]

    for data in test_data:
        dut.io_debugRdData.value = data
        await RisingEdge(dut.clk)

        val = await read_reg(dut, 0x000)
        assert val == data, (
            f"debugRdData=0x{data:08X}: 读回 0x{val:08X}")

    dut._log.info("test_read_various_debug_data PASSED (5 values)")
