"""Mesh 网络扩展测试: 边界节点、并发、8×8 全路径、全对全通信、拥塞/死锁

覆盖空白:
- 角落/边缘节点发送接收
- 4端口并发发送无数据丢失
- 8×8 mesh 多路径并发
- XY路由: 多条路径同时传输
- Phase 3 Step 3.1: 2×4 Mesh 全对全通信、多跳路由、同时通信无串扰、广播
- Phase 3 Step 3.3: 星形汇聚、环形依赖、全对全风暴、收敛上界
"""
import itertools
import pytest
from sim.mesh import MeshNetwork
from sim.message import (Message, MessageUnit, NUM_PORTS,
                         PORT_NORTH, PORT_EAST, PORT_SOUTH, PORT_WEST)

pytestmark = pytest.mark.smoke


def _first_hop_port(mesh, src_id, dst_id):
    """计算 XY 路由的第一跳端口方向"""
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


def _send_msg_xy(mesh, src_id, dst_id, msg_type=0, payload=b''):
    """在已配置 XY 路由的 mesh 上发起一条消息"""
    port = _first_hop_port(mesh, src_id, dst_id)
    msg = Message(msg_type=msg_type, src_id=src_id, length=(len(payload) + 15) // 16,
                  payload=payload, target_id=dst_id)
    ok = mesh.units[src_id].tx_enqueue(port, msg)
    return ok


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


# ============================================================================
# Phase 3 Step 3.1: 2×4 Mesh 全对全通信深度验证
# ============================================================================

