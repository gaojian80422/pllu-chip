package pllu

import spinal.core._
import pllu.cdc._
import pllu.soc._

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

  // InterruptCtrl (irq ↔ (pending & enable).orR + source → pending)
  formalConfig.generate(InterruptCtrl())

  // Watchdog (counter <= maxVal + timeout ↔ counter==0)
  // 用小位宽(8位)加速形式验证，逻辑与位宽无关
  formalConfig.generate(Watchdog(width = 8).setDefinitionName("WatchdogFormal"))

  // AxiInterconnect (FSM状态互斥 + 写/读状态一致性)
  // simMode=true: 3个从机，小地址空间，加速求解
  formalConfig.generate(AxiInterconnect(simMode = true).setDefinitionName("AxiInterconnectFormal"))

  // PlluUnit (L1 grant互斥 + 双缓冲不变式 + PC不越界)
  // 使用极小配置加速: L1=1KB, IRAM=256
  val formalPlluCfg = PlluConfig(numPllus = 4, meshRows = 2, meshCols = 2,
    l1SizeKB = 1, l2SizeKB = 256, l2Banks = 8, dmaQueueDepth = 8)
  formalConfig.generate(PlluUnit(formalPlluCfg, 0).setDefinitionName("PlluUnitFormal"))

  // PlluCluster (debug地址解码互斥: wrEn时恰好1个PLLU被选中)
  // 使用极小配置: 4个PLLU, L1=1KB
  formalConfig.generate(PlluCluster(formalPlluCfg).setDefinitionName("PlluClusterFormal"))
}
