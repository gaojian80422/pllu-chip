# 全仓库审查问题修复设计文档

**日期**: 2026-03-21
**范围**: P0 全部 + P1 功能性 bug（排除时序优化和 SD 控制器）
**修复项**: 19项，涉及 ~15 个 Scala RTL 文件 + ~4 个 Python sim 文件

## 背景

对 PLLU-T1 全仓库进行 6 维度并行审查后，发现 P0×4、P1×22、P2×20、P3×15 共约 60 个问题。本次修复聚焦 **P0 + P1 功能性 bug**（共 19 项），时序优化（VecAlu/Reduce/LUT 流水线化）留待 FPGA 验证提供真实时序报告后再决定，SD 控制器作为独立特性后续实现。

## 设计决策记录

### D1: VEC_OP lane_mask 扩展方案

**问题**: ISA `imm[7:4]` 只有 4-bit，无法独立控制 8 个 VecAlu lane。

**决策**: 使用 immediate 保留区域扩展到 8-bit。

```
VEC_OP 立即数布局（修改后）:
  imm[3:0]   = 操作类型 (4-bit, 14种操作)
  imm[11:4]  = lane mask  (8-bit, 从4-bit扩到8-bit)
  imm[13:12] = 保留 (2-bit)
```

**理由**: 指令自包含（无隐式状态依赖）、无需新指令、硬件改动最小、保持 ISA 编码格式不变。

**ISA 迁移影响**: 这是一个向后兼容的变更。旧编码 `imm[7:4]` 的 4-bit mask 在新布局中仍然占据 `imm[7:4]`，只是高位 `imm[11:8]` 从"保留(应为0)"变为 mask 的高 4-bit。旧微程序中 `imm[11:8]=0` 意味着 lane 4-7 的 mask=0（被屏蔽），这与旧行为一致（旧代码 `.resize(8)` 零扩展，高 4 lane 总是被屏蔽）。因此旧微程序无需修改，新微程序可以利用完整 8-bit mask。所有现有测试兼容。

### D4: DMA 地址参数约定

**问题**: ISA 规格文本说"R[src1] 始终映射 DRAM/L2 侧，R[src2] 始终映射 L1 侧"，但 RTL 和 Python sim 均采用"src=读端, dst=写端"约定（方向反转时 src/dst 含义对换）。RTL 与 sim 一致，只是 ISA 规格文本描述不准确。

**决策**: 更新 ISA 规格文本以匹配 RTL/sim 的实际实现。采用"src=读端, dst=写端"约定：
- `DMA_REQ src1, src2, imm`: src1 提供读端偏移，src2 提供写端偏移
- DRAM_TO_L1: 读 DRAM[base + R[src1]*16]，写 L1[R[src2]*16]
- L1_TO_DRAM: 读 L1[R[src1]*16]，写 DRAM[base + R[src2]*16]
- L2_TO_L1: 读 L2[R[src1]*16]，写 L1[R[src2]*16]
- L1_TO_L2: 读 L1[R[src1]*16]，写 L2[R[src2]*16]

**理由**: RTL 和 sim 已一致，改规格文本比改两份实现风险低得多。"src=读端"的语义也更直觉。

### D2: SD 控制器

**决策**: 本次不修复，作为独立特性按需实现。SD 控制器的响应接收和数据传输需要完整的状态机开发（~200-300行 RTL），属于特性开发而非 bug fix。当需要 SD 卡独立启动（脱离 Host PC）时实现。

### D3: 时序关键路径

**决策**: VecAlu（14 ops 全并行组合）、ReduceUnit PREFIX_SUM（7级 FP16 加法）、LutUnit Cycle0（2×FP16乘+1×减+优先编码器）的流水线化留待 FPGA 验证阶段。FPGA 综合报告将提供真实关键路径数据来指导优化。

## 修复项清单

### 第一组: 总线/仲裁 — 阻塞级

#### Fix-1: DMA 描述符 off-by-one [P0]

**文件**: `rtl/src/main/scala/pllu/DmaController.scala`

**问题**: `readSync(rdPtr)` 有 1 周期延迟。`DISPATCH_READ` 中递增 `rdPtr` 后，`DISPATCH_SETUP` 捕获的 `readData` 已指向新地址。每个 DMA 传输执行错误的描述符。

