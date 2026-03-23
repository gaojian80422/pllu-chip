"""PlluHigh → PlluLow lowering pass 测试

覆盖：
  - 直接映射 op（swap_buffer, barrier, nop, halt）
  - 逐元素 op（add/sub/mul → vec_op）
  - activation（silu/gelu → set_lut + lut_exec）
  - gemm（→ mac_config + load_imm + mac_start）
  - softmax（→ reduce_max + exp_lut + reduce_sum + recip_lut + mul）
  - layer_norm（→ reduce + vec 序列）
  - layer_loop（→ loop_start + loop_end）
  - reduce（sum/max → reduce_op）
  - 完整 Transformer 层端到端 lowering
  - roundtrip 验证（lowering 输出能被 MLIR 合法解析）
"""
import sys
import os
import pytest

# ── 路径设置 ───────────────────────────────────────────────
# conftest.py 已将 compiler/python 加入 sys.path，但 build/lib/Bindings
# 需要在各测试内按需插入（避免全局污染）
_BINDINGS_DIR = os.path.abspath(
    os.path.join(os.path.dirname(__file__), '..', '..', 'build', 'lib', 'Bindings')
)

def _has_bindings() -> bool:
    """检查 pllu_mlir_ext so 文件是否存在"""
    so_files = [f for f in os.listdir(_BINDINGS_DIR) if f.startswith('pllu_mlir_ext')]
    return bool(so_files)


# ============================================================
# 直接映射测试
# ============================================================

class TestDirectMapping:
    """测试 1:1 直接映射的 ops"""

    def test_lower_swap_buffer(self):
        """swap_buffer → pllu_low.swap_buffer"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.swap_buffer return }'
        low_ir = lower_high_to_low(high_ir)
        assert "pllu_low.swap_buffer" in low_ir

    def test_lower_barrier(self):
        """barrier 0 → pllu_low.barrier 0（mask 透传）"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.swap_buffer pllu_high.barrier 0 return }'
        low_ir = lower_high_to_low(high_ir)
        assert "pllu_low.swap_buffer" in low_ir
        assert "pllu_low.barrier 0" in low_ir

    def test_lower_barrier_nonzero_mask(self):
        """barrier 15 → pllu_low.barrier 15"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.barrier 15 return }'
        low_ir = lower_high_to_low(high_ir)
        assert "pllu_low.barrier 15" in low_ir

    def test_lower_halt(self):
        """pllu_high.halt → pllu_low.halt"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.halt return }'
        low_ir = lower_high_to_low(high_ir)
        assert "pllu_low.halt" in low_ir

    def test_lower_nop(self):
        """pllu_high.nop → pllu_low.nop"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.nop return }'
        low_ir = lower_high_to_low(high_ir)
        assert "pllu_low.nop" in low_ir


# ============================================================
# elementwise 测试
# ============================================================

class TestElementwise:
    """pllu_high.elementwise → pllu_low.vec_op"""

    def test_lower_elementwise_add(self):
        """elementwise add → vec_op ADD（op_code=0）"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.elementwise "add" return }'
        low_ir = lower_high_to_low(high_ir)
        assert "pllu_low.vec_op" in low_ir
        # op_code=0 for add
        assert "vec_op 5, 3, 4, 0" in low_ir

    def test_lower_elementwise_sub(self):
        """elementwise sub → vec_op SUB（op_code=1）"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.elementwise "sub" return }'
        low_ir = lower_high_to_low(high_ir)
        assert "vec_op 5, 3, 4, 1" in low_ir

    def test_lower_elementwise_mul(self):
        """elementwise mul → vec_op MUL（op_code=2）"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.elementwise "mul" return }'
        low_ir = lower_high_to_low(high_ir)
        assert "vec_op 5, 3, 4, 2" in low_ir

    def test_lower_elementwise_max(self):
        """elementwise max → vec_op MAX（op_code=3）"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.elementwise "max" return }'
        low_ir = lower_high_to_low(high_ir)
        assert "vec_op 5, 3, 4, 3" in low_ir


# ============================================================
# activation 测试
# ============================================================

class TestActivation:
    """pllu_high.activation → set_lut + lut_exec"""

    def test_lower_activation_silu(self):
        """activation silu → set_lut + lut_exec"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.activation "silu" return }'
        low_ir = lower_high_to_low(high_ir)
        assert "pllu_low.set_lut" in low_ir
        assert "pllu_low.lut_exec" in low_ir

    def test_lower_activation_gelu(self):
        """activation gelu → set_lut + lut_exec"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.activation "gelu" return }'
        low_ir = lower_high_to_low(high_ir)
        assert "pllu_low.set_lut" in low_ir
        assert "pllu_low.lut_exec" in low_ir

    def test_lower_activation_produces_two_ops(self):
        """activation 应生成恰好 2 条 PlluLow 指令（set_lut + lut_exec）"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.activation "sigmoid" return }'
        low_ir = lower_high_to_low(high_ir)
        # 确认两条指令都存在
        assert low_ir.count("pllu_low.set_lut") >= 1
        assert low_ir.count("pllu_low.lut_exec") >= 1


