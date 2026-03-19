# Step 8: 消息接口 + Barrier 同步 实现计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 实现 PLLU 间消息传递（4 端口 Mesh 逐跳路由）和 Barrier 同步（树形归约），使 64 个 PLLU 能通过消息通信和全局/分组同步协作。

**Architecture:** 分层设计 — Message(数据结构) → MessageUnit(单 PLLU 消息控制器) → MeshNetwork(参数化 N×M 网格逐跳路由) → BarrierUnit(树形归约同步)。通过修改 Sequencer 的 stall/resume 机制实现 WAIT_MSG/BARRIER 挂起。PLLUNode 作为测试集成容器组装各模块。

**Tech Stack:** Python 3.10+, numpy, pytest, dataclasses

**Spec:** `docs/superpowers/specs/2026-03-19-step8-message-barrier-design.md`

---

## Chunk 1: 消息数据结构 + MessageUnit + 单元测试

### Task 1: Message 数据结构 + MessageUnit 核心

**Files:**
- Create: `sim/message.py`
- Test: `sim/test/test_message.py`

- [ ] **Step 1: 写 Message 和路由表的失败测试**

在 `sim/test/test_message.py` 中：

```python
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
```

- [ ] **Step 2: 运行测试确认失败**

Run: `pytest sim/test/test_message.py -v`
Expected: FAIL (ModuleNotFoundError: No module named 'sim.message')

- [ ] **Step 3: 实现 sim/message.py**

```python
"""PLLU-T1 消息接口仿真: Message + RouteEntry + MessageUnit

hardware_spec.md §4.5:
- 4端口邻居直连(N/E/S/W), 每端口TX FIFO深度4
- 共享RX缓冲深度4
- 8条目路由表: match_type[2:0] + match_id[5:0] + output_port[2:0] + enable
- 消息头16-bit: type[2:0] + src_id[5:0] + length[3:0] + reserved[3:0]
- 每flit 144-bit(16B header + 128-bit payload), 完整消息1-16 flit, 最大256B
"""
from dataclasses import dataclass, field
from collections import deque


@dataclass
class Message:
    """消息数据结构"""
    msg_type: int     # [2:0] 0-7
    src_id: int       # [5:0] 发送者PLLU ID
    length: int       # payload长度(16B单位, 0-15)
    payload: bytes    # 原始payload数据
    target_id: int = 0  # 目标PLLU ID(路由用, 不在硬件header中)

    def effective_payload(self) -> bytes:
        """返回有效payload(截断到length*16)"""
        max_len = self.length * 16
        return self.payload[:max_len]


@dataclass
class RouteEntry:
    """路由表条目

    match_id用于匹配消息的目标PLLU ID(发送时)或转发目标(中间节点)。
    路由语义: "当消息要去match_id时, 从output_port发出"。
    """
    match_type: int = 0      # [2:0] 匹配消息类型
    match_id: int = 0        # [5:0] 匹配目标PLLU ID
    output_port: int = 0     # [2:0] 输出端口(0=N,1=E,2=S,3=W)
    enable: bool = False

    @classmethod
    def from_config(cls, config: int) -> 'RouteEntry':
        """从CONFIG_MSG的寄存器值解析"""
        return cls(
            match_type=config & 0x7,
            match_id=(config >> 3) & 0x3F,
            output_port=(config >> 9) & 0x7,
            enable=bool((config >> 12) & 1),
        )

    def matches(self, msg_type: int, target_id: int) -> bool:
        """检查消息是否匹配此条目"""
        if not self.enable:
            return False
        return self.match_type == msg_type and self.match_id == target_id


# 端口方向常量
PORT_NORTH = 0
PORT_EAST = 1
PORT_SOUTH = 2
PORT_WEST = 3
NUM_PORTS = 4
TX_FIFO_DEPTH = 4
RX_BUFFER_DEPTH = 4


class MessageUnit:
    """单PLLU消息控制器

    管理4个发送FIFO + 1个共享接收缓冲 + 8条目路由表
    """

    def __init__(self, pllu_id: int):
        self.pllu_id = pllu_id
        self.tx_fifos: list[deque] = [deque(maxlen=TX_FIFO_DEPTH) for _ in range(NUM_PORTS)]
        self.rx_buffer: deque = deque(maxlen=RX_BUFFER_DEPTH)
        self.route_table: list[RouteEntry] = [RouteEntry() for _ in range(8)]
        self.error_route_fail = False
        self.ctr_stall_msg = 0

    def config_route(self, entry: int, config: int):
        """CONFIG_MSG: 配置路由表条目"""
        if 0 <= entry < 8:
            self.route_table[entry] = RouteEntry.from_config(config)

    def _find_route(self, msg_type: int, target_id: int) -> int | None:
        """查路由表, 返回output_port或None"""
        for entry in self.route_table:
            if entry.matches(msg_type, target_id):
                return entry.output_port
        return None

    def tx_enqueue(self, port: int, msg: Message) -> bool:
        """向指定端口TX FIFO入队, 满时返回False"""
        if len(self.tx_fifos[port]) >= TX_FIFO_DEPTH:
            return False
        self.tx_fifos[port].append(msg)
        return True

    def tx_dequeue(self, port: int) -> Message | None:
        """从指定端口TX FIFO出队"""
        if self.tx_fifos[port]:
            return self.tx_fifos[port].popleft()
        return None

    def rx_enqueue(self, msg: Message):
        """接收消息入共享RX缓冲(满时丢弃)"""
        if len(self.rx_buffer) < RX_BUFFER_DEPTH:
            self.rx_buffer.append(msg)

    def check_wait(self, msg_type: int) -> Message | None:
        """检查RX缓冲中是否有匹配类型的消息, 有则出队返回"""
        for i, msg in enumerate(self.rx_buffer):
            if msg.msg_type == msg_type:
                del self.rx_buffer[i]
                return msg
        return None

    def send(self, payload_addr: int, length: int, target_id: int,
             msg_type: int, l1_sram) -> bool:
        """SEND_MSG: 从L1读数据, 查路由表, 入队TX

        Returns: True成功, False表示TX FIFO满
        """
        # 查路由表 — 用目标ID和消息类型匹配
        port = self._find_route(msg_type, target_id)
        if port is None:
            self.error_route_fail = True
            return True  # 不阻塞, 但标记错误

        # 从L1读取payload
        payload = bytes(l1_sram.read_block(payload_addr, length))

        msg = Message(
            msg_type=msg_type,
            src_id=self.pllu_id,
            length=(length + 15) // 16,  # 向上取整到16B单位
            payload=payload,
            target_id=target_id,
        )

        return self.tx_enqueue(port, msg)
```

