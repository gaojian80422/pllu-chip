package pllu

import spinal.core._

case class MsgFifo(dataWidth: Int, depth: Int) extends Component {
  val io = new Bundle {
    val push     = in  Bool()
    val pushData = in  Bits(dataWidth bits)
    val pop      = in  Bool()
    val popData  = out Bits(dataWidth bits)
    val full     = out Bool()
    val empty    = out Bool()
    val count    = out UInt(log2Up(depth + 1) bits)
  }

  val mem   = Mem(Bits(dataWidth bits), wordCount = depth)
  val wrPtr = Reg(UInt(log2Up(depth) bits)) init(0)
  val rdPtr = Reg(UInt(log2Up(depth) bits)) init(0)
  val cnt   = Reg(UInt(log2Up(depth + 1) bits)) init(0)

  io.full    := cnt === depth
  io.empty   := cnt === 0
  io.count   := cnt
  io.popData := mem.readAsync(rdPtr)

  when(io.push && !io.full) {
    mem.write(wrPtr, io.pushData)
    wrPtr := Mux(wrPtr === (depth - 1), U(0), wrPtr + 1)
    when(!io.pop || io.empty) { cnt := cnt + 1 }
  }

  when(io.pop && !io.empty) {
    rdPtr := Mux(rdPtr === (depth - 1), U(0), rdPtr + 1)
    when(!io.push || io.full) { cnt := cnt - 1 }
  }

  GenerationFlags.formal {
    assert(cnt <= depth)
  }
}
