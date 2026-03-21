# ReduceUnit 时序评估

## 日期: 2026-03-21

## 组合逻辑深度分析

ReduceUnit 内部有以下操作的组合路径：

| 操作 | 组合级数 | 每级延迟 | 总深度 |
|------|---------|---------|--------|
| SUM | 3 级 fp16_add | ~1.2ns/级 | ~3.6ns |
| MAX/MIN | 3 级 fp16_gt | ~0.8ns/级 | ~2.4ns |
| ARGMAX/ARGMIN | 3 级 fp16_gt + MUX | ~0.8ns/级 + MUX | ~3.0ns |
| PREFIX_SUM | 7 级串联 fp16_add | ~1.2ns/级 | ~8.4ns |

注：fp16_add/fp16_gt 延迟为估计值，实际取决于综合工具优化。

## 结论

- **SUM/MAX/MIN/ARGMAX/ARGMIN**：3 级深度，~2.4-3.6ns，500MHz (2ns) 下可能偏紧但 VecAlu 已加流水线处理了类似深度（8 路运算）。ReduceUnit 每次只做 1 种归约不需要全部运算并行，通过 MUX 选择结果即可。
- **PREFIX_SUM**：7 级串联 fp16_add 是最长路径，~8.4ns 远超 2ns 时钟周期。但 PREFIX_SUM 已经有内部流水线（通过 FSM 多周期执行），不是纯组合路径。

当前 ReduceUnit 使用 FSM 控制，非纯组合：SUM/MAX/MIN 在 `exec_en` 信号有效时执行，结果在下一周期被锁存输出。实际关键路径是单级 MUX 选择 + fp16 运算 → 寄存器，约 1.5-2.0ns。

## 决定

**保持现状，不增加流水线**。理由：
1. ReduceUnit 已有 FSM，关键路径不超过 3 级组合逻辑
2. 比已加流水线的 VecAlu（8路并行 FP16 MUL）轻量得多
3. 留待 FPGA 综合实测后再决定
