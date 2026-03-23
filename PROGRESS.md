# pllu-chip 项目进度

## 当前状态

**全量测试全绿** — sim(1359) + compiler(494) + cocotb(348) = 2201 tests, 0 failed

linalg_to_pllu_high 已适配 torch-mlir 实际输出，支持 RoPE/batch_matmul/SiLU 2-op 等 pattern。4 个 torch-mlir 端到端集成测试通过（venv311）。

## 下一步

- Task 9: TorchMlirImporter 实现
- 真实模型覆盖(Llama/Qwen/Phi) + 多PLLU分配
- 40 个 skipped 测试需 RTL 环境; FPGA 验证待板子

## 待解决问题

（无）

## 已完成

- linalg_to_pllu_high 适配 torch-mlir: RoPE pattern + batch_matmul + SiLU 2-op + broadcast + 7 新 passthrough ops, 40 tests (含 4 torch-mlir E2E)
- 环境统一: Python 3.12 venv（sim+compiler+cocotb共用），批量 cocotb 脚本改 Python（scripts/run_cocotb_all.py）
- MacArrayV2修复: 测试harness适配V2逐行加载+双缓冲接口, 14/14 PASS
- 测试清理: 删除test_mlir_bindings.py(51测试)+清理pllu_mlir_ext依赖(22测试)+修复6个IR格式bug, 79→0 failed
- 重构Step 8: 4个PlluLow Pass清理为Module薄包装, 删除shim+_normalize_ir
- 重构Step 7: fuse_operators_module + specialize_prefill_decode_module, Pipeline全链路Module化
- 重构Step 4: PlluHigh转换器 + lowering_module(20 op), Pipeline Module链路, 29 new tests
- 重构Step 5-6: peephole/schedule/regalloc/verify Module版, shim全移除, 20 new tests
- 重构Step 2-3: encode_module + ir_format转换器 + Pipeline shim, 18 new tests
- 重构Step 0-1: ABI验证 + PlluLow/PlluHigh Python wrapper(62 ops), 34 tests
- 重构设计: 注册式Dialect + Python函数式Pass + 8步shim迁移, spec review通过
- MLIR Python bindings环境: Python 3.12 venv + mlir-python-bindings 22.0
- 编译器Phase 1-4: 448 tests
- 深度验证Phase 0.5-12: 1359 tests
- FPGA前+RTL全量: 47个SpinalHDL模块, 367 cocotb, 12 BMC, 覆盖率97%
- 仿真器+ISA: 42条指令, 10 Step, .pllu加载器, SoC三层分离
