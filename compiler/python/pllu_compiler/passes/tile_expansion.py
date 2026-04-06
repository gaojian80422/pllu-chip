"""Pass 2: TileExpansion — 将带 tile attrs 的 PlluHigh ops 展开为循环结构

输入: 带 tile.* attributes 的 PlluHigh Module (来自 TileAnalysis)
输出: 展开后的 PlluHigh Module (含 tile_loop + tiled_gemm + store_tile_result)

K 维策略（不再全展开）:
  - K_tiles=1: 单 TiledGemmOp (is_first_k=1, is_last_k=1)
  - K_tiles=2: prologue + epilogue（两个 TiledGemmOp，无硬件循环）
  - K_tiles≥3: prologue + TileLoopOp(dim="k", count=K_tiles-2)
               + 循环体 TiledGemmOp + TileLoopEndOp + epilogue
"""
from mlir.ir import Module, InsertionPoint, IntegerAttr, IntegerType, StringAttr, Location


def _i32_attr(val):
    return IntegerAttr.get(IntegerType.get_signless(32), int(val))


def _str_attr(val):
    return StringAttr.get(str(val))

from pllu.dialects.pllu_high import (
    GemmOp, TileLoopOp, TileLoopEndOp, TiledGemmOp, StoreTileResultOp,
)
from pllu_compiler.core.l1_layout import MAC_WIDTH


def _get_tile_attr(op, name: str, default: int = 0) -> int:
    key = f"tile.{name}"
    if key in op.attributes:
        return IntegerAttr(op.attributes[key]).value
    return default


def _walk_ops(module):
    """遍历 module 中的 ops，处理 func.FuncOp 包装"""
    for op in module.body.operations:
        op_kind = str(op.operation.name) if hasattr(op, 'operation') else str(op.name)
        if op_kind == "func.func" and len(op.regions) > 0:
            yield from op.regions[0].blocks[0].operations
        else:
            yield op


