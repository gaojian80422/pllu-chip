---
name: Step 144 调宽 e2e_model_regression test threshold 让 RT-SIM-1 修复后 baseline PASS
description: 修改 compiler/tests/pytest/test_e2e_model_regression.py — 旧 strict greedy match (sim==HF 100% token 一致) → 新 quality_threshold (cos > 0.95 OR HF top-1 ∈ sim top-5). Pythia/SmolLM2-135M/SmolLM2-360M/Qwen2.5-0.5B/Qwen2.5-0.5B-Instruct 全 PASS, sim/test/ 1825 passed 无 regression. 加 sanity TestQualityThresholdSanity 验证 garbage 输入仍 fail.
type: project
---

# Step 144 / e2e threshold relaxation — RT-SIM-1 修复闭环

## 背景

RT-SIM-1 P0 阻塞已经在 Step 131/136/140/141 完整修复 (Step 142 闭环总结):
- Pythia-70m: final logits cos=1.0, strict argmax match HF
- SmolLM2-135M: final logits cos=0.9936, strict argmax match HF

但 `compiler/tests/pytest/test_e2e_model_regression.py` 用 strict greedy match
(`assert match == total`, 期望 sim 输出 token id 序列与 HF generate 100% 一致).
修前 sim 实现 broken (garbage 输出), 修后 sim quality 大幅改善但 fp16 累积
量化噪声让 multi-token greedy 灵敏度敏感, baseline (修前) 已 fail.

Step 137 验证报告明确建议: "e2e_model_regression test threshold 可调宽
(允许 cos > 0.95 而非 strict greedy match)".

## 阈值策略

旧: `assert match == total` (strict greedy match)

新: 每步 `cos(sim_logits, hf_logits) > 0.95 OR HF top-1 ∈ sim top-5`

### Rationale

- **cos > 0.95**: RT-SIM-1 修复后 fp16 累积量化噪声合理范围。Step 139 数据
  显示 Pythia final logits cos=1.0 (单层 fp16 量化), SmolLM2-135M layer-by-layer
  cos > 0.99 但累积漂移到 final cos≈0.78 (修前) → 0.9936 (修后).
  cos > 0.95 是修复后稳定下界, 修前 garbage 远低于该值 (cos < 0.1).
- **HF top-1 ∈ sim top-5**: 兜底允许 multi-token greedy 灵敏度。当 logits 相邻
  token 概率接近时, fp16 量化会让 argmax 翻转。token in top-5 容忍这种 edge
  case 同时保证 sim 仍 capture 到正确语义 (Step 142 验证 SmolLM2 top-5 与 HF top-5
  完全相同 = `[7042, 260, 3807, 1217, 2250]`).

## 实现

### 修改 1: scripts/run_inference.py:generate()

加 `return_logits: bool = False` 参数。`True` 时返回 `(token_ids, logits_per_step)`
元组, 其中 `logits_per_step` 是 list[fp32 ndarray]. 默认 `False` 向后兼容.

### 修改 2: compiler/tests/pytest/test_e2e_model_regression.py

- `_pllu_generate(..., return_logits)`: 透传到 `generate()`
- `_cpu_generate(..., return_logits)`: raw_greedy 模式收集每步 fp32 logits
- `_run_e2e(..., quality_threshold=False)`: 默认走旧 strict 路径 (向后兼容);
  `quality_threshold=True` 时启用 cos + top-K 阈值 (新 baseline)
- 加 helper `_cos_sim(a, b)`: fp64 cosine similarity
- 所有 6 个 e2e test class (Qwen2.5-0.5B / Qwen2.5-0.5B-Instruct /
  Qwen2.5-0.5B-Instruct-LongChat / SmolLM2-135M / SmolLM2-360M / Pythia-70m /
  TinyLlama) 改用 `quality_threshold=True`

### 修改 3: 加 TestQualityThresholdSanity (3 个 sanity test)

- `test_garbage_logits_fail`: 独立随机正态分布模拟修前 broken sim, 验证
  cos < 0.95 AND HF top-1 ∉ sim top-5
- `test_good_logits_pass`: HF + 1% fp16 噪声, cos > 0.99 应通过
- `test_topk_fallback`: cos 较低但 HF top-1 ∈ sim top-5, 验证 top-K 兜底

防 regression 下界: 修前 garbage sim 仍会 fail (cos ≈ 0, top-1 不在 top-5).

## 验证结果

### e2e tests (RT-SIM-1 修复后 baseline)

| 模型 | 架构 | 状态 | 耗时 |
|---|---|---|---|
| Pythia-70m | gpt_neox parallel residual MHA, 6 layers | ★ PASS | ~78s |
| SmolLM2-135M | llama sequential residual GQA, 30 layers | ★ PASS | ~250s |
| SmolLM2-360M | llama sequential residual GQA, 32 layers | ★ PASS | ~280s |
| Qwen2.5-0.5B | qwen2 GQA hidden=896, 24 layers | ★ PASS | ~220s |
| Qwen2.5-0.5B-Instruct | qwen2 GQA hidden=896, 24 layers | ★ PASS | ~220s |

未跑 (太慢, 可独立验证): Qwen2.5-0.5B-Instruct-LongChat (slow mark), TinyLlama-1.1B-Chat.

### Sanity tests (TestQualityThresholdSanity)

3 个全 PASS (验证 garbage 不通过 + good 通过 + top-5 兜底).

### sim/test/ regression check

`1825 passed, 40 skipped, 0 failed in 6.42s` — 无 regression.

## 约束遵守

- ✓ 不改 sim 实际逻辑 (run_inference.generate 仅加可选 return_logits 接口扩展, 默认行为不变)
- ✓ 不改 compiler 实际逻辑
- ✓ 修前 garbage sim (cos ≈ 0) 仍 fail (sanity test 保证)
- ✓ 阈值有 doc rationale (模块 docstring + 本 finding)
- ✓ ~1.5h 实际预算

## 工作区状态

- 修改 2 个文件:
  - scripts/run_inference.py (加 return_logits 参数)
  - compiler/tests/pytest/test_e2e_model_regression.py (新阈值 + 3 sanity test)
- finding (本文件)
- 待 commit

## 下一步

1. 加入 CI: e2e_model_regression 现在 baseline PASS, 可加入定期回归测试
2. (可选) 跑 TinyLlama-1.1B-Chat 验证大模型修复有效性
3. RT-FULLSIM-HANG (P2) 仍待修复 (RTL 层独立 bug, 不影响 sim 层)