**修复**:
- 将 `rdPtr` 递增从 `DISPATCH_READ` 移至 `DISPATCH_SETUP`（数据捕获之后）
- 合并 enqueue/dequeue 计数逻辑为原子操作：
  ```
  when(enqueue && dequeue) { count不变 }
  .elsewhen(enqueue) { count += 1 }
  .elsewhen(dequeue) { count -= 1 }
  ```

**验证**:
- 实现后先审查 `test_dma_controller.py` 的描述符入队顺序和预期结果——如果现有测试只入队单个描述符，off-by-one 不会暴露；多描述符测试才能触发
- 新增测试: 入队 3 个不同描述符（不同方向/地址），验证执行顺序严格 FIFO
- 现有 cocotb DMA 测试全部重新运行

#### Fix-2: AXI-Lite 仲裁器地址丢失 [P0]

**文件**: `rtl/src/main/scala/pllu/soc/AxiLite4SimpleArbiter.scala`, `rtl/src/main/scala/pllu/soc/AxiLiteCrossbar.scala`

**问题 A**: IDLE 状态中 `io.ibus.ar.ready := True` 无条件置高，下游未 ready 时地址被消耗但未转发。RISC-V 挂死。

**修复 A**: 输入 ready 取决于输出 ready：
```scala
// 旧: io.ibus.ar.ready := True (无条件)
// 新: io.ibus.ar.ready := io.out.ar.ready (下游接受时才接受)
```
对 AW 通道同理。

**问题 B**: AxiLiteCrossbar slave AW/W/AR valid 只持续一周期，slave 未 ready 时请求丢失。

**修复 B**: 增加状态锁存——当 slave 未 ready 时，保持 valid 和 payload 直到握手完成。

**验证**: cocotb `test_axi4_arbiter.py` + `test_axi_interconnect.py` 增加 slave 背压场景测试。

#### Fix-3: WAIT_DMA 永久挂起 [P1]

**文件**: `rtl/src/main/scala/pllu/DmaController.scala`, `rtl/src/main/scala/pllu/soc/PlluSocCore.scala`

**问题**: `waitDma := False` 硬连线 + DONE 状态无 `io.done` 脉冲。所有 PLLU 的 WAIT_DMA 指令永不结束。

**修复**（分三步，Sequencer 输出端 + DMA 控制器 + SoC 连线均修正）:

1. **DmaController.scala**: DONE 状态增加 `io.done := True`（单周期脉冲），表示"当前传输完成"
2. **DmaController.scala**: IDLE 状态中，当 `io.waitDma && queueEmpty` 时也产生 `io.done := True`，表示"所有排队传输完成"
3. **PlluSocCore.scala**: 移除 `dmaController.io.waitDma := False`。将 `DmaRequestArbiter` 扩展增加 `io.plluWaitDma(numPllus)` 输入（来自各 PLLU 的 Sequencer `io.dma.waitDma`）。当任一 PLLU 的 waitDma 为高时，`dmaController.io.waitDma := True`。DMA controller 在队列空时产生 done，通过 arbiter 的 `plluDone(i)` 路由回发起 waitDma 的 PLLU

**与 Fix-8 的协调**: Fix-8 将 Sequencer 端的 `io.dma.waitDma` 从脉冲改为锁存（stall 期间保持 True），确保 DMA controller 在整个等待期间都能看到 waitDma 信号。两个 Fix 必须一起实现才能完成 DMA_WAIT 功能链。

**验证**: cocotb `test_dma_controller.py` 增加 WAIT_DMA→done 测试；`test_pllu_unit.py` 增加 DMA_WAIT 指令端到端测试。

### 第二组: 数据通路时序

#### Fix-4: DMA DRAM/L2 读数据时序 [P1]

**文件**: `rtl/src/main/scala/pllu/DmaController.scala`

**问题**: DRAM/L2 读数据在 grant 同周期捕获，但 readSync 有 1 周期延迟。捕获的是上一次的数据。

**修复**: 读路径增加 `WAIT_DATA` 状态。grant 后进入 WAIT_DATA 等一周期，再捕获数据并写入 L1/DRAM。

