# 剩余问题修复 实施计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 修复剩余6项问题：syncReset CDC + 去掉SD控制器 + PQ k编码 + 2D DMA溢出 + DMA去重 + MAC双缓冲

**Architecture:** 按风险递增排序。syncReset和去SD是独立改动；PQ/DMA/MAC各自独立。去SD是最大改动（删除+多文件修改），但以删除为主风险低。

**Tech Stack:** Scala/SpinalHDL (RTL), Python 3.10+ (sim), C (firmware)

**Spec:** `docs/superpowers/specs/2026-03-22-remaining-fixes-design.md`

**验证:** `pytest sim/test/ -q` + `cd rtl && sbt "runMain pllu.GenerateVerilog"`

---

## Chunk 1: syncReset + 去SD + PQ验证

### Task 1: syncReset使用 (P1)

**Files:**
- Modify: `rtl/src/main/scala/pllu/platform/PlluFpgaTop.scala:68-76`
- Modify: `rtl/src/main/scala/pllu/platform/PlluAsicTop.scala:52-60`

- [ ] **Step 1: PlluFpgaTop — coreClockDomain用syncReset_1**

行68-76, 将:
```scala
val coreClockDomain = ClockDomain(
  clock = clkCore,
  reset = resetRaw,
  config = ClockDomainConfig(
    clockEdge = RISING,
    resetKind = ASYNC,
    resetActiveLevel = HIGH
  )
)
```
改为:
```scala
val coreClockDomain = ClockDomain(
  clock = clkCore,
  reset = syncReset_1,
  config = ClockDomainConfig(
    clockEdge = RISING,
    resetKind = SYNC,
    resetActiveLevel = HIGH
  )
)
```

- [ ] **Step 2: PlluAsicTop — coreClockDomain用syncReset_1 + rst_io_n同步**

行52-60, 将:
```scala
val coreClockDomain = ClockDomain(
  clock = io.clk_core,
  reset = !io.rst_n,
  config = ClockDomainConfig(
    clockEdge = RISING,
    resetKind = ASYNC,
    resetActiveLevel = HIGH
  )
)
```
改为:
```scala
val coreClockDomain = ClockDomain(
  clock = io.clk_core,
  reset = syncReset_1,
  config = ClockDomainConfig(
    clockEdge = RISING,
    resetKind = SYNC,
    resetActiveLevel = HIGH
  )
)
```

同时找到 `socCore.io.rst_io_n := io.rst_n`（约行68），改为:
```scala
socCore.io.rst_io_n := !syncReset_1
```

- [ ] **Step 3: Verilog编译验证**

Run: `cd rtl && sbt "runMain pllu.GenerateVerilog" 2>&1 | tail -5`

- [ ] **Step 4: Commit**

```bash
git add rtl/src/main/scala/pllu/platform/PlluFpgaTop.scala rtl/src/main/scala/pllu/platform/PlluAsicTop.scala
git commit -m "fix(rtl): syncReset接入coreClockDomain — 消除复位释放亚稳态"
```

---

### Task 2: 去掉SD控制器 — RTL部分

**Files:**
- Delete: `rtl/src/main/scala/pllu/soc/SdController.scala`
- Modify: `rtl/src/main/scala/pllu/soc/PlluSocCore.scala`
- Modify: `rtl/src/main/scala/pllu/soc/MmioDecoder.scala`
- Modify: `rtl/src/main/scala/pllu/soc/PhysicalPorts.scala`
- Modify: `rtl/src/main/scala/pllu/platform/PlluSimTop.scala`
- Modify: `rtl/src/main/scala/pllu/platform/PlluFpgaTop.scala`
- Modify: `rtl/src/main/scala/pllu/platform/PlluAsicTop.scala`
- Modify: `rtl/src/main/scala/pllu/GenerateVerilog.scala`
- Modify: `rtl/src/main/scala/pllu/Config.scala`

- [ ] **Step 1: 删除SdController.scala**

```bash
git rm rtl/src/main/scala/pllu/soc/SdController.scala
```

- [ ] **Step 2: PlluSocCore — 删SD实例+中断重映射**

1. 删除 `val sdController = SdController()` (约行84)
2. 删除SD物理端口连接 (约行624-631, `io.sd.clk := sdController...`)
3. 删除SD AXI连接 (约行395, `connectAxiWithAddrResize(...sdController...)`)
4. 删除 `io` bundle中的 `val sd = master(SdPort())`
5. 中断Cat从9源改为8源，删除sdController.io.irq行:

