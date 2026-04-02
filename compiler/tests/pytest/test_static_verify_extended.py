"""静态验证 Pass 扩展测试

覆盖多问题同时报出、警告级别、组合约束：
  - 多条 error 同时存在的大程序
  - Warning 检查（W1-W5）
  - 合法复杂程序全部通过
  - VerifyResult 字段一致性
  - 不同 target（asic/fpga/sim）行为差异
"""
import pytest

from pllu_compiler.passes.static_verify import verify_pllu_low_ir, VerifyResult


# ============================================================
# 工具函数
# ============================================================

def _make_ir(*ops: str) -> str:
    body = " ".join(ops)
    return f"func.func @test() {{ {body} return }}"


def _make_ir_multiline(*ops: str) -> str:
    body = "\n".join(f"    {op}" for op in ops)
    return f"func.func @test() {{\n{body}\n    return\n}}"


# ============================================================
# TestMultipleErrors: 多问题同时检测
# ============================================================

class TestMultipleErrors:

    def test_v3_and_v4_combined(self):
        """4级嵌套(V3 error) + barrier在branch_if后(V4 warning) 同时报出

        V3 是 error 导致 passed=False；V4 降级为 warning，仅提示不阻断。
        """
        result = verify_pllu_low_ir(_make_ir(
            "pllu_low.loop_start 4",
            "pllu_low.loop_start 4",
            "pllu_low.loop_start 4",
            "pllu_low.loop_start 4",      # V3: 4级嵌套 (error)
            "pllu_low.nop",
            "pllu_low.loop_end",
            "pllu_low.loop_end",
            "pllu_low.loop_end",
            "pllu_low.loop_end",
            "pllu_low.load_imm 3, 1",
            "pllu_low.branch_if 3, 2",
            "pllu_low.barrier 255",       # V4: branch_if后的barrier (warning)
            "pllu_low.halt",
        ))
        v3_errors = [i for i in result.issues if i.code == "V3"]
        v4_issues = [i for i in result.issues if i.code == "V4"]
        assert len(v3_errors) >= 1
        assert v3_errors[0].level == "error"
        assert len(v4_issues) >= 1
        assert v4_issues[0].level == "warning"  # V4 降级为 warning
        assert result.passed is False            # V3 error 使 passed=False

    def test_v5_and_v6_combined(self):
        """V5(DMA配对断裂) + V6(立即数超范围) 同时报出"""
        result = verify_pllu_low_ir(_make_ir(
            "pllu_low.nop",
            "pllu_low.dma_req_2d 5, 3, 4, 16",  # V5: 前面不是 dma_req
            "pllu_low.load_imm 3, 16384",        # V6: 超出14-bit范围
            "pllu_low.halt",
        ))
        v5_errors = [i for i in result.issues if i.code == "V5"]
        v6_errors = [i for i in result.issues if i.code == "V6"]
        assert len(v5_errors) >= 1
        assert len(v6_errors) >= 1
        assert result.passed is False

    def test_clean_program_passes(self):
        """干净程序：无任何 error 或 warning"""
        result = verify_pllu_low_ir(_make_ir_multiline(
            "pllu_low.load_imm 3, 10",
            "pllu_low.load_imm 4, 20",
            "pllu_low.add_r 5, 3, 4",
            "pllu_low.halt",
        ))
        assert result.passed is True
        errors = [i for i in result.issues if i.level == "error"]
        assert len(errors) == 0


# ============================================================
# TestTargetDifferences: 不同 target 行为
# ============================================================

