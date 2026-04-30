---
name: Step 152 RT-RTL-FP16 修复尝试 fail revert — 死锁循环, 1-cycle pad 与 starvation guard 不能共存
description: Step 151 surgical (仅 DMA write 加 pad) + Step 152 方案 B (starvation 阈值 4→16) 都触发 fullsim hang at PC 958-965. revert 回到 Step 146 stable. RT-RTL-FP16 修复需 fundamental rethink (mem readSync passthrough / sequencer 端 RAW dependency check, 不能用 1-cycle pad)
type: project
---

# Step 152 / RT-RTL-FP16 死锁循环 — 三次修复尝试均 hang

## 任务

Step 151 surgical fix (commit f765aacc, 仅 DMA write 路径加 WAIT_COMMIT 1-cycle pad) 触发
fullsim hang at PC 958-965. Step 152 子代理 revert (commit 97d56a31) + 方案 B (改 L1Sram
seqStarveCnt 阈值 4 → 16, 5-bit reg) 重做.

## 实测结果

### Step 152 方案 B (阈值 16)

```
sbt Verilog 重生: ✓ (~6.7min)
Verilator build: ✓ (~30min)
fullsim 跑 ~50min CPU + 2.5h wall:
  cyc 200000: PC 704-711 (attention LOOP) bar_rel=9 ✓ progressing
  cyc 250000: PC 958-965 stall=64 waitDma=60 bar_rel=14
  cyc 300000+: 同 PC 958-965 不动 (HANG)
```

**hang 与 Step 149 (DmaController.DONE 全 pad) + Step 151 (仅写 pad) 完全同症状**.

### 修复尝试史

| Step | Fix | 结果 |
|---|---|---|
| 149 | DmaController.DONE 全加 1-cycle pad | hang at PC 958-965 |
| 151 | DmaController.DONE 仅 DMA write 加 pad | hang at PC 958-965 (commit f765aacc) |
| 152 (方案 B) | L1Sram seqStarveCnt 阈值 4 → 16 | hang at PC 958-965 |
| 142+146 | 不改 io.done 时序, 不调阈值 | ✅ PASS, max_diff=3.50, RT-RTL-FP16 残留 |

## 死锁机制确认

任何让 sequencer 看到 io.done 与 mem.write commit 之间多 1 cycle 的 fix 都会:
- DMA wait 解 stall 时序变化 → L1Sram slot 6 时隙抢占 pattern 变化 →
  → starvation guard 失效或 触发 deadlock
- 调 starvation 阈值同样改变 pattern, 同症状 hang

Step 146 starvation 阈值 4 是 sweet spot, **任何偏离都 hang**.

## RT-RTL-FP16 root cause vs 修复方向

**root cause** (Step 148): pc=234 VEC_OP R5,R5,R12,0 时 RTL 读 L1[2320] 拿 stale γ.
- DMA 把 β 写到 L1[2320]
- DMA io.done 立刻 fire (1 cycle)
- sequencer DMA_WAIT 解 stall, 取下一指令 VEC_OP
- VEC_OP 读 L1[2320] 走 mem.readSync (1-cycle latency)
- readSync 返回的是 上一周期的 mem state (stale γ, 还没 commit β)

**正确修复方向** (cycle pad 全 fail):
- 方案 D (Step 148 提及): mem readSync 改 readWrite same-cycle passthrough
  - sim 层面 work, 但影响 timing closure (ASIC synthesis 可能不让通过)
- 方案 E (新): sequencer 端加 RAW dependency check
  - VEC_OP 读 L1[2320] 时检查 prev DMA 是否写 same addr, 如是, 强制 1-cycle bubble
  - 不改 io.done, 不调 starvation, 应不触发 hang
  - 复杂度: sequencer 需 track 最近 DMA 写 addr range (1-2 cycles 历史)
- 方案 F (新): L1Sram readSync 端 forward DMA write data
  - readSync 输出端加 mux: if (read_addr == prev_dma_write_addr) output = prev_dma_write_data
  - 类似 register file forwarding
  - L1Sram 内部加 1 cycle 寄存器历史

## 决策: revert + 长期任务化

Step 152 方案 B revert 完成 (git checkout -- rtl/), 工作树回到 stable Step 146 (master at 97d56a31).

**RT-RTL-FP16 P1 → 长期任务**: 修复需 mem 端 RAW forward 或 sequencer dependency tracking,
非 trivial 修复. 短期 max_diff=3.50 可接受 (fullsim PASS, RT-FFN-2/3/4 部分关闭).

## 累计 P0/P1 状态

| 阻塞 | 状态 | Notes |
|---|---|---|
| RT-SIM-1 (sim 层) | ✅ 闭环 (Step 142) | 4 架构 strict argmax |
| RT-FULLSIM-HANG | ✅ 关闭 (Step 146) | starvation guard, fullsim PASS 50min |
| **RT-RTL-FP16** | 🔧 **P1 长期** | 1-cycle pad 与 starvation guard 不能共存, 需 mem readSync forwarding 或 sequencer RAW check (~1-2d 工程) |
| RT-FFN-2/3/4 | 🟡 部分关闭 (max_diff 7.29 → 3.50) | 等 RT-RTL-FP16 长期方案 |

## 下一步建议 (优先级)

1. **接受 stable 现状**: max_diff=3.50 已大幅改善 (从 7.29), fullsim PASS, sim 层 strict argmax. RT-FFN-2/3/4 严格关闭暂缓.
2. **大工程开启**: OI-RTL-1 (DDR PHY CDC) / RT-FULL-8 (RISC-V 固件) / RT-FULL-9 (fullsim 加速). 这些大工程独立于 RT-RTL-FP16, 可以并行推进.
3. **RT-RTL-FP16 长期任务化**: 留作 P1, 用 ~1-2d 工程预算实施方案 E (sequencer RAW check) 或方案 F (L1Sram readSync forward DMA write data).

## 工作区状态

- master at 97d56a31 (Step 152 revert Step 151 commit)
- 工作树 clean (rtl/ 全恢复)
- /tmp/claude-0/step152-fullsim.txt (hang trace 保留)
- finding (本文件)
