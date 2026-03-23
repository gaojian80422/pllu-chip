"""linalg-on-tensors IR → PlluHigh Module 的模式匹配转换。

将 torch-mlir 产出的 linalg/arith/math IR 转换为 PlluHigh MLIR Module。
采用两阶段模式匹配：
  1. 收集所有 op 的特征（body 中的算子、是否有 reduction 等）
  2. 滑动窗口扫描：先尝试复合 pattern（RMSNorm、Softmax），
     再回退到单 op pattern（matmul、silu、elementwise）

已实现 pattern:
  - 单 op: matmul, elementwise(add/mul/sub), activation(silu)
  - 复合: rms_norm (3-5 op), softmax (3-6 op)
"""

from mlir import ir
from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import (
    GemmOp, ElementwiseOp, ActivationOp, RmsNormOp, SoftmaxOp,
)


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


# ============================================================
# 单 op 匹配器
# ============================================================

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


def _match_generic_elementwise(op) -> dict | None:
    """匹配 linalg.generic 逐元素操作。

    匹配条件：linalg.generic body 中只有一个 arith op（不算 linalg.yield），
    且该 arith op 是 addf/mulf/subf 之一。

    Args:
        op: MLIR Operation

    Returns:
        包含 op 名称映射的字典（如 {"op": "add"}），或 None（不匹配时）
    """
    if str(op.name) != "linalg.generic":
        return None
    if len(op.regions) == 0:
        return None
    body = op.regions[0].blocks[0]
    arith_ops = [
        str(bop.name)
        for bop in body.operations
        if str(bop.name) != "linalg.yield"
    ]
    if len(arith_ops) == 1:
        mapping = {
            "arith.addf": "add",
            "arith.mulf": "mul",
            "arith.subf": "sub",
        }
        if arith_ops[0] in mapping:
            return {"op": mapping[arith_ops[0]]}
    return None


def _match_generic_silu(op) -> bool:
    """匹配 SiLU 激活 pattern: linalg.generic body 包含 sigmoid 分解。

    SiLU(x) = x * sigmoid(x) = x * (1 / (1 + exp(-x)))
    分解为 5 个 arith/math op: negf, exp, addf, divf, mulf。
    允许 body 中额外包含 arith.constant（如常数 1.0）。

    Args:
        op: MLIR Operation

    Returns:
        True 如果匹配 SiLU pattern，否则 False
    """
    if str(op.name) != "linalg.generic":
        return False
    if len(op.regions) == 0:
        return False
    body = op.regions[0].blocks[0]
    body_ops = {
        str(bop.name)
        for bop in body.operations
        if str(bop.name) not in ("linalg.yield", "arith.constant")
    }
    expected = {"arith.negf", "math.exp", "arith.addf", "arith.divf", "arith.mulf"}
    return body_ops == expected


# ============================================================
# 特征收集与复合 pattern 匹配
# ============================================================

def _collect_op_features(block) -> list[dict]:
    """收集 block 中每个需处理 op 的特征，用于序列匹配。

    对每个非 passthrough op，提取：
    - op: 原始 MLIR Operation 对象
    - name: op 的名称字符串
    - body_ops: linalg.generic body 内的算子名称集合（排除 linalg.yield）
    - has_reduction: iterator_types 中是否包含 "reduction"

    Args:
        block: MLIR Block（func.func 的函数体）

    Returns:
        特征字典列表
    """
    features = []
    for op in block.operations:
        op_name = str(op.name)
        if op_name in _PASSTHROUGH_OPS:
            continue
        feat = {
            "op": op,
            "name": op_name,
            "body_ops": set(),
            "has_reduction": False,
        }
        if op_name == "linalg.generic" and len(op.regions) > 0:
            body = op.regions[0].blocks[0]
            for bop in body.operations:
                bname = str(bop.name)
                if bname != "linalg.yield":
                    feat["body_ops"].add(bname)
            try:
                iter_attr = op.attributes["iterator_types"]
                if "reduction" in str(iter_attr):
                    feat["has_reduction"] = True
            except KeyError:
                pass
        features.append(feat)
    return features


def _infer_hidden_dim(op) -> int:
    """从 op 的输入 tensor 形状推断 hidden_dim。

    取第一个 operand 的最后一个维度作为 hidden_dim。
    若无法推断则返回默认值 256。

    Args:
        op: MLIR Operation

    Returns:
        hidden_dim 整数值
    """
    try:
        inp_type = str(op.operands[0].type)
        dims = _parse_tensor_dims(inp_type)
        return dims[-1] if dims else 256
    except (IndexError, ValueError):
        return 256


def _is_rmsnorm_relevant(feat: dict) -> bool:
    """判断一个 op 特征是否可能属于 RMSNorm 序列。

    RMSNorm 相关的 op 必须是 linalg.generic，且 body 中包含以下之一：
    - arith.mulf（自乘 x*x 或 gamma 乘法）
    - arith.addf + reduction（求和）
    - math.rsqrt（逆平方根）
    - arith.addf（加 eps）
    - arith.divf（可能出现在某些分解中）
    """
    if feat["name"] != "linalg.generic":
        return False
    relevant_ops = {"arith.mulf", "arith.addf", "math.rsqrt", "arith.divf"}
    return bool(feat["body_ops"] & relevant_ops)


