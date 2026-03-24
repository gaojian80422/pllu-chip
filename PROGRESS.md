# pllu-chip 项目进度

## 当前状态

**Qwen 0.5B E2E 推理: 设计+计划完成，准备执行**

- 全量测试: 2052 tests, 0 failed
- tiny 模型精度验证通过: cos_sim > 0.99 (全 PLLU × 多 token)
- 设计文档: `docs/superpowers/specs/2026-03-24-qwen-e2e-inference-design.md`
- 实现计划: `docs/superpowers/plans/2026-03-24-qwen-e2e-inference.md`

## 下一步

**执行 Qwen E2E 推理计划 (5 Tasks):**

1. **Task 1: 分布式 matmul** — L2Layout + InputLoadOp + DMA(L2→L1) + 推理驱动 L2 广播
2. **Task 2: Per-PLLU M-tiling** — MAC 循环 + L2 输出汇聚 + readback
3. **Task 3: Attention** — 3 新 Op (KvCacheStore/AttentionScore/AttentionApply) + KV cache + 动态循环
4. **Task 4: FFN 完整化** — RMSNorm gamma + SwiGLU (up_proj)
5. **Task 5: Tokenizer + CLI + Qwen E2E** — HuggingFace tokenizer + 实时文本输出

## 待解决问题

- P3 RoPE 地址计算超 14-bit: 需 RISC-V 预设寄存器或双指令组合

## 已完成

- **Qwen E2E 设计 + 计划** (本次会话)
- **精度验证通过**: cos_sim > 0.99 (8 PLLUs × 5 tokens, 2 层)
- **M-tile 权重偏移 + verifier 修复**
- **P0 MAC 权重格式 + 残差连接 + RMSNorm 修复**
- **数据流修复 + 推理驱动适配 + K 维硬件循环 + 5-pass 重构**
- metadata 修复 + 权重分片 + E2E demo + torch-mlir + 全部历史工作
