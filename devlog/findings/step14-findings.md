# Step 14 发现

## attention concat 已基本回正，但新的最小 blocker 已转移到 post-attention 链路

这一步的意义不在于“单层 E2E 已修完”，而在于把 attention 内部的主 blocker 再往前推进了一大段。

### 1. `score@V` 不再只产出 tiny local shard

这轮先把 attention value path 从 generic symbolic gemm 里拆出来：

- `tile_analysis` / `tile_expansion` 显式标记 head-local `value` 路径
- `op_lowering` 不再把它当成 generic dynamic MAC shard
- 改为沿 token-major `V cache` 做逐 token：
  - `DMA 16B`
  - `VEC SCALE`
  - `VEC ADD`

这样以后，active PLLU 的 head 输出终于不再只有前 `1~2` 维非零，而是完整 `64` 维。

### 2. softmax 还藏着一个更深的 lowering 语义错位

把 value 输出维度修通后，probe 发现：

- head 输出方向虽然明显更像参考
- 但 scale 仍然乱
- `score_slot` 一度接近全 `1`

继续查到根因是 `_lower_softmax()` 本身语义不对：

- `reduce(max/sum)` 结果只在寄存器里
- 但旧 lowering 直接把这个寄存器值喂给 `LUT_EXEC`
- 等于把“标量数值”误当成了 “L1 地址”

这轮修法是：

- `max` 先写回 scratch，并显式铺成 8-lane vector 后再做 `x - max`
- `sum` 写回 scratch lane0
- reciprocal 只对 lane0 做 LUT
- 最后用 `VEC SCALE` 做广播归一化

### 3. 新 probe 结果

基于 `/tmp/qwen_stage14_compiled`、`position=0` 的单步探针：

- `score_slot`：
  - 已不再是接近全 `1` 的坏向量
  - 当前量级约 `1e-3`
- 14 个 active PLLU 的单 head 输出：
  - 全部已经是完整 `64` 维
  - 各 head cosine 都约 `0.983`
- `attention concat`：
  - cosine `≈ 0.9834`
  - `max_abs ≈ 0.126`

也就是说：

- `Q/K/V remap`
- `KV cache`
- `value` 完整输出维度
- softmax 标量广播链

这几块已经不再是当前最小 blocker。

### 4. 新的最小 P0

attention 内部虽然已经基本打通，但完整 layer0 输出仍然很差：

- sim layer0 final hidden vs HF layer0 reference
  - cosine `≈ -0.054`
  - 输出近乎全零

因此新的最小 blocker 已经转移到：

- **`ATTN_OUTPUT_CONCAT_MARKER` 之后的 post-attention 链路**

最可能的下一段检查顺序是：

1. `concat -> o_proj` 输入 reload
2. `o_proj pre-bias`
3. post-attention residual add
4. `post_attention_layernorm` / FFN

## 结论

Step 14 说明：

- attention 现在不再是“结构都错了”
- 而是已经推进到“attention 子图基本回正，但 layer 后半段仍坏”

这比上一步的 P0 明显更靠后，也更具体。
