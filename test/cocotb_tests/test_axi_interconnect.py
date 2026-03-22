"""AxiInterconnectSim cocotb验证测试 (8个测试)

RTL端口 (来自AxiInterconnectSim.v, SpinalHDL生成, simMode=true, 3个从机):
  主侧 (CPU视角 — DUT作为从机接收请求):
    io_mst_aw_valid / io_mst_aw_ready / io_mst_aw_payload_addr[31:0] / io_mst_aw_payload_prot[2:0]
    io_mst_w_valid  / io_mst_w_ready  / io_mst_w_payload_data[31:0]  / io_mst_w_payload_strb[3:0]
    io_mst_b_valid  / io_mst_b_ready  / io_mst_b_payload_resp[1:0]
    io_mst_ar_valid / io_mst_ar_ready / io_mst_ar_payload_addr[31:0] / io_mst_ar_payload_prot[2:0]
    io_mst_r_valid  / io_mst_r_ready  / io_mst_r_payload_data[31:0]  / io_mst_r_payload_resp[1:0]
  从机侧 (DUT驱动外设 — cocotb扮演从机响应):
    io_slv0_aw_valid/ready/payload_addr[31:0]/payload_prot[2:0]
    io_slv0_w_valid/ready/payload_data[31:0]/payload_strb[3:0]
    io_slv0_b_valid/ready/payload_resp[1:0]
    io_slv0_ar_valid/ready/payload_addr[31:0]/payload_prot[2:0]
    io_slv0_r_valid/ready/payload_data[31:0]/payload_resp[1:0]
    (slv1, slv2 类似)
  时钟/复位: clk / reset (高有效)

地址映射 (simMode=true):
  slave0: 0x0000_0000 - 0x0000_03FF (1KB)
  slave1: 0x0000_1000 - 0x0000_13FF (1KB at 0x1000)
  slave2: 0x0000_2000 - 0x0000_23FF (1KB at 0x2000)

测试策略:
  cocotb同时扮演: CPU主侧(驱动 io_mst_*) + 3个从机(驱动 io_slvN_aw_ready/w_ready/b_valid/ar_ready/r_valid)
  从机使用简单SRAM行为模型(Python字典存储数据)

测试列表:
  1. test_decode_slave0   — 地址0x00 → slv0 AW/W通道有效
  2. test_decode_slave1   — 地址0x1000 → slv1有效
  3. test_decode_slave2   — 地址0x2000 → slv2有效
  4. test_write_read_slave0 — 完整写→读往返验证，从机0
  5. test_write_read_slave1 — 完整往返，从机1
  6. test_sequential_access — 写slv0+slv1，再读回两个值
  7. test_all_slaves      — 写和读全部3个从机
  8. test_address_boundary — 测试地址范围边界
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer
from collections import defaultdict

# ---------------------------------------------------------------------------
# 从机SRAM行为模型
# ---------------------------------------------------------------------------
# 每个从机独立的内存字典: addr(int) → data(int)
_sram = [defaultdict(int) for _ in range(3)]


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


# ---------------------------------------------------------------------------
# 从机行为模型协程：监听AW/W/AR，产生B/R响应，更新内存字典
# ---------------------------------------------------------------------------
async def slave_model(dut, slv_idx):
    """行为模型：一直运行，响应主侧通过互联转发来的请求"""
    pfx = f"io_slv{slv_idx}"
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
        if int(aw_valid.value) and int(aw_ready.value) and int(w_valid.value) and int(w_ready.value):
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
            # 等待主侧接受B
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
            # 等待主侧接受R
            await RisingEdge(dut.clk)
            while not int(r_ready.value):
                await RisingEdge(dut.clk)
            r_valid.value = 0


# ---------------------------------------------------------------------------
# 主侧写事务辅助
# ---------------------------------------------------------------------------
async def mst_write(dut, addr, data, strb=0xF, timeout=200):
    """通过主侧发送AXI Lite写事务（AW+W同时），等待B响应"""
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
    """通过主侧发送AXI Lite读事务，等待R响应并返回(data, resp)"""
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
# 测试1: 地址0x0000 → slv0 AW有效 (解码验证)
# ===========================================================================
@cocotb.test()
async def test_decode_slave0(dut):
    """地址0x0000路由到slv0 — AW通道有效"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()

    # 启动3个从机行为模型
    for i in range(3):
        cocotb.start_soon(slave_model(dut, i))

    # 发送写请求到地址0x0000（slv0范围）
    resp = await mst_write(dut, 0x0000, 0xAABBCCDD)
    assert resp == 0, f"期望OKAY(0), 实际={resp}"

    # 验证slv0内存被写入
    assert _sram[0][0x0000] == 0xAABBCCDD, \
        f"slv0内存[0x0000]错误: 期望=0xAABBCCDD, 实际=0x{_sram[0][0x0000]:08X}"
    # slv1, slv2不应有写入
    assert len(_sram[1]) == 0, "slv1不应被写入"
    assert len(_sram[2]) == 0, "slv2不应被写入"


