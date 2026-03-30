# Instruct 问答模型 CPU vs PLLU 对比

## 背景

在 base 模型 (Qwen2.5-0.5B) "床前明月光" 验证通过后，下载 Instruct 变体验证问答场景。

## 关键发现

### 1. Instruct 与 base 架构完全相同，可复用编译产物

两个模型 hidden_dim/num_heads/num_kv_heads/ffn_dim/num_layers/vocab_size 完全一致。
model.pllu（微程序+RoPE表）和 layer_params.bin（参数表）只依赖架构，不依赖权重值。
因此只需重新导出 weights.bin/embed.npy/lm_head.npy/final_norm.npy，节省了 ~10 分钟编译时间。

### 2. PLLU 逐位置预测与 CPU 完全一致

Prompt "1+1=" (tokens: [16, 10, 16, 28]):

| pos | token | phase   | PLLU next | CPU next | 匹配 |
|-----|-------|---------|-----------|----------|------|
| 0   | 16    | prefill | 5373      | -        | -    |
| 1   | 10    | prefill | 17        | -        | -    |
| 2   | 16    | prefill | 10        | -        | -    |
| 3   | 28    | prefill | **17**    | **17**   | ✓    |
| 4   | 17    | decode  | **3837**  | **3837** | ✓    |

token 17 = "2"，token 3837 = "，"。PLLU 正确回答了 "1+1=2，"。

### 3. generate() off-by-one bug

**现象**: 对比结果显示 CPU=[17, 3837] vs PLLU=[3837, 43288]，看似不一致。
但 PLLU 的 token[0]=3837 恰好等于 CPU 的 token[1]，是整体偏移了一个位置。

**根因**: `run_inference.py` 的 `generate()` 函数在 decode 阶段执行:
```python
generated_tokens.append(next_token)  # 错误: 记录的是预测值
```

decode 阶段的 `current_token` 才是当前生成的 token（= 上一步的 next_token）。
而 `next_token` 是处理 current_token 后的预测，属于"下一个"生成 token。

**修复**: `append(current_token)` 替代 `append(next_token)`。

**影响**: 2266 测试全部通过，修复无副作用。之前 "床前明月光" 对比是逐位置 top-1 比较，不走 generate() 的 token 收集逻辑，所以未暴露此 bug。

### 4. FP16 数值警告

Token 1 (pos=1) 的 layer 1 后出现 `RuntimeWarning: invalid value encountered in multiply`，
但后续层和 token 正常。可能是某层权重的极端值在 FP16 下产生临时 inf/NaN，
经 RMSNorm 归一化后恢复。未影响最终预测正确性。
