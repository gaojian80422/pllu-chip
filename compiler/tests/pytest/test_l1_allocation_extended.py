"""L1 Allocation pass 扩展测试

覆盖地址分配的深层场景：
  - 多个 TiledGemmOp 地址分配一致性
  - 不同精度模式下的分配
  - 混合 op 类型的地址分配
  - 地址边界验证
"""
import pytest
from mlir.ir import Context, Location, InsertionPoint, Module, IntegerAttr, IntegerType
from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import TiledGemmOp, ElementwiseOp, ActivationOp, RmsNormOp
from pllu_compiler.core.l1_layout import L1Layout


def _make_ctx():
    ctx = Context()
    register_pllu_dialects(ctx)
    ctx.allow_unregistered_dialects = True
    return ctx


def _i32_attr(val):
    return IntegerAttr.get(IntegerType.get_signless(32), int(val))


# ============================================================
# TestGemmAddressConsistency: Gemm 地址一致性
# ============================================================

class TestGemmAddressConsistency:

    def test_single_gemm_all_addrs(self):
        """单个 TiledGemmOp 被分配 weight/activation/output 地址"""
        from pllu_compiler.passes.l1_allocation import l1_allocation_pass
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=64,
                                  precision=0, is_first_k=1, is_last_k=1)
        result = l1_allocation_pass(mod, layout)
        op = list(result.body.operations)[0]
        assert "l1.weight_addr" in op.attributes
        assert "l1.activation_addr" in op.attributes
        assert "l1.output_addr" in op.attributes

    def test_weight_addr_at_weight_start(self):
        """weight 地址 = layout.weight_start"""
        from pllu_compiler.passes.l1_allocation import l1_allocation_pass
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=64,
                                  precision=0, is_first_k=1, is_last_k=1)
        result = l1_allocation_pass(mod, layout)
        op = list(result.body.operations)[0]
        assert IntegerAttr(op.attributes["l1.weight_addr"]).value == layout.weight_start

    def test_two_gemms_share_weight_addr(self):
        """分时复用: 多个 TiledGemmOp 共用同一 L1 权重区"""
        from pllu_compiler.passes.l1_allocation import l1_allocation_pass
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=4088,
                                  precision=0, is_first_k=1, is_last_k=0)
                TiledGemmOp.build(m_offset=0, k_offset=4088, m_size=8, k_size=8,
                                  precision=0, is_first_k=0, is_last_k=1)
        result = l1_allocation_pass(mod, layout)
        ops = list(result.body.operations)
        addr0 = IntegerAttr(ops[0].attributes["l1.weight_addr"]).value
        addr1 = IntegerAttr(ops[1].attributes["l1.weight_addr"]).value
        assert addr0 == addr1

    def test_activation_addr_at_activation_start(self):
        """activation 地址 = layout.activation_start"""
        from pllu_compiler.passes.l1_allocation import l1_allocation_pass
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=64,
                                  precision=0, is_first_k=1, is_last_k=1)
        result = l1_allocation_pass(mod, layout)
        op = list(result.body.operations)[0]
        assert IntegerAttr(op.attributes["l1.activation_addr"]).value == layout.activation_start

    def test_output_addr_at_output_start(self):
        """output 地址 = layout.output_start"""
        from pllu_compiler.passes.l1_allocation import l1_allocation_pass
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=64,
                                  precision=0, is_first_k=1, is_last_k=1)
        result = l1_allocation_pass(mod, layout)
        op = list(result.body.operations)[0]
        assert IntegerAttr(op.attributes["l1.output_addr"]).value == layout.output_start


# ============================================================
# TestNonGemmOps: 非 Gemm op 分配
# ============================================================

class TestNonGemmOps:

    def test_elementwise_has_input_output(self):
        """ElementwiseOp 被分配 input/output 地址"""
        from pllu_compiler.passes.l1_allocation import l1_allocation_pass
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
        """ActivationOp 被分配 lut 地址"""
        from pllu_compiler.passes.l1_allocation import l1_allocation_pass
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                ActivationOp.build("silu")
        result = l1_allocation_pass(mod, layout)
        op = list(result.body.operations)[0]
        assert "l1.lut_addr" in op.attributes
        assert IntegerAttr(op.attributes["l1.lut_addr"]).value == layout.lut_start

    def test_activation_lut_addr_matches_layout(self):
        """lut 地址等于 layout.lut_start"""
        from pllu_compiler.passes.l1_allocation import l1_allocation_pass
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                ActivationOp.build("gelu")
        result = l1_allocation_pass(mod, layout)
        op = list(result.body.operations)[0]
        assert IntegerAttr(op.attributes["l1.lut_addr"]).value == layout.lut_start

    def test_multiple_lut_ops_get_distinct_addresses(self):
        """同一层多个 SET_LUT 应分配到 LUT 区不同槽位。"""
        from pllu_compiler.passes.l1_allocation import l1_allocation_pass
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                RmsNormOp.build(hidden_dim=896, eps=1e-5, num_pllus=64)
                ActivationOp.build("silu")
        result = l1_allocation_pass(mod, layout)
        ops = list(result.body.operations)
        lut0 = IntegerAttr(ops[0].attributes["l1.lut_addr"]).value
        lut1 = IntegerAttr(ops[1].attributes["l1.lut_addr"]).value
        assert lut0 == layout.lut_addr_for(0)
        assert lut1 == layout.lut_addr_for(1)
        assert lut1 > lut0


# ============================================================
# TestCustomLayout: 自定义布局分配
# ============================================================

class TestCustomLayout:

    def test_custom_layout_weight_addr(self):
        """自定义布局下 weight 地址正确"""
        from pllu_compiler.passes.l1_allocation import l1_allocation_pass
        layout = L1Layout(total_half=64 * 1024, dma_max_bytes=64 * 1024)
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=64,
                                  precision=0, is_first_k=1, is_last_k=1)
        result = l1_allocation_pass(mod, layout)
        op = list(result.body.operations)[0]
        assert IntegerAttr(op.attributes["l1.weight_addr"]).value == layout.weight_start

    def test_default_layout_when_none(self):
        """不传 layout 参数时使用默认 L1Layout"""
        from pllu_compiler.passes.l1_allocation import l1_allocation_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=64,
                                  precision=0, is_first_k=1, is_last_k=1)
        result = l1_allocation_pass(mod)
        op = list(result.body.operations)[0]
        default_layout = L1Layout()
        assert IntegerAttr(op.attributes["l1.weight_addr"]).value == default_layout.weight_start
