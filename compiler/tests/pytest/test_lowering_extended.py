"""Lowering pass 扩展测试

覆盖 lower_high_to_low 的深层功能：
  - rms_norm 展开为 5 步序列
  - dma_load/dma_store 方向编码
  - attention 展开为 QK^T + softmax + V
  - ffn 展开（双 gemm + 激活 + 门控）
  - 复合程序（Transformer 层完整 lowering）
  - 边界格式（单行 IR、多参数、空 body）
  - lowering 输出格式验证
"""
import re
import pytest

from pllu_compiler.passes.lowering import lower_high_to_low


# ============================================================
# 工具函数
# ============================================================

def _count_low_ops(low_ir: str) -> int:
    """统计 lowering 输出中 pllu_low.* 指令数"""
    return len(re.findall(r'pllu_low\.\w+', low_ir))


def _has_ops(low_ir: str, *op_names: str) -> bool:
    """检查 lowering 输出中是否包含指定的 pllu_low op"""
    return all(f"pllu_low.{op}" in low_ir for op in op_names)


# ============================================================
# TestRmsNorm: RMS Norm 展开
# ============================================================

class TestRmsNorm:

    def test_rms_norm_produces_5_ops(self):
        """rms_norm 展开为 5 条指令"""
        high_ir = 'func.func @t() { pllu_high.rms_norm 4096, 1.0e-05, 64, 0 return }'
        low_ir = lower_high_to_low(high_ir)
        # 5 步: vec_op(x^2) + reduce_op(sum) + set_lut + lut_exec(rsqrt) + vec_op(mul)
        assert _count_low_ops(low_ir) == 5

    def test_rms_norm_has_lut_for_rsqrt(self):
        """rms_norm 使用 LUT 实现 rsqrt"""
        high_ir = 'func.func @t() { pllu_high.rms_norm 4096, 1.0e-05, 64, 0 return }'
        low_ir = lower_high_to_low(high_ir)
        assert _has_ops(low_ir, "set_lut", "lut_exec")

    def test_rms_norm_has_reduce_sum(self):
        """rms_norm 包含 reduce_op（计算 sum(x^2)）"""
        high_ir = 'func.func @t() { pllu_high.rms_norm 4096, 1.0e-05, 64, 0 return }'
        low_ir = lower_high_to_low(high_ir)
        assert "pllu_low.reduce_op" in low_ir


# ============================================================
# TestDmaOps: DMA 操作
# ============================================================

class TestDmaOps:

    def test_dma_load_generates_req_wait(self):
        """dma_load → dma_req + dma_wait"""
        high_ir = 'func.func @t() { pllu_high.dma_load 0, 0 return }'
        low_ir = lower_high_to_low(high_ir)
        assert _has_ops(low_ir, "dma_req", "dma_wait")
        assert _count_low_ops(low_ir) == 2

    def test_dma_store_generates_req_wait(self):
        """dma_store → dma_req + dma_wait"""
        high_ir = 'func.func @t() { pllu_high.dma_store 0, 0 return }'
        low_ir = lower_high_to_low(high_ir)
        assert _has_ops(low_ir, "dma_req", "dma_wait")

    def test_dma_load_imm_encoding(self):
        """dma_load imm 编码包含 base_sel 和 direction"""
        high_ir = 'func.func @t() { pllu_high.dma_load 1, 0 return }'
        low_ir = lower_high_to_low(high_ir)
        # imm = 256 | (base_sel=1 << 10) | (dir=0 << 12) = 256 + 1024 = 1280
        assert "dma_req 3, 4, 1280" in low_ir


# ============================================================
# TestAttention: Attention 展开
# ============================================================

class TestAttention:

    def test_attention_produces_13_ops(self):
        """attention 展开为 13 条指令（QK^T + scale + softmax + V）"""
        high_ir = 'func.func @t() { pllu_high.attention 32, 8, 64, 2048, 0 return }'
        low_ir = lower_high_to_low(high_ir)
        assert _count_low_ops(low_ir) == 13

    def test_attention_has_two_mac_starts(self):
        """attention 包含 2 次 mac_start（QK^T 和 @V）"""
        high_ir = 'func.func @t() { pllu_high.attention 32, 8, 64, 2048, 0 return }'
        low_ir = lower_high_to_low(high_ir)
        assert low_ir.count("pllu_low.mac_start") == 2

    def test_attention_has_softmax_components(self):
        """attention 包含 softmax 的全部组件"""
        high_ir = 'func.func @t() { pllu_high.attention 32, 8, 64, 2048, 0 return }'
        low_ir = lower_high_to_low(high_ir)
        assert _has_ops(low_ir, "reduce_op", "set_lut", "lut_exec", "vec_op")

    def test_attention_head_dim_in_mac(self):
        """attention head_dim=128 反映在 mac_start K 值"""
        high_ir = 'func.func @t() { pllu_high.attention 32, 8, 128, 2048, 0 return }'
        low_ir = lower_high_to_low(high_ir)
        assert "mac_start 8, 9, 128" in low_ir


