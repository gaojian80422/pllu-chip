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
  * SUM/PREFIX_SUM: 使用Fp16Ops.fp16_add进行树形归约
  */
case class ReduceUnit(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    val start      = in  Bool()
    val op         = in  UInt(3 bits)   // 0~5
    val length     = in  UInt(4 bits)   // 有效元素数 1~8
    val fp32_accum = in  Bool()         // FP32 累积模式 (SUM/PREFIX_SUM)
    val in_data    = in  Bits(128 bits) // 8×FP16，小端排列
    val done       = out Bool()
    val result     = out Bits(32 bits)  // [15:0]=value, [31:16]=index
    val prefix_out = out Bits(128 bits) // PREFIX_SUM输出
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
    val aGtB = Fp16Ops.fp16_gt(a, b)
    maxVal0(i) := Mux(aGtB, a, b)
    maxIdx0(i) := Mux(aGtB, U(2 * i, 3 bits), U(2 * i + 1, 3 bits))
  }
  // 第1级: 4→2
  val maxVal1 = Vec(Bits(16 bits), 2)
  val maxIdx1 = Vec(UInt(3 bits), 2)
  for (i <- 0 until 2) {
    val a = maxVal0(2 * i)
    val b = maxVal0(2 * i + 1)
    val aGtB = Fp16Ops.fp16_gt(a, b)
    maxVal1(i) := Mux(aGtB, a, b)
    maxIdx1(i) := Mux(aGtB, maxIdx0(2 * i), maxIdx0(2 * i + 1))
  }
  // 第2级: 2→1
  val maxValFinal = Bits(16 bits)
  val maxIdxFinal = UInt(3 bits)
  val maxAGtB = Fp16Ops.fp16_gt(maxVal1(0), maxVal1(1))
  maxValFinal := Mux(maxAGtB, maxVal1(0), maxVal1(1))
  maxIdxFinal := Mux(maxAGtB, maxIdx1(0), maxIdx1(1))

  // MIN 树 (带索引)
  // 第0级: 8→4
  val minVal0 = Vec(Bits(16 bits), 4)
  val minIdx0 = Vec(UInt(3 bits), 4)
  for (i <- 0 until 4) {
    val a = minElems(2 * i)
    val b = minElems(2 * i + 1)
    val bGtA = Fp16Ops.fp16_gt(b, a)  // b > a 则 a 更小
    minVal0(i) := Mux(bGtA, a, b)
    minIdx0(i) := Mux(bGtA, U(2 * i, 3 bits), U(2 * i + 1, 3 bits))
  }
  // 第1级: 4→2
  val minVal1 = Vec(Bits(16 bits), 2)
  val minIdx1 = Vec(UInt(3 bits), 2)
  for (i <- 0 until 2) {
    val a = minVal0(2 * i)
    val b = minVal0(2 * i + 1)
    val bGtA = Fp16Ops.fp16_gt(b, a)
    minVal1(i) := Mux(bGtA, a, b)
    minIdx1(i) := Mux(bGtA, minIdx0(2 * i), minIdx0(2 * i + 1))
  }
  // 第2级: 2→1
  val minValFinal = Bits(16 bits)
  val minIdxFinal = UInt(3 bits)
  val minBGtA = Fp16Ops.fp16_gt(minVal1(1), minVal1(0))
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
  val sumL0_fp16 = Vec(Bits(16 bits), 4)
  for (i <- 0 until 4) {
    sumL0_fp16(i) := Fp16Ops.fp16_add(sumElems(2 * i), sumElems(2 * i + 1))
  }
  val sumL1_fp16 = Vec(Bits(16 bits), 2)
  for (i <- 0 until 2) {
    sumL1_fp16(i) := Fp16Ops.fp16_add(sumL0_fp16(2 * i), sumL0_fp16(2 * i + 1))
  }
  val sumResult_fp16 = Fp16Ops.fp16_add(sumL1_fp16(0), sumL1_fp16(1))

  // 3级FP32树形归约: FP16→FP32→累加→截断FP16
  val sumElems32 = Vec(Bits(32 bits), 8)
  for (i <- 0 until 8) {
    sumElems32(i) := Fp16Ops.fp16_to_fp32(sumElems(i))
  }
  val sumL0_fp32 = Vec(Bits(32 bits), 4)
  for (i <- 0 until 4) {
    sumL0_fp32(i) := Fp16Ops.fp32_add(sumElems32(2 * i), sumElems32(2 * i + 1))
  }
  val sumL1_fp32 = Vec(Bits(32 bits), 2)
  for (i <- 0 until 2) {
    sumL1_fp32(i) := Fp16Ops.fp32_add(sumL0_fp32(2 * i), sumL0_fp32(2 * i + 1))
  }
  val sumResult_fp32 = Fp16Ops.fp32_add(sumL1_fp32(0), sumL1_fp32(1))

  // 根据 fp32_accum 选择 SUM 结果
  val sumResult = Mux(io.fp32_accum,
    Fp16Ops.fp32_to_fp16(sumResult_fp32),
    sumResult_fp16)

  // -------------------------------------------------------------------------
  // PREFIX_SUM: FP16 或 FP32 逐步累加
  // -------------------------------------------------------------------------
  // FP16 路径
  val prefixVals_fp16 = Vec(Bits(16 bits), 8)
  prefixVals_fp16(0) := Mux(valid(0), sumElems(0), B"16'h0000")
  for (i <- 1 until 8) {
    val acc = Fp16Ops.fp16_add(prefixVals_fp16(i - 1), sumElems(i))
    prefixVals_fp16(i) := Mux(valid(i), acc, prefixVals_fp16(i - 1))
  }
  // FP32 路径
  val prefixVals_fp32 = Vec(Bits(32 bits), 8)
  prefixVals_fp32(0) := Mux(valid(0), sumElems32(0), B(0, 32 bits))
  for (i <- 1 until 8) {
    val acc32 = Fp16Ops.fp32_add(prefixVals_fp32(i - 1), sumElems32(i))
    prefixVals_fp32(i) := Mux(valid(i), acc32, prefixVals_fp32(i - 1))
  }

  val prefixOut = Bits(128 bits)
  for (i <- 0 until 8) {
    prefixOut((i * 16 + 15) downto (i * 16)) := Mux(io.fp32_accum,
      Fp16Ops.fp32_to_fp16(prefixVals_fp32(i)),
      prefixVals_fp16(i))
  }

  // -------------------------------------------------------------------------
  // 输出多路选择
  // -------------------------------------------------------------------------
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

  // 1级输出寄存器 — 2周期完成 (start → done)
  val doneReg      = RegNext(io.start) init(False)
  val resultReg    = Reg(Bits(32 bits)) init(0)
  val prefixOutReg = Reg(Bits(128 bits)) init(0)

  when(io.start) {
    resultReg    := resultIdx.resize(16).asBits ## resultVal
    prefixOutReg := prefixOut
  }

  io.done       := doneReg
  io.result     := resultReg
  io.prefix_out := prefixOutReg
}
