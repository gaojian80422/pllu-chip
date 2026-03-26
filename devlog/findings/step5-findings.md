# Step 5 发现

## P0 已修: 新 lowering 的 `SET_LUT` 之前一直在从错误的 L1 地址读表

### 现象

`debug_e2e` 单步到第一层 `RMSNorm` 时，`LUT_EXEC` 后 scratch[0] 不是正的 `rsqrt(sum)`，而是明显异常的负值：

- 修复前：scratch[0] = `-0.1029`
- 正常期望：对 `sum(x²)≈0.00114`，`rsqrt` 应在 `31+`

### 根因

新 lowering 的 `SET_LUT` 仍沿用了旧路径的寄存器假设，直接发：

- `SET_LUT src1=R9`

但新 lowering 里 `R9=0` 指向的是 `output_start`，不是 LUT 区。于是 `SET_LUT` 会把 `L1[0x0000]` 的 embedding/output 数据误当作：

- `range_min/range_max`
- LUT table header

这条路径不会触发预加载 LUT fallback，因为 `L1[0x0000]` 的前两个 FP16 通常并不相等。

### 修复

`op_lowering.py`

- `ActivationOp` / `SoftmaxOp` / `RmsNormOp` 的 `SET_LUT`
  - 改为读取 `l1.lut_addr`
  - 先 `LOAD_IMM R12 = lut_addr >> 4`
  - 再 `SET_LUT src1=R12`

### 证据

- 修复后第一层 `RMSNorm` 单步结果变为：
  - `LUT_EXEC` 后 scratch[0] = `31.59`
- 不再出现“负 rsqrt”这类明显不可能的中间值

## P1 已修: FP16 GEMM 之前多发了无效的 `MAC_SET_SCALE`

### 现象

Qwen 单层在 bias 修复后是 `254` 条指令，IRAM 非常紧。检查 GEMM lowering 时发现每个 FP16 GEMM 末块都还在发：

- `LOAD_IMM R12, 0`
- `MAC_SET_SCALE R12`

### 根因

仿真器 `sim/mac.py` 中，FP16 路径直接走 `_compute_fp16()`，根本不读取 `self.scales`。`MAC_SET_SCALE` 只对整数 dequant 路径有意义。

### 修复

`op_lowering.py`

- `precision == 2` 时
  - 静态 GEMM epilogue 跳过 `MAC_SET_SCALE`
  - 动态 GEMM 循环体也跳过 `MAC_SET_SCALE`
  - 同步修正动态循环 `BRANCH_IF` 的回跳跨度

### 证据

- 真实 Qwen 单层指令数：
  - `254 -> 241`
- 221 项定向测试仍全部通过

## P0 已证伪: 直接把 `RMSNorm` 14 维 tail 按软件指令展开，不适合作为正式方案

### 尝试

曾把 `RMSNorm` 改为：

- residual copy: `8 + 6` 两个 chunk
- `x²`：`8 + 6`
- reduce：先分别 reduce 两个 chunk，再做 partial reduce
- scale / gamma mul：都补 tail mask

### 结果

真实 Qwen 单层指令数直接升到：

- `285 > 256`

虽然局部逻辑是对的，但这个策略会让单层重新装不进 IRAM。

### 结论

non-GEMM 的 14 维覆盖必须采用**预算内**方案，例如：

- 更紧凑的 vector-side loop
- 更高层的复合 lowering
- 或者可复用的 runtime chunk state

不能简单按“每个 op 补一个 tail chunk”去堆指令。

## 新确认的 P0: 当前 `RMSNorm` 不只是 tail 问题，而是语义本身仍未闭环

### 现状

修复 LUT 后，第一层 `RMSNorm` 的中间量已经合理，但输出仍明显偏离参考。单步后可确认：

- 当前实现只对**本地首个 8-lane chunk**做 `sum(x²)`
- 结果更接近：
  - `local_x[:8] * rsqrt(sum(local_x[:8]^2)) * gamma[:8]`
- 而不是：
  - 全 hidden 维 `RMSNorm`

### 这意味着至少还有两层缺口

1. **本地 14 维 tail 未覆盖**
2. **tensor-parallel 下缺少全 hidden 维统计**

即使把 `8 -> 14` 补齐，当前仍只是 `local RMSNorm`，不是 Qwen 真实需要的全局归一化。

### 证据

- `debug_e2e` 当前产物（241 条指令）可完整跑完 layer 0
- 但数值警告增至 `313`
- `sim_output` 已出现 `NaN`
- PLLU0 前段中间量符合“local-first-8 sum”的近似，不符合 `ref_rms_normed`

## 下一步建议

1. 为 `RMSNorm` 设计 **global statistic** 路径（至少能在 64 个 PLLU 间聚合 `sum(x²)`）
2. 同时设计 **预算内** 的 non-GEMM tail 覆盖机制，避免再次超过 256 条 IRAM
3. 在这两点完成前，不要继续把深层 overflow 当成主因；它更像是前段归一化错误放大的结果
