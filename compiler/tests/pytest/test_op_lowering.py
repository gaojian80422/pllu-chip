"""OpLowering pass 测试 — PlluHigh ops → PlluLow ops

测试新 K 硬件循环寄存器方案:
- R3 = 参数表基地址 (0x3F00, 初始化)
- R4 = L1 权重目标地址 (初始化)
- R7 = DMA 源偏移 (load_l1 + add_r 递增)
- R8/R9 = MAC 权重/激活地址
- R12 = step / scale 地址 (时间分离)
"""
import pytest
from mlir.ir import ArrayAttr, Context, Location, InsertionPoint, Module, IntegerAttr, IntegerType
from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import (
    TiledGemmOp, TileLoopOp, TileLoopEndOp, DmaLoadWeightOp, DmaWaitHighOp,
    DmaPrefetchHighOp, SwapBufferHighOp, StoreTileResultOp, DmaStoreResultOp,
    ElementwiseOp, BiasAddOp, ActivationOp, SoftmaxOp, RmsNormOp, LayerNormOp, RopeOp,
    BarrierHighOp, ReduceHighOp, LayerLoopOp,
)
from pllu.dialects.pllu_low import (
    MacConfigOp, MacStartOp, MacSetScaleOp, LoadImmOp, LoadL1Op, AddROp, MulROp, ShlROp,
    LoopStartOp, LoopEndOp, DmaReqOp, DmaWaitOp, SwapBufferOp,
    VecOpOp, SetLutOp, LutExecOp, ReduceOpOp, BarrierOp, L2LoadVOp, L2StoreVOp, StoreL1Op,
    NopOp, CmpROp, BranchIfOp, DmaReq2dOp, HaltOp, AndROp, OrROp, ShrROp, SubROp,
)
from pllu_compiler.core.l1_layout import ParamTableLayout, L1Layout


def _make_ctx():
    ctx = Context()
    register_pllu_dialects(ctx)
    ctx.allow_unregistered_dialects = True
    return ctx


def _i32_attr(val):
    return IntegerAttr.get(IntegerType.get_signless(32), int(val))


def _names(module):
    """返回 module 顶层 ops 的名称列表"""
    return [str(op.name) for op in module.body.operations]


def _ops_list(module):
    """返回 module 顶层 ops 列表"""
    return list(module.body.operations)


def _make_gemm_op(ip, m_offset=0, k_offset=0, m_size=8, k_size=64,
                  precision=0, is_first_k=1, is_last_k=1, proj_idx=0,
                  weight_addr=0x2000, act_addr=0x1000):
    """构建 TiledGemmOp 并附加 l1 属性"""
    with ip:
        op = TiledGemmOp.build(m_offset=m_offset, k_offset=k_offset,
                               m_size=m_size, k_size=k_size,
                               precision=precision, is_first_k=is_first_k,
                               is_last_k=is_last_k, proj_idx=proj_idx)
        op.attributes["l1.weight_addr"] = _i32_attr(weight_addr)
        op.attributes["l1.activation_addr"] = _i32_attr(act_addr)
    return op


# ============================================================
# 初始化指令 (R3/R4 setup)
# ============================================================

class TestInitialization:
    """初始化序列: load_imm R3 + shl_r R3 + load_imm R4"""

    def test_init_emitted_when_gemm_present(self):
        """有 TiledGemmOp 时应生成 R8/R9 初始化 (R3 由 RISC-V 预设)"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            ip = InsertionPoint(mod.body)
            _make_gemm_op(ip, is_first_k=1, is_last_k=1)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert LoadImmOp.OPERATION_NAME in names
        # R3 不再由微程序初始化 (由 RISC-V 预设)
        assert ShlROp.OPERATION_NAME not in names
        # 验证 init 序列: R4, R6, R8, R9
        ops = _ops_list(result)
        load_imms = [o for o in ops if LoadImmOp.isa(o)]
        assert len(load_imms) >= 5  # R4, R6, R8, R9, R10 (+ epilogue R12)
        dsts = [LoadImmOp.dst(o) for o in load_imms[:5]]
        assert dsts == [4, 6, 8, 9, 10]
        # R8 = weight_addr
        assert LoadImmOp.imm(load_imms[2]) == 0x2000 >> 4
        # R9 = output_addr
        assert LoadImmOp.dst(load_imms[3]) == 9

    def test_no_init_without_gemm(self):
        """无 TiledGemmOp 时不生成初始化"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                ElementwiseOp.build("add")
                BarrierHighOp.build(0)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert ShlROp.OPERATION_NAME not in names

    def test_init_before_first_op(self):
        """初始化指令在所有 lowered ops 之前"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            ip = InsertionPoint(mod.body)
            with ip:
                BarrierHighOp.build(0)
            _make_gemm_op(ip, is_first_k=1, is_last_k=1)
        result = op_lowering_pass(mod)
        names = _names(result)
        # load_imm R8 应该在 barrier 之前
        assert names[0] == LoadImmOp.OPERATION_NAME
        assert names[1] == LoadImmOp.OPERATION_NAME  # R9


# ============================================================
# TiledGemmOp lowering — prologue/loop body/epilogue
# ============================================================

class TestTiledGemmPrologue:
    """is_first_k=1: 从参数表读 DRAM 偏移和 step，设 R8/R9"""

    def test_first_k_has_load_l1(self):
        """prologue 只加载 R12 (step)，R7 由 DmaLoadWeightOp 设置"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            ip = InsertionPoint(mod.body)
            _make_gemm_op(ip, is_first_k=1, is_last_k=0, proj_idx=2)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert LoadL1Op.OPERATION_NAME in names
        # R7 setup 已移到 DmaLoadWeightOp，prologue 只有 1 个 load_l1: R12 (step)
        load_l1_ops = [o for o in _ops_list(result) if LoadL1Op.isa(o)]
        assert len(load_l1_ops) == 1
        # R12 = step
        assert LoadL1Op.dst(load_l1_ops[0]) == 12
        expected_step_slot = ParamTableLayout.slot_index(
            ParamTableLayout.STEP_UNITS_BASE, 2)
        assert LoadL1Op.imm(load_l1_ops[0]) == expected_step_slot

    def test_first_k_has_load_imm_r8_r9(self):
        """prologue 生成 load_imm R8 (weight) + R9 (activation)"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            ip = InsertionPoint(mod.body)
            _make_gemm_op(ip, is_first_k=1, is_last_k=0,
                          weight_addr=0x2000, act_addr=0x1000)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        load_imms = [o for o in ops if LoadImmOp.isa(o)]
        # 初始化 (R3, R4) + prologue (R8, R9) = 至少 4 个 load_imm
        r8_loads = [o for o in load_imms if LoadImmOp.dst(o) == 8]
        r9_loads = [o for o in load_imms if LoadImmOp.dst(o) == 9]
        assert len(r8_loads) == 1
        assert LoadImmOp.imm(r8_loads[0]) == 0x2000 >> 4
        assert len(r9_loads) == 1
        assert LoadImmOp.imm(r9_loads[0]) == 0x0000 >> 4  # R9 = output_buf (MAC 激活从 output 读)

    def test_first_k_no_mac_set_scale(self):
        """首块非末块: 无 mac_set_scale"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            ip = InsertionPoint(mod.body)
            _make_gemm_op(ip, is_first_k=1, is_last_k=0)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert MacSetScaleOp.OPERATION_NAME not in names


class TestTiledGemmLoopBody:
    """is_first_k=0, is_last_k=0: 仅 MAC 累加"""

    def test_middle_k_accumulate(self):
        """中间块: mac_config 含 accum 位，无 load_l1"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            ip = InsertionPoint(mod.body)
            _make_gemm_op(ip, is_first_k=0, is_last_k=0)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert MacConfigOp.OPERATION_NAME in names
        assert MacSetScaleOp.OPERATION_NAME not in names
        assert LoadL1Op.OPERATION_NAME not in names
        # 验证 accum 位
        ops = _ops_list(result)
        cfg = next(o for o in ops if MacConfigOp.isa(o))
        assert MacConfigOp.imm(cfg) & (1 << 2)  # accum=1

    def test_middle_k_no_load_imm_r8_r9(self):
        """中间块不再生成额外 load_imm R8/R9 (init 已设定)"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            ip = InsertionPoint(mod.body)
            _make_gemm_op(ip, is_first_k=0, is_last_k=0)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        load_imms = [o for o in ops if LoadImmOp.isa(o)]
        # init 设 R8/R9 各 1 次，中间块不再额外生成
        r8_loads = [o for o in load_imms if LoadImmOp.dst(o) == 8]
        r9_loads = [o for o in load_imms if LoadImmOp.dst(o) == 9]
        assert len(r8_loads) == 1  # init only
        assert len(r9_loads) == 1  # init only


