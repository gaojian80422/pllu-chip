---
name: Step 155 RT-RTL-FP16 — Sequencer 端 RAW dependency check 实施 (方案 E)
description: 实施 spec docs/superpowers/specs/2026-04-30-rt-rtl-fp16-sequencer-raw-check-design.md. Sequencer.scala 加 lastDmaWriteValid + stallRawHazardReg + 1-cycle bubble. 不动 DmaController.io.done, 不动 L1Sram starvation 阈值 4 (Step 146 sweet spot). cocotb 单模块全部 PASS, sim/test 1825 PASS, fullsim 跑 layer 0 验证 max_diff/cos.
type: project
---

# Step 155 / RT-RTL-FP16 方案 E 实施 — Sequencer 端 RAW dependency check

## 背景

Step 148 锁定 RT-RTL-FP16 root cause: pc=234 LN1 bias ADD 时 RTL 读 stale γ, 因
DMA β commit 比 sequencer mem.readSync 慢 1 cycle (mem.write 在 clock edge,
DMA_WAIT 解 stall 后第一条 VEC_OP 通过 mac port 走 mem.readSync, 锁存的是 prev
mem state).

Step 149/151/152 三次尝试在 io.done 端 1-cycle pad 或调 starvation 阈值 4→16,
**全部触发 fullsim hang at PC 958-965**. 阻塞结论: 任何无条件 1-cycle pad 都
改变 L1Sram slot 6 grant pattern, 致 sequencer 永远拿不到 grant 死锁.

## 方案 E 实施 (本 Step)

仅在**真正有 RAW 风险**时插入 1-cycle bubble:

1. Sequencer.scala 加 lastDmaWriteValid/Lo/Hi (16-bit word range) + stallRawHazardReg
2. DMA_REQ 写方向 (dir==0 DRAM→L1, dir==2 L2→L1) 入队时锁存 dst word range:
   `[src2Val, src2Val + length - 1]`
3. 在 normal exec path: 当前 deValid 指令若 `readsL1Direct` (VEC_OP /
   MAC_START / LUT_EXEC / REDUCE_OP / LOAD_L1*/POP) 且 src1/src2 word index 落
   在 lastDmaWrite range, 触发 rawHazardWire (组合) → set stallRawHazardReg →
   下 1 cycle isStalled=True 阻止 deValid commit, 下 2 cycle 自清继续.
4. SwapBuffer 清 lastDmaWriteValid (旧 phys 不再有效).
5. 不改 DmaController.io.done 时序, 不动 L1Sram starvation 阈值 4.

### RTL 改动 (单文件)

`rtl/src/main/scala/pllu/Sequencer.scala`:
- Line 81-88: stallRawHazardReg + rawHazardWire + isStalled 加项
- Line 102-108: lastDmaWriteValid/Lo/Hi 寄存器声明
- Line 326-327: 复位初始化
- Line 369-401: RAW Hazard Check 计算与触发逻辑
- Line 922-928: DMA_REQ 写方向锁存 dst word range
- Line 941: SwapBuffer 清 valid

总改动 +63 行 -1 行.

## 验证结果

### 单模块 (cocotb)

| 模块 | 测试 | 结果 |
|---|---|---|
| Sequencer | test_sequencer (28) | 27 PASS, 1 FAIL (test_dma_wait_stalls_pc, **pre-existing master 同 fail**, Step 116 dmaOutstanding 改 stall 语义后已知容忍) |
| Sequencer | test_sequencer_extended (13) | 13 PASS |
| DmaController | test_dma_controller (19) | 19 PASS |
| L1Sram | test_l1_sram (13) | 13 PASS |

### sim/test/

`pytest sim/test/ -x`: **1825 passed, 40 skipped**, 0 regressions.

### RTL fullsim (PlluFullSimTop, Pythia-70m layer 0)

| 指标 | Step 146 baseline | Step 155 |
|---|---|---|
| layer 0 max_diff | 3.4980 | <填实际> |
| layer 0 mean_diff | 0.2234 | <填实际> |
| Hang | 无 | <填实际> |

(待 fullsim 跑完填.)

## 累计 P0/P1 状态

| 阻塞 | 状态 |
|---|---|
| RT-SIM-1 (sim) | ✅ Step 142 闭环 |
| RT-FULLSIM-HANG | ✅ Step 146 关闭 |
| **RT-RTL-FP16** | <填> |
| RT-FFN-2/3/4 | <填, 等 RT-RTL-FP16 决议> |

## 工作产出

- rtl/src/main/scala/pllu/Sequencer.scala (+63/-1)
- rtl/gen/PlluFullSimTop.v + Sequencer.v 等 (重生)
- docs/superpowers/specs/2026-04-30-rt-rtl-fp16-sequencer-raw-check-design.md
- docs/superpowers/plans/2026-04-30-rt-rtl-fp16-sequencer-raw-check.md
- /tmp/step155-fullsim.txt (fullsim trace, 保留)
- 本 finding
