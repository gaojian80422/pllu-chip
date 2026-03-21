// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : SpiFlashCtrl
// Git hash  : 4b09737f55d0297224ee7a1acc145ea4cf9b7411

`timescale 1ns/1ps

module SpiFlashCtrl (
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
  output wire          io_spi_clk,
  output wire          io_spi_mosi,
  input  wire          io_spi_miso,
  output wire          io_spi_cs_n,
  input  wire          clk,
  input  wire          reset
);

  reg        [15:0]   clkDiv;
  reg                 csReg;
  reg                 cpolReg;
  reg                 cphaReg;
  reg        [7:0]    txShift;
  reg        [7:0]    rxShift;
  reg        [7:0]    rxData;
  reg        [3:0]    bitCnt;
  reg                 rxValid;
  reg                 spiClk;
  reg        [15:0]   divCnt;
  wire                busy;
  wire                divTick;
  wire                when_SpiFlashCtrl_l66;
  wire                when_SpiFlashCtrl_l92;
  wire                when_SpiFlashCtrl_l95;
  wire                when_SpiFlashCtrl_l104;
  wire                when_SpiFlashCtrl_l111;
  wire                when_SpiFlashCtrl_l128;
  wire                when_SpiFlashCtrl_l135;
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
  wire       [31:0]   statusBits;
  wire                when_SpiFlashCtrl_l179;
  wire                when_SpiFlashCtrl_l188;
  wire       [31:0]   ctrlBits;

  assign busy = (bitCnt != 4'b0000);
  assign divTick = (divCnt == 16'h0);
  assign when_SpiFlashCtrl_l66 = (divCnt == 16'h0);
  assign when_SpiFlashCtrl_l92 = (busy && divTick);
  assign when_SpiFlashCtrl_l95 = (! cphaReg);
  assign when_SpiFlashCtrl_l104 = (! spiClk);
  assign when_SpiFlashCtrl_l111 = (bitCnt == 4'b0001);
  assign when_SpiFlashCtrl_l128 = (! spiClk);
  assign when_SpiFlashCtrl_l135 = (bitCnt == 4'b0001);
  assign io_spi_clk = (spiClk ^ cpolReg);
  assign io_spi_mosi = txShift[7];
  assign io_spi_cs_n = csReg;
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
      8'h04 : begin
        factory_readRsp_data[31 : 0] = statusBits;
      end
      8'h0c : begin
        factory_readRsp_data[15 : 0] = clkDiv;
      end
      8'h0 : begin
        factory_readRsp_data[31 : 0] = {24'd0, rxData};
      end
      8'h08 : begin
        factory_readRsp_data[31 : 0] = ctrlBits;
      end
      default : begin
      end
    endcase
  end

  assign factory_readAddressMasked = (factory_readDataStage_payload_addr & (~ 8'h03));
  assign factory_writeAddressMasked = (io_axi_aw_payload_addr & (~ 8'h03));
  assign factory_readOccur = (io_axi_r_valid && io_axi_r_ready);
  assign statusBits = {{30'h0,rxValid},busy};
  assign when_SpiFlashCtrl_l179 = (((((io_axi_w_valid && io_axi_w_ready) && io_axi_aw_valid) && io_axi_aw_ready) && (io_axi_aw_payload_addr[7 : 2] == 6'h0)) && (! busy));
  assign when_SpiFlashCtrl_l188 = ((((io_axi_w_valid && io_axi_w_ready) && io_axi_aw_valid) && io_axi_aw_ready) && (io_axi_aw_payload_addr[7 : 2] == 6'h02));
  assign ctrlBits = {{{29'h0,cphaReg},cpolReg},csReg};
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      clkDiv <= 16'h000a;
      csReg <= 1'b1;
      cpolReg <= 1'b0;
      cphaReg <= 1'b0;
      txShift <= 8'hff;
      rxShift <= 8'h0;
      rxData <= 8'h0;
      bitCnt <= 4'b0000;
      rxValid <= 1'b0;
      spiClk <= 1'b0;
      divCnt <= 16'h0;
      factory_writeJoinEvent_translated_haltWhen_rValid <= 1'b0;
      io_axi_ar_rValid <= 1'b0;
    end else begin
      if(busy) begin
        if(when_SpiFlashCtrl_l66) begin
          divCnt <= clkDiv;
        end else begin
          divCnt <= (divCnt - 16'h0001);
        end
      end else begin
        divCnt <= 16'h0;
      end
      if(when_SpiFlashCtrl_l92) begin
        spiClk <= (! spiClk);
        if(when_SpiFlashCtrl_l95) begin
          if(when_SpiFlashCtrl_l104) begin
            rxShift <= {rxShift[6 : 0],io_spi_miso};
          end else begin
            txShift <= {txShift[6 : 0],1'b0};
            bitCnt <= (bitCnt - 4'b0001);
            if(when_SpiFlashCtrl_l111) begin
              rxData <= rxShift;
              rxValid <= 1'b1;
            end
          end
        end else begin
          if(when_SpiFlashCtrl_l128) begin
            txShift <= {txShift[6 : 0],1'b0};
          end else begin
            rxShift <= {rxShift[6 : 0],io_spi_miso};
            bitCnt <= (bitCnt - 4'b0001);
            if(when_SpiFlashCtrl_l135) begin
              rxData <= {rxShift[6 : 0],io_spi_miso};
              rxValid <= 1'b1;
            end
          end
        end
      end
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
      if(when_SpiFlashCtrl_l179) begin
        txShift <= io_axi_w_payload_data[7 : 0];
        bitCnt <= 4'b1000;
        rxValid <= 1'b0;
        spiClk <= 1'b0;
        divCnt <= clkDiv;
      end
      if(when_SpiFlashCtrl_l188) begin
        csReg <= io_axi_w_payload_data[0];
        cpolReg <= io_axi_w_payload_data[1];
        cphaReg <= io_axi_w_payload_data[2];
      end
      case(factory_writeAddressMasked)
        8'h0c : begin
          if(factory_writeOccur) begin
            clkDiv <= io_axi_w_payload_data[15 : 0];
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
