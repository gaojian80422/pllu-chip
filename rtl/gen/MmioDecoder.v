// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : MmioDecoder
// Git hash  : 379b308fce8054166c1c9d70a8a238cf180e5c5f

`timescale 1ns/1ps

module MmioDecoder (
  input  wire          io_mst_aw_valid,
  output wire          io_mst_aw_ready,
  input  wire [31:0]   io_mst_aw_payload_addr,
  input  wire [2:0]    io_mst_aw_payload_prot,
  input  wire          io_mst_w_valid,
  output wire          io_mst_w_ready,
  input  wire [31:0]   io_mst_w_payload_data,
  input  wire [3:0]    io_mst_w_payload_strb,
  output wire          io_mst_b_valid,
  input  wire          io_mst_b_ready,
  output wire [1:0]    io_mst_b_payload_resp,
  input  wire          io_mst_ar_valid,
  output wire          io_mst_ar_ready,
  input  wire [31:0]   io_mst_ar_payload_addr,
  input  wire [2:0]    io_mst_ar_payload_prot,
  output wire          io_mst_r_valid,
  input  wire          io_mst_r_ready,
  output wire [31:0]   io_mst_r_payload_data,
  output wire [1:0]    io_mst_r_payload_resp,
  output wire          io_slv_0_aw_valid,
  input  wire          io_slv_0_aw_ready,
  output wire [31:0]   io_slv_0_aw_payload_addr,
  output wire [2:0]    io_slv_0_aw_payload_prot,
  output wire          io_slv_0_w_valid,
  input  wire          io_slv_0_w_ready,
  output wire [31:0]   io_slv_0_w_payload_data,
  output wire [3:0]    io_slv_0_w_payload_strb,
  input  wire          io_slv_0_b_valid,
  output wire          io_slv_0_b_ready,
  input  wire [1:0]    io_slv_0_b_payload_resp,
  output wire          io_slv_0_ar_valid,
  input  wire          io_slv_0_ar_ready,
  output wire [31:0]   io_slv_0_ar_payload_addr,
  output wire [2:0]    io_slv_0_ar_payload_prot,
  input  wire          io_slv_0_r_valid,
  output wire          io_slv_0_r_ready,
  input  wire [31:0]   io_slv_0_r_payload_data,
  input  wire [1:0]    io_slv_0_r_payload_resp,
  output wire          io_slv_1_aw_valid,
  input  wire          io_slv_1_aw_ready,
  output wire [31:0]   io_slv_1_aw_payload_addr,
  output wire [2:0]    io_slv_1_aw_payload_prot,
  output wire          io_slv_1_w_valid,
  input  wire          io_slv_1_w_ready,
  output wire [31:0]   io_slv_1_w_payload_data,
  output wire [3:0]    io_slv_1_w_payload_strb,
  input  wire          io_slv_1_b_valid,
  output wire          io_slv_1_b_ready,
  input  wire [1:0]    io_slv_1_b_payload_resp,
  output wire          io_slv_1_ar_valid,
  input  wire          io_slv_1_ar_ready,
  output wire [31:0]   io_slv_1_ar_payload_addr,
  output wire [2:0]    io_slv_1_ar_payload_prot,
  input  wire          io_slv_1_r_valid,
  output wire          io_slv_1_r_ready,
  input  wire [31:0]   io_slv_1_r_payload_data,
  input  wire [1:0]    io_slv_1_r_payload_resp,
  output wire          io_slv_2_aw_valid,
  input  wire          io_slv_2_aw_ready,
  output wire [31:0]   io_slv_2_aw_payload_addr,
  output wire [2:0]    io_slv_2_aw_payload_prot,
  output wire          io_slv_2_w_valid,
  input  wire          io_slv_2_w_ready,
  output wire [31:0]   io_slv_2_w_payload_data,
  output wire [3:0]    io_slv_2_w_payload_strb,
  input  wire          io_slv_2_b_valid,
  output wire          io_slv_2_b_ready,
  input  wire [1:0]    io_slv_2_b_payload_resp,
  output wire          io_slv_2_ar_valid,
  input  wire          io_slv_2_ar_ready,
  output wire [31:0]   io_slv_2_ar_payload_addr,
  output wire [2:0]    io_slv_2_ar_payload_prot,
  input  wire          io_slv_2_r_valid,
  output wire          io_slv_2_r_ready,
  input  wire [31:0]   io_slv_2_r_payload_data,
  input  wire [1:0]    io_slv_2_r_payload_resp,
  output wire          io_slv_3_aw_valid,
  input  wire          io_slv_3_aw_ready,
  output wire [31:0]   io_slv_3_aw_payload_addr,
  output wire [2:0]    io_slv_3_aw_payload_prot,
  output wire          io_slv_3_w_valid,
  input  wire          io_slv_3_w_ready,
  output wire [31:0]   io_slv_3_w_payload_data,
  output wire [3:0]    io_slv_3_w_payload_strb,
  input  wire          io_slv_3_b_valid,
  output wire          io_slv_3_b_ready,
  input  wire [1:0]    io_slv_3_b_payload_resp,
  output wire          io_slv_3_ar_valid,
  input  wire          io_slv_3_ar_ready,
  output wire [31:0]   io_slv_3_ar_payload_addr,
  output wire [2:0]    io_slv_3_ar_payload_prot,
  input  wire          io_slv_3_r_valid,
  output wire          io_slv_3_r_ready,
  input  wire [31:0]   io_slv_3_r_payload_data,
  input  wire [1:0]    io_slv_3_r_payload_resp,
  output wire          io_slv_4_aw_valid,
  input  wire          io_slv_4_aw_ready,
  output wire [31:0]   io_slv_4_aw_payload_addr,
  output wire [2:0]    io_slv_4_aw_payload_prot,
  output wire          io_slv_4_w_valid,
  input  wire          io_slv_4_w_ready,
  output wire [31:0]   io_slv_4_w_payload_data,
  output wire [3:0]    io_slv_4_w_payload_strb,
  input  wire          io_slv_4_b_valid,
  output wire          io_slv_4_b_ready,
  input  wire [1:0]    io_slv_4_b_payload_resp,
  output wire          io_slv_4_ar_valid,
  input  wire          io_slv_4_ar_ready,
  output wire [31:0]   io_slv_4_ar_payload_addr,
  output wire [2:0]    io_slv_4_ar_payload_prot,
  input  wire          io_slv_4_r_valid,
  output wire          io_slv_4_r_ready,
  input  wire [31:0]   io_slv_4_r_payload_data,
  input  wire [1:0]    io_slv_4_r_payload_resp,
  output wire          io_slv_5_aw_valid,
  input  wire          io_slv_5_aw_ready,
  output wire [31:0]   io_slv_5_aw_payload_addr,
  output wire [2:0]    io_slv_5_aw_payload_prot,
  output wire          io_slv_5_w_valid,
  input  wire          io_slv_5_w_ready,
  output wire [31:0]   io_slv_5_w_payload_data,
  output wire [3:0]    io_slv_5_w_payload_strb,
  input  wire          io_slv_5_b_valid,
  output wire          io_slv_5_b_ready,
  input  wire [1:0]    io_slv_5_b_payload_resp,
  output wire          io_slv_5_ar_valid,
  input  wire          io_slv_5_ar_ready,
  output wire [31:0]   io_slv_5_ar_payload_addr,
  output wire [2:0]    io_slv_5_ar_payload_prot,
  input  wire          io_slv_5_r_valid,
  output wire          io_slv_5_r_ready,
  input  wire [31:0]   io_slv_5_r_payload_data,
  input  wire [1:0]    io_slv_5_r_payload_resp,
  output wire          io_slv_6_aw_valid,
  input  wire          io_slv_6_aw_ready,
  output wire [31:0]   io_slv_6_aw_payload_addr,
  output wire [2:0]    io_slv_6_aw_payload_prot,
  output wire          io_slv_6_w_valid,
  input  wire          io_slv_6_w_ready,
  output wire [31:0]   io_slv_6_w_payload_data,
  output wire [3:0]    io_slv_6_w_payload_strb,
  input  wire          io_slv_6_b_valid,
  output wire          io_slv_6_b_ready,
  input  wire [1:0]    io_slv_6_b_payload_resp,
  output wire          io_slv_6_ar_valid,
  input  wire          io_slv_6_ar_ready,
  output wire [31:0]   io_slv_6_ar_payload_addr,
  output wire [2:0]    io_slv_6_ar_payload_prot,
  input  wire          io_slv_6_r_valid,
  output wire          io_slv_6_r_ready,
  input  wire [31:0]   io_slv_6_r_payload_data,
  input  wire [1:0]    io_slv_6_r_payload_resp,
  output wire          io_slv_7_aw_valid,
  input  wire          io_slv_7_aw_ready,
  output wire [31:0]   io_slv_7_aw_payload_addr,
  output wire [2:0]    io_slv_7_aw_payload_prot,
  output wire          io_slv_7_w_valid,
  input  wire          io_slv_7_w_ready,
  output wire [31:0]   io_slv_7_w_payload_data,
  output wire [3:0]    io_slv_7_w_payload_strb,
  input  wire          io_slv_7_b_valid,
  output wire          io_slv_7_b_ready,
  input  wire [1:0]    io_slv_7_b_payload_resp,
  output wire          io_slv_7_ar_valid,
  input  wire          io_slv_7_ar_ready,
  output wire [31:0]   io_slv_7_ar_payload_addr,
  output wire [2:0]    io_slv_7_ar_payload_prot,
  input  wire          io_slv_7_r_valid,
  output wire          io_slv_7_r_ready,
  input  wire [31:0]   io_slv_7_r_payload_data,
  input  wire [1:0]    io_slv_7_r_payload_resp,
  output wire          io_slv_8_aw_valid,
  input  wire          io_slv_8_aw_ready,
  output wire [31:0]   io_slv_8_aw_payload_addr,
  output wire [2:0]    io_slv_8_aw_payload_prot,
  output wire          io_slv_8_w_valid,
  input  wire          io_slv_8_w_ready,
  output wire [31:0]   io_slv_8_w_payload_data,
  output wire [3:0]    io_slv_8_w_payload_strb,
  input  wire          io_slv_8_b_valid,
  output wire          io_slv_8_b_ready,
  input  wire [1:0]    io_slv_8_b_payload_resp,
  output wire          io_slv_8_ar_valid,
  input  wire          io_slv_8_ar_ready,
  output wire [31:0]   io_slv_8_ar_payload_addr,
  output wire [2:0]    io_slv_8_ar_payload_prot,
  input  wire          io_slv_8_r_valid,
  output wire          io_slv_8_r_ready,
  input  wire [31:0]   io_slv_8_r_payload_data,
  input  wire [1:0]    io_slv_8_r_payload_resp,
  output wire          io_slv_9_aw_valid,
  input  wire          io_slv_9_aw_ready,
  output wire [31:0]   io_slv_9_aw_payload_addr,
  output wire [2:0]    io_slv_9_aw_payload_prot,
  output wire          io_slv_9_w_valid,
  input  wire          io_slv_9_w_ready,
  output wire [31:0]   io_slv_9_w_payload_data,
  output wire [3:0]    io_slv_9_w_payload_strb,
  input  wire          io_slv_9_b_valid,
  output wire          io_slv_9_b_ready,
  input  wire [1:0]    io_slv_9_b_payload_resp,
  output wire          io_slv_9_ar_valid,
  input  wire          io_slv_9_ar_ready,
  output wire [31:0]   io_slv_9_ar_payload_addr,
  output wire [2:0]    io_slv_9_ar_payload_prot,
  input  wire          io_slv_9_r_valid,
  output wire          io_slv_9_r_ready,
  input  wire [31:0]   io_slv_9_r_payload_data,
  input  wire [1:0]    io_slv_9_r_payload_resp,
  input  wire          clk,
  input  wire          reset
);

  reg                 wIdle;
  reg                 wWaitB;
  reg        [3:0]    wSelReg;
  reg                 wDecerr;
  reg        [31:0]   awAddrReg;
  reg        [31:0]   wDataReg;
  reg        [3:0]    wStrbReg;
  reg                 awGot;
  reg                 wGot;
  wire                awAvail;
  wire                wAvail;
  wire                doWrite;
  wire       [31:0]   wEffAddr;
  wire       [31:0]   wEffData;
  wire       [3:0]    wEffStrb;
  wire       [3:0]    switch_MmioDecoder_l60;
  reg        [3:0]    wSel;
  reg                 slBValid;
  reg        [1:0]    slBResp;
  wire                when_MmioDecoder_l153;
  wire                when_MmioDecoder_l153_1;
  wire                when_MmioDecoder_l153_2;
  wire                when_MmioDecoder_l153_3;
  wire                when_MmioDecoder_l153_4;
  wire                when_MmioDecoder_l153_5;
  wire                when_MmioDecoder_l153_6;
  wire                when_MmioDecoder_l153_7;
  wire                when_MmioDecoder_l153_8;
  wire                when_MmioDecoder_l153_9;
  wire                when_MmioDecoder_l163;
  reg                 rIdle;
  reg        [3:0]    rSelReg;
  reg                 rDecerr;
  reg        [31:0]   arAddrReg;
  reg                 arSent;
  wire                when_MmioDecoder_l183;
  wire       [3:0]    switch_MmioDecoder_l60_1;
  reg        [3:0]    _zz_rSelReg;
  wire                arIncoming;
  wire       [3:0]    switch_MmioDecoder_l60_2;
  reg        [3:0]    arSelNow;
  reg                 slRValid;
  reg        [31:0]   slRData;
  reg        [1:0]    slRResp;
  wire                when_MmioDecoder_l213;
  wire                when_MmioDecoder_l213_1;
  wire                when_MmioDecoder_l213_2;
  wire                when_MmioDecoder_l213_3;
  wire                when_MmioDecoder_l213_4;
  wire                when_MmioDecoder_l213_5;
  wire                when_MmioDecoder_l213_6;
  wire                when_MmioDecoder_l213_7;
  wire                when_MmioDecoder_l213_8;
  wire                when_MmioDecoder_l213_9;
  wire                when_MmioDecoder_l225;

  assign io_mst_aw_ready = wIdle;
  assign io_mst_w_ready = wIdle;
  assign awAvail = (awGot || (wIdle && io_mst_aw_valid));
  assign wAvail = (wGot || (wIdle && io_mst_w_valid));
  assign doWrite = ((wIdle && awAvail) && wAvail);
  assign wEffAddr = (awGot ? awAddrReg : io_mst_aw_payload_addr);
  assign wEffData = (wGot ? wDataReg : io_mst_w_payload_data);
  assign wEffStrb = (wGot ? wStrbReg : io_mst_w_payload_strb);
  assign switch_MmioDecoder_l60 = wEffAddr[15 : 12];
  always @(*) begin
    wSel = 4'b1010;
    case(switch_MmioDecoder_l60)
      4'b0000 : begin
        wSel = 4'b0000;
      end
      4'b0001, 4'b0010, 4'b0011, 4'b0100 : begin
        wSel = 4'b0001;
      end
      4'b0101 : begin
        wSel = 4'b0010;
      end
      4'b0110 : begin
        wSel = 4'b0011;
      end
      4'b0111 : begin
        wSel = 4'b0100;
      end
      4'b1000 : begin
        wSel = 4'b0101;
      end
      4'b1001 : begin
        wSel = 4'b0110;
      end
      4'b1010 : begin
        wSel = 4'b0111;
      end
      4'b1011 : begin
        wSel = 4'b1000;
      end
      4'b1100 : begin
        wSel = 4'b1001;
      end
      default : begin
      end
    endcase
  end

  assign io_slv_0_aw_valid = (doWrite && (wSel == 4'b0000));
  assign io_slv_0_aw_payload_addr = wEffAddr;
  assign io_slv_0_aw_payload_prot = 3'b000;
  assign io_slv_0_w_valid = (doWrite && (wSel == 4'b0000));
  assign io_slv_0_w_payload_data = wEffData;
  assign io_slv_0_w_payload_strb = wEffStrb;
  assign io_slv_0_b_ready = (wWaitB && (wSelReg == 4'b0000));
  assign io_slv_1_aw_valid = (doWrite && (wSel == 4'b0001));
  assign io_slv_1_aw_payload_addr = wEffAddr;
  assign io_slv_1_aw_payload_prot = 3'b000;
  assign io_slv_1_w_valid = (doWrite && (wSel == 4'b0001));
  assign io_slv_1_w_payload_data = wEffData;
  assign io_slv_1_w_payload_strb = wEffStrb;
  assign io_slv_1_b_ready = (wWaitB && (wSelReg == 4'b0001));
  assign io_slv_2_aw_valid = (doWrite && (wSel == 4'b0010));
  assign io_slv_2_aw_payload_addr = wEffAddr;
  assign io_slv_2_aw_payload_prot = 3'b000;
  assign io_slv_2_w_valid = (doWrite && (wSel == 4'b0010));
  assign io_slv_2_w_payload_data = wEffData;
  assign io_slv_2_w_payload_strb = wEffStrb;
  assign io_slv_2_b_ready = (wWaitB && (wSelReg == 4'b0010));
  assign io_slv_3_aw_valid = (doWrite && (wSel == 4'b0011));
  assign io_slv_3_aw_payload_addr = wEffAddr;
  assign io_slv_3_aw_payload_prot = 3'b000;
  assign io_slv_3_w_valid = (doWrite && (wSel == 4'b0011));
  assign io_slv_3_w_payload_data = wEffData;
  assign io_slv_3_w_payload_strb = wEffStrb;
  assign io_slv_3_b_ready = (wWaitB && (wSelReg == 4'b0011));
  assign io_slv_4_aw_valid = (doWrite && (wSel == 4'b0100));
  assign io_slv_4_aw_payload_addr = wEffAddr;
  assign io_slv_4_aw_payload_prot = 3'b000;
  assign io_slv_4_w_valid = (doWrite && (wSel == 4'b0100));
  assign io_slv_4_w_payload_data = wEffData;
  assign io_slv_4_w_payload_strb = wEffStrb;
  assign io_slv_4_b_ready = (wWaitB && (wSelReg == 4'b0100));
  assign io_slv_5_aw_valid = (doWrite && (wSel == 4'b0101));
  assign io_slv_5_aw_payload_addr = wEffAddr;
  assign io_slv_5_aw_payload_prot = 3'b000;
  assign io_slv_5_w_valid = (doWrite && (wSel == 4'b0101));
  assign io_slv_5_w_payload_data = wEffData;
  assign io_slv_5_w_payload_strb = wEffStrb;
  assign io_slv_5_b_ready = (wWaitB && (wSelReg == 4'b0101));
  assign io_slv_6_aw_valid = (doWrite && (wSel == 4'b0110));
  assign io_slv_6_aw_payload_addr = wEffAddr;
  assign io_slv_6_aw_payload_prot = 3'b000;
  assign io_slv_6_w_valid = (doWrite && (wSel == 4'b0110));
  assign io_slv_6_w_payload_data = wEffData;
  assign io_slv_6_w_payload_strb = wEffStrb;
  assign io_slv_6_b_ready = (wWaitB && (wSelReg == 4'b0110));
  assign io_slv_7_aw_valid = (doWrite && (wSel == 4'b0111));
  assign io_slv_7_aw_payload_addr = wEffAddr;
  assign io_slv_7_aw_payload_prot = 3'b000;
  assign io_slv_7_w_valid = (doWrite && (wSel == 4'b0111));
  assign io_slv_7_w_payload_data = wEffData;
  assign io_slv_7_w_payload_strb = wEffStrb;
  assign io_slv_7_b_ready = (wWaitB && (wSelReg == 4'b0111));
  assign io_slv_8_aw_valid = (doWrite && (wSel == 4'b1000));
  assign io_slv_8_aw_payload_addr = wEffAddr;
  assign io_slv_8_aw_payload_prot = 3'b000;
  assign io_slv_8_w_valid = (doWrite && (wSel == 4'b1000));
  assign io_slv_8_w_payload_data = wEffData;
  assign io_slv_8_w_payload_strb = wEffStrb;
  assign io_slv_8_b_ready = (wWaitB && (wSelReg == 4'b1000));
  assign io_slv_9_aw_valid = (doWrite && (wSel == 4'b1001));
  assign io_slv_9_aw_payload_addr = wEffAddr;
  assign io_slv_9_aw_payload_prot = 3'b000;
  assign io_slv_9_w_valid = (doWrite && (wSel == 4'b1001));
  assign io_slv_9_w_payload_data = wEffData;
  assign io_slv_9_w_payload_strb = wEffStrb;
  assign io_slv_9_b_ready = (wWaitB && (wSelReg == 4'b1001));
  always @(*) begin
    slBValid = 1'b0;
    if(when_MmioDecoder_l153) begin
      slBValid = io_slv_0_b_valid;
    end
    if(when_MmioDecoder_l153_1) begin
      slBValid = io_slv_1_b_valid;
    end
    if(when_MmioDecoder_l153_2) begin
      slBValid = io_slv_2_b_valid;
    end
    if(when_MmioDecoder_l153_3) begin
      slBValid = io_slv_3_b_valid;
    end
    if(when_MmioDecoder_l153_4) begin
      slBValid = io_slv_4_b_valid;
    end
    if(when_MmioDecoder_l153_5) begin
      slBValid = io_slv_5_b_valid;
    end
    if(when_MmioDecoder_l153_6) begin
      slBValid = io_slv_6_b_valid;
    end
    if(when_MmioDecoder_l153_7) begin
      slBValid = io_slv_7_b_valid;
    end
    if(when_MmioDecoder_l153_8) begin
      slBValid = io_slv_8_b_valid;
    end
    if(when_MmioDecoder_l153_9) begin
      slBValid = io_slv_9_b_valid;
    end
  end

  always @(*) begin
    slBResp = 2'b00;
    if(when_MmioDecoder_l153) begin
      slBResp = io_slv_0_b_payload_resp;
    end
    if(when_MmioDecoder_l153_1) begin
      slBResp = io_slv_1_b_payload_resp;
    end
    if(when_MmioDecoder_l153_2) begin
      slBResp = io_slv_2_b_payload_resp;
    end
    if(when_MmioDecoder_l153_3) begin
      slBResp = io_slv_3_b_payload_resp;
    end
    if(when_MmioDecoder_l153_4) begin
      slBResp = io_slv_4_b_payload_resp;
    end
    if(when_MmioDecoder_l153_5) begin
      slBResp = io_slv_5_b_payload_resp;
    end
    if(when_MmioDecoder_l153_6) begin
      slBResp = io_slv_6_b_payload_resp;
    end
    if(when_MmioDecoder_l153_7) begin
      slBResp = io_slv_7_b_payload_resp;
    end
    if(when_MmioDecoder_l153_8) begin
      slBResp = io_slv_8_b_payload_resp;
    end
    if(when_MmioDecoder_l153_9) begin
      slBResp = io_slv_9_b_payload_resp;
    end
  end

  assign when_MmioDecoder_l153 = (wSelReg == 4'b0000);
  assign when_MmioDecoder_l153_1 = (wSelReg == 4'b0001);
  assign when_MmioDecoder_l153_2 = (wSelReg == 4'b0010);
  assign when_MmioDecoder_l153_3 = (wSelReg == 4'b0011);
  assign when_MmioDecoder_l153_4 = (wSelReg == 4'b0100);
  assign when_MmioDecoder_l153_5 = (wSelReg == 4'b0101);
  assign when_MmioDecoder_l153_6 = (wSelReg == 4'b0110);
  assign when_MmioDecoder_l153_7 = (wSelReg == 4'b0111);
  assign when_MmioDecoder_l153_8 = (wSelReg == 4'b1000);
  assign when_MmioDecoder_l153_9 = (wSelReg == 4'b1001);
  assign io_mst_b_valid = (wWaitB && (wDecerr || slBValid));
  assign io_mst_b_payload_resp = (wDecerr ? 2'b11 : slBResp);
  assign when_MmioDecoder_l163 = ((wWaitB && io_mst_b_ready) && (wDecerr || slBValid));
  assign io_mst_ar_ready = (rIdle && (! arSent));
  assign when_MmioDecoder_l183 = ((rIdle && (! arSent)) && io_mst_ar_valid);
  assign switch_MmioDecoder_l60_1 = io_mst_ar_payload_addr[15 : 12];
  always @(*) begin
    _zz_rSelReg = 4'b1010;
    case(switch_MmioDecoder_l60_1)
      4'b0000 : begin
        _zz_rSelReg = 4'b0000;
      end
      4'b0001, 4'b0010, 4'b0011, 4'b0100 : begin
        _zz_rSelReg = 4'b0001;
      end
      4'b0101 : begin
        _zz_rSelReg = 4'b0010;
      end
      4'b0110 : begin
        _zz_rSelReg = 4'b0011;
      end
      4'b0111 : begin
        _zz_rSelReg = 4'b0100;
      end
      4'b1000 : begin
        _zz_rSelReg = 4'b0101;
      end
      4'b1001 : begin
        _zz_rSelReg = 4'b0110;
      end
      4'b1010 : begin
        _zz_rSelReg = 4'b0111;
      end
      4'b1011 : begin
        _zz_rSelReg = 4'b1000;
      end
      4'b1100 : begin
        _zz_rSelReg = 4'b1001;
      end
      default : begin
      end
    endcase
  end

  assign arIncoming = ((rIdle && (! arSent)) && io_mst_ar_valid);
  assign switch_MmioDecoder_l60_2 = io_mst_ar_payload_addr[15 : 12];
  always @(*) begin
    arSelNow = 4'b1010;
    case(switch_MmioDecoder_l60_2)
      4'b0000 : begin
        arSelNow = 4'b0000;
      end
      4'b0001, 4'b0010, 4'b0011, 4'b0100 : begin
        arSelNow = 4'b0001;
      end
      4'b0101 : begin
        arSelNow = 4'b0010;
      end
      4'b0110 : begin
        arSelNow = 4'b0011;
      end
      4'b0111 : begin
        arSelNow = 4'b0100;
      end
      4'b1000 : begin
        arSelNow = 4'b0101;
      end
      4'b1001 : begin
        arSelNow = 4'b0110;
      end
      4'b1010 : begin
        arSelNow = 4'b0111;
      end
      4'b1011 : begin
        arSelNow = 4'b1000;
      end
      4'b1100 : begin
        arSelNow = 4'b1001;
      end
      default : begin
      end
    endcase
  end

  assign io_slv_0_ar_valid = (arIncoming && (arSelNow == 4'b0000));
  assign io_slv_0_ar_payload_addr = io_mst_ar_payload_addr;
  assign io_slv_0_ar_payload_prot = 3'b000;
  assign io_slv_0_r_ready = (((! rIdle) && (rSelReg == 4'b0000)) && io_mst_r_ready);
  assign io_slv_1_ar_valid = (arIncoming && (arSelNow == 4'b0001));
  assign io_slv_1_ar_payload_addr = io_mst_ar_payload_addr;
  assign io_slv_1_ar_payload_prot = 3'b000;
  assign io_slv_1_r_ready = (((! rIdle) && (rSelReg == 4'b0001)) && io_mst_r_ready);
  assign io_slv_2_ar_valid = (arIncoming && (arSelNow == 4'b0010));
  assign io_slv_2_ar_payload_addr = io_mst_ar_payload_addr;
  assign io_slv_2_ar_payload_prot = 3'b000;
  assign io_slv_2_r_ready = (((! rIdle) && (rSelReg == 4'b0010)) && io_mst_r_ready);
  assign io_slv_3_ar_valid = (arIncoming && (arSelNow == 4'b0011));
  assign io_slv_3_ar_payload_addr = io_mst_ar_payload_addr;
  assign io_slv_3_ar_payload_prot = 3'b000;
  assign io_slv_3_r_ready = (((! rIdle) && (rSelReg == 4'b0011)) && io_mst_r_ready);
  assign io_slv_4_ar_valid = (arIncoming && (arSelNow == 4'b0100));
  assign io_slv_4_ar_payload_addr = io_mst_ar_payload_addr;
  assign io_slv_4_ar_payload_prot = 3'b000;
  assign io_slv_4_r_ready = (((! rIdle) && (rSelReg == 4'b0100)) && io_mst_r_ready);
  assign io_slv_5_ar_valid = (arIncoming && (arSelNow == 4'b0101));
  assign io_slv_5_ar_payload_addr = io_mst_ar_payload_addr;
  assign io_slv_5_ar_payload_prot = 3'b000;
  assign io_slv_5_r_ready = (((! rIdle) && (rSelReg == 4'b0101)) && io_mst_r_ready);
  assign io_slv_6_ar_valid = (arIncoming && (arSelNow == 4'b0110));
  assign io_slv_6_ar_payload_addr = io_mst_ar_payload_addr;
  assign io_slv_6_ar_payload_prot = 3'b000;
  assign io_slv_6_r_ready = (((! rIdle) && (rSelReg == 4'b0110)) && io_mst_r_ready);
  assign io_slv_7_ar_valid = (arIncoming && (arSelNow == 4'b0111));
  assign io_slv_7_ar_payload_addr = io_mst_ar_payload_addr;
  assign io_slv_7_ar_payload_prot = 3'b000;
  assign io_slv_7_r_ready = (((! rIdle) && (rSelReg == 4'b0111)) && io_mst_r_ready);
  assign io_slv_8_ar_valid = (arIncoming && (arSelNow == 4'b1000));
  assign io_slv_8_ar_payload_addr = io_mst_ar_payload_addr;
  assign io_slv_8_ar_payload_prot = 3'b000;
  assign io_slv_8_r_ready = (((! rIdle) && (rSelReg == 4'b1000)) && io_mst_r_ready);
  assign io_slv_9_ar_valid = (arIncoming && (arSelNow == 4'b1001));
  assign io_slv_9_ar_payload_addr = io_mst_ar_payload_addr;
  assign io_slv_9_ar_payload_prot = 3'b000;
  assign io_slv_9_r_ready = (((! rIdle) && (rSelReg == 4'b1001)) && io_mst_r_ready);
  always @(*) begin
    slRValid = 1'b0;
    if(when_MmioDecoder_l213) begin
      slRValid = io_slv_0_r_valid;
    end
    if(when_MmioDecoder_l213_1) begin
      slRValid = io_slv_1_r_valid;
    end
    if(when_MmioDecoder_l213_2) begin
      slRValid = io_slv_2_r_valid;
    end
    if(when_MmioDecoder_l213_3) begin
      slRValid = io_slv_3_r_valid;
    end
    if(when_MmioDecoder_l213_4) begin
      slRValid = io_slv_4_r_valid;
    end
    if(when_MmioDecoder_l213_5) begin
      slRValid = io_slv_5_r_valid;
    end
    if(when_MmioDecoder_l213_6) begin
      slRValid = io_slv_6_r_valid;
    end
    if(when_MmioDecoder_l213_7) begin
      slRValid = io_slv_7_r_valid;
    end
    if(when_MmioDecoder_l213_8) begin
      slRValid = io_slv_8_r_valid;
    end
    if(when_MmioDecoder_l213_9) begin
      slRValid = io_slv_9_r_valid;
    end
  end

  always @(*) begin
    slRData = 32'h0;
    if(when_MmioDecoder_l213) begin
      slRData = io_slv_0_r_payload_data;
    end
    if(when_MmioDecoder_l213_1) begin
      slRData = io_slv_1_r_payload_data;
    end
    if(when_MmioDecoder_l213_2) begin
      slRData = io_slv_2_r_payload_data;
    end
    if(when_MmioDecoder_l213_3) begin
      slRData = io_slv_3_r_payload_data;
    end
    if(when_MmioDecoder_l213_4) begin
      slRData = io_slv_4_r_payload_data;
    end
    if(when_MmioDecoder_l213_5) begin
      slRData = io_slv_5_r_payload_data;
    end
    if(when_MmioDecoder_l213_6) begin
      slRData = io_slv_6_r_payload_data;
    end
    if(when_MmioDecoder_l213_7) begin
      slRData = io_slv_7_r_payload_data;
    end
    if(when_MmioDecoder_l213_8) begin
      slRData = io_slv_8_r_payload_data;
    end
    if(when_MmioDecoder_l213_9) begin
      slRData = io_slv_9_r_payload_data;
    end
  end

  always @(*) begin
    slRResp = 2'b00;
    if(when_MmioDecoder_l213) begin
      slRResp = io_slv_0_r_payload_resp;
    end
    if(when_MmioDecoder_l213_1) begin
      slRResp = io_slv_1_r_payload_resp;
    end
    if(when_MmioDecoder_l213_2) begin
      slRResp = io_slv_2_r_payload_resp;
    end
    if(when_MmioDecoder_l213_3) begin
      slRResp = io_slv_3_r_payload_resp;
    end
    if(when_MmioDecoder_l213_4) begin
      slRResp = io_slv_4_r_payload_resp;
    end
    if(when_MmioDecoder_l213_5) begin
      slRResp = io_slv_5_r_payload_resp;
    end
    if(when_MmioDecoder_l213_6) begin
      slRResp = io_slv_6_r_payload_resp;
    end
    if(when_MmioDecoder_l213_7) begin
      slRResp = io_slv_7_r_payload_resp;
    end
    if(when_MmioDecoder_l213_8) begin
      slRResp = io_slv_8_r_payload_resp;
    end
    if(when_MmioDecoder_l213_9) begin
      slRResp = io_slv_9_r_payload_resp;
    end
  end

  assign when_MmioDecoder_l213 = (rSelReg == 4'b0000);
  assign when_MmioDecoder_l213_1 = (rSelReg == 4'b0001);
  assign when_MmioDecoder_l213_2 = (rSelReg == 4'b0010);
  assign when_MmioDecoder_l213_3 = (rSelReg == 4'b0011);
  assign when_MmioDecoder_l213_4 = (rSelReg == 4'b0100);
  assign when_MmioDecoder_l213_5 = (rSelReg == 4'b0101);
  assign when_MmioDecoder_l213_6 = (rSelReg == 4'b0110);
  assign when_MmioDecoder_l213_7 = (rSelReg == 4'b0111);
  assign when_MmioDecoder_l213_8 = (rSelReg == 4'b1000);
  assign when_MmioDecoder_l213_9 = (rSelReg == 4'b1001);
  assign io_mst_r_valid = ((! rIdle) && (rDecerr || slRValid));
  assign io_mst_r_payload_data = (rDecerr ? 32'h0 : slRData);
  assign io_mst_r_payload_resp = (rDecerr ? 2'b11 : slRResp);
  assign when_MmioDecoder_l225 = (((! rIdle) && io_mst_r_ready) && (rDecerr || slRValid));
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      wIdle <= 1'b1;
      wWaitB <= 1'b0;
      wSelReg <= 4'b0000;
      wDecerr <= 1'b0;
      awAddrReg <= 32'h0;
      wDataReg <= 32'h0;
      wStrbReg <= 4'b0000;
      awGot <= 1'b0;
      wGot <= 1'b0;
      rIdle <= 1'b1;
      rSelReg <= 4'b0000;
      rDecerr <= 1'b0;
      arAddrReg <= 32'h0;
      arSent <= 1'b0;
    end else begin
      if(wIdle) begin
        if(io_mst_aw_valid) begin
          awAddrReg <= io_mst_aw_payload_addr;
          awGot <= 1'b1;
        end
        if(io_mst_w_valid) begin
          wDataReg <= io_mst_w_payload_data;
          wStrbReg <= io_mst_w_payload_strb;
          wGot <= 1'b1;
        end
      end
      if(doWrite) begin
        wSelReg <= wSel;
        wDecerr <= (wSel == 4'b1010);
        wIdle <= 1'b0;
        wWaitB <= 1'b1;
        awGot <= 1'b0;
        wGot <= 1'b0;
      end
      if(when_MmioDecoder_l163) begin
        wWaitB <= 1'b0;
        wIdle <= 1'b1;
      end
      if(when_MmioDecoder_l183) begin
        rSelReg <= _zz_rSelReg;
        rDecerr <= (_zz_rSelReg == 4'b1010);
        arAddrReg <= io_mst_ar_payload_addr;
        arSent <= 1'b1;
        rIdle <= 1'b0;
      end
      if(when_MmioDecoder_l225) begin
        rIdle <= 1'b1;
        arSent <= 1'b0;
      end
    end
  end


endmodule
