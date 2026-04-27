---
name: Step 110-111 RT-FFN-2 — DMA 走 portB 写 phys0 内容到 phys1 (HJ 新根因)
description: portB scatter DMA 在 pc=324..328 把 L1 phys0 word 0..63 复制到 phys1, 而不是从 L2 加载 attn_weights, 导致 V MAC 读 phys 0 stale 数据
type: project
---

# Step 110-111 / RT-FFN-2 — 新根因 HJ: DMA 走 portB 做 phys0→phys1 self-copy

## 任务

Step 109 用 value-diff probe 看到 phys1 word 1..7 在 pc=328 变化, 但
phys1 word 0 没变. 推定 HZ-A "DMA 跳 word 0". Step 111 用 raw L1 write
event probe (portA + portB) 100% 监听写入信号, 直接证伪 HZ-A, 锁定新根因 HJ.

## 关键证据 (Step 111 v6 raw write monitor)

### 完整 V MAC region pllu0 L1 写入事件 (除 baseline)

```
[l1-wr] portA pc=298 ab=1 phys1[word 0] ← fp16=[-0.0665, -0.1472, -1.3555, 1.1406, -4.6094, -1.7236, -5.0391, 0.5557]
[l1-wr] portA pc=310 ab=1 phys1[word 1] ← fp16=[-0.0699, -0.6133, -0.0239, -2.0879, -1.1924, 4.9336, 4.6445, 7.3516]
[l2-dump] pc=320 L2[0..16] (bank 0 word 0) fp16=[0.2776, -0.2484, -0.0739, 0.2258, 0.9204, 0.057, -0.0197, 0.0956]
[l1-wr] portB pc=328 ab=0 phys1[word 0] ← fp16=[-0.0665, -0.1472, -1.3555, 1.1406, -4.6094, -1.7236, -5.0391, 0.5557]
[l1-wr] portB pc=328 ab=0 phys1[word 1] ← fp16=[2.9141, 0.6943, 1.0205, -0.1732, -0.4265, -0.1895, -0.1425, -0.6274]
[l1-wr] portB pc=328 ab=0 phys1[word 2] ← fp16=[-0.4583, 0.6733, 0.1792, -0.9854, ...]
... (phys1 word 3..10+ 类似)
[l1-wr] portA pc=336 ab=1 phys1[word 0] ← fp16=[0.1816, -0.3494, ...]  (MAC output)
[l1-wr] portA pc=342 ab=1 phys1[word 0] ← fp16=[0.1763, -0.311, ...]   (VEC output)
```

### 决定性观察

1. **portB 在 pc=328 写入 phys1 word 0** = `[-0.0665, ...]` (HZ-A "DMA 跳 word 0" **证伪**)
2. **写入数据 ≠ L2[0..16]** (`[0.2776, ...]`)
3. **portB 写 phys1 word 0..10 全部 = phys 0 baseline 对应 word 内容**:
   - phys1 word 0 ← `[-0.0665, ...]` = phys 0 word 0 baseline
   - phys1 word 1 ← `[2.9141, 0.6943, ...]` = phys 0 word 1 baseline
   - phys1 word 2 ← `[-0.4583, 0.6733, ...]` = phys 0 word 2 baseline
   - ... (Step 110 v4 baseline 已采全 phys 0 word 0..15 数据, 可逐一对照)
4. **L2[0..16] = `[0.2776, ...]` 数据从未被写入 phys1 任何 word**

### 根因结论 HJ

**pc=324 `DMA_REQ R12, R9, 11328` (direction=L2→L1, baseSel=3 L2_DIRECT, dst=L1[0], length=1024B) 实际执行的不是 L2→L1 加载, 而是 L1 phys 0 → L1 phys 1 的本地 self-copy**.

DMA 走的是 portB (scatter port), 不是 portA (normal DMA port). portB 的写 phys 1
正确 (port B XOR ~ab=0 → 翻 MSB), 但 read source **错指向 L1 phys 0**, 而不是 L2.

## 证伪 / 排除累计

