"""CALL/RET 扩展测试

在 test_call_ret.py 的 15 个基础测试之上，补充 15 个更深层场景:
- CALL/RET 与算术运算交互
- 分支 + CALL 混合
- 循环 + CALL 深度交互
- 压力与边界条件
- 确定性与正确性验证
"""
import pytest
from sim.isa import Opcode, Instruction, encode
from sim.sequencer import Sequencer

pytestmark = pytest.mark.smoke


def _enc(opcode, **kw):
    return encode(Instruction(opcode, **kw))


# ============================================================
# CALL/RET 与算术运算交互
# ============================================================

class TestCallRetArithmetic:
    """CALL/RET 与寄存器算术组合"""

    def test_call_accumulate(self):
        """子程序累加: 调用 3 次 add_ten, R3 应累加到 30"""
        seq = Sequencer()
        # 主程序
        seq.iram[0] = _enc(Opcode.LOAD_IMM, dst=3, imm=0)   # R3 = 0
        seq.iram[1] = _enc(Opcode.CALL, imm=100)             # 第 1 次 +10
        seq.iram[2] = _enc(Opcode.CALL, imm=100)             # 第 2 次 +10
        seq.iram[3] = _enc(Opcode.CALL, imm=100)             # 第 3 次 +10
        seq.iram[4] = _enc(Opcode.HALT)
        # 子程序 add_ten @100: R3 += 10
        seq.iram[100] = _enc(Opcode.LOAD_IMM, dst=4, imm=10)
        seq.iram[101] = _enc(Opcode.ADD_R, dst=3, src1=3, src2=4)
        seq.iram[102] = _enc(Opcode.RET)

        seq.run(max_cycles=40)
        assert seq.halted
        assert seq.regs[3] == 30, f"3 次调用各 +10, R3 应=30, 实际={seq.regs[3]}"

    def test_call_different_subroutines(self):
        """依次调用两个不同子程序, 各自设置不同寄存器"""
        seq = Sequencer()
        # 主程序
        seq.iram[0] = _enc(Opcode.CALL, imm=100)   # sub_a: 设 R3
        seq.iram[1] = _enc(Opcode.CALL, imm=200)   # sub_b: 设 R4
        seq.iram[2] = _enc(Opcode.HALT)
        # sub_a @100: R3 = 77
        seq.iram[100] = _enc(Opcode.LOAD_IMM, dst=3, imm=77)
        seq.iram[101] = _enc(Opcode.RET)
        # sub_b @200: R4 = 88
        seq.iram[200] = _enc(Opcode.LOAD_IMM, dst=4, imm=88)
        seq.iram[201] = _enc(Opcode.RET)

        seq.run(max_cycles=20)
        assert seq.halted
        assert seq.regs[3] == 77, f"sub_a 应设 R3=77, 实际={seq.regs[3]}"
        assert seq.regs[4] == 88, f"sub_b 应设 R4=88, 实际={seq.regs[4]}"

    def test_subroutine_modifies_register(self):
        """子程序修改 R5, 调用者验证修改生效"""
        seq = Sequencer()
        # 主程序: R5 = 10, 调用 sub_double 将 R5 *= 2
        seq.iram[0] = _enc(Opcode.LOAD_IMM, dst=5, imm=10)
        seq.iram[1] = _enc(Opcode.CALL, imm=100)
        seq.iram[2] = _enc(Opcode.HALT)
        # sub_double @100: R5 = R5 + R5
        seq.iram[100] = _enc(Opcode.ADD_R, dst=5, src1=5, src2=5)
        seq.iram[101] = _enc(Opcode.RET)

        seq.run(max_cycles=20)
        assert seq.halted
        assert seq.regs[5] == 20, f"R5 应从 10 变为 20, 实际={seq.regs[5]}"


# ============================================================
# 分支 + CALL 混合
# ============================================================

