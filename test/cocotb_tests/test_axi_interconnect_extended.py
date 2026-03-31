"""AxiInterconnectSim 扩展 cocotb 测试

覆盖:
  - 字节选通写入 (strobe)
  - 相同地址写覆盖
  - 快速从机切换 (交替访问不同 slave)
  - 数据模式完整性 (walking-1, walking-0)
  - 交替读写 (read-write-read 同地址)
  - 全零和全一数据
  - 连续多字地址写读
  - 跨从机数据隔离

地址映射 (simMode=true):
  slave0: 0x0000_0000 - 0x0000_03FF (1KB)
  slave1: 0x0000_1000 - 0x0000_13FF (1KB)
  slave2: 0x0000_2000 - 0x0000_23FF (1KB)
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from collections import defaultdict

_sram = [defaultdict(int) for _ in range(3)]


def reset_srams():
    for d in _sram:
        d.clear()


async def reset_dut(dut):
    dut.reset.value = 1
    dut.io_mst_aw_valid.value = 0
    dut.io_mst_aw_payload_addr.value = 0
    dut.io_mst_aw_payload_prot.value = 0
    dut.io_mst_w_valid.value = 0
    dut.io_mst_w_payload_data.value = 0
    dut.io_mst_w_payload_strb.value = 0xF
    dut.io_mst_b_ready.value = 1
    dut.io_mst_ar_valid.value = 0
    dut.io_mst_ar_payload_addr.value = 0
    dut.io_mst_ar_payload_prot.value = 0
    dut.io_mst_r_ready.value = 1
    for n in range(3):
        pfx = f"io_slv{n}"
        getattr(dut, f"{pfx}_aw_ready").value = 0
        getattr(dut, f"{pfx}_w_ready").value = 0
        getattr(dut, f"{pfx}_b_valid").value = 0
        getattr(dut, f"{pfx}_b_payload_resp").value = 0
        getattr(dut, f"{pfx}_ar_ready").value = 0
        getattr(dut, f"{pfx}_r_valid").value = 0
        getattr(dut, f"{pfx}_r_payload_data").value = 0
        getattr(dut, f"{pfx}_r_payload_resp").value = 0
    for _ in range(3):
        await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def slave_model(dut, slv_idx):
    pfx = f"io_slv{slv_idx}"
    aw_valid = getattr(dut, f"{pfx}_aw_valid")
    aw_ready = getattr(dut, f"{pfx}_aw_ready")
    aw_addr = getattr(dut, f"{pfx}_aw_payload_addr")
    w_valid = getattr(dut, f"{pfx}_w_valid")
    w_ready = getattr(dut, f"{pfx}_w_ready")
    w_data = getattr(dut, f"{pfx}_w_payload_data")
    w_strb = getattr(dut, f"{pfx}_w_payload_strb")
    b_valid = getattr(dut, f"{pfx}_b_valid")
    b_ready = getattr(dut, f"{pfx}_b_ready")
    b_resp = getattr(dut, f"{pfx}_b_payload_resp")
    ar_valid = getattr(dut, f"{pfx}_ar_valid")
    ar_ready = getattr(dut, f"{pfx}_ar_ready")
    ar_addr = getattr(dut, f"{pfx}_ar_payload_addr")
    r_valid = getattr(dut, f"{pfx}_r_valid")
    r_ready = getattr(dut, f"{pfx}_r_ready")
    r_data = getattr(dut, f"{pfx}_r_payload_data")
    r_resp = getattr(dut, f"{pfx}_r_payload_resp")

    aw_ready.value = 1
    w_ready.value = 1
    ar_ready.value = 1

    while True:
        await RisingEdge(dut.clk)
        if int(aw_valid.value) and int(aw_ready.value) and int(w_valid.value) and int(w_ready.value):
            addr = int(aw_addr.value)
            data = int(w_data.value)
            strb = int(w_strb.value)
            old = _sram[slv_idx][addr & ~3]
            new = old
            for bit in range(4):
                if strb & (1 << bit):
                    mask = 0xFF << (bit * 8)
                    new = (new & ~mask) | (data & mask)
            _sram[slv_idx][addr & ~3] = new
            b_valid.value = 1
            b_resp.value = 0
            await RisingEdge(dut.clk)
            while not int(b_ready.value):
                await RisingEdge(dut.clk)
            b_valid.value = 0
        elif int(ar_valid.value) and int(ar_ready.value):
            addr = int(ar_addr.value)
            data = _sram[slv_idx][addr & ~3]
            r_data.value = data
            r_resp.value = 0
            r_valid.value = 1
            await RisingEdge(dut.clk)
            while not int(r_ready.value):
                await RisingEdge(dut.clk)
            r_valid.value = 0


async def mst_write(dut, addr, data, strb=0xF, timeout=200):
    dut.io_mst_aw_valid.value = 1
    dut.io_mst_aw_payload_addr.value = addr
    dut.io_mst_aw_payload_prot.value = 0
    dut.io_mst_w_valid.value = 1
    dut.io_mst_w_payload_data.value = data
    dut.io_mst_w_payload_strb.value = strb
    dut.io_mst_b_ready.value = 1
    for _ in range(timeout):
        await RisingEdge(dut.clk)
        if int(dut.io_mst_aw_ready.value) and int(dut.io_mst_w_ready.value):
            break
    else:
        raise TimeoutError(f"mst_write AW/W timeout addr=0x{addr:08X}")
    dut.io_mst_aw_valid.value = 0
    dut.io_mst_w_valid.value = 0
    for _ in range(timeout):
        await RisingEdge(dut.clk)
        if int(dut.io_mst_b_valid.value):
            resp = int(dut.io_mst_b_payload_resp.value)
            await RisingEdge(dut.clk)
            return resp
    raise TimeoutError(f"mst_write B timeout addr=0x{addr:08X}")


async def mst_read(dut, addr, timeout=200):
    dut.io_mst_ar_valid.value = 1
    dut.io_mst_ar_payload_addr.value = addr
    dut.io_mst_ar_payload_prot.value = 0
    dut.io_mst_r_ready.value = 1
    for _ in range(timeout):
        await RisingEdge(dut.clk)
        if int(dut.io_mst_ar_ready.value):
            break
    else:
        raise TimeoutError(f"mst_read AR timeout addr=0x{addr:08X}")
    dut.io_mst_ar_valid.value = 0
    for _ in range(timeout):
        await RisingEdge(dut.clk)
        if int(dut.io_mst_r_valid.value):
            data = int(dut.io_mst_r_payload_data.value)
            resp = int(dut.io_mst_r_payload_resp.value)
            await RisingEdge(dut.clk)
            return data, resp
    raise TimeoutError(f"mst_read R timeout addr=0x{addr:08X}")


# ===========================================================================
# 测试1: 字节选通写入
# ===========================================================================

@cocotb.test()
async def test_byte_strobe_write(dut):
    """写 strb=0x3 (低 2 字节), 高 2 字节不变"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()
    for i in range(3):
        cocotb.start_soon(slave_model(dut, i))

    # 先写入基础值
    await mst_write(dut, 0x0000, 0xAABBCCDD)
    # 只写低 2 字节
    await mst_write(dut, 0x0000, 0x00001122, strb=0x3)

    data, resp = await mst_read(dut, 0x0000)
    assert resp == 0
    # 低 2 字节被写入 0x1122, 高 2 字节保持 0xAABB
    assert data == 0xAABB1122, \
        f"byte strobe: expected=0xAABB1122, actual=0x{data:08X}"

    dut._log.info("test_byte_strobe_write PASSED")