- [ ] **Step 4: 运行测试确认通过**

Run: `pytest sim/test/test_message.py -v`
Expected: ALL PASS

- [ ] **Step 5: 提交**

```bash
git add sim/message.py sim/test/test_message.py
git commit -m "feat(message): Message + RouteEntry + MessageUnit 核心实现"
```

---

## Chunk 2: MeshNetwork + Mesh 单元/集成测试

### Task 2: MeshNetwork 逐跳路由

**Files:**
- Create: `sim/mesh.py`
- Test: `sim/test/test_mesh.py`

- [ ] **Step 1: 写 MeshNetwork 失败测试**

在 `sim/test/test_mesh.py` 中：

```python
"""Mesh网络测试: 参数化逐跳路由"""
import pytest
from sim.mesh import MeshNetwork
from sim.message import Message, MessageUnit


class TestMeshTopology:
    """Mesh 拓扑测试"""

    def test_create_2x2(self):
        """2×2 Mesh 创建"""
        mesh = MeshNetwork(rows=2, cols=2)
        assert len(mesh.units) == 4

    def test_create_8x8(self):
        """8×8 Mesh 创建"""
        mesh = MeshNetwork(rows=8, cols=8)
        assert len(mesh.units) == 64

    def test_pllu_id_mapping(self):
        """PLLU ID = row * cols + col"""
        mesh = MeshNetwork(rows=2, cols=3)
        assert mesh.units[0].pllu_id == 0
        assert mesh.units[5].pllu_id == 5

    def test_neighbor_connections_center(self):
        """中心节点4个邻居"""
        mesh = MeshNetwork(rows=3, cols=3)
        # (1,1) = ID 4, 邻居: N=1, E=5, S=7, W=3
        neighbors = mesh.get_neighbors(4)
        assert neighbors[0] == 1   # North
        assert neighbors[1] == 5   # East
        assert neighbors[2] == 7   # South
        assert neighbors[3] == 3   # West

    def test_neighbor_connections_corner(self):
        """角落节点2个邻居, 其余为None"""
        mesh = MeshNetwork(rows=2, cols=2)
        # (0,0) = ID 0: N=None, E=1, S=2, W=None
        neighbors = mesh.get_neighbors(0)
        assert neighbors[0] is None  # North
        assert neighbors[1] == 1     # East
        assert neighbors[2] == 2     # South
        assert neighbors[3] is None  # West


class TestMeshDirectSend:
    """直连消息发送测试(2×2 Mesh)"""

    def test_direct_send_east(self):
        """直连发送: (0,0)→(0,1) via port East"""
        mesh = MeshNetwork(rows=2, cols=2)
        unit0 = mesh.units[0]  # (0,0)
        msg = Message(msg_type=1, src_id=0, length=1,
                      payload=bytes(16), target_id=1)
        unit0.tx_enqueue(1, msg)  # port East
        mesh.tick()
        assert len(mesh.units[1].rx_buffer) == 1
        assert mesh.units[1].rx_buffer[0].src_id == 0

    def test_direct_send_south(self):
        """直连发送: (0,0)→(1,0) via port South"""
        mesh = MeshNetwork(rows=2, cols=2)
        unit0 = mesh.units[0]
        msg = Message(msg_type=1, src_id=0, length=1,
                      payload=bytes(16), target_id=2)
        unit0.tx_enqueue(2, msg)  # port South
        mesh.tick()
        assert len(mesh.units[2].rx_buffer) == 1


class TestMeshMultiHop:
    """多跳路由测试(2×2 Mesh)"""

    def test_two_hop_routing(self):
        """2跳路由: (0,0)→(1,1) 经过 (0,1)"""
        mesh = MeshNetwork(rows=2, cols=2)
        # (0,0) 配置: target=3, type=1的消息走East到(0,1)
        config0 = (1 << 12) | (1 << 9) | (3 << 3) | 1  # enable, port=E, match_id=3, type=1
        mesh.units[0].config_route(0, config0)
        # (0,1) 配置: target=3, type=1的消息走South到(1,1)
        config1 = (1 << 12) | (2 << 9) | (3 << 3) | 1  # enable, port=S, match_id=3, type=1
        mesh.units[1].config_route(0, config1)

        # (0,0) 发送消息
        msg = Message(msg_type=1, src_id=0, length=1,
                      payload=bytes(16), target_id=3)
        mesh.units[0].tx_enqueue(1, msg)  # port East

        # tick 1: 消息到达(0,1), target_id != 1, 中间节点转发
        mesh.tick()
        # (0,1) 收到消息, 需要转发(target_id=3 != pllu_id=1)
        # 转发在下一个tick的forward阶段处理
        assert len(mesh.units[1].rx_buffer) == 0  # 不是最终目的地, 不入RX

        # tick 2: 消息到达(1,1)
        mesh.tick()
        assert len(mesh.units[3].rx_buffer) == 1
        assert mesh.units[3].rx_buffer[0].src_id == 0

    def test_multihop_delay_equals_manhattan(self):
        """多跳延迟 = Manhattan distance"""
        mesh = MeshNetwork(rows=4, cols=4)
        # 配置从(0,0)到(2,3)的路由: 先走East 3跳, 再走South 2跳
        # 需要在每个中间节点配置路由表
        # (0,0)→E→(0,1)→E→(0,2)→E→(0,3)→S→(1,3)→S→(2,3)
        # 简化: 用辅助方法配置XY路由
        mesh.setup_xy_route(src_id=0, dst_id=11, msg_type=1)

        msg = Message(msg_type=1, src_id=0, length=0, payload=b'', target_id=11)
        mesh.units[0].tx_enqueue(1, msg)  # East

        # 需要5 ticks (Manhattan distance = |2-0| + |3-0| = 5)
        for _ in range(4):
            mesh.tick()
            assert len(mesh.units[11].rx_buffer) == 0
        mesh.tick()
        assert len(mesh.units[11].rx_buffer) == 1


class TestMesh8x8:
    """8×8 完整规模测试"""

    def test_diagonal_delay(self):
        """对角线延迟验证: (0,0)→(7,7) = 14 hops"""
        mesh = MeshNetwork(rows=8, cols=8)
        mesh.setup_xy_route(src_id=0, dst_id=63, msg_type=1)
        msg = Message(msg_type=1, src_id=0, length=0, payload=b'', target_id=63)
        mesh.units[0].tx_enqueue(1, msg)

        for _ in range(13):
            mesh.tick()
            assert len(mesh.units[63].rx_buffer) == 0
        mesh.tick()  # 第14个tick
        assert len(mesh.units[63].rx_buffer) == 1
```

