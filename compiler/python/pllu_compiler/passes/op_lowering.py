"""Pass 5: OpLowering — PlluHigh ops → PlluLow ops 1:1 映射

输入: 完全展开的 PlluHigh Module (含 DMA/tile_loop 等)
输出: PlluLow Module

此 pass 是纯机械翻译，所有分块/地址/DMA 决策已由前 4 个 pass 完成。
每个 PlluHigh op 映射为一条或多条 PlluLow ops。

寄存器约定:
  R3  = 参数表基地址 (0x3F00, RISC-V 启动时预设)
  R4  = VEC scratch 地址 (activation_start + 16) / 16
  R5  = 主数据指针 (output_start / 16, 默认 0)
  R6  = 残差缓冲地址 (activation_start / 16)
  R7  = DMA 源偏移 (从参数表加载, 循环内 add_r 递增)
  R8  = MAC 权重 L1 地址 / DMA 目标
  R9  = MAC 激活 L1 地址 = output_buf
  R12 = DMA step / mac_set_scale 地址 (时间分离复用)

参考: hardware_spec.md §4.5 (PlluHigh op 语义), §5.7b (PlluLow 指令编码)
"""
import sys
from mlir.ir import Module, InsertionPoint, IntegerAttr, IntegerType, Location

from pllu.dialects import pllu_high as hi
from pllu.dialects import pllu_low as lo
from pllu_compiler.core.l1_layout import ParamTableLayout, L1Layout, MAC_K_WIDTH


def _i32_attr(val):
    return IntegerAttr.get(IntegerType.get_signless(32), int(val))


def _get_i32(op, name, default=0):
    try:
        return IntegerAttr(op.attributes[name]).value
    except (KeyError, IndexError):
        return default


def _get_l1(op, name, default=0):
    """读取 op 的 l1.* 属性（由 L1Allocation pass 附加）"""
    return _get_i32(op, f"l1.{name}", default)


# ============================================================
# 常量映射表
# ============================================================

# 精度 → mac_config imm 基值
_PRECISION_TO_MAC_IMM = {0: 0, 1: 1, 2: 2}  # W4A4/W4A8/FP16

# 逐元素 op → VEC_OP op_code (imm[3:0])
# 来源: hardware_spec.md §3.3, opcode 3 保留 (无硬件除法器)
_ELEM_OP_CODE = {
    "add": 0,
    "sub": 1,
    "mul": 2,
    # 3 = 保留 (DIV, 用 LUT reciprocal + MUL 替代)
    "max": 4,
    "min": 5,
    "abs": 6,
    "neg": 7,
    "select": 8,
    "gather": 9,
    "scatter": 10,
    "clamp": 11,
    "cast_i4_f16": 12,
    "cast_f16_i4": 13,
    "scale": 14,
}

# L1 布局常量 (用于 init 序列和 RMSNorm)
_LAYOUT = L1Layout()

# reduce_op 编码: imm[2:0]=op_code
_REDUCE_OP_CODE = {
    "sum": 0,
    "max": 1,
    "argmax": 2,
    "prefix_scan": 3,
}

# 激活函数 → LUT 基址寄存器
_LUT_SLOT = {
    "gelu": 9,
    "silu": 9,
    "sigmoid": 9,
    "tanh": 9,
    "exp": 9,
    "reciprocal": 9,
    "rsqrt": 9,
}


def _encode_reduce_imm(op_name: str, length: int) -> int:
    """将 reduce op 名称和长度编码为 imm 字段
    imm[2:0] = op_code, imm[6:3] = length
    """
    op_code = _REDUCE_OP_CODE.get(op_name, 0)
    return (op_code & 0x7) | ((length & 0xF) << 3)


# ============================================================
# 单 op lowering 函数
# ============================================================

