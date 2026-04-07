package pllu

import spinal.core._

// 解码后的指令控制信号
case class DecodedInst(cfg: PlluConfig) extends Bundle {
  // 原始字段
  val opcode  = UInt(6 bits)
  val dst     = UInt(4 bits)   // inst[25:22]
  val src1    = UInt(4 bits)   // inst[21:18]
  val src2    = UInt(4 bits)   // inst[17:14]
  val imm     = UInt(14 bits)  // inst[13:0]
  val imm16   = UInt(16 bits)  // inst[21:6], LOAD_IMM16 专用

  // 通用控制
  val isNop        = Bool()
  val isHalt       = Bool()
  val isReserved   = Bool()

  // 寄存器写回控制
  val regWriteEn   = Bool()    // 需要写寄存器文件
  // regWriteSrc: 0=imm, 1=l1, 2=vec, 3=reg, 4=reduce_result, 5=pq
  // 6=alu (ADD_R/SUB_R/MUL_R/SHL_R/SHR_R/AND_R/OR_R/CMP_R)
  val regWriteSrc  = UInt(3 bits)

  // 数据移动
  val isLoadImm    = Bool()
  val isLoadL1     = Bool()
  val isStoreL1    = Bool()
  val isLoadL1R    = Bool()
  val isStoreL1R   = Bool()
  val isLoadImm16  = Bool()
  val isLoadL1V    = Bool()
  val isMove       = Bool()

  // 计算触发
  val isMacStart   = Bool()
  val isMacConfig  = Bool()
  val isVecOp      = Bool()
  val isLutExec    = Bool()
  val isReduceOp   = Bool()
  val isPqPush     = Bool()
  val isPqPop      = Bool()
  val isPqReset    = Bool()

  // 配置
  val isSetRoute   = Bool()
  val isSetLut     = Bool()
  val isSetPrec    = Bool()
  val isConfigMsg  = Bool()
  val isMacSetScale= Bool()

  // DMA
  val isDmaReq     = Bool()
  val isDmaReq2d   = Bool()
  val isSwapBuffer = Bool()
  val isDmaWait    = Bool()

  // 同步
  val isWaitDone   = Bool()
  val isWaitMsg    = Bool()
  val isBarrier    = Bool()
  val isSendMsg    = Bool()

  // 控制流
  val isLoopStart  = Bool()
  val isLoopEnd    = Bool()
  val isBranchIf   = Bool()
  val isBranch     = Bool()

  // 寄存器算术
  val isAddR       = Bool()
  val isSubR       = Bool()
  val isMulR       = Bool()
  val isShlR       = Bool()
  val isShrR       = Bool()
  val isAndR       = Bool()
  val isOrR        = Bool()
  val isCmpR       = Bool()

  // 子程序
  val isCall       = Bool()
  val isRet        = Bool()
  val isPush       = Bool()
  val isPop        = Bool()

  // L2直接访问
  val isL2LoadV    = Bool()
  val isL2StoreV   = Bool()

  // 聚合控制
  val isStall      = Bool()   // WAIT_DONE / WAIT_MSG / BARRIER / DMA_WAIT / L2_LOAD_V / L2_STORE_V
  val isBranchInst = Bool()   // BRANCH / BRANCH_IF
  val isAlu        = Bool()   // ADD_R ~ CMP_R
}

