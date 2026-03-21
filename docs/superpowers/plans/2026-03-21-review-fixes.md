# 全仓库审查修复 Implementation Plan

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Fix 19 P0+P1 functional bugs found in the full-repo review, organized by risk level.

**Architecture:** Fixes span RTL (SpinalHDL/Scala), Python sim, and docs. Each fix is self-contained with its own test. RTL changes require Verilog regeneration via `cd rtl && sbt "runMain pllu.GenerateVerilog"`. Python sim tests run via `pytest sim/test/ -v`.

**Tech Stack:** SpinalHDL (Scala), Python 3.10+, numpy, pytest, cocotb (RTL verification)

**Spec:** `docs/superpowers/specs/2026-03-21-review-fixes-design.md`

---

## Chunk 1: Phase A — Low-Risk Independent Fixes

### Task 1: Fix-16 — VEC_OP lane_mask 传递 + ISA 8-bit 扩展 [P0]

**Files:**
- Modify: `sim/sequencer.py:194`
- Modify: `sim/pllu.py:140`
- Test: `sim/test/test_vec.py`

- [ ] **Step 1: Write failing test for 8-bit lane_mask**

在 `sim/test/test_vec.py` 末尾添加:
```python
def test_lane_mask_8bit():
    """测试完整8-bit lane mask, 包括高4位lane"""
    a = np.ones(8, dtype=np.float16)
    b = np.ones(8, dtype=np.float16) * 2
    # mask = 0xF0: 仅 lane 4-7 活跃
    result = vec_execute(VecOp.ADD, a, b, lane_mask=0xF0)
    expected = np.array([0, 0, 0, 0, 3, 3, 3, 3], dtype=np.float16)
    np.testing.assert_array_equal(result, expected)
```

- [ ] **Step 2: Run test to verify it passes (vec_execute already supports 8-bit)**

Run: `pytest sim/test/test_vec.py::test_lane_mask_8bit -v`
Expected: PASS (vec_execute 已有 lane_mask 参数，只是 pllu.py 没传)

- [ ] **Step 3: Fix sequencer.py — 扩展 lane_mask 到 8-bit**

`sim/sequencer.py:194` — 将 `& 0xF` 改为 `& 0xFF`:
```python
                lane_mask = (imm >> 4) & 0xFF
```

- [ ] **Step 4: Fix pllu.py — 传递 lane_mask 到 vec_execute**

`sim/pllu.py:140` — 增加 `lane_mask=lane_mask` 参数:
```python
        result = vec_execute(opcode, a, b, lane_mask=lane_mask)
```

- [ ] **Step 5: Run full vec tests**

Run: `pytest sim/test/test_vec.py -v`
Expected: ALL PASS

- [ ] **Step 6: Commit**

```bash
git add sim/sequencer.py sim/pllu.py sim/test/test_vec.py
git commit -m "fix(sim): VEC_OP lane_mask 扩展到 8-bit 并正确传递到 vec_execute"
```

### Task 2: Fix-17 — L2_LOAD_V/STORE_V stall 唤醒 [P1]

**Files:**
- Modify: `sim/pllu.py:243-268`
- Test: `sim/test/test_pllu.py`

- [ ] **Step 1: Write failing test for L2_LOAD_V stall wakeup**

在 `sim/test/test_pllu.py` 中添加:
```python
def test_l2_load_v_wakeup():
    """L2_LOAD_V should not hang — stall should be immediately resolved"""
    from sim.pllu import Pllu
    from sim.l2_sram import L2Sram
    from sim.isa import Opcode, encode
    l2 = L2Sram()
    pllu = Pllu(pllu_id=0, l2=l2)
    # 在L2中写入测试数据
    test_data = np.arange(8, dtype=np.float16).tobytes()
    l2.write_block(0, test_data)
    # 设置寄存器: R3=0 (L1目标地址偏移), R4=0 (L2源地址偏移)
    pllu.sequencer._write_reg(3, 0)
    pllu.sequencer._write_reg(4, 0)
    # 加载 L2_LOAD_V 指令
    insts = [encode(Opcode.L2_LOAD_V, dst=3, src1=4, imm=0),
             encode(Opcode.HALT)]
    for i, inst in enumerate(insts):
        pllu.sequencer.iram[i] = inst
    # 运行多个周期
    for _ in range(10):
        pllu.tick()
    # 应当不卡住, sequencer 应已执行完 HALT
    assert not pllu.sequencer.stalled, "L2_LOAD_V should not leave sequencer stalled"
    assert pllu.sequencer.halted
```

