---
name: Step 118 RT-FFN-2 HJ-D8 候选 — RoundRobinArbiter winId 与 curDesc.plluId 不一致
description: 静态审 RoundRobinArbiter winId 锁存逻辑 + DmaArbiter plluDone 路由, 发现 winId 跟随 selId 变化, ctrl done 时 winId 可能 ≠ ctrl 处理的 desc.plluId, 导致 done 路由错位
type: project
---

# Step 118 / RT-FFN-2 HJ-D8 候选 — winId 路由 done 与 curDesc.plluId 不一致

## 任务

Step 117 HJ-D7 fix 无效后 (DMA_WAIT 等 outstanding=0 没改变 max_diff),
重新静态审 PlluCluster scatter 路径 + DmaArbiter / RoundRobinArbiter 内部
逻辑, 寻找 portB write 路由 bug.

## PlluCluster scatter 路径透传 (无 bug)

`PlluCluster.scala:208-216`:
```scala
for (i <- 0 until cfg.numPllus) {
  pllus(i).io.dmaScatterReq    := io.dmaScatterReq(i)
  pllus(i).io.dmaScatterWr     := io.dmaScatterWr(i)
  pllus(i).io.dmaScatterAddr   := io.dmaScatterAddr(i)
  pllus(i).io.dmaScatterWrData := io.dmaScatterWrData(i)
}
```

每 pllu 独立 scatter port, 无 broadcast / mux conflict.

## PlluSocCore scatter driver (无 obvious bug)

`PlluSocCore.scala:651-657`:
```scala
val localPlluId = ctrl.io.curPlluId(log2Up(pllus_per_ch) - 1 downto 0)
for (j <- 0 until pllus_per_ch) {
  val gi = base + j
  plluCluster.io.dmaScatterReq(gi)    := ctrl.io.l1Req && (localPlluId === U(j))
  plluCluster.io.dmaScatterWr(gi)     := ctrl.io.l1Wr
  plluCluster.io.dmaScatterAddr(gi)   := ctrl.io.l1Addr
  plluCluster.io.dmaScatterWrData(gi) := ctrl.io.l1WrData
}
```

scatterReq 用 localPlluId guard 路由到 desc.plluId 对应 pllu. scatterWr/Addr/WrData
广播给所有 pllu (无 guard), 但只有 scatterReq=1 时实际写入 (per L1SramDualPort:223).

ctrl.io.curPlluId 来自 DmaController:
```
io.curPlluId := Mux(state === IDLE, io.plluId, curDesc.plluId)
```

ctrl 处理 desc 时 curPlluId = curDesc.plluId (dispatch 锁存). 路由正确.

## RoundRobinArbiter winId 嫌疑 (HJ-D8)

`RoundRobinArbiter.scala:44-47`:
```scala
val winId = Reg(UInt(arbBits bits)) init(0)
when(anyReq && !io.done) {
  winId := selId
}
```

**bug 模式**: ctrl 处理 desc 多 cycle (1024B DMA 大约 200 cycle). 期间:
- anyReq 仍真 (其他 pllu 也可能发新 req)
- io.done 仍假
- **winId 持续跟踪 selId**: round-robin priority encoder 在 round-robin ptr 推进时, selId 切到不同 pllu, winId 跟着变.

ctrl 完成 desc 时, io.done fire 单脉冲. plluDone 路由:
```scala
io.plluDone(i) := io.outDone && (arb.io.winId === U(i))
```

winId 此刻反映**最新 selId**, 可能 ≠ ctrl curDesc.plluId. plluDone 错路由.

## 与 RT-FFN-2 的关联推论

1. **portB scatter routing 用 ctrl.curPlluId** (= curDesc.plluId, dispatch 锁存) — 此路由 OK, ctrl 0 处理 desc.plluId=A 写到 pllu A 的 phys1.

2. **plluDone 路由用 arb.winId** (动态变化) — pllu A 没收 done, pllu B (winId 错锁存) 误收 done.

3. 结果: pllu B 的 DMA_WAIT 误解 stall, sequencer 推进, 但 pllu B 自己 desc 还没完成. pllu B 后续指令 (e.g., V MAC) 读 phys1 是错的 stale 数据.

4. pllu A 的 DMA_WAIT 一直没收 done (winId 已被覆盖), 永远等. pllu A 死锁? 但 fullsim 没死锁 — 可能因为 layer 之间的 BARRIER refresh 强制释放.

## 推定 HJ-D8 解释 RT-FFN-2

pllu 0 在 layer setup 阶段发 DMA, 入 ch 0 queue. ctrl 0 处理多个 PLLUs (0..15) 的 desc. 某次 io.done fire 时 winId 不是 0 (因 arbiter selId 已切到别 pllu), pllu 0 没收 done. pllu 0 DMA_WAIT 不解. 但 fullsim 测 pllu 0 推进到 V MAC.

或反向: **pllu 0 提前收到 done (winId 错指 0 但实际 ctrl 处理别 pllu desc)**. pllu 0 DMA_WAIT 误解. pllu 0 的真实 desc 还排队. pllu 0 V MAC 读 phys1 时, 自己 desc 没真的 dispatch, phys1 是 stale.

实测 ctrl 0 在 V MAC region 处理 src=0x020000 desc (来自某 pllu, R12=0x2000 在那 pllu instruction stream 中可能由 ALU 路径产生). 这 desc 可能 portB scatterReq fire to **err pllu** (curPlluId 也错位?).

需要 fullsim probe 验证 winId 与 curPlluId 实际值.

## Phase 4 修复方向

### 修 RoundRobinArbiter winId 锁存

```scala
// 现状: 持续锁存 selId 直到 done
when(anyReq && !io.done) {
  winId := selId
}

// 修复: 只在 grant 时锁存一次, done 之前不变
val granted = Reg(Bool()) init(False)
when(anyReq && !granted) {
  winId := selId
  granted := True
}
when(io.done) {
  granted := False
}
```

或更简单: winId 应等于 curDesc.plluId 锁存值 (dispatch 时 latch 一次).

## 排除累计 (14)

H1/H1'/H2/H3/H4/H5/H6-HA/HZ-A/HZ-B/HZ-C/HJ-A/HJ-D-bus-race/HJ-D3-RAW/HJ-D7-spurious-done.

HJ-D8 当前活跃, 待 Step 119 fullsim probe 验证 (监听 arb.winId 与 ctrl.curPlluId
在 V MAC region 时序对齐), 或直接静态审 + 单元 test 验证修复.

## 工作区状态

- 仅文档 (本 finding + PROGRESS 更新), RTL 不动
- step 116 dmaOutstanding fix 保留 (semantically correct)
