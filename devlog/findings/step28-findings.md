# Step 28: Pythia-70m 最终残余偏差根因 — fused attention 的 FP16 score 标量路径

## 结论

经过连续调试，Pythia-70m 目前剩余的 `top-1` 偏差已经不是结构性错误，
而是 **fused attention / online softmax 的 score 标量路径仍然是 FP16** 导致的。

这条路径会把极接近的 token 排名压到同一个 FP16 bucket，
因此 PLLU 与 CPU float32 只剩边缘排序差：
- PLLU: `[' of', ',', ' of']`
- CPU float32 (`use_parallel_residual=False`): `[',', ',', ',']`
- logits cosine 三步都约 `0.9999985`

## 关键证据链

### 1. 结构性/数据流问题已全部排除

已修复并验证：
- fused QKV pattern match
- O projection 被 LayerNorm 窗口吞掉
- GPT-NeoX per-head interleave QKV 拆分
- LayerNorm / Activation 后 refresh barrier
- standalone GELU 输出回写
- high-head KV offset 的 signed16 溢出
- partial RoPE 表语义与 HF 不一致
- reduce(fp32_accum) 溢出成 inf 导致 NaN

修复后：
- `Q/K/V` cosine ≈ 0.995~0.99999
- `KV cache`（含 head4~7）与 CPU 对齐
- `.pllu` 内嵌 RoPE 表与 HF `rotary_emb()` 对齐 (`max_abs < 2.3e-4`)
- decode step3 不再 NaN

### 2. 当前 fused attention 内部状态

针对 `pos=6`, `layer4`, 问题 head：
- `normed1` 正确
- `Q/K/V` 正确
- `K/V cache` 正确
- `attn_ctx` finite 且 cosine 已恢复到 `0.963`

说明剩余差异已经不是“某个 head 完全坏掉”，而是 softmax 权重的微小偏移。

### 3. 真正的数值根因：score 标量落回 FP16

`head2/layer4/pos6` 的 CPU 真实 score：
- `score ≈ 66116 ~ 66125`
- 差值只有约 `8.47`

也就是说：
- 绝对值非常大（接近/超过 FP16 最大值 `65504`）
- 但 softmax 真正关心的只是很小的相对差

在当前实现中：
- `Q·K` 的向量乘加虽然用 FP32 中间累加
- 但 `ReduceOp` 最终还是把 score 写回 **FP16 标量**
- 我们已把“溢出为 inf”修成“饱和到 65504”，所以不再 NaN
- 但一旦饱和，`66116` 和 `66125` 这类差异就被压扁

这解释了为什么：
- 结构完全正确
- hidden / logits cosine 极高
- 但 `','` 和 `' of'` 这种接近 token 的 top-1 仍会翻转

### 4. CPU float16 bucket 侧验证

把 CPU float32 logits 量化到 float16 bucket 后：
- step1: `','`, `' of'`, `'.'` 都落到 `1061.0`
- step2: `','` 和 `' of'` 非常接近
- step3: `','` 和 `' of'` 也非常接近

PLLU 当前选择虽然与 CPU float32 top-1 不同，
但已经落在同一个或相邻的 FP16 bucket 边缘区间。

## 当前状态定义

### 已解决
- 所有结构性错误
- 所有 NaN / Inf 崩溃
- 长序列 decode 可稳定运行

### 未彻底解决
- 与 CPU float32 的最后一点 top-1 排序差

## 真正彻底的解法

如果要把 `','` vs `' of'` 这类最后一点差异也消掉，
需要**重构 fused attention 标量路径为 FP32**：
- `score`
- `running max`
- `sum_exp`
- 以及 `score - max` / `old_max - new_max` 的 update

也就是说，要避免这几个关键 softmax 标量先落回 FP16。

在现有 ISA/仿真实现下，这已经不是一个局部 patch，
而是 fused attention lowering 的一次更深层设计升级。