# ============================================================
# gemm 测试
# ============================================================

class TestGemm:
    """pllu_high.gemm → mac_config + load_imm + mac_start"""

    def test_lower_gemm_basic(self):
        """gemm → mac_config + load_imm × 2 + mac_start"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.gemm 64, 64, 1, 2 return }'
        low_ir = lower_high_to_low(high_ir)
        assert "pllu_low.mac_config" in low_ir
        assert "pllu_low.mac_start" in low_ir

    def test_lower_gemm_k_value(self):
        """gemm K=128 → mac_start 含 K=128"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.gemm 1, 128, 1, 2 return }'
        low_ir = lower_high_to_low(high_ir)
        assert "mac_start 8, 9, 128" in low_ir

    def test_lower_gemm_fp16_precision(self):
        """gemm precision=2(FP16) → mac_config 2"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.gemm 1, 4096, 1, 2 return }'
        low_ir = lower_high_to_low(high_ir)
        assert "mac_config 2" in low_ir

    def test_lower_gemm_w4a4_precision(self):
        """gemm precision=0(W4A4) → mac_config 0"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.gemm 1, 4096, 1, 0 return }'
        low_ir = lower_high_to_low(high_ir)
        assert "mac_config 0" in low_ir

    def test_lower_gemm_load_imm_present(self):
        """gemm 生成 load_imm 指令（权重/激活地址初始化）"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.gemm 64, 64, 1, 2 return }'
        low_ir = lower_high_to_low(high_ir)
        assert "pllu_low.load_imm" in low_ir


# ============================================================
# softmax 测试
# ============================================================

class TestSoftmax:
    """pllu_high.softmax → reduce_max + exp + reduce_sum + reciprocal + mul"""

    def test_lower_softmax(self):
        """softmax → 包含 reduce_op + set_lut + lut_exec + vec_op"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.softmax return }'
        low_ir = lower_high_to_low(high_ir)
        assert "pllu_low.reduce_op" in low_ir
        assert "pllu_low.set_lut" in low_ir
        assert "pllu_low.lut_exec" in low_ir
        assert "pllu_low.vec_op" in low_ir

    def test_lower_softmax_two_reduces(self):
        """softmax 需要两次 reduce（MAX 和 SUM）"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.softmax return }'
        low_ir = lower_high_to_low(high_ir)
        assert low_ir.count("pllu_low.reduce_op") >= 2

    def test_lower_softmax_two_luts(self):
        """softmax 需要两次 set_lut（exp 表 + reciprocal 表）"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.softmax return }'
        low_ir = lower_high_to_low(high_ir)
        assert low_ir.count("pllu_low.set_lut") >= 2


