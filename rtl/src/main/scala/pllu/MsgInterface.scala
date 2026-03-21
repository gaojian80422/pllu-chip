package pllu

import spinal.core._

/** 消息接口模块
  *
  * 路由表: 8条目, 每条目 enable(1) + match_type(3) + match_id(6) + output_port(3) = 13 bits
  * route_config 格式 (16-bit):
  *   [2:0]  match_type
  *   [8:3]  match_id
  *   [11:9] output_port
  *   [12]   enable
  *
  * 消息头格式 (16-bit):
  *   [2:0]  msg_type
  *   [8:3]  src_pllu_id
  *   [12:9] length (flit数-1)
  *   [15:13] reserved
  *
  * TX FIFO: 4 × MsgFifo(144, 4)
  * RX 缓冲: 1 × MsgFifo(144, 4)
  */
case class MsgInterface(cfg: PlluConfig = PlluConfig()) extends Component {

  val FLIT_WIDTH  = 144
  val NUM_PORTS   = 4
  val ROUTE_DEPTH = 8

  val io = new Bundle {
    // 本地发送接口 (Sequencer → MsgInterface)
    val send_req     = in  Bool()
    val send_target  = in  UInt(6 bits)   // 目标 PLLU ID
    val send_type    = in  UInt(3 bits)   // 消息类型
    val send_payload = in  Bits(128 bits) // 128-bit payload

    val send_ack     = out Bool()  // 成功入队
    val send_busy    = out Bool()  // TX FIFO 满

    // 本地 PLLU ID (用于填充消息头 src_pllu_id)
    val pllu_id      = in  UInt(6 bits)

    // 4个邻居端口 — TX (→ Mesh)
    val tx_valid     = out Vec(Bool(), NUM_PORTS)
    val tx_data      = out Vec(Bits(FLIT_WIDTH bits), NUM_PORTS)
    val tx_ready     = in  Vec(Bool(), NUM_PORTS)

    // 4个邻居端口 — RX (← Mesh)
    val rx_valid     = in  Vec(Bool(), NUM_PORTS)
    val rx_data      = in  Vec(Bits(FLIT_WIDTH bits), NUM_PORTS)
    val rx_ready     = out Vec(Bool(), NUM_PORTS)

    // 本地接收输出
    val rx_msg_valid   = out Bool()
    val rx_msg_type    = out UInt(3 bits)
    val rx_msg_src     = out UInt(6 bits)
    val rx_msg_payload = out Bits(128 bits)
    val rx_msg_ack     = in  Bool()

    // 路由表配置
    val route_wr     = in  Bool()
    val route_entry  = in  UInt(3 bits)   // 0-7
    val route_config = in  Bits(16 bits)

    // RX FIFO 接近满 (count >= depth - 2)
    val rxFifoAlmostFull = out Bool()

    // 错误标志
    val error_route_fail = out Bool()
  }

  // =====================================================
  // 路由表: 8条目寄存器阵列
  // =====================================================
  val rtEnable  = Vec(Reg(Bool()) init(False), ROUTE_DEPTH)
  val rtType    = Vec(Reg(UInt(3 bits)) init(0), ROUTE_DEPTH)
  val rtId      = Vec(Reg(UInt(6 bits)) init(0), ROUTE_DEPTH)
  val rtPort    = Vec(Reg(UInt(3 bits)) init(0), ROUTE_DEPTH)

  when(io.route_wr) {
    val idx = io.route_entry
    rtEnable(idx) := io.route_config(12)
    rtType(idx)   := io.route_config(2 downto 0).asUInt
    rtId(idx)     := io.route_config(8 downto 3).asUInt
    rtPort(idx)   := io.route_config(11 downto 9).asUInt
  }

  // =====================================================
  // TX FIFO: 4 × MsgFifo(FLIT_WIDTH, 4)
  // =====================================================
  val txFifos = Array.fill(NUM_PORTS)(MsgFifo(FLIT_WIDTH, 4))

  // =====================================================
  // RX 缓冲: 1 × MsgFifo(FLIT_WIDTH, 4)
  // =====================================================
  val rxFifo = MsgFifo(FLIT_WIDTH, cfg.rxFifoDepth)  // 可配深度, 支持64 PLLU Mesh高负载

  // RX FIFO almost full: count >= depth - 2
  io.rxFifoAlmostFull := rxFifo.io.count >= U(cfg.rxFifoDepth - 2)

  // =====================================================
  // 发送 FSM
  // =====================================================
  object SendState extends SpinalEnum {
    val IDLE, ROUTE_LOOKUP, TX_ENQUEUE = newElement()
  }
  val sendState      = Reg(SendState()) init(SendState.IDLE)
  val regTarget      = Reg(UInt(6 bits)) init(0)
  val regType        = Reg(UInt(3 bits)) init(0)
  val regPayload     = Reg(Bits(128 bits)) init(0)
  val regPort        = Reg(UInt(2 bits)) init(0)  // 端口号 0-3
  val errorRouteFail = Reg(Bool()) init(False)

  io.error_route_fail := errorRouteFail

  // 默认驱动: 每个TX FIFO 的 push/pushData 需要无锁存地赋值
  // 使用独立的 push 线网
  val txPush     = Vec(Bool(), NUM_PORTS)
  val txPushData = Vec(Bits(FLIT_WIDTH bits), NUM_PORTS)
  for (p <- 0 until NUM_PORTS) {
    txPush(p)     := False
    txPushData(p) := B(0, FLIT_WIDTH bits)
    txFifos(p).io.push     := txPush(p)
    txFifos(p).io.pushData := txPushData(p)
  }

  // 默认输出
  io.send_ack  := False
  io.send_busy := False

  // 构造当前消息 flit (组合逻辑, 仅在TX_ENQUEUE阶段使用)
  // header: [2:0]=regType, [8:3]=pllu_id, [12:9]=0(1 flit), [15:13]=0
  val msgHeader = (B(0, 3 bits) ## B(0, 4 bits) ## io.pllu_id.asBits ## regType.asBits).resize(16)
  val msgFlit   = msgHeader ## regPayload  // 16 + 128 = 144 bits

  switch(sendState) {
    is(SendState.IDLE) {
      when(io.send_req) {
        regTarget  := io.send_target
        regType    := io.send_type
        regPayload := io.send_payload
        sendState  := SendState.ROUTE_LOOKUP
      }
    }

    is(SendState.ROUTE_LOOKUP) {
      // 1周期组合逻辑查路由表 (最后一个匹配的条目生效)
      val hit     = Bool()
      val hitPort = UInt(3 bits)
      hit     := False
      hitPort := U(0, 3 bits)

      for (i <- 0 until ROUTE_DEPTH) {
        when(rtEnable(i) && rtType(i) === regType && rtId(i) === regTarget) {
          hit     := True
          hitPort := rtPort(i)
        }
      }

      when(!hit) {
        errorRouteFail := True
        sendState      := SendState.IDLE
      } otherwise {
        regPort   := hitPort(1 downto 0)
        sendState := SendState.TX_ENQUEUE
      }
    }

    is(SendState.TX_ENQUEUE) {
      // 检查目标端口 TX FIFO 是否满
      val targetFull = Bool()
      targetFull := False
      for (p <- 0 until NUM_PORTS) {
        when(regPort === p) {
          targetFull := txFifos(p).io.full
        }
      }

      when(targetFull) {
        io.send_busy := True
        // 等待FIFO有空间, 保持状态
      } otherwise {
        // 推入对应TX FIFO
        for (p <- 0 until NUM_PORTS) {
          when(regPort === p) {
            txPush(p)     := True
            txPushData(p) := msgFlit
          }
        }
        io.send_ack := True
        sendState   := SendState.IDLE
      }
    }
  }

  // =====================================================
  // TX FIFO → tx_port 输出 (valid/data/ready)
  // =====================================================
  for (p <- 0 until NUM_PORTS) {
    io.tx_valid(p)    := !txFifos(p).io.empty
    io.tx_data(p)     := txFifos(p).io.popData
    txFifos(p).io.pop := io.tx_ready(p) && !txFifos(p).io.empty
  }

  // =====================================================
  // 接收逻辑: 4个rx_port → RX FIFO (优先级仲裁, 0最高)
  // RX固定优先级仲裁: port 0最高, port N-1最低 (有意设计, 确保确定性)
  // =====================================================
  val rxPushValid = Bool()
  val rxPushData  = Bits(FLIT_WIDTH bits)
  rxPushValid := False
  rxPushData  := B(0, FLIT_WIDTH bits)

  for (p <- NUM_PORTS - 1 downto 0) {
    when(io.rx_valid(p) && !rxFifo.io.full) {
      rxPushValid := True
      rxPushData  := io.rx_data(p)
    }
  }

  rxFifo.io.push     := rxPushValid
  rxFifo.io.pushData := rxPushData

  // rx_ready: 只有当前最高优先级有效端口被接受
  for (p <- 0 until NUM_PORTS) {
    val higherValid = Bool()
    higherValid := False
    for (q <- 0 until p) {
      when(io.rx_valid(q)) { higherValid := True }
    }
    io.rx_ready(p) := io.rx_valid(p) && !higherValid && !rxFifo.io.full
  }

  // RX FIFO → 本地接收输出
  // flit 布局: header[143:128] ++ payload[127:0]
  val rxFlit    = rxFifo.io.popData
  val rxHeader  = rxFlit(143 downto 128)
  val rxPayload = rxFlit(127 downto 0)

  io.rx_msg_valid   := !rxFifo.io.empty
  io.rx_msg_type    := rxHeader(2 downto 0).asUInt
  io.rx_msg_src     := rxHeader(8 downto 3).asUInt
  io.rx_msg_payload := rxPayload
  rxFifo.io.pop     := io.rx_msg_ack && !rxFifo.io.empty
}
