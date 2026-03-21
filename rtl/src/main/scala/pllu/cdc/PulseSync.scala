package pllu.cdc

import spinal.core._

/** 脉冲跨域同步：源域单周期脉冲 → 目标域单周期脉冲
  *
  * 原理: toggle + Sync2FF + edge detect
  * 延迟: 2-3 个目标时钟周期
  * 限制: 两次脉冲间隔至少 3 个目标时钟周期
  */
case class PulseSync() extends Component {
  val io = new Bundle {
    val pulseIn  = in  Bool()
    val pulseOut = out Bool()
  }

  val toggle = RegInit(False)
  toggle.addTag(crossClockDomain)  // toggle 被目标域 Sync2FF 采样，标记跨域
  when(io.pulseIn) {
    toggle := ~toggle
  }

  val sync = Sync2FF()
  sync.io.din := toggle

  val syncPrev = RegNext(sync.io.dout, init = False)
  io.pulseOut := sync.io.dout ^ syncPrev
}
