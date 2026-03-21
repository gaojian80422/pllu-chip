# SoC 平台分层解耦设计

## 概述

将 PlluTileTop 拆分为 PlluSocCore（平台无关的 SoC 核心）+ 平台 wrapper（PlluSimTop/PlluFpgaTop/PlluAsicTop），实现核心代码与平台适配的清晰分离。

**目标**：未来换 FPGA 板或流片时，只新增/修改 wrapper，核心 RTL 不动。

**非目标**：本次不接真实外设，不做 FPGA 上板，不实现 FpgaTop/AsicTop 的具体逻辑。不集成 LiteDramBlackBox/LiteEthBlackBox（它们当前未被实例化，保持现状）。

## 背景

当前 PlluTileTop（653行）混合了三类职责：
1. SoC 核心逻辑 — PlluCluster + L2 + DMA + RISC-V + AXI 互联 + MMIO
2. 外设控制器实例化 — UART/GPIO/Timer + SD/SPI（已实现但 MMIO 端口被 stub）+ GbE/LiteDRAM（BlackBox 定义存在但未实例化）
3. 平台假设 — DRAM 简化适配器（dramAxiAdapter，读返回 0）、GbE/SD/SPI 的 axiLiteStub、简化 IO 端口

这导致换平台（FPGA 上板或流片）必须改动 PlluTileTop 本身，违反关注点分离原则。

### 当前实际状态

- **DRAM 端口**：PlluTileTop 直接暴露 dramReq/dramWr/dramAddr/dramWrData/dramRdData/dramGrant 6 个裸信号，由 DmaController 驱动。另有 dramAxiAdapter（第 186-240 行）处理 RISC-V 通过 AxiInterconnect slave2 的 DRAM 访问（当前简化实现：读返回 0，写返回 OKAY）。
- **GbE/SD/SPI**：MmioDecoder 的 slv[3]/slv[4]/slv[5] 用 `axiLiteStub()` 直接返回 OKAY。SdController 和 SpiFlashCtrl 虽有完整实现，但其物理端口和 MMIO 接口均未连接。
- **LiteDramBlackBox/LiteEthBlackBox**：仅有 BlackBox 定义文件（接口声明），PlluTileTop 中未实例化。
- **AxiCdcBridge**：已实例化但所有从端口 tie-off（第 363-384 行），未真正使用。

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
                  暴露物理接口（DramPort/SdPort/SpiPort/UART/GPIO）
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

4. **不集成未使用的 BlackBox**：LiteDramBlackBox 和 LiteEthBlackBox 当前未被实例化，本次不改变这一状态。GbE stub 从 axiLiteStub 改为由 SocCore 暴露预留 AxiLite 接口，wrapper 中 stub 或接真实 IP。

5. **dramAxiAdapter 保留在 SocCore**：它是 RISC-V 访问 DRAM 地址空间的通路（AxiInterconnect slave2），属于 SoC 核心逻辑。其 DRAM 端连到 SocCore 的 DramPort。

## 模块设计

### PlluSocCore 接口

