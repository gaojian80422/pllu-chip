"""Peephole 优化 Pass 测试

覆盖全部 6 条优化规则，以及综合场景验证。
"""
import os
import sys
import re
import pytest

# conftest.py 已将 compiler/python 加入 sys.path
from pllu_compiler.passes.peephole import peephole_optimize

# ── bindings 可用性检查 ──────────────────────────────────────
_BINDINGS_DIR = os.path.abspath(
    os.path.join(os.path.dirname(__file__), '..', '..', 'build', 'lib', 'Bindings')
)

def _has_bindings() -> bool:
    if not os.path.isdir(_BINDINGS_DIR):
        return False
    so_files = [f for f in os.listdir(_BINDINGS_DIR) if f.startswith('pllu_mlir_ext')]
    return bool(so_files)


# ============================================================
# 工具函数
# ============================================================

def _count_op(ir: str, op_mnemonic: str) -> int:
    """统计 IR 中某助记符出现的行数（精确匹配 pllu_low.xxx）。"""
    pattern = rf'pllu_low\.{re.escape(op_mnemonic)}\b'
    return len(re.findall(pattern, ir))


def _make_func(body: str) -> str:
    """将 body 内容包裹为合法 func.func IR。"""
    return f"func.func @test() {{\n{body}\n    return\n}}"


# ============================================================
# 规则1: 重复 load_imm → move
# ============================================================

class TestRule1DuplicateLoadImm:

    def test_duplicate_load_imm_basic(self):
        """相同立即数的后一条 load_imm 替换为 move"""
        ir = _make_func(
            "    pllu_low.load_imm 3, 42\n"
            "    pllu_low.load_imm 5, 42"
        )
        out = peephole_optimize(ir)
        # 第一条 load_imm 保留，第二条变为 move
        assert _count_op(out, "load_imm") == 1
        assert "pllu_low.move 5, 3" in out

    def test_duplicate_load_imm_different_values(self):
        """不同立即数不优化"""
        ir = _make_func(
            "    pllu_low.load_imm 3, 10\n"
            "    pllu_low.load_imm 5, 20"
        )
        out = peephole_optimize(ir)
        # 两条都保留
        assert _count_op(out, "load_imm") == 2
        assert "pllu_low.move" not in out

    def test_duplicate_load_imm_three_times(self):
        """三条相同 load_imm，后两条均被优化"""
        ir = _make_func(
            "    pllu_low.load_imm 3, 99\n"
            "    pllu_low.load_imm 5, 99\n"
            "    pllu_low.load_imm 7, 99"
        )
        out = peephole_optimize(ir)
        # 只保留第一条 load_imm，后两条变为 move
        assert _count_op(out, "load_imm") == 1
        assert _count_op(out, "move") == 2

    def test_duplicate_load_imm_overwrite_in_between(self):
        """中间有写 R3 的指令，后续 load_imm 42 不能用 R3"""
        ir = _make_func(
            "    pllu_low.load_imm 3, 42\n"
            "    pllu_low.add_r 3, 3, 1\n"    # R3 被修改
            "    pllu_low.load_imm 5, 42"      # 不能替换为 move 3，因为 R3 已改变
        )
        out = peephole_optimize(ir)
        # 第三行的 load_imm 5, 42 应保留（或变为新的常量追踪源）
        # R3 被 add_r 覆写后，imm_to_reg[42] 应被清除
        # 所以 load_imm 5, 42 不应变成 move 5, 3
        assert "pllu_low.move 5, 3" not in out

    def test_duplicate_load_imm_same_dst_reassigned(self):
        """同一寄存器改装新常量后，旧常量映射必须失效。"""
        ir = _make_func(
            "    pllu_low.load_imm 12, 2320\n"
            "    pllu_low.load_imm 12, 1\n"
            "    pllu_low.load_imm 12, 2320"
        )
        out = peephole_optimize(ir)
        assert "pllu_low.move 12, 12" not in out
        assert _count_op(out, "load_imm") == 3

    def test_duplicate_load_imm_zero(self):
        """立即数为 0 也可以优化（R0 是零寄存器，但 load_imm 可以往其他寄存器写 0）"""
        ir = _make_func(
            "    pllu_low.load_imm 3, 0\n"
            "    pllu_low.load_imm 5, 0"
        )
        out = peephole_optimize(ir)
        assert _count_op(out, "load_imm") == 1
        assert "pllu_low.move 5, 3" in out

    def test_duplicate_load_imm_not_cross_loop_boundary(self):
        """跨 loop_start 不应把先前常量寄存器当成循环内恒值。"""
        ir = _make_func(
            "    pllu_low.load_imm 11, 0\n"
            "    pllu_low.loop_start 2\n"
            "    pllu_low.load_imm 12, 0\n"
            "    pllu_low.loop_end"
        )
        out = peephole_optimize(ir)
        assert "pllu_low.move 12, 11" not in out
        assert "pllu_low.load_imm 12, 0" in out


