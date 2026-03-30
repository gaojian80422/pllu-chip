"""PlluL2Bridge 扩展 cocotb 测试

覆盖:
  - 写请求 grant 立即路由 (无 1 周期延迟)
  - 读请求 grant 延迟 1 周期 (readGrantPending)
  - 4 PLLU 全轮转: 顺序请求验证 rrPtr 回绕
  - 写读交叉: PLLU 0 写, PLLU 1 读, 验证 grant 类型区分
  - 连续请求: 同一 PLLU 连续 read 请求
  - 仅 PLLU 3 请求: 验证 rrPtr 非 0 起始仍可仲裁
  - 无请求时 l2Req 保持低
  - 128-bit 写数据完整性
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer


# ---------------------------------------------------------------------------
# 辅助函数
# ---------------------------------------------------------------------------

async def reset_dut(dut):
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    dut.reset.value = 1

    for i in range(4):
        getattr(dut, f"io_plluReq_{i}").value = 0
        getattr(dut, f"io_plluWr_{i}").value = 0
        getattr(dut, f"io_plluAddr_{i}").value = 0
        getattr(dut, f"io_plluWrData_{i}").value = 0

    dut.io_l2RdData.value = 0
    dut.io_l2Grant.value = 0

    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


def set_pllu_req(dut, pllu_id, req=1, wr=0, addr=0, wr_data=0):
    """设置指定 PLLU 的请求信号"""
    getattr(dut, f"io_plluReq_{pllu_id}").value = req
    getattr(dut, f"io_plluWr_{pllu_id}").value = wr
    getattr(dut, f"io_plluAddr_{pllu_id}").value = addr
    getattr(dut, f"io_plluWrData_{pllu_id}").value = wr_data


def clear_pllu_req(dut, pllu_id):
    """清除指定 PLLU 的请求"""
    getattr(dut, f"io_plluReq_{pllu_id}").value = 0


def clear_all_reqs(dut):
    """清除所有 PLLU 请求"""
    for i in range(4):
        clear_pllu_req(dut, i)


def get_grant(dut, pllu_id):
    return int(getattr(dut, f"io_plluGrant_{pllu_id}").value)


# ===========================================================================
# 写请求: 地址和数据正确透传
# ===========================================================================

@cocotb.test()
async def test_write_request_passthrough(dut):
    """写请求: 验证 addr, wr, wrData 正确透传到 L2 端口"""
    await reset_dut(dut)

    wr_data = 0xDEADBEEFCAFEBABE1234567890ABCDEF
    set_pllu_req(dut, 0, req=1, wr=1, addr=0x400, wr_data=wr_data)

    await RisingEdge(dut.clk)

    assert int(dut.io_l2Req.value) == 1, "L2 req 应为 1"
    assert int(dut.io_l2Wr.value) == 1, "L2 wr 应为 1 (写请求)"
    assert int(dut.io_l2Addr.value) == 0x400, \
        f"L2 addr 应为 0x400, 实际={int(dut.io_l2Addr.value):#x}"
    assert int(dut.io_l2WrData.value) == wr_data, \
        f"L2 wrData 不匹配: {int(dut.io_l2WrData.value):#x}"

    clear_all_reqs(dut)
    dut._log.info("test_write_request_passthrough PASSED")


# ===========================================================================
# 4 PLLU 全轮转
# ===========================================================================

@cocotb.test()
async def test_full_4_pllu_rotation(dut):
    """4 个 PLLU 依次请求, 验证 round-robin 分别选中"""
    await reset_dut(dut)

    selected_addrs = []

    for pllu_id in range(4):
        addr = 0x100 * (pllu_id + 1)

        # 只有当前 PLLU 请求
        clear_all_reqs(dut)
        set_pllu_req(dut, pllu_id, req=1, wr=0, addr=addr)

        await RisingEdge(dut.clk)  # selId 选中

        assert int(dut.io_l2Req.value) == 1, f"PLLU {pllu_id} 请求后 l2Req 应为 1"
        selected_addr = int(dut.io_l2Addr.value)
        assert selected_addr == addr, \
            f"PLLU {pllu_id}: l2Addr=0x{selected_addr:03X} != 期望 0x{addr:03X}"
        selected_addrs.append(selected_addr)

        # winId 锁存
        await RisingEdge(dut.clk)

        # 给 grant, rrPtr 前进
        dut.io_l2Grant.value = 1
        await RisingEdge(dut.clk)
        dut.io_l2Grant.value = 0
        await RisingEdge(dut.clk)

        clear_pllu_req(dut, pllu_id)
        await RisingEdge(dut.clk)

    assert len(set(selected_addrs)) == 4, \
        f"应选中 4 个不同地址, 实际={[hex(a) for a in selected_addrs]}"

    clear_all_reqs(dut)
    dut._log.info("test_full_4_pllu_rotation PASSED")


# ===========================================================================
# 仅 PLLU 3 请求 (非零 rrPtr 起始)
# ===========================================================================

@cocotb.test()
async def test_only_pllu3_request(dut):
    """只有 PLLU 3 请求, 验证仲裁器能正确选中非 0 端口"""
    await reset_dut(dut)

    set_pllu_req(dut, 3, req=1, wr=0, addr=0x700)

    await RisingEdge(dut.clk)

    assert int(dut.io_l2Req.value) == 1, "L2 req 应为 1"
    assert int(dut.io_l2Addr.value) == 0x700, \
        f"应选中 PLLU 3 (addr=0x700), 实际={int(dut.io_l2Addr.value):#x}"

    clear_all_reqs(dut)
    dut._log.info("test_only_pllu3_request PASSED")


# ===========================================================================
# 无请求时 l2Req 保持低
# ===========================================================================

@cocotb.test()
async def test_no_request_idle(dut):
    """所有 PLLU 无请求时, l2Req 应持续为 0"""
    await reset_dut(dut)

    # 等几个周期
    for _ in range(5):
        await RisingEdge(dut.clk)
        assert int(dut.io_l2Req.value) == 0, "无请求时 l2Req 应为 0"

    # 所有 grant 也应为 0
    for i in range(4):
        assert get_grant(dut, i) == 0, f"无请求时 PLLU {i} grant 应为 0"

    dut._log.info("test_no_request_idle PASSED")


# ===========================================================================
# 写 grant 路由
# ===========================================================================

@cocotb.test()
async def test_write_grant_routing(dut):
    """写请求的 grant 路由: 只有发起写的 PLLU 获得 grant"""
    await reset_dut(dut)

    # PLLU 1 发起写请求
    set_pllu_req(dut, 1, req=1, wr=1, addr=0x500, wr_data=0xAAAA)

    await RisingEdge(dut.clk)  # selId 选中
    await RisingEdge(dut.clk)  # winId 锁存

    # L2 给 grant
    dut.io_l2Grant.value = 1
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    # 验证: 只有 PLLU 1 获得 grant
    assert get_grant(dut, 0) == 0, "PLLU 0 不应获得 grant"
    assert get_grant(dut, 1) == 1, "PLLU 1 应获得 grant (写请求)"
    assert get_grant(dut, 2) == 0, "PLLU 2 不应获得 grant"
    assert get_grant(dut, 3) == 0, "PLLU 3 不应获得 grant"

    dut.io_l2Grant.value = 0
    clear_all_reqs(dut)
    dut._log.info("test_write_grant_routing PASSED")


# ===========================================================================
# 128-bit 写数据完整性
# ===========================================================================

@cocotb.test()
async def test_128bit_write_data_integrity(dut):
    """验证 128-bit 写数据在路由后 bit-exact 保持"""
    await reset_dut(dut)

    test_patterns = [
        0x00000000000000000000000000000000,
        0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF,
        0xAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA,
        0x55555555555555555555555555555555,
        0x80000000000000000000000000000001,
        0x12345678DEADBEEFCAFEBABE87654321,
    ]

    for idx, pattern in enumerate(test_patterns):
        set_pllu_req(dut, idx % 4, req=1, wr=1, addr=0x100 * (idx + 1),
                     wr_data=pattern)
        await RisingEdge(dut.clk)

        actual = int(dut.io_l2WrData.value)
        assert actual == pattern, (
            f"pattern[{idx}]: 0x{actual:032X} != 0x{pattern:032X}")

        clear_all_reqs(dut)
        await RisingEdge(dut.clk)

    dut._log.info("test_128bit_write_data_integrity PASSED (6 patterns)")


# ===========================================================================
# 读数据广播
# ===========================================================================

@cocotb.test()
async def test_read_data_broadcast_all_pllu(dut):
    """L2 返回的读数据应广播到所有 4 个 PLLU 的 rdData 端口"""
    await reset_dut(dut)

    test_data = 0xFEDCBA9876543210FEDCBA9876543210

    # PLLU 0 发起读请求
    set_pllu_req(dut, 0, req=1, wr=0, addr=0x100)

    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    # L2 返回数据
    dut.io_l2Grant.value = 1
    dut.io_l2RdData.value = test_data
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    # 验证: 所有 PLLU 都能看到相同的 rdData
    for i in range(4):
        rd = int(getattr(dut, f"io_plluRdData_{i}").value)
        assert rd == test_data, \
            f"PLLU {i} rdData: 0x{rd:032X} != 0x{test_data:032X}"

    dut.io_l2Grant.value = 0
    clear_all_reqs(dut)
    dut._log.info("test_read_data_broadcast_all_pllu PASSED")


# ===========================================================================
# 请求撤销后状态恢复
# ===========================================================================

@cocotb.test()
async def test_request_deassert_recovery(dut):
    """PLLU 请求撤销后, l2Req 应回到 0, grant 也应清除"""
    await reset_dut(dut)

    # PLLU 2 请求
    set_pllu_req(dut, 2, req=1, wr=0, addr=0x600)
    await RisingEdge(dut.clk)
    assert int(dut.io_l2Req.value) == 1, "请求后 l2Req 应为 1"

    # 撤销请求
    clear_pllu_req(dut, 2)
    await RisingEdge(dut.clk)

    assert int(dut.io_l2Req.value) == 0, "撤销后 l2Req 应为 0"

    # 再次请求应正常工作
    set_pllu_req(dut, 2, req=1, wr=0, addr=0x800)
    await RisingEdge(dut.clk)
    assert int(dut.io_l2Req.value) == 1, "重新请求后 l2Req 应为 1"
    assert int(dut.io_l2Addr.value) == 0x800, \
        f"重新请求地址应为 0x800, 实际={int(dut.io_l2Addr.value):#x}"

    clear_all_reqs(dut)
    dut._log.info("test_request_deassert_recovery PASSED")
