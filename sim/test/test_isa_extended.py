"""ISA 扩展测试: 非法指令处理 (Step 1.6)

验证:
- 非法opcode解码为RESERVED
- 非法指令不改变Sequencer状态
- 非法指令后恢复正常执行
"""
import random

import pytest
from sim.isa import Opcode, Instruction, encode, decode
from sim.sequencer import Sequencer

pytestmark = pytest.mark.smoke


# --- 辅助 ---

# 所有有效opcode值(含RESERVED哨兵)
_VALID_OPCODES = frozenset(op.value for op in Opcode)
# 真正的非法opcode(6-bit范围中不在Opcode枚举内的值)
_ILLEGAL_OPCODES = sorted(set(range(64)) - _VALID_OPCODES)


def _make_illegal_word(opcode_val: int, dst=0, src1=0, src2=0, imm=0) -> int:
    """用非法opcode构造32-bit指令字"""
    return ((opcode_val & 0x3F) << 26 |
            (dst & 0xF) << 22 |
            (src1 & 0xF) << 18 |
            (src2 & 0xF) << 14 |
            (imm & 0x3FFF))


def _make_word(opcode, dst=0, src1=0, src2=0, imm=0) -> int:
    return encode(Instruction(opcode=opcode, dst=dst, src1=src1, src2=src2, imm=imm))


# === Step 1.6: 非法指令处理 ===

class TestIllegalOpcodeFuzzing:
    """test_illegal_opcode_fuzzing: >=1000个随机32-bit值, 非法opcode解码为RESERVED"""

    def test_illegal_opcode_fuzzing(self):
        """生成>=1000个随机32-bit值, 对所有非法opcode验证decode返回RESERVED"""
        rng = random.Random(20260322)
        count = 0

        for _ in range(2000):
            # 随机选择一个非法opcode
            illegal_op = rng.choice(_ILLEGAL_OPCODES)
            # 随机填充其余字段
            random_bits = rng.randint(0, (1 << 26) - 1)
            word = (illegal_op << 26) | random_bits

            inst = decode(word)
            assert inst.opcode == Opcode.RESERVED, (
                f"非法opcode {illegal_op:#04x} 应解码为RESERVED, "
                f"实际得到 {inst.opcode.name} (word=0x{word:08X})"
            )
            count += 1

        assert count >= 1000, f"至少需要1000个测试用例, 实际{count}"

    def test_all_illegal_opcodes_covered(self):
        """确保每个非法opcode值都能正确解码为RESERVED"""
        for illegal_op in _ILLEGAL_OPCODES:
            word = illegal_op << 26
            inst = decode(word)
            assert inst.opcode == Opcode.RESERVED, (
                f"opcode {illegal_op:#04x} 应为RESERVED, 实际 {inst.opcode.name}"
            )

    def test_illegal_opcode_preserves_fields(self):
        """非法opcode解码时, 其他字段(dst/src1/src2/imm)仍正确提取"""
        for illegal_op in _ILLEGAL_OPCODES[:5]:  # 取前5个验证即可
            word = _make_illegal_word(illegal_op, dst=15, src1=7, src2=3, imm=0x2ABC)
            inst = decode(word)
            assert inst.opcode == Opcode.RESERVED
            assert inst.dst == 15
            assert inst.src1 == 7
            assert inst.src2 == 3
            assert inst.imm == 0x2ABC


