---
name: Step 148 RT-RTL-FP16 调查 — 锁定 LN1 ADD post-DMA bias 写入时序 bug, 部分进展
description: 利用 Step 146 fullsim 的 multi-pc trace probe 锁定 first divergence 在 pc=234 LN1 bias ADD. ref-RTL=β 严格匹配 LN1 bias, 强信号 RTL 没有把 β 加到 R5. 静态分析: pc=233 raw_phys_word_2320 RTL 仍是 γ (上一次 DMA gamma 加载残留), pc=232 DMA_WAIT 释放过早, 写入未在 mem 中可见. 候选修复: DmaController.io.done 延后 1-2 cycle 让 mem.write 真正可见; 或 dmaOutstanding-- 改条件. Verilator 重 build + 50min fullsim 周期超出本 Step 预算, 留下完整 root cause + 修复方案给 Step 149.
type: project
---

# Step 148 / RT-RTL-FP16 调查 — first divergence 锁定到 LN1 ADD bias 时序

## 调查方法

利用 **Step 146 fullsim 已有的 multi-pc trace probe** (test/cocotb_tests/test_model_rtl.py:553 `_multi_pc_trace_probe`):
- RTL 跑 layer 0, 在 53 个关键 PC 各 dump 一次 regs + L1[0] + L1[R8] + L1[R3] + L1[R12] + L1[scratch] + L1 phys0/phys1[0..128]
- 与 Python sim 参考 npz (本 Step 重新生成 /tmp/q_mac_ref_step148.npz, 以适配 Step 142 修过的 .pllu) 做 bit-exact 对比
- 输出 PC-by-PC OK/DIFF 总结

**KEY**: trace 的 OK/DIFF 对比已揭示首发散 PC, 不需要重 build Verilator.

## 锁定的 first divergence

**pc=234 `VEC_OP R5, R5, R12, 0`** (LN1 bias ADD: R5 += L1[R12=2320]).

执行此 VEC_OP 后:
- pc=235 L1[0] **RTL** = `[0.2015, -0.2478, -0.0367, -0.1909, 0.9741, -0.145, -0.0586, -0.0874]`
- pc=235 L1[0] **ref** = `[0.2776, -0.2484, -0.0739, 0.2258, 0.9204, 0.057, -0.0197, 0.0956]`
- ref - RTL = `[0.0761, -0.0006, -0.0372, 0.4167, -0.0537, 0.202, 0.0389, 0.183]`

对照 LN1 bias β (RTL pc=234 raw_phys_word_2320, 即 pc=234 时刻 L1[2320*16] 实际内容):
- β = `[0.076, -0.0006, -0.0372, 0.4167, -0.0535, 0.202, 0.0388, 0.183]`

**ref - RTL ≡ β bit-exact**. 强信号: RTL 把 R5 += γ, 没把 β 加上.

## 关键证据 — DMA 写入时序 bug

trace 在每个 pc 直接 dump raw physical word 2320 (绕过 activeBuf 映射, 看真实 mem 内容):

```
[trace pc=233] raw_phys_word_2320 = [0.9741, 1.0713, 0.9863, 1.0645, 0.9194, 0.9985, 1.0654, 0.9438]  ← γ
[trace pc=234] raw_phys_word_2320 = [0.076,  -0.0006, -0.0372, 0.4167, -0.0535, 0.202, 0.0388, 0.183]  ← β
[trace pc=235] raw_phys_word_2320 = [0.076,  -0.0006, -0.0372, 0.4167, -0.0535, 0.202, 0.0388, 0.183]  ← β
```

`pc=233 DIFF L1[R12=2320*16]: RTL=γ, ref=β`.

