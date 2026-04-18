"""
PlluL2Bridge cocotb 测试
Round-robin仲裁4个PLLU的L2直接访问请求到单个L2 plluPort
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge


# ==================== 辅助函数 ====================

async def reset_dut(dut):
    """复位 DUT"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    dut.reset.value = 1

    # PLLU侧输入
    for i in range(4):
        getattr(dut, f"io_plluReq_{i}").value = 0
        getattr(dut, f"io_plluWr_{i}").value = 0
        getattr(dut, f"io_plluAddr_{i}").value = 0
        getattr(dut, f"io_plluWrData_{i}").value = 0

    # L2侧输入
    dut.io_l2RdData.value = 0
    dut.io_l2Grant.value = 0

    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


# ==================== 测试用例 ====================

@cocotb.test()
async def test_single_request(dut):
    """单个PLLU发起L2请求 — 验证请求信号正确透传

    PLLU 0发起请求: req=1, wr=0, addr=0x100
    验证: io_l2Req=1, io_l2Wr=0, io_l2Addr=0x100
    """
    await reset_dut(dut)

    # PLLU 0发起读请求
    dut.io_plluReq_0.value = 1
    dut.io_plluWr_0.value = 0
    dut.io_plluAddr_0.value = 0x100
    dut.io_plluWrData_0.value = 0

    await RisingEdge(dut.clk)

    # 验证输出
    assert int(dut.io_l2Req.value) == 1, "L2 req should be asserted"
    assert int(dut.io_l2Wr.value) == 0, "L2 wr should be 0 for read"
    assert int(dut.io_l2Addr.value) == 0x100, \
        f"L2 addr should be 0x100, got {int(dut.io_l2Addr.value):#x}"

    # 撤销请求
    dut.io_plluReq_0.value = 0
    await RisingEdge(dut.clk)

    # 无请求时 l2Req 应为 0
    assert int(dut.io_l2Req.value) == 0, "L2 req should be deasserted"


@cocotb.test()
async def test_round_robin(dut):
    """Round-robin仲裁 — 多个PLLU同时请求时轮转调度

    PLLU 0和PLLU 1同时请求。复位后rrPtr=0，所以PLLU 0先获胜。
    grant上升沿后rrPtr移向下一个，之后PLLU 1应获胜。
    """
    await reset_dut(dut)

    # PLLU 0和1同时请求
    dut.io_plluReq_0.value = 1
    dut.io_plluWr_0.value = 0
    dut.io_plluAddr_0.value = 0x100
    dut.io_plluReq_1.value = 1
    dut.io_plluWr_1.value = 1
    dut.io_plluAddr_1.value = 0x200

    await RisingEdge(dut.clk)

    # rrPtr=0, 应选中PLLU 0
    assert int(dut.io_l2Req.value) == 1, "L2 req should be asserted"
    assert int(dut.io_l2Addr.value) == 0x100, \
        f"First round should select PLLU 0 (addr 0x100), got {int(dut.io_l2Addr.value):#x}"
    assert int(dut.io_l2Wr.value) == 0, "PLLU 0 is read, wr should be 0"

    # 模拟L2 grant（winId锁存当前获胜者）
    await RisingEdge(dut.clk)  # 让winId锁存
    dut.io_l2Grant.value = 1
    await RisingEdge(dut.clk)  # grant上升沿, rrPtr前进
    dut.io_l2Grant.value = 0

    # PLLU 0完成，撤销请求
    dut.io_plluReq_0.value = 0
    await RisingEdge(dut.clk)

    # 现在只有PLLU 1请求，rrPtr已移动，PLLU 1应获胜
    assert int(dut.io_l2Req.value) == 1, "L2 req should still be asserted"
    assert int(dut.io_l2Addr.value) == 0x200, \
        f"Second round should select PLLU 1 (addr 0x200), got {int(dut.io_l2Addr.value):#x}"
    assert int(dut.io_l2Wr.value) == 1, "PLLU 1 is write, wr should be 1"


@cocotb.test()
async def test_grant_routing(dut):
    """Grant和rdData路由 — 验证grant和rdData路由回正确PLLU

    PLLU 2发起请求后grant，验证:
    - io_plluGrant_2=1, 其他=0
    - io_plluRdData_2 == io_l2RdData
    """
    await reset_dut(dut)

    # 只有PLLU 2请求
    dut.io_plluReq_2.value = 1
    dut.io_plluWr_2.value = 0
    dut.io_plluAddr_2.value = 0x300

    await RisingEdge(dut.clk)  # selId → 2
    await RisingEdge(dut.clk)  # winId锁存 selId=2

    # L2返回grant + rdData
    dut.io_l2Grant.value = 1
    dut.io_l2RdData.value = 0xDEADBEEF_CAFEBABE_12345678_AABBCCDD

    # 等待grant传播(Icarus需要额外周期)
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    # 验证: 只有PLLU 2获得grant
    assert int(dut.io_plluGrant_0.value) == 0, "PLLU 0 should NOT get grant"
    assert int(dut.io_plluGrant_1.value) == 0, "PLLU 1 should NOT get grant"
    assert int(dut.io_plluGrant_2.value) == 1, "PLLU 2 should get grant"
    assert int(dut.io_plluGrant_3.value) == 0, "PLLU 3 should NOT get grant"

    # 验证: rdData广播到所有PLLU
    expected = 0xDEADBEEF_CAFEBABE_12345678_AABBCCDD
    for i in range(4):
        rd = int(getattr(dut, f"io_plluRdData_{i}").value)
        assert rd == expected, \
            f"PLLU {i} rdData should be {expected:#x}, got {rd:#x}"

    # 撤销
    dut.io_l2Grant.value = 0
    dut.io_plluReq_2.value = 0
    # cocotb .value 到下一拍 posedge 才 sample, 且 readGrantPending
    # 寄存器需要多 1 个周期才能归零, 所以等 2 个 RisingEdge
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    # grant撤销后所有plluGrant应为0
    for i in range(4):
        g = int(getattr(dut, f"io_plluGrant_{i}").value)
        assert g == 0, f"PLLU {i} grant should be 0 after l2Grant deassert"
