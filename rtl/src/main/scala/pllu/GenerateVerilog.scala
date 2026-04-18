package pllu

import spinal.core._
import pllu.cdc._
import pllu.soc._
import pllu.platform._
import pllu.test._

object GenerateVerilog extends App {
  val cfg = PlluConfig.asic
  val outCfg = SpinalConfig(
    mode = Verilog,
    targetDirectory = "gen",
    defaultClockDomainFrequency = FixedFrequency(500 MHz)
  )
  outCfg.generate(new FeedbackMux(cfg))
  outCfg.generate(new PriorityQueue(cfg))
  outCfg.generate(new ReduceUnit(cfg))
  outCfg.generate(new VecAlu(cfg))
  outCfg.generate(new LutUnit(cfg))
  outCfg.generate(new MacArrayV1(cfg))
  outCfg.generate(new MacArrayV2(cfg))
  outCfg.generate(SeqRegFile(cfg))
  outCfg.generate(SeqLoopStack(cfg))
  outCfg.generate(SeqDecode(cfg))
  outCfg.generate(Sequencer(cfg))
  outCfg.generate(MsgFifo(dataWidth = 144, depth = 4))
  outCfg.generate(MsgInterface())
  outCfg.generate(L1Sram(cfg))
  // L1SramDualPort: 双端口版本 (sim 配置用于 cocotb 单元测试)
  outCfg.generate(L1SramDualPort(PlluConfig.sim).setDefinitionName("L1SramDualPort"))
  outCfg.generate(BarrierTree(cfg))
  // sim 配置 BarrierTree (numPllus=4) 用于 cocotb 测试
  outCfg.generate(BarrierTree(PlluConfig.sim).setDefinitionName("BarrierTreeSim"))
  outCfg.generate(L2Sram(cfg))
  // sim 配置 L2Sram (256KB) 用于 cocotb 测试
  outCfg.generate(L2Sram(PlluConfig.sim).setDefinitionName("L2SramSim"))
  outCfg.generate(DmaController(cfg))
  // sim 配置 DmaController (dmaQueueDepth=8) 用于 cocotb 测试
  outCfg.generate(DmaController(PlluConfig.sim).setDefinitionName("DmaControllerSim"))
  outCfg.generate(Sync2FF())
  outCfg.generate(PulseSync())
  outCfg.generate(HandshakeSync(dataWidth = 8))
  outCfg.generate(AsyncFifo(dataWidth = 8, depth = 8))
  outCfg.generate(InterruptCtrl(numSources = 8))
  outCfg.generate(Watchdog(width = 29))
  outCfg.generate(Watchdog(width = 8).setDefinitionName("WatchdogSim"))
  outCfg.generate(RiscvSram(sizeBytes = 96 * 1024))
  outCfg.generate(RiscvSram(sizeBytes = 1024).setDefinitionName("RiscvSramSim"))
  outCfg.generate(GlobalCtrl(numPllus = 64))
  outCfg.generate(GlobalCtrl(numPllus = 4).setDefinitionName("GlobalCtrlSim"))
  outCfg.generate(GpioCtrl())
  outCfg.generate(UartCtrl())
  outCfg.generate(TimerCtrl())
  outCfg.generate(SpiFlashCtrl())
  outCfg.generate(TempAlert())
  outCfg.generate(PlluDebugBridge(numPllus = 64))
  outCfg.generate(PlluDebugBridge(numPllus = 4).setDefinitionName("PlluDebugBridgeSim"))
  outCfg.generate(AxiCdcBridge())
  outCfg.generate(AxiInterconnect(simMode = false))
  outCfg.generate(AxiInterconnect(simMode = true).setDefinitionName("AxiInterconnectSim"))
  outCfg.generate(Axi4ToAxiLite4())
  outCfg.generate(AxiLite4SimpleArbiter())
  outCfg.generate(MmioDecoder())
  outCfg.generate(RiscvSubsystem())
  outCfg.generate(PlluUnit(PlluConfig.sim, 0))
  outCfg.generate(MeshInterconnect(PlluConfig.sim))
  // sim配置 DmaRequestArbiter (numPllus=4) 用于cocotb测试
  outCfg.generate(DmaRequestArbiter(numPllus = 4))
  // PlluL2Bridge (numPllus=4) 用于cocotb测试
  outCfg.generate(PlluL2Bridge(numPllus = 4))
  // PlluCluster (sim配置, numPllus=4, 2×2 mesh)
  outCfg.generate(PlluCluster(PlluConfig.sim))
  // PlluClusterModelSim (模型级仿真配置, 4 PLLUs + 64KB L1)
  outCfg.generate(PlluCluster(PlluConfig.modelSim).setDefinitionName("PlluClusterModelSim"))
  // PlluSimTop (sim配置, 仿真平台顶层)
  outCfg.generate(PlluSimTop(PlluConfig.sim))
  // PlluSimTopModelSim (模型级仿真配置, 4 PLLUs + 64KB L1)
  outCfg.generate(PlluSimTop(PlluConfig.modelSim).setDefinitionName("PlluSimTopModelSim"))
  // PlluFullSimTop (fullSim配置, 64 PLLUs, 8×8 mesh, 内部 SimDram)
  outCfg.generate(PlluSimTop(PlluConfig.fullSim).setDefinitionName("PlluFullSimTop"))
  // PlluFpgaTop (fpga配置, 8 PLLUs, 2×4 mesh)
  outCfg.generate(PlluFpgaTop(PlluConfig.fpga))
  // PlluAsicTop (asic配置, 64 PLLUs, 8×8 mesh)
  outCfg.generate(PlluAsicTop(PlluConfig.asic))
  // Fp16OpsTestHarness — 纯组合 harness, 供 cocotb bit-exact 对比 numpy
  outCfg.generate(Fp16OpsTestHarness())
}
