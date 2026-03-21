package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axilite._
import pllu._

/** PlluSocCore — 芯片顶层集成模块
  *
  * 将PlluCluster与SoC外设组装成完整系统。
  *
  * 互联拓扑:
  *   RiscvSubsystem.axiMaster → AxiInterconnect (生产模式, 4从机)
  *     slave0 (0x0000_0000-0x0001_7FFF) → RiscvSram (96KB)
  *     slave1 (0x2000_0000-0x207F_FFFF) → L2Sram (RISC-V端口, AXI→L2适配)
  *     slave2 (0x4000_0000-0x7FFF_FFFF) → DRAM外部IO
  *     slave3 (0x8000_0000-0x8FFF_FFFF) → MmioDecoder → 10个外设
  *
  * DMA数据路径:
  *   PlluCluster.dmaXxx → DmaRequestArbiter → DmaController
  *   DmaController.l1端口 → L1 demux(根据plluId) → PlluCluster.dmaL1Xxx[plluId]
  *   DmaController.l2端口 → L2Sram.dma端口
  *   DmaController.dram端口 → 外部IO
  *
  * 中断映射 (hardware_spec):
  *   0=DMA完成, 1=GbE_rx, 2=GbE_tx, 3=SD,
  *   4=温度告警, 5=Watchdog超时, 6=Timer, 7=PLLU异常
  */
