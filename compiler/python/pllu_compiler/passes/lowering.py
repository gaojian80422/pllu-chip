"""PlluHigh → PlluLow lowering pass

将 PlluHigh IR 中的高级算子映射为等价的 PlluLow 指令序列。
Module 版直接操作 MLIR Module 对象，文本版为薄包装。

参考: hardware_spec.md §4.5 (PlluHigh op 语义), §5.7b (PlluLow 指令编码)
"""


# ============================================================
# 常量：elementwise op → VEC_OP op_code
# 来源: hardware_spec.md, VEC ALU 16种操作编码
# ============================================================

# VEC_OP op_code 对应关系（imm[3:0]）
_ELEMENTWISE_OP_CODE = {
    "add": 0,    # 向量加法
    "sub": 1,    # 向量减法
    "mul": 2,    # 向量乘法
    "max": 3,    # 逐元素最大值
    "min": 4,    # 逐元素最小值
    "abs": 5,    # 绝对值
    "neg": 6,    # 取反
    "select": 7, # 条件选择
    "gather": 8, # 向量聚集
    "scatter": 9,# 向量分散
    "clamp": 10, # 截断
    "scale": 11, # 标量缩放
    "cast_i4_f16": 13,  # INT4 → FP16 反量化
    "cast_f16_i4": 14,  # FP16 → INT4 量化
}

# reduce_op imm 编码: imm[2:0]=op_code, imm[6:3]=length
_REDUCE_OP_CODE = {
    "sum": 0,
    "max": 1,
    "argmax": 2,
    "prefix_scan": 3,
}

# LUT 槽位地址（L1 固定布局：每种激活函数预分配）
# 格式: func_name → L1 基址寄存器默认值（编译器约定，0x200=512）
_LUT_SLOT = {
    "gelu": 9,
    "silu": 9,
    "sigmoid": 9,
    "tanh": 9,
    "exp": 9,     # softmax 用到
    "reciprocal": 9,  # softmax 归一化用到
}

# gemm precision 参数 → mac_config imm 映射
_GEMM_PRECISION = {
    0: 0,   # W4A4
    1: 1,   # W4A8
    2: 2,   # FP16
}


# ============================================================
# 内部工具函数
# ============================================================

def _encode_reduce_imm(op_name: str, length: int) -> int:
    """将 reduce op 名称和长度编码为 imm 字段
    imm[2:0] = op_code, imm[6:3] = length（长度编码为实际值）
    """
    op_code = _REDUCE_OP_CODE.get(op_name, 0)
    # length 编码为 imm[6:3]，直接存实际长度（硬件负责解码）
    return op_code | (length << 3)


# ============================================================
# 文本接口（薄包装）
# ============================================================

def lower_high_to_low(high_ir: str) -> str:
    """PlluHigh IR → PlluLow IR（文本接口，内部调用 Module 版）"""
    from mlir.ir import Context
    from pllu import register_pllu_dialects
    from pllu_compiler.backend.ir_format import simple_high_ir_to_module, module_to_simple_ir
    ctx = Context()
    register_pllu_dialects(ctx)
    high_module = simple_high_ir_to_module(ctx, high_ir)
    low_module = lowering_module(high_module)
    return module_to_simple_ir(low_module)


# ============================================================
# Module-based lowering: PlluHigh Module → PlluLow Module
# ============================================================

def lowering_module(module):
    """将 PlluHigh Module 转换为 PlluLow Module

    遍历输入 Module 中的每个 PlluHigh op，根据映射规则
    生成对应的 PlluLow ops，构建一个全新的 PlluLow Module。

    Args:
        module: 包含 pllu_high.* ops 的 MLIR Module

    Returns:
        包含对应 pllu_low.* ops 的新 MLIR Module
    """
    from mlir.ir import Module, Location, InsertionPoint, StringAttr
    from mlir.ir import FunctionType
    from mlir.dialects import func as func_dialect
    from pllu.dialects import pllu_high, pllu_low

    ctx = module.context
    with ctx, Location.unknown():
        new_module = Module.create()
        ip_module = InsertionPoint(new_module.body)

        for func_op in module.body.operations:
            func_name = StringAttr(func_op.attributes["sym_name"]).value

            # 创建新的 func.func op
            func_type = FunctionType.get([], [])
            new_func = func_dialect.FuncOp(func_name, func_type, ip=ip_module)
            entry_block = new_func.add_entry_block()

            # 使用 InsertionPoint 上下文管理器：build() 不接受 ip 参数，
            # 但 Operation.create() 会自动使用活跃的 InsertionPoint
            with InsertionPoint(entry_block):
                # 先收集所有 ops 引用避免迭代中修改问题
                ops_list = list(func_op.regions[0].blocks[0].operations)
                for op in ops_list:
                    op_name = str(op.name)
                    if op_name == "func.return":
                        continue
                    _lower_op_module(op, op_name, pllu_high, pllu_low)

                # 插入 return
                func_dialect.ReturnOp([])

    return new_module


