package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axilite._

/** SD卡控制器 (SD CMD线协议, 48-bit命令帧)
  *
  * 寄存器映射 (AxiLite4, 8-bit地址, 32-bit数据):
  *   +0x000 SD_STATUS    (R)  — [0]=card_detect, [1]=busy, [2]=error
  *   +0x004 SD_CMD       (W)  — SD命令号(6-bit), 写入触发命令发送
  *   +0x008 SD_ARG       (RW) — 命令参数(32-bit)
  *   +0x00C SD_RESP      (R)  — 命令响应(32-bit)
  *   +0x010 SD_DATA_ADDR (RW) — 数据DMA地址
  *   +0x014 SD_DATA_LEN  (RW) — 数据长度(16-bit)
  *   +0x018 SD_DATA_CTRL (W)  — [0]=读, [1]=写
  *
  * SD CMD帧格式 (48-bit):
  *   [47]    = 0 (start bit)
  *   [46]    = 1 (transmission bit, host→card)
  *   [45:40] = cmd[5:0]
  *   [39:8]  = arg[31:0]
  *   [7:1]   = CRC7
  *   [0]     = 1 (end bit)
  *
  * 时钟分频:
  *   初始化阶段 400kHz (从125MHz: div=155)
  *   正常工作   25MHz  (从125MHz: div=2)
  */
