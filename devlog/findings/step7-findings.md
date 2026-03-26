# Step 7 发现

## P0 已修: `q_proj` 不再读取 stale `L2 input_base`

### 修复内容

- 新增 `input_refresh_insertion_pass`
  - `RmsNormOp` 后插入 refresh marker
  - 高维 `ElementwiseOp(add/mul)` 后插入 refresh marker
  - `GemmOp -> 更大 full-K GemmOp` 边界（当前覆盖 `attention output -> o_proj`）后插入 refresh marker
- `Tile.run()` 在 barrier release 时识别这些 marker，把各 PLLU 当前 `L1[0x0000]` 本地 shard **精确 gather** 回 `L2 input_base`
- `setup_tile()` 现在显式配置可刷新的 full vector 维度：`hidden_dim` / `ffn_dim`

### 关键证据

- Qwen layer0 当前 refresh barrier:
  - `[(57, 896), (171, 896), (247, 896), (252, 896), (332, 4864), (379, 896)]`
- 第一段 `q_proj` 前：
  - `InputLoadOp` DMA 到 L1 的激活缓冲已等于 barrier 后 gather 出来的 broadcast
- 第一段 `q_proj` pre-bias：
  - 仿真输出前 8 维精确等于 `gathered_broadcast @ Wq`
  - 明显不再等于 `raw embedding @ Wq`

### 结论

此前确认过的 `RMSNorm -> q/k/v` stale full-input blocker 已经关掉；后续要查的是 **refresh 后的数据本身** 或更后段路径，而不是“GEMM 仍在读旧 broadcast”。

## P1 已修: `RMSNorm` 在部分高编号 PLLU 上的 `rsqrt LUT` 低端分辨率崩坏

### 现象

`pllu32 / pllu63` 第一段 `RMSNorm` 输出异常放大：

- `pllu32` 标量曾达到 `6336`
- `pllu63` 标量曾达到 `5372`

但它们的：

- 本地输入 slice 正确
- gamma DMA 后的 L1 数据正确
- `mean(x^2)` 预缩放前的 scratch 标量也正确

### 根因

问题不在 reduce，也不在 gamma，而在 **线性 rsqrt LUT 的极低端分辨率**。

旧做法向 LUT 喂的是：

- `scale * (mean(x^2) + eps)`

对小 shard（例如 `mean(x^2) ≈ 6.6e-5`）来说，LUT 输入只有 `0.27` 左右，在线性范围 `[1e-5, 100]` 上几乎落在表头，于是插值基本发生在：

- `table[0] = 316.2`
- `table[1] = 1.597`

结果直接炸成 `99`，再乘回 post-scale 后就变成几千。

### 修复

把 LUT 输入改成与数学等价、但数值更稳定的形式：

- LUT 输入：`scale * (sum(x^2) + eps * local_dim)`
- LUT 后乘回：`sqrt(scale * local_dim)`

这样最终仍然等价于：

- `1 / sqrt(mean(x^2) + eps)`

但进入 LUT 的数值整体放大了 `local_dim` 倍，不再挤在表头。

### 修复后证据

- 第一段 `RMSNorm` 标量（`pc=45`）：
  - `pllu0: 85.75`
  - `pllu31: 74.0`
  - `pllu32: 123.1`
  - `pllu63: 119.0`
- barrier gather 后，对抽样 PLLU 的本地 shard 与 local ref 的误差：
  - `pllu0 max_abs ≈ 0.0083`
  - `pllu31 max_abs ≈ 0.0043`
  - `pllu32 max_abs ≈ 0.0127`
  - `pllu63 max_abs ≈ 0.0071`

## 当前剩余 blocker

虽然 `q_proj` 输入刷新和第一段 `RMSNorm` 的所有抽样 shard 都已修通，但：

- `debug_e2e` layer0 最终输出仍未明显改善
- 数值警告仍约 `390`

说明新的主问题已经后移到：

- attention / softmax / `o_proj`
- 或 post-attention / FFN 的更后段路径

下一步应继续按 **pre-bias / pre-activation 的中间断点** 往后对齐，而不是再回头怀疑第一段 `RMSNorm -> q_proj`。