# ============================================================
# 规则2: 冗余 mac_config 消除
# ============================================================

class TestRule2RedundantMacConfig:

    def test_redundant_mac_config_same_value(self):
        """连续相同 mac_config，删除第二条"""
        ir = _make_func(
            "    pllu_low.mac_config 2\n"
            "    pllu_low.mac_start 8, 9, 64\n"
            "    pllu_low.mac_config 2"
        )
        out = peephole_optimize(ir)
        assert _count_op(out, "mac_config") == 1

    def test_redundant_mac_config_different_values(self):
        """不同 mac_config 值都保留"""
        ir = _make_func(
            "    pllu_low.mac_config 0\n"
            "    pllu_low.mac_start 8, 9, 64\n"
            "    pllu_low.mac_config 2"
        )
        out = peephole_optimize(ir)
        assert _count_op(out, "mac_config") == 2

    def test_redundant_mac_config_triple(self):
        """三条相同 mac_config，只保留第一条"""
        ir = _make_func(
            "    pllu_low.mac_config 1\n"
            "    pllu_low.mac_config 1\n"
            "    pllu_low.mac_config 1"
        )
        out = peephole_optimize(ir)
        assert _count_op(out, "mac_config") == 1

    def test_mac_config_changed_then_same(self):
        """mac_config 改变后再回到原值：保留改变后的两条"""
        ir = _make_func(
            "    pllu_low.mac_config 0\n"
            "    pllu_low.mac_config 2\n"   # 改变，保留
            "    pllu_low.mac_config 2"     # 与上条相同，删除
        )
        out = peephole_optimize(ir)
        assert _count_op(out, "mac_config") == 2
        # 确认保留了 0 和 2
        assert "mac_config 0" in out
        assert "mac_config 2" in out


# ============================================================
# 规则3: 双 swap_buffer 消除
# ============================================================

class TestRule3DoubleSwapBuffer:

    def test_double_swap_buffer_consecutive(self):
        """连续两条 swap_buffer 均删除"""
        ir = _make_func(
            "    pllu_low.swap_buffer\n"
            "    pllu_low.swap_buffer"
        )
        out = peephole_optimize(ir)
        assert _count_op(out, "swap_buffer") == 0

    def test_single_swap_buffer_preserved(self):
        """单条 swap_buffer 不变"""
        ir = _make_func(
            "    pllu_low.mac_start 8, 9, 64\n"
            "    pllu_low.swap_buffer\n"
            "    pllu_low.dma_wait"
        )
        out = peephole_optimize(ir)
        assert _count_op(out, "swap_buffer") == 1

    def test_triple_swap_buffer(self):
        """三条连续 swap_buffer：前两条消除，最后一条保留"""
        ir = _make_func(
            "    pllu_low.swap_buffer\n"
            "    pllu_low.swap_buffer\n"
            "    pllu_low.swap_buffer"
        )
        out = peephole_optimize(ir)
        # 三条→前两条消除，剩一条
        assert _count_op(out, "swap_buffer") == 1

    def test_four_swap_buffers(self):
        """四条连续 swap_buffer：全部消除"""
        ir = _make_func(
            "    pllu_low.swap_buffer\n"
            "    pllu_low.swap_buffer\n"
            "    pllu_low.swap_buffer\n"
            "    pllu_low.swap_buffer"
        )
        out = peephole_optimize(ir)
        assert _count_op(out, "swap_buffer") == 0

    def test_swap_buffer_with_instruction_between(self):
        """中间有其他指令，不消除"""
        ir = _make_func(
            "    pllu_low.swap_buffer\n"
            "    pllu_low.nop\n"
            "    pllu_low.swap_buffer"
        )
        out = peephole_optimize(ir)
        # 中间有 nop，两条 swap_buffer 不相邻，不消除
        assert _count_op(out, "swap_buffer") == 2


