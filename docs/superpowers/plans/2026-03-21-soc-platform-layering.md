# SoC 平台分层解耦 实施计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 将 PlluTileTop 拆分为 PlluSocCore + PlluSimTop，实现 SoC 核心与平台适配的分层解耦。

**Architecture:** PlluSocCore 包含全部 SoC 逻辑和外设控制器，暴露结构化物理接口（DramPort/SdPort/SpiPort/AxiLite GbE/UART/GPIO）。PlluSimTop 包裹 SocCore 提供 stub，对外 IO 与当前 PlluTileTop 完全一致。FpgaTop/AsicTop 只放注释骨架。

**Tech Stack:** SpinalHDL (Scala), cocotb, Icarus Verilog, sbt

**Spec:** `docs/superpowers/specs/2026-03-21-soc-platform-layering-design.md`

---

## Chunk 1: 接口类型 + SocCore 重构

### Task 1: 创建 PhysicalPorts.scala

**Files:**
- Create: `rtl/src/main/scala/pllu/soc/PhysicalPorts.scala`

- [ ] **Step 1: 创建 PhysicalPorts.scala**

```scala
package pllu.soc

import spinal.core._

/** 芯片级物理接口 Bundle 定义（不依赖 AxiLite4） */

/** DRAM — 项目自定义的简单 req/grant 协议（非 DFI 标准）
  * 对应 DmaController 的 dramReq/dramWr/dramAddr/dramWrData/dramRdData/dramGrant
  */
case class DramPort() extends Bundle with IMasterSlave {
  val req    = Bool()
  val wr     = Bool()
  val addr   = UInt(32 bits)
  val wrData = Bits(128 bits)
  val rdData = Bits(128 bits)
  val grant  = Bool()

  override def asMaster(): Unit = {
    out(req, wr, addr, wrData)
    in(rdData, grant)
  }
}

/** SD 4-bit — 对应 SdController 外部端口 */
case class SdPort() extends Bundle with IMasterSlave {
  val clk     = Bool()
  val cmdOut  = Bool()
  val cmdIn   = Bool()
  val cmdOe   = Bool()
  val datOut  = Bits(4 bits)
  val datIn   = Bits(4 bits)
  val datOe   = Bool()
  val cardDet = Bool()

  override def asMaster(): Unit = {
    out(clk, cmdOut, cmdOe, datOut, datOe)
    in(cmdIn, datIn, cardDet)
  }
}

/** SPI — 对应 SpiFlashCtrl 外部端口 */
case class SpiPort() extends Bundle with IMasterSlave {
  val clk  = Bool()
  val mosi = Bool()
  val miso = Bool()
  val csN  = Bool()

  override def asMaster(): Unit = {
    out(clk, mosi, csN)
    in(miso)
  }
}
```

- [ ] **Step 2: 验证编译**

Run: `cd /root/gaojian/working/pllu-chip && sbt "runMain pllu.GenerateVerilog" 2>&1 | tail -5`
Expected: 编译成功（PhysicalPorts 未被引用但应编译通过）

- [ ] **Step 3: 提交**

```bash
git add rtl/src/main/scala/pllu/soc/PhysicalPorts.scala
git commit -m "feat: 新增 PhysicalPorts.scala — DramPort/SdPort/SpiPort 接口定义"
```

---

### Task 2: PlluTileTop → PlluSocCore 重构

**Files:**
- Rename: `rtl/src/main/scala/pllu/soc/PlluTileTop.scala` → `rtl/src/main/scala/pllu/soc/PlluSocCore.scala`
- Modify: `rtl/src/main/scala/pllu/soc/PlluSocCore.scala`

这是最大的任务，分细步执行。

- [ ] **Step 1: git mv 重命名文件**

```bash
cd /root/gaojian/working/pllu-chip
git mv rtl/src/main/scala/pllu/soc/PlluTileTop.scala rtl/src/main/scala/pllu/soc/PlluSocCore.scala
```

- [ ] **Step 2: 类名重命名**

在 `PlluSocCore.scala` 中：
- 第 29 行：`case class PlluTileTop(cfg: PlluConfig)` → `case class PlluSocCore(cfg: PlluConfig)`

- [ ] **Step 3: 修改 IO Bundle**

将第 31-50 行的 IO 替换为：