- [ ] **Step 2: 运行测试确认失败**

Run: `pytest sim/test/test_mesh.py -v`
Expected: FAIL (ModuleNotFoundError: No module named 'sim.mesh')

- [ ] **Step 3: 实现 sim/mesh.py**

```python
"""PLLU-T1 Mesh网络仿真: 参数化N×M逐跳路由

hardware_spec.md §4.5:
- 8×8 Mesh, 非环绕(非torus)
- 端口: 0=North, 1=East, 2=South, 3=West
- 1周期/hop延迟
- 中间节点收到非自身目标的消息, 查本地路由表转发
"""
from sim.message import (Message, MessageUnit, NUM_PORTS,
                         PORT_NORTH, PORT_EAST, PORT_SOUTH, PORT_WEST)


# 端口的反方向映射
OPPOSITE_PORT = {
    PORT_NORTH: PORT_SOUTH,
    PORT_EAST: PORT_WEST,
    PORT_SOUTH: PORT_NORTH,
    PORT_WEST: PORT_EAST,
}


class MeshNetwork:
    """参数化Mesh网络"""

    def __init__(self, rows: int = 8, cols: int = 8):
        self.rows = rows
        self.cols = cols
        self.units = [MessageUnit(pllu_id=i) for i in range(rows * cols)]
        # 中转缓冲: 中间节点转发的消息暂存, 避免同周期读写冲突
        self._forward_queue: list[tuple[int, int, Message]] = []  # (node_id, port, msg)

    def _rc(self, pllu_id: int) -> tuple[int, int]:
        """PLLU ID → (row, col)"""
        return pllu_id // self.cols, pllu_id % self.cols

    def _id(self, row: int, col: int) -> int:
        """(row, col) → PLLU ID"""
        return row * self.cols + col

    def get_neighbors(self, pllu_id: int) -> list[int | None]:
        """返回4个方向的邻居ID, 无邻居为None"""
        r, c = self._rc(pllu_id)
        neighbors = [None] * NUM_PORTS
        if r > 0:
            neighbors[PORT_NORTH] = self._id(r - 1, c)
        if c < self.cols - 1:
            neighbors[PORT_EAST] = self._id(r, c + 1)
        if r < self.rows - 1:
            neighbors[PORT_SOUTH] = self._id(r + 1, c)
        if c > 0:
            neighbors[PORT_WEST] = self._id(r, c - 1)
        return neighbors

    def tick(self):
        """一个时钟周期: 转发TX→邻居RX, 处理中间节点转发"""
        # Phase 1: 处理上一周期的转发队列
        pending_forwards = self._forward_queue
        self._forward_queue = []
        for node_id, port, msg in pending_forwards:
            self.units[node_id].tx_enqueue(port, msg)

        # Phase 2: 每个节点每个端口TX出队, 投递到邻居
        deliveries = []  # (dst_node_id, msg, from_port)
        for pllu_id, unit in enumerate(self.units):
            neighbors = self.get_neighbors(pllu_id)
            for port in range(NUM_PORTS):
                msg = unit.tx_dequeue(port)
                if msg is None:
                    continue
                neighbor_id = neighbors[port]
                if neighbor_id is None:
                    continue  # 边界, 消息丢失
                deliveries.append((neighbor_id, msg, OPPOSITE_PORT[port]))

        # Phase 3: 投递 — 区分最终目的地和中间转发
        for dst_id, msg, from_port in deliveries:
            if msg.target_id == dst_id:
                # 到达目的地, 入RX缓冲
                self.units[dst_id].rx_enqueue(msg)
            else:
                # 中间节点, 查路由表转发(下一周期)
                fwd_port = self.units[dst_id]._find_route(msg.msg_type, msg.target_id)
                if fwd_port is not None:
                    self._forward_queue.append((dst_id, fwd_port, msg))
                else:
                    self.units[dst_id].error_route_fail = True

    def setup_xy_route(self, src_id: int, dst_id: int, msg_type: int):
        """辅助: 为src→dst配置XY路由(先X后Y)

        在所有中间节点配置路由表条目, 使消息沿X方向再沿Y方向传递。
        这是测试辅助方法, 真实硬件由软件配置路由表。
        """
        sr, sc = self._rc(src_id)
        dr, dc = self._rc(dst_id)

        # 计算路径上的所有节点
        path = []
        r, c = sr, sc
        # 先水平(East/West)
        while c != dc:
            path.append((r, c))
            c += 1 if dc > c else -1
        # 再垂直(South/North)
        while r != dr:
            path.append((r, c))
            r += 1 if dr > r else -1

        # 为路径上每个节点配置路由表
        for i, (pr, pc) in enumerate(path):
            node_id = self._id(pr, pc)
            nr, nc = path[i + 1] if i + 1 < len(path) else (dr, dc)
            # 确定输出端口
            if nc > pc:
                out_port = PORT_EAST
            elif nc < pc:
                out_port = PORT_WEST
            elif nr > pr:
                out_port = PORT_SOUTH
            else:
                out_port = PORT_NORTH

            # 找一个空闲路由表条目
            for entry_idx in range(8):
                if not self.units[node_id].route_table[entry_idx].enable:
                    config = (1 << 12) | (out_port << 9) | (dst_id << 3) | msg_type
                    self.units[node_id].config_route(entry_idx, config)
                    break
```

