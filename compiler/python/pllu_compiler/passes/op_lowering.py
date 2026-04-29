"""Pass 5: OpLowering — PlluHigh ops → PlluLow ops 1:1 映射

输入: 完全展开的 PlluHigh Module (含 DMA/tile_loop 等)
输出: PlluLow Module

此 pass 是纯机械翻译，所有分块/地址/DMA 决策已由前 4 个 pass 完成。
每个 PlluHigh op 映射为一条或多条 PlluLow ops。

寄存器约定:
  R3  = 参数表基地址 (0x3F00, RISC-V 启动时预设)
  R4  = VEC scratch 地址 (activation 区保留 scratch 基址)
  R5  = 主数据指针 (output_start / 16, 默认 0)
  R6  = 残差缓冲地址 (activation_start / 16)
  R7  = DMA 源偏移 (从参数表加载, 循环内 add_r 递增)
  R8  = MAC 权重 L1 地址 / DMA 目标
  R9  = MAC 激活 L1 地址 = output_buf
  R12 = DMA step / mac_set_scale 地址 (时间分离复用)

参考: hardware_spec.md §4.5 (PlluHigh op 语义), §5.7b (PlluLow 指令编码)
"""
import sys
import numpy as np
from dataclasses import dataclass, field
from mlir.ir import ArrayAttr, Module, InsertionPoint, IntegerAttr, IntegerType, Location, StringAttr

from pllu.dialects import pllu_high as hi
from pllu.dialects import pllu_low as lo
from pllu_compiler.core.l1_layout import ParamTableLayout, L1Layout, MAC_K_WIDTH, _WEIGHT_BYTES_PER_K, Precision


def _i32_attr(val):
    return IntegerAttr.get(IntegerType.get_signless(32), int(val))


def _get_i32(op, name, default=0):
    try:
        return IntegerAttr(op.attributes[name]).value
    except (KeyError, IndexError):
        return default


def _get_str(op, name, default=""):
    try:
        return StringAttr(op.attributes[name]).value
    except (KeyError, IndexError):
        return default


def _get_l1(op, name, default=0):
    """读取 op 的 l1.* 属性（由 L1Allocation pass 附加）"""
    return _get_i32(op, f"l1.{name}", default)


def _get_i32_list(op, name):
    try:
        return [IntegerAttr(attr).value for attr in ArrayAttr(op.attributes[name])]
    except (KeyError, IndexError):
        return []


# ============================================================
# 常量映射表
# ============================================================

# 精度 → mac_config imm 基值 (值恰好等于 Precision 枚举值)
_PRECISION_TO_MAC_IMM = {p: p.value for p in Precision}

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
# activation 区 0x1000 起始, 前 256B (16 VEC slots) 保留给残差向量
_RESIDUAL_VEC_BASE = _LAYOUT.activation_start >> 4                   # VEC slot 0x100
_SCRATCH_SIZE = 0x100  # 256B = 16 VEC slots, 残差向量最大占用
_SCRATCH_VEC_BASE = (_LAYOUT.activation_start + _SCRATCH_SIZE) >> 4  # VEC slot 0x110
# RMSNorm x² 归约统一先乘 1/4096，保证 local/global SUM(fp32_accum→fp16)
# 的中间写回保持有限值；最终标量再由 rsqrt + 常量补回。
_RMS_LUT_SCALE = 4096.0

# ---------- attention 精度开关 ----------
# True: Q@K^T / score@V 使用 FP32 中间累加（更高精度，更多指令）
# False: 全程 FP16 累加（更少指令，可能在深层/长序列时精度下降）
ATTENTION_FP32_ACCUM = True
# Barrier mask 用于 RMSNorm 全局归约: 所有 PLLU 在此 barrier 同步后读 L2 汇聚结果
# 值来自 barrier 地址空间 0x1E00-0x1FFF 中的空闲 slot (hardware_spec.md §3.8)
_RMS_GLOBAL_REDUCE_MARKER = 0x1E10
# L1 双缓冲: addr[15] XOR active_buf, 高半区与低半区差 0x8000B = 0x800 VEC slots
_DMA_HALF_SLOT_XOR = 0x800

@dataclass
class LoweringContext:
    """op_lowering_pass 的每次调用局部状态，避免全局可变字典。"""
    norm_idx_map: dict  # RmsNormOp id → norm_idx (gamma 参数表 slot 索引)
    bias_idx_map: dict  # BiasAddOp id → bias_idx (q/k/v 出现顺序)
    activation_result_in_scratch: bool = False  # SiLU/GELU 结果在 scratch 区

# 当前 pass 上下文（由 op_lowering_pass 每次调用时重建）
_ctx = LoweringContext(norm_idx_map={}, bias_idx_map={})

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


def _mark_sub_begin(sub_id: str):
    """插入子程序开始标记 NOP（sub.id + sub.role=begin）。"""
    marker = lo.NopOp.build()
    marker.attributes["sub.id"] = StringAttr.get(sub_id)
    marker.attributes["sub.role"] = StringAttr.get("begin")


def _mark_sub_end(sub_id: str):
    """插入子程序结束标记 NOP（sub.id + sub.role=end）。"""
    marker = lo.NopOp.build()
    marker.attributes["sub.id"] = StringAttr.get(sub_id)
    marker.attributes["sub.role"] = StringAttr.get("end")


def _encode_reduce_imm(op_name: str, length: int, fp32: bool = None,
                       input_fp32: bool = False,
                       output_fp32_to_l1: bool = False) -> int:
    """将 reduce op 名称和长度编码为 imm 字段
    imm[2:0] = op_code, imm[6:3] = length, imm[7] = fp32_accum
    imm[8]   = input_fp32 (1=从L1读取FP32元素, 4B/elem)
    imm[9]   = output_fp32_to_l1 (1=结果作为FP32标量写回L1[src_addr])

    fp32=None 时自动决定: SUM 默认 FP32 累积 (精度关键路径)
    """
    op_code = _REDUCE_OP_CODE.get(op_name, 0)
    imm = (op_code & 0x7) | ((length & 0xF) << 3)
    if fp32 is None:
        fp32 = (op_name == "sum")  # SUM 默认 FP32
    if fp32:
        imm |= (1 << 7)
    if input_fp32:
        imm |= (1 << 8)
    if output_fp32_to_l1:
        imm |= (1 << 9)
    return imm


def _encode_vec_imm(op_name: str, active_lanes: int | None = None,
                    input_fp32: bool = False, output_fp32: bool = False) -> int:
    """编码 VEC_OP imm。

    imm[3:0]  = op_code
    imm[11:4] = lane_mask；lane_mask=0 代表硬件全开 8 lanes。
    imm[12]   = input_fp32 (1=从2个L1 slot读FP32)
    imm[13]   = output_fp32 (1=写2个L1 slot FP32)
    """
    op_code = _ELEM_OP_CODE.get(op_name, 0)
    lane_mask = 0
    if active_lanes is not None and 0 < active_lanes < 8:
        lane_mask = (1 << active_lanes) - 1
    imm = (op_code & 0xF) | ((lane_mask & 0xFF) << 4)
    if input_fp32:
        imm |= (1 << 12)
    if output_fp32:
        imm |= (1 << 13)
    return imm


def _encode_lut_exec_imm(count: int, input_fp32: bool = False,
                         output_fp32: bool = False) -> int:
    """编码 LUT_EXEC imm。

    imm[7:0] = count
    imm[8]   = input_fp32
    imm[9]   = output_fp32
    """
    imm = int(count) & 0xFF
    if input_fp32:
        imm |= (1 << 8)
    if output_fp32:
        imm |= (1 << 9)
    return imm


def _fp16_bits(value: float) -> int:
    """返回 float16 的 16-bit 位模式。"""
    return int(np.float16(value).view(np.uint16))


def _emit_load_u16(dst_reg: int, value: int, temp_reg: int = 7):
    """1 条 LOAD_IMM16 加载 16-bit 无符号位模式。"""
    lo.LoadImm16Op.build(dst_reg, int(value) & 0xFFFF)


def _emit_load_u16_fixed(dst_reg: int, value: int, temp_reg: int = 7):
    """1 条 LOAD_IMM16 加载 16-bit 常量。"""
    lo.LoadImm16Op.build(dst_reg, int(value) & 0xFFFF)


def _store_word_imm(vec_slot: int, lane: int = 0) -> int:
    """将某个 16B vector slot/lane 映射为 STORE_L1/LOAD_L1 的 2B word 地址。"""
    return vec_slot * 8 + lane


def _dma_visible_slot(compute_slot: int) -> int:
    """返回 DMA 写入低半区 logical slot 后，计算侧读取同一物理地址的 logical slot。"""
    return compute_slot ^ _DMA_HALF_SLOT_XOR


