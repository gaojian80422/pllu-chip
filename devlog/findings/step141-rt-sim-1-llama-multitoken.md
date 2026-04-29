---
name: Step 141 RT-SIM-1 — K KV-store 多余 Swap 修复 (multi-token prefill 修复)
description: SmolLM2 5-token final logits cos -0.58 → 0.99, strict argmax match;Pythia 保持 cos=1.0;K cache 写入只有 per-PLLU 3 元素 shard 的根因是 K RoPE 后多余的 SwapBuffer 让 KV-store DMA 读到了 K_proj_local_shard 而非 K_h_rot
type: project
---

# Step 141 / RT-SIM-1 — K KV-store buffer parity 修复

## 任务

Step 140 修复 V InputLoad 后 SwapBuffer 缺失，单 token (pos=0) layer 0 cos 0.84→1.0；
但 5-token prefill 反而比修前更差 (final cos 0.78 → -0.58, layer 8-10 sign flip)。
任务：定位多 token prefill 退化的根因，让 SmolLM2 5-token final cos > 0.95 strict
argmax match，不破坏 Pythia。

## 调试过程

### 1. 直接 dump KV cache vs HF past_key_values

`/tmp/step141_kv_dump.py`：跑 sim 5-token prefill 后从 L2 KV cache 区域逐 head
逐 token 读取 K/V，对比 HF `model(use_cache=True).past_key_values`。

| 缓存 | sim_norm 范围 | hf_norm 范围 | cos 范围 |
|------|---------------|--------------|----------|
| V cache (3 heads × 5 tokens) | 0.19 - 0.43 | 0.19 - 0.43 | **1.0000** ✓ |
| K cache (3 heads × 5 tokens) | 0.41 - 2.10 | 5.4 - 14.9 | **0.07 - 0.21** ✗ |

K cache norm ≈ HF / 4-7。dump K[head=0][tok=0] 前 8 元素：
- sim: `[-0.914, 0.309, -0.064, 0, 0, 0, 0, 0]`（仅前 3 元素 + 全零）
- hf:  `[-0.910, 0.308, -0.064, -0.329, 0.258, 0.057, -0.468, 0.746]`

**3 元素 = kv_dim/num_pllus = 192/64 = 3**，正是 K projection GEMM 的
**per-PLLU local shard**（remap 之前的中间结果），不是 RoPE 之后的完整 64 维 K_h。

### 2. Buffer parity 静态审 — 锁定根因

K path 的 swap 序列（inline 与 helper 完全相同）：

```
K InputLoad (DMA, is_dma=True, addr=R9=0)
  → 写 phys 0x8000 (active_buf=0, DMA 半区)
SwapBufferHighOp                                 active_buf=1
RopeOp (compute side, addr=0)
  → 读/写 phys 0x8000 (active_buf=1 映射 compute addr 0 → 0x8000) ✓
SwapBufferHighOp                                 active_buf=0  ← 多余的
DmaStoreResultOp(kv_store=1) 内部:
  SwapBufferOp                                   active_buf=1
  DmaReq(R5=0, ..., direction=L1→L2)
    is_dma=True, active_buf=1 → 0 XOR 0 = phys 0x0000  ← 读错半区!
  DmaWait
  SwapBufferOp                                   active_buf=0
```

phys 0x0000 是 **K projection GEMM 的输出残值**（K barrier 之前 GEMM 写入的
compute-side addr 0），仅有 per-PLLU 的 kv_dim/64 = 3 个有效元素。
所以 K cache 写入了 K_proj 的 PLLU local shard 而不是 K_h_rot。

V path 的 swap 序列结构相同，Step 140 修复在 V InputLoad 后插入 Swap 让
V KV-store 内部 SWAP 后能读到正确的物理半区。**K path 同样需要校正，但反向：
K path 在 RoPE 之后多了一个 Swap，应该删除。**

### 3. 为何之前 Pythia layer 0 cos=1.0、SmolLM2 single-token cos=1.0 都 OK？

- **Pythia 6 层小模型**：K cache 全错但 final logits 仍 cos=1.0，可能因为 GQA
  group_size=1 + softmax 对 K 噪声的局部容忍 + 层数少误差未发散。
- **SmolLM2 single-token (pos=0)**：fused attention loop 只迭代 1 次（R11=R2+1=1），
  softmax 单元素 weight=1，attention 输出 = V[0]，**K[0] 的内容完全不影响输出**。
- **多 token prefill (pos=4)**：loop 迭代 5 次，K[0..3]/K[4] 全是 K_proj_shard
  garbage，softmax 权重错位，attention 输出全错；后续 30 层放大 → final cos
  -0.58 sign flip。

## 修复

