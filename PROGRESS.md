# pllu-chip 项目进度

## 当前状态

**Qwen 0.5B E2E 首 token 正确（子程序提取暂禁用）**

- 输入 "Hello" → 输出 ","，与 HF 参考完全一致
- Prefill: 75252 cycles, Decode: 74340 cycles
- 单层程序 3037 条指令（含 12 条标记 NOP）
- 子程序提取框架已实现但有 bug，暂禁用

## 下一步

**P0: 修复 subroutine_extraction_pass 的 CALL 地址解析 bug**

诊断结果 (CALL/RET dump):
- rmsnorm 子程序体只有 217 条（应 ~850+），大量 RMSNorm 计算被跳过
- CALL 1901 → 不完整子程序，导致 cycles 3292（正确值 ~75000）
- 根因疑似 `_extract_one_subroutine` 的区域边界识别或 ops 列表索引漂移

**P0: 修复 inst_scheduling NOP 插入后 BRANCH 偏移失效**

- BRANCH_IF/BRANCH 的相对偏移在 lowering 时计算
- inst_scheduling 插入 NOP 后偏移值过时，导致跳转到错误位置
- 需要 inst_scheduling 在插入 NOP 时同步调整分支偏移
- 当前 sim 模式跳过 NOP 插入作为临时方案

**P1: ISA 扩展 — 间接寻址指令，彻底解决循环化问题**

## 待解决问题

- P0 subroutine_extraction CALL 地址 bug（暂禁用）
- P0 inst_scheduling BRANCH 偏移 bug（sim 跳过 NOP）
- P1 IRAM 超出 asic 1024 条上限（当前 3037 条）
- P2 V4 barrier reachability warning

## 已完成

- **IRAM 1024 扩容**: 硬件 IRAM 256→1024 + CALL/RET 子程序指令 (ISA/仿真/RTL/编译器)
- **PlluLow CallOp/RetOp**: 编译器方言定义 + ISA encoder 映射
- **子程序提取框架** (有 bug 待修): subroutine_extraction_pass + call_resolution_pass
- **子程序边界标记**: op_lowering 中 RMSNorm/L2Reduce 标记 (sub.id/sub.role)
- **代码质量重构**: Precision 枚举 / branch_span 动态计数 / _iter_chunks / LoweringContext / magic number 注释 / slot_index 越界检查 / aligned_slice_bytes 共享 / debug 前缀清理
- **E2E 精度验证** — 详见 git log
