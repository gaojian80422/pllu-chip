package pllu.soc

import spinal.core._
import spinal.lib.bus.amba4.axilite._

/** AxiLite 从端 stub 共享实现
  *
  * 写返回 OKAY, 读返回 0+OKAY。
  * 用于 GbE 等暂未实现的外设接口 tie-off。
  *
  * 由 PlluSimTop / PlluFpgaTop / PlluAsicTop 共用,
  * 避免三份相同的 gbeAxiStub 实现。
  */
object AxiStubs {

  /** AxiLite 从端 stub: 写返回 OKAY, 读返回 0+OKAY */
  def gbeAxiStub(axi: AxiLite4): Unit = {
    val stubWIdle  = Reg(Bool()) init(True)
    val stubAwGot  = Reg(Bool()) init(False)
    val stubWGot   = Reg(Bool()) init(False)

    axi.aw.ready := stubWIdle
    axi.w.ready  := stubWIdle

    when(stubWIdle) {
      when(axi.aw.valid) { stubAwGot := True }
      when(axi.w.valid)  { stubWGot  := True }
    }

    val stubAwAvail = stubAwGot || (stubWIdle && axi.aw.valid)
    val stubWAvail  = stubWGot  || (stubWIdle && axi.w.valid)
    val stubDoWrite = stubWIdle && stubAwAvail && stubWAvail

    val stubBPending = Reg(Bool()) init(False)
    when(stubDoWrite) {
      stubWIdle    := False
      stubBPending := True
      stubAwGot    := False
      stubWGot     := False
    }

    axi.b.valid        := stubBPending
    axi.b.payload.resp := 0
    when(stubBPending && axi.b.ready) {
      stubBPending := False
      stubWIdle    := True
    }

    val stubRIdle  = Reg(Bool()) init(True)
    val stubRValid = Reg(Bool()) init(False)

    axi.ar.ready := stubRIdle
    when(stubRIdle && axi.ar.valid) {
      stubRIdle  := False
      stubRValid := True
    }

    axi.r.valid        := stubRValid
    axi.r.payload.data := 0
    axi.r.payload.resp := 0

    when(stubRValid && axi.r.ready) {
      stubRValid := False
      stubRIdle  := True
    }
  }
}
