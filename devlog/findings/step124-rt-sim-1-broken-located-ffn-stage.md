---
name: Step 124 RT-SIM-1 — broken 锁定 FFN 阶段, attention 全 PASS
description: op-level dump + HF forward hooks 比对, attention 全段 cos>0.998, broken 起点 FFN_up cos=0.616, LN2 norm 偏低 17% 是辅助线索
type: project
---

# Step 124 / RT-SIM-1 — broken 锁定 FFN 阶段

## 任务

Step 123 静态审 PASS, broken 在 op 内部. Step 124 写 op-level dump 工具,
sim 跑 layer 0 在每 BARRIER release 抓 L1/L2 snapshot, HF 同 prompt 用
forward hooks 抓中间 tensor, 逐 op 比对 cos.

## 工具实现

`/tmp/claude-0/step124_op_dump.py`: inline 复制 _run_single_token_attention
run loop, 在 barrier_is_released() 时:
1. 抓 L1[0..hidden] 每 PLLU 的 first 8 word (= 64×8 = 512 elements)
2. 处理 ATTN_*_HEAD_REMAP_MARKER 时另抓 L2 attention_headbuf 的 q/k/v 各 head
3. 处理 ATTN_OUTPUT_CONCAT_MARKER 时另抓 L2 input_l2_base concat 结果
4. 跑 layer 0 (~3500 cycles) save 18 snapshots 到 npz

`/tmp/claude-0/step124b_hf_hook_compare.py`: HF Pythia-70m fp32 forward,
hook layer 0 input_layernorm / query_key_value / dense / post_attention_layernorm /
mlp.dense_h_to_4h / mlp.act / mlp.dense_4h_to_h, 抓 fp32 tensor, 与 sim 对应
snapshot 比对 cos / max_diff / norm.

## 锁定结果

| Op (sim cycle) | cos vs HF | sim_norm | hf_norm | 状态 |
|---|---|---|---|---|
| LN1 (1402) | 0.99976 | 21.57 | 21.36 | ✓ |
| Q proj (1426) | 0.99972 | 32.27 | 32.84 | ✓ |
| K proj (1449) | 0.99997 | 83.24 | 83.37 | ✓ |
| V proj (1519) | 0.99932 | 10.53 | 10.40 | ✓ |
| K head_buf | 0.99997 | 83.24 | 83.37 | ✓ |
| Q head_buf | 0.99972 | 32.27 | 32.84 | ✓ |
| attn_concat (=V) | 0.99932 | 10.53 | 10.40 | ✓ |
| O proj (1894) | 0.99861 | 5.24 | 5.21 | ✓ |
| **LN2 (3294)** | **0.99993** | **22.74** | **27.40** | ⚠ norm 偏低 17% |
| **FFN_up first 512 (3425)** | **0.616** | 30.84 | 37.90 | ✗ broken |
| post-FFN merge (3480) | 0.506 | 16.71 | 5.93 | ✗ |
| layer 0 final (3495) | 0.534 | 16.75 | 8.86 | ✗ |

**两个独立线索**:

### 线索 1: LN2 norm 偏低 17%, cos≈1.0

- LN2 cos=0.99993 表明 LN 算法本身正确 (mean/variance/eps 计算路径 OK)
- 但 norm 偏低 17% 说明 **gamma 系数偏低**
- LN1 (gamma=input_layernorm.weight) 通过 norm match
- LN2 (gamma=post_attention_layernorm.weight) 偏低
- **假设**: sim 加载的 gamma2 错位 (e.g. dma_gamma_order 顺序错 / packing 偏移错)
  或 post_attention_layernorm 的 weight 实际上加载了某个其他 weight

### 线索 2: FFN_up cos=0.616 突崩

- FFN_up = LN2 @ W_up + b_up, 输出 ffn_dim=2048 (sim L1[0] dump 只见 first 512)
- cos=0.616 即 first 512 与 HF first 512 严重 diverge
- LN2 输出基本对 (cos≈1.0) — 输入正常
- **假设**: W_up 加载错位 (e.g. weight 转置 / row/column major 错 / DRAM offset
  错 / per-PLLU shard layout 错), 或 FFN_up 微程序的 GEMM 实现错

### 后续 op 偏差

- post-FFN merge cos=0.506 norm=16.71 vs HF=5.93 大 2.8× → 既然 FFN 错,
  最终 merge (= O_proj + FFN_down + x) 错是自然下游
- layer 0 final norm=16.75 vs HF 8.86 ratio 1.89 → 同上

## 行动项

### Step 125a 验证线索 1 (LN2 gamma)

读 fixture compiled/weights.bin + HF Pythia-70m post_attention_layernorm.weight,
对比 layer 0 gamma2 是否 bit-exact. 若不对, 排查 `scripts/compile_model.py`
的 dma_gamma_order / `_pack_pllu_dram_weights` 切片.

### Step 125b 验证线索 2 (FFN_up weight)

读 fixture weights.bin + HF mlp.dense_h_to_4h.weight, 对比 W_up 加载是否对.
W_up shape [2048, 512] 切到 64 PLLU 每 PLLU 32 row, sim 读取顺序需匹配.

### Step 125c 检查 sim FFN_up GEMM 微程序

若权重正确, 则 broken 在 FFN_up GEMM 的 .pllu 微程序 — 看 `linalg_to_pllu_high.py`
的 GemmOp.build(m=1, k=512, n=2048) 在 hidden→ffn 上的 lowering, 与
M-tiling/K-tiling 是否匹配 sim MAC 单元行为.

## 工作区状态

- /tmp/claude-0/step124*.py 保留作 op-level 调试基础设施
- /tmp/layer0_op_dumps.npz 保留作复现用 sim snapshot
- 无 sim/RTL/compiler 代码改动
- finding (本文件) + PROGRESS 更新

## 时间花费

- 写 op-level dump 工具: 30 min
- 写 HF hook compare: 25 min
- 跑 + 分析锁定: 15 min
- 写 finding: 20 min
