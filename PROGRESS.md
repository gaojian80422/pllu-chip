# pllu-chip 项目进度

## 当前状态

**Qwen 0.5B E2E 推理: Chunk 1 完成 (符号维度 + 动态循环)，Chunk 2 进行中**

- 全量测试: 2091 tests, 0 failed
- 通用 attention 设计 v3: `docs/superpowers/specs/2026-03-24-generic-attention-compilation-design.md`
- 实现计划: `docs/superpowers/plans/2026-03-24-generic-attention-impl.md`

## 下一步

**Chunk 2 剩余: attention 图模式匹配**

- 在 `linalg_to_pllu_high.py` 新增 attention composite pattern：识别分解后的 `bmm→scale→softmax→bmm` 子图
- 匹配到 attention 后输出：GemmOp(m_symbolic) + SoftmaxOp(length_symbolic) + GemmOp(k_symbolic) + 数据搬运 Op
- 方案变更：从"组件化 trace + 拼装"改为"整层 trace + 图模式匹配重建 attention 语义"（标准 AI 编译器做法）

**Chunk 3: FFN 完整化 + Tokenizer + E2E**

- RMSNorm gamma、SwiGLU、tokenizer、KV cache L2 管理、Qwen E2E

## 待解决问题

- P3 RoPE 地址计算超 14-bit: 需 RISC-V 预设寄存器或双指令组合

## 已完成

- **Chunk 1: 符号维度 + 动态循环** — GemmOp m/k_symbolic, SoftmaxOp length_symbolic, tile_expansion + op_lowering BRANCH_IF (6 tasks, 21 新测试)
- **Chunk 2 部分: Qwen 投影 + SDPA 探测** — 7 投影配置, SDPA 无法保留确认
- **架构重构** — 删除 3 个 attention 专用 Op, CLAUDE.md 编译器架构约束升级
- **Task 1: 分布式 matmul** — L2Layout, InputLoadOp, DMA(L2→L1), L2 输入广播
- **Task 2: Per-PLLU M-tiling** — num_pllus 驱动 n/num_pllus, M-tile DMA store + L2 readback
- **Qwen E2E 设计 + 计划**
- **精度验证通过**: cos_sim > 0.99 (8 PLLUs × 5 tokens, 2 层)
- **M-tile 权重偏移 + verifier 修复**
- **P0 MAC 权重格式 + 残差连接 + RMSNorm 修复**
- **数据流修复 + 推理驱动适配 + K 维硬件循环 + 5-pass 重构**
- metadata 修复 + 权重分片 + E2E demo + torch-mlir + 全部历史工作
