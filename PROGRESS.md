# pllu-chip 项目进度

## 当前状态

**Qwen 0.5B E2E: 全链路跑通，精度待调试**

- 全量测试: 2123 tests (761 compiler + 1362 sim), 0 failed
- E2E 状态: 编译 77 条指令/层 → 仿真 1848 cycles/层 → tokenize/decode 正常 → **输出重复 token（数值溢出）**
- 设计文档: `docs/superpowers/specs/2026-03-24-chunk2-3-attention-matching-e2e-design.md`

## 下一步

**P0: Qwen E2E 精度调试**

- FP16 overflow 在 MAC multiply 和 reduce 中，导致 NaN 传播
- 需要逐层追踪：embedding → RMSNorm → Q/K/V proj → attention → FFN
- 排查方向：(1) 权重格式/分片 (2) RMSNorm gamma 加载 (3) DMA 地址实际值 (4) 新 lowering 的 init 序列寄存器
- 调试方法：单 PLLU 单层执行，打印每步中间值 vs numpy 参考
- 详见 `devlog/findings/qwen-e2e-overflow-findings.md`

**P2: 后续优化**

- `SET_DMA_BASE` ISA 指令恢复 PLLU 全自治层循环
- Prefill 优化（当前逐 token 顺序处理）

## 待解决问题

- P0 Qwen E2E 数值溢出: FP16 overflow in MAC/reduce/LUT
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
