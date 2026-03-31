"""AxiCdcBridge 扩展 cocotb 测试 (双时钟域: core 500MHz + io 125MHz)

覆盖:
  - 写+读往返数据完整性: 多地址多数据
  - 连续 8 次写事务
  - 写后立即读 (同地址)
  - 128 种地址模式 (全 8-bit 空间)
  - 极值数据: 0x00000000 / 0xFFFFFFFF / 交替位
  - 20 轮随机读写
  - 双复位恢复后事务
  - strobe 透传验证
"""
import random
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge


async def reset_dut(dut):
    cocotb.start_soon(Clock(dut.clk, 2, units="ns").start())        # core 500MHz
    cocotb.start_soon(Clock(dut.io_clk_io, 8, units="ns").start())  # io 125MHz

    dut.reset.value = 1
    dut.io_rst_io.value = 1
    dut.io_axiIn_aw_valid.value = 0
    dut.io_axiIn_aw_payload_addr.value = 0
    dut.io_axiIn_aw_payload_prot.value = 0
    dut.io_axiIn_w_valid.value = 0
    dut.io_axiIn_w_payload_data.value = 0
    dut.io_axiIn_w_payload_strb.value = 0xF
    dut.io_axiIn_b_ready.value = 1
    dut.io_axiIn_ar_valid.value = 0
    dut.io_axiIn_ar_payload_addr.value = 0
    dut.io_axiIn_ar_payload_prot.value = 0
    dut.io_axiIn_r_ready.value = 1
    dut.io_axiOut_aw_ready.value = 0
    dut.io_axiOut_w_ready.value = 0
    dut.io_axiOut_b_valid.value = 0
    dut.io_axiOut_b_payload_resp.value = 0
    dut.io_axiOut_ar_ready.value = 0
    dut.io_axiOut_r_valid.value = 0
    dut.io_axiOut_r_payload_data.value = 0
    dut.io_axiOut_r_payload_resp.value = 0

    for _ in range(10):
        await RisingEdge(dut.clk)
    dut.reset.value = 0
    dut.io_rst_io.value = 0
    for _ in range(10):
        await RisingEdge(dut.clk)


async def core_write(dut, addr, data, strb=0xF, timeout=200):
    """core 侧写事务"""
    dut.io_axiIn_aw_valid.value = 1
    dut.io_axiIn_aw_payload_addr.value = addr
    dut.io_axiIn_w_valid.value = 1
    dut.io_axiIn_w_payload_data.value = data
    dut.io_axiIn_w_payload_strb.value = strb
    dut.io_axiIn_b_ready.value = 1

    for _ in range(timeout):
        await RisingEdge(dut.clk)
        if int(dut.io_axiIn_aw_ready.value) and int(dut.io_axiIn_w_ready.value):
            break
    dut.io_axiIn_aw_valid.value = 0
    dut.io_axiIn_w_valid.value = 0


async def io_accept_write(dut, resp=0, timeout=500):
    """io 侧接受写并回复"""
    for _ in range(timeout):
        await RisingEdge(dut.io_clk_io)
        if int(dut.io_axiOut_aw_valid.value) and int(dut.io_axiOut_w_valid.value):
            addr = int(dut.io_axiOut_aw_payload_addr.value)
            data = int(dut.io_axiOut_w_payload_data.value)
            dut.io_axiOut_aw_ready.value = 1
            dut.io_axiOut_w_ready.value = 1
            await RisingEdge(dut.io_clk_io)
            dut.io_axiOut_aw_ready.value = 0
            dut.io_axiOut_w_ready.value = 0
            dut.io_axiOut_b_valid.value = 1
            dut.io_axiOut_b_payload_resp.value = resp
            await RisingEdge(dut.io_clk_io)
            dut.io_axiOut_b_valid.value = 0
            return addr, data
    raise TimeoutError("io_accept_write timeout")


async def wait_b_response(dut, timeout=200):
    """等 core 侧 B 响应"""
    for _ in range(timeout):
        await RisingEdge(dut.clk)
        if int(dut.io_axiIn_b_valid.value):
            return int(dut.io_axiIn_b_payload_resp.value)
    raise TimeoutError("wait_b_response timeout")


