# Step 22: SmolLM2-135M 长 prompt RMSNorm rsqrt LUT 根因

## 背景

此前已修复：
- 深层 RMSNorm `SUM(fp32_accum→fp16)` 溢出
- `Q·K` 在 `/sqrt(head_dim)` 前累加溢出

修复后，SmolLM2-135M 不再立即全局失稳，但长 prompt 仍表现为：
- 5-6 token prompt 首 token 错误
- 历史 6+ token case 容易退化到 EOS
- `layer0` 的 `input_layernorm` / `QKV` 方向正确，但幅值异常偏大

## 发现

### F1: 首个偏差点就是 `input_layernorm` 输出幅值 (P1 根因)

对 prompt `"The capital of"` 的 `pos=2` 做 barrier 抓取：

- 第一个 `refresh_dim576` 与 CPU `input_layernorm` 的方向几乎完全一致
- 但修复前整体被均匀放大约 `76.7x`
- 修复后比例恢复到 `1.003x`

这说明问题不是 attention remap / RoPE / KV store，而是 RMSNorm 标量本身算错。

### F2: 错误发生在 rsqrt LUT，而不是 x² reduce 常量选择

在第一次 RMSNorm 子程序内抓取标量槽：

- `slot272` 在 `SET_LUT` 前的输入约为 `0.1925`
- 这对应正确的 `rsqrt(0.1925) ≈ 2.279`
- 但 `LUT_EXEC` 后得到的是 `161.75`

进一步检查 `SET_LUT`：

- 实际走的是预加载 fallback
- 表本身是正确的 rsqrt 表
- 但表域为**线性** `[1e-5, 100]`

对于 `0.1925`，256 点线性采样的前两个采样点约是：
- `x0 = 1e-5 -> 316.25`
- `x1 ≈ 0.392 -> 1.5967`

硬件做线性插值时，`0.1925` 落在这个超宽的第一个 bin 内，结果自然被插值成约 `161.75`。  
也就是说：**范围覆盖是对的，但小值段分辨率完全不够**。

### F3: 根因与“始终开启 sum_prescale=1/4096”联动出现

为避免 `SUM(fp32_accum→fp16)` 再次溢出，RMSNorm 现在统一先做 `x² * (1/4096)`。

这让 layer0 / 早层的 RMSNorm 标量普遍落到 `< 1` 的区间。  
在旧的 `[1e-5, 100]` 线性 rsqrt LUT 下，小值段几乎全部挤进第一个 bin，于是出现：

- `input_layernorm` 幅值整体放大
- `Q/K/V` 幅值同步偏大
- attention 后续更容易出现 `NaN/Inf` 链式传播

## 修复

采用**归一化 rsqrt** 路径，避免直接对宽动态范围做线性采样：

1. 在 `_lower_rms_norm` 中把正 FP16 标量规范化到 `[1, 4)` mantissa 域
2. rsqrt LUT 改为只覆盖 `[1, 4)`，在该域上线性插值
3. LUT 输出后按 FP16 指数规则把“半指数”补回
4. 推理驱动 `make_rsqrt_lut_data()` / `make_rsqrt_lut_tuple()` 同步切到 `[1, 4)` 域

这样保留了：
- 始终开启的 `sum_prescale=1/4096`（继续防溢出）
- 现有 pre-square prescale 桶

同时去掉了旧的基于 `sum_bits` 的 runtime rsqrt bucket 选择逻辑。

## 验证

### 中间值

- `input_layernorm` 首个 barrier：
  - 修复前：相对 CPU 放大约 `76.7x`
  - 修复后：`ratio median = 1.0033`

- `layer0 pos=2` 当前 token `K cache`（RoPE 后）：
  - 修复前：`max_abs ≈ 495`
  - 修复后：`max_abs ≈ 0.0215`

- `prompt="The capital of France is"`，最后一个 prompt token 的逐层 hidden：
  - layer0-layer5 `cos` 全部在 `0.999996~0.999998`
  - `max_abs` 仅 `0.026~0.147`

### E2E prompt 回归

以下 case 的**首个生成 token**已与 CPU 一致，且不再输出 EOS：

- `"The capital of France is"` -> `Paris`
- `"The capital of France is the"` -> `capital`
- `"The capital of France is located"` -> `in`

## 结论

SmolLM2-135M 长 prompt 的下一主根因不是 attention 算法本身，而是：

**RMSNorm 在统一 `sum_prescale` 后，继续使用 `[1e-5, 100]` 线性 rsqrt LUT，导致小值段插值严重失真。**

通过改成“FP16 指数归一化到 `[1,4)` 后再查 rsqrt LUT”，长 prompt 的 EOS 失效已消除，关键 5-6 token case 与 CPU 首 token 对齐。
