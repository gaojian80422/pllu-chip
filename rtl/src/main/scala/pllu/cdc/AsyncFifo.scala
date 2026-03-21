package pllu.cdc

import spinal.core._

/** 异步 FIFO：Gray 码指针同步，真正双时钟域实现
  *
  * 标准异步 FIFO 设计：
  *   - 写域（pushCd）：维护二进制写指针 → Gray 码 → 2FF 同步到读域
  *   - 读域（popCd）：维护二进制读指针 → Gray 码 → 2FF 同步到写域
  *   - 满判断：本地写 Gray vs 同步的读 Gray（top 2 bits 反转，其余相同）
  *   - 空判断：本地读 Gray vs 同步的写 Gray（完全相同）
  *   - 双端口 Mem：写在 pushCd，读在 popCd
  *
  * 当 pushCd/popCd 为 None 时使用组件默认时钟域（向后兼容）。
  *
  * @param dataWidth 数据位宽
  * @param depth     FIFO 深度，必须是 2 的幂且 >= 4
  * @param pushCd    写时钟域（None 表示使用组件默认时钟域）
  * @param popCd     读时钟域（None 表示使用组件默认时钟域）
  */
case class AsyncFifo(
    dataWidth: Int = 8,
    depth: Int = 8,
    pushCd: Option[ClockDomain] = None,
    popCd: Option[ClockDomain] = None
) extends Component {
  require(isPow2(depth) && depth >= 4, s"depth must be power of 2 and >= 4, got $depth")

  val addrWidth = log2Up(depth)

  val io = new Bundle {
    val push  = in  Bool()
    val din   = in  Bits(dataWidth bits)
    val full  = out Bool()
    val pop   = in  Bool()
    val dout  = out Bits(dataWidth bits)
    val empty = out Bool()
  }

  // --- 双端口存储 ---
  val mem = Mem(Bits(dataWidth bits), wordCount = depth)

  // --- bin -> Gray 转换 ---
  def binToGray(bin: UInt): Bits = (bin ^ (bin |>> 1)).asBits

  // 判断是否真正跨时钟域
  val isCrossDomain = pushCd.isDefined || popCd.isDefined

  // 获取实际时钟域
  val wrClockDomain: ClockDomain = pushCd.getOrElse(clockDomain)
  val rdClockDomain: ClockDomain = popCd.getOrElse(clockDomain)

  // =========================================================================
  // 写域（pushCd）
  // =========================================================================
  val pushArea = new ClockingArea(wrClockDomain) {
    val wrPtr     = Reg(UInt((addrWidth + 1) bits)) init(0)
    val wrPtrGray = Reg(Bits((addrWidth + 1) bits)) init(0)

    // 从读域同步过来的读指针 Gray 码（2FF 同步器）
    val rdPtrGraySync0 = Reg(Bits((addrWidth + 1) bits)) init(0)
    rdPtrGraySync0.addAttribute("ASYNC_REG", "TRUE")
    rdPtrGraySync0.addTag(crossClockDomain)
    val rdPtrGraySync1 = Reg(Bits((addrWidth + 1) bits)) init(0)
    rdPtrGraySync1.addAttribute("ASYNC_REG", "TRUE")

    // 满判断: Gray 码高 2 位不同，其余相同
    val fullFlag = Bool()
    fullFlag := (wrPtrGray(addrWidth) =/= rdPtrGraySync1(addrWidth)) &&
                (wrPtrGray(addrWidth - 1) =/= rdPtrGraySync1(addrWidth - 1)) &&
                (wrPtrGray(addrWidth - 2 downto 0) === rdPtrGraySync1(addrWidth - 2 downto 0))

    // 写操作
    when(io.push && !fullFlag) {
      mem.write(wrPtr(addrWidth - 1 downto 0), io.din)
      val wrPtrNext = wrPtr + 1
      wrPtr     := wrPtrNext
      wrPtrGray := binToGray(wrPtrNext)
    }
  }

  io.full := pushArea.fullFlag

  // =========================================================================
  // 读域（popCd）
  // =========================================================================
  val popArea = new ClockingArea(rdClockDomain) {
    val rdPtr     = Reg(UInt((addrWidth + 1) bits)) init(0)
    val rdPtrGray = Reg(Bits((addrWidth + 1) bits)) init(0)

    // 从写域同步过来的写指针 Gray 码（2FF 同步器）
    val wrPtrGraySync0 = Reg(Bits((addrWidth + 1) bits)) init(0)
    wrPtrGraySync0.addAttribute("ASYNC_REG", "TRUE")
    wrPtrGraySync0.addTag(crossClockDomain)
    val wrPtrGraySync1 = Reg(Bits((addrWidth + 1) bits)) init(0)
    wrPtrGraySync1.addAttribute("ASYNC_REG", "TRUE")

    // 空判断: Gray 码完全相同
    val emptyFlag = Bool()
    emptyFlag := (rdPtrGray === wrPtrGraySync1)

    // 异步读（组合逻辑读，适用于 FPGA 分布式 RAM）
    io.dout := mem.readAsync(rdPtr(addrWidth - 1 downto 0))

    // 读操作
    when(io.pop && !emptyFlag) {
      val rdPtrNext = rdPtr + 1
      rdPtr     := rdPtrNext
      rdPtrGray := binToGray(rdPtrNext)
    }
  }

  io.empty := popArea.emptyFlag

  // =========================================================================
  // 跨域同步连线
  // =========================================================================
  // 读指针 Gray → 写域同步
  pushArea.rdPtrGraySync0 := popArea.rdPtrGray
  pushArea.rdPtrGraySync1 := pushArea.rdPtrGraySync0

  // 写指针 Gray → 读域同步
  popArea.wrPtrGraySync0 := pushArea.wrPtrGray
  popArea.wrPtrGraySync1 := popArea.wrPtrGraySync0

  // =========================================================================
  // 形式验证断言
  // =========================================================================
  GenerationFlags.formal {
    // 仅在同时钟域（默认模式）下进行形式验证
    if (!isCrossDomain) {
      assumeInitial(clockDomain.isResetActive)

      // Gray 码与二进制指针一致性
      assert(pushArea.wrPtrGray === binToGray(pushArea.wrPtr))
      assert(popArea.rdPtrGray === binToGray(popArea.rdPtr))
      // 元素数量不超过 depth
      assert((pushArea.wrPtr - popArea.rdPtr) <= depth)
    }
  }

  private def isPow2(n: Int): Boolean = n > 0 && (n & (n - 1)) == 0
}
