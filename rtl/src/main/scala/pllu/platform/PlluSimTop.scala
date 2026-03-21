package pllu.platform

import spinal.core._
import spinal.lib.bus.amba4.axilite._
import pllu.PlluConfig
import pllu.soc._

/** 仿真平台顶层 -- 包裹 PlluSocCore，提供 stub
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
