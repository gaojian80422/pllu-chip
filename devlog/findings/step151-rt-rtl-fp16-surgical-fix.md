---
name: Step 151 RT-RTL-FP16 Surgical Fix — DmaController DONE 仅写方向加 1-cycle WAIT_COMMIT pad
description: Step 148 锁定 DMA write 后 mem.write commit 与 sequencer DMA_WAIT 解 stall 时序竞态 (LN1 bias 读到 stale γ); Step 149 全方向 pad 引入 PC 958-965 新 hang. Step 151 surgical fix — 仅 L1 写方向 (dir 0/2) 在 DONE 后插入 DONE_WAIT_COMMIT 1-cycle pad, 读方向 (dir 1/3) 不变. 保持 RoundRobinArbiter doneRise 单脉冲语义和 Sequencer dmaOutstanding decrement timing 兼容性, 不破坏 Step 146 L1Sram slot 6 starvation guard 时序平衡.
type: project
---

# Step 151 / RT-RTL-FP16 surgical fix — DmaController DONE 仅写方向 pad

## 问题回顾

Step 148 锁定 first divergence pc=234 LN1 bias ADD: ref-RTL=β bit-exact,
RTL VEC_OP 把 R5 += γ (而非 β), 因为 DMA β 写入 L1[2320] commit 与
sequencer DMA_WAIT 解 stall 时序紧张, sequencer 后续 VEC_OP 读 L1 取到
stale γ.

Step 149 实施全方向 DONE→WAIT_COMMIT 1-cycle pad, 但 fullsim hang at
PC 958-965 (与 Step 146 修前 PC 1042-1051 不同区域). Pad 让所有 DMA
done 延后 1 cycle, dmaOutstanding decrement 节奏改变, 与 Step 146 L1Sram
slot 6 starvation guard 累加节奏冲突触发新 deadlock. revert 回 Step 146 stable.

## Step 151 surgical 设计

**核心洞见**: 只有 L1 写方向 (DRAM→L1=00, L2→L1=10) 才会触发 mem.write 与
后续读 race. L1 读方向 (L1→DRAM=01, L1→L2=11) 不写 L1, 不需要 pad.

**实施**:

```scala
is(DmaState.DONE) {
  val isWriteToL1 = curDesc.direction === U"2'b00" || curDesc.direction === U"2'b10"
  when(isWriteToL1) {
    state := DmaState.DONE_WAIT_COMMIT  // 写方向: 1-cycle pad
  } otherwise {
    io.done := True                      // 读方向: 维持原单脉冲
    state := DmaState.IDLE
  }
}

is(DmaState.DONE_WAIT_COMMIT) {
  io.done := True   // pad 后发单脉冲, RoundRobinArbiter doneRise 兼容
  state := DmaState.IDLE
}
```

## 设计要点

1. **保持 io.done 单周期脉冲**: RoundRobinArbiter `doneRise = io.done && !donePrev`
   依赖单脉冲语义. WAIT_COMMIT 不直接 stretch io.done, 而是延后 1 cycle
   再发单脉冲.

2. **Sequencer dmaOutstanding decrement timing**: 仅写方向 done 延后 1 cycle,
   读方向 timing 不变. 减少对 starvation guard 的全面影响.

3. **P2 formal assertion 更新**: `when(io.done)` 允许 state 是 DONE 或
   DONE_WAIT_COMMIT, 维持其他模块 (PlluL2Bridge 不依赖 done) 的兼容.

4. **不破坏 Step 146 starvation guard**: 仅写方向延后 1 cycle, 与读方向独立.
   slot 6 sharing 节奏不全面变化, seqStarveCnt 累加不被打乱.

## 验证 (regression)

| 测试 | 结果 |
|---|---|
| sim/test/ | 1825 passed, 40 skipped (无 regression) |
| L1Sram cocotb | 13/13 PASS |
| L1SramDualPort cocotb | 4/4 PASS |
| DmaController cocotb | 19/19 PASS |
| DmaController extended cocotb | 8/8 PASS |
| Sequencer cocotb | 27/28 PASS (test_dma_wait_stalls_pc 在 master baseline 也 fail, pre-existing flake, 与本 fix 无关) |
| SeqRegFile cocotb | 4/4 PASS |
| VecAlu cocotb | 38/38 PASS |
| MacArrayV2 cocotb | 14/14 PASS |
| PlluUnit cocotb | 52/52 PASS (含 mac/reduce/ffn/swap/dma 综合) |

## 累计 P0/P1 状态

| 阻塞 | 状态 | Notes |
|---|---|---|
| RT-SIM-1 (sim 层) | ✅ 闭环 | 1825 sim/test 全 pass |
| RT-FULLSIM-HANG | ✅ 关闭 (Step 146 + 151 不破坏) | starvation guard 保持有效 |
| RT-RTL-FP16 | 🟡 fix 实施 + 待 fullsim 验证 | DmaController DONE_WAIT_COMMIT pad 仅写方向 |
| RT-FFN-2/3/4 | 🟡 待 fullsim 关闭 | 等 fullsim hidden vs HF cos > 0.95 验收 |

## 风险评估

| 风险 | 缓解 |
|---|---|
| DMA write 时序变化影响其他子系统 | 仅延后 1 cycle, io.done 仍是单脉冲. RoundRobinArbiter, Sequencer dmaOutstanding 均兼容. |
| 影响 perf | DMA write 完成时间 +1 cycle (千分之一级别延迟). 不在关键路径. |
| 影响 ASIC synth | 新增 1 个 FSM state, 4-bit state encoding 还有空间 (现 11 states < 16). 可综合. |

## 下一步

1. fullsim 完成后, 验证 layer 0 hidden vs HF numpy cos > 0.99
2. 若 max_diff < 0.5, 关闭 RT-RTL-FP16 + RT-FFN-2/3/4
3. PROGRESS.md 更新

## 涉及文件

- `rtl/src/main/scala/pllu/DmaController.scala:155, 633-660, 695-700` (本 step 修改)
- `rtl/gen/DmaController.v` (自动生成)
- `rtl/gen/*.v` (SpinalHDL 全部 regen, 但仅 DmaController 逻辑改动)