- [ ] **Step 4: 运行测试确认通过**

Run: `pytest sim/test/test_mesh.py -v`
Expected: ALL PASS

- [ ] **Step 5: 提交**

```bash
git add sim/mesh.py sim/test/test_mesh.py
git commit -m "feat(mesh): MeshNetwork 参数化逐跳路由"
```

---

## Chunk 3: BarrierUnit + 测试

### Task 3: BarrierUnit 树形归约

**Files:**
- Create: `sim/barrier.py`
- Test: `sim/test/test_barrier.py`

- [ ] **Step 1: 写 BarrierUnit 失败测试**

在 `sim/test/test_barrier.py` 中：

```python
"""Barrier同步单元测试"""
import pytest
from sim.barrier import BarrierUnit


class TestBarrierBasic:
    """基本同步测试"""

    def test_create(self):
        """创建 BarrierUnit"""
        bu = BarrierUnit(num_pllus=4)
        assert bu.num_pllus == 4
        assert not bu.is_waiting(0)

    def test_arrive_single(self):
        """单个PLLU到达"""
        bu = BarrierUnit(num_pllus=4)
        bu.arrive(0, imm=0)
        assert bu.is_waiting(0)
        assert not bu.is_released()

    def test_all_arrive_triggers_countdown(self):
        """所有PLLU到达后触发6周期倒计时"""
        bu = BarrierUnit(num_pllus=4)
        for i in range(4):
            bu.arrive(i, imm=0)
        # 所有到达, 开始6周期倒计时
        assert bu.release_countdown == 6
        assert not bu.is_released()

    def test_release_after_6_ticks(self):
        """6个tick后释放"""
        bu = BarrierUnit(num_pllus=4)
        for i in range(4):
            bu.arrive(i, imm=0)
        for _ in range(5):
            bu.tick()
            assert not bu.is_released()
        bu.tick()  # 第6个tick
        assert bu.is_released()
        # 释放后所有PLLU不再等待
        for i in range(4):
            assert not bu.is_waiting(i)

    def test_stall_counter(self):
        """等待周期计数"""
        bu = BarrierUnit(num_pllus=2)
        bu.arrive(0, imm=0)
        # PLLU 0 等待中, tick 3次
        for _ in range(3):
            bu.tick()
        assert bu.get_stall_count(0) == 3


class TestBarrierGroup:
    """分组 Barrier 测试"""

    def test_group_barrier_mask(self):
        """分组: 仅掩码中的PLLU参与"""
        bu = BarrierUnit(num_pllus=8)
        bu.set_barrier_mask(0b00001111)  # 只有PLLU 0-3参与
        for i in range(4):
            bu.arrive(i, imm=1)  # imm>0 分组
        assert bu.release_countdown == 6

    def test_group_non_participant_ignored(self):
        """非参与者不影响barrier"""
        bu = BarrierUnit(num_pllus=8)
        bu.set_barrier_mask(0b00000011)  # 只有PLLU 0-1参与
        bu.arrive(0, imm=1)
        bu.arrive(1, imm=1)
        assert bu.release_countdown == 6  # 只需0和1


class TestBarrierTimeout:
    """超时测试"""

    def test_timeout_triggers_error(self):
        """超时后设置错误标志并释放"""
        bu = BarrierUnit(num_pllus=4, timeout_threshold=100)
        bu.arrive(0, imm=0)
        bu.arrive(1, imm=0)
        # 只有2个到达, tick到超时
        for _ in range(100):
            bu.tick()
        assert bu.error_barrier_timeout is True
        assert bu.is_released()

    def test_no_timeout_before_threshold(self):
        """超时前不触发"""
        bu = BarrierUnit(num_pllus=4, timeout_threshold=100)
        bu.arrive(0, imm=0)
        for _ in range(99):
            bu.tick()
        assert bu.error_barrier_timeout is False


class TestBarrier64:
    """64 PLLU 完整规模测试"""

    def test_64_global_barrier(self):
        """64个PLLU全局barrier"""
        bu = BarrierUnit(num_pllus=64)
        for i in range(64):
            bu.arrive(i, imm=0)
        assert bu.release_countdown == 6
        for _ in range(6):
            bu.tick()
        assert bu.is_released()

    def test_64_group_barrier(self):
        """64个PLLU分组barrier: 只有前16个参与"""
        bu = BarrierUnit(num_pllus=64)
        bu.set_barrier_mask((1 << 16) - 1)  # PLLU 0-15
        for i in range(16):
            bu.arrive(i, imm=1)
        assert bu.release_countdown == 6
        for _ in range(6):
            bu.tick()
        assert bu.is_released()
```