def _lower_op_module(op, op_name, pllu_high, pllu_low):
    """将单个 PlluHigh op 转换为 PlluLow ops（Module 版本）

    使用 pllu_high wrapper 读取属性，pllu_low wrapper 构建 ops。

    注意：调用时必须处于 InsertionPoint 上下文中。
    """
    # ---- 1:1 直接映射 ----

    if pllu_high.SwapBufferHighOp.isa(op):
        pllu_low.SwapBufferOp.build()
        return

    if op_name == "pllu_high.halt":
        pllu_low.HaltOp.build()
        return

    if op_name == "pllu_high.nop":
        pllu_low.NopOp.build()
        return

    # ---- barrier: mask 参数透传 ----

    if pllu_high.BarrierHighOp.isa(op):
        mask = pllu_high.BarrierHighOp.mask(op)
        pllu_low.BarrierOp.build(imm=mask)
        return

    # ---- layer_loop: loop_start + loop_end ----

    if pllu_high.LayerLoopOp.isa(op):
        num_layers = pllu_high.LayerLoopOp.num_layers(op)
        pllu_low.LoopStartOp.build(imm=num_layers)
        pllu_low.LoopEndOp.build()
        return

    # ---- elementwise: op 属性 → vec_op op_code ----

    if pllu_high.ElementwiseOp.isa(op):
        op_val = pllu_high.ElementwiseOp.op_name(op)
        op_code = _ELEMENTWISE_OP_CODE.get(op_val, 0)
        pllu_low.VecOpOp.build(dst=5, src1=3, src2=4, imm=op_code)
        return

    # ---- activation: set_lut + lut_exec ----

    if pllu_high.ActivationOp.isa(op):
        func_name_val = pllu_high.ActivationOp.func_name(op)
        lut_slot = _LUT_SLOT.get(func_name_val, 9)
        pllu_low.SetLutOp.build(src1=lut_slot, imm=256)
        pllu_low.LutExecOp.build(dst=10, src1=5, imm=8)
        return

    # ---- softmax ----

    if pllu_high.SoftmaxOp.isa(op):
        reduce_max_imm = _encode_reduce_imm("max", 8)
        reduce_sum_imm = _encode_reduce_imm("sum", 8)
        pllu_low.ReduceOpOp.build(dst=6, src1=5, imm=reduce_max_imm)
        pllu_low.SetLutOp.build(src1=9, imm=256)
        pllu_low.LutExecOp.build(dst=10, src1=5, imm=8)
        pllu_low.ReduceOpOp.build(dst=6, src1=10, imm=reduce_sum_imm)
        pllu_low.SetLutOp.build(src1=9, imm=256)
        pllu_low.LutExecOp.build(dst=11, src1=6, imm=8)
        pllu_low.VecOpOp.build(dst=5, src1=10, src2=11, imm=2)
        return

    # ---- gemm ----

    if pllu_high.GemmOp.isa(op):
        k_val = pllu_high.GemmOp.k(op)
        precision = pllu_high.GemmOp.precision(op)
        mac_imm = _GEMM_PRECISION.get(precision, 0)
        pllu_low.MacConfigOp.build(imm=mac_imm)
        pllu_low.LoadImmOp.build(dst=8, imm=0)
        pllu_low.LoadImmOp.build(dst=9, imm=16)
        pllu_low.MacStartOp.build(src1=8, src2=9, imm=k_val)
        return

    # ---- reduce ----

    if pllu_high.ReduceHighOp.isa(op):
        op_val = pllu_high.ReduceHighOp.op_name(op)
        length = pllu_high.ReduceHighOp.length(op)
        reduce_imm = _encode_reduce_imm(op_val, length)
        pllu_low.ReduceOpOp.build(dst=6, src1=5, imm=reduce_imm)
        return

    # ---- layer_norm ----

    if pllu_high.LayerNormOp.isa(op):
        reduce_sum_imm = _encode_reduce_imm("sum", 8)
        pllu_low.ReduceOpOp.build(dst=6, src1=5, imm=reduce_sum_imm)
        pllu_low.VecOpOp.build(dst=5, src1=5, src2=6, imm=1)
        pllu_low.VecOpOp.build(dst=7, src1=5, src2=5, imm=2)
        pllu_low.ReduceOpOp.build(dst=8, src1=7, imm=reduce_sum_imm)
        pllu_low.VecOpOp.build(dst=5, src1=5, src2=8, imm=2)
        return

    # ---- rms_norm ----

    if pllu_high.RmsNormOp.isa(op):
        reduce_sum_imm = _encode_reduce_imm("sum", 8)
        pllu_low.VecOpOp.build(dst=7, src1=5, src2=5, imm=2)
        pllu_low.ReduceOpOp.build(dst=6, src1=7, imm=reduce_sum_imm)
        pllu_low.SetLutOp.build(src1=9, imm=256)
        pllu_low.LutExecOp.build(dst=10, src1=6, imm=8)
        pllu_low.VecOpOp.build(dst=5, src1=5, src2=10, imm=2)
        return

    # ---- dma_load ----

    if pllu_high.DmaLoadHighOp.isa(op):
        base_sel = pllu_high.DmaLoadHighOp.base_sel(op)
        direction = pllu_high.DmaLoadHighOp.direction(op)
        dma_imm = 256 | (base_sel << 10) | (direction << 12)
        pllu_low.DmaReqOp.build(src1=3, src2=4, imm=dma_imm)
        pllu_low.DmaWaitOp.build()
        return

    # ---- dma_store ----

    if pllu_high.DmaStoreHighOp.isa(op):
        base_sel = pllu_high.DmaStoreHighOp.base_sel(op)
        direction = pllu_high.DmaStoreHighOp.direction(op)
        store_dir = direction + 1
        dma_imm = 256 | (base_sel << 10) | (store_dir << 12)
        pllu_low.DmaReqOp.build(src1=3, src2=4, imm=dma_imm)
        pllu_low.DmaWaitOp.build()
        return

    # ---- attention ----

    if pllu_high.AttentionOp.isa(op):
        head_dim = pllu_high.AttentionOp.head_dim(op)
        reduce_max_imm = _encode_reduce_imm("max", 8)
        reduce_sum_imm = _encode_reduce_imm("sum", 8)
        # QK^T
        pllu_low.MacConfigOp.build(imm=2)
        pllu_low.LoadImmOp.build(dst=8, imm=0)
        pllu_low.LoadImmOp.build(dst=9, imm=16)
        pllu_low.MacStartOp.build(src1=8, src2=9, imm=head_dim)
        # scale
        pllu_low.VecOpOp.build(dst=5, src1=5, src2=12, imm=2)
        # softmax
        pllu_low.ReduceOpOp.build(dst=6, src1=5, imm=reduce_max_imm)
        pllu_low.SetLutOp.build(src1=9, imm=256)
        pllu_low.LutExecOp.build(dst=10, src1=5, imm=8)
        pllu_low.ReduceOpOp.build(dst=6, src1=10, imm=reduce_sum_imm)
        pllu_low.SetLutOp.build(src1=9, imm=256)
        pllu_low.LutExecOp.build(dst=11, src1=6, imm=8)
        pllu_low.VecOpOp.build(dst=5, src1=10, src2=11, imm=2)
        # @V
        pllu_low.MacStartOp.build(src1=8, src2=5, imm=head_dim)
        return

    # ---- ffn ----

    if pllu_high.FfnOp.isa(op):
        ffn_dim = pllu_high.FfnOp.ffn_dim(op)
        act_name = pllu_high.FfnOp.activation(op)
        has_gate = pllu_high.FfnOp.has_gate(op)
        lut_slot = _LUT_SLOT.get(act_name, 9)
        # up projection
        pllu_low.MacConfigOp.build(imm=2)
        pllu_low.LoadImmOp.build(dst=8, imm=0)
        pllu_low.LoadImmOp.build(dst=9, imm=16)
        pllu_low.MacStartOp.build(src1=8, src2=9, imm=ffn_dim)
        # activation
        pllu_low.SetLutOp.build(src1=lut_slot, imm=256)
        pllu_low.LutExecOp.build(dst=10, src1=5, imm=8)
        if has_gate:
            # SwiGLU gate
            pllu_low.MacStartOp.build(src1=8, src2=9, imm=ffn_dim)
            pllu_low.SetLutOp.build(src1=lut_slot, imm=256)
            pllu_low.LutExecOp.build(dst=11, src1=5, imm=8)
            pllu_low.VecOpOp.build(dst=10, src1=10, src2=11, imm=2)
        # down projection
        pllu_low.MacStartOp.build(src1=8, src2=10, imm=ffn_dim)
        return

    # ---- rope ----

    if pllu_high.RopeOp.isa(op):
        pllu_low.LoadImmOp.build(dst=9, imm=0)
        pllu_low.L2LoadVOp.build(dst=10, src1=9, imm=0)
        pllu_low.L2LoadVOp.build(dst=11, src1=9, imm=1)
        pllu_low.VecOpOp.build(dst=12, src1=5, src2=10, imm=2)
        pllu_low.VecOpOp.build(dst=13, src1=5, src2=11, imm=2)
        pllu_low.VecOpOp.build(dst=5, src1=12, src2=13, imm=1)
        return

    # ---- topk ----

    if pllu_high.TopkOp.isa(op):
        k_val = pllu_high.TopkOp.k(op)
        pllu_low.PqResetOp.build(imm=k_val - 1)
        pllu_low.PqPushOp.build(src1=5)
        for i in range(k_val):
            pllu_low.PqPopOp.build(dst=3 + i)
        return

    # ---- quantize ----

    if pllu_high.QuantizeOp.isa(op):
        quant_type = pllu_high.QuantizeOp.quant_type(op)
        if quant_type in ("w4a4", "w4a8"):
            pllu_low.VecOpOp.build(dst=5, src1=5, src2=6, imm=14)
        else:
            pllu_low.VecOpOp.build(dst=5, src1=5, src2=6, imm=13)
        return

    # ---- all_gather ----

    if pllu_high.AllGatherOp.isa(op):
        pllu_low.DmaReqOp.build(src1=3, src2=4, imm=256 | (1 << 12))
        pllu_low.DmaWaitOp.build()
        pllu_low.BarrierOp.build(imm=0)
        pllu_low.DmaReqOp.build(src1=3, src2=4, imm=256)
        pllu_low.DmaWaitOp.build()
        return

    # ---- cond_branch ----

    if pllu_high.CondBranchOp.isa(op):
        pllu_low.LoadImmOp.build(dst=14, imm=3)
        pllu_low.AndROp.build(dst=14, src1=1, src2=14)
        pllu_low.BranchIfOp.build(src1=14, imm=1)
        return

    # ---- moe_ffn ----

    if pllu_high.MoeFfnOp.isa(op):
        ffn_dim = pllu_high.MoeFfnOp.ffn_dim(op)
        act_name = pllu_high.MoeFfnOp.activation(op)
        lut_slot = _LUT_SLOT.get(act_name, 9)
        # Router GEMM
        pllu_low.MacConfigOp.build(imm=2)
        pllu_low.LoadImmOp.build(dst=8, imm=0)
        pllu_low.LoadImmOp.build(dst=9, imm=16)
        pllu_low.MacStartOp.build(src1=8, src2=9, imm=ffn_dim)
        # Softmax routing
        pllu_low.ReduceOpOp.build(dst=6, src1=5, imm=_encode_reduce_imm('max', 8))
        pllu_low.SetLutOp.build(src1=9, imm=256)
        pllu_low.LutExecOp.build(dst=10, src1=5, imm=8)
        pllu_low.ReduceOpOp.build(dst=6, src1=10, imm=_encode_reduce_imm('sum', 8))
        # Expert FFN
        pllu_low.MacStartOp.build(src1=8, src2=10, imm=ffn_dim)
        pllu_low.SetLutOp.build(src1=lut_slot, imm=256)
        pllu_low.LutExecOp.build(dst=10, src1=5, imm=8)
        return

    # ---- 未知 op：生成 nop 占位 ----
    pllu_low.NopOp.build()
