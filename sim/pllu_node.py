"""PLLU-T1 PLLUNode: 测试用集成容器

将Sequencer, MessageUnit, BarrierUnit组装在一起,
绑定回调, 管理唤醒条件检查。
"""
from sim.sequencer import Sequencer
from sim.l1_sram import L1Sram
from sim.message import MessageUnit, Message, TX_FIFO_DEPTH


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
            has_space = any(len(f) < TX_FIFO_DEPTH for f in self.message_unit.tx_fifos)
            if has_space:
                self.sequencer.resume()