- [ ] **Step 2: 运行测试确认失败**

Run: `pytest sim/test/test_barrier.py -v`
Expected: FAIL (ModuleNotFoundError)

- [ ] **Step 3: 实现 sim/barrier.py**

```python
"""PLLU-T1 Barrier同步仿真: 树形归约

hardware_spec.md §4.7:
- 硬件树形归约, 6周期延迟
- 全局(imm=0): 使用barrier_mask寄存器(默认全部PLLU参与)
- 分组(imm>0): 使用barrier_mask中置位的PLLU
- 超时: 100K周期(200μs @500MHz)
- error_status[3] = barrier_timeout
"""


class BarrierUnit:
    """Barrier同步单元"""

    RELEASE_LATENCY = 6  # 树形归约延迟(周期)

    def __init__(self, num_pllus: int = 64, timeout_threshold: int = 100_000):
        self.num_pllus = num_pllus
        self.timeout_threshold = timeout_threshold
        self.barrier_mask = (1 << num_pllus) - 1  # 默认全部参与
        self.arrived: set[int] = set()
        self.release_countdown = 0
        self.cycle_count = 0
        self._released = False
        self._active = False  # barrier是否激活(有人到达)
        self.error_barrier_timeout = False
        self._stall_counts: dict[int, int] = {}  # pllu_id → 等待周期数

    def set_barrier_mask(self, mask: int):
        """RISC-V MMIO配置barrier参与掩码"""
        self.barrier_mask = mask

    def arrive(self, pllu_id: int, imm: int):
        """PLLU到达barrier"""
        self.arrived.add(pllu_id)
        self._stall_counts.setdefault(pllu_id, 0)
        if not self._active:
            self._active = True
            self.cycle_count = 0

        # 检查是否所有参与者都已到达
        participants = self._get_participants()
        if participants.issubset(self.arrived):
            self.release_countdown = self.RELEASE_LATENCY

    def _get_participants(self) -> set[int]:
        """获取需要参与的PLLU集合"""
        return {i for i in range(self.num_pllus) if self.barrier_mask & (1 << i)}

    def is_waiting(self, pllu_id: int) -> bool:
        """PLLU是否在等待barrier"""
        return pllu_id in self.arrived and not self._released

    def is_released(self) -> bool:
        """barrier是否已释放"""
        return self._released

    def get_stall_count(self, pllu_id: int) -> int:
        """获取某PLLU的等待周期数"""
        return self._stall_counts.get(pllu_id, 0)

    def tick(self):
        """推进一个周期"""
        if not self._active or self._released:
            return

        # 更新等待计数
        for pllu_id in self.arrived:
            if not self._released:
                self._stall_counts[pllu_id] = self._stall_counts.get(pllu_id, 0) + 1

        # 归约倒计时
        if self.release_countdown > 0:
            self.release_countdown -= 1
            if self.release_countdown == 0:
                self._release()
            return

        # 超时检测
        self.cycle_count += 1
        if self.cycle_count >= self.timeout_threshold:
            self.error_barrier_timeout = True
            self._release()

    def _release(self):
        """释放所有等待的PLLU"""
        self._released = True

    def reset(self):
        """重置barrier状态(用于下一轮)"""
        self.arrived.clear()
        self.release_countdown = 0
        self.cycle_count = 0
        self._released = False
        self._active = False
        self.error_barrier_timeout = False
        self._stall_counts.clear()
```

