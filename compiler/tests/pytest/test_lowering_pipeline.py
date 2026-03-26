"""Lowering Pipeline 端到端测试

覆盖:
  - 小 gemm (K=64, M=8): 无分块，有 DMA
  - 大 gemm (K=896, M=14): K+M 分块 + DMA 流水
  - 混合 ops (gemm + elementwise + barrier)
  - 多种模型配置参数化 (tiny/Qwen/Llama/FP16)
  - 验证输出含 PlluLow ops，不含 PlluHigh ops
"""
import pytest
from mlir.ir import Context, Location, InsertionPoint, Module
from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import (
    GemmOp, ElementwiseOp, BarrierHighOp, RmsNormOp,
)
from pllu.dialects.pllu_low import (
    MacStartOp, DmaReqOp, MacConfigOp, LoadImmOp, BarrierOp,
)


# ============================================================
# 测试辅助函数
# ============================================================

def _make_ctx():
    """创建允许未注册 dialect 的 MLIR Context"""
    ctx = Context()
    register_pllu_dialects(ctx)
    ctx.allow_unregistered_dialects = True
    return ctx


def _all_op_names(module: Module) -> list[str]:
    """返回 module 顶层所有 op 名称（去重集合形式用 set 转换）"""
    names = []
    for op in module.body.operations:
        names.append(str(op.name))
    return names


def _has_high_ops(module: Module) -> bool:
    """检查 module 中是否还存在 PlluHigh ops"""
    return any(name.startswith("pllu_high.") for name in _all_op_names(module))


def _has_low_ops(module: Module) -> bool:
    """检查 module 中是否存在 PlluLow ops"""
    return any(name.startswith("pllu_low.") for name in _all_op_names(module))


# ============================================================
# 基础功能测试
# ============================================================

class TestSmallGemm:
    """小 gemm (K=64, M=8): 无 K/M 分块，有 DMA"""

    def test_produces_pllu_low_ops(self):
        """输出应含 PlluLow ops"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=8, k=64, n=1, precision=0)
        result = run_lowering_pipeline(mod)
        assert _has_low_ops(result), "输出不含任何 PlluLow ops"

    def test_no_pllu_high_ops_remain(self):
        """输出不应含 PlluHigh ops"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=8, k=64, n=1, precision=0)
        result = run_lowering_pipeline(mod)
        assert not _has_high_ops(result), "输出仍含 PlluHigh ops"

    def test_has_mac_start(self):
        """输出应含 mac_start 指令"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=8, k=64, n=1, precision=0)
        result = run_lowering_pipeline(mod)
        names = _all_op_names(result)
        assert MacStartOp.OPERATION_NAME in names, "输出缺少 mac_start"

    def test_has_dma_req(self):
        """输出应含 dma_req（权重加载）"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=8, k=64, n=1, precision=0)
        result = run_lowering_pipeline(mod)
        names = _all_op_names(result)
        assert DmaReqOp.OPERATION_NAME in names, "输出缺少 dma_req"

    def test_single_mac_config(self):
        """单块 gemm 应产生一个 mac_config"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=8, k=64, n=1, precision=0)
        result = run_lowering_pipeline(mod)
        cfg_count = sum(1 for n in _all_op_names(result)
                        if n == MacConfigOp.OPERATION_NAME)
        assert cfg_count == 1, f"期望 1 个 mac_config，实际 {cfg_count}"


class TestLargeGemm:
    """大 gemm (K=896, M=14): K+M 分块 + DMA 流水"""

    def test_produces_pllu_low_ops(self):
        """输出应含 PlluLow ops"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=14, k=896, n=1, precision=0)
        result = run_lowering_pipeline(mod)
        assert _has_low_ops(result)

    def test_no_pllu_high_ops_remain(self):
        """输出不应含 PlluHigh ops"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=14, k=896, n=1, precision=0)
        result = run_lowering_pipeline(mod)
        assert not _has_high_ops(result)

    def test_multiple_mac_start(self):
        """K+M 分块后应有多个 mac_start"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=14, k=4096, n=1, precision=0)
        result = run_lowering_pipeline(mod)
        mac_start_count = sum(1 for n in _all_op_names(result)
                              if n == MacStartOp.OPERATION_NAME)
        # K=4096 → k_tiles=2; M=14 → m_tiles=2 → 2×2=4 个 mac_start
        assert mac_start_count > 1, f"分块后期望多个 mac_start，实际 {mac_start_count}"

    def test_has_loop_ops(self):
        """M 分块应产生 loop_start + loop_end"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        from pllu.dialects.pllu_low import LoopStartOp, LoopEndOp
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=14, k=896, n=1, precision=0)
        result = run_lowering_pipeline(mod)
        names = _all_op_names(result)
        assert LoopStartOp.OPERATION_NAME in names, "M 分块后缺少 loop_start"
        assert LoopEndOp.OPERATION_NAME in names, "M 分块后缺少 loop_end"

    def test_multiple_dma_req(self):
        """K 分块后应有多个 dma_req"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=14, k=896, n=1, precision=0)
        result = run_lowering_pipeline(mod)
        dma_count = sum(1 for n in _all_op_names(result)
                        if n == DmaReqOp.OPERATION_NAME)
        assert dma_count > 1, f"K 分块后期望多个 dma_req，实际 {dma_count}"