class TestCallRetBranching:
    """分支指令与 CALL/RET 交互"""

    def test_branch_then_call(self):
        """BRANCH 跳转后执行 CALL → RET → 继续"""
        seq = Sequencer()
        # 0: BRANCH +3 → 跳到 PC=0+3=3
        # 1: (被跳过)
        # 2: (被跳过)
        # 3: CALL 200
        # 4: HALT
        seq.iram[0] = _enc(Opcode.BRANCH, imm=3)   # PC+3 → addr 3
        seq.iram[1] = _enc(Opcode.LOAD_IMM, dst=6, imm=999)  # 不应执行
        seq.iram[2] = _enc(Opcode.HALT)                        # 不应执行
        seq.iram[3] = _enc(Opcode.CALL, imm=200)
        seq.iram[4] = _enc(Opcode.HALT)
        # sub @200: R3 = 50
        seq.iram[200] = _enc(Opcode.LOAD_IMM, dst=3, imm=50)
        seq.iram[201] = _enc(Opcode.RET)

        seq.run(max_cycles=20)
        assert seq.halted
        assert seq.regs[3] == 50, f"子程序应设 R3=50, 实际={seq.regs[3]}"
        assert seq.regs[6] == 0, "跳过的指令不应执行, R6 应为 0"

    def test_call_then_branch(self):
        """子程序内部使用 BRANCH 跳转, 最终 RET 返回"""
        seq = Sequencer()
        # 主程序
        seq.iram[0] = _enc(Opcode.CALL, imm=100)
        seq.iram[1] = _enc(Opcode.HALT)
        # sub @100: BRANCH +2 跳过一条, 然后设置 R3 后 RET
        seq.iram[100] = _enc(Opcode.BRANCH, imm=2)     # 跳到 102
        seq.iram[101] = _enc(Opcode.LOAD_IMM, dst=6, imm=999)  # 被跳过
        seq.iram[102] = _enc(Opcode.LOAD_IMM, dst=3, imm=33)
        seq.iram[103] = _enc(Opcode.RET)

        seq.run(max_cycles=20)
        assert seq.halted
        assert seq.regs[3] == 33, f"R3 应=33, 实际={seq.regs[3]}"
        assert seq.regs[6] == 0, "被跳过的指令不应执行"

    def test_branch_if_call(self):
        """条件分支跳过 CALL: R7=0 时不调用, R7!=0 时调用"""
        seq = Sequencer()
        # --- 第一次运行: R7=0, 跳过 CALL ---
        # 0: LOAD_IMM R7, 0
        # 1: BRANCH_IF R7, +2  → R7==0 不跳, 继续到 2
        # 2: CALL 200           → 执行 CALL
        # 3: HALT
        # 但我们要测 "跳过 CALL" 的情况:
        # 方案: R7=0 → 不跳 → 执行 CALL (BRANCH_IF 是 !=0 才跳)
        # 所以用 R7=0 不跳过, R7=1 跳过
        #
        # 改为: 用 BRANCH_IF 跳过 CALL
        # 0: LOAD_IMM R7, 1
        # 1: BRANCH_IF R7, +2   → R7!=0, 跳到 PC=1+2=3
        # 2: CALL 200            → 被跳过
        # 3: HALT
        seq.iram[0] = _enc(Opcode.LOAD_IMM, dst=7, imm=1)
        seq.iram[1] = _enc(Opcode.BRANCH_IF, src1=7, imm=2)  # 跳到 3
        seq.iram[2] = _enc(Opcode.CALL, imm=200)
        seq.iram[3] = _enc(Opcode.HALT)
        seq.iram[200] = _enc(Opcode.LOAD_IMM, dst=3, imm=55)
        seq.iram[201] = _enc(Opcode.RET)

        seq.run(max_cycles=20)
        assert seq.halted
        assert seq.regs[3] == 0, f"CALL 应被跳过, R3 应=0, 实际={seq.regs[3]}"

        # --- 第二次运行: R7=0, 不跳过, CALL 执行 ---
        seq.reset()
        seq.iram[0] = _enc(Opcode.LOAD_IMM, dst=7, imm=0)
        # 其余 iram 不变
        seq.run(max_cycles=20)
        assert seq.halted
        assert seq.regs[3] == 55, f"CALL 应执行, R3 应=55, 实际={seq.regs[3]}"


# ============================================================
# 循环 + CALL 深度交互
# ============================================================

