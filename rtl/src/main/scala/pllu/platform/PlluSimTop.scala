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

    // 测试 hook: 外部脉冲 BarrierTree 复位 (cocotb 驱动多轮同步用)
    val barrierReset = in Bool()
  }

  // SoC 核心
  val socCore = PlluSocCore(cfg)
  val inReset = ClockDomain.current.readResetWire

  // clk_io: 仿真中直接用同一时钟
  socCore.io.clk_io   := ClockDomain.current.readClockWire
  socCore.io.rst_io_n := !ClockDomain.current.readResetWire

  // 测试 hook: barrierReset 直通 socCore (生产配置应 tie-off 到 False)
  socCore.io.testBarrierReset := io.barrierReset

  if (useInternalDram) {
    // ── fullSim: 4× SimDram 内部闭合 (各连 1 个 DMA 通道) ──
    val simDrams = (0 until cfg.numDmaChannels).map { ch =>
      val sd = SimDram(sizeBytes = 128L * 1024 * 1024)  // 128MB per chip
      sd.setName(s"simDram_$ch")
      // DMA DRAM 端口
      sd.io.dmaReq    := Mux(inReset, False, socCore.io.dram4(ch).req)
      sd.io.dmaWr     := Mux(inReset, False, socCore.io.dram4(ch).wr)
      sd.io.dmaAddr   := Mux(inReset, U(0, 32 bits), socCore.io.dram4(ch).addr)
      sd.io.dmaWrData := Mux(inReset, B(0, 128 bits), socCore.io.dram4(ch).wrData)
      socCore.io.dram4(ch).rdData := sd.io.dmaRdData
      socCore.io.dram4(ch).grant  := sd.io.dmaGrant
      sd
    }

    // RISC-V DRAM AXI — 连到 SimDram[0]（RISC-V 固件只需要 1 个 DRAM 通道）
    simDrams(0).io.rvAxi.aw << socCore.io.rvDramAxi.aw
    simDrams(0).io.rvAxi.w  << socCore.io.rvDramAxi.w
    socCore.io.rvDramAxi.b << simDrams(0).io.rvAxi.b
    simDrams(0).io.rvAxi.ar << socCore.io.rvDramAxi.ar
    socCore.io.rvDramAxi.r << simDrams(0).io.rvAxi.r
    // 其他 SimDram 的 rvAxi tie-off
    for (ch <- 1 until cfg.numDmaChannels) {
      simDrams(ch).io.rvAxi.aw.valid := False
      simDrams(ch).io.rvAxi.aw.payload.addr := U(0)
      simDrams(ch).io.rvAxi.aw.payload.prot := B(0)
      simDrams(ch).io.rvAxi.w.valid  := False
      simDrams(ch).io.rvAxi.w.payload.data := B(0)
      simDrams(ch).io.rvAxi.w.payload.strb := B(0)
      simDrams(ch).io.rvAxi.b.ready  := True
      simDrams(ch).io.rvAxi.ar.valid := False
      simDrams(ch).io.rvAxi.ar.payload.addr := U(0)
      simDrams(ch).io.rvAxi.ar.payload.prot := B(0)
      simDrams(ch).io.rvAxi.r.ready  := True
    }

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