def _lower_tiled_gemm(op, ip):
    """TiledGemmOp → 参数表读取 + MAC 配置 + MAC 启动

    三种变体 (由 is_first_k / is_last_k 决定):
    - prologue (is_first_k=1): load_l1 从参数表读 DRAM 偏移和 step，设 R8/R9
    - loop body (is_first_k=0, is_last_k=0): 仅 MAC 累加
    - epilogue (is_last_k=1): MAC dequant + mac_set_scale

    mac_config imm 编码:
      [1:0] = precision (0=W4A4, 1=W4A8, 2=FP16)
      [2]   = accumulate (1 = 续累加，非首块)
      [4]   = dequant (1 = 输出 FP16，末块)
    """
    precision = hi.TiledGemmOp.precision(op)
    is_first_k = hi.TiledGemmOp.is_first_k(op)
    is_last_k = hi.TiledGemmOp.is_last_k(op)
    k_size = hi.TiledGemmOp.k_size(op)
    proj_idx = hi.TiledGemmOp.proj_idx(op)
    weight_addr = _get_l1(op, "weight_addr")
    act_addr = _get_l1(op, "activation_addr")

    mac_imm = _PRECISION_TO_MAC_IMM.get(precision, 0)
    if not is_first_k:
        mac_imm |= (1 << 2)   # 续累加
    if is_last_k:
        mac_imm |= (1 << 4)   # dequant 输出

    with ip:
        if is_first_k:
            # Prologue: 从参数表读投影自身 DRAM 偏移和 step
            weight_offset_slot = ParamTableLayout.slot_index(
                ParamTableLayout.WEIGHT_OFFSET_BASE, proj_idx)
            step_slot = ParamTableLayout.slot_index(
                ParamTableLayout.STEP_UNITS_BASE, proj_idx)
            lo.LoadL1Op.build(7, 3, weight_offset_slot)   # R7 = 投影 DRAM 基偏移
            lo.AddROp.build(7, 7, 11)                      # R7 += R11 (M-tile 偏移)
            lo.LoadL1Op.build(12, 3, step_slot)            # R12 = step

        lo.MacConfigOp.build(mac_imm)

        if is_last_k:
            # Epilogue: dequant — R12 覆盖为 scale 地址
            lo.LoadImmOp.build(12, 0)  # R12 = scale addr (覆盖 step)
            lo.MacSetScaleOp.build(12)

        # k_size 是原始 K 维度，MAC 每步处理 MAC_K_WIDTH=8 个元素
        mac_k_steps = k_size // MAC_K_WIDTH
        lo.MacStartOp.build(8, 9, mac_k_steps)


def _lower_tile_loop(op, ip):
    """TileLoopOp → loop_start (+ M-loop 初始化)

    M-loop (dim="m"): 在 loop_start 前重置 R11=0 (M-tile DRAM 偏移累加器)
    K-loop (dim="k"): 仅 loop_start
    """
    count = hi.TileLoopOp.count(op)
    dim = hi.TileLoopOp.dim(op)
    with ip:
        if dim == "m":
            lo.LoadImmOp.build(11, 0)  # R11 = 0 (重置 M-tile 偏移)
        lo.LoopStartOp.build(count)