```scala
  val io = new Bundle {
    // 时钟/复位（wrapper 提供 clk_io 域）
    val clk_io    = in Bool()     // 125MHz，给 UART/SPI/SD/GbE
    val rst_io_n  = in Bool()     // clk_io 域同步复位（低有效）

    // DRAM — 简单 req/grant 协议（DmaController 驱动）
    val dram      = master(DramPort())

    // GbE — 预留 AxiLite 接口（wrapper 决定 stub 或接真实 IP）
    val gbe_axi   = master(AxiLite4(AxiLite4Config(addressWidth = 32, dataWidth = 32)))
    val gbe_irq_rx = in Bool()
    val gbe_irq_tx = in Bool()

    // SD 4-bit — SdController 物理端口
    val sd        = master(SdPort())

    // SPI Flash — SpiFlashCtrl 物理端口
    val spi       = master(SpiPort())

    // UART
    val uartTx = out Bool()
    val uartRx = in  Bool()

    // LED
    val led = out Bits(3 bits)

    // GPIO
    val gpioIn  = in  Bits(8 bits)
    val gpioOut = out Bits(8 bits)
  }
```

文件顶部已有 `import spinal.lib.bus.amba4.axilite._`（第 5 行），无需额外导入。

- [ ] **Step 4: 实例化 SdController 和 SpiFlashCtrl**

在子模块实例化区域（约第 67 行 timerCtrl 之后）添加：

```scala
  val sdController  = SdController()
  val spiFlashCtrl  = SpiFlashCtrl()
```

- [ ] **Step 5: 替换 GbE/SD/SPI stub 为真实连接**

删除第 342-355 行的三个 stub 调用：
```scala
  // 删除: axiLiteStub(mmioDecoder.io.slv(3))
  // 删除: axiLiteStub(mmioDecoder.io.slv(4))
  // 删除: axiLiteStub(mmioDecoder.io.slv(5))
```

替换为：
```scala
  // ==========================================================================
  // 9. MmioDecoder slv[3] → GbE AxiLite 透传到外部（wrapper 决定 stub 或真实 IP）
  // ==========================================================================
  io.gbe_axi <> mmioDecoder.io.slv(3)

  // ==========================================================================
  // 10. MmioDecoder slv[4] → SdController（地址裁剪 32→8）
  // ==========================================================================
  connectAxiWithAddrResize(mmioDecoder.io.slv(4), sdController.io.axi, 8)

  // ==========================================================================
  // 11. MmioDecoder slv[5] → SpiFlashCtrl（地址裁剪 32→8）
  // ==========================================================================
  connectAxiWithAddrResize(mmioDecoder.io.slv(5), spiFlashCtrl.io.axi, 8)
```

- [ ] **Step 6: 连接 SD/SPI 物理端口到 IO**

在外部 IO 连接区域（约第 558 行 gpioCtrl 之后）添加：

```scala
  // SD 物理端口
  io.sd.clk    := sdController.io.sd_clk
  io.sd.cmdOut := sdController.io.sd_cmd_out
  io.sd.cmdOe  := sdController.io.sd_cmd_oe
  io.sd.datOut := sdController.io.sd_dat_out
  io.sd.datOe  := sdController.io.sd_dat_oe
  sdController.io.sd_cmd_in      := io.sd.cmdIn
  sdController.io.sd_dat_in      := io.sd.datIn
  sdController.io.sd_card_detect := io.sd.cardDet

  // SPI 物理端口
  io.spi.clk  := spiFlashCtrl.io.spi_clk
  io.spi.mosi := spiFlashCtrl.io.spi_mosi
  io.spi.csN  := spiFlashCtrl.io.spi_cs_n
  spiFlashCtrl.io.spi_miso := io.spi.miso
```

- [ ] **Step 7: 修改 DRAM 端口连接**

将第 522-527 行：
```scala
  io.dramReq    := dmaController.io.dramReq
  io.dramWr     := dmaController.io.dramWr
  io.dramAddr   := dmaController.io.dramAddr
  io.dramWrData := dmaController.io.dramWrData
  dmaController.io.dramRdData := io.dramRdData
  dmaController.io.dramGrant  := io.dramGrant
```

改为：
```scala
  io.dram.req    := dmaController.io.dramReq
  io.dram.wr     := dmaController.io.dramWr
  io.dram.addr   := dmaController.io.dramAddr
  io.dram.wrData := dmaController.io.dramWrData
  dmaController.io.dramRdData := io.dram.rdData
  dmaController.io.dramGrant  := io.dram.grant
```

- [ ] **Step 8: 修改 AxiCdcBridge 连接**

