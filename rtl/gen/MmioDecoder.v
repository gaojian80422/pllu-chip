// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : MmioDecoder
// Git hash  : 0907a8a58c3d22c903765dde4b6fa0ce2849e5f4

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

  reg                 when_AxiLiteCrossbar_l53;
  reg                 _zz_io_mst_b_valid;
  reg        [3:0]    _zz_io_slv_0_b_ready;
  reg                 _zz_io_mst_b_valid_1;
  reg        [31:0]   _zz_switch_MmioDecoder_l54;
  reg        [31:0]   _zz_io_slv_0_w_payload_data;
  reg        [3:0]    _zz_io_slv_0_w_payload_strb;
  reg                 _zz_when_AxiLiteCrossbar_l90;
  reg                 _zz_when_AxiLiteCrossbar_l90_1;
  wire       [31:0]   _zz_switch_MmioDecoder_l54_1;
  wire       [3:0]    switch_MmioDecoder_l54;
  reg        [3:0]    _zz_io_mst_b_valid_2;
  reg                 _zz_io_slv_0_aw_valid;
  reg        [3:0]    _zz_io_slv_0_aw_valid_1;
  reg        [31:0]   _zz_io_slv_0_aw_payload_addr;
  reg        [31:0]   _zz_io_slv_0_w_payload_data_1;
  reg        [3:0]    _zz_io_slv_0_w_payload_strb_1;
  reg                 _zz_when_AxiLiteCrossbar_l103;
  wire                when_AxiLiteCrossbar_l85;
  wire                when_AxiLiteCrossbar_l85_1;
  wire                when_AxiLiteCrossbar_l85_2;
  wire                when_AxiLiteCrossbar_l85_3;
  wire                when_AxiLiteCrossbar_l85_4;
  wire                when_AxiLiteCrossbar_l85_5;
  wire                when_AxiLiteCrossbar_l85_6;
  wire                when_AxiLiteCrossbar_l85_7;
  wire                when_AxiLiteCrossbar_l85_8;
  wire                when_AxiLiteCrossbar_l85_9;
  wire                when_AxiLiteCrossbar_l90;
  wire                when_AxiLiteCrossbar_l103;
  reg                 _zz_io_mst_b_valid_3;
  reg        [1:0]    _zz_io_mst_b_payload_resp;
  wire                when_AxiLiteCrossbar_l128;
  wire                when_AxiLiteCrossbar_l128_1;
  wire                when_AxiLiteCrossbar_l128_2;
  wire                when_AxiLiteCrossbar_l128_3;
  wire                when_AxiLiteCrossbar_l128_4;
  wire                when_AxiLiteCrossbar_l128_5;
  wire                when_AxiLiteCrossbar_l128_6;
  wire                when_AxiLiteCrossbar_l128_7;
  wire                when_AxiLiteCrossbar_l128_8;
  wire                when_AxiLiteCrossbar_l128_9;
  wire                when_AxiLiteCrossbar_l137;
  reg                 _zz_io_mst_ar_ready;
  reg        [3:0]    _zz_io_slv_0_r_ready;
  reg                 _zz_io_mst_r_valid;
  reg                 _zz_io_mst_ar_ready_1;
  reg                 _zz_io_mst_ar_ready_2;
  reg        [3:0]    _zz_io_slv_0_ar_valid;
  reg        [31:0]   _zz_io_slv_0_ar_payload_addr;
  wire                when_AxiLiteCrossbar_l159;
  wire       [3:0]    switch_MmioDecoder_l54_1;
  reg        [3:0]    _zz_io_mst_r_valid_1;
  reg                 _zz_when_AxiLiteCrossbar_l179;
  wire                when_AxiLiteCrossbar_l173;
  wire                when_AxiLiteCrossbar_l173_1;
  wire                when_AxiLiteCrossbar_l173_2;
  wire                when_AxiLiteCrossbar_l173_3;
  wire                when_AxiLiteCrossbar_l173_4;
  wire                when_AxiLiteCrossbar_l173_5;
  wire                when_AxiLiteCrossbar_l173_6;
  wire                when_AxiLiteCrossbar_l173_7;
  wire                when_AxiLiteCrossbar_l173_8;
  wire                when_AxiLiteCrossbar_l173_9;
  wire                when_AxiLiteCrossbar_l179;
  reg                 _zz_io_mst_r_valid_2;
  reg        [31:0]   _zz_io_mst_r_payload_data;
  reg        [1:0]    _zz_io_mst_r_payload_resp;
  wire                when_AxiLiteCrossbar_l202;
  wire                when_AxiLiteCrossbar_l202_1;
  wire                when_AxiLiteCrossbar_l202_2;
  wire                when_AxiLiteCrossbar_l202_3;
  wire                when_AxiLiteCrossbar_l202_4;
  wire                when_AxiLiteCrossbar_l202_5;
  wire                when_AxiLiteCrossbar_l202_6;
  wire                when_AxiLiteCrossbar_l202_7;
  wire                when_AxiLiteCrossbar_l202_8;
  wire                when_AxiLiteCrossbar_l202_9;
  wire                when_AxiLiteCrossbar_l213;

  assign io_mst_aw_ready = when_AxiLiteCrossbar_l53;
  assign io_mst_w_ready = when_AxiLiteCrossbar_l53;
  assign _zz_switch_MmioDecoder_l54_1 = (_zz_when_AxiLiteCrossbar_l90 ? _zz_switch_MmioDecoder_l54 : io_mst_aw_payload_addr);
  assign switch_MmioDecoder_l54 = _zz_switch_MmioDecoder_l54_1[15 : 12];
  always @(*) begin
    _zz_io_mst_b_valid_2 = 4'b1010;
    case(switch_MmioDecoder_l54)
      4'b0000 : begin
        _zz_io_mst_b_valid_2 = 4'b0000;
      end
      4'b0001, 4'b0010, 4'b0011, 4'b0100 : begin
        _zz_io_mst_b_valid_2 = 4'b0001;
      end
      4'b0101 : begin
        _zz_io_mst_b_valid_2 = 4'b0010;
      end
      4'b0110 : begin
        _zz_io_mst_b_valid_2 = 4'b0011;
      end
      4'b0111 : begin
        _zz_io_mst_b_valid_2 = 4'b0100;
      end
      4'b1000 : begin
        _zz_io_mst_b_valid_2 = 4'b0101;
      end
      4'b1001 : begin
        _zz_io_mst_b_valid_2 = 4'b0110;
      end
      4'b1010 : begin
        _zz_io_mst_b_valid_2 = 4'b0111;
      end
      4'b1011 : begin
        _zz_io_mst_b_valid_2 = 4'b1000;
      end
      4'b1100 : begin
        _zz_io_mst_b_valid_2 = 4'b1001;
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    _zz_when_AxiLiteCrossbar_l103 = 1'b0;
    if(when_AxiLiteCrossbar_l85) begin
      _zz_when_AxiLiteCrossbar_l103 = (io_slv_0_aw_ready && io_slv_0_w_ready);
    end
    if(when_AxiLiteCrossbar_l85_1) begin
      _zz_when_AxiLiteCrossbar_l103 = (io_slv_1_aw_ready && io_slv_1_w_ready);
    end
    if(when_AxiLiteCrossbar_l85_2) begin
      _zz_when_AxiLiteCrossbar_l103 = (io_slv_2_aw_ready && io_slv_2_w_ready);
    end
    if(when_AxiLiteCrossbar_l85_3) begin
      _zz_when_AxiLiteCrossbar_l103 = (io_slv_3_aw_ready && io_slv_3_w_ready);
    end
    if(when_AxiLiteCrossbar_l85_4) begin
      _zz_when_AxiLiteCrossbar_l103 = (io_slv_4_aw_ready && io_slv_4_w_ready);
    end
    if(when_AxiLiteCrossbar_l85_5) begin
      _zz_when_AxiLiteCrossbar_l103 = (io_slv_5_aw_ready && io_slv_5_w_ready);
    end
    if(when_AxiLiteCrossbar_l85_6) begin
      _zz_when_AxiLiteCrossbar_l103 = (io_slv_6_aw_ready && io_slv_6_w_ready);
    end
    if(when_AxiLiteCrossbar_l85_7) begin
      _zz_when_AxiLiteCrossbar_l103 = (io_slv_7_aw_ready && io_slv_7_w_ready);
    end
    if(when_AxiLiteCrossbar_l85_8) begin
      _zz_when_AxiLiteCrossbar_l103 = (io_slv_8_aw_ready && io_slv_8_w_ready);
    end
    if(when_AxiLiteCrossbar_l85_9) begin
      _zz_when_AxiLiteCrossbar_l103 = (io_slv_9_aw_ready && io_slv_9_w_ready);
    end
  end

  assign when_AxiLiteCrossbar_l85 = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b0000));
  assign when_AxiLiteCrossbar_l85_1 = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b0001));
  assign when_AxiLiteCrossbar_l85_2 = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b0010));
  assign when_AxiLiteCrossbar_l85_3 = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b0011));
  assign when_AxiLiteCrossbar_l85_4 = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b0100));
  assign when_AxiLiteCrossbar_l85_5 = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b0101));
  assign when_AxiLiteCrossbar_l85_6 = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b0110));
  assign when_AxiLiteCrossbar_l85_7 = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b0111));
  assign when_AxiLiteCrossbar_l85_8 = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b1000));
  assign when_AxiLiteCrossbar_l85_9 = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b1001));
  assign when_AxiLiteCrossbar_l90 = (((when_AxiLiteCrossbar_l53 && (_zz_when_AxiLiteCrossbar_l90 || (when_AxiLiteCrossbar_l53 && io_mst_aw_valid))) && (_zz_when_AxiLiteCrossbar_l90_1 || (when_AxiLiteCrossbar_l53 && io_mst_w_valid))) && (! _zz_io_slv_0_aw_valid));
  assign when_AxiLiteCrossbar_l103 = (_zz_io_slv_0_aw_valid && (_zz_io_mst_b_valid_1 || _zz_when_AxiLiteCrossbar_l103));
  assign io_slv_0_aw_valid = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b0000));
  assign io_slv_0_aw_payload_addr = _zz_io_slv_0_aw_payload_addr;
  assign io_slv_0_aw_payload_prot = 3'b000;
  assign io_slv_0_w_valid = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b0000));
  assign io_slv_0_w_payload_data = _zz_io_slv_0_w_payload_data_1;
  assign io_slv_0_w_payload_strb = _zz_io_slv_0_w_payload_strb_1;
  assign io_slv_0_b_ready = (_zz_io_mst_b_valid && (_zz_io_slv_0_b_ready == 4'b0000));
  assign io_slv_1_aw_valid = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b0001));
  assign io_slv_1_aw_payload_addr = _zz_io_slv_0_aw_payload_addr;
  assign io_slv_1_aw_payload_prot = 3'b000;
  assign io_slv_1_w_valid = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b0001));
  assign io_slv_1_w_payload_data = _zz_io_slv_0_w_payload_data_1;
  assign io_slv_1_w_payload_strb = _zz_io_slv_0_w_payload_strb_1;
  assign io_slv_1_b_ready = (_zz_io_mst_b_valid && (_zz_io_slv_0_b_ready == 4'b0001));
  assign io_slv_2_aw_valid = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b0010));
  assign io_slv_2_aw_payload_addr = _zz_io_slv_0_aw_payload_addr;
  assign io_slv_2_aw_payload_prot = 3'b000;
  assign io_slv_2_w_valid = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b0010));
  assign io_slv_2_w_payload_data = _zz_io_slv_0_w_payload_data_1;
  assign io_slv_2_w_payload_strb = _zz_io_slv_0_w_payload_strb_1;
  assign io_slv_2_b_ready = (_zz_io_mst_b_valid && (_zz_io_slv_0_b_ready == 4'b0010));
  assign io_slv_3_aw_valid = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b0011));
  assign io_slv_3_aw_payload_addr = _zz_io_slv_0_aw_payload_addr;
  assign io_slv_3_aw_payload_prot = 3'b000;
  assign io_slv_3_w_valid = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b0011));
  assign io_slv_3_w_payload_data = _zz_io_slv_0_w_payload_data_1;
  assign io_slv_3_w_payload_strb = _zz_io_slv_0_w_payload_strb_1;
  assign io_slv_3_b_ready = (_zz_io_mst_b_valid && (_zz_io_slv_0_b_ready == 4'b0011));
  assign io_slv_4_aw_valid = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b0100));
  assign io_slv_4_aw_payload_addr = _zz_io_slv_0_aw_payload_addr;
  assign io_slv_4_aw_payload_prot = 3'b000;
  assign io_slv_4_w_valid = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b0100));
  assign io_slv_4_w_payload_data = _zz_io_slv_0_w_payload_data_1;
  assign io_slv_4_w_payload_strb = _zz_io_slv_0_w_payload_strb_1;
  assign io_slv_4_b_ready = (_zz_io_mst_b_valid && (_zz_io_slv_0_b_ready == 4'b0100));
  assign io_slv_5_aw_valid = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b0101));
  assign io_slv_5_aw_payload_addr = _zz_io_slv_0_aw_payload_addr;
  assign io_slv_5_aw_payload_prot = 3'b000;
  assign io_slv_5_w_valid = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b0101));
  assign io_slv_5_w_payload_data = _zz_io_slv_0_w_payload_data_1;
  assign io_slv_5_w_payload_strb = _zz_io_slv_0_w_payload_strb_1;
  assign io_slv_5_b_ready = (_zz_io_mst_b_valid && (_zz_io_slv_0_b_ready == 4'b0101));
  assign io_slv_6_aw_valid = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b0110));
  assign io_slv_6_aw_payload_addr = _zz_io_slv_0_aw_payload_addr;
  assign io_slv_6_aw_payload_prot = 3'b000;
  assign io_slv_6_w_valid = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b0110));
  assign io_slv_6_w_payload_data = _zz_io_slv_0_w_payload_data_1;
  assign io_slv_6_w_payload_strb = _zz_io_slv_0_w_payload_strb_1;
  assign io_slv_6_b_ready = (_zz_io_mst_b_valid && (_zz_io_slv_0_b_ready == 4'b0110));
  assign io_slv_7_aw_valid = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b0111));
  assign io_slv_7_aw_payload_addr = _zz_io_slv_0_aw_payload_addr;
  assign io_slv_7_aw_payload_prot = 3'b000;
  assign io_slv_7_w_valid = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b0111));
  assign io_slv_7_w_payload_data = _zz_io_slv_0_w_payload_data_1;
  assign io_slv_7_w_payload_strb = _zz_io_slv_0_w_payload_strb_1;
  assign io_slv_7_b_ready = (_zz_io_mst_b_valid && (_zz_io_slv_0_b_ready == 4'b0111));
  assign io_slv_8_aw_valid = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b1000));
  assign io_slv_8_aw_payload_addr = _zz_io_slv_0_aw_payload_addr;
  assign io_slv_8_aw_payload_prot = 3'b000;
  assign io_slv_8_w_valid = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b1000));
  assign io_slv_8_w_payload_data = _zz_io_slv_0_w_payload_data_1;
  assign io_slv_8_w_payload_strb = _zz_io_slv_0_w_payload_strb_1;
  assign io_slv_8_b_ready = (_zz_io_mst_b_valid && (_zz_io_slv_0_b_ready == 4'b1000));
  assign io_slv_9_aw_valid = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b1001));
  assign io_slv_9_aw_payload_addr = _zz_io_slv_0_aw_payload_addr;
  assign io_slv_9_aw_payload_prot = 3'b000;
  assign io_slv_9_w_valid = (_zz_io_slv_0_aw_valid && (_zz_io_slv_0_aw_valid_1 == 4'b1001));
  assign io_slv_9_w_payload_data = _zz_io_slv_0_w_payload_data_1;
  assign io_slv_9_w_payload_strb = _zz_io_slv_0_w_payload_strb_1;
  assign io_slv_9_b_ready = (_zz_io_mst_b_valid && (_zz_io_slv_0_b_ready == 4'b1001));
  always @(*) begin
    _zz_io_mst_b_valid_3 = 1'b0;
    if(when_AxiLiteCrossbar_l128) begin
      _zz_io_mst_b_valid_3 = io_slv_0_b_valid;
    end
    if(when_AxiLiteCrossbar_l128_1) begin
      _zz_io_mst_b_valid_3 = io_slv_1_b_valid;
    end
    if(when_AxiLiteCrossbar_l128_2) begin
      _zz_io_mst_b_valid_3 = io_slv_2_b_valid;
    end
    if(when_AxiLiteCrossbar_l128_3) begin
      _zz_io_mst_b_valid_3 = io_slv_3_b_valid;
    end
    if(when_AxiLiteCrossbar_l128_4) begin
      _zz_io_mst_b_valid_3 = io_slv_4_b_valid;
    end
    if(when_AxiLiteCrossbar_l128_5) begin
      _zz_io_mst_b_valid_3 = io_slv_5_b_valid;
    end
    if(when_AxiLiteCrossbar_l128_6) begin
      _zz_io_mst_b_valid_3 = io_slv_6_b_valid;
    end
    if(when_AxiLiteCrossbar_l128_7) begin
      _zz_io_mst_b_valid_3 = io_slv_7_b_valid;
    end
    if(when_AxiLiteCrossbar_l128_8) begin
      _zz_io_mst_b_valid_3 = io_slv_8_b_valid;
    end
    if(when_AxiLiteCrossbar_l128_9) begin
      _zz_io_mst_b_valid_3 = io_slv_9_b_valid;
    end
  end

  always @(*) begin
    _zz_io_mst_b_payload_resp = 2'b00;
    if(when_AxiLiteCrossbar_l128) begin
      _zz_io_mst_b_payload_resp = io_slv_0_b_payload_resp;
    end
    if(when_AxiLiteCrossbar_l128_1) begin
      _zz_io_mst_b_payload_resp = io_slv_1_b_payload_resp;
    end
    if(when_AxiLiteCrossbar_l128_2) begin
      _zz_io_mst_b_payload_resp = io_slv_2_b_payload_resp;
    end
    if(when_AxiLiteCrossbar_l128_3) begin
      _zz_io_mst_b_payload_resp = io_slv_3_b_payload_resp;
    end
    if(when_AxiLiteCrossbar_l128_4) begin
      _zz_io_mst_b_payload_resp = io_slv_4_b_payload_resp;
    end
    if(when_AxiLiteCrossbar_l128_5) begin
      _zz_io_mst_b_payload_resp = io_slv_5_b_payload_resp;
    end
    if(when_AxiLiteCrossbar_l128_6) begin
      _zz_io_mst_b_payload_resp = io_slv_6_b_payload_resp;
    end
    if(when_AxiLiteCrossbar_l128_7) begin
      _zz_io_mst_b_payload_resp = io_slv_7_b_payload_resp;
    end
    if(when_AxiLiteCrossbar_l128_8) begin
      _zz_io_mst_b_payload_resp = io_slv_8_b_payload_resp;
    end
    if(when_AxiLiteCrossbar_l128_9) begin
      _zz_io_mst_b_payload_resp = io_slv_9_b_payload_resp;
    end
  end

  assign when_AxiLiteCrossbar_l128 = (_zz_io_slv_0_b_ready == 4'b0000);
  assign when_AxiLiteCrossbar_l128_1 = (_zz_io_slv_0_b_ready == 4'b0001);
  assign when_AxiLiteCrossbar_l128_2 = (_zz_io_slv_0_b_ready == 4'b0010);
  assign when_AxiLiteCrossbar_l128_3 = (_zz_io_slv_0_b_ready == 4'b0011);
  assign when_AxiLiteCrossbar_l128_4 = (_zz_io_slv_0_b_ready == 4'b0100);
  assign when_AxiLiteCrossbar_l128_5 = (_zz_io_slv_0_b_ready == 4'b0101);
  assign when_AxiLiteCrossbar_l128_6 = (_zz_io_slv_0_b_ready == 4'b0110);
  assign when_AxiLiteCrossbar_l128_7 = (_zz_io_slv_0_b_ready == 4'b0111);
  assign when_AxiLiteCrossbar_l128_8 = (_zz_io_slv_0_b_ready == 4'b1000);
  assign when_AxiLiteCrossbar_l128_9 = (_zz_io_slv_0_b_ready == 4'b1001);
  assign io_mst_b_valid = (_zz_io_mst_b_valid && (_zz_io_mst_b_valid_1 || _zz_io_mst_b_valid_3));
  assign io_mst_b_payload_resp = (_zz_io_mst_b_valid_1 ? 2'b11 : _zz_io_mst_b_payload_resp);
  assign when_AxiLiteCrossbar_l137 = ((_zz_io_mst_b_valid && io_mst_b_ready) && (_zz_io_mst_b_valid_1 || _zz_io_mst_b_valid_3));
  assign io_mst_ar_ready = ((_zz_io_mst_ar_ready && (! _zz_io_mst_ar_ready_1)) && (! _zz_io_mst_ar_ready_2));
  assign when_AxiLiteCrossbar_l159 = (((_zz_io_mst_ar_ready && (! _zz_io_mst_ar_ready_1)) && (! _zz_io_mst_ar_ready_2)) && io_mst_ar_valid);
  assign switch_MmioDecoder_l54_1 = io_mst_ar_payload_addr[15 : 12];
  always @(*) begin
    _zz_io_mst_r_valid_1 = 4'b1010;
    case(switch_MmioDecoder_l54_1)
      4'b0000 : begin
        _zz_io_mst_r_valid_1 = 4'b0000;
      end
      4'b0001, 4'b0010, 4'b0011, 4'b0100 : begin
        _zz_io_mst_r_valid_1 = 4'b0001;
      end
      4'b0101 : begin
        _zz_io_mst_r_valid_1 = 4'b0010;
      end
      4'b0110 : begin
        _zz_io_mst_r_valid_1 = 4'b0011;
      end
      4'b0111 : begin
        _zz_io_mst_r_valid_1 = 4'b0100;
      end
      4'b1000 : begin
        _zz_io_mst_r_valid_1 = 4'b0101;
      end
      4'b1001 : begin
        _zz_io_mst_r_valid_1 = 4'b0110;
      end
      4'b1010 : begin
        _zz_io_mst_r_valid_1 = 4'b0111;
      end
      4'b1011 : begin
        _zz_io_mst_r_valid_1 = 4'b1000;
      end
      4'b1100 : begin
        _zz_io_mst_r_valid_1 = 4'b1001;
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    _zz_when_AxiLiteCrossbar_l179 = 1'b0;
    if(when_AxiLiteCrossbar_l173) begin
      _zz_when_AxiLiteCrossbar_l179 = io_slv_0_ar_ready;
    end
    if(when_AxiLiteCrossbar_l173_1) begin
      _zz_when_AxiLiteCrossbar_l179 = io_slv_1_ar_ready;
    end
    if(when_AxiLiteCrossbar_l173_2) begin
      _zz_when_AxiLiteCrossbar_l179 = io_slv_2_ar_ready;
    end
    if(when_AxiLiteCrossbar_l173_3) begin
      _zz_when_AxiLiteCrossbar_l179 = io_slv_3_ar_ready;
    end
    if(when_AxiLiteCrossbar_l173_4) begin
      _zz_when_AxiLiteCrossbar_l179 = io_slv_4_ar_ready;
    end
    if(when_AxiLiteCrossbar_l173_5) begin
      _zz_when_AxiLiteCrossbar_l179 = io_slv_5_ar_ready;
    end
    if(when_AxiLiteCrossbar_l173_6) begin
      _zz_when_AxiLiteCrossbar_l179 = io_slv_6_ar_ready;
    end
    if(when_AxiLiteCrossbar_l173_7) begin
      _zz_when_AxiLiteCrossbar_l179 = io_slv_7_ar_ready;
    end
    if(when_AxiLiteCrossbar_l173_8) begin
      _zz_when_AxiLiteCrossbar_l179 = io_slv_8_ar_ready;
    end
    if(when_AxiLiteCrossbar_l173_9) begin
      _zz_when_AxiLiteCrossbar_l179 = io_slv_9_ar_ready;
    end
  end

  assign when_AxiLiteCrossbar_l173 = (_zz_io_mst_ar_ready_2 && (_zz_io_slv_0_ar_valid == 4'b0000));
  assign when_AxiLiteCrossbar_l173_1 = (_zz_io_mst_ar_ready_2 && (_zz_io_slv_0_ar_valid == 4'b0001));
  assign when_AxiLiteCrossbar_l173_2 = (_zz_io_mst_ar_ready_2 && (_zz_io_slv_0_ar_valid == 4'b0010));
  assign when_AxiLiteCrossbar_l173_3 = (_zz_io_mst_ar_ready_2 && (_zz_io_slv_0_ar_valid == 4'b0011));
  assign when_AxiLiteCrossbar_l173_4 = (_zz_io_mst_ar_ready_2 && (_zz_io_slv_0_ar_valid == 4'b0100));
  assign when_AxiLiteCrossbar_l173_5 = (_zz_io_mst_ar_ready_2 && (_zz_io_slv_0_ar_valid == 4'b0101));
  assign when_AxiLiteCrossbar_l173_6 = (_zz_io_mst_ar_ready_2 && (_zz_io_slv_0_ar_valid == 4'b0110));
  assign when_AxiLiteCrossbar_l173_7 = (_zz_io_mst_ar_ready_2 && (_zz_io_slv_0_ar_valid == 4'b0111));
  assign when_AxiLiteCrossbar_l173_8 = (_zz_io_mst_ar_ready_2 && (_zz_io_slv_0_ar_valid == 4'b1000));
  assign when_AxiLiteCrossbar_l173_9 = (_zz_io_mst_ar_ready_2 && (_zz_io_slv_0_ar_valid == 4'b1001));
  assign when_AxiLiteCrossbar_l179 = (_zz_io_mst_ar_ready_2 && (_zz_io_mst_r_valid || _zz_when_AxiLiteCrossbar_l179));
  assign io_slv_0_ar_valid = (_zz_io_mst_ar_ready_2 && (_zz_io_slv_0_ar_valid == 4'b0000));
  assign io_slv_0_ar_payload_addr = _zz_io_slv_0_ar_payload_addr;
  assign io_slv_0_ar_payload_prot = 3'b000;
  assign io_slv_0_r_ready = (((! _zz_io_mst_ar_ready) && (_zz_io_slv_0_r_ready == 4'b0000)) && io_mst_r_ready);
  assign io_slv_1_ar_valid = (_zz_io_mst_ar_ready_2 && (_zz_io_slv_0_ar_valid == 4'b0001));
  assign io_slv_1_ar_payload_addr = _zz_io_slv_0_ar_payload_addr;
  assign io_slv_1_ar_payload_prot = 3'b000;
  assign io_slv_1_r_ready = (((! _zz_io_mst_ar_ready) && (_zz_io_slv_0_r_ready == 4'b0001)) && io_mst_r_ready);
  assign io_slv_2_ar_valid = (_zz_io_mst_ar_ready_2 && (_zz_io_slv_0_ar_valid == 4'b0010));
  assign io_slv_2_ar_payload_addr = _zz_io_slv_0_ar_payload_addr;
  assign io_slv_2_ar_payload_prot = 3'b000;
  assign io_slv_2_r_ready = (((! _zz_io_mst_ar_ready) && (_zz_io_slv_0_r_ready == 4'b0010)) && io_mst_r_ready);
  assign io_slv_3_ar_valid = (_zz_io_mst_ar_ready_2 && (_zz_io_slv_0_ar_valid == 4'b0011));
  assign io_slv_3_ar_payload_addr = _zz_io_slv_0_ar_payload_addr;
  assign io_slv_3_ar_payload_prot = 3'b000;
  assign io_slv_3_r_ready = (((! _zz_io_mst_ar_ready) && (_zz_io_slv_0_r_ready == 4'b0011)) && io_mst_r_ready);
  assign io_slv_4_ar_valid = (_zz_io_mst_ar_ready_2 && (_zz_io_slv_0_ar_valid == 4'b0100));
  assign io_slv_4_ar_payload_addr = _zz_io_slv_0_ar_payload_addr;
  assign io_slv_4_ar_payload_prot = 3'b000;
  assign io_slv_4_r_ready = (((! _zz_io_mst_ar_ready) && (_zz_io_slv_0_r_ready == 4'b0100)) && io_mst_r_ready);
  assign io_slv_5_ar_valid = (_zz_io_mst_ar_ready_2 && (_zz_io_slv_0_ar_valid == 4'b0101));
  assign io_slv_5_ar_payload_addr = _zz_io_slv_0_ar_payload_addr;
  assign io_slv_5_ar_payload_prot = 3'b000;
  assign io_slv_5_r_ready = (((! _zz_io_mst_ar_ready) && (_zz_io_slv_0_r_ready == 4'b0101)) && io_mst_r_ready);
  assign io_slv_6_ar_valid = (_zz_io_mst_ar_ready_2 && (_zz_io_slv_0_ar_valid == 4'b0110));
  assign io_slv_6_ar_payload_addr = _zz_io_slv_0_ar_payload_addr;
  assign io_slv_6_ar_payload_prot = 3'b000;
  assign io_slv_6_r_ready = (((! _zz_io_mst_ar_ready) && (_zz_io_slv_0_r_ready == 4'b0110)) && io_mst_r_ready);
  assign io_slv_7_ar_valid = (_zz_io_mst_ar_ready_2 && (_zz_io_slv_0_ar_valid == 4'b0111));
  assign io_slv_7_ar_payload_addr = _zz_io_slv_0_ar_payload_addr;
  assign io_slv_7_ar_payload_prot = 3'b000;
  assign io_slv_7_r_ready = (((! _zz_io_mst_ar_ready) && (_zz_io_slv_0_r_ready == 4'b0111)) && io_mst_r_ready);
  assign io_slv_8_ar_valid = (_zz_io_mst_ar_ready_2 && (_zz_io_slv_0_ar_valid == 4'b1000));
  assign io_slv_8_ar_payload_addr = _zz_io_slv_0_ar_payload_addr;
  assign io_slv_8_ar_payload_prot = 3'b000;
  assign io_slv_8_r_ready = (((! _zz_io_mst_ar_ready) && (_zz_io_slv_0_r_ready == 4'b1000)) && io_mst_r_ready);
  assign io_slv_9_ar_valid = (_zz_io_mst_ar_ready_2 && (_zz_io_slv_0_ar_valid == 4'b1001));
  assign io_slv_9_ar_payload_addr = _zz_io_slv_0_ar_payload_addr;
  assign io_slv_9_ar_payload_prot = 3'b000;
  assign io_slv_9_r_ready = (((! _zz_io_mst_ar_ready) && (_zz_io_slv_0_r_ready == 4'b1001)) && io_mst_r_ready);
  always @(*) begin
    _zz_io_mst_r_valid_2 = 1'b0;
    if(when_AxiLiteCrossbar_l202) begin
      _zz_io_mst_r_valid_2 = io_slv_0_r_valid;
    end
    if(when_AxiLiteCrossbar_l202_1) begin
      _zz_io_mst_r_valid_2 = io_slv_1_r_valid;
    end
    if(when_AxiLiteCrossbar_l202_2) begin
      _zz_io_mst_r_valid_2 = io_slv_2_r_valid;
    end
    if(when_AxiLiteCrossbar_l202_3) begin
      _zz_io_mst_r_valid_2 = io_slv_3_r_valid;
    end
    if(when_AxiLiteCrossbar_l202_4) begin
      _zz_io_mst_r_valid_2 = io_slv_4_r_valid;
    end
    if(when_AxiLiteCrossbar_l202_5) begin
      _zz_io_mst_r_valid_2 = io_slv_5_r_valid;
    end
    if(when_AxiLiteCrossbar_l202_6) begin
      _zz_io_mst_r_valid_2 = io_slv_6_r_valid;
    end
    if(when_AxiLiteCrossbar_l202_7) begin
      _zz_io_mst_r_valid_2 = io_slv_7_r_valid;
    end
    if(when_AxiLiteCrossbar_l202_8) begin
      _zz_io_mst_r_valid_2 = io_slv_8_r_valid;
    end
    if(when_AxiLiteCrossbar_l202_9) begin
      _zz_io_mst_r_valid_2 = io_slv_9_r_valid;
    end
  end

  always @(*) begin
    _zz_io_mst_r_payload_data = 32'h0;
    if(when_AxiLiteCrossbar_l202) begin
      _zz_io_mst_r_payload_data = io_slv_0_r_payload_data;
    end
    if(when_AxiLiteCrossbar_l202_1) begin
      _zz_io_mst_r_payload_data = io_slv_1_r_payload_data;
    end
    if(when_AxiLiteCrossbar_l202_2) begin
      _zz_io_mst_r_payload_data = io_slv_2_r_payload_data;
    end
    if(when_AxiLiteCrossbar_l202_3) begin
      _zz_io_mst_r_payload_data = io_slv_3_r_payload_data;
    end
    if(when_AxiLiteCrossbar_l202_4) begin
      _zz_io_mst_r_payload_data = io_slv_4_r_payload_data;
    end
    if(when_AxiLiteCrossbar_l202_5) begin
      _zz_io_mst_r_payload_data = io_slv_5_r_payload_data;
    end
    if(when_AxiLiteCrossbar_l202_6) begin
      _zz_io_mst_r_payload_data = io_slv_6_r_payload_data;
    end
    if(when_AxiLiteCrossbar_l202_7) begin
      _zz_io_mst_r_payload_data = io_slv_7_r_payload_data;
    end
    if(when_AxiLiteCrossbar_l202_8) begin
      _zz_io_mst_r_payload_data = io_slv_8_r_payload_data;
    end
    if(when_AxiLiteCrossbar_l202_9) begin
      _zz_io_mst_r_payload_data = io_slv_9_r_payload_data;
    end
  end

  always @(*) begin
    _zz_io_mst_r_payload_resp = 2'b00;
    if(when_AxiLiteCrossbar_l202) begin
      _zz_io_mst_r_payload_resp = io_slv_0_r_payload_resp;
    end
    if(when_AxiLiteCrossbar_l202_1) begin
      _zz_io_mst_r_payload_resp = io_slv_1_r_payload_resp;
    end
    if(when_AxiLiteCrossbar_l202_2) begin
      _zz_io_mst_r_payload_resp = io_slv_2_r_payload_resp;
    end
    if(when_AxiLiteCrossbar_l202_3) begin
      _zz_io_mst_r_payload_resp = io_slv_3_r_payload_resp;
    end
    if(when_AxiLiteCrossbar_l202_4) begin
      _zz_io_mst_r_payload_resp = io_slv_4_r_payload_resp;
    end
    if(when_AxiLiteCrossbar_l202_5) begin
      _zz_io_mst_r_payload_resp = io_slv_5_r_payload_resp;
    end
    if(when_AxiLiteCrossbar_l202_6) begin
      _zz_io_mst_r_payload_resp = io_slv_6_r_payload_resp;
    end
    if(when_AxiLiteCrossbar_l202_7) begin
      _zz_io_mst_r_payload_resp = io_slv_7_r_payload_resp;
    end
    if(when_AxiLiteCrossbar_l202_8) begin
      _zz_io_mst_r_payload_resp = io_slv_8_r_payload_resp;
    end
    if(when_AxiLiteCrossbar_l202_9) begin
      _zz_io_mst_r_payload_resp = io_slv_9_r_payload_resp;
    end
  end

  assign when_AxiLiteCrossbar_l202 = (_zz_io_slv_0_r_ready == 4'b0000);
  assign when_AxiLiteCrossbar_l202_1 = (_zz_io_slv_0_r_ready == 4'b0001);
  assign when_AxiLiteCrossbar_l202_2 = (_zz_io_slv_0_r_ready == 4'b0010);
  assign when_AxiLiteCrossbar_l202_3 = (_zz_io_slv_0_r_ready == 4'b0011);
  assign when_AxiLiteCrossbar_l202_4 = (_zz_io_slv_0_r_ready == 4'b0100);
  assign when_AxiLiteCrossbar_l202_5 = (_zz_io_slv_0_r_ready == 4'b0101);
  assign when_AxiLiteCrossbar_l202_6 = (_zz_io_slv_0_r_ready == 4'b0110);
  assign when_AxiLiteCrossbar_l202_7 = (_zz_io_slv_0_r_ready == 4'b0111);
  assign when_AxiLiteCrossbar_l202_8 = (_zz_io_slv_0_r_ready == 4'b1000);
  assign when_AxiLiteCrossbar_l202_9 = (_zz_io_slv_0_r_ready == 4'b1001);
  assign io_mst_r_valid = ((! _zz_io_mst_ar_ready) && (_zz_io_mst_r_valid || _zz_io_mst_r_valid_2));
  assign io_mst_r_payload_data = (_zz_io_mst_r_valid ? 32'hdeadbeef : _zz_io_mst_r_payload_data);
  assign io_mst_r_payload_resp = (_zz_io_mst_r_valid ? 2'b11 : _zz_io_mst_r_payload_resp);
  assign when_AxiLiteCrossbar_l213 = (((! _zz_io_mst_ar_ready) && io_mst_r_ready) && (_zz_io_mst_r_valid || _zz_io_mst_r_valid_2));
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      when_AxiLiteCrossbar_l53 <= 1'b1;
      _zz_io_mst_b_valid <= 1'b0;
      _zz_io_slv_0_b_ready <= 4'b0000;
      _zz_io_mst_b_valid_1 <= 1'b0;
      _zz_switch_MmioDecoder_l54 <= 32'h0;
      _zz_io_slv_0_w_payload_data <= 32'h0;
      _zz_io_slv_0_w_payload_strb <= 4'b0000;
      _zz_when_AxiLiteCrossbar_l90 <= 1'b0;
      _zz_when_AxiLiteCrossbar_l90_1 <= 1'b0;
      _zz_io_slv_0_aw_valid <= 1'b0;
      _zz_io_mst_ar_ready <= 1'b1;
      _zz_io_slv_0_r_ready <= 4'b0000;
      _zz_io_mst_r_valid <= 1'b0;
      _zz_io_mst_ar_ready_1 <= 1'b0;
      _zz_io_mst_ar_ready_2 <= 1'b0;
    end else begin
      if(when_AxiLiteCrossbar_l53) begin
        if(io_mst_aw_valid) begin
          _zz_switch_MmioDecoder_l54 <= io_mst_aw_payload_addr;
          _zz_when_AxiLiteCrossbar_l90 <= 1'b1;
        end
        if(io_mst_w_valid) begin
          _zz_io_slv_0_w_payload_data <= io_mst_w_payload_data;
          _zz_io_slv_0_w_payload_strb <= io_mst_w_payload_strb;
          _zz_when_AxiLiteCrossbar_l90_1 <= 1'b1;
        end
      end
      if(when_AxiLiteCrossbar_l90) begin
        _zz_io_slv_0_aw_valid <= 1'b1;
        _zz_io_slv_0_b_ready <= _zz_io_mst_b_valid_2;
        _zz_io_mst_b_valid_1 <= (_zz_io_mst_b_valid_2 == 4'b1010);
        _zz_when_AxiLiteCrossbar_l90 <= 1'b0;
        _zz_when_AxiLiteCrossbar_l90_1 <= 1'b0;
      end
      if(when_AxiLiteCrossbar_l103) begin
        _zz_io_slv_0_aw_valid <= 1'b0;
        when_AxiLiteCrossbar_l53 <= 1'b0;
        _zz_io_mst_b_valid <= 1'b1;
      end
      if(when_AxiLiteCrossbar_l137) begin
        _zz_io_mst_b_valid <= 1'b0;
        when_AxiLiteCrossbar_l53 <= 1'b1;
      end
      if(when_AxiLiteCrossbar_l159) begin
        _zz_io_slv_0_r_ready <= _zz_io_mst_r_valid_1;
        _zz_io_mst_r_valid <= (_zz_io_mst_r_valid_1 == 4'b1010);
        _zz_io_mst_ar_ready_2 <= 1'b1;
      end
      if(when_AxiLiteCrossbar_l179) begin
        _zz_io_mst_ar_ready_2 <= 1'b0;
        _zz_io_mst_ar_ready_1 <= 1'b1;
        _zz_io_mst_ar_ready <= 1'b0;
      end
      if(when_AxiLiteCrossbar_l213) begin
        _zz_io_mst_ar_ready <= 1'b1;
        _zz_io_mst_ar_ready_1 <= 1'b0;
      end
    end
  end

  always @(posedge clk) begin
    if(when_AxiLiteCrossbar_l90) begin
      _zz_io_slv_0_aw_valid_1 <= _zz_io_mst_b_valid_2;
      _zz_io_slv_0_aw_payload_addr <= _zz_switch_MmioDecoder_l54_1;
      _zz_io_slv_0_w_payload_data_1 <= (_zz_when_AxiLiteCrossbar_l90_1 ? _zz_io_slv_0_w_payload_data : io_mst_w_payload_data);
      _zz_io_slv_0_w_payload_strb_1 <= (_zz_when_AxiLiteCrossbar_l90_1 ? _zz_io_slv_0_w_payload_strb : io_mst_w_payload_strb);
    end
    if(when_AxiLiteCrossbar_l159) begin
      _zz_io_slv_0_ar_valid <= _zz_io_mst_r_valid_1;
      _zz_io_slv_0_ar_payload_addr <= io_mst_ar_payload_addr;
    end
  end


endmodule
