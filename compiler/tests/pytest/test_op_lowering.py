"""OpLowering pass 测试 — PlluHigh ops → PlluLow ops"""
import pytest
from mlir.ir import Context, Location, InsertionPoint, Module, IntegerAttr, IntegerType
from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import (
    TiledGemmOp, TileLoopOp, TileLoopEndOp, DmaLoadWeightOp, DmaWaitHighOp,
    DmaPrefetchHighOp, SwapBufferHighOp, StoreTileResultOp, DmaStoreResultOp,
    ElementwiseOp, ActivationOp, SoftmaxOp, RmsNormOp, LayerNormOp, RopeOp,
    BarrierHighOp, ReduceHighOp, LayerLoopOp,
)
from pllu.dialects.pllu_low import (
    MacConfigOp, MacStartOp, MacSetScaleOp, LoadImmOp,
    LoopStartOp, LoopEndOp, DmaReqOp, DmaWaitOp, SwapBufferOp,
    VecOpOp, SetLutOp, LutExecOp, ReduceOpOp, BarrierOp, L2LoadVOp,
)


def _make_ctx():
    ctx = Context()
    register_pllu_dialects(ctx)
    ctx.allow_unregistered_dialects = True
    return ctx


def _i32_attr(val):
    return IntegerAttr.get(IntegerType.get_signless(32), int(val))


def _names(module):
    """返回 module 顶层 ops 的名称列表"""
    return [str(op.name) for op in module.body.operations]


def _ops_list(module):
    """返回 module 顶层 ops 列表"""
    return list(module.body.operations)


# ============================================================
# TiledGemmOp lowering
# ============================================================

class TestTiledGemmLowering:
    """TiledGemmOp → MAC 指令序列"""

    def test_first_and_last_k(self):
        """单块(首尾): mac_config(no accum, dequant) + mac_set_scale + load_imm×2 + mac_start"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                op = TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=64,
                                       precision=0, is_first_k=1, is_last_k=1)
                op.attributes["l1.weight_addr"] = _i32_attr(0x2000)
                op.attributes["l1.activation_addr"] = _i32_attr(0x1000)
                op.attributes["l1.output_addr"] = _i32_attr(0x0000)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert MacConfigOp.OPERATION_NAME in names
        assert MacStartOp.OPERATION_NAME in names
        # dequant 时需要 mac_set_scale
        assert MacSetScaleOp.OPERATION_NAME in names
        # 验证 mac_config imm: precision=0, no accum, dequant → 0 | (1<<4) = 16
        ops = _ops_list(result)
        cfg = next(o for o in ops if MacConfigOp.isa(o))
        assert MacConfigOp.imm(cfg) == 0 | (1 << 4)  # dequant=1, accum=0

    def test_first_k_only(self):
        """首块非末块: mac_config(no accum, no dequant), 无 mac_set_scale"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                op = TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=511,
                                       precision=0, is_first_k=1, is_last_k=0)
                op.attributes["l1.weight_addr"] = _i32_attr(0x2000)
                op.attributes["l1.activation_addr"] = _i32_attr(0x1000)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert MacConfigOp.OPERATION_NAME in names
        assert MacSetScaleOp.OPERATION_NAME not in names

    def test_middle_k_accumulate(self):
        """中间块: mac_config(accum=1, no dequant), 无 mac_set_scale"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                op = TiledGemmOp.build(m_offset=0, k_offset=511, m_size=8, k_size=385,
                                       precision=0, is_first_k=0, is_last_k=0)
                op.attributes["l1.weight_addr"] = _i32_attr(0x2000)
                op.attributes["l1.activation_addr"] = _i32_attr(0x1000)
                op.attributes["l1.output_addr"] = _i32_attr(0x0000)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert MacConfigOp.OPERATION_NAME in names
        assert MacSetScaleOp.OPERATION_NAME not in names
        # 验证 mac_config imm 含 accum 位
        ops = _ops_list(result)
        cfg = next(o for o in ops if MacConfigOp.isa(o))
        assert MacConfigOp.imm(cfg) & (1 << 2)  # accum=1

    def test_last_k_with_dequant(self):
        """末块(非首): mac_config(accum=1, dequant=1) + mac_set_scale"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                op = TiledGemmOp.build(m_offset=0, k_offset=511, m_size=8, k_size=385,
                                       precision=0, is_first_k=0, is_last_k=1)
                op.attributes["l1.weight_addr"] = _i32_attr(0x2000)
                op.attributes["l1.activation_addr"] = _i32_attr(0x1000)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert MacSetScaleOp.OPERATION_NAME in names
        # mac_config: precision=0, accum=1, dequant=1 → 0 | (1<<2) | (1<<4) = 20
        ops = _ops_list(result)
        cfg = next(o for o in ops if MacConfigOp.isa(o))
        assert MacConfigOp.imm(cfg) == (1 << 2) | (1 << 4)

    def test_mac_start_k_size(self):
        """mac_start 的 imm 应等于 k_size"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                op = TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=256,
                                       precision=0, is_first_k=1, is_last_k=1)
                op.attributes["l1.weight_addr"] = _i32_attr(0x2000)
                op.attributes["l1.activation_addr"] = _i32_attr(0x1000)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        ms = next(o for o in ops if MacStartOp.isa(o))
        assert MacStartOp.imm(ms) == 256

    def test_fp16_precision(self):
        """FP16 精度: mac_config imm 基值为 2"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                op = TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=64,
                                       precision=2, is_first_k=1, is_last_k=1)
                op.attributes["l1.weight_addr"] = _i32_attr(0x2000)
                op.attributes["l1.activation_addr"] = _i32_attr(0x1000)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        cfg = next(o for o in ops if MacConfigOp.isa(o))
        # precision=2, dequant=1 → 2 | (1<<4) = 18
        assert MacConfigOp.imm(cfg) == 2 | (1 << 4)


