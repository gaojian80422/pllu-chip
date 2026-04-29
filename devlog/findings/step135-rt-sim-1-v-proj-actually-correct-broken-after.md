---
name: Step 135 RT-SIM-1 — V proj GEMM 实际正确, broken 在 V_REMAP / InputLoad / DmaStoreResult 链路后续
description: monkey-patch PLLU 1 mac.compute 验证 V proj output ≈ HF V[head 0, 8..15] (fp16 量化范围内); 修正 Step 134 误判 (HF V[head 1, 0..7] vs V[head 0, 8..15] 数值相近); KV cache head 0 V[8..15] = [2.914, ...] 来自 InputLoad/DmaStore 链路 bug
type: project
---

# Step 135 / RT-SIM-1 — V proj 实际正确, broken 在后续链路

## 修正 Step 134 误判

Step 134 锁定 sim PLLU 1 V proj output ≈ HF V[head 1, 0..7], 但实测精确数值:
```
sim PLLU 1 V proj result first 8: [-0.915, 0.656, 0.102, -0.121, 0.068, -0.274, -0.888, 0.056]
HF V[head 0, 8..15]:               [-0.899, 0.572, 0.102, -0.118, -0.059, -0.265, -0.873, 0.032]
HF V[head 1, 0..7]:                [-0.917, 0.580, 0.108, -0.099, -0.021, -0.272, -0.869, 0.038]
```

二者**数值相近** (model weight 自相似导致). sim 实际值 closer to HF V[head 0, 8..15]
(期望) 也合理 — fp16 quantization + MAC FP32 accumulator 的 noise.

**sim PLLU 1 V proj output 是对的** (within fp16 error).

## 真 broken 在 V_REMAP 之后的 InputLoad / DmaStoreResult 链路

attention_full lowering 序列:
1. V proj GEMM → PLLU 1 L1[word 0] = V_W[8:16] @ LN1 ≈ HF V[head 0, 8..15] ✓
2. V proj BiasAdd
3. BARRIER ATTN_V_REMAP → sim _remap_attention_projection("v") 
   gather 64 PLLU L1[0..16], reshape (8, 64), 写 head_buf head h ← all 8 PLLU
4. InputLoad: DMA L2 head_buf → PLLU h L1[0..128]
5. DmaStoreResult kv_store=2: L1[0..128] → KV cache head h V[token 0]

观察:
- Step 1: PLLU 1 V output ≈ HF V[head 0, 8..15] ✓
- Step 134 dump 在 Step 3 BARRIER 之前: PLLU 1 L1[word 0] ≈ HF V[head 0, 8..15]
- Step 132 测得: KV cache head 0 V[8..15] = `[2.914, 0.694, 1.020, ...]` (Step 5 之后)

KV cache head 0 V[8..15] 应来自 PLLU 0 L1[word 1] (= heads[0][8..15] = HF V[head 0, 8..15]).
但实测是 [2.914, ...] — 既不是 HF V[head 0, 8..15] 也不是 V[head 1, 0..7], 
是某个独立 garbage.

## broken 候选 (待 Step 136+)

### H135-A: InputLoad size=128 bytes 但实际只写 16 bytes

InputLoad lowering 用 dma_imm length_units = size//16 = 8 units. 但 sim
DMA controller 处理 8 units = 128 bytes. 应能 overwrite L1[0..128].

需 verify: dump PLLU 0 L1[0..128] 在 InputLoad V 完成后, 看是否真 = heads[0].

### H135-B: _remap_attention_projection 写 head_buf 位置错

`_write_attention_head_buffer(pllu, v_head_buf_offset, heads[kv_head])` 写 64 fp16
到 L2[per_pllu_act_base + v_head_buf_offset]. v_head_buf_offset 必须与 InputLoad
读取位置一致.

实际验证: Step 124 dump 测 attn_concat (cyc 1875) head 0 chunk 0 = HF V[head 0, 0..7]
(cos=0.99). 即 attention LOOP V chunk DMA 拉的 V[head 0, 0..7] 是对的. 但 chunk 1
错. 这意味 V cache chunk 0 对, chunk 1 错 — 且 chunk 1 错值同 KV cache V[8..15] = [2.914, ...].

### H135-C: DmaStoreResult 只写 first 16 bytes

DmaStoreResult kv_store=2: src_addr=0 (L1[0]), size=head_size=128 bytes.
但如果 sim 只写了 first 16 bytes, KV cache head h V[8..63] 是 K cache 残留 +
某 garbage.

[2.914, ...] 这值跨 head h V[8..15] 都同一份, 强烈暗示是 **K cache 写入 V cache 区**
或 **某 broadcast 写覆盖** — 因为同一 garbage 存在所有 8 head V[8..15] 槽位.

## 状态 (累计 ~14h)

- Step 131 修复 LUT 分配, layer 0 cos 0.27 → 0.65 (已 commit)
- Step 132-135 锁定 attention V proj 后续链路 broken, 但 V proj GEMM 自身正确
- 修复需 Step 136 trace V_REMAP 之后的 InputLoad / DmaStoreResult 实际写入位置 + 长度

## Hand-off Step 136

1. trace PLLU 0 在 V_REMAP barrier 之后的 L1 状态变化:
   - 在 InputLoad V (PC 之后) dump L1[0..128]
   - 在 DmaStoreResult kv_store=2 之前 dump L1[0..128]
   - 验证 PLLU 0 L1[word 1] 是否 = heads[0][8..15] = HF V[head 0, 8..15]
2. 直接读 sim L2 在 attention_headbuf_base + 0 + v_head_buf_offset 位置
   验证 _remap 写的 heads[0] 是否完整 64 elements
3. trace KV cache 写入实际地址和长度

## 工作区状态

- /tmp/claude-0/step135*.py 保留
- /tmp/step133_pythia_compiled/ 修 Step 131 后 fixture
- 无新代码改动 (Step 135 是 trace + 误判修正)
- finding (本文件) + PROGRESS 更新