# ===========================================================================
# 测试2: 地址0x1000 → slv1 AW有效 (解码验证)
# ===========================================================================
@cocotb.test()
async def test_decode_slave1(dut):
    """地址0x1000路由到slv1"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()

    for i in range(3):
        cocotb.start_soon(slave_model(dut, i))

    resp = await mst_write(dut, 0x1000, 0x11223344)
    assert resp == 0, f"期望OKAY(0), 实际={resp}"

    assert _sram[1][0x1000] == 0x11223344, \
        f"slv1内存[0x1000]错误: 期望=0x11223344, 实际=0x{_sram[1][0x1000]:08X}"
    assert len(_sram[0]) == 0, "slv0不应被写入"
    assert len(_sram[2]) == 0, "slv2不应被写入"


# ===========================================================================
# 测试3: 地址0x2000 → slv2 AW有效 (解码验证)
# ===========================================================================
@cocotb.test()
async def test_decode_slave2(dut):
    """地址0x2000路由到slv2"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()

    for i in range(3):
        cocotb.start_soon(slave_model(dut, i))

    resp = await mst_write(dut, 0x2000, 0xDEADBEEF)
    assert resp == 0, f"期望OKAY(0), 实际={resp}"

    assert _sram[2][0x2000] == 0xDEADBEEF, \
        f"slv2内存[0x2000]错误: 期望=0xDEADBEEF, 实际=0x{_sram[2][0x2000]:08X}"
    assert len(_sram[0]) == 0, "slv0不应被写入"
    assert len(_sram[1]) == 0, "slv1不应被写入"


# ===========================================================================
# 测试4: 完整写→读往返，从机0
# ===========================================================================
@cocotb.test()
async def test_write_read_slave0(dut):
    """写slv0地址0x0004→读回验证"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()

    for i in range(3):
        cocotb.start_soon(slave_model(dut, i))

    # 写
    resp = await mst_write(dut, 0x0004, 0x12345678)
    assert resp == 0

    # 读回
    data, resp = await mst_read(dut, 0x0004)
    assert resp == 0, f"读resp错误: {resp}"
    assert data == 0x12345678, \
        f"读回数据错误: 期望=0x12345678, 实际=0x{data:08X}"


# ===========================================================================
# 测试5: 完整写→读往返，从机1
# ===========================================================================
@cocotb.test()
async def test_write_read_slave1(dut):
    """写slv1地址0x100C→读回验证"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()

    for i in range(3):
        cocotb.start_soon(slave_model(dut, i))

    resp = await mst_write(dut, 0x100C, 0xCAFEBABE)
    assert resp == 0

    data, resp = await mst_read(dut, 0x100C)
    assert resp == 0
    assert data == 0xCAFEBABE, \
        f"读回数据错误: 期望=0xCAFEBABE, 实际=0x{data:08X}"


