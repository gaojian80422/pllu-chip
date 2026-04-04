# Step 23: Pythia 子程序签名 + LayerNorm bias + eps 元数据化

## 发现

### F1: 子程序签名不匹配根因 — 同名 sub_id 不同布局

`_lower_layer_norm` 分为两阶段：mean 路径 (`l2_reduce_sum`) 和 rms 路径 (`l2_reduce_sum`)。两者复用同一 `sub.id`，但 rms 路径在 `scalar_slot` 之前多排了 5 个常量 slot（`const_pre_square_slot` 等），导致 `_emit_global_scalar_reduce` 内部的 `StoreL1Op` / `LoadImmOp` / `LoadImm16Op` 的 `imm` 值不同。

子程序提取 pass 对 `sub.id` 相同的区域做逐指令签名比较（含所有非 `sub.*` 属性），`imm` 差异直接判定不一致，提取跳过。

### F2: LayerNorm bias (beta) 缺失

`LayerNormOp` 无 `has_bias` 属性，前端匹配 `_consume_rms_norm_tail` 会吃掉 beta 的 `addf`，但信息不传递到 high-level op。lowering 只做 gamma 乘法，缺少 beta 加法。Pythia (GPT-NeoX) 的 LayerNorm 包含 bias。

### F3: final_norm eps 硬编码

`run_inference.py` 第 1290 行 RMSNorm 用 `1e-6`、第 1287 行 LayerNorm 用 `1e-5`，但不同模型的 eps 不同（Qwen=1e-6, Llama/SmolLM2=1e-5, GPT-NeoX=1e-5）。`metadata.json` 无 eps 字段。

## 修复

### 子程序签名: 拆分 sub_id

给 `_emit_global_scalar_reduce` 加 `sub_id` 参数。mean 路径传 `"l2_reduce_sum_mean"`，rms 路径保持 `"l2_reduce_sum"`。两者各自在同类区域间签名一致，可独立提取。

### LayerNorm bias

1. `pllu_high.py`: `LayerNormOp.build()` 新增 `has_bias` 属性
2. `linalg_to_pllu_high.py`: `_try_match_layer_norm` 检测 tail 中的 `addf`（beta 标志），返回三元组 `(len, hidden_dim, has_beta)`
3. `op_lowering.py`: `_lower_layer_norm` 末尾条件执行 beta DMA + VEC ADD，复用 `BIAS_OFFSET_BASE` slot
4. `compile_model.py`: `_bias_names_for_model` gpt_neox 追加 `input_layernorm.bias` / `post_attention_layernorm.bias`

### eps 元数据化

1. `compile_model.py`: 从 HF config 读取 `rms_norm_eps` / `layer_norm_eps` / `layer_norm_epsilon`，写入 `metadata["norm_eps"]`
2. `run_inference.py`: 两处硬编码替换为 `model["meta"].get("norm_eps", 1e-6)`

## 验证

- 核心编译器测试: 389 passed, 0 failed
- sim 测试: 1787 passed, 0 failed
- SmolLM2-135M E2E: 7/7 prompt 首 token 与 CPU 一致
