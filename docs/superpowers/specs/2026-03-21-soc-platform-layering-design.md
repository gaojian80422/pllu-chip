# SoC 平台分层解耦设计

## 概述

将 PlluTileTop 拆分为 PlluSocCore（平台无关的 SoC 核心）+ 平台 wrapper（PlluSimTop/PlluFpgaTop/PlluAsicTop），实现核心代码与平台适配的清晰分离。

**目标**：未来换 FPGA 板或流片时，只新增/修改 wrapper，核心 RTL 不动。

**非目标**：本次不接真实外设，不做 FPGA 上板，不实现 FpgaTop/AsicTop 的具体逻辑。

## 背景

当前 PlluTileTop（653行）混合了三类职责：
1. SoC 核心逻辑 — PlluCluster + L2 + DMA + RISC-V + AXI 互联 + MMIO
2. 外设控制器实例化 — UART/GPIO/Timer/SD/SPI/GbE/LiteDRAM
3. 平台假设 — DRAM stub、GbE/SD/SPI stub、简化 IO 端口

这导致换平台（FPGA 上板或流片）必须改动 PlluTileTop 本身，违反关注点分离原则。

## 架构

### 三层分离

```
Layer 3: 平台适配层（platform/）
  PlluSimTop    — 仿真 wrapper + stub
  PlluFpgaTop   — FPGA wrapper + IP 适配（未来）
  PlluAsicTop   — ASIC wrapper + pad ring（未来）
         │
         │ 实例化 + 连接物理接口
         ▼
Layer 2: SoC 核心层（soc/）
  PlluSocCore   — 全部 SoC 逻辑 + 外设控制器
                  暴露结构化物理接口（DfiPort/RgmiiPort/SdPort/SpiPort/UART/GPIO）
         │
         │ 实例化
         ▼
Layer 1: 计算核心层（pllu/）
  PlluCluster / Sequencer / MAC / VEC / LUT / Reduce / L1 / L2 / DMA / Mesh / Barrier
```

### 关键设计决策

1. **大核心 + 薄壳**：PlluSocCore 包含所有外设控制器（UartCtrl、SdController、SpiFlashCtrl 等）。外设是 SoC 的固有部分，不按平台拆分。FPGA 上用不到的外设（如 Zynq 的 SD 走 PS），wrapper 中 tie-off 即可。

2. **stub 移到 SimWrapper**：PlluSocCore 始终暴露真实物理接口，不含任何 stub。仿真 = 一个"平台"，stub 是该平台的适配逻辑。SocCore 代码干净，无条件编译。

3. **MMIO 地址映射固定**：不管什么平台，固件看到的地址空间一致。软件可移植，无需条件编译。

## 模块设计

### PlluSocCore 接口

```scala
case class PlluSocCore(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    // 时钟/复位（wrapper 提供）
    val clk_io    = in Bool()     // 125MHz，给 UART/SPI/SD/GbE
    val rst_io_n  = in Bool()     // clk_io 域同步复位

    // DRAM — DFI 接口
    val dram      = master(DfiPort())

    // GbE — RGMII 接口
    val rgmii     = master(RgmiiPort())

    // SD 4-bit
    val sd        = master(SdPort())

    // SPI Flash
    val spi       = master(SpiPort())

    // UART
    val uart_tx   = out Bool()
    val uart_rx   = in  Bool()

    // GPIO + LED
    val gpio_out  = out Bits(8 bits)
    val gpio_in   = in  Bits(8 bits)
    val led       = out Bits(3 bits)
  }
}
```

SocCore 默认时钟域 = clk_core（由 wrapper 创建的 ClockDomain 驱动）。

**vs 当前 PlluTileTop 的变化：**
- 删除简化的 dramReq/dramWr/dramAddr 裸信号 → 替换为 DfiPort
- 新增 rgmii/sd/spi 物理端口（当前是 stub 未暴露）
- 新增 clk_io/rst_io_n 输入（AxiCdcBridge 需要）
- 删除 4 个 stub（dramAxiAdapter + axiLiteStub×3）
- LiteDramBlackBox/LiteEthBlackBox 的物理端口连到 io
- SdController/SpiFlashCtrl 的物理端口连到 io

### PlluSimTop

```scala
case class PlluSimTop(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    val uartTx  = out Bool()
    val uartRx  = in  Bool()
    val led     = out Bits(3 bits)
    val gpioIn  = in  Bits(8 bits)
    val gpioOut = out Bits(8 bits)
  }

  val socCore = PlluSocCore(cfg)

  // clk_io：仿真中直接用同一时钟（简化，和当前行为一致）
  socCore.io.clk_io   := ClockDomain.current.readClockWire
  socCore.io.rst_io_n := !ClockDomain.current.readResetWire

  // UART/GPIO/LED 直通
  io.uartTx := socCore.io.uart_tx
  socCore.io.uart_rx := io.uartRx
  io.led := socCore.io.led
  io.gpioOut := socCore.io.gpio_out
  socCore.io.gpio_in := io.gpioIn

  // Stubs（从原 PlluTileTop 搬来）
  dramStub(socCore.io.dram)     // 读返回 0, 写返回 OKAY
  rgmiiStub(socCore.io.rgmii)   // tie-off
  sdStub(socCore.io.sd)         // tie-off
  spiStub(socCore.io.spi)       // tie-off
}
```

