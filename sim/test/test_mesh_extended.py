"""Mesh 网络扩展测试: 边界节点、并发、8×8 全路径

覆盖空白:
- 角落/边缘节点发送接收
- 4端口并发发送无数据丢失
- 8×8 mesh 多路径并发
- XY路由: 多条路径同时传输
"""
import pytest
from sim.mesh import MeshNetwork
from sim.message import (Message, MessageUnit, NUM_PORTS,
                         PORT_NORTH, PORT_EAST, PORT_SOUTH, PORT_WEST)


class TestMeshCornerEdge:
    """角落和边缘节点测试"""

    def test_corner_00_send_all_directions(self):
        """(0,0)角落: 只有E和S两个有效端口"""
        mesh = MeshNetwork(rows=3, cols=3)
        neighbors = mesh.get_neighbors(0)
        assert neighbors[PORT_NORTH] is None
        assert neighbors[PORT_WEST] is None
        assert neighbors[PORT_EAST] == 1
        assert neighbors[PORT_SOUTH] == 3

        # 发送到EAST
        msg = Message(msg_type=0, src_id=0, length=0, payload=b'', target_id=1)
        mesh.units[0].tx_enqueue(PORT_EAST, msg)
        mesh.tick()
        assert len(mesh.units[1].rx_buffer) == 1

    def test_corner_77_send_to_00(self):
        """(7,7)→(0,0): 最长路径14跳"""
        mesh = MeshNetwork(rows=8, cols=8)
        mesh.setup_xy_route(src_id=63, dst_id=0, msg_type=0)
        msg = Message(msg_type=0, src_id=63, length=0, payload=b'', target_id=0)
        mesh.units[63].tx_enqueue(PORT_WEST, msg)

        for _ in range(13):
            mesh.tick()
            assert len(mesh.units[0].rx_buffer) == 0
        mesh.tick()
        assert len(mesh.units[0].rx_buffer) == 1

    def test_edge_node_north_boundary(self):
        """第一行节点: North端口为None"""
        mesh = MeshNetwork(rows=4, cols=4)
        for col in range(4):
            neighbors = mesh.get_neighbors(col)
            assert neighbors[PORT_NORTH] is None, f"col={col}: 第一行North应为None"
            if col < 3:
                assert neighbors[PORT_EAST] is not None

    def test_edge_node_south_boundary(self):
        """最后一行节点: South端口为None"""
        mesh = MeshNetwork(rows=4, cols=4)
        for col in range(4):
            pllu_id = 12 + col  # 最后一行
            neighbors = mesh.get_neighbors(pllu_id)
            assert neighbors[PORT_SOUTH] is None, f"col={col}: 最后一行South应为None"


class TestMeshConcurrentSend:
    """并发发送"""

    def test_4_ports_concurrent_no_loss(self):
        """中心节点(1,1)同时从4个邻居收消息"""
        mesh = MeshNetwork(rows=3, cols=3)
        center = 4  # (1,1)

        # 4个邻居同时发送到中心
        neighbors = [(1, PORT_SOUTH), (3, PORT_EAST), (5, PORT_WEST), (7, PORT_NORTH)]
        for src_id, port in neighbors:
            msg = Message(msg_type=0, src_id=src_id, length=0,
                          payload=bytes([src_id] * 16), target_id=center)
            mesh.units[src_id].tx_enqueue(port, msg)

        mesh.tick()
        assert len(mesh.units[center].rx_buffer) == 4, \
            f"应收到4条消息, 实际 {len(mesh.units[center].rx_buffer)}"

        # 验证所有src_id都正确
        received_srcs = {msg.src_id for msg in mesh.units[center].rx_buffer}
        assert received_srcs == {1, 3, 5, 7}

    def test_multiple_simultaneous_transfers(self):
        """多条独立路径同时传输"""
        mesh = MeshNetwork(rows=4, cols=4)

        # 路径1: 0→15 (对角)
        mesh.setup_xy_route(0, 15, msg_type=0)
        # 路径2: 3→12 (反对角)
        mesh.setup_xy_route(3, 12, msg_type=1)

        msg1 = Message(msg_type=0, src_id=0, length=0, payload=b'path1', target_id=15)
        msg2 = Message(msg_type=1, src_id=3, length=0, payload=b'path2', target_id=12)

        mesh.units[0].tx_enqueue(PORT_EAST, msg1)
        mesh.units[3].tx_enqueue(PORT_WEST, msg2)  # (0,3)→(3,0): XY先WEST

        # 两条路径都是6跳
        for _ in range(6):
            mesh.tick()

        assert len(mesh.units[15].rx_buffer) == 1, "路径1应到达"
        assert len(mesh.units[12].rx_buffer) == 1, "路径2应到达"
        assert mesh.units[15].rx_buffer[0].src_id == 0
        assert mesh.units[12].rx_buffer[0].src_id == 3

    def test_broadcast_from_center(self):
        """中心节点向4个邻居广播"""
        mesh = MeshNetwork(rows=3, cols=3)
        center = 4
        neighbors = mesh.get_neighbors(center)

        for port in range(4):
            if neighbors[port] is not None:
                msg = Message(msg_type=0, src_id=center, length=0,
                              payload=b'', target_id=neighbors[port])
                mesh.units[center].tx_enqueue(port, msg)

        mesh.tick()

        # 所有4个邻居都应收到
        for port in range(4):
            if neighbors[port] is not None:
                assert len(mesh.units[neighbors[port]].rx_buffer) == 1, \
                    f"port {port} → PLLU {neighbors[port]} 未收到消息"