class TestTiledGemmEpilogue:
    """is_last_k=1: MAC dequant + mac_set_scale"""

    def test_last_k_dequant(self):
        """末块(非首): mac_config 含 dequant 位 + mac_set_scale"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            ip = InsertionPoint(mod.body)
            _make_gemm_op(ip, is_first_k=0, is_last_k=1)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert MacSetScaleOp.OPERATION_NAME in names
        ops = _ops_list(result)
        cfg = next(o for o in ops if MacConfigOp.isa(o))
        # precision=0, accum=1, dequant=1 → 0 | (1<<2) | (1<<4) = 20
        assert MacConfigOp.imm(cfg) == (1 << 2) | (1 << 4)

    def test_last_k_load_imm_r12_for_scale(self):
        """epilogue 生成 load_imm R12=0 (scale addr) 覆盖 step"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            ip = InsertionPoint(mod.body)
            _make_gemm_op(ip, is_first_k=0, is_last_k=1)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        r12_loads = [o for o in ops if LoadImmOp.isa(o) and LoadImmOp.dst(o) == 12]
        assert len(r12_loads) == 1
        assert LoadImmOp.imm(r12_loads[0]) == 0

    def test_first_and_last_k(self):
        """单块(首尾): prologue + epilogue，有 load_l1 + mac_set_scale"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            ip = InsertionPoint(mod.body)
            _make_gemm_op(ip, is_first_k=1, is_last_k=1)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert LoadL1Op.OPERATION_NAME in names
        assert MacSetScaleOp.OPERATION_NAME in names
        assert MacConfigOp.OPERATION_NAME in names
        assert MacStartOp.OPERATION_NAME in names
        # mac_config: precision=0, no accum, dequant=1 → 16
        ops = _ops_list(result)
        cfg = next(o for o in ops if MacConfigOp.isa(o))
        assert MacConfigOp.imm(cfg) == 0 | (1 << 4)

    def test_mac_start_k_size(self):
        """mac_start 的 imm 应等于 k_size // MAC_K_WIDTH"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            ip = InsertionPoint(mod.body)
            _make_gemm_op(ip, k_size=256, is_first_k=1, is_last_k=1)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        ms = next(o for o in ops if MacStartOp.isa(o))
        assert MacStartOp.imm(ms) == 256 // 8  # k_size / MAC_K_WIDTH

    def test_fp16_precision(self):
        """FP16 精度: mac_config imm 基值为 2"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            ip = InsertionPoint(mod.body)
            _make_gemm_op(ip, precision=2, is_first_k=1, is_last_k=1)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        cfg = next(o for o in ops if MacConfigOp.isa(o))
        # precision=2, dequant=1 → 2 | (1<<4) = 18
        assert MacConfigOp.imm(cfg) == 2 | (1 << 4)

    def test_fp16_last_k_skips_mac_set_scale(self):
        """FP16 末块不应再发无效的 mac_set_scale。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            ip = InsertionPoint(mod.body)
            _make_gemm_op(ip, precision=2, is_first_k=1, is_last_k=1)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert MacSetScaleOp.OPERATION_NAME not in names


# ============================================================
# TileLoopOp / TileLoopEndOp lowering
# ============================================================

