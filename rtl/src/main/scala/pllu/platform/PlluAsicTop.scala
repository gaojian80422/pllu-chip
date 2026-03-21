package pllu.platform

import spinal.core._
import pllu.PlluConfig
import pllu.soc._

/** ASIC 平台顶层（骨架）
  *
  * 未来实现时负责:
  *   - Pad ring
  *   - PLL
  *   - DDR PHY（DramPort -> 真正的 DFI 或 PHY 原生接口）
  *   - 以太网 PHY
  *   - DFT/JTAG/Scan/BIST
  *   - 多电压域、IO standard、上电复位
  */
// case class PlluAsicTop(cfg: PlluConfig) extends Component {
//   val io = new Bundle {
//     // TODO: 芯片级引脚
//   }
//   // val socCore = PlluSocCore(cfg)
//   // TODO: pad ring + PHY + PLL + DFT 连接
// }