```scala
case class PlluSocCore(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    // 时钟/复位（wrapper 提供）
    val clk_io    = in Bool()     // 125MHz，给 UART/SPI/SD
    val rst_io_n  = in Bool()     // clk_io 域同步复位

    // DRAM — 简单 req/grant 协议（DmaController + dramAxiAdapter 共用）
    val dram      = master(DramPort())

    // GbE — 预留 AxiLite 接口（未来接 LiteEth 或 PS Ethernet）
    val gbe_axi   = master(AxiLite4(AxiLite4Config(addressWidth = 32, dataWidth = 32)))
    val gbe_irq_rx = in Bool()
    val gbe_irq_tx = in Bool()

    // SD 4-bit — SdController 物理端口
    val sd        = master(SdPort())

    // SPI Flash — SpiFlashCtrl 物理端口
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
- DRAM 裸信号封装为 DramPort（信号不变，只是 Bundle 化）
- GbE：从内部 axiLiteStub → 暴露 AxiLite 主端口 + irq 输入，wrapper 决定如何处理
- SD/SPI：SdController/SpiFlashCtrl 的物理端口连到 io（当前未连接）；MMIO 端口从 axiLiteStub 改为连接真实控制器
- 新增 clk_io/rst_io_n 输入（AxiCdcBridge 需要）
- dramAxiAdapter 保留在内部，DRAM 端连到 io.dram
- 删除 axiLiteStub×3（改为真实连接 SD/SPI 控制器 + 暴露 GbE 接口）

**中断连接变化：**
- InterruptCtrl sources[1] = io.gbe_irq_rx（当前硬连 False）
- InterruptCtrl sources[2] = io.gbe_irq_tx（当前硬连 False）
- InterruptCtrl sources[3] = SdController.io.irq（当前硬连 False）
- 其余中断源不变

**AxiCdcBridge 处理：**
- 保留在 SocCore 内部，继续 tie-off。未来 FPGA 上板时在 SocCore 内部激活（clk_io 域的 UART/SPI/SD 通过 CDC 桥接到 clk_core 域的 MMIO 总线）。本次不改变其行为。
- 注意：AxiCdcBridge.rst_io 为高有效，SocCore 内部需将 rst_io_n 取反后连接：`axiCdcBridge.io.rst_io := !io.rst_io_n`。

### PlluSimTop

```scala
case class PlluSimTop(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    // 仿真外部端口：与当前 PlluTileTop 一致
    val uartTx   = out Bool()
    val uartRx   = in  Bool()
    val led      = out Bits(3 bits)
    val gpioIn   = in  Bits(8 bits)
    val gpioOut  = out Bits(8 bits)
    // DRAM 端口保留暴露（cocotb 测试需要观测/驱动）
    val dramReq    = out Bool()
    val dramWr     = out Bool()
    val dramAddr   = out UInt(32 bits)
    val dramWrData = out Bits(128 bits)
    val dramRdData = in  Bits(128 bits)
    val dramGrant  = in  Bool()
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

  // DRAM 直通（让 cocotb 测试可以观测/驱动）
  io.dramReq    := socCore.io.dram.req
  io.dramWr     := socCore.io.dram.wr
  io.dramAddr   := socCore.io.dram.addr
  io.dramWrData := socCore.io.dram.wrData
  socCore.io.dram.rdData := io.dramRdData
  socCore.io.dram.grant  := io.dramGrant

  // GbE stub：AxiLite 从端返回 0+OKAY，irq 置 False
  gbeAxiStub(socCore.io.gbe_axi)
  socCore.io.gbe_irq_rx := False
  socCore.io.gbe_irq_tx := False

  // SD stub：物理端口 tie-off
  sdStub(socCore.io.sd)

  // SPI stub：物理端口 tie-off
  spiStub(socCore.io.spi)
}
```

**与当前 PlluTileTop 的端口对比：**
- `io_uartTx/Rx` — 不变
- `io_led` — 不变
- `io_gpioIn/Out` — 不变
- `io_dramReq/Wr/Addr/WrData/RdData/Grant` — 不变（直通 SocCore 的 DramPort）
- GbE/SD/SPI — 当前未暴露，继续不暴露（stub 在 SimTop 内部）

### 物理接口类型

新建 `rtl/src/main/scala/pllu/soc/PhysicalPorts.scala`，定义 3 个 Bundle：

```scala
// DRAM — 项目自定义的简单 req/grant 协议（非 DFI 标准）
// 对应 DmaController 的 dramReq/dramWr/dramAddr/dramWrData/dramRdData/dramGrant
case class DramPort() extends Bundle with IMasterSlave {
  val req    = Bool()
  val wr     = Bool()
  val addr   = UInt(32 bits)
  val wrData = Bits(128 bits)
  val rdData = Bits(128 bits)
  val grant  = Bool()
  override def asMaster(): Unit = { out(req, wr, addr, wrData); in(rdData, grant) }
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

**注意**：不定义 RgmiiPort。GbE 当前通过 AxiLite 接口暴露（预留给未来 LiteEth 或其他以太网 IP）。真正的 RGMII 物理接口在 FpgaTop 实现时再定义。

## 文件组织

所有路径相对于 `rtl/src/main/scala/pllu/`。

### 新建文件

| 文件 | 内容 |
|------|------|
| `soc/PhysicalPorts.scala` | DramPort / SdPort / SpiPort 定义 |
| `platform/PlluSimTop.scala` | 仿真 wrapper + GbE/SD/SPI stub + DRAM 直通 |
| `platform/PlluFpgaTop.scala` | 注释骨架（未来实现） |
| `platform/PlluAsicTop.scala` | 注释骨架（未来实现） |

### 改动文件

| 文件 | 改动 |
|------|------|
| `soc/PlluTileTop.scala` → `soc/PlluSocCore.scala` | 类名 PlluTileTop → PlluSocCore，删除 3 个 axiLiteStub，暴露物理接口，DRAM 裸信号 → DramPort，连接 SD/SPI 控制器物理端口，GbE 改为暴露 AxiLite 接口 |
| `GenerateVerilog.scala` | `PlluTileTop(PlluConfig.sim)` → `PlluSimTop(PlluConfig.sim)` |
| `test/cocotb_tests/Makefile` | TOPLEVEL 是命令行参数（`make TOPLEVEL=PlluSimTop`），Makefile 文件本身不含硬编码值，无需改文件内容 |
| `test/cocotb_tests/test_tile_top.py` | 重命名为 `test_sim_top.py`，更新层次路径（详见测试策略） |

### 清理

| 文件 | 操作 |
|------|------|
| `rtl/gen/PlluTileTop.v` | 删除旧生成文件（将由 PlluSimTop.v 替代） |

### 不变文件

- 所有计算单元（Sequencer / MacArray / VecAlu / LutUnit / ReduceUnit / FeedbackMux）
- L1Sram / L2Sram / MeshInterconnect / BarrierTree
- 所有外设控制器实现（UartCtrl / SdController / SpiFlashCtrl 等）
- CDC 组件（pllu/cdc/）
- Python 仿真器和 pytest 测试（sim/）
- 硬件规格文档
- BMC 形式验证文件（*.sby）和 GenerateVerilogFormal.scala
- LiteDramBlackBox.scala / LiteEthBlackBox.scala（保留但不实例化）

## 测试策略

### cocotb 测试迁移

**模块名变化：**
- Makefile `TOPLEVEL` 从 `PlluTileTop` 改为 `PlluSimTop`
- 测试文件从 `test_tile_top.py` 重命名为 `test_sim_top.py`

**信号路径变化：**
- PlluSimTop 的直接 IO 端口（uartTx/led/gpioOut/dramReq 等）：路径不变，仍为 `dut.io_uartTx` 等
- 内部层次路径（访问 SocCore 内部模块）：需要增加一层 `socCore`
  - `dut.riscvSram_1.mem0` → `dut.socCore.riscvSram_1.mem0`
  - `dut.plluCluster_1.pllus_0.seq.iram` → `dut.socCore.plluCluster_1.pllus_0.seq.iram`
  - 其他内部层次路径类似

**功能行为**：完全不变。

### BMC 形式验证

不受影响。所有 11 个 .sby 文件验证的是内部模块（SeqLoopStack/MsgFifo/AsyncFifo/L1Sram 等），不依赖顶层。GenerateVerilogFormal.scala 也不生成顶层模块。

## 验收标准

1. `sbt run`（Verilog 生成）成功，输出 `PlluSimTop.v`
2. 全量 cocotb 测试 PASS
3. BMC 形式验证不受影响
4. PlluSimTop 对外暴露的 IO 端口与当前 PlluTileTop 完全一致（端口名、位宽、方向、时序行为）

## 未来扩展路径

**FPGA 上板（Phase 2）：**
- 实现 PlluFpgaTop，接入时钟 IP（MMCM/PLL）、DDR4 MIG IP、UART 引脚
- DramPort 上游接 MIG IP 的 native/AXI 接口（需适配层，因 DramPort 是 128-bit 而 MIG 可能是其他位宽）
- GbE 的 AxiLite 接口接 LiteEth 或 Vivado AXI Ethernet IP
- SD/SPI 视板卡原理图决定是否连接 PL 引脚或走 PS
- 写 XDC 约束
- SocCore 不改

**ASIC 流片（远期）：**
- 实现 PlluAsicTop，接入 pad ring、PLL、DDR PHY、DFT/JTAG
- DramPort 改为真正的 DFI 或 PHY 原生接口（在 AsicTop 适配层处理）
- 集成 LiteDramBlackBox 或替换为 ASIC DDR PHY
- SocCore 不改
