# pllu-chip 项目进度

## 当前状态

**新 Lowering Pipeline 可编译 Qwen2.5-0.5B，238 条指令/层 (< 256 IRAM)**

- 全量测试: sim(1359) + compiler(~693) ≈ 2052 tests, 0 failed
- 新 lowering: K 硬件循环 + 参数表投影基地址 + DMA 双缓冲流水
- 通过 `use_new_lowering=True` 启用（默认仍为旧路径）

## 下一步

- 精度验证: 新 lowering 产出 → 仿真器执行 → vs HuggingFace 参考
- 切换默认路径为新 pipeline
- P2 旧路径清理（删除旧 lowering.py）
- P2 DMA imm verifier 误报修复（unsigned 编码被检查为 signed）

## 待解决问题

- **P1 精度验证**: 新 lowering 编译可通过，但尚未验证仿真器输出精度
- **P2 verifier 误报**: DMA imm 13313 是合法 unsigned 编码，verifier 按 signed 检查
- **P2 halt**: 由 program_assembler 直接插入 PlluLow，不经 PlluHigh lowering（现状正确）
- **P2 LOOP_START 语义**: 硬件规格与仿真器不一致

## 已完成

- **K 维硬件循环** (5 commits):
  - TiledGemmOp 添加 proj_idx + ParamTableLayout 参数表格式
  - TileExpansion: prologue + hw_loop(K_tiles-2) + epilogue 结构
  - DmaInsertion: 按 K 结构插入 DMA（状态机遍历）
  - OpLowering: load_l1 参数表读取 + add_r 循环内偏移递增
  - 优化: R3 由 RISC-V 预设 + R4/R8 合并 → 238 条/层
- **Lowering Pipeline 5-pass 重构** (10 commits):
  - L1Layout + PlluHigh 8 新 ops + 5 pass pipeline
  - func.FuncOp 检测修复
- metadata 修复 + 权重分片 + E2E demo + torch-mlir + 全部历史工作
