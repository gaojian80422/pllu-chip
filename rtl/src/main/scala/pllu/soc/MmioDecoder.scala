package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axilite._

/** MmioDecoder — MMIO区二级地址解码器
  *
  * 接收AxiInterconnect slave3的AXI Lite请求（地址空间0x8000_0000-0x8FFF_FFFF），
  * 根据addr[15:12]分发到10个外设从机。
  *
  * 地址映射（相对于0x8000_0000的偏移，按addr[15:12]选择）:
  *   page 0x0 → slv[0]  globalCtrl
  *   page 0x1-0x4 → slv[1]  plluDebug (64 PLLUs × 0x100 = 0x4000字节)
  *   page 0x5 → slv[2]  dmaCtrl
  *   page 0x6 → slv[3]  gbe
  *   page 0x7 → slv[4]  sd
  *   page 0x8 → slv[5]  spi
  *   page 0x9 → slv[6]  uart
  *   page 0xA → slv[7]  gpio
  *   page 0xB → slv[8]  intCtrl
  *   page 0xC → slv[9]  timer
  *   其他      → DECERR
  *
  * 实现：复用AxiInterconnect.scala的手写状态机模式。
  *   写通道: IDLE → 接受AW+W → 解码 → 路由到从机 → WAIT_B → 回传B
  *   读通道: IDLE → 接受AR → 解码 → 路由到从机 → WAIT_R → 回传R
  *   错误响应: 地址不匹配返回DECERR (resp=3)
  *
  * 信号命名 (SpinalHDL生成):
  *   主侧:
  *     io_mst_aw_valid/ready/payload_addr[31:0]/payload_prot[2:0]
  *     io_mst_w_valid/ready/payload_data[31:0]/payload_strb[3:0]
  *     io_mst_b_valid/ready/payload_resp[1:0]
  *     io_mst_ar_valid/ready/payload_addr[31:0]/payload_prot[2:0]
  *     io_mst_r_valid/ready/payload_data[31:0]/payload_resp[1:0]
  *   从机侧 (slv_0 ... slv_9):
  *     io_slv_0_aw_valid/ready/...  (依此类推)
  */
case class MmioDecoder() extends Component {
  val axiConfig = AxiLite4Config(addressWidth = 32, dataWidth = 32)

  val numSlaves = 10  // globalCtrl/plluDebug/dmaCtrl/gbe/sd/spi/uart/gpio/intCtrl/timer

  val io = new Bundle {
    // mst: 模块视角是slave（接收来自AxiInterconnect slave3的请求）
    val mst = slave(AxiLite4(axiConfig))
    // 10个外设从机
    val slv = Vec(master(AxiLite4(axiConfig)), numSlaves)
  }

  // =========================================================================
  // 地址解码：组合逻辑，根据addr[15:12]选择从机
  // 返回值: 0-9 = 对应从机, 10 = DECERR
  // =========================================================================
  def decodeAddr(addr: UInt): UInt = {
    val page = addr(15 downto 12)
    val sel  = UInt(4 bits)  // 10个从机 + 1个无效(10)，需要4 bits
    sel := 10  // 默认: 解码错误
    switch(page) {
      is(U(0x0)) { sel := 0 }  // globalCtrl
      is(U(0x1), U(0x2), U(0x3), U(0x4)) { sel := 1 }  // plluDebug
      is(U(0x5)) { sel := 2 }  // dmaCtrl
      is(U(0x6)) { sel := 3 }  // gbe
      is(U(0x7)) { sel := 4 }  // sd
      is(U(0x8)) { sel := 5 }  // spi
      is(U(0x9)) { sel := 6 }  // uart
      is(U(0xA)) { sel := 7 }  // gpio
      is(U(0xB)) { sel := 8 }  // intCtrl
      is(U(0xC)) { sel := 9 }  // timer
    }
    sel
  }

  val selBits = 4  // log2Up(numSlaves + 1) = log2Up(11) = 4

  // =========================================================================
  // 写通道状态机
  //   IDLE: 等待AW+W同时到达（或分别到达后暂存）→ 进入 WAIT_B 状态
  //   WAIT_B: 等待选中从机返回B响应 → 转发给主侧，返回 IDLE
  //   DECERR: 地址无效直接返回DECERR → 返回 IDLE
  // =========================================================================
  val wIdle   = Reg(Bool()) init(True)
  val wWaitB  = Reg(Bool()) init(False)
  val wSelReg = Reg(UInt(selBits bits)) init(0)
  val wDecerr = Reg(Bool()) init(False)

  // 写地址/数据暂存（IDLE时AW和W可以乱序到达）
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

  val awAvail = awGot || (wIdle && io.mst.aw.valid)
  val wAvail  = wGot  || (wIdle && io.mst.w.valid)
  val doWrite = wIdle && awAvail && wAvail

  // 本次写事务使用的有效地址/数据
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
  for ((sl, idx) <- io.slv.zipWithIndex) {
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
  for ((sl, idx) <- io.slv.zipWithIndex) {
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

  // 锁存AR地址
  val arAddrReg = Reg(UInt(32 bits)) init(0)
  val arSent    = Reg(Bool()) init(False)  // 已向从机发送AR

  io.mst.ar.ready := rIdle && !arSent

  when(rIdle && !arSent && io.mst.ar.valid) {
    val rSel = decodeAddr(io.mst.ar.payload.addr)
    rSelReg   := rSel
    rDecerr   := (rSel === U(numSlaves, selBits bits))
    arAddrReg := io.mst.ar.payload.addr
    arSent    := True
    rIdle     := False
  }

  // AR路由到从机：接受AR的同一拍发出（组合逻辑）
  val arIncoming = rIdle && !arSent && io.mst.ar.valid
  val arSelNow   = decodeAddr(io.mst.ar.payload.addr)

  for ((sl, idx) <- io.slv.zipWithIndex) {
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
  for ((sl, idx) <- io.slv.zipWithIndex) {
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
}
