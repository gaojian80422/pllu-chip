package pllu

import spinal.core._
import spinal.core.formal._

/** PlluUnit — 单PLLU顶层集成模块
  *
  * 将13个子模块连接成一个完整的可编程处理单元:
  *   Sequencer -> MacArray / VecAlu / LutUnit / ReduceUnit / PriorityQueue
  *   FeedbackMux (4:4反馈总线)
  *   L1Sram (64KB, 时隙调度, 双缓冲)
  *   MsgInterface (4端口消息)
  *
  * 外部接口:
  *   DMA请求 (透传到外部DmaController)
  *   DMA L1端口 (DmaController读写本PLLU的L1)
  *   消息端口 (4方向, 连MeshInterconnect)
  *   Barrier (连BarrierTree)
  *   调试桥 (PlluDebugBridge访问)
  *   GlobalCtrl启停
  */
case class PlluUnit(cfg: PlluConfig, plluId: Int) extends Component {
  val io = new Bundle {
    // ========== DMA请求 (透传给外部DmaController) ==========
    val dmaReq      = out Bool()
    val dmaReq2d    = out Bool()
    val dmaSrcOfs   = out UInt(20 bits)
    val dmaDstAddr  = out UInt(20 bits)
    val dmaLen      = out UInt(10 bits)
    val dmaBaseSel  = out UInt(2 bits)
    val dmaDir      = out UInt(2 bits)
    val dmaDst2d    = out UInt(16 bits)
    val dmaImm2d    = out UInt(14 bits)
    val dmaDone     = in  Bool()

    // ========== DMA L1端口 (DmaController读写本PLLU的L1) ==========
    val dmaL1Req    = in  Bool()
    val dmaL1Wr     = in  Bool()
    val dmaL1Addr   = in  UInt(cfg.l1AddrWidth bits)
    val dmaL1WrData = in  Bits(128 bits)
    val dmaL1RdData = out Bits(128 bits)
    val dmaL1Grant  = out Bool()

    // ========== 消息端口 (4方向, 连MeshInterconnect) ==========
    val txValid     = out Vec(Bool(), 4)
    val txData      = out Vec(Bits(144 bits), 4)
    val txReady     = in  Vec(Bool(), 4)
    val rxValid     = in  Vec(Bool(), 4)
    val rxData      = in  Vec(Bits(144 bits), 4)
    val rxReady     = out Vec(Bool(), 4)

    // ========== Barrier ==========
    val barrierReq  = out Bool()
    val barrierDone = in  Bool()

    // ========== 调试桥 ==========
    val debugAddr   = in  UInt(8 bits)
    val debugWrData = in  Bits(32 bits)
    val debugWrEn   = in  Bool()
    val debugRdData = out Bits(32 bits)

    // ========== L2直接访问 (Sequencer → L2 SRAM) ==========
    val l2Req       = out Bool()
    val l2Wr        = out Bool()
    val l2Addr      = out UInt(23 bits)
    val l2WrData    = out Bits(128 bits)
    val l2RdData    = in  Bits(128 bits)
    val l2Done      = in  Bool()

    // ========== DMA_WAIT信号 (Sequencer → 外部DmaController) ==========
    val dmaWaitDma  = out Bool()

    // ========== 状态 ==========
    val busy        = out Bool()
    val halted      = out Bool()
    val error       = out Bits(8 bits)

    // ========== GlobalCtrl启停 ==========
    val start       = in  Bool()
    val stop        = in  Bool()

    // ========== DMA scatter 端口 B (仅 numDmaChannels >= 4) ==========
    val dmaScatterReq    = ifGen(cfg.numDmaChannels >= 4)(in  Bool())
    val dmaScatterWr     = ifGen(cfg.numDmaChannels >= 4)(in  Bool())
    val dmaScatterAddr   = ifGen(cfg.numDmaChannels >= 4)(in  UInt(cfg.l1AddrWidth bits))
    val dmaScatterWrData = ifGen(cfg.numDmaChannels >= 4)(in  Bits(128 bits))
    val dmaScatterRdData = ifGen(cfg.numDmaChannels >= 4)(out Bits(128 bits))
    val dmaScatterGrant  = ifGen(cfg.numDmaChannels >= 4)(out Bool())
  }

  // ==========================================================================
  // 子模块例化
  // ==========================================================================
  val seq           = Sequencer(cfg)
  val macArray      = MacArrayWrapper(cfg)
  val vecAlu        = VecAlu(cfg)
  val lutUnit       = LutUnit(cfg)
  val reduceUnit    = ReduceUnit(cfg)
  val feedbackMux   = FeedbackMux(cfg)
  val priorityQueue = PriorityQueue(cfg)
  val l1Sram        = L1SramDualPort(cfg)  // 双端口 L1: 端口 A (计算) + 端口 B (scatter DMA)
  val msgInterface  = MsgInterface(cfg)

  // ==========================================================================
  // VEC FP32 状态机
  // ==========================================================================
  object VecFp32State extends SpinalEnum {
    val IDLE, READ, COMPUTE, WRITE_LO, WRITE_HI = newElement()
  }
  val vfState = RegInit(VecFp32State.IDLE)
  object VecFp16State extends SpinalEnum {
    val IDLE, READ, COMPUTE = newElement()
  }
  val vhState = RegInit(VecFp16State.IDLE)
  object ReduceState extends SpinalEnum {
    val IDLE, READ, READ_HI, COMPUTE, WRITE_BACK = newElement()
  }
  val reduceState = RegInit(ReduceState.IDLE)
  object LutState extends SpinalEnum {
    val IDLE, READ, EXEC, WRITE = newElement()
  }
  val lutState = RegInit(LutState.IDLE)
  object LutVecState extends SpinalEnum {
    val IDLE, READ_BLOCK, EXEC, WRITE_BLOCK = newElement()
  }
  val lutVecState = RegInit(LutVecState.IDLE)
  object LutLoadState extends SpinalEnum {
    val IDLE, READ_BLOCK, LOAD_BLOCK = newElement()
  }
  val lutLoadState = RegInit(LutLoadState.IDLE)
  object MacFp16State extends SpinalEnum {
    val IDLE, ACT_REQ, ACT_RESP, WEIGHT_REQ, WEIGHT_RESP = newElement()
  }
  val macFp16State = RegInit(MacFp16State.IDLE)

  // FP32 数据锁存
  val vecALo  = Reg(Bits(128 bits)) init(0)
  val vecAHi  = Reg(Bits(128 bits)) init(0)
  val vecBLo  = Reg(Bits(128 bits)) init(0)
  val vecBHi  = Reg(Bits(128 bits)) init(0)
  val vecResultLo = Reg(Bits(128 bits)) init(0)
  val vecResultHi = Reg(Bits(128 bits)) init(0)
  val vecFp16Result = Reg(Bits(128 bits)) init(0)
  val vecOpcodeReg = Reg(UInt(4 bits)) init(0)
  val vecLaneMaskReg = Reg(Bits(8 bits)) init(0)

  // FP32 地址和控制锁存
  val vfOutAddr   = Reg(UInt(16 bits)) init(0)
  val vfAAddr     = Reg(UInt(16 bits)) init(0)
  val vfBAddr     = Reg(UInt(16 bits)) init(0)
  val vfInputFp32  = Reg(Bool()) init(False)
  val vfOutputFp32 = Reg(Bool()) init(False)
  val macWeightAddrReg = Reg(UInt(16 bits)) init(0)
  val macInputAddrReg = Reg(UInt(16 bits)) init(0)
  val macWriteAddrReg = Reg(UInt(16 bits)) init(0)
  val macModeReg = Reg(UInt(2 bits)) init(0)
  val macWriteEnableReg = Reg(Bool()) init(False)
  val macResultReg = Reg(Bits(128 bits)) init(0)
  val macFp16KCountReg = Reg(UInt(14 bits)) init(0)
  val macFp16KIdxReg = Reg(UInt(14 bits)) init(0)
  val macFp16RowIdxReg = Reg(UInt(3 bits)) init(0)
  val macFp16ActBlockReg = Reg(Bits(128 bits)) init(0)
  val macFp16AccumRegs = Vec(Reg(Bits(32 bits)) init(0), 8)
  val vecFp16OutAddr = Reg(UInt(16 bits)) init(0)
  val vecFp16AAddr = Reg(UInt(16 bits)) init(0)
  val vecFp16BAddr = Reg(UInt(16 bits)) init(0)
  val reduceSrcAddrReg = Reg(UInt(16 bits)) init(0)
  val reduceOpReg = Reg(UInt(3 bits)) init(0)
  val reduceLengthReg = Reg(UInt(4 bits)) init(0)
  val reduceFp32AccumReg = Reg(Bool()) init(False)
  val reduceInputFp32Reg      = Reg(Bool()) init(False)
  val reduceOutputFp32ToL1Reg = Reg(Bool()) init(False)
  val reduceInputReg = Reg(Bits(128 bits)) init(0)
  val reduceInputHiReg        = Reg(Bits(128 bits)) init(0)
  val reduceResultFp32Reg     = Reg(Bits(32 bits)) init(0)
  val reduceWritebackDone     = Reg(Bool()) init(False)
  val lutInAddrReg = Reg(UInt(16 bits)) init(0)
  val lutOutAddrReg = Reg(UInt(16 bits)) init(0)
  val lutCountReg = Reg(UInt(8 bits)) init(0)
  val lutInputFp32Reg = Reg(Bool()) init(False)
  val lutOutputFp32Reg = Reg(Bool()) init(False)
  val lutInputWordReg = Reg(Bits(16 bits)) init(0)
  val lutResultWordReg = Reg(Bits(16 bits)) init(0)
  val lutResultFp32Reg = Reg(Bits(32 bits)) init(0)
  val lutVecInputBlockReg = Reg(Bits(128 bits)) init(0)
  val lutVecInputWordReg = Reg(Bits(16 bits)) init(0)
  val lutVecLaneIdxReg = Reg(UInt(4 bits)) init(0)
  val lutVecBlockElemsReg = Reg(UInt(4 bits)) init(0)
  val lutVecElemsDoneReg = Reg(UInt(8 bits)) init(0)
  val lutVecCurInAddrReg = Reg(UInt(16 bits)) init(0)
  val lutVecCurOutAddrReg = Reg(UInt(16 bits)) init(0)
  val lutVecOutWords = Vec(Reg(Bits(16 bits)) init(0), 8)
  val lutLoadBaseAddrReg = Reg(UInt(16 bits)) init(0)
  val lutLoadWordAddrReg = Reg(UInt(16 bits)) init(0)
  val lutLoadCountReg = Reg(UInt(9 bits)) init(0)
  val lutLoadEntriesLoadedReg = Reg(UInt(9 bits)) init(0)
  val lutLoadEntryBaseReg = Reg(UInt(8 bits)) init(0)
  val lutLoadLaneStartReg = Reg(UInt(3 bits)) init(0)
  val lutLoadLaneCountReg = Reg(UInt(4 bits)) init(0)
  val lutLoadLaneIdxReg = Reg(UInt(4 bits)) init(0)
  val lutLoadFirstBlockReg = Reg(Bool()) init(False)
  val lutLoadBlockReg = Reg(Bits(128 bits)) init(0)

  // 读取完成标志
  val vfGotALo = Reg(Bool()) init(False)
  val vfGotAHi = Reg(Bool()) init(False)
  val vfGotBLo = Reg(Bool()) init(False)
  val vfGotBHi = Reg(Bool()) init(False)
  val vhGotA = Reg(Bool()) init(False)
  val vhGotB = Reg(Bool()) init(False)

  // VecAlu FP32 start 脉冲
  val vfComputeStart = Reg(Bool()) init(False)
  val vhComputeStart = Reg(Bool()) init(False)
  val macWritePending = Reg(Bool()) init(False)
  val macWriteDone = Reg(Bool()) init(False)
  val macFp16ActReadGrantPrev = RegNext((macFp16State === MacFp16State.ACT_REQ) && l1Sram.io.macGrant) init(False)
  val macFp16WeightReadGrantPrev = RegNext((macFp16State === MacFp16State.WEIGHT_REQ) && l1Sram.io.macGrant) init(False)
  val vecFp16WritePending = Reg(Bool()) init(False)
  val vecFp16WriteDone = Reg(Bool()) init(False)
  val reduceStartPulse = Reg(Bool()) init(False)
  val reduceReadGrantPrev = RegNext((reduceState === ReduceState.READ) && l1Sram.io.macGrant) init(False)
  val reduceReadHiGrantPrev = RegNext((reduceState === ReduceState.READ_HI) && l1Sram.io.macGrant) init(False)
  val lutExecStart = Reg(Bool()) init(False)
  val lutWriteDone = Reg(Bool()) init(False)
  val lutReadGrantPrev = RegNext((lutState === LutState.READ) && l1Sram.io.macGrant) init(False)
  val lutVecExecStart = Reg(Bool()) init(False)
  val lutVecDone = Reg(Bool()) init(False)
  val lutVecReadGrantPrev = RegNext((lutVecState === LutVecState.READ_BLOCK) && l1Sram.io.macGrant) init(False)
  val lutLoadDone = Reg(Bool()) init(False)
  val lutLoadReadGrantPrev = RegNext((lutLoadState === LutLoadState.READ_BLOCK) && l1Sram.io.macGrant) init(False)

  // FP32 向量操作标志 (当前 VEC 指令使用 FP32 模式)
  val isFp32Vec = seq.io.vec.inputFp32 || seq.io.vec.outputFp32
  val macFp16Start = seq.io.mac.start && (seq.io.mac.mode === 2)
  val macQuantStart = seq.io.mac.start && (seq.io.mac.mode =/= 2)
  macWriteDone := False
  vecFp16WriteDone := False
  vhComputeStart := False
  reduceStartPulse := False
  lutExecStart := False
  lutWriteDone := False
  lutVecExecStart := False
  lutVecDone := False
  lutLoadDone := False

  // ==========================================================================
  // VEC FP32 / FP16 状态机逻辑
  // ==========================================================================
  vfComputeStart := False  // 默认

  switch(vfState) {
    is(VecFp32State.IDLE) {
      when(seq.io.vec.start && isFp32Vec) {
        vecOpcodeReg := seq.io.vec.opcode
        vecLaneMaskReg := seq.io.vec.laneMask
        vfOutAddr    := seq.io.vec.outAddr
        vfAAddr      := seq.io.vec.aAddr
        vfBAddr      := seq.io.vec.bAddr
        vfInputFp32  := seq.io.vec.inputFp32
        vfOutputFp32 := seq.io.vec.outputFp32
        vfGotALo := False; vfGotAHi := False
        vfGotBLo := False; vfGotBHi := False
        // RT-FULL-12 修复: (0,1) 也必须进入 READ 以从 L1 读取 FP16 操作数。
        // 原来此路径直接跳到 COMPUTE, VecAlu 使用 fbVecIn/macRdData 陈旧数据,
        // 导致 attention SCALE V*weight 得到全零。
        vfState := VecFp32State.READ
        when(!seq.io.vec.inputFp32) {
          // FP16 输入: 只需读 A_lo + B_lo (2 个 word), 跳过 Hi
          vfGotAHi := True
          vfGotBHi := True
        }
      }
      when(seq.io.vec.start && !isFp32Vec) {
        vecOpcodeReg := seq.io.vec.opcode
        vecLaneMaskReg := seq.io.vec.laneMask
        vecFp16OutAddr := seq.io.vec.outAddr
        vecFp16AAddr := seq.io.vec.aAddr
        vecFp16BAddr := seq.io.vec.bAddr
        vfInputFp32 := False
        vfOutputFp32 := False
        vhGotA := False
        vhGotB := False
        vhState := VecFp16State.READ
      }
    }
    is(VecFp32State.READ) {
      when(vfGotALo && vfGotAHi && vfGotBLo && vfGotBHi) {
        vfState := VecFp32State.COMPUTE
        vfComputeStart := True
      }
    }
    is(VecFp32State.COMPUTE) {
      when(vecAlu.io.done) {
        vecResultLo := vecAlu.io.result
        vecResultHi := vecAlu.io.result_hi
        when(vfOutputFp32) {
          vfState := VecFp32State.WRITE_LO
        } .elsewhen(vfInputFp32) {
          // RT-FULL-11 修复: (input_fp32=1, output_fp32=0) = FP32→FP16 downcast,
          // 结果是 8×FP16 (128 bits) 打包在 vecResultLo, 需要写 1 个 L1 word
          // (原来此路径直接回 IDLE 不写回, 导致 attention 输出全 0/stale)
          vfState := VecFp32State.WRITE_LO
        } .otherwise {
          vfState := VecFp32State.IDLE
        }
      }
    }
    is(VecFp32State.WRITE_LO) {
      // 等 slot 6 且 Sequencer 无 L1 操作 且 L1 授予写入权限
      // RT-FULL-13 修复: 必须检查 seqGrant，否则 DMA 抢占 slot 6 时
      // 写入不被 L1 接受但状态机照常推进，导致 FP32 结果丢失
      when(l1Sram.io.slotCounter === 6 && !seq.io.l1.writeWord && !seq.io.l1.writeVec && !seq.io.l1.readWord && !seq.io.l1.readVec && l1Sram.io.seqGrant) {
        // FP16 输出模式只写 1 个 word, 不需要 WRITE_HI
        when(vfOutputFp32) {
          vfState := VecFp32State.WRITE_HI
        } .otherwise {
          vfState := VecFp32State.IDLE
        }
      }
    }
    is(VecFp32State.WRITE_HI) {
      when(l1Sram.io.slotCounter === 6 && !seq.io.l1.writeWord && !seq.io.l1.writeVec && !seq.io.l1.readWord && !seq.io.l1.readVec && l1Sram.io.seqGrant) {
        vfState := VecFp32State.IDLE
      }
    }
  }

  // REDUCE / LUT dispatch: 不依赖 vfState，独立于 VEC 状态
  when(seq.io.reduce.start) {
    reduceSrcAddrReg        := seq.io.reduce.srcAddr
    reduceOpReg             := seq.io.reduce.op
    reduceLengthReg         := seq.io.reduce.length
    reduceFp32AccumReg      := seq.io.reduce.fp32Accum
    reduceInputFp32Reg      := seq.io.reduce.inputFp32
    reduceOutputFp32ToL1Reg := seq.io.reduce.outputFp32ToL1
    reduceWritebackDone     := False
    reduceState := ReduceState.READ
  }
  when(seq.io.lut.exec) {
    lutInAddrReg := seq.io.lut.inAddr
    lutOutAddrReg := seq.io.lut.outAddr
    lutCountReg := seq.io.lut.count
    lutInputFp32Reg := seq.io.lut.inputFp32
    lutOutputFp32Reg := seq.io.lut.outputFp32
    when((seq.io.lut.count === 1) || seq.io.lut.inputFp32 || seq.io.lut.outputFp32) {
      lutState := LutState.READ
    } otherwise {
      lutVecLaneIdxReg := 0
      lutVecBlockElemsReg := 0
      lutVecElemsDoneReg := 0
      lutVecCurInAddrReg := seq.io.lut.inAddr
      lutVecCurOutAddrReg := seq.io.lut.outAddr
      for (i <- 0 until 8) {
        lutVecOutWords(i) := B(0, 16 bits)
      }
      lutVecState := LutVecState.READ_BLOCK
    }
  }

  switch(vhState) {
    is(VecFp16State.IDLE) {
    }
    is(VecFp16State.READ) {
      when(vhGotA && vhGotB) {
        vhState := VecFp16State.COMPUTE
        vhComputeStart := True
      }
    }
    is(VecFp16State.COMPUTE) {
      when(vecAlu.io.done) {
        vecFp16Result := vecAlu.io.result
        vecFp16WritePending := True
        vhState := VecFp16State.IDLE
      }
    }
  }

  switch(reduceState) {
    is(ReduceState.IDLE) {
    }
    is(ReduceState.READ) {
      when(reduceReadGrantPrev) {
        reduceInputReg := l1Sram.io.macRdData
        when(reduceInputFp32Reg) {
          reduceState := ReduceState.READ_HI
        } otherwise {
          reduceStartPulse := True
          reduceState := ReduceState.COMPUTE
        }
      }
    }
    is(ReduceState.READ_HI) {
      when(reduceReadHiGrantPrev) {
        reduceInputHiReg := l1Sram.io.macRdData
        reduceStartPulse := True
        reduceState := ReduceState.COMPUTE
      }
    }
    is(ReduceState.COMPUTE) {
      when(reduceUnit.io.done) {
        reduceResultFp32Reg := reduceUnit.io.result_fp32
        when(reduceOutputFp32ToL1Reg) {
          reduceState := ReduceState.WRITE_BACK
        } otherwise {
          reduceState := ReduceState.IDLE
        }
      }
    }
    is(ReduceState.WRITE_BACK) {
      // state 跳转与 writebackDone 置位在 seqWrVec 路径之后处理，
      // 因为 reduceWrGrantPrev 依赖下面定义的 reduceWrActive。
    }
  }

  switch(lutState) {
    is(LutState.IDLE) {
    }
    is(LutState.READ) {
      when(lutReadGrantPrev) {
        lutInputWordReg := l1Sram.io.macRdData(15 downto 0)
        lutExecStart := True
        lutState := LutState.EXEC
      }
    }
    is(LutState.EXEC) {
      when(lutUnit.io.exec_done) {
        lutResultWordReg := lutUnit.io.exec_out
        lutResultFp32Reg := lutUnit.io.exec_out_fp32
        lutState := LutState.WRITE
      }
    }
    is(LutState.WRITE) {
    }
  }

  def lutVecSelectWord(block: Bits, idx: UInt): Bits = {
    val lane = idx.resize(3)
    Mux(
      lane === U(0, 3 bits), block(15 downto 0),
      Mux(
        lane === U(1, 3 bits), block(31 downto 16),
        Mux(
          lane === U(2, 3 bits), block(47 downto 32),
          Mux(
            lane === U(3, 3 bits), block(63 downto 48),
            Mux(
              lane === U(4, 3 bits), block(79 downto 64),
              Mux(
                lane === U(5, 3 bits), block(95 downto 80),
                Mux(
                  lane === U(6, 3 bits), block(111 downto 96),
                  block(127 downto 112)
                )
              )
            )
          )
        )
      )
    )
  }
  switch(lutVecState) {
    is(LutVecState.IDLE) {
    }
    is(LutVecState.READ_BLOCK) {
      when(lutVecReadGrantPrev) {
        lutVecInputBlockReg := l1Sram.io.macRdData
        lutVecLaneIdxReg := 0
        lutVecBlockElemsReg := Mux((lutCountReg - lutVecElemsDoneReg) >= 8, U(8, 4 bits), (lutCountReg - lutVecElemsDoneReg).resize(4))
        for (i <- 0 until 8) {
          lutVecOutWords(i) := B(0, 16 bits)
        }
        lutVecInputWordReg := lutVecSelectWord(l1Sram.io.macRdData, U(0, 4 bits))
        lutVecExecStart := True
        lutVecState := LutVecState.EXEC
      }
    }
    is(LutVecState.EXEC) {
      when(lutUnit.io.exec_done) {
        switch(lutVecLaneIdxReg.resized) {
          is(U(0, 4 bits)) { lutVecOutWords(0) := lutUnit.io.exec_out }
          is(U(1, 4 bits)) { lutVecOutWords(1) := lutUnit.io.exec_out }
          is(U(2, 4 bits)) { lutVecOutWords(2) := lutUnit.io.exec_out }
          is(U(3, 4 bits)) { lutVecOutWords(3) := lutUnit.io.exec_out }
          is(U(4, 4 bits)) { lutVecOutWords(4) := lutUnit.io.exec_out }
          is(U(5, 4 bits)) { lutVecOutWords(5) := lutUnit.io.exec_out }
          is(U(6, 4 bits)) { lutVecOutWords(6) := lutUnit.io.exec_out }
          is(U(7, 4 bits)) { lutVecOutWords(7) := lutUnit.io.exec_out }
        }
        when((lutVecLaneIdxReg + 1) < lutVecBlockElemsReg) {
          val nextLane = (lutVecLaneIdxReg + 1).resized
          lutVecLaneIdxReg := nextLane
          lutVecInputWordReg := lutVecSelectWord(lutVecInputBlockReg, nextLane)
          lutVecExecStart := True
        } otherwise {
          lutVecState := LutVecState.WRITE_BLOCK
        }
      }
    }
    is(LutVecState.WRITE_BLOCK) {
    }
  }

  switch(lutLoadState) {
    is(LutLoadState.IDLE) {
      when(seq.io.config.setLut) {
        lutLoadBaseAddrReg := seq.io.config.lutAddr
        lutLoadWordAddrReg := seq.io.config.lutAddr
        lutLoadCountReg := seq.io.config.lutCount.resized
        lutLoadEntriesLoadedReg := 0
        lutLoadEntryBaseReg := 0
        lutLoadLaneStartReg := 0
        lutLoadLaneCountReg := 0
        lutLoadLaneIdxReg := 0
        lutLoadFirstBlockReg := True
        lutLoadState := LutLoadState.READ_BLOCK
      }
    }
    is(LutLoadState.READ_BLOCK) {
      when(lutLoadReadGrantPrev) {
        lutLoadBlockReg := l1Sram.io.macRdData
        lutLoadLaneIdxReg := 0
        when(lutLoadFirstBlockReg) {
          lutLoadEntryBaseReg := 0
          lutLoadLaneStartReg := 6
          lutLoadLaneCountReg := Mux(lutLoadCountReg >= 2, U(2, 4 bits), lutLoadCountReg.resize(4))
        } otherwise {
          val remaining = (lutLoadCountReg - lutLoadEntriesLoadedReg).resize(9)
          lutLoadEntryBaseReg := lutLoadEntriesLoadedReg(7 downto 0)
          lutLoadLaneStartReg := 0
          lutLoadLaneCountReg := Mux(remaining >= 8, U(8, 4 bits), remaining.resize(4))
        }
        lutLoadState := LutLoadState.LOAD_BLOCK
      }
    }
    is(LutLoadState.LOAD_BLOCK) {
      when(lutLoadLaneIdxReg === (lutLoadLaneCountReg - 1)) {
        val newLoaded = (lutLoadEntriesLoadedReg + lutLoadLaneCountReg.resize(9)).resize(9)
        lutLoadEntriesLoadedReg := newLoaded
        lutLoadFirstBlockReg := False
        when(newLoaded === lutLoadCountReg) {
          lutLoadState := LutLoadState.IDLE
          lutLoadDone := True
        } otherwise {
          lutLoadWordAddrReg := (lutLoadWordAddrReg + 16).resized
          lutLoadState := LutLoadState.READ_BLOCK
        }
      } otherwise {
        lutLoadLaneIdxReg := lutLoadLaneIdxReg + 1
      }
    }
  }

  def macFp16AccumulateRow(weightBlock: Bits, actBlock: Bits, accumIn: Bits): Bits = {
    var acc = accumIn
    for (lane <- 0 until 8) {
      val w = weightBlock((lane * 16 + 15) downto (lane * 16))
      val a = actBlock((lane * 16 + 15) downto (lane * 16))
      val prod = Fp16Ops.fp32_mul(Fp16Ops.fp16_to_fp32(w), Fp16Ops.fp16_to_fp32(a))
      acc = Fp16Ops.fp32_add(acc, prod)
    }
    acc
  }

  val macFp16RowAccumCur = Mux(
    macFp16RowIdxReg === U(0, 3 bits), macFp16AccumRegs(0),
    Mux(
      macFp16RowIdxReg === U(1, 3 bits), macFp16AccumRegs(1),
      Mux(
        macFp16RowIdxReg === U(2, 3 bits), macFp16AccumRegs(2),
        Mux(
          macFp16RowIdxReg === U(3, 3 bits), macFp16AccumRegs(3),
          Mux(
            macFp16RowIdxReg === U(4, 3 bits), macFp16AccumRegs(4),
            Mux(
              macFp16RowIdxReg === U(5, 3 bits), macFp16AccumRegs(5),
              Mux(
                macFp16RowIdxReg === U(6, 3 bits), macFp16AccumRegs(6),
                macFp16AccumRegs(7)
              )
            )
          )
        )
      )
    )
  )
  val macFp16RowAccumNext = macFp16AccumulateRow(l1Sram.io.macRdData, macFp16ActBlockReg, macFp16RowAccumCur)
  val macFp16ResultWords = Vec(Bits(16 bits), 8)
  for (i <- 0 until 8) {
    macFp16ResultWords(i) := Fp16Ops.fp32_to_fp16(macFp16AccumRegs(i))
  }

  switch(macFp16State) {
    is(MacFp16State.IDLE) {
      when(macFp16Start) {
        macWeightAddrReg := seq.io.mac.weightAddr
        macInputAddrReg := seq.io.mac.inputAddr
        macWriteAddrReg := seq.io.mac.inputAddr
        macModeReg := seq.io.mac.mode
        macWriteEnableReg := True
        macFp16KCountReg := seq.io.mac.kCount
        macFp16KIdxReg := 0
        macFp16RowIdxReg := 0
        when(!seq.io.mac.accum) {
          for (i <- 0 until 8) {
            macFp16AccumRegs(i) := B(0, 32 bits)
          }
        }
        macFp16State := MacFp16State.ACT_REQ
      }
    }
    is(MacFp16State.ACT_REQ) {
      when(l1Sram.io.macGrant) {
        macFp16State := MacFp16State.ACT_RESP
      }
    }
    is(MacFp16State.ACT_RESP) {
      when(macFp16ActReadGrantPrev) {
        macFp16ActBlockReg := l1Sram.io.macRdData
        macFp16RowIdxReg := 0
        macFp16State := MacFp16State.WEIGHT_REQ
      }
    }
    is(MacFp16State.WEIGHT_REQ) {
      when(l1Sram.io.macGrant) {
        macFp16State := MacFp16State.WEIGHT_RESP
      }
    }
    is(MacFp16State.WEIGHT_RESP) {
      when(macFp16WeightReadGrantPrev) {
        switch(macFp16RowIdxReg) {
          is(U(0, 3 bits)) { macFp16AccumRegs(0) := macFp16RowAccumNext }
          is(U(1, 3 bits)) { macFp16AccumRegs(1) := macFp16RowAccumNext }
          is(U(2, 3 bits)) { macFp16AccumRegs(2) := macFp16RowAccumNext }
          is(U(3, 3 bits)) { macFp16AccumRegs(3) := macFp16RowAccumNext }
          is(U(4, 3 bits)) { macFp16AccumRegs(4) := macFp16RowAccumNext }
          is(U(5, 3 bits)) { macFp16AccumRegs(5) := macFp16RowAccumNext }
          is(U(6, 3 bits)) { macFp16AccumRegs(6) := macFp16RowAccumNext }
          is(U(7, 3 bits)) { macFp16AccumRegs(7) := macFp16RowAccumNext }
        }
        when(macFp16RowIdxReg === U(7, 3 bits)) {
          when((macFp16KIdxReg + 1) < macFp16KCountReg) {
            macFp16KIdxReg := macFp16KIdxReg + 1
            macFp16State := MacFp16State.ACT_REQ
          } otherwise {
            macResultReg := Fp16Ops.fp32_to_fp16(macFp16RowAccumNext) ##
                            macFp16ResultWords(6) ## macFp16ResultWords(5) ##
                            macFp16ResultWords(4) ## macFp16ResultWords(3) ##
                            macFp16ResultWords(2) ## macFp16ResultWords(1) ##
                            macFp16ResultWords(0)
            macWritePending := True
            macFp16State := MacFp16State.IDLE
          }
        } otherwise {
          macFp16RowIdxReg := macFp16RowIdxReg + 1
          macFp16State := MacFp16State.WEIGHT_REQ
        }
      }
    }
  }

  // ==========================================================================
  // FeedbackMux输出端寄存器 (打断组合环路)
  // VecAlu/ReduceUnit是纯组合逻辑, 直连FeedbackMux会形成组合环
  // ==========================================================================
  val fbMacIn    = RegNext(feedbackMux.io.mac_in)    init(B(0, 128 bits))
  val fbVecIn    = RegNext(feedbackMux.io.vec_in)    init(B(0, 128 bits))
  val fbLutIn    = RegNext(feedbackMux.io.lut_in)    init(B(0, 128 bits))
  val fbReduceIn = RegNext(feedbackMux.io.reduce_in) init(B(0, 128 bits))

  // ==========================================================================
  // 调试寄存器
  // ==========================================================================
  // IRAM写地址寄存器 (调试桥写0x80设置, 写0x84触发IRAM写入并自动递增)
  val iramAddrReg = Reg(UInt(cfg.iramAddrWidth bits)) init(0)
  // L1 调试地址寄存器 (物理字节地址, 写0x8C后按32-bit自动递增)
  val l1AddrReg   = Reg(UInt(cfg.l1AddrWidth bits)) init(0)
  // 性能计数器
  val ctrCycles   = Reg(UInt(32 bits)) init(0)
  val ctrMac      = Reg(UInt(32 bits)) init(0)
  val ctrStallDma = Reg(UInt(32 bits)) init(0)
  val ctrStallMsg = Reg(UInt(32 bits)) init(0)
  val ctrStallBar = Reg(UInt(32 bits)) init(0)
  val ctrAlive    = Reg(UInt(32 bits)) init(0)
  // 错误状态
  val errorReg    = Reg(Bits(8 bits)) init(0)
  // 调试控制
  val debugHalt   = Reg(Bool()) init(False)
  val debugStep   = Reg(Bool()) init(False)
  val debugRun    = Reg(Bool()) init(False)

  // ==========================================================================
  // Sequencer 控制
  // ==========================================================================
  // start来自GlobalCtrl或调试桥run命令
  seq.io.start := io.start || debugRun
  // stop来自GlobalCtrl, 直接连接Sequencer的stop端口
  seq.io.stop := io.stop
  seq.io.debugRegWr   := False
  seq.io.debugRegAddr := 0
  seq.io.debugRegData := 0

  // IRAM加载 (来自调试桥)
  seq.io.iramWr     := False
  seq.io.iramWrAddr := iramAddrReg
  seq.io.iramWrData := B(0, 32 bits)

  // ==========================================================================
  // Sequencer → MacArray 连线
  // ==========================================================================
  macArray.io.start       := macQuantStart
  macArray.io.mode        := seq.io.mac.mode
  macArray.io.accum       := seq.io.mac.accum
  macArray.io.output_mode := seq.io.mac.outputMode
  macArray.io.scale_load  := seq.io.mac.scaleLoad
  macArray.io.kCount      := seq.io.mac.kCount
  // MAC 权重预加载: COMPUTE期间通过L1 slot 1-2数据直接灌入shadow组
  // 预加载行计数器: 每个8周期时隙周期递增, 0-7覆盖全部8行权重
  val preloadRowCnt = Reg(UInt(3 bits)) init(0)
  val macInCompute = macArray.io.busy && !macArray.io.done  // MAC正在计算

  // slotPrev/macGrantPrev 提前定义 (后面 MAC 权重锁存和 VEC FP32 都需要)
  val slotPrev = RegNext(l1Sram.io.slotCounter) init(0)
  val macGrantPrev = RegNext(l1Sram.io.macGrant) init(False)
  val vfReadGrantPrev = RegNext((vfState === VecFp32State.READ) && l1Sram.io.macGrant) init(False)
  val vhReadGrantPrev = RegNext((vhState === VecFp16State.READ) && l1Sram.io.macGrant) init(False)

  // 当slot 1数据就绪(slotPrev==1, macGrantPrev有效)且MAC在COMPUTE时, 预加载shadow组
  val preloadValid = macGrantPrev && macInCompute && (slotPrev === 1 || slotPrev === 2)
  macArray.io.weightWr    := preloadValid
  macArray.io.weightWrToShadow := preloadValid
  macArray.io.weightWrRow := preloadRowCnt

  // 预加载行计数: 每次有效预加载写入递增, slot 2数据写完后+=1(一次完整128+128=256-bit=1行)
  when(preloadValid && slotPrev === 2) {
    preloadRowCnt := preloadRowCnt + 1  // 3-bit自动wrap
  }
  // MAC启动新块时重置行计数器
  when(macQuantStart) {
    preloadRowCnt := 0
    macWeightAddrReg := seq.io.mac.weightAddr
    macInputAddrReg := seq.io.mac.inputAddr
    macWriteAddrReg := seq.io.mac.inputAddr
    macModeReg := seq.io.mac.mode
    macWriteEnableReg := (seq.io.mac.mode === 2) || seq.io.mac.outputMode
  }

  // MAC done/busy → Sequencer
  when(macArray.io.done && macWriteEnableReg) {
    macResultReg := macArray.io.result_fp16
    macWritePending := True
  }
  seq.io.mac.done := macWriteDone || (macArray.io.done && !macWriteEnableReg)
  seq.io.mac.busy := macArray.io.busy || (macFp16State =/= MacFp16State.IDLE) || macWritePending

  // MAC权重/激活数据来自L1 SRAM macRd端口
  // L1的128-bit macRd端口在不同时隙分时传输:
  //   slot 0/4: 读激活 (inputAddr)
  //   slot 1:   读权重低128-bit (weightAddr)
  //   slot 2:   读权重高128-bit (weightAddr + 16)
  // macRdData有1拍延迟, 所以锁存时机是slot比发地址晚1拍

  // 权重拼接: 锁存slot 1/2读出的数据
  val weightLow  = Reg(Bits(128 bits)) init(0)
  val weightHigh = Reg(Bits(128 bits)) init(0)

  // slotCounter的值是当前正在执行的slot, macRdData在下一拍有效
  // 所以当slotCounter==2时, 上一拍slot 1发出的地址对应的数据刚好可用
  // 当slotCounter==3时, 上一拍slot 2发出的地址对应的数据刚好可用
  // readSync: slot N发地址 + macGrant有效, slot N+1数据可用于macRdData
  // 用 slotPrev/macGrantPrev (已在前面定义) 追踪数据有效性
  when(macGrantPrev && slotPrev === 1) {
    weightLow := l1Sram.io.macRdData
  }
  when(macGrantPrev && slotPrev === 2) {
    weightHigh := l1Sram.io.macRdData
  }

  macArray.io.activations := l1Sram.io.macRdData
  macArray.io.weights     := weightHigh ## weightLow

  // MAC scale数据来自L1 (通过Sequencer的scaleAddr)
  macArray.io.scale_data := l1Sram.io.macRdData

  // MAC地址 → L1 macRd端口
  // 根据时隙选择地址: slot 0/4读激活, slot 1读权重低半, slot 2读权重高半
  val macFp16ActSlot = l1Sram.io.slotCounter === 2
  val macFp16WeightSlot = (l1Sram.io.slotCounter === 1) ||
                          (l1Sram.io.slotCounter === 2) ||
                          (l1Sram.io.slotCounter === 4)
  val macFp16ReadReq = ((macFp16State === MacFp16State.ACT_REQ) && macFp16ActSlot) ||
                       ((macFp16State === MacFp16State.WEIGHT_REQ) && macFp16WeightSlot)
  l1Sram.io.macRdReq  := macQuantStart || macArray.io.busy || macFp16ReadReq ||
                         (vfState === VecFp32State.READ) || (vhState === VecFp16State.READ) ||
                         (reduceState === ReduceState.READ) || (reduceState === ReduceState.READ_HI) ||
                         (lutState === LutState.READ) ||
                         (lutLoadState === LutLoadState.READ_BLOCK) ||
                         (lutVecState === LutVecState.READ_BLOCK)
  val macAddrMux = UInt(cfg.l1AddrWidth bits)
  val macFp16ActAddr = (macInputAddrReg + (macFp16KIdxReg.resize(16) |<< 4)).resized
  val macFp16WeightAddr = (macWeightAddrReg + (macFp16KIdxReg.resize(16) |<< 7) + (macFp16RowIdxReg.resize(16) |<< 4)).resized
  when(macFp16State === MacFp16State.ACT_REQ) {
    macAddrMux := macFp16ActAddr.resize(cfg.l1AddrWidth)
  } .elsewhen(macFp16State === MacFp16State.WEIGHT_REQ) {
    macAddrMux := macFp16WeightAddr.resize(cfg.l1AddrWidth)
  } .elsewhen(l1Sram.io.slotCounter === 1) {
    macAddrMux := macWeightAddrReg.resize(cfg.l1AddrWidth)
  } .elsewhen(l1Sram.io.slotCounter === 2) {
    macAddrMux := (macWeightAddrReg + 16).resize(cfg.l1AddrWidth)  // 高128-bit = weightAddr + 16 bytes
  } .otherwise {
    macAddrMux := macInputAddrReg.resize(cfg.l1AddrWidth)  // slot 0/4: 激活地址
  }
  l1Sram.io.macRdAddr := macAddrMux

  // VEC FP32 模式覆写 macRdAddr (MAC空闲时借用 macRd slot 读取 FP32 数据)
  // RT-FULL-12: (0,1) FP16 输入时 slot 0=A_Lo, slot 1=B_Lo (2 读取即完成)
  when(vfState === VecFp32State.READ) {
    when(l1Sram.io.slotCounter === 0) {
      l1Sram.io.macRdAddr := vfAAddr.resize(cfg.l1AddrWidth)
    } .elsewhen(l1Sram.io.slotCounter === 1) {
      when(vfInputFp32) {
        l1Sram.io.macRdAddr := (vfAAddr + 16).resize(cfg.l1AddrWidth)
      } .otherwise {
        // (0,1): slot 1 读 B 操作数 (FP16, 1 word)
        l1Sram.io.macRdAddr := vfBAddr.resize(cfg.l1AddrWidth)
      }
    } .elsewhen(l1Sram.io.slotCounter === 2) {
      l1Sram.io.macRdAddr := vfBAddr.resize(cfg.l1AddrWidth)
    } .elsewhen(l1Sram.io.slotCounter === 4) {
      l1Sram.io.macRdAddr := (vfBAddr + 16).resize(cfg.l1AddrWidth)
    }
  }
  when(vhState === VecFp16State.READ) {
    when(l1Sram.io.slotCounter === 0) {
      l1Sram.io.macRdAddr := vecFp16AAddr.resize(cfg.l1AddrWidth)
    } .elsewhen(l1Sram.io.slotCounter === 1) {
      l1Sram.io.macRdAddr := vecFp16BAddr.resize(cfg.l1AddrWidth)
    }
  }
  when(reduceState === ReduceState.READ) {
    l1Sram.io.macRdAddr := reduceSrcAddrReg.resize(cfg.l1AddrWidth)
  }
  when(reduceState === ReduceState.READ_HI) {
    l1Sram.io.macRdAddr := (reduceSrcAddrReg + 16).resize(cfg.l1AddrWidth)
  }
  when(lutState === LutState.READ) {
    l1Sram.io.macRdAddr := lutInAddrReg.resize(cfg.l1AddrWidth)
  }
  when(lutLoadState === LutLoadState.READ_BLOCK) {
    l1Sram.io.macRdAddr := lutLoadWordAddrReg.resize(cfg.l1AddrWidth)
  }
  when(lutVecState === LutVecState.READ_BLOCK) {
    l1Sram.io.macRdAddr := lutVecCurInAddrReg.resize(cfg.l1AddrWidth)
  }

  // VEC FP32 数据锁存 (macRdData 在地址驱动后 1 拍可用)
  // RT-FULL-12: (0,1) FP16 输入时 slot 1 锁存 B_Lo (而非 A_Hi)
  when(vfReadGrantPrev) {
    when(slotPrev === 0 && !vfGotALo) { vecALo := l1Sram.io.macRdData; vfGotALo := True }
    when(slotPrev === 1) {
      when(!vfInputFp32 && !vfGotBLo) {
        // (0,1): slot 1 data = B 操作数 (FP16)
        vecBLo := l1Sram.io.macRdData; vfGotBLo := True
      } .elsewhen(!vfGotAHi) {
        // (1,x): slot 1 data = A_Hi (FP32 高半)
        vecAHi := l1Sram.io.macRdData; vfGotAHi := True
      }
    }
    when(slotPrev === 2 && !vfGotBLo) { vecBLo := l1Sram.io.macRdData; vfGotBLo := True }
    when(slotPrev === 4 && !vfGotBHi) { vecBHi := l1Sram.io.macRdData; vfGotBHi := True }
  }
  when(vhReadGrantPrev) {
    when(slotPrev === 0 && !vhGotA) { vecALo := l1Sram.io.macRdData; vhGotA := True }
    when(slotPrev === 1 && !vhGotB) { vecBLo := l1Sram.io.macRdData; vhGotB := True }
  }

  // ==========================================================================
  // Sequencer → VecAlu 连线 (支持 FP32)
  // ==========================================================================
  // FP32 模式: start 由状态机控制; FP16 模式: 直连 Sequencer
  vecAlu.io.start     := vfComputeStart || vhComputeStart
  vecAlu.io.opcode    := vecOpcodeReg
  vecAlu.io.lane_mask := vecLaneMaskReg
  vecAlu.io.input_fp32  := vfInputFp32
  vecAlu.io.output_fp32 := vfOutputFp32
  when(vhState === VecFp16State.COMPUTE || vhComputeStart) {
    vecAlu.io.input_fp32 := False
    vecAlu.io.output_fp32 := False
  }

  // FP32 输入模式: a/b 数据从 L1 锁存; FP16 模式: 原有路径
  // RT-FULL-12 修复: (0,1) 路径现在也经过 READ 状态，数据已在 vecALo/vecBLo 中
  when(vfState === VecFp32State.COMPUTE) {
    when(vfInputFp32) {
      // (1,1) / (1,0): FP32 输入, A/B 各 2 个 L1 word
      vecAlu.io.a_data    := vecALo
      vecAlu.io.a_data_hi := vecAHi
      vecAlu.io.b_data    := vecBLo
      vecAlu.io.b_data_hi := vecBHi
    } .otherwise {
      // (0,1): FP16 输入, A/B 各 1 个 L1 word, Hi 补零
      vecAlu.io.a_data    := vecALo
      vecAlu.io.a_data_hi := B(0, 128 bits)
      vecAlu.io.b_data    := vecBLo
      vecAlu.io.b_data_hi := B(0, 128 bits)
    }
  } .elsewhen(vhState === VecFp16State.COMPUTE) {
    vecAlu.io.a_data    := vecALo
    vecAlu.io.a_data_hi := B(0, 128 bits)
    vecAlu.io.b_data    := vecBLo
    vecAlu.io.b_data_hi := B(0, 128 bits)
  } .otherwise {
    vecAlu.io.a_data    := fbVecIn
    vecAlu.io.a_data_hi := B(0, 128 bits)
    vecAlu.io.b_data    := l1Sram.io.macRdData
    vecAlu.io.b_data_hi := B(0, 128 bits)
  }

  // VEC done/busy → Sequencer
  // FP32 模式: done 信号在状态机回到 IDLE 时发出
  // FP16 模式: 直接用 VecAlu 的 done
  val vfPrevState = RegNext(vfState) init(VecFp32State.IDLE)
  val vfJustCompleted = (vfPrevState =/= VecFp32State.IDLE) && (vfState === VecFp32State.IDLE)

  when(vecAlu.io.done && !isFp32Vec) {
    vecFp16Result := vecAlu.io.result
    vecFp16WritePending := True
  }

  seq.io.vec.done := vfJustCompleted || vecFp16WriteDone
  seq.io.vec.busy := vecAlu.io.busy || (vfState =/= VecFp32State.IDLE) ||
                     (vhState =/= VecFp16State.IDLE) || vecFp16WritePending

  // ==========================================================================
  // VEC FP32 L1 写回
  // ==========================================================================
  // 利用 seqWrVec 通道写入 VEC FP32 结果
  // 在 WRITE_LO/WRITE_HI 状态、slot 6 时且 Sequencer 无 L1 操作时驱动
  val vecFp32WrActive = (vfState === VecFp32State.WRITE_LO || vfState === VecFp32State.WRITE_HI) &&
                        (l1Sram.io.slotCounter === 6) &&
                        !seq.io.l1.writeWord && !seq.io.l1.writeVec && !seq.io.l1.readWord && !seq.io.l1.readVec
  val macWrActive = macWritePending &&
                    (l1Sram.io.slotCounter === 6) &&
                    !seq.io.l1.writeWord && !seq.io.l1.writeVec && !seq.io.l1.readWord && !seq.io.l1.readVec &&
                    !vecFp32WrActive
  val vecFp16WrActive = vecFp16WritePending &&
                        (l1Sram.io.slotCounter === 6) &&
                        !seq.io.l1.writeWord && !seq.io.l1.writeVec && !seq.io.l1.readWord && !seq.io.l1.readVec &&
                        !vecFp32WrActive && !macWrActive
  val lutVecWrActive = (lutVecState === LutVecState.WRITE_BLOCK) &&
                       (l1Sram.io.slotCounter === 6) &&
                       !seq.io.l1.writeWord && !seq.io.l1.writeVec && !seq.io.l1.readWord && !seq.io.l1.readVec &&
                       !vecFp32WrActive && !macWrActive && !vecFp16WrActive
  val lutWrWordActive = (lutState === LutState.WRITE) && !lutOutputFp32Reg &&
                        (l1Sram.io.slotCounter === 6) &&
                        !seq.io.l1.writeWord && !seq.io.l1.writeVec && !seq.io.l1.readWord && !seq.io.l1.readVec &&
                        !vecFp32WrActive && !macWrActive && !vecFp16WrActive && !lutVecWrActive
  val lutWrVecActive = (lutState === LutState.WRITE) && lutOutputFp32Reg &&
                       (l1Sram.io.slotCounter === 6) &&
                       !seq.io.l1.writeWord && !seq.io.l1.writeVec && !seq.io.l1.readWord && !seq.io.l1.readVec &&
                       !vecFp32WrActive && !macWrActive && !vecFp16WrActive && !lutVecWrActive
  val reduceWrActive = (reduceState === ReduceState.WRITE_BACK) &&
                       (l1Sram.io.slotCounter === 6) &&
                       !seq.io.l1.writeWord && !seq.io.l1.writeVec && !seq.io.l1.readWord && !seq.io.l1.readVec &&
                       !vecFp32WrActive && !macWrActive && !vecFp16WrActive && !lutVecWrActive && !lutWrWordActive && !lutWrVecActive
  val macWriteGrantPrev = RegNext(macWrActive && l1Sram.io.seqGrant) init(False)
  val lutVecWriteGrantPrev = RegNext(lutVecWrActive && l1Sram.io.seqGrant) init(False)
  val lutWriteWordGrantPrev = RegNext(lutWrWordActive && l1Sram.io.seqGrant) init(False)
  val lutWriteVecGrantPrev = RegNext(lutWrVecActive && l1Sram.io.seqGrant) init(False)
  val reduceWrGrantPrev = RegNext(reduceWrActive && l1Sram.io.seqGrant) init(False)
  val lutLoadWords = lutLoadBlockReg.subdivideIn(16 bits)
  val lutLoadLaneSel = UInt(3 bits)
  lutLoadLaneSel := (lutLoadLaneStartReg + lutLoadLaneIdxReg.resize(3)).resized
  val lutLoadRamActive = (lutLoadState === LutLoadState.LOAD_BLOCK)

  // ==========================================================================
  // Sequencer → LutUnit 连线
  // ==========================================================================
  lutUnit.io.exec_en   := lutExecStart || lutVecExecStart
  lutUnit.io.load_en   := seq.io.lut.load || lutLoadRamActive

  // LUT是单值处理 (exec_in是16-bit)
  // 当前实现按规格从 L1[srcAddr] 读取标量输入；非执行态保持反馈总线旧连线，避免无关路径悬空。
  lutUnit.io.exec_in := Mux(lutVecState === LutVecState.EXEC || lutVecExecStart,
    lutVecInputWordReg,
    Mux(lutState === LutState.EXEC || lutExecStart, lutInputWordReg, fbLutIn(15 downto 0))
  )

  // LUT加载: 地址和数据来自L1
  lutUnit.io.load_addr := Mux(lutLoadRamActive,
    (lutLoadEntryBaseReg + lutLoadLaneIdxReg.resize(8)).resized,
    seq.io.lut.loadAddr(7 downto 0)
  )
  lutUnit.io.load_data := Mux(lutLoadRamActive, lutLoadWords(lutLoadLaneSel), seq.io.l1.rdata.asBits)

  // LUT范围配置: 装表状态机在读取 header block 后锁存 range_min/range_max/range_inv。
  val lutRangeMin = Reg(Bits(32 bits)) init(B"32'hC1000000")  // 默认FP32(-8.0), 与LutUnit默认值一致
  val lutRangeMax = Reg(Bits(32 bits)) init(B"32'h41000000")  // 默认FP32(+8.0)
  val lutRangeInv = Reg(Bits(32 bits)) init(B"32'h3D800000")  // 默认FP32(1/16=0.0625)

  when(lutLoadReadGrantPrev && lutLoadFirstBlockReg) {
    lutRangeMin := l1Sram.io.macRdData(31 downto 0)
    lutRangeMax := l1Sram.io.macRdData(63 downto 32)
    lutRangeInv := l1Sram.io.macRdData(95 downto 64)
  }

  lutUnit.io.range_min := lutRangeMin
  lutUnit.io.range_max := lutRangeMax
  lutUnit.io.range_inv := lutRangeInv

  // LUT FP32 输出控制
  lutUnit.io.output_fp32 := lutOutputFp32Reg

  // LUT done → Sequencer
  seq.io.lut.done := lutWriteDone || lutVecDone || lutLoadDone

  // ==========================================================================
  // Sequencer → ReduceUnit 连线
  // ==========================================================================
  reduceUnit.io.start      := reduceStartPulse
  reduceUnit.io.op         := reduceOpReg
  reduceUnit.io.length     := reduceLengthReg
  reduceUnit.io.fp32_accum := reduceFp32AccumReg
  reduceUnit.io.in_data    := reduceInputReg
  reduceUnit.io.inputFp32  := reduceInputFp32Reg
  reduceUnit.io.outputFp32 := reduceOutputFp32ToL1Reg
  reduceUnit.io.in_data_hi := reduceInputHiReg

  // Reduce结果 → Sequencer
  // done 信号: outputFp32ToL1 时延迟到 WRITE_BACK 完成
  // skipRegWrite: outputFp32ToL1 时结果在 L1 中, 抑制 Sequencer regfile 写回
  seq.io.reduce.result := reduceUnit.io.result
  seq.io.reduce.done   := Mux(reduceOutputFp32ToL1Reg, reduceWritebackDone, reduceUnit.io.done)
  seq.io.reduce.skipRegWrite := reduceOutputFp32ToL1Reg

  // ==========================================================================
  // Sequencer → PriorityQueue 连线
  // ==========================================================================
  priorityQueue.io.push       := seq.io.pq.push
  priorityQueue.io.pop        := seq.io.pq.pop
  priorityQueue.io.reset_k    := seq.io.pq.reset
  priorityQueue.io.push_value := fbReduceIn(15 downto 0)  // 值来自反馈总线第一元素 (寄存后)
  priorityQueue.io.push_index := seq.io.pq.pushIndex.asBits
  priorityQueue.io.k          := seq.io.pq.resetK

  // PQ结果 → Sequencer
  seq.io.pq.popValue := priorityQueue.io.pop_value
  seq.io.pq.popIndex := priorityQueue.io.pop_index
  seq.io.pq.done     := priorityQueue.io.done

  // ==========================================================================
  // FeedbackMux 连线
  // ==========================================================================
  // 4个输入来自各计算单元输出
  feedbackMux.io.mac_out    := macArray.io.result_fp16
  feedbackMux.io.vec_out    := vecAlu.io.result
  // LUT输出16-bit, 扩展到128-bit (复制8次, 保持第一个元素有效)
  feedbackMux.io.lut_out    := lutUnit.io.exec_out ## lutUnit.io.exec_out ##
                               lutUnit.io.exec_out ## lutUnit.io.exec_out ##
                               lutUnit.io.exec_out ## lutUnit.io.exec_out ##
                               lutUnit.io.exec_out ## lutUnit.io.exec_out
  feedbackMux.io.reduce_out := reduceUnit.io.prefix_out

  // 配置: 来自Sequencer的SET_ROUTE指令 (锁存, routeVal只在执行周期有效)
  val feedbackConfig = Reg(Bits(8 bits)) init(0)
  when(seq.io.config.setRoute) { feedbackConfig := seq.io.config.routeVal }
  feedbackMux.io.config := feedbackConfig

  // ==========================================================================
  // L1 SRAM 连线
  // ==========================================================================
  // 双缓冲控制: SWAP_BUFFER指令
  l1Sram.io.swap := seq.io.dma.swap

  // DMA端口 (外部DmaController → L1)
  l1Sram.io.dmaReq    := io.dmaL1Req
  l1Sram.io.dmaWr     := io.dmaL1Wr
  l1Sram.io.dmaAddr   := io.dmaL1Addr
  l1Sram.io.dmaWrData := io.dmaL1WrData
  io.dmaL1RdData      := l1Sram.io.dmaRdData
  io.dmaL1Grant       := l1Sram.io.dmaGrant

  // DMA scatter 端口 B (L1SramDualPort 专用)
  if (cfg.numDmaChannels >= 4) {
    l1Sram.io.dmaB_req    := io.dmaScatterReq
    l1Sram.io.dmaB_wr     := io.dmaScatterWr
    l1Sram.io.dmaB_addr   := io.dmaScatterAddr
    l1Sram.io.dmaB_wrData := io.dmaScatterWrData
    io.dmaScatterRdData   := l1Sram.io.dmaB_rdData
    io.dmaScatterGrant    := l1Sram.io.dmaB_grant
  } else {
    // 端口 B tie-off (SpinalHDL prune)
    l1Sram.io.dmaB_req    := False
    l1Sram.io.dmaB_wr     := False
    l1Sram.io.dmaB_addr   := U(0)
    l1Sram.io.dmaB_wrData := B(0)
  }

  // Sequencer端口 (slot 6)
  l1Sram.io.seqRdReq    := seq.io.l1.readWord || seq.io.l1.readVec
  l1Sram.io.seqWrReq    := seq.io.l1.writeWord || lutWrWordActive
  l1Sram.io.seqWrVec    := seq.io.l1.writeVec || vecFp32WrActive || macWrActive || vecFp16WrActive || lutVecWrActive || lutWrVecActive || reduceWrActive
  l1Sram.io.seqAddr     := seq.io.l1.addr.resize(cfg.l1AddrWidth)
  l1Sram.io.seqWrData   := seq.io.l1.wdata.asBits
  l1Sram.io.seqWrVecData := seq.io.l1.vecWr128

  // VEC FP32 写回覆写 seqAddr 和 seqWrVecData
  when(vecFp32WrActive) {
    when(vfState === VecFp32State.WRITE_LO) {
      l1Sram.io.seqAddr      := vfOutAddr.resize(cfg.l1AddrWidth)
      l1Sram.io.seqWrVecData := vecResultLo
    } .otherwise {  // WRITE_HI
      l1Sram.io.seqAddr      := (vfOutAddr + 16).resize(cfg.l1AddrWidth)
      l1Sram.io.seqWrVecData := vecResultHi
    }
  } .elsewhen(macWrActive) {
    l1Sram.io.seqAddr      := macWriteAddrReg.resize(cfg.l1AddrWidth)
    l1Sram.io.seqWrVecData := macResultReg
  } .elsewhen(vecFp16WrActive) {
    l1Sram.io.seqAddr      := vecFp16OutAddr.resize(cfg.l1AddrWidth)
    l1Sram.io.seqWrVecData := vecFp16Result
    when(l1Sram.io.seqGrant) {
      vecFp16WritePending := False
      vecFp16WriteDone := True
    }
  } .elsewhen(lutVecWrActive) {
    l1Sram.io.seqAddr := lutVecCurOutAddrReg.resize(cfg.l1AddrWidth)
    l1Sram.io.seqWrVecData := lutVecOutWords.asBits
  } .elsewhen(lutWrWordActive) {
    l1Sram.io.seqAddr   := lutOutAddrReg.resize(cfg.l1AddrWidth)
    l1Sram.io.seqWrData := lutResultWordReg
  } .elsewhen(lutWrVecActive) {
    l1Sram.io.seqAddr      := lutOutAddrReg.resize(cfg.l1AddrWidth)
    l1Sram.io.seqWrVecData := B(0, 96 bits) ## lutResultFp32Reg
  } .elsewhen(reduceWrActive) {
    l1Sram.io.seqAddr      := reduceSrcAddrReg.resize(cfg.l1AddrWidth)
    l1Sram.io.seqWrVecData := B(0, 96 bits) ## reduceResultFp32Reg
  }

  when(macWriteGrantPrev) {
    macWritePending := False
    macWriteDone := True
  }
  when(lutVecWriteGrantPrev) {
    val newDone = (lutVecElemsDoneReg + lutVecBlockElemsReg.resize(8)).resize(8)
    lutVecElemsDoneReg := newDone
    when(newDone === lutCountReg) {
      lutVecState := LutVecState.IDLE
      lutVecDone := True
    } otherwise {
      lutVecCurInAddrReg := (lutVecCurInAddrReg + 16).resized
      lutVecCurOutAddrReg := (lutVecCurOutAddrReg + 16).resized
      lutVecState := LutVecState.READ_BLOCK
    }
  }
  when(lutWriteWordGrantPrev || lutWriteVecGrantPrev) {
    lutState := LutState.IDLE
    lutWriteDone := True
  }
  // REDUCE WRITE_BACK 完成: grant 延 1 拍后置位 writebackDone 并返回 IDLE
  when(reduceWrGrantPrev) {
    reduceWritebackDone := True
    reduceState := ReduceState.IDLE
  }

  // Sequencer L1读数据返回
  seq.io.l1.rdata    := l1Sram.io.seqRdData.asSInt
  seq.io.l1.vecData  := l1Sram.io.seqRdData.asSInt  // LOAD_L1_V也通过seqRdData
  seq.io.l1.vecRd128 := l1Sram.io.seqRdVec          // 128-bit向量读 (L2_STORE_V)
  seq.io.l1.seqGrant := l1Sram.io.seqGrant           // L1 grant反馈 (L2_STORE_V等待)

  // Debug端口 (slot 7) — 调试桥读写 L1（原始物理字节地址）
  l1Sram.io.dbgRdReq  := False  // 读0x8C时由下方逻辑置位
  l1Sram.io.dbgWrReq  := False  // 写0x8C时由下方逻辑置位
  l1Sram.io.dbgAddr   := l1AddrReg
  l1Sram.io.dbgWrData := io.debugWrData

  // ==========================================================================
  // Sequencer → DMA 透传到外部IO
  // ==========================================================================
  io.dmaWaitDma := seq.io.dma.waitDma
  io.dmaReq     := seq.io.dma.req
  io.dmaReq2d   := seq.io.dma.req2d
  io.dmaSrcOfs  := seq.io.dma.srcOffset
  io.dmaDstAddr := seq.io.dma.dstAddr
  io.dmaLen     := seq.io.dma.length
  io.dmaBaseSel := seq.io.dma.baseSel
  io.dmaDir     := seq.io.dma.direction
  io.dmaDst2d   := seq.io.dma.dst2dVal
  io.dmaImm2d   := seq.io.dma.imm2d
  seq.io.dma.done := io.dmaDone

  // ==========================================================================
  // Sequencer → L2 透传到外部IO
  // ==========================================================================
  io.l2Req    := seq.io.l2.req
  io.l2Wr     := seq.io.l2.wr
  io.l2Addr   := seq.io.l2.addr
  io.l2WrData := seq.io.l2.wrData
  seq.io.l2.rdData := io.l2RdData
  seq.io.l2.done   := io.l2Done

  // ==========================================================================
  // MsgInterface 连线
  // ==========================================================================
  msgInterface.io.pllu_id := U(plluId, 6 bits)

  // Sequencer → MsgInterface 发送
  msgInterface.io.send_req     := seq.io.msgSend.send
  msgInterface.io.send_target  := seq.io.msgSend.target
  msgInterface.io.send_type    := seq.io.msgSend.msgType
  // 消息payload: 使用L1 128-bit向量读端口（Sequencer SEND_MSG时已设readVec）
  msgInterface.io.send_payload := l1Sram.io.seqRdVec

  // MsgInterface → Sequencer 发送确认
  seq.io.msgSend.success := msgInterface.io.send_ack
  seq.io.msgSend.done    := msgInterface.io.send_ack

  // 消息端口 (4方向, 连MeshInterconnect)
  for (i <- 0 until 4) {
    io.txValid(i) := msgInterface.io.tx_valid(i)
    io.txData(i)  := msgInterface.io.tx_data(i)
    msgInterface.io.tx_ready(i) := io.txReady(i)

    msgInterface.io.rx_valid(i) := io.rxValid(i)
    msgInterface.io.rx_data(i)  := io.rxData(i)
    io.rxReady(i) := msgInterface.io.rx_ready(i)
  }

  // 路由表配置 (来自Sequencer CONFIG_MSG指令)
  msgInterface.io.route_wr     := seq.io.config.configMsg
  msgInterface.io.route_entry  := seq.io.config.msgEntry
  msgInterface.io.route_config := seq.io.config.msgConfig.asBits

  // 消息接收确认: RX消息被Sequencer消费后弹出FIFO
  // 当RX有消息且Sequencer不再因WAIT_MSG而stall时，说明消息已被消费
  msgInterface.io.rx_msg_ack := msgInterface.io.rx_msg_valid && !seq.io.stalled

  // ==========================================================================
  // Sync 接口 (Barrier + 消息接收 + 计算完成)
  // ==========================================================================
  // Barrier
  io.barrierReq := seq.io.sync.barrier
  seq.io.sync.barrierReleased := io.barrierDone

  // 消息到达 (来自MsgInterface RX)
  seq.io.sync.msgArrived := msgInterface.io.rx_msg_valid

  // computeDone: 4-bit, 分别对应 MAC/VEC/LUT/Reduce
  val computeDoneBits = Bits(4 bits)
  computeDoneBits(0) := seq.io.mac.done
  computeDoneBits(1) := vecAlu.io.done
  computeDoneBits(2) := lutUnit.io.exec_done
  computeDoneBits(3) := reduceUnit.io.done
  seq.io.sync.computeDone := computeDoneBits

  // ==========================================================================
  // 性能计数器逻辑
  // ==========================================================================
  when(!seq.io.halted) {
    ctrCycles := ctrCycles + 1
  }
  when(macArray.io.busy) {
    ctrMac := ctrMac + 1
  }
  // stall周期计数: 按stallType分别统计
  // 1=DMA_WAIT, 2=WAIT_DONE, 5=L2操作 → ctrStallDma
  // 3=WAIT_MSG → ctrStallMsg
  // 4=BARRIER → ctrStallBar
  when(seq.io.stallType === 1 || seq.io.stallType === 2 || seq.io.stallType === 5) {
    ctrStallDma := ctrStallDma + 1
  }
  when(seq.io.stallType === 3) {
    ctrStallMsg := ctrStallMsg + 1
  }
  when(seq.io.stallType === 4) {
    ctrStallBar := ctrStallBar + 1
  }
  when(!seq.io.halted && !seq.io.stalled) {
    ctrAlive := ctrAlive + 1
  }

  // 错误状态收集
  when(seq.io.errorIllegalInst) {
    errorReg(0) := True
  }
  when(msgInterface.io.error_route_fail) {
    errorReg(1) := True
  }

  // ==========================================================================
  // 调试寄存器映射 (hardware_spec 5)
  // ==========================================================================
  // 调试读逻辑 (组合, 根据debugAddr返回数据)
  val dbgRdData = Bits(32 bits)
  dbgRdData := B(0, 32 bits)

  switch(io.debugAddr) {
    // 0x00: DEBUG_CTRL
    is(U"8'h00") {
      dbgRdData(0) := debugHalt
      dbgRdData(1) := debugStep
      dbgRdData(2) := debugRun
    }
    // 0x04: BREAKPOINT (暂不实现)
    is(U"8'h04") {
      dbgRdData := B(0, 32 bits)
    }
    // 0x08: PC
    is(U"8'h08") {
      dbgRdData := seq.io.debugPc.asBits.resize(32)
    }
    // 0x0C: STATUS
    is(U"8'h0C") {
      dbgRdData(0) := !seq.io.halted       // running
      dbgRdData(1) := seq.io.halted         // halted
      dbgRdData(2) := seq.io.errorIllegalInst // error
      dbgRdData(3) := seq.io.sync.waitMsg   // wait_msg
      dbgRdData(4) := seq.io.dma.waitDma    // wait_dma
      dbgRdData(5) := seq.io.sync.barrier   // barrier
    }
    // 0x30: ERROR_STATUS
    is(U"8'h30") {
      dbgRdData := errorReg.resize(32)
    }
    // 0x40: CTR_CYCLES
    is(U"8'h40") {
      dbgRdData := ctrCycles.asBits
    }
    // 0x44: CTR_MAC
    is(U"8'h44") {
      dbgRdData := ctrMac.asBits
    }
    // 0x48: CTR_STALL_DMA
    is(U"8'h48") {
      dbgRdData := ctrStallDma.asBits
    }
    // 0x4C: CTR_STALL_MSG
    is(U"8'h4C") {
      dbgRdData := ctrStallMsg.asBits
    }
    // 0x50: CTR_STALL_BAR
    is(U"8'h50") {
      dbgRdData := ctrStallBar.asBits
    }
    // 0x54: ALIVE_CTR
    is(U"8'h54") {
      dbgRdData := ctrAlive.asBits
    }
    // 0x80: IRAM_ADDR
    is(U"8'h80") {
      dbgRdData := iramAddrReg.asBits.resize(32)
    }
    // 0x84: IRAM_DATA (写only, 读返回0)
    is(U"8'h84") {
      dbgRdData := B(0, 32 bits)
    }
    // 0x88: L1_ADDR (L1 物理字节地址)
    is(U"8'h88") {
      dbgRdData := l1AddrReg.asBits.resize(32)
    }
    // 0x8C: L1_DATA (读/写 32-bit, 写后地址自动 +4)
    is(U"8'h8C") {
      when(!io.debugWrEn) {
        l1Sram.io.dbgRdReq := True
      }
      dbgRdData := l1AddrReg(3 downto 2).mux(
        U(0) -> l1Sram.io.dbgRdData(31 downto 0),
        U(1) -> l1Sram.io.dbgRdData(63 downto 32),
        U(2) -> l1Sram.io.dbgRdData(95 downto 64),
        U(3) -> l1Sram.io.dbgRdData(127 downto 96)
      )
    }
  }

  // 寄存器文件读 (0x10-0x2E, 每个2字节, 按4字节对齐读)
  // 地址 0x10 + i*2 对应 REG[i]
  // 由于debugAddr是8-bit, 我们匹配地址范围
  for (i <- 0 until cfg.numRegs) {
    when(io.debugAddr === U(0x10 + i * 2, 8 bits)) {
      dbgRdData := seq.io.debugRegs(i).asBits.resize(32)
    }
  }

  // 路由表读 (0x90-0x9E, 每个2字节)
  // 暂不实现路由表回读

  io.debugRdData := dbgRdData

  // ==========================================================================
  // 调试写逻辑
  // ==========================================================================
  // 清除单周期脉冲
  debugStep := False
  debugRun  := False

  when(io.debugWrEn) {
    switch(io.debugAddr) {
      // 0x00: DEBUG_CTRL
      is(U"8'h00") {
        debugHalt := io.debugWrData(0)
        debugStep := io.debugWrData(1)
        debugRun  := io.debugWrData(2)
      }
      // 0x30: ERROR_STATUS (W1C)
      is(U"8'h30") {
        // Write-1-to-clear
        errorReg := errorReg & ~io.debugWrData(7 downto 0)
      }
      // 0x80: IRAM_ADDR
      is(U"8'h80") {
        iramAddrReg := io.debugWrData.asUInt.resized
      }
      // 0x84: IRAM_DATA (写触发IRAM写入, 自动递增地址)
      is(U"8'h84") {
        seq.io.iramWr     := True
        seq.io.iramWrAddr := iramAddrReg
        seq.io.iramWrData := io.debugWrData
        iramAddrReg       := iramAddrReg + 1
      }
      // 0x88: L1_ADDR
      is(U"8'h88") {
        l1AddrReg := io.debugWrData.asUInt.resized
      }
      // 0x8C: L1_DATA (写触发L1 32-bit RMW, 自动递增地址)
      is(U"8'h8C") {
        l1Sram.io.dbgWrReq := True
        when(l1Sram.io.dbgGrant) {
          l1AddrReg := l1AddrReg + 4
        }
      }
    }

    // 路由表写 (0x90-0x9E)
    for (i <- 0 until 8) {
      when(io.debugAddr === U(0x90 + i * 2, 8 bits)) {
        msgInterface.io.route_wr     := True
        msgInterface.io.route_entry  := U(i, 3 bits)
        msgInterface.io.route_config := io.debugWrData(15 downto 0)
      }
    }

    // 寄存器文件写 (0x10-0x2E, 写低16位)
    for (i <- 0 until cfg.numRegs) {
      when(io.debugAddr === U(0x10 + i * 2, 8 bits)) {
        seq.io.debugRegWr   := True
        seq.io.debugRegAddr := U(i, 4 bits)
        seq.io.debugRegData := io.debugWrData(15 downto 0).asSInt
      }
    }
  }

  // ==========================================================================
  // 状态输出
  // ==========================================================================
  io.busy   := !seq.io.halted
  io.halted := seq.io.halted
  io.error  := errorReg

  // ==========================================================================
  // 复位/停止逻辑 (stop已通过seq.io.stop直接连接Sequencer)
  // ==========================================================================

  // ==========================================================================
  // 形式验证断言
  // ==========================================================================
  GenerationFlags.formal {
    assumeInitial(clockDomain.isResetActive)

    // 属性1: L1同一时刻最多一个grant (互斥)
    val grantCount = l1Sram.io.macGrant.asUInt(3 bits) +^
                     l1Sram.io.dmaGrant.asUInt(3 bits) +^
                     l1Sram.io.seqGrant.asUInt(3 bits) +^
                     l1Sram.io.dbgGrant.asUInt(3 bits)
    assert(grantCount <= 1)

    // 属性2: 双缓冲不变式 — MAC读半区 ≠ DMA写半区 (当两者同时有grant时)
    when(l1Sram.io.macGrant && l1Sram.io.dmaGrant && l1Sram.io.dmaWr) {
      assert(l1Sram.io.macRdAddr.msb =/= l1Sram.io.dmaAddr.msb)
    }

    // 属性3: halted 与 busy 互斥 (状态一致性)
    // busy = !halted, halted = halted, 两者不应同时为真
    assert(!(io.busy && io.halted))
  }
}
