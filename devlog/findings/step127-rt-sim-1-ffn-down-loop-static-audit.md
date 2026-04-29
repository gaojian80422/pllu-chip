---
name: Step 127 RT-SIM-1 — FFN_down LOOP body 静态审, 累加层级 2 次 MAC_START
description: PC 1036-1048 LOOP body 静态分析, 总 MAC_START=2 次, 每次处理 K_tile, sim 错位行为不能由简单整数倍累加解释
type: project
---

# Step 127 / RT-SIM-1 — FFN_down LOOP body 静态审

## 任务

Step 126 锁定 broken 在 PC 1025-1064 FFN_down GEMM. 静态审 LOOP body 看
累加次数与期望对比, 进一步排查没有 op-by-op cycle dump 能直接诊断的部分.

## .pllu PC 1024-1085 末尾微程序结构 (反汇编)

```
1024: BARRIER 2048               # 0x0800 — FFN_up + bias + GeLU 完成
1025-1027: DMA_REQ + DMA_WAIT    # 第 1 次 weight slice 拉取
1028-1033: load + DMA + SWAP     # 切换 weight buffer
1034: LOAD_L1 R12, R3, 69
1035: MAC_CONFIG 2
1036: MAC_START R8, R9, 127      # 第 1 次 MAC accumulate (K-tile=8/16)
1037: LOOP_START 1               # body 跑 1 次
1038: MOVE
1039: LOOP_START 1               # 嵌套 LOOP body 跑 1 次
1040: DMA_REQ R10, R9, 11391     # 拉 W slice
1041: DMA_WAIT
1042-1043: ADD_R + ADD_R
1044: DMA_REQ R7, R8, 1016
1045: DMA_WAIT
1046: SWAP_BUFFER
1047: MAC_CONFIG 6
1048: MAC_START R8, R9, 127      # 第 2 次 MAC accumulate
1049: LOOP_END
1050: NOP
1051-1056: DMA + SWAP            # 第 3 次 weight setup
1057: MAC_CONFIG 22
1058: MAC_START R8, R9, 2        # 第 3 次 MAC accumulate (imm=2 不同!)
1059-1062: bias DMA load
1063: LOAD_IMM R12, 2320
1064: VEC_OP R5, R5, R12, 0      # +bias
1065-1073: DMA + VEC ADD attn    # +attn
1074: BARRIER 512                # cyc 3480 dump (mlp+attn merge1)
1075-1083: DMA + VEC ADD x       # +x
1084: BARRIER 512                # cyc 3495 dump (final)
1085: HALT
```

## LOOP_START 语义 (sim/sequencer.py:495)

```python
LOOP_START imm: lc_reg = imm  → body 跑 imm 次 (LOOP_END 时 count=imm-1)
LOOP_START 1: body 跑 1 次
```

PC 1037 LOOP_START 1: body (PC 1038-1048) 跑 1 次, 内含 PC 1039 LOOP_START 1 嵌套
也 跑 1 次 (PC 1040-1048).

## MAC_START 总数 = 3

- PC 1036: MAC_START 第 1 次 (K-tile #0)
- PC 1048: MAC_START 第 2 次 (K-tile #1, LOOP body 内)
- PC 1058: MAC_START 第 3 次 (K-tile #2 with MAC_CONFIG 22 ≠ 前两次的 2/6)

每 PLLU 持 ffn_dim col-shard 32 elements. 3 次 MAC_START × K-tile=8 = 24 K elements.
**但 32 != 24** — 可能少累加了 8 K elements! 或者 K-tile 实际 = 16 (3×16=48, 也不对).

或者 MAC_CONFIG 2/6/22 表示不同 tile 模式 (e.g. K=8/8/16), total=32. 这需要看
MAC_CONFIG opcode 含义.

## sim FFN_down 偏差 (Step 125-126 数据)

- sim FFN_down + bias norm = 15.83
- HF FFN_down norm = 5.93
- ratio sim/HF = 2.67×

试 hypothesis 验证:
- "PLLU partial sum no-reduce": cos=0.137, norm 2.47 (太小)
- "K range 仅 first 512": cos=0.25, norm 3.0 (也太小)
- LSQ on HF candidates: residual 14, 不能由 HF tensor 线性组合解释

## 可能的 broken 模式 (待 Step 128+ 验证)

### H127-A: cross-PLLU mesh reduce 累加错误

Mesh broadcast 应该把 64 PLLU 的 partial sum 累加到对应 hidden_row owner.
若 mesh 路由 / barrier 错, 某些 partial 被多次累加, 或加错 PLLU.

### H127-B: Weight buffer / activation buffer 串扰

DMA + SWAP_BUFFER 序列 (PC 1028, 1033, 1046, 1056) 可能让 weight buf 与
activation buf 混淆, MAC accumulate 错的 weight slice.

### H127-C: MAC_CONFIG 模式不一致

3 次 MAC_START 用 MAC_CONFIG 2 / 6 / 22 三种模式, 各模式 K_tile / accumulate
策略可能不同. 若编译器配错某 mode, MAC 内部 reduce 错次数.

## 行动项

### Step 128 cycle dump LOOP body 内层

扩 cycle-tick range 到 cyc 3434-3458 (PC 1037-1049 LOOP body) 每 cycle dump
PLLU0 R5/R8/R9/R10 寄存器值, 看 MAC accumulate 进度.

### Step 129 静态读 MAC_CONFIG 2/6/22 含义

看 sim/mac.py 的 MAC_CONFIG handling, 看 imm=2/6/22 三种 mode 的 K-tile /
M-tile 配置, 看是否覆盖 ffn=32 col-shard 完整范围.

### Step 130 mesh broadcast trace

在 sim 加 mesh tick 的 trace, 跑 layer 0 看 cyc 3460-3475 之间 mesh
broadcast 哪些 partial sums 累加到 PLLU0, 是否 wrong PLLU contributes.

## 工作区状态

- /tmp/claude-0/step126_cycle_tick_dump.py 保留
- /tmp/layer0_cycle_dumps.npz 保留 197 cycle snapshots
- 无 sim/RTL/compiler 代码改动
- finding (本文件) + PROGRESS 更新

## 时间花费 (累计 RT-SIM-1)

- Step 122 paradigm shift: 30 min
- Step 123 静态审: 1.5h
- Step 124 op-level dump 工具: 1h
- Step 125 weight 验证 + col-shard 修正: 1.5h
- Step 126 cycle-tick dump: 1h
- Step 127 LOOP 静态审 + 多 hypothesis 排查: 1h

总计本会话 RT-SIM-1: ~6h, 锁定到 PC 1025-1064 FFN_down GEMM, 但具体根因
(K-tile / mesh reduce / MAC mode) 需进一步 trace.