class TestCallRetLoopDeep:
    """循环与 CALL/RET 的更复杂组合"""

    def test_call_in_loop_accumulate(self):
        """循环中调用子程序累加: 5 次 ×7 = 35"""
        seq = Sequencer()
        seq.iram[0] = _enc(Opcode.LOAD_IMM, dst=3, imm=0)   # R3 = 0 (累加器)
        seq.iram[1] = _enc(Opcode.LOOP_START, imm=5)         # 循环 5 次
        seq.iram[2] = _enc(Opcode.CALL, imm=100)             # 每次 +7
        seq.iram[3] = _enc(Opcode.LOOP_END)
        seq.iram[4] = _enc(Opcode.HALT)
        # sub @100: R3 += 7
        seq.iram[100] = _enc(Opcode.LOAD_IMM, dst=4, imm=7)
        seq.iram[101] = _enc(Opcode.ADD_R, dst=3, src1=3, src2=4)
        seq.iram[102] = _enc(Opcode.RET)

        seq.run(max_cycles=80)
        assert seq.halted
        assert seq.regs[3] == 35, f"5×7=35, R3 应=35, 实际={seq.regs[3]}"

    def test_nested_loop_with_call(self):
        """嵌套循环 + CALL: 外层 2 次 × 内层 3 次 × sub(+1) = 6"""
        seq = Sequencer()
        seq.iram[0] = _enc(Opcode.LOAD_IMM, dst=3, imm=0)   # R3 = 0
        seq.iram[1] = _enc(Opcode.LOOP_START, imm=2)         # 外层 2 次
        seq.iram[2] = _enc(Opcode.LOOP_START, imm=3)         # 内层 3 次
        seq.iram[3] = _enc(Opcode.CALL, imm=100)
        seq.iram[4] = _enc(Opcode.LOOP_END)                  # 内层结束
        seq.iram[5] = _enc(Opcode.LOOP_END)                  # 外层结束
        seq.iram[6] = _enc(Opcode.HALT)
        # sub @100: R3 += 1
        seq.iram[100] = _enc(Opcode.LOAD_IMM, dst=4, imm=1)
        seq.iram[101] = _enc(Opcode.ADD_R, dst=3, src1=3, src2=4)
        seq.iram[102] = _enc(Opcode.RET)

        seq.run(max_cycles=120)
        assert seq.halted
        assert seq.regs[3] == 6, f"2×3×(+1)=6, R3 应=6, 实际={seq.regs[3]}"

    def test_subroutine_with_inner_loop(self):
        """子程序内含 LOOP: sub 内循环 4 次 +1 = 4"""
        seq = Sequencer()
        seq.iram[0] = _enc(Opcode.LOAD_IMM, dst=3, imm=0)
        seq.iram[1] = _enc(Opcode.CALL, imm=100)
        seq.iram[2] = _enc(Opcode.HALT)
        # sub @100: 循环 4 次 R3 += 1
        seq.iram[100] = _enc(Opcode.LOAD_IMM, dst=4, imm=1)
        seq.iram[101] = _enc(Opcode.LOOP_START, imm=4)
        seq.iram[102] = _enc(Opcode.ADD_R, dst=3, src1=3, src2=4)
        seq.iram[103] = _enc(Opcode.LOOP_END)
        seq.iram[104] = _enc(Opcode.RET)

        seq.run(max_cycles=60)
        assert seq.halted
        assert seq.regs[3] == 4, f"子程序内循环 4 次 +1, R3 应=4, 实际={seq.regs[3]}"


# ============================================================
# 压力与边界条件
# ============================================================

