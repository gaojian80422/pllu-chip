---
name: Step 134 RT-SIM-1 — sim PLLU 1 V proj 输出 = HF V[head 1, 0..7] (head-shard layout)
description: V_REMAP barrier 触发前 dump 64 PLLU L1[0..16], 锁定 PLLU i 持 head_i 的 V[0..7] (head-shard) 而非期望的 head 0 dim i*8..i*8+8 (row-shard); sim V proj GEMM 加载 V_W 错位
type: project
---

# Step 134 / RT-SIM-1 — V proj 输出 PLLU layout 锁定

## 任务

Step 133 锁定 KV cache 中每 head V[8..63] 全是同一 garbage. Step 134 在
V_REMAP barrier release 时 dump 各 PLLU L1[0..16] 内容, 锁定 V proj 输出的
具体 PLLU 分布.

## V_REMAP barrier @ cyc 1521 时各 PLLU L1[0..16] 内容

```
PLLU 0: [ 0.061, -0.213, -0.296, -0.453,  0.063, -0.038,  0.720,  0.045]  → ≈ HF V[head 0, 0..7]
PLLU 1: [-0.917,  0.580,  0.108, -0.099, -0.021, -0.272, -0.869,  0.038]  → ≈ HF V[head 1, 0..7]
PLLU 2: [ 0.056,  0.556, -0.226,  0.091, -0.965,  0.158, -0.607,  1.228]  → ≈ HF V[head 2, 0..7]
PLLU 3: [-0.056,  0.401, -0.018,  0.505, -0.293,  0.503, -0.568, -0.172]  → ≈ HF V[head 3, 0..7]
PLLU 4: [ 0.533,  0.468, -0.135,  0.661, -0.364, -0.300, -0.012, -0.652]  → ≈ HF V[head 4, 0..7]
PLLU 5: [ 0.635,  0.219,  0.347,  0.328, -0.807, -0.467, -0.513, -0.344]  → ≈ HF V[head 5, 0..7]
PLLU 6: [-0.016, -0.271,  0.309, -0.091, -0.133, -1.102,  0.869,  0.951]  → ≈ HF V[head 6, 0..7]
PLLU 7: [ 0.312,  0.478, -0.648,  0.044,  0.146, -1.117,  0.952, -0.352]  → ≈ HF V[head 7, 0..7]
PLLU 8..15: 各持不同数据 (有 [2.914, 0.694, ...] 等异常值, 不是 V proj output)
```

PLLU i (i=0..7) 持 **head i 的 V[0..7]** — 即 sim V proj output 是 **head-shard**
分布, 而非期望的 row-shard (PLLU i 持 V output col i*8..i*8+8 = head 0 dim 8..15
等).

## 期望 vs 实际 (row-shard vs head-shard)

期望 (row-shard, V_W shape (kv_dim=512, hidden=512)):
- PLLU i 持 W slice = V_W[i*8 : i*8+8, :] → output col i*8..i*8+8
- PLLU 0: head 0 dim 0..7 ✓
- PLLU 1: head 0 dim 8..15
- PLLU 8: head 1 dim 0..7

实际 (sim 测得):
- PLLU 0: head 0 dim 0..7 ✓
- PLLU 1: head 1 dim 0..7  ← head-shard (skip 56 cols 到 head 1 first 8)
- ...
- PLLU 7: head 7 dim 0..7

## 候选根因细化

### H134-A: _pack_pllu_dram_weights V_W slice layout 错

`_pack_pllu_dram_weights` 对 attention.qkv:v 的 V_W 应用 row-shard:
```python
local_out = out_dim // num_pllus  # 512 / 64 = 8
start_row = pllu_id * local_out   # PLLU i: row i*8
pllu_slice = w[start_row:start_row + local_out]
```

如果 V_W 输入实际 shape 不是 (512, 512) 而是 (8, 64, 512) 或类似 head-major,
`w[i*8:i*8+8]` 拿的就是 head i first 8 cols 而非 V_W global row i*8..i*8+8.

