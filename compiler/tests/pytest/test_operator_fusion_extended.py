"""算子融合 Pass 扩展测试

覆盖 fuse_operators / count_fusions 的深层功能：
  - 链式融合（多次相邻对依次匹配）
  - 不可融合间隔（barrier 打断融合对）
  - 同一程序中多种规则混合
  - 边界 IR 格式（空程序、注释行干扰、单行格式）
  - 融合后 IR 仍可被 lowering 处理
  - 不同激活函数的融合标记
"""
import pytest


# ============================================================
# TestChainedFusion: 链式融合
# ============================================================

class TestChainedFusion:

    def test_two_consecutive_gemm_act(self):
        """两组连续 gemm+activation 各自独立融合"""
        from pllu_compiler.passes.operator_fusion import fuse_operators, count_fusions

        ir = '''func.func @test() {
            pllu_high.gemm 64, 4096, 1, 2
            pllu_high.activation "silu"
            pllu_high.gemm 64, 4096, 1, 2
            pllu_high.activation "gelu"
            return
        }'''
        stats = count_fusions(ir)
        assert stats['gemm_act'] == 2

    def test_norm_gemm_followed_by_gemm_act(self):
        """norm+gemm 融合后紧跟 gemm+act 融合：两条规则不冲突"""
        from pllu_compiler.passes.operator_fusion import count_fusions

        ir = '''func.func @test() {
            pllu_high.rms_norm 4096, 1.0e-05, 64, 0
            pllu_high.gemm 64, 4096, 1, 2
            pllu_high.activation "silu"
            return
        }'''
        stats = count_fusions(ir)
        assert stats['norm_gemm'] >= 1
        assert stats['gemm_act'] >= 1

    def test_residual_norm_chain(self):
        """两组 residual_norm 融合"""
        from pllu_compiler.passes.operator_fusion import count_fusions

        ir = '''func.func @test() {
            pllu_high.elementwise "add"
            pllu_high.rms_norm 4096, 1.0e-05, 64, 0
            pllu_high.elementwise "add"
            pllu_high.layer_norm 4096, 1.0e-05, 64, 0
            return
        }'''
        stats = count_fusions(ir)
        assert stats['residual_norm'] == 2


# ============================================================
# TestFusionBlocking: 融合被阻断
# ============================================================

class TestFusionBlocking:

    def test_barrier_blocks_gemm_act(self):
        """barrier 打断 gemm 和 activation 的融合"""
        from pllu_compiler.passes.operator_fusion import count_fusions

        ir = '''func.func @test() {
            pllu_high.gemm 64, 4096, 1, 2
            pllu_high.barrier 0
            pllu_high.activation "silu"
            return
        }'''
        stats = count_fusions(ir)
        assert stats['gemm_act'] == 0

    def test_swap_buffer_blocks_norm_gemm(self):
        """swap_buffer 打断 norm+gemm 融合"""
        from pllu_compiler.passes.operator_fusion import count_fusions

        ir = '''func.func @test() {
            pllu_high.rms_norm 4096, 1.0e-05, 64, 0
            pllu_high.swap_buffer
            pllu_high.gemm 64, 4096, 1, 2
            return
        }'''
        stats = count_fusions(ir)
        assert stats['norm_gemm'] == 0

    def test_elementwise_mul_no_residual(self):
        """elementwise "mul" 不触发 residual_norm（只有 "add" 才触发）"""
        from pllu_compiler.passes.operator_fusion import count_fusions

        ir = '''func.func @test() {
            pllu_high.elementwise "mul"
            pllu_high.rms_norm 4096, 1.0e-05, 64, 0
            return
        }'''
        stats = count_fusions(ir)
        assert stats['residual_norm'] == 0


# ============================================================
# TestActivationVariants: 不同激活函数
# ============================================================

class TestActivationVariants:

    def test_sigmoid_fusion(self):
        """gemm + sigmoid 融合"""
        from pllu_compiler.passes.operator_fusion import fuse_operators

        ir = '''func.func @test() {
            pllu_high.gemm 64, 4096, 1, 2
            pllu_high.activation "sigmoid"
            return
        }'''
        result = fuse_operators(ir)
        assert 'pllu_high.activation' not in result
        assert 'sigmoid' in result

    def test_tanh_fusion(self):
        """gemm + tanh 融合"""
        from pllu_compiler.passes.operator_fusion import fuse_operators

        ir = '''func.func @test() {
            pllu_high.gemm 64, 4096, 1, 2
            pllu_high.activation "tanh"
            return
        }'''
        result = fuse_operators(ir)
        assert 'pllu_high.activation' not in result
        assert 'tanh' in result


# ============================================================
# TestEdgeCases: 边界条件
# ============================================================

class TestEdgeCases:

    def test_empty_function(self):
        """空 func 体：不触发任何融合"""
        from pllu_compiler.passes.operator_fusion import count_fusions

        ir = 'func.func @test() { return }'
        stats = count_fusions(ir)
        assert all(v == 0 for v in stats.values())

    def test_single_softmax_atomic(self):
        """单独 softmax：原子标记"""
        from pllu_compiler.passes.operator_fusion import count_fusions

        ir = 'func.func @test() { pllu_high.softmax return }'
        stats = count_fusions(ir)
        assert stats['softmax_atomic'] == 1

    def test_only_barriers(self):
        """只有 barrier op：不触发融合"""
        from pllu_compiler.passes.operator_fusion import count_fusions

        ir = '''func.func @test() {
            pllu_high.barrier 0
            pllu_high.barrier 1
            pllu_high.barrier 2
            return
        }'''
        stats = count_fusions(ir)
        assert all(v == 0 for v in stats.values())

    def test_fusion_preserves_func_name(self):
        """融合不修改 func 名"""
        from pllu_compiler.passes.operator_fusion import fuse_operators

        ir = 'func.func @my_transformer() { pllu_high.softmax return }'
        result = fuse_operators(ir)
        assert '@my_transformer' in result

    def test_layer_norm_with_gemm_fusion(self):
        """layer_norm (而非 rms_norm) + gemm 也应触发 norm_gemm"""
        from pllu_compiler.passes.operator_fusion import count_fusions

        ir = '''func.func @test() {
            pllu_high.layer_norm 4096, 1.0e-05, 64, 0
            pllu_high.gemm 64, 4096, 1, 2
            return
        }'''
        stats = count_fusions(ir)
        assert stats['norm_gemm'] >= 1

    def test_fused_ir_still_lowerable(self, tmp_path):
        """融合后 IR 仍可通过完整编译管线"""
        from pllu_compiler.passes.operator_fusion import fuse_operators
        from pllu_compiler.passes.compile_pipeline import compile_high_ir_to_pllu

        ir = '''func.func @test() {
            pllu_high.gemm 64, 4096, 1, 2
            pllu_high.activation "silu"
            pllu_high.softmax
            return
        }'''
        fused = fuse_operators(ir)
        out_path = tmp_path / "fused.pllu"
        model = compile_high_ir_to_pllu(fused, out_path)
        assert len(model.programs[0].instructions) > 0

    def test_multiple_softmax_atomic(self):
        """多个 softmax 各自独立标记为原子"""
        from pllu_compiler.passes.operator_fusion import count_fusions

        ir = '''func.func @test() {
            pllu_high.softmax
            pllu_high.barrier 0
            pllu_high.softmax
            return
        }'''
        stats = count_fusions(ir)
        assert stats['softmax_atomic'] == 2
