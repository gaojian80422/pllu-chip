"""Pass 4: DmaInsertion — 在 tiled_gemm 前插入 DMA ops，安排双缓冲流水

输入: 带 l1.* 地址的 PlluHigh Module
输出: 插入 DMA/swap_buffer ops 后的 PlluHigh Module

流水模型:
  冷启动: dma_load → dma_wait → mac[0]
  流水:   dma_prefetch[i+1] + mac[i] → dma_wait → swap → mac[i+1]
"""
from mlir.ir import Module, InsertionPoint, IntegerAttr, Location

from pllu.dialects.pllu_high import (
    TiledGemmOp, SwapBufferHighOp,
    DmaLoadWeightOp, DmaPrefetchHighOp, DmaWaitHighOp,
)
from pllu_compiler.core.l1_layout import L1Layout, _WEIGHT_BYTES_PER_K
from pllu_compiler.core.data_transfer import DramToL1Transfer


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
    """遍历 module，在连续 TiledGemmOp 序列前插入 DMA 流水

    分组逻辑:
    - 连续的 TiledGemmOp 形成一组（一个"投影"的 K 块序列）
    - 每组起始于 is_first_k=1，结束于 is_last_k=1
    - 每组独立生成冷启动 + 流水
    """
    if layout is None:
        layout = L1Layout()

    transfer = DramToL1Transfer()

    # 收集连续的 TiledGemmOp 分组（同一投影的 K 块序列）
    ops = list(_walk_ops(module))
    groups: list[list] = []
    current_group: list = []

    for op in ops:
        if TiledGemmOp.isa(op):
            current_group.append(op)
            if TiledGemmOp.is_last_k(op) == 1:
                groups.append(current_group)
                current_group = []
        else:
            if current_group:
                groups.append(current_group)
                current_group = []
    # 收尾：处理未以 is_last_k=1 结束的分组（容错）
    if current_group:
        groups.append(current_group)

    # 为每组插入 DMA 流水（在 module context 内构造新 op）
    with module.context, Location.unknown():
        for group in groups:
            if not group:
                continue

            first_op = group[0]
            weight_addr = layout.weight_start
            base_sel = 0  # WEIGHT base selector

            if len(group) == 1:
                # 单块: 同步 DMA — dma_load_weight → dma_wait → tiled_gemm
                precision = TiledGemmOp.precision(first_op)
                k_size = TiledGemmOp.k_size(first_op)
                wbpk = _WEIGHT_BYTES_PER_K[precision]
                size = k_size * wbpk
                k_offset = TiledGemmOp.k_offset(first_op)
                src_offset = k_offset * wbpk
                ip = InsertionPoint(first_op)
                transfer.emit_load(ip, src_offset, weight_addr, size, base_sel)
                transfer.emit_wait(ip)
            else:
                # 多块: 冷启动 + 双缓冲流水
                precision = TiledGemmOp.precision(first_op)
                wbpk = _WEIGHT_BYTES_PER_K[precision]

                # 冷启动: 同步加载第一块
                k_size_0 = TiledGemmOp.k_size(first_op)
                src_0 = TiledGemmOp.k_offset(first_op) * wbpk
                ip = InsertionPoint(first_op)
                transfer.emit_load(ip, src_0, weight_addr, k_size_0 * wbpk, base_sel)
                transfer.emit_wait(ip)

                # 流水: 为 i=0..n-2，在 mac[i] 之前发起 prefetch[i+1]
                #        在 mac[i+1] 之前插入 dma_wait + swap_buffer
                for i in range(1, len(group)):
                    cur_op = group[i - 1]  # mac[i-1]（预取发起点之后）
                    next_op = group[i]      # mac[i]（等待+swap 插入点）

                    k_size_next = TiledGemmOp.k_size(next_op)
                    src_next = TiledGemmOp.k_offset(next_op) * wbpk

                    # 在当前块 MAC 开始前发起下一块的异步预取
                    ip_cur = InsertionPoint(cur_op)
                    transfer.emit_prefetch(ip_cur, src_next, weight_addr,
                                           k_size_next * wbpk, base_sel)

                    # 在下一块 MAC 开始前等待预取完成并交换缓冲区
                    ip_next = InsertionPoint(next_op)
                    transfer.emit_wait(ip_next)
                    with ip_next:
                        SwapBufferHighOp.build()

    return module
