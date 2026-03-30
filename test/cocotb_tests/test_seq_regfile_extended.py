"""SeqRegFile 扩展 cocotb 测试

覆盖:
  - 全 16 寄存器 (R0-R15) 写读 (R0 不可写)
  - 边界值: 0x7FFF, 0x8000, 0xFFFF, 0x0000
  - 双端口同读同一寄存器
  - 写后立即读 (同周期/下周期)
  - R0 不可写验证 (多种数据)
  - 交替正负值
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge


async def setup(dut):
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    dut.io_wen.value = 0
    dut.io_waddr.value = 0
    dut.io_wdata.value = 0
    dut.io_raddr1.value = 0
    dut.io_raddr2.value = 0
    await RisingEdge(dut.clk)


async def write_reg(dut, addr, data):
    dut.io_wen.value = 1
    dut.io_waddr.value = addr
    dut.io_wdata.value = data & 0xFFFF
    await RisingEdge(dut.clk)
    dut.io_wen.value = 0


async def read_reg(dut, addr, port=1):
    if port == 1:
        dut.io_raddr1.value = addr
    else:
        dut.io_raddr2.value = addr
    await RisingEdge(dut.clk)
    if port == 1:
        return dut.io_rdata1.value.to_signed()
    return dut.io_rdata2.value.to_signed()


# ===========================================================================
# 全 16 寄存器
# ===========================================================================

@cocotb.test()
async def test_all_16_registers(dut):
    """R0-R15: 写唯一值, 读回验证 (R0 始终 0)"""
    await setup(dut)

    # 写 R1-R15
    for i in range(1, 16):
        await write_reg(dut, i, i * 1000)

    # 读回
    for i in range(16):
        val = await read_reg(dut, i)
        expected = 0 if i == 0 else i * 1000
        assert val == expected, f"R{i}: expected {expected}, got {val}"

    dut._log.info("test_all_16_registers PASSED")


# ===========================================================================
# R0 不可写 (多种数据)
# ===========================================================================

@cocotb.test()
async def test_r0_immutable_various(dut):
    """多次尝试写 R0, 始终读 0"""
    await setup(dut)

    for data in [1, 42, 0x7FFF, 0xFFFF, 0x8000]:
        await write_reg(dut, 0, data)
        val = await read_reg(dut, 0)
        assert val == 0, f"R0 wrote 0x{data:04X}, read {val}"

    dut._log.info("test_r0_immutable_various PASSED")


# ===========================================================================
# 边界值
# ===========================================================================

@cocotb.test()
async def test_boundary_values(dut):
    """16-bit 边界: 0x7FFF(32767), 0x8000(-32768), 0xFFFF(-1), 0x0000"""
    await setup(dut)

    cases = [
        (1, 0x7FFF,  32767),
        (2, 0x8000, -32768),
        (3, 0xFFFF,     -1),
        (4, 0x0000,      0),
    ]

    for reg, raw, expected_signed in cases:
        await write_reg(dut, reg, raw)

    for reg, raw, expected_signed in cases:
        val = await read_reg(dut, reg)
        assert val == expected_signed, \
            f"R{reg} (0x{raw:04X}): expected {expected_signed}, got {val}"

    dut._log.info("test_boundary_values PASSED")


# ===========================================================================
# 双端口同读一个寄存器
# ===========================================================================

@cocotb.test()
async def test_dual_read_same_register(dut):
    """两个读端口同时读同一寄存器"""
    await setup(dut)

    await write_reg(dut, 5, 12345)

    dut.io_raddr1.value = 5
    dut.io_raddr2.value = 5
    await RisingEdge(dut.clk)

    v1 = dut.io_rdata1.value.to_signed()
    v2 = dut.io_rdata2.value.to_signed()

    assert v1 == 12345, f"port1: {v1}"
    assert v2 == 12345, f"port2: {v2}"

    dut._log.info("test_dual_read_same_register PASSED")


# ===========================================================================
# 双端口读不同寄存器
# ===========================================================================

@cocotb.test()
async def test_dual_read_different_registers(dut):
    """两个端口同时读不同寄存器, 无串扰"""
    await setup(dut)

    await write_reg(dut, 3, 100)
    await write_reg(dut, 7, 200)

    dut.io_raddr1.value = 3
    dut.io_raddr2.value = 7
    await RisingEdge(dut.clk)

    v1 = dut.io_rdata1.value.to_signed()
    v2 = dut.io_rdata2.value.to_signed()

    assert v1 == 100, f"R3: {v1}"
    assert v2 == 200, f"R7: {v2}"

    dut._log.info("test_dual_read_different_registers PASSED")


# ===========================================================================
# 覆盖写入
# ===========================================================================

@cocotb.test()
async def test_overwrite_register(dut):
    """连续写同一寄存器, 读最后值"""
    await setup(dut)

    await write_reg(dut, 4, 111)
    await write_reg(dut, 4, 222)
    await write_reg(dut, 4, 333)

    val = await read_reg(dut, 4)
    assert val == 333, f"R4: {val}"
    dut._log.info("test_overwrite_register PASSED")


# ===========================================================================
# 位模式
# ===========================================================================

@cocotb.test()
async def test_bit_patterns(dut):
    """交替位模式: 0xAAAA, 0x5555"""
    await setup(dut)

    await write_reg(dut, 6, 0xAAAA)
    await write_reg(dut, 7, 0x5555)

    v6 = await read_reg(dut, 6)
    v7 = await read_reg(dut, 7)

    # 0xAAAA 有符号 = -21846, 0x5555 = 21845
    assert v6 == -21846, f"R6 (0xAAAA): {v6}"
    assert v7 == 21845, f"R7 (0x5555): {v7}"

    dut._log.info("test_bit_patterns PASSED")


# ===========================================================================
# 全零写入所有寄存器
# ===========================================================================

@cocotb.test()
async def test_zero_all_registers(dut):
    """写 0 到所有寄存器, 读回全 0"""
    await setup(dut)

    # 先写非零
    for i in range(1, 16):
        await write_reg(dut, i, i * 111)

    # 再写零
    for i in range(1, 16):
        await write_reg(dut, i, 0)

    # 验证全 0
    for i in range(16):
        val = await read_reg(dut, i)
        assert val == 0, f"R{i}: {val}"

    dut._log.info("test_zero_all_registers PASSED")


# ===========================================================================
# 随机读写 20 轮
# ===========================================================================

@cocotb.test()
async def test_random_20_rounds(dut):
    """20 轮随机读写, 维护影子寄存器对比"""
    import random
    rng = random.Random(42)
    await setup(dut)

    shadow = [0] * 16  # 影子寄存器

    for _ in range(20):
        # 随机写
        reg = rng.randint(0, 15)
        data = rng.randint(0, 0xFFFF)
        await write_reg(dut, reg, data)
        if reg != 0:
            signed = data if data < 0x8000 else data - 0x10000
            shadow[reg] = signed

        # 随机读两个
        r1 = rng.randint(0, 15)
        r2 = rng.randint(0, 15)
        dut.io_raddr1.value = r1
        dut.io_raddr2.value = r2
        await RisingEdge(dut.clk)

        v1 = dut.io_rdata1.value.to_signed()
        v2 = dut.io_rdata2.value.to_signed()

        assert v1 == shadow[r1], f"R{r1}: {v1} != {shadow[r1]}"
        assert v2 == shadow[r2], f"R{r2}: {v2} != {shadow[r2]}"

    dut._log.info("test_random_20_rounds PASSED")
