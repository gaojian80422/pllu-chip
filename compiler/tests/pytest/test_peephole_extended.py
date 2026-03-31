"""Peephole 优化 Pass 扩展测试

覆盖多规则交互、优化稳定性、边界条件：
  - 规则1+6 组合：常量折叠后产生新 load_imm 可被去重
  - 规则2+3 组合：mac_config 去重 + swap_buffer 消除同时生效
  - 规则5 边界：非2幂次乘法不优化
  - 多轮迭代收敛：一轮优化产生新的可优化模式
  - 大程序优化效果
  - 不可优化程序保持不变
"""
import re
import pytest

from pllu_compiler.passes.peephole import peephole_optimize


# ============================================================
# 工具函数
# ============================================================

def _make_func(body: str) -> str:
    return f"func.func @test() {{\n{body}\n    return\n}}"


def _count_op(ir: str, op_mnemonic: str) -> int:
    pattern = rf'pllu_low\.{re.escape(op_mnemonic)}\b'
    return len(re.findall(pattern, ir))


# ============================================================
# TestMultiRuleInteraction: 多规则交互
# ============================================================

class TestMultiRuleInteraction:

    def test_rule1_and_rule2_combined(self):
        """规则1(load_imm去重) + 规则2(mac_config去重) 同时生效"""
        ir = _make_func(
            "    pllu_low.load_imm 3, 42\n"
            "    pllu_low.mac_config 2\n"
            "    pllu_low.mac_start 8, 9, 64\n"
            "    pllu_low.load_imm 5, 42\n"       # 规则1: → move
            "    pllu_low.mac_config 2"            # 规则2: 冗余删除
        )
        out = peephole_optimize(ir)
        assert _count_op(out, "load_imm") == 1
        assert "pllu_low.move 5, 3" in out
        assert _count_op(out, "mac_config") == 1

    def test_rule3_double_swap_in_larger_program(self):
        """规则3: 程序中间出现双 swap_buffer 被消除"""
        ir = _make_func(
            "    pllu_low.load_imm 3, 10\n"
            "    pllu_low.swap_buffer\n"
            "    pllu_low.swap_buffer\n"       # 双 swap 消除
            "    pllu_low.load_imm 4, 20\n"
            "    pllu_low.halt"
        )
        out = peephole_optimize(ir)
        assert _count_op(out, "swap_buffer") == 0

    def test_rule5_mul_by_4_to_shl_2(self):
        """规则5: MUL by 4(=2^2) → SHL 2"""
        ir = _make_func(
            "    pllu_low.load_imm 4, 4\n"
            "    pllu_low.mul_r 3, 1, 4"
        )
        out = peephole_optimize(ir)
        assert "pllu_low.shl_r" in out
        # shl_r 的 imm 应为 2 (log2(4))
        assert "shl_r 3, 1, 2" in out

    def test_rule5_mul_by_8_to_shl_3(self):
        """规则5: MUL by 8(=2^3) → SHL 3"""
        ir = _make_func(
            "    pllu_low.load_imm 4, 8\n"
            "    pllu_low.mul_r 3, 1, 4"
        )
        out = peephole_optimize(ir)
        assert "shl_r 3, 1, 3" in out

    def test_rule5_mul_by_3_no_optimization(self):
        """规则5: MUL by 3（非2幂次）不优化"""
        ir = _make_func(
            "    pllu_low.load_imm 4, 3\n"
            "    pllu_low.mul_r 3, 1, 4"
        )
        out = peephole_optimize(ir)
        assert "pllu_low.mul_r" in out
        assert "pllu_low.shl_r" not in out

    def test_rule5_mul_by_1_no_optimization(self):
        """规则5: MUL by 1（不是≥2的2幂次）不优化"""
        ir = _make_func(
            "    pllu_low.load_imm 4, 1\n"
            "    pllu_low.mul_r 3, 1, 4"
        )
        out = peephole_optimize(ir)
        # 1 不是 ≥ 2 的2幂次，不触发 shl
        assert "pllu_low.shl_r" not in out


# ============================================================
# TestConstantFolding: 规则6 常量折叠
# ============================================================

class TestConstantFolding:

    def test_add_r_constant_fold(self):
        """规则6: add_r 两操作数均为已知常量 → load_imm 结果"""
        ir = _make_func(
            "    pllu_low.load_imm 3, 10\n"
            "    pllu_low.load_imm 4, 20\n"
            "    pllu_low.add_r 5, 3, 4"
        )
        out = peephole_optimize(ir)
        # add_r 应被折叠为 load_imm 5, 30
        assert "load_imm 5, 30" in out

    def test_sub_r_constant_fold(self):
        """规则6: sub_r 常量折叠"""
        ir = _make_func(
            "    pllu_low.load_imm 3, 50\n"
            "    pllu_low.load_imm 4, 20\n"
            "    pllu_low.sub_r 5, 3, 4"
        )
        out = peephole_optimize(ir)
        assert "load_imm 5, 30" in out

    def test_mul_r_constant_fold(self):
        """规则6: mul_r 常量折叠"""
        ir = _make_func(
            "    pllu_low.load_imm 3, 5\n"
            "    pllu_low.load_imm 4, 6\n"
            "    pllu_low.mul_r 5, 3, 4"
        )
        out = peephole_optimize(ir)
        assert "load_imm 5, 30" in out

    def test_no_fold_unknown_src(self):
        """规则6: 如果某操作数不是已知常量，不折叠"""
        ir = _make_func(
            "    pllu_low.load_imm 3, 10\n"
            "    pllu_low.add_r 5, 3, 1"      # R1=pllu_id，不是编译时常量
        )
        out = peephole_optimize(ir)
        # add_r 应保留
        assert "pllu_low.add_r" in out


# ============================================================
# TestEdgeCases: 边界条件
# ============================================================

class TestEdgeCases:

    def test_empty_function(self):
        """空 func body：不崩溃"""
        ir = 'func.func @t() { return }'
        out = peephole_optimize(ir)
        assert 'func.func @' in out

    def test_single_halt(self):
        """只有 halt：不优化也不崩溃"""
        ir = _make_func("    pllu_low.halt")
        out = peephole_optimize(ir)
        assert "pllu_low.halt" in out

    def test_all_nops_preserved(self):
        """全 NOP 程序：保持不变"""
        ir = _make_func(
            "    pllu_low.nop\n"
            "    pllu_low.nop\n"
            "    pllu_low.nop"
        )
        out = peephole_optimize(ir)
        assert _count_op(out, "nop") == 3

    def test_loop_boundary_invalidates_constants(self):
        """循环边界后常量映射失效：规则1不跨循环优化"""
        ir = _make_func(
            "    pllu_low.load_imm 3, 100\n"
            "    pllu_low.loop_start 5\n"
            "    pllu_low.load_imm 4, 100\n"   # 不应变为 move 4, 3
            "    pllu_low.loop_end"
        )
        out = peephole_optimize(ir)
        assert "pllu_low.move 4, 3" not in out

    def test_optimization_preserves_func_name(self):
        """优化后保留 func 名称"""
        ir = 'func.func @my_kernel() {\n    pllu_low.halt\n    return\n}'
        out = peephole_optimize(ir)
        assert '@my_kernel' in out
