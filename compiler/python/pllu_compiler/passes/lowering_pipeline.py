"""Lowering Pipeline — 6 pass 组装

将 PlluHigh Module 经过完整 lowering 管线转换为 PlluLow Module:
  Pass 1: TileAnalysis           — 分析 op 维度，计算分块参数
  Pass 2: TileExpansion          — 展开 GemmOp 为循环结构
  Pass 3: L1Allocation           — 分配 L1 SRAM 地址
  Pass 4: DmaInsertion           — 插入 DMA ops，安排双缓冲流水
  Pass 5: OpLowering             — PlluHigh ops → PlluLow ops 1:1 映射
  Pass 5.5: SubroutineExtraction — 重复指令区域 → CALL/RET 子程序
"""
from mlir.ir import Module

from pllu_compiler.core.l1_layout import L1Layout
from pllu_compiler.passes.input_refresh_insertion import input_refresh_insertion_pass
from pllu_compiler.passes.tile_analysis import tile_analysis_pass
from pllu_compiler.passes.tile_expansion import tile_expansion_pass
from pllu_compiler.passes.l1_allocation import l1_allocation_pass
from pllu_compiler.passes.dma_insertion import dma_insertion_pass
from pllu_compiler.passes.op_lowering import op_lowering_pass
from pllu_compiler.passes.subroutine_extraction import subroutine_extraction_pass


def run_lowering_pipeline(module: Module, layout: L1Layout | None = None,
                          num_pllus: int = 0) -> Module:
    """6 pass lowering 管线: PlluHigh → PlluLow

    Args:
        module: 包含 PlluHigh ops 的 MLIR Module
        layout: L1 地址空间布局，默认使用标准 32KB 半区布局
        num_pllus: 当 > 0 时启用分布式 matmul M-tiling (n/num_pllus)

    Returns:
        转换后的 PlluLow Module（同一对象，原地修改）
    """
    if layout is None:
        layout = L1Layout()

    module = input_refresh_insertion_pass(module)
    module = tile_analysis_pass(module, layout, num_pllus=num_pllus)
    module = tile_expansion_pass(module)
    module = l1_allocation_pass(module, layout)
    module = dma_insertion_pass(module, layout)
    module = op_lowering_pass(module)
    # TODO: subroutine_extraction 的 CALL 地址解析有 bug (rmsnorm 子程序体不完整)
    # 需在下个会话修复后重新启用
    # module = subroutine_extraction_pass(module)
    return module
