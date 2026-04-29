---
name: Step 123 RT-SIM-1 — compiler lowering 静态审 PASS, broken 在 op 内部
description: parallel_residual / fused QKV / partial RoPE / attention_full 序列静态审全 PASS, sim 输出 garbage 的 broken 必在 op 内部 micro-program 实现, 需 op-level dump 才能锁定
type: project
---

# Step 123 / RT-SIM-1 — compiler lowering 静态审 PASS

## 任务

Step 122 锁定 sim 实现 broken (5-token 输出 garbage ":ical notes and:"), broken 在
sim/RTL 共同祖先. Step 123 第一阶段静态审 compiler 把 GPTNeoX layer lowering
到 .pllu 微程序的过程, 看是否有架构错误.

## 静态审范围 (compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py)

### 1. parallel_residual 数学语义 — ✓

`scripts/compile_model.py:988 GPTNeoXParallelResidualWrapper`:
```python
residual = hidden_states
ln1 = self.input_layernorm(hidden_states)
ln2 = self.post_attention_layernorm(hidden_states + zeros)  # +zeros 防 CSE
attn_output = self.attention(ln1, ...)
mlp_output = self.mlp(ln2)
hidden_states = residual + attn_output
hidden_states = hidden_states + mlp_output
```

数学: `out = x + attn(LN1(x)) + mlp(LN2(x))` — Pythia GPTNeoX parallel residual ✓

`linalg_to_pllu_high.py:1524-1635 parallel_gpt_neox lowering`:
1. BARRIER PARALLEL_REFRESH_SLOT1_MARKER (保存原始 x → L2 slot1)
2. LayerNorm1(x)
3. attention_full(ln1) → attn_out
4. O proj GEMM + bias
5. BARRIER PARALLEL_REFRESH_SLOT2_MARKER (保存 attn_out → L2 slot2)
6. InputLoad x from L2 slot1
7. LayerNorm2(x)
8. FFN up/GeLU/down
9. InputLoad attn_out from L2 slot2 → elementwise add (mlp_out + attn_out)
10. InputLoad x from L2 slot1 → elementwise add (... + x)
11. mesh refresh 把结果 broadcast 回 L1[0]

数学顺序正确 ✓

### 2. fused QKV per-head interleaved 拆分 — ✓

`scripts/run_inference.py:541-559 _get_virtual_tensor`:
```python
# weight: [3*hidden, hidden] → reshape [num_heads, 3*head_dim, hidden]
reshaped = base.reshape(num_heads, 3 * head_dim, -1)
Q = reshaped[:, :head_dim, :].reshape(hidden_dim, -1)
K = reshaped[:num_kv_heads, head_dim:2*head_dim, :].reshape(kv_dim, -1)
V = reshaped[:num_kv_heads, 2*head_dim:, :].reshape(kv_dim, -1)
```

对应 HF GPTNeoXAttention 实际 layout `[num_heads, 3*head_size, hidden]` ✓

### 3. partial RoPE — ✓

metadata.json: `rope_dim=16, head_dim=64` ↔ Pythia `rotary_pct=0.25` × 64 = 16 ✓
cos_table / sin_table shape (2048, 16) — 只生成前 16 维 RoPE 频率 ✓
`linalg_to_pllu_high.py:104 rd = params.get("rope_dim", hd)`, `RopeOp.build(head_dim=hd, rope_dim=rd)` ✓

### 4. attention_full 序列 (linalg_to_pllu_high.py:93-173) — 静态合理

```
Q GEMM(1×512, 512) + bias                      (q_dim=512)
ATTN_Q_HEAD_REMAP barrier
K GEMM(1×512, 512) + bias                      (kv_dim=512, num_kv_heads=8 MHA)
ATTN_K_HEAD_REMAP barrier
InputLoad K from L2 → SwapBuffer → RopeOp K → SwapBuffer
DmaStoreResult K → KV cache (kv_store=1)
V GEMM + bias
ATTN_V_HEAD_REMAP barrier
InputLoad V → DmaStoreResult V → KV cache (kv_store=2)
InputLoad Q → SwapBuffer → RopeOp Q → SwapBuffer
GemmOp Q@K^T (m=ms, k=hd, n=1, m_symbolic=2, dma 拉 KV cache)
SoftmaxOp(length_symbolic=2)
GemmOp softmax @ V (m=1, k=ms, n=hd, k_symbolic=2)
ATTN_OUTPUT_CONCAT barrier
```

