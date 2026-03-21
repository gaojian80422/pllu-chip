"""PLLU-T1 L2 SRAM仿真: 8MB 共享存储

hardware_spec.md §4.6:
- 8MB SRAM, 32-bank, 4端口
- 功能仿真不模拟bank冲突, 直接读写
"""
import numpy as np


class L2Sram:
    """8MB L2 共享SRAM"""

    SIZE = 8 * 1024 * 1024  # 8MB

    def __init__(self):
        self.data = np.zeros(self.SIZE, dtype=np.uint8)

    def read_block(self, addr: int, size: int) -> np.ndarray:
        """读取连续字节块"""
        addr = addr % self.SIZE
        assert addr + size <= self.SIZE, f"L2 read_block OOB: {addr}+{size} > {self.SIZE}"
        return self.data[addr:addr + size].copy()

    def write_block(self, addr: int, data: bytes | np.ndarray) -> None:
        """写入连续字节块"""
        addr = addr % self.SIZE
        d = np.frombuffer(data, dtype=np.uint8) if isinstance(data, bytes) else data
        assert addr + len(d) <= self.SIZE, f"L2 write_block OOB: {addr}+{len(d)} > {self.SIZE}"
        self.data[addr:addr + len(d)] = d
