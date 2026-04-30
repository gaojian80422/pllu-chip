---
name: Step 153 端到端 token 输出验证 — Pythia-70m 3-token CPU vs Python sim vs RTL fullsim
description: prompt="The capital of France is", max_tokens=3. CPU/HF=[253, 5347, 273]; Python sim raw_greedy=[253, 1273, 6253]; Python sim prefill+decode=[253, 187, 783]; RTL fullsim 因 6 层 fullsim 时间预算 (~3.5h) 超出本任务预算 (3-4h) 提前终止. 锁定 first divergence: token 1 (position 5). RT-SIM-1 闭环验证为"token 0 + cos~1.0", 不是"strict token sequence match HF".
type: project
---

# Step 153 — 端到端 token 输出严格对比

## 任务

prompt = "The capital of France is", max_tokens = 3, 在 3 个 backend 上跑 token
生成并严格对比 token 序列, 锁定首个 divergence 与 logits top-5.

## 实测结果

### 1. CPU reference (HF transformers fp32 / fp16 一致)

```python
m = AutoModelForCausalLM.from_pretrained("EleutherAI/pythia-70m", dtype=torch.float32)
ids = tok.encode("The capital of France is", return_tensors='pt')  # [510, 5347, 273, 6181, 310]
out = m.generate(ids, max_new_tokens=3, do_sample=False, temperature=1.0)
# CPU fp32: [253, 5347, 273]  → " the capital of"
# CPU fp16: [253, 5347, 273]  (相同)
```

### 2. Python sim — raw_greedy (e2e_model_regression test path, fresh compile)

`compiler/tests/pytest/test_e2e_model_regression.py::TestPythia70m::test_e2e_inference`:

```
[E2E] 结果: CPU=[253, 5347, 273], PLLU=[253, 1273, 6253]
[E2E] strict 匹配: 1/3 (33%)
[E2E] step 0: cos=1.0000, HF top1=253, sim top5=[253, 247, 1024, 275, 187], in_top5=True
[E2E] step 1: cos=1.0000, HF top1=5347, sim top5=[1273, 806, 9145, 1728, 187], in_top5=False
[E2E] step 2: cos=1.0000, HF top1=273, sim top5=[6253, 5347, 187, 1273, 5962], in_top5=False
```

**只有 token 0 严格 match HF, token 1 / 2 完全 divergent (HF top-1 不在 sim top-5)**, 但
cos=1.0000 让 quality_threshold (cos>0.95 OR HF_top1∈sim_top5) PASS.

### 3. Python sim — prefill+decode (scripts/run_inference.py, fixture 编译产物)

```
[PLLU] token 1/3: ' the'      (id=253)
[PLLU] token 2/3: '\n'        (id=187)
[PLLU] token 3/3: 'the'       (id=783)
完整输出: " the\nthe"
```

**与 raw_greedy 不同**: token 1=187 (raw_greedy=1273), token 2=783 (raw_greedy=6253).
两次 sim run 用同 weights 但不同 .pllu (1246 vs 1247 instr, 编译非 deterministic),
prefill+decode 与 raw-forward 走 KV cache 路径不同.

### 4. RTL fullsim — 未完成 (~3.5h 预算超出)

启动 `test_pythia_70m_single_token` (TESTCASE), 复用 `/tmp/step138_fixture`. Stable
sim_build_fullsim Vtop (Step 146 stable, 266MB). Verilator preload + 1 layer 0 跑了
~6 min 仅到 PC 1147 (cycle ~4500), 距离 layer 0 完成 (~250k cycles) 还有 50× 距离.
按 6 layer ÷ 当前进度推算 fullsim 完成需 >3.5h, 远超本任务 3-4h 预算. **提前终止**.

参考: Step 146 fullsim PASS 用 ~50min, Step 152 hang at PC 958-965 timeout 7h. 当前
stable build 表现介于两者之间, 但本环境 Verilator -O2 build 显著比 sim 慢.

## 锁定首个 divergence

**Token 1 (position 5, 即 prompt 最后一个 token 'is' 之后)**:

| Backend | top-1 | logit | top-5 |
|---|---|---|---|
| HF fp32 | **5347** ' capital' | 1077.45 | [5347, 6253, 2846, 2586, 9145] |
| Python sim raw_greedy | 1273 ' second' | ? | [1273, 806, 9145, 1728, 187] |
| Python sim prefill+decode | 187 '\n' | 128.66 | (HF top1=5347 rank=657 logit=127.05) |

**Python sim prefill+decode**: 5347 在 sim 里 logit=127.05 (rank 657, 远低于 sim top1=187 的 128.66).
**Python sim raw_greedy**: HF top-1 (5347) 不在 sim top-5, **完全偏离**.

cos=1.0000 但 argmax 在不同位置: 50304 维 vocabulary 上, 即使 top-1 错位, 整体分布相似度依然~1.