def _lower_tile_loop_end(op, ip):
    """TileLoopEndOp → loop_end (+ M-loop 偏移推进 + readback)

    M-loop (dim="m"):
      loop_end 前: R11 += M-tile stride (从参数表加载)
      loop_end 后: DMA(L2→L1) readback 全部 M-tile 结果到 L1[output_start]
                   并重置 R13 = 初始 L2 输出位置 (由 R14 保存)
    K-loop (dim="k"): 仅 loop_end
    """
    dim = hi.TileLoopEndOp.dim(op)
    with ip:
        if dim == "m":
            # 推进 M-tile DRAM 偏移: R11 += m_tile_stride (从参数表加载)
            proj_idx = _get_i32(op, "proj_idx", 0)
            m_stride_slot = ParamTableLayout.slot_index(
                ParamTableLayout.M_TILE_STRIDE_BASE, proj_idx)
            lo.LoadL1Op.build(10, 3, m_stride_slot)  # R10 = m_tile_stride
            lo.AddROp.build(11, 11, 10)               # R11 += stride
        lo.LoopEndOp.build()
        if dim == "m":
            # Readback: DMA(L2→L1) 全部 M-tile 结果回到 L1[output_start]
            # R13 现在指向写入区末尾, R14 保存着初始 L2 输出位置
            # 先用 R14 → R13 (恢复起始位置作为 DMA src)
            # readback_elems 从 op 属性获取
            readback_elems = _get_i32(op, "readback_elems", 0)
            if readback_elems > 0:
                readback_bytes = readback_elems * 2  # FP16
                length_units = max(1, readback_bytes // 16)
                direction = 2  # L2 → L1
                dma_imm = (length_units & 0x3FF) | ((direction & 0x3) << 12)
                output_addr = _LAYOUT.output_start
                lo.LoadImmOp.build(3, output_addr >> 4)  # R3 = L1 dst
                lo.DmaReqOp.build(14, 3, dma_imm)  # src=R14(L2 base), dst=R3(L1)
                lo.DmaWaitOp.build()
                # 恢复 R13 = R14 (重置写入位置)
                lo.AddROp.build(13, 14, 0)  # R13 = R14 + R0(=0)


def _lower_dma_load_weight(op, ip):
    """DmaLoadWeightOp → dma_req (使用 R7 和 R4)

    R7 已由 TiledGemmOp prologue 通过 load_l1 从参数表加载 DRAM 偏移。
    R4 由 pass 初始化设定为 L1 权重目标地址。

    dma_req imm 编码: [9:0]=length_units, [11:10]=base_sel, [13:12]=direction
    """
    size = hi.DmaLoadWeightOp.size(op)
    base_sel = hi.DmaLoadWeightOp.base_sel(op)
    length_units = max(1, size // 16)  # DMA 长度单位为 16B
    direction = 0  # DRAM → L1
    dma_imm = (length_units & 0x3FF) | ((base_sel & 0x3) << 10) | ((direction & 0x3) << 12)
    with ip:
        lo.DmaReqOp.build(7, 8, dma_imm)  # R7=src, R8=dst (权重L1地址)


def _lower_dma_prefetch(op, ip):
    """DmaPrefetchHighOp → add_r R7 偏移递增 + dma_req

    循环体/epilogue 中使用：先 R7 += R12 (step)，再发起 DMA。
    R7 = DMA 源偏移 (寄存器)，R4 = L1 权重目标 (寄存器)，R12 = step (寄存器)。
    """
    size = hi.DmaPrefetchHighOp.size(op)
    base_sel = hi.DmaPrefetchHighOp.base_sel(op)
    length_units = max(1, size // 16)
    direction = 0  # DRAM → L1
    dma_imm = (length_units & 0x3FF) | ((base_sel & 0x3) << 10) | ((direction & 0x3) << 12)
    with ip:
        lo.AddROp.build(7, 7, 12)    # R7 += R12 (DMA 偏移递增)
        lo.DmaReqOp.build(7, 8, dma_imm)  # R7=src, R8=dst (权重L1地址)


def _lower_input_load(op, ip):
    """InputLoadOp → DMA_REQ (L2→L1)

    src = L2 输入地址 (R10), dst = L1 activation 区 (R9)
    direction = 2 (L2→L1)
    """
    size = hi.InputLoadOp.size(op)
    length_units = max(1, size // 16)
    direction = 2  # L2→L1
    dma_imm = (length_units & 0x3FF) | ((direction & 0x3) << 12)
    with ip:
        lo.DmaReqOp.build(10, 9, dma_imm)  # src=R10(L2 input), dst=R9(activation)
        lo.DmaWaitOp.build()


def _lower_dma_store_result(op, ip):
    """DmaStoreResultOp → load_imm(src) + load_imm(dst) + dma_req + dma_wait"""
    src_addr = hi.DmaStoreResultOp.src_addr(op)
    dst_offset = hi.DmaStoreResultOp.dst_offset(op)
    size = hi.DmaStoreResultOp.size(op)
    base_sel = hi.DmaStoreResultOp.base_sel(op)
    length_units = max(1, size // 16)
    direction = 1  # L1 → L2
    dma_imm = (length_units & 0x3FF) | ((base_sel & 0x3) << 10) | ((direction & 0x3) << 12)
    with ip:
        lo.LoadImmOp.build(3, src_addr >> 4)
        lo.LoadImmOp.build(4, dst_offset)
        lo.DmaReqOp.build(3, 4, dma_imm)
        lo.DmaWaitOp.build()


def _lower_store_tile_result(op, ip):
    """StoreTileResultOp → L1→L2 DMA 写回当前 M 块结果

    R13 = per-PLLU L2 输出基地址 (由推理驱动预设)
    每次写 m_tile (8) 个 FP16 元素到 L2[R13]，然后 R13 += 1 unit
    """
    src_addr = _get_l1(op, "src_addr")
    size = hi.StoreTileResultOp.size(op) * 2  # FP16 = 2 bytes per element
    length_units = max(1, size // 16)
    direction = 2  # L1 → L2 (direction=2 for L2 writes)
    dma_imm = (length_units & 0x3FF) | ((direction & 0x3) << 12)
    with ip:
        lo.LoadImmOp.build(3, src_addr >> 4)  # R3 = L1 output_start
        lo.DmaReqOp.build(3, 13, dma_imm)     # src=R3(L1), dst=R13(L2 output)
        lo.DmaWaitOp.build()
        # R13 += length_units (推进 L2 输出写入位置)
        lo.LoadImmOp.build(4, length_units)
        lo.AddROp.build(13, 13, 4)


def _lower_elementwise(op, ip):
    """ElementwiseOp → vec_op

    寄存器约定: R5=dst=src1, R6=src2 (in-place 操作)
    注: R3 被参数表基地址占用，不能用于 VEC_OP。
         大部分 elementwise 是残差加法 (x + residual)，
         src1 = 当前数据(R5), src2 = 残差(R6)。
    """
    elem_op = hi.ElementwiseOp.op_name(op)
    op_code = _ELEM_OP_CODE.get(elem_op, 0)
    with ip:
        lo.VecOpOp.build(5, 5, 6, op_code)


def _lower_activation(op, ip):
    """ActivationOp → set_lut + lut_exec"""
    func_name = hi.ActivationOp.func_name(op)
    lut_slot = _LUT_SLOT.get(func_name, 9)
    with ip:
        lo.SetLutOp.build(lut_slot, 256)
        lo.LutExecOp.build(10, 5, 8)


def _lower_barrier(op, ip):
    """BarrierHighOp → barrier"""
    mask = hi.BarrierHighOp.mask(op)
    with ip:
        lo.BarrierOp.build(mask)


def _lower_reduce(op, ip):
    """ReduceHighOp → reduce_op

    imm 编码: [2:0]=op_code, [6:3]=length
    """
    reduce_op_name = hi.ReduceHighOp.op_name(op)  # getter 是 op_name
    length = hi.ReduceHighOp.length(op)
    reduce_imm = _encode_reduce_imm(reduce_op_name, length)
    with ip:
        lo.ReduceOpOp.build(6, 5, reduce_imm)


def _lower_layer_loop(op, ip):
    """LayerLoopOp → loop_start

    loop_end 由 program_assembler 在 IR 末尾添加。
    """
    num_layers = hi.LayerLoopOp.num_layers(op)
    with ip:
        lo.LoopStartOp.build(num_layers)


def _lower_softmax(op, ip):
    """SoftmaxOp → reduce_max + exp(LUT) + reduce_sum + reciprocal(LUT) + mul

    5 步展开:
      1. reduce_max → R6
      2. set_lut(exp) + lut_exec → R10 = exp(x - max)
      3. reduce_sum(R10) → R6
      4. set_lut(recip) + lut_exec → R11 = 1/sum
      5. vec_mul(R10, R11) → R5 = softmax
    """
    reduce_max_imm = _encode_reduce_imm("max", 8)
    reduce_sum_imm = _encode_reduce_imm("sum", 8)
    with ip:
        lo.ReduceOpOp.build(6, 5, reduce_max_imm)
        lo.SetLutOp.build(9, 256)
        lo.LutExecOp.build(10, 5, 8)
        lo.ReduceOpOp.build(6, 10, reduce_sum_imm)
        lo.SetLutOp.build(9, 256)
        lo.LutExecOp.build(11, 6, 8)
        lo.VecOpOp.build(5, 10, 11, 2)  # MUL op_code=2


def _lower_rms_norm(op, ip):
    """RmsNormOp → 残差保存 + x² + sum + store_l1 + rsqrt(LUT) + scale

    RMSNorm: x / sqrt(mean(x²) + eps) × γ
    7 步展开:
      1. vec_max(x, x) → R6  (残差保存: max(x,x) = x, 拷贝到残差区)
      2. vec_mul(x, x) → R4  (x² 写到 scratch 区, 不覆盖原始 x)
      3. reduce_sum(R4) → R11 (标量 sum(x²) 存入寄存器)
      4. store_l1 R11 → scratch (将标量从寄存器写回 L1 供 LUT 读取)
      5. set_lut(rsqrt) + lut_exec → R4 = rsqrt(sum(x²))
      6. vec_scale(R6, R4) → R5 (原始 x × rsqrt, SCALE 广播乘)

    寄存器:
      R4 = scratch VEC 地址 (init 设定)
      R5 = 主数据 (输入/输出)
      R6 = 残差缓冲 (init 设定, elementwise add 读取)
      R11 = reduce 标量暂存
    """
    reduce_sum_imm = _encode_reduce_imm("sum", 8)
    # STORE_L1 imm: 将 R4 的 VEC 地址空间映射到 STORE_L1 word 地址空间
    # VEC: L1[R4 * 16], STORE_L1: L1[(R4 + imm) * 2]
    # 要求: R4*16 = (R4+imm)*2 → imm = R4*7
    scratch_vec = (_LAYOUT.activation_start + 16) >> 4
    store_l1_imm = scratch_vec * 7
    with ip:
        lo.VecOpOp.build(6, 5, 5, 4)          # R6 = max(x, x) = x (残差拷贝)
        lo.VecOpOp.build(4, 5, 5, 2)           # R4 area = x² (MUL)
        lo.ReduceOpOp.build(11, 4, reduce_sum_imm)  # R11 = sum(x²)
        lo.StoreL1Op.build(11, 4, store_l1_imm)  # L1[scratch] = R11
        lo.SetLutOp.build(9, 256)              # 加载 rsqrt LUT
        lo.LutExecOp.build(4, 4, 1)            # R4 area[0] = rsqrt(sum(x²))
        lo.VecOpOp.build(5, 6, 4, 14)          # R5 = x × rsqrt (SCALE 广播乘)


def _lower_layer_norm(op, ip):
    """LayerNormOp → reduce(sum) + sub + mul(square) + reduce(sum,var) + mul(scale)

    LayerNorm: (x - mean) / sqrt(var + eps) × γ
    5 步展开:
      1. reduce_sum → R6 (局部 sum for mean)
      2. vec_sub(x, mean) → R5
      3. vec_mul(R5, R5) → R7 = (x - mean)²
      4. reduce_sum(R7) → R8 (variance)
      5. vec_mul(R5, R8) → R5 (归一化，简化实现)
    """
    reduce_sum_imm = _encode_reduce_imm("sum", 8)
    with ip:
        lo.ReduceOpOp.build(6, 5, reduce_sum_imm)  # R6 = sum(R5) for mean
        lo.VecOpOp.build(5, 5, 6, 1)               # R5 = R5 - R6 (SUB)
        lo.VecOpOp.build(7, 5, 5, 2)               # R7 = R5 * R5
        lo.ReduceOpOp.build(8, 7, reduce_sum_imm)  # R8 = sum(R7)
        lo.VecOpOp.build(5, 5, 8, 2)               # R5 = R5 * R8 (scale)


def _lower_rope(op, ip):
    """RopeOp → 从 L2 加载 cos/sin + 旋转变换

    x_new = x * cos - x_rot * sin
    6 条指令:
      1. load_imm R9 = 0（L2 偏移）
      2. l2_load_v R10 = cos
      3. l2_load_v R11 = sin
      4. vec_mul R12 = x * cos
      5. vec_mul R13 = x * sin
      6. vec_sub R5 = R12 - R13
    """
    with ip:
        lo.LoadImmOp.build(9, 0)
        lo.L2LoadVOp.build(10, 9, 0)   # cos
        lo.L2LoadVOp.build(11, 9, 1)   # sin
        lo.VecOpOp.build(12, 5, 10, 2)  # x * cos (MUL)
        lo.VecOpOp.build(13, 5, 11, 2)  # x * sin (MUL)
        lo.VecOpOp.build(5, 12, 13, 1)  # x*cos - x*sin (SUB)


# ============================================================
# Attention ops lowering
# ============================================================

def _lower_kv_cache_store(op, ip):
    """KvCacheStoreOp → DMA(L1→L2) KV cache 写入

    地址 = KV_BASE + layer_idx * layer_stride + R2 * head_dim * 2
    R2 = current_position (由推理驱动每 token 更新)
    """
    from pllu_compiler.core.l2_layout import L2Layout
    l2 = L2Layout()
    head_dim = hi.KvCacheStoreOp.head_dim(op)
    num_kv_heads = hi.KvCacheStoreOp.num_kv_heads(op)
    layer_idx = hi.KvCacheStoreOp.layer_idx(op)

    # 每层 KV 大小: max_seq * num_kv_heads * head_dim * 2 (FP16) * 2 (K+V)
    # 简化: 用固定 stride, 推理驱动负责正确的 L2 地址
    kv_size_per_token = num_kv_heads * head_dim * 2  # FP16 bytes for K (V 类似)
    length_units = max(1, kv_size_per_token // 16)
    direction = 2  # L1→L2
    dma_imm = (length_units & 0x3FF) | ((direction & 0x3) << 12)

    # src = L1 output_start (MAC 输出), dst = L2 KV 区 (R15 由推理驱动设置)
    with ip:
        lo.LoadImmOp.build(3, _LAYOUT.output_start >> 4)  # R3 = L1 src
        lo.DmaReqOp.build(3, 15, dma_imm)  # R15 = L2 KV 写地址
        lo.DmaWaitOp.build()


def _lower_attention_score(op, ip):
    """AttentionScoreOp → 动态循环: Q @ K_cache^T

    使用 CMP_R + BRANCH_IF 实现 position-dependent 循环:
    for pos_i = 0; pos_i < R2+1; pos_i += 8:
        DMA(L2→L1): 加载 8 个 K 向量
        MAC: (8, head_dim) @ Q → 8 scores
        DMA(L1→L2): 存 8 scores
    """
    head_dim = hi.AttentionScoreOp.head_dim(op)
    mac_k_steps = head_dim // MAC_K_WIDTH

    with ip:
        # R15 = 循环计数器 (重用, 由推理驱动在 score 前重置)
        lo.LoadImmOp.build(15, 0)
        # NOP 作为循环起点标记 (BRANCH_IF 目标)
        lo.NopOp.build()
        # DMA L2→L1: 8 个 K 向量到 activation 区
        kv_load_bytes = 8 * head_dim * 2  # 8 vectors × head_dim × FP16
        length_units = max(1, kv_load_bytes // 16)
        direction = 2  # L2→L1
        dma_imm = (length_units & 0x3FF) | ((direction & 0x3) << 12)
        lo.DmaReqOp.build(15, 9, dma_imm)  # src=R15(L2 K cache), dst=R9(L1)
        lo.DmaWaitOp.build()
        # MAC: weight(K vectors)=R8, activation(Q)=R9, k_steps=head_dim/8
        mac_imm = 2 | (1 << 4)  # FP16 + dequant
        lo.MacConfigOp.build(mac_imm)
        lo.LoadImmOp.build(12, 0)  # R12 = scale addr
        lo.MacSetScaleOp.build(12)
        lo.MacStartOp.build(8, 9, mac_k_steps)
        # 推进计数器: R15 += 8 (scores)
        lo.LoadImmOp.build(4, 8)
        lo.AddROp.build(15, 15, 4)
        # CMP + BRANCH: if R15 < R2+1, loop
        lo.CmpROp.build(15, 2, 0)  # compare R15 vs R2
        lo.BranchIfOp.build(0, -10)  # LT → jump back (offset 由 assembler 修正)


def _lower_attention_apply(op, ip):
    """AttentionApplyOp → 动态循环: softmax(scores) @ V_cache

    类似 attention_score, 但用 V cache 和 scores 做 MAC
    """
    head_dim = hi.AttentionApplyOp.head_dim(op)

    with ip:
        # Placeholder: 类似 score 的循环结构
        # 实际实现需要 softmax 后的 scores 与 V cache 做 MAC
        lo.LoadImmOp.build(15, 0)
        lo.NopOp.build()
        # DMA: 加载 V cache 块
        v_load_bytes = 8 * head_dim * 2
        length_units = max(1, v_load_bytes // 16)
        direction = 2  # L2→L1
        dma_imm = (length_units & 0x3FF) | ((direction & 0x3) << 12)
        lo.DmaReqOp.build(15, 9, dma_imm)
        lo.DmaWaitOp.build()
        # MAC: scores × V
        mac_k_steps = 8 // MAC_K_WIDTH  # 8 scores per block
        mac_imm = 2 | (1 << 4)  # FP16 + dequant
        lo.MacConfigOp.build(mac_imm)
        lo.LoadImmOp.build(12, 0)
        lo.MacSetScaleOp.build(12)
        lo.MacStartOp.build(8, 9, max(1, mac_k_steps))
        # 推进计数器
        lo.LoadImmOp.build(4, 8)
        lo.AddROp.build(15, 15, 4)
        lo.CmpROp.build(15, 2, 0)
        lo.BranchIfOp.build(0, -10)


# ============================================================
# 简单 lowering 辅助
# ============================================================

def _lower_simple(builder_fn):
    """为只需单条 PlluLow 指令的 op 创建 lowering 函数"""
    def _lower(op, ip):
        with ip:
            builder_fn(op)
    return _lower


# ============================================================
# 主分发表
# ============================================================

_LOWERING_MAP = {
    # 新增 tiling/DMA ops
    hi.TiledGemmOp.OPERATION_NAME: _lower_tiled_gemm,
    hi.TileLoopOp.OPERATION_NAME: _lower_tile_loop,
    hi.TileLoopEndOp.OPERATION_NAME: _lower_tile_loop_end,
    hi.DmaLoadWeightOp.OPERATION_NAME: _lower_dma_load_weight,
    hi.DmaPrefetchHighOp.OPERATION_NAME: _lower_dma_prefetch,
    hi.DmaWaitHighOp.OPERATION_NAME: _lower_simple(lambda op: lo.DmaWaitOp.build()),
    hi.SwapBufferHighOp.OPERATION_NAME: _lower_simple(lambda op: lo.SwapBufferOp.build()),
    hi.StoreTileResultOp.OPERATION_NAME: _lower_store_tile_result,
    hi.DmaStoreResultOp.OPERATION_NAME: _lower_dma_store_result,
    hi.InputLoadOp.OPERATION_NAME: _lower_input_load,
    # Attention ops
    hi.KvCacheStoreOp.OPERATION_NAME: _lower_kv_cache_store,
    hi.AttentionScoreOp.OPERATION_NAME: _lower_attention_score,
    hi.AttentionApplyOp.OPERATION_NAME: _lower_attention_apply,
    # 现有 ops（从旧 lowering.py 移植）
    hi.ElementwiseOp.OPERATION_NAME: _lower_elementwise,
    hi.ActivationOp.OPERATION_NAME: _lower_activation,
    hi.BarrierHighOp.OPERATION_NAME: _lower_barrier,
    hi.ReduceHighOp.OPERATION_NAME: _lower_reduce,
    hi.LayerLoopOp.OPERATION_NAME: _lower_layer_loop,
    hi.SoftmaxOp.OPERATION_NAME: _lower_softmax,
    hi.RmsNormOp.OPERATION_NAME: _lower_rms_norm,
    hi.LayerNormOp.OPERATION_NAME: _lower_layer_norm,
    hi.RopeOp.OPERATION_NAME: _lower_rope,
}


# ============================================================
# 辅助函数
# ============================================================

def _get_lowerable_ops(module):
    """收集所有需要 lowering 的 ops，处理 func.FuncOp 包装"""
    result = []
    for op in module.body.operations:
        # func.FuncOp: op.name 返回函数名，op.operation.name 返回 "func.func"
        if hasattr(op, 'operation') and str(op.operation.name) == "func.func" and len(op.regions) > 0:
            result.extend(list(op.regions[0].blocks[0].operations))
        else:
            result.append(op)
    return result


# ============================================================
# Pass 入口
# ============================================================

def _needs_gemm_init(ops_to_lower) -> bool:
    """检查是否存在 TiledGemmOp，决定是否需要生成初始化指令"""
    for op in ops_to_lower:
        if str(op.name) == hi.TiledGemmOp.OPERATION_NAME:
            return True
    return False


def _emit_init_sequence(ip, first_gemm_op):
    """在第一个 op 前生成寄存器初始化指令

    R3 = 参数表基地址 0x3F00 — 由 RISC-V 启动时预设
    R4 = VEC scratch 区 L1 地址 (activation_start + 16) / 16
    R6 = 残差缓冲 L1 地址 = activation_start / 16
    R8 = MAC 权重 L1 地址 = DMA 目标地址
    R9 = MAC 激活 L1 地址 = output_buf
    R10 = L2 输入广播区基地址 / 16 (InputLoadOp DMA src)
    R13 = per-PLLU L2 输出基地址 (由推理驱动预设, M-tile DMA store 目标)
    R14 = R13 的备份 (M-loop readback 后恢复用)
    """
    with ip:
        weight_addr = _get_l1(first_gemm_op, "weight_addr")
        output_addr = _get_l1(first_gemm_op, "output_addr")
        # R4 = scratch 区 VEC 地址 (用于 RMSNorm 中间值)
        scratch_addr = _LAYOUT.activation_start + 16
        lo.LoadImmOp.build(4, scratch_addr >> 4)
        # R6 = 残差缓冲 VEC 地址 (elementwise add 的 src2)
        lo.LoadImmOp.build(6, _LAYOUT.activation_start >> 4)
        # R8 = 权重地址 (MAC + DMA 共用)
        lo.LoadImmOp.build(8, weight_addr >> 4)
        # R9 = MAC 激活地址 = output_buf
        lo.LoadImmOp.build(9, output_addr >> 4)
        # R10 = L2 输入广播区基地址 (0x000000 / 16 = 0)
        lo.LoadImmOp.build(10, 0)


def op_lowering_pass(module: Module) -> Module:
    """遍历 PlluHigh Module，将每个 op 映射为 PlluLow ops

    Args:
        module: 包含 PlluHigh ops 的 MLIR Module（前 4 个 pass 输出）

    Returns:
        同一 Module 实例，原地替换为 PlluLow ops

    未处理的 op（如 func.return）会保留在 IR 中并输出警告。

    如果存在 TiledGemmOp，在第一个 op 前生成 R3/R4 初始化指令。
    """
    with module.context, Location.unknown():
        ops_to_lower = _get_lowerable_ops(module)

        # 初始化: 如果有 gemm ops，在第一个 op 前插入 R3/R4 设定
        if ops_to_lower and _needs_gemm_init(ops_to_lower):
            first_gemm = next(
                op for op in ops_to_lower
                if str(op.name) == hi.TiledGemmOp.OPERATION_NAME
            )
            ip = InsertionPoint(ops_to_lower[0])
            _emit_init_sequence(ip, first_gemm)

        for op in ops_to_lower:
            op_name = str(op.name)
            if op_name == "func.return":
                continue  # 保留 func.return
            lower_fn = _LOWERING_MAP.get(op_name)
            if lower_fn is not None:
                ip = InsertionPoint(op)
                lower_fn(op, ip)
                op.erase()
            else:
                print(f"[op_lowering] 未处理的 op: {op_name}", file=sys.stderr)

    return module
