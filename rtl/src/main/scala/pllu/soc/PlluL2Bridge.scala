package pllu.soc

import spinal.core._

/** PLLU-L2桥接器：Round-robin仲裁N个PLLU的L2直接访问请求到单个L2 plluPort
  *
  * 接收N个PLLU各自的L2请求信号（req/wr/addr/wrData），
  * 通过round-robin策略仲裁后输出单路请求到L2 SRAM的plluPort；
  * 同时将L2返回的grant信号和rdData路由给正确的PLLU。
  *
  * Round-robin逻辑（last-writer-wins，与DmaRequestArbiter一致）：
  *   从后往前遍历，让最接近rrPtr的请求者最后赋值获胜。
  *   grant上升沿时rrPtr前进到下一个PLLU。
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

  // ===========================================================================
  // Round-Robin指针
  // ===========================================================================
  val rrPtr = Reg(UInt(arbBits bits)) init(0)

  // 当前选中的PLLU ID（组合逻辑）
  val selId = UInt(arbBits bits)
  selId := U(0, arbBits bits)  // 默认值

  // last-writer-wins：从后往前遍历，最接近rrPtr的请求者最后赋值获胜
  for (i <- (numPllus - 1) to 0 by -1) {
    val idx = ((rrPtr +^ U(i, arbBits + 1 bits)).resize(arbBits + 1) % U(numPllus, arbBits + 1 bits)).resize(arbBits)
    when(io.plluReq(idx)) {
      selId := idx
    }
  }

  // 是否有任何请求
  val anyReq = io.plluReq.reduce(_ || _)

  // ===========================================================================
  // 输出信号（组合逻辑多路选择）
  // ===========================================================================
  io.l2Req    := anyReq
  io.l2Wr     := io.plluWr(selId)
  io.l2Addr   := io.plluAddr(selId)
  io.l2WrData := io.plluWrData(selId)

  // ===========================================================================
  // grant和rdData路由：根据winId将grant和rdData路由给对应PLLU
  // 使用锁存的winId（防止grant期间selId发生变化）
  // ===========================================================================
  val winId = Reg(UInt(arbBits bits)) init(0)

  // 检测grant上升沿
  val grantPrev = RegNext(io.l2Grant) init(False)
  val grantRise = io.l2Grant && !grantPrev

  // 当有请求时锁存当前仲裁获胜者
  when(anyReq && !io.l2Grant) {
    winId := selId
  }

  // grant路由
  for (i <- 0 until numPllus) {
    io.plluGrant(i) := io.l2Grant && (winId === U(i, arbBits bits))
  }

  // rdData广播给所有PLLU（只有获得grant的PLLU会使用）
  for (i <- 0 until numPllus) {
    io.plluRdData(i) := io.l2RdData
  }

  // ===========================================================================
  // Round-Robin指针更新：grant上升沿时前进到下一个PLLU
  // ===========================================================================
  when(grantRise) {
    val nextPtrWide = (winId.resize(arbBits + 1) + U(1, arbBits + 1 bits))
    when(nextPtrWide >= U(numPllus, arbBits + 1 bits)) {
      rrPtr := U(0, arbBits bits)
    } otherwise {
      rrPtr := nextPtrWide.resize(arbBits)
    }
  }
}