def _expand_gemm(op, ip: InsertionPoint, proj_counter: list):
    """展开 GemmOp 为 prologue + hw_loop + epilogue 结构

    proj_counter: [int] 单元素列表，跟踪投影编号（跨 GemmOp 递增）

    K 维策略:
      K_tiles=1: 单 TiledGemmOp (is_first_k=1, is_last_k=1)
      K_tiles=2: prologue(first_k=1) + epilogue(last_k=1)，无循环
      K_tiles≥3: prologue + TileLoopOp(count=K_tiles-2) + 循环体 + TileLoopEndOp + epilogue
    M 维策略: TileLoopOp/TileLoopEndOp 包裹（不变）
    """
    k_tile = _get_tile_attr(op, "k_tile")
    k_tiles = _get_tile_attr(op, "k_tiles")
    k_remainder = _get_tile_attr(op, "k_remainder")
    m_tile = _get_tile_attr(op, "m_tile")
    m_tiles = _get_tile_attr(op, "m_tiles")
    m_remainder = _get_tile_attr(op, "m_remainder")
    precision = GemmOp.precision(op)
    k_symbolic = _get_tile_attr(op, "k_symbolic")
    m_symbolic = _get_tile_attr(op, "m_symbolic")
    dma_direction = _get_tile_attr(op, "dma_direction")
    dma_base_sel = _get_tile_attr(op, "dma_base_sel")
    activation_source = _get_tile_attr(op, "activation_source")
    attn_value_head_local = _get_tile_attr(op, "attn_value_head_local")
    attn_qk_head_local = _get_tile_attr(op, "attn_qk_head_local")
    output_elems = _get_tile_attr(op, "output_elems")
    # 只有真正读取 packed projection weights 的 GemmOp 才消耗 proj_idx。
    # attention `qk` / `score@V` 这类 cache/L2 驱动的 dynamic gemm
    # 使用 `dma_direction>0`，不应挤占 q/k/v/o/gate/up/down 的参数表槽位。
    consumes_proj_slot = dma_direction <= 0
    proj_idx = proj_counter[0] if consumes_proj_slot else 0
    if consumes_proj_slot:
        proj_counter[0] += 1

    # --- 符号维度: 不展开为 prologue/loop/epilogue ---
    # 生成单个 TiledGemmOp + symbolic_reg 标记，op_lowering 生成动态循环
    if k_symbolic > 0:
        with ip:
            gemm = TiledGemmOp.build(
                m_offset=0, k_offset=0,
                m_size=m_remainder if m_tiles == 1 else m_tile,
                k_size=k_tile,
                precision=precision,
                is_first_k=1, is_last_k=1,
                proj_idx=proj_idx,
                activation_source=activation_source,
            )
            gemm.attributes["symbolic_reg"] = _i32_attr(k_symbolic)
            gemm.attributes["symbolic_dim"] = _str_attr("k")
            # 传递 DMA 方向属性 (用于 KV cache 动态循环)
            if dma_direction > 0:
                gemm.attributes["dma_direction"] = _i32_attr(dma_direction)
                gemm.attributes["dma_base_sel"] = _i32_attr(dma_base_sel)
            if attn_value_head_local > 0:
                gemm.attributes["attn_value_head_local"] = _i32_attr(attn_value_head_local)
                gemm.attributes["output_elems"] = _i32_attr(output_elems)
        return

    if m_symbolic > 0:
        with ip:
            k_size = k_remainder if k_tiles == 1 else k_tile
            gemm = TiledGemmOp.build(
                m_offset=0, k_offset=0,
                m_size=m_remainder if m_tiles == 1 else m_tile,
                k_size=k_size,
                precision=precision,
                is_first_k=1, is_last_k=1,
                proj_idx=proj_idx,
                activation_source=activation_source,
            )
            gemm.attributes["symbolic_reg"] = _i32_attr(m_symbolic)
            gemm.attributes["symbolic_dim"] = _str_attr("m")
            # 传递 DMA 方向属性
            if dma_direction > 0:
                gemm.attributes["dma_direction"] = _i32_attr(dma_direction)
                gemm.attributes["dma_base_sel"] = _i32_attr(dma_base_sel)
            if attn_qk_head_local > 0:
                gemm.attributes["attn_qk_head_local"] = _i32_attr(attn_qk_head_local)
        return

    # --- 静态维度: 正常展开 (现有逻辑不变) ---

    # M 外层循环（硬件循环，体内用寄存器运算 m_offset）
    if m_tiles > 1:
        with ip:
            TileLoopOp.build(dim="m", count=m_tiles, tile_size=m_tile, remainder=m_remainder)

    # m_size 模板值：M 循环内用 m_tile，单块用 m_remainder
    m_size_tpl = m_remainder if m_tiles == 1 else m_tile

    def _attach_static_dma_attrs(gemm_op):
        if dma_direction > 0:
            gemm_op.attributes["dma_direction"] = _i32_attr(dma_direction)
        if dma_base_sel > 0:
            gemm_op.attributes["dma_base_sel"] = _i32_attr(dma_base_sel)

    if k_tiles == 1:
        # 单块：prologue == epilogue，is_first_k=1 且 is_last_k=1
        with ip:
            gemm = TiledGemmOp.build(
                m_offset=0, k_offset=0,
                m_size=m_size_tpl, k_size=k_remainder,
                precision=precision,
                is_first_k=1, is_last_k=1,
                proj_idx=proj_idx,
                activation_source=activation_source,
            )
            _attach_static_dma_attrs(gemm)

    elif k_tiles == 2:
        # 两块：prologue + epilogue，无硬件循环
        with ip:
            gemm = TiledGemmOp.build(
                m_offset=0, k_offset=0,
                m_size=m_size_tpl, k_size=k_tile,
                precision=precision,
                is_first_k=1, is_last_k=0,
                proj_idx=proj_idx,
                activation_source=activation_source,
            )
            _attach_static_dma_attrs(gemm)
            gemm = TiledGemmOp.build(
                m_offset=0, k_offset=k_tile,
                m_size=m_size_tpl, k_size=k_remainder,
                precision=precision,
                is_first_k=0, is_last_k=1,
                proj_idx=proj_idx,
                activation_source=activation_source,
            )
            _attach_static_dma_attrs(gemm)

    else:
        # K_tiles≥3：prologue + loop(K_tiles-2) + epilogue
        with ip:
            # Prologue
            gemm = TiledGemmOp.build(
                m_offset=0, k_offset=0,
                m_size=m_size_tpl, k_size=k_tile,
                precision=precision,
                is_first_k=1, is_last_k=0,
                proj_idx=proj_idx,
                activation_source=activation_source,
            )
            _attach_static_dma_attrs(gemm)
            # K 硬件循环（体内 k_offset=0，由寄存器运算处理实际偏移）
            TileLoopOp.build(dim="k", count=k_tiles - 2, tile_size=k_tile, remainder=k_remainder)
            gemm = TiledGemmOp.build(
                m_offset=0, k_offset=0,
                m_size=m_size_tpl, k_size=k_tile,
                precision=precision,
                is_first_k=0, is_last_k=0,
                proj_idx=proj_idx,
                activation_source=activation_source,
            )
            _attach_static_dma_attrs(gemm)
            TileLoopEndOp.build(dim="k")
            # Epilogue
            gemm = TiledGemmOp.build(
                m_offset=0, k_offset=0,
                m_size=m_size_tpl, k_size=k_remainder,
                precision=precision,
                is_first_k=0, is_last_k=1,
                proj_idx=proj_idx,
                activation_source=activation_source,
            )
            _attach_static_dma_attrs(gemm)

    # M 块写回 + M 循环结束
    if m_tiles > 1:
        # readback 总元素数 = m_tiles * m_tile (每个 StoreTileResult 总是写满 m_tile 个,
        # 最后一块不足的零填充，readback 必须与 R15 推进的总量一致)
        readback_elems = m_tiles * m_tile
        with ip:
            StoreTileResultOp.build(m_offset=0, size=m_tile)
            # 附加 proj_idx 供 op_lowering 的 M-tile stride 加载
            end_op = TileLoopEndOp.build(dim="m")
            end_op.attributes["proj_idx"] = _i32_attr(proj_idx)
            end_op.attributes["readback_elems"] = _i32_attr(readback_elems)


def tile_expansion_pass(module: Module) -> Module:
    """遍历 module，展开带 tile attrs 的 GemmOp 为 prologue/loop/epilogue 结构"""
    # 收集需要展开的 ops（不能在遍历中修改）
    ops_to_expand = []
    for op in _walk_ops(module):
        if GemmOp.isa(op) and "tile.k_tiles" in op.attributes:
            ops_to_expand.append(op)

    # 单计数器跨 GemmOp 递增 proj_idx
    proj_counter = [0]

    # 逐个展开（在 module 的 context 内构造新 op）
    with module.context, Location.unknown():
        for op in ops_to_expand:
            ip = InsertionPoint(op)
            _expand_gemm(op, ip, proj_counter)
            op.erase()

    return module
