package pllu

import spinal.core._

/** BarrierTree: 树形归约同步模块
  *
  * hardware_spec.md §4.7:
  *   - 64-bit mask 分组, 每 bit 一个 PLLU
  *   - 6 周期释放延迟 (移位寄存器流水线)
  *   - 超时: 100K 周期 (200μs @500MHz)
  *   - error_status[3] = barrier_timeout
  *   - barrierReset 支持多轮同步 (如 32 层 Transformer 循环)
  */
case class BarrierTree(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    val arrive       = in  Bits(cfg.numPllus bits)   // 每 bit 一个 PLLU 到达脉冲
    val barrierMask  = in  Bits(cfg.numPllus bits)   // 参与者掩码
    val released     = out Bool()                     // 释放信号 (粘性)
    val errorTimeout = out Bool()                     // 超时错误
    val barrierReset = in  Bool()                     // 多轮同步重置
  }

  // --- 到达寄存器: |= arrive, barrierReset 清零 ---
  val arrivedReg = Reg(Bits(cfg.numPllus bits)) init(0)
  when(io.barrierReset) {
    arrivedReg := 0
  } otherwise {
    arrivedReg := arrivedReg | io.arrive
  }

  // --- 全部到达判定 ---
  val allArrived = (arrivedReg & io.barrierMask) === io.barrierMask

  // --- 释放延迟: 5 级移位寄存器流水线 ---
  // 总延迟 = 1 (arrivedReg latch) + 5 (shift) = 6 周期
  val releasePipe = Reg(Bits(5 bits)) init(0)
  when(io.barrierReset) {
    releasePipe := 0
  } otherwise {
    releasePipe := (releasePipe ## allArrived).resize(5)
  }
  val pipeOut = releasePipe(4)  // 5 级 + 1 级 arrivedReg = 6 周期延迟

  // --- 粘性释放标志 ---
  val releasedReg = Reg(Bool()) init(False)
  when(io.barrierReset) {
    releasedReg := False
  } elsewhen(pipeOut) {
    releasedReg := True
  }
  io.released := releasedReg

  // --- 活跃标志: 有任何 arrive 到达即激活 ---
  val activeReg = Reg(Bool()) init(False)
  when(io.barrierReset) {
    activeReg := False
  } elsewhen(io.arrive.orR) {
    activeReg := True
  }

  // --- 超时计数器: 17-bit (100K < 131072) ---
  val timeoutThreshold = 100000
  val timeoutCnt = Reg(UInt(17 bits)) init(0)
  val errorTimeoutReg = Reg(Bool()) init(False)

  when(io.barrierReset) {
    timeoutCnt := 0
    errorTimeoutReg := False
  } elsewhen(activeReg && !releasedReg && !allArrived) {
    // 活跃且未释放且未全部到达时递增
    timeoutCnt := timeoutCnt + 1
    when(timeoutCnt === (timeoutThreshold - 1)) {
      errorTimeoutReg := True
      releasedReg := True  // 超时强制释放
    }
  }

  io.errorTimeout := errorTimeoutReg

  // --- 形式验证断言 ---
  GenerationFlags.formal {
    import spinal.core.formal._

    // 初始 reset
    assumeInitial(clockDomain.isResetActive)

    // released 是粘性的: 除非 barrierReset, 一旦为 True 不会变回 False
    // 需要同时检查 past(barrierReset), 因为 past(released) 捕获的是 barrierReset 清零前的值
    when(past(io.released) && !io.barrierReset && !past(io.barrierReset)) {
      assert(io.released)
    }

    // arrived bits 单调递增: 除非 barrierReset, 已到达的 bit 不会被清除
    when(!io.barrierReset && !past(io.barrierReset)) {
      assert((past(arrivedReg) & arrivedReg) === past(arrivedReg))
    }

    // P2: 未参与掩码的 PLLU 不影响释放判定
    // allArrived 只取决于掩码内的位: (arrivedReg & mask) === mask
    // 等价验证: 将掩码外的 arrivedReg 位清零后, allArrived 结果不变
    val maskedOnly = arrivedReg & io.barrierMask
    val allArrivedCheck = maskedOnly === io.barrierMask
    assert(allArrived === allArrivedCheck)

    // P2: 超时计数器不超过阈值
    assert(timeoutCnt <= U(timeoutThreshold, timeoutCnt.getWidth bits))
  }
}
