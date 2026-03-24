"""PLLU-T1 DMA控制器仿真

hardware_spec.md §4.4:
- 3个32-bit基地址寄存器(WEIGHT/KV/ACT)
- DRAM地址 = DMA_BASE[base_sel] + src_offset × 16
- L1/L2地址 = dst × 16
- 方向: DRAM→L1, L1→DRAM, L2→L1, L1→L2

功能仿真: 直接复制内存, 不模拟CDC/队列/时序。
"""
import numpy as np
from enum import IntEnum


class DmaDirection(IntEnum):
    DRAM_TO_L1 = 0
    L1_TO_DRAM = 1
    L2_TO_L1 = 2
    L1_TO_L2 = 3


class DmaBaseSel(IntEnum):
    WEIGHT = 0
    KV = 1
    ACT = 2
    L2_DIRECT = 3


class DmaController:
    """DMA控制器功能仿真

    外部存储通过回调访问:
    - dram_read(addr, size) -> bytes
    - dram_write(addr, data)
    - l1: L1Sram实例
    - l2: L2Sram实例 (或None)
    """

    def __init__(self, l1=None, l2=None, dram_read=None, dram_write=None):
        self.base_regs = [0, 0, 0]  # WEIGHT, KV, ACT 基地址
        self.l1 = l1
        self.l2 = l2
        self._dram_read = dram_read
        self._dram_write = dram_write
        self.transfer_count = 0
        self.last_direction = 0   # DMA_REQ_2D 继承用
        self.last_base_sel = 0    # DMA_REQ_2D 继承用
        self.last_src_addr = 0    # DMA_REQ_2D 继承起始地址
        self.last_dst_addr = 0    # DMA_REQ_2D 继承起始地址

    def set_base(self, sel: int, addr: int):
        """设置DMA基地址寄存器"""
        if 0 <= sel <= 2:
            self.base_regs[sel] = addr

    def transfer(self, read_offset: int, write_offset: int, length: int,
                 base_sel: int, direction: int) -> str | None:
        """执行DMA传输。返回 None 表示成功，错误字符串表示失败。

        Args:
            read_offset: 读偏移(已×16)
            write_offset: 写偏移(已×16)
            length: 传输字节数(已×16)
            base_sel: 基地址选择
            direction: 传输方向
        """
        self.last_direction = direction
        self.last_base_sel = base_sel

        if direction == DmaDirection.DRAM_TO_L1:
            if self.l1 and (write_offset + length) > self.l1.HALF:
                return "dma_bounds"
            dram_addr = self.base_regs[base_sel] + read_offset if base_sel < 3 else read_offset
            if self._dram_read and self.l1:
                data = self._dram_read(dram_addr, length)
                self.l1.write_block(write_offset, data, is_dma=True)

        elif direction == DmaDirection.L1_TO_DRAM:
            if self.l1 and (read_offset + length) > self.l1.HALF:
                return "dma_bounds"
            dram_addr = self.base_regs[base_sel] + write_offset if base_sel < 3 else write_offset
            if self._dram_write and self.l1:
                data = self.l1.read_block(read_offset, length, is_dma=True)
                self._dram_write(dram_addr, data)

        elif direction == DmaDirection.L2_TO_L1:
            # base_sel < 3 时加基地址，base_sel=3 (L2_DIRECT) 直接使用偏移
            l2_addr = self.base_regs[base_sel] + read_offset if base_sel < 3 else read_offset
            if self.l2 and (l2_addr + length) > self.l2.SIZE:
                return "dma_bounds"
            if self.l1 and (write_offset + length) > self.l1.HALF:
                return "dma_bounds"
            if self.l2 and self.l1:
                data = self.l2.read_block(l2_addr, length)
                self.l1.write_block(write_offset, data, is_dma=True)

        elif direction == DmaDirection.L1_TO_L2:
            # base_sel < 3 时加基地址，base_sel=3 (L2_DIRECT) 直接使用偏移
            l2_addr = self.base_regs[base_sel] + write_offset if base_sel < 3 else write_offset
            if self.l1 and (read_offset + length) > self.l1.HALF:
                return "dma_bounds"
            if self.l2 and (l2_addr + length) > self.l2.SIZE:
                return "dma_bounds"
            if self.l1 and self.l2:
                data = self.l1.read_block(read_offset, length, is_dma=True)
                self.l2.write_block(l2_addr, data)

        self.transfer_count += 1
        return None

    def transfer_2d(self, row_width: int, src_stride: int, dst_stride: int,
                    num_rows: int, src_addr: int, dst_addr: int,
                    base_sel: int, direction: int) -> str | None:
        """2D DMA 传输

        Args:
            row_width: 每行传输字节数(已×16)
            src_stride: 源地址行间步长(已×16)
            dst_stride: 目标地址行间步长(已×16)
            num_rows: 行数
            src_addr: 源起始地址(已×16)
            dst_addr: 目标起始地址(已×16)
            base_sel: 基地址选择
            direction: 传输方向
        """
        for row in range(num_rows):
            src = src_addr + row * src_stride
            dst = dst_addr + row * dst_stride
            error = self.transfer(read_offset=src, write_offset=dst,
                                  length=row_width, base_sel=base_sel,
                                  direction=direction)
            if error:
                return error
        return None
