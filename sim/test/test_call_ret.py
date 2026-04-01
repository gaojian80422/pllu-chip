"""CALL/RET 子程序指令测试

测试 CALL(0x25) 和 RET(0x26) 两条新 ISA 指令的仿真器实现。
覆盖: 基本往返、嵌套调用、RAS 溢出/下溢、边界地址、与 LOOP 混合。
"""
import pytest
from sim.isa import Opcode, Instruction, encode
from sim.sequencer import Sequencer

pytestmark = pytest.mark.smoke


def _enc(opcode, **kw):
    return encode(Instruction(opcode, **kw))


class TestCallRetBasic:
    """基本 CALL + RET 往返"""

    def test_call_ret_roundtrip(self):
        """CALL 跳到子程序, RET 返回调用点下一条"""
        seq = Sequencer()
        # 主程序:
        #   0: CALL 100        -> 跳到 100, RAS 压入 PC+1=1
        #   1: LOAD_IMM R3, 42 -> RET 后回到这里
        #   2: HALT
        # 子程序 @100:
        #   100: LOAD_IMM R4, 99
        #   101: RET            -> 弹出 RAS, 跳回 PC=1
        seq.iram[0] = _enc(Opcode.CALL, imm=100)
        seq.iram[1] = _enc(Opcode.LOAD_IMM, dst=3, imm=42)
        seq.iram[2] = _enc(Opcode.HALT)
        seq.iram[100] = _enc(Opcode.LOAD_IMM, dst=4, imm=99)
        seq.iram[101] = _enc(Opcode.RET)

        seq.run(max_cycles=20)
        assert seq.halted
        assert seq.regs[3] == 42, f"RET 后应执行 iram[1], R3={seq.regs[3]}"
        assert seq.regs[4] == 99, f"子程序应设 R4=99, R4={seq.regs[4]}"

    def test_call_to_address_zero(self):
        """CALL 目标地址 0"""
        seq = Sequencer()
        # 主程序从 PC=10 开始
        seq.iram[10] = _enc(Opcode.CALL, imm=0)
        seq.iram[11] = _enc(Opcode.HALT)
        # 子程序 @0
        seq.iram[0] = _enc(Opcode.LOAD_IMM, dst=3, imm=7)
        seq.iram[1] = _enc(Opcode.RET)

        seq.pc = 10
        seq.run(max_cycles=20)
        assert seq.halted
        assert seq.regs[3] == 7

    def test_call_to_max_address(self):
        """CALL 目标地址 1023 (IRAM 最大)"""
        seq = Sequencer()
        seq.iram[0] = _enc(Opcode.CALL, imm=1023)
        seq.iram[1] = _enc(Opcode.LOAD_IMM, dst=5, imm=55)
        seq.iram[2] = _enc(Opcode.HALT)
        seq.iram[1023] = _enc(Opcode.RET)

        seq.run(max_cycles=20)
        assert seq.halted
        assert seq.regs[5] == 55

    def test_call_preserves_registers(self):
        """CALL/RET 不破坏寄存器"""
        seq = Sequencer()
        seq.iram[0] = _enc(Opcode.LOAD_IMM, dst=3, imm=111)
        seq.iram[1] = _enc(Opcode.LOAD_IMM, dst=4, imm=222)
        seq.iram[2] = _enc(Opcode.CALL, imm=100)
        seq.iram[3] = _enc(Opcode.HALT)
        seq.iram[100] = _enc(Opcode.RET)

        seq.run(max_cycles=20)
        assert seq.regs[3] == 111
        assert seq.regs[4] == 222


