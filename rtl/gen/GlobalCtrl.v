// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : GlobalCtrl
// Git hash  : 8ca1c9ed2fc6fcd70ae582b32452ee872ad2a9a9

`timescale 1ns/1ps

module GlobalCtrl (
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
  input  wire [31:0]   io_chipStatus,
  output wire [63:0]   io_plluEnable,
  output wire [63:0]   io_plluStart,
  output wire [63:0]   io_plluStop,
  input  wire [63:0]   io_errorMap,
  output wire [63:0]   io_barrierMask,
  input  wire [15:0]   io_temperature,
  output wire          io_wdtReload,
  output wire [15:0]   io_tempThreshold,
  input  wire          clk,
  input  wire          reset
);

  wire       [15:0]   _zz_factory_readRsp_data;
  wire       [15:0]   _zz_factory_readRsp_data_1;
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
  reg        [63:0]   enableReg;
  reg        [63:0]   startReg;
  wire                when_GlobalCtrl_l96;
  wire                when_GlobalCtrl_l99;
  reg        [63:0]   stopReg;
  wire                when_GlobalCtrl_l116;
  wire                when_GlobalCtrl_l119;
  reg        [63:0]   barrierReg;
  reg                 wdtReg;
  wire                when_GlobalCtrl_l159;
  reg        [15:0]   tempThresholdReg;
  wire                when_GlobalCtrl_l169;

  assign _zz_factory_readRsp_data = io_temperature;
  assign _zz_factory_readRsp_data_1 = tempThresholdReg;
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
      8'h0 : begin
        factory_readRsp_data[31 : 0] = 32'h504c4c55;
      end
      8'h04 : begin
        factory_readRsp_data[31 : 0] = io_chipStatus;
      end
      8'h08 : begin
        factory_readRsp_data[31 : 0] = enableReg[31 : 0];
      end
      8'h0c : begin
        factory_readRsp_data[31 : 0] = enableReg[63 : 32];
      end
      8'h20 : begin
        factory_readRsp_data[31 : 0] = io_errorMap[31 : 0];
      end
      8'h24 : begin
        factory_readRsp_data[31 : 0] = io_errorMap[63 : 32];
      end
      8'h28 : begin
        factory_readRsp_data[31 : 0] = barrierReg[31 : 0];
      end
      8'h2c : begin
        factory_readRsp_data[31 : 0] = barrierReg[63 : 32];
      end
      8'h30 : begin
        factory_readRsp_data[31 : 0] = {16'd0, _zz_factory_readRsp_data};
      end
      8'h38 : begin
        factory_readRsp_data[31 : 0] = {16'd0, _zz_factory_readRsp_data_1};
      end
      default : begin
      end
    endcase
  end

  assign factory_readAddressMasked = (factory_readDataStage_payload_addr & (~ 8'h03));
  assign factory_writeAddressMasked = (io_axi_aw_payload_addr & (~ 8'h03));
  assign factory_readOccur = (io_axi_r_valid && io_axi_r_ready);
  assign io_plluEnable = enableReg;
  assign when_GlobalCtrl_l96 = ((((io_axi_w_valid && io_axi_w_ready) && io_axi_aw_valid) && io_axi_aw_ready) && (io_axi_aw_payload_addr[7 : 2] == 6'h04));
  assign when_GlobalCtrl_l99 = ((((io_axi_w_valid && io_axi_w_ready) && io_axi_aw_valid) && io_axi_aw_ready) && (io_axi_aw_payload_addr[7 : 2] == 6'h05));
  assign io_plluStart = startReg;
  assign when_GlobalCtrl_l116 = ((((io_axi_w_valid && io_axi_w_ready) && io_axi_aw_valid) && io_axi_aw_ready) && (io_axi_aw_payload_addr[7 : 2] == 6'h06));
  assign when_GlobalCtrl_l119 = ((((io_axi_w_valid && io_axi_w_ready) && io_axi_aw_valid) && io_axi_aw_ready) && (io_axi_aw_payload_addr[7 : 2] == 6'h07));
  assign io_plluStop = stopReg;
  assign io_barrierMask = barrierReg;
  assign when_GlobalCtrl_l159 = ((((io_axi_w_valid && io_axi_w_ready) && io_axi_aw_valid) && io_axi_aw_ready) && (io_axi_aw_payload_addr[7 : 2] == 6'h0d));
  assign io_wdtReload = wdtReg;
  assign when_GlobalCtrl_l169 = ((((io_axi_w_valid && io_axi_w_ready) && io_axi_aw_valid) && io_axi_aw_ready) && (io_axi_aw_payload_addr[7 : 2] == 6'h0e));
  assign io_tempThreshold = tempThresholdReg;
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      factory_writeJoinEvent_translated_haltWhen_rValid <= 1'b0;
      io_axi_ar_rValid <= 1'b0;
      enableReg <= 64'h0;
      startReg <= 64'h0;
      stopReg <= 64'h0;
      barrierReg <= 64'h0;
      wdtReg <= 1'b0;
      tempThresholdReg <= 16'hffff;
    end else begin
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
      startReg <= 64'h0;
      if(when_GlobalCtrl_l96) begin
        startReg[31 : 0] <= io_axi_w_payload_data;
      end
      if(when_GlobalCtrl_l99) begin
        startReg[63 : 32] <= io_axi_w_payload_data[31 : 0];
      end
      stopReg <= 64'h0;
      if(when_GlobalCtrl_l116) begin
        stopReg[31 : 0] <= io_axi_w_payload_data;
      end
      if(when_GlobalCtrl_l119) begin
        stopReg[63 : 32] <= io_axi_w_payload_data[31 : 0];
      end
      wdtReg <= 1'b0;
      if(when_GlobalCtrl_l159) begin
        wdtReg <= 1'b1;
      end
      if(when_GlobalCtrl_l169) begin
        tempThresholdReg <= io_axi_w_payload_data[15 : 0];
      end
      case(factory_writeAddressMasked)
        8'h08 : begin
          if(factory_writeOccur) begin
            enableReg[31 : 0] <= io_axi_w_payload_data[31 : 0];
          end
        end
        8'h0c : begin
          if(factory_writeOccur) begin
            enableReg[63 : 32] <= io_axi_w_payload_data[31 : 0];
          end
        end
        8'h28 : begin
          if(factory_writeOccur) begin
            barrierReg[31 : 0] <= io_axi_w_payload_data[31 : 0];
          end
        end
        8'h2c : begin
          if(factory_writeOccur) begin
            barrierReg[63 : 32] <= io_axi_w_payload_data[31 : 0];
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
