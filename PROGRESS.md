# pllu-chip 项目进度

## 当前状态

**权重 per-PLLU 分片完成** — 每个 PLLU 加载各自的权重行切片 (tensor parallel)

- 全量测试: sim(1359) + compiler(~519) + cocotb(348) ≈ 2226 tests, 0 failed
- Tiny 模型: 54 cycles/token, 8 PLLUs 各获取 local_dim=8 权重切片
- Qwen2.5-0.5B: 2018 cycles/token, 64 PLLUs 各获取 local_dim=14 权重切片

## 下一步

- **P0 阻塞**: 编译器 lowering pass 需要真实硬件级代码生成（见下方待解决问题）
- 修复后: 仿真器精度验证 (仿真输出 vs numpy/HuggingFace 参考)
- 40 个 skipped 测试需 RTL 环境; FPGA 验证待板子

## 待解决问题（lowering 代码生成）

当前 Qwen 全链路跑通但输出无意义，根因是 lowering pass 的代码生成不匹配真实硬件约束:

- **P1 K维分块**: MAC k_count=896 需 112KB 权重，L1 只有 32KB。lowering 需生成 K 维分块循环（每次加载 K_tile 块权重到 L1，累加多次 MAC_START）
- **P1 M维分块**: MAC 8×8 每次输出 8 元素，但 local_dim=14。需要 ceil(14/8)=2 次 MAC 调用
- **P1 L1 slot 分配**: 当前所有投影共用 L1 地址 0（R8=0）。7 个投影需要不同 slot，或分时复用+DMA 流水
- **P2 寄存器复用**: R9 同时用于 LUT 地址和 MAC 输入地址，导致冲突。已用预加载 LUT 绕过
- **P2 DMA 指令生成**: lowering 不生成权重 DMA（DRAM→L1），当前由 Python 预加载绕过

核心文件: `compiler/python/pllu_compiler/passes/lowering.py`（最复杂的 pass，878 行测试）
硬件约束参考: `docs/hardware_spec.md` §4.1(MAC)、§4.5(L1 SRAM)、§5(DMA)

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
