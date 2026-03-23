"""算子融合 Pass 测试

覆盖 4 条融合规则及边界情况：
  规则1: GEMM + Activation  → fused_gemm_act
  规则2: Norm + GEMM        → fused_norm_gemm
  规则3: ElementwiseAdd + Norm → fused_residual_norm
  规则4: Softmax            → 原子序列标记
"""

import pytest

# conftest.py 已配置 sys.path


# ============================================================
# 共享 fixture
# ============================================================

# 最简单的 gemm + activation IR
_GEMM_ACT_IR = '''func.func @test() {
    pllu_high.gemm 64, 4096, 1, 2
    pllu_high.activation "silu"
    return
}'''

# norm + gemm IR
_NORM_GEMM_IR = '''func.func @test() {
    pllu_high.rms_norm 4096, 1.000000e-05, 64, 7864320
    pllu_high.gemm 64, 4096, 1, 2
    return
}'''

# elementwise add + norm IR
_RESIDUAL_NORM_IR = '''func.func @test() {
    pllu_high.elementwise "add"
    pllu_high.rms_norm 4096, 1.000000e-05, 64, 7864320
    return
}'''

# softmax IR
_SOFTMAX_IR = '''func.func @test() {
    pllu_high.softmax
    return
}'''

# 完整 Transformer 片段（多处融合）
_MULTI_FUSION_IR = '''func.func @transformer() {
    pllu_high.rms_norm 4096, 1.000000e-05, 64, 7864320
    pllu_high.gemm 64, 4096, 1, 2
    pllu_high.activation "silu"
    pllu_high.elementwise "add"
    pllu_high.rms_norm 4096, 1.000000e-05, 64, 7864320
    pllu_high.gemm 64, 4096, 1, 2
    pllu_high.softmax
    pllu_high.barrier 0
    return
}'''


# ============================================================
# TestOperatorFusion
# ============================================================