- [ ] **Step 2: Run test to verify it fails**

Run: `pytest sim/test/test_pllu.py::test_l2_load_v_wakeup -v`
Expected: FAIL — sequencer stays stalled

- [ ] **Step 3: Add L2 stall wakeup to check_wakeup()**

`sim/pllu.py` — 在 `check_wakeup()` 方法的 `elif reason == "send_busy":` 块之后添加:
```python
        elif reason in ("l2_load_v", "l2_store_v"):
            # 功能仿真: L2操作已在 _on_l2_load_v / _on_l2_store_v 回调中
            # 同步完成了数据搬运, 此处只需唤醒 sequencer
            self.sequencer.resume()
```

注意: 实际的 L2 数据搬运已在回调 `_on_l2_load_v` (pllu.py:211-215) 和 `_on_l2_store_v` (pllu.py:217-221) 中完成。这些回调在 sequencer 执行 L2_LOAD_V/L2_STORE_V 指令时被调用，先完成数据复制，再设置 stalled=True。因此 check_wakeup 只需 resume，无需额外数据搬运。

- [ ] **Step 4: Run test to verify it passes**

Run: `pytest sim/test/test_pllu.py::test_l2_load_v_wakeup -v`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add sim/pllu.py sim/test/test_pllu.py
git commit -m "fix(sim): L2_LOAD_V/STORE_V stall 增加唤醒处理"
```

### Task 3: Fix-9 — LOOP_START 溢出设 errorReg [P1]

**Files:**
- Modify: `rtl/src/main/scala/pllu/Sequencer.scala:421`

- [ ] **Step 1: Modify RTL — add errorReg := True on loop overflow**

`Sequencer.scala` ~line 421, 在 `when(loopStack.io.overflow)` 块中增加 `errorReg := True`:
```scala
      when(loopStack.io.overflow) {
        haltedReg := True
        errorReg  := True  // 新增: 区分正常HALT与错误HALT
      }
```

- [ ] **Step 2: Regenerate Verilog**

Run: `cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"`

- [ ] **Step 3: Commit**

```bash
git add rtl/src/main/scala/pllu/Sequencer.scala rtl/gen/Sequencer.v
git commit -m "fix(rtl): LOOP_START 溢出同时设置 errorReg"
```

### Task 4: Fix-11 — ReduceUnit 统一使用 Fp16Ops.fp16_gt [P1]

**Files:**
- Modify: `rtl/src/main/scala/pllu/ReduceUnit.scala:37-50,87-102`

- [ ] **Step 1: Delete local fp16_gt and replace with Fp16Ops.fp16_gt**

`ReduceUnit.scala` — 删除 lines 37-50 的局部 `def fp16_gt` 函数定义。然后将文件中所有 `fp16_gt(` 调用替换为 `Fp16Ops.fp16_gt(`。共 7 处调用:
- MAX tree level 0 (line ~90): 4 次调用 (循环 i=0..3)
- MAX tree level 1 (line ~100): 2 次调用 (循环 i=0..1)
- MAX tree level 2 (line ~107): 1 次调用

实际操作: 全文搜索 `fp16_gt(` 并替换为 `Fp16Ops.fp16_gt(`，然后删除函数定义块。

- [ ] **Step 2: Regenerate Verilog**

Run: `cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"`

- [ ] **Step 3: Commit**

```bash
git add rtl/src/main/scala/pllu/ReduceUnit.scala rtl/gen/ReduceUnit.v
git commit -m "fix(rtl): ReduceUnit 统一使用 Fp16Ops.fp16_gt — 修复 +0/-0 比较"
```

### Task 5: Fix-12 — FP16 denorm flush-to-zero [P1]

**Files:**
- Modify: `rtl/src/main/scala/pllu/Fp16Ops.scala`

- [ ] **Step 1: Add fp16_flush_denorm helper and apply to fp16_mul and fp16_add**

`Fp16Ops.scala` — 在 object Fp16Ops 内添加 helper:
```scala
  /** flush denormalized FP16 to signed zero (preserve sign bit) */
  def fp16_flush_denorm(x: Bits): Bits = {
    val isDenorm = x(14 downto 10) === 0 && x(9 downto 0) =/= 0
    Mux(isDenorm, x(15) ## B(0, 15 bits), x)
  }
```

在 `fp16_mul` 函数开头 (line ~51), 将 `a`/`b` flush:
```scala
  def fp16_mul(a: Bits, b: Bits): Bits = {
    val af = fp16_flush_denorm(a)
    val bf = fp16_flush_denorm(b)
    // ... 后续所有对 a/b 的引用改为 af/bf
```

