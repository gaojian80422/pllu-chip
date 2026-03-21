package pllu

import spinal.core._

/** L2 SRAM: bank 级并行三端口优先级仲裁
  *
  * hardware_spec.md §4.6:
  *   - 8MB (可配), nBanks 个 bank
  *   - 3 端口: DMA (最高) > PLLU (中) > RISC-V (最低)
  *   - 不同 bank 可同周期并发服务不同端口
  *   - 128-bit 数据宽度, 每周期每 bank 读写一个 128-bit word
  *   - word 地址 = byteAddr(addrWidth-1 downto 4)
  *   - bank 选择: bankIdx = byteAddr(addrWidth-1 downto log2(bankSizeBytes)) 的低 log2(nBanks) 位
  *
  * l2Banks=1 时退化为全局单端口仲裁（与原始实现等价）。
  */
case class L2Sram(cfg: PlluConfig) extends Component {
  val sizeBytes     = cfg.l2SizeKB * 1024
  val nBanks        = cfg.l2Banks
  val bankSizeBytes = sizeBytes / nBanks
  val bankWordCount = bankSizeBytes / 16      // 每 bank 的 128-bit word 数
  val wordCount     = sizeBytes / 16          // 总 word 数
  val addrWidth     = 23                      // 8MB = 23-bit 字节地址空间（固定，与外部接口匹配）

  require(isPow2(nBanks), s"l2Banks($nBanks) 必须是2的幂")
  require(bankSizeBytes >= 16, s"bank 太小: $bankSizeBytes 字节")

  val bankBits      = log2Up(nBanks)          // bank 索引位数 (nBanks=1 时为 0)
  val bankAddrWidth = log2Up(bankWordCount)   // bank 内 word 地址位数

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
  // 地址解析
  // =========================================================================
  // word 地址 = byteAddr(addrWidth-1 downto 4)
  // bank 索引 = word 地址的高 bankBits 位
  // bank 内地址 = word 地址的低 bankAddrWidth 位
  //
  // 地址布局 (字节地址):
  //   [addrWidth-1 : 4]  = word 地址
  //   word 地址中:
  //     [wordAddrWidth-1 : bankAddrWidth] = bankIdx (共 bankBits 位)
  //     [bankAddrWidth-1 : 0]             = bank 内 word 地址
  //   [3:0] = 字节内偏移 (128-bit word 的 16 字节)
  //
  // 即: bankIdx = byteAddr(addrWidth-1 downto 4+bankAddrWidth) 的低 bankBits 位
  // 注意: 当 nBanks=1 时 bankBits=0, 不需要 bank 选择

  def toBankIdx(byteAddr: UInt): UInt = {
    if (nBanks == 1) {
      U(0, 0 bits)
    } else {
      byteAddr(4 + bankAddrWidth + bankBits - 1 downto 4 + bankAddrWidth).resize(bankBits)
    }
  }

  def toBankWordAddr(byteAddr: UInt): UInt = {
    byteAddr(4 + bankAddrWidth - 1 downto 4).resize(bankAddrWidth)
  }

  // =========================================================================
  // 每 bank 的存储和仲裁
  // =========================================================================
  val banks = for (b <- 0 until nBanks) yield new Area {
    val mem = Mem(Bits(128 bits), wordCount = bankWordCount)

    // 各端口对本 bank 的请求
    val dmaHit  = if (nBanks == 1) io.dmaReq  else io.dmaReq  && toBankIdx(io.dmaAddr)  === U(b, bankBits bits)
    val plluHit = if (nBanks == 1) io.plluReq else io.plluReq && toBankIdx(io.plluAddr) === U(b, bankBits bits)
    val rvHit   = if (nBanks == 1) io.rvReq   else io.rvReq   && toBankIdx(io.rvAddr)   === U(b, bankBits bits)

    // 优先级仲裁: DMA > PLLU > RV（+ RISC-V 饥饿防护）
    val rvStarveCtr  = Reg(UInt(8 bits)) init(0)
    val forceRvGrant = rvStarveCtr >= 200

    val dmaGrant  = dmaHit && !forceRvGrant
    val plluGrant = plluHit && !dmaHit && !forceRvGrant
    val rvGrant   = rvHit && (!dmaHit && !plluHit || forceRvGrant)

    when(rvHit && !rvGrant) {
      rvStarveCtr := rvStarveCtr + 1
    } otherwise {
      rvStarveCtr := 0
    }

    // SRAM 端口复用
    val sramAddr    = UInt(bankAddrWidth bits)
    val sramWrEn    = Bool()
    val sramWrData  = Bits(128 bits)
    val sramWrMask  = Bits(16 bits)
    val sramUseMask = Bool()

    sramAddr    := U(0, bankAddrWidth bits)
    sramWrEn    := False
    sramWrData  := B(0, 128 bits)
    sramWrMask  := B"16'hFFFF"
    sramUseMask := False

    when(dmaGrant) {
      sramAddr := toBankWordAddr(io.dmaAddr)
      when(io.dmaWr) {
        sramWrEn   := True
        sramWrData := io.dmaWrData
      }
    } elsewhen(plluGrant) {
      sramAddr := toBankWordAddr(io.plluAddr)
      when(io.plluWr) {
        sramWrEn   := True
        sramWrData := io.plluWrData
      }
    } elsewhen(rvGrant) {
      sramAddr := toBankWordAddr(io.rvAddr)
      when(io.rvWr) {
        sramWrEn    := True
        sramWrData  := io.rvWrData
        sramWrMask  := io.rvWrMask
        sramUseMask := True
      }
    }

    // 读写操作
    val rdData = mem.readSync(sramAddr)

    when(sramWrEn) {
      when(sramUseMask) {
        mem.write(sramAddr, sramWrData, mask = sramWrMask)
      } otherwise {
        mem.write(sramAddr, sramWrData)
      }
    }
  }

  // =========================================================================
  // Grant 信号: 只要请求的 bank 获得授权就 grant
  // =========================================================================
  if (nBanks == 1) {
    // 单 bank: 直接连接
    io.dmaGrant  := banks(0).dmaGrant
    io.plluGrant := banks(0).plluGrant
    io.rvGrant   := banks(0).rvGrant
  } else {
    // 多 bank: 对应 bank 的 grant
    val dmaBankIdx  = toBankIdx(io.dmaAddr)
    val plluBankIdx = toBankIdx(io.plluAddr)
    val rvBankIdx   = toBankIdx(io.rvAddr)

    io.dmaGrant  := False
    io.plluGrant := False
    io.rvGrant   := False

    for (b <- 0 until nBanks) {
      when(io.dmaReq && dmaBankIdx === U(b, bankBits bits)) {
        io.dmaGrant := banks(b).dmaGrant
      }
      when(io.plluReq && plluBankIdx === U(b, bankBits bits)) {
        io.plluGrant := banks(b).plluGrant
      }
      when(io.rvReq && rvBankIdx === U(b, bankBits bits)) {
        io.rvGrant := banks(b).rvGrant
      }
    }
  }

  // =========================================================================
  // 读数据路由 (readSync: 数据在下一个时钟沿可用)
  // 需要锁存当前周期每个端口访问的 bankIdx, 下一周期用来选择 rdData
  // =========================================================================
  if (nBanks == 1) {
    io.dmaRdData  := banks(0).rdData
    io.plluRdData := banks(0).rdData
    io.rvRdData   := banks(0).rdData
  } else {
    // 锁存上一周期的 bank 索引（readSync 延迟一拍）
    val dmaRdBankIdx  = RegNext(toBankIdx(io.dmaAddr))  init(0)
    val plluRdBankIdx = RegNext(toBankIdx(io.plluAddr)) init(0)
    val rvRdBankIdx   = RegNext(toBankIdx(io.rvAddr))   init(0)

    // 多路选择读数据
    io.dmaRdData  := B(0, 128 bits)
    io.plluRdData := B(0, 128 bits)
    io.rvRdData   := B(0, 128 bits)

    for (b <- 0 until nBanks) {
      when(dmaRdBankIdx === U(b, bankBits bits)) {
        io.dmaRdData := banks(b).rdData
      }
      when(plluRdBankIdx === U(b, bankBits bits)) {
        io.plluRdData := banks(b).rdData
      }
      when(rvRdBankIdx === U(b, bankBits bits)) {
        io.rvRdData := banks(b).rdData
      }
    }
  }

  // =========================================================================
  // 形式验证断言
  // =========================================================================
  GenerationFlags.formal {
    assumeInitial(clockDomain.isResetActive)

    // 每个 bank 内同一周期最多一个 grant
    for (b <- 0 until nBanks) {
      val grantCount = banks(b).dmaGrant.asUInt(2 bits) +^
                       banks(b).plluGrant.asUInt(2 bits) +^
                       banks(b).rvGrant.asUInt(2 bits)
      assert(grantCount <= 1)
    }
  }
}