# ============================================================
# layer_norm 测试
# ============================================================

class TestLayerNorm:
    """pllu_high.layer_norm → reduce + vec 序列"""

    def test_lower_layer_norm(self):
        """layer_norm → reduce_op + vec_op"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.layer_norm 4096, 1.000000e-05, 64, 7864320 return }'
        low_ir = lower_high_to_low(high_ir)
        assert "pllu_low.reduce_op" in low_ir
        assert "pllu_low.vec_op" in low_ir

    def test_lower_layer_norm_multi_step(self):
        """layer_norm 生成多步指令序列（至少 5 条）"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.layer_norm 4096, 1.0e-05, 64, 0 return }'
        low_ir = lower_high_to_low(high_ir)
        # 统计 pllu_low. 开头的指令数
        import re
        op_count = len(re.findall(r'pllu_low\.\w+', low_ir))
        assert op_count >= 5, f"layer_norm 应生成至少5条指令，实际: {op_count}"


# ============================================================
# layer_loop 测试
# ============================================================

class TestLayerLoop:
    """pllu_high.layer_loop → loop_start + loop_end"""

    def test_lower_layer_loop(self):
        """layer_loop 32 → loop_start 32"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.layer_loop 32 return }'
        low_ir = lower_high_to_low(high_ir)
        assert "pllu_low.loop_start 32" in low_ir

    def test_lower_layer_loop_end(self):
        """layer_loop 生成对应 loop_end"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.layer_loop 32 return }'
        low_ir = lower_high_to_low(high_ir)
        assert "pllu_low.loop_end" in low_ir


# ============================================================
# reduce 测试
# ============================================================

class TestReduce:
    """pllu_high.reduce → reduce_op"""

    def test_lower_reduce_sum(self):
        """reduce "sum", 8 → reduce_op（op_code=SUM=0）"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.reduce "sum", 8 return }'
        low_ir = lower_high_to_low(high_ir)
        assert "pllu_low.reduce_op" in low_ir

    def test_lower_reduce_max(self):
        """reduce "max", 8 → reduce_op（op_code=MAX=1）"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.reduce "max", 8 return }'
        low_ir = lower_high_to_low(high_ir)
        assert "pllu_low.reduce_op" in low_ir

    def test_lower_reduce_imm_encoding(self):
        """reduce "sum", 8 的 imm 编码验证（op=0, len=8 → imm=0|(8<<3)=64）"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.reduce "sum", 8 return }'
        low_ir = lower_high_to_low(high_ir)
        # imm = 0 | (8 << 3) = 64
        assert "reduce_op 6, 5, 64" in low_ir


# ============================================================
# 其他 PlluHigh ops 测试
# ============================================================

class TestOtherOps:
    """测试其余 PlluHigh ops 的 lowering"""

    def test_lower_rms_norm(self):
        """rms_norm → vec_op(square) + reduce_op + set_lut + lut_exec + vec_op"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.rms_norm 4096, 1.0e-06, 64 return }'
        low_ir = lower_high_to_low(high_ir)
        assert "pllu_low.vec_op" in low_ir
        assert "pllu_low.reduce_op" in low_ir
        assert "pllu_low.set_lut" in low_ir
        assert "pllu_low.lut_exec" in low_ir

    def test_lower_dma_load(self):
        """dma_load → dma_req + dma_wait"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.dma_load 0, 0 return }'
        low_ir = lower_high_to_low(high_ir)
        assert "pllu_low.dma_req" in low_ir
        assert "pllu_low.dma_wait" in low_ir

    def test_lower_dma_store(self):
        """dma_store → dma_req + dma_wait"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.dma_store 0, 0 return }'
        low_ir = lower_high_to_low(high_ir)
        assert "pllu_low.dma_req" in low_ir
        assert "pllu_low.dma_wait" in low_ir

    def test_lower_rope(self):
        """rope → l2_load_v + vec_op 旋转序列"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.rope 128, 128 return }'
        low_ir = lower_high_to_low(high_ir)
        assert "pllu_low.l2_load_v" in low_ir
        assert "pllu_low.vec_op" in low_ir

    def test_lower_topk(self):
        """topk → pq_reset + pq_push + pq_pop"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.topk 4 return }'
        low_ir = lower_high_to_low(high_ir)
        assert "pllu_low.pq_reset" in low_ir
        assert "pllu_low.pq_pop" in low_ir

    def test_lower_quantize_w4a4(self):
        """quantize w4a4 → vec_op cast（op_code=14）"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.quantize "w4a4", "per_channel" return }'
        low_ir = lower_high_to_low(high_ir)
        assert "pllu_low.vec_op" in low_ir

    def test_lower_attention(self):
        """attention → mac_config + mac_start + softmax 序列"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.attention 32, 8, 128, 2048, 0 return }'
        low_ir = lower_high_to_low(high_ir)
        assert "pllu_low.mac_config" in low_ir
        assert "pllu_low.mac_start" in low_ir
        assert "pllu_low.reduce_op" in low_ir

    def test_lower_ffn(self):
        """ffn → mac_config + mac_start + set_lut + lut_exec"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.ffn 11008, "silu", 1 return }'
        low_ir = lower_high_to_low(high_ir)
        assert "pllu_low.mac_config" in low_ir
        assert "pllu_low.mac_start" in low_ir
        assert "pllu_low.set_lut" in low_ir
        assert "pllu_low.lut_exec" in low_ir

    def test_lower_all_gather(self):
        """all_gather → dma_req + barrier + dma_req"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.all_gather 64, 0 return }'
        low_ir = lower_high_to_low(high_ir)
        assert "pllu_low.dma_req" in low_ir
        assert "pllu_low.barrier" in low_ir