在 `fp16_add` 函数开头 (line ~144), 同理:
```scala
  def fp16_add(a: Bits, b: Bits): Bits = {
    val af = fp16_flush_denorm(a)
    val bf = fp16_flush_denorm(b)
    // ... 后续所有对 a/b 的引用改为 af/bf
```

- [ ] **Step 2: Regenerate Verilog**

Run: `cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"`

- [ ] **Step 3: Commit**

```bash
git add rtl/src/main/scala/pllu/Fp16Ops.scala rtl/gen/*.v
git commit -m "fix(rtl): FP16 denorm flush-to-zero — 保留符号位"
```

### Task 6: Fix-13 — PriorityQueue 使用 Fp16Ops.fp16_gt [P1]

**Files:**
- Modify: `rtl/src/main/scala/pllu/PriorityQueue.scala:74`

- [ ] **Step 1: Replace unsigned comparison with Fp16Ops.fp16_gt**

`PriorityQueue.scala:74`:
```scala
      // 旧: shouldShift(i) := (i < count) && (entryValues(i).asUInt > newVal.asUInt)
      shouldShift(i) := (i < count) && Fp16Ops.fp16_gt(entryValues(i), newVal)
```

确认文件顶部有 `import pllu.Fp16Ops` (如果 PriorityQueue 在 pllu 包内则不需要)。

- [ ] **Step 2: Regenerate Verilog**

Run: `cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"`

- [ ] **Step 3: Commit**

```bash
git add rtl/src/main/scala/pllu/PriorityQueue.scala rtl/gen/PriorityQueue.v
git commit -m "fix(rtl): PriorityQueue 使用 Fp16Ops.fp16_gt — 修复负数 FP16 比较"
```

### Task 7: Fix-14 — UART FIFO push/pop 竞争 [P1]

**Files:**
- Modify: `rtl/src/main/scala/pllu/soc/UartCtrl.scala`

- [ ] **Step 1: Merge TX FIFO count logic**

`UartCtrl.scala` — 提取 TX pop 信号为独立变量:
```scala
  // 在 TX 状态机中标记 pop, 但不直接修改 txCount
  val txPop = Bool()
  txPop := False
```

在 TX 状态机 state=0 中 (line ~91-98), 将 `txCount := txCount - 1` 改为 `txPop := True`:
```scala
  when(txState === 0) {
    when(!txEmpty && baudTick) {
      txShift    := txMem.readAsync(txRPtr)
      txRPtr     := txRPtr + 1
      txPop      := True   // 替代直接 txCount -= 1
      txState    := 1
      txBitCount := 0
    }
  }
```

合并 txCount 逻辑 (替代原 lines 62-65 和 state machine 中的分散修改):
```scala
  when(txFifoPush && !txFull && txPop) {
    // push和pop同时: count不变
  }.elsewhen(txFifoPush && !txFull) {
    txCount := txCount + 1
  }.elsewhen(txPop) {
    txCount := txCount - 1
  }
```

- [ ] **Step 2: Apply same pattern to RX FIFO**

提取 `rxPop` 信号，合并 rxCount 逻辑。

- [ ] **Step 3: Regenerate Verilog**

Run: `cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"`

- [ ] **Step 4: Commit**

```bash
git add rtl/src/main/scala/pllu/soc/UartCtrl.scala rtl/gen/UartCtrl.v
git commit -m "fix(rtl): UART FIFO push/pop 竞争 — 合并计数逻辑"
```

### Task 8: Phase A 回归测试

- [ ] **Step 1: Run full Python sim tests**

Run: `cd /root/gaojian/working/pllu-chip && pytest sim/test/ -v`
Expected: 301 tests PASS

- [ ] **Step 2: Commit any test fixes if needed**

---

## Chunk 2: Phase B — Medium-Risk Fixes

### Task 9: Fix-7 — L1 debug/RMW 时隙冲突 [P1]

**Files:**
- Modify: `rtl/src/main/scala/pllu/L1Sram.scala:130`

- [ ] **Step 1: Suppress dbgGrant when seqRmwPending**

`L1Sram.scala:130` — 增加 `!seqRmwPending` 条件:
```scala
  // 旧: dbgGrantReg := dbgSlot && io.dbgRdReq
  dbgGrantReg := dbgSlot && io.dbgRdReq && !seqRmwPending
```

- [ ] **Step 2: Regenerate Verilog and commit**

