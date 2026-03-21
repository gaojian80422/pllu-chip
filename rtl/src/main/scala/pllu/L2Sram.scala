package pllu

import spinal.core._

/** L2 SRAM: 8MB 32-bank 三端口优先级仲裁
  *
  * hardware_spec.md §4.6:
  *   - 8MB, 32 bank × 256KB
  *   - 3 端口: DMA (最高) > PLLU (中) > RISC-V (最低)
  *   - Phase 1 简化: 全局单端口仲裁（不做 bank 级并行）
  *   - 128-bit 数据宽度, 每周期读写一个 128-bit word
  *   - word 地址 = byteAddr(22 downto 4)
  */
case class L2Sram(cfg: PlluConfig) extends Component {
  // 8MB = 2^23 字节, 128-bit = 16 字节, 共 2^23 / 16 = 2^19 个 word
  val sizeBytes = cfg.l2SizeKB * 1024
  val wordCount = sizeBytes / 16
  val addrWidth = 23  // 8MB = 23-bit 字节地址

  val io = new Bundle {
    // DMA 端口 (最高优先级)
    val dmaReq    = in  Bool()
    val dmaWr     = in  Bool()
    val dmaAddr   = in  UInt(addrWidth bits)
    val dmaWrData = in  Bits(128 bits)
    val dmaRdData = out Bits(128 bits)
    val dmaGrant  = out Bool()

    // PLLU 端口 (中优先级)
    val plluReq    = in  Bool()
    val plluWr     = in  Bool()
    val plluAddr   = in  UInt(addrWidth bits)
    val plluWrData = in  Bits(128 bits)
    val plluRdData = out Bits(128 bits)
    val plluGrant  = out Bool()

    // RISC-V 端口 (最低优先级，支持字节级写使能）
    val rvReq    = in  Bool()
    val rvWr     = in  Bool()
    val rvAddr   = in  UInt(addrWidth bits)
    val rvWrData = in  Bits(128 bits)
    val rvWrMask = in  Bits(16 bits)   // 字节写使能: 128-bit = 16字节
    val rvRdData = out Bits(128 bits)
    val rvGrant  = out Bool()
  }

  // =========================================================================
  // 存储: 128-bit word
  // =========================================================================
  val mem = Mem(Bits(128 bits), wordCount = wordCount)

  // =========================================================================
  // 优先级仲裁: DMA > PLLU > RISC-V（固定优先级 + RISC-V饥饿防护）
  // =========================================================================
  // RISC-V饥饿防护: 连续200周期被拒后强制授权一次
  val rvStarveCtr  = Reg(UInt(8 bits)) init(0)
  val forceRvGrant = rvStarveCtr >= 200

  val dmaGrantSig  = io.dmaReq && !forceRvGrant
  val plluGrantSig = io.plluReq && !io.dmaReq && !forceRvGrant
  val rvGrantSig   = io.rvReq && (!io.dmaReq && !io.plluReq || forceRvGrant)

  when(io.rvReq && !rvGrantSig) {
    rvStarveCtr := rvStarveCtr + 1
  } otherwise {
    rvStarveCtr := 0
  }

  io.dmaGrant  := dmaGrantSig
  io.plluGrant := plluGrantSig
  io.rvGrant   := rvGrantSig

  // =========================================================================
  // word 地址 = byteAddr(22 downto 4)
  // =========================================================================
  val wordAddrWidth = log2Up(wordCount)

  def toWordAddr(byteAddr: UInt): UInt = byteAddr(addrWidth - 1 downto 4).resize(wordAddrWidth)

  // =========================================================================
  // SRAM 端口复用 (单端口: 每周期一读或一写)
  // =========================================================================
  val sramAddr   = UInt(wordAddrWidth bits)
  val sramWrEn   = Bool()
  val sramWrData = Bits(128 bits)
  val sramWrMask = Bits(16 bits)   // 字节写使能（仅 RV 端口使用部分写）
  val sramUseMask = Bool()         // 是否使用字节写使能

  sramAddr    := U(0, wordAddrWidth bits)
  sramWrEn    := False
  sramWrData  := B(0, 128 bits)
  sramWrMask  := B"16'hFFFF"      // 默认全写
  sramUseMask := False

  when(dmaGrantSig) {
    sramAddr := toWordAddr(io.dmaAddr)
    when(io.dmaWr) {
      sramWrEn   := True
      sramWrData := io.dmaWrData
    }
  } elsewhen(plluGrantSig) {
    sramAddr := toWordAddr(io.plluAddr)
    when(io.plluWr) {
      sramWrEn   := True
      sramWrData := io.plluWrData
    }
  } elsewhen(rvGrantSig) {
    sramAddr := toWordAddr(io.rvAddr)
    when(io.rvWr) {
      sramWrEn    := True
      sramWrData  := io.rvWrData
      sramWrMask  := io.rvWrMask
      sramUseMask := True
    }
  }

  // =========================================================================
  // 读写操作
  // =========================================================================
  val sramRdData = mem.readSync(sramAddr)

  when(sramWrEn) {
    when(sramUseMask) {
      mem.write(sramAddr, sramWrData, mask = sramWrMask)
    } otherwise {
      mem.write(sramAddr, sramWrData)
    }
  }

  // =========================================================================
  // 输出数据路由 (readSync: 数据在下一个时钟沿可用)
  // =========================================================================
  io.dmaRdData  := sramRdData
  io.plluRdData := sramRdData
  io.rvRdData   := sramRdData

  // =========================================================================
  // 形式验证断言
  // =========================================================================
  GenerationFlags.formal {
    assumeInitial(clockDomain.isResetActive)

    // 同一周期最多一个 grant
    val grantCount = dmaGrantSig.asUInt(2 bits) +^ plluGrantSig.asUInt(2 bits) +^ rvGrantSig.asUInt(2 bits)
    assert(grantCount <= 1)
  }
}