将第 364-365 行：
```scala
  axiCdcBridge.io.clk_io := ClockDomain.current.readClockWire
  axiCdcBridge.io.rst_io := ClockDomain.current.readResetWire
```

改为（使用外部提供的 clk_io 和 rst_io_n）：
```scala
  axiCdcBridge.io.clk_io := io.clk_io
  axiCdcBridge.io.rst_io := !io.rst_io_n  // rst_io 高有效，rst_io_n 低有效
```

- [ ] **Step 9: 修改中断连接**

将第 408-417 行：
```scala
  interruptCtrl.io.sources := Cat(
    plluAnyError,            // bit 7: PLLU异常
    timerCtrl.io.irq,        // bit 6: Timer
    False,                   // bit 5: 保留
    watchdog.io.timeout,     // bit 4: Watchdog超时告警
    False,                   // bit 3: SD(stub)
    False,                   // bit 2: GbE_tx(stub)
    False,                   // bit 1: GbE_rx(stub)
    dmaController.io.done    // bit 0: DMA完成
  )
```

改为：
```scala
  interruptCtrl.io.sources := Cat(
    plluAnyError,            // bit 7: PLLU异常
    timerCtrl.io.irq,        // bit 6: Timer
    False,                   // bit 5: 保留
    watchdog.io.timeout,     // bit 4: Watchdog超时告警
    sdController.io.irq,     // bit 3: SD
    io.gbe_irq_tx,           // bit 2: GbE_tx
    io.gbe_irq_rx,           // bit 1: GbE_rx
    dmaController.io.done    // bit 0: DMA完成
  )
```

- [ ] **Step 10: 删除 axiLiteStub 辅助函数**

删除第 567-619 行的 `axiLiteStub` 函数（不再需要，stub 逻辑移到 SimTop）。

保留 `connectAxiWithAddrResize` 函数（第 621-651 行）。

- [ ] **Step 11: 提交（编译暂时会失败，因 GenerateVerilog 还引用 PlluTileTop）**

```bash
git add -A
git commit -m "refactor: PlluTileTop → PlluSocCore — IO 分层+外设连接+删除 stub"
```

---

## Chunk 2: SimTop + 平台骨架 + 生成器更新

### Task 3: 创建 PlluSimTop

**Files:**
- Create: `rtl/src/main/scala/pllu/platform/PlluSimTop.scala`

- [ ] **Step 1: 创建 platform 目录**

```bash
mkdir -p /root/gaojian/working/pllu-chip/rtl/src/main/scala/pllu/platform
```

- [ ] **Step 2: 创建 PlluSimTop.scala**