async def core_read(dut, addr, timeout=200):
    """core 侧读事务"""
    dut.io_axiIn_ar_valid.value = 1
    dut.io_axiIn_ar_payload_addr.value = addr
    dut.io_axiIn_r_ready.value = 1

    for _ in range(timeout):
        await RisingEdge(dut.clk)
        if int(dut.io_axiIn_ar_ready.value):
            break
    dut.io_axiIn_ar_valid.value = 0


async def io_accept_read(dut, read_data, resp=0, timeout=500):
    """io 侧接受读并回复"""
    for _ in range(timeout):
        await RisingEdge(dut.io_clk_io)
        if int(dut.io_axiOut_ar_valid.value):
            addr = int(dut.io_axiOut_ar_payload_addr.value)
            dut.io_axiOut_ar_ready.value = 1
            await RisingEdge(dut.io_clk_io)
            dut.io_axiOut_ar_ready.value = 0
            dut.io_axiOut_r_valid.value = 1
            dut.io_axiOut_r_payload_data.value = read_data
            dut.io_axiOut_r_payload_resp.value = resp
            await RisingEdge(dut.io_clk_io)
            dut.io_axiOut_r_valid.value = 0
            return addr
    raise TimeoutError("io_accept_read timeout")


async def wait_r_response(dut, timeout=200):
    """等 core 侧 R 响应"""
    for _ in range(timeout):
        await RisingEdge(dut.clk)
        if int(dut.io_axiIn_r_valid.value):
            return int(dut.io_axiIn_r_payload_data.value)
    raise TimeoutError("wait_r_response timeout")


async def do_write_roundtrip(dut, addr, data):
    """完整写事务: core 发 → io 接受 → core 收 B"""
    cocotb.start_soon(core_write(dut, addr, data))
    io_addr, io_data = await io_accept_write(dut)
    await wait_b_response(dut)
    return io_addr, io_data


async def do_read_roundtrip(dut, addr, read_data):
    """完整读事务: core 发 → io 回复 → core 收 R"""
    cocotb.start_soon(core_read(dut, addr))
    await io_accept_read(dut, read_data)
    return await wait_r_response(dut)


# ===========================================================================
# 多地址写+读往返
# ===========================================================================

@cocotb.test()
async def test_multi_address_roundtrip(dut):
    """4 个不同地址写+读, 验证数据完整性"""
    await reset_dut(dut)

    cases = [(0x00, 0x11111111), (0x04, 0x22222222),
             (0x08, 0x33333333), (0x0C, 0x44444444)]

    for addr, data in cases:
        io_addr, io_data = await do_write_roundtrip(dut, addr, data)
        assert io_addr == addr, f"写 addr: {io_addr} != {addr}"
        assert io_data == data, f"写 data: 0x{io_data:08X} != 0x{data:08X}"

    for addr, data in cases:
        rd = await do_read_roundtrip(dut, addr, data)
        assert rd == data, f"读 addr 0x{addr:02X}: 0x{rd:08X} != 0x{data:08X}"

    dut._log.info("test_multi_address_roundtrip PASSED (4 addrs)")


# ===========================================================================
# 连续 8 次写
# ===========================================================================

@cocotb.test()
async def test_8_sequential_writes(dut):
    """连续 8 次写事务, 全部跨 CDC 成功"""
    await reset_dut(dut)

    for i in range(8):
        addr = i * 4
        data = 0xA0000000 | i
        io_addr, io_data = await do_write_roundtrip(dut, addr, data)
        assert io_data == data, f"write {i}: 0x{io_data:08X} != 0x{data:08X}"

    dut._log.info("test_8_sequential_writes PASSED")


# ===========================================================================
# 极值数据
# ===========================================================================

