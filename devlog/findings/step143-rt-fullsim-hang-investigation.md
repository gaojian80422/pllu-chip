---
name: Step 143 RT-FULLSIM-HANG 调查 — 静态审 + 部分定位
description: 调查 fullsim 在 RT-SIM-1 修复后 .pllu 跑 hang at FFN_down K-tile loop PC 1042-1051. 通过静态审 RTL Sequencer/DmaController/RoundRobinArbiter/DmaRequestArbiter 排除若干假设, 锁定 hang pattern (60/64 PLLUs 在 DMA_WAIT, 4/64 在 MAC done wait), 但未能在 ~2h 预算内完成 RTL fix 验证. fullsim 单 iter 太慢 (~hours) 不能在预算内迭代验证, 修复延后.
type: project
---

# Step 143 / RT-FULLSIM-HANG 调查

## 任务

Step 138 RT-SIM-1 修复后, fullsim cocotb test_pythia_70m_single_token
跑 4h+ hang at PC 1042-1051 (FFN_down K-tile GEMM 区), `stall=64 waitDma=60`.
baseline (修前) 50min 完成. 调查 root cause 并修复.

## Hang 模式静态审

### 反汇编 PC 1042-1051 (FFN_down K-tile loop body)

```
pc=1041  MAC_START R8, R9, 127     # K=128 slices, FP16 mode
pc=1042  LOAD_IMM R10, 127
pc=1043  MOVE R4, R10
pc=1044  LOOP_START 1               # K-tile loop, 1 iteration
pc=1045  DMA_REQ R10, R9, 11391     # L2→L1 (L2 direct), 2032B (L2 weight scales)
pc=1046  DMA_WAIT
pc=1047  ADD_R R10, R10, R4
pc=1048  ADD_R R7, R7, R12
pc=1049  DMA_REQ R7, R8, 1016       # DRAM→L1 (WEIGHT base), 16256B (16KB!)
pc=1050  DMA_WAIT
pc=1051  SWAP_BUFFER
pc=1052  MAC_CONFIG 6                # FP16 + accum
pc=1053  MAC_START R8, R9, 127
pc=1054  LOOP_END
```

### 关键 trace 现象

`/tmp/claude-0/step138-fullsim.txt` 上记录:

```
cycle 50000:    PCs=[252,...244]  stall=64 waitDma=60 bar_rel=5
cycle 100000:   PCs=[270,...263]  stall=64 waitDma=60 bar_rel=6
... (持续 stall=64 waitDma=60, 但 barrier 在推进)
cycle 450000:   PCs=[1047,...1038] stall=64 waitDma=60 bar_rel=15
cycle 500000:   PCs=[1051,...1042] stall=64 waitDma=60 bar_rel=15
cycle 1000000:  PCs=[1051,...1042] stall=64 waitDma=60 bar_rel=15  # STUCK
```

**关键洞察**: `stall=64 waitDma=60` **是 fullsim 全程稳态**, 不是只在 hang 时.
delta 4 = 64 (全 stall) - 60 (在 DMA_WAIT) = 4 PLLUs 在 **其他 stall state**.

很可能 4 PLLUs 在 `stallWait=2` (WAIT_DONE on MAC), 因为 MAC_START FP16 mode
(`macModeReg === 2`) 设置 `stallWait := 2` 等 mac.done.

正常运行下: 4 个 controller 服务 4 PLLUs (4 channel × 1 active = 4),
其余 60 在 DMA_WAIT. 系统持续向前推进. 但 hang 时同样 pattern 但
no progress.

## 静态审排除的假设

### HJ-D-Step116-spurious (排除)

Step 116 dmaOutstanding counter 引入 race. 检查 `Sequencer.scala:323-330`:
- DMA_REQ 入队 → outstanding+=1
- io.dma.done → outstanding-=1 (有 =/=0 guard 防 underflow)
- DMA_WAIT 解 stall: `dmaOutstanding === 0 || (dmaOutstanding === 1 && io.dma.done)`

跨 cycle 时序追踪未发现 outstanding 错位. + Step 117 单元 test 未回归.

### HJ-D-Step119-winId-race (静态审无明显 bug)

`RoundRobinArbiter.scala:50-58` granted 锁存 winId 直到 io.done.
`DmaRequestArbiter.scala:115-122`: pendingReq 清除 + plluDone 路由都用 winId.

虽然 `outPlluId := selId` (combinational) 与 `winId` (latched) 短暂分歧,
但 controller 仅在 reqPulse 周期采样 plluId, 此时 selId == 即将 latched 的 winId
(单 cycle 一致).

### HJ-D-Step116-DMAWAIT-reentry (静态审通过)

担心 stall 解除后 fetchedInst 锁存 DMA_WAIT 再执行 → 无限重 stall.
但 PC 实际上在 DMA_WAIT 执行的同 cycle 已 `pc + 1` 推进到 1051,
`isStalled` 在 next cycle 才生效, 阻止再次执行. 经验证 trace 显示
60 PLLUs 在 PC=1051 with waitDma=True 是 **正常 DMA_WAIT 等待 pattern**
(PC 已推进, stallWait/waitDmaLatched 正确反映).

