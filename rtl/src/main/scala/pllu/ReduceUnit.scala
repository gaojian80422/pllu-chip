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
    val in_data    = in  Bits(128 bits) // 8×FP16，小端排列 (或 inputFp32=1 时 4×FP32 elem 0-3)
    val inputFp32  = in  Bool()         // FP32 输入模式 (in_data/in_data_hi 存放 8×FP32)
    val outputFp32 = in  Bool()         // FP32 输出模式 (result_fp32 有效)
    val in_data_hi = in  Bits(128 bits) // inputFp32=1 时 4×FP32 elem 4-7
    val done       = out Bool()
    val result     = out Bits(32 bits)  // [15:0]=value, [31:16]=index
    val result_fp32 = out Bits(32 bits) // FP32 标量结果 (outputFp32=1 时有效)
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

  // 统一 FP32 输入源: inputFp32=1 直接 FP32, 否则 fp16→fp32 转换 (未 mask)
  val fp32Elems = Vec(Bits(32 bits), 8)
  for (i <- 0 until 4) {
    fp32Elems(i)     := Mux(io.inputFp32, io.in_data((i * 32 + 31) downto (i * 32)),     sumElems32(i))
    fp32Elems(i + 4) := Mux(io.inputFp32, io.in_data_hi((i * 32 + 31) downto (i * 32)), sumElems32(i + 4))
  }

  // 应用 valid 掩码（无效元素置 FP32 零，用于 SUM/PREFIX_SUM）
  val sumFp32Inputs = Vec(Bits(32 bits), 8)
  for (i <- 0 until 8) {
    sumFp32Inputs(i) := Mux(valid(i), fp32Elems(i), B(0, 32 bits))
  }

  val sumL0_fp32 = Vec(Bits(32 bits), 4)
  for (i <- 0 until 4) {
    sumL0_fp32(i) := Fp16Ops.fp32_add(sumFp32Inputs(2 * i), sumFp32Inputs(2 * i + 1))
  }
  val sumL1_fp32 = Vec(Bits(32 bits), 2)
  for (i <- 0 until 2) {
    sumL1_fp32(i) := Fp16Ops.fp32_add(sumL0_fp32(2 * i), sumL0_fp32(2 * i + 1))
  }
  val sumResult_fp32 = Fp16Ops.fp32_add(sumL1_fp32(0), sumL1_fp32(1))

  // 根据 fp32_accum/inputFp32 选择 SUM 结果
  // inputFp32=1 时 FP16 SUM 树的输入是 FP32 原始位模式（无意义），必须强制走 FP32 路径
  val sumResult = Mux(io.fp32_accum || io.inputFp32,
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
  // FP32 路径 (使用 fp32Elems, 支持 inputFp32=1 直接 FP32 输入)
  val prefixVals_fp32 = Vec(Bits(32 bits), 8)
  prefixVals_fp32(0) := Mux(valid(0), fp32Elems(0), B(0, 32 bits))
  for (i <- 1 until 8) {
    val acc32 = Fp16Ops.fp32_add(prefixVals_fp32(i - 1), fp32Elems(i))
    prefixVals_fp32(i) := Mux(valid(i), acc32, prefixVals_fp32(i - 1))
  }

  val prefixOut = Bits(128 bits)
  for (i <- 0 until 8) {
    prefixOut((i * 16 + 15) downto (i * 16)) := Mux(io.fp32_accum || io.inputFp32,
      Fp16Ops.fp32_to_fp16(prefixVals_fp32(i)),
      prefixVals_fp16(i))
  }

  // -------------------------------------------------------------------------
  // FP32 MAX/MIN 树 (inputFp32=1 或 outputFp32=1 使用)
  // 结构与 FP16 MAX/MIN 完全对称，3 级归约 8→4→2→1
  // -------------------------------------------------------------------------
  val FP32_NEG_INF = B"32'hFF800000"  // FP32 -inf
  val FP32_POS_INF = B"32'h7F800000"  // FP32 +inf

  val maxElems_fp32 = Vec(Bits(32 bits), 8)
  val minElems_fp32 = Vec(Bits(32 bits), 8)
  for (i <- 0 until 8) {
    maxElems_fp32(i) := Mux(valid(i), fp32Elems(i), FP32_NEG_INF)
    minElems_fp32(i) := Mux(valid(i), fp32Elems(i), FP32_POS_INF)
  }

  // FP32 MAX 树
  val maxVal0_fp32 = Vec(Bits(32 bits), 4)
  val maxIdx0_fp32 = Vec(UInt(3 bits), 4)
  for (i <- 0 until 4) {
    val a = maxElems_fp32(2 * i)
    val b = maxElems_fp32(2 * i + 1)
    val aGtB = Fp16Ops.fp32_gt(a, b)
    maxVal0_fp32(i) := Mux(aGtB, a, b)
    maxIdx0_fp32(i) := Mux(aGtB, U(2 * i, 3 bits), U(2 * i + 1, 3 bits))
  }
  val maxVal1_fp32 = Vec(Bits(32 bits), 2)
  val maxIdx1_fp32 = Vec(UInt(3 bits), 2)
  for (i <- 0 until 2) {
    val a = maxVal0_fp32(2 * i)
    val b = maxVal0_fp32(2 * i + 1)
    val aGtB = Fp16Ops.fp32_gt(a, b)
    maxVal1_fp32(i) := Mux(aGtB, a, b)
    maxIdx1_fp32(i) := Mux(aGtB, maxIdx0_fp32(2 * i), maxIdx0_fp32(2 * i + 1))
  }
  val maxValFinal_fp32 = Bits(32 bits)
  val maxIdxFinal_fp32 = UInt(3 bits)
  val maxAGtB_fp32 = Fp16Ops.fp32_gt(maxVal1_fp32(0), maxVal1_fp32(1))
  maxValFinal_fp32 := Mux(maxAGtB_fp32, maxVal1_fp32(0), maxVal1_fp32(1))
  maxIdxFinal_fp32 := Mux(maxAGtB_fp32, maxIdx1_fp32(0), maxIdx1_fp32(1))

  // FP32 MIN 树 (用 fp32_gt(b, a) 选较小者)
  val minVal0_fp32 = Vec(Bits(32 bits), 4)
  val minIdx0_fp32 = Vec(UInt(3 bits), 4)
  for (i <- 0 until 4) {
    val a = minElems_fp32(2 * i)
    val b = minElems_fp32(2 * i + 1)
    val bGtA = Fp16Ops.fp32_gt(b, a)
    minVal0_fp32(i) := Mux(bGtA, a, b)
    minIdx0_fp32(i) := Mux(bGtA, U(2 * i, 3 bits), U(2 * i + 1, 3 bits))
  }
  val minVal1_fp32 = Vec(Bits(32 bits), 2)
  val minIdx1_fp32 = Vec(UInt(3 bits), 2)
  for (i <- 0 until 2) {
    val a = minVal0_fp32(2 * i)
    val b = minVal0_fp32(2 * i + 1)
    val bGtA = Fp16Ops.fp32_gt(b, a)
    minVal1_fp32(i) := Mux(bGtA, a, b)
    minIdx1_fp32(i) := Mux(bGtA, minIdx0_fp32(2 * i), minIdx0_fp32(2 * i + 1))
  }
  val minValFinal_fp32 = Bits(32 bits)
  val minIdxFinal_fp32 = UInt(3 bits)
  val minBGtA_fp32 = Fp16Ops.fp32_gt(minVal1_fp32(1), minVal1_fp32(0))
  minValFinal_fp32 := Mux(minBGtA_fp32, minVal1_fp32(0), minVal1_fp32(1))
  minIdxFinal_fp32 := Mux(minBGtA_fp32, minIdx1_fp32(0), minIdx1_fp32(1))

  // -------------------------------------------------------------------------
  // 输出多路选择
  // -------------------------------------------------------------------------
  // result: 默认 0
  val resultVal  = Bits(16 bits)
  val resultIdx  = UInt(3 bits)
  resultVal := B"16'h0000"
  resultIdx := 0

  // inputFp32=1 时 FP16 MAX/MIN 树输入是 FP32 位模式（垃圾），必须从 FP32 树取值再 fp32_to_fp16
  switch (io.op) {
    is (0) {  // SUM
      resultVal := sumResult  // sumResult 已在 inputFp32||fp32_accum 时走 FP32 路径
      resultIdx := 0
    }
    is (1) {  // MAX
      resultVal := Mux(io.inputFp32, Fp16Ops.fp32_to_fp16(maxValFinal_fp32), maxValFinal)
      resultIdx := Mux(io.inputFp32, maxIdxFinal_fp32, maxIdxFinal)
    }
    is (2) {  // MIN
      resultVal := Mux(io.inputFp32, Fp16Ops.fp32_to_fp16(minValFinal_fp32), minValFinal)
      resultIdx := Mux(io.inputFp32, minIdxFinal_fp32, minIdxFinal)
    }
    is (3) {  // ARGMAX
      resultVal := Mux(io.inputFp32, Fp16Ops.fp32_to_fp16(maxValFinal_fp32), maxValFinal)
      resultIdx := Mux(io.inputFp32, maxIdxFinal_fp32, maxIdxFinal)
    }
    is (4) {  // ARGMIN
      resultVal := Mux(io.inputFp32, Fp16Ops.fp32_to_fp16(minValFinal_fp32), minValFinal)
      resultIdx := Mux(io.inputFp32, minIdxFinal_fp32, minIdxFinal)
    }
    is (5) {  // PREFIX_SUM
      resultVal := B"16'h0000"
      resultIdx := 0
    }
  }

  // FP32 标量结果 mux (outputFp32=1 时由 PlluUnit WRITE_BACK 写回 L1)
  val resultFp32Val = Bits(32 bits)
  resultFp32Val := B(0, 32 bits)
  switch (io.op) {
    is (0) { resultFp32Val := sumResult_fp32 }
    is (1) { resultFp32Val := maxValFinal_fp32 }
    is (2) { resultFp32Val := minValFinal_fp32 }
    is (3) { resultFp32Val := maxValFinal_fp32 }
    is (4) { resultFp32Val := minValFinal_fp32 }
  }

  // 1级输出寄存器 — 2周期完成 (start → done)
  val doneReg      = RegNext(io.start) init(False)
  val resultReg    = Reg(Bits(32 bits)) init(0)
  val resultFp32Reg = Reg(Bits(32 bits)) init(0)
  val prefixOutReg = Reg(Bits(128 bits)) init(0)

  when(io.start) {
    resultReg     := resultIdx.resize(16).asBits ## resultVal
    resultFp32Reg := resultFp32Val
    prefixOutReg  := prefixOut
  }

  io.done        := doneReg
  io.result      := resultReg
  io.result_fp32 := resultFp32Reg
  io.prefix_out  := prefixOutReg
}
