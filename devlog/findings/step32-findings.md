# Step 32: SmolLM2-135M 回退根因 — `ActivationOp(result_in_scratch)` 被错误 refresh

## 背景

在 Step 31 把 `Pythia-70m` 的 E2E 回归切到 `raw_greedy + float32` 后，
重新检查 `SmolLM2-135M` 时发现它并不是“旧基线口径不一致”这么简单，而是
当前实现真的已经回退：

- `"Hello"`：CPU = `,`，PLLU = `" fail"`
- `"The capital of France is"`：CPU = `" Paris"`，PLLU = `U+FFFD` (`id=244`)

说明问题已影响到最基础的 Llama/SmolLM2 FFN 路径。

## 发现

### F1: attention 整段其实是好的，首个真实偏差点在 FFN

用 `scripts/debug_smollm2_barriers.py` 对 `Hello` 的 Layer 0 做逐 barrier 抓取后，
得到：

- `attn_q_proj` / `attn_k_proj` / `attn_v_proj`：和 CPU `cos=1.0`
- `refresh_dim576_#1`（after O_proj + residual）：和 CPU `cos=0.999997`
- `refresh_dim576_#2`（normed2）：和 CPU `cos=0.999993`

也就是说：

- RMSNorm1 正常
- attention remap / RoPE / KV / O projection 正常
- residual add 正常
- RMSNorm2 正常

真正开始坏的是 FFN 段：

- 第一个 `refresh_dim1536` 取到的向量值域约 `[0.30, 0.97]`
- 这不像 `gate_proj` / `up_proj`，却非常像 `gate(x)`（sigmoid/gelu_gate）
- 后续 `refresh_dim1536` 和最终 `refresh_dim576` 全部崩坏

### F2: `ActivationOp(result_in_scratch=1)` 后的 refresh barrier 语义错误

`SwiGLU/GEGLU` lowering 中：

1. output 区原本存放 `gate_proj(x)`
2. `ActivationOp` 会把 `x * gate(x)` 写到 **scratch**
3. output 区只留下 `gate(x)`，不是激活的最终语义结果

但 `input_refresh_insertion_pass` 在高维 `ActivationOp` 后无条件插入 refresh，
于是 runtime 会把 **output 区的 `gate(x)`** gather 到 L2。

这会污染后续仍需消费“原 full-input”的 `gemm`，具体在 `SwiGLU` 中表现为：

- `up_proj` 本应读取 `normed2`
- 实际却从被 activation refresh 覆盖的 L2 replica 中读到了错误数据
- 最终导致 `ffn_mid`、`down_proj`、layer output 全面失真

这正好解释了 barrier 观测：

- 第一个 `refresh_dim1536` 看起来像 `gate(x)`，不是 `gate_proj` / `up_proj`
- attention 路径完全正常，但 FFN 从 activation 之后立刻崩掉

### F3: 这是通用 pass 级缺陷，不是 SmolLM2 特判

问题的判断条件不是“是不是 SmolLM2/Llama”，而是：

- `ActivationOp`
- 向量较大（会触发 refresh）
- 且 `result_in_scratch=1`

因此正规修复点应放在 `input_refresh_insertion_pass`：

- 只有当 activation 的**语义结果确实落在 output 区**时，才允许插 refresh barrier
- 若结果留在 scratch，则必须跳过该 refresh

## 修复

### 1. `input_refresh_insertion_pass` 跳过 `result_in_scratch=1` 的 ActivationOp

修改 `compiler/python/pllu_compiler/passes/input_refresh_insertion.py`：

- 对 `ActivationOp` 检查 `result_in_scratch`
- 若为 `1`，直接返回 `0`，不插 refresh barrier

这样：

- standalone GELU 等“结果写回 output”的激活仍保持原行为
- SwiGLU/GEGLU 这种“结果留在 scratch”的激活不会再污染 L2 full-input replica

### 2. 增加 pass 级回归测试

新增 `compiler/tests/pytest/test_input_refresh_insertion.py`：

- activation 结果在 output 区时，应插 barrier
- activation 结果在 scratch 时，不应插 barrier
- 高维 `elementwise mul` 仍应插 barrier

### 3. 把 SmolLM2-135M E2E 切到严格基线

`test_e2e_model_regression.py` 中的 `SmolLM2-135M` 用例改为：

- `cpu_mode="raw_greedy"`
- `cpu_dtype="float32"`
- 断言 `match == total`

这使它与 PLLU 的实际采样语义严格同构，也避免继续依赖旧的松散口径。

## 验证

### 轻量验证

- `python -m pytest compiler/tests/pytest/test_input_refresh_insertion.py -q` → `3 passed`

### 行为恢复

重新编译后：

- `"Hello"` → PLLU = CPU = `,`
- `"The capital of France is"` → PLLU = CPU = `" Paris"`

### 严格 E2E

- `python -m pytest compiler/tests/pytest/test_e2e_model_regression.py -q -k "SmolLM2_135M or Pythia70m" --tb=short`
  - `TestSmolLM2_135M` → passed
  - `TestPythia70m` → passed

并且对 `SmolLM2-135M` 的 `3 token` raw greedy 对照验证：

- PLLU: `[7042, 30, 7042]` → `" Paris. Paris"`
- CPU:  `[7042, 30, 7042]` → `" Paris. Paris"`

## 结论

这次回退的根因不是数值精度，也不是 attention，而是一个 **refresh barrier 语义判定错误**：

> `ActivationOp(result_in_scratch=1)` 后把 output 区当作“最终语义结果”去 gather，
> 破坏了后续 Gemm 需要读取的 full-input replica。

修复后：

1. `SmolLM2-135M` 的 Llama/FFN 主路径恢复
2. `SmolLM2-135M` E2E 现在可以安全升级为严格 `raw_greedy + float32`
3. `Pythia` 严格 E2E 仍保持通过，说明修复没有破坏非 gated FFN 路径
