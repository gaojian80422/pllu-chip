"""
MsgInterface cocotb 测试
路由表 + 发送FSM + 4×TX FIFO + RX缓冲
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge


# ==================== 辅助函数 ====================

async def reset_dut(dut):
    """复位 DUT，初始化所有输入"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    dut.reset.value = 1

    dut.io_send_req.value = 0
    dut.io_send_target.value = 0
    dut.io_send_type.value = 0
    dut.io_send_payload.value = 0
    dut.io_pllu_id.value = 0

    dut.io_tx_ready_0.value = 0
    dut.io_tx_ready_1.value = 0
    dut.io_tx_ready_2.value = 0
    dut.io_tx_ready_3.value = 0

    dut.io_rx_valid_0.value = 0
    dut.io_rx_valid_1.value = 0
    dut.io_rx_valid_2.value = 0
    dut.io_rx_valid_3.value = 0
    dut.io_rx_data_0.value = 0
    dut.io_rx_data_1.value = 0
    dut.io_rx_data_2.value = 0
    dut.io_rx_data_3.value = 0

    dut.io_rx_msg_ack.value = 0
    dut.io_route_wr.value = 0
    dut.io_route_entry.value = 0
    dut.io_route_config.value = 0

    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


def make_route_config(match_type: int, match_id: int, output_port: int, enable: bool) -> int:
    """构造路由表条目配置值
    [2:0]  match_type
    [8:3]  match_id
    [11:9] output_port
    [12]   enable
    """
    cfg = (match_type & 0x7)
    cfg |= (match_id & 0x3F) << 3
    cfg |= (output_port & 0x7) << 9
    cfg |= (1 if enable else 0) << 12
    return cfg


async def write_route(dut, entry: int, match_type: int, match_id: int,
                      output_port: int, enable: bool = True):
    """写一条路由表条目"""
    cfg = make_route_config(match_type, match_id, output_port, enable)
    dut.io_route_wr.value = 1
    dut.io_route_entry.value = entry
    dut.io_route_config.value = cfg
    await RisingEdge(dut.clk)
    dut.io_route_wr.value = 0
    await FallingEdge(dut.clk)


async def send_msg(dut, target: int, msg_type: int, payload: int, pllu_id: int = 0,
                   max_cycles: int = 30):
    """发送一条消息, 等待 send_ack 或 send_busy

    FSM: IDLE→(send_req)→ROUTE_LOOKUP→TX_ENQUEUE→(ack/busy)→IDLE
    时序说明:
      - send_req=1 在 RisingEdge 被采样，此后清 0
      - 等下一个 RisingEdge+FallingEdge 循环检查 ack/busy
      - 检测到 ack/busy 后再等一个额外 RisingEdge，确保 FSM 完全回到 IDLE
    """
    dut.io_pllu_id.value = pllu_id
    dut.io_send_req.value = 1
    dut.io_send_target.value = target & 0x3F
    dut.io_send_type.value = msg_type & 0x7
    dut.io_send_payload.value = payload
    await RisingEdge(dut.clk)  # IDLE → ROUTE_LOOKUP (FSM 采样 send_req)
    dut.io_send_req.value = 0

    # 等 FSM 完成（最多 max_cycles 拍）
    for _ in range(max_cycles):
        await RisingEdge(dut.clk)
        await FallingEdge(dut.clk)
        ack  = int(dut.io_send_ack.value)
        busy = int(dut.io_send_busy.value)
        if ack or busy:
            # 额外等一拍让 FSM 回到 IDLE，避免下次 send_req 在 TX_ENQUEUE 时被忽略
            await RisingEdge(dut.clk)
            await FallingEdge(dut.clk)
            return ack, busy
    return 0, 0


# ==================== 测试用例 ====================

@cocotb.test()
async def test_route_config(dut):
    """写路由表条目, 验证发送时匹配正确端口"""
    await reset_dut(dut)

    # 配置路由: type=1, id=5 → port=2
    await write_route(dut, entry=0, match_type=1, match_id=5, output_port=2)

    # 发送消息 target=5, type=1 → 应进入 port 2 的 TX FIFO
    ack, busy = await send_msg(dut, target=5, msg_type=1, payload=0xABCD, pllu_id=0)
    assert ack == 1, f"应收到 send_ack, ack={ack}, busy={busy}"
    assert busy == 0, "不应 busy"

    # TX FIFO port 2 应有数据
    await FallingEdge(dut.clk)
    assert int(dut.io_tx_valid_2.value) == 1, "port 2 应有数据"
    assert int(dut.io_tx_valid_0.value) == 0, "port 0 应无数据"
    assert int(dut.io_tx_valid_1.value) == 0, "port 1 应无数据"
    assert int(dut.io_tx_valid_3.value) == 0, "port 3 应无数据"