```scala
package pllu.platform

import spinal.core._
import spinal.lib.bus.amba4.axilite._
import pllu.PlluConfig
import pllu.soc._

/** 仿真平台顶层 — 包裹 PlluSocCore，提供 stub
  *
  * 对外 IO 与原 PlluTileTop 完全一致:
  *   DRAM: 6 个裸信号（直通 SocCore.dram，cocotb 可观测/驱动）
  *   UART: uartTx/uartRx
  *   LED:  3-bit
  *   GPIO: gpioIn/gpioOut 各 8-bit
  *
  * GbE/SD/SPI 在内部 stub（tie-off），不暴露。
  */
case class PlluSimTop(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    // DRAM 外部接口（直通，与原 PlluTileTop 端口名一致）
    val dramReq    = out Bool()
    val dramWr     = out Bool()
    val dramAddr   = out UInt(32 bits)
    val dramWrData = out Bits(128 bits)
    val dramRdData = in  Bits(128 bits)
    val dramGrant  = in  Bool()
    // UART
    val uartTx = out Bool()
    val uartRx = in  Bool()
    // LED
    val led = out Bits(3 bits)
    // GPIO
    val gpioIn  = in  Bits(8 bits)
    val gpioOut = out Bits(8 bits)
  }

  // SoC 核心
  val socCore = PlluSocCore(cfg)

  // clk_io: 仿真中直接用同一时钟（简化，和原 PlluTileTop 行为一致）
  socCore.io.clk_io   := ClockDomain.current.readClockWire
  socCore.io.rst_io_n := !ClockDomain.current.readResetWire

  // DRAM 直通
  io.dramReq    := socCore.io.dram.req
  io.dramWr     := socCore.io.dram.wr
  io.dramAddr   := socCore.io.dram.addr
  io.dramWrData := socCore.io.dram.wrData
  socCore.io.dram.rdData := io.dramRdData
  socCore.io.dram.grant  := io.dramGrant

  // UART 直通
  io.uartTx := socCore.io.uartTx
  socCore.io.uartRx := io.uartRx

  // GPIO / LED 直通
  io.led := socCore.io.led
  io.gpioOut := socCore.io.gpioOut
  socCore.io.gpioIn := io.gpioIn

  // === GbE stub: AxiLite 从端，返回 0+OKAY ===
  gbeAxiStub(socCore.io.gbe_axi)
  socCore.io.gbe_irq_rx := False
  socCore.io.gbe_irq_tx := False

  // === SD stub: 物理端口 tie-off ===
  socCore.io.sd.cmdIn   := False
  socCore.io.sd.datIn   := B"4'0"
  socCore.io.sd.cardDet := False

  // === SPI stub: 物理端口 tie-off ===
  socCore.io.spi.miso := False

  // =========================================================================
  // Stub 辅助函数
  // =========================================================================

  /** AxiLite 从端 stub: 写返回 OKAY, 读返回 0+OKAY */
  def gbeAxiStub(axi: AxiLite4): Unit = {
    // 写通道
    val stubWIdle  = Reg(Bool()) init(True)
    val stubAwGot  = Reg(Bool()) init(False)
    val stubWGot   = Reg(Bool()) init(False)

    axi.aw.ready := stubWIdle
    axi.w.ready  := stubWIdle

    when(stubWIdle) {
      when(axi.aw.valid) { stubAwGot := True }
      when(axi.w.valid)  { stubWGot  := True }
    }

    val stubAwAvail = stubAwGot || (stubWIdle && axi.aw.valid)
    val stubWAvail  = stubWGot  || (stubWIdle && axi.w.valid)
    val stubDoWrite = stubWIdle && stubAwAvail && stubWAvail

    val stubBPending = Reg(Bool()) init(False)
    when(stubDoWrite) {
      stubWIdle    := False
      stubBPending := True
      stubAwGot    := False
      stubWGot     := False
    }

    axi.b.valid        := stubBPending
    axi.b.payload.resp := 0
    when(stubBPending && axi.b.ready) {
      stubBPending := False
      stubWIdle    := True
    }

    // 读通道
    val stubRIdle  = Reg(Bool()) init(True)
    val stubRValid = Reg(Bool()) init(False)

    axi.ar.ready := stubRIdle
    when(stubRIdle && axi.ar.valid) {
      stubRIdle  := False
      stubRValid := True
    }

    axi.r.valid        := stubRValid
    axi.r.payload.data := 0
    axi.r.payload.resp := 0

    when(stubRValid && axi.r.ready) {
      stubRValid := False
      stubRIdle  := True
    }
  }
}
```

- [ ] **Step 3: 提交**

```bash
git add rtl/src/main/scala/pllu/platform/PlluSimTop.scala
git commit -m "feat: 新增 PlluSimTop — 仿真平台 wrapper（stub GbE/SD/SPI + DRAM 直通）"
```

---

### Task 4: 创建 FpgaTop/AsicTop 骨架

**Files:**
- Create: `rtl/src/main/scala/pllu/platform/PlluFpgaTop.scala`
- Create: `rtl/src/main/scala/pllu/platform/PlluAsicTop.scala`

- [ ] **Step 1: 创建 PlluFpgaTop.scala 骨架**

```scala
package pllu.platform

import spinal.core._
import pllu.PlluConfig
import pllu.soc._

/** FPGA 平台顶层（骨架）
  *
  * 未来实现时负责:
  *   - PLL/MMCM 生成 clk_core/clk_io/clk_dram
  *   - 复位同步树
  *   - DDR4 MIG IP 适配（DramPort → MIG native/AXI）
  *   - UART/LED/GPIO 引脚映射
  *   - GbE AxiLite 接 LiteEth 或 Vivado AXI Ethernet IP
  *   - SD/SPI 视板卡决定是否连接 PL 引脚或走 PS
  *   - XDC 约束
  */
// case class PlluFpgaTop(cfg: PlluConfig) extends Component {
//   val io = new Bundle {
//     // TODO: 板级物理引脚
//   }
//   // val socCore = PlluSocCore(cfg)
//   // TODO: 时钟/复位/DDR4/UART/GbE/SD/SPI 连接
// }
```

- [ ] **Step 2: 创建 PlluAsicTop.scala 骨架**