class TestTileLoopLowering:
    """TileLoopOp → loop_start, TileLoopEndOp → loop_end"""

    def test_loop_start(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TileLoopOp.build(dim="k", count=3, tile_size=511, remainder=256)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert LoopStartOp.OPERATION_NAME in names
        assert names[0] == LoadImmOp.OPERATION_NAME
        assert names[1] == LoadImmOp.OPERATION_NAME
        # loop_start imm = count
        ls = next(op for op in result.body.operations if LoopStartOp.isa(op))
        assert LoopStartOp.imm(ls) == 3
        load_imms = [op for op in result.body.operations if LoadImmOp.isa(op)]
        assert [LoadImmOp.dst(op) for op in load_imms[:2]] == [10, 4]

    def test_loop_end(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TileLoopEndOp.build(dim="k")
        result = op_lowering_pass(mod)
        names = _names(result)
        assert LoopEndOp.OPERATION_NAME in names

    def test_loop_pair(self):
        """K-loop 先初始化输入偏移，再生成 loop_start/body/loop_end。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TileLoopOp.build(dim="k", count=2, tile_size=511, remainder=385)
                BarrierHighOp.build(0)
                TileLoopEndOp.build(dim="k")
        result = op_lowering_pass(mod)
        names = _names(result)
        assert names[0] == LoadImmOp.OPERATION_NAME
        assert names[1] == LoadImmOp.OPERATION_NAME
        assert names[2] == LoopStartOp.OPERATION_NAME
        assert names[3] == BarrierOp.OPERATION_NAME
        assert names[4] == LoopEndOp.OPERATION_NAME

    def test_m_loop_loads_output_base_to_r15(self):
        """M-loop 入口应从参数表重装 per-PLLU 输出基址到 R15。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TileLoopOp.build(dim="m", count=2, tile_size=8, remainder=6)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        load_imm = next(o for o in ops if LoadImmOp.isa(o))
        load_l1 = next(o for o in ops if LoadL1Op.isa(o))
        loop = next(o for o in ops if LoopStartOp.isa(o))
        assert LoadImmOp.dst(load_imm) == 11
        assert LoadL1Op.dst(load_l1) == 15
        assert LoadL1Op.src1(load_l1) == 3
        assert LoadL1Op.imm(load_l1) == ParamTableLayout.slot_index(
            ParamTableLayout.OUTPUT_BASE_UNITS, 0)
        assert LoopStartOp.imm(loop) == 2


# ============================================================
# DMA ops lowering
# ============================================================

class TestDmaLowering:
    """DMA ops → PlluLow DMA 指令（新寄存器方案）"""

    def test_dma_load_weight_uses_r7_r4(self):
        """DmaLoadWeightOp → load_l1 R7 + add_r R7,R7,R11 + dma_req R7, R8"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                DmaLoadWeightOp.build(src_offset=3, dst_addr=0x2000,
                                      size=16352, base_sel=0)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        names = _names(result)
        assert DmaReqOp.OPERATION_NAME in names
        assert LoadL1Op.OPERATION_NAME in names
        assert AddROp.OPERATION_NAME in names
        # load_l1 R7 = param_table[weight_offset[proj_idx=3]]
        load_l1 = next(o for o in ops if LoadL1Op.isa(o))
        assert LoadL1Op.dst(load_l1) == 7
        assert LoadL1Op.src1(load_l1) == 3  # R3 = param base
        expected_slot = ParamTableLayout.slot_index(
            ParamTableLayout.WEIGHT_OFFSET_BASE, 3)
        assert LoadL1Op.imm(load_l1) == expected_slot
        # add_r R7 = R7 + R11 (M-tile 偏移)
        add_r = next(o for o in ops if AddROp.isa(o))
        assert AddROp.dst(add_r) == 7
        assert AddROp.src1(add_r) == 7
        assert AddROp.src2(add_r) == 11
        # dma_req 使用 R7 和 R8
        dma = next(o for o in ops if DmaReqOp.isa(o))
        assert DmaReqOp.src1(dma) == 7  # R7
        assert DmaReqOp.src2(dma) == 8  # R8 = 权重 L1 地址

    def test_dma_load_weight_resets_r11_outside_m_loop(self):
        """m-loop 外的 DmaLoadWeightOp 应显式清零 R11。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                DmaLoadWeightOp.build(src_offset=2, dst_addr=0x2000,
                                      size=2048, base_sel=0)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        load_imm_r11 = next(
            o for o in ops
            if LoadImmOp.isa(o) and LoadImmOp.dst(o) == 11 and LoadImmOp.imm(o) == 0
        )
        load_l1 = next(o for o in ops if LoadL1Op.isa(o))
        assert ops.index(load_imm_r11) < ops.index(load_l1)

    def test_dma_load_weight_imm_encoding(self):
        """验证 dma_req imm 编码: [9:0]=length_units, [11:10]=base_sel, [13:12]=dir"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                DmaLoadWeightOp.build(src_offset=0, dst_addr=0x2000,
                                      size=256, base_sel=1)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        dma = next(o for o in ops if DmaReqOp.isa(o))
        imm = DmaReqOp.imm(dma)
        length_units = imm & 0x3FF
        base_sel = (imm >> 10) & 0x3
        direction = (imm >> 12) & 0x3
        assert length_units == 16  # 256 / 16
        assert base_sel == 1
        assert direction == 0  # DRAM → L1

    def test_dma_prefetch_has_add_r(self):
        """DmaPrefetchHighOp → add_r R7,R7,R12 + dma_req R7,R4"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                DmaPrefetchHighOp.build(src_offset=16352, dst_addr=0x2000,
                                        size=12320, base_sel=0)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert AddROp.OPERATION_NAME in names
        assert DmaReqOp.OPERATION_NAME in names
        # 无 load_imm
        assert LoadImmOp.OPERATION_NAME not in names
        # 验证 add_r 操作数
        ops = _ops_list(result)
        add_op = next(o for o in ops if AddROp.isa(o))
        assert AddROp.dst(add_op) == 7
        assert AddROp.src1(add_op) == 7
        assert AddROp.src2(add_op) == 12
        # 验证 dma_req 使用 R7, R4
        dma = next(o for o in ops if DmaReqOp.isa(o))
        assert DmaReqOp.src1(dma) == 7
        assert DmaReqOp.src2(dma) == 8  # R8 = 权重 L1 地址 (合并 R4/R8)

    def test_dma_prefetch_imm_encoding(self):
        """DmaPrefetchHighOp dma_req imm 编码正确"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                DmaPrefetchHighOp.build(src_offset=0, dst_addr=0x2000,
                                        size=2048, base_sel=0)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        dma = next(o for o in ops if DmaReqOp.isa(o))
        imm = DmaReqOp.imm(dma)
        length_units = imm & 0x3FF
        assert length_units == 2048 // 16  # 128

    def test_dma_wait(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                DmaWaitHighOp.build()
        result = op_lowering_pass(mod)
        names = _names(result)
        assert DmaWaitOp.OPERATION_NAME in names

    def test_swap_buffer(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                SwapBufferHighOp.build()
        result = op_lowering_pass(mod)
        names = _names(result)
        assert SwapBufferOp.OPERATION_NAME in names

    def test_dma_store_result(self):
        """DmaStoreResultOp → load_imm + load_imm + dma_req + dma_wait (不受寄存器方案影响)"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                DmaStoreResultOp.build(src_addr=0, dst_offset=0x1000,
                                       size=256, base_sel=0)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert names.count(LoadImmOp.OPERATION_NAME) == 2
        assert DmaReqOp.OPERATION_NAME in names
        assert DmaWaitOp.OPERATION_NAME in names

    def test_store_tile_result(self):
        """StoreTileResultOp → l2_store_v + load_imm + add_r (计算侧 L1→L2)"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu.dialects.pllu_low import L2StoreVOp, AddROp
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                StoreTileResultOp.build(m_offset=8, size=6)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert L2StoreVOp.OPERATION_NAME in names
        assert names.count(LoadImmOp.OPERATION_NAME) == 1
        assert AddROp.OPERATION_NAME in names
        ops = _ops_list(result)
        store = next(o for o in ops if L2StoreVOp.isa(o))
        add = next(o for o in ops if AddROp.isa(o))
        assert L2StoreVOp.src1(store) == 15
        assert AddROp.dst(add) == 15
        assert AddROp.src1(add) == 15


# ============================================================
# 现有 ops lowering (不受 K 硬件循环影响)
# ============================================================

class TestExistingOpsLowering:
    """现有 ops 映射正确性（迁移自旧 lowering）"""

    def test_elementwise_add(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                ElementwiseOp.build("add")
        result = op_lowering_pass(mod)
        names = _names(result)
        assert VecOpOp.OPERATION_NAME in names
        # 验证 op_code: add=0
        ops = _ops_list(result)
        vec = next(o for o in ops if VecOpOp.isa(o))
        assert VecOpOp.imm(vec) == 0

    def test_elementwise_mul(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                ElementwiseOp.build("mul")
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        vec = next(o for o in ops if VecOpOp.isa(o))
        assert VecOpOp.imm(vec) == 2  # mul op_code=2

    def test_elementwise_reloads_r6_residual_base_after_softmax(self):
        """前序 reduce 污染 R6 后，ElementwiseOp 仍应显式重装 residual 基址。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass, _RESIDUAL_VEC_BASE
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            ip = InsertionPoint(mod.body)
            _make_gemm_op(ip)
            with ip:
                SoftmaxOp.build()
                ElementwiseOp.build("add")
        result = op_lowering_pass(mod)
        load_imm_r6 = [
            o for o in _ops_list(result)
            if LoadImmOp.isa(o) and LoadImmOp.dst(o) == 6
        ]
        assert sum(1 for o in load_imm_r6 if LoadImmOp.imm(o) == _RESIDUAL_VEC_BASE) >= 2

    def test_elementwise_mul_can_read_future_half_alias(self):
        """标记后的 mul 应读取 residual 的 future-half alias。"""
        from pllu_compiler.passes.op_lowering import (
            op_lowering_pass, _RESIDUAL_VEC_BASE, _dma_visible_slot,
        )
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                op = ElementwiseOp.build("mul")
                op.attributes["src2_future_half"] = _i32_attr(1)
        result = op_lowering_pass(mod)
        load_imm_r6 = next(
            o for o in _ops_list(result)
            if LoadImmOp.isa(o) and LoadImmOp.dst(o) == 6
        )
        assert LoadImmOp.imm(load_imm_r6) == _dma_visible_slot(_RESIDUAL_VEC_BASE)

    def test_bias_add_emits_dma_and_tail_mask(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                BiasAddOp.build(bias_dim=896, num_pllus=64)  # local_dim = 14
        result = op_lowering_pass(mod)
        ops = _ops_list(result)

        load_l1 = next(o for o in ops if LoadL1Op.isa(o))
        dma = next(o for o in ops if DmaReqOp.isa(o))
        vecs = [o for o in ops if VecOpOp.isa(o)]

        assert LoadL1Op.imm(load_l1) == ParamTableLayout.slot_index(
            ParamTableLayout.BIAS_OFFSET_BASE, 0
        )
        assert DmaReqOp.imm(dma) & 0x3FF == 2  # 14*2=28B -> 向上取整为 2 个 16B unit
        assert len(vecs) == 2
        assert VecOpOp.imm(vecs[0]) == 0
        assert VecOpOp.imm(vecs[1]) == (((1 << 6) - 1) << 4)

    def test_bias_add_reloads_r4_scratch_base(self):
        """BiasAddOp 应显式把 R4 设回 bias scratch 基址。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass, _SCRATCH_VEC_BASE
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                BiasAddOp.build(bias_dim=128, num_pllus=64)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        load_imm_r4 = [
            o for o in ops
            if LoadImmOp.isa(o) and LoadImmOp.dst(o) == 4
        ]
        assert any(LoadImmOp.imm(o) == _SCRATCH_VEC_BASE for o in load_imm_r4)

    def test_bias_add_slot_index_increments(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                BiasAddOp.build(bias_dim=896, num_pllus=64)
                BiasAddOp.build(bias_dim=128, num_pllus=64)
                BiasAddOp.build(bias_dim=128, num_pllus=64)
        result = op_lowering_pass(mod)
        bias_loads = [o for o in _ops_list(result) if LoadL1Op.isa(o)]
        assert [LoadL1Op.imm(o) for o in bias_loads[:3]] == [
            ParamTableLayout.slot_index(ParamTableLayout.BIAS_OFFSET_BASE, 0),
            ParamTableLayout.slot_index(ParamTableLayout.BIAS_OFFSET_BASE, 1),
            ParamTableLayout.slot_index(ParamTableLayout.BIAS_OFFSET_BASE, 2),
        ]

    def test_activation_silu(self):
        from pllu_compiler.passes.op_lowering import (
            op_lowering_pass, _SCRATCH_VEC_BASE,
        )
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                ActivationOp.build("silu")
        result = op_lowering_pass(mod)
        names = _names(result)
        assert SetLutOp.OPERATION_NAME in names
        assert LutExecOp.OPERATION_NAME in names
        assert names.count(VecOpOp.OPERATION_NAME) >= 1
        lut_exec = next(o for o in _ops_list(result) if LutExecOp.isa(o))
        assert LutExecOp.dst(lut_exec) == 5
        assert LutExecOp.src1(lut_exec) == 5
        load_imm_r6 = [
            o for o in _ops_list(result)
            if LoadImmOp.isa(o) and LoadImmOp.dst(o) == 6
        ]
        assert any(LoadImmOp.imm(o) == _SCRATCH_VEC_BASE for o in load_imm_r6)

    def test_barrier(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                BarrierHighOp.build(15)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert BarrierOp.OPERATION_NAME in names
        # 验证 mask 透传
        ops = _ops_list(result)
        b = next(o for o in ops if BarrierOp.isa(o))
        assert BarrierOp.imm(b) == 15

    def test_reduce_sum(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                ReduceHighOp.build("sum", 8)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert ReduceOpOp.OPERATION_NAME in names
        # 验证 imm 编码: sum=0 | (8<<3)=64 | (1<<7)=128 → 192 (FP32 累积)
        ops = _ops_list(result)
        r = next(o for o in ops if ReduceOpOp.isa(o))
        assert ReduceOpOp.imm(r) == 0 | (8 << 3) | (1 << 7)

    def test_reduce_max(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                ReduceHighOp.build("max", 8)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        r = next(o for o in ops if ReduceOpOp.isa(o))
        # max=1 | (8<<3)=65
        assert ReduceOpOp.imm(r) == 1 | (8 << 3)

    def test_layer_loop(self):
        """LayerLoopOp → loop_start"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                LayerLoopOp.build(32)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert LoopStartOp.OPERATION_NAME in names
        ops = _ops_list(result)
        ls = next(o for o in ops if LoopStartOp.isa(o))
        assert LoopStartOp.imm(ls) == 32


# ============================================================
# 复合 ops lowering
# ============================================================

class TestCompoundOpsLowering:
    """复合 ops 多指令展开"""

    def test_softmax(self):
        """SoftmaxOp → max broadcast + exp + reciprocal + scale。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                SoftmaxOp.build()
        result = op_lowering_pass(mod)
        names = _names(result)
        # 2 × reduce_op + 2 × set_lut + 2 × lut_exec + 2 × vec_op + 9 × store_l1
        assert names.count(ReduceOpOp.OPERATION_NAME) == 2
        assert names.count(SetLutOp.OPERATION_NAME) == 2
        assert names.count(LutExecOp.OPERATION_NAME) == 2
        assert names.count(VecOpOp.OPERATION_NAME) == 2
        assert names.count(StoreL1Op.OPERATION_NAME) == 9

    def test_softmax_length_symbolic_emits_case_dispatch(self):
        """动态 softmax 应生成按 active-lanes 分派的 branch 链。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu.dialects.pllu_low import BranchOp
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                SoftmaxOp.build(length_symbolic=2)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert names.count(BranchIfOp.OPERATION_NAME) == 7
        assert names.count(BranchOp.OPERATION_NAME) == 8

    def test_rms_norm(self):
        """RmsNormOp(local_dim=14) 会展开全局 sum(x²) 归约 + tail 覆盖。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                RmsNormOp.build(hidden_dim=896, eps=1e-5, num_pllus=64)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert names.count(VecOpOp.OPERATION_NAME) == 22     # residual 镜像 + subnormal rsqrt 前后缩放
        assert names.count(ReduceOpOp.OPERATION_NAME) == 28   # 循环化: 2×(loop 2 + packed 9) + local 6
        assert names.count(StoreL1Op.OPERATION_NAME) == 51    # 含 subnormal rsqrt 的额外常量/临时标量
        assert names.count(SetLutOp.OPERATION_NAME) == 1     # rsqrt LUT
        assert names.count(LutExecOp.OPERATION_NAME) == 2    # normal + subnormal 两条 rsqrt 路径
        assert names.count(LoadL1Op.OPERATION_NAME) == 8     # 含 subnormal rsqrt 的额外输入/输出读取
        assert names.count(DmaReqOp.OPERATION_NAME) == 1     # gamma DMA
        assert names.count(DmaWaitOp.OPERATION_NAME) == 1    # gamma DMA wait
        assert names.count(L2StoreVOp.OPERATION_NAME) == 2   # 写 local max/sum 到共享 L2
        assert names.count(L2LoadVOp.OPERATION_NAME) == 4    # 循环化: 2×(首次+循环体)
        assert names.count(BarrierOp.OPERATION_NAME) == 2    # max/sum 两轮全局归约同步
        assert names.count(CmpROp.OPERATION_NAME) == 9       # 8 档 prescale + 1 条 subnormal 检测
        assert names.count(BranchIfOp.OPERATION_NAME) == 9   # 8 档 prescale + 1 条 subnormal 分派
        assert names.count(AndROp.OPERATION_NAME) >= 7       # normal/subnormal 两条 normalized-rsqrt 路径
        assert names.count(OrROp.OPERATION_NAME) >= 2        # normal/subnormal 两条规范化输入重建
        assert names.count(ShrROp.OPERATION_NAME) >= 2       # normalized-rsqrt: 指数提取 + 折半

    def test_rms_norm_reloads_r6_residual_base_after_softmax(self):
        """前序 reduce 污染 R6 后，RmsNormOp 入口应恢复 residual 基址。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass, _RESIDUAL_VEC_BASE
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            ip = InsertionPoint(mod.body)
            _make_gemm_op(ip)
            with ip:
                SoftmaxOp.build()
                RmsNormOp.build(hidden_dim=896, eps=1e-5, num_pllus=64)
        result = op_lowering_pass(mod)
        load_imm_r6 = [
            o for o in _ops_list(result)
            if LoadImmOp.isa(o) and LoadImmOp.dst(o) == 6
        ]
        assert sum(1 for o in load_imm_r6 if LoadImmOp.imm(o) == _RESIDUAL_VEC_BASE) >= 2

    def test_rms_norm_uses_lut_region_address(self):
        """RmsNorm SET_LUT 应读取 l1.lut_addr，而不是输出缓冲。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                op = RmsNormOp.build(hidden_dim=896, eps=1e-5, num_pllus=64)
                op.attributes["l1.lut_addr"] = _i32_attr(L1Layout().lut_start)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        lut_slot = L1Layout().lut_start >> 4
        lut_load = next(
            o for o in ops
            if LoadImmOp.isa(o) and LoadImmOp.dst(o) == 12 and LoadImmOp.imm(o) == lut_slot
        )
        set_lut = next(o for o in ops if SetLutOp.isa(o))
        assert lut_load is not None
        assert SetLutOp.src1(set_lut) == 12

    def test_layer_norm(self):
        """LayerNormOp → mean_sub + 委托 RmsNorm (含 L2 全局归约 + rsqrt LUT)"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                LayerNormOp.build(hidden_dim=896, eps=1e-5, num_pllus=64,
                                  l2_temp_base=0)
        result = op_lowering_pass(mod)
        names = _names(result)
        # mean_sub 段: sum reduce + VEC sub
        # rmsnorm 段: max reduce + sum reduce + rsqrt LUT + SCALE + gamma MUL
        assert names.count(VecOpOp.OPERATION_NAME) > 5
        assert names.count(ReduceOpOp.OPERATION_NAME) > 5
        assert SetLutOp.OPERATION_NAME in names       # rsqrt LUT
        assert LutExecOp.OPERATION_NAME in names      # LUT exec
        assert DmaReqOp.OPERATION_NAME in names       # gamma DMA
        assert BarrierOp.OPERATION_NAME in names       # L2 global reduce

    def test_rope(self):
        """RopeOp → VEC MUL/SUB/ADD rotate_half 指令序列"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                RopeOp.build(head_dim=64, rope_dim=64)
        result = op_lowering_pass(mod)
        names = _names(result)
        # 4 pairs × (2 copy + 4 mul + 1 sub + 1 add) = 32 VEC ops
        assert names.count(VecOpOp.OPERATION_NAME) == 32
        assert names.count(LoadImmOp.OPERATION_NAME) >= 40
        assert HaltOp.OPERATION_NAME not in names


# ============================================================
# 混合场景
# ============================================================

class TestMixedOps:
    """多 op 混合场景"""

    def test_sequence_preservation(self):
        """验证多个 op 的顺序在 lowering 后保持"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                BarrierHighOp.build(0)
                ElementwiseOp.build("add")
                BarrierHighOp.build(15)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert names == [
            BarrierOp.OPERATION_NAME,
            LoadImmOp.OPERATION_NAME,
            VecOpOp.OPERATION_NAME,
            BarrierOp.OPERATION_NAME,
        ]

    def test_no_pllu_high_ops_remain(self):
        """lowering 后不应有 pllu_high.* 剩余"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            ip = InsertionPoint(mod.body)
            with ip:
                TileLoopOp.build(dim="k", count=2, tile_size=511, remainder=385)
            _make_gemm_op(ip, is_first_k=1, is_last_k=1)
            with ip:
                DmaWaitHighOp.build()
                SwapBufferHighOp.build()
                TileLoopEndOp.build(dim="k")
        result = op_lowering_pass(mod)
        names = _names(result)
        for name in names:
            assert not name.startswith("pllu_high."), f"残留 PlluHigh op: {name}"

    def test_all_ops_are_pllu_low(self):
        """lowering 后所有 op 应为 pllu_low.*"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                ElementwiseOp.build("add")
                ActivationOp.build("silu")
                BarrierHighOp.build(0)
        result = op_lowering_pass(mod)
        names = _names(result)
        for name in names:
            assert name.startswith("pllu_low."), f"非 PlluLow op: {name}"

    def test_full_k_loop_structure(self):
        """完整 K 循环: prologue + loop(body) + epilogue"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            ip = InsertionPoint(mod.body)
            # Prologue
            with ip:
                DmaLoadWeightOp.build(src_offset=0, dst_addr=0x2000,
                                      size=2048, base_sel=0)
                DmaWaitHighOp.build()
            _make_gemm_op(ip, k_size=128, is_first_k=1, is_last_k=0, proj_idx=0)
            # K loop
            with ip:
                TileLoopOp.build(dim="k", count=6, tile_size=128, remainder=128)
                DmaPrefetchHighOp.build(src_offset=0, dst_addr=0x2000,
                                        size=2048, base_sel=0)
            _make_gemm_op(ip, k_size=128, is_first_k=0, is_last_k=0, proj_idx=0)
            with ip:
                DmaWaitHighOp.build()
                SwapBufferHighOp.build()
                TileLoopEndOp.build(dim="k")
            # Epilogue
            with ip:
                DmaPrefetchHighOp.build(src_offset=0, dst_addr=0x2000,
                                        size=2048, base_sel=0)
                DmaWaitHighOp.build()
                SwapBufferHighOp.build()
            _make_gemm_op(ip, k_size=128, is_first_k=0, is_last_k=1, proj_idx=0)

        result = op_lowering_pass(mod)
        names = _names(result)
        # 无 PlluHigh ops 残留
        for name in names:
            assert not name.startswith("pllu_high."), f"残留 PlluHigh op: {name}"
        # 关键指令都应存在
        assert LoadL1Op.OPERATION_NAME in names       # prologue param table read
        assert AddROp.OPERATION_NAME in names          # prefetch offset increment
        assert MacSetScaleOp.OPERATION_NAME in names   # epilogue dequant
        assert LoopStartOp.OPERATION_NAME in names
        assert LoopEndOp.OPERATION_NAME in names
        assert DmaReqOp.OPERATION_NAME in names
        assert DmaWaitOp.OPERATION_NAME in names
        assert SwapBufferOp.OPERATION_NAME in names


# ============================================================
# InputLoadOp lowering
# ============================================================

class TestInputLoadLowering:
    """InputLoadOp → DMA_REQ with direction=2 (L2→L1)"""

    def test_input_load_generates_dma_req(self):
        """InputLoadOp → DMA_REQ + DMA_WAIT"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu.dialects.pllu_high import InputLoadOp
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                InputLoadOp.build(l2_offset=0, size=128)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert DmaReqOp.OPERATION_NAME in names
        assert DmaWaitOp.OPERATION_NAME in names

    def test_input_load_direction_l2_to_l1(self):
        """DMA_REQ imm[13:12] = 2 (L2→L1)"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu.dialects.pllu_high import InputLoadOp
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                InputLoadOp.build(l2_offset=0, size=128)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        dma_ops = [o for o in ops if DmaReqOp.isa(o)]
        assert len(dma_ops) >= 1
        imm = DmaReqOp.imm(dma_ops[0])
        direction = (imm >> 12) & 0x3
        assert direction == 2, f"direction should be 2 (L2→L1), got {direction}"

    def test_input_load_length_units(self):
        """DMA length_units = size // 16"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu.dialects.pllu_high import InputLoadOp
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                InputLoadOp.build(l2_offset=0, size=256)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        dma_ops = [o for o in ops if DmaReqOp.isa(o)]
        imm = DmaReqOp.imm(dma_ops[0])
        length_units = imm & 0x3FF
        assert length_units == 256 // 16

    def test_input_load_registers(self):
        """普通 input_load (l2_offset=0) 用 R12 scratch 做 L2 源地址，dst=R9。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu.dialects.pllu_high import InputLoadOp
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                InputLoadOp.build(l2_offset=0, size=128)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        load_imm_ops = [o for o in ops if LoadImmOp.isa(o)]
        assert len(load_imm_ops) >= 1
        assert LoadImmOp.dst(load_imm_ops[0]) == 12
        dma_ops = [o for o in ops if DmaReqOp.isa(o)]
        assert DmaReqOp.src1(dma_ops[0]) == 12  # src = R12 (L2 scratch)
        assert DmaReqOp.src2(dma_ops[0]) == 9   # dst = R9 (L1)

    def test_input_load_nonzero_offset_uses_r4(self):
        """epilogue input_load (l2_offset>0) 用 R4 避免覆盖 R12 (step)。

        K_tiles=2 的 epilogue InputLoad 必须使用 R4 而非 R12，
        因为 DmaPrefetch 依赖 R12 保持 prologue 加载的 step 值。
        """
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu.dialects.pllu_high import InputLoadOp
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                InputLoadOp.build(l2_offset=127, size=1040)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        load_imm_ops = [o for o in ops if LoadImmOp.isa(o)]
        assert len(load_imm_ops) >= 1
        assert LoadImmOp.dst(load_imm_ops[0]) == 4
        dma_ops = [o for o in ops if DmaReqOp.isa(o)]
        assert DmaReqOp.src1(dma_ops[0]) == 4   # src = R4 (避免覆盖 R12)
        assert DmaReqOp.src2(dma_ops[0]) == 9   # dst = R9 (L1)

    def test_input_load_can_use_k_offset_reg(self):
        """K-loop input_load 可直接消费 R10，并在加载后推进偏移。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu.dialects.pllu_high import InputLoadOp
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                op = InputLoadOp.build(l2_offset=0, size=2032)
                op.attributes["use_k_offset_reg"] = _i32_attr(1)
                op.attributes["advance_k_offset"] = _i32_attr(1)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        dma = next(o for o in ops if DmaReqOp.isa(o))
        assert DmaReqOp.src1(dma) == 10
        add = next(o for o in ops if AddROp.isa(o))
        assert AddROp.dst(add) == 10
        assert AddROp.src1(add) == 10
        assert AddROp.src2(add) == 4

    def test_input_load_uses_l2_direct_base_sel(self):
        """普通 input_load 的 l2_offset 是绝对 L2 偏移，应编码为 base_sel=3。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu.dialects.pllu_high import InputLoadOp
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                InputLoadOp.build(l2_offset=0x1234, size=128)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        dma_ops = [o for o in ops if DmaReqOp.isa(o)]
        assert len(dma_ops) >= 1
        imm = DmaReqOp.imm(dma_ops[0])
        base_sel = (imm >> 10) & 0x3
        assert base_sel == 3

    def test_input_load_supports_custom_base_sel(self):
        """普通 input_load 可显式指定非默认 DMA base。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu.dialects.pllu_high import InputLoadOp
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                InputLoadOp.build(l2_offset=0, size=128, base_sel=2)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        dma_ops = [o for o in ops if DmaReqOp.isa(o)]
        assert len(dma_ops) >= 1
        imm = DmaReqOp.imm(dma_ops[0])
        base_sel = (imm >> 10) & 0x3
        assert base_sel == 2

    def test_input_load_supports_custom_dst_addr(self):
        """parallel residual restore 可显式写回自定义 L1 目标地址。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu.dialects.pllu_high import InputLoadOp
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                InputLoadOp.build(l2_offset=0, size=128, dst_addr=0x1200)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        load_imm_ops = [o for o in ops if LoadImmOp.isa(o)]
        dst_load = next(o for o in load_imm_ops if LoadImmOp.dst(o) == 14)
        dma = next(o for o in ops if DmaReqOp.isa(o))
        assert LoadImmOp.imm(dst_load) == 0x1200 >> 4
        assert DmaReqOp.src1(dma) == 12
        assert DmaReqOp.src2(dma) == 14

    def test_input_load_supports_pllu_shard_offset(self):
        """parallel residual restore 可按 pllu_id 自动计算 L2 shard 偏移。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu.dialects.pllu_high import InputLoadOp
        from pllu.dialects.pllu_low import LoadImm16Op
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                op = InputLoadOp.build(l2_offset=0x400, size=128)
                op.attributes["use_pllu_shard_offset"] = _i32_attr(1)
                op.attributes["shard_units"] = _i32_attr(8)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        load_l2_base = next(
            o for o in ops
            if (LoadImmOp.isa(o) and LoadImmOp.dst(o) == 10)
            or (LoadImm16Op.isa(o) and LoadImm16Op.dst(o) == 10)
        )
        load_shard_units = next(
            o for o in ops
            if LoadImmOp.isa(o) and LoadImmOp.dst(o) == 4
        )
        mul = next(o for o in ops if MulROp.isa(o))
        add = next(o for o in ops if AddROp.isa(o))
        dma = next(o for o in ops if DmaReqOp.isa(o))
        if LoadImmOp.isa(load_l2_base):
            assert LoadImmOp.imm(load_l2_base) == 0x400
        else:
            assert LoadImm16Op.imm16(load_l2_base) == 0x400
        assert LoadImmOp.imm(load_shard_units) == 8
        assert MulROp.dst(mul) == 12
        assert MulROp.src1(mul) == 1
        assert MulROp.src2(mul) == 4
        assert AddROp.dst(add) == 10
        assert AddROp.src1(add) == 10
        assert AddROp.src2(add) == 12
        assert DmaReqOp.src1(dma) == 10
        assert DmaReqOp.src2(dma) == 9