```bash
cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"
git add rtl/src/main/scala/pllu/L1Sram.scala rtl/gen/L1Sram.v
git commit -m "fix(rtl): L1 debug grant 在 RMW pending 时抑制 — 防止脏数据"
```

### Task 10: Fix-10 — L2_STORE_V 等待 L1 grant 再锁存 [P1]

**Files:**
- Modify: `rtl/src/main/scala/pllu/Sequencer.scala:367-371`

- [ ] **Step 1: Add seqGrant to L1Interface in SeqInterfaces.scala**

`rtl/src/main/scala/pllu/SeqInterfaces.scala` — 在 `L1Interface` bundle 中添加 `seqGrant` 输入信号:
```scala
  val seqGrant = in Bool()  // L1 时隙调度器的 sequencer grant 反馈
```

- [ ] **Step 2: Wire seqGrant in PlluUnit.scala**

`rtl/src/main/scala/pllu/PlluUnit.scala` — 在 L1 连线区域添加:
```scala
  seq.io.l1.seqGrant := l1Sram.io.seqGrant
```

- [ ] **Step 3: Add seqGrant check to data latch in Sequencer**

`Sequencer.scala` ~line 369, 增加 `io.l1.seqGrant` 条件:
```scala
        // 旧: when(l2WrReg && !l2WrDataLatched) {
        when(l2WrReg && !l2WrDataLatched && io.l1.seqGrant) {
          l2WrDataReg     := io.l1.vecRd128
          l2WrDataLatched := True
        }
```

- [ ] **Step 4: Regenerate Verilog and commit**

```bash
cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"
git add rtl/src/main/scala/pllu/SeqInterfaces.scala rtl/src/main/scala/pllu/PlluUnit.scala \
  rtl/src/main/scala/pllu/Sequencer.scala rtl/gen/*.v
git commit -m "fix(rtl): L2_STORE_V 等待 L1 seqGrant 后再锁存数据"
```

### Task 11: Fix-15 — InterruptCtrl 参数化 + UART IRQ 连接 [P1]

**Files:**
- Modify: `rtl/src/main/scala/pllu/soc/InterruptCtrl.scala`
- Modify: `rtl/src/main/scala/pllu/soc/PlluSocCore.scala:397-409,548`

- [ ] **Step 1: Verify InterruptCtrl is already parameterized**

`InterruptCtrl.scala` line 19 已有 `case class InterruptCtrl(numSources: Int = 8)`。确认所有内部 `Bits` 使用 `numSources bits`（已是）。无需修改 InterruptCtrl 本身。

- [ ] **Step 2: Update PlluSocCore — instantiate with 9 sources**

`PlluSocCore.scala` — 找到 InterruptCtrl 实例化，改为 `InterruptCtrl(numSources = 9)`。

更新中断源连接 (~line 397-409):
```scala
  interruptCtrl.io.sources := Cat(
    uartCtrl.io.irq,           // bit 8: UART RX (新增)
    plluAnyError,              // bit 7: PLLU异常
    timerCtrl.io.irq,          // bit 6: Timer
    watchdog.io.timeout,       // bit 5: Watchdog超时
    tempAlert.io.alert,        // bit 4: 温度告警
    sdController.io.irq,       // bit 3: SD
    io.gbe_irq_tx,             // bit 2: GbE_tx
    io.gbe_irq_rx,             // bit 1: GbE_rx
    dmaController.io.done      // bit 0: DMA完成
  )
```

- [ ] **Step 3: Regenerate Verilog and commit**

```bash
cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"
git add rtl/src/main/scala/pllu/soc/PlluSocCore.scala rtl/gen/*.v
git commit -m "fix(rtl): UART IRQ 接入 InterruptCtrl bit8 — 扩展到 9 源"
```

### Task 12: Phase B 回归测试

- [ ] **Step 1: Run full Python sim tests**

Run: `pytest sim/test/ -v`
Expected: 301 tests PASS

---

## Chunk 3: Phase C — High-Risk DMA Subsystem Fixes

### Task 13: Fix-1 + Fix-4 — DMA 描述符 off-by-one + 读数据时序 [P0+P1]

**Files:**
- Modify: `rtl/src/main/scala/pllu/DmaController.scala`

- [ ] **Step 1: Fix rdPtr increment timing (Fix-1)**

将 `rdPtr` 递增从 `DISPATCH_READ` 移到 `DISPATCH_SETUP`:

