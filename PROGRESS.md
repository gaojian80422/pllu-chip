# pllu-chip 项目进度

## 当前状态

**MLIR Pass 重构 Step 0-1 完成** — ABI 验证通过 + PlluLow/PlluHigh Python Dialect bindings (42+20 ops wrapper, 34 tests)

编译器 Phase 1-4 完成(398 tests, 文本IR处理)。重构进行中: 迁移到官方 MLIR Python API。

## 下一步

- **重构 Step 2-3**: ISA 编码器重构(Module→encode) + Pipeline shim 模式(Module流转+旧Pass包装)
- **重构 Step 4-7**: 逐个 Pass 迁移到 MLIR API (lowering→peephole→scheduling→regalloc→verify→fusion→prefill_decode)
- **重构 Step 8**: 清理旧代码(删除 pllu_mlir_ext + 文本处理函数)
- 真实模型覆盖(Llama/Qwen/Phi) + 多PLLU分配 — 与重构并行
- 40 个 skipped 测试需 RTL 环境; FPGA 验证待板子

## 待解决问题

- venv312 环境中需 `unset PYTHONPATH` 避免系统 Python 3.10 site-packages 干扰

## 已完成

- 重构Step 0-1: ABI验证(5项全通过) + PlluLow 42 ops + PlluHigh 20 ops Python wrapper类(build/isa/属性getter), 34 tests, conftest.py PYTHONPATH修复
- 重构设计: 注册式Dialect + Python函数式Pass(Module→Module) + 8步shim迁移, spec review通过
- MLIR Python bindings环境: Python 3.12 venv + mlir-python-bindings 22.0 (mlir-wheels), 官方API验证通过
- 编译器Phase 4: RegisterAlloc+InstructionScheduling+管线集成9步Pass, 398 tests
- 编译器Phase 3: Peephole(6规则)+StaticVerify(7+5)+OperatorFusion(4规则)+PrefillDecode, 336 tests
- 编译器Phase 2: ONNX/PyTorch前端+lowering(20算子)+ISA编码器+compile_pipeline, 222 tests
- 编译器Phase 1: CompilerModel+PlluWriter+RoPE/LUT/权重+GGUF+CLI+双Dialect TableGen+pybind11, 119 tests
- 编译器设计: PlluHigh+PlluLow双Dialect, 15 Pass, 三路径, 2轮spec review
- 深度验证Phase 0.5-12全量: 504→1359 tests(+855), 详见devlog/findings/
- FPGA前+RTL全量: 47个SpinalHDL模块, 367 cocotb, 12 BMC, 覆盖率97%
- 仿真器+ISA: 42条指令, 10 Step, .pllu加载器, SoC三层分离
