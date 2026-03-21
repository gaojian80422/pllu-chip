package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axilite._

/** 32-bit定时器控制器
  *
  * 运行时钟域: clk_io (125MHz)，1ms tick → CMP=125000
  *
  * 寄存器映射 (AxiLite4, 8-bit地址, 32-bit数据):
  *   +0x000 TIMER_COUNT (RO, 32-bit) — 自由运行计数器
  *   +0x004 TIMER_CMP   (RW, 32-bit) — 比较值，匹配时触发中断
  *   +0x008 TIMER_CTRL  (RW, [0]=使能, [1]=自动重装)
  *
  * 逻辑:
  *   - 使能时，每周期 count+1
  *   - count === cmp 时: matched := True，autoRld时 count 回零
  *   - !enable 时: count 和 matched 清零
  *   - irq = matched
  */
case class TimerCtrl() extends Component {
  val io = new Bundle {
    val axi = slave(AxiLite4(AxiLite4Config(addressWidth = 8, dataWidth = 32)))
    val irq = out Bool()
  }

  val count   = Reg(UInt(32 bits)) init(0)
  val cmp     = Reg(UInt(32 bits)) init(0xFFFFFFFFL)
  val enable  = RegInit(False)
  val autoRld = RegInit(False)
  val matched = RegInit(False)

  // 计数器与匹配逻辑
  when(enable) {
    when(count === cmp) {
      matched := True
      when(autoRld) { count := 0 }
    }.otherwise {
      count := count + 1
    }
  }.otherwise {
    count   := 0
    matched := False
  }

  // ---------------------------------------------------------------------------
  // AXI Lite寄存器映射
  // ---------------------------------------------------------------------------
  val factory = new AxiLite4SlaveFactory(io.axi)

  // TIMER_COUNT (RO)
  factory.read(count, 0x00)

  // TIMER_CMP (RW)
  factory.readAndWrite(cmp, 0x04)

  // TIMER_CTRL at 0x08: 使用直接AXI总线访问（与GlobalCtrl/InterruptCtrl模式一致）
  val axiWData   = io.axi.w.payload.data
  val axiWValid  = io.axi.w.valid
  val axiWReady  = io.axi.w.ready
  val axiAwAddr  = io.axi.aw.payload.addr
  val axiAwValid = io.axi.aw.valid
  val axiAwReady = io.axi.aw.ready

  val writeToCTRL = axiWValid && axiWReady && axiAwValid && axiAwReady &&
                    (axiAwAddr(7 downto 2) === U(0x08 >> 2))

  // 写CTRL时更新enable/autoRld；!enable时计数器/matched已在上面复位逻辑处理
  when(writeToCTRL) {
    enable  := axiWData(0)
    autoRld := axiWData(1)
    when(axiWData(2)) { matched := False }  // W1C: 写1清除matched
  }

  // TIMER_CTRL读回：{29'd0, matched, autoRld, enable}
  factory.read(matched.asBits ## autoRld.asBits ## enable.asBits, 0x08)

  // IRQ输出
  io.irq := matched
}
