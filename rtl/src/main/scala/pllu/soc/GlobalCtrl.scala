package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axilite._

/** 全局控制寄存器组
  *
  * 寄存器映射 (AxiLite4, 8-bit地址, 32-bit数据):
  *   +0x000 CHIP_ID        (RO,  32-bit) 硬编码常量 0x504C4C55 ("PLLU")
  *   +0x004 CHIP_STATUS    (RO,  32-bit) [0]=running,[1]=error — from external input
  *   +0x008 PLLU_ENABLE_L  (RW,  低32位使能)
  *   +0x00C PLLU_ENABLE_H  (RW,  高32位使能, 仅 numPllus > 32 时有效)
  *   +0x010 PLLU_START_L   (W,   脉冲 — 自动清零)
  *   +0x014 PLLU_START_H   (W,   脉冲)
  *   +0x018 PLLU_STOP_L    (W,   脉冲 — 自动清零)
  *   +0x01C PLLU_STOP_H    (W,   脉冲)
  *   +0x020 ERROR_MAP_L    (RO,  from external input)
  *   +0x024 ERROR_MAP_H    (RO)
  *   +0x028 BARRIER_MASK_L (RW)
  *   +0x02C BARRIER_MASK_H (RW)
  *   +0x030 TEMPERATURE    (RO,  16-bit, °C×16 from external)
  *   +0x034 WDT_RELOAD     (W,   write-any-value → 脉冲)
  *
  * 注: numPllus=4 时只映射低位寄存器 (_L)，高位寄存器 (_H) 不映射。
  */
case class GlobalCtrl(numPllus: Int = 64) extends Component {
  val io = new Bundle {
    val axi         = slave(AxiLite4(AxiLite4Config(addressWidth = 8, dataWidth = 32)))
    val chipStatus  = in  Bits(32 bits)
    val plluEnable  = out Bits(numPllus bits)
    val plluStart   = out Bits(numPllus bits)
    val plluStop    = out Bits(numPllus bits)
    val errorMap    = in  Bits(numPllus bits)
    val barrierMask = out Bits(numPllus bits)
    val temperature   = in  UInt(16 bits)
    val wdtReload     = out Bool()
    val tempThreshold = out UInt(16 bits)
  }

  // AXI Lite寄存器工厂
  val factory = new AxiLite4SlaveFactory(io.axi)

  // ---------------------------------------------------------------------------
  // CHIP_ID (RO) — 硬编码常量 "PLLU"
  // ---------------------------------------------------------------------------
  factory.read(B"32'h504C4C55", 0x00)

  // ---------------------------------------------------------------------------
  // CHIP_STATUS (RO) — 来自外部输入
  // ---------------------------------------------------------------------------
  factory.read(io.chipStatus, 0x04)

  // ---------------------------------------------------------------------------
  // AXI写信号提取（用于检测各地址写事务，参考 InterruptCtrl 实现模式）
  // ---------------------------------------------------------------------------
  val axiWData   = io.axi.w.payload.data
  val axiWValid  = io.axi.w.valid
  val axiWReady  = io.axi.w.ready
  val axiAwAddr  = io.axi.aw.payload.addr
  val axiAwValid = io.axi.aw.valid
  val axiAwReady = io.axi.aw.ready

  // 写事务触发检测辅助函数
  def writeFireAt(addr: Int): Bool =
    axiWValid && axiWReady && axiAwValid && axiAwReady &&
      (axiAwAddr(7 downto 2) === U(addr >> 2))

  // ---------------------------------------------------------------------------
  // PLLU_ENABLE (RW, 64-bit 拆成低/高两个32-bit寄存器)
  // ---------------------------------------------------------------------------
  val enableReg = Reg(Bits(numPllus bits)) init(0)

  if (numPllus <= 32) {
    // 只有低32位
    factory.readAndWrite(enableReg, 0x08)
  } else {
    // 低32位
    factory.readAndWrite(enableReg(31 downto 0), 0x08)
    // 高32位
    factory.readAndWrite(enableReg(numPllus - 1 downto 32), 0x0C)
  }
  io.plluEnable := enableReg

  // ---------------------------------------------------------------------------
  // PLLU_START (W, 单周期脉冲 — 默认每周期清零)
  // ---------------------------------------------------------------------------
  val startReg = Reg(Bits(numPllus bits)) init(0)
  startReg := 0  // 默认每周期清零

  if (numPllus <= 32) {
    when(writeFireAt(0x10)) {
      startReg := axiWData(numPllus - 1 downto 0)
    }
  } else {
    when(writeFireAt(0x10)) {
      startReg(31 downto 0) := axiWData
    }
    when(writeFireAt(0x14)) {
      startReg(numPllus - 1 downto 32) := axiWData(numPllus - 33 downto 0)
    }
  }
  io.plluStart := startReg

  // ---------------------------------------------------------------------------
  // PLLU_STOP (W, 单周期脉冲 — 默认每周期清零)
  // ---------------------------------------------------------------------------
  val stopReg = Reg(Bits(numPllus bits)) init(0)
  stopReg := 0  // 默认每周期清零

  if (numPllus <= 32) {
    when(writeFireAt(0x18)) {
      stopReg := axiWData(numPllus - 1 downto 0)
    }
  } else {
    when(writeFireAt(0x18)) {
      stopReg(31 downto 0) := axiWData
    }
    when(writeFireAt(0x1C)) {
      stopReg(numPllus - 1 downto 32) := axiWData(numPllus - 33 downto 0)
    }
  }
  io.plluStop := stopReg

  // ---------------------------------------------------------------------------
  // ERROR_MAP (RO) — 来自外部输入
  // ---------------------------------------------------------------------------
  if (numPllus <= 32) {
    factory.read(io.errorMap, 0x20)
  } else {
    factory.read(io.errorMap(31 downto 0), 0x20)
    factory.read(io.errorMap(numPllus - 1 downto 32), 0x24)
  }

  // ---------------------------------------------------------------------------
  // BARRIER_MASK (RW, 64-bit 拆成低/高)
  // ---------------------------------------------------------------------------
  val barrierReg = Reg(Bits(numPllus bits)) init(0)

  if (numPllus <= 32) {
    factory.readAndWrite(barrierReg, 0x28)
  } else {
    factory.readAndWrite(barrierReg(31 downto 0), 0x28)
    factory.readAndWrite(barrierReg(numPllus - 1 downto 32), 0x2C)
  }
  io.barrierMask := barrierReg

  // ---------------------------------------------------------------------------
  // TEMPERATURE (RO) — 来自外部输入，16-bit，低16位有效
  // ---------------------------------------------------------------------------
  factory.read(io.temperature.asBits.resize(32), 0x30)

  // ---------------------------------------------------------------------------
  // WDT_RELOAD (W, 写任意值→单周期脉冲)
  // ---------------------------------------------------------------------------
  val wdtReg = Reg(Bool()) init(False)
  wdtReg := False  // 默认每周期清零

  when(writeFireAt(0x34)) {
    wdtReg := True
  }
  io.wdtReload := wdtReg

  // ---------------------------------------------------------------------------
  // TEMP_THRESHOLD (RW) — 温度告警阈值, 16-bit
  // ---------------------------------------------------------------------------
  val tempThresholdReg = Reg(UInt(16 bits)) init(0xFFFF)  // 默认不触发

  when(writeFireAt(0x38)) {
    tempThresholdReg := io.axi.w.payload.data(15 downto 0).asUInt
  }
  factory.read(tempThresholdReg.asBits.resize(32), 0x38)

  io.tempThreshold := tempThresholdReg
}