```scala
interruptCtrl.io.sources := Cat(
  uartCtrl.io.irq,           // bit 7: UART RX
  plluAnyError,              // bit 6: PLLU异常
  timerCtrl.io.irq,          // bit 5: Timer
  watchdog.io.timeout,       // bit 4: Watchdog超时
  tempAlert.io.alert,        // bit 3: 温度告警
  io.gbe_irq_tx,             // bit 2: GbE_tx
  io.gbe_irq_rx,             // bit 1: GbE_rx
  dmaController.io.done      // bit 0: DMA完成
)
```

6. MmioDecoder从slv(4)=SD改为: 删除SD的AXI连接。如果slv索引后移，需调整其他slave的连接序号(spi从slv(5)→slv(4), uart从slv(6)→slv(5), 等等)。**注意**: 这是最需要小心的部分——slave编号变化需要全部对齐。

- [ ] **Step 3: MmioDecoder — 删SD页面路由**

约行59, 删除:
```scala
is(U(0x7)) { sel := 4 }  // sd
```

后续slave编号减1:
```scala
is(U(0x8)) { sel := 4 }  // spi (原5)
is(U(0x9)) { sel := 5 }  // uart (原6)
is(U(0xA)) { sel := 6 }  // gpio (原7)
is(U(0xB)) { sel := 7 }  // intCtrl (原8)
is(U(0xC)) { sel := 8 }  // timer (原9)
```

numSlaves从10改为9。

- [ ] **Step 4: PhysicalPorts — 删SdPort**

删除整个 `case class SdPort()` 定义（约行26-40）。

- [ ] **Step 5: 三个平台文件 — 删SD stub**

**PlluSimTop.scala**: 删除SD stub (约行96-98):
```scala
// 删除以下3行:
socCore.io.sd.cmdIn   := False
socCore.io.sd.datIn   := B"4'0"
socCore.io.sd.cardDet := False
```

**PlluFpgaTop.scala**: 删除SD stub (约行157-159), 同样3行。

**PlluAsicTop.scala**: 删除SD stub (约行132-134), 同样3行。

- [ ] **Step 6: Config.scala — numIntSources改为8**

行23, 将:
```scala
numIntSources: Int = 9,
```
改为:
```scala
numIntSources: Int = 8,         // 中断源: DMA/GbE_rx/GbE_tx/TempAlert/Watchdog/Timer/PLLU_error/UART
```

- [ ] **Step 7: GenerateVerilog — 删SD生成+InterruptCtrl改回8**

删除约行53: `outCfg.generate(SdController())`

约行42, 将:
```scala
outCfg.generate(InterruptCtrl(numSources = 9))
```
改为:
```scala
outCfg.generate(InterruptCtrl(numSources = 8))
```

- [ ] **Step 8: Verilog编译验证**

Run: `cd rtl && sbt "runMain pllu.GenerateVerilog" 2>&1 | tail -10`
Expected: 成功（可能有关于删除文件的警告，不影响）

- [ ] **Step 9: 验证无SD残留**

Run: `grep -r "SdController\|SdPort\|sdController\|sd_controller" rtl/src/main/scala/ --include="*.scala"`
Expected: 无输出

- [ ] **Step 10: Commit**

```bash
git add -A rtl/src/main/scala/
git commit -m "refactor(rtl): 去掉SD控制器 — 权重改GbE下载，简化系统"
```

---

### Task 3: 去掉SD — 测试+固件+文档

**Files:**
- Delete: `test/cocotb_tests/test_sd_controller.py`
- Modify: `firmware/include/mmio.h`
- Modify: `docs/hardware_spec.md`

- [ ] **Step 1: 删除cocotb测试**

```bash
git rm test/cocotb_tests/test_sd_controller.py
```

- [ ] **Step 2: firmware/include/mmio.h — 删SD定义**

删除所有SD相关的宏定义。更新中断源注释:
```c
/* Interrupt sources:
 * bit0=DMA, bit1=GbE_rx, bit2=GbE_tx, bit3=TempAlert,
 * bit4=Watchdog, bit5=Timer, bit6=PLLU_error, bit7=UART */
```

- [ ] **Step 3: hardware_spec.md — 更新中断映射+启动流程+删SD**

1. 搜索中断源列表，更新为8源（删SD，后续编号前移）
2. 搜索SD控制器寄存器表，删除或标记"已移除"
3. 搜索启动流程，将"SD卡模型加载"改为"Host通过GbE下载权重到DRAM"
4. 搜索面积，微调删除SD控制器后的面积（减少约0.1-0.2mm²）

- [ ] **Step 4: Commit**

