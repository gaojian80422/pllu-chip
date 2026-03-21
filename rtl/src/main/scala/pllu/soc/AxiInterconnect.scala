package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axilite._

/** AxiInterconnect — AXI Lite总线矩阵 (1主多从)
  *
  * 继承 AxiLiteCrossbar 基类，只需定义 IO 和地址解码。
  *
  * 生产模式 (simMode=false) — 4个从机:
  *   slave0: 0x0000_0000 - 0x0001_7FFF (RiscvSram,  96KB)
  *   slave1: 0x2000_0000 - 0x207F_FFFF (L2Sram,      8MB)
  *   slave2: 0x4000_0000 - 0x7FFF_FFFF (DRAM,        1GB)
  *   slave3: 0x8000_0000 - 0x8FFF_FFFF (MMIO,      256MB)
  *
  * 仿真模式 (simMode=true) — 3个从机:
  *   slave0: 0x0000_0000 - 0x0000_03FF (1KB)
  *   slave1: 0x0000_1000 - 0x0000_13FF (1KB at 0x1000)
  *   slave2: 0x0000_2000 - 0x0000_23FF (1KB at 0x2000)
  *
  * 信号命名 (SpinalHDL生成, simMode=true, TOPLEVEL=AxiInterconnectSim):
  *   主侧 (从机方向, 主侧发出地址+数据):
  *     io_mst_aw_valid/ready/payload_addr[31:0]/payload_prot[2:0]
  *     io_mst_w_valid/ready/payload_data[31:0]/payload_strb[3:0]
  *     io_mst_b_valid/ready/payload_resp[1:0]
  *     io_mst_ar_valid/ready/payload_addr[31:0]/payload_prot[2:0]
  *     io_mst_r_valid/ready/payload_data[31:0]/payload_resp[1:0]
  *   从机0 (主机方向, 互联驱动):
  *     io_slv0_aw_valid/ready/payload_addr[31:0]/...
  *     (slv1, slv2 类似)
  */
case class AxiInterconnect(simMode: Boolean = false) extends AxiLiteCrossbar {
  override def numSlaves: Int = if (simMode) 3 else 4

  val io = new Bundle {
    // mst: 从模块视角是slave（接收来自CPU的请求）
    val mst  = slave(AxiLite4(axiConfig))
    val slv0 = master(AxiLite4(axiConfig))
    val slv1 = master(AxiLite4(axiConfig))
    val slv2 = master(AxiLite4(axiConfig))
    val slv3 = if (!simMode) master(AxiLite4(axiConfig)) else null
  }

  override def mstPort: AxiLite4 = io.mst
  override def slaveList: Seq[AxiLite4] =
    Seq(io.slv0, io.slv1, io.slv2) ++ (if (!simMode) Seq(io.slv3) else Nil)

  override def decodeAddr(addr: UInt): UInt = {
    val sel = UInt(log2Up(numSlaves + 1) bits)  // numSlaves = 无效地址
    if (simMode) {
      when(addr <= U"32'h000003FF") {
        sel := 0
      }.elsewhen(addr >= U"32'h00001000" && addr <= U"32'h000013FF") {
        sel := 1
      }.elsewhen(addr >= U"32'h00002000" && addr <= U"32'h000023FF") {
        sel := 2
      }.otherwise {
        sel := numSlaves
      }
    } else {
      when(addr <= U"32'h00017FFF") {
        sel := 0
      }.elsewhen(addr >= U"32'h20000000" && addr <= U"32'h207FFFFF") {
        sel := 1
      }.elsewhen(addr >= U"32'h40000000" && addr <= U"32'h7FFFFFFF") {
        sel := 2
      }.elsewhen(addr >= U"32'h80000000" && addr <= U"32'h8FFFFFFF") {
        sel := 3
      }.otherwise {
        sel := numSlaves
      }
    }
    sel
  }

  // 构建 crossbar 逻辑 (包含形式断言)
  buildCrossbar()
}