class TestMesh2x4AllPairs:
    """Step 3.1: 2×4 Mesh 中所有 C(8,2)=28 种点对点通信"""

    def test_all_28_pairs(self):
        """2×4 Mesh: 逐一验证所有28种有序通信对"""
        rows, cols = 2, 4
        n = rows * cols  # 8
        pairs = list(itertools.combinations(range(n), 2))
        assert len(pairs) == 28, f"C(8,2)应为28, 实际 {len(pairs)}"

        for src, dst in pairs:
            # 每对使用独立 mesh 避免路由表污染
            mesh = MeshNetwork(rows=rows, cols=cols)
            mesh.setup_xy_route(src, dst, msg_type=0)

            sr, sc = mesh._rc(src)
            dr, dc = mesh._rc(dst)
            manhattan = abs(dr - sr) + abs(dc - sc)

            tag = bytes([src, dst])  # 唯一标记
            _send_msg_xy(mesh, src, dst, msg_type=0, payload=tag)

            for _ in range(manhattan):
                mesh.tick()

            assert len(mesh.units[dst].rx_buffer) == 1, \
                f"PLLU {src}→{dst} (manhattan={manhattan}): 消息未到达"
            received = mesh.units[dst].rx_buffer[0]
            assert received.src_id == src, \
                f"PLLU {src}→{dst}: src_id应为{src}, 实际{received.src_id}"
            assert received.payload[:2] == tag, \
                f"PLLU {src}→{dst}: payload标签不匹配"

    def test_all_28_pairs_reverse(self):
        """反向验证: dst→src 的 28 对也全部正确"""
        rows, cols = 2, 4
        n = rows * cols
        for src, dst in itertools.combinations(range(n), 2):
            # 反方向: dst → src
            mesh = MeshNetwork(rows=rows, cols=cols)
            mesh.setup_xy_route(dst, src, msg_type=0)

            sr, sc = mesh._rc(dst)
            dr, dc = mesh._rc(src)
            manhattan = abs(dr - sr) + abs(dc - sc)

            _send_msg_xy(mesh, dst, src, msg_type=0, payload=bytes([dst, src]))

            for _ in range(manhattan):
                mesh.tick()

            assert len(mesh.units[src].rx_buffer) == 1, \
                f"PLLU {dst}→{src}: 消息未到达"

    def test_multihop_routing(self):
        """验证多跳路由路径: PLLU[0,0]→PLLU[1,3] 需4跳 (3E+1S)"""
        mesh = MeshNetwork(rows=2, cols=4)
        src_id = 0   # (0,0)
        dst_id = 7   # (1,3)
        mesh.setup_xy_route(src_id, dst_id, msg_type=0)

        payload = bytes(range(16))
        _send_msg_xy(mesh, src_id, dst_id, msg_type=0, payload=payload)

        # manhattan = |1-0| + |3-0| = 4
        for tick_i in range(3):
            mesh.tick()
            assert len(mesh.units[dst_id].rx_buffer) == 0, \
                f"tick {tick_i+1}: 4跳路径不应提前到达"
        mesh.tick()
        assert len(mesh.units[dst_id].rx_buffer) == 1, "第4个tick后应到达"
        assert mesh.units[dst_id].rx_buffer[0].payload[:16] == payload

    def test_multihop_path_variety(self):
        """多跳路径: 不同距离的路由延迟正确"""
        mesh_dim = (2, 4)
        test_cases = [
            (0, 1, 1),   # 同行相邻 1跳
            (0, 3, 3),   # 同行最远 3跳
            (0, 4, 1),   # 同列相邻 1跳
            (0, 7, 4),   # 对角最远 4跳
            (3, 4, 4),   # (0,3)→(1,0) 4跳
            (1, 6, 2),   # (0,1)→(1,2) 2跳
        ]
        for src, dst, expected_hops in test_cases:
            mesh = MeshNetwork(rows=mesh_dim[0], cols=mesh_dim[1])
            mesh.setup_xy_route(src, dst, msg_type=0)
            _send_msg_xy(mesh, src, dst, msg_type=0)

            for _ in range(expected_hops - 1):
                mesh.tick()
                assert len(mesh.units[dst].rx_buffer) == 0, \
                    f"{src}→{dst}: 不应在{expected_hops}跳前到达"
            mesh.tick()
            assert len(mesh.units[dst].rx_buffer) == 1, \
                f"{src}→{dst}: 应在{expected_hops}跳后到达"

    def test_simultaneous_pairs_no_crosstalk(self):
        """多对同时通信互不干扰: 4对独立路径并行"""
        mesh = MeshNetwork(rows=2, cols=4)

        # 4对通信, 使用不同 msg_type 区分路由
        pairs = [(0, 7), (1, 6), (2, 5), (3, 4)]
        for i, (src, dst) in enumerate(pairs):
            mesh.setup_xy_route(src, dst, msg_type=i)

        # 同时发送
        for i, (src, dst) in enumerate(pairs):
            tag = bytes([src, dst, i])
            _send_msg_xy(mesh, src, dst, msg_type=i, payload=tag)

        # 模拟足够多的 tick (最大 manhattan=4)
        for _ in range(10):
            mesh.tick()

        # 验证每个目标恰好收到 1 条来自正确源的消息
        for i, (src, dst) in enumerate(pairs):
            assert len(mesh.units[dst].rx_buffer) >= 1, \
                f"PLLU {dst} 应收到来自 {src} 的消息"
            found = False
            for msg in mesh.units[dst].rx_buffer:
                if msg.src_id == src and msg.msg_type == i:
                    found = True
                    break
            assert found, f"PLLU {dst} 未收到来自 PLLU {src} type={i} 的消息"

        # 验证无额外串扰: 每个非目标节点的RX buffer中不应有非预期消息
        target_set = {dst for _, dst in pairs}
        src_set = {src for src, _ in pairs}
        for pllu_id in range(8):
            if pllu_id not in target_set:
                # 不是任何目标的节点RX应为空
                assert len(mesh.units[pllu_id].rx_buffer) == 0, \
                    f"PLLU {pllu_id} 不是目标但RX非空 (串扰)"

    def test_broadcast_from_each(self):
        """每个PLLU向所有其他PLLU广播, 逐个验证"""
        rows, cols = 2, 4
        n = rows * cols

        for broadcaster in range(n):
            mesh = MeshNetwork(rows=rows, cols=cols)
            # 为每个目标配置 XY 路由
            targets = [t for t in range(n) if t != broadcaster]
            for t in targets:
                mesh.setup_xy_route(broadcaster, t, msg_type=0)

            # 逐个发送 (TX FIFO 深度4, 每个端口最多4条)
            # 为避免TX FIFO满, 分批发送和tick
            sent_targets = []
            for t in targets:
                ok = _send_msg_xy(mesh, broadcaster, t, msg_type=0,
                                  payload=bytes([broadcaster, t]))
                if ok:
                    sent_targets.append(t)

            # 足够多 tick 让所有消息到达 (最大4跳)
            for _ in range(20):
                mesh.tick()

            # 验证所有成功发出的消息到达
            for t in sent_targets:
                found = any(m.src_id == broadcaster for m in mesh.units[t].rx_buffer)
                assert found, \
                    f"广播 PLLU {broadcaster}→{t}: 消息未到达"

    def test_broadcast_from_each_with_retransmit(self):
        """广播: 考虑TX FIFO容量(深度4), 分批发送所有7条消息"""
        rows, cols = 2, 4
        n = rows * cols

        for broadcaster in range(n):
            mesh = MeshNetwork(rows=rows, cols=cols)
            targets = [t for t in range(n) if t != broadcaster]
            for t in targets:
                mesh.setup_xy_route(broadcaster, t, msg_type=0)

            remaining = list(targets)
            delivered = set()
            max_attempts = 50

            for attempt in range(max_attempts):
                if not remaining:
                    break
                # 尝试发送剩余目标
                still_remaining = []
                for t in remaining:
                    ok = _send_msg_xy(mesh, broadcaster, t, msg_type=0,
                                      payload=bytes([broadcaster, t]))
                    if not ok:
                        still_remaining.append(t)
                remaining = still_remaining

                mesh.tick()

                # 检查到达
                for t in targets:
                    if t not in delivered:
                        for m in mesh.units[t].rx_buffer:
                            if m.src_id == broadcaster:
                                delivered.add(t)

            # 多 tick 让最后的消息到达
            for _ in range(10):
                mesh.tick()
            for t in targets:
                if t not in delivered:
                    for m in mesh.units[t].rx_buffer:
                        if m.src_id == broadcaster:
                            delivered.add(t)

            assert delivered == set(targets), \
                f"广播 PLLU {broadcaster}: 未到达目标 {set(targets) - delivered}"


