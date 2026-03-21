// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : UartCtrl
// Git hash  : 81131dee9f0310581e40cfc168c81758ea7038ee

`timescale 1ns/1ps

module UartCtrl (
  input  wire          io_axi_aw_valid,
  output wire          io_axi_aw_ready,
  input  wire [7:0]    io_axi_aw_payload_addr,
  input  wire [2:0]    io_axi_aw_payload_prot,
  input  wire          io_axi_w_valid,
  output wire          io_axi_w_ready,
  input  wire [31:0]   io_axi_w_payload_data,
  input  wire [3:0]    io_axi_w_payload_strb,
  output wire          io_axi_b_valid,
  input  wire          io_axi_b_ready,
  output wire [1:0]    io_axi_b_payload_resp,
  input  wire          io_axi_ar_valid,
  output wire          io_axi_ar_ready,
  input  wire [7:0]    io_axi_ar_payload_addr,
  input  wire [2:0]    io_axi_ar_payload_prot,
  output wire          io_axi_r_valid,
  input  wire          io_axi_r_ready,
  output wire [31:0]   io_axi_r_payload_data,
  output wire [1:0]    io_axi_r_payload_resp,
  output wire          io_uart_tx,
  input  wire          io_uart_rx,
  output wire          io_irq,
  input  wire          clk,
  input  wire          reset
);

  wire       [7:0]    txMem_spinal_port1;
  wire       [7:0]    rxMem_spinal_port1;
  wire       [14:0]   _zz_rxHalfCnt;
  reg                 _zz_1;
  reg                 _zz_2;
  reg        [15:0]   baudDiv;
  reg        [15:0]   baudCnt;
  wire                baudTick;
  wire                when_UartCtrl_l38;
  reg        [2:0]    txWPtr;
  reg        [2:0]    txRPtr;
  reg        [3:0]    txCount;
  wire                txFull;
  wire                txEmpty;
  wire                txReady;
  reg                 txFifoPush;
  reg        [7:0]    txFifoData;
  reg                 txPop;
  wire                when_UartCtrl_l65;
  reg        [3:0]    txState;
  reg        [7:0]    txShift;
  reg        [3:0]    txBitCount;
  reg                 txPinVal;
  wire                when_UartCtrl_l82;
  wire                when_UartCtrl_l85;
  wire                when_UartCtrl_l94;
  wire                when_UartCtrl_l95;
  wire                when_UartCtrl_l110;
  wire                when_UartCtrl_l102;
  wire                when_UartCtrl_l107;
  wire                when_UartCtrl_l117;
  wire                when_UartCtrl_l126;
  wire                when_UartCtrl_l128;
  reg        [2:0]    rxWPtr;
  reg        [2:0]    rxRPtr;
  reg        [3:0]    rxCount;
  wire                rxFull;
  wire                rxEmpty;
  wire                rxValid;
  reg                 rxFifoPush;
  reg        [7:0]    rxFifoData;
  wire                when_UartCtrl_l151;
  reg                 rxFifoPop;
  wire       [7:0]    rxFifoRdata;
  wire                when_UartCtrl_l162;
  wire                when_UartCtrl_l169;
  wire                when_UartCtrl_l171;
  wire                when_UartCtrl_l173;
  reg                 rxSync1;
  reg                 rxSync2;
  reg                 rxPrev;
  reg        [3:0]    rxState;
  reg        [7:0]    rxShift;
  reg        [3:0]    rxBitCount;
  reg        [15:0]   rxHalfCnt;
  wire                rxHalfTick;
  reg        [15:0]   rxBaudCnt;
  wire                rxBaudTick;
  wire                when_UartCtrl_l204;
  wire                when_UartCtrl_l214;
  wire                when_UartCtrl_l216;
  wire                when_UartCtrl_l232;
  wire                factory_readErrorFlag;
  wire                factory_writeErrorFlag;
  wire                factory_readHaltRequest;
  wire                factory_writeHaltRequest;
  wire                factory_writeJoinEvent_valid;
  wire                factory_writeJoinEvent_ready;
  wire                factory_writeOccur;
  reg        [1:0]    factory_writeRsp_resp;
  wire                factory_writeJoinEvent_translated_valid;
  wire                factory_writeJoinEvent_translated_ready;
  wire       [1:0]    factory_writeJoinEvent_translated_payload_resp;
  wire                _zz_factory_writeJoinEvent_translated_ready;
  wire                factory_writeJoinEvent_translated_haltWhen_valid;
  wire                factory_writeJoinEvent_translated_haltWhen_ready;
  wire       [1:0]    factory_writeJoinEvent_translated_haltWhen_payload_resp;
  wire                factory_writeJoinEvent_translated_haltWhen_halfPipe_valid;
  wire                factory_writeJoinEvent_translated_haltWhen_halfPipe_ready;
  wire       [1:0]    factory_writeJoinEvent_translated_haltWhen_halfPipe_payload_resp;
  reg                 factory_writeJoinEvent_translated_haltWhen_rValid;
  wire                factory_writeJoinEvent_translated_haltWhen_halfPipe_fire;
  reg        [1:0]    factory_writeJoinEvent_translated_haltWhen_rData_resp;
  wire                factory_readDataStage_valid;
  wire                factory_readDataStage_ready;
  wire       [7:0]    factory_readDataStage_payload_addr;
  wire       [2:0]    factory_readDataStage_payload_prot;
  reg                 io_axi_ar_rValid;
  wire                factory_readDataStage_fire;
  reg        [7:0]    io_axi_ar_rData_addr;
  reg        [2:0]    io_axi_ar_rData_prot;
  reg        [31:0]   factory_readRsp_data;
  reg        [1:0]    factory_readRsp_resp;
  wire                _zz_factory_readDataStage_ready;
  wire                factory_readDataStage_haltWhen_valid;
  wire                factory_readDataStage_haltWhen_ready;
  wire       [7:0]    factory_readDataStage_haltWhen_payload_addr;
  wire       [2:0]    factory_readDataStage_haltWhen_payload_prot;
  wire                factory_readDataStage_haltWhen_translated_valid;
  wire                factory_readDataStage_haltWhen_translated_ready;
  wire       [31:0]   factory_readDataStage_haltWhen_translated_payload_data;
  wire       [1:0]    factory_readDataStage_haltWhen_translated_payload_resp;
  wire       [7:0]    factory_readAddressMasked;
  wire       [7:0]    factory_writeAddressMasked;
  wire                factory_readOccur;
  wire       [31:0]   statusReg;
  wire                when_UartCtrl_l285;
  reg        [7:0]    rxDataReg;
  wire                readFireRxData;
  (* ram_style = "distributed" *) reg [7:0] txMem [0:7];
  (* ram_style = "distributed" *) reg [7:0] rxMem [0:7];

  assign _zz_rxHalfCnt = (baudDiv >>> 1'd1);
  always @(posedge clk) begin
    if(_zz_2) begin
      txMem[txWPtr] <= txFifoData;
    end
  end

  assign txMem_spinal_port1 = txMem[txRPtr];
  always @(posedge clk) begin
    if(_zz_1) begin
      rxMem[rxWPtr] <= rxFifoData;
    end
  end

  assign rxMem_spinal_port1 = rxMem[rxRPtr];
  always @(*) begin
    _zz_1 = 1'b0;
    if(when_UartCtrl_l151) begin
      _zz_1 = 1'b1;
    end
  end

  always @(*) begin
    _zz_2 = 1'b0;
    if(when_UartCtrl_l65) begin
      _zz_2 = 1'b1;
    end
  end

  assign baudTick = (baudCnt == 16'h0);
  assign when_UartCtrl_l38 = (baudCnt == 16'h0);
  assign txFull = (txCount == 4'b1000);
  assign txEmpty = (txCount == 4'b0000);
  assign txReady = (! txFull);
  always @(*) begin
    txFifoPush = 1'b0;
    if(when_UartCtrl_l285) begin
      txFifoPush = 1'b1;
    end
  end

  always @(*) begin
    txFifoData = 8'h0;
    if(when_UartCtrl_l285) begin
      txFifoData = io_axi_w_payload_data[7 : 0];
    end
  end

  always @(*) begin
    txPop = 1'b0;
    if(when_UartCtrl_l94) begin
      if(when_UartCtrl_l95) begin
        txPop = 1'b1;
      end
    end
  end

  assign when_UartCtrl_l65 = (txFifoPush && (! txFull));
  always @(*) begin
    txPinVal = 1'b1;
    if(when_UartCtrl_l82) begin
      txPinVal = 1'b0;
    end else begin
      if(when_UartCtrl_l85) begin
        txPinVal = txShift[0];
      end
    end
  end

  assign when_UartCtrl_l82 = (txState == 4'b0001);
  assign when_UartCtrl_l85 = ((4'b0010 <= txState) && (txState <= 4'b1001));
  assign io_uart_tx = txPinVal;
  assign when_UartCtrl_l94 = (txState == 4'b0000);
  assign when_UartCtrl_l95 = ((! txEmpty) && baudTick);
  assign when_UartCtrl_l110 = (txBitCount == 4'b0111);
  assign when_UartCtrl_l102 = (txState == 4'b0001);
  assign when_UartCtrl_l107 = ((4'b0010 <= txState) && (txState <= 4'b1001));
  assign when_UartCtrl_l117 = (txState == 4'b1010);
  assign when_UartCtrl_l126 = ((txFifoPush && (! txFull)) && txPop);
  assign when_UartCtrl_l128 = (txFifoPush && (! txFull));
  assign rxFull = (rxCount == 4'b1000);
  assign rxEmpty = (rxCount == 4'b0000);
  assign rxValid = (! rxEmpty);
  always @(*) begin
    rxFifoPush = 1'b0;
    case(rxState)
      4'b0000 : begin
      end
      4'b0001 : begin
      end
      4'b1010 : begin
        if(rxBaudTick) begin
          if(rxSync2) begin
            rxFifoPush = 1'b1;
          end
        end
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    rxFifoData = 8'h0;
    case(rxState)
      4'b0000 : begin
      end
      4'b0001 : begin
      end
      4'b1010 : begin
        if(rxBaudTick) begin
          if(rxSync2) begin
            rxFifoData = rxShift;
          end
        end
      end
      default : begin
      end
    endcase
  end

  assign when_UartCtrl_l151 = (rxFifoPush && (! rxFull));
  always @(*) begin
    rxFifoPop = 1'b0;
    if(readFireRxData) begin
      rxFifoPop = 1'b1;
    end
  end

  assign rxFifoRdata = rxMem_spinal_port1;
  assign when_UartCtrl_l162 = (rxFifoPop && (! rxEmpty));
  assign when_UartCtrl_l169 = (((rxFifoPush && (! rxFull)) && rxFifoPop) && (! rxEmpty));
  assign when_UartCtrl_l171 = (rxFifoPush && (! rxFull));
  assign when_UartCtrl_l173 = (rxFifoPop && (! rxEmpty));
  assign rxHalfTick = (rxHalfCnt == 16'h0);
  assign rxBaudTick = (rxBaudCnt == 16'h0);
  assign when_UartCtrl_l204 = (rxPrev && (! rxSync2));
  assign when_UartCtrl_l214 = (rxHalfCnt == 16'h0);
  assign when_UartCtrl_l216 = (! rxSync2);
  assign when_UartCtrl_l232 = (rxBitCount == 4'b0111);
  assign factory_readErrorFlag = 1'b0;
  assign factory_writeErrorFlag = 1'b0;
  assign factory_readHaltRequest = 1'b0;
  assign factory_writeHaltRequest = 1'b0;
  assign factory_writeOccur = (factory_writeJoinEvent_valid && factory_writeJoinEvent_ready);
  assign factory_writeJoinEvent_valid = (io_axi_aw_valid && io_axi_w_valid);
  assign io_axi_aw_ready = factory_writeOccur;
  assign io_axi_w_ready = factory_writeOccur;
  assign factory_writeJoinEvent_translated_valid = factory_writeJoinEvent_valid;
  assign factory_writeJoinEvent_ready = factory_writeJoinEvent_translated_ready;
  assign factory_writeJoinEvent_translated_payload_resp = factory_writeRsp_resp;
  assign _zz_factory_writeJoinEvent_translated_ready = (! factory_writeHaltRequest);
  assign factory_writeJoinEvent_translated_haltWhen_valid = (factory_writeJoinEvent_translated_valid && _zz_factory_writeJoinEvent_translated_ready);
  assign factory_writeJoinEvent_translated_ready = (factory_writeJoinEvent_translated_haltWhen_ready && _zz_factory_writeJoinEvent_translated_ready);
  assign factory_writeJoinEvent_translated_haltWhen_payload_resp = factory_writeJoinEvent_translated_payload_resp;
  assign factory_writeJoinEvent_translated_haltWhen_halfPipe_fire = (factory_writeJoinEvent_translated_haltWhen_halfPipe_valid && factory_writeJoinEvent_translated_haltWhen_halfPipe_ready);
  assign factory_writeJoinEvent_translated_haltWhen_ready = (! factory_writeJoinEvent_translated_haltWhen_rValid);
  assign factory_writeJoinEvent_translated_haltWhen_halfPipe_valid = factory_writeJoinEvent_translated_haltWhen_rValid;
  assign factory_writeJoinEvent_translated_haltWhen_halfPipe_payload_resp = factory_writeJoinEvent_translated_haltWhen_rData_resp;
  assign io_axi_b_valid = factory_writeJoinEvent_translated_haltWhen_halfPipe_valid;
  assign factory_writeJoinEvent_translated_haltWhen_halfPipe_ready = io_axi_b_ready;
  assign io_axi_b_payload_resp = factory_writeJoinEvent_translated_haltWhen_halfPipe_payload_resp;
  assign factory_readDataStage_fire = (factory_readDataStage_valid && factory_readDataStage_ready);
  assign io_axi_ar_ready = (! io_axi_ar_rValid);
  assign factory_readDataStage_valid = io_axi_ar_rValid;
  assign factory_readDataStage_payload_addr = io_axi_ar_rData_addr;
  assign factory_readDataStage_payload_prot = io_axi_ar_rData_prot;
  assign _zz_factory_readDataStage_ready = (! factory_readHaltRequest);
  assign factory_readDataStage_haltWhen_valid = (factory_readDataStage_valid && _zz_factory_readDataStage_ready);
  assign factory_readDataStage_ready = (factory_readDataStage_haltWhen_ready && _zz_factory_readDataStage_ready);
  assign factory_readDataStage_haltWhen_payload_addr = factory_readDataStage_payload_addr;
  assign factory_readDataStage_haltWhen_payload_prot = factory_readDataStage_payload_prot;
  assign factory_readDataStage_haltWhen_translated_valid = factory_readDataStage_haltWhen_valid;
  assign factory_readDataStage_haltWhen_ready = factory_readDataStage_haltWhen_translated_ready;
  assign factory_readDataStage_haltWhen_translated_payload_data = factory_readRsp_data;
  assign factory_readDataStage_haltWhen_translated_payload_resp = factory_readRsp_resp;
  assign io_axi_r_valid = factory_readDataStage_haltWhen_translated_valid;
  assign factory_readDataStage_haltWhen_translated_ready = io_axi_r_ready;
  assign io_axi_r_payload_data = factory_readDataStage_haltWhen_translated_payload_data;
  assign io_axi_r_payload_resp = factory_readDataStage_haltWhen_translated_payload_resp;
  always @(*) begin
    if(factory_writeErrorFlag) begin
      factory_writeRsp_resp = 2'b10;
    end else begin
      factory_writeRsp_resp = 2'b00;
    end
  end

  always @(*) begin
    if(factory_readErrorFlag) begin
      factory_readRsp_resp = 2'b10;
    end else begin
      factory_readRsp_resp = 2'b00;
    end
  end

  always @(*) begin
    factory_readRsp_data = 32'h0;
    case(factory_readAddressMasked)
      8'h08 : begin
        factory_readRsp_data[31 : 0] = statusReg;
      end
      8'h0c : begin
        factory_readRsp_data[15 : 0] = baudDiv;
      end
      8'h04 : begin
        factory_readRsp_data[31 : 0] = {24'd0, rxDataReg};
      end
      default : begin
      end
    endcase
  end

  assign factory_readAddressMasked = (factory_readDataStage_payload_addr & (~ 8'h03));
  assign factory_writeAddressMasked = (io_axi_aw_payload_addr & (~ 8'h03));
  assign factory_readOccur = (io_axi_r_valid && io_axi_r_ready);
  assign statusReg = {{30'h0,rxValid},txReady};
  assign when_UartCtrl_l285 = ((((io_axi_w_valid && io_axi_w_ready) && io_axi_aw_valid) && io_axi_aw_ready) && (io_axi_aw_payload_addr[7 : 2] == 6'h0));
  assign readFireRxData = ((io_axi_ar_valid && io_axi_ar_ready) && (io_axi_ar_payload_addr[7 : 2] == 6'h01));
  assign io_irq = rxValid;
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      baudDiv <= 16'h043c;
      baudCnt <= 16'h0;
      txWPtr <= 3'b000;
      txRPtr <= 3'b000;
      txCount <= 4'b0000;
      txState <= 4'b0000;
      txShift <= 8'hff;
      txBitCount <= 4'b0000;
      rxWPtr <= 3'b000;
      rxRPtr <= 3'b000;
      rxCount <= 4'b0000;
      rxSync1 <= 1'b1;
      rxSync2 <= 1'b1;
      rxPrev <= 1'b1;
      rxState <= 4'b0000;
      rxShift <= 8'h0;
      rxBitCount <= 4'b0000;
      rxHalfCnt <= 16'h0;
      rxBaudCnt <= 16'h0;
      factory_writeJoinEvent_translated_haltWhen_rValid <= 1'b0;
      io_axi_ar_rValid <= 1'b0;
      rxDataReg <= 8'h0;
    end else begin
      if(when_UartCtrl_l38) begin
        baudCnt <= baudDiv;
      end else begin
        baudCnt <= (baudCnt - 16'h0001);
      end
      if(when_UartCtrl_l65) begin
        txWPtr <= (txWPtr + 3'b001);
      end
      if(when_UartCtrl_l94) begin
        if(when_UartCtrl_l95) begin
          txShift <= txMem_spinal_port1;
          txRPtr <= (txRPtr + 3'b001);
          txState <= 4'b0001;
          txBitCount <= 4'b0000;
        end
      end else begin
        if(when_UartCtrl_l102) begin
          if(baudTick) begin
            txState <= 4'b0010;
            txBitCount <= 4'b0000;
          end
        end else begin
          if(when_UartCtrl_l107) begin
            if(baudTick) begin
              txShift <= {1'b0,txShift[7 : 1]};
              if(when_UartCtrl_l110) begin
                txState <= 4'b1010;
              end else begin
                txBitCount <= (txBitCount + 4'b0001);
                txState <= (txState + 4'b0001);
              end
            end
          end else begin
            if(when_UartCtrl_l117) begin
              if(baudTick) begin
                txState <= 4'b0000;
              end
            end
          end
        end
      end
      if(!when_UartCtrl_l126) begin
        if(when_UartCtrl_l128) begin
          txCount <= (txCount + 4'b0001);
        end else begin
          if(txPop) begin
            txCount <= (txCount - 4'b0001);
          end
        end
      end
      if(when_UartCtrl_l151) begin
        rxWPtr <= (rxWPtr + 3'b001);
      end
      if(when_UartCtrl_l162) begin
        rxRPtr <= (rxRPtr + 3'b001);
      end
      if(!when_UartCtrl_l169) begin
        if(when_UartCtrl_l171) begin
          rxCount <= (rxCount + 4'b0001);
        end else begin
          if(when_UartCtrl_l173) begin
            rxCount <= (rxCount - 4'b0001);
          end
        end
      end
      rxSync1 <= io_uart_rx;
      rxSync2 <= rxSync1;
      rxPrev <= rxSync2;
      case(rxState)
        4'b0000 : begin
          if(when_UartCtrl_l204) begin
            rxHalfCnt <= {1'd0, _zz_rxHalfCnt};
            rxBaudCnt <= baudDiv;
            rxBitCount <= 4'b0000;
            rxState <= 4'b0001;
          end
        end
        4'b0001 : begin
          if(when_UartCtrl_l214) begin
            if(when_UartCtrl_l216) begin
              rxState <= 4'b0010;
            end else begin
              rxState <= 4'b0000;
            end
          end else begin
            rxHalfCnt <= (rxHalfCnt - 16'h0001);
          end
        end
        4'b1010 : begin
          if(rxBaudTick) begin
            rxState <= 4'b0000;
          end else begin
            rxBaudCnt <= (rxBaudCnt - 16'h0001);
          end
        end
        default : begin
          if(rxBaudTick) begin
            rxShift <= {rxSync2,rxShift[7 : 1]};
            rxBitCount <= (rxBitCount + 4'b0001);
            rxBaudCnt <= baudDiv;
            if(when_UartCtrl_l232) begin
              rxState <= 4'b1010;
            end
          end else begin
            rxBaudCnt <= (rxBaudCnt - 16'h0001);
          end
        end
      endcase
      if(factory_writeJoinEvent_translated_haltWhen_valid) begin
        factory_writeJoinEvent_translated_haltWhen_rValid <= 1'b1;
      end
      if(factory_writeJoinEvent_translated_haltWhen_halfPipe_fire) begin
        factory_writeJoinEvent_translated_haltWhen_rValid <= 1'b0;
      end
      if(io_axi_ar_valid) begin
        io_axi_ar_rValid <= 1'b1;
      end
      if(factory_readDataStage_fire) begin
        io_axi_ar_rValid <= 1'b0;
      end
      if(readFireRxData) begin
        rxDataReg <= rxFifoRdata;
      end
      case(factory_writeAddressMasked)
        8'h0c : begin
          if(factory_writeOccur) begin
            baudDiv <= io_axi_w_payload_data[15 : 0];
          end
        end
        default : begin
        end
      endcase
    end
  end

  always @(posedge clk) begin
    if(factory_writeJoinEvent_translated_haltWhen_ready) begin
      factory_writeJoinEvent_translated_haltWhen_rData_resp <= factory_writeJoinEvent_translated_haltWhen_payload_resp;
    end
    if(io_axi_ar_ready) begin
      io_axi_ar_rData_addr <= io_axi_ar_payload_addr;
      io_axi_ar_rData_prot <= io_axi_ar_payload_prot;
    end
  end


endmodule
