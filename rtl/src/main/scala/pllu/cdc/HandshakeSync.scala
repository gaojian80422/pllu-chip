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

  val ackSync = Sync2FF()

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

  val dstAck = RegInit(False)
  ackSync.io.din := dstAck

  val dstDataReg = Reg(Bits(dataWidth bits)) init(0)

  when(reqSync.io.dout && ~dstAck) {
    // WARNING: srcHold 是源域寄存器，单时钟域验证可直接采样。
    // 双时钟集成时 req 稳定保证数据已稳定。
    dstDataReg := srcHold
    dstAck := True
  }.elsewhen(dstAck && io.dstReady) {
    dstAck := False
  }

  io.dstValid := dstAck
  io.dstData  := dstDataReg
}
