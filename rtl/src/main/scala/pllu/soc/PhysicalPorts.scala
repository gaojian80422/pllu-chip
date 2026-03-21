package pllu.soc

import spinal.core._
import spinal.lib._

/** 芯片级物理接口 Bundle 定义（不依赖 AxiLite4） */

/** DRAM — 项目自定义的简单 req/grant 协议（非 DFI 标准）
  * 对应 DmaController 的 dramReq/dramWr/dramAddr/dramWrData/dramRdData/dramGrant
  */
case class DramPort() extends Bundle with IMasterSlave {
  val req    = Bool()
  val wr     = Bool()
  val addr   = UInt(32 bits)
  val wrData = Bits(128 bits)
  val rdData = Bits(128 bits)
  val grant  = Bool()

  override def asMaster(): Unit = {
    out(req, wr, addr, wrData)
    in(rdData, grant)
  }
}

/** SD 4-bit — 对应 SdController 外部端口 */
case class SdPort() extends Bundle with IMasterSlave {
  val clk     = Bool()
  val cmdOut  = Bool()
  val cmdIn   = Bool()
  val cmdOe   = Bool()
  val datOut  = Bits(4 bits)
  val datIn   = Bits(4 bits)
  val datOe   = Bool()
  val cardDet = Bool()

  override def asMaster(): Unit = {
    out(clk, cmdOut, cmdOe, datOut, datOe)
    in(cmdIn, datIn, cardDet)
  }
}

/** SPI — 对应 SpiFlashCtrl 外部端口 */
case class SpiPort() extends Bundle with IMasterSlave {
  val clk  = Bool()
  val mosi = Bool()
  val miso = Bool()
  val csN  = Bool()

  override def asMaster(): Unit = {
    out(clk, mosi, csN)
    in(miso)
  }
}
