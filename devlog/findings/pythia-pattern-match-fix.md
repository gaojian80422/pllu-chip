# Pythia-70m Pattern Matcher 调查 (2026-04-02)

## 已修复

### LayerNorm hidden_dim 误推断 (16 → 512)

**根因**: `_try_match_layer_norm` 的窗口搜索（12 op window）将 **RoPE sin/cos truncf ops** (dim=16) 
误包含为 LayerNorm 起始点。`_infer_hidden_dim` 从起始 op 推断维度，得到 16 而非 512。

**修复**:
1. 在窗口搜索中跳过含 `math.sin/cos` 的 op
2. 加入 subf 维度检查 (>= 32)，排除小维度误匹配  
3. 从 subf op (而非起始 op) 推断 hidden_dim
4. 添加时序约束: 第一个 reduction 必须在 subf 之前

## 未解决

### GPT-NeoX Parallel Attention 双 norm 检测

Pythia 架构的 `forward`:
```python
attn_out = attention(input_layernorm(x))      # norm 1
ffn_out  = mlp(post_attention_layernorm(x))    # norm 2（同一个 x）
output = x + attn_out + ffn_out
```

torch-mlir trace 只产出 1 组 LayerNorm linalg 序列（57 个 features 中只有 1 个 subf + rsqrt + 2 reductions）。
第二个 norm 的 linalg ops 可能被 torch 编译器优化/融合，或在 trace 中以不同形式出现。

**影响**: 编译产出的微程序只有 1 个 LayerNorm，FFN 路径接收未归一化数据。
输出 ≈ gamma (≈1.0)，Layer 0 cosine = -0.04。

### LayerNorm Bias (Beta) 未实现

Pythia 的 LayerNorm 有 bias 参数：`y = gamma * norm(x) + beta`。
当前 `_lower_layer_norm` 只实现 `y = gamma * norm(x)`，缺少 beta 加法。
对 Pythia 来说这是次要问题（需先解决双 norm 检测）。
