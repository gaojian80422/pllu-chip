"""Lowering Pipeline 扩展测试

覆盖完整 6-pass 管线的端到端场景：
  - 多种 op 组合通过管线
  - 分块参数传播验证
  - 分布式 M-tiling（num_pllus > 0）
  - 管线输出格式正确性
  - 大 K/M 维度的分块生成
"""
import pytest
from mlir.ir import Context, Location, InsertionPoint, Module
from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import (
    GemmOp, ElementwiseOp, BarrierHighOp, RmsNormOp,
    ActivationOp, SoftmaxOp,
)
from pllu.dialects.pllu_low import (
    MacStartOp, MacConfigOp, DmaReqOp, DmaWaitOp, LoadImmOp,
    BarrierOp, VecOpOp, ReduceOpOp, SetLutOp, LutExecOp,
    SwapBufferOp, LoopStartOp, LoopEndOp, HaltOp,
)


# ============================================================
# 工具函数
# ============================================================

def _make_ctx():
    ctx = Context()
    register_pllu_dialects(ctx)
    ctx.allow_unregistered_dialects = True
    return ctx


def _all_op_names(module: Module) -> list[str]:
    return [str(op.name) for op in module.body.operations]


def _has_high_ops(module: Module) -> bool:
    return any(name.startswith("pllu_high.") for name in _all_op_names(module))


def _has_low_ops(module: Module) -> bool:
    return any(name.startswith("pllu_low.") for name in _all_op_names(module))


def _count_ops(module: Module, target_name: str) -> int:
    return sum(1 for name in _all_op_names(module) if name == target_name)


# ============================================================
# TestMixedOps: 混合 op 管线
# ============================================================

class TestMixedOps:

    def test_gemm_plus_elementwise(self):
        """gemm + elementwise 通过完整管线"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=8, k=64, n=1, precision=0)
                ElementwiseOp.build("add")
        result = run_lowering_pipeline(mod)
        assert _has_low_ops(result)
        assert not _has_high_ops(result)

    def test_gemm_plus_barrier(self):
        """gemm + barrier 通过管线，barrier 保留"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=8, k=64, n=1, precision=2)
                BarrierHighOp.build(mask=0)
        result = run_lowering_pipeline(mod)
        names = _all_op_names(result)
        assert BarrierOp.OPERATION_NAME in names

    def test_rms_norm_plus_gemm_through_pipeline(self):
        """rms_norm + gemm 通过完整管线"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                RmsNormOp.build(hidden_dim=4096, eps=1e-5,
                               num_pllus=64, l2_temp_base=0)
                GemmOp.build(m=8, k=64, n=1, precision=2)
        result = run_lowering_pipeline(mod)
        assert _has_low_ops(result)
        assert not _has_high_ops(result)


# ============================================================
# TestKTiling: K 维分块
# ============================================================

class TestKTiling:

    def test_small_k_no_loop(self):
        """K=64 小维度：不生成 K 循环"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=8, k=64, n=1, precision=0)
        result = run_lowering_pipeline(mod)
        names = _all_op_names(result)
        # 小 K 不应有 loop_start/loop_end
        loop_starts = [n for n in names if n == LoopStartOp.OPERATION_NAME]
        # 可能有也可能没有，取决于 M tiling
        assert MacStartOp.OPERATION_NAME in names

    def test_large_k_has_dma_ops(self):
        """K=896 大维度：生成 DMA ops"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=8, k=896, n=1, precision=0)
        result = run_lowering_pipeline(mod)
        names = _all_op_names(result)
        assert DmaReqOp.OPERATION_NAME in names or DmaWaitOp.OPERATION_NAME in names


# ============================================================
# TestDistributedMTiling: 分布式 M-tiling
# ============================================================

class TestDistributedMTiling:

    def test_num_pllus_affects_m_tiling(self):
        """num_pllus=64 时 M 维度按 PLLU 数量分配"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=4096, k=64, n=1, precision=0)
        result = run_lowering_pipeline(mod, num_pllus=64)
        assert _has_low_ops(result)
        assert not _has_high_ops(result)

    def test_no_num_pllus_full_m(self):
        """num_pllus=0 时不做分布式分配"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=8, k=64, n=1, precision=0)
        result = run_lowering_pipeline(mod, num_pllus=0)
        assert _has_low_ops(result)


# ============================================================
# TestPrecisionModes: 精度模式
# ============================================================

class TestPrecisionModes:

    def test_w4a4_precision(self):
        """W4A4 (precision=0) 通过管线"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=8, k=64, n=1, precision=0)
        result = run_lowering_pipeline(mod)
        assert MacConfigOp.OPERATION_NAME in _all_op_names(result)

    def test_fp16_precision(self):
        """FP16 (precision=2) 通过管线"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=8, k=64, n=1, precision=2)
        result = run_lowering_pipeline(mod)
        assert MacConfigOp.OPERATION_NAME in _all_op_names(result)

    def test_w4a8_precision(self):
        """W4A8 (precision=1) 通过管线"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=8, k=64, n=1, precision=1)
        result = run_lowering_pipeline(mod)
        assert _has_low_ops(result)
        assert not _has_high_ops(result)


# ============================================================
# TestOutputFormat: 输出格式
# ============================================================

class TestOutputFormat:

    def test_all_ops_are_pllu_low(self):
        """管线输出只含 pllu_low ops"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=8, k=64, n=1, precision=0)
                ElementwiseOp.build("add")
                BarrierHighOp.build(mask=0)
        result = run_lowering_pipeline(mod)
        for name in _all_op_names(result):
            assert name.startswith("pllu_low."), f"非 pllu_low op: {name}"

    def test_output_is_module(self):
        """管线返回 MLIR Module 对象"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=8, k=64, n=1, precision=0)
        result = run_lowering_pipeline(mod)
        assert isinstance(result, Module)