class TestCallRetStressBoundary:
    """压力与边界场景"""

    def test_call_at_end_of_iram(self):
        """从 IRAM 尾部 CALL, 子程序在低地址"""
        seq = Sequencer()
        # 主程序从 1020 开始
        seq.iram[1020] = _enc(Opcode.LOAD_IMM, dst=3, imm=0)
        seq.iram[1021] = _enc(Opcode.CALL, imm=10)   # 跳到低地址
        seq.iram[1022] = _enc(Opcode.HALT)
        # sub @10: R3 = 123
        seq.iram[10] = _enc(Opcode.LOAD_IMM, dst=3, imm=123)
        seq.iram[11] = _enc(Opcode.RET)

        seq.pc = 1020
        seq.run(max_cycles=20)
        assert seq.halted
        assert seq.regs[3] == 123, f"R3 应=123, 实际={seq.regs[3]}"

    def test_many_sequential_calls(self):
        """4 个顺序(非嵌套) CALL, 各调用不同子程序, 分别设不同寄存器"""
        seq = Sequencer()
        seq.iram[0] = _enc(Opcode.CALL, imm=100)   # sub_a → R3=11
        seq.iram[1] = _enc(Opcode.CALL, imm=200)   # sub_b → R4=22
        seq.iram[2] = _enc(Opcode.CALL, imm=300)   # sub_c → R5=33
        seq.iram[3] = _enc(Opcode.CALL, imm=400)   # sub_d → R6=44
        seq.iram[4] = _enc(Opcode.HALT)
        # sub_a
        seq.iram[100] = _enc(Opcode.LOAD_IMM, dst=3, imm=11)
        seq.iram[101] = _enc(Opcode.RET)
        # sub_b
        seq.iram[200] = _enc(Opcode.LOAD_IMM, dst=4, imm=22)
        seq.iram[201] = _enc(Opcode.RET)
        # sub_c
        seq.iram[300] = _enc(Opcode.LOAD_IMM, dst=5, imm=33)
        seq.iram[301] = _enc(Opcode.RET)
        # sub_d
        seq.iram[400] = _enc(Opcode.LOAD_IMM, dst=6, imm=44)
        seq.iram[401] = _enc(Opcode.RET)

        seq.run(max_cycles=40)
        assert seq.halted
        assert seq.regs[3] == 11
        assert seq.regs[4] == 22
        assert seq.regs[5] == 33
        assert seq.regs[6] == 44

    def test_call_ret_preserves_loop_state(self):
        """循环中 CALL/RET 不破坏循环计数器状态

        外层循环 3 次, 每次 CALL sub, sub 内不使用循环。
        验证循环正确迭代 3 次。
        """
        seq = Sequencer()
        seq.iram[0] = _enc(Opcode.LOAD_IMM, dst=3, imm=0)
        seq.iram[1] = _enc(Opcode.LOAD_IMM, dst=5, imm=0)   # R5 = 0 计数器
        seq.iram[2] = _enc(Opcode.LOAD_IMM, dst=6, imm=1)   # R6 = 1 (增量)
        seq.iram[3] = _enc(Opcode.LOOP_START, imm=3)
        seq.iram[4] = _enc(Opcode.ADD_R, dst=5, src1=5, src2=6)  # R5++ (在 CALL 前)
        seq.iram[5] = _enc(Opcode.CALL, imm=100)
        seq.iram[6] = _enc(Opcode.LOOP_END)
        seq.iram[7] = _enc(Opcode.HALT)
        # sub @100: R3 += 10
        seq.iram[100] = _enc(Opcode.LOAD_IMM, dst=4, imm=10)
        seq.iram[101] = _enc(Opcode.ADD_R, dst=3, src1=3, src2=4)
        seq.iram[102] = _enc(Opcode.RET)

        seq.run(max_cycles=80)
        assert seq.halted
        assert seq.regs[5] == 3, f"循环应执行 3 次, R5 应=3, 实际={seq.regs[5]}"
        assert seq.regs[3] == 30, f"3 次 ×10=30, R3 应=30, 实际={seq.regs[3]}"


# ============================================================
# 确定性与正确性验证
# ============================================================