class TestCallRetNested:
    """嵌套 CALL 测试"""

    def test_nested_2_levels(self):
        """2 层嵌套 CALL"""
        seq = Sequencer()
        # main -> sub_a -> sub_b -> ret -> ret -> main continues
        seq.iram[0] = _enc(Opcode.CALL, imm=100)  # call sub_a
        seq.iram[1] = _enc(Opcode.LOAD_IMM, dst=3, imm=1)
        seq.iram[2] = _enc(Opcode.HALT)
        # sub_a @100
        seq.iram[100] = _enc(Opcode.LOAD_IMM, dst=4, imm=2)
        seq.iram[101] = _enc(Opcode.CALL, imm=200)  # call sub_b
        seq.iram[102] = _enc(Opcode.RET)
        # sub_b @200
        seq.iram[200] = _enc(Opcode.LOAD_IMM, dst=5, imm=3)
        seq.iram[201] = _enc(Opcode.RET)

        seq.run(max_cycles=30)
        assert seq.halted
        assert seq.regs[3] == 1, "main 后续应执行"
        assert seq.regs[4] == 2, "sub_a 应执行"
        assert seq.regs[5] == 3, "sub_b 应执行"

    def test_nested_3_levels(self):
        """3 层嵌套 CALL"""
        seq = Sequencer()
        seq.iram[0] = _enc(Opcode.CALL, imm=100)
        seq.iram[1] = _enc(Opcode.HALT)
        # level 1
        seq.iram[100] = _enc(Opcode.CALL, imm=200)
        seq.iram[101] = _enc(Opcode.RET)
        # level 2
        seq.iram[200] = _enc(Opcode.CALL, imm=300)
        seq.iram[201] = _enc(Opcode.RET)
        # level 3
        seq.iram[300] = _enc(Opcode.LOAD_IMM, dst=3, imm=333)
        seq.iram[301] = _enc(Opcode.RET)

        seq.run(max_cycles=40)
        assert seq.halted
        assert seq.regs[3] == 333

    def test_nested_4_levels_max(self):
        """4 层嵌套 (RAS 满但不溢出)"""
        seq = Sequencer()
        seq.iram[0] = _enc(Opcode.CALL, imm=100)
        seq.iram[1] = _enc(Opcode.HALT)
        seq.iram[100] = _enc(Opcode.CALL, imm=200)
        seq.iram[101] = _enc(Opcode.RET)
        seq.iram[200] = _enc(Opcode.CALL, imm=300)
        seq.iram[201] = _enc(Opcode.RET)
        seq.iram[300] = _enc(Opcode.CALL, imm=400)
        seq.iram[301] = _enc(Opcode.RET)
        seq.iram[400] = _enc(Opcode.LOAD_IMM, dst=6, imm=444)
        seq.iram[401] = _enc(Opcode.RET)

        seq.run(max_cycles=50)
        assert seq.halted
        assert not seq.error_illegal_inst, "4 层不应报错"
        assert seq.regs[6] == 444


class TestCallRetErrors:
    """RAS 溢出/下溢错误"""

    def test_ras_overflow(self):
        """第 5 层 CALL 触发 RAS 溢出 error"""
        seq = Sequencer()
        seq.iram[0] = _enc(Opcode.CALL, imm=100)
        seq.iram[1] = _enc(Opcode.HALT)
        seq.iram[100] = _enc(Opcode.CALL, imm=200)
        seq.iram[101] = _enc(Opcode.RET)
        seq.iram[200] = _enc(Opcode.CALL, imm=300)
        seq.iram[201] = _enc(Opcode.RET)
        seq.iram[300] = _enc(Opcode.CALL, imm=400)
        seq.iram[301] = _enc(Opcode.RET)
        # 第 5 层: RAS 已满 (depth=4), 应 error
        seq.iram[400] = _enc(Opcode.CALL, imm=500)
        seq.iram[401] = _enc(Opcode.RET)
        seq.iram[500] = _enc(Opcode.RET)

        seq.run(max_cycles=50)
        assert seq.halted
        assert seq.error_illegal_inst, "第 5 层 CALL 应触发 RAS overflow"

    def test_ret_empty_ras(self):
        """RAS 为空时 RET 触发 error"""
        seq = Sequencer()
        seq.iram[0] = _enc(Opcode.RET)

        seq.run(max_cycles=5)
        assert seq.halted
        assert seq.error_illegal_inst, "空 RAS RET 应触发 error"

    def test_extra_ret_after_return(self):
        """正常返回后多一个 RET 触发 error"""
        seq = Sequencer()
        seq.iram[0] = _enc(Opcode.CALL, imm=100)
        seq.iram[1] = _enc(Opcode.RET)  # 此时 RAS 为空
        seq.iram[100] = _enc(Opcode.RET)

        seq.run(max_cycles=20)
        assert seq.halted
        assert seq.error_illegal_inst


