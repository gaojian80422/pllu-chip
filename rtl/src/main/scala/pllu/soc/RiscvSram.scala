package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axilite._

/** RISC-V固件SRAM
  *
  * AxiLite4从机，包装4个字节宽Mem实现字节选通写入。
  *
  * 默认96KB：32KB代码 + 32KB lwIP + 32KB栈
  *
  * 写通道状态机:
  *   IDLE → 等待AW和W都到达 → 写入Mem → RESP → B握手 → IDLE
  *
  * 读通道状态机:
  *   IDLE → 接受AR → DATA → R握手 → IDLE
  */
case class RiscvSram(sizeBytes: Int = 96 * 1024) extends Component {
  val addrWidth = log2Up(sizeBytes)
  val wordCount = sizeBytes / 4

  val io = new Bundle {
    val axi = slave(AxiLite4(AxiLite4Config(addressWidth = addrWidth, dataWidth = 32)))
  }

  // 4个独立字节存储器，支持字节选通写入
  val mem0 = Mem(Bits(8 bits), wordCount = wordCount) // byte 0 (bits  7:0)
  val mem1 = Mem(Bits(8 bits), wordCount = wordCount) // byte 1 (bits 15:8)
  val mem2 = Mem(Bits(8 bits), wordCount = wordCount) // byte 2 (bits 23:16)
  val mem3 = Mem(Bits(8 bits), wordCount = wordCount) // byte 3 (bits 31:24)

  // -----------------------------------------------------------------------
  // 写通道
  // -----------------------------------------------------------------------
  val wIdle = Reg(Bool()) init(True)  // True = IDLE, False = RESP

  val awAddrReg = Reg(UInt(addrWidth bits)) init(0)
  val wDataReg  = Reg(Bits(32 bits))        init(0)
  val wStrbReg  = Reg(Bits(4 bits))         init(0)
  val awGot     = Reg(Bool()) init(False)
  val wGot      = Reg(Bool()) init(False)

  // AW/W ready 仅在 IDLE 状态下
  io.axi.aw.ready := wIdle
  io.axi.w.ready  := wIdle

  // 当 IDLE 时，暂存到来的 AW/W
  when(wIdle) {
    when(io.axi.aw.valid) {
      awAddrReg := io.axi.aw.payload.addr
      awGot     := True
    }
    when(io.axi.w.valid) {
      wDataReg := io.axi.w.payload.data
      wStrbReg := io.axi.w.payload.strb
      wGot     := True
    }
  }

  // 本周期是否有 AW 和 W 同时完成握手
  val awAvail = awGot || (wIdle && io.axi.aw.valid)
  val wAvail  = wGot  || (wIdle && io.axi.w.valid)
  val doWrite = wIdle && awAvail && wAvail

  // 写入时的有效地址/数据/选通（组合逻辑选择寄存器或总线）
  val wAddr = Mux(awGot, awAddrReg, io.axi.aw.payload.addr)
  val wData = Mux(wGot,  wDataReg,  io.axi.w.payload.data)
  val wStrb = Mux(wGot,  wStrbReg,  io.axi.w.payload.strb)
  val wWordAddr = wAddr(addrWidth - 1 downto 2).resize(log2Up(wordCount))

  // 执行字节选通写入
  when(doWrite) {
    when(wStrb(0)) { mem0.write(wWordAddr, wData(7  downto 0)) }
    when(wStrb(1)) { mem1.write(wWordAddr, wData(15 downto 8)) }
    when(wStrb(2)) { mem2.write(wWordAddr, wData(23 downto 16)) }
    when(wStrb(3)) { mem3.write(wWordAddr, wData(31 downto 24)) }
    wIdle  := False
    awGot  := False
    wGot   := False
  }

  // B 响应
  io.axi.b.valid        := !wIdle
  io.axi.b.payload.resp := 0

  when(!wIdle && io.axi.b.ready) {
    wIdle := True
  }

  // -----------------------------------------------------------------------
  // 读通道
  // -----------------------------------------------------------------------
  val rIdle     = Reg(Bool()) init(True)  // True = IDLE, False = DATA
  val arAddrReg = Reg(UInt(addrWidth bits)) init(0)

  io.axi.ar.ready := rIdle

  when(rIdle && io.axi.ar.valid) {
    arAddrReg := io.axi.ar.payload.addr
    rIdle     := False
  }

  val rWordAddr = arAddrReg(addrWidth - 1 downto 2).resize(log2Up(wordCount))

  io.axi.r.valid        := !rIdle
  io.axi.r.payload.data := mem3.readAsync(rWordAddr) ## mem2.readAsync(rWordAddr) ##
                           mem1.readAsync(rWordAddr) ## mem0.readAsync(rWordAddr)
  io.axi.r.payload.resp := 0

  when(!rIdle && io.axi.r.ready) {
    rIdle := True
  }
}
