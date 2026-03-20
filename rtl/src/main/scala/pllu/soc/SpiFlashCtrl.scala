package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axilite._

/** SPI Flash控制器 (SPI Master, 单字节收发)
  *
  * 寄存器映射 (AxiLite4, 8-bit地址, 32-bit数据):
  *   +0x000 SPI_DATA     (RW) — 写=发送字节(触发传输), 读=最后接收字节
  *   +0x004 SPI_STATUS   (RO) — [0]=busy, [1]=rx_valid
  *   +0x008 SPI_CTRL     (RW) — [0]=cs_n, [1]=cpol, [2]=cpha
  *   +0x00C SPI_CLK_DIV  (RW) — SPI时钟分频器(16-bit), SPI_CLK = clk / (2*(CLK_DIV+1))
  *
  * 传输协议:
  *   - 写SPI_DATA → 立即启动8-bit SPI传输(MOSI输出, MISO同时输入)
  *   - busy=1传输中, rx_valid=1传输完成后置位
  *   - CS_N通过SPI_CTRL[0]手动控制(1=解除选择, 0=选中)
  *   - 支持CPOL(时钟极性)和CPHA(时钟相位): SPI_CTRL[1]=CPOL, SPI_CTRL[2]=CPHA
  *   - 无中断, 纯轮询
  *
  * CPOL/CPHA模式说明:
  *   Mode 0 (CPOL=0, CPHA=0): 空闲低, 上升沿采样, 下降沿移位
  *   Mode 1 (CPOL=0, CPHA=1): 空闲低, 下降沿采样, 上升沿移位
  *   Mode 2 (CPOL=1, CPHA=0): 空闲高, 下降沿采样, 上升沿移位
  *   Mode 3 (CPOL=1, CPHA=1): 空闲高, 上升沿采样, 下降沿移位
  */
