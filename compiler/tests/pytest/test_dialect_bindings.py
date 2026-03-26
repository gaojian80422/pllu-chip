"""
测试 PlluLow / PlluHigh Python Dialect wrapper 类

覆盖：build、isa、属性读写、全量枚举、往返一致性
运行：pytest compiler/tests/pytest/test_dialect_bindings.py -v
"""

import pytest
from mlir.ir import Context, Module, InsertionPoint, Location


# ============================================================
# 辅助：创建带 allow_unregistered_dialects 的 MLIR Context
# ============================================================

def make_ctx():
    """创建允许未注册 dialect 的 MLIR Context"""
    ctx = Context()
    ctx.allow_unregistered_dialects = True
    return ctx


def parse_ir(ctx, ir_text):
    """在给定 context 内解析 MLIR IR 文本，返回 Module

    注意：调用前必须确保 ctx.allow_unregistered_dialects = True，
    否则 pllu_low/pllu_high 自定义 dialect 无法被解析。
    """
    ctx.allow_unregistered_dialects = True
    return Module.parse(ir_text, ctx)


# ============================================================
# PlluLow Dialect 测试
# ============================================================

class TestPlluLowBindings:
    """PlluLow 48 个 op 的 Python wrapper 测试"""

    def test_nop_build_and_check(self):
        """NopOp build + isa 检查"""
        from pllu.dialects.pllu_low import NopOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = NopOp.build()
            # isa 检查应通过
            assert NopOp.isa(op)
            # 操作名称应正确
            assert str(op.name) == "pllu_low.nop"

    def test_load_imm_attributes(self):
        """LoadImmOp 属性读写"""
        from pllu.dialects.pllu_low import LoadImmOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = LoadImmOp.build(dst=5, imm=42)
            assert LoadImmOp.isa(op)
            assert LoadImmOp.dst(op) == 5
            assert LoadImmOp.imm(op) == 42

    def test_mac_start_attributes(self):
        """MacStartOp 3 个属性（src1/src2/imm）"""
        from pllu.dialects.pllu_low import MacStartOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = MacStartOp.build(src1=8, src2=16, imm=1)
            assert MacStartOp.isa(op)
            assert MacStartOp.src1(op) == 8
            assert MacStartOp.src2(op) == 16
            assert MacStartOp.imm(op) == 1

    def test_all_48_ops_have_build(self):
        """ALL_OPS 映射表包含且仅包含 48 个 op，每个 op 有 build 静态方法"""
        from pllu.dialects.pllu_low import ALL_OPS
        assert len(ALL_OPS) == 48, f"期望 48 个 op，实际 {len(ALL_OPS)} 个"
        for name, cls in ALL_OPS.items():
            assert hasattr(cls, "build"), f"{name} 缺少 build 方法"
            assert hasattr(cls, "isa"), f"{name} 缺少 isa 方法"
            assert cls.OPERATION_NAME == name, f"{name} OPERATION_NAME 不一致"

    def test_parse_and_iterate(self):
        """解析 IR 后用 isa() 检查类型

        注意：Module.parse 配合 allow_unregistered_dialects 时，
        自定义 op 必须使用 generic assembly format（op 名称用双引号包裹）。
        """
        from pllu.dialects.pllu_low import NopOp, HaltOp, LoadImmOp
        ctx = make_ctx()
        # generic assembly format：op 名称用双引号
        ir = """
            func.func @test() {
                "pllu_low.nop"() : () -> ()
                "pllu_low.load_imm"() {dst = 3 : i32, imm = 100 : i32} : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        """
        mod = parse_ir(ctx, ir)
        # 遍历 func body，找出 PLLU op
        func_op = mod.body.operations[0]
        body_block = func_op.regions[0].blocks[0]
        op_names = [str(op.name) for op in body_block.operations]
        assert "pllu_low.nop" in op_names
        assert "pllu_low.halt" in op_names
        assert "pllu_low.load_imm" in op_names
        # 验证 isa() 能正确识别解析后的 op
        for op in body_block.operations:
            if str(op.name) == "pllu_low.nop":
                assert NopOp.isa(op)
            elif str(op.name) == "pllu_low.halt":
                assert HaltOp.isa(op)
            elif str(op.name) == "pllu_low.load_imm":
                assert LoadImmOp.isa(op)

    def test_roundtrip(self):
        """build → IR文本解析 → 属性一致

        使用 generic assembly format 解析 IR，然后用 wrapper 读取属性，
        验证往返（build 参数 → parse → getter）数据无损。
        """
        from pllu.dialects.pllu_low import LoadImmOp
        ctx = make_ctx()
        # generic assembly format：op 名称用双引号
        ir = """
            func.func @roundtrip() {
                "pllu_low.load_imm"() {dst = 7 : i32, imm = 255 : i32} : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        """
        mod = parse_ir(ctx, ir)
        func_op = mod.body.operations[0]
        body_block = func_op.regions[0].blocks[0]
        # 找到 load_imm op
        load_op = None
        for op in body_block.operations:
            if str(op.name) == "pllu_low.load_imm":
                load_op = op
                break
        assert load_op is not None, "未找到 load_imm op"
        assert LoadImmOp.isa(load_op)
        assert LoadImmOp.dst(load_op) == 7
        assert LoadImmOp.imm(load_op) == 255

    def test_vec_op_4_attrs(self):
        """VecOpOp 4 个属性（dst/src1/src2/imm）"""
        from pllu.dialects.pllu_low import VecOpOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = VecOpOp.build(dst=0, src1=1, src2=2, imm=3)
            assert VecOpOp.isa(op)
            assert VecOpOp.dst(op) == 0
            assert VecOpOp.src1(op) == 1
            assert VecOpOp.src2(op) == 2
            assert VecOpOp.imm(op) == 3

    def test_no_attr_ops(self):
        """无属性 op（nop/halt/swap_buffer/dma_wait/loop_end）build 正常"""
        from pllu.dialects.pllu_low import (
            NopOp, HaltOp, SwapBufferOp, DmaWaitOp, LoopEndOp
        )
        ctx = make_ctx()
        with ctx, Location.unknown():
            for cls in [NopOp, HaltOp, SwapBufferOp, DmaWaitOp, LoopEndOp]:
                op = cls.build()
                assert cls.isa(op), f"{cls.OPERATION_NAME} isa 检查失败"

    def test_isa_negative(self):
        """isa 对不匹配的 op 应返回 False"""
        from pllu.dialects.pllu_low import NopOp, HaltOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            halt_op = HaltOp.build()
            # NopOp.isa 对 halt op 应返回 False
            assert not NopOp.isa(halt_op)

    def test_arith_ops_three_attrs(self):
        """算术类 op（add_r/sub_r/mul_r/and_r/or_r）有 dst/src1/src2 三个属性"""
        from pllu.dialects.pllu_low import AddROp, SubROp, MulROp, AndROp, OrROp
        ctx = make_ctx()
        with ctx, Location.unknown():
            for cls in [AddROp, SubROp, MulROp, AndROp, OrROp]:
                op = cls.build(dst=1, src1=2, src2=3)
                assert cls.isa(op)
                assert cls.dst(op) == 1
                assert cls.src1(op) == 2
                assert cls.src2(op) == 3

    def test_cmp_r_four_attrs(self):
        """CmpROp 有 dst/src1/src2/imm 四个属性"""
        from pllu.dialects.pllu_low import CmpROp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = CmpROp.build(dst=0, src1=1, src2=2, imm=3)
            assert CmpROp.isa(op)
            assert CmpROp.dst(op) == 0
            assert CmpROp.src1(op) == 1
            assert CmpROp.src2(op) == 2
            assert CmpROp.imm(op) == 3

    def test_call_op_roundtrip(self):
        """CallOp 应携带 target_addr 立即数。"""
        from pllu.dialects import pllu_low as lo
        ctx = make_ctx()
        with ctx, Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                lo.CallOp.build(0x100)
        op = list(mod.body.operations)[0]
        assert lo.CallOp.isa(op)
        assert lo.CallOp.imm(op) == 0x100

    def test_ret_op_roundtrip(self):
        """RetOp 无操作数。"""
        from pllu.dialects import pllu_low as lo
        ctx = make_ctx()
        with ctx, Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                lo.RetOp.build()
        op = list(mod.body.operations)[0]
        assert lo.RetOp.isa(op)

    def test_dma_req_2d_four_attrs(self):
        """DmaReq2dOp 有 dst/src1/src2/imm 四个属性"""
        from pllu.dialects.pllu_low import DmaReq2dOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = DmaReq2dOp.build(dst=0, src1=4, src2=8, imm=256)
            assert DmaReq2dOp.isa(op)
            assert DmaReq2dOp.dst(op) == 0
            assert DmaReq2dOp.src1(op) == 4
            assert DmaReq2dOp.src2(op) == 8
            assert DmaReq2dOp.imm(op) == 256

    def test_all_op_names_prefix(self):
        """ALL_OPS 中所有 key 必须以 'pllu_low.' 开头"""
        from pllu.dialects.pllu_low import ALL_OPS
        for name in ALL_OPS:
            assert name.startswith("pllu_low."), f"'{name}' 不以 pllu_low. 开头"


