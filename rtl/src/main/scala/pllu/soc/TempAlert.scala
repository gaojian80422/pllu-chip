package pllu.soc

import spinal.core._

/** 温度告警模块 — temp_adc >= threshold 时拉高 alert
  *
  * MMIO 配置: threshold 由 GlobalCtrl TEMP_THRESHOLD (0x38) 写入
  * 连接: GpioCtrl.temp_out → TempAlert.temp_adc → InterruptCtrl bit4
  */
case class TempAlert() extends Component {
  val io = new Bundle {
    val temp_adc  = in  UInt(16 bits)
    val threshold = in  UInt(16 bits)
    val alert     = out Bool()
  }

  io.alert := io.temp_adc >= io.threshold
}