**吞吐量影响**: 每次 16 字节读传输增加 1 周期延迟。对于 16KB 传输（1024×16B），从 ~1024 周期增加到 ~2048 周期。这是正确性 vs 性能的权衡——当前优先保证正确性。后续可通过流水线化（grant N 的数据捕获与 grant N+1 的请求重叠）恢复吞吐量，但 FSM 复杂度会增加。

**验证**: 现有 cocotb DMA 测试应 PASS（数据正确性验证）。

#### Fix-5: L2 AXI 适配器无 grant 检查 [P1]

**文件**: `rtl/src/main/scala/pllu/soc/PlluSocCore.scala`

**问题**: L2 AXI adapter 读/写路径不检查 `rvGrant`，L2 竞争下捕获错误数据或写被丢弃。

**修复**: 读/写 FSM 增加 grant 等待：
- 读: 请求后等待 `rvGrant`，grant 后再等一周期（readSync 延迟），然后捕获数据
- 写: 请求后等待 `rvGrant`，grant 表示写入完成

**验证**: cocotb `test_sim_top.py` 中的 DRAM 读写测试。

#### Fix-6: PlluL2Bridge l2Done 提前一周期 [P1]

**文件**: `rtl/src/main/scala/pllu/soc/PlluL2Bridge.scala`

**问题**: `l2Done`（= `plluGrant`）与地址呈现同周期触发，但 readSync 数据要下一周期才可用。

**修复**: 读 grant 延迟一拍，并锁存 winId 以防 arbiter 在延迟期间切换：
```scala
// 锁存读请求的 winner ID
val readGrantPending = Reg(Bool()) init False
val readWinIdReg = Reg(UInt(log2Up(numPllus) bits))

when(l2Grant && !isWrite) {
  readGrantPending := True
  readWinIdReg := arb.io.winId
}
when(readGrantPending) {
  readGrantPending := False  // 只持续一拍
}

// 写grant立即，读grant延迟一拍
for(i <- 0 until numPllus) {
  io.plluGrant(i) := (readGrantPending && readWinIdReg === i) ||
                      (l2Grant && isWrite && arb.io.winId === i)
}
```
同时需要确保 arbiter 的 `io.done` 也延迟，防止 arbiter 在读数据就绪前切换到下一请求：
```scala
arb.io.done := (l2Grant && isWrite) || readGrantPending  // 读完成延迟一拍
```

**验证**: cocotb `test_pllu_l2_bridge.py` + 新增连续读写交替测试。

#### Fix-7: L1 debug/RMW 时隙冲突 [P1]

**文件**: `rtl/src/main/scala/pllu/L1Sram.scala`

**问题**: `seqRmwPending` 覆盖 debug 时隙 7 的 SRAM 操作，但 `dbgGrant` 已置高，调试读返回脏数据。

**修复**: RMW pending 时抑制 debug grant：
```scala
val dbgGrantReg = io.dbgRdReq && (slotCnt === 7) && !seqRmwPending
```

**已知限制**: 被抑制的 debug 请求不会重试——调试读被静默丢弃。这在正常运行中可接受（debug 是尽力而为），但持续 RMW 期间调试读可能饥饿。如需改进，可增加 pending 标志在下一个 slot 7 重试，但当前阶段不实现。

**验证**: cocotb `test_l1_sram.py`。

### 第三组: Sequencer 信号语义

#### Fix-8: 同步信号单脉冲问题 [P1]

**文件**: `rtl/src/main/scala/pllu/Sequencer.scala`

**问题**: WAIT_DONE/WAIT_MSG/BARRIER/DMA_WAIT 的请求信号只持续执行周期的一个脉冲，stall 期间不保持。下游如果需要 level 信号会丢失请求。

**修复**: 统一为锁存模式（与 L2 stall 的实现一致）：
```scala
// 进入stall时锁存
val waitDoneLatched = Reg(Bool()) init False
when(d.isWaitDone && deValid) { waitDoneLatched := True }
when(stallWait === 0) { waitDoneLatched := False }  // stall退出时清除
io.sync.waitDone := waitDoneLatched
```
对 WAIT_MSG、BARRIER、DMA_WAIT 同理。

**验证**: cocotb `test_sequencer.py` + `test_pllu_unit.py`。

#### Fix-9: LOOP_START 溢出不设 errorReg [P1]