`DmaController.scala` DISPATCH_READ (~line 188-197):
```scala
    is(DmaState.DISPATCH_READ) {
      // readSync 地址已在上周期送出, 等待数据
      // 不再在此递增 rdPtr (moved to DISPATCH_SETUP)
      state := DmaState.DISPATCH_SETUP
    }
```

`DmaController.scala` DISPATCH_SETUP (~line 199-201), 在 `curDesc := readData` 之后增加 rdPtr 递增:
```scala
    is(DmaState.DISPATCH_SETUP) {
      curDesc := readData
      // 数据已捕获, 现在安全递增 rdPtr
      rdPtr := (rdPtr === dmaQueueDepth - 1) ? U(0) | (rdPtr + 1)
      count := count - 1
      // ... 其余地址计算不变 ...
```

- [ ] **Step 2: Merge enqueue/dequeue count logic (Fix-1)**

删除 DISPATCH_SETUP 中的 `count := count - 1`（已在 Step 1 中移入此处，现在要统一管理）。

删除原 line ~383-386 的旧计数逻辑。替换为统一的原子计数块（放在 FSM 外部，文件末尾附近）:
```scala
  // 统一计数逻辑: 单一写入点, 避免 last-writer-wins 冲突
  val dequeueNow = (state === DmaState.DISPATCH_SETUP)  // dequeue 发生在 DISPATCH_SETUP
  when(enqueue && dequeueNow) {
    // 同时入队出队: count 不变
  }.elsewhen(enqueue) {
    count := count + 1
  }.elsewhen(dequeueNow) {
    count := count - 1
  }
```

**关键**: `count` 只在这一个位置被写入。DISPATCH_SETUP 中不再直接写 `count`，只设置 `rdPtr` 和 `curDesc`。

- [ ] **Step 3: Add WAIT_DATA state for read timing (Fix-4)**

在 DmaState 枚举中增加 `WAIT_DATA`。

在 TRANSFER 状态的 4 个方向的读路径中，将 grant 时的数据捕获改为状态转移:

Direction 0 (DRAM→L1) 读路径 (~line 265):
```scala
              when(io.dramGrant) {
                // 旧: readDataBuf := io.dramRdData; readPhase := False
                state := DmaState.WAIT_DATA  // 等一周期再捕获
              }
```

新增 WAIT_DATA 状态:
```scala
    is(DmaState.WAIT_DATA) {
      // readSync 数据现在可用
      readDataBuf := Mux(curDesc.direction(1),  // bit1区分DRAM vs L2
        io.l2RdData,
        io.dramRdData
      )
      readPhase := False
      state := DmaState.TRANSFER
    }
```

对 Direction 2 (L2→L1) 读路径同理。Direction 1 和 3 的 L1 读使用 l1Grant 且 L1 可能是组合读，需单独验证。

- [ ] **Step 4: Regenerate Verilog**

Run: `cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"`

- [ ] **Step 5: Run DMA cocotb tests**

Run: cocotb DMA controller tests
Expected: ALL PASS

- [ ] **Step 6: Commit**

```bash
git add rtl/src/main/scala/pllu/DmaController.scala rtl/gen/DmaController*.v
git commit -m "fix(rtl): DMA 描述符 off-by-one + 读数据 WAIT_DATA 时序修正"
```

### Task 14: Fix-8 + Fix-3 — Sequencer 信号锁存 + WAIT_DMA 功能链 [P1]

**Files:**
- Modify: `rtl/src/main/scala/pllu/Sequencer.scala:602-630`
- Modify: `rtl/src/main/scala/pllu/DmaController.scala:375-379`
- Modify: `rtl/src/main/scala/pllu/soc/PlluSocCore.scala:480`
- Modify: `rtl/src/main/scala/pllu/soc/DmaRequestArbiter.scala`

- [ ] **Step 1: Fix-8 — Add latched registers for sync signals**

`Sequencer.scala` — 声明锁存寄存器 (在寄存器声明区域):
```scala
  val waitDmaLatched  = Reg(Bool()) init False
  val waitDoneLatched = Reg(Bool()) init False
  val waitMsgLatched  = Reg(Bool()) init False
  val barrierLatched  = Reg(Bool()) init False
```

在 stall 退出时清除 (在 stallWait 清零的各处):
```scala
  // 统一清除: 任何 stallWait 归零时清除所有锁存
  when(stallWait === 0) {
    waitDmaLatched  := False
    waitDoneLatched := False
    waitMsgLatched  := False
    barrierLatched  := False
  }
```

