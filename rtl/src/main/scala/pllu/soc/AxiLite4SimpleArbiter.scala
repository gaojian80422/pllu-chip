package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axilite._

/** AxiLite4SimpleArbiter — IBus+DBus 合并仲裁器
  *
  * 将 VexRiscv 的两个总线（IBus只读 + DBus读写）合并为一个 AxiLite4 主端口。
  * DBus 优先，公平性保护：连续4次 DBus 授权后强制给 IBus 一次机会。
  *
  * 输入端口:
  *   io_ibus: AxiLite4 从机 (只有 AR/R 通道有效，AW/W/B 不使用)
  *   io_dbus: AxiLite4 从机 (全通道: AW/W/B/AR/R)
  * 输出端口:
  *   io_out:  AxiLite4 主机 (单端口，接 AxiInterconnect)
  *
  * 状态机:
  *   IDLE    → 检查 DBus AW/AR → 检查 IBus AR (公平计数器保护)
  *   DBUS_WR → 转发 DBus AW+W → 等待 B → IDLE
  *   DBUS_RD → 转发 DBus AR  → 等待 R → IDLE
  *   IBUS_RD → 转发 IBus AR  → 等待 R → IDLE
  *
  * 公平性:
  *   fairCnt: 每次授权 DBus 时 +1，授权 IBus 时清零
  *   当 fairCnt >= 4 且 IBus 有请求时，强制选择 IBus
  *
  * 生成端口名 (TOPLEVEL=AxiLite4SimpleArbiter):
  *   io_ibus_ar_valid/ready / io_ibus_ar_payload_addr[31:0] / io_ibus_ar_payload_prot[2:0]
  *   io_ibus_r_valid/ready  / io_ibus_r_payload_data[31:0]  / io_ibus_r_payload_resp[1:0]
  *   io_dbus_aw_valid/ready / io_dbus_aw_payload_addr[31:0] / io_dbus_aw_payload_prot[2:0]
  *   io_dbus_w_valid/ready  / io_dbus_w_payload_data[31:0]  / io_dbus_w_payload_strb[3:0]
  *   io_dbus_b_valid/ready  / io_dbus_b_payload_resp[1:0]
  *   io_dbus_ar_valid/ready / io_dbus_ar_payload_addr[31:0] / io_dbus_ar_payload_prot[2:0]
  *   io_dbus_r_valid/ready  / io_dbus_r_payload_data[31:0]  / io_dbus_r_payload_resp[1:0]
  *   io_out_aw_valid/ready  / io_out_aw_payload_addr[31:0]  / io_out_aw_payload_prot[2:0]
  *   io_out_w_valid/ready   / io_out_w_payload_data[31:0]   / io_out_w_payload_strb[3:0]
  *   io_out_b_valid/ready   / io_out_b_payload_resp[1:0]
  *   io_out_ar_valid/ready  / io_out_ar_payload_addr[31:0]  / io_out_ar_payload_prot[2:0]
  *   io_out_r_valid/ready   / io_out_r_payload_data[31:0]   / io_out_r_payload_resp[1:0]
  *   clk / reset (高有效)
  */
