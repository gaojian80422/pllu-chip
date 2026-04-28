---
name: Step 120 RT-FFN-2 — HJ-D8 修复无效, 当前调试方向耗尽
description: RoundRobinArbiter winId grant-once 锁存修复 fullsim 实测无效, max_diff 仍 7.29; 15 个假设全部证伪, 需新视角
type: project
---

# Step 120 / RT-FFN-2 — HJ-D8 修复无效, 当前调试方向耗尽

## 任务

Step 119 实施 HJ-D8 修复: RoundRobinArbiter winId 改为 grant cycle 锁存
一次, done 前不变 (granted reg flag). RTL 重生 + Vtop 重建 + 1h fullsim
验证.

## 实施

`RoundRobinArbiter.scala`:
```scala
val winId   = Reg(UInt(arbBits bits)) init(0)
val granted = Reg(Bool()) init(False)
when(anyReq && !granted) {
  winId   := selId
  granted := True
}
when(io.done) {
  granted := False
}
```

替代旧 `when(anyReq && !io.done) { winId := selId }`. Verilog 重生确认
granted 信号生成.

## 结果

```
[layer 0] MISMATCH: 512/512 max_diff=7.2871 mean_diff=0.533281
per-layer max_diff: ['7.2871']
```

**与 baseline 完全相同**. HJ-D8 证伪.

## 累计排除假设 (15)

| # | 假设 | step | 证据 |
|---|------|------|------|
| 1 | H1 MAC writeback 竞争 | 103 | 单元 bit-exact |
| 2 | H1' 累加器残留 | 105 | 设计预期 |
| 3 | H2 scatter 污染 | 104 | architecture |
| 4 | H3 FP16 RNE | 87 | 已修 |
| 5 | H4 writeAddr=inputAddr | 106 | sim/RTL 同语义 |
| 6 | H5 ActBlockReg 残留 | — | FSM 强制 latch |
| 7 | H6/HA SWAP guard 阻塞 | 108 | TDD PASS |
| 8 | HZ-A DMA 跳 word 0 | 111 | portB 实写 word 0 |
| 9 | HZ-B L2[0]=残留 | 110 | L2 dump = [0.2776] |
| 10 | HZ-C L2 上游错 | 110 | L2 内容正确 |
| 11 | HJ-A scatter route mux | 112 | 静态审 |
| 12 | HJ-D-bus-race | 114 | readSync 1-cycle 正确 |
| 13 | HJ-D3-RAW hazard | 114 | wbPrev forwarding 正确 |
| 14 | HJ-D7 DMA_WAIT spurious | 117 | dmaOutstanding fix 无效 |
| 15 | **HJ-D8 winId-desc mismatch** | **120** | **winId grant-once 修复 无效** |

## 状态: 调试方法耗尽

3+ 次 RTL fix 失败 + 14 次假设证伪 — Phase 4.5 iron law 严重触发.
**当前的 probe + 静态审 + 假设-修复 循环已不能定位 RT-FFN-2 root cause**.

### 已知事实 (可信)

1. layer 0 max_diff=7.2871 (恒定, baseline 与所有 fix 后相同)
2. 首发散点: V MAC pc=335 MAC_START 后 phys1 word 0 输出 vs Python sim ref 偏差
   `[+0.115, -0.098, +0.276, -0.221, +0.026, -0.121, +0.182, -0.187]`
3. V weight (L1[R8]=0x2000) RTL = ref bit-exact
4. attn_weights 区 (phys1 word 0..7) RTL ≠ ref 但 RTL 数据 = phys 0 baseline 内容
   (经 portB DMA 从 L2[某地址] 加载)
5. V MAC PlluUnit 单元级 (Step 103) 在 isolated test 中 bit-exact

### 已实施 RTL 修改 (semantically correct, 全保留)

- Step 116: Sequencer 加 dmaOutstanding counter, DMA_WAIT 等 outstanding=0
- Step 119: RoundRobinArbiter winId grant-once 锁存

二者都是合理的 RTL 改进, 即使不修 RT-FFN-2 也避免未来 race.

## Step 121 建议方向 (新视角)

### A. 验证 Python sim 自身正确性

`Python sim ref pc=326 phys1 word 0 = [0.2776, ...]` — 这数据从哪里来?
若 Python sim 实现错 (写 phys1 word 0 数据是 sim 自己的 host scaffolding,
RTL 不该有), 那 RTL 不写这数据本身就是 correct 行为, max_diff 来自其他原因.

实施: 跑 Python sim alone (`pytest sim/test/`), 用 numpy reference 对比, 确认
sim Pythia-70m 输出与 numpy bit-exact. 已知 1816/1816 PASS, 但需重 confirm
attention 区 specifically.

### B. 编译器 .pllu attention 区指令审计

V MAC region 由编译器生成. 检查 `compiler/python/pllu_compiler/passes/op_lowering.py`
attention lowering 是否有 RTL/sim 行为不一致的硬件假设. 例如:
- attn_weights DMA 是否真的应该从 L2[?] 加载 (vs Python sim 用 host 写 L1)
- V MAC operand placement 是否假设特定 ab 状态

### C. 重新跑 Pythia-70m 单层 numpy reference

用 transformers 库直接在 numpy 跑 Pythia-70m 单层, 对比:
1. Python sim 输出
2. RTL fullsim 输出

若 Python sim 本身偏离 numpy, 那 RT-FFN-2 是 sim bug 不是 RTL bug.

### D. PlluUnit 全单元测试覆盖 V MAC + attention 上下文

Step 103 单元测试是 isolated FP16 MAC, 不含 attention setup / SWAP 时序.
新单元测试: 把 fullsim V MAC entry 时的 L1 完整 snapshot 倒出, 在 PlluUnit
单元级 replay V MAC 序列 (pc=310..342), 看输出是否与 fullsim 一致.

如果单元 replay = fullsim → bug 在 PlluUnit 内部 (Step 103 没覆盖某 corner case)
如果单元 replay ≠ fullsim → bug 在 SoC 多 PLLU 交互层

## 工作区状态 (commit 后)

- HJ-D8 修复保留 in RTL (semantically correct)
- 不 commit RTL gen/ 文件除非 sbt 重生 (避免 noise)
- Step 120 finding + PROGRESS 更新

## 时间花费

- Step 119 fix 实施 + 重生 + 重建 + fullsim: 1h25min
- Step 120 分析 + finding: 20 min
- 累计本会话 RT-FFN-2 调试: ~12h
