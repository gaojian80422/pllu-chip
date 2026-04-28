package pllu.soc

import spinal.core._

/** 通用 Round-Robin 仲裁器 (last-writer-wins)
  *
  * N 个端口的公平仲裁: 从后往前遍历让最接近 rrPtr 的请求者最后赋值获胜。
  * done 上升沿时 rrPtr 前进到下一个端口。
  *
  * 输出:
  *   selId  — 当前仲裁获胜者 (组合逻辑)
  *   winId  — 锁存的获胜者 (done 期间稳定)
  *   anyReq — 是否有任何请求
  */
case class RoundRobinArbiter(numPorts: Int = 4) extends Component {
  require(numPorts >= 2, "numPorts must be >= 2")

  val arbBits = log2Up(numPorts)

  val io = new Bundle {
    val req    = in  Vec(Bool(), numPorts)
    val done   = in  Bool()
    val selId  = out UInt(arbBits bits)
    val winId  = out UInt(arbBits bits)
    val anyReq = out Bool()
  }

  // Round-Robin 指针
  val rrPtr = Reg(UInt(arbBits bits)) init(0)

  // 当前选中 (组合逻辑, last-writer-wins)
  val selId = UInt(arbBits bits)
  selId := U(0, arbBits bits)
  for (i <- (numPorts - 1) to 0 by -1) {
    val idx = ((rrPtr +^ U(i, arbBits + 1 bits)).resize(arbBits + 1) % U(numPorts, arbBits + 1 bits)).resize(arbBits)
    when(io.req(idx)) {
      selId := idx
    }
  }

  val anyReq = io.req.reduce(_ || _)

  // 锁存获胜者 (防止 done 期间 selId 变化)
  // RT-FFN-2 (Step 119) HJ-D8 修复:
  //   旧逻辑: when(anyReq && !io.done) { winId := selId } —
  //     ctrl 处理 desc 多 cycle 期间, 别 pllu 新 req 导致 selId 切换,
  //     winId 跟着变. ctrl done 时 plluDone 路由用 winId, 可能 ≠ ctrl
  //     curDesc.plluId, done 误路由到错 pllu, 该 pllu DMA_WAIT 误解 stall.
  //   新逻辑: granted reg 锁定 winId, grant cycle 后到 done 前不变.
  val winId   = Reg(UInt(arbBits bits)) init(0)
  val granted = Reg(Bool()) init(False)
  when(anyReq && !granted) {
    winId   := selId
    granted := True
  }
  when(io.done) {
    granted := False
  }

  // done 上升沿更新 rrPtr
  val donePrev = RegNext(io.done) init(False)
  val doneRise = io.done && !donePrev
  when(doneRise) {
    val nextPtrWide = (winId.resize(arbBits + 1) + U(1, arbBits + 1 bits))
    when(nextPtrWide >= U(numPorts, arbBits + 1 bits)) {
      rrPtr := U(0, arbBits bits)
    } otherwise {
      rrPtr := nextPtrWide.resize(arbBits)
    }
  }

  io.selId  := selId
  io.winId  := winId
  io.anyReq := anyReq
}