def _local_vector_dim(op, default: int = 8) -> int:
    """根据 op 附带的全局 vector_dim/num_pllus 计算当前 PLLU 的本地长度。"""
    vector_dim = _get_i32(op, "vector_dim", 0)
    num_pllus = max(_get_i32(op, "num_pllus", 1), 1)
    if vector_dim <= 0:
        return default
    if vector_dim % num_pllus == 0:
        return max(1, vector_dim // num_pllus)
    return max(1, vector_dim)


def _iter_chunks(total_elems: int):
    """生成 (chunk_idx, active_lanes) 对，按 8-lane 分块遍历。"""
    if total_elems <= 0:
        return
    offset = 0
    chunk = 0
    while offset < total_elems:
        active = min(8, total_elems - offset)
        yield chunk, active
        offset += active
        chunk += 1


def _emit_chunked_inplace_vec(op_name: str, total_elems: int,
                              first_src2_reg: int, src2_slot_base: int,
                              src2_broadcast: bool = False,
                              output_slot_base: int = 0):
    """对 in-place 向量操作发出按 8-lane 分块的 VEC_OP。"""
    for chunk, active in _iter_chunks(total_elems):
        imm = _encode_vec_imm(op_name, active)
        if chunk == 0:
            lo.VecOpOp.build(5, 5, first_src2_reg, imm)
        else:
            lo.LoadImmOp.build(12, output_slot_base + chunk)
            if src2_broadcast:
                lo.VecOpOp.build(12, 12, first_src2_reg, imm)
            else:
                lo.LoadImmOp.build(7, src2_slot_base + chunk)
                lo.VecOpOp.build(12, 12, 7, imm)


def _emit_chunked_map_from_output(op_name: str, total_elems: int,
                                  first_dst_reg: int, dst_slot_base: int,
                                  src_slot_base: int = 0,
                                  first_src_reg: int = 5):
    """对 `out = f(input_chunk)` 形式的向量操作发出按 8-lane 分块的 VEC_OP。"""
    for chunk, active in _iter_chunks(total_elems):
        imm = _encode_vec_imm(op_name, active)
        if chunk == 0:
            lo.VecOpOp.build(first_dst_reg, first_src_reg, first_src_reg, imm)
        else:
            lo.LoadImmOp.build(12, dst_slot_base + chunk)
            lo.LoadImmOp.build(7, src_slot_base + chunk)
            lo.VecOpOp.build(12, 7, 7, imm)


def _emit_chunked_scale_from_residual(total_elems: int,
                                      residual_slot_base: int,
                                      scalar_reg: int = 4,
                                      output_slot_base: int = 0):
    """对 `output = residual * scalar` 发出按 8-lane 分块的 SCALE。"""
    for chunk, active in _iter_chunks(total_elems):
        imm = _encode_vec_imm("scale", active)
        if chunk == 0:
            lo.VecOpOp.build(5, 6, scalar_reg, imm)
        else:
            lo.LoadImmOp.build(12, output_slot_base + chunk)
            lo.LoadImmOp.build(7, residual_slot_base + chunk)
            lo.VecOpOp.build(12, 7, scalar_reg, imm)


def _emit_reduce_packed_scalars(initial_count: int, packed_slot_base: int,
                                temp_slot_base: int,
                                reduce_op_name: str = "sum"):
    """将 packed scalar slots 继续归约到 R11。"""
    current_count = initial_count
    current_base = packed_slot_base
    next_base = temp_slot_base

    while current_count > 8:
        groups = (current_count + 7) // 8
        for group in range(groups):
            active = min(8, current_count - group * 8)
            lo.LoadImmOp.build(12, current_base + group)
            lo.ReduceOpOp.build(11, 12, _encode_reduce_imm(reduce_op_name, active))
            lo.StoreL1Op.build(11, 0, _store_word_imm(next_base + group // 8, group % 8))
        current_base = next_base
        current_count = groups
        next_base += max(1, (groups + 7) // 8)

    lo.LoadImmOp.build(12, current_base)
    lo.ReduceOpOp.build(11, 12, _encode_reduce_imm(reduce_op_name, current_count))


def _emit_global_scalar_reduce(num_pllus: int, scalar_slot: int,
                               load_slot_base: int, packed_slot_base: int,
                               temp_slot_base: int,
                               reduce_op_name: str = "sum",
                               barrier_mask: int = _RMS_GLOBAL_REDUCE_MARKER,
                               sub_id: str = ""):
    """将每个 PLLU 的局部标量经 L2 汇聚归约为全局标量（PUSH/POP 循环化版本）。

    约定:
    - 每个 PLLU 把自己的局部标量写到 L2 `input_base + pllu_id * 16`
    - Barrier 后所有 PLLU 从该共享窗口读回全部标量
    - 每个 16B block 只使用 lane0，其余 lane 内容忽略

    用 PUSH/POP 保存 R8/R9，循环内复用它们做 L2 计数和 packed word 地址。
    sub_id 为空时自动生成 "l2_reduce_{op}"，也可显式传入以区分不同上下文。
    """
    tag = sub_id if sub_id else f"l2_reduce_{reduce_op_name}"
    _mark_sub_begin(tag)
    lo.StoreL1Op.build(11, 0, _store_word_imm(scalar_slot, 0))
    lo.LoadImmOp.build(12, scalar_slot)
    lo.L2StoreVOp.build(src2=12, src1=1, imm=0)
    lo.BarrierOp.build(barrier_mask)

    # 保存被覆盖的全局寄存器
    lo.PushOp.build(8)   # 保存 R8 (MAC 权重地址)
    lo.PushOp.build(9)   # 保存 R9 (MAC 激活地址)

    # 循环: L2 load → reduce lane0 → pack to word array
    lo.LoadImmOp.build(12, load_slot_base)             # R12 = temp L1 slot (reused)
    lo.LoadImmOp.build(8, 0)                           # R8 = L2 slot counter
    lo.LoadImm16Op.build(9, packed_slot_base * 8)      # R9 = packed word address
    lo.LoadImmOp.build(10, 1)                          # R10 = constant 1

    reduce_imm = _encode_reduce_imm(reduce_op_name, 1)

    def _emit_loop_body():
        lo.L2LoadVOp.build(dst=12, src1=8, imm=0)     # L1[R12*16] = L2[R8*16]
        lo.ReduceOpOp.build(11, 12, reduce_imm)        # R11 = lane0
        lo.StoreL1ROp.build(11, 9, 0)                  # L1[(R9+R0)*2] = R11
        lo.AddROp.build(8, 8, 10)                      # R8++ (next L2 slot)
        lo.AddROp.build(9, 9, 10)                      # R9++ (next word addr)

    _emit_loop_body()                                   # 首次迭代
    if num_pllus > 1:
        lo.LoopStartOp.build(num_pllus - 2)            # 剩余 num_pllus-1 次
        _emit_loop_body()
        lo.LoopEndOp.build()

    # 恢复寄存器 (LIFO 顺序)
    lo.PopOp.build(9)    # 恢复 R9
    lo.PopOp.build(8)    # 恢复 R8

    _emit_reduce_packed_scalars(
        num_pllus, packed_slot_base, temp_slot_base, reduce_op_name=reduce_op_name)
    _mark_sub_end(tag)


def _emit_rms_prescale_case(pre_square_div: float, const_pre_square_slot: int,
                            const_eps_adjust_slot: int,
                            branch_to_tail: int) -> None:
    """写入一组 pre-square 动态缩放常量，并跳到公共尾部。"""
    inv = 1.0 / pre_square_div
    _emit_load_u16_fixed(12, _fp16_bits(inv))
    lo.StoreL1Op.build(12, 0, _store_word_imm(const_pre_square_slot, 0))
    _emit_load_u16_fixed(12, _fp16_bits(inv * inv))
    lo.StoreL1Op.build(12, 0, _store_word_imm(const_eps_adjust_slot, 0))
    lo.BranchOp.build(branch_to_tail)


_NORMALIZED_RSQRT_CORE_LEN = 23
_SUBNORMAL_RSQRT_SCALE_LEN = 5


def _emit_normalized_rsqrt_scalar_core(src_word: int, temp_word: int) -> None:
    """对 normal FP16 正标量执行 normalized-rsqrt 核心序列。"""
    lo.LoadL1Op.build(10, 0, src_word)             # R10 = input fp16 bits
    lo.LoadImm16Op.build(15, 0x03FF)               # mantissa mask
    lo.AndROp.build(11, 10, 15)                    # R11 = mantissa bits
    lo.ShrROp.build(12, 10, 10)                    # R12 = bits >> 10
    lo.LoadImmOp.build(15, 0x1F)
    lo.AndROp.build(12, 12, 15)                    # R12 = biased exponent E
    lo.LoadImmOp.build(15, 1)
    lo.AndROp.build(7, 12, 15)                     # R7 = E parity

    # E 为奇数时，x 已是 1.xxx * 2^(2k)；E 为偶数时提升到 2.xxx * 2^(2k)。
    lo.LoadImmOp.build(15, 16)
    lo.SubROp.build(15, 15, 7)                     # R15 = 16 - parity(E)
    lo.ShlROp.build(15, 15, 10)                    # R15 = normalized exponent bits
    lo.OrROp.build(11, 11, 15)                     # R11 = normalized input in [1, 4)

    lo.StoreL1Op.build(11, 0, temp_word)
    lo.LoadImmOp.build(15, temp_word // 8)
    lo.LutExecOp.build(15, 15, 1)
    lo.LoadL1Op.build(10, 0, temp_word)            # R10 = rsqrt(normalized)

    # floor((E - 15) / 2) = (E >> 1) - 8 + parity(E)
    lo.ShrROp.build(12, 12, 1)                     # R12 = E >> 1
    lo.LoadImmOp.build(15, 8)
    lo.SubROp.build(12, 12, 15)
    lo.AddROp.build(12, 12, 7)                     # R12 = floor((E - 15) / 2)
    lo.ShlROp.build(12, 12, 10)
    lo.SubROp.build(10, 10, 12)                    # R10 = rsqrt(input)
    lo.StoreL1Op.build(10, 0, src_word)


def _emit_normalized_rsqrt_scalar(src_slot: int, temp_slot: int) -> None:
    """对 slot[0] 中的正 FP16 标量执行 normalized-rsqrt。

    思路与 reciprocal epilogue 类似：
      1. 提取 FP16 指数/尾数，把输入规范化到 [1, 4)。
      2. 对规范化后的 mantissa 域执行 rsqrt LUT (调用前须先 SET_LUT)。
      3. 把原指数减半后补回，得到 rsqrt(x)。

    前置条件：
      - 输入是正 FP16 标量。normal 情况走直接 bit-manip 规范化；
        subnormal 情况先放大 1024× 到 normal 域，计算后再补回 32×。
      - 调用前 rsqrt LUT 已加载到 [1, 4) 域 (SET_LUT)。

    寄存器使用: R7, R10, R11, R12, R15 (调用者须确保不与活跃值冲突)。
    """
    src_word = _store_word_imm(src_slot, 0)
    temp_word = _store_word_imm(temp_slot, 0)
    scale_1lane = _encode_vec_imm("scale", active_lanes=1)

    # 先判定 exponent 是否为 0（subnormal）。
    lo.LoadL1Op.build(10, 0, src_word)
    lo.ShrROp.build(12, 10, 10)
    lo.LoadImmOp.build(15, 0x1F)
    lo.AndROp.build(12, 12, 15)
    lo.LoadImmOp.build(15, 0)
    lo.CmpROp.build(7, 12, 15, 1)                  # R7 = (E == 0)
    lo.BranchIfOp.build(
        7, _NORMALIZED_RSQRT_CORE_LEN + 2
    )  # subnormal: 跳到下面的补偿路径

    # normal path
    _emit_normalized_rsqrt_scalar_core(src_word, temp_word)
    lo.BranchOp.build(
        _SUBNORMAL_RSQRT_SCALE_LEN + _NORMALIZED_RSQRT_CORE_LEN
        + _SUBNORMAL_RSQRT_SCALE_LEN + 1
    )

    # subnormal path: 先放大 1024× 进入 normal 域，rsqrt 后再补回 sqrt(1024)=32×。
    _emit_load_u16_fixed(15, _fp16_bits(1024.0))
    lo.StoreL1Op.build(15, 0, temp_word)
    lo.LoadImmOp.build(15, src_slot)
    lo.LoadImmOp.build(12, temp_slot)
    lo.VecOpOp.build(15, 15, 12, scale_1lane)
    _emit_normalized_rsqrt_scalar_core(src_word, temp_word)
    _emit_load_u16_fixed(15, _fp16_bits(32.0))
    lo.StoreL1Op.build(15, 0, temp_word)
    lo.LoadImmOp.build(15, src_slot)
    lo.LoadImmOp.build(12, temp_slot)
    lo.VecOpOp.build(15, 15, 12, scale_1lane)


def _softmax_fixed_len_instr_count() -> int:
    """固定 active-lanes softmax 序列长度（用于 branch 偏移计算）。"""
    return 21


def _emit_softmax_fixed(active: int, lut_slot: int,
                        max_vec_slot: int, recip_slot: int) -> None:
    """发出固定 active-lanes 的 softmax lowering。
    Reduce SUM 已启用 FP32 累积。VEC/LUT 硬件内部 FP32 精度。
    """
    active = min(max(int(active), 1), 8)
    lo.ReduceOpOp.build(6, 5, _encode_reduce_imm("max", active))
    lo.LoadImmOp.build(12, max_vec_slot)
    for lane in range(8):
        lo.StoreL1Op.build(6, 0, _store_word_imm(max_vec_slot, lane))
    lo.VecOpOp.build(5, 5, 12, _encode_vec_imm("sub", active))
    lo.LoadImmOp.build(12, lut_slot)
    lo.SetLutOp.build(12, 256)
    lo.LutExecOp.build(5, 5, active)
    lo.ReduceOpOp.build(6, 5, _encode_reduce_imm("sum", active, fp32=True))
    lo.LoadImmOp.build(11, recip_slot)
    lo.StoreL1Op.build(6, 0, _store_word_imm(recip_slot, 0))
    lo.LoadImmOp.build(12, lut_slot)
    lo.SetLutOp.build(12, 256)
    lo.LutExecOp.build(11, 11, 1)
    lo.VecOpOp.build(5, 5, 11, _encode_vec_imm("scale", active))


def _lower_attention_value_head_local(op, ip):
    """head-local `score@V`：沿 token-major V cache 做逐 token SCALE+ADD。

    ATTENTION_FP32_ACCUM=True 时使用 FP32 中间累加，False 时全程 FP16。
    """
    precision = hi.TiledGemmOp.precision(op)
    if precision != Precision.FP16:
        raise ValueError("attention value head-local lowering 目前仅支持 FP16")

    use_fp32 = ATTENTION_FP32_ACCUM

    output_elems = max(1, _get_i32(op, "output_elems", hi.TiledGemmOp.m_size(op)))
    output_chunks = (output_elems + 7) // 8
    head_slot = ParamTableLayout.slot_index(ParamTableLayout.KV_V_HEAD_OFFSET, 0)
    step_slot = ParamTableLayout.slot_index(ParamTableLayout.KV_WRITE_SIZE, 0)
    score_slot = _SCRATCH_VEC_BASE
    temp_dma_slot = _SCRATCH_VEC_BASE + 1
    temp_compute_slot = _dma_visible_slot(temp_dma_slot)
    scalar_slot = _SCRATCH_VEC_BASE + 2
    load_chunk_dma_imm = (1 & 0x3FF) | ((1 & 0x3) << 10) | ((2 & 0x3) << 12)

    if use_fp32:
        fp32_acc_slot = _SCRATCH_VEC_BASE + 3
        fp32_temp_slot = _SCRATCH_VEC_BASE + 5
        scale_f32out_imm = _encode_vec_imm("scale", output_fp32=True)
        add_f32_imm = _encode_vec_imm("add", input_fp32=True, output_fp32=True)
        f32_to_f16_imm = _encode_vec_imm("max", input_fp32=True, output_fp32=False)
        acc_slot_reg = 13   # R13 = fp32_acc_slot
        temp_slot_reg = 14  # R14 = fp32_temp_slot
    else:
        acc_slot = _SCRATCH_VEC_BASE + 3  # FP16 只用 1 slot
        scale_imm = _encode_vec_imm("scale")
        add_imm = _encode_vec_imm("add")
        acc_slot_reg = 13
        temp_slot_reg = 14

    with ip:
        lo.LoadImmOp.build(4, score_slot)
        lo.VecOpOp.build(4, 5, 5, _encode_vec_imm("max", 8))
        lo.LoadImmOp.build(10, scalar_slot)
        if use_fp32:
            lo.LoadImmOp.build(acc_slot_reg, fp32_acc_slot)
            lo.LoadImmOp.build(temp_slot_reg, fp32_temp_slot)
        else:
            lo.LoadImmOp.build(acc_slot_reg, acc_slot)
            lo.LoadImmOp.build(temp_slot_reg, acc_slot)  # 临时区复用

        for chunk in range(output_chunks):
            lo.LoadL1Op.build(7, 3, head_slot)
            if chunk > 0:
                lo.LoadImmOp.build(11, chunk)
                lo.AddROp.build(7, 7, 11)

            # token 0: acc = V_chunk * score[0]
            lo.LoadImmOp.build(12, temp_dma_slot)
            lo.DmaReqOp.build(7, 12, load_chunk_dma_imm)
            lo.DmaWaitOp.build()
            lo.LoadImmOp.build(12, temp_compute_slot)
            lo.LoadL1Op.build(15, 0, _store_word_imm(score_slot, 0))
            lo.StoreL1Op.build(15, 0, _store_word_imm(scalar_slot, 0))
            lo.VecOpOp.build(acc_slot_reg, 12, 10,
                             scale_f32out_imm if use_fp32 else scale_imm)

            # token 1..7: acc += V_chunk * score[token]
            for lane in range(1, 8):
                lo.LoadL1Op.build(15, 3, step_slot)
                lo.AddROp.build(7, 7, 15)
                lo.LoadImmOp.build(12, temp_dma_slot)
                lo.DmaReqOp.build(7, 12, load_chunk_dma_imm)
                lo.DmaWaitOp.build()
                lo.LoadImmOp.build(12, temp_compute_slot)
                lo.LoadL1Op.build(15, 0, _store_word_imm(score_slot, lane))
                lo.StoreL1Op.build(15, 0, _store_word_imm(scalar_slot, 0))
                lo.VecOpOp.build(temp_slot_reg, 12, 10,
                                 scale_f32out_imm if use_fp32 else scale_imm)
                lo.VecOpOp.build(acc_slot_reg, acc_slot_reg, temp_slot_reg,
                                 add_f32_imm if use_fp32 else add_imm)

            # 写入最终输出 slot
            if use_fp32:
                if chunk == 0:
                    lo.VecOpOp.build(5, acc_slot_reg, acc_slot_reg, f32_to_f16_imm)
                else:
                    lo.LoadImmOp.build(11, chunk)
                    lo.VecOpOp.build(11, acc_slot_reg, acc_slot_reg, f32_to_f16_imm)
            else:
                copy_imm = _encode_vec_imm("max")
                if chunk == 0:
                    lo.VecOpOp.build(5, acc_slot_reg, acc_slot_reg, copy_imm)
                else:
                    lo.LoadImmOp.build(11, chunk)
                    lo.VecOpOp.build(11, acc_slot_reg, acc_slot_reg, copy_imm)


def _lower_attention_qk_head_local(op, ip):
    """head-local Q*K^T: 逐 token 用 VEC MUL + REDUCE SUM 计算点积。

    解决双缓冲问题: DMA 写 K 到 DMA 半区后,
    通过 _dma_visible_slot 从计算侧读同一物理地址。
    不用 MAC, 因为 MAC 的 (k_count, 8, 8) reshape
    与 KV cache 的 token-major 布局不兼容。

    Q 由 InputLoadOp 预先写入 DMA 半区 L1[0]。
    计算侧访问地址 = slot ^ 0x800。

    每个 K token:
      1. DMA 从 L2 KV cache 加载 K (head_dim × FP16) → L1 权重区
      2. VEC MUL: Q_chunk × K_chunk → products (head_dim/8 次)
      3. REDUCE SUM: 8 个偏和 → 标量点积
      4. STORE_L1_R score 到输出 slot 对应 lane

    循环 R2+1 次 (position+1 个 K token, 含 self-attention)。

    寄存器使用:
      R4  = scratch / REDUCE 结果
      R5  = 输出基地址 slot (= 0)
      R7  = KV cache DMA 源偏移 (×16B)
      R10 = VEC scratch (K chunk addr / MUL temp)
      R11 = 循环上界 (R2+1)
      R12 = scratch (DMA dst / acc addr / step)
      R15 = 循环计数器 (= token index = output lane)
    """
    precision = hi.TiledGemmOp.precision(op)
    if precision != Precision.FP16:
        raise ValueError("attention Q*K^T head-local 目前仅支持 FP16")

    k_size = hi.TiledGemmOp.k_size(op)
    head_chunks = k_size // MAC_K_WIDTH  # head_dim / 8

    head_slot = ParamTableLayout.slot_index(ParamTableLayout.KV_K_HEAD_OFFSET, 0)
    step_slot = ParamTableLayout.slot_index(ParamTableLayout.KV_WRITE_SIZE, 0)

    # Q 经 InputLoadOp(DMA) + Swap + RoPE + Swap 后回到 DMA 半区 slot 0。
    # attention_full 在 Q RoPE 后加了第二个 SwapBuffer 恢复 buffer 状态，
    # 使后续残差/FFN 操作的 buffer 地址与无 RoPE 时一致。
    q_compute_base = _dma_visible_slot(0)

    # K DMA 目标: 权重缓冲区 (slot 0x200 = byte 0x2000)
    k_dma_slot = _LAYOUT.weight_start >> 4
    k_compute_base = _dma_visible_slot(k_dma_slot)

    # 累加器: scratch 区 slot (避开 softmax 的 +0/+1)
    # FP32 模式: 每个 VEC slot 占 32 bytes (2 个 16B slot 地址空间)
    acc_slot = _SCRATCH_VEC_BASE + 2
    # MUL 临时输出 (FP32): 需要和 acc_slot 不重叠, FP32 占 2 slots
    mul_temp_slot = acc_slot + 2

    # DMA imm: L2→L1, KV base, head_dim × FP16 字节
    head_bytes = k_size * 2
    length_units = max(1, head_bytes // 16)
    dma_imm = ((length_units & 0x3FF)
               | ((1 & 0x3) << 10)    # base_sel=1 (KV)
               | ((2 & 0x3) << 12))   # direction=2 (L2→L1)

    import math
    sqrt_hd = int(math.sqrt(k_size))
    assert sqrt_hd * sqrt_hd == k_size, f"head_dim={k_size} 必须是完全平方数"
    q_scale_bits = _fp16_bits(1.0 / float(sqrt_hd))

    with ip:
        # --- Prologue ---
        lo.LoadL1Op.build(7, 3, head_slot)    # R7 = KV K head offset

        lo.LoadImmOp.build(4, 1)
        lo.AddROp.build(11, 2, 4)             # R11 = R2 + 1 (循环上界)

        lo.LoadImmOp.build(15, 0)             # R15 = 0 (循环计数器)

        # 先把 Q 预缩放到 Q/sqrt(head_dim)，避免点积 reduce 在缩放前先溢出。
        _emit_load_u16_fixed(10, q_scale_bits)
        lo.StoreL1Op.build(10, 0, _store_word_imm(mul_temp_slot, 0))
        lo.LoadImmOp.build(10, mul_temp_slot)
        for c in range(head_chunks):
            q_slot = q_compute_base + c
            lo.LoadImmOp.build(4, q_slot)
            lo.VecOpOp.build(4, 4, 10, _encode_vec_imm("scale"))

        # 清零输出 slot 全部 8 lane —— score*V 会读取全部 8 lane,
        # 未清零的 lane 保留旧数据 (如 V projection 输出),
        # 会被 score*V 当作 attention score 污染结果。
        lo.LoadImmOp.build(4, 0)
        for lane in range(8):
            lo.StoreL1Op.build(4, 0, lane)    # L1[(R0+lane)*2] = 0

        # --- 循环: 逐 token 计算 Q·K ---
        loop_instr_count = 0
        lo.NopOp.build()  # BRANCH_IF 跳转目标

        # 1. DMA: L2[KV_BASE + R7*16] → L1[k_dma_slot] (DMA 半区)
        lo.LoadImmOp.build(12, k_dma_slot);       loop_instr_count += 1
        lo.DmaReqOp.build(7, 12, dma_imm);        loop_instr_count += 1
        lo.DmaWaitOp.build();                      loop_instr_count += 1

        # 2. VEC MUL + ADD: 逐 chunk 累加 Q[c]*K[c]
        use_fp32 = ATTENTION_FP32_ACCUM
        if use_fp32:
            mul_imm = _encode_vec_imm("mul", output_fp32=True)
            add_imm = _encode_vec_imm("add", input_fp32=True, output_fp32=True)
        else:
            mul_imm = _encode_vec_imm("mul")
            add_imm = _encode_vec_imm("add")

        for c in range(head_chunks):
            q_slot = q_compute_base + c
            k_slot = k_compute_base + c

            if c == 0:
                lo.LoadImmOp.build(4, q_slot);     loop_instr_count += 1
                lo.LoadImmOp.build(10, k_slot);    loop_instr_count += 1
                lo.LoadImmOp.build(12, acc_slot);  loop_instr_count += 1
                lo.VecOpOp.build(12, 4, 10, mul_imm)
                loop_instr_count += 1
            else:
                lo.LoadImmOp.build(4, q_slot);     loop_instr_count += 1
                lo.LoadImmOp.build(10, k_slot);    loop_instr_count += 1
                lo.LoadImmOp.build(12, mul_temp_slot); loop_instr_count += 1
                lo.VecOpOp.build(12, 4, 10, mul_imm)
                loop_instr_count += 1
                lo.LoadImmOp.build(4, acc_slot);   loop_instr_count += 1
                lo.VecOpOp.build(4, 4, 12, add_imm)
                loop_instr_count += 1

        # 3. REDUCE SUM
        if use_fp32:
            # FP32→FP16 转换后 REDUCE
            f32_to_f16_imm = _encode_vec_imm("max", input_fp32=True, output_fp32=False)
            lo.LoadImmOp.build(12, acc_slot);          loop_instr_count += 1
            lo.VecOpOp.build(12, 12, 12, f32_to_f16_imm); loop_instr_count += 1
        else:
            lo.LoadImmOp.build(12, acc_slot);          loop_instr_count += 1
            lo.NopOp.build();                          loop_instr_count += 1
        # REDUCE SUM (FP32 内部累加用于 reduce，无论 VEC 精度)
        reduce_sum_fp32 = (8 << 3) | 0 | (1 << 7)  # fp32_accum=1
        lo.ReduceOpOp.build(4, 12, reduce_sum_fp32); loop_instr_count += 1

        # 3b. STORE_L1_R: L1[(R5+R15)*2] = R4 → score[token_idx]
        lo.StoreL1ROp.build(4, 5, 15);             loop_instr_count += 1

        # 4. R7 += KV_WRITE_SIZE (下一个 K token 的 DMA 偏移)
        lo.LoadL1Op.build(12, 3, step_slot);       loop_instr_count += 1
        lo.AddROp.build(7, 7, 12);                 loop_instr_count += 1

        # 5. R15 += 1
        lo.LoadImmOp.build(4, 1);                  loop_instr_count += 1
        lo.AddROp.build(15, 15, 4);                loop_instr_count += 1

        # 6. CMP: R4 = (R15 < R11) = (R15 < R2+1)
        lo.CmpROp.build(4, 15, 11, 0);            loop_instr_count += 1

        # 7. BRANCH_IF: if R4 != 0, loop back
        lo.BranchIfOp.build(4, -loop_instr_count)


# ============================================================
# 单 op lowering 函数
# ============================================================

def _lower_dynamic_gemm(op, ip, symbolic_reg):
    """符号维度 TiledGemmOp → CMP_R + BRANCH_IF 动态循环

    R15 = 循环计数器, R{symbolic_reg} = 运行时上界
    循环体: prologue 参数读取 + NOP(循环顶) + DMA + MAC + 计数器推进 + CMP + BRANCH

    dma_direction/dma_base_sel 属性控制 DMA 方向:
      默认: direction=0 (DRAM→L1), base_sel=0 (WEIGHT)
      KV cache: direction=2 (L2→L1), base_sel=1 (KV)
    """
    precision = hi.TiledGemmOp.precision(op)
    k_size = hi.TiledGemmOp.k_size(op)
    proj_idx = hi.TiledGemmOp.proj_idx(op)

    # 读取 DMA 方向属性（默认 DRAM→L1）
    dma_direction = _get_i32(op, "dma_direction", 0)
    dma_base_sel = _get_i32(op, "dma_base_sel", 0)
    symbolic_dim = _get_str(op, "symbolic_dim", "")
    activation_source = _get_i32(op, "activation_source", 0)

    mac_imm = _PRECISION_TO_MAC_IMM.get(precision, 0) | (1 << 4)  # dequant
    mac_k_steps = k_size // MAC_K_WIDTH

    if _get_i32(op, "attn_value_head_local", 0) > 0:
        _lower_attention_value_head_local(op, ip)
        return

    if _get_i32(op, "attn_qk_head_local", 0) > 0:
        _lower_attention_qk_head_local(op, ip)
        return

    with ip:
        # Prologue: 普通动态 gemm 读投影 offset/step；
        # KV 动态 gemm 改读 KV head 偏移 + 单 token stride。
        if dma_base_sel == 1 and dma_direction == 2:
            if symbolic_dim == "k":
                offset_slot = ParamTableLayout.slot_index(
                    ParamTableLayout.KV_V_HEAD_OFFSET, 0)
            else:
                offset_slot = ParamTableLayout.slot_index(
                    ParamTableLayout.KV_K_HEAD_OFFSET, 0)
            step_slot = ParamTableLayout.slot_index(
                ParamTableLayout.KV_WRITE_SIZE, 0)
        else:
            offset_slot = ParamTableLayout.slot_index(
                ParamTableLayout.WEIGHT_OFFSET_BASE, proj_idx)
            step_slot = ParamTableLayout.slot_index(
                ParamTableLayout.STEP_UNITS_BASE, proj_idx)
        lo.LoadL1Op.build(7, 3, offset_slot)   # R7 = DMA 源偏移
        lo.LoadL1Op.build(12, 3, step_slot)    # R12 = step

        # R15 = 0 (循环计数器)
        lo.LoadImmOp.build(15, 0)

        # --- 循环顶部 (NOP 作为 BRANCH_IF 跳转目标) ---
        # NOP 不计入 loop_instr_count，BRANCH_IF 跳到 NOP 而非 LOAD_IMM R15
        loop_instr_count = 0

        lo.NopOp.build()  # 跳转目标，不计入偏移

        # DMA: 加载权重/KV数据到 L1
        wbpk = _WEIGHT_BYTES_PER_K[precision]
        dma_size = k_size * wbpk
        length_units = max(1, dma_size // 16)
        dma_imm = ((length_units & 0x3FF)
                   | ((dma_base_sel & 0x3) << 10)
                   | ((dma_direction & 0x3) << 12))
        lo.DmaReqOp.build(7, 8, dma_imm);              loop_instr_count += 1
        lo.DmaWaitOp.build();                           loop_instr_count += 1

        # MAC
        lo.MacConfigOp.build(mac_imm);                  loop_instr_count += 1
        act_reg = 5 if activation_source == 1 else 9
        if precision != Precision.FP16:
            lo.LoadImmOp.build(12, 0);                  loop_instr_count += 1
            lo.MacSetScaleOp.build(12);                 loop_instr_count += 1
        lo.MacStartOp.build(8, act_reg, mac_k_steps);   loop_instr_count += 1

        # 推进 DMA 偏移: R7 += step (重新加载 step)
        lo.LoadL1Op.build(12, 3, step_slot);            loop_instr_count += 1
        lo.AddROp.build(7, 7, 12);                      loop_instr_count += 1

        # 推进计数器: R15 += 1
        lo.LoadImmOp.build(4, 1);                       loop_instr_count += 1
        lo.AddROp.build(15, 15, 4);                     loop_instr_count += 1

        # CMP_R: R4 = (R15 < R{symbolic_reg}) ? 1 : 0, mode=0 (LT)
        lo.CmpROp.build(4, 15, symbolic_reg, 0);        loop_instr_count += 1

        # BRANCH_IF: if R4 != 0, jump back to NOP (动态计算偏移)
        lo.BranchIfOp.build(4, -loop_instr_count)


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
    # 检查动态循环标记
    symbolic_reg = _get_i32(op, "symbolic_reg", 0)
    if symbolic_reg > 0:
        _lower_dynamic_gemm(op, ip, symbolic_reg)
        return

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
            # Prologue: R7 已由 DmaLoadWeightOp 设置 (参数表偏移 + R11 M-tile 偏移)
            # 仅加载 R12 = step (供后续 DmaPrefetch 的 R7 += R12)
            step_slot = ParamTableLayout.slot_index(
                ParamTableLayout.STEP_UNITS_BASE, proj_idx)
            lo.LoadL1Op.build(12, 3, step_slot)            # R12 = step

        lo.MacConfigOp.build(mac_imm)

        if is_last_k and precision != Precision.FP16:
            # Epilogue: dequant — R12 覆盖为 scale 地址
            lo.LoadImmOp.build(12, 0)  # R12 = scale addr (覆盖 step)
            lo.MacSetScaleOp.build(12)

        # k_size 是原始 K 维度，MAC 每步处理 MAC_K_WIDTH=8 个元素
        mac_k_steps = k_size // MAC_K_WIDTH
        lo.MacStartOp.build(8, 9, mac_k_steps)


def _lower_tile_loop(op, ip):
    """TileLoopOp → loop_start (+ M-loop 初始化)

    M-loop (dim="m"): 在 loop_start 前重置 R11=0，并从参数表重装
    per-PLLU L2 输出基址到 R15（当前 op 的输出写指针）
    K-loop (dim="k"): 仅 loop_start
    """
    count = hi.TileLoopOp.count(op)
    dim = hi.TileLoopOp.dim(op)
    tile_size = hi.TileLoopOp.tile_size(op)
    with ip:
        if dim == "m":
            lo.LoadImmOp.build(11, 0)  # R11 = 0 (重置 M-tile 偏移)
            output_base_slot = ParamTableLayout.slot_index(
                ParamTableLayout.OUTPUT_BASE_UNITS, 0)
            lo.LoadL1Op.build(15, 3, output_base_slot)  # R15 = per-PLLU L2 输出基址
        elif dim == "k":
            input_step_units = (tile_size * 2) // 16
            lo.LoadImmOp.build(10, input_step_units)  # R10 = 下一块输入偏移 (×16B)
            lo.LoadImmOp.build(4, input_step_units)   # R4 = 输入步长常量
        lo.LoopStartOp.build(count)


def _lower_tile_loop_end(op, ip):
    """TileLoopEndOp → loop_end (+ M-loop 偏移推进 + readback)

    M-loop (dim="m"):
      loop_end 前: R11 += M-tile stride (从参数表加载)
      loop_end 后: DMA(L2→L1) readback 全部 M-tile 结果到 L1[output_start]
                   使用 R15 维护当前输出指针并回退到起始位置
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
            # R15 在 StoreTileResult 中按 tile 递增，这里先回退到起始 L2 base
            # readback_elems 从 op 属性获取
            readback_elems = _get_i32(op, "readback_elems", 0)
            if readback_elems > 0:
                readback_bytes = readback_elems * 2  # FP16
                length_units = max(1, readback_bytes // 16)
                output_addr = _LAYOUT.output_start
                output_slot = output_addr >> 4
                lo.LoadImmOp.build(12, length_units)
                lo.SubROp.build(15, 15, 12)  # R15 -= total_stored

                if length_units <= 3:
                    # 小 readback: L2_LOAD_V 直接写计算侧（无需 SWAP_BUFFER）
                    # R9=0=output_start/16, 第一个单元用 R9
                    lo.L2LoadVOp.build(dst=9, src1=15, imm=0)
                    for i in range(1, length_units):
                        lo.LoadImmOp.build(12, output_slot + i)
                        lo.L2LoadVOp.build(dst=12, src1=15, imm=i)
                else:
                    # 大 readback: DMA_REQ + SWAP_BUFFER（gate/up 等 ffn 投影）
                    direction = 2  # L2_TO_L1
                    rb_base_sel = 3  # L2_DIRECT
                    rb_dma_imm = (length_units & 0x3FF) | ((rb_base_sel & 0x3) << 10) | ((direction & 0x3) << 12)
                    lo.LoadImmOp.build(4, output_slot)
                    lo.DmaReqOp.build(15, 4, rb_dma_imm)
                    lo.DmaWaitOp.build()
                    lo.SwapBufferOp.build()


def _lower_dma_load_weight(op, ip, reset_m_offset: bool = False):
    """DmaLoadWeightOp → R7 设置 + dma_req (prologue 权重加载)

    prologue 场景: 从参数表读 DRAM 偏移 → 加 M-tile 偏移 R11 → DMA 加载权重。
    src_offset 存储 proj_idx (由 dma_insertion 传入)。

    dma_req imm 编码: [9:0]=length_units, [11:10]=base_sel, [13:12]=direction
    """
    size = hi.DmaLoadWeightOp.size(op)
    base_sel = hi.DmaLoadWeightOp.base_sel(op)
    proj_idx = hi.DmaLoadWeightOp.src_offset(op)
    length_units = max(1, size // 16)  # DMA 长度单位为 16B
    direction = 0  # DRAM → L1
    dma_imm = (length_units & 0x3FF) | ((base_sel & 0x3) << 10) | ((direction & 0x3) << 12)
    # 从参数表读投影 DRAM 基偏移 + M-tile 偏移
    weight_offset_slot = ParamTableLayout.slot_index(
        ParamTableLayout.WEIGHT_OFFSET_BASE, proj_idx)
    with ip:
        if reset_m_offset:
            lo.LoadImmOp.build(11, 0)                      # R11 = 0 (新投影起始 M 偏移)
        lo.LoadL1Op.build(7, 3, weight_offset_slot)   # R7 = 投影 DRAM 基偏移
        lo.AddROp.build(7, 7, 11)                      # R7 += R11 (M-tile 偏移)
        lo.DmaReqOp.build(7, 8, dma_imm)  # R7=src, R8=dst (权重L1地址)


def _lower_dma_prefetch(op, ip):
    """DmaPrefetchHighOp → add_r R7 偏移递增 + dma_req

    循环体/epilogue 中使用：先 R7 += R12 (step)，再发起 DMA。
    R7 = DMA 源偏移 (寄存器)，R8 = L1 权重目标 (寄存器)，R12 = step (寄存器)。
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

    src = l2_offset 指定的 L2 scratch 基址, dst = L1 activation 区 (R9)
    direction = 2 (L2→L1)

    kv_read > 0 时走 KV cache 加载路径
    """
    kv_read = hi.InputLoadOp.kv_read(op)

    if kv_read > 0:
        _lower_kv_load(op, ip, kv_read)
        return

    # 原有逻辑: L2→L1 (分布式 matmul 输入加载)
    l2_offset = hi.InputLoadOp.l2_offset(op)
    size = hi.InputLoadOp.size(op)
    length_units = max(1, size // 16)
    direction = 2  # L2→L1
    base_sel = hi.InputLoadOp.base_sel(op)
    has_dst_addr = "dst_addr" in op.attributes
    dst_addr = hi.InputLoadOp.dst_addr(op)
    use_pllu_shard_offset = _get_i32(op, "use_pllu_shard_offset", 0)
    shard_units = _get_i32(op, "shard_units", 0)
    use_k_offset_reg = _get_i32(op, "use_k_offset_reg", 0)
    advance_k_offset = _get_i32(op, "advance_k_offset", 0)
    dma_imm = (
        (length_units & 0x3FF)
        | ((base_sel & 0x3) << 10)
        | ((direction & 0x3) << 12)
    )
    with ip:
        if use_pllu_shard_offset > 0:
            # src = l2_offset + pllu_id * shard_units
            if 0 <= l2_offset <= 0xFFFF:
                _emit_load_u16_fixed(10, l2_offset)
            else:
                lo.LoadImmOp.build(10, l2_offset)
            lo.LoadImmOp.build(4, shard_units)
            lo.MulROp.build(12, 1, 4)
            lo.AddROp.build(10, 10, 12)
            src_reg = 10
        elif use_k_offset_reg > 0:
            src_reg = 10
        elif l2_offset != 0:
            # epilogue (K_tiles=2): 使用 R4 而非 R12 存放非零 L2 偏移，
            # 避免覆盖 prologue 设置的 R12 (step)。DmaPrefetch 依赖
            # R12 保持 step 值来计算下一个 K-tile 的 DRAM 地址。
            src_reg = 4
            lo.LoadImmOp.build(4, l2_offset)
        else:
            # prologue (l2_offset=0): 使用 R12 安全，因为 TiledGemm
            # prologue 会紧接着从参数表重新加载 R12=step。
            src_reg = 12
            lo.LoadImmOp.build(12, 0)
        if has_dst_addr:
            lo.LoadImmOp.build(14, dst_addr >> 4)
            lo.DmaReqOp.build(src_reg, 14, dma_imm)  # src=L2 偏移, dst=自定义 L1 addr
        else:
            lo.DmaReqOp.build(src_reg, 9, dma_imm)   # src=L2 偏移, dst=R9 (默认 output)
        lo.DmaWaitOp.build()
        if use_k_offset_reg > 0 and advance_k_offset > 0:
            lo.AddROp.build(10, 10, 4)


def _lower_kv_store(op, ip, kv_type):
    """KV cache store: L1[output] → L2[KV_BASE + head_offset + pos_offset]

    kv_type: 1=K cache, 2=V cache
    num_active_pllus > 0 时，仅 R1 < num_active_pllus 的 PLLU 执行写入。

    R2 = current_position, R12/R7 = scratch
    """
    if kv_type == 1:
        head_slot = ParamTableLayout.slot_index(ParamTableLayout.KV_K_HEAD_OFFSET, 0)
    else:
        head_slot = ParamTableLayout.slot_index(ParamTableLayout.KV_V_HEAD_OFFSET, 0)
    write_size_slot = ParamTableLayout.slot_index(ParamTableLayout.KV_WRITE_SIZE, 0)

    size = hi.DmaStoreResultOp.size(op)
    src_addr = hi.DmaStoreResultOp.src_addr(op)
    num_active = _get_i32(op, "num_active_pllus", 0)
    writer_ids = _get_i32_list(op, "kv_writer_ids")
    length_units = max(1, size // 16)
    direction = 3
    base_sel = 1
    dma_imm = (length_units & 0x3FF) | ((base_sel & 0x3) << 10) | ((direction & 0x3) << 12)

    # +2 for SWAP_BUFFER before/after DMA (双缓冲: MAC 输出在计算半区,
    # DMA 读取需要 DMA 半区, 所以先 swap 使计算结果可见于 DMA 侧,
    # DMA 完成后再 swap 恢复原始 activeBuf 状态)
    kv_body_len = 8 + (1 if src_addr != 0 else 0)
    writer_guard_len = len(writer_ids) * 3 + (1 if writer_ids else 0)

    with ip:
        if num_active > 0:
            # 非活跃 PLLU (R1 >= num_active) 跳过 KV store，
            # 防止多个 PLLU 写同一 KV cache slot 导致数据覆盖。
            lo.LoadImmOp.build(14, num_active)
            lo.CmpROp.build(14, 1, 14, 0)         # R14 = (R1 < num_active)
            lo.BranchIfOp.build(14, 2)             # 活跃: 跳过下面的 skip branch
            lo.BranchOp.build(writer_guard_len + kv_body_len + 1)  # 非活跃: 跳过后续 guard + body

        if writer_ids:
            # GQA: 每个 KV 组只保留一个确定 writer，避免组内多个 PLLU 的
            # 细微数值差异在同一 KV slot 上发生”最后写者覆盖”。
            for idx, writer_id in enumerate(writer_ids):
                remaining_checks = (len(writer_ids) - idx - 1) * 3
                lo.LoadImmOp.build(14, writer_id)
                lo.CmpROp.build(14, 1, 14, 1)         # R14 = (R1 == writer_id)
                lo.BranchIfOp.build(14, remaining_checks + 2)
            lo.BranchOp.build(kv_body_len + 1)        # 不在 writer 列表中: 跳过 KV body

        lo.LoadL1Op.build(12, 3, head_slot)
        lo.LoadL1Op.build(4, 3, write_size_slot)
        lo.MulROp.build(7, 2, 4)
        lo.AddROp.build(12, 12, 7)
        src_reg = 5
        if src_addr != 0:
            lo.LoadImmOp.build(4, src_addr >> 4)
            src_reg = 4
        lo.SwapBufferOp.build()                        # 计算半区→DMA可见
        lo.DmaReqOp.build(src_reg, 12, dma_imm)
        lo.DmaWaitOp.build()
        lo.SwapBufferOp.build()                        # 恢复原始 activeBuf


def _lower_kv_load(op, ip, kv_type):
    """KV cache load: L2[KV_BASE + head_offset] → L1[activation]

    首次加载 (dynamic gemm 循环前的 initial load)。
    kv_type: 1=K cache, 2=V cache
    """
    # 选择参数表 slot
    if kv_type == 1:
        head_slot = ParamTableLayout.slot_index(ParamTableLayout.KV_K_HEAD_OFFSET, 0)
    else:
        head_slot = ParamTableLayout.slot_index(ParamTableLayout.KV_V_HEAD_OFFSET, 0)

    size = hi.InputLoadOp.size(op)
    length_units = max(1, size // 16)
    direction = 2   # L2→L1
    base_sel = 1    # KV base
    dma_imm = (length_units & 0x3FF) | ((base_sel & 0x3) << 10) | ((direction & 0x3) << 12)

    with ip:
        # 使用 R12 scratch，避免破坏 R10=input_base 约定
        lo.LoadL1Op.build(12, 3, head_slot)    # R12 = head offset (×16B)
        lo.DmaReqOp.build(12, 9, dma_imm)      # L2[KV_BASE+R12*16] → L1[R9]
        lo.DmaWaitOp.build()


def _lower_dma_store_result(op, ip):
    """DmaStoreResultOp → load_imm(src) + load_imm(dst) + dma_req + dma_wait

    kv_store > 0 时走 KV cache 写入路径 (L1→L2)
    """
    kv_store = hi.DmaStoreResultOp.kv_store(op)

    if kv_store > 0:
        _lower_kv_store(op, ip, kv_store)
        return

    # 普通写回：base_sel=2/3 时走 L1→L2，其余保持 L1→DRAM
    src_addr = hi.DmaStoreResultOp.src_addr(op)
    dst_offset = hi.DmaStoreResultOp.dst_offset(op)
    size = hi.DmaStoreResultOp.size(op)
    base_sel = hi.DmaStoreResultOp.base_sel(op)
    length_units = max(1, size // 16)

    direction = 3 if base_sel in (2, 3) else 1
    dma_imm = (length_units & 0x3FF) | ((base_sel & 0x3) << 10) | ((direction & 0x3) << 12)
    with ip:
        lo.LoadImmOp.build(4, src_addr >> 4)  # R4 as scratch (preserve R3=param base)
        lo.LoadImmOp.build(12, dst_offset)
        lo.DmaReqOp.build(4, 12, dma_imm)
        lo.DmaWaitOp.build()


def _lower_store_tile_result(op, ip):
    """StoreTileResultOp → L1→L2 DMA 写回当前 M 块结果

    R15 = 当前 op 的 per-PLLU L2 输出写指针
    每次写 m_tile (8) 个 FP16 元素到 L2[R15]，然后 R15 += 1 unit
    """
    src_addr = _get_l1(op, "src_addr")
    size = hi.StoreTileResultOp.size(op) * 2  # FP16 = 2 bytes per element
    length_units = max(1, size // 16)
    # 使用 L2_STORE_V: 直接从计算侧 L1 写入 L2（无需 SWAP_BUFFER）
    # L2_STORE_V src2=Reg(L1 addr), src1=Reg(L2 base), imm=L2 offset
    # 注意: src2 是寄存器索引, L1 addr = R[src2] * 16
    l1_slot = src_addr >> 4  # L1 地址 ÷ 16
    with ip:
        if length_units == 1:
            # R9 = output_start / 16 = 0, 可直接使用
            lo.L2StoreVOp.build(src2=9, src1=15, imm=0)
        else:
            # 多单元: 第一个用 R9, 后续用 R12 递增，避免污染 R4 scratch 基址
            lo.L2StoreVOp.build(src2=9, src1=15, imm=0)
            for i in range(1, length_units):
                lo.LoadImmOp.build(12, l1_slot + i)
                lo.L2StoreVOp.build(src2=12, src1=15, imm=i)
        # R15 += length_units (推进 L2 输出写入位置)
        lo.LoadImmOp.build(12, length_units)
        lo.AddROp.build(15, 15, 12)


def _lower_elementwise(op, ip):
    """ElementwiseOp → vec_op

    寄存器约定: R5=dst=src1, R6=src2 (in-place 操作)
    注: R3 被参数表基地址占用，不能用于 VEC_OP。
         大部分 elementwise 是残差加法 (x + residual)，
         src1 = 当前数据(R5), src2 = 残差(R6)。
    """
    elem_op = hi.ElementwiseOp.op_name(op)
    local_dim = _local_vector_dim(op, default=8)
    if elem_op == "mul" and _ctx.activation_result_in_scratch:
        src2_slot = _SCRATCH_VEC_BASE
        _ctx.activation_result_in_scratch = False
    else:
        src2_slot = _RESIDUAL_VEC_BASE
    if _get_i32(op, "src2_future_half", 0) > 0:
        src2_slot = _dma_visible_slot(src2_slot)
    with ip:
        lo.LoadImmOp.build(6, src2_slot)
        _emit_chunked_inplace_vec(
            elem_op, total_elems=local_dim,
            first_src2_reg=6, src2_slot_base=src2_slot,
        )


def _lower_bias_add(op, ip):
    """BiasAddOp → bias DMA 到 scratch + 按 8-lane chunk 执行 VEC_ADD。"""
    bias_dim = hi.BiasAddOp.bias_dim(op)
    num_pllus = max(hi.BiasAddOp.num_pllus(op), 1)
    if bias_dim % num_pllus != 0:
        raise ValueError(
            f"BiasAddOp bias_dim={bias_dim} 不能被 num_pllus={num_pllus} 整除"
        )
    local_dim = bias_dim // num_pllus
    if local_dim <= 0:
        return
    bias_idx = _ctx.bias_idx_map.get(id(op), 0)
    bias_slot = ParamTableLayout.slot_index(
        ParamTableLayout.BIAS_OFFSET_BASE, bias_idx)
    scratch_slot = _SCRATCH_VEC_BASE
    output_slot = _LAYOUT.output_start >> 4
    bias_compute_slot = _dma_visible_slot(scratch_slot)
    with ip:
        lo.LoadL1Op.build(7, 3, bias_slot)      # R7 = bias DRAM offset
        lo.LoadImmOp.build(4, scratch_slot)     # R4 = bias DMA scratch 基址
        lo.DmaReqOp.build(7, 4, _dma_imm_param(local_dim * 2))
        lo.DmaWaitOp.build()
        lo.LoadImmOp.build(12, bias_compute_slot)
        _emit_chunked_inplace_vec(
            "add", total_elems=local_dim,
            first_src2_reg=12, src2_slot_base=bias_compute_slot,
            output_slot_base=output_slot,
        )


def _lower_activation(op, ip):
    """ActivationOp → gate LUT + VEC_MUL 实现 SiLU/GELU

    SiLU(x) = x * sigmoid(x), GELU(x) = x * gelu_gate(x)。
    统一使用 gate LUT + 乘法策略:
      - SiLU: sigmoid LUT (值域 0~1)
      - GELU: gelu_gate LUT = 0.5*(1+erf(x/sqrt(2))) (值域 0~1)
    避免直接存激活值导致大 |x| 时 FP16 溢出。

    流程:
      1. 保存原始 x 到 scratch 区 (LUT_EXEC 会就地覆盖 R5)
      2. gate LUT: R5 = gate(x)
      3. 就地乘法: scratch = x * gate(x)

    两种输出模式:
      - result_in_scratch=1: 结果留在 scratch，供后续 elementwise mul 消费
      - 否则: 结果从 scratch 回写到 output 区，供后续 gemm/refresh 使用

    使用 scratch 而非 residual 区，避免覆盖 RMSNorm 保存的残差。
    """
    lut_addr = _get_l1(op, "lut_addr", _LAYOUT.lut_start)
    lut_slot = lut_addr >> 4
    local_dim = _local_vector_dim(op, default=8)
    temp_slot = _SCRATCH_VEC_BASE
    result_in_scratch = _get_i32(op, "result_in_scratch", 0) > 0
    with ip:
        lo.LoadImmOp.build(6, temp_slot)
        _emit_chunked_map_from_output(
            "max", total_elems=local_dim,
            first_dst_reg=6, dst_slot_base=temp_slot,
        )
        lo.LoadImmOp.build(12, lut_slot)
        lo.SetLutOp.build(12, 256)
        lo.LutExecOp.build(5, 5, local_dim)
        first_lanes = min(8, local_dim)
        lo.VecOpOp.build(6, 6, 5, _encode_vec_imm("mul", first_lanes))
        remaining = local_dim - first_lanes
        chunk = 1
        while remaining > 0:
            active = min(8, remaining)
            lo.LoadImmOp.build(12, temp_slot + chunk)
            lo.LoadImmOp.build(7, chunk)
            lo.VecOpOp.build(12, 12, 7, _encode_vec_imm("mul", active))
            remaining -= active
            chunk += 1
        if not result_in_scratch:
            # standalone GELU 等：把 scratch 结果拷回 output 区
            copy_imm = _encode_vec_imm("max", first_lanes)
            lo.VecOpOp.build(5, 6, 6, copy_imm)
            remaining = local_dim - first_lanes
            chunk = 1
            while remaining > 0:
                active = min(8, remaining)
                lo.LoadImmOp.build(12, chunk)
                lo.LoadImmOp.build(7, temp_slot + chunk)
                lo.VecOpOp.build(12, 7, 7, _encode_vec_imm("max", active))
                remaining -= active
                chunk += 1
    _ctx.activation_result_in_scratch = result_in_scratch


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
    """SoftmaxOp → max broadcast + exp + sum reciprocal + scale。

    `length_symbolic>0` 时，按 `R[length_symbolic] + 1` 解释 active lanes，
    当前保守支持 `1..8` lanes（更长序列仍需更高层分块）。
    """
    lut_addr = _get_l1(op, "lut_addr", _LAYOUT.lut_start)
    lut_slot = lut_addr >> 4
    max_vec_slot = _SCRATCH_VEC_BASE
    recip_slot = _SCRATCH_VEC_BASE + 1
    length_symbolic = hi.SoftmaxOp.length_symbolic(op)
    with ip:
        if length_symbolic <= 0:
            _emit_softmax_fixed(8, lut_slot, max_vec_slot, recip_slot)
            return

        fixed_len = _softmax_fixed_len_instr_count()
        case_block_len = fixed_len + 1  # 末尾 branch 到公共 end
        cases = list(range(1, 8))
        remaining_compare_instr = len(cases) * 3
        for idx, pos in enumerate(cases):
            remaining_compare_instr -= 3
            lo.LoadImmOp.build(7, pos - 1)
            lo.CmpROp.build(4, length_symbolic, 7, 1)  # eq
            branch_to_case = remaining_compare_instr + (idx + 1) * case_block_len + 1
            lo.BranchIfOp.build(4, branch_to_case)

        # default: active lanes = 8
        _emit_softmax_fixed(8, lut_slot, max_vec_slot, recip_slot)
        lo.BranchOp.build(len(cases) * case_block_len + 1)

        for idx, active in enumerate(cases):
            _emit_softmax_fixed(active, lut_slot, max_vec_slot, recip_slot)
            remaining_case_blocks = (len(cases) - idx - 1) * case_block_len
            lo.BranchOp.build(remaining_case_blocks + 1)


def _dma_imm_param(size_bytes):
    """小参数 DMA imm 编码: DRAM→L1, base_sel=0, 16B 向上取整。"""
    length_units = max(1, (size_bytes + 15) // 16)
    direction = 0   # DRAM → L1
    base_sel = 0
    return (length_units & 0x3FF) | ((base_sel & 0x3) << 10) | ((direction & 0x3) << 12)


def _lower_rms_norm(op, ip):
    """RmsNormOp → 残差保存 + 本地 x² 求和 + L2 全局归约 + rsqrt(LUT) + gamma MUL

    RMSNorm: x / sqrt(mean(x²) + eps) × γ
    12 步展开:
      1. vec_max(x, x) → R6  (残差保存: max(x,x) = x, 拷贝到残差区)
      2. vec_mul(x, x) → R4  (x² 写到 scratch 区, 不覆盖原始 x)
      3. reduce_sum(local x² chunks) → R11 (局部标量 sum(x²))
      4. L2_STORE_V + Barrier + L2_LOAD_V 做全局 sum(x²) 归约
      5. store_l1 R11 → scratch (将全局标量从寄存器写回 L1 供 LUT 读取)
      6. set_lut(rsqrt) + lut_exec → R4 = rsqrt(global_sum(x²))
      7. vec_scale(R6, R4) → R5 (原始 x × rsqrt, SCALE 广播乘)
      8. load_l1 R7 = gamma DRAM offset (从参数表)
      9. dma_req gamma DRAM→L1[R4] (scratch 区)
      10. dma_wait
      11. vec_mul R5 = R5 × gamma (逐元素乘)

    寄存器:
      R4 = scratch VEC 地址 (init 设定, gamma DMA 目标)
      R5 = 主数据 (输入/输出)
      R6 = 残差缓冲 (init 设定, elementwise add 读取)
      R7 = DMA 源地址 (gamma DRAM offset)
      R11 = reduce 标量暂存
    """
    hidden_dim = hi.RmsNormOp.hidden_dim(op)
    num_pllus = max(hi.RmsNormOp.num_pllus(op), 1)
    local_dim = max(1, hidden_dim // num_pllus)
    chunk_slots = max(1, (local_dim + 7) // 8)
    scratch_vec = _SCRATCH_VEC_BASE
    residual_vec = _RESIDUAL_VEC_BASE
    packed_slot_base = scratch_vec + chunk_slots
    packed_slots = max(1, (chunk_slots + 7) // 8)
    temp_slot_base = packed_slot_base + packed_slots
    const_pre_square_slot = temp_slot_base + packed_slots
    const_eps_adjust_slot = const_pre_square_slot + 1
    const_sum_prescale_slot = const_eps_adjust_slot + 1
    rsqrt_temp_slot = const_sum_prescale_slot + 1
    const_eps_slot = rsqrt_temp_slot + 1
    const_post_lut_slot = const_eps_slot + 1
    global_scalar_slot = const_post_lut_slot + 1
    global_load_slot_base = global_scalar_slot + 1
    global_packed_slot_base = global_load_slot_base + num_pllus
    global_packed_slots = max(1, (num_pllus + 7) // 8)
    global_temp_slot_base = global_packed_slot_base + global_packed_slots
    lut_addr = _get_l1(op, "lut_addr", _LAYOUT.lut_start)
    lut_slot = lut_addr >> 4
    eps = hi.RmsNormOp.eps(op)
    with ip:
        _mark_sub_begin("rmsnorm")
        lo.LoadImmOp.build(4, scratch_vec)
        lo.LoadImmOp.build(6, residual_vec)
        _emit_chunked_map_from_output(
            "max", total_elems=local_dim,
            first_dst_reg=6, dst_slot_base=residual_vec,
        )
        # residual 在后续 projection / readback 中可能跨奇数次 SWAP_BUFFER。
        # 为避免最终 residual add 读到错误 half，这里把原始 x 镜像到另一半。
        residual_mirror_vec = _dma_visible_slot(residual_vec)
        lo.LoadImmOp.build(15, residual_mirror_vec)
        _emit_chunked_map_from_output(
            "max", total_elems=local_dim,
            first_dst_reg=15, dst_slot_base=residual_mirror_vec,
        )
        # 先看 global max(abs(x))，只有高风险层才打开 pre-square prescale。
        _emit_chunked_map_from_output(
            "abs", total_elems=local_dim,
            first_dst_reg=4, dst_slot_base=scratch_vec,
            src_slot_base=residual_vec,
        )
        if chunk_slots == 1:
            lo.ReduceOpOp.build(11, 4, _encode_reduce_imm("max", local_dim))
        else:
            for chunk in range(chunk_slots):
                active = min(8, local_dim - chunk * 8)
                if chunk > 0:
                    lo.LoadImmOp.build(12, scratch_vec + chunk)
                    src_reg = 12
                else:
                    src_reg = 4
                lo.ReduceOpOp.build(11, src_reg, _encode_reduce_imm("max", active))
                lo.StoreL1Op.build(
                    11, 0,
                    _store_word_imm(packed_slot_base + chunk // 8, chunk % 8),
                )
            _emit_reduce_packed_scalars(
                chunk_slots, packed_slot_base, temp_slot_base, reduce_op_name="max")
        _emit_global_scalar_reduce(
            num_pllus=num_pllus,
            scalar_slot=global_scalar_slot,
            load_slot_base=global_load_slot_base,
            packed_slot_base=global_packed_slot_base,
            temp_slot_base=global_temp_slot_base,
            reduce_op_name="max",
        )
        lo.StoreL1Op.build(11, 0, _store_word_imm(scratch_vec, 0))
        # sqrt(fp16_max) ≈ 255.9；按 global max(abs(x)) 选择最小够用的缩放。
        # sqrt(FP16_MAX) ≈ 255.9。prescale 需要保证 (max/prescale)² < 65504。
        # 最大 prescale=256 → 最大安全值 = 256 × 255.9 ≈ 65510 ≈ FP16 全范围。
        prescale_threshold_bits = [
            _fp16_bits(240.0),
            _fp16_bits(480.0),
            _fp16_bits(960.0),
            _fp16_bits(1920.0),
            _fp16_bits(3840.0),
            _fp16_bits(7680.0),
            _fp16_bits(15360.0),
            _fp16_bits(30720.0),
        ]
        pre_square_divs = [1.0, 2.0, 4.0, 8.0, 16.0, 32.0, 64.0, 128.0, 256.0]
        prescale_cmp_block_len = 3   # LOAD_IMM16 + CMP_R + BRANCH_IF
        prescale_case_block_len = 5  # 2×(LOAD_IMM16 + STORE_L1) + BRANCH
        total_prescale_instr = len(pre_square_divs) * prescale_case_block_len
        raw_max_word = _store_word_imm(scratch_vec, 0)
        lo.LoadL1Op.build(12, 0, raw_max_word)  # R12 = global max(abs(x)) 的 fp16 位模式
        for idx, threshold in enumerate(prescale_threshold_bits):
            _emit_load_u16_fixed(7, threshold, temp_reg=15)
            lo.CmpROp.build(11, 12, 7, 0)  # R11 = (max_bits < threshold_bits)
            remaining_cmp = (
                len(prescale_threshold_bits) - idx - 1) * prescale_cmp_block_len
            default_case_instr = prescale_case_block_len
            preceding_cases = idx * prescale_case_block_len
            branch_to_case = remaining_cmp + default_case_instr + preceding_cases + 1
            lo.BranchIfOp.build(11, branch_to_case)
        prescale_tail_jumps = [
            total_prescale_instr - prescale_case_block_len * (idx + 1) + 1
            for idx in range(len(pre_square_divs))
        ]
        for pre_square_div, branch_to_tail in zip(
            [pre_square_divs[-1], *pre_square_divs[:-1]],
            prescale_tail_jumps,
        ):
            _emit_rms_prescale_case(
                pre_square_div=pre_square_div,
                const_pre_square_slot=const_pre_square_slot,
                const_eps_adjust_slot=const_eps_adjust_slot,
                branch_to_tail=branch_to_tail,
            )
        lo.LoadL1Op.build(12, 0, raw_max_word)
        # 以下三个常量不依赖运行时 bucket（normalized rsqrt 已消除 bucket 需求），
        # 仅依赖编译期已知的 hidden_dim / eps / sum_prescale，放在 prescale dispatch
        # 尾部是为了与 LoadL1Op(raw_max_word) 共享 R12 的值。
        sum_prescale = 1.0 / _RMS_LUT_SCALE
        _emit_load_u16_fixed(15, _fp16_bits(sum_prescale))
        lo.StoreL1Op.build(15, 0, _store_word_imm(const_sum_prescale_slot, 0))
        _emit_load_u16_fixed(12, _fp16_bits(eps * hidden_dim * sum_prescale))
        lo.StoreL1Op.build(12, 0, _store_word_imm(const_eps_slot, 0))
        _emit_load_u16_fixed(12, _fp16_bits(np.sqrt(hidden_dim * sum_prescale)))
        lo.StoreL1Op.build(12, 0, _store_word_imm(const_post_lut_slot, 0))
        lo.LoadImmOp.build(15, const_pre_square_slot)
        _emit_chunked_scale_from_residual(
            total_elems=local_dim,
            residual_slot_base=residual_vec,
            scalar_reg=15,
        )
        _emit_chunked_map_from_output(
            "mul", total_elems=local_dim,
            first_dst_reg=4, dst_slot_base=scratch_vec,
        )
        # 对大值 bucket，先把每个 x^2 chunk 乘 1/4096，再做 local/global reduce。
        # 该预缩放现在始终开启，保证归约中间值不会先溢出成 inf。
        lo.LoadImmOp.build(12, const_sum_prescale_slot)
        for chunk, active in _iter_chunks(local_dim):
            lo.LoadImmOp.build(4, scratch_vec + chunk)
            lo.VecOpOp.build(4, 4, 12, _encode_vec_imm("scale", active))
        lo.LoadImmOp.build(4, scratch_vec)

        if chunk_slots == 1:
            lo.ReduceOpOp.build(11, 4, _encode_reduce_imm("sum", local_dim, fp32=True))
        else:
            for chunk in range(chunk_slots):
                active = min(8, local_dim - chunk * 8)
                if chunk > 0:
                    lo.LoadImmOp.build(12, scratch_vec + chunk)
                    src_reg = 12
                else:
                    src_reg = 4
                lo.ReduceOpOp.build(11, src_reg, _encode_reduce_imm("sum", active, fp32=True))
                lo.StoreL1Op.build(
                    11, 0,
                    _store_word_imm(packed_slot_base + chunk // 8, chunk % 8),
                )
            _emit_reduce_packed_scalars(chunk_slots, packed_slot_base, temp_slot_base)

        _emit_global_scalar_reduce(
            num_pllus=num_pllus,
            scalar_slot=global_scalar_slot,
            load_slot_base=global_load_slot_base,
            packed_slot_base=global_packed_slot_base,
            temp_slot_base=global_temp_slot_base,
        )
        lo.StoreL1Op.build(11, 0, _store_word_imm(scratch_vec, 0))
        lo.LoadImmOp.build(12, const_eps_slot)
        lo.LoadImmOp.build(7, const_eps_adjust_slot)
        lo.VecOpOp.build(12, 12, 7, _encode_vec_imm("mul", 1))
        lo.VecOpOp.build(4, 4, 12, _encode_vec_imm("add", 1))
        lo.LoadImmOp.build(12, lut_slot)
        lo.SetLutOp.build(12, 256)             # 加载 normalized rsqrt LUT ([1, 4))
        _emit_normalized_rsqrt_scalar(scratch_vec, rsqrt_temp_slot)
        lo.LoadImmOp.build(12, const_post_lut_slot)
        lo.VecOpOp.build(4, 4, 12, _encode_vec_imm("mul", 1))
        lo.LoadImmOp.build(12, const_pre_square_slot)
        lo.VecOpOp.build(4, 4, 12, _encode_vec_imm("mul", 1))
        _emit_chunked_scale_from_residual(
            total_elems=local_dim,
            residual_slot_base=residual_vec,
            scalar_reg=4,
        )
        _mark_sub_end("rmsnorm")

        # gamma 权重加载 + 逐元素乘法
        norm_idx = _ctx.norm_idx_map.get(id(op), 0)
        gamma_slot = ParamTableLayout.slot_index(
            ParamTableLayout.GAMMA_OFFSET_BASE, norm_idx)
        lo.LoadL1Op.build(7, 3, gamma_slot)     # R7 = gamma DRAM offset
        gamma_bytes = local_dim * 2             # 仅搬运当前 PLLU 的 gamma 切片
        lo.DmaReqOp.build(7, 4, _dma_imm_param(gamma_bytes))  # gamma DRAM→L1[scratch]
        lo.DmaWaitOp.build()
        gamma_compute_slot = _dma_visible_slot(scratch_vec)
        lo.LoadImmOp.build(12, gamma_compute_slot)
        _emit_chunked_inplace_vec(
            "mul", total_elems=local_dim,
            first_src2_reg=12, src2_slot_base=gamma_compute_slot,
        )


def _lower_layer_norm(op, ip):
    """LayerNormOp → mean subtraction + 委托 RmsNorm

    LayerNorm(x) = RmsNorm(x - mean(x)) * gamma
    先做全局 mean subtraction，centered x 写到 output 区，
    然后直接调用 _lower_rms_norm 处理后续（x² sum → rsqrt → gamma）。
    """
    hidden_dim = hi.LayerNormOp.hidden_dim(op)
    num_pllus = max(hi.LayerNormOp.num_pllus(op), 1)
    local_dim = max(1, hidden_dim // num_pllus)
    input_future_half = _get_i32(op, "input_future_half", 0) > 0
    chunk_slots = max(1, (local_dim + 7) // 8)
    residual_vec = _RESIDUAL_VEC_BASE
    scratch_vec = _SCRATCH_VEC_BASE
    input_slot_base = _LAYOUT.output_start >> 4
    if input_future_half:
        input_slot_base = _dma_visible_slot(input_slot_base)
    packed_slot_base = scratch_vec + chunk_slots
    packed_slots = max(1, (chunk_slots + 7) // 8)
    temp_slot_base = packed_slot_base + packed_slots
    global_scalar_slot = temp_slot_base + packed_slots
    global_load_slot_base = global_scalar_slot + 1
    global_packed_slot_base = global_load_slot_base + num_pllus
    global_packed_slots = max(1, (num_pllus + 7) // 8)
    global_temp_slot_base = global_packed_slot_base + global_packed_slots
    const_recip_dim_slot = global_temp_slot_base + global_packed_slots
    mean_vec_slot = const_recip_dim_slot + 1

    recip_dim_bits = _fp16_bits(1.0 / hidden_dim)

    with ip:
        _mark_sub_begin("layernorm_mean_sub")

        # 1. 保存原始 x 到 residual
        lo.LoadImmOp.build(6, residual_vec)
        if input_future_half:
            lo.LoadImmOp.build(15, input_slot_base)
        _emit_chunked_map_from_output(
            "max", total_elems=local_dim,
            first_dst_reg=6, dst_slot_base=residual_vec,
            src_slot_base=input_slot_base,
            first_src_reg=15 if input_future_half else 5,
        )
        residual_mirror_vec = _dma_visible_slot(residual_vec)
        lo.LoadImmOp.build(4, residual_mirror_vec)
        _emit_chunked_map_from_output(
            "max", total_elems=local_dim,
            first_dst_reg=4, dst_slot_base=residual_mirror_vec,
            src_slot_base=input_slot_base,
            first_src_reg=15 if input_future_half else 5,
        )

        # 2. 局部 sum(x) → 全局 sum → mean
        for chunk in range(chunk_slots):
            active = min(8, local_dim - chunk * 8)
            src_reg = 6 if chunk == 0 else 12
            if chunk > 0:
                lo.LoadImmOp.build(12, residual_vec + chunk)
            lo.ReduceOpOp.build(11, src_reg, _encode_reduce_imm("sum", active, fp32=True))
            lo.StoreL1Op.build(11, 0, _store_word_imm(packed_slot_base + chunk // 8, chunk % 8))
        if chunk_slots > 1:
            _emit_reduce_packed_scalars(chunk_slots, packed_slot_base, temp_slot_base, "sum")
        _emit_global_scalar_reduce(
            num_pllus=num_pllus, scalar_slot=global_scalar_slot,
            load_slot_base=global_load_slot_base,
            packed_slot_base=global_packed_slot_base,
            temp_slot_base=global_temp_slot_base, reduce_op_name="sum",
            sub_id="l2_reduce_sum_mean",
        )
        # mean = global_sum * (1/hidden_dim)
        lo.StoreL1Op.build(11, 0, _store_word_imm(global_scalar_slot, 0))
        _emit_load_u16_fixed(12, recip_dim_bits, temp_reg=15)
        lo.StoreL1Op.build(12, 0, _store_word_imm(const_recip_dim_slot, 0))
        lo.LoadImmOp.build(12, global_scalar_slot)
        lo.LoadImmOp.build(15, const_recip_dim_slot)
        lo.VecOpOp.build(12, 12, 15, _encode_vec_imm("mul", 1))
        # 读回 mean 标量
        lo.LoadL1Op.build(11, 0, _store_word_imm(global_scalar_slot, 0))

        # 3. 填充 mean → 全 lane VEC slot
        for lane in range(8):
            lo.StoreL1Op.build(11, 0, _store_word_imm(mean_vec_slot, lane))

        # 4. x - mean → output (R5 区)
        lo.LoadImmOp.build(15, mean_vec_slot)
        for chunk in range(chunk_slots):
            active = min(8, local_dim - chunk * 8)
            if chunk == 0:
                lo.VecOpOp.build(5, 6, 15, _encode_vec_imm("sub", active))
            else:
                lo.LoadImmOp.build(7, residual_vec + chunk)
                lo.LoadImmOp.build(12, chunk)
                lo.VecOpOp.build(12, 7, 15, _encode_vec_imm("sub", active))

        _mark_sub_end("layernorm_mean_sub")

    # centered x 现在在 output 区，委托 RmsNorm 处理后续
    # RmsNorm 会做: 保存residual → x² → sum → rsqrt → scale → gamma
    _lower_rms_norm(op, ip)

    # LayerNorm beta (可选): gamma 之后加 bias
    if hi.LayerNormOp.has_bias(op):
        beta_idx = _ctx.bias_idx_map.get(id(op), 0)
        beta_slot = ParamTableLayout.slot_index(
            ParamTableLayout.BIAS_OFFSET_BASE, beta_idx)
        scratch_slot = _SCRATCH_VEC_BASE
        beta_compute_slot = _dma_visible_slot(scratch_slot)
        with ip:
            lo.LoadL1Op.build(7, 3, beta_slot)
            lo.LoadImmOp.build(4, scratch_slot)
            lo.DmaReqOp.build(7, 4, _dma_imm_param(local_dim * 2))
            lo.DmaWaitOp.build()
            lo.LoadImmOp.build(12, beta_compute_slot)
            _emit_chunked_inplace_vec(
                "add", total_elems=local_dim,
                first_src2_reg=12, src2_slot_base=beta_compute_slot,
            )


def _lower_rope(op, ip):
    """RopeOp → 从 L1 预写入区读 cos/sin + rotate_half 旋转变换。

    head remap 后每 PLLU 有完整 head (head_dim 元素) 在 L1[0x0000]。
    cos/sin[position] 由 prepare_pllu_l1 预写入 L1[0x6000/0x6080]。

    Qwen RoPE 公式 (apply_rotary_pos_emb):
      rotate_half(x) = cat(-x[half:], x[:half])
      q_embed = q * cos + rotate_half(q) * sin
    展开:
      q_new[i]      = q[i]      * cos[i]      - q[i+half] * sin[i]      (i < half)
      q_new[i+half] = q[i+half] * cos[i+half] + q[i]      * sin[i+half] (i < half)

    每对 VEC slot (i, i+half_slots) 独立处理。
    """
    head_dim = hi.RopeOp.head_dim(op)
    rope_dim = hi.RopeOp.rope_dim(op)
    half_slots = rope_dim // 8 // 2  # head_dim=64,rope_dim=64 → 4; rope_dim=16 → 1

    SLOT_COS = 0x7A00 // 16   # 0x7A0
    SLOT_SIN = 0x7A80 // 16   # 0x7A8

    # scratch slots
    s_qi   = _SCRATCH_VEC_BASE + 7
    s_qj   = _SCRATCH_VEC_BASE + 8
    s_tmp1 = _SCRATCH_VEC_BASE + 9
    s_tmp2 = _SCRATCH_VEC_BASE + 10

    mul_imm  = _encode_vec_imm("mul")
    sub_imm  = _encode_vec_imm("sub")
    add_imm  = _encode_vec_imm("add")
    copy_imm = _encode_vec_imm("max")  # max(x,x) = x → copy

    with ip:
        for i in range(half_slots):
            j = i + half_slots

            # 保存原始 q[i] 和 q[j] 到 scratch
            lo.LoadImmOp.build(4, i)
            lo.LoadImmOp.build(7, s_qi)
            lo.VecOpOp.build(7, 4, 4, copy_imm)

            lo.LoadImmOp.build(4, j)
            lo.LoadImmOp.build(7, s_qj)
            lo.VecOpOp.build(7, 4, 4, copy_imm)

            # q_new[i] = q[i]*cos[i] - q[j]*sin[i]
            lo.LoadImmOp.build(10, SLOT_COS + i)
            lo.LoadImmOp.build(11, SLOT_SIN + i)
            lo.LoadImmOp.build(12, s_tmp1)
            lo.LoadImmOp.build(4, s_qi)
            lo.VecOpOp.build(12, 4, 10, mul_imm)      # tmp1 = q[i]*cos[i]
            lo.LoadImmOp.build(12, s_tmp2)
            lo.LoadImmOp.build(4, s_qj)
            lo.VecOpOp.build(12, 4, 11, mul_imm)      # tmp2 = q[j]*sin[i]
            lo.LoadImmOp.build(10, s_tmp1)
            lo.LoadImmOp.build(11, s_tmp2)
            lo.LoadImmOp.build(12, i)
            lo.VecOpOp.build(12, 10, 11, sub_imm)     # q_new[i] = tmp1 - tmp2

            # q_new[j] = q[j]*cos[j] + q[i]*sin[j]
            lo.LoadImmOp.build(10, SLOT_COS + j)
            lo.LoadImmOp.build(11, SLOT_SIN + j)
            lo.LoadImmOp.build(12, s_tmp1)
            lo.LoadImmOp.build(4, s_qj)
            lo.VecOpOp.build(12, 4, 10, mul_imm)      # tmp1 = q[j]*cos[j]
            lo.LoadImmOp.build(12, s_tmp2)
            lo.LoadImmOp.build(4, s_qi)
            lo.VecOpOp.build(12, 4, 11, mul_imm)      # tmp2 = q[i]*sin[j]
            lo.LoadImmOp.build(10, s_tmp1)
            lo.LoadImmOp.build(11, s_tmp2)
            lo.LoadImmOp.build(12, j)
            lo.VecOpOp.build(12, 10, 11, add_imm)     # q_new[j] = tmp1 + tmp2


# ============================================================
# Fused Attention (Online Softmax)
# ============================================================

def _lower_fused_attention(qk_op, softmax_op, value_op, ip):
    """融合 Q*K^T + softmax + score*V — online softmax 单循环。

    替代 _lower_attention_qk_head_local + _emit_softmax_fixed +
    _lower_attention_value_head_local，支持任意长度序列（不再限于 8 token）。

    算法 (online softmax / FlashAttention):
      max_val = -inf, sum_exp = 0, acc = 0 (vector)
      for i in 0..R2:
        score = Q·K[i] / sqrt(d)
        new_max = max(max_val, score)
        correction = exp(old_max - new_max)
        weight = exp(score - new_max)
        sum_exp = sum_exp * correction + weight
        acc = acc * correction + V[i] * weight
      output = acc / sum_exp

    寄存器分配:
      R4  = scratch (score, exp, DMA)
      R5  = output base (= 0)
      R6  = max_val (running FP16 max)
      R7  = K DMA source offset (×16B)
      R9  = V DMA source offset (×16B)
      R10 = scratch (new_max, weight)
      R11 = loop bound (R2+1)
      R12 = scratch (correction, DMA target, computation)
      R13 = saved for correction scalar slot addr
      R14 = scalar slot addr (for VEC SCALE broadcast)
      R15 = loop counter
    """
    import math

    k_size = hi.TiledGemmOp.k_size(qk_op)  # head_dim
    head_chunks = k_size // MAC_K_WIDTH     # head_dim / 8
    output_elems = max(1, _get_i32(value_op, "output_elems",
                                    hi.TiledGemmOp.m_size(value_op)))
    output_chunks = (output_elems + 7) // 8

    # 参数表 slot
    k_head_slot = ParamTableLayout.slot_index(ParamTableLayout.KV_K_HEAD_OFFSET, 0)
    v_head_slot = ParamTableLayout.slot_index(ParamTableLayout.KV_V_HEAD_OFFSET, 0)
    step_slot = ParamTableLayout.slot_index(ParamTableLayout.KV_WRITE_SIZE, 0)

    # Q/K 的 L1 地址 (同 _lower_attention_qk_head_local)
    q_compute_base = _dma_visible_slot(0)
    k_dma_slot = _LAYOUT.weight_start >> 4
    k_compute_base = _dma_visible_slot(k_dma_slot)

    # VEC slot 分配 (scratch 区)
    # 标量状态采用“FP32 标量写在 8-lane FP32 向量的 lane0，其他 lane 置 0”。
    S = _SCRATCH_VEC_BASE
    exp_scalar_slot = S + 0     # 1 slot: FP16 标量 scratch（Q 预缩放常量 / reciprocal）
    qk_acc_slot = S + 2         # 2 slots: Q·K 累加向量 → reduce 后复用为 score / weight
    qk_tmp_slot = S + 4         # 2 slots: Q·K 临时向量 / new_max
    v_dma_slot_base = S + 6     # 1 slot/chunk: V DMA 目标 (FP16)
    # 输出累加器: FP32 每 chunk 2 slots
    out_acc_base = v_dma_slot_base + output_chunks
    max_fp32_slot = out_acc_base + output_chunks * 2      # 2 slots: running max / correction
    sum_exp_fp32_slot = max_fp32_slot + 2                 # 2 slots: running sum_exp

    # DMA imm: L2→L1, base_sel=1 (KV)
    head_bytes = k_size * 2
    k_len_units = max(1, head_bytes // 16)
    k_dma_imm = ((k_len_units & 0x3FF) | ((1 & 0x3) << 10) | ((2 & 0x3) << 12))
    v_chunk_dma_imm = ((1 & 0x3FF) | ((1 & 0x3) << 10) | ((2 & 0x3) << 12))

    # VEC imm
    use_fp32 = ATTENTION_FP32_ACCUM
    if use_fp32:
        mul_imm = _encode_vec_imm("mul", output_fp32=True)
        add_fp32_imm = _encode_vec_imm("add", input_fp32=True, output_fp32=True)
        scale_to_fp32 = _encode_vec_imm("scale", output_fp32=True)
        scale_fp32_fp32 = _encode_vec_imm("scale",
                                           input_fp32=True, output_fp32=True)
        f32_to_f16 = _encode_vec_imm("max", input_fp32=True, output_fp32=False)
    else:
        mul_imm = _encode_vec_imm("mul")
        add_fp16_imm = _encode_vec_imm("add")
        scale_fp16 = _encode_vec_imm("scale")

    scale_1lane = _encode_vec_imm("scale", active_lanes=1)
    add_1lane = _encode_vec_imm("add", active_lanes=1)
    sub_imm = _encode_vec_imm("sub")
    sub_fp32_1lane = _encode_vec_imm("sub", active_lanes=1,
                                     input_fp32=True, output_fp32=True)
    add_fp32_1lane = _encode_vec_imm("add", active_lanes=1,
                                     input_fp32=True, output_fp32=True)
    scale_fp32_1lane = _encode_vec_imm("scale", active_lanes=1,
                                       input_fp32=True, output_fp32=True)
    max_fp32_1lane = _encode_vec_imm("max", active_lanes=1,
                                     input_fp32=True, output_fp32=True)
    f16_to_f32_1lane = _encode_vec_imm("max", active_lanes=1, output_fp32=True)
    f32_to_f16_1lane = _encode_vec_imm("max", active_lanes=1,
                                       input_fp32=True, output_fp32=False)
    zero_fp32_1lane = _encode_vec_imm("sub", active_lanes=1, output_fp32=True)
    lut_fp32_1lane = _encode_lut_exec_imm(1, input_fp32=True, output_fp32=True)

    sqrt_hd = int(math.sqrt(k_size))
    q_scale_bits = _fp16_bits(1.0 / float(sqrt_hd))

    # REDUCE imm
    reduce_sum_fp32 = (8 << 3) | 0 | (1 << 7)  # SUM, length=8, fp32
    reduce_max_2 = (2 << 3) | 1  # MAX, length=2
    reduce_sum_fp32_to_l1 = _encode_reduce_imm(
        "sum", 8, fp32=True, input_fp32=True, output_fp32_to_l1=True)

    with ip:
        # ==================== PROLOGUE ====================

        # SET_LUT: exp 表 (layer 内第 2 个 SET_LUT)
        # 从 softmax_op 读 lut_addr (l1_allocation 为 SoftmaxOp 分配 exp slot 在 lut_addr)
        lut_addr = _get_l1(softmax_op, "lut_addr", _LAYOUT.lut_start)
        lut_slot = lut_addr >> 4
        lo.LoadImmOp.build(12, lut_slot)
        lo.SetLutOp.build(12, 256)

        # R11 = R2 + 1
        lo.LoadImmOp.build(4, 1)
        lo.AddROp.build(11, 2, 4)

        # R15 = 0
        lo.LoadImmOp.build(15, 0)

        # 先把 Q 预缩放到 Q/sqrt(head_dim)，避免 score reduce 在缩放前先溢出。
        _emit_load_u16_fixed(12, q_scale_bits)
        lo.StoreL1Op.build(12, 0, _store_word_imm(exp_scalar_slot, 0))
        lo.LoadImmOp.build(14, exp_scalar_slot)
        for c in range(head_chunks):
            qs = q_compute_base + c
            lo.LoadImmOp.build(4, qs)
            lo.VecOpOp.build(4, 4, 14, _encode_vec_imm("scale"))

        # running max = -65504 (FP32 lane0), sum_exp = 0 (FP32 lane0)
        lo.LoadImm16Op.build(6, _fp16_bits(-65504.0))
        lo.StoreL1Op.build(6, 0, _store_word_imm(exp_scalar_slot, 0))
        lo.LoadImmOp.build(14, exp_scalar_slot)
        lo.LoadImmOp.build(4, max_fp32_slot)
        lo.VecOpOp.build(4, 14, 14, f16_to_f32_1lane)
        lo.LoadImmOp.build(4, sum_exp_fp32_slot)
        lo.VecOpOp.build(4, 5, 5, zero_fp32_1lane)

        # 清零输出累加器
        for c in range(output_chunks):
            oa = out_acc_base + c * 2
            lo.LoadImmOp.build(4, oa)
            lo.VecOpOp.build(4, 5, 5, _encode_vec_imm("sub", output_fp32=True))

        # R7 = K head offset, R9 = V head offset
        lo.LoadL1Op.build(7, 3, k_head_slot)
        lo.LoadL1Op.build(9, 3, v_head_slot)

        # ==================== LOOP ====================
        loop_instr_count = 0
        lo.NopOp.build()  # branch target

        # --- 1. DMA K[R15] → L1 ---
        lo.LoadImmOp.build(12, k_dma_slot);       loop_instr_count += 1
        lo.DmaReqOp.build(7, 12, k_dma_imm);      loop_instr_count += 1
        lo.DmaWaitOp.build();                      loop_instr_count += 1

        # --- 2. Q·K 点积 → R4 (score scalar) ---
        for c in range(head_chunks):
            qs = q_compute_base + c
            ks = k_compute_base + c
            if c == 0:
                lo.LoadImmOp.build(4, qs);         loop_instr_count += 1
                lo.LoadImmOp.build(10, ks);        loop_instr_count += 1
                lo.LoadImmOp.build(12, qk_acc_slot); loop_instr_count += 1
                lo.VecOpOp.build(12, 4, 10, mul_imm)
                loop_instr_count += 1
            else:
                lo.LoadImmOp.build(4, qs);         loop_instr_count += 1
                lo.LoadImmOp.build(10, ks);        loop_instr_count += 1
                lo.LoadImmOp.build(12, qk_tmp_slot); loop_instr_count += 1
                lo.VecOpOp.build(12, 4, 10, mul_imm)
                loop_instr_count += 1
                lo.LoadImmOp.build(4, qk_acc_slot); loop_instr_count += 1
                if use_fp32:
                    lo.VecOpOp.build(4, 4, 12, add_fp32_imm)
                else:
                    lo.VecOpOp.build(4, 4, 12, add_fp16_imm)
                loop_instr_count += 1

        # FP32 横向求和，结果作为 FP32 标量原地写回 qk_acc_slot(lane0)
        lo.LoadImmOp.build(12, qk_acc_slot);           loop_instr_count += 1
        lo.ReduceOpOp.build(4, 12, reduce_sum_fp32_to_l1); loop_instr_count += 1

        # --- 3. Online softmax: running max / correction / weight (FP32) ---
        # new_max = max(running_max, score)
        lo.LoadImmOp.build(10, max_fp32_slot);         loop_instr_count += 1
        lo.LoadImmOp.build(12, qk_acc_slot);           loop_instr_count += 1
        lo.LoadImmOp.build(4, qk_tmp_slot);            loop_instr_count += 1
        lo.VecOpOp.build(4, 10, 12, max_fp32_1lane);   loop_instr_count += 1

        # correction = old_max - new_max  （写回 max_fp32_slot）
        lo.LoadImmOp.build(10, max_fp32_slot);         loop_instr_count += 1
        lo.LoadImmOp.build(12, qk_tmp_slot);           loop_instr_count += 1
        lo.LoadImmOp.build(4, max_fp32_slot);          loop_instr_count += 1
        lo.VecOpOp.build(4, 10, 12, sub_fp32_1lane);   loop_instr_count += 1

        # weight = score - new_max  （写回 qk_acc_slot）
        lo.LoadImmOp.build(10, qk_acc_slot);           loop_instr_count += 1
        lo.LoadImmOp.build(12, qk_tmp_slot);           loop_instr_count += 1
        lo.LoadImmOp.build(4, qk_acc_slot);            loop_instr_count += 1
        lo.VecOpOp.build(4, 10, 12, sub_fp32_1lane);   loop_instr_count += 1

        # exp(correction), exp(weight) 保持 FP32
        lo.LoadImmOp.build(12, max_fp32_slot);         loop_instr_count += 1
        lo.LutExecOp.build(12, 12, lut_fp32_1lane);    loop_instr_count += 1
        lo.LoadImmOp.build(12, qk_acc_slot);           loop_instr_count += 1
        lo.LutExecOp.build(12, 12, lut_fp32_1lane);    loop_instr_count += 1

        # --- 4. Update sum_exp (FP32 scalar lane0) ---
        lo.LoadImmOp.build(14, max_fp32_slot);         loop_instr_count += 1
        lo.LoadImmOp.build(4, sum_exp_fp32_slot);      loop_instr_count += 1
        lo.VecOpOp.build(4, 4, 14, scale_fp32_1lane);  loop_instr_count += 1
        lo.LoadImmOp.build(14, qk_acc_slot);           loop_instr_count += 1
        lo.VecOpOp.build(4, 4, 14, add_fp32_1lane);    loop_instr_count += 1

        # --- 5. Correct output accumulators: acc *= correction ---
        lo.LoadImmOp.build(14, max_fp32_slot);         loop_instr_count += 1
        for c in range(output_chunks):
            oa = out_acc_base + c * 2
            lo.LoadImmOp.build(4, oa);                 loop_instr_count += 1
            lo.VecOpOp.build(4, 4, 14, scale_fp32_fp32)
            loop_instr_count += 1

        # --- 6. DMA V[R15] → L1 (所有 output chunks) ---
        for c in range(output_chunks):
            vt = v_dma_slot_base + c
            lo.LoadImmOp.build(12, vt);            loop_instr_count += 1
            lo.DmaReqOp.build(9, 12, v_chunk_dma_imm)
            loop_instr_count += 1
            lo.DmaWaitOp.build();                  loop_instr_count += 1
            if c < output_chunks - 1:
                # V cache 中下一 chunk = offset + 1
                lo.LoadImmOp.build(4, 1);          loop_instr_count += 1
                lo.AddROp.build(9, 9, 4);          loop_instr_count += 1
        # 回退 chunk 偏移 (下次循环重新从 V head base + step 开始)
        if output_chunks > 1:
            lo.LoadImmOp.build(4, output_chunks - 1); loop_instr_count += 1
            lo.SubROp.build(9, 9, 4);              loop_instr_count += 1

        # --- 7. Accumulate: acc += V * weight ---
        # V 向量仍是 FP16，而 VEC SCALE 的 input_fp32 位会同时作用到 A/B。
        # 因此先把 FP32 weight 标量降到 FP16 scratch，再用 FP16 标量广播乘 V，
        # 输出保持 FP32 写入临时/累加器。
        lo.LoadImmOp.build(12, qk_acc_slot);       loop_instr_count += 1
        lo.LoadImmOp.build(4, exp_scalar_slot);    loop_instr_count += 1
        lo.VecOpOp.build(4, 12, 12, f32_to_f16_1lane); loop_instr_count += 1
        lo.LoadImmOp.build(14, exp_scalar_slot);   loop_instr_count += 1
        for c in range(output_chunks):
            vc = _dma_visible_slot(v_dma_slot_base + c)
            oa = out_acc_base + c * 2
            lo.LoadImmOp.build(12, vc);            loop_instr_count += 1
            lo.LoadImmOp.build(4, max_fp32_slot);  loop_instr_count += 1
            if use_fp32:
                # temp = V * weight (→FP32)
                lo.VecOpOp.build(4, 12, 14, scale_to_fp32)
                loop_instr_count += 1
                # acc += temp
                lo.LoadImmOp.build(12, oa);        loop_instr_count += 1
                lo.VecOpOp.build(12, 12, 4, add_fp32_imm)
                loop_instr_count += 1
            else:
                lo.VecOpOp.build(4, 12, 14, scale_fp16)
                loop_instr_count += 1
                lo.LoadImmOp.build(12, oa);        loop_instr_count += 1
                lo.VecOpOp.build(12, 12, 4, add_fp16_imm)
                loop_instr_count += 1

        # running max = new_max (qk_tmp_slot → max_fp32_slot)
        lo.LoadImmOp.build(10, qk_tmp_slot);       loop_instr_count += 1
        lo.LoadImmOp.build(4, max_fp32_slot);      loop_instr_count += 1
        lo.VecOpOp.build(4, 10, 10, max_fp32_1lane); loop_instr_count += 1

        # --- 8. Advance offsets + counter ---
        lo.LoadL1Op.build(12, 3, step_slot);       loop_instr_count += 1
        lo.AddROp.build(7, 7, 12);                 loop_instr_count += 1
        lo.AddROp.build(9, 9, 12);                 loop_instr_count += 1
        lo.LoadImmOp.build(4, 1);                  loop_instr_count += 1
        lo.AddROp.build(15, 15, 4);                loop_instr_count += 1
        lo.CmpROp.build(4, 15, 11, 0);            loop_instr_count += 1
        lo.BranchIfOp.build(4, -loop_instr_count)

        # ==================== EPILOGUE ====================
        # SET_LUT: reciprocal 表 (layer 内第 3 个 SET_LUT)
        # 用 SoftmaxOp 第 2 个 LUT slot (l1.lut_addr_2), 与 prepare_pllu_l1
        # 加载的 reciprocal LUT data 对齐
        lut_addr_recip = _get_l1(softmax_op, "lut_addr_2", _LAYOUT.lut_start)
        lut_slot_recip = lut_addr_recip >> 4
        lo.LoadImmOp.build(12, lut_slot_recip)
        lo.SetLutOp.build(12, 256)

        # 将 FP32 sum_exp 标量降到 FP16 scratch，再复用现有 reciprocal 路径
        lo.LoadImmOp.build(12, sum_exp_fp32_slot)
        lo.LoadImmOp.build(4, exp_scalar_slot)
        lo.VecOpOp.build(4, 12, 12, f32_to_f16_1lane)
        lo.LoadL1Op.build(4, 0, _store_word_imm(exp_scalar_slot, 0))

        # Normalized reciprocal: 提取尾数到 [1.0, 2.0)
        # FP16: [S(1)][E(5)][M(10)], 1.0 = 0x3C00
        lo.LoadImm16Op.build(12, 0x03FF)          # mantissa mask
        lo.AndROp.build(10, 4, 12)                # R10 = mantissa bits
        lo.LoadImm16Op.build(12, 0x3C00)          # FP16 1.0
        lo.OrROp.build(10, 10, 12)                # R10 = 1.xxx ∈ [1.0, 2.0)

        # LUT reciprocal
        lo.StoreL1Op.build(10, 0, _store_word_imm(exp_scalar_slot, 0))
        lo.LoadImmOp.build(12, exp_scalar_slot)
        lo.LutExecOp.build(12, 12, 1)
        lo.LoadL1Op.build(10, 0, _store_word_imm(exp_scalar_slot, 0))
        # R10 = 1/normalized ∈ (0.5, 1.0]

        # 调整指数: R10 = R10 / 2^(e-15)
        lo.ShrROp.build(12, 4, 10)                # R12 = sum_exp >> 10
        lo.LoadImmOp.build(4, 0x1F)
        lo.AndROp.build(12, 12, 4)                # R12 = biased exponent
        lo.LoadImmOp.build(4, 15)
        lo.SubROp.build(12, 12, 4)                # R12 = e - 15
        lo.ShlROp.build(12, 12, 10)               # R12 = (e-15) << 10
        lo.SubROp.build(10, 10, 12)               # R10 = reciprocal adjusted
        # R10 = 1/sum_exp

        # 广播 1/sum_exp 到 scalar slot
        lo.StoreL1Op.build(10, 0, _store_word_imm(exp_scalar_slot, 0))
        lo.LoadImmOp.build(14, exp_scalar_slot)

        # Scale 各 chunk → 输出
        for c in range(output_chunks):
            oa = out_acc_base + c * 2
            lo.LoadImmOp.build(12, oa)
            if use_fp32:
                lo.VecOpOp.build(12, 12, 12, f32_to_f16)
            if c == 0:
                lo.VecOpOp.build(5, 12, 14, _encode_vec_imm("scale"))
            else:
                lo.LoadImmOp.build(4, c)
                lo.VecOpOp.build(4, 12, 14, _encode_vec_imm("scale"))

        # 恢复被 fused loop 占用的寄存器 (init_sequence 约定)
        # R4 = VEC scratch 区地址 (gamma DMA 目标)
        lo.LoadImmOp.build(4, _SCRATCH_VEC_BASE)
        # R6 = 残差缓冲 VEC 地址 (elementwise add 依赖)
        lo.LoadImmOp.build(6, _RESIDUAL_VEC_BASE)
        # R9 = MAC 激活 L1 地址 = output_buf (DMA/MAC 依赖)
        output_addr = _get_l1(qk_op, "output_addr")
        lo.LoadImmOp.build(9, output_addr >> 4)


# ============================================================
# 简单 lowering 辅助
# ============================================================

def _lower_simple(builder_fn):
    """为只需单条 PlluLow 指令的 op 创建 lowering 函数"""
    def _lower(op, ip):
        with ip:
            builder_fn(op)
    return _lower


def _lower_cond_branch(op, ip):
    """CondBranchOp → CMP_R + BRANCH_IF 条件跳过序列

    condition 格式:
      "pllu_active_lt N"  — R1 < N 时活跃（不跳），R1 >= N 则跳过
      "pllu_mod N == V"   — R1 % N == V 时活跃（不跳），否则跳过

    生成指令:
      pllu_active_lt N:
        LOAD_IMM R14, N
        CMP_R R14, R1, R14, 0    # R14 = (R1 < N) ? 1 : 0
        BRANCH_IF R14, 1          # if R14!=0 (活跃) skip next branch
        BRANCH_IF R0, skip_count  # 无条件跳过 (R0 永远为 0? 不对)

    实际上需要反转逻辑: 非活跃时跳过。
      LOAD_IMM R14, N
      CMP_R R14, R1, R14, 0      # R14 = (R1 < N) ? 1 : 0
      BRANCH_IF R14, skip_count+1 # if 活跃 (R14!=0), 跳过下面的跳转
      ... 但 skip_count+1 会超出

    更简洁的方案: 生成 "非活跃则跳" 的单次判断:
      pllu_active_lt N → 跳过条件: R1 >= N
        LOAD_IMM R14, N
        CMP_R R14, R14, R1, 0    # R14 = (N < R1) ? 1 : 0  → R1 > N
                                  # 但 CMP_R 只有 < 和 ==，没有 >=

    最终方案: 用 CMP_R(mode=0) 得到 (R1 < N)，然后 BRANCH_IF 跳过。
    活跃 = R1 < N → R14 = 1，不跳。非活跃 = R1 >= N → R14 = 0，不跳？

    BRANCH_IF 语义: if R[src1] != 0 then jump。所以:
      R14 = (R1 < N) → 活跃 = 1, 非活跃 = 0
      我们需要非活跃时跳转 → if R14 == 0 jump
      但 BRANCH_IF 只支持 != 0

    所以需要取反: R14 = 1 - R14，或用 CMP_R(mode=1) 配合:
      CMP_R R14, R1, R14, 0  → R14 = (R1 < N) ? 1 : 0
      如果 R14=1（活跃），不跳；如果 R14=0（非活跃），需跳。
      用 SUB 取反: R14 = 1 - R14 → 活跃=0, 非活跃=1
      BRANCH_IF R14, skip_count → 非活跃跳过
    """
    import re

    condition = hi.CondBranchOp.condition(op)
    skip_count = hi.CondBranchOp.skip_count(op)
    if skip_count <= 0:
        skip_count = 1  # 默认跳过 1 条指令

    with ip:
        m_lt = re.match(r"pllu_active_lt\s+(\d+)", condition)
        m_mod = re.match(r"pllu_mod\s+(\d+)\s*==\s*(\d+)", condition)

        if m_lt:
            # pllu_active_lt N: R1 < N 时活跃，R1 >= N 时跳过
            n = int(m_lt.group(1))
            lo.LoadImmOp.build(14, n)             # R14 = N
            lo.CmpROp.build(14, 1, 14, 0)         # R14 = (R1 < R14) ? 1 : 0
            # R14=1 → 活跃, R14=0 → 非活跃
            # 取反: R14 = 1 - R14 (用 LOAD_IMM R12,1 + SUB_R)
            lo.LoadImmOp.build(12, 1)              # R12 = 1
            lo.SubROp.build(14, 12, 14)            # R14 = 1 - R14
            lo.BranchIfOp.build(14, skip_count)    # if 非活跃 jump +skip_count

        elif m_mod:
            # pllu_mod N == V: R1 % N == V 时活跃，否则跳过
            # 硬件无 MOD 指令, 用 AND(N-1) 模拟 (要求 N 为 2 的幂)
            # 非 2 的幂用 MUL+SUB 模拟: R14 = R1 - (R1/N)*N
            n = int(m_mod.group(1))
            v = int(m_mod.group(2))
            if n > 0 and (n & (n - 1)) == 0:
                # N 是 2 的幂: R14 = R1 & (N-1)
                lo.LoadImmOp.build(14, n - 1)          # R14 = N-1 (掩码)
                lo.AndROp.build(14, 1, 14)             # R14 = R1 & (N-1)
            else:
                # 非 2 的幂: R14 = R1 - (R1/N)*N
                # 用 CMP_R(mode=0) 逐步比较实现除法太复杂
                # 实际场景中 GQA group_size 都是 2 的幂, 这里用 fallback
                lo.LoadImmOp.build(14, n)              # R14 = N
                lo.LoadImmOp.build(12, 0)              # R12 = 0 (商)
                # 简化: 循环减法 R14 = R1, 减 N 直到 < N
                # 硬件不支持循环, 用展开: 最多 64/N 次
                # 但这会生成太多指令。限制: 仅支持 2 的幂
                import warnings
                warnings.warn(
                    f"CondBranchOp pllu_mod: N={n} 不是 2 的幂, "
                    f"当前仅支持 2 的幂。生成 AND 近似。",
                    UserWarning, stacklevel=2,
                )
                mask = n - 1
                lo.LoadImmOp.build(14, mask)
                lo.AndROp.build(14, 1, 14)
            lo.LoadImmOp.build(12, v)              # R12 = V
            lo.CmpROp.build(14, 14, 12, 1)         # R14 = (R14 == R12) ? 1 : 0
            # R14=1 → 活跃, R14=0 → 非活跃, 取反后跳转
            lo.LoadImmOp.build(12, 1)              # R12 = 1
            lo.SubROp.build(14, 12, 14)            # R14 = 1 - R14
            lo.BranchIfOp.build(14, skip_count)    # if 非活跃 jump +skip_count

        else:
            import warnings
            warnings.warn(
                f"CondBranchOp 无法解析条件: '{condition}'，生成 NOP",
                UserWarning,
                stacklevel=2,
            )
            lo.NopOp.build()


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
    # 现有 ops（从旧 lowering.py 移植）
    hi.ElementwiseOp.OPERATION_NAME: _lower_elementwise,
    hi.BiasAddOp.OPERATION_NAME: _lower_bias_add,
    hi.ActivationOp.OPERATION_NAME: _lower_activation,
    hi.BarrierHighOp.OPERATION_NAME: _lower_barrier,
    hi.ReduceHighOp.OPERATION_NAME: _lower_reduce,
    hi.LayerLoopOp.OPERATION_NAME: _lower_layer_loop,
    hi.SoftmaxOp.OPERATION_NAME: _lower_softmax,
    hi.RmsNormOp.OPERATION_NAME: _lower_rms_norm,
    hi.LayerNormOp.OPERATION_NAME: _lower_layer_norm,
    hi.RopeOp.OPERATION_NAME: _lower_rope,
    hi.CondBranchOp.OPERATION_NAME: _lower_cond_branch,
    "pllu_high.halt": _lower_simple(lambda op: lo.HaltOp.build()),
    "pllu_high.nop": _lower_simple(lambda op: lo.NopOp.build()),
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
    R4 = VEC scratch 区 L1 地址（保留给 gamma/bias/RMSNorm scratch）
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
        scratch_addr = _SCRATCH_VEC_BASE << 4
        lo.LoadImmOp.build(4, scratch_addr >> 4)
        # R6 = 残差缓冲 VEC 地址 (elementwise add 的 src2)
        lo.LoadImmOp.build(6, _RESIDUAL_VEC_BASE)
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

        # 重建 pass 上下文: RmsNormOp/BiasAddOp 按出现顺序分配参数表 slot
        global _ctx
        _ctx = LoweringContext(norm_idx_map={}, bias_idx_map={})
        norm_counter = 0
        bias_counter = 0
        in_m_loop = False

        # 转为索引迭代以支持 attention 融合 (前瞻 2 个 op)
        skip_set = set()
        for idx, op in enumerate(ops_to_lower):
            if id(op) in skip_set:
                continue
            op_name = str(op.name)
            if op_name == "func.return":
                continue

            if op_name in (hi.RmsNormOp.OPERATION_NAME,
                          hi.LayerNormOp.OPERATION_NAME):
                _ctx.norm_idx_map[id(op)] = norm_counter % 2
                norm_counter += 1
                if (op_name == hi.LayerNormOp.OPERATION_NAME
                        and hi.LayerNormOp.has_bias(op)):
                    _ctx.bias_idx_map[id(op)] = bias_counter
                    bias_counter += 1
            if op_name == hi.BiasAddOp.OPERATION_NAME:
                _ctx.bias_idx_map[id(op)] = bias_counter
                bias_counter += 1

            # --- Fused attention 检测: QK + Softmax + Value ---
            if (op_name == hi.TiledGemmOp.OPERATION_NAME
                    and _get_i32(op, "attn_qk_head_local", 0) > 0
                    and idx + 2 < len(ops_to_lower)):
                next1 = ops_to_lower[idx + 1]
                next2 = ops_to_lower[idx + 2]
                if (str(next1.name) == hi.SoftmaxOp.OPERATION_NAME
                        and hi.SoftmaxOp.length_symbolic(next1) > 0
                        and str(next2.name) == hi.TiledGemmOp.OPERATION_NAME
                        and _get_i32(next2, "attn_value_head_local", 0) > 0):
                    ip = InsertionPoint(op)
                    _lower_fused_attention(op, next1, next2, ip)
                    skip_set.add(id(next1))
                    skip_set.add(id(next2))
                    op.erase()
                    next1.erase()
                    next2.erase()
                    continue

            lower_fn = _LOWERING_MAP.get(op_name)
            if lower_fn is not None:
                ip = InsertionPoint(op)
                if op_name == hi.DmaLoadWeightOp.OPERATION_NAME:
                    _lower_dma_load_weight(op, ip, reset_m_offset=not in_m_loop)
                else:
                    lower_fn(op, ip)
                if op_name == hi.TileLoopOp.OPERATION_NAME and hi.TileLoopOp.dim(op) == "m":
                    in_m_loop = True
                elif op_name == hi.TileLoopEndOp.OPERATION_NAME and hi.TileLoopEndOp.dim(op) == "m":
                    in_m_loop = False
                op.erase()
            else:
                print(f"[op_lowering] 未处理的 op: {op_name}", file=sys.stderr)

    return module