### 物理接口类型

新建 `pllu/soc/PhysicalPorts.scala`，定义 4 个 Bundle：

```scala
// DFI — 沿用当前简化的 req/grant 协议
case class DfiPort() extends Bundle with IMasterSlave {
  val req    = Bool()
  val wr     = Bool()
  val addr   = UInt(32 bits)
  val wrData = Bits(128 bits)
  val rdData = Bits(128 bits)
  val grant  = Bool()
  override def asMaster(): Unit = { out(req, wr, addr, wrData); in(rdData, grant) }
}

// RGMII — 对应 LiteEthBlackBox 外部端口
case class RgmiiPort() extends Bundle with IMasterSlave {
  val txClk  = Bool()
  val txData = Bits(4 bits)
  val txEn   = Bool()
  val rxClk  = Bool()
  val rxData = Bits(4 bits)
  val rxDv   = Bool()
  override def asMaster(): Unit = { out(txClk, txData, txEn); in(rxClk, rxData, rxDv) }
}

// SD 4-bit — 对应 SdController 外部端口
case class SdPort() extends Bundle with IMasterSlave {
  val clk     = Bool()
  val cmdOut  = Bool()
  val cmdIn   = Bool()
  val cmdOe   = Bool()
  val datOut  = Bits(4 bits)
  val datIn   = Bits(4 bits)
  val datOe   = Bool()
  val cardDet = Bool()
  override def asMaster(): Unit = { out(clk, cmdOut, cmdOe, datOut, datOe); in(cmdIn, datIn, cardDet) }
}

// SPI — 对应 SpiFlashCtrl 外部端口
case class SpiPort() extends Bundle with IMasterSlave {
  val clk  = Bool()
  val mosi = Bool()
  val miso = Bool()
  val csN  = Bool()
  override def asMaster(): Unit = { out(clk, mosi, csN); in(miso) }
}
```

## 文件组织

### 新建文件

| 文件 | 内容 |
|------|------|
| `pllu/soc/PhysicalPorts.scala` | DfiPort / RgmiiPort / SdPort / SpiPort 定义 |
| `pllu/platform/PlluSimTop.scala` | 仿真 wrapper + 4 个 stub |
| `pllu/platform/PlluFpgaTop.scala` | 注释骨架（未来实现） |
| `pllu/platform/PlluAsicTop.scala` | 注释骨架（未来实现） |

### 改动文件

| 文件 | 改动 |
|------|------|
| `PlluTileTop.scala` → `PlluSocCore.scala` | 重命名，删除 stub，暴露物理接口 |
| `GenerateVerilog.scala` | 顶层改为 PlluSimTop |
| cocotb 测试文件 | 模块名 + 信号路径更新 |

### 不变文件

- 所有计算单元（Sequencer / MacArray / VecAlu / LutUnit / ReduceUnit / FeedbackMux）
- L1Sram / L2Sram / MeshInterconnect / BarrierTree
- 所有外设控制器（UartCtrl / SdController / SpiFlashCtrl 等）
- CDC 组件（pllu/cdc/）
- Python 仿真器和 pytest 测试（sim/）
- 硬件规格文档

## 测试策略

**cocotb 测试迁移：**
- 引用 `PlluTileTop` 的测试改为引用 `PlluSimTop`
- 信号路径变化：`dut.io_xxx` → `dut.socCore_io_xxx`（SpinalHDL 层级命名）
- 功能行为完全不变

**BMC 形式验证：**
- 不受影响，验证的是内部模块（PlluUnit/PlluCluster/AxiLiteCrossbar 等），不依赖顶层

## 验收标准

1. `sbt run`（Verilog 生成）成功，输出 `PlluSimTop.v`
2. 全量 cocotb 测试 PASS（290 tests）
3. BMC 形式验证不受影响
4. PlluSimTop 的外部行为与当前 PlluTileTop 完全一致（IO 端口名、时序、功能）

## 未来扩展路径

**FPGA 上板（Phase 2）：**
- 实现 PlluFpgaTop，接入时钟 IP、DDR4 MIG、UART 引脚
- 写 XDC 约束
- SocCore 不改

**ASIC 流片（远期）：**
- 实现 PlluAsicTop，接入 pad ring、PLL、PHY、DFT/JTAG
- SocCore 不改
