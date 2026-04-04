# Step 30: GPT-NeoX 默认 parallel residual 语义支持

## 背景

此前 Pythia-70m 已在 `use_parallel_residual=False`（sequential residual）语义下完全对齐。
但 HuggingFace GPT-NeoX 默认语义是：

```python
x_out = x + attn(ln1(x)) + mlp(ln2(x))
```

即两个 LayerNorm 都作用在同一个原始 `x` 上，而不是顺序残差。

## F1: 前端 wrapper 需要显式展开 parallel residual 语义

直接依赖 HF `GPTNeoXLayer.forward()` 导出时，`torch.export` / torch-mlir
容易把两个 LN 的图做 CSE 合并或变形成难匹配的结构。

修复：`scripts/compile_model.py` 为 `gpt_neox` 使用显式 wrapper：
- `ln1 = input_layernorm(x)`
- `ln2 = post_attention_layernorm(x + zeros_like(x))`
- `attn = attention(ln1)`
- `mlp = mlp(ln2)`
- `y = x + attn`
- `y = y + mlp`

其中 `x + zeros_like(x)` 作为稳定导出边界，既保持数学等价，又避免两次 LN 被 CSE 合并。

## F2: LayerNorm matcher 会被后一个 LN 覆盖索引

`_try_match_layer_norm()` 在宽窗口扫描时，会不断更新 `subf_idx` / `rsqrt_idx`。
当导出图中连续出现两个 LN 序列时，前一个 LN 的起点可能被后一个 LN 的
`subf/rsqrt` 覆盖，导致第一条 LN 匹配失败。

修复：
- 只记录窗口内 **第一个** `subf`
- 只记录窗口内 **第一个** `math.rsqrt`

修复后，parallel residual wrapper 可稳定识别出 **两个 LayerNormOp**。

## F3: 线性 PlluHigh 需要显式保存/恢复两条残差分支

即使前端图正确，当前 PlluHigh 仍是单缓冲线性执行模型，
不能隐式表达：
- 原始 `x`
- `attn_out`
- `mlp_out`

这三条并行分支值。

### 正规通用做法

使用现有数据搬运原语，把 parallel residual 线性化为：

1. `BarrierHighOp(mask=PARALLEL_REFRESH_SLOT1_MARKER)`
   - 保存原始 `x` 的 **full vector** 到 L2 input 区 slot1
2. 执行 `LN1 -> attention -> o_proj`
3. `BarrierHighOp(mask=PARALLEL_REFRESH_SLOT2_MARKER)`
   - 保存 `attn_out` 的 **full vector** 到 L2 input 区 slot2
4. `InputLoadOp(... use_pllu_shard_offset=1, dst_addr=output_start)`
   - 从 slot1 恢复每个 PLLU 的本地 shard 到 output buffer
5. `LN2 -> up -> gelu -> down`
6. `InputLoadOp(... use_pllu_shard_offset=1, dst_addr=residual_vec)`
   - 从 slot2 恢复 `attn_out` 的本地 shard 到 residual buffer
7. `ElementwiseAdd(src2_future_half=1)`
   - `mlp_out + attn_out`
8. `InputLoadOp(... use_pllu_shard_offset=1, dst_addr=residual_vec)`
   - 从 slot1 恢复 `x` 的本地 shard
9. `ElementwiseAdd(src2_future_half=1)`
   - `(mlp_out + attn_out) + x`

## F4: 通用基础设施补充

### 1. `InputLoadOp.dst_addr`
已支持显式 L1 目标地址（包括 `0x0000`），避免恢复分支值时依赖 `R9` 当前状态。

### 2. `InputLoadOp.use_pllu_shard_offset`
新增 lowering 属性：
- `use_pllu_shard_offset=1`
- `shard_units=<local_hidden_bytes/16>`

lowering 时生成：
```text
src = l2_offset + pllu_id * shard_units
```

这样同一个 full-vector slot 可按 PLLU 恢复各自本地 shard。

### 3. runtime extra refresh markers
`Tile.configure_input_refresh()` 和 `_refresh_input_broadcast()` 支持：
- marker -> (full_dim, l2_offset)

供 parallel residual 的 `slot1/slot2` 使用。

## 验证

### 编译
- Pythia-70m 单层程序：`934` 条指令
- 编译成功，无 overlay

### 推理
Prompt: `"The capital of France is"`

PLLU 输出：
- token1: `" the"` (253)
- token2: `" capital"` (5347)
- token3: `" of"` (273)

HF 默认 `use_parallel_residual=True` CPU greedy：
- `[253, 5347, 273]` -> `" the capital of"`

**完全一致**。

### 回归
- **2851 passed**, 0 failed

## 结论

GPT-NeoX / Pythia 现在已支持 **HuggingFace 默认 parallel residual 语义**，
不是通过特例化算子，而是通过：
- 显式前端语义展开
- 现有 data movement op 的正规线性化
- 通用的 full-vector slot + per-PLLU shard restore 基础设施

完成了对原始 HF 语义的稳定编译与推理对齐。
