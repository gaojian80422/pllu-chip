"""PLLU-T1 Mesh网络仿真: 参数化N×M逐跳路由

hardware_spec.md §4.5:
- 8×8 Mesh, 非环绕(非torus)
- 端口: 0=North, 1=East, 2=South, 3=West
- 1周期/hop延迟
- 中间节点收到非自身目标的消息, 查本地路由表转发
"""
from sim.message import (Message, MessageUnit, NUM_PORTS,
                         PORT_NORTH, PORT_EAST, PORT_SOUTH, PORT_WEST)

OPPOSITE_PORT = {
    PORT_NORTH: PORT_SOUTH,
    PORT_EAST: PORT_WEST,
    PORT_SOUTH: PORT_NORTH,
    PORT_WEST: PORT_EAST,
}


class MeshNetwork:
    def __init__(self, rows: int = 8, cols: int = 8):
        self.rows = rows
        self.cols = cols
        self.units = [MessageUnit(pllu_id=i) for i in range(rows * cols)]
        self._forward_queue: list[tuple[int, int, Message]] = []
        # 预计算邻居表 (拓扑固定)
        self._neighbor_table: list[list[int | None]] = []
        for pllu_id in range(rows * cols):
            r, c = pllu_id // cols, pllu_id % cols
            neighbors: list[int | None] = [None] * NUM_PORTS
            if r > 0:
                neighbors[PORT_NORTH] = (r - 1) * cols + c
            if c < cols - 1:
                neighbors[PORT_EAST] = r * cols + (c + 1)
            if r < rows - 1:
                neighbors[PORT_SOUTH] = (r + 1) * cols + c
            if c > 0:
                neighbors[PORT_WEST] = r * cols + (c - 1)
            self._neighbor_table.append(neighbors)

    def _rc(self, pllu_id: int) -> tuple[int, int]:
        return pllu_id // self.cols, pllu_id % self.cols

    def _id(self, row: int, col: int) -> int:
        return row * self.cols + col

    def get_neighbors(self, pllu_id: int) -> list[int | None]:
        return self._neighbor_table[pllu_id]

    def tick(self):
        # Phase 1: process forward queue from last cycle
        pending_forwards = self._forward_queue
        self._forward_queue = []
        for node_id, port, msg in pending_forwards:
            self.units[node_id].tx_enqueue(port, msg)

        # Phase 2: TX dequeue → neighbor delivery
        deliveries = []
        for pllu_id, unit in enumerate(self.units):
            neighbors = self.get_neighbors(pllu_id)
            for port in range(NUM_PORTS):
                msg = unit.tx_dequeue(port)
                if msg is None:
                    continue
                neighbor_id = neighbors[port]
                if neighbor_id is None:
                    continue
                deliveries.append((neighbor_id, msg, OPPOSITE_PORT[port]))

        # Phase 3: deliver — final dest or forward
        for dst_id, msg, from_port in deliveries:
            if msg.target_id == dst_id:
                self.units[dst_id].rx_enqueue(msg)
            else:
                fwd_port = self.units[dst_id]._find_route(msg.msg_type, msg.target_id)
                if fwd_port is not None:
                    self._forward_queue.append((dst_id, fwd_port, msg))
                else:
                    self.units[dst_id].error_route_fail = True

    def setup_xy_route(self, src_id: int, dst_id: int, msg_type: int):
        """Test helper: configure XY routing from src to dst"""
        sr, sc = self._rc(src_id)
        dr, dc = self._rc(dst_id)

        path = []
        r, c = sr, sc
        while c != dc:
            path.append((r, c))
            c += 1 if dc > c else -1
        while r != dr:
            path.append((r, c))
            r += 1 if dr > r else -1

        for i, (pr, pc) in enumerate(path):
            node_id = self._id(pr, pc)
            nr, nc = path[i + 1] if i + 1 < len(path) else (dr, dc)
            if nc > pc:
                out_port = PORT_EAST
            elif nc < pc:
                out_port = PORT_WEST
            elif nr > pr:
                out_port = PORT_SOUTH
            else:
                out_port = PORT_NORTH

            for entry_idx in range(8):
                if not self.units[node_id].route_table[entry_idx].enable:
                    config = (1 << 12) | (out_port << 9) | (dst_id << 3) | msg_type
                    self.units[node_id].config_route(entry_idx, config)
                    break
