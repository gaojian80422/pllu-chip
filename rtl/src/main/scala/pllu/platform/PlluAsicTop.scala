package pllu.platform

import spinal.core._
import spinal.lib.bus.amba4.axilite._
import pllu.PlluConfig
import pllu.soc._
import pllu.soc.AxiStubs

/** ASIC 平台顶层 — 骨架实现
  *
  * 芯片级顶层, 负责:
  *   - 外部 PLL 提供的多时钟域接收
  *   - 2FF 复位同步器 (每时钟域独立)
  *   - PlluSocCore 例化 (asic配置: 64 PLLUs, 8×8 mesh)
  *   - UART 直连
  *   - LPDDR5 接口声明 (placeholder)
  *
  * TODO (流片前):
  *   - Pad ring (IO cell 例化)
  *   - DFT: scan chain, JTAG, BIST
  *   - 电源域 (core/io/always-on)
  *   - LPDDR5 PHY 适配 (DFI 接口)
  *   - 以太网 PHY 适配 (RGMII/SGMII)
  *   - 上电时序 (POR)
  */
case class PlluAsicTop(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    // 时钟: 外部 PLL 提供
    val clk_core = in  Bool()   // 500MHz 核心时钟
    val clk_io   = in  Bool()   // 125MHz IO时钟
    val clk_dram = in  Bool()   // 800MHz DRAM时钟 (预留)
    val rst_n    = in  Bool()   // 全局异步复位 (低有效)

    // LPDDR5 接口 (placeholder, 后续细化为 DFI 信号)
    val dram     = out Bits(128 bits)

    // UART
    val uart_tx  = out Bool()
    val uart_rx  = in  Bool()

    // LED (测试用, ASIC可能映射到GPIO)
    val led      = out Bits(3 bits)

    // GPIO
    val gpio_in  = in  Bits(8 bits)
    val gpio_out = out Bits(8 bits)
  }

  // =========================================================================
  // 1. 核心时钟域: clk_core + 异步复位 (用于2FF同步器)
  // =========================================================================
  val asyncClockDomain = ClockDomain(
    clock = io.clk_core,
    reset = !io.rst_n,
    config = ClockDomainConfig(
      clockEdge = RISING,
      resetKind = ASYNC,
      resetActiveLevel = HIGH
    )
  )

  // 2FF 复位同步器
  val syncResetArea = new ClockingArea(asyncClockDomain) {
    val syncReset_0 = RegNext(False) init(True)
    val syncReset_1 = RegNext(syncReset_0) init(True)
  }

  // 同步复位域: 使用 syncReset_1 实现安全的同步复位释放
  val coreClockDomain = ClockDomain(
    clock = io.clk_core,
    reset = syncResetArea.syncReset_1,
    config = ClockDomainConfig(
      clockEdge = RISING,
      resetKind = SYNC,
      resetActiveLevel = HIGH
    )
  )

  val coreArea = new ClockingArea(coreClockDomain) {

    // =========================================================================
    // 2. PlluSocCore 例化
    // =========================================================================
    val socCore = PlluSocCore(cfg)

    // clk_io 域
    socCore.io.clk_io  := io.clk_io
    socCore.io.rst_io_n := !syncResetArea.syncReset_1
    // 测试 hook tie-off (生产 ASIC 不使用)
    socCore.io.testBarrierReset := False

    // =========================================================================
    // 3. DRAM 端口 — placeholder (需要 LPDDR5 PHY 适配)
    // =========================================================================
    // TODO: 接入 LPDDR5 PHY (4 通道)
    for (ch <- 0 until cfg.numDmaChannels) {
      socCore.io.dram4(ch).rdData := B(0, 128 bits)
      socCore.io.dram4(ch).grant  := False
    }
    // DRAM 输出: 暂时只输出通道 0 写数据 (占位)
    io.dram := socCore.io.dram4(0).wrData

    // =========================================================================
    // 4. RISC-V DRAM AXI — DECERR stub (TODO: 接入LPDDR5控制器后删除)
    // =========================================================================
    // DRAM AXI stub: 立即返回DECERR, 防止RISC-V访问挂死
    socCore.io.rvDramAxi.aw.ready := True
    socCore.io.rvDramAxi.w.ready  := True

    // B通道: AW握手后立即返回DECERR
    val dramBPending = RegInit(False)
    when(socCore.io.rvDramAxi.aw.fire) { dramBPending := True }
    when(socCore.io.rvDramAxi.b.fire) { dramBPending := False }
    socCore.io.rvDramAxi.b.valid := dramBPending
    socCore.io.rvDramAxi.b.payload.resp := B"10"  // DECERR

    // R通道: AR握手后立即返回DECERR
    val dramRPending = RegInit(False)
    when(socCore.io.rvDramAxi.ar.fire) { dramRPending := True }
    when(socCore.io.rvDramAxi.r.fire) { dramRPending := False }
    socCore.io.rvDramAxi.ar.ready := !dramRPending
    socCore.io.rvDramAxi.r.valid  := dramRPending
    socCore.io.rvDramAxi.r.payload.data := 0
    socCore.io.rvDramAxi.r.payload.resp := B"10"  // DECERR

    // =========================================================================
    // 5. UART 直连
    // =========================================================================
    io.uart_tx := socCore.io.uartTx
    socCore.io.uartRx := io.uart_rx

    // =========================================================================
    // 6. LED / GPIO
    // =========================================================================
    io.led := socCore.io.led
    io.gpio_out := socCore.io.gpioOut
    socCore.io.gpioIn := io.gpio_in

    // =========================================================================
    // 7. GbE stub (ASIC上后续接 LiteEth)
    // =========================================================================
    AxiStubs.gbeAxiStub(socCore.io.gbe_axi)
    socCore.io.gbe_irq_rx := False
    socCore.io.gbe_irq_tx := False

    // =========================================================================
    // 8. SPI stub
    // =========================================================================
    socCore.io.spi.miso := False
  }

}