将执行逻辑改为设置锁存 (~line 602-630):
```scala
    when(d.isDmaWait) {
      waitDmaLatched := True   // 替代直接驱动 io.dma.waitDma
      stallWait := 1
    }
    when(d.isWaitDone) {
      waitDoneLatched := True  // 替代直接驱动 io.sync.waitDone
      io.sync.waitDoneMask := d.imm(3 downto 0).asBits
      stallWait     := 2
      stallWaitMask := d.imm(3 downto 0).asBits
    }
    when(d.isWaitMsg) {
      waitMsgLatched := True
      io.sync.waitMsgType := d.imm(2 downto 0)
      stallWait := 3
    }
    when(d.isBarrier) {
      barrierLatched := True
      io.sync.barrierImm := d.imm
      stallWait := 4
    }
```

驱动 IO 从锁存寄存器:
```scala
  io.dma.waitDma    := waitDmaLatched
  io.sync.waitDone  := waitDoneLatched
  io.sync.waitMsg   := waitMsgLatched
  io.sync.barrier   := barrierLatched
```

- [ ] **Step 2: Fix-3 part 1 — DMA DONE state produces done pulse**

`DmaController.scala` DONE state (~line 375-379):
```scala
    is(DmaState.DONE) {
      io.done := True    // 新增: 当前传输完成脉冲
      state := DmaState.IDLE
    }
```

- [ ] **Step 3: Fix-3 part 2 — Add plluWaitDma to PlluUnit IO**

`rtl/src/main/scala/pllu/PlluUnit.scala` — 在 IO bundle 中添加:
```scala
  val dmaWaitDma = out Bool()  // Sequencer 的 DMA_WAIT 信号输出
```

在连线区域添加:
```scala
  io.dmaWaitDma := seq.io.dma.waitDma
```

- [ ] **Step 4: Fix-3 part 3 — Add plluWaitDma to PlluCluster IO**

`rtl/src/main/scala/pllu/PlluCluster.scala` — 在 IO bundle 中添加:
```scala
  val plluWaitDma = out Vec(Bool(), cfg.numPllus)
```

在 PLLU 实例化循环中添加连线:
```scala
  io.plluWaitDma(i) := plluUnits(i).io.dmaWaitDma
```

- [ ] **Step 5: Fix-3 part 4 — PlluSocCore waitDma routing**

`PlluSocCore.scala` — 替换 line 480:
```scala
  // 旧: dmaController.io.waitDma := False
  // 新: 任一PLLU的waitDma为高时驱动DMA controller
  dmaController.io.waitDma := plluCluster.io.plluWaitDma.reduce(_ || _)
```

- [ ] **Step 6: Regenerate Verilog**

Run: `cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"`

- [ ] **Step 7: Commit**

```bash
git add rtl/src/main/scala/pllu/Sequencer.scala rtl/src/main/scala/pllu/DmaController.scala \
  rtl/src/main/scala/pllu/PlluUnit.scala rtl/src/main/scala/pllu/PlluCluster.scala \
  rtl/src/main/scala/pllu/soc/PlluSocCore.scala rtl/gen/*.v
git commit -m "fix(rtl): Sequencer 同步信号锁存 + WAIT_DMA 完整功能链"
```

### Task 15: Phase C 回归测试

- [ ] **Step 1: Run full Python sim tests**

Run: `pytest sim/test/ -v`
Expected: 301 tests PASS

---

## Chunk 4: Phase D — High-Risk Bus Fabric Fixes

### Task 16: Fix-2 — AXI-Lite 仲裁器和 Crossbar 握手修复 [P0]

**Files:**
- Modify: `rtl/src/main/scala/pllu/soc/AxiLite4SimpleArbiter.scala:111-163`
- Modify: `rtl/src/main/scala/pllu/soc/AxiLiteCrossbar.scala:84-94,140-146`

- [ ] **Step 1: Fix Arbiter — input ready gated by output ready**

`AxiLite4SimpleArbiter.scala` IDLE state — 每个分支中的 `io.xxx.ar.ready := True` 改为只在 `io.out.ar.ready` 时才接受:

forceFair IBus 读分支:
```scala
        // 旧: io.ibus.ar.ready  := True
        // 新: 只在下游接受时才接受输入
        io.ibus.ar.ready  := io.out.ar.ready
```

DBus 写分支:
```scala
        // 旧: io.dbus.aw.ready := True
        io.dbus.aw.ready := io.out.aw.ready
```

DBus 读分支:
```scala
        // 旧: io.dbus.ar.ready := True
        io.dbus.ar.ready := io.out.ar.ready
```

