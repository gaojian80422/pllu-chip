---
name: Step 140 RT-SIM-1 — sequential residual / GQA inline attention_full V InputLoad SwapBuffer 缺失修复
description: SmolLM2 (llama, sequential residual, GQA num_heads=9 / num_kv_heads=3) 路径 layer 0 single-token cos 0.84 → 1.0；inline attention_full lowering 与 helper _emit_attention_full_ops 不同步，缺少 Step 136 的 V InputLoad → SwapBuffer → V DmaStoreResult 修复，导致 V cache 写 V proj output（kv_dim 残值）而非 V_h
type: project
---

# Step 140 / RT-SIM-1 — 序列残差/GQA 路径 V cache 写错位

## 任务

Step 139 finding 报告 SmolLM2 final logits cos = 0.78 strict argmax False；layer 8-10
cos 负值（sign error）。任务：调试 SmolLM2 / llama GQA 路径，使 final logits strict
argmax match HF。

## 调试过程

### 1. 工具

`/tmp/step140_op_compare.py`：sim 单 token (pos=0) layer 0，hook
`tile._remap_attention_projection` 和 `_concat_attention_outputs`，dump 每个 PLLU 在
Q/K/V remap barrier 时 L1[0..16] 与 attn_concat barrier 时 L1[0..128]。HF 用
state_dict 手工算 Q/K/V/attn_concat/after_o/after_res2 对比。

### 2. 静态审 + 动态审锁定根因

静态对比 `compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py`：

- helper `_emit_attention_full_ops`（line 93-178）由 parallel residual 分支调用
  （Pythia gpt_neox），含 Step 136 修复（line 150）：V InputLoad 后插入
  `SwapBufferHighOp.build()`，再走 V DmaStoreResultOp。
- inline copy 在 `op_type == "attention_full"` 分支（line 1751-1842）由 sequential
  residual 走（llama / SmolLM2）。**缺少 Step 136 的 SwapBuffer**。

动态验证 sim 单 token (pos=0)：

| 阶段 | 修前 cos | 修后 cos |
|------|----------|----------|
| Q proj | 1.000 | 1.000 |
| K proj | 1.000 | 1.000 |
| V proj | 1.000 | 1.000 |
| attn_concat | **0.011** ★ | **1.000** ★ |
| after_o (Wo @ attn_concat) | 0.086 | 1.000 |
| sim_l0 vs HF after_res2 | 0.836 | **0.99999** ★ |

关键观察：修前 PLLU 0 在 OUTPUT_CONCAT barrier 时 L1[0..3] = `[-0.0268, 0.0366,
-0.0549]` 与 V proj output（kv_dim=192 distributed local_out=3）一致，L1[3..128]=0。
即 V_cache 写入了 V proj 输出（3 valid + 5+120 zeros）而非 V_h（64 个有效值）。

### 3. 根因

V InputLoad 写 DMA 半区。无 SwapBuffer 时，V DmaStoreResult 内部 SWAP（line 1154）
之后 active_buf=1，DMA_REQ `is_dma=True` 读 phys = `addr ^ ((1-1) << 15) = phys A`，
即原 compute 半区的 V proj output（不是 V_h）。

加上 SwapBuffer 后，V_h 先翻到 compute 半区，DmaStoreResult 内部 SWAP 把 V_h 翻到
DMA 半区，DMA_REQ 读 phys A 此时有 V_h。✓

## 修复

**文件**：`compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py`
**位置**：line 1810-1813，inline `attention_full` 分支
**改动**：在 V InputLoad 与 V DmaStoreResult 之间加 `SwapBufferHighOp.build()`。同
helper `_emit_attention_full_ops`（line 150 Step 136 修复）。

```python
# Step 140: V InputLoad 写 DMA 半区, V DmaStoreResult 内部
# SWAP+DMA+SWAP 期望读 compute 半区 (V_h). 必须先 SwapBuffer
# 把 V_h 翻到 compute 半区. 同 _emit_attention_full_ops (Step 136).
SwapBufferHighOp.build()
```

## 验证

### 单元回归

`python -m pytest sim/test/` → **1825 passed, 40 skipped, 0 failed**（无回归）。

### Pythia 未回归

| 模型 | 修前（baseline） | 修后 |
|------|------------------|------|
| Pythia layer 5 cos | 0.94 | 0.94 |
| Pythia final logits cos | 1.0000 | **1.0000** ★ |
| Pythia strict argmax match | True | **True** ★ |

