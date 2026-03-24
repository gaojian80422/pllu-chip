"""L1Allocation pass 测试 — 为 tiled ops 分配 L1 地址"""
import pytest
from mlir.ir import Context, Location, InsertionPoint, Module, IntegerAttr
from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import TiledGemmOp, ElementwiseOp, ActivationOp


def _make_ctx():
    ctx = Context()
    register_pllu_dialects(ctx)
    ctx.allow_unregistered_dialects = True
    return ctx


class TestTiledGemmAllocation:
    """TiledGemmOp L1 地址分配"""

    def test_weight_addr_assigned(self):
        from pllu_compiler.passes.l1_allocation import l1_allocation_pass
        from pllu_compiler.core.l1_layout import L1Layout
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=64,
                                  precision=0, is_first_k=1, is_last_k=1)
        result = l1_allocation_pass(mod, layout)
        op = list(result.body.operations)[0]
        assert "l1.weight_addr" in op.attributes
        assert IntegerAttr(op.attributes["l1.weight_addr"]).value == layout.weight_start
        assert "l1.activation_addr" in op.attributes
        assert "l1.output_addr" in op.attributes

    def test_multiple_tiled_gemm_same_weight_addr(self):
        """分时复用: 多个 TiledGemmOp 共用同一 L1 权重区"""
        from pllu_compiler.passes.l1_allocation import l1_allocation_pass
        from pllu_compiler.core.l1_layout import L1Layout
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=511,
                                  precision=0, is_first_k=1, is_last_k=0)
                TiledGemmOp.build(m_offset=0, k_offset=511, m_size=8, k_size=385,
                                  precision=0, is_first_k=0, is_last_k=1)
        result = l1_allocation_pass(mod, layout)
        ops = list(result.body.operations)
        addr0 = IntegerAttr(ops[0].attributes["l1.weight_addr"]).value
        addr1 = IntegerAttr(ops[1].attributes["l1.weight_addr"]).value
        assert addr0 == addr1  # 分时复用同一区域


class TestNonGemmAllocation:
    """非 gemm ops 的地址分配"""

    def test_elementwise_uses_output_buf(self):
        from pllu_compiler.passes.l1_allocation import l1_allocation_pass
        from pllu_compiler.core.l1_layout import L1Layout
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                ElementwiseOp.build("add")
        result = l1_allocation_pass(mod, layout)
        op = list(result.body.operations)[0]
        assert "l1.input_addr" in op.attributes
        assert "l1.output_addr" in op.attributes

    def test_activation_has_lut_addr(self):
        from pllu_compiler.passes.l1_allocation import l1_allocation_pass
        from pllu_compiler.core.l1_layout import L1Layout
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                ActivationOp.build("silu")
        result = l1_allocation_pass(mod, layout)
        op = list(result.body.operations)[0]
        assert "l1.lut_addr" in op.attributes
        assert IntegerAttr(op.attributes["l1.lut_addr"]).value == layout.lut_start
