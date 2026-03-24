"""linalg-on-tensors IR → PlluHigh Module 的模式匹配转换。

将 torch-mlir 产出的 linalg/arith/math IR 转换为 PlluHigh MLIR Module。
采用两阶段模式匹配：
  1. 收集所有 op 的特征（body 中的算子、是否有 reduction 等）
  2. 滑动窗口扫描：先尝试复合 pattern（RMSNorm、Softmax、SiLU、RoPE），
     再回退到单 op pattern（matmul、elementwise）

已实现 pattern:
  - 单 op: matmul/batch_matmul, elementwise(add/mul/sub/neg), activation(silu)
  - 复合: rms_norm (3-7 op), softmax (3-7 op), silu_2op (sigmoid+mul),
          rope (6-8 op: extract_slice → muls → sub/add → concat)
  - passthrough（不生成 PlluHigh op）:
      broadcast（identity body）, precision_cast（truncf/extf）,
      precompute（cos/sin/fpowi）

torch-mlir 实际输出与手工 IR 的主要差异:
  - linalg.batch_matmul 替代 linalg.matmul（3D tensor）
  - linalg.fill 用于初始化零值
  - linalg.transpose 用于权重转置
  - tensor.expand_shape / tensor.collapse_shape 用于多头注意力 reshape
  - RMSNorm 多一个 divf 步骤（mean = sum / hidden_dim）
  - Softmax 的 max reduce 内含 argmax 追踪（linalg.index, arith.select）
  - SiLU 拆分为 sigmoid(generic) + mul(generic) 两步
  - RoPE 使用 extract_slice + concat
  - broadcast（identity body linalg.generic）用于权重维度扩展
  - 精度转换: arith.truncf(f32→f16) / arith.extf(f16→f32) 混合精度中间步骤
  - 预计算: math.cos/sin（RoPE）、math.fpowi（RMSNorm x^2）
  - 一元 negf: RoPE 旋转中的符号翻转
"""

from mlir import ir
from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import (
    GemmOp, ElementwiseOp, ActivationOp, RmsNormOp, SoftmaxOp, RopeOp,
    DmaStoreResultOp, InputLoadOp,
)


class UnmatchedLinalgOpsError(Exception):
    """linalg IR 中存在无法匹配的 op"""
    pass