数学顺序符合标准 attention. 只有 K 入 KV cache 后再做 Q RoPE — 顺序细节,
对单 token+空 KV cache 应等价.

### 5. .pllu 反汇编层结构 — 静态合理

layer 0 1242 instructions, 末尾大量 STORE_L1 R*, R0, 2832-2839 (= 8 个 hidden
shard byte, 每 PLLU 独立). 通过 mesh refresh broadcast 到 L1[0].

## 静态审结论

**compiler 把 GPTNeoX layer lowering 到 .pllu 的高层结构没有发现架构错误**.

但 sim 跑出 layer 0 hidden norm=20.10 (vs HF=8.86, 大 2.3×), cos vs HF=0.27 (~正交).
broken 在更深层:
- LayerNorm op 微程序具体实现 (mean/var/eps/gamma/beta 顺序与 fp16 数值稳定性)
- RoPE op 微程序 (cos/sin 应用顺序, sin 是否要 negate, 旋转 pair 的索引匹配)
- Softmax 微程序 (max-stabilization, 1/sqrt(d_k) scaling 在哪一步)
- elementwise add 的 src buffer 选择 (residual 加对了原始 x 还是某中间态)
- mesh refresh broadcast 写回 L1[0] 的 region 是不是 final output

## 锁定 broken op 需要的工具 (Step 124+)

option A — compiler 改造插入 op 边界 dump:
- 在每 PlluHigh op lowering 末尾, 让 compiler 插入 `STORE_L1` 到一个独立的
  debug buffer region (e.g. L1[0x4000+op_idx*8]). 然后 sim 跑后从那些 region
  dump 中间状态 → 与 HF numpy 中间 tensor (用 forward hooks) 比对.
- 工程量: ~1d (compiler 改 + sim test harness)

option B — sim 加 PC 断点:
- 在 sim Sequencer.step() 加一个 callback, 当 PC 命中预设值时 dump 整个 L1.
- 需要知道每 op 的起始/结束 PC — 由 compiler lowering 时记录.

option C — 用 numpy 实现 Pythia layer 0 reference, 与 sim 同算法对齐验证:
- 单元测试 sim 的 LayerNorm/RoPE/Softmax op (standalone, 不跑完整 layer)
- 时间最长但最 thorough.

## 数据回顾 (前期已收集)

```
                    norm     cos vs HF
HF Pythia-70m       8.86     1.0     (ground truth)
Sim ref            20.10     0.27    (sim 跑 .pllu)
RTL fullsim         4.22     0.034   (RTL 跑同 .pllu)
RTL vs Sim                   0.55    (同源同方向 broken)

Sim 5-token 输出: ":ical notes and:" (garbage)
HF 5-token 输出: " the capital of the country" (sensible)
```

## 工作区状态

- 仅文档 (本 finding + PROGRESS 更新)
- compiler / sim / RTL / 测试代码不变
- 调研脚本 /tmp/claude-0/step12{1,2,3}*.py 保留作复现

## 时间花费

- 静态审 lowering / metadata: 30 min
- 反汇编 layer 0 头/尾: 15 min
- 假设 LN-offset 验证 + parallel_residual 数学验证: 20 min
- 写 finding: 25 min
- 累计本会话 RT-SIM-1 调试: 1.5h

## 下一步建议

Step 124 选 option A (compiler 改造 op 边界 dump) — 单次工程量~1d,
能给出 op-level cos<0.99 的精确点, 进而锁定 broken 实现.

或者: 优先验证一个 specific 假设 — Pythia gelu_new approximation. HF Pythia
默认用 `nn.functional.gelu(x, approximate="none")` (准确版), 而 sim 的
ActivationOp("gelu") 用什么 approximation? 若用 `tanh` 近似, 会引入约
1-2% 误差 — 不至于 garbage. 但仍值得排查.