case class AxiLite4SimpleArbiter() extends Component {

  val axilCfg = AxiLite4Config(addressWidth = 32, dataWidth = 32)

  val io = new Bundle {
    val ibus = slave(AxiLite4(axilCfg))   // IBus 只读，来自 VexRiscv IBus→Axi4ToAxiLite4
    val dbus = slave(AxiLite4(axilCfg))   // DBus 读写，来自 VexRiscv DBus→Axi4ToAxiLite4
    val out  = master(AxiLite4(axilCfg))  // 单输出主端口
  }

  // ===========================================================================
  // 状态机定义
  // ===========================================================================
  object State extends SpinalEnum {
    val IDLE, DBUS_WR, DBUS_RD, IBUS_RD = newElement()
  }

  val state   = Reg(State()) init(State.IDLE)
  val fairCnt = Reg(UInt(3 bits)) init(0)  // 公平计数器，最大值7，阈值4

  // 锁存请求 payload（IDLE→转移状态时保存，AXI 协议保证 valid 期间 payload 稳定）
  val savedAddr = Reg(UInt(32 bits)) init(0)
  val savedProt = Reg(Bits(3 bits)) init(0)
  val awPhase = Reg(Bool()) init(False)  // DBUS_WR: AW 握手是否完成

  // ===========================================================================
  // 默认：所有输出无效，所有 ready 为0
  // ===========================================================================
  // IBus
  io.ibus.ar.ready            := False
  io.ibus.r.valid             := False
  io.ibus.r.payload.data      := 0
  io.ibus.r.payload.resp      := 0
  // IBus AW/W/B 不使用（只读），但需要默认值防止悬空
  io.ibus.aw.ready            := False
  io.ibus.w.ready             := False
  io.ibus.b.valid             := False
  io.ibus.b.payload.resp      := 0

  // DBus
  io.dbus.aw.ready            := False
  io.dbus.w.ready             := False
  io.dbus.b.valid             := False
  io.dbus.b.payload.resp      := 0
  io.dbus.ar.ready            := False
  io.dbus.r.valid             := False
  io.dbus.r.payload.data      := 0
  io.dbus.r.payload.resp      := 0

  // 输出端口默认无效
  io.out.aw.valid             := False
  io.out.aw.payload.addr      := 0
  io.out.aw.payload.prot      := 0
  io.out.w.valid              := False
  io.out.w.payload.data       := 0
  io.out.w.payload.strb       := 0
  io.out.b.ready              := False
  io.out.ar.valid             := False
  io.out.ar.payload.addr      := 0
  io.out.ar.payload.prot      := 0
  io.out.r.ready              := False

  // ===========================================================================
  // 仲裁逻辑
  // ===========================================================================
  val dbusWantWrite = io.dbus.aw.valid
  val dbusWantRead  = io.dbus.ar.valid && !io.dbus.aw.valid  // 写优先于读（DBus内部）
  val ibusWantRead  = io.ibus.ar.valid
  val forceFair     = (fairCnt >= 4) && ibusWantRead         // 公平强制

  switch(state) {

    // -------------------------------------------------------------------------
    is(State.IDLE) {
      // 仲裁决策与 AXI 握手分离：IDLE 只做仲裁+锁存，不检查下游 ready
      when(forceFair) {
        when(io.ibus.ar.valid) {
          io.ibus.ar.ready := True
          savedAddr := io.ibus.ar.payload.addr
          savedProt := io.ibus.ar.payload.prot
          state := State.IBUS_RD
          fairCnt := 0
        }
      }.elsewhen(dbusWantWrite) {
        when(io.dbus.aw.valid) {
          io.dbus.aw.ready := True
          savedAddr := io.dbus.aw.payload.addr
          savedProt := io.dbus.aw.payload.prot
          awPhase := False
          state := State.DBUS_WR
          fairCnt := fairCnt + 1
        }
      }.elsewhen(dbusWantRead) {
        when(io.dbus.ar.valid) {
          io.dbus.ar.ready := True
          savedAddr := io.dbus.ar.payload.addr
          savedProt := io.dbus.ar.payload.prot
          state := State.DBUS_RD
          fairCnt := fairCnt + 1
        }
      }.elsewhen(ibusWantRead) {
        when(io.ibus.ar.valid) {
          io.ibus.ar.ready := True
          savedAddr := io.ibus.ar.payload.addr
          savedProt := io.ibus.ar.payload.prot
          state := State.IBUS_RD
          fairCnt := 0
        }
      }
    }

    // -------------------------------------------------------------------------
    // DBus 写进行中：先 AW 握手，再 W+B
    is(State.DBUS_WR) {
      when(!awPhase) {
        // AW 通道: 转发锁存的地址
        io.out.aw.valid         := True
        io.out.aw.payload.addr  := savedAddr
        io.out.aw.payload.prot  := savedProt
        when(io.out.aw.ready) {
          awPhase := True
        }
      }.otherwise {
        // W 通道直连
        io.out.w.valid          := io.dbus.w.valid
        io.out.w.payload.data   := io.dbus.w.payload.data
        io.out.w.payload.strb   := io.dbus.w.payload.strb
        io.dbus.w.ready         := io.out.w.ready
      }

      // B 通道反向直连
      io.dbus.b.valid             := io.out.b.valid
      io.dbus.b.payload.resp      := io.out.b.payload.resp
      io.out.b.ready              := io.dbus.b.ready

      when(io.out.b.valid && io.dbus.b.ready) {
        awPhase := False
        state := State.IDLE
      }
    }

    // -------------------------------------------------------------------------
    // DBus 读进行中：转发锁存地址，等待 R 响应
    is(State.DBUS_RD) {
      // AR 通道: 转发锁存的地址
      io.out.ar.valid             := True
      io.out.ar.payload.addr      := savedAddr
      io.out.ar.payload.prot      := savedProt

      // R 通道反向直连
      io.dbus.r.valid             := io.out.r.valid
      io.dbus.r.payload.data      := io.out.r.payload.data
      io.dbus.r.payload.resp      := io.out.r.payload.resp
      io.out.r.ready              := io.dbus.r.ready

      when(io.out.r.valid && io.dbus.r.ready) {
        state := State.IDLE
      }
    }

    // -------------------------------------------------------------------------
    // IBus 读进行中：转发锁存地址，等待 R 响应
    is(State.IBUS_RD) {
      // AR 通道: 转发锁存的地址
      io.out.ar.valid             := True
      io.out.ar.payload.addr      := savedAddr
      io.out.ar.payload.prot      := savedProt

      // R 通道反向直连
      io.ibus.r.valid             := io.out.r.valid
      io.ibus.r.payload.data      := io.out.r.payload.data
      io.ibus.r.payload.resp      := io.out.r.payload.resp
      io.out.r.ready              := io.ibus.r.ready

      when(io.out.r.valid && io.ibus.r.ready) {
        state := State.IDLE
      }
    }
  }
}
