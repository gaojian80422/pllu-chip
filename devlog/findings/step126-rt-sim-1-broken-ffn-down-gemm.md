---
name: Step 126 RT-SIM-1 — broken 锁定 FFN_down GEMM 微程序 (PC 1025-1064)
description: cycle-tick dump 锁定 sim FFN_down 输出 norm=15.83 vs HF=5.93 大 2.67×, broken 在 .pllu PC 1025-1064 的 FFN_down GEMM(m=512, k=2048, n=1) 内部 K-tile 累加 / cross-PLLU reduce
type: project
---

# Step 126 / RT-SIM-1 — broken 锁定 FFN_down GEMM 微程序

## 任务

Step 125 锁定 broken 在 sim cyc 3480 (mlp_out + attn_out merge1), 但
推断 sim FFN_down norm=15.83 vs HF=5.93 (2.67×) 不能由任何 HF 中间
tensor 简单组合解释. Step 126 用 cycle-tick dump 在 cyc 3300-3520
范围每 cycle 抓 L1[0..32] per PLLU + PLLU0 PC, 锁定具体 .pllu PC 范围.

## 工具

`/tmp/claude-0/step126_cycle_tick_dump.py`: 在 sim run loop 内的 TICK_RANGE
区间, 每 cycle 抓 64 PLLU L1[0..32] + PLLU0 sequencer.pc.

## 关键 PC-norm-first8 timeline (PLLU0 视角)

```
cyc 3294 PC ?    norm=22.74 → LN2 完成 refresh 0x0200
cyc 3402 PC 1007 norm=21.5701 → ?
cyc 3404 PC 1009 norm=22.6117 first8=[1.0, 1.0, ...] → 全 1.0! (= √512)
cyc 3410 PC 1015 norm=30.8401 first8=[-0.094, -3.02, -2.05, -1.26, ...]
        → FFN_up output (col-shard, sim PLLU0 持 ffn_dim[0..31])
cyc 3424 PC 1024 BARRIER 2048 = refresh 0x0800 (sim cyc 3425 dump)
        → FFN_up + bias + GeLU 完成
cyc 3434 PC 1034 norm=35.5261 → MAC_CONFIG 2 起始
cyc 3437 PC 1037 norm=17.5021 first8=[-0.39, -0.47, -0.14, -1.32, ...]
        → FFN_down GEMM 进行中, partial sum
cyc 3447 PC 1047 norm=24.2396 first8=[-2.18, -0.28, ...]
cyc 3449 PC 1049 norm=15.8086 first8=[0.31, 0.13, -0.77, -0.21, ...]
cyc 3457 PC 1057 norm=29.3833 first8=[-1.35, -1.74, ...]
cyc 3459 PC 1059 norm=15.7254 first8=[0.11, -0.05, -0.67, -0.24, 1.08, ...]
cyc 3465 PC 1065 norm=15.8294 first8=[0.12, -0.05, -0.62, -0.23, 1.04, 0.06, -1.24, -0.31]
        → sim FFN_down + bias 完成
cyc 3474 PC 1074 norm=16.7090 first8=[0.20, 0.08, -0.69, 0.057, 0.53, ...]
        → sim 3480 (mlp+attn merge1)  BARRIER 512 (refresh 0x0200)
cyc 3489 PC 1084 norm=16.7548 → sim final layer 0 output BARRIER 512
cyc 3496 PC 1086 HALT
```

## .pllu PC 1024-1065 (FFN_down GEMM 起始-结束)

```
1024: BARRIER 2048           → refresh 0x0800 (FFN_up+bias+GeLU 完成标志)
1025-1027: DMA_REQ + DMA_WAIT  → 拉 W_down weight slice
1028-1033: load + DMA + SWAP_BUFFER
1034: LOAD_L1 R12, R3, 69
1035: MAC_CONFIG 2
1036: MAC_START R8, R9, 127  → 启动 MAC inner loop (127 = K_tile count?)
1037-1064: LOOP_START + body (DMA + MAC accumulate) + LOOP_END
1059: LOAD_L1 R7, R3, 111   → bias load
1060-1062: DMA_REQ + DMA_WAIT
1063: LOAD_IMM R12, 2320   → bias offset
1064: VEC_OP R5, R5, R12, 0 → R5 += bias (FFN_down + bias)
1065: LOAD_IMM16 R10, 512  → 准备 hidden_dim 用作下游 dma 操作
1066-1073: DMA_REQ attn_out + VEC_OP R5+= R6 (mlp + attn merge1)
1074: BARRIER 512 (refresh 0x0200) → sim cyc 3480 dump
1075-1083: DMA_REQ x + VEC_OP R5+= R14 (... + x merge2)
1084: BARRIER 512 (refresh 0x0200) → sim cyc 3495 final
1085: HALT
```

