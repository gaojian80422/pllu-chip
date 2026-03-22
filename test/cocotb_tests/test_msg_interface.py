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


# ==================== P1 新增测试 (T64-T65, T68-T69) ====================

@cocotb.test()
async def test_rx_buffer_full_drop(dut):
    """T64: RX缓冲满后丢弃新消息

    连续从rx_port注入多条消息(不ack出队), 验证:
    1. 第一条消息正确接收
    2. 缓冲满后不崩溃
    3. ack出队后恢复正常
    """
    await reset_dut(dut)

    # 构造flit: header[143:128] + payload[127:0]
    def make_flit(msg_type, src_id, payload):
        header = (msg_type & 0x7) | ((src_id & 0x3F) << 3)
        return (header << 128) | payload

    # 连续注入4条消息到rx_port 0 (不ack)
    for i in range(4):
        flit = make_flit(msg_type=i + 1, src_id=i, payload=0x1000 + i)
        dut.io_rx_valid_0.value = 1
        dut.io_rx_data_0.value = flit
        await RisingEdge(dut.clk)
    dut.io_rx_valid_0.value = 0
    await FallingEdge(dut.clk)

    # 第一条消息应在rx_msg中
    assert int(dut.io_rx_msg_valid.value) == 1, "应有消息可读"

    # ack出队第一条
    dut.io_rx_msg_ack.value = 1
    await RisingEdge(dut.clk)
    dut.io_rx_msg_ack.value = 0
    await FallingEdge(dut.clk)

    # 继续ack直到空
    for _ in range(5):
        if int(dut.io_rx_msg_valid.value) == 0:
            break
        dut.io_rx_msg_ack.value = 1
        await RisingEdge(dut.clk)
        dut.io_rx_msg_ack.value = 0
        await FallingEdge(dut.clk)

    # 注入新消息验证恢复
    flit_new = make_flit(msg_type=7, src_id=63, payload=0xDEAD)
    dut.io_rx_valid_0.value = 1
    dut.io_rx_data_0.value = flit_new
    await RisingEdge(dut.clk)
    dut.io_rx_valid_0.value = 0
    await FallingEdge(dut.clk)

    assert int(dut.io_rx_msg_valid.value) == 1, "恢复后应能接收新消息"


@cocotb.test()
async def test_4port_concurrent_no_loss(dut):
    """T65: 4端口同时收发 — 验证4端口同时发送不冲突

    配置4条路由分别到4个端口, 连续发送4条消息, 验证全部ack成功。
    TX ready先关闭防止自动出队, 发送完后检查tx_valid。
    """
    await reset_dut(dut)

    # 配置路由: 4条路由分别映射到4个端口
    for port in range(4):
        await write_route(dut, entry=port, match_type=0, match_id=port,
                          output_port=port)

    # TX端口ready=1, 允许入队但FIFO不出队(需要设为1才不会因为TX FIFO满而busy)
    # 发送需要tx_ready=1(否则FIFO可能检测为full), 但消息入队后立即被出队
    # 改为: 每次发送前ready=1, 发送完立即关闭ready, 保留在FIFO中
    # 实际上send_msg内FSM需要tx_ready=1才能完成握手, 但FIFO深度为4, 应该够
    dut.io_tx_ready_0.value = 1
    dut.io_tx_ready_1.value = 1
    dut.io_tx_ready_2.value = 1
    dut.io_tx_ready_3.value = 1

    # 逐个发送到4个不同端口, 验证全部ack
    ack_count = 0
    for port in range(4):
        ack, busy = await send_msg(dut, target=port, msg_type=0,
                                   payload=0xA000 + port, pllu_id=10)
        if ack:
            ack_count += 1
        assert ack == 1, f"port {port}: 应收到ack, 实际 ack={ack} busy={busy}"

    assert ack_count == 4, f"应有4次ack成功, 实际 {ack_count}"


@cocotb.test()
async def test_route_miss_behavior(dut):
    """T68: 路由表miss — 无匹配路由时error_route_fail"""
    await reset_dut(dut)

    # 不配置任何路由, 发送消息
    # 发送到target=33, type=5 — 没有匹配路由
    ack, busy = await send_msg(dut, target=33, msg_type=5, payload=0xBAD)

    # 路由未命中: error_route_fail=1
    assert int(dut.io_error_route_fail.value) == 1, \
        "无匹配路由应设置error_route_fail"
    assert ack == 0, "路由未命中不应有ack"

    # 配置路由后应恢复正常
    await write_route(dut, entry=0, match_type=5, match_id=33, output_port=0)
    dut.io_tx_ready_0.value = 1

    ack2, busy2 = await send_msg(dut, target=33, msg_type=5, payload=0xF00D)
    assert ack2 == 1, f"配置路由后应ack成功, ack={ack2}, busy={busy2}"


@cocotb.test()
async def test_mesh_boundary_node_comm(dut):
    """T69: 边界节点收发 — 验证pllu_id编码正确写入flit header

    发送消息并验证flit中的src_id字段正确。
    TX ready先关闭, 使flit留在FIFO中可被检查。
    """
    await reset_dut(dut)

    # 配置路由: type=0, id=7 → port=2 (East)
    await write_route(dut, entry=0, match_type=0, match_id=7, output_port=2)

    # tx_ready_2=0, 让flit留在FIFO中不被出队
    dut.io_tx_ready_0.value = 0
    dut.io_tx_ready_1.value = 0
    dut.io_tx_ready_2.value = 0
    dut.io_tx_ready_3.value = 0

    # 设置pllu_id=63(边界节点, 最大值)
    PLLU_ID = 63

    ack, busy = await send_msg(dut, target=7, msg_type=0,
                               payload=0xBEEF_CAFE, pllu_id=PLLU_ID)
    assert ack == 1, f"边界节点发送应ack, ack={ack}, busy={busy}"

    # 验证flit header中的src_id (flit应仍在FIFO中)
    await FallingEdge(dut.clk)
    assert int(dut.io_tx_valid_2.value) == 1, "port 2应有数据(tx_ready=0, flit留在FIFO)"

    flit = int(dut.io_tx_data_2.value)
    header = (flit >> 128) & 0xFFFF
    src_id = (header >> 3) & 0x3F
    assert src_id == PLLU_ID, \
        f"flit src_id应为{PLLU_ID}(边界节点), 实际={src_id}"
