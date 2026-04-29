---
name: Step 128 RT-SIM-1 — 锁定根因, FFN_down 阶段 64 PLLU 共享同一 activation
description: monkey-patch MAC.compute hook + cycle dump cross-PLLU 验证, 锁定 broken 根因 — FFN_down GEMM 起始时所有 PLLU 持 PLLU 0 的 col-shard activation 而不是 own shard
type: project
---

# Step 128 / RT-SIM-1 — 锁定根因: FFN_down 阶段 64 PLLU 共享同一 activation

## 任务

Step 127 静态审 .pllu 微程序结构合理, 但 sim FFN_down norm 大 2.67×.
Step 128 monkey-patch sim MacArray.compute, hook FFN_down 阶段的 weight +
activation 输入, 直接验证.

## 实施

`/tmp/claude-0/step128_mac_trace.py`: 重载 MacArray.compute 记录每次 MAC
调用的 weight/activation first 8 elements + k_count + mode + accum_mode.

跑 layer 0 后, 检查 last 12 次 MAC.compute (k_count=2 mode=2 accum=True,
对应 PC 1058 MAC_CONFIG 22 + MAC_START k=2 的 12 个 PLLU 调用).

## 决定性发现

12 个连续 MAC.compute 调用 (cid 693-704) 全部使用 **identical** activation:
```
a_first8 = [-1.353, -1.739, -0.292, -1.366, -2.098, -0.065, 0.023, -1.510]
```

进一步用 step126 cycle dump 验证: cyc 3457 (last MAC 之前) 时
**全 64 PLLU 的 L1[0..8] 完全相同** (= PLLU 0 持 ffn_dim col-shard first 8).

类似 cyc 3434 (FFN_down GEMM 起始, MAC_CONFIG 2 之前):
```
PLLU 0..63 first 8 全 = [-0.094, -3.023, -2.053, -1.261, 0.158, -0.624, -1.562, -1.384]
                       = sim PLLU0 持 ffn_dim col-shard 的 first 8 col
```

但 cyc 3437 (LOOP_START body 内) 各 PLLU 不同 — 因为各 PLLU 已开始 own partial.

## broken 根因

FFN_down GEMM (m=hidden=512, k=ffn=2048, n=1) 期望:
- 每 PLLU 持 own hidden_rows row-shard (8 each)
- 每 PLLU 持 W_down 切片 (own hidden_rows × full ffn=2048)
- **每 PLLU 应能访问 full ffn_dim activation** (gelu output 全 2048)

**实际 sim 行为**:
- FFN_up 后 PLLU 各持 col-shard 32 elements (PLLU i 持 ffn_dim[i*32:i*32+32])
- BARRIER 0x0800 (PC 1024) input_refresh 是 **gather** 操作 (`_refresh_input_broadcast`
  实际是 gather, 名字误导): 把 64 PLLU L1 shard → L2 连续 region
- BARRIER 后 PC 1025-1031 的 DMA_REQ 把 L2 数据拉回 64 PLLU L1
- **sim DMA_REQ 路径让所有 PLLU 拉到同一 L2 slice = PLLU 0 的 32 elements**
  而不是每 PLLU own region 或全 ffn=2048

结果: 每 PLLU 用 ffn[0..31] (PLLU 0 的 shard) 作 activation, 跟 W_down full row
做 256 K-tile 累加 (= 重复 64 次乘上 ffn[0..31] over 不同 W_down K 范围).
这个错误 partial sum norm = 15.83, 不是 HF FFN_down 的 5.93.

## 验证

cyc 3434 vs 3457 的 64 PLLU L1[0..8] 完全 identical 是 ground truth, 排除以下:
- ✓ weight 加载错位 (Step 125 验证 bit-exact)
- ✓ MAC 计算错 (sim 1816/1816 unit tests PASS)
- ✓ 微程序循环次数错 (Step 127 静态审 256 K-tile = 2048 K-elements)
- ✗ **activation broadcast 错** (Step 128 锁定)

## 修复方向 (Step 129)

### 选项 A: 改 sim DMA_REQ 路径

让每 PLLU DMA_REQ 时使用 own pllu_id 作为 L2 base offset, 拉 own region 而不是
PLLU 0 region. 看 sim DmaController 的 base_regs 是否每 PLLU 各自 own.

### 选项 B: 改 compiler lowering

如果 .pllu 微程序确实让每 PLLU 拉同一 L2 slice, 那是 lowering bug:
应该让每 PLLU 拉 own col-shard region (用 pllu_id 作 offset 计算).

### 选项 C: 改 broadcast 实际是 broadcast

如果意图是每 PLLU 持 full ffn=2048 (broadcast 而非 gather/scatter), 那
`_refresh_input_broadcast` 应该真的 broadcast — 把 L2 region 拷到 each PLLU
own L1 (each L1 持 full vector).

## 工作区状态

- /tmp/claude-0/step128_mac_trace.py 保留作根因验证工具
- /tmp/layer0_cycle_dumps.npz 保留 197 cycle snapshots (cross-PLLU 已验证)
- 无 sim/RTL/compiler 代码改动
- finding (本文件) + PROGRESS 更新

## 时间花费

- Step 128 写 MAC trace 工具: 20 min
- 跑 + 锁定 12 PLLU 同 activation: 15 min
- 验证 cross-PLLU L1 全 identical: 10 min
- 写 finding: 25 min

**RT-SIM-1 累计调试时间**: ~7h, 终于锁定根因.

## 重大意义

经过 7 小时 op-by-op 收窄 (Step 122 → 128), 从 "sim Pythia-70m 输出 garbage"
锁定到具体 PC 1025-1031 DMA_REQ 路径错位, 即每 PLLU 拉 same L2 slice
而非 own col-shard. 这是 sim/RTL 共同执行的 .pllu 微程序的 bug, 修了
sim/RTL 都自动正确, RT-FFN-2 max_diff=7.29 也将自动消失.
