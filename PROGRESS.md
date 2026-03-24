# pllu-chip 项目进度

## 当前状态

**Qwen 0.5B E2E 推理: Task 1-2 完成，attention 路径重新设计完成，待写实现计划**

- 全量测试: 2070 tests, 0 failed
- 通用 attention 设计: `docs/superpowers/specs/2026-03-24-generic-attention-compilation-design.md`
- 旧设计/计划（Task 3-5 部分作废，attention 专用 Op 已删除）

## 下一步

**基于通用设计写新实现计划，覆盖:**

1. GemmOp m_symbolic/k_symbolic + SoftmaxOp length_symbolic
2. tile_expansion 动态循环（BRANCH_IF）
3. torch-mlir SDPA 处理 + frontend 展开
4. FFN 完整化（RMSNorm gamma + SwiGLU）
5. Tokenizer + CLI + Qwen E2E

## 待解决问题

- P3 RoPE 地址计算超 14-bit: 需 RISC-V 预设寄存器或双指令组合

## 已完成

- **Task 1: 分布式 matmul** — L2Layout, InputLoadOp, DMA(L2→L1), L2 输入广播 (7 commits)
- **Task 2: Per-PLLU M-tiling** — num_pllus 驱动 n/num_pllus, M-tile DMA store + L2 readback
- **Qwen E2E 设计 + 计划**
- **精度验证通过**: cos_sim > 0.99 (8 PLLUs × 5 tokens, 2 层)
- **M-tile 权重偏移 + verifier 修复**
- **P0 MAC 权重格式 + 残差连接 + RMSNorm 修复**
- **数据流修复 + 推理驱动适配 + K 维硬件循环 + 5-pass 重构**
- metadata 修复 + 权重分片 + E2E demo + torch-mlir + 全部历史工作
