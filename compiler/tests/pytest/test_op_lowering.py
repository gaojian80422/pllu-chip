"""OpLowering pass 测试 — PlluHigh ops → PlluLow ops

测试新 K 硬件循环寄存器方案:
- R3 = 参数表基地址 (0x3F00, 初始化)
- R4 = L1 权重目标地址 (初始化)
- R7 = DMA 源偏移 (load_l1 + add_r 递增)
- R8/R9 = MAC 权重/激活地址
- R12 = step / scale 地址 (时间分离)
"""
import pytest
from mlir.ir import Context, Location, InsertionPoint, Module, IntegerAttr, IntegerType
from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import (
    TiledGemmOp, TileLoopOp, TileLoopEndOp, DmaLoadWeightOp, DmaWaitHighOp,
    DmaPrefetchHighOp, SwapBufferHighOp, StoreTileResultOp, DmaStoreResultOp,
    ElementwiseOp, ActivationOp, SoftmaxOp, RmsNormOp, LayerNormOp, RopeOp,
    BarrierHighOp, ReduceHighOp, LayerLoopOp,
)
from pllu.dialects.pllu_low import (
    MacConfigOp, MacStartOp, MacSetScaleOp, LoadImmOp, LoadL1Op, AddROp, ShlROp,
    LoopStartOp, LoopEndOp, DmaReqOp, DmaWaitOp, SwapBufferOp,
    VecOpOp, SetLutOp, LutExecOp, ReduceOpOp, BarrierOp, L2LoadVOp, StoreL1Op,
    NopOp, CmpROp, BranchIfOp,
)
from pllu_compiler.core.l1_layout import ParamTableLayout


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
        """prologue 生成 load_l1 读参数表"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            ip = InsertionPoint(mod.body)
            _make_gemm_op(ip, is_first_k=1, is_last_k=0, proj_idx=2)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert LoadL1Op.OPERATION_NAME in names
        # 应有 2 个 load_l1: R7 (DRAM offset) + R12 (step)
        load_l1_ops = [o for o in _ops_list(result) if LoadL1Op.isa(o)]
        assert len(load_l1_ops) == 2
        # R7 = DRAM offset from param table
        assert LoadL1Op.dst(load_l1_ops[0]) == 7
        assert LoadL1Op.src1(load_l1_ops[0]) == 3  # R3 = param base
        expected_weight_slot = ParamTableLayout.slot_index(
            ParamTableLayout.WEIGHT_OFFSET_BASE, 2)
        assert LoadL1Op.imm(load_l1_ops[0]) == expected_weight_slot
        # R12 = step
        assert LoadL1Op.dst(load_l1_ops[1]) == 12
        expected_step_slot = ParamTableLayout.slot_index(
            ParamTableLayout.STEP_UNITS_BASE, 2)
        assert LoadL1Op.imm(load_l1_ops[1]) == expected_step_slot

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
        # loop_start imm = count
        ls = next(op for op in result.body.operations if LoopStartOp.isa(op))
        assert LoopStartOp.imm(ls) == 3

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
        """TileLoopOp + body + TileLoopEndOp → loop_start + body_lowered + loop_end"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TileLoopOp.build(dim="k", count=2, tile_size=511, remainder=385)
                BarrierHighOp.build(0)
                TileLoopEndOp.build(dim="k")
        result = op_lowering_pass(mod)
        names = _names(result)
        assert names[0] == LoopStartOp.OPERATION_NAME
        assert names[1] == BarrierOp.OPERATION_NAME
        assert names[2] == LoopEndOp.OPERATION_NAME


# ============================================================
# DMA ops lowering
# ============================================================

