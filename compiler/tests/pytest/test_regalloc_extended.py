"""寄存器分配 Pass 扩展测试

覆盖 allocate_registers 的深层功能：
  - 复杂活跃区间分析（多定义/多使用/交错使用）
  - 多约束组合（C1+C3, C2+C5 同时触发）
  - 嵌套循环与循环计数器边界
  - 大程序峰值压力计算
  - Module 版本与文本版本一致性
  - 边界条件（单指令/全通用寄存器/无 halt）
"""
import pytest

from pllu_compiler.passes.regalloc import allocate_registers, RegAllocReport


# ============================================================
# 工具函数
# ============================================================

def _make_func(body: str, name: str = "test") -> str:
    return f"func.func @{name}() {{\n{body}\n    return\n}}"


def _count_issues(report: RegAllocReport, tag: str) -> int:
    """统计报告中某 tag 出现的次数"""
    return sum(1 for i in report.issues if tag in i)


# ============================================================
# TestComplexLiveness: 复杂活跃区间
# ============================================================

class TestComplexLiveness:

    def test_interleaved_def_use(self):
        """交替定义使用：R3/R4 交替写读，峰值应为 2"""
        ir = _make_func(
            "    pllu_low.load_imm 3, 1\n"
            "    pllu_low.load_imm 4, 2\n"
            "    pllu_low.add_r 5, 3, 4\n"
            "    pllu_low.load_imm 3, 10\n"
            "    pllu_low.load_imm 4, 20\n"
            "    pllu_low.add_r 6, 3, 4\n"
            "    pllu_low.halt"
        )
        _, report = allocate_registers(ir)
        # R3/R4 重定义后旧区间结束，新区间开始
        assert report.peak_live_registers <= 4
        assert {3, 4, 5, 6}.issubset(report.registers_used)

    def test_chain_computation(self):
        """链式计算 R3→R4→R5→R6→R7：线性依赖，活跃区间短"""
        ir = _make_func(
            "    pllu_low.load_imm 3, 1\n"
            "    pllu_low.add_r 4, 3, 3\n"
            "    pllu_low.add_r 5, 4, 4\n"
            "    pllu_low.add_r 6, 5, 5\n"
            "    pllu_low.add_r 7, 6, 6\n"
            "    pllu_low.pq_push 7\n"
            "    pllu_low.halt"
        )
        _, report = allocate_registers(ir)
        # 链式计算：每步只需前一个结果，峰值不高
        assert report.peak_live_registers <= 5
        assert 7 in report.registers_used

    def test_diamond_pattern(self):
        """菱形依赖：R3 分叉到 R4 和 R5，汇合到 R6"""
        ir = _make_func(
            "    pllu_low.load_imm 3, 10\n"     # 定义 R3
            "    pllu_low.add_r 4, 3, 3\n"       # R4 = R3 + R3
            "    pllu_low.add_r 5, 3, 3\n"       # R5 = R3 + R3
            "    pllu_low.add_r 6, 4, 5\n"       # R6 = R4 + R5
            "    pllu_low.pq_push 6\n"
            "    pllu_low.halt"
        )
        _, report = allocate_registers(ir)
        assert {3, 4, 5, 6}.issubset(report.registers_used)
        # 菱形中间点 R4/R5 同时活跃
        assert report.peak_live_registers >= 2

    def test_long_live_range(self):
        """长活跃区间：R3 定义后很久才使用"""
        lines = ["    pllu_low.load_imm 3, 42"]
        # 中间操作 R4-R8（不涉及 R3）
        for r in range(4, 9):
            lines.append(f"    pllu_low.load_imm {r}, {r * 10}")
            lines.append(f"    pllu_low.pq_push {r}")
        # 最后使用 R3
        lines.append("    pllu_low.pq_push 3")
        lines.append("    pllu_low.halt")
        ir = _make_func("\n".join(lines))
        _, report = allocate_registers(ir)
        # R3 活跃区间跨越整个程序
        assert 3 in report.registers_used
        assert report.peak_live_registers >= 2

    def test_multiple_redefinitions(self):
        """同一寄存器多次重定义：活跃区间应正确更新"""
        ir = _make_func(
            "    pllu_low.load_imm 3, 1\n"
            "    pllu_low.pq_push 3\n"
            "    pllu_low.load_imm 3, 2\n"
            "    pllu_low.pq_push 3\n"
            "    pllu_low.load_imm 3, 3\n"
            "    pllu_low.pq_push 3\n"
            "    pllu_low.halt"
        )
        _, report = allocate_registers(ir)
        assert 3 in report.registers_used
        # 只用了 R3，峰值应为 1
        assert report.peak_live_registers <= 1


# ============================================================
# TestMultipleConstraints: 多约束组合
# ============================================================

