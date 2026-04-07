package pllu

import spinal.core._

/** L1 SRAM 双端口: 端口 A (计算, 时隙调度) + 端口 B (DMA 专用, 无时隙限制)
  *
  * hardware_spec.md v3.0 §4.3:
  *   端口 A: 与 L1Sram 完全相同 (MAC/VEC/Reduce/Sequencer/Debug 时隙复用)
  *   端口 B: scatter DMA 专用, 每 cycle 可读写 128-bit, 无时隙限制
  *   双缓冲: 端口 A 用 activeBuf 侧, 端口 B 用 !activeBuf 侧
  *
  * SpinalHDL Mem 原生支持多端口 readSync/write, 生成真双端口 SRAM。
  */
case class L1SramDualPort(cfg: PlluConfig) extends Component {
  val addrWidth = cfg.l1AddrWidth
  val wordCount = cfg.l1SizeBytes / 16

  val io = new Bundle {
    // ── 端口 A: 计算端口 (时隙调度, 与 L1Sram 完全相同) ──
    val slotCounter = out UInt(3 bits)
    val swap      = in  Bool()
    val activeBuf = out Bool()

    val macRdReq  = in  Bool()
    val macRdAddr = in  UInt(addrWidth bits)
    val macRdData = out Bits(128 bits)
    val macGrant  = out Bool()

    val dmaReq    = in  Bool()
    val dmaWr     = in  Bool()
    val dmaAddr   = in  UInt(addrWidth bits)
    val dmaWrData = in  Bits(128 bits)
    val dmaRdData = out Bits(128 bits)
    val dmaGrant  = out Bool()

    val seqRdReq    = in  Bool()
    val seqWrReq    = in  Bool()
    val seqWrVec    = in  Bool()
    val seqAddr     = in  UInt(addrWidth bits)
    val seqWrData   = in  Bits(16 bits)
    val seqWrVecData = in Bits(128 bits)
    val seqRdData   = out Bits(16 bits)
    val seqRdVec    = out Bits(128 bits)
    val seqGrant    = out Bool()

    val dbgRdReq  = in  Bool()
    val dbgWrReq  = in  Bool()
    val dbgAddr   = in  UInt(addrWidth bits)
    val dbgWrData = in  Bits(32 bits)
    val dbgRdData = out Bits(128 bits)
    val dbgGrant  = out Bool()

    // ── 端口 B: DMA scatter 专用 (无时隙限制) ──
    val dmaB_req    = in  Bool()
    val dmaB_wr     = in  Bool()
    val dmaB_addr   = in  UInt(addrWidth bits)
    val dmaB_wrData = in  Bits(128 bits)
    val dmaB_rdData = out Bits(128 bits)
    val dmaB_grant  = out Bool()
  }

  // =========================================================================
  // 双端口存储
  // =========================================================================
  val mem = Mem(Bits(128 bits), wordCount = wordCount)

  // =========================================================================
  // 时隙计数器 + activeBuf (与 L1Sram 完全相同)
  // =========================================================================
  val slotCounter = Reg(UInt(3 bits)) init(0)
  slotCounter := slotCounter + 1
  io.slotCounter := slotCounter

  val activeBuf = Reg(Bool()) init(False)
  when(io.swap) { activeBuf := ~activeBuf }
  io.activeBuf := activeBuf

  // =========================================================================
  // 地址映射
  // =========================================================================
  def mapAddr(addr: UInt, isDma: Boolean): UInt = {
    val physAddr = UInt(addrWidth bits)
    if (isDma) {
      physAddr := addr
      physAddr(addrWidth - 1) := addr(addrWidth - 1) ^ ~activeBuf
    } else {
      physAddr := addr
      physAddr(addrWidth - 1) := addr(addrWidth - 1) ^ activeBuf
    }
    physAddr(addrWidth - 1 downto 4)
  }

  // =========================================================================
  // 端口 A: 时隙调度逻辑 (与 L1Sram 完全相同)
  // =========================================================================
  val seqRmwPending = Reg(Bool()) init(False)
  val dbgRmwPending = Reg(Bool()) init(False)

  val macSlot    = slotCounter === 0 || slotCounter === 1 || slotCounter === 2 || slotCounter === 4
  val dmaWrSlot  = slotCounter === 3 || slotCounter === 5
  val sharedSlot = slotCounter === 6
  val dbgSlot    = slotCounter === 7

  val macGrantReg = macSlot && io.macRdReq
  val dmaInSharedSlot = sharedSlot && io.dmaReq
  val dmaGrantReg = (dmaWrSlot && io.dmaReq && io.dmaWr) || dmaInSharedSlot
  val seqGrantReg = sharedSlot && !io.dmaReq && (io.seqRdReq || io.seqWrReq || io.seqWrVec)
  val dbgGrantReg = dbgSlot && (io.dbgRdReq || io.dbgWrReq) &&
    !seqRmwPending && !dbgRmwPending

  io.macGrant := macGrantReg
  io.dmaGrant := dmaGrantReg
  io.seqGrant := seqGrantReg
  io.dbgGrant := dbgGrantReg

  // 端口 A SRAM mux
  val portA_addr   = UInt(log2Up(wordCount) bits)
  val portA_wrEn   = Bool()
  val portA_wrData = Bits(128 bits)

  portA_addr   := U(0, log2Up(wordCount) bits)
  portA_wrEn   := False
  portA_wrData := B(0, 128 bits)

  when(macGrantReg) {
    portA_addr := mapAddr(io.macRdAddr, isDma = false)
  } elsewhen(dmaGrantReg) {
    portA_addr := mapAddr(io.dmaAddr, isDma = true)
    when(io.dmaWr) {
      portA_wrEn   := True
      portA_wrData := io.dmaWrData
    }
  } elsewhen(seqGrantReg) {
    portA_addr := mapAddr(io.seqAddr, isDma = false)
  } elsewhen(dbgGrantReg) {
    portA_addr := io.dbgAddr(addrWidth - 1 downto 4).resize(log2Up(wordCount))
  }

  // 端口 A SRAM 读写
  val portA_rdData = mem.readSync(portA_addr)
  when(portA_wrEn) { mem.write(portA_addr, portA_wrData) }

  // Sequencer 16-bit RMW
  val seqRmwAddr  = Reg(UInt(log2Up(wordCount) bits))
  val seqRmwSlice = Reg(UInt(3 bits))
  val seqRmwData  = Reg(Bits(16 bits))

  when(seqGrantReg && io.seqWrReq) {
    seqRmwPending := True
    seqRmwAddr    := mapAddr(io.seqAddr, isDma = false)
    seqRmwSlice   := io.seqAddr(3 downto 1)
    seqRmwData    := io.seqWrData
  }

  when(seqRmwPending) {
    seqRmwPending := False
    portA_addr    := seqRmwAddr
    portA_wrEn    := True
    val modified = Bits(128 bits)
    modified := portA_rdData
    switch(seqRmwSlice) {
      for (i <- 0 until 8) {
        is(i) { modified(i * 16 + 15 downto i * 16) := seqRmwData }
      }
    }
    portA_wrData := modified
  }

  // Debug 32-bit RMW
  val dbgRmwAddr  = Reg(UInt(log2Up(wordCount) bits))
  val dbgRmwSlice = Reg(UInt(2 bits))
  val dbgRmwData  = Reg(Bits(32 bits))

  when(dbgGrantReg && io.dbgWrReq) {
    dbgRmwPending := True
    dbgRmwAddr    := io.dbgAddr(addrWidth - 1 downto 4).resize(log2Up(wordCount))
    dbgRmwSlice   := io.dbgAddr(3 downto 2)
    dbgRmwData    := io.dbgWrData
  }

  when(dbgRmwPending) {
    dbgRmwPending := False
    portA_addr    := dbgRmwAddr
    portA_wrEn    := True
    val modified = Bits(128 bits)
    modified := portA_rdData
    switch(dbgRmwSlice) {
      is(0) { modified(31 downto 0)   := dbgRmwData }
      is(1) { modified(63 downto 32)  := dbgRmwData }
      is(2) { modified(95 downto 64)  := dbgRmwData }
      is(3) { modified(127 downto 96) := dbgRmwData }
    }
    portA_wrData := modified
  }

  // Sequencer 128-bit 向量写
  when(io.seqWrVec && seqGrantReg) {
    portA_addr   := mapAddr(io.seqAddr, isDma = false)
    portA_wrEn   := True
    portA_wrData := io.seqWrVecData
  }

  // 端口 A 输出
  io.macRdData := portA_rdData
  io.dmaRdData := portA_rdData
  io.dbgRdData := portA_rdData

  val seqSliceIdx = RegNext(io.seqAddr(3 downto 1))
  io.seqRdData := portA_rdData.subdivideIn(16 bits)(seqSliceIdx)
  io.seqRdVec  := portA_rdData

  // =========================================================================
  // 端口 B: DMA scatter 专用 (无时隙限制, 每 cycle 可用)
  // =========================================================================
  val portB_wordAddr = UInt(log2Up(wordCount) bits)
  // 端口 B 使用 DMA 侧地址映射 (与 activeBuf 相反的半区)
  portB_wordAddr := mapAddr(io.dmaB_addr, isDma = true)

  // 读: req && !wr 时 readSync
  io.dmaB_rdData := mem.readSync(portB_wordAddr, io.dmaB_req && !io.dmaB_wr)

  // 写: req && wr 时写入
  when(io.dmaB_req && io.dmaB_wr) {
    mem.write(portB_wordAddr, io.dmaB_wrData)
  }

  // Grant: req 后 1 拍返回
  io.dmaB_grant := RegNext(io.dmaB_req, False)

  // =========================================================================
  // 形式验证断言
  // =========================================================================
  GenerationFlags.formal {
    assumeInitial(clockDomain.isResetActive)

    val grantCount = macGrantReg.asUInt(2 bits) +^ dmaGrantReg.asUInt(2 bits) +^
                     seqGrantReg.asUInt(2 bits) +^ dbgGrantReg.asUInt(2 bits)
    assert(grantCount <= 1)

    when(macGrantReg) {
      assert(slotCounter === 0 || slotCounter === 1 || slotCounter === 2 || slotCounter === 4)
    }
    when(dmaGrantReg) {
      assert(slotCounter === 3 || slotCounter === 5 || slotCounter === 6)
    }
    when(seqGrantReg) { assert(slotCounter === 6) }
    when(dbgGrantReg) { assert(slotCounter === 7) }
    assert(slotCounter <= 7)
  }
}
