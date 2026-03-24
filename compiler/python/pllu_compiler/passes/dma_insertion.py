"""Pass 4: DmaInsertion — 按 K 结构（prologue/loop/epilogue）插入 DMA ops

输入: 带 TiledGemmOp、TileLoopOp/TileLoopEndOp 的 PlluHigh Module
输出: 插入 DMA/swap_buffer ops 后的 PlluHigh Module

K 结构 DMA 策略:
  prologue (is_first_k=1):
    前插 DmaLoadWeightOp + DmaWaitHighOp

  loop body (TileLoopOp(dim="k") 体内, is_first_k=0, is_last_k=0):
    前插 DmaPrefetchHighOp
    后插 DmaWaitHighOp + SwapBufferHighOp

  epilogue (is_last_k=1, K_tiles>=2):
    前插 DmaPrefetchHighOp + DmaWaitHighOp + SwapBufferHighOp

  单块 (is_first_k=1 且 is_last_k=1, K_tiles=1):
    前插 DmaLoadWeightOp + DmaWaitHighOp（同 prologue）
"""
from mlir.ir import Module, InsertionPoint, IntegerAttr, Location

from pllu.dialects.pllu_high import (
    TiledGemmOp, TileLoopOp, TileLoopEndOp, SwapBufferHighOp,
    DmaLoadWeightOp, DmaPrefetchHighOp, DmaWaitHighOp,
    InputLoadOp,
)
from pllu_compiler.core.l1_layout import L1Layout, _WEIGHT_BYTES_PER_K


def _get_l1_attr(op, name: str) -> int:
    """读取 op 的 l1.* 属性，不存在时返回 0"""
    key = f"l1.{name}"
    if key in op.attributes:
        return IntegerAttr(op.attributes[key]).value
    return 0


def _walk_ops(module: Module):
    """遍历 module 中的 ops，处理 func.FuncOp 包装"""
    for op in module.body.operations:
        op_kind = str(op.operation.name) if hasattr(op, 'operation') else str(op.name)
        if op_kind == "func.func" and len(op.regions) > 0:
            yield from op.regions[0].blocks[0].operations
        else:
            yield op


def dma_insertion_pass(module: Module, layout: L1Layout | None = None) -> Module:
    """遍历 module，按 K 结构（prologue/loop/epilogue）插入 DMA ops

    状态机:
    - in_k_loop: 当前位于 TileLoopOp(dim="k") 和 TileLoopEndOp(dim="k") 之间

    规则:
    - is_first_k=1 且 is_last_k=1 (K_tiles=1): 前插 dma_load + dma_wait
    - is_first_k=1 且 is_last_k=0 (prologue):   前插 dma_load + dma_wait
    - in_k_loop (loop body):                     前插 dma_prefetch，后插 dma_wait + swap
    - is_last_k=1 且 不是 in_k_loop (epilogue):  前插 dma_prefetch + dma_wait + swap
    """
    if layout is None:
        layout = L1Layout()

    weight_addr = layout.weight_start
    base_sel = 0  # WEIGHT base selector

    # 收集 ops 为列表，以便查找 next_op
    ops = list(_walk_ops(module))

    # 遍历插入 DMA ops（在 module context 内构造新 op）
    with module.context, Location.unknown():
        in_k_loop = False

        for i, op in enumerate(ops):
            # 跟踪 K 循环状态
            if TileLoopOp.isa(op) and TileLoopOp.dim(op) == "k":
                in_k_loop = True
                continue
            if TileLoopEndOp.isa(op) and TileLoopEndOp.dim(op) == "k":
                in_k_loop = False
                continue

            if not TiledGemmOp.isa(op):
                continue

            is_first_k = TiledGemmOp.is_first_k(op)
            is_last_k = TiledGemmOp.is_last_k(op)
            k_size = TiledGemmOp.k_size(op)
            precision = TiledGemmOp.precision(op)
            wbpk = _WEIGHT_BYTES_PER_K[precision]
            size = k_size * wbpk
            # src_offset = proj_idx（OpLowering 通过参数表转换为实际地址）
            src_offset = TiledGemmOp.proj_idx(op)

            # 输入加载大小: k_size * 2 bytes (FP16 激活)
            input_load_size = k_size * 2

            if in_k_loop:
                # loop body: 前插 input_load + prefetch，后插 wait + swap
                ip_before = InsertionPoint(op)
                with ip_before:
                    InputLoadOp.build(l2_offset=0, size=input_load_size)
                    DmaPrefetchHighOp.build(
                        src_offset=src_offset, dst_addr=weight_addr,
                        size=size, base_sel=base_sel,
                    )

                # 找 next_op 以便插入在 gemm 之后
                # 找 ops 列表中 op 之后的第一个非 TileLoopOp/TileLoopEndOp op
                next_real_op = None
                for j in range(i + 1, len(ops)):
                    candidate = ops[j]
                    # 跳过循环标记，找到真正的下一个 op
                    next_real_op = candidate
                    break

                if next_real_op is not None:
                    ip_after = InsertionPoint(next_real_op)
                    with ip_after:
                        DmaWaitHighOp.build()
                        SwapBufferHighOp.build()
                else:
                    # gemm 是最后一个 op，插到 module body 末尾之前
                    # 使用 block 中实际的下一个兄弟 op
                    op_result = op
                    block = op_result.parent
                    # 找到 block 中 op 之后的操作（包括 TileLoopEndOp）
                    block_ops = list(block.operations)
                    op_pos = block_ops.index(op_result)
                    if op_pos + 1 < len(block_ops):
                        ip_after = InsertionPoint(block_ops[op_pos + 1])
                    else:
                        ip_after = InsertionPoint.at_block_terminator(block)
                    with ip_after:
                        DmaWaitHighOp.build()
                        SwapBufferHighOp.build()

            elif is_first_k == 1:
                # prologue（含单块 K_tiles=1 时 is_last_k 也为 1）:
                # 前插 input_load + dma_load + dma_wait
                ip_before = InsertionPoint(op)
                with ip_before:
                    InputLoadOp.build(l2_offset=0, size=input_load_size)
                    DmaLoadWeightOp.build(
                        src_offset=src_offset, dst_addr=weight_addr,
                        size=size, base_sel=base_sel,
                    )
                    DmaWaitHighOp.build()

            elif is_last_k == 1:
                # epilogue (K_tiles>=2, 非 loop body):
                # 前插 input_load + dma_prefetch + dma_wait + swap
                ip_before = InsertionPoint(op)
                with ip_before:
                    InputLoadOp.build(l2_offset=0, size=input_load_size)
                    DmaPrefetchHighOp.build(
                        src_offset=src_offset, dst_addr=weight_addr,
                        size=size, base_sel=base_sel,
                    )
                    DmaWaitHighOp.build()
                    SwapBufferHighOp.build()

    return module
