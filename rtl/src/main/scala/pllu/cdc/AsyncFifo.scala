package pllu.cdc

import spinal.core._

/** 异步 FIFO：Gray 码指针同步，双时钟域安全
  *
  * Phase 1 Sub3: 单时钟域实现（双时钟集成在 Sub5）
  * 使用 Gray 码指针 + 2 级同步器避免亚稳态
  *
  * @param dataWidth 数据位宽
  * @param depth     FIFO 深度，必须是 2 的幂且 >= 4
  */
case class AsyncFifo(dataWidth: Int = 8, depth: Int = 8) extends Component {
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

  // --- 存储 ---
  val mem = Mem(Bits(dataWidth bits), wordCount = depth)

  // --- 二进制指针 (addrWidth+1 bits, 高位用于 full/empty 判定) ---
  val wrPtr = Reg(UInt((addrWidth + 1) bits)) init(0)
  val rdPtr = Reg(UInt((addrWidth + 1) bits)) init(0)

  // --- bin -> Gray 转换 ---
  def binToGray(bin: UInt): Bits = (bin ^ (bin |>> 1)).asBits

  val wrPtrGray = Reg(Bits((addrWidth + 1) bits)) init(0)
  val rdPtrGray = Reg(Bits((addrWidth + 1) bits)) init(0)

  // --- 2 级同步寄存器 (单时钟域用 RegNext 链) ---
  // 写侧同步读指针 Gray
  val rdPtrGraySync0 = RegNext(rdPtrGray, init = B(0, addrWidth + 1 bits))
    .addAttribute("ASYNC_REG", "TRUE")
  val rdPtrGraySync1 = RegNext(rdPtrGraySync0, init = B(0, addrWidth + 1 bits))
    .addAttribute("ASYNC_REG", "TRUE")

  // 读侧同步写指针 Gray
  val wrPtrGraySync0 = RegNext(wrPtrGray, init = B(0, addrWidth + 1 bits))
    .addAttribute("ASYNC_REG", "TRUE")
  val wrPtrGraySync1 = RegNext(wrPtrGraySync0, init = B(0, addrWidth + 1 bits))
    .addAttribute("ASYNC_REG", "TRUE")

  // --- Full 判定: Gray 码高 2 位不同，其余相同 ---
  val fullFlag = Bool()
  fullFlag := (wrPtrGray(addrWidth) =/= rdPtrGraySync1(addrWidth)) &&
              (wrPtrGray(addrWidth - 1) =/= rdPtrGraySync1(addrWidth - 1)) &&
              (wrPtrGray(addrWidth - 2 downto 0) === rdPtrGraySync1(addrWidth - 2 downto 0))
  io.full := fullFlag

  // --- Empty 判定: Gray 码完全相同 ---
  val emptyFlag = Bool()
  emptyFlag := (rdPtrGray === wrPtrGraySync1)
  io.empty := emptyFlag

  // --- 写操作 ---
  when(io.push && !fullFlag) {
    mem.write(wrPtr(addrWidth - 1 downto 0), io.din)
    val wrPtrNext = wrPtr + 1
    wrPtr     := wrPtrNext
    wrPtrGray := binToGray(wrPtrNext)
  }

  // --- 读操作 (异步读) ---
  io.dout := mem.readAsync(rdPtr(addrWidth - 1 downto 0))

  when(io.pop && !emptyFlag) {
    val rdPtrNext = rdPtr + 1
    rdPtr     := rdPtrNext
    rdPtrGray := binToGray(rdPtrNext)
  }

  // --- 形式验证断言 ---
  GenerationFlags.formal {
    // 确保形式验证从复位状态开始
    assumeInitial(clockDomain.isResetActive)

    // Gray 码与二进制指针一致性
    assert(wrPtrGray === binToGray(wrPtr))
    assert(rdPtrGray === binToGray(rdPtr))
    // 元素数量不超过 depth
    assert((wrPtr - rdPtr) <= depth)
  }

  private def isPow2(n: Int): Boolean = n > 0 && (n & (n - 1)) == 0
}
