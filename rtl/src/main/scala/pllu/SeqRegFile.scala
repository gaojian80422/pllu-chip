package pllu

import spinal.core._

case class SeqRegFile(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    val raddr1 = in  UInt(4 bits)
    val rdata1 = out SInt(cfg.regWidth bits)
    val raddr2 = in  UInt(4 bits)
    val rdata2 = out SInt(cfg.regWidth bits)
    val wen    = in  Bool()
    val waddr  = in  UInt(4 bits)
    val wdata  = in  SInt(cfg.regWidth bits)
  }

  val regs = Vec(Reg(SInt(cfg.regWidth bits)) init(0), cfg.numRegs)

  io.rdata1 := Mux(io.raddr1 === 0, S(0, cfg.regWidth bits), regs(io.raddr1))
  io.rdata2 := Mux(io.raddr2 === 0, S(0, cfg.regWidth bits), regs(io.raddr2))

  when(io.wen && io.waddr =/= 0) {
    regs(io.waddr) := io.wdata
  }
}
