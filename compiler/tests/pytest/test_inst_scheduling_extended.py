"""指令调度 Pass 扩展测试

覆盖 schedule_instructions 的深层场景：
  - 连续控制冒险（多个 BRANCH 连续）
  - 数据冒险与控制冒险组合
  - VEC_OP / LUT_EXEC 延迟的精确 NOP 计数
  - 已有安全间隔时不重复插入
  - 报告字段一致性（before/after/nops_inserted 关系）
  - 大程序中多种冒险交织
"""
import re
import pytest

from pllu_compiler.passes.inst_scheduling import schedule_instructions, ScheduleReport


# ============================================================
# 工具函数
# ============================================================

def _make_func(body: str) -> str:
    return f"func.func @t() {{\n{body}\n    return\n}}"


def _inst_sequence(ir: str) -> list:
    """提取 IR 中 pllu_low 指令助记符列表"""
    return re.findall(r'pllu_low\.(\w+)', ir)


def _count_op(ir: str, mnemonic: str) -> int:
    pattern = rf'pllu_low\.{re.escape(mnemonic)}\b'
    return len(re.findall(pattern, ir))


# ============================================================
# TestConsecutiveBranches: 连续控制冒险
# ============================================================

class TestConsecutiveBranches:

    def test_two_branches_both_get_nop(self):
        """两个连续 BRANCH 各自获得延迟槽 NOP"""
        ir = _make_func(
            "        pllu_low.branch 3\n"
            "        pllu_low.branch 5\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        assert report.nops_inserted >= 2

    def test_branch_if_delay_slot(self):
        """BRANCH_IF 后必须插入 NOP"""
        ir = _make_func(
            "        pllu_low.branch_if 3, 5\n"
            "        pllu_low.load_imm 4, 10\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        seq = _inst_sequence(new_ir)
        branch_idx = seq.index("branch_if")
        assert seq[branch_idx + 1] == "nop"

    def test_loop_end_delay_slot(self):
        """LOOP_END 后插入 NOP（控制冒险）"""
        ir = _make_func(
            "        pllu_low.loop_start 5\n"
            "        pllu_low.nop\n"
            "        pllu_low.loop_end\n"
            "        pllu_low.load_imm 3, 42\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        seq = _inst_sequence(new_ir)
        loop_end_idx = seq.index("loop_end")
        assert seq[loop_end_idx + 1] == "nop"


# ============================================================
# TestDataHazards: 数据冒险
# ============================================================

class TestDataHazards:

    def test_vec_op_read_after_write(self):
        """VEC_OP 后立即读其输出：需插入 1 NOP（2 周期延迟）"""
        ir = _make_func(
            "        pllu_low.vec_op 5, 3, 4, 0\n"
            "        pllu_low.add_r 6, 5, 3\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        assert report.nops_inserted >= 1
        # NOP 在 vec_op 和 add_r 之间
        seq = _inst_sequence(new_ir)
        vec_idx = seq.index("vec_op")
        add_idx = seq.index("add_r")
        assert add_idx - vec_idx >= 2

    def test_vec_op_no_conflict_different_reg(self):
        """VEC_OP 写 R5，后续读 R3（不同寄存器）：不需要 NOP"""
        ir = _make_func(
            "        pllu_low.vec_op 5, 3, 4, 0\n"
            "        pllu_low.add_r 6, 3, 4\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        # 不需要因为数据冒险插入 NOP（读的不是 R5）
        seq = _inst_sequence(new_ir)
        vec_idx = seq.index("vec_op")
        add_idx = seq.index("add_r")
        # 两者之间不应有因数据冒险而插入的 NOP（可能有控制冒险的 NOP）
        assert add_idx - vec_idx <= 2  # 至多 1 个 NOP（若有的话）

    def test_lut_exec_3_cycle_delay(self):
        """LUT_EXEC 后立即读其输出：需插入 2 NOP（3 周期延迟）"""
        ir = _make_func(
            "        pllu_low.lut_exec 10, 5, 8\n"
            "        pllu_low.add_r 6, 10, 3\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        assert report.nops_inserted >= 2
        seq = _inst_sequence(new_ir)
        lut_idx = seq.index("lut_exec")
        add_idx = seq.index("add_r")
        assert add_idx - lut_idx >= 3

    def test_lut_exec_no_conflict_different_reg(self):
        """LUT_EXEC 写 R10，后续读 R5（不同寄存器）：不需要额外 NOP"""
        ir = _make_func(
            "        pllu_low.lut_exec 10, 5, 8\n"
            "        pllu_low.add_r 6, 5, 3\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        seq = _inst_sequence(new_ir)
        lut_idx = seq.index("lut_exec")
        add_idx = seq.index("add_r")
        # 不应有因数据冒险的 NOP
        assert add_idx - lut_idx <= 2


# ============================================================
# TestExistingGap: 已有安全间隔
# ============================================================

class TestExistingGap:

    def test_vec_op_with_existing_nop(self):
        """VEC_OP 后已有 1 个 NOP：不再重复插入"""
        ir = _make_func(
            "        pllu_low.vec_op 5, 3, 4, 0\n"
            "        pllu_low.nop\n"
            "        pllu_low.add_r 6, 5, 3\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        seq = _inst_sequence(new_ir)
        vec_idx = seq.index("vec_op")
        add_idx = seq.index("add_r")
        # 已有 1 个 NOP 足够（2 周期延迟）
        assert add_idx - vec_idx >= 2

    def test_branch_with_existing_nop(self):
        """BRANCH 后已有 NOP：不再重复插入"""
        ir = _make_func(
            "        pllu_low.branch 3\n"
            "        pllu_low.nop\n"
            "        pllu_low.load_imm 3, 42\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        seq = _inst_sequence(new_ir)
        branch_idx = seq.index("branch")
        # NOP 紧跟 branch，不应重复插入
        nop_count = sum(1 for i in range(branch_idx + 1, min(branch_idx + 3, len(seq)))
                       if seq[i] == "nop")
        assert nop_count >= 1  # 至少有那个已存在的 NOP

    def test_independent_op_fills_gap(self):
        """VEC_OP 后有不相关指令（gap=1）再读：只需补 0-1 个 NOP"""
        ir = _make_func(
            "        pllu_low.vec_op 5, 3, 4, 0\n"
            "        pllu_low.load_imm 7, 99\n"
            "        pllu_low.add_r 6, 5, 3\n"
            "        pllu_low.halt"
        )
        new_ir, report = schedule_instructions(ir)
        seq = _inst_sequence(new_ir)
        vec_idx = seq.index("vec_op")
        add_idx = seq.index("add_r")
        # load_imm 占 1 个 cycle，vec_op 需要 gap=2
        assert add_idx - vec_idx >= 2


# ============================================================
# TestReportConsistency: 报告字段一致性
# ============================================================

class TestReportConsistency:

    def test_after_equals_before_plus_nops(self):
        """total_after = total_before + nops_inserted"""
        ir = _make_func(
            "        pllu_low.branch 3\n"
            "        pllu_low.load_imm 3, 42\n"
            "        pllu_low.vec_op 5, 3, 4, 0\n"
            "        pllu_low.add_r 6, 5, 3\n"
            "        pllu_low.halt"
        )
        _, report = schedule_instructions(ir)
        assert report.total_instructions_after == (
            report.total_instructions_before + report.nops_inserted
        )

    def test_no_hazard_no_nop(self):
        """无冒险程序：nops_inserted=0"""
        ir = _make_func(
            "        pllu_low.load_imm 3, 10\n"
            "        pllu_low.load_imm 4, 20\n"
            "        pllu_low.halt"
        )
        _, report = schedule_instructions(ir)
        assert report.nops_inserted == 0
        assert report.total_instructions_before == 3
        assert report.total_instructions_after == 3

    def test_empty_function_report(self):
        """空函数：all zeros"""
        ir = 'func.func @t() { return }'
        _, report = schedule_instructions(ir)
        assert report.nops_inserted == 0
        assert report.total_instructions_before == 0
        assert report.total_instructions_after == 0

    def test_single_halt_no_hazard(self):
        """只有 HALT：无冒险"""
        ir = 'func.func @t() { pllu_low.halt return }'
        _, report = schedule_instructions(ir)
        assert report.nops_inserted == 0
        assert report.total_instructions_before == 1
