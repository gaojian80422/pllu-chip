"""Axi4ToAxiLite4 扩展 cocotb 测试 (纯组合逻辑适配器)

覆盖:
  - 全 0 / 全 1 数据透传
  - 多种 strobe 模式透传
  - prot 字段固定为 0 验证
  - 所有 4 种 response code 透传
  - ready 信号双向透传
  - 连续 10 次写读往返
  - 地址全范围: 低位和高位
"""
import cocotb
from cocotb.triggers import Timer


def set_idle(dut):
    """清除所有 valid 信号"""
    dut.io_axi4_aw_valid.value = 0
    dut.io_axi4_w_valid.value = 0
    dut.io_axi4_b_ready.value = 0
    dut.io_axi4_ar_valid.value = 0
    dut.io_axi4_r_ready.value = 0
    dut.io_axil_aw_ready.value = 0
    dut.io_axil_w_ready.value = 0
    dut.io_axil_b_valid.value = 0
    dut.io_axil_b_payload_resp.value = 0
    dut.io_axil_ar_ready.value = 0
    dut.io_axil_r_valid.value = 0
    dut.io_axil_r_payload_data.value = 0
    dut.io_axil_r_payload_resp.value = 0


# ===========================================================================
# 全 0 / 全 1 数据
# ===========================================================================

@cocotb.test()
async def test_extreme_data_values(dut):
    """0x00000000 和 0xFFFFFFFF 数据写透传"""
    set_idle(dut)

    for data in [0x00000000, 0xFFFFFFFF]:
        dut.io_axi4_aw_valid.value = 1
        dut.io_axi4_aw_payload_addr.value = 0x1000
        dut.io_axi4_w_valid.value = 1
        dut.io_axi4_w_payload_data.value = data
        dut.io_axi4_w_payload_strb.value = 0xF

        await Timer(1, unit="ns")

        assert int(dut.io_axil_aw_valid.value) == 1
        assert int(dut.io_axil_w_valid.value) == 1
        assert int(dut.io_axil_w_payload_data.value) == data, (
            f"data=0x{data:08X}: axil=0x{int(dut.io_axil_w_payload_data.value):08X}")

    set_idle(dut)
    dut._log.info("test_extreme_data_values PASSED")


# ===========================================================================
# 多种 strobe 模式
# ===========================================================================

@cocotb.test()
async def test_strobe_patterns(dut):
    """strb 字段直接透传: 0x0-0xF 全部模式"""
    set_idle(dut)

    dut.io_axi4_w_valid.value = 1
    dut.io_axi4_w_payload_data.value = 0xAABBCCDD

    for strb in range(16):
        dut.io_axi4_w_payload_strb.value = strb
        await Timer(1, unit="ns")
        assert int(dut.io_axil_w_payload_strb.value) == strb, (
            f"strb={strb}: axil={int(dut.io_axil_w_payload_strb.value)}")

    set_idle(dut)
    dut._log.info("test_strobe_patterns PASSED (16 patterns)")


# ===========================================================================
# prot 固定为 0
# ===========================================================================

@cocotb.test()
async def test_prot_field_zero(dut):
    """axil_aw_prot 和 axil_ar_prot 始终为 0"""
    set_idle(dut)

    # 写通道
    dut.io_axi4_aw_valid.value = 1
    dut.io_axi4_aw_payload_addr.value = 0x2000
    await Timer(1, unit="ns")
    assert int(dut.io_axil_aw_payload_prot.value) == 0, "aw prot 应为 0"

    # 读通道
    dut.io_axi4_ar_valid.value = 1
    dut.io_axi4_ar_payload_addr.value = 0x3000
    await Timer(1, unit="ns")
    assert int(dut.io_axil_ar_payload_prot.value) == 0, "ar prot 应为 0"

    set_idle(dut)
    dut._log.info("test_prot_field_zero PASSED")


# ===========================================================================
# 4 种 response code 透传
# ===========================================================================

@cocotb.test()
async def test_response_code_passthrough(dut):
    """B response 和 R response 所有 4 种 code 透传"""
    set_idle(dut)

    for resp_code in [0, 1, 2, 3]:  # OKAY, EXOKAY, SLVERR, DECERR
        # B response
        dut.io_axil_b_valid.value = 1
        dut.io_axil_b_payload_resp.value = resp_code
        await Timer(1, unit="ns")
        assert int(dut.io_axi4_b_payload_resp.value) == resp_code, (
            f"B resp={resp_code}: axi4={int(dut.io_axi4_b_payload_resp.value)}")

        # R response
        dut.io_axil_r_valid.value = 1
        dut.io_axil_r_payload_resp.value = resp_code
        await Timer(1, unit="ns")
        assert int(dut.io_axi4_r_payload_resp.value) == resp_code, (
            f"R resp={resp_code}: axi4={int(dut.io_axi4_r_payload_resp.value)}")

    set_idle(dut)
    dut._log.info("test_response_code_passthrough PASSED (4 codes)")


