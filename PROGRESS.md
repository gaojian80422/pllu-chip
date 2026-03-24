# pllu-chip 项目进度

## 当前状态

**Lowering Pipeline 5-pass 框架完成，真实模型编译暴露两个 P0 问题**

- 全量测试: sim(1359) + compiler(~652) ≈ 2011 tests, 0 failed
- 新 lowering pipeline 可编译 Qwen2.5-0.5B，但产出 816 条/层（IRAM 上限 256）
- 旧路径 77 条/层（无分块/DMA，不正确但不溢出）

## 下一步

- **P0 K维硬件循环**: K 维全展开导致 816 条指令溢出 IRAM。需改为硬件循环（prologue + loop body + epilogue）
- **P0 立即数溢出**: DMA 地址偏移 >8191 超出 load_imm 14-bit 范围。需用寄存器运算（LOAD_IMM + ADD_R）
- 上述两个修复后: 精度验证（新 lowering 输出 vs HuggingFace 参考）
- P2 旧路径清理

## 待解决问题

- **P0 IRAM 溢出**: 新 lowering 产出 816 条/层，10 个 GemmOp × K 全展开 × M 分块 + DMA = 大量指令。需 K 维硬件循环
- **P0 立即数范围**: load_imm 14-bit signed [-8192, 8191]，DMA src_offset 超范围。需寄存器运算序列
- **P2 halt 未映射**: OpLowering 缺少 pllu_high.halt → pllu_low.halt
- **P2 LOOP_START 语义**: 硬件规格与仿真器不一致

## 已完成

- **Lowering Pipeline 5-pass 重构** (10 commits):
  - L1Layout 地址空间模型 + K/M 分块计算
  - PlluHigh dialect 新增 8 个 tiling/DMA ops（28 total）
  - TileAnalysis → TileExpansion → L1Allocation → DmaInsertion → OpLowering
  - Pipeline 组装 + compile_pipeline 集成（use_new_lowering 开关）
  - func.FuncOp 检测修复（op.operation.name）
  - 真实模型编译验证（Qwen2.5-0.5B 可编译，发现 IRAM/imm 溢出）
- metadata 字段名修复 (hidden_size → hidden_dim)
- 权重 per-PLLU 分片 + Qwen 仿真器执行 + E2E 推理 demo
- torch-mlir E2E + linalg_to_pllu_high + 编译器基础设施
- 重构/验证/RTL: 全部历史工作