# ============================================================
# 规则4: vec_op ADD(x, R0) 识别标记
# ============================================================

class TestRule4VecAddZero:

    def test_vec_op_add_r0_preserved(self):
        """vec_op ADD(src, R0) 指令保留不变（Rule 4 仅标记，不修改指令）"""
        ir = _make_func(
            "    pllu_low.vec_op 5, 3, 0, 0"
        )
        out = peephole_optimize(ir)
        assert "pllu_low.vec_op 5, 3, 0, 0" in out

    def test_vec_op_add_nonzero_src2_not_marked(self):
        """src2 非零的 ADD 不标记"""
        ir = _make_func(
            "    pllu_low.vec_op 5, 3, 4, 0"
        )
        out = peephole_optimize(ir)
        # 不加 copy 注释
        assert "copy" not in out

    def test_vec_op_non_add_not_marked(self):
        """非 ADD op 不标记"""
        ir = _make_func(
            "    pllu_low.vec_op 5, 3, 0, 2"  # op=2 是 MUL
        )
        out = peephole_optimize(ir)
        assert "copy" not in out


# ============================================================
# 规则5: MUL by 2^n → SHL
# ============================================================

class TestRule5MulToShl:

    def test_mul_to_shl_basic(self):
        """MUL by 16(=2^4) → SHL 4"""
        ir = _make_func(
            "    pllu_low.load_imm 4, 16\n"
            "    pllu_low.mul_r 3, 1, 4"
        )
        out = peephole_optimize(ir)
        assert "pllu_low.shl_r" in out
        # 移位量应为 4（log2(16)）
        assert "shl_r 3, 1, 4" in out

    def test_mul_to_shl_power_of_2(self):
        """MUL by 8(=2^3) → SHL 3"""
        ir = _make_func(
            "    pllu_low.load_imm 5, 8\n"
            "    pllu_low.mul_r 6, 2, 5"
        )
        out = peephole_optimize(ir)
        assert "pllu_low.shl_r" in out
        assert "shl_r 6, 2, 3" in out

    def test_mul_no_replace_non_power_of_2(self):
        """MUL by 3（非 2 的幂）不替换"""
        ir = _make_func(
            "    pllu_low.load_imm 4, 3\n"
            "    pllu_low.mul_r 3, 1, 4"
        )
        out = peephole_optimize(ir)
        assert "pllu_low.mul_r" in out
        assert "pllu_low.shl_r" not in out

    def test_mul_to_shl_commutative(self):
        """MUL by 2^n 的交换律（2^n 在 src1）也替换"""
        ir = _make_func(
            "    pllu_low.load_imm 3, 4\n"   # R3 = 4 = 2^2
            "    pllu_low.mul_r 5, 3, 2"     # R5 = R3 * R2 = R2 * 4
        )
        out = peephole_optimize(ir)
        assert "pllu_low.shl_r" in out
        # 结果应为 R5 = R2 << 2
        assert "shl_r 5, 2, 2" in out

    def test_mul_by_2(self):
        """MUL by 2(=2^1) → SHL 1"""
        ir = _make_func(
            "    pllu_low.load_imm 7, 2\n"
            "    pllu_low.mul_r 8, 6, 7"
        )
        out = peephole_optimize(ir)
        assert "shl_r 8, 6, 1" in out


# ============================================================
# 规则6: 常量折叠
# ============================================================

