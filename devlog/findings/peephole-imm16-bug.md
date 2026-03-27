# peephole pass 丢失 LOAD_IMM16 imm16 属性

## 问题

E2E 推理 Qwen2.5-0.5B "你好" 输出 next=220（期望 3837），精度完全错误。

## Root Cause

`peephole.py` 的 `_extract_op_list` 在提取 MLIR op 属性时只遍历 `("dst", "src1", "src2", "imm")` 四个字段，遗漏了 `LOAD_IMM16` 指令的 `imm16` 属性。

peephole pass 的工作方式是：提取所有 op → 应用优化规则 → 重建 MLIR module。重建时丢失了 imm16，导致所有 LOAD_IMM16 的 16-bit 立即数变为 0。

## 影响

RmsNorm 的 prescale 阈值 (240/480/960/1920) 和 bucket scale 常量全部变为 0，导致：
- 所有比较条件走到错误分支
- scale 系数全为 0，数值被破坏
- 最终 softmax/attention 输出完全错误

## 诊断方法

1. 在 `encode_module` 前后 monkey-patch 打印 LOAD_IMM16 的 imm16 值
2. 发现 pre-peephole 有 31 个非零值，post-peephole 全部变为 0
3. 检查 `_extract_op_list` 的字段列表确认遗漏

## 修复

`_extract_op_list` 字段列表加入 `"imm16"`。

## 教训

新增 ISA 指令（特别是非标准编码格式的）时，必须检查所有遍历 op 属性的 pass，确保它们处理新增字段。受影响的 pass 包括 peephole、inst_scheduling、regalloc 等。
