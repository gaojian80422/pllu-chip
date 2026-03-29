# score*V FP32 升级排查

## 问题

"床前明" 推理: PLLU 输出 "火候"，CPU 参考 "月光"。
CPU logit 差异: "月"=19.96 (rank 1), "火"=14.77 (rank 8), 差 5.20。

## 诊断过程

### 排除 NaN

VEC MUL RuntimeWarning 来自 inactive lanes 的垃圾数据（lane mask 清零保护）。
NaN trace 监控 16+ 层零事件，确认 NaN 不影响输出。

### 逐层 cos_sim 对比 (pos=0)

| Layer | cos_sim | max_abs_err | PLLU_norm | CPU_norm |
|-------|---------|-------------|-----------|----------|
| 0     | 0.999997 | 0.015      | 7.11      | 7.21     |
| 1     | 0.999913 | 0.033      | 10.26     | 10.31    |
| 2     | 1.000000 | 6.091      | 674.62    | 668.41   |

pos=0 精度极高 → 计算逻辑正确。误差来源是 FP16 中间截断在 24 层中积累。

### score*V FP16 → FP32 升级

方案: SCALE(FP16→FP32) + ADD(FP32) → MAX(FP32→FP16)，
与 Q*K^T 已验证的 FP32 策略一致。

### 寄存器冲突 Bug (已修复)

初版使用 R6/R8 作为 FP32 累加器地址，但:
- R6 = 残差缓冲地址 (init 序列设置，贯穿整层)
- R8 = 权重地址 (MAC_START 使用，贯穿整层)

覆盖后导致 O projection MAC 读错权重、残差 add 读错地址，
cos_sim 从 0.999997 降到 0.999819。

修复: 改用 R13/R14（score*V 后不再被使用）。

## 改动文件

- `compiler/python/pllu_compiler/passes/op_lowering.py`:
  `_lower_attention_value_head_local()` 重写为 FP32 累加

## 待验证

pos>=1 "床前明" 全量推理结果（~60min 运行中）