# ===========================================================================
# ready 信号双向透传
# ===========================================================================

@cocotb.test()
async def test_ready_signal_passthrough(dut):
    """ready 信号在两个方向透传"""
    set_idle(dut)

    # axil aw_ready → axi4 aw_ready
    dut.io_axil_aw_ready.value = 1
    await Timer(1, unit="ns")
    assert int(dut.io_axi4_aw_ready.value) == 1
    dut.io_axil_aw_ready.value = 0
    await Timer(1, unit="ns")
    assert int(dut.io_axi4_aw_ready.value) == 0

    # axil w_ready → axi4 w_ready
    dut.io_axil_w_ready.value = 1
    await Timer(1, unit="ns")
    assert int(dut.io_axi4_w_ready.value) == 1
    dut.io_axil_w_ready.value = 0
    await Timer(1, unit="ns")
    assert int(dut.io_axi4_w_ready.value) == 0

    # axi4 b_ready → axil b_ready
    dut.io_axi4_b_ready.value = 1
    await Timer(1, unit="ns")
    assert int(dut.io_axil_b_ready.value) == 1

    # axil ar_ready → axi4 ar_ready
    dut.io_axil_ar_ready.value = 1
    await Timer(1, unit="ns")
    assert int(dut.io_axi4_ar_ready.value) == 1

    # axi4 r_ready → axil r_ready
    dut.io_axi4_r_ready.value = 1
    await Timer(1, unit="ns")
    assert int(dut.io_axil_r_ready.value) == 1

    set_idle(dut)
    dut._log.info("test_ready_signal_passthrough PASSED")


# ===========================================================================
# 连续 10 次地址透传
# ===========================================================================

@cocotb.test()
async def test_sequential_address_passthrough(dut):
    """10 个不同地址连续写透传"""
    set_idle(dut)

    dut.io_axi4_aw_valid.value = 1
    dut.io_axi4_w_valid.value = 1
    dut.io_axi4_w_payload_strb.value = 0xF

    for i in range(10):
        addr = 0x80000000 + i * 4
        data = 0xA0000000 | i
        dut.io_axi4_aw_payload_addr.value = addr
        dut.io_axi4_w_payload_data.value = data
        await Timer(1, unit="ns")

        assert int(dut.io_axil_aw_payload_addr.value) == addr, (
            f"addr[{i}]: 0x{int(dut.io_axil_aw_payload_addr.value):08X} != 0x{addr:08X}")
        assert int(dut.io_axil_w_payload_data.value) == data

    set_idle(dut)
    dut._log.info("test_sequential_address_passthrough PASSED (10 addrs)")


# ===========================================================================
# 读数据透传
# ===========================================================================

@cocotb.test()
async def test_read_data_passthrough(dut):
    """axil R 数据透传到 axi4"""
    set_idle(dut)

    test_data = [0x00000000, 0xFFFFFFFF, 0xDEADBEEF, 0x12345678, 0xA5A5A5A5]

    for data in test_data:
        dut.io_axil_r_valid.value = 1
        dut.io_axil_r_payload_data.value = data
        dut.io_axil_r_payload_resp.value = 0
        await Timer(1, unit="ns")

        assert int(dut.io_axi4_r_payload_data.value) == data, (
            f"R data: 0x{int(dut.io_axi4_r_payload_data.value):08X} != 0x{data:08X}")
        assert int(dut.io_axi4_r_valid.value) == 1

    set_idle(dut)
    dut._log.info("test_read_data_passthrough PASSED (5 values)")


# ===========================================================================
# 地址全范围
# ===========================================================================

@cocotb.test()
async def test_address_full_range(dut):
    """地址低位和高位: 0x00000000, 0x00000004, 0x7FFFFFFC, 0xFFFFFFFC"""
    set_idle(dut)

    addrs = [0x00000000, 0x00000004, 0x7FFFFFFC, 0xFFFFFFFC, 0x80000000]

    for addr in addrs:
        # 写地址
        dut.io_axi4_aw_valid.value = 1
        dut.io_axi4_aw_payload_addr.value = addr
        await Timer(1, unit="ns")
        assert int(dut.io_axil_aw_payload_addr.value) == addr, (
            f"aw addr: 0x{int(dut.io_axil_aw_payload_addr.value):08X} != 0x{addr:08X}")

        # 读地址
        dut.io_axi4_ar_valid.value = 1
        dut.io_axi4_ar_payload_addr.value = addr
        await Timer(1, unit="ns")
        assert int(dut.io_axil_ar_payload_addr.value) == addr, (
            f"ar addr: 0x{int(dut.io_axil_ar_payload_addr.value):08X} != 0x{addr:08X}")

    set_idle(dut)
    dut._log.info("test_address_full_range PASSED (5 addrs)")
