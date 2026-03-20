package pllu

import spinal.core._

case class SeqRegFile(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    val raddr1 = in  UInt(4 bits)
    val rdata1 = out SInt(cfg.regWidth bits)
    val raddr2 = in  UInt(4 bits)
    val rdata2 = out SInt(cfg.regWidth bits)
    // 第三读端口 (用于 VEC_OP/LUT_EXEC 读 dst 寄存器, DMA_REQ_2D 读 dst)
    val raddr3 = in  UInt(4 bits)
    val rdata3 = out SInt(cfg.regWidth bits)
    val wen    = in  Bool()
    val waddr  = in  UInt(4 bits)
    val wdata  = in  SInt(cfg.regWidth bits)
    // 调试端口: 暴露全部寄存器
    val debugRegs = out Vec(SInt(cfg.regWidth bits), cfg.numRegs)
  }

  val regs = Vec(Reg(SInt(cfg.regWidth bits)) init(0), cfg.numRegs)

  io.rdata1 := Mux(io.raddr1 === 0, S(0, cfg.regWidth bits), regs(io.raddr1))
  io.rdata2 := Mux(io.raddr2 === 0, S(0, cfg.regWidth bits), regs(io.raddr2))
  io.rdata3 := Mux(io.raddr3 === 0, S(0, cfg.regWidth bits), regs(io.raddr3))

  when(io.wen && io.waddr =/= 0) {
    regs(io.waddr) := io.wdata
  }

  // 调试输出
  for (i <- 0 until cfg.numRegs) {
    io.debugRegs(i) := regs(i)
  }
}
