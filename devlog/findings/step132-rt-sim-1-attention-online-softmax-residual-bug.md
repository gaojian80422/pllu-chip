---
name: Step 132 RT-SIM-1 — attention online softmax 残留 bug, 需 cycle-by-cycle 调试
description: Step 131 修 LUT 后 attention 暴露内部 fp16 实现 bug, sim head 0 chunk 0 cos=0.9998 但 chunk 1-7 cos<0.5; 单 chunk per-head 对的, 不是全 broadcast
type: project
---

# Step 132 / RT-SIM-1 — attention online softmax 残留 bug

## 任务

Step 131 修 LUT 分配后 sim layer 0 vs HF cos 从 0.27 → 0.65, 暴露下一个 broken:
attention output (sim attn_concat) cos vs HF V_concat = -0.008 (single-token attention =
V single 但 sim 错). Step 132 进一步调查.

## per-head, per-chunk 比对

```
sim_concat shape (8 heads, 64 dims)
HF V        shape (8 heads, 64 dims)

Per head cos (sim head h vs HF V head h):
  head 0: cos=-0.014  sim_n=5.53  hf_n=4.02
  head 1: cos=+0.066  sim_n=5.63  hf_n=4.05
  ...
  head 7: cos=-0.040  sim_n=5.72  hf_n=0.95   ← 异常: HF V head 7 norm=0.95 (小), sim norm=5.72
```

观察:
- 8 个 sim head norm 都 ≈ 5.5-5.7 (基本相同)
- HF V head norm 差异大 (0.95 - 5.30)
- **sim head 多个都 cos ≈ 0.10 vs HF V head 3** — sim attention output 有"共享"成分

per-chunk (head 0, 64 dim 拆 8 chunks):
```
chunk 0 (dim 0..7):    cos=+0.9998  ← 完美对应 V head 0 first 8
chunk 1 (dim 8..15):   cos=-0.4154  ← 错
chunk 2 (dim 16..23):  cos=+0.4497
chunk 3 (dim 24..31):  cos=-0.4168
chunk 4-7:             cos -0.18 ~ +0.25
```

**chunk 0 完美 cos=0.9998, chunk 1+ 错** — 这暗示 EPILOGUE 的多 chunk 输出
写入位置 / 多 chunk loop 处理与 chunk 0 不同, 第一个 chunk 走特殊路径
(VecOpOp(5, 12, 14) with R5=0 hardcoded), 后续 chunk 走 LoadImm(4, c) +
VecOpOp(4, 12, 14, scale).

## 来源 search

试 sim chunk 1 first 8 = [2.914, 0.694, 1.020, -0.173, -0.427, -0.189, -0.142, -0.627]
对比 HF Q/K/V 全 head 全 8-window, 最接近 Q head 2 offset 28 cos=0.86, 但仍非
确切匹配. 不是简单 buffer 错指 / 索引偏移.

## 候选根因 (待 Step 133+ 验证)

### H132-A: EPILOGUE chunk 0 vs chunk c 写入路径不一致

```python
# Scale 各 chunk → 输出
for c in range(output_chunks):
    oa = out_acc_base + c * 2
    lo.LoadImmOp.build(12, oa)
    if use_fp32:
        lo.VecOpOp.build(12, 12, 12, f32_to_f16)
    if c == 0:
        lo.VecOpOp.build(5, 12, 14, _encode_vec_imm("scale"))   # R5=0
    else:
        lo.LoadImmOp.build(4, c)
        lo.VecOpOp.build(4, 12, 14, _encode_vec_imm("scale"))   # R4=c
```

chunk 0 写到 R5=0 (output_start). chunk c 写到 R4=c (假设 c word offset).
但 c=1 word = byte 16 = 8 fp16 elements, 对齐 chunk 大小 — 看起来对.

### H132-B: V DMA chunk 取错位置

LOOP 内 V DMA 8 个 chunk, 每 chunk 8 elements. R9 += 1 between chunks. 但
KV cache 中 V layout 可能是 head_dim 整体 (64 elements per token per head),
不是按 8-chunk 切分的. 需要 R9 += step (= head_size_units) 而非 1.

### H132-C: out_acc_base 各 chunk overwrite

`out_acc_base = v_dma_slot_base + output_chunks`, chunk 间步长 2 slots.
EPILOGUE for c, oa = out_acc_base + c*2, 这是 _SCRATCH_VEC_BASE 位置. 看
是否 LOOP correction (acc *= correction) 与 add (acc += V*weight) 写入位置
正确分布到 8 chunks.

## 状态总结 (RT-SIM-1 累计 ~11h)

```
Step 122-130: 锁定 sim broken → 收窄到 GeLU LUT 错位
Step 131: 修 LUT 分配 bug, layer 0 cos 0.27 → 0.65, FFN/LN 全 PASS
Step 132: 暴露 attention online softmax 残留 bug, chunk 0 对 chunk 1+ 错
```

## 下一步建议

调试 attention 内部需 monkey-patch sim 抓 LOOP 内 score/weight/acc 各 chunk 的
FP32 累加器值, 比对 numpy 复现 single-token attention. 这是 ~3-4h 的 deeper trace
工作, 单次会话已超 budget, 建议下次会话专项处理.

## 工作区状态

- Step 131 修复保留 in compiler (commit 35cb2035)
- /tmp/step133_pythia_compiled/ 修复后 fixture
- /tmp/layer0_op_dumps_fixed.npz attention output snapshot
- finding (本文件) + PROGRESS 更新
