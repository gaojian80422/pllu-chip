package pllu.cdc

import spinal.core._

/** 2 级同步器：单 bit 信号从源时钟域到目标时钟域
  *
  * 用于: 中断信号、状态标志等单 bit 跨域
  * 延迟: 2 个目标时钟周期
  */
case class Sync2FF() extends Component {
  val io = new Bundle {
    val din  = in  Bool()
    val dout = out Bool()
  }

  // ASYNC_REG 属性: 综合工具不优化掉同步器
  // crossClockDomain tag: 标记跨域采样点，抑制 SpinalHDL CDC 检查
  val stage0 = RegNext(io.din, init = False).addAttribute("ASYNC_REG", "TRUE")
  stage0.addTag(crossClockDomain)
  val stage1 = RegNext(stage0, init = False).addAttribute("ASYNC_REG", "TRUE")
  io.dout := stage1
}
