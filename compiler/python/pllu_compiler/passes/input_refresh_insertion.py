"""Pass: 在需要 full-input refresh 的位置插入 barrier marker。

功能优先阶段，先用 barrier imm 作为 runtime collective marker：

- `RmsNormOp(hidden_dim)` 后插入 `BarrierHighOp(mask=hidden_dim)`
- 高维 `ElementwiseOp(add/mul)` 后插入 `BarrierHighOp(mask=vector_dim)`

运行时 `Tile.run()` 在 barrier release 时识别这些 marker，
把各 PLLU 当前本地 shard 精确 gather 到 L2 input_base，
供后续 `InputLoadOp` 读取完整输入副本。
"""

from mlir.ir import Module, InsertionPoint, IntegerAttr, Location

from pllu.dialects.pllu_high import (
    RmsNormOp,
    LayerNormOp,
    ActivationOp,
    ElementwiseOp,
    BarrierHighOp,
    GemmOp,
)


def _walk_ops(module: Module):
    """遍历 module 中的 ops，处理 func.FuncOp 包装。"""
    for op in module.body.operations:
        op_kind = str(op.operation.name) if hasattr(op, "operation") else str(op.name)
        if op_kind == "func.func" and len(op.regions) > 0:
            yield from op.regions[0].blocks[0].operations
        else:
            yield op


def _refresh_dim_for_op(op) -> int:
    """返回需要刷新的 full vector 维度；0 表示无需插入 marker。"""
    if RmsNormOp.isa(op):
        return RmsNormOp.hidden_dim(op)
    if LayerNormOp.isa(op):
        return LayerNormOp.hidden_dim(op)

    if ActivationOp.isa(op):
        if "vector_dim" not in op.attributes:
            return 0
        if (
            "result_in_scratch" in op.attributes
            and IntegerAttr(op.attributes["result_in_scratch"]).value > 0
        ):
            # SwiGLU/GEGLU 的激活结果保存在 scratch，output 区只暂存 gate(x)。
            # 若此时插 refresh，会把错误语义的数据 gather 到 L2，污染后续
            # 仍需消费原 full-input 的 gemm（例如 up_proj）。
            return 0
        vector_dim = IntegerAttr(op.attributes["vector_dim"]).value
        if vector_dim >= 128:
            return vector_dim

    if ElementwiseOp.isa(op):
        op_name = ElementwiseOp.op_name(op)
        if op_name not in {"add", "mul"}:
            return 0
        if "vector_dim" not in op.attributes:
            return 0
        vector_dim = IntegerAttr(op.attributes["vector_dim"]).value
        # 仅对真正需要 full replica 的高维 hidden/ffn 张量插 marker，
        # 避免把 RoPE/head 内部的 32/64 维局部算子误当成 refresh 点。
        if vector_dim >= 128:
            return vector_dim
    return 0


def _refresh_dim_for_gemm_boundary(op, next_op) -> int:
    """识别 gemm 输出需要刷新成下一批 full-input 的边界。

    当前先覆盖 attention output -> o_proj 这类模式：
    - 当前 op 是 Gemm
    - 紧随其后的也是 Gemm
    - 下一个 Gemm 需要的 full K 明显大于当前 Gemm 的显式 N
    """
    if not GemmOp.isa(op) or next_op is None or not GemmOp.isa(next_op):
        return 0
    current_n = GemmOp.n(op)
    next_k = GemmOp.k(next_op)
    if next_k >= 128 and next_k > current_n:
        return next_k
    return 0


def input_refresh_insertion_pass(module: Module) -> Module:
    """在 high IR 中插入 full-input refresh barrier marker。"""
    ops = list(_walk_ops(module))
    targets = []
    for i, op in enumerate(ops):
        refresh_dim = _refresh_dim_for_op(op)
        if refresh_dim > 0:
            targets.append((op, refresh_dim))
            continue
        next_op = ops[i + 1] if i + 1 < len(ops) else None
        refresh_dim = _refresh_dim_for_gemm_boundary(op, next_op)
        if refresh_dim > 0:
            targets.append((op, refresh_dim))

    with module.context, Location.unknown():
        for op, refresh_dim in targets:
            parent = op.parent
            if hasattr(parent, "operations"):
                block = parent
            elif hasattr(parent, "regions") and len(parent.regions) > 0:
                block = parent.regions[0].blocks[0]
            else:
                block = module.body
            block_ops = list(block.operations)
            pos = block_ops.index(op)
            if pos + 1 < len(block_ops):
                ip = InsertionPoint(block_ops[pos + 1])
            else:
                ip = InsertionPoint.at_block_terminator(block)
            with ip:
                BarrierHighOp.build(mask=refresh_dim)

    return module
