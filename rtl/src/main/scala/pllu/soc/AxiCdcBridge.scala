package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axilite._

/** AxiCdcBridge — AXI Lite CDC跨域桥
  *
  * 桥接两个时钟域:
  *   - clk_core (500MHz): RISC-V / AXI主侧，使用组件默认时钟域
  *   - clk_io   (125MHz): IO外设侧，通过 io.clk_io / io.rst_io 输入
  *
  * 每个AXI Lite通道独立的Toggle-based req/ack CDC：
  *   AW (core→io): 地址 addressWidth bit
  *   W  (core→io): 数据32bit + strb 4bit = 36bit
  *   AR (core→io): 地址 addressWidth bit
  *   B  (io→core): resp 2bit
  *   R  (io→core): 数据32bit + resp 2bit = 34bit
  *
  * CDC协议(每通道):
  *   源域: 数据有效时捕获数据，toggle req
  *   目标域: 2FF同步检测req变化，捕获数据，toggle ack
  *   源域: 2FF同步检测ack变化，确认传输完成，准备下一次
  *
  * @param axiConfig AXI Lite配置，默认addressWidth=8, dataWidth=32
  */
case class AxiCdcBridge(axiConfig: AxiLite4Config = AxiLite4Config(8, 32)) extends Component {
  val io = new Bundle {
    val axiIn  = slave(AxiLite4(axiConfig))   // clk_core 时钟域
    val clk_io = in Bool()
    val rst_io = in Bool()
    val axiOut = master(AxiLite4(axiConfig))  // clk_io 时钟域
  }

  // IO时钟域定义
  val ioClockDomain = ClockDomain(
    clock  = io.clk_io,
    reset  = io.rst_io,
    config = ClockDomainConfig(resetActiveLevel = HIGH)
  )

  val addrW = axiConfig.addressWidth
  val dataW = axiConfig.dataWidth
  val strbW = dataW / 8

  // =========================================================================
  // AW通道: core → io (地址 addrW bit)
  // =========================================================================
  // core侧
  val awReqToggle = RegInit(False)
  val awDataHold  = Reg(Bits(addrW bits)) init(0)
  val awBusy      = RegInit(False)
  // ack同步器: io域toggle → core域 (2FF)
  val awAckSyn0   = Reg(Bool()) init(False)   addAttribute("ASYNC_REG", "TRUE")
  val awAckSyn1   = Reg(Bool()) init(False)   addAttribute("ASYNC_REG", "TRUE")
  val awAckLast   = RegInit(False)

  // io侧
  val awArea = new ClockingArea(ioClockDomain) {
    val ackToggle  = RegInit(False)
    val dataCapt   = Reg(Bits(addrW bits)) init(0)   // CDC捕获寄存器
    val valid      = RegInit(False)
    // req同步器: core域toggle → io域 (2FF)
    val reqSyn0    = Reg(Bool()) init(False)  addAttribute("ASYNC_REG", "TRUE")
    val reqSyn1    = Reg(Bool()) init(False)  addAttribute("ASYNC_REG", "TRUE")
    val reqLast    = RegInit(False)
  }

  // 标记跨域采样点（单bit同步器输入 + 多bit数据捕获寄存器）
  awAckSyn0.addTag(crossClockDomain)
  awArea.reqSyn0.addTag(crossClockDomain)
  awArea.dataCapt.addTag(crossClockDomain)  // core域数据 → io域捕获

  // 同步器连接（每周期采样）
  awAckSyn0  := awArea.ackToggle   // io域 → core域
  awAckSyn1  := awAckSyn0
  awArea.reqSyn0 := awReqToggle    // core域 → io域
  awArea.reqSyn1 := awArea.reqSyn0

  // core侧握手逻辑
  awAckLast := awAckSyn1
  io.axiIn.aw.ready := !awBusy
  when(!awBusy && io.axiIn.aw.valid) {
    awDataHold  := io.axiIn.aw.payload.addr.asBits.resize(addrW)
    awReqToggle := !awReqToggle
    awBusy      := True
  }
  when(awBusy && (awAckSyn1 =/= awAckLast)) {
    awBusy := False
  }

  // io侧握手逻辑
  awArea.reqLast := awArea.reqSyn1
  when(awArea.reqSyn1 =/= awArea.reqLast && !awArea.valid) {
    awArea.dataCapt  := awDataHold     // req稳定 → 数据已稳定
    awArea.ackToggle := !awArea.ackToggle
    awArea.valid     := True
  }
  when(awArea.valid && io.axiOut.aw.ready) {
    awArea.valid := False
  }

  io.axiOut.aw.valid        := awArea.valid
  io.axiOut.aw.payload.addr := awArea.dataCapt.asUInt.resize(addrW)
  io.axiOut.aw.payload.prot := 0

  // =========================================================================
  // W通道: core → io (data 32bit + strb 4bit = 36bit)
  // =========================================================================
  val wPackW = dataW + strbW   // 36 bit

  val wReqToggle  = RegInit(False)
  val wDataHold   = Reg(Bits(wPackW bits)) init(0)
  val wBusy       = RegInit(False)
  val wAckSyn0    = Reg(Bool()) init(False)  addAttribute("ASYNC_REG", "TRUE")
  val wAckSyn1    = Reg(Bool()) init(False)  addAttribute("ASYNC_REG", "TRUE")
  val wAckLast    = RegInit(False)

  val wArea = new ClockingArea(ioClockDomain) {
    val ackToggle  = RegInit(False)
    val dataCapt   = Reg(Bits(wPackW bits)) init(0)
    val valid      = RegInit(False)
    val reqSyn0    = Reg(Bool()) init(False)  addAttribute("ASYNC_REG", "TRUE")
    val reqSyn1    = Reg(Bool()) init(False)  addAttribute("ASYNC_REG", "TRUE")
    val reqLast    = RegInit(False)
  }

  wAckSyn0.addTag(crossClockDomain)
  wArea.reqSyn0.addTag(crossClockDomain)
  wArea.dataCapt.addTag(crossClockDomain)   // core域数据 → io域捕获

  wAckSyn0 := wArea.ackToggle
  wAckSyn1 := wAckSyn0
  wArea.reqSyn0 := wReqToggle
  wArea.reqSyn1 := wArea.reqSyn0

  wAckLast := wAckSyn1
  io.axiIn.w.ready := !wBusy
  when(!wBusy && io.axiIn.w.valid) {
    wDataHold   := io.axiIn.w.payload.strb ## io.axiIn.w.payload.data
    wReqToggle  := !wReqToggle
    wBusy       := True
  }
  when(wBusy && (wAckSyn1 =/= wAckLast)) {
    wBusy := False
  }

  wArea.reqLast := wArea.reqSyn1
  when(wArea.reqSyn1 =/= wArea.reqLast && !wArea.valid) {
    wArea.dataCapt  := wDataHold
    wArea.ackToggle := !wArea.ackToggle
    wArea.valid     := True
  }
  when(wArea.valid && io.axiOut.w.ready) {
    wArea.valid := False
  }

  io.axiOut.w.valid        := wArea.valid
  io.axiOut.w.payload.data := wArea.dataCapt(dataW - 1 downto 0)
  io.axiOut.w.payload.strb := wArea.dataCapt(wPackW - 1 downto dataW)

  // =========================================================================
  // AR通道: core → io (地址 addrW bit)
  // =========================================================================
  val arReqToggle = RegInit(False)
  val arDataHold  = Reg(Bits(addrW bits)) init(0)
  val arBusy      = RegInit(False)
  val arAckSyn0   = Reg(Bool()) init(False)  addAttribute("ASYNC_REG", "TRUE")
  val arAckSyn1   = Reg(Bool()) init(False)  addAttribute("ASYNC_REG", "TRUE")
  val arAckLast   = RegInit(False)

  val arArea = new ClockingArea(ioClockDomain) {
    val ackToggle  = RegInit(False)
    val dataCapt   = Reg(Bits(addrW bits)) init(0)
    val valid      = RegInit(False)
    val reqSyn0    = Reg(Bool()) init(False)  addAttribute("ASYNC_REG", "TRUE")
    val reqSyn1    = Reg(Bool()) init(False)  addAttribute("ASYNC_REG", "TRUE")
    val reqLast    = RegInit(False)
  }

  arAckSyn0.addTag(crossClockDomain)
  arArea.reqSyn0.addTag(crossClockDomain)
  arArea.dataCapt.addTag(crossClockDomain)  // core域数据 → io域捕获

  arAckSyn0 := arArea.ackToggle
  arAckSyn1 := arAckSyn0
  arArea.reqSyn0 := arReqToggle
  arArea.reqSyn1 := arArea.reqSyn0

  arAckLast := arAckSyn1
  io.axiIn.ar.ready := !arBusy
  when(!arBusy && io.axiIn.ar.valid) {
    arDataHold  := io.axiIn.ar.payload.addr.asBits.resize(addrW)
    arReqToggle := !arReqToggle
    arBusy      := True
  }
  when(arBusy && (arAckSyn1 =/= arAckLast)) {
    arBusy := False
  }

  arArea.reqLast := arArea.reqSyn1
  when(arArea.reqSyn1 =/= arArea.reqLast && !arArea.valid) {
    arArea.dataCapt  := arDataHold
    arArea.ackToggle := !arArea.ackToggle
    arArea.valid     := True
  }
  when(arArea.valid && io.axiOut.ar.ready) {
    arArea.valid := False
  }

  io.axiOut.ar.valid        := arArea.valid
  io.axiOut.ar.payload.addr := arArea.dataCapt.asUInt.resize(addrW)
  io.axiOut.ar.payload.prot := 0

  // =========================================================================
  // B通道: io → core (resp 2bit)
  // =========================================================================
  // io侧
  val bArea = new ClockingArea(ioClockDomain) {
    val reqToggle  = RegInit(False)
    val dataHold   = Reg(Bits(2 bits)) init(0)
    val busy       = RegInit(False)
    // ack同步器: core域 → io域
    val ackSyn0    = Reg(Bool()) init(False)  addAttribute("ASYNC_REG", "TRUE")
    val ackSyn1    = Reg(Bool()) init(False)  addAttribute("ASYNC_REG", "TRUE")
    val ackLast    = RegInit(False)
  }

  // core侧
  val bReqSyn0    = Reg(Bool()) init(False)  addAttribute("ASYNC_REG", "TRUE")
  val bReqSyn1    = Reg(Bool()) init(False)  addAttribute("ASYNC_REG", "TRUE")
  val bReqLast    = RegInit(False)
  val bDataCapt   = Reg(Bits(2 bits)) init(0)
  val bValid      = RegInit(False)
  val bAckToggle  = RegInit(False)

  bArea.ackSyn0.addTag(crossClockDomain)
  bReqSyn0.addTag(crossClockDomain)
  bDataCapt.addTag(crossClockDomain)         // io域数据 → core域捕获

  bArea.ackSyn0 := bAckToggle      // core域 → io域
  bArea.ackSyn1 := bArea.ackSyn0
  bReqSyn0      := bArea.reqToggle  // io域 → core域
  bReqSyn1      := bReqSyn0

  // io侧逻辑
  bArea.ackLast := bArea.ackSyn1
  io.axiOut.b.ready := !bArea.busy
  when(!bArea.busy && io.axiOut.b.valid) {
    bArea.dataHold   := io.axiOut.b.payload.resp
    bArea.reqToggle  := !bArea.reqToggle
    bArea.busy       := True
  }
  when(bArea.busy && (bArea.ackSyn1 =/= bArea.ackLast)) {
    bArea.busy := False
  }

  // core侧逻辑
  bReqLast := bReqSyn1
  when(bReqSyn1 =/= bReqLast && !bValid) {
    bDataCapt   := bArea.dataHold   // req稳定 → 数据已稳定
    bAckToggle  := !bAckToggle
    bValid      := True
  }
  when(bValid && io.axiIn.b.ready) {
    bValid := False
  }

  io.axiIn.b.valid        := bValid
  io.axiIn.b.payload.resp := bDataCapt

  // =========================================================================
  // R通道: io → core (data 32bit + resp 2bit = 34bit)
  // =========================================================================
  val rPackW = dataW + 2  // 34 bit

  val rArea = new ClockingArea(ioClockDomain) {
    val reqToggle  = RegInit(False)
    val dataHold   = Reg(Bits(rPackW bits)) init(0)
    val busy       = RegInit(False)
    // ack同步器: core域 → io域
    val ackSyn0    = Reg(Bool()) init(False)  addAttribute("ASYNC_REG", "TRUE")
    val ackSyn1    = Reg(Bool()) init(False)  addAttribute("ASYNC_REG", "TRUE")
    val ackLast    = RegInit(False)
  }

  val rReqSyn0    = Reg(Bool()) init(False)  addAttribute("ASYNC_REG", "TRUE")
  val rReqSyn1    = Reg(Bool()) init(False)  addAttribute("ASYNC_REG", "TRUE")
  val rReqLast    = RegInit(False)
  val rDataCapt   = Reg(Bits(rPackW bits)) init(0)
  val rValid      = RegInit(False)
  val rAckToggle  = RegInit(False)

  rArea.ackSyn0.addTag(crossClockDomain)
  rReqSyn0.addTag(crossClockDomain)
  rDataCapt.addTag(crossClockDomain)         // io域数据 → core域捕获

  rArea.ackSyn0 := rAckToggle
  rArea.ackSyn1 := rArea.ackSyn0
  rReqSyn0      := rArea.reqToggle
  rReqSyn1      := rReqSyn0

  // io侧逻辑
  rArea.ackLast := rArea.ackSyn1
  io.axiOut.r.ready := !rArea.busy
  when(!rArea.busy && io.axiOut.r.valid) {
    rArea.dataHold   := io.axiOut.r.payload.resp ## io.axiOut.r.payload.data
    rArea.reqToggle  := !rArea.reqToggle
    rArea.busy       := True
  }
  when(rArea.busy && (rArea.ackSyn1 =/= rArea.ackLast)) {
    rArea.busy := False
  }

  // core侧逻辑
  rReqLast := rReqSyn1
  when(rReqSyn1 =/= rReqLast && !rValid) {
    rDataCapt   := rArea.dataHold
    rAckToggle  := !rAckToggle
    rValid      := True
  }
  when(rValid && io.axiIn.r.ready) {
    rValid := False
  }

  io.axiIn.r.valid        := rValid
  io.axiIn.r.payload.data := rDataCapt(dataW - 1 downto 0)
  io.axiIn.r.payload.resp := rDataCapt(rPackW - 1 downto dataW)

  // =========================================================================
  // Formal验证约束 (TODO: 在formal流程中启用)
  // =========================================================================
  // 验证CDC数据在传输期间稳定
  // (awBusy期间awDataHold不应变化)
  // (wBusy期间wDataHold不应变化)
  // (arBusy期间arDataHold不应变化)
  // (bArea.busy期间bArea.dataHold不应变化)
  // (rArea.busy期间rArea.dataHold不应变化)
}
