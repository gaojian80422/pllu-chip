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
    GemmOp, ElementwiseOp, BiasAddOp, ActivationOp, RmsNormOp, LayerNormOp,
    SoftmaxOp, RopeOp,
    DmaStoreResultOp, InputLoadOp, BarrierHighOp, SwapBufferHighOp,
)
from pllu_compiler.core.attention_layout import (
    ATTN_Q_HEAD_REMAP_MARKER,
    ATTN_K_HEAD_REMAP_MARKER,
    ATTN_V_HEAD_REMAP_MARKER,
    ATTN_OUTPUT_CONCAT_MARKER,
    head_bytes,
    k_head_buf_offset,
    q_head_buf_offset,
    v_head_buf_offset,
)
from pllu_compiler.core.l1_layout import L1Layout
from pllu_compiler.core.l2_layout import L2Layout
from pllu_compiler.core.parallel_residual_layout import (
    PARALLEL_REFRESH_SLOT1_MARKER,
    PARALLEL_REFRESH_SLOT2_MARKER,
    parallel_refresh_slot_offset,
)

_HIGH_LAYOUT = L1Layout()


def _i32_attr(value: int):
    return ir.IntegerAttr.get(ir.IntegerType.get_signless(32), int(value))


def _emit_elementwise_add(vector_dim: int, num_pllus: int,
                          src2_future_half: bool = False):
    op = ElementwiseOp.build("add")
    op.attributes["vector_dim"] = _i32_attr(vector_dim)
    op.attributes["num_pllus"] = _i32_attr(num_pllus)
    if src2_future_half:
        op.attributes["src2_future_half"] = _i32_attr(1)
    return op


