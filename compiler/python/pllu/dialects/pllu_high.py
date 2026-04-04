"""
PlluHigh Dialect Python wrapper — 20 个高级 op

每个 op 类提供：
  - OPERATION_NAME: 操作符完整名称字符串
  - build(**kwargs): 静态方法，使用 Operation.create() 构造 op
  - isa(op): 静态方法，检查 op 是否属于该类型
  - 属性 getter 静态方法（i32/str/float 三种类型）
"""

from mlir.ir import (
    Operation,
    IntegerAttr,
    IntegerType,
    StringAttr,
    FloatAttr,
    F32Type,
)


# ============================================================
# 公共辅助函数
# ============================================================

def _i32():
    """返回 i32 整数类型"""
    return IntegerType.get_signless(32)


def _i32_attr(val):
    """构造 i32 整数属性"""
    return IntegerAttr.get(_i32(), int(val))


def _str_attr(val):
    """构造字符串属性"""
    return StringAttr.get(str(val))


def _f32_attr(val):
    """构造 f32 浮点属性"""
    return FloatAttr.get(F32Type.get(), float(val))


def _get_i32(op, name, default=0):
    """从 op 属性中读取 i32 整数值，失败时返回 default"""
    try:
        return IntegerAttr(op.attributes[name]).value
    except (KeyError, IndexError):
        return default


def _get_str(op, name, default=""):
    """从 op 属性中读取字符串值，失败时返回 default"""
    try:
        return StringAttr(op.attributes[name]).value
    except (KeyError, IndexError):
        return default


def _get_f32(op, name, default=0.0):
    """从 op 属性中读取 f32 浮点值，失败时返回 default"""
    try:
        return FloatAttr(op.attributes[name]).value
    except (KeyError, IndexError):
        return default


# ============================================================
# 计算密集类（4个）
# ============================================================

