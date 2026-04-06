# Step 42: TinyLlama raw prompt 深挖 — 首个可靠失真点收缩到 token0 历史 KV 链

## 背景

在 Step 41 中，新短 prompt 回归发现：

- `TinyLlama/TinyLlama-1.1B-Chat-v1.0`
- raw prompt `largest planet:`
- CPU = `Jupiter`
- PLLU = `\n\n`

与已通过的长 chat prompt 不同，这说明 TinyLlama 仍有一条 **raw prompt 专属的正确性缺口**。

## 关键发现

### F1: `largest planet:` 不是单点特例，`Hello` raw prompt 也存在深层漂移

重新做 raw prompt 的逐层对比后发现：

- `Hello` 虽然首 token top-1 仍对齐为 `","`
- 但当前 token 的 hidden 在 layer2 起已经严重漂移

说明此前的 `"Hello"` smoke pass 只是 top-1 侥幸未翻，不代表 raw prompt 路径已真正闭环。

### F2: `largest planet:` 当前 token 的 layer2 里，`q/k/v` 本身是准的

对 `largest planet:` 当前 token（pos=3）的 layer2 做 barrier 级对比：

- `attn_q_proj`: `cos ≈ 0.9967`
- `attn_k_proj`: `cos ≈ 0.9985`
- `attn_v_proj`: `cos ≈ 0.9891`
- `hidden_after_attn`: `cos ≈ 0.9739`
- `normed2`: `cos ≈ 0.9405`

说明此 case 下，layer2 内并没有“第一眼就明显坏掉”的单点结构 bug，
而是前序误差在后续 FFN / 多层传播中继续放大。

### F3: `Hello` 的 layer2 看起来像 FFN 坏掉，但根因其实在更上游

`Hello` 当前 token 的 layer2 barrier 对比中：

- `hidden_after_attn`: 仍有一定接近度
- `normed2`: 也尚未完全崩坏
- `refresh_dim5632`（`ffn_mid`）开始明显失真

进一步做“离线重算”后确认：

- 用 PLLU 实际 `normed2` 在 CPU 上离线乘 `gate_proj` + `SiLU`
- 得到的结果与 PLLU `scratch` 中的激活结果几乎完全一致

这说明：

> FFN gate / activation 自身并不是首个结构性错误点，  
> 它只是把前面已经存在的 hidden 偏差放大了。

### F4: layer1 的 `o_proj` / residual / RMSNorm 不是主根因，attention core 的历史 KV 更可疑

对 `Hello` 当前 token 的 layer1 继续做因果链分解：

1. `normed1` 几乎与 CPU 一致
2. `q/k/v` 投影也几乎与 CPU 一致
3. `pre-O attention output`（runtime concat）与 CPU pre-O 仍有可见偏差
4. 用 PLLU 的 pre-O 在 CPU 上离线过 `o_proj` 后，几乎完全复现 PLLU 的 `hidden_after_attn`
5. 用 PLLU 的 `hidden_after_attn` 在 CPU 上离线做 `RMSNorm2` 后，也几乎完全复现 PLLU 的 `normed2`

因此：

> `o_proj`、residual add、RMSNorm2 都不是主根因；  
> **layer1 的 attention core 输出本身已经偏离。**

### F5: 进一步把 attention core 分成“当前 qkv”与“历史 KV”两半后，历史 KV cache 明确不对

对 `Hello` 的 layer1 做 token0 / token1 分拆后发现：

- token1 当前层的 `q/k/v` 投影本身基本正确
- 但 token0 写入 layer1 KV cache 的历史 `K/V` 与 CPU 对不上

实测：

- layer1 token0 写入后的 `K cache`: `cos ≈ 0.95`, `max_abs ≈ 2.34`
- layer1 token0 写入后的 `V cache`: `cos ≈ 0.77`, `max_abs ≈ 0.065`

并且继续前推确认：

- `kv_store` 最终写入到 L2 的内容，与写入前源向量一致
- 也就是说 **错误在写入之前就已经存在**

## 当前结论

TinyLlama raw prompt 当前最可靠的问题链收缩为：

1. token0（BOS）路径的 layer0 / layer1 已有可见数值漂移
2. layer1 当前 token 的 attention core 输出与 CPU 存在偏差
3. token0 写入到 layer1 KV cache 的历史 `K/V` 已经错误
4. token1 decode 读取这份错误历史 KV，后续层继续放大
5. 对短 raw prompt，最终 top-1 从 `Jup` 翻成 `\n`

也就是说，当前最值得继续往下挖的不是 FFN，而是：

- token0 历史 KV 形成链
- 以及 attention core / KV 相关数据流

## 已尝试但未解决

### GQA 单 writer guard

本 step 还尝试按更正规硬件语义，为 KV store 增加“每个 GQA 组只保留一个 writer”的 lowering：

- `compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py`
- `compiler/python/pllu_compiler/passes/op_lowering.py`
- `compiler/tests/pytest/test_op_lowering.py`

结果：

- lowering 单测通过
- 但 TinyLlama raw prompt 行为与 layer1 历史 KV 对比指标 **无明显改善**

说明组内多 writer 覆盖虽然是一个设计风险点，但**不是当前 raw prompt 失配的主根因**。
