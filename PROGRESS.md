# pllu-chip 项目进度

## 当前状态

**新 Lowering Pipeline: 编译 + 推理 E2E 可执行，精度待修复**

- 全量测试: sim(1359) + compiler(~693) = 2052 tests, 0 failed
- 新 lowering: `compile_model.py --new-lowering` → `run_inference.py` 自动检测
- tiny 模型 40 条/层, Qwen 238 条/层 (< 256 IRAM), 88 cycles/token
- 推理执行到 HALT，但输出全零（数据流问题，见下）

## 下一步

- **P0 MAC 权重数据格式**: MAC 8×8 期望权重按 (k_count, 8, 8) 布局，当前 DMA 加载的是 flat FP16。需要在权重序列化时重排，或在仿真器 DMA 后重排
- **P0 残差连接**: elementwise add 的 R6(src2) 需要指向残差数据。当前 R6 未正确初始化/更新。需要在推理驱动或 lowering 中管理残差寄存器
- 上述两项修复后: 精度验证 (vs HuggingFace 参考)
- 切换默认路径 + P2 旧路径清理

## 待解决问题

- **P0 权重格式**: MAC 读 L1 时按 (k, 8, 8) 解释数据，DMA 加载的是 flat。仿真器 `sim/mac.py` 的 compute() 方法需要确认实际数据读取方式
- **P0 残差**: R6 在 elementwise add 中作 src2，需要在 RMSNorm/attention/FFN 之间正确保存和恢复残差值。可能需要 L1 地址管理或额外的 VEC move 指令
- **P2 verifier 误报**: DMA imm unsigned 编码被 signed 检查
- **P2 LOOP_START 语义**: 硬件规格与仿真器不一致

## 已修复（本次会话）

- ~~P1 数据流断裂~~: R9 改为 output_addr，MAC 激活从 output_buf 读
- ~~P1 R3 寄存器冲突~~: elementwise 改用 R5/R6 (不再用 R3)

## 已完成

- **数据流修复**: MAC 激活地址 + elementwise 寄存器冲突 (1 commit)
- **推理驱动适配**: compile_model.py `--new-lowering` + run_inference.py 自动检测 (1 commit)
- **K 维硬件循环**: prologue/hw_loop/epilogue + 参数表 + R3 RISC-V 预设 (6 commits)
- **Lowering Pipeline 5-pass 重构**: 完整 pipeline + func.FuncOp 修复 (10 commits)
- metadata 修复 + 权重分片 + E2E demo + torch-mlir + 全部历史工作

## 关键文件

- `compiler/python/pllu_compiler/passes/op_lowering.py` — 寄存器约定和指令生成（核心修改点）
- `scripts/compile_model.py` — `--new-lowering` 开关
- `scripts/run_inference.py` — 推理驱动（自动检测新/旧路径）
- `sim/mac.py` — MAC 仿真器（需确认数据读取格式）
- `devlog/findings/new-lowering-inference-findings.md` — 详细发现
