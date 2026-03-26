"""IR 格式转换器测试

覆盖：
  - simple_ir_to_module + module_to_simple_ir 往返一致性
  - simple_high_ir_to_module PlluHigh 文本 → Module 转换
"""
from mlir.ir import Context, IntegerAttr, StringAttr, FloatAttr, F32Type


def make_ctx():
    ctx = Context()
    ctx.allow_unregistered_dialects = True
    return ctx


class TestSimpleIrToModule:
    """简单格式文本 -> MLIR Module"""

    def test_single_halt(self):
        """单条 halt -> Module 含一个 op"""
        from pllu_compiler.backend.ir_format import simple_ir_to_module

        ctx = make_ctx()
        ir = '''func.func @t() {
            pllu_low.halt
            return
        }'''
        mod = simple_ir_to_module(ctx, ir)
        func_op = mod.body.operations[0]
        ops = list(func_op.regions[0].blocks[0].operations)
        pllu_ops = [op for op in ops if str(op.name).startswith("pllu_low.")]
        assert len(pllu_ops) == 1
        assert str(pllu_ops[0].name) == "pllu_low.halt"

    def test_load_imm_attrs(self):
        """load_imm 参数正确映射为 dst/imm 属性"""
        from pllu_compiler.backend.ir_format import simple_ir_to_module
        from mlir.ir import IntegerAttr

        ctx = make_ctx()
        ir = '''func.func @t() {
            pllu_low.load_imm 5, 42
            return
        }'''
        mod = simple_ir_to_module(ctx, ir)
        func_op = mod.body.operations[0]
        for op in func_op.regions[0].blocks[0].operations:
            if str(op.name) == "pllu_low.load_imm":
                assert IntegerAttr(op.attributes["dst"]).value == 5
                assert IntegerAttr(op.attributes["imm"]).value == 42

    def test_multi_ops(self):
        """多条指令按序转换"""
        from pllu_compiler.backend.ir_format import simple_ir_to_module
        from pllu_compiler.backend.isa_encoder import encode_module, encode_pllu_low_ir

        ctx = make_ctx()
        ir = '''func.func @t() {
            pllu_low.load_imm 3, 10
            pllu_low.mac_config 2
            pllu_low.mac_start 8, 9, 1
            pllu_low.halt
            return
        }'''
        mod = simple_ir_to_module(ctx, ir)
        module_codes = encode_module(mod)
        text_codes = encode_pllu_low_ir(ir)
        assert module_codes == text_codes


