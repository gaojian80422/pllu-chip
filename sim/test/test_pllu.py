"""单PLLU完整集成测试"""
import numpy as np
import pytest
from sim.l2_sram import L2Sram
from sim.pllu import Pllu
from sim.isa import Opcode, Instruction, encode


class TestL2Sram:
    def test_read_write_block(self):
        l2 = L2Sram()
        data = np.array([1, 2, 3, 4], dtype=np.uint8)
        l2.write_block(0x1000, data)
        result = l2.read_block(0x1000, 4)
        np.testing.assert_array_equal(result, data)

    def test_size_8mb(self):
        l2 = L2Sram()
        assert l2.SIZE == 8 * 1024 * 1024


class TestPlluBasic:
    def test_create(self):
        pllu = Pllu(pllu_id=0)
        assert pllu.pllu_id == 0
        assert pllu.sequencer is not None
        assert pllu.mac is not None
        assert pllu.lut is not None

    def test_halt(self):
        pllu = Pllu(pllu_id=0)
        pllu.sequencer.load_program([encode(Instruction(Opcode.HALT))])
        pllu.sequencer.run()
        assert pllu.sequencer.halted is True

    def test_load_store_l1(self):
        pllu = Pllu(pllu_id=0)
        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=42)),
            encode(Instruction(Opcode.STORE_L1, src2=1, src1=0, imm=0)),
            encode(Instruction(Opcode.LOAD_L1, dst=2, src1=0, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()
        assert pllu.sequencer.regs[2] == 42

    def test_vec_add(self):
        pllu = Pllu(pllu_id=0)
        a = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
        b = np.array([10, 20, 30, 40, 50, 60, 70, 80], dtype=np.float16)
        pllu.l1.write_block(0x100, a.tobytes())
        pllu.l1.write_block(0x200, b.tobytes())

        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0x100 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x200 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0x300 // 16)),
            encode(Instruction(Opcode.VEC_OP, dst=3, src1=1, src2=2, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        result = np.frombuffer(pllu.l1.read_block(0x300, 16), dtype=np.float16)
        expected = a + b
        np.testing.assert_array_equal(result, expected)
