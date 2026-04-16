package pllu

import spinal.core._

case class PlluConfig(
  numPllus:      Int = 64,
  meshRows:      Int = 8,
  meshCols:      Int = 8,
  macSize:       Int = 8,
  vecLanes:      Int = 8,
  lutEntries:    Int = 256,
  l1SizeKB:      Int = 64,
  l2SizeKB:      Int = 8192,
  l2Banks:       Int = 32,
  iramDepth:     Int = 1024,    // 默认 1024（小配置省面积）；asic/fullSim 覆盖为 4096 (hardware_spec §15)
  numRegs:       Int = 16,
  regWidth:      Int = 16,
  dmaQueueDepth: Int = 32,
  hasBarrier:    Boolean = true,
  hasDebug:      Boolean = true,
  hasPerfCtr:    Boolean = true,
  riscvSramKB:   Int = 96,        // RISC-V固件SRAM
  numIntSources: Int = 8,         // 中断源数量 (含UART IRQ)
  wdtWidth:      Int = 29,        // 看门狗计数器宽度（2^29/500MHz≈1s）
  rxFifoDepth:   Int = 8,         // MsgInterface RX FIFO 深度
  macVersion:    Int = 2,         // MAC阵列版本: 1=V1单周期, 2=V2脉动阵列
  numDmaChannels: Int = 1,       // DMA通道数: 1=旧单通道, 4=scatter(各服务numPllus/4 PLLUs)
) {
  require(numPllus == meshRows * meshCols)
  def l1SizeBytes: Int = l1SizeKB * 1024
  def l1AddrWidth: Int = log2Up(l1SizeBytes)
  def iramAddrWidth: Int = log2Up(iramDepth)
  def riscvSramBytes: Int = riscvSramKB * 1024
  def riscvSramAddrWidth: Int = log2Up(riscvSramBytes)
}

object PlluConfig {
  def asic = PlluConfig(rxFifoDepth = 16, numDmaChannels = 4, iramDepth = 4096)
  def fpga = PlluConfig(numPllus = 8, meshRows = 2, meshCols = 4,
    l1SizeKB = 32, l2SizeKB = 256, l2Banks = 8, dmaQueueDepth = 8, hasPerfCtr = false,
    iramDepth = 512)
  def sim  = PlluConfig(numPllus = 4, meshRows = 2, meshCols = 2,
    l1SizeKB = 32, l2SizeKB = 256, l2Banks = 1, dmaQueueDepth = 8)
  def modelSim = PlluConfig(numPllus = 4, meshRows = 2, meshCols = 2,
    l1SizeKB = 64, l2SizeKB = 256, l2Banks = 1, dmaQueueDepth = 8)
  def fullSim = asic  // 与 asic 完全一致，差异仅在平台层
}
