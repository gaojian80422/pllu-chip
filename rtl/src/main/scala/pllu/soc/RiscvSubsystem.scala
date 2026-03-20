package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axi._
import spinal.lib.bus.amba4.axilite._
import vexriscv._
import vexriscv.plugin._

/** RiscvSubsystem — VexRiscv CPU 薄封装
  *
  * VexRiscv RV32IMC CPU + IBus/DBus → AXI4 → AxiLite4 → AxiLite4SimpleArbiter
  *
  * 架构:
  *   VexRiscv CPU (rework 后暴露 iBusAxi/dBusAxi AXI4 端口)
  *     ├── iBusAxi (Axi4ReadOnly, fullConfig) ─→ 手动剥离 → AxiLite4 ─┐
  *     └── dBusAxi (Axi4, fullConfig)         ─→ 手动剥离 → AxiLite4 ─┤
  *                                                                      ├── AxiLite4SimpleArbiter → io.axiMaster
  *   io.irq      → CsrPlugin.externalInterrupt (直接驱动 cpu 输入端口)
  *   io.timerIrq → CsrPlugin.timerInterrupt    (直接驱动 cpu 输入端口)
  *
  * 信号名 (TOPLEVEL=RiscvSubsystem):
  *   io_axiMaster_aw_valid/ready / io_axiMaster_aw_payload_addr[31:0] / io_axiMaster_aw_payload_prot[2:0]
  *   io_axiMaster_w_valid/ready  / io_axiMaster_w_payload_data[31:0]  / io_axiMaster_w_payload_strb[3:0]
  *   io_axiMaster_b_valid/ready  / io_axiMaster_b_payload_resp[1:0]
  *   io_axiMaster_ar_valid/ready / io_axiMaster_ar_payload_addr[31:0] / io_axiMaster_ar_payload_prot[2:0]
  *   io_axiMaster_r_valid/ready  / io_axiMaster_r_payload_data[31:0]  / io_axiMaster_r_payload_resp[1:0]
  *   io_irq[1]      — 外部中断
  *   io_timerIrq[1] — 定时器中断
  *   clk / reset (高有效)
  */
