# Lowering Pipeline 真实模型编译发现

## 日期: 2026-03-24

## 背景

新 5-pass lowering pipeline 完成后，首次用 `use_new_lowering=True` 编译 Qwen2.5-0.5B。

## 发现 1: PlluHigh IR 中没有 AttentionOp/FfnOp

**观察**: linalg_to_pllu_high 对 Qwen 层产生的全是独立 GemmOp（10 个），没有 AttentionOp 或 FfnOp。

**原因**: torch-mlir 将 attention/ffn 分解为独立的 matmul，linalg_to_pllu_high 逐个匹配为 GemmOp。

**影响**: P1（复合 op 分解）不需要做。新 pipeline 已经能处理所有 GemmOp。

**Qwen 单层 PlluHigh ops**:
```
gemm: 10, elementwise: 16, rms_norm: 2, softmax: 1, activation: 1, halt: 1
```

## 发现 2: K 维全展开导致 IRAM 溢出 (P0)

**观察**: 新 lowering 产出 816 条指令/层，旧路径 77 条。IRAM 上限 256 条。

**原因**: 10 个 GemmOp，每个 K 维全展开为 2 个 TiledGemmOp，每个 TiledGemmOp + DMA 需要 ~8 条指令。加上 M 维分块和非 gemm ops，总量爆炸。

**估算**:
- 10 gemm × 2 K tiles × 2 M tiles × ~8 instr = 320 (仅 MAC+DMA)
- + elementwise(16) + rms_norm(10) + softmax(7) + activation(2) + DMA wait/swap(~50) = ~400+

**必须解决**: K 维改为硬件循环。循环体只出现一次，LOOP_START/LOOP_END 包裹。

## 发现 3: 立即数超出 14-bit 范围 (P0)

**观察**: `load_imm R3, 9144` 等 DMA 地址偏移超出 [-8192, 8191]。

**原因**: DMA src_offset = k_offset × weight_bytes_per_k。当 k_offset 较大时（如第 2 个 K tile 的 offset = 511 × 32 / 16 = 1022，但实际是 byte offset / 16 后的值...）。实际上 src_offset 是原始字节偏移，直接作为 load_imm 立即数太大。

**解决方向**: 用寄存器运算。LOAD_IMM 加载基地址，ADD_R 累加偏移。或用 DMA 基址寄存器（RISC-V 通过 MMIO 配置）。

## 发现 4: func.FuncOp 检测 bug

**观察**: `str(op.name)` 对 func.FuncOp 返回函数名（如 `"transformer_decode"`），不是 `"func.func"`。

**修复**: 改用 `str(op.operation.name)` 检查。已提交。

**启示**: MLIR Python bindings 中 `op.name` vs `op.operation.name` 语义不同，前者是 symbol 名，后者是 op 类型名。所有 `_walk_ops()` 都需要用后者。

## 发现 5: halt op 未映射

**观察**: OpLowering 的 `_LOWERING_MAP` 缺少 `pllu_high.halt`。

**影响**: 小修，加一行映射即可。
