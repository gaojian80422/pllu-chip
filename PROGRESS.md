# pllu-chip 项目进度

## 当前状态

**torch-mlir 路径 + E2E 验证完成** — sim(1359) + compiler(504) + cocotb(348) = 2211 tests, 0 failed

Python 3.11 统一环境。torch-mlir 直接路径可用（PyTorch → linalg → PlluHigh → .pllu）。Qwen2.5-0.5B 单层 torch-mlir export 成功，linalg_to_pllu_high 部分匹配（GQA attention pattern 待扩展）。

## 下一步

- GQA attention 的 reshape/transpose pattern 扩展（19 个未匹配 linalg.generic op）
- 完整 Qwen 单层编译通过后，仿真器执行 + 精度对比
- linalg 级优化（Phase 4）
- 40 个 skipped 测试需 RTL 环境; FPGA 验证待板子

## 待解决问题

- **P1**: Qwen decoder layer 的 GQA attention 产生的 reshape/transpose linalg.generic pattern 未覆盖（test_real_model_e2e.py 中 xfail）

## 已完成

- torch-mlir E2E: TorchMlirImporter + CLI .pt 路由更新 + 合成模型编译验证 + Qwen config/weights 提取
- Qwen2.5-0.5B: config 提取正确(896/14/2/64/4864), 24层权重提取正确, 单层 torch-mlir trace 成功(59MB IR)
- linalg_to_pllu_high: matmul/batch_matmul/elementwise/silu/rms_norm/softmax/rope 全 pattern, 40 tests
- compile_high_module_to_pllu: Module 入口, 共享 _run_high_pipeline
- module_to_simple_high_ir: PlluHigh Module → 简单格式文本
- numpy Transformer 参考实现: transformer_layer_ref + 10 自测
- 环境切换: Python 3.11 venv + torch-mlir + transformers, 零 regression
- 环境统一: Python 3.12→3.11, cocotb 脚本改 Python
- MacArrayV2修复: 测试harness适配V2逐行加载+双缓冲接口, 14/14 PASS
- 重构Step 0-8: MLIR Pass 全链路 Module 化
- 编译器Phase 1-4: 504 tests
- 深度验证Phase 0.5-12: 1359 tests
- FPGA前+RTL全量: 47个SpinalHDL模块, 367 cocotb, 12 BMC, 覆盖率97%
- 仿真器+ISA: 42条指令, 10 Step, .pllu加载器, SoC三层分离