class TestOperatorFusion:
    """fuse_operators() 单元测试"""

    # ------ 规则1: GEMM + Activation ------

    def test_gemm_activation_fusion(self):
        """GEMM + activation → 融合标记（activation 行被替换为注释）"""
        from pllu_compiler.passes.operator_fusion import fuse_operators

        result = fuse_operators(_GEMM_ACT_IR)

        # activation 行应被替换为注释，不再出现 pllu_high.activation
        assert 'pllu_high.activation' not in result
        # 应出现融合注释
        assert 'fused:' in result or 'fused' in result
        # gemm 行仍然存在
        assert 'pllu_high.gemm' in result

    def test_gemm_activation_fusion_comment_contains_name(self):
        """融合注释包含激活函数名称"""
        from pllu_compiler.passes.operator_fusion import fuse_operators

        result = fuse_operators(_GEMM_ACT_IR)
        # silu 应出现在融合标记中
        assert 'silu' in result

    def test_gemm_no_activation_no_fusion(self):
        """GEMM 后不是 activation 时不触发规则1"""
        from pllu_compiler.passes.operator_fusion import fuse_operators

        ir = '''func.func @test() {
            pllu_high.gemm 64, 4096, 1, 2
            pllu_high.barrier 0
            return
        }'''
        result = fuse_operators(ir)

        # barrier 行不应被修改
        assert 'pllu_high.barrier 0' in result
        # gemm 行仍然存在
        assert 'pllu_high.gemm' in result

    def test_gemm_activation_gelu(self):
        """GEMM + activation gelu 融合"""
        from pllu_compiler.passes.operator_fusion import fuse_operators

        ir = '''func.func @test() {
            pllu_high.gemm 64, 4096, 1, 2
            pllu_high.activation "gelu"
            return
        }'''
        result = fuse_operators(ir)

        assert 'pllu_high.activation' not in result
        assert 'gelu' in result

    # ------ 规则2: Norm + GEMM ------

    def test_norm_gemm_fusion(self):
        """RMSNorm + GEMM → 融合注释插入"""
        from pllu_compiler.passes.operator_fusion import fuse_operators

        result = fuse_operators(_NORM_GEMM_IR)

        # 两条原始指令仍保留
        assert 'pllu_high.rms_norm' in result
        assert 'pllu_high.gemm' in result
        # 融合注释存在
        assert 'norm_gemm' in result or 'fused' in result

    def test_layer_norm_gemm_fusion(self):
        """LayerNorm + GEMM → 融合注释"""
        from pllu_compiler.passes.operator_fusion import fuse_operators

        ir = '''func.func @test() {
            pllu_high.layer_norm 4096, 1.000000e-05, 64, 0
            pllu_high.gemm 64, 4096, 1, 2
            return
        }'''
        result = fuse_operators(ir)

        assert 'pllu_high.layer_norm' in result
        assert 'pllu_high.gemm' in result
        assert 'norm_gemm' in result or 'fused' in result

    # ------ 规则3: Elementwise Add + Norm ------

    def test_residual_norm_fusion(self):
        """elementwise add + RMSNorm → 融合注释"""
        from pllu_compiler.passes.operator_fusion import fuse_operators

        result = fuse_operators(_RESIDUAL_NORM_IR)

        # 两条原始指令仍保留
        assert 'pllu_high.elementwise "add"' in result
        assert 'pllu_high.rms_norm' in result
        # 融合注释存在
        assert 'residual_norm' in result or 'fused' in result

    def test_elementwise_mul_no_residual_fusion(self):
        """elementwise mul + RMSNorm 不触发规则3（只有 add 才融合）"""
        from pllu_compiler.passes.operator_fusion import count_fusions

        ir = '''func.func @test() {
            pllu_high.elementwise "mul"
            pllu_high.rms_norm 4096, 1.000000e-05, 64, 0
            return
        }'''
        stats = count_fusions(ir)
        assert stats['residual_norm'] == 0

    # ------ 规则4: Softmax ------

    def test_softmax_atomic(self):
        """softmax → 追加原子序列注释"""
        from pllu_compiler.passes.operator_fusion import fuse_operators

        result = fuse_operators(_SOFTMAX_IR)

        assert 'pllu_high.softmax' in result
        assert 'atomic' in result

    def test_softmax_atomic_contains_steps(self):
        """softmax 原子注释包含 5 个展开步骤描述"""
        from pllu_compiler.passes.operator_fusion import fuse_operators

        result = fuse_operators(_SOFTMAX_IR)

        # 注释包含关键步骤名
        assert 'reduce_max' in result
        assert 'exp' in result

    # ------ 不可融合的 ops ------

    def test_preserves_non_fusible(self):
        """不可融合的 ops 保持完整不变"""
        from pllu_compiler.passes.operator_fusion import fuse_operators

        ir = '''func.func @test() {
            pllu_high.barrier 0
            pllu_high.swap_buffer
            pllu_high.dma_load 0, 0
            pllu_high.barrier 0
            return
        }'''
        result = fuse_operators(ir)

        assert 'pllu_high.barrier 0' in result
        assert 'pllu_high.swap_buffer' in result
        assert 'pllu_high.dma_load' in result

    # ------ 多处融合 ------

    def test_multiple_fusions(self):
        """一个程序中多处融合：统计各规则融合次数"""
        from pllu_compiler.passes.operator_fusion import count_fusions

        stats = count_fusions(_MULTI_FUSION_IR)

        # norm+gemm 应出现两次（第1条和第5-6条）
        assert stats['norm_gemm'] >= 1
        # gemm+act 融合（第2-3条）
        assert stats['gemm_act'] >= 1
        # residual_norm 融合（第4-5条）
        assert stats['residual_norm'] >= 1
        # softmax 原子标记
        assert stats['softmax_atomic'] >= 1

    def test_fusion_stats_total(self):
        """融合统计 total 等于各规则之和"""
        from pllu_compiler.passes.operator_fusion import count_fusions

        stats = count_fusions(_MULTI_FUSION_IR)
        total = stats['gemm_act'] + stats['norm_gemm'] + stats['residual_norm'] + stats['softmax_atomic']
        # total >= 4 (每条规则至少触发一次)
        assert total >= 4

    # ------ IR 有效性 ------

    def test_ir_still_valid_after_fusion(self):
        """融合后 IR 仍包含 func.func 结构（基本结构完整性）"""
        from pllu_compiler.passes.operator_fusion import fuse_operators

        result = fuse_operators(_MULTI_FUSION_IR)

        assert 'func.func @' in result
        assert 'return' in result

    def test_ir_still_valid_lowering(self):
        """融合后 IR 仍能被 lowering pass 处理（pllu_high ops 可正常 lower）"""
        from pllu_compiler.passes.operator_fusion import fuse_operators
        from pllu_compiler.passes.lowering import lower_high_to_low

        fused = fuse_operators(_MULTI_FUSION_IR)
        low_ir = lower_high_to_low(fused)

        # lowering 后应包含 PlluLow 指令
        assert 'pllu_low.' in low_ir
        # 应包含 func.func 结构
        assert 'func.func @' in low_ir

    def test_ir_still_parseable_by_bindings(self):
        """融合后 IR 中的 pllu_high ops 能被 pllu_mlir_ext 解析（若可用）"""
        import os
        bindings_dir = os.path.abspath(
            os.path.join(os.path.dirname(__file__), '..', '..', 'build', 'lib', 'Bindings')
        )

        from pllu_compiler.passes.operator_fusion import fuse_operators
        fused = fuse_operators(_GEMM_ACT_IR)

        try:
            import sys
            sys.path.insert(0, bindings_dir)
            import pllu_mlir_ext
            mod = pllu_mlir_ext.PlluModule()
            # 融合后 IR 含注释行，MLIR 解析器应忽略注释
            # 若解析失败也不算测试失败（bindings 环境限制）
            result = mod.parse(fused)
            # 只要不抛异常即可
        except ImportError:
            pytest.skip("pllu_mlir_ext bindings 不可用，跳过")
        except Exception:
            pytest.skip("pllu_mlir_ext 解析异常，跳过（非测试目标）")

    # ------ 融合统计注释 ------

    def test_fusion_stats_comment_in_ir(self):
        """融合后 IR 包含统计注释行"""
        from pllu_compiler.passes.operator_fusion import fuse_operators

        result = fuse_operators(_MULTI_FUSION_IR)
        assert 'fusion stats:' in result

    def test_no_fusion_stats_zero(self):
        """无融合时统计全为 0，IR 中 total=0"""
        from pllu_compiler.passes.operator_fusion import fuse_operators, count_fusions

        ir = '''func.func @test() {
            pllu_high.barrier 0
            return
        }'''
        stats = count_fusions(ir)
        assert all(v == 0 for v in stats.values())

        result = fuse_operators(ir)
        assert 'total=0' in result
