package pllu.soc

import spinal.core._

/** DMA请求仲裁器：Round-robin合并N个PLLU的DMA请求到单个DmaController
  *
  * 使用 RoundRobinArbiter 实现公平仲裁，
  * 本模块只负责数据信号的多路选择和 done 信号路由。
  */
case class DmaRequestArbiter(numPllus: Int = 4) extends Component {
  require(numPllus >= 2, "numPllus must be >= 2")

  val arbBits = log2Up(numPllus)

  val io = new Bundle {
    // N个PLLU的DMA请求输入
    val plluReq     = in  Vec(Bool(), numPllus)
    val plluReq2d   = in  Vec(Bool(), numPllus)
    val plluSrcOfs  = in  Vec(UInt(16 bits), numPllus)
    val plluDstAddr = in  Vec(UInt(16 bits), numPllus)
    val plluLen     = in  Vec(UInt(10 bits), numPllus)
    val plluBaseSel = in  Vec(UInt(2 bits), numPllus)
    val plluDir     = in  Vec(UInt(2 bits), numPllus)
    val plluDst2d   = in  Vec(UInt(16 bits), numPllus)
    val plluImm2d   = in  Vec(UInt(14 bits), numPllus)

    // 仲裁后输出的单路请求（送往DmaController）
    val outReq     = out Bool()
    val outReq2d   = out Bool()
    val outSrcOfs  = out UInt(16 bits)
    val outDstAddr = out UInt(16 bits)
    val outLen     = out UInt(10 bits)
    val outBaseSel = out UInt(2 bits)
    val outDir     = out UInt(2 bits)
    val outDst2d   = out UInt(16 bits)
    val outImm2d   = out UInt(14 bits)
    val outPlluId  = out UInt(arbBits bits)

    // 完成信号：来自DmaController，路由到正确的PLLU
    val outDone    = in  Bool()                 // 来自DmaController.done
    val plluDone   = out Vec(Bool(), numPllus)  // 路由到各PLLU
  }

  // 仲裁核心
  val arb = RoundRobinArbiter(numPllus)
  arb.io.req  := io.plluReq
  arb.io.done := io.outDone

  // 输出信号（组合逻辑多路选择）
  io.outReq     := arb.io.anyReq
  io.outReq2d   := io.plluReq2d(arb.io.selId)
  io.outSrcOfs  := io.plluSrcOfs(arb.io.selId)
  io.outDstAddr := io.plluDstAddr(arb.io.selId)
  io.outLen     := io.plluLen(arb.io.selId)
  io.outBaseSel := io.plluBaseSel(arb.io.selId)
  io.outDir     := io.plluDir(arb.io.selId)
  io.outDst2d   := io.plluDst2d(arb.io.selId)
  io.outImm2d   := io.plluImm2d(arb.io.selId)
  io.outPlluId  := arb.io.selId

  // done路由
  for (i <- 0 until numPllus) {
    io.plluDone(i) := io.outDone && (arb.io.winId === U(i, arbBits bits))
  }
}
