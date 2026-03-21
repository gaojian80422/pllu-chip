package pllu.soc

import spinal.core._

/** PLLU-L2桥接器：Round-robin仲裁N个PLLU的L2直接访问请求到单个L2 plluPort
  *
  * 使用 RoundRobinArbiter 实现公平仲裁，
  * 本模块只负责数据信号的多路选择和 grant/rdData 路由。
  */
case class PlluL2Bridge(numPllus: Int = 4) extends Component {
  require(numPllus >= 2, "numPllus must be >= 2")

  val arbBits = log2Up(numPllus)

  val io = new Bundle {
    // N个PLLU的L2请求输入
    val plluReq    = in  Vec(Bool(), numPllus)
    val plluWr     = in  Vec(Bool(), numPllus)
    val plluAddr   = in  Vec(UInt(23 bits), numPllus)
    val plluWrData = in  Vec(Bits(128 bits), numPllus)
    val plluRdData = out Vec(Bits(128 bits), numPllus)
    val plluGrant  = out Vec(Bool(), numPllus)

    // 单一L2 plluPort
    val l2Req    = out Bool()
    val l2Wr     = out Bool()
    val l2Addr   = out UInt(23 bits)
    val l2WrData = out Bits(128 bits)
    val l2RdData = in  Bits(128 bits)
    val l2Grant  = in  Bool()
  }

  // 仲裁核心
  val arb = RoundRobinArbiter(numPllus)
  arb.io.req  := io.plluReq

  // 输出信号（组合逻辑多路选择）
  io.l2Req    := arb.io.anyReq
  io.l2Wr     := io.plluWr(arb.io.selId)
  io.l2Addr   := io.plluAddr(arb.io.selId)
  io.l2WrData := io.plluWrData(arb.io.selId)

  // 读 grant 延迟一拍（等待 readSync 数据），写 grant 立即
  val readGrantPending = Reg(Bool()) init False
  val readWinIdReg     = Reg(UInt(arbBits bits))

  // 判断当前 grant 是否为写操作
  val isWriteReq = io.plluWr(arb.io.selId)

  when(io.l2Grant && !isWriteReq) {
    readGrantPending := True
    readWinIdReg     := arb.io.winId
  }
  when(readGrantPending) {
    readGrantPending := False  // 只持续 1 周期
  }

  // 仲裁器 done: 写立即，读延迟
  val isWriteGrant = io.l2Grant && isWriteReq
  arb.io.done := isWriteGrant || readGrantPending

  // grant 路由到各 PLLU
  for (i <- 0 until numPllus) {
    io.plluGrant(i) := (readGrantPending && readWinIdReg === U(i, arbBits bits)) ||
                        (isWriteGrant && arb.io.winId === U(i, arbBits bits))
  }

  // rdData广播给所有PLLU（只有获得grant的PLLU会使用）
  for (i <- 0 until numPllus) {
    io.plluRdData(i) := io.l2RdData
  }
}
