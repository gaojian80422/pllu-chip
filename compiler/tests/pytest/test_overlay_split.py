"""Overlay Split Pass 测试"""
import pytest
from sim.isa import Opcode, Instruction, encode, decode
from pllu_compiler.passes.overlay_split import overlay_split_pass


def _make_program(n: int, halt_at_end: bool = True) -> list[int]:
    """生成 n 条 NOP + 可选 HALT"""
    words = [encode(Instruction(Opcode.NOP)) for _ in range(n)]
    if halt_at_end:
        words.append(encode(Instruction(Opcode.HALT)))
    return words


class TestOverlaySplit:

    def test_no_split_needed(self):
        """总指令数 <= max_phase_size 时不切分"""
        prog = _make_program(100)
        result = overlay_split_pass(prog, max_phase_size=1024)
        assert not result["needs_overlay"]
        assert result["bootstrap"] == prog
        assert result["overlays"] == []

    def test_split_at_halt(self):
        """超过阈值时在 HALT 处切分"""
        # 生成: 500 NOP + HALT + 500 NOP + HALT
        seg1 = [encode(Instruction(Opcode.NOP)) for _ in range(500)]
        seg1.append(encode(Instruction(Opcode.HALT)))
        seg2 = [encode(Instruction(Opcode.NOP)) for _ in range(500)]
        seg2.append(encode(Instruction(Opcode.HALT)))
        prog = seg1 + seg2

        result = overlay_split_pass(prog, max_phase_size=600)
        assert result["needs_overlay"]
        # bootstrap 尾部应是 OVERLAY_LOAD 0 (不是 HALT)
        bootstrap = result["bootstrap"]
        last_inst = decode(bootstrap[-1])
        assert last_inst.opcode == Opcode.OVERLAY_LOAD
        assert last_inst.imm == 0
        # overlay 0 尾部应是 HALT (最后一段)
        assert len(result["overlays"]) == 1
        overlay0 = result["overlays"][0]
        last_overlay_inst = decode(overlay0["instructions"][-1])
        assert last_overlay_inst.opcode == Opcode.HALT

    def test_three_segments(self):
        """三段切分: bootstrap → overlay 0 → overlay 1"""
        segs = []
        for _ in range(3):
            seg = [encode(Instruction(Opcode.NOP)) for _ in range(400)]
            seg.append(encode(Instruction(Opcode.HALT)))
            segs.append(seg)
        prog = segs[0] + segs[1] + segs[2]

        result = overlay_split_pass(prog, max_phase_size=500)
        assert result["needs_overlay"]
        assert len(result["overlays"]) == 2
        # bootstrap → OVERLAY_LOAD 0
        assert decode(result["bootstrap"][-1]).opcode == Opcode.OVERLAY_LOAD
        assert decode(result["bootstrap"][-1]).imm == 0
        # overlay 0 → OVERLAY_LOAD 1
        assert decode(result["overlays"][0]["instructions"][-1]).opcode == Opcode.OVERLAY_LOAD
        assert decode(result["overlays"][0]["instructions"][-1]).imm == 1
        # overlay 1 → HALT
        assert decode(result["overlays"][1]["instructions"][-1]).opcode == Opcode.HALT

    def test_small_program_no_overlay(self):
        """小程序不需要 overlay"""
        prog = [encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=42)),
                encode(Instruction(Opcode.HALT))]
        result = overlay_split_pass(prog, max_phase_size=4096)
        assert not result["needs_overlay"]
        assert result["bootstrap"] == prog
