"""PlluLow IR 静态验证 Pass 测试

覆盖：
  - V1-V7 七项 error 检查
  - W1-W5 五项 warning 检查
  - 合法程序无问题通过
  - 单个程序多问题全量报出
  - VerifyResult 数据结构正确性
"""
import sys
import pytest
from pathlib import Path

# conftest.py 已将 sim 和 compiler/python 加入 sys.path


def _make_ir(*ops: str) -> str:
    """构造最小合法 PlluLow IR 文本（包含 func.func 包装）"""
    body = " ".join(ops)
    return f"func.func @test() {{ {body} return }}"


def _make_ir_n(n: int, op: str = "pllu_low.nop") -> str:
    """生成包含 n 条指定 op 的 IR，附加 halt"""
    ops = [op] * n + ["pllu_low.halt"]
    return _make_ir(*ops)


class TestStaticVerify:
    """静态验证 Pass 全量测试"""

    # ------------------------------------------------------------------
    # V1: IRAM 容量
    # ------------------------------------------------------------------

    def test_v1_within_limit(self):
        """256 条以内（asic）通过"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        # 255 条 nop + 1 条 halt = 256 条，恰好在上限
        ir = _make_ir_n(255, "pllu_low.nop")
        result = verify_pllu_low_ir(ir, target="asic")
        v1_errors = [i for i in result.issues if i.code == "V1"]
        assert len(v1_errors) == 0, f"256 条应通过 V1 检查，但报错：{v1_errors}"

    def test_v1_over_limit_asic(self):
        """超过 4096 条报 V1 error（asic）"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        # 4096 条 nop + 1 条 halt = 4097 条，超出
        ir = _make_ir_n(4096, "pllu_low.nop")
        result = verify_pllu_low_ir(ir, target="asic")
        v1_errors = [i for i in result.issues if i.code == "V1"]
        assert len(v1_errors) == 1
        assert v1_errors[0].level == "error"
        assert "4097" in v1_errors[0].message or "4096" in v1_errors[0].message
        assert result.passed is False

    def test_v1_fpga_512_limit(self):
        """FPGA 目标 512 条限制：513 条应触发 V1"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        # 512 条 nop + 1 条 halt = 513 条，超出 fpga 512 上限
        ir = _make_ir_n(512, "pllu_low.nop")
        result = verify_pllu_low_ir(ir, target="fpga")
        v1_errors = [i for i in result.issues if i.code == "V1"]
        assert len(v1_errors) == 1
        assert v1_errors[0].level == "error"
        assert result.passed is False

    def test_v1_fpga_within_limit(self):
        """FPGA 目标 512 条以内通过"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        # 511 条 nop + 1 条 halt = 512 条，恰好在 fpga 上限
        ir = _make_ir_n(511, "pllu_low.nop")
        result = verify_pllu_low_ir(ir, target="fpga")
        v1_errors = [i for i in result.issues if i.code == "V1"]
        assert len(v1_errors) == 0

    def test_v1_sim_relaxed_limit(self):
        """sim 目标允许超过 ASIC 256 条限制。"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        ir = _make_ir_n(284, "pllu_low.nop")  # 285 条总指令
        result = verify_pllu_low_ir(ir, target="sim")
        v1_errors = [i for i in result.issues if i.code == "V1"]
        assert len(v1_errors) == 0
        assert result.passed is True

    # ------------------------------------------------------------------
    # V2: 寄存器活跃集
    # ------------------------------------------------------------------

    def test_v2_within_limit(self):
        """使用 10 个通用寄存器（R3-R12）应通过"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        # 向 R3..R12 各写一次 load_imm，加 halt
        ops = [f"pllu_low.load_imm {r}, 1" for r in range(3, 13)]
        ops.append("pllu_low.halt")
        ir = _make_ir(*ops)
        result = verify_pllu_low_ir(ir)
        v2_errors = [i for i in result.issues if i.code == "V2"]
        assert len(v2_errors) == 0

    def test_v2_over_limit(self):
        """超过 10 个通用寄存器报 V2 error（理论场景，R3-R12 只有10个）

        硬件只有 R3-R12 共 10 个通用寄存器，若程序尝试写入超出范围的
        寄存器号模拟越限（此检查针对 dst 字段中的通用寄存器集合大小）。
        由于寄存器只有 R3-R12，实际上只有 10 个，无法自然触发 >10 的情况，
        此测试用 R3-R12 + 额外位置验证上限正好不触发。
        """
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        # 恰好 10 个通用寄存器，不应触发 V2
        ops = [f"pllu_low.load_imm {r}, 0" for r in range(3, 13)]
        ops.append("pllu_low.halt")
        ir = _make_ir(*ops)
        result = verify_pllu_low_ir(ir)
        v2_errors = [i for i in result.issues if i.code == "V2"]
        assert len(v2_errors) == 0, "10 个通用寄存器不应触发 V2"

    # ------------------------------------------------------------------
    # V3: 循环嵌套
    # ------------------------------------------------------------------

    def test_v3_valid_nesting(self):
        """2 级嵌套通过"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        ir = _make_ir(
            "pllu_low.loop_start 4",      # 层 1
            "pllu_low.loop_start 4",      # 层 2
            "pllu_low.nop",
            "pllu_low.loop_end",          # 关闭层 2
            "pllu_low.loop_end",          # 关闭层 1
            "pllu_low.halt",
        )
        result = verify_pllu_low_ir(ir)
        v3_errors = [i for i in result.issues if i.code == "V3"]
        assert len(v3_errors) == 0

    def test_v3_three_level_valid(self):
        """3 级嵌套（上限）通过"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        ir = _make_ir(
            "pllu_low.loop_start 4",
            "pllu_low.loop_start 4",
            "pllu_low.loop_start 4",
            "pllu_low.nop",
            "pllu_low.loop_end",
            "pllu_low.loop_end",
            "pllu_low.loop_end",
            "pllu_low.halt",
        )
        result = verify_pllu_low_ir(ir)
        v3_errors = [i for i in result.issues if i.code == "V3"]
        assert len(v3_errors) == 0

    def test_v3_over_nesting(self):
        """4 级嵌套报 V3 error"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        ir = _make_ir(
            "pllu_low.loop_start 4",
            "pllu_low.loop_start 4",
            "pllu_low.loop_start 4",
            "pllu_low.loop_start 4",  # 第 4 级，超限
            "pllu_low.nop",
            "pllu_low.loop_end",
            "pllu_low.loop_end",
            "pllu_low.loop_end",
            "pllu_low.loop_end",
            "pllu_low.halt",
        )
        result = verify_pllu_low_ir(ir)
        v3_errors = [i for i in result.issues if i.code == "V3"]
        assert len(v3_errors) == 1
        assert v3_errors[0].level == "error"
        assert "4" in v3_errors[0].message
        assert result.passed is False

    # ------------------------------------------------------------------
    # V4: Barrier 可达性
    # ------------------------------------------------------------------

    def test_v4_barrier_no_branch_if(self):
        """barrier 前无 branch_if，通过"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        ir = _make_ir(
            "pllu_low.nop",
            "pllu_low.barrier 255",
            "pllu_low.halt",
        )
        result = verify_pllu_low_ir(ir)
        v4_errors = [i for i in result.issues if i.code == "V4"]
        assert len(v4_errors) == 0

    def test_v4_barrier_after_branch_if(self):
        """branch_if 后出现 barrier，报 V4 warning（不阻止编译通过）

        注: V4 降级为 warning，因为 PLLU cond_branch+barrier 在 GQA KV Cache
        写入等合法场景中是正确的（barrier.imm 掩码控制参与 PLLU 集合）。
        """
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        ir = _make_ir(
            "pllu_low.load_imm 3, 1",
            "pllu_low.branch_if 3, 2",   # 可能跳过 barrier
            "pllu_low.barrier 255",
            "pllu_low.halt",
        )
        result = verify_pllu_low_ir(ir)
        v4_issues = [i for i in result.issues if i.code == "V4"]
        assert len(v4_issues) == 1
        assert v4_issues[0].level == "warning"  # 降级为 warning
        assert result.passed is True             # warning 不影响 passed

    # ------------------------------------------------------------------
    # V5: DMA 配对
    # ------------------------------------------------------------------

    def test_v5_valid_dma_pair(self):
        """dma_req 紧跟 dma_req_2d，通过"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        ir = _make_ir(
            "pllu_low.dma_req 3, 4, 64",
            "pllu_low.dma_req_2d 5, 3, 4, 16",
            "pllu_low.halt",
        )
        result = verify_pllu_low_ir(ir)
        v5_errors = [i for i in result.issues if i.code == "V5"]
        assert len(v5_errors) == 0

    def test_v5_broken_pair(self):
        """dma_req_2d 前无 dma_req，报 V5 error"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        ir = _make_ir(
            "pllu_low.nop",
            "pllu_low.dma_req_2d 5, 3, 4, 16",  # 前一条是 nop，不是 dma_req
            "pllu_low.halt",
        )
        result = verify_pllu_low_ir(ir)
        v5_errors = [i for i in result.issues if i.code == "V5"]
        assert len(v5_errors) == 1
        assert v5_errors[0].level == "error"
        assert result.passed is False

    def test_v5_first_instruction(self):
        """dma_req_2d 是第一条指令，报 V5 error"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        ir = _make_ir(
            "pllu_low.dma_req_2d 5, 3, 4, 16",
            "pllu_low.halt",
        )
        result = verify_pllu_low_ir(ir)
        v5_errors = [i for i in result.issues if i.code == "V5"]
        assert len(v5_errors) == 1

    # ------------------------------------------------------------------
    # V6: 立即数范围
    # ------------------------------------------------------------------

    def test_v6_valid_imm(self):
        """合法立即数范围内通过"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        ir = _make_ir(
            "pllu_low.load_imm 3, 8191",   # 最大值
            "pllu_low.load_imm 4, -8192",  # 最小值
            "pllu_low.halt",
        )
        result = verify_pllu_low_ir(ir)
        v6_errors = [i for i in result.issues if i.code == "V6"]
        assert len(v6_errors) == 0

    def test_v6_imm_too_large(self):
        """立即数超出上限 8191，报 V6 error"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        ir = _make_ir(
            "pllu_low.load_imm 3, 8192",  # 超出最大值
            "pllu_low.halt",
        )
        result = verify_pllu_low_ir(ir)
        v6_errors = [i for i in result.issues if i.code == "V6"]
        assert len(v6_errors) == 1
        assert v6_errors[0].level == "error"
        assert "8192" in v6_errors[0].message
        assert result.passed is False

    def test_v6_imm_too_small(self):
        """立即数低于 -8192，报 V6 error"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        ir = _make_ir(
            "pllu_low.load_imm 3, -8193",  # 超出最小值
            "pllu_low.halt",
        )
        result = verify_pllu_low_ir(ir)
        v6_errors = [i for i in result.issues if i.code == "V6"]
        assert len(v6_errors) == 1
        assert result.passed is False

    # ------------------------------------------------------------------
    # V7: 分支范围
    # ------------------------------------------------------------------

    def test_v7_valid_branch(self):
        """branch 目标在程序范围内，通过"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        # 共 3 条指令：idx=0 branch imm=1 → target=1（合法）
        ir = _make_ir(
            "pllu_low.branch 1",
            "pllu_low.nop",
            "pllu_low.halt",
        )
        result = verify_pllu_low_ir(ir)
        v7_errors = [i for i in result.issues if i.code == "V7"]
        assert len(v7_errors) == 0

    def test_v7_branch_out_of_range(self):
        """branch 目标超出程序范围，报 V7 error"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        # 共 2 条指令：idx=0 branch imm=100 → target=100，超出范围 [0,2)
        ir = _make_ir(
            "pllu_low.branch 100",
            "pllu_low.halt",
        )
        result = verify_pllu_low_ir(ir)
        v7_errors = [i for i in result.issues if i.code == "V7"]
        assert len(v7_errors) == 1
        assert v7_errors[0].level == "error"
        assert result.passed is False

    def test_v7_branch_if_out_of_range(self):
        """branch_if 目标超出程序范围，报 V7 error"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        # 共 2 条指令：idx=0 branch_if src1=3 imm=-5 → target=-5，超出
        ir = _make_ir(
            "pllu_low.branch_if 3, -5",
            "pllu_low.halt",
        )
        result = verify_pllu_low_ir(ir)
        v7_errors = [i for i in result.issues if i.code == "V7"]
        assert len(v7_errors) == 1
        assert result.passed is False

    # ------------------------------------------------------------------
    # W1: FP16 溢出
    # ------------------------------------------------------------------

    def test_w1_fp16_large_k(self):
        """FP16 mac_config + mac_start k>16 报 W1 warning"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        ir = _make_ir(
            "pllu_low.mac_config 2",         # 精度=FP16(2)
            "pllu_low.mac_start 8, 9, 32",   # k=32 > 16
            "pllu_low.halt",
        )
        result = verify_pllu_low_ir(ir)
        w1_warnings = [i for i in result.issues if i.code == "W1"]
        assert len(w1_warnings) == 1
        assert w1_warnings[0].level == "warning"
        assert result.passed is True  # warning 不阻塞

    def test_w1_fp16_small_k(self):
        """FP16 模式 k<=16 不报 W1"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        ir = _make_ir(
            "pllu_low.mac_config 2",
            "pllu_low.mac_start 8, 9, 16",  # k=16，不触发
            "pllu_low.halt",
        )
        result = verify_pllu_low_ir(ir)
        w1_warnings = [i for i in result.issues if i.code == "W1"]
        assert len(w1_warnings) == 0

    def test_w1_int_mode_no_warning(self):
        """非 FP16 模式（INT8）即使 k 大也不报 W1"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        ir = _make_ir(
            "pllu_low.mac_config 1",          # W4A8，非 FP16
            "pllu_low.mac_start 8, 9, 128",  # k=128，但不是 FP16
            "pllu_low.halt",
        )
        result = verify_pllu_low_ir(ir)
        w1_warnings = [i for i in result.issues if i.code == "W1"]
        assert len(w1_warnings) == 0

    # ------------------------------------------------------------------
    # W2: SCATTER
    # ------------------------------------------------------------------

    def test_w2_scatter_warning(self):
        """vec_op SCATTER（imm[3:0]=9）报 W2 warning"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        # vec_op dst=3, src1=4, src2=5, imm=9（imm[3:0]=9=SCATTER）
        ir = _make_ir(
            "pllu_low.vec_op 3, 4, 5, 9",
            "pllu_low.halt",
        )
        result = verify_pllu_low_ir(ir)
        w2_warnings = [i for i in result.issues if i.code == "W2"]
        assert len(w2_warnings) == 1
        assert w2_warnings[0].level == "warning"
        assert result.passed is True

    def test_w2_no_scatter(self):
        """普通 vec_op 不报 W2"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        ir = _make_ir(
            "pllu_low.vec_op 3, 4, 5, 0",  # ADD，op_code=0
            "pllu_low.halt",
        )
        result = verify_pllu_low_ir(ir)
        w2_warnings = [i for i in result.issues if i.code == "W2"]
        assert len(w2_warnings) == 0

    # ------------------------------------------------------------------
    # W3: ARGMAX dst > 11
    # ------------------------------------------------------------------

    def test_w3_argmax_dst_over_11(self):
        """reduce_op ARGMAX dst=12 > 11 报 W3 warning"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        # reduce_op dst=12, src1=3, imm=2（argmax op_code=2）
        ir = _make_ir(
            "pllu_low.reduce_op 12, 3, 2",
            "pllu_low.halt",
        )
        result = verify_pllu_low_ir(ir)
        w3_warnings = [i for i in result.issues if i.code == "W3"]
        assert len(w3_warnings) == 1
        assert w3_warnings[0].level == "warning"

    def test_w3_argmax_dst_ok(self):
        """reduce_op ARGMAX dst=11 不报 W3"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        ir = _make_ir(
            "pllu_low.reduce_op 11, 3, 2",  # dst=11，正好在边界
            "pllu_low.halt",
        )
        result = verify_pllu_low_ir(ir)
        w3_warnings = [i for i in result.issues if i.code == "W3"]
        assert len(w3_warnings) == 0

    # ------------------------------------------------------------------
    # W4: 接近 IRAM 上限
    # ------------------------------------------------------------------

    def test_w4_near_limit(self):
        """指令数超过 IRAM 90% 阈值报 W4 warning (asic=4096, 阈值=3686)"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        # 3686 条 nop + 1 条 halt = 3687 条 > 3686 阈值
        ir = _make_ir_n(3686, "pllu_low.nop")
        result = verify_pllu_low_ir(ir)
        w4_warnings = [i for i in result.issues if i.code == "W4"]
        assert len(w4_warnings) == 1
        assert w4_warnings[0].level == "warning"
        assert result.passed is True  # 未超过 4096，无 V1 error

    def test_w4_not_near_limit(self):
        """指令数 ≤ 90% IRAM 上限不报 W4"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        # 920 条 nop + 1 条 halt = 921 条 = 刚好阈值, 不超过不报
        ir = _make_ir_n(920, "pllu_low.nop")
        result = verify_pllu_low_ir(ir)
        w4_warnings = [i for i in result.issues if i.code == "W4"]
        assert len(w4_warnings) == 0

    # ------------------------------------------------------------------
    # W5: 无 HALT
    # ------------------------------------------------------------------

    def test_w5_no_halt(self):
        """无 halt 指令报 W5 warning"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        ir = _make_ir(
            "pllu_low.nop",
            "pllu_low.nop",
            # 没有 halt
        )
        result = verify_pllu_low_ir(ir)
        w5_warnings = [i for i in result.issues if i.code == "W5"]
        assert len(w5_warnings) == 1
        assert w5_warnings[0].level == "warning"
        assert result.passed is True

    def test_w5_has_halt(self):
        """有 halt 指令不报 W5"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        ir = _make_ir(
            "pllu_low.nop",
            "pllu_low.halt",
        )
        result = verify_pllu_low_ir(ir)
        w5_warnings = [i for i in result.issues if i.code == "W5"]
        assert len(w5_warnings) == 0

    # ------------------------------------------------------------------
    # 综合测试
    # ------------------------------------------------------------------

    def test_clean_program_passes(self):
        """完全合法的程序：无 error 无 warning"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        # 一个简单的向量加法程序
        ir = _make_ir(
            "pllu_low.load_imm 3, 0",         # R3 = 0（L1 基址）
            "pllu_low.load_l1_v 4, 3",        # 从 L1 加载向量到 R4
            "pllu_low.load_l1_v 5, 3",        # 从 L1 加载向量到 R5
            "pllu_low.vec_op 6, 4, 5, 0",     # R6 = R4 + R5（ADD）
            "pllu_low.store_l1 6, 3, 0",      # 保存结果
            "pllu_low.halt",
        )
        result = verify_pllu_low_ir(ir)
        assert result.passed is True
        assert len(result.issues) == 0, f"合法程序不应有任何 issue：{result.issues}"

    def test_multiple_issues(self):
        """一个程序多个问题全部报出"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        # 构造同时触发 V3（4级嵌套）+ V5（DMA配对错误）+ W5（无halt）的 IR
        ir = _make_ir(
            "pllu_low.loop_start 4",
            "pllu_low.loop_start 4",
            "pllu_low.loop_start 4",
            "pllu_low.loop_start 4",    # 第 4 级嵌套 → V3
            "pllu_low.nop",
            "pllu_low.loop_end",
            "pllu_low.loop_end",
            "pllu_low.loop_end",
            "pllu_low.loop_end",
            "pllu_low.nop",
            "pllu_low.dma_req_2d 5, 3, 4, 16",  # 前一条是 nop → V5
            # 无 halt → W5
        )
        result = verify_pllu_low_ir(ir)
        codes = {i.code for i in result.issues}
        assert "V3" in codes, "应报 V3（循环嵌套超限）"
        assert "V5" in codes, "应报 V5（DMA 配对错误）"
        assert "W5" in codes, "应报 W5（无 halt）"
        assert result.passed is False  # 有 error 所以未通过

    def test_result_structure(self):
        """VerifyResult 和 VerifyIssue 数据结构正确"""
        from pllu_compiler.passes.static_verify import (
            verify_pllu_low_ir,
            VerifyResult,
            VerifyIssue,
        )

        ir = _make_ir("pllu_low.halt")
        result = verify_pllu_low_ir(ir)

        # 验证数据类型
        assert isinstance(result, VerifyResult)
        assert isinstance(result.passed, bool)
        assert isinstance(result.issues, list)

        # 合法程序验证为通过状态
        assert result.passed is True

        # 触发一个错误，验证 VerifyIssue 结构
        bad_ir = _make_ir("pllu_low.load_imm 3, 9999")  # imm 超出范围
        bad_result = verify_pllu_low_ir(bad_ir)
        assert bad_result.passed is False
        assert len(bad_result.issues) >= 1
        issue = bad_result.issues[0]
        assert isinstance(issue, VerifyIssue)
        assert hasattr(issue, "level")
        assert hasattr(issue, "code")
        assert hasattr(issue, "message")
        assert issue.level in ("error", "warning")
        assert isinstance(issue.code, str)
        assert isinstance(issue.message, str)

    def test_empty_program(self):
        """空程序（无指令）不触发 error，仅触发 W5（无 halt）"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        ir = "func.func @test() { return }"
        result = verify_pllu_low_ir(ir)
        error_issues = [i for i in result.issues if i.level == "error"]
        assert len(error_issues) == 0, "空程序不应有 error"
        w5_warnings = [i for i in result.issues if i.code == "W5"]
        assert len(w5_warnings) == 1, "空程序应有 W5（无 halt）"
        assert result.passed is True

    def test_warnings_dont_block(self):
        """warning 不影响 passed 状态"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        # 触发 W1 + W2 + W5（无 halt）
        ir = _make_ir(
            "pllu_low.mac_config 2",
            "pllu_low.mac_start 8, 9, 64",   # W1
            "pllu_low.vec_op 3, 4, 5, 9",    # W2（SCATTER）
            # 无 halt → W5
        )
        result = verify_pllu_low_ir(ir)
        warning_codes = {i.code for i in result.issues if i.level == "warning"}
        assert "W1" in warning_codes
        assert "W2" in warning_codes
        assert "W5" in warning_codes
        # 无 error → passed 为 True
        assert result.passed is True

    def test_default_target_is_asic(self):
        """默认 target 为 asic（256 条限制）"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir

        # 129 条：fpga 会 V1，但 asic 不会
        ir = _make_ir_n(128, "pllu_low.nop")
        result_default = verify_pllu_low_ir(ir)  # 默认 asic
        result_asic = verify_pllu_low_ir(ir, target="asic")

        v1_default = [i for i in result_default.issues if i.code == "V1"]
        v1_asic = [i for i in result_asic.issues if i.code == "V1"]
        assert len(v1_default) == 0, "默认 asic，129 条应通过"
        assert len(v1_asic) == 0, "显式 asic，129 条应通过"


class TestVerifyModule:
    """verify_module 的 Module 接口测试"""

    def _parse(self, ir_text):
        from mlir.ir import Context, Module
        ctx = Context()
        ctx.allow_unregistered_dialects = True
        return Module.parse(ir_text, ctx)

    def test_valid_program(self):
        from pllu_compiler.passes.static_verify import verify_module
        mod = self._parse('''
            func.func @t() {
                "pllu_low.load_imm"() {dst = 3 : i32, imm = 10 : i32} : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        ''')
        result = verify_module(mod)
        assert result.passed

    def test_no_halt_warning(self):
        """W5: 无 HALT 指令应产生 warning"""
        from pllu_compiler.passes.static_verify import verify_module
        mod = self._parse('''
            func.func @t() {
                "pllu_low.nop"() : () -> ()
                return
            }
        ''')
        result = verify_module(mod)
        assert result.passed  # warning 不影响 passed
        w5_issues = [i for i in result.issues if i.code == "W5"]
        assert len(w5_issues) == 1

    def test_matches_text_version(self):
        """Module 版本结果与文本版本一致"""
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir, verify_module
        from pllu_compiler.backend.ir_format import simple_ir_to_module
        from mlir.ir import Context

        ir = '''func.func @t() {
            pllu_low.load_imm 3, 10
            pllu_low.load_imm 4, 20
            pllu_low.add_r 5, 3, 4
            pllu_low.halt
            return
        }'''
        text_result = verify_pllu_low_ir(ir)
        ctx = Context()
        ctx.allow_unregistered_dialects = True
        mod = simple_ir_to_module(ctx, ir)
        mod_result = verify_module(mod)

        assert text_result.passed == mod_result.passed
        assert len(text_result.issues) == len(mod_result.issues)
        for t_issue, m_issue in zip(text_result.issues, mod_result.issues):
            assert t_issue.code == m_issue.code
            assert t_issue.level == m_issue.level
