# pllu-chip 项目进度

## 当前状态

**新 Lowering Pipeline: 所有已知数据流问题修复，准备精度验证**

- 全量测试: sim(1359) + compiler(~693) = 2052 tests, 0 failed
- 新 lowering: `compile_model.py --new-lowering` → `run_inference.py` 自动检测
- tiny 模型 34 条/层 (39 含循环/HALT), 86 cycles/token
- 推理产出非零 token (随机权重, 无语义)

## 下一步

- **精度验证**: vs HuggingFace 参考, 余弦相似度目标 > 0.99
- 切换默认路径 + 旧路径清理

## 待解决问题

- **P3 LOOP_START 语义**: 验证结果与硬件规格一致 (do-while, imm=N→N次), 非 bug

## 已完成

- **M-tile 权重偏移 + verifier 修复** (本次会话)
- **P0 MAC 权重格式 + 残差连接 + RMSNorm 修复** (本次会话)
- **数据流修复**: MAC 激活地址 + elementwise 寄存器冲突
- **推理驱动适配**: compile_model.py `--new-lowering` + run_inference.py 自动检测
- **K 维硬件循环**: prologue/hw_loop/epilogue + 参数表 + R3 RISC-V 预设
- **Lowering Pipeline 5-pass 重构**: 完整 pipeline + func.FuncOp 修复
- metadata 修复 + 权重分片 + E2E demo + torch-mlir + 全部历史工作

## 关键文件

- `compiler/python/pllu_compiler/passes/op_lowering.py` — 寄存器约定和指令生成
- `compiler/python/pllu_compiler/core/l1_layout.py` — L1 布局 + MAC/参数表常量
- `scripts/compile_model.py` — `--new-lowering` + 参数表生成
- `scripts/run_inference.py` — 推理驱动 + 权重 MAC 格式打包
- `devlog/findings/dataflow-fix-findings.md` — 数据流修复详细发现
