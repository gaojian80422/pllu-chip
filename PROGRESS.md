# pllu-chip 项目进度

## 当前状态

**MLIR编译器 Phase 1 Chunk 2.1 完成** — PlluLow Dialect 42 ops TableGen + CMake + pllu-opt

编译器: GGUF快速路径 + 共享后端(.pllu生成/RoPE/LUT/权重打包/deploy) + CLI + PlluLow Dialect

## 下一步

- 编译器 Phase 1 Chunk 2.2: PlluHigh Dialect TableGen
- 编译器 Phase 1 Chunk 2.3: pybind11 Python bindings
- 编译器 Phase 1 Chunk 2.4: lit测试 + 手写IR→sim验证
- 编译器 Phase 2: ONNX/PyTorch前端 + 核心lowering Passes
- 40 个 skipped 测试需 RTL(cocotb)/Vivado/SymbiYosys 环境
- FPGA 验证准备(待板子到手)

## 待解决问题

无。(Verilator lint 11模块FAIL已waiver — SpinalHDL单文件lint限制，全芯片综合无影响)

## 已完成

- MLIR编译器Phase 1 Chunk 2.1: PlluLow Dialect 42ops TableGen + CMake(LLVM19) + pllu-opt工具，IR解析往返验证通过
- MLIR编译器Phase 1 Chunk 1: 基础框架53tests, CompilerModel+PlluWriter+RoPE+LUT+权重打包+GGUF骨架+CLI
- 深度验证Phase 0.5-12全量完成: 504→1359 tests(+855), 5处spec修正+2处RTL修复+18项行为确认, 详见devlog/findings/deep-verification-findings.md
- MLIR编译器设计: PlluHigh+PlluLow双Dialect, 15 Pass, 三路径, 2轮spec review
- FPGA前测试覆盖增强+RTL全量: 47个SpinalHDL模块, 367 cocotb, 12 BMC, 覆盖率97%
- 仿真器+ISA: 42条指令, 10 Step功能验证, .pllu加载器, SoC三层分离