class TestModuleToSimpleIr:
    """MLIR Module -> 简单格式文本"""

    def test_single_halt(self):
        """Module 含 halt -> 简单文本含 'pllu_low.halt'"""
        from pllu_compiler.backend.ir_format import (
            simple_ir_to_module, module_to_simple_ir,
        )
        ctx = make_ctx()
        ir = '''func.func @t() {
            pllu_low.halt
            return
        }'''
        mod = simple_ir_to_module(ctx, ir)
        result = module_to_simple_ir(mod)
        assert "pllu_low.halt" in result
        assert "return" in result

    def test_load_imm_args_order(self):
        """load_imm 属性按 _OP_FIELDS 顺序输出为位置参数"""
        from pllu_compiler.backend.ir_format import (
            simple_ir_to_module, module_to_simple_ir,
        )
        ctx = make_ctx()
        ir = '''func.func @t() {
            pllu_low.load_imm 7, 255
            return
        }'''
        mod = simple_ir_to_module(ctx, ir)
        result = module_to_simple_ir(mod)
        assert "pllu_low.load_imm 7, 255" in result

    def test_roundtrip_encode(self):
        """simple -> module -> simple -> 文本编码结果一致"""
        from pllu_compiler.backend.ir_format import (
            simple_ir_to_module, module_to_simple_ir,
        )
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir

        ctx = make_ctx()
        original = '''func.func @t() {
            pllu_low.load_imm 3, 10
            pllu_low.load_imm 4, 20
            pllu_low.add_r 5, 3, 4
            pllu_low.swap_buffer
            pllu_low.halt
            return
        }'''
        mod = simple_ir_to_module(ctx, original)
        roundtrip = module_to_simple_ir(mod)

        codes_original = encode_pllu_low_ir(original)
        codes_roundtrip = encode_pllu_low_ir(roundtrip)
        assert codes_original == codes_roundtrip

    def test_store_l1_field_order(self):
        """store_l1 特殊字段顺序（src2, src1, imm）保持正确"""
        from pllu_compiler.backend.ir_format import (
            simple_ir_to_module, module_to_simple_ir,
        )
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir

        ctx = make_ctx()
        original = '''func.func @t() {
            pllu_low.store_l1 6, 3, 8
            return
        }'''
        mod = simple_ir_to_module(ctx, original)
        roundtrip = module_to_simple_ir(mod)

        codes_original = encode_pllu_low_ir(original)
        codes_roundtrip = encode_pllu_low_ir(roundtrip)
        assert codes_original == codes_roundtrip

    def test_vec_op_4_fields(self):
        """4 字段 op（vec_op: dst/src1/src2/imm）往返正确"""
        from pllu_compiler.backend.ir_format import (
            simple_ir_to_module, module_to_simple_ir,
        )
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir

        ctx = make_ctx()
        original = '''func.func @t() {
            pllu_low.vec_op 5, 3, 4, 0
            return
        }'''
        mod = simple_ir_to_module(ctx, original)
        roundtrip = module_to_simple_ir(mod)

        codes_original = encode_pllu_low_ir(original)
        codes_roundtrip = encode_pllu_low_ir(roundtrip)
        assert codes_original == codes_roundtrip

    def test_negative_imm(self):
        """负数立即数往返正确"""
        from pllu_compiler.backend.ir_format import (
            simple_ir_to_module, module_to_simple_ir,
        )
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir

        ctx = make_ctx()
        original = '''func.func @t() {
            pllu_low.branch -5
            return
        }'''
        mod = simple_ir_to_module(ctx, original)
        roundtrip = module_to_simple_ir(mod)

        codes_original = encode_pllu_low_ir(original)
        codes_roundtrip = encode_pllu_low_ir(roundtrip)
        assert codes_original == codes_roundtrip


# ============================================================
# PlluHigh 简单文本 → Module 转换器测试
# ============================================================