```scala
package pllu.platform

import spinal.core._
import pllu.PlluConfig
import pllu.soc._

/** ASIC 平台顶层（骨架）
  *
  * 未来实现时负责:
  *   - Pad ring
  *   - PLL
  *   - DDR PHY（DramPort → 真正的 DFI 或 PHY 原生接口）
  *   - 以太网 PHY
  *   - DFT/JTAG/Scan/BIST
  *   - 多电压域、IO standard、上电复位
  */
// case class PlluAsicTop(cfg: PlluConfig) extends Component {
//   val io = new Bundle {
//     // TODO: 芯片级引脚
//   }
//   // val socCore = PlluSocCore(cfg)
//   // TODO: pad ring + PHY + PLL + DFT 连接
// }
```

- [ ] **Step 3: 提交**

```bash
git add rtl/src/main/scala/pllu/platform/PlluFpgaTop.scala rtl/src/main/scala/pllu/platform/PlluAsicTop.scala
git commit -m "feat: 新增 PlluFpgaTop/PlluAsicTop 注释骨架"
```

---

### Task 5: 更新 GenerateVerilog.scala

**Files:**
- Modify: `rtl/src/main/scala/pllu/GenerateVerilog.scala`

- [ ] **Step 1: 更新 import 和生成入口**

在文件顶部添加 import：
```scala
import pllu.platform._
```

将第 69-70 行：
```scala
  // PlluTileTop (sim配置, 芯片顶层集成)
  outCfg.generate(PlluTileTop(PlluConfig.sim))
```

改为：
```scala
  // PlluSimTop (sim配置, 仿真平台顶层)
  outCfg.generate(PlluSimTop(PlluConfig.sim))
```

- [ ] **Step 2: 验证 Verilog 生成**

Run: `cd /root/gaojian/working/pllu-chip && sbt "runMain pllu.GenerateVerilog" 2>&1 | tail -10`
Expected: 编译成功，生成 `rtl/gen/PlluSimTop.v`（和其他所有模块的 .v 文件）

验证关键文件存在（SpinalHDL 将所有子模块生成到单个 .v 文件中，不会有独立的 PlluSocCore.v）：
```bash
ls -la rtl/gen/PlluSimTop.v
```

- [ ] **Step 3: 检查生成的 PlluSimTop.v 端口**

```bash
head -60 rtl/gen/PlluSimTop.v
```

Expected: 端口名应为 `io_dramReq`, `io_dramWr`, `io_dramAddr`, `io_dramWrData`, `io_dramRdData`, `io_dramGrant`, `io_uartTx`, `io_uartRx`, `io_led`, `io_gpioIn`, `io_gpioOut` — 与原 `PlluTileTop.v` 完全一致。

- [ ] **Step 4: 清理旧生成文件并提交**

```bash
rm -f rtl/gen/PlluTileTop.v
git add -A
git commit -m "refactor: GenerateVerilog 入口改为 PlluSimTop + 清理旧 PlluTileTop.v"
```

---

## Chunk 3: 测试迁移 + 全量回归

### Task 6: 迁移 cocotb 测试

**Files:**
- Rename: `test/cocotb_tests/test_tile_top.py` → `test/cocotb_tests/test_sim_top.py`
- Modify: `test/cocotb_tests/test_sim_top.py`

- [ ] **Step 1: 重命名测试文件**

```bash
cd /root/gaojian/working/pllu-chip
git mv test/cocotb_tests/test_tile_top.py test/cocotb_tests/test_sim_top.py
```

- [ ] **Step 2: 更新文件头注释**

将第 1 行：
```python
"""PlluTileTop cocotb 集成测试 — 芯片顶层端到端验证
```
改为：
```python
"""PlluSimTop cocotb 集成测试 — 仿真平台端到端验证
```

将第 3 行：
```python
PlluTileTop 对外只暴露少量信号:
```
改为：
```python
PlluSimTop 对外只暴露少量信号:
```

将第 26 行：
```python
  层次路径: PlluTileTop.riscvSram_1.mem0/1/2/3
```
改为：
```python
  层次路径: PlluSimTop.socCore.riscvSram_1.mem0/1/2/3
```

将第 53 行（函数 docstring 内）：
```python
    """复位 PlluTileTop: 高有效复位, 持续指定周期。
```
改为：
```python
    """复位 PlluSimTop: 高有效复位, 持续指定周期。
```

- [ ] **Step 3: 更新内部层次路径**

