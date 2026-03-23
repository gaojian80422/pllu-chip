"""IR 格式转换器测试

覆盖：simple_ir_to_module + module_to_simple_ir 往返一致性
"""
from mlir.ir import Context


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
