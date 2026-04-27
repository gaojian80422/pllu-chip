---
name: Step 109 RT-FFN-2 DMA write trace 证据
description: V MAC window L1 word 变化 trace 证实 DMA pc=324 实际执行, 但 phys1 word 0 与 Python sim 不一致, bug 推到上游 L2[0] 数据差异
type: project
---

# Step 109 / RT-FFN-2 — DMA L1 write trace + 上游证据链推进

## 任务

Step 108 触发 Phase 4.5 (3 个假设证伪), 缺关键诊断: RTL layer 0 V MAC
window 内 DMA 实际写 L1 哪里. Step 109 加 L1 word change monitor probe
+ FULLSIM_MAX_LAYERS=1 (1h fullsim, 不再 5h), 直接观测 DMA 写入轨迹.

## 关键证据 — fullsim layer 0 在 pc=280..345 区间 L1 写入 trace

### 监听设置

`_dma_write_event_monitor` (test_model_rtl.py): 每 cycle 在 pc=280..345 区间
读 pllu0 的 L1 mem array 物理 word 0..63 (即 phys 0/1 的 byte 0..1024),
对比上次值, 变化则 log.

### 实测事件 (除 pc=280 baseline 外)

| 时间 (ns) | pc | ab | 写入位置 | data fp16 | 来源 |
|-----------|----|----|---------|-----------|------|
| 225514 | 328 | 0 | **phys1 word 1** | `[2.9141, 0.6943, 1.0205, ...]` | **DMA pc=324** |
| 225522 | 328 | 0 | phys1 word 2 | `[-0.4583, 0.6733, ...]` | DMA |
| 225530 | 328 | 0 | phys1 word 3 | `[-0.5039, 0.0057, 1.3828, ...]` | DMA |
| 225538 | 328 | 0 | phys1 word 4 | `[-0.3687, -0.0589, 0.9668, ...]` | DMA |
| 225546 | 328 | 0 | phys1 word 5 | `[0.1785, 0.5532, ...]` | DMA |
| 225554 | 328 | 0 | phys1 word 6 | `[0.1218, -0.7769, ...]` | DMA |
| 225562 | 328 | 0 | phys1 word 7 | `[-0.2473, 1.0518, ...]` | DMA |
| 281058 | 336 | 1 | phys1 word 0 | `[0.1816, -0.3494, -0.0323, -0.6768, ...]` | **MAC output** |
| 312082 | 342 | 1 | phys1 word 0 | `[0.1763, -0.311, -0.02, -0.6738, ...]` | VEC_OP output |

每 4 cycles 一个 word, sequential — 这是 DmaController.scala
`is(2'b10)` 路径的 transfer pattern: `l2Req → l2Grant → WAIT_DATA → l1Req → l1Grant → l1AddrReg += 16`.

### 关键负证据

**phys1 word 0 在 V MAC window 内**只**被 MAC (pc=336) 和 VEC (pc=342) 写过,
DMA 没触发 word 0 的 value change 事件**.

**phys0 word 0 整个 window 完全不变**.

## 推理: 假设 + 证伪/证实

### HZ-A: DMA 跳过 word 0 (DmaController bug)

DmaController DISPATCH_SETUP for L2→L1 (DmaController.scala:428-432):
```scala
is(U"2'b10") {
  l2AddrReg := desc.srcOffset.resize(23 bits)
  l1AddrReg := desc.dstAddr.resize(16 bits)  // dstAddr = R9×16 = 0
}
bytesRemaining := (desc.length << 4).resize(14 bits)
readPhase := True
```

TRANSFER state 写阶段 (line 320-330):
```scala
io.l1Addr := l1AddrReg
io.l1WrData := readDataBuf
when(io.l1Grant) {
  l2AddrReg += 16
  l1AddrReg += 16   // 写完后 +16
  bytesLeft -= 16
  readPhase := True
}
```

理论上首次写: l1AddrReg=0 → 写 word 0 (byte 0..15). 然后 += 16 → word 1.
**这个逻辑正确, 不应跳过 word 0**.

→ **HZ-A 排除**.

### HZ-B: DMA 写了 word 0 但数据等于 phys1 word 0 初始值, probe 用 diff 检测漏掉

