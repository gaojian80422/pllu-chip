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
from pllu_compiler.core.l1_layout import ParamTableLayout, L1Layout, MAC_K_WIDTH, _WEIGHT_BYTES_PER_K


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

# RmsNormOp id → norm_idx 映射 (由 op_lowering_pass 填充)
_norm_idx_map = {}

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

    mac_imm = _PRECISION_TO_MAC_IMM.get(precision, 0) | (1 << 4)  # dequant
    mac_k_steps = k_size // MAC_K_WIDTH

    with ip:
        # Prologue: 从参数表读 DRAM 偏移和 step
        weight_offset_slot = ParamTableLayout.slot_index(
            ParamTableLayout.WEIGHT_OFFSET_BASE, proj_idx)
        step_slot = ParamTableLayout.slot_index(
            ParamTableLayout.STEP_UNITS_BASE, proj_idx)
        lo.LoadL1Op.build(7, 3, weight_offset_slot)   # R7 = DRAM 偏移
        lo.LoadL1Op.build(12, 3, step_slot)            # R12 = step

        # R15 = 0 (循环计数器)
        lo.LoadImmOp.build(15, 0)

        # --- 循环顶部 (NOP 作为 BRANCH_IF 跳转目标) ---
        lo.NopOp.build()

        # DMA: 加载权重/KV数据到 L1
        wbpk = _WEIGHT_BYTES_PER_K[precision]
        dma_size = k_size * wbpk
        length_units = max(1, dma_size // 16)
        dma_imm = ((length_units & 0x3FF)
                   | ((dma_base_sel & 0x3) << 10)
                   | ((dma_direction & 0x3) << 12))
        lo.DmaReqOp.build(7, 8, dma_imm)
        lo.DmaWaitOp.build()

        # MAC
        lo.MacConfigOp.build(mac_imm)
        lo.LoadImmOp.build(12, 0)   # R12 = scale addr (覆盖 step)
        lo.MacSetScaleOp.build(12)
        lo.MacStartOp.build(8, 9, mac_k_steps)

        # 推进 DMA 偏移: R7 += step (重新加载 step)
        lo.LoadL1Op.build(12, 3, step_slot)
        lo.AddROp.build(7, 7, 12)

        # 推进计数器: R15 += 1
        lo.LoadImmOp.build(4, 1)
        lo.AddROp.build(15, 15, 4)

        # CMP_R: R4 = (R15 < R{symbolic_reg}) ? 1 : 0, mode=0 (LT)
        lo.CmpROp.build(4, 15, symbolic_reg, 0)

        # BRANCH_IF: if R4 != 0, jump back to NOP
        # 指令数: NOP(1) + DMA_REQ(1) + DMA_WAIT(1) + MAC_CONFIG(1) +
        # LOAD_IMM(1) + MAC_SET_SCALE(1) + MAC_START(1) + LOAD_L1(1) +
        # ADD_R(1) + LOAD_IMM(1) + ADD_R(1) + CMP_R(1) = 12
        lo.BranchIfOp.build(4, -12)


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
                output_addr = _LAYOUT.output_start
                output_slot = output_addr >> 4
                # R14 在循环内被 StoreTileResult 递增，需回退到初始 L2 base
                lo.LoadImmOp.build(4, length_units)
                lo.SubROp.build(14, 14, 4)  # R14 -= total_stored

                if length_units <= 3:
                    # 小 readback: L2_LOAD_V 直接写计算侧（无需 SWAP_BUFFER）
                    # R9=0=output_start/16, 第一个单元用 R9
                    lo.L2LoadVOp.build(dst=9, src1=14, imm=0)
                    for i in range(1, length_units):
                        lo.LoadImmOp.build(4, output_slot + i)
                        lo.L2LoadVOp.build(dst=4, src1=14, imm=i)
                else:
                    # 大 readback: DMA_REQ + SWAP_BUFFER（gate/up 等 ffn 投影）
                    direction = 2  # L2_TO_L1
                    rb_base_sel = 3  # L2_DIRECT
                    rb_dma_imm = (length_units & 0x3FF) | ((rb_base_sel & 0x3) << 10) | ((direction & 0x3) << 12)
                    lo.LoadImmOp.build(4, output_slot)
                    lo.DmaReqOp.build(14, 4, rb_dma_imm)
                    lo.DmaWaitOp.build()
                    lo.SwapBufferOp.build()

                # 恢复 R13 = R14 (重置写入位置)
                lo.AddROp.build(13, 14, 0)  # R13 = R14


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

    kv_read > 0 时走 KV cache 加载路径
    """
    kv_read = hi.InputLoadOp.kv_read(op)

    if kv_read > 0:
        _lower_kv_load(op, ip, kv_read)
        return

    # 原有逻辑: L2→L1 (分布式 matmul 输入加载)
    size = hi.InputLoadOp.size(op)
    length_units = max(1, size // 16)
    direction = 2  # L2→L1
    dma_imm = (length_units & 0x3FF) | ((direction & 0x3) << 12)
    with ip:
        lo.DmaReqOp.build(10, 9, dma_imm)  # src=R10(L2 input), dst=R9(activation)
        lo.DmaWaitOp.build()


def _lower_kv_store(op, ip, kv_type):
    """KV cache store: L1[output] → L2[KV_BASE + head_offset + pos_offset]

    kv_type: 1=K cache, 2=V cache

    生成指令:
      LOAD_L1 R12, R3, param_kv_head_offset   # Per-PLLU head 偏移
      ADD_R   R12, R12, R10                    # + pos_write_offset (R10 由 RISC-V 设)
      LOAD_L1 R4, R3, param_kv_write_size     # DMA 长度 (从参数表)
      DMA_REQ R5, R12, imm(dir=3, base_sel=1) # L1→L2 via KV base
      DMA_WAIT

    R5 = 主数据区 (L1 output), R12 = scratch
    """
    # 选择参数表 slot: K head 或 V head 偏移
    if kv_type == 1:
        head_slot = ParamTableLayout.slot_index(ParamTableLayout.KV_K_HEAD_OFFSET, 0)
    else:
        head_slot = ParamTableLayout.slot_index(ParamTableLayout.KV_V_HEAD_OFFSET, 0)
    write_size_slot = ParamTableLayout.slot_index(ParamTableLayout.KV_WRITE_SIZE, 0)

    # DMA imm: 使用 op 中的 size 计算 length_units
    size = hi.DmaStoreResultOp.size(op)
    length_units = max(1, size // 16)
    direction = 3   # L1→L2
    base_sel = 1    # KV base
    dma_imm = (length_units & 0x3FF) | ((base_sel & 0x3) << 10) | ((direction & 0x3) << 12)

    with ip:
        # 读 head 偏移 → R12
        lo.LoadL1Op.build(12, 3, head_slot)       # R12 = head offset (×16B)
        lo.AddROp.build(12, 12, 10)                # R12 += R10 (pos_write_offset)
        # 读 write size (从参数表, 保持通用性)
        lo.LoadL1Op.build(4, 3, write_size_slot)   # R4 = write size (units)
        # DMA: R5(L1 src) → R12(L2 dst), dir=3(L1→L2), base_sel=1(KV)
        lo.DmaReqOp.build(5, 12, dma_imm)
        lo.DmaWaitOp.build()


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
        # 读 head 偏移 → R10 (覆盖, 但 load 在 store 之后)
        lo.LoadL1Op.build(10, 3, head_slot)    # R10 = head offset (×16B)
        lo.DmaReqOp.build(10, 9, dma_imm)     # L2[KV_BASE+R10*16] → L1[R9]
        lo.DmaWaitOp.build()


def _lower_dma_store_result(op, ip):
    """DmaStoreResultOp → load_imm(src) + load_imm(dst) + dma_req + dma_wait

    kv_store > 0 时走 KV cache 写入路径 (L1→L2)
    """
    kv_store = hi.DmaStoreResultOp.kv_store(op)

    if kv_store > 0:
        _lower_kv_store(op, ip, kv_store)
        return

    # 原有逻辑: L1→DRAM
    src_addr = hi.DmaStoreResultOp.src_addr(op)
    dst_offset = hi.DmaStoreResultOp.dst_offset(op)
    size = hi.DmaStoreResultOp.size(op)
    base_sel = hi.DmaStoreResultOp.base_sel(op)
    length_units = max(1, size // 16)
    direction = 1  # L1 → DRAM
    dma_imm = (length_units & 0x3FF) | ((base_sel & 0x3) << 10) | ((direction & 0x3) << 12)
    with ip:
        lo.LoadImmOp.build(4, src_addr >> 4)  # R4 as scratch (preserve R3=param base)
        lo.LoadImmOp.build(12, dst_offset)
        lo.DmaReqOp.build(4, 12, dma_imm)
        lo.DmaWaitOp.build()


def _lower_store_tile_result(op, ip):
    """StoreTileResultOp → L1→L2 DMA 写回当前 M 块结果

    R13 = per-PLLU L2 输出基地址 (由推理驱动预设)
    每次写 m_tile (8) 个 FP16 元素到 L2[R13]，然后 R13 += 1 unit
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
            lo.L2StoreVOp.build(src2=9, src1=14, imm=0)
        else:
            # 多单元: 第一个用 R9, 后续用 R4 递增
            lo.L2StoreVOp.build(src2=9, src1=14, imm=0)
            for i in range(1, length_units):
                lo.LoadImmOp.build(4, l1_slot + i)
                lo.L2StoreVOp.build(src2=4, src1=14, imm=i)
        # R14 += length_units (推进 L2 输出写入位置)
        lo.LoadImmOp.build(4, length_units)
        lo.AddROp.build(14, 14, 4)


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


def _dma_imm_gamma(size_bytes):
    """gamma DMA imm 编码: DRAM→L1, base_sel=0"""
    length_units = max(1, size_bytes // 16)
    direction = 0   # DRAM → L1
    base_sel = 0
    return (length_units & 0x3FF) | ((base_sel & 0x3) << 10) | ((direction & 0x3) << 12)


def _lower_rms_norm(op, ip):
    """RmsNormOp → 残差保存 + x² + sum + store_l1 + rsqrt(LUT) + scale + gamma DMA + gamma MUL

    RMSNorm: x / sqrt(mean(x²) + eps) × γ
    11 步展开:
      1. vec_max(x, x) → R6  (残差保存: max(x,x) = x, 拷贝到残差区)
      2. vec_mul(x, x) → R4  (x² 写到 scratch 区, 不覆盖原始 x)
      3. reduce_sum(R4) → R11 (标量 sum(x²) 存入寄存器)
      4. store_l1 R11 → scratch (将标量从寄存器写回 L1 供 LUT 读取)
      5. set_lut(rsqrt) + lut_exec → R4 = rsqrt(sum(x²))
      6. vec_scale(R6, R4) → R5 (原始 x × rsqrt, SCALE 广播乘)
      7. load_l1 R7 = gamma DRAM offset (从参数表)
      8. dma_req gamma DRAM→L1[R4] (scratch 区)
      9. dma_wait
      10. vec_mul R5 = R5 × gamma (逐元素乘)

    寄存器:
      R4 = scratch VEC 地址 (init 设定, gamma DMA 目标)
      R5 = 主数据 (输入/输出)
      R6 = 残差缓冲 (init 设定, elementwise add 读取)
      R7 = DMA 源地址 (gamma DRAM offset)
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

        # gamma 权重加载 + 逐元素乘法
        norm_idx = _norm_idx_map.get(id(op), 0)  # 由 op_lowering_pass 填充
        gamma_slot = ParamTableLayout.slot_index(
            ParamTableLayout.GAMMA_OFFSET_BASE, norm_idx)
        lo.LoadL1Op.build(7, 3, gamma_slot)     # R7 = gamma DRAM offset
        hidden_dim = hi.RmsNormOp.hidden_dim(op)
        gamma_bytes = hidden_dim * 2            # FP16 = 2 bytes/element
        lo.DmaReqOp.build(7, 4, _dma_imm_gamma(gamma_bytes))  # gamma DRAM→L1[scratch]
        lo.DmaWaitOp.build()
        lo.VecOpOp.build(5, 5, 4, 2)           # R5 = R5 × gamma (MUL)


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
    hi.InputLoadOp.OPERATION_NAME: _lower_input_load,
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

        # RmsNormOp 计数器: 区分 input_layernorm (slot 0) 和
        # post_attention_layernorm (slot 1) 的 gamma 参数表偏移
        # MLIR OpView 不支持 setattr，用模块级字典映射 op id → norm_idx
        global _norm_idx_map
        _norm_idx_map = {}
        norm_counter = 0

        for op in ops_to_lower:
            op_name = str(op.name)
            if op_name == "func.return":
                continue  # 保留 func.return

            # 为 RmsNormOp 记录 norm_idx（gamma 参数表 slot 索引）
            if op_name == hi.RmsNormOp.OPERATION_NAME:
                _norm_idx_map[id(op)] = norm_counter
                norm_counter += 1

            lower_fn = _LOWERING_MAP.get(op_name)
            if lower_fn is not None:
                ip = InsertionPoint(op)
                lower_fn(op, ip)
                op.erase()
            else:
                print(f"[op_lowering] 未处理的 op: {op_name}", file=sys.stderr)

    return module
