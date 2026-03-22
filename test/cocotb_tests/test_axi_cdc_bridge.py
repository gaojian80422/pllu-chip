"""AxiCdcBridge cocotb验证测试

RTL端口 (来自AxiCdcBridge.v, SpinalHDL生成):
  clk / reset         — core时钟域 (500MHz主侧)
  io_clk_io / io_rst_io — io时钟域 (125MHz外设侧)

  axiIn (core侧 slave):
    io_axiIn_aw_valid/ready/payload_addr[7:0]/payload_prot[2:0]
    io_axiIn_w_valid/ready/payload_data[31:0]/payload_strb[3:0]
    io_axiIn_b_valid/ready/payload_resp[1:0]
    io_axiIn_ar_valid/ready/payload_addr[7:0]/payload_prot[2:0]
    io_axiIn_r_valid/ready/payload_data[31:0]/payload_resp[1:0]

  axiOut (io侧 master):
    io_axiOut_aw_valid/ready/payload_addr[7:0]/payload_prot[2:0]
    io_axiOut_w_valid/ready/payload_data[31:0]/payload_strb[3:0]
    io_axiOut_b_valid/ready/payload_resp[1:0]
    io_axiOut_ar_valid/ready/payload_addr[7:0]/payload_prot[2:0]
    io_axiOut_r_valid/ready/payload_data[31:0]/payload_resp[1:0]

测试列表:
  1. test_write_cross_domain   — 写请求从clk_core穿越到clk_io
  2. test_read_cross_domain    — 读请求穿越+响应穿回
  3. test_back_to_back         — 连续4个写事务
  4. test_reset_recovery       — 复位后正常工作
  5. test_concurrent_rw        — 写后立即读
  6. test_data_integrity       — 多个不同数据值的完整性验证

注意: 两个时钟域同时运行，io侧驱动axiOut的ready/valid信号扮演外设角色。
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer, First
from cocotb.utils import get_sim_time


# ---------------------------------------------------------------------------
# 辅助：复位两个时钟域
# ---------------------------------------------------------------------------
async def reset_dut(dut):
    """复位两个时钟域，初始化所有信号"""
    # 初始化所有输入为0
    dut.reset.value = 1
    dut.io_rst_io.value = 1

    # axiIn (core侧) 初始化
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

    # axiOut (io侧) 初始化 — 外设不接受请求
    dut.io_axiOut_aw_ready.value = 0
    dut.io_axiOut_w_ready.value = 0
    dut.io_axiOut_b_valid.value = 0
    dut.io_axiOut_b_payload_resp.value = 0
    dut.io_axiOut_ar_ready.value = 0
    dut.io_axiOut_r_valid.value = 0
    dut.io_axiOut_r_payload_data.value = 0
    dut.io_axiOut_r_payload_resp.value = 0

    # 等待足够的复位周期（两个时钟域都需要）
    for _ in range(5):
        await RisingEdge(dut.clk)
    dut.reset.value = 0
    dut.io_rst_io.value = 0
    # 再等几个周期让两个域都稳定
    for _ in range(4):
        await RisingEdge(dut.clk)


async def wait_core_cycles(dut, n):
    """等待n个core时钟周期"""
    for _ in range(n):
        await RisingEdge(dut.clk)


async def wait_io_cycles(dut, n):
    """等待n个io时钟周期"""
    for _ in range(n):
        await RisingEdge(dut.io_clk_io)


# ---------------------------------------------------------------------------
# 辅助：core侧发起写事务（AW+W），等B响应
# ---------------------------------------------------------------------------
async def core_write(dut, addr, data, timeout_cycles=200):
    """core侧发起AXI写事务，等待B响应，返回resp"""
    dut.io_axiIn_aw_valid.value = 1
    dut.io_axiIn_aw_payload_addr.value = addr
    dut.io_axiIn_aw_payload_prot.value = 0
    dut.io_axiIn_w_valid.value = 1
    dut.io_axiIn_w_payload_data.value = data
    dut.io_axiIn_w_payload_strb.value = 0xF
    dut.io_axiIn_b_ready.value = 1

    # 等待AW握手（aw_ready=1）
    for _ in range(timeout_cycles):
        await RisingEdge(dut.clk)
        if int(dut.io_axiIn_aw_ready.value):
            dut.io_axiIn_aw_valid.value = 0
            break
    else:
        raise TimeoutError("core_write: AW握手超时")

    # 等待W握手（w_ready=1）
    for _ in range(timeout_cycles):
        await RisingEdge(dut.clk)
        if int(dut.io_axiIn_w_ready.value):
            dut.io_axiIn_w_valid.value = 0
            break
    else:
        raise TimeoutError("core_write: W握手超时")

    # 等待B响应
    for _ in range(timeout_cycles):
        await RisingEdge(dut.clk)
        if int(dut.io_axiIn_b_valid.value):
            resp = int(dut.io_axiIn_b_payload_resp.value)
            return resp
    raise TimeoutError("core_write: B响应超时")


# ---------------------------------------------------------------------------
# 辅助：core侧发起读事务（AR），等R响应
# ---------------------------------------------------------------------------
async def core_read(dut, addr, timeout_cycles=200):
    """core侧发起AXI读事务，等待R响应，返回(data, resp)"""
    dut.io_axiIn_ar_valid.value = 1
    dut.io_axiIn_ar_payload_addr.value = addr
    dut.io_axiIn_ar_payload_prot.value = 0
    dut.io_axiIn_r_ready.value = 1

    # 等待AR握手
    for _ in range(timeout_cycles):
        await RisingEdge(dut.clk)
        if int(dut.io_axiIn_ar_ready.value):
            dut.io_axiIn_ar_valid.value = 0
            break
    else:
        raise TimeoutError("core_read: AR握手超时")

    # 等待R响应
    for _ in range(timeout_cycles):
        await RisingEdge(dut.clk)
        if int(dut.io_axiIn_r_valid.value):
            data = int(dut.io_axiIn_r_payload_data.value)
            resp = int(dut.io_axiIn_r_payload_resp.value)
            return data, resp
    raise TimeoutError("core_read: R响应超时")


# ---------------------------------------------------------------------------
# 辅助：io侧作为从设备，接受一笔写事务并回复B
# ---------------------------------------------------------------------------
async def io_accept_write(dut, resp=0, timeout_cycles=500):
    """io侧接受AW+W请求，返回B响应，返回(addr, data, strb)"""
    dut.io_axiOut_aw_ready.value = 1
    dut.io_axiOut_w_ready.value = 1

    # 等待AW握手
    addr = None
    for _ in range(timeout_cycles):
        await RisingEdge(dut.io_clk_io)
        if int(dut.io_axiOut_aw_valid.value):
            addr = int(dut.io_axiOut_aw_payload_addr.value)
            dut.io_axiOut_aw_ready.value = 0
            break
    else:
        dut.io_axiOut_aw_ready.value = 0
        dut.io_axiOut_w_ready.value = 0
        raise TimeoutError("io_accept_write: AW接受超时")

    # 等待W握手
    data = None
    strb = None
    for _ in range(timeout_cycles):
        await RisingEdge(dut.io_clk_io)
        if int(dut.io_axiOut_w_valid.value):
            data = int(dut.io_axiOut_w_payload_data.value)
            strb = int(dut.io_axiOut_w_payload_strb.value)
            dut.io_axiOut_w_ready.value = 0
            break
    else:
        dut.io_axiOut_w_ready.value = 0
        raise TimeoutError("io_accept_write: W接受超时")

    # 发送B响应
    await RisingEdge(dut.io_clk_io)
    dut.io_axiOut_b_valid.value = 1
    dut.io_axiOut_b_payload_resp.value = resp

    # 等待B握手
    for _ in range(timeout_cycles):
        await RisingEdge(dut.io_clk_io)
        if int(dut.io_axiOut_b_ready.value):
            dut.io_axiOut_b_valid.value = 0
            break
    else:
        dut.io_axiOut_b_valid.value = 0
        raise TimeoutError("io_accept_write: B握手超时")

    return addr, data, strb


# ---------------------------------------------------------------------------
# 辅助：io侧作为从设备，接受AR并回复R
# ---------------------------------------------------------------------------
async def io_accept_read(dut, read_data, resp=0, timeout_cycles=500):
    """io侧接受AR请求，发送R响应，返回addr"""
    dut.io_axiOut_ar_ready.value = 1

    # 等待AR握手
    addr = None
    for _ in range(timeout_cycles):
        await RisingEdge(dut.io_clk_io)
        if int(dut.io_axiOut_ar_valid.value):
            addr = int(dut.io_axiOut_ar_payload_addr.value)
            dut.io_axiOut_ar_ready.value = 0
            break
    else:
        dut.io_axiOut_ar_ready.value = 0
        raise TimeoutError("io_accept_read: AR接受超时")

    # 发送R响应
    await RisingEdge(dut.io_clk_io)
    dut.io_axiOut_r_valid.value = 1
    dut.io_axiOut_r_payload_data.value = read_data
    dut.io_axiOut_r_payload_resp.value = resp

    # 等待R握手
    for _ in range(timeout_cycles):
        await RisingEdge(dut.io_clk_io)
        if int(dut.io_axiOut_r_ready.value):
            dut.io_axiOut_r_valid.value = 0
            break
    else:
        dut.io_axiOut_r_valid.value = 0
        raise TimeoutError("io_accept_read: R握手超时")

    return addr


# ---------------------------------------------------------------------------
# 测试1: test_write_cross_domain — 写请求从clk_core穿越到clk_io
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_write_cross_domain(dut):
    """写请求从clk_core穿越到clk_io，io侧正确接收地址和数据"""
    clk_fast = Clock(dut.clk, 2, units="ns")         # 500MHz
    clk_slow = Clock(dut.io_clk_io, 8, units="ns")   # 125MHz
    cocotb.start_soon(clk_fast.start())
    cocotb.start_soon(clk_slow.start())

    await reset_dut(dut)

    target_addr = 0x42
    target_data = 0xDEADBEEF

    # 并发：core侧发写事务，io侧接受
    io_task = cocotb.start_soon(io_accept_write(dut, resp=0))
    resp = await core_write(dut, target_addr, target_data)

    io_result = await io_task

    addr_rcv, data_rcv, strb_rcv = io_result
    assert resp == 0, f"core侧B响应应为0，实际={resp}"
    assert addr_rcv == target_addr, \
        f"io侧地址应为{hex(target_addr)}，实际={hex(addr_rcv)}"
    assert data_rcv == target_data, \
        f"io侧数据应为{hex(target_data)}，实际={hex(data_rcv)}"
    assert strb_rcv == 0xF, f"io侧strb应为0xF，实际={hex(strb_rcv)}"

    dut._log.info("test_write_cross_domain PASSED")


# ---------------------------------------------------------------------------
# 测试2: test_read_cross_domain — 读请求穿越+响应穿回
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_read_cross_domain(dut):
    """读请求从core穿越到io，io侧返回数据穿回core"""
    clk_fast = Clock(dut.clk, 2, units="ns")
    clk_slow = Clock(dut.io_clk_io, 8, units="ns")
    cocotb.start_soon(clk_fast.start())
    cocotb.start_soon(clk_slow.start())

    await reset_dut(dut)

    target_addr = 0x10
    expected_data = 0xCAFEBABE

    io_task = cocotb.start_soon(io_accept_read(dut, read_data=expected_data, resp=0))
    data, resp = await core_read(dut, target_addr)

    addr_rcv = await io_task

    assert resp == 0, f"读响应resp应为0，实际={resp}"
    assert data == expected_data, \
        f"core读取数据应为{hex(expected_data)}，实际={hex(data)}"
    assert addr_rcv == target_addr, \
        f"io侧地址应为{hex(target_addr)}，实际={hex(addr_rcv)}"

    dut._log.info("test_read_cross_domain PASSED")


# ---------------------------------------------------------------------------
# 测试3: test_back_to_back — 连续4个写事务
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_back_to_back(dut):
    """连续4个写事务，每次core→io，验证顺序和数据"""
    clk_fast = Clock(dut.clk, 2, units="ns")
    clk_slow = Clock(dut.io_clk_io, 8, units="ns")
    cocotb.start_soon(clk_fast.start())
    cocotb.start_soon(clk_slow.start())

    await reset_dut(dut)

    transactions = [
        (0x00, 0x11111111),
        (0x04, 0x22222222),
        (0x08, 0x33333333),
        (0x0C, 0x44444444),
    ]

    for addr, data in transactions:
        io_task = cocotb.start_soon(io_accept_write(dut, resp=0))
        resp = await core_write(dut, addr, data)
        addr_rcv, data_rcv, _ = await io_task

        assert resp == 0, f"addr={hex(addr)}: B响应应为0，实际={resp}"
        assert addr_rcv == addr, \
            f"期望地址{hex(addr)}，io侧收到{hex(addr_rcv)}"
        assert data_rcv == data, \
            f"期望数据{hex(data)}，io侧收到{hex(data_rcv)}"

        # 事务间短暂等待
        await wait_core_cycles(dut, 2)

    dut._log.info("test_back_to_back PASSED (4笔写事务)")


# ---------------------------------------------------------------------------
# 测试4: test_reset_recovery — 复位后正常工作
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_reset_recovery(dut):
    """复位后两个时钟域能正常通信"""
    clk_fast = Clock(dut.clk, 2, units="ns")
    clk_slow = Clock(dut.io_clk_io, 8, units="ns")
    cocotb.start_soon(clk_fast.start())
    cocotb.start_soon(clk_slow.start())

    # 第一次复位
    await reset_dut(dut)

    # 执行一笔写事务
    io_task = cocotb.start_soon(io_accept_write(dut, resp=0))
    resp = await core_write(dut, 0x20, 0xABCD1234)
    addr1, data1, _ = await io_task
    assert addr1 == 0x20 and data1 == 0xABCD1234, "第一次写事务失败"

    # 再次复位
    await reset_dut(dut)

    # 复位后再执行写事务
    io_task = cocotb.start_soon(io_accept_write(dut, resp=0))
    resp = await core_write(dut, 0x30, 0x12345678)
    addr2, data2, _ = await io_task

    assert resp == 0, f"复位后B响应应为0，实际={resp}"
    assert addr2 == 0x30, f"复位后地址应为0x30，实际={hex(addr2)}"
    assert data2 == 0x12345678, f"复位后数据错误，实际={hex(data2)}"

    dut._log.info("test_reset_recovery PASSED")


# ---------------------------------------------------------------------------
# 测试5: test_concurrent_rw — 写后立即读
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_concurrent_rw(dut):
    """先执行写事务，再执行读事务（AXI Lite不支持真正并发，顺序执行）"""
    clk_fast = Clock(dut.clk, 2, units="ns")
    clk_slow = Clock(dut.io_clk_io, 8, units="ns")
    cocotb.start_soon(clk_fast.start())
    cocotb.start_soon(clk_slow.start())

    await reset_dut(dut)

    # 写事务
    wr_addr = 0x50
    wr_data = 0x99887766
    io_wr_task = cocotb.start_soon(io_accept_write(dut, resp=0))
    wr_resp = await core_write(dut, wr_addr, wr_data)
    aw_addr, w_data, _ = await io_wr_task

    assert wr_resp == 0, f"写resp应为0，实际={wr_resp}"
    assert aw_addr == wr_addr, f"写地址错误：{hex(aw_addr)}"
    assert w_data == wr_data, f"写数据错误：{hex(w_data)}"

    # 等几个周期后执行读事务
    await wait_core_cycles(dut, 4)

    # 读事务
    rd_addr = 0x54
    rd_data = 0x55AA55AA
    io_rd_task = cocotb.start_soon(io_accept_read(dut, read_data=rd_data, resp=0))
    data, rd_resp = await core_read(dut, rd_addr)

    ar_addr = await io_rd_task

    assert rd_resp == 0, f"读resp应为0，实际={rd_resp}"
    assert data == rd_data, f"读数据应为{hex(rd_data)}，实际={hex(data)}"
    assert ar_addr == rd_addr, f"读地址错误：{hex(ar_addr)}"

    dut._log.info("test_concurrent_rw PASSED")


# ---------------------------------------------------------------------------
# 测试6: test_data_integrity — 多个不同数据值的完整性验证
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_data_integrity(dut):
    """多个不同数据值的写后读完整性验证"""
    clk_fast = Clock(dut.clk, 2, units="ns")
    clk_slow = Clock(dut.io_clk_io, 8, units="ns")
    cocotb.start_soon(clk_fast.start())
    cocotb.start_soon(clk_slow.start())

    await reset_dut(dut)

    # 测试各种边界值和典型值
    test_values = [
        (0x00, 0x00000000),   # 全0
        (0x04, 0xFFFFFFFF),   # 全1
        (0x08, 0x55555555),   # 交替01
        (0x0C, 0xAAAAAAAA),   # 交替10
        (0x10, 0x12345678),   # 递增
        (0x14, 0xDEADBEEF),   # 常用测试值
    ]

    for addr, data in test_values:
        io_wr_task = cocotb.start_soon(io_accept_write(dut, resp=0))
        resp = await core_write(dut, addr, data)
        addr_rcv, data_rcv, _ = await io_wr_task

        assert resp == 0, f"data={hex(data)}: B响应应为0"
        assert addr_rcv == addr, \
            f"data={hex(data)}: 地址错误，期望{hex(addr)}，实际{hex(addr_rcv)}"
        assert data_rcv == data, \
            f"addr={hex(addr)}: 数据损坏，期望{hex(data)}，实际{hex(data_rcv)}"

        await wait_core_cycles(dut, 2)

    dut._log.info(f"test_data_integrity PASSED ({len(test_values)}个不同数据值)")


# ---------------------------------------------------------------------------
# T41: 跨时钟域 100 轮随机读写
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_cdc_random_rw_100_rounds(dut):
    """T41: 100 轮随机地址/数据的跨时钟域读写, 验证数据完整性

    每轮随机选择读或写操作, 写事务验证 io 侧接收数据一致,
    读事务验证 core 侧收到的数据一致。
    """
    import random
    rng = random.Random(42)

    clk_fast = Clock(dut.clk, 2, units="ns")         # 500MHz
    clk_slow = Clock(dut.io_clk_io, 8, units="ns")   # 125MHz
    cocotb.start_soon(clk_fast.start())
    cocotb.start_soon(clk_slow.start())

    await reset_dut(dut)

    for trial in range(100):
        addr = rng.randint(0, 0xFF) & 0xFC  # 4字节对齐
        data = rng.randint(0, 0xFFFFFFFF)
        is_write = rng.choice([True, False])

        if is_write:
            io_task = cocotb.start_soon(io_accept_write(dut, resp=0))
            resp = await core_write(dut, addr, data)
            addr_rcv, data_rcv, _ = await io_task

            assert resp == 0, f"trial {trial}: B响应应为0"
            assert addr_rcv == addr, \
                f"trial {trial}: 写地址不一致 {hex(addr_rcv)} != {hex(addr)}"
            assert data_rcv == data, \
                f"trial {trial}: 写数据不一致 {hex(data_rcv)} != {hex(data)}"
        else:
            io_task = cocotb.start_soon(
                io_accept_read(dut, read_data=data, resp=0)
            )
            rd_data, rd_resp = await core_read(dut, addr)
            addr_rcv = await io_task

            assert rd_resp == 0, f"trial {trial}: 读resp应为0"
            assert rd_data == data, \
                f"trial {trial}: 读数据不一致 {hex(rd_data)} != {hex(data)}"
            assert addr_rcv == addr, \
                f"trial {trial}: 读地址不一致 {hex(addr_rcv)} != {hex(addr)}"

        # 事务间短暂等待
        await wait_core_cycles(dut, 2)

    dut._log.info("test_cdc_random_rw_100_rounds PASSED")


# ---------------------------------------------------------------------------
# T44: 异步复位释放后功能正确
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_async_reset_release(dut):
    """T44: 异步复位释放后两个时钟域能正常通信

    在非时钟边沿释放复位, 验证 CDC 桥不会因亚稳态而锁死。
    释放后执行写+读事务, 验证功能正确。
    """
    clk_fast = Clock(dut.clk, 2, units="ns")         # 500MHz
    clk_slow = Clock(dut.io_clk_io, 8, units="ns")   # 125MHz
    cocotb.start_soon(clk_fast.start())
    cocotb.start_soon(clk_slow.start())

    # 拉高复位
    dut.reset.value = 1
    dut.io_rst_io.value = 1

    # 初始化所有输入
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

    # 保持复位几个周期
    for _ in range(5):
        await RisingEdge(dut.clk)

    # 在非时钟边沿释放复位 (异步释放)
    await Timer(1, units="ns")  # 偏移半周期
    dut.reset.value = 0
    dut.io_rst_io.value = 0

    # 等待足够多周期让两个域稳定
    for _ in range(10):
        await RisingEdge(dut.clk)

    # 执行写事务验证功能正确
    io_task = cocotb.start_soon(io_accept_write(dut, resp=0))
    resp = await core_write(dut, 0x10, 0xBEEFCAFE)
    addr_rcv, data_rcv, _ = await io_task

    assert resp == 0, f"异步复位释放后写 B 响应应为 0, 实际={resp}"
    assert addr_rcv == 0x10, f"地址不一致: {hex(addr_rcv)}"
    assert data_rcv == 0xBEEFCAFE, f"数据不一致: {hex(data_rcv)}"

    await wait_core_cycles(dut, 4)

    # 执行读事务验证功能正确
    io_task = cocotb.start_soon(
        io_accept_read(dut, read_data=0x12345678, resp=0)
    )
    data, rd_resp = await core_read(dut, 0x20)
    addr_rcv = await io_task

    assert rd_resp == 0, f"读 resp 应为 0, 实际={rd_resp}"
    assert data == 0x12345678, f"读数据不一致: {hex(data)}"
    assert addr_rcv == 0x20, f"读地址不一致: {hex(addr_rcv)}"

    dut._log.info("test_async_reset_release PASSED")
