# pllu-chip 项目进度

## 当前状态

**PUSH/POP 栈指令 + L2 reduce 循环化恢复 + Overlay 集成验证完成，E2E 推理验证中**

- 6 条新 ISA 指令: LOAD_L1_R, STORE_L1_R, LOAD_IMM16, OVERLAY_LOAD, PUSH, POP 全链路
- PUSH/POP 用于 L2 reduce 循环化中保存/恢复 R8/R9
- **单层指令数: 1564 条**（循环化 + PUSH/POP 开销）
- 全量 2261 测试通过
- Overlay + PUSH/POP 跨段集成测试通过
- **E2E 推理验证完成** — Qwen2.5-0.5B "你好" prefill+decode 正常（不卡死），精度差异仍存在（next=220，非 3837）

## 待解决问题

- **P1 精度差异**: L2 reduce 循环化后 prefill 输出 token 不匹配（220 vs 3837），循环化改变归约顺序
- RTL Config.scala iramDepth 同步 1024→4096
- hardware_spec.md Sequencer iram_wr_addr 位宽 10→12
- P2 V4 barrier reachability warning
- RTL 6 条新指令同步

## 已完成

- **PUSH/POP 栈指令**: ISA + Sequencer + 编译器方言 + encoder 全链路
- **L2 reduce 循环化恢复**: PUSH/POP 保存 R8/R9，循环化 64 PLLU 归约
- **Overlay + PUSH/POP 集成测试**: 跨 overlay 段栈数据保持正确
- **ISA 扩展 4 条新指令**: 全链路（编解码+仿真+编译器+测试）
- **LOAD_IMM16 lowering**: 4→1 条指令
- **Overlay 机制**: 仿真器+编译器+推理框架
- **多 token 卡死修复**: token 间 Sequencer 重置 + 寄存器冲突修复
- 历史修复详见 git log