但 `_get_virtual_tensor("...weight:v", ...)` 末尾有 `.reshape(kv_dim, -1)` 应该
flatten 到 (512, 512). 需 verify.

### H134-B: weight DMA imm 错位

V proj GEMM 在 PLLU i 用 weight_offset 算 DRAM 地址. 如果 weight_offset 用了
head-stride (= head_dim*hidden = 64*512*2 = 65536 bytes) 而不是 row-stride
(= 8*hidden*2 = 8192 bytes), 那 PLLU 1 加载 V_W 的 row 64..72 而非 row 8..16.

### H134-C: TiledGemm M-tiling 把 8-row 拆错

TiledGemm 可能把 V_W (512 rows, 512 cols) 在 M 维度 tile 成 64 个 8-row tiles,
PLLU i 持 tile i. 但若 tile layout 错位 (e.g. head-major tiling), 就 PLLU i
持 head i first 8 rows.

## PLLU 1 DRAM V_W slice 验证 (Step 134 计算)

调用 `_pack_pllu_dram_weights(layer0, meta, pllu_id=1, num_pllus=64)`,
解出 V_W slice 8 rows × 512 cols. PLLU 1 V_W slice row 0 first 8 =
`[-0.006, -0.022, -0.010, 0.016, -0.027, 0.025, 0.019, 0.011]`

**实测 (Step 134 末尾验证)**:
- PLLU 1 DRAM V_W slice row 0 first 8 = HF V_W[8, :8] **bit-exact** (max_diff=0.000007)
- vs HF V_W[64, :8] max_diff=0.054 (不 match)

**结论**: `_pack_pllu_dram_weights` 是对的, weight 在 PLLU DRAM 中按 row-shard
正确分布. broken 在 **DMA + GEMM lowering 层** (H134-B 或 H134-C):

PLLU 1 DRAM 持 V_W[8..16] (正确), 但 sim 实际 V proj output = HF V[1, 0..7]
= V_W[64..72] @ LN1 + b. 即 sim GEMM 在 PLLU 1 拉了 V_W[64..72] 而非自己
DRAM 中的 V_W[8..16].

可能 GEMM lowering 用的 base + offset 跨 PLLU 边界访问了别的 PLLU 的 DRAM,
或 attention V proj 用了特殊 head-shard lowering 假设但 _pack 没匹配.

## 状态 (累计 RT-SIM-1 ~13h)

- Step 131: LUT 分配修复 (commit), Layer 0 cos 0.27 → 0.65
- Step 132-134: V proj systematic head-shard bug 锁定到 PLLU layout 不对齐
- 修复需进一步 verify _pack_pllu_dram_weights 输出, 修正 row-shard vs head-shard
  不一致, 单次会话超 budget

## Hand-off 给下次会话

下次 Step 135 实施步骤:
1. 直接对比 `_pack_pllu_dram_weights(.., pllu_id=1)` 的 V_W slice row 0 first 8
   vs HF V_W[8, :8] 和 HF V_W[64, :8], 锁定是 _pack 错还是 GEMM 加载错.
2. 若 _pack 错, 修 `scripts/run_inference.py:572 _pack_pllu_dram_weights`
   或 `scripts/compile_model.py:629` 的 V column 切片 reshape.
3. 若 GEMM 加载错, 修 `compiler/python/pllu_compiler/passes/dma_insertion.py`
   或 tile_expansion.py 的 weight_offset 计算.
4. 验证: 重 compile + sim layer 0, 期望 cos > 0.99, sim Pythia 5-token 输出
   合理英语.

## 工作区状态

- /tmp/claude-0/step134_v_proj_trace.py 保留作 PLLU dump 工具
- /tmp/step133_pythia_compiled/ 修 Step 131 后 fixture
- 无新代码改动 (Step 134 只是 trace, 修复未实施)
- finding (本文件) + PROGRESS 更新