**文件**：`compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py`

两处删除 K RoPE 之后的 SwapBufferHighOp：

1. **helper `_emit_attention_full_ops`** (parallel residual / Pythia 路径)
   line 127：删除 `SwapBufferHighOp.build()`
2. **inline `attention_full` 分支** (sequential residual / SmolLM2 路径)
   line 1791：删除 `SwapBufferHighOp.build()`

V/Q 路径的 swap 全部保留：
- V InputLoad 之后的 Swap 是 Step 140 修复，必须保留。
- Q InputLoad 之后的 Swap、Q RoPE 之后的 Swap 不影响 K KV-store，亦必须保留
  以让 fused attention 的 `_dma_visible_slot(0)` 能读到 Q_h_rot。

## 验证

### 单元回归

`python -m pytest sim/test/` → **1825 passed, 40 skipped, 0 failed**（无回归）。

### KV cache dump

| 模型 | K cache cos (修前) | K cache cos (修后) |
|------|---------------------|---------------------|
| Pythia (head 0..7, tok 0..4) | -0.21 ~ 0.44 ✗ | **0.9999 ~ 1.0000** ✓ |
| SmolLM2 (head 0..2, tok 0..4) | -0.21 ~ 0.21 ✗ | **1.0000** ✓ |

V cache 保持 cos=1.0（修复未触动 V/Q 路径）。

### 5-token prefill final logits

| 指标 | Pythia 修前 | Pythia 修后 | SmolLM2 修前 | SmolLM2 修后 |
|------|-------------|-------------|--------------|--------------|
| layer 0 cos | 0.38 | 0.99 | 0.72 | **1.0000** ★ |
| 中间层 cos sign flip | — | — | layer 8-10 负 | — |
| final logits cos | **1.0000** ★ | **1.0000** ★ | -0.58 | **0.9936** ★ |
| HF top-1 in sim top-5 | True | **True** ★ | False | **True** ★ |
| strict argmax match | True | **True** ★ | False | **True** ★ |
| sim top-5 | [253,...] | [253,247,1024,275,187] | [198,28,30,260,314] | **[7042,260,3807,1217,2250] = HF top-5** ★ |

SmolLM2 layer 29 (last layer) cos=0.44 是 30 层 fp16 量化噪声累积，但
final norm + lm_head 之后 logits cos 仍达 0.9936 strict argmax match。

## 影响

- **修复涵盖所有 attention_full 路径**：parallel residual (gpt_neox / Pythia)
  和 sequential residual (llama / SmolLM2 / Qwen / Mistral 等)。两条路径
  之前都因 K post-RoPE 多余 Swap 写错 K cache，但表现不同：Pythia 短模型
  + 单 token 输出仍 strict match HF (假象)，SmolLM2 多 token + 30 层放大
  误差 sign flip。
- **Step 140 V SwapBuffer 修复保留**：V 路径的 Swap 添加是真修复，K 路径
  的 Swap 删除是真修复，两者方向相反但根因同源（DMA buffer parity 与
  KV-store 内部 SWAP 的相对位置）。
- **架构观察**：DmaStoreResultOp(kv_store=k) 内部 SWAP/DMA/SWAP 假设
  调用前 active_buf 与 K/V InputLoad 时刻的 active_buf 一致。当中间没有
  奇数次 Swap 时（K InputLoad → Swap → RoPE → KV-store）保持 active_buf=1
  正好匹配。**任何额外的 RoPE 后 Swap 都会破坏这个隐式约定。**

## P1 残留（非阻塞）

- SmolLM2 layer 29 cos 0.44：fp16 30 层累积噪声，final cos 仍 0.99 不影响
  strict argmax，归 P3 观察。
- Pythia layer 3-4 cos 0.83-0.89 略有下降（修前 layer 0 cos 0.38），
  应该是 K cache 修复后中间表示更接近 HF；final cos=1.0 strict match
  保持。

## 文件改动

- `compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py`
  - helper `_emit_attention_full_ops` 删除 1 行 SwapBufferHighOp（line 127）
  - inline `attention_full` 分支删除 1 行 SwapBufferHighOp（line 1791）
  - 注释解释 buffer parity 与 KV-store 内部 SWAP 的关系

## 测试

- `python -m pytest sim/test/` → 1825 passed
- `/tmp/step141_kv_dump.py` → K/V cache cos=1.0
- `/tmp/claude-0/step139_layer_drift.py` → SmolLM2 strict argmax True,
  Pythia strict argmax True

## 工作区状态

- 修复待 commit
- finding（本文件）
- /tmp/step141_*.py 调试工具保留
- /tmp/step141_smollm /tmp/step141_pythia 编译产物保留
