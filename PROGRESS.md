# pllu-chip 项目进度

## 当前状态

**ISA 扩展 + Overlay 实施完成，E2E 推理验证中**

- 4 条新 ISA 指令已实现: LOAD_L1_R, STORE_L1_R, LOAD_IMM16, OVERLAY_LOAD
- 编解码+仿真器执行+编译器方言+ISA encoder 全链路打通
- LOAD_IMM16 lowering: 4→1 条指令（_emit_load_u16_fixed 简化）
- L2 reduce 循环化: LOOP + STORE_L1_R，~700→~56 条
- Overlay 机制: Sequencer overlay_table + PLLU L2 回调 + run_inference 段表配置
- overlay_split_pass: 按 HALT 边界 + 容量阈值切分
- **单层指令数: 2249 → 1556 条（减少 31%）**
- 全量 2252 测试通过
- E2E 推理验证进行中（"你好" → 期望 [3837, 35946]）

## 待解决问题

- RTL Config.scala iramDepth 需同步 1024→4096
- hardware_spec.md Sequencer iram_wr_addr 位宽 10→12
- P2 V4 barrier reachability warning
- RTL 4 条新指令同步（Task 9，可后续单独做）

## 已完成

- **ISA 扩展 4 条新指令**: LOAD_L1_R/STORE_L1_R/LOAD_IMM16/OVERLAY_LOAD 全链路
- **LOAD_IMM16 lowering**: 替代 SHL+OR，branch offset 同步更新
- **L2 reduce 循环化**: 间接寻址 + LOOP 替代展开
- **Overlay 机制**: 仿真器+编译器+推理框架集成
- **IRAM 4K 扩容**: 仿真器+编译器+测试+hardware_spec 同步更新
- **IRAM CALL 地址掩码修复**: 扩容到 2^n 对齐
- **层间 RAS 重置**: run_inference.py 层间重置补充 ras.clear()
- **P0 修复: inst_scheduling BRANCH 偏移**: NOP 插入后自动重算偏移
- **P0 修复: subroutine_extraction InsertionPoint bug**: 重新启用子程序提取
- **IRAM 1024 扩容**: 硬件 IRAM 256→1024 + CALL/RET 子程序指令
- **子程序提取框架**: subroutine_extraction_pass + call_resolution_pass
- **E2E 精度验证**: 详见 git log
