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


async def axi_write(dut, addr, data, strb=0xF, prefix="io_axi"):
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
    while True:
        await RisingEdge(dut.clk)
        if int(aw_ready.value) and int(w_ready.value):
            break
    aw_valid.value = 0
    w_valid.value = 0
    while not int(b_valid.value):
        await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)


async def axi_read(dut, addr, prefix="io_axi"):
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
    while True:
        await RisingEdge(dut.clk)
        if int(ar_ready.value):
            break
    ar_valid.value = 0
    while not int(r_valid.value):
        await RisingEdge(dut.clk)
    data = int(r_data.value)
    await RisingEdge(dut.clk)
    return data