# ============================================================
# TileLoopOp / TileLoopEndOp lowering
# ============================================================

class TestTileLoopLowering:
    """TileLoopOp → loop_start, TileLoopEndOp → loop_end"""

    def test_loop_start(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TileLoopOp.build(dim="k", count=3, tile_size=511, remainder=256)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert LoopStartOp.OPERATION_NAME in names
        # loop_start imm = count
        ls = next(op for op in result.body.operations if LoopStartOp.isa(op))
        assert LoopStartOp.imm(ls) == 3

    def test_loop_end(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TileLoopEndOp.build(dim="k")
        result = op_lowering_pass(mod)
        names = _names(result)
        assert LoopEndOp.OPERATION_NAME in names

    def test_loop_pair(self):
        """TileLoopOp + body + TileLoopEndOp → loop_start + body_lowered + loop_end"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TileLoopOp.build(dim="k", count=2, tile_size=511, remainder=385)
                BarrierHighOp.build(0)
                TileLoopEndOp.build(dim="k")
        result = op_lowering_pass(mod)
        names = _names(result)
        assert names[0] == LoopStartOp.OPERATION_NAME
        assert names[1] == BarrierOp.OPERATION_NAME
        assert names[2] == LoopEndOp.OPERATION_NAME


# ============================================================
# DMA ops lowering
# ============================================================

class TestDmaLowering:
    """DMA ops → PlluLow DMA 指令"""

    def test_dma_load_weight(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                DmaLoadWeightOp.build(src_offset=0, dst_addr=0x2000, size=16352, base_sel=0)
        result = op_lowering_pass(mod)
        names = _names(result)
        # 2 × load_imm + 1 × dma_req
        assert names.count(LoadImmOp.OPERATION_NAME) == 2
        assert DmaReqOp.OPERATION_NAME in names

    def test_dma_load_weight_imm_encoding(self):
        """验证 dma_req imm 编码: [9:0]=length_units, [11:10]=base_sel, [13:12]=dir"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                # 256 bytes → 16 units, base_sel=1, dir=0
                DmaLoadWeightOp.build(src_offset=0, dst_addr=0x2000, size=256, base_sel=1)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        dma = next(o for o in ops if DmaReqOp.isa(o))
        imm = DmaReqOp.imm(dma)
        length_units = imm & 0x3FF
        base_sel = (imm >> 10) & 0x3
        direction = (imm >> 12) & 0x3
        assert length_units == 16  # 256 / 16
        assert base_sel == 1
        assert direction == 0  # DRAM → L1

    def test_dma_prefetch(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                DmaPrefetchHighOp.build(src_offset=16352, dst_addr=0x2000,
                                        size=12320, base_sel=0)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert names.count(LoadImmOp.OPERATION_NAME) == 2
        assert DmaReqOp.OPERATION_NAME in names

    def test_dma_wait(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                DmaWaitHighOp.build()
        result = op_lowering_pass(mod)
        names = _names(result)
        assert DmaWaitOp.OPERATION_NAME in names

    def test_swap_buffer(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                SwapBufferHighOp.build()
        result = op_lowering_pass(mod)
        names = _names(result)
        assert SwapBufferOp.OPERATION_NAME in names

    def test_dma_store_result(self):
        """DmaStoreResultOp → load_imm + load_imm + dma_req + dma_wait"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                DmaStoreResultOp.build(src_addr=0, dst_offset=0x1000,
                                       size=256, base_sel=0)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert names.count(LoadImmOp.OPERATION_NAME) == 2
        assert DmaReqOp.OPERATION_NAME in names
        assert DmaWaitOp.OPERATION_NAME in names

    def test_store_tile_result(self):
        """StoreTileResultOp → load_imm + load_imm + dma_req + dma_wait"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                StoreTileResultOp.build(m_offset=8, size=6)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert names.count(LoadImmOp.OPERATION_NAME) == 2
        assert DmaReqOp.OPERATION_NAME in names
        assert DmaWaitOp.OPERATION_NAME in names


# ============================================================
# 现有 ops lowering
# ============================================================

class TestExistingOpsLowering:
    """现有 ops 映射正确性（迁移自旧 lowering）"""

    def test_elementwise_add(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                ElementwiseOp.build("add")
        result = op_lowering_pass(mod)
        names = _names(result)
        assert VecOpOp.OPERATION_NAME in names
        # 验证 op_code: add=0
        ops = _ops_list(result)
        vec = next(o for o in ops if VecOpOp.isa(o))
        assert VecOpOp.imm(vec) == 0

    def test_elementwise_mul(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                ElementwiseOp.build("mul")
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        vec = next(o for o in ops if VecOpOp.isa(o))
        assert VecOpOp.imm(vec) == 2  # mul op_code=2

    def test_activation_silu(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                ActivationOp.build("silu")
        result = op_lowering_pass(mod)
        names = _names(result)
        assert SetLutOp.OPERATION_NAME in names
        assert LutExecOp.OPERATION_NAME in names

    def test_barrier(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                BarrierHighOp.build(15)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert BarrierOp.OPERATION_NAME in names
        # 验证 mask 透传
        ops = _ops_list(result)
        b = next(o for o in ops if BarrierOp.isa(o))
        assert BarrierOp.imm(b) == 15

    def test_reduce_sum(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                ReduceHighOp.build("sum", 8)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert ReduceOpOp.OPERATION_NAME in names
        # 验证 imm 编码: sum=0 | (8<<3)=64
        ops = _ops_list(result)
        r = next(o for o in ops if ReduceOpOp.isa(o))
        assert ReduceOpOp.imm(r) == 0 | (8 << 3)

    def test_reduce_max(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                ReduceHighOp.build("max", 8)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        r = next(o for o in ops if ReduceOpOp.isa(o))
        # max=1 | (8<<3)=65
        assert ReduceOpOp.imm(r) == 1 | (8 << 3)

    def test_layer_loop(self):
        """LayerLoopOp → loop_start"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                LayerLoopOp.build(32)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert LoopStartOp.OPERATION_NAME in names
        ops = _ops_list(result)
        ls = next(o for o in ops if LoopStartOp.isa(o))
        assert LoopStartOp.imm(ls) == 32


# ============================================================
# 复合 ops lowering
# ============================================================

class TestCompoundOpsLowering:
    """复合 ops 多指令展开"""

    def test_softmax(self):
        """SoftmaxOp → 7 条指令 (reduce + lut + reduce + lut + mul)"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                SoftmaxOp.build()
        result = op_lowering_pass(mod)
        names = _names(result)
        # 2 × reduce_op + 2 × set_lut + 2 × lut_exec + 1 × vec_op
        assert names.count(ReduceOpOp.OPERATION_NAME) == 2
        assert names.count(SetLutOp.OPERATION_NAME) == 2
        assert names.count(LutExecOp.OPERATION_NAME) == 2
        assert names.count(VecOpOp.OPERATION_NAME) == 1

    def test_rms_norm(self):
        """RmsNormOp → 5 条指令 (vec_mul + reduce + lut + lut_exec + vec_mul)"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                RmsNormOp.build(hidden_dim=896, eps=1e-5, num_pllus=64)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert names.count(VecOpOp.OPERATION_NAME) == 2     # x² + x*rsqrt
        assert names.count(ReduceOpOp.OPERATION_NAME) == 1   # sum
        assert names.count(SetLutOp.OPERATION_NAME) == 1     # rsqrt LUT
        assert names.count(LutExecOp.OPERATION_NAME) == 1    # rsqrt exec

    def test_layer_norm(self):
        """LayerNormOp → 5 条指令"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                LayerNormOp.build(hidden_dim=896, eps=1e-5, num_pllus=64,
                                  l2_temp_base=0)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert names.count(ReduceOpOp.OPERATION_NAME) == 2   # mean + var
        assert names.count(VecOpOp.OPERATION_NAME) == 3       # sub + sq + scale

    def test_rope(self):
        """RopeOp → 6 条指令 (load_imm + 2×l2_load_v + 3×vec_op)"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                RopeOp.build(head_dim=64, rope_dim=64)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert names.count(LoadImmOp.OPERATION_NAME) == 1
        assert names.count(L2LoadVOp.OPERATION_NAME) == 2
        assert names.count(VecOpOp.OPERATION_NAME) == 3


# ============================================================
# 混合场景
# ============================================================

class TestMixedOps:
    """多 op 混合场景"""

    def test_sequence_preservation(self):
        """验证多个 op 的顺序在 lowering 后保持"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                BarrierHighOp.build(0)
                ElementwiseOp.build("add")
                BarrierHighOp.build(15)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert names == [
            BarrierOp.OPERATION_NAME,
            VecOpOp.OPERATION_NAME,
            BarrierOp.OPERATION_NAME,
        ]

    def test_no_pllu_high_ops_remain(self):
        """lowering 后不应有 pllu_high.* 剩余"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TileLoopOp.build(dim="k", count=2, tile_size=511, remainder=385)
                op = TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=64,
                                       precision=0, is_first_k=1, is_last_k=1)
                op.attributes["l1.weight_addr"] = _i32_attr(0x2000)
                op.attributes["l1.activation_addr"] = _i32_attr(0x1000)
                DmaWaitHighOp.build()
                SwapBufferHighOp.build()
                TileLoopEndOp.build(dim="k")
        result = op_lowering_pass(mod)
        names = _names(result)
        for name in names:
            assert not name.startswith("pllu_high."), f"残留 PlluHigh op: {name}"

    def test_all_ops_are_pllu_low(self):
        """lowering 后所有 op 应为 pllu_low.*"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                ElementwiseOp.build("add")
                ActivationOp.build("silu")
                BarrierHighOp.build(0)
        result = op_lowering_pass(mod)
        names = _names(result)
        for name in names:
            assert name.startswith("pllu_low."), f"非 PlluLow op: {name}"
