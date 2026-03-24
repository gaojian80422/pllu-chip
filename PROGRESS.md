# pllu-chip 项目进度

## 当前状态

**Qwen 0.5B E2E 推理: Chunk 4 完成 (KV cache 地址生成 + RISC-V 层循环)**

- 全量测试: 2123 tests (761 compiler + 1362 sim), 0 failed
- Chunk 2-3 设计: `docs/superpowers/specs/2026-03-24-chunk2-3-attention-matching-e2e-design.md`

## 下一步

**Qwen E2E 验证**

- 编译 Qwen 0.5B → 仿真执行 → 精度验证 (cos_sim > 0.99)
- max_seq_len 自动截断到 512（fit L2 6MB KV cache）
- 后续: `SET_DMA_BASE` ISA 指令恢复 PLLU 全自治层循环

## 待解决问题

- P3 RoPE 地址计算超 14-bit: 需 RISC-V 预设寄存器或双指令组合

## 已完成

- **Chunk 1: 符号维度 + 动态循环** — GemmOp m/k_symbolic, SoftmaxOp length_symbolic, tile_expansion + op_lowering BRANCH_IF (6 tasks, 21 新测试)
- **Chunk 4: KV cache 地址生成** — DMA L2 base_sel, L2Layout kv_cache_layout, ParamTableLayout KV slots, KV store/load lowering, RISC-V 层循环驱动, R10/R11 per-token 设置, max_seq_len 自动截断
- **Chunk 2-3: attention 匹配 + RMSNorm gamma** — `_try_match_attention` (bmm+scale+softmax+bmm 三重验证), `_lower_rms_norm` gamma DMA+MUL, SwiGLU 验证通过, ParamTableLayout GAMMA_OFFSET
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
