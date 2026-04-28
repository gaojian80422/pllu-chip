---
name: Step 117 RT-FFN-2 — HJ-D7 修复无效, 假设证伪
description: Sequencer 加 dmaOutstanding counter 让 DMA_WAIT 等 outstanding 全部完成, fullsim 实测 layer 0 max_diff=7.2871 与 baseline 完全相同, HJ-D7 证伪
type: project
---

# Step 117 / RT-FFN-2 — HJ-D7 修复无效

## 任务

Step 114 推定 HJ-D7 (DMA_WAIT spurious done): pllu 0 在 layer setup 入队
backlog DMA, V MAC region ctrl 0 仍在处理早期 desc, DMA_WAIT 用 backlog
desc 的 done 提前放行. Step 116 修复 Sequencer.scala 加 dmaOutstanding
counter, DMA_WAIT 等 outstanding==0 才解 stall. 跑 fullsim 验证.

## 修复实施 (Step 116)

`Sequencer.scala`:
```scala
val dmaOutstanding = Reg(UInt(4 bits)) init(0)
val dmaReqExec = running && !haltedReg && deValid && !flushNext && !isStalled &&
                 (d.isDmaReq || d.isDmaReq2d)
when(dmaReqExec && io.dma.done) {
  dmaOutstanding := dmaOutstanding  // hold
} elsewhen(dmaReqExec) {
  dmaOutstanding := dmaOutstanding + 1
} elsewhen(io.dma.done && dmaOutstanding =/= 0) {
  dmaOutstanding := dmaOutstanding - 1
}

// DMA_WAIT 解 stall 改为:
is(1) { when(dmaOutstanding === 0 || (dmaOutstanding === 1 && io.dma.done)) {
          stallWait := 0; waitDmaLatched := False } }
```

Verilog 重生成确认 dmaOutstanding 信号 + 增减逻辑 + 解 stall 条件应用 OK.
sim_build_fullsim 重建 + 跑 fullsim layer 0 (1h).

## 实测结果

```
[layer 0] MISMATCH: 512/512 max_diff=7.2871 mean_diff=0.533281
per-layer max_diff: ['7.2871']
```

**与 baseline (Step 100/104/107) 完全相同**. fix **无效**.

## HJ-D7 证伪

DMA_WAIT spurious done 不是 RT-FFN-2 root cause. 可能原因:

1. **pllu 0 实际无 layer setup backlog**: dmaOutstanding 在 V MAC region 始终 ≤ 1, fix 没改变行为.
2. **ctrl 0 处理的 src=0x020000 desc 不是 pllu 0 backlog**, 是 ctrl 0 处理别 pllu (5/8/15) 的 desc 路由错把 portB write 写到 pllu 0 (scatterReq 路由 bug).
3. **Step 113 trace 中 ctrl 0 desc.plluId 实际不是 0**: 需要新 probe 监听 desc.plluId 与 portB scatter routing.

## 排除累计 (13)

H1/H1'/H2/H3/H4/H5/H6-HA/HZ-A/HZ-B/HZ-C/HJ-A/HJ-D-bus-race/HJ-D3-RAW/**HJ-D7-DMA-WAIT-spurious**.

## fix 保留 (semantically correct)

dmaOutstanding counter 在 Sequencer.scala 保留, 因为它是 semantically
correct improvement (DMA_WAIT 应等 self desc 全部完成才放行). 即使不影响
RT-FFN-2, 它防止未来其他 spurious done 路径出现. 单元 test 跑过保证不破坏
现有功能.

## Step 118 推荐 (重新探索 root cause)

1. **probe ctrl 0 desc.plluId**: 监听 dmaController_4.curDesc.plluId 在 V MAC region 的实际值. 若不是 0, 说明 ctrl 0 处理别 pllu 的 desc, portB 路由问题.
2. **probe portB scatterReq routing**: 监听 PlluFullSimTop.v 内 plluCluster_1.io_dmaScatterReq_0 (pllu 0 的 scatterReq), 看在 V MAC region 何时 fire, 是否与 ctrl 0 处理 pllu 0 desc 匹配.
3. **新假设 HJ-D8**: 多 ctrl 共享 portB 路由 bus, scatterReq guard 用 `localPlluId === U(j)` 但 ctrl 0/1/2/3 同时活跃时, 多个 ctrl 的 scatterWr/Addr/WrData 可能 mux conflict. 静态审 PlluCluster 的 scatterReq broadcast.