case class PlluSocCore(cfg: PlluConfig) extends Component {

  val io = new Bundle {
    // 时钟/复位（wrapper 提供 clk_io 域）
    val clk_io    = in Bool()     // 125MHz，给 UART/SPI/SD/GbE
    val rst_io_n  = in Bool()     // clk_io 域同步复位（低有效）

    // DRAM — 简单 req/grant 协议（DmaController 驱动）
    val dram      = master(DramPort())

    // GbE — 预留 AxiLite 接口（wrapper 决定 stub 或接真实 IP）
    val gbe_axi   = master(AxiLite4(AxiLite4Config(addressWidth = 32, dataWidth = 32)))
    val gbe_irq_rx = in Bool()
    val gbe_irq_tx = in Bool()

    // SD 4-bit — SdController 物理端口
    val sd        = master(SdPort())

    // SPI Flash — SpiFlashCtrl 物理端口
    val spi       = master(SpiPort())

    // UART
    val uartTx = out Bool()
    val uartRx = in  Bool()

    // LED
    val led = out Bits(3 bits)

    // GPIO
    val gpioIn  = in  Bits(8 bits)
    val gpioOut = out Bits(8 bits)
  }

  // ==========================================================================
  // 子模块例化
  // ==========================================================================
  val plluCluster     = PlluCluster(cfg)
  val l2Sram          = L2Sram(cfg)
  val dmaController   = DmaController(cfg)
  val dmaArbiter      = DmaRequestArbiter(numPllus = cfg.numPllus)
  val riscvSubsystem  = RiscvSubsystem()
  val axiInterconnect = AxiInterconnect(simMode = false)
  val mmioDecoder     = MmioDecoder()
  val riscvSram       = RiscvSram(sizeBytes = cfg.riscvSramBytes)
  val globalCtrl      = GlobalCtrl(numPllus = cfg.numPllus)
  val interruptCtrl   = InterruptCtrl(numSources = cfg.numIntSources)
  val watchdog        = Watchdog(width = cfg.wdtWidth)
  val plluDebugBridge = PlluDebugBridge(numPllus = cfg.numPllus)
  val axiCdcBridge    = AxiCdcBridge(AxiLite4Config(addressWidth = 8, dataWidth = 32))
  val uartCtrl        = UartCtrl()
  val gpioCtrl        = GpioCtrl()
  val timerCtrl       = TimerCtrl()
  val sdController    = SdController()
  val spiFlashCtrl    = SpiFlashCtrl()
  val tempAlert       = TempAlert()

  // ==========================================================================
  // 1. RiscvSubsystem → AxiInterconnect (主端口)
  // ==========================================================================
  axiInterconnect.io.mst <> riscvSubsystem.io.axiMaster

  // ==========================================================================
  // 2. AxiInterconnect slave0 → RiscvSram (地址宽度适配: 32→17)
  // ==========================================================================
  connectAxiWithAddrResize(axiInterconnect.io.slv0, riscvSram.io.axi, cfg.riscvSramAddrWidth)

  // ==========================================================================
  // 3. AxiInterconnect slave1 → L2Sram RISC-V端口 (AXI→L2 适配)
  //    AXI写: l2Sram.rvReq=1, rvWr=1, rvAddr=低23位, rvWrData
  //    AXI读: l2Sram.rvReq=1, rvWr=0, rvAddr=低23位
  //    单周期操作, grant作为AXI响应
  // ==========================================================================
  val l2AxiAdapter = new Area {
    val axi = axiInterconnect.io.slv1

    // L2 RISC-V端口: 128-bit数据, 但AXI是32-bit
    // 简化: 使用32-bit数据, 低位对齐到128-bit
    // AXI写通道状态机
    val wIdle  = Reg(Bool()) init(True)
    val awAddr = Reg(UInt(23 bits)) init(0)
    val wData  = Reg(Bits(32 bits)) init(0)
    val wStrb  = Reg(Bits(4 bits)) init(0)
    val awGot  = Reg(Bool()) init(False)
    val wGot   = Reg(Bool()) init(False)

    // AW/W ready: IDLE时接受
    axi.aw.ready := wIdle
    axi.w.ready  := wIdle

    when(wIdle) {
      when(axi.aw.valid) {
        awAddr := axi.aw.payload.addr(22 downto 0)
        awGot  := True
      }
      when(axi.w.valid) {
        wData := axi.w.payload.data
        wStrb := axi.w.payload.strb
        wGot  := True
      }
    }

    val awAvail = awGot || (wIdle && axi.aw.valid)
    val wAvail  = wGot  || (wIdle && axi.w.valid)
    val doWrite = wIdle && awAvail && wAvail

    val effAddr = Mux(awGot, awAddr, axi.aw.payload.addr(22 downto 0))
    val effData = Mux(wGot, wData, axi.w.payload.data)

    // 写L2: 32-bit对齐到128-bit低位
    val wrPending = Reg(Bool()) init(False)

    when(doWrite) {
      wIdle     := False
      wrPending := True
      awGot     := False
      wGot      := False
    }

    // B响应
    axi.b.valid        := wrPending
    axi.b.payload.resp := 0
    when(wrPending && axi.b.ready) {
      wrPending := False
      wIdle     := True
    }

    // 读通道状态机
    val rIdle     = Reg(Bool()) init(True)
    val rAddr     = Reg(UInt(23 bits)) init(0)
    val rDataReg  = Reg(Bits(32 bits)) init(0)
    val rDataValid = Reg(Bool()) init(False)
    val rWaitCy   = Reg(Bool()) init(False)  // readSync需要1周期延迟

    axi.ar.ready := rIdle

    when(rIdle && axi.ar.valid) {
      rAddr  := axi.ar.payload.addr(22 downto 0)
      rIdle  := False
      rWaitCy := True
    }

    // readSync: 地址送出后1周期数据可用
    when(rWaitCy) {
      rWaitCy    := False
      rDataReg   := l2Sram.io.rvRdData(31 downto 0)  // 取低32位
      rDataValid := True
    }

    axi.r.valid        := rDataValid
    axi.r.payload.data := rDataReg
    axi.r.payload.resp := 0

    when(rDataValid && axi.r.ready) {
      rDataValid := False
      rIdle      := True
    }

    // L2 RISC-V端口连线
    l2Sram.io.rvReq    := doWrite || (!rIdle && !rDataValid)
    l2Sram.io.rvWr     := doWrite
    l2Sram.io.rvAddr   := Mux(doWrite, effAddr, rAddr)
    l2Sram.io.rvWrData := effData.resize(128)
  }

  // ==========================================================================
  // 4. AxiInterconnect slave2 → DRAM外部IO
  //    AXI Lite 32-bit → DRAM(128-bit) 简化适配
  //    RISC-V侧DRAM访问 (采样/固件下载) 使用AXI接口
  //    注意: DMA有自己的DRAM端口, 这里只处理RISC-V的DRAM访问
  // ==========================================================================
  val dramAxiAdapter = new Area {
    val axi = axiInterconnect.io.slv2

    // RISC-V DRAM访问: 简单stub, 对写返回OKAY, 对读返回0
    // 实际的128-bit DRAM通路由DmaController直接驱动
    val wIdle  = Reg(Bool()) init(True)
    val awGot  = Reg(Bool()) init(False)
    val wGot   = Reg(Bool()) init(False)

    axi.aw.ready := wIdle
    axi.w.ready  := wIdle

    when(wIdle) {
      when(axi.aw.valid) { awGot := True }
      when(axi.w.valid)  { wGot  := True }
    }

    val awAvail = awGot || (wIdle && axi.aw.valid)
    val wAvail  = wGot  || (wIdle && axi.w.valid)
    val doWrite = wIdle && awAvail && wAvail

    val bPending = Reg(Bool()) init(False)
    when(doWrite) {
      wIdle    := False
      bPending := True
      awGot    := False
      wGot     := False
    }

    axi.b.valid        := bPending
    axi.b.payload.resp := 0
    when(bPending && axi.b.ready) {
      bPending := False
      wIdle    := True
    }

    // 读通道: 返回0
    val rIdle  = Reg(Bool()) init(True)
    val rValid = Reg(Bool()) init(False)

    axi.ar.ready := rIdle
    when(rIdle && axi.ar.valid) {
      rIdle  := False
      rValid := True
    }

    axi.r.valid        := rValid
    axi.r.payload.data := 0
    axi.r.payload.resp := 0

    when(rValid && axi.r.ready) {
      rValid := False
      rIdle  := True
    }
  }

  // ==========================================================================
  // 5. AxiInterconnect slave3 → MmioDecoder
  // ==========================================================================
  axiInterconnect.io.slv3 <> mmioDecoder.io.mst

  // ==========================================================================
  // 6. MmioDecoder slv[0] → GlobalCtrl (地址裁剪 32→8)
  // ==========================================================================
  connectAxiWithAddrResize(mmioDecoder.io.slv(0), globalCtrl.io.axi, 8)

  // ==========================================================================
  // 7. MmioDecoder slv[1] → PlluDebugBridge (地址裁剪 32→addrWidth)
  // ==========================================================================
  connectAxiWithAddrResize(mmioDecoder.io.slv(1), plluDebugBridge.io.axi, plluDebugBridge.addrWidth)

  // PlluDebugBridge → PlluCluster调试总线
  plluCluster.io.debugAddr   := plluDebugBridge.io.debugAddr
  plluCluster.io.debugWrData := plluDebugBridge.io.debugWrData
  plluCluster.io.debugWrEn   := plluDebugBridge.io.debugWrEn
  plluDebugBridge.io.debugRdData := plluCluster.io.debugRdData

  // ==========================================================================
  // 8. MmioDecoder slv[2] → DmaController AXI寄存器接口
  //    DmaController没有AXI slave端口, 需要手写适配
  //    映射: 0x00-0x08 = 基地址寄存器写 (baseRegSel 0/1/2)
  // ==========================================================================
  val dmaAxiSlave = new Area {
    val axi = mmioDecoder.io.slv(2)

    // 写通道: 写到基地址寄存器
    val wIdle  = Reg(Bool()) init(True)
    val awAddr = Reg(UInt(32 bits)) init(0)
    val wData  = Reg(UInt(32 bits)) init(0)
    val awGot  = Reg(Bool()) init(False)
    val wGot   = Reg(Bool()) init(False)

    axi.aw.ready := wIdle
    axi.w.ready  := wIdle

    when(wIdle) {
      when(axi.aw.valid) {
        awAddr := axi.aw.payload.addr
        awGot  := True
      }
      when(axi.w.valid) {
        wData := axi.w.payload.data.asUInt
        wGot  := True
      }
    }

    val awAvail = awGot || (wIdle && axi.aw.valid)
    val wAvail  = wGot  || (wIdle && axi.w.valid)
    val doWrite = wIdle && awAvail && wAvail

    val effAddr = Mux(awGot, awAddr, axi.aw.payload.addr)
    val effData = Mux(wGot, wData, axi.w.payload.data.asUInt)

    // 写解码: 偏移地址分发
    val writeOffset = effAddr(5 downto 0)

    // 基地址寄存器: +0x20, +0x24, +0x28 → baseRegSel 0/1/2
    val isBaseRegWrite = doWrite && (
      writeOffset === U"6'h20" || writeOffset === U"6'h24" || writeOffset === U"6'h28"
    )
    dmaController.io.baseRegWr   := isBaseRegWrite
    dmaController.io.baseRegSel  := writeOffset(3 downto 2)  // 0x20→0, 0x24→1, 0x28→2
    dmaController.io.baseRegData := effData

    // 超时配置: +0x2C
    val timeoutCfgReg = Reg(UInt(20 bits)) init(0)
    when(doWrite && writeOffset === U"6'h2C") {
      timeoutCfgReg := effData(19 downto 0)
    }
    dmaController.io.timeoutCfg := timeoutCfgReg

    val bPending = Reg(Bool()) init(False)
    when(doWrite) {
      wIdle    := False
      bPending := True
      awGot    := False
      wGot     := False
    }

    axi.b.valid        := bPending
    axi.b.payload.resp := 0
    when(bPending && axi.b.ready) {
      bPending := False
      wIdle    := True
    }

    // 读通道: 返回DMA状态/错误/超时配置
    val rIdle  = Reg(Bool()) init(True)
    val rValid = Reg(Bool()) init(False)
    val rData  = Reg(Bits(32 bits)) init(0)

    val readOffset = axi.ar.payload.addr(5 downto 0)

    // 读 DMA_ERROR 时清除 timeoutError (read-to-clear)
    dmaController.io.clearTimeoutError := False  // 默认
    axi.ar.ready := rIdle
    when(rIdle && axi.ar.valid) {
      rIdle  := False
      rValid := True
      // 读解码
      switch(readOffset) {
        is(U"6'h00") {  // +0x000: DMA_STATUS
          rData := dmaController.io.queueCnt.asBits.resize(16) ## B(0, 15 bits) ## dmaController.io.busy.asBits
        }
        is(U"6'h04") {  // +0x004: DMA_ERROR (bit0=timeout, read-to-clear)
          rData := B(0, 31 bits) ## dmaController.io.timeoutError.asBits
          dmaController.io.clearTimeoutError := True
        }
        is(U"6'h2C") {  // +0x02C: DMA_TIMEOUT (读回当前配置)
          rData := timeoutCfgReg.asBits.resize(32)
        }
        default {
          rData := B(0, 32 bits)
        }
      }
    }

    axi.r.valid        := rValid
    axi.r.payload.data := rData
    axi.r.payload.resp := 0

    when(rValid && axi.r.ready) {
      rValid := False
      rIdle  := True
    }
  }

  // ==========================================================================
  // 9. MmioDecoder slv[3] → GbE AxiLite 透传到外部（wrapper 决定 stub 或真实 IP）
  // ==========================================================================
  io.gbe_axi <> mmioDecoder.io.slv(3)

  // ==========================================================================
  // 10. MmioDecoder slv[4] → SdController（地址裁剪 32→8）
  // ==========================================================================
  connectAxiWithAddrResize(mmioDecoder.io.slv(4), sdController.io.axi, 8)

  // ==========================================================================
  // 11. MmioDecoder slv[5] → SpiFlashCtrl（地址裁剪 32→8）
  // ==========================================================================
  connectAxiWithAddrResize(mmioDecoder.io.slv(5), spiFlashCtrl.io.axi, 8)

  // ==========================================================================
  // 12. MmioDecoder slv[6] → UartCtrl (地址裁剪 32→8)
  //     Phase 1简化: UART运行在core时钟域, 不经过CDC桥
  //     AxiCdcBridge已例化但暂不使用, 后续Sub5接入真正IO时钟域
  // ==========================================================================
  connectAxiWithAddrResize(mmioDecoder.io.slv(6), uartCtrl.io.axi, 8)
  // AxiCdcBridge tie-off (暂不使用)
  axiCdcBridge.io.clk_io := io.clk_io
  axiCdcBridge.io.rst_io := !io.rst_io_n  // rst_io 高有效，rst_io_n 低有效
  axiCdcBridge.io.axiIn.aw.valid := False
  axiCdcBridge.io.axiIn.aw.payload.addr := 0
  axiCdcBridge.io.axiIn.aw.payload.prot := 0
  axiCdcBridge.io.axiIn.w.valid  := False
  axiCdcBridge.io.axiIn.w.payload.data := 0
  axiCdcBridge.io.axiIn.w.payload.strb := 0
  axiCdcBridge.io.axiIn.b.ready  := False
  axiCdcBridge.io.axiIn.ar.valid := False
  axiCdcBridge.io.axiIn.ar.payload.addr := 0
  axiCdcBridge.io.axiIn.ar.payload.prot := 0
  axiCdcBridge.io.axiIn.r.ready  := False
  axiCdcBridge.io.axiOut.aw.ready := True
  axiCdcBridge.io.axiOut.w.ready  := True
  axiCdcBridge.io.axiOut.b.valid  := False
  axiCdcBridge.io.axiOut.b.payload.resp := 0
  axiCdcBridge.io.axiOut.ar.ready := True
  axiCdcBridge.io.axiOut.r.valid  := False
  axiCdcBridge.io.axiOut.r.payload.data := 0
  axiCdcBridge.io.axiOut.r.payload.resp := 0

  // ==========================================================================
  // 13. MmioDecoder slv[7] → GpioCtrl (地址裁剪 32→8)
  // ==========================================================================
  connectAxiWithAddrResize(mmioDecoder.io.slv(7), gpioCtrl.io.axi, 8)

  // ==========================================================================
  // 14. MmioDecoder slv[8] → InterruptCtrl (地址裁剪 32→8)
  // ==========================================================================
  connectAxiWithAddrResize(mmioDecoder.io.slv(8), interruptCtrl.io.axi, 8)

  // ==========================================================================
  // 15. MmioDecoder slv[9] → TimerCtrl (地址裁剪 32→8)
  // ==========================================================================
  connectAxiWithAddrResize(mmioDecoder.io.slv(9), timerCtrl.io.axi, 8)

  // ==========================================================================
  // 16. 中断控制器连接
  //     sources: 0=DMA完成, 1=GbE_rx, 2=GbE_tx, 3=SD,
  //              4=温度告警, 5=Watchdog超时, 6=Timer, 7=PLLU异常
  // ==========================================================================
  val plluAnyError = plluCluster.io.plluError.map(_.orR).reduce(_ || _)

  interruptCtrl.io.sources := Cat(
    plluAnyError,            // bit 7: PLLU异常
    timerCtrl.io.irq,        // bit 6: Timer
    watchdog.io.timeout,     // bit 5: Watchdog超时
    tempAlert.io.alert,      // bit 4: 温度告警（对齐 Spec）
    sdController.io.irq,     // bit 3: SD
    io.gbe_irq_tx,           // bit 2: GbE_tx
    io.gbe_irq_rx,           // bit 1: GbE_rx
    dmaController.io.done    // bit 0: DMA完成
  )

  // InterruptCtrl.irq → RiscvSubsystem.irq
  riscvSubsystem.io.irq     := interruptCtrl.io.irq
  riscvSubsystem.io.timerIrq := timerCtrl.io.irq

  // ==========================================================================
  // 17. GlobalCtrl ↔ PlluCluster
  // ==========================================================================
  // chipStatus: [0]=有PLLU忙, [1]=有PLLU错误
  globalCtrl.io.chipStatus := B(0, 30 bits) ## plluCluster.io.plluError.map(_.orR).reduce(_ || _).asBits ## plluCluster.io.plluBusy.orR.asBits

  plluCluster.io.plluStart   := globalCtrl.io.plluStart
  plluCluster.io.plluStop    := globalCtrl.io.plluStop
  plluCluster.io.barrierMask := globalCtrl.io.barrierMask
  plluCluster.io.barrierReset := globalCtrl.io.plluStop.orR  // 任一PLLU停止时复位barrier

  // errorMap: 任何位有错误
  val errorBits = Bits(cfg.numPllus bits)
  for (i <- 0 until cfg.numPllus) {
    errorBits(i) := plluCluster.io.plluError(i).orR
  }
  globalCtrl.io.errorMap := errorBits

  // temperature: 从GpioCtrl透传
  globalCtrl.io.temperature := gpioCtrl.io.temp_out

  // TempAlert: GpioCtrl.temp_out → TempAlert → 中断 bit4
  tempAlert.io.temp_adc  := gpioCtrl.io.temp_out
  tempAlert.io.threshold := globalCtrl.io.tempThreshold

  // ==========================================================================
  // 18. Watchdog ↔ GlobalCtrl
  // ==========================================================================
  watchdog.io.reload := globalCtrl.io.wdtReload
  // watchdog.io.timeout → 中断源bit 4 (由软件决定是否复位)

  // ==========================================================================
  // 19. DMA数据路径
  //     PlluCluster → DmaRequestArbiter → DmaController
  // ==========================================================================
  // PlluCluster → DmaRequestArbiter
  for (i <- 0 until cfg.numPllus) {
    dmaArbiter.io.plluReq(i)     := plluCluster.io.dmaReq(i)
    dmaArbiter.io.plluReq2d(i)   := plluCluster.io.dmaReq2d(i)
    dmaArbiter.io.plluSrcOfs(i)  := plluCluster.io.dmaSrcOfs(i)
    dmaArbiter.io.plluDstAddr(i) := plluCluster.io.dmaDstAddr(i)
    dmaArbiter.io.plluLen(i)     := plluCluster.io.dmaLen(i)
    dmaArbiter.io.plluBaseSel(i) := plluCluster.io.dmaBaseSel(i)
    dmaArbiter.io.plluDir(i)     := plluCluster.io.dmaDir(i)
    dmaArbiter.io.plluDst2d(i)   := plluCluster.io.dmaDst2d(i)
    dmaArbiter.io.plluImm2d(i)   := plluCluster.io.dmaImm2d(i)
  }

  // DmaRequestArbiter → DmaController
  dmaController.io.req       := dmaArbiter.io.outReq
  dmaController.io.req2d     := dmaArbiter.io.outReq2d
  dmaController.io.srcOffset := dmaArbiter.io.outSrcOfs
  dmaController.io.dstAddr   := dmaArbiter.io.outDstAddr
  dmaController.io.length    := dmaArbiter.io.outLen
  dmaController.io.baseSel   := dmaArbiter.io.outBaseSel
  dmaController.io.direction := dmaArbiter.io.outDir
  dmaController.io.plluId    := dmaArbiter.io.outPlluId.resize(6)

  // DmaController.done → DmaRequestArbiter → PlluCluster
  dmaArbiter.io.outDone := dmaController.io.done
  for (i <- 0 until cfg.numPllus) {
    plluCluster.io.dmaDone(i) := dmaArbiter.io.plluDone(i)
  }

  // DmaController waitDma: 始终连接false(通过Arbiter的done机制处理)
  dmaController.io.waitDma := False

  // ==========================================================================
  // 20. DMA L1端口 demux: DmaController.l1 → PlluCluster.dmaL1[plluId]
  //     根据DmaController.plluId选择目标PLLU
  // ==========================================================================
  val dmaPlluId = dmaController.io.plluId

  for (i <- 0 until cfg.numPllus) {
    plluCluster.io.dmaL1Req(i)    := dmaController.io.l1Req && (dmaPlluId === U(i, 6 bits))
    plluCluster.io.dmaL1Wr(i)     := dmaController.io.l1Wr
    plluCluster.io.dmaL1Addr(i)   := dmaController.io.l1Addr.resize(cfg.l1AddrWidth)
    plluCluster.io.dmaL1WrData(i) := dmaController.io.l1WrData
  }

  // L1 grant/rdData mux: 选中PLLU的grant/rdData回传给DmaController
  dmaController.io.l1Grant  := False
  dmaController.io.l1RdData := B(0, 128 bits)
  for (i <- 0 until cfg.numPllus) {
    when(dmaPlluId === U(i, 6 bits)) {
      dmaController.io.l1Grant  := plluCluster.io.dmaL1Grant(i)
      dmaController.io.l1RdData := plluCluster.io.dmaL1RdData(i)
    }
  }

  // ==========================================================================
  // 21. DMA L2端口 → L2Sram.dma端口
  // ==========================================================================
  l2Sram.io.dmaReq    := dmaController.io.l2Req
  l2Sram.io.dmaWr     := dmaController.io.l2Wr
  l2Sram.io.dmaAddr   := dmaController.io.l2Addr
  l2Sram.io.dmaWrData := dmaController.io.l2WrData
  dmaController.io.l2RdData := l2Sram.io.dmaRdData
  dmaController.io.l2Grant  := l2Sram.io.dmaGrant

  // ==========================================================================
  // 22. DMA DRAM端口 → 外部IO
  // ==========================================================================
  io.dram.req    := dmaController.io.dramReq
  io.dram.wr     := dmaController.io.dramWr
  io.dram.addr   := dmaController.io.dramAddr
  io.dram.wrData := dmaController.io.dramWrData
  dmaController.io.dramRdData := io.dram.rdData
  dmaController.io.dramGrant  := io.dram.grant

  // ==========================================================================
  // 23. L2 PLLU端口: 通过PlluL2Bridge公平仲裁N个PLLU的L2请求
  // ==========================================================================
  val l2Bridge = PlluL2Bridge(cfg.numPllus)
  for (i <- 0 until cfg.numPllus) {
    l2Bridge.io.plluReq(i)    := plluCluster.io.l2Req(i)
    l2Bridge.io.plluWr(i)     := plluCluster.io.l2Wr(i)
    l2Bridge.io.plluAddr(i)   := plluCluster.io.l2Addr(i)
    l2Bridge.io.plluWrData(i) := plluCluster.io.l2WrData(i)
    plluCluster.io.l2RdData(i) := l2Bridge.io.plluRdData(i)
    plluCluster.io.l2Done(i)   := l2Bridge.io.plluGrant(i)
  }
  l2Sram.io.plluReq    := l2Bridge.io.l2Req
  l2Sram.io.plluWr     := l2Bridge.io.l2Wr
  l2Sram.io.plluAddr   := l2Bridge.io.l2Addr
  l2Sram.io.plluWrData := l2Bridge.io.l2WrData
  l2Bridge.io.l2RdData := l2Sram.io.plluRdData
  l2Bridge.io.l2Grant  := l2Sram.io.plluGrant

  // ==========================================================================
  // 24. 外部IO连接
  // ==========================================================================
  // UART
  io.uartTx       := uartCtrl.io.uart_tx
  uartCtrl.io.uart_rx := io.uartRx

  // GPIO / LED
  io.led := gpioCtrl.io.gpio_out
  gpioCtrl.io.gpio_in  := io.gpioIn(1 downto 0)
  io.gpioOut := gpioCtrl.io.gpio_out.resize(8)

  // GpioCtrl温度ADC: 暂固定为0(无外部温度传感器)
  gpioCtrl.io.temp_adc := U(0, 16 bits)

  // SD 物理端口
  io.sd.clk    := sdController.io.sd_clk
  io.sd.cmdOut := sdController.io.sd_cmd_out
  io.sd.cmdOe  := sdController.io.sd_cmd_oe
  io.sd.datOut := sdController.io.sd_dat_out
  io.sd.datOe  := sdController.io.sd_dat_oe
  sdController.io.sd_cmd_in      := io.sd.cmdIn
  sdController.io.sd_dat_in      := io.sd.datIn
  sdController.io.sd_card_detect := io.sd.cardDet

  // SPI 物理端口
  io.spi.clk  := spiFlashCtrl.io.spi_clk
  io.spi.mosi := spiFlashCtrl.io.spi_mosi
  io.spi.csN  := spiFlashCtrl.io.spi_cs_n
  spiFlashCtrl.io.spi_miso := io.spi.miso

  // ==========================================================================
  // 辅助函数
  // ==========================================================================

  /** 连接两个不同addressWidth的AxiLite4端口, 主→从时裁剪地址 */
  def connectAxiWithAddrResize(mstSide: AxiLite4, slvSide: AxiLite4, targetAddrWidth: Int): Unit = {
    // AW通道
    slvSide.aw.valid        := mstSide.aw.valid
    mstSide.aw.ready        := slvSide.aw.ready
    slvSide.aw.payload.addr := mstSide.aw.payload.addr.resize(targetAddrWidth)
    slvSide.aw.payload.prot := mstSide.aw.payload.prot

    // W通道
    slvSide.w.valid        := mstSide.w.valid
    mstSide.w.ready        := slvSide.w.ready
    slvSide.w.payload.data := mstSide.w.payload.data
    slvSide.w.payload.strb := mstSide.w.payload.strb

    // B通道
    mstSide.b.valid        := slvSide.b.valid
    slvSide.b.ready        := mstSide.b.ready
    mstSide.b.payload.resp := slvSide.b.payload.resp

    // AR通道
    slvSide.ar.valid        := mstSide.ar.valid
    mstSide.ar.ready        := slvSide.ar.ready
    slvSide.ar.payload.addr := mstSide.ar.payload.addr.resize(targetAddrWidth)
    slvSide.ar.payload.prot := mstSide.ar.payload.prot

    // R通道
    mstSide.r.valid        := slvSide.r.valid
    slvSide.r.ready        := mstSide.r.ready
    mstSide.r.payload.data := slvSide.r.payload.data
    mstSide.r.payload.resp := slvSide.r.payload.resp
  }
}
