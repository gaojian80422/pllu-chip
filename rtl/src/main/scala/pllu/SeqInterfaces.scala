package pllu

import spinal.core._
import spinal.lib._

case class MacInterface(cfg: PlluConfig) extends Bundle {
  val start       = out Bool()
  val mode        = out UInt(2 bits)
  val accum       = out Bool()
  val outputMode  = out Bool()
  val weightAddr  = out UInt(16 bits)
  val inputAddr   = out UInt(16 bits)
  val kCount      = out UInt(14 bits)
  val scaleLoad   = out Bool()
  val scaleAddr   = out UInt(16 bits)
  val done        = in  Bool()
  val busy        = in  Bool()
}

case class VecInterface(cfg: PlluConfig) extends Bundle {
  val start      = out Bool()
  val opcode     = out UInt(4 bits)
  val laneMask   = out Bits(8 bits)
  val inputFp32  = out Bool()           // imm[12]: FP32 输入模式
  val outputFp32 = out Bool()           // imm[13]: FP32 输出模式
  val outAddr    = out UInt(16 bits)
  val aAddr      = out UInt(16 bits)
  val bAddr      = out UInt(16 bits)
  val done       = in  Bool()
  val busy       = in  Bool()
}

case class LutInterface(cfg: PlluConfig) extends Bundle {
  val exec       = out Bool()
  val load       = out Bool()
  val inAddr     = out UInt(16 bits)
  val outAddr    = out UInt(16 bits)
  val count      = out UInt(8 bits)
  val inputFp32  = out Bool()           // imm[8]: FP32 输入模式
  val outputFp32 = out Bool()           // imm[9]: FP32 输出模式
  val loadAddr   = out UInt(16 bits)
  val loadCount  = out UInt(8 bits)
  val done       = in  Bool()
}

case class ReduceInterface(cfg: PlluConfig) extends Bundle {
  val start     = out Bool()
  val op        = out UInt(3 bits)
  val length    = out UInt(4 bits)
  val fp32Accum = out Bool()          // imm[7]: FP32 累积模式 (SUM/PREFIX_SUM)
  val inputFp32 = out Bool()          // imm[8]: 从 L1 读取 FP32 元素 (4B/elem, 2 word)
  val outputFp32ToL1 = out Bool()     // imm[9]: 结果作为 FP32 标量写回 L1[srcAddr]
  val srcAddr   = out UInt(16 bits)
  val dstReg    = out UInt(4 bits)
  val result    = in  Bits(32 bits)
  val done      = in  Bool()
  val skipRegWrite = in Bool()        // outputFp32ToL1 时抑制 Sequencer regfile 写回
}

case class PqInterface() extends Bundle {
  val push      = out Bool()
  val pop       = out Bool()
  val reset     = out Bool()
  val pushAddr  = out UInt(16 bits)
  val pushIndex = out UInt(16 bits)
  val resetK    = out UInt(3 bits)
  val popValue  = in  Bits(16 bits)
  val popIndex  = in  Bits(16 bits)
  val done      = in  Bool()
}

case class DmaInterface() extends Bundle {
  val req       = out Bool()
  val req2d     = out Bool()
  val waitDma   = out Bool()
  val swap      = out Bool()
  // 字节地址 (寄存器 ×16 得到, 最大 20 bit = 1 MB)
  val srcOffset = out UInt(20 bits)
  val dstAddr   = out UInt(20 bits)
  val length    = out UInt(10 bits)
  val baseSel   = out UInt(2 bits)
  val direction = out UInt(2 bits)
  val dst2dVal  = out UInt(16 bits)
  val imm2d     = out UInt(14 bits)
  val done      = in  Bool()
}

case class L1Interface() extends Bundle {
  val readWord  = out Bool()
  val writeWord = out Bool()
  val readVec   = out Bool()
  val writeVec  = out Bool()           // 128-bit向量写 (L2_LOAD_V完成后写回L1)
  val addr      = out UInt(16 bits)
  val wdata     = out SInt(16 bits)
  val rdata     = in  SInt(16 bits)
  val vecData   = in  SInt(16 bits)
  val vecRd128  = in  Bits(128 bits)   // 128-bit向量读数据 (L2_STORE_V读L1)
  val vecWr128  = out Bits(128 bits)   // 128-bit向量写数据 (L2_LOAD_V写L1)
  val seqGrant  = in  Bool()           // L1 slot 6 grant反馈 (L2_STORE_V等待确认)
}

case class MsgSendInterface() extends Bundle {
  val send    = out Bool()
  val srcAddr = out UInt(16 bits)
  val length  = out UInt(16 bits)
  val target  = out UInt(6 bits)
  val msgType = out UInt(3 bits)
  val success = in  Bool()
  val done    = in  Bool()
}

case class SyncInterface() extends Bundle {
  val waitDone        = out Bool()
  val waitDoneMask    = out Bits(4 bits)
  val waitMsg         = out Bool()
  val waitMsgType     = out UInt(3 bits)
  val barrier         = out Bool()
  val barrierImm      = out UInt(14 bits)
  val msgArrived      = in  Bool()
  val barrierReleased = in  Bool()
  val computeDone     = in  Bits(4 bits)
}

case class L2Interface() extends Bundle with IMasterSlave {
  val req    = Bool()
  val wr     = Bool()
  val addr   = UInt(23 bits)
  val wrData = Bits(128 bits)
  val rdData = Bits(128 bits)
  val done   = Bool()

  override def asMaster(): Unit = {
    out(req, wr, addr, wrData)
    in(rdData, done)
  }
}

case class ConfigInterface() extends Bundle {
  val setRoute    = out Bool()
  val setLut      = out Bool()
  val setPrec     = out Bool()
  val configMsg   = out Bool()
  val macSetScale = out Bool()
  val routeVal    = out Bits(8 bits)
  val lutAddr     = out UInt(16 bits)
  val lutCount    = out UInt(14 bits)
  val precVal     = out UInt(2 bits)
  val msgConfig   = out UInt(16 bits)
  val msgEntry    = out UInt(3 bits)
  val scaleAddr   = out UInt(16 bits)
}