class GemmOp:
    """通用矩阵乘法（General Matrix Multiply）

    m_symbolic/k_symbolic: 符号维度支持（0=静态, >0=运行时上界在寄存器 RN）
    用于动态维度 matmul（如 attention 中 seq_len 运行时变化）。
    """
    OPERATION_NAME = "pllu_high.gemm"

    @staticmethod
    def build(m, k, n, precision, m_symbolic=0, k_symbolic=0,
              dma_direction=0, dma_base_sel=0, activation_source=0):
        """构造 gemm op，precision: 0=W4A4, 1=W4A8, 2=FP16
        dma_direction/dma_base_sel: 动态循环内 DMA 方向与基地址选择（0=不使用）
        activation_source: 0=R9 activation buffer, 1=R5 current output
        """
        return Operation.create(
            GemmOp.OPERATION_NAME,
            attributes={
                "m": _i32_attr(m),
                "k": _i32_attr(k),
                "n": _i32_attr(n),
                "precision": _i32_attr(precision),
                "m_symbolic": _i32_attr(m_symbolic),
                "k_symbolic": _i32_attr(k_symbolic),
                "dma_direction": _i32_attr(dma_direction),
                "dma_base_sel": _i32_attr(dma_base_sel),
                "activation_source": _i32_attr(activation_source),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == GemmOp.OPERATION_NAME

    @staticmethod
    def m(op) -> int:
        return _get_i32(op, "m")

    @staticmethod
    def k(op) -> int:
        return _get_i32(op, "k")

    @staticmethod
    def n(op) -> int:
        return _get_i32(op, "n")

    @staticmethod
    def precision(op) -> int:
        return _get_i32(op, "precision")

    @staticmethod
    def m_symbolic(op) -> int:
        return _get_i32(op, "m_symbolic")

    @staticmethod
    def k_symbolic(op) -> int:
        return _get_i32(op, "k_symbolic")

    @staticmethod
    def dma_direction(op) -> int:
        """动态循环内 DMA 方向（0=不使用，与 KV cache 地址生成配合）"""
        return _get_i32(op, "dma_direction")

    @staticmethod
    def dma_base_sel(op) -> int:
        """动态循环内 DMA 基地址寄存器选择（0=不使用）"""
        return _get_i32(op, "dma_base_sel")

    @staticmethod
    def activation_source(op) -> int:
        """激活来源：0=R9 activation buffer, 1=R5 current output"""
        return _get_i32(op, "activation_source")


class AttentionOp:
    """Multi-Head Attention（支持 GQA）"""
    OPERATION_NAME = "pllu_high.attention"

    @staticmethod
    def build(num_heads, num_kv_heads, head_dim, max_seq_len, mode):
        """构造 attention op，mode 为字符串（decode/prefill）或整数"""
        # mode 可以是 str 也可以是 int，统一转 i32 存储
        return Operation.create(
            AttentionOp.OPERATION_NAME,
            attributes={
                "num_heads": _i32_attr(num_heads),
                "num_kv_heads": _i32_attr(num_kv_heads),
                "head_dim": _i32_attr(head_dim),
                "max_seq_len": _i32_attr(max_seq_len),
                "mode": _str_attr(str(mode)),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == AttentionOp.OPERATION_NAME

    @staticmethod
    def num_heads(op) -> int:
        return _get_i32(op, "num_heads")

    @staticmethod
    def num_kv_heads(op) -> int:
        return _get_i32(op, "num_kv_heads")

    @staticmethod
    def head_dim(op) -> int:
        return _get_i32(op, "head_dim")

    @staticmethod
    def max_seq_len(op) -> int:
        return _get_i32(op, "max_seq_len")

    @staticmethod
    def mode(op) -> str:
        return _get_str(op, "mode")


class FfnOp:
    """Feed-Forward Network（含 SwiGLU/GeLU 等激活）"""
    OPERATION_NAME = "pllu_high.ffn"

    @staticmethod
    def build(ffn_dim, activation, has_gate):
        """构造 ffn op，activation 为字符串（silu/gelu/relu）"""
        return Operation.create(
            FfnOp.OPERATION_NAME,
            attributes={
                "ffn_dim": _i32_attr(ffn_dim),
                "activation": _str_attr(activation),
                "has_gate": _i32_attr(has_gate),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == FfnOp.OPERATION_NAME

    @staticmethod
    def ffn_dim(op) -> int:
        return _get_i32(op, "ffn_dim")

    @staticmethod
    def activation(op) -> str:
        return _get_str(op, "activation")

    @staticmethod
    def has_gate(op) -> int:
        return _get_i32(op, "has_gate")


class MoeFfnOp:
    """Mixture of Experts FFN"""
    OPERATION_NAME = "pllu_high.moe_ffn"

    @staticmethod
    def build(num_experts, top_k, ffn_dim, activation):
        return Operation.create(
            MoeFfnOp.OPERATION_NAME,
            attributes={
                "num_experts": _i32_attr(num_experts),
                "top_k": _i32_attr(top_k),
                "ffn_dim": _i32_attr(ffn_dim),
                "activation": _str_attr(activation),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == MoeFfnOp.OPERATION_NAME

    @staticmethod
    def num_experts(op) -> int:
        return _get_i32(op, "num_experts")

    @staticmethod
    def top_k(op) -> int:
        return _get_i32(op, "top_k")

    @staticmethod
    def ffn_dim(op) -> int:
        return _get_i32(op, "ffn_dim")

    @staticmethod
    def activation(op) -> str:
        return _get_str(op, "activation")


# ============================================================
# 归一化类（2个）
# ============================================================

class LayerNormOp:
    """Layer Normalization（含 eps 浮点精度参数，可选 bias/beta）"""
    OPERATION_NAME = "pllu_high.layer_norm"

    @staticmethod
    def build(hidden_dim, eps, num_pllus, l2_temp_base, has_bias=0):
        """构造 layer_norm op，eps 为浮点数，has_bias=1 表示带 beta 偏置"""
        return Operation.create(
            LayerNormOp.OPERATION_NAME,
            attributes={
                "hidden_dim": _i32_attr(hidden_dim),
                "eps": _f32_attr(eps),
                "num_pllus": _i32_attr(num_pllus),
                "l2_temp_base": _i32_attr(l2_temp_base),
                "has_bias": _i32_attr(has_bias),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == LayerNormOp.OPERATION_NAME

    @staticmethod
    def hidden_dim(op) -> int:
        return _get_i32(op, "hidden_dim")

    @staticmethod
    def eps(op) -> float:
        return _get_f32(op, "eps")

    @staticmethod
    def num_pllus(op) -> int:
        return _get_i32(op, "num_pllus")

    @staticmethod
    def l2_temp_base(op) -> int:
        return _get_i32(op, "l2_temp_base")

    @staticmethod
    def has_bias(op) -> int:
        return _get_i32(op, "has_bias")


class RmsNormOp:
    """RMS Normalization（LLaMA 使用，无减均值步骤）"""
    OPERATION_NAME = "pllu_high.rms_norm"

    @staticmethod
    def build(hidden_dim, eps, num_pllus, l2_temp_base=0):
        """构造 rms_norm op，eps 为浮点数"""
        return Operation.create(
            RmsNormOp.OPERATION_NAME,
            attributes={
                "hidden_dim": _i32_attr(hidden_dim),
                "eps": _f32_attr(eps),
                "num_pllus": _i32_attr(num_pllus),
                "l2_temp_base": _i32_attr(l2_temp_base),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == RmsNormOp.OPERATION_NAME

    @staticmethod
    def hidden_dim(op) -> int:
        return _get_i32(op, "hidden_dim")

    @staticmethod
    def eps(op) -> float:
        return _get_f32(op, "eps")

    @staticmethod
    def num_pllus(op) -> int:
        return _get_i32(op, "num_pllus")

    @staticmethod
    def l2_temp_base(op) -> int:
        return _get_i32(op, "l2_temp_base")


# ============================================================
# 激活类（2个）
# ============================================================

class SoftmaxOp:
    """Softmax 激活

    length_symbolic: 动态长度支持（0=静态 8-lane reduce, >0=运行时长度在寄存器 RN）
    """
    OPERATION_NAME = "pllu_high.softmax"

    @staticmethod
    def build(length_symbolic=0):
        return Operation.create(
            SoftmaxOp.OPERATION_NAME,
            attributes={"length_symbolic": _i32_attr(length_symbolic)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == SoftmaxOp.OPERATION_NAME

    @staticmethod
    def length_symbolic(op) -> int:
        return _get_i32(op, "length_symbolic")


class ActivationOp:
    """通用激活函数（由 func_name 字符串指定）"""
    OPERATION_NAME = "pllu_high.activation"

    @staticmethod
    def build(func_name):
        """构造激活 op，func_name: silu/gelu/relu/sigmoid 等"""
        return Operation.create(
            ActivationOp.OPERATION_NAME,
            attributes={"func_name": _str_attr(func_name)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == ActivationOp.OPERATION_NAME

    @staticmethod
    def func_name(op) -> str:
        return _get_str(op, "func_name")


# ============================================================
# 逐元素类（3个）
# ============================================================

class ElementwiseOp:
    """逐元素操作（add/mul/div 等，由 op 字符串指定）"""
    OPERATION_NAME = "pllu_high.elementwise"

    @staticmethod
    def build(op_name):
        """构造 elementwise op，op_name: add/mul/sub/div 等"""
        return Operation.create(
            ElementwiseOp.OPERATION_NAME,
            attributes={"op": _str_attr(op_name)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == ElementwiseOp.OPERATION_NAME

    @staticmethod
    def op_name(op) -> str:
        return _get_str(op, "op")


class BiasAddOp:
    """显式 bias 广播加法。

    bias_dim 为全局 bias 长度，lowering 根据 num_pllus 切成 per-PLLU local slice，
    并通过参数表中的 bias offset 发起 DRAM→L1 DMA。
    """
    OPERATION_NAME = "pllu_high.bias_add"

    @staticmethod
    def build(bias_dim, num_pllus):
        return Operation.create(
            BiasAddOp.OPERATION_NAME,
            attributes={
                "bias_dim": _i32_attr(bias_dim),
                "num_pllus": _i32_attr(num_pllus),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == BiasAddOp.OPERATION_NAME

    @staticmethod
    def bias_dim(op) -> int:
        return _get_i32(op, "bias_dim")

    @staticmethod
    def num_pllus(op) -> int:
        return _get_i32(op, "num_pllus")


class RopeOp:
    """Rotary Position Embedding（RoPE）"""
    OPERATION_NAME = "pllu_high.rope"

    @staticmethod
    def build(head_dim, rope_dim):
        return Operation.create(
            RopeOp.OPERATION_NAME,
            attributes={
                "head_dim": _i32_attr(head_dim),
                "rope_dim": _i32_attr(rope_dim),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == RopeOp.OPERATION_NAME

    @staticmethod
    def head_dim(op) -> int:
        return _get_i32(op, "head_dim")

    @staticmethod
    def rope_dim(op) -> int:
        return _get_i32(op, "rope_dim")


# ============================================================
# 归约类（2个）
# ============================================================

class ReduceHighOp:
    """高级归约操作（op 字符串 + length 长度），避免与 pllu_low.ReduceOpOp 混淆"""
    OPERATION_NAME = "pllu_high.reduce"

    @staticmethod
    def build(op_name, length):
        """构造 reduce op，op_name: sum/max/argmax/prefix_scan"""
        return Operation.create(
            ReduceHighOp.OPERATION_NAME,
            attributes={
                "op": _str_attr(op_name),
                "length": _i32_attr(length),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == ReduceHighOp.OPERATION_NAME

    @staticmethod
    def op_name(op) -> str:
        return _get_str(op, "op")

    @staticmethod
    def length(op) -> int:
        return _get_i32(op, "length")


class TopkOp:
    """Top-K 采样（用于 LLM 输出层）"""
    OPERATION_NAME = "pllu_high.topk"

    @staticmethod
    def build(k):
        return Operation.create(
            TopkOp.OPERATION_NAME,
            attributes={"k": _i32_attr(k)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == TopkOp.OPERATION_NAME

    @staticmethod
    def k(op) -> int:
        return _get_i32(op, "k")


# ============================================================
# 数据移动类（4个）
# ============================================================

class DmaLoadHighOp:
    """高级 DMA 加载（L2 → L1，base_sel 指定基地址寄存器）"""
    OPERATION_NAME = "pllu_high.dma_load"

    @staticmethod
    def build(base_sel, direction):
        return Operation.create(
            DmaLoadHighOp.OPERATION_NAME,
            attributes={
                "base_sel": _i32_attr(base_sel),
                "direction": _i32_attr(direction),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == DmaLoadHighOp.OPERATION_NAME

    @staticmethod
    def base_sel(op) -> int:
        return _get_i32(op, "base_sel")

    @staticmethod
    def direction(op) -> int:
        return _get_i32(op, "direction")


class DmaStoreHighOp:
    """高级 DMA 存储（L1 → L2）"""
    OPERATION_NAME = "pllu_high.dma_store"

    @staticmethod
    def build(base_sel, direction):
        return Operation.create(
            DmaStoreHighOp.OPERATION_NAME,
            attributes={
                "base_sel": _i32_attr(base_sel),
                "direction": _i32_attr(direction),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == DmaStoreHighOp.OPERATION_NAME

    @staticmethod
    def base_sel(op) -> int:
        return _get_i32(op, "base_sel")

    @staticmethod
    def direction(op) -> int:
        return _get_i32(op, "direction")


class AllGatherOp:
    """All-Gather 集合通信（多 PLLU 数据聚合）"""
    OPERATION_NAME = "pllu_high.all_gather"

    @staticmethod
    def build(num_pllus, l2_temp_base):
        return Operation.create(
            AllGatherOp.OPERATION_NAME,
            attributes={
                "num_pllus": _i32_attr(num_pllus),
                "l2_temp_base": _i32_attr(l2_temp_base),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == AllGatherOp.OPERATION_NAME

    @staticmethod
    def num_pllus(op) -> int:
        return _get_i32(op, "num_pllus")

    @staticmethod
    def l2_temp_base(op) -> int:
        return _get_i32(op, "l2_temp_base")


class SwapBufferHighOp:
    """高级双缓冲交换，无属性"""
    OPERATION_NAME = "pllu_high.swap_buffer"

    @staticmethod
    def build():
        return Operation.create(SwapBufferHighOp.OPERATION_NAME)

    @staticmethod
    def isa(op):
        return str(op.name) == SwapBufferHighOp.OPERATION_NAME


# ============================================================
# 控制类（4个）
# ============================================================

class BarrierHighOp:
    """高级 Barrier 同步（mask 指定参与 PLLU 集合）"""
    OPERATION_NAME = "pllu_high.barrier"

    @staticmethod
    def build(mask):
        return Operation.create(
            BarrierHighOp.OPERATION_NAME,
            attributes={"mask": _i32_attr(mask)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == BarrierHighOp.OPERATION_NAME

    @staticmethod
    def mask(op) -> int:
        return _get_i32(op, "mask")


class LayerLoopOp:
    """层循环控制（自主执行 num_layers 层，不需 RISC-V 介入）"""
    OPERATION_NAME = "pllu_high.layer_loop"

    @staticmethod
    def build(num_layers):
        return Operation.create(
            LayerLoopOp.OPERATION_NAME,
            attributes={"num_layers": _i32_attr(num_layers)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == LayerLoopOp.OPERATION_NAME

    @staticmethod
    def num_layers(op) -> int:
        return _get_i32(op, "num_layers")


class CondBranchOp:
    """条件分支: 满足条件则跳过后续 skip_count 条 PlluLow 指令

    condition 格式:
      "pllu_active_lt N"  — R1 < N 时活跃（不跳），R1 >= N 跳过
      "pllu_mod N == V"   — R1 % N == V 时活跃（不跳），否则跳过

    skip_count: lowering 后跳过的 PlluLow 指令数。
      若为 0，由 lowering pass 根据后续 op 自动计算（预留）。
    """
    OPERATION_NAME = "pllu_high.cond_branch"

    @staticmethod
    def build(condition, skip_count=0):
        return Operation.create(
            CondBranchOp.OPERATION_NAME,
            attributes={
                "condition": _str_attr(condition),
                "skip_count": _i32_attr(skip_count),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == CondBranchOp.OPERATION_NAME

    @staticmethod
    def condition(op) -> str:
        return _get_str(op, "condition")

    @staticmethod
    def skip_count(op) -> int:
        return _get_i32(op, "skip_count", 0)


class QuantizeOp:
    """量化操作（quant_type + scale_type 双字符串属性）"""
    OPERATION_NAME = "pllu_high.quantize"

    @staticmethod
    def build(quant_type, scale_type):
        """构造 quantize op，quant_type: w4a4/w4a8/fp16, scale_type: per_channel/per_tensor"""
        return Operation.create(
            QuantizeOp.OPERATION_NAME,
            attributes={
                "quant_type": _str_attr(quant_type),
                "scale_type": _str_attr(scale_type),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == QuantizeOp.OPERATION_NAME

    @staticmethod
    def quant_type(op) -> str:
        return _get_str(op, "quant_type")

    @staticmethod
    def scale_type(op) -> str:
        return _get_str(op, "scale_type")


# ============================================================
# 分块与 DMA 类（8个）— lowering pipeline 新增
# ============================================================

class TileLoopOp:
    """通用分块循环（dim 标识维度: "k"/"m"）"""
    OPERATION_NAME = "pllu_high.tile_loop"

    @staticmethod
    def build(dim, count, tile_size, remainder):
        return Operation.create(
            TileLoopOp.OPERATION_NAME,
            attributes={
                "dim": _str_attr(dim),
                "count": _i32_attr(count),
                "tile_size": _i32_attr(tile_size),
                "remainder": _i32_attr(remainder),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == TileLoopOp.OPERATION_NAME

    @staticmethod
    def dim(op) -> str:
        return _get_str(op, "dim")

    @staticmethod
    def count(op) -> int:
        return _get_i32(op, "count")

    @staticmethod
    def tile_size(op) -> int:
        return _get_i32(op, "tile_size")

    @staticmethod
    def remainder(op) -> int:
        return _get_i32(op, "remainder")


class TileLoopEndOp:
    """分块循环结束标记（与 TileLoopOp 配对）"""
    OPERATION_NAME = "pllu_high.tile_loop_end"

    @staticmethod
    def build(dim):
        return Operation.create(
            TileLoopEndOp.OPERATION_NAME,
            attributes={"dim": _str_attr(dim)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == TileLoopEndOp.OPERATION_NAME

    @staticmethod
    def dim(op) -> str:
        return _get_str(op, "dim")


class TiledGemmOp:
    """单 tile 的矩阵乘法（含分块上下文信息）"""
    OPERATION_NAME = "pllu_high.tiled_gemm"

    @staticmethod
    def build(m_offset, k_offset, m_size, k_size, precision,
              is_first_k, is_last_k, proj_idx=0, activation_source=0):
        return Operation.create(
            TiledGemmOp.OPERATION_NAME,
            attributes={
                "m_offset": _i32_attr(m_offset),
                "k_offset": _i32_attr(k_offset),
                "m_size": _i32_attr(m_size),
                "k_size": _i32_attr(k_size),
                "precision": _i32_attr(precision),
                "is_first_k": _i32_attr(is_first_k),
                "is_last_k": _i32_attr(is_last_k),
                "proj_idx": _i32_attr(proj_idx),
                "activation_source": _i32_attr(activation_source),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == TiledGemmOp.OPERATION_NAME

    @staticmethod
    def m_offset(op) -> int:
        return _get_i32(op, "m_offset")

    @staticmethod
    def k_offset(op) -> int:
        return _get_i32(op, "k_offset")

    @staticmethod
    def m_size(op) -> int:
        return _get_i32(op, "m_size")

    @staticmethod
    def k_size(op) -> int:
        return _get_i32(op, "k_size")

    @staticmethod
    def precision(op) -> int:
        return _get_i32(op, "precision")

    @staticmethod
    def is_first_k(op) -> int:
        return _get_i32(op, "is_first_k")

    @staticmethod
    def is_last_k(op) -> int:
        return _get_i32(op, "is_last_k")

    @staticmethod
    def proj_idx(op) -> int:
        return _get_i32(op, "proj_idx")

    @staticmethod
    def activation_source(op) -> int:
        return _get_i32(op, "activation_source")


class StoreTileResultOp:
    """M 块结果写回（M 循环中每块计算完成后写回中间结果）"""
    OPERATION_NAME = "pllu_high.store_tile_result"

    @staticmethod
    def build(m_offset, size):
        return Operation.create(
            StoreTileResultOp.OPERATION_NAME,
            attributes={
                "m_offset": _i32_attr(m_offset),
                "size": _i32_attr(size),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == StoreTileResultOp.OPERATION_NAME

    @staticmethod
    def m_offset(op) -> int:
        return _get_i32(op, "m_offset")

    @staticmethod
    def size(op) -> int:
        return _get_i32(op, "size")


class DmaLoadWeightOp:
    """权重 DMA 加载（DRAM→L1，同步等待版本）"""
    OPERATION_NAME = "pllu_high.dma_load_weight"

    @staticmethod
    def build(src_offset, dst_addr, size, base_sel):
        return Operation.create(
            DmaLoadWeightOp.OPERATION_NAME,
            attributes={
                "src_offset": _i32_attr(src_offset),
                "dst_addr": _i32_attr(dst_addr),
                "size": _i32_attr(size),
                "base_sel": _i32_attr(base_sel),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == DmaLoadWeightOp.OPERATION_NAME

    @staticmethod
    def src_offset(op) -> int:
        return _get_i32(op, "src_offset")

    @staticmethod
    def dst_addr(op) -> int:
        return _get_i32(op, "dst_addr")

    @staticmethod
    def size(op) -> int:
        return _get_i32(op, "size")

    @staticmethod
    def base_sel(op) -> int:
        return _get_i32(op, "base_sel")


class DmaPrefetchHighOp:
    """权重 DMA 异步预取（写入非活跃半区）"""
    OPERATION_NAME = "pllu_high.dma_prefetch"

    @staticmethod
    def build(src_offset, dst_addr, size, base_sel):
        return Operation.create(
            DmaPrefetchHighOp.OPERATION_NAME,
            attributes={
                "src_offset": _i32_attr(src_offset),
                "dst_addr": _i32_attr(dst_addr),
                "size": _i32_attr(size),
                "base_sel": _i32_attr(base_sel),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == DmaPrefetchHighOp.OPERATION_NAME

    @staticmethod
    def src_offset(op) -> int:
        return _get_i32(op, "src_offset")

    @staticmethod
    def dst_addr(op) -> int:
        return _get_i32(op, "dst_addr")

    @staticmethod
    def size(op) -> int:
        return _get_i32(op, "size")

    @staticmethod
    def base_sel(op) -> int:
        return _get_i32(op, "base_sel")


class DmaWaitHighOp:
    """高级 DMA 等待完成，无属性"""
    OPERATION_NAME = "pllu_high.dma_wait_high"

    @staticmethod
    def build():
        return Operation.create(DmaWaitHighOp.OPERATION_NAME)

    @staticmethod
    def isa(op):
        return str(op.name) == DmaWaitHighOp.OPERATION_NAME


class DmaStoreResultOp:
    """结果 DMA 写回（L1→L2/DRAM）"""
    OPERATION_NAME = "pllu_high.dma_store_result"

    @staticmethod
    def build(src_addr, dst_offset, size, base_sel, kv_store=0,
              num_active_pllus=0):
        """构造 dma_store_result op
        kv_store: 0=普通写回, 1=K-cache store, 2=V-cache store
        num_active_pllus: >0 时仅 pllu_id < N 的 PLLU 执行 KV store
        """
        return Operation.create(
            DmaStoreResultOp.OPERATION_NAME,
            attributes={
                "src_addr": _i32_attr(src_addr),
                "dst_offset": _i32_attr(dst_offset),
                "size": _i32_attr(size),
                "base_sel": _i32_attr(base_sel),
                "kv_store": _i32_attr(kv_store),
                "num_active_pllus": _i32_attr(num_active_pllus),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == DmaStoreResultOp.OPERATION_NAME

    @staticmethod
    def src_addr(op) -> int:
        return _get_i32(op, "src_addr")

    @staticmethod
    def dst_offset(op) -> int:
        return _get_i32(op, "dst_offset")

    @staticmethod
    def size(op) -> int:
        return _get_i32(op, "size")

    @staticmethod
    def base_sel(op) -> int:
        return _get_i32(op, "base_sel")

    @staticmethod
    def kv_store(op) -> int:
        """KV cache store 类型：0=普通写回, 1=K-cache store, 2=V-cache store"""
        return _get_i32(op, "kv_store")


class InputLoadOp:
    """L2→L1 输入向量加载 (per K-tile, 用于分布式 matmul)"""
    OPERATION_NAME = "pllu_high.input_load"

    @staticmethod
    def build(l2_offset, size, kv_read=0, base_sel=3, dst_addr=None):
        """构造 input_load op
        kv_read: 0=普通输入加载, 1=K-cache read, 2=V-cache read
        base_sel: kv_read=0 时使用的 DMA 基址；默认 3=L2_DIRECT
        dst_addr: L1 目标字节地址；0 表示使用默认 output_start
        """
        attrs = {
            "l2_offset": _i32_attr(l2_offset),
            "size": _i32_attr(size),
            "kv_read": _i32_attr(kv_read),
            "base_sel": _i32_attr(base_sel),
        }
        if dst_addr is not None:
            attrs["dst_addr"] = _i32_attr(dst_addr)
        return Operation.create(InputLoadOp.OPERATION_NAME, attributes=attrs)

    @staticmethod
    def isa(op):
        return str(op.name) == InputLoadOp.OPERATION_NAME

    @staticmethod
    def l2_offset(op) -> int:
        return _get_i32(op, "l2_offset")

    @staticmethod
    def size(op) -> int:
        return _get_i32(op, "size")

    @staticmethod
    def kv_read(op) -> int:
        """KV cache read 类型：0=普通输入加载, 1=K-cache read, 2=V-cache read"""
        return _get_i32(op, "kv_read")

    @staticmethod
    def base_sel(op) -> int:
        """普通输入加载时使用的 DMA 基地址选择。"""
        return _get_i32(op, "base_sel", 3)

    @staticmethod
    def dst_addr(op) -> int:
        """L1 目标字节地址；0 表示使用默认 output_start。"""
        return _get_i32(op, "dst_addr", 0)


# ============================================================
# 全局映射表
# ============================================================

ALL_OPS = {cls.OPERATION_NAME: cls for cls in [
    # 计算密集
    GemmOp,
    AttentionOp,
    FfnOp,
    MoeFfnOp,
    # 归一化
    LayerNormOp,
    RmsNormOp,
    # 激活
    SoftmaxOp,
    ActivationOp,
    # 逐元素
    ElementwiseOp,
    BiasAddOp,
    RopeOp,
    # 归约
    ReduceHighOp,
    TopkOp,
    # 数据移动
    DmaLoadHighOp,
    DmaStoreHighOp,
    AllGatherOp,
    SwapBufferHighOp,
    # 控制
    BarrierHighOp,
    LayerLoopOp,
    CondBranchOp,
    QuantizeOp,
    # 分块与 DMA（lowering pipeline 新增）
    TileLoopOp,
    TileLoopEndOp,
    TiledGemmOp,
    StoreTileResultOp,
    DmaLoadWeightOp,
    DmaPrefetchHighOp,
    DmaWaitHighOp,
    DmaStoreResultOp,
    InputLoadOp,
]}
