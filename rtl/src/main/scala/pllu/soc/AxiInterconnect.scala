package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axilite._

/** AxiInterconnect — AXI Lite总线矩阵 (1主多从)
  *
  * 地址解码器：组合逻辑将主侧AW/AR地址映射到对应从机。
  * 每次只允许一个outstanding事务（简化实现）。
  *
  * 生产模式 (simMode=false) — 4个从机:
  *   slave0: 0x0000_0000 - 0x0001_7FFF (RiscvSram,  96KB)
  *   slave1: 0x2000_0000 - 0x207F_FFFF (L2Sram,      8MB)
  *   slave2: 0x4000_0000 - 0x7FFF_FFFF (DRAM,        1GB)
  *   slave3: 0x8000_0000 - 0x8FFF_FFFF (MMIO,      256MB)
  *
  * 仿真模式 (simMode=true) — 3个从机:
  *   slave0: 0x0000_0000 - 0x0000_03FF (1KB)
  *   slave1: 0x0000_1000 - 0x0000_13FF (1KB at 0x1000)
  *   slave2: 0x0000_2000 - 0x0000_23FF (1KB at 0x2000)
  *
  * 实现：手写地址解码器，无CrossbarFactory依赖。
  *   1. 地址解码 (组合逻辑): 主侧AW/AR地址 → 选择从机索引
  *   2. AW/W通道路由到选定从机，并暂存直到从机接受
  *   3. B通道从选定从机回传到主侧
  *   4. AR通道路由到选定从机
  *   5. R通道从选定从机回传到主侧
  *
  * 错误响应: 地址不匹配时返回DECERR (resp=3)
  *
  * 信号命名 (SpinalHDL生成, simMode=true, TOPLEVEL=AxiInterconnectSim):
  *   主侧 (从机方向, 主侧发出地址+数据):
  *     io_mst_aw_valid/ready/payload_addr[31:0]/payload_prot[2:0]
  *     io_mst_w_valid/ready/payload_data[31:0]/payload_strb[3:0]
  *     io_mst_b_valid/ready/payload_resp[1:0]
  *     io_mst_ar_valid/ready/payload_addr[31:0]/payload_prot[2:0]
  *     io_mst_r_valid/ready/payload_data[31:0]/payload_resp[1:0]
  *   从机0 (主机方向, 互联驱动):
  *     io_slv0_aw_valid/ready/payload_addr[31:0]/...
  *     (slv1, slv2 类似)
  */
