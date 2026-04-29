---
name: Step 129 RT-SIM-1 — broadcast 路径正确, broken 在 FFN_down GEMM 内部更深层
description: 修正 Step 128 — cyc 3434 全 PLLU L1[0..8] = ffn[0..7] 是正常 broadcast (each PLLU 持 full ffn=2048), 不是 broken; 真正 broken 在 GEMM 计算内部, sim PLLU 0 输出 ≠ HF FFN_down 任何 8-window (best cos 0.87 at offset 142)
type: project
---

# Step 129 / RT-SIM-1 — broadcast 正确, broken 在 GEMM 内部

## 修正 Step 128 假设

Step 128 假设 cyc 3434 时 64 PLLU L1[0..8] 全 identical 是 broadcast 错位.
但仔细分析:
- L1[0..8] 全 identical = ffn[0..7] (PLLU 0 col-shard first 8)
- 这是 *正常* broadcast — each PLLU L1[0..8] 持 full ffn=2048 的 first 8
- BARRIER 0x0800 后, sim refresh_dims=2048 触发 gather (L1 col-shard → L2 拼接 full)
- 后续 PC 1026 DMA_REQ direction=2 (L2_TO_L1), each PLLU 拉 full ffn=2048 from L2

cyc 3434 时各 PLLU L1[0..32] 持 full ffn[0..31], 各 PLLU L1[32..64] 持 ffn[32..63]
等. 即 each PLLU 持 same ffn (broadcast 正确). cyc 3437 (LOOP body) 各
PLLU L1 不同是 own partial sum 累加.

## 真正 broken: GEMM 计算输出错

Step 129 验证 sim PLLU 0 first 8 (cyc 3465 sim FFN_down + bias):
```
sim_p0 = [0.12103, -0.04956, -0.6196, -0.2264, 1.045, 0.05853, -1.2451, -0.31494]
HF FFN_down[0:8]  = [0.0284, -0.1368, -0.3599, -0.2638, 0.1091, -0.0498, -0.0835, -0.1348]
```

scan HF FFN_down 全 512 找 best 8-window match:
- best at HF[142:150], cos=0.87, ratio inconsistent [1.17, -0.35, 5.24, 4.55, ...]

sim PLLU 0 输出不对应 HF FFN_down 任何 8-window. 即 sim PLLU 0 的 8 个
hidden row partial sums 与 HF FFN_down 对应 row 的 full sum 不匹配.

## broken 候选根因 (待 Step 130+ 验证)

### H129-A: weight slice 加载错位

PLLU i 应持 W_down[i*8:i*8+8, :] (8 hidden rows × 2048 ffn). DMA pattern
PC 1031/1044/1054 拉的 W slice 偏移可能错, 加载了错的 hidden row weights.

### H129-B: MAC accum_fp16 跨 MAC_START 没正确 reset

3 次 MAC_START 用 mode 2 (accum=0) / 6 (accum=1) / 22 (accum=1). PC 1036
mode 2 应该清 accum, 但如果 sim 在 mode 切换时不 reset, K-tile 累加多.

### H129-C: input_addr 偏移让 MAC 读错 activation slice

MAC_START R8 (weight L1), R9 (activation L1). 如果 R9 在 each MAC_START
时偏移不对, MAC 读的 activation 不是 own col-shard 的 32 elements
而是 wrong region.

### H129-D: cross-PLLU mesh exchange 错

PLLU 持 row-shard hidden output, 但 ffn col-shard MAC 累加. 如果需要
cross-PLLU partial sum exchange (sum 64 PLLU 各自 K-shard 结果), 而 sim
的 mesh broadcast 错, 就 errored.

## 行动项

### Step 130 ssim 加 weight slice trace

monkey-patch sim DmaController.transfer 记录每次 DRAM→L1 拉的 dram_addr
+ length + write_offset. 验证 PLLU i 的 W_down DMA 是 own row range
W_down[i*8:i*8+8, :].

### Step 131 验证 MAC accum reset

monkey-patch sim MacArray.compute 记录每次调用前 self.accum_fp16 的值.
看 mode=2 时是否真 reset 到 0.

### Step 132 用 numpy 复现 sim FFN_down 计算

从 sim 抓 PLLU 0 完整 W_down + activation 输入, 用 numpy 直接做 GEMM
对比 sim 实际输出. 如果 numpy 输出 = sim 输出 ≠ HF, broken 在 weight
加载. 如果 numpy 输出 = HF ≠ sim, broken 在 sim mac.compute (但 sim 有
1816/1816 unit tests PASS).

## 状态总结 (RT-SIM-1 累计 ~8h)

```
Step 122-123: 锁定 sim broken, 静态审 lowering OK
Step 124-125: op-level dump, attention/FFN_up cos > 0.998, broken 在 final merge
Step 126: cycle-tick dump 锁定 PC 1025-1064 FFN_down GEMM
Step 127: LOOP body 静态审, 256 K-tile 累加正确
Step 128: MAC.compute hook + cross-PLLU L1 dump
Step 129: 修正 Step 128 broadcast 假设, broken 在 GEMM 内部
```

修复需要 sim 内部 trace W/A/accum, 单次会话不够, 建议 Step 130+
继续或暂停换其他任务.

## 工作区状态

- /tmp/claude-0/step124-128_*.py 保留作 trace 工具基础
- /tmp/layer0_op_dumps.npz / layer0_cycle_dumps.npz 保留
- 无 sim/RTL/compiler 代码改动 (修复未实施)
- finding (本文件) + PROGRESS 更新