**文件**: `rtl/src/main/scala/pllu/Sequencer.scala:421`

**修复**: 在 `when(loopStack.io.overflow)` 块中增加 `errorReg := True`。

**验证**: cocotb `test_sequencer.py` 已有 loop overflow 测试，检查 error 输出。

#### Fix-10: L2_STORE_V 盲锁 L1 数据 [P1]

**文件**: `rtl/src/main/scala/pllu/Sequencer.scala:367-371`

**问题**: L2_STORE_V 在第一个 stall 周期盲锁 `io.l1.vecRd128`，但 L1 时隙可能未服务该读请求。

**修复**: 等待 L1 grant 信号再锁存：
```scala
when(l2WrReg && !l2WrDataLatched && io.l1.seqGrant) {
  l2WrDataReg := io.l1.vecRd128
  l2WrDataLatched := True
}
```

**验证**: cocotb sequencer L2 相关测试。

### 第四组: 计算单元正确性

#### Fix-11: ReduceUnit fp16_gt 不一致 [P1]

**文件**: `rtl/src/main/scala/pllu/ReduceUnit.scala`

**问题**: 局部 `fp16_gt` 缺少 +0/-0 相等判断，与 `Fp16Ops.fp16_gt` 行为不同。

**修复**: 删除 ReduceUnit 内的局部 `fp16_gt` 定义，改用 `Fp16Ops.fp16_gt`。

**验证**: cocotb `test_reduce_unit.py` 增加 +0 vs -0 边界测试。

#### Fix-12: FP16 denorm flush-to-zero [P1]

**文件**: `rtl/src/main/scala/pllu/Fp16Ops.scala`

**问题**: 非规格化 FP16 数（exp=0, man≠0）被错误处理——hidden bit 应为 0 但代码加了 1。

**修复**: 在 `fp16_mul` 和 `fp16_add` 入口处增加 denorm flush（保留符号位，flush 为带符号的零）：
```scala
def fp16_flush_denorm(x: Bits): Bits = {
  val isDenorm = x(14 downto 10) === 0 && x(9 downto 0) =/= 0
  Mux(isDenorm, x(15) ## B(0, 15 bits), x)  // 保留sign bit, exp+man清零
}
val a_flushed = fp16_flush_denorm(a)
val b_flushed = fp16_flush_denorm(b)
```
然后用 `a_flushed`/`b_flushed` 替换后续逻辑中的 `a`/`b`。负 denorm（如 `0x8001`）flush 为 `-0`（`0x8000`）而非 `+0`。

**验证**: cocotb `test_vec_alu.py` 增加 denorm 输入测试。

#### Fix-13: PriorityQueue 负数比较 [P1]

**文件**: `rtl/src/main/scala/pllu/PriorityQueue.scala`

**问题**: `entryValues(i).asUInt > newVal.asUInt` 对负 FP16 值结果错误（负值 sign bit=1 被当作最大值）。

**修复**: 替换为 `Fp16Ops.fp16_gt(entryValues(i), newVal)`。所有比较点统一用 `Fp16Ops.fp16_gt`。

**验证**: cocotb `test_priority_queue.py` 增加含负值的 top-k 测试。

### 第五组: SoC 外设

#### Fix-14: UART FIFO push/pop 竞争 [P1]

**文件**: `rtl/src/main/scala/pllu/soc/UartCtrl.scala`

**问题**: TX/RX FIFO 的 push 和 pop 同周期发生时，last-writer-wins 导致计数丢失。

**修复**: 合并 TX count 逻辑为单一优先级链：
```scala
when(txPush && txPop) { /* count不变 */ }
.elsewhen(txPush) { txCount := txCount + 1 }
.elsewhen(txPop)  { txCount := txCount - 1 }
```
RX count 同理。将 pop 逻辑从 TX/RX 状态机中移出，集中处理。

**验证**: cocotb `test_uart_ctrl.py` 增加同时 push+pop 测试。

#### Fix-15: UART IRQ 连接 [P1]

**文件**: `rtl/src/main/scala/pllu/soc/PlluSocCore.scala`, `rtl/src/main/scala/pllu/soc/InterruptCtrl.scala`

**问题**: `uartCtrl.io.irq` 声明但未连接到 InterruptCtrl。