class TestSimpleHighIrToModule:
    """PlluHigh 简单格式文本 → MLIR Module"""

    def test_swap_buffer_no_args(self):
        """无参数 op（swap_buffer）正确转换"""
        from pllu_compiler.backend.ir_format import simple_high_ir_to_module

        ctx = make_ctx()
        ir = '''func.func @t() {
            pllu_high.swap_buffer
            return
        }'''
        mod = simple_high_ir_to_module(ctx, ir)
        func_op = mod.body.operations[0]
        ops = [op for op in func_op.regions[0].blocks[0].operations
               if str(op.name).startswith("pllu_high.")]
        assert len(ops) == 1
        assert str(ops[0].name) == "pllu_high.swap_buffer"

    def test_gemm_i32_attrs(self):
        """gemm 全 i32 属性正确解析"""
        from pllu_compiler.backend.ir_format import simple_high_ir_to_module

        ctx = make_ctx()
        ir = '''func.func @t() {
            pllu_high.gemm 1, 64, 64, 2
            return
        }'''
        mod = simple_high_ir_to_module(ctx, ir)
        func_op = mod.body.operations[0]
        for op in func_op.regions[0].blocks[0].operations:
            if str(op.name) == "pllu_high.gemm":
                assert IntegerAttr(op.attributes["m"]).value == 1
                assert IntegerAttr(op.attributes["k"]).value == 64
                assert IntegerAttr(op.attributes["n"]).value == 64
                assert IntegerAttr(op.attributes["precision"]).value == 2

    def test_activation_str_attr(self):
        """activation 字符串属性正确解析"""
        from pllu_compiler.backend.ir_format import simple_high_ir_to_module

        ctx = make_ctx()
        ir = '''func.func @t() {
            pllu_high.activation "silu"
            return
        }'''
        mod = simple_high_ir_to_module(ctx, ir)
        func_op = mod.body.operations[0]
        for op in func_op.regions[0].blocks[0].operations:
            if str(op.name) == "pllu_high.activation":
                assert StringAttr(op.attributes["func_name"]).value == "silu"

    def test_layer_norm_mixed_types(self):
        """layer_norm 混合类型（i32 + f32）正确解析"""
        from pllu_compiler.backend.ir_format import simple_high_ir_to_module

        ctx = make_ctx()
        ir = '''func.func @t() {
            pllu_high.layer_norm 4096, 1e-5, 64, 0
            return
        }'''
        mod = simple_high_ir_to_module(ctx, ir)
        func_op = mod.body.operations[0]
        for op in func_op.regions[0].blocks[0].operations:
            if str(op.name) == "pllu_high.layer_norm":
                assert IntegerAttr(op.attributes["hidden_dim"]).value == 4096
                eps = FloatAttr(op.attributes["eps"]).value
                assert abs(eps - 1e-5) < 1e-10
                assert IntegerAttr(op.attributes["num_pllus"]).value == 64
                assert IntegerAttr(op.attributes["l2_temp_base"]).value == 0

    def test_ffn_mixed_args(self):
        """ffn 混合参数（i32 + str + i32）正确解析"""
        from pllu_compiler.backend.ir_format import simple_high_ir_to_module

        ctx = make_ctx()
        ir = '''func.func @t() {
            pllu_high.ffn 11008, "silu", 1
            return
        }'''
        mod = simple_high_ir_to_module(ctx, ir)
        func_op = mod.body.operations[0]
        for op in func_op.regions[0].blocks[0].operations:
            if str(op.name) == "pllu_high.ffn":
                assert IntegerAttr(op.attributes["ffn_dim"]).value == 11008
                assert StringAttr(op.attributes["activation"]).value == "silu"
                assert IntegerAttr(op.attributes["has_gate"]).value == 1

    def test_barrier_i32_attr(self):
        """barrier 单个 i32 属性"""
        from pllu_compiler.backend.ir_format import simple_high_ir_to_module

        ctx = make_ctx()
        ir = '''func.func @t() {
            pllu_high.barrier 15
            return
        }'''
        mod = simple_high_ir_to_module(ctx, ir)
        func_op = mod.body.operations[0]
        for op in func_op.regions[0].blocks[0].operations:
            if str(op.name) == "pllu_high.barrier":
                assert IntegerAttr(op.attributes["mask"]).value == 15

    def test_multi_ops_sequence(self):
        """多个 PlluHigh ops 按序解析"""
        from pllu_compiler.backend.ir_format import simple_high_ir_to_module

        ctx = make_ctx()
        ir = '''func.func @test() {
            pllu_high.gemm 1, 64, 64, 2
            pllu_high.activation "silu"
            pllu_high.barrier 0
            pllu_high.swap_buffer
            return
        }'''
        mod = simple_high_ir_to_module(ctx, ir)
        func_op = mod.body.operations[0]
        ops = [op for op in func_op.regions[0].blocks[0].operations
               if str(op.name).startswith("pllu_high.")]
        assert len(ops) == 4
        assert str(ops[0].name) == "pllu_high.gemm"
        assert str(ops[1].name) == "pllu_high.activation"
        assert str(ops[2].name) == "pllu_high.barrier"
        assert str(ops[3].name) == "pllu_high.swap_buffer"

    def test_attention_str_mode(self):
        """attention 含 str 类型 mode 参数"""
        from pllu_compiler.backend.ir_format import simple_high_ir_to_module

        ctx = make_ctx()
        ir = '''func.func @t() {
            pllu_high.attention 32, 8, 128, 2048, "decode"
            return
        }'''
        mod = simple_high_ir_to_module(ctx, ir)
        func_op = mod.body.operations[0]
        for op in func_op.regions[0].blocks[0].operations:
            if str(op.name) == "pllu_high.attention":
                assert IntegerAttr(op.attributes["num_heads"]).value == 32
                assert StringAttr(op.attributes["mode"]).value == "decode"

    def test_quantize_dual_str(self):
        """quantize 双字符串属性"""
        from pllu_compiler.backend.ir_format import simple_high_ir_to_module

        ctx = make_ctx()
        ir = '''func.func @t() {
            pllu_high.quantize "w4a4", "per_channel"
            return
        }'''
        mod = simple_high_ir_to_module(ctx, ir)
        func_op = mod.body.operations[0]
        for op in func_op.regions[0].blocks[0].operations:
            if str(op.name) == "pllu_high.quantize":
                assert StringAttr(op.attributes["quant_type"]).value == "w4a4"
                assert StringAttr(op.attributes["scale_type"]).value == "per_channel"

    def test_reduce_str_and_i32(self):
        """reduce 混合 str + i32 属性"""
        from pllu_compiler.backend.ir_format import simple_high_ir_to_module

        ctx = make_ctx()
        ir = '''func.func @t() {
            pllu_high.reduce "sum", 8
            return
        }'''
        mod = simple_high_ir_to_module(ctx, ir)
        func_op = mod.body.operations[0]
        for op in func_op.regions[0].blocks[0].operations:
            if str(op.name) == "pllu_high.reduce":
                assert StringAttr(op.attributes["op"]).value == "sum"
                assert IntegerAttr(op.attributes["length"]).value == 8


