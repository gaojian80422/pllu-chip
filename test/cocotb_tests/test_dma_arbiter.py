"""DmaRequestArbiter cocotb 测试
Round-robin仲裁器，合并N个PLLU的DMA请求到单个DmaController。
sim配置 numPllus=4

RTL端口 (DmaRequestArbiter.v):
  io_plluReq_[0-3]       : in  Bool
  io_plluReq2d_[0-3]     : in  Bool
  io_plluSrcOfs_[0-3]    : in  [15:0]
  io_plluDstAddr_[0-3]   : in  [15:0]
  io_plluLen_[0-3]        : in  [9:0]
  io_plluBaseSel_[0-3]   : in  [1:0]
  io_plluDir_[0-3]        : in  [1:0]

  io_outReq               : out Bool
  io_outReq2d             : out Bool
  io_outSrcOfs            : out [15:0]
  io_outDstAddr           : out [15:0]
  io_outLen               : out [9:0]
  io_outBaseSel           : out [1:0]
  io_outDir               : out [1:0]
  io_outPlluId            : out [1:0]

  io_outDone              : in  Bool  — 来自DmaController
  io_plluDone_[0-3]       : out Bool  — 路由给各PLLU
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge, Timer

NUM_PLLUS = 4


async def reset_dut(dut):
    """复位DUT并启动时钟"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    dut.reset.value = 1
    # 初始化所有输入
    for i in range(NUM_PLLUS):
        getattr(dut, f"io_plluReq_{i}").value = 0
        getattr(dut, f"io_plluReq2d_{i}").value = 0
        getattr(dut, f"io_plluSrcOfs_{i}").value = 0
        getattr(dut, f"io_plluDstAddr_{i}").value = 0
        getattr(dut, f"io_plluLen_{i}").value = 0
        getattr(dut, f"io_plluBaseSel_{i}").value = 0
        getattr(dut, f"io_plluDir_{i}").value = 0
    dut.io_outDone.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


def set_pllu_req(dut, pllu_id, src_ofs=0x10, dst_addr=0x20, length=1,
                 base_sel=0, direction=0, req2d=0):
    """设置某个PLLU的请求信号"""
    getattr(dut, f"io_plluReq_{pllu_id}").value = 1
    getattr(dut, f"io_plluReq2d_{pllu_id}").value = req2d
    getattr(dut, f"io_plluSrcOfs_{pllu_id}").value = src_ofs
    getattr(dut, f"io_plluDstAddr_{pllu_id}").value = dst_addr
    getattr(dut, f"io_plluLen_{pllu_id}").value = length
    getattr(dut, f"io_plluBaseSel_{pllu_id}").value = base_sel
    getattr(dut, f"io_plluDir_{pllu_id}").value = direction


def clear_pllu_req(dut, pllu_id):
    """清除某个PLLU的请求信号"""
    getattr(dut, f"io_plluReq_{pllu_id}").value = 0


# ---------------------------------------------------------------------------
# 测试 1: 单个PLLU请求正常输出
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_single_req(dut):
    """单个PLLU发起请求，验证输出信号正确路由"""
    await reset_dut(dut)

    # PLLU 2 发起请求
    set_pllu_req(dut, pllu_id=2, src_ofs=0xAB, dst_addr=0xCD, length=3,
                 base_sel=1, direction=2, req2d=1)

    await RisingEdge(dut.clk)
    await FallingEdge(dut.clk)

    # 验证输出信号
    assert int(dut.io_outReq.value) == 1, "outReq 应为 1"
    assert int(dut.io_outReq2d.value) == 1, "outReq2d 应为 1"
    assert int(dut.io_outSrcOfs.value) == 0xAB, (
        f"outSrcOfs 期望 0xAB, 实际 {int(dut.io_outSrcOfs.value):#x}"
    )
    assert int(dut.io_outDstAddr.value) == 0xCD, (
        f"outDstAddr 期望 0xCD, 实际 {int(dut.io_outDstAddr.value):#x}"
    )
    assert int(dut.io_outLen.value) == 3, (
        f"outLen 期望 3, 实际 {int(dut.io_outLen.value)}"
    )
    assert int(dut.io_outBaseSel.value) == 1, (
        f"outBaseSel 期望 1, 实际 {int(dut.io_outBaseSel.value)}"
    )
    assert int(dut.io_outDir.value) == 2, (
        f"outDir 期望 2, 实际 {int(dut.io_outDir.value)}"
    )
    assert int(dut.io_outPlluId.value) == 2, (
        f"outPlluId 期望 2, 实际 {int(dut.io_outPlluId.value)}"
    )

    # 清除请求，验证 outReq 拉低
    clear_pllu_req(dut, 2)
    await RisingEdge(dut.clk)
    await FallingEdge(dut.clk)

    assert int(dut.io_outReq.value) == 0, "无请求时 outReq 应为 0"
    for i in range(NUM_PLLUS):
        assert int(getattr(dut, f"io_plluDone_{i}").value) == 0, (
            f"无 outDone 时 plluDone_{i} 应为 0"
        )

    dut._log.info("test_single_req PASSED")