| 假设 | 状态 | 证据 |
|------|------|------|
| H1 MAC writeback 竞争 | 排除 | Step 103 单元 bit-exact |
| H1' 累加器残留 | 排除 | Step 105 设计预期 |
| H2 scatter port 污染 | 排除 | Step 104 architecture |
| H3 FP16 RNE | 排除 | Step 82-87 已修 |
| H4 writeAddr=inputAddr 覆盖 | 排除 | Step 106 sim/RTL 同语义 |
| H5 ActBlockReg 残留 | 排除 | FSM 强制 latch |
| H6/HA SWAP guard 阻塞 | 排除 | Step 108 单元 PASS |
| HZ-A DMA 跳 word 0 | **排除 (本 step)** | portB pc=328 写了 word 0 |
| HZ-B L2[0]=残留 | 排除 | Step 110 L2 dump = `[0.2776, ...]` |
| HZ-C L2 上游错 | 排除 | L2 数据正确 |
| **HJ DMA portB self-copy bug** | **当前活跃假设** | Step 111 raw write event 直接观察 |

累计 10 个假设排除, 1 个新假设 HJ.

## Phase 4 — 定位 HJ 实现层级

### 候选位置

1. **PlluCluster 的 DMA arbiter / dispatcher**: Sequencer 发出 `dma.req` 经 `DmaRequestArbiter` 路由. 路由可能错把 normal DMA_REQ 走 scatter portB 路径.
2. **DmaController L1 write port mux**: DmaController 有 `io.l1Req/Wr/Addr/WrData` 输出, PlluCluster 把这些路由到 PlluUnit.dmaL1* (port A) 或 PlluUnit.dmaScatter* (port B). 路由可能基于 direction 或 baseSel.
3. **scatter DMA controller**: 如果 fullsim 有专用 scatter DMA module, 它的 read source 可能默认从 L1 (而不是 L2).

### Step 112 推荐 (验证 HJ + 修复)

A. **PlluCluster 路由 trace probe**: 监听 PlluUnit pllus_0 的 io_dmaScatterReq / io_dmaScatterWr / io_dmaScatterAddr / io_dmaScatterWrData, 看是哪个 module 驱动 portB write
B. **审 PlluCluster.scala 的 dmaScatter 路径**: 找哪个 controller 输出 scatter 写信号, 它的 read source 是 L2 还是 L1
C. **审 DmaController + scatter dispatcher**: 看 normal DMA_REQ direction=L2_TO_L1 是否会被 mistakenly dispatch 到 scatter

### 关键问题

为什么 portB 写入 8 word 的数据正好是 phys 0 baseline word 0..7? 这只可能发生在 portB 的 read source 是 portA mem[0..7] (= phys 0). 即 portB DMA 是个 **L1 内部 phys 0 → phys 1 复制**.

可能场景:
- **scatter DMA 用作 head buffer broadcast**: 把 PLLU 自己的 L1 数据 scatter 到其他 PLLUs (但写入自己 L1 phys 1?)
- **swap 操作误触发**: SWAP_BUFFER 实际启动了 phys 0 → phys 1 的物理复制 (而不是 activeBuf 翻转)
- **某 host scaffolding** 在 BARRIER 时 ATTN_K_HEAD_REMAP_MARKER 触发把 L1 phys 0 内容复制到 phys 1

实际上 pc=328 **正是 attention K/V remap barrier 释放后**! Step 109 v3 看到 `[attn] remap k done` 这种 host scaffolding event. test fixture 的 `_remap_attention_projection` 可能在 RTL 端通过 scatter DMA 模拟 K/V head buffer 写入. 但实测它写到了 L1 phys 1 word 0..7 with **phys 0 word 0..7 内容**, 说明 scaffolding 实现把 L1 → L1 phys-half copy 当作 attn_weights 数据源, 而真正的 attn_weights (在 L2[0..16]) 没用.

## 工作区状态

- `test/cocotb_tests/test_model_rtl.py` — `_dma_write_event_monitor` 升级为 portA+portB raw write event monitor (Step 111 v5/v6)
- `/tmp/claude-0/step111-fullsim-v6.txt` — 完整 V MAC region 写入事件 trace
- 未 commit, RTL/编译器/TDD 测试不动

## 时间花费

- Step 110 v4 (L1 word change + L2 dump): 1h fullsim
- Step 111 v5 (portA raw write): 1h fullsim — 证实 portA 没写 phys1 word 1..7
- Step 111 v6 (+portB raw write): 38min fullsim — **HZ-A 证伪, HJ 锁定**
- 分析: 1h
- 总: ~3h
