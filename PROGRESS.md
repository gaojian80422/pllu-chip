# pllu-chip 项目进度

## 当前状态

**Qwen 0.5B E2E 推理: Chunk 2-3 完成 (attention 匹配 + RMSNorm gamma + KV cache init)**

- 全量测试: 2102 tests (743 compiler + 1359 sim), 0 failed
- Chunk 2-3 设计: `docs/superpowers/specs/2026-03-24-chunk2-3-attention-matching-e2e-design.md`
- Chunk 2-3 计划: `docs/superpowers/plans/2026-03-24-chunk2-3-impl.md`

## 下一步

**Chunk 4: Attention KV cache 地址生成 + Qwen E2E 验证**

- attention pattern matcher 当前生成 `InputLoadOp(l2_offset=0)` / `DmaStoreResultOp(dst_offset=0)` 占位地址
- 需要在编译时根据 model_config + L2Layout 生成正确的 KV cache L2 地址
- 然后: Qwen 编译 + 仿真 + 精度验证 (cos_sim > 0.99)

## 待解决问题

- P3 RoPE 地址计算超 14-bit: 需 RISC-V 预设寄存器或双指令组合

## 已完成

- **Chunk 1: 符号维度 + 动态循环** — GemmOp m/k_symbolic, SoftmaxOp length_symbolic, tile_expansion + op_lowering BRANCH_IF (6 tasks, 21 新测试)
- **Chunk 2 完成: attention 图模式匹配 + RMSNorm gamma** — `_try_match_attention` (bmm+scale+softmax+bmm 三重验证), `_lower_rms_norm` gamma DMA+MUL, SwiGLU 验证通过, ParamTableLayout GAMMA_OFFSET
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
