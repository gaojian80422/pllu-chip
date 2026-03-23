# pllu-chip 项目进度

## 当前状态

**MLIR Python bindings 环境就绪** — 官方 mlir-python-bindings 安装成功 (Python 3.12 + mlir-wheels)

编译器 Phase 1-4 完成(398 tests)，但 Pass 基于文本 IR 处理。待重构为官方 MLIR Python API。

## 下一步

- **编译器重构**: 现有 Pass 从文本处理迁移到官方 MLIR Python API (ir.Module/Operation/Attribute)
- 真实模型覆盖(Llama/Qwen/Phi) + 多PLLU分配(DistributionPass+MemoryPlanningPass)
- 40 个 skipped 测试需 RTL(cocotb)/Vivado/SymbiYosys 环境
- FPGA 验证准备(待板子到手)

## 待解决问题

无。

## 已完成

- MLIR Python bindings环境: Python 3.12 venv + mlir-python-bindings 22.0 (mlir-wheels预编译wheel), 官方IR/Pass/Dialect API验证通过

- MLIR编译器Phase 4: RegisterAllocationPass(活跃性分析+峰值压力+5项约束检查) + InstructionSchedulingPass(延迟槽+VEC/LUT stall+LOOP_END冲突) + 管线集成全部9步Pass, 398 tests
- MLIR编译器Phase 3: PeepholePass(6规则冗余消除) + StaticVerify(7检查+5警告) + OperatorFusion(4融合规则) + PrefillDecode特化, 336 tests
- MLIR编译器Phase 2: ONNX/PyTorch前端 + lowering(20种算子) + ISA编码器 + compile_pipeline, 222 tests
- MLIR编译器Phase 1: CompilerModel + PlluWriter + RoPE/LUT/权重打包 + GGUF骨架 + CLI + PlluLow 42ops + PlluHigh 20ops TableGen + pybind11 bindings, 119 tests
- MLIR编译器设计: PlluHigh+PlluLow双Dialect, 15 Pass, 三路径, 2轮spec review
- 深度验证Phase 0.5-12全量完成: 504→1359 tests(+855), 详见devlog/findings/deep-verification-findings.md
- FPGA前测试覆盖增强+RTL全量: 47个SpinalHDL模块, 367 cocotb, 12 BMC, 覆盖率97%
- 仿真器+ISA: 42条指令, 10 Step功能验证, .pllu加载器, SoC三层分离
