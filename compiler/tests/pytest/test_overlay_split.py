"""Overlay Split Pass 测试"""
import pytest
from sim.isa import Opcode, Instruction, encode, decode
from sim.sequencer import Sequencer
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


class TestOverlaySplitE2E:
    """overlay_split → Sequencer 端到端执行测试"""

    @staticmethod
    def _run_with_overlay(result):
        """用 Sequencer 执行 overlay_split 的输出"""
        l1 = [0] * 1024

        def l1_read(addr):
            return l1[addr // 2]
        def l1_write(addr, val):
            l1[addr // 2] = val & 0xFFFF

        l2_segments = {}
        for ov in result["overlays"]:
            addr = 0x1000 + ov["overlay_id"] * 0x100
            l2_segments[addr] = ov["instructions"]

        def overlay_load_cb(l2_addr, length):
            return l2_segments.get(l2_addr, [0] * length)

        seq = Sequencer(callbacks={
            "l1_read_word": l1_read,
            "l1_write_word": l1_write,
            "overlay_load": overlay_load_cb,
        })
        seq.load_program(result["bootstrap"])
        for ov in result["overlays"]:
            addr = 0x1000 + ov["overlay_id"] * 0x100
            seq.overlay_table[ov["overlay_id"]] = {
                "l2_addr": addr,
                "length": len(ov["instructions"]),
            }
        seq.sp = 100
        seq.run()
        return seq, l1

    def test_split_execution_matches_unsplit(self):
        """切分后执行结果与不切分一致"""
        # 段 1: R3=10, HALT
        # 段 2: R4=20, HALT
        seg1 = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=10)),
            encode(Instruction(Opcode.HALT)),
        ]
        seg2 = [
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=20)),
            encode(Instruction(Opcode.HALT)),
        ]
        prog = seg1 + seg2

        result = overlay_split_pass(prog, max_phase_size=3)
        assert result["needs_overlay"]

        seq, _ = self._run_with_overlay(result)
        assert seq.halted
        assert seq._read_reg(3) == 10
        assert seq._read_reg(4) == 20

    def test_push_pop_across_overlay(self):
        """PUSH/POP 跨 overlay 段保持栈数据"""
        # 段 1: R5=42, PUSH R5, HALT
        # 段 2: LOAD_IMM R5 999 (破坏), POP R5 (恢复), HALT
        seg1 = [
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=42)),
            encode(Instruction(Opcode.PUSH, dst=5)),
            encode(Instruction(Opcode.HALT)),
        ]
        seg2 = [
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=999)),
            encode(Instruction(Opcode.POP, dst=5)),
            encode(Instruction(Opcode.HALT)),
        ]
        prog = seg1 + seg2

        result = overlay_split_pass(prog, max_phase_size=4)
        assert result["needs_overlay"]

        seq, _ = self._run_with_overlay(result)
        assert seq.halted
        assert seq._read_reg(5) == 42  # POP 跨 overlay 恢复原值
        assert seq.sp == 100           # PUSH + POP 平衡
