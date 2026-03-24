"""DataTransfer 抽象接口 — 统一数据传输 op 生成

当前实现: DramToL1Transfer (本地 DRAM → L1)
未来扩展: L2ToL1Transfer, GbeTransfer (跨芯片)
"""
from abc import ABC, abstractmethod
from mlir.ir import InsertionPoint

from pllu.dialects.pllu_high import DmaLoadWeightOp, DmaPrefetchHighOp, DmaWaitHighOp


class DataTransfer(ABC):
    """统一数据传输接口"""

    @abstractmethod
    def emit_load(self, ip: InsertionPoint, src_offset: int,
                  dst_addr: int, size: int, base_sel: int): ...

    @abstractmethod
    def emit_prefetch(self, ip: InsertionPoint, src_offset: int,
                      dst_addr: int, size: int, base_sel: int): ...

    @abstractmethod
    def emit_wait(self, ip: InsertionPoint): ...


class DramToL1Transfer(DataTransfer):
    """本地 DRAM → L1 传输"""

    def emit_load(self, ip: InsertionPoint, src_offset: int,
                  dst_addr: int, size: int, base_sel: int):
        with ip:
            DmaLoadWeightOp.build(src_offset=src_offset, dst_addr=dst_addr,
                                  size=size, base_sel=base_sel)

    def emit_prefetch(self, ip: InsertionPoint, src_offset: int,
                      dst_addr: int, size: int, base_sel: int):
        with ip:
            DmaPrefetchHighOp.build(src_offset=src_offset, dst_addr=dst_addr,
                                    size=size, base_sel=base_sel)

    def emit_wait(self, ip: InsertionPoint):
        with ip:
            DmaWaitHighOp.build()