- [ ] **Step 4: 运行测试确认通过**

Run: `pytest sim/test/test_barrier.py -v`
Expected: ALL PASS

- [ ] **Step 5: 提交**

```bash
git add sim/barrier.py sim/test/test_barrier.py
git commit -m "feat(barrier): BarrierUnit 树形归约同步"
```

---

## Chunk 4: Sequencer 挂起逻辑 + PLLUNode + 集成测试

### Task 4: Sequencer stall/resume 机制

**Files:**
- Modify: `sim/sequencer.py:47-95` (init + step + SEND_MSG/WAIT_MSG/BARRIER 处理)
- Test: `sim/test/test_sequencer.py` (追加测试)

- [ ] **Step 1: 写 Sequencer stall 失败测试**

在 `sim/test/test_sequencer.py` 末尾追加:

```python
# === Stall/Resume 测试 ===

class TestSequencerStall:
    """Sequencer 挂起/恢复测试"""

    def test_stall_blocks_execution(self):
        """stalled时step()不推进PC"""
        seq = Sequencer()
        seq.load_program([encode(Instruction(Opcode.NOP))] * 5)
        seq.step()  # PC=1
        seq.stalled = True
        seq.stall_reason = "wait_msg"
        seq.step()  # should not advance
        assert seq.pc == 1

    def test_resume_clears_stall(self):
        """resume()清除stall状态"""
        seq = Sequencer()
        seq.stalled = True
        seq.stall_reason = "barrier"
        seq.resume()
        assert seq.stalled is False
        assert seq.stall_reason is None

    def test_wait_msg_stalls(self):
        """WAIT_MSG指令导致stall"""
        wait_msg_called = []
        seq = Sequencer(callbacks={
            "wait_msg": lambda msg_type: wait_msg_called.append(msg_type)
        })
        seq.load_program([encode(Instruction(Opcode.WAIT_MSG, imm=3))])
        seq.step()
        assert seq.stalled is True
        assert seq.stall_reason == "wait_msg"
        assert wait_msg_called == [3]

    def test_barrier_stalls(self):
        """BARRIER指令导致stall"""
        barrier_called = []
        seq = Sequencer(callbacks={
            "barrier": lambda imm: barrier_called.append(imm)
        })
        seq.load_program([encode(Instruction(Opcode.BARRIER, imm=0))])
        seq.step()
        assert seq.stalled is True
        assert seq.stall_reason == "barrier"

    def test_send_msg_stall_on_full(self):
        """SEND_MSG回调返回False时stall"""
        seq = Sequencer(callbacks={
            "send_msg": lambda addr, length, target, msg_type: False
        })
        seq.load_program([encode(Instruction(Opcode.SEND_MSG, src1=1, src2=2, imm=5))])
        seq.regs[1] = 10  # addr
        seq.regs[2] = 1   # length
        seq.step()
        assert seq.stalled is True
        assert seq.stall_reason == "send_busy"
        assert seq.pc == 0  # PC回退到SEND_MSG指令

    def test_send_msg_no_stall_on_success(self):
        """SEND_MSG回调返回True时不stall"""
        seq = Sequencer(callbacks={
            "send_msg": lambda addr, length, target, msg_type: True
        })
        seq.load_program([encode(Instruction(Opcode.SEND_MSG, src1=1, src2=2, imm=5))])
        seq.regs[1] = 10
        seq.regs[2] = 1
        seq.step()
        assert seq.stalled is False
```

需要在文件顶部确保导入了 `encode` 和 `Instruction`（已有）。

- [ ] **Step 2: 运行测试确认失败**

Run: `pytest sim/test/test_sequencer.py::TestSequencerStall -v`
Expected: FAIL (AttributeError: 'Sequencer' object has no attribute 'stalled')

- [ ] **Step 3: 修改 sim/sequencer.py 添加 stall/resume**

在 `__init__` 中新增:
```python
self.stalled = False
self.stall_reason = None  # "wait_msg" | "barrier" | "send_busy"
```

修改 `step()`:
```python
def step(self) -> bool:
    if self.halted or self.pc >= self.IRAM_SIZE:
        return False
    if self.stalled:
        self.cycle_count += 1
        return True  # 还在运行, 但不执行

    word = int(self.iram[self.pc])
    inst = decode(word)
    self.pc += 1
    self.cycle_count += 1
    self._execute(inst)
    return not self.halted
```