// 44条指令解码器：纯组合逻辑
case class SeqDecode(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    val inst    = in  Bits(32 bits)
    val decoded = out(DecodedInst(cfg))
  }

  // 指令字段提取
  val opcode = io.inst(31 downto 26).asUInt
  val dst    = io.inst(25 downto 22).asUInt
  val src1   = io.inst(21 downto 18).asUInt
  val src2   = io.inst(17 downto 14).asUInt
  val imm    = io.inst(13 downto  0).asUInt

  val d = io.decoded

  // 默认值：全部为False/0
  d.opcode       := opcode
  d.dst          := dst
  d.src1         := src1
  d.src2         := src2
  d.imm          := imm
  d.imm16        := io.inst(21 downto 6).asUInt

  d.isNop        := False
  d.isHalt       := False
  d.isReserved   := False
  d.regWriteEn   := False
  d.regWriteSrc  := 0

  d.isLoadImm    := False
  d.isLoadL1     := False
  d.isStoreL1    := False
  d.isLoadL1R    := False
  d.isStoreL1R   := False
  d.isLoadImm16  := False
  d.isLoadL1V    := False
  d.isMove       := False

  d.isMacStart   := False
  d.isMacConfig  := False
  d.isVecOp      := False
  d.isLutExec    := False
  d.isReduceOp   := False
  d.isPqPush     := False
  d.isPqPop      := False
  d.isPqReset    := False

  d.isSetRoute   := False
  d.isSetLut     := False
  d.isSetPrec    := False
  d.isConfigMsg  := False
  d.isMacSetScale:= False

  d.isDmaReq     := False
  d.isDmaReq2d   := False
  d.isSwapBuffer := False
  d.isDmaWait    := False

  d.isWaitDone   := False
  d.isWaitMsg    := False
  d.isBarrier    := False
  d.isSendMsg    := False

  d.isLoopStart  := False
  d.isLoopEnd    := False
  d.isBranchIf   := False
  d.isBranch     := False

  d.isAddR       := False
  d.isSubR       := False
  d.isMulR       := False
  d.isShlR       := False
  d.isShrR       := False
  d.isAndR       := False
  d.isOrR        := False
  d.isCmpR       := False

  d.isCall       := False
  d.isRet        := False
  d.isPush       := False
  d.isPop        := False

  d.isL2LoadV    := False
  d.isL2StoreV   := False

  d.isStall      := False
  d.isBranchInst := False
  d.isAlu        := False

  // regWriteSrc 枚举常量
  val SRC_IMM    = U(0, 3 bits)
  val SRC_L1     = U(1, 3 bits)
  val SRC_VEC    = U(2, 3 bits)
  val SRC_REG    = U(3, 3 bits)
  val SRC_REDUCE = U(4, 3 bits)
  val SRC_PQ     = U(5, 3 bits)
  val SRC_ALU    = U(6, 3 bits)
  val SRC_IMM16  = U(7, 3 bits)

  switch(opcode) {
    // === 数据移动 (0x00-0x05) ===
    is(0x00) {  // NOP
      d.isNop := True
    }
    is(0x01) {  // LOAD_IMM dst, imm
      d.isLoadImm   := True
      d.regWriteEn  := True
      d.regWriteSrc := SRC_IMM
    }
    is(0x02) {  // LOAD_L1 dst, src1, imm
      d.isLoadL1    := True
      d.regWriteEn  := True
      d.regWriteSrc := SRC_L1
    }
    is(0x03) {  // STORE_L1 src2, src1, imm
      d.isStoreL1   := True
    }
    is(0x04) {  // LOAD_L1_V dst, src1
      d.isLoadL1V   := True
      d.regWriteEn  := True
      d.regWriteSrc := SRC_VEC
    }
    is(0x05) {  // MOVE dst, src1
      d.isMove      := True
      d.regWriteEn  := True
      d.regWriteSrc := SRC_REG
    }

    // === L2直接访问 (0x06-0x07) ===
    is(0x06) {  // L2_LOAD_V dst, src1, imm
      d.isL2LoadV := True
      d.isStall   := True
    }
    is(0x07) {  // L2_STORE_V src2, src1, imm
      d.isL2StoreV := True
      d.isStall    := True
    }

    // === 计算触发 (0x08-0x0F) ===
    is(0x08) {  // MAC_START
      d.isMacStart  := True
    }
    is(0x09) {  // MAC_CONFIG
      d.isMacConfig := True
    }
    is(0x0A) {  // VEC_OP
      d.isVecOp     := True
    }
    is(0x0B) {  // LUT_EXEC
      d.isLutExec   := True
    }
    is(0x0C) {  // REDUCE_OP dst, src1, imm
      d.isReduceOp  := True
      d.regWriteEn  := True
      d.regWriteSrc := SRC_REDUCE
    }
    is(0x0D) {  // PQ_PUSH src1
      d.isPqPush    := True
    }
    is(0x0E) {  // PQ_POP dst
      d.isPqPop     := True
      d.regWriteEn  := True
      d.regWriteSrc := SRC_PQ
    }
    is(0x0F) {  // PQ_RESET imm
      d.isPqReset   := True
    }

    // === 配置 (0x10-0x14) ===
    is(0x10) {  // SET_ROUTE src1
      d.isSetRoute  := True
    }
    is(0x11) {  // SET_LUT src1, imm
      d.isSetLut    := True
    }
    is(0x12) {  // SET_PREC imm
      d.isSetPrec   := True
    }
    is(0x13) {  // CONFIG_MSG src1, imm
      d.isConfigMsg := True
    }
    is(0x14) {  // MAC_SET_SCALE src1
      d.isMacSetScale := True
    }
    is(0x15) {  // LOAD_L1_R dst, src1, src2
      d.isLoadL1R   := True
      d.regWriteEn  := True
      d.regWriteSrc := SRC_L1
    }
    is(0x16) {  // STORE_L1_R dst, src1, src2
      d.isStoreL1R  := True
    }
    is(0x17) {  // LOAD_IMM16 dst, imm16
      d.isLoadImm16 := True
      d.regWriteEn  := True
      d.regWriteSrc := SRC_IMM16
    }

    // === DMA (0x18-0x1B) ===
    is(0x18) {  // DMA_REQ src1, src2, imm
      d.isDmaReq    := True
    }
    is(0x19) {  // DMA_REQ_2D
      d.isDmaReq2d  := True
    }
    is(0x1A) {  // SWAP_BUFFER
      d.isSwapBuffer := True
    }
    is(0x1B) {  // DMA_WAIT
      d.isDmaWait   := True
      d.isStall     := True
    }

    // === 同步 (0x1C-0x1F) ===
    is(0x1C) {  // WAIT_DONE imm
      d.isWaitDone  := True
      d.isStall     := True
    }
    is(0x1D) {  // WAIT_MSG imm
      d.isWaitMsg   := True
      d.isStall     := True
    }
    is(0x1E) {  // BARRIER imm
      d.isBarrier   := True
      d.isStall     := True
    }
    is(0x1F) {  // SEND_MSG src1, src2, imm
      d.isSendMsg   := True
    }

    // === 控制流 (0x20-0x24) ===
    is(0x20) {  // LOOP_START imm
      d.isLoopStart := True
    }
    is(0x21) {  // LOOP_END
      d.isLoopEnd   := True
    }
    is(0x22) {  // BRANCH_IF src1, imm
      d.isBranchIf  := True
      d.isBranchInst := True
    }
    is(0x23) {  // BRANCH imm
      d.isBranch    := True
      d.isBranchInst := True
    }
    is(0x24) {  // HALT
      d.isHalt      := True
    }

    // === 子程序 (0x25-0x26) ===
    is(0x25) {  // CALL imm
      d.isCall       := True
      d.isBranchInst := True
    }
    is(0x26) {  // RET
      d.isRet        := True
      d.isBranchInst := True
    }
    is(0x27) {  // PUSH dst
      d.isPush       := True
    }

    // === 寄存器算术 (0x28-0x2F) ===
    is(0x28) {  // ADD_R dst, src1, src2
      d.isAddR      := True
      d.isAlu       := True
      d.regWriteEn  := True
      d.regWriteSrc := SRC_ALU
    }
    is(0x29) {  // SUB_R dst, src1, src2
      d.isSubR      := True
      d.isAlu       := True
      d.regWriteEn  := True
      d.regWriteSrc := SRC_ALU
    }
    is(0x2A) {  // MUL_R dst, src1, src2
      d.isMulR      := True
      d.isAlu       := True
      d.regWriteEn  := True
      d.regWriteSrc := SRC_ALU
    }
    is(0x2B) {  // SHL_R dst, src1, imm
      d.isShlR      := True
      d.isAlu       := True
      d.regWriteEn  := True
      d.regWriteSrc := SRC_ALU
    }
    is(0x2C) {  // SHR_R dst, src1, imm
      d.isShrR      := True
      d.isAlu       := True
      d.regWriteEn  := True
      d.regWriteSrc := SRC_ALU
    }
    is(0x2D) {  // AND_R dst, src1, src2
      d.isAndR      := True
      d.isAlu       := True
      d.regWriteEn  := True
      d.regWriteSrc := SRC_ALU
    }
    is(0x2E) {  // OR_R dst, src1, src2
      d.isOrR       := True
      d.isAlu       := True
      d.regWriteEn  := True
      d.regWriteSrc := SRC_ALU
    }
    is(0x2F) {  // CMP_R dst, src1, src2, imm
      d.isCmpR      := True
      d.isAlu       := True
      d.regWriteEn  := True
      d.regWriteSrc := SRC_ALU
    }

    // === Overlay + 栈 (0x30-0x31) ===
    is(0x31) {  // POP dst
      d.isPop       := True
      d.regWriteEn  := True
      d.regWriteSrc := SRC_L1
    }

    // 保留操作码：0x30, 0x32-0x3F
    default {
      d.isReserved  := True
      d.isHalt      := True  // 保留指令作为停机处理
    }
  }
}