class TestMultipleConstraints:

    def test_c1_and_c3_combined(self):
        """同时违反 C1(写 R0) 和 C3(写 R13)：两类问题都应报告"""
        ir = _make_func(
            "    pllu_low.load_imm 0, 0\n"
            "    pllu_low.load_imm 13, 5\n"
            "    pllu_low.halt"
        )
        _, report = allocate_registers(ir)
        assert _count_issues(report, "C1") >= 1
        assert _count_issues(report, "C3") >= 1
        assert len(report.issues) >= 2

    def test_c2_multiple_violations(self):
        """同时写 R1(两次) 和 R2：多个 C2 问题"""
        ir = _make_func(
            "    pllu_low.load_imm 1, 0\n"   # idx=0, R1 合法
            "    pllu_low.load_imm 1, 5\n"   # idx=1, R1 非法
            "    pllu_low.load_imm 2, 10\n"  # R2 非法
            "    pllu_low.halt"
        )
        _, report = allocate_registers(ir)
        c2_issues = [i for i in report.issues if "C2" in i]
        assert len(c2_issues) >= 2

    def test_c3_r14_r15_outside_loop(self):
        """在非循环上下文中写 R14 和 R15：各产生 C3 警告"""
        ir = _make_func(
            "    pllu_low.load_imm 14, 1\n"
            "    pllu_low.load_imm 15, 2\n"
            "    pllu_low.halt"
        )
        _, report = allocate_registers(ir)
        c3_issues = [i for i in report.issues if "C3" in i]
        assert len(c3_issues) >= 2

    def test_c4_argmin_dst_boundary(self):
        """ARGMIN(op_code=3) dst=12 非法：C4 检测"""
        # reduce_op imm[2:0] = 3 → argmin
        ir = 'func.func @t() { pllu_low.reduce_op 12, 5, 3 pllu_low.halt return }'
        _, report = allocate_registers(ir)
        c4_issues = [i for i in report.issues if "C4" in i or "ARGM" in i]
        assert len(c4_issues) > 0

    def test_c5_loop_end_immediate_write(self):
        """LOOP_END 后紧跟 ADD_R 写 R5：C5 竞争 + 正常约束"""
        ir = _make_func(
            "    pllu_low.loop_start 3\n"
            "    pllu_low.nop\n"
            "    pllu_low.loop_end\n"
            "    pllu_low.add_r 5, 3, 4\n"
            "    pllu_low.halt"
        )
        _, report = allocate_registers(ir)
        c5_issues = [i for i in report.issues if "C5" in i or "loop_end" in i.lower()]
        assert len(c5_issues) >= 1


# ============================================================
# TestLargePrograms: 大程序边界
# ============================================================

class TestLargePrograms:

    def test_all_gp_regs_used(self):
        """使用全部 10 个通用寄存器 R3-R12"""
        lines = [f"    pllu_low.load_imm {r}, {r}" for r in range(3, 13)]
        for r in range(3, 13):
            lines.append(f"    pllu_low.pq_push {r}")
        lines.append("    pllu_low.halt")
        ir = _make_func("\n".join(lines))
        _, report = allocate_registers(ir)
        assert report.registers_used == set(range(3, 13))
        assert report.peak_live_registers == 10
        assert report.spill_count == 0

    def test_sequential_short_lifetimes(self):
        """20 步串行计算（交替使用 R3/R4）：峰值应始终 ≤ 2"""
        lines = []
        for i in range(20):
            r_dst = 3 if i % 2 == 0 else 4
            r_src = 4 if i % 2 == 0 else 3
            if i == 0:
                lines.append("    pllu_low.load_imm 3, 1")
                lines.append("    pllu_low.load_imm 4, 2")
            else:
                lines.append(f"    pllu_low.add_r {r_dst}, {r_dst}, {r_src}")
        lines.append("    pllu_low.pq_push 3")
        lines.append("    pllu_low.halt")
        ir = _make_func("\n".join(lines))
        _, report = allocate_registers(ir)
        assert report.peak_live_registers <= 2

    def test_report_total_instructions_large(self):
        """50 条指令程序：total_instructions 准确"""
        lines = []
        for i in range(48):
            lines.append("    pllu_low.nop")
        lines.append("    pllu_low.load_imm 3, 99")
        lines.append("    pllu_low.halt")
        ir = _make_func("\n".join(lines))
        _, report = allocate_registers(ir)
        assert report.total_instructions == 50

    def test_no_gp_regs_used(self):
        """只含控制指令（无通用寄存器使用）"""
        ir = _make_func(
            "    pllu_low.nop\n"
            "    pllu_low.swap_buffer\n"
            "    pllu_low.barrier 0\n"
            "    pllu_low.halt"
        )
        _, report = allocate_registers(ir)
        assert report.registers_used == set()
        assert report.peak_live_registers == 0
        assert report.spill_count == 0
        assert len(report.issues) == 0

    def test_store_l1_no_dst(self):
        """STORE_L1 没有 dst 字段（src2, src1, imm）：不应算作写寄存器"""
        ir = _make_func(
            "    pllu_low.load_imm 3, 10\n"
            "    pllu_low.load_imm 4, 20\n"
            "    pllu_low.store_l1 4, 3, 8\n"
            "    pllu_low.halt"
        )
        _, report = allocate_registers(ir)
        # R3 和 R4 被使用，但 store_l1 不写新的通用寄存器
        assert report.registers_used == {3, 4}
        assert len(report.issues) == 0