IBus 读分支 (DBus空闲时):
```scala
        // 旧: io.ibus.ar.ready := True
        io.ibus.ar.ready := io.out.ar.ready
```

同时在各分支中移除 `when(io.out.ar.ready)` 内层检查（因为 ready 已经门控了），状态转移改为 `when(io.ibus.ar.valid)` (handshake = valid && ready 都为 True):
```scala
        io.ibus.ar.ready := io.out.ar.ready
        when(io.ibus.ar.valid && io.out.ar.ready) {
          io.out.ar.valid         := True
          io.out.ar.payload.addr  := io.ibus.ar.payload.addr
          io.out.ar.payload.prot  := io.ibus.ar.payload.prot
          state    := State.IBUS_RD
          fairCnt  := 0
        }
```

- [ ] **Step 2: Fix Crossbar — hold slave valid until accepted**

`AxiLiteCrossbar.scala` 写通道 — 增加锁存:
```scala
    // 写请求锁存: 当 slave 未 ready 时保持 valid
    val wPendingSlave = Reg(Bool()) init False
    val wPendingSel   = Reg(UInt(selBits bits))
    val wPendingAddr  = Reg(UInt(addrWidth bits))
    val wPendingData  = Reg(Bits(32 bits))
    val wPendingStrb  = Reg(Bits(4 bits))

    when(doWrite && !wPendingSlave) {
      wPendingSlave := True
      wPendingSel   := wSel
      wPendingAddr  := wEffAddr
      wPendingData  := wEffData
      wPendingStrb  := wEffStrb
    }

    // slave valid: 从锁存驱动, 直到 slave 接受
    for ((sl, idx) <- slaveList.zipWithIndex) {
      val isTarget = wPendingSlave && (wPendingSel === U(idx, selBits bits))
      sl.aw.valid        := isTarget
      sl.aw.payload.addr := wPendingAddr
      sl.w.valid         := isTarget
      sl.w.payload.data  := wPendingData
      sl.w.payload.strb  := wPendingStrb
      when(isTarget && sl.aw.ready && sl.w.ready) {
        wPendingSlave := False  // 握手完成
      }
    }
```

对 AR 通道同理增加锁存。

- [ ] **Step 3: Regenerate Verilog**

Run: `cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"`

- [ ] **Step 4: Commit**

```bash
git add rtl/src/main/scala/pllu/soc/AxiLite4SimpleArbiter.scala \
  rtl/src/main/scala/pllu/soc/AxiLiteCrossbar.scala rtl/gen/*.v
git commit -m "fix(rtl): AXI-Lite 仲裁器地址丢失 + Crossbar 握手持续 — 防止 RISC-V 挂死"
```

### Task 17: Fix-5 — L2 AXI 适配器 grant 检查 [P1]

**Files:**
- Modify: `rtl/src/main/scala/pllu/soc/PlluSocCore.scala:104-194`

- [ ] **Step 1: Fix read FSM — wait for rvGrant**

`PlluSocCore.scala` L2 AXI adapter 读路径 (~line 171-181):
```scala
    // 读: 请求后等 rvGrant, grant后再等一拍 readSync
    val rReqPending = Reg(Bool()) init(False)

    when(rIdle && axi.ar.valid) {
      rAddr  := axi.ar.payload.addr(22 downto 0)
      rIdle  := False
      rReqPending := True
    }

    // 等待 grant
    when(rReqPending && l2Sram.io.rvGrant) {
      rReqPending := False
      rWaitCy     := True   // grant后等一拍 readSync 数据
    }

    when(rWaitCy) {
      rWaitCy    := False
      rDataReg   := l2Sram.io.rvRdData(31 downto 0)
      rDataValid := True
    }

    // rvReq 在请求期间持续驱动
    l2Sram.io.rvReq := rReqPending || doWrite
```

- [ ] **Step 2: Fix write FSM — wait for rvGrant**

写路径类似，`doWrite` 时设 `wrReqPending`, 等 `rvGrant` 后才发 B 响应。

- [ ] **Step 3: Regenerate Verilog and commit**

```bash
cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"
git add rtl/src/main/scala/pllu/soc/PlluSocCore.scala rtl/gen/*.v
git commit -m "fix(rtl): L2 AXI 适配器增加 rvGrant 检查 — 防止竞争下数据错误"
```

### Task 18: Fix-6 — PlluL2Bridge 读 grant 延迟一拍 [P1]

**Files:**
- Modify: `rtl/src/main/scala/pllu/soc/PlluL2Bridge.scala`