@cocotb.test()
async def test_send_basic(dut):
    """配置路由 → send_req → 验证 TX FIFO 有数据"""
    await reset_dut(dut)

    # 配置路由: type=2, id=10 → port=0 (North)
    await write_route(dut, entry=3, match_type=2, match_id=10, output_port=0)

    ack, busy = await send_msg(dut, target=10, msg_type=2, payload=0x12345678, pllu_id=7)
    assert ack == 1, f"send_ack 应为 1, 实际 ack={ack} busy={busy}"

    # port 0 应有数据
    await FallingEdge(dut.clk)
    assert int(dut.io_tx_valid_0.value) == 1, "port 0 应有 flit"

    # 读取 flit 验证 header
    flit = int(dut.io_tx_data_0.value)
    # header 在高 16 位 [143:128]
    header   = (flit >> 128) & 0xFFFF
    src_id   = (header >> 3) & 0x3F
    msg_type = header & 0x7
    assert src_id == 7,  f"src_id 应为 7, 实际 {src_id}"
    assert msg_type == 2, f"msg_type 应为 2, 实际 {msg_type}"


@cocotb.test()
async def test_route_fail(dut):
    """无匹配路由 → error_route_fail"""
    await reset_dut(dut)

    # 不配置任何路由, 直接发送 (target=15 在 6-bit 范围内)
    ack, busy = await send_msg(dut, target=15, msg_type=3, payload=0)
    # 路由未命中: error_route_fail=1, send_ack=0
    assert int(dut.io_error_route_fail.value) == 1, "应设置 error_route_fail"
    assert ack == 0, "路由未命中不应有 send_ack"


@cocotb.test()
async def test_tx_full(dut):
    """连续 push 满 TX FIFO → send_busy"""
    await reset_dut(dut)

    # 配置路由: type=0, id=1 → port=1
    await write_route(dut, entry=0, match_type=0, match_id=1, output_port=1)

    # 连续发送 4 条消息 (depth=4), 不 dequeue
    for i in range(4):
        ack, busy = await send_msg(dut, target=1, msg_type=0, payload=i + 1)
        assert ack == 1, f"第 {i+1} 条应 ack, 实际 ack={ack} busy={busy}"
        assert busy == 0, f"第 {i+1} 条不应 busy"

    # port 1 应满
    assert int(dut.io_tx_valid_1.value) == 1, "port 1 应有数据"

    # 第 5 条发送请求, FSM 应进入 TX_ENQUEUE 后检测到 full 拉高 send_busy
    dut.io_send_req.value = 1
    dut.io_send_target.value = 1
    dut.io_send_type.value = 0
    dut.io_send_payload.value = 0x99
    await RisingEdge(dut.clk)
    dut.io_send_req.value = 0

    # 等几拍让 FSM 到 TX_ENQUEUE 并检测到 full
    busy_seen = False
    for _ in range(8):
        await RisingEdge(dut.clk)
        await FallingEdge(dut.clk)
        if int(dut.io_send_busy.value):
            busy_seen = True
            break

    assert busy_seen, "应收到 send_busy"
    assert int(dut.io_send_ack.value) == 0, "busy 时不应有 ack"


@cocotb.test()
async def test_receive(dut):
    """从 rx_port 注入消息 → rx_msg_valid + 正确 type"""
    await reset_dut(dut)

    # 构造一个 flit: header[143:128] + payload[127:0]
    # header: type=5, src=3, length=0
    msg_type = 5
    src_id   = 3
    header   = (msg_type & 0x7) | ((src_id & 0x3F) << 3)
    payload  = 0xCAFEBABE
    flit     = (header << 128) | payload

    # 从 rx_port 0 注入
    dut.io_rx_valid_0.value = 1
    dut.io_rx_data_0.value = flit
    await RisingEdge(dut.clk)
    dut.io_rx_valid_0.value = 0
    await FallingEdge(dut.clk)

    # rx_msg_valid 应拉高
    assert int(dut.io_rx_msg_valid.value) == 1, "应有消息"

    # 验证 type 和 src
    rx_type = int(dut.io_rx_msg_type.value)
    rx_src  = int(dut.io_rx_msg_src.value)
    assert rx_type == msg_type, f"type 应为 {msg_type}, 实际 {rx_type}"
    assert rx_src == src_id,   f"src 应为 {src_id}, 实际 {rx_src}"

    # ack 出队
    dut.io_rx_msg_ack.value = 1
    await RisingEdge(dut.clk)
    dut.io_rx_msg_ack.value = 0
    await FallingEdge(dut.clk)

    assert int(dut.io_rx_msg_valid.value) == 0, "ack 后应无消息"


@cocotb.test()
async def test_send_ack_busy_mutex(dut):
    """send_ack 和 send_busy 不同时为 True"""
    await reset_dut(dut)

    # 配置路由
    await write_route(dut, entry=0, match_type=1, match_id=2, output_port=3)

    # 发送消息
    dut.io_send_req.value = 1
    dut.io_send_target.value = 2
    dut.io_send_type.value = 1
    dut.io_send_payload.value = 0x1234
    await RisingEdge(dut.clk)
    dut.io_send_req.value = 0

    # 连续检查 20 个周期
    for cycle in range(20):
        await RisingEdge(dut.clk)
        await FallingEdge(dut.clk)
        ack  = int(dut.io_send_ack.value)
        busy = int(dut.io_send_busy.value)
        assert not (ack == 1 and busy == 1), \
            f"周期 {cycle}: send_ack 和 send_busy 不应同时为 True"
        if ack:
            break
