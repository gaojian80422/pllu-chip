---
name: Step 125 RT-SIM-1 — broken 收窄到 parallel residual final merge 阶段
description: 推翻 Step 124 FFN_up broken 假设 (是 layout 误判, FFN_up cos=0.99965 通过); 真正 broken 在 elementwise add (mlp_out + attn_out), sim norm=16.71 vs HF=8.83
type: project
---

# Step 125 / RT-SIM-1 — broken 收窄到 final merge 阶段

## 任务

Step 124 锁定 FFN_up cos=0.616, 但 sim L1 dump 是 64 PLLU × first 8 word.
Step 125 区分 row-shard vs col-shard layout, 重新核对.

## Layout 区分

sim L1[0..8] per PLLU = 64 × 8 = 512 elements 的 dump:
- **hidden_dim 维度 (LN/Q/K/V/O/LN2/merge)**: row-shard, sim PLLU i 持
  global hidden[i*8 : i*8+8]. dump 直接对应 HF 全 vector first 512.
- **ffn_dim 维度 (FFN_up output)**: col-shard, sim PLLU i 持 ffn_dim 的
  i*32:i*32+32. dump first 8/PLLU 取每 PLLU 前 8 列, 对应 HF FFN_up
  按 stride 取 [i*32:i*32+8] for i=0..63.

## 重新对比 (修正 layout 假设后)

| Op | cos vs HF | 状态 |
|---|---|---|
| LN1 | 0.99976 | ✓ |
| Q proj | 0.99972 | ✓ |
| K proj | 0.99997 | ✓ |
| V proj | 0.99932 | ✓ |
| attn_concat | 0.99932 | ✓ |
| O proj | 0.99861 | ✓ |
| LN2 (norm 17% 偏低 但 cos 高) | 0.99993 | ✓ |
| **FFN_up (col-shard)** | **0.99965** | ✓ **(此前误判 0.616)** |
| **3480 vs (FFN_down + O_proj) HF** | **0.531** | ✗ broken |
| **3480 vs FFN_down alone** | 0.506 | ✗ |
| **3480 vs O_proj alone** | 0.323 | ✗ |
| 3495 vs layer 0 final | 0.534 | ✗ (= 3480 + embed, 下游) |

## 锁定: broken 在 sim cyc 3480 (parallel residual final merge)

### 已确认事实

1. 所有 weight bit-exact (gamma1/2, beta1/2, b_qkv, W_qkv, b_O, W_O, b_up, W_up,
   b_down, W_down 全 PASS)
2. attention 全段 cos > 0.998 (LN1, Q/K/V proj, RoPE, softmax, O proj)
3. FFN_up cos=0.99965 (col-shard 验证)
4. sim cyc 3495 = sim cyc 3480 + embed (x) — final +x 步骤正确执行
5. **sim cyc 3480 vs HF (FFN_down + O_proj) cos=0.531** — 这一步出错

### sim 3480 first 8 vs candidates

```
sim 3480:        [ 0.200,  0.078, -0.690,  0.057,  0.533,  0.411, -1.358, -0.470]
HF mlp + O:      [ 0.104, -0.029, -0.452,  0.008, -0.405,  0.300, -0.195, -0.290]
HF FFN_down:     [ 0.???, ...]                                # 待 print
HF O_proj:       [ 0.???, ...]                                # 待 print
HF V_concat:     [ ...]   # 单 token attn_out 候选 (sim 可能没做 O proj)
```

sim_norm=16.71, HF (mlp+O)=8.83 — 大 1.89×. 不是简单 scaling 关系
(各 element ratio 不同). diff 模式不像 LN1/LN2/embed 系数.

### 假设候选

**H125-A**: sim 用 attn_concat (= V single token, 未做 O proj) + FFN_down
而非 O_proj + FFN_down. attn_concat norm=10.5 比 O_proj norm=5.21 大 2×.
但 norm 估算 sqrt(5.93^2 + 10.5^2) = 12, 不到 16.71.

**H125-B**: sim 多加了一份 attn_out, 即 sim 3480 = FFN_down + 2 × O_proj.
norm 估算 sqrt(5.93^2 + (2*5.21)^2) = sqrt(35+108) = 12, 也不到.

**H125-C**: sim FFN_down 输出本身错 (但 first 8 col-shard cos 没测).
FFN_down 是 ffn_dim → hidden_dim, sim 输出回到 hidden, row-shard. 是否
sim FFN_down output 是错的, 之前没单独验证 (没在 sim dump 中独立捕获 FFN_down 完成点).

**H125-D**: sim 3480 加了某个非 attn/ffn 的额外 vector (e.g. 把 LN2 output
误加进 merge, 或者 attn_concat 的 raw V 残留在 L1 没被 O proj 覆盖).
diff first 8 ≈ [0.10, 0.11, -0.24, 0.05, 0.94, 0.11, -1.17, -0.18] — 与
LN1[4]=0.928 等局部 match, 但全 vector 不 match.

## 行动项

### Step 126 验证 H125-C — sim FFN_down 输出独立比对

修改 `/tmp/claude-0/step124_op_dump.py` 在 FFN_down 完成 (即 sim 后续某 BARRIER
之前) 抓 hidden_dim row-shard L1[0..8]. 对比 HF FFN_down. 
若 sim FFN_down ≠ HF FFN_down, broken 在 FFN_down GEMM (linalg lowering 或
sim MAC 单元处理 ffn_dim*hidden_dim shape 异常).

### Step 127 看 sim 3480 vs HF mlp+attn 的 row-by-row 比例

- 列出 sim 3480 全 512 elements 与 HF FFN_down + O_proj 的 element-ratio /
  diff vector. 若 diff = 某 fixed vector (e.g. = LN2 output × scalar), 即
  锁定 sim 多 / 错加了 LN2.
- 若 diff = 第 N PLLU 的 buffer 残留, 锁定 buffer 选择错.

### Step 128 sim 微程序末尾静态审

读 layer 0 .pllu 末尾 ~50 instructions, 看 elementwise add 用什么 src
buffers. 对比 lowering 的 InputLoad attn_out_slot2 → add (mlp + attn_out)
的实际 .pllu 实现.

## 工作区状态

- `/tmp/claude-0/step124_op_dump.py` 保留作复现 sim dump 工具
- `/tmp/layer0_op_dumps.npz` 保留 18 snapshots
- `/tmp/claude-0/step124b_hf_hook_compare.py` 保留 HF reference 比对
- 无 sim/RTL/compiler 代码改动
- finding (本文件) + PROGRESS 更新

## 时间花费

- Step 125a 验证 weight 加载 (gamma/beta bit-exact): 25 min
- Step 125b 验证 FFN weights (bit-exact): 10 min
- 发现 col-shard layout 误判 + FFN_up 实际 PASS: 30 min
- 锁定 broken 在 sim 3480 final merge: 15 min
- 写 finding: 25 min