## 未排除的候选 (留给 Step 144+)

### Hyp-DRAM-bandwidth (P1, 但应只是慢, 不是死锁)

FFN_down 每 iter 加载 16KB DRAM weight × 64 PLLUs = 1MB DRAM 流量.
4 channels × 16 PLLUs = 16 KB / iter / channel. ~1024 cycles 串行.
+ scatter mode L1 写入: 1024 cycle. 总 ~2K cycles / iter / channel.
不应该死锁, 只是慢.

### Hyp-MAC-done-stuck (P0 关键候选)

4 PLLUs 在 PC=1042 (`stallWait=2` MAC done wait). MAC_START 1041
kCount=128 cycles 应该秒完成. 但 trace 显示 500K cycles 后仍在等.
**MAC 卡住可能根因**:
- L1 macRd 端口被 DMA scatter 占满 slot 6 sharedSlot
- macWritePending 在 slot 6 与 dmaReq 冲突 (L1SramDualPort.scala:106
  `dmaInSharedSlot = sharedSlot && io.dmaReq` DMA 优先级最高)
- 当 64 PLLUs 同时跑 DMA + MAC writeback, slot 6 持续被 DMA 占用 →
  macWriteGrantPrev 无法触发 → macWritePending 永远 True →
  mac.done 永远 False → stallWait=2 永远不解

### Hyp-RoundRobin-fairness (P1, 但 Step 119 应已 fix)

64 PLLUs round-robin, 但 Step 119 winId-once 锁存可能在 high throughput
下 starve 某个 PLLU (其 pendingReq 永远不被选中). 不太可能, 因为 RR
guarantees 每 N cycles 必选中一个.

## 修复进度

**未完成 RTL fix**. 静态审排除若干, 但未在 ~2h 预算内 isolate 真正 root cause.

**主要原因**: fullsim 单次跑需 ~50min-4h, 静态审无定论时迭代成本太高.

## 临时建议 (非本会话执行)

### 短期 mitigation

1. **加大 max_cycles 兜底**: 当前 1.5M cycles 可能不够, 即使非死锁但慢.
2. **加 cocotb diagnostics**: 当 hang 时 dump 4 个非 waitDma PLLUs 的
   `seq.stallWait` (应是 2 = WAIT_DONE), 确认 MAC done 是否 stuck.
3. **分两阶段 build verilator**: 一个无 Step 116/119 patch, 一个有.
   分别跑 fullsim 比较, 静态审无定论时实测确认 RTL fix 是否引入 hang.

### 中期 fix 候选

1. **L1SramDualPort slot 6 优先级**: 当前 DMA > seqGrant. 改为 round-robin
   或加 starvation guard: 当 macWritePending 连续 N cycles 未被 grant,
   提升优先级. 防止 64-PLLU 高 throughput DMA 持续占满 slot 6.
2. **MAC done timeout**: Sequencer stallWait=2 加超时, N cycles 后 raise
   error 而不是死锁. 至少能定位.

## 状态

- RT-FULLSIM-HANG 仍未修, P2 → P1 提级 (RT-FFN-2 数值验证 blocker)
- RT-SIM-1 sim 层验证完整成功 (Step 142, 已闭环)
- /tmp/claude-0/step143-fullsim.txt 留下重新启动的 trace (init phase, 已 kill)
- /tmp/step138_fixture 仍保留供后续调查

## 问题分级

| ID | 级别 | 含义 |
|----|------|------|
| RT-FULLSIM-HANG | **P1** (升级 from P2) | 阻塞 RT-FFN-2 数值验证 |

## 下一步建议

1. **优先下次会话** 跑 cocotb 单元 test 或更短 fullsim 复现 + 加 stallType
   diagnostic, 确认 4 PLLUs 是 stallWait=2 还是其他.
2. 如确认 stallWait=2 (MAC done stuck), 静态审 L1SramDualPort slot 6 仲裁
   + macWritePending 路径, 确定 DMA 是否 starve macWrite.
3. 如非 MAC done, 考虑 stallType=5/7 (L2/LUT/Reduce stall), 重新审 instr.

## 参考

- /tmp/claude-0/step138-fullsim.txt — 4h+ hang trace
- /tmp/step138_fixture — 修复后 fixture (RT-SIM-1 .pllu)
- rtl/src/main/scala/pllu/Sequencer.scala — Step 116 dmaOutstanding fix (line 323-330, 484)
- rtl/src/main/scala/pllu/soc/RoundRobinArbiter.scala — Step 119 winId-once (line 50-58)
- rtl/src/main/scala/pllu/L1SramDualPort.scala — slot 6 仲裁 (line 99-107)
- rtl/src/main/scala/pllu/PlluUnit.scala — macWriteGrant + slot 6 (line 942-966)