probe 实现: `if p1 != last_phys1[widx]: log change`. 等值写入不触发 event.

**phys1 word 0 初始值 (RTL pc=280) = `[-0.0665, -0.1472, -1.3555, 1.1406, -4.6094, ...]`**.

如果 RTL 的 L2[R12=0..16] 内容 = `[-0.0665, ...]` (与 phys1 word 0 初值同), DMA
写入 word 0 时值不变, probe 漏掉. 这是**最可能的解释**.

→ **HZ-B 推定成立** (但需 probe 监听 raw write event 而非 diff 才能确证).

### HZ-C: bug 在更上游 — RTL 的 L2[0..16] 与 Python sim 的 L2[0..16] 不同

**Python sim ref**: pc=326 phys1 word 0 = `[0.2776, -0.2484, -0.0739, 0.2258, 0.9204, 0.057, -0.0197, 0.0956]` (post-DMA value)

**RTL**: pc=326 phys1 word 0 = `[-0.0665, -0.1472, -1.3555, ...]` (pre-DMA initial value, 即使 DMA 写了 word 0 也是写了这个)

**结论**: Python sim 的 L2[0..16] = `[0.2776, ...]`, RTL 的 L2[0..16] = `[-0.0665, ...]`. **两侧 L2[0] 内容不同**.

L2[0..16] 来自更早的 **pc=321 `DMA_REQ R5, R12, 13320`** (direction=L1→L2, dst=L2[R12=0]).

这把 root cause 从 "V MAC 内 DMA bug" 推到 "**attention setup 阶段 L1→L2 store 的 L1 源数据**".

## 真正根因路径 (新假设链)

```
layer 0 max_diff=7.29
    ↑
V MAC pc=333 输出错 (phys1 word 0 = [0.1816,...] vs ref [0.0665,...])
    ↑
V MAC 读 L1[0..1024] 作为 attn_weights, 区域内容错
    ↑
pc=324 DMA L2→L1 把 L2[0..1024] 搬到 L1[0..1024], 源数据错
    ↑
RTL L2[0..16] != Python sim L2[0..16]
    ↑
pc=321 DMA L1→L2 把 L1[R5*16..] 搬到 L2[0..], 写入数据错
    ↑
**pc=311..320 (V MAC entry) 期间 L1[R5*16] 内容在 RTL 与 Python sim 不同**
    ↑
更上游: Q/K MAC 输出 + remap_q/k host scaffolding + softmax 等 attention setup
    步骤的某一步 RTL 与 Python sim 不一致.
```

## Step 110 推荐 (定位上游)

### 优先级 1: 监听 pc=240..325 区间 L1 word 0..15 变化

V MAC 之前 80 个 pc 的 L1[0..256] 写入轨迹. 应该看到 Q MAC 输出/remap/softmax
等步骤的写入事件. 对比 Python sim 同区间, 找首次发散点.

### 优先级 2: dump RTL L2[0..16] 内容 in pc=320..330 window

直接确认 L2[0] 是否真的 = `[-0.0665, ...]` (印证 HZ-B+HZ-C). probe 加
`l2Sram.banks_0_mem_symbol*` 读取.

### 优先级 3: probe 改成 raw L1 write event monitor (不用 value diff)

监听 `l1Sram.io.dmaWr / portA_wrEn` signal, 每 wr=1 cycle 记录 (addr, data),
即使 data 等于 old value 也 log. 这能确证 word 0 被 DMA 写过.

## 工作区状态 (本 step 改动)

- `test/cocotb_tests/test_model_rtl.py` — `_dma_write_event_monitor` 改为 L1
  word change monitor (Step 109 v2 → v3). 监听 64 words × 2 phys halves.
- `/tmp/claude-0/step109-fullsim-v3.txt` (142 KB) — fullsim layer 0 完整 log,
  含 137 个 l1-chg events
- 未 commit. RTL / 编译器 / TDD 测试不变 (Step 108 单元 test 仍 PASS 作回归)

## 时间花费

- Step 109 v1 实施: 30 min (signal access fail, 0 events)
- v2 修复: 15 min + 1h fullsim (4 events)
- v3 扩展 64 words: 5 min + 1h fullsim (137 events)
- 分析: 30 min
- 总: ~3h
