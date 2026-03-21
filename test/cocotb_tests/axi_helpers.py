# test/cocotb_tests/axi_helpers.py
"""AxiLite4 cocotb测试共用辅助函数"""
import cocotb
from cocotb.triggers import RisingEdge


async def reset_dut(dut):
    """通用复位：拉低resetn 3周期"""
    dut.resetn.value = 0
    for _ in range(3):
        await RisingEdge(dut.clk)
    dut.resetn.value = 1
    await RisingEdge(dut.clk)


async def axi_write(dut, addr, data, strb=0xF, prefix="io_axi", timeout=1000):
    """AxiLite4写事务，prefix可调适配不同DUT信号名"""
    aw_valid = getattr(dut, f"{prefix}_aw_valid")
    aw_addr  = getattr(dut, f"{prefix}_aw_payload_addr")
    aw_ready = getattr(dut, f"{prefix}_aw_ready")
    w_valid  = getattr(dut, f"{prefix}_w_valid")
    w_data   = getattr(dut, f"{prefix}_w_payload_data")
    w_strb   = getattr(dut, f"{prefix}_w_payload_strb")
    w_ready  = getattr(dut, f"{prefix}_w_ready")
    b_valid  = getattr(dut, f"{prefix}_b_valid")
    b_ready  = getattr(dut, f"{prefix}_b_ready")

    aw_valid.value = 1
    aw_addr.value = addr
    w_valid.value = 1
    w_data.value = data
    w_strb.value = strb
    b_ready.value = 1
    for _ in range(timeout):
        await RisingEdge(dut.clk)
        if int(aw_ready.value) and int(w_ready.value):
            break
    else:
        raise TimeoutError(f"axi_write AW/W handshake timeout after {timeout} cycles")
    aw_valid.value = 0
    w_valid.value = 0
    for _ in range(timeout):
        await RisingEdge(dut.clk)
        if int(b_valid.value):
            break
    else:
        raise TimeoutError(f"axi_write B response timeout after {timeout} cycles")
    await RisingEdge(dut.clk)


async def axi_read(dut, addr, prefix="io_axi", timeout=1000):
    """AxiLite4读事务"""
    ar_valid = getattr(dut, f"{prefix}_ar_valid")
    ar_addr  = getattr(dut, f"{prefix}_ar_payload_addr")
    ar_ready = getattr(dut, f"{prefix}_ar_ready")
    r_valid  = getattr(dut, f"{prefix}_r_valid")
    r_data   = getattr(dut, f"{prefix}_r_payload_data")
    r_ready  = getattr(dut, f"{prefix}_r_ready")

    ar_valid.value = 1
    ar_addr.value = addr
    r_ready.value = 1
    for _ in range(timeout):
        await RisingEdge(dut.clk)
        if int(ar_ready.value):
            break
    else:
        raise TimeoutError(f"axi_read AR handshake timeout after {timeout} cycles")
    ar_valid.value = 0
    for _ in range(timeout):
        await RisingEdge(dut.clk)
        if int(r_valid.value):
            break
    else:
        raise TimeoutError(f"axi_read R response timeout after {timeout} cycles")
    data = int(r_data.value)
    await RisingEdge(dut.clk)
    return data