class TestMesh8x8Extended:
    """8×8 Mesh 扩展场景"""

    def test_all_corners_to_center(self):
        """4个角落同时发送到(3,3)"""
        mesh = MeshNetwork(rows=8, cols=8)
        center = 3 * 8 + 3  # PLLU 27

        corners = [0, 7, 56, 63]
        for corner in corners:
            mesh.setup_xy_route(corner, center, msg_type=0)

        # 同时发送
        for corner in corners:
            r, c = mesh._rc(corner)
            cr, cc = mesh._rc(center)
            # 确定第一跳方向
            if cc > c:
                first_port = PORT_EAST
            elif cc < c:
                first_port = PORT_WEST
            elif cr > r:
                first_port = PORT_SOUTH
            else:
                first_port = PORT_NORTH

            msg = Message(msg_type=0, src_id=corner, length=0,
                          payload=bytes([corner]), target_id=center)
            mesh.units[corner].tx_enqueue(first_port, msg)

        # 最大路径 = |7-3| + |7-3| = 8 跳, 加余量
        for _ in range(15):
            mesh.tick()

        assert len(mesh.units[center].rx_buffer) == 4, \
            f"中心应收到4条消息, 实际 {len(mesh.units[center].rx_buffer)}"

    def test_xy_route_helper_correctness(self):
        """验证setup_xy_route helper对所有距离正确"""
        mesh = MeshNetwork(rows=4, cols=4)

        test_pairs = [(0, 15), (3, 12), (5, 10), (0, 3), (0, 12)]
        for src, dst in test_pairs:
            m = MeshNetwork(rows=4, cols=4)
            m.setup_xy_route(src, dst, msg_type=0)

            sr, sc = m._rc(src)
            dr, dc = m._rc(dst)
            manhattan = abs(dr - sr) + abs(dc - sc)

            # 确定第一跳方向
            if dc > sc:
                first_port = PORT_EAST
            elif dc < sc:
                first_port = PORT_WEST
            elif dr > sr:
                first_port = PORT_SOUTH
            else:
                first_port = PORT_NORTH

            msg = Message(msg_type=0, src_id=src, length=0, payload=b'', target_id=dst)
            m.units[src].tx_enqueue(first_port, msg)

            for _ in range(manhattan):
                m.tick()

            assert len(m.units[dst].rx_buffer) == 1, \
                f"({sr},{sc})→({dr},{dc}) manhattan={manhattan}: 未到达"


class TestMeshRouteFailure:
    """路由失败处理"""

    def test_no_route_configured(self):
        """中间节点无路由 → error_route_fail"""
        mesh = MeshNetwork(rows=3, cols=3)
        # 不配置PLLU 1的路由表
        msg = Message(msg_type=0, src_id=0, length=0, payload=b'', target_id=2)
        mesh.units[0].tx_enqueue(PORT_EAST, msg)

        mesh.tick()
        # PLLU 1收到但target_id=2不是自己, 且无路由
        assert mesh.units[1].error_route_fail is True
        # 消息不应到达PLLU 2
        assert len(mesh.units[2].rx_buffer) == 0