# ---------------------------------------------------------------------------
# 测试 2: Round-robin — 多个PLLU同时请求，验证公平仲裁
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_round_robin(dut):
    """4个PLLU同时发起请求，验证round-robin公平轮转"""
    await reset_dut(dut)

    # 4个PLLU全部发起请求，使用不同的srcOfs方便区分
    for i in range(NUM_PLLUS):
        set_pllu_req(dut, pllu_id=i, src_ofs=0x10 * (i + 1), dst_addr=0x20,
                     length=1, base_sel=0, direction=0)

    await RisingEdge(dut.clk)
    await FallingEdge(dut.clk)

    # 初始rrPtr=0，因此第一次应该选中PLLU 0（last-writer-wins，i=0最后写）
    first_winner = int(dut.io_outPlluId.value)
    assert first_winner == 0, (
        f"初始rrPtr=0时，第一个获胜者应为PLLU 0, 实际为 {first_winner}"
    )
    assert int(dut.io_outReq.value) == 1, "outReq 应为 1"

    # 记录轮转顺序，验证 round-robin 顺序为 0→1→2→3→0
    # 时序说明（在RisingEdge后立即设置done=1触发上升沿）：
    #   FallingEdge后读selId → posedge后立即set done=1
    #   → FallingEdge: outDoneRise=1（组合逻辑可见）
    #   → posedge: rrPtr更新
    #   → FallingEdge: 新rrPtr下selId稳定 → 读下一轮
    expected_sequence = [0, 1, 2, 3, 0]
    winners = []

    for round_idx, expected_winner in enumerate(expected_sequence):
        # 在 FallingEdge 后读取当前选中者（组合逻辑已稳定）
        cur_id = int(dut.io_outPlluId.value)
        winners.append(cur_id)
        assert cur_id == expected_winner, (
            f"第{round_idx}轮期望获胜者 PLLU {expected_winner}, 实际为 PLLU {cur_id}"
        )

        if round_idx < len(expected_sequence) - 1:
            # 在下一个posedge后立即设置done=1（触发outDoneRise检测）
            await RisingEdge(dut.clk)
            dut.io_outDone.value = 1  # posedge后立即设置，下一个posedge才采样
            # 等FallingEdge: outDoneRise=1组合逻辑稳定
            await FallingEdge(dut.clk)
            # 等下一个posedge: rrPtr在此处更新
            await RisingEdge(dut.clk)
            # 撤销done
            dut.io_outDone.value = 0
            # 等FallingEdge: 新rrPtr下selId已稳定，进入下一轮读取
            await FallingEdge(dut.clk)

    # 清除所有请求
    for i in range(NUM_PLLUS):
        clear_pllu_req(dut, i)
    dut.io_outDone.value = 0

    dut._log.info("test_round_robin PASSED")


# ---------------------------------------------------------------------------
# 测试 3: done信号路由到正确的PLLU
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_done_routing(dut):
    """验证outDone信号正确路由给winId对应的PLLU，其他PLLU不受影响"""
    await reset_dut(dut)

    # 逐个测试每个PLLU的done路由
    for target_id in range(NUM_PLLUS):
        # 只有 target_id 发起请求
        set_pllu_req(dut, pllu_id=target_id, src_ofs=0x10, dst_addr=0x20,
                     length=1, base_sel=0, direction=0)

        await RisingEdge(dut.clk)
        await FallingEdge(dut.clk)

        # 确认是该PLLU获胜
        winner = int(dut.io_outPlluId.value)
        assert winner == target_id, (
            f"只有PLLU {target_id} 请求时获胜者应为 {target_id}, 实际 {winner}"
        )

        # 等待一拍让 winId 锁存
        await RisingEdge(dut.clk)
        await FallingEdge(dut.clk)

        # 发出done信号
        dut.io_outDone.value = 1
        await RisingEdge(dut.clk)
        await FallingEdge(dut.clk)

        # 验证只有 target_id 对应的 plluDone 为1
        for i in range(NUM_PLLUS):
            done_val = int(getattr(dut, f"io_plluDone_{i}").value)
            if i == target_id:
                assert done_val == 1, (
                    f"PLLU {target_id} 完成时 plluDone_{i} 应为 1, 实际 {done_val}"
                )
            else:
                assert done_val == 0, (
                    f"PLLU {target_id} 完成时 plluDone_{i} 应为 0, 实际 {done_val}"
                )

        # 撤销done和请求
        dut.io_outDone.value = 0
        clear_pllu_req(dut, target_id)
        await RisingEdge(dut.clk)
        await RisingEdge(dut.clk)
        await FallingEdge(dut.clk)

        # done撤销后，所有plluDone应为0
        for i in range(NUM_PLLUS):
            done_val = int(getattr(dut, f"io_plluDone_{i}").value)
            assert done_val == 0, (
                f"done撤销后 plluDone_{i} 应为 0, 实际 {done_val}"
            )

    dut._log.info("test_done_routing PASSED")