class TestRule6ConstantFold:

    def test_constant_fold_add(self):
        """两常量相加折叠为 load_imm"""
        ir = _make_func(
            "    pllu_low.load_imm 3, 10\n"
            "    pllu_low.load_imm 4, 5\n"
            "    pllu_low.add_r 5, 3, 4"
        )
        out = peephole_optimize(ir)
        assert "pllu_low.load_imm 5, 15" in out
        # add_r 被消除
        assert "pllu_low.add_r" not in out

    def test_constant_fold_sub(self):
        """两常量相减折叠"""
        ir = _make_func(
            "    pllu_low.load_imm 3, 20\n"
            "    pllu_low.load_imm 4, 7\n"
            "    pllu_low.sub_r 5, 3, 4"
        )
        out = peephole_optimize(ir)
        assert "pllu_low.load_imm 5, 13" in out
        assert "pllu_low.sub_r" not in out

    def test_constant_fold_mul(self):
        """两常量相乘折叠"""
        ir = _make_func(
            "    pllu_low.load_imm 3, 6\n"
            "    pllu_low.load_imm 4, 7\n"
            "    pllu_low.mul_r 5, 3, 4"
        )
        out = peephole_optimize(ir)
        assert "pllu_low.load_imm 5, 42" in out
        assert "pllu_low.mul_r" not in out

    def test_constant_fold_only_one_known(self):
        """只有一个操作数为常量，不折叠"""
        ir = _make_func(
            "    pllu_low.load_imm 3, 10\n"
            "    pllu_low.add_r 5, 3, 2"  # R2 未知
        )
        out = peephole_optimize(ir)
        assert "pllu_low.add_r" in out
        assert _count_op(out, "load_imm") >= 1

    def test_constant_fold_chain(self):
        """链式折叠：折叠结果可继续参与下一次折叠"""
        ir = _make_func(
            "    pllu_low.load_imm 3, 2\n"
            "    pllu_low.load_imm 4, 3\n"
            "    pllu_low.add_r 5, 3, 4\n"  # 5 = 2+3 = 5
            "    pllu_low.load_imm 6, 10\n"
            "    pllu_low.add_r 7, 5, 6"    # 7 = 5+10 = 15
        )
        out = peephole_optimize(ir)
        assert "pllu_low.load_imm 7, 15" in out

    def test_constant_fold_sub_zero(self):
        """0 - 0 = 0，结果为零（sub_r 被消除，R5 通过折叠或 move 得到零值）"""
        ir = _make_func(
            "    pllu_low.load_imm 3, 0\n"
            "    pllu_low.load_imm 4, 0\n"
            "    pllu_low.sub_r 5, 3, 4"
        )
        out = peephole_optimize(ir)
        # sub_r 被消除（折叠为 load_imm 5,0 或经规则1转为 move 5,3）
        assert "pllu_low.sub_r" not in out
        # R5 持有零值：要么是直接 load_imm 5, 0，要么是 move 5, 3（R3=0）
        assert ("pllu_low.load_imm 5, 0" in out or "pllu_low.move 5, 3" in out)


# ============================================================
# 综合测试
# ============================================================