# ===========================================================================
# 测试6: 顺序访问 — 写slv0, 写slv1, 读回两个值
# ===========================================================================
@cocotb.test()
async def test_sequential_access(dut):
    """顺序写slv0和slv1，再读回验证地址独立性"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()

    for i in range(3):
        cocotb.start_soon(slave_model(dut, i))

    # 写slv0
    await mst_write(dut, 0x0008, 0xAAAABBBB)
    # 写slv1
    await mst_write(dut, 0x1008, 0xCCCCDDDD)

    # 读回slv0
    d0, r0 = await mst_read(dut, 0x0008)
    assert r0 == 0
    assert d0 == 0xAAAABBBB, f"slv0读回错误: 期望=0xAAAABBBB, 实际=0x{d0:08X}"

    # 读回slv1
    d1, r1 = await mst_read(dut, 0x1008)
    assert r1 == 0
    assert d1 == 0xCCCCDDDD, f"slv1读回错误: 期望=0xCCCCDDDD, 实际=0x{d1:08X}"


# ===========================================================================
# 测试7: 全部3个从机写和读
# ===========================================================================
@cocotb.test()
async def test_all_slaves(dut):
    """写和读全部3个从机，验证地址路由正确"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()

    for i in range(3):
        cocotb.start_soon(slave_model(dut, i))

    test_cases = [
        (0x0000_0010, 0xA1B2C3D4),  # slv0
        (0x0000_1010, 0xE5F60718),  # slv1
        (0x0000_2010, 0x12ABCDEF),  # slv2
    ]

    # 全部写入
    for addr, data in test_cases:
        resp = await mst_write(dut, addr, data)
        assert resp == 0, f"写地址0x{addr:08X}失败 resp={resp}"

    # 全部读回
    for addr, expected in test_cases:
        data, resp = await mst_read(dut, addr)
        assert resp == 0, f"读地址0x{addr:08X}失败 resp={resp}"
        assert data == expected, \
            f"地址0x{addr:08X}读回错误: 期望=0x{expected:08X}, 实际=0x{data:08X}"


