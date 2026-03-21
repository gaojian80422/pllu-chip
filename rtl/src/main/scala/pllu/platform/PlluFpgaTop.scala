package pllu.platform

import spinal.core._
import spinal.lib.bus.amba4.axilite._
import pllu.PlluConfig
import pllu.soc._

/** FPGA PLL BlackBox — 外部 IP (Vivado MMCM/PLL) 的 SpinalHDL 封装
  *
  * 输入 200MHz 参考时钟，输出 clk_core (100MHz FPGA验证用)。
  * 单时钟域简化版: 仅输出 clk_core, 其余时钟留待后续 DDR4 MIG 接入时扩展。
  */
class FpgaPll extends BlackBox {
  val io = new Bundle {
    val clk_in   = in  Bool()
    val rst_n    = in  Bool()
    val clk_core = out Bool()   // 100MHz 核心时钟
    val clk_io   = out Bool()   // 125MHz IO时钟 (暂与clk_core同源)
    val clk_dram = out Bool()   // 800MHz DRAM时钟 (暂未使用)
    val locked   = out Bool()   // PLL锁定指示
  }
  noIoPrefix()
}

/** FPGA 平台顶层 — 单时钟域简化版
  *
  * 功能:
  *   - FpgaPll 例化 (200MHz → 100MHz)
  *   - 2FF 复位同步器 (locked && rst_n → 同步复位)
  *   - PlluSocCore 例化 (fpga配置: 8 PLLUs, 2×4 mesh, iramDepth=128)
  *   - UART 直连 (clk_core 域, 波特率基于 100MHz)
  *   - LED 状态指示
  *   - DDR4 接口声明但不例化 (需要 MIG IP)
  *   - GbE/SD/SPI stub
  *
  * 约束:
  *   - 所有逻辑跑在 clk_core 域 (FPGA功能验证)
  *   - UART 波特率分频基于 clk_core (100MHz / 868 ≈ 115200)
  */
case class PlluFpgaTop(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    val clk_200m = in  Bool()     // 板载 200MHz 差分时钟 (IBUFDS 外部处理)
    val rst_n    = in  Bool()     // 板载复位按键 (低有效)
    val uart_tx  = out Bool()     // UART 发送
    val uart_rx  = in  Bool()     // UART 接收
    val led      = out Bits(8 bits) // 板载 LED
  }

  // =========================================================================
  // 1. PLL 例化
  // =========================================================================
  val fpgaPll = new FpgaPll
  fpgaPll.io.clk_in := io.clk_200m
  fpgaPll.io.rst_n  := io.rst_n

  val clkCore = fpgaPll.io.clk_core
  val pllLocked = fpgaPll.io.locked

  // =========================================================================
  // 2. 复位同步器 (2FF)
  // =========================================================================
  // 异步复位条件: rst_n=0 或 PLL未锁定
  // 同步释放: 用 clk_core 域的 2FF 同步器
  val resetRaw = !io.rst_n || !pllLocked

  // 2FF 复位同步器 (SpinalHDL BufferCC)
  val coreClockDomain = ClockDomain(
    clock = clkCore,
    reset = resetRaw,
    config = ClockDomainConfig(
      clockEdge = RISING,
      resetKind = ASYNC,
      resetActiveLevel = HIGH
    )
  )

  // 内部使用同步复位域
  val coreArea = new ClockingArea(coreClockDomain) {
    // 2FF 同步器: 将异步复位同步到 clk_core 域
    val syncReset_0 = RegNext(False) init(True)
    val syncReset_1 = RegNext(syncReset_0) init(True)

    // =========================================================================
    // 3. PlluSocCore 例化
    // =========================================================================
    val socCore = PlluSocCore(cfg)

    // clk_io: 简化版使用同一时钟
    socCore.io.clk_io  := clkCore
    socCore.io.rst_io_n := !syncReset_1

    // =========================================================================
    // 4. LiteDRAM BlackBox (RISC-V DRAM 访问)
    // =========================================================================
    val litedram = LiteDramBlackBox()

    // rvDramAxi → LiteDRAM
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

    // =========================================================================
    // 5. DRAM 端口 — 暂 stub (FPGA 上需要 MIG IP 适配 DDR4)
    // =========================================================================
    // TODO: 接入 DDR4 MIG IP
    socCore.io.dram.rdData := B(0, 128 bits)
    socCore.io.dram.grant  := False

    // =========================================================================
    // 6. UART 直连
    // =========================================================================
    io.uart_tx := socCore.io.uartTx
    socCore.io.uartRx := io.uart_rx

    // =========================================================================
    // 7. LED
    // =========================================================================
    // led[2:0] = SocCore LED, led[3] = PLL locked, led[7:4] = 0
    io.led := B(0, 4 bits) ## pllLocked.asBits ## socCore.io.led

    // =========================================================================
    // 8. GPIO stub (FPGA 板卡无通用GPIO, tie-off)
    // =========================================================================
    socCore.io.gpioIn := B(0, 8 bits)

    // =========================================================================
    // 9. GbE stub
    // =========================================================================
    gbeAxiStub(socCore.io.gbe_axi)
    socCore.io.gbe_irq_rx := False
    socCore.io.gbe_irq_tx := False

    // =========================================================================
    // 10. SD stub
    // =========================================================================
    socCore.io.sd.cmdIn   := False
    socCore.io.sd.datIn   := B"4'0"
    socCore.io.sd.cardDet := False

    // =========================================================================
    // 11. SPI stub
    // =========================================================================
    socCore.io.spi.miso := False
  }

  // =========================================================================
  // Stub 辅助函数 (与 PlluSimTop 一致)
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
