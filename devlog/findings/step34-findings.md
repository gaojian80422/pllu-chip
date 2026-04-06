# Step 34: Qwen-Instruct 长 chat prompt 精度问题收缩到 layer1 attention

## 背景

在 Step 33 中，主 E2E 回归已经统一到 `raw_greedy + float32`，其中：

- `Qwen2.5-0.5B`
- `Qwen2.5-0.5B-Instruct`（短 prompt `"1+1="`）
- `SmolLM2-135M`
- `SmolLM2-360M`
- `Pythia-70m`

共 5 条严格样例全部通过。

剩余单独问题是 `Qwen2.5-0.5B-Instruct` 的长 chat prompt：

- prompt = `"What is 1+1?"`
- `chat=True`

在严格基线下：

- CPU raw greedy = `[16, 10, 16]` → `"1+1"`
- PLLU = `[785, 4226, 311]` → `"The answer to"`

## 发现

### F1: 这不是纯采样层问题，hidden 在 LM Head 前已经明显偏离

对最后一个 prompt 位置（26 token chat 输入）的最终 hidden / logits 做对比：

- hidden cosine = `0.9326`
- CPU top-2:
  - token `16` (`"1"`) = `22.61`
  - token `785` (`"The"`) = `21.14`
- PLLU top-2:
  - token `785` (`"The"`) = `23.42`
  - token `16` (`"1"`) = `23.39`

说明：

1. 最终 top-1 的确体现为 `16` / `785` 的近邻翻转
2. 但根因不在“argmax 采样逻辑”，而是在 **LM Head 前 hidden 已经结构性偏离**

### F2: 偏差从 layer1 开始逐层累积，layer0 仍然健康

对最后一个 prompt token 的逐层输出做前 4 层对比：

- layer0: `cos = 0.993756`
- layer1: `cos = 0.974851`
- layer2: `cos = 0.961892`
- layer3: `cos = 0.933188`

这说明：

- layer0 基本正确
- layer1 开始出现可见偏差
- 后续层逐步放大

因此当前问题不应从“整模型全局”去找，而应直接聚焦 **layer1 当前 token**。

### F3: layer1 的首个明显失真点在 attention，而不是 FFN

对 layer1 当前 token 做 barrier 级抓取后：

- `attn_k_proj`：`cos ≈ 0.996`，仍然较好
- `attn_q_proj`：`cos ≈ 0.766`
- `attn_v_proj`：`cos ≈ 0.567`
- `attn_output_concat`：`cos ≈ -0.043`，已经完全错误

其后：

- `refresh_dim896_#1/#2/#3`
- `refresh_dim4864_#0`

与 CPU 的 `hidden_after_attn / normed2 / gate_proj / up_proj / ffn_mid / layer_output`
全部不再相关。

结论：

> **长 chat prompt 的首个实质偏差点在 layer1 attention 子图。**

FFN 的崩坏是 attention 输出错误后的连锁反应，不是首发根因。

### F4: 当前更像“长 context attention 精度/状态”问题，而不是通用结构问题

已知事实：

- 同架构 `Qwen2.5-0.5B` 的短 prompt 严格 E2E 完全正确
- 同权重变体 `Qwen2.5-0.5B-Instruct` 的短 prompt `"1+1="` 严格 E2E 完全正确
- 问题只在 **长 chat prompt（26 token prefill）** 下出现
- 且从 layer1 开始，而非 layer0

这更符合：

- 长 context 下 attention 数值误差累积
- 或 layer1 之后使用到的 KV cache / QK score / softmax 状态发生偏移

而不像：

- 权重打包顺序错误
- bias 映射全局错误
- FFN 通路结构错误

## 结论

当前 `Qwen2.5-0.5B-Instruct` 长 chat prompt 的问题已经被显著收缩：

1. 主回归本身已稳定，不受影响
2. 专项问题位于 **long-context + layer1 attention**
3. 下一步应优先检查：
   - layer1 当前 token 的 `normed1`
   - `Q/K/V` 当前投影与 cache 读写
   - `Q*K^T / softmax / score*V` 的长序列数值路径
