package pllu.soc

import spinal.core._

/** 看门狗定时器
  *
  * 简单递减计数器。RISC-V固件须周期性拉高 reload 信号喂狗，
  * 否则计数器归零时 timeout 拉高，触发 GlobalCtrl 系统复位。
  *
  * 参数:
  *   width — 计数器位宽，默认29位 (2^29 ≈ 1.07秒 @500MHz)
  *
  * 端口:
  *   reload  — 高有效喂狗信号，拉高时计数器重载为最大值
  *   timeout — 计数器归零时拉高
  */
case class Watchdog(width: Int = 29) extends Component {
  val io = new Bundle {
    val reload  = in  Bool()
    val timeout = out Bool()
  }

  val maxVal  = (BigInt(1) << width) - 1
  val counter = Reg(UInt(width bits)) init(maxVal)

  when(io.reload) {
    counter := maxVal
  }.otherwise {
    when(counter =/= 0) {
      counter := counter - 1
    }
  }

  io.timeout := (counter === 0)

  // =========================================================================
  // 形式验证断言
  // =========================================================================
  GenerationFlags.formal {
    import spinal.core.formal._
    assumeInitial(clockDomain.isResetActive)

    // 计数器永远不超过最大值
    assert(counter <= U(maxVal, width bits))

    // timeout iff counter == 0
    when(counter === 0) { assert(io.timeout) }
    when(counter =/= 0) { assert(!io.timeout) }
  }
}