# ============================================================
# 动态循环 lowering (CMP_R + BRANCH_IF)
# ============================================================

class TestDynamicLoopLowering:
    """symbolic_reg 标记的 TiledGemmOp → CMP_R + BRANCH_IF 动态循环"""

    def _make_symbolic_gemm(self, symbolic_reg=2, k_size=64):
        """构建带 symbolic_reg 的 TiledGemmOp"""
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            ip = InsertionPoint(mod.body)
            gemm = _make_gemm_op(ip, k_size=k_size, is_first_k=1, is_last_k=1)
            gemm.attributes["symbolic_reg"] = _i32_attr(symbolic_reg)
            gemm.attributes["symbolic_dim"] = \
                IntegerAttr.get(IntegerType.get_signless(32), 0)  # placeholder
            # 用 StringAttr 替换
            from mlir.ir import StringAttr
            gemm.attributes["symbolic_dim"] = StringAttr.get("k")
        return mod

    def test_has_cmp_and_branch(self):
        """动态 GemmOp 生成 CMP_R + BRANCH_IF"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        mod = self._make_symbolic_gemm()
        result = op_lowering_pass(mod)
        names = _names(result)
        assert CmpROp.OPERATION_NAME in names, f"缺少 CMP_R, ops: {names}"
        assert BranchIfOp.OPERATION_NAME in names, f"缺少 BRANCH_IF, ops: {names}"

    def test_no_loop_start(self):
        """动态 GemmOp 不生成 LOOP_START"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        mod = self._make_symbolic_gemm()
        result = op_lowering_pass(mod)
        names = _names(result)
        assert LoopStartOp.OPERATION_NAME not in names

    def test_has_mac_start(self):
        """动态循环体内仍有 MAC_START"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        mod = self._make_symbolic_gemm()
        result = op_lowering_pass(mod)
        names = _names(result)
        assert MacStartOp.OPERATION_NAME in names

    def test_branch_if_uses_cmp_result(self):
        """BRANCH_IF 的 src1 应与 CMP_R 的 dst 一致"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        mod = self._make_symbolic_gemm()
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        cmp_ops = [o for o in ops if CmpROp.isa(o)]
        branch_ops = [o for o in ops if BranchIfOp.isa(o)]
        assert len(cmp_ops) >= 1
        assert len(branch_ops) >= 1
        cmp_dst = CmpROp.dst(cmp_ops[0])
        branch_src = BranchIfOp.src1(branch_ops[0])
        assert cmp_dst == branch_src, \
            f"CMP_R dst={cmp_dst} != BRANCH_IF src1={branch_src}"

    def test_non_symbolic_unchanged(self):
        """无 symbolic_reg 的 TiledGemmOp 行为不变"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            ip = InsertionPoint(mod.body)
            _make_gemm_op(ip, k_size=64, is_first_k=1, is_last_k=1)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert CmpROp.OPERATION_NAME not in names
        assert BranchIfOp.OPERATION_NAME not in names


# ============================================================
# RmsNorm gamma DMA + VEC MUL
# ============================================================

class TestRmsNormGamma:
    """RmsNormOp 应包含 gamma 权重加载 (DMA) 和逐元素乘法 (VEC MUL)"""

    def test_rms_norm_has_gamma_dma_and_mul(self):
        """_lower_rms_norm 应包含 gamma DMA + VEC MUL"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass

        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                RmsNormOp.build(hidden_dim=1024, eps=1e-5,
                                num_pllus=64, l2_temp_base=0x78000)
        result = op_lowering_pass(mod)
        ops = list(result.body.operations)
        names = [str(op.name) for op in ops]

        # 应有 DMA (gamma 加载)
        assert DmaReqOp.OPERATION_NAME in names, "缺少 gamma DMA"
        assert DmaWaitOp.OPERATION_NAME in names, "缺少 DMA wait"
        # VecOp 数量: 残差拷贝(1) + x²(1) + scale(1) + gamma_mul(1) = 4
        vec_count = names.count(VecOpOp.OPERATION_NAME)
        assert vec_count >= 4, f"VecOp 不足: {vec_count}"
        # 至少 10 条指令 (7 原有 + DMA 2 + gamma MUL 1 + load_l1)
        assert len(ops) >= 10, f"指令数不足: {len(ops)}"

    def test_gamma_dma_imm_encoding(self):
        """gamma DMA imm 编码: 仅搬运当前 PLLU 的 gamma 切片。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass

        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                RmsNormOp.build(hidden_dim=1024, eps=1e-5,
                                num_pllus=64, l2_temp_base=0x78000)
        result = op_lowering_pass(mod)
        ops = list(result.body.operations)
        dma_ops = [o for o in ops if DmaReqOp.isa(o)]
        assert len(dma_ops) >= 1
        # 过滤出 gamma DMA (DRAM→L1, direction=0, base_sel=0)，跳过 L2 归约 DMA
        gamma_dmas = [o for o in dma_ops
                      if (DmaReqOp.imm(o) >> 12) & 0x3 == 0]
        assert len(gamma_dmas) >= 1, "未找到 gamma DMA (direction=0)"
        imm = DmaReqOp.imm(gamma_dmas[0])
        length_units = imm & 0x3FF
        base_sel = (imm >> 10) & 0x3
        direction = (imm >> 12) & 0x3
        # hidden_dim=1024, num_pllus=64 → local_dim=16 → 32B / 16 = 2 units
        assert length_units == 2, f"length_units 期望 2, 得到 {length_units}"
        assert base_sel == 0, f"base_sel 期望 0, 得到 {base_sel}"
        assert direction == 0, f"direction 期望 0 (DRAM→L1), 得到 {direction}"

    def test_gamma_load_l1_reads_param_table(self):
        """gamma DRAM 偏移从参数表读取 (LoadL1Op)"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass

        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                RmsNormOp.build(hidden_dim=1024, eps=1e-5,
                                num_pllus=64, l2_temp_base=0x78000)
        result = op_lowering_pass(mod)
        ops = list(result.body.operations)
        load_l1_ops = [o for o in ops if LoadL1Op.isa(o)]
        assert len(load_l1_ops) >= 1, "缺少 LoadL1Op (gamma 参数表读取)"
        # 应读 gamma slot 0 (第一个 norm)
        expected_slot = ParamTableLayout.slot_index(
            ParamTableLayout.GAMMA_OFFSET_BASE, 0)
        found = any(LoadL1Op.imm(o) == expected_slot for o in load_l1_ops)
        assert found, f"未找到 gamma slot={expected_slot} 的 LoadL1Op"

    def test_gamma_dma_rounds_up_to_16b_units(self):
        """local_dim=14 的 gamma(28B) 应向上对齐到 2 个 16B DMA 单位。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass

        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                RmsNormOp.build(hidden_dim=896, eps=1e-5,
                                num_pllus=64, l2_temp_base=0x78000)
        result = op_lowering_pass(mod)
        ops = list(result.body.operations)
        dma_ops = [o for o in ops if DmaReqOp.isa(o)]
        assert len(dma_ops) >= 1
        # 过滤出 gamma DMA (DRAM→L1, direction=0)，跳过 L2 归约 DMA
        gamma_dmas = [o for o in dma_ops
                      if (DmaReqOp.imm(o) >> 12) & 0x3 == 0]
        assert len(gamma_dmas) >= 1, "未找到 gamma DMA (direction=0)"
        imm = DmaReqOp.imm(gamma_dmas[0])
        length_units = imm & 0x3FF
        assert length_units == 2, f"length_units 期望 2, 得到 {length_units}"

    def test_gamma_mul_is_last_vec_op(self):
        """gamma MUL 的最后一条 VecOp 应是 tail chunk 的 MUL。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass

        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                RmsNormOp.build(hidden_dim=1024, eps=1e-5,
                                num_pllus=64, l2_temp_base=0x78000)
        result = op_lowering_pass(mod)
        ops = list(result.body.operations)
        vec_ops = [o for o in ops if VecOpOp.isa(o)]
        assert len(vec_ops) >= 4
        last_vec = vec_ops[-1]
        assert VecOpOp.imm(last_vec) == 2
        assert VecOpOp.dst(last_vec) == 12


