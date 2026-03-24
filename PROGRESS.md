# pllu-chip 项目进度

## 当前状态

**新 Lowering Pipeline: 数据流修复完成，E2E 推理产出非零 token**

- 全量测试: sim(1359) + compiler(~693) = 2052 tests, 0 failed
- 新 lowering: `compile_model.py --new-lowering` → `run_inference.py` 自动检测
- tiny 模型 32 条/层 (37 含循环/HALT), 82 cycles/token
- 推理产出非零 token (随机权重, 无语义)

## 下一步

- **精度验证**: vs HuggingFace 参考, 余弦相似度目标 > 0.99
- **P2 M 维 DMA 偏移**: FFN 投影 local_out > 8 时, MAC 仅读取 M tile 0 的权重 (M tile 1+ 需要 R8 偏移)
- **P2 _ELEM_OP_CODE 修复已在 op_lowering, 但旧 lowering 路径未同步**
- 切换默认路径 + P2 旧路径清理

## 待解决问题

- **P2 M-tile 权重偏移**: FFN local_out=16 需 2 个 M tile, 当前 MAC R8 不随 M 循环偏移
- **P2 verifier 误报**: DMA imm unsigned 编码被 signed 检查
- **P2 LOOP_START 语义**: 硬件规格与仿真器不一致

## 已完成

- **P0 MAC 权重格式 + 残差连接 + RMSNorm 修复** (本次会话)
- **数据流修复**: MAC 激活地址 + elementwise 寄存器冲突
- **推理驱动适配**: compile_model.py `--new-lowering` + run_inference.py 自动检测
- **K 维硬件循环**: prologue/hw_loop/epilogue + 参数表 + R3 RISC-V 预设
- **Lowering Pipeline 5-pass 重构**: 完整 pipeline + func.FuncOp 修复
- metadata 修复 + 权重分片 + E2E demo + torch-mlir + 全部历史工作

## 关键文件

- `compiler/python/pllu_compiler/passes/op_lowering.py` — 寄存器约定和指令生成
- `compiler/python/pllu_compiler/core/l1_layout.py` — L1 布局 + MAC 常量
- `scripts/compile_model.py` — `--new-lowering` 开关
- `scripts/run_inference.py` — 推理驱动 + 权重 MAC 格式打包
- `devlog/findings/dataflow-fix-findings.md` — 本次修复详细发现