```bash
git rm test/cocotb_tests/test_sd_controller.py
git add firmware/include/mmio.h docs/hardware_spec.md
git commit -m "refactor: 去SD — 删测试+更新固件头+更新spec"
```

---

### Task 4: PQ k编码验证+修复

**Files:**
- Modify: `sim/priority_queue.py` (如需)
- Modify: `sim/pllu.py` (如需)
- Modify: `docs/hardware_spec.md`

- [ ] **Step 1: 验证RTL和sim的k语义**

RTL: `kReg := io.k.resize(4) + 1` → 外部传0→k=1, 传7→k=8

sim/priority_queue.py: `__init__(k=8)`, `reset(k)` → k直接使用

sim/pllu.py: 搜索PQ_RESET回调，查看传给priority_queue的k值是什么。Sequencer传的imm[2:0]经过什么处理？

需要读取 `sim/sequencer.py` 搜索 PQ_RESET 处理:
- 如果sim传 `k = imm & 0x7`（即0-7），则sim的k=0-7，但PQ.__init__直接用k→队列容量0-7
- RTL传 `io.k = imm[2:0]`（0-7），kReg = io.k+1 → 队列容量1-8

**如果确认不一致**: sim的PQ_RESET回调需要改为 `self.pq.reset(k=(imm & 0x7) + 1)` 或在PriorityQueue.reset中+1。

- [ ] **Step 2: 修复sim（如需）**

如果不一致，在 `sim/pllu.py` 的 PQ_RESET 回调中添加 +1:
```python
def _on_pq_reset(self, imm):
    k = (imm & 0x7) + 1  # 编码0-7 → k=1-8，与RTL一致
    self.pq.reset(k)
```

- [ ] **Step 3: 更新hardware_spec.md PQ_RESET说明**

搜索PQ_RESET，添加编码说明:
"imm[2:0]=k编码值(0-7)，实际k=编码值+1(1-8)"

- [ ] **Step 4: 运行测试**

Run: `pytest sim/test/ -q --tb=short`
Expected: 331 PASS

- [ ] **Step 5: Commit**

```bash
git add sim/ docs/hardware_spec.md
git commit -m "fix: PQ k编码RTL/sim对齐 — 编码0-7映射k=1-8"
```

---

## Chunk 2: DMA改进 + MAC双缓冲

### Task 5: 2D DMA地址溢出检测

**Files:**
- Modify: `rtl/src/main/scala/pllu/DmaController.scala`

- [ ] **Step 1: 在ROW_CHECK状态添加溢出检测**

搜索ROW_CHECK状态。在计算nextSrc/nextDst地址后、赋值前添加溢出检查:

```scala
// ROW_CHECK: 计算下一行地址并检测溢出
val nextSrcRowBase = srcRowBase + srcStrideReg.resize(32)
val nextDstRowBase = dstRowBase + dstStrideReg

// L1地址溢出检测 (16-bit, max 64KB)
val l1Overflow = Bool()
l1Overflow := False
switch(directionReg) {
  is(U"2'b00") { l1Overflow := nextDstRowBase(15 downto 0) < dstRowBase(15 downto 0) }  // DRAM→L1, dst=L1
  is(U"2'b01") { l1Overflow := nextSrcRowBase(15 downto 0) < srcRowBase(15 downto 0) }  // L1→DRAM, src=L1
  is(U"2'b10") { l1Overflow := nextDstRowBase(15 downto 0) < dstRowBase(15 downto 0) }  // L2→L1, dst=L1
  is(U"2'b11") { l1Overflow := nextSrcRowBase(15 downto 0) < srcRowBase(15 downto 0) }  // L1→L2, src=L1
}

when(l1Overflow) {
  errorReg := True
  state := DmaState.IDLE
}
```

注意: 16-bit地址溢出用"新值<旧值"(无符号wrap)检测。具体实现需先读DmaController确认寄存器名和状态机结构。

- [ ] **Step 2: Verilog编译验证 + Commit**

```bash
cd rtl && sbt "runMain pllu.GenerateVerilog"
git add rtl/src/main/scala/pllu/DmaController.scala
git commit -m "fix(rtl): 2D DMA ROW_CHECK添加地址溢出检测"
```

---

### Task 6: DmaController 1D/2D去重

**Files:**
- Modify: `rtl/src/main/scala/pllu/DmaController.scala`

- [ ] **Step 1: 提取共享传输方法**

读取TRANSFER(约行329-451)和ROW_TRANSFER(约行523-595)的完整代码。识别重复的方向switch逻辑。

