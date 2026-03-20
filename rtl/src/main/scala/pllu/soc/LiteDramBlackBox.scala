package pllu.soc

import spinal.core._

/** LiteDramBlackBox — LiteDRAM外部IP的SpinalHDL BlackBox封装
  *
  * LiteDRAM由Migen工具生成，此处为SpinalHDL侧的接口定义。
  * 仿真时使用 external/litedram/build/litedram_core.v 行为模型替代。
  *
  * 接口: 简化AXI4（32位地址，32位数据）用于测试
  * 内存容量: 实际由LiteDRAM生成参数决定，行为模型为1KB
  */
case class LiteDramBlackBox() extends BlackBox {
  val io = new Bundle {
    val clk = in  Bool()
    val rst = in  Bool()
    // AXI4写地址通道
    val axi_awvalid = in  Bool()
    val axi_awready = out Bool()
    val axi_awaddr  = in  Bits(32 bits)
    // AXI4写数据通道
    val axi_wvalid  = in  Bool()
    val axi_wready  = out Bool()
    val axi_wdata   = in  Bits(32 bits)
    val axi_wstrb   = in  Bits(4 bits)
    // AXI4写响应通道
    val axi_bvalid  = out Bool()
    val axi_bready  = in  Bool()
    // AXI4读地址通道
    val axi_arvalid = in  Bool()
    val axi_arready = out Bool()
    val axi_araddr  = in  Bits(32 bits)
    // AXI4读数据通道
    val axi_rvalid  = out Bool()
    val axi_rready  = in  Bool()
    val axi_rdata   = out Bits(32 bits)
  }
  noIoPrefix()
  mapClockDomain(clock = io.clk, reset = io.rst)
}