class TestPeepholeComprehensive:

    def test_instruction_count_reduction(self):
        """优化后指令数明显减少"""
        # 包含多种冗余：重复 mac_config、重复 load_imm、双 swap_buffer
        ir = _make_func(
            "    pllu_low.mac_config 2\n"
            "    pllu_low.load_imm 8, 0\n"
            "    pllu_low.load_imm 9, 0\n"   # 重复立即数 0，可用 move
            "    pllu_low.mac_start 8, 9, 64\n"
            "    pllu_low.swap_buffer\n"
            "    pllu_low.swap_buffer\n"      # 双 swap → 删除
            "    pllu_low.mac_config 2\n"     # 重复 mac_config → 删除
            "    pllu_low.mac_start 8, 9, 64"
        )
        out = peephole_optimize(ir)

        # 统计原始指令数（去掉 func 行和 return）
        orig_insts = [l for l in ir.splitlines()
                      if "pllu_low." in l]
        opt_insts = [l for l in out.splitlines()
                     if "pllu_low." in l]
        assert len(opt_insts) < len(orig_insts), (
            f"优化后指令数 {len(opt_insts)} 应少于原始 {len(orig_insts)}"
        )

    def test_preserves_func_structure(self):
        """优化后 func.func 包装结构保持完整"""
        ir = _make_func(
            "    pllu_low.mac_config 0\n"
            "    pllu_low.mac_config 0\n"
            "    pllu_low.nop"
        )
        out = peephole_optimize(ir)
        assert "func.func @test()" in out
        assert "return" in out
        assert out.count("{") == out.count("}")

    def test_no_optimization_needed(self):
        """已最优的 IR 经过优化后不变（内容等价）"""
        ir = _make_func(
            "    pllu_low.mac_config 0\n"
            "    pllu_low.load_imm 8, 0\n"
            "    pllu_low.load_imm 9, 16\n"
            "    pllu_low.mac_start 8, 9, 64\n"
            "    pllu_low.swap_buffer\n"
            "    pllu_low.barrier 0"
        )
        out = peephole_optimize(ir)
        # 主体指令数不变（注释可能被添加）
        orig_insts = {l.split("//")[0].strip() for l in ir.splitlines()
                      if "pllu_low." in l}
        opt_insts = {l.split("//")[0].strip() for l in out.splitlines()
                     if "pllu_low." in l}
        assert orig_insts == opt_insts

    def test_empty_func_body(self):
        """空 func body 不报错"""
        ir = "func.func @empty() {\n    return\n}"
        out = peephole_optimize(ir)
        assert "func.func @empty()" in out
        assert "return" in out

    def test_complex_transformer_block(self):
        """模拟 Transformer block 的 lowering 输出，优化有效"""
        # 模拟 gemm + attention 展开后的典型冗余模式
        ir = _make_func(
            "    pllu_low.mac_config 2\n"
            "    pllu_low.load_imm 8, 0\n"
            "    pllu_low.load_imm 9, 16\n"
            "    pllu_low.mac_start 8, 9, 64\n"
            # attention softmax 序列中再次出现相同 mac_config
            "    pllu_low.vec_op 5, 5, 12, 2\n"
            "    pllu_low.reduce_op 6, 5, 65\n"
            "    pllu_low.set_lut 9, 256\n"
            "    pllu_low.lut_exec 10, 5, 8\n"
            "    pllu_low.reduce_op 6, 10, 64\n"
            "    pllu_low.set_lut 9, 256\n"
            "    pllu_low.lut_exec 11, 6, 8\n"
            "    pllu_low.vec_op 5, 10, 11, 2\n"
            "    pllu_low.mac_start 8, 5, 64\n"
            # 下一个 GEMM，mac_config 相同
            "    pllu_low.mac_config 2\n"      # 冗余，应删除
            "    pllu_low.load_imm 8, 0\n"
            "    pllu_low.load_imm 9, 16\n"    # 重复立即数
            "    pllu_low.mac_start 8, 9, 64"
        )
        out = peephole_optimize(ir)
        # 冗余 mac_config 2 应被删除
        assert _count_op(out, "mac_config") == 1
        # 重复 load_imm 16 → move
        assert "move" in out

    def test_preserves_correctness_with_bindings(self):
        """优化后 IR 仍能被 MLIR Python API 解析"""
        from pllu_compiler.backend.ir_format import simple_ir_to_module
        from mlir.ir import Context

        ir = _make_func(
            "    pllu_low.mac_config 2\n"
            "    pllu_low.load_imm 8, 0\n"
            "    pllu_low.load_imm 9, 0\n"
            "    pllu_low.mac_config 2\n"
            "    pllu_low.nop"
        )
        out = peephole_optimize(ir)
        ctx = Context()
        ctx.allow_unregistered_dialects = True
        mod = simple_ir_to_module(ctx, out)
        assert mod is not None, f"优化后 IR 解析失败:\n{out}"

    def test_idempotent(self):
        """多次应用 peephole 结果不变（幂等性）"""
        ir = _make_func(
            "    pllu_low.mac_config 2\n"
            "    pllu_low.load_imm 8, 0\n"
            "    pllu_low.load_imm 9, 0\n"
            "    pllu_low.mac_config 2\n"
            "    pllu_low.swap_buffer\n"
            "    pllu_low.swap_buffer"
        )
        out1 = peephole_optimize(ir)
        out2 = peephole_optimize(out1)
        assert out1 == out2, "peephole 应满足幂等性（多次运行结果相同）"

    def test_mul_then_fold_interaction(self):
        """规则5（强度削减）和规则6（常量折叠）的交互：
        常量相乘折叠后，不触发 MUL→SHL（因为 mul_r 已被替换为 load_imm）"""
        ir = _make_func(
            "    pllu_low.load_imm 3, 4\n"
            "    pllu_low.load_imm 4, 8\n"
            "    pllu_low.mul_r 5, 3, 4"   # 4 * 8 = 32（两常量，折叠）
        )
        out = peephole_optimize(ir)
        # 应被折叠为 load_imm 5, 32
        assert "pllu_low.load_imm 5, 32" in out
        assert "pllu_low.mul_r" not in out