提取为共享方法:
```scala
def doTransferCycle(
  direction: UInt, readPhase: Bool,
  dramAddr: UInt, l1Addr: UInt, l2Addr: UInt,
  readDataBuf: Bits
): Unit = {
  switch(direction) {
    is(U"2'b00") { /* DRAM→L1: 读DRAM写L1 */ }
    is(U"2'b01") { /* L1→DRAM: 读L1写DRAM */ }
    is(U"2'b10") { /* L2→L1: 读L2写L1 */ }
    is(U"2'b11") { /* L1→L2: 读L1写L2 */ }
  }
}
```

TRANSFER和ROW_TRANSFER的状态代码简化为调用此方法。

- [ ] **Step 2: Verilog编译验证 + Commit**

```bash
cd rtl && sbt "runMain pllu.GenerateVerilog"
git add rtl/src/main/scala/pllu/DmaController.scala
git commit -m "refactor(rtl): DmaController 1D/2D传输逻辑去重"
```

---

### Task 7: MAC权重双缓冲

**Files:**
- Modify: `rtl/src/main/scala/pllu/MacArrayV2.scala`

- [ ] **Step 1: 添加shadow权重寄存器**

在MacArrayV2中现有pe_weight_int/pe_weight_fp旁添加shadow组:

```scala
// 活跃权重 (COMPUTE使用)
val pe_weight_int = Vec(Vec(Reg(SInt(8 bits)) init S(0), 8), 8)
val pe_weight_fp  = Vec(Vec(Reg(Bits(16 bits)) init B(0, 16 bits), 8), 8)
// Shadow权重 (COMPUTE期间预加载)
val shadow_weight_int = Vec(Vec(Reg(SInt(8 bits)) init S(0), 8), 8)
val shadow_weight_fp  = Vec(Vec(Reg(Bits(16 bits)) init B(0, 16 bits), 8), 8)
// 缓冲选择
val activeBuf = RegInit(False)  // False=pe组, True=shadow组
```

- [ ] **Step 2: LOAD_WEIGHT写入shadow组**

修改LOAD_WEIGHT状态，根据activeBuf写入对应组:
```scala
is(State.LOAD_WEIGHT) {
  val targetInt = Mux(activeBuf, pe_weight_int, shadow_weight_int)
  val targetFp  = Mux(activeBuf, pe_weight_fp, shadow_weight_fp)
  // ... 写入target组 ...
}
```

注意: 首次LOAD_WEIGHT写入active组（因为还没有shadow）。后续COMPUTE期间可同时写入shadow组。

- [ ] **Step 3: COMPUTE完成后swap**

在COMPUTE→DEQUANT/DONE转换时:
```scala
when(kRemaining > 0) {
  activeBuf := !activeBuf  // swap: shadow变成active
  state := State.LOAD_WEIGHT  // 或如果shadow已预加载完，直接COMPUTE
}
```

- [ ] **Step 4: 添加weightWrToShadow端口**

IO bundle新增:
```scala
val weightWrToShadow = in Bool()  // True=写shadow组(COMPUTE期间预加载)
```

当weightWrToShadow=True时，LOAD_WEIGHT写入shadow而非active。

- [ ] **Step 5: Verilog编译验证**

Run: `cd rtl && sbt "runMain pllu.GenerateVerilog" 2>&1 | tail -5`

注意: 如果编译失败（SpinalHDL Vec嵌套赋值冲突等），可能需要调整实现。如果复杂度过高，降级为只添加寄存器+swap逻辑，预加载时序留作TODO。

- [ ] **Step 6: Commit**

```bash
git add rtl/src/main/scala/pllu/MacArrayV2.scala
git commit -m "feat(rtl): MAC权重双缓冲 — shadow寄存器+activeBuf swap"
```

---

### Task 8: 验收

- [ ] **Step 1: 全量Python测试**

Run: `pytest sim/test/ -q --tb=short`
Expected: 331 PASS

- [ ] **Step 2: 全量Verilog编译**

Run: `cd rtl && sbt "runMain pllu.GenerateVerilog" 2>&1 | tail -5`
Expected: 成功

- [ ] **Step 3: 验证SD残留**

Run: `grep -ri "sd_controller\|SdController\|SdPort\|sdController" rtl/ test/ firmware/ --include="*.scala" --include="*.py" --include="*.h" --include="*.c"`
Expected: 无输出（或只有git历史相关）

- [ ] **Step 4: 更新PROGRESS.md + Commit**

```bash
git add PROGRESS.md
git commit -m "docs: 剩余6项修复全部完成 — 去SD+syncReset+PQ+DMA+MAC双缓冲"
```