# ============================================================
# TestFFN: FFN 展开
# ============================================================

class TestFFN:

    def test_ffn_has_gemm_and_activation(self):
        """ffn → 包含 mac_config + mac_start + set_lut + lut_exec"""
        high_ir = 'func.func @t() { pllu_high.ffn 11008, "silu", 1 return }'
        low_ir = lower_high_to_low(high_ir)
        assert _has_ops(low_ir, "mac_config", "mac_start", "set_lut", "lut_exec")

    def test_ffn_no_gate_shorter(self):
        """ffn has_gate=0 比 has_gate=1 产生更少指令"""
        ir_gate = 'func.func @t() { pllu_high.ffn 11008, "silu", 1 return }'
        ir_no_gate = 'func.func @t() { pllu_high.ffn 11008, "silu", 0 return }'
        low_gate = lower_high_to_low(ir_gate)
        low_no_gate = lower_high_to_low(ir_no_gate)
        assert _count_low_ops(low_no_gate) <= _count_low_ops(low_gate)


# ============================================================
# TestCompositeProgram: 复合程序
# ============================================================

class TestCompositeProgram:

    def test_transformer_layer_full(self):
        """完整 Transformer 层 lowering：包含所有主要 op 类型"""
        high_ir = '''func.func @transformer() {
            pllu_high.rms_norm 4096, 1.0e-05, 64, 0
            pllu_high.gemm 64, 4096, 1, 2
            pllu_high.activation "silu"
            pllu_high.barrier 0
            pllu_high.softmax
            pllu_high.swap_buffer
            pllu_high.halt
            return
        }'''
        low_ir = lower_high_to_low(high_ir)
        # 应包含所有 PlluLow 核心指令类型
        assert _has_ops(low_ir, "vec_op", "reduce_op", "mac_config", "mac_start",
                        "set_lut", "lut_exec", "barrier", "swap_buffer", "halt")

    def test_multiple_gemm_different_precision(self):
        """多个 gemm 使用不同精度"""
        high_ir = '''func.func @test() {
            pllu_high.gemm 64, 4096, 1, 0
            pllu_high.gemm 64, 4096, 1, 2
            return
        }'''
        low_ir = lower_high_to_low(high_ir)
        # 应有 mac_config 0 和 mac_config 2
        assert "mac_config 0" in low_ir
        assert "mac_config 2" in low_ir

    def test_reduce_sum_and_max(self):
        """reduce "sum" 和 "max" 各自独立 lowering"""
        high_ir = '''func.func @test() {
            pllu_high.reduce "sum", 8
            pllu_high.reduce "max", 8
            return
        }'''
        low_ir = lower_high_to_low(high_ir)
        assert low_ir.count("pllu_low.reduce_op") == 2


# ============================================================
# TestFormatEdgeCases: 格式边界
# ============================================================

class TestFormatEdgeCases:

    def test_single_line_format(self):
        """单行 IR 格式正确解析"""
        high_ir = 'func.func @t() { pllu_high.swap_buffer pllu_high.barrier 0 pllu_high.halt return }'
        low_ir = lower_high_to_low(high_ir)
        assert _has_ops(low_ir, "swap_buffer", "barrier", "halt")

    def test_empty_function_body(self):
        """空 func body：输出仍是合法 IR"""
        high_ir = 'func.func @t() { return }'
        low_ir = lower_high_to_low(high_ir)
        assert 'func.func @' in low_ir
        assert 'return' in low_ir

    def test_output_has_func_wrapper(self):
        """lowering 输出包含 func.func 包装"""
        high_ir = 'func.func @my_func() { pllu_high.halt return }'
        low_ir = lower_high_to_low(high_ir)
        assert 'func.func @my_func' in low_ir

    def test_elementwise_all_opcodes(self):
        """所有 elementwise 类型都能正确 lower"""
        for op_name, expected_code in [("add", 0), ("sub", 1), ("mul", 2), ("max", 3)]:
            high_ir = f'func.func @t() {{ pllu_high.elementwise "{op_name}" return }}'
            low_ir = lower_high_to_low(high_ir)
            assert f"vec_op 5, 3, 4, {expected_code}" in low_ir

    def test_lowering_roundtrip_parseable(self):
        """lowering 输出可被 ISA 编码器处理"""
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir
        high_ir = '''func.func @test() {
            pllu_high.gemm 1, 64, 1, 2
            pllu_high.halt
            return
        }'''
        low_ir = lower_high_to_low(high_ir)
        codes = encode_pllu_low_ir(low_ir)
        # gemm → 4 条 + halt → 1 条 = 5 条
        assert len(codes) == 5
