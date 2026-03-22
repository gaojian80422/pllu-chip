"""AxiLite4SimpleArbiter cocotb 验证测试 (5个测试)

RTL 端口 (来自 AxiLite4SimpleArbiter.v, SpinalHDL 生成):
  IBus 从机侧 (只读，cocotb 驱动 AR/R):
    io_ibus_ar_valid/ready / io_ibus_ar_payload_addr[31:0] / io_ibus_ar_payload_prot[2:0]
    io_ibus_r_valid/ready  / io_ibus_r_payload_data[31:0]  / io_ibus_r_payload_resp[1:0]
    (AW/W/B 存在但不使用)

  DBus 从机侧 (读写，cocotb 驱动全通道):
    io_dbus_aw_valid/ready / io_dbus_aw_payload_addr[31:0] / io_dbus_aw_payload_prot[2:0]
    io_dbus_w_valid/ready  / io_dbus_w_payload_data[31:0]  / io_dbus_w_payload_strb[3:0]
    io_dbus_b_valid/ready  / io_dbus_b_payload_resp[1:0]
    io_dbus_ar_valid/ready / io_dbus_ar_payload_addr[31:0] / io_dbus_ar_payload_prot[2:0]
    io_dbus_r_valid/ready  / io_dbus_r_payload_data[31:0]  / io_dbus_r_payload_resp[1:0]

  输出主机侧 (cocotb 作为从机响应):
    io_out_aw_valid/ready  / io_out_aw_payload_addr[31:0]  / io_out_aw_payload_prot[2:0]
    io_out_w_valid/ready   / io_out_w_payload_data[31:0]   / io_out_w_payload_strb[3:0]
    io_out_b_valid/ready   / io_out_b_payload_resp[1:0]
    io_out_ar_valid/ready  / io_out_ar_payload_addr[31:0]  / io_out_ar_payload_prot[2:0]
    io_out_r_valid/ready   / io_out_r_payload_data[31:0]   / io_out_r_payload_resp[1:0]

  时钟/复位: clk / reset (高有效)

FSM 时序（仲裁与握手分离）:
  IDLE 周期: 仲裁决策 + 锁存 addr/prot + ready 回给请求方，不驱动 out 端口
  下一拍进入 DBUS_WR/DBUS_RD/IBUS_RD: 从锁存寄存器驱动 out 端口 valid+addr
  DBUS_WR: 先 AW 握手（awPhase=False），再 W 通道（awPhase=True），最后等 B

测试列表:
  1. test_dbus_write_priority    — 同时发起 IBus 读 + DBus 写 → DBus 先服务
  2. test_ibus_read_alone        — 只有 IBus 请求 → 正常服务
  3. test_alternating_access     — 交替 DBus/IBus 请求 → 两者都完成
  4. test_fairness_after_4_dbus  — 连续4次 DBus 后，IBus 获得强制授权
  5. test_backpressure_handling  — T57: slave 反压测试
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge


# ===========================================================================
# 辅助函数
# ===========================================================================

async def reset_dut(dut):
    """高有效复位，持续3个时钟周期"""
    dut.reset.value = 1
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


def init_inputs(dut):
    """所有输入初始化为0/无效"""
    # IBus 侧 (只读)
    dut.io_ibus_aw_valid.value = 0
    dut.io_ibus_aw_payload_addr.value = 0
    dut.io_ibus_aw_payload_prot.value = 0
    dut.io_ibus_w_valid.value = 0
    dut.io_ibus_w_payload_data.value = 0
    dut.io_ibus_w_payload_strb.value = 0
    dut.io_ibus_b_ready.value = 0
    dut.io_ibus_ar_valid.value = 0
    dut.io_ibus_ar_payload_addr.value = 0
    dut.io_ibus_ar_payload_prot.value = 0
    dut.io_ibus_r_ready.value = 0
    # DBus 侧
    dut.io_dbus_aw_valid.value = 0
    dut.io_dbus_aw_payload_addr.value = 0
    dut.io_dbus_aw_payload_prot.value = 0
    dut.io_dbus_w_valid.value = 0
    dut.io_dbus_w_payload_data.value = 0
    dut.io_dbus_w_payload_strb.value = 0
    dut.io_dbus_b_ready.value = 0
    dut.io_dbus_ar_valid.value = 0
    dut.io_dbus_ar_payload_addr.value = 0
    dut.io_dbus_ar_payload_prot.value = 0
    dut.io_dbus_r_ready.value = 0
    # 输出端：cocotb 作为从机，初始 not ready/valid
    dut.io_out_aw_ready.value = 0
    dut.io_out_w_ready.value = 0
    dut.io_out_b_valid.value = 0
    dut.io_out_b_payload_resp.value = 0
    dut.io_out_ar_ready.value = 0
    dut.io_out_r_valid.value = 0
    dut.io_out_r_payload_data.value = 0
    dut.io_out_r_payload_resp.value = 0


async def wait_for_signal(dut, signal_name, expected=1, timeout=30, msg=None):
    """轮询等待某信号变为期望值（每次等一个 RisingEdge）"""
    sig = getattr(dut, signal_name)
    for _ in range(timeout):
        if int(sig.value) == expected:
            return
        await RisingEdge(dut.clk)
    assert False, msg or f"超时等待 {signal_name}=={expected}"


async def complete_read_transaction(dut, out_data=0xDEAD_BEEF, out_resp=0):
    """完成一次从 out 端口的读事务（接受 AR，返回 R 数据）

    使用方法: 当 io_out_ar_valid 预期会出现时调用此函数
    """
    # 等待 AR valid
    await wait_for_signal(dut, "io_out_ar_valid", 1,
                          msg="complete_read_transaction: 等待 io_out_ar_valid 超时")

    # 接受 AR（保持1拍）
    dut.io_out_ar_ready.value = 1
    await RisingEdge(dut.clk)
    dut.io_out_ar_ready.value = 0

    # 稳定一拍后返回 R 数据
    await RisingEdge(dut.clk)
    dut.io_out_r_valid.value = 1
    dut.io_out_r_payload_data.value = out_data
    dut.io_out_r_payload_resp.value = out_resp

    # 等待 r_ready（DUT 转发给请求方）
    await wait_for_signal(dut, "io_out_r_ready", 1,
                          msg="complete_read_transaction: 等待 io_out_r_ready 超时")
    # r_ready=1 时 R 握手发生，再等一拍确认
    await RisingEdge(dut.clk)
    dut.io_out_r_valid.value = 0


async def complete_write_transaction(dut, out_resp=0):
    """完成一次从 out 端口的写事务（接受 AW，接受 W，返回 B）"""
    # 等待 AW valid
    await wait_for_signal(dut, "io_out_aw_valid", 1,
                          msg="complete_write_transaction: 等待 io_out_aw_valid 超时")

    # 接受 AW
    dut.io_out_aw_ready.value = 1
    await RisingEdge(dut.clk)
    dut.io_out_aw_ready.value = 0

    # 等待 W valid（awPhase 变 True 后 W 通道才激活）
    await wait_for_signal(dut, "io_out_w_valid", 1,
                          msg="complete_write_transaction: 等待 io_out_w_valid 超时")

    # 接受 W
    dut.io_out_w_ready.value = 1
    await RisingEdge(dut.clk)
    dut.io_out_w_ready.value = 0

    # 稳定一拍后返回 B
    await RisingEdge(dut.clk)
    dut.io_out_b_valid.value = 1
    dut.io_out_b_payload_resp.value = out_resp

    # 等待 b_ready（DUT 转发给请求方）
    await wait_for_signal(dut, "io_out_b_ready", 1,
                          msg="complete_write_transaction: 等待 io_out_b_ready 超时")
    # b_ready=1 时 B 握手发生，再等一拍确认
    await RisingEdge(dut.clk)
    dut.io_out_b_valid.value = 0


# ===========================================================================
# 测试1: DBus 写优先级 — 同时请求时 DBus 先服务
# ===========================================================================
@cocotb.test()
async def test_dbus_write_priority(dut):
    """同时发起 IBus 读 + DBus 写 → DBus 写先被服务，IBus 等待"""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    init_inputs(dut)
    await reset_dut(dut)

    IBUS_ADDR = 0x1000_0000
    DBUS_ADDR = 0x2000_0000
    DBUS_DATA = 0xDEAD_BEEF
    IBUS_RDATA = 0xCAFE_BABE

    # 同时发出 IBus 读请求 和 DBus 写请求
    dut.io_ibus_ar_valid.value = 1
    dut.io_ibus_ar_payload_addr.value = IBUS_ADDR
    dut.io_ibus_r_ready.value = 1

    dut.io_dbus_aw_valid.value = 1
    dut.io_dbus_aw_payload_addr.value = DBUS_ADDR
    dut.io_dbus_w_valid.value = 1
    dut.io_dbus_w_payload_data.value = DBUS_DATA
    dut.io_dbus_w_payload_strb.value = 0xF
    dut.io_dbus_b_ready.value = 1

    # 第1拍: IDLE 看到 DBus 写优先，锁存 addr，给 dbus.aw.ready=1
    # 此时 io_out_aw_valid 还是0（输出在下一状态才驱动）
    await RisingEdge(dut.clk)

    # 验证仲裁决策: DBus AW 被接受，IBus AR 未被接受
    assert int(dut.io_dbus_aw_ready.value) == 1, \
        f"同时请求时应选 DBus 写，但 io_dbus_aw_ready={int(dut.io_dbus_aw_ready.value)}"
    assert int(dut.io_ibus_ar_ready.value) == 0, \
        f"DBus 优先时 io_ibus_ar_ready 应为0，实际={int(dut.io_ibus_ar_ready.value)}"

    # 撤销 dbus aw valid（已被接受）
    dut.io_dbus_aw_valid.value = 0

    # 第2拍: 进入 DBUS_WR 状态，awPhase=False，驱动 io_out_aw_valid
    await RisingEdge(dut.clk)

    assert int(dut.io_out_aw_valid.value) == 1, \
        f"DBUS_WR(awPhase=0)时 io_out_aw_valid 应为1，实际={int(dut.io_out_aw_valid.value)}"
    assert int(dut.io_out_aw_payload_addr.value) == DBUS_ADDR, \
        f"AW 地址应为 0x{DBUS_ADDR:08X}，实际=0x{int(dut.io_out_aw_payload_addr.value):08X}"
    assert int(dut.io_out_ar_valid.value) == 0, \
        f"DBus 写阶段 io_out_ar_valid 应为0，实际={int(dut.io_out_ar_valid.value)}"

    # Step 1: 接受 AW → awPhase 变 True
    dut.io_out_aw_ready.value = 1
    await RisingEdge(dut.clk)
    dut.io_out_aw_ready.value = 0

    # 下一拍 awPhase=True，W 通道激活
    await RisingEdge(dut.clk)

    assert int(dut.io_out_w_valid.value) == 1, \
        f"DBUS_WR(awPhase=1)时 io_out_w_valid 应为1，实际={int(dut.io_out_w_valid.value)}"
    assert int(dut.io_out_w_payload_data.value) == DBUS_DATA, \
        f"W 数据应为 0x{DBUS_DATA:08X}，实际=0x{int(dut.io_out_w_payload_data.value):08X}"

    # Step 2: 接受 W
    dut.io_out_w_ready.value = 1
    await RisingEdge(dut.clk)
    dut.io_out_w_ready.value = 0
    dut.io_dbus_w_valid.value = 0

    # 等一拍后发 B
    await RisingEdge(dut.clk)
    dut.io_out_b_valid.value = 1
    dut.io_out_b_payload_resp.value = 0

    # 等一拍让 B 转发生效
    await RisingEdge(dut.clk)

    assert int(dut.io_dbus_b_valid.value) == 1, \
        f"DBUS_WR 时 io_dbus_b_valid 应为1，实际={int(dut.io_dbus_b_valid.value)}"
    assert int(dut.io_dbus_b_payload_resp.value) == 0, \
        f"B resp 应为 OKAY(0)，实际={int(dut.io_dbus_b_payload_resp.value)}"
    assert int(dut.io_out_b_ready.value) == 1, \
        f"io_out_b_ready 应为1（io_dbus_b_ready=1 转发），实际={int(dut.io_out_b_ready.value)}"

    # B 握手完成（valid=1, ready=1），下一拍 state → IDLE
    await RisingEdge(dut.clk)
    dut.io_out_b_valid.value = 0
    dut.io_dbus_b_ready.value = 0

    # 等一拍: IDLE 状态，仲裁器看到 IBus AR 仍然 valid，锁存并转移
    await RisingEdge(dut.clk)

    # 再等一拍: 进入 IBUS_RD 状态，io_out_ar_valid 出现
    await RisingEdge(dut.clk)

    assert int(dut.io_out_ar_valid.value) == 1, \
        f"DBus 完成后 io_out_ar_valid 应为1（IBus 读），实际={int(dut.io_out_ar_valid.value)}"
    assert int(dut.io_out_ar_payload_addr.value) == IBUS_ADDR, \
        f"IBus AR 地址应为 0x{IBUS_ADDR:08X}，实际=0x{int(dut.io_out_ar_payload_addr.value):08X}"

    # 接受 IBus AR
    dut.io_out_ar_ready.value = 1
    await RisingEdge(dut.clk)
    dut.io_out_ar_ready.value = 0
    dut.io_ibus_ar_valid.value = 0

    # 等一拍后返回 R 数据
    await RisingEdge(dut.clk)
    dut.io_out_r_valid.value = 1
    dut.io_out_r_payload_data.value = IBUS_RDATA
    dut.io_out_r_payload_resp.value = 0

    # 等一拍让 R 转发生效
    await RisingEdge(dut.clk)

    assert int(dut.io_ibus_r_valid.value) == 1, \
        f"IBus r_valid 应为1，实际={int(dut.io_ibus_r_valid.value)}"
    assert int(dut.io_ibus_r_payload_data.value) == IBUS_RDATA, \
        f"IBus R 数据应为 0x{IBUS_RDATA:08X}，实际=0x{int(dut.io_ibus_r_payload_data.value):08X}"

    # 清理
    await RisingEdge(dut.clk)
    dut.io_out_r_valid.value = 0
    dut.io_ibus_r_ready.value = 0


# ===========================================================================
# 测试2: IBus 单独请求
# ===========================================================================
@cocotb.test()
async def test_ibus_read_alone(dut):
    """只有 IBus 发出读请求（DBus 空闲）→ IBus 正常被服务"""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    init_inputs(dut)
    await reset_dut(dut)

    IBUS_ADDR = 0x0000_1000
    EXPECTED_DATA = 0xABCD_1234

    # 只驱动 IBus AR（DBus 完全空闲）
    dut.io_ibus_ar_valid.value = 1
    dut.io_ibus_ar_payload_addr.value = IBUS_ADDR
    dut.io_ibus_r_ready.value = 1

    # 第1拍: IDLE 仲裁选择 IBus，锁存 addr，ibus.ar.ready=1
    await RisingEdge(dut.clk)

    assert int(dut.io_ibus_ar_ready.value) == 1, \
        f"IBus 单独请求时 io_ibus_ar_ready 应为1，实际={int(dut.io_ibus_ar_ready.value)}"

    # 撤销 ibus ar valid（已被接受）
    dut.io_ibus_ar_valid.value = 0

    # 第2拍: 进入 IBUS_RD 状态，io_out_ar_valid 出现
    await RisingEdge(dut.clk)

    assert int(dut.io_out_ar_valid.value) == 1, \
        f"IBus 单独请求时 io_out_ar_valid 应为1，实际={int(dut.io_out_ar_valid.value)}"
    assert int(dut.io_out_ar_payload_addr.value) == IBUS_ADDR, \
        f"AR 地址应为 0x{IBUS_ADDR:08X}，实际=0x{int(dut.io_out_ar_payload_addr.value):08X}"
    assert int(dut.io_out_aw_valid.value) == 0, \
        f"io_out_aw_valid 应为0（无 DBus 写），实际={int(dut.io_out_aw_valid.value)}"

    # 接受 AR
    dut.io_out_ar_ready.value = 1
    await RisingEdge(dut.clk)
    dut.io_out_ar_ready.value = 0

    # 等一拍后发 R 数据
    await RisingEdge(dut.clk)
    dut.io_out_r_valid.value = 1
    dut.io_out_r_payload_data.value = EXPECTED_DATA
    dut.io_out_r_payload_resp.value = 0

    # 等一拍让 R 转发生效
    await RisingEdge(dut.clk)

    assert int(dut.io_ibus_r_valid.value) == 1, \
        f"io_ibus_r_valid 应为1，实际={int(dut.io_ibus_r_valid.value)}"
    assert int(dut.io_ibus_r_payload_data.value) == EXPECTED_DATA, \
        f"IBus R 数据应为 0x{EXPECTED_DATA:08X}，实际=0x{int(dut.io_ibus_r_payload_data.value):08X}"
    assert int(dut.io_ibus_r_payload_resp.value) == 0, \
        f"IBus R resp 应为 OKAY(0)，实际={int(dut.io_ibus_r_payload_resp.value)}"
    assert int(dut.io_dbus_r_valid.value) == 0, \
        "DBus r_valid 在 IBus 读时应为0（不应转发到 DBus）"

    # 清理
    await RisingEdge(dut.clk)
    dut.io_out_r_valid.value = 0
    dut.io_ibus_r_ready.value = 0


# ===========================================================================
# 辅助: 完成一次 DBus 读（新 FSM 时序）
# ===========================================================================
async def do_dbus_read(dut, addr, expected_data):
    """发起 DBus 读请求，等待仲裁+AXI握手+R数据，验证结果"""
    dut.io_dbus_ar_valid.value = 1
    dut.io_dbus_ar_payload_addr.value = addr
    dut.io_dbus_r_ready.value = 1

    # 等 IDLE 仲裁接受（dbus_ar_ready=1）
    await wait_for_signal(dut, "io_dbus_ar_ready", 1,
                          msg=f"do_dbus_read: 等待 dbus_ar_ready 超时 (addr=0x{addr:08X})")
    dut.io_dbus_ar_valid.value = 0

    # 等 DBUS_RD 状态: io_out_ar_valid 出现
    await wait_for_signal(dut, "io_out_ar_valid", 1,
                          msg=f"do_dbus_read: 等待 out_ar_valid 超时 (addr=0x{addr:08X})")

    assert int(dut.io_out_ar_payload_addr.value) == addr, \
        f"DBus 读地址错误: 期望 0x{addr:08X}，实际 0x{int(dut.io_out_ar_payload_addr.value):08X}"

    # 接受 AR
    dut.io_out_ar_ready.value = 1
    await RisingEdge(dut.clk)
    dut.io_out_ar_ready.value = 0

    # 等一拍后发 R 数据
    await RisingEdge(dut.clk)
    dut.io_out_r_valid.value = 1
    dut.io_out_r_payload_data.value = expected_data
    dut.io_out_r_payload_resp.value = 0

    # 等一拍让 R 转发生效
    await RisingEdge(dut.clk)

    assert int(dut.io_dbus_r_valid.value) == 1, \
        f"DBus 读: dbus_r_valid 应为1 (addr=0x{addr:08X})"
    assert int(dut.io_dbus_r_payload_data.value) == expected_data, \
        f"DBus R 数据错误: 期望 0x{expected_data:08X}，实际 0x{int(dut.io_dbus_r_payload_data.value):08X}"

    # R 握手完成，等 state→IDLE
    await RisingEdge(dut.clk)
    dut.io_out_r_valid.value = 0
    dut.io_dbus_r_ready.value = 0

    # 等回到 IDLE
    await RisingEdge(dut.clk)


async def do_ibus_read(dut, addr, expected_data):
    """发起 IBus 读请求，等待仲裁+AXI握手+R数据，验证结果"""
    dut.io_ibus_ar_valid.value = 1
    dut.io_ibus_ar_payload_addr.value = addr
    dut.io_ibus_r_ready.value = 1

    # 等 IDLE 仲裁接受（ibus_ar_ready=1）
    await wait_for_signal(dut, "io_ibus_ar_ready", 1,
                          msg=f"do_ibus_read: 等待 ibus_ar_ready 超时 (addr=0x{addr:08X})")
    dut.io_ibus_ar_valid.value = 0

    # 等 IBUS_RD 状态: io_out_ar_valid 出现
    await wait_for_signal(dut, "io_out_ar_valid", 1,
                          msg=f"do_ibus_read: 等待 out_ar_valid 超时 (addr=0x{addr:08X})")

    assert int(dut.io_out_ar_payload_addr.value) == addr, \
        f"IBus 读地址错误: 期望 0x{addr:08X}，实际 0x{int(dut.io_out_ar_payload_addr.value):08X}"

    # 接受 AR
    dut.io_out_ar_ready.value = 1
    await RisingEdge(dut.clk)
    dut.io_out_ar_ready.value = 0

    # 等一拍后发 R 数据
    await RisingEdge(dut.clk)
    dut.io_out_r_valid.value = 1
    dut.io_out_r_payload_data.value = expected_data
    dut.io_out_r_payload_resp.value = 0

    # 等一拍让 R 转发生效
    await RisingEdge(dut.clk)

    assert int(dut.io_ibus_r_valid.value) == 1, \
        f"IBus 读: ibus_r_valid 应为1 (addr=0x{addr:08X})"
    assert int(dut.io_ibus_r_payload_data.value) == expected_data, \
        f"IBus R 数据错误: 期望 0x{expected_data:08X}，实际 0x{int(dut.io_ibus_r_payload_data.value):08X}"

    # R 握手完成，等 state→IDLE
    await RisingEdge(dut.clk)
    dut.io_out_r_valid.value = 0
    dut.io_ibus_r_ready.value = 0

    # 等回到 IDLE
    await RisingEdge(dut.clk)


# ===========================================================================
# 测试3: 交替访问
# ===========================================================================
@cocotb.test()
async def test_alternating_access(dut):
    """DBus 读 → IBus 读 → DBus 读: 三次访问依次完成，无死锁"""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    init_inputs(dut)
    await reset_dut(dut)

    READ_DATA = [0x1111_2222, 0xAAAA_BBBB, 0x3333_4444]
    DBUS_ADDR_1 = 0x4000_0000
    IBUS_ADDR   = 0x5000_0000
    DBUS_ADDR_2 = 0x6000_0000

    # --- 第1次: DBus 读 ---
    await do_dbus_read(dut, DBUS_ADDR_1, READ_DATA[0])

    # --- 第2次: IBus 读 ---
    await do_ibus_read(dut, IBUS_ADDR, READ_DATA[1])

    # --- 第3次: DBus 读 ---
    await do_dbus_read(dut, DBUS_ADDR_2, READ_DATA[2])


# ===========================================================================
# 测试4: 公平性 — 4次 DBus 后强制 IBus
# ===========================================================================
@cocotb.test()
async def test_fairness_after_4_dbus(dut):
    """连续4次 DBus 读 + 持续 IBus 请求 → 第5次仲裁强制选择 IBus（fairCnt>=4）"""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    init_inputs(dut)
    await reset_dut(dut)

    IBUS_ADDR = 0x7000_0000
    DBUS_BASE = 0x8000_0000

    # IBus 持续挂起请求（始终 valid）
    dut.io_ibus_ar_valid.value = 1
    dut.io_ibus_ar_payload_addr.value = IBUS_ADDR
    dut.io_ibus_r_ready.value = 1

    # 进行4次 DBus 读，每次 fairCnt +1
    # 关键: IBus ar_valid 持续为1，DBus ar_valid 也需持续为1，
    #       这样 IDLE 仲裁时 dbusWantRead=True 且 fairCnt<4 → 优先选 DBus。
    #       新 FSM 在 IDLE 立即接受请求（ready=1 组合输出），不能让 dbus_ar_valid 有间隙。
    dut.io_dbus_ar_valid.value = 1
    dut.io_dbus_ar_payload_addr.value = DBUS_BASE
    dut.io_dbus_r_ready.value = 1

    for i in range(4):
        dbus_addr = DBUS_BASE + i * 4
        dut.io_dbus_ar_payload_addr.value = dbus_addr

        # 等 IDLE 仲裁接受 DBus（dbus_ar_ready=1 是组合输出）
        await wait_for_signal(dut, "io_dbus_ar_ready", 1, timeout=30,
                              msg=f"第{i+1}次 DBus 读: 等待 dbus_ar_ready 超时")

        # dbus_ar_ready=1 的同一拍，addr 已被锁存。下一拍进入 DBUS_RD。
        # 不清除 dbus_ar_valid（为下次仲裁做准备）

        # 等 DBUS_RD 状态: io_out_ar_valid 出现
        await wait_for_signal(dut, "io_out_ar_valid", 1, timeout=10,
                              msg=f"第{i+1}次 DBus 读: 等待 out_ar_valid 超时")

        actual_addr = int(dut.io_out_ar_payload_addr.value)
        assert actual_addr == dbus_addr, \
            (f"第{i+1}次应为 DBus 地址 0x{dbus_addr:08X}，"
             f"实际选中=0x{actual_addr:08X}")

        # 接受 AR
        dut.io_out_ar_ready.value = 1
        await RisingEdge(dut.clk)
        dut.io_out_ar_ready.value = 0

        # 返回 R 数据
        await RisingEdge(dut.clk)
        dut.io_out_r_valid.value = 1
        dut.io_out_r_payload_data.value = 0x1000_0000 + i
        dut.io_out_r_payload_resp.value = 0

        # R 握手完成: io_out_r_valid=1 && io_dbus_r_ready=1 → state→IDLE
        # 等一拍后回到 IDLE（R handshake 在此拍的 posedge 发生）
        await RisingEdge(dut.clk)

        # 清除 r_valid，准备下一轮地址
        dut.io_out_r_valid.value = 0
        if i < 3:
            dut.io_dbus_ar_payload_addr.value = DBUS_BASE + (i + 1) * 4

        # 此拍 state 已回到 IDLE。如果 dbus_ar_valid=1 且 fairCnt<4，
        # IDLE 会立即接受 DBus 请求（dbus_ar_ready=1 组合输出）。
        # 下一轮的 wait_for_signal 会在下一个 RisingEdge 后看到。
        await RisingEdge(dut.clk)

    # 此时 fairCnt = 4，IBus 一直在等
    # dbus_ar_valid=1 仍然保持（连续驱动），但 forceFair 生效
    dut.io_dbus_ar_payload_addr.value = DBUS_BASE + 100

    # 等 IDLE 仲裁: 公平强制应选择 IBus（ibus_ar_ready=1）
    await wait_for_signal(dut, "io_ibus_ar_ready", 1, timeout=10,
                          msg="公平强制: 等待 ibus_ar_ready 超时")

    assert int(dut.io_ibus_ar_ready.value) == 1, \
        f"公平强制时 io_ibus_ar_ready 应为1，实际={int(dut.io_ibus_ar_ready.value)}"
    assert int(dut.io_dbus_ar_ready.value) == 0, \
        f"公平强制时 io_dbus_ar_ready 应为0，实际={int(dut.io_dbus_ar_ready.value)}"

    # 下一拍进入 IBUS_RD: io_out_ar_valid 出现
    await RisingEdge(dut.clk)

    selected_addr = int(dut.io_out_ar_payload_addr.value)
    assert selected_addr == IBUS_ADDR, \
        (f"4次 DBus 后应强制选 IBus (addr=0x{IBUS_ADDR:08X})，"
         f"实际选中=0x{selected_addr:08X}")
    assert int(dut.io_out_ar_valid.value) == 1, \
        "公平强制：io_out_ar_valid 应为1"

    # 完成 IBus 读（接受 AR，返回 R）
    dut.io_out_ar_ready.value = 1
    await RisingEdge(dut.clk)
    dut.io_out_ar_ready.value = 0
    dut.io_ibus_ar_valid.value = 0
    await RisingEdge(dut.clk)

    dut.io_out_r_valid.value = 1
    dut.io_out_r_payload_data.value = 0xFACE_CAFE
    dut.io_out_r_payload_resp.value = 0
    await RisingEdge(dut.clk)

    assert int(dut.io_ibus_r_valid.value) == 1, \
        f"公平授权后 IBus r_valid 应为1，实际={int(dut.io_ibus_r_valid.value)}"
    assert int(dut.io_ibus_r_payload_data.value) == 0xFACE_CAFE, \
        f"IBus R 数据错误: 0x{int(dut.io_ibus_r_payload_data.value):08X}"

    # 清理
    await RisingEdge(dut.clk)
    dut.io_out_r_valid.value = 0
    dut.io_ibus_r_ready.value = 0
    dut.io_dbus_ar_valid.value = 0
    dut.io_dbus_r_ready.value = 0


# ===========================================================================
# 测试5: T57 — slave ready拉低反压
# ===========================================================================
@cocotb.test()
async def test_backpressure_handling(dut):
    """T57: slave端ready信号拉低产生反压, 验证仲裁器正确等待

    场景: DBus发起写请求, 但out端slave延迟接受AW/W/B, 验证:
    1. AW ready=0时, 仲裁器保持转发请求（DBUS_WR awPhase=False）
    2. 延迟接受后事务正确完成
    3. 写事务完成后, IBus读正常工作
    """
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    init_inputs(dut)
    await reset_dut(dut)

    DBUS_ADDR = 0x3000_0000
    DBUS_DATA = 0xFACE_CAFE

    # DBus发起写请求
    dut.io_dbus_aw_valid.value = 1
    dut.io_dbus_aw_payload_addr.value = DBUS_ADDR
    dut.io_dbus_w_valid.value = 1
    dut.io_dbus_w_payload_data.value = DBUS_DATA
    dut.io_dbus_w_payload_strb.value = 0xF
    dut.io_dbus_b_ready.value = 1

    # 反压: 不接受AW
    dut.io_out_aw_ready.value = 0

    # 等 IDLE 仲裁接受 DBus AW（dbus_aw_ready=1）
    await wait_for_signal(dut, "io_dbus_aw_ready", 1, timeout=10,
                          msg="T57: 等待仲裁器接受 DBus AW 超时")
    dut.io_dbus_aw_valid.value = 0

    # 等 DBUS_WR 状态: io_out_aw_valid 出现
    await wait_for_signal(dut, "io_out_aw_valid", 1, timeout=10,
                          msg="T57: 等待 io_out_aw_valid 超时")

    # 验证 AW 地址正确
    assert int(dut.io_out_aw_payload_addr.value) == DBUS_ADDR, \
        f"AW 地址应为 0x{DBUS_ADDR:08X}，实际=0x{int(dut.io_out_aw_payload_addr.value):08X}"

    # 反压: AW ready=0, 保持几拍, AW valid应持续
    for _ in range(3):
        await RisingEdge(dut.clk)
        assert int(dut.io_out_aw_valid.value) == 1, \
            "反压期间io_out_aw_valid应保持1"

    # 释放反压: 接受AW → awPhase 变 True
    dut.io_out_aw_ready.value = 1
    await RisingEdge(dut.clk)
    dut.io_out_aw_ready.value = 0

    # 等W通道出现（awPhase=True 后 W 通道激活）
    await wait_for_signal(dut, "io_out_w_valid", 1, timeout=10,
                          msg="T57: 等待 io_out_w_valid 超时")

    # W通道也延迟接受
    dut.io_out_w_ready.value = 0
    for _ in range(2):
        await RisingEdge(dut.clk)
        assert int(dut.io_out_w_valid.value) == 1, \
            "W通道反压期间 io_out_w_valid 应保持1"

    dut.io_out_w_ready.value = 1
    await RisingEdge(dut.clk)
    dut.io_out_w_ready.value = 0
    dut.io_dbus_w_valid.value = 0

    # 延迟发送B响应
    for _ in range(2):
        await RisingEdge(dut.clk)

    dut.io_out_b_valid.value = 1
    dut.io_out_b_payload_resp.value = 0

    # 等待B握手完成
    await wait_for_signal(dut, "io_out_b_ready", 1, timeout=10,
                          msg="T57: 等待 io_out_b_ready 超时")

    await RisingEdge(dut.clk)
    dut.io_out_b_valid.value = 0
    dut.io_dbus_b_ready.value = 0

    # 等state回到IDLE
    for _ in range(3):
        await RisingEdge(dut.clk)

    # 验证总线未死锁: 发起IBus读
    dut.io_ibus_ar_valid.value = 1
    dut.io_ibus_ar_payload_addr.value = 0x4000_0000
    dut.io_ibus_r_ready.value = 1

    # 等仲裁器接受 IBus AR
    await wait_for_signal(dut, "io_ibus_ar_ready", 1, timeout=10,
                          msg="T57: 反压后 IBus 请求未被接受")
    dut.io_ibus_ar_valid.value = 0

    # 等 IBUS_RD: io_out_ar_valid 出现
    await wait_for_signal(dut, "io_out_ar_valid", 1, timeout=10,
                          msg="T57: 反压后 io_out_ar_valid 未出现（总线可能死锁）")

    assert int(dut.io_out_ar_payload_addr.value) == 0x4000_0000, \
        f"IBus AR 地址错误: 0x{int(dut.io_out_ar_payload_addr.value):08X}"

    # 完成IBus读
    dut.io_out_ar_ready.value = 1
    await RisingEdge(dut.clk)
    dut.io_out_ar_ready.value = 0
    await RisingEdge(dut.clk)

    dut.io_out_r_valid.value = 1
    dut.io_out_r_payload_data.value = 0x1234_5678
    dut.io_out_r_payload_resp.value = 0
    await RisingEdge(dut.clk)

    assert int(dut.io_ibus_r_valid.value) == 1, \
        "T57: 反压后 IBus R 数据应正确转发"
    assert int(dut.io_ibus_r_payload_data.value) == 0x1234_5678, \
        f"T57: IBus R 数据错误: 0x{int(dut.io_ibus_r_payload_data.value):08X}"

    # 清理
    await RisingEdge(dut.clk)
    dut.io_out_r_valid.value = 0
    dut.io_ibus_r_ready.value = 0