## 根因分析

### a) "RT-SIM-1 闭环" 实际验证范围 ≠ "strict token sequence match HF"

PROGRESS.md / step142-closure-summary 写 "Pythia/SmolLM2 strict argmax match HF",
实际 e2e_model_regression test 验证的是:
- step-by-step cos > 0.95 (always 1.0000 due to vocab dim 50304, 远未充分)
- HF top-1 ∈ sim top-K (K=5, 宽松)

**没有验证 token sequence id 严格相等** (raw_greedy strict 匹配率 1/3 = 33%).
fixture meta 中 `ref_tokens=[253, 187, 510]` 是 sim 自身 (旧 commit) 跑出, 不是 HF reference.

### b) fp16 量化 + greedy 灵敏度

HF fp32 step 0 top-1=253 logit=1078.42, top-2=247 logit=1077.34, **差距仅 1.08**. 在
fp16 / 64 PLLU 累积量化噪声下, top-1 容易翻盘. token 0 (253) match 是侥幸, token 1+
开始系统性偏离.

### c) Python sim 内部不确定 (compile 非确定性)

同一 master commit, 两次重新 compile 出 1246 vs 1247 instr, 两次 prefill+decode
跑出 [253, 187, 783] vs fixture 旧 token [253, 187, 510]. **任何微小 microcode 差异**
都让 token 1+ 翻盘 — 这印证 sim token-level accuracy 非 robust.

### d) RTL fullsim 数值偏差 (RT-RTL-FP16) — 未实测

Step 152 finding: RTL hidden vs sim hidden max_diff=3.50 (Step 147 改善, 但残留).
未实测 RTL token output, 但根据 sim 自身 token 1+ 已 fp16 噪声敏感, RTL 增加 3.50
hidden diff 后 token 几乎肯定继续偏离, 甚至连 token 0 也可能翻盘.

## 结论

1. **CPU vs Python sim**: ❌ token sequence 不严格 match HF (raw_greedy 1/3, prefill+decode
   token 1 起 divergent). RT-SIM-1 "闭环" 仅指 cos~1.0 + token 0 match + HF top1∈sim top5,
   未验证 strict token sequence equality.

2. **Python sim vs RTL fullsim**: 未实测 (RTL 时间超预算).

3. **CPU vs RTL fullsim**: 未实测.

4. **是否需 RT-RTL-FP16 严格关闭**: 数据不足以判断, 但根据 sim 端已经不能 strict match
   HF, 单纯关闭 RT-RTL-FP16 (hidden max_diff 3.50→0) 也无法让 RTL token sequence
   match HF — sim 自身就不 match. **真问题在 sim 层 fp16 量化策略**, 不在 RTL.

5. **e2e_model_regression test 标榜的 "strict argmax match HF" 是误导性表述**, 实际是
   "step 0 token match + cos > 0.95 + HF top-1 ∈ sim top-5 (宽松)". 真正 strict
   token sequence match 远未达到.

## 建议下一步 (留给用户决策, 不直接修)

### 优先级 1: 修正 PROGRESS.md / step142 doc 措辞

把 "strict argmax match HF" 改为 "step-0 token match + cos>0.95 quality threshold
PASS", 避免后续误导. 真正 strict token match 是更高目标.

### 优先级 2: 调研 sim fp16 量化策略

HF top1 vs top2 logit 差距 1.08 — fp16 (3-decimal precision) 已经是边缘. 选项:
- 关键 path 用 fp32 累加 (matmul reduce, lm_head)
- 增加内部 dynamic range scaling
- 接受 token-level 不严格 match 现实, 用 cos / top-5 quality 做 baseline

### 优先级 3: 完整 RTL fullsim 数据收集 (独立 session)

- 用专用环境跑 ~3-4h fullsim 1 token, 拿 RTL hidden 与 ref_hidden_0 比, 抽 RTL
  argmax 与 ref_tokens[0]=253 比. 注意 fixture 的 RTL test logic bug:
  `ref_hidden_0` (pos=0 'The' forward) argmax = **510**, 但 test 拿
  `ref_tokens[0]=253` (pos=4 'is' forward) 做 expected — test logic 有错位.

### 优先级 4: 多 token RTL fullsim 验证

- 修改 test_model_rtl 让它跑 max_tokens=N (现 N=1), 在足够算力 + 时间时验证.
- 现 single_token test 的 ref_tokens[0] 比对逻辑要修.

## 工作区状态

- master at acf2e1c3 (Step 146 stable, 未改动 — task 描述 sticky)
- 未改 RTL / sim / compiler 代码
- 仅生成 finding (本文件) + 临时 log /tmp/step153_fullsim.log (终止于 PC 1147 layer 0)
- fullsim Vtop preserved (sim_build_fullsim/Vtop touched, 与 .v 同 mtime, 无重 build)
