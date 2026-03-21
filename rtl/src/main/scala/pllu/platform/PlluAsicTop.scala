package pllu.platform

import spinal.core._
import spinal.lib.bus.amba4.axilite._
import pllu.PlluConfig
import pllu.soc._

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
  // 1. 核心时钟域: clk_core + 同步复位
  // =========================================================================
  val coreClockDomain = ClockDomain(
    clock = io.clk_core,
    reset = !io.rst_n,
    config = ClockDomainConfig(
      clockEdge = RISING,
      resetKind = ASYNC,
      resetActiveLevel = HIGH
    )
  )

  val coreArea = new ClockingArea(coreClockDomain) {
    // 2FF 复位同步器
    val syncReset_0 = RegNext(False) init(True)
    val syncReset_1 = RegNext(syncReset_0) init(True)

    // =========================================================================
    // 2. PlluSocCore 例化
    // =========================================================================
    val socCore = PlluSocCore(cfg)

    // clk_io 域
    socCore.io.clk_io  := io.clk_io
    socCore.io.rst_io_n := io.rst_n

    // =========================================================================
    // 3. DRAM 端口 — placeholder (需要 LPDDR5 PHY 适配)
    // =========================================================================
    // TODO: 接入 LPDDR5 PHY
    socCore.io.dram.rdData := B(0, 128 bits)
    socCore.io.dram.grant  := False
    // DRAM 输出: 暂时只输出写数据 (占位)
    io.dram := socCore.io.dram.wrData

    // =========================================================================
    // 4. RISC-V DRAM AXI — 暂 stub
    // =========================================================================
    // TODO: 接入 LPDDR5 控制器的 AXI slave 端口
    socCore.io.rvDramAxi.aw.ready := True
    socCore.io.rvDramAxi.w.ready  := True
    socCore.io.rvDramAxi.b.valid  := False
    socCore.io.rvDramAxi.b.payload.resp := 0
    socCore.io.rvDramAxi.ar.ready := True
    socCore.io.rvDramAxi.r.valid  := False
    socCore.io.rvDramAxi.r.payload.data := 0
    socCore.io.rvDramAxi.r.payload.resp := 0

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
    gbeAxiStub(socCore.io.gbe_axi)
    socCore.io.gbe_irq_rx := False
    socCore.io.gbe_irq_tx := False

    // =========================================================================
    // 8. SD stub (ASIC上后续接 pad ring)
    // =========================================================================
    socCore.io.sd.cmdIn   := False
    socCore.io.sd.datIn   := B"4'0"
    socCore.io.sd.cardDet := False

    // =========================================================================
    // 9. SPI stub
    // =========================================================================
    socCore.io.spi.miso := False
  }

  // =========================================================================
  // Stub 辅助函数
  // =========================================================================
  def gbeAxiStub(axi: AxiLite4): Unit = {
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
