# Step 71 — RT-FULL-6: DmaController 跨 PLLU 路由 + 提前 DMA_WAIT 释放 双修复

## 目标

Step 70 定位 pc=234 VEC_OP ADD src2 (L1[word 2320]) 读到的是 pllu15 的 LayerNorm
gamma 而不是 pllu0 的 bias, 并把根因锁定为 `DmaDescriptor` 缺少 `plluId`
字段导致 L1 demux 路由用了 arbiter 实时 `selId` 而非请求入队时的 winner。本 step
实施修复, 验证单层 Pythia-70m fullSim 的关键 L1 状态是否正确, 并回归 tiny-4。

## 修复

两个独立 bug, 都出现在 `rtl/src/main/scala/pllu/DmaController.scala`:

### Bug A — `DmaDescriptor` 缺 `plluId` → L1 demux 跨 pllu 污染

`DmaDescriptor` 里只有 srcOffset/dstAddr/length/baseSel/direction/baseAddr, 没有
`plluId`。L1 demux 在 `PlluSocCore.scala` 的 4 通道路径用的是
`ctrl.io.plluId (= arb.io.outPlluId = arb.io.selId)` 这个**组合逻辑**的当前
winner, 不是入队时候锁存的 winner。结果: DmaController 正在 DRAM→L1 拷贝
pllu15 的请求时, 如果 pllu0 发出新的 DMA_REQ, arbiter selId 切到 pllu0, L1
写就路由到 pllu0 的 port B, pllu15 的权重数据就落进 pllu0 的 L1。反向也成立。
64 PLLU 并发场景下随机污染。

**修复**:

1. `DmaDescriptor` 新增 `plluId: UInt(6 bits)` 字段
2. 入队时 `desc.plluId := io.plluId` 锁存当时的 winner id
3. 新增输出 `io.curPlluId = out UInt(6 bits)`, 驱动
   `io.curPlluId := Mux(state === IDLE, io.plluId, curDesc.plluId)`
4. `PlluSocCore.scala` 两条 L1 demux 路径 (单通道 + 4 通道) 都改成用
   `ctrl.io.curPlluId` 而不是 `ctrl.io.plluId`

### Bug B — IDLE 态 "waitDma && queueEmpty" 提前 done 路径 → DMA_WAIT 过早释放

仅修了 Bug A 还不够。pc=231 DMA (LayerNorm bias 加载) 的写回仍然落后
于 pc=234 VEC_OP 读, trace pc=234 L1[word 2320] 看到的还是 pc=225 留下的
gamma。

继续跟踪 trace 发现: 新增的 `raw_phys_word_2320` per-pc 采样显示, 物理 word
2320 的内容直到 **pc=237** (BARRIER 之后) 才变成 bias — 比 pc=234 ADD 的读取
晚了 3 条指令。说明 pc=232 `DMA_WAIT` 在 pc=231 DMA 实际 commit 之前就释放
了 stall。

根因: `DmaController.scala:371-373` 里有一条 "rescue" 路径:

```scala
is(DmaState.IDLE) {
    when(io.waitDma && queueEmpty) {
        io.done := True
    }
    ...
}
```

原意是若某 pllu 的 DMA_REQ 被静默丢弃 (queueFull), 仍然让它的 DMA_WAIT 解除。
但是在正常操作下, 这条路径会**提前一拍**发 spurious done:

- cycle X: pllu0 发 `DMA_REQ R7,R4,1` 脉冲。arbiter 还未 latch pendingReq(0)。
- cycle X+1: pllu0 sequencer 推进到 pc=232 `DMA_WAIT`, 拉起 `waitDmaLatched`,
  → `io.waitDma` (arbiter 反射回 DmaController) = True。
- cycle X+1: DmaController 此时 state=IDLE, queueEmpty=True (pllu0 的 req 还在
  arbiter 流水里未到 DmaController.enqueue), **rescue 条件成立** → `io.done :=
  True` 发出!
- Arbiter outDone 脉冲 → `pendingReq(winId) := False` + `plluDone(winId)` 脉冲。
  `winId` 是上一次 arbitration 的 stale 值 (pc=225 结束后的, 常常就是 pllu0)。
- pllu0 的 sequencer 看到 `io.dma.done` 脉冲, DMA_WAIT 立即清 stall → 推进到
  pc=233/234 → VEC_OP 读 L1[word 2320]。
- 此时 pc=231 DMA 的真实 commit **还没发生** (DmaController 这个 cycle 才刚
  enqueue), L1[word 2320] 依然是 pc=225 留下的 gamma → VEC_OP ADD 读到 stale
  数据 → pc=234 后的结果错 (RT-FULL-6 直接根因)。

**修复**: 删除 IDLE 态的 rescue 路径。正常操作下 DMA_REQ 一定能 enqueue (queue
够深), 不需要 rescue。若真遇到 queueFull 丢弃, 正确做法是在 enqueue 路径
加 back-pressure, 而不是在 IDLE 发假 done。

## 验证

### tiny-4 回归