class TestCallRetDeterminism:
    """CALL/RET 周期计数与复杂模式"""

    def test_call_ret_cycle_count(self):
        """验证简单 CALL/RET 的周期数

        程序:
          0: CALL 100       (1 周期)
          100: LOAD_IMM R3  (1 周期)
          101: RET          (1 周期)
          1: HALT           (1 周期)
        共 4 条指令 = 4 周期
        """
        seq = Sequencer()
        seq.iram[0] = _enc(Opcode.CALL, imm=100)
        seq.iram[1] = _enc(Opcode.HALT)
        seq.iram[100] = _enc(Opcode.LOAD_IMM, dst=3, imm=42)
        seq.iram[101] = _enc(Opcode.RET)

        seq.run(max_cycles=20)
        assert seq.halted
        assert seq.cycle_count == 4, f"应为 4 周期, 实际={seq.cycle_count}"

    def test_recursive_pattern(self):
        """模拟递归: CALL 自身 N 次, 递减计数器, 为 0 时 RET

        R3 = 3 (递归深度), R4 = 0 (累加器)
        sub @100:
          如果 R3 == 0 → RET
          R3 -= 1
          R4 += 1
          CALL 100    (递归)
          RET

        最终 R4 = 3, R3 = 0, 嵌套深度 = 3 (在 RAS 深度 4 之内)
        """
        seq = Sequencer()
        # 主程序
        seq.iram[0] = _enc(Opcode.LOAD_IMM, dst=3, imm=3)     # R3 = 3 (递归次数)
        seq.iram[1] = _enc(Opcode.LOAD_IMM, dst=4, imm=0)     # R4 = 0 (累加器)
        seq.iram[2] = _enc(Opcode.LOAD_IMM, dst=5, imm=1)     # R5 = 1 (常量)
        seq.iram[3] = _enc(Opcode.CALL, imm=100)               # 进入递归
        seq.iram[4] = _enc(Opcode.HALT)
        # 递归子程序 @100
        # 100: CMP_R R6, R3, R0, 1  → R6 = (R3 == 0) ? 1 : 0
        # 101: BRANCH_IF R6, +4     → 如果 R3==0, 跳到 105 (RET)
        # 102: SUB_R R3, R3, R5     → R3 -= 1
        # 103: ADD_R R4, R4, R5     → R4 += 1
        # 104: CALL 100             → 递归
        # 105: RET
        seq.iram[100] = _enc(Opcode.CMP_R, dst=6, src1=3, src2=0, imm=1)  # R6 = (R3 == R0)?
        seq.iram[101] = _enc(Opcode.BRANCH_IF, src1=6, imm=4)  # 若 R6!=0 → PC+4=105
        seq.iram[102] = _enc(Opcode.SUB_R, dst=3, src1=3, src2=5)
        seq.iram[103] = _enc(Opcode.ADD_R, dst=4, src1=4, src2=5)
        seq.iram[104] = _enc(Opcode.CALL, imm=100)
        seq.iram[105] = _enc(Opcode.RET)

        seq.run(max_cycles=200)
        assert seq.halted
        assert not seq.error_illegal_inst, "递归深度 3+1(主)=4, 不应溢出"
        assert seq.regs[3] == 0, f"递减到 0, R3 应=0, 实际={seq.regs[3]}"
        assert seq.regs[4] == 3, f"累加 3 次, R4 应=3, 实际={seq.regs[4]}"
        assert len(seq.ras) == 0, "所有 RET 完成后 RAS 应为空"

    def test_call_interleaved_with_computation(self):
        """模拟真实场景: 混合 CALL/RET/LOOP/算术

        场景: 计算 sum = (1+2+3) * 2
        - 主程序: 初始化, 循环 3 次调用 add_i 子程序 (R3 += R7)
        - add_i 子程序: R3 = R3 + R7, R7 += 1
        - 循环后调用 double 子程序: R3 = R3 * 2

        R7 从 1 开始:
          迭代1: R3 += 1 → R3=1, R7=2
          迭代2: R3 += 2 → R3=3, R7=3
          迭代3: R3 += 3 → R3=6, R7=4
        double: R3 = R3 + R3 = 12
        """
        seq = Sequencer()
        # 主程序
        seq.iram[0] = _enc(Opcode.LOAD_IMM, dst=3, imm=0)    # R3 = 0 (累加器)
        seq.iram[1] = _enc(Opcode.LOAD_IMM, dst=7, imm=1)    # R7 = 1 (递增值)
        seq.iram[2] = _enc(Opcode.LOAD_IMM, dst=8, imm=1)    # R8 = 1 (常量)
        seq.iram[3] = _enc(Opcode.LOOP_START, imm=3)          # 循环 3 次
        seq.iram[4] = _enc(Opcode.CALL, imm=100)              # add_i
        seq.iram[5] = _enc(Opcode.LOOP_END)
        seq.iram[6] = _enc(Opcode.CALL, imm=200)              # double
        seq.iram[7] = _enc(Opcode.HALT)
        # sub add_i @100: R3 += R7; R7 += 1
        seq.iram[100] = _enc(Opcode.ADD_R, dst=3, src1=3, src2=7)
        seq.iram[101] = _enc(Opcode.ADD_R, dst=7, src1=7, src2=8)
        seq.iram[102] = _enc(Opcode.RET)
        # sub double @200: R3 = R3 + R3
        seq.iram[200] = _enc(Opcode.ADD_R, dst=3, src1=3, src2=3)
        seq.iram[201] = _enc(Opcode.RET)

        seq.run(max_cycles=80)
        assert seq.halted
        assert seq.regs[3] == 12, f"(1+2+3)*2=12, R3 应=12, 实际={seq.regs[3]}"
        assert seq.regs[7] == 4, f"R7 递增 3 次: 1→4, 实际={seq.regs[7]}"
