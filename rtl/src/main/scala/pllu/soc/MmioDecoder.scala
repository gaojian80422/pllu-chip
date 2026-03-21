package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axilite._

/** MmioDecoder — MMIO区二级地址解码器
  *
  * 继承 AxiLiteCrossbar 基类，只需定义 IO 和地址解码。
  *
  * 接收AxiInterconnect slave3的AXI Lite请求（地址空间0x8000_0000-0x8FFF_FFFF），
  * 根据addr[15:12]分发到10个外设从机。
  *
  * 地址映射（相对于0x8000_0000的偏移，按addr[15:12]选择）:
  *   page 0x0 → slv[0]  globalCtrl
  *   page 0x1-0x4 → slv[1]  plluDebug (64 PLLUs × 0x100 = 0x4000字节)
  *   page 0x5 → slv[2]  dmaCtrl
  *   page 0x6 → slv[3]  gbe
  *   page 0x7 → slv[4]  sd
  *   page 0x8 → slv[5]  spi
  *   page 0x9 → slv[6]  uart
  *   page 0xA → slv[7]  gpio
  *   page 0xB → slv[8]  intCtrl
  *   page 0xC → slv[9]  timer
  *   其他      → DECERR
  *
  * 信号命名 (SpinalHDL生成):
  *   主侧:
  *     io_mst_aw_valid/ready/payload_addr[31:0]/payload_prot[2:0]
  *     io_mst_w_valid/ready/payload_data[31:0]/payload_strb[3:0]
  *     io_mst_b_valid/ready/payload_resp[1:0]
  *     io_mst_ar_valid/ready/payload_addr[31:0]/payload_prot[2:0]
  *     io_mst_r_valid/ready/payload_data[31:0]/payload_resp[1:0]
  *   从机侧 (slv_0 ... slv_9):
  *     io_slv_0_aw_valid/ready/...  (依此类推)
  */
case class MmioDecoder() extends AxiLiteCrossbar {
  override def numSlaves: Int = 10  // globalCtrl/plluDebug/dmaCtrl/gbe/sd/spi/uart/gpio/intCtrl/timer

  val io = new Bundle {
    // mst: 模块视角是slave（接收来自AxiInterconnect slave3的请求）
    val mst = slave(AxiLite4(axiConfig))
    // 10个外设从机
    val slv = Vec(master(AxiLite4(axiConfig)), numSlaves)
  }

  override def mstPort: AxiLite4 = io.mst
  override def slaveList: Seq[AxiLite4] = io.slv.toSeq

  override def decodeAddr(addr: UInt): UInt = {
    val page = addr(15 downto 12)
    val sel  = UInt(4 bits)  // 10个从机 + 1个无效(10)，需要4 bits
    sel := 10  // 默认: 解码错误
    switch(page) {
      is(U(0x0)) { sel := 0 }  // globalCtrl
      is(U(0x1), U(0x2), U(0x3), U(0x4)) { sel := 1 }  // plluDebug
      is(U(0x5)) { sel := 2 }  // dmaCtrl
      is(U(0x6)) { sel := 3 }  // gbe
      is(U(0x7)) { sel := 4 }  // sd
      is(U(0x8)) { sel := 5 }  // spi
      is(U(0x9)) { sel := 6 }  // uart
      is(U(0xA)) { sel := 7 }  // gpio
      is(U(0xB)) { sel := 8 }  // intCtrl
      is(U(0xC)) { sel := 9 }  // timer
    }
    sel
  }

  // 构建 crossbar 逻辑 (包含形式断言)
  buildCrossbar()
}
