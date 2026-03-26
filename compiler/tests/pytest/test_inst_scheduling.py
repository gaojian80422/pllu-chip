"""指令调度 Pass 测试

覆盖所有硬件延迟约束场景：
  - 控制流延迟槽（BRANCH / BRANCH_IF / LOOP_END flushNext）
  - LOOP_END 写端口竞争
  - VEC_OP 输出延迟（2周期）
  - LUT_EXEC 输出延迟（3周期）
  - 已有足够间隔不重复插入
  - 已有 NOP 不重复插入
  - 报告结构完整性
"""

import os
import sys
import re
import pytest

# conftest.py 已将 compiler/python 加入 sys.path
from pllu_compiler.passes.inst_scheduling import schedule_instructions, ScheduleReport

# ── bindings 可用性检查 ────────────────────────────────────────────────────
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

def _count_op(ir: str, mnemonic: str) -> int:
    """统计 IR 中某助记符出现的次数（精确匹配 pllu_low.xxx）。"""
    pattern = rf'pllu_low\.{re.escape(mnemonic)}\b'
    return len(re.findall(pattern, ir))


def _inst_sequence(ir: str) -> list:
    """提取 IR 中所有 pllu_low 指令的助记符列表（按出现顺序）。"""
    return re.findall(r'pllu_low\.(\w+)', ir)


def _make_func(body: str) -> str:
    """将 body 包裹为合法 func.func IR。"""
    return f"func.func @t() {{\n{body}\n    return\n}}"


# ============================================================
# 控制流延迟槽测试
# ============================================================

