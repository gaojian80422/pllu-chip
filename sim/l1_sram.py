"""PLLU-T1 L1 SRAM仿真: 64KB 双缓冲

hardware_spec.md §4.3:
- 64KB 单端口SRAM, 8-bank
- 双缓冲: active_buf XOR addr[15]
  active_buf=0: 计算用Buffer A(低32KB 0x0000-0x7FFF), DMA用Buffer B(高32KB 0x8000-0xFFFF)
  active_buf=1: 计算用Buffer B, DMA用Buffer A
- 参数表: Buffer A最高512B (0x7E00-0x7FFF)

功能仿真不模拟时隙调度, 直接随机访问。
"""
import numpy as np


class L1Sram:
    """64KB L1 SRAM with double buffering"""

    SIZE = 64 * 1024  # 64KB
    HALF = SIZE // 2   # 32KB per buffer

    def __init__(self):
        self.data = np.zeros(self.SIZE, dtype=np.uint8)
        self.active_buf = 0  # 0=计算用A, DMA用B

    def swap_buffer(self):
        """SWAP_BUFFER: 翻转active_buf"""
        self.active_buf ^= 1

    def _map_addr(self, addr: int, is_dma: bool = False) -> int:
        """地址映射: XOR bit15 实现双缓冲

        计算侧: addr[15] XOR active_buf → 实际bit15
        DMA侧: 访问另一半(自动XOR)
        """
        if is_dma:
            # DMA访问与计算侧相反的半区
            return addr ^ ((1 - self.active_buf) << 15)
        else:
            # 计算侧: addr[15] XOR active_buf
            return addr ^ (self.active_buf << 15)

    def read_word(self, addr: int, is_dma: bool = False) -> int:
        """读16-bit word, addr是字节地址"""
        phys = self._map_addr(addr, is_dma) % self.SIZE
        assert phys + 2 <= self.SIZE, f"L1 read_word OOB: {phys}+2 > {self.SIZE}"
        return int(self.data[phys]) | (int(self.data[phys + 1]) << 8)

    def write_word(self, addr: int, value: int, is_dma: bool = False):
        """写16-bit word"""
        phys = self._map_addr(addr, is_dma) % self.SIZE
        value = value & 0xFFFF
        self.data[phys] = value & 0xFF
        self.data[phys + 1] = (value >> 8) & 0xFF

    def read_block(self, addr: int, size: int, is_dma: bool = False) -> np.ndarray:
        """读取连续字节块。超出 L1 范围的部分用零填充。"""
        phys = self._map_addr(addr, is_dma) % self.SIZE
        avail = min(size, self.SIZE - phys)
        if avail <= 0:
            return np.zeros(size, dtype=np.uint8)
        if avail < size:
            # 部分越界: 读可用部分, 剩余填零
            result = np.zeros(size, dtype=np.uint8)
            result[:avail] = self.data[phys:phys + avail]
            return result
        return self.data[phys:phys+size].copy()

    def write_block(self, addr: int, data: bytes | np.ndarray, is_dma: bool = False):
        """写入连续字节块。超出 L1 范围的部分静默丢弃。"""
        phys = self._map_addr(addr, is_dma) % self.SIZE
        d = np.frombuffer(data, dtype=np.uint8) if isinstance(data, bytes) else data
        avail = min(len(d), self.SIZE - phys)
        if avail > 0:
            self.data[phys:phys + avail] = d[:avail]

    def check_bounds(self, addr: int, size: int) -> bool:
        """检查地址是否越界。返回 True 表示越界。"""
        return (addr + size) > self.SIZE
