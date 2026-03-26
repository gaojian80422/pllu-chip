# Step 6 发现

## P0 已修: `RMSNorm` 的本地 `14` 维语义终于闭环

### 修复内容

`op_lowering.py`

- 放开 sim IRAM 后，重新启用 non-GEMM 的显式 tail 展开
- `RmsNormOp` 改为：
  - residual copy 覆盖 `8 + tail`
  - `x²` 覆盖 `8 + tail`
  - partial reduce 聚合所有本地 chunk
  - 先算 `local mean(x²)`，再加 `eps`
  - `rsqrt` 前做 `_RMS_LUT_SCALE` 预缩放，LUT 后乘回 `sqrt(scale)`
  - gamma DMA 后按 chunk 做逐元素乘法

### 关键单步证据

PLLU0 第一层、token0、local slice:

- `mean(x²)` 已正确写到 scratch：`1.36e-4`
- `gamma` DMA 后 high-half logical slot 中已读到真实 gamma slice
- `RMSNorm` 输出：
  - 与 `local ref` cosine ≈ `1.0`
  - 与 `global ref` 的本地切片 cosine 也≈ `1.0`

### 结论

当前 `RMSNorm` 不再是“只做 first-8”或“gamma 没乘上”的错误实现，而是一个**数值上正确的 local approximation**。

## P0 已修: `bias/gamma` 小参数 DMA 之前一直在读旧 scratch，不是读回刚 DMA 的数据

### 现象

即便 `weights.bin` 开头的 gamma slice 是对的，`DMA_WAIT` 之后计算侧 `L1[0x1100]` 仍保持旧的 scratch 值，而不是 gamma。

### 根因

L1 双缓冲语义下：

- `DMA_REQ dst=low_half_addr`
  - 实际写入 DMA 侧 half
- 后续 `VEC_OP src2=同一个 low_half_addr`
  - 读的是计算侧 half 的旧数据

之前 bias/gamma lowering 都把“DMA 目标地址”和“计算读取地址”错误地复用了同一个 logical slot。

### 修复

- 参数 DMA 仍写低 half logical scratch（满足 DMA controller 的 `HALF` 边界检查）
- 随后的 `VEC_OP` 改为读取 `slot ^ 0x800` 对应的 **高 half logical slot**
- 这样 DMA 和计算侧终于指向同一物理 scratch

### 证据

- `gamma compute slot` 现已读到：
  - `[-0.04614, 0.0437, ...]`
- 与 `input_layernorm.weight[:14]` 一致

## 新确认的 P0: 后续 GEMM 仍在读**旧的 full input broadcast**

### 现象

`debug_e2e` 中，第一段 `q_proj` GEMM 输出不是 `rms_normed @ Wq`，而是精确匹配：

- `raw embedding @ Wq`

### 证据

对 PLLU0、第一段 `q_proj`：

- 仿真输出（bias 前）：
  - `[0.0003257, 0.002209, 0.011475, ...]`
- `embedding @ q_proj` 前 8 维：
  - `[0.0003257, 0.002209, 0.011475, ...]`
- 而 `rms_normed @ q_proj` 前 8 维应为：
  - `[0.03302, 0.0433, -0.02013, ...]`

### 根因

`prepare_pllu_l1()` 只在 token 开始时把原始 embedding 写到 `L2 input_base`。

后续虽然每个 PLLU 的本地 non-GEMM 输出（如 `RMSNorm`）已经正确更新到 `L1[0x0000]`，但：

- 没有显式 all-gather / refresh 把这些 local shard 回写成下一批 GEMM 需要的 full input
- `InputLoadOp` 仍从旧的 `L2 input_base` 读取原始 embedding

### 影响范围

该问题不是只影响 `q_proj`，而是会系统性影响所有“non-GEMM → distributed GEMM”的边界：

- `input_layernorm -> q/k/v`
- `attention output -> o_proj`
- `post_attn_layernorm -> gate/up`
- `silu*up -> down`

## 当前状态总结

- `NaN` 已消失
- layer 0 仍可完整跑完
- 数值警告从 `714 -> 376`
- 主 blocker 已从 `RMSNorm` 本地语义转移到：
  - **如何在 non-GEMM 之后，为下一批 distributed GEMM 刷新 full input replica**
