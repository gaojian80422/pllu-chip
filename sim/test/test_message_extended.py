"""消息接口深度验证: 256B上限、零长度、大小扫描、对齐

Phase 3 Step 3.2:
- 恰好256B消息完整传递
- 超过256B的行为(截断)
- 零长度消息
- 1B→256B递增每种长度验证正确接收
- 非对齐长度(奇数字节等)

hardware_spec.md §4.5:
- 消息最大256B (16 flit × 16B)
- length字段 [3:0] 表示payload长度(16B单位, 0-15), 最大15 → 240B
- 注: sim模型中 length 是 flit 数, effective_payload = length * 16

注: 硬件header中length字段4-bit(0-15), 对应有效payload 0-240B。
    但Message类允许直接传入任意payload, effective_payload()按length*16截断。
    因此256B = 16 flit, 但4-bit length最大15(240B)。
    本测试验证sim模型的实际行为边界。
"""
import pytest
from sim.message import Message, MessageUnit, TX_FIFO_DEPTH, RX_BUFFER_DEPTH
from sim.mesh import MeshNetwork
from sim.message import PORT_NORTH, PORT_EAST, PORT_SOUTH, PORT_WEST

pytestmark = pytest.mark.smoke


def _first_hop_port(mesh, src_id, dst_id):
    """计算XY路由的第一跳端口方向"""
    sr, sc = mesh._rc(src_id)
    dr, dc = mesh._rc(dst_id)
    if dc > sc:
        return PORT_EAST
    elif dc < sc:
        return PORT_WEST
    elif dr > sr:
        return PORT_SOUTH
    else:
        return PORT_NORTH


class TestMessageExact256:
    """Step 3.2: 恰好 256B 消息"""

    def test_exact_256_bytes_payload(self):
        """256B payload, length=16 flit — 验证 Message 结构能容纳"""
        payload = bytes(range(256))
        # length=16 表示 16×16=256B
        msg = Message(msg_type=0, src_id=0, length=16, payload=payload)
        assert len(msg.payload) == 256
        # effective_payload 截断到 length*16 = 256
        assert len(msg.effective_payload()) == 256
        assert msg.effective_payload() == payload

    def test_exact_240_bytes_max_header_length(self):
        """240B = length=15 (4-bit最大值), 硬件header中的实际上限"""
        payload = bytes(range(240))
        msg = Message(msg_type=0, src_id=0, length=15, payload=payload)
        assert len(msg.effective_payload()) == 240
        assert msg.effective_payload() == payload

    def test_256_bytes_through_mesh_direct(self):
        """256B消息通过直连Mesh传递(1跳), 验证完整性"""
        mesh = MeshNetwork(rows=1, cols=2)
        payload = bytes(range(256))
        msg = Message(msg_type=0, src_id=0, length=16, payload=payload, target_id=1)
        mesh.units[0].tx_enqueue(PORT_EAST, msg)
        mesh.tick()

        assert len(mesh.units[1].rx_buffer) == 1
        received = mesh.units[1].rx_buffer[0]
        assert received.payload == payload, "256B直连传递应保持完整"
        assert received.src_id == 0

    def test_240_bytes_through_mesh_multihop(self):
        """240B消息通过多跳Mesh传递, 验证完整性"""
        mesh = MeshNetwork(rows=2, cols=4)
        src, dst = 0, 7  # (0,0)→(1,3), 4跳
        mesh.setup_xy_route(src, dst, msg_type=0)

        payload = bytes(range(240))
        msg = Message(msg_type=0, src_id=src, length=15, payload=payload, target_id=dst)
        first_port = _first_hop_port(mesh, src, dst)
        mesh.units[src].tx_enqueue(first_port, msg)

        for _ in range(10):
            mesh.tick()

        assert len(mesh.units[dst].rx_buffer) == 1
        received = mesh.units[dst].rx_buffer[0]
        assert received.payload == payload, "240B多跳传递应保持完整"


