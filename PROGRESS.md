# pllu-chip 项目进度

## 当前状态

**MLIR编译器 Phase 2A+2B 完成** — 完整编译管线: PlluHigh→lowering→PlluLow→ISA编码→.pllu→sim, 194 tests

编译器: GGUF快速路径 + 双Dialect MLIR + lowering pass(20种算子) + ISA编码器 + 编译管线 + 共享后端 + CLI

## 下一步

- 编译器 Phase 2C: ONNX/PyTorch前端安装+集成 (onnx-mlir/torch-mlir)
- 40 个 skipped 测试需 RTL(cocotb)/Vivado/SymbiYosys 环境
- FPGA 验证准备(待板子到手)

## 待解决问题

无。(Verilator lint 11模块FAIL已waiver — SpinalHDL单文件lint限制，全芯片综合无影响)

## 已完成

- MLIR编译器Phase 2A+2B: lowering pass(20种PlluHigh→PlluLow算子映射) + ISA编码器(正则解析→encode) + compile_pipeline(PlluHigh→.pllu端到端), 194 tests
- MLIR编译器Phase 1 Chunk 2.4: lit shell测试(PlluLow/PlluHigh 往返) + pytest 15tests(IR→bindings→ISA→.pllu→sim端到端)，119 compiler tests通过
- MLIR编译器Phase 1 Chunk 2.1-2.3: PlluLow 42ops + PlluHigh 20ops TableGen + pybind11 bindings(PlluModule解析/属性提取)
- MLIR编译器Phase 1 Chunk 1: 基础框架53tests, CompilerModel+PlluWriter+RoPE+LUT+权重打包+GGUF骨架+CLI
- 深度验证Phase 0.5-12全量完成: 504→1359 tests(+855), 5处spec修正+2处RTL修复+18项行为确认, 详见devlog/findings/deep-verification-findings.md
- MLIR编译器设计: PlluHigh+PlluLow双Dialect, 15 Pass, 三路径, 2轮spec review
- FPGA前测试覆盖增强+RTL全量: 47个SpinalHDL模块, 367 cocotb, 12 BMC, 覆盖率97%
- 仿真器+ISA: 42条指令, 10 Step功能验证, .pllu加载器, SoC三层分离