Pythia 走 helper 已含 Step 136 修复，inline copy 改动不影响 parallel residual 路径。

### SmolLM2 单 token (pos=0) layer 0

| 指标 | 修前 | 修后 |
|------|------|------|
| Q proj cos | 1.0 | 1.0 |
| attn_concat cos | 0.011 | **1.0** ★ |
| sim_l0 vs HF after_res2 cos | 0.836 | **0.99999** ★ |

### SmolLM2 5-token prefill final logits（残留 P1 问题）

| 指标 | 修前 | 修后 |
|------|------|------|
| layer 0 cos | 0.87 | 0.72 |
| layers 8-10 cos | 负值（sign flip） | 负值（sign flip） |
| final logits cos | 0.78 | **-0.58**（worse） |
| strict argmax | False | False |
| sim top-1 | 30 | 198 |

## P1 残留问题（Step 141+ 待调查）

**SmolLM2 多 token prefill 严重退化**：单 token (pos=0) cos=1.0，多 token (5-token)
反而比修前更差。layer 8-10 sign flip 始终存在，与 V InputLoad SwapBuffer 无关，
另有独立 bug。

候选根因（未验证）：

- 跨 position 的 buffer parity 状态：每次 `_run_single_token_attention` 调用之间
  `active_buf` 不重置，奇数总 swap 数（修后 attention block 11 swaps）让每层
  active_buf 翻转。但 `prepare_pllu_l1` 把 embedding/参数表/LUT 写入两侧 buffer，
  不应有差异。
- 30 层 fp16 量化噪声累积：Pythia 6 层未暴露此问题，SmolLM2 30 层放大。
- llama RMSNorm vs Pythia LayerNorm 的 LUT 差异（rsqrt vs gelu_gate）。
- GQA writer guard / kv_head 映射边界（已审 PASS，可能仍漏）。
- score@V 的 `_lower_attention_value_head_local`（旧路径）vs `_lower_fused_attention`
  （fused online softmax，实际启用）：硬编码 8-iteration loop 对 seq_len != 8 的
  正确性依赖于 score lane 1..7 = 0；多 token 时 V cache 中 K[1..pos] 已写入但
  score[pos+1..7] 仍为 0，应能正确忽略。

## 影响

- **SmolLM2 / Llama / Qwen 类（sequential residual + GQA）单 token 路径修复**：
  layer 0 cos 0.84 → 1.0。这是 Step 136 修复的 generalization——之前只覆盖了
  parallel residual（gpt_neox）路径。
- **多 token prefill 仍 broken**：SmolLM2 final cos 0.78 → -0.58，需 Step 141+
  独立调查 layers 8-10 sign error 与多 token KV 累积。
- **架构观察**：inline `attention_full` 与 helper `_emit_attention_full_ops` 内容
  几乎相同（diff 仅 SwapBuffer 一行 + 缩进/注释）。建议未来 refactor inline 直接
  调用 helper（Step 140 第一次尝试 commit 显示 inline=helper 后 SmolLM2 单 token
  cos=1.0 ✓，多 token 仍 broken 同当前修复）。

## 文件改动

- `compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py` (+4 lines @ 1810-1813)

## 测试

- `python -m pytest sim/test/` → 1825 passed
- `/tmp/step140_op_compare.py` → 单 token cos=1.0
- `/tmp/step140_drift.py` → Pythia strict match True 保持，SmolLM2 多 token 仍 broken

## 工作区状态

- 修复已 commit（待执行）
- finding（本文件）
- /tmp/step140_*.py 调试工具保留供 Step 141+ 使用
- /tmp/step140_smollm /tmp/step140_pythia 编译产物保留

## 给 Step 141 的建议

1. layers 8-10 sign flip：dump 各层 hidden state 在 sign flip 边界 (layer 8 → 9)，
   定位是哪个 op（LN1/Q/K/V/attn/O/+res/LN2/FFN_up/FFN_down/+res）反转符号。
2. 检查 layer 9 的 weight 数据是否有异常（极大值导致 fp16 overflow，或负数
   触发 LUT clamp）。
3. 多 token KV cache：单独验证 pos=1 的 K/V 写入是否正确，方法：让 KV cache
   起始全填 sentinel（如 NaN），跑 pos=0 后检查 cache，跑 pos=1 后检查。
4. 考虑 `_lower_fused_attention` 的硬编码 8-iter loop 在 seq_len > 8 时是否
   正确处理 V cache 的 token-major 布局推进。
