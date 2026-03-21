package pllu.platform

import spinal.core._
import pllu.PlluConfig
import pllu.soc._

/** FPGA 平台顶层（骨架）
  *
  * 未来实现时负责:
  *   - PLL/MMCM 生成 clk_core/clk_io/clk_dram
  *   - 复位同步树
  *   - DDR4 MIG IP 适配（DramPort -> MIG native/AXI）
  *   - UART/LED/GPIO 引脚映射
  *   - GbE AxiLite 接 LiteEth 或 Vivado AXI Ethernet IP
  *   - SD/SPI 视板卡决定是否连接 PL 引脚或走 PS
  *   - XDC 约束
  */
// case class PlluFpgaTop(cfg: PlluConfig) extends Component {
//   val io = new Bundle {
//     // TODO: 板级物理引脚
//   }
//   // val socCore = PlluSocCore(cfg)
//   // TODO: 时钟/复位/DDR4/UART/GbE/SD/SPI 连接
// }