所有 `dut.riscvSram_1` → `dut.socCore.riscvSram_1`

涉及行：124-127, 339-342, 439-442, 551-554, 635-638

示例（每个位置都相同模式）：
```python
# 旧:
mem0 = dut.riscvSram_1.mem0
mem1 = dut.riscvSram_1.mem1
mem2 = dut.riscvSram_1.mem2
mem3 = dut.riscvSram_1.mem3

# 新:
mem0 = dut.socCore.riscvSram_1.mem0
mem1 = dut.socCore.riscvSram_1.mem1
mem2 = dut.socCore.riscvSram_1.mem2
mem3 = dut.socCore.riscvSram_1.mem3
```

- [ ] **Step 4: 更新 plluCluster 层次路径**

第 647 行附近的注释和代码：
```python
# 旧:
    # 层次路径: PlluTileTop.plluCluster_1.pllus_0.seq.iram[0]
```
改为：
```python
    # 层次路径: PlluSimTop.socCore.plluCluster_1.pllus_0.seq.iram[0]
```

第 649 行：
```python
# 旧:
        pllu0_iram = dut.plluCluster_1.pllus_0.seq.iram
# 新:
        pllu0_iram = dut.socCore.plluCluster_1.pllus_0.seq.iram
```

第 670 行：
```python
# 旧:
            any_error = int(dut.plluCluster_1.io_plluError_0.value)
# 新:
            any_error = int(dut.socCore.plluCluster_1.io_plluError_0.value)
```

- [ ] **Step 5: 更新剩余的 PlluTileTop 文本引用**

第 594 行 docstring：
```python
# 旧:
    验证 PLLU 错误信号传播到 TileTop 层
# 新:
    验证 PLLU 错误信号传播到 SocCore 层
```

第 599 行注释：
```python
# 旧:
    → PlluCluster io_plluError_0 非零 → PlluTileTop plluAnyError=1
# 新:
    → PlluCluster io_plluError_0 非零 → PlluSocCore plluAnyError=1
```

全文搜索确认无遗漏：`grep -n "TileTop\|PlluTileTop" test_sim_top.py` 应返回空。

- [ ] **Step 6: 提交**

```bash
git add -A
git commit -m "refactor: test_tile_top.py → test_sim_top.py — 更新层次路径"
```

---

### Task 7: 全量回归验证

**Files:** 无新改动，纯验证

- [ ] **Step 1: 运行 cocotb 集成测试**

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests
make TOPLEVEL=PlluSimTop MODULE=test_sim_top 2>&1 | tail -30
```

Expected: 全部测试 PASS。

如果有测试 FAIL，检查：
1. 信号路径是否正确（`dut.socCore.` 前缀）
2. IO 端口名是否与原 PlluTileTop 一致（`io_dramReq` 等）
3. 生成的 Verilog 中 socCore 实例名是否为 `socCore`（SpinalHDL 默认用变量名）

- [ ] **Step 2: 运行 Python sim 测试**

```bash
cd /root/gaojian/working/pllu-chip
python -m pytest sim/test/ -v --tb=short 2>&1 | tail -20
```

Expected: 全部 PASS（Python sim 不依赖 RTL 顶层，不受影响）

- [ ] **Step 3: 验证 BMC 形式验证不受影响**

```bash
ls test/formal/*.sby | head -3 | xargs -I{} sby -f {} 2>&1 | tail -5
```

Expected: PASS（BMC 验证内部模块，不依赖顶层）

- [ ] **Step 4: 最终提交**

如果 Step 1-3 有任何修复，提交修复：
```bash
git add -A
git commit -m "fix: 修复分层重构后的测试问题"
```

---

### Task 8: 文档更新

**Files:**
- Modify: `PROGRESS.md`

- [ ] **Step 1: 更新 PROGRESS.md**

在"当前状态"区域更新：
```
**Phase 2 准备: SoC 平台分层解耦 — 完成**
- PlluTileTop → PlluSocCore + PlluSimTop 三层分离
- 新增 PhysicalPorts（DramPort/SdPort/SpiPort）
- SdController/SpiFlashCtrl 连接到 MMIO + 物理端口暴露
- GbE 改为 AxiLite 预留接口
- PlluFpgaTop/PlluAsicTop 骨架就绪
```

- [ ] **Step 2: 提交**

```bash
git add PROGRESS.md
git commit -m "docs: 更新 PROGRESS.md — SoC 平台分层解耦完成"
```
