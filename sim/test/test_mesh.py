"""Mesh网络测试: 参数化逐跳路由"""
import pytest
from sim.mesh import MeshNetwork
from sim.message import Message, MessageUnit

pytestmark = pytest.mark.smoke


class TestMeshTopology:
    def test_create_2x2(self):
        mesh = MeshNetwork(rows=2, cols=2)
        assert len(mesh.units) == 4

    def test_create_8x8(self):
        mesh = MeshNetwork(rows=8, cols=8)
        assert len(mesh.units) == 64

    def test_pllu_id_mapping(self):
        mesh = MeshNetwork(rows=2, cols=3)
        assert mesh.units[0].pllu_id == 0
        assert mesh.units[5].pllu_id == 5

    def test_neighbor_connections_center(self):
        mesh = MeshNetwork(rows=3, cols=3)
        neighbors = mesh.get_neighbors(4)
        assert neighbors[0] == 1   # North
        assert neighbors[1] == 5   # East
        assert neighbors[2] == 7   # South
        assert neighbors[3] == 3   # West

    def test_neighbor_connections_corner(self):
        mesh = MeshNetwork(rows=2, cols=2)
        neighbors = mesh.get_neighbors(0)
        assert neighbors[0] is None
        assert neighbors[1] == 1
        assert neighbors[2] == 2
        assert neighbors[3] is None


class TestMeshDirectSend:
    def test_direct_send_east(self):
        mesh = MeshNetwork(rows=2, cols=2)
        msg = Message(msg_type=1, src_id=0, length=1, payload=bytes(16), target_id=1)
        mesh.units[0].tx_enqueue(1, msg)
        mesh.tick()
        assert len(mesh.units[1].rx_buffer) == 1
        assert mesh.units[1].rx_buffer[0].src_id == 0

    def test_direct_send_south(self):
        mesh = MeshNetwork(rows=2, cols=2)
        msg = Message(msg_type=1, src_id=0, length=1, payload=bytes(16), target_id=2)
        mesh.units[0].tx_enqueue(2, msg)
        mesh.tick()
        assert len(mesh.units[2].rx_buffer) == 1


class TestMeshMultiHop:
    def test_two_hop_routing(self):
        """2跳: (0,0)→(1,1) 经过 (0,1)"""
        mesh = MeshNetwork(rows=2, cols=2)
        config0 = (1 << 12) | (1 << 9) | (3 << 3) | 1  # enable, port=E, match_id=3, type=1
        mesh.units[0].config_route(0, config0)
        config1 = (1 << 12) | (2 << 9) | (3 << 3) | 1  # enable, port=S, match_id=3, type=1
        mesh.units[1].config_route(0, config1)

        msg = Message(msg_type=1, src_id=0, length=1, payload=bytes(16), target_id=3)
        mesh.units[0].tx_enqueue(1, msg)

        mesh.tick()
        assert len(mesh.units[1].rx_buffer) == 0  # not final dest
        mesh.tick()
        assert len(mesh.units[3].rx_buffer) == 1
        assert mesh.units[3].rx_buffer[0].src_id == 0

    def test_multihop_delay_equals_manhattan(self):
        """Manhattan distance = 5 hops from (0,0) to (2,3)"""
        mesh = MeshNetwork(rows=4, cols=4)
        mesh.setup_xy_route(src_id=0, dst_id=11, msg_type=1)
        msg = Message(msg_type=1, src_id=0, length=0, payload=b'', target_id=11)
        mesh.units[0].tx_enqueue(1, msg)

        for _ in range(4):
            mesh.tick()
            assert len(mesh.units[11].rx_buffer) == 0
        mesh.tick()
        assert len(mesh.units[11].rx_buffer) == 1


class TestMesh8x8:
    def test_diagonal_delay(self):
        """(0,0)→(7,7) = 14 hops"""
        mesh = MeshNetwork(rows=8, cols=8)
        mesh.setup_xy_route(src_id=0, dst_id=63, msg_type=1)
        msg = Message(msg_type=1, src_id=0, length=0, payload=b'', target_id=63)
        mesh.units[0].tx_enqueue(1, msg)

        for _ in range(13):
            mesh.tick()
            assert len(mesh.units[63].rx_buffer) == 0
        mesh.tick()
        assert len(mesh.units[63].rx_buffer) == 1
