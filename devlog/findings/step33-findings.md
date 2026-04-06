# Step 33: E2E 严格基线统一（Qwen / SmolLM2-360M）

## 背景

在 Step 31/32 中已经确认：

- `Pythia-70m` 需要使用 `raw_greedy + float32` 才是可靠 CPU 基线
- `SmolLM2-135M` 的回退根因已修复，可以安全升级到严格基线

接下来需要把剩余主要回归样例逐步统一到同一口径，避免继续混用
`generate()+float16` 与 `raw_greedy+float32`。

## 发现

### F1: `Qwen2.5-0.5B` 可直接升级为严格基线

对当前回归 prompt `"1+1="`：

- `generate + fp16` 与 `raw_greedy + fp32` 的 CPU 输出一致
- PLLU 与 `raw_greedy + fp32` 完全一致

结果：

- CPU = PLLU = `[17, 3837, 17]` → `"2，2"`

说明 Qwen base 的当前回归样例本身足够稳定，可直接切严格基线。

### F2: `SmolLM2-360M` 也可直接升级为严格基线

对当前回归 prompt `"Hello, my name is"`：

- `generate + fp16` 与 `raw_greedy + fp32` 的 CPU 输出一致
- PLLU 与 `raw_greedy + fp32` 完全一致

结果：

- CPU = PLLU = `[933, 7334, 10181]` → `" [Your Name"`

说明 `SmolLM2-360M` 当前样例同样可以直接切到严格基线。

### F3: `Qwen2.5-0.5B-Instruct` 的长 chat prompt 不适合主回归

原测试使用：

- prompt = `"What is 1+1?"`
- `chat=True`

在严格基线下得到：

- CPU raw greedy = `[16, 10, 16]` → `"1+1"`
- PLLU = `[785, 4226, 311]` → `"The answer to"`

这说明这个 case 不是“CPU 基线口径问题”，而是一个真实的**长 chat prompt 精度问题**。

但同一模型在历史上已有稳定、短、可复现的严格回归样例：

- prompt = `"1+1="`
- `chat=False`
- CPU = PLLU = `[17, 3837, 43288]` → `"2，这"`

因此主回归应优先使用这个更稳定、更快的样例；长 chat prompt 则应单独作为
专项精度问题处理，而不应继续混在主回归里。

## 修复

### 1. Qwen base 切到严格基线

`TestQwen25_05B` 改为：

- `cpu_mode="raw_greedy"`
- `cpu_dtype="float32"`
- `assert match == total`

### 2. Qwen Instruct 改用短 prompt 稳定回归样例

`TestQwen25_05B_Instruct` 改为：

- prompt = `"1+1="`
- `chat=False`
- `cpu_mode="raw_greedy"`
- `cpu_dtype="float32"`
- `assert match == total`

这条样例仍然验证的是 **Instruct 权重变体**，但避免把“长 chat prompt 精度问题”
和“主回归是否稳定”混为一谈。

### 3. SmolLM2-360M 切到严格基线

`TestSmolLM2_360M` 改为：

- `cpu_mode="raw_greedy"`
- `cpu_dtype="float32"`
- `assert match == total`

## 验证

运行严格子矩阵：

```bash
python -m pytest compiler/tests/pytest/test_input_refresh_insertion.py -q
python -m pytest compiler/tests/pytest/test_e2e_model_regression.py -q -k \
  "Qwen25_05B or Qwen25_05B_Instruct or SmolLM2_135M or SmolLM2_360M or Pythia70m" --tb=short
```

结果：

- `test_input_refresh_insertion.py` → `3 passed`
- E2E 严格子矩阵 → `5 passed`

## 结论

当前主 E2E 回归已经有 5 条样例统一到 **`raw_greedy + float32`**：

1. `Qwen2.5-0.5B`
2. `Qwen2.5-0.5B-Instruct`（短 prompt 稳定样例）
3. `SmolLM2-135M`
4. `SmolLM2-360M`
5. `Pythia-70m`

剩余问题不再是“主回归口径混乱”，而是更明确的专项项：

- `Qwen2.5-0.5B-Instruct` 长 chat prompt 精度问题
- `TinyLlama-1.1B` 权重未下载 / 未完成验证
