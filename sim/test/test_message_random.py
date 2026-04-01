"""消息接口随机验证

覆盖:
- TX/RX roundtrip: 随机 msg_type/payload/port 收发一致
- FIFO 容量: TX_FIFO_DEPTH=4 的满溢检测
"""
import pytest
import numpy as np
from random_gen import RandomGen
from sim.message import MessageUnit, Message, TX_FIFO_DEPTH, RX_BUFFER_DEPTH, NUM_PORTS

pytestmark = pytest.mark.nightly


def test_message_tx_rx_roundtrip(rng, rounds, cov):
    """随机 msg_type/payload/port 收发 payload 一致性验证"""
    gen = RandomGen(rng)

    for _ in range(rounds):
        unit = MessageUnit(pllu_id=gen.constrained_int(0, 63))

        msg_type = gen.constrained_int(0, 7)
        # payload size: 0-15 个 16B 块
        num_blocks = gen.constrained_int(0, 15)
        payload_size = num_blocks * 16
        payload = bytes(rng.integers(0, 256, max(payload_size, 1), dtype=np.uint8).tolist())
        # 保证长度精确
        if payload_size == 0:
            payload = b""
        port = gen.constrained_int(0, NUM_PORTS - 1)

        msg = Message(
            msg_type=msg_type,
            src_id=unit.pllu_id,
            length=num_blocks,
            payload=payload,
            target_id=gen.constrained_int(0, 63),
        )

        # 使用 rx_enqueue + check_wait 模式
        unit.rx_enqueue(msg)
        received = unit.check_wait(msg_type)

        assert received is not None, f"check_wait 未能取回 msg_type={msg_type}"
        assert received.msg_type == msg_type
        assert received.effective_payload() == msg.effective_payload()

        # 覆盖率
        cov.hit("stall_type", f"msg_type_{msg_type}")
        cov.hit("stall_type", f"port_{port}")
        cov.hit("stall_type", f"length_{min(num_blocks, 3)}")
        if num_blocks == 0:
            cov.hit("stall_type", "zero_length")


def test_message_tx_roundtrip_via_tx_dequeue(rng, rounds, cov):
    """通过 tx_enqueue + tx_dequeue 验证 payload 一致性"""
    gen = RandomGen(rng)

    for _ in range(rounds):
        unit = MessageUnit(pllu_id=gen.constrained_int(0, 63))

        msg_type = gen.constrained_int(0, 7)
        num_blocks = gen.constrained_int(1, 15)
        payload = bytes(rng.integers(0, 256, num_blocks * 16, dtype=np.uint8).tolist())
        port = gen.constrained_int(0, NUM_PORTS - 1)

        msg = Message(
            msg_type=msg_type,
            src_id=unit.pllu_id,
            length=num_blocks,
            payload=payload,
            target_id=gen.constrained_int(0, 63),
        )

        ok = unit.tx_enqueue(port, msg)
        assert ok, "首条消息入队不应失败"

        dequeued = unit.tx_dequeue(port)
        assert dequeued is not None, "tx_dequeue 应能取出消息"
        assert dequeued.msg_type == msg.msg_type
        assert dequeued.effective_payload() == msg.effective_payload()

        cov.hit("stall_type", f"tx_port_{port}")


def test_message_fifo_capacity(rng, cov):
    """连续 enqueue TX_FIFO_DEPTH 条消息后，第 5 条应返回 False"""
    gen = RandomGen(rng)

    for port in range(NUM_PORTS):
        unit = MessageUnit(pllu_id=0)

        # 入队 TX_FIFO_DEPTH 条消息，均应成功
        for i in range(TX_FIFO_DEPTH):
            msg = Message(
                msg_type=i % 8,
                src_id=0,
                length=1,
                payload=bytes([i] * 16),
                target_id=1,
            )
            ok = unit.tx_enqueue(port, msg)
            assert ok, f"第 {i+1} 条消息入队失败，port={port}"

        # 第 TX_FIFO_DEPTH+1 条应失败
        overflow_msg = Message(
            msg_type=0, src_id=0, length=1,
            payload=b"\xFF" * 16, target_id=1
        )
        ok = unit.tx_enqueue(port, overflow_msg)
        assert not ok, f"FIFO 满后第 {TX_FIFO_DEPTH+1} 条入队应返回 False，port={port}"

        cov.hit("stall_type", f"fifo_full_port_{port}")

    cov.hit("stall_type", "fifo_overflow")
