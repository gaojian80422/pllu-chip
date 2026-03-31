"""MmioDecoder 扩展 cocotb 测试

覆盖:
  - 全 9 页路由验证: 每页写读一次确认路由正确
  - 多个未映射页 DECERR: page 0x7, 0xD, 0xE, 0xF
  - 连续写不同从机: 验证从机隔离
  - 写读往返: 写入后读回 bit-exact
  - plluDebug 多页范围 (0x1-0x4) 逐页验证
  - 相同从机不同偏移地址
  - 大数据值: 0xFFFFFFFF / 0x00000000
  - 连续 DECERR 不影响后续正常路由
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from collections import defaultdict

NUM_SLAVES = 9
_sram = [defaultdict(int) for _ in range(NUM_SLAVES)]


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

    for n in range(NUM_SLAVES):
        pfx = f"io_slv_{n}"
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
    pfx = f"io_slv_{slv_idx}"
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

        if (int(aw_valid.value) and int(aw_ready.value) and
                int(w_valid.value) and int(w_ready.value)):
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


def start_slaves(dut):
    for i in range(NUM_SLAVES):
        cocotb.start_soon(slave_model(dut, i))


# 地址映射: page → slave index
PAGE_TO_SLAVE = {
    0x0: 0, 0x1: 1, 0x2: 1, 0x3: 1, 0x4: 1,
    0x5: 2, 0x6: 3, 0x8: 4, 0x9: 5,
    0xA: 6, 0xB: 7, 0xC: 8,
}


# ===========================================================================
# 全 9 页路由验证
# ===========================================================================

@cocotb.test()
async def test_all_slave_routes(dut):
    """全部有效页面路由: 逐页写读验证正确从机"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()
    start_slaves(dut)

    # 每页写一个唯一值
    for page, slv_idx in PAGE_TO_SLAVE.items():
        addr = 0x80000000 | (page << 12)
        data = 0x10000000 | (page << 8) | slv_idx
        resp = await mst_write(dut, addr, data)
        assert resp == 0, f"page 0x{page:X}: 写 resp={resp} != 0"

    # 验证每个从机的 SRAM 内容
    written_slaves = set()
    for page, slv_idx in PAGE_TO_SLAVE.items():
        addr = 0x80000000 | (page << 12)
        expected = 0x10000000 | (page << 8) | slv_idx
        actual = _sram[slv_idx][addr & ~3]
        assert actual == expected, (
            f"page 0x{page:X} slv[{slv_idx}]: 0x{actual:08X} != 0x{expected:08X}")
        written_slaves.add(slv_idx)

    dut._log.info(f"test_all_slave_routes PASSED ({len(PAGE_TO_SLAVE)} pages)")


# ===========================================================================
# 多未映射页 DECERR
# ===========================================================================

@cocotb.test()
async def test_multiple_decerr_pages(dut):
    """多个未映射页面: 0x7, 0xD, 0xE, 0xF 均返回 DECERR"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()
    start_slaves(dut)

    unmapped_pages = [0x7, 0xD, 0xE, 0xF]

    for page in unmapped_pages:
        addr = 0x80000000 | (page << 12)

        # 写 DECERR
        resp = await mst_write(dut, addr, 0xBAD00000 | page)
        assert resp == 3, (
            f"page 0x{page:X}: 写 resp={resp} != DECERR(3)")

        # 读 DECERR
        _, resp = await mst_read(dut, addr)
        assert resp == 3, (
            f"page 0x{page:X}: 读 resp={resp} != DECERR(3)")

    # 所有从机应无写入
    for i in range(NUM_SLAVES):
        assert len(_sram[i]) == 0, f"slv[{i}] 不应有写入 (DECERR 路径)"

    dut._log.info("test_multiple_decerr_pages PASSED (4 pages)")


# ===========================================================================
# 从机隔离验证
# ===========================================================================

@cocotb.test()
async def test_slave_isolation(dut):
    """写不同从机, 验证互不干扰"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()
    start_slaves(dut)

    # 写 3 个不同从机
    writes = [
        (0x80000000, 0, 0xAAAAAAAA),  # page 0 → slv[0]
        (0x80005000, 2, 0xBBBBBBBB),  # page 5 → slv[2]
        (0x8000C000, 8, 0xCCCCCCCC),  # page C → slv[8]
    ]

    for addr, _, data in writes:
        resp = await mst_write(dut, addr, data)
        assert resp == 0

    # 验证每个从机只有自己的数据
    for addr, slv_idx, expected in writes:
        actual = _sram[slv_idx][addr & ~3]
        assert actual == expected, (
            f"slv[{slv_idx}]: 0x{actual:08X} != 0x{expected:08X}")

    # 未被写入的从机应为空
    written_indices = {w[1] for w in writes}
    for i in range(NUM_SLAVES):
        if i not in written_indices:
            assert len(_sram[i]) == 0, f"slv[{i}] 应为空"

    dut._log.info("test_slave_isolation PASSED")


