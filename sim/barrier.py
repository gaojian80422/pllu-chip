"""PLLU-T1 Barrier同步仿真: 树形归约

hardware_spec.md §4.7:
- 硬件树形归约, 6周期延迟
- 全局(imm=0): 使用barrier_mask寄存器(默认全部PLLU参与)
- 分组(imm>0): 使用barrier_mask中置位的PLLU
- 超时: 100K周期(200μs @500MHz)
- error_status[3] = barrier_timeout
"""


class BarrierUnit:
    RELEASE_LATENCY = 6

    def __init__(self, num_pllus: int = 64, timeout_threshold: int = 100_000):
        self.num_pllus = num_pllus
        self.timeout_threshold = timeout_threshold
        self.barrier_mask = (1 << num_pllus) - 1
        self.arrived: set[int] = set()
        self.release_countdown = 0
        self.cycle_count = 0
        self._released = False
        self._active = False
        self.error_barrier_timeout = False
        self._stall_counts: dict[int, int] = {}
        self.last_imm: int | None = None

    def set_barrier_mask(self, mask: int):
        self.barrier_mask = mask

    def arrive(self, pllu_id: int, imm: int):
        self.arrived.add(pllu_id)
        self._stall_counts.setdefault(pllu_id, 0)
        if not self._active:
            self._active = True
            self.cycle_count = 0
            self.last_imm = imm

        participants = self._get_participants()
        if participants.issubset(self.arrived):
            self.release_countdown = self.RELEASE_LATENCY

    def _get_participants(self) -> set[int]:
        return {i for i in range(self.num_pllus) if self.barrier_mask & (1 << i)}

    def is_waiting(self, pllu_id: int) -> bool:
        return pllu_id in self.arrived and not self._released

    def is_released(self) -> bool:
        return self._released

    def get_stall_count(self, pllu_id: int) -> int:
        return self._stall_counts.get(pllu_id, 0)

    def tick(self):
        if not self._active or self._released:
            return

        # 累计每个等待中的PLLU的停顿周期
        for pllu_id in self.arrived:
            if not self._released:
                self._stall_counts[pllu_id] = self._stall_counts.get(pllu_id, 0) + 1

        if self.release_countdown > 0:
            self.release_countdown -= 1
            if self.release_countdown == 0:
                self._release()
            return

        self.cycle_count += 1
        if self.cycle_count >= self.timeout_threshold:
            self.error_barrier_timeout = True
            self._release()

    def _release(self):
        self._released = True

    def reset(self):
        """重置barrier状态, 供多轮同步(如32层Transformer循环)使用"""
        self.arrived.clear()
        self.release_countdown = 0
        self.cycle_count = 0
        self._released = False
        self._active = False
        self.error_barrier_timeout = False
        self._stall_counts.clear()
        self.last_imm = None
