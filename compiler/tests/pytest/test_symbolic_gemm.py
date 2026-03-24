"""符号维度 GemmOp 端到端编译测试

验证 k_symbolic / m_symbolic GemmOp 通过完整 lowering pipeline：
- 生成 CMP_R + BRANCH_IF 动态循环
- 不生成 LOOP_START（静态循环）
- 不残留 PlluHigh ops
- 静态 GemmOp 不受影响
"""
from mlir.ir import Context, Location, InsertionPoint, Module
from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import GemmOp
from pllu.dialects.pllu_low import (
    CmpROp, BranchIfOp, MacStartOp, LoopStartOp, NopOp,
)


def _make_ctx():
    ctx = Context()
    register_pllu_dialects(ctx)
    ctx.allow_unregistered_dialects = True
    return ctx


def test_k_symbolic_full_pipeline():
    """k_symbolic GemmOp 通过完整 lowering pipeline"""
    from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
    with _make_ctx(), Location.unknown():
        mod = Module.create()
        with InsertionPoint(mod.body):
            GemmOp.build(m=1, k=512, n=64, precision=2, k_symbolic=2)
    result = run_lowering_pipeline(mod)
    names = [str(op.name) for op in result.body.operations]
    # 动态循环指令
    assert CmpROp.OPERATION_NAME in names
    assert BranchIfOp.OPERATION_NAME in names
    # 无静态循环
    assert LoopStartOp.OPERATION_NAME not in names
    # 有 MAC
    assert MacStartOp.OPERATION_NAME in names
    # 无残留 PlluHigh
    for name in names:
        assert not name.startswith("pllu_high."), f"残留: {name}"


def test_m_symbolic_full_pipeline():
    """m_symbolic GemmOp 通过完整 lowering pipeline"""
    from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
    with _make_ctx(), Location.unknown():
        mod = Module.create()
        with InsertionPoint(mod.body):
            GemmOp.build(m=512, k=64, n=1, precision=2, m_symbolic=2)
    result = run_lowering_pipeline(mod)
    names = [str(op.name) for op in result.body.operations]
    assert CmpROp.OPERATION_NAME in names
    assert BranchIfOp.OPERATION_NAME in names
    assert LoopStartOp.OPERATION_NAME not in names
    assert MacStartOp.OPERATION_NAME in names


def test_static_gemm_still_works():
    """普通 GemmOp (无 symbolic) 不受影响"""
    from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
    with _make_ctx(), Location.unknown():
        mod = Module.create()
        with InsertionPoint(mod.body):
            GemmOp.build(m=1, k=64, n=8, precision=2)
    result = run_lowering_pipeline(mod)
    names = [str(op.name) for op in result.body.operations]
    assert CmpROp.OPERATION_NAME not in names
    assert BranchIfOp.OPERATION_NAME not in names


def test_nop_marks_loop_top():
    """动态循环有 NOP 标记循环顶部"""
    from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
    with _make_ctx(), Location.unknown():
        mod = Module.create()
        with InsertionPoint(mod.body):
            GemmOp.build(m=1, k=512, n=64, precision=2, k_symbolic=2)
    result = run_lowering_pipeline(mod)
    names = [str(op.name) for op in result.body.operations]
    assert NopOp.OPERATION_NAME in names
    # NOP 应在 BRANCH_IF 之前
    nop_idx = names.index(NopOp.OPERATION_NAME)
    branch_idx = names.index(BranchIfOp.OPERATION_NAME)
    assert nop_idx < branch_idx
