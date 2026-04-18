package pllu.test

import spinal.core._
import pllu.Fp16Ops

/** Fp16Ops 纯组合 harness — 供 cocotb bit-exact 对比 numpy.
  *
  * 所有 port 都是组合逻辑, 不含时钟. 一次 cycle 可采所有输出.
  */
case class Fp16OpsTestHarness() extends Component {
  val io = new Bundle {
    val a32, b32      = in  Bits(32 bits)
    val a16, b16      = in  Bits(16 bits)

    val sum32         = out Bits(32 bits)
    val prod32        = out Bits(32 bits)
    val sub32         = out Bits(32 bits)
    val a32_to_fp16   = out Bits(16 bits)

    val sum16         = out Bits(16 bits)
    val prod16        = out Bits(16 bits)

    val a32_gt_b32    = out Bool()
  }
  io.sum32       := Fp16Ops.fp32_add(io.a32, io.b32)
  io.prod32      := Fp16Ops.fp32_mul(io.a32, io.b32)
  io.sub32       := Fp16Ops.fp32_sub(io.a32, io.b32)
  io.a32_to_fp16 := Fp16Ops.fp32_to_fp16(io.a32)
  io.sum16       := Fp16Ops.fp16_add(io.a16, io.b16)
  io.prod16      := Fp16Ops.fp16_mul(io.a16, io.b16)
  io.a32_gt_b32  := Fp16Ops.fp32_gt(io.a32, io.b32)

  noIoPrefix()
}