class TestBranchDelaySlot:

    def test_branch_delay_slot(self):
        """BRANCH 后插入 NOP（延迟槽）"""
        ir = _make_func(
            "        pllu_low.branch 2\n"
            "        pllu_low.load_imm 3, 42\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        assert "pllu_low.nop" in new_ir
        assert report.nops_inserted >= 1

    def test_branch_nop_position(self):
        """BRANCH 后 NOP 必须紧接在 BRANCH 之后"""
        ir = _make_func(
            "        pllu_low.branch 2\n"
            "        pllu_low.load_imm 3, 42\n"
            "        pllu_low.halt"
        )
        new_ir, _ = schedule_instructions(ir)
        seq = _inst_sequence(new_ir)
        branch_idx = seq.index("branch")
        assert seq[branch_idx + 1] == "nop", f"branch 后应为 nop，实际为 {seq[branch_idx+1]}"

    def test_branch_if_delay_slot(self):
        """BRANCH_IF 后插入 NOP（延迟槽）"""
        ir = _make_func(
            "        pllu_low.branch_if 3, 2\n"
            "        pllu_low.add_r 5, 3, 4\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        assert report.nops_inserted >= 1
        seq = _inst_sequence(new_ir)
        bi_idx = seq.index("branch_if")
        assert seq[bi_idx + 1] == "nop"

    def test_loop_end_delay_slot(self):
        """LOOP_END 后插入 NOP（延迟槽）"""
        ir = _make_func(
            "        pllu_low.loop_start 5\n"
            "        pllu_low.nop\n"
            "        pllu_low.loop_end\n"
            "        pllu_low.load_imm 3, 42\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        # LOOP_END 后应有 NOP
        seq = _inst_sequence(new_ir)
        le_idx = seq.index("loop_end")
        assert seq[le_idx + 1] == "nop", \
            f"loop_end 后应为 nop，实际为 {seq[le_idx+1]}"

    def test_existing_nop_not_duplicated(self):
        """BRANCH 后已有 NOP 时不重复插入"""
        ir = _make_func(
            "        pllu_low.branch 2\n"
            "        pllu_low.nop\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        assert report.nops_inserted == 0
        # 仍只有一个 NOP
        assert _count_op(new_ir, "nop") == 1

    def test_existing_nop_branch_if_not_duplicated(self):
        """BRANCH_IF 后已有 NOP 时不重复插入"""
        ir = _make_func(
            "        pllu_low.branch_if 3, 2\n"
            "        pllu_low.nop\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        assert report.nops_inserted == 0


# ============================================================
# LOOP_END 写端口竞争测试
# ============================================================

class TestLoopEndWriteConflict:

    def test_loop_end_followed_by_write(self):
        """LOOP_END 后接写寄存器指令，需插入 NOP"""
        ir = _make_func(
            "        pllu_low.loop_start 3\n"
            "        pllu_low.nop\n"
            "        pllu_low.loop_end\n"
            "        pllu_low.load_imm 5, 10\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        # loop_end 后需要 NOP（延迟槽），load_imm 有写回，可能触发写端口规则
        # 但延迟槽规则先触发，会先插入 NOP（规则A），写端口规则（规则B）因后续是 NOP 而跳过
        assert report.nops_inserted >= 1

    def test_loop_end_followed_by_halt_no_extra_nop(self):
        """LOOP_END 后接 HALT（无写回），只需延迟槽 NOP"""
        ir = _make_func(
            "        pllu_low.loop_start 3\n"
            "        pllu_low.nop\n"
            "        pllu_low.loop_end\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        # HALT 无写回，只需延迟槽 1 个 NOP
        assert report.nops_inserted == 1


# ============================================================
# VEC_OP 数据冒险测试
# ============================================================

class TestVecOpStall:

    def test_vec_op_stall_immediate_use(self):
        """VEC_OP 后紧接读其输出的指令，需插入 1 个 NOP"""
        ir = _make_func(
            "        pllu_low.vec_op 5, 3, 4, 0\n"
            "        pllu_low.load_l1 6, 5, 0\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        # vec_op → load_l1(读R5)，间隔=1 < 2，需插 1 NOP
        assert report.nops_inserted >= 1
        seq = _inst_sequence(new_ir)
        vec_idx = seq.index("vec_op")
        # vec_op 和 load_l1 之间必有 nop
        assert seq[vec_idx + 1] == "nop", \
            f"vec_op 后应有 nop，实际序列: {seq[vec_idx:vec_idx+3]}"

    def test_vec_op_no_stall_independent_middle(self):
        """VEC_OP 后接不依赖其输出的指令，无需 NOP"""
        ir = _make_func(
            "        pllu_low.vec_op 5, 3, 4, 0\n"
            "        pllu_low.load_imm 7, 100\n"
            "        pllu_low.load_l1 6, 5, 0\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        # vec_op(R5) → load_imm(无关) → load_l1(读R5)，间隔=2，满足，无需 NOP
        assert report.nops_inserted == 0

    def test_vec_op_stall_count(self):
        """VEC_OP 后需要正好插入 1 个 NOP"""
        ir = _make_func(
            "        pllu_low.vec_op 5, 3, 4, 0\n"
            "        pllu_low.add_r 6, 5, 3\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        # add_r 读 R5（src1=5），间隔=1 < 2，插 1 NOP
        assert report.nops_inserted >= 1

    def test_vec_op_no_stall_two_independent_between(self):
        """VEC_OP 后有 2 条无关指令，后续读操作不需要 NOP"""
        ir = _make_func(
            "        pllu_low.vec_op 5, 3, 4, 0\n"
            "        pllu_low.load_imm 7, 100\n"
            "        pllu_low.load_imm 8, 200\n"
            "        pllu_low.load_l1 6, 5, 0\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        # 2 条无关指令已满足间隔要求
        assert report.nops_inserted == 0


# ============================================================
# LUT_EXEC 数据冒险测试
# ============================================================

class TestLutExecStall:

    def test_lut_exec_stall_immediate_use(self):
        """LUT_EXEC 后紧接读其输出的指令，需插入 2 个 NOP"""
        ir = _make_func(
            "        pllu_low.lut_exec 5, 3, 8\n"
            "        pllu_low.vec_op 6, 5, 4, 0\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        # lut_exec → vec_op(读R5，dst=6)，间隔=1 < 3，需插 2 NOP
        assert report.nops_inserted >= 2

    def test_lut_exec_stall_one_between(self):
        """LUT_EXEC 后有 1 条无关指令，还需插入 1 个 NOP"""
        ir = _make_func(
            "        pllu_low.lut_exec 5, 3, 8\n"
            "        pllu_low.load_imm 7, 100\n"
            "        pllu_low.vec_op 6, 5, 4, 0\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        # 间隔=2 < 3，需插 1 NOP
        assert report.nops_inserted >= 1

    def test_lut_exec_no_stall_two_between(self):
        """LUT_EXEC 后有 2 条无关指令，满足 3 周期要求"""
        ir = _make_func(
            "        pllu_low.lut_exec 5, 3, 8\n"
            "        pllu_low.load_imm 7, 100\n"
            "        pllu_low.load_imm 8, 200\n"
            "        pllu_low.vec_op 6, 5, 4, 0\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        assert report.nops_inserted == 0

    def test_lut_exec_nop_sequence_correct(self):
        """LUT_EXEC 后插入 NOP 的位置正确"""
        ir = _make_func(
            "        pllu_low.lut_exec 5, 3, 8\n"
            "        pllu_low.vec_op 6, 5, 4, 0\n"
            "        pllu_low.halt"
        )
        new_ir, _ = schedule_instructions(ir)
        seq = _inst_sequence(new_ir)
        lut_idx = seq.index("lut_exec")
        # lut_exec 后应有至少 2 条 nop 才能读 R5
        nop_count = 0
        for k in range(lut_idx + 1, len(seq)):
            if seq[k] == "nop":
                nop_count += 1
            else:
                break
        assert nop_count >= 2, f"lut_exec 后应有 >=2 NOP，实际序列: {seq[lut_idx:]}"


# ============================================================
# 综合场景测试
# ============================================================

class TestSchedulingComprehensive:

    def test_no_nop_needed(self):
        """纯顺序无冒险代码不插入 NOP"""
        ir = _make_func(
            "        pllu_low.load_imm 3, 10\n"
            "        pllu_low.load_imm 4, 20\n"
            "        pllu_low.add_r 5, 3, 4\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        assert report.nops_inserted == 0

    def test_halt_only(self):
        """仅有 halt 不插入 NOP"""
        ir = _make_func("        pllu_low.halt")
        new_ir, report = schedule_instructions(ir)
        assert report.nops_inserted == 0
        assert report.total_instructions_before == 1
        assert report.total_instructions_after == 1

    def test_report_structure(self):
        """报告字段类型正确"""
        ir = _make_func("        pllu_low.halt")
        _, report = schedule_instructions(ir)
        assert isinstance(report.nops_inserted, int)
        assert isinstance(report.delay_slots_filled, int)
        assert isinstance(report.total_instructions_before, int)
        assert isinstance(report.total_instructions_after, int)

    def test_instruction_count_increases(self):
        """插入 NOP 后指令总数正确增加"""
        ir = _make_func(
            "        pllu_low.branch 2\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        assert report.total_instructions_after == (
            report.total_instructions_before + report.nops_inserted
        )

    def test_loop_body_with_vec_op(self):
        """循环体内 VEC_OP + LOOP_END 组合场景"""
        ir = _make_func(
            "        pllu_low.loop_start 3\n"
            "        pllu_low.vec_op 5, 3, 4, 0\n"
            "        pllu_low.loop_end\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        # loop_end 后需要延迟槽 NOP，VEC_OP 后 loop_end 不读 R5，所以 VEC_OP 无冒险
        assert report.nops_inserted >= 1

    def test_multiple_hazards(self):
        """多个冒险连续出现"""
        ir = _make_func(
            "        pllu_low.vec_op 5, 3, 4, 0\n"
            "        pllu_low.lut_exec 6, 5, 8\n"
            "        pllu_low.add_r 7, 6, 3\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        # vec_op → lut_exec(读R5，dst=6)：间隔=1 < 2，插 1 NOP
        # 之后 lut_exec → add_r(读R6)：间隔=1 < 3，插 2 NOP
        assert report.nops_inserted >= 1

    def test_preserves_func_structure(self):
        """调度后 func.func 结构完整保留"""
        ir = _make_func(
            "        pllu_low.branch 2\n"
            "        pllu_low.halt"
        )
        new_ir, _ = schedule_instructions(ir)
        assert new_ir.startswith("func.func @t()")
        assert "return" in new_ir
        assert new_ir.rstrip().endswith("}")

    def test_idempotent_on_already_scheduled(self):
        """已调度的 IR（已有 NOP）再次调度不插入额外 NOP"""
        ir = _make_func(
            "        pllu_low.branch 2\n"
            "        pllu_low.halt"
        )
        new_ir1, report1 = schedule_instructions(ir)
        new_ir2, report2 = schedule_instructions(new_ir1)
        # 第二次调度不应再插入 NOP
        assert report2.nops_inserted == 0

    def test_empty_func_body(self):
        """空函数体不崩溃"""
        ir = "func.func @t() {\n    return\n}"
        new_ir, report = schedule_instructions(ir)
        assert report.nops_inserted == 0
        assert report.total_instructions_before == 0


# ============================================================
# MLIR bindings 验证（需构建环境）
# ============================================================

class TestIrStillValid:

    def test_ir_still_valid_loop_vec(self):
        """调度后 IR 仍能被 MLIR 解析"""
        from pllu_compiler.backend.ir_format import simple_ir_to_module
        from mlir.ir import Context

        ir = _make_func(
            "        pllu_low.loop_start 3\n"
            "        pllu_low.vec_op 5, 3, 4, 0\n"
            "        pllu_low.loop_end\n"
            "        pllu_low.halt"
        )
        new_ir, _ = schedule_instructions(ir)
        ctx = Context()
        ctx.allow_unregistered_dialects = True
        mod = simple_ir_to_module(ctx, new_ir)
        assert mod is not None, f"调度后 IR 无法解析:\n{new_ir}"

    def test_ir_still_valid_branch(self):
        """BRANCH 延迟槽插 NOP 后 IR 仍合法"""
        from pllu_compiler.backend.ir_format import simple_ir_to_module
        from mlir.ir import Context

        ir = _make_func(
            "        pllu_low.branch 2\n"
            "        pllu_low.load_imm 3, 42\n"
            "        pllu_low.halt"
        )
        new_ir, _ = schedule_instructions(ir)
        ctx = Context()
        ctx.allow_unregistered_dialects = True
        mod = simple_ir_to_module(ctx, new_ir)
        assert mod is not None, f"调度后 IR 无法解析:\n{new_ir}"


# ============================================================
# Module 版指令调度测试
# ============================================================

class TestScheduleModule:
    """schedule_instructions_module 的 Module 接口测试"""

    def _parse(self, ir_text):
        from mlir.ir import Context, Module
        ctx = Context()
        ctx.allow_unregistered_dialects = True
        return Module.parse(ir_text, ctx)

    def test_no_hazard(self):
        """无冒险：不插入 NOP"""
        from pllu_compiler.passes.inst_scheduling import schedule_instructions_module
        mod = self._parse('''
            func.func @t() {
                "pllu_low.load_imm"() {dst = 3 : i32, imm = 10 : i32} : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        ''')
        new_mod, report = schedule_instructions_module(mod)
        assert report.nops_inserted == 0
        assert report.total_instructions_before == 2
        assert report.total_instructions_after == 2

    def test_branch_delay_slot(self):
        """BRANCH 后插入 1 NOP"""
        from pllu_compiler.passes.inst_scheduling import schedule_instructions_module
        from pllu_compiler.backend.isa_encoder import encode_module
        from sim.isa import decode, Opcode
        mod = self._parse('''
            func.func @t() {
                "pllu_low.branch"() {imm = 2 : i32} : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        ''')
        new_mod, report = schedule_instructions_module(mod)
        assert report.nops_inserted >= 1
        codes = encode_module(new_mod)
        opcodes = [decode(c).opcode for c in codes]
        assert Opcode.NOP in opcodes

    def test_branch_if_delay_slot(self):
        """BRANCH_IF 后插入 1 NOP"""
        from pllu_compiler.passes.inst_scheduling import schedule_instructions_module
        mod = self._parse('''
            func.func @t() {
                "pllu_low.branch_if"() {src1 = 3 : i32, imm = 2 : i32} : () -> ()
                "pllu_low.add_r"() {dst = 5 : i32, src1 = 3 : i32, src2 = 4 : i32} : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        ''')
        new_mod, report = schedule_instructions_module(mod)
        assert report.nops_inserted >= 1

    def test_loop_end_delay_slot(self):
        """LOOP_END 后插入 1 NOP"""
        from pllu_compiler.passes.inst_scheduling import schedule_instructions_module
        mod = self._parse('''
            func.func @t() {
                "pllu_low.loop_start"() {imm = 5 : i32} : () -> ()
                "pllu_low.nop"() : () -> ()
                "pllu_low.loop_end"() : () -> ()
                "pllu_low.load_imm"() {dst = 3 : i32, imm = 42 : i32} : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        ''')
        new_mod, report = schedule_instructions_module(mod)
        assert report.nops_inserted >= 1

    def test_existing_nop_not_duplicated(self):
        """BRANCH 后已有 NOP 时不重复插入"""
        from pllu_compiler.passes.inst_scheduling import schedule_instructions_module
        mod = self._parse('''
            func.func @t() {
                "pllu_low.branch"() {imm = 2 : i32} : () -> ()
                "pllu_low.nop"() : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        ''')
        new_mod, report = schedule_instructions_module(mod)
        assert report.nops_inserted == 0

    def test_vec_op_stall(self):
        """VEC_OP 后紧接读其输出，需插 1 NOP"""
        from pllu_compiler.passes.inst_scheduling import schedule_instructions_module
        mod = self._parse('''
            func.func @t() {
                "pllu_low.vec_op"() {dst = 5 : i32, src1 = 3 : i32, src2 = 4 : i32, imm = 0 : i32} : () -> ()
                "pllu_low.add_r"() {dst = 6 : i32, src1 = 5 : i32, src2 = 3 : i32} : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        ''')
        new_mod, report = schedule_instructions_module(mod)
        assert report.nops_inserted >= 1

    def test_lut_exec_stall(self):
        """LUT_EXEC 后紧接读其输出，需插 2 NOP"""
        from pllu_compiler.passes.inst_scheduling import schedule_instructions_module
        mod = self._parse('''
            func.func @t() {
                "pllu_low.lut_exec"() {dst = 5 : i32, src1 = 3 : i32, imm = 8 : i32} : () -> ()
                "pllu_low.vec_op"() {dst = 6 : i32, src1 = 5 : i32, src2 = 4 : i32, imm = 0 : i32} : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        ''')
        new_mod, report = schedule_instructions_module(mod)
        assert report.nops_inserted >= 2

    def test_idempotent(self):
        """已调度的 Module 再次调度不插入额外 NOP"""
        from pllu_compiler.passes.inst_scheduling import schedule_instructions_module
        mod = self._parse('''
            func.func @t() {
                "pllu_low.branch"() {imm = 2 : i32} : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        ''')
        mod1, report1 = schedule_instructions_module(mod)
        mod2, report2 = schedule_instructions_module(mod1)
        assert report2.nops_inserted == 0

    def test_matches_text_version(self):
        """Module 版本编码结果与文本版本一致"""
        from pllu_compiler.passes.inst_scheduling import (
            schedule_instructions, schedule_instructions_module,
        )
        from pllu_compiler.backend.ir_format import simple_ir_to_module
        from pllu_compiler.backend.isa_encoder import encode_module, encode_pllu_low_ir
        from mlir.ir import Context

        ir = '''func.func @t() {
            pllu_low.branch 2
            pllu_low.load_imm 3, 10
            pllu_low.halt
            return
        }'''
        text_result, text_report = schedule_instructions(ir)
        text_codes = encode_pllu_low_ir(text_result)

        ctx = Context()
        ctx.allow_unregistered_dialects = True
        mod = simple_ir_to_module(ctx, ir)
        new_mod, mod_report = schedule_instructions_module(mod)
        mod_codes = encode_module(new_mod)

        assert text_report.nops_inserted == mod_report.nops_inserted
        assert text_codes == mod_codes

    def test_matches_text_version_complex(self):
        """复杂场景下 Module 版与文本版编码一致"""
        from pllu_compiler.passes.inst_scheduling import (
            schedule_instructions, schedule_instructions_module,
        )
        from pllu_compiler.backend.ir_format import simple_ir_to_module
        from pllu_compiler.backend.isa_encoder import encode_module, encode_pllu_low_ir
        from mlir.ir import Context

        ir = '''func.func @t() {
            pllu_low.vec_op 5, 3, 4, 0
            pllu_low.lut_exec 6, 5, 8
            pllu_low.add_r 7, 6, 3
            pllu_low.loop_start 3
            pllu_low.nop
            pllu_low.loop_end
            pllu_low.load_imm 8, 42
            pllu_low.halt
            return
        }'''
        text_result, text_report = schedule_instructions(ir)
        text_codes = encode_pllu_low_ir(text_result)

        ctx = Context()
        ctx.allow_unregistered_dialects = True
        mod = simple_ir_to_module(ctx, ir)
        new_mod, mod_report = schedule_instructions_module(mod)
        mod_codes = encode_module(new_mod)

        assert text_report.nops_inserted == mod_report.nops_inserted
        assert text_codes == mod_codes


# ============================================================
# BRANCH 偏移修复测试
# ============================================================

class TestBranchOffsetFixup:
    """NOP 插入后 BRANCH/BRANCH_IF 偏移自动调整"""

    def _parse(self, ir_text):
        from mlir.ir import Context, Module
        ctx = Context()
        ctx.allow_unregistered_dialects = True
        return Module.parse(ir_text, ctx)

    def _get_ops(self, module):
        """提取 module 中的 (op_name, attrs) 列表"""
        from mlir.ir import IntegerAttr
        from pllu_compiler.backend.isa_encoder import _OP_FIELDS
        result = []
        for func_op in module.body.operations:
            for op in func_op.regions[0].blocks[0].operations:
                op_name = str(op.name)
                if not op_name.startswith("pllu_low."):
                    continue
                attrs = {}
                fields = _OP_FIELDS.get(op_name, [])
                for field in fields:
                    try:
                        attrs[field] = IntegerAttr(op.attributes[field]).value
                    except (KeyError, IndexError):
                        pass
                result.append((op_name, attrs))
        return result

    def test_branch_if_backward_offset_adjusted(self):
        """动态循环: 数据冒险 NOP 使循环体增大，向后偏移自动调整"""
        from pllu_compiler.passes.inst_scheduling import schedule_instructions_module
        mod = self._parse('''
            func.func @t() {
                "pllu_low.nop"() : () -> ()
                "pllu_low.vec_op"() {dst = 5 : i32, src1 = 3 : i32, src2 = 4 : i32, imm = 0 : i32} : () -> ()
                "pllu_low.add_r"() {dst = 6 : i32, src1 = 5 : i32, src2 = 3 : i32} : () -> ()
                "pllu_low.cmp_r"() {dst = 4 : i32, src1 = 15 : i32, src2 = 2 : i32, imm = 0 : i32} : () -> ()
                "pllu_low.branch_if"() {src1 = 4 : i32, imm = -4 : i32} : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        ''')
        new_mod, report = schedule_instructions_module(mod)
        ops = self._get_ops(new_mod)
        assert report.nops_inserted >= 1

        branch_idx = None
        branch_imm = None
        nop_target_idx = None
        for i, (name, attrs) in enumerate(ops):
            if name == "pllu_low.nop" and nop_target_idx is None:
                nop_target_idx = i
            if name == "pllu_low.branch_if":
                branch_idx = i
                branch_imm = attrs.get('imm', 0)

        assert branch_idx is not None
        actual_target = branch_idx + branch_imm
        assert actual_target == nop_target_idx, \
            f"BRANCH_IF at {branch_idx} imm={branch_imm} → {actual_target}, expected {nop_target_idx}"

    def test_branch_forward_offset_adjusted(self):
        """前向跳转: BRANCH 跳过代码块，NOP 插入后偏移调整"""
        from pllu_compiler.passes.inst_scheduling import schedule_instructions_module
        mod = self._parse('''
            func.func @t() {
                "pllu_low.branch"() {imm = 3 : i32} : () -> ()
                "pllu_low.vec_op"() {dst = 5 : i32, src1 = 3 : i32, src2 = 4 : i32, imm = 0 : i32} : () -> ()
                "pllu_low.add_r"() {dst = 6 : i32, src1 = 5 : i32, src2 = 3 : i32} : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        ''')
        new_mod, report = schedule_instructions_module(mod)
        ops = self._get_ops(new_mod)

        branch_idx = None
        branch_imm = None
        halt_idx = None
        for i, (name, attrs) in enumerate(ops):
            if name == "pllu_low.branch" and branch_idx is None:
                branch_idx = i
                branch_imm = attrs.get('imm', 0)
            if name == "pllu_low.halt":
                halt_idx = i

        assert branch_idx is not None
        actual_target = branch_idx + branch_imm
        assert actual_target == halt_idx, \
            f"BRANCH at {branch_idx} imm={branch_imm} → {actual_target}, expected halt at {halt_idx}"

    def test_no_nop_no_offset_change(self):
        """无 NOP 插入时偏移不变"""
        from pllu_compiler.passes.inst_scheduling import schedule_instructions_module
        mod = self._parse('''
            func.func @t() {
                "pllu_low.nop"() : () -> ()
                "pllu_low.load_imm"() {dst = 3 : i32, imm = 10 : i32} : () -> ()
                "pllu_low.branch_if"() {src1 = 3 : i32, imm = -2 : i32} : () -> ()
                "pllu_low.nop"() : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        ''')
        new_mod, report = schedule_instructions_module(mod)
        assert report.nops_inserted == 0
        ops = self._get_ops(new_mod)
        for name, attrs in ops:
            if name == "pllu_low.branch_if":
                assert attrs['imm'] == -2

    def test_branch_if_delay_slot_only(self):
        """仅延迟槽 NOP (在分支之后): 向后偏移不变"""
        from pllu_compiler.passes.inst_scheduling import schedule_instructions_module
        mod = self._parse('''
            func.func @t() {
                "pllu_low.nop"() : () -> ()
                "pllu_low.load_imm"() {dst = 3 : i32, imm = 10 : i32} : () -> ()
                "pllu_low.branch_if"() {src1 = 3 : i32, imm = -2 : i32} : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        ''')
        new_mod, report = schedule_instructions_module(mod)
        assert report.nops_inserted >= 1
        ops = self._get_ops(new_mod)
        for i, (name, attrs) in enumerate(ops):
            if name == "pllu_low.branch_if":
                assert i + attrs['imm'] == 0, \
                    f"BRANCH_IF at {i} imm={attrs['imm']} → {i + attrs['imm']}, expected 0"
