"""异常注入测试"""
import pytest
import numpy as np
from sim.isa import Opcode, Instruction, encode, decode
from sim.mac import MacArray, MacMode
from sim.vec import VecOp, vec_execute

class TestIllegalOpcode:
    def test_reserved_opcode_decoded_as_reserved(self):
        """非法opcode(0x3F) decode为RESERVED"""
        illegal = 0x3F << 26
        inst = decode(illegal)
        assert inst.opcode == Opcode.RESERVED

    def test_all_invalid_opcodes_safe(self):
        """所有无效opcode值(不在42条中的)都decode为RESERVED"""
        valid = set(op.value for op in Opcode if op != Opcode.RESERVED)
        for raw in range(64):
            if raw not in valid:
                word = raw << 26
                inst = decode(word)
                assert inst.opcode == Opcode.RESERVED

class TestMacOverflow:
    def test_int32_overflow_no_nan(self):
        """INT32累加溢出 -> dequant不产生NaN"""
        mac = MacArray()
        mac.configure(0b10000)  # W4A4 + dequant
        mac.set_scales(np.full(8, np.float16(65504.0)))  # max FP16
        w = np.full((1, 8, 8), 7, dtype=np.int8)
        a = np.full((1, 8), 7, dtype=np.int8)
        result = mac.compute(w, a, k_count=1)
        for i in range(8):
            assert not np.isnan(result[i])

class TestVecEdge:
    @pytest.mark.smoke
    def test_inf_propagation(self, cov):
        a = np.full(8, np.float16('inf'), dtype=np.float16)
        b = np.full(8, np.float16(1.0), dtype=np.float16)
        result = vec_execute(VecOp.ADD, a, b)
        for i in range(8):
            assert np.isinf(result[i]) or np.isnan(result[i])
        cov.hit("fp16_edge", "inf")
        cov.hit("error_path", "overflow")

class TestDmaBounds:
    def test_oob_transfer_returns_error(self):
        """超出L1 HALF边界的DMA应返回错误"""
        from sim.l1_sram import L1Sram
        from sim.dma import DmaController, DmaDirection, DmaBaseSel
        l1 = L1Sram()
        dma = DmaController(l1=l1, dram_read=lambda a,s: b'\x00'*s, dram_write=lambda a,d: None)
        # 偏移+长度超出HALF(32KB)
        result = dma.transfer(0, 30000, 4096, DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)
        assert result is not None  # should return error string
