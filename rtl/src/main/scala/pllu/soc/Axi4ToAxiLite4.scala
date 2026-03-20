package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axi._
import spinal.lib.bus.amba4.axilite._

/** Axi4ToAxiLite4 — AXI4→AxiLite4 纯组合适配器
  *
  * 零延迟信号剥离：去掉 AXI4 的 id/burst/len/size/qos/cache/prot/lock/region/last
  * 只保留 AxiLite4 所需的 addr/data/strb/resp。
  *
  * 用于将 VexRiscv 的 AXI4 输出接入现有 AxiLite4 互联总线。
  * VexRiscv 使用 Simple 插件，不发出 burst 事务，因此信号剥离安全。
  *
  * AXI4 配置：最小化，只启用 AxiLite4 兼容所需信号
  *   - useId/useBurst/useLen/useSize/useLock/useCache/useQos/useProt/useRegion 全部关闭
  *   - useLast/useResp/useStrb 保留
  *
  * 信号命名 (SpinalHDL 生成, TOPLEVEL=Axi4ToAxiLite4):
  *   AXI4 主侧 (从机方向):
  *     io_axi4_aw_valid/ready / io_axi4_aw_payload_addr[31:0]
  *     io_axi4_w_valid/ready  / io_axi4_w_payload_data[31:0] / io_axi4_w_payload_strb[3:0]
  *     io_axi4_b_valid/ready  / io_axi4_b_payload_resp[1:0]
  *     io_axi4_ar_valid/ready / io_axi4_ar_payload_addr[31:0]
  *     io_axi4_r_valid/ready  / io_axi4_r_payload_data[31:0] / io_axi4_r_payload_resp[1:0]
  *   AxiLite4 从机侧 (主机方向):
  *     io_axil_aw_valid/ready / io_axil_aw_payload_addr[31:0] / io_axil_aw_payload_prot[2:0]
  *     io_axil_w_valid/ready  / io_axil_w_payload_data[31:0]  / io_axil_w_payload_strb[3:0]
  *     io_axil_b_valid/ready  / io_axil_b_payload_resp[1:0]
  *     io_axil_ar_valid/ready / io_axil_ar_payload_addr[31:0] / io_axil_ar_payload_prot[2:0]
  *     io_axil_r_valid/ready  / io_axil_r_payload_data[31:0]  / io_axil_r_payload_resp[1:0]
  *   时钟/复位: clk / reset (高有效)
  */
case class Axi4ToAxiLite4(
  axi4Config: Axi4Config = Axi4Config(
    addressWidth = 32,
    dataWidth    = 32,
    idWidth      = 1,
    useId        = false,
    useRegion    = false,
    useBurst     = false,
    useLock      = false,
    useCache     = false,
    useSize      = false,
    useQos       = false,
    useLen       = false,
    useLast      = false,
    useResp      = true,
    useProt      = false,
    useStrb      = true
  ),
  axilConfig: AxiLite4Config = AxiLite4Config(addressWidth = 32, dataWidth = 32)
) extends Component {

  val io = new Bundle {
    val axi4 = slave(Axi4(axi4Config))
    val axil = master(AxiLite4(axilConfig))
  }

  // AW 通道: 地址+valid/ready，丢弃 id/burst/len/size/qos/cache/prot
  io.axil.aw.valid          := io.axi4.aw.valid
  io.axi4.aw.ready          := io.axil.aw.ready
  io.axil.aw.payload.addr   := io.axi4.aw.payload.addr
  io.axil.aw.payload.prot   := 0

  // W 通道: data/strb+valid/ready
  io.axil.w.valid           := io.axi4.w.valid
  io.axi4.w.ready           := io.axil.w.ready
  io.axil.w.payload.data    := io.axi4.w.payload.data
  io.axil.w.payload.strb    := io.axi4.w.payload.strb

  // B 通道: resp+valid/ready，AXI4侧 id 固定为0 (id 字段未启用时无需处理)
  io.axi4.b.valid           := io.axil.b.valid
  io.axil.b.ready           := io.axi4.b.ready
  io.axi4.b.payload.resp    := io.axil.b.payload.resp

  // AR 通道: 地址+valid/ready
  io.axil.ar.valid          := io.axi4.ar.valid
  io.axi4.ar.ready          := io.axil.ar.ready
  io.axil.ar.payload.addr   := io.axi4.ar.payload.addr
  io.axil.ar.payload.prot   := 0

  // R 通道: data/resp+valid/ready，last/id 字段未启用时无需处理
  io.axi4.r.valid           := io.axil.r.valid
  io.axil.r.ready           := io.axi4.r.ready
  io.axi4.r.payload.data    := io.axil.r.payload.data
  io.axi4.r.payload.resp    := io.axil.r.payload.resp
}
