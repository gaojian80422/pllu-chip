package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axilite._

/** UART串口控制器
  *
  * 寄存器映射 (AxiLite4, 8-bit地址, 32-bit数据):
  *   +0x00 UART_TX_DATA  (W)  — 写入发送字节（推入TX FIFO）
  *   +0x04 UART_RX_DATA  (R)  — 读取接收字节（弹出RX FIFO）
  *   +0x08 UART_STATUS   (R)  — [0]=tx_ready(TX FIFO未满), [1]=rx_valid(RX FIFO非空)
  *   +0x0C UART_BAUD_DIV (RW) — 波特率分频器，默认1084 (115200@125MHz)
  *
  * TX: TX FIFO(8字节) → 移位寄存器 → uart_tx (start + 8 data LSB-first + stop)
  * RX: uart_rx → 2FF同步 → 移位寄存器 → RX FIFO(8字节)
  * 波特率: clk / (baudDiv + 1)
  * irq: RX FIFO非空时拉高
  *
  * 参数:
  *   fifoDepth — TX/RX FIFO深度，默认8字节
  */
case class UartCtrl(fifoDepth: Int = 8) extends Component {
  val io = new Bundle {
    val axi     = slave(AxiLite4(AxiLite4Config(addressWidth = 8, dataWidth = 32)))
    val uart_tx = out Bool()
    val uart_rx = in  Bool()
    val irq     = out Bool()
  }

  // -------------------------------------------------------------------------
  // 波特率分频器
  // -------------------------------------------------------------------------
  val baudDiv = Reg(UInt(16 bits)) init(1084)  // 默认115200@125MHz
  val baudCnt = Reg(UInt(16 bits)) init(0)
  val baudTick = Bool()
  baudTick := (baudCnt === 0)
  when(baudCnt === 0) {
    baudCnt := baudDiv
  }.otherwise {
    baudCnt := baudCnt - 1
  }

  // -------------------------------------------------------------------------
  // TX FIFO（简单循环缓冲区）
  // -------------------------------------------------------------------------
  val txMem   = Mem(Bits(8 bits), fifoDepth)
  val txWPtr  = Reg(UInt(log2Up(fifoDepth) bits)) init(0)
  val txRPtr  = Reg(UInt(log2Up(fifoDepth) bits)) init(0)
  val txCount = Reg(UInt(log2Up(fifoDepth + 1) bits)) init(0)
  val txFull  = txCount === fifoDepth
  val txEmpty = txCount === 0
  val txReady = !txFull  // tx_ready = TX FIFO未满

  // TX FIFO写端口（由AXI写驱动）
  val txFifoPush = Bool()
  val txFifoData = Bits(8 bits)
  txFifoPush := False
  txFifoData := B(0, 8 bits)

  // TX pop signal (set by state machine, consumed by unified count logic)
  val txPop = Bool()
  txPop := False

  when(txFifoPush && !txFull) {
    txMem.write(txWPtr, txFifoData)
    txWPtr := txWPtr + 1
  }

  // -------------------------------------------------------------------------
  // TX状态机：FIFO → 移位寄存器 → uart_tx
  // -------------------------------------------------------------------------
  // TX状态: 0=空闲, 1=start bit, 2..9=data bit 0..7, 10=stop bit
  val txState    = Reg(UInt(4 bits)) init(0)
  val txShift    = Reg(Bits(8 bits)) init(0xFF)
  val txBitCount = Reg(UInt(4 bits)) init(0)

  // 组合逻辑: uart_tx输出（默认高/idle）
  val txPinVal = Bool()
  txPinVal := True  // 默认高电平

  when(txState === 1) {
    // start bit: 低电平
    txPinVal := False
  }.elsewhen(txState >= 2 && txState <= 9) {
    // 数据位: LSB first
    txPinVal := txShift(0)
  }
  // txState==0（idle）或 txState==10（stop）都输出高

  io.uart_tx := txPinVal

  // TX状态机时序逻辑
  when(txState === 0) {
    when(!txEmpty && baudTick) {
      txShift    := txMem.readAsync(txRPtr)
      txRPtr     := txRPtr + 1
      txPop      := True
      txState    := 1
      txBitCount := 0
    }
  }.elsewhen(txState === 1) {
    when(baudTick) {
      txState    := 2
      txBitCount := 0
    }
  }.elsewhen(txState >= 2 && txState <= 9) {
    when(baudTick) {
      txShift := B"0" ## txShift(7 downto 1)  // LSB first: 右移
      when(txBitCount === 7) {
        txState := 10
      }.otherwise {
        txBitCount := txBitCount + 1
        txState    := txState + 1
      }
    }
  }.elsewhen(txState === 10) {
    when(baudTick) {
      txState := 0
    }
  }

  // -------------------------------------------------------------------------
  // TX FIFO 统一计数逻辑（解决 push+pop 同周期竞争）
  // -------------------------------------------------------------------------
  when(txFifoPush && !txFull && txPop) {
    // simultaneous push+pop: count unchanged
  }.elsewhen(txFifoPush && !txFull) {
    txCount := txCount + 1
  }.elsewhen(txPop) {
    txCount := txCount - 1
  }

  // -------------------------------------------------------------------------
  // RX FIFO（简单循环缓冲区）
  // -------------------------------------------------------------------------
  val rxMem   = Mem(Bits(8 bits), fifoDepth)
  val rxWPtr  = Reg(UInt(log2Up(fifoDepth) bits)) init(0)
  val rxRPtr  = Reg(UInt(log2Up(fifoDepth) bits)) init(0)
  val rxCount = Reg(UInt(log2Up(fifoDepth + 1) bits)) init(0)
  val rxFull  = rxCount === fifoDepth
  val rxEmpty = rxCount === 0
  val rxValid = !rxEmpty  // rx_valid = RX FIFO非空

  // RX FIFO写端口（由RX状态机驱动）
  val rxFifoPush = Bool()
  val rxFifoData = Bits(8 bits)
  rxFifoPush := False
  rxFifoData := B(0, 8 bits)

  when(rxFifoPush && !rxFull) {
    rxMem.write(rxWPtr, rxFifoData)
    rxWPtr := rxWPtr + 1
  }

  // RX FIFO读端口（由AXI读驱动）
  val rxFifoPop  = Bool()
  val rxFifoRdata = Bits(8 bits)
  rxFifoPop := False
  rxFifoRdata := rxMem.readAsync(rxRPtr)

  when(rxFifoPop && !rxEmpty) {
    rxRPtr  := rxRPtr + 1
  }

  // -------------------------------------------------------------------------
  // RX FIFO 统一计数逻辑（解决 push+pop 同周期竞争）
  // -------------------------------------------------------------------------
  when(rxFifoPush && !rxFull && rxFifoPop && !rxEmpty) {
    // simultaneous push+pop: count unchanged
  }.elsewhen(rxFifoPush && !rxFull) {
    rxCount := rxCount + 1
  }.elsewhen(rxFifoPop && !rxEmpty) {
    rxCount := rxCount - 1
  }

  // -------------------------------------------------------------------------
  // RX输入同步（2级FF）+ 起始位检测
  // -------------------------------------------------------------------------
  val rxSync1 = RegNext(io.uart_rx) init(True)
  val rxSync2 = RegNext(rxSync1) init(True)
  val rxPrev  = RegNext(rxSync2) init(True)

  // -------------------------------------------------------------------------
  // RX状态机：检测起始位 → 采样8数据位 → 存入FIFO
  // -------------------------------------------------------------------------
  // RX状态: 0=等待start, 1=半bit等待(对齐采样点到中间), 2..9=采样数据位0..7, 10=等待stop
  val rxState    = Reg(UInt(4 bits)) init(0)
  val rxShift    = Reg(Bits(8 bits)) init(0)
  val rxBitCount = Reg(UInt(4 bits)) init(0)
  // 半波特周期计数器（用于起始位中点对齐）
  val rxHalfCnt  = Reg(UInt(16 bits)) init(0)
  val rxHalfTick = Bool()
  rxHalfTick := (rxHalfCnt === 0)

  // 独立的RX波特率计数器（与TX独立）
  val rxBaudCnt  = Reg(UInt(16 bits)) init(0)
  val rxBaudTick = Bool()
  rxBaudTick := (rxBaudCnt === 0)

  switch(rxState) {
    is(0) {
      // 等待start bit下降沿
      when(rxPrev && !rxSync2) {
        // 检测到下降沿，等待半个波特率周期以对齐到中间采样点
        rxHalfCnt  := (baudDiv >> 1).resize(16)
        rxBaudCnt  := baudDiv
        rxBitCount := 0
        rxState    := 1
      }
    }
    is(1) {
      // 等待半个周期（到start bit中点）
      when(rxHalfCnt === 0) {
        // 确认start bit有效（仍为低）
        when(!rxSync2) {
          rxState := 2  // 开始采样数据位
        }.otherwise {
          rxState := 0  // 噪声干扰，返回空闲
        }
      }.otherwise {
        rxHalfCnt := rxHalfCnt - 1
      }
    }
    default {
      // 采样数据位，每个波特率周期采样一次
      when(rxBaudTick) {
        // MSB插入方式: 每次采样的位推入高位，移位后LSB先出
        rxShift    := rxSync2 ## rxShift(7 downto 1)
        rxBitCount := rxBitCount + 1
        rxBaudCnt  := baudDiv
        when(rxBitCount === 7) {
          rxState := 10
        }
      }.otherwise {
        rxBaudCnt := rxBaudCnt - 1
      }
    }
    is(10) {
      // 等待stop bit
      when(rxBaudTick) {
        // stop bit应为高电平
        when(rxSync2) {
          // 正常停止位，将接收到的字节推入FIFO
          rxFifoPush := True
          rxFifoData := rxShift
        }
        rxState := 0
      }.otherwise {
        rxBaudCnt := rxBaudCnt - 1
      }
    }
  }

  // -------------------------------------------------------------------------
  // AXI Lite寄存器访问（参考InterruptCtrl/GlobalCtrl的模式）
  // -------------------------------------------------------------------------
  val axiWData   = io.axi.w.payload.data
  val axiWValid  = io.axi.w.valid
  val axiWReady  = io.axi.w.ready
  val axiAwAddr  = io.axi.aw.payload.addr
  val axiAwValid = io.axi.aw.valid
  val axiAwReady = io.axi.aw.ready

  // 使用工厂映射只读和读写寄存器
  val factory = new AxiLite4SlaveFactory(io.axi)

  // STATUS寄存器 (RO): [0]=tx_ready, [1]=rx_valid
  val statusReg = Bits(32 bits)
  statusReg := B(0, 30 bits) ## rxValid.asBits ## txReady.asBits
  factory.read(statusReg, 0x08)

  // BAUD_DIV (RW)
  factory.readAndWrite(baudDiv, 0x0C)

  // TX_DATA (W): 写到0x00时推入TX FIFO
  // RX_DATA (R): 读0x04时弹出RX FIFO
  // 这两个不能直接用factory，需要手动处理

  // 检测写到0x00（TX_DATA）
  def writeFireAt(addr: Int): Bool =
    axiWValid && axiWReady && axiAwValid && axiAwReady &&
      (axiAwAddr(7 downto 2) === U(addr >> 2))

  when(writeFireAt(0x00)) {
    txFifoPush := True
    txFifoData := axiWData(7 downto 0)
  }

  // RX_DATA读取：通过factory.read提供固定的FIFO输出值
  // 读0x04时自动弹出RX FIFO，使用onRead回调触发pop
  // SpinalHDL中检测读事务：ar通道握手
  val axiArAddr  = io.axi.ar.payload.addr
  val axiArValid = io.axi.ar.valid
  val axiArReady = io.axi.ar.ready

  val rxDataReg = Reg(Bits(8 bits)) init(0)

  // 检测读到0x04（RX_DATA）：ar通道握手时捕获数据并触发pop
  val readFireRxData = axiArValid && axiArReady &&
    (axiArAddr(7 downto 2) === U(0x04 >> 2))

  when(readFireRxData) {
    rxDataReg  := rxFifoRdata
    rxFifoPop  := True
  }

  // 将捕获的rxDataReg暴露给AXI读数据通道
  factory.read(rxDataReg.resize(32), 0x04)

  // -------------------------------------------------------------------------
  // 中断输出
  // -------------------------------------------------------------------------
  io.irq := rxValid
}
