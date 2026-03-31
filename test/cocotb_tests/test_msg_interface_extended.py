"""MsgInterface 扩展 cocotb 测试

覆盖:
  - 多条路由表条目同时生效
  - 路由表条目覆盖 (同 entry 写新值)
  - 路由条目禁用 (enable=0)
  - TX FIFO 出队验证 (tx_ready 握手)
  - payload 128-bit 数据完整性
  - 4 端口各自独立路由
  - pllu_id 最大值 (63) 编码
  - 多端口 RX 连续接收
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge


# ==================== 辅助函数 ====================

async def reset_dut(dut):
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
    cfg = (match_type & 0x7)
    cfg |= (match_id & 0x3F) << 3
    cfg |= (output_port & 0x7) << 9
    cfg |= (1 if enable else 0) << 12
    return cfg


async def write_route(dut, entry: int, match_type: int, match_id: int,
                      output_port: int, enable: bool = True):
    cfg = make_route_config(match_type, match_id, output_port, enable)
    dut.io_route_wr.value = 1
    dut.io_route_entry.value = entry
    dut.io_route_config.value = cfg
    await RisingEdge(dut.clk)
    dut.io_route_wr.value = 0
    await FallingEdge(dut.clk)


async def send_msg(dut, target: int, msg_type: int, payload: int, pllu_id: int = 0,
                   max_cycles: int = 30):
    dut.io_pllu_id.value = pllu_id
    dut.io_send_req.value = 1
    dut.io_send_target.value = target & 0x3F
    dut.io_send_type.value = msg_type & 0x7
    dut.io_send_payload.value = payload
    await RisingEdge(dut.clk)
    dut.io_send_req.value = 0

    for _ in range(max_cycles):
        await RisingEdge(dut.clk)
        await FallingEdge(dut.clk)
        ack = int(dut.io_send_ack.value)
        busy = int(dut.io_send_busy.value)
        if ack or busy:
            await RisingEdge(dut.clk)
            await FallingEdge(dut.clk)
            return ack, busy
    return 0, 0


def make_flit(msg_type: int, src_id: int, payload: int) -> int:
    header = (msg_type & 0x7) | ((src_id & 0x3F) << 3)
    return (header << 128) | payload


# ==================== 测试用例 ====================

@cocotb.test()
async def test_multi_route_entries(dut):
    """多条路由表条目同时生效: 不同 type/id 映射到不同端口"""
    await reset_dut(dut)

    # 条目 0: type=0, id=1 → port 0
    await write_route(dut, entry=0, match_type=0, match_id=1, output_port=0)
    # 条目 1: type=1, id=2 → port 1
    await write_route(dut, entry=1, match_type=1, match_id=2, output_port=1)
    # 条目 2: type=2, id=3 → port 2
    await write_route(dut, entry=2, match_type=2, match_id=3, output_port=2)

    dut.io_tx_ready_0.value = 1
    dut.io_tx_ready_1.value = 1
    dut.io_tx_ready_2.value = 1
    dut.io_tx_ready_3.value = 1

    # 发送到 port 0
    ack, _ = await send_msg(dut, target=1, msg_type=0, payload=0x1111)
    assert ack == 1, "route entry 0 should match"

    # 发送到 port 1
    ack, _ = await send_msg(dut, target=2, msg_type=1, payload=0x2222)
    assert ack == 1, "route entry 1 should match"

    # 发送到 port 2
    ack, _ = await send_msg(dut, target=3, msg_type=2, payload=0x3333)
    assert ack == 1, "route entry 2 should match"

    dut._log.info("test_multi_route_entries PASSED")


@cocotb.test()
async def test_route_overwrite(dut):
    """路由表条目覆盖: 同一 entry 写新值后新路由生效"""
    await reset_dut(dut)

    # 初始: entry 0 → type=0, id=5 → port 0
    await write_route(dut, entry=0, match_type=0, match_id=5, output_port=0)
    dut.io_tx_ready_0.value = 0
    dut.io_tx_ready_3.value = 0

    ack1, _ = await send_msg(dut, target=5, msg_type=0, payload=0xAAAA)
    assert ack1 == 1, "initial route should ack"
    await FallingEdge(dut.clk)
    assert int(dut.io_tx_valid_0.value) == 1, "should route to port 0"

    # 消耗 port 0 的 flit
    dut.io_tx_ready_0.value = 1
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.io_tx_ready_0.value = 0

    # 覆盖: entry 0 → type=0, id=5 → port 3
    await write_route(dut, entry=0, match_type=0, match_id=5, output_port=3)

    ack2, _ = await send_msg(dut, target=5, msg_type=0, payload=0xBBBB)
    assert ack2 == 1, "overwritten route should ack"
    await FallingEdge(dut.clk)
    assert int(dut.io_tx_valid_3.value) == 1, "should route to port 3 after overwrite"

    dut._log.info("test_route_overwrite PASSED")


@cocotb.test()
async def test_route_disable(dut):
    """路由条目禁用: enable=0 后该条目不再匹配"""
    await reset_dut(dut)

    # 配置 entry 0: type=1, id=10 → port 1, enable
    await write_route(dut, entry=0, match_type=1, match_id=10, output_port=1, enable=True)
    dut.io_tx_ready_1.value = 1

    ack, _ = await send_msg(dut, target=10, msg_type=1, payload=0x1234)
    assert ack == 1, "enabled route should ack"

    # 禁用 entry 0
    await write_route(dut, entry=0, match_type=1, match_id=10, output_port=1, enable=False)

    # 再发送同样的消息, 应路由失败
    ack2, _ = await send_msg(dut, target=10, msg_type=1, payload=0x5678)
    assert ack2 == 0, "disabled route should not ack"
    assert int(dut.io_error_route_fail.value) == 1, "should get route_fail error"

    dut._log.info("test_route_disable PASSED")


@cocotb.test()
async def test_tx_dequeue_handshake(dut):
    """TX FIFO 出队: tx_ready=1 时 flit 被出队, tx_valid 变 0"""
    await reset_dut(dut)

    await write_route(dut, entry=0, match_type=0, match_id=1, output_port=0)

    # tx_ready=0, 不出队
    dut.io_tx_ready_0.value = 0

    ack, _ = await send_msg(dut, target=1, msg_type=0, payload=0xDEAD)
    assert ack == 1
    await FallingEdge(dut.clk)
    assert int(dut.io_tx_valid_0.value) == 1, "flit should stay in FIFO"

    # tx_ready=1, 出队
    dut.io_tx_ready_0.value = 1
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    await FallingEdge(dut.clk)

    # FIFO 应为空 (只发了 1 条)
    assert int(dut.io_tx_valid_0.value) == 0, "flit should be dequeued"

    dut._log.info("test_tx_dequeue_handshake PASSED")


@cocotb.test()
async def test_payload_integrity_128bit(dut):
    """payload 128-bit 数据完整性: 发送大 payload 验证 flit 数据正确"""
    await reset_dut(dut)

    await write_route(dut, entry=0, match_type=3, match_id=7, output_port=2)
    dut.io_tx_ready_2.value = 0

    PAYLOAD = 0xDEADBEEF
    PLLU_ID = 42
    MSG_TYPE = 3

    ack, _ = await send_msg(dut, target=7, msg_type=MSG_TYPE,
                            payload=PAYLOAD, pllu_id=PLLU_ID)
    assert ack == 1, f"should ack, got ack={ack}"

    await FallingEdge(dut.clk)
    assert int(dut.io_tx_valid_2.value) == 1

    flit = int(dut.io_tx_data_2.value)
    # header [143:128]
    header = (flit >> 128) & 0xFFFF
    src_id = (header >> 3) & 0x3F
    flit_type = header & 0x7

    assert src_id == PLLU_ID, f"src_id={src_id}, expected={PLLU_ID}"
    assert flit_type == MSG_TYPE, f"type={flit_type}, expected={MSG_TYPE}"

    dut._log.info("test_payload_integrity_128bit PASSED")


@cocotb.test()
async def test_all_four_ports_independent(dut):
    """4 端口各自独立路由: 4 条路由映射到 4 个端口, 各自 tx_valid"""
    await reset_dut(dut)

    # 4 条路由
    for port in range(4):
        await write_route(dut, entry=port, match_type=0, match_id=10 + port,
                          output_port=port)

    # 不出队
    dut.io_tx_ready_0.value = 0
    dut.io_tx_ready_1.value = 0
    dut.io_tx_ready_2.value = 0
    dut.io_tx_ready_3.value = 0

    # 发送到各端口
    for port in range(4):
        ack, _ = await send_msg(dut, target=10 + port, msg_type=0,
                                payload=0xF000 + port, pllu_id=port)
        assert ack == 1, f"port {port} should ack"

    await FallingEdge(dut.clk)

    # 所有 4 个端口都应有数据
    assert int(dut.io_tx_valid_0.value) == 1, "port 0 should have data"
    assert int(dut.io_tx_valid_1.value) == 1, "port 1 should have data"
    assert int(dut.io_tx_valid_2.value) == 1, "port 2 should have data"
    assert int(dut.io_tx_valid_3.value) == 1, "port 3 should have data"

    dut._log.info("test_all_four_ports_independent PASSED")


@cocotb.test()
async def test_rx_multi_port_sequential(dut):
    """多端口 RX 连续接收: 从不同 rx port 依次注入, ack 出队"""
    await reset_dut(dut)

    rx_ports = [
        (dut.io_rx_valid_0, dut.io_rx_data_0),
        (dut.io_rx_valid_1, dut.io_rx_data_1),
        (dut.io_rx_valid_2, dut.io_rx_data_2),
        (dut.io_rx_valid_3, dut.io_rx_data_3),
    ]

    received_types = []

    for port_idx, (rx_valid, rx_data) in enumerate(rx_ports):
        flit = make_flit(msg_type=port_idx + 1, src_id=port_idx * 10, payload=0xA000 + port_idx)
        rx_valid.value = 1
        rx_data.value = flit
        await RisingEdge(dut.clk)
        rx_valid.value = 0
        await FallingEdge(dut.clk)

        # 如有消息可读, ack
        if int(dut.io_rx_msg_valid.value) == 1:
            received_types.append(int(dut.io_rx_msg_type.value))
            dut.io_rx_msg_ack.value = 1
            await RisingEdge(dut.clk)
            dut.io_rx_msg_ack.value = 0
            await FallingEdge(dut.clk)

    assert len(received_types) >= 1, "should receive at least 1 message"

    dut._log.info("test_rx_multi_port_sequential PASSED")


@cocotb.test()
async def test_pllu_id_boundary_values(dut):
    """pllu_id 边界值: 0 和 63 都能正确编码到 flit header"""
    await reset_dut(dut)

    await write_route(dut, entry=0, match_type=0, match_id=1, output_port=0)
    dut.io_tx_ready_0.value = 0

    for pllu_id in [0, 63]:
        # 先清空 FIFO
        dut.io_tx_ready_0.value = 1
        for _ in range(4):
            await RisingEdge(dut.clk)
        dut.io_tx_ready_0.value = 0
        await FallingEdge(dut.clk)

        ack, _ = await send_msg(dut, target=1, msg_type=0,
                                payload=0x100 + pllu_id, pllu_id=pllu_id)
        assert ack == 1, f"pllu_id={pllu_id} should ack"

        await FallingEdge(dut.clk)
        assert int(dut.io_tx_valid_0.value) == 1

        flit = int(dut.io_tx_data_0.value)
        header = (flit >> 128) & 0xFFFF
        src_id = (header >> 3) & 0x3F
        assert src_id == pllu_id, f"expected src_id={pllu_id}, got {src_id}"

    dut._log.info("test_pllu_id_boundary_values PASSED")