**决策**: 扩展 InterruptCtrl 从 8 源到 9 源，UART_RX 作为 bit8。

**修复**:
1. `InterruptCtrl.scala`: `numSources` 参数化（当前已写死 8）。改为构造参数 `numSources: Int = 8`，所有 `Bits(8 bits)` 改为 `Bits(numSources bits)`。INT_PENDING/INT_ENABLE/INT_CLEAR 宽度跟随 `numSources`（AXI 数据总线 32-bit，最多支持 32 个中断源，9 没有对齐问题）
2. `PlluSocCore.scala`: 实例化 `InterruptCtrl(numSources = 9)`，bit8 接 `uartCtrl.io.irq`
3. `docs/hardware_spec.md`: 中断映射表增加 `bit8 = UART_RX`

**理由**: 保持现有 bit0-7 映射不变，固件无需修改。扩展到 9 源的改动最小（只影响寄存器宽度）。

**验证**: cocotb `test_interrupt_ctrl.py` — 需更新测试以覆盖 9 源配置。

### 第六组: Python Sim 修复

#### Fix-16: VEC_OP lane_mask 传递 + ISA 扩展 [P0]

**文件**: `sim/sequencer.py`, `sim/pllu.py`, `sim/vec.py`

**修复**:
- `sequencer.py`: `lane_mask = (imm >> 4) & 0xFF`（从 `& 0xF` 改为 `& 0xFF`）
- `pllu.py` `_on_vec_op`: 传递 `lane_mask` 参数到 `vec_execute(opcode, a, b, lane_mask=lane_mask)`
- `vec.py` `vec_execute`: 确认已正确应用 `lane_mask`（已有此参数，只是没被传入）

**验证**: `pytest sim/test/test_vec.py` — 增加 lane_mask 测试用例。

#### Fix-17: L2_LOAD_V/STORE_V stall 无唤醒 [P1]

**文件**: `sim/pllu.py`

**问题**: `check_wakeup()` 不处理 "l2_load_v"/"l2_store_v" stall reason，仿真永久挂起。

**修复**: 在 `check_wakeup()` 中增加 L2 操作处理。功能仿真中 L2 传输是同步完成的（不模拟多周期延迟），因此在 stall 进入时执行实际数据传输，然后立即唤醒：

```python
if self.seq.stall_reason == "l2_load_v":
    # 执行 L2→L1 数据搬运（在stall进入时触发）
    self._do_l2_load_v()  # 读L2, 写L1
    self.seq.stalled = False
    self.seq.stall_reason = None
elif self.seq.stall_reason == "l2_store_v":
    self._do_l2_store_v()  # 读L1, 写L2
    self.seq.stalled = False
    self.seq.stall_reason = None
```

需要在 `pllu.py` 中新增 `_do_l2_load_v()` 和 `_do_l2_store_v()` 辅助方法，从 sequencer 的寄存器状态中提取地址和长度，执行 L1↔L2 数据复制。

**验证**: `pytest sim/test/test_pllu.py` + 新增 L2_LOAD_V/L2_STORE_V 功能测试。

#### Fix-18: DMA 地址约定 — 规格文本更新 [P1]

**文件**: `docs/hardware_spec.md`, `sim/dma.py`（审查确认）

**问题**: ISA 规格文本说"R[src1] 始终映射 DRAM/L2 侧"，但 RTL 和 Python sim 均采用"src=读端, dst=写端"约定。**RTL 和 sim 一致，规格文本不准确。**

**修复**（参见设计决策 D4）:
1. `docs/hardware_spec.md`: 更新 DMA_REQ 指令描述，明确"src1=读端偏移, src2=写端偏移"约定
2. `sim/dma.py`: 审查确认当前实现与 D4 约定一致。**不做代码变更**——原始审查报告的"src/dst 反转"诊断是对照旧规格文本得出的，实际上 RTL 和 sim 行为正确且一致

**验证**: `pytest sim/test/test_dma.py` 确认现有测试全部 PASS（无代码变更，仅规格文本更新）。

#### Fix-19: 硬件规格文档更新

**文件**: `docs/hardware_spec.md`