# ============================================================
# PlluHigh Module → 简单文本转换器测试
# ============================================================

class TestModuleToSimpleHighIr:
    """MLIR Module (PlluHigh ops) → 简单格式文本"""

    def test_gemm_roundtrip(self):
        """gemm 简单 IR → Module → 简单 IR 往返一致"""
        from pllu_compiler.backend.ir_format import (
            simple_high_ir_to_module, module_to_simple_high_ir,
        )

        ctx = make_ctx()
        ir = '''func.func @t() {
            pllu_high.gemm 1, 64, 64, 2
            return
        }'''
        mod = simple_high_ir_to_module(ctx, ir)
        result = module_to_simple_high_ir(mod)
        assert "pllu_high.gemm 1, 64, 64, 2" in result

    def test_rms_norm_roundtrip(self):
        """rms_norm 简单 IR → Module → 简单 IR 往返一致

        注：f32 精度损失：1e-05 → 9.99999974E-6（MLIR float32 表示）。
        检查 op 名和整数参数，不检查 f32 字面量。
        """
        from pllu_compiler.backend.ir_format import (
            simple_high_ir_to_module, module_to_simple_high_ir,
        )

        ctx = make_ctx()
        ir = '''func.func @t() {
            pllu_high.rms_norm 256, 1e-05, 64, 30720
            return
        }'''
        mod = simple_high_ir_to_module(ctx, ir)
        result = module_to_simple_high_ir(mod)
        assert "pllu_high.rms_norm" in result
        # i32 字段精确匹配
        assert "256" in result
        assert "64" in result
        assert "30720" in result
        # f32 字段存在（MLIR 表示为 9.99999974E-6）
        assert "E-6" in result or "e-6" in result or "1e-0" in result

    def test_bias_add_roundtrip(self):
        """bias_add 简单 IR → Module → 简单 IR 往返一致"""
        from pllu_compiler.backend.ir_format import (
            simple_high_ir_to_module, module_to_simple_high_ir,
        )

        ctx = make_ctx()
        ir = '''func.func @t() {
            pllu_high.bias_add 896, 64
            return
        }'''
        mod = simple_high_ir_to_module(ctx, ir)
        result = module_to_simple_high_ir(mod)
        assert "pllu_high.bias_add 896, 64" in result

    def test_multi_op_roundtrip(self):
        """多个 op (rms_norm + gemm + activation + halt) 往返一致"""
        from pllu_compiler.backend.ir_format import (
            simple_high_ir_to_module, module_to_simple_high_ir,
        )

        ctx = make_ctx()
        ir = '''func.func @test() {
            pllu_high.rms_norm 256, 1e-05, 64, 30720
            pllu_high.gemm 1, 64, 64, 2
            pllu_high.activation "silu"
            pllu_high.halt
            return
        }'''
        mod = simple_high_ir_to_module(ctx, ir)
        result = module_to_simple_high_ir(mod)
        assert "pllu_high.rms_norm" in result
        assert "pllu_high.gemm 1, 64, 64, 2" in result
        assert "pllu_high.activation" in result
        assert "silu" in result
        assert "pllu_high.halt" in result