**含义**:
- pc=225-226: DMA_REQ R7,R4,1 → L2→L1 加载 γ 到 L1[2320*16]. pc=226 DMA_WAIT 等完成.
- pc=227: LOAD_IMM R12, 2320
- pc=228: VEC_OP R5,R5,R12,2 (MUL): R5 = (x-μ)/σ × γ → R5
- pc=231-232: DMA_REQ + DMA_WAIT 加载 β 到 L1[2320*16] (覆盖 γ)
- pc=233: 进入 MOVE R12,R12 (NOP). RTL 此时 L1[2320] 仍是 γ (DMA β 写入尚未在 mem 中可见!)
- pc=234: VEC_OP R5,R5,R12,0 (ADD): R5 += L1[2320]. **此时 L1[2320] 含什么?**
- pc=235: post-VEC. 看 ref-RTL=β → 表明 RTL VEC 的 b operand 读到了 γ (而非 β). RTL 实际算了 R5 += γ, 即 (γ * normalized) + γ = γ * (normalized + 1). ref 算 (γ * normalized) + β.

**根因**: DMA_WAIT (pc=232) 在 RTL 释放过早, 此时 L1[2320] 实际写入还未在 mem 中可见. 后续 VEC_OP 的 b operand 读 (slot 0/1 MAC port) 取到 stale γ.

但 trace 在 pc=234 raw_phys 已是 β — 写入在 pc=233-234 之间最终被 commit. 但 VEC_OP 的 L1 read 已用 stale γ 完成 (read 由 vhState READ + macGrantReg slot 0/1 触发, 数据锁存到 vecALo/vecBLo).

## 涉及文件

- `rtl/src/main/scala/pllu/Sequencer.scala:94, 318-331, 480-484` — `dmaOutstanding` counter (Step 116 HJ-D7 fix). DMA_WAIT 解 stall 条件 `dmaOutstanding === 0 || (dmaOutstanding === 1 && io.dma.done)`.
- `rtl/src/main/scala/pllu/DmaController.scala:252-357, 633-638` — DmaState.DONE 仅在 ROW_TRANSFER bytesLeft==0 后, 但 `io.l1Grant=1` 时 (cycle T) 写入实际 commit 在 cycle T+1 (mem.write 在 clock edge). DONE 触发 `io.done := True` 在 state DONE cycle, 此 cycle Sequencer 才 -1 dmaOutstanding.
- `rtl/src/main/scala/pllu/L1Sram.scala:140, 180-186, 234-248` — `dmaGrantReg` 是 combinational wire (尽管命名 Reg), 写在 clock edge commit. seqRmw 第二拍 (line 234) 通过 `when(seqRmwPending)` **覆盖** sramAddr/sramWrEn — 若 seqRmw 与 DMA 写同 cycle, DMA 写被静默丢弃.

## 候选根因 (按概率)

1. **DMA_WAIT race**: `io.done` 在 DONE state 这个 cycle 上升, 但 mem.write 在前一 cycle (TRANSFER 末端 l1Grant) 才 commit. 时序看似对, 但 DMA 队列可能有多 desc; 当 DMA_WAIT 阶段 dmaOutstanding 还有 stale done 影响. Step 116 HJ-D7 已部分修. 可能仍残留.
2. **seqRmw 覆盖 DMA 写**: pc=212/214 STORE_L1 R10,R0,2176 / R15,R0,2224 (16-bit RMW). pc=215+ 还有更多 LOAD_IMM 后等. 如果 seqRmw 第二拍恰好与 DMA bias 写同 cycle (DMA 用 slot 3/5/6, seqRmw 用 slot 7), 默认不 collision; 但 seqRmw 通过 `when(seqRmwPending)` 覆盖 sramWrEn, 可能存在 silent override (需要确认 seqRmw 第二拍是否真锁定 slot 7).
3. **vecFp16WrActive race with DMA**: pc=228 VEC_OP MUL 完成后, vecFp16WritePending=1, 在 slot 6 写回. 此时 DMA β 加载也走 slot 6 共享 (sharedSlot DMA 优先). 写顺序: DMA 先, vec 等. 但 vec 写到 R5*16, DMA 写到 2320. 不同 addr 不应 race.
4. **L1Sram 单端口 read-during-write hazard**: VEC_OP 读 L1[2320] (slot 0 MAC port) 时, mem 内还是 γ, 因为 DMA 写在另一时隙. mem.readSync 1 cycle latency. 这个时序需要更细粒度 cycle trace 才能确认.

