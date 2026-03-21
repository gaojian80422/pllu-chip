package pllu.soc

import spinal.core._

/** DMA请求仲裁器：Round-robin合并N个PLLU的DMA请求到单个DmaController
  *
  * 接收N个PLLU各自的DMA请求信号（与Sequencer DmaInterface匹配），
  * 通过round-robin策略仲裁后输出单路请求到DmaController；
  * 同时将DmaController返回的done信号路由给正确的PLLU。
  *
  * Round-robin逻辑（last-writer-wins）：
  *   从后往前遍历，让最接近rrPtr的请求者最后赋值获胜。
  *   DMA完成(outDone上升沿)时rrPtr前进到下一个PLLU。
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
  io.outReq     := anyReq
  io.outReq2d   := io.plluReq2d(selId)
  io.outSrcOfs  := io.plluSrcOfs(selId)
  io.outDstAddr := io.plluDstAddr(selId)
  io.outLen     := io.plluLen(selId)
  io.outBaseSel := io.plluBaseSel(selId)
  io.outDir     := io.plluDir(selId)
  io.outDst2d   := io.plluDst2d(selId)
  io.outImm2d   := io.plluImm2d(selId)
  io.outPlluId  := selId

  // ===========================================================================
  // done信号路由：根据selId将outDone路由给对应PLLU
  // 使用锁存的winId（防止done期间selId发生变化）
  // ===========================================================================
  val winId = Reg(UInt(arbBits bits)) init(0)

  // 检测outDone上升沿
  val outDonePrev = RegNext(io.outDone) init(False)
  val outDoneRise = io.outDone && !outDonePrev

  // 当有请求时锁存当前仲裁获胜者
  when(anyReq && !io.outDone) {
    winId := selId
  }

  // done路由
  for (i <- 0 until numPllus) {
    io.plluDone(i) := io.outDone && (winId === U(i, arbBits bits))
  }

  // ===========================================================================
  // Round-Robin指针更新：outDone上升沿时前进到下一个PLLU
  // ===========================================================================
  when(outDoneRise) {
    // 用arbBits+1位宽计算nextPtr，避免numPllus=2^arbBits时截断溢出
    val nextPtrWide = (winId.resize(arbBits + 1) + U(1, arbBits + 1 bits))
    // 如果超出numPllus范围，回到0（numPllus不是2的幂时也正确）
    when(nextPtrWide >= U(numPllus, arbBits + 1 bits)) {
      rrPtr := U(0, arbBits bits)
    } otherwise {
      rrPtr := nextPtrWide.resize(arbBits)
    }
  }
}
