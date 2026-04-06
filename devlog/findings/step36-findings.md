# Step 36: Qwen2.5 RoPE base 传递缺失 — 长 chat 精度问题根因

## 背景

在 Step 33 之后，主 E2E 严格回归已经统一到：

- `Qwen2.5-0.5B`
- `Qwen2.5-0.5B-Instruct`（短 prompt）
- `SmolLM2-135M`
- `SmolLM2-360M`
- `Pythia-70m`

但 `Qwen2.5-0.5B-Instruct` 的长 chat prompt
`"What is 1+1?"` 仍然失败：

- CPU raw greedy = `"1+1"`
- PLLU = `"The answer to"`

## 关键发现

### F1: 早期 layer 内人工 CPU 重放存在方法学错误

此前若干 layer 内对比脚本里直接调用：

```python
layer.self_attn(..., attention_mask=None)
```

这对长序列是不成立的，因为缺少 causal mask。  
因此基于那组“手工逐层重放”的 layer1/layer3 子步骤结论不可信。

之后统一改成两种可靠参考：

1. `model(..., output_hidden_states=True)` 获取真实 per-layer hidden
2. 在单层内部需要手算时，从真实 layer input 出发再补 causal attention

### F2: 真实 per-layer 输出对比显示误差是渐进累积，不是结构性崩坏

用真实 CPU `hidden_states` 重新做 per-layer 对比后，最后一个 prompt token 的
layer output cosine 为：

- layer0: `0.9938`
- layer1: `0.9749`
- layer2: `0.9619`
- layer3: `0.9332`
- ...
- layer22: `0.9879`
- layer23: `0.9326`

说明这条问题更像是长序列下某个位置相关数值路径持续引入偏差，而不是单层结构完全错误。

### F3: 直接比对 `.pllu` 中的 RoPE 表后，发现表本身就错了

对 `Qwen2.5-0.5B-Instruct` 编译产物中嵌入的 `cos/sin` 表做对照：

- 位置 `pos=25`
- `rope_dim=64`

修复前：

- `cos max_abs ≈ 1.905`
- `sin max_abs ≈ 1.963`

并且 HF 明确表现出：

- 前半维与后半维相同（重复语义正确）
- 但具体频率与 `.pllu` 表完全不一致

### F4: 根因是 `compile_model.py` 没把 `rope_theta` 传给 `generate_rope_tables()`

`Qwen2.5` 配置中的 RoPE base 是 `1e6`，但 `scripts/compile_model.py` 原实现里：

- 会把 `rope_theta` 记进 `metadata.json`
- **却在真正生成 `cos/sin` 表时仍使用 `generate_rope_tables()` 的默认 `base=10000`**

这就解释了现象：

- 短 prompt / 小 position 下误差有限，主回归不一定暴露
- 长 chat prompt / position≈25 时角度显著偏离
- attention 输出和最终 top-1 排名逐层漂移

## 修复

### 1. 在 `scripts/compile_model.py` 中提取通用 RoPE base

新增：

- `_extract_rope_base(config)`

提取顺序：

1. `config.rope_parameters["rope_theta"]`
2. `config.rope_theta`
3. `config.rope_scaling["rope_theta"]`
4. 默认 `10000.0`

### 2. 编译时生成 RoPE 表改为使用真实 base

新增：

- `_generate_model_rope_tables(config, max_seq_len, head_dim, rope_dim)`

并让 `compile_hf()` 用它替代直接调用 `generate_rope_tables(...)`。

### 3. metadata 统一写入真实 `rope_theta`

不再只在 `rope_parameters` 存在时条件记录，而是统一：

- `metadata["rope_theta"] = _extract_rope_base(config)`

### 4. 增加自动化回归

新增 `compiler/tests/pytest/test_compile_model_helpers.py`，覆盖：

- `rope_parameters` 优先级
- `rope_theta` fallback
- 默认 `10000`
- `_generate_model_rope_tables()` 必须把提取出的 `base` 传给 `generate_rope_tables()`

另外在 `test_e2e_model_regression.py` 中新增：

- `TestQwen25_05B_Instruct_LongChat`
- 标记 `@pytest.mark.slow`
- prompt=`"What is 1+1?"`, `chat=True`
- CPU 基线 = `raw_greedy + float32`

## 验证

### RoPE 表对齐

修复后重新编译 Qwen2.5-Instruct，对 `pos=25` 的 RoPE 表对照 HF：

- `cos max_abs ≈ 2.36e-4`
- `sin max_abs ≈ 2.21e-4`

表已与 HF 对齐到 FP16 精度范围内。

### 长 chat 严格 E2E

重新运行：

```bash
_run_e2e(
    "Qwen/Qwen2.5-0.5B-Instruct",
    "What is 1+1?",
    3,
    chat=True,
    cpu_mode="raw_greedy",
    cpu_dtype="float32",
)
```

结果：

- CPU = `[16, 10, 16]` → `"1+1"`
- PLLU = `[16, 10, 16]` → `"1+1"`
- `3/3 token` 完全一致

### 单元测试

- `python -m pytest compiler/tests/pytest/test_compile_model_helpers.py -q` → `4 passed`

## 结论

`Qwen2.5-0.5B-Instruct` 长 chat prompt 的问题主根因已经确认并修复：

> **编译期 RoPE 表生成没有使用模型真实的 `rope_theta`，Qwen2.5 被错误地按 `10000` base 预计算。**

这是一个通用编译器 bug，不是模型特判。

修复后：

1. Qwen 长 chat strict E2E 已恢复
2. 短 prompt 主回归继续保持快速稳定
3. 长 chat case 也已作为 `slow` 回归固化，防止 `rope_theta` 再次漏传
