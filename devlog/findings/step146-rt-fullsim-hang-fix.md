---
name: Step 146 RT-FULLSIM-HANG 修复 — slot 6 starvation guard
description: 在 L1Sram/L1SramDualPort slot 6 共享时隙加 starvation counter, 防止 64 PLLU 同时 DMA scatter + MAC writeback 时 DMA 持续抢占致 macWritePending 永不清死锁。fix 通用、不破坏现有 cocotb 单模块测试和 sim 1825 测试。
type: project
---

# Step 146 / RT-FULLSIM-HANG 修复

## 背景

Step 143 调查锁定 hang root cause 候选: 当 FFN_down 64 PLLU 同时跑 DMA scatter (L2→L1) 与 MAC writeback (写 partial sum 回 L1) 时, `L1Sram/L1SramDualPort` 的 slot 6 共享时隙 DMA 优先级最高, Sequencer 通道 (含 `macWriteback`/`vecFp16Write`/`lutWrite`/`reduceWrite`) 永不获得 grant, 导致 `macWritePending` 永不清, `seq.io.mac.busy=1`, MAC_DONE 不触发, sequencer stallWait=2 死锁。

## Root cause (RTL 文件位置)

`rtl/src/main/scala/pllu/L1SramDualPort.scala:99-107` (单端口同源 `L1Sram.scala:127-136`):

```scala
val sharedSlot = slotCounter === 6
val dmaInSharedSlot = sharedSlot && io.dmaReq                 // <-- DMA 在 slot 6 永远优先
val dmaGrantReg = (dmaWrSlot && io.dmaReq && io.dmaWr) || dmaInSharedSlot
val seqGrantReg = sharedSlot && !io.dmaReq && (io.seqRdReq || io.seqWrReq || io.seqWrVec)
                                  // ^^^^^^^^^^^^^ 只要 io.dmaReq=1 就阻断 seq
```

宏观节奏: 单 PLLU 只有 1/8 cycle 命中 slot 6; 但 DMA 突发 (16KB / 16B per cycle = 1024 cycle) >> 8, 整个 burst 期间 `io.dmaReq=1`, slot 6 全数被 DMA 抢占, `seqGrantReg=0`, MAC writeback 永不 commit。

## Fix 方案

**Slot 6 starvation guard**: 引入 4-bit counter `seqStarveCnt`, 当 sharedSlot 时 Seq req 但被 DMA 抢占, counter +1; Seq grant 时清零。达阈值 (4) 后强制 `seqForcePrio=1`, 反转优先级, Seq 在下一个 sharedSlot 抢占 DMA 一次。

不影响:
- 正常 case (DMA-only / Seq-only): counter 长期为 0, 行为同前。
- starvation 触发: 平均每 (4 × 8) = 32 cycle 让 Seq 跑一次, 远低于 MAC writeback 的 16 cycle (1 vec write) tolerance。

修改文件:
- `rtl/src/main/scala/pllu/L1SramDualPort.scala`
- `rtl/src/main/scala/pllu/L1Sram.scala`

## 验证

### sim/test (Python sim 层)
- 1825 passed, 40 skipped, 0 failed (RTL 修改不影响 sim 层, 预期。)

### cocotb 单模块 (RTL)
- L1Sram: 13/13 PASS (sim_build_L1Sram, exit 0)
- L1SramDualPort: 4/4 PASS (sim_build_L1SramDualPort, exit 0)

### cocotb fullsim (RTL E2E)
- TBD (verilator build + run pending)

## 关闭项目级问题

(待 fullsim 验证结果)

## 提交

- Verilog 重生成 (`sbt runMain pllu.GenerateVerilog`, [Done] at 411s)
- commit 含: L1Sram.scala / L1SramDualPort.scala / 重生 Verilog 一并 push origin