class TestIllegalNoStateChange:
    """test_illegal_no_state_change: 非法指令执行后寄存器/PC/状态机不变"""

    def test_illegal_no_state_change(self):
        """非法指令应设置error_illegal_inst并halt, 但不改变寄存器内容"""
        seq = Sequencer()
        # 先设置一些寄存器值
        seq.regs[1] = 42
        seq.regs[2] = -100
        seq.regs[3] = 8191

        # 记录执行前状态
        regs_before = list(seq.regs)

        # 加载非法指令
        illegal_word = _make_illegal_word(_ILLEGAL_OPCODES[0])
        seq.load_program([illegal_word])

        seq.step()

        # 验证寄存器不变
        assert seq.regs[1:] == regs_before[1:], "非法指令不应改变寄存器"
        # 验证错误标志
        assert seq.error_illegal_inst is True, "应设置 error_illegal_inst"
        assert seq.halted is True, "非法指令应导致 halt"

    def test_illegal_halts_immediately(self):
        """非法指令后后续合法指令不执行(因为已halt)"""
        seq = Sequencer()
        illegal_word = _make_illegal_word(_ILLEGAL_OPCODES[0])
        seq.load_program([
            illegal_word,
            _make_word(Opcode.LOAD_IMM, dst=1, imm=999),
            _make_word(Opcode.HALT),
        ])

        seq.run(max_cycles=10)

        assert seq.halted is True
        assert seq.error_illegal_inst is True
        assert seq.regs[1] == 0, "HALT后不应执行后续LOAD_IMM"
        assert seq.pc == 1, "PC应停在非法指令之后(pc已+1)"

    def test_illegal_multiple_opcodes_all_halt(self):
        """所有非法opcode都能正确触发halt"""
        for illegal_op in _ILLEGAL_OPCODES:
            seq = Sequencer()
            word = _make_illegal_word(illegal_op)
            seq.load_program([word, _make_word(Opcode.HALT)])
            seq.step()

            assert seq.halted is True, f"opcode {illegal_op:#04x} 应触发halt"
            assert seq.error_illegal_inst is True, f"opcode {illegal_op:#04x} 应设置error标志"


class TestRecoveryAfterIllegal:
    """test_recovery_after_illegal: 非法指令后reset继续执行合法指令, 验证正常工作"""

    def test_recovery_after_illegal(self):
        """非法指令halt后, reset并加载新程序, 验证正常工作"""
        seq = Sequencer()

        # 第一阶段: 执行非法指令导致halt
        illegal_word = _make_illegal_word(_ILLEGAL_OPCODES[0])
        seq.load_program([illegal_word])
        seq.run(max_cycles=10)
        assert seq.halted is True
        assert seq.error_illegal_inst is True

        # 第二阶段: reset后执行合法程序
        seq.reset()
        assert seq.halted is False
        assert seq.error_illegal_inst is False
        assert seq.pc == 0

        seq.load_program([
            _make_word(Opcode.LOAD_IMM, dst=1, imm=42),
            _make_word(Opcode.LOAD_IMM, dst=2, imm=58),
            _make_word(Opcode.ADD_R, dst=3, src1=1, src2=2),
            _make_word(Opcode.HALT),
        ])
        seq.run()

        assert seq.halted is True
        assert seq.error_illegal_inst is False
        assert seq.regs[1] == 42
        assert seq.regs[2] == 58
        assert seq.regs[3] == 100

    def test_recovery_preserves_iram(self):
        """reset不清空IRAM, 重新load_program后可正常运行"""
        seq = Sequencer()

        # 加载合法程序
        program = [
            _make_word(Opcode.LOAD_IMM, dst=1, imm=77),
            _make_word(Opcode.HALT),
        ]
        seq.load_program(program)

        # 模拟某次执行中遇到非法指令(直接设置状态)
        seq.error_illegal_inst = True
        seq.halted = True

        # reset后使用同一IRAM中的程序
        seq.reset()
        seq.run()

        assert seq.regs[1] == 77
        assert seq.halted is True
        assert seq.error_illegal_inst is False

    def test_recovery_multiple_rounds(self):
        """多轮: 非法→恢复→非法→恢复, 每次都正常工作"""
        seq = Sequencer()

        for round_idx in range(5):
            # 非法指令
            seq.reset()
            illegal_word = _make_illegal_word(_ILLEGAL_OPCODES[round_idx % len(_ILLEGAL_OPCODES)])
            seq.load_program([illegal_word])
            seq.run(max_cycles=5)
            assert seq.halted and seq.error_illegal_inst

            # 恢复
            seq.reset()
            val = 10 * (round_idx + 1)
            seq.load_program([
                _make_word(Opcode.LOAD_IMM, dst=1, imm=val),
                _make_word(Opcode.HALT),
            ])
            seq.run()
            assert seq.regs[1] == val, f"round {round_idx}: R1应为{val}, 实际{seq.regs[1]}"
            assert not seq.error_illegal_inst
