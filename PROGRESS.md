# pllu-chip 项目进度

## 当前状态

**E2E 推理 demo 基本完成** — Tiny 模型全链路跑通（编译→仿真→输出 token），Qwen GQA 编译阻塞已解除

- 全量测试: sim(1359) + compiler(~530) + cocotb(348) ≈ 2237 tests, 0 failed
- Tiny 模型: 54 cycles/token, 23 条指令（19 per layer + loop/barrier/halt）
- Qwen2.5-0.5B: 单层编译通过（GQA 19 个 pattern 已修复），全模型编译待验证

## 下一步

- Qwen2.5-0.5B 全模型编译 + 推理（过夜任务）
- 仿真器精度验证: 仿真输出 vs numpy/HuggingFace 参考
- linalg 级优化（Phase 4）
- 40 个 skipped 测试需 RTL 环境; FPGA 验证待板子

## 待解决问题

- **P2**: 编译器不生成初始数据 DMA 指令，推理驱动需 Python 预加载 L1 数据
- **P2**: R9 寄存器复用冲突（LUT 地址 vs MAC 输入地址）
- **P3**: Qwen 推理性能预估（30-60 分钟/token）需实际验证

## 已完成

- E2E 推理 demo: compile_model.py + run_inference.py + tiny 模型全链路跑通
- program_assembler: 单层指令→多层 loop 微程序组装 + 层参数表生成
- GQA pattern 修复: 14 精度转换 + 3 预计算 + 2 negf → Qwen xfail→pass
- torch-mlir E2E: TorchMlirImporter + CLI + 合成/真实模型编译验证
- linalg_to_pllu_high: 48 tests, 支持全部 Qwen decoder layer pattern
- 编译器基础设施: compile_high_module_to_pllu + module_to_simple_high_ir
- numpy Transformer 参考实现 + 自测
- 环境: Python 3.11 + torch-mlir + transformers
- 重构/验证/RTL: 全部历史工作