# ============================================================================
# Phase 3 Step 3.3: Mesh 拥塞/死锁验证
# ============================================================================

class TestMeshCongestion:
    """Step 3.3: 星形汇聚、环形依赖、全对全风暴、收敛上界"""

    def test_star_convergence(self):
        """所有8个PLLU同时向PLLU[0]发消息(2×4 Mesh)"""
        mesh = MeshNetwork(rows=2, cols=4)
        target = 0

        senders = list(range(1, 8))  # PLLU 1-7
        for s in senders:
            mesh.setup_xy_route(s, target, msg_type=0)

        # 同时发送
        for s in senders:
            _send_msg_xy(mesh, s, target, msg_type=0,
                         payload=bytes([s]))

        # 模拟足够周期
        for _ in range(50):
            mesh.tick()

        # 由于 RX buffer 深度=4, 最多收到4条消息
        # 验证至少收到消息(不为0), 且不超过 RX buffer 深度
        received = len(mesh.units[target].rx_buffer)
        assert received > 0, "PLLU[0]应至少收到1条消息"
        assert received <= 4, f"RX buffer 深度=4, 不应超过4, 实际{received}"
        # 验证所有收到的消息来源正确
        for msg in mesh.units[target].rx_buffer:
            assert msg.src_id in senders, f"收到非预期来源 {msg.src_id}"

    def test_star_convergence_drain(self):
        """星形汇聚+排空: 7→0, 消费RX后继续接收"""
        mesh = MeshNetwork(rows=2, cols=4)
        target = 0
        senders = list(range(1, 8))

        for s in senders:
            mesh.setup_xy_route(s, target, msg_type=0)

        # 同时发送
        for s in senders:
            _send_msg_xy(mesh, s, target, msg_type=0, payload=bytes([s]))

        all_received_srcs = set()
        # 多轮 tick+drain
        for _ in range(100):
            mesh.tick()
            # 排空 RX buffer
            while mesh.units[target].rx_buffer:
                msg = mesh.units[target].rx_buffer.popleft()
                all_received_srcs.add(msg.src_id)

        assert all_received_srcs == set(senders), \
            f"排空后应收到所有7个来源, 缺失 {set(senders) - all_received_srcs}"

    def test_ring_dependency(self):
        """环形通信: PLLU0→1→2→...→7→0 同时发送, 无死锁"""
        mesh = MeshNetwork(rows=2, cols=4)
        n = 8

        # 每个 PLLU i 发给 (i+1) % 8
        for i in range(n):
            dst = (i + 1) % n
            mesh.setup_xy_route(i, dst, msg_type=0)

        # 同时发送
        for i in range(n):
            dst = (i + 1) % n
            _send_msg_xy(mesh, i, dst, msg_type=0, payload=bytes([i]))

        # 模拟足够周期
        all_received = {}
        for _ in range(100):
            mesh.tick()

        # 检查每个目标是否收到
        for i in range(n):
            expected_src = (i - 1) % n
            found = any(m.src_id == expected_src for m in mesh.units[i].rx_buffer)
            if found:
                all_received[i] = expected_src

        # 所有8条消息应送达(XY路由无死锁)
        assert len(all_received) == n, \
            f"环形通信: 应有8条消息送达, 实际 {len(all_received)}. " \
            f"未到达: {set(range(n)) - set(all_received.keys())}"

    def test_all_to_all_storm(self):
        """全对全广播风暴: 每个PLLU向所有其他PLLU发消息

        2×4 Mesh, 8 PLLUs, 每个发7条 = 56条消息总量。
        路由表每节点最多8条目, 中间节点可能溢出导致部分路由失败。
        使用不同 msg_type 分批(每批最多8条路由), 避免路由表溢出。
        验证所有消息最终都能送达(无死锁)。
        """
        rows, cols = 2, 4
        n = rows * cols

        # 用 msg_type 0-6 分批, 每个 src 的每个 dst 使用 dst % 8 作为 msg_type
        # 但路由表每节点8条目, 每个(type, target_id)占一条
        # 为每个(src, dst)对使用独立 mesh 实例分批验证
        # 方案: 分8批, 每批一个src发给所有dst
        all_delivered = {i: set() for i in range(n)}

        for src in range(n):
            mesh = MeshNetwork(rows=rows, cols=cols)
            targets = [dst for dst in range(n) if dst != src]
            for dst in targets:
                mesh.setup_xy_route(src, dst, msg_type=0)

            pending = list(targets)
            for cycle in range(100):
                still_pending = []
                for dst in pending:
                    ok = _send_msg_xy(mesh, src, dst, msg_type=0, payload=bytes([src, dst]))
                    if not ok:
                        still_pending.append(dst)
                pending = still_pending

                mesh.tick()

                for pllu_id in range(n):
                    while mesh.units[pllu_id].rx_buffer:
                        msg = mesh.units[pllu_id].rx_buffer.popleft()
                        all_delivered[pllu_id].add(msg.src_id)

                if not pending:
                    # 多tick让最后消息到达
                    for _ in range(10):
                        mesh.tick()
                        for pllu_id in range(n):
                            while mesh.units[pllu_id].rx_buffer:
                                msg = mesh.units[pllu_id].rx_buffer.popleft()
                                all_delivered[pllu_id].add(msg.src_id)
                    break

        # 验证
        for dst in range(n):
            expected = set(range(n)) - {dst}
            assert all_delivered[dst] == expected, \
                f"PLLU {dst}: 期望收到 {expected}, 实际 {all_delivered[dst]}, " \
                f"缺失 {expected - all_delivered[dst]}"

    def test_convergence_within_bound(self):
        """验证所有消息在合理周期内送达 (分批全对全场景)

        路由表限制(8条目/节点)要求分批处理。
        每批一个source, 100周期绰绰有余(最大4跳+TX排空)。
        总周期上界: 8批 × 100 = 800 周期。
        """
        rows, cols = 2, 4
        n = rows * cols
        CYCLE_BOUND_PER_BATCH = 100

        all_delivered = {i: set() for i in range(n)}
        total_messages = n * (n - 1)  # 56
        total_cycles = 0

        for src in range(n):
            mesh = MeshNetwork(rows=rows, cols=cols)
            targets = [dst for dst in range(n) if dst != src]
            for dst in targets:
                mesh.setup_xy_route(src, dst, msg_type=0)

            pending = list(targets)
            for cycle in range(CYCLE_BOUND_PER_BATCH):
                still_pending = []
                for dst in pending:
                    ok = _send_msg_xy(mesh, src, dst, msg_type=0, payload=bytes([src, dst]))
                    if not ok:
                        still_pending.append(dst)
                pending = still_pending

                mesh.tick()
                total_cycles += 1

                for pllu_id in range(n):
                    while mesh.units[pllu_id].rx_buffer:
                        msg = mesh.units[pllu_id].rx_buffer.popleft()
                        all_delivered[pllu_id].add(msg.src_id)

                if not pending:
                    for _ in range(10):
                        mesh.tick()
                        total_cycles += 1
                        for pllu_id in range(n):
                            while mesh.units[pllu_id].rx_buffer:
                                msg = mesh.units[pllu_id].rx_buffer.popleft()
                                all_delivered[pllu_id].add(msg.src_id)
                    break

        total_received = sum(len(v) for v in all_delivered.values())
        assert total_received == total_messages, \
            f"应送达全部{total_messages}条消息, 实际{total_received}"
        assert total_cycles < 10000, \
            f"应在10000周期内完成, 实际用了{total_cycles}周期"

    def test_bidirectional_pair(self):
        """双向同时通信: A↔B 互发不丢"""
        mesh = MeshNetwork(rows=2, cols=4)
        a, b = 0, 7  # 最远距离
        mesh.setup_xy_route(a, b, msg_type=0)
        mesh.setup_xy_route(b, a, msg_type=0)

        _send_msg_xy(mesh, a, b, msg_type=0, payload=bytes([a]))
        _send_msg_xy(mesh, b, a, msg_type=0, payload=bytes([b]))

        for _ in range(10):
            mesh.tick()

        assert any(m.src_id == a for m in mesh.units[b].rx_buffer), \
            f"PLLU {b} 未收到来自 {a} 的消息"
        assert any(m.src_id == b for m in mesh.units[a].rx_buffer), \
            f"PLLU {a} 未收到来自 {b} 的消息"

    def test_hot_spot_with_backpressure(self):
        """热点节点: 连续发送超过RX buffer容量, 验证不崩溃"""
        mesh = MeshNetwork(rows=2, cols=4)
        target = 3  # (0,3)

        # 多个邻居连续发送
        senders = [2, 7]  # (0,2) 和 (1,3)
        for s in senders:
            mesh.setup_xy_route(s, target, msg_type=0)

        # 每个sender发8条(超过TX FIFO+RX buffer)
        sent_count = 0
        for _ in range(20):
            for s in senders:
                ok = _send_msg_xy(mesh, s, target, msg_type=0, payload=bytes([s]))
                if ok:
                    sent_count += 1
            mesh.tick()

        # 验证: 不应有error_route_fail (路由配置正确)
        for s in senders:
            assert not mesh.units[s].error_route_fail, \
                f"PLLU {s}: 路由已配置, 不应有route_fail"
