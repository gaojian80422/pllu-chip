# pllu-chip 项目进度

## 当前状态

**新 Lowering Pipeline: 编译 + 仿真推理 E2E 通过 (tiny 模型)**

- 全量测试: sim(1359) + compiler(~693) = 2052 tests, 0 failed
- 新 lowering 推理: `compile_model.py --new-lowering` → `run_inference.py` 自动检测
- tiny 模型 40 条指令/层, DMA 自驱动权重加载, 88 cycles/token (2 层)

## 下一步

- **P1 数据流修复**: 新 lowering 的 elementwise/RMSNorm 未正确连接 MAC I/O (详见 devlog)
- **P1 MAC 数据格式**: 权重/激活需按 (k_count, 8, 8)/(k_count, 8) 格式准备
- 精度验证: 修复数据流后 vs HuggingFace 参考值
- 切换默认路径为新 pipeline
- P2 旧路径清理（删除旧 lowering.py）
- P2 DMA imm verifier 误报修复（unsigned 编码被检查为 signed）

## 待解决问题

- **P1 数据流断裂**: RMSNorm 输出在 L1[0] (R5=0), MAC 激活从 L1[0x1000] (R9=256) 读取 — 数据不连通
- **P1 R3 寄存器冲突**: R3=0x3F00 (参数表) 同时被 elementwise VEC_OP 用作 L1 源地址
- **P2 verifier 误报**: DMA imm 13313 是合法 unsigned 编码，verifier 按 signed 检查
- **P2 halt**: 由 program_assembler 直接插入 PlluLow，不经 PlluHigh lowering（现状正确）
- **P2 LOOP_START 语义**: 硬件规格与仿真器不一致

## 已完成

- **新 lowering 推理驱动适配**: compile_model.py + run_inference.py 支持 `--new-lowering`
- **K 维硬件循环** (5 commits)
- **Lowering Pipeline 5-pass 重构** (10 commits)
- metadata 修复 + 权重分片 + E2E demo + torch-mlir + 全部历史工作
