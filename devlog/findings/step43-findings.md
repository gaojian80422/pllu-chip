# Step 43: TinyLlama raw prompt 根因收口 — RMSNorm subnormal 标量路径

## 背景

在 Step 42 中，问题面已收缩到：

- `TinyLlama/TinyLlama-1.1B-Chat-v1.0`
- raw short prompt (`Hello`, `largest planet:`)
- 表面上像是 layer1/layer2 attention 或历史 KV 链的问题

但继续往前拆因果链后发现：

- `token0` 的 layer0 已经带着小但系统性的误差进入后续层
- 这些小误差会在 `hidden_dim=2048` 的投影链中放大
- 最终把 raw short prompt 的 top-1 从 `Jup` 翻成 `\n`

## 关键发现

### F1: `token0 / layer0` 的第一个可靠偏差点不是 attention core，而是 `RMSNorm1`

对 `token0 / layer0` 做逐断点分解：

- `normed1`: `cos ≈ 1.0`，但存在系统性缩放偏差
- `pre_o`: 与 CPU 几乎完全一致
- `pre_o` 与 runtime `V head buffer concat` 也几乎完全一致

说明：

1. `q/k/v` remap 没有先天结构错误
2. online softmax / score*V 对单 token (`seq_len=1`) 也不是主根因
3. 真正最早的可靠误差点已经在 `RMSNorm1`

### F2: `normed1` 误差不是随机噪声，而是近似全局缩放

对 `token0 / layer0 / normed1` 的大幅值维度统计后，得到：

- `pllu / cpu` 比值中位数约 `0.4759`
- 标准差极小（`~1e-4` 量级）

这说明误差形态是：

> **全局 rsqrt 标量因子算错**

而不是：

- gamma 切片错位
- 某几个 shard 独立坏掉
- attention / FFN 局部算子随机漂移

### F3: 根因在 `normalized rsqrt` 对 subnormal FP16 输入的错误假设

进一步用 CPU 重建 layer0 RMSNorm 标量链后发现：

- `sum(x²) * sum_prescale + eps_adjust`
- 在 `TinyLlama token0 / layer0` 上落到约 `7.5e-06`
- 这是 **FP16 subnormal**，不是 normal 数

而 `_emit_normalized_rsqrt_scalar()` 的旧实现明确假设：

- 输入是 normal FP16 正数（`E >= 1`）

这条假设对 `TinyLlama token0 / layer0` 不成立。

因此旧逻辑里：

1. exponent 读出为 `0`
2. 规范化/指数补偿公式不再成立
3. rsqrt 标量整体被压成错误比例
4. `normed1` 虽然 cosine 还高，但绝对缩放已经错
5. 后续层的 `q/k/v` 与历史 KV 继续放大这个误差

### F4: 这解释了为何 chat prompt 之前能过、raw short prompt 却翻 top-1

这个问题的特点是：

- 不是第一层立刻完全崩坏
- 而是从一个较小但系统性的尺度误差开始
- 在更长、更丰富的 prompt 上可能仍不翻 top-1
- 在极短 raw prompt 上更容易被放大成最终预测翻转

因此它与 Step 41 观察到的：

- `Hello` raw prompt top-1 侥幸仍对
- `largest planet:` raw prompt 明确翻成 `\n`

完全一致。

## 修复

修改：

- `compiler/python/pllu_compiler/passes/op_lowering.py`

实现：

1. 将 `_emit_normalized_rsqrt_scalar()` 拆成：
   - normal 核心路径
   - subnormal 补偿路径
2. 当 exponent `E == 0` 时：
   - 先把输入标量放大 `1024×`，拉回 normal 域
   - 走同一条 normalized-rsqrt 核心序列
   - 最后再把输出补偿 `32×`（因为 `rsqrt(x * 1024) = rsqrt(x) / 32`）

这样避免了在 subnormal 域直接做错误的 exponent 规范化。

## 验证

### 1. lowering 单测

- `python -m pytest compiler/tests/pytest/test_op_lowering.py -q`
- 结果：`92 passed`

### 2. 轻量跨模型回归

- `Qwen/Qwen2.5-0.5B`
  - prompt: `primary color:`
  - CPU = PLLU = ` red`

- `HuggingFaceTB/SmolLM2-360M-Instruct`
  - prompt: `largest planet:`
  - CPU = PLLU = ` Jupiter`

- `EleutherAI/pythia-70m`
  - prompt: `hello my`
  - CPU = PLLU = ` name is`

### 3. TinyLlama 定向回归

- raw prompt `Hello`
  - CPU = PLLU = `,`

- raw prompt `largest planet:`
  - 修复前：CPU = `Jup`, PLLU = `\n`
  - 修复后：CPU = PLLU = `Jup`

### 4. TinyLlama 正式 chat 回归

- `python -m pytest compiler/tests/pytest/test_e2e_model_regression.py -q -k TinyLlama --tb=short`
- 结果：`1 passed`

## 结论

`TinyLlama` raw short prompt 的主根因不是：

- residual half
- dual weight window
- GQA 组内多 writer
- FFN gate/mul 路径
- current token 的 q/k/v 投影结构

而是：

> **RMSNorm normalized-rsqrt 标量路径对 subnormal FP16 输入处理错误，**
> **在 token0 / layer0 就注入了系统性缩放偏差。**

修复后：

1. `TinyLlama` raw short prompt 失配已被打掉
2. 轻量跨模型回归未见 Qwen / SmolLM2 / Pythia 回退
3. 正式 `TinyLlama` chat 回归也保持通过