case class SdController() extends Component {
  val io = new Bundle {
    val axi            = slave(AxiLite4(AxiLite4Config(addressWidth = 8, dataWidth = 32)))
    val sd_clk         = out Bool()
    val sd_cmd_out     = out Bool()
    val sd_cmd_in      = in  Bool()
    val sd_cmd_oe      = out Bool()    // CMD线输出使能
    val sd_dat_out     = out Bits(4 bits)
    val sd_dat_in      = in  Bits(4 bits)
    val sd_dat_oe      = out Bool()
    val sd_card_detect = in  Bool()
    val irq            = out Bool()
  }

  // ---------------------------------------------------------------------------
  // SD CLK分频器
  // ---------------------------------------------------------------------------
  // 默认分频值155: 从125MHz分频到约400kHz (初始化时钟)
  val clkDiv   = Reg(UInt(8 bits)) init(155)
  val clkCnt   = Reg(UInt(8 bits)) init(0)
  val sdClkReg = RegInit(False)

  when(clkCnt === 0) {
    clkCnt   := clkDiv
    sdClkReg := !sdClkReg
  }.otherwise {
    clkCnt := clkCnt - 1
  }
  io.sd_clk := sdClkReg

  // ---------------------------------------------------------------------------
  // 配置与状态寄存器
  // ---------------------------------------------------------------------------
  val cmdReg   = Reg(UInt(6 bits)) init(0)   // SD命令号(6-bit)
  val argReg   = Reg(Bits(32 bits)) init(0)  // 命令参数
  val respReg  = Reg(Bits(32 bits)) init(0)  // 命令响应
  val dataAddr = Reg(UInt(32 bits)) init(0)  // 数据DMA地址
  val dataLen  = Reg(UInt(16 bits)) init(0)  // 数据长度
  val dataCtrl = Reg(Bits(2 bits)) init(0)   // [0]=读, [1]=写
  val busy     = RegInit(False)              // 命令发送中
  val complete = RegInit(False)              // 命令发送完成(→irq)
  val errorReg = RegInit(False)              // 错误标志

  // ---------------------------------------------------------------------------
  // CRC7计算函数 (7-bit CRC, 多项式 x^7+x^3+1 = 0x89)
  // ---------------------------------------------------------------------------
  def crc7(data: Bits, len: Int): Bits = {
    // 计算 data[len-1:0] 的CRC7, 返回7-bit结果
    // 静态计算: 逐bit展开
    var crc = B(0, 7 bits)
    for (i <- (0 until len).reverse) {
      val bit  = data(i)
      val inv  = bit ^ crc(6)
      val next = Bits(7 bits)
      next(6) := crc(5)
      next(5) := crc(4)
      next(4) := crc(3)
      next(3) := crc(2) ^ inv  // x^3
      next(2) := crc(1)
      next(1) := crc(0)
      next(0) := inv
      crc = next
    }
    crc
  }

  // ---------------------------------------------------------------------------
  // CMD发送FSM — 48-bit帧逐bit移位输出
  // ---------------------------------------------------------------------------
  val cmdShift  = Reg(Bits(48 bits)) init(0)
  val cmdBitCnt = Reg(UInt(6 bits)) init(0)   // 剩余bit数(0=空闲)

  val cmdSending = (cmdBitCnt =/= 0)

  // sdClkReg上升沿检测: 当sdClkReg从0变1时发送下一bit
  val sdClkPrev = RegNext(sdClkReg) init(False)
  val sdClkRise = sdClkReg && !sdClkPrev

  when(cmdSending && sdClkRise) {
    cmdShift  := cmdShift(46 downto 0) ## B"1"
    cmdBitCnt := cmdBitCnt - 1
    when(cmdBitCnt === 1) {
      complete := True
      busy     := False
    }
  }

  io.sd_cmd_out := Mux(cmdSending, cmdShift(47), True)  // 空闲时CMD线保持高
  io.sd_cmd_oe  := cmdSending
  io.sd_dat_out := 0
  io.sd_dat_oe  := False

  // ---------------------------------------------------------------------------
  // AXI Lite寄存器工厂
  // ---------------------------------------------------------------------------
  val factory = new AxiLite4SlaveFactory(io.axi)

  // SD_STATUS (0x000, RO): [0]=card_detect, [1]=busy, [2]=error
  val statusBits = Bits(32 bits)
  statusBits := B(0, 29 bits) ## errorReg.asBits ## busy.asBits ## io.sd_card_detect.asBits
  factory.read(statusBits, 0x000)

  // SD_ARG (0x008, RW)
  factory.readAndWrite(argReg, 0x008)

  // SD_RESP (0x00C, RO)
  factory.read(respReg, 0x00C)

  // SD_DATA_ADDR (0x010, RW)
  factory.readAndWrite(dataAddr, 0x010)

  // SD_DATA_LEN (0x014, RW)
  factory.readAndWrite(dataLen, 0x014)

  // ---------------------------------------------------------------------------
  // 写触发寄存器: SD_CMD(0x004) 和 SD_DATA_CTRL(0x018)
  // ---------------------------------------------------------------------------
  val axiWData   = io.axi.w.payload.data
  val axiWValid  = io.axi.w.valid
  val axiWReady  = io.axi.w.ready
  val axiAwAddr  = io.axi.aw.payload.addr
  val axiAwValid = io.axi.aw.valid
  val axiAwReady = io.axi.aw.ready

  def writeFireAt(addr: Int): Bool =
    axiWValid && axiWReady && axiAwValid && axiAwReady &&
      (axiAwAddr(7 downto 2) === U(addr >> 2))

  // 写SD_CMD (0x004): 触发命令发送
  when(writeFireAt(0x004) && !busy) {
    cmdReg   := axiWData(5 downto 0).asUInt
    complete := False
    errorReg := False

    // 构建48-bit命令帧
    val cmdVal  = axiWData(5 downto 0)
    val argVal  = argReg
    // 前40 bits: start(0) + transmission(1) + cmd(6) + arg(32) = 40 bits
    val frame40 = B"01" ## cmdVal ## argVal  // 40 bits
    val crcBits = crc7(frame40, 40)          // 7-bit CRC
    val fullCmd = frame40 ## crcBits ## B"1" // 48 bits

    cmdShift  := fullCmd
    cmdBitCnt := 48
    busy      := True
  }

  // 写SD_CMD读取 (0x004): 返回最后的命令号
  val cmdReadBits = Bits(32 bits)
  cmdReadBits := B(0, 26 bits) ## cmdReg.asBits
  factory.read(cmdReadBits, 0x004)

  // 写SD_DATA_CTRL (0x018): 触发数据传输(Sub4占位符)
  when(writeFireAt(0x018)) {
    dataCtrl := axiWData(1 downto 0)
  }

  // SD_DATA_CTRL读取 (0x018)
  val dataCtrlBits = Bits(32 bits)
  dataCtrlBits := B(0, 30 bits) ## dataCtrl
  factory.read(dataCtrlBits, 0x018)

  // ---------------------------------------------------------------------------
  // 中断输出
  // ---------------------------------------------------------------------------
  io.irq := complete
}
