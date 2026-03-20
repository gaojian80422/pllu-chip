package pllu.soc

import spinal.core._

/** LiteEthBlackBox — LiteEth外部IP的SpinalHDL BlackBox封装
  *
  * LiteEth由Migen工具生成，此处为SpinalHDL侧的接口定义。
  * 仿真时使用 external/liteeth/build/liteeth_core.v 行为模型替代。
  *
  * 接口: AXI-Lite MMIO（12位地址，32位数据）+ RX/TX中断
  */
case class LiteEthBlackBox() extends BlackBox {
  val io = new Bundle {
    val clk = in  Bool()
    val rst = in  Bool()
    // AXI-Lite写地址通道
    val axi_awvalid = in  Bool()
    val axi_awready = out Bool()
    val axi_awaddr  = in  Bits(12 bits)
    // AXI-Lite写数据通道
    val axi_wvalid  = in  Bool()
    val axi_wready  = out Bool()
    val axi_wdata   = in  Bits(32 bits)
    val axi_wstrb   = in  Bits(4 bits)
    // AXI-Lite写响应通道
    val axi_bvalid  = out Bool()
    val axi_bready  = in  Bool()
    // AXI-Lite读地址通道
    val axi_arvalid = in  Bool()
    val axi_arready = out Bool()
    val axi_araddr  = in  Bits(12 bits)
    // AXI-Lite读数据通道
    val axi_rvalid  = out Bool()
    val axi_rready  = in  Bool()
    val axi_rdata   = out Bits(32 bits)
    // 中断输出
    val irq_rx      = out Bool()
    val irq_tx      = out Bool()
  }
  noIoPrefix()
  mapClockDomain(clock = io.clk, reset = io.rst)
}
