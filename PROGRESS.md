# pllu-chip 项目进度

## 当前状态

**ISA 扩展 + Overlay 实施完成，多 token 卡死修复，精度差异待查**

- 4 条新 ISA 指令: LOAD_L1_R, STORE_L1_R, LOAD_IMM16, OVERLAY_LOAD 全链路
- LOAD_IMM16 lowering + L2 reduce 循环化 + Overlay 机制
- **单层指令数: 2249 → 1556 条（减少 31%）**
- 全量 2252 测试通过
- **修复: 多 token 卡死** — token 间 Sequencer halted/pc 状态未重置
- **修复: L2 reduce 寄存器冲突** — R4/R5/R6 是 RMSNorm 工作寄存器，改用 R8/R9/R10
- 多 token 推理正常运行（不再卡死）
- **待查: 精度差异** — prefill next=1484（期望 3837），L2 reduce 循环化改变了 reduce 累积顺序

## 待解决问题

- **P1 精度差异**: L2 reduce 循环化后 prefill 输出 token 不匹配（1484 vs 3837）
- RTL Config.scala iramDepth 同步 1024→4096
- hardware_spec.md Sequencer iram_wr_addr 位宽 10→12
- P2 V4 barrier reachability warning
- RTL 4 条新指令同步（Task 9）

## 已完成

- **ISA 扩展 4 条新指令**: 全链路（编解码+仿真+编译器+测试）
- **LOAD_IMM16 lowering**: 4→1 条指令
- **L2 reduce 循环化**: LOOP + STORE_L1_R，~700→~56 条
- **Overlay 机制**: 仿真器+编译器+推理框架
- **多 token 卡死修复**: token 间 Sequencer 重置 + 寄存器冲突修复
- 历史修复详见 git log