## sim FFN_down 偏差量化

- sim FFN_down + bias norm = 15.83
- HF FFN_down norm = 5.93
- ratio sim/HF = 2.67×
- cos sim_FFN_down vs HF_FFN_down = 0.45 (不是简单缩放)

LSQ 拟合 sim_FFN_down ≈ a*HF_FFN_down + b*HF_O + c*HF_LN2 + ...:
即使最佳缩放, residual norm = 14, 即 sim 不是任何已知 HF tensor 的简单
线性组合.

## broken 范围: PC 1025-1064 FFN_down GEMM 微程序

GEMM(m=512, k=2048, n=1): hidden_dim x ffn_dim x batch=1.
sim 64 PLLU 各持 ffn_dim col-shard 32 elements, 输出回 hidden_dim row-shard
8 elements per PLLU.

需 K-tile inner reduce + cross-PLLU mesh reduce sum:
- 每 PLLU 算 partial sum = sum_(k in own_shard) gelu[k] * W_down[hidden_row, k]
  for hidden_row in own_shard
- 但 PLLU 持 ffn_dim 32 elements != hidden_dim 8 rows. 需 mesh exchange:
  partial 数据 → broadcast 到 right hidden_row owner.

可能的 broken 模式:
1. **K-tile 累加多次**: PC 1037-1058 LOOP body 累加 N 次 (N>正确次数), 导致
   sum 倍增 ~ 2.67×.
2. **Cross-PLLU reduce 错位**: mesh broadcast 把不同 PLLU 的 partial 累加
   到同一 PLLU, 但 mesh 路由 / barrier 错让某些 partial 被累 multiple times.
3. **Weight load 重复**: DMA_REQ 拉的 W_down slice 是某个 row 的而不是 col-shard
   切片. 但 weight bit-exact 验证过 (Step 125), 应该不是.

## 行动项

### Step 127 LOOP body cycle-by-cycle 跟踪

Step 126 cycle dump 范围 cyc 3300-3520, 需扩到 cyc 3437-3465 内层每 cycle
抓 PLLU0 register state (R5/R8/R9/R10/R11) + L1[2320-2330] (FFN_down 写入区).
看 LOOP iteration 数 vs 期待数 (k_tile=8, k_tiles_count=2048/8=256? 或 16?
取决于 k_tile 配置).

### Step 128 静态审 lowering FFN_down GEMM(m=hidden, k=ffn, n=1)

读 `linalg_to_pllu_high.py` GemmOp.build 的 K-tiling 默认值 vs Pythia
ffn_dim=2048 实际 K-tile 配置, 看是否生成正确数量的 LOOP iteration.

### Step 129 比对 attn Q@K^T (PASS) 与 FFN_down (FAIL) GEMM lowering 差异

Q@K^T (m=ms, k=hd=64, n=1, m_symbolic=2, dma_direction=2, activation_source=0):
单 token 时 m=1, k=64. 已 cos > 0.99, 说明 m_symbolic + cross-PLLU 路径正确.
FFN_down (m=512, k=2048, n=1): k 大 32×, m 大 512×. 看 K-tile / M-tile 配置.

## 工作区状态

- /tmp/claude-0/step126_cycle_tick_dump.py 保留作 cycle-tick 调试
- /tmp/layer0_cycle_dumps.npz 保留 197 cycle snapshots
- 无 sim/RTL/compiler 代码改动
- finding (本文件) + PROGRESS 更新

## 时间花费

- Step 126 写 cycle-tick dump 工具: 25 min
- 跑 + 分析 timeline: 15 min
- LSQ + 多 hypothesis 验证: 30 min
- 反汇编 layer 0 末尾 PC: 10 min
- 写 finding: 25 min
