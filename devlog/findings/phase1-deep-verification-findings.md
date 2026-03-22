# Phase 1: 数据通路+ISA深度验证 — 发现

日期: 2026-03-22

## 关键发现

### 发现1 [P1 已修复]: Spec LOOP_END 描述与 RTL/sim 行为不一致

**原 spec**: "LC-1, 非零跳回LOOP_START"（暗示 `count-1 != 0` 就跳回）
**实际 RTL (Sequencer.scala L454)**: `when(counter - 1 > 0)` — 即 `count > 1` 才跳回
**实际 sim (sequencer.py L342)**: `if count > 0` — 即 `count-1 > 0` 才跳回

RTL 和 sim 一致(都用 `count-1 > 0`)，但 spec 文字"非零跳回"有歧义。

**影响**: 如果按 spec 字面意思实现(16-bit unsigned, 0-1=0xFFFF ≠ 0)，count=0 会导致无限循环。RTL/sim 的实现是正确的。

**修复**: spec 改为 "LC-1, 若>0跳回LOOP_START后一条指令, 否则出栈"

### 发现2 [P2 已修复]: Spec LOOP_START imm 范围描述自相矛盾

**原 spec**: "imm应为正整数(0-16383)" — 0 不是正整数
**实际行为**: imm=0 时循环体执行 1 次(do-while 语义)

**修复**: spec 改为 "imm应为1-16383(正整数), imm=0时循环体执行1次(do-while语义)"

### 发现3 [P3]: VEC ALU 操作码 3(DIV) 和 15 已保留

测试 test_vec_extended.py 确认: 保留操作码被安全拒绝(返回全零)。
这是设计意图(VEC DIV 通过 LUT(reciprocal)+MUL 实现)，不是 bug。

### 发现4 [P3]: Reduce CUSTOM(110) 操作码未实现

测试 test_reduce_extended.py 确认: CUSTOM 操作码映射到 SUM(默认行为)。
Spec 中标注 CUSTOM 为预留，当前行为可接受但应考虑是否需要安全拒绝(返回错误)。

### 发现5 [P3]: LUT Reciprocal 函数使用 log10 域输入

test_lut_extended.py 中验证了 Reciprocal 的相对误差较大(15%)，
原因是 log10 域映射导致极值附近精度下降。这是设计权衡(覆盖更大动态范围)。

## 已有 P2 问题(未在本轮处理)

| 问题 | 状态 | 说明 |
|------|------|------|
| MAC双缓冲PlluUnit预加载时序 | 记录中 | RTL层面SpinalHDL修改，不阻塞sim验证 |
| Verilator lint 11模块FAIL | P3 waiver | SpinalHDL跨模块引用导致 |
