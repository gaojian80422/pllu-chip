package pllu.soc

import spinal.core._

/** PLLU-L2桥接器：Round-robin仲裁N个PLLU的L2直接访问请求到单个L2 plluPort
  *
  * 设计要点:
  *   - L2Sram.plluGrant 是 level (每个周期对当前选中 PLLU 同时 grant+写入).
  *   - 读 (readSync) 需要下一周期返回数据, 因此锁存 selId 供下一拍路由。
  *   - 写在同一周期完成, 直接用组合 selId 路由 grant。
  *   - rrPtr 在每个 l2Grant 发生后前进, 支持背对背连续写。
  *
  * 注意: 不使用 RoundRobinArbiter, 因为其 winId 仅在 done==0 时 latch, 而
  *       L2Sram 的 level-based grant 会让 done 连续为高, 导致 winId 卡住。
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

  // ==========================================================================
  // Round-Robin 指针
  // ==========================================================================
  val rrPtr = Reg(UInt(arbBits bits)) init(0)

  // 组合逻辑: 从 rrPtr 开始找第一个 req=1 的 PLLU (last-writer-wins)
  val selId = UInt(arbBits bits)
  selId := U(0, arbBits bits)
  for (i <- (numPllus - 1) to 0 by -1) {
    val idx = ((rrPtr +^ U(i, arbBits + 1 bits)).resize(arbBits + 1)
                % U(numPllus, arbBits + 1 bits)).resize(arbBits)
    when(io.plluReq(idx)) {
      selId := idx
    }
  }

  val anyReq = io.plluReq.reduce(_ || _)

  // ==========================================================================
  // L2 端口驱动 (组合逻辑多路选择)
  // ==========================================================================
  io.l2Req    := anyReq
  io.l2Wr     := io.plluWr(selId)
  io.l2Addr   := io.plluAddr(selId)
  io.l2WrData := io.plluWrData(selId)

  // ==========================================================================
  // Grant 路由:
  //   写: 同周期, 直接用组合 selId
  //   读: 锁存 selId 到 readWinIdReg, 下一周期 readGrantPending 时路由
  // ==========================================================================
  val isWriteReq   = io.plluWr(selId)
  val isWriteGrant = io.l2Grant && isWriteReq

  val readGrantPending = Reg(Bool()) init(False)
  val readWinIdReg     = Reg(UInt(arbBits bits)) init(0)

  when(io.l2Grant && !isWriteReq) {
    readGrantPending := True
    readWinIdReg     := selId
  } otherwise {
    readGrantPending := False  // 只持续 1 周期
  }

  for (i <- 0 until numPllus) {
    io.plluGrant(i) := (isWriteGrant && (selId === U(i, arbBits bits))) ||
                        (readGrantPending && (readWinIdReg === U(i, arbBits bits)))
  }

  // rdData 广播给所有 PLLU (只有收到 grant 的 PLLU 才会使用)
  for (i <- 0 until numPllus) {
    io.plluRdData(i) := io.l2RdData
  }

  // ==========================================================================
  // rrPtr 推进: 每次 l2Grant 发生后, 下一拍从 selId+1 开始轮询,
  // 确保 63 个 PLLU 背对背写入时公平调度
  // ==========================================================================
  when(io.l2Grant) {
    val nextPtrWide = selId.resize(arbBits + 1) + U(1, arbBits + 1 bits)
    when(nextPtrWide >= U(numPllus, arbBits + 1 bits)) {
      rrPtr := U(0, arbBits bits)
    } otherwise {
      rrPtr := nextPtrWide.resize(arbBits)
    }
  }
}
