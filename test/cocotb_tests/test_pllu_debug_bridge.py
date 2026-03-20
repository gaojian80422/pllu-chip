# test/cocotb_tests/test_pllu_debug_bridge.py
"""PlluDebugBridge cocotb验证测试

RTL端口 (来自PlluDebugBridgeSim.v, SpinalHDL生成, numPllus=4):
  AXI-Lite输入:
    io_axi_aw_valid / io_axi_aw_payload_addr[9:0] / io_axi_aw_payload_prot[2:0]
    io_axi_w_valid / io_axi_w_payload_data[31:0] / io_axi_w_payload_strb[3:0]
    io_axi_b_ready
    io_axi_ar_valid / io_axi_ar_payload_addr[9:0] / io_axi_ar_payload_prot[2:0]
    io_axi_r_ready
  AXI-Lite输出:
    io_axi_aw_ready / io_axi_w_ready
    io_axi_b_valid / io_axi_b_payload_resp[1:0]
    io_axi_ar_ready
    io_axi_r_valid / io_axi_r_payload_data[31:0] / io_axi_r_payload_resp[1:0]
  调试总线:
    io_debugAddr[9:0]    — 调试地址输出（寄存器输出，握手后1周期有效）
    io_debugWrData[31:0] — 调试写数据输出（寄存器输出）
    io_debugWrEn         — 调试写使能输出（单周期脉冲，握手后1周期出现）
    io_debugRdData[31:0] — 调试读数据输入
    clk / reset          — 时钟/复位(高有效)

地址映射 (numPllus=4, addrWidth=10):
  addr[9:8] = pllu_id  (0-3)
  addr[7:0] = reg_offset (0-255)
  PLLU 0: 0x000-0x0FF
  PLLU 1: 0x100-0x1FF
  PLLU 2: 0x200-0x2FF
  PLLU 3: 0x300-0x3FF

RTL行为说明:
  - doWrite/wrAddrReg/wrDataReg 均为寄存器，在AW+W握手后**下一个时钟上升沿**更新。
  - rdAddrReg 同样在AR握手后**下一个时钟上升沿**更新，rPending置位。
  - 因此检查 debugWrEn/debugAddr/debugWrData 需在握手后等一个时钟周期。
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer
from axi_helpers import axi_write, axi_read


# ---------------------------------------------------------------------------
# 复位辅助函数（reset高有效）
# ---------------------------------------------------------------------------
async def reset_dut(dut):
    """高有效复位：拉高reset 3周期后释放"""
    dut.reset.value = 1
    dut.io_debugRdData.value = 0
    # 初始化AXI信号
    dut.io_axi_aw_valid.value = 0
    dut.io_axi_aw_payload_addr.value = 0
    dut.io_axi_aw_payload_prot.value = 0
    dut.io_axi_w_valid.value = 0
    dut.io_axi_w_payload_data.value = 0
    dut.io_axi_w_payload_strb.value = 0xF
    dut.io_axi_b_ready.value = 0
    dut.io_axi_ar_valid.value = 0
    dut.io_axi_ar_payload_addr.value = 0
    dut.io_axi_ar_payload_prot.value = 0
    dut.io_axi_r_ready.value = 0
    for _ in range(3):
        await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def do_write(dut, addr, data):
    """执行AXI写事务，返回握手完成后的状态快照（握手+1周期后的寄存器值）"""
    dut.io_axi_aw_valid.value = 1
    dut.io_axi_aw_payload_addr.value = addr
    dut.io_axi_aw_payload_prot.value = 0
    dut.io_axi_w_valid.value = 1
    dut.io_axi_w_payload_data.value = data
    dut.io_axi_w_payload_strb.value = 0xF
    dut.io_axi_b_ready.value = 1

    # 等待AW+W握手（aw_ready && w_ready 同时为高）
    for _ in range(30):
        await RisingEdge(dut.clk)
        if int(dut.io_axi_aw_ready.value) and int(dut.io_axi_w_ready.value):
            # 握手已经在上升沿发生，去除驱动信号
            dut.io_axi_aw_valid.value = 0
            dut.io_axi_w_valid.value = 0
            # 等1个周期让寄存器（doWrite/wrAddrReg/wrDataReg）更新
            await RisingEdge(dut.clk)
            return True
    return False


# ---------------------------------------------------------------------------
# 测试1: test_pllu0_write — 写PLLU 0寄存器→debugAddr/debugWrData/debugWrEn正确
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_pllu0_write(dut):
    """写PLLU 0的寄存器→debugAddr/debugWrData/debugWrEn正确"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # PLLU 0, reg_offset=0x10, 数据=0xDEADBEEF
    target_addr = 0x010
    target_data = 0xDEADBEEF

    ok = await do_write(dut, target_addr, target_data)
    assert ok, "AXI写握手超时"

    # 握手+1周期后：doWrite(io_debugWrEn)应为高，寄存器值已更新
    assert int(dut.io_debugWrEn.value) == 1, \
        f"debugWrEn应为1，实际={int(dut.io_debugWrEn.value)}"
    assert int(dut.io_debugAddr.value) == target_addr, \
        f"debugAddr应为{hex(target_addr)}，实际={hex(int(dut.io_debugAddr.value))}"
    assert int(dut.io_debugWrData.value) == target_data, \
        f"debugWrData应为{hex(target_data)}，实际={hex(int(dut.io_debugWrData.value))}"

    # 等待B响应完成
    for _ in range(10):
        await RisingEdge(dut.clk)
        if int(dut.io_axi_b_valid.value):
            break


