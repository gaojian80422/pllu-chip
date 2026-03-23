"""微程序组装器测试。"""
import struct
import pytest
from sim.isa import Opcode, Instruction, encode, decode


class TestAssembleInferenceProgram:
    def test_wraps_with_loop(self):
        """单层指令被 LOOP_START/LOOP_END 包装"""
        from pllu_compiler.backend.program_assembler import assemble_inference_program

        single_layer = [
            encode(Instruction(Opcode.NOP)),
            encode(Instruction(Opcode.NOP)),
        ]
        result = assemble_inference_program(single_layer, num_layers=4)
        decoded = [decode(w) for w in result]
        opcodes = [d.opcode for d in decoded]

        assert Opcode.LOOP_START in opcodes
        assert Opcode.LOOP_END in opcodes
        assert Opcode.HALT in opcodes
        loop_start = decoded[opcodes.index(Opcode.LOOP_START)]
        assert loop_start.imm == 4

    def test_strips_halt_from_single_layer(self):
        """单层指令末尾的 HALT 被去掉"""
        from pllu_compiler.backend.program_assembler import assemble_inference_program

        single_layer = [
            encode(Instruction(Opcode.NOP)),
            encode(Instruction(Opcode.HALT)),
        ]
        result = assemble_inference_program(single_layer, num_layers=2)
        decoded = [decode(w) for w in result]
        opcodes = [d.opcode for d in decoded]
        halt_positions = [i for i, op in enumerate(opcodes) if op == Opcode.HALT]
        assert len(halt_positions) == 1
        assert halt_positions[0] == len(opcodes) - 1

    def test_barrier_and_swap_inserted(self):
        """loop 尾部有 BARRIER + SWAP_BUFFER"""
        from pllu_compiler.backend.program_assembler import assemble_inference_program

        single_layer = [encode(Instruction(Opcode.NOP))]
        result = assemble_inference_program(single_layer, num_layers=2)
        decoded = [decode(w) for w in result]
        opcodes = [d.opcode for d in decoded]
        assert Opcode.BARRIER in opcodes
        assert Opcode.SWAP_BUFFER in opcodes
        barrier_idx = opcodes.index(Opcode.BARRIER)
        loop_end_idx = opcodes.index(Opcode.LOOP_END)
        assert barrier_idx < loop_end_idx

    def test_small_program_within_iram(self):
        """小程序组装后 <= 256"""
        from pllu_compiler.backend.program_assembler import assemble_inference_program

        single_layer = [encode(Instruction(Opcode.NOP))] * 10
        result = assemble_inference_program(single_layer, num_layers=24)
        assert len(result) <= 256

    def test_structure_order(self):
        """验证结构: LOOP_START → body → BARRIER → SWAP → LOOP_END → HALT"""
        from pllu_compiler.backend.program_assembler import assemble_inference_program

        single_layer = [encode(Instruction(Opcode.VEC_OP, dst=1, src1=2, src2=3, imm=0))]
        result = assemble_inference_program(single_layer, num_layers=3)
        decoded = [decode(w) for w in result]
        opcodes = [d.opcode for d in decoded]

        assert opcodes[0] == Opcode.LOOP_START
        assert opcodes[1] == Opcode.VEC_OP
        assert opcodes[2] == Opcode.BARRIER
        assert opcodes[3] == Opcode.SWAP_BUFFER
        assert opcodes[4] == Opcode.LOOP_END
        assert opcodes[5] == Opcode.HALT


class TestGenerateLayerParamTable:
    def test_table_size(self):
        """固定 256B (32 slots × 8B)"""
        from pllu_compiler.backend.program_assembler import generate_layer_param_table

        table = generate_layer_param_table(num_layers=24, weight_base=0,
                                            weight_size_per_layer=3_500_000)
        assert len(table) == 256

    def test_offsets_incrementing(self):
        """每层权重偏移递增"""
        from pllu_compiler.backend.program_assembler import generate_layer_param_table

        table = generate_layer_param_table(num_layers=4, weight_base=0,
                                            weight_size_per_layer=1024)
        offsets = []
        for i in range(4):
            off, = struct.unpack_from("<H", table, i * 8)
            offsets.append(off)
        assert offsets == sorted(offsets)
        assert offsets[1] > offsets[0]

    def test_unused_slots_zero(self):
        """未使用的 slot 全零"""
        from pllu_compiler.backend.program_assembler import generate_layer_param_table

        table = generate_layer_param_table(num_layers=2, weight_base=0,
                                            weight_size_per_layer=1024)
        # Slot 2-31 应全零
        for i in range(2, 32):
            slot = table[i*8 : (i+1)*8]
            assert slot == b'\x00' * 8, f"Slot {i} not zero"
