# pllu-chip 项目进度

## 当前状态

**Lowering Pipeline 5-pass 重构完成** — 新路径生成真实硬件级代码（K/M分块 + L1分配 + DMA流水）

- 全量测试: sim(1359) + compiler(~651) + cocotb(348) ≈ 2358 tests
- 编译器: 651 passed, 1 pre-existing fail (Qwen KeyError), 40 skipped
- 仿真器: 1359 passed, 40 skipped
- 新 lowering pipeline: 通过 `use_new_lowering=True` 开关启用

## 下一步

- 切换默认 lowering 路径为新 pipeline（`use_new_lowering=True`）
- 仿真器精度验证: 新 lowering 输出 vs numpy/HuggingFace 参考
- AttentionOp/FfnOp 在 TileExpansion 中分解为多个 GemmOp 子问题
- 删除旧文本级 lowering.py（迁移阶段 4）
- 40 个 skipped 测试需 RTL 环境; FPGA 验证待板子

## 待解决问题

- **P1 复合 op 分解**: AttentionOp/FfnOp 需在 TileExpansion 中先分解为 GemmOp 再分块
- **P2 LOOP_START 语义**: 硬件规格 §3.2 与仿真器行为不一致，需同步修正
- **P2 IRAM 预算**: 大模型 K 维全展开可能超 256 条指令，需评估是否引入 K 维硬件循环

## 已完成

- **Lowering Pipeline 5-pass 重构** (8 commits):
  - L1Layout 地址空间模型 + K/M 分块计算
  - PlluHigh dialect 新增 8 个 tiling/DMA ops（28 total）
  - TileAnalysis: K/M 维分块参数计算
  - TileExpansion: K 全展开 + M 硬件循环
  - L1Allocation: L1 地址分配（分时复用）
  - DmaInsertion: 双缓冲 DMA 流水 + DataTransfer 抽象
  - OpLowering: 19 种 PlluHigh→PlluLow 映射（含 softmax/rms_norm/rope）
  - Pipeline 组装 + compile_pipeline 集成
- 权重 per-PLLU 分片: 推理驱动按输出维度行切片, embedding/bias 同步分片
- Qwen 仿真器执行: LUT 预加载 + L1 OOB 安全处理 + MAC 批量优化
- E2E 推理 demo: compile_model.py + run_inference.py + tiny 模型全链路跑通
- program_assembler: 单层指令→多层 loop 微程序组装 + 层参数表生成
- GQA pattern 修复: 14 精度转换 + 3 预计算 + 2 negf → Qwen xfail→pass
- torch-mlir E2E: TorchMlirImporter + CLI + 合成/真实模型编译验证
- linalg_to_pllu_high: 48 tests, 支持全部 Qwen decoder layer pattern
- 编译器基础设施: compile_high_module_to_pllu + module_to_simple_high_ir
- numpy Transformer 参考实现 + 自测
- 环境: Python 3.11 + torch-mlir + transformers
- 重构/验证/RTL: 全部历史工作