# ============================================================
# Module 版 Peephole 测试
# ============================================================

class TestPeepholeModule:
    def _parse(self, ir_text):
        from mlir.ir import Context, Module
        ctx = Context()
        ctx.allow_unregistered_dialects = True
        return Module.parse(ir_text, ctx)

    def test_no_optimization(self):
        """无可优化内容：原样返回"""
        from pllu_compiler.passes.peephole import peephole_module
        from pllu_compiler.backend.isa_encoder import encode_module
        mod = self._parse('''
            func.func @t() {
                "pllu_low.load_imm"() {dst = 3 : i32, imm = 10 : i32} : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        ''')
        result = peephole_module(mod)
        # 无优化，指令数不变
        assert len(encode_module(result)) == 2

    def test_redundant_mac_config(self):
        """Rule 2: 冗余 mac_config 消除"""
        from pllu_compiler.passes.peephole import peephole_module
        from pllu_compiler.backend.isa_encoder import encode_module
        from sim.isa import decode, Opcode
        mod = self._parse('''
            func.func @t() {
                "pllu_low.mac_config"() {imm = 2 : i32} : () -> ()
                "pllu_low.nop"() : () -> ()
                "pllu_low.mac_config"() {imm = 2 : i32} : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        ''')
        result = peephole_module(mod)
        codes = encode_module(result)
        # 第二条 mac_config 被删除
        mac_configs = [c for c in codes if decode(c).opcode == Opcode.MAC_CONFIG]
        assert len(mac_configs) == 1

    def test_constant_fold(self):
        """Rule 6: add_r 两个常量折叠为 load_imm"""
        from pllu_compiler.passes.peephole import peephole_module
        from pllu_compiler.backend.isa_encoder import encode_module
        from sim.isa import decode, Opcode
        mod = self._parse('''
            func.func @t() {
                "pllu_low.load_imm"() {dst = 3 : i32, imm = 10 : i32} : () -> ()
                "pllu_low.load_imm"() {dst = 4 : i32, imm = 5 : i32} : () -> ()
                "pllu_low.add_r"() {dst = 5 : i32, src1 = 3 : i32, src2 = 4 : i32} : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        ''')
        result = peephole_module(mod)
        codes = encode_module(result)
        # add_r 被折叠为 load_imm 5, 15
        opcodes = [decode(c).opcode for c in codes]
        assert Opcode.ADD_R not in opcodes
        # 应该有 3 条 load_imm (R3=10, R4=5, R5=15) + halt
        assert opcodes.count(Opcode.LOAD_IMM) == 3

    def test_matches_text_version(self):
        """Module 版本编码结果与文本版本一致"""
        from pllu_compiler.passes.peephole import peephole_optimize, peephole_module
        from pllu_compiler.backend.ir_format import simple_ir_to_module
        from pllu_compiler.backend.isa_encoder import encode_module, encode_pllu_low_ir
        from mlir.ir import Context

        ir = '''func.func @t() {
            pllu_low.mac_config 2
            pllu_low.load_imm 3, 10
            pllu_low.mac_config 2
            pllu_low.halt
            return
        }'''
        text_result = peephole_optimize(ir)
        text_codes = encode_pllu_low_ir(text_result)

        ctx = Context()
        ctx.allow_unregistered_dialects = True
        mod = simple_ir_to_module(ctx, ir)
        result = peephole_module(mod)
        mod_codes = encode_module(result)

        assert text_codes == mod_codes