case class SpiFlashCtrl() extends Component {
  val io = new Bundle {
    val axi      = slave(AxiLite4(AxiLite4Config(addressWidth = 8, dataWidth = 32)))
    val spi_clk  = out Bool()
    val spi_mosi = out Bool()
    val spi_miso = in  Bool()
    val spi_cs_n = out Bool()
  }

  // ---------------------------------------------------------------------------
  // 配置寄存器
  // ---------------------------------------------------------------------------
  val clkDiv  = Reg(UInt(16 bits)) init(10)    // SPI时钟分频器, 默认10
  val csReg   = RegInit(True)                  // cs_n 默认高(未选中)
  val cpolReg = RegInit(False)                 // 时钟极性
  val cphaReg = RegInit(False)                 // 时钟相位

  // ---------------------------------------------------------------------------
  // 传输状态寄存器
  // ---------------------------------------------------------------------------
  val txShift = Reg(Bits(8 bits)) init(0xFF)   // 发送移位寄存器
  val rxShift = Reg(Bits(8 bits)) init(0)      // 接收移位寄存器
  val rxData  = Reg(Bits(8 bits)) init(0)      // 接收完成后锁存结果
  val bitCnt  = Reg(UInt(4 bits)) init(0)      // 剩余bit计数(0=空闲)
  val rxValid = RegInit(False)                 // 接收有效标志
  val spiClk  = RegInit(False)                 // SPI时钟寄存器(未应用CPOL)
  val divCnt  = Reg(UInt(16 bits)) init(0)     // 分频计数器

  val busy = (bitCnt =/= 0)

  // ---------------------------------------------------------------------------
  // SPI时钟分频器
  // ---------------------------------------------------------------------------
  // divTick: 每 (clkDiv+1) 个时钟周期触发一次 → SPI CLK半周期
  val divTick = Bool()
  divTick := (divCnt === 0)

  when(busy) {
    when(divCnt === 0) {
      divCnt := clkDiv
    }.otherwise {
      divCnt := divCnt - 1
    }
  }.otherwise {
    divCnt := 0
  }

  // ---------------------------------------------------------------------------
  // SPI移位逻辑
  // ---------------------------------------------------------------------------
  // CPHA=0: 第一个边沿采样(即上升沿for CPOL=0), 第二个边沿移位
  // CPHA=1: 第一个边沿移位, 第二个边沿采样
  //
  // 实现: spiClk从0开始切换. 当spiClk=0→1(即当前spiClk=0, divTick时将变1): 上升沿事件
  //       当spiClk=1→0(即当前spiClk=1, divTick时将变0): 下降沿事件
  //
  // CPHA=0: 在上升沿(spiClk将变1)时采样MISO, 在下降沿时移出MOSI
  //         但初始: 传输开始时立即输出bit7(在第一个上升沿之前)
  // CPHA=1: 在下降沿(spiClk将变0)时采样MISO, 在上升沿时移出MOSI
  //
  // 简化实现(CPHA=0为例):
  //   - spiClk=0时触发divTick → 切换到1(上升沿) → 采样MISO, 更新rxShift
  //   - spiClk=1时触发divTick → 切换到0(下降沿) → 移位txShift, bitCnt-1

  when(busy && divTick) {
    spiClk := !spiClk

    when(!cphaReg) {
      // CPHA=0 (Mode 0/2): 上升沿(spiClk=0→1)采样MISO, 下降沿(spiClk=1→0)移位+计数
      // 传输序列:
      //   start: txShift=data, bitCnt=8, spiClk=0, MOSI=data[7]
      //   rising edge 1: sample MISO → rxShift (bitCnt仍=8)
      //   falling edge 1: shift txShift, MOSI→data[6], bitCnt=7
      //   ...
      //   rising edge 8: sample MISO → rxShift (bitCnt仍=1)
      //   falling edge 8: shift txShift, bitCnt=0, rxData=rxShift(8次上升沿采样完毕)
      when(!spiClk) {
        // 上升沿: 采样MISO到rxShift LSB (MSB先发, 最先采样的bit在rxShift最高位)
        rxShift := rxShift(6 downto 0) ## io.spi_miso
      }.otherwise {
        // 下降沿: 移出下一bit, bitCnt递减
        txShift := txShift(6 downto 0) ## B"0"
        bitCnt  := bitCnt - 1
        when(bitCnt === 1) {
          // 最后一次下降沿: 8次上升沿已全部采样完毕, rxShift即为完整接收字节
          // 此时rxShift = {sample8, sample7, sample6, sample5, sample4, sample3, sample2, sample1}
          // 其中sample1=bit7(MSB), sample8=bit0(LSB)
          rxData  := rxShift
          rxValid := True
        }
      }
    }.otherwise {
      // CPHA=1 (Mode 1/3): 上升沿(spiClk=0→1)移位, 下降沿(spiClk=1→0)采样+计数
      // 传输序列:
      //   start: txShift=data, bitCnt=8, spiClk=0, MOSI=data[7]
      //   rising edge 1: shift txShift, MOSI→data[6]
      //   falling edge 1: sample MISO → rxShift, bitCnt=7
      //   ...
      //   rising edge 8: shift txShift, MOSI→0
      //   falling edge 8: sample MISO → rxShift, bitCnt=0, rxData=rxShift
      when(!spiClk) {
        // 上升沿: 移出下一bit (CPHA=1时第一个边沿先移位)
        txShift := txShift(6 downto 0) ## B"0"
      }.otherwise {
        // 下降沿: 采样MISO, bitCnt递减
        rxShift := rxShift(6 downto 0) ## io.spi_miso
        bitCnt  := bitCnt - 1
        when(bitCnt === 1) {
          rxData  := rxShift(6 downto 0) ## io.spi_miso
          rxValid := True
        }
      }
    }
  }

  // ---------------------------------------------------------------------------
  // IO输出
  // ---------------------------------------------------------------------------
  io.spi_clk  := spiClk ^ cpolReg   // CPOL反转空闲极性
  io.spi_mosi := txShift(7)          // 始终输出移位寄存器最高位
  io.spi_cs_n := csReg

  // ---------------------------------------------------------------------------
  // AXI Lite寄存器访问
  // ---------------------------------------------------------------------------
  val factory = new AxiLite4SlaveFactory(io.axi)

  // SPI_STATUS (0x04, RO): [0]=busy, [1]=rx_valid
  val statusBits = Bits(32 bits)
  statusBits := B(0, 30 bits) ## rxValid.asBits ## busy.asBits
  factory.read(statusBits, 0x04)

  // SPI_CLK_DIV (0x0C, RW)
  factory.readAndWrite(clkDiv, 0x0C)

  // SPI_CTRL (0x08, RW): [0]=cs_n, [1]=cpol, [2]=cpha
  // SPI_DATA (0x00): 写触发传输, 读返回rxData
  // 这两个需要手动处理

  val axiWData   = io.axi.w.payload.data
  val axiWValid  = io.axi.w.valid
  val axiWReady  = io.axi.w.ready
  val axiAwAddr  = io.axi.aw.payload.addr
  val axiAwValid = io.axi.aw.valid
  val axiAwReady = io.axi.aw.ready

  def writeFireAt(addr: Int): Bool =
    axiWValid && axiWReady && axiAwValid && axiAwReady &&
      (axiAwAddr(7 downto 2) === U(addr >> 2))

  // 写SPI_DATA (0x00): 触发传输
  when(writeFireAt(0x00) && !busy) {
    txShift := axiWData(7 downto 0)
    bitCnt  := 8
    rxValid := False
    spiClk  := False  // 每次传输开始时时钟从0起
    divCnt  := clkDiv
  }

  // 写SPI_CTRL (0x08)
  when(writeFireAt(0x08)) {
    csReg   := axiWData(0)
    cpolReg := axiWData(1)
    cphaReg := axiWData(2)
  }

  // SPI_DATA读取 (0x00): 返回最后接收的字节
  factory.read(rxData.resize(32), 0x00)

  // SPI_CTRL读取 (0x08): 返回当前控制寄存器值
  val ctrlBits = Bits(32 bits)
  ctrlBits := B(0, 29 bits) ## cphaReg.asBits ## cpolReg.asBits ## csReg.asBits
  factory.read(ctrlBits, 0x08)
}
