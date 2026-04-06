# Step 35: Qwen-Instruct 长 chat 问题进一步前移到 layer1 `normed1`

## 背景

Step 34 把 `Qwen2.5-0.5B-Instruct` 长 chat prompt 的问题收缩到：

- long-context
- 当前 token
- layer1

并基于 barrier 粗映射先判断“attention 是首个明显失真点”。

但这还不够精确，因为当时没有把第一个 `refresh_dim896` 明确对齐到
CPU 的 `layer1 input_layernorm(hidden)`。

## 新发现

### F1: layer1 的第一个 refresh 就已经不对，早于 `Q/K/V`

对同一个长 chat case：

- prompt = `"What is 1+1?"`
- `chat=True`
- 目标位置 = 最后一个 prompt token

重新把 layer1 的**第一个** `refresh_dim896` 明确对齐到 CPU `normed1` 后，
得到：

- CPU `normed1` 范围: `[-11.075, 3.420]`
- PLLU 首个 `refresh_dim896` 范围: `[-3.762, 5.191]`
- cosine = `0.039`
- max_abs ≈ `11.73`

这说明：

> **layer1 的 `input_layernorm` 输出本身就已经错误。**

因此 `attn_q_proj` / `attn_v_proj` / `attn_output_concat` 的崩坏只是后续反应，
不再应把“attention 子图”视为首发根因。

### F2: 当前最准确的收缩范围是 “layer1 入口（RMSNorm1 / pre-attention）”

综合目前证据：

- layer0 最终输出在先前逐层比对中仍然接近 CPU
- 但 layer1 开头的 `normed1` 已经严重偏离
- 后续 `Q/K/V` 与 attention output 进一步放大误差

因此现阶段最合理的定位应更新为：

- **不再是** “layer1 attention 首发”
- **而是** “layer1 入口，至少到 RMSNorm1 输出为止已经出错”

## 结论

`Qwen2.5-0.5B-Instruct` 长 chat prompt 的专项问题，目前最小可信问题面为：

- long-context current-token
- layer1
- **`RMSNorm1 / pre-attention`**

下一步应优先检查：

1. layer1 输入 hidden 与 CPU layer0 输出是否在同一手工重放路径下仍然一致
2. `RmsNormOp` lowering 的标量路径（global reduce / normalized rsqrt / gamma load）
3. 是否存在层间状态传递导致的 layer1 入口数据污染