def _kv_writer_ids(num_heads: int, num_kv_heads: int) -> list[int]:
    """返回每个 KV 组的代表 writer PLLU id 列表。"""
    nh = max(int(num_heads), 1)
    nkv = max(int(num_kv_heads), 1)
    if nkv >= nh:
        return list(range(nh))
    group = max(1, nh // nkv)
    return [writer for writer in range(0, nh, group)]


def _attach_kv_writer_ids(op, num_heads: int, num_kv_heads: int):
    """为 KV store 标注每个 GQA 组允许写入的代表 writer。"""
    writer_ids = _kv_writer_ids(num_heads, num_kv_heads)
    if len(writer_ids) >= max(int(num_kv_heads), 1) and len(writer_ids) < int(num_heads):
        op.attributes["kv_writer_ids"] = ir.ArrayAttr.get(
            [_i32_attr(writer_id) for writer_id in writer_ids]
        )


def _emit_attention_full_ops(params: dict):
    """发出 attention_full 对应的 PlluHigh ops。"""
    hidden_dim = params["hidden_dim"]
    hd = params["head_dim"]
    ms = params["max_seq_len"]
    nkv = params["num_kv_heads"]
    num_pllus = params["num_pllus"]
    q_dim = params["q_dim"]
    kv_dim = params["kv_dim"]
    head_size = head_bytes(hd)
    has_qkv_bias = params.get("has_qkv_bias", True)
    rd = params.get("rope_dim", hd)
    l2 = L2Layout()
    act_base_units = l2.attention_headbuf_base // 16
    act_shard_units = l2.attention_headbuf_stride // 16

    GemmOp.build(m=1, k=hidden_dim, n=q_dim, precision=2)
    if has_qkv_bias:
        BiasAddOp.build(bias_dim=q_dim, num_pllus=num_pllus)
    BarrierHighOp.build(mask=ATTN_Q_HEAD_REMAP_MARKER)

    GemmOp.build(m=1, k=hidden_dim, n=kv_dim, precision=2)
    if has_qkv_bias:
        BiasAddOp.build(bias_dim=kv_dim, num_pllus=num_pllus)
    BarrierHighOp.build(mask=ATTN_K_HEAD_REMAP_MARKER)
    load = InputLoadOp.build(
        l2_offset=act_base_units + k_head_buf_offset(hd) // 16,
        size=head_size,
        base_sel=3,
    )
    load.attributes["use_pllu_shard_offset"] = _i32_attr(1)
    load.attributes["shard_units"] = _i32_attr(act_shard_units)
    SwapBufferHighOp.build()
    RopeOp.build(head_dim=hd, rope_dim=rd)
    # Step 141: 不要在 K RoPE 之后再 Swap. K InputLoad 把 K_h 写到 DMA 半区
    # (phys 0x8000), Swap 后 RoPE 在计算半区原地修改 phys 0x8000. 此时
    # active_buf=1, K KV-store 内部 SWAP 把 active_buf 翻回 0, DmaReq is_dma=True
    # 读 phys 0x8000 = K_h_rot. 多余的 Swap 会让 K KV-store 读到 phys 0x0000
    # (K_proj_local_shard 残值, 仅 kv_dim/num_pllus 个有效元素).
    num_q_heads = params["num_heads"]
    k_store = DmaStoreResultOp.build(
        src_addr=0, dst_offset=0,
        size=head_size, base_sel=1, kv_store=1,
        num_active_pllus=num_q_heads)
    _attach_kv_writer_ids(k_store, num_q_heads, nkv)

    GemmOp.build(m=1, k=hidden_dim, n=kv_dim, precision=2)
    if has_qkv_bias:
        BiasAddOp.build(bias_dim=kv_dim, num_pllus=num_pllus)
    BarrierHighOp.build(mask=ATTN_V_HEAD_REMAP_MARKER)
    load = InputLoadOp.build(
        l2_offset=act_base_units + v_head_buf_offset(hd) // 16,
        size=head_size,
        base_sel=3,
    )
    load.attributes["use_pllu_shard_offset"] = _i32_attr(1)
    load.attributes["shard_units"] = _i32_attr(act_shard_units)
    # V InputLoad 写 DMA 半区. K path 之后 active_buf 状态使 V InputLoad 写
    # 与 V DmaStoreResult internal Swap 之后读不在同一物理半区, 导致 KV
    # cache V 大部分被旧 L1 残留覆盖. 加 SwapBuffer 同步 buffer state, 让
    # DmaStoreResult 内部 Swap 之后能读到 V InputLoad 写的位置.
    SwapBufferHighOp.build()
    v_store = DmaStoreResultOp.build(
        src_addr=0, dst_offset=0,
        size=head_size, base_sel=1, kv_store=2,
        num_active_pllus=num_q_heads)
    _attach_kv_writer_ids(v_store, num_q_heads, nkv)

    load = InputLoadOp.build(
        l2_offset=act_base_units + q_head_buf_offset(hd) // 16,
        size=head_size,
        base_sel=3,
    )
    load.attributes["use_pllu_shard_offset"] = _i32_attr(1)
    load.attributes["shard_units"] = _i32_attr(act_shard_units)
    SwapBufferHighOp.build()
    RopeOp.build(head_dim=hd, rope_dim=rd)
    SwapBufferHighOp.build()
    GemmOp.build(
        m=ms, k=hd, n=1, precision=2,
        m_symbolic=2, dma_direction=2, dma_base_sel=1,
        activation_source=0,
    )
    SoftmaxOp.build(length_symbolic=2)
    GemmOp.build(
        m=1, k=ms, n=hd, precision=2,
        k_symbolic=2, dma_direction=2, dma_base_sel=1,
        activation_source=1,
    )
    BarrierHighOp.build(mask=ATTN_OUTPUT_CONCAT_MARKER)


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


def _match_scalar_broadcast_matmul(op) -> bool:
    """识别 torch-mlir 产生的退化 matmul/batch_matmul 预计算。

    典型形状:
      - linalg.matmul:       [M,1] × [1,1] -> [M,1]
      - linalg.batch_matmul: [B,M,1] × [B,1,1] -> [B,M,1]

    这类 op 语义上只是"标量扩展/缩放"，常见于 RoPE 频率表等主机侧预计算，
    不应降为硬件 GEMM。
    """
    matmul = _match_matmul(op)
    if matmul is None:
        return False
    return matmul["k"] == 1 and matmul["n"] == 1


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


def _match_bias_add(op) -> dict | None:
    """匹配 `tensor + 1D bias` 广播加法。

    torch-mlir 中 q/k/v bias 常见形式:
      ins(%x, %bias : tensor<1x1x896xf16>, tensor<896xf16>)
    其第二个输入是沿最后一维广播的 1D 参数，应单独降为 bias add，
    不能与 residual add 共用普通 elementwise add lowering。
    """
    ew = _match_generic_elementwise(op)
    if ew is None or ew["op"] != "add":
        return None
    try:
        lhs_dims = _parse_tensor_dims(str(op.operands[0].type))
        bias_dims = _parse_tensor_dims(str(op.operands[1].type))
        out_dims = _parse_tensor_dims(str(op.results[0].type))
    except IndexError:
        return None
    if len(lhs_dims) <= 1 or len(out_dims) <= 1 or lhs_dims != out_dims:
        return None
    if len(bias_dims) != 1:
        return None
    if bias_dims[0] != out_dims[-1]:
        return None
    return {"bias_dim": bias_dims[0]}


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


def _match_generic_gelu(op) -> bool:
    """匹配 GELU 激活 pattern: linalg.generic body 包含 erf 分解。

    GELU(x) = 0.5 * x * (1 + erf(x / sqrt(2)))
    分解为 5 个 arith/math op: math.erf, math.sqrt, arith.addf, arith.mulf, arith.divf。
    允许 body 中额外包含 arith.constant。

    Args:
        op: MLIR Operation

    Returns:
        True 如果匹配 GELU pattern，否则 False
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
    expected = {"math.erf", "math.sqrt", "arith.addf", "arith.mulf", "arith.divf"}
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


def _infer_output_last_dim(op) -> int:
    """从 op 的结果 tensor 形状推断最后一维长度。"""
    try:
        out_type = str(op.results[0].type)
        dims = _parse_tensor_dims(out_type)
        return dims[-1] if dims else 0
    except (IndexError, ValueError):
        return 0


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


def _can_start_rmsnorm(feat: dict) -> bool:
    """RMSNorm 起点不能是普通 residual add。"""
    if feat["name"] != "linalg.generic":
        return False
    body_ops = feat["body_ops"]
    if "math.rsqrt" in body_ops or "arith.divf" in body_ops or "arith.mulf" in body_ops:
        return True
    return feat["has_reduction"] and "arith.addf" in body_ops


def _is_precision_cast_feature(feat: dict) -> bool:
    """判断 feature 是否是单纯的精度转换 generic。"""
    return (feat["name"] == "linalg.generic"
            and feat["body_ops"] in ({"arith.truncf"}, {"arith.extf"}))


def _consume_rms_norm_tail(features: list[dict], start: int, limit: int) -> int:
    """消费 rsqrt 之后的尾部 pattern。

    支持以下 torch-mlir 常见形式:
      - broadcast, mulf (normalize), mulf (gamma), addf (beta)
      - mulf, mulf
      - mulf, truncf/extf, mulf

    broadcast = linalg.generic 空 body（标量广播到向量）;
    mulf = gamma 缩放; addf = beta 偏移 (LayerNorm);
    中间的 precision cast 是混合精度中间步骤。
    """
    end = start
    while end < limit:
        f = features[end]
        # mulf (normalize × rsqrt, or gamma multiply)
        if (f["name"] == "linalg.generic"
                and f["body_ops"] == {"arith.mulf"}
                and not f["has_reduction"]):
            end += 1
            continue
        # addf (beta add for LayerNorm)
        if (f["name"] == "linalg.generic"
                and f["body_ops"] == {"arith.addf"}
                and not f["has_reduction"]):
            end += 1
            continue
        # broadcast (scalar → vector, 空 body_ops)
        if (f["name"] == "linalg.generic"
                and len(f["body_ops"]) == 0
                and not f["has_reduction"]):
            end += 1
            continue
        # precision cast + mulf
        if (_is_precision_cast_feature(f)
                and end + 1 < limit
                and features[end + 1]["name"] == "linalg.generic"
                and features[end + 1]["body_ops"] == {"arith.mulf"}
                and not features[end + 1]["has_reduction"]):
            end += 2
            continue
        break
    return end


def _try_match_layer_norm(features: list[dict], start: int) -> int | None:
    """尝试从 start 位置匹配 LayerNorm 复合 pattern。

    LayerNorm(x) = (x - mean(x)) / sqrt(var(x) + eps) * gamma + beta
    torch-mlir 典型序列（8-11 op）：
      1. addf reduction（求 mean 的 sum）
      2. divf（sum / hidden_dim = mean）
      3. subf（x - mean）← 关键区别
      4. mulf/fpowi（(x-mean)² 求方差）
      5. addf reduction（方差 sum）
      6. divf（var = sum / hidden_dim）
      7. addf（var + eps）
      8. rsqrt（rsqrt(var+eps)）
      9. mulf（centered_x * rsqrt）
      10. mulf（result * gamma）— 可选
      11. addf（result + beta）— 可选

    关键区分标志: 窗口内有 arith.subf（减均值步骤），RmsNorm 没有。
    """
    remaining = len(features) - start
    if remaining < 5:
        return None

    # 起始 op 必须是 linalg.generic (排除 matmul 等被窗口意外吞入)
    if features[start]["name"] != "linalg.generic":
        return None
    # 起始 op 必须是合理的 norm 起点: addf/mulf reduction 或 elementwise,
    # 排除 precision cast, RoPE, broadcast/identity 等非 norm 操作
    _INVALID_START = {"math.sin", "math.cos", "math.atan2", "arith.negf",
                      "arith.truncf", "arith.extf"}
    start_body = features[start].get("body_ops", set())
    if not start_body or start_body & _INVALID_START:
        return None
    # LayerNorm 应从第一步 mean-reduction 开始，而不是从前面的 bias/residual add
    # 或其他普通 elementwise generic 开始。
    if not (features[start].get("has_reduction", False) and "arith.addf" in start_body):
        return None

    window = min(remaining, 18)  # 扩大窗口: norm 体 ~11 op + broadcast/gamma/beta ~5 op
    has_subf = False
    has_rsqrt = False
    has_reduction = False
    subf_idx = -1
    rsqrt_idx = -1
    reduction_count = 0
    first_reduction_idx = -1

    for i in range(start, start + window):
        f = features[i]
        if f["name"] != "linalg.generic":
            continue
        # 跳过含三角函数的 op（RoPE 残留）
        if f["body_ops"] & _INVALID_START:
            continue
        if (f["body_ops"] == {"arith.subf"} and not f["has_reduction"]
                and subf_idx < 0):
            has_subf = True
            subf_idx = i
        if "math.rsqrt" in f["body_ops"] and rsqrt_idx < 0:
            has_rsqrt = True
            rsqrt_idx = i
        if f["has_reduction"] and "arith.addf" in f["body_ops"]:
            has_reduction = True
            reduction_count += 1
            if first_reduction_idx < 0:
                first_reduction_idx = i

    # LayerNorm 必须同时有: subf（减均值）、rsqrt、至少 2 次 reduction
    if not (has_subf and has_rsqrt and reduction_count >= 2):
        return None
    # subf 必须在 rsqrt 之前（先减均值，再算方差的逆平方根）
    if subf_idx >= rsqrt_idx:
        return None
    # 第一个 reduction 必须在 subf 之前（先求 mean sum，再做 x - mean）
    if first_reduction_idx >= 0 and first_reduction_idx > subf_idx:
        return None
    # 维度一致性: subf 操作的 tensor 维度必须 >= 32 (排除 RoPE 等小维度误匹配)
    subf_dim = _infer_hidden_dim(features[subf_idx]["op"])
    if subf_dim < 32:
        return None

    # tail 消费: rsqrt 之后的 broadcast/mulf(gamma)/addf(beta), 允许超出 window
    tail_limit = min(rsqrt_idx + 6, len(features))  # tail 最多 5 个 op
    end = _consume_rms_norm_tail(features, rsqrt_idx + 1, tail_limit)
    # 检测 tail 中是否包含 beta (addf without reduction)
    has_beta = any(
        features[i]["name"] == "linalg.generic"
        and features[i]["body_ops"] == {"arith.addf"}
        and not features[i]["has_reduction"]
        for i in range(rsqrt_idx + 1, end)
    )
    return end - start, subf_dim, has_beta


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
    1. 窗口 3-9 个 op
    2. 必须有 math.rsqrt + arith.addf reduction
    3. 不能有 arith.subf（有 subf 是 LayerNorm，由 _try_match_layer_norm 处理）
    4. 消费到 rsqrt 后的所有连续 mulf op（x乘法 + gamma乘法）
    """
    remaining = len(features) - start
    if remaining < 3:
        return None

    # 起始 op 必须是 RMSNorm 序列的合法起点，避免把 residual add 吞掉。
    if not _can_start_rmsnorm(features[start]):
        return None

    # torch-mlir 的实际序列可能在 x*rsqrt 与 gamma mul 之间插入 truncf，
    # 因此窗口放宽到 9 个 op。
    window = min(remaining, 9)
    has_rsqrt = False
    has_self_mul = False
    has_reduction = False
    has_subf = False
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
        if f["body_ops"] == {"arith.subf"} and not f["has_reduction"]:
            has_subf = True

        # 三个关键特征都找到 → 匹配成功（但排除 LayerNorm）
        if has_rsqrt and has_self_mul and has_reduction and not has_subf:
            end = _consume_rms_norm_tail(features, rsqrt_idx + 1, start + window)
            return end - start

    # 放宽条件：rsqrt + reduction 即可（但仍排除 LayerNorm）
    if has_rsqrt and has_reduction and not has_subf:
        end = _consume_rms_norm_tail(features, rsqrt_idx + 1, start + window)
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


def _skip_precision_casts(features: list[dict], start: int, end: int | None = None) -> int:
    """跳过连续的精度转换 generic。"""
    limit = len(features) if end is None else min(end, len(features))
    i = start
    while i < limit and _match_generic_precision_cast(features[i]["op"]):
        i += 1
    return i


def _match_projection_with_bias_sequence(
    features: list[dict], start: int, expected_out_dim: int
) -> tuple[int, dict] | None:
    """匹配 q/k/v 投影: `batch_matmul -> [cast] -> [bias_add] -> [broadcast]`。

    bias 为可选——LLaMA/SmolLM2 等模型的 Q/K/V 投影没有 bias。
    """
    if start >= len(features):
        return None

    matmul = _match_matmul(features[start]["op"])
    if matmul is None or not matmul.get("batched"):
        return None
    if matmul["batch_dim"] != 1 or matmul["m"] != 1:
        return None
    if matmul["n"] != expected_out_dim:
        return None

    i = _skip_precision_casts(features, start + 1)

    # bias 是可选的（LLaMA 系列无 Q/K/V bias）
    has_bias = False
    if i < len(features):
        bias = _match_bias_add(features[i]["op"])
        if bias is not None and bias["bias_dim"] == expected_out_dim:
            has_bias = True
            i += 1

    if i < len(features) and _match_generic_broadcast(features[i]["op"]):
        i += 1

    return (i, {"hidden_dim": matmul["k"], "out_dim": expected_out_dim,
                "has_bias": has_bias})


def _match_raw_qk_rope_identity_block(
    features: list[dict], start: int, num_heads: int,
    num_kv_heads: int, head_dim: int
) -> int | None:
    """匹配 position=0 trace 中的 Q/K RoPE identity DAG + 可选 K/V broadcast。

    torch-mlir trace 将 RoPE 展成 (mulf, negf, mulf, addf) × 2 共 8 个
    elementwise generic。支持:
      - 全维 RoPE (Qwen/Llama): tail_dim = head_dim 或 head_dim//2
      - 部分 RoPE (GPT-NeoX): tail_dim = rotary_dim (< head_dim)
    尾部广播可选 (GQA 需要 K/V broadcast, MHA 不需要)。
    """
    expected = [
        {"arith.mulf"}, {"arith.negf"}, {"arith.mulf"}, {"arith.addf"},
        {"arith.mulf"}, {"arith.negf"}, {"arith.mulf"}, {"arith.addf"},
    ]
    if start + 8 > len(features):
        return None

    for idx, body_ops in enumerate(expected):
        f = features[start + idx]
        if f["name"] != "linalg.generic" or f["has_reduction"]:
            return None
        if f["body_ops"] != body_ops:
            return None

    try:
        q_dims = _parse_tensor_dims(str(features[start]["op"].results[0].type))
        k_dims = _parse_tensor_dims(str(features[start + 4]["op"].results[0].type))
    except IndexError:
        return None
    if len(q_dims) < 4 or len(k_dims) < 4:
        return None
    if q_dims[1] != num_heads or q_dims[-1] < 1 or q_dims[-1] > head_dim:
        return None
    if k_dims[1] != num_kv_heads or k_dims[-1] < 1 or k_dims[-1] > head_dim:
        return None

    consumed = 8
    for _ in range(2):
        if start + consumed < len(features):
            if _match_generic_broadcast(features[start + consumed]["op"]):
                consumed += 1
            else:
                break
        else:
            break

    return consumed


def _try_match_attention_tail(features: list[dict], start: int,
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
    end = min(start + 15, len(features))
    i = _skip_precision_casts(features, start + 1, end)

    # 可选 scale op（divf 或 mulf，非 reduction）
    if i < end:
        f = features[i]
        if f["name"] == "linalg.generic" and not f["has_reduction"]:
            if "arith.divf" in f["body_ops"] or "arith.mulf" in f["body_ops"]:
                i += 1

    i = _skip_precision_casts(features, i, end)

    # Step 3: softmax pattern
    if i >= end:
        return None
    softmax_len = _try_match_softmax(features, i)
    if softmax_len is None:
        return None
    i += softmax_len

    # torch-mlir 常在 softmax 后插入 truncf/extf，再喂给第二个 bmm。
    i = _skip_precision_casts(features, i)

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


def _try_match_attention(features: list[dict], start: int,
                         model_config: dict) -> tuple[int, dict] | None:
    """匹配完整 QKV attention 前缀，并在 qk 前显式保住 Q 的 live-range。

    支持两种 QKV 投影模式:
      - 标准: 3 个独立 batch_matmul (Q/K/V 各一个)
      - Fused QKV: 1 个 batch_matmul (n = q_dim + 2*kv_dim)，如 GPT-NeoX/Pythia
    """
    num_heads = model_config["num_heads"]
    head_dim = model_config["head_dim"]
    max_seq = model_config["max_seq_len"]
    num_kv_heads = model_config.get("num_kv_heads", num_heads)
    num_pllus = model_config.get("num_pllus", 1)
    rope_dim = model_config.get("rope_dim", head_dim)
    q_dim = num_heads * head_dim
    kv_dim = num_kv_heads * head_dim

    def _try_rope_and_tail(i, hidden_dim, has_qkv_bias):
        """公共尾部: RoPE identity block (可选) + attention tail。"""
        rope_len = _match_raw_qk_rope_identity_block(
            features, i, num_heads=num_heads,
            num_kv_heads=num_kv_heads, head_dim=head_dim,
        )
        if rope_len is not None:
            i += rope_len

        tail = _try_match_attention_tail(features, i, model_config)
        if tail is None:
            return None
        tail_len, _ = tail
        i += tail_len
        return (i - start, {
            "hidden_dim": hidden_dim,
            "head_dim": head_dim,
            "max_seq_len": max_seq,
            "num_heads": num_heads,
            "num_kv_heads": num_kv_heads,
            "num_pllus": num_pllus,
            "q_dim": q_dim,
            "kv_dim": kv_dim,
            "has_qkv_bias": has_qkv_bias,
            "rope_dim": rope_dim,
        })

    # --- Path 1: 标准 3 个独立投影 (Qwen/Llama/SmolLM) ---
    q_proj = _match_projection_with_bias_sequence(features, start, q_dim)
    if q_proj is not None:
        i, q_params = q_proj
        k_proj = _match_projection_with_bias_sequence(features, i, kv_dim)
        if k_proj is not None:
            i, k_params = k_proj
            v_proj = _match_projection_with_bias_sequence(features, i, kv_dim)
            if v_proj is not None:
                i, v_params = v_proj
                hidden_dim = q_params["hidden_dim"]
                if (k_params["hidden_dim"] == hidden_dim
                        and v_params["hidden_dim"] == hidden_dim):
                    has_bias = (q_params.get("has_bias", False)
                                and k_params.get("has_bias", False)
                                and v_params.get("has_bias", False))
                    result = _try_rope_and_tail(i, hidden_dim, has_bias)
                    if result is not None:
                        return result

    # --- Path 2: Fused QKV 单投影 (GPT-NeoX/Pythia) ---
    total_qkv = q_dim + 2 * kv_dim
    fused = _match_projection_with_bias_sequence(features, start, total_qkv)
    if fused is not None:
        i, fused_params = fused
        hidden_dim = fused_params["hidden_dim"]
        has_bias = fused_params.get("has_bias", False)
        result = _try_rope_and_tail(i, hidden_dim, has_bias)
        if result is not None:
            return result

    return None


def _try_match_rope(features: list[dict], start: int) -> tuple[int, dict] | None:
    """尝试匹配 RoPE pattern。

    支持两种 RoPE IR 形式:

    形式 A (torch-mlir 经典): 4 mulf + 1 subf + 1 addf
      - mulf(x1, cos), mulf(x2, sin), subf(a-b) → out1
      - mulf(x2, cos), mulf(x1, sin), addf(a+b) → out2

    形式 B (Qwen/HF transformers): (mulf + negf + mulf + addf) × 2
      - q_embed = q * cos + rotate_half(q) * sin
      - k_embed = k * cos + rotate_half(k) * sin
      extract_slice/concat 是 PASSTHROUGH, negf 替代了 subf
      feature 中可见: mulf, negf, mulf, addf, mulf, negf, mulf, addf (8 个)
    """
    remaining = len(features) - start
    if remaining < 4:
        return None

    if features[start]["name"] != "linalg.generic":
        return None
    if features[start]["body_ops"] != {"arith.mulf"}:
        return None

    # --- 形式 B: Qwen 风格 (mulf + negf + mulf + addf) × 1 or 2 ---
    # 单次匹配: mulf, negf, mulf, addf (一个头的 Q 或 K)
    if remaining >= 4:
        seq_b = [features[start + j] for j in range(4)]
        bodies_b = [f.get("body_ops", set()) for f in seq_b]
        all_generic = all(f["name"] == "linalg.generic" for f in seq_b)
        no_reduction = all(not f.get("has_reduction", False) for f in seq_b)
        # DEBUG: 当起始是 mulf 且后续有 negf 时打印诊断
        if bodies_b[1] == {"arith.negf"} or (len(bodies_b) > 1 and "negf" in str(bodies_b)):
            import sys
            print(f"[RoPE B DBG] start={start} bodies={bodies_b} "
                  f"generic={all_generic} no_red={no_reduction}", file=sys.stderr, flush=True)
        if (all_generic and no_reduction
                and bodies_b[0] == {"arith.mulf"}
                and bodies_b[1] == {"arith.negf"}
                and bodies_b[2] == {"arith.mulf"}
                and bodies_b[3] == {"arith.addf"}):
            # 检查是否有连续的第二组 (K 的 RoPE)
            consumed = 4
            if remaining >= 8:
                seq_b2 = [features[start + 4 + j] for j in range(4)]
                bodies_b2 = [f.get("body_ops", set()) for f in seq_b2]
                all_generic2 = all(f["name"] == "linalg.generic" for f in seq_b2)
                no_red2 = all(not f.get("has_reduction", False) for f in seq_b2)
                if (all_generic2 and no_red2
                        and bodies_b2[0] == {"arith.mulf"}
                        and bodies_b2[1] == {"arith.negf"}
                        and bodies_b2[2] == {"arith.mulf"}
                        and bodies_b2[3] == {"arith.addf"}):
                    consumed = 8  # Q + K 的 RoPE

            head_dim = 64
            try:
                result_type = str(features[start]["op"].results[0].type)
                dims = _parse_tensor_dims(result_type)
                if dims:
                    head_dim = dims[-1] * 2
            except (IndexError, ValueError):
                pass
            return (consumed, {"head_dim": head_dim, "rope_dim": head_dim})

    # --- 形式 A: 经典 (4 mulf + 1 subf + 1 addf) ---
    if remaining < 6:
        return None

    window = min(remaining, 8)
    mulf_count = 0
    subf_count = 0
    addf_count = 0
    end = start

    for i in range(start, start + window):
        f = features[i]
        if f["name"] != "linalg.generic":
            break
        if f["has_reduction"]:
            break

        if f["body_ops"] == {"arith.mulf"}:
            mulf_count += 1
        elif f["body_ops"] == {"arith.subf"}:
            subf_count += 1
        elif f["body_ops"] == {"arith.addf"}:
            addf_count += 1
        else:
            break
        end = i + 1

        if mulf_count >= 4 and subf_count == 1 and addf_count == 1:
            head_dim = 0
            try:
                result_type = str(features[start]["op"].results[0].type)
                dims = _parse_tensor_dims(result_type)
                if dims:
                    head_dim = dims[-1] * 2
            except (IndexError, ValueError):
                head_dim = 64
            rope_dim = head_dim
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
        target_num_pllus = model_config.get("num_pllus", 1) if model_config else 1

        # 1. 复合 pattern 优先（attention、RMSNorm、Softmax、SiLU 2-op、RoPE）

        # attention（最先匹配：包含 bmm+scale+softmax+bmm，
        # 必须在独立 softmax 之前，否则 softmax 窗口扫描会吞掉 bmm+scale）
        if model_config is not None:
            attn_result = _try_match_attention(features, i, model_config)
            if attn_result is not None:
                attn_len, attn_params = attn_result
                matched_ops.append(("attention_full", attn_params))
                i += attn_len
                continue
            attn_tail = _try_match_attention_tail(features, i, model_config)
            if attn_tail is not None:
                attn_len, attn_params = attn_tail
                matched_ops.append(("attention", attn_params))
                i += attn_len
                continue

        # LayerNorm 必须在 RmsNorm 之前匹配（LayerNorm 含 subf，RmsNorm 不含）
        # 分解为 mean_sub + rms_norm，复用已验证的 RmsNorm lowering
        ln_result = _try_match_layer_norm(features, i)
        if ln_result is not None:
            ln_len, hidden_dim, has_beta = ln_result
            matched_ops.append(("layer_norm", {
                "hidden_dim": hidden_dim,
                "has_bias": 1 if has_beta else 0,
            }))
            i += ln_len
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
            matched_ops.append((
                "activation_silu",
                {
                    "vector_dim": _infer_output_last_dim(features[i + silu_len - 1]["op"]),
                    "num_pllus": target_num_pllus,
                },
            ))
            i += silu_len
            continue

        # 2. 单 op pattern
        # 退化 matmul ([*, M, 1] × [*, 1, 1] -> [*, M, 1]) 是主机侧预计算，
        # 语义上等价于标量扩展，不应落成硬件 GEMM。
        if _match_scalar_broadcast_matmul(f["op"]):
            i += 1
            continue

        matmul = _match_matmul(f["op"])
        if matmul is not None:
            matched_ops.append(("gemm", matmul))
            i += 1
            continue

        # SiLU 单 op（5 op body: negf+exp+addf+divf+mulf）
        if _match_generic_silu(f["op"]):
            matched_ops.append((
                "activation_silu",
                {
                    "vector_dim": _infer_output_last_dim(f["op"]),
                    "num_pllus": target_num_pllus,
                },
            ))
            i += 1
            continue

        # GELU 单 op（5 op body: erf+sqrt+addf+mulf+divf）
        if _match_generic_gelu(f["op"]):
            matched_ops.append((
                "activation_gelu",
                {
                    "vector_dim": _infer_output_last_dim(f["op"]),
                    "num_pllus": target_num_pllus,
                },
            ))
            i += 1
            continue

        bias_add = _match_bias_add(f["op"])
        if bias_add is not None:
            bias_add["num_pllus"] = target_num_pllus
            matched_ops.append(("bias_add", bias_add))
            i += 1
            continue

        ew = _match_generic_elementwise(f["op"])
        if ew is not None:
            ew["vector_dim"] = _infer_output_last_dim(f["op"])
            ew["num_pllus"] = target_num_pllus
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
            matched_ops.append((
                "elementwise",
                {
                    "op": "div",
                    "vector_dim": _infer_output_last_dim(f["op"]),
                    "num_pllus": target_num_pllus,
                },
            ))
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
                    parallel_gpt_neox = (
                        model_config is not None
                        and model_config.get("model_name") == "gpt_neox"
                        and model_config.get("parallel_residual", False)
                    )
                    if parallel_gpt_neox:
                        op_types = [op_type for op_type, _ in matched_ops]
                        expected = [
                            "layer_norm", "layer_norm",
                            "attention_full",
                            "gemm", "bias_add",
                            "gemm", "bias_add", "activation_gelu",
                            "gemm", "bias_add",
                            "elementwise", "elementwise",
                        ]
                        if op_types[:len(expected)] != expected:
                            raise ValueError(
                                "GPT-NeoX parallel residual 匹配序列不符合预期: "
                                f"{op_types}"
                            )

                        ln1_params = matched_ops[0][1]
                        ln2_params = matched_ops[1][1]
                        attn_params = matched_ops[2][1]
                        o_gemm = matched_ops[3][1]
                        o_bias = matched_ops[4][1]
                        up_gemm = matched_ops[5][1]
                        up_bias = matched_ops[6][1]
                        act_params = matched_ops[7][1]
                        down_gemm = matched_ops[8][1]
                        down_bias = matched_ops[9][1]

                        hidden_dim = model_config.get("hidden_dim", attn_params["hidden_dim"])
                        num_pllus = model_config.get("num_pllus", 64)
                        ffn_dim = model_config.get("ffn_dim", up_gemm["n"])
                        local_hidden_bytes = (hidden_dim // num_pllus) * 2
                        slot1_offset = parallel_refresh_slot_offset(hidden_dim, ffn_dim, 1)
                        slot2_offset = parallel_refresh_slot_offset(hidden_dim, ffn_dim, 2)
                        slot1_units = slot1_offset // 16
                        slot2_units = slot2_offset // 16

                        # 保存原始 x 的 full vector，供后续按 PLLU 本地 shard 恢复
                        BarrierHighOp.build(mask=PARALLEL_REFRESH_SLOT1_MARKER)

                        # 分支 A: ln1(x) -> attention -> o_proj
                        LayerNormOp.build(
                            hidden_dim=ln1_params["hidden_dim"],
                            eps=1e-5,
                            num_pllus=num_pllus,
                            l2_temp_base=0x78000,
                            has_bias=ln1_params.get("has_bias", 0),
                        )
                        _emit_attention_full_ops(attn_params)
                        GemmOp.build(m=o_gemm["m"], k=o_gemm["k"], n=o_gemm["n"], precision=2)
                        BiasAddOp.build(
                            bias_dim=o_bias["bias_dim"],
                            num_pllus=o_bias["num_pllus"],
                        )

                        # 保存 attn_out 的 full vector，供最终 merge 时按本地 shard 恢复
                        BarrierHighOp.build(mask=PARALLEL_REFRESH_SLOT2_MARKER)

                        # 恢复原始 x 的本地 shard，供分支 B: ln2(x) -> mlp
                        load = InputLoadOp.build(
                            l2_offset=slot1_units,
                            size=local_hidden_bytes,
                            base_sel=3,
                            dst_addr=_HIGH_LAYOUT.output_start,
                        )
                        load.attributes["use_pllu_shard_offset"] = _i32_attr(1)
                        load.attributes["shard_units"] = _i32_attr(local_hidden_bytes // 16)
                        ln2 = LayerNormOp.build(
                            hidden_dim=ln2_params["hidden_dim"],
                            eps=1e-5,
                            num_pllus=num_pllus,
                            l2_temp_base=0x78000,
                            has_bias=ln2_params.get("has_bias", 0),
                        )
                        ln2.attributes["input_future_half"] = _i32_attr(1)
                        GemmOp.build(m=up_gemm["m"], k=up_gemm["k"], n=up_gemm["n"], precision=2)
                        BiasAddOp.build(
                            bias_dim=up_bias["bias_dim"],
                            num_pllus=up_bias["num_pllus"],
                        )
                        act = ActivationOp.build("gelu")
                        act.attributes["vector_dim"] = _i32_attr(act_params["vector_dim"])
                        act.attributes["num_pllus"] = _i32_attr(act_params["num_pllus"])
                        GemmOp.build(m=down_gemm["m"], k=down_gemm["k"], n=down_gemm["n"], precision=2)
                        BiasAddOp.build(
                            bias_dim=down_bias["bias_dim"],
                            num_pllus=down_bias["num_pllus"],
                        )

                        # merge 1: mlp_out + attn_out
                        load = InputLoadOp.build(
                            l2_offset=slot2_units,
                            size=local_hidden_bytes,
                            base_sel=3,
                            dst_addr=_HIGH_LAYOUT.activation_start,
                        )
                        load.attributes["use_pllu_shard_offset"] = _i32_attr(1)
                        load.attributes["shard_units"] = _i32_attr(local_hidden_bytes // 16)
                        _emit_elementwise_add(hidden_dim, num_pllus, src2_future_half=True)

                        # merge 2: (mlp_out + attn_out) + x
                        load = InputLoadOp.build(
                            l2_offset=slot1_units,
                            size=local_hidden_bytes,
                            base_sel=3,
                            dst_addr=_HIGH_LAYOUT.activation_start,
                        )
                        load.attributes["use_pllu_shard_offset"] = _i32_attr(1)
                        load.attributes["shard_units"] = _i32_attr(local_hidden_bytes // 16)
                        _emit_elementwise_add(hidden_dim, num_pllus, src2_future_half=True)

                        ir.Operation.create("pllu_high.halt")
                        ir.Operation.create("func.return")
                        return pllu_module

                    for idx, (op_type, params) in enumerate(matched_ops):
                        if op_type == "gemm":
                            GemmOp.build(
                                m=params["m"], k=params["k"],
                                n=params["n"], precision=2,
                            )
                        elif op_type == "elementwise":
                            op = ElementwiseOp.build(params["op"])
                            if params.get("vector_dim", 0) > 0:
                                op.attributes["vector_dim"] = _i32_attr(params["vector_dim"])
                                op.attributes["num_pllus"] = _i32_attr(params["num_pllus"])
                            # FFN gate*up: gate 分支先经 SiLU，再跑 up_proj，mul 时需读取
                            # SiLU 结果。up_proj M-tile 循环 + readback 的 SWAP_BUFFER
                            # 次数决定 SiLU 数据是在同一 buffer half 还是另一半。
                            # 奇数次 SWAP → 另一半 (src2_future_half=1)
                            # 偶数次 SWAP → 同一半 (src2_future_half=0)
                            if (
                                params.get("op") == "mul"
                                and idx >= 2
                                and matched_ops[idx - 1][0] == "gemm"
                                and matched_ops[idx - 2][0] in ("activation_silu", "activation_gelu")
                                and params.get("vector_dim", 0) > 0
                                and params.get("num_pllus", 1) > 0
                            ):
                                import math
                                _np = max(params["num_pllus"], 1)
                                _local_ffn = params["vector_dim"] // _np
                                _up_m_tiles = math.ceil(_local_ffn / 8)
                                # readback 方式: ≤3 units 用 L2_LOAD_V (无 SWAP),
                                # >3 units 用 DMA+SWAP
                                _readback_elems = _up_m_tiles * 8
                                _readback_units = max(1, (_readback_elems * 2) // 16)
                                _readback_swap = 1 if _readback_units > 3 else 0
                                _total_swaps = _up_m_tiles + _readback_swap
                                if _total_swaps % 2 == 1:
                                    op.attributes["src2_future_half"] = _i32_attr(1)
                        elif op_type == "bias_add":
                            BiasAddOp.build(
                                bias_dim=params["bias_dim"],
                                num_pllus=params["num_pllus"],
                            )
                        elif op_type in ("activation_silu", "activation_gelu"):
                            act_name = op_type.split("_", 1)[1]
                            op = ActivationOp.build(act_name)
                            if params.get("vector_dim", 0) > 0:
                                op.attributes["vector_dim"] = _i32_attr(params["vector_dim"])
                                op.attributes["num_pllus"] = _i32_attr(params["num_pllus"])
                            # SwiGLU/GEGLU: 激活结果需暂存在 scratch，供后续 mul 消费。
                            if (
                                idx + 2 < len(matched_ops)
                                and matched_ops[idx + 1][0] == "gemm"
                                and matched_ops[idx + 2][0] == "elementwise"
                                and matched_ops[idx + 2][1].get("op") == "mul"
                            ):
                                op.attributes["result_in_scratch"] = _i32_attr(1)
                        elif op_type == "layer_norm":
                            _num_pllus = (
                                model_config.get("num_pllus", 64)
                                if model_config else 64
                            )
                            LayerNormOp.build(
                                hidden_dim=params["hidden_dim"],
                                eps=1e-5,
                                num_pllus=_num_pllus,
                                l2_temp_base=0x78000,
                                has_bias=params.get("has_bias", 0),
                            )
                        elif op_type == "rms_norm":
                            RmsNormOp.build(
                                hidden_dim=params["hidden_dim"],
                                eps=1e-5,
                                num_pllus=(
                                    model_config.get("num_pllus", 64)
                                    if model_config else 64
                                ),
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
                                         m_symbolic=2, dma_direction=2, dma_base_sel=1,
                                         activation_source=1)
                            # Softmax（动态长度）
                            SoftmaxOp.build(length_symbolic=2)
                            # V_cache load + scores@V（动态 K, L2→L1 via KV base）
                            InputLoadOp.build(l2_offset=0, size=8 * hd * 2, kv_read=2)
                            GemmOp.build(m=1, k=ms, n=hd, precision=2,
                                         k_symbolic=2, dma_direction=2, dma_base_sel=1,
                                         activation_source=1)
                        elif op_type == "attention_full":
                            hidden_dim = params["hidden_dim"]
                            hd = params["head_dim"]
                            ms = params["max_seq_len"]
                            nkv = params["num_kv_heads"]
                            num_pllus = params["num_pllus"]
                            q_dim = params["q_dim"]
                            kv_dim = params["kv_dim"]
                            head_size = head_bytes(hd)
                            has_qkv_bias = params.get("has_qkv_bias", True)
                            l2 = L2Layout()
                            act_base_units = l2.attention_headbuf_base // 16
                            act_shard_units = l2.attention_headbuf_stride // 16

                            # q/k/v 投影阶段仍沿用 64 路分布式 matmul。
                            # 各自结束后用特殊 barrier marker 触发 runtime remap，
                            # 将 full vector 重排到 per-PLLU head buffer。
                            GemmOp.build(m=1, k=hidden_dim, n=q_dim, precision=2)
                            if has_qkv_bias:
                                BiasAddOp.build(bias_dim=q_dim, num_pllus=num_pllus)
                            BarrierHighOp.build(mask=ATTN_Q_HEAD_REMAP_MARKER)

                            GemmOp.build(m=1, k=hidden_dim, n=kv_dim, precision=2)
                            if has_qkv_bias:
                                BiasAddOp.build(bias_dim=kv_dim, num_pllus=num_pllus)
                            BarrierHighOp.build(mask=ATTN_K_HEAD_REMAP_MARKER)
                            load = InputLoadOp.build(
                                l2_offset=act_base_units + k_head_buf_offset(hd) // 16,
                                size=head_size,
                                base_sel=3,
                            )
                            load.attributes["use_pllu_shard_offset"] = _i32_attr(1)
                            load.attributes["shard_units"] = _i32_attr(act_shard_units)
                            # SWAP: InputLoadOp DMA 写入 DMA 半区,
                            # RoPE VEC 需要从计算半区读
                            SwapBufferHighOp.build()
                            rd = params.get("rope_dim", hd)
                            RopeOp.build(head_dim=hd, rope_dim=rd)
                            # Step 141: 不再插入 K RoPE 之后的 Swap. RoPE 在计算半区
                            # 原地改写 phys 0x8000, K KV-store 的内部 SWAP 已经把
                            # active_buf 翻回 K InputLoad 时的初始 parity, 直接 DMA
                            # 读 phys 0x8000 = K_h_rot. 多一个 Swap 会让 KV-store
                            # 读到 K_proj_local_shard 残值.
                            num_q_heads = params["num_heads"]
                            k_store = DmaStoreResultOp.build(
                                src_addr=0, dst_offset=0,
                                size=head_size, base_sel=1, kv_store=1,
                                num_active_pllus=num_q_heads)
                            _attach_kv_writer_ids(k_store, num_q_heads, nkv)

                            GemmOp.build(m=1, k=hidden_dim, n=kv_dim, precision=2)
                            if has_qkv_bias:
                                BiasAddOp.build(bias_dim=kv_dim, num_pllus=num_pllus)
                            BarrierHighOp.build(mask=ATTN_V_HEAD_REMAP_MARKER)
                            load = InputLoadOp.build(
                                l2_offset=act_base_units + v_head_buf_offset(hd) // 16,
                                size=head_size,
                                base_sel=3,
                            )
                            load.attributes["use_pllu_shard_offset"] = _i32_attr(1)
                            load.attributes["shard_units"] = _i32_attr(act_shard_units)
                            # Step 140: V InputLoad 写 DMA 半区, V DmaStoreResult 内部
                            # SWAP+DMA+SWAP 期望读 compute 半区 (V_h). 必须先 SwapBuffer
                            # 把 V_h 翻到 compute 半区. 同 _emit_attention_full_ops (Step 136).
                            SwapBufferHighOp.build()
                            v_store = DmaStoreResultOp.build(
                                src_addr=0, dst_offset=0,
                                size=head_size, base_sel=1, kv_store=2,
                                num_active_pllus=num_q_heads)
                            _attach_kv_writer_ids(v_store, num_q_heads, nkv)

                            load = InputLoadOp.build(
                                l2_offset=act_base_units + q_head_buf_offset(hd) // 16,
                                size=head_size,
                                base_sel=3,
                            )
                            load.attributes["use_pllu_shard_offset"] = _i32_attr(1)
                            load.attributes["shard_units"] = _i32_attr(act_shard_units)
                            # SWAP: InputLoadOp DMA 写入 DMA 半区,
                            # RoPE VEC 需要从计算半区读
                            SwapBufferHighOp.build()
                            RopeOp.build(head_dim=hd, rope_dim=rd)
                            # SWAP: 恢复原始 buffer 状态。
                            # Q 回到 DMA 半区, Q@K^T 用 _dma_visible_slot 读。
                            # 不恢复会导致后续残差/FFN 操作地址偏移。
                            SwapBufferHighOp.build()
                            GemmOp.build(
                                m=ms, k=hd, n=1, precision=2,
                                m_symbolic=2, dma_direction=2, dma_base_sel=1,
                                activation_source=0,
                            )
                            SoftmaxOp.build(length_symbolic=2)
                            GemmOp.build(
                                m=1, k=ms, n=hd, precision=2,
                                k_symbolic=2, dma_direction=2, dma_base_sel=1,
                                activation_source=1,
                            )
                            BarrierHighOp.build(mask=ATTN_OUTPUT_CONCAT_MARKER)
                    ir.Operation.create("pllu_high.halt")
                    ir.Operation.create("func.return")

    return pllu_module
