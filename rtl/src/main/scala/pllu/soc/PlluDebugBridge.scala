package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axilite._

/** PlluDebugBridge — 全地址空间透传代理（手写AXI状态机）
  *
  * 地址映射:
  *   addr[13:8] = pllu_id  (6-bit, 0-63)
  *   addr[7:0]  = reg_offset (8-bit, 0-255)
  *
  * 每个PLLU占256字节地址空间。
  * 调试总线接口: debugAddr / debugWrData / debugWrEn / debugRdData
  * 注意: 不使用 AxiLite4SlaveFactory，因为该模块是全地址透传代理。
  */
case class PlluDebugBridge(numPllus: Int = 64) extends Component {
  val addrWidth = log2Up(numPllus * 256)

  val io = new Bundle {
    val axi         = slave(AxiLite4(AxiLite4Config(addressWidth = addrWidth, dataWidth = 32)))
    val debugAddr   = out UInt(addrWidth bits)
    val debugWrData = out Bits(32 bits)
    val debugWrEn   = out Bool()
    val debugRdData = in  Bits(32 bits)
  }

  // ---------------------------------------------------------------------------
  // 写通道状态机: AW+W握手 → 转发到调试总线 → B响应
  // ---------------------------------------------------------------------------
  val bPending  = RegInit(False)
  val wrAddrReg = Reg(UInt(addrWidth bits)) init(0)
  val wrDataReg = Reg(Bits(32 bits)) init(0)
  val doWrite   = RegInit(False)  // 单周期写使能脉冲

  // doWrite默认清零（单周期脉冲）
  doWrite := False

  // AW和W同时有效且B响应未挂起时，接受写事务
  io.axi.aw.ready := io.axi.w.valid && !bPending
  io.axi.w.ready  := io.axi.aw.valid && !bPending

  io.axi.b.valid        := bPending
  io.axi.b.payload.resp := 0

  when(io.axi.aw.valid && io.axi.w.valid && !bPending) {
    wrAddrReg := io.axi.aw.payload.addr.resized
    wrDataReg := io.axi.w.payload.data
    doWrite   := True
    bPending  := True
  }
  when(io.axi.b.valid && io.axi.b.ready) {
    bPending := False
  }

  // ---------------------------------------------------------------------------
  // 读通道状态机: AR握手 → 发起调试读(1周期地址稳定) → 采样 → R响应
  //
  // 时序: AR握手 → rdAddrReg/rPending更新(+1cy) → debugRdData稳定(+1cy) →
  //        rData采样/rValid置位(+2cy) → master接收R响应
  // ---------------------------------------------------------------------------
  val rPending   = RegInit(False)   // AR已接受，等待调试数据
  val rValid     = RegInit(False)   // 数据已采样，可以响应master
  val rdAddrReg  = Reg(UInt(addrWidth bits)) init(0)
  val rData      = Reg(Bits(32 bits)) init(0)

  // AR只在两者都不忙时接受
  io.axi.ar.ready := !rPending && !rValid

  io.axi.r.valid        := rValid
  io.axi.r.payload.data := rData
  io.axi.r.payload.resp := 0

  when(io.axi.ar.valid && !rPending && !rValid) {
    rdAddrReg := io.axi.ar.payload.addr.resized
    rPending  := True
  }
  // rPending周期：debugAddr已经是rdAddrReg，外部模块已看到地址
  // 下一拍采样debugRdData并过渡到rValid
  when(rPending) {
    rData    := io.debugRdData   // 采样调试总线返回数据
    rPending := False
    rValid   := True
  }
  when(io.axi.r.valid && io.axi.r.ready) {
    rValid := False
  }

  // ---------------------------------------------------------------------------
  // 调试总线输出多路选择 (写优先，AXI Lite保证读写不同时发起)
  // ---------------------------------------------------------------------------
  io.debugWrEn := doWrite
  when(doWrite) {
    io.debugAddr   := wrAddrReg
    io.debugWrData := wrDataReg
  }.elsewhen(rPending) {
    // rPending周期：地址已稳定，外部调试模块采样地址并返回数据
    io.debugAddr   := rdAddrReg
    io.debugWrData := 0
  }.otherwise {
    io.debugAddr   := 0
    io.debugWrData := 0
  }
}