class TestMessageOver256:
    """Step 3.2: 超过 256B 的行为"""

    def test_over_256_bytes_effective_truncation(self):
        """超过256B: effective_payload截断到 length*16"""
        payload_300 = bytes(range(256)) + bytes(44)  # 300B
        # length=15 (硬件最大值) → effective=240B
        msg = Message(msg_type=0, src_id=0, length=15, payload=payload_300)
        assert len(msg.effective_payload()) == 240, \
            "length=15时 effective_payload 应为240B"

    def test_over_256_raw_payload_preserved(self):
        """原始payload超过256B仍保留(sim不阻止), 但effective截断"""
        payload_512 = bytes(512)
        msg = Message(msg_type=0, src_id=0, length=15, payload=payload_512)
        assert len(msg.payload) == 512, "原始payload保留"
        assert len(msg.effective_payload()) == 240, "effective截断到240B"

    def test_length_16_effective_256(self):
        """length=16 (超出4-bit范围但sim不限制) → effective=256B"""
        payload = bytes(range(256))
        msg = Message(msg_type=0, src_id=0, length=16, payload=payload)
        # length=16 → 16*16=256
        assert len(msg.effective_payload()) == 256

    def test_large_length_truncation(self):
        """length=20 → effective=320B (如果payload够长)"""
        payload = bytes(400)
        msg = Message(msg_type=0, src_id=0, length=20, payload=payload)
        assert len(msg.effective_payload()) == 320


class TestMessageZeroLength:
    """Step 3.2: 零长度消息"""

    def test_zero_length_message(self):
        """length=0, payload=空: 纯控制消息"""
        msg = Message(msg_type=3, src_id=5, length=0, payload=b'')
        assert len(msg.effective_payload()) == 0
        assert msg.msg_type == 3
        assert msg.src_id == 5

    def test_zero_length_with_payload(self):
        """length=0 但payload非空: effective_payload仍为空"""
        msg = Message(msg_type=0, src_id=0, length=0, payload=bytes(32))
        assert len(msg.effective_payload()) == 0

    def test_zero_length_through_mesh(self):
        """零长度消息通过Mesh传递"""
        mesh = MeshNetwork(rows=1, cols=2)
        msg = Message(msg_type=2, src_id=0, length=0, payload=b'', target_id=1)
        mesh.units[0].tx_enqueue(PORT_EAST, msg)
        mesh.tick()

        assert len(mesh.units[1].rx_buffer) == 1
        received = mesh.units[1].rx_buffer[0]
        assert received.msg_type == 2
        assert len(received.effective_payload()) == 0

    def test_zero_length_check_wait(self):
        """零长度消息能被 check_wait 正确匹配"""
        unit = MessageUnit(pllu_id=0)
        msg = Message(msg_type=5, src_id=3, length=0, payload=b'')
        unit.rx_enqueue(msg)

        result = unit.check_wait(msg_type=5)
        assert result is not None
        assert result.src_id == 3
        assert result.msg_type == 5


class TestMessageSizeSweep:
    """Step 3.2: 1B→256B 递增, 每种长度验证正确接收"""

    def test_message_size_sweep_1_to_256(self):
        """从1B到256B每16B一个步进, 验证每种大小正确传递"""
        for size in range(16, 257, 16):
            length_flits = size // 16
            payload = bytes([size & 0xFF] * size)
            msg = Message(msg_type=0, src_id=0, length=length_flits, payload=payload)
            effective = msg.effective_payload()
            assert len(effective) == size, f"size={size}: effective应为{size}, 实际{len(effective)}"
            assert effective == payload[:size], f"size={size}: 数据不匹配"

    def test_message_size_sweep_through_mesh(self):
        """通过Mesh传递不同大小的消息, 验证payload完整"""
        sizes = [16, 32, 64, 128, 192, 240]
        for size in sizes:
            mesh = MeshNetwork(rows=1, cols=2)
            length_flits = size // 16
            payload = bytes([(i * 7 + size) & 0xFF for i in range(size)])
            msg = Message(msg_type=0, src_id=0, length=length_flits,
                          payload=payload, target_id=1)
            mesh.units[0].tx_enqueue(PORT_EAST, msg)
            mesh.tick()

            assert len(mesh.units[1].rx_buffer) == 1, f"size={size}: 消息未到达"
            received = mesh.units[1].rx_buffer[0]
            assert received.payload == payload, f"size={size}: payload不匹配"

    def test_message_size_sweep_odd_bytes(self):
        """奇数字节大小: 实际payload不是16B对齐, 验证effective_payload截断正确"""
        # 发送端 send() 使用 (length+15)//16 向上取整
        # 所以7B → length_flits=1 → effective=16B (含padding)
        # 但直接构造Message时, payload就是原始字节
        for size in [1, 3, 7, 15, 17, 33, 100, 200, 239]:
            payload = bytes([(i + size) & 0xFF for i in range(size)])
            length_flits = (size + 15) // 16
            msg = Message(msg_type=0, src_id=0, length=length_flits, payload=payload)
            effective = msg.effective_payload()
            # effective_payload 截断到 length_flits * 16, 但payload可能更短
            expected_len = min(len(payload), length_flits * 16)
            assert len(effective) == expected_len, \
                f"size={size}: effective长度应为{expected_len}, 实际{len(effective)}"


