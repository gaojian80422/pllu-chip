"""input_refresh_insertion_pass 回归测试。"""

from mlir.ir import Context, InsertionPoint, IntegerAttr, IntegerType, Location, Module

from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import ActivationOp, BarrierHighOp, ElementwiseOp, GemmOp
from pllu_compiler.passes.input_refresh_insertion import input_refresh_insertion_pass


def _make_ctx():
    ctx = Context()
    register_pllu_dialects(ctx)
    ctx.allow_unregistered_dialects = True
    return ctx


def _i32_attr(value: int):
    return IntegerAttr.get(IntegerType.get_signless(32), int(value))


def _ops(module: Module):
    return list(module.body.operations)


class TestActivationRefreshInsertion:
    def test_activation_output_result_inserts_refresh(self):
        """语义结果写回 output 的高维激活后应插 refresh barrier。"""
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                op = ActivationOp.build("gelu")
                op.attributes["vector_dim"] = _i32_attr(1536)
                op.attributes["num_pllus"] = _i32_attr(64)
                GemmOp.build(m=1, k=1536, n=576, precision=2)
            result = input_refresh_insertion_pass(mod)

        ops = _ops(result)
        assert len(ops) == 3
        assert ActivationOp.isa(ops[0])
        assert BarrierHighOp.isa(ops[1])
        assert BarrierHighOp.mask(ops[1]) == 1536
        assert GemmOp.isa(ops[2])

    def test_activation_result_in_scratch_skips_refresh(self):
        """SwiGLU/GEGLU 的 scratch 结果不应污染后续 full-input refresh。"""
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                act = ActivationOp.build("silu")
                act.attributes["vector_dim"] = _i32_attr(1536)
                act.attributes["num_pllus"] = _i32_attr(64)
                act.attributes["result_in_scratch"] = _i32_attr(1)
                GemmOp.build(m=1, k=1536, n=576, precision=2)
            result = input_refresh_insertion_pass(mod)

        ops = _ops(result)
        assert len(ops) == 2
        assert ActivationOp.isa(ops[0])
        assert GemmOp.isa(ops[1])

    def test_elementwise_mul_still_inserts_refresh(self):
        """高维 mul 的语义结果在 output 区，仍应插 refresh barrier。"""
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                op = ElementwiseOp.build("mul")
                op.attributes["vector_dim"] = _i32_attr(1536)
                op.attributes["num_pllus"] = _i32_attr(64)
                GemmOp.build(m=1, k=1536, n=576, precision=2)
            result = input_refresh_insertion_pass(mod)

        ops = _ops(result)
        assert len(ops) == 3
        assert ElementwiseOp.isa(ops[0])
        assert BarrierHighOp.isa(ops[1])
        assert BarrierHighOp.mask(ops[1]) == 1536
        assert GemmOp.isa(ops[2])
