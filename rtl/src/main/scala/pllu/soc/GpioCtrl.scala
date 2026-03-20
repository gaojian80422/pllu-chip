package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axilite._

/** GPIO控制器 + 温度ADC直通
  *
  * 寄存器映射 (AxiLite4, 8-bit地址, 32-bit数据):
  *   +0x00 GPIO_OUT (RW, 3-bit) — LED×3输出
  *   +0x04 GPIO_IN  (RO, 2-bit) — card_detect + reset_button 输入
  *   +0x08 GPIO_DIR (RW, 3-bit) — 方向控制（备用，当前未使用）
  *
  * 温度ADC: temp_adc 直通到 temp_out，供 GlobalCtrl 读取
  */
case class GpioCtrl() extends Component {
  val io = new Bundle {
    val axi      = slave(AxiLite4(AxiLite4Config(addressWidth = 8, dataWidth = 32)))
    val gpio_out = out Bits(3 bits)    // LED×3
    val gpio_in  = in  Bits(2 bits)    // card_detect + reset_button
    val temp_adc = in  UInt(16 bits)   // 温度ADC输入
    val temp_out = out UInt(16 bits)   // 直通到GlobalCtrl
  }

  val outReg = Reg(Bits(3 bits)) init(0)
  val dirReg = Reg(Bits(3 bits)) init(0)

  // AxiLite4SlaveFactory寄存器映射
  val factory = new AxiLite4SlaveFactory(io.axi)
  factory.readAndWrite(outReg, 0x00)                    // GPIO_OUT (RW)
  factory.read(io.gpio_in.resize(32), 0x04)             // GPIO_IN (RO)
  factory.readAndWrite(dirReg, 0x08)                    // GPIO_DIR (RW)

  io.gpio_out := outReg
  io.temp_out := io.temp_adc
}