class TestRmsNormSimNumerical:
    """仿真器级 E2E: RmsNormOp lowering → encode → Tile.run → 数值对比"""

    def test_normalized_rsqrt_e2e_accuracy(self):
        """编译 RmsNormOp 微码并在仿真器中执行，验证输出 vs numpy 参考。"""
        import numpy as np
        import struct
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu_compiler.core.l1_layout import L1Layout
        from pllu_compiler.core.l2_layout import L2Layout
        from sim.tile import Tile
        from sim.isa import Instruction, Opcode, encode as isa_encode
        from scripts.run_inference import make_rsqrt_lut_tuple, make_lut_l1_data
        from mlir.ir import IntegerAttr as MlirIntAttr

        hidden_dim = 576
        num_pllus = 64
        local_dim = hidden_dim // num_pllus
        eps = 1e-5

        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                op = RmsNormOp.build(hidden_dim=hidden_dim, eps=eps,
                                     num_pllus=num_pllus,
                                     l2_temp_base=0x78000)
                op.attributes["l1.lut_addr"] = _i32_attr(L1Layout().lut_start)
        result = op_lowering_pass(mod)

        from pllu_compiler.backend.isa_encoder import _build_op_map
        op_map = _build_op_map()
        instr_words = []
        for op in result.body.operations:
            op_name = str(op.name)
            if op_name not in op_map:
                continue
            opcode = op_map[op_name]
            kwargs = {"dst": 0, "src1": 0, "src2": 0, "imm": 0, "imm16": 0}
            for field in ("dst", "src1", "src2", "imm", "imm16"):
                try:
                    kwargs[field] = MlirIntAttr(op.attributes[field]).value
                except (KeyError, IndexError):
                    pass
            instr_words.append(isa_encode(Instruction(opcode=opcode, **kwargs)))
        instr_words.append(isa_encode(Instruction(Opcode.HALT)))

        tile = Tile(rows=8, cols=8, dram_size=64 * 1024)
        tile.load_program(instr_words)
        l2 = L2Layout()

        rng = np.random.default_rng(42)
        x_full = rng.standard_normal(hidden_dim).astype(np.float16)

        rsqrt_lut, lut_min, lut_max = make_rsqrt_lut_tuple()
        gamma = np.ones(local_dim, dtype=np.float16)
        gamma_offset = 0
        lut_bytes = make_lut_l1_data(rsqrt_lut, lut_min, lut_max)

        for i, pllu in enumerate(tile.pllus):
            shard = x_full[i * local_dim:(i + 1) * local_dim]
            for is_dma in (False, True):
                pllu.l1.write_block(0x0000, shard.tobytes(), is_dma=is_dma)
                pllu.l1.write_block(L1Layout().lut_start, lut_bytes, is_dma=is_dma)

            pllu.dma.set_base(0, 0)  # DRAM
            gamma_dram_addr = gamma_offset + i * local_dim * 2
            tile.dram[gamma_dram_addr:gamma_dram_addr + local_dim * 2] = gamma.tobytes()

            param_base = 0x7E00
            pllu.l1.write_block(param_base, b'\x00' * 256)
            pllu.l1.write_block(param_base, b'\x00' * 256, is_dma=True)
            import struct
            param_data = bytearray(256)
            gamma_slot = ParamTableLayout.slot_index(
                ParamTableLayout.GAMMA_OFFSET_BASE, 0)
            struct.pack_into('<H', param_data, gamma_slot * 2,
                            gamma_dram_addr // 16)
            pllu.l1.write_block(param_base, bytes(param_data))
            pllu.l1.write_block(param_base, bytes(param_data), is_dma=True)

            pllu.sequencer.regs[1] = i
            pllu.sequencer.regs[3] = param_base // 2

            pllu.set_preloaded_luts([(rsqrt_lut, lut_min, lut_max)])

        tile.l2.write_block(l2.input_base, x_full.astype(np.float16).tobytes())
        tile.configure_input_refresh({hidden_dim}, src_addr=0x0000,
                                     l2_base=l2.input_base)

        cycles = tile.run(max_cycles=500_000)
        assert cycles < 500_000, f"未在限定周期内 HALT: {cycles}"

        parts = []
        for pllu in tile.pllus:
            raw = pllu.l1.read_block(0x0000, local_dim * 2)
            parts.append(np.frombuffer(raw, dtype=np.float16).copy())
        sim_out = np.concatenate(parts).astype(np.float32)

        x_f32 = x_full.astype(np.float32)
        rms = np.sqrt(np.mean(x_f32 ** 2) + eps)
        ref_out = (x_f32 / rms) * gamma[0].astype(np.float32)

        cos_sim = float(np.dot(sim_out, ref_out) /
                        (np.linalg.norm(sim_out) * np.linalg.norm(ref_out) + 1e-30))
        max_rel = float(np.max(np.abs(sim_out - ref_out) /
                        (np.abs(ref_out) + 1e-6)))
        assert cos_sim > 0.999, f"cos_sim={cos_sim:.6f}, 期望 > 0.999"
        assert max_rel < 0.05, f"max_rel={max_rel:.4f}, 期望 < 5%"


# ============================================================
# KV Cache DMA lowering
# ============================================================

class TestKvCacheStoreLowering:
    """DmaStoreResultOp kv_store > 0 → L1→L2 DMA 序列"""

    def test_kv_store_generates_l1_to_l2(self):
        """kv_store=1 时生成 LOAD_L1 + ADD_R + DMA_REQ + DMA_WAIT"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                DmaStoreResultOp.build(
                    src_addr=0, dst_offset=0,
                    size=128, base_sel=1, kv_store=1)
        result = op_lowering_pass(mod)
        names = _names(result)
        # 应有 LOAD_L1 (参数表读取) + ADD_R (地址计算) + DMA_REQ + DMA_WAIT
        assert LoadL1Op.OPERATION_NAME in names
        assert AddROp.OPERATION_NAME in names
        assert DmaReqOp.OPERATION_NAME in names
        assert DmaWaitOp.OPERATION_NAME in names

    def test_kv_store_dma_direction_is_l1_to_l2(self):
        """kv_store DMA imm 的 direction=3 (L1→L2), base_sel=1 (KV)"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                DmaStoreResultOp.build(
                    src_addr=0, dst_offset=0,
                    size=128, base_sel=1, kv_store=1)
        result = op_lowering_pass(mod)
        dma_ops = [op for op in result.body.operations
                   if str(op.name) == DmaReqOp.OPERATION_NAME]
        assert len(dma_ops) >= 1
        imm = IntegerAttr(dma_ops[0].attributes["imm"]).value
        direction = (imm >> 12) & 0x3
        base_sel = (imm >> 10) & 0x3
        assert direction == 3, f"direction={direction}, expected 3 (L1→L2)"
        assert base_sel == 1, f"base_sel={base_sel}, expected 1 (KV)"

    def test_kv_store_v_cache_uses_v_head_offset(self):
        """kv_store=2 (V cache) 使用 KV_V_HEAD_OFFSET 参数表 slot"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                DmaStoreResultOp.build(
                    src_addr=0, dst_offset=0,
                    size=128, base_sel=1, kv_store=2)
        result = op_lowering_pass(mod)
        load_l1_ops = [op for op in result.body.operations
                       if str(op.name) == LoadL1Op.OPERATION_NAME]
        # 第一个 LOAD_L1 应读 V head offset slot
        expected_slot = ParamTableLayout.slot_index(
            ParamTableLayout.KV_V_HEAD_OFFSET, 0)
        assert any(LoadL1Op.imm(o) == expected_slot for o in load_l1_ops), \
            f"未找到 V head offset slot={expected_slot}"

    def test_kv_store_uses_position_reg_instead_of_r10(self):
        """kv_store 地址偏移应由 R2=current_position 推导，不应依赖 R10。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                DmaStoreResultOp.build(
                    src_addr=0, dst_offset=0,
                    size=128, base_sel=1, kv_store=1)
        result = op_lowering_pass(mod)
        mul_ops = [op for op in result.body.operations if MulROp.isa(op)]
        assert len(mul_ops) >= 1
        assert MulROp.src1(mul_ops[0]) == 2 or MulROp.src2(mul_ops[0]) == 2
        add_ops = [op for op in result.body.operations if AddROp.isa(op)]
        assert len(add_ops) >= 1
        assert AddROp.src2(add_ops[0]) == 7

    def test_kv_store_writer_ids_generate_exact_writer_guard(self):
        """kv_writer_ids 应生成精确 writer 过滤，避免组内重复覆盖同一 KV slot。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                op = DmaStoreResultOp.build(
                    src_addr=0, dst_offset=0,
                    size=128, base_sel=1, kv_store=1,
                    num_active_pllus=32,
                )
                op.attributes["kv_writer_ids"] = ArrayAttr.get([
                    _i32_attr(0), _i32_attr(8), _i32_attr(16), _i32_attr(24),
                ])
        result = op_lowering_pass(mod)
        load_imm_r14 = [
            LoadImmOp.imm(op) for op in result.body.operations
            if LoadImmOp.isa(op) and LoadImmOp.dst(op) == 14
        ]
        # 32 是活跃 PLLU 上界，其余是允许写入的精确 writer ids
        assert load_imm_r14[:5] == [32, 0, 8, 16, 24]
        branch_ops = [op for op in result.body.operations if str(op.name) == "pllu_low.branch"]
        assert len(branch_ops) >= 2, "应同时存在 active guard 和 writer guard 的 skip branch"
        cmp_eq_ops = [
            op for op in result.body.operations
            if CmpROp.isa(op) and CmpROp.imm(op) == 1
        ]
        assert len(cmp_eq_ops) >= 4, "每个 writer id 都应生成一次精确相等比较"

    def test_non_kv_store_unchanged(self):
        """kv_store=0 时行为不变 (L1→DRAM, direction=1)"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                DmaStoreResultOp.build(
                    src_addr=0x100, dst_offset=0x200,
                    size=128, base_sel=0)
        result = op_lowering_pass(mod)
        dma_ops = [op for op in result.body.operations
                   if str(op.name) == DmaReqOp.OPERATION_NAME]
        assert len(dma_ops) >= 1
        imm = IntegerAttr(dma_ops[0].attributes["imm"]).value
        direction = (imm >> 12) & 0x3
        assert direction == 1, f"direction={direction}, expected 1 (L1→DRAM)"

    def test_non_kv_store_act_base_uses_l1_to_l2(self):
        """base_sel=2 时普通 dma_store_result 应走 L1→L2 临时区写回。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                DmaStoreResultOp.build(
                    src_addr=0x100, dst_offset=0x20,
                    size=64, base_sel=2)
        result = op_lowering_pass(mod)
        dma_ops = [op for op in result.body.operations if DmaReqOp.isa(op)]
        assert len(dma_ops) >= 1
        imm = IntegerAttr(dma_ops[0].attributes["imm"]).value
        direction = (imm >> 12) & 0x3
        base_sel = (imm >> 10) & 0x3
        assert direction == 3
        assert base_sel == 2


class TestKvCacheLoadLowering:
    """InputLoadOp kv_read > 0 → L2→L1 DMA 序列 via KV base"""

    def test_kv_read_generates_load_l1_and_dma(self):
        """kv_read=1 时生成 LOAD_L1 (head offset) + DMA_REQ + DMA_WAIT"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu.dialects.pllu_high import InputLoadOp
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                InputLoadOp.build(l2_offset=0, size=1024, kv_read=1)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert LoadL1Op.OPERATION_NAME in names, "缺少 LOAD_L1 (head offset)"
        assert DmaReqOp.OPERATION_NAME in names
        assert DmaWaitOp.OPERATION_NAME in names

    def test_kv_read_dma_direction_and_base_sel(self):
        """kv_read DMA imm: direction=2 (L2→L1), base_sel=1 (KV)"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu.dialects.pllu_high import InputLoadOp
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                InputLoadOp.build(l2_offset=0, size=1024, kv_read=1)
        result = op_lowering_pass(mod)
        dma_ops = [op for op in result.body.operations
                   if str(op.name) == DmaReqOp.OPERATION_NAME]
        assert len(dma_ops) >= 1
        imm = IntegerAttr(dma_ops[0].attributes["imm"]).value
        direction = (imm >> 12) & 0x3
        base_sel = (imm >> 10) & 0x3
        assert direction == 2, f"direction={direction}, expected 2 (L2→L1)"
        assert base_sel == 1, f"base_sel={base_sel}, expected 1 (KV)"

    def test_kv_read_v_cache_uses_v_head_offset(self):
        """kv_read=2 (V cache) 使用 KV_V_HEAD_OFFSET 参数表 slot"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu.dialects.pllu_high import InputLoadOp
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                InputLoadOp.build(l2_offset=0, size=1024, kv_read=2)
        result = op_lowering_pass(mod)
        load_l1_ops = [op for op in result.body.operations
                       if str(op.name) == LoadL1Op.OPERATION_NAME]
        expected_slot = ParamTableLayout.slot_index(
            ParamTableLayout.KV_V_HEAD_OFFSET, 0)
        assert any(LoadL1Op.imm(o) == expected_slot for o in load_l1_ops), \
            f"未找到 V head offset slot={expected_slot}"

    def test_kv_read_uses_r12_not_r10(self):
        """kv_read 应使用 R12 scratch，避免破坏 R10=input_base。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu.dialects.pllu_high import InputLoadOp
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                InputLoadOp.build(l2_offset=0, size=1024, kv_read=1)
        result = op_lowering_pass(mod)
        load_l1_ops = [op for op in result.body.operations if LoadL1Op.isa(op)]
        assert len(load_l1_ops) >= 1
        assert LoadL1Op.dst(load_l1_ops[0]) == 12
        dma_ops = [op for op in result.body.operations if DmaReqOp.isa(op)]
        assert len(dma_ops) >= 1
        assert DmaReqOp.src1(dma_ops[0]) == 12

    def test_non_kv_read_unchanged(self):
        """kv_read=0 时走绝对 L2 偏移 (direction=2, base_sel=3)。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu.dialects.pllu_high import InputLoadOp
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                InputLoadOp.build(l2_offset=0, size=128)
        result = op_lowering_pass(mod)
        dma_ops = [op for op in result.body.operations
                   if str(op.name) == DmaReqOp.OPERATION_NAME]
        assert len(dma_ops) >= 1
        imm = IntegerAttr(dma_ops[0].attributes["imm"]).value
        direction = (imm >> 12) & 0x3
        base_sel = (imm >> 10) & 0x3
        assert direction == 2
        assert base_sel == 3  # 普通 L2→L1 使用 L2_DIRECT


