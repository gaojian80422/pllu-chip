package pllu

import spinal.core._

/** L1 SRAM: 64KB 单端口 + 固定 8 周期时隙调度 + 双缓冲
  *
  * hardware_spec.md 4.3:
  *   - 128-bit (16B) 数据宽度, l1SizeBytes/16 个 word
  *   - 固定时隙调度 (8 周期一轮, 无动态仲裁):
  *       slot 0: MAC 读激活
  *       slot 1: MAC 读权重行1
  *       slot 2: MAC 读权重行2 (预加载)
  *       slot 3: DMA 写
  *       slot 4: MAC 读激活 (下一 128-bit)
  *       slot 5: DMA 写
  *       slot 6: Sequencer/DMA (DMA 优先)
  *       slot 7: Debug 回读/空闲
  *   - 双缓冲:
  *       计算侧: phys_addr = addr ^ (active_buf << 15)
  *       DMA 侧: phys_addr = addr ^ ((1-active_buf) << 15)
  */
case class L1Sram(cfg: PlluConfig) extends Component {
  val addrWidth = cfg.l1AddrWidth  // 16 for 64KB, 15 for 32KB
  val wordCount = cfg.l1SizeBytes / 16  // 128-bit word 数量

  val io = new Bundle {
    // 时隙计数器
    val slotCounter = out UInt(3 bits)
    // 双缓冲控制
    val swap      = in  Bool()
    val activeBuf = out Bool()

    // MAC 端口 (slot 0,1,2,4 — 只读 128-bit)
    val macRdReq  = in  Bool()
    val macRdAddr = in  UInt(addrWidth bits)
    val macRdData = out Bits(128 bits)
    val macGrant  = out Bool()

    // DMA 端口 (slot 3,5 仅写; slot 6 读写)
    val dmaReq    = in  Bool()
    val dmaWr     = in  Bool()           // 0=读, 1=写
    val dmaAddr   = in  UInt(addrWidth bits)
    val dmaWrData = in  Bits(128 bits)
    val dmaRdData = out Bits(128 bits)
    val dmaGrant  = out Bool()

    // Sequencer 端口 (slot 6, DMA 优先)
    val seqRdReq    = in  Bool()
    val seqWrReq    = in  Bool()
    val seqWrVec    = in  Bool()           // 128-bit向量写请求 (L2_LOAD_V)
    val seqAddr     = in  UInt(addrWidth bits)
    val seqWrData   = in  Bits(16 bits)
    val seqWrVecData = in Bits(128 bits)   // 128-bit向量写数据
    val seqRdData   = out Bits(16 bits)
    val seqRdVec    = out Bits(128 bits)   // 128-bit向量读数据 (L2_STORE_V)
    val seqGrant    = out Bool()

    // Debug 端口 (slot 7 — 32-bit 读写, 原始物理字节地址)
    val dbgRdReq  = in  Bool()
    val dbgWrReq  = in  Bool()
    val dbgAddr   = in  UInt(addrWidth bits)
    val dbgWrData = in  Bits(32 bits)
    val dbgRdData = out Bits(128 bits)
    val dbgGrant  = out Bool()
  }

  // =========================================================================
  // 存储: 128-bit word
  // =========================================================================
  val mem = Mem(Bits(128 bits), wordCount = wordCount)

  // =========================================================================
  // 3-bit 时隙计数器, 自由运行 0-7
  // =========================================================================
  val slotCounter = Reg(UInt(3 bits)) init(0)
  slotCounter := slotCounter + 1  // 自动 0-7 wrap
  io.slotCounter := slotCounter

  // =========================================================================
  // active_buf 寄存器
  // =========================================================================
  val activeBuf = Reg(Bool()) init(False)
  when(io.swap) {
    activeBuf := ~activeBuf
  }
  io.activeBuf := activeBuf

  // =========================================================================
  // 地址映射: 字节地址 -> 128-bit word 索引
  // =========================================================================
  // 计算侧: phys = addr ^ (activeBuf << 15)
  // DMA 侧: phys = addr ^ ((1-activeBuf) << 15)
  // 返回 word 索引 = physAddr(addrWidth-1 downto 4)
  def mapAddr(addr: UInt, isDma: Boolean): UInt = {
    val physAddr = UInt(addrWidth bits)
    if (isDma) {
      // DMA 侧: XOR bit(addrWidth-1) with NOT activeBuf
      physAddr := addr
      physAddr(addrWidth - 1) := addr(addrWidth - 1) ^ ~activeBuf
    } else {
      // 计算侧: XOR bit(addrWidth-1) with activeBuf
      physAddr := addr
      physAddr(addrWidth - 1) := addr(addrWidth - 1) ^ activeBuf
    }
    physAddr(addrWidth - 1 downto 4)  // word 索引
  }

  // =========================================================================
  // Sequencer / Debug read-modify-write 状态 (前置声明, grant逻辑需引用)
  // =========================================================================
  val seqRmwPending = Reg(Bool()) init(False)
  val dbgRmwPending = Reg(Bool()) init(False)

  // =========================================================================
  // Grant 逻辑
  // =========================================================================
  val macSlot  = slotCounter === 0 || slotCounter === 1 || slotCounter === 2 || slotCounter === 4
  val dmaWrSlot = slotCounter === 3 || slotCounter === 5
  val sharedSlot = slotCounter === 6
  val dbgSlot  = slotCounter === 7

  val macGrantReg  = Bool()
  val dmaGrantReg  = Bool()
  val seqGrantReg  = Bool()
  val dbgGrantReg  = Bool()

  // MAC: slot 0/1/2/4, req 有效时 grant
  macGrantReg := macSlot && io.macRdReq

  // ── slot 6 starvation guard (HJ-D9 fix, Step 146) ──
  // 防止 DMA 持续抢占 slot 6 致 Seq (macWriteback/vecFp16/lutWrite/reduceWrite) 永不 grant 死锁。
  val seqAnyReq = io.seqRdReq || io.seqWrReq || io.seqWrVec
  val starveThreshold = U(4, 4 bits)
  val seqStarveCnt = Reg(UInt(4 bits)) init(0)
  val seqForcePrio = seqStarveCnt >= starveThreshold

  // DMA write: slot 3/5
  // DMA read/write + Seq: slot 6 (DMA 默认优先, 但 starvation guard 可反转)
  val dmaInSharedSlot = sharedSlot && io.dmaReq && !seqForcePrio
  dmaGrantReg := (dmaWrSlot && io.dmaReq && io.dmaWr) || dmaInSharedSlot

  // Sequencer: slot 6, DMA 不请求 OR starvation guard 触发
  seqGrantReg := sharedSlot && seqAnyReq && (!io.dmaReq || seqForcePrio)

  when(sharedSlot) {
    when(seqGrantReg) {
      seqStarveCnt := 0
    } elsewhen(seqAnyReq && io.dmaReq) {
      when(seqStarveCnt =/= seqStarveCnt.maxValue) {
        seqStarveCnt := seqStarveCnt + 1
      }
    }
  }

  // Debug: slot 7 (RMW pending 时抑制, 防止地址被劫持返回脏数据)
  dbgGrantReg := dbgSlot && (io.dbgRdReq || io.dbgWrReq) &&
    !seqRmwPending && !dbgRmwPending

  io.macGrant := macGrantReg
  io.dmaGrant := dmaGrantReg
  io.seqGrant := seqGrantReg
  io.dbgGrant := dbgGrantReg

  // =========================================================================
  // SRAM 端口复用 (单端口: 每周期一读或一写)
  // =========================================================================
  val sramAddr  = UInt(log2Up(wordCount) bits)
  val sramWrEn  = Bool()
  val sramWrData = Bits(128 bits)
  val sramRdData = Bits(128 bits)

  sramAddr   := U(0, log2Up(wordCount) bits)
  sramWrEn   := False
  sramWrData := B(0, 128 bits)

  // 读优先级: 同一时隙只有一个 requestor
  when(macGrantReg) {
    // MAC 读 (计算侧地址映射)
    sramAddr := mapAddr(io.macRdAddr, isDma = false)
  } elsewhen(dmaGrantReg) {
    // DMA 读写 (DMA 侧地址映射)
    sramAddr := mapAddr(io.dmaAddr, isDma = true)
    when(io.dmaWr) {
      sramWrEn   := True
      sramWrData := io.dmaWrData
    }
  } elsewhen(seqGrantReg) {
    // Sequencer 读写 (计算侧地址映射)
    val wordIdx = mapAddr(io.seqAddr, isDma = false)
    sramAddr := wordIdx
    when(io.seqWrReq) {
      // 16-bit 写: read-modify-write
      // 先读整个 128-bit word, 然后在下一个周期写回 (简化: 直接写全 word, 仅修改对应 16-bit)
      // 使用 mask write 方式: 读取当前值, 修改 16-bit slice, 写回
      // SpinalHDL Mem 不支持 byte-level mask, 使用 read-modify-write
      // 注意: 这里用 readSync + 下一周期写回的方式比较复杂
      // 简化方案: 用 mem.readWriteSync 实现
      sramWrEn := False  // 读阶段, 写在第二拍 (见下方 seqRmw 逻辑)
    }
  } elsewhen(dbgGrantReg) {
    // Debug 访问使用原始物理地址，便于显式装载双缓冲两半区
    sramAddr := io.dbgAddr(addrWidth - 1 downto 4).resize(log2Up(wordCount))
  }

  // =========================================================================
  // SRAM 读写
  // =========================================================================
  sramRdData := mem.readSync(sramAddr)

  when(sramWrEn) {
    mem.write(sramAddr, sramWrData)
  }

  // =========================================================================
  // Sequencer 16-bit read-modify-write
  // =========================================================================
  // Sequencer 写需要 2 个周期:
  //   周期 N (slot 6): 读取 128-bit word → sramRdData 下一周期可用
  //   周期 N+1: 修改 16-bit slice, 写回
  // 使用寄存器记录待写状态 (seqRmwPending 已在 Grant 逻辑前声明)
  val seqRmwAddr    = Reg(UInt(log2Up(wordCount) bits))
  val seqRmwSlice   = Reg(UInt(3 bits))  // addr(3 downto 1) 选择 16-bit
  val seqRmwData    = Reg(Bits(16 bits))

  when(seqGrantReg && io.seqWrReq) {
    seqRmwPending := True
    seqRmwAddr    := mapAddr(io.seqAddr, isDma = false)
    seqRmwSlice   := io.seqAddr(3 downto 1)
    seqRmwData    := io.seqWrData
  }

  // 第二拍: 执行 modify-write (在 slot 7, 利用 debug 空闲时隙)
  // 如果 debug 同时请求... debug 优先级低, rmw 优先
  when(seqRmwPending) {
    seqRmwPending := False
    // 覆盖 sramAddr/sramWrEn/sramWrData
    sramAddr   := seqRmwAddr
    sramWrEn   := True
    // 修改 128-bit 中的 16-bit slice
    val modified = Bits(128 bits)
    modified := sramRdData  // 上一拍读到的值
    switch(seqRmwSlice) {
      for (i <- 0 until 8) {
        is(i) { modified(i * 16 + 15 downto i * 16) := seqRmwData }
      }
    }
    sramWrData := modified
  }

  // Debug 32-bit read-modify-write
  //   周期 N (slot 7):   读取目标 128-bit word
  //   周期 N+1:          修改对应 32-bit slice 并写回
  val dbgRmwAddr  = Reg(UInt(log2Up(wordCount) bits))
  val dbgRmwSlice = Reg(UInt(2 bits))  // addr(3 downto 2) 选择 32-bit lane
  val dbgRmwData  = Reg(Bits(32 bits))

  when(dbgGrantReg && io.dbgWrReq) {
    dbgRmwPending := True
    dbgRmwAddr    := io.dbgAddr(addrWidth - 1 downto 4).resize(log2Up(wordCount))
    dbgRmwSlice   := io.dbgAddr(3 downto 2)
    dbgRmwData    := io.dbgWrData
  }

  when(dbgRmwPending) {
    dbgRmwPending := False
    sramAddr      := dbgRmwAddr
    sramWrEn      := True
    val modified = Bits(128 bits)
    modified := sramRdData
    switch(dbgRmwSlice) {
      is(0) { modified(31 downto 0) := dbgRmwData }
      is(1) { modified(63 downto 32) := dbgRmwData }
      is(2) { modified(95 downto 64) := dbgRmwData }
      is(3) { modified(127 downto 96) := dbgRmwData }
    }
    sramWrData := modified
  }

  // Sequencer 128-bit 向量写 (L2_LOAD_V完成后整体写入, 利用slot 6)
  when(io.seqWrVec && seqGrantReg) {
    sramAddr   := mapAddr(io.seqAddr, isDma = false)
    sramWrEn   := True
    sramWrData := io.seqWrVecData
  }

  // =========================================================================
  // 输出数据路由
  // =========================================================================
  // readSync: 数据在下一个时钟沿可用
  // 输出连接到 sramRdData (1 拍延迟)
  io.macRdData := sramRdData
  io.dmaRdData := sramRdData
  io.dbgRdData := sramRdData

  // Sequencer 16-bit 读: 从 128-bit word 中按 addr(3 downto 1) 提取
  val seqSliceIdx = RegNext(io.seqAddr(3 downto 1))
  io.seqRdData := sramRdData.subdivideIn(16 bits)(seqSliceIdx)

  // Sequencer 128-bit 向量读: 暴露完整 sramRdData (slot 6 读后下一拍有效)
  io.seqRdVec := sramRdData

  // =========================================================================
  // 形式验证断言
  // =========================================================================
  GenerationFlags.formal {
    assumeInitial(clockDomain.isResetActive)

    // 同一周期最多一个 grant
    val grantCount = macGrantReg.asUInt(2 bits) +^ dmaGrantReg.asUInt(2 bits) +^
                     seqGrantReg.asUInt(2 bits) +^ dbgGrantReg.asUInt(2 bits)
    assert(grantCount <= 1)

    // MAC grant 只在 MAC slots (0,1,2,4)
    when(macGrantReg) {
      assert(slotCounter === 0 || slotCounter === 1 || slotCounter === 2 || slotCounter === 4)
    }

    // DMA grant 只在 DMA/Seq slots (3,5,6)
    when(dmaGrantReg) {
      assert(slotCounter === 3 || slotCounter === 5 || slotCounter === 6)
    }

    // Seq grant 只在 slot 6
    when(seqGrantReg) {
      assert(slotCounter === 6)
    }

    // Debug grant 只在 slot 7
    when(dbgGrantReg) {
      assert(slotCounter === 7)
    }

    // slotCounter 总是 0-7 (3-bit 自然保证，但明确断言)
    assert(slotCounter <= 7)
  }
}
