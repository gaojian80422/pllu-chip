package pllu

import spinal.core._
import pllu.cdc._

/** 生成带形式断言的 Verilog/SystemVerilog，用于 SymbiYosys BMC 验证
  *
  * 运行方式:
  *   cd rtl && mkdir -p gen/formal && sbt "runMain pllu.GenerateVerilogFormal"
  *
  * 输出目录: rtl/gen/formal/
  */
object GenerateVerilogFormal extends App {
  val cfg = PlluConfig.sim  // 用小配置加速形式验证

  val formalConfig = SpinalConfig(
    mode = Verilog,
    targetDirectory = "gen/formal",
    defaultClockDomainFrequency = FixedFrequency(500 MHz)
  ).includeFormal

  // Sequencer 子模块
  formalConfig.generate(SeqLoopStack(cfg))
  formalConfig.generate(SeqRegFile(cfg))
  formalConfig.generate(SeqDecode(cfg))

  // Sequencer 顶层 (包含子模块实例)
  formalConfig.generate(Sequencer(cfg))

  // MsgFifo (包含 cnt <= depth 断言)
  formalConfig.generate(MsgFifo(dataWidth = 144, depth = 4))

  // AsyncFifo (Gray码指针一致性 + 元素数量 <= depth)
  formalConfig.generate(AsyncFifo(dataWidth = 8, depth = 4))

  // L1Sram (时隙调度 + grant 互斥)
  // 使用极小内存配置加速 z3 求解 (grant 逻辑与内存大小无关)
  val formalL1Cfg = PlluConfig(numPllus = 4, meshRows = 2, meshCols = 2,
    l1SizeKB = 1, l2SizeKB = 256, l2Banks = 8, dmaQueueDepth = 8)
  formalConfig.generate(L1Sram(formalL1Cfg))

  // BarrierTree (released 粘性 + arrived 单调递增)
  formalConfig.generate(BarrierTree(cfg))

  // DmaController (队列计数 <= depth + IDLE+empty → !busy)
  formalConfig.generate(DmaController(cfg))
}
