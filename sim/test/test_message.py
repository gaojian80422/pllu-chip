"""消息接口单元测试"""
import pytest
from sim.message import Message, RouteEntry, MessageUnit


class TestMessage:
    """Message 数据结构测试"""

    def test_create_message(self):
        """构造消息"""
        msg = Message(msg_type=3, src_id=7, length=2, payload=bytes(32))
        assert msg.msg_type == 3
        assert msg.src_id == 7
        assert msg.length == 2
        assert len(msg.payload) == 32

    def test_message_max_payload(self):
        """最大 payload 240B (length=15, 4-bit字段最大值)"""
        msg = Message(msg_type=0, src_id=0, length=15, payload=bytes(240))
        assert len(msg.payload) == 240

    def test_message_payload_truncate(self):
        """payload 超过 length*16 时截断"""
        msg = Message(msg_type=0, src_id=0, length=1, payload=bytes(32))
        assert len(msg.effective_payload()) <= 16


class TestRouteEntry:
    """路由表条目测试"""

    def test_from_config_value(self):
        """从寄存器值解析路由条目"""
        # match_type=3, match_id=7, output_port=2, enable=1
        # [2:0]=type, [8:3]=id, [11:9]=port, [12]=enable
        config = (1 << 12) | (2 << 9) | (7 << 3) | 3
        entry = RouteEntry.from_config(config)
        assert entry.match_type == 3
        assert entry.match_id == 7
        assert entry.output_port == 2
        assert entry.enable is True

    def test_match_hit(self):
        """路由匹配成功"""
        entry = RouteEntry(match_type=2, match_id=5, output_port=1, enable=True)
        assert entry.matches(msg_type=2, target_id=5) is True

    def test_match_miss_type(self):
        """类型不匹配"""
        entry = RouteEntry(match_type=2, match_id=5, output_port=1, enable=True)
        assert entry.matches(msg_type=3, target_id=5) is False

    def test_match_disabled(self):
        """条目禁用"""
        entry = RouteEntry(match_type=2, match_id=5, output_port=1, enable=False)
        assert entry.matches(msg_type=2, target_id=5) is False


class TestMessageUnit:
    """MessageUnit 单元测试"""

    def test_config_route(self):
        """CONFIG_MSG 配置路由表"""
        unit = MessageUnit(pllu_id=0)
        config = (1 << 12) | (2 << 9) | (7 << 3) | 3
        unit.config_route(0, config)
        assert unit.route_table[0].enable is True
        assert unit.route_table[0].output_port == 2

    def test_tx_fifo_enqueue(self):
        """发送 FIFO 入队"""
        unit = MessageUnit(pllu_id=0)
        msg = Message(msg_type=1, src_id=0, length=1, payload=bytes(16))
        assert unit.tx_enqueue(0, msg) is True  # port 0
        assert len(unit.tx_fifos[0]) == 1

    def test_tx_fifo_full(self):
        """发送 FIFO 满时返回 False"""
        unit = MessageUnit(pllu_id=0)
        msg = Message(msg_type=1, src_id=0, length=1, payload=bytes(16))
        for _ in range(4):
            unit.tx_enqueue(0, msg)
        assert unit.tx_enqueue(0, msg) is False  # 第5个

    def test_rx_buffer_enqueue_dequeue(self):
        """接收缓冲入队出队"""
        unit = MessageUnit(pllu_id=0)
        msg = Message(msg_type=2, src_id=5, length=1, payload=bytes(16))
        unit.rx_enqueue(msg)
        result = unit.check_wait(msg_type=2)
        assert result is not None
        assert result.src_id == 5

    def test_rx_buffer_no_match(self):
        """接收缓冲无匹配"""
        unit = MessageUnit(pllu_id=0)
        msg = Message(msg_type=2, src_id=5, length=1, payload=bytes(16))
        unit.rx_enqueue(msg)
        result = unit.check_wait(msg_type=3)
        assert result is None

    def test_rx_buffer_full(self):
        """接收缓冲满时丢弃"""
        unit = MessageUnit(pllu_id=0)
        for i in range(4):
            unit.rx_enqueue(Message(msg_type=1, src_id=i, length=0, payload=b''))
        # 第5个应该被丢弃(缓冲满)
        unit.rx_enqueue(Message(msg_type=1, src_id=99, length=0, payload=b''))
        assert len(unit.rx_buffer) == 4

    def test_send_with_route(self):
        """send() 查路由表选端口"""
        unit = MessageUnit(pllu_id=0)
        # 配置: type=1, target_id=5的消息走port 2
        config = (1 << 12) | (2 << 9) | (5 << 3) | 1  # enable, port=2, match_id=5, type=1
        unit.config_route(0, config)
        # 准备 L1 数据
        from sim.l1_sram import L1Sram
        l1 = L1Sram()
        l1.write_block(0x100, bytes(16))
        result = unit.send(0x100, 16, target_id=5, msg_type=1, l1_sram=l1)
        assert result is True
        assert len(unit.tx_fifos[2]) == 1  # port 2

    def test_send_no_route(self):
        """send() 路由表无匹配 → route_fail"""
        unit = MessageUnit(pllu_id=0)
        from sim.l1_sram import L1Sram
        l1 = L1Sram()
        result = unit.send(0x100, 16, target_id=5, msg_type=1, l1_sram=l1)
        assert result is True  # 发送不阻塞, 但设置错误标志
        assert unit.error_route_fail is True

    def test_send_tx_full(self):
        """send() TX 满 → 返回 False"""
        unit = MessageUnit(pllu_id=0)
        config = (1 << 12) | (0 << 9) | (5 << 3) | 1  # match target=5
        unit.config_route(0, config)
        from sim.l1_sram import L1Sram
        l1 = L1Sram()
        l1.write_block(0x100, bytes(16))
        # 填满 port 0 的 TX FIFO
        for _ in range(4):
            unit.send(0x100, 16, target_id=5, msg_type=1, l1_sram=l1)
        result = unit.send(0x100, 16, target_id=5, msg_type=1, l1_sram=l1)
        assert result is False