class TestCallRetWithLoop:
    """CALL/RET 与硬件循环混合"""

    def test_call_inside_loop(self):
        """循环内调用子程序"""
        seq = Sequencer()
        # R3 用作累加器
        seq.iram[0] = _enc(Opcode.LOAD_IMM, dst=3, imm=0)
        seq.iram[1] = _enc(Opcode.LOOP_START, imm=3)  # 循环 3 次
        seq.iram[2] = _enc(Opcode.CALL, imm=100)       # 每次调用 add_one
        seq.iram[3] = _enc(Opcode.LOOP_END)
        seq.iram[4] = _enc(Opcode.HALT)
        # sub: add_one — R3 += 1
        seq.iram[100] = _enc(Opcode.LOAD_IMM, dst=4, imm=1)
        seq.iram[101] = _enc(Opcode.ADD_R, dst=3, src1=3, src2=4)
        seq.iram[102] = _enc(Opcode.RET)

        seq.run(max_cycles=50)
        assert seq.halted
        assert seq.regs[3] == 3, f"循环 3 次各 +1, R3 应=3, 实际={seq.regs[3]}"

    def test_loop_inside_subroutine(self):
        """子程序内使用循环"""
        seq = Sequencer()
        seq.iram[0] = _enc(Opcode.LOAD_IMM, dst=3, imm=0)
        seq.iram[1] = _enc(Opcode.CALL, imm=100)
        seq.iram[2] = _enc(Opcode.HALT)
        # sub: sum 1..5
        seq.iram[100] = _enc(Opcode.LOAD_IMM, dst=4, imm=1)
        seq.iram[101] = _enc(Opcode.LOOP_START, imm=5)
        seq.iram[102] = _enc(Opcode.ADD_R, dst=3, src1=3, src2=4)
        seq.iram[103] = _enc(Opcode.LOOP_END)
        seq.iram[104] = _enc(Opcode.RET)

        seq.run(max_cycles=50)
        assert seq.halted
        assert seq.regs[3] == 5, f"子程序循环 5 次 +1, R3 应=5, 实际={seq.regs[3]}"

    def test_multiple_calls_same_subroutine(self):
        """同一子程序被多次调用"""
        seq = Sequencer()
        seq.iram[0] = _enc(Opcode.LOAD_IMM, dst=3, imm=0)
        seq.iram[1] = _enc(Opcode.CALL, imm=100)  # 第 1 次
        seq.iram[2] = _enc(Opcode.CALL, imm=100)  # 第 2 次
        seq.iram[3] = _enc(Opcode.CALL, imm=100)  # 第 3 次
        seq.iram[4] = _enc(Opcode.HALT)
        # sub: R3 += 10
        seq.iram[100] = _enc(Opcode.LOAD_IMM, dst=4, imm=10)
        seq.iram[101] = _enc(Opcode.ADD_R, dst=3, src1=3, src2=4)
        seq.iram[102] = _enc(Opcode.RET)

        seq.run(max_cycles=40)
        assert seq.halted
        assert seq.regs[3] == 30, f"3 次调用各 +10, R3 应=30, 实际={seq.regs[3]}"


class TestCallRetReset:
    """CALL/RET 与 reset 交互"""

    def test_reset_clears_ras(self):
        """reset 后 RAS 为空"""
        seq = Sequencer()
        seq.iram[0] = _enc(Opcode.CALL, imm=100)
        seq.iram[1] = _enc(Opcode.HALT)
        seq.iram[100] = _enc(Opcode.HALT)

        seq.run(max_cycles=10)
        assert len(seq.ras) == 1  # CALL 压入一个, 子程序 HALT 未 RET

        seq.reset()
        assert len(seq.ras) == 0, "reset 后 RAS 应为空"

    def test_ras_state_after_normal_execution(self):
        """正常 CALL+RET 后 RAS 为空"""
        seq = Sequencer()
        seq.iram[0] = _enc(Opcode.CALL, imm=100)
        seq.iram[1] = _enc(Opcode.HALT)
        seq.iram[100] = _enc(Opcode.RET)

        seq.run(max_cycles=10)
        assert seq.halted
        assert len(seq.ras) == 0, "CALL+RET 后 RAS 应为空"
