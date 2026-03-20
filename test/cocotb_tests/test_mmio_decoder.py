# test/cocotb_tests/test_mmio_decoder.py
"""MmioDecoder cocotb验证测试 (4个测试)

RTL端口 (来自MmioDecoder.v, SpinalHDL生成, 10个从机):
  主侧 (CPU视角 — DUT作为从机接收请求):
    io_mst_aw_valid / io_mst_aw_ready / io_mst_aw_payload_addr[31:0] / io_mst_aw_payload_prot[2:0]
    io_mst_w_valid  / io_mst_w_ready  / io_mst_w_payload_data[31:0]  / io_mst_w_payload_strb[3:0]
    io_mst_b_valid  / io_mst_b_ready  / io_mst_b_payload_resp[1:0]
    io_mst_ar_valid / io_mst_ar_ready / io_mst_ar_payload_addr[31:0] / io_mst_ar_payload_prot[2:0]
    io_mst_r_valid  / io_mst_r_ready  / io_mst_r_payload_data[31:0]  / io_mst_r_payload_resp[1:0]
  从机侧 (DUT驱动外设 — cocotb扮演从机响应):
    io_slv_0_aw_valid/ready/payload_addr[31:0]/payload_prot[2:0]  (slv0=globalCtrl)
    io_slv_0_w_valid/ready/payload_data[31:0]/payload_strb[3:0]
    io_slv_0_b_valid/ready/payload_resp[1:0]
    io_slv_0_ar_valid/ready/payload_addr[31:0]
    io_slv_0_r_valid/ready/payload_data[31:0]/payload_resp[1:0]
    (slv_1 ... slv_9 类似)
  时钟/复位: clk / reset (高有效)

地址映射 (addr[15:12]相对于0x8000_0000):
  page 0x0 → slv[0]  globalCtrl
  page 0x1-0x4 → slv[1]  plluDebug
  page 0x5 → slv[2]  dmaCtrl
  page 0x6 → slv[3]  gbe
  page 0x7 → slv[4]  sd
  page 0x8 → slv[5]  spi
  page 0x9 → slv[6]  uart
  page 0xA → slv[7]  gpio
  page 0xB → slv[8]  intCtrl
  page 0xC → slv[9]  timer
  其他      → DECERR (resp=3)

测试策略:
  cocotb同时扮演: CPU主侧(驱动 io_mst_*) + 10个从机(驱动 io_slv_N_*响应信号)

测试列表:
  1. test_globalctrl_route  — 写0x8000_0000 → slv[0] (globalCtrl)
  2. test_pllu_debug_route  — 写0x8000_1500 → slv[1] (plluDebug, page 0x1)
  3. test_timer_route       — 写0x8000_C000 → slv[9] (timer, page 0xC)
  4. test_decode_error      — 写0x8000_F000 → DECERR (page 0xF无映射)
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from collections import defaultdict

# ---------------------------------------------------------------------------
# 从机SRAM行为模型存储
# ---------------------------------------------------------------------------
NUM_SLAVES = 10
_sram = [defaultdict(int) for _ in range(NUM_SLAVES)]


def reset_srams():
    for d in _sram:
        d.clear()


# ---------------------------------------------------------------------------
# 复位DUT并初始化所有输入信号
# ---------------------------------------------------------------------------
async def reset_dut(dut):
    """高有效复位 3周期，初始化所有信号"""
    dut.reset.value = 1

    # 主侧初始状态：不发请求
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

    # 从机初始状态：不接受请求，不发响应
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


# ---------------------------------------------------------------------------
# 从机行为模型协程：监听AW/W/AR，产生B/R响应
# ---------------------------------------------------------------------------
async def slave_model(dut, slv_idx):
    """行为模型：一直运行，响应主侧通过解码器转发来的请求"""
    pfx = f"io_slv_{slv_idx}"
    aw_valid = getattr(dut, f"{pfx}_aw_valid")
    aw_ready = getattr(dut, f"{pfx}_aw_ready")
    aw_addr  = getattr(dut, f"{pfx}_aw_payload_addr")
    w_valid  = getattr(dut, f"{pfx}_w_valid")
    w_ready  = getattr(dut, f"{pfx}_w_ready")
    w_data   = getattr(dut, f"{pfx}_w_payload_data")
    w_strb   = getattr(dut, f"{pfx}_w_payload_strb")
    b_valid  = getattr(dut, f"{pfx}_b_valid")
    b_ready  = getattr(dut, f"{pfx}_b_ready")
    b_resp   = getattr(dut, f"{pfx}_b_payload_resp")
    ar_valid = getattr(dut, f"{pfx}_ar_valid")
    ar_ready = getattr(dut, f"{pfx}_ar_ready")
    ar_addr  = getattr(dut, f"{pfx}_ar_payload_addr")
    r_valid  = getattr(dut, f"{pfx}_r_valid")
    r_ready  = getattr(dut, f"{pfx}_r_ready")
    r_data   = getattr(dut, f"{pfx}_r_payload_data")
    r_resp   = getattr(dut, f"{pfx}_r_payload_resp")

    # 持续接受写/读请求
    aw_ready.value = 1
    w_ready.value  = 1
    ar_ready.value = 1

    while True:
        await RisingEdge(dut.clk)

        # AW+W 同拍到达 → 写入内存，发B响应
        if (int(aw_valid.value) and int(aw_ready.value) and
                int(w_valid.value) and int(w_ready.value)):
            addr = int(aw_addr.value)
            data = int(w_data.value)
            strb = int(w_strb.value)
            # 字节选通写入
            old = _sram[slv_idx][addr & ~3]
            new = old
            for bit in range(4):
                if strb & (1 << bit):
                    mask = 0xFF << (bit * 8)
                    new = (new & ~mask) | (data & mask)
            _sram[slv_idx][addr & ~3] = new

            # 发送B响应
            b_valid.value = 1
            b_resp.value  = 0
            await RisingEdge(dut.clk)
            while not int(b_ready.value):
                await RisingEdge(dut.clk)
            b_valid.value = 0

        # AR 到达 → 读内存，发R响应
        elif int(ar_valid.value) and int(ar_ready.value):
            addr = int(ar_addr.value)
            data = _sram[slv_idx][addr & ~3]
            r_data.value  = data
            r_resp.value  = 0
            r_valid.value = 1
            await RisingEdge(dut.clk)
            while not int(r_ready.value):
                await RisingEdge(dut.clk)
            r_valid.value = 0


# ---------------------------------------------------------------------------
# 主侧写事务辅助
# ---------------------------------------------------------------------------
async def mst_write(dut, addr, data, strb=0xF, timeout=200):
    """通过主侧发送AXI Lite写事务，等待B响应，返回resp"""
    dut.io_mst_aw_valid.value = 1
    dut.io_mst_aw_payload_addr.value = addr
    dut.io_mst_aw_payload_prot.value = 0
    dut.io_mst_w_valid.value = 1
    dut.io_mst_w_payload_data.value = data
    dut.io_mst_w_payload_strb.value = strb
    dut.io_mst_b_ready.value = 1

    # 等待AW和W同时被接受
    for _ in range(timeout):
        await RisingEdge(dut.clk)
        aw_rdy = int(dut.io_mst_aw_ready.value)
        w_rdy  = int(dut.io_mst_w_ready.value)
        if aw_rdy and w_rdy:
            break
    else:
        raise TimeoutError(f"mst_write AW/W超时 addr=0x{addr:08X}")

    dut.io_mst_aw_valid.value = 0
    dut.io_mst_w_valid.value = 0

    # 等待B响应
    for _ in range(timeout):
        await RisingEdge(dut.clk)
        if int(dut.io_mst_b_valid.value):
            resp = int(dut.io_mst_b_payload_resp.value)
            await RisingEdge(dut.clk)
            return resp
    raise TimeoutError(f"mst_write B响应超时 addr=0x{addr:08X}")


# ---------------------------------------------------------------------------
# 主侧读事务辅助
# ---------------------------------------------------------------------------
async def mst_read(dut, addr, timeout=200):
    """通过主侧发送AXI Lite读事务，等待R响应，返回(data, resp)"""
    dut.io_mst_ar_valid.value = 1
    dut.io_mst_ar_payload_addr.value = addr
    dut.io_mst_ar_payload_prot.value = 0
    dut.io_mst_r_ready.value = 1

    # 等待AR被接受
    for _ in range(timeout):
        await RisingEdge(dut.clk)
        if int(dut.io_mst_ar_ready.value):
            break
    else:
        raise TimeoutError(f"mst_read AR超时 addr=0x{addr:08X}")

    dut.io_mst_ar_valid.value = 0

    # 等待R响应
    for _ in range(timeout):
        await RisingEdge(dut.clk)
        if int(dut.io_mst_r_valid.value):
            data = int(dut.io_mst_r_payload_data.value)
            resp = int(dut.io_mst_r_payload_resp.value)
            await RisingEdge(dut.clk)
            return data, resp
    raise TimeoutError(f"mst_read R超时 addr=0x{addr:08X}")


# ===========================================================================
# 测试1: 写0x8000_0000 → 路由到slv[0] globalCtrl (addr[15:12] = 0x0)
# ===========================================================================
@cocotb.test()
async def test_globalctrl_route(dut):
    """写0x8000_0000路由到slv[0] (globalCtrl) — addr[15:12]=0x0"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()

    # 启动全部10个从机行为模型
    for i in range(NUM_SLAVES):
        cocotb.start_soon(slave_model(dut, i))

    # 写到globalCtrl地址范围
    resp = await mst_write(dut, 0x80000000, 0xAABBCCDD)
    assert resp == 0, f"期望OKAY(0), 实际={resp}"

    # 验证slv[0]内存被写入
    assert _sram[0][0x80000000 & ~3] == 0xAABBCCDD, \
        f"slv[0](globalCtrl)内存错误: 期望=0xAABBCCDD, 实际=0x{_sram[0][0x80000000 & ~3]:08X}"

    # 其他从机不应有写入
    for i in range(1, NUM_SLAVES):
        assert len(_sram[i]) == 0, f"slv[{i}]不应被写入"

    # 读回验证
    data, resp = await mst_read(dut, 0x80000000)
    assert resp == 0, f"读resp错误: {resp}"
    assert data == 0xAABBCCDD, f"读回数据错误: 期望=0xAABBCCDD, 实际=0x{data:08X}"


