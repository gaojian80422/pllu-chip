package pllu.soc

import spinal.core._

/** DMA请求仲裁器：Round-robin合并N个PLLU的DMA请求到单个DmaController
  *
  * 使用 RoundRobinArbiter 实现公平仲裁，
  * 本模块负责:
  *   1. 锁存各 PLLU 的 DMA 请求 (1-cycle 脉冲 → pending 寄存器)
  *   2. 数据信号的多路选择
  *   3. done 信号路由
  *
  * 重要: Sequencer 的 DMA_REQ 是 1-cycle 脉冲。如果多个 PLLU 同时发出
  * DMA_REQ, 只有仲裁获胜者被直接服务, 其他 PLLU 的请求和参数被锁存到
  * pending 寄存器, 等轮转到时再转发给 DmaController。
  */
case class DmaRequestArbiter(numPllus: Int = 4) extends Component {
  require(numPllus >= 2, "numPllus must be >= 2")

  val arbBits = log2Up(numPllus)

  val io = new Bundle {
    // N个PLLU的DMA请求输入
    val plluReq      = in  Vec(Bool(), numPllus)
    val plluReq2d    = in  Vec(Bool(), numPllus)
    val plluSrcOfs   = in  Vec(UInt(20 bits), numPllus)
    val plluDstAddr  = in  Vec(UInt(20 bits), numPllus)
    val plluLen      = in  Vec(UInt(10 bits), numPllus)
    val plluBaseSel  = in  Vec(UInt(2 bits), numPllus)
    val plluDir      = in  Vec(UInt(2 bits), numPllus)
    val plluDst2d    = in  Vec(UInt(16 bits), numPllus)
    val plluImm2d    = in  Vec(UInt(14 bits), numPllus)
    val plluBaseAddr = in  Vec(UInt(32 bits), numPllus)  // Per-PLLU base (based on baseSel)

    // 仲裁后输出的单路请求（送往DmaController）
    val outReq      = out Bool()
    val outReq2d    = out Bool()
    val outSrcOfs   = out UInt(20 bits)
    val outDstAddr  = out UInt(20 bits)
    val outLen      = out UInt(10 bits)
    val outBaseSel  = out UInt(2 bits)
    val outDir      = out UInt(2 bits)
    val outDst2d    = out UInt(16 bits)
    val outImm2d    = out UInt(14 bits)
    val outPlluId   = out UInt(arbBits bits)
    val outBaseAddr = out UInt(32 bits)

    // 完成信号：来自DmaController，路由到正确的PLLU
    val outDone    = in  Bool()                 // 来自DmaController.done
    val plluDone   = out Vec(Bool(), numPllus)  // 路由到各PLLU
  }

  // =========================================================================
  // Pending 寄存器: 锁存未被服务的 DMA 请求 + 参数
  // =========================================================================
  val pendingReq      = Vec(Reg(Bool()) init(False), numPllus)
  val pendingReq2d    = Vec(Reg(Bool()) init(False), numPllus)
  val pendingSrcOfs   = Vec(Reg(UInt(20 bits)) init(0), numPllus)
  val pendingDstAddr  = Vec(Reg(UInt(20 bits)) init(0), numPllus)
  val pendingLen      = Vec(Reg(UInt(10 bits)) init(0), numPllus)
  val pendingBaseSel  = Vec(Reg(UInt(2 bits)) init(0), numPllus)
  val pendingDir      = Vec(Reg(UInt(2 bits)) init(0), numPllus)
  val pendingDst2d    = Vec(Reg(UInt(16 bits)) init(0), numPllus)
  val pendingImm2d    = Vec(Reg(UInt(14 bits)) init(0), numPllus)
  val pendingBaseAddr = Vec(Reg(UInt(32 bits)) init(0), numPllus)

  // 锁存: 当 plluReq[i] 脉冲到来时, 存入 pending
  for (i <- 0 until numPllus) {
    when(io.plluReq(i) || io.plluReq2d(i)) {
      pendingReq(i)      := True
      pendingReq2d(i)    := io.plluReq2d(i)
      pendingSrcOfs(i)   := io.plluSrcOfs(i)
      pendingDstAddr(i)  := io.plluDstAddr(i)
      pendingLen(i)      := io.plluLen(i)
      pendingBaseSel(i)  := io.plluBaseSel(i)
      pendingDir(i)      := io.plluDir(i)
      pendingDst2d(i)    := io.plluDst2d(i)
      pendingImm2d(i)    := io.plluImm2d(i)
      pendingBaseAddr(i) := io.plluBaseAddr(i)
    }
  }

  // =========================================================================
  // 仲裁核心 (基于 pending 请求, 不是实时脉冲)
  // =========================================================================
  val arb = RoundRobinArbiter(numPllus)
  arb.io.req  := Vec(pendingReq)
  arb.io.done := io.outDone

  // 输出信号: outReq 只在首次选中时产生 1-cycle 脉冲
  // (防止 pending 持续 True 导致 DmaController 重复 enqueue)
  val lastSelValid = Reg(Bool()) init(False)
  val reqPulse = arb.io.anyReq && !lastSelValid
  when(arb.io.anyReq) {
    lastSelValid := True
  }
  when(io.outDone) {
    lastSelValid := False
  }
  io.outReq      := reqPulse
  io.outReq2d    := pendingReq2d(arb.io.selId)
  io.outSrcOfs   := pendingSrcOfs(arb.io.selId)
  io.outDstAddr  := pendingDstAddr(arb.io.selId)
  io.outLen      := pendingLen(arb.io.selId)
  io.outBaseSel  := pendingBaseSel(arb.io.selId)
  io.outDir      := pendingDir(arb.io.selId)
  io.outDst2d    := pendingDst2d(arb.io.selId)
  io.outImm2d    := pendingImm2d(arb.io.selId)
  io.outPlluId   := arb.io.selId
  io.outBaseAddr := pendingBaseAddr(arb.io.selId)

  // 当请求被 DmaController 接受后清除 pending
  // done 信号表示 DmaController 完成了当前请求
  for (i <- 0 until numPllus) {
    when(io.outDone && (arb.io.winId === U(i, arbBits bits))) {
      pendingReq(i) := False
    }
  }

  // done路由
  for (i <- 0 until numPllus) {
    io.plluDone(i) := io.outDone && (arb.io.winId === U(i, arbBits bits))
  }
}