# ---------------------------------------------------------------------------
# 测试2: test_pllu3_address_decode — PLLU 3地址解码正确
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_pllu3_address_decode(dut):
    """PLLU 3 (addr=3×256+offset)→debugAddr正确"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # PLLU 3, reg_offset=0x08 → addr = 3*256 + 8 = 0x308
    target_addr = 3 * 256 + 0x08
    target_data = 0x12345678

    ok = await do_write(dut, target_addr, target_data)
    assert ok, "AXI写握手超时"

    # 握手+1周期后：检查debugAddr是否正确
    assert int(dut.io_debugAddr.value) == target_addr, \
        f"debugAddr应为{hex(target_addr)}，实际={hex(int(dut.io_debugAddr.value))}"

    # 等待B响应完成
    for _ in range(10):
        await RisingEdge(dut.clk)
        if int(dut.io_axi_b_valid.value):
            break


# ---------------------------------------------------------------------------
# 测试3: test_read_returns_debug_data — 读请求→debugRdData作为响应
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_read_returns_debug_data(dut):
    """读请求→debugRdData作为AXI读响应数据"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 设置调试总线返回数据
    expected_data = 0xCAFEBABE
    dut.io_debugRdData.value = expected_data

    # 发起AXI读请求 (PLLU 1, offset=0x04 → addr=0x104)
    target_addr = 1 * 256 + 0x04

    dut.io_axi_ar_valid.value = 1
    dut.io_axi_ar_payload_addr.value = target_addr
    dut.io_axi_ar_payload_prot.value = 0
    dut.io_axi_r_ready.value = 1

    # 等待AR握手完成（ar_ready为高）
    for _ in range(20):
        await RisingEdge(dut.clk)
        if int(dut.io_axi_ar_ready.value):
            dut.io_axi_ar_valid.value = 0
            break
    else:
        assert False, "AXI读AR握手超时"

    # 等待R响应（rPending置位后，每周期采样debugRdData到rData，随后r_valid拉高）
    # R响应数据是 rData 寄存器，在 rPending 期间每周期采样 debugRdData
    for _ in range(10):
        await RisingEdge(dut.clk)
        if int(dut.io_axi_r_valid.value):
            actual = int(dut.io_axi_r_payload_data.value)
            assert actual == expected_data, \
                f"AXI读数据应为{hex(expected_data)}，实际={hex(actual)}"
            break
    else:
        assert False, "AXI读R响应超时"


# ---------------------------------------------------------------------------
# 测试4: test_all_pllus_addressable — 遍历所有4个PLLU的地址
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_all_pllus_addressable(dut):
    """遍历所有4个PLLU的地址，验证debugAddr正确映射"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    for pllu_id in range(4):
        offset = 0x00
        target_addr = pllu_id * 256 + offset
        target_data = 0xA0000000 | (pllu_id << 8) | offset

        ok = await do_write(dut, target_addr, target_data)
        assert ok, f"PLLU{pllu_id}: AXI写握手超时"

        # 握手+1周期后检查debugAddr
        actual_addr = int(dut.io_debugAddr.value)
        assert actual_addr == target_addr, \
            f"PLLU{pllu_id}: debugAddr应为{hex(target_addr)}，实际={hex(actual_addr)}"

        # 等待B响应完成，再处理下一个PLLU
        for _ in range(10):
            await RisingEdge(dut.clk)
            if not int(dut.io_axi_b_valid.value):
                break
        await RisingEdge(dut.clk)


# ---------------------------------------------------------------------------
# 测试5: test_write_enable_pulse — 写操作产生debugWrEn单周期脉冲
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_write_enable_pulse(dut):
    """写操作产生debugWrEn单周期脉冲，非写周期应为低"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 复位后debugWrEn应为低
    assert int(dut.io_debugWrEn.value) == 0, \
        f"复位后debugWrEn应为0，实际={int(dut.io_debugWrEn.value)}"

    target_addr = 0x020
    target_data = 0x55AA55AA

    ok = await do_write(dut, target_addr, target_data)
    assert ok, "AXI写握手超时"

    # 握手+1周期后：debugWrEn应为高（doWrite脉冲）
    assert int(dut.io_debugWrEn.value) == 1, \
        f"写后1周期debugWrEn应为1，实际={int(dut.io_debugWrEn.value)}"

    # 再等一个周期：debugWrEn应恢复为低（单周期脉冲，doWrite每周期默认清零）
    await RisingEdge(dut.clk)
    assert int(dut.io_debugWrEn.value) == 0, \
        f"写完成后debugWrEn应为0（单周期脉冲），实际={int(dut.io_debugWrEn.value)}"

    # 等待B响应完成
    for _ in range(10):
        await RisingEdge(dut.clk)
        if int(dut.io_axi_b_valid.value):
            break
