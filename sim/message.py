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
            length=min((length + 15) // 16, 15),  # 向上取整到16B单位, clamp到4-bit最大值15
            payload=payload,
            target_id=target_id,
        )

        return self.tx_enqueue(port, msg)
