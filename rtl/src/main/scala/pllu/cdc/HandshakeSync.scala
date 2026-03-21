package pllu.cdc

import spinal.core._

/** 4 相握手跨域传输：可靠传输多 bit 数据
  *
  * 协议: req(src) → ack(dst) → deassert req → deassert ack
  * 延迟: ~8 个慢时钟周期/次传输
  * 用于: AXI 桥控制信号（Sub4）
  *
  * WARNING: 单时钟域验证。双时钟集成时需用 ClockingArea 分隔。
  */
case class HandshakeSync(dataWidth: Int = 8) extends Component {
  val io = new Bundle {
    val srcValid = in  Bool()
    val srcReady = out Bool()
    val srcData  = in  Bits(dataWidth bits)
    val dstValid = out Bool()
    val dstReady = in  Bool()
    val dstData  = out Bits(dataWidth bits)
  }

  val srcReq  = RegInit(False)
  val srcHold = Reg(Bits(dataWidth bits)) init(0)
  srcHold.addTag(crossClockDomain)  // srcHold 被目标域采样，标记跨域

  val ackSync = Sync2FF()
  ackSync.io.din.addTag(crossClockDomain)  // dstAck → ackSync 跨域输入

  val srcIdle = ~srcReq & ~ackSync.io.dout
  io.srcReady := srcIdle

  when(srcIdle && io.srcValid) {
    srcReq  := True
    srcHold := io.srcData
  }.elsewhen(srcReq && ackSync.io.dout) {
    srcReq := False
  }

  val reqSync = Sync2FF()
  reqSync.io.din := srcReq
  reqSync.io.din.addTag(crossClockDomain)  // srcReq → reqSync 跨域输入

  val dstAck = RegInit(False)
  ackSync.io.din := dstAck

  val dstDataReg = Reg(Bits(dataWidth bits)) init(0)
  dstDataReg.addTag(crossClockDomain)  // 跨域数据捕获寄存器

  when(reqSync.io.dout && ~dstAck) {
    // srcHold 是源域寄存器，跨域采样。
    // req 经过 2FF 同步后数据已稳定（4 相握手协议保证）。
    dstDataReg := srcHold
    dstAck := True
  }.elsewhen(dstAck && io.dstReady) {
    dstAck := False
  }

  io.dstValid := dstAck
  io.dstData  := dstDataReg
}
