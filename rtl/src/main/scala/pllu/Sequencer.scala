package pllu

import spinal.core._
import spinal.lib._

/**
  * PLLU Sequencer 顶层模块
  * 2级流水线: Fetch (F) | Decode+Execute (DE)
  * 44条指令, 3级嵌套循环, 4级RAS(CALL/RET)
  */
case class Sequencer(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    // 控制
    val start   = in  Bool()
    val stop    = in  Bool()
    val halted  = out Bool()
    val stalled = out Bool()
    val stallType = out UInt(3 bits)
    val errorIllegalInst = out Bool()

    // IRAM 加载 (RISC-V 写)
    val iramWr     = in  Bool()
    val iramWrAddr = in  UInt(cfg.iramAddrWidth bits)
    val iramWrData = in  Bits(32 bits)

    // 调试 (用于 cocotb 对比)
    val debugPc      = out UInt(cfg.iramAddrWidth bits)
    val debugRegs    = out Vec(SInt(cfg.regWidth bits), cfg.numRegs)
    val debugRegWr   = in  Bool()
    val debugRegAddr = in  UInt(4 bits)
    val debugRegData = in  SInt(cfg.regWidth bits)

    // 接口束 (全部定义在 SeqInterfaces.scala)
    val mac     = MacInterface(cfg)
    val vec     = VecInterface(cfg)
    val lut     = LutInterface(cfg)
    val reduce  = ReduceInterface(cfg)
    val pq      = PqInterface()
    val dma     = DmaInterface()
    val l1      = L1Interface()
    val sync    = SyncInterface()
    val msgSend = MsgSendInterface()
    val config  = ConfigInterface()
    val l2      = master(L2Interface())
  }

  // ==================== IRAM ====================
  val iram = Mem(Bits(32 bits), cfg.iramDepth)

  // ==================== 返回地址栈 (RAS) ====================
  val ras     = Vec(Reg(UInt(cfg.iramAddrWidth bits)) init(0), 4)
  val rasPtr  = Reg(UInt(3 bits)) init(0)
  val rasEmpty = rasPtr === 0
  val rasFull  = rasPtr === 4

  // ==================== 子模块实例化 ====================
  val regFile   = SeqRegFile(cfg)
  val loopStack = SeqLoopStack(cfg)
  val decoder   = SeqDecode(cfg)

  // ==================== 状态寄存器 ====================
  val running   = Reg(Bool()) init(False)
  val haltedReg = Reg(Bool()) init(False)
  val errorReg  = Reg(Bool()) init(False)

  // PC 寄存器
  val pc        = Reg(UInt(cfg.iramAddrWidth bits)) init(0)
  // DE 阶段有效标志
  val deValid   = Reg(Bool()) init(False)
  // DE 阶段正在执行的指令 (从 IRAM readSync 读出)
  val fetchedInst = Bits(32 bits)
  // flush: 分支后清除已取出的指令
  val flushNext = Reg(Bool()) init(False)

  // Stall等待机制
  // stallWait: 0=不等待, 1=DMA_WAIT, 2=WAIT_DONE, 3=WAIT_MSG, 4=BARRIER, 5=L2操作, 6=VEC_OP, 7=LUT/REDUCE/SET_LUT
  val stallWait     = Reg(UInt(3 bits)) init(0)
  val stallWaitMask = Reg(Bits(4 bits)) init(0)  // WAIT_DONE的掩码
  val l1LoadPending = Reg(Bool()) init(False)
  val l1StorePending = Reg(Bool()) init(False)
  // RT-RTL-FP16 (Step 155) RAW hazard stall — 1 cycle bubble.
  // rawHazardWire 是组合 wire (含 hazard hit 判定 + 上一拍未消化标志),
  // 让 isStalled 当前 cycle 直接看到 hazard, 阻止 deValid 推进.
  val stallRawHazardReg = Reg(Bool()) init(False)
  val rawHazardWire = Bool()  // 在 RAW Hazard Check 块赋值 (single-driver)
  val isStalled     = stallWait =/= 0 || l1LoadPending || l1StorePending ||
                      stallRawHazardReg || rawHazardWire

  // 同步信号锁存寄存器 (stall期间保持请求信号稳定)
  val waitDmaLatched  = Reg(Bool()) init False
  val waitDoneLatched = Reg(Bool()) init False
  val waitMsgLatched  = Reg(Bool()) init False
  val barrierLatched  = Reg(Bool()) init False

  // RT-FFN-2 (Step 116) HJ-D7 修复: outstanding DMA desc counter.
  // 旧 DMA_WAIT 解 stall 用单 io.dma.done 脉冲, 不区分 specific desc id.
  // 当 pllu 在 layer setup 入队多条 DMA 后才到 DMA_WAIT, 收到的 done 是
  // backlog 的, 提前放行, 后续 sequencer 读到 stale L1 数据 (RT-FFN-2 根因).
  // 修复: 维护 outstanding count, DMA_WAIT 等 count==0 才放行.
  val dmaOutstanding = Reg(UInt(4 bits)) init(0)  // 4-bit 够 16 个 backlog

  // RT-RTL-FP16 (Step 155) RAW dependency check.
  // 锁存最近 1 个写方向 DMA (DRAM→L1 dir==0, L2→L1 dir==2) 的 dst word range.
  // 当 DMA_WAIT 解 stall 后下一 cycle 的指令读 L1 + word overlap 时, 强制 1-cycle bubble,
  // 让 mem.write commit 完全可见, 避免 mem.readSync 拿 stale data (Step 148 root cause).
  val lastDmaWriteValid  = Reg(Bool()) init(False)
  val lastDmaWriteWordLo = Reg(UInt(16 bits)) init(0)
  val lastDmaWriteWordHi = Reg(UInt(16 bits)) init(0)

  // L2操作锁存寄存器 (stall期间保持请求信号稳定)
  val l2ReqReg         = Reg(Bool()) init(False)
  val l2WrReg          = Reg(Bool()) init(False)
  val l2AddrReg        = Reg(UInt(23 bits)) init(0)
  val l2L1AddrReg      = Reg(UInt(16 bits)) init(0)  // L2_LOAD_V: L1写目标地址
  val l2PendingL1Write = Reg(Bool()) init(False)      // L2_LOAD_V: stall结束后需写L1
  val l2LoadDataReg    = Reg(Bits(128 bits)) init(0)  // L2_LOAD_V: 锁存L2返回数据直到L1 grant
  val l2WrDataReg      = Reg(Bits(128 bits)) init(0)  // L2_STORE_V: 锁存L1读出的128-bit
  val l2WrDataLatched  = Reg(Bool()) init(False)       // L2_STORE_V: 数据已锁存标志
  val l2WrSrcAddrReg   = Reg(UInt(16 bits)) init(0)    // L2_STORE_V: L1源地址
  val l2WrReadPending  = Reg(Bool()) init(False)       // L2_STORE_V: 已拿到grant，下一拍锁存readSync数据
  val l1LoadDstReg     = Reg(UInt(4 bits)) init(0)
  val l1LoadVecReg     = Reg(Bool()) init(False)
  val l1LoadAddrReg    = Reg(UInt(16 bits)) init(0)
  val l1LoadGrantPend  = Reg(Bool()) init(False)
  val l1StoreAddrReg   = Reg(UInt(16 bits)) init(0)
  val l1StoreDataReg   = Reg(SInt(16 bits)) init(0)

  // ARGMAX/ARGMIN 延迟写 R[dst+1] (regFile 单写端口, 需额外1周期+bubble)
  val argWritePending = Reg(Bool()) init(False)
  val argWriteAddr    = Reg(UInt(4 bits)) init(0)
  val argWriteData    = Reg(SInt(cfg.regWidth bits)) init(0)
  val reduceDstReg    = Reg(UInt(4 bits)) init(0)
  val reduceIsArgOp   = Reg(Bool()) init(False)
  // PUSH/POP 栈指针（16-bit word 地址，对应默认 L1 0x7D00/2 = 0x3E80）
  val sp              = Reg(UInt(16 bits)) init(U(0x3E80, 16 bits))
  // MAC_CONFIG 持久配置寄存器，供后续 MAC_START 复用
  val macModeReg       = Reg(UInt(2 bits)) init(0)
  val macAccumReg      = Reg(Bool()) init(False)
  val macOutputModeReg = Reg(Bool()) init(False)

  // ==================== 接口默认值 ====================
  // MAC
  io.mac.start      := False
  io.mac.mode       := macModeReg
  io.mac.accum      := macAccumReg
  io.mac.outputMode := macOutputModeReg
  io.mac.weightAddr := 0
  io.mac.inputAddr  := 0
  io.mac.kCount     := 0
  io.mac.scaleLoad  := False
  io.mac.scaleAddr  := 0

  // VEC
  io.vec.start      := False
  io.vec.opcode     := 0
  io.vec.laneMask   := 0
  io.vec.inputFp32  := False
  io.vec.outputFp32 := False
  io.vec.outAddr    := 0
  io.vec.aAddr      := 0
  io.vec.bAddr      := 0

  // LUT
  io.lut.exec       := False
  io.lut.load       := False
  io.lut.inAddr     := 0
  io.lut.outAddr    := 0
  io.lut.count      := 0
  io.lut.inputFp32  := False
  io.lut.outputFp32 := False
  io.lut.loadAddr   := 0
  io.lut.loadCount  := 0

  // Reduce
  io.reduce.start     := False
  io.reduce.op        := 0
  io.reduce.length    := 0
  io.reduce.fp32Accum := False
  io.reduce.inputFp32 := False
  io.reduce.outputFp32ToL1 := False
  io.reduce.srcAddr   := 0
  io.reduce.dstReg    := 0

  // PQ
  io.pq.push      := False
  io.pq.pop       := False
  io.pq.reset     := False
  io.pq.pushAddr  := 0
  io.pq.pushIndex := 0
  io.pq.resetK    := 0

  // DMA
  io.dma.req       := False
  io.dma.req2d     := False
  io.dma.waitDma   := waitDmaLatched
  io.dma.swap      := False
  io.dma.srcOffset := 0
  io.dma.dstAddr   := 0
  io.dma.length    := 0
  io.dma.baseSel   := 0
  io.dma.direction := 0
  io.dma.dst2dVal  := 0
  io.dma.imm2d     := 0

  // L1
  io.l1.readWord  := False
  io.l1.writeWord := False
  io.l1.readVec   := False
  io.l1.writeVec  := False
  io.l1.addr      := 0
  io.l1.wdata     := 0
  io.l1.vecWr128  := B(0, 128 bits)

  // Sync
  io.sync.waitDone        := waitDoneLatched
  io.sync.waitDoneMask    := 0
  io.sync.waitMsg         := waitMsgLatched
  io.sync.waitMsgType     := 0
  io.sync.barrier         := barrierLatched
  io.sync.barrierImm      := 0

  // MsgSend
  io.msgSend.send    := False
  io.msgSend.srcAddr := 0
  io.msgSend.length  := 0
  io.msgSend.target  := 0
  io.msgSend.msgType := 0

  // L2
  io.l2.req    := False
  io.l2.wr     := False
  io.l2.addr   := 0
  io.l2.wrData := B(0, 128 bits)

  // Config
  io.config.setRoute    := False
  io.config.setLut      := False
  io.config.setPrec     := False
  io.config.configMsg   := False
  io.config.macSetScale := False
  io.config.routeVal    := 0
  io.config.lutAddr     := 0
  io.config.lutCount    := 0
  io.config.precVal     := 0
  io.config.msgConfig   := 0
  io.config.msgEntry    := 0
  io.config.scaleAddr   := 0

  // ==================== LoopStack 默认值 ====================
  loopStack.io.push      := False
  loopStack.io.pop       := False
  loopStack.io.decr      := False
  loopStack.io.pushPc    := 0
  loopStack.io.pushCount := 0

  // ==================== RegFile 默认值 ====================
  // raddr1/2/3 直接由 decode 驱动，不设默认值
  regFile.io.wen    := False
  regFile.io.waddr  := 0
  regFile.io.wdata  := 0

  // ==================== debugRegs: 暴露寄存器文件内容 ====================
  for (i <- 0 until cfg.numRegs) {
    io.debugRegs(i) := regFile.io.debugRegs(i)
  }

  // 上一拍实际写回的寄存器值，用于 RAW 前递。
  val wbPrevEn   = RegNext(regFile.io.wen && (regFile.io.waddr =/= 0)) init(False)
  val wbPrevAddr = RegNext(regFile.io.waddr) init(0)
  val wbPrevData = RegNext(regFile.io.wdata) init(0)

  // ==================== 输出 ====================
  io.halted           := haltedReg
  io.stalled          := isStalled
  io.stallType        := stallWait
  io.errorIllegalInst := errorReg
  io.debugPc          := pc

  // ==================== IRAM 写入 (RISC-V) ====================
  // 运行期间禁止写入, 防止意外覆盖正在执行的指令
  when(io.iramWr && !running) {
    iram.write(io.iramWrAddr, io.iramWrData)
  }

  // ==================== Fetch 阶段 ====================
  // readSync: 地址在当前周期给出，数据在下一周期可用
  // nextPc 用于 readSync 地址
  // - deValid=False (初始/flush后): 读 pc (当前指令)
  // - deValid=True, 正常: 读 pc+1 (预取下一条)
  // - deValid=True, 分支: 读分支目标
  val nextPc = UInt(cfg.iramAddrWidth bits)
  nextPc := pc  // 默认: 读当前 pc (初始 / flush 后)
  when(deValid && !flushNext) {
    nextPc := pc + 1  // 正常预取: 下一条
  }

  fetchedInst := iram.readSync(
    address = nextPc,
    enable  = running && !haltedReg && !isStalled
  )

  // ==================== Start 逻辑 ====================
  when(io.start && !running) {
    running       := True
    haltedReg     := False
    errorReg      := False
    pc            := 0
    deValid       := False
    flushNext     := False
    stallWait        := 0
    stallWaitMask    := 0
    l2ReqReg         := False
    l2PendingL1Write := False
    l2LoadDataReg    := B(0, 128 bits)
    l2WrDataLatched  := False
    l2WrReadPending  := False
    l1LoadPending    := False
    l1LoadGrantPend  := False
    l1StorePending   := False
    rasPtr           := 0
    sp               := U(0x3E80, 16 bits)
    macModeReg       := 0
    macAccumReg      := False
    macOutputModeReg := False
    dmaOutstanding   := 0
    lastDmaWriteValid := False
    stallRawHazardReg := False
  }

  // ==================== Decode 阶段 ====================
  decoder.io.inst := fetchedInst
  val d = decoder.io.decoded

  // RT-FFN-2 (Step 116) HJ-D7 fix: dmaOutstanding 增减逻辑 (须在 d 定义之后)
  // 时机:
  //   - DMA_REQ / DMA_REQ_2D 在 normal execute path (running && !haltedReg && deValid && !flushNext && !isStalled) 时 +1
  //   - io.dma.done 任何时刻 -1 (done 是 plluDone(self) 单脉冲, arbiter 已按 desc.plluId 路由)
  // 同 cycle 既 +1 又 -1 -> 持平
  val dmaReqExec = running && !haltedReg && deValid && !flushNext && !isStalled &&
                   (d.isDmaReq || d.isDmaReq2d)
  when(dmaReqExec && io.dma.done) {
    dmaOutstanding := dmaOutstanding  // hold
  } elsewhen(dmaReqExec) {
    dmaOutstanding := dmaOutstanding + 1
  } elsewhen(io.dma.done && dmaOutstanding =/= 0) {
    dmaOutstanding := dmaOutstanding - 1
  }

  // ==================== 14-bit 符号扩展 ====================
  val immSext = SInt(cfg.regWidth bits)
  when(d.imm(13)) {
    // 负数: 高位填1
    immSext := (B"11" ## d.imm.asBits).asSInt.resized
  } otherwise {
    immSext := d.imm.asSInt.resized
  }

  // ==================== 寄存器文件读取 (组合逻辑，DE阶段) ====================
  regFile.io.raddr1 := d.src1
  regFile.io.raddr2 := d.src2
  regFile.io.raddr3 := d.dst   // 第三读端口: VEC/LUT/DMA_REQ_2D/PUSH 需要读 dst 寄存器
  val src1ValRaw = regFile.io.rdata1
  val src2ValRaw = regFile.io.rdata2
  val dstValRaw  = regFile.io.rdata3
  val src1Val = Mux(wbPrevEn && (d.src1 === wbPrevAddr), wbPrevData, src1ValRaw)
  val src2Val = Mux(wbPrevEn && (d.src2 === wbPrevAddr), wbPrevData, src2ValRaw)
  val dstVal  = Mux(wbPrevEn && (d.dst  === wbPrevAddr), wbPrevData, dstValRaw)

  // ==================== RT-RTL-FP16 (Step 155) RAW Hazard Check ====================
  // 当前 deValid 指令若读 L1 + 读 word 落在最近 DMA 写 range, 强制 1-cycle bubble.
  // readsL1Direct: 通过 mac/lut/reduce port 立即触发 mem.readSync 的 op
  //   (VEC_OP/MAC_START/LUT_EXEC/REDUCE_OP).
  //   LOAD_L1*/POP 走 stallWait + l1LoadPending 两阶段 pipeline, 数据 latch 在 grant 之后,
  //   不会 race, 但仍然 track 以保险.
  // 仅当 deValid && !其它 stall 时才计算 (避免 in-stall 状态误触发).
  val readsL1Direct = d.isVecOp || d.isMacStart || d.isLutExec || d.isReduceOp ||
                      d.isLoadL1 || d.isLoadL1R || d.isLoadL1V || d.isPop
  val rawReadWord1 = src1Val.asUInt.resize(16)
  val rawReadWord2 = src2Val.asUInt.resize(16)
  val rawInRange1 = lastDmaWriteValid &&
                    rawReadWord1 >= lastDmaWriteWordLo &&
                    rawReadWord1 <= lastDmaWriteWordHi
  val rawInRange2 = lastDmaWriteValid &&
                    rawReadWord2 >= lastDmaWriteWordLo &&
                    rawReadWord2 <= lastDmaWriteWordHi
  // 仅在 deValid 且非其它 stall 状态时, 让 hazard 阻止 commit.
  // 不依赖 isStalled (递归), 用 raw 各 stall 源.
  val noOtherStall = (stallWait === 0) && !l1LoadPending && !l1StorePending && !stallRawHazardReg
  rawHazardWire := running && !haltedReg && deValid && !flushNext && noOtherStall &&
                   readsL1Direct && (rawInRange1 || rawInRange2)

  // 当 rawHazardWire fire 时: 锁存 stallRawHazardReg, 下一 cycle 由 reg 维持 stall;
  // 同时清 lastDmaWriteValid 防止重复 stall.
  // stallRawHazardReg 在第二 cycle 自清 (1 cycle bubble 完毕).
  when(rawHazardWire) {
    stallRawHazardReg := True
    lastDmaWriteValid := False
  } elsewhen(stallRawHazardReg) {
    stallRawHazardReg := False
  }

  // ==================== ALU ====================
  val aluResult = SInt(cfg.regWidth bits)
  aluResult := 0

  when(d.isAddR) {
    aluResult := (src1Val + src2Val).resized
  } elsewhen(d.isSubR) {
    aluResult := (src1Val - src2Val).resized
  } elsewhen(d.isMulR) {
    // 16-bit * 16-bit, 取低16位
    val mulFull = src1Val * src2Val
    aluResult := mulFull.resize(cfg.regWidth)
  } elsewhen(d.isShlR) {
    // 逻辑左移, 移位量来自 imm[3:0]
    val shamt = d.imm(3 downto 0)
    aluResult := (src1Val |<< shamt).resized
  } elsewhen(d.isShrR) {
    // 逻辑右移: 先转无符号再移位
    val shamt = d.imm(3 downto 0)
    val unsignedVal = src1Val.asUInt
    aluResult := (unsignedVal |>> shamt).resize(cfg.regWidth).asSInt
  } elsewhen(d.isAndR) {
    aluResult := (src1Val.asBits & src2Val.asBits).asSInt
  } elsewhen(d.isOrR) {
    aluResult := (src1Val.asBits | src2Val.asBits).asSInt
  } elsewhen(d.isCmpR) {
    val cmpMode = d.imm(1 downto 0)
    switch(cmpMode) {
      is(0) { // LT
        aluResult := Mux(src1Val < src2Val, S(1, cfg.regWidth bits), S(0, cfg.regWidth bits))
      }
      is(1) { // EQ
        aluResult := Mux(src1Val === src2Val, S(1, cfg.regWidth bits), S(0, cfg.regWidth bits))
      }
      is(2) { // MAX
        aluResult := Mux(src1Val > src2Val, src1Val, src2Val)
      }
      is(3) { // MIN
        aluResult := Mux(src1Val < src2Val, src1Val, src2Val)
      }
    }
  }

  // ==================== 寄存器写回数据选择 ====================
  val regWriteData = SInt(cfg.regWidth bits)
  regWriteData := 0
  switch(d.regWriteSrc) {
    is(0) { // SRC_IMM (LOAD_IMM)
      regWriteData := immSext
    }
    is(1) { // SRC_L1 (LOAD_L1)
      regWriteData := io.l1.rdata
    }
    is(2) { // SRC_VEC (LOAD_L1_V)
      regWriteData := io.l1.vecData
    }
    is(3) { // SRC_REG (MOVE)
      regWriteData := src1Val
    }
    is(4) { // SRC_REDUCE
      // ARGMAX(op=3)/ARGMIN(op=4): R[dst]=index(result[31:16]), R[dst+1]=value(result[15:0])
      // 其他reduce ops: R[dst]=value(result[15:0])
      val isArgOp = d.imm(2 downto 0) === 3 || d.imm(2 downto 0) === 4
      regWriteData := Mux(isArgOp,
        io.reduce.result(31 downto 16).asSInt,
        io.reduce.result(15 downto 0).asSInt
      )
    }
    is(5) { // SRC_PQ
      regWriteData := io.pq.popValue.asSInt
    }
    is(6) { // SRC_ALU
      regWriteData := aluResult
    }
  }
  when(d.isLoadImm16) {
    regWriteData := d.imm16.asSInt
  }

  // ==================== Execute 阶段 (DE 阶段的 Execute 部分) ====================
  // 分支偏移量 (有符号扩展到 iramAddrWidth+1 位用于计算)
  val branchOffset = SInt((cfg.iramAddrWidth + 1) bits)
  branchOffset := immSext.resize(cfg.iramAddrWidth + 1)

  // branchTaken: 表示实际执行了分支跳转
  val branchTaken  = Bool()
  branchTaken := False

  // loopJumpBack: LOOP_END 需要跳回
  val loopJumpBack = Bool()
  loopJumpBack := False

  // LOOP_END 需要读循环计数器: 通过 raddr2 读取
  when(d.isLoopEnd) {
    regFile.io.raddr2 := loopStack.io.topReg
  }
  val loopCounterVal = regFile.io.rdata2

  // ==================== Stall 退出逻辑 ====================
  // stall期间检查done信号，满足条件时清除stallWait，下一周期恢复执行
  when(running && !haltedReg && isStalled) {
    when(l1StorePending) {
      io.l1.writeWord := True
      io.l1.addr      := l1StoreAddrReg
      io.l1.wdata     := l1StoreDataReg
      when(io.l1.seqGrant) {
        l1StorePending := False
      }
    }
    when(l1LoadPending && !l1LoadGrantPend) {
      io.l1.addr := l1LoadAddrReg
      when(l1LoadVecReg) {
        io.l1.readVec := True
      } otherwise {
        io.l1.readWord := True
      }
      when(io.l1.seqGrant) {
        l1LoadGrantPend := True
      }
    } elsewhen(l1LoadGrantPend) {
      regFile.io.wen   := True
      regFile.io.waddr := l1LoadDstReg
      regFile.io.wdata := Mux(l1LoadVecReg, io.l1.vecData, io.l1.rdata)
      l1LoadPending    := False
      l1LoadGrantPend  := False
    }
    switch(stallWait) {
      // RT-FFN-2 (Step 116) HJ-D7 fix: 等 dmaOutstanding == 0 才放行.
      // 注意: dmaOutstanding 在本 cycle 已 -1 (io.dma.done 时), 比较的是更新后值.
      // 用 dmaOutstanding === 0 || (dmaOutstanding === 1 && io.dma.done) 等价
      // (前者覆盖纯 wait 情况, 后者覆盖最后 1 个 done 同 cycle).
      is(1) { when(dmaOutstanding === 0 || (dmaOutstanding === 1 && io.dma.done)) { stallWait := 0; waitDmaLatched := False } }
      is(2) { when((io.sync.computeDone & stallWaitMask) === stallWaitMask) { stallWait := 0; waitDoneLatched := False } }
      is(3) { when(io.sync.msgArrived) { stallWait := 0; waitMsgLatched := False } }
      is(4) { when(io.sync.barrierReleased) { stallWait := 0; barrierLatched := False } }
      is(5) { // L2操作等待
        // stall期间持续驱动L2请求信号
        // 写操作必须等L1数据锁存完成后才向L2发请求
        io.l2.req    := l2ReqReg && (!l2WrReg || l2WrDataLatched)
        io.l2.wr     := l2WrReg
        io.l2.addr   := l2AddrReg
        io.l2.wrData := l2WrDataReg  // L2_STORE_V: 使用锁存的128-bit数据

        when(!l2ReqReg && l2PendingL1Write) {
          io.l1.writeVec := True
          io.l1.addr     := l2L1AddrReg
          io.l1.vecWr128 := l2LoadDataReg
          when(io.l1.seqGrant) {
            l2PendingL1Write := False
            stallWait        := 0
          }
        }

        // L2_STORE_V: stall期间持续申请 L1 向量读，命中 slot6 grant 后再等 1 拍锁存 readSync 数据。
        when(l2WrReg && !l2WrDataLatched && !l2WrReadPending) {
          io.l1.readVec := True
          io.l1.addr    := l2WrSrcAddrReg
          when(io.l1.seqGrant) {
            l2WrReadPending := True
          }
        }
        when(l2WrReadPending) {
          l2WrDataReg     := io.l1.vecRd128
          l2WrDataLatched := True
          l2WrReadPending := False
        }

        when(io.l2.done) {
          l2ReqReg        := False
          l2WrDataLatched := False
          l2WrReadPending := False
          when(l2PendingL1Write) {
            l2LoadDataReg := io.l2.rdData
          } otherwise {
            stallWait := 0
          }
        }
      }
      is(6) { // VEC_OP 2级流水线等待
        when(io.vec.done) { stallWait := 0 }
      }
      is(7) { // LUT_EXEC / REDUCE_OP 等待
        when(io.lut.done) { stallWait := 0 }
        when(io.reduce.done) {
          when(!io.reduce.skipRegWrite) {
            regFile.io.wen   := True
            regFile.io.waddr := reduceDstReg
            regFile.io.wdata := Mux(reduceIsArgOp,
              io.reduce.result(31 downto 16).asSInt,
              io.reduce.result(15 downto 0).asSInt
            )
            when(reduceIsArgOp) {
              argWritePending := True
              argWriteAddr    := (reduceDstReg + 1).resize(4)
              argWriteData    := io.reduce.result(15 downto 0).asSInt
              flushNext       := True
            }
          }
          stallWait := 0
        }
      }
    }
  }

  when(running && !haltedReg && deValid && !flushNext && !isStalled) {
    // === 控制流指令 ===

    // HALT
    when(d.isHalt) {
      haltedReg := True
      when(d.isReserved) {
        errorReg := True
      }
    }

    // CALL (子程序调用)
    when(d.isCall) {
      when(rasFull) {
        errorReg  := True
        haltedReg := True
      } otherwise {
        ras(rasPtr.resized) := pc + 1
        rasPtr := rasPtr + 1
        branchTaken := True
      }
    }

    // RET (子程序返回)
    when(d.isRet) {
      when(rasEmpty) {
        errorReg  := True
        haltedReg := True
      } otherwise {
        rasPtr := rasPtr - 1
        branchTaken := True
      }
    }

    // BRANCH (无条件跳转)
    when(d.isBranch) {
      branchTaken := True
    }

    // BRANCH_IF (条件跳转)
    when(d.isBranchIf) {
      when(src1Val =/= 0) {
        branchTaken := True
      }
    }

    // LOOP_START: push 到循环栈 (检查 overflow 防止第4层嵌套)
    when(d.isLoopStart) {
      loopStack.io.push      := True
      loopStack.io.pushPc    := pc + 1   // pc 指向 LOOP_START, +1 是循环体第一条
      loopStack.io.pushCount := d.imm
      when(loopStack.io.overflow) {
        // 栈已满(3层), 第4次push被SeqLoopStack忽略
        // 视为非法指令, HALT + 置error
        haltedReg := True
        errorReg  := True
      }
    }

    // LOOP_END: 检查计数器
    when(d.isLoopEnd && !loopStack.io.empty) {
      val counter = loopCounterVal  // 通过 raddr2 读取 (SInt)
      when(counter - 1 > 0) {
        // 计数器 > 1: 递减并跳回
        loopStack.io.decr := True
        loopJumpBack := True
        // 递减循环计数器: 写回 counter - 1
        regFile.io.wen   := True
        regFile.io.waddr := loopStack.io.topReg
        regFile.io.wdata := (counter - 1).resized
      } otherwise {
        // 计数器 <= 1: 出栈, 写0到计数器寄存器
        loopStack.io.pop := True
        // 直接写0到计数器寄存器 (不依赖 loopStack.regWen)
        regFile.io.wen   := True
        regFile.io.waddr := loopStack.io.topReg
        regFile.io.wdata := S(0, cfg.regWidth bits)
      }
    }

    // 寄存器写回 (非 LOOP_END、非 L1 read-latency 类指令，且不与argWrite冲突)
    when(d.regWriteEn && !d.isLoopEnd && !argWritePending &&
        !d.isLoadL1 && !d.isLoadL1R && !d.isLoadL1V && !d.isPop && !d.isReduceOp) {
      regFile.io.wen   := True
      regFile.io.waddr := d.dst
      regFile.io.wdata := regWriteData
    }

    // LoopStack 的 regWen: LOOP_START push 时写初始计数值
    when(loopStack.io.regWen && d.isLoopStart) {
      regFile.io.wen   := True
      regFile.io.waddr := loopStack.io.regAddr
      regFile.io.wdata := loopStack.io.regData.asSInt.resized
    }

    // === 数据移动指令 ===

    // LOAD_L1: addr = (R[src1] + imm) * 2
    when(d.isLoadL1) {
      val addr = ((src1Val.asUInt.resize(16) + d.imm.resize(16)) |<< 1).resized
      io.l1.readWord  := True
      io.l1.addr      := addr
      l1LoadPending   := True
      l1LoadDstReg    := d.dst
      l1LoadVecReg    := False
      l1LoadAddrReg   := addr
      l1LoadGrantPend := io.l1.seqGrant
    }

    // LOAD_L1_R: addr = (R[src1] + R[src2]) * 2
    when(d.isLoadL1R) {
      val addr = ((src1Val + src2Val).asUInt.resize(16) |<< 1).resized
      io.l1.readWord  := True
      io.l1.addr      := addr
      l1LoadPending   := True
      l1LoadDstReg    := d.dst
      l1LoadVecReg    := False
      l1LoadAddrReg   := addr
      l1LoadGrantPend := io.l1.seqGrant
    }

    // STORE_L1: addr = (R[src1] + imm) * 2, data = R[src2]
    when(d.isStoreL1) {
      val addr = ((src1Val.asUInt.resize(16) + d.imm.resize(16)) |<< 1).resized
      io.l1.writeWord := True
      io.l1.addr      := addr
      io.l1.wdata     := src2Val
      l1StorePending  := !io.l1.seqGrant
      l1StoreAddrReg  := addr
      l1StoreDataReg  := src2Val
    }

    // STORE_L1_R: addr = (R[src1] + R[src2]) * 2, data = R[dst]
    when(d.isStoreL1R) {
      val addr = ((src1Val + src2Val).asUInt.resize(16) |<< 1).resized
      io.l1.writeWord := True
      io.l1.addr      := addr
      io.l1.wdata     := dstVal
      l1StorePending  := !io.l1.seqGrant
      l1StoreAddrReg  := addr
      l1StoreDataReg  := dstVal
    }

    // LOAD_L1_V: addr = R[src1] * 16
    when(d.isLoadL1V) {
      val addr = (src1Val.asUInt.resize(16) |<< 4).resized
      io.l1.readVec  := True
      io.l1.addr     := addr
      l1LoadPending  := True
      l1LoadDstReg   := d.dst
      l1LoadVecReg   := True
      l1LoadAddrReg  := addr
      l1LoadGrantPend := io.l1.seqGrant
    }

    // PUSH: L1[SP*2] = R[dst]; SP++
    when(d.isPush) {
      val addr = (sp |<< 1).resized
      io.l1.writeWord := True
      io.l1.addr      := addr
      io.l1.wdata     := dstVal
      l1StorePending  := !io.l1.seqGrant
      l1StoreAddrReg  := addr
      l1StoreDataReg  := dstVal
      sp              := sp + 1
    }

    // POP: SP--; R[dst] = L1[SP*2]
    when(d.isPop) {
      val nextSp = sp - 1
      val addr = (nextSp |<< 1).resized
      sp             := nextSp
      io.l1.readWord  := True
      io.l1.addr      := addr
      l1LoadPending   := True
      l1LoadDstReg    := d.dst
      l1LoadVecReg    := False
      l1LoadAddrReg   := addr
      l1LoadGrantPend := io.l1.seqGrant
    }

    // === 计算触发 ===

    // MAC_START
    when(d.isMacStart) {
      io.mac.start      := True
      io.mac.weightAddr := (src1Val.asUInt.resize(16) |<< 4).resized
      io.mac.inputAddr  := (src2Val.asUInt.resize(16) |<< 4).resized
      io.mac.kCount     := d.imm
      when(macModeReg === 2) {
        stallWait     := 2
        stallWaitMask := B"4'b0001"
      }
    }

    // MAC_CONFIG: imm[1:0]=精度, imm[3:2]=累加, imm[4]=输出模式
    when(d.isMacConfig) {
      macModeReg       := d.imm(1 downto 0)
      macAccumReg      := d.imm(3 downto 2).orR  // imm[3:2]非零即续累加
      macOutputModeReg := d.imm(4)               // imm[4]=输出模式
    }

    // VEC_OP: 触发2级流水线VecAlu, stall等待done
    when(d.isVecOp) {
      io.vec.start      := True
      io.vec.opcode     := d.imm(3 downto 0)
      io.vec.laneMask   := d.imm(11 downto 4).asBits
      io.vec.inputFp32  := d.imm(12)               // FP32 输入标志
      io.vec.outputFp32 := d.imm(13)               // FP32 输出标志
      io.vec.outAddr    := (dstVal.asUInt.resize(16) |<< 4).resized
      io.vec.aAddr      := (src1Val.asUInt.resize(16) |<< 4).resized
      io.vec.bAddr      := (src2Val.asUInt.resize(16) |<< 4).resized
      stallWait       := 6  // stallType 6 = VEC_OP, 等 vec.done 信号退出
    }

    // LUT_EXEC: 触发3级流水线LutUnit, stall等待done
    when(d.isLutExec) {
      io.lut.exec       := True
      io.lut.outAddr    := (dstVal.asUInt.resize(16) |<< 4).resized
      io.lut.inAddr     := (src1Val.asUInt.resize(16) |<< 4).resized
      io.lut.count      := d.imm(7 downto 0)
      io.lut.inputFp32  := d.imm(8)                // FP32 输入标志
      io.lut.outputFp32 := d.imm(9)                // FP32 输出标志
      stallWait         := 7
    }

    // REDUCE_OP
    when(d.isReduceOp) {
      io.reduce.start     := True
      io.reduce.op        := d.imm(2 downto 0)
      io.reduce.length    := d.imm(6 downto 3)
      io.reduce.fp32Accum := d.imm(7)
      io.reduce.inputFp32 := d.imm(8)            // RT-FULL-12: FP32 元素读取
      io.reduce.outputFp32ToL1 := d.imm(9)       // RT-FULL-12: FP32 结果写回 L1
      io.reduce.srcAddr   := (src1Val.asUInt.resize(16) |<< 4).resized
      io.reduce.dstReg    := d.dst
      val isArgOp = d.imm(2 downto 0) === 3 || d.imm(2 downto 0) === 4
      reduceDstReg    := d.dst
      reduceIsArgOp   := isArgOp
      stallWait       := 7
    }

    // PQ_PUSH
    when(d.isPqPush) {
      io.pq.push      := True
      io.pq.pushAddr  := (src1Val.asUInt.resize(16) |<< 4).resized
      io.pq.pushIndex := src1Val.asUInt.resize(16)
    }

    // PQ_POP
    when(d.isPqPop) {
      io.pq.pop := True
    }

    // PQ_RESET
    when(d.isPqReset) {
      io.pq.reset  := True
      io.pq.resetK := d.imm(2 downto 0)
    }

    // === 配置 ===

    // SET_ROUTE
    when(d.isSetRoute) {
      io.config.setRoute := True
      io.config.routeVal := src1Val.asBits.resize(8)
    }

    // SET_LUT
    when(d.isSetLut) {
      io.config.setLut   := True
      io.config.lutAddr  := (src1Val.asUInt.resize(16) |<< 4).resized
      io.config.lutCount := d.imm
      stallWait          := 7
    }

    // SET_PREC
    when(d.isSetPrec) {
      io.config.setPrec := True
      io.config.precVal := d.imm(1 downto 0)
    }

    // CONFIG_MSG
    when(d.isConfigMsg) {
      io.config.configMsg := True
      io.config.msgConfig := src1Val.asUInt.resize(16)
      io.config.msgEntry  := d.imm(2 downto 0)
    }

    // MAC_SET_SCALE
    when(d.isMacSetScale) {
      io.config.macSetScale := True
      io.config.scaleAddr   := (src1Val.asUInt.resize(16) |<< 4).resized
    }

    // === DMA ===

    // DMA_REQ
    // 寄存器值是 word-scale 地址 (×16 得字节地址), 最大字节地址 20 bit (1 MB)。
    // Sequencer 执行 <<4 (非截断) 将 word 地址转换为 20-bit 字节地址,
    // DmaController 不再做额外移位。
    when(d.isDmaReq) {
      io.dma.req       := True
      io.dma.srcOffset := (src1Val.asUInt.resize(16) << 4).resize(20)
      io.dma.dstAddr   := (src2Val.asUInt.resize(16) << 4).resize(20)
      io.dma.length    := d.imm(9 downto 0)
      io.dma.baseSel   := d.imm(11 downto 10)
      io.dma.direction := d.imm(13 downto 12)
      // RT-RTL-FP16 (Step 155): 写方向 DMA (DRAM→L1 dir==0, L2→L1 dir==2) 锁存 dst word range.
      // dstAddr 字段 src2Val 已是 word index (Sequencer 内部 <<4 才转字节给 DmaController).
      val dirIsWriteToL1 = (d.imm(13 downto 12) === U"2'b00") ||
                           (d.imm(13 downto 12) === U"2'b10")
      when(dirIsWriteToL1) {
        val dstWord = src2Val.asUInt.resize(16)
        val lenWord = d.imm(9 downto 0).resize(16)
        lastDmaWriteValid  := True
        lastDmaWriteWordLo := dstWord
        lastDmaWriteWordHi := (dstWord + lenWord - 1).resize(16)
      }
    }

    // DMA_REQ_2D
    when(d.isDmaReq2d) {
      io.dma.req2d     := True
      io.dma.dst2dVal  := dstVal.asUInt.resize(16)
      io.dma.srcOffset := (src1Val.asUInt.resize(16) << 4).resize(20)
      io.dma.dstAddr   := (src2Val.asUInt.resize(16) << 4).resize(20)
      io.dma.imm2d     := d.imm
    }

    // SWAP_BUFFER
    when(d.isSwapBuffer) {
      io.dma.swap := True
      // RT-RTL-FP16 (Step 155): swap 后旧 phys 不再有效, 清 RAW track
      lastDmaWriteValid := False
    }

    // DMA_WAIT: 挂起PC直到DMA完成
    when(d.isDmaWait) {
      waitDmaLatched := True
      stallWait := 1
    }

    // === 同步 ===

    // WAIT_DONE: 挂起PC直到指定计算单元完成
    when(d.isWaitDone) {
      waitDoneLatched := True
      io.sync.waitDoneMask := d.imm(3 downto 0).asBits
      stallWait     := 2
      stallWaitMask := d.imm(3 downto 0).asBits
    }

    // WAIT_MSG: 挂起PC直到消息到达
    when(d.isWaitMsg) {
      waitMsgLatched := True
      io.sync.waitMsgType := d.imm(2 downto 0)
      stallWait := 3
    }

    // BARRIER: 挂起PC直到屏障释放
    when(d.isBarrier) {
      barrierLatched := True
      io.sync.barrierImm := d.imm
      stallWait := 4
    }

    // SEND_MSG
    when(d.isSendMsg) {
      io.msgSend.send    := True
      io.msgSend.srcAddr := (src1Val.asUInt.resize(16) |<< 4).resized
      io.msgSend.length  := (src2Val.asUInt.resize(16) |<< 4).resized
      io.msgSend.target  := d.imm(5 downto 0)
      io.msgSend.msgType := d.imm(8 downto 6)
    }

    // === L2直接访问 ===

    // L2_LOAD_V: 从L2读128-bit向量到L1
    when(d.isL2LoadV) {
      val l2Addr = (src1Val.asUInt.resize(23) + immSext.asUInt.resize(23)) |<< 4
      io.l2.req  := True
      io.l2.wr   := False
      io.l2.addr := l2Addr.resized
      // 锁存请求参数
      l2ReqReg         := True
      l2WrReg          := False
      l2AddrReg        := l2Addr.resized
      l2PendingL1Write := True
      l2L1AddrReg      := (dstVal.asUInt.resize(16) |<< 4).resized
      l2WrDataLatched  := False
      l2WrReadPending  := False
      stallWait        := 5
    }

    // L2_STORE_V: 将L1的128-bit向量写入L2
    when(d.isL2StoreV) {
      val l2Addr = (src1Val.asUInt.resize(23) + immSext.asUInt.resize(23)) |<< 4
      // 先锁存请求参数；真正的 L2 写请求要等到 L1 向量数据锁存完成后再发出。
      l2ReqReg         := True
      l2WrReg          := True
      l2AddrReg        := l2Addr.resized
      l2WrSrcAddrReg   := (src2Val.asUInt.resize(16) |<< 4).resized
      l2PendingL1Write := False
      l2WrDataLatched  := False
      l2WrReadPending  := False
      stallWait        := 5
    }
  }

  // ==================== ARGMAX/ARGMIN 延迟写 R[dst+1] ====================
  // 放在 execute 块之外, 利用 SpinalHDL 最后赋值生效语义确保优先级
  // 这样在 flush 周期(bubble)就能执行写回, 不会劫持下一条有效指令
  when(argWritePending) {
    regFile.io.wen   := True
    regFile.io.waddr := argWriteAddr
    regFile.io.wdata := argWriteData
    argWritePending  := False
  }

  // ==================== Debug 寄存器写入 ====================
  // 仅允许在未启动或已 HALT 状态下写入，避免污染运行中的架构状态。
  when(io.debugRegWr && (!running || haltedReg)) {
    regFile.io.wen   := True
    regFile.io.waddr := io.debugRegAddr
    regFile.io.wdata := io.debugRegData
  }

  // ==================== Stop 逻辑 ====================
  // 当 stop 拉高且当前指令完成(未 stall)时, 设置 halted 状态
  when(io.stop && running && !isStalled) {
    haltedReg := True
  }

  // ==================== PC 更新逻辑 ====================
  when(running && !haltedReg && !isStalled) {
    when(deValid && !flushNext) {
      // 正常递进: pc + 1
      pc := pc + 1

      when(branchTaken) {
        when(d.isCall) {
          pc := d.imm.resize(cfg.iramAddrWidth)
        } elsewhen(d.isRet) {
          pc := ras((rasPtr - 1).resized)
        } otherwise {
          // BRANCH/BRANCH_IF: 目标 = pc + sign_extend(imm)
          val target = (pc.asSInt.resize(cfg.iramAddrWidth + 1) + branchOffset).asUInt.resize(cfg.iramAddrWidth)
          pc := target
        }
        flushNext := True
      }

      when(loopJumpBack) {
        pc := loopStack.io.topPc
        flushNext := True
      }

      when(d.isHalt) {
        pc := pc
      }
    } elsewhen(flushNext) {
      // Bubble 周期: 清除 flush, 下一拍 DE 可执行
      flushNext := False
      deValid   := True
    } otherwise {
      // start 后第一拍: 等待 readSync
      deValid := True
    }
  }

  // ==================== Fetch 地址 (nextPc) 修正 ====================
  // 分支发生时，readSync 地址需要用分支目标
  when(running && !haltedReg && deValid && !flushNext && !isStalled && branchTaken) {
    when(d.isCall) {
      nextPc := d.imm.resize(cfg.iramAddrWidth)
    } elsewhen(d.isRet) {
      nextPc := ras((rasPtr - 1).resized)
    } otherwise {
      val target = (pc.asSInt.resize(cfg.iramAddrWidth + 1) + branchOffset).asUInt.resize(cfg.iramAddrWidth)
      nextPc := target
    }
  } elsewhen(running && !haltedReg && deValid && !flushNext && loopJumpBack) {
    nextPc := loopStack.io.topPc
  }

  // ==================== 形式验证 ====================
  GenerationFlags.formal {
    import spinal.core.formal._
    assumeInitial(clockDomain.isResetActive)

    // P2: PC 必须在 IRAM 地址空间内
    // 使用扩展位宽比较, 避免 iramDepth == 2^addrWidth 时字面量溢出
    assert(pc.resize(pc.getWidth + 1) < U(cfg.iramDepth, pc.getWidth + 1 bits))

    // P3: RAS 指针在有效范围 [0, 4]
    assert(rasPtr <= 4)
  }
}