新增 `resume()`:
```python
def resume(self):
    """外部唤醒: 清除stall状态"""
    self.stalled = False
    self.stall_reason = None
```

修改 `reset()` 新增:
```python
self.stalled = False
self.stall_reason = None
```

修改回调文档注释（docstring第35行）:
```python
"send_msg": (src1_addr, length, target, msg_type) -> bool  # True成功, False=TX满
```

修改 WAIT_MSG 执行:
```python
elif op == Opcode.WAIT_MSG:
    cb = self.callbacks.get("wait_msg")
    if cb:
        cb(imm & 0x7)
    self.stalled = True
    self.stall_reason = "wait_msg"
```

修改 BARRIER 执行:
```python
elif op == Opcode.BARRIER:
    cb = self.callbacks.get("barrier")
    if cb:
        cb(imm)
    self.stalled = True
    self.stall_reason = "barrier"
```

修改 SEND_MSG 执行:
```python
elif op == Opcode.SEND_MSG:
    cb = self.callbacks.get("send_msg")
    if cb:
        target = imm & 0x3F
        msg_type = (imm >> 6) & 0x7
        result = cb(self._read_reg(src1) * 16, self._read_reg(src2) * 16,
                    target, msg_type)
        if result is False:
            self.stalled = True
            self.stall_reason = "send_busy"
            self.pc -= 1  # 重试: PC回退到SEND_MSG指令
```

- [ ] **Step 4: 运行全部 Sequencer 测试确认通过**

Run: `pytest sim/test/test_sequencer.py -v`
Expected: ALL PASS (包括旧测试)

- [ ] **Step 5: 提交**

```bash
git add sim/sequencer.py sim/test/test_sequencer.py
git commit -m "feat(sequencer): WAIT_MSG/BARRIER/SEND_MSG stall/resume机制"
```

### Task 5: PLLUNode + 端到端集成测试

**Files:**
- Create: `sim/pllu_node.py`
- Create: `sim/test/test_integration_msg.py`

- [ ] **Step 1: 写 PLLUNode 和集成测试**

在 `sim/test/test_integration_msg.py` 中：

```python
"""消息+Barrier端到端集成测试"""
import numpy as np
import pytest
from sim.isa import Opcode, Instruction, encode
from sim.pllu_node import PLLUNode
from sim.mesh import MeshNetwork
from sim.barrier import BarrierUnit


def run_system(nodes: list[PLLUNode], mesh: MeshNetwork,
               barrier: BarrierUnit, max_cycles: int = 1000) -> int:
    """顶层tick驱动循环"""
    for cycle in range(max_cycles):
        # 1. 每个node执行一步
        all_halted = True
        for node in nodes:
            if node.sequencer.step():
                all_halted = False
        # 2. Mesh转发
        mesh.tick()
        # 3. Barrier推进
        barrier.tick()
        # 4. 检查唤醒条件
        for node in nodes:
            node.check_wakeup()
        # 5. Barrier释放后自动重置(支持多轮barrier)
        if barrier.is_released():
            all_resumed = all(
                not n.sequencer.stalled or n.sequencer.stall_reason != "barrier"
                for n in nodes
            )
            if all_resumed:
                barrier.reset()
        if all_halted:
            return cycle + 1
    return max_cycles


class TestSendRecv2x2:
    """2×2 Mesh 消息收发集成测试"""

    def test_send_wait_msg(self):
        """PLLU0发消息, PLLU1等待接收"""
        mesh = MeshNetwork(rows=1, cols=2)
        barrier = BarrierUnit(num_pllus=2)

        nodes = [PLLUNode(i, mesh.units[i], barrier) for i in range(2)]

        # PLLU0: 准备数据, 配置路由, 发送消息, HALT
        # 路由: type=1, target=1 → port East(1)
        config_val = (1 << 12) | (1 << 9) | (1 << 3) | 1  # match_id=1(目标PLLU)
        nodes[0].sequencer.regs[1] = config_val & 0x7FFF  # 路由配置值
        nodes[0].l1_sram.write_block(0x200, bytes([0xAB] * 16))
        nodes[0].sequencer.regs[2] = 0x200 // 16  # L1地址
        nodes[0].sequencer.regs[3] = 16 // 16     # 长度=1(×16)

        prog0 = [
            encode(Instruction(Opcode.CONFIG_MSG, src1=1, imm=0)),  # 配置路由表
            encode(Instruction(Opcode.SEND_MSG, src1=2, src2=3,
                               imm=(1 << 6) | 1)),  # target=1, type=1
            encode(Instruction(Opcode.HALT)),
        ]
        nodes[0].sequencer.load_program(prog0)

        # PLLU1: WAIT_MSG type=1, 然后HALT
        prog1 = [
            encode(Instruction(Opcode.WAIT_MSG, imm=1)),  # 等type=1消息
            encode(Instruction(Opcode.HALT)),
        ]
        nodes[1].sequencer.load_program(prog1)

        cycles = run_system(nodes, mesh, barrier)

        # PLLU1应该收到消息并恢复执行
        assert nodes[1].sequencer.halted is True
        assert nodes[1].last_received_msg is not None
        assert nodes[1].last_received_msg.msg_type == 1


class TestBarrierIntegration:
    """Barrier集成测试"""

    def test_global_barrier_2_pllus(self):
        """2个PLLU全局barrier同步"""
        mesh = MeshNetwork(rows=1, cols=2)
        barrier = BarrierUnit(num_pllus=2)
        nodes = [PLLUNode(i, mesh.units[i], barrier) for i in range(2)]

        # 两个PLLU都执行BARRIER然后HALT
        prog = [
            encode(Instruction(Opcode.BARRIER, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]
        for node in nodes:
            node.sequencer.load_program(prog)

        cycles = run_system(nodes, mesh, barrier)

        # 两个都应该完成(barrier释放后执行HALT)
        for node in nodes:
            assert node.sequencer.halted is True

    def test_global_barrier_64_pllus(self):
        """64个PLLU全局barrier"""
        mesh = MeshNetwork(rows=8, cols=8)
        barrier = BarrierUnit(num_pllus=64)
        nodes = [PLLUNode(i, mesh.units[i], barrier) for i in range(64)]

        prog = [
            encode(Instruction(Opcode.BARRIER, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]
        for node in nodes:
            node.sequencer.load_program(prog)

        cycles = run_system(nodes, mesh, barrier)

        for node in nodes:
            assert node.sequencer.halted is True
        # 验证: 第1周期BARRIER→stall, 6周期倒计时, resume+HALT = 约8周期
        assert cycles == 8
```

