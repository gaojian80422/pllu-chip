"""PLLU-T1 Tile仿真: 64 PLLU + Mesh + L2 + DRAM

模拟完整 Tile 硬件, 暴露 RISC-V 固件视角接口。
Python 测试代码充当 RISC-V 固件角色。
"""
import warnings
import numpy as np
from sim.pllu import Pllu
from sim.l2_sram import L2Sram
from sim.mesh import MeshNetwork
from sim.barrier import BarrierUnit


class Tile:
    """完整 Tile: 64 PLLU + 8×8 Mesh + 8MB L2 + DRAM"""

    def __init__(self, rows: int = 8, cols: int = 8,
                 dram_size: int = 1 * 1024 * 1024):
        self.rows = rows
        self.cols = cols
        self.num_pllus = rows * cols
        self.dram = bytearray(dram_size)
        self.l2 = L2Sram()
        self.barrier = BarrierUnit(num_pllus=self.num_pllus)
        self.mesh = MeshNetwork(rows, cols)
        self._barrier_release_cycle = None
        self.pllus = [
            Pllu(i,
                 dram_read=self._dram_read,
                 dram_write=self._dram_write,
                 message_unit=self.mesh.units[i],
                 barrier_unit=self.barrier,
                 l2=self.l2)
            for i in range(self.num_pllus)
        ]

    def _dram_read(self, addr: int, size: int) -> bytes:
        addr = addr % len(self.dram)
        return bytes(self.dram[addr:addr + size])

    def _dram_write(self, addr: int, data) -> None:
        addr = addr % len(self.dram)
        if isinstance(data, np.ndarray):
            data = data.tobytes()
        self.dram[addr:addr + len(data)] = data

    def dram_write_block(self, addr: int, data) -> None:
        """Host/RISC-V 写入 DRAM"""
        if isinstance(data, np.ndarray):
            data = data.tobytes()
        self.dram[addr:addr + len(data)] = data

    def dram_read_block(self, addr: int, size: int) -> bytes:
        """Host/RISC-V 从 DRAM 读取"""
        return bytes(self.dram[addr:addr + size])

    def load_program(self, program: list) -> None:
        """加载微程序到所有 PLLU"""
        for pllu in self.pllus:
            pllu.sequencer.load_program(program)

    def set_dma_bases(self, weight: int = 0, kv: int = 0, act: int = 0) -> None:
        """配置所有 PLLU 的 DMA 基地址"""
        for pllu in self.pllus:
            pllu.dma.set_base(0, weight)
            pllu.dma.set_base(1, kv)
            pllu.dma.set_base(2, act)

    def write_pllu_ids(self) -> None:
        """写 R1=pllu_id 到各 PLLU"""
        for pllu in self.pllus:
            pllu.sequencer.regs[1] = pllu.pllu_id

    def write_position(self, pos: int) -> None:
        """写 R2=current_position 到所有 PLLU"""
        for pllu in self.pllus:
            pllu.sequencer.regs[2] = pos

    def run(self, max_cycles: int = 1_000_000) -> int:
        """顶层 tick 驱动循环, 返回执行周期数"""
        for cycle in range(max_cycles):
            all_halted = True
            for pllu in self.pllus:
                if pllu.sequencer.step():
                    all_halted = False
                pllu.step_debug()  # 更新 debug 计数器
            self.mesh.tick()
            self.barrier.tick()
            for pllu in self.pllus:
                pllu.check_wakeup()
            for pllu in self.pllus:
                pllu.sync_error_status()
            # barrier 自动 reset (含超时保护)
            if self.barrier.is_released():
                if self._barrier_release_cycle is None:
                    self._barrier_release_cycle = cycle
                all_resumed = all(
                    not p.sequencer.stalled or p.sequencer.stall_reason != "barrier"
                    for p in self.pllus
                )
                if all_resumed:
                    self.barrier.reset()
                    self._barrier_release_cycle = None
                elif (cycle - self._barrier_release_cycle) > 1000:
                    warnings.warn(
                        "Barrier timeout: >1000 cycles since release, "
                        "not all PLLUs resumed. Forcing reset.",
                        RuntimeWarning,
                        stacklevel=2,
                    )
                    self.barrier.reset()
                    self._barrier_release_cycle = None
            if all_halted:
                return cycle + 1
        return max_cycles
