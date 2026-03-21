package pllu

import spinal.core._

/** DMA Controller: 32 深描述符队列 + 4 方向传输
  *
  * hardware_spec.md §4.4:
  *   - 3 个 32-bit 基地址寄存器 (WEIGHT/KV/ACT)
  *   - DRAM 地址 = BASE[sel] + offset × 16
  *   - 方向: 00=DRAM→L1, 01=L1→DRAM, 10=L2→L1, 11=L1→L2
  *   - 32 深描述符队列 (ASIC), 8 深 (sim)
  *   - Phase 1: 单时钟域 (CDC 集成到 Sub5)
  *
  * FSM: IDLE → DISPATCH_READ → DISPATCH_SETUP → TRANSFER ⇄ WAIT_DATA → DONE → IDLE
  *   - DISPATCH_READ: readSync 出队描述符 (数据下周期可用)
  *   - DISPATCH_SETUP: 锁存描述符, 递增 rdPtr, 计算物理地址
  *   - TRANSFER: 每周期 128-bit, 等 grant 推进; 读 grant 后转 WAIT_DATA
  *   - WAIT_DATA: readSync 数据 1 拍延迟后锁存, 回 TRANSFER 写阶段
  *   - DONE: 完成, 检查队列是否有更多描述符
  */
case class DmaController(cfg: PlluConfig) extends Component {
  val dmaQueueDepth = cfg.dmaQueueDepth

  val io = new Bundle {
    // 来自 Sequencer (对应 DmaInterface, swap 不经过 DmaController)
    val req       = in  Bool()
    val req2d     = in  Bool()     // Phase 1 reserved
    val waitDma   = in  Bool()
    val srcOffset = in  UInt(16 bits)
    val dstAddr   = in  UInt(16 bits)
    val length    = in  UInt(10 bits)   // × 16 bytes
    val baseSel   = in  UInt(2 bits)
    val direction = in  UInt(2 bits)
    val done      = out Bool()

    // 基地址寄存器 (RISC-V MMIO)
    val baseRegWr   = in  Bool()
    val baseRegSel  = in  UInt(2 bits)
    val baseRegData = in  UInt(32 bits)

    // DRAM 端 (方向 0,1)
    val dramReq    = out Bool()
    val dramWr     = out Bool()
    val dramAddr   = out UInt(32 bits)
    val dramWrData = out Bits(128 bits)
    val dramRdData = in  Bits(128 bits)
    val dramGrant  = in  Bool()

    // L2 端 (方向 2,3)
    val l2Req    = out Bool()
    val l2Wr     = out Bool()
    val l2Addr   = out UInt(23 bits)
    val l2WrData = out Bits(128 bits)
    val l2RdData = in  Bits(128 bits)
    val l2Grant  = in  Bool()

    // L1 端 (所有方向都用)
    val l1Req    = out Bool()
    val l1Wr     = out Bool()
    val l1Addr   = out UInt(16 bits)
    val l1WrData = out Bits(128 bits)
    val l1RdData = in  Bits(128 bits)
    val l1Grant  = in  Bool()

    // 超时配置 (MMIO)
    val timeoutCfg        = in  UInt(20 bits)   // 超时周期数, 0=禁用
    val timeoutError      = out Bool()           // 超时标志 (sticky)
    val clearTimeoutError = in  Bool()           // 清除脉冲 (RISC-V 读 DMA_ERROR 时)

    // 状态
    val busy     = out Bool()
    val queueCnt = out UInt(log2Up(dmaQueueDepth + 1) bits)

    // PLLU 标识 (透传, 由外部 L1 demux 逻辑使用)
    val plluId = in UInt(6 bits)
  }

  // ===========================================================================
  // 基地址寄存器: 3 个 32-bit (WEIGHT / KV / ACT)
  // ===========================================================================
  val baseRegs = Vec(Reg(UInt(32 bits)) init(0), 3)
  when(io.baseRegWr && io.baseRegSel < 3) {
    baseRegs(io.baseRegSel.resized) := io.baseRegData
  }

  // ===========================================================================
  // 描述符队列 (环形缓冲)
  // ===========================================================================
  case class DmaDescriptor() extends Bundle {
    val srcOffset = UInt(16 bits)
    val dstAddr   = UInt(16 bits)
    val length    = UInt(10 bits)
    val baseSel   = UInt(2 bits)
    val direction = UInt(2 bits)
  }

  val queue = Mem(DmaDescriptor(), wordCount = dmaQueueDepth)
  val wrPtr = Reg(UInt(log2Up(dmaQueueDepth) bits)) init(0)
  val rdPtr = Reg(UInt(log2Up(dmaQueueDepth) bits)) init(0)
  val count = Reg(UInt(log2Up(dmaQueueDepth + 1) bits)) init(0)

  val queueFull  = count === dmaQueueDepth
  val queueEmpty = count === 0

  io.queueCnt := count

  // 入队: req 有效且队列未满
  val enqueue = io.req && !queueFull
  when(enqueue) {
    val desc = DmaDescriptor()
    desc.srcOffset := io.srcOffset
    desc.dstAddr   := io.dstAddr
    desc.length    := io.length
    desc.baseSel   := io.baseSel
    desc.direction := io.direction
    queue.write(wrPtr, desc)
    wrPtr := (wrPtr === dmaQueueDepth - 1) ? U(0) | (wrPtr + 1)
  }

  // ===========================================================================
  // FSM
  // ===========================================================================
  object DmaState extends SpinalEnum {
    val IDLE, DISPATCH_READ, DISPATCH_SETUP, TRANSFER, WAIT_DATA, DONE = newElement()
  }

  val state = Reg(DmaState()) init(DmaState.IDLE)

  // ===========================================================================
  // 超时计数器
  // ===========================================================================
  val timeoutCounter = Reg(UInt(20 bits)) init(0)
  val timeoutErrorReg = Reg(Bool()) init(False)
  io.timeoutError := timeoutErrorReg

  // 超时错误是 sticky 的，由外部 clearTimeoutError 信号清除
  when(io.clearTimeoutError) {
    timeoutErrorReg := False
  }

  // 当前描述符 (出队后锁存)
  val curDesc = Reg(DmaDescriptor())

  // readSync 出队
  val readData = queue.readSync(rdPtr)

  // 物理地址寄存器
  val dramAddrReg   = Reg(UInt(32 bits)) init(0)
  val l2AddrReg     = Reg(UInt(23 bits)) init(0)
  val l1AddrReg     = Reg(UInt(16 bits)) init(0)
  val bytesRemaining = Reg(UInt(14 bits)) init(0)  // length * 16, 最大 1023*16 = 16368

  // 传输阶段: 读端数据暂存 (需要先读再写)
  val readDataBuf   = Reg(Bits(128 bits)) init(0)
  val readPhase     = Reg(Bool()) init(False)  // True=正在读, False=正在写

  // 默认输出
  io.dramReq    := False
  io.dramWr     := False
  io.dramAddr   := dramAddrReg
  io.dramWrData := B(0, 128 bits)
  io.l2Req      := False
  io.l2Wr       := False
  io.l2Addr     := l2AddrReg
  io.l2WrData   := B(0, 128 bits)
  io.l1Req      := False
  io.l1Wr       := False
  io.l1Addr     := l1AddrReg
  io.l1WrData   := B(0, 128 bits)
  io.busy       := state =/= DmaState.IDLE || !queueEmpty
  io.done       := False

  switch(state) {
    is(DmaState.IDLE) {
      // waitDma: 队列空且 FSM 空闲时 done
      when(io.waitDma && queueEmpty) {
        io.done := True
      }
      // 有描述符待处理: 开始出队
      when(!queueEmpty) {
        state := DmaState.DISPATCH_READ
      }
    }

    is(DmaState.DISPATCH_READ) {
      // readSync 地址已在上周期 rdPtr 上, 数据下一拍可用
      // 不在此处更新 rdPtr — readSync 需要 rdPtr 保持稳定一拍
      state := DmaState.DISPATCH_SETUP
    }

    is(DmaState.DISPATCH_SETUP) {
      // readSync 数据现在可用
      curDesc := readData
      // rdPtr 递增在此处: readSync 数据已锁存, 可安全推进
      rdPtr := (rdPtr === dmaQueueDepth - 1) ? U(0) | (rdPtr + 1)

      // 计算物理地址
      val desc = readData
      val srcOff16 = (desc.srcOffset << 4).resize(32 bits)  // srcOffset × 16
      val dstOff16 = (desc.dstAddr << 4).resize(16 bits)    // dstAddr × 16

      switch(desc.direction) {
        is(U"2'b00") {
          // DRAM→L1: dramAddr = base[sel] + srcOffset*16
          when(desc.baseSel < 3) {
            dramAddrReg := baseRegs(desc.baseSel.resized) + srcOff16
          } otherwise {
            dramAddrReg := srcOff16
          }
          l1AddrReg := dstOff16
        }
        is(U"2'b01") {
          // L1→DRAM: L1 读 srcOffset*16, DRAM 写 base[sel]+dstAddr*16
          val dstOff32 = (desc.dstAddr << 4).resize(32 bits)
          l1AddrReg := (desc.srcOffset << 4).resize(16 bits)
          when(desc.baseSel < 3) {
            dramAddrReg := baseRegs(desc.baseSel.resized) + dstOff32
          } otherwise {
            dramAddrReg := dstOff32
          }
        }
        is(U"2'b10") {
          // L2→L1: l2Addr = srcOffset*16, l1Addr = dstAddr*16
          l2AddrReg := srcOff16.resize(23 bits)
          l1AddrReg := dstOff16
        }
        is(U"2'b11") {
          // L1→L2: l1Addr = srcOffset*16, l2Addr = dstAddr*16
          l1AddrReg := (desc.srcOffset << 4).resize(16 bits)
          val dstOff23 = (desc.dstAddr << 4).resize(23 bits)
          l2AddrReg := dstOff23
        }
      }

      bytesRemaining := (desc.length << 4).resize(14 bits)  // length × 16
      readPhase := True  // 开始时先读
      timeoutCounter := io.timeoutCfg  // 初始化超时计数器
      state := DmaState.TRANSFER
    }

    is(DmaState.TRANSFER) {
      when(bytesRemaining === 0) {
        state := DmaState.DONE
      } elsewhen(io.timeoutCfg =/= 0 && timeoutCounter === 0) {
        // 超时: 放弃传输，回 DONE
        timeoutErrorReg := True
        state := DmaState.DONE
      } otherwise {
        switch(curDesc.direction) {
          // ---------------------------------------------------------------
          // 方向 0: DRAM→L1 (读 DRAM, 写 L1)
          // ---------------------------------------------------------------
          is(U"2'b00") {
            when(readPhase) {
              // 读 DRAM (readSync: grant 后需等 1 拍取数据)
              io.dramReq := True
              io.dramWr  := False
              io.dramAddr := dramAddrReg
              when(io.dramGrant) {
                state := DmaState.WAIT_DATA
              }
            } otherwise {
              // 写 L1
              io.l1Req    := True
              io.l1Wr     := True
              io.l1Addr   := l1AddrReg
              io.l1WrData := readDataBuf
              when(io.l1Grant) {
                dramAddrReg   := dramAddrReg + 16
                l1AddrReg     := l1AddrReg + 16
                bytesRemaining := bytesRemaining - 16
                readPhase := True
              }
            }
          }
          // ---------------------------------------------------------------
          // 方向 1: L1→DRAM (读 L1, 写 DRAM)
          // ---------------------------------------------------------------
          is(U"2'b01") {
            when(readPhase) {
              // 读 L1 (readSync: grant 后需等 1 拍取数据)
              io.l1Req  := True
              io.l1Wr   := False
              io.l1Addr := l1AddrReg
              when(io.l1Grant) {
                state := DmaState.WAIT_DATA
              }
            } otherwise {
              // 写 DRAM
              io.dramReq    := True
              io.dramWr     := True
              io.dramAddr   := dramAddrReg
              io.dramWrData := readDataBuf
              when(io.dramGrant) {
                l1AddrReg     := l1AddrReg + 16
                dramAddrReg   := dramAddrReg + 16
                bytesRemaining := bytesRemaining - 16
                readPhase := True
              }
            }
          }
          // ---------------------------------------------------------------
          // 方向 2: L2→L1 (读 L2, 写 L1)
          // ---------------------------------------------------------------
          is(U"2'b10") {
            when(readPhase) {
              // 读 L2 (readSync: grant 后需等 1 拍取数据)
              io.l2Req  := True
              io.l2Wr   := False
              io.l2Addr := l2AddrReg
              when(io.l2Grant) {
                state := DmaState.WAIT_DATA
              }
            } otherwise {
              // 写 L1
              io.l1Req    := True
              io.l1Wr     := True
              io.l1Addr   := l1AddrReg
              io.l1WrData := readDataBuf
              when(io.l1Grant) {
                l2AddrReg     := l2AddrReg + 16
                l1AddrReg     := l1AddrReg + 16
                bytesRemaining := bytesRemaining - 16
                readPhase := True
              }
            }
          }
          // ---------------------------------------------------------------
          // 方向 3: L1→L2 (读 L1, 写 L2)
          // ---------------------------------------------------------------
          is(U"2'b11") {
            when(readPhase) {
              // 读 L1 (readSync: grant 后需等 1 拍取数据)
              io.l1Req  := True
              io.l1Wr   := False
              io.l1Addr := l1AddrReg
              when(io.l1Grant) {
                state := DmaState.WAIT_DATA
              }
            } otherwise {
              // 写 L2
              io.l2Req    := True
              io.l2Wr     := True
              io.l2Addr   := l2AddrReg
              io.l2WrData := readDataBuf
              when(io.l2Grant) {
                l1AddrReg     := l1AddrReg + 16
                l2AddrReg     := l2AddrReg + 16
                bytesRemaining := bytesRemaining - 16
                readPhase := True
              }
            }
          }
        }
        // 超时计数器: 有 grant 重载，无 grant 递减
        val anyGrant = io.dramGrant || io.l2Grant || io.l1Grant
        when(anyGrant) {
          timeoutCounter := io.timeoutCfg
        } elsewhen(io.timeoutCfg =/= 0 && timeoutCounter =/= 0) {
          timeoutCounter := timeoutCounter - 1
        }
      }
    }

    is(DmaState.WAIT_DATA) {
      // readSync 数据在 grant 后 1 拍可用
      // 根据方向选择读数据源
      when(curDesc.direction === U"2'b00") {
        readDataBuf := io.dramRdData    // DRAM→L1: 源是 DRAM
      } elsewhen(curDesc.direction === U"2'b10") {
        readDataBuf := io.l2RdData      // L2→L1: 源是 L2
      } otherwise {
        readDataBuf := io.l1RdData      // L1→DRAM / L1→L2: 源是 L1
      }
      readPhase := False
      state := DmaState.TRANSFER
    }

    is(DmaState.DONE) {
      io.done := True   // 单周期done脉冲
      // 回到 IDLE, 检查队列
      state := DmaState.IDLE
    }
  }

  // Unified count logic — single write point to avoid last-writer-wins
  val dequeueNow = (state === DmaState.DISPATCH_SETUP)
  when(enqueue && dequeueNow) {
    // simultaneous enqueue+dequeue: count unchanged
  }.elsewhen(enqueue) {
    count := count + 1
  }.elsewhen(dequeueNow) {
    count := count - 1
  }

  // ===========================================================================
  // 形式验证断言
  // ===========================================================================
  GenerationFlags.formal {
    assumeInitial(clockDomain.isResetActive)

    // 队列计数永远不超过深度
    assert(count <= U(dmaQueueDepth, log2Up(dmaQueueDepth + 1) bits))

    // IDLE 且队列空 → 不 busy
    when(state === DmaState.IDLE && queueEmpty) {
      assert(!io.busy)
    }

    // 超时启用时, TRANSFER 状态有界退出
    when(state === DmaState.TRANSFER && io.timeoutCfg =/= 0) {
      assert(timeoutCounter <= io.timeoutCfg)
    }

    // wrPtr 和 rdPtr 范围 (dmaQueueDepth 为 2^n 时由位宽保证)
    // 若非 2^n 需: assert(wrPtr < U(dmaQueueDepth, wrPtr.getWidth+1 bits).resize(wrPtr.getWidth))
  }
}