def _try_match_rms_norm(features: list[dict], start: int) -> int | None:
    """尝试从 start 位置匹配 RMSNorm 复合 pattern。

    RMSNorm(x) = x * rsqrt(mean(x^2) + eps)
    关键特征：窗口内同时存在 math.rsqrt 和 arith.addf reduction。
    可选存在 arith.mulf 自乘（x*x）。

    前提条件：起始 op 必须是 RMSNorm 相关的 linalg.generic。

    匹配策略：
    1. 窗口 3-5 个 op
    2. 必须有 math.rsqrt + arith.addf reduction
    3. 有 self_mul 时返回到 rsqrt 所在位置
    4. 无 self_mul 时也可匹配（可能被融合）

    Args:
        features: 全部 op 特征列表
        start: 起始索引

    Returns:
        消费的 op 数量，或 None（不匹配时）
    """
    remaining = len(features) - start
    if remaining < 3:
        return None

    # 起始 op 必须与 RMSNorm 相关
    if not _is_rmsnorm_relevant(features[start]):
        return None

    window = min(remaining, 5)
    has_rsqrt = False
    has_self_mul = False
    has_reduction = False

    for i in range(start, start + window):
        f = features[i]
        if "math.rsqrt" in f["body_ops"]:
            has_rsqrt = True
        if f["body_ops"] == {"arith.mulf"} and not f["has_reduction"]:
            has_self_mul = True
        if f["has_reduction"] and "arith.addf" in f["body_ops"]:
            has_reduction = True

        # 三个关键特征都找到 → 匹配成功
        if has_rsqrt and has_self_mul and has_reduction:
            return i - start + 1

    # 放宽条件：rsqrt + reduction 即可（self_mul 可能被吸收到其他 op 中）
    if has_rsqrt and has_reduction:
        for i in range(start, start + window):
            if "math.rsqrt" in features[i]["body_ops"]:
                return i - start + 1

    return None


def _try_match_softmax(features: list[dict], start: int) -> int | None:
    """尝试从 start 位置匹配 Softmax 复合 pattern。

    Softmax(x) = exp(x - max(x)) / sum(exp(x - max(x)))
    关键特征序列：
    1. arith.maximumf reduction（求最大值）
    2. math.exp（指数运算，可能与 subf 融合在同一个 generic body 中）
    3. arith.addf reduction（求和）
    4. 可选 arith.divf（归一化）

    匹配策略：
    1. 窗口 3-6 个 op
    2. 必须三个核心特征都存在
    3. 若紧跟 divf op，一并消费

    Args:
        features: 全部 op 特征列表
        start: 起始索引

    Returns:
        消费的 op 数量，或 None（不匹配时）
    """
    remaining = len(features) - start
    if remaining < 3:
        return None

    window = min(remaining, 6)
    has_max_reduce = False
    has_exp = False
    has_sum_reduce = False
    end = start

    for i in range(start, start + window):
        f = features[i]
        if f["has_reduction"] and "arith.maximumf" in f["body_ops"]:
            has_max_reduce = True
        if "math.exp" in f["body_ops"]:
            has_exp = True
        if f["has_reduction"] and "arith.addf" in f["body_ops"]:
            has_sum_reduce = True
        end = i + 1

        # 三个核心特征都找到 → 匹配成功
        if has_max_reduce and has_exp and has_sum_reduce:
            # 检查是否紧跟 divf op，如果是则一并消费（softmax 的归一化步骤）
            matched = end - start
            next_idx = start + matched
            if next_idx < len(features):
                next_f = features[next_idx]
                if (next_f["name"] == "linalg.generic"
                        and "arith.divf" in next_f["body_ops"]
                        and not next_f["has_reduction"]):
                    matched += 1
            return matched

    return None


# ============================================================
# 主转换函数
# ============================================================

def linalg_to_pllu_high(linalg_module: ir.Module) -> ir.Module:
    """将 linalg-on-tensors MLIR Module 转换为 PlluHigh MLIR Module。

    转换流程:
      1. 找到 func.func op
      2. 收集所有 op 的特征
      3. 滑动窗口扫描：复合 pattern 优先，回退到单 op pattern
      4. 未知 op → 收集并抛出 UnmatchedLinalgOpsError
      5. 构建 PlluHigh Module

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

    # --- 第二步：收集特征 + 滑动窗口匹配 ---
    block = func_op.regions[0].blocks[0]
    features = _collect_op_features(block)
    matched_ops = []
    unmatched_ops = []

    i = 0
    while i < len(features):
        f = features[i]

        # 1. 复合 pattern 优先（RMSNorm、Softmax）
        rms_len = _try_match_rms_norm(features, i)
        if rms_len is not None:
            hidden_dim = _infer_hidden_dim(features[i]["op"])
            matched_ops.append(("rms_norm", {"hidden_dim": hidden_dim}))
            i += rms_len
            continue

        softmax_len = _try_match_softmax(features, i)
        if softmax_len is not None:
            matched_ops.append(("softmax", {}))
            i += softmax_len
            continue

        # 2. 单 op pattern
        matmul = _match_matmul(f["op"])
        if matmul is not None:
            matched_ops.append(("gemm", matmul))
            i += 1
            continue

        # SiLU 需在 elementwise 之前检查（SiLU body 也是 linalg.generic）
        if _match_generic_silu(f["op"]):
            matched_ops.append(("activation_silu", {}))
            i += 1
            continue

        ew = _match_generic_elementwise(f["op"])
        if ew is not None:
            matched_ops.append(("elementwise", ew))
            i += 1
            continue

        # 未匹配的 op
        unmatched_ops.append(f["name"])
        i += 1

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
                        elif op_type == "elementwise":
                            ElementwiseOp.build(params["op"])
                        elif op_type == "activation_silu":
                            ActivationOp.build("silu")
                        elif op_type == "rms_norm":
                            RmsNormOp.build(
                                hidden_dim=params["hidden_dim"],
                                eps=1e-5,
                                num_pllus=64,
                                l2_temp_base=0x78000,
                            )
                        elif op_type == "softmax":
                            SoftmaxOp.build()
                    ir.Operation.create("pllu_high.halt")
                    ir.Operation.create("func.return")

    return pllu_module
