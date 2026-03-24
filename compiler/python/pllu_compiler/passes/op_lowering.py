"""Pass 5: OpLowering — PlluHigh ops → PlluLow ops 1:1 映射

输入: 完全展开的 PlluHigh Module (含 DMA/tile_loop 等)
输出: PlluLow Module

此 pass 是纯机械翻译，所有分块/地址/DMA 决策已由前 4 个 pass 完成。
每个 PlluHigh op 映射为一条或多条 PlluLow ops。

参考: hardware_spec.md §4.5 (PlluHigh op 语义), §5.7b (PlluLow 指令编码)
"""
import sys
from mlir.ir import Module, InsertionPoint, IntegerAttr, IntegerType, Location

from pllu.dialects import pllu_high as hi
from pllu.dialects import pllu_low as lo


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
# 来源: hardware_spec.md, VEC ALU 16 种操作编码
_ELEM_OP_CODE = {
    "add": 0,
    "sub": 1,
    "mul": 2,
    "max": 3,
    "min": 4,
    "abs": 5,
    "neg": 6,
    "select": 7,
    "gather": 8,
    "scatter": 9,
    "clamp": 10,
    "scale": 11,
    "cast_i4_f16": 13,
    "cast_f16_i4": 14,
}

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
    """TiledGemmOp → mac_config + [mac_set_scale] + load_imm×2 + mac_start

    mac_config imm 编码:
      [1:0] = precision (0=W4A4, 1=W4A8, 2=FP16)
      [2]   = accumulate (1 = 续累加，非首块)
      [4]   = dequant (1 = 输出 FP16，末块)
    """
    precision = hi.TiledGemmOp.precision(op)
    is_first_k = hi.TiledGemmOp.is_first_k(op)
    is_last_k = hi.TiledGemmOp.is_last_k(op)
    k_size = hi.TiledGemmOp.k_size(op)
    weight_addr = _get_l1(op, "weight_addr")
    act_addr = _get_l1(op, "activation_addr")

    mac_imm = _PRECISION_TO_MAC_IMM.get(precision, 0)
    if not is_first_k:
        mac_imm |= (1 << 2)   # 续累加
    if is_last_k:
        mac_imm |= (1 << 4)   # dequant 输出

    with ip:
        lo.MacConfigOp.build(mac_imm)
        if is_last_k:
            # dequant 前设置 scale — R12 = scale 地址寄存器（编译器约定）
            lo.MacSetScaleOp.build(12)
        lo.LoadImmOp.build(8, weight_addr >> 4)
        lo.LoadImmOp.build(9, act_addr >> 4)
        lo.MacStartOp.build(8, 9, k_size)


def _lower_tile_loop(op, ip):
    """TileLoopOp → loop_start（loop_end 由配对的 TileLoopEndOp 生成）"""
    count = hi.TileLoopOp.count(op)
    with ip:
        lo.LoopStartOp.build(count)


def _lower_tile_loop_end(op, ip):
    """TileLoopEndOp → loop_end"""
    with ip:
        lo.LoopEndOp.build()


def _lower_dma_load_weight(op, ip):
    """DmaLoadWeightOp → load_imm(src) + load_imm(dst) + dma_req

    dma_req imm 编码: [9:0]=length_units, [11:10]=base_sel, [13:12]=direction
    """
    src_offset = hi.DmaLoadWeightOp.src_offset(op)
    dst_addr = hi.DmaLoadWeightOp.dst_addr(op)
    size = hi.DmaLoadWeightOp.size(op)
    base_sel = hi.DmaLoadWeightOp.base_sel(op)
    length_units = size // 16  # DMA 长度单位为 16B
    direction = 0  # DRAM → L1
    dma_imm = (length_units & 0x3FF) | ((base_sel & 0x3) << 10) | ((direction & 0x3) << 12)
    with ip:
        lo.LoadImmOp.build(3, src_offset >> 4)
        lo.LoadImmOp.build(4, dst_addr >> 4)
        lo.DmaReqOp.build(3, 4, dma_imm)


def _lower_dma_prefetch(op, ip):
    """DmaPrefetchHighOp → 同 dma_load 编码（硬件双缓冲自动映射）"""
    src_offset = hi.DmaPrefetchHighOp.src_offset(op)
    dst_addr = hi.DmaPrefetchHighOp.dst_addr(op)
    size = hi.DmaPrefetchHighOp.size(op)
    base_sel = hi.DmaPrefetchHighOp.base_sel(op)
    length_units = size // 16
    direction = 0  # DRAM → L1
    dma_imm = (length_units & 0x3FF) | ((base_sel & 0x3) << 10) | ((direction & 0x3) << 12)
    with ip:
        lo.LoadImmOp.build(3, src_offset >> 4)
        lo.LoadImmOp.build(4, dst_addr >> 4)
        lo.DmaReqOp.build(3, 4, dma_imm)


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
    """StoreTileResultOp → L1→L2 DMA 写回当前 M 块结果"""
    src_addr = _get_l1(op, "src_addr")
    dst_offset = hi.StoreTileResultOp.m_offset(op)
    size = hi.StoreTileResultOp.size(op) * 2  # FP16 = 2 bytes per element
    length_units = max(1, size // 16)
    direction = 3  # L1 → L2
    dma_imm = (length_units & 0x3FF) | ((1 & 0x3) << 10) | ((direction & 0x3) << 12)
    with ip:
        lo.LoadImmOp.build(3, src_addr >> 4)
        lo.LoadImmOp.build(4, dst_offset)
        lo.DmaReqOp.build(3, 4, dma_imm)
        lo.DmaWaitOp.build()


def _lower_elementwise(op, ip):
    """ElementwiseOp → vec_op

    固定寄存器约定: R5=dst, R3=src1, R4=src2
    """
    elem_op = hi.ElementwiseOp.op_name(op)  # getter 是 op_name 不是 op
    op_code = _ELEM_OP_CODE.get(elem_op, 0)
    with ip:
        lo.VecOpOp.build(5, 3, 4, op_code)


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
    """RmsNormOp → x² + sum + rsqrt(LUT) + mul

    RMSNorm: x / sqrt(mean(x²) + eps) × γ
    4 步展开:
      1. vec_mul(x, x) → R7 = x²
      2. reduce_sum(R7) → R6
      3. set_lut(rsqrt) + lut_exec → R10 = rsqrt(R6)
      4. vec_mul(x, R10) → R5 = normalized
    """
    reduce_sum_imm = _encode_reduce_imm("sum", 8)
    with ip:
        lo.VecOpOp.build(7, 5, 5, 2)       # R7 = R5 * R5
        lo.ReduceOpOp.build(6, 7, reduce_sum_imm)  # R6 = sum(R7)
        lo.SetLutOp.build(9, 256)           # 加载 rsqrt LUT
        lo.LutExecOp.build(10, 6, 8)        # R10 = rsqrt(R6)
        lo.VecOpOp.build(5, 5, 10, 2)       # R5 = R5 * R10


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

def op_lowering_pass(module: Module) -> Module:
    """遍历 PlluHigh Module，将每个 op 映射为 PlluLow ops

    Args:
        module: 包含 PlluHigh ops 的 MLIR Module（前 4 个 pass 输出）

    Returns:
        同一 Module 实例，原地替换为 PlluLow ops

    未处理的 op（如 func.return）会保留在 IR 中并输出警告。
    """
    with module.context, Location.unknown():
        ops_to_lower = _get_lowerable_ops(module)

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
