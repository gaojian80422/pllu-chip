# test/cocotb_tests/test_riscv_sram.py
"""RiscvSramSim cocotb验证测试 (4个测试)

RTL端口 (来自RiscvSramSim.v, SpinalHDL生成, 1KB Sim配置):
  AXI-Lite输入:
    io_axi_aw_valid / io_axi_aw_payload_addr[9:0] / io_axi_aw_payload_prot[2:0]
    io_axi_w_valid  / io_axi_w_payload_data[31:0]  / io_axi_w_payload_strb[3:0]
    io_axi_b_ready
    io_axi_ar_valid / io_axi_ar_payload_addr[9:0]  / io_axi_ar_payload_prot[2:0]
    io_axi_r_ready
  AXI-Lite输出:
    io_axi_aw_ready / io_axi_w_ready
    io_axi_b_valid  / io_axi_b_payload_resp[1:0]
    io_axi_ar_ready
    io_axi_r_valid  / io_axi_r_payload_data[31:0]  / io_axi_r_payload_resp[1:0]
  时钟/复位:
    clk / reset  — 高有效复位

SRAM配置: 1KB Sim → 256个32位字，地址范围 0x000~0x3FC (步长4)
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from axi_helpers import axi_write, axi_read


# ---------------------------------------------------------------------------
# 本地复位辅助函数（reset高有效）
# ---------------------------------------------------------------------------
async def reset_dut(dut):
    """高有效复位：拉高reset 3周期后释放"""
    dut.reset.value = 1
    # 初始化AXI信号为安全状态
    dut.io_axi_aw_valid.value = 0
    dut.io_axi_aw_payload_addr.value = 0
    dut.io_axi_aw_payload_prot.value = 0
    dut.io_axi_w_valid.value = 0
    dut.io_axi_w_payload_data.value = 0
    dut.io_axi_w_payload_strb.value = 0
    dut.io_axi_b_ready.value = 0
    dut.io_axi_ar_valid.value = 0
    dut.io_axi_ar_payload_addr.value = 0
    dut.io_axi_ar_payload_prot.value = 0
    dut.io_axi_r_ready.value = 0
    for _ in range(3):
        await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def write_word(dut, addr, data, strb=0xF):
    """写SRAM字"""
    await axi_write(dut, addr, data, strb=strb, prefix="io_axi")


async def read_word(dut, addr):
    """读SRAM字，返回32位值"""
    return await axi_read(dut, addr, prefix="io_axi")


# ---------------------------------------------------------------------------
# 测试1: 写入3个不同地址→读回验证
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_write_read_back(dut):
    """写入3个不同地址→读回验证"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 写入3个地址
    test_cases = [
        (0x000, 0xDEADBEEF),
        (0x004, 0x12345678),
        (0x1FC, 0xCAFEBABE),
    ]
    for addr, data in test_cases:
        await write_word(dut, addr, data)

    # 读回验证
    for addr, expected in test_cases:
        val = await read_word(dut, addr)
        assert val == expected, \
            f"地址0x{addr:03X}读回错误: 期望=0x{expected:08X}, 实际=0x{val:08X}"


# ---------------------------------------------------------------------------
# 测试2: 字节选通写入
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_byte_strobe(dut):
    """先写0xFFFFFFFF，再用strb=0x1只写byte0为0xAA→读回应为0xFFFFFFAA"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    addr = 0x008

    # 步骤1: 写入全0xFF
    await write_word(dut, addr, 0xFFFFFFFF, strb=0xF)

    # 步骤2: 仅用strb=0x1写byte0为0xAA
    await write_word(dut, addr, 0x000000AA, strb=0x1)

    # 读回：byte0应为0xAA，其余字节保持0xFF
    val = await read_word(dut, addr)
    expected = 0xFFFFFFAA
    assert val == expected, \
        f"字节选通写后读回错误: 期望=0x{expected:08X}, 实际=0x{val:08X}"

    # 额外验证：只写高字节(strb=0x8)
    addr2 = 0x00C
    await write_word(dut, addr2, 0x11223344, strb=0xF)  # 先写全字
    await write_word(dut, addr2, 0xBB000000, strb=0x8)  # 只写byte3
    val2 = await read_word(dut, addr2)
    expected2 = 0xBB223344
    assert val2 == expected2, \
        f"高字节选通写后读回错误: 期望=0x{expected2:08X}, 实际=0x{val2:08X}"


# ---------------------------------------------------------------------------
# 测试3: 连续32个地址写读
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_sequential_addresses(dut):
    """连续32个地址写读，验证地址独立性"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    num = 32

    # 顺序写入32个字
    for i in range(num):
        addr = i * 4
        data = 0xA0000000 | (i << 8) | i
        await write_word(dut, addr, data)

    # 顺序读回验证
    for i in range(num):
        addr = i * 4
        expected = 0xA0000000 | (i << 8) | i
        val = await read_word(dut, addr)
        assert val == expected, \
            f"地址0x{addr:03X}连续写读错误: 期望=0x{expected:08X}, 实际=0x{val:08X}"


# ---------------------------------------------------------------------------
# 测试4: 最大地址边界读写 (1KB → max addr = 0x3FC)
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_boundary_address(dut):
    """最大地址边界读写: 1KB Sim配置, max word addr = 0x3FC"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 1KB = 1024字节，最后一个32位字地址为 1024-4 = 1020 = 0x3FC
    max_addr = 0x3FC

    # 写入最大地址
    await write_word(dut, max_addr, 0x12345678)
    val = await read_word(dut, max_addr)
    assert val == 0x12345678, \
        f"最大地址0x{max_addr:03X}读回错误: 期望=0x12345678, 实际=0x{val:08X}"

    # 同时验证第一个地址（addr=0）
    await write_word(dut, 0x000, 0xABCD1234)
    val0 = await read_word(dut, 0x000)
    assert val0 == 0xABCD1234, \
        f"地址0x000读回错误: 期望=0xABCD1234, 实际=0x{val0:08X}"

    # 确认最大地址不受影响
    val_again = await read_word(dut, max_addr)
    assert val_again == 0x12345678, \
        f"最大地址二次读回错误: 期望=0x12345678, 实际=0x{val_again:08X}"