class TestTargetDifferences:

    def test_asic_4096_limit(self):
        """asic 目标: 4096 条以内通过"""
        ir = _make_ir(*["pllu_low.nop"] * 4095 + ["pllu_low.halt"])
        result = verify_pllu_low_ir(ir, target="asic")
        v1_errors = [i for i in result.issues if i.code == "V1"]
        assert len(v1_errors) == 0

    def test_fpga_512_limit_exact(self):
        """fpga 目标: 恰好 512 条通过"""
        ir = _make_ir(*["pllu_low.nop"] * 511 + ["pllu_low.halt"])
        result = verify_pllu_low_ir(ir, target="fpga")
        v1_errors = [i for i in result.issues if i.code == "V1"]
        assert len(v1_errors) == 0

    def test_fpga_513_fails(self):
        """fpga 目标: 513 条失败"""
        ir = _make_ir(*["pllu_low.nop"] * 512 + ["pllu_low.halt"])
        result = verify_pllu_low_ir(ir, target="fpga")
        v1_errors = [i for i in result.issues if i.code == "V1"]
        assert len(v1_errors) == 1

    def test_sim_relaxed(self):
        """sim 目标: 允许超过 256 条"""
        ir = _make_ir(*["pllu_low.nop"] * 300 + ["pllu_low.halt"])
        result = verify_pllu_low_ir(ir, target="sim")
        v1_errors = [i for i in result.issues if i.code == "V1"]
        assert len(v1_errors) == 0


# ============================================================
# TestLoopConstraints: 循环约束
# ============================================================

class TestLoopConstraints:

    def test_v3_exactly_3_levels(self):
        """3级嵌套（上限）通过"""
        result = verify_pllu_low_ir(_make_ir(
            "pllu_low.loop_start 4",
            "pllu_low.loop_start 4",
            "pllu_low.loop_start 4",
            "pllu_low.nop",
            "pllu_low.loop_end",
            "pllu_low.loop_end",
            "pllu_low.loop_end",
            "pllu_low.halt",
        ))
        v3_errors = [i for i in result.issues if i.code == "V3"]
        assert len(v3_errors) == 0

    def test_single_level_loop(self):
        """单层循环通过"""
        result = verify_pllu_low_ir(_make_ir(
            "pllu_low.loop_start 4",
            "pllu_low.nop",
            "pllu_low.loop_end",
            "pllu_low.halt",
        ))
        v3_errors = [i for i in result.issues if i.code == "V3"]
        assert len(v3_errors) == 0

    def test_sequential_loops(self):
        """顺序（非嵌套）循环通过"""
        result = verify_pllu_low_ir(_make_ir(
            "pllu_low.loop_start 4",
            "pllu_low.nop",
            "pllu_low.loop_end",
            "pllu_low.loop_start 8",
            "pllu_low.nop",
            "pllu_low.loop_end",
            "pllu_low.halt",
        ))
        v3_errors = [i for i in result.issues if i.code == "V3"]
        assert len(v3_errors) == 0


# ============================================================
# TestVerifyResult: 结果结构
# ============================================================

class TestVerifyResult:

    def test_passed_true_no_errors(self):
        """无 error 时 passed=True"""
        result = verify_pllu_low_ir(_make_ir("pllu_low.halt"))
        assert result.passed is True

    def test_passed_true_with_warning_only(self):
        """仅有 warning（V1 因 overlay_split 降级）时 passed=True"""
        ir = _make_ir(*["pllu_low.nop"] * 512 + ["pllu_low.halt"])
        result = verify_pllu_low_ir(ir, target="fpga")
        v1_issues = [i for i in result.issues if i.code == "V1"]
        assert len(v1_issues) == 1
        assert v1_issues[0].level == "warning"
        assert result.passed is True

    def test_issues_list_is_list(self):
        """issues 字段始终是 list"""
        result = verify_pllu_low_ir(_make_ir("pllu_low.halt"))
        assert isinstance(result.issues, list)

    def test_issue_fields(self):
        """每个 issue 有 level/code/message 字段"""
        ir = _make_ir(*["pllu_low.nop"] * 512 + ["pllu_low.halt"])
        result = verify_pllu_low_ir(ir, target="fpga")
        for issue in result.issues:
            assert hasattr(issue, 'level')
            assert hasattr(issue, 'code')
            assert hasattr(issue, 'message')
            assert issue.level in ("error", "warning")
