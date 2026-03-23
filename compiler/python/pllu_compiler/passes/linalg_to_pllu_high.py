"""linalg-on-tensors IR → PlluHigh Module 的模式匹配转换。

将 torch-mlir 产出的 linalg/arith/math IR 转换为 PlluHigh MLIR Module。
采用模式匹配方式：逐 op 扫描，匹配已知 pattern 则生成对应 PlluHigh op，
未知 op 收集后统一抛出 UnmatchedLinalgOpsError。

Phase 1 仅实现 matmul pattern，后续 Task 逐步添加 elementwise/norm/softmax/rope。
"""

from mlir import ir
from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import GemmOp


class UnmatchedLinalgOpsError(Exception):
    """linalg IR 中存在无法匹配的 op"""
    pass


# 这些 op 是 linalg IR 的基础设施，不需要转换为 PlluHigh op
_PASSTHROUGH_OPS = frozenset([
    "func.func", "func.return", "module",
    "tensor.empty", "arith.constant",
])


def _parse_tensor_dims(type_str: str) -> list[int]:
    """从 'tensor<1x64xf16>' 解析维度 [1, 64]。

    Args:
        type_str: MLIR tensor 类型字符串

    Returns:
        维度列表，例如 [1, 64]
    """
    inner = type_str.replace("tensor<", "").rstrip(">")
    parts = inner.split("x")
    dims = []
    for p in parts:
        try:
            dims.append(int(p))
        except ValueError:
            pass  # dtype 如 "f16" 会被跳过
    return dims


def _match_matmul(op) -> dict | None:
    """匹配 linalg.matmul，提取 M, K, N 维度。

    linalg.matmul 语义: C[M,N] = A[M,K] * B[K,N]
    - operands[0]: A tensor，形状 [M, K]
    - operands[1]: B tensor，形状 [K, N]
    - results[0]: C tensor，形状 [M, N]

    Args:
        op: MLIR Operation

    Returns:
        包含 m, k, n 的字典，或 None（不匹配时）
    """
    op_name = str(op.name)
    if op_name != "linalg.matmul":
        return None
    try:
        result_type = op.results[0].type
        dims = _parse_tensor_dims(str(result_type))
        if len(dims) != 2:
            return None
        m, n = dims
        inp_dims = _parse_tensor_dims(str(op.operands[0].type))
        k = inp_dims[1] if len(inp_dims) == 2 else 0
        return {"m": m, "k": k, "n": n}
    except (IndexError, ValueError):
        return None


def linalg_to_pllu_high(linalg_module: ir.Module) -> ir.Module:
    """将 linalg-on-tensors MLIR Module 转换为 PlluHigh MLIR Module。

    转换流程:
      1. 找到 func.func op
      2. 遍历函数体中的所有 op
      3. 已知 pattern → 生成对应 PlluHigh op
      4. 未知 op → 收集并抛出 UnmatchedLinalgOpsError

    Args:
        linalg_module: 包含 linalg/arith/math ops 的 MLIR Module

    Returns:
        新的 MLIR Module，包含 PlluHigh ops

    Raises:
        ValueError: Module 中未找到 func.func
        UnmatchedLinalgOpsError: 存在无法识别的 linalg op
    """
    # --- 第一步：找到 func.func ---
    func_op = None
    for op in linalg_module.body.operations:
        # FuncOp 的 op.name 返回函数名，需用 op.operation.name 获取 op 类型
        if op.operation.name == "func.func":
            func_op = op
            break

    if func_op is None:
        raise ValueError("linalg Module 中未找到 func.func")

    # --- 第二步：遍历 ops，模式匹配 ---
    block = func_op.regions[0].blocks[0]
    matched_ops = []
    unmatched_ops = []

    for op in block.operations:
        op_name = str(op.name)
        if op_name in _PASSTHROUGH_OPS:
            continue

        matmul = _match_matmul(op)
        if matmul is not None:
            matched_ops.append(("gemm", matmul))
            continue

        # 未匹配的 op
        unmatched_ops.append(op_name)

    if unmatched_ops:
        raise UnmatchedLinalgOpsError(
            f"以下 linalg ops 无法匹配为 PlluHigh: {unmatched_ops}"
        )

    # --- 第三步：构建 PlluHigh Module ---
    with ir.Context() as ctx:
        ctx.allow_unregistered_dialects = True
        register_pllu_dialects(ctx)
        loc = ir.Location.unknown(ctx)

        with loc:
            pllu_module = ir.Module.create(loc)
            with ir.InsertionPoint(pllu_module.body):
                func_type = ir.FunctionType.get([], [])
                func = ir.Operation.create(
                    "func.func",
                    attributes={
                        "sym_name": ir.StringAttr.get("transformer_decode"),
                        "function_type": ir.TypeAttr.get(func_type),
                    },
                    regions=1,
                )
                block = func.regions[0].blocks.append()
                with ir.InsertionPoint(block):
                    for op_type, params in matched_ops:
                        if op_type == "gemm":
                            GemmOp.build(
                                m=params["m"], k=params["k"],
                                n=params["n"], precision=2,
                            )
                    ir.Operation.create("pllu_high.halt")
                    ir.Operation.create("func.return")

    return pllu_module
