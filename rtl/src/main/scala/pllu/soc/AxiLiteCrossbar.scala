package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axilite._

/** AXI-Lite 1主多从 Crossbar 基类
  *
  * 手写地址解码器，每次只允许一个outstanding事务。
  * 子类只需定义 IO、从机列表和地址解码逻辑，然后调用 buildCrossbar()。
  *
  * 写通道: IDLE → 接受AW+W → 解码 → 路由到从机 → WAIT_B → 回传B
  * 读通道: IDLE → 接受AR → 解码 → 路由到从机 → WAIT_R → 回传R
  * 错误响应: 地址不匹配返回 DECERR (resp=3)
  */
abstract class AxiLiteCrossbar extends Component {
  val axiConfig = AxiLite4Config(addressWidth = 32, dataWidth = 32)

  /** 从机数量 */
  def numSlaves: Int

  /** 主侧 AXI-Lite 端口 (slave 方向, 接收请求) */
  def mstPort: AxiLite4

  /** 从机端口列表 (master 方向, 转发请求) */
  def slaveList: Seq[AxiLite4]

  /** 地址解码: 返回 0..(numSlaves-1) = 对应从机, numSlaves = DECERR */
  def decodeAddr(addr: UInt): UInt

  /** 构建 crossbar 逻辑 — 子类在定义完 IO 后调用 */
  def buildCrossbar(): Unit = {
    val selBits = log2Up(numSlaves + 1)
    val mst = mstPort

    // =====================================================================
    // 写通道状态机
    // =====================================================================
    val wIdle   = Reg(Bool()) init(True)
    val wWaitB  = Reg(Bool()) init(False)
    val wSelReg = Reg(UInt(selBits bits)) init(0)
    val wDecerr = Reg(Bool()) init(False)

    val awAddrReg = Reg(UInt(32 bits)) init(0)
    val wDataReg  = Reg(Bits(32 bits)) init(0)
    val wStrbReg  = Reg(Bits(4 bits))  init(0)
    val awGot     = Reg(Bool()) init(False)
    val wGot      = Reg(Bool()) init(False)

    mst.aw.ready := wIdle
    mst.w.ready  := wIdle

    when(wIdle) {
      when(mst.aw.valid) {
        awAddrReg := mst.aw.payload.addr
        awGot     := True
      }
      when(mst.w.valid) {
        wDataReg := mst.w.payload.data
        wStrbReg := mst.w.payload.strb
        wGot     := True
      }
    }

    val awAvail  = awGot || (wIdle && mst.aw.valid)
    val wAvail   = wGot  || (wIdle && mst.w.valid)
    val doWrite  = wIdle && awAvail && wAvail

    val wEffAddr = Mux(awGot, awAddrReg, mst.aw.payload.addr)
    val wEffData = Mux(wGot,  wDataReg,  mst.w.payload.data)
    val wEffStrb = Mux(wGot,  wStrbReg,  mst.w.payload.strb)
    val wSel     = decodeAddr(wEffAddr)

    when(doWrite) {
      wSelReg := wSel
      wDecerr := (wSel === U(numSlaves, selBits bits))
      wIdle   := False
      wWaitB  := True
      awGot   := False
      wGot    := False
    }

    // 从机写通道路由
    for ((sl, idx) <- slaveList.zipWithIndex) {
      sl.aw.valid        := doWrite && (wSel === U(idx, selBits bits))
      sl.aw.payload.addr := wEffAddr
      sl.aw.payload.prot := 0

      sl.w.valid        := doWrite && (wSel === U(idx, selBits bits))
      sl.w.payload.data := wEffData
      sl.w.payload.strb := wEffStrb

      sl.b.ready := wWaitB && (wSelReg === U(idx, selBits bits))
    }

    // B 响应 mux
    val slBValid = Bool()
    slBValid := False
    val slBResp = Bits(2 bits)
    slBResp := 0
    for ((sl, idx) <- slaveList.zipWithIndex) {
      when(wSelReg === U(idx, selBits bits)) {
        slBValid := sl.b.valid
        slBResp  := sl.b.payload.resp
      }
    }

    mst.b.valid        := wWaitB && (wDecerr || slBValid)
    mst.b.payload.resp := Mux(wDecerr, B"2'b11", slBResp)

    when(wWaitB && mst.b.ready && (wDecerr || slBValid)) {
      wWaitB := False
      wIdle  := True
    }

    // =====================================================================
    // 读通道状态机
    // =====================================================================
    val rIdle   = Reg(Bool()) init(True)
    val rSelReg = Reg(UInt(selBits bits)) init(0)
    val rDecerr = Reg(Bool()) init(False)

    val arAddrReg = Reg(UInt(32 bits)) init(0)
    val arSent    = Reg(Bool()) init(False)

    mst.ar.ready := rIdle && !arSent

    when(rIdle && !arSent && mst.ar.valid) {
      val rSel = decodeAddr(mst.ar.payload.addr)
      rSelReg   := rSel
      rDecerr   := (rSel === U(numSlaves, selBits bits))
      arAddrReg := mst.ar.payload.addr
      arSent    := True
      rIdle     := False
    }

    val arIncoming = rIdle && !arSent && mst.ar.valid
    val arSelNow   = decodeAddr(mst.ar.payload.addr)

    for ((sl, idx) <- slaveList.zipWithIndex) {
      sl.ar.valid        := arIncoming && (arSelNow === U(idx, selBits bits))
      sl.ar.payload.addr := mst.ar.payload.addr
      sl.ar.payload.prot := 0

      sl.r.ready := !rIdle && (rSelReg === U(idx, selBits bits)) && mst.r.ready
    }

    // R 响应 mux
    val slRValid = Bool()
    slRValid := False
    val slRData = Bits(32 bits)
    slRData := 0
    val slRResp = Bits(2 bits)
    slRResp := 0
    for ((sl, idx) <- slaveList.zipWithIndex) {
      when(rSelReg === U(idx, selBits bits)) {
        slRValid := sl.r.valid
        slRData  := sl.r.payload.data
        slRResp  := sl.r.payload.resp
      }
    }

    mst.r.valid        := !rIdle && (rDecerr || slRValid)
    mst.r.payload.data := Mux(rDecerr, B(0, 32 bits), slRData)
    mst.r.payload.resp := Mux(rDecerr, B"2'b11", slRResp)

    when(!rIdle && mst.r.ready && (rDecerr || slRValid)) {
      rIdle  := True
      arSent := False
    }

    // =====================================================================
    // 形式验证断言 (crossbar 通用不变量)
    // =====================================================================
    GenerationFlags.formal {
      import spinal.core.formal._
      assumeInitial(clockDomain.isResetActive)

      // 写通道状态互斥: wIdle 和 wWaitB 不能同时为 True
      assert(!(wIdle && wWaitB))

      // WAIT_B 状态: 最多一个从机 B.ready 被置位
      when(wWaitB) {
        val bReadyCount = slaveList.zipWithIndex.foldLeft(U(0, 2 bits)) { case (acc, (sl, _)) =>
          acc +^ sl.b.ready.asUInt(1 bits)
        }
        assert(bReadyCount <= 1)
      }

      // 读通道: rIdle 时 !arSent
      when(rIdle) {
        assert(!arSent)
      }

      // 写通道状态一致性: 非 IDLE 非 WAIT_B 不可能
      assert(wIdle || wWaitB)

      // 读通道状态一致性
      when(!rIdle) {
        assert(arSent)
      }
    }
  }
}