class TestDmaLowering:
    """DMA ops → PlluLow DMA 指令（新寄存器方案）"""

    def test_dma_load_weight_uses_r7_r4(self):
        """DmaLoadWeightOp → dma_req R7, R4 (无 load_imm)"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                DmaLoadWeightOp.build(src_offset=0, dst_addr=0x2000,
                                      size=16352, base_sel=0)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert DmaReqOp.OPERATION_NAME in names
        # 新方案: 无 load_imm (R7/R4 由外部设定)
        assert LoadImmOp.OPERATION_NAME not in names
        # 验证 dma_req 使用 R7 和 R4
        ops = _ops_list(result)
        dma = next(o for o in ops if DmaReqOp.isa(o))
        assert DmaReqOp.src1(dma) == 7  # R7
        assert DmaReqOp.src2(dma) == 8  # R8 = 权重 L1 地址 (合并 R4/R8)  # R4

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

    def test_activation_silu(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                ActivationOp.build("silu")
        result = op_lowering_pass(mod)
        names = _names(result)
        assert SetLutOp.OPERATION_NAME in names
        assert LutExecOp.OPERATION_NAME in names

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
        # 验证 imm 编码: sum=0 | (8<<3)=64
        ops = _ops_list(result)
        r = next(o for o in ops if ReduceOpOp.isa(o))
        assert ReduceOpOp.imm(r) == 0 | (8 << 3)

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
        """SoftmaxOp → 7 条指令 (reduce + lut + reduce + lut + mul)"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                SoftmaxOp.build()
        result = op_lowering_pass(mod)
        names = _names(result)
        # 2 × reduce_op + 2 × set_lut + 2 × lut_exec + 1 × vec_op
        assert names.count(ReduceOpOp.OPERATION_NAME) == 2
        assert names.count(SetLutOp.OPERATION_NAME) == 2
        assert names.count(LutExecOp.OPERATION_NAME) == 2
        assert names.count(VecOpOp.OPERATION_NAME) == 1

    def test_rms_norm(self):
        """RmsNormOp → 11 条指令 (残差+x²+reduce+store+lut+scale+gamma_dma+gamma_mul)"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                RmsNormOp.build(hidden_dim=896, eps=1e-5, num_pllus=64)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert names.count(VecOpOp.OPERATION_NAME) == 4     # residual copy + x² + scale + gamma mul
        assert names.count(ReduceOpOp.OPERATION_NAME) == 1   # sum
        assert names.count(StoreL1Op.OPERATION_NAME) == 1    # scalar → L1
        assert names.count(SetLutOp.OPERATION_NAME) == 1     # rsqrt LUT
        assert names.count(LutExecOp.OPERATION_NAME) == 1    # rsqrt exec
        assert names.count(LoadL1Op.OPERATION_NAME) == 1     # gamma DRAM offset
        assert names.count(DmaReqOp.OPERATION_NAME) == 1     # gamma DMA
        assert names.count(DmaWaitOp.OPERATION_NAME) == 1    # DMA wait

    def test_layer_norm(self):
        """LayerNormOp → 5 条指令"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                LayerNormOp.build(hidden_dim=896, eps=1e-5, num_pllus=64,
                                  l2_temp_base=0)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert names.count(ReduceOpOp.OPERATION_NAME) == 2   # mean + var
        assert names.count(VecOpOp.OPERATION_NAME) == 3       # sub + sq + scale

    def test_rope(self):
        """RopeOp → 6 条指令 (load_imm + 2×l2_load_v + 3×vec_op)"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                RopeOp.build(head_dim=64, rope_dim=64)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert names.count(LoadImmOp.OPERATION_NAME) == 1
        assert names.count(L2LoadVOp.OPERATION_NAME) == 2
        assert names.count(VecOpOp.OPERATION_NAME) == 3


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
        """src=R10 (L2 input base), dst=R9 (L1 activation)"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu.dialects.pllu_high import InputLoadOp
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                InputLoadOp.build(l2_offset=0, size=128)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)
        dma_ops = [o for o in ops if DmaReqOp.isa(o)]
        assert DmaReqOp.src1(dma_ops[0]) == 10  # src = R10 (L2)
        assert DmaReqOp.src2(dma_ops[0]) == 9   # dst = R9 (L1)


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
        """gamma DMA imm 编码: direction=0 (DRAM→L1), base_sel=0"""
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
        imm = DmaReqOp.imm(dma_ops[0])
        length_units = imm & 0x3FF
        base_sel = (imm >> 10) & 0x3
        direction = (imm >> 12) & 0x3
        # hidden_dim=1024, FP16=2B → 2048B / 16 = 128 units
        assert length_units == 128, f"length_units 期望 128, 得到 {length_units}"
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

    def test_gamma_mul_is_last_vec_op(self):
        """gamma MUL 应是最后一条 VecOp (op_code=2=MUL)"""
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
        # op_code=2=MUL, dst=R5, src1=R5, src2=R4
        assert VecOpOp.imm(last_vec) == 2, f"最后 VecOp 应为 MUL(2), 得到 {VecOpOp.imm(last_vec)}"
        assert VecOpOp.dst(last_vec) == 5, f"gamma MUL dst 应为 R5, 得到 {VecOpOp.dst(last_vec)}"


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

    def test_non_kv_read_unchanged(self):
        """kv_read=0 时行为不变 (direction=2, base_sel=0)"""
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
        assert base_sel == 0  # 普通 L2→L1 无 KV base


class TestDynamicGemmDmaDirection:
    """dynamic gemm 使用 dma_direction/dma_base_sel 属性"""

    def _make_symbolic_gemm_with_dma(self, dma_direction=0, dma_base_sel=0,
                                      symbolic_reg=2, k_size=64):
        """构建带 dma_direction/dma_base_sel 的 symbolic TiledGemmOp"""
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            ip = InsertionPoint(mod.body)
            gemm = _make_gemm_op(ip, k_size=k_size, is_first_k=1, is_last_k=1)
            gemm.attributes["symbolic_reg"] = _i32_attr(symbolic_reg)
            from mlir.ir import StringAttr
            gemm.attributes["symbolic_dim"] = StringAttr.get("k")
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
