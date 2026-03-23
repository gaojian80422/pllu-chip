# pllu-chip 项目进度

## 当前状态

**权重 per-PLLU 分片完成** — 每个 PLLU 加载各自的权重行切片 (tensor parallel)

- 全量测试: sim(1359) + compiler(~519) + cocotb(348) ≈ 2226 tests, 0 failed
- Tiny 模型: 54 cycles/token, 8 PLLUs 各获取 local_dim=8 权重切片
- Qwen2.5-0.5B: 2018 cycles/token, 64 PLLUs 各获取 local_dim=14 权重切片

## 下一步

- 仿真器精度验证: 仿真输出 vs numpy/HuggingFace 参考
- linalg 级优化（Phase 4）
- 40 个 skipped 测试需 RTL 环境; FPGA 验证待板子

## 待解决问题

- **P2**: 编译器不生成初始数据 DMA 指令，推理驱动需 Python 预加载 L1 数据
- **P2**: R9 寄存器复用冲突 — 已用预加载 LUT 表绕过, 编译器需生成不同地址 slot
- **P2**: MAC k_count=896 需 114KB 权重超出 L1 32KB, 需 DMA 流式加载
- **P3**: Qwen 推理性能实测 ~5s/token (MAC 已优化批量矩阵乘)

## 已完成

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