# ===========================================================================
# 测试8: 地址边界测试
# ===========================================================================
@cocotb.test()
async def test_address_boundary(dut):
    """测试各从机地址范围的边界值"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()

    for i in range(3):
        cocotb.start_soon(slave_model(dut, i))

    # slv0: 起始0x0000，最后4字节对齐地址 0x03FC
    await mst_write(dut, 0x0000, 0xA0000001)
    await mst_write(dut, 0x03FC, 0xA000FFFF)

    d0_start, _ = await mst_read(dut, 0x0000)
    d0_end,   _ = await mst_read(dut, 0x03FC)
    assert d0_start == 0xA0000001, \
        f"slv0起始地址错误: 期望=0xA0000001, 实际=0x{d0_start:08X}"
    assert d0_end == 0xA000FFFF, \
        f"slv0末尾地址错误: 期望=0xA000FFFF, 实际=0x{d0_end:08X}"

    # slv1: 起始0x1000，末尾0x13FC
    await mst_write(dut, 0x1000, 0xB0000001)
    await mst_write(dut, 0x13FC, 0xB000FFFF)

    d1_start, _ = await mst_read(dut, 0x1000)
    d1_end,   _ = await mst_read(dut, 0x13FC)
    assert d1_start == 0xB0000001, \
        f"slv1起始地址错误: 期望=0xB0000001, 实际=0x{d1_start:08X}"
    assert d1_end == 0xB000FFFF, \
        f"slv1末尾地址错误: 期望=0xB000FFFF, 实际=0x{d1_end:08X}"

    # slv2: 起始0x2000，末尾0x23FC
    await mst_write(dut, 0x2000, 0xC0000001)
    await mst_write(dut, 0x23FC, 0xC000FFFF)

    d2_start, _ = await mst_read(dut, 0x2000)
    d2_end,   _ = await mst_read(dut, 0x23FC)
    assert d2_start == 0xC0000001, \
        f"slv2起始地址错误: 期望=0xC0000001, 实际=0x{d2_start:08X}"
    assert d2_end == 0xC000FFFF, \
        f"slv2末尾地址错误: 期望=0xC000FFFF, 实际=0x{d2_end:08X}"


# ===========================================================================
# 测试9: T55 — 未映射地址访问, 验证总线不死锁
# ===========================================================================
@cocotb.test()
async def test_unmapped_address_response(dut):
    """T55: 未映射地址(超出所有从机范围)访问后总线不死锁

    地址映射: slv0=0x0000-0x03FF, slv1=0x1000-0x13FF, slv2=0x2000-0x23FF
    访问0x5000(未映射)后, 再访问slv0地址应仍然正常工作。
    """
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()

    for i in range(3):
        cocotb.start_soon(slave_model(dut, i))

    # 尝试写未映射地址 0x5000 (可能超时或返回DECERR)
    # 用较短超时, 预期可能失败
    unmapped_ok = True
    try:
        resp = await mst_write(dut, 0x5000, 0xBAADF00D, timeout=50)
        # 如果收到响应, resp可能是DECERR(3)或SLVERR(2)
        dut._log.info(f"未映射地址写响应: resp={resp}")
    except TimeoutError:
        # 超时也是合理行为 — 未映射地址无从机响应
        unmapped_ok = False
        dut._log.info("未映射地址写超时 — 预期行为")

    # 关键验证: 总线恢复后仍能正常工作
    # 如果超时, 需要清除主侧信号避免干扰
    dut.io_mst_aw_valid.value = 0
    dut.io_mst_w_valid.value = 0
    dut.io_mst_ar_valid.value = 0
    for _ in range(5):
        await RisingEdge(dut.clk)

    # 正常写读slv0, 验证总线未死锁
    resp = await mst_write(dut, 0x0000, 0x12345678)
    assert resp == 0, f"恢复后写slv0失败: resp={resp}"

    data, resp = await mst_read(dut, 0x0000)
    assert resp == 0, f"恢复后读slv0失败: resp={resp}"
    assert data == 0x12345678, \
        f"恢复后读回错误: 期望=0x12345678, 实际=0x{data:08X}"


# ===========================================================================
# 测试10: T56 — 双master同时访问仲裁 (顺序交替模拟)
# ===========================================================================
@cocotb.test()
async def test_dual_master_arbitration(dut):
    """T56: 模拟双master竞争 — 交替快速发起请求验证仲裁不死锁

    本DUT是单master接口, 通过快速交替发起不同从机的请求模拟竞争。
    验证: 快速连续写入3个不同从机, 然后全部读回, 数据正确且无死锁。
    """
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)
    reset_srams()

    for i in range(3):
        cocotb.start_soon(slave_model(dut, i))

    # 快速连续写入3个不同从机
    test_data = [
        (0x0000, 0xAAAA1111),  # slv0
        (0x1000, 0xBBBB2222),  # slv1
        (0x2000, 0xCCCC3333),  # slv2
    ]

    for addr, data in test_data:
        resp = await mst_write(dut, addr, data)
        assert resp == 0, f"快速写入 addr=0x{addr:04X} 失败: resp={resp}"

    # 再快速连续写一轮不同数据
    test_data2 = [
        (0x0004, 0xDDDD4444),
        (0x1004, 0xEEEE5555),
        (0x2004, 0xFFFF6666),
    ]
    for addr, data in test_data2:
        resp = await mst_write(dut, addr, data)
        assert resp == 0, f"第二轮写入 addr=0x{addr:04X} 失败: resp={resp}"

    # 全部读回验证
    for addr, expected in test_data + test_data2:
        data, resp = await mst_read(dut, addr)
        assert resp == 0, f"读回 addr=0x{addr:04X} resp错误: {resp}"
        assert data == expected, \
            f"addr=0x{addr:04X}: 期望=0x{expected:08X}, 实际=0x{data:08X}"
