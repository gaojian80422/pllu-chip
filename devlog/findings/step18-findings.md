# Step 18: 含 NOP 的真实指令基线

## 测量结果

- **skip_scheduling 移除前**: 3025 条指令（无 NOP hazard 保护）
- **skip_scheduling 移除后**: 3175 条指令（含 150 条 NOP）
- **NOP 增量**: +150 条 (约 5%)
- **ASIC IRAM 上限**: 1024 条
- **需要压缩**: 3175 → ≤1024，至少节省 2151 条 (67.7%)

## NOP 来源分析

150 条 NOP 主要来自：
- BRANCH/BRANCH_IF 后延迟槽（1 NOP/分支）
- VEC_OP 后写后读冒险（1 NOP/冒险对）
- LUT_EXEC 后写后读冒险（2 NOP/冒险对）
- LOOP_END 后结构冒险（1 NOP/循环结束）

## 后续优化目标

子程序提取后 NOP 数量也会减少，因为提取的子程序内的 NOP 只存一份。
但子程序 CALL/RET 引入新的控制流跳转，CALL 后可能需要插入延迟槽 NOP。

inst_scheduling pass 在 subroutine_extraction 之后执行，会自动处理。
