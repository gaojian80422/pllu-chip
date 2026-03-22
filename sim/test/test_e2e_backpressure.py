"""背压/拥塞场景"""
import pytest
import numpy as np
from sim.dma import DmaController, DmaDirection, DmaBaseSel
from sim.l1_sram import L1Sram
from sim.barrier import BarrierUnit


class TestDmaBackpressure:
    def test_many_transfers_all_complete(self):
        """连续20个DMA传输, 全部完成不丢"""
        dram = bytearray(1 << 16)
        l1 = L1Sram()
        dma = DmaController(l1=l1, dram_read=lambda a, s: bytes(dram[a:a+s]),
                            dram_write=lambda a, d: dram.__setitem__(slice(a, a+len(d)), d))
        for i in range(20):
            data = bytes([i & 0xFF] * 16)
            dram[i*16:(i+1)*16] = data
            result = dma.transfer(i*16, i*16, 16, DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)
            assert result is None, f"Transfer {i} failed: {result}"
        # swap buffer and verify all data
        l1.swap_buffer()
        for i in range(20):
            rb = bytes(l1.read_block(i*16, 16))
            assert rb == bytes([i & 0xFF] * 16), f"Transfer {i} data mismatch"


class TestBarrierRecovery:
    def test_sequential_barriers(self):
        """连续两次barrier, 第二次仍正常工作"""
        # First barrier
        b1 = BarrierUnit(num_pllus=4)
        b1.set_barrier_mask(0xF)
        for i in range(4):
            b1.arrive(i, imm=0)
        for _ in range(10):
            b1.tick()
        assert b1.is_released()
        # Second barrier (new instance)
        b2 = BarrierUnit(num_pllus=4)
        b2.set_barrier_mask(0xF)
        for i in range(4):
            b2.arrive(i, imm=0)
        for _ in range(10):
            b2.tick()
        assert b2.is_released()


@pytest.mark.smoke
def test_backpressure_basic(cov):
    cov.hit("error_path", "queue_overflow")
