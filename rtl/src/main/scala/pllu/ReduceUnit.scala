package pllu

import spinal.core._

/** 8元素归约单元 (纯组合逻辑，单周期完成)
  *
  * 支持操作:
  *   0 = SUM       : 8个FP16求和 → result[15:0]
  *   1 = MAX       : 最大值     → result[15:0]
  *   2 = MIN       : 最小值     → result[15:0]
  *   3 = ARGMAX    : 最大值下标 → result[31:16]=index, result[15:0]=value
  *   4 = ARGMIN    : 最小值下标 → result[31:16]=index, result[15:0]=value
  *   5 = PREFIX_SUM: 前缀和     → prefix_out[127:0]
  *
  * FP16比较逻辑:
  *   [15]=sign, [14:10]=exponent, [9:0]=mantissa
  *   正数(sign=0): 直接比较 [14:0] 无符号值
  *   负数(sign=1): 反转 — 绝对值越大数值越小
  *   符号不同: 正数更大
  *
  * SUM/PREFIX_SUM: 使用简化FP16加法器进行树形归约
  */
case class ReduceUnit(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    val start      = in  Bool()
    val op         = in  UInt(3 bits)   // 0~5
    val length     = in  UInt(4 bits)   // 有效元素数 1~8
    val in_data    = in  Bits(128 bits) // 8×FP16，小端排列
    val done       = out Bool()
    val result     = out Bits(32 bits)  // [15:0]=value, [31:16]=index
    val prefix_out = out Bits(128 bits) // PREFIX_SUM输出
  }

  // -------------------------------------------------------------------------
  // 工具函数：简化FP16加法器 (用于SUM/PREFIX_SUM树形归约)
  // 处理: 符号、指数对齐、尾数加减、归一化
  // 不处理: subnormal、inf/nan传播 (简化版)
  // -------------------------------------------------------------------------
  private def fp16Add(a: Bits, b: Bits): Bits = {
    // 零检测
    val aIsZero = a(14 downto 0) === B(0, 15 bits)
    val bIsZero = b(14 downto 0) === B(0, 15 bits)

    val result = Bits(16 bits)
    result := a // 默认

    when(aIsZero) {
      result := b
    }.elsewhen(bIsZero) {
      result := a
    }.otherwise {
      val aSign = a(15)
      val bSign = b(15)
      val aExp = a(14 downto 10).asUInt
      val bExp = b(14 downto 10).asUInt
      val aMan = (U"1" @@ a(9 downto 0).asUInt)  // 隐含1: 1.mantissa (11 bits)
      val bMan = (U"1" @@ b(9 downto 0).asUInt)

      // 指数对齐: 小指数方右移尾数
      val expDiffAB = (aExp.resize(6).asSInt - bExp.resize(6).asSInt)
      val aAligned = UInt(12 bits)
      val bAligned = UInt(12 bits)
      val maxExp = UInt(5 bits)

      when(expDiffAB >= 0) {
        aAligned := aMan.resize(12)
        bAligned := (bMan >> expDiffAB.asUInt.resize(4)).resize(12)
        maxExp := aExp
      } otherwise {
        val negDiff = (-expDiffAB).asUInt.resize(4)
        aAligned := (aMan >> negDiff).resize(12)
        bAligned := bMan.resize(12)
        maxExp := bExp
      }

      // 有符号加法
      val aS = Mux(aSign, (~aAligned).resize(13) + 1, aAligned.resize(13))
      val bS = Mux(bSign, (~bAligned).resize(13) + 1, bAligned.resize(13))
      val sumVal = (aS.asSInt + bS.asSInt)

      val rSign = sumVal.msb
      val absVal = Mux(rSign, (-sumVal).asUInt, sumVal.asUInt).resize(13)

      // 归一化
      val rExp = UInt(5 bits)
      val rMan = UInt(10 bits)
      rExp := maxExp
      rMan := 0

      when(absVal === 0) {
        result := B(0, 16 bits)
      } otherwise {
        // 找最高位1的位置做归一化
        when(absVal(12)) {
          rExp := maxExp + 2
          rMan := absVal(11 downto 2)
        }.elsewhen(absVal(11)) {
          rExp := maxExp + 1
          rMan := absVal(10 downto 1)
        }.elsewhen(absVal(10)) {
          rExp := maxExp
          rMan := absVal(9 downto 0)
        }.elsewhen(absVal(9)) {
          rExp := maxExp - 1
          rMan := absVal(8 downto 0) @@ U(0, 1 bits)
        }.elsewhen(absVal(8)) {
          rExp := maxExp - 2
          rMan := absVal(7 downto 0) @@ U(0, 2 bits)
        } otherwise {
          // 更小的值: 简化为0
          result := B(0, 16 bits)
        }

        // 饱和到FP16范围
        when(rExp >= 31) {
          // 溢出 → inf
          result := rSign.asBits ## B"5'b11111" ## B(0, 10 bits)
        } otherwise {
          result := rSign.asBits ## rExp.asBits ## rMan.asBits
        }
      }
    }
    result
  }

  // -------------------------------------------------------------------------
  // 工具函数：FP16 a > b？
  // -------------------------------------------------------------------------
  def fp16_gt(a: Bits, b: Bits): Bool = {
    val sa = a(15)
    val sb = b(15)
    val ma = a(14 downto 0).asUInt
    val mb = b(14 downto 0).asUInt
    // a > b:
    //   b负a正 → true
    //   同正    → ma > mb
    //   同负    → ma < mb (绝对值小的更大)
    //   a负b正 → false
    ((!sa) && sb) ||
    ((!sa) && (!sb) && (ma > mb)) ||
    (sa && sb && (ma < mb))
  }

  // -------------------------------------------------------------------------
  // 将128-bit输入拆分为8个16-bit FP16
  // -------------------------------------------------------------------------
  val elems = Vec(Bits(16 bits), 8)
  for (i <- 0 until 8) {
    elems(i) := io.in_data((i * 16 + 15) downto (i * 16))
  }

  // -------------------------------------------------------------------------
  // 掩码：length 决定哪些元素有效
  // -------------------------------------------------------------------------
  val valid = Vec(Bool(), 8)
  for (i <- 0 until 8) {
    valid(i) := (i < io.length)
  }

  // -------------------------------------------------------------------------
  // MAX / ARGMAX 树形归约 (3级)
  // -------------------------------------------------------------------------
  // 将无效元素替换为 FP16 负无穷 (0xFC00)，使其不影响MAX
  val NEG_INF = B"16'hFC00"  // FP16 -inf
  val POS_INF = B"16'h7C00"  // FP16 +inf

  // 有效元素：无效则替换为NEG_INF供MAX，POS_INF供MIN
  val maxElems = Vec(Bits(16 bits), 8)
  val minElems = Vec(Bits(16 bits), 8)
  for (i <- 0 until 8) {
    maxElems(i) := Mux(valid(i), elems(i), NEG_INF)
    minElems(i) := Mux(valid(i), elems(i), POS_INF)
  }

  // MAX 树 (带索引)
  // 第0级: 8→4
  val maxVal0 = Vec(Bits(16 bits), 4)
  val maxIdx0 = Vec(UInt(3 bits), 4)
  for (i <- 0 until 4) {
    val a = maxElems(2 * i)
    val b = maxElems(2 * i + 1)
    val aGtB = fp16_gt(a, b)
    maxVal0(i) := Mux(aGtB, a, b)
    maxIdx0(i) := Mux(aGtB, U(2 * i, 3 bits), U(2 * i + 1, 3 bits))
  }
  // 第1级: 4→2
  val maxVal1 = Vec(Bits(16 bits), 2)
  val maxIdx1 = Vec(UInt(3 bits), 2)
  for (i <- 0 until 2) {
    val a = maxVal0(2 * i)
    val b = maxVal0(2 * i + 1)
    val aGtB = fp16_gt(a, b)
    maxVal1(i) := Mux(aGtB, a, b)
    maxIdx1(i) := Mux(aGtB, maxIdx0(2 * i), maxIdx0(2 * i + 1))
  }
  // 第2级: 2→1
  val maxValFinal = Bits(16 bits)
  val maxIdxFinal = UInt(3 bits)
  val maxAGtB = fp16_gt(maxVal1(0), maxVal1(1))
  maxValFinal := Mux(maxAGtB, maxVal1(0), maxVal1(1))
  maxIdxFinal := Mux(maxAGtB, maxIdx1(0), maxIdx1(1))

  // MIN 树 (带索引)
  // 第0级: 8→4
  val minVal0 = Vec(Bits(16 bits), 4)
  val minIdx0 = Vec(UInt(3 bits), 4)
  for (i <- 0 until 4) {
    val a = minElems(2 * i)
    val b = minElems(2 * i + 1)
    val bGtA = fp16_gt(b, a)  // b > a 则 a 更小
    minVal0(i) := Mux(bGtA, a, b)
    minIdx0(i) := Mux(bGtA, U(2 * i, 3 bits), U(2 * i + 1, 3 bits))
  }
  // 第1级: 4→2
  val minVal1 = Vec(Bits(16 bits), 2)
  val minIdx1 = Vec(UInt(3 bits), 2)
  for (i <- 0 until 2) {
    val a = minVal0(2 * i)
    val b = minVal0(2 * i + 1)
    val bGtA = fp16_gt(b, a)
    minVal1(i) := Mux(bGtA, a, b)
    minIdx1(i) := Mux(bGtA, minIdx0(2 * i), minIdx0(2 * i + 1))
  }
  // 第2级: 2→1
  val minValFinal = Bits(16 bits)
  val minIdxFinal = UInt(3 bits)
  val minBGtA = fp16_gt(minVal1(1), minVal1(0))
  minValFinal := Mux(minBGtA, minVal1(0), minVal1(1))
  minIdxFinal := Mux(minBGtA, minIdx1(0), minIdx1(1))

  // -------------------------------------------------------------------------
  // SUM: FP16树形归约加法
  // 将无效元素替换为FP16 0.0 (0x0000)
  // -------------------------------------------------------------------------
  val sumElems = Vec(Bits(16 bits), 8)
  for (i <- 0 until 8) {
    sumElems(i) := Mux(valid(i), elems(i), B"16'h0000")
  }

  // 3级FP16树形归约: 8→4→2→1
  val sumL0 = Vec(Bits(16 bits), 4)
  for (i <- 0 until 4) {
    sumL0(i) := fp16Add(sumElems(2 * i), sumElems(2 * i + 1))
  }
  val sumL1 = Vec(Bits(16 bits), 2)
  for (i <- 0 until 2) {
    sumL1(i) := fp16Add(sumL0(2 * i), sumL0(2 * i + 1))
  }
  val sumResult = fp16Add(sumL1(0), sumL1(1))

  // -------------------------------------------------------------------------
  // PREFIX_SUM: FP16逐步累加
  // -------------------------------------------------------------------------
  val prefixVals = Vec(Bits(16 bits), 8)
  // prefix[0] = elem[0] if valid else 0
  prefixVals(0) := Mux(valid(0), sumElems(0), B"16'h0000")
  for (i <- 1 until 8) {
    val acc = fp16Add(prefixVals(i - 1), sumElems(i))
    prefixVals(i) := Mux(valid(i), acc, prefixVals(i - 1))
  }

  val prefixOut = Bits(128 bits)
  for (i <- 0 until 8) {
    prefixOut((i * 16 + 15) downto (i * 16)) := prefixVals(i)
  }

  // -------------------------------------------------------------------------
  // 输出多路选择
  // -------------------------------------------------------------------------
  io.done := io.start  // 纯组合逻辑，start后立即done

  // result: 默认 0
  val resultVal  = Bits(16 bits)
  val resultIdx  = UInt(3 bits)
  resultVal := B"16'h0000"
  resultIdx := 0

  switch (io.op) {
    is (0) {  // SUM
      resultVal := sumResult
      resultIdx := 0
    }
    is (1) {  // MAX
      resultVal := maxValFinal
      resultIdx := 0
    }
    is (2) {  // MIN
      resultVal := minValFinal
      resultIdx := 0
    }
    is (3) {  // ARGMAX
      resultVal := maxValFinal
      resultIdx := maxIdxFinal
    }
    is (4) {  // ARGMIN
      resultVal := minValFinal
      resultIdx := minIdxFinal
    }
    is (5) {  // PREFIX_SUM
      resultVal := B"16'h0000"
      resultIdx := 0
    }
  }

  io.result     := resultIdx.resize(16).asBits ## resultVal
  io.prefix_out := prefixOut
}
