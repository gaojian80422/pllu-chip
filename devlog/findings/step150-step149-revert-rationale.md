---
name: Step 150 Revert Step 149 RT-RTL-FP16 fix — WAIT_COMMIT pad 引入新 hang
description: Step 149 实施 DmaController.DONE → WAIT_COMMIT 1-cycle pad 修 RT-RTL-FP16 (LN1 bias stale), 但 fullsim hang at PC 958-965 (新区域, 与 Step 146 修前 PC 1042-1051 不同). 多 1 cycle pad 让 dmaOutstanding 减得慢, sequencer DMA_WAIT 解 stall 时序变化, 与 L1Sram slot 6 starvation guard 冲突. 决策: revert 回到 Step 146 stable (PASS, max_diff=3.50), Step 151+ 重新设计 fix
type: project
---

# Step 150 / Revert Step 149 — WAIT_COMMIT pad 引入新 hang

## 任务

Step 149 子代理实施 DmaController.DONE state 加 WAIT_COMMIT 1 cycle pad 修
RT-RTL-FP16 (LN1 bias stale at pc=234), 但 fullsim 跑 cycle 250K-300K hang
at PC 958-965 stall=64 waitDma=60 (与 Step 146 修前 PC 1042-1051 不同区域).
子代理因 API 529 错中断, 没完成 commit + verify.

## 测得状态

```
Step 146 (L1Sram slot 6 starvation guard) PASS:
  max_diff=3.50, cos vs HF=0.536 (RT-FFN-2 改善但残留)

Step 149 (+ DmaController WAIT_COMMIT pad) FAIL:
  fullsim hang at PC 958-965 cycle 300K+ 不动
  dmaOutstanding 减得慢 + L1Sram slot 6 starvation guard 时序冲突
```

## 决策: Revert

`git checkout` 撤销 DmaController.scala + rtl/gen/*.v (子代理修改未 commit).
回到 origin/master = dfad2553 stable (Step 146 fix PASS, RT-RTL-FP16 残留).

## 重新设计要点 (Step 151+)

WAIT_COMMIT pad 思路 OK (mem write commit + readSync 1-cycle latency 让
dmaOutstanding decrement timing 与 sequencer DMA_WAIT 解 stall 同步).

但实施需更精细:
- 仅 DMA write (L2/DRAM → L1) 加 pad, DMA read (L1 → L2/DRAM) 不需要
- 或 starvation guard 阈值 (4) 调高让 sequencer 让步空间更大
- 或 sequencer DMA_WAIT 解 stall 改用 dmaOutstanding === 0 *AND* 至少 1 cycle 延迟

## 工作区状态

- Step 149 fix 全 revert (DmaController.scala + rtl/gen/*.v back to dfad2553)
- fullsim PID 9933 已 kill
- /tmp/claude-0/step149-fullsim.txt 保留 hang trace 供未来分析
- /tmp/q_mac_ref_step148.npz 保留 (Step 148 ref npz)

## RT-RTL-FP16 状态

- root cause 锁定 (Step 148): pc=234 LN1 bias ADD 用 stale γ
- 修复方向锁定: DmaController DONE 加 1-cycle pad
- 实施失败 (Step 149): pad 引入新 hang, 与 Step 146 starvation guard 冲突
- **下一步 Step 151**: 重新设计 fix, 仅 DMA write 路径加 pad / 调 starvation guard / 重 design dmaOutstanding decrement timing

## 累计 P0/P1 状态

| 阻塞 | 状态 | Notes |
|---|---|---|
| RT-SIM-1 (sim 层) | ✅ 闭环 (Step 142) | Pythia/SmolLM2/Qwen/TinyLlama 全 strict argmax |
| RT-FULLSIM-HANG | ✅ 关闭 (Step 146) | starvation guard, fullsim PASS 50min |
| RT-RTL-FP16 | 🔧 P1 待修 (Step 148 锁定 + Step 149 fail revert + Step 151 重做) | DmaController WAIT_COMMIT 思路 OK 但需重新实施 |
| RT-FFN-2/3/4 | 🔧 半改善, 等 RT-RTL-FP16 关闭 | max_diff 7.29 → 3.50 |