# ============================================================
# 混合 ops 测试
# ============================================================

class TestMixedOps:
    """gemm + elementwise + barrier 混合"""

    def test_gemm_elementwise_barrier(self):
        """完整混合序列 lowering"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        from pllu.dialects.pllu_low import VecOpOp, BarrierOp
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=8, k=64, n=1, precision=0)
                ElementwiseOp.build("add")
                BarrierHighOp.build(mask=0)
        result = run_lowering_pipeline(mod)
        assert not _has_high_ops(result), "混合 ops 后仍含 PlluHigh"
        names = _all_op_names(result)
        assert MacStartOp.OPERATION_NAME in names
        assert VecOpOp.OPERATION_NAME in names
        assert BarrierOp.OPERATION_NAME in names

    def test_two_gemms(self):
        """两个顺序 gemm 均正确 lowering"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=8, k=64, n=1, precision=0)
                GemmOp.build(m=8, k=128, n=1, precision=0)
        result = run_lowering_pipeline(mod)
        assert not _has_high_ops(result)
        mac_count = sum(1 for n in _all_op_names(result)
                        if n == MacStartOp.OPERATION_NAME)
        assert mac_count == 2, f"两个 gemm 应产生 2 个 mac_start，实际 {mac_count}"

    def test_elementwise_only(self):
        """纯 elementwise op lowering"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        from pllu.dialects.pllu_low import VecOpOp
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                ElementwiseOp.build("mul")
        result = run_lowering_pipeline(mod)
        assert not _has_high_ops(result)
        names = _all_op_names(result)
        assert VecOpOp.OPERATION_NAME in names

    def test_rms_norm_inserts_refresh_barrier(self):
        """RmsNorm 后应自动插入 refresh barrier marker。"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                RmsNormOp.build(hidden_dim=896, eps=1e-5, num_pllus=64)
                GemmOp.build(m=1, k=896, n=896, precision=2)
        result = run_lowering_pipeline(mod)
        names = _all_op_names(result)
        assert BarrierOp.OPERATION_NAME in names

    def test_gemm_boundary_inserts_refresh_barrier(self):
        """gemm 输出若紧接着作为更大 full-K 的输入，应插入 refresh barrier。"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=1, k=1, n=64, precision=2)
                GemmOp.build(m=1, k=896, n=896, precision=2)
        result = run_lowering_pipeline(mod)
        names = _all_op_names(result)
        assert BarrierOp.OPERATION_NAME in names


# ============================================================
# 参数化模型配置测试
# ============================================================

# (名称, K, M, precision)
_MODEL_CONFIGS = [
    ("tiny_w4a4",    64,   8,  0),  # 最小配置，W4A4
    ("qwen_w4a4",   896,  14,  0),  # Qwen2.5-0.5B 典型维度，W4A4
    ("llama_w4a8",  512,  16,  1),  # Llama 风格，W4A8
    ("fp16_small",  256,   8,  2),  # FP16 小模型
    ("fp16_large", 2048,  32,  2),  # FP16 大模型，多块 K+M
]


@pytest.mark.parametrize("name,k,m,precision", _MODEL_CONFIGS,
                         ids=[c[0] for c in _MODEL_CONFIGS])
class TestModelConfigs:
    """各模型配置的端到端管线验证"""

    def test_no_high_ops_after_pipeline(self, name, k, m, precision):
        """所有模型配置: 输出不含 PlluHigh ops"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=m, k=k, n=1, precision=precision)
        result = run_lowering_pipeline(mod)
        assert not _has_high_ops(result), f"{name}: 输出仍含 PlluHigh ops"

    def test_has_mac_start_after_pipeline(self, name, k, m, precision):
        """所有模型配置: 输出含 mac_start"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=m, k=k, n=1, precision=precision)
        result = run_lowering_pipeline(mod)
        names = _all_op_names(result)
        assert MacStartOp.OPERATION_NAME in names, f"{name}: 输出缺少 mac_start"

    def test_has_dma_req_after_pipeline(self, name, k, m, precision):
        """所有模型配置: 输出含 dma_req"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=m, k=k, n=1, precision=precision)
        result = run_lowering_pipeline(mod)
        names = _all_op_names(result)
        assert DmaReqOp.OPERATION_NAME in names, f"{name}: 输出缺少 dma_req"


# ============================================================
# 自定义 L1Layout 测试
# ============================================================

class TestCustomLayout:
    """使用自定义 L1Layout 的管线测试"""

    def test_custom_layout_passed_through(self):
        """自定义 layout 能正确传入管线"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        from pllu_compiler.core.l1_layout import L1Layout
        layout = L1Layout(total_half=32 * 1024)
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=8, k=64, n=1, precision=0)
        result = run_lowering_pipeline(mod, layout=layout)
        assert not _has_high_ops(result)
        assert _has_low_ops(result)

    def test_default_layout_is_used_when_none(self):
        """layout=None 时使用默认 L1Layout"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=8, k=64, n=1, precision=0)
        result = run_lowering_pipeline(mod, layout=None)
        assert not _has_high_ops(result)
        assert _has_low_ops(result)
