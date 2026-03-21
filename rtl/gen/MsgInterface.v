// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : MsgInterface
// Git hash  : 4b09737f55d0297224ee7a1acc145ea4cf9b7411

`timescale 1ns/1ps

module MsgInterface (
  input  wire          io_send_req,
  input  wire [5:0]    io_send_target,
  input  wire [2:0]    io_send_type,
  input  wire [127:0]  io_send_payload,
  output reg           io_send_ack,
  output reg           io_send_busy,
  input  wire [5:0]    io_pllu_id,
  output wire          io_tx_valid_0,
  output wire          io_tx_valid_1,
  output wire          io_tx_valid_2,
  output wire          io_tx_valid_3,
  output wire [143:0]  io_tx_data_0,
  output wire [143:0]  io_tx_data_1,
  output wire [143:0]  io_tx_data_2,
  output wire [143:0]  io_tx_data_3,
  input  wire          io_tx_ready_0,
  input  wire          io_tx_ready_1,
  input  wire          io_tx_ready_2,
  input  wire          io_tx_ready_3,
  input  wire          io_rx_valid_0,
  input  wire          io_rx_valid_1,
  input  wire          io_rx_valid_2,
  input  wire          io_rx_valid_3,
  input  wire [143:0]  io_rx_data_0,
  input  wire [143:0]  io_rx_data_1,
  input  wire [143:0]  io_rx_data_2,
  input  wire [143:0]  io_rx_data_3,
  output wire          io_rx_ready_0,
  output wire          io_rx_ready_1,
  output wire          io_rx_ready_2,
  output wire          io_rx_ready_3,
  output wire          io_rx_msg_valid,
  output wire [2:0]    io_rx_msg_type,
  output wire [5:0]    io_rx_msg_src,
  output wire [127:0]  io_rx_msg_payload,
  input  wire          io_rx_msg_ack,
  input  wire          io_route_wr,
  input  wire [2:0]    io_route_entry,
  input  wire [15:0]   io_route_config,
  output wire          io_rxFifoAlmostFull,
  output wire          io_error_route_fail,
  input  wire          clk,
  input  wire          reset
);
  localparam SendState_IDLE = 2'd0;
  localparam SendState_ROUTE_LOOKUP = 2'd1;
  localparam SendState_TX_ENQUEUE = 2'd2;

  wire                txFifos_0_io_pop;
  wire                txFifos_1_io_pop;
  wire                txFifos_2_io_pop;
  wire                txFifos_3_io_pop;
  wire                rxFifo_io_pop;
  wire       [143:0]  txFifos_0_io_popData;
  wire                txFifos_0_io_full;
  wire                txFifos_0_io_empty;
  wire       [2:0]    txFifos_0_io_count;
  wire       [143:0]  txFifos_1_io_popData;
  wire                txFifos_1_io_full;
  wire                txFifos_1_io_empty;
  wire       [2:0]    txFifos_1_io_count;
  wire       [143:0]  txFifos_2_io_popData;
  wire                txFifos_2_io_full;
  wire                txFifos_2_io_empty;
  wire       [2:0]    txFifos_2_io_count;
  wire       [143:0]  txFifos_3_io_popData;
  wire                txFifos_3_io_full;
  wire                txFifos_3_io_empty;
  wire       [2:0]    txFifos_3_io_count;
  wire       [143:0]  rxFifo_io_popData;
  wire                rxFifo_io_full;
  wire                rxFifo_io_empty;
  wire       [3:0]    rxFifo_io_count;
  reg                 rtEnable_0;
  reg                 rtEnable_1;
  reg                 rtEnable_2;
  reg                 rtEnable_3;
  reg                 rtEnable_4;
  reg                 rtEnable_5;
  reg                 rtEnable_6;
  reg                 rtEnable_7;
  reg        [2:0]    rtType_0;
  reg        [2:0]    rtType_1;
  reg        [2:0]    rtType_2;
  reg        [2:0]    rtType_3;
  reg        [2:0]    rtType_4;
  reg        [2:0]    rtType_5;
  reg        [2:0]    rtType_6;
  reg        [2:0]    rtType_7;
  reg        [5:0]    rtId_0;
  reg        [5:0]    rtId_1;
  reg        [5:0]    rtId_2;
  reg        [5:0]    rtId_3;
  reg        [5:0]    rtId_4;
  reg        [5:0]    rtId_5;
  reg        [5:0]    rtId_6;
  reg        [5:0]    rtId_7;
  reg        [2:0]    rtPort_0;
  reg        [2:0]    rtPort_1;
  reg        [2:0]    rtPort_2;
  reg        [2:0]    rtPort_3;
  reg        [2:0]    rtPort_4;
  reg        [2:0]    rtPort_5;
  reg        [2:0]    rtPort_6;
  reg        [2:0]    rtPort_7;
  wire       [7:0]    _zz_1;
  wire                _zz_rtEnable_0;
  wire       [7:0]    _zz_2;
  wire       [2:0]    _zz_rtType_0;
  wire       [7:0]    _zz_3;
  wire       [5:0]    _zz_rtId_0;
  wire       [7:0]    _zz_4;
  wire       [2:0]    _zz_rtPort_0;
  reg        [1:0]    sendState_1;
  reg        [5:0]    regTarget;
  reg        [2:0]    regType;
  reg        [127:0]  regPayload;
  reg        [1:0]    regPort;
  reg                 errorRouteFail;
  reg                 txPush_0;
  reg                 txPush_1;
  reg                 txPush_2;
  reg                 txPush_3;
  reg        [143:0]  txPushData_0;
  reg        [143:0]  txPushData_1;
  reg        [143:0]  txPushData_2;
  reg        [143:0]  txPushData_3;
  wire       [15:0]   msgHeader;
  wire       [143:0]  msgFlit;
  reg                 _zz_when_MsgInterface_l159;
  reg        [2:0]    _zz_regPort;
  wire                when_MsgInterface_l153;
  wire                when_MsgInterface_l153_1;
  wire                when_MsgInterface_l153_2;
  wire                when_MsgInterface_l153_3;
  wire                when_MsgInterface_l153_4;
  wire                when_MsgInterface_l153_5;
  wire                when_MsgInterface_l153_6;
  wire                when_MsgInterface_l153_7;
  wire                when_MsgInterface_l159;
  reg                 when_MsgInterface_l178;
  wire                when_MsgInterface_l173;
  wire                when_MsgInterface_l173_1;
  wire                when_MsgInterface_l173_2;
  wire                when_MsgInterface_l173_3;
  wire                when_MsgInterface_l184;
  wire                when_MsgInterface_l184_1;
  wire                when_MsgInterface_l184_2;
  wire                when_MsgInterface_l184_3;
  reg                 rxPushValid;
  reg        [143:0]  rxPushData;
  wire                when_MsgInterface_l213;
  wire                when_MsgInterface_l213_1;
  wire                when_MsgInterface_l213_2;
  wire                when_MsgInterface_l213_3;
  reg                 _zz_io_rx_ready_1;
  reg                 _zz_io_rx_ready_2;
  reg                 _zz_io_rx_ready_3;
  wire       [15:0]   rxHeader;
  wire       [127:0]  rxPayload;
  `ifndef SYNTHESIS
  reg [95:0] sendState_1_string;
  `endif


  MsgFifo txFifos_0 (
    .io_push     (txPush_0                   ), //i
    .io_pushData (txPushData_0[143:0]        ), //i
    .io_pop      (txFifos_0_io_pop           ), //i
    .io_popData  (txFifos_0_io_popData[143:0]), //o
    .io_full     (txFifos_0_io_full          ), //o
    .io_empty    (txFifos_0_io_empty         ), //o
    .io_count    (txFifos_0_io_count[2:0]    ), //o
    .clk         (clk                        ), //i
    .reset       (reset                      )  //i
  );
  MsgFifo txFifos_1 (
    .io_push     (txPush_1                   ), //i
    .io_pushData (txPushData_1[143:0]        ), //i
    .io_pop      (txFifos_1_io_pop           ), //i
    .io_popData  (txFifos_1_io_popData[143:0]), //o
    .io_full     (txFifos_1_io_full          ), //o
    .io_empty    (txFifos_1_io_empty         ), //o
    .io_count    (txFifos_1_io_count[2:0]    ), //o
    .clk         (clk                        ), //i
    .reset       (reset                      )  //i
  );
  MsgFifo txFifos_2 (
    .io_push     (txPush_2                   ), //i
    .io_pushData (txPushData_2[143:0]        ), //i
    .io_pop      (txFifos_2_io_pop           ), //i
    .io_popData  (txFifos_2_io_popData[143:0]), //o
    .io_full     (txFifos_2_io_full          ), //o
    .io_empty    (txFifos_2_io_empty         ), //o
    .io_count    (txFifos_2_io_count[2:0]    ), //o
    .clk         (clk                        ), //i
    .reset       (reset                      )  //i
  );
  MsgFifo txFifos_3 (
    .io_push     (txPush_3                   ), //i
    .io_pushData (txPushData_3[143:0]        ), //i
    .io_pop      (txFifos_3_io_pop           ), //i
    .io_popData  (txFifos_3_io_popData[143:0]), //o
    .io_full     (txFifos_3_io_full          ), //o
    .io_empty    (txFifos_3_io_empty         ), //o
    .io_count    (txFifos_3_io_count[2:0]    ), //o
    .clk         (clk                        ), //i
    .reset       (reset                      )  //i
  );
  MsgFifo_4 rxFifo (
    .io_push     (rxPushValid             ), //i
    .io_pushData (rxPushData[143:0]       ), //i
    .io_pop      (rxFifo_io_pop           ), //i
    .io_popData  (rxFifo_io_popData[143:0]), //o
    .io_full     (rxFifo_io_full          ), //o
    .io_empty    (rxFifo_io_empty         ), //o
    .io_count    (rxFifo_io_count[3:0]    ), //o
    .clk         (clk                     ), //i
    .reset       (reset                   )  //i
  );
  `ifndef SYNTHESIS
  always @(*) begin
    case(sendState_1)
      SendState_IDLE : sendState_1_string = "IDLE        ";
      SendState_ROUTE_LOOKUP : sendState_1_string = "ROUTE_LOOKUP";
      SendState_TX_ENQUEUE : sendState_1_string = "TX_ENQUEUE  ";
      default : sendState_1_string = "????????????";
    endcase
  end
  `endif

  assign _zz_1 = ({7'd0,1'b1} <<< io_route_entry);
  assign _zz_rtEnable_0 = io_route_config[12];
  assign _zz_2 = ({7'd0,1'b1} <<< io_route_entry);
  assign _zz_rtType_0 = io_route_config[2 : 0];
  assign _zz_3 = ({7'd0,1'b1} <<< io_route_entry);
  assign _zz_rtId_0 = io_route_config[8 : 3];
  assign _zz_4 = ({7'd0,1'b1} <<< io_route_entry);
  assign _zz_rtPort_0 = io_route_config[11 : 9];
  assign io_rxFifoAlmostFull = (4'b0110 <= rxFifo_io_count);
  assign io_error_route_fail = errorRouteFail;
  always @(*) begin
    txPush_0 = 1'b0;
    case(sendState_1)
      SendState_IDLE : begin
      end
      SendState_ROUTE_LOOKUP : begin
      end
      default : begin
        if(!when_MsgInterface_l178) begin
          if(when_MsgInterface_l184) begin
            txPush_0 = 1'b1;
          end
        end
      end
    endcase
  end

  always @(*) begin
    txPushData_0 = 144'h0;
    case(sendState_1)
      SendState_IDLE : begin
      end
      SendState_ROUTE_LOOKUP : begin
      end
      default : begin
        if(!when_MsgInterface_l178) begin
          if(when_MsgInterface_l184) begin
            txPushData_0 = msgFlit;
          end
        end
      end
    endcase
  end

  always @(*) begin
    txPush_1 = 1'b0;
    case(sendState_1)
      SendState_IDLE : begin
      end
      SendState_ROUTE_LOOKUP : begin
      end
      default : begin
        if(!when_MsgInterface_l178) begin
          if(when_MsgInterface_l184_1) begin
            txPush_1 = 1'b1;
          end
        end
      end
    endcase
  end

  always @(*) begin
    txPushData_1 = 144'h0;
    case(sendState_1)
      SendState_IDLE : begin
      end
      SendState_ROUTE_LOOKUP : begin
      end
      default : begin
        if(!when_MsgInterface_l178) begin
          if(when_MsgInterface_l184_1) begin
            txPushData_1 = msgFlit;
          end
        end
      end
    endcase
  end

  always @(*) begin
    txPush_2 = 1'b0;
    case(sendState_1)
      SendState_IDLE : begin
      end
      SendState_ROUTE_LOOKUP : begin
      end
      default : begin
        if(!when_MsgInterface_l178) begin
          if(when_MsgInterface_l184_2) begin
            txPush_2 = 1'b1;
          end
        end
      end
    endcase
  end

  always @(*) begin
    txPushData_2 = 144'h0;
    case(sendState_1)
      SendState_IDLE : begin
      end
      SendState_ROUTE_LOOKUP : begin
      end
      default : begin
        if(!when_MsgInterface_l178) begin
          if(when_MsgInterface_l184_2) begin
            txPushData_2 = msgFlit;
          end
        end
      end
    endcase
  end

  always @(*) begin
    txPush_3 = 1'b0;
    case(sendState_1)
      SendState_IDLE : begin
      end
      SendState_ROUTE_LOOKUP : begin
      end
      default : begin
        if(!when_MsgInterface_l178) begin
          if(when_MsgInterface_l184_3) begin
            txPush_3 = 1'b1;
          end
        end
      end
    endcase
  end

  always @(*) begin
    txPushData_3 = 144'h0;
    case(sendState_1)
      SendState_IDLE : begin
      end
      SendState_ROUTE_LOOKUP : begin
      end
      default : begin
        if(!when_MsgInterface_l178) begin
          if(when_MsgInterface_l184_3) begin
            txPushData_3 = msgFlit;
          end
        end
      end
    endcase
  end

  always @(*) begin
    io_send_ack = 1'b0;
    case(sendState_1)
      SendState_IDLE : begin
      end
      SendState_ROUTE_LOOKUP : begin
      end
      default : begin
        if(!when_MsgInterface_l178) begin
          io_send_ack = 1'b1;
        end
      end
    endcase
  end

  always @(*) begin
    io_send_busy = 1'b0;
    case(sendState_1)
      SendState_IDLE : begin
      end
      SendState_ROUTE_LOOKUP : begin
      end
      default : begin
        if(when_MsgInterface_l178) begin
          io_send_busy = 1'b1;
        end
      end
    endcase
  end

  assign msgHeader = {{{3'b000,4'b0000},io_pllu_id},regType};
  assign msgFlit = {msgHeader,regPayload};
  always @(*) begin
    _zz_when_MsgInterface_l159 = 1'b0;
    if(when_MsgInterface_l153) begin
      _zz_when_MsgInterface_l159 = 1'b1;
    end
    if(when_MsgInterface_l153_1) begin
      _zz_when_MsgInterface_l159 = 1'b1;
    end
    if(when_MsgInterface_l153_2) begin
      _zz_when_MsgInterface_l159 = 1'b1;
    end
    if(when_MsgInterface_l153_3) begin
      _zz_when_MsgInterface_l159 = 1'b1;
    end
    if(when_MsgInterface_l153_4) begin
      _zz_when_MsgInterface_l159 = 1'b1;
    end
    if(when_MsgInterface_l153_5) begin
      _zz_when_MsgInterface_l159 = 1'b1;
    end
    if(when_MsgInterface_l153_6) begin
      _zz_when_MsgInterface_l159 = 1'b1;
    end
    if(when_MsgInterface_l153_7) begin
      _zz_when_MsgInterface_l159 = 1'b1;
    end
  end

  always @(*) begin
    _zz_regPort = 3'b000;
    if(when_MsgInterface_l153) begin
      _zz_regPort = rtPort_0;
    end
    if(when_MsgInterface_l153_1) begin
      _zz_regPort = rtPort_1;
    end
    if(when_MsgInterface_l153_2) begin
      _zz_regPort = rtPort_2;
    end
    if(when_MsgInterface_l153_3) begin
      _zz_regPort = rtPort_3;
    end
    if(when_MsgInterface_l153_4) begin
      _zz_regPort = rtPort_4;
    end
    if(when_MsgInterface_l153_5) begin
      _zz_regPort = rtPort_5;
    end
    if(when_MsgInterface_l153_6) begin
      _zz_regPort = rtPort_6;
    end
    if(when_MsgInterface_l153_7) begin
      _zz_regPort = rtPort_7;
    end
  end

  assign when_MsgInterface_l153 = ((rtEnable_0 && (rtType_0 == regType)) && (rtId_0 == regTarget));
  assign when_MsgInterface_l153_1 = ((rtEnable_1 && (rtType_1 == regType)) && (rtId_1 == regTarget));
  assign when_MsgInterface_l153_2 = ((rtEnable_2 && (rtType_2 == regType)) && (rtId_2 == regTarget));
  assign when_MsgInterface_l153_3 = ((rtEnable_3 && (rtType_3 == regType)) && (rtId_3 == regTarget));
  assign when_MsgInterface_l153_4 = ((rtEnable_4 && (rtType_4 == regType)) && (rtId_4 == regTarget));
  assign when_MsgInterface_l153_5 = ((rtEnable_5 && (rtType_5 == regType)) && (rtId_5 == regTarget));
  assign when_MsgInterface_l153_6 = ((rtEnable_6 && (rtType_6 == regType)) && (rtId_6 == regTarget));
  assign when_MsgInterface_l153_7 = ((rtEnable_7 && (rtType_7 == regType)) && (rtId_7 == regTarget));
  assign when_MsgInterface_l159 = (! _zz_when_MsgInterface_l159);
  always @(*) begin
    when_MsgInterface_l178 = 1'b0;
    if(when_MsgInterface_l173) begin
      when_MsgInterface_l178 = txFifos_0_io_full;
    end
    if(when_MsgInterface_l173_1) begin
      when_MsgInterface_l178 = txFifos_1_io_full;
    end
    if(when_MsgInterface_l173_2) begin
      when_MsgInterface_l178 = txFifos_2_io_full;
    end
    if(when_MsgInterface_l173_3) begin
      when_MsgInterface_l178 = txFifos_3_io_full;
    end
  end

  assign when_MsgInterface_l173 = (regPort == 2'b00);
  assign when_MsgInterface_l173_1 = (regPort == 2'b01);
  assign when_MsgInterface_l173_2 = (regPort == 2'b10);
  assign when_MsgInterface_l173_3 = (regPort == 2'b11);
  assign when_MsgInterface_l184 = (regPort == 2'b00);
  assign when_MsgInterface_l184_1 = (regPort == 2'b01);
  assign when_MsgInterface_l184_2 = (regPort == 2'b10);
  assign when_MsgInterface_l184_3 = (regPort == 2'b11);
  assign io_tx_valid_0 = (! txFifos_0_io_empty);
  assign io_tx_data_0 = txFifos_0_io_popData;
  assign txFifos_0_io_pop = (io_tx_ready_0 && (! txFifos_0_io_empty));
  assign io_tx_valid_1 = (! txFifos_1_io_empty);
  assign io_tx_data_1 = txFifos_1_io_popData;
  assign txFifos_1_io_pop = (io_tx_ready_1 && (! txFifos_1_io_empty));
  assign io_tx_valid_2 = (! txFifos_2_io_empty);
  assign io_tx_data_2 = txFifos_2_io_popData;
  assign txFifos_2_io_pop = (io_tx_ready_2 && (! txFifos_2_io_empty));
  assign io_tx_valid_3 = (! txFifos_3_io_empty);
  assign io_tx_data_3 = txFifos_3_io_popData;
  assign txFifos_3_io_pop = (io_tx_ready_3 && (! txFifos_3_io_empty));
  always @(*) begin
    rxPushValid = 1'b0;
    if(when_MsgInterface_l213) begin
      rxPushValid = 1'b1;
    end
    if(when_MsgInterface_l213_1) begin
      rxPushValid = 1'b1;
    end
    if(when_MsgInterface_l213_2) begin
      rxPushValid = 1'b1;
    end
    if(when_MsgInterface_l213_3) begin
      rxPushValid = 1'b1;
    end
  end

  always @(*) begin
    rxPushData = 144'h0;
    if(when_MsgInterface_l213) begin
      rxPushData = io_rx_data_3;
    end
    if(when_MsgInterface_l213_1) begin
      rxPushData = io_rx_data_2;
    end
    if(when_MsgInterface_l213_2) begin
      rxPushData = io_rx_data_1;
    end
    if(when_MsgInterface_l213_3) begin
      rxPushData = io_rx_data_0;
    end
  end

  assign when_MsgInterface_l213 = (io_rx_valid_3 && (! rxFifo_io_full));
  assign when_MsgInterface_l213_1 = (io_rx_valid_2 && (! rxFifo_io_full));
  assign when_MsgInterface_l213_2 = (io_rx_valid_1 && (! rxFifo_io_full));
  assign when_MsgInterface_l213_3 = (io_rx_valid_0 && (! rxFifo_io_full));
  assign io_rx_ready_0 = ((io_rx_valid_0 && (! 1'b0)) && (! rxFifo_io_full));
  always @(*) begin
    _zz_io_rx_ready_1 = 1'b0;
    if(io_rx_valid_0) begin
      _zz_io_rx_ready_1 = 1'b1;
    end
  end

  assign io_rx_ready_1 = ((io_rx_valid_1 && (! _zz_io_rx_ready_1)) && (! rxFifo_io_full));
  always @(*) begin
    _zz_io_rx_ready_2 = 1'b0;
    if(io_rx_valid_0) begin
      _zz_io_rx_ready_2 = 1'b1;
    end
    if(io_rx_valid_1) begin
      _zz_io_rx_ready_2 = 1'b1;
    end
  end

  assign io_rx_ready_2 = ((io_rx_valid_2 && (! _zz_io_rx_ready_2)) && (! rxFifo_io_full));
  always @(*) begin
    _zz_io_rx_ready_3 = 1'b0;
    if(io_rx_valid_0) begin
      _zz_io_rx_ready_3 = 1'b1;
    end
    if(io_rx_valid_1) begin
      _zz_io_rx_ready_3 = 1'b1;
    end
    if(io_rx_valid_2) begin
      _zz_io_rx_ready_3 = 1'b1;
    end
  end

  assign io_rx_ready_3 = ((io_rx_valid_3 && (! _zz_io_rx_ready_3)) && (! rxFifo_io_full));
  assign rxHeader = rxFifo_io_popData[143 : 128];
  assign rxPayload = rxFifo_io_popData[127 : 0];
  assign io_rx_msg_valid = (! rxFifo_io_empty);
  assign io_rx_msg_type = rxHeader[2 : 0];
  assign io_rx_msg_src = rxHeader[8 : 3];
  assign io_rx_msg_payload = rxPayload;
  assign rxFifo_io_pop = (io_rx_msg_ack && (! rxFifo_io_empty));
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      rtEnable_0 <= 1'b0;
      rtEnable_1 <= 1'b0;
      rtEnable_2 <= 1'b0;
      rtEnable_3 <= 1'b0;
      rtEnable_4 <= 1'b0;
      rtEnable_5 <= 1'b0;
      rtEnable_6 <= 1'b0;
      rtEnable_7 <= 1'b0;
      rtType_0 <= 3'b000;
      rtType_1 <= 3'b000;
      rtType_2 <= 3'b000;
      rtType_3 <= 3'b000;
      rtType_4 <= 3'b000;
      rtType_5 <= 3'b000;
      rtType_6 <= 3'b000;
      rtType_7 <= 3'b000;
      rtId_0 <= 6'h0;
      rtId_1 <= 6'h0;
      rtId_2 <= 6'h0;
      rtId_3 <= 6'h0;
      rtId_4 <= 6'h0;
      rtId_5 <= 6'h0;
      rtId_6 <= 6'h0;
      rtId_7 <= 6'h0;
      rtPort_0 <= 3'b000;
      rtPort_1 <= 3'b000;
      rtPort_2 <= 3'b000;
      rtPort_3 <= 3'b000;
      rtPort_4 <= 3'b000;
      rtPort_5 <= 3'b000;
      rtPort_6 <= 3'b000;
      rtPort_7 <= 3'b000;
      sendState_1 <= SendState_IDLE;
      regTarget <= 6'h0;
      regType <= 3'b000;
      regPayload <= 128'h0;
      regPort <= 2'b00;
      errorRouteFail <= 1'b0;
    end else begin
      if(io_route_wr) begin
        if(_zz_1[0]) begin
          rtEnable_0 <= _zz_rtEnable_0;
        end
        if(_zz_1[1]) begin
          rtEnable_1 <= _zz_rtEnable_0;
        end
        if(_zz_1[2]) begin
          rtEnable_2 <= _zz_rtEnable_0;
        end
        if(_zz_1[3]) begin
          rtEnable_3 <= _zz_rtEnable_0;
        end
        if(_zz_1[4]) begin
          rtEnable_4 <= _zz_rtEnable_0;
        end
        if(_zz_1[5]) begin
          rtEnable_5 <= _zz_rtEnable_0;
        end
        if(_zz_1[6]) begin
          rtEnable_6 <= _zz_rtEnable_0;
        end
        if(_zz_1[7]) begin
          rtEnable_7 <= _zz_rtEnable_0;
        end
        if(_zz_2[0]) begin
          rtType_0 <= _zz_rtType_0;
        end
        if(_zz_2[1]) begin
          rtType_1 <= _zz_rtType_0;
        end
        if(_zz_2[2]) begin
          rtType_2 <= _zz_rtType_0;
        end
        if(_zz_2[3]) begin
          rtType_3 <= _zz_rtType_0;
        end
        if(_zz_2[4]) begin
          rtType_4 <= _zz_rtType_0;
        end
        if(_zz_2[5]) begin
          rtType_5 <= _zz_rtType_0;
        end
        if(_zz_2[6]) begin
          rtType_6 <= _zz_rtType_0;
        end
        if(_zz_2[7]) begin
          rtType_7 <= _zz_rtType_0;
        end
        if(_zz_3[0]) begin
          rtId_0 <= _zz_rtId_0;
        end
        if(_zz_3[1]) begin
          rtId_1 <= _zz_rtId_0;
        end
        if(_zz_3[2]) begin
          rtId_2 <= _zz_rtId_0;
        end
        if(_zz_3[3]) begin
          rtId_3 <= _zz_rtId_0;
        end
        if(_zz_3[4]) begin
          rtId_4 <= _zz_rtId_0;
        end
        if(_zz_3[5]) begin
          rtId_5 <= _zz_rtId_0;
        end
        if(_zz_3[6]) begin
          rtId_6 <= _zz_rtId_0;
        end
        if(_zz_3[7]) begin
          rtId_7 <= _zz_rtId_0;
        end
        if(_zz_4[0]) begin
          rtPort_0 <= _zz_rtPort_0;
        end
        if(_zz_4[1]) begin
          rtPort_1 <= _zz_rtPort_0;
        end
        if(_zz_4[2]) begin
          rtPort_2 <= _zz_rtPort_0;
        end
        if(_zz_4[3]) begin
          rtPort_3 <= _zz_rtPort_0;
        end
        if(_zz_4[4]) begin
          rtPort_4 <= _zz_rtPort_0;
        end
        if(_zz_4[5]) begin
          rtPort_5 <= _zz_rtPort_0;
        end
        if(_zz_4[6]) begin
          rtPort_6 <= _zz_rtPort_0;
        end
        if(_zz_4[7]) begin
          rtPort_7 <= _zz_rtPort_0;
        end
      end
      case(sendState_1)
        SendState_IDLE : begin
          if(io_send_req) begin
            regTarget <= io_send_target;
            regType <= io_send_type;
            regPayload <= io_send_payload;
            sendState_1 <= SendState_ROUTE_LOOKUP;
          end
        end
        SendState_ROUTE_LOOKUP : begin
          if(when_MsgInterface_l159) begin
            errorRouteFail <= 1'b1;
            sendState_1 <= SendState_IDLE;
          end else begin
            regPort <= _zz_regPort[1 : 0];
            sendState_1 <= SendState_TX_ENQUEUE;
          end
        end
        default : begin
          if(!when_MsgInterface_l178) begin
            sendState_1 <= SendState_IDLE;
          end
        end
      endcase
    end
  end


endmodule

module MsgFifo_4 (
  input  wire          io_push,
  input  wire [143:0]  io_pushData,
  input  wire          io_pop,
  output wire [143:0]  io_popData,
  output wire          io_full,
  output wire          io_empty,
  output wire [3:0]    io_count,
  input  wire          clk,
  input  wire          reset
);

  wire       [143:0]  mem_spinal_port0;
  wire       [2:0]    _zz_wrPtr;
  wire       [2:0]    _zz_rdPtr;
  reg                 _zz_1;
  reg        [2:0]    wrPtr;
  reg        [2:0]    rdPtr;
  reg        [3:0]    cnt;
  wire                when_MsgFifo_l26;
  wire                when_MsgFifo_l29;
  wire                when_MsgFifo_l32;
  wire                when_MsgFifo_l34;
  (* ram_style = "distributed" *) reg [143:0] mem [0:7];

  assign _zz_wrPtr = (wrPtr + 3'b001);
  assign _zz_rdPtr = (rdPtr + 3'b001);
  assign mem_spinal_port0 = mem[rdPtr];
  always @(posedge clk) begin
    if(_zz_1) begin
      mem[wrPtr] <= io_pushData;
    end
  end

  always @(*) begin
    _zz_1 = 1'b0;
    if(when_MsgFifo_l26) begin
      _zz_1 = 1'b1;
    end
  end

  assign io_full = (cnt == 4'b1000);
  assign io_empty = (cnt == 4'b0000);
  assign io_count = cnt;
  assign io_popData = mem_spinal_port0;
  assign when_MsgFifo_l26 = (io_push && (! io_full));
  assign when_MsgFifo_l29 = ((! io_pop) || io_empty);
  assign when_MsgFifo_l32 = (io_pop && (! io_empty));
  assign when_MsgFifo_l34 = ((! io_push) || io_full);
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      wrPtr <= 3'b000;
      rdPtr <= 3'b000;
      cnt <= 4'b0000;
    end else begin
      if(when_MsgFifo_l26) begin
        wrPtr <= ((wrPtr == 3'b111) ? 3'b000 : _zz_wrPtr);
        if(when_MsgFifo_l29) begin
          cnt <= (cnt + 4'b0001);
        end
      end
      if(when_MsgFifo_l32) begin
        rdPtr <= ((rdPtr == 3'b111) ? 3'b000 : _zz_rdPtr);
        if(when_MsgFifo_l34) begin
          cnt <= (cnt - 4'b0001);
        end
      end
    end
  end


endmodule

//MsgFifo_3 replaced by MsgFifo

//MsgFifo_2 replaced by MsgFifo

//MsgFifo_1 replaced by MsgFifo

module MsgFifo (
  input  wire          io_push,
  input  wire [143:0]  io_pushData,
  input  wire          io_pop,
  output wire [143:0]  io_popData,
  output wire          io_full,
  output wire          io_empty,
  output wire [2:0]    io_count,
  input  wire          clk,
  input  wire          reset
);

  wire       [143:0]  mem_spinal_port0;
  wire       [1:0]    _zz_wrPtr;
  wire       [1:0]    _zz_rdPtr;
  reg                 _zz_1;
  reg        [1:0]    wrPtr;
  reg        [1:0]    rdPtr;
  reg        [2:0]    cnt;
  wire                when_MsgFifo_l26;
  wire                when_MsgFifo_l29;
  wire                when_MsgFifo_l32;
  wire                when_MsgFifo_l34;
  (* ram_style = "distributed" *) reg [143:0] mem [0:3];

  assign _zz_wrPtr = (wrPtr + 2'b01);
  assign _zz_rdPtr = (rdPtr + 2'b01);
  assign mem_spinal_port0 = mem[rdPtr];
  always @(posedge clk) begin
    if(_zz_1) begin
      mem[wrPtr] <= io_pushData;
    end
  end

  always @(*) begin
    _zz_1 = 1'b0;
    if(when_MsgFifo_l26) begin
      _zz_1 = 1'b1;
    end
  end

  assign io_full = (cnt == 3'b100);
  assign io_empty = (cnt == 3'b000);
  assign io_count = cnt;
  assign io_popData = mem_spinal_port0;
  assign when_MsgFifo_l26 = (io_push && (! io_full));
  assign when_MsgFifo_l29 = ((! io_pop) || io_empty);
  assign when_MsgFifo_l32 = (io_pop && (! io_empty));
  assign when_MsgFifo_l34 = ((! io_push) || io_full);
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      wrPtr <= 2'b00;
      rdPtr <= 2'b00;
      cnt <= 3'b000;
    end else begin
      if(when_MsgFifo_l26) begin
        wrPtr <= ((wrPtr == 2'b11) ? 2'b00 : _zz_wrPtr);
        if(when_MsgFifo_l29) begin
          cnt <= (cnt + 3'b001);
        end
      end
      if(when_MsgFifo_l32) begin
        rdPtr <= ((rdPtr == 2'b11) ? 2'b00 : _zz_rdPtr);
        if(when_MsgFifo_l34) begin
          cnt <= (cnt - 3'b001);
        end
      end
    end
  end


endmodule
