# Step 41: 新提示词短回归 — 5/6 模型严格对齐，TinyLlama 非 chat 短 prompt 失配

## 目标

对当前已验证模型矩阵补充一轮**未在现有回归中出现过的新 prompt**，并同时检查：

1. CPU raw greedy 结果是否合理
2. PLLU 是否与 CPU token 级严格一致

为控制 wall time，本轮统一采用**短 prompt + 短 decode**，避免 chat template 带来的超长 prompt token。

## 结果汇总

### 严格对齐通过

1. `Qwen/Qwen2.5-0.5B`
   - prompt: `primary color:`
   - CPU = PLLU = ` red`
   - 判断：合理，属于简单 completion/cloze

2. `Qwen/Qwen2.5-0.5B-Instruct`
   - prompt: `2+3=`
   - CPU = PLLU = `5`
   - 判断：合理，简单算术正确

3. `HuggingFaceTB/SmolLM2-135M-Instruct`
   - prompt: `the sky is`
   - CPU = PLLU = ` a canvas`
   - 判断：不是事实题，但语义自然、可接受

4. `HuggingFaceTB/SmolLM2-360M-Instruct`
   - prompt: `largest planet:`
   - CPU = PLLU = ` Jupiter`
   - 判断：合理，事实 completion 正确

5. `EleutherAI/pythia-70m`
   - prompt: `hello my`
   - CPU = PLLU = ` name is`
   - 判断：合理，短 continuation 自然

### 发现失配

6. `TinyLlama/TinyLlama-1.1B-Chat-v1.0`
   - prompt: `largest planet:`
   - CPU = `Jupiter`
   - PLLU = `\n\n`
   - 判断：CPU 结果合理，PLLU 明显失配

## 结论

- 当前主线在**5/6 模型的新短 prompt 回归**上保持严格 CPU 对齐。
- `TinyLlama-1.1B-Chat` 在**非 chat、短 raw prompt** 上仍存在正确性缺口。
- 该现象与此前已通过的 `TinyLlama` 长 chat prompt 回归不同，说明问题更像是：
  - prompt 形态相关路径未完全覆盖，或
  - chat 模型在 raw prompt 模式下仍存在特定 dataflow / sampling 偏差。

## 后续建议

1. 先复现第二个 `TinyLlama` raw short prompt，确认这是否是单点 prompt 还是模式级问题。
2. 若 raw prompt 需要正式支持，应把 `TinyLlama` raw short prompt 纳入回归矩阵。
