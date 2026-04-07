package pllu

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axilite._

/** 仿真用 DRAM 模型
  *
  * 两个访问端口共享一块内存：
  *   1. DMA 端口 (128-bit, req/grant 握手) — 优先级高
  *   2. RISC-V AXI Lite4 端口 (32-bit) — 优先级低
  *
  * 仿真专用，FPGA/ASIC 阶段由真实 DDR 控制器替代。
  * Verilator 编译后 Mem 映射为主机内存。
  */
case class SimDram(sizeBytes: Long = 16L * 1024 * 1024) extends Component {
  val wordCount = (sizeBytes / 16).toInt
  val addrBits  = log2Up(wordCount)

  val io = new Bundle {
    // DMA 端口 (与 DramPort 一致)
    val dmaReq    = in  Bool()
    val dmaWr     = in  Bool()
    val dmaAddr   = in  UInt(32 bits)
    val dmaWrData = in  Bits(128 bits)
    val dmaRdData = out Bits(128 bits)
    val dmaGrant  = out Bool()

    // RISC-V AXI Lite4 端口 (32-bit 数据)
    val rvAxi = slave(AxiLite4(addressWidth = 32, dataWidth = 32))
  }

  val mem = Mem(Bits(128 bits), wordCount = wordCount)

  // ── DMA 端口 ──
  val dmaWordAddr = io.dmaAddr(addrBits + 3 downto 4).resize(addrBits)
  val dmaReqD1 = RegNext(io.dmaReq, False)
  io.dmaGrant := dmaReqD1
  io.dmaRdData := mem.readSync(dmaWordAddr, io.dmaReq && !io.dmaWr)
  when(io.dmaReq && io.dmaWr) {
    mem.write(dmaWordAddr, io.dmaWrData)
  }

  // ── RISC-V AXI Lite4 端口 ──
  // 简化实现：单拍读/写，DMA 优先

  // -- 写通道 --
  val awPending = RegInit(False)
  val wPending  = RegInit(False)
  val awAddr    = Reg(UInt(32 bits))
  val wData     = Reg(Bits(32 bits))
  val wStrb     = Reg(Bits(4 bits))

  io.rvAxi.aw.ready := !awPending
  io.rvAxi.w.ready  := !wPending

  when(io.rvAxi.aw.fire) {
    awPending := True
    awAddr    := io.rvAxi.aw.payload.addr
  }
  when(io.rvAxi.w.fire) {
    wPending := True
    wData    := io.rvAxi.w.payload.data
    wStrb    := io.rvAxi.w.payload.strb
  }

  // 当 AW+W 都就绪且 DMA 不占用时执行写
  val doRvWrite = awPending && wPending && !io.dmaReq
  io.rvAxi.b.valid        := RegNext(doRvWrite, False)
  io.rvAxi.b.payload.resp := 0

  when(doRvWrite) {
    val wWordAddr = awAddr(addrBits + 3 downto 4).resize(addrBits)
    val existing  = mem.readSync(wWordAddr)
    val laneIdx   = awAddr(3 downto 2)
    val merged    = Bits(128 bits)
    merged := existing
    for (lane <- 0 until 4) {
      when(laneIdx === lane) {
        for (b <- 0 until 4) {
          when(wStrb(b)) {
            merged(lane * 32 + b * 8 + 7 downto lane * 32 + b * 8) :=
              wData(b * 8 + 7 downto b * 8)
          }
        }
      }
    }
    mem.write(wWordAddr, merged)
    awPending := False
    wPending  := False
  }
  when(io.rvAxi.b.fire && !doRvWrite) {
    // b channel consumed
  }

  // -- 读通道 --
  val arPending = RegInit(False)
  val arAddr    = Reg(UInt(32 bits))

  io.rvAxi.ar.ready := !arPending && !io.dmaReq

  when(io.rvAxi.ar.fire) {
    arPending := True
    arAddr    := io.rvAxi.ar.payload.addr
  }

  val rvRdWordAddr = arAddr(addrBits + 3 downto 4).resize(addrBits)
  val rvRdRaw      = mem.readSync(rvRdWordAddr, arPending)
  val rvLaneIdx    = RegNextWhen(arAddr(3 downto 2), arPending)

  io.rvAxi.r.valid        := RegNext(arPending, False)
  io.rvAxi.r.payload.resp := 0
  io.rvAxi.r.payload.data := rvRdRaw.subdivideIn(32 bits)(rvLaneIdx)

  when(io.rvAxi.r.fire) {
    arPending := False
  }
}