- [ ] **Step 1: Add delayed read grant with latched winId**

`PlluL2Bridge.scala` — 替换 grant 路由逻辑 (lines 46-52):
```scala
  // 读grant延迟一拍等readSync数据, 写grant立即
  val readGrantPending = Reg(Bool()) init False
  val readWinIdReg = Reg(UInt(arbBits bits))

  when(io.l2Grant && !io.plluWr(arb.io.selId)) {
    // 读请求获得grant: 延迟一拍
    readGrantPending := True
    readWinIdReg := arb.io.winId
  }
  when(readGrantPending) {
    readGrantPending := False
  }

  // arbiter done: 写立即, 读延迟
  val isWriteGrant = io.l2Grant && io.plluWr(arb.io.selId)
  arb.io.done := isWriteGrant || readGrantPending

  // grant路由
  for (i <- 0 until numPllus) {
    io.plluGrant(i) := (readGrantPending && readWinIdReg === U(i, arbBits bits)) ||
                        (isWriteGrant && arb.io.winId === U(i, arbBits bits))
  }
```

- [ ] **Step 2: Regenerate Verilog and commit**

```bash
cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"
git add rtl/src/main/scala/pllu/soc/PlluL2Bridge.scala rtl/gen/PlluL2Bridge.v
git commit -m "fix(rtl): PlluL2Bridge 读 grant 延迟一拍等 readSync 数据"
```

### Task 19: Phase D 回归测试

- [ ] **Step 1: Run full sim tests**

Run: `pytest sim/test/ -v`
Expected: 301 tests PASS

- [ ] **Step 2: Regenerate all Verilog and verify compilation**

Run: `cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"`
Expected: 成功生成所有 .v 文件

---

## Chunk 5: Phase E — Documentation

### Task 20: Fix-18 + Fix-19 — 硬件规格文档更新

**Files:**
- Modify: `docs/hardware_spec.md`

- [ ] **Step 1: Update VEC_OP lane_mask encoding (D1)**

`hardware_spec.md:114`:
```
# 旧: imm[3:0]=操作码(见§3.3), imm[7:4]=lane掩码
# 新:
imm[3:0]=操作码(见§3.3), imm[11:4]=lane掩码(8-bit, 向后兼容)
```

- [ ] **Step 2: Update DMA_REQ parameter convention (D4)**

`hardware_spec.md:136-141`:
```
# 更新 DMA_REQ 描述:
DMA_REQ   src1,src2,imm  DMA请求:
                          读端地址 = DMA_BASE[imm[11:10]] + R[src1] × 16 (DRAM方向)
                                   或 R[src1] × 16 (L2方向)
                          写端地址 = R[src2] × 16 (L1方向)
                                   或 DMA_BASE[imm[11:10]] + R[src2] × 16 (DRAM方向)
                          约定: src1=读端偏移, src2=写端偏移
```

- [ ] **Step 3: Update LUT inv_range (Fix-19)**

`hardware_spec.md:130`:
```
# 旧: inv_range = 1/(range_max - range_min), 由硬件在SET_LUT时预计算
# 新:
inv_range = 1/(range_max - range_min), 由软件预计算后随表数据一起加载
```

- [ ] **Step 4: Update instruction count comments**

搜索 "40条" 替换为 "42条" (如有)。

- [ ] **Step 5: Update interrupt mapping table**

`hardware_spec.md:555-556`:
```
# 旧: 中断源: 0=DMA完成, 1=GbE接收, 2=GbE发送, 3=SD完成,
#            4=温度告警, 5=Watchdog超时, 6=定时器(1ms tick), 7=PLLU异常
# 新:
中断源: 0=DMA完成, 1=GbE接收, 2=GbE发送, 3=SD完成,
       4=温度告警, 5=Watchdog超时, 6=定时器(1ms tick), 7=PLLU异常, 8=UART接收
```

INT_PENDING/INT_ENABLE/INT_CLEAR 宽度从 8 改为 9。

- [ ] **Step 6: Commit**

```bash
git add docs/hardware_spec.md
git commit -m "docs: 硬件规格更新 — VEC_OP 8-bit mask, DMA 参数约定, 中断映射, LUT inv_range"
```

### Task 21: 更新 PROGRESS.md

- [ ] **Step 1: Update PROGRESS.md**

更新当前状态、已完成列表、排除项。

- [ ] **Step 2: Final commit**

```bash
git add PROGRESS.md
git commit -m "docs: PROGRESS.md 更新 — 审查修复 19 项完成"
```