# ============================================================
# PlluHigh Dialect 测试
# ============================================================

class TestPlluHighBindings:
    """PlluHigh 20 个 op 的 Python wrapper 测试"""

    def test_gemm_build(self):
        """GemmOp 4 个 i32 属性（m/k/n/precision）"""
        from pllu.dialects.pllu_high import GemmOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = GemmOp.build(m=1, k=4096, n=4096, precision=0)
            assert GemmOp.isa(op)
            assert GemmOp.m(op) == 1
            assert GemmOp.k(op) == 4096
            assert GemmOp.n(op) == 4096
            assert GemmOp.precision(op) == 0

    def test_gemm_symbolic_defaults(self):
        """GemmOp symbolic 属性默认为 0"""
        from pllu.dialects.pllu_high import GemmOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = GemmOp.build(m=1, k=64, n=8, precision=2)
            assert GemmOp.m_symbolic(op) == 0
            assert GemmOp.k_symbolic(op) == 0

    def test_gemm_m_symbolic(self):
        """GemmOp m_symbolic 属性读写"""
        from pllu.dialects.pllu_high import GemmOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = GemmOp.build(m=512, k=64, n=1, precision=2, m_symbolic=2)
            assert GemmOp.m(op) == 512
            assert GemmOp.m_symbolic(op) == 2
            assert GemmOp.k_symbolic(op) == 0

    def test_gemm_k_symbolic(self):
        """GemmOp k_symbolic 属性读写"""
        from pllu.dialects.pllu_high import GemmOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = GemmOp.build(m=1, k=512, n=64, precision=2, k_symbolic=2)
            assert GemmOp.k_symbolic(op) == 2
            assert GemmOp.m_symbolic(op) == 0

    def test_softmax_length_symbolic_default(self):
        """SoftmaxOp length_symbolic 默认 0"""
        from pllu.dialects.pllu_high import SoftmaxOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = SoftmaxOp.build()
            assert SoftmaxOp.length_symbolic(op) == 0

    def test_softmax_length_symbolic(self):
        """SoftmaxOp length_symbolic 读写"""
        from pllu.dialects.pllu_high import SoftmaxOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = SoftmaxOp.build(length_symbolic=2)
            assert SoftmaxOp.length_symbolic(op) == 2

    def test_activation_str_attr(self):
        """ActivationOp 字符串属性（func_name）"""
        from pllu.dialects.pllu_high import ActivationOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = ActivationOp.build(func_name="silu")
            assert ActivationOp.isa(op)
            assert ActivationOp.func_name(op) == "silu"

    def test_input_load_op_roundtrip(self):
        """InputLoadOp: L2→L1 input load per K-tile"""
        from pllu.dialects.pllu_high import InputLoadOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                op = InputLoadOp.build(l2_offset=0, size=1024)
            ops = list(mod.body.operations)
            assert len(ops) == 1
            assert InputLoadOp.isa(ops[0])
            assert InputLoadOp.l2_offset(ops[0]) == 0
            assert InputLoadOp.size(ops[0]) == 1024
            assert InputLoadOp.base_sel(ops[0]) == 3

    def test_bias_add_op_roundtrip(self):
        """BiasAddOp: 显式 bias 广播加法"""
        from pllu.dialects.pllu_high import BiasAddOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                op = BiasAddOp.build(bias_dim=896, num_pllus=64)
            ops = list(mod.body.operations)
            assert len(ops) == 1
            assert BiasAddOp.isa(ops[0])
            assert BiasAddOp.bias_dim(ops[0]) == 896
            assert BiasAddOp.num_pllus(ops[0]) == 64

    def test_all_30_ops_have_build(self):
        """ALL_OPS 映射表包含 30 个 op (29 旧有 + 1 BiasAdd)"""
        from pllu.dialects.pllu_high import ALL_OPS
        assert len(ALL_OPS) == 30, f"期望 30 个 op，实际 {len(ALL_OPS)} 个"
        for name, cls in ALL_OPS.items():
            assert hasattr(cls, "build"), f"{name} 缺少 build 方法"
            assert hasattr(cls, "isa"), f"{name} 缺少 isa 方法"
            assert cls.OPERATION_NAME == name

    def test_layer_norm_float_attr(self):
        """LayerNormOp eps 浮点属性读写"""
        from pllu.dialects.pllu_high import LayerNormOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = LayerNormOp.build(hidden_dim=4096, eps=1e-5, num_pllus=64, l2_temp_base=0)
            assert LayerNormOp.isa(op)
            assert LayerNormOp.hidden_dim(op) == 4096
            assert LayerNormOp.num_pllus(op) == 64
            # eps 为浮点，允许小误差
            assert abs(LayerNormOp.eps(op) - 1e-5) < 1e-10

    def test_rms_norm_float_attr(self):
        """RmsNormOp eps 浮点属性"""
        from pllu.dialects.pllu_high import RmsNormOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = RmsNormOp.build(hidden_dim=4096, eps=1e-6, num_pllus=64)
            assert RmsNormOp.isa(op)
            assert abs(RmsNormOp.eps(op) - 1e-6) < 1e-12

    def test_attention_mixed_attrs(self):
        """AttentionOp i32 + str 混合属性"""
        from pllu.dialects.pllu_high import AttentionOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = AttentionOp.build(
                num_heads=32, num_kv_heads=8, head_dim=128,
                max_seq_len=2048, mode="decode"
            )
            assert AttentionOp.isa(op)
            assert AttentionOp.num_heads(op) == 32
            assert AttentionOp.num_kv_heads(op) == 8
            assert AttentionOp.head_dim(op) == 128
            assert AttentionOp.max_seq_len(op) == 2048
            assert AttentionOp.mode(op) == "decode"

    def test_ffn_mixed_attrs(self):
        """FfnOp i32 + str 混合属性"""
        from pllu.dialects.pllu_high import FfnOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = FfnOp.build(ffn_dim=11008, activation="silu", has_gate=1)
            assert FfnOp.isa(op)
            assert FfnOp.ffn_dim(op) == 11008
            assert FfnOp.activation(op) == "silu"
            assert FfnOp.has_gate(op) == 1

    def test_quantize_dual_str_attrs(self):
        """QuantizeOp 双字符串属性（quant_type + scale_type）"""
        from pllu.dialects.pllu_high import QuantizeOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = QuantizeOp.build(quant_type="w4a4", scale_type="per_channel")
            assert QuantizeOp.isa(op)
            assert QuantizeOp.quant_type(op) == "w4a4"
            assert QuantizeOp.scale_type(op) == "per_channel"

    def test_no_attr_ops(self):
        """无属性 op（softmax/swap_buffer）build 正常"""
        from pllu.dialects.pllu_high import SoftmaxOp, SwapBufferHighOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            for cls in [SoftmaxOp, SwapBufferHighOp]:
                op = cls.build()
                assert cls.isa(op), f"{cls.OPERATION_NAME} isa 检查失败"

    def test_barrier_high_mask_attr(self):
        """BarrierHighOp mask 属性"""
        from pllu.dialects.pllu_high import BarrierHighOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = BarrierHighOp.build(mask=0xFF)
            assert BarrierHighOp.isa(op)
            assert BarrierHighOp.mask(op) == 0xFF

    def test_reduce_high_str_and_i32(self):
        """ReduceHighOp op 字符串 + length i32"""
        from pllu.dialects.pllu_high import ReduceHighOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = ReduceHighOp.build(op_name="sum", length=64)
            assert ReduceHighOp.isa(op)
            assert ReduceHighOp.op_name(op) == "sum"
            assert ReduceHighOp.length(op) == 64

    def test_rope_two_i32_attrs(self):
        """RopeOp head_dim + rope_dim 两个 i32 属性"""
        from pllu.dialects.pllu_high import RopeOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = RopeOp.build(head_dim=128, rope_dim=128)
            assert RopeOp.isa(op)
            assert RopeOp.head_dim(op) == 128
            assert RopeOp.rope_dim(op) == 128

    def test_topk_k_attr(self):
        """TopkOp k 属性"""
        from pllu.dialects.pllu_high import TopkOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = TopkOp.build(k=50)
            assert TopkOp.isa(op)
            assert TopkOp.k(op) == 50

    def test_layer_loop_attr(self):
        """LayerLoopOp num_layers 属性"""
        from pllu.dialects.pllu_high import LayerLoopOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = LayerLoopOp.build(num_layers=32)
            assert LayerLoopOp.isa(op)
            assert LayerLoopOp.num_layers(op) == 32

    def test_moe_ffn_attrs(self):
        """MoeFfnOp 4 个属性（num_experts/top_k/ffn_dim/activation）"""
        from pllu.dialects.pllu_high import MoeFfnOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = MoeFfnOp.build(num_experts=8, top_k=2, ffn_dim=2048, activation="silu")
            assert MoeFfnOp.isa(op)
            assert MoeFfnOp.num_experts(op) == 8
            assert MoeFfnOp.top_k(op) == 2
            assert MoeFfnOp.ffn_dim(op) == 2048
            assert MoeFfnOp.activation(op) == "silu"

    def test_all_op_names_prefix(self):
        """ALL_OPS 中所有 key 必须以 'pllu_high.' 开头"""
        from pllu.dialects.pllu_high import ALL_OPS
        for name in ALL_OPS:
            assert name.startswith("pllu_high."), f"'{name}' 不以 pllu_high. 开头"

    def test_isa_negative(self):
        """isa 对不匹配的 op 应返回 False"""
        from pllu.dialects.pllu_high import GemmOp, SoftmaxOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            softmax_op = SoftmaxOp.build()
            # GemmOp.isa 对 softmax op 应返回 False
            assert not GemmOp.isa(softmax_op)

    def test_dma_store_result_kv_store(self):
        """DmaStoreResultOp kv_store 属性"""
        from pllu.dialects.pllu_high import DmaStoreResultOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = DmaStoreResultOp.build(src_addr=0, dst_offset=0, size=128, base_sel=1, kv_store=1)
            assert DmaStoreResultOp.kv_store(op) == 1

    def test_dma_store_result_kv_store_default(self):
        """DmaStoreResultOp kv_store 默认 0"""
        from pllu.dialects.pllu_high import DmaStoreResultOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = DmaStoreResultOp.build(src_addr=0, dst_offset=0, size=128, base_sel=0)
            assert DmaStoreResultOp.kv_store(op) == 0

    def test_input_load_kv_read(self):
        """InputLoadOp kv_read 属性"""
        from pllu.dialects.pllu_high import InputLoadOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = InputLoadOp.build(l2_offset=0, size=128, kv_read=2)
            assert InputLoadOp.kv_read(op) == 2

    def test_input_load_kv_read_default(self):
        """InputLoadOp kv_read 默认 0"""
        from pllu.dialects.pllu_high import InputLoadOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = InputLoadOp.build(l2_offset=0, size=128)
            assert InputLoadOp.kv_read(op) == 0

    def test_input_load_base_sel(self):
        """InputLoadOp base_sel 属性"""
        from pllu.dialects.pllu_high import InputLoadOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = InputLoadOp.build(l2_offset=0, size=128, base_sel=2)
            assert InputLoadOp.base_sel(op) == 2

    def test_gemm_dma_direction(self):
        """GemmOp dma_direction/dma_base_sel 属性"""
        from pllu.dialects.pllu_high import GemmOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = GemmOp.build(m=1, k=512, n=64, precision=2, k_symbolic=2, dma_direction=2, dma_base_sel=1)
            assert GemmOp.dma_direction(op) == 2
            assert GemmOp.dma_base_sel(op) == 1

    def test_gemm_dma_direction_default(self):
        """GemmOp dma_direction/dma_base_sel 默认 0"""
        from pllu.dialects.pllu_high import GemmOp
        ctx = make_ctx()
        with ctx, Location.unknown():
            op = GemmOp.build(m=1, k=64, n=8, precision=2)
            assert GemmOp.dma_direction(op) == 0
            assert GemmOp.dma_base_sel(op) == 0