# ===========================================================================
# 测试2: 相同地址写覆盖
# ===========================================================================

@cocotb.test()
async def test_write_overwrite(dut):
    """相同地址连续写两次, 第二次覆盖第一次"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()
    for i in range(3):
        cocotb.start_soon(slave_model(dut, i))

    await mst_write(dut, 0x1004, 0x11111111)
    await mst_write(dut, 0x1004, 0x22222222)

    data, resp = await mst_read(dut, 0x1004)
    assert resp == 0
    assert data == 0x22222222, \
        f"overwrite: expected=0x22222222, actual=0x{data:08X}"

    dut._log.info("test_write_overwrite PASSED")


# ===========================================================================
# 测试3: 快速从机切换
# ===========================================================================

@cocotb.test()
async def test_rapid_slave_switching(dut):
    """快速交替访问 3 个 slave, 验证路由不混淆"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()
    for i in range(3):
        cocotb.start_soon(slave_model(dut, i))

    # 交替写: slv0 → slv2 → slv1 → slv0 → slv2 → slv1
    writes = [
        (0x0000, 0xA0000001), (0x2000, 0xC0000001), (0x1000, 0xB0000001),
        (0x0004, 0xA0000002), (0x2004, 0xC0000002), (0x1004, 0xB0000002),
    ]
    for addr, data in writes:
        resp = await mst_write(dut, addr, data)
        assert resp == 0, f"write 0x{addr:04X} failed"

    # 全部读回
    for addr, expected in writes:
        data, resp = await mst_read(dut, addr)
        assert resp == 0
        assert data == expected, \
            f"addr=0x{addr:04X}: expected=0x{expected:08X}, actual=0x{data:08X}"

    dut._log.info("test_rapid_slave_switching PASSED")


# ===========================================================================
# 测试4: walking-1 数据模式
# ===========================================================================

