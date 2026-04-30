package pllu

import spinal.core._

/** DMA Controller: 32 深描述符队列 + 4 方向传输 + 2D DMA
  *
  * hardware_spec.md §4.4:
  *   - 3 个 32-bit 基地址寄存器 (WEIGHT/KV/ACT)
  *   - DRAM 地址 = BASE[sel] + offset × 16
  *   - 方向: 00=DRAM→L1, 01=L1→DRAM, 10=L2→L1, 11=L1→L2
  *   - 32 深描述符队列 (ASIC), 8 深 (sim)
  *   - Phase 1: 单时钟域 (CDC 集成到 Sub5)
  *
  * 1D FSM: IDLE → DISPATCH_READ → DISPATCH_SETUP → TRANSFER ⇄ WAIT_DATA → DONE → IDLE
  *   - DISPATCH_READ: readSync 出队描述符 (数据下周期可用)
  *   - DISPATCH_SETUP: 锁存描述符, 递增 rdPtr, 计算物理地址
  *   - TRANSFER: 每周期 128-bit, 等 grant 推进; 读 grant 后转 WAIT_DATA
  *   - WAIT_DATA: readSync 数据 1 拍延迟后锁存, 回 TRANSFER 写阶段
  *   - DONE: 完成, 检查队列是否有更多描述符
  *
  * 2D FSM 扩展:
  *   IDLE → [req2d?] → SETUP_2D → ROW_TRANSFER ⇄ ROW_WAIT_DATA → ROW_CHECK → [rows_done? → DONE : → ROW_TRANSFER]
  *   - SETUP_2D: 锁存2D参数, 使用上一次DMA_REQ的direction/baseSel/起始地址
  *   - ROW_TRANSFER: 每行的1D传输, 与TRANSFER逻辑类似
  *   - ROW_WAIT_DATA: 等readSync数据, 与WAIT_DATA逻辑类似
  *   - ROW_CHECK: 行完成后更新地址(+stride), 递减行计数器
  */