class TestDynamicGemmDmaDirection:
    """dynamic gemm 使用 dma_direction/dma_base_sel 属性"""

    def _make_symbolic_gemm_with_dma(self, dma_direction=0, dma_base_sel=0,
                                      symbolic_reg=2, k_size=64,
                                      symbolic_dim="k",
                                      activation_source=0,
                                      precision=0):
        """构建带 dma_direction/dma_base_sel 的 symbolic TiledGemmOp"""
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            ip = InsertionPoint(mod.body)
            gemm = _make_gemm_op(
                ip, k_size=k_size, is_first_k=1, is_last_k=1,
                precision=precision,
            )
            gemm.attributes["symbolic_reg"] = _i32_attr(symbolic_reg)
            from mlir.ir import StringAttr
            gemm.attributes["symbolic_dim"] = StringAttr.get(symbolic_dim)
            gemm.attributes["activation_source"] = _i32_attr(activation_source)
            if dma_direction > 0:
                gemm.attributes["dma_direction"] = _i32_attr(dma_direction)
                gemm.attributes["dma_base_sel"] = _i32_attr(dma_base_sel)
        return mod

    def test_default_dma_direction_is_dram(self):
        """无 dma_direction 属性时默认 direction=0 (DRAM→L1)"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        mod = self._make_symbolic_gemm_with_dma()
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        dma_ops = [o for o in ops if DmaReqOp.isa(o)]
        assert len(dma_ops) >= 1
        imm = DmaReqOp.imm(dma_ops[0])
        direction = (imm >> 12) & 0x3
        assert direction == 0, f"默认 direction={direction}, expected 0 (DRAM→L1)"

    def test_kv_dma_direction_l2_to_l1(self):
        """dma_direction=2, dma_base_sel=1 → DMA_REQ imm 使用 L2→L1 + KV base"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        mod = self._make_symbolic_gemm_with_dma(dma_direction=2, dma_base_sel=1)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        dma_ops = [o for o in ops if DmaReqOp.isa(o)]
        assert len(dma_ops) >= 1
        imm = DmaReqOp.imm(dma_ops[0])
        direction = (imm >> 12) & 0x3
        base_sel = (imm >> 10) & 0x3
        assert direction == 2, f"direction={direction}, expected 2 (L2→L1)"
        assert base_sel == 1, f"base_sel={base_sel}, expected 1 (KV)"

    def test_kv_qk_dynamic_gemm_uses_k_head_and_write_size_slots(self):
        """qk dynamic gemm (symbolic_dim=m) 应读 K head offset + KV_WRITE_SIZE。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        mod = self._make_symbolic_gemm_with_dma(
            dma_direction=2, dma_base_sel=1, symbolic_dim="m")
        result = op_lowering_pass(mod)
        load_l1_ops = [o for o in _ops_list(result) if LoadL1Op.isa(o)]
        assert len(load_l1_ops) >= 2
        expected_head = ParamTableLayout.slot_index(
            ParamTableLayout.KV_K_HEAD_OFFSET, 0)
        expected_step = ParamTableLayout.slot_index(
            ParamTableLayout.KV_WRITE_SIZE, 0)
        assert LoadL1Op.imm(load_l1_ops[0]) == expected_head
        assert LoadL1Op.imm(load_l1_ops[1]) == expected_step
        mac_ops = [o for o in _ops_list(result) if MacStartOp.isa(o)]
        assert len(mac_ops) >= 1
        assert MacStartOp.src2(mac_ops[0]) == 9

    def test_kv_value_dynamic_gemm_uses_v_head_and_write_size_slots(self):
        """value dynamic gemm (symbolic_dim=k) 应读 V head offset + KV_WRITE_SIZE。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        mod = self._make_symbolic_gemm_with_dma(
            dma_direction=2, dma_base_sel=1, symbolic_dim="k",
            activation_source=1)
        result = op_lowering_pass(mod)
        load_l1_ops = [o for o in _ops_list(result) if LoadL1Op.isa(o)]
        assert len(load_l1_ops) >= 2
        expected_head = ParamTableLayout.slot_index(
            ParamTableLayout.KV_V_HEAD_OFFSET, 0)
        expected_step = ParamTableLayout.slot_index(
            ParamTableLayout.KV_WRITE_SIZE, 0)
        assert LoadL1Op.imm(load_l1_ops[0]) == expected_head
        assert LoadL1Op.imm(load_l1_ops[1]) == expected_step
        mac_ops = [o for o in _ops_list(result) if MacStartOp.isa(o)]
        assert len(mac_ops) >= 1
        assert MacStartOp.src2(mac_ops[0]) == 5

    def test_attention_value_head_local_emits_scale_add_chunks(self):
        """head-local `score@V` 应走逐 token DMA + SCALE/ADD。"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        mod = self._make_symbolic_gemm_with_dma(
            dma_direction=2, dma_base_sel=1, symbolic_dim="k",
            activation_source=1, k_size=512, precision=2,
        )
        gemm = next(o for o in mod.body.operations if TiledGemmOp.isa(o))
        with mod.context:
            gemm.attributes["attn_value_head_local"] = _i32_attr(1)
            gemm.attributes["output_elems"] = _i32_attr(64)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        dma2d_ops = [o for o in ops if DmaReq2dOp.isa(o)]
        mac_ops = [o for o in ops if MacStartOp.isa(o)]
        dma_ops = [o for o in ops if DmaReqOp.isa(o)]
        vec_ops = [o for o in ops if VecOpOp.isa(o)]
        assert len(dma2d_ops) == 0
        assert len(mac_ops) == 0
        assert len(dma_ops) >= 64
        assert any(
            VecOpOp.dst(o) == 4 and VecOpOp.src1(o) == 5 and VecOpOp.src2(o) == 5
            for o in vec_ops
        )
        assert any((VecOpOp.imm(o) & 0xF) == 14 for o in vec_ops)  # SCALE
        assert any((VecOpOp.imm(o) & 0xF) == 0 for o in vec_ops)   # ADD


class TestCondBranchLowering:
    """CondBranchOp → CMP_R + BRANCH_IF 条件跳过"""

    def test_pllu_active_lt(self):
        """pllu_active_lt N → LOAD_IMM + CMP_R + LOAD_IMM + SUB_R + BRANCH_IF"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu.dialects.pllu_high import CondBranchOp
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                CondBranchOp.build("pllu_active_lt 14", skip_count=3)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert LoadImmOp.OPERATION_NAME in names
        assert CmpROp.OPERATION_NAME in names
        assert SubROp.OPERATION_NAME in names
        assert BranchIfOp.OPERATION_NAME in names

        ops = _ops_list(result)
        # LOAD_IMM R14, 14
        load_ops = [o for o in ops if LoadImmOp.isa(o)]
        assert any(LoadImmOp.dst(o) == 14 and LoadImmOp.imm(o) == 14 for o in load_ops)
        # CMP_R R14, R1, R14, 0 (less-than)
        cmp_ops = [o for o in ops if CmpROp.isa(o)]
        assert len(cmp_ops) == 1
        assert CmpROp.dst(cmp_ops[0]) == 14
        assert CmpROp.src1(cmp_ops[0]) == 1   # R1 = pllu_id
        assert CmpROp.imm(cmp_ops[0]) == 0    # mode 0 = less-than
        # BRANCH_IF R14, 3
        br_ops = [o for o in ops if BranchIfOp.isa(o)]
        assert len(br_ops) == 1
        assert BranchIfOp.src1(br_ops[0]) == 14
        assert BranchIfOp.imm(br_ops[0]) == 3

    def test_pllu_mod_power_of_two(self):
        """pllu_mod 4 == 0 → AND + CMP_R + BRANCH_IF"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu.dialects.pllu_high import CondBranchOp
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                CondBranchOp.build("pllu_mod 4 == 0", skip_count=2)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)

        # AND_R R14, R1, R14 (mask = 3 = 4-1)
        and_ops = [o for o in ops if AndROp.isa(o)]
        assert len(and_ops) == 1
        assert AndROp.dst(and_ops[0]) == 14
        assert AndROp.src1(and_ops[0]) == 1   # R1 = pllu_id
        # CMP_R R14, R14, R12, 1 (equality check)
        cmp_ops = [o for o in ops if CmpROp.isa(o)]
        assert len(cmp_ops) == 1
        assert CmpROp.imm(cmp_ops[0]) == 1    # mode 1 = equality
        # BRANCH_IF skip_count=2
        br_ops = [o for o in ops if BranchIfOp.isa(o)]
        assert len(br_ops) == 1
        assert BranchIfOp.imm(br_ops[0]) == 2

    def test_unknown_condition_warns(self):
        """无法解析的条件字符串生成 NOP + 警告"""
        import warnings
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu.dialects.pllu_high import CondBranchOp
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                CondBranchOp.build("some_unknown_condition")
        with warnings.catch_warnings(record=True) as w:
            warnings.simplefilter("always")
            result = op_lowering_pass(mod)
        assert any("无法解析条件" in str(warning.message) for warning in w)
        ops = _ops_list(result)
        assert any(NopOp.isa(o) for o in ops)

    def test_default_skip_count(self):
        """skip_count 默认为 0 时使用 1"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu.dialects.pllu_high import CondBranchOp
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                CondBranchOp.build("pllu_active_lt 9")  # skip_count=0 default
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        br_ops = [o for o in ops if BranchIfOp.isa(o)]
        assert len(br_ops) == 1
        assert BranchIfOp.imm(br_ops[0]) == 1  # 默认 skip 1