@cocotb.test()
async def test_walking_one_pattern(dut):
    """walking-1 模式: 每个地址写入不同的 1-bit 位置"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()
    for i in range(3):
        cocotb.start_soon(slave_model(dut, i))

    # 在 slv0 写 8 个地址, 每个写 walking-1
    patterns = [(0x0000 + i * 4, 1 << i) for i in range(8)]

    for addr, data in patterns:
        resp = await mst_write(dut, addr, data)
        assert resp == 0

    for addr, expected in patterns:
        data, resp = await mst_read(dut, addr)
        assert resp == 0
        assert data == expected, \
            f"walking-1 addr=0x{addr:04X}: expected=0x{expected:08X}, actual=0x{data:08X}"

    dut._log.info("test_walking_one_pattern PASSED")


# ===========================================================================
# 测试5: 交替读写同地址
# ===========================================================================

@cocotb.test()
async def test_read_write_read_same_addr(dut):
    """write → read → write → read 同地址, 验证更新正确"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()
    for i in range(3):
        cocotb.start_soon(slave_model(dut, i))

    ADDR = 0x2010

    # 第一次写读
    await mst_write(dut, ADDR, 0xAAAAAAAA)
    d1, _ = await mst_read(dut, ADDR)
    assert d1 == 0xAAAAAAAA, f"first read: 0x{d1:08X}"

    # 第二次写读 (覆盖)
    await mst_write(dut, ADDR, 0x55555555)
    d2, _ = await mst_read(dut, ADDR)
    assert d2 == 0x55555555, f"second read: 0x{d2:08X}"

    # 第三次写读
    await mst_write(dut, ADDR, 0x12345678)
    d3, _ = await mst_read(dut, ADDR)
    assert d3 == 0x12345678, f"third read: 0x{d3:08X}"

    dut._log.info("test_read_write_read_same_addr PASSED")


# ===========================================================================
# 测试6: 全零和全一数据
# ===========================================================================

@cocotb.test()
async def test_zero_and_all_ones(dut):
    """全零 (0x00000000) 和全一 (0xFFFFFFFF) 写读"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()
    for i in range(3):
        cocotb.start_soon(slave_model(dut, i))

    # slv0: 全一
    await mst_write(dut, 0x0000, 0xFFFFFFFF)
    d, _ = await mst_read(dut, 0x0000)
    assert d == 0xFFFFFFFF, f"all-ones: 0x{d:08X}"

    # slv1: 全零
    await mst_write(dut, 0x1000, 0x00000000)
    d, _ = await mst_read(dut, 0x1000)
    assert d == 0x00000000, f"all-zeros: 0x{d:08X}"

    # slv2: 全一后覆盖全零
    await mst_write(dut, 0x2000, 0xFFFFFFFF)
    await mst_write(dut, 0x2000, 0x00000000)
    d, _ = await mst_read(dut, 0x2000)
    assert d == 0x00000000, f"overwrite all-ones with all-zeros: 0x{d:08X}"

    dut._log.info("test_zero_and_all_ones PASSED")


# ===========================================================================
# 测试7: 连续多字地址写读
# ===========================================================================

@cocotb.test()
async def test_sequential_multi_word(dut):
    """连续写 16 个字 (64 bytes) 到 slv0, 全部读回"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()
    for i in range(3):
        cocotb.start_soon(slave_model(dut, i))

    N = 16
    for i in range(N):
        addr = 0x0100 + i * 4
        data = 0xBEEF0000 | i
        resp = await mst_write(dut, addr, data)
        assert resp == 0

    for i in range(N):
        addr = 0x0100 + i * 4
        expected = 0xBEEF0000 | i
        data, resp = await mst_read(dut, addr)
        assert resp == 0
        assert data == expected, \
            f"word {i}: expected=0x{expected:08X}, actual=0x{data:08X}"

    dut._log.info("test_sequential_multi_word PASSED")


# ===========================================================================
# 测试8: 跨从机数据隔离
# ===========================================================================

@cocotb.test()
async def test_cross_slave_isolation(dut):
    """写 slv0 不影响 slv1/slv2 同偏移地址"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()
    for i in range(3):
        cocotb.start_soon(slave_model(dut, i))

    # 写 3 个 slave 的相同偏移, 不同数据
    await mst_write(dut, 0x0008, 0x11111111)
    await mst_write(dut, 0x1008, 0x22222222)
    await mst_write(dut, 0x2008, 0x33333333)

    # 读回验证隔离
    d0, _ = await mst_read(dut, 0x0008)
    d1, _ = await mst_read(dut, 0x1008)
    d2, _ = await mst_read(dut, 0x2008)

    assert d0 == 0x11111111, f"slv0: 0x{d0:08X}"
    assert d1 == 0x22222222, f"slv1: 0x{d1:08X}"
    assert d2 == 0x33333333, f"slv2: 0x{d2:08X}"

    # 覆盖 slv0, 确认 slv1/slv2 不变
    await mst_write(dut, 0x0008, 0xDEADBEEF)
    d0, _ = await mst_read(dut, 0x0008)
    d1, _ = await mst_read(dut, 0x1008)
    d2, _ = await mst_read(dut, 0x2008)

    assert d0 == 0xDEADBEEF, f"slv0 after overwrite: 0x{d0:08X}"
    assert d1 == 0x22222222, f"slv1 should be unchanged: 0x{d1:08X}"
    assert d2 == 0x33333333, f"slv2 should be unchanged: 0x{d2:08X}"

    dut._log.info("test_cross_slave_isolation PASSED")