case class RiscvSubsystem() extends Component {
  val axilConfig = AxiLite4Config(addressWidth = 32, dataWidth = 32)

  val io = new Bundle {
    val axiMaster = master(AxiLite4(axilConfig))
    val irq       = in Bool()
    val timerIrq  = in Bool()
  }

  // =========================================================================
  // 1. VexRiscv CPU 配置与实例化
  // =========================================================================
  val cpuConfig = VexRiscvConfig(
    plugins = List(
      new IBusSimplePlugin(
        resetVector             = 0x00000000L,
        cmdForkOnSecondStage    = false,
        cmdForkPersistence      = true
      ),
      new DBusSimplePlugin(
        catchAddressMisaligned  = false,
        catchAccessFault        = false
      ),
      new CsrPlugin(CsrPluginConfig.smallest),
      new DecoderSimplePlugin(),
      new RegFilePlugin(regFileReadyKind = plugin.SYNC, zeroBoot = false),
      new IntAluPlugin,
      new SrcPlugin(separatedAddSub = false),
      new FullBarrelShifterPlugin,
      new HazardSimplePlugin(
        bypassExecute           = true,
        bypassMemory            = true,
        bypassWriteBack         = true,
        bypassWriteBackBuffer   = true
      ),
      new BranchPlugin(earlyBranch = false),
      new MulPlugin,
      new DivPlugin,
      new ExternalInterruptArrayPlugin(arrayWidth = 8)
    )
  )
  val cpu = new VexRiscv(cpuConfig)

  // =========================================================================
  // 2. rework: 进入 VexRiscv 作用域，转换 IBus/DBus → AXI4 端口
  //    参考: VexRiscvAxi4WithIntegratedJtag (VexRiscv demo)
  //
  //    plugin 原始总线在 VexRiscv build() 时成为其 IO 端口。
  //    rework 中 setAsDirectionLess() 去除方向后，toAxi4*() 在 cpu 内部
  //    创建转换逻辑，master() 重新暴露为 cpu 组件的输出端口。
  //    中断信号保持原样（不 setAsDirectionLess），从父组件直接驱动。
  // =========================================================================
  var iBusAxi : Axi4ReadOnly = null
  var dBusAxi : Axi4 = null

  cpu.rework {
    for (plugin <- cpuConfig.plugins) plugin match {
      case p: IBusSimplePlugin =>
        p.iBus.setAsDirectionLess()
        iBusAxi = master(p.iBus.toAxi4ReadOnly().toFullConfig()).setName("iBusAxi")

      case p: DBusSimplePlugin =>
        p.dBus.setAsDirectionLess()
        dBusAxi = master(p.dBus.toAxi4Shared().toAxi4().toFullConfig()).setName("dBusAxi")

      case _ =>  // 中断端口不在 rework 中处理
    }
  }

  // =========================================================================
  // 3. 中断连接（父组件作用域）
  //    直接通过 plugin 引用驱动 VexRiscv 的输入端口。
  //    CsrPlugin 创建的 timerInterrupt/externalInterrupt/softwareInterrupt
  //    以及 ExternalInterruptArrayPlugin 创建的 externalInterruptArray
  //    都是 cpu 组件的 in() 端口，从父组件驱动是合法的。
  //    参考: Murax SoC (VexRiscv demo)
  // =========================================================================
  val csrPlugin = cpuConfig.plugins.collectFirst { case p: CsrPlugin => p }.get
  csrPlugin.timerInterrupt    := io.timerIrq
  // externalInterrupt 由 ExternalInterruptArrayPlugin 内部驱动，不在此处连接
  csrPlugin.softwareInterrupt := False

  val extIrqPlugin = cpuConfig.plugins.collectFirst { case p: ExternalInterruptArrayPlugin => p }.get
  extIrqPlugin.externalInterruptArray := io.irq.asBits.resize(8)

  // =========================================================================
  // 4. AXI4 (cpu 输出端口) → AxiLite4 信号剥离 + AxiLite4SimpleArbiter
  //    VexRiscv SimplePlugin AXI4 是单拍事务，直接提取 addr/data/strb/resp。
  //    AXI4 的 id/burst/len/size/cache/qos/prot/lock/region/last 被丢弃。
  // =========================================================================
  val arbiter = AxiLite4SimpleArbiter()

  // --- IBus AXI4ReadOnly → AxiLite4 IBus 端口（只读：AR/R 通道）---
  // 注意: 需要在 AR 通道加入寄存器打断组合环路。
  // VexRiscv 内部 dBus.ready → pipeline hazard → iBus.cmd.valid 形成组合路径，
  // 与仲裁器的 forceFair(ibusWantRead) → dbusAwReady 组合形成环路。
  // 用 m2sPipe 寄存 AR valid/payload 打断此环路（增加1拍延迟，不影响正确性）。
  val iBusArPiped = iBusAxi.ar.m2sPipe()

  // AR 通道（经过 pipe）
  arbiter.io.ibus.ar.valid          := iBusArPiped.valid
  iBusArPiped.ready                 := arbiter.io.ibus.ar.ready
  arbiter.io.ibus.ar.payload.addr   := iBusArPiped.payload.addr
  arbiter.io.ibus.ar.payload.prot   := 0

  // R 通道
  iBusAxi.r.valid                   := arbiter.io.ibus.r.valid
  arbiter.io.ibus.r.ready           := iBusAxi.r.ready
  iBusAxi.r.payload.data            := arbiter.io.ibus.r.payload.data
  iBusAxi.r.payload.resp            := arbiter.io.ibus.r.payload.resp
  iBusAxi.r.payload.last            := True  // 单拍，永远 last
  iBusAxi.r.payload.id              := 0

  // IBus AW/W/B 不使用（只读），需设默认值
  arbiter.io.ibus.aw.valid          := False
  arbiter.io.ibus.aw.payload.addr   := 0
  arbiter.io.ibus.aw.payload.prot   := 0
  arbiter.io.ibus.w.valid           := False
  arbiter.io.ibus.w.payload.data    := 0
  arbiter.io.ibus.w.payload.strb    := 0
  arbiter.io.ibus.b.ready           := False

  // --- DBus AXI4 → AxiLite4 DBus 端口（读写：全通道）---
  // AW 通道
  arbiter.io.dbus.aw.valid          := dBusAxi.aw.valid
  dBusAxi.aw.ready                  := arbiter.io.dbus.aw.ready
  arbiter.io.dbus.aw.payload.addr   := dBusAxi.aw.payload.addr
  arbiter.io.dbus.aw.payload.prot   := 0

  // W 通道
  arbiter.io.dbus.w.valid           := dBusAxi.w.valid
  dBusAxi.w.ready                   := arbiter.io.dbus.w.ready
  arbiter.io.dbus.w.payload.data    := dBusAxi.w.payload.data
  arbiter.io.dbus.w.payload.strb    := dBusAxi.w.payload.strb

  // B 通道
  dBusAxi.b.valid                   := arbiter.io.dbus.b.valid
  arbiter.io.dbus.b.ready           := dBusAxi.b.ready
  dBusAxi.b.payload.resp            := arbiter.io.dbus.b.payload.resp
  dBusAxi.b.payload.id              := 0

  // AR 通道
  arbiter.io.dbus.ar.valid          := dBusAxi.ar.valid
  dBusAxi.ar.ready                  := arbiter.io.dbus.ar.ready
  arbiter.io.dbus.ar.payload.addr   := dBusAxi.ar.payload.addr
  arbiter.io.dbus.ar.payload.prot   := 0

  // R 通道
  dBusAxi.r.valid                   := arbiter.io.dbus.r.valid
  arbiter.io.dbus.r.ready           := dBusAxi.r.ready
  dBusAxi.r.payload.data            := arbiter.io.dbus.r.payload.data
  dBusAxi.r.payload.resp            := arbiter.io.dbus.r.payload.resp
  dBusAxi.r.payload.last            := True  // 单拍
  dBusAxi.r.payload.id              := 0

  // =========================================================================
  // 5. 仲裁器输出 → 顶层 IO
  // =========================================================================
  io.axiMaster <> arbiter.io.out
}