class TestMessageAlignment:
    """Step 3.2: 非对齐长度(奇数字节等)"""

    def test_odd_byte_payload(self):
        """奇数字节payload: 1, 3, 5, 7, 9, 11, 13, 15"""
        for size in [1, 3, 5, 7, 9, 11, 13, 15]:
            payload = bytes(range(size))
            # 1个flit = 16B, 这些都只需要1个flit
            msg = Message(msg_type=0, src_id=0, length=1, payload=payload)
            effective = msg.effective_payload()
            # payload比16B短, effective就是原payload
            assert effective == payload, f"size={size}: payload不匹配"

    def test_17_bytes_needs_2_flits(self):
        """17B payload: 需要2个flit, effective=32B(如果payload够)"""
        payload = bytes(range(17))
        msg = Message(msg_type=0, src_id=0, length=2, payload=payload)
        # effective_payload 截断到 2*16=32B, 但payload只有17B
        effective = msg.effective_payload()
        assert len(effective) == 17  # min(17, 32)

    def test_non_aligned_through_mesh(self):
        """非对齐payload通过Mesh传递, 数据保持完整"""
        for size in [1, 7, 15, 17, 31, 100]:
            mesh = MeshNetwork(rows=1, cols=2)
            payload = bytes([(i * 3 + size) & 0xFF for i in range(size)])
            length_flits = (size + 15) // 16
            msg = Message(msg_type=0, src_id=0, length=length_flits,
                          payload=payload, target_id=1)
            mesh.units[0].tx_enqueue(PORT_EAST, msg)
            mesh.tick()

            received = mesh.units[1].rx_buffer[0]
            assert received.payload == payload, \
                f"size={size}: 非对齐payload通过Mesh后应保持完整"

    def test_send_via_l1_non_aligned(self):
        """通过 MessageUnit.send() 发送非对齐长度, 验证 length 向上取整"""
        from sim.l1_sram import L1Sram
        unit = MessageUnit(pllu_id=0)
        config = (1 << 12) | (PORT_EAST << 9) | (1 << 3) | 0
        unit.config_route(0, config)

        l1 = L1Sram()
        for size in [1, 7, 15, 16, 17, 31, 32, 100]:
            # 重置TX FIFO
            unit.tx_fifos[PORT_EAST].clear()
            data = bytes([(i + size) & 0xFF for i in range(size)])
            l1.write_block(0x100, data)
            result = unit.send(0x100, size, target_id=1, msg_type=0, l1_sram=l1)
            assert result is True, f"size={size}: send应成功"
            assert len(unit.tx_fifos[PORT_EAST]) == 1
            msg = unit.tx_fifos[PORT_EAST][0]
            expected_flits = (size + 15) // 16
            assert msg.length == expected_flits, \
                f"size={size}: length应为{expected_flits}, 实际{msg.length}"


class TestMessageTypeFiltering:
    """消息类型过滤: check_wait 按 msg_type 匹配"""

    def test_multiple_types_in_buffer(self):
        """RX buffer中有多种类型, check_wait只匹配指定类型"""
        unit = MessageUnit(pllu_id=0)
        for t in range(4):
            unit.rx_enqueue(Message(msg_type=t, src_id=t, length=0, payload=b''))

        # 取 type=2
        result = unit.check_wait(msg_type=2)
        assert result is not None
        assert result.msg_type == 2
        assert result.src_id == 2

        # buffer中应剩3条
        assert len(unit.rx_buffer) == 3

    def test_check_wait_fifo_order(self):
        """多条同类型消息, check_wait返回最早入队的"""
        unit = MessageUnit(pllu_id=0)
        for i in range(3):
            unit.rx_enqueue(Message(msg_type=0, src_id=i, length=0, payload=b''))

        result = unit.check_wait(msg_type=0)
        assert result.src_id == 0, "应返回最早入队的消息(src_id=0)"

    def test_all_8_msg_types(self):
        """验证所有8种消息类型(0-7)都能正确匹配"""
        for msg_type in range(8):
            unit = MessageUnit(pllu_id=0)
            unit.rx_enqueue(Message(msg_type=msg_type, src_id=0, length=0, payload=b''))
            result = unit.check_wait(msg_type=msg_type)
            assert result is not None, f"msg_type={msg_type}: 应匹配"
            assert result.msg_type == msg_type
