package pllu

import spinal.core._

case class FeedbackMux(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    val config     = in  Bits(8 bits)
    val mac_out    = in  Bits(128 bits)
    val vec_out    = in  Bits(128 bits)
    val lut_out    = in  Bits(128 bits)
    val reduce_out = in  Bits(128 bits)
    val mac_in     = out Bits(128 bits)
    val vec_in     = out Bits(128 bits)
    val lut_in     = out Bits(128 bits)
    val reduce_in  = out Bits(128 bits)
  }

  val sources = Vec(io.mac_out, io.vec_out, io.lut_out, io.reduce_out)
  val targets = Vec(io.mac_in, io.vec_in, io.lut_in, io.reduce_in)

  for (i <- 0 until 4) {
    val sel = io.config((i * 2 + 1) downto (i * 2)).asUInt
    targets(i) := sources(sel)
  }
}