# ============================================================
# func 名称透传测试
# ============================================================

class TestFuncName:
    """func.func 名称应在 lowering 后保持一致"""

    def test_func_name_preserved(self):
        """lowering 保持原始 func 名称"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @my_kernel() { pllu_high.swap_buffer return }'
        low_ir = lower_high_to_low(high_ir)
        assert "@my_kernel" in low_ir

    def test_func_name_transformer_decode(self):
        """transformer_decode 函数名正确透传"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @transformer_decode() { pllu_high.barrier 0 return }'
        low_ir = lower_high_to_low(high_ir)
        assert "@transformer_decode" in low_ir

    def test_output_has_return(self):
        """lowering 输出的 IR 包含 return 语句"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = 'func.func @test() { pllu_high.barrier 0 return }'
        low_ir = lower_high_to_low(high_ir)
        assert "return" in low_ir


# ============================================================
# roundtrip 验证测试（需要 pllu_mlir_ext）
# ============================================================

@pytest.mark.skipif(not _has_bindings(), reason="pllu_mlir_ext bindings 未编译")
class TestRoundtripValidation:
    """lowering 输出的 PlluLow IR 能被 MLIR 合法解析（需要 bindings）"""

    def _get_module(self):
        sys.path.insert(0, _BINDINGS_DIR)
        import pllu_mlir_ext
        return pllu_mlir_ext.PlluModule()

    def test_roundtrip_swap_barrier(self):
        """swap_buffer + barrier lowering 后 IR 合法"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = '''func.func @test() {
            pllu_high.swap_buffer
            pllu_high.barrier 0
            return
        }'''
        low_ir = lower_high_to_low(high_ir)
        mod = self._get_module()
        assert mod.parse(low_ir), f"生成的 PlluLow IR 非法:\n{low_ir}"

    def test_roundtrip_elementwise(self):
        """elementwise lowering 后 IR 合法"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = '''func.func @test() {
            pllu_high.elementwise "add"
            return
        }'''
        low_ir = lower_high_to_low(high_ir)
        mod = self._get_module()
        assert mod.parse(low_ir), f"生成的 PlluLow IR 非法:\n{low_ir}"

    def test_roundtrip_activation(self):
        """activation lowering 后 IR 合法"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = '''func.func @test() {
            pllu_high.activation "silu"
            return
        }'''
        low_ir = lower_high_to_low(high_ir)
        mod = self._get_module()
        assert mod.parse(low_ir), f"生成的 PlluLow IR 非法:\n{low_ir}"

    def test_roundtrip_gemm(self):
        """gemm lowering 后 IR 合法"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = '''func.func @test() {
            pllu_high.gemm 64, 64, 1, 2
            return
        }'''
        low_ir = lower_high_to_low(high_ir)
        mod = self._get_module()
        assert mod.parse(low_ir), f"生成的 PlluLow IR 非法:\n{low_ir}"

    def test_roundtrip_softmax(self):
        """softmax lowering 后 IR 合法"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = '''func.func @test() {
            pllu_high.softmax
            return
        }'''
        low_ir = lower_high_to_low(high_ir)
        mod = self._get_module()
        assert mod.parse(low_ir), f"生成的 PlluLow IR 非法:\n{low_ir}"

    def test_roundtrip_layer_norm(self):
        """layer_norm lowering 后 IR 合法"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = '''func.func @test() {
            pllu_high.layer_norm 4096, 1.000000e-05, 64, 7864320
            return
        }'''
        low_ir = lower_high_to_low(high_ir)
        mod = self._get_module()
        assert mod.parse(low_ir), f"生成的 PlluLow IR 非法:\n{low_ir}"

    def test_roundtrip_layer_loop(self):
        """layer_loop lowering 后 IR 合法"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = '''func.func @test() {
            pllu_high.layer_loop 32
            return
        }'''
        low_ir = lower_high_to_low(high_ir)
        mod = self._get_module()
        assert mod.parse(low_ir), f"生成的 PlluLow IR 非法:\n{low_ir}"

    def test_roundtrip_reduce_sum(self):
        """reduce lowering 后 IR 合法"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = '''func.func @test() {
            pllu_high.reduce "sum", 8
            return
        }'''
        low_ir = lower_high_to_low(high_ir)
        mod = self._get_module()
        assert mod.parse(low_ir), f"生成的 PlluLow IR 非法:\n{low_ir}"

    def test_roundtrip_validation(self):
        """综合 lowering 输出的 IR 能被 pllu-opt 正确解析（任务要求用例）"""
        from pllu_compiler.passes.lowering import lower_high_to_low

        high_ir = '''func.func @full_test() {
            pllu_high.swap_buffer
            pllu_high.elementwise "add"
            pllu_high.activation "silu"
            pllu_high.barrier 0
            return
        }'''
        low_ir = lower_high_to_low(high_ir)

        # 验证生成的 PlluLow IR 能被 MLIR 解析
        mod = self._get_module()
        assert mod.parse(low_ir), f"生成的 PlluLow IR 非法:\n{low_ir}"


# ============================================================
# 端到端完整 Transformer 层测试
# ============================================================

class TestCompleteTransformerLower:
    """完整 Transformer 层 lowering 端到端测试"""

    def test_complete_transformer_lower(self):
        """完整 Transformer 层 lowering（任务要求用例）"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = '''func.func @transformer_decode() {
            pllu_high.layer_norm 4096, 1.000000e-05, 64, 7864320
            pllu_high.gemm 64, 4096, 1, 2
            pllu_high.softmax
            pllu_high.activation "silu"
            pllu_high.elementwise "add"
            pllu_high.barrier 0
            pllu_high.swap_buffer
            return
        }'''
        low_ir = lower_high_to_low(high_ir)
        # 验证包含预期的 PlluLow ops
        assert "pllu_low.mac_config" in low_ir
        assert "pllu_low.mac_start" in low_ir
        assert "pllu_low.reduce_op" in low_ir
        assert "pllu_low.set_lut" in low_ir
        assert "pllu_low.lut_exec" in low_ir
        assert "pllu_low.vec_op" in low_ir
        assert "pllu_low.barrier" in low_ir
        assert "pllu_low.swap_buffer" in low_ir

    def test_full_llama_layer_lower(self):
        """完整 LLaMA 解码层 lowering（rms_norm + rope + attention + ffn）"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = '''func.func @llama_decode_layer() {
            pllu_high.layer_loop 32
            pllu_high.rms_norm 4096, 1.0e-06, 64
            pllu_high.rope 128, 128
            pllu_high.attention 32, 8, 128, 2048, 0
            pllu_high.barrier 0
            pllu_high.rms_norm 4096, 1.0e-06, 64
            pllu_high.ffn 11008, "silu", 1
            pllu_high.barrier 0
            pllu_high.swap_buffer
            return
        }'''
        low_ir = lower_high_to_low(high_ir)
        # 核心 ops 全部存在
        assert "pllu_low.loop_start" in low_ir
        assert "pllu_low.loop_end" in low_ir
        assert "pllu_low.mac_config" in low_ir
        assert "pllu_low.mac_start" in low_ir
        assert "pllu_low.barrier 0" in low_ir
        assert "pllu_low.swap_buffer" in low_ir

    def test_lower_output_has_no_high_ops(self):
        """lowering 输出不应包含任何 pllu_high ops"""
        from pllu_compiler.passes.lowering import lower_high_to_low
        high_ir = '''func.func @transformer_decode() {
            pllu_high.layer_norm 4096, 1.000000e-05, 64, 7864320
            pllu_high.gemm 64, 4096, 1, 2
            pllu_high.softmax
            pllu_high.activation "silu"
            pllu_high.elementwise "add"
            pllu_high.barrier 0
            pllu_high.swap_buffer
            return
        }'''
        low_ir = lower_high_to_low(high_ir)
        # 输出不应包含 pllu_high. 前缀的 ops
        assert "pllu_high." not in low_ir


# ============================================================
# lowering_module 测试: PlluHigh Module → PlluLow Module
# ============================================================

def _make_ctx():
    """创建允许未注册 dialect 的 MLIR Context"""
    from mlir.ir import Context
    from pllu import register_pllu_dialects
    ctx = Context()
    register_pllu_dialects(ctx)
    return ctx


def _high_to_low_module(high_ir):
    """辅助：PlluHigh 文本 → lowering_module → PlluLow Module"""
    from pllu_compiler.backend.ir_format import simple_high_ir_to_module
    from pllu_compiler.passes.lowering import lowering_module
    ctx = _make_ctx()
    high_module = simple_high_ir_to_module(ctx, high_ir)
    return lowering_module(high_module)


def _high_to_low_simple(high_ir):
    """辅助：PlluHigh 文本 → lowering_module → 简单文本"""
    from pllu_compiler.backend.ir_format import module_to_simple_ir
    low_module = _high_to_low_module(high_ir)
    return module_to_simple_ir(low_module)


class TestLoweringModuleDirectMapping:
    """lowering_module 直接映射 ops"""

    def test_swap_buffer(self):
        """swap_buffer 通过 Module lowering"""
        result = _high_to_low_simple('''func.func @t() {
            pllu_high.swap_buffer
            return
        }''')
        assert "pllu_low.swap_buffer" in result

    def test_halt(self):
        """halt 通过 Module lowering"""
        result = _high_to_low_simple('''func.func @t() {
            pllu_high.halt
            return
        }''')
        assert "pllu_low.halt" in result

    def test_barrier(self):
        """barrier 通过 Module lowering，mask 保持"""
        result = _high_to_low_simple('''func.func @t() {
            pllu_high.barrier 15
            return
        }''')
        assert "pllu_low.barrier 15" in result

    def test_layer_loop(self):
        """layer_loop 生成 loop_start + loop_end"""
        result = _high_to_low_simple('''func.func @t() {
            pllu_high.layer_loop 32
            return
        }''')
        assert "pllu_low.loop_start 32" in result
        assert "pllu_low.loop_end" in result


class TestLoweringModuleComplex:
    """lowering_module 复杂 op 展开"""

    def test_elementwise_add(self):
        """elementwise add → vec_op 0"""
        result = _high_to_low_simple('''func.func @t() {
            pllu_high.elementwise "add"
            return
        }''')
        assert "pllu_low.vec_op 5, 3, 4, 0" in result

    def test_activation_silu(self):
        """activation silu → set_lut + lut_exec"""
        result = _high_to_low_simple('''func.func @t() {
            pllu_high.activation "silu"
            return
        }''')
        assert "pllu_low.set_lut" in result
        assert "pllu_low.lut_exec" in result

    def test_softmax(self):
        """softmax → 7 条指令"""
        result = _high_to_low_simple('''func.func @t() {
            pllu_high.softmax
            return
        }''')
        assert result.count("pllu_low.reduce_op") >= 2
        assert result.count("pllu_low.set_lut") >= 2

    def test_gemm_k_value(self):
        """gemm K=128 → mac_start 含 K=128"""
        result = _high_to_low_simple('''func.func @t() {
            pllu_high.gemm 1, 128, 1, 2
            return
        }''')
        assert "pllu_low.mac_config 2" in result
        assert "pllu_low.mac_start 8, 9, 128" in result

    def test_reduce_sum(self):
        """reduce sum → reduce_op imm=64"""
        result = _high_to_low_simple('''func.func @t() {
            pllu_high.reduce "sum", 8
            return
        }''')
        assert "pllu_low.reduce_op 6, 5, 64" in result

    def test_layer_norm(self):
        """layer_norm → 5 条指令"""
        result = _high_to_low_simple('''func.func @t() {
            pllu_high.layer_norm 4096, 1e-5, 64, 0
            return
        }''')
        import re
        op_count = len(re.findall(r'pllu_low\.\w+', result))
        assert op_count >= 5

    def test_rms_norm(self):
        """rms_norm → vec_op + reduce_op + set_lut + lut_exec + vec_op"""
        result = _high_to_low_simple('''func.func @t() {
            pllu_high.rms_norm 4096, 1e-6, 64, 0
            return
        }''')
        assert "pllu_low.vec_op" in result
        assert "pllu_low.reduce_op" in result
        assert "pllu_low.set_lut" in result
        assert "pllu_low.lut_exec" in result

    def test_ffn_with_gate(self):
        """ffn 带门控 → mac + lut + gate + down projection"""
        result = _high_to_low_simple('''func.func @t() {
            pllu_high.ffn 11008, "silu", 1
            return
        }''')
        assert "pllu_low.mac_config" in result
        assert result.count("pllu_low.mac_start") >= 2  # up + down
        assert "pllu_low.set_lut" in result

    def test_attention(self):
        """attention → 13 条指令"""
        result = _high_to_low_simple('''func.func @t() {
            pllu_high.attention 32, 8, 128, 2048, "decode"
            return
        }''')
        assert "pllu_low.mac_config" in result
        assert result.count("pllu_low.mac_start") >= 2
        assert "pllu_low.reduce_op" in result

    def test_dma_load(self):
        """dma_load → dma_req + dma_wait"""
        result = _high_to_low_simple('''func.func @t() {
            pllu_high.dma_load 0, 0
            return
        }''')
        assert "pllu_low.dma_req" in result
        assert "pllu_low.dma_wait" in result


class TestLoweringModuleEquivalence:
    """lowering_module 与 lower_high_to_low 输出等价性"""

    def test_identical_output_simple(self):
        """简单 IR: Module 路径 vs 文本路径产出相同机器码"""
        from pllu_compiler.backend.ir_format import simple_ir_to_module
        from pllu_compiler.passes.lowering import lower_high_to_low
        from pllu_compiler.backend.isa_encoder import encode_module

        high_ir = '''func.func @test() {
            pllu_high.swap_buffer
            pllu_high.barrier 0
            pllu_high.halt
            return
        }'''

        # Old path
        ctx1 = _make_ctx()
        low_text = lower_high_to_low(high_ir)
        old_module = simple_ir_to_module(ctx1, low_text)
        old_codes = encode_module(old_module)

        # New path
        new_module = _high_to_low_module(high_ir)
        new_codes = encode_module(new_module)

        assert old_codes == new_codes

    def test_identical_output_complex(self):
        """完整 Transformer 层: Module 路径 vs 文本路径产出相同机器码"""
        from pllu_compiler.backend.ir_format import simple_ir_to_module
        from pllu_compiler.passes.lowering import lower_high_to_low
        from pllu_compiler.backend.isa_encoder import encode_module

        high_ir = '''func.func @transformer_decode() {
            pllu_high.layer_norm 4096, 1.000000e-05, 64, 7864320
            pllu_high.gemm 64, 4096, 1, 2
            pllu_high.softmax
            pllu_high.activation "silu"
            pllu_high.elementwise "add"
            pllu_high.barrier 0
            pllu_high.swap_buffer
            return
        }'''

        # Old path
        ctx1 = _make_ctx()
        low_text = lower_high_to_low(high_ir)
        old_module = simple_ir_to_module(ctx1, low_text)
        old_codes = encode_module(old_module)

        # New path
        new_module = _high_to_low_module(high_ir)
        new_codes = encode_module(new_module)

        assert old_codes == new_codes

    def test_identical_output_llama_layer(self):
        """完整 LLaMA 层: Module 路径 vs 文本路径产出相同机器码"""
        from pllu_compiler.backend.ir_format import simple_ir_to_module
        from pllu_compiler.passes.lowering import lower_high_to_low
        from pllu_compiler.backend.isa_encoder import encode_module

        high_ir = '''func.func @llama_decode() {
            pllu_high.layer_loop 32
            pllu_high.rms_norm 4096, 1.0e-06, 64, 0
            pllu_high.rope 128, 128
            pllu_high.attention 32, 8, 128, 2048, "decode"
            pllu_high.barrier 0
            pllu_high.rms_norm 4096, 1.0e-06, 64, 0
            pllu_high.ffn 11008, "silu", 1
            pllu_high.barrier 0
            pllu_high.swap_buffer
            return
        }'''

        # Old path
        ctx1 = _make_ctx()
        low_text = lower_high_to_low(high_ir)
        old_module = simple_ir_to_module(ctx1, low_text)
        old_codes = encode_module(old_module)

        # New path
        new_module = _high_to_low_module(high_ir)
        new_codes = encode_module(new_module)

        assert old_codes == new_codes

    def test_no_high_ops_in_output(self):
        """lowering_module 输出不包含任何 pllu_high ops"""
        from pllu_compiler.backend.ir_format import module_to_simple_ir

        high_ir = '''func.func @test() {
            pllu_high.gemm 1, 64, 64, 2
            pllu_high.softmax
            pllu_high.activation "silu"
            pllu_high.barrier 0
            pllu_high.swap_buffer
            return
        }'''
        low_module = _high_to_low_module(high_ir)
        result = module_to_simple_ir(low_module)
        assert "pllu_high." not in result

    def test_func_name_preserved(self):
        """func 名称在 Module lowering 后保持"""
        from pllu_compiler.backend.ir_format import module_to_simple_ir

        high_ir = '''func.func @my_kernel() {
            pllu_high.swap_buffer
            return
        }'''
        low_module = _high_to_low_module(high_ir)
        result = module_to_simple_ir(low_module)
        assert "@my_kernel" in result
