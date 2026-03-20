import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge

@cocotb.test()
async def test_r0_always_zero(dut):
    """R0 硬连线 0: 写 R0 后读仍为 0"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    await RisingEdge(dut.clk)
    # 写 R0 = 42
    dut.io_wen.value = 1
    dut.io_waddr.value = 0
    dut.io_wdata.value = 42
    await RisingEdge(dut.clk)
    dut.io_wen.value = 0
    # 读 R0
    dut.io_raddr1.value = 0
    await RisingEdge(dut.clk)
    assert dut.io_rdata1.value.to_signed() == 0, f"R0 should be 0, got {dut.io_rdata1.value.to_signed()}"

@cocotb.test()
async def test_read_write(dut):
    """写 R3=42 → 读 R3=42"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    await RisingEdge(dut.clk)
    dut.io_wen.value = 1
    dut.io_waddr.value = 3
    dut.io_wdata.value = 42
    await RisingEdge(dut.clk)
    dut.io_wen.value = 0
    dut.io_raddr1.value = 3
    await RisingEdge(dut.clk)
    val = dut.io_rdata1.value.to_signed()
    assert val == 42, f"R3 should be 42, got {val}"

@cocotb.test()
async def test_two_read_ports(dut):
    """同时读 R1 和 R2"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    await RisingEdge(dut.clk)
    # 写 R1=10
    dut.io_wen.value = 1
    dut.io_waddr.value = 1
    dut.io_wdata.value = 10
    await RisingEdge(dut.clk)
    # 写 R2=20
    dut.io_waddr.value = 2
    dut.io_wdata.value = 20
    await RisingEdge(dut.clk)
    dut.io_wen.value = 0
    # 同时读
    dut.io_raddr1.value = 1
    dut.io_raddr2.value = 2
    await RisingEdge(dut.clk)
    assert dut.io_rdata1.value.to_signed() == 10
    assert dut.io_rdata2.value.to_signed() == 20

@cocotb.test()
async def test_negative_values(dut):
    """负数读写"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    await RisingEdge(dut.clk)
    dut.io_wen.value = 1
    dut.io_waddr.value = 5
    dut.io_wdata.value = (-100) & 0xFFFF  # 16-bit 二进制补码
    await RisingEdge(dut.clk)
    dut.io_wen.value = 0
    dut.io_raddr1.value = 5
    await RisingEdge(dut.clk)
    val = dut.io_rdata1.value.to_signed()
    assert val == -100, f"R5 should be -100, got {val}"
