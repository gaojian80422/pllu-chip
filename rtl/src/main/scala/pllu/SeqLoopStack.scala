package pllu

import spinal.core._

// 3级硬件循环栈
// 管理 LOOP_START/LOOP_END 的 PC 保存和计数器寄存器分配
case class SeqLoopStack(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    // 控制输入
    val push      = in  Bool()              // LOOP_START 触发
    val pop       = in  Bool()              // LOOP_END 计数器归零时出栈
    val decr      = in  Bool()              // LOOP_END 计数器>0时 (不出栈)
    val pushPc    = in  UInt(cfg.iramAddrWidth bits) // 循环起始PC (LOOP_START后一条指令)
    val pushCount = in  UInt(14 bits)       // 循环次数 (imm)
    // 状态输出
    val topPc     = out UInt(cfg.iramAddrWidth bits) // 栈顶PC
    val topReg    = out UInt(4 bits)        // 栈顶计数器寄存器号 (13/14/15)
    val depth     = out UInt(2 bits)        // 当前栈深 (0-3)
    val empty     = out Bool()              // depth == 0
    val overflow  = out Bool()              // 第4次push → error
    // 寄存器写回 (告诉Sequencer写寄存器文件)
    val regWen    = out Bool()              // 寄存器写使能
    val regAddr   = out UInt(4 bits)        // 寄存器地址
    val regData   = out UInt(16 bits)       // 寄存器数据 (循环次数或0)
  }

  // 栈条目：每条目存储 (pc, regIdx)
  // 计数器寄存器固定分配：栈深0→R13，栈深1→R14，栈深2→R15
  val REG_BASE = 13  // 计数器寄存器起始编号

  // 栈存储
  val stackPc  = Vec(Reg(UInt(cfg.iramAddrWidth bits)) init(0), 3)
  val stackReg = Vec(Reg(UInt(4 bits)) init(0), 3)

  // 栈深寄存器
  val depthReg = Reg(UInt(2 bits)) init(0)

  // 默认输出
  io.depth    := depthReg
  io.empty    := depthReg === 0
  io.overflow := False
  io.regWen   := False
  io.regAddr  := 0
  io.regData  := 0

  // 栈顶输出（组合逻辑）
  when(depthReg === 0) {
    io.topPc  := 0
    io.topReg := 0
  } elsewhen(depthReg === 1) {
    io.topPc  := stackPc(0)
    io.topReg := stackReg(0)
  } elsewhen(depthReg === 2) {
    io.topPc  := stackPc(1)
    io.topReg := stackReg(1)
  } otherwise {
    io.topPc  := stackPc(2)
    io.topReg := stackReg(2)
  }

  // 状态转移
  when(io.push) {
    when(depthReg >= 3) {
      // 溢出：第4次push时报overflow，不修改栈
      io.overflow := True
    } otherwise {
      // 正常入栈
      val newDepth = depthReg + 1
      // 分配计数器寄存器：栈位置depthReg → R13+depthReg
      val newReg = U(REG_BASE, 4 bits) + depthReg.resized
      // 写入栈条目
      switch(depthReg) {
        is(0) {
          stackPc(0)  := io.pushPc
          stackReg(0) := newReg
        }
        is(1) {
          stackPc(1)  := io.pushPc
          stackReg(1) := newReg
        }
        is(2) {
          stackPc(2)  := io.pushPc
          stackReg(2) := newReg
        }
      }
      depthReg    := newDepth
      // 写初始计数到计数器寄存器
      io.regWen   := True
      io.regAddr  := newReg
      io.regData  := io.pushCount.resized
    }
  } elsewhen(io.pop) {
    when(depthReg > 0) {
      val topRegIdx = io.topReg  // 栈顶寄存器号
      depthReg    := depthReg - 1
      // 出栈时写0到计数器寄存器
      io.regWen   := True
      io.regAddr  := topRegIdx
      io.regData  := 0
    }
  }
  // decr: 仅输出topReg给外部递减，栈内不修改计数（Sequencer负责递减寄存器）

  // 形式断言
  GenerationFlags.formal {
    import spinal.core.formal._
    assumeInitial(clockDomain.isResetActive)
    assert(depthReg <= 3)
    when(io.push && depthReg >= 3) {
      assert(io.overflow)
    }
  }
}
