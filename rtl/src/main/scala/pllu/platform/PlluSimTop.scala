package pllu.platform

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axilite._
import pllu.{PlluConfig, SimDram}
import pllu.soc._
import pllu.soc.AxiStubs

/** 仿真平台顶层 -- 包裹 PlluSocCore，提供 stub
  *
  * 两种模式由 cfg.numPllus 决定：
  *   - sim/modelSim (numPllus < 64): DRAM 端口引出到 IO (cocotb 外部驱动),
  *     RISC-V DRAM 用 LiteDramBlackBox。与原有行为完全兼容。
  *   - fullSim (numPllus >= 64): DMA 和 RISC-V DRAM 均由内部 SimDram 服务,
  *     不暴露 DRAM IO。cocotb 通过 Verilator 内部信号直接预加载权重。
  */
case class PlluSimTop(cfg: PlluConfig) extends Component {
  val useInternalDram = cfg.numPllus >= 64

  val io = new Bundle {
    // DRAM 外部接口 — 仅 sim/modelSim 配置暴露
    val dramReq    = ifGen(!useInternalDram)(out Bool())
    val dramWr     = ifGen(!useInternalDram)(out Bool())
    val dramAddr   = ifGen(!useInternalDram)(out UInt(32 bits))
    val dramWrData = ifGen(!useInternalDram)(out Bits(128 bits))
    val dramRdData = ifGen(!useInternalDram)(in  Bits(128 bits))
    val dramGrant  = ifGen(!useInternalDram)(in  Bool())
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
  val inReset = ClockDomain.current.readResetWire

  // clk_io: 仿真中直接用同一时钟
  socCore.io.clk_io   := ClockDomain.current.readClockWire
  socCore.io.rst_io_n := !ClockDomain.current.readResetWire

  if (useInternalDram) {
    // ── fullSim: SimDram 内部闭合 ──
    val simDram = SimDram(sizeBytes = 128L * 1024 * 1024)  // 128MB

    // DMA DRAM 端口
    simDram.io.dmaReq    := Mux(inReset, False, socCore.io.dram.req)
    simDram.io.dmaWr     := Mux(inReset, False, socCore.io.dram.wr)
    simDram.io.dmaAddr   := Mux(inReset, U(0, 32 bits), socCore.io.dram.addr)
    simDram.io.dmaWrData := Mux(inReset, B(0, 128 bits), socCore.io.dram.wrData)
    socCore.io.dram.rdData := simDram.io.dmaRdData
    socCore.io.dram.grant  := simDram.io.dmaGrant

    // RISC-V DRAM AXI — 直连
    simDram.io.rvAxi.aw << socCore.io.rvDramAxi.aw
    simDram.io.rvAxi.w  << socCore.io.rvDramAxi.w
    socCore.io.rvDramAxi.b << simDram.io.rvAxi.b
    simDram.io.rvAxi.ar << socCore.io.rvDramAxi.ar
    socCore.io.rvDramAxi.r << simDram.io.rvAxi.r

  } else {
    // ── sim/modelSim: 保留现有行为 ──
    val litedram = LiteDramBlackBox()

    litedram.io.axi_awvalid := socCore.io.rvDramAxi.aw.valid
    socCore.io.rvDramAxi.aw.ready := litedram.io.axi_awready
    litedram.io.axi_awaddr  := socCore.io.rvDramAxi.aw.payload.addr.asBits

    litedram.io.axi_wvalid  := socCore.io.rvDramAxi.w.valid
    socCore.io.rvDramAxi.w.ready := litedram.io.axi_wready
    litedram.io.axi_wdata   := socCore.io.rvDramAxi.w.payload.data
    litedram.io.axi_wstrb   := socCore.io.rvDramAxi.w.payload.strb

    socCore.io.rvDramAxi.b.valid        := litedram.io.axi_bvalid
    litedram.io.axi_bready              := socCore.io.rvDramAxi.b.ready
    socCore.io.rvDramAxi.b.payload.resp := 0

    litedram.io.axi_arvalid := socCore.io.rvDramAxi.ar.valid
    socCore.io.rvDramAxi.ar.ready := litedram.io.axi_arready
    litedram.io.axi_araddr  := socCore.io.rvDramAxi.ar.payload.addr.asBits

    socCore.io.rvDramAxi.r.valid        := litedram.io.axi_rvalid
    litedram.io.axi_rready              := socCore.io.rvDramAxi.r.ready
    socCore.io.rvDramAxi.r.payload.data := litedram.io.axi_rdata
    socCore.io.rvDramAxi.r.payload.resp := 0

    // DRAM 直通
    io.dramReq    := Mux(inReset, False, socCore.io.dram.req)
    io.dramWr     := Mux(inReset, False, socCore.io.dram.wr)
    io.dramAddr   := Mux(inReset, U(0, 32 bits), socCore.io.dram.addr)
    io.dramWrData := Mux(inReset, B(0, 128 bits), socCore.io.dram.wrData)
    socCore.io.dram.rdData := io.dramRdData
    socCore.io.dram.grant  := io.dramGrant
  }

  // UART 直通
  io.uartTx := Mux(inReset, True, socCore.io.uartTx)
  socCore.io.uartRx := io.uartRx

  // GPIO / LED 直通
  io.led := Mux(inReset, B(0, 3 bits), socCore.io.led)
  io.gpioOut := Mux(inReset, B(0, 8 bits), socCore.io.gpioOut)
  socCore.io.gpioIn := io.gpioIn

  // GbE stub
  AxiStubs.gbeAxiStub(socCore.io.gbe_axi)
  socCore.io.gbe_irq_rx := False
  socCore.io.gbe_irq_tx := False

  // SPI stub
  socCore.io.spi.miso := False
}