# ============================================================
# 跨 Dialect 互导入测试
# ============================================================

class TestCrossDialect:
    """PlluLow 和 PlluHigh 互导入，验证两个模块独立性"""

    def test_import_both_modules(self):
        """两个 dialect 模块可同时导入"""
        from pllu.dialects import pllu_low, pllu_high
        assert pllu_low is not None
        assert pllu_high is not None

    def test_all_ops_count(self):
        """两个 dialect 总共 78 个 op (48 low + 30 high)"""
        from pllu.dialects.pllu_low import ALL_OPS as LOW_OPS
        from pllu.dialects.pllu_high import ALL_OPS as HIGH_OPS
        assert len(LOW_OPS) == 48
        assert len(HIGH_OPS) == 30

    def test_no_name_collision(self):
        """两个 dialect 的 op 名称无冲突"""
        from pllu.dialects.pllu_low import ALL_OPS as LOW_OPS
        from pllu.dialects.pllu_high import ALL_OPS as HIGH_OPS
        intersection = set(LOW_OPS.keys()) & set(HIGH_OPS.keys())
        assert len(intersection) == 0, f"名称冲突: {intersection}"

    def test_register_pllu_dialects(self):
        """register_pllu_dialects 正确设置 context 标志"""
        from pllu import register_pllu_dialects
        ctx = Context()
        register_pllu_dialects(ctx)
        assert ctx.allow_unregistered_dialects