case class AxiInterconnect(simMode: Boolean = false) extends Component {
  val axiConfig = AxiLite4Config(addressWidth = 32, dataWidth = 32)

  val numSlaves = if (simMode) 3 else 4

  val io = new Bundle {
    // mst: 从模块视角是slave（接收来自CPU的请求）
    val mst  = slave(AxiLite4(axiConfig))
    val slv0 = master(AxiLite4(axiConfig))
    val slv1 = master(AxiLite4(axiConfig))
    val slv2 = master(AxiLite4(axiConfig))
    val slv3 = if (!simMode) master(AxiLite4(axiConfig)) else null
  }

  // =========================================================================
  // 从机列表 (Scala级别，用于统一遍历)
  // =========================================================================
  val slaveList: Seq[AxiLite4] =
    Seq(io.slv0, io.slv1, io.slv2) ++ (if (!simMode) Seq(io.slv3) else Nil)

  // =========================================================================
  // 地址解码：组合逻辑判断地址属于哪个从机
  // =========================================================================
  def decodeAddr(addr: UInt): UInt = {
    val sel = UInt(log2Up(numSlaves + 1) bits)  // numSlaves = 无效地址
    if (simMode) {
      // simMode: 3个从机，小地址范围
      when(addr <= U"32'h000003FF") {
        sel := 0
      }.elsewhen(addr >= U"32'h00001000" && addr <= U"32'h000013FF") {
        sel := 1
      }.elsewhen(addr >= U"32'h00002000" && addr <= U"32'h000023FF") {
        sel := 2
      }.otherwise {
        sel := numSlaves  // 无匹配 → 错误响应
      }
    } else {
      // 生产模式: 4个从机
      when(addr <= U"32'h00017FFF") {
        sel := 0
      }.elsewhen(addr >= U"32'h20000000" && addr <= U"32'h207FFFFF") {
        sel := 1
      }.elsewhen(addr >= U"32'h40000000" && addr <= U"32'h7FFFFFFF") {
        sel := 2
      }.elsewhen(addr >= U"32'h80000000" && addr <= U"32'h8FFFFFFF") {
        sel := 3
      }.otherwise {
        sel := numSlaves  // 无匹配 → 错误响应
      }
    }
    sel
  }

  val selBits = log2Up(numSlaves + 1)

  // =========================================================================
  // 写通道状态机
  //   IDLE: 等待AW+W同时到达 → 锁存地址/数据，路由到从机，进入 WAIT_B 状态
  //   WAIT_B: 等待选中从机返回B响应 → 转发给主侧，返回 IDLE
  //   DECERR: 地址无效直接返回DECERR → 返回 IDLE
  // =========================================================================
  val wIdle   = Reg(Bool()) init(True)
  val wWaitB  = Reg(Bool()) init(False)
  val wSelReg = Reg(UInt(selBits bits)) init(0)
  val wDecerr = Reg(Bool()) init(False)

  // 写地址/数据暂存（IDLE时接受AW和W可以乱序到达）
  val awAddrReg = Reg(UInt(32 bits)) init(0)
  val wDataReg  = Reg(Bits(32 bits)) init(0)
  val wStrbReg  = Reg(Bits(4 bits))  init(0)
  val awGot     = Reg(Bool()) init(False)
  val wGot      = Reg(Bool()) init(False)

  // AW/W ready 仅在 IDLE 状态接受
  io.mst.aw.ready := wIdle
  io.mst.w.ready  := wIdle

  when(wIdle) {
    when(io.mst.aw.valid) {
      awAddrReg := io.mst.aw.payload.addr
      awGot     := True
    }
    when(io.mst.w.valid) {
      wDataReg := io.mst.w.payload.data
      wStrbReg := io.mst.w.payload.strb
      wGot     := True
    }
  }

  val awAvail  = awGot || (wIdle && io.mst.aw.valid)
  val wAvail   = wGot  || (wIdle && io.mst.w.valid)
  val doWrite  = wIdle && awAvail && wAvail

  // 本次写事务使用的地址/数据
  val wEffAddr = Mux(awGot, awAddrReg, io.mst.aw.payload.addr)
  val wEffData = Mux(wGot,  wDataReg,  io.mst.w.payload.data)
  val wEffStrb = Mux(wGot,  wStrbReg,  io.mst.w.payload.strb)
  val wSel     = decodeAddr(wEffAddr)

  // 触发写事务：解码 → 进入等待B状态
  when(doWrite) {
    wSelReg := wSel
    wDecerr := (wSel === U(numSlaves, selBits bits))
    wIdle   := False
    wWaitB  := True
    awGot   := False
    wGot    := False
  }

  // =========================================================================
  // 从机写通道 (AW/W 在 doWrite 时脉冲一拍)
  // =========================================================================
  for ((sl, idx) <- slaveList.zipWithIndex) {
    sl.aw.valid        := doWrite && (wSel === U(idx, selBits bits))
    sl.aw.payload.addr := wEffAddr
    sl.aw.payload.prot := 0

    sl.w.valid        := doWrite && (wSel === U(idx, selBits bits))
    sl.w.payload.data := wEffData
    sl.w.payload.strb := wEffStrb

    // B ready：在 WAIT_B 且选中该从机时接受
    sl.b.ready := wWaitB && (wSelReg === U(idx, selBits bits))
  }

  // 选中从机的 B valid/resp mux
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

  // 主侧 B 通道
  io.mst.b.valid        := wWaitB && (wDecerr || slBValid)
  io.mst.b.payload.resp := Mux(wDecerr, B"2'b11", slBResp)

  when(wWaitB && io.mst.b.ready && (wDecerr || slBValid)) {
    wWaitB := False
    wIdle  := True
  }

  // =========================================================================
  // 读通道状态机
  //   IDLE: 接受 AR → 解码地址 → 路由到从机(同拍)，进入 WAIT_R 状态
  //   WAIT_R: 等待从机 R 响应 → 转发给主侧，返回 IDLE
  // =========================================================================
  val rIdle   = Reg(Bool()) init(True)
  val rSelReg = Reg(UInt(selBits bits)) init(0)
  val rDecerr = Reg(Bool()) init(False)

  // 锁存AR地址（用于在下一拍仍然驱动从机 AR 信号，避免组合环路）
  val arAddrReg = Reg(UInt(32 bits)) init(0)
  val arSent    = Reg(Bool()) init(False)  // 已经向从机发送了AR

  io.mst.ar.ready := rIdle && !arSent

  when(rIdle && !arSent && io.mst.ar.valid) {
    val rSel = decodeAddr(io.mst.ar.payload.addr)
    rSelReg   := rSel
    rDecerr   := (rSel === U(numSlaves, selBits bits))
    arAddrReg := io.mst.ar.payload.addr
    arSent    := True
    rIdle     := False
  }

  // AR路由到从机：在接受AR的同一拍发出（组合逻辑）
  val arIncoming = rIdle && !arSent && io.mst.ar.valid
  val arSelNow   = decodeAddr(io.mst.ar.payload.addr)

  for ((sl, idx) <- slaveList.zipWithIndex) {
    sl.ar.valid        := arIncoming && (arSelNow === U(idx, selBits bits))
    sl.ar.payload.addr := io.mst.ar.payload.addr
    sl.ar.payload.prot := 0

    // R ready：在等待R且选中该从机时接受
    sl.r.ready := !rIdle && (rSelReg === U(idx, selBits bits)) && io.mst.r.ready
  }

  // 选中从机的 R valid/data/resp mux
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

  // 主侧 R 通道
  io.mst.r.valid        := !rIdle && (rDecerr || slRValid)
  io.mst.r.payload.data := Mux(rDecerr, B(0, 32 bits), slRData)
  io.mst.r.payload.resp := Mux(rDecerr, B"2'b11", slRResp)

  when(!rIdle && io.mst.r.ready && (rDecerr || slRValid)) {
    rIdle  := True
    arSent := False
  }

  // =========================================================================
  // 形式验证断言
  // =========================================================================
  GenerationFlags.formal {
    import spinal.core.formal._
    assumeInitial(clockDomain.isResetActive)

    // 写通道状态互斥: wIdle 和 wWaitB 不能同时为 True
    assert(!(wIdle && wWaitB))

    // IDLE 状态: 没有从机 B 被 assert ready (wSelReg 无意义)
    // WAIT_B 状态: 恰好一个从机 B.ready 被置位
    when(wWaitB) {
      val bReadyCount = slaveList.zipWithIndex.foldLeft(U(0, 2 bits)) { case (acc, (sl, idx)) =>
        acc +^ sl.b.ready.asUInt(1 bits)
      }
      assert(bReadyCount <= 1)
    }

    // 读通道: rIdle 时 !arSent (不能在 IDLE 且已发AR)
    // 非 rIdle 时 arSent 已锁存
    when(rIdle) {
      assert(!arSent)
    }

    // 写通道状态一致性: 非 IDLE 非 WAIT_B 不可能出现
    assert(wIdle || wWaitB)

    // 读通道状态一致性: arSent 只在 !rIdle 时为 True（通过 rIdle && !arSent 入口）
    // 等价上面的 when(rIdle) assert(!arSent)，再加反向
    when(!rIdle) {
      assert(arSent)
    }
  }
}