更新内容:
- VEC_OP 立即数布局: `imm[11:4]` = 8-bit lane mask（向后兼容，见 D1）
- DMA_REQ 参数约定: "src1=读端, src2=写端"（见 D4）
- LUT inv_range: 标注"由软件预计算"（与 RTL 实现对齐）
- Sequencer 指令数: "40条" → "42条"
- 中断映射: 增加 bit8 = UART_RX（见 Fix-15）

## 排除项记录

| 问题 | 严重度 | 排除原因 | 后续处理 |
|------|--------|---------|---------|
| VecAlu 14 ops 全并行组合 | P1-时序 | 等 FPGA 时序报告 | Phase 2 |
| ReduceUnit PREFIX_SUM 7级级联 | P1-时序 | 等 FPGA 时序报告 | Phase 2 |
| LutUnit Cycle0 组合深度 | P1-时序 | 等 FPGA 时序报告 | Phase 2 |
| MacArray dequant 组合深度 | P2-时序 | 等 FPGA 时序报告 | Phase 2 |
| SD 控制器空壳 | P1 | 独立特性开发（非 bug fix） | 需要 SD 卡独立启动时实现 |
| ARGMAX 结果格式 | P1 | 需先验证 Sequencer 解包 | 验证后决定 |
| PQ k 编码 | P1 | 需先验证 Sequencer 传递 | 验证后决定 |
| DMA_STATUS 位布局 | P2 | 改进批次 | P2 批次 |
| 其余 P2/P3 | P2-P3 | 优先级较低 | 分批处理 |

## 依赖关系

```
Fix-1 (DMA描述符) ── 独立
Fix-2 (AXI仲裁器) ── 独立
Fix-3 (WAIT_DMA)   ── 依赖 Fix-1 (DMA done 信号), 协调 Fix-8 (信号锁存)
Fix-4 (DMA读时序)  ── 可与 Fix-1 合并（同文件）
Fix-5 (L2 AXI)    ── 独立
Fix-6 (L2Bridge)   ── 独立
Fix-7 (L1 RMW)    ── 独立
Fix-8 (Seq信号)   ── 协调 Fix-3 (DMA_WAIT 信号链)
Fix-9 (LoopErr)   ── 独立
Fix-10 (L2StoreV) ── 独立
Fix-11 (Reduce)   ── 独立
Fix-12 (Denorm)   ── 独立
Fix-13 (PQ比较)   ── 独立 (使用已有的 Fp16Ops.fp16_gt, 不依赖 Fix-12)
Fix-14 (UART)     ── 独立
Fix-15 (UART IRQ) ── 独立
Fix-16 (Sim mask) ── 独立
Fix-17 (Sim L2)   ── 独立
Fix-18 (DMA约定)  ── 独立（仅文档更新）
Fix-19 (文档)     ── 最后执行，汇总 D1/D4/Fix-15 的文档变更
```

## 建议实现顺序

按风险分层，低风险先行：

**阶段 A（低风险，独立修复）**: Fix-9, Fix-11, Fix-12, Fix-13, Fix-14, Fix-16, Fix-17
- 每个改动小且自包含，回归风险低
- 完成后运行全量测试建立基线

**阶段 B（中风险，独立修复）**: Fix-7, Fix-10, Fix-15
- 改动稍大但仍独立

**阶段 C（高风险，DMA 子系统）**: Fix-1 + Fix-4（同文件合并），然后 Fix-3 + Fix-8（协调实现）
- DMA 控制器 FSM 核心逻辑变更，需要仔细验证
- Fix-3 和 Fix-8 必须一起实现才能完成 DMA_WAIT 功能链

**阶段 D（高风险，总线织构）**: Fix-2, Fix-5, Fix-6
- AXI 仲裁器和 L2 桥接器是系统关键路径
- 每个修复后立即运行 `test_sim_top.py` 验证系统级连通性

**阶段 E（收尾）**: Fix-18, Fix-19
- 纯文档更新，无代码风险

## 验证策略

1. 每个 Fix 完成后运行其对应的 cocotb/pytest 测试
2. 每个阶段完成后运行全量 `pytest sim/test/ -v`（301 tests）
3. 阶段 C/D 完成后额外运行 `test_sim_top.py`（系统级验证）
4. 全部完成后重新生成 Verilog 并编译验证
5. 更新 PROGRESS.md