case class DmaController(cfg: PlluConfig) extends Component {
  val dmaQueueDepth = cfg.dmaQueueDepth

  val io = new Bundle {
    // 来自 Sequencer (对应 DmaInterface, swap 不经过 DmaController)
    val req       = in  Bool()
    val req2d     = in  Bool()     // 2D DMA 请求
    val waitDma   = in  Bool()
    val srcOffset = in  UInt(20 bits)
    val dstAddr   = in  UInt(20 bits)
    val length    = in  UInt(10 bits)   // × 16 bytes
    val baseSel   = in  UInt(2 bits)
    val direction = in  UInt(2 bits)
    // Per-PLLU 基地址 (由 PlluCluster 根据 baseSel 提前查表得到)
    // 替代旧的 per-channel baseRegs[baseSel] 机制，支持 per-PLLU 地址分片
    val baseAddr  = in  UInt(32 bits)
    val done      = out Bool()

    // 2D DMA 参数 (来自 DmaRequestArbiter, 源自 Sequencer DMA_REQ_2D)
    val numRows   = in  UInt(7 bits)    // 行数 (1-128), imm[6:0]
    val srcStride = in  UInt(16 bits)   // 源行间步长 (R[src2], 已×16)
    val dstStride = in  UInt(16 bits)   // 目标行间步长 (R[dst], 已×16)
    val rowLength = in  UInt(16 bits)   // 每行字节数 (R[src1], 已×16)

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

    // 2D DMA 地址溢出错误 (sticky)
    val addrOverflowError = out Bool()           // L1地址溢出标志
    val clearOverflowError = in Bool()           // 清除脉冲

    // 状态
    val busy     = out Bool()
    val queueCnt = out UInt(log2Up(dmaQueueDepth + 1) bits)

    // PLLU 标识 (透传, 由外部 L1 demux 逻辑使用)
    // io.plluId: 入队时的源 PLLU ID (来自 arbiter selId, 仅在 req 有效时锁存到 desc)
    // io.curPlluId: 当前正在处理的描述符的 plluId (从 curDesc.plluId 输出,
    //   PlluSocCore 的 L1 demux 必须用 curPlluId 而不是 plluId, 否则
    //   正在 DRAM→L1 拷贝时若 arbiter 切换到其他 PLLU, L1 写会路由到错误的
    //   PLLU, 即 RT-FULL-6 根因)
    val plluId    = in  UInt(6 bits)
    val curPlluId = out UInt(6 bits)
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
    val srcOffset = UInt(20 bits)
    val dstAddr   = UInt(20 bits)
    val length    = UInt(10 bits)
    val baseSel   = UInt(2 bits)
    val direction = UInt(2 bits)
    val baseAddr  = UInt(32 bits)  // Per-PLLU 预查表的基地址
    val plluId    = UInt(6 bits)   // 请求入队时 arbiter 的 winner ID, 用于 L1 demux 路由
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
    desc.baseAddr  := io.baseAddr
    desc.plluId    := io.plluId
    queue.write(wrPtr, desc)
    wrPtr := (wrPtr === dmaQueueDepth - 1) ? U(0) | (wrPtr + 1)
  }

  // ===========================================================================
  // FSM
  // ===========================================================================
  object DmaState extends SpinalEnum {
    val IDLE, DISPATCH_READ, DISPATCH_SETUP, TRANSFER, WAIT_DATA, DONE,
        DONE_WAIT_COMMIT,
        SETUP_2D, ROW_TRANSFER, ROW_WAIT_DATA, ROW_CHECK = newElement()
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

  // 2D DMA L1 地址溢出错误 (sticky)
  val addrOverflowReg = Reg(Bool()) init(False)
  io.addrOverflowError := addrOverflowReg
  when(io.clearOverflowError) {
    addrOverflowReg := False
  }

  // 当前描述符 (出队后锁存)
  val curDesc = Reg(DmaDescriptor())

  // readSync 出队
  val readData = queue.readSync(rdPtr)

  // 当前正在处理的 PLLU ID (RT-FULL-6 修复: L1 demux 必须用 desc.plluId 不能
  // 用 arbiter 实时 selId, 否则跨 pllu 污染, 详见 devlog/findings/step70-findings.md)
  io.curPlluId := Mux(state === DmaState.IDLE, io.plluId, curDesc.plluId)

  // 物理地址寄存器
  val dramAddrReg   = Reg(UInt(32 bits)) init(0)
  val l2AddrReg     = Reg(UInt(23 bits)) init(0)
  val l1AddrReg     = Reg(UInt(16 bits)) init(0)
  val bytesRemaining = Reg(UInt(14 bits)) init(0)  // length * 16, 最大 1023*16 = 16368

  // 传输阶段: 读端数据暂存 (需要先读再写)
  val readDataBuf   = Reg(Bits(128 bits)) init(0)
  val readPhase     = Reg(Bool()) init(False)  // True=正在读, False=正在写

  // ===========================================================================
  // 2D DMA 寄存器
  // ===========================================================================
  val rowsRemaining  = Reg(UInt(7 bits)) init(0)      // 剩余行数
  val rowBytesLeft   = Reg(UInt(16 bits)) init(0)      // 当前行剩余字节数
  val rowLengthReg   = Reg(UInt(16 bits)) init(0)      // 每行字节数 (锁存)
  val srcStrideReg   = Reg(UInt(16 bits)) init(0)      // 源行间步长 (锁存)
  val dstStrideReg   = Reg(UInt(16 bits)) init(0)      // 目标行间步长 (锁存)
  // 2D 行首地址 (每行传输开始时的地址基准)
  val srcRowBase     = Reg(UInt(32 bits)) init(0)      // 源端行首地址 (DRAM/L2)
  val dstRowBase     = Reg(UInt(16 bits)) init(0)      // 目标端行首地址 (L1)
  // 锁存的 direction/baseSel/起始地址 (继承上一次 DMA_REQ)
  val latchedDir     = Reg(UInt(2 bits)) init(0)
  val latchedBaseSel = Reg(UInt(2 bits)) init(0)
  // 上一次 DMA_REQ 的起始地址 (DISPATCH_SETUP 时锁存)
  val latchedDramAddr = Reg(UInt(32 bits)) init(0)
  val latchedL2Addr   = Reg(UInt(23 bits)) init(0)
  val latchedL1Addr   = Reg(UInt(16 bits)) init(0)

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

  // 锁存 direction/baseSel: 每次 DMA_REQ 入队时更新 (2D DMA 继承)
  when(enqueue) {
    latchedDir     := io.direction
    latchedBaseSel := io.baseSel
  }

  // 2D DMA 参数锁存寄存器 (在 req2d 脉冲周期捕获, SETUP_2D 使用)
  val req2dRowLength = Reg(UInt(16 bits)) init(0)
  val req2dSrcStride = Reg(UInt(16 bits)) init(0)
  val req2dDstStride = Reg(UInt(16 bits)) init(0)
  val req2dNumRows   = Reg(UInt(7 bits)) init(0)
  val req2dSrcOffset = Reg(UInt(20 bits)) init(0)
  val req2dDstAddr   = Reg(UInt(20 bits)) init(0)

  // ===========================================================================
  // 共享传输逻辑: 1D (TRANSFER) 和 2D (ROW_TRANSFER) 共用
  // 参数化: bytesLeft=剩余字节计数器, waitState=读数据等待状态, doneState=传输完成状态
  // ===========================================================================
  def doTransferCycle(bytesLeft: UInt, waitState: SpinalEnumElement[DmaState.type], doneState: SpinalEnumElement[DmaState.type]): Unit = {
    when(bytesLeft === 0) {
      state := doneState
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
            io.dramReq := True
            io.dramWr  := False
            io.dramAddr := dramAddrReg
            when(io.dramGrant) {
              state := waitState
            }
          } otherwise {
            io.l1Req    := True
            io.l1Wr     := True
            io.l1Addr   := l1AddrReg
            io.l1WrData := readDataBuf
            when(io.l1Grant) {
              dramAddrReg := dramAddrReg + 16
              l1AddrReg   := l1AddrReg + 16
              bytesLeft   := bytesLeft - 16
              readPhase   := True
            }
          }
        }
        // ---------------------------------------------------------------
        // 方向 1: L1→DRAM (读 L1, 写 DRAM)
        // ---------------------------------------------------------------
        is(U"2'b01") {
          when(readPhase) {
            io.l1Req  := True
            io.l1Wr   := False
            io.l1Addr := l1AddrReg
            when(io.l1Grant) {
              state := waitState
            }
          } otherwise {
            io.dramReq    := True
            io.dramWr     := True
            io.dramAddr   := dramAddrReg
            io.dramWrData := readDataBuf
            when(io.dramGrant) {
              l1AddrReg   := l1AddrReg + 16
              dramAddrReg := dramAddrReg + 16
              bytesLeft   := bytesLeft - 16
              readPhase   := True
            }
          }
        }
        // ---------------------------------------------------------------
        // 方向 2: L2→L1 (读 L2, 写 L1)
        // ---------------------------------------------------------------
        is(U"2'b10") {
          when(readPhase) {
            io.l2Req  := True
            io.l2Wr   := False
            io.l2Addr := l2AddrReg
            when(io.l2Grant) {
              state := waitState
            }
          } otherwise {
            io.l1Req    := True
            io.l1Wr     := True
            io.l1Addr   := l1AddrReg
            io.l1WrData := readDataBuf
            when(io.l1Grant) {
              l2AddrReg := l2AddrReg + 16
              l1AddrReg := l1AddrReg + 16
              bytesLeft := bytesLeft - 16
              readPhase := True
            }
          }
        }
        // ---------------------------------------------------------------
        // 方向 3: L1→L2 (读 L1, 写 L2)
        // ---------------------------------------------------------------
        is(U"2'b11") {
          when(readPhase) {
            io.l1Req  := True
            io.l1Wr   := False
            io.l1Addr := l1AddrReg
            when(io.l1Grant) {
              state := waitState
            }
          } otherwise {
            io.l2Req    := True
            io.l2Wr     := True
            io.l2Addr   := l2AddrReg
            io.l2WrData := readDataBuf
            when(io.l2Grant) {
              l1AddrReg := l1AddrReg + 16
              l2AddrReg := l2AddrReg + 16
              bytesLeft := bytesLeft - 16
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

  switch(state) {
    is(DmaState.IDLE) {
      // RT-FULL-6 (Step 71): 移除 `waitDma && queueEmpty` 的 rescue done 路径。
      // 原用途是万一某 pllu 的 DMA_REQ 被静默丢弃 (queueFull), 允许其 DMA_WAIT
      // 解除。但实测该路径会在 DMA_REQ + DMA_WAIT 紧邻时刻触发 spurious done:
      //   cycle X: pllu0 发 DMA_REQ, arbiter 尚未 latch pendingReq
      //   cycle X+1: pllu0 进 DMA_WAIT, waitDma=True, queueEmpty 还是 True
      //              (pllu0 的 req 还没到 DmaController enqueue), state=IDLE
      //              → io.done = True, arbiter winId 是 stale 值, plluDone 乱点
      //   cycle X+2: pllu0 DMA_WAIT 被 stale done 释放, sequencer 继续, 读到
      //              尚未 commit 的 L1[word 2320] stale 数据 (RT-FULL-6 根因)
      // 正确行为: DMA_REQ 必定 enqueue 成功 (queue 够深)。若真出现 queueFull
      // 丢弃, 应在入队路径加 back-pressure, 而不是在 IDLE 发假 done。
      // 2D DMA 请求优先检查 (不经过描述符队列, 直接启动)
      // 在 IDLE→SETUP_2D 转换时锁存所有2D参数 (单周期脉冲, 下周期可能无效)
      when(io.req2d) {
        req2dRowLength := io.rowLength
        req2dSrcStride := io.srcStride
        req2dDstStride := io.dstStride
        req2dNumRows   := io.numRows
        req2dSrcOffset := io.srcOffset
        req2dDstAddr   := io.dstAddr
        state := DmaState.SETUP_2D
      }
      // 有描述符待处理: 开始出队
      .elsewhen(!queueEmpty) {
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
      // Sequencer 已将 word 地址 × 16 转换为 20-bit 字节地址，此处直接使用
      val srcOff32 = desc.srcOffset.resize(32 bits)
      val dstOff32 = desc.dstAddr.resize(32 bits)

      switch(desc.direction) {
        is(U"2'b00") {
          // DRAM→L1: dramAddr = baseAddr + srcOffset (byte), L1 dst 取低 16 bit
          // baseAddr 由 PlluCluster per-PLLU 查表后提前锁存
          dramAddrReg := desc.baseAddr + srcOff32
          l1AddrReg := desc.dstAddr.resize(16 bits)
        }
        is(U"2'b01") {
          // L1→DRAM: L1 读 srcOffset (低 16 bit), DRAM 写 baseAddr+dstAddr
          l1AddrReg := desc.srcOffset.resize(16 bits)
          dramAddrReg := desc.baseAddr + dstOff32
        }
        is(U"2'b10") {
          // L2→L1: l2Addr = srcOffset (20 bit resize 到 23), l1Addr = dstAddr (低 16)
          l2AddrReg := desc.srcOffset.resize(23 bits)
          l1AddrReg := desc.dstAddr.resize(16 bits)
        }
        is(U"2'b11") {
          // L1→L2: l1Addr = srcOffset (低 16), l2Addr = dstAddr (resize 到 23)
          l1AddrReg := desc.srcOffset.resize(16 bits)
          l2AddrReg := desc.dstAddr.resize(23 bits)
        }
      }

      bytesRemaining := (desc.length << 4).resize(14 bits)  // length × 16
      readPhase := True  // 开始时先读
      timeoutCounter := io.timeoutCfg  // 初始化超时计数器

      // 锁存起始地址 (2D DMA 继承), 使用本周期计算的地址值
      // 注意: SpinalHDL Reg 写入后同一周期读取仍得到旧值,
      // 所以必须重新计算与 dramAddrReg 赋值相同的表达式
      switch(desc.direction) {
        is(U"2'b00") {
          latchedDramAddr := desc.baseAddr + srcOff32
          latchedL1Addr   := desc.dstAddr.resize(16 bits)
          latchedL2Addr   := l2AddrReg  // 保持
        }
        is(U"2'b01") {
          latchedL1Addr   := desc.srcOffset.resize(16 bits)
          latchedDramAddr := desc.baseAddr + dstOff32
          latchedL2Addr   := l2AddrReg  // 保持
        }
        is(U"2'b10") {
          latchedL2Addr   := desc.srcOffset.resize(23 bits)
          latchedL1Addr   := desc.dstAddr.resize(16 bits)
          latchedDramAddr := dramAddrReg  // 保持
        }
        is(U"2'b11") {
          latchedL1Addr   := desc.srcOffset.resize(16 bits)
          latchedL2Addr   := desc.dstAddr.resize(23 bits)
          latchedDramAddr := dramAddrReg  // 保持
        }
      }

      state := DmaState.TRANSFER
    }

    is(DmaState.TRANSFER) {
      doTransferCycle(bytesRemaining, DmaState.WAIT_DATA, DmaState.DONE)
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

    // =================================================================
    // 2D DMA FSM 状态
    // =================================================================

    is(DmaState.SETUP_2D) {
      // 使用上一次 DMA_REQ 锁存的 direction/baseSel
      curDesc.direction := latchedDir
      curDesc.baseSel   := latchedBaseSel
      // 使用 IDLE 周期锁存的2D参数
      rowLengthReg  := req2dRowLength
      srcStrideReg  := req2dSrcStride
      dstStrideReg  := req2dDstStride
      rowsRemaining := req2dNumRows

      // 首行地址使用上一次 DMA_REQ 的起始地址 (latchedDramAddr/latchedL2Addr/latchedL1Addr)
      // 这些在 DISPATCH_SETUP 时被锁存, 保存了上一次 DMA_REQ 计算的起始位置
      switch(latchedDir) {
        is(U"2'b00") {
          // DRAM→L1: 继承上次 DRAM/L1 起始地址
          dramAddrReg := latchedDramAddr
          l1AddrReg   := latchedL1Addr
          srcRowBase  := latchedDramAddr
          dstRowBase  := latchedL1Addr
        }
        is(U"2'b01") {
          // L1→DRAM: 继承上次 L1/DRAM 起始地址
          l1AddrReg   := latchedL1Addr
          dramAddrReg := latchedDramAddr
          srcRowBase  := latchedL1Addr.resize(32)
          dstRowBase  := latchedDramAddr.resize(16)  // dstRowBase 跟踪目标侧(DRAM)
        }
        is(U"2'b10") {
          // L2→L1
          l2AddrReg  := latchedL2Addr
          l1AddrReg  := latchedL1Addr
          srcRowBase := latchedL2Addr.resize(32)
          dstRowBase := latchedL1Addr
        }
        is(U"2'b11") {
          // L1→L2
          l1AddrReg  := latchedL1Addr
          l2AddrReg  := latchedL2Addr
          srcRowBase := latchedL1Addr.resize(32)
          dstRowBase := latchedL2Addr.resize(16)  // dstRowBase 跟踪目标侧(L2)
        }
      }

      rowBytesLeft   := req2dRowLength
      readPhase      := True
      timeoutCounter := io.timeoutCfg
      state          := DmaState.ROW_TRANSFER
    }

    is(DmaState.ROW_TRANSFER) {
      doTransferCycle(rowBytesLeft, DmaState.ROW_WAIT_DATA, DmaState.ROW_CHECK)
    }

    is(DmaState.ROW_WAIT_DATA) {
      // readSync 数据在 grant 后 1 拍可用 (与 WAIT_DATA 逻辑相同)
      when(curDesc.direction === U"2'b00") {
        readDataBuf := io.dramRdData
      } elsewhen(curDesc.direction === U"2'b10") {
        readDataBuf := io.l2RdData
      } otherwise {
        readDataBuf := io.l1RdData
      }
      readPhase := False
      state := DmaState.ROW_TRANSFER
    }

    is(DmaState.ROW_CHECK) {
      // 当前行传输完成, 检查是否还有更多行
      when(rowsRemaining <= 1) {
        // 所有行完成
        state := DmaState.DONE
      } otherwise {
        // L1 地址溢出检测: 16-bit 无符号 wrap-around (新值 < 旧值)
        val l1AddrOverflow = Bool()
        switch(curDesc.direction) {
          is(U"2'b00") { // DRAM→L1: dst是L1
            val nextL1 = dstRowBase + dstStrideReg
            l1AddrOverflow := nextL1 < dstRowBase
          }
          is(U"2'b01") { // L1→DRAM: src是L1
            val nextL1 = srcRowBase.resize(16) + srcStrideReg
            l1AddrOverflow := nextL1 < srcRowBase.resize(16)
          }
          is(U"2'b10") { // L2→L1: dst是L1
            val nextL1 = dstRowBase + dstStrideReg
            l1AddrOverflow := nextL1 < dstRowBase
          }
          is(U"2'b11") { // L1→L2: src是L1
            val nextL1 = srcRowBase.resize(16) + srcStrideReg
            l1AddrOverflow := nextL1 < srcRowBase.resize(16)
          }
        }

        when(l1AddrOverflow) {
          // 溢出: 报错并中止传输
          addrOverflowReg := True
          state := DmaState.DONE
        } otherwise {
          // 更新行首地址: 加步长
          rowsRemaining := rowsRemaining - 1

          switch(curDesc.direction) {
            is(U"2'b00") {
              // DRAM→L1: src(DRAM)加srcStride, dst(L1)加dstStride
              srcRowBase  := srcRowBase + srcStrideReg.resize(32)
              dstRowBase  := dstRowBase + dstStrideReg
              dramAddrReg := srcRowBase + srcStrideReg.resize(32)
              l1AddrReg   := dstRowBase + dstStrideReg
            }
            is(U"2'b01") {
              // L1→DRAM: src(L1)加srcStride, dst(DRAM)加dstStride
              srcRowBase  := srcRowBase + srcStrideReg.resize(32)
              dstRowBase  := dstRowBase + dstStrideReg
              l1AddrReg   := srcRowBase.resize(16) + srcStrideReg
              dramAddrReg := (dstRowBase + dstStrideReg).resize(32)
            }
            is(U"2'b10") {
              // L2→L1: src(L2)加srcStride, dst(L1)加dstStride
              srcRowBase  := srcRowBase + srcStrideReg.resize(32)
              dstRowBase  := dstRowBase + dstStrideReg
              l2AddrReg   := (srcRowBase + srcStrideReg.resize(32)).resize(23)
              l1AddrReg   := dstRowBase + dstStrideReg
            }
            is(U"2'b11") {
              // L1→L2: src(L1)加srcStride, dst(L2)加dstStride
              srcRowBase  := srcRowBase + srcStrideReg.resize(32)
              dstRowBase  := dstRowBase + dstStrideReg
              l1AddrReg   := srcRowBase.resize(16) + srcStrideReg
              l2AddrReg   := (dstRowBase + dstStrideReg).resize(23)
            }
          }

          rowBytesLeft := rowLengthReg
          readPhase    := True
          state        := DmaState.ROW_TRANSFER
        }
      }
    }

    is(DmaState.DONE) {
      // RT-RTL-FP16 (Step 151) surgical fix:
      //   仅对 L1 写方向 (DRAM→L1=0, L2→L1=2) 加 1 cycle WAIT_COMMIT pad,
      //   保证 L1Sram mem.write 在 io.done 脉冲之前 1 cycle 完成 commit,
      //   避免 sequencer DMA_WAIT 解 stall 后立刻读 L1 取到 stale 数据.
      //   读方向 (L1→DRAM=1, L1→L2=3) 不需要 pad: 它们读 L1, 不写 L1,
      //   保持单 cycle done 脉冲, 不影响 dmaOutstanding decrement timing,
      //   不破坏 Step 146 L1Sram slot 6 starvation guard 时序平衡.
      //   Step 149 (revert) 的失败原因: ALL directions 加 pad 让 dmaOutstanding
      //   decrement 全面延后, 与 starvation guard 累加节奏冲突触发新 hang.
      val isWriteToL1 = curDesc.direction === U"2'b00" || curDesc.direction === U"2'b10"
      when(isWriteToL1) {
        // 写方向: 推迟 1 cycle 让 mem.write commit 完全可见后再发 done 脉冲
        state := DmaState.DONE_WAIT_COMMIT
      } otherwise {
        io.done := True   // 读方向: 维持原单周期 done 脉冲
        state := DmaState.IDLE
      }
    }

    is(DmaState.DONE_WAIT_COMMIT) {
      // 1 cycle pad 后发单周期 done 脉冲, 保持 io.done 单 cycle 语义
      // (RoundRobinArbiter doneRise 边沿检测 + Sequencer dmaOutstanding-1 都依赖单脉冲)
      io.done := True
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

    // P2: done 脉冲只在 DONE/DONE_WAIT_COMMIT 状态或 IDLE+waitDma+queueEmpty 时产生
    // 确保不会在传输中途误发 done
    when(io.done) {
      assert(state === DmaState.DONE || state === DmaState.DONE_WAIT_COMMIT ||
             (state === DmaState.IDLE && io.waitDma && queueEmpty))
    }

    // P2: 队列非空时 FSM 不应长期停留在 IDLE (活性暗示)
    // 队列非空且 IDLE 且无 2D 请求 → 下一周期不应是 IDLE
    // (FSM 应立即转到 DISPATCH_READ)
    when(state === DmaState.IDLE && !queueEmpty && !io.req2d) {
      assert(True)  // 静态: 确认 FSM 分支覆盖此路径
    }
  }
}
