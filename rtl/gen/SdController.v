// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : SdController
// Git hash  : b05f20591af1fa6da9b426ea246e5b2935ea4b48

`timescale 1ns/1ps

module SdController (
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
  output wire          io_sd_clk,
  output wire          io_sd_cmd_out,
  input  wire          io_sd_cmd_in,
  output wire          io_sd_cmd_oe,
  output wire [3:0]    io_sd_dat_out,
  input  wire [3:0]    io_sd_dat_in,
  output wire          io_sd_dat_oe,
  input  wire          io_sd_card_detect,
  output wire          io_irq,
  input  wire          clk,
  input  wire          reset
);

  wire       [7:0]    clkDiv;
  reg        [7:0]    clkCnt;
  reg                 sdClkReg;
  wire                when_SdController_l52;
  reg        [5:0]    cmdReg;
  reg        [31:0]   argReg;
  wire       [31:0]   respReg;
  reg        [31:0]   dataAddr;
  reg        [15:0]   dataLen;
  reg        [1:0]    dataCtrl;
  reg                 busy;
  reg                 complete;
  reg                 errorReg;
  reg        [47:0]   cmdShift;
  reg        [5:0]    cmdBitCnt;
  wire                cmdSending;
  reg                 sdClkPrev;
  wire                sdClkRise;
  wire                when_SdController_l108;
  wire                when_SdController_l111;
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
  wire                when_SdController_l159;
  wire       [39:0]   _zz_cmdShift;
  wire       [6:0]    _zz_cmdShift_1;
  wire                _zz_cmdShift_2;
  reg        [6:0]    _zz_cmdShift_3;
  wire                _zz_cmdShift_4;
  reg        [6:0]    _zz_cmdShift_5;
  wire                _zz_cmdShift_6;
  reg        [6:0]    _zz_cmdShift_7;
  wire                _zz_cmdShift_8;
  reg        [6:0]    _zz_cmdShift_9;
  wire                _zz_cmdShift_10;
  reg        [6:0]    _zz_cmdShift_11;
  wire                _zz_cmdShift_12;
  reg        [6:0]    _zz_cmdShift_13;
  wire                _zz_cmdShift_14;
  reg        [6:0]    _zz_cmdShift_15;
  wire                _zz_cmdShift_16;
  reg        [6:0]    _zz_cmdShift_17;
  wire                _zz_cmdShift_18;
  reg        [6:0]    _zz_cmdShift_19;
  wire                _zz_cmdShift_20;
  reg        [6:0]    _zz_cmdShift_21;
  wire                _zz_cmdShift_22;
  reg        [6:0]    _zz_cmdShift_23;
  wire                _zz_cmdShift_24;
  reg        [6:0]    _zz_cmdShift_25;
  wire                _zz_cmdShift_26;
  reg        [6:0]    _zz_cmdShift_27;
  wire                _zz_cmdShift_28;
  reg        [6:0]    _zz_cmdShift_29;
  wire                _zz_cmdShift_30;
  reg        [6:0]    _zz_cmdShift_31;
  wire                _zz_cmdShift_32;
  reg        [6:0]    _zz_cmdShift_33;
  wire                _zz_cmdShift_34;
  reg        [6:0]    _zz_cmdShift_35;
  wire                _zz_cmdShift_36;
  reg        [6:0]    _zz_cmdShift_37;
  wire                _zz_cmdShift_38;
  reg        [6:0]    _zz_cmdShift_39;
  wire                _zz_cmdShift_40;
  reg        [6:0]    _zz_cmdShift_41;
  wire                _zz_cmdShift_42;
  reg        [6:0]    _zz_cmdShift_43;
  wire                _zz_cmdShift_44;
  reg        [6:0]    _zz_cmdShift_45;
  wire                _zz_cmdShift_46;
  reg        [6:0]    _zz_cmdShift_47;
  wire                _zz_cmdShift_48;
  reg        [6:0]    _zz_cmdShift_49;
  wire                _zz_cmdShift_50;
  reg        [6:0]    _zz_cmdShift_51;
  wire                _zz_cmdShift_52;
  reg        [6:0]    _zz_cmdShift_53;
  wire                _zz_cmdShift_54;
  reg        [6:0]    _zz_cmdShift_55;
  wire                _zz_cmdShift_56;
  reg        [6:0]    _zz_cmdShift_57;
  wire                _zz_cmdShift_58;
  reg        [6:0]    _zz_cmdShift_59;
  wire                _zz_cmdShift_60;
  reg        [6:0]    _zz_cmdShift_61;
  wire                _zz_cmdShift_62;
  reg        [6:0]    _zz_cmdShift_63;
  wire                _zz_cmdShift_64;
  reg        [6:0]    _zz_cmdShift_65;
  wire                _zz_cmdShift_66;
  reg        [6:0]    _zz_cmdShift_67;
  wire                _zz_cmdShift_68;
  reg        [6:0]    _zz_cmdShift_69;
  wire                _zz_cmdShift_70;
  reg        [6:0]    _zz_cmdShift_71;
  wire                _zz_cmdShift_72;
  reg        [6:0]    _zz_cmdShift_73;
  wire                _zz_cmdShift_74;
  reg        [6:0]    _zz_cmdShift_75;
  wire                _zz_cmdShift_76;
  reg        [6:0]    _zz_cmdShift_77;
  wire                _zz_cmdShift_78;
  reg        [6:0]    _zz_cmdShift_79;
  wire                _zz_cmdShift_80;
  reg        [6:0]    _zz_cmdShift_81;
  wire       [31:0]   cmdReadBits;
  wire                when_SdController_l183;
  wire       [31:0]   dataCtrlBits;

  assign clkDiv = 8'h9b;
  assign when_SdController_l52 = (clkCnt == 8'h0);
  assign io_sd_clk = sdClkReg;
  assign respReg = 32'h0;
  assign cmdSending = (cmdBitCnt != 6'h0);
  assign sdClkRise = (sdClkReg && (! sdClkPrev));
  assign when_SdController_l108 = (cmdSending && sdClkRise);
  assign when_SdController_l111 = (cmdBitCnt == 6'h01);
  assign io_sd_cmd_out = (cmdSending ? cmdShift[47] : 1'b1);
  assign io_sd_cmd_oe = cmdSending;
  assign io_sd_dat_out = 4'b0000;
  assign io_sd_dat_oe = 1'b0;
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
        factory_readRsp_data[31 : 0] = statusBits;
      end
      8'h08 : begin
        factory_readRsp_data[31 : 0] = argReg;
      end
      8'h0c : begin
        factory_readRsp_data[31 : 0] = respReg;
      end
      8'h10 : begin
        factory_readRsp_data[31 : 0] = dataAddr;
      end
      8'h14 : begin
        factory_readRsp_data[15 : 0] = dataLen;
      end
      8'h04 : begin
        factory_readRsp_data[31 : 0] = cmdReadBits;
      end
      8'h18 : begin
        factory_readRsp_data[31 : 0] = dataCtrlBits;
      end
      default : begin
      end
    endcase
  end

  assign factory_readAddressMasked = (factory_readDataStage_payload_addr & (~ 8'h03));
  assign factory_writeAddressMasked = (io_axi_aw_payload_addr & (~ 8'h03));
  assign factory_readOccur = (io_axi_r_valid && io_axi_r_ready);
  assign statusBits = {{{29'h0,errorReg},busy},io_sd_card_detect};
  assign when_SdController_l159 = (((((io_axi_w_valid && io_axi_w_ready) && io_axi_aw_valid) && io_axi_aw_ready) && (io_axi_aw_payload_addr[7 : 2] == 6'h01)) && (! busy));
  assign _zz_cmdShift = {{2'b01,io_axi_w_payload_data[5 : 0]},argReg};
  assign _zz_cmdShift_1 = 7'h0;
  assign _zz_cmdShift_2 = (_zz_cmdShift[39] ^ _zz_cmdShift_1[6]);
  always @(*) begin
    _zz_cmdShift_3[6] = _zz_cmdShift_1[5];
    _zz_cmdShift_3[5] = _zz_cmdShift_1[4];
    _zz_cmdShift_3[4] = _zz_cmdShift_1[3];
    _zz_cmdShift_3[3] = (_zz_cmdShift_1[2] ^ _zz_cmdShift_2);
    _zz_cmdShift_3[2] = _zz_cmdShift_1[1];
    _zz_cmdShift_3[1] = _zz_cmdShift_1[0];
    _zz_cmdShift_3[0] = _zz_cmdShift_2;
  end

  assign _zz_cmdShift_4 = (_zz_cmdShift[38] ^ _zz_cmdShift_3[6]);
  always @(*) begin
    _zz_cmdShift_5[6] = _zz_cmdShift_3[5];
    _zz_cmdShift_5[5] = _zz_cmdShift_3[4];
    _zz_cmdShift_5[4] = _zz_cmdShift_3[3];
    _zz_cmdShift_5[3] = (_zz_cmdShift_3[2] ^ _zz_cmdShift_4);
    _zz_cmdShift_5[2] = _zz_cmdShift_3[1];
    _zz_cmdShift_5[1] = _zz_cmdShift_3[0];
    _zz_cmdShift_5[0] = _zz_cmdShift_4;
  end

  assign _zz_cmdShift_6 = (_zz_cmdShift[37] ^ _zz_cmdShift_5[6]);
  always @(*) begin
    _zz_cmdShift_7[6] = _zz_cmdShift_5[5];
    _zz_cmdShift_7[5] = _zz_cmdShift_5[4];
    _zz_cmdShift_7[4] = _zz_cmdShift_5[3];
    _zz_cmdShift_7[3] = (_zz_cmdShift_5[2] ^ _zz_cmdShift_6);
    _zz_cmdShift_7[2] = _zz_cmdShift_5[1];
    _zz_cmdShift_7[1] = _zz_cmdShift_5[0];
    _zz_cmdShift_7[0] = _zz_cmdShift_6;
  end

  assign _zz_cmdShift_8 = (_zz_cmdShift[36] ^ _zz_cmdShift_7[6]);
  always @(*) begin
    _zz_cmdShift_9[6] = _zz_cmdShift_7[5];
    _zz_cmdShift_9[5] = _zz_cmdShift_7[4];
    _zz_cmdShift_9[4] = _zz_cmdShift_7[3];
    _zz_cmdShift_9[3] = (_zz_cmdShift_7[2] ^ _zz_cmdShift_8);
    _zz_cmdShift_9[2] = _zz_cmdShift_7[1];
    _zz_cmdShift_9[1] = _zz_cmdShift_7[0];
    _zz_cmdShift_9[0] = _zz_cmdShift_8;
  end

  assign _zz_cmdShift_10 = (_zz_cmdShift[35] ^ _zz_cmdShift_9[6]);
  always @(*) begin
    _zz_cmdShift_11[6] = _zz_cmdShift_9[5];
    _zz_cmdShift_11[5] = _zz_cmdShift_9[4];
    _zz_cmdShift_11[4] = _zz_cmdShift_9[3];
    _zz_cmdShift_11[3] = (_zz_cmdShift_9[2] ^ _zz_cmdShift_10);
    _zz_cmdShift_11[2] = _zz_cmdShift_9[1];
    _zz_cmdShift_11[1] = _zz_cmdShift_9[0];
    _zz_cmdShift_11[0] = _zz_cmdShift_10;
  end

  assign _zz_cmdShift_12 = (_zz_cmdShift[34] ^ _zz_cmdShift_11[6]);
  always @(*) begin
    _zz_cmdShift_13[6] = _zz_cmdShift_11[5];
    _zz_cmdShift_13[5] = _zz_cmdShift_11[4];
    _zz_cmdShift_13[4] = _zz_cmdShift_11[3];
    _zz_cmdShift_13[3] = (_zz_cmdShift_11[2] ^ _zz_cmdShift_12);
    _zz_cmdShift_13[2] = _zz_cmdShift_11[1];
    _zz_cmdShift_13[1] = _zz_cmdShift_11[0];
    _zz_cmdShift_13[0] = _zz_cmdShift_12;
  end

  assign _zz_cmdShift_14 = (_zz_cmdShift[33] ^ _zz_cmdShift_13[6]);
  always @(*) begin
    _zz_cmdShift_15[6] = _zz_cmdShift_13[5];
    _zz_cmdShift_15[5] = _zz_cmdShift_13[4];
    _zz_cmdShift_15[4] = _zz_cmdShift_13[3];
    _zz_cmdShift_15[3] = (_zz_cmdShift_13[2] ^ _zz_cmdShift_14);
    _zz_cmdShift_15[2] = _zz_cmdShift_13[1];
    _zz_cmdShift_15[1] = _zz_cmdShift_13[0];
    _zz_cmdShift_15[0] = _zz_cmdShift_14;
  end

  assign _zz_cmdShift_16 = (_zz_cmdShift[32] ^ _zz_cmdShift_15[6]);
  always @(*) begin
    _zz_cmdShift_17[6] = _zz_cmdShift_15[5];
    _zz_cmdShift_17[5] = _zz_cmdShift_15[4];
    _zz_cmdShift_17[4] = _zz_cmdShift_15[3];
    _zz_cmdShift_17[3] = (_zz_cmdShift_15[2] ^ _zz_cmdShift_16);
    _zz_cmdShift_17[2] = _zz_cmdShift_15[1];
    _zz_cmdShift_17[1] = _zz_cmdShift_15[0];
    _zz_cmdShift_17[0] = _zz_cmdShift_16;
  end

  assign _zz_cmdShift_18 = (_zz_cmdShift[31] ^ _zz_cmdShift_17[6]);
  always @(*) begin
    _zz_cmdShift_19[6] = _zz_cmdShift_17[5];
    _zz_cmdShift_19[5] = _zz_cmdShift_17[4];
    _zz_cmdShift_19[4] = _zz_cmdShift_17[3];
    _zz_cmdShift_19[3] = (_zz_cmdShift_17[2] ^ _zz_cmdShift_18);
    _zz_cmdShift_19[2] = _zz_cmdShift_17[1];
    _zz_cmdShift_19[1] = _zz_cmdShift_17[0];
    _zz_cmdShift_19[0] = _zz_cmdShift_18;
  end

  assign _zz_cmdShift_20 = (_zz_cmdShift[30] ^ _zz_cmdShift_19[6]);
  always @(*) begin
    _zz_cmdShift_21[6] = _zz_cmdShift_19[5];
    _zz_cmdShift_21[5] = _zz_cmdShift_19[4];
    _zz_cmdShift_21[4] = _zz_cmdShift_19[3];
    _zz_cmdShift_21[3] = (_zz_cmdShift_19[2] ^ _zz_cmdShift_20);
    _zz_cmdShift_21[2] = _zz_cmdShift_19[1];
    _zz_cmdShift_21[1] = _zz_cmdShift_19[0];
    _zz_cmdShift_21[0] = _zz_cmdShift_20;
  end

  assign _zz_cmdShift_22 = (_zz_cmdShift[29] ^ _zz_cmdShift_21[6]);
  always @(*) begin
    _zz_cmdShift_23[6] = _zz_cmdShift_21[5];
    _zz_cmdShift_23[5] = _zz_cmdShift_21[4];
    _zz_cmdShift_23[4] = _zz_cmdShift_21[3];
    _zz_cmdShift_23[3] = (_zz_cmdShift_21[2] ^ _zz_cmdShift_22);
    _zz_cmdShift_23[2] = _zz_cmdShift_21[1];
    _zz_cmdShift_23[1] = _zz_cmdShift_21[0];
    _zz_cmdShift_23[0] = _zz_cmdShift_22;
  end

  assign _zz_cmdShift_24 = (_zz_cmdShift[28] ^ _zz_cmdShift_23[6]);
  always @(*) begin
    _zz_cmdShift_25[6] = _zz_cmdShift_23[5];
    _zz_cmdShift_25[5] = _zz_cmdShift_23[4];
    _zz_cmdShift_25[4] = _zz_cmdShift_23[3];
    _zz_cmdShift_25[3] = (_zz_cmdShift_23[2] ^ _zz_cmdShift_24);
    _zz_cmdShift_25[2] = _zz_cmdShift_23[1];
    _zz_cmdShift_25[1] = _zz_cmdShift_23[0];
    _zz_cmdShift_25[0] = _zz_cmdShift_24;
  end

  assign _zz_cmdShift_26 = (_zz_cmdShift[27] ^ _zz_cmdShift_25[6]);
  always @(*) begin
    _zz_cmdShift_27[6] = _zz_cmdShift_25[5];
    _zz_cmdShift_27[5] = _zz_cmdShift_25[4];
    _zz_cmdShift_27[4] = _zz_cmdShift_25[3];
    _zz_cmdShift_27[3] = (_zz_cmdShift_25[2] ^ _zz_cmdShift_26);
    _zz_cmdShift_27[2] = _zz_cmdShift_25[1];
    _zz_cmdShift_27[1] = _zz_cmdShift_25[0];
    _zz_cmdShift_27[0] = _zz_cmdShift_26;
  end

  assign _zz_cmdShift_28 = (_zz_cmdShift[26] ^ _zz_cmdShift_27[6]);
  always @(*) begin
    _zz_cmdShift_29[6] = _zz_cmdShift_27[5];
    _zz_cmdShift_29[5] = _zz_cmdShift_27[4];
    _zz_cmdShift_29[4] = _zz_cmdShift_27[3];
    _zz_cmdShift_29[3] = (_zz_cmdShift_27[2] ^ _zz_cmdShift_28);
    _zz_cmdShift_29[2] = _zz_cmdShift_27[1];
    _zz_cmdShift_29[1] = _zz_cmdShift_27[0];
    _zz_cmdShift_29[0] = _zz_cmdShift_28;
  end

  assign _zz_cmdShift_30 = (_zz_cmdShift[25] ^ _zz_cmdShift_29[6]);
  always @(*) begin
    _zz_cmdShift_31[6] = _zz_cmdShift_29[5];
    _zz_cmdShift_31[5] = _zz_cmdShift_29[4];
    _zz_cmdShift_31[4] = _zz_cmdShift_29[3];
    _zz_cmdShift_31[3] = (_zz_cmdShift_29[2] ^ _zz_cmdShift_30);
    _zz_cmdShift_31[2] = _zz_cmdShift_29[1];
    _zz_cmdShift_31[1] = _zz_cmdShift_29[0];
    _zz_cmdShift_31[0] = _zz_cmdShift_30;
  end

  assign _zz_cmdShift_32 = (_zz_cmdShift[24] ^ _zz_cmdShift_31[6]);
  always @(*) begin
    _zz_cmdShift_33[6] = _zz_cmdShift_31[5];
    _zz_cmdShift_33[5] = _zz_cmdShift_31[4];
    _zz_cmdShift_33[4] = _zz_cmdShift_31[3];
    _zz_cmdShift_33[3] = (_zz_cmdShift_31[2] ^ _zz_cmdShift_32);
    _zz_cmdShift_33[2] = _zz_cmdShift_31[1];
    _zz_cmdShift_33[1] = _zz_cmdShift_31[0];
    _zz_cmdShift_33[0] = _zz_cmdShift_32;
  end

  assign _zz_cmdShift_34 = (_zz_cmdShift[23] ^ _zz_cmdShift_33[6]);
  always @(*) begin
    _zz_cmdShift_35[6] = _zz_cmdShift_33[5];
    _zz_cmdShift_35[5] = _zz_cmdShift_33[4];
    _zz_cmdShift_35[4] = _zz_cmdShift_33[3];
    _zz_cmdShift_35[3] = (_zz_cmdShift_33[2] ^ _zz_cmdShift_34);
    _zz_cmdShift_35[2] = _zz_cmdShift_33[1];
    _zz_cmdShift_35[1] = _zz_cmdShift_33[0];
    _zz_cmdShift_35[0] = _zz_cmdShift_34;
  end

  assign _zz_cmdShift_36 = (_zz_cmdShift[22] ^ _zz_cmdShift_35[6]);
  always @(*) begin
    _zz_cmdShift_37[6] = _zz_cmdShift_35[5];
    _zz_cmdShift_37[5] = _zz_cmdShift_35[4];
    _zz_cmdShift_37[4] = _zz_cmdShift_35[3];
    _zz_cmdShift_37[3] = (_zz_cmdShift_35[2] ^ _zz_cmdShift_36);
    _zz_cmdShift_37[2] = _zz_cmdShift_35[1];
    _zz_cmdShift_37[1] = _zz_cmdShift_35[0];
    _zz_cmdShift_37[0] = _zz_cmdShift_36;
  end

  assign _zz_cmdShift_38 = (_zz_cmdShift[21] ^ _zz_cmdShift_37[6]);
  always @(*) begin
    _zz_cmdShift_39[6] = _zz_cmdShift_37[5];
    _zz_cmdShift_39[5] = _zz_cmdShift_37[4];
    _zz_cmdShift_39[4] = _zz_cmdShift_37[3];
    _zz_cmdShift_39[3] = (_zz_cmdShift_37[2] ^ _zz_cmdShift_38);
    _zz_cmdShift_39[2] = _zz_cmdShift_37[1];
    _zz_cmdShift_39[1] = _zz_cmdShift_37[0];
    _zz_cmdShift_39[0] = _zz_cmdShift_38;
  end

  assign _zz_cmdShift_40 = (_zz_cmdShift[20] ^ _zz_cmdShift_39[6]);
  always @(*) begin
    _zz_cmdShift_41[6] = _zz_cmdShift_39[5];
    _zz_cmdShift_41[5] = _zz_cmdShift_39[4];
    _zz_cmdShift_41[4] = _zz_cmdShift_39[3];
    _zz_cmdShift_41[3] = (_zz_cmdShift_39[2] ^ _zz_cmdShift_40);
    _zz_cmdShift_41[2] = _zz_cmdShift_39[1];
    _zz_cmdShift_41[1] = _zz_cmdShift_39[0];
    _zz_cmdShift_41[0] = _zz_cmdShift_40;
  end

  assign _zz_cmdShift_42 = (_zz_cmdShift[19] ^ _zz_cmdShift_41[6]);
  always @(*) begin
    _zz_cmdShift_43[6] = _zz_cmdShift_41[5];
    _zz_cmdShift_43[5] = _zz_cmdShift_41[4];
    _zz_cmdShift_43[4] = _zz_cmdShift_41[3];
    _zz_cmdShift_43[3] = (_zz_cmdShift_41[2] ^ _zz_cmdShift_42);
    _zz_cmdShift_43[2] = _zz_cmdShift_41[1];
    _zz_cmdShift_43[1] = _zz_cmdShift_41[0];
    _zz_cmdShift_43[0] = _zz_cmdShift_42;
  end

  assign _zz_cmdShift_44 = (_zz_cmdShift[18] ^ _zz_cmdShift_43[6]);
  always @(*) begin
    _zz_cmdShift_45[6] = _zz_cmdShift_43[5];
    _zz_cmdShift_45[5] = _zz_cmdShift_43[4];
    _zz_cmdShift_45[4] = _zz_cmdShift_43[3];
    _zz_cmdShift_45[3] = (_zz_cmdShift_43[2] ^ _zz_cmdShift_44);
    _zz_cmdShift_45[2] = _zz_cmdShift_43[1];
    _zz_cmdShift_45[1] = _zz_cmdShift_43[0];
    _zz_cmdShift_45[0] = _zz_cmdShift_44;
  end

  assign _zz_cmdShift_46 = (_zz_cmdShift[17] ^ _zz_cmdShift_45[6]);
  always @(*) begin
    _zz_cmdShift_47[6] = _zz_cmdShift_45[5];
    _zz_cmdShift_47[5] = _zz_cmdShift_45[4];
    _zz_cmdShift_47[4] = _zz_cmdShift_45[3];
    _zz_cmdShift_47[3] = (_zz_cmdShift_45[2] ^ _zz_cmdShift_46);
    _zz_cmdShift_47[2] = _zz_cmdShift_45[1];
    _zz_cmdShift_47[1] = _zz_cmdShift_45[0];
    _zz_cmdShift_47[0] = _zz_cmdShift_46;
  end

  assign _zz_cmdShift_48 = (_zz_cmdShift[16] ^ _zz_cmdShift_47[6]);
  always @(*) begin
    _zz_cmdShift_49[6] = _zz_cmdShift_47[5];
    _zz_cmdShift_49[5] = _zz_cmdShift_47[4];
    _zz_cmdShift_49[4] = _zz_cmdShift_47[3];
    _zz_cmdShift_49[3] = (_zz_cmdShift_47[2] ^ _zz_cmdShift_48);
    _zz_cmdShift_49[2] = _zz_cmdShift_47[1];
    _zz_cmdShift_49[1] = _zz_cmdShift_47[0];
    _zz_cmdShift_49[0] = _zz_cmdShift_48;
  end

  assign _zz_cmdShift_50 = (_zz_cmdShift[15] ^ _zz_cmdShift_49[6]);
  always @(*) begin
    _zz_cmdShift_51[6] = _zz_cmdShift_49[5];
    _zz_cmdShift_51[5] = _zz_cmdShift_49[4];
    _zz_cmdShift_51[4] = _zz_cmdShift_49[3];
    _zz_cmdShift_51[3] = (_zz_cmdShift_49[2] ^ _zz_cmdShift_50);
    _zz_cmdShift_51[2] = _zz_cmdShift_49[1];
    _zz_cmdShift_51[1] = _zz_cmdShift_49[0];
    _zz_cmdShift_51[0] = _zz_cmdShift_50;
  end

  assign _zz_cmdShift_52 = (_zz_cmdShift[14] ^ _zz_cmdShift_51[6]);
  always @(*) begin
    _zz_cmdShift_53[6] = _zz_cmdShift_51[5];
    _zz_cmdShift_53[5] = _zz_cmdShift_51[4];
    _zz_cmdShift_53[4] = _zz_cmdShift_51[3];
    _zz_cmdShift_53[3] = (_zz_cmdShift_51[2] ^ _zz_cmdShift_52);
    _zz_cmdShift_53[2] = _zz_cmdShift_51[1];
    _zz_cmdShift_53[1] = _zz_cmdShift_51[0];
    _zz_cmdShift_53[0] = _zz_cmdShift_52;
  end

  assign _zz_cmdShift_54 = (_zz_cmdShift[13] ^ _zz_cmdShift_53[6]);
  always @(*) begin
    _zz_cmdShift_55[6] = _zz_cmdShift_53[5];
    _zz_cmdShift_55[5] = _zz_cmdShift_53[4];
    _zz_cmdShift_55[4] = _zz_cmdShift_53[3];
    _zz_cmdShift_55[3] = (_zz_cmdShift_53[2] ^ _zz_cmdShift_54);
    _zz_cmdShift_55[2] = _zz_cmdShift_53[1];
    _zz_cmdShift_55[1] = _zz_cmdShift_53[0];
    _zz_cmdShift_55[0] = _zz_cmdShift_54;
  end

  assign _zz_cmdShift_56 = (_zz_cmdShift[12] ^ _zz_cmdShift_55[6]);
  always @(*) begin
    _zz_cmdShift_57[6] = _zz_cmdShift_55[5];
    _zz_cmdShift_57[5] = _zz_cmdShift_55[4];
    _zz_cmdShift_57[4] = _zz_cmdShift_55[3];
    _zz_cmdShift_57[3] = (_zz_cmdShift_55[2] ^ _zz_cmdShift_56);
    _zz_cmdShift_57[2] = _zz_cmdShift_55[1];
    _zz_cmdShift_57[1] = _zz_cmdShift_55[0];
    _zz_cmdShift_57[0] = _zz_cmdShift_56;
  end

  assign _zz_cmdShift_58 = (_zz_cmdShift[11] ^ _zz_cmdShift_57[6]);
  always @(*) begin
    _zz_cmdShift_59[6] = _zz_cmdShift_57[5];
    _zz_cmdShift_59[5] = _zz_cmdShift_57[4];
    _zz_cmdShift_59[4] = _zz_cmdShift_57[3];
    _zz_cmdShift_59[3] = (_zz_cmdShift_57[2] ^ _zz_cmdShift_58);
    _zz_cmdShift_59[2] = _zz_cmdShift_57[1];
    _zz_cmdShift_59[1] = _zz_cmdShift_57[0];
    _zz_cmdShift_59[0] = _zz_cmdShift_58;
  end

  assign _zz_cmdShift_60 = (_zz_cmdShift[10] ^ _zz_cmdShift_59[6]);
  always @(*) begin
    _zz_cmdShift_61[6] = _zz_cmdShift_59[5];
    _zz_cmdShift_61[5] = _zz_cmdShift_59[4];
    _zz_cmdShift_61[4] = _zz_cmdShift_59[3];
    _zz_cmdShift_61[3] = (_zz_cmdShift_59[2] ^ _zz_cmdShift_60);
    _zz_cmdShift_61[2] = _zz_cmdShift_59[1];
    _zz_cmdShift_61[1] = _zz_cmdShift_59[0];
    _zz_cmdShift_61[0] = _zz_cmdShift_60;
  end

  assign _zz_cmdShift_62 = (_zz_cmdShift[9] ^ _zz_cmdShift_61[6]);
  always @(*) begin
    _zz_cmdShift_63[6] = _zz_cmdShift_61[5];
    _zz_cmdShift_63[5] = _zz_cmdShift_61[4];
    _zz_cmdShift_63[4] = _zz_cmdShift_61[3];
    _zz_cmdShift_63[3] = (_zz_cmdShift_61[2] ^ _zz_cmdShift_62);
    _zz_cmdShift_63[2] = _zz_cmdShift_61[1];
    _zz_cmdShift_63[1] = _zz_cmdShift_61[0];
    _zz_cmdShift_63[0] = _zz_cmdShift_62;
  end

  assign _zz_cmdShift_64 = (_zz_cmdShift[8] ^ _zz_cmdShift_63[6]);
  always @(*) begin
    _zz_cmdShift_65[6] = _zz_cmdShift_63[5];
    _zz_cmdShift_65[5] = _zz_cmdShift_63[4];
    _zz_cmdShift_65[4] = _zz_cmdShift_63[3];
    _zz_cmdShift_65[3] = (_zz_cmdShift_63[2] ^ _zz_cmdShift_64);
    _zz_cmdShift_65[2] = _zz_cmdShift_63[1];
    _zz_cmdShift_65[1] = _zz_cmdShift_63[0];
    _zz_cmdShift_65[0] = _zz_cmdShift_64;
  end

  assign _zz_cmdShift_66 = (_zz_cmdShift[7] ^ _zz_cmdShift_65[6]);
  always @(*) begin
    _zz_cmdShift_67[6] = _zz_cmdShift_65[5];
    _zz_cmdShift_67[5] = _zz_cmdShift_65[4];
    _zz_cmdShift_67[4] = _zz_cmdShift_65[3];
    _zz_cmdShift_67[3] = (_zz_cmdShift_65[2] ^ _zz_cmdShift_66);
    _zz_cmdShift_67[2] = _zz_cmdShift_65[1];
    _zz_cmdShift_67[1] = _zz_cmdShift_65[0];
    _zz_cmdShift_67[0] = _zz_cmdShift_66;
  end

  assign _zz_cmdShift_68 = (_zz_cmdShift[6] ^ _zz_cmdShift_67[6]);
  always @(*) begin
    _zz_cmdShift_69[6] = _zz_cmdShift_67[5];
    _zz_cmdShift_69[5] = _zz_cmdShift_67[4];
    _zz_cmdShift_69[4] = _zz_cmdShift_67[3];
    _zz_cmdShift_69[3] = (_zz_cmdShift_67[2] ^ _zz_cmdShift_68);
    _zz_cmdShift_69[2] = _zz_cmdShift_67[1];
    _zz_cmdShift_69[1] = _zz_cmdShift_67[0];
    _zz_cmdShift_69[0] = _zz_cmdShift_68;
  end

  assign _zz_cmdShift_70 = (_zz_cmdShift[5] ^ _zz_cmdShift_69[6]);
  always @(*) begin
    _zz_cmdShift_71[6] = _zz_cmdShift_69[5];
    _zz_cmdShift_71[5] = _zz_cmdShift_69[4];
    _zz_cmdShift_71[4] = _zz_cmdShift_69[3];
    _zz_cmdShift_71[3] = (_zz_cmdShift_69[2] ^ _zz_cmdShift_70);
    _zz_cmdShift_71[2] = _zz_cmdShift_69[1];
    _zz_cmdShift_71[1] = _zz_cmdShift_69[0];
    _zz_cmdShift_71[0] = _zz_cmdShift_70;
  end

  assign _zz_cmdShift_72 = (_zz_cmdShift[4] ^ _zz_cmdShift_71[6]);
  always @(*) begin
    _zz_cmdShift_73[6] = _zz_cmdShift_71[5];
    _zz_cmdShift_73[5] = _zz_cmdShift_71[4];
    _zz_cmdShift_73[4] = _zz_cmdShift_71[3];
    _zz_cmdShift_73[3] = (_zz_cmdShift_71[2] ^ _zz_cmdShift_72);
    _zz_cmdShift_73[2] = _zz_cmdShift_71[1];
    _zz_cmdShift_73[1] = _zz_cmdShift_71[0];
    _zz_cmdShift_73[0] = _zz_cmdShift_72;
  end

  assign _zz_cmdShift_74 = (_zz_cmdShift[3] ^ _zz_cmdShift_73[6]);
  always @(*) begin
    _zz_cmdShift_75[6] = _zz_cmdShift_73[5];
    _zz_cmdShift_75[5] = _zz_cmdShift_73[4];
    _zz_cmdShift_75[4] = _zz_cmdShift_73[3];
    _zz_cmdShift_75[3] = (_zz_cmdShift_73[2] ^ _zz_cmdShift_74);
    _zz_cmdShift_75[2] = _zz_cmdShift_73[1];
    _zz_cmdShift_75[1] = _zz_cmdShift_73[0];
    _zz_cmdShift_75[0] = _zz_cmdShift_74;
  end

  assign _zz_cmdShift_76 = (_zz_cmdShift[2] ^ _zz_cmdShift_75[6]);
  always @(*) begin
    _zz_cmdShift_77[6] = _zz_cmdShift_75[5];
    _zz_cmdShift_77[5] = _zz_cmdShift_75[4];
    _zz_cmdShift_77[4] = _zz_cmdShift_75[3];
    _zz_cmdShift_77[3] = (_zz_cmdShift_75[2] ^ _zz_cmdShift_76);
    _zz_cmdShift_77[2] = _zz_cmdShift_75[1];
    _zz_cmdShift_77[1] = _zz_cmdShift_75[0];
    _zz_cmdShift_77[0] = _zz_cmdShift_76;
  end

  assign _zz_cmdShift_78 = (_zz_cmdShift[1] ^ _zz_cmdShift_77[6]);
  always @(*) begin
    _zz_cmdShift_79[6] = _zz_cmdShift_77[5];
    _zz_cmdShift_79[5] = _zz_cmdShift_77[4];
    _zz_cmdShift_79[4] = _zz_cmdShift_77[3];
    _zz_cmdShift_79[3] = (_zz_cmdShift_77[2] ^ _zz_cmdShift_78);
    _zz_cmdShift_79[2] = _zz_cmdShift_77[1];
    _zz_cmdShift_79[1] = _zz_cmdShift_77[0];
    _zz_cmdShift_79[0] = _zz_cmdShift_78;
  end

  assign _zz_cmdShift_80 = (_zz_cmdShift[0] ^ _zz_cmdShift_79[6]);
  always @(*) begin
    _zz_cmdShift_81[6] = _zz_cmdShift_79[5];
    _zz_cmdShift_81[5] = _zz_cmdShift_79[4];
    _zz_cmdShift_81[4] = _zz_cmdShift_79[3];
    _zz_cmdShift_81[3] = (_zz_cmdShift_79[2] ^ _zz_cmdShift_80);
    _zz_cmdShift_81[2] = _zz_cmdShift_79[1];
    _zz_cmdShift_81[1] = _zz_cmdShift_79[0];
    _zz_cmdShift_81[0] = _zz_cmdShift_80;
  end

  assign cmdReadBits = {26'h0,cmdReg};
  assign when_SdController_l183 = ((((io_axi_w_valid && io_axi_w_ready) && io_axi_aw_valid) && io_axi_aw_ready) && (io_axi_aw_payload_addr[7 : 2] == 6'h06));
  assign dataCtrlBits = {30'h0,dataCtrl};
  assign io_irq = complete;
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      clkCnt <= 8'h0;
      sdClkReg <= 1'b0;
      cmdReg <= 6'h0;
      argReg <= 32'h0;
      dataAddr <= 32'h0;
      dataLen <= 16'h0;
      dataCtrl <= 2'b00;
      busy <= 1'b0;
      complete <= 1'b0;
      errorReg <= 1'b0;
      cmdShift <= 48'h0;
      cmdBitCnt <= 6'h0;
      sdClkPrev <= 1'b0;
      factory_writeJoinEvent_translated_haltWhen_rValid <= 1'b0;
      io_axi_ar_rValid <= 1'b0;
    end else begin
      if(when_SdController_l52) begin
        clkCnt <= clkDiv;
        sdClkReg <= (! sdClkReg);
      end else begin
        clkCnt <= (clkCnt - 8'h01);
      end
      sdClkPrev <= sdClkReg;
      if(when_SdController_l108) begin
        cmdShift <= {cmdShift[46 : 0],1'b1};
        cmdBitCnt <= (cmdBitCnt - 6'h01);
        if(when_SdController_l111) begin
          complete <= 1'b1;
          busy <= 1'b0;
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
      if(when_SdController_l159) begin
        cmdReg <= io_axi_w_payload_data[5 : 0];
        complete <= 1'b0;
        errorReg <= 1'b0;
        cmdShift <= {{_zz_cmdShift,_zz_cmdShift_81},1'b1};
        cmdBitCnt <= 6'h30;
        busy <= 1'b1;
      end
      if(when_SdController_l183) begin
        dataCtrl <= io_axi_w_payload_data[1 : 0];
      end
      case(factory_writeAddressMasked)
        8'h08 : begin
          if(factory_writeOccur) begin
            argReg <= io_axi_w_payload_data[31 : 0];
          end
        end
        8'h10 : begin
          if(factory_writeOccur) begin
            dataAddr <= io_axi_w_payload_data[31 : 0];
          end
        end
        8'h14 : begin
          if(factory_writeOccur) begin
            dataLen <= io_axi_w_payload_data[15 : 0];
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