# ===========================================================================
# 写读往返
# ===========================================================================

@cocotb.test()
async def test_write_read_roundtrip(dut):
    """写入后立即读回, 验证 bit-exact"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()
    start_slaves(dut)

    test_cases = [
        (0x80000004, 0xDEADBEEF),
        (0x80009010, 0x12345678),
        (0x8000A020, 0x00000001),
        (0x8000C030, 0xFFFFFFFF),
    ]

    for addr, data in test_cases:
        resp = await mst_write(dut, addr, data)
        assert resp == 0, f"写 0x{addr:08X}: resp={resp}"

        rd_data, rd_resp = await mst_read(dut, addr)
        assert rd_resp == 0, f"读 0x{addr:08X}: resp={rd_resp}"
        assert rd_data == data, (
            f"读 0x{addr:08X}: 0x{rd_data:08X} != 0x{data:08X}")

    dut._log.info("test_write_read_roundtrip PASSED (4 addresses)")


# ===========================================================================
# plluDebug 多页范围
# ===========================================================================

@cocotb.test()
async def test_pllu_debug_multi_page(dut):
    """plluDebug 页面 0x1-0x4 均路由到 slv[1]"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()
    start_slaves(dut)

    for page in [0x1, 0x2, 0x3, 0x4]:
        addr = 0x80000000 | (page << 12)
        data = 0xD0000000 | (page << 16)
        resp = await mst_write(dut, addr, data)
        assert resp == 0, f"page 0x{page:X}: resp={resp}"

        actual = _sram[1][addr & ~3]
        assert actual == data, (
            f"page 0x{page:X}: slv[1] 0x{actual:08X} != 0x{data:08X}")

    # 其他从机应为空
    for i in range(NUM_SLAVES):
        if i != 1:
            assert len(_sram[i]) == 0, f"slv[{i}] 应为空"

    dut._log.info("test_pllu_debug_multi_page PASSED (pages 0x1-0x4)")


# ===========================================================================
# 相同从机不同偏移
# ===========================================================================

@cocotb.test()
async def test_same_slave_different_offsets(dut):
    """同一从机 (slv[0] globalCtrl) 多个偏移地址写读"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()
    start_slaves(dut)

    base = 0x80000000
    offsets = [0x00, 0x04, 0x08, 0x0C, 0x10, 0x20, 0x30, 0x3C]

    for offset in offsets:
        addr = base + offset
        data = 0xF0000000 | offset
        resp = await mst_write(dut, addr, data)
        assert resp == 0

    for offset in offsets:
        addr = base + offset
        expected = 0xF0000000 | offset
        rd_data, rd_resp = await mst_read(dut, addr)
        assert rd_resp == 0
        assert rd_data == expected, (
            f"offset 0x{offset:02X}: 0x{rd_data:08X} != 0x{expected:08X}")

    dut._log.info("test_same_slave_different_offsets PASSED (8 offsets)")


# ===========================================================================
# DECERR 后正常路由
# ===========================================================================

@cocotb.test()
async def test_decerr_then_normal(dut):
    """DECERR 事务后立即正常写读, 验证解码器恢复"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()
    start_slaves(dut)

    # 先触发 DECERR
    resp = await mst_write(dut, 0x8000F000, 0xBADBAD)
    assert resp == 3, "DECERR 预期"

    # 立即正常写
    resp = await mst_write(dut, 0x80000000, 0x11111111)
    assert resp == 0, f"DECERR 后正常写 resp={resp}"

    # 读回验证
    rd_data, rd_resp = await mst_read(dut, 0x80000000)
    assert rd_resp == 0
    assert rd_data == 0x11111111, f"DECERR 后读回: 0x{rd_data:08X}"

    # 再触发 DECERR
    _, rd_resp = await mst_read(dut, 0x8000E000)
    assert rd_resp == 3, "第二次 DECERR 预期"

    # 再次正常读
    rd_data, rd_resp = await mst_read(dut, 0x80000000)
    assert rd_resp == 0
    assert rd_data == 0x11111111, f"二次 DECERR 后读回: 0x{rd_data:08X}"

    dut._log.info("test_decerr_then_normal PASSED")
