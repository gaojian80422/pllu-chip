---
name: Step 133 RT-SIM-1 — V proj GEMM 每 head 8 PLLU 中只第 1 个算对, 其余 7 PLLU 写同一 garbage
description: 直接 dump KV cache 发现每 head V[0..7] match HF, V[8..63] 全是同一 garbage [2.914, 0.694, 1.020, ...]; systematic 错说明 V proj GEMM cross-PLLU mesh / shard 路径 bug
type: project
---

# Step 133 / RT-SIM-1 — V proj GEMM systematic shard bug

## 任务

Step 132 锁定 attention output chunk 0 (dim 0..7) cos=0.9998 完美, chunk 1-7 错.
直接 dump sim KV cache V token 0 各 head 实际内容, 锁定 V proj 输出层面的 bug.

## 决定性数据

```
KV cache V[token=0] 各 head dump (sim, layer 0):

head 0 V[0..7]:   [0.061, -0.213, -0.296, -0.453, 0.063, -0.038, 0.720, 0.045]
                  ↑ match HF V head 0 [0..7] = [0.071, -0.209, -0.288, ...] ✓
head 0 V[8..15]:  [2.914, 0.694, 1.020, -0.173, -0.427, -0.189, -0.143, -0.627]
                  ↑ HF V head 0 [8..15] = [-0.899, 0.572, 0.102, ...] ✗

head 1 V[0..7]:   [-0.917, 0.580, 0.108, -0.099, -0.021, -0.272, -0.869, 0.038]
                  ↑ ≈ HF V head 1 [0..7] ✓
head 1 V[8..15]:  [2.914, 0.694, 1.020, -0.173, -0.427, -0.189, -0.143, -0.627]
                  ↑ 与 head 0 [8..15] 完全相同! ✗

head 2..7 V[0..7]: 各自正确 (per-head 不同) ✓
head 2..7 V[8..15]: 全部 = [2.914, 0.694, 1.020, ...] ✗ 完全相同
```

## 解读

64 PLLU 分布: 每 head 8 PLLU (head h = PLLU h*8..h*8+7). V proj GEMM
(m=1, k=hidden=512, n=kv_dim=512) col-shard 输出, 每 PLLU 持 8 elements.

对每 head h:
- PLLU h*8 (第 1 个 PLLU) 持 V_proj output 的 head h dim 0..7 → 算对
- PLLU h*8+1..h*8+7 (后 7 PLLU) 持 head h dim 8..63 → **算错且全 PLLU 一样**

跨所有 8 head, 每 head 第 2..8 PLLU 输出都是同一份 garbage `[2.914, 0.694, ...]`.

## 根因 (systematic shard bug)

V proj GEMM 是分布式 (1, 512) @ (512, 512) → (1, 512), 64 PLLU col-shard 输出.
每 PLLU 算: out[8 cols] = sum_k LN1[k] * W_V[8 cols, k] + b_V[8 cols].

观察 "每 head 第 1 PLLU 对, 其他 7 PLLU 同一 garbage":
- 跨 8 head 重复说明 **不是单 PLLU 错**, 是某种 group-wise 行为
- 每 8 PLLU 形成一组 (= 1 head), 组内第 1 个对其他错
- 全部 7 个错的 PLLU 持相同结果 → **它们都拿了同一份计算结果, 不是各自的**

可能根因:
- **mesh broadcast 让组内非首 PLLU 都接收 group-leader 错的数据**
- 或 `_remap_attention_projection("v")` 把 V output 错位重排时, head 内 8 PLLU 的 8 elements 没全部独立保留

`_remap_attention_projection("v")`:
```python
full_dim = num_kv_heads * hd  # 512
full_vec = self._gather_l1_vector(full_dim, src_addr)  # gather 64 PLLU L1[0..16] = 64*8=512
heads = full_vec.reshape(num_kv_heads, hd)  # (8, 64)
for pllu in self.pllus:
    kv_head = kv_head_for_pllu(pllu.pllu_id, num_heads, num_kv_heads)
    self._write_attention_head_buffer(pllu, offset, heads[kv_head])
```

`_gather_l1_vector` 从 64 PLLU L1[0..local_dim*2 = 16 bytes] 读 8 fp16, 拼接 512.
**关键问题**: 64 PLLU 的 L1[0..16 bytes] 是否正确持 V proj 64×8=512 elements?

Step 132 测得 sim attn_concat 与 KV cache 对应一致, 即 V_remap 后 KV cache 中
head 各 chunk 的 8 elements 来自 PLLU 0..7 (in head 0) L1[0..16 bytes].

PLLU 0 L1[0..16] 持 V proj 输出 dim 0..7 (head 0) ✓
PLLU 1 L1[0..16] 持 V proj 输出 dim 8..15 (head 0) — sim 实际持 [2.914, ...] ✗

所以 broken 在 V proj GEMM 写到 PLLU 1..7 (and similar across other heads) 的 L1[0..16] 错.

## 候选根因细化

### H133-A: V proj GEMM lowering K-tile 累加器 reset bug

V proj 紧跟 K proj. K proj GEMM 也输出到 L1[0..16] 同一位置. 若 GEMM 的 accum_fp16
没在 K proj → V proj 之间 reset, V proj 累加 K proj 的残留. 但 K proj 输出
不会让所有 PLLU [8..15] 完全相同.

### H133-B: V_remap gather 时 src_addr 错

`src_addr=0` (configure_attention_phase 默认). 但如果 V proj output 实际写到
L1[非 0] 位置, gather 拿到的不是 V output. 这能解释 **garbage 同源**: 
gather 64 PLLU L1[0..16] = 64 PLLU 的某通用残留 (e.g. 全 PLLU 都有的 LN1 / Q proj 
output 残留).

### H133-C: V proj GEMM 写入位置在 L1[0..16] 之外

GEMM 可能写到 R5 = output_addr 之外的某 scratch slot, 由后续微程序 broadcast 回 L1[0..16]. 
若 broadcast 只对 group-leader (PLLU 0/8/16/...) 生效, 其他 PLLU 持的 L1[0..16] 残留 K proj output.

## 状态 + 调试 budget

- RT-SIM-1 累计 ~12h, 1 个 commit 修复 (Step 131 LUT)
- Layer 0 cos: 0.27 (修前) → 0.65 (Step 131) → 待 Step 133 修复
- attention V proj systematic bug 需 cycle-by-cycle trace 各 PLLU 的 L1
  状态 + W slice 加载, ~3-5h 新会话工作量

## 工作区状态

- /tmp/claude-0/step133_attn_trace.py 保留作 trace 工具
- /tmp/step133_pythia_compiled/ 修 Step 131 后 fixture
- 无新 sim/RTL/compiler 改动 (Step 133 fix 暂未实施)
- finding (本文件) + PROGRESS 更新