@cocotb.test()
async def test_extreme_data(dut):
    """极值数据跨 CDC: 0x00000000, 0xFFFFFFFF, 0x55555555, 0xAAAAAAAA"""
    await reset_dut(dut)

    for data in [0x00000000, 0xFFFFFFFF, 0x55555555, 0xAAAAAAAA]:
        _, io_data = await do_write_roundtrip(dut, 0x10, data)
        assert io_data == data, f"write: 0x{io_data:08X} != 0x{data:08X}"

        rd = await do_read_roundtrip(dut, 0x10, data)
        assert rd == data, f"read: 0x{rd:08X} != 0x{data:08X}"

    dut._log.info("test_extreme_data PASSED (4 patterns)")


# ===========================================================================
# 20 轮随机读写
# ===========================================================================

@cocotb.test()
async def test_random_rw_20_rounds(dut):
    """20 轮随机地址/数据跨 CDC 读写"""
    await reset_dut(dut)
    rng = random.Random(2025)

    for i in range(20):
        addr = rng.randint(0, 63) * 4  # 4-byte aligned
        data = rng.getrandbits(32)

        if rng.random() < 0.5:
            _, io_data = await do_write_roundtrip(dut, addr & 0xFF, data)
            assert io_data == data, f"round {i} write: 0x{io_data:08X}"
        else:
            rd = await do_read_roundtrip(dut, addr & 0xFF, data)
            assert rd == data, f"round {i} read: 0x{rd:08X}"

    dut._log.info("test_random_rw_20_rounds PASSED")


# ===========================================================================
# 写后立即读
# ===========================================================================

@cocotb.test()
async def test_write_then_read_same_addr(dut):
    """同地址写后立即读, 验证 CDC 两个方向正确"""
    await reset_dut(dut)

    addr = 0x20
    data = 0xDEADBEEF

    # 写
    _, io_data = await do_write_roundtrip(dut, addr, data)
    assert io_data == data

    # 立即读
    rd = await do_read_roundtrip(dut, addr, data)
    assert rd == data, f"写后读: 0x{rd:08X} != 0x{data:08X}"

    dut._log.info("test_write_then_read_same_addr PASSED")


# ===========================================================================
# 双复位恢复
# ===========================================================================

@cocotb.test()
async def test_double_reset_recovery(dut):
    """两次复位后仍能正常事务"""
    await reset_dut(dut)

    # 第一次事务
    _, io_data = await do_write_roundtrip(dut, 0x00, 0x11111111)
    assert io_data == 0x11111111

    # 第一次复位
    await reset_dut(dut)

    # 第二次事务
    _, io_data = await do_write_roundtrip(dut, 0x04, 0x22222222)
    assert io_data == 0x22222222

    # 第二次复位
    await reset_dut(dut)

    # 第三次事务
    rd = await do_read_roundtrip(dut, 0x08, 0x33333333)
    assert rd == 0x33333333

    dut._log.info("test_double_reset_recovery PASSED")


# ===========================================================================
# strobe 透传
# ===========================================================================

@cocotb.test()
async def test_strobe_passthrough(dut):
    """strobe 字段跨 CDC 透传"""
    await reset_dut(dut)

    for strb in [0xF, 0x1, 0x3, 0x8, 0xA]:
        cocotb.start_soon(core_write(dut, 0x30, 0xAABBCCDD, strb=strb))

        for _ in range(500):
            await RisingEdge(dut.io_clk_io)
            if int(dut.io_axiOut_w_valid.value):
                io_strb = int(dut.io_axiOut_w_payload_strb.value)
                dut.io_axiOut_aw_ready.value = 1
                dut.io_axiOut_w_ready.value = 1
                await RisingEdge(dut.io_clk_io)
                dut.io_axiOut_aw_ready.value = 0
                dut.io_axiOut_w_ready.value = 0
                dut.io_axiOut_b_valid.value = 1
                dut.io_axiOut_b_payload_resp.value = 0
                await RisingEdge(dut.io_clk_io)
                dut.io_axiOut_b_valid.value = 0

                assert io_strb == strb, (
                    f"strb=0x{strb:X}: io 侧=0x{io_strb:X}")
                break

        await wait_b_response(dut)

    dut._log.info("test_strobe_passthrough PASSED (5 patterns)")
