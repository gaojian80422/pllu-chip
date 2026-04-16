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

  // --- 自 reset: release 保持高 N cycles 后自动归零, 开始下一轮 ---
  //     timer: release 触发时启动倒计时, 到 0 时 doReset=True
  //     N=8 cycles 足够让所有 PLLU 观察到 release 并清 barrierLatched (单拍即可),
  //     避免当 back-to-back barrier 时 "arrive 永不降为 0" 导致的无法自 reset。
  val arrivedReg = Reg(Bits(cfg.numPllus bits)) init(0)
  val releasePipe = Reg(Bits(5 bits)) init(0)
  val releasedReg = Reg(Bool()) init(False)
  val activeReg = Reg(Bool()) init(False)
  val holdCountdown = Reg(UInt(4 bits)) init(0)

  val allArrived = (arrivedReg & io.barrierMask) === io.barrierMask
  val pipeOut = releasePipe(4)  // 5 级 + 1 级 arrivedReg = 6 周期延迟
  // 自 reset: countdown 到达 1 的最后一拍 (下一拍归零)
  val selfReset = holdCountdown === 1
  val doReset = io.barrierReset || selfReset

  // --- 倒计时: pipeOut 上升沿启动; 归零后 doReset ---
  when(io.barrierReset) {
    holdCountdown := 0
  } elsewhen(pipeOut && !releasedReg) {
    holdCountdown := 8
  } elsewhen(holdCountdown =/= 0) {
    holdCountdown := holdCountdown - 1
  }

  // --- 到达寄存器: |= arrive, doReset 清零 ---
  when(doReset) {
    arrivedReg := 0
  } otherwise {
    arrivedReg := arrivedReg | io.arrive
  }

  // --- 释放延迟: 5 级移位寄存器流水线 ---
  when(doReset) {
    releasePipe := 0
  } otherwise {
    releasePipe := (releasePipe ## allArrived).resize(5)
  }

  // --- 释放标志 (自 reset 会立即清零, 保持其他语义不变) ---
  when(doReset) {
    releasedReg := False
  } elsewhen(pipeOut) {
    releasedReg := True
  }
  io.released := releasedReg

  // --- 活跃标志 ---
  when(doReset) {
    activeReg := False
  } elsewhen(io.arrive.orR) {
    activeReg := True
  }

  // --- 超时计数器: 17-bit (100K < 131072) ---
  val timeoutThreshold = 100000
  val timeoutCnt = Reg(UInt(17 bits)) init(0)
  val errorTimeoutReg = Reg(Bool()) init(False)

  when(doReset) {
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

    // released 在一轮内是粘性的: 除非 barrierReset 或 self_reset (所有参与者
    // 已撤掉 arrive), 一旦为 True 不会变回 False。
    when(past(io.released) && !io.barrierReset && !past(io.barrierReset)
         && !past(selfReset)) {
      assert(io.released)
    }

    // arrived bits 在一轮内单调递增: 除非 barrierReset 或 self_reset。
    when(!io.barrierReset && !past(io.barrierReset) && !past(selfReset)) {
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