- [ ] **Step 2: 运行测试确认失败**

Run: `pytest sim/test/test_integration_msg.py -v`
Expected: FAIL (ModuleNotFoundError: No module named 'sim.pllu_node')

- [ ] **Step 3: 实现 sim/pllu_node.py**

```python
"""PLLU-T1 PLLUNode: 测试用集成容器

将Sequencer, MessageUnit, BarrierUnit组装在一起,
绑定回调, 管理唤醒条件检查。
"""
from sim.sequencer import Sequencer
from sim.l1_sram import L1Sram
from sim.message import MessageUnit, Message


class PLLUNode:
    """单PLLU测试集成容器"""

    def __init__(self, pllu_id: int, message_unit: MessageUnit, barrier_unit):
        self.pllu_id = pllu_id
        self.l1_sram = L1Sram()
        self.message_unit = message_unit
        self.barrier_unit = barrier_unit
        self.last_received_msg: Message | None = None
        self._wait_msg_type: int | None = None

        self.sequencer = Sequencer(callbacks={
            "config_msg": self._on_config_msg,
            "send_msg": self._on_send_msg,
            "wait_msg": self._on_wait_msg,
            "barrier": self._on_barrier,
            "l1_read_word": lambda addr: self.l1_sram.read_word(addr),
            "l1_write_word": lambda addr, val: self.l1_sram.write_word(addr, val),
            "swap_buffer": lambda: self.l1_sram.swap_buffer(),
        })

    def _on_config_msg(self, config: int, entry: int):
        self.message_unit.config_route(entry, config)

    def _on_send_msg(self, addr: int, length: int, target: int, msg_type: int):
        return self.message_unit.send(addr, length, target, msg_type, self.l1_sram)

    def _on_wait_msg(self, msg_type: int):
        self._wait_msg_type = msg_type

    def _on_barrier(self, imm: int):
        self.barrier_unit.arrive(self.pllu_id, imm)

    def check_wakeup(self):
        """检查唤醒条件, 满足则resume sequencer"""
        if not self.sequencer.stalled:
            return

        reason = self.sequencer.stall_reason

        if reason == "wait_msg" and self._wait_msg_type is not None:
            msg = self.message_unit.check_wait(self._wait_msg_type)
            if msg is not None:
                self.last_received_msg = msg
                self._wait_msg_type = None
                self.sequencer.resume()

        elif reason == "barrier":
            if self.barrier_unit.is_released():
                self.sequencer.resume()

        elif reason == "send_busy":
            # 检查TX FIFO有空位再唤醒, 避免无意义重试
            from sim.message import TX_FIFO_DEPTH
            has_space = any(len(f) < TX_FIFO_DEPTH for f in self.message_unit.tx_fifos)
            if has_space:
                self.sequencer.resume()
```

- [ ] **Step 4: 运行集成测试确认通过**

Run: `pytest sim/test/test_integration_msg.py -v`
Expected: ALL PASS

- [ ] **Step 5: 运行全部测试确认无回归**

Run: `pytest sim/test/ -v`
Expected: ALL PASS (包括 Step 1-7 的所有旧测试)

- [ ] **Step 6: 提交**

```bash
git add sim/pllu_node.py sim/test/test_integration_msg.py
git commit -m "feat(pllu_node): PLLUNode集成容器 + 端到端测试"
```

### Task 6: 更新 PROGRESS.md 并最终提交

**Files:**
- Modify: `PROGRESS.md`

- [ ] **Step 1: 更新 PROGRESS.md**

将当前状态改为 "Step 8完成, 准备开始 Step 9"，在已完成列表中添加 Step 8 条目。

- [ ] **Step 2: 提交**

```bash
git add PROGRESS.md
git commit -m "docs: Step 8完成 — 消息接口+Barrier同步+Mesh网络"
```
