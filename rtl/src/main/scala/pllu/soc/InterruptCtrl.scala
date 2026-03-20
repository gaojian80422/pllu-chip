package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axilite._

/** 8源中断控制器
  *
  * 寄存器映射 (AxiLite4, 8-bit地址, 32-bit数据):
  *   +0x00 INT_PENDING  (RO)  — 中断挂起状态，源置位，W1C清除
  *   +0x04 INT_ENABLE   (RW)  — 中断使能掩码
  *   +0x08 INT_CLEAR    (W1C) — 写1清除对应pending位
  *
  * 逻辑:
  *   - 每周期: pending = (pending | sources) & ~clearVal
  *   - irq = (pending & enable).orR
  */
case class InterruptCtrl(numSources: Int = 8) extends Component {
  val io = new Bundle {
    val axi     = slave(AxiLite4(AxiLite4Config(addressWidth = 8, dataWidth = 32)))
    val sources = in  Bits(numSources bits)
    val irq     = out Bool()
  }

  val pending = Reg(Bits(numSources bits)) init(0)
  val enable  = Reg(Bits(numSources bits)) init(0)

  // AXI Lite寄存器映射
  val factory = new AxiLite4SlaveFactory(io.axi)
  factory.read(pending, address = 0x00)            // INT_PENDING (RO)
  factory.readAndWrite(enable, address = 0x04)     // INT_ENABLE (RW)

  // W1C清除寄存器：每周期清零，仅在写0x08时置入写数据
  // nonStopWrite: 无论地址如何，始终将写数据总线连接到目标信号
  // 因此需要使用 writeOccur gate 来区分地址
  val clearReg  = Reg(Bits(numSources bits)) init(0)
  clearReg := 0  // 默认每周期清零（组合逻辑override）

  // 使用onWrite在地址0x08触发时通过writeAddress()和writeFire()捕获数据
  // 直接从AXI总线读取写数据
  val axiWData  = io.axi.w.payload.data
  val axiWValid = io.axi.w.valid
  val axiWReady = io.axi.w.ready
  val axiAwAddr = io.axi.aw.payload.addr
  val axiAwValid= io.axi.aw.valid
  val axiAwReady= io.axi.aw.ready

  // 检测写到0x08地址的事务
  val writeToClear = axiWValid && axiWReady && axiAwValid && axiAwReady &&
                     (axiAwAddr(7 downto 2) === U(0x08 >> 2))

  // 组合逻辑: clearVal = 写到0x08时的写数据低numSources位，否则为0
  val clearVal = Bits(numSources bits)
  clearVal := Mux(writeToClear, axiWData(numSources - 1 downto 0), B(0, numSources bits))

  // 核心逻辑: 源OR-in置位 + W1C清除，两者同时生效
  pending := (pending | io.sources) & ~clearVal

  // IRQ输出
  io.irq := (pending & enable).orR

  // =========================================================================
  // 形式验证断言
  // =========================================================================
  GenerationFlags.formal {
    import spinal.core.formal._
    assumeInitial(clockDomain.isResetActive)

    // irq 等价于 (pending & enable).orR
    assert(io.irq === (pending & enable).orR)

    // 源信号高电平 → 下一周期 pending 对应位必须置位
    // 注意: pending 在同一周期更新 (组合前馈)，新值 = (pending | sources) & ~clearVal
    // 所以: sources(i) 高 → 当前周期 pending 新值(寄存器输入)已含该位
    // 用 past 检查: 上一周期 sources(i) 高 → 本周期 pending(i) 高（除非同时清除）
    // 注意: 需排除 reset 刚退出的周期（past(reset) 时 pending 被强制清零）
    for (i <- 0 until numSources) {
      when(!past(clockDomain.isResetActive) && past(io.sources(i)) && !past(clearVal(i))) {
        assert(pending(i))
      }
    }
  }
}