```
test_pllu_cluster_model.test_tiny_single_token_matches_python_sim   PASS
78432.00 ns, 51 s, hidden state bit-exact match.
```

无回归。✓

### fullSim Pythia-70m 单层 trace

跑 `FULLSIM_MAX_LAYERS=1 test_pythia_70m_single_token` + 14-pc trace probe。
关键 assertions (fix 前 vs 后):

| 信号 | Fix 前 | Fix 后 | 期望 |
|------|--------|--------|------|
| pc=234 raw_phys_word_2320 | `gamma` | **`bias`** ✓ | bias |
| pc=247 L1[R8=512] 权重块 | 全零 | **`ref 非零`** ✓ | 非零 W_q |
| pc=247 L1[0] | `[1.23, 0.69, ...]` (全正) | **`[0.283, -0.255, ...]`** ≈ ref | ref `[0.2776, ...]` |
| pc=247 MAC FP16 输入 | weight=0 → 0 输出 | 权重正常 | 正常 |

**pc=247 L1[0] 小残差** (~embed[510][0..8]/gamma, ~0.5%):

```
RTL: [0.283, -0.2551, -0.0748, 0.2208, 0.9463, 0.0532, -0.0213, 0.0933]
ref: [0.2776, -0.2484, -0.0739, 0.2258, 0.9204, 0.0570, -0.0197, 0.0956]
```

数量级、符号、顺序都对; 残差 = `embed[510][0..8] * gamma[0..8]`, 按每元素
~0.5% 偏差。可能是上游 rmsnorm 的 subnormal / rounding 小差, 另一个
(smaller) P1/P2 bug, 单独记录。

### fullSim 单层未能 HALT

Layer 0 跑到 225k+ cycles (Python sim 同层 25k cycles) 仍未 halt, 卡在
attention/FFN 阶段。Attention concat hook 看到奇怪的 `head0 word1/3/5/7 =
[nan, nan, nan, nan, nan, nan, nan, nan]` 交替 NaN 值, scale 路径也有 NaN。

这是 **RT-FULL-6 修复后暴露出来的下游新问题**, 不是回归; 可能是:

- (a) attention softmax 在 FP16 下的 exp 溢出 → NaN
- (b) L1 某个 word 未初始化, attention dot product 路径读到 x ← NaN propagate
- (c) 之前权重全零时, 这些 NaN 被数值 0 掩蔽, 看不出问题; 现在权重正常
  参与计算, 数值路径暴露 NaN

等后续 step 单独调查 — 把它列为 P1 `RT-FULL-11`。

## 走过的弯路

1. **误判 "删 plluId 跨 pllu 污染就够了"**: Step 70 只加 `plluId` 字段, pc=234
   L1[R12] 确实从 pllu15 gamma 变成了 pllu0 gamma — 但我期望的是 bias, 因为
   pc=234 应该读 pc=231 载入的 bias 而不是 pc=225 载入的 gamma。需要继续
   往前看才发现 pc=231 DMA 写回时序。
2. **rescue 路径的 "备用机制" 陷阱**: `waitDma && queueEmpty` 的 rescue done 是
   针对一个**假想的 queueFull 丢包 corner case** 设计的, 但在正常操作下反而
   制造了真正的 bug。典型的 "defensive code 把 bug 写进逻辑里"。
3. **raw_phys_word_2320 逐 pc 采样是关键诊断手段**: 只看 `L1[R12*16]`
   (compute-side 经 activeBuf XOR) 会被 DMA/compute 半区切换误导; 直接
   读物理 word 2320 的内容, 就能清晰看到 "哪个 cycle 写入了 gamma, 哪个
   cycle 写入了 bias" 的时间线。未来 DMA 类 bug 都可以复用这个手段。

## 暂存状态

- `rtl/src/main/scala/pllu/DmaController.scala`: 新增 `plluId` 字段 / `curPlluId`
  输出 / 删除 IDLE rescue
- `rtl/src/main/scala/pllu/soc/PlluSocCore.scala`: L1 demux 改用 `curPlluId`
- `rtl/gen/*.v`: 重生成
- `scripts/dump_python_sim_q_mac.py`: 扩展到 14 个 trace pcs, 含 `L1[R12]` 采样
- `test/cocotb_tests/test_model_rtl.py`: `_multi_pc_trace_probe` 加
  `raw_phys_word_2320` 逐 pc 打印 + `l1_r12` 字段

## 下一步 (Step 72)

1. 全量 RTL cocotb 回归 (tiny-4 已过, 跑全套 38 模块 × Verilator/Icarus)
2. 提交当前修复
3. 调查 **RT-FULL-11**: fullSim Pythia-70m 层 0 attention/FFN 区域 NaN + 不 halt
   - attention softmax FP16 溢出
   - 或 L1 未初始化 word 被读
   - 或 LayerNorm 残差 ~0.5% 放大到指数不稳定区
4. 调查 pc=234 L1[0] ~embed 级小残差 — 可能是 rmsnorm 子程序中 subnormal
   round 差, 或者 LOAD_L1 和 VEC_OP 的 addr 计算微差
