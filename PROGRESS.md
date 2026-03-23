# pllu-chip 项目进度

## 当前状态

**MLIR Pass 重构 Step 0-8 完成** — Pipeline 全链路 Module 化，旧文本代码清理完成

编译器 Phase 1-4 完成。重构完成: 7个Pass文本函数→Module薄包装, 删除2260行文本解析代码。

## 下一步
- 真实模型覆盖(Llama/Qwen/Phi) + 多PLLU分配
- prefill_decode 薄包装输出格式修复（24 tests, str(module) vs simple format）
- 40 个 skipped 测试需 RTL 环境; FPGA 验证待板子

## 待解决问题

- venv312 环境中需 `unset PYTHONPATH` 避免系统 Python 3.10 site-packages 干扰

## 已完成

- 重构Step 8: 旧Pass文本函数→Module薄包装(7个), 删除2260行文本解析/规则代码, ir_format增加inline多op支持
- 重构Step 7: fuse_operators_module(passthrough) + specialize_prefill_decode_module, Pipeline全链路Module化
- 重构Step 4: PlluHigh simple→Module转换器 + lowering_module(20 op映射), Pipeline使用Module链路, 29 new tests
- 重构Step 5-6: peephole_module(6规则+固定点) + schedule_instructions_module(5条冒险规则) + allocate_registers_module + verify_module, Pipeline shim全部移除, 20 new tests
- 重构Step 2-3: encode_module(Module直接编码) + ir_format(simple↔Module转换器) + Pipeline shim(lowering后Module流转), 18 new tests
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
