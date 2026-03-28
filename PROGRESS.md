# pllu-chip 项目进度

## 当前状态

**PUSH/POP + L2 reduce 循环化 + peephole imm16 修复 — E2E 精度恢复正确**

- 6 条新 ISA 指令全链路: LOAD_L1_R, STORE_L1_R, LOAD_IMM16, OVERLAY_LOAD, PUSH, POP
- **修复 P0 bug**: peephole pass 丢失 LOAD_IMM16 的 imm16 属性，导致所有阈值/常量归零
- **E2E 验证通过**: Qwen2.5-0.5B "你好" → prefill next=3837 (正确)，多 token 不卡死
- 单层指令数 1564 条，全量 2261 测试通过

## 待解决问题

- **P2 FP16 精度差异**: MAC FP32 累加器 + Reduce FP32 SUM 已实现，但 VEC ALU 和 LUT 仍为 FP16，多 token 推理与 HuggingFace (内部 FP32) 有 token-level 差异。单 token prefill 完全匹配。这是全链路 FP16 芯片的固有特性。
- RTL Config.scala iramDepth 同步 1024→4096
- hardware_spec.md Sequencer iram_wr_addr 位宽 10→12
- P2 V4 barrier reachability warning
- RTL 6 条新指令同步

## 已完成

- **peephole imm16 修复**: _extract_op_list 遗漏 imm16 字段导致精度全损
- **PUSH/POP 栈指令**: ISA + Sequencer + 编译器方言 + encoder 全链路
- **L2 reduce 循环化恢复**: PUSH/POP 保存 R8/R9，循环化 64 PLLU 归约
- **Overlay + PUSH/POP 集成测试**: 跨 overlay 段栈数据保持正确
- **ISA 扩展 4+2 条新指令**: 全链路（编解码+仿真+编译器+测试）
- **LOAD_IMM16 lowering**: 4→1 条指令
- **Overlay 机制**: 仿真器+编译器+推理框架
- **多 token 卡死修复**: token 间 Sequencer 重置 + 寄存器冲突修复
- 历史修复详见 git log