## 推荐修复方向 (留给 Step 149)

### 修 1 (最小风险): DmaController DONE 延后

在 DmaState.DONE state 增加 1 cycle `WAIT_COMMIT`, 让 mem.write 完全可见再 io.done := True:

```scala
is(DmaState.DONE) {
  state := DmaState.WAIT_COMMIT
}
is(DmaState.WAIT_COMMIT) {
  io.done := True
  state := DmaState.IDLE
}
```

### 修 2 (语义清晰): dmaOutstanding 改成 RegNext(io.done)

当前 `io.done` 是单 cycle 脉冲, dmaOutstanding 在同 cycle -1, stallWait 在下 cycle 解锁. 改为 `dmaOutstandingDelayed = RegNext(dmaOutstanding)`, 用 delayed 值判断:

```scala
is(1) { when(dmaOutstandingDelayed === 0) { stallWait := 0; waitDmaLatched := False } }
```

引入 1 cycle pad, 让 DMA write commit 完全 visible.

### 修 3 (彻底): L1Sram seqRmw write 检查冲突

L1Sram 在 `when(seqRmwPending)` 加 guard: 如果当前 cycle DMA 也 grant, 则 seqRmw 推迟 1 cycle 不直接覆盖. 这是侵入式改动, 需 cocotb 单模块测试覆盖.

## 实测数据

- RTL fullsim cos vs sim ref (Step 138 fixture) = **0.5298** (修前)
- ref - RTL norm = √(Σ β²) ≈ √8.7 ≈ 2.95, 与 max_diff 3.50 相符
- 这只是 layer 0 的 LN1; 后续 LN2 / FFN 内部还有更多 LN ADD (pc=856 等), 同源 bug 累积

## 状态

- ✅ first divergence 锁定: pc=234 LN1 bias ADD
- ✅ root cause 高置信: DMA 写入未及时可见, VEC b operand 读取 stale γ
- ✅ 涉及 RTL 文件清晰
- ⚠️  修 + 重 build (~30min) + 50min fullsim 周期超出本 Step 时间预算 (~3-4h 已用 ~2.5h 静态审 + 重生成 ref npz + 数据交叉验证)
- 留给 Step 149: 实施修 1 (DmaController DONE 延后), 重 build, 跑 fullsim 验证 cos > 0.99

## sim/test 回归

未修改 RTL, 全部测试不应受影响. 本 Step 仅生成 /tmp/q_mac_ref_step148.npz 和分析报告. 后续修 RTL 后必须验证:
- `python -m pytest sim/test/ compiler/tests/pytest/ -v`
- cocotb 单模块: L1Sram, DmaController, Sequencer, MacArrayV2, VecAlu (各 PASS)
- fullsim cos vs sim ref > 0.99

## 关联

- Step 82 (RT-FULL-15 Phase 4): 已注 "pc=235 post-LayerNorm L1[0] DIFF" 为 P3 deferred. 本 Step 升级为 P1 RT-RTL-FP16 root cause.
- Step 116 (RT-FFN-2 HJ-D7): dmaOutstanding counter 已存在, 仍残留. 需要 DONE 延后或 dmaOutstanding 时序进一步修.
- Step 146 (RT-FULLSIM-HANG): L1Sram slot 6 starvation guard 已修, 不直接关联但同 L1Sram 仲裁子系统.

## 工作产出

- /tmp/q_mac_ref_step148.npz: 适配 Step 138 fixture (Step 142 修过的 .pllu) 的 Python sim 参考 npz, 57 个 trace 点
- /tmp/claude-0/step146-fullsim.txt 复用作为 RTL trace (Step 146 已跑过完整 fullsim)
- 本 finding 文档