# 这些 op 是 linalg IR 的基础设施，不需要转换为 PlluHigh op
_PASSTHROUGH_OPS = frozenset([
    "func.func", "func.return", "module",
    # tensor 基础设施
    "tensor.empty", "tensor.expand_shape", "tensor.collapse_shape",
    "tensor.extract_slice", "tensor.concat",
    # arith 常量
    "arith.constant",
    # linalg 辅助
    "linalg.fill", "linalg.transpose",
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
    """匹配 linalg.matmul 或 linalg.batch_matmul，提取 M, K, N 维度。

    linalg.matmul 语义: C[M,N] = A[M,K] * B[K,N]
    linalg.batch_matmul 语义: C[B,M,N] = A[B,M,K] * B[B,K,N]

    torch-mlir 对 3D 输入使用 batch_matmul 而非 matmul。

    Args:
        op: MLIR Operation

    Returns:
        包含 m, k, n 的字典，或 None（不匹配时）
    """
    op_name = str(op.name)
    if op_name == "linalg.matmul":
        try:
            result_type = op.results[0].type
            dims = _parse_tensor_dims(str(result_type))
            if len(dims) != 2:
                return None
            m, n = dims
            inp_dims = _parse_tensor_dims(str(op.operands[0].type))
            k = inp_dims[1] if len(inp_dims) == 2 else 0
            return {"m": m, "k": k, "n": n, "batched": False}
        except (IndexError, ValueError):
            return None
    elif op_name == "linalg.batch_matmul":
        try:
            result_type = op.results[0].type
            dims = _parse_tensor_dims(str(result_type))
            if len(dims) != 3:
                return None
            # batch_matmul: [B, M, N], A=[B, M, K]
            b, m, n = dims
            inp_dims = _parse_tensor_dims(str(op.operands[0].type))
            k = inp_dims[2] if len(inp_dims) == 3 else 0
            return {"m": m, "k": k, "n": n, "batched": True, "batch_dim": b}
        except (IndexError, ValueError):
            return None
    return None


def _match_generic_elementwise(op) -> dict | None:
    """匹配 linalg.generic 逐元素操作（二元和一元）。

    匹配条件：linalg.generic body 中只有一个 arith op（不算 linalg.yield），
    且该 arith op 是已知的逐元素操作。

    支持的二元操作: addf(add), mulf(mul), subf(sub)
    支持的一元操作: negf(neg) — 用于 RoPE 中的符号翻转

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
            "arith.negf": "neg",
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


def _match_generic_sigmoid(op) -> bool:
    """匹配 sigmoid pattern: linalg.generic body 包含 negf, exp, addf, divf。

    torch-mlir SiLU 拆分: sigmoid(x) = 1/(1+exp(-x)) 单独在一个 generic 中,
    后续跟一个 mulf(sigmoid, x)。
    sigmoid body 没有 mulf，只有 negf, exp, addf, divf（加 arith.constant）。

    Args:
        op: MLIR Operation

    Returns:
        True 如果匹配 sigmoid pattern，否则 False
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
    expected = {"arith.negf", "math.exp", "arith.addf", "arith.divf"}
    return body_ops == expected


def _match_generic_broadcast(op) -> bool:
    """匹配 broadcast/identity pattern: linalg.generic body 只有 linalg.yield。

    torch-mlir 使用 linalg.generic 搭配不同的 indexing_maps 来广播张量维度，
    例如将 [64, 64] → [1, 64, 64]。body 中没有算术操作，只有直接 yield 输入。

    Args:
        op: MLIR Operation

    Returns:
        True 如果匹配 broadcast pattern，否则 False
    """
    if str(op.name) != "linalg.generic":
        return False
    if len(op.regions) == 0:
        return False
    body = op.regions[0].blocks[0]
    # 检查是否只有 linalg.yield（无其他 op）
    non_yield = [
        str(bop.name)
        for bop in body.operations
        if str(bop.name) != "linalg.yield"
    ]
    return len(non_yield) == 0


def _match_generic_divf(op) -> bool:
    """匹配只含 arith.divf 的 linalg.generic（不含 reduction）。

    torch-mlir RMSNorm 中的 mean = sum / hidden_dim 步骤，
    以及 Softmax 中的 score / sqrt(head_dim) 步骤。

    Args:
        op: MLIR Operation

    Returns:
        True 如果匹配 divf pattern，否则 False
    """
    if str(op.name) != "linalg.generic":
        return False
    if len(op.regions) == 0:
        return False
    body = op.regions[0].blocks[0]
    body_ops = [
        str(bop.name)
        for bop in body.operations
        if str(bop.name) != "linalg.yield"
    ]
    return len(body_ops) == 1 and body_ops[0] == "arith.divf"


def _match_generic_precision_cast(op) -> bool:
    """匹配精度转换 pattern: body 只含 arith.truncf 或 arith.extf。

    torch-mlir 在混合精度计算中插入 f32↔f16 转换。例如：
    - RMSNorm 内部用 f32 计算后 truncf 回 f16
    - matmul 输入需要 extf 从 f16 扩展到 f32
    - attention score softmax 后 truncf 回 f16

    PLLU 硬件原生 FP16，这些精度转换在 PlluHigh 层面无需显式表示，
    硬件 dequant 管线自动处理精度对齐。

    Args:
        op: MLIR Operation

    Returns:
        True 如果匹配精度转换 pattern，否则 False
    """
    if str(op.name) != "linalg.generic":
        return False
    if len(op.regions) == 0:
        return False
    body = op.regions[0].blocks[0]
    body_ops = [
        str(bop.name)
        for bop in body.operations
        if str(bop.name) != "linalg.yield"
    ]
    return len(body_ops) == 1 and body_ops[0] in ("arith.truncf", "arith.extf")


def _match_generic_precompute(op) -> bool:
    """匹配主机预计算 pattern: body 只含 math.cos、math.sin 或 math.fpowi。

    这些操作在 PLLU 芯片上不由硬件执行，而是在编译时或加载时预计算：
    - math.cos / math.sin: RoPE 位置编码的 cos/sin 值，
      由编译器预计算后存入 .pllu 文件，加载时 DMA 到 L2（见 hardware_spec 约束 15）
    - math.fpowi: RMSNorm 中的 x^2 步骤，被 RMSNorm 复合 pattern 语义吸收

    Args:
        op: MLIR Operation

    Returns:
        True 如果匹配预计算 pattern，否则 False
    """
    if str(op.name) != "linalg.generic":
        return False
    if len(op.regions) == 0:
        return False
    body = op.regions[0].blocks[0]
    body_ops = [
        str(bop.name)
        for bop in body.operations
        if str(bop.name) not in ("linalg.yield", "arith.constant")
    ]
    return len(body_ops) == 1 and body_ops[0] in ("math.cos", "math.sin", "math.fpowi")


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
    - arith.divf（除以 hidden_dim 求均值）
    """
    if feat["name"] != "linalg.generic":
        return False
    relevant_ops = {"arith.mulf", "arith.addf", "math.rsqrt", "arith.divf"}
    return bool(feat["body_ops"] & relevant_ops)


def _try_match_rms_norm(features: list[dict], start: int) -> int | None:
    """尝试从 start 位置匹配 RMSNorm 复合 pattern。

    RMSNorm(x) = x * rsqrt(mean(x^2) + eps) * gamma
    torch-mlir 产出的典型序列（6-7 op）：
      1. mulf（x*x 自乘）
      2. addf reduction（求和）
      3. divf（除以 hidden_dim 求均值）
      4. rsqrt（逆平方根）
      5. mulf（x * rsqrt_val）
      6. mulf（result * gamma）— 可选

    匹配策略：
    1. 窗口 3-7 个 op
    2. 必须有 math.rsqrt + arith.addf reduction
    3. 消费到 rsqrt 后的所有连续 mulf op（x乘法 + gamma乘法）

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

    window = min(remaining, 7)
    has_rsqrt = False
    has_self_mul = False
    has_reduction = False
    rsqrt_idx = -1

    for i in range(start, start + window):
        f = features[i]
        if "math.rsqrt" in f["body_ops"]:
            has_rsqrt = True
            rsqrt_idx = i
        if f["body_ops"] == {"arith.mulf"} and not f["has_reduction"]:
            has_self_mul = True
        if f["has_reduction"] and "arith.addf" in f["body_ops"]:
            has_reduction = True

        # 三个关键特征都找到 → 匹配成功
        if has_rsqrt and has_self_mul and has_reduction:
            # 消费 rsqrt 之后的连续 mulf op（x*rsqrt + gamma）
            end = rsqrt_idx + 1
            while end < len(features) and end < start + window:
                nf = features[end]
                if (nf["name"] == "linalg.generic"
                        and nf["body_ops"] == {"arith.mulf"}
                        and not nf["has_reduction"]):
                    end += 1
                else:
                    break
            return end - start

    # 放宽条件：rsqrt + reduction 即可（self_mul 可能被吸收到其他 op 中）
    if has_rsqrt and has_reduction:
        # 消费到 rsqrt 后的连续 mulf
        end = rsqrt_idx + 1
        while end < len(features) and end < start + window:
            nf = features[end]
            if (nf["name"] == "linalg.generic"
                    and nf["body_ops"] == {"arith.mulf"}
                    and not nf["has_reduction"]):
                end += 1
            else:
                break
        return end - start

    return None


def _try_match_softmax(features: list[dict], start: int) -> int | None:
    """尝试从 start 位置匹配 Softmax 复合 pattern。

    Softmax(x) = exp(x - max(x)) / sum(exp(x - max(x)))

    torch-mlir 产出的典型序列（5-7 op）：
    1. linalg.generic reduction + maximumf（可含 arith.select, arith.cmpf, linalg.index
       用于追踪 argmax — 这些在 body_ops 中会出现）
    2. linalg.generic subf（减去最大值）
    3. linalg.generic math.exp
    4. linalg.generic reduction + addf（求和）
    5. linalg.generic divf（归一化）

    也支持简化形式（手工 IR）：
    1. maximumf reduction
    2. subf + exp 融合
    3. addf reduction
    4. 可选 divf

    匹配策略：
    1. 窗口 3-7 个 op
    2. 必须有 maximumf_reduce + exp + addf_reduce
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

    window = min(remaining, 7)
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


def _try_match_silu_2op(features: list[dict], start: int) -> int | None:
    """尝试匹配 torch-mlir 风格的 SiLU 2-op pattern。

    torch-mlir 将 SiLU(x) = x * sigmoid(x) 拆分为两步：
    1. sigmoid: linalg.generic body = {negf, exp, addf, divf}（无 mulf）
    2. mulf: linalg.generic body = {mulf}（将 sigmoid 结果与原输入相乘）

    注意：这与单 op SiLU（body = {negf, exp, addf, divf, mulf}）互斥。

    Args:
        features: 全部 op 特征列表
        start: 起始索引

    Returns:
        消费的 op 数量（2），或 None（不匹配时）
    """
    if start + 1 >= len(features):
        return None

    f0 = features[start]
    f1 = features[start + 1]

    # 第一个 op: sigmoid body（negf + exp + addf + divf，无 mulf）
    sigmoid_ops = {"arith.negf", "math.exp", "arith.addf", "arith.divf"}
    if f0["name"] != "linalg.generic":
        return None
    # 排除 arith.constant，只看核心算术 op
    f0_core = f0["body_ops"] - {"arith.constant"}
    if f0_core != sigmoid_ops:
        return None

    # 第二个 op: mulf（sigmoid * x）
    if f1["name"] != "linalg.generic":
        return None
    if f1["body_ops"] != {"arith.mulf"} or f1["has_reduction"]:
        return None

    return 2


def _try_match_attention(features: list[dict], start: int,
                         model_config: dict) -> tuple[int, dict] | None:
    """匹配 attention 子图: batch_matmul → scale → softmax → batch_matmul。

    三重验证:
      1. Op 类型: linalg.batch_matmul (batched=True)
      2. 结构: bmm + 可选 scale(divf/mulf) + softmax_pattern + bmm
      3. 形状: batch_dim == num_heads, 内维 == head_dim

    Args:
        features: 全部 op 特征列表
        start: 起始索引
        model_config: 模型配置字典（必须非 None）

    Returns:
        (消费的 op 数量, 参数字典) 或 None
    """
    num_heads = model_config["num_heads"]
    head_dim = model_config["head_dim"]
    max_seq = model_config["max_seq_len"]
    num_kv_heads = model_config.get("num_kv_heads", num_heads)

    # Step 1: 第一个 batch_matmul（Q@K^T）
    bmm1 = _match_matmul(features[start]["op"])
    if bmm1 is None or not bmm1.get("batched"):
        return None
    if bmm1["batch_dim"] != num_heads:
        return None
    if bmm1["k"] != head_dim:
        return None

    # Step 2: 向前扫描找 scale + softmax + bmm2
    i = start + 1
    end = min(start + 15, len(features))

    # 可选 scale op（divf 或 mulf，非 reduction）
    if i < end:
        f = features[i]
        if f["name"] == "linalg.generic" and not f["has_reduction"]:
            if "arith.divf" in f["body_ops"] or "arith.mulf" in f["body_ops"]:
                i += 1

    # Step 3: softmax pattern
    if i >= end:
        return None
    softmax_len = _try_match_softmax(features, i)
    if softmax_len is None:
        return None
    i += softmax_len

    # Step 4: 第二个 batch_matmul（scores@V）
    if i >= len(features):
        return None
    bmm2 = _match_matmul(features[i]["op"])
    if bmm2 is None or not bmm2.get("batched"):
        return None
    if bmm2["batch_dim"] != num_heads:
        return None
    if bmm2["n"] != head_dim:
        return None
    i += 1

    consumed = i - start
    return (consumed, {
        "head_dim": head_dim,
        "max_seq_len": max_seq,
        "num_kv_heads": num_kv_heads,
    })


def _try_match_rope(features: list[dict], start: int) -> tuple[int, dict] | None:
    """尝试匹配 RoPE pattern。

    torch-mlir 产出的 RoPE pattern：
    - extract_slice × 2 (在 _PASSTHROUGH_OPS 中，已被过滤)
    - mulf(x1, cos), mulf(x2, sin), subf(a-b) → out1
    - mulf(x2, cos), mulf(x1, sin), addf(a+b) → out2
    - concat (在 _PASSTHROUGH_OPS 中，已被过滤)

    feature 中可见的 pattern: 4个 mulf + 1个 subf + 1个 addf
    （按 torch-mlir 顺序: mulf, mulf, subf, mulf, mulf, addf）

    匹配策略（宽松的特征检测）：
    在窗口 4-8 个 op 内，必须同时满足：
    - 至少 4 个 mulf 且均为非 reduction
    - 恰好 1 个 subf
    - 恰好 1 个 addf 且为非 reduction

    Args:
        features: 全部 op 特征列表
        start: 起始索引

    Returns:
        (消费的 op 数量, 参数字典) 或 None
    """
    remaining = len(features) - start
    if remaining < 6:
        return None

    # RoPE 起始必须是 mulf
    if features[start]["name"] != "linalg.generic":
        return None
    if features[start]["body_ops"] != {"arith.mulf"}:
        return None

    window = min(remaining, 8)
    mulf_count = 0
    subf_count = 0
    addf_count = 0
    end = start

    for i in range(start, start + window):
        f = features[i]
        if f["name"] != "linalg.generic":
            break  # 非 generic op 中断序列
        if f["has_reduction"]:
            break  # reduction 中断序列

        if f["body_ops"] == {"arith.mulf"}:
            mulf_count += 1
        elif f["body_ops"] == {"arith.subf"}:
            subf_count += 1
        elif f["body_ops"] == {"arith.addf"}:
            addf_count += 1
        else:
            break  # 其他 body 类型中断序列
        end = i + 1

        # 检查是否满足 RoPE pattern
        if mulf_count >= 4 and subf_count == 1 and addf_count == 1:
            # 推断 head_dim: 从第一个 mulf 的输出形状
            head_dim = 0
            try:
                result_type = str(features[start]["op"].results[0].type)
                dims = _parse_tensor_dims(result_type)
                if dims:
                    head_dim = dims[-1] * 2  # RoPE 处理半维度
            except (IndexError, ValueError):
                head_dim = 64
            rope_dim = head_dim  # 默认 full RoPE
            return (end - start, {"head_dim": head_dim, "rope_dim": rope_dim})

    return None


# ============================================================
# 主转换函数
# ============================================================

def linalg_to_pllu_high(linalg_module: ir.Module,
                         model_config: dict | None = None) -> ir.Module:
    """将 linalg-on-tensors MLIR Module 转换为 PlluHigh MLIR Module。

    转换流程:
      1. 找到 func.func op
      2. 收集所有 op 的特征
      3. 滑动窗口扫描：复合 pattern 优先，回退到单 op pattern
      4. 未知 op → 收集并抛出 UnmatchedLinalgOpsError
      5. 构建 PlluHigh Module

    Args:
        linalg_module: 包含 linalg/arith/math ops 的 MLIR Module
        model_config: 模型配置字典，用于 attention 图模式匹配。
                      包含 num_heads, num_kv_heads, head_dim, max_seq_len 等。
                      None 时跳过 attention composite 匹配。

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

        # 1. 复合 pattern 优先（attention、RMSNorm、Softmax、SiLU 2-op、RoPE）

        # attention（最先匹配：包含 bmm+scale+softmax+bmm，
        # 必须在独立 softmax 之前，否则 softmax 窗口扫描会吞掉 bmm+scale）
        if model_config is not None:
            attn_result = _try_match_attention(features, i, model_config)
            if attn_result is not None:
                attn_len, attn_params = attn_result
                matched_ops.append(("attention", attn_params))
                i += attn_len
                continue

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

        rope_result = _try_match_rope(features, i)
        if rope_result is not None:
            rope_len, rope_params = rope_result
            matched_ops.append(("rope", rope_params))
            i += rope_len
            continue

        silu_len = _try_match_silu_2op(features, i)
        if silu_len is not None:
            matched_ops.append(("activation_silu", {}))
            i += silu_len
            continue

        # 2. 单 op pattern
        matmul = _match_matmul(f["op"])
        if matmul is not None:
            matched_ops.append(("gemm", matmul))
            i += 1
            continue

        # SiLU 单 op（5 op body: negf+exp+addf+divf+mulf）
        if _match_generic_silu(f["op"]):
            matched_ops.append(("activation_silu", {}))
            i += 1
            continue

        ew = _match_generic_elementwise(f["op"])
        if ew is not None:
            matched_ops.append(("elementwise", ew))
            i += 1
            continue

        # broadcast/identity generic（torch-mlir 权重维度扩展等）
        if _match_generic_broadcast(f["op"]):
            i += 1  # 跳过，不生成 PlluHigh op
            continue

        # 精度转换（truncf f32→f16, extf f16→f32）— PLLU 原生 FP16，跳过
        if _match_generic_precision_cast(f["op"]):
            i += 1  # 跳过，不生成 PlluHigh op
            continue

        # 主机预计算（cos/sin/fpowi）— 编译时预计算或被复合 op 语义吸收
        if _match_generic_precompute(f["op"]):
            i += 1  # 跳过，不生成 PlluHigh op
            continue

        # divf generic（可能在 softmax score 缩放或 attention 中出现）
        if _match_generic_divf(f["op"]):
            matched_ops.append(("elementwise", {"op": "div"}))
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
                        elif op_type == "rope":
                            RopeOp.build(
                                head_dim=params["head_dim"],
                                rope_dim=params["rope_dim"],
                            )
                        elif op_type == "attention":
                            hd = params["head_dim"]
                            ms = params["max_seq_len"]
                            nkv = params["num_kv_heads"]
                            kv_dim = nkv * hd
                            # KV cache store (L1→L2, 地址由 lowering 从参数表 + R10 计算)
                            DmaStoreResultOp.build(
                                src_addr=0, dst_offset=0,
                                size=kv_dim * 2, base_sel=1, kv_store=1)  # K → L2
                            DmaStoreResultOp.build(
                                src_addr=0, dst_offset=0,
                                size=kv_dim * 2, base_sel=1, kv_store=2)  # V → L2
                            # K_cache load + Q@K^T（动态 M, L2→L1 via KV base）
                            InputLoadOp.build(l2_offset=0, size=8 * hd * 2, kv_read=1)
                            GemmOp.build(m=ms, k=hd, n=1, precision=2,
                                         m_symbolic=2, dma_direction=2, dma_base_sel=1)
                            # Softmax（动态长度）
                            SoftmaxOp.build(length_symbolic=2)
                            # V_cache load + scores@V（动态 K, L2→L1 via KV base）
                            InputLoadOp.build(l2_offset=0, size=8 * hd * 2, kv_read=2)
                            GemmOp.build(m=1, k=ms, n=hd, precision=2,
                                         k_symbolic=2, dma_direction=2, dma_base_sel=1)
                    ir.Operation.create("pllu_high.halt")
                    ir.Operation.create("func.return")

    return pllu_module
