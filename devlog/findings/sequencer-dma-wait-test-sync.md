---
name: test_dma_wait_stalls_pc 与 Step 116 RTL 语义同步
description: 历史 pre-existing fail (27/28) 的根因是 Step 116 dmaOutstanding 语义变更后测试未同步, 非环境问题; 改测试后 Verilator + Icarus 双 28/28 PASS
type: project
---

# test_dma_wait_stalls_pc — 历史 pre-existing fail 的根因与修复

## 结论

`test_sequencer.py::test_dma_wait_stalls_pc` 在 master 上长期失败**不是环境问题**,
而是 Step 116 (commit `122a37a`) 改了 DMA_WAIT 的 RTL 语义, 测试仍按旧语义写。

## 历史证据

| 出处 | 记录 |
|------|------|
| `devlog/findings/step155-rt-rtl-fp16-sequencer-raw-check.md:52` | Sequencer test_sequencer (28) → 27 PASS / 1 FAIL, 注明 "**pre-existing master 同 fail**, Step 116 dmaOutstanding 改 stall 语义后已知容忍" |
| `devlog/findings/step117-rt-ffn-2-HJ-D7-falsified-fix-no-effect.md` | dmaOutstanding 改动 "fix 保留 (semantically correct)" — RTL 是对的, 测试是过时的 |

## 根因

Step 116 前后 `Sequencer.scala` 的 DMA_WAIT 解 stall 条件:

```scala
// 旧 (Step 116 前)
is(1) { when(io.dma.done) { stallWait := 0; waitDmaLatched := False } }

// 新 (Step 116+, rtl/src/main/scala/pllu/Sequencer.scala:533)
is(1) { when(dmaOutstanding === 0 || (dmaOutstanding === 1 && io.dma.done)) { ... } }
```

配套新增 `dmaOutstanding` counter (Sequencer.scala:100/334-346):

- DMA_REQ / DMA_REQ_2D 执行时 `+1`
- `io.dma.done` 脉冲时 `-1`
- DMA_WAIT 等 `outstanding == 0` 才放行 (纯 wait, outstanding 恒 0 时立即放行)

旧测试**从未发过 DMA_REQ**, 等的是"任意 `io.dma.done` 脉冲":
旧语义下能卡住 → PASS; 新语义下 `dmaOutstanding` 恒为 0 → DMA_WAIT 立刻放行 →
`io_stalled` 一直是 0 → 断言 `assert int(dut.io_stalled.value) == 1` 失败。

## 实验证据

把 `rtl/gen/Sequencer.v` 换回 Step 116 之前的版本 (rtl/gen 已入库, 可直接 checkout):

| rtl/gen/Sequencer.v | test_dma_wait_stalls_pc | test_sequencer 总计 |
|---------------------|------------------------|---------------------|
| `122a37a^` (Step 116 前) | PASS | 28 PASS / 0 FAIL |
| HEAD (Step 116+) | FAIL | 27 PASS / 1 FAIL |

测试文件自 2026-04-18 (`daec3e7`) 起未变 → 纯 RTL 单侧变更导致。

## 修复

改**测试** (不改 RTL): 让测试先执行一条 DMA_REQ 把 outstanding 抬到 1,
再验证 DMA_WAIT 卡住 → 注入 `io_dma_done` 释放 → 继续执行。

- 文件: `test/cocotb_tests/test_sequencer.py`
- 微程序: `LOAD_IMM R5/R6` → `DMA_REQ(src1=R5,src2=R6,imm=16)` → `DMA_WAIT` →
  `LOAD_IMM R3 99` → `HALT` (R3 留给 stall 期间断言, 保持 0)
- 选 R5/R6 而非 R3/R4 是为了保留原断言 "stall 期间 R3 仍为 0" 的语义

RTL 侧不动: Step 116 的 dmaOutstanding 被判定为 semantically correct,
且 Step 146/149/150 的 DMA_WAIT 时序对 fullsim 极敏感, 改 RTL 风险高。

## 验证

| 模块 | 仿真器 | 结果 |
|------|--------|------|
| test_sequencer (28) | Verilator 5.032 | 28 PASS / 0 FAIL |
| test_sequencer (28) | Icarus 12.0 | 28 PASS / 0 FAIL |
| test_sequencer_extended (13) | Verilator + Icarus | 13/13 双通过 |
| test_dma_controller (19) | Verilator + Icarus | 19/19 双通过 |
| test_l1_sram (13) | Verilator + Icarus | 13/13 双通过 |

与 `step155-rt-rtl-fp16-sequencer-raw-check.md` 的历史表格逐项对齐 (Sequencer 由 27→28)。

## 遗留观察 (P3, 未处理)

Python sim (`sim/sequencer.py::_exec_dma_wait`) 的 DMA_WAIT 由 `dma_wait` callback
驱动, **没有** outstanding counter 概念 → sim 与 RTL 在 DMA_WAIT 释放时机上存在
语义差异 (RTL 等 outstanding==0, sim 由 DMA 模型决定)。
本用例是纯 RTL 用例, 不受影响; 但涉及 sim/RTL 逐周期比对的用例需注意。
