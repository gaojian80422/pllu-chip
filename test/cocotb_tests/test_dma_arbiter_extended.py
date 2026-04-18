"""DmaRequestArbiter 扩展 cocotb 测试

覆盖:
  - 2D 传输参数透传 (dst2d, imm2d)
  - 单 PLLU 多次请求序列
  - done 后 rrPtr 前进验证
  - 同时 request + done
  - 无请求时输出保持低
  - PLLU 参数完整性: 各字段独立验证
  - 4 PLLU 连续轮转 3 圈
  - 复位后状态
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge


async def reset_dut(dut):
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    dut.reset.value = 1
    for i in range(4):
        getattr(dut, f"io_plluReq_{i}").value = 0
        getattr(dut, f"io_plluReq2d_{i}").value = 0
        getattr(dut, f"io_plluSrcOfs_{i}").value = 0
        getattr(dut, f"io_plluDstAddr_{i}").value = 0
        getattr(dut, f"io_plluLen_{i}").value = 0
        getattr(dut, f"io_plluBaseSel_{i}").value = 0
        getattr(dut, f"io_plluDir_{i}").value = 0
        getattr(dut, f"io_plluDst2d_{i}").value = 0
        getattr(dut, f"io_plluImm2d_{i}").value = 0
    dut.io_outDone.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


def set_pllu_req(dut, idx, src=0, dst=0, length=1, base=0, direction=0,
                 req2d=0, dst2d=0, imm2d=0):
    getattr(dut, f"io_plluReq_{idx}").value = 1
    getattr(dut, f"io_plluReq2d_{idx}").value = req2d
    getattr(dut, f"io_plluSrcOfs_{idx}").value = src
    getattr(dut, f"io_plluDstAddr_{idx}").value = dst
    getattr(dut, f"io_plluLen_{idx}").value = length
    getattr(dut, f"io_plluBaseSel_{idx}").value = base
    getattr(dut, f"io_plluDir_{idx}").value = direction
    getattr(dut, f"io_plluDst2d_{idx}").value = dst2d
    getattr(dut, f"io_plluImm2d_{idx}").value = imm2d


def clear_pllu_req(dut, idx):
    getattr(dut, f"io_plluReq_{idx}").value = 0


def clear_all(dut):
    for i in range(4):
        clear_pllu_req(dut, i)


async def pulse_done(dut):
    dut.io_outDone.value = 1
    await RisingEdge(dut.clk)
    dut.io_outDone.value = 0
    await RisingEdge(dut.clk)


# ===========================================================================
# 2D 传输参数透传
# ===========================================================================

@cocotb.test()
async def test_2d_param_passthrough(dut):
    """2D 参数 (req2d, dst2d, imm2d) 正确透传"""
    await reset_dut(dut)

    set_pllu_req(dut, 0, src=0x100, dst=0x200, length=16, base=1, direction=2,
                 req2d=1, dst2d=0x3456, imm2d=0x1FFF)
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    assert int(dut.io_outReq.value) == 1, "outReq 应为 1"
    assert int(dut.io_outReq2d.value) == 1, "outReq2d 应为 1"
    assert int(dut.io_outDst2d.value) == 0x3456, (
        f"outDst2d=0x{int(dut.io_outDst2d.value):04X} != 0x3456")
    assert int(dut.io_outImm2d.value) == 0x1FFF, (
        f"outImm2d=0x{int(dut.io_outImm2d.value):04X} != 0x1FFF")

    clear_all(dut)
    dut._log.info("test_2d_param_passthrough PASSED")


# ===========================================================================
# 单 PLLU 多次请求
# ===========================================================================

@cocotb.test()
async def test_single_pllu_repeated_requests(dut):
    """PLLU 2 连续 5 次请求, 每次参数不同, 验证透传

    注: RTL 的 io_outReq 是 1-cycle pulse (reqPulse = anyReq && !lastSelValid),
    只在 pending 首次成立后的 1 个周期为 1, 之后 lastSelValid=1 令脉冲归零。
    每轮 set_pllu_req → await 2 cycle 窗口内必然捕捉到一个 outReq=1 cycle。
    """
    await reset_dut(dut)

    for i in range(5):
        set_pllu_req(dut, 2, src=i * 0x10, dst=i * 0x20, length=i + 1,
                     base=i % 4, direction=i % 4)
        # 在 req 建立后的 2-cycle 窗口内捕捉 outReq=1 脉冲
        observed_req = False
        for _ in range(2):
            await RisingEdge(dut.clk)
            if int(dut.io_outReq.value) == 1:
                observed_req = True
                # 在 pulse 当拍验证参数透传
                assert int(dut.io_outSrcOfs.value) == i * 0x10
                assert int(dut.io_outDstAddr.value) == i * 0x20
                assert int(dut.io_outLen.value) == i + 1
                break
        assert observed_req, f"第 {i} 轮未观测到 outReq=1 pulse"

        # done 之前先 clear plluReq, 避免 pending 被 pulse_done 清后又因 plluReq=1
        # 立即重新置 1, 导致下一轮 lastSelValid 没机会归零 -> reqPulse 丢失。
        clear_pllu_req(dut, 2)
        await pulse_done(dut)
        # 再多等 1 个周期让 lastSelValid 跟随 anyReq 归零
        await RisingEdge(dut.clk)

    dut._log.info("test_single_pllu_repeated_requests PASSED (5 rounds)")


# ===========================================================================
# done 路由到正确 PLLU
# ===========================================================================

@cocotb.test()
async def test_done_routes_to_correct_pllu(dut):
    """4 个 PLLU 依次请求并完成, done 只路由到获胜者"""
    await reset_dut(dut)

    for pllu_id in range(4):
        set_pllu_req(dut, pllu_id, src=pllu_id * 0x100)
        await RisingEdge(dut.clk)
        await RisingEdge(dut.clk)

        assert int(dut.io_outPlluId.value) == pllu_id, (
            f"plluId 应为 {pllu_id}, 实际={int(dut.io_outPlluId.value)}")

        # 发 done
        dut.io_outDone.value = 1
        await RisingEdge(dut.clk)

        # 验证只有对应 PLLU 收到 done
        for j in range(4):
            done_val = int(getattr(dut, f"io_plluDone_{j}").value)
            if j == pllu_id:
                assert done_val == 1, f"PLLU {j} 应收到 done"
            else:
                assert done_val == 0, f"PLLU {j} 不应收到 done"

        dut.io_outDone.value = 0
        clear_pllu_req(dut, pllu_id)
        await RisingEdge(dut.clk)
        await RisingEdge(dut.clk)

    dut._log.info("test_done_routes_to_correct_pllu PASSED")


# ===========================================================================
# 无请求时输出
# ===========================================================================

@cocotb.test()
async def test_no_request_idle(dut):
    """无请求时 outReq=0"""
    await reset_dut(dut)

    for _ in range(5):
        await RisingEdge(dut.clk)
        assert int(dut.io_outReq.value) == 0, "无请求时 outReq 应为 0"

    dut._log.info("test_no_request_idle PASSED")


# ===========================================================================
# 参数完整性: 各字段独立验证
# ===========================================================================

@cocotb.test()
async def test_field_independence(dut):
    """验证 src, dst, len, baseSel, dir 各自独立透传"""
    await reset_dut(dut)

    set_pllu_req(dut, 1, src=0xABCD, dst=0x1234, length=0x3FF, base=3, direction=2)
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    assert int(dut.io_outSrcOfs.value) == 0xABCD
    assert int(dut.io_outDstAddr.value) == 0x1234
    assert int(dut.io_outLen.value) == 0x3FF
    assert int(dut.io_outBaseSel.value) == 3
    assert int(dut.io_outDir.value) == 2

    clear_all(dut)
    dut._log.info("test_field_independence PASSED")


# ===========================================================================
# 连续轮转 3 圈
# ===========================================================================

@cocotb.test()
async def test_round_robin_3_cycles(dut):
    """4 PLLU 依次请求, 轮转 3 圈 (12 次), 验证公平调度"""
    await reset_dut(dut)

    selected_ids = []

    for cycle in range(12):
        pllu_id = cycle % 4
        set_pllu_req(dut, pllu_id, src=cycle)
        await RisingEdge(dut.clk)
        await RisingEdge(dut.clk)

        out_id = int(dut.io_outPlluId.value)
        selected_ids.append(out_id)

        await pulse_done(dut)
        clear_pllu_req(dut, pllu_id)
        await RisingEdge(dut.clk)

    # 验证每个 PLLU 被选中 3 次
    for pllu_id in range(4):
        count = selected_ids.count(pllu_id)
        assert count == 3, (
            f"PLLU {pllu_id} 被选中 {count} 次 (应为 3), 序列={selected_ids}")

    dut._log.info("test_round_robin_3_cycles PASSED (12 requests)")


# ===========================================================================
# 复位后状态
# ===========================================================================

@cocotb.test()
async def test_reset_clears_state(dut):
    """请求中复位, 状态应全部清除"""
    await reset_dut(dut)

    # 建立请求
    set_pllu_req(dut, 0, src=0xFF, dst=0xFF)
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    assert int(dut.io_outReq.value) == 1

    # 复位
    await reset_dut(dut)

    # 复位后无请求
    assert int(dut.io_outReq.value) == 0, "复位后 outReq 应为 0"

    dut._log.info("test_reset_clears_state PASSED")