# ===========================================================================
# 测试2: 写0x8000_1500 → 路由到slv[1] plluDebug (addr[15:12] = 0x1)
# ===========================================================================
@cocotb.test()
async def test_pllu_debug_route(dut):
    """写0x80001500路由到slv[1] (plluDebug) — addr[15:12]=0x1"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()

    for i in range(NUM_SLAVES):
        cocotb.start_soon(slave_model(dut, i))

    # 写到plluDebug地址（page 0x1）
    test_addr = 0x80001500
    resp = await mst_write(dut, test_addr, 0x11223344)
    assert resp == 0, f"期望OKAY(0), 实际={resp}"

    # 验证slv[1]内存被写入
    assert _sram[1][test_addr & ~3] == 0x11223344, \
        f"slv[1](plluDebug)内存错误: 期望=0x11223344, 实际=0x{_sram[1][test_addr & ~3]:08X}"

    # slv[0]和其他从机不应有写入
    assert len(_sram[0]) == 0, "slv[0](globalCtrl)不应被写入"
    for i in range(2, NUM_SLAVES):
        assert len(_sram[i]) == 0, f"slv[{i}]不应被写入"

    # 测试page 0x4也路由到slv[1]（plluDebug范围0x1-0x4）
    reset_srams()
    test_addr2 = 0x80004080
    resp2 = await mst_write(dut, test_addr2, 0xDEADBEEF)
    assert resp2 == 0, f"page 0x4写resp错误: {resp2}"
    assert _sram[1][test_addr2 & ~3] == 0xDEADBEEF, \
        f"slv[1] page 0x4内存错误: 期望=0xDEADBEEF, 实际=0x{_sram[1][test_addr2 & ~3]:08X}"


# ===========================================================================
# 测试3: 写0x8000_C000 → 路由到slv[9] timer (addr[15:12] = 0xC)
# ===========================================================================
@cocotb.test()
async def test_timer_route(dut):
    """写0x8000C000路由到slv[9] (timer) — addr[15:12]=0xC"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()

    for i in range(NUM_SLAVES):
        cocotb.start_soon(slave_model(dut, i))

    test_addr = 0x8000C000
    resp = await mst_write(dut, test_addr, 0x55AA1234)
    assert resp == 0, f"期望OKAY(0), 实际={resp}"

    # 验证slv[9]内存被写入
    assert _sram[9][test_addr & ~3] == 0x55AA1234, \
        f"slv[9](timer)内存错误: 期望=0x55AA1234, 实际=0x{_sram[9][test_addr & ~3]:08X}"

    # 其他从机不应有写入
    for i in range(9):
        assert len(_sram[i]) == 0, f"slv[{i}]不应被写入"

    # 读回验证
    data, resp = await mst_read(dut, test_addr)
    assert resp == 0, f"读resp错误: {resp}"
    assert data == 0x55AA1234, f"读回数据错误: 期望=0x55AA1234, 实际=0x{data:08X}"


# ===========================================================================
# 测试4: 写0x8000_F000 → DECERR (addr[15:12] = 0xF, 无映射)
# ===========================================================================
@cocotb.test()
async def test_decode_error(dut):
    """写0x8000F000应返回DECERR — addr[15:12]=0xF无映射"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()

    for i in range(NUM_SLAVES):
        cocotb.start_soon(slave_model(dut, i))

    # 写到无映射地址（page 0xF）
    resp = await mst_write(dut, 0x8000F000, 0x12345678)
    assert resp == 3, f"期望DECERR(3), 实际={resp}"

    # 所有从机内存应为空（没有路由到任何从机）
    for i in range(NUM_SLAVES):
        assert len(_sram[i]) == 0, f"slv[{i}]不应被写入（DECERR路径）"

    # 读DECERR地址也应返回DECERR
    data, resp = await mst_read(dut, 0x8000F000)
    assert resp == 3, f"读DECERR地址期望resp=3, 实际={resp}"
