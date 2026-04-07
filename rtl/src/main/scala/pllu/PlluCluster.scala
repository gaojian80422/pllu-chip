package pllu

import spinal.core._
import spinal.core.formal._

/** PlluCluster — N个PlluUnit + MeshInterconnect + BarrierTree
  *
  * 对外暴露统一接口: 调试总线、DMA请求/L1端口、Barrier、启停控制、状态。
  * sim配置: 4个PLLU (2×2 mesh)
  */
case class PlluCluster(cfg: PlluConfig) extends Component {

  val io = new Bundle {
    // ========== 来自PlluDebugBridge的调试总线 ==========
    val debugAddr   = in  UInt(log2Up(cfg.numPllus * 256) bits)
    val debugWrData = in  Bits(32 bits)
    val debugWrEn   = in  Bool()
    val debugRdData = out Bits(32 bits)

    // ========== 每个PLLU的DMA请求（透传到外部DmaRequestArbiter） ==========
    val dmaReq      = out Vec(Bool(),          cfg.numPllus)
    val dmaReq2d    = out Vec(Bool(),          cfg.numPllus)
    val dmaSrcOfs   = out Vec(UInt(16 bits),   cfg.numPllus)
    val dmaDstAddr  = out Vec(UInt(16 bits),   cfg.numPllus)
    val dmaLen      = out Vec(UInt(10 bits),   cfg.numPllus)
    val dmaBaseSel  = out Vec(UInt(2 bits),    cfg.numPllus)
    val dmaDir      = out Vec(UInt(2 bits),    cfg.numPllus)
    val dmaDst2d    = out Vec(UInt(16 bits),   cfg.numPllus)
    val dmaImm2d    = out Vec(UInt(14 bits),   cfg.numPllus)
    val dmaDone     = in  Vec(Bool(),          cfg.numPllus)

    // ========== DMA L1端口（外部DmaController读写各PLLU的L1） ==========
    val dmaL1Req    = in  Vec(Bool(),                  cfg.numPllus)
    val dmaL1Wr     = in  Vec(Bool(),                  cfg.numPllus)
    val dmaL1Addr   = in  Vec(UInt(cfg.l1AddrWidth bits), cfg.numPllus)
    val dmaL1WrData = in  Vec(Bits(128 bits),          cfg.numPllus)
    val dmaL1RdData = out Vec(Bits(128 bits),          cfg.numPllus)
    val dmaL1Grant  = out Vec(Bool(),                  cfg.numPllus)

    // ========== DMA scatter 端口 B (仅 numDmaChannels >= 4) ==========
    val dmaScatterReq    = ifGen(cfg.numDmaChannels >= 4)(in  Vec(Bool(),                  cfg.numPllus))
    val dmaScatterWr     = ifGen(cfg.numDmaChannels >= 4)(in  Vec(Bool(),                  cfg.numPllus))
    val dmaScatterAddr   = ifGen(cfg.numDmaChannels >= 4)(in  Vec(UInt(cfg.l1AddrWidth bits), cfg.numPllus))
    val dmaScatterWrData = ifGen(cfg.numDmaChannels >= 4)(in  Vec(Bits(128 bits),          cfg.numPllus))
    val dmaScatterRdData = ifGen(cfg.numDmaChannels >= 4)(out Vec(Bits(128 bits),          cfg.numPllus))
    val dmaScatterGrant  = ifGen(cfg.numDmaChannels >= 4)(out Vec(Bool(),                  cfg.numPllus))

    // ========== Barrier控制（来自GlobalCtrl） ==========
    val barrierMask  = in  Bits(cfg.numPllus bits)
    val barrierReset = in  Bool()

    // ========== GlobalCtrl启停 ==========
    val plluStart = in  Bits(cfg.numPllus bits)
    val plluStop  = in  Bits(cfg.numPllus bits)

    // ========== L2直接访问 (各PLLU → L2 SRAM) ==========
    val l2Req       = out Vec(Bool(),          cfg.numPllus)
    val l2Wr        = out Vec(Bool(),          cfg.numPllus)
    val l2Addr      = out Vec(UInt(23 bits),   cfg.numPllus)
    val l2WrData    = out Vec(Bits(128 bits),  cfg.numPllus)
    val l2RdData    = in  Vec(Bits(128 bits),  cfg.numPllus)
    val l2Done      = in  Vec(Bool(),          cfg.numPllus)

    // ========== DMA_WAIT信号汇总 ==========
    val plluWaitDma = out Vec(Bool(), cfg.numPllus)

    // ========== 状态 ==========
    val plluBusy   = out Bits(cfg.numPllus bits)
    val plluHalted = out Bits(cfg.numPllus bits)
    val plluError  = out Vec(Bits(8 bits), cfg.numPllus)
  }

  // ==========================================================================
  // 子模块例化
  // ==========================================================================
  val pllus   = (0 until cfg.numPllus).map(i => PlluUnit(cfg, i))
  val mesh    = MeshInterconnect(cfg)
  val barrier = BarrierTree(cfg)

  // ==========================================================================
  // MeshInterconnect 连线
  // PlluUnit: txValid/txData/txReady/rxValid/rxData/rxReady 都是 Vec(*, 4)
  // Mesh: txValid/txData/txReady/rxValid/rxData/rxReady 都是 Vec(Vec(*, 4), numPllus)
  // ==========================================================================
  for (i <- 0 until cfg.numPllus) {
    for (d <- 0 until 4) {
      // PlluUnit TX → Mesh TX (PLLU发出的消息)
      mesh.io.txValid(i)(d) := pllus(i).io.txValid(d)
      mesh.io.txData(i)(d)  := pllus(i).io.txData(d)
      pllus(i).io.txReady(d) := mesh.io.txReady(i)(d)

      // Mesh RX → PlluUnit RX (PLLU接收的消息)
      pllus(i).io.rxValid(d) := mesh.io.rxValid(i)(d)
      pllus(i).io.rxData(d)  := mesh.io.rxData(i)(d)
      mesh.io.rxReady(i)(d)  := pllus(i).io.rxReady(d)
    }
  }

  // ==========================================================================
  // BarrierTree 连线
  // barrier.io.arrive 是 in Bits(N bits)，必须整体赋值
  // ==========================================================================
  val arriveVec = Bits(cfg.numPllus bits)
  for (i <- 0 until cfg.numPllus) {
    arriveVec(i) := pllus(i).io.barrierReq
  }
  barrier.io.arrive      := arriveVec
  barrier.io.barrierMask := io.barrierMask
  barrier.io.barrierReset := io.barrierReset

  // BarrierTree released → 所有PlluUnit的barrierDone
  for (i <- 0 until cfg.numPllus) {
    pllus(i).io.barrierDone := barrier.io.released
  }

  // ==========================================================================
  // Debug地址解码
  // debugAddr高位选PLLU，低8位为PLLU内部偏移
  // ==========================================================================
  val plluIdxWidth = log2Up(cfg.numPllus)
  val plluSel      = io.debugAddr(plluIdxWidth + 8 - 1 downto 8)
  val plluOffset   = io.debugAddr(7 downto 0)

  // 默认: 调试总线不活跃
  for (i <- 0 until cfg.numPllus) {
    pllus(i).io.debugAddr   := plluOffset.resized
    pllus(i).io.debugWrData := io.debugWrData
    pllus(i).io.debugWrEn   := False
  }

  // 写使能只给选中的PLLU
  for (i <- 0 until cfg.numPllus) {
    when(plluSel === i) {
      pllus(i).io.debugWrEn := io.debugWrEn
    }
  }

  // 读数据多路选择
  io.debugRdData := pllus(0).io.debugRdData  // 默认值
  for (i <- 0 until cfg.numPllus) {
    when(plluSel === i) {
      io.debugRdData := pllus(i).io.debugRdData
    }
  }

  // ==========================================================================
  // DMA请求透传 (Vec形式)
  // ==========================================================================
  for (i <- 0 until cfg.numPllus) {
    io.plluWaitDma(i) := pllus(i).io.dmaWaitDma
    io.dmaReq(i)      := pllus(i).io.dmaReq
    io.dmaReq2d(i)    := pllus(i).io.dmaReq2d
    io.dmaSrcOfs(i)   := pllus(i).io.dmaSrcOfs
    io.dmaDstAddr(i)  := pllus(i).io.dmaDstAddr
    io.dmaLen(i)      := pllus(i).io.dmaLen
    io.dmaBaseSel(i)  := pllus(i).io.dmaBaseSel
    io.dmaDir(i)      := pllus(i).io.dmaDir
    io.dmaDst2d(i)    := pllus(i).io.dmaDst2d
    io.dmaImm2d(i)    := pllus(i).io.dmaImm2d
    pllus(i).io.dmaDone := io.dmaDone(i)
  }

  // ==========================================================================
  // DMA L1端口透传 (Vec形式)
  // ==========================================================================
  for (i <- 0 until cfg.numPllus) {
    pllus(i).io.dmaL1Req    := io.dmaL1Req(i)
    pllus(i).io.dmaL1Wr     := io.dmaL1Wr(i)
    pllus(i).io.dmaL1Addr   := io.dmaL1Addr(i)
    pllus(i).io.dmaL1WrData := io.dmaL1WrData(i)
    io.dmaL1RdData(i)       := pllus(i).io.dmaL1RdData
    io.dmaL1Grant(i)        := pllus(i).io.dmaL1Grant
  }

  // ==========================================================================
  // DMA scatter 端口 B 透传 (仅 numDmaChannels >= 4)
  // ==========================================================================
  if (cfg.numDmaChannels >= 4) {
    for (i <- 0 until cfg.numPllus) {
      pllus(i).io.dmaScatterReq    := io.dmaScatterReq(i)
      pllus(i).io.dmaScatterWr     := io.dmaScatterWr(i)
      pllus(i).io.dmaScatterAddr   := io.dmaScatterAddr(i)
      pllus(i).io.dmaScatterWrData := io.dmaScatterWrData(i)
      io.dmaScatterRdData(i)       := pllus(i).io.dmaScatterRdData
      io.dmaScatterGrant(i)        := pllus(i).io.dmaScatterGrant
    }
  }

  // ==========================================================================
  // L2直接访问透传 (Vec形式)
  // ==========================================================================
  for (i <- 0 until cfg.numPllus) {
    io.l2Req(i)        := pllus(i).io.l2Req
    io.l2Wr(i)         := pllus(i).io.l2Wr
    io.l2Addr(i)       := pllus(i).io.l2Addr
    io.l2WrData(i)     := pllus(i).io.l2WrData
    pllus(i).io.l2RdData := io.l2RdData(i)
    pllus(i).io.l2Done   := io.l2Done(i)
  }

  // ==========================================================================
  // GlobalCtrl启停 (Bits逐位分发)
  // ==========================================================================
  for (i <- 0 until cfg.numPllus) {
    pllus(i).io.start := io.plluStart(i)
    pllus(i).io.stop  := io.plluStop(i)
  }

  // ==========================================================================
  // 状态汇总
  // ==========================================================================
  val busyBits   = Bits(cfg.numPllus bits)
  val haltedBits = Bits(cfg.numPllus bits)
  for (i <- 0 until cfg.numPllus) {
    busyBits(i)      := pllus(i).io.busy
    haltedBits(i)    := pllus(i).io.halted
    io.plluError(i)  := pllus(i).io.error
  }
  io.plluBusy   := busyBits
  io.plluHalted := haltedBits

  // ==========================================================================
  // 形式验证断言
  // ==========================================================================
  GenerationFlags.formal {
    assumeInitial(clockDomain.isResetActive)

    // 属性4: debugWrEn时恰好一个PLLU被选中写入
    when(io.debugWrEn) {
      val wrCount = pllus.map(_.io.debugWrEn.asUInt.resize(log2Up(cfg.numPllus) + 1))
        .reduce(_ +^ _)
      assert(wrCount === 1)
    }
  }
}
