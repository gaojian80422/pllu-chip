// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : MacArrayV2
// Git hash  : 88bb3a91a05eee176d8f6cd8ce4cd40cfcd3c2e3

`timescale 1ns/1ps

module MacArrayV2 (
  input  wire          io_start,
  input  wire [1:0]    io_mode,
  input  wire          io_accum,
  input  wire          io_output_mode,
  input  wire [255:0]  io_weights,
  input  wire [127:0]  io_activations,
  input  wire [127:0]  io_scale_data,
  input  wire          io_scale_load,
  input  wire [13:0]   io_kCount,
  input  wire          io_weightWr,
  input  wire          io_weightWrToShadow,
  input  wire [2:0]    io_weightWrRow,
  output wire          io_done,
  output wire          io_busy,
  output wire [255:0]  io_result_raw,
  output wire [127:0]  io_result_fp16,
  input  wire          clk,
  input  wire          reset
);
  localparam State_IDLE = 3'd0;
  localparam State_LOAD_WEIGHT = 3'd1;
  localparam State_COMPUTE = 3'd2;
  localparam State_DEQUANT = 3'd3;
  localparam State_DONE = 3'd4;

  wire       [3:0]    _zz_act_int4;
  wire       [3:0]    _zz_act_int4_1;
  wire       [3:0]    _zz_act_int4_2;
  wire       [3:0]    _zz_act_int4_3;
  wire       [3:0]    _zz_act_int4_4;
  wire       [3:0]    _zz_act_int4_5;
  wire       [3:0]    _zz_act_int4_6;
  wire       [3:0]    _zz_act_int4_7;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l159;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l165_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l165_2_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l165_2_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l165_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l165_3_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l165_3_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l165_4;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l165_4_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l165_4_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l159_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l159_2_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l159_2_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l159_2_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l165_5;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l165_5_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l165_5_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l165_5_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_3_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_3_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_4_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_4_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_4_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_7;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_8;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_8_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_8_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_9;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_9_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_9_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_9_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_5_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_5_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_5_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_5_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_5_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_5_6;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_2;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_2_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l581_2_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_8;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_10;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_11;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_13;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_14;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l496;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_2;
  wire       [4:0]    _zz__zz_dequant_fp16_0_4;
  wire       [5:0]    _zz__zz_dequant_fp16_0_4_1;
  wire       [5:0]    _zz__zz_dequant_fp16_0_4_2;
  wire       [5:0]    _zz__zz_dequant_fp16_0_4_3;
  wire       [32:0]   _zz__zz_dequant_fp16_0_9;
  wire       [32:0]   _zz__zz_dequant_fp16_0_9_1;
  wire       [10:0]   _zz__zz_dequant_fp16_0_10;
  wire       [10:0]   _zz__zz_dequant_fp16_0_10_1;
  wire       [0:0]    _zz__zz_dequant_fp16_0_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_2_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_2_2;
  wire       [4:0]    _zz__zz_dequant_fp16_0;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l159_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l165_8;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l165_8_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l165_8_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l165_9;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l165_9_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l165_9_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l165_10;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l165_10_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l165_10_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l159_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l159_5_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l159_5_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l159_5_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l165_11;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l165_11_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l165_11_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l165_11_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_13;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_13_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_13_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_14;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_14_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_14_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_14_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_10_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_10_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_10_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_10_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_10_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_18;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_18_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_18_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_19;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_19_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_19_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_19_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_15_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_15_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_15_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_15_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_15_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_5_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l581_5_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_1_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_1_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_1_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_1_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_1_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_1_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_1_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_1_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_1_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_1_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_1_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_1_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_1_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_1_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_1_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l496_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_1_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_1_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_1_3;
  wire       [4:0]    _zz__zz_dequant_fp16_1_4;
  wire       [5:0]    _zz__zz_dequant_fp16_1_4_1;
  wire       [5:0]    _zz__zz_dequant_fp16_1_4_2;
  wire       [5:0]    _zz__zz_dequant_fp16_1_4_3;
  wire       [32:0]   _zz__zz_dequant_fp16_1_9;
  wire       [32:0]   _zz__zz_dequant_fp16_1_9_1;
  wire       [10:0]   _zz__zz_dequant_fp16_1_10;
  wire       [10:0]   _zz__zz_dequant_fp16_1_10_1;
  wire       [0:0]    _zz__zz_dequant_fp16_1_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_5_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_5_2;
  wire       [4:0]    _zz__zz_dequant_fp16_1;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l159_6;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l165_14;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l165_14_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l165_14_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l165_15;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l165_15_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l165_15_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l165_16;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l165_16_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l165_16_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l159_8;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l159_8_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l159_8_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l159_8_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l165_17;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l165_17_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l165_17_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l165_17_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_23;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_23_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_23_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_24;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_24_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_24_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_24_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_20;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_20_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_20_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_20_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_20_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_20_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_28;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_28_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_28_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_29;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_29_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_29_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_29_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_25;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_25_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_25_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_25_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_25_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_25_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_8;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_8_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l581_8_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_2_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_2_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_2_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_2_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_2_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_2_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_2_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_2_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_2_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_2_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_2_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_2_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_2_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_2_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_2_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l496_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_2_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_2_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_2_3;
  wire       [4:0]    _zz__zz_dequant_fp16_2_4;
  wire       [5:0]    _zz__zz_dequant_fp16_2_4_1;
  wire       [5:0]    _zz__zz_dequant_fp16_2_4_2;
  wire       [5:0]    _zz__zz_dequant_fp16_2_4_3;
  wire       [32:0]   _zz__zz_dequant_fp16_2_9;
  wire       [32:0]   _zz__zz_dequant_fp16_2_9_1;
  wire       [10:0]   _zz__zz_dequant_fp16_2_10;
  wire       [10:0]   _zz__zz_dequant_fp16_2_10_1;
  wire       [0:0]    _zz__zz_dequant_fp16_2_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_8;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_8_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_8_2;
  wire       [4:0]    _zz__zz_dequant_fp16_2;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l159_9;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l165_20;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l165_20_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l165_20_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l165_21;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l165_21_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l165_21_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l165_22;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l165_22_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l165_22_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l159_11;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l159_11_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l159_11_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l159_11_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l165_23;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l165_23_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l165_23_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l165_23_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_33;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_33_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_33_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_34;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_34_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_34_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_34_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_30;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_30_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_30_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_30_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_30_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_30_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_38;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_38_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_38_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_39;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_39_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_39_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_39_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_35;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_35_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_35_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_35_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_35_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_35_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_11;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_11_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l581_11_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_3_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_3_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_3_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_3_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_3_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_3_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_3_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_3_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_3_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_3_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_3_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_3_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_3_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_3_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_3_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l496_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_3_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_3_2;
  wire       [4:0]    _zz__zz_dequant_fp16_3_4;
  wire       [5:0]    _zz__zz_dequant_fp16_3_4_1;
  wire       [5:0]    _zz__zz_dequant_fp16_3_4_2;
  wire       [5:0]    _zz__zz_dequant_fp16_3_4_3;
  wire       [32:0]   _zz__zz_dequant_fp16_3_9;
  wire       [32:0]   _zz__zz_dequant_fp16_3_9_1;
  wire       [10:0]   _zz__zz_dequant_fp16_3_10;
  wire       [10:0]   _zz__zz_dequant_fp16_3_10_1;
  wire       [0:0]    _zz__zz_dequant_fp16_3_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_11;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_11_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_11_2;
  wire       [4:0]    _zz__zz_dequant_fp16_3;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l159_12;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l165_26;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l165_26_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l165_26_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l165_27;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l165_27_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l165_27_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l165_28;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l165_28_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l165_28_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l159_14;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l159_14_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l159_14_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l159_14_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l165_29;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l165_29_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l165_29_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l165_29_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_43;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_43_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_43_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_44;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_44_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_44_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_44_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_40;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_40_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_40_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_40_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_40_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_40_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_48;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_48_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_48_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_49;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_49_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_49_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_49_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_45;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_45_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_45_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_45_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_45_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_45_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_14;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_14_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l581_14_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_4_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_4_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_4_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_4_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_4_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_4_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_4_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_4_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_4_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_4_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_4_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_4_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_4_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_4_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_4_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l496_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_4_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_4_2;
  wire       [4:0]    _zz__zz_dequant_fp16_4_4;
  wire       [5:0]    _zz__zz_dequant_fp16_4_4_1;
  wire       [5:0]    _zz__zz_dequant_fp16_4_4_2;
  wire       [5:0]    _zz__zz_dequant_fp16_4_4_3;
  wire       [32:0]   _zz__zz_dequant_fp16_4_9;
  wire       [32:0]   _zz__zz_dequant_fp16_4_9_1;
  wire       [10:0]   _zz__zz_dequant_fp16_4_10;
  wire       [10:0]   _zz__zz_dequant_fp16_4_10_1;
  wire       [0:0]    _zz__zz_dequant_fp16_4_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_14;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_14_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_14_2;
  wire       [4:0]    _zz__zz_dequant_fp16_4;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l159_15;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l165_32;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l165_32_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l165_32_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l165_33;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l165_33_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l165_33_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l165_34;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l165_34_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l165_34_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l159_17;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l159_17_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l159_17_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l159_17_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l165_35;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l165_35_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l165_35_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l165_35_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_53;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_53_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_53_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_54;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_54_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_54_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_54_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_50;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_50_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_50_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_50_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_50_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_50_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_58;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_58_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_58_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_59;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_59_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_59_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_59_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_55;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_55_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_55_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_55_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_55_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_55_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_17;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_17_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l581_17_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_5_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_5_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_5_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_5_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_5_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_5_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_5_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_5_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_5_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_5_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_5_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_5_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_5_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_5_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_5_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l496_15;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_5_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_5_2;
  wire       [4:0]    _zz__zz_dequant_fp16_5_4;
  wire       [5:0]    _zz__zz_dequant_fp16_5_4_1;
  wire       [5:0]    _zz__zz_dequant_fp16_5_4_2;
  wire       [5:0]    _zz__zz_dequant_fp16_5_4_3;
  wire       [32:0]   _zz__zz_dequant_fp16_5_9;
  wire       [32:0]   _zz__zz_dequant_fp16_5_9_1;
  wire       [10:0]   _zz__zz_dequant_fp16_5_10;
  wire       [10:0]   _zz__zz_dequant_fp16_5_10_1;
  wire       [0:0]    _zz__zz_dequant_fp16_5_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_17;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_17_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_17_2;
  wire       [4:0]    _zz__zz_dequant_fp16_5;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l159_18;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l165_38;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l165_38_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l165_38_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l165_39;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l165_39_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l165_39_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l165_40;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l165_40_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l165_40_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l159_20;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l159_20_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l159_20_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l159_20_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l165_41;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l165_41_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l165_41_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l165_41_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_63;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_63_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_63_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_64;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_64_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_64_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_64_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_60;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_60_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_60_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_60_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_60_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_60_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_68;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_68_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_68_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_69;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_69_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_69_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_69_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_65;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_65_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_65_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_65_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_65_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_65_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_20;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_20_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l581_20_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_6_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_6_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_6_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_6_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_6_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_6_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_6_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_6_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_6_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_6_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_6_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_6_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_6_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_6_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_6_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l496_18;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_6_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_6_2;
  wire       [4:0]    _zz__zz_dequant_fp16_6_4;
  wire       [5:0]    _zz__zz_dequant_fp16_6_4_1;
  wire       [5:0]    _zz__zz_dequant_fp16_6_4_2;
  wire       [5:0]    _zz__zz_dequant_fp16_6_4_3;
  wire       [32:0]   _zz__zz_dequant_fp16_6_9;
  wire       [32:0]   _zz__zz_dequant_fp16_6_9_1;
  wire       [10:0]   _zz__zz_dequant_fp16_6_10;
  wire       [10:0]   _zz__zz_dequant_fp16_6_10_1;
  wire       [0:0]    _zz__zz_dequant_fp16_6_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_20;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_20_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_20_2;
  wire       [4:0]    _zz__zz_dequant_fp16_6;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l159_21;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l165_44;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l165_44_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l165_44_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l165_45;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l165_45_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l165_45_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l165_46;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l165_46_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l165_46_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l159_23;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l159_23_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l159_23_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l159_23_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l165_47;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l165_47_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l165_47_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l165_47_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_73;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_73_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_73_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_74;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_74_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_74_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_74_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_70;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_70_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_70_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_70_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_70_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_70_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_78;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_78_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_78_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_79;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_79_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_79_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_79_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_75;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_75_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_75_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_75_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_75_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_75_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_23;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_23_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l581_23_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_7_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_7_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_7_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_7_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_7_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_7_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_7_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_7_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_7_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_7_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_7_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_7_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_7_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_7_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_7_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l496_21;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_7_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_7_2;
  wire       [4:0]    _zz__zz_dequant_fp16_7_4;
  wire       [5:0]    _zz__zz_dequant_fp16_7_4_1;
  wire       [5:0]    _zz__zz_dequant_fp16_7_4_2;
  wire       [5:0]    _zz__zz_dequant_fp16_7_4_3;
  wire       [32:0]   _zz__zz_dequant_fp16_7_9;
  wire       [32:0]   _zz__zz_dequant_fp16_7_9_1;
  wire       [10:0]   _zz__zz_dequant_fp16_7_10;
  wire       [10:0]   _zz__zz_dequant_fp16_7_10_1;
  wire       [0:0]    _zz__zz_dequant_fp16_7_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_23;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_23_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_23_2;
  wire       [4:0]    _zz__zz_dequant_fp16_7;
  wire       [3:0]    _zz__zz_pe_weight_int_0_0;
  wire       [3:0]    _zz__zz_pe_weight_int_0_1;
  wire       [3:0]    _zz__zz_pe_weight_int_0_2;
  wire       [3:0]    _zz__zz_pe_weight_int_0_3;
  wire       [3:0]    _zz__zz_pe_weight_int_0_4;
  wire       [3:0]    _zz__zz_pe_weight_int_0_5;
  wire       [3:0]    _zz__zz_pe_weight_int_0_6;
  wire       [3:0]    _zz__zz_pe_weight_int_0_7;
  wire       [3:0]    _zz__zz_pe_weight_int_0_0_1;
  wire       [3:0]    _zz__zz_pe_weight_int_0_1_1;
  wire       [3:0]    _zz__zz_pe_weight_int_0_2_1;
  wire       [3:0]    _zz__zz_pe_weight_int_0_3_1;
  wire       [3:0]    _zz__zz_pe_weight_int_0_4_1;
  wire       [3:0]    _zz__zz_pe_weight_int_0_5_1;
  wire       [3:0]    _zz__zz_pe_weight_int_0_6_1;
  wire       [3:0]    _zz__zz_pe_weight_int_0_7_1;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_40;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_40_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_83;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_83_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_83_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_84;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_84_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_84_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_84_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_80;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_80_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_80_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_80_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_80_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_80_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_88;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_88_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_88_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_89;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_89_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_89_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_89_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_85;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_85_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_85_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_85_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_85_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_85_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_26;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_26_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l581_26_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_8_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_8_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_8_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_8_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_8_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_8_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_8_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_8_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_8_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_8_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_8_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_8_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_8_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_8_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_8_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l496_24;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_8;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_8_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_8_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l499_26;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l499_26_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l499_26_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l499_26_3;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l499_31;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l499_31_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l499_33;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l499_33_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_33_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_35;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_35_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_35_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l230_43;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_3_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_3_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_4_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_4_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_4_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l297_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l297_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_7;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_2_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_2_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_2_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_5_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_5_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_6;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_6_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_6_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_9;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_9_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_9_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_10;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_10_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_10_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_10_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_10_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_10_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_10_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_10_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_10_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l389;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l389_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l389_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l389_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l389_1_1;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l389_1_2;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l389_1_3;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l389_1_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l395_8;
  wire       [7:0]    _zz__zz_accum_fp_0;
  wire       [31:0]   _zz_accum_int_0;
  wire       [63:0]   _zz_accum_int_0_1;
  wire       [31:0]   _zz_accum_int_0_2;
  wire       [7:0]    _zz_accum_int_0_3;
  reg        [7:0]    _zz_accum_int_0_4;
  reg        [7:0]    _zz_accum_int_0_5;
  wire       [31:0]   _zz_accum_int_0_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_47;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_47_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_93;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_93_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_93_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_94;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_94_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_94_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_94_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_90;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_90_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_90_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_90_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_90_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_90_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_98;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_98_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_98_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_99;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_99_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_99_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_99_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_95;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_95_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_95_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_95_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_95_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_95_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_29;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_29_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l581_29_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_9_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_9_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_9_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_9_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_9_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_9_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_9_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_9_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_9_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_9_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_9_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_9_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_9_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_9_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_9_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l496_27;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_9_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_9_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l499_38;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l499_38_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l499_38_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l499_38_3;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l499_43;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l499_43_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l499_45;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l499_45_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_45_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_47;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_47_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_47_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l230_50;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_8;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_8_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_8_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_9;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_9_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_9_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_9_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_5_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_5_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l297_5_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l297_5_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_5_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_5_6;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_5;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_5_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_5_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_5_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_16;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_16_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_16_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_17;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_17_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_17_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_20;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_20_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_20_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_21;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_21_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_21_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_21_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_21_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_21_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_21_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_21_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_21_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l389_2_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l389_2_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l389_2_3;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l389_2_4;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l389_3_1;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l389_3_2;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l389_3_3;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l389_3_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_1_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_1_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_1_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_1_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_1_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_1_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_1_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_1_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l395_1_9;
  wire       [7:0]    _zz__zz_accum_fp_1;
  wire       [31:0]   _zz_accum_int_1;
  wire       [63:0]   _zz_accum_int_1_1;
  wire       [31:0]   _zz_accum_int_1_2;
  wire       [7:0]    _zz_accum_int_1_3;
  reg        [7:0]    _zz_accum_int_1_4;
  reg        [7:0]    _zz_accum_int_1_5;
  wire       [31:0]   _zz_accum_int_1_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_54;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_54_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_103;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_103_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_103_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_104;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_104_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_104_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_104_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_100;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_100_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_100_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_100_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_100_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_100_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_108;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_108_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_108_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_109;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_109_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_109_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_109_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_105;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_105_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_105_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_105_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_105_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_105_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_32;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_32_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l581_32_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_10_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_10_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_10_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_10_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_10_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_10_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_10_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_10_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_10_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_10_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_10_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_10_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_10_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_10_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l496_30;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_10_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_10_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l499_50;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l499_50_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l499_50_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l499_50_3;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l499_55;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l499_55_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l499_57;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l499_57_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_57_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_59;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_59_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_59_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l230_57;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_13;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_13_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_13_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_14;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_14_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_14_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_14_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_10_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l297_10_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l297_10_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_10_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_10_5;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_8;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_8_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_8_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_8_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_27;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_27_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_27_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_28;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_28_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_28_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_31;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_31_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_31_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_32;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_32_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_32_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_32_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_32_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_32_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_32_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_32_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_32_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l389_4;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l389_4_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l389_4_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l389_4_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l389_5;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l389_5_1;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l389_5_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l389_5_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_2_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_2_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_2_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_2_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_2_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_2_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_2_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_2_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l395_2_9;
  wire       [7:0]    _zz__zz_accum_fp_2;
  wire       [31:0]   _zz_accum_int_2;
  wire       [63:0]   _zz_accum_int_2_1;
  wire       [31:0]   _zz_accum_int_2_2;
  wire       [7:0]    _zz_accum_int_2_3;
  reg        [7:0]    _zz_accum_int_2_4;
  reg        [7:0]    _zz_accum_int_2_5;
  wire       [31:0]   _zz_accum_int_2_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_61;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_61_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_113;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_113_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_113_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_114;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_114_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_114_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_114_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_110;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_110_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_110_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_110_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_110_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_110_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_118;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_118_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_118_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_119;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_119_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_119_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_119_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_115;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_115_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_115_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_115_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_115_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_115_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_35;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_35_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l581_35_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_11_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_11_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_11_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_11_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_11_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_11_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_11_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_11_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_11_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_11_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_11_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_11_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_11_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_11_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_11_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l496_33;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_11;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_11_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_11_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l499_62;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l499_62_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l499_62_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l499_62_3;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l499_67;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l499_67_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l499_69;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l499_69_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_69_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_71;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_71_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_71_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l230_64;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_18;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_18_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_18_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_19;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_19_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_19_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_19_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_15_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l297_15_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l297_15_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_15_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_15_5;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_11;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_11_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_11_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_11_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_38;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_38_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_38_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_39;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_39_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_39_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_42;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_42_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_42_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_43;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_43_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_43_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_43_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_43_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_43_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_43_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_43_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_43_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l389_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l389_6_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l389_6_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l389_6_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l389_7;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l389_7_1;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l389_7_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l389_7_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_3_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_3_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_3_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_3_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_3_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_3_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_3_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_3_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l395_3_9;
  wire       [7:0]    _zz__zz_accum_fp_3;
  wire       [31:0]   _zz_accum_int_3;
  wire       [63:0]   _zz_accum_int_3_1;
  wire       [31:0]   _zz_accum_int_3_2;
  wire       [7:0]    _zz_accum_int_3_3;
  reg        [7:0]    _zz_accum_int_3_4;
  reg        [7:0]    _zz_accum_int_3_5;
  wire       [31:0]   _zz_accum_int_3_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_68;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_68_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_123;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_123_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_123_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_124;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_124_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_124_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_124_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_120;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_120_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_120_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_120_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_120_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_120_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_128;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_128_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_128_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_129;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_129_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_129_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_129_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_125;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_125_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_125_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_125_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_125_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_125_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_38;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_38_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l581_38_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_12_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_12_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_12_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_12_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_12_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_12_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_12_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_12_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_12_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_12_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_12_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_12_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_12_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_12_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_12_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l496_36;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_12_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_12_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l499_74;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l499_74_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l499_74_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l499_74_3;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l499_79;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l499_79_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l499_81;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l499_81_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_81_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_83;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_83_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_83_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l230_71;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_23;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_23_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_23_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_24;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_24_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_24_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_24_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_20;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_20_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l297_20_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l297_20_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_20_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_20_5;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_14;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_14_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_14_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_14_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_49;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_49_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_49_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_50;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_50_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_50_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_53;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_53_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_53_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_54;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_54_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_54_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_54_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_54_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_54_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_54_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_54_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_54_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l389_8;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l389_8_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l389_8_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l389_8_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l389_9;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l389_9_1;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l389_9_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l389_9_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_4_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_4_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_4_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_4_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_4_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_4_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_4_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_4_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l395_4_9;
  wire       [7:0]    _zz__zz_accum_fp_4;
  wire       [31:0]   _zz_accum_int_4;
  wire       [63:0]   _zz_accum_int_4_1;
  wire       [31:0]   _zz_accum_int_4_2;
  wire       [7:0]    _zz_accum_int_4_3;
  reg        [7:0]    _zz_accum_int_4_4;
  reg        [7:0]    _zz_accum_int_4_5;
  wire       [31:0]   _zz_accum_int_4_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_75;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_75_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_133;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_133_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_133_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_134;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_134_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_134_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_134_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_130;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_130_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_130_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_130_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_130_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_130_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_138;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_138_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_138_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_139;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_139_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_139_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_139_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_135;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_135_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_135_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_135_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_135_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_135_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_41;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_41_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l581_41_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_13_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_13_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_13_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_13_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_13_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_13_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_13_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_13_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_13_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_13_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_13_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_13_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_13_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_13_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_13_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l496_39;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_13_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_13_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l499_86;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l499_86_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l499_86_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l499_86_3;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l499_91;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l499_91_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l499_93;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l499_93_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_93_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_95;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_95_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_95_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l230_78;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_28;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_28_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_28_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_29;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_29_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_29_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_29_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_25;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_25_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l297_25_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l297_25_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_25_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_25_5;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_17;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_17_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_17_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_17_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_60;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_60_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_60_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_61;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_61_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_61_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_64;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_64_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_64_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_65;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_65_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_65_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_65_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_65_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_65_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_65_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_65_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_65_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l389_10;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l389_10_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l389_10_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l389_10_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l389_11;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l389_11_1;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l389_11_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l389_11_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_5_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_5_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_5_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_5_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_5_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_5_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_5_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_5_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l395_5_9;
  wire       [7:0]    _zz__zz_accum_fp_5;
  wire       [31:0]   _zz_accum_int_5;
  wire       [63:0]   _zz_accum_int_5_1;
  wire       [31:0]   _zz_accum_int_5_2;
  wire       [7:0]    _zz_accum_int_5_3;
  reg        [7:0]    _zz_accum_int_5_4;
  reg        [7:0]    _zz_accum_int_5_5;
  wire       [31:0]   _zz_accum_int_5_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_82;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_82_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_143;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_143_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_143_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_144;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_144_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_144_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_144_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_140;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_140_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_140_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_140_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_140_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_140_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_148;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_148_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_148_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_149;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_149_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_149_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_149_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_145;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_145_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_145_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_145_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_145_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_145_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_44;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_44_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l581_44_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_14_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_14_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_14_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_14_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_14_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_14_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_14_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_14_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_14_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_14_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_14_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_14_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_14_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_14_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_14_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l496_42;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_14;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_14_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_14_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l499_98;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l499_98_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l499_98_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l499_98_3;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l499_103;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l499_103_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l499_105;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l499_105_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_105_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_107;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_107_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_107_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l230_85;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_33;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_33_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_33_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_34;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_34_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_34_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_34_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_30;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_30_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l297_30_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l297_30_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_30_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_30_5;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_20;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_20_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_20_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_20_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_71;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_71_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_71_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_72;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_72_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_72_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_75;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_75_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_75_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_76;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_76_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_76_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_76_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_76_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_76_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_76_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_76_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_76_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l389_12;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l389_12_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l389_12_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l389_12_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l389_13;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l389_13_1;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l389_13_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l389_13_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_6_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_6_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_6_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_6_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_6_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_6_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_6_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_6_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l395_6_9;
  wire       [7:0]    _zz__zz_accum_fp_6;
  wire       [31:0]   _zz_accum_int_6;
  wire       [63:0]   _zz_accum_int_6_1;
  wire       [31:0]   _zz_accum_int_6_2;
  wire       [7:0]    _zz_accum_int_6_3;
  reg        [7:0]    _zz_accum_int_6_4;
  reg        [7:0]    _zz_accum_int_6_5;
  wire       [31:0]   _zz_accum_int_6_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_89;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_89_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_153;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_153_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_153_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_154;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_154_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_154_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_154_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_150;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_150_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_150_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_150_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_150_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_150_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_158;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_158_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l546_158_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_159;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_159_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_159_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l546_159_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_155;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_155_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_155_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l546_155_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_155_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l546_155_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_47;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_47_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l581_47_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_15;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_15_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_15_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_15_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_15_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_15_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_15_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_15_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l584_15_8;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_15_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_15_10;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_15_11;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_15_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l584_15_13;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l584_15_14;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l496_45;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_15;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_15_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_15_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l499_110;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l499_110_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l499_110_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l499_110_3;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l499_115;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l499_115_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l499_117;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l499_117_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_117_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_119;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_119_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_119_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l230_92;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_38;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_38_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_38_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_39;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_39_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_39_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_39_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_35;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_35_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l297_35_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l297_35_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_35_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_35_5;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_23;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_23_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_23_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_23_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_82;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_82_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_82_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_83;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_83_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_83_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_86;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_86_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_86_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_87;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_87_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_87_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_87_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_87_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_87_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_87_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_87_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_87_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l389_14;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l389_14_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l389_14_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l389_14_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l389_15;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l389_15_1;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l389_15_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l389_15_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_7_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_7_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_7_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_7_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_7_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_7_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_7_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l395_7_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l395_7_9;
  wire       [7:0]    _zz__zz_accum_fp_7;
  wire       [31:0]   _zz_accum_int_7;
  wire       [63:0]   _zz_accum_int_7_1;
  wire       [31:0]   _zz_accum_int_7_2;
  wire       [7:0]    _zz_accum_int_7_3;
  reg        [7:0]    _zz_accum_int_7_4;
  reg        [7:0]    _zz_accum_int_7_5;
  wire       [31:0]   _zz_accum_int_7_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_16;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_16_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_16_2;
  wire       [4:0]    _zz__zz_result_raw_reg_0_4;
  wire       [5:0]    _zz__zz_result_raw_reg_0_4_1;
  wire       [5:0]    _zz__zz_result_raw_reg_0_4_2;
  wire       [5:0]    _zz__zz_result_raw_reg_0_4_3;
  wire       [32:0]   _zz__zz_result_raw_reg_0_9;
  wire       [32:0]   _zz__zz_result_raw_reg_0_9_1;
  wire       [10:0]   _zz__zz_result_raw_reg_0_10;
  wire       [10:0]   _zz__zz_result_raw_reg_0_10_1;
  wire       [0:0]    _zz__zz_result_raw_reg_0_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_122;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_122_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_122_2;
  wire       [4:0]    _zz__zz_result_raw_reg_0;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_17;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_17_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_17_2;
  wire       [4:0]    _zz__zz_result_raw_reg_1_4;
  wire       [5:0]    _zz__zz_result_raw_reg_1_4_1;
  wire       [5:0]    _zz__zz_result_raw_reg_1_4_2;
  wire       [5:0]    _zz__zz_result_raw_reg_1_4_3;
  wire       [32:0]   _zz__zz_result_raw_reg_1_9;
  wire       [32:0]   _zz__zz_result_raw_reg_1_9_1;
  wire       [10:0]   _zz__zz_result_raw_reg_1_10;
  wire       [10:0]   _zz__zz_result_raw_reg_1_10_1;
  wire       [0:0]    _zz__zz_result_raw_reg_1_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_125;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_125_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_125_2;
  wire       [4:0]    _zz__zz_result_raw_reg_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_18;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_18_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_18_2;
  wire       [4:0]    _zz__zz_result_raw_reg_2_4;
  wire       [5:0]    _zz__zz_result_raw_reg_2_4_1;
  wire       [5:0]    _zz__zz_result_raw_reg_2_4_2;
  wire       [5:0]    _zz__zz_result_raw_reg_2_4_3;
  wire       [32:0]   _zz__zz_result_raw_reg_2_9;
  wire       [32:0]   _zz__zz_result_raw_reg_2_9_1;
  wire       [10:0]   _zz__zz_result_raw_reg_2_10;
  wire       [10:0]   _zz__zz_result_raw_reg_2_10_1;
  wire       [0:0]    _zz__zz_result_raw_reg_2_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_128;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_128_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_128_2;
  wire       [4:0]    _zz__zz_result_raw_reg_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_19;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_19_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_19_2;
  wire       [4:0]    _zz__zz_result_raw_reg_3_4;
  wire       [5:0]    _zz__zz_result_raw_reg_3_4_1;
  wire       [5:0]    _zz__zz_result_raw_reg_3_4_2;
  wire       [5:0]    _zz__zz_result_raw_reg_3_4_3;
  wire       [32:0]   _zz__zz_result_raw_reg_3_9;
  wire       [32:0]   _zz__zz_result_raw_reg_3_9_1;
  wire       [10:0]   _zz__zz_result_raw_reg_3_10;
  wire       [10:0]   _zz__zz_result_raw_reg_3_10_1;
  wire       [0:0]    _zz__zz_result_raw_reg_3_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_131;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_131_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_131_2;
  wire       [4:0]    _zz__zz_result_raw_reg_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_20;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_20_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_20_2;
  wire       [4:0]    _zz__zz_result_raw_reg_4_4;
  wire       [5:0]    _zz__zz_result_raw_reg_4_4_1;
  wire       [5:0]    _zz__zz_result_raw_reg_4_4_2;
  wire       [5:0]    _zz__zz_result_raw_reg_4_4_3;
  wire       [32:0]   _zz__zz_result_raw_reg_4_9;
  wire       [32:0]   _zz__zz_result_raw_reg_4_9_1;
  wire       [10:0]   _zz__zz_result_raw_reg_4_10;
  wire       [10:0]   _zz__zz_result_raw_reg_4_10_1;
  wire       [0:0]    _zz__zz_result_raw_reg_4_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_134;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_134_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_134_2;
  wire       [4:0]    _zz__zz_result_raw_reg_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_21;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_21_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_21_2;
  wire       [4:0]    _zz__zz_result_raw_reg_5_4;
  wire       [5:0]    _zz__zz_result_raw_reg_5_4_1;
  wire       [5:0]    _zz__zz_result_raw_reg_5_4_2;
  wire       [5:0]    _zz__zz_result_raw_reg_5_4_3;
  wire       [32:0]   _zz__zz_result_raw_reg_5_9;
  wire       [32:0]   _zz__zz_result_raw_reg_5_9_1;
  wire       [10:0]   _zz__zz_result_raw_reg_5_10;
  wire       [10:0]   _zz__zz_result_raw_reg_5_10_1;
  wire       [0:0]    _zz__zz_result_raw_reg_5_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_137;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_137_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_137_2;
  wire       [4:0]    _zz__zz_result_raw_reg_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_22;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_22_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_22_2;
  wire       [4:0]    _zz__zz_result_raw_reg_6_4;
  wire       [5:0]    _zz__zz_result_raw_reg_6_4_1;
  wire       [5:0]    _zz__zz_result_raw_reg_6_4_2;
  wire       [5:0]    _zz__zz_result_raw_reg_6_4_3;
  wire       [32:0]   _zz__zz_result_raw_reg_6_9;
  wire       [32:0]   _zz__zz_result_raw_reg_6_9_1;
  wire       [10:0]   _zz__zz_result_raw_reg_6_10;
  wire       [10:0]   _zz__zz_result_raw_reg_6_10_1;
  wire       [0:0]    _zz__zz_result_raw_reg_6_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_140;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_140_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_140_2;
  wire       [4:0]    _zz__zz_result_raw_reg_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_23;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_23_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_23_2;
  wire       [4:0]    _zz__zz_result_raw_reg_7_4;
  wire       [5:0]    _zz__zz_result_raw_reg_7_4_1;
  wire       [5:0]    _zz__zz_result_raw_reg_7_4_2;
  wire       [5:0]    _zz__zz_result_raw_reg_7_4_3;
  wire       [32:0]   _zz__zz_result_raw_reg_7_9;
  wire       [32:0]   _zz__zz_result_raw_reg_7_9_1;
  wire       [10:0]   _zz__zz_result_raw_reg_7_10;
  wire       [10:0]   _zz__zz_result_raw_reg_7_10_1;
  wire       [0:0]    _zz__zz_result_raw_reg_7_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_143;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_143_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_143_2;
  wire       [4:0]    _zz__zz_result_raw_reg_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_24;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_24_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_24_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_0_4;
  wire       [5:0]    _zz__zz_result_fp16_reg_0_4_1;
  wire       [5:0]    _zz__zz_result_fp16_reg_0_4_2;
  wire       [5:0]    _zz__zz_result_fp16_reg_0_4_3;
  wire       [32:0]   _zz__zz_result_fp16_reg_0_9;
  wire       [32:0]   _zz__zz_result_fp16_reg_0_9_1;
  wire       [10:0]   _zz__zz_result_fp16_reg_0_10;
  wire       [10:0]   _zz__zz_result_fp16_reg_0_10_1;
  wire       [0:0]    _zz__zz_result_fp16_reg_0_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_146;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_146_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_146_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_0;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_25;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_25_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_25_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_1_4;
  wire       [5:0]    _zz__zz_result_fp16_reg_1_4_1;
  wire       [5:0]    _zz__zz_result_fp16_reg_1_4_2;
  wire       [5:0]    _zz__zz_result_fp16_reg_1_4_3;
  wire       [32:0]   _zz__zz_result_fp16_reg_1_9;
  wire       [32:0]   _zz__zz_result_fp16_reg_1_9_1;
  wire       [10:0]   _zz__zz_result_fp16_reg_1_10;
  wire       [10:0]   _zz__zz_result_fp16_reg_1_10_1;
  wire       [0:0]    _zz__zz_result_fp16_reg_1_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_149;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_149_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_149_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_26;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_26_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_26_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_2_4;
  wire       [5:0]    _zz__zz_result_fp16_reg_2_4_1;
  wire       [5:0]    _zz__zz_result_fp16_reg_2_4_2;
  wire       [5:0]    _zz__zz_result_fp16_reg_2_4_3;
  wire       [32:0]   _zz__zz_result_fp16_reg_2_9;
  wire       [32:0]   _zz__zz_result_fp16_reg_2_9_1;
  wire       [10:0]   _zz__zz_result_fp16_reg_2_10;
  wire       [10:0]   _zz__zz_result_fp16_reg_2_10_1;
  wire       [0:0]    _zz__zz_result_fp16_reg_2_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_152;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_152_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_152_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_27;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_27_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_27_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_3_4;
  wire       [5:0]    _zz__zz_result_fp16_reg_3_4_1;
  wire       [5:0]    _zz__zz_result_fp16_reg_3_4_2;
  wire       [5:0]    _zz__zz_result_fp16_reg_3_4_3;
  wire       [32:0]   _zz__zz_result_fp16_reg_3_9;
  wire       [32:0]   _zz__zz_result_fp16_reg_3_9_1;
  wire       [10:0]   _zz__zz_result_fp16_reg_3_10;
  wire       [10:0]   _zz__zz_result_fp16_reg_3_10_1;
  wire       [0:0]    _zz__zz_result_fp16_reg_3_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_155;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_155_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_155_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_28;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_28_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_28_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_4_4;
  wire       [5:0]    _zz__zz_result_fp16_reg_4_4_1;
  wire       [5:0]    _zz__zz_result_fp16_reg_4_4_2;
  wire       [5:0]    _zz__zz_result_fp16_reg_4_4_3;
  wire       [32:0]   _zz__zz_result_fp16_reg_4_9;
  wire       [32:0]   _zz__zz_result_fp16_reg_4_9_1;
  wire       [10:0]   _zz__zz_result_fp16_reg_4_10;
  wire       [10:0]   _zz__zz_result_fp16_reg_4_10_1;
  wire       [0:0]    _zz__zz_result_fp16_reg_4_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_158;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_158_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_158_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_29;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_29_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_29_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_5_4;
  wire       [5:0]    _zz__zz_result_fp16_reg_5_4_1;
  wire       [5:0]    _zz__zz_result_fp16_reg_5_4_2;
  wire       [5:0]    _zz__zz_result_fp16_reg_5_4_3;
  wire       [32:0]   _zz__zz_result_fp16_reg_5_9;
  wire       [32:0]   _zz__zz_result_fp16_reg_5_9_1;
  wire       [10:0]   _zz__zz_result_fp16_reg_5_10;
  wire       [10:0]   _zz__zz_result_fp16_reg_5_10_1;
  wire       [0:0]    _zz__zz_result_fp16_reg_5_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_161;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_161_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_161_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_30;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_30_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_30_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_6_4;
  wire       [5:0]    _zz__zz_result_fp16_reg_6_4_1;
  wire       [5:0]    _zz__zz_result_fp16_reg_6_4_2;
  wire       [5:0]    _zz__zz_result_fp16_reg_6_4_3;
  wire       [32:0]   _zz__zz_result_fp16_reg_6_9;
  wire       [32:0]   _zz__zz_result_fp16_reg_6_9_1;
  wire       [10:0]   _zz__zz_result_fp16_reg_6_10;
  wire       [10:0]   _zz__zz_result_fp16_reg_6_10_1;
  wire       [0:0]    _zz__zz_result_fp16_reg_6_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_164;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_164_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_164_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_31;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_31_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_31_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_7_4;
  wire       [5:0]    _zz__zz_result_fp16_reg_7_4_1;
  wire       [5:0]    _zz__zz_result_fp16_reg_7_4_2;
  wire       [5:0]    _zz__zz_result_fp16_reg_7_4_3;
  wire       [32:0]   _zz__zz_result_fp16_reg_7_9;
  wire       [32:0]   _zz__zz_result_fp16_reg_7_9_1;
  wire       [10:0]   _zz__zz_result_fp16_reg_7_10;
  wire       [10:0]   _zz__zz_result_fp16_reg_7_10_1;
  wire       [0:0]    _zz__zz_result_fp16_reg_7_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_167;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_167_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_167_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_7;
  wire       [1:0]    MODE_W4A4;
  wire       [1:0]    MODE_W4A8;
  wire       [1:0]    MODE_FP16;
  reg        [2:0]    state_1;
  reg        [1:0]    lat_mode;
  reg                 lat_accum;
  reg                 lat_outmode;
  reg        [2:0]    rowCnt;
  reg        [2:0]    colCnt;
  reg        [13:0]   kRemain;
  reg        [7:0]    pe_weight_int_0_0;
  reg        [7:0]    pe_weight_int_0_1;
  reg        [7:0]    pe_weight_int_0_2;
  reg        [7:0]    pe_weight_int_0_3;
  reg        [7:0]    pe_weight_int_0_4;
  reg        [7:0]    pe_weight_int_0_5;
  reg        [7:0]    pe_weight_int_0_6;
  reg        [7:0]    pe_weight_int_0_7;
  reg        [7:0]    pe_weight_int_1_0;
  reg        [7:0]    pe_weight_int_1_1;
  reg        [7:0]    pe_weight_int_1_2;
  reg        [7:0]    pe_weight_int_1_3;
  reg        [7:0]    pe_weight_int_1_4;
  reg        [7:0]    pe_weight_int_1_5;
  reg        [7:0]    pe_weight_int_1_6;
  reg        [7:0]    pe_weight_int_1_7;
  reg        [7:0]    pe_weight_int_2_0;
  reg        [7:0]    pe_weight_int_2_1;
  reg        [7:0]    pe_weight_int_2_2;
  reg        [7:0]    pe_weight_int_2_3;
  reg        [7:0]    pe_weight_int_2_4;
  reg        [7:0]    pe_weight_int_2_5;
  reg        [7:0]    pe_weight_int_2_6;
  reg        [7:0]    pe_weight_int_2_7;
  reg        [7:0]    pe_weight_int_3_0;
  reg        [7:0]    pe_weight_int_3_1;
  reg        [7:0]    pe_weight_int_3_2;
  reg        [7:0]    pe_weight_int_3_3;
  reg        [7:0]    pe_weight_int_3_4;
  reg        [7:0]    pe_weight_int_3_5;
  reg        [7:0]    pe_weight_int_3_6;
  reg        [7:0]    pe_weight_int_3_7;
  reg        [7:0]    pe_weight_int_4_0;
  reg        [7:0]    pe_weight_int_4_1;
  reg        [7:0]    pe_weight_int_4_2;
  reg        [7:0]    pe_weight_int_4_3;
  reg        [7:0]    pe_weight_int_4_4;
  reg        [7:0]    pe_weight_int_4_5;
  reg        [7:0]    pe_weight_int_4_6;
  reg        [7:0]    pe_weight_int_4_7;
  reg        [7:0]    pe_weight_int_5_0;
  reg        [7:0]    pe_weight_int_5_1;
  reg        [7:0]    pe_weight_int_5_2;
  reg        [7:0]    pe_weight_int_5_3;
  reg        [7:0]    pe_weight_int_5_4;
  reg        [7:0]    pe_weight_int_5_5;
  reg        [7:0]    pe_weight_int_5_6;
  reg        [7:0]    pe_weight_int_5_7;
  reg        [7:0]    pe_weight_int_6_0;
  reg        [7:0]    pe_weight_int_6_1;
  reg        [7:0]    pe_weight_int_6_2;
  reg        [7:0]    pe_weight_int_6_3;
  reg        [7:0]    pe_weight_int_6_4;
  reg        [7:0]    pe_weight_int_6_5;
  reg        [7:0]    pe_weight_int_6_6;
  reg        [7:0]    pe_weight_int_6_7;
  reg        [7:0]    pe_weight_int_7_0;
  reg        [7:0]    pe_weight_int_7_1;
  reg        [7:0]    pe_weight_int_7_2;
  reg        [7:0]    pe_weight_int_7_3;
  reg        [7:0]    pe_weight_int_7_4;
  reg        [7:0]    pe_weight_int_7_5;
  reg        [7:0]    pe_weight_int_7_6;
  reg        [7:0]    pe_weight_int_7_7;
  reg        [15:0]   pe_weight_fp_0_0;
  reg        [15:0]   pe_weight_fp_0_1;
  reg        [15:0]   pe_weight_fp_0_2;
  reg        [15:0]   pe_weight_fp_0_3;
  reg        [15:0]   pe_weight_fp_0_4;
  reg        [15:0]   pe_weight_fp_0_5;
  reg        [15:0]   pe_weight_fp_0_6;
  reg        [15:0]   pe_weight_fp_0_7;
  reg        [15:0]   pe_weight_fp_1_0;
  reg        [15:0]   pe_weight_fp_1_1;
  reg        [15:0]   pe_weight_fp_1_2;
  reg        [15:0]   pe_weight_fp_1_3;
  reg        [15:0]   pe_weight_fp_1_4;
  reg        [15:0]   pe_weight_fp_1_5;
  reg        [15:0]   pe_weight_fp_1_6;
  reg        [15:0]   pe_weight_fp_1_7;
  reg        [15:0]   pe_weight_fp_2_0;
  reg        [15:0]   pe_weight_fp_2_1;
  reg        [15:0]   pe_weight_fp_2_2;
  reg        [15:0]   pe_weight_fp_2_3;
  reg        [15:0]   pe_weight_fp_2_4;
  reg        [15:0]   pe_weight_fp_2_5;
  reg        [15:0]   pe_weight_fp_2_6;
  reg        [15:0]   pe_weight_fp_2_7;
  reg        [15:0]   pe_weight_fp_3_0;
  reg        [15:0]   pe_weight_fp_3_1;
  reg        [15:0]   pe_weight_fp_3_2;
  reg        [15:0]   pe_weight_fp_3_3;
  reg        [15:0]   pe_weight_fp_3_4;
  reg        [15:0]   pe_weight_fp_3_5;
  reg        [15:0]   pe_weight_fp_3_6;
  reg        [15:0]   pe_weight_fp_3_7;
  reg        [15:0]   pe_weight_fp_4_0;
  reg        [15:0]   pe_weight_fp_4_1;
  reg        [15:0]   pe_weight_fp_4_2;
  reg        [15:0]   pe_weight_fp_4_3;
  reg        [15:0]   pe_weight_fp_4_4;
  reg        [15:0]   pe_weight_fp_4_5;
  reg        [15:0]   pe_weight_fp_4_6;
  reg        [15:0]   pe_weight_fp_4_7;
  reg        [15:0]   pe_weight_fp_5_0;
  reg        [15:0]   pe_weight_fp_5_1;
  reg        [15:0]   pe_weight_fp_5_2;
  reg        [15:0]   pe_weight_fp_5_3;
  reg        [15:0]   pe_weight_fp_5_4;
  reg        [15:0]   pe_weight_fp_5_5;
  reg        [15:0]   pe_weight_fp_5_6;
  reg        [15:0]   pe_weight_fp_5_7;
  reg        [15:0]   pe_weight_fp_6_0;
  reg        [15:0]   pe_weight_fp_6_1;
  reg        [15:0]   pe_weight_fp_6_2;
  reg        [15:0]   pe_weight_fp_6_3;
  reg        [15:0]   pe_weight_fp_6_4;
  reg        [15:0]   pe_weight_fp_6_5;
  reg        [15:0]   pe_weight_fp_6_6;
  reg        [15:0]   pe_weight_fp_6_7;
  reg        [15:0]   pe_weight_fp_7_0;
  reg        [15:0]   pe_weight_fp_7_1;
  reg        [15:0]   pe_weight_fp_7_2;
  reg        [15:0]   pe_weight_fp_7_3;
  reg        [15:0]   pe_weight_fp_7_4;
  reg        [15:0]   pe_weight_fp_7_5;
  reg        [15:0]   pe_weight_fp_7_6;
  reg        [15:0]   pe_weight_fp_7_7;
  reg        [7:0]    shadow_weight_int_0_0;
  reg        [7:0]    shadow_weight_int_0_1;
  reg        [7:0]    shadow_weight_int_0_2;
  reg        [7:0]    shadow_weight_int_0_3;
  reg        [7:0]    shadow_weight_int_0_4;
  reg        [7:0]    shadow_weight_int_0_5;
  reg        [7:0]    shadow_weight_int_0_6;
  reg        [7:0]    shadow_weight_int_0_7;
  reg        [7:0]    shadow_weight_int_1_0;
  reg        [7:0]    shadow_weight_int_1_1;
  reg        [7:0]    shadow_weight_int_1_2;
  reg        [7:0]    shadow_weight_int_1_3;
  reg        [7:0]    shadow_weight_int_1_4;
  reg        [7:0]    shadow_weight_int_1_5;
  reg        [7:0]    shadow_weight_int_1_6;
  reg        [7:0]    shadow_weight_int_1_7;
  reg        [7:0]    shadow_weight_int_2_0;
  reg        [7:0]    shadow_weight_int_2_1;
  reg        [7:0]    shadow_weight_int_2_2;
  reg        [7:0]    shadow_weight_int_2_3;
  reg        [7:0]    shadow_weight_int_2_4;
  reg        [7:0]    shadow_weight_int_2_5;
  reg        [7:0]    shadow_weight_int_2_6;
  reg        [7:0]    shadow_weight_int_2_7;
  reg        [7:0]    shadow_weight_int_3_0;
  reg        [7:0]    shadow_weight_int_3_1;
  reg        [7:0]    shadow_weight_int_3_2;
  reg        [7:0]    shadow_weight_int_3_3;
  reg        [7:0]    shadow_weight_int_3_4;
  reg        [7:0]    shadow_weight_int_3_5;
  reg        [7:0]    shadow_weight_int_3_6;
  reg        [7:0]    shadow_weight_int_3_7;
  reg        [7:0]    shadow_weight_int_4_0;
  reg        [7:0]    shadow_weight_int_4_1;
  reg        [7:0]    shadow_weight_int_4_2;
  reg        [7:0]    shadow_weight_int_4_3;
  reg        [7:0]    shadow_weight_int_4_4;
  reg        [7:0]    shadow_weight_int_4_5;
  reg        [7:0]    shadow_weight_int_4_6;
  reg        [7:0]    shadow_weight_int_4_7;
  reg        [7:0]    shadow_weight_int_5_0;
  reg        [7:0]    shadow_weight_int_5_1;
  reg        [7:0]    shadow_weight_int_5_2;
  reg        [7:0]    shadow_weight_int_5_3;
  reg        [7:0]    shadow_weight_int_5_4;
  reg        [7:0]    shadow_weight_int_5_5;
  reg        [7:0]    shadow_weight_int_5_6;
  reg        [7:0]    shadow_weight_int_5_7;
  reg        [7:0]    shadow_weight_int_6_0;
  reg        [7:0]    shadow_weight_int_6_1;
  reg        [7:0]    shadow_weight_int_6_2;
  reg        [7:0]    shadow_weight_int_6_3;
  reg        [7:0]    shadow_weight_int_6_4;
  reg        [7:0]    shadow_weight_int_6_5;
  reg        [7:0]    shadow_weight_int_6_6;
  reg        [7:0]    shadow_weight_int_6_7;
  reg        [7:0]    shadow_weight_int_7_0;
  reg        [7:0]    shadow_weight_int_7_1;
  reg        [7:0]    shadow_weight_int_7_2;
  reg        [7:0]    shadow_weight_int_7_3;
  reg        [7:0]    shadow_weight_int_7_4;
  reg        [7:0]    shadow_weight_int_7_5;
  reg        [7:0]    shadow_weight_int_7_6;
  reg        [7:0]    shadow_weight_int_7_7;
  reg        [15:0]   shadow_weight_fp_0_0;
  reg        [15:0]   shadow_weight_fp_0_1;
  reg        [15:0]   shadow_weight_fp_0_2;
  reg        [15:0]   shadow_weight_fp_0_3;
  reg        [15:0]   shadow_weight_fp_0_4;
  reg        [15:0]   shadow_weight_fp_0_5;
  reg        [15:0]   shadow_weight_fp_0_6;
  reg        [15:0]   shadow_weight_fp_0_7;
  reg        [15:0]   shadow_weight_fp_1_0;
  reg        [15:0]   shadow_weight_fp_1_1;
  reg        [15:0]   shadow_weight_fp_1_2;
  reg        [15:0]   shadow_weight_fp_1_3;
  reg        [15:0]   shadow_weight_fp_1_4;
  reg        [15:0]   shadow_weight_fp_1_5;
  reg        [15:0]   shadow_weight_fp_1_6;
  reg        [15:0]   shadow_weight_fp_1_7;
  reg        [15:0]   shadow_weight_fp_2_0;
  reg        [15:0]   shadow_weight_fp_2_1;
  reg        [15:0]   shadow_weight_fp_2_2;
  reg        [15:0]   shadow_weight_fp_2_3;
  reg        [15:0]   shadow_weight_fp_2_4;
  reg        [15:0]   shadow_weight_fp_2_5;
  reg        [15:0]   shadow_weight_fp_2_6;
  reg        [15:0]   shadow_weight_fp_2_7;
  reg        [15:0]   shadow_weight_fp_3_0;
  reg        [15:0]   shadow_weight_fp_3_1;
  reg        [15:0]   shadow_weight_fp_3_2;
  reg        [15:0]   shadow_weight_fp_3_3;
  reg        [15:0]   shadow_weight_fp_3_4;
  reg        [15:0]   shadow_weight_fp_3_5;
  reg        [15:0]   shadow_weight_fp_3_6;
  reg        [15:0]   shadow_weight_fp_3_7;
  reg        [15:0]   shadow_weight_fp_4_0;
  reg        [15:0]   shadow_weight_fp_4_1;
  reg        [15:0]   shadow_weight_fp_4_2;
  reg        [15:0]   shadow_weight_fp_4_3;
  reg        [15:0]   shadow_weight_fp_4_4;
  reg        [15:0]   shadow_weight_fp_4_5;
  reg        [15:0]   shadow_weight_fp_4_6;
  reg        [15:0]   shadow_weight_fp_4_7;
  reg        [15:0]   shadow_weight_fp_5_0;
  reg        [15:0]   shadow_weight_fp_5_1;
  reg        [15:0]   shadow_weight_fp_5_2;
  reg        [15:0]   shadow_weight_fp_5_3;
  reg        [15:0]   shadow_weight_fp_5_4;
  reg        [15:0]   shadow_weight_fp_5_5;
  reg        [15:0]   shadow_weight_fp_5_6;
  reg        [15:0]   shadow_weight_fp_5_7;
  reg        [15:0]   shadow_weight_fp_6_0;
  reg        [15:0]   shadow_weight_fp_6_1;
  reg        [15:0]   shadow_weight_fp_6_2;
  reg        [15:0]   shadow_weight_fp_6_3;
  reg        [15:0]   shadow_weight_fp_6_4;
  reg        [15:0]   shadow_weight_fp_6_5;
  reg        [15:0]   shadow_weight_fp_6_6;
  reg        [15:0]   shadow_weight_fp_6_7;
  reg        [15:0]   shadow_weight_fp_7_0;
  reg        [15:0]   shadow_weight_fp_7_1;
  reg        [15:0]   shadow_weight_fp_7_2;
  reg        [15:0]   shadow_weight_fp_7_3;
  reg        [15:0]   shadow_weight_fp_7_4;
  reg        [15:0]   shadow_weight_fp_7_5;
  reg        [15:0]   shadow_weight_fp_7_6;
  reg        [15:0]   shadow_weight_fp_7_7;
  reg                 activeBuf;
  reg        [31:0]   accum_int_0;
  reg        [31:0]   accum_int_1;
  reg        [31:0]   accum_int_2;
  reg        [31:0]   accum_int_3;
  reg        [31:0]   accum_int_4;
  reg        [31:0]   accum_int_5;
  reg        [31:0]   accum_int_6;
  reg        [31:0]   accum_int_7;
  reg        [31:0]   accum_fp_0;
  reg        [31:0]   accum_fp_1;
  reg        [31:0]   accum_fp_2;
  reg        [31:0]   accum_fp_3;
  reg        [31:0]   accum_fp_4;
  reg        [31:0]   accum_fp_5;
  reg        [31:0]   accum_fp_6;
  reg        [31:0]   accum_fp_7;
  reg        [15:0]   scale_regs_0;
  reg        [15:0]   scale_regs_1;
  reg        [15:0]   scale_regs_2;
  reg        [15:0]   scale_regs_3;
  reg        [15:0]   scale_regs_4;
  reg        [15:0]   scale_regs_5;
  reg        [15:0]   scale_regs_6;
  reg        [15:0]   scale_regs_7;
  reg        [7:0]    act_int4;
  wire                when_MacArrayV2_l123;
  wire                when_MacArrayV2_l123_1;
  wire                when_MacArrayV2_l123_2;
  wire                when_MacArrayV2_l123_3;
  wire                when_MacArrayV2_l123_4;
  wire                when_MacArrayV2_l123_5;
  wire                when_MacArrayV2_l123_6;
  wire                when_MacArrayV2_l123_7;
  reg        [7:0]    act_int8;
  wire                when_MacArrayV2_l139;
  wire                when_MacArrayV2_l139_1;
  wire                when_MacArrayV2_l139_2;
  wire                when_MacArrayV2_l139_3;
  wire                when_MacArrayV2_l139_4;
  wire                when_MacArrayV2_l139_5;
  wire                when_MacArrayV2_l139_6;
  wire                when_MacArrayV2_l139_7;
  reg        [15:0]   act_fp16;
  wire                when_MacArrayV2_l148;
  wire                when_MacArrayV2_l148_1;
  wire                when_MacArrayV2_l148_2;
  wire                when_MacArrayV2_l148_3;
  wire                when_MacArrayV2_l148_4;
  wire                when_MacArrayV2_l148_5;
  wire                when_MacArrayV2_l148_6;
  wire                when_MacArrayV2_l148_7;
  wire       [7:0]    act_int;
  wire       [15:0]   dequant_fp16_0;
  wire       [15:0]   dequant_fp16_1;
  wire       [15:0]   dequant_fp16_2;
  wire       [15:0]   dequant_fp16_3;
  wire       [15:0]   dequant_fp16_4;
  wire       [15:0]   dequant_fp16_5;
  wire       [15:0]   dequant_fp16_6;
  wire       [15:0]   dequant_fp16_7;
  reg        [15:0]   _zz_when_Fp16Ops_l230;
  wire                _zz_when_Fp16Ops_l230_1;
  wire       [31:0]   _zz_when_Fp16Ops_l159;
  wire                when_Fp16Ops_l139;
  wire       [15:0]   _zz_when_Fp16Ops_l90;
  wire                _zz_when_Fp16Ops_l165;
  wire       [15:0]   _zz_when_Fp16Ops_l90_1;
  wire       [7:0]    _zz_when_Fp16Ops_l90_2;
  wire                _zz_when_Fp16Ops_l90_3;
  wire       [7:0]    _zz_when_Fp16Ops_l90_4;
  wire       [3:0]    _zz_when_Fp16Ops_l90_5;
  wire                _zz_when_Fp16Ops_l90_6;
  wire       [3:0]    _zz_when_Fp16Ops_l90_7;
  reg        [2:0]    _zz_when_Fp16Ops_l165_1;
  wire                when_Fp16Ops_l90;
  wire                when_Fp16Ops_l92;
  wire                when_Fp16Ops_l94;
  wire                when_Fp16Ops_l96;
  wire       [3:0]    _zz_when_Fp16Ops_l165_2;
  wire       [4:0]    _zz_when_Fp16Ops_l165_3;
  wire       [5:0]    _zz_when_Fp16Ops_l165_4;
  wire       [31:0]   _zz_when_Fp16Ops_l159_1;
  wire       [10:0]   _zz_when_Fp16Ops_l159_2;
  wire                when_Fp16Ops_l159;
  wire       [6:0]    _zz_when_Fp16Ops_l165_5;
  reg        [9:0]    _zz_when_Fp16Ops_l230_2;
  wire                when_Fp16Ops_l165;
  wire                when_Fp16Ops_l168;
  reg        [31:0]   _zz_when_Fp16Ops_l546;
  wire                _zz_when_Fp16Ops_l546_1;
  wire       [4:0]    _zz_when_Fp16Ops_l230_3;
  wire       [9:0]    _zz_when_Fp16Ops_l231;
  wire                when_Fp16Ops_l230;
  wire                when_Fp16Ops_l231;
  wire       [15:0]   _zz_when_Fp16Ops_l90_8;
  wire       [7:0]    _zz_when_Fp16Ops_l90_9;
  wire                _zz_when_Fp16Ops_l90_10;
  wire       [7:0]    _zz_when_Fp16Ops_l90_11;
  wire       [3:0]    _zz_when_Fp16Ops_l90_12;
  wire                _zz_when_Fp16Ops_l90_13;
  wire       [3:0]    _zz_when_Fp16Ops_l90_14;
  reg        [2:0]    _zz_when_Fp16Ops_l546_2;
  wire                when_Fp16Ops_l90_1;
  wire                when_Fp16Ops_l92_1;
  wire                when_Fp16Ops_l94_1;
  wire                when_Fp16Ops_l96_1;
  wire       [3:0]    _zz_when_Fp16Ops_l546_3;
  wire       [4:0]    _zz_when_Fp16Ops_l546_4;
  wire                when_Fp16Ops_l243;
  reg        [31:0]   _zz_when_Fp16Ops_l546_5;
  wire                _zz_when_Fp16Ops_l546_6;
  wire       [4:0]    _zz_when_Fp16Ops_l230_4;
  wire       [9:0]    _zz_when_Fp16Ops_l231_1;
  wire                when_Fp16Ops_l230_1;
  wire                when_Fp16Ops_l231_1;
  wire       [15:0]   _zz_when_Fp16Ops_l90_15;
  wire       [7:0]    _zz_when_Fp16Ops_l90_16;
  wire                _zz_when_Fp16Ops_l90_17;
  wire       [7:0]    _zz_when_Fp16Ops_l90_18;
  wire       [3:0]    _zz_when_Fp16Ops_l90_19;
  wire                _zz_when_Fp16Ops_l90_20;
  wire       [3:0]    _zz_when_Fp16Ops_l90_21;
  reg        [2:0]    _zz_when_Fp16Ops_l546_7;
  wire                when_Fp16Ops_l90_2;
  wire                when_Fp16Ops_l92_2;
  wire                when_Fp16Ops_l94_2;
  wire                when_Fp16Ops_l96_2;
  wire       [3:0]    _zz_when_Fp16Ops_l546_8;
  wire       [4:0]    _zz_when_Fp16Ops_l546_9;
  wire                when_Fp16Ops_l243_1;
  reg        [31:0]   _zz_when_Fp16Ops_l496;
  wire                _zz_when_Fp16Ops_l496_1;
  wire                when_Fp16Ops_l546;
  wire       [47:0]   _zz_when_Fp16Ops_l568;
  wire                when_Fp16Ops_l568;
  reg        [22:0]   _zz_when_Fp16Ops_l581;
  reg                 _zz_when_Fp16Ops_l581_1;
  wire       [23:0]   _zz_when_Fp16Ops_l581_2;
  wire                when_Fp16Ops_l581;
  wire       [9:0]    _zz_when_Fp16Ops_l584;
  reg        [22:0]   _zz_when_Fp16Ops_l496_2;
  wire                when_Fp16Ops_l584;
  wire                when_Fp16Ops_l586;
  wire                when_Fp16Ops_l548;
  wire                when_Fp16Ops_l550;
  wire                when_Fp16Ops_l552;
  reg        [15:0]   _zz_dequant_fp16_0;
  wire                _zz_dequant_fp16_0_1;
  wire       [23:0]   _zz_dequant_fp16_0_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473;
  wire                when_Fp16Ops_l473;
  wire                when_Fp16Ops_l461;
  wire                when_Fp16Ops_l467;
  wire       [31:0]   _zz_dequant_fp16_0_3;
  wire       [4:0]    _zz_dequant_fp16_0_4;
  wire       [31:0]   _zz_dequant_fp16_0_5;
  reg        [9:0]    _zz_dequant_fp16_0_6;
  reg                 _zz_dequant_fp16_0_7;
  reg                 _zz_dequant_fp16_0_8;
  reg                 _zz_dequant_fp16_0_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499;
  wire       [10:0]   _zz_dequant_fp16_0_10;
  wire                _zz_when_Fp16Ops_l499_1;
  wire       [9:0]    _zz_when_Fp16Ops_l499_2;
  wire       [9:0]    _zz_dequant_fp16_0_11;
  wire                when_Fp16Ops_l496;
  wire                when_Fp16Ops_l497;
  wire                when_Fp16Ops_l498;
  wire                when_Fp16Ops_l499;
  wire                when_Fp16Ops_l500;
  wire                when_Fp16Ops_l501;
  reg        [15:0]   _zz_when_Fp16Ops_l230_5;
  wire                _zz_when_Fp16Ops_l230_6;
  wire       [31:0]   _zz_when_Fp16Ops_l159_3;
  wire                when_Fp16Ops_l139_1;
  wire       [15:0]   _zz_when_Fp16Ops_l90_22;
  wire                _zz_when_Fp16Ops_l165_6;
  wire       [15:0]   _zz_when_Fp16Ops_l90_23;
  wire       [7:0]    _zz_when_Fp16Ops_l90_24;
  wire                _zz_when_Fp16Ops_l90_25;
  wire       [7:0]    _zz_when_Fp16Ops_l90_26;
  wire       [3:0]    _zz_when_Fp16Ops_l90_27;
  wire                _zz_when_Fp16Ops_l90_28;
  wire       [3:0]    _zz_when_Fp16Ops_l90_29;
  reg        [2:0]    _zz_when_Fp16Ops_l165_7;
  wire                when_Fp16Ops_l90_3;
  wire                when_Fp16Ops_l92_3;
  wire                when_Fp16Ops_l94_3;
  wire                when_Fp16Ops_l96_3;
  wire       [3:0]    _zz_when_Fp16Ops_l165_8;
  wire       [4:0]    _zz_when_Fp16Ops_l165_9;
  wire       [5:0]    _zz_when_Fp16Ops_l165_10;
  wire       [31:0]   _zz_when_Fp16Ops_l159_4;
  wire       [10:0]   _zz_when_Fp16Ops_l159_5;
  wire                when_Fp16Ops_l159_1;
  wire       [6:0]    _zz_when_Fp16Ops_l165_11;
  reg        [9:0]    _zz_when_Fp16Ops_l230_7;
  wire                when_Fp16Ops_l165_1;
  wire                when_Fp16Ops_l168_1;
  reg        [31:0]   _zz_when_Fp16Ops_l546_10;
  wire                _zz_when_Fp16Ops_l546_11;
  wire       [4:0]    _zz_when_Fp16Ops_l230_8;
  wire       [9:0]    _zz_when_Fp16Ops_l231_2;
  wire                when_Fp16Ops_l230_2;
  wire                when_Fp16Ops_l231_2;
  wire       [15:0]   _zz_when_Fp16Ops_l90_30;
  wire       [7:0]    _zz_when_Fp16Ops_l90_31;
  wire                _zz_when_Fp16Ops_l90_32;
  wire       [7:0]    _zz_when_Fp16Ops_l90_33;
  wire       [3:0]    _zz_when_Fp16Ops_l90_34;
  wire                _zz_when_Fp16Ops_l90_35;
  wire       [3:0]    _zz_when_Fp16Ops_l90_36;
  reg        [2:0]    _zz_when_Fp16Ops_l546_12;
  wire                when_Fp16Ops_l90_4;
  wire                when_Fp16Ops_l92_4;
  wire                when_Fp16Ops_l94_4;
  wire                when_Fp16Ops_l96_4;
  wire       [3:0]    _zz_when_Fp16Ops_l546_13;
  wire       [4:0]    _zz_when_Fp16Ops_l546_14;
  wire                when_Fp16Ops_l243_2;
  reg        [31:0]   _zz_when_Fp16Ops_l546_15;
  wire                _zz_when_Fp16Ops_l546_16;
  wire       [4:0]    _zz_when_Fp16Ops_l230_9;
  wire       [9:0]    _zz_when_Fp16Ops_l231_3;
  wire                when_Fp16Ops_l230_3;
  wire                when_Fp16Ops_l231_3;
  wire       [15:0]   _zz_when_Fp16Ops_l90_37;
  wire       [7:0]    _zz_when_Fp16Ops_l90_38;
  wire                _zz_when_Fp16Ops_l90_39;
  wire       [7:0]    _zz_when_Fp16Ops_l90_40;
  wire       [3:0]    _zz_when_Fp16Ops_l90_41;
  wire                _zz_when_Fp16Ops_l90_42;
  wire       [3:0]    _zz_when_Fp16Ops_l90_43;
  reg        [2:0]    _zz_when_Fp16Ops_l546_17;
  wire                when_Fp16Ops_l90_5;
  wire                when_Fp16Ops_l92_5;
  wire                when_Fp16Ops_l94_5;
  wire                when_Fp16Ops_l96_5;
  wire       [3:0]    _zz_when_Fp16Ops_l546_18;
  wire       [4:0]    _zz_when_Fp16Ops_l546_19;
  wire                when_Fp16Ops_l243_3;
  reg        [31:0]   _zz_when_Fp16Ops_l496_3;
  wire                _zz_when_Fp16Ops_l496_4;
  wire                when_Fp16Ops_l546_1;
  wire       [47:0]   _zz_when_Fp16Ops_l568_1;
  wire                when_Fp16Ops_l568_1;
  reg        [22:0]   _zz_when_Fp16Ops_l581_3;
  reg                 _zz_when_Fp16Ops_l581_4;
  wire       [23:0]   _zz_when_Fp16Ops_l581_5;
  wire                when_Fp16Ops_l581_1;
  wire       [9:0]    _zz_when_Fp16Ops_l584_1;
  reg        [22:0]   _zz_when_Fp16Ops_l496_5;
  wire                when_Fp16Ops_l584_1;
  wire                when_Fp16Ops_l586_1;
  wire                when_Fp16Ops_l548_1;
  wire                when_Fp16Ops_l550_1;
  wire                when_Fp16Ops_l552_1;
  reg        [15:0]   _zz_dequant_fp16_1;
  wire                _zz_dequant_fp16_1_1;
  wire       [23:0]   _zz_dequant_fp16_1_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473_1;
  wire                when_Fp16Ops_l473_1;
  wire                when_Fp16Ops_l461_1;
  wire                when_Fp16Ops_l467_1;
  wire       [31:0]   _zz_dequant_fp16_1_3;
  wire       [4:0]    _zz_dequant_fp16_1_4;
  wire       [31:0]   _zz_dequant_fp16_1_5;
  reg        [9:0]    _zz_dequant_fp16_1_6;
  reg                 _zz_dequant_fp16_1_7;
  reg                 _zz_dequant_fp16_1_8;
  reg                 _zz_dequant_fp16_1_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499_3;
  wire       [10:0]   _zz_dequant_fp16_1_10;
  wire                _zz_when_Fp16Ops_l499_4;
  wire       [9:0]    _zz_when_Fp16Ops_l499_5;
  wire       [9:0]    _zz_dequant_fp16_1_11;
  wire                when_Fp16Ops_l496_1;
  wire                when_Fp16Ops_l497_1;
  wire                when_Fp16Ops_l498_1;
  wire                when_Fp16Ops_l499_1;
  wire                when_Fp16Ops_l500_1;
  wire                when_Fp16Ops_l501_1;
  reg        [15:0]   _zz_when_Fp16Ops_l230_10;
  wire                _zz_when_Fp16Ops_l230_11;
  wire       [31:0]   _zz_when_Fp16Ops_l159_6;
  wire                when_Fp16Ops_l139_2;
  wire       [15:0]   _zz_when_Fp16Ops_l90_44;
  wire                _zz_when_Fp16Ops_l165_12;
  wire       [15:0]   _zz_when_Fp16Ops_l90_45;
  wire       [7:0]    _zz_when_Fp16Ops_l90_46;
  wire                _zz_when_Fp16Ops_l90_47;
  wire       [7:0]    _zz_when_Fp16Ops_l90_48;
  wire       [3:0]    _zz_when_Fp16Ops_l90_49;
  wire                _zz_when_Fp16Ops_l90_50;
  wire       [3:0]    _zz_when_Fp16Ops_l90_51;
  reg        [2:0]    _zz_when_Fp16Ops_l165_13;
  wire                when_Fp16Ops_l90_6;
  wire                when_Fp16Ops_l92_6;
  wire                when_Fp16Ops_l94_6;
  wire                when_Fp16Ops_l96_6;
  wire       [3:0]    _zz_when_Fp16Ops_l165_14;
  wire       [4:0]    _zz_when_Fp16Ops_l165_15;
  wire       [5:0]    _zz_when_Fp16Ops_l165_16;
  wire       [31:0]   _zz_when_Fp16Ops_l159_7;
  wire       [10:0]   _zz_when_Fp16Ops_l159_8;
  wire                when_Fp16Ops_l159_2;
  wire       [6:0]    _zz_when_Fp16Ops_l165_17;
  reg        [9:0]    _zz_when_Fp16Ops_l230_12;
  wire                when_Fp16Ops_l165_2;
  wire                when_Fp16Ops_l168_2;
  reg        [31:0]   _zz_when_Fp16Ops_l546_20;
  wire                _zz_when_Fp16Ops_l546_21;
  wire       [4:0]    _zz_when_Fp16Ops_l230_13;
  wire       [9:0]    _zz_when_Fp16Ops_l231_4;
  wire                when_Fp16Ops_l230_4;
  wire                when_Fp16Ops_l231_4;
  wire       [15:0]   _zz_when_Fp16Ops_l90_52;
  wire       [7:0]    _zz_when_Fp16Ops_l90_53;
  wire                _zz_when_Fp16Ops_l90_54;
  wire       [7:0]    _zz_when_Fp16Ops_l90_55;
  wire       [3:0]    _zz_when_Fp16Ops_l90_56;
  wire                _zz_when_Fp16Ops_l90_57;
  wire       [3:0]    _zz_when_Fp16Ops_l90_58;
  reg        [2:0]    _zz_when_Fp16Ops_l546_22;
  wire                when_Fp16Ops_l90_7;
  wire                when_Fp16Ops_l92_7;
  wire                when_Fp16Ops_l94_7;
  wire                when_Fp16Ops_l96_7;
  wire       [3:0]    _zz_when_Fp16Ops_l546_23;
  wire       [4:0]    _zz_when_Fp16Ops_l546_24;
  wire                when_Fp16Ops_l243_4;
  reg        [31:0]   _zz_when_Fp16Ops_l546_25;
  wire                _zz_when_Fp16Ops_l546_26;
  wire       [4:0]    _zz_when_Fp16Ops_l230_14;
  wire       [9:0]    _zz_when_Fp16Ops_l231_5;
  wire                when_Fp16Ops_l230_5;
  wire                when_Fp16Ops_l231_5;
  wire       [15:0]   _zz_when_Fp16Ops_l90_59;
  wire       [7:0]    _zz_when_Fp16Ops_l90_60;
  wire                _zz_when_Fp16Ops_l90_61;
  wire       [7:0]    _zz_when_Fp16Ops_l90_62;
  wire       [3:0]    _zz_when_Fp16Ops_l90_63;
  wire                _zz_when_Fp16Ops_l90_64;
  wire       [3:0]    _zz_when_Fp16Ops_l90_65;
  reg        [2:0]    _zz_when_Fp16Ops_l546_27;
  wire                when_Fp16Ops_l90_8;
  wire                when_Fp16Ops_l92_8;
  wire                when_Fp16Ops_l94_8;
  wire                when_Fp16Ops_l96_8;
  wire       [3:0]    _zz_when_Fp16Ops_l546_28;
  wire       [4:0]    _zz_when_Fp16Ops_l546_29;
  wire                when_Fp16Ops_l243_5;
  reg        [31:0]   _zz_when_Fp16Ops_l496_6;
  wire                _zz_when_Fp16Ops_l496_7;
  wire                when_Fp16Ops_l546_2;
  wire       [47:0]   _zz_when_Fp16Ops_l568_2;
  wire                when_Fp16Ops_l568_2;
  reg        [22:0]   _zz_when_Fp16Ops_l581_6;
  reg                 _zz_when_Fp16Ops_l581_7;
  wire       [23:0]   _zz_when_Fp16Ops_l581_8;
  wire                when_Fp16Ops_l581_2;
  wire       [9:0]    _zz_when_Fp16Ops_l584_2;
  reg        [22:0]   _zz_when_Fp16Ops_l496_8;
  wire                when_Fp16Ops_l584_2;
  wire                when_Fp16Ops_l586_2;
  wire                when_Fp16Ops_l548_2;
  wire                when_Fp16Ops_l550_2;
  wire                when_Fp16Ops_l552_2;
  reg        [15:0]   _zz_dequant_fp16_2;
  wire                _zz_dequant_fp16_2_1;
  wire       [23:0]   _zz_dequant_fp16_2_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473_2;
  wire                when_Fp16Ops_l473_2;
  wire                when_Fp16Ops_l461_2;
  wire                when_Fp16Ops_l467_2;
  wire       [31:0]   _zz_dequant_fp16_2_3;
  wire       [4:0]    _zz_dequant_fp16_2_4;
  wire       [31:0]   _zz_dequant_fp16_2_5;
  reg        [9:0]    _zz_dequant_fp16_2_6;
  reg                 _zz_dequant_fp16_2_7;
  reg                 _zz_dequant_fp16_2_8;
  reg                 _zz_dequant_fp16_2_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499_6;
  wire       [10:0]   _zz_dequant_fp16_2_10;
  wire                _zz_when_Fp16Ops_l499_7;
  wire       [9:0]    _zz_when_Fp16Ops_l499_8;
  wire       [9:0]    _zz_dequant_fp16_2_11;
  wire                when_Fp16Ops_l496_2;
  wire                when_Fp16Ops_l497_2;
  wire                when_Fp16Ops_l498_2;
  wire                when_Fp16Ops_l499_2;
  wire                when_Fp16Ops_l500_2;
  wire                when_Fp16Ops_l501_2;
  reg        [15:0]   _zz_when_Fp16Ops_l230_15;
  wire                _zz_when_Fp16Ops_l230_16;
  wire       [31:0]   _zz_when_Fp16Ops_l159_9;
  wire                when_Fp16Ops_l139_3;
  wire       [15:0]   _zz_when_Fp16Ops_l90_66;
  wire                _zz_when_Fp16Ops_l165_18;
  wire       [15:0]   _zz_when_Fp16Ops_l90_67;
  wire       [7:0]    _zz_when_Fp16Ops_l90_68;
  wire                _zz_when_Fp16Ops_l90_69;
  wire       [7:0]    _zz_when_Fp16Ops_l90_70;
  wire       [3:0]    _zz_when_Fp16Ops_l90_71;
  wire                _zz_when_Fp16Ops_l90_72;
  wire       [3:0]    _zz_when_Fp16Ops_l90_73;
  reg        [2:0]    _zz_when_Fp16Ops_l165_19;
  wire                when_Fp16Ops_l90_9;
  wire                when_Fp16Ops_l92_9;
  wire                when_Fp16Ops_l94_9;
  wire                when_Fp16Ops_l96_9;
  wire       [3:0]    _zz_when_Fp16Ops_l165_20;
  wire       [4:0]    _zz_when_Fp16Ops_l165_21;
  wire       [5:0]    _zz_when_Fp16Ops_l165_22;
  wire       [31:0]   _zz_when_Fp16Ops_l159_10;
  wire       [10:0]   _zz_when_Fp16Ops_l159_11;
  wire                when_Fp16Ops_l159_3;
  wire       [6:0]    _zz_when_Fp16Ops_l165_23;
  reg        [9:0]    _zz_when_Fp16Ops_l230_17;
  wire                when_Fp16Ops_l165_3;
  wire                when_Fp16Ops_l168_3;
  reg        [31:0]   _zz_when_Fp16Ops_l546_30;
  wire                _zz_when_Fp16Ops_l546_31;
  wire       [4:0]    _zz_when_Fp16Ops_l230_18;
  wire       [9:0]    _zz_when_Fp16Ops_l231_6;
  wire                when_Fp16Ops_l230_6;
  wire                when_Fp16Ops_l231_6;
  wire       [15:0]   _zz_when_Fp16Ops_l90_74;
  wire       [7:0]    _zz_when_Fp16Ops_l90_75;
  wire                _zz_when_Fp16Ops_l90_76;
  wire       [7:0]    _zz_when_Fp16Ops_l90_77;
  wire       [3:0]    _zz_when_Fp16Ops_l90_78;
  wire                _zz_when_Fp16Ops_l90_79;
  wire       [3:0]    _zz_when_Fp16Ops_l90_80;
  reg        [2:0]    _zz_when_Fp16Ops_l546_32;
  wire                when_Fp16Ops_l90_10;
  wire                when_Fp16Ops_l92_10;
  wire                when_Fp16Ops_l94_10;
  wire                when_Fp16Ops_l96_10;
  wire       [3:0]    _zz_when_Fp16Ops_l546_33;
  wire       [4:0]    _zz_when_Fp16Ops_l546_34;
  wire                when_Fp16Ops_l243_6;
  reg        [31:0]   _zz_when_Fp16Ops_l546_35;
  wire                _zz_when_Fp16Ops_l546_36;
  wire       [4:0]    _zz_when_Fp16Ops_l230_19;
  wire       [9:0]    _zz_when_Fp16Ops_l231_7;
  wire                when_Fp16Ops_l230_7;
  wire                when_Fp16Ops_l231_7;
  wire       [15:0]   _zz_when_Fp16Ops_l90_81;
  wire       [7:0]    _zz_when_Fp16Ops_l90_82;
  wire                _zz_when_Fp16Ops_l90_83;
  wire       [7:0]    _zz_when_Fp16Ops_l90_84;
  wire       [3:0]    _zz_when_Fp16Ops_l90_85;
  wire                _zz_when_Fp16Ops_l90_86;
  wire       [3:0]    _zz_when_Fp16Ops_l90_87;
  reg        [2:0]    _zz_when_Fp16Ops_l546_37;
  wire                when_Fp16Ops_l90_11;
  wire                when_Fp16Ops_l92_11;
  wire                when_Fp16Ops_l94_11;
  wire                when_Fp16Ops_l96_11;
  wire       [3:0]    _zz_when_Fp16Ops_l546_38;
  wire       [4:0]    _zz_when_Fp16Ops_l546_39;
  wire                when_Fp16Ops_l243_7;
  reg        [31:0]   _zz_when_Fp16Ops_l496_9;
  wire                _zz_when_Fp16Ops_l496_10;
  wire                when_Fp16Ops_l546_3;
  wire       [47:0]   _zz_when_Fp16Ops_l568_3;
  wire                when_Fp16Ops_l568_3;
  reg        [22:0]   _zz_when_Fp16Ops_l581_9;
  reg                 _zz_when_Fp16Ops_l581_10;
  wire       [23:0]   _zz_when_Fp16Ops_l581_11;
  wire                when_Fp16Ops_l581_3;
  wire       [9:0]    _zz_when_Fp16Ops_l584_3;
  reg        [22:0]   _zz_when_Fp16Ops_l496_11;
  wire                when_Fp16Ops_l584_3;
  wire                when_Fp16Ops_l586_3;
  wire                when_Fp16Ops_l548_3;
  wire                when_Fp16Ops_l550_3;
  wire                when_Fp16Ops_l552_3;
  reg        [15:0]   _zz_dequant_fp16_3;
  wire                _zz_dequant_fp16_3_1;
  wire       [23:0]   _zz_dequant_fp16_3_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473_3;
  wire                when_Fp16Ops_l473_3;
  wire                when_Fp16Ops_l461_3;
  wire                when_Fp16Ops_l467_3;
  wire       [31:0]   _zz_dequant_fp16_3_3;
  wire       [4:0]    _zz_dequant_fp16_3_4;
  wire       [31:0]   _zz_dequant_fp16_3_5;
  reg        [9:0]    _zz_dequant_fp16_3_6;
  reg                 _zz_dequant_fp16_3_7;
  reg                 _zz_dequant_fp16_3_8;
  reg                 _zz_dequant_fp16_3_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499_9;
  wire       [10:0]   _zz_dequant_fp16_3_10;
  wire                _zz_when_Fp16Ops_l499_10;
  wire       [9:0]    _zz_when_Fp16Ops_l499_11;
  wire       [9:0]    _zz_dequant_fp16_3_11;
  wire                when_Fp16Ops_l496_3;
  wire                when_Fp16Ops_l497_3;
  wire                when_Fp16Ops_l498_3;
  wire                when_Fp16Ops_l499_3;
  wire                when_Fp16Ops_l500_3;
  wire                when_Fp16Ops_l501_3;
  reg        [15:0]   _zz_when_Fp16Ops_l230_20;
  wire                _zz_when_Fp16Ops_l230_21;
  wire       [31:0]   _zz_when_Fp16Ops_l159_12;
  wire                when_Fp16Ops_l139_4;
  wire       [15:0]   _zz_when_Fp16Ops_l90_88;
  wire                _zz_when_Fp16Ops_l165_24;
  wire       [15:0]   _zz_when_Fp16Ops_l90_89;
  wire       [7:0]    _zz_when_Fp16Ops_l90_90;
  wire                _zz_when_Fp16Ops_l90_91;
  wire       [7:0]    _zz_when_Fp16Ops_l90_92;
  wire       [3:0]    _zz_when_Fp16Ops_l90_93;
  wire                _zz_when_Fp16Ops_l90_94;
  wire       [3:0]    _zz_when_Fp16Ops_l90_95;
  reg        [2:0]    _zz_when_Fp16Ops_l165_25;
  wire                when_Fp16Ops_l90_12;
  wire                when_Fp16Ops_l92_12;
  wire                when_Fp16Ops_l94_12;
  wire                when_Fp16Ops_l96_12;
  wire       [3:0]    _zz_when_Fp16Ops_l165_26;
  wire       [4:0]    _zz_when_Fp16Ops_l165_27;
  wire       [5:0]    _zz_when_Fp16Ops_l165_28;
  wire       [31:0]   _zz_when_Fp16Ops_l159_13;
  wire       [10:0]   _zz_when_Fp16Ops_l159_14;
  wire                when_Fp16Ops_l159_4;
  wire       [6:0]    _zz_when_Fp16Ops_l165_29;
  reg        [9:0]    _zz_when_Fp16Ops_l230_22;
  wire                when_Fp16Ops_l165_4;
  wire                when_Fp16Ops_l168_4;
  reg        [31:0]   _zz_when_Fp16Ops_l546_40;
  wire                _zz_when_Fp16Ops_l546_41;
  wire       [4:0]    _zz_when_Fp16Ops_l230_23;
  wire       [9:0]    _zz_when_Fp16Ops_l231_8;
  wire                when_Fp16Ops_l230_8;
  wire                when_Fp16Ops_l231_8;
  wire       [15:0]   _zz_when_Fp16Ops_l90_96;
  wire       [7:0]    _zz_when_Fp16Ops_l90_97;
  wire                _zz_when_Fp16Ops_l90_98;
  wire       [7:0]    _zz_when_Fp16Ops_l90_99;
  wire       [3:0]    _zz_when_Fp16Ops_l90_100;
  wire                _zz_when_Fp16Ops_l90_101;
  wire       [3:0]    _zz_when_Fp16Ops_l90_102;
  reg        [2:0]    _zz_when_Fp16Ops_l546_42;
  wire                when_Fp16Ops_l90_13;
  wire                when_Fp16Ops_l92_13;
  wire                when_Fp16Ops_l94_13;
  wire                when_Fp16Ops_l96_13;
  wire       [3:0]    _zz_when_Fp16Ops_l546_43;
  wire       [4:0]    _zz_when_Fp16Ops_l546_44;
  wire                when_Fp16Ops_l243_8;
  reg        [31:0]   _zz_when_Fp16Ops_l546_45;
  wire                _zz_when_Fp16Ops_l546_46;
  wire       [4:0]    _zz_when_Fp16Ops_l230_24;
  wire       [9:0]    _zz_when_Fp16Ops_l231_9;
  wire                when_Fp16Ops_l230_9;
  wire                when_Fp16Ops_l231_9;
  wire       [15:0]   _zz_when_Fp16Ops_l90_103;
  wire       [7:0]    _zz_when_Fp16Ops_l90_104;
  wire                _zz_when_Fp16Ops_l90_105;
  wire       [7:0]    _zz_when_Fp16Ops_l90_106;
  wire       [3:0]    _zz_when_Fp16Ops_l90_107;
  wire                _zz_when_Fp16Ops_l90_108;
  wire       [3:0]    _zz_when_Fp16Ops_l90_109;
  reg        [2:0]    _zz_when_Fp16Ops_l546_47;
  wire                when_Fp16Ops_l90_14;
  wire                when_Fp16Ops_l92_14;
  wire                when_Fp16Ops_l94_14;
  wire                when_Fp16Ops_l96_14;
  wire       [3:0]    _zz_when_Fp16Ops_l546_48;
  wire       [4:0]    _zz_when_Fp16Ops_l546_49;
  wire                when_Fp16Ops_l243_9;
  reg        [31:0]   _zz_when_Fp16Ops_l496_12;
  wire                _zz_when_Fp16Ops_l496_13;
  wire                when_Fp16Ops_l546_4;
  wire       [47:0]   _zz_when_Fp16Ops_l568_4;
  wire                when_Fp16Ops_l568_4;
  reg        [22:0]   _zz_when_Fp16Ops_l581_12;
  reg                 _zz_when_Fp16Ops_l581_13;
  wire       [23:0]   _zz_when_Fp16Ops_l581_14;
  wire                when_Fp16Ops_l581_4;
  wire       [9:0]    _zz_when_Fp16Ops_l584_4;
  reg        [22:0]   _zz_when_Fp16Ops_l496_14;
  wire                when_Fp16Ops_l584_4;
  wire                when_Fp16Ops_l586_4;
  wire                when_Fp16Ops_l548_4;
  wire                when_Fp16Ops_l550_4;
  wire                when_Fp16Ops_l552_4;
  reg        [15:0]   _zz_dequant_fp16_4;
  wire                _zz_dequant_fp16_4_1;
  wire       [23:0]   _zz_dequant_fp16_4_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473_4;
  wire                when_Fp16Ops_l473_4;
  wire                when_Fp16Ops_l461_4;
  wire                when_Fp16Ops_l467_4;
  wire       [31:0]   _zz_dequant_fp16_4_3;
  wire       [4:0]    _zz_dequant_fp16_4_4;
  wire       [31:0]   _zz_dequant_fp16_4_5;
  reg        [9:0]    _zz_dequant_fp16_4_6;
  reg                 _zz_dequant_fp16_4_7;
  reg                 _zz_dequant_fp16_4_8;
  reg                 _zz_dequant_fp16_4_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499_12;
  wire       [10:0]   _zz_dequant_fp16_4_10;
  wire                _zz_when_Fp16Ops_l499_13;
  wire       [9:0]    _zz_when_Fp16Ops_l499_14;
  wire       [9:0]    _zz_dequant_fp16_4_11;
  wire                when_Fp16Ops_l496_4;
  wire                when_Fp16Ops_l497_4;
  wire                when_Fp16Ops_l498_4;
  wire                when_Fp16Ops_l499_4;
  wire                when_Fp16Ops_l500_4;
  wire                when_Fp16Ops_l501_4;
  reg        [15:0]   _zz_when_Fp16Ops_l230_25;
  wire                _zz_when_Fp16Ops_l230_26;
  wire       [31:0]   _zz_when_Fp16Ops_l159_15;
  wire                when_Fp16Ops_l139_5;
  wire       [15:0]   _zz_when_Fp16Ops_l90_110;
  wire                _zz_when_Fp16Ops_l165_30;
  wire       [15:0]   _zz_when_Fp16Ops_l90_111;
  wire       [7:0]    _zz_when_Fp16Ops_l90_112;
  wire                _zz_when_Fp16Ops_l90_113;
  wire       [7:0]    _zz_when_Fp16Ops_l90_114;
  wire       [3:0]    _zz_when_Fp16Ops_l90_115;
  wire                _zz_when_Fp16Ops_l90_116;
  wire       [3:0]    _zz_when_Fp16Ops_l90_117;
  reg        [2:0]    _zz_when_Fp16Ops_l165_31;
  wire                when_Fp16Ops_l90_15;
  wire                when_Fp16Ops_l92_15;
  wire                when_Fp16Ops_l94_15;
  wire                when_Fp16Ops_l96_15;
  wire       [3:0]    _zz_when_Fp16Ops_l165_32;
  wire       [4:0]    _zz_when_Fp16Ops_l165_33;
  wire       [5:0]    _zz_when_Fp16Ops_l165_34;
  wire       [31:0]   _zz_when_Fp16Ops_l159_16;
  wire       [10:0]   _zz_when_Fp16Ops_l159_17;
  wire                when_Fp16Ops_l159_5;
  wire       [6:0]    _zz_when_Fp16Ops_l165_35;
  reg        [9:0]    _zz_when_Fp16Ops_l230_27;
  wire                when_Fp16Ops_l165_5;
  wire                when_Fp16Ops_l168_5;
  reg        [31:0]   _zz_when_Fp16Ops_l546_50;
  wire                _zz_when_Fp16Ops_l546_51;
  wire       [4:0]    _zz_when_Fp16Ops_l230_28;
  wire       [9:0]    _zz_when_Fp16Ops_l231_10;
  wire                when_Fp16Ops_l230_10;
  wire                when_Fp16Ops_l231_10;
  wire       [15:0]   _zz_when_Fp16Ops_l90_118;
  wire       [7:0]    _zz_when_Fp16Ops_l90_119;
  wire                _zz_when_Fp16Ops_l90_120;
  wire       [7:0]    _zz_when_Fp16Ops_l90_121;
  wire       [3:0]    _zz_when_Fp16Ops_l90_122;
  wire                _zz_when_Fp16Ops_l90_123;
  wire       [3:0]    _zz_when_Fp16Ops_l90_124;
  reg        [2:0]    _zz_when_Fp16Ops_l546_52;
  wire                when_Fp16Ops_l90_16;
  wire                when_Fp16Ops_l92_16;
  wire                when_Fp16Ops_l94_16;
  wire                when_Fp16Ops_l96_16;
  wire       [3:0]    _zz_when_Fp16Ops_l546_53;
  wire       [4:0]    _zz_when_Fp16Ops_l546_54;
  wire                when_Fp16Ops_l243_10;
  reg        [31:0]   _zz_when_Fp16Ops_l546_55;
  wire                _zz_when_Fp16Ops_l546_56;
  wire       [4:0]    _zz_when_Fp16Ops_l230_29;
  wire       [9:0]    _zz_when_Fp16Ops_l231_11;
  wire                when_Fp16Ops_l230_11;
  wire                when_Fp16Ops_l231_11;
  wire       [15:0]   _zz_when_Fp16Ops_l90_125;
  wire       [7:0]    _zz_when_Fp16Ops_l90_126;
  wire                _zz_when_Fp16Ops_l90_127;
  wire       [7:0]    _zz_when_Fp16Ops_l90_128;
  wire       [3:0]    _zz_when_Fp16Ops_l90_129;
  wire                _zz_when_Fp16Ops_l90_130;
  wire       [3:0]    _zz_when_Fp16Ops_l90_131;
  reg        [2:0]    _zz_when_Fp16Ops_l546_57;
  wire                when_Fp16Ops_l90_17;
  wire                when_Fp16Ops_l92_17;
  wire                when_Fp16Ops_l94_17;
  wire                when_Fp16Ops_l96_17;
  wire       [3:0]    _zz_when_Fp16Ops_l546_58;
  wire       [4:0]    _zz_when_Fp16Ops_l546_59;
  wire                when_Fp16Ops_l243_11;
  reg        [31:0]   _zz_when_Fp16Ops_l496_15;
  wire                _zz_when_Fp16Ops_l496_16;
  wire                when_Fp16Ops_l546_5;
  wire       [47:0]   _zz_when_Fp16Ops_l568_5;
  wire                when_Fp16Ops_l568_5;
  reg        [22:0]   _zz_when_Fp16Ops_l581_15;
  reg                 _zz_when_Fp16Ops_l581_16;
  wire       [23:0]   _zz_when_Fp16Ops_l581_17;
  wire                when_Fp16Ops_l581_5;
  wire       [9:0]    _zz_when_Fp16Ops_l584_5;
  reg        [22:0]   _zz_when_Fp16Ops_l496_17;
  wire                when_Fp16Ops_l584_5;
  wire                when_Fp16Ops_l586_5;
  wire                when_Fp16Ops_l548_5;
  wire                when_Fp16Ops_l550_5;
  wire                when_Fp16Ops_l552_5;
  reg        [15:0]   _zz_dequant_fp16_5;
  wire                _zz_dequant_fp16_5_1;
  wire       [23:0]   _zz_dequant_fp16_5_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473_5;
  wire                when_Fp16Ops_l473_5;
  wire                when_Fp16Ops_l461_5;
  wire                when_Fp16Ops_l467_5;
  wire       [31:0]   _zz_dequant_fp16_5_3;
  wire       [4:0]    _zz_dequant_fp16_5_4;
  wire       [31:0]   _zz_dequant_fp16_5_5;
  reg        [9:0]    _zz_dequant_fp16_5_6;
  reg                 _zz_dequant_fp16_5_7;
  reg                 _zz_dequant_fp16_5_8;
  reg                 _zz_dequant_fp16_5_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499_15;
  wire       [10:0]   _zz_dequant_fp16_5_10;
  wire                _zz_when_Fp16Ops_l499_16;
  wire       [9:0]    _zz_when_Fp16Ops_l499_17;
  wire       [9:0]    _zz_dequant_fp16_5_11;
  wire                when_Fp16Ops_l496_5;
  wire                when_Fp16Ops_l497_5;
  wire                when_Fp16Ops_l498_5;
  wire                when_Fp16Ops_l499_5;
  wire                when_Fp16Ops_l500_5;
  wire                when_Fp16Ops_l501_5;
  reg        [15:0]   _zz_when_Fp16Ops_l230_30;
  wire                _zz_when_Fp16Ops_l230_31;
  wire       [31:0]   _zz_when_Fp16Ops_l159_18;
  wire                when_Fp16Ops_l139_6;
  wire       [15:0]   _zz_when_Fp16Ops_l90_132;
  wire                _zz_when_Fp16Ops_l165_36;
  wire       [15:0]   _zz_when_Fp16Ops_l90_133;
  wire       [7:0]    _zz_when_Fp16Ops_l90_134;
  wire                _zz_when_Fp16Ops_l90_135;
  wire       [7:0]    _zz_when_Fp16Ops_l90_136;
  wire       [3:0]    _zz_when_Fp16Ops_l90_137;
  wire                _zz_when_Fp16Ops_l90_138;
  wire       [3:0]    _zz_when_Fp16Ops_l90_139;
  reg        [2:0]    _zz_when_Fp16Ops_l165_37;
  wire                when_Fp16Ops_l90_18;
  wire                when_Fp16Ops_l92_18;
  wire                when_Fp16Ops_l94_18;
  wire                when_Fp16Ops_l96_18;
  wire       [3:0]    _zz_when_Fp16Ops_l165_38;
  wire       [4:0]    _zz_when_Fp16Ops_l165_39;
  wire       [5:0]    _zz_when_Fp16Ops_l165_40;
  wire       [31:0]   _zz_when_Fp16Ops_l159_19;
  wire       [10:0]   _zz_when_Fp16Ops_l159_20;
  wire                when_Fp16Ops_l159_6;
  wire       [6:0]    _zz_when_Fp16Ops_l165_41;
  reg        [9:0]    _zz_when_Fp16Ops_l230_32;
  wire                when_Fp16Ops_l165_6;
  wire                when_Fp16Ops_l168_6;
  reg        [31:0]   _zz_when_Fp16Ops_l546_60;
  wire                _zz_when_Fp16Ops_l546_61;
  wire       [4:0]    _zz_when_Fp16Ops_l230_33;
  wire       [9:0]    _zz_when_Fp16Ops_l231_12;
  wire                when_Fp16Ops_l230_12;
  wire                when_Fp16Ops_l231_12;
  wire       [15:0]   _zz_when_Fp16Ops_l90_140;
  wire       [7:0]    _zz_when_Fp16Ops_l90_141;
  wire                _zz_when_Fp16Ops_l90_142;
  wire       [7:0]    _zz_when_Fp16Ops_l90_143;
  wire       [3:0]    _zz_when_Fp16Ops_l90_144;
  wire                _zz_when_Fp16Ops_l90_145;
  wire       [3:0]    _zz_when_Fp16Ops_l90_146;
  reg        [2:0]    _zz_when_Fp16Ops_l546_62;
  wire                when_Fp16Ops_l90_19;
  wire                when_Fp16Ops_l92_19;
  wire                when_Fp16Ops_l94_19;
  wire                when_Fp16Ops_l96_19;
  wire       [3:0]    _zz_when_Fp16Ops_l546_63;
  wire       [4:0]    _zz_when_Fp16Ops_l546_64;
  wire                when_Fp16Ops_l243_12;
  reg        [31:0]   _zz_when_Fp16Ops_l546_65;
  wire                _zz_when_Fp16Ops_l546_66;
  wire       [4:0]    _zz_when_Fp16Ops_l230_34;
  wire       [9:0]    _zz_when_Fp16Ops_l231_13;
  wire                when_Fp16Ops_l230_13;
  wire                when_Fp16Ops_l231_13;
  wire       [15:0]   _zz_when_Fp16Ops_l90_147;
  wire       [7:0]    _zz_when_Fp16Ops_l90_148;
  wire                _zz_when_Fp16Ops_l90_149;
  wire       [7:0]    _zz_when_Fp16Ops_l90_150;
  wire       [3:0]    _zz_when_Fp16Ops_l90_151;
  wire                _zz_when_Fp16Ops_l90_152;
  wire       [3:0]    _zz_when_Fp16Ops_l90_153;
  reg        [2:0]    _zz_when_Fp16Ops_l546_67;
  wire                when_Fp16Ops_l90_20;
  wire                when_Fp16Ops_l92_20;
  wire                when_Fp16Ops_l94_20;
  wire                when_Fp16Ops_l96_20;
  wire       [3:0]    _zz_when_Fp16Ops_l546_68;
  wire       [4:0]    _zz_when_Fp16Ops_l546_69;
  wire                when_Fp16Ops_l243_13;
  reg        [31:0]   _zz_when_Fp16Ops_l496_18;
  wire                _zz_when_Fp16Ops_l496_19;
  wire                when_Fp16Ops_l546_6;
  wire       [47:0]   _zz_when_Fp16Ops_l568_6;
  wire                when_Fp16Ops_l568_6;
  reg        [22:0]   _zz_when_Fp16Ops_l581_18;
  reg                 _zz_when_Fp16Ops_l581_19;
  wire       [23:0]   _zz_when_Fp16Ops_l581_20;
  wire                when_Fp16Ops_l581_6;
  wire       [9:0]    _zz_when_Fp16Ops_l584_6;
  reg        [22:0]   _zz_when_Fp16Ops_l496_20;
  wire                when_Fp16Ops_l584_6;
  wire                when_Fp16Ops_l586_6;
  wire                when_Fp16Ops_l548_6;
  wire                when_Fp16Ops_l550_6;
  wire                when_Fp16Ops_l552_6;
  reg        [15:0]   _zz_dequant_fp16_6;
  wire                _zz_dequant_fp16_6_1;
  wire       [23:0]   _zz_dequant_fp16_6_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473_6;
  wire                when_Fp16Ops_l473_6;
  wire                when_Fp16Ops_l461_6;
  wire                when_Fp16Ops_l467_6;
  wire       [31:0]   _zz_dequant_fp16_6_3;
  wire       [4:0]    _zz_dequant_fp16_6_4;
  wire       [31:0]   _zz_dequant_fp16_6_5;
  reg        [9:0]    _zz_dequant_fp16_6_6;
  reg                 _zz_dequant_fp16_6_7;
  reg                 _zz_dequant_fp16_6_8;
  reg                 _zz_dequant_fp16_6_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499_18;
  wire       [10:0]   _zz_dequant_fp16_6_10;
  wire                _zz_when_Fp16Ops_l499_19;
  wire       [9:0]    _zz_when_Fp16Ops_l499_20;
  wire       [9:0]    _zz_dequant_fp16_6_11;
  wire                when_Fp16Ops_l496_6;
  wire                when_Fp16Ops_l497_6;
  wire                when_Fp16Ops_l498_6;
  wire                when_Fp16Ops_l499_6;
  wire                when_Fp16Ops_l500_6;
  wire                when_Fp16Ops_l501_6;
  reg        [15:0]   _zz_when_Fp16Ops_l230_35;
  wire                _zz_when_Fp16Ops_l230_36;
  wire       [31:0]   _zz_when_Fp16Ops_l159_21;
  wire                when_Fp16Ops_l139_7;
  wire       [15:0]   _zz_when_Fp16Ops_l90_154;
  wire                _zz_when_Fp16Ops_l165_42;
  wire       [15:0]   _zz_when_Fp16Ops_l90_155;
  wire       [7:0]    _zz_when_Fp16Ops_l90_156;
  wire                _zz_when_Fp16Ops_l90_157;
  wire       [7:0]    _zz_when_Fp16Ops_l90_158;
  wire       [3:0]    _zz_when_Fp16Ops_l90_159;
  wire                _zz_when_Fp16Ops_l90_160;
  wire       [3:0]    _zz_when_Fp16Ops_l90_161;
  reg        [2:0]    _zz_when_Fp16Ops_l165_43;
  wire                when_Fp16Ops_l90_21;
  wire                when_Fp16Ops_l92_21;
  wire                when_Fp16Ops_l94_21;
  wire                when_Fp16Ops_l96_21;
  wire       [3:0]    _zz_when_Fp16Ops_l165_44;
  wire       [4:0]    _zz_when_Fp16Ops_l165_45;
  wire       [5:0]    _zz_when_Fp16Ops_l165_46;
  wire       [31:0]   _zz_when_Fp16Ops_l159_22;
  wire       [10:0]   _zz_when_Fp16Ops_l159_23;
  wire                when_Fp16Ops_l159_7;
  wire       [6:0]    _zz_when_Fp16Ops_l165_47;
  reg        [9:0]    _zz_when_Fp16Ops_l230_37;
  wire                when_Fp16Ops_l165_7;
  wire                when_Fp16Ops_l168_7;
  reg        [31:0]   _zz_when_Fp16Ops_l546_70;
  wire                _zz_when_Fp16Ops_l546_71;
  wire       [4:0]    _zz_when_Fp16Ops_l230_38;
  wire       [9:0]    _zz_when_Fp16Ops_l231_14;
  wire                when_Fp16Ops_l230_14;
  wire                when_Fp16Ops_l231_14;
  wire       [15:0]   _zz_when_Fp16Ops_l90_162;
  wire       [7:0]    _zz_when_Fp16Ops_l90_163;
  wire                _zz_when_Fp16Ops_l90_164;
  wire       [7:0]    _zz_when_Fp16Ops_l90_165;
  wire       [3:0]    _zz_when_Fp16Ops_l90_166;
  wire                _zz_when_Fp16Ops_l90_167;
  wire       [3:0]    _zz_when_Fp16Ops_l90_168;
  reg        [2:0]    _zz_when_Fp16Ops_l546_72;
  wire                when_Fp16Ops_l90_22;
  wire                when_Fp16Ops_l92_22;
  wire                when_Fp16Ops_l94_22;
  wire                when_Fp16Ops_l96_22;
  wire       [3:0]    _zz_when_Fp16Ops_l546_73;
  wire       [4:0]    _zz_when_Fp16Ops_l546_74;
  wire                when_Fp16Ops_l243_14;
  reg        [31:0]   _zz_when_Fp16Ops_l546_75;
  wire                _zz_when_Fp16Ops_l546_76;
  wire       [4:0]    _zz_when_Fp16Ops_l230_39;
  wire       [9:0]    _zz_when_Fp16Ops_l231_15;
  wire                when_Fp16Ops_l230_15;
  wire                when_Fp16Ops_l231_15;
  wire       [15:0]   _zz_when_Fp16Ops_l90_169;
  wire       [7:0]    _zz_when_Fp16Ops_l90_170;
  wire                _zz_when_Fp16Ops_l90_171;
  wire       [7:0]    _zz_when_Fp16Ops_l90_172;
  wire       [3:0]    _zz_when_Fp16Ops_l90_173;
  wire                _zz_when_Fp16Ops_l90_174;
  wire       [3:0]    _zz_when_Fp16Ops_l90_175;
  reg        [2:0]    _zz_when_Fp16Ops_l546_77;
  wire                when_Fp16Ops_l90_23;
  wire                when_Fp16Ops_l92_23;
  wire                when_Fp16Ops_l94_23;
  wire                when_Fp16Ops_l96_23;
  wire       [3:0]    _zz_when_Fp16Ops_l546_78;
  wire       [4:0]    _zz_when_Fp16Ops_l546_79;
  wire                when_Fp16Ops_l243_15;
  reg        [31:0]   _zz_when_Fp16Ops_l496_21;
  wire                _zz_when_Fp16Ops_l496_22;
  wire                when_Fp16Ops_l546_7;
  wire       [47:0]   _zz_when_Fp16Ops_l568_7;
  wire                when_Fp16Ops_l568_7;
  reg        [22:0]   _zz_when_Fp16Ops_l581_21;
  reg                 _zz_when_Fp16Ops_l581_22;
  wire       [23:0]   _zz_when_Fp16Ops_l581_23;
  wire                when_Fp16Ops_l581_7;
  wire       [9:0]    _zz_when_Fp16Ops_l584_7;
  reg        [22:0]   _zz_when_Fp16Ops_l496_23;
  wire                when_Fp16Ops_l584_7;
  wire                when_Fp16Ops_l586_7;
  wire                when_Fp16Ops_l548_7;
  wire                when_Fp16Ops_l550_7;
  wire                when_Fp16Ops_l552_7;
  reg        [15:0]   _zz_dequant_fp16_7;
  wire                _zz_dequant_fp16_7_1;
  wire       [23:0]   _zz_dequant_fp16_7_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473_7;
  wire                when_Fp16Ops_l473_7;
  wire                when_Fp16Ops_l461_7;
  wire                when_Fp16Ops_l467_7;
  wire       [31:0]   _zz_dequant_fp16_7_3;
  wire       [4:0]    _zz_dequant_fp16_7_4;
  wire       [31:0]   _zz_dequant_fp16_7_5;
  reg        [9:0]    _zz_dequant_fp16_7_6;
  reg                 _zz_dequant_fp16_7_7;
  reg                 _zz_dequant_fp16_7_8;
  reg                 _zz_dequant_fp16_7_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499_21;
  wire       [10:0]   _zz_dequant_fp16_7_10;
  wire                _zz_when_Fp16Ops_l499_22;
  wire       [9:0]    _zz_when_Fp16Ops_l499_23;
  wire       [9:0]    _zz_dequant_fp16_7_11;
  wire                when_Fp16Ops_l496_7;
  wire                when_Fp16Ops_l497_7;
  wire                when_Fp16Ops_l498_7;
  wire                when_Fp16Ops_l499_7;
  wire                when_Fp16Ops_l500_7;
  wire                when_Fp16Ops_l501_7;
  reg        [31:0]   result_raw_reg_0;
  reg        [31:0]   result_raw_reg_1;
  reg        [31:0]   result_raw_reg_2;
  reg        [31:0]   result_raw_reg_3;
  reg        [31:0]   result_raw_reg_4;
  reg        [31:0]   result_raw_reg_5;
  reg        [31:0]   result_raw_reg_6;
  reg        [31:0]   result_raw_reg_7;
  reg        [15:0]   result_fp16_reg_0;
  reg        [15:0]   result_fp16_reg_1;
  reg        [15:0]   result_fp16_reg_2;
  reg        [15:0]   result_fp16_reg_3;
  reg        [15:0]   result_fp16_reg_4;
  reg        [15:0]   result_fp16_reg_5;
  reg        [15:0]   result_fp16_reg_6;
  reg        [15:0]   result_fp16_reg_7;
  reg                 done_reg;
  reg                 busy_reg;
  wire                when_MacArrayV2_l191;
  wire                when_MacArrayV2_l210;
  wire       [15:0]   _zz_pe_weight_fp_0_0;
  wire                when_MacArrayV2_l212;
  wire       [7:0]    _zz_1;
  wire                _zz_2;
  wire                _zz_3;
  wire                _zz_4;
  wire                _zz_5;
  wire                _zz_6;
  wire                _zz_7;
  wire                _zz_8;
  wire                _zz_9;
  wire       [7:0]    _zz_10;
  wire                _zz_11;
  wire                _zz_12;
  wire                _zz_13;
  wire                _zz_14;
  wire                _zz_15;
  wire                _zz_16;
  wire                _zz_17;
  wire                _zz_18;
  wire       [7:0]    _zz_pe_weight_int_0_0;
  wire                when_MacArrayV2_l219;
  wire       [7:0]    _zz_19;
  wire                _zz_20;
  wire                _zz_21;
  wire                _zz_22;
  wire                _zz_23;
  wire                _zz_24;
  wire                _zz_25;
  wire                _zz_26;
  wire                _zz_27;
  wire       [7:0]    _zz_28;
  wire                _zz_29;
  wire                _zz_30;
  wire                _zz_31;
  wire                _zz_32;
  wire                _zz_33;
  wire                _zz_34;
  wire                _zz_35;
  wire                _zz_36;
  wire                when_MacArrayV2_l210_1;
  wire       [15:0]   _zz_pe_weight_fp_0_1;
  wire                when_MacArrayV2_l212_1;
  wire       [7:0]    _zz_pe_weight_int_0_1;
  wire                when_MacArrayV2_l219_1;
  wire                when_MacArrayV2_l210_2;
  wire       [15:0]   _zz_pe_weight_fp_0_2;
  wire                when_MacArrayV2_l212_2;
  wire       [7:0]    _zz_pe_weight_int_0_2;
  wire                when_MacArrayV2_l219_2;
  wire                when_MacArrayV2_l210_3;
  wire       [15:0]   _zz_pe_weight_fp_0_3;
  wire                when_MacArrayV2_l212_3;
  wire       [7:0]    _zz_pe_weight_int_0_3;
  wire                when_MacArrayV2_l219_3;
  wire                when_MacArrayV2_l210_4;
  wire       [15:0]   _zz_pe_weight_fp_0_4;
  wire                when_MacArrayV2_l212_4;
  wire       [7:0]    _zz_pe_weight_int_0_4;
  wire                when_MacArrayV2_l219_4;
  wire                when_MacArrayV2_l210_5;
  wire       [15:0]   _zz_pe_weight_fp_0_5;
  wire                when_MacArrayV2_l212_5;
  wire       [7:0]    _zz_pe_weight_int_0_5;
  wire                when_MacArrayV2_l219_5;
  wire                when_MacArrayV2_l210_6;
  wire       [15:0]   _zz_pe_weight_fp_0_6;
  wire                when_MacArrayV2_l212_6;
  wire       [7:0]    _zz_pe_weight_int_0_6;
  wire                when_MacArrayV2_l219_6;
  wire                when_MacArrayV2_l210_7;
  wire       [15:0]   _zz_pe_weight_fp_0_7;
  wire                when_MacArrayV2_l212_7;
  wire       [7:0]    _zz_pe_weight_int_0_7;
  wire                when_MacArrayV2_l219_7;
  wire                when_MacArrayV2_l227;
  wire                when_MacArrayV2_l241;
  wire                when_MacArrayV2_l243;
  wire       [15:0]   _zz_pe_weight_fp_0_0_1;
  wire                when_MacArrayV2_l245;
  wire       [7:0]    _zz_37;
  wire                _zz_38;
  wire                _zz_39;
  wire                _zz_40;
  wire                _zz_41;
  wire                _zz_42;
  wire                _zz_43;
  wire                _zz_44;
  wire                _zz_45;
  wire       [7:0]    _zz_46;
  wire                _zz_47;
  wire                _zz_48;
  wire                _zz_49;
  wire                _zz_50;
  wire                _zz_51;
  wire                _zz_52;
  wire                _zz_53;
  wire                _zz_54;
  wire       [7:0]    _zz_pe_weight_int_0_0_1;
  wire                when_MacArrayV2_l252;
  wire       [7:0]    _zz_55;
  wire                _zz_56;
  wire                _zz_57;
  wire                _zz_58;
  wire                _zz_59;
  wire                _zz_60;
  wire                _zz_61;
  wire                _zz_62;
  wire                _zz_63;
  wire       [7:0]    _zz_64;
  wire                _zz_65;
  wire                _zz_66;
  wire                _zz_67;
  wire                _zz_68;
  wire                _zz_69;
  wire                _zz_70;
  wire                _zz_71;
  wire                _zz_72;
  wire                when_MacArrayV2_l243_1;
  wire       [15:0]   _zz_pe_weight_fp_0_1_1;
  wire                when_MacArrayV2_l245_1;
  wire       [7:0]    _zz_pe_weight_int_0_1_1;
  wire                when_MacArrayV2_l252_1;
  wire                when_MacArrayV2_l243_2;
  wire       [15:0]   _zz_pe_weight_fp_0_2_1;
  wire                when_MacArrayV2_l245_2;
  wire       [7:0]    _zz_pe_weight_int_0_2_1;
  wire                when_MacArrayV2_l252_2;
  wire                when_MacArrayV2_l243_3;
  wire       [15:0]   _zz_pe_weight_fp_0_3_1;
  wire                when_MacArrayV2_l245_3;
  wire       [7:0]    _zz_pe_weight_int_0_3_1;
  wire                when_MacArrayV2_l252_3;
  wire                when_MacArrayV2_l243_4;
  wire       [15:0]   _zz_pe_weight_fp_0_4_1;
  wire                when_MacArrayV2_l245_4;
  wire       [7:0]    _zz_pe_weight_int_0_4_1;
  wire                when_MacArrayV2_l252_4;
  wire                when_MacArrayV2_l243_5;
  wire       [15:0]   _zz_pe_weight_fp_0_5_1;
  wire                when_MacArrayV2_l245_5;
  wire       [7:0]    _zz_pe_weight_int_0_5_1;
  wire                when_MacArrayV2_l252_5;
  wire                when_MacArrayV2_l243_6;
  wire       [15:0]   _zz_pe_weight_fp_0_6_1;
  wire                when_MacArrayV2_l245_6;
  wire       [7:0]    _zz_pe_weight_int_0_6_1;
  wire                when_MacArrayV2_l252_6;
  wire                when_MacArrayV2_l243_7;
  wire       [15:0]   _zz_pe_weight_fp_0_7_1;
  wire                when_MacArrayV2_l245_7;
  wire       [7:0]    _zz_pe_weight_int_0_7_1;
  wire                when_MacArrayV2_l252_7;
  wire                when_MacArrayV2_l264;
  wire       [15:0]   _zz_when_Fp16Ops_l230_40;
  reg        [31:0]   _zz_when_Fp16Ops_l546_80;
  wire                _zz_when_Fp16Ops_l546_81;
  wire       [4:0]    _zz_when_Fp16Ops_l230_41;
  wire       [9:0]    _zz_when_Fp16Ops_l231_16;
  wire                when_Fp16Ops_l230_16;
  wire                when_Fp16Ops_l231_16;
  wire       [15:0]   _zz_when_Fp16Ops_l90_176;
  wire       [7:0]    _zz_when_Fp16Ops_l90_177;
  wire                _zz_when_Fp16Ops_l90_178;
  wire       [7:0]    _zz_when_Fp16Ops_l90_179;
  wire       [3:0]    _zz_when_Fp16Ops_l90_180;
  wire                _zz_when_Fp16Ops_l90_181;
  wire       [3:0]    _zz_when_Fp16Ops_l90_182;
  reg        [2:0]    _zz_when_Fp16Ops_l546_82;
  wire                when_Fp16Ops_l90_24;
  wire                when_Fp16Ops_l92_24;
  wire                when_Fp16Ops_l94_24;
  wire                when_Fp16Ops_l96_24;
  wire       [3:0]    _zz_when_Fp16Ops_l546_83;
  wire       [4:0]    _zz_when_Fp16Ops_l546_84;
  wire                when_Fp16Ops_l243_16;
  reg        [31:0]   _zz_when_Fp16Ops_l546_85;
  wire                _zz_when_Fp16Ops_l546_86;
  wire       [4:0]    _zz_when_Fp16Ops_l230_42;
  wire       [9:0]    _zz_when_Fp16Ops_l231_17;
  wire                when_Fp16Ops_l230_17;
  wire                when_Fp16Ops_l231_17;
  wire       [15:0]   _zz_when_Fp16Ops_l90_183;
  wire       [7:0]    _zz_when_Fp16Ops_l90_184;
  wire                _zz_when_Fp16Ops_l90_185;
  wire       [7:0]    _zz_when_Fp16Ops_l90_186;
  wire       [3:0]    _zz_when_Fp16Ops_l90_187;
  wire                _zz_when_Fp16Ops_l90_188;
  wire       [3:0]    _zz_when_Fp16Ops_l90_189;
  reg        [2:0]    _zz_when_Fp16Ops_l546_87;
  wire                when_Fp16Ops_l90_25;
  wire                when_Fp16Ops_l92_25;
  wire                when_Fp16Ops_l94_25;
  wire                when_Fp16Ops_l96_25;
  wire       [3:0]    _zz_when_Fp16Ops_l546_88;
  wire       [4:0]    _zz_when_Fp16Ops_l546_89;
  wire                when_Fp16Ops_l243_17;
  reg        [31:0]   _zz_when_Fp16Ops_l496_24;
  wire                _zz_when_Fp16Ops_l496_25;
  wire                when_Fp16Ops_l546_8;
  wire       [47:0]   _zz_when_Fp16Ops_l568_8;
  wire                when_Fp16Ops_l568_8;
  reg        [22:0]   _zz_when_Fp16Ops_l581_24;
  reg                 _zz_when_Fp16Ops_l581_25;
  wire       [23:0]   _zz_when_Fp16Ops_l581_26;
  wire                when_Fp16Ops_l581_8;
  wire       [9:0]    _zz_when_Fp16Ops_l584_8;
  reg        [22:0]   _zz_when_Fp16Ops_l496_26;
  wire                when_Fp16Ops_l584_8;
  wire                when_Fp16Ops_l586_8;
  wire                when_Fp16Ops_l548_8;
  wire                when_Fp16Ops_l550_8;
  wire                when_Fp16Ops_l552_8;
  reg        [15:0]   _zz_when_Fp16Ops_l230_43;
  wire                _zz_when_Fp16Ops_l230_44;
  wire       [23:0]   _zz_when_Fp16Ops_l499_24;
  wire       [9:0]    _zz_when_Fp16Ops_l473_8;
  wire                when_Fp16Ops_l473_8;
  wire                when_Fp16Ops_l461_8;
  wire                when_Fp16Ops_l467_8;
  wire       [31:0]   _zz_when_Fp16Ops_l499_25;
  wire       [4:0]    _zz_when_Fp16Ops_l499_26;
  wire       [31:0]   _zz_when_Fp16Ops_l499_27;
  reg        [9:0]    _zz_when_Fp16Ops_l499_28;
  reg                 _zz_when_Fp16Ops_l499_29;
  reg                 _zz_when_Fp16Ops_l499_30;
  reg                 _zz_when_Fp16Ops_l499_31;
  reg        [9:0]    _zz_when_Fp16Ops_l499_32;
  wire       [10:0]   _zz_when_Fp16Ops_l499_33;
  wire                _zz_when_Fp16Ops_l499_34;
  wire       [9:0]    _zz_when_Fp16Ops_l499_35;
  wire       [9:0]    _zz_when_Fp16Ops_l230_45;
  wire                when_Fp16Ops_l496_8;
  wire                when_Fp16Ops_l497_8;
  wire                when_Fp16Ops_l498_8;
  wire                when_Fp16Ops_l499_8;
  wire                when_Fp16Ops_l500_8;
  wire                when_Fp16Ops_l501_8;
  reg        [31:0]   _zz_when_Fp16Ops_l297;
  wire                _zz_when_Fp16Ops_l297_1;
  wire       [4:0]    _zz_when_Fp16Ops_l230_46;
  wire       [9:0]    _zz_when_Fp16Ops_l231_18;
  wire                when_Fp16Ops_l230_18;
  wire                when_Fp16Ops_l231_18;
  wire       [15:0]   _zz_when_Fp16Ops_l90_190;
  wire       [7:0]    _zz_when_Fp16Ops_l90_191;
  wire                _zz_when_Fp16Ops_l90_192;
  wire       [7:0]    _zz_when_Fp16Ops_l90_193;
  wire       [3:0]    _zz_when_Fp16Ops_l90_194;
  wire                _zz_when_Fp16Ops_l90_195;
  wire       [3:0]    _zz_when_Fp16Ops_l90_196;
  reg        [2:0]    _zz_when_Fp16Ops_l297_2;
  wire                when_Fp16Ops_l90_26;
  wire                when_Fp16Ops_l92_26;
  wire                when_Fp16Ops_l94_26;
  wire                when_Fp16Ops_l96_26;
  wire       [3:0]    _zz_when_Fp16Ops_l297_3;
  wire       [4:0]    _zz_when_Fp16Ops_l297_4;
  wire                when_Fp16Ops_l243_18;
  reg        [31:0]   _zz_accum_fp_0;
  wire                _zz_when_Fp16Ops_l284;
  wire                _zz_when_Fp16Ops_l284_1;
  wire       [7:0]    _zz_when_Fp16Ops_l323;
  wire       [7:0]    _zz_when_Fp16Ops_l323_1;
  wire                when_Fp16Ops_l295;
  wire                when_Fp16Ops_l297;
  wire                when_Fp16Ops_l289;
  wire                when_Fp16Ops_l291;
  wire                when_Fp16Ops_l280;
  wire                when_Fp16Ops_l284;
  wire       [23:0]   _zz_when_Fp16Ops_l334;
  wire       [23:0]   _zz_when_Fp16Ops_l334_1;
  wire                _zz_when_Fp16Ops_l334_2;
  wire                _zz_when_Fp16Ops_l334_3;
  wire       [7:0]    _zz_when_Fp16Ops_l323_2;
  wire       [7:0]    _zz_when_Fp16Ops_l323_3;
  wire       [25:0]   _zz_when_Fp16Ops_l342;
  reg        [25:0]   _zz_when_Fp16Ops_l342_1;
  wire                when_Fp16Ops_l323;
  wire                when_Fp16Ops_l334;
  reg        [26:0]   _zz_when_Fp16Ops_l342_2;
  wire                when_Fp16Ops_l342;
  wire       [47:0]   _zz_when_Fp16Ops_l372;
  wire       [31:0]   _zz_when_Fp16Ops_l372_1;
  wire       [15:0]   _zz_when_Fp16Ops_l372_2;
  wire                _zz_when_Fp16Ops_l372_3;
  wire       [15:0]   _zz_when_Fp16Ops_l90_197;
  wire       [7:0]    _zz_when_Fp16Ops_l90_198;
  wire                _zz_when_Fp16Ops_l90_199;
  wire       [7:0]    _zz_when_Fp16Ops_l90_200;
  wire       [3:0]    _zz_when_Fp16Ops_l90_201;
  wire                _zz_when_Fp16Ops_l90_202;
  wire       [3:0]    _zz_when_Fp16Ops_l90_203;
  reg        [2:0]    _zz_when_Fp16Ops_l372_4;
  wire                when_Fp16Ops_l90_27;
  wire                when_Fp16Ops_l92_27;
  wire                when_Fp16Ops_l94_27;
  wire                when_Fp16Ops_l96_27;
  wire       [3:0]    _zz_when_Fp16Ops_l372_5;
  wire       [4:0]    _zz_when_Fp16Ops_l372_6;
  wire       [15:0]   _zz_when_Fp16Ops_l90_204;
  wire       [7:0]    _zz_when_Fp16Ops_l90_205;
  wire                _zz_when_Fp16Ops_l372_7;
  wire       [7:0]    _zz_when_Fp16Ops_l90_206;
  wire       [3:0]    _zz_when_Fp16Ops_l90_207;
  wire                _zz_when_Fp16Ops_l90_208;
  wire       [3:0]    _zz_when_Fp16Ops_l90_209;
  reg        [2:0]    _zz_when_Fp16Ops_l372_8;
  wire                when_Fp16Ops_l90_28;
  wire                when_Fp16Ops_l92_28;
  wire                when_Fp16Ops_l94_28;
  wire                when_Fp16Ops_l96_28;
  wire       [3:0]    _zz_when_Fp16Ops_l372_9;
  wire       [5:0]    _zz_when_Fp16Ops_l372_10;
  reg        [26:0]   _zz_when_Fp16Ops_l389;
  wire                when_Fp16Ops_l372;
  wire                when_Fp16Ops_l374;
  wire       [23:0]   _zz_when_Fp16Ops_l389_1;
  wire                when_Fp16Ops_l389;
  wire       [9:0]    _zz_when_Fp16Ops_l395;
  reg        [22:0]   _zz_accum_fp_0_1;
  wire                when_Fp16Ops_l395;
  wire                when_Fp16Ops_l397;
  wire                when_Fp16Ops_l283;
  wire                when_Fp16Ops_l293;
  wire                when_MacArrayV2_l264_1;
  wire       [15:0]   _zz_when_Fp16Ops_l230_47;
  reg        [31:0]   _zz_when_Fp16Ops_l546_90;
  wire                _zz_when_Fp16Ops_l546_91;
  wire       [4:0]    _zz_when_Fp16Ops_l230_48;
  wire       [9:0]    _zz_when_Fp16Ops_l231_19;
  wire                when_Fp16Ops_l230_19;
  wire                when_Fp16Ops_l231_19;
  wire       [15:0]   _zz_when_Fp16Ops_l90_210;
  wire       [7:0]    _zz_when_Fp16Ops_l90_211;
  wire                _zz_when_Fp16Ops_l90_212;
  wire       [7:0]    _zz_when_Fp16Ops_l90_213;
  wire       [3:0]    _zz_when_Fp16Ops_l90_214;
  wire                _zz_when_Fp16Ops_l90_215;
  wire       [3:0]    _zz_when_Fp16Ops_l90_216;
  reg        [2:0]    _zz_when_Fp16Ops_l546_92;
  wire                when_Fp16Ops_l90_29;
  wire                when_Fp16Ops_l92_29;
  wire                when_Fp16Ops_l94_29;
  wire                when_Fp16Ops_l96_29;
  wire       [3:0]    _zz_when_Fp16Ops_l546_93;
  wire       [4:0]    _zz_when_Fp16Ops_l546_94;
  wire                when_Fp16Ops_l243_19;
  reg        [31:0]   _zz_when_Fp16Ops_l546_95;
  wire                _zz_when_Fp16Ops_l546_96;
  wire       [4:0]    _zz_when_Fp16Ops_l230_49;
  wire       [9:0]    _zz_when_Fp16Ops_l231_20;
  wire                when_Fp16Ops_l230_20;
  wire                when_Fp16Ops_l231_20;
  wire       [15:0]   _zz_when_Fp16Ops_l90_217;
  wire       [7:0]    _zz_when_Fp16Ops_l90_218;
  wire                _zz_when_Fp16Ops_l90_219;
  wire       [7:0]    _zz_when_Fp16Ops_l90_220;
  wire       [3:0]    _zz_when_Fp16Ops_l90_221;
  wire                _zz_when_Fp16Ops_l90_222;
  wire       [3:0]    _zz_when_Fp16Ops_l90_223;
  reg        [2:0]    _zz_when_Fp16Ops_l546_97;
  wire                when_Fp16Ops_l90_30;
  wire                when_Fp16Ops_l92_30;
  wire                when_Fp16Ops_l94_30;
  wire                when_Fp16Ops_l96_30;
  wire       [3:0]    _zz_when_Fp16Ops_l546_98;
  wire       [4:0]    _zz_when_Fp16Ops_l546_99;
  wire                when_Fp16Ops_l243_20;
  reg        [31:0]   _zz_when_Fp16Ops_l496_27;
  wire                _zz_when_Fp16Ops_l496_28;
  wire                when_Fp16Ops_l546_9;
  wire       [47:0]   _zz_when_Fp16Ops_l568_9;
  wire                when_Fp16Ops_l568_9;
  reg        [22:0]   _zz_when_Fp16Ops_l581_27;
  reg                 _zz_when_Fp16Ops_l581_28;
  wire       [23:0]   _zz_when_Fp16Ops_l581_29;
  wire                when_Fp16Ops_l581_9;
  wire       [9:0]    _zz_when_Fp16Ops_l584_9;
  reg        [22:0]   _zz_when_Fp16Ops_l496_29;
  wire                when_Fp16Ops_l584_9;
  wire                when_Fp16Ops_l586_9;
  wire                when_Fp16Ops_l548_9;
  wire                when_Fp16Ops_l550_9;
  wire                when_Fp16Ops_l552_9;
  reg        [15:0]   _zz_when_Fp16Ops_l230_50;
  wire                _zz_when_Fp16Ops_l230_51;
  wire       [23:0]   _zz_when_Fp16Ops_l499_36;
  wire       [9:0]    _zz_when_Fp16Ops_l473_9;
  wire                when_Fp16Ops_l473_9;
  wire                when_Fp16Ops_l461_9;
  wire                when_Fp16Ops_l467_9;
  wire       [31:0]   _zz_when_Fp16Ops_l499_37;
  wire       [4:0]    _zz_when_Fp16Ops_l499_38;
  wire       [31:0]   _zz_when_Fp16Ops_l499_39;
  reg        [9:0]    _zz_when_Fp16Ops_l499_40;
  reg                 _zz_when_Fp16Ops_l499_41;
  reg                 _zz_when_Fp16Ops_l499_42;
  reg                 _zz_when_Fp16Ops_l499_43;
  reg        [9:0]    _zz_when_Fp16Ops_l499_44;
  wire       [10:0]   _zz_when_Fp16Ops_l499_45;
  wire                _zz_when_Fp16Ops_l499_46;
  wire       [9:0]    _zz_when_Fp16Ops_l499_47;
  wire       [9:0]    _zz_when_Fp16Ops_l230_52;
  wire                when_Fp16Ops_l496_9;
  wire                when_Fp16Ops_l497_9;
  wire                when_Fp16Ops_l498_9;
  wire                when_Fp16Ops_l499_9;
  wire                when_Fp16Ops_l500_9;
  wire                when_Fp16Ops_l501_9;
  reg        [31:0]   _zz_when_Fp16Ops_l297_5;
  wire                _zz_when_Fp16Ops_l297_6;
  wire       [4:0]    _zz_when_Fp16Ops_l230_53;
  wire       [9:0]    _zz_when_Fp16Ops_l231_21;
  wire                when_Fp16Ops_l230_21;
  wire                when_Fp16Ops_l231_21;
  wire       [15:0]   _zz_when_Fp16Ops_l90_224;
  wire       [7:0]    _zz_when_Fp16Ops_l90_225;
  wire                _zz_when_Fp16Ops_l90_226;
  wire       [7:0]    _zz_when_Fp16Ops_l90_227;
  wire       [3:0]    _zz_when_Fp16Ops_l90_228;
  wire                _zz_when_Fp16Ops_l90_229;
  wire       [3:0]    _zz_when_Fp16Ops_l90_230;
  reg        [2:0]    _zz_when_Fp16Ops_l297_7;
  wire                when_Fp16Ops_l90_31;
  wire                when_Fp16Ops_l92_31;
  wire                when_Fp16Ops_l94_31;
  wire                when_Fp16Ops_l96_31;
  wire       [3:0]    _zz_when_Fp16Ops_l297_8;
  wire       [4:0]    _zz_when_Fp16Ops_l297_9;
  wire                when_Fp16Ops_l243_21;
  reg        [31:0]   _zz_accum_fp_1;
  wire                _zz_when_Fp16Ops_l284_2;
  wire                _zz_when_Fp16Ops_l284_3;
  wire       [7:0]    _zz_when_Fp16Ops_l323_4;
  wire       [7:0]    _zz_when_Fp16Ops_l323_5;
  wire                when_Fp16Ops_l295_1;
  wire                when_Fp16Ops_l297_1;
  wire                when_Fp16Ops_l289_1;
  wire                when_Fp16Ops_l291_1;
  wire                when_Fp16Ops_l280_1;
  wire                when_Fp16Ops_l284_1;
  wire       [23:0]   _zz_when_Fp16Ops_l334_4;
  wire       [23:0]   _zz_when_Fp16Ops_l334_5;
  wire                _zz_when_Fp16Ops_l334_6;
  wire                _zz_when_Fp16Ops_l334_7;
  wire       [7:0]    _zz_when_Fp16Ops_l323_6;
  wire       [7:0]    _zz_when_Fp16Ops_l323_7;
  wire       [25:0]   _zz_when_Fp16Ops_l342_3;
  reg        [25:0]   _zz_when_Fp16Ops_l342_4;
  wire                when_Fp16Ops_l323_1;
  wire                when_Fp16Ops_l334_1;
  reg        [26:0]   _zz_when_Fp16Ops_l342_5;
  wire                when_Fp16Ops_l342_1;
  wire       [47:0]   _zz_when_Fp16Ops_l372_11;
  wire       [31:0]   _zz_when_Fp16Ops_l372_12;
  wire       [15:0]   _zz_when_Fp16Ops_l372_13;
  wire                _zz_when_Fp16Ops_l372_14;
  wire       [15:0]   _zz_when_Fp16Ops_l90_231;
  wire       [7:0]    _zz_when_Fp16Ops_l90_232;
  wire                _zz_when_Fp16Ops_l90_233;
  wire       [7:0]    _zz_when_Fp16Ops_l90_234;
  wire       [3:0]    _zz_when_Fp16Ops_l90_235;
  wire                _zz_when_Fp16Ops_l90_236;
  wire       [3:0]    _zz_when_Fp16Ops_l90_237;
  reg        [2:0]    _zz_when_Fp16Ops_l372_15;
  wire                when_Fp16Ops_l90_32;
  wire                when_Fp16Ops_l92_32;
  wire                when_Fp16Ops_l94_32;
  wire                when_Fp16Ops_l96_32;
  wire       [3:0]    _zz_when_Fp16Ops_l372_16;
  wire       [4:0]    _zz_when_Fp16Ops_l372_17;
  wire       [15:0]   _zz_when_Fp16Ops_l90_238;
  wire       [7:0]    _zz_when_Fp16Ops_l90_239;
  wire                _zz_when_Fp16Ops_l372_18;
  wire       [7:0]    _zz_when_Fp16Ops_l90_240;
  wire       [3:0]    _zz_when_Fp16Ops_l90_241;
  wire                _zz_when_Fp16Ops_l90_242;
  wire       [3:0]    _zz_when_Fp16Ops_l90_243;
  reg        [2:0]    _zz_when_Fp16Ops_l372_19;
  wire                when_Fp16Ops_l90_33;
  wire                when_Fp16Ops_l92_33;
  wire                when_Fp16Ops_l94_33;
  wire                when_Fp16Ops_l96_33;
  wire       [3:0]    _zz_when_Fp16Ops_l372_20;
  wire       [5:0]    _zz_when_Fp16Ops_l372_21;
  reg        [26:0]   _zz_when_Fp16Ops_l389_2;
  wire                when_Fp16Ops_l372_1;
  wire                when_Fp16Ops_l374_1;
  wire       [23:0]   _zz_when_Fp16Ops_l389_3;
  wire                when_Fp16Ops_l389_1;
  wire       [9:0]    _zz_when_Fp16Ops_l395_1;
  reg        [22:0]   _zz_accum_fp_1_1;
  wire                when_Fp16Ops_l395_1;
  wire                when_Fp16Ops_l397_1;
  wire                when_Fp16Ops_l283_1;
  wire                when_Fp16Ops_l293_1;
  wire                when_MacArrayV2_l264_2;
  wire       [15:0]   _zz_when_Fp16Ops_l230_54;
  reg        [31:0]   _zz_when_Fp16Ops_l546_100;
  wire                _zz_when_Fp16Ops_l546_101;
  wire       [4:0]    _zz_when_Fp16Ops_l230_55;
  wire       [9:0]    _zz_when_Fp16Ops_l231_22;
  wire                when_Fp16Ops_l230_22;
  wire                when_Fp16Ops_l231_22;
  wire       [15:0]   _zz_when_Fp16Ops_l90_244;
  wire       [7:0]    _zz_when_Fp16Ops_l90_245;
  wire                _zz_when_Fp16Ops_l90_246;
  wire       [7:0]    _zz_when_Fp16Ops_l90_247;
  wire       [3:0]    _zz_when_Fp16Ops_l90_248;
  wire                _zz_when_Fp16Ops_l90_249;
  wire       [3:0]    _zz_when_Fp16Ops_l90_250;
  reg        [2:0]    _zz_when_Fp16Ops_l546_102;
  wire                when_Fp16Ops_l90_34;
  wire                when_Fp16Ops_l92_34;
  wire                when_Fp16Ops_l94_34;
  wire                when_Fp16Ops_l96_34;
  wire       [3:0]    _zz_when_Fp16Ops_l546_103;
  wire       [4:0]    _zz_when_Fp16Ops_l546_104;
  wire                when_Fp16Ops_l243_22;
  reg        [31:0]   _zz_when_Fp16Ops_l546_105;
  wire                _zz_when_Fp16Ops_l546_106;
  wire       [4:0]    _zz_when_Fp16Ops_l230_56;
  wire       [9:0]    _zz_when_Fp16Ops_l231_23;
  wire                when_Fp16Ops_l230_23;
  wire                when_Fp16Ops_l231_23;
  wire       [15:0]   _zz_when_Fp16Ops_l90_251;
  wire       [7:0]    _zz_when_Fp16Ops_l90_252;
  wire                _zz_when_Fp16Ops_l90_253;
  wire       [7:0]    _zz_when_Fp16Ops_l90_254;
  wire       [3:0]    _zz_when_Fp16Ops_l90_255;
  wire                _zz_when_Fp16Ops_l90_256;
  wire       [3:0]    _zz_when_Fp16Ops_l90_257;
  reg        [2:0]    _zz_when_Fp16Ops_l546_107;
  wire                when_Fp16Ops_l90_35;
  wire                when_Fp16Ops_l92_35;
  wire                when_Fp16Ops_l94_35;
  wire                when_Fp16Ops_l96_35;
  wire       [3:0]    _zz_when_Fp16Ops_l546_108;
  wire       [4:0]    _zz_when_Fp16Ops_l546_109;
  wire                when_Fp16Ops_l243_23;
  reg        [31:0]   _zz_when_Fp16Ops_l496_30;
  wire                _zz_when_Fp16Ops_l496_31;
  wire                when_Fp16Ops_l546_10;
  wire       [47:0]   _zz_when_Fp16Ops_l568_10;
  wire                when_Fp16Ops_l568_10;
  reg        [22:0]   _zz_when_Fp16Ops_l581_30;
  reg                 _zz_when_Fp16Ops_l581_31;
  wire       [23:0]   _zz_when_Fp16Ops_l581_32;
  wire                when_Fp16Ops_l581_10;
  wire       [9:0]    _zz_when_Fp16Ops_l584_10;
  reg        [22:0]   _zz_when_Fp16Ops_l496_32;
  wire                when_Fp16Ops_l584_10;
  wire                when_Fp16Ops_l586_10;
  wire                when_Fp16Ops_l548_10;
  wire                when_Fp16Ops_l550_10;
  wire                when_Fp16Ops_l552_10;
  reg        [15:0]   _zz_when_Fp16Ops_l230_57;
  wire                _zz_when_Fp16Ops_l230_58;
  wire       [23:0]   _zz_when_Fp16Ops_l499_48;
  wire       [9:0]    _zz_when_Fp16Ops_l473_10;
  wire                when_Fp16Ops_l473_10;
  wire                when_Fp16Ops_l461_10;
  wire                when_Fp16Ops_l467_10;
  wire       [31:0]   _zz_when_Fp16Ops_l499_49;
  wire       [4:0]    _zz_when_Fp16Ops_l499_50;
  wire       [31:0]   _zz_when_Fp16Ops_l499_51;
  reg        [9:0]    _zz_when_Fp16Ops_l499_52;
  reg                 _zz_when_Fp16Ops_l499_53;
  reg                 _zz_when_Fp16Ops_l499_54;
  reg                 _zz_when_Fp16Ops_l499_55;
  reg        [9:0]    _zz_when_Fp16Ops_l499_56;
  wire       [10:0]   _zz_when_Fp16Ops_l499_57;
  wire                _zz_when_Fp16Ops_l499_58;
  wire       [9:0]    _zz_when_Fp16Ops_l499_59;
  wire       [9:0]    _zz_when_Fp16Ops_l230_59;
  wire                when_Fp16Ops_l496_10;
  wire                when_Fp16Ops_l497_10;
  wire                when_Fp16Ops_l498_10;
  wire                when_Fp16Ops_l499_10;
  wire                when_Fp16Ops_l500_10;
  wire                when_Fp16Ops_l501_10;
  reg        [31:0]   _zz_when_Fp16Ops_l297_10;
  wire                _zz_when_Fp16Ops_l297_11;
  wire       [4:0]    _zz_when_Fp16Ops_l230_60;
  wire       [9:0]    _zz_when_Fp16Ops_l231_24;
  wire                when_Fp16Ops_l230_24;
  wire                when_Fp16Ops_l231_24;
  wire       [15:0]   _zz_when_Fp16Ops_l90_258;
  wire       [7:0]    _zz_when_Fp16Ops_l90_259;
  wire                _zz_when_Fp16Ops_l90_260;
  wire       [7:0]    _zz_when_Fp16Ops_l90_261;
  wire       [3:0]    _zz_when_Fp16Ops_l90_262;
  wire                _zz_when_Fp16Ops_l90_263;
  wire       [3:0]    _zz_when_Fp16Ops_l90_264;
  reg        [2:0]    _zz_when_Fp16Ops_l297_12;
  wire                when_Fp16Ops_l90_36;
  wire                when_Fp16Ops_l92_36;
  wire                when_Fp16Ops_l94_36;
  wire                when_Fp16Ops_l96_36;
  wire       [3:0]    _zz_when_Fp16Ops_l297_13;
  wire       [4:0]    _zz_when_Fp16Ops_l297_14;
  wire                when_Fp16Ops_l243_24;
  reg        [31:0]   _zz_accum_fp_2;
  wire                _zz_when_Fp16Ops_l284_4;
  wire                _zz_when_Fp16Ops_l284_5;
  wire       [7:0]    _zz_when_Fp16Ops_l323_8;
  wire       [7:0]    _zz_when_Fp16Ops_l323_9;
  wire                when_Fp16Ops_l295_2;
  wire                when_Fp16Ops_l297_2;
  wire                when_Fp16Ops_l289_2;
  wire                when_Fp16Ops_l291_2;
  wire                when_Fp16Ops_l280_2;
  wire                when_Fp16Ops_l284_2;
  wire       [23:0]   _zz_when_Fp16Ops_l334_8;
  wire       [23:0]   _zz_when_Fp16Ops_l334_9;
  wire                _zz_when_Fp16Ops_l334_10;
  wire                _zz_when_Fp16Ops_l334_11;
  wire       [7:0]    _zz_when_Fp16Ops_l323_10;
  wire       [7:0]    _zz_when_Fp16Ops_l323_11;
  wire       [25:0]   _zz_when_Fp16Ops_l342_6;
  reg        [25:0]   _zz_when_Fp16Ops_l342_7;
  wire                when_Fp16Ops_l323_2;
  wire                when_Fp16Ops_l334_2;
  reg        [26:0]   _zz_when_Fp16Ops_l342_8;
  wire                when_Fp16Ops_l342_2;
  wire       [47:0]   _zz_when_Fp16Ops_l372_22;
  wire       [31:0]   _zz_when_Fp16Ops_l372_23;
  wire       [15:0]   _zz_when_Fp16Ops_l372_24;
  wire                _zz_when_Fp16Ops_l372_25;
  wire       [15:0]   _zz_when_Fp16Ops_l90_265;
  wire       [7:0]    _zz_when_Fp16Ops_l90_266;
  wire                _zz_when_Fp16Ops_l90_267;
  wire       [7:0]    _zz_when_Fp16Ops_l90_268;
  wire       [3:0]    _zz_when_Fp16Ops_l90_269;
  wire                _zz_when_Fp16Ops_l90_270;
  wire       [3:0]    _zz_when_Fp16Ops_l90_271;
  reg        [2:0]    _zz_when_Fp16Ops_l372_26;
  wire                when_Fp16Ops_l90_37;
  wire                when_Fp16Ops_l92_37;
  wire                when_Fp16Ops_l94_37;
  wire                when_Fp16Ops_l96_37;
  wire       [3:0]    _zz_when_Fp16Ops_l372_27;
  wire       [4:0]    _zz_when_Fp16Ops_l372_28;
  wire       [15:0]   _zz_when_Fp16Ops_l90_272;
  wire       [7:0]    _zz_when_Fp16Ops_l90_273;
  wire                _zz_when_Fp16Ops_l372_29;
  wire       [7:0]    _zz_when_Fp16Ops_l90_274;
  wire       [3:0]    _zz_when_Fp16Ops_l90_275;
  wire                _zz_when_Fp16Ops_l90_276;
  wire       [3:0]    _zz_when_Fp16Ops_l90_277;
  reg        [2:0]    _zz_when_Fp16Ops_l372_30;
  wire                when_Fp16Ops_l90_38;
  wire                when_Fp16Ops_l92_38;
  wire                when_Fp16Ops_l94_38;
  wire                when_Fp16Ops_l96_38;
  wire       [3:0]    _zz_when_Fp16Ops_l372_31;
  wire       [5:0]    _zz_when_Fp16Ops_l372_32;
  reg        [26:0]   _zz_when_Fp16Ops_l389_4;
  wire                when_Fp16Ops_l372_2;
  wire                when_Fp16Ops_l374_2;
  wire       [23:0]   _zz_when_Fp16Ops_l389_5;
  wire                when_Fp16Ops_l389_2;
  wire       [9:0]    _zz_when_Fp16Ops_l395_2;
  reg        [22:0]   _zz_accum_fp_2_1;
  wire                when_Fp16Ops_l395_2;
  wire                when_Fp16Ops_l397_2;
  wire                when_Fp16Ops_l283_2;
  wire                when_Fp16Ops_l293_2;
  wire                when_MacArrayV2_l264_3;
  wire       [15:0]   _zz_when_Fp16Ops_l230_61;
  reg        [31:0]   _zz_when_Fp16Ops_l546_110;
  wire                _zz_when_Fp16Ops_l546_111;
  wire       [4:0]    _zz_when_Fp16Ops_l230_62;
  wire       [9:0]    _zz_when_Fp16Ops_l231_25;
  wire                when_Fp16Ops_l230_25;
  wire                when_Fp16Ops_l231_25;
  wire       [15:0]   _zz_when_Fp16Ops_l90_278;
  wire       [7:0]    _zz_when_Fp16Ops_l90_279;
  wire                _zz_when_Fp16Ops_l90_280;
  wire       [7:0]    _zz_when_Fp16Ops_l90_281;
  wire       [3:0]    _zz_when_Fp16Ops_l90_282;
  wire                _zz_when_Fp16Ops_l90_283;
  wire       [3:0]    _zz_when_Fp16Ops_l90_284;
  reg        [2:0]    _zz_when_Fp16Ops_l546_112;
  wire                when_Fp16Ops_l90_39;
  wire                when_Fp16Ops_l92_39;
  wire                when_Fp16Ops_l94_39;
  wire                when_Fp16Ops_l96_39;
  wire       [3:0]    _zz_when_Fp16Ops_l546_113;
  wire       [4:0]    _zz_when_Fp16Ops_l546_114;
  wire                when_Fp16Ops_l243_25;
  reg        [31:0]   _zz_when_Fp16Ops_l546_115;
  wire                _zz_when_Fp16Ops_l546_116;
  wire       [4:0]    _zz_when_Fp16Ops_l230_63;
  wire       [9:0]    _zz_when_Fp16Ops_l231_26;
  wire                when_Fp16Ops_l230_26;
  wire                when_Fp16Ops_l231_26;
  wire       [15:0]   _zz_when_Fp16Ops_l90_285;
  wire       [7:0]    _zz_when_Fp16Ops_l90_286;
  wire                _zz_when_Fp16Ops_l90_287;
  wire       [7:0]    _zz_when_Fp16Ops_l90_288;
  wire       [3:0]    _zz_when_Fp16Ops_l90_289;
  wire                _zz_when_Fp16Ops_l90_290;
  wire       [3:0]    _zz_when_Fp16Ops_l90_291;
  reg        [2:0]    _zz_when_Fp16Ops_l546_117;
  wire                when_Fp16Ops_l90_40;
  wire                when_Fp16Ops_l92_40;
  wire                when_Fp16Ops_l94_40;
  wire                when_Fp16Ops_l96_40;
  wire       [3:0]    _zz_when_Fp16Ops_l546_118;
  wire       [4:0]    _zz_when_Fp16Ops_l546_119;
  wire                when_Fp16Ops_l243_26;
  reg        [31:0]   _zz_when_Fp16Ops_l496_33;
  wire                _zz_when_Fp16Ops_l496_34;
  wire                when_Fp16Ops_l546_11;
  wire       [47:0]   _zz_when_Fp16Ops_l568_11;
  wire                when_Fp16Ops_l568_11;
  reg        [22:0]   _zz_when_Fp16Ops_l581_33;
  reg                 _zz_when_Fp16Ops_l581_34;
  wire       [23:0]   _zz_when_Fp16Ops_l581_35;
  wire                when_Fp16Ops_l581_11;
  wire       [9:0]    _zz_when_Fp16Ops_l584_11;
  reg        [22:0]   _zz_when_Fp16Ops_l496_35;
  wire                when_Fp16Ops_l584_11;
  wire                when_Fp16Ops_l586_11;
  wire                when_Fp16Ops_l548_11;
  wire                when_Fp16Ops_l550_11;
  wire                when_Fp16Ops_l552_11;
  reg        [15:0]   _zz_when_Fp16Ops_l230_64;
  wire                _zz_when_Fp16Ops_l230_65;
  wire       [23:0]   _zz_when_Fp16Ops_l499_60;
  wire       [9:0]    _zz_when_Fp16Ops_l473_11;
  wire                when_Fp16Ops_l473_11;
  wire                when_Fp16Ops_l461_11;
  wire                when_Fp16Ops_l467_11;
  wire       [31:0]   _zz_when_Fp16Ops_l499_61;
  wire       [4:0]    _zz_when_Fp16Ops_l499_62;
  wire       [31:0]   _zz_when_Fp16Ops_l499_63;
  reg        [9:0]    _zz_when_Fp16Ops_l499_64;
  reg                 _zz_when_Fp16Ops_l499_65;
  reg                 _zz_when_Fp16Ops_l499_66;
  reg                 _zz_when_Fp16Ops_l499_67;
  reg        [9:0]    _zz_when_Fp16Ops_l499_68;
  wire       [10:0]   _zz_when_Fp16Ops_l499_69;
  wire                _zz_when_Fp16Ops_l499_70;
  wire       [9:0]    _zz_when_Fp16Ops_l499_71;
  wire       [9:0]    _zz_when_Fp16Ops_l230_66;
  wire                when_Fp16Ops_l496_11;
  wire                when_Fp16Ops_l497_11;
  wire                when_Fp16Ops_l498_11;
  wire                when_Fp16Ops_l499_11;
  wire                when_Fp16Ops_l500_11;
  wire                when_Fp16Ops_l501_11;
  reg        [31:0]   _zz_when_Fp16Ops_l297_15;
  wire                _zz_when_Fp16Ops_l297_16;
  wire       [4:0]    _zz_when_Fp16Ops_l230_67;
  wire       [9:0]    _zz_when_Fp16Ops_l231_27;
  wire                when_Fp16Ops_l230_27;
  wire                when_Fp16Ops_l231_27;
  wire       [15:0]   _zz_when_Fp16Ops_l90_292;
  wire       [7:0]    _zz_when_Fp16Ops_l90_293;
  wire                _zz_when_Fp16Ops_l90_294;
  wire       [7:0]    _zz_when_Fp16Ops_l90_295;
  wire       [3:0]    _zz_when_Fp16Ops_l90_296;
  wire                _zz_when_Fp16Ops_l90_297;
  wire       [3:0]    _zz_when_Fp16Ops_l90_298;
  reg        [2:0]    _zz_when_Fp16Ops_l297_17;
  wire                when_Fp16Ops_l90_41;
  wire                when_Fp16Ops_l92_41;
  wire                when_Fp16Ops_l94_41;
  wire                when_Fp16Ops_l96_41;
  wire       [3:0]    _zz_when_Fp16Ops_l297_18;
  wire       [4:0]    _zz_when_Fp16Ops_l297_19;
  wire                when_Fp16Ops_l243_27;
  reg        [31:0]   _zz_accum_fp_3;
  wire                _zz_when_Fp16Ops_l284_6;
  wire                _zz_when_Fp16Ops_l284_7;
  wire       [7:0]    _zz_when_Fp16Ops_l323_12;
  wire       [7:0]    _zz_when_Fp16Ops_l323_13;
  wire                when_Fp16Ops_l295_3;
  wire                when_Fp16Ops_l297_3;
  wire                when_Fp16Ops_l289_3;
  wire                when_Fp16Ops_l291_3;
  wire                when_Fp16Ops_l280_3;
  wire                when_Fp16Ops_l284_3;
  wire       [23:0]   _zz_when_Fp16Ops_l334_12;
  wire       [23:0]   _zz_when_Fp16Ops_l334_13;
  wire                _zz_when_Fp16Ops_l334_14;
  wire                _zz_when_Fp16Ops_l334_15;
  wire       [7:0]    _zz_when_Fp16Ops_l323_14;
  wire       [7:0]    _zz_when_Fp16Ops_l323_15;
  wire       [25:0]   _zz_when_Fp16Ops_l342_9;
  reg        [25:0]   _zz_when_Fp16Ops_l342_10;
  wire                when_Fp16Ops_l323_3;
  wire                when_Fp16Ops_l334_3;
  reg        [26:0]   _zz_when_Fp16Ops_l342_11;
  wire                when_Fp16Ops_l342_3;
  wire       [47:0]   _zz_when_Fp16Ops_l372_33;
  wire       [31:0]   _zz_when_Fp16Ops_l372_34;
  wire       [15:0]   _zz_when_Fp16Ops_l372_35;
  wire                _zz_when_Fp16Ops_l372_36;
  wire       [15:0]   _zz_when_Fp16Ops_l90_299;
  wire       [7:0]    _zz_when_Fp16Ops_l90_300;
  wire                _zz_when_Fp16Ops_l90_301;
  wire       [7:0]    _zz_when_Fp16Ops_l90_302;
  wire       [3:0]    _zz_when_Fp16Ops_l90_303;
  wire                _zz_when_Fp16Ops_l90_304;
  wire       [3:0]    _zz_when_Fp16Ops_l90_305;
  reg        [2:0]    _zz_when_Fp16Ops_l372_37;
  wire                when_Fp16Ops_l90_42;
  wire                when_Fp16Ops_l92_42;
  wire                when_Fp16Ops_l94_42;
  wire                when_Fp16Ops_l96_42;
  wire       [3:0]    _zz_when_Fp16Ops_l372_38;
  wire       [4:0]    _zz_when_Fp16Ops_l372_39;
  wire       [15:0]   _zz_when_Fp16Ops_l90_306;
  wire       [7:0]    _zz_when_Fp16Ops_l90_307;
  wire                _zz_when_Fp16Ops_l372_40;
  wire       [7:0]    _zz_when_Fp16Ops_l90_308;
  wire       [3:0]    _zz_when_Fp16Ops_l90_309;
  wire                _zz_when_Fp16Ops_l90_310;
  wire       [3:0]    _zz_when_Fp16Ops_l90_311;
  reg        [2:0]    _zz_when_Fp16Ops_l372_41;
  wire                when_Fp16Ops_l90_43;
  wire                when_Fp16Ops_l92_43;
  wire                when_Fp16Ops_l94_43;
  wire                when_Fp16Ops_l96_43;
  wire       [3:0]    _zz_when_Fp16Ops_l372_42;
  wire       [5:0]    _zz_when_Fp16Ops_l372_43;
  reg        [26:0]   _zz_when_Fp16Ops_l389_6;
  wire                when_Fp16Ops_l372_3;
  wire                when_Fp16Ops_l374_3;
  wire       [23:0]   _zz_when_Fp16Ops_l389_7;
  wire                when_Fp16Ops_l389_3;
  wire       [9:0]    _zz_when_Fp16Ops_l395_3;
  reg        [22:0]   _zz_accum_fp_3_1;
  wire                when_Fp16Ops_l395_3;
  wire                when_Fp16Ops_l397_3;
  wire                when_Fp16Ops_l283_3;
  wire                when_Fp16Ops_l293_3;
  wire                when_MacArrayV2_l264_4;
  wire       [15:0]   _zz_when_Fp16Ops_l230_68;
  reg        [31:0]   _zz_when_Fp16Ops_l546_120;
  wire                _zz_when_Fp16Ops_l546_121;
  wire       [4:0]    _zz_when_Fp16Ops_l230_69;
  wire       [9:0]    _zz_when_Fp16Ops_l231_28;
  wire                when_Fp16Ops_l230_28;
  wire                when_Fp16Ops_l231_28;
  wire       [15:0]   _zz_when_Fp16Ops_l90_312;
  wire       [7:0]    _zz_when_Fp16Ops_l90_313;
  wire                _zz_when_Fp16Ops_l90_314;
  wire       [7:0]    _zz_when_Fp16Ops_l90_315;
  wire       [3:0]    _zz_when_Fp16Ops_l90_316;
  wire                _zz_when_Fp16Ops_l90_317;
  wire       [3:0]    _zz_when_Fp16Ops_l90_318;
  reg        [2:0]    _zz_when_Fp16Ops_l546_122;
  wire                when_Fp16Ops_l90_44;
  wire                when_Fp16Ops_l92_44;
  wire                when_Fp16Ops_l94_44;
  wire                when_Fp16Ops_l96_44;
  wire       [3:0]    _zz_when_Fp16Ops_l546_123;
  wire       [4:0]    _zz_when_Fp16Ops_l546_124;
  wire                when_Fp16Ops_l243_28;
  reg        [31:0]   _zz_when_Fp16Ops_l546_125;
  wire                _zz_when_Fp16Ops_l546_126;
  wire       [4:0]    _zz_when_Fp16Ops_l230_70;
  wire       [9:0]    _zz_when_Fp16Ops_l231_29;
  wire                when_Fp16Ops_l230_29;
  wire                when_Fp16Ops_l231_29;
  wire       [15:0]   _zz_when_Fp16Ops_l90_319;
  wire       [7:0]    _zz_when_Fp16Ops_l90_320;
  wire                _zz_when_Fp16Ops_l90_321;
  wire       [7:0]    _zz_when_Fp16Ops_l90_322;
  wire       [3:0]    _zz_when_Fp16Ops_l90_323;
  wire                _zz_when_Fp16Ops_l90_324;
  wire       [3:0]    _zz_when_Fp16Ops_l90_325;
  reg        [2:0]    _zz_when_Fp16Ops_l546_127;
  wire                when_Fp16Ops_l90_45;
  wire                when_Fp16Ops_l92_45;
  wire                when_Fp16Ops_l94_45;
  wire                when_Fp16Ops_l96_45;
  wire       [3:0]    _zz_when_Fp16Ops_l546_128;
  wire       [4:0]    _zz_when_Fp16Ops_l546_129;
  wire                when_Fp16Ops_l243_29;
  reg        [31:0]   _zz_when_Fp16Ops_l496_36;
  wire                _zz_when_Fp16Ops_l496_37;
  wire                when_Fp16Ops_l546_12;
  wire       [47:0]   _zz_when_Fp16Ops_l568_12;
  wire                when_Fp16Ops_l568_12;
  reg        [22:0]   _zz_when_Fp16Ops_l581_36;
  reg                 _zz_when_Fp16Ops_l581_37;
  wire       [23:0]   _zz_when_Fp16Ops_l581_38;
  wire                when_Fp16Ops_l581_12;
  wire       [9:0]    _zz_when_Fp16Ops_l584_12;
  reg        [22:0]   _zz_when_Fp16Ops_l496_38;
  wire                when_Fp16Ops_l584_12;
  wire                when_Fp16Ops_l586_12;
  wire                when_Fp16Ops_l548_12;
  wire                when_Fp16Ops_l550_12;
  wire                when_Fp16Ops_l552_12;
  reg        [15:0]   _zz_when_Fp16Ops_l230_71;
  wire                _zz_when_Fp16Ops_l230_72;
  wire       [23:0]   _zz_when_Fp16Ops_l499_72;
  wire       [9:0]    _zz_when_Fp16Ops_l473_12;
  wire                when_Fp16Ops_l473_12;
  wire                when_Fp16Ops_l461_12;
  wire                when_Fp16Ops_l467_12;
  wire       [31:0]   _zz_when_Fp16Ops_l499_73;
  wire       [4:0]    _zz_when_Fp16Ops_l499_74;
  wire       [31:0]   _zz_when_Fp16Ops_l499_75;
  reg        [9:0]    _zz_when_Fp16Ops_l499_76;
  reg                 _zz_when_Fp16Ops_l499_77;
  reg                 _zz_when_Fp16Ops_l499_78;
  reg                 _zz_when_Fp16Ops_l499_79;
  reg        [9:0]    _zz_when_Fp16Ops_l499_80;
  wire       [10:0]   _zz_when_Fp16Ops_l499_81;
  wire                _zz_when_Fp16Ops_l499_82;
  wire       [9:0]    _zz_when_Fp16Ops_l499_83;
  wire       [9:0]    _zz_when_Fp16Ops_l230_73;
  wire                when_Fp16Ops_l496_12;
  wire                when_Fp16Ops_l497_12;
  wire                when_Fp16Ops_l498_12;
  wire                when_Fp16Ops_l499_12;
  wire                when_Fp16Ops_l500_12;
  wire                when_Fp16Ops_l501_12;
  reg        [31:0]   _zz_when_Fp16Ops_l297_20;
  wire                _zz_when_Fp16Ops_l297_21;
  wire       [4:0]    _zz_when_Fp16Ops_l230_74;
  wire       [9:0]    _zz_when_Fp16Ops_l231_30;
  wire                when_Fp16Ops_l230_30;
  wire                when_Fp16Ops_l231_30;
  wire       [15:0]   _zz_when_Fp16Ops_l90_326;
  wire       [7:0]    _zz_when_Fp16Ops_l90_327;
  wire                _zz_when_Fp16Ops_l90_328;
  wire       [7:0]    _zz_when_Fp16Ops_l90_329;
  wire       [3:0]    _zz_when_Fp16Ops_l90_330;
  wire                _zz_when_Fp16Ops_l90_331;
  wire       [3:0]    _zz_when_Fp16Ops_l90_332;
  reg        [2:0]    _zz_when_Fp16Ops_l297_22;
  wire                when_Fp16Ops_l90_46;
  wire                when_Fp16Ops_l92_46;
  wire                when_Fp16Ops_l94_46;
  wire                when_Fp16Ops_l96_46;
  wire       [3:0]    _zz_when_Fp16Ops_l297_23;
  wire       [4:0]    _zz_when_Fp16Ops_l297_24;
  wire                when_Fp16Ops_l243_30;
  reg        [31:0]   _zz_accum_fp_4;
  wire                _zz_when_Fp16Ops_l284_8;
  wire                _zz_when_Fp16Ops_l284_9;
  wire       [7:0]    _zz_when_Fp16Ops_l323_16;
  wire       [7:0]    _zz_when_Fp16Ops_l323_17;
  wire                when_Fp16Ops_l295_4;
  wire                when_Fp16Ops_l297_4;
  wire                when_Fp16Ops_l289_4;
  wire                when_Fp16Ops_l291_4;
  wire                when_Fp16Ops_l280_4;
  wire                when_Fp16Ops_l284_4;
  wire       [23:0]   _zz_when_Fp16Ops_l334_16;
  wire       [23:0]   _zz_when_Fp16Ops_l334_17;
  wire                _zz_when_Fp16Ops_l334_18;
  wire                _zz_when_Fp16Ops_l334_19;
  wire       [7:0]    _zz_when_Fp16Ops_l323_18;
  wire       [7:0]    _zz_when_Fp16Ops_l323_19;
  wire       [25:0]   _zz_when_Fp16Ops_l342_12;
  reg        [25:0]   _zz_when_Fp16Ops_l342_13;
  wire                when_Fp16Ops_l323_4;
  wire                when_Fp16Ops_l334_4;
  reg        [26:0]   _zz_when_Fp16Ops_l342_14;
  wire                when_Fp16Ops_l342_4;
  wire       [47:0]   _zz_when_Fp16Ops_l372_44;
  wire       [31:0]   _zz_when_Fp16Ops_l372_45;
  wire       [15:0]   _zz_when_Fp16Ops_l372_46;
  wire                _zz_when_Fp16Ops_l372_47;
  wire       [15:0]   _zz_when_Fp16Ops_l90_333;
  wire       [7:0]    _zz_when_Fp16Ops_l90_334;
  wire                _zz_when_Fp16Ops_l90_335;
  wire       [7:0]    _zz_when_Fp16Ops_l90_336;
  wire       [3:0]    _zz_when_Fp16Ops_l90_337;
  wire                _zz_when_Fp16Ops_l90_338;
  wire       [3:0]    _zz_when_Fp16Ops_l90_339;
  reg        [2:0]    _zz_when_Fp16Ops_l372_48;
  wire                when_Fp16Ops_l90_47;
  wire                when_Fp16Ops_l92_47;
  wire                when_Fp16Ops_l94_47;
  wire                when_Fp16Ops_l96_47;
  wire       [3:0]    _zz_when_Fp16Ops_l372_49;
  wire       [4:0]    _zz_when_Fp16Ops_l372_50;
  wire       [15:0]   _zz_when_Fp16Ops_l90_340;
  wire       [7:0]    _zz_when_Fp16Ops_l90_341;
  wire                _zz_when_Fp16Ops_l372_51;
  wire       [7:0]    _zz_when_Fp16Ops_l90_342;
  wire       [3:0]    _zz_when_Fp16Ops_l90_343;
  wire                _zz_when_Fp16Ops_l90_344;
  wire       [3:0]    _zz_when_Fp16Ops_l90_345;
  reg        [2:0]    _zz_when_Fp16Ops_l372_52;
  wire                when_Fp16Ops_l90_48;
  wire                when_Fp16Ops_l92_48;
  wire                when_Fp16Ops_l94_48;
  wire                when_Fp16Ops_l96_48;
  wire       [3:0]    _zz_when_Fp16Ops_l372_53;
  wire       [5:0]    _zz_when_Fp16Ops_l372_54;
  reg        [26:0]   _zz_when_Fp16Ops_l389_8;
  wire                when_Fp16Ops_l372_4;
  wire                when_Fp16Ops_l374_4;
  wire       [23:0]   _zz_when_Fp16Ops_l389_9;
  wire                when_Fp16Ops_l389_4;
  wire       [9:0]    _zz_when_Fp16Ops_l395_4;
  reg        [22:0]   _zz_accum_fp_4_1;
  wire                when_Fp16Ops_l395_4;
  wire                when_Fp16Ops_l397_4;
  wire                when_Fp16Ops_l283_4;
  wire                when_Fp16Ops_l293_4;
  wire                when_MacArrayV2_l264_5;
  wire       [15:0]   _zz_when_Fp16Ops_l230_75;
  reg        [31:0]   _zz_when_Fp16Ops_l546_130;
  wire                _zz_when_Fp16Ops_l546_131;
  wire       [4:0]    _zz_when_Fp16Ops_l230_76;
  wire       [9:0]    _zz_when_Fp16Ops_l231_31;
  wire                when_Fp16Ops_l230_31;
  wire                when_Fp16Ops_l231_31;
  wire       [15:0]   _zz_when_Fp16Ops_l90_346;
  wire       [7:0]    _zz_when_Fp16Ops_l90_347;
  wire                _zz_when_Fp16Ops_l90_348;
  wire       [7:0]    _zz_when_Fp16Ops_l90_349;
  wire       [3:0]    _zz_when_Fp16Ops_l90_350;
  wire                _zz_when_Fp16Ops_l90_351;
  wire       [3:0]    _zz_when_Fp16Ops_l90_352;
  reg        [2:0]    _zz_when_Fp16Ops_l546_132;
  wire                when_Fp16Ops_l90_49;
  wire                when_Fp16Ops_l92_49;
  wire                when_Fp16Ops_l94_49;
  wire                when_Fp16Ops_l96_49;
  wire       [3:0]    _zz_when_Fp16Ops_l546_133;
  wire       [4:0]    _zz_when_Fp16Ops_l546_134;
  wire                when_Fp16Ops_l243_31;
  reg        [31:0]   _zz_when_Fp16Ops_l546_135;
  wire                _zz_when_Fp16Ops_l546_136;
  wire       [4:0]    _zz_when_Fp16Ops_l230_77;
  wire       [9:0]    _zz_when_Fp16Ops_l231_32;
  wire                when_Fp16Ops_l230_32;
  wire                when_Fp16Ops_l231_32;
  wire       [15:0]   _zz_when_Fp16Ops_l90_353;
  wire       [7:0]    _zz_when_Fp16Ops_l90_354;
  wire                _zz_when_Fp16Ops_l90_355;
  wire       [7:0]    _zz_when_Fp16Ops_l90_356;
  wire       [3:0]    _zz_when_Fp16Ops_l90_357;
  wire                _zz_when_Fp16Ops_l90_358;
  wire       [3:0]    _zz_when_Fp16Ops_l90_359;
  reg        [2:0]    _zz_when_Fp16Ops_l546_137;
  wire                when_Fp16Ops_l90_50;
  wire                when_Fp16Ops_l92_50;
  wire                when_Fp16Ops_l94_50;
  wire                when_Fp16Ops_l96_50;
  wire       [3:0]    _zz_when_Fp16Ops_l546_138;
  wire       [4:0]    _zz_when_Fp16Ops_l546_139;
  wire                when_Fp16Ops_l243_32;
  reg        [31:0]   _zz_when_Fp16Ops_l496_39;
  wire                _zz_when_Fp16Ops_l496_40;
  wire                when_Fp16Ops_l546_13;
  wire       [47:0]   _zz_when_Fp16Ops_l568_13;
  wire                when_Fp16Ops_l568_13;
  reg        [22:0]   _zz_when_Fp16Ops_l581_39;
  reg                 _zz_when_Fp16Ops_l581_40;
  wire       [23:0]   _zz_when_Fp16Ops_l581_41;
  wire                when_Fp16Ops_l581_13;
  wire       [9:0]    _zz_when_Fp16Ops_l584_13;
  reg        [22:0]   _zz_when_Fp16Ops_l496_41;
  wire                when_Fp16Ops_l584_13;
  wire                when_Fp16Ops_l586_13;
  wire                when_Fp16Ops_l548_13;
  wire                when_Fp16Ops_l550_13;
  wire                when_Fp16Ops_l552_13;
  reg        [15:0]   _zz_when_Fp16Ops_l230_78;
  wire                _zz_when_Fp16Ops_l230_79;
  wire       [23:0]   _zz_when_Fp16Ops_l499_84;
  wire       [9:0]    _zz_when_Fp16Ops_l473_13;
  wire                when_Fp16Ops_l473_13;
  wire                when_Fp16Ops_l461_13;
  wire                when_Fp16Ops_l467_13;
  wire       [31:0]   _zz_when_Fp16Ops_l499_85;
  wire       [4:0]    _zz_when_Fp16Ops_l499_86;
  wire       [31:0]   _zz_when_Fp16Ops_l499_87;
  reg        [9:0]    _zz_when_Fp16Ops_l499_88;
  reg                 _zz_when_Fp16Ops_l499_89;
  reg                 _zz_when_Fp16Ops_l499_90;
  reg                 _zz_when_Fp16Ops_l499_91;
  reg        [9:0]    _zz_when_Fp16Ops_l499_92;
  wire       [10:0]   _zz_when_Fp16Ops_l499_93;
  wire                _zz_when_Fp16Ops_l499_94;
  wire       [9:0]    _zz_when_Fp16Ops_l499_95;
  wire       [9:0]    _zz_when_Fp16Ops_l230_80;
  wire                when_Fp16Ops_l496_13;
  wire                when_Fp16Ops_l497_13;
  wire                when_Fp16Ops_l498_13;
  wire                when_Fp16Ops_l499_13;
  wire                when_Fp16Ops_l500_13;
  wire                when_Fp16Ops_l501_13;
  reg        [31:0]   _zz_when_Fp16Ops_l297_25;
  wire                _zz_when_Fp16Ops_l297_26;
  wire       [4:0]    _zz_when_Fp16Ops_l230_81;
  wire       [9:0]    _zz_when_Fp16Ops_l231_33;
  wire                when_Fp16Ops_l230_33;
  wire                when_Fp16Ops_l231_33;
  wire       [15:0]   _zz_when_Fp16Ops_l90_360;
  wire       [7:0]    _zz_when_Fp16Ops_l90_361;
  wire                _zz_when_Fp16Ops_l90_362;
  wire       [7:0]    _zz_when_Fp16Ops_l90_363;
  wire       [3:0]    _zz_when_Fp16Ops_l90_364;
  wire                _zz_when_Fp16Ops_l90_365;
  wire       [3:0]    _zz_when_Fp16Ops_l90_366;
  reg        [2:0]    _zz_when_Fp16Ops_l297_27;
  wire                when_Fp16Ops_l90_51;
  wire                when_Fp16Ops_l92_51;
  wire                when_Fp16Ops_l94_51;
  wire                when_Fp16Ops_l96_51;
  wire       [3:0]    _zz_when_Fp16Ops_l297_28;
  wire       [4:0]    _zz_when_Fp16Ops_l297_29;
  wire                when_Fp16Ops_l243_33;
  reg        [31:0]   _zz_accum_fp_5;
  wire                _zz_when_Fp16Ops_l284_10;
  wire                _zz_when_Fp16Ops_l284_11;
  wire       [7:0]    _zz_when_Fp16Ops_l323_20;
  wire       [7:0]    _zz_when_Fp16Ops_l323_21;
  wire                when_Fp16Ops_l295_5;
  wire                when_Fp16Ops_l297_5;
  wire                when_Fp16Ops_l289_5;
  wire                when_Fp16Ops_l291_5;
  wire                when_Fp16Ops_l280_5;
  wire                when_Fp16Ops_l284_5;
  wire       [23:0]   _zz_when_Fp16Ops_l334_20;
  wire       [23:0]   _zz_when_Fp16Ops_l334_21;
  wire                _zz_when_Fp16Ops_l334_22;
  wire                _zz_when_Fp16Ops_l334_23;
  wire       [7:0]    _zz_when_Fp16Ops_l323_22;
  wire       [7:0]    _zz_when_Fp16Ops_l323_23;
  wire       [25:0]   _zz_when_Fp16Ops_l342_15;
  reg        [25:0]   _zz_when_Fp16Ops_l342_16;
  wire                when_Fp16Ops_l323_5;
  wire                when_Fp16Ops_l334_5;
  reg        [26:0]   _zz_when_Fp16Ops_l342_17;
  wire                when_Fp16Ops_l342_5;
  wire       [47:0]   _zz_when_Fp16Ops_l372_55;
  wire       [31:0]   _zz_when_Fp16Ops_l372_56;
  wire       [15:0]   _zz_when_Fp16Ops_l372_57;
  wire                _zz_when_Fp16Ops_l372_58;
  wire       [15:0]   _zz_when_Fp16Ops_l90_367;
  wire       [7:0]    _zz_when_Fp16Ops_l90_368;
  wire                _zz_when_Fp16Ops_l90_369;
  wire       [7:0]    _zz_when_Fp16Ops_l90_370;
  wire       [3:0]    _zz_when_Fp16Ops_l90_371;
  wire                _zz_when_Fp16Ops_l90_372;
  wire       [3:0]    _zz_when_Fp16Ops_l90_373;
  reg        [2:0]    _zz_when_Fp16Ops_l372_59;
  wire                when_Fp16Ops_l90_52;
  wire                when_Fp16Ops_l92_52;
  wire                when_Fp16Ops_l94_52;
  wire                when_Fp16Ops_l96_52;
  wire       [3:0]    _zz_when_Fp16Ops_l372_60;
  wire       [4:0]    _zz_when_Fp16Ops_l372_61;
  wire       [15:0]   _zz_when_Fp16Ops_l90_374;
  wire       [7:0]    _zz_when_Fp16Ops_l90_375;
  wire                _zz_when_Fp16Ops_l372_62;
  wire       [7:0]    _zz_when_Fp16Ops_l90_376;
  wire       [3:0]    _zz_when_Fp16Ops_l90_377;
  wire                _zz_when_Fp16Ops_l90_378;
  wire       [3:0]    _zz_when_Fp16Ops_l90_379;
  reg        [2:0]    _zz_when_Fp16Ops_l372_63;
  wire                when_Fp16Ops_l90_53;
  wire                when_Fp16Ops_l92_53;
  wire                when_Fp16Ops_l94_53;
  wire                when_Fp16Ops_l96_53;
  wire       [3:0]    _zz_when_Fp16Ops_l372_64;
  wire       [5:0]    _zz_when_Fp16Ops_l372_65;
  reg        [26:0]   _zz_when_Fp16Ops_l389_10;
  wire                when_Fp16Ops_l372_5;
  wire                when_Fp16Ops_l374_5;
  wire       [23:0]   _zz_when_Fp16Ops_l389_11;
  wire                when_Fp16Ops_l389_5;
  wire       [9:0]    _zz_when_Fp16Ops_l395_5;
  reg        [22:0]   _zz_accum_fp_5_1;
  wire                when_Fp16Ops_l395_5;
  wire                when_Fp16Ops_l397_5;
  wire                when_Fp16Ops_l283_5;
  wire                when_Fp16Ops_l293_5;
  wire                when_MacArrayV2_l264_6;
  wire       [15:0]   _zz_when_Fp16Ops_l230_82;
  reg        [31:0]   _zz_when_Fp16Ops_l546_140;
  wire                _zz_when_Fp16Ops_l546_141;
  wire       [4:0]    _zz_when_Fp16Ops_l230_83;
  wire       [9:0]    _zz_when_Fp16Ops_l231_34;
  wire                when_Fp16Ops_l230_34;
  wire                when_Fp16Ops_l231_34;
  wire       [15:0]   _zz_when_Fp16Ops_l90_380;
  wire       [7:0]    _zz_when_Fp16Ops_l90_381;
  wire                _zz_when_Fp16Ops_l90_382;
  wire       [7:0]    _zz_when_Fp16Ops_l90_383;
  wire       [3:0]    _zz_when_Fp16Ops_l90_384;
  wire                _zz_when_Fp16Ops_l90_385;
  wire       [3:0]    _zz_when_Fp16Ops_l90_386;
  reg        [2:0]    _zz_when_Fp16Ops_l546_142;
  wire                when_Fp16Ops_l90_54;
  wire                when_Fp16Ops_l92_54;
  wire                when_Fp16Ops_l94_54;
  wire                when_Fp16Ops_l96_54;
  wire       [3:0]    _zz_when_Fp16Ops_l546_143;
  wire       [4:0]    _zz_when_Fp16Ops_l546_144;
  wire                when_Fp16Ops_l243_34;
  reg        [31:0]   _zz_when_Fp16Ops_l546_145;
  wire                _zz_when_Fp16Ops_l546_146;
  wire       [4:0]    _zz_when_Fp16Ops_l230_84;
  wire       [9:0]    _zz_when_Fp16Ops_l231_35;
  wire                when_Fp16Ops_l230_35;
  wire                when_Fp16Ops_l231_35;
  wire       [15:0]   _zz_when_Fp16Ops_l90_387;
  wire       [7:0]    _zz_when_Fp16Ops_l90_388;
  wire                _zz_when_Fp16Ops_l90_389;
  wire       [7:0]    _zz_when_Fp16Ops_l90_390;
  wire       [3:0]    _zz_when_Fp16Ops_l90_391;
  wire                _zz_when_Fp16Ops_l90_392;
  wire       [3:0]    _zz_when_Fp16Ops_l90_393;
  reg        [2:0]    _zz_when_Fp16Ops_l546_147;
  wire                when_Fp16Ops_l90_55;
  wire                when_Fp16Ops_l92_55;
  wire                when_Fp16Ops_l94_55;
  wire                when_Fp16Ops_l96_55;
  wire       [3:0]    _zz_when_Fp16Ops_l546_148;
  wire       [4:0]    _zz_when_Fp16Ops_l546_149;
  wire                when_Fp16Ops_l243_35;
  reg        [31:0]   _zz_when_Fp16Ops_l496_42;
  wire                _zz_when_Fp16Ops_l496_43;
  wire                when_Fp16Ops_l546_14;
  wire       [47:0]   _zz_when_Fp16Ops_l568_14;
  wire                when_Fp16Ops_l568_14;
  reg        [22:0]   _zz_when_Fp16Ops_l581_42;
  reg                 _zz_when_Fp16Ops_l581_43;
  wire       [23:0]   _zz_when_Fp16Ops_l581_44;
  wire                when_Fp16Ops_l581_14;
  wire       [9:0]    _zz_when_Fp16Ops_l584_14;
  reg        [22:0]   _zz_when_Fp16Ops_l496_44;
  wire                when_Fp16Ops_l584_14;
  wire                when_Fp16Ops_l586_14;
  wire                when_Fp16Ops_l548_14;
  wire                when_Fp16Ops_l550_14;
  wire                when_Fp16Ops_l552_14;
  reg        [15:0]   _zz_when_Fp16Ops_l230_85;
  wire                _zz_when_Fp16Ops_l230_86;
  wire       [23:0]   _zz_when_Fp16Ops_l499_96;
  wire       [9:0]    _zz_when_Fp16Ops_l473_14;
  wire                when_Fp16Ops_l473_14;
  wire                when_Fp16Ops_l461_14;
  wire                when_Fp16Ops_l467_14;
  wire       [31:0]   _zz_when_Fp16Ops_l499_97;
  wire       [4:0]    _zz_when_Fp16Ops_l499_98;
  wire       [31:0]   _zz_when_Fp16Ops_l499_99;
  reg        [9:0]    _zz_when_Fp16Ops_l499_100;
  reg                 _zz_when_Fp16Ops_l499_101;
  reg                 _zz_when_Fp16Ops_l499_102;
  reg                 _zz_when_Fp16Ops_l499_103;
  reg        [9:0]    _zz_when_Fp16Ops_l499_104;
  wire       [10:0]   _zz_when_Fp16Ops_l499_105;
  wire                _zz_when_Fp16Ops_l499_106;
  wire       [9:0]    _zz_when_Fp16Ops_l499_107;
  wire       [9:0]    _zz_when_Fp16Ops_l230_87;
  wire                when_Fp16Ops_l496_14;
  wire                when_Fp16Ops_l497_14;
  wire                when_Fp16Ops_l498_14;
  wire                when_Fp16Ops_l499_14;
  wire                when_Fp16Ops_l500_14;
  wire                when_Fp16Ops_l501_14;
  reg        [31:0]   _zz_when_Fp16Ops_l297_30;
  wire                _zz_when_Fp16Ops_l297_31;
  wire       [4:0]    _zz_when_Fp16Ops_l230_88;
  wire       [9:0]    _zz_when_Fp16Ops_l231_36;
  wire                when_Fp16Ops_l230_36;
  wire                when_Fp16Ops_l231_36;
  wire       [15:0]   _zz_when_Fp16Ops_l90_394;
  wire       [7:0]    _zz_when_Fp16Ops_l90_395;
  wire                _zz_when_Fp16Ops_l90_396;
  wire       [7:0]    _zz_when_Fp16Ops_l90_397;
  wire       [3:0]    _zz_when_Fp16Ops_l90_398;
  wire                _zz_when_Fp16Ops_l90_399;
  wire       [3:0]    _zz_when_Fp16Ops_l90_400;
  reg        [2:0]    _zz_when_Fp16Ops_l297_32;
  wire                when_Fp16Ops_l90_56;
  wire                when_Fp16Ops_l92_56;
  wire                when_Fp16Ops_l94_56;
  wire                when_Fp16Ops_l96_56;
  wire       [3:0]    _zz_when_Fp16Ops_l297_33;
  wire       [4:0]    _zz_when_Fp16Ops_l297_34;
  wire                when_Fp16Ops_l243_36;
  reg        [31:0]   _zz_accum_fp_6;
  wire                _zz_when_Fp16Ops_l284_12;
  wire                _zz_when_Fp16Ops_l284_13;
  wire       [7:0]    _zz_when_Fp16Ops_l323_24;
  wire       [7:0]    _zz_when_Fp16Ops_l323_25;
  wire                when_Fp16Ops_l295_6;
  wire                when_Fp16Ops_l297_6;
  wire                when_Fp16Ops_l289_6;
  wire                when_Fp16Ops_l291_6;
  wire                when_Fp16Ops_l280_6;
  wire                when_Fp16Ops_l284_6;
  wire       [23:0]   _zz_when_Fp16Ops_l334_24;
  wire       [23:0]   _zz_when_Fp16Ops_l334_25;
  wire                _zz_when_Fp16Ops_l334_26;
  wire                _zz_when_Fp16Ops_l334_27;
  wire       [7:0]    _zz_when_Fp16Ops_l323_26;
  wire       [7:0]    _zz_when_Fp16Ops_l323_27;
  wire       [25:0]   _zz_when_Fp16Ops_l342_18;
  reg        [25:0]   _zz_when_Fp16Ops_l342_19;
  wire                when_Fp16Ops_l323_6;
  wire                when_Fp16Ops_l334_6;
  reg        [26:0]   _zz_when_Fp16Ops_l342_20;
  wire                when_Fp16Ops_l342_6;
  wire       [47:0]   _zz_when_Fp16Ops_l372_66;
  wire       [31:0]   _zz_when_Fp16Ops_l372_67;
  wire       [15:0]   _zz_when_Fp16Ops_l372_68;
  wire                _zz_when_Fp16Ops_l372_69;
  wire       [15:0]   _zz_when_Fp16Ops_l90_401;
  wire       [7:0]    _zz_when_Fp16Ops_l90_402;
  wire                _zz_when_Fp16Ops_l90_403;
  wire       [7:0]    _zz_when_Fp16Ops_l90_404;
  wire       [3:0]    _zz_when_Fp16Ops_l90_405;
  wire                _zz_when_Fp16Ops_l90_406;
  wire       [3:0]    _zz_when_Fp16Ops_l90_407;
  reg        [2:0]    _zz_when_Fp16Ops_l372_70;
  wire                when_Fp16Ops_l90_57;
  wire                when_Fp16Ops_l92_57;
  wire                when_Fp16Ops_l94_57;
  wire                when_Fp16Ops_l96_57;
  wire       [3:0]    _zz_when_Fp16Ops_l372_71;
  wire       [4:0]    _zz_when_Fp16Ops_l372_72;
  wire       [15:0]   _zz_when_Fp16Ops_l90_408;
  wire       [7:0]    _zz_when_Fp16Ops_l90_409;
  wire                _zz_when_Fp16Ops_l372_73;
  wire       [7:0]    _zz_when_Fp16Ops_l90_410;
  wire       [3:0]    _zz_when_Fp16Ops_l90_411;
  wire                _zz_when_Fp16Ops_l90_412;
  wire       [3:0]    _zz_when_Fp16Ops_l90_413;
  reg        [2:0]    _zz_when_Fp16Ops_l372_74;
  wire                when_Fp16Ops_l90_58;
  wire                when_Fp16Ops_l92_58;
  wire                when_Fp16Ops_l94_58;
  wire                when_Fp16Ops_l96_58;
  wire       [3:0]    _zz_when_Fp16Ops_l372_75;
  wire       [5:0]    _zz_when_Fp16Ops_l372_76;
  reg        [26:0]   _zz_when_Fp16Ops_l389_12;
  wire                when_Fp16Ops_l372_6;
  wire                when_Fp16Ops_l374_6;
  wire       [23:0]   _zz_when_Fp16Ops_l389_13;
  wire                when_Fp16Ops_l389_6;
  wire       [9:0]    _zz_when_Fp16Ops_l395_6;
  reg        [22:0]   _zz_accum_fp_6_1;
  wire                when_Fp16Ops_l395_6;
  wire                when_Fp16Ops_l397_6;
  wire                when_Fp16Ops_l283_6;
  wire                when_Fp16Ops_l293_6;
  wire                when_MacArrayV2_l264_7;
  wire       [15:0]   _zz_when_Fp16Ops_l230_89;
  reg        [31:0]   _zz_when_Fp16Ops_l546_150;
  wire                _zz_when_Fp16Ops_l546_151;
  wire       [4:0]    _zz_when_Fp16Ops_l230_90;
  wire       [9:0]    _zz_when_Fp16Ops_l231_37;
  wire                when_Fp16Ops_l230_37;
  wire                when_Fp16Ops_l231_37;
  wire       [15:0]   _zz_when_Fp16Ops_l90_414;
  wire       [7:0]    _zz_when_Fp16Ops_l90_415;
  wire                _zz_when_Fp16Ops_l90_416;
  wire       [7:0]    _zz_when_Fp16Ops_l90_417;
  wire       [3:0]    _zz_when_Fp16Ops_l90_418;
  wire                _zz_when_Fp16Ops_l90_419;
  wire       [3:0]    _zz_when_Fp16Ops_l90_420;
  reg        [2:0]    _zz_when_Fp16Ops_l546_152;
  wire                when_Fp16Ops_l90_59;
  wire                when_Fp16Ops_l92_59;
  wire                when_Fp16Ops_l94_59;
  wire                when_Fp16Ops_l96_59;
  wire       [3:0]    _zz_when_Fp16Ops_l546_153;
  wire       [4:0]    _zz_when_Fp16Ops_l546_154;
  wire                when_Fp16Ops_l243_37;
  reg        [31:0]   _zz_when_Fp16Ops_l546_155;
  wire                _zz_when_Fp16Ops_l546_156;
  wire       [4:0]    _zz_when_Fp16Ops_l230_91;
  wire       [9:0]    _zz_when_Fp16Ops_l231_38;
  wire                when_Fp16Ops_l230_38;
  wire                when_Fp16Ops_l231_38;
  wire       [15:0]   _zz_when_Fp16Ops_l90_421;
  wire       [7:0]    _zz_when_Fp16Ops_l90_422;
  wire                _zz_when_Fp16Ops_l90_423;
  wire       [7:0]    _zz_when_Fp16Ops_l90_424;
  wire       [3:0]    _zz_when_Fp16Ops_l90_425;
  wire                _zz_when_Fp16Ops_l90_426;
  wire       [3:0]    _zz_when_Fp16Ops_l90_427;
  reg        [2:0]    _zz_when_Fp16Ops_l546_157;
  wire                when_Fp16Ops_l90_60;
  wire                when_Fp16Ops_l92_60;
  wire                when_Fp16Ops_l94_60;
  wire                when_Fp16Ops_l96_60;
  wire       [3:0]    _zz_when_Fp16Ops_l546_158;
  wire       [4:0]    _zz_when_Fp16Ops_l546_159;
  wire                when_Fp16Ops_l243_38;
  reg        [31:0]   _zz_when_Fp16Ops_l496_45;
  wire                _zz_when_Fp16Ops_l496_46;
  wire                when_Fp16Ops_l546_15;
  wire       [47:0]   _zz_when_Fp16Ops_l568_15;
  wire                when_Fp16Ops_l568_15;
  reg        [22:0]   _zz_when_Fp16Ops_l581_45;
  reg                 _zz_when_Fp16Ops_l581_46;
  wire       [23:0]   _zz_when_Fp16Ops_l581_47;
  wire                when_Fp16Ops_l581_15;
  wire       [9:0]    _zz_when_Fp16Ops_l584_15;
  reg        [22:0]   _zz_when_Fp16Ops_l496_47;
  wire                when_Fp16Ops_l584_15;
  wire                when_Fp16Ops_l586_15;
  wire                when_Fp16Ops_l548_15;
  wire                when_Fp16Ops_l550_15;
  wire                when_Fp16Ops_l552_15;
  reg        [15:0]   _zz_when_Fp16Ops_l230_92;
  wire                _zz_when_Fp16Ops_l230_93;
  wire       [23:0]   _zz_when_Fp16Ops_l499_108;
  wire       [9:0]    _zz_when_Fp16Ops_l473_15;
  wire                when_Fp16Ops_l473_15;
  wire                when_Fp16Ops_l461_15;
  wire                when_Fp16Ops_l467_15;
  wire       [31:0]   _zz_when_Fp16Ops_l499_109;
  wire       [4:0]    _zz_when_Fp16Ops_l499_110;
  wire       [31:0]   _zz_when_Fp16Ops_l499_111;
  reg        [9:0]    _zz_when_Fp16Ops_l499_112;
  reg                 _zz_when_Fp16Ops_l499_113;
  reg                 _zz_when_Fp16Ops_l499_114;
  reg                 _zz_when_Fp16Ops_l499_115;
  reg        [9:0]    _zz_when_Fp16Ops_l499_116;
  wire       [10:0]   _zz_when_Fp16Ops_l499_117;
  wire                _zz_when_Fp16Ops_l499_118;
  wire       [9:0]    _zz_when_Fp16Ops_l499_119;
  wire       [9:0]    _zz_when_Fp16Ops_l230_94;
  wire                when_Fp16Ops_l496_15;
  wire                when_Fp16Ops_l497_15;
  wire                when_Fp16Ops_l498_15;
  wire                when_Fp16Ops_l499_15;
  wire                when_Fp16Ops_l500_15;
  wire                when_Fp16Ops_l501_15;
  reg        [31:0]   _zz_when_Fp16Ops_l297_35;
  wire                _zz_when_Fp16Ops_l297_36;
  wire       [4:0]    _zz_when_Fp16Ops_l230_95;
  wire       [9:0]    _zz_when_Fp16Ops_l231_39;
  wire                when_Fp16Ops_l230_39;
  wire                when_Fp16Ops_l231_39;
  wire       [15:0]   _zz_when_Fp16Ops_l90_428;
  wire       [7:0]    _zz_when_Fp16Ops_l90_429;
  wire                _zz_when_Fp16Ops_l90_430;
  wire       [7:0]    _zz_when_Fp16Ops_l90_431;
  wire       [3:0]    _zz_when_Fp16Ops_l90_432;
  wire                _zz_when_Fp16Ops_l90_433;
  wire       [3:0]    _zz_when_Fp16Ops_l90_434;
  reg        [2:0]    _zz_when_Fp16Ops_l297_37;
  wire                when_Fp16Ops_l90_61;
  wire                when_Fp16Ops_l92_61;
  wire                when_Fp16Ops_l94_61;
  wire                when_Fp16Ops_l96_61;
  wire       [3:0]    _zz_when_Fp16Ops_l297_38;
  wire       [4:0]    _zz_when_Fp16Ops_l297_39;
  wire                when_Fp16Ops_l243_39;
  reg        [31:0]   _zz_accum_fp_7;
  wire                _zz_when_Fp16Ops_l284_14;
  wire                _zz_when_Fp16Ops_l284_15;
  wire       [7:0]    _zz_when_Fp16Ops_l323_28;
  wire       [7:0]    _zz_when_Fp16Ops_l323_29;
  wire                when_Fp16Ops_l295_7;
  wire                when_Fp16Ops_l297_7;
  wire                when_Fp16Ops_l289_7;
  wire                when_Fp16Ops_l291_7;
  wire                when_Fp16Ops_l280_7;
  wire                when_Fp16Ops_l284_7;
  wire       [23:0]   _zz_when_Fp16Ops_l334_28;
  wire       [23:0]   _zz_when_Fp16Ops_l334_29;
  wire                _zz_when_Fp16Ops_l334_30;
  wire                _zz_when_Fp16Ops_l334_31;
  wire       [7:0]    _zz_when_Fp16Ops_l323_30;
  wire       [7:0]    _zz_when_Fp16Ops_l323_31;
  wire       [25:0]   _zz_when_Fp16Ops_l342_21;
  reg        [25:0]   _zz_when_Fp16Ops_l342_22;
  wire                when_Fp16Ops_l323_7;
  wire                when_Fp16Ops_l334_7;
  reg        [26:0]   _zz_when_Fp16Ops_l342_23;
  wire                when_Fp16Ops_l342_7;
  wire       [47:0]   _zz_when_Fp16Ops_l372_77;
  wire       [31:0]   _zz_when_Fp16Ops_l372_78;
  wire       [15:0]   _zz_when_Fp16Ops_l372_79;
  wire                _zz_when_Fp16Ops_l372_80;
  wire       [15:0]   _zz_when_Fp16Ops_l90_435;
  wire       [7:0]    _zz_when_Fp16Ops_l90_436;
  wire                _zz_when_Fp16Ops_l90_437;
  wire       [7:0]    _zz_when_Fp16Ops_l90_438;
  wire       [3:0]    _zz_when_Fp16Ops_l90_439;
  wire                _zz_when_Fp16Ops_l90_440;
  wire       [3:0]    _zz_when_Fp16Ops_l90_441;
  reg        [2:0]    _zz_when_Fp16Ops_l372_81;
  wire                when_Fp16Ops_l90_62;
  wire                when_Fp16Ops_l92_62;
  wire                when_Fp16Ops_l94_62;
  wire                when_Fp16Ops_l96_62;
  wire       [3:0]    _zz_when_Fp16Ops_l372_82;
  wire       [4:0]    _zz_when_Fp16Ops_l372_83;
  wire       [15:0]   _zz_when_Fp16Ops_l90_442;
  wire       [7:0]    _zz_when_Fp16Ops_l90_443;
  wire                _zz_when_Fp16Ops_l372_84;
  wire       [7:0]    _zz_when_Fp16Ops_l90_444;
  wire       [3:0]    _zz_when_Fp16Ops_l90_445;
  wire                _zz_when_Fp16Ops_l90_446;
  wire       [3:0]    _zz_when_Fp16Ops_l90_447;
  reg        [2:0]    _zz_when_Fp16Ops_l372_85;
  wire                when_Fp16Ops_l90_63;
  wire                when_Fp16Ops_l92_63;
  wire                when_Fp16Ops_l94_63;
  wire                when_Fp16Ops_l96_63;
  wire       [3:0]    _zz_when_Fp16Ops_l372_86;
  wire       [5:0]    _zz_when_Fp16Ops_l372_87;
  reg        [26:0]   _zz_when_Fp16Ops_l389_14;
  wire                when_Fp16Ops_l372_7;
  wire                when_Fp16Ops_l374_7;
  wire       [23:0]   _zz_when_Fp16Ops_l389_15;
  wire                when_Fp16Ops_l389_7;
  wire       [9:0]    _zz_when_Fp16Ops_l395_7;
  reg        [22:0]   _zz_accum_fp_7_1;
  wire                when_Fp16Ops_l395_7;
  wire                when_Fp16Ops_l397_7;
  wire                when_Fp16Ops_l283_7;
  wire                when_Fp16Ops_l293_7;
  wire                when_MacArrayV2_l279;
  wire                when_MacArrayV2_l282;
  wire                when_MacArrayV2_l311;
  reg        [15:0]   _zz_result_raw_reg_0;
  wire                _zz_result_raw_reg_0_1;
  wire       [23:0]   _zz_result_raw_reg_0_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473_16;
  wire                when_Fp16Ops_l473_16;
  wire                when_Fp16Ops_l461_16;
  wire                when_Fp16Ops_l467_16;
  wire       [31:0]   _zz_result_raw_reg_0_3;
  wire       [4:0]    _zz_result_raw_reg_0_4;
  wire       [31:0]   _zz_result_raw_reg_0_5;
  reg        [9:0]    _zz_result_raw_reg_0_6;
  reg                 _zz_result_raw_reg_0_7;
  reg                 _zz_result_raw_reg_0_8;
  reg                 _zz_result_raw_reg_0_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499_120;
  wire       [10:0]   _zz_result_raw_reg_0_10;
  wire                _zz_when_Fp16Ops_l499_121;
  wire       [9:0]    _zz_when_Fp16Ops_l499_122;
  wire       [9:0]    _zz_result_raw_reg_0_11;
  wire                when_Fp16Ops_l496_16;
  wire                when_Fp16Ops_l497_16;
  wire                when_Fp16Ops_l498_16;
  wire                when_Fp16Ops_l499_16;
  wire                when_Fp16Ops_l500_16;
  wire                when_Fp16Ops_l501_16;
  wire                when_MacArrayV2_l311_1;
  reg        [15:0]   _zz_result_raw_reg_1;
  wire                _zz_result_raw_reg_1_1;
  wire       [23:0]   _zz_result_raw_reg_1_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473_17;
  wire                when_Fp16Ops_l473_17;
  wire                when_Fp16Ops_l461_17;
  wire                when_Fp16Ops_l467_17;
  wire       [31:0]   _zz_result_raw_reg_1_3;
  wire       [4:0]    _zz_result_raw_reg_1_4;
  wire       [31:0]   _zz_result_raw_reg_1_5;
  reg        [9:0]    _zz_result_raw_reg_1_6;
  reg                 _zz_result_raw_reg_1_7;
  reg                 _zz_result_raw_reg_1_8;
  reg                 _zz_result_raw_reg_1_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499_123;
  wire       [10:0]   _zz_result_raw_reg_1_10;
  wire                _zz_when_Fp16Ops_l499_124;
  wire       [9:0]    _zz_when_Fp16Ops_l499_125;
  wire       [9:0]    _zz_result_raw_reg_1_11;
  wire                when_Fp16Ops_l496_17;
  wire                when_Fp16Ops_l497_17;
  wire                when_Fp16Ops_l498_17;
  wire                when_Fp16Ops_l499_17;
  wire                when_Fp16Ops_l500_17;
  wire                when_Fp16Ops_l501_17;
  wire                when_MacArrayV2_l311_2;
  reg        [15:0]   _zz_result_raw_reg_2;
  wire                _zz_result_raw_reg_2_1;
  wire       [23:0]   _zz_result_raw_reg_2_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473_18;
  wire                when_Fp16Ops_l473_18;
  wire                when_Fp16Ops_l461_18;
  wire                when_Fp16Ops_l467_18;
  wire       [31:0]   _zz_result_raw_reg_2_3;
  wire       [4:0]    _zz_result_raw_reg_2_4;
  wire       [31:0]   _zz_result_raw_reg_2_5;
  reg        [9:0]    _zz_result_raw_reg_2_6;
  reg                 _zz_result_raw_reg_2_7;
  reg                 _zz_result_raw_reg_2_8;
  reg                 _zz_result_raw_reg_2_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499_126;
  wire       [10:0]   _zz_result_raw_reg_2_10;
  wire                _zz_when_Fp16Ops_l499_127;
  wire       [9:0]    _zz_when_Fp16Ops_l499_128;
  wire       [9:0]    _zz_result_raw_reg_2_11;
  wire                when_Fp16Ops_l496_18;
  wire                when_Fp16Ops_l497_18;
  wire                when_Fp16Ops_l498_18;
  wire                when_Fp16Ops_l499_18;
  wire                when_Fp16Ops_l500_18;
  wire                when_Fp16Ops_l501_18;
  wire                when_MacArrayV2_l311_3;
  reg        [15:0]   _zz_result_raw_reg_3;
  wire                _zz_result_raw_reg_3_1;
  wire       [23:0]   _zz_result_raw_reg_3_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473_19;
  wire                when_Fp16Ops_l473_19;
  wire                when_Fp16Ops_l461_19;
  wire                when_Fp16Ops_l467_19;
  wire       [31:0]   _zz_result_raw_reg_3_3;
  wire       [4:0]    _zz_result_raw_reg_3_4;
  wire       [31:0]   _zz_result_raw_reg_3_5;
  reg        [9:0]    _zz_result_raw_reg_3_6;
  reg                 _zz_result_raw_reg_3_7;
  reg                 _zz_result_raw_reg_3_8;
  reg                 _zz_result_raw_reg_3_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499_129;
  wire       [10:0]   _zz_result_raw_reg_3_10;
  wire                _zz_when_Fp16Ops_l499_130;
  wire       [9:0]    _zz_when_Fp16Ops_l499_131;
  wire       [9:0]    _zz_result_raw_reg_3_11;
  wire                when_Fp16Ops_l496_19;
  wire                when_Fp16Ops_l497_19;
  wire                when_Fp16Ops_l498_19;
  wire                when_Fp16Ops_l499_19;
  wire                when_Fp16Ops_l500_19;
  wire                when_Fp16Ops_l501_19;
  wire                when_MacArrayV2_l311_4;
  reg        [15:0]   _zz_result_raw_reg_4;
  wire                _zz_result_raw_reg_4_1;
  wire       [23:0]   _zz_result_raw_reg_4_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473_20;
  wire                when_Fp16Ops_l473_20;
  wire                when_Fp16Ops_l461_20;
  wire                when_Fp16Ops_l467_20;
  wire       [31:0]   _zz_result_raw_reg_4_3;
  wire       [4:0]    _zz_result_raw_reg_4_4;
  wire       [31:0]   _zz_result_raw_reg_4_5;
  reg        [9:0]    _zz_result_raw_reg_4_6;
  reg                 _zz_result_raw_reg_4_7;
  reg                 _zz_result_raw_reg_4_8;
  reg                 _zz_result_raw_reg_4_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499_132;
  wire       [10:0]   _zz_result_raw_reg_4_10;
  wire                _zz_when_Fp16Ops_l499_133;
  wire       [9:0]    _zz_when_Fp16Ops_l499_134;
  wire       [9:0]    _zz_result_raw_reg_4_11;
  wire                when_Fp16Ops_l496_20;
  wire                when_Fp16Ops_l497_20;
  wire                when_Fp16Ops_l498_20;
  wire                when_Fp16Ops_l499_20;
  wire                when_Fp16Ops_l500_20;
  wire                when_Fp16Ops_l501_20;
  wire                when_MacArrayV2_l311_5;
  reg        [15:0]   _zz_result_raw_reg_5;
  wire                _zz_result_raw_reg_5_1;
  wire       [23:0]   _zz_result_raw_reg_5_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473_21;
  wire                when_Fp16Ops_l473_21;
  wire                when_Fp16Ops_l461_21;
  wire                when_Fp16Ops_l467_21;
  wire       [31:0]   _zz_result_raw_reg_5_3;
  wire       [4:0]    _zz_result_raw_reg_5_4;
  wire       [31:0]   _zz_result_raw_reg_5_5;
  reg        [9:0]    _zz_result_raw_reg_5_6;
  reg                 _zz_result_raw_reg_5_7;
  reg                 _zz_result_raw_reg_5_8;
  reg                 _zz_result_raw_reg_5_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499_135;
  wire       [10:0]   _zz_result_raw_reg_5_10;
  wire                _zz_when_Fp16Ops_l499_136;
  wire       [9:0]    _zz_when_Fp16Ops_l499_137;
  wire       [9:0]    _zz_result_raw_reg_5_11;
  wire                when_Fp16Ops_l496_21;
  wire                when_Fp16Ops_l497_21;
  wire                when_Fp16Ops_l498_21;
  wire                when_Fp16Ops_l499_21;
  wire                when_Fp16Ops_l500_21;
  wire                when_Fp16Ops_l501_21;
  wire                when_MacArrayV2_l311_6;
  reg        [15:0]   _zz_result_raw_reg_6;
  wire                _zz_result_raw_reg_6_1;
  wire       [23:0]   _zz_result_raw_reg_6_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473_22;
  wire                when_Fp16Ops_l473_22;
  wire                when_Fp16Ops_l461_22;
  wire                when_Fp16Ops_l467_22;
  wire       [31:0]   _zz_result_raw_reg_6_3;
  wire       [4:0]    _zz_result_raw_reg_6_4;
  wire       [31:0]   _zz_result_raw_reg_6_5;
  reg        [9:0]    _zz_result_raw_reg_6_6;
  reg                 _zz_result_raw_reg_6_7;
  reg                 _zz_result_raw_reg_6_8;
  reg                 _zz_result_raw_reg_6_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499_138;
  wire       [10:0]   _zz_result_raw_reg_6_10;
  wire                _zz_when_Fp16Ops_l499_139;
  wire       [9:0]    _zz_when_Fp16Ops_l499_140;
  wire       [9:0]    _zz_result_raw_reg_6_11;
  wire                when_Fp16Ops_l496_22;
  wire                when_Fp16Ops_l497_22;
  wire                when_Fp16Ops_l498_22;
  wire                when_Fp16Ops_l499_22;
  wire                when_Fp16Ops_l500_22;
  wire                when_Fp16Ops_l501_22;
  wire                when_MacArrayV2_l311_7;
  reg        [15:0]   _zz_result_raw_reg_7;
  wire                _zz_result_raw_reg_7_1;
  wire       [23:0]   _zz_result_raw_reg_7_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473_23;
  wire                when_Fp16Ops_l473_23;
  wire                when_Fp16Ops_l461_23;
  wire                when_Fp16Ops_l467_23;
  wire       [31:0]   _zz_result_raw_reg_7_3;
  wire       [4:0]    _zz_result_raw_reg_7_4;
  wire       [31:0]   _zz_result_raw_reg_7_5;
  reg        [9:0]    _zz_result_raw_reg_7_6;
  reg                 _zz_result_raw_reg_7_7;
  reg                 _zz_result_raw_reg_7_8;
  reg                 _zz_result_raw_reg_7_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499_141;
  wire       [10:0]   _zz_result_raw_reg_7_10;
  wire                _zz_when_Fp16Ops_l499_142;
  wire       [9:0]    _zz_when_Fp16Ops_l499_143;
  wire       [9:0]    _zz_result_raw_reg_7_11;
  wire                when_Fp16Ops_l496_23;
  wire                when_Fp16Ops_l497_23;
  wire                when_Fp16Ops_l498_23;
  wire                when_Fp16Ops_l499_23;
  wire                when_Fp16Ops_l500_23;
  wire                when_Fp16Ops_l501_23;
  wire                when_MacArrayV2_l319;
  reg        [15:0]   _zz_result_fp16_reg_0;
  wire                _zz_result_fp16_reg_0_1;
  wire       [23:0]   _zz_result_fp16_reg_0_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473_24;
  wire                when_Fp16Ops_l473_24;
  wire                when_Fp16Ops_l461_24;
  wire                when_Fp16Ops_l467_24;
  wire       [31:0]   _zz_result_fp16_reg_0_3;
  wire       [4:0]    _zz_result_fp16_reg_0_4;
  wire       [31:0]   _zz_result_fp16_reg_0_5;
  reg        [9:0]    _zz_result_fp16_reg_0_6;
  reg                 _zz_result_fp16_reg_0_7;
  reg                 _zz_result_fp16_reg_0_8;
  reg                 _zz_result_fp16_reg_0_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499_144;
  wire       [10:0]   _zz_result_fp16_reg_0_10;
  wire                _zz_when_Fp16Ops_l499_145;
  wire       [9:0]    _zz_when_Fp16Ops_l499_146;
  wire       [9:0]    _zz_result_fp16_reg_0_11;
  wire                when_Fp16Ops_l496_24;
  wire                when_Fp16Ops_l497_24;
  wire                when_Fp16Ops_l498_24;
  wire                when_Fp16Ops_l499_24;
  wire                when_Fp16Ops_l500_24;
  wire                when_Fp16Ops_l501_24;
  reg        [15:0]   _zz_result_fp16_reg_1;
  wire                _zz_result_fp16_reg_1_1;
  wire       [23:0]   _zz_result_fp16_reg_1_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473_25;
  wire                when_Fp16Ops_l473_25;
  wire                when_Fp16Ops_l461_25;
  wire                when_Fp16Ops_l467_25;
  wire       [31:0]   _zz_result_fp16_reg_1_3;
  wire       [4:0]    _zz_result_fp16_reg_1_4;
  wire       [31:0]   _zz_result_fp16_reg_1_5;
  reg        [9:0]    _zz_result_fp16_reg_1_6;
  reg                 _zz_result_fp16_reg_1_7;
  reg                 _zz_result_fp16_reg_1_8;
  reg                 _zz_result_fp16_reg_1_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499_147;
  wire       [10:0]   _zz_result_fp16_reg_1_10;
  wire                _zz_when_Fp16Ops_l499_148;
  wire       [9:0]    _zz_when_Fp16Ops_l499_149;
  wire       [9:0]    _zz_result_fp16_reg_1_11;
  wire                when_Fp16Ops_l496_25;
  wire                when_Fp16Ops_l497_25;
  wire                when_Fp16Ops_l498_25;
  wire                when_Fp16Ops_l499_25;
  wire                when_Fp16Ops_l500_25;
  wire                when_Fp16Ops_l501_25;
  reg        [15:0]   _zz_result_fp16_reg_2;
  wire                _zz_result_fp16_reg_2_1;
  wire       [23:0]   _zz_result_fp16_reg_2_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473_26;
  wire                when_Fp16Ops_l473_26;
  wire                when_Fp16Ops_l461_26;
  wire                when_Fp16Ops_l467_26;
  wire       [31:0]   _zz_result_fp16_reg_2_3;
  wire       [4:0]    _zz_result_fp16_reg_2_4;
  wire       [31:0]   _zz_result_fp16_reg_2_5;
  reg        [9:0]    _zz_result_fp16_reg_2_6;
  reg                 _zz_result_fp16_reg_2_7;
  reg                 _zz_result_fp16_reg_2_8;
  reg                 _zz_result_fp16_reg_2_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499_150;
  wire       [10:0]   _zz_result_fp16_reg_2_10;
  wire                _zz_when_Fp16Ops_l499_151;
  wire       [9:0]    _zz_when_Fp16Ops_l499_152;
  wire       [9:0]    _zz_result_fp16_reg_2_11;
  wire                when_Fp16Ops_l496_26;
  wire                when_Fp16Ops_l497_26;
  wire                when_Fp16Ops_l498_26;
  wire                when_Fp16Ops_l499_26;
  wire                when_Fp16Ops_l500_26;
  wire                when_Fp16Ops_l501_26;
  reg        [15:0]   _zz_result_fp16_reg_3;
  wire                _zz_result_fp16_reg_3_1;
  wire       [23:0]   _zz_result_fp16_reg_3_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473_27;
  wire                when_Fp16Ops_l473_27;
  wire                when_Fp16Ops_l461_27;
  wire                when_Fp16Ops_l467_27;
  wire       [31:0]   _zz_result_fp16_reg_3_3;
  wire       [4:0]    _zz_result_fp16_reg_3_4;
  wire       [31:0]   _zz_result_fp16_reg_3_5;
  reg        [9:0]    _zz_result_fp16_reg_3_6;
  reg                 _zz_result_fp16_reg_3_7;
  reg                 _zz_result_fp16_reg_3_8;
  reg                 _zz_result_fp16_reg_3_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499_153;
  wire       [10:0]   _zz_result_fp16_reg_3_10;
  wire                _zz_when_Fp16Ops_l499_154;
  wire       [9:0]    _zz_when_Fp16Ops_l499_155;
  wire       [9:0]    _zz_result_fp16_reg_3_11;
  wire                when_Fp16Ops_l496_27;
  wire                when_Fp16Ops_l497_27;
  wire                when_Fp16Ops_l498_27;
  wire                when_Fp16Ops_l499_27;
  wire                when_Fp16Ops_l500_27;
  wire                when_Fp16Ops_l501_27;
  reg        [15:0]   _zz_result_fp16_reg_4;
  wire                _zz_result_fp16_reg_4_1;
  wire       [23:0]   _zz_result_fp16_reg_4_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473_28;
  wire                when_Fp16Ops_l473_28;
  wire                when_Fp16Ops_l461_28;
  wire                when_Fp16Ops_l467_28;
  wire       [31:0]   _zz_result_fp16_reg_4_3;
  wire       [4:0]    _zz_result_fp16_reg_4_4;
  wire       [31:0]   _zz_result_fp16_reg_4_5;
  reg        [9:0]    _zz_result_fp16_reg_4_6;
  reg                 _zz_result_fp16_reg_4_7;
  reg                 _zz_result_fp16_reg_4_8;
  reg                 _zz_result_fp16_reg_4_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499_156;
  wire       [10:0]   _zz_result_fp16_reg_4_10;
  wire                _zz_when_Fp16Ops_l499_157;
  wire       [9:0]    _zz_when_Fp16Ops_l499_158;
  wire       [9:0]    _zz_result_fp16_reg_4_11;
  wire                when_Fp16Ops_l496_28;
  wire                when_Fp16Ops_l497_28;
  wire                when_Fp16Ops_l498_28;
  wire                when_Fp16Ops_l499_28;
  wire                when_Fp16Ops_l500_28;
  wire                when_Fp16Ops_l501_28;
  reg        [15:0]   _zz_result_fp16_reg_5;
  wire                _zz_result_fp16_reg_5_1;
  wire       [23:0]   _zz_result_fp16_reg_5_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473_29;
  wire                when_Fp16Ops_l473_29;
  wire                when_Fp16Ops_l461_29;
  wire                when_Fp16Ops_l467_29;
  wire       [31:0]   _zz_result_fp16_reg_5_3;
  wire       [4:0]    _zz_result_fp16_reg_5_4;
  wire       [31:0]   _zz_result_fp16_reg_5_5;
  reg        [9:0]    _zz_result_fp16_reg_5_6;
  reg                 _zz_result_fp16_reg_5_7;
  reg                 _zz_result_fp16_reg_5_8;
  reg                 _zz_result_fp16_reg_5_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499_159;
  wire       [10:0]   _zz_result_fp16_reg_5_10;
  wire                _zz_when_Fp16Ops_l499_160;
  wire       [9:0]    _zz_when_Fp16Ops_l499_161;
  wire       [9:0]    _zz_result_fp16_reg_5_11;
  wire                when_Fp16Ops_l496_29;
  wire                when_Fp16Ops_l497_29;
  wire                when_Fp16Ops_l498_29;
  wire                when_Fp16Ops_l499_29;
  wire                when_Fp16Ops_l500_29;
  wire                when_Fp16Ops_l501_29;
  reg        [15:0]   _zz_result_fp16_reg_6;
  wire                _zz_result_fp16_reg_6_1;
  wire       [23:0]   _zz_result_fp16_reg_6_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473_30;
  wire                when_Fp16Ops_l473_30;
  wire                when_Fp16Ops_l461_30;
  wire                when_Fp16Ops_l467_30;
  wire       [31:0]   _zz_result_fp16_reg_6_3;
  wire       [4:0]    _zz_result_fp16_reg_6_4;
  wire       [31:0]   _zz_result_fp16_reg_6_5;
  reg        [9:0]    _zz_result_fp16_reg_6_6;
  reg                 _zz_result_fp16_reg_6_7;
  reg                 _zz_result_fp16_reg_6_8;
  reg                 _zz_result_fp16_reg_6_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499_162;
  wire       [10:0]   _zz_result_fp16_reg_6_10;
  wire                _zz_when_Fp16Ops_l499_163;
  wire       [9:0]    _zz_when_Fp16Ops_l499_164;
  wire       [9:0]    _zz_result_fp16_reg_6_11;
  wire                when_Fp16Ops_l496_30;
  wire                when_Fp16Ops_l497_30;
  wire                when_Fp16Ops_l498_30;
  wire                when_Fp16Ops_l499_30;
  wire                when_Fp16Ops_l500_30;
  wire                when_Fp16Ops_l501_30;
  reg        [15:0]   _zz_result_fp16_reg_7;
  wire                _zz_result_fp16_reg_7_1;
  wire       [23:0]   _zz_result_fp16_reg_7_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473_31;
  wire                when_Fp16Ops_l473_31;
  wire                when_Fp16Ops_l461_31;
  wire                when_Fp16Ops_l467_31;
  wire       [31:0]   _zz_result_fp16_reg_7_3;
  wire       [4:0]    _zz_result_fp16_reg_7_4;
  wire       [31:0]   _zz_result_fp16_reg_7_5;
  reg        [9:0]    _zz_result_fp16_reg_7_6;
  reg                 _zz_result_fp16_reg_7_7;
  reg                 _zz_result_fp16_reg_7_8;
  reg                 _zz_result_fp16_reg_7_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499_165;
  wire       [10:0]   _zz_result_fp16_reg_7_10;
  wire                _zz_when_Fp16Ops_l499_166;
  wire       [9:0]    _zz_when_Fp16Ops_l499_167;
  wire       [9:0]    _zz_result_fp16_reg_7_11;
  wire                when_Fp16Ops_l496_31;
  wire                when_Fp16Ops_l497_31;
  wire                when_Fp16Ops_l498_31;
  wire                when_Fp16Ops_l499_31;
  wire                when_Fp16Ops_l500_31;
  wire                when_Fp16Ops_l501_31;
  `ifndef SYNTHESIS
  reg [87:0] state_1_string;
  `endif


  assign _zz_act_int4 = io_activations[3 : 0];
  assign _zz_act_int4_1 = io_activations[7 : 4];
  assign _zz_act_int4_2 = io_activations[11 : 8];
  assign _zz_act_int4_3 = io_activations[15 : 12];
  assign _zz_act_int4_4 = io_activations[19 : 16];
  assign _zz_act_int4_5 = io_activations[23 : 20];
  assign _zz_act_int4_6 = io_activations[27 : 24];
  assign _zz_act_int4_7 = io_activations[31 : 28];
  assign _zz__zz_when_Fp16Ops_l159 = (- accum_int_0);
  assign _zz__zz_when_Fp16Ops_l165_2 = (4'b0100 + _zz__zz_when_Fp16Ops_l165_2_1);
  assign _zz__zz_when_Fp16Ops_l165_2_1 = {1'd0, _zz_when_Fp16Ops_l165_1};
  assign _zz__zz_when_Fp16Ops_l165_2_2 = {1'd0, _zz_when_Fp16Ops_l165_1};
  assign _zz__zz_when_Fp16Ops_l165_3 = (5'h08 + _zz__zz_when_Fp16Ops_l165_3_1);
  assign _zz__zz_when_Fp16Ops_l165_3_1 = {1'd0, _zz_when_Fp16Ops_l165_2};
  assign _zz__zz_when_Fp16Ops_l165_3_2 = {1'd0, _zz_when_Fp16Ops_l165_2};
  assign _zz__zz_when_Fp16Ops_l165_4 = (6'h10 + _zz__zz_when_Fp16Ops_l165_4_1);
  assign _zz__zz_when_Fp16Ops_l165_4_1 = {1'd0, _zz_when_Fp16Ops_l165_3};
  assign _zz__zz_when_Fp16Ops_l165_4_2 = {1'd0, _zz_when_Fp16Ops_l165_3};
  assign _zz__zz_when_Fp16Ops_l159_2_1 = _zz_when_Fp16Ops_l159_1[30 : 21];
  assign _zz__zz_when_Fp16Ops_l159_2 = {1'd0, _zz__zz_when_Fp16Ops_l159_2_1};
  assign _zz__zz_when_Fp16Ops_l159_2_3 = _zz_when_Fp16Ops_l159_1[20];
  assign _zz__zz_when_Fp16Ops_l159_2_2 = {10'd0, _zz__zz_when_Fp16Ops_l159_2_3};
  assign _zz__zz_when_Fp16Ops_l165_5 = (7'h2e - _zz__zz_when_Fp16Ops_l165_5_1);
  assign _zz__zz_when_Fp16Ops_l165_5_1 = {1'd0, _zz_when_Fp16Ops_l165_4};
  assign _zz__zz_when_Fp16Ops_l165_5_3 = when_Fp16Ops_l159;
  assign _zz__zz_when_Fp16Ops_l165_5_2 = {6'd0, _zz__zz_when_Fp16Ops_l165_5_3};
  assign _zz__zz_when_Fp16Ops_l546_3 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_3_1);
  assign _zz__zz_when_Fp16Ops_l546_3_1 = {1'd0, _zz_when_Fp16Ops_l546_2};
  assign _zz__zz_when_Fp16Ops_l546_3_2 = {1'd0, _zz_when_Fp16Ops_l546_2};
  assign _zz__zz_when_Fp16Ops_l546_4 = ((_zz_when_Fp16Ops_l90_10 ? _zz__zz_when_Fp16Ops_l546_4_1 : _zz__zz_when_Fp16Ops_l546_4_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_4_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_4_2);
  assign _zz__zz_when_Fp16Ops_l546_4_2 = {1'd0, _zz_when_Fp16Ops_l546_3};
  assign _zz__zz_when_Fp16Ops_l546_4_3 = {1'd0, _zz_when_Fp16Ops_l546_3};
  assign _zz__zz_when_Fp16Ops_l546 = (8'h71 - _zz__zz_when_Fp16Ops_l546_1);
  assign _zz__zz_when_Fp16Ops_l546_1 = {3'd0, _zz_when_Fp16Ops_l546_4};
  assign _zz__zz_when_Fp16Ops_l546_2 = (_zz__zz_when_Fp16Ops_l546_5 <<< _zz_when_Fp16Ops_l546_4);
  assign _zz__zz_when_Fp16Ops_l546_5 = {1'd0, _zz_when_Fp16Ops_l231};
  assign _zz__zz_when_Fp16Ops_l546_6 = (_zz__zz_when_Fp16Ops_l546_7 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_7 = {3'd0, _zz_when_Fp16Ops_l230_3};
  assign _zz__zz_when_Fp16Ops_l546_8 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_8_1);
  assign _zz__zz_when_Fp16Ops_l546_8_1 = {1'd0, _zz_when_Fp16Ops_l546_7};
  assign _zz__zz_when_Fp16Ops_l546_8_2 = {1'd0, _zz_when_Fp16Ops_l546_7};
  assign _zz__zz_when_Fp16Ops_l546_9 = ((_zz_when_Fp16Ops_l90_17 ? _zz__zz_when_Fp16Ops_l546_9_1 : _zz__zz_when_Fp16Ops_l546_9_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_9_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_9_2);
  assign _zz__zz_when_Fp16Ops_l546_9_2 = {1'd0, _zz_when_Fp16Ops_l546_8};
  assign _zz__zz_when_Fp16Ops_l546_9_3 = {1'd0, _zz_when_Fp16Ops_l546_8};
  assign _zz__zz_when_Fp16Ops_l546_5_1 = (8'h71 - _zz__zz_when_Fp16Ops_l546_5_2);
  assign _zz__zz_when_Fp16Ops_l546_5_2 = {3'd0, _zz_when_Fp16Ops_l546_9};
  assign _zz__zz_when_Fp16Ops_l546_5_3 = (_zz__zz_when_Fp16Ops_l546_5_4 <<< _zz_when_Fp16Ops_l546_9);
  assign _zz__zz_when_Fp16Ops_l546_5_4 = {1'd0, _zz_when_Fp16Ops_l231_1};
  assign _zz__zz_when_Fp16Ops_l546_5_5 = (_zz__zz_when_Fp16Ops_l546_5_6 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_5_6 = {3'd0, _zz_when_Fp16Ops_l230_4};
  assign _zz__zz_when_Fp16Ops_l581_2 = {1'd0, _zz_when_Fp16Ops_l581};
  assign _zz__zz_when_Fp16Ops_l581_2_2 = _zz_when_Fp16Ops_l581_1;
  assign _zz__zz_when_Fp16Ops_l581_2_1 = {23'd0, _zz__zz_when_Fp16Ops_l581_2_2};
  assign _zz__zz_when_Fp16Ops_l584 = ($signed(_zz__zz_when_Fp16Ops_l584_1) + $signed(_zz__zz_when_Fp16Ops_l584_9));
  assign _zz__zz_when_Fp16Ops_l584_1 = ($signed(_zz__zz_when_Fp16Ops_l584_2) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l584_2 = ($signed(_zz__zz_when_Fp16Ops_l584_3) + $signed(_zz__zz_when_Fp16Ops_l584_6));
  assign _zz__zz_when_Fp16Ops_l584_3 = _zz__zz_when_Fp16Ops_l584_4;
  assign _zz__zz_when_Fp16Ops_l584_5 = _zz_when_Fp16Ops_l546[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_4 = {2'd0, _zz__zz_when_Fp16Ops_l584_5};
  assign _zz__zz_when_Fp16Ops_l584_6 = _zz__zz_when_Fp16Ops_l584_7;
  assign _zz__zz_when_Fp16Ops_l584_8 = _zz_when_Fp16Ops_l546_5[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_7 = {2'd0, _zz__zz_when_Fp16Ops_l584_8};
  assign _zz__zz_when_Fp16Ops_l584_9 = _zz__zz_when_Fp16Ops_l584_10;
  assign _zz__zz_when_Fp16Ops_l584_11 = when_Fp16Ops_l568;
  assign _zz__zz_when_Fp16Ops_l584_10 = {9'd0, _zz__zz_when_Fp16Ops_l584_11};
  assign _zz__zz_when_Fp16Ops_l584_12 = _zz__zz_when_Fp16Ops_l584_13;
  assign _zz__zz_when_Fp16Ops_l584_14 = when_Fp16Ops_l581;
  assign _zz__zz_when_Fp16Ops_l584_13 = {9'd0, _zz__zz_when_Fp16Ops_l584_14};
  assign _zz__zz_when_Fp16Ops_l496 = _zz_when_Fp16Ops_l584[7 : 0];
  assign _zz__zz_when_Fp16Ops_l473 = _zz__zz_when_Fp16Ops_l473_1;
  assign _zz__zz_when_Fp16Ops_l473_2 = _zz_when_Fp16Ops_l496[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_2};
  assign _zz__zz_dequant_fp16_0_4_1 = _zz__zz_dequant_fp16_0_4_2;
  assign _zz__zz_dequant_fp16_0_4 = _zz__zz_dequant_fp16_0_4_1[4:0];
  assign _zz__zz_dequant_fp16_0_4_2 = ($signed(6'h0e) - $signed(_zz__zz_dequant_fp16_0_4_3));
  assign _zz__zz_dequant_fp16_0_4_3 = _zz_when_Fp16Ops_l473[5:0];
  assign _zz__zz_dequant_fp16_0_9 = (_zz__zz_dequant_fp16_0_9_1 - 33'h000000001);
  assign _zz__zz_dequant_fp16_0_9_1 = (33'h000000001 <<< _zz_dequant_fp16_0_4);
  assign _zz__zz_dequant_fp16_0_10 = {1'd0, _zz_dequant_fp16_0_6};
  assign _zz__zz_dequant_fp16_0_10_2 = (_zz_dequant_fp16_0_7 && ((_zz_dequant_fp16_0_8 || _zz_dequant_fp16_0_9) || _zz_dequant_fp16_0_6[0]));
  assign _zz__zz_dequant_fp16_0_10_1 = {10'd0, _zz__zz_dequant_fp16_0_10_2};
  assign _zz__zz_when_Fp16Ops_l499_2 = _zz__zz_when_Fp16Ops_l499_2_1;
  assign _zz__zz_when_Fp16Ops_l499_2_2 = _zz_when_Fp16Ops_l499_1;
  assign _zz__zz_when_Fp16Ops_l499_2_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_2_2};
  assign _zz__zz_dequant_fp16_0 = _zz_when_Fp16Ops_l499_2[4 : 0];
  assign _zz__zz_when_Fp16Ops_l159_3 = (- accum_int_1);
  assign _zz__zz_when_Fp16Ops_l165_8 = (4'b0100 + _zz__zz_when_Fp16Ops_l165_8_1);
  assign _zz__zz_when_Fp16Ops_l165_8_1 = {1'd0, _zz_when_Fp16Ops_l165_7};
  assign _zz__zz_when_Fp16Ops_l165_8_2 = {1'd0, _zz_when_Fp16Ops_l165_7};
  assign _zz__zz_when_Fp16Ops_l165_9 = (5'h08 + _zz__zz_when_Fp16Ops_l165_9_1);
  assign _zz__zz_when_Fp16Ops_l165_9_1 = {1'd0, _zz_when_Fp16Ops_l165_8};
  assign _zz__zz_when_Fp16Ops_l165_9_2 = {1'd0, _zz_when_Fp16Ops_l165_8};
  assign _zz__zz_when_Fp16Ops_l165_10 = (6'h10 + _zz__zz_when_Fp16Ops_l165_10_1);
  assign _zz__zz_when_Fp16Ops_l165_10_1 = {1'd0, _zz_when_Fp16Ops_l165_9};
  assign _zz__zz_when_Fp16Ops_l165_10_2 = {1'd0, _zz_when_Fp16Ops_l165_9};
  assign _zz__zz_when_Fp16Ops_l159_5_1 = _zz_when_Fp16Ops_l159_4[30 : 21];
  assign _zz__zz_when_Fp16Ops_l159_5 = {1'd0, _zz__zz_when_Fp16Ops_l159_5_1};
  assign _zz__zz_when_Fp16Ops_l159_5_3 = _zz_when_Fp16Ops_l159_4[20];
  assign _zz__zz_when_Fp16Ops_l159_5_2 = {10'd0, _zz__zz_when_Fp16Ops_l159_5_3};
  assign _zz__zz_when_Fp16Ops_l165_11 = (7'h2e - _zz__zz_when_Fp16Ops_l165_11_1);
  assign _zz__zz_when_Fp16Ops_l165_11_1 = {1'd0, _zz_when_Fp16Ops_l165_10};
  assign _zz__zz_when_Fp16Ops_l165_11_3 = when_Fp16Ops_l159_1;
  assign _zz__zz_when_Fp16Ops_l165_11_2 = {6'd0, _zz__zz_when_Fp16Ops_l165_11_3};
  assign _zz__zz_when_Fp16Ops_l546_13 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_13_1);
  assign _zz__zz_when_Fp16Ops_l546_13_1 = {1'd0, _zz_when_Fp16Ops_l546_12};
  assign _zz__zz_when_Fp16Ops_l546_13_2 = {1'd0, _zz_when_Fp16Ops_l546_12};
  assign _zz__zz_when_Fp16Ops_l546_14 = ((_zz_when_Fp16Ops_l90_32 ? _zz__zz_when_Fp16Ops_l546_14_1 : _zz__zz_when_Fp16Ops_l546_14_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_14_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_14_2);
  assign _zz__zz_when_Fp16Ops_l546_14_2 = {1'd0, _zz_when_Fp16Ops_l546_13};
  assign _zz__zz_when_Fp16Ops_l546_14_3 = {1'd0, _zz_when_Fp16Ops_l546_13};
  assign _zz__zz_when_Fp16Ops_l546_10 = (8'h71 - _zz__zz_when_Fp16Ops_l546_10_1);
  assign _zz__zz_when_Fp16Ops_l546_10_1 = {3'd0, _zz_when_Fp16Ops_l546_14};
  assign _zz__zz_when_Fp16Ops_l546_10_2 = (_zz__zz_when_Fp16Ops_l546_10_3 <<< _zz_when_Fp16Ops_l546_14);
  assign _zz__zz_when_Fp16Ops_l546_10_3 = {1'd0, _zz_when_Fp16Ops_l231_2};
  assign _zz__zz_when_Fp16Ops_l546_10_4 = (_zz__zz_when_Fp16Ops_l546_10_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_10_5 = {3'd0, _zz_when_Fp16Ops_l230_8};
  assign _zz__zz_when_Fp16Ops_l546_18 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_18_1);
  assign _zz__zz_when_Fp16Ops_l546_18_1 = {1'd0, _zz_when_Fp16Ops_l546_17};
  assign _zz__zz_when_Fp16Ops_l546_18_2 = {1'd0, _zz_when_Fp16Ops_l546_17};
  assign _zz__zz_when_Fp16Ops_l546_19 = ((_zz_when_Fp16Ops_l90_39 ? _zz__zz_when_Fp16Ops_l546_19_1 : _zz__zz_when_Fp16Ops_l546_19_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_19_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_19_2);
  assign _zz__zz_when_Fp16Ops_l546_19_2 = {1'd0, _zz_when_Fp16Ops_l546_18};
  assign _zz__zz_when_Fp16Ops_l546_19_3 = {1'd0, _zz_when_Fp16Ops_l546_18};
  assign _zz__zz_when_Fp16Ops_l546_15 = (8'h71 - _zz__zz_when_Fp16Ops_l546_15_1);
  assign _zz__zz_when_Fp16Ops_l546_15_1 = {3'd0, _zz_when_Fp16Ops_l546_19};
  assign _zz__zz_when_Fp16Ops_l546_15_2 = (_zz__zz_when_Fp16Ops_l546_15_3 <<< _zz_when_Fp16Ops_l546_19);
  assign _zz__zz_when_Fp16Ops_l546_15_3 = {1'd0, _zz_when_Fp16Ops_l231_3};
  assign _zz__zz_when_Fp16Ops_l546_15_4 = (_zz__zz_when_Fp16Ops_l546_15_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_15_5 = {3'd0, _zz_when_Fp16Ops_l230_9};
  assign _zz__zz_when_Fp16Ops_l581_5 = {1'd0, _zz_when_Fp16Ops_l581_3};
  assign _zz__zz_when_Fp16Ops_l581_5_2 = _zz_when_Fp16Ops_l581_4;
  assign _zz__zz_when_Fp16Ops_l581_5_1 = {23'd0, _zz__zz_when_Fp16Ops_l581_5_2};
  assign _zz__zz_when_Fp16Ops_l584_1_1 = ($signed(_zz__zz_when_Fp16Ops_l584_1_2) + $signed(_zz__zz_when_Fp16Ops_l584_1_10));
  assign _zz__zz_when_Fp16Ops_l584_1_2 = ($signed(_zz__zz_when_Fp16Ops_l584_1_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l584_1_3 = ($signed(_zz__zz_when_Fp16Ops_l584_1_4) + $signed(_zz__zz_when_Fp16Ops_l584_1_7));
  assign _zz__zz_when_Fp16Ops_l584_1_4 = _zz__zz_when_Fp16Ops_l584_1_5;
  assign _zz__zz_when_Fp16Ops_l584_1_6 = _zz_when_Fp16Ops_l546_10[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_1_5 = {2'd0, _zz__zz_when_Fp16Ops_l584_1_6};
  assign _zz__zz_when_Fp16Ops_l584_1_7 = _zz__zz_when_Fp16Ops_l584_1_8;
  assign _zz__zz_when_Fp16Ops_l584_1_9 = _zz_when_Fp16Ops_l546_15[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_1_8 = {2'd0, _zz__zz_when_Fp16Ops_l584_1_9};
  assign _zz__zz_when_Fp16Ops_l584_1_10 = _zz__zz_when_Fp16Ops_l584_1_11;
  assign _zz__zz_when_Fp16Ops_l584_1_12 = when_Fp16Ops_l568_1;
  assign _zz__zz_when_Fp16Ops_l584_1_11 = {9'd0, _zz__zz_when_Fp16Ops_l584_1_12};
  assign _zz__zz_when_Fp16Ops_l584_1_13 = _zz__zz_when_Fp16Ops_l584_1_14;
  assign _zz__zz_when_Fp16Ops_l584_1_15 = when_Fp16Ops_l581_1;
  assign _zz__zz_when_Fp16Ops_l584_1_14 = {9'd0, _zz__zz_when_Fp16Ops_l584_1_15};
  assign _zz__zz_when_Fp16Ops_l496_3 = _zz_when_Fp16Ops_l584_1[7 : 0];
  assign _zz__zz_when_Fp16Ops_l473_1_1 = _zz__zz_when_Fp16Ops_l473_1_2;
  assign _zz__zz_when_Fp16Ops_l473_1_3 = _zz_when_Fp16Ops_l496_3[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_1_2 = {2'd0, _zz__zz_when_Fp16Ops_l473_1_3};
  assign _zz__zz_dequant_fp16_1_4_1 = _zz__zz_dequant_fp16_1_4_2;
  assign _zz__zz_dequant_fp16_1_4 = _zz__zz_dequant_fp16_1_4_1[4:0];
  assign _zz__zz_dequant_fp16_1_4_2 = ($signed(6'h0e) - $signed(_zz__zz_dequant_fp16_1_4_3));
  assign _zz__zz_dequant_fp16_1_4_3 = _zz_when_Fp16Ops_l473_1[5:0];
  assign _zz__zz_dequant_fp16_1_9 = (_zz__zz_dequant_fp16_1_9_1 - 33'h000000001);
  assign _zz__zz_dequant_fp16_1_9_1 = (33'h000000001 <<< _zz_dequant_fp16_1_4);
  assign _zz__zz_dequant_fp16_1_10 = {1'd0, _zz_dequant_fp16_1_6};
  assign _zz__zz_dequant_fp16_1_10_2 = (_zz_dequant_fp16_1_7 && ((_zz_dequant_fp16_1_8 || _zz_dequant_fp16_1_9) || _zz_dequant_fp16_1_6[0]));
  assign _zz__zz_dequant_fp16_1_10_1 = {10'd0, _zz__zz_dequant_fp16_1_10_2};
  assign _zz__zz_when_Fp16Ops_l499_5 = _zz__zz_when_Fp16Ops_l499_5_1;
  assign _zz__zz_when_Fp16Ops_l499_5_2 = _zz_when_Fp16Ops_l499_4;
  assign _zz__zz_when_Fp16Ops_l499_5_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_5_2};
  assign _zz__zz_dequant_fp16_1 = _zz_when_Fp16Ops_l499_5[4 : 0];
  assign _zz__zz_when_Fp16Ops_l159_6 = (- accum_int_2);
  assign _zz__zz_when_Fp16Ops_l165_14 = (4'b0100 + _zz__zz_when_Fp16Ops_l165_14_1);
  assign _zz__zz_when_Fp16Ops_l165_14_1 = {1'd0, _zz_when_Fp16Ops_l165_13};
  assign _zz__zz_when_Fp16Ops_l165_14_2 = {1'd0, _zz_when_Fp16Ops_l165_13};
  assign _zz__zz_when_Fp16Ops_l165_15 = (5'h08 + _zz__zz_when_Fp16Ops_l165_15_1);
  assign _zz__zz_when_Fp16Ops_l165_15_1 = {1'd0, _zz_when_Fp16Ops_l165_14};
  assign _zz__zz_when_Fp16Ops_l165_15_2 = {1'd0, _zz_when_Fp16Ops_l165_14};
  assign _zz__zz_when_Fp16Ops_l165_16 = (6'h10 + _zz__zz_when_Fp16Ops_l165_16_1);
  assign _zz__zz_when_Fp16Ops_l165_16_1 = {1'd0, _zz_when_Fp16Ops_l165_15};
  assign _zz__zz_when_Fp16Ops_l165_16_2 = {1'd0, _zz_when_Fp16Ops_l165_15};
  assign _zz__zz_when_Fp16Ops_l159_8_1 = _zz_when_Fp16Ops_l159_7[30 : 21];
  assign _zz__zz_when_Fp16Ops_l159_8 = {1'd0, _zz__zz_when_Fp16Ops_l159_8_1};
  assign _zz__zz_when_Fp16Ops_l159_8_3 = _zz_when_Fp16Ops_l159_7[20];
  assign _zz__zz_when_Fp16Ops_l159_8_2 = {10'd0, _zz__zz_when_Fp16Ops_l159_8_3};
  assign _zz__zz_when_Fp16Ops_l165_17 = (7'h2e - _zz__zz_when_Fp16Ops_l165_17_1);
  assign _zz__zz_when_Fp16Ops_l165_17_1 = {1'd0, _zz_when_Fp16Ops_l165_16};
  assign _zz__zz_when_Fp16Ops_l165_17_3 = when_Fp16Ops_l159_2;
  assign _zz__zz_when_Fp16Ops_l165_17_2 = {6'd0, _zz__zz_when_Fp16Ops_l165_17_3};
  assign _zz__zz_when_Fp16Ops_l546_23 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_23_1);
  assign _zz__zz_when_Fp16Ops_l546_23_1 = {1'd0, _zz_when_Fp16Ops_l546_22};
  assign _zz__zz_when_Fp16Ops_l546_23_2 = {1'd0, _zz_when_Fp16Ops_l546_22};
  assign _zz__zz_when_Fp16Ops_l546_24 = ((_zz_when_Fp16Ops_l90_54 ? _zz__zz_when_Fp16Ops_l546_24_1 : _zz__zz_when_Fp16Ops_l546_24_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_24_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_24_2);
  assign _zz__zz_when_Fp16Ops_l546_24_2 = {1'd0, _zz_when_Fp16Ops_l546_23};
  assign _zz__zz_when_Fp16Ops_l546_24_3 = {1'd0, _zz_when_Fp16Ops_l546_23};
  assign _zz__zz_when_Fp16Ops_l546_20 = (8'h71 - _zz__zz_when_Fp16Ops_l546_20_1);
  assign _zz__zz_when_Fp16Ops_l546_20_1 = {3'd0, _zz_when_Fp16Ops_l546_24};
  assign _zz__zz_when_Fp16Ops_l546_20_2 = (_zz__zz_when_Fp16Ops_l546_20_3 <<< _zz_when_Fp16Ops_l546_24);
  assign _zz__zz_when_Fp16Ops_l546_20_3 = {1'd0, _zz_when_Fp16Ops_l231_4};
  assign _zz__zz_when_Fp16Ops_l546_20_4 = (_zz__zz_when_Fp16Ops_l546_20_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_20_5 = {3'd0, _zz_when_Fp16Ops_l230_13};
  assign _zz__zz_when_Fp16Ops_l546_28 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_28_1);
  assign _zz__zz_when_Fp16Ops_l546_28_1 = {1'd0, _zz_when_Fp16Ops_l546_27};
  assign _zz__zz_when_Fp16Ops_l546_28_2 = {1'd0, _zz_when_Fp16Ops_l546_27};
  assign _zz__zz_when_Fp16Ops_l546_29 = ((_zz_when_Fp16Ops_l90_61 ? _zz__zz_when_Fp16Ops_l546_29_1 : _zz__zz_when_Fp16Ops_l546_29_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_29_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_29_2);
  assign _zz__zz_when_Fp16Ops_l546_29_2 = {1'd0, _zz_when_Fp16Ops_l546_28};
  assign _zz__zz_when_Fp16Ops_l546_29_3 = {1'd0, _zz_when_Fp16Ops_l546_28};
  assign _zz__zz_when_Fp16Ops_l546_25 = (8'h71 - _zz__zz_when_Fp16Ops_l546_25_1);
  assign _zz__zz_when_Fp16Ops_l546_25_1 = {3'd0, _zz_when_Fp16Ops_l546_29};
  assign _zz__zz_when_Fp16Ops_l546_25_2 = (_zz__zz_when_Fp16Ops_l546_25_3 <<< _zz_when_Fp16Ops_l546_29);
  assign _zz__zz_when_Fp16Ops_l546_25_3 = {1'd0, _zz_when_Fp16Ops_l231_5};
  assign _zz__zz_when_Fp16Ops_l546_25_4 = (_zz__zz_when_Fp16Ops_l546_25_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_25_5 = {3'd0, _zz_when_Fp16Ops_l230_14};
  assign _zz__zz_when_Fp16Ops_l581_8 = {1'd0, _zz_when_Fp16Ops_l581_6};
  assign _zz__zz_when_Fp16Ops_l581_8_2 = _zz_when_Fp16Ops_l581_7;
  assign _zz__zz_when_Fp16Ops_l581_8_1 = {23'd0, _zz__zz_when_Fp16Ops_l581_8_2};
  assign _zz__zz_when_Fp16Ops_l584_2_1 = ($signed(_zz__zz_when_Fp16Ops_l584_2_2) + $signed(_zz__zz_when_Fp16Ops_l584_2_10));
  assign _zz__zz_when_Fp16Ops_l584_2_2 = ($signed(_zz__zz_when_Fp16Ops_l584_2_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l584_2_3 = ($signed(_zz__zz_when_Fp16Ops_l584_2_4) + $signed(_zz__zz_when_Fp16Ops_l584_2_7));
  assign _zz__zz_when_Fp16Ops_l584_2_4 = _zz__zz_when_Fp16Ops_l584_2_5;
  assign _zz__zz_when_Fp16Ops_l584_2_6 = _zz_when_Fp16Ops_l546_20[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_2_5 = {2'd0, _zz__zz_when_Fp16Ops_l584_2_6};
  assign _zz__zz_when_Fp16Ops_l584_2_7 = _zz__zz_when_Fp16Ops_l584_2_8;
  assign _zz__zz_when_Fp16Ops_l584_2_9 = _zz_when_Fp16Ops_l546_25[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_2_8 = {2'd0, _zz__zz_when_Fp16Ops_l584_2_9};
  assign _zz__zz_when_Fp16Ops_l584_2_10 = _zz__zz_when_Fp16Ops_l584_2_11;
  assign _zz__zz_when_Fp16Ops_l584_2_12 = when_Fp16Ops_l568_2;
  assign _zz__zz_when_Fp16Ops_l584_2_11 = {9'd0, _zz__zz_when_Fp16Ops_l584_2_12};
  assign _zz__zz_when_Fp16Ops_l584_2_13 = _zz__zz_when_Fp16Ops_l584_2_14;
  assign _zz__zz_when_Fp16Ops_l584_2_15 = when_Fp16Ops_l581_2;
  assign _zz__zz_when_Fp16Ops_l584_2_14 = {9'd0, _zz__zz_when_Fp16Ops_l584_2_15};
  assign _zz__zz_when_Fp16Ops_l496_6 = _zz_when_Fp16Ops_l584_2[7 : 0];
  assign _zz__zz_when_Fp16Ops_l473_2_1 = _zz__zz_when_Fp16Ops_l473_2_2;
  assign _zz__zz_when_Fp16Ops_l473_2_3 = _zz_when_Fp16Ops_l496_6[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_2_2 = {2'd0, _zz__zz_when_Fp16Ops_l473_2_3};
  assign _zz__zz_dequant_fp16_2_4_1 = _zz__zz_dequant_fp16_2_4_2;
  assign _zz__zz_dequant_fp16_2_4 = _zz__zz_dequant_fp16_2_4_1[4:0];
  assign _zz__zz_dequant_fp16_2_4_2 = ($signed(6'h0e) - $signed(_zz__zz_dequant_fp16_2_4_3));
  assign _zz__zz_dequant_fp16_2_4_3 = _zz_when_Fp16Ops_l473_2[5:0];
  assign _zz__zz_dequant_fp16_2_9 = (_zz__zz_dequant_fp16_2_9_1 - 33'h000000001);
  assign _zz__zz_dequant_fp16_2_9_1 = (33'h000000001 <<< _zz_dequant_fp16_2_4);
  assign _zz__zz_dequant_fp16_2_10 = {1'd0, _zz_dequant_fp16_2_6};
  assign _zz__zz_dequant_fp16_2_10_2 = (_zz_dequant_fp16_2_7 && ((_zz_dequant_fp16_2_8 || _zz_dequant_fp16_2_9) || _zz_dequant_fp16_2_6[0]));
  assign _zz__zz_dequant_fp16_2_10_1 = {10'd0, _zz__zz_dequant_fp16_2_10_2};
  assign _zz__zz_when_Fp16Ops_l499_8 = _zz__zz_when_Fp16Ops_l499_8_1;
  assign _zz__zz_when_Fp16Ops_l499_8_2 = _zz_when_Fp16Ops_l499_7;
  assign _zz__zz_when_Fp16Ops_l499_8_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_8_2};
  assign _zz__zz_dequant_fp16_2 = _zz_when_Fp16Ops_l499_8[4 : 0];
  assign _zz__zz_when_Fp16Ops_l159_9 = (- accum_int_3);
  assign _zz__zz_when_Fp16Ops_l165_20 = (4'b0100 + _zz__zz_when_Fp16Ops_l165_20_1);
  assign _zz__zz_when_Fp16Ops_l165_20_1 = {1'd0, _zz_when_Fp16Ops_l165_19};
  assign _zz__zz_when_Fp16Ops_l165_20_2 = {1'd0, _zz_when_Fp16Ops_l165_19};
  assign _zz__zz_when_Fp16Ops_l165_21 = (5'h08 + _zz__zz_when_Fp16Ops_l165_21_1);
  assign _zz__zz_when_Fp16Ops_l165_21_1 = {1'd0, _zz_when_Fp16Ops_l165_20};
  assign _zz__zz_when_Fp16Ops_l165_21_2 = {1'd0, _zz_when_Fp16Ops_l165_20};
  assign _zz__zz_when_Fp16Ops_l165_22 = (6'h10 + _zz__zz_when_Fp16Ops_l165_22_1);
  assign _zz__zz_when_Fp16Ops_l165_22_1 = {1'd0, _zz_when_Fp16Ops_l165_21};
  assign _zz__zz_when_Fp16Ops_l165_22_2 = {1'd0, _zz_when_Fp16Ops_l165_21};
  assign _zz__zz_when_Fp16Ops_l159_11_1 = _zz_when_Fp16Ops_l159_10[30 : 21];
  assign _zz__zz_when_Fp16Ops_l159_11 = {1'd0, _zz__zz_when_Fp16Ops_l159_11_1};
  assign _zz__zz_when_Fp16Ops_l159_11_3 = _zz_when_Fp16Ops_l159_10[20];
  assign _zz__zz_when_Fp16Ops_l159_11_2 = {10'd0, _zz__zz_when_Fp16Ops_l159_11_3};
  assign _zz__zz_when_Fp16Ops_l165_23 = (7'h2e - _zz__zz_when_Fp16Ops_l165_23_1);
  assign _zz__zz_when_Fp16Ops_l165_23_1 = {1'd0, _zz_when_Fp16Ops_l165_22};
  assign _zz__zz_when_Fp16Ops_l165_23_3 = when_Fp16Ops_l159_3;
  assign _zz__zz_when_Fp16Ops_l165_23_2 = {6'd0, _zz__zz_when_Fp16Ops_l165_23_3};
  assign _zz__zz_when_Fp16Ops_l546_33 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_33_1);
  assign _zz__zz_when_Fp16Ops_l546_33_1 = {1'd0, _zz_when_Fp16Ops_l546_32};
  assign _zz__zz_when_Fp16Ops_l546_33_2 = {1'd0, _zz_when_Fp16Ops_l546_32};
  assign _zz__zz_when_Fp16Ops_l546_34 = ((_zz_when_Fp16Ops_l90_76 ? _zz__zz_when_Fp16Ops_l546_34_1 : _zz__zz_when_Fp16Ops_l546_34_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_34_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_34_2);
  assign _zz__zz_when_Fp16Ops_l546_34_2 = {1'd0, _zz_when_Fp16Ops_l546_33};
  assign _zz__zz_when_Fp16Ops_l546_34_3 = {1'd0, _zz_when_Fp16Ops_l546_33};
  assign _zz__zz_when_Fp16Ops_l546_30 = (8'h71 - _zz__zz_when_Fp16Ops_l546_30_1);
  assign _zz__zz_when_Fp16Ops_l546_30_1 = {3'd0, _zz_when_Fp16Ops_l546_34};
  assign _zz__zz_when_Fp16Ops_l546_30_2 = (_zz__zz_when_Fp16Ops_l546_30_3 <<< _zz_when_Fp16Ops_l546_34);
  assign _zz__zz_when_Fp16Ops_l546_30_3 = {1'd0, _zz_when_Fp16Ops_l231_6};
  assign _zz__zz_when_Fp16Ops_l546_30_4 = (_zz__zz_when_Fp16Ops_l546_30_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_30_5 = {3'd0, _zz_when_Fp16Ops_l230_18};
  assign _zz__zz_when_Fp16Ops_l546_38 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_38_1);
  assign _zz__zz_when_Fp16Ops_l546_38_1 = {1'd0, _zz_when_Fp16Ops_l546_37};
  assign _zz__zz_when_Fp16Ops_l546_38_2 = {1'd0, _zz_when_Fp16Ops_l546_37};
  assign _zz__zz_when_Fp16Ops_l546_39 = ((_zz_when_Fp16Ops_l90_83 ? _zz__zz_when_Fp16Ops_l546_39_1 : _zz__zz_when_Fp16Ops_l546_39_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_39_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_39_2);
  assign _zz__zz_when_Fp16Ops_l546_39_2 = {1'd0, _zz_when_Fp16Ops_l546_38};
  assign _zz__zz_when_Fp16Ops_l546_39_3 = {1'd0, _zz_when_Fp16Ops_l546_38};
  assign _zz__zz_when_Fp16Ops_l546_35 = (8'h71 - _zz__zz_when_Fp16Ops_l546_35_1);
  assign _zz__zz_when_Fp16Ops_l546_35_1 = {3'd0, _zz_when_Fp16Ops_l546_39};
  assign _zz__zz_when_Fp16Ops_l546_35_2 = (_zz__zz_when_Fp16Ops_l546_35_3 <<< _zz_when_Fp16Ops_l546_39);
  assign _zz__zz_when_Fp16Ops_l546_35_3 = {1'd0, _zz_when_Fp16Ops_l231_7};
  assign _zz__zz_when_Fp16Ops_l546_35_4 = (_zz__zz_when_Fp16Ops_l546_35_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_35_5 = {3'd0, _zz_when_Fp16Ops_l230_19};
  assign _zz__zz_when_Fp16Ops_l581_11 = {1'd0, _zz_when_Fp16Ops_l581_9};
  assign _zz__zz_when_Fp16Ops_l581_11_2 = _zz_when_Fp16Ops_l581_10;
  assign _zz__zz_when_Fp16Ops_l581_11_1 = {23'd0, _zz__zz_when_Fp16Ops_l581_11_2};
  assign _zz__zz_when_Fp16Ops_l584_3_1 = ($signed(_zz__zz_when_Fp16Ops_l584_3_2) + $signed(_zz__zz_when_Fp16Ops_l584_3_10));
  assign _zz__zz_when_Fp16Ops_l584_3_2 = ($signed(_zz__zz_when_Fp16Ops_l584_3_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l584_3_3 = ($signed(_zz__zz_when_Fp16Ops_l584_3_4) + $signed(_zz__zz_when_Fp16Ops_l584_3_7));
  assign _zz__zz_when_Fp16Ops_l584_3_4 = _zz__zz_when_Fp16Ops_l584_3_5;
  assign _zz__zz_when_Fp16Ops_l584_3_6 = _zz_when_Fp16Ops_l546_30[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_3_5 = {2'd0, _zz__zz_when_Fp16Ops_l584_3_6};
  assign _zz__zz_when_Fp16Ops_l584_3_7 = _zz__zz_when_Fp16Ops_l584_3_8;
  assign _zz__zz_when_Fp16Ops_l584_3_9 = _zz_when_Fp16Ops_l546_35[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_3_8 = {2'd0, _zz__zz_when_Fp16Ops_l584_3_9};
  assign _zz__zz_when_Fp16Ops_l584_3_10 = _zz__zz_when_Fp16Ops_l584_3_11;
  assign _zz__zz_when_Fp16Ops_l584_3_12 = when_Fp16Ops_l568_3;
  assign _zz__zz_when_Fp16Ops_l584_3_11 = {9'd0, _zz__zz_when_Fp16Ops_l584_3_12};
  assign _zz__zz_when_Fp16Ops_l584_3_13 = _zz__zz_when_Fp16Ops_l584_3_14;
  assign _zz__zz_when_Fp16Ops_l584_3_15 = when_Fp16Ops_l581_3;
  assign _zz__zz_when_Fp16Ops_l584_3_14 = {9'd0, _zz__zz_when_Fp16Ops_l584_3_15};
  assign _zz__zz_when_Fp16Ops_l496_9 = _zz_when_Fp16Ops_l584_3[7 : 0];
  assign _zz__zz_when_Fp16Ops_l473_3 = _zz__zz_when_Fp16Ops_l473_3_1;
  assign _zz__zz_when_Fp16Ops_l473_3_2 = _zz_when_Fp16Ops_l496_9[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_3_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_3_2};
  assign _zz__zz_dequant_fp16_3_4_1 = _zz__zz_dequant_fp16_3_4_2;
  assign _zz__zz_dequant_fp16_3_4 = _zz__zz_dequant_fp16_3_4_1[4:0];
  assign _zz__zz_dequant_fp16_3_4_2 = ($signed(6'h0e) - $signed(_zz__zz_dequant_fp16_3_4_3));
  assign _zz__zz_dequant_fp16_3_4_3 = _zz_when_Fp16Ops_l473_3[5:0];
  assign _zz__zz_dequant_fp16_3_9 = (_zz__zz_dequant_fp16_3_9_1 - 33'h000000001);
  assign _zz__zz_dequant_fp16_3_9_1 = (33'h000000001 <<< _zz_dequant_fp16_3_4);
  assign _zz__zz_dequant_fp16_3_10 = {1'd0, _zz_dequant_fp16_3_6};
  assign _zz__zz_dequant_fp16_3_10_2 = (_zz_dequant_fp16_3_7 && ((_zz_dequant_fp16_3_8 || _zz_dequant_fp16_3_9) || _zz_dequant_fp16_3_6[0]));
  assign _zz__zz_dequant_fp16_3_10_1 = {10'd0, _zz__zz_dequant_fp16_3_10_2};
  assign _zz__zz_when_Fp16Ops_l499_11 = _zz__zz_when_Fp16Ops_l499_11_1;
  assign _zz__zz_when_Fp16Ops_l499_11_2 = _zz_when_Fp16Ops_l499_10;
  assign _zz__zz_when_Fp16Ops_l499_11_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_11_2};
  assign _zz__zz_dequant_fp16_3 = _zz_when_Fp16Ops_l499_11[4 : 0];
  assign _zz__zz_when_Fp16Ops_l159_12 = (- accum_int_4);
  assign _zz__zz_when_Fp16Ops_l165_26 = (4'b0100 + _zz__zz_when_Fp16Ops_l165_26_1);
  assign _zz__zz_when_Fp16Ops_l165_26_1 = {1'd0, _zz_when_Fp16Ops_l165_25};
  assign _zz__zz_when_Fp16Ops_l165_26_2 = {1'd0, _zz_when_Fp16Ops_l165_25};
  assign _zz__zz_when_Fp16Ops_l165_27 = (5'h08 + _zz__zz_when_Fp16Ops_l165_27_1);
  assign _zz__zz_when_Fp16Ops_l165_27_1 = {1'd0, _zz_when_Fp16Ops_l165_26};
  assign _zz__zz_when_Fp16Ops_l165_27_2 = {1'd0, _zz_when_Fp16Ops_l165_26};
  assign _zz__zz_when_Fp16Ops_l165_28 = (6'h10 + _zz__zz_when_Fp16Ops_l165_28_1);
  assign _zz__zz_when_Fp16Ops_l165_28_1 = {1'd0, _zz_when_Fp16Ops_l165_27};
  assign _zz__zz_when_Fp16Ops_l165_28_2 = {1'd0, _zz_when_Fp16Ops_l165_27};
  assign _zz__zz_when_Fp16Ops_l159_14_1 = _zz_when_Fp16Ops_l159_13[30 : 21];
  assign _zz__zz_when_Fp16Ops_l159_14 = {1'd0, _zz__zz_when_Fp16Ops_l159_14_1};
  assign _zz__zz_when_Fp16Ops_l159_14_3 = _zz_when_Fp16Ops_l159_13[20];
  assign _zz__zz_when_Fp16Ops_l159_14_2 = {10'd0, _zz__zz_when_Fp16Ops_l159_14_3};
  assign _zz__zz_when_Fp16Ops_l165_29 = (7'h2e - _zz__zz_when_Fp16Ops_l165_29_1);
  assign _zz__zz_when_Fp16Ops_l165_29_1 = {1'd0, _zz_when_Fp16Ops_l165_28};
  assign _zz__zz_when_Fp16Ops_l165_29_3 = when_Fp16Ops_l159_4;
  assign _zz__zz_when_Fp16Ops_l165_29_2 = {6'd0, _zz__zz_when_Fp16Ops_l165_29_3};
  assign _zz__zz_when_Fp16Ops_l546_43 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_43_1);
  assign _zz__zz_when_Fp16Ops_l546_43_1 = {1'd0, _zz_when_Fp16Ops_l546_42};
  assign _zz__zz_when_Fp16Ops_l546_43_2 = {1'd0, _zz_when_Fp16Ops_l546_42};
  assign _zz__zz_when_Fp16Ops_l546_44 = ((_zz_when_Fp16Ops_l90_98 ? _zz__zz_when_Fp16Ops_l546_44_1 : _zz__zz_when_Fp16Ops_l546_44_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_44_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_44_2);
  assign _zz__zz_when_Fp16Ops_l546_44_2 = {1'd0, _zz_when_Fp16Ops_l546_43};
  assign _zz__zz_when_Fp16Ops_l546_44_3 = {1'd0, _zz_when_Fp16Ops_l546_43};
  assign _zz__zz_when_Fp16Ops_l546_40 = (8'h71 - _zz__zz_when_Fp16Ops_l546_40_1);
  assign _zz__zz_when_Fp16Ops_l546_40_1 = {3'd0, _zz_when_Fp16Ops_l546_44};
  assign _zz__zz_when_Fp16Ops_l546_40_2 = (_zz__zz_when_Fp16Ops_l546_40_3 <<< _zz_when_Fp16Ops_l546_44);
  assign _zz__zz_when_Fp16Ops_l546_40_3 = {1'd0, _zz_when_Fp16Ops_l231_8};
  assign _zz__zz_when_Fp16Ops_l546_40_4 = (_zz__zz_when_Fp16Ops_l546_40_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_40_5 = {3'd0, _zz_when_Fp16Ops_l230_23};
  assign _zz__zz_when_Fp16Ops_l546_48 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_48_1);
  assign _zz__zz_when_Fp16Ops_l546_48_1 = {1'd0, _zz_when_Fp16Ops_l546_47};
  assign _zz__zz_when_Fp16Ops_l546_48_2 = {1'd0, _zz_when_Fp16Ops_l546_47};
  assign _zz__zz_when_Fp16Ops_l546_49 = ((_zz_when_Fp16Ops_l90_105 ? _zz__zz_when_Fp16Ops_l546_49_1 : _zz__zz_when_Fp16Ops_l546_49_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_49_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_49_2);
  assign _zz__zz_when_Fp16Ops_l546_49_2 = {1'd0, _zz_when_Fp16Ops_l546_48};
  assign _zz__zz_when_Fp16Ops_l546_49_3 = {1'd0, _zz_when_Fp16Ops_l546_48};
  assign _zz__zz_when_Fp16Ops_l546_45 = (8'h71 - _zz__zz_when_Fp16Ops_l546_45_1);
  assign _zz__zz_when_Fp16Ops_l546_45_1 = {3'd0, _zz_when_Fp16Ops_l546_49};
  assign _zz__zz_when_Fp16Ops_l546_45_2 = (_zz__zz_when_Fp16Ops_l546_45_3 <<< _zz_when_Fp16Ops_l546_49);
  assign _zz__zz_when_Fp16Ops_l546_45_3 = {1'd0, _zz_when_Fp16Ops_l231_9};
  assign _zz__zz_when_Fp16Ops_l546_45_4 = (_zz__zz_when_Fp16Ops_l546_45_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_45_5 = {3'd0, _zz_when_Fp16Ops_l230_24};
  assign _zz__zz_when_Fp16Ops_l581_14 = {1'd0, _zz_when_Fp16Ops_l581_12};
  assign _zz__zz_when_Fp16Ops_l581_14_2 = _zz_when_Fp16Ops_l581_13;
  assign _zz__zz_when_Fp16Ops_l581_14_1 = {23'd0, _zz__zz_when_Fp16Ops_l581_14_2};
  assign _zz__zz_when_Fp16Ops_l584_4_1 = ($signed(_zz__zz_when_Fp16Ops_l584_4_2) + $signed(_zz__zz_when_Fp16Ops_l584_4_10));
  assign _zz__zz_when_Fp16Ops_l584_4_2 = ($signed(_zz__zz_when_Fp16Ops_l584_4_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l584_4_3 = ($signed(_zz__zz_when_Fp16Ops_l584_4_4) + $signed(_zz__zz_when_Fp16Ops_l584_4_7));
  assign _zz__zz_when_Fp16Ops_l584_4_4 = _zz__zz_when_Fp16Ops_l584_4_5;
  assign _zz__zz_when_Fp16Ops_l584_4_6 = _zz_when_Fp16Ops_l546_40[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_4_5 = {2'd0, _zz__zz_when_Fp16Ops_l584_4_6};
  assign _zz__zz_when_Fp16Ops_l584_4_7 = _zz__zz_when_Fp16Ops_l584_4_8;
  assign _zz__zz_when_Fp16Ops_l584_4_9 = _zz_when_Fp16Ops_l546_45[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_4_8 = {2'd0, _zz__zz_when_Fp16Ops_l584_4_9};
  assign _zz__zz_when_Fp16Ops_l584_4_10 = _zz__zz_when_Fp16Ops_l584_4_11;
  assign _zz__zz_when_Fp16Ops_l584_4_12 = when_Fp16Ops_l568_4;
  assign _zz__zz_when_Fp16Ops_l584_4_11 = {9'd0, _zz__zz_when_Fp16Ops_l584_4_12};
  assign _zz__zz_when_Fp16Ops_l584_4_13 = _zz__zz_when_Fp16Ops_l584_4_14;
  assign _zz__zz_when_Fp16Ops_l584_4_15 = when_Fp16Ops_l581_4;
  assign _zz__zz_when_Fp16Ops_l584_4_14 = {9'd0, _zz__zz_when_Fp16Ops_l584_4_15};
  assign _zz__zz_when_Fp16Ops_l496_12 = _zz_when_Fp16Ops_l584_4[7 : 0];
  assign _zz__zz_when_Fp16Ops_l473_4 = _zz__zz_when_Fp16Ops_l473_4_1;
  assign _zz__zz_when_Fp16Ops_l473_4_2 = _zz_when_Fp16Ops_l496_12[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_4_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_4_2};
  assign _zz__zz_dequant_fp16_4_4_1 = _zz__zz_dequant_fp16_4_4_2;
  assign _zz__zz_dequant_fp16_4_4 = _zz__zz_dequant_fp16_4_4_1[4:0];
  assign _zz__zz_dequant_fp16_4_4_2 = ($signed(6'h0e) - $signed(_zz__zz_dequant_fp16_4_4_3));
  assign _zz__zz_dequant_fp16_4_4_3 = _zz_when_Fp16Ops_l473_4[5:0];
  assign _zz__zz_dequant_fp16_4_9 = (_zz__zz_dequant_fp16_4_9_1 - 33'h000000001);
  assign _zz__zz_dequant_fp16_4_9_1 = (33'h000000001 <<< _zz_dequant_fp16_4_4);
  assign _zz__zz_dequant_fp16_4_10 = {1'd0, _zz_dequant_fp16_4_6};
  assign _zz__zz_dequant_fp16_4_10_2 = (_zz_dequant_fp16_4_7 && ((_zz_dequant_fp16_4_8 || _zz_dequant_fp16_4_9) || _zz_dequant_fp16_4_6[0]));
  assign _zz__zz_dequant_fp16_4_10_1 = {10'd0, _zz__zz_dequant_fp16_4_10_2};
  assign _zz__zz_when_Fp16Ops_l499_14 = _zz__zz_when_Fp16Ops_l499_14_1;
  assign _zz__zz_when_Fp16Ops_l499_14_2 = _zz_when_Fp16Ops_l499_13;
  assign _zz__zz_when_Fp16Ops_l499_14_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_14_2};
  assign _zz__zz_dequant_fp16_4 = _zz_when_Fp16Ops_l499_14[4 : 0];
  assign _zz__zz_when_Fp16Ops_l159_15 = (- accum_int_5);
  assign _zz__zz_when_Fp16Ops_l165_32 = (4'b0100 + _zz__zz_when_Fp16Ops_l165_32_1);
  assign _zz__zz_when_Fp16Ops_l165_32_1 = {1'd0, _zz_when_Fp16Ops_l165_31};
  assign _zz__zz_when_Fp16Ops_l165_32_2 = {1'd0, _zz_when_Fp16Ops_l165_31};
  assign _zz__zz_when_Fp16Ops_l165_33 = (5'h08 + _zz__zz_when_Fp16Ops_l165_33_1);
  assign _zz__zz_when_Fp16Ops_l165_33_1 = {1'd0, _zz_when_Fp16Ops_l165_32};
  assign _zz__zz_when_Fp16Ops_l165_33_2 = {1'd0, _zz_when_Fp16Ops_l165_32};
  assign _zz__zz_when_Fp16Ops_l165_34 = (6'h10 + _zz__zz_when_Fp16Ops_l165_34_1);
  assign _zz__zz_when_Fp16Ops_l165_34_1 = {1'd0, _zz_when_Fp16Ops_l165_33};
  assign _zz__zz_when_Fp16Ops_l165_34_2 = {1'd0, _zz_when_Fp16Ops_l165_33};
  assign _zz__zz_when_Fp16Ops_l159_17_1 = _zz_when_Fp16Ops_l159_16[30 : 21];
  assign _zz__zz_when_Fp16Ops_l159_17 = {1'd0, _zz__zz_when_Fp16Ops_l159_17_1};
  assign _zz__zz_when_Fp16Ops_l159_17_3 = _zz_when_Fp16Ops_l159_16[20];
  assign _zz__zz_when_Fp16Ops_l159_17_2 = {10'd0, _zz__zz_when_Fp16Ops_l159_17_3};
  assign _zz__zz_when_Fp16Ops_l165_35 = (7'h2e - _zz__zz_when_Fp16Ops_l165_35_1);
  assign _zz__zz_when_Fp16Ops_l165_35_1 = {1'd0, _zz_when_Fp16Ops_l165_34};
  assign _zz__zz_when_Fp16Ops_l165_35_3 = when_Fp16Ops_l159_5;
  assign _zz__zz_when_Fp16Ops_l165_35_2 = {6'd0, _zz__zz_when_Fp16Ops_l165_35_3};
  assign _zz__zz_when_Fp16Ops_l546_53 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_53_1);
  assign _zz__zz_when_Fp16Ops_l546_53_1 = {1'd0, _zz_when_Fp16Ops_l546_52};
  assign _zz__zz_when_Fp16Ops_l546_53_2 = {1'd0, _zz_when_Fp16Ops_l546_52};
  assign _zz__zz_when_Fp16Ops_l546_54 = ((_zz_when_Fp16Ops_l90_120 ? _zz__zz_when_Fp16Ops_l546_54_1 : _zz__zz_when_Fp16Ops_l546_54_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_54_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_54_2);
  assign _zz__zz_when_Fp16Ops_l546_54_2 = {1'd0, _zz_when_Fp16Ops_l546_53};
  assign _zz__zz_when_Fp16Ops_l546_54_3 = {1'd0, _zz_when_Fp16Ops_l546_53};
  assign _zz__zz_when_Fp16Ops_l546_50 = (8'h71 - _zz__zz_when_Fp16Ops_l546_50_1);
  assign _zz__zz_when_Fp16Ops_l546_50_1 = {3'd0, _zz_when_Fp16Ops_l546_54};
  assign _zz__zz_when_Fp16Ops_l546_50_2 = (_zz__zz_when_Fp16Ops_l546_50_3 <<< _zz_when_Fp16Ops_l546_54);
  assign _zz__zz_when_Fp16Ops_l546_50_3 = {1'd0, _zz_when_Fp16Ops_l231_10};
  assign _zz__zz_when_Fp16Ops_l546_50_4 = (_zz__zz_when_Fp16Ops_l546_50_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_50_5 = {3'd0, _zz_when_Fp16Ops_l230_28};
  assign _zz__zz_when_Fp16Ops_l546_58 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_58_1);
  assign _zz__zz_when_Fp16Ops_l546_58_1 = {1'd0, _zz_when_Fp16Ops_l546_57};
  assign _zz__zz_when_Fp16Ops_l546_58_2 = {1'd0, _zz_when_Fp16Ops_l546_57};
  assign _zz__zz_when_Fp16Ops_l546_59 = ((_zz_when_Fp16Ops_l90_127 ? _zz__zz_when_Fp16Ops_l546_59_1 : _zz__zz_when_Fp16Ops_l546_59_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_59_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_59_2);
  assign _zz__zz_when_Fp16Ops_l546_59_2 = {1'd0, _zz_when_Fp16Ops_l546_58};
  assign _zz__zz_when_Fp16Ops_l546_59_3 = {1'd0, _zz_when_Fp16Ops_l546_58};
  assign _zz__zz_when_Fp16Ops_l546_55 = (8'h71 - _zz__zz_when_Fp16Ops_l546_55_1);
  assign _zz__zz_when_Fp16Ops_l546_55_1 = {3'd0, _zz_when_Fp16Ops_l546_59};
  assign _zz__zz_when_Fp16Ops_l546_55_2 = (_zz__zz_when_Fp16Ops_l546_55_3 <<< _zz_when_Fp16Ops_l546_59);
  assign _zz__zz_when_Fp16Ops_l546_55_3 = {1'd0, _zz_when_Fp16Ops_l231_11};
  assign _zz__zz_when_Fp16Ops_l546_55_4 = (_zz__zz_when_Fp16Ops_l546_55_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_55_5 = {3'd0, _zz_when_Fp16Ops_l230_29};
  assign _zz__zz_when_Fp16Ops_l581_17 = {1'd0, _zz_when_Fp16Ops_l581_15};
  assign _zz__zz_when_Fp16Ops_l581_17_2 = _zz_when_Fp16Ops_l581_16;
  assign _zz__zz_when_Fp16Ops_l581_17_1 = {23'd0, _zz__zz_when_Fp16Ops_l581_17_2};
  assign _zz__zz_when_Fp16Ops_l584_5_1 = ($signed(_zz__zz_when_Fp16Ops_l584_5_2) + $signed(_zz__zz_when_Fp16Ops_l584_5_10));
  assign _zz__zz_when_Fp16Ops_l584_5_2 = ($signed(_zz__zz_when_Fp16Ops_l584_5_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l584_5_3 = ($signed(_zz__zz_when_Fp16Ops_l584_5_4) + $signed(_zz__zz_when_Fp16Ops_l584_5_7));
  assign _zz__zz_when_Fp16Ops_l584_5_4 = _zz__zz_when_Fp16Ops_l584_5_5;
  assign _zz__zz_when_Fp16Ops_l584_5_6 = _zz_when_Fp16Ops_l546_50[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_5_5 = {2'd0, _zz__zz_when_Fp16Ops_l584_5_6};
  assign _zz__zz_when_Fp16Ops_l584_5_7 = _zz__zz_when_Fp16Ops_l584_5_8;
  assign _zz__zz_when_Fp16Ops_l584_5_9 = _zz_when_Fp16Ops_l546_55[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_5_8 = {2'd0, _zz__zz_when_Fp16Ops_l584_5_9};
  assign _zz__zz_when_Fp16Ops_l584_5_10 = _zz__zz_when_Fp16Ops_l584_5_11;
  assign _zz__zz_when_Fp16Ops_l584_5_12 = when_Fp16Ops_l568_5;
  assign _zz__zz_when_Fp16Ops_l584_5_11 = {9'd0, _zz__zz_when_Fp16Ops_l584_5_12};
  assign _zz__zz_when_Fp16Ops_l584_5_13 = _zz__zz_when_Fp16Ops_l584_5_14;
  assign _zz__zz_when_Fp16Ops_l584_5_15 = when_Fp16Ops_l581_5;
  assign _zz__zz_when_Fp16Ops_l584_5_14 = {9'd0, _zz__zz_when_Fp16Ops_l584_5_15};
  assign _zz__zz_when_Fp16Ops_l496_15 = _zz_when_Fp16Ops_l584_5[7 : 0];
  assign _zz__zz_when_Fp16Ops_l473_5 = _zz__zz_when_Fp16Ops_l473_5_1;
  assign _zz__zz_when_Fp16Ops_l473_5_2 = _zz_when_Fp16Ops_l496_15[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_5_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_5_2};
  assign _zz__zz_dequant_fp16_5_4_1 = _zz__zz_dequant_fp16_5_4_2;
  assign _zz__zz_dequant_fp16_5_4 = _zz__zz_dequant_fp16_5_4_1[4:0];
  assign _zz__zz_dequant_fp16_5_4_2 = ($signed(6'h0e) - $signed(_zz__zz_dequant_fp16_5_4_3));
  assign _zz__zz_dequant_fp16_5_4_3 = _zz_when_Fp16Ops_l473_5[5:0];
  assign _zz__zz_dequant_fp16_5_9 = (_zz__zz_dequant_fp16_5_9_1 - 33'h000000001);
  assign _zz__zz_dequant_fp16_5_9_1 = (33'h000000001 <<< _zz_dequant_fp16_5_4);
  assign _zz__zz_dequant_fp16_5_10 = {1'd0, _zz_dequant_fp16_5_6};
  assign _zz__zz_dequant_fp16_5_10_2 = (_zz_dequant_fp16_5_7 && ((_zz_dequant_fp16_5_8 || _zz_dequant_fp16_5_9) || _zz_dequant_fp16_5_6[0]));
  assign _zz__zz_dequant_fp16_5_10_1 = {10'd0, _zz__zz_dequant_fp16_5_10_2};
  assign _zz__zz_when_Fp16Ops_l499_17 = _zz__zz_when_Fp16Ops_l499_17_1;
  assign _zz__zz_when_Fp16Ops_l499_17_2 = _zz_when_Fp16Ops_l499_16;
  assign _zz__zz_when_Fp16Ops_l499_17_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_17_2};
  assign _zz__zz_dequant_fp16_5 = _zz_when_Fp16Ops_l499_17[4 : 0];
  assign _zz__zz_when_Fp16Ops_l159_18 = (- accum_int_6);
  assign _zz__zz_when_Fp16Ops_l165_38 = (4'b0100 + _zz__zz_when_Fp16Ops_l165_38_1);
  assign _zz__zz_when_Fp16Ops_l165_38_1 = {1'd0, _zz_when_Fp16Ops_l165_37};
  assign _zz__zz_when_Fp16Ops_l165_38_2 = {1'd0, _zz_when_Fp16Ops_l165_37};
  assign _zz__zz_when_Fp16Ops_l165_39 = (5'h08 + _zz__zz_when_Fp16Ops_l165_39_1);
  assign _zz__zz_when_Fp16Ops_l165_39_1 = {1'd0, _zz_when_Fp16Ops_l165_38};
  assign _zz__zz_when_Fp16Ops_l165_39_2 = {1'd0, _zz_when_Fp16Ops_l165_38};
  assign _zz__zz_when_Fp16Ops_l165_40 = (6'h10 + _zz__zz_when_Fp16Ops_l165_40_1);
  assign _zz__zz_when_Fp16Ops_l165_40_1 = {1'd0, _zz_when_Fp16Ops_l165_39};
  assign _zz__zz_when_Fp16Ops_l165_40_2 = {1'd0, _zz_when_Fp16Ops_l165_39};
  assign _zz__zz_when_Fp16Ops_l159_20_1 = _zz_when_Fp16Ops_l159_19[30 : 21];
  assign _zz__zz_when_Fp16Ops_l159_20 = {1'd0, _zz__zz_when_Fp16Ops_l159_20_1};
  assign _zz__zz_when_Fp16Ops_l159_20_3 = _zz_when_Fp16Ops_l159_19[20];
  assign _zz__zz_when_Fp16Ops_l159_20_2 = {10'd0, _zz__zz_when_Fp16Ops_l159_20_3};
  assign _zz__zz_when_Fp16Ops_l165_41 = (7'h2e - _zz__zz_when_Fp16Ops_l165_41_1);
  assign _zz__zz_when_Fp16Ops_l165_41_1 = {1'd0, _zz_when_Fp16Ops_l165_40};
  assign _zz__zz_when_Fp16Ops_l165_41_3 = when_Fp16Ops_l159_6;
  assign _zz__zz_when_Fp16Ops_l165_41_2 = {6'd0, _zz__zz_when_Fp16Ops_l165_41_3};
  assign _zz__zz_when_Fp16Ops_l546_63 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_63_1);
  assign _zz__zz_when_Fp16Ops_l546_63_1 = {1'd0, _zz_when_Fp16Ops_l546_62};
  assign _zz__zz_when_Fp16Ops_l546_63_2 = {1'd0, _zz_when_Fp16Ops_l546_62};
  assign _zz__zz_when_Fp16Ops_l546_64 = ((_zz_when_Fp16Ops_l90_142 ? _zz__zz_when_Fp16Ops_l546_64_1 : _zz__zz_when_Fp16Ops_l546_64_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_64_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_64_2);
  assign _zz__zz_when_Fp16Ops_l546_64_2 = {1'd0, _zz_when_Fp16Ops_l546_63};
  assign _zz__zz_when_Fp16Ops_l546_64_3 = {1'd0, _zz_when_Fp16Ops_l546_63};
  assign _zz__zz_when_Fp16Ops_l546_60 = (8'h71 - _zz__zz_when_Fp16Ops_l546_60_1);
  assign _zz__zz_when_Fp16Ops_l546_60_1 = {3'd0, _zz_when_Fp16Ops_l546_64};
  assign _zz__zz_when_Fp16Ops_l546_60_2 = (_zz__zz_when_Fp16Ops_l546_60_3 <<< _zz_when_Fp16Ops_l546_64);
  assign _zz__zz_when_Fp16Ops_l546_60_3 = {1'd0, _zz_when_Fp16Ops_l231_12};
  assign _zz__zz_when_Fp16Ops_l546_60_4 = (_zz__zz_when_Fp16Ops_l546_60_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_60_5 = {3'd0, _zz_when_Fp16Ops_l230_33};
  assign _zz__zz_when_Fp16Ops_l546_68 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_68_1);
  assign _zz__zz_when_Fp16Ops_l546_68_1 = {1'd0, _zz_when_Fp16Ops_l546_67};
  assign _zz__zz_when_Fp16Ops_l546_68_2 = {1'd0, _zz_when_Fp16Ops_l546_67};
  assign _zz__zz_when_Fp16Ops_l546_69 = ((_zz_when_Fp16Ops_l90_149 ? _zz__zz_when_Fp16Ops_l546_69_1 : _zz__zz_when_Fp16Ops_l546_69_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_69_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_69_2);
  assign _zz__zz_when_Fp16Ops_l546_69_2 = {1'd0, _zz_when_Fp16Ops_l546_68};
  assign _zz__zz_when_Fp16Ops_l546_69_3 = {1'd0, _zz_when_Fp16Ops_l546_68};
  assign _zz__zz_when_Fp16Ops_l546_65 = (8'h71 - _zz__zz_when_Fp16Ops_l546_65_1);
  assign _zz__zz_when_Fp16Ops_l546_65_1 = {3'd0, _zz_when_Fp16Ops_l546_69};
  assign _zz__zz_when_Fp16Ops_l546_65_2 = (_zz__zz_when_Fp16Ops_l546_65_3 <<< _zz_when_Fp16Ops_l546_69);
  assign _zz__zz_when_Fp16Ops_l546_65_3 = {1'd0, _zz_when_Fp16Ops_l231_13};
  assign _zz__zz_when_Fp16Ops_l546_65_4 = (_zz__zz_when_Fp16Ops_l546_65_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_65_5 = {3'd0, _zz_when_Fp16Ops_l230_34};
  assign _zz__zz_when_Fp16Ops_l581_20 = {1'd0, _zz_when_Fp16Ops_l581_18};
  assign _zz__zz_when_Fp16Ops_l581_20_2 = _zz_when_Fp16Ops_l581_19;
  assign _zz__zz_when_Fp16Ops_l581_20_1 = {23'd0, _zz__zz_when_Fp16Ops_l581_20_2};
  assign _zz__zz_when_Fp16Ops_l584_6_1 = ($signed(_zz__zz_when_Fp16Ops_l584_6_2) + $signed(_zz__zz_when_Fp16Ops_l584_6_10));
  assign _zz__zz_when_Fp16Ops_l584_6_2 = ($signed(_zz__zz_when_Fp16Ops_l584_6_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l584_6_3 = ($signed(_zz__zz_when_Fp16Ops_l584_6_4) + $signed(_zz__zz_when_Fp16Ops_l584_6_7));
  assign _zz__zz_when_Fp16Ops_l584_6_4 = _zz__zz_when_Fp16Ops_l584_6_5;
  assign _zz__zz_when_Fp16Ops_l584_6_6 = _zz_when_Fp16Ops_l546_60[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_6_5 = {2'd0, _zz__zz_when_Fp16Ops_l584_6_6};
  assign _zz__zz_when_Fp16Ops_l584_6_7 = _zz__zz_when_Fp16Ops_l584_6_8;
  assign _zz__zz_when_Fp16Ops_l584_6_9 = _zz_when_Fp16Ops_l546_65[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_6_8 = {2'd0, _zz__zz_when_Fp16Ops_l584_6_9};
  assign _zz__zz_when_Fp16Ops_l584_6_10 = _zz__zz_when_Fp16Ops_l584_6_11;
  assign _zz__zz_when_Fp16Ops_l584_6_12 = when_Fp16Ops_l568_6;
  assign _zz__zz_when_Fp16Ops_l584_6_11 = {9'd0, _zz__zz_when_Fp16Ops_l584_6_12};
  assign _zz__zz_when_Fp16Ops_l584_6_13 = _zz__zz_when_Fp16Ops_l584_6_14;
  assign _zz__zz_when_Fp16Ops_l584_6_15 = when_Fp16Ops_l581_6;
  assign _zz__zz_when_Fp16Ops_l584_6_14 = {9'd0, _zz__zz_when_Fp16Ops_l584_6_15};
  assign _zz__zz_when_Fp16Ops_l496_18 = _zz_when_Fp16Ops_l584_6[7 : 0];
  assign _zz__zz_when_Fp16Ops_l473_6 = _zz__zz_when_Fp16Ops_l473_6_1;
  assign _zz__zz_when_Fp16Ops_l473_6_2 = _zz_when_Fp16Ops_l496_18[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_6_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_6_2};
  assign _zz__zz_dequant_fp16_6_4_1 = _zz__zz_dequant_fp16_6_4_2;
  assign _zz__zz_dequant_fp16_6_4 = _zz__zz_dequant_fp16_6_4_1[4:0];
  assign _zz__zz_dequant_fp16_6_4_2 = ($signed(6'h0e) - $signed(_zz__zz_dequant_fp16_6_4_3));
  assign _zz__zz_dequant_fp16_6_4_3 = _zz_when_Fp16Ops_l473_6[5:0];
  assign _zz__zz_dequant_fp16_6_9 = (_zz__zz_dequant_fp16_6_9_1 - 33'h000000001);
  assign _zz__zz_dequant_fp16_6_9_1 = (33'h000000001 <<< _zz_dequant_fp16_6_4);
  assign _zz__zz_dequant_fp16_6_10 = {1'd0, _zz_dequant_fp16_6_6};
  assign _zz__zz_dequant_fp16_6_10_2 = (_zz_dequant_fp16_6_7 && ((_zz_dequant_fp16_6_8 || _zz_dequant_fp16_6_9) || _zz_dequant_fp16_6_6[0]));
  assign _zz__zz_dequant_fp16_6_10_1 = {10'd0, _zz__zz_dequant_fp16_6_10_2};
  assign _zz__zz_when_Fp16Ops_l499_20 = _zz__zz_when_Fp16Ops_l499_20_1;
  assign _zz__zz_when_Fp16Ops_l499_20_2 = _zz_when_Fp16Ops_l499_19;
  assign _zz__zz_when_Fp16Ops_l499_20_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_20_2};
  assign _zz__zz_dequant_fp16_6 = _zz_when_Fp16Ops_l499_20[4 : 0];
  assign _zz__zz_when_Fp16Ops_l159_21 = (- accum_int_7);
  assign _zz__zz_when_Fp16Ops_l165_44 = (4'b0100 + _zz__zz_when_Fp16Ops_l165_44_1);
  assign _zz__zz_when_Fp16Ops_l165_44_1 = {1'd0, _zz_when_Fp16Ops_l165_43};
  assign _zz__zz_when_Fp16Ops_l165_44_2 = {1'd0, _zz_when_Fp16Ops_l165_43};
  assign _zz__zz_when_Fp16Ops_l165_45 = (5'h08 + _zz__zz_when_Fp16Ops_l165_45_1);
  assign _zz__zz_when_Fp16Ops_l165_45_1 = {1'd0, _zz_when_Fp16Ops_l165_44};
  assign _zz__zz_when_Fp16Ops_l165_45_2 = {1'd0, _zz_when_Fp16Ops_l165_44};
  assign _zz__zz_when_Fp16Ops_l165_46 = (6'h10 + _zz__zz_when_Fp16Ops_l165_46_1);
  assign _zz__zz_when_Fp16Ops_l165_46_1 = {1'd0, _zz_when_Fp16Ops_l165_45};
  assign _zz__zz_when_Fp16Ops_l165_46_2 = {1'd0, _zz_when_Fp16Ops_l165_45};
  assign _zz__zz_when_Fp16Ops_l159_23_1 = _zz_when_Fp16Ops_l159_22[30 : 21];
  assign _zz__zz_when_Fp16Ops_l159_23 = {1'd0, _zz__zz_when_Fp16Ops_l159_23_1};
  assign _zz__zz_when_Fp16Ops_l159_23_3 = _zz_when_Fp16Ops_l159_22[20];
  assign _zz__zz_when_Fp16Ops_l159_23_2 = {10'd0, _zz__zz_when_Fp16Ops_l159_23_3};
  assign _zz__zz_when_Fp16Ops_l165_47 = (7'h2e - _zz__zz_when_Fp16Ops_l165_47_1);
  assign _zz__zz_when_Fp16Ops_l165_47_1 = {1'd0, _zz_when_Fp16Ops_l165_46};
  assign _zz__zz_when_Fp16Ops_l165_47_3 = when_Fp16Ops_l159_7;
  assign _zz__zz_when_Fp16Ops_l165_47_2 = {6'd0, _zz__zz_when_Fp16Ops_l165_47_3};
  assign _zz__zz_when_Fp16Ops_l546_73 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_73_1);
  assign _zz__zz_when_Fp16Ops_l546_73_1 = {1'd0, _zz_when_Fp16Ops_l546_72};
  assign _zz__zz_when_Fp16Ops_l546_73_2 = {1'd0, _zz_when_Fp16Ops_l546_72};
  assign _zz__zz_when_Fp16Ops_l546_74 = ((_zz_when_Fp16Ops_l90_164 ? _zz__zz_when_Fp16Ops_l546_74_1 : _zz__zz_when_Fp16Ops_l546_74_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_74_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_74_2);
  assign _zz__zz_when_Fp16Ops_l546_74_2 = {1'd0, _zz_when_Fp16Ops_l546_73};
  assign _zz__zz_when_Fp16Ops_l546_74_3 = {1'd0, _zz_when_Fp16Ops_l546_73};
  assign _zz__zz_when_Fp16Ops_l546_70 = (8'h71 - _zz__zz_when_Fp16Ops_l546_70_1);
  assign _zz__zz_when_Fp16Ops_l546_70_1 = {3'd0, _zz_when_Fp16Ops_l546_74};
  assign _zz__zz_when_Fp16Ops_l546_70_2 = (_zz__zz_when_Fp16Ops_l546_70_3 <<< _zz_when_Fp16Ops_l546_74);
  assign _zz__zz_when_Fp16Ops_l546_70_3 = {1'd0, _zz_when_Fp16Ops_l231_14};
  assign _zz__zz_when_Fp16Ops_l546_70_4 = (_zz__zz_when_Fp16Ops_l546_70_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_70_5 = {3'd0, _zz_when_Fp16Ops_l230_38};
  assign _zz__zz_when_Fp16Ops_l546_78 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_78_1);
  assign _zz__zz_when_Fp16Ops_l546_78_1 = {1'd0, _zz_when_Fp16Ops_l546_77};
  assign _zz__zz_when_Fp16Ops_l546_78_2 = {1'd0, _zz_when_Fp16Ops_l546_77};
  assign _zz__zz_when_Fp16Ops_l546_79 = ((_zz_when_Fp16Ops_l90_171 ? _zz__zz_when_Fp16Ops_l546_79_1 : _zz__zz_when_Fp16Ops_l546_79_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_79_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_79_2);
  assign _zz__zz_when_Fp16Ops_l546_79_2 = {1'd0, _zz_when_Fp16Ops_l546_78};
  assign _zz__zz_when_Fp16Ops_l546_79_3 = {1'd0, _zz_when_Fp16Ops_l546_78};
  assign _zz__zz_when_Fp16Ops_l546_75 = (8'h71 - _zz__zz_when_Fp16Ops_l546_75_1);
  assign _zz__zz_when_Fp16Ops_l546_75_1 = {3'd0, _zz_when_Fp16Ops_l546_79};
  assign _zz__zz_when_Fp16Ops_l546_75_2 = (_zz__zz_when_Fp16Ops_l546_75_3 <<< _zz_when_Fp16Ops_l546_79);
  assign _zz__zz_when_Fp16Ops_l546_75_3 = {1'd0, _zz_when_Fp16Ops_l231_15};
  assign _zz__zz_when_Fp16Ops_l546_75_4 = (_zz__zz_when_Fp16Ops_l546_75_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_75_5 = {3'd0, _zz_when_Fp16Ops_l230_39};
  assign _zz__zz_when_Fp16Ops_l581_23 = {1'd0, _zz_when_Fp16Ops_l581_21};
  assign _zz__zz_when_Fp16Ops_l581_23_2 = _zz_when_Fp16Ops_l581_22;
  assign _zz__zz_when_Fp16Ops_l581_23_1 = {23'd0, _zz__zz_when_Fp16Ops_l581_23_2};
  assign _zz__zz_when_Fp16Ops_l584_7_1 = ($signed(_zz__zz_when_Fp16Ops_l584_7_2) + $signed(_zz__zz_when_Fp16Ops_l584_7_10));
  assign _zz__zz_when_Fp16Ops_l584_7_2 = ($signed(_zz__zz_when_Fp16Ops_l584_7_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l584_7_3 = ($signed(_zz__zz_when_Fp16Ops_l584_7_4) + $signed(_zz__zz_when_Fp16Ops_l584_7_7));
  assign _zz__zz_when_Fp16Ops_l584_7_4 = _zz__zz_when_Fp16Ops_l584_7_5;
  assign _zz__zz_when_Fp16Ops_l584_7_6 = _zz_when_Fp16Ops_l546_70[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_7_5 = {2'd0, _zz__zz_when_Fp16Ops_l584_7_6};
  assign _zz__zz_when_Fp16Ops_l584_7_7 = _zz__zz_when_Fp16Ops_l584_7_8;
  assign _zz__zz_when_Fp16Ops_l584_7_9 = _zz_when_Fp16Ops_l546_75[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_7_8 = {2'd0, _zz__zz_when_Fp16Ops_l584_7_9};
  assign _zz__zz_when_Fp16Ops_l584_7_10 = _zz__zz_when_Fp16Ops_l584_7_11;
  assign _zz__zz_when_Fp16Ops_l584_7_12 = when_Fp16Ops_l568_7;
  assign _zz__zz_when_Fp16Ops_l584_7_11 = {9'd0, _zz__zz_when_Fp16Ops_l584_7_12};
  assign _zz__zz_when_Fp16Ops_l584_7_13 = _zz__zz_when_Fp16Ops_l584_7_14;
  assign _zz__zz_when_Fp16Ops_l584_7_15 = when_Fp16Ops_l581_7;
  assign _zz__zz_when_Fp16Ops_l584_7_14 = {9'd0, _zz__zz_when_Fp16Ops_l584_7_15};
  assign _zz__zz_when_Fp16Ops_l496_21 = _zz_when_Fp16Ops_l584_7[7 : 0];
  assign _zz__zz_when_Fp16Ops_l473_7 = _zz__zz_when_Fp16Ops_l473_7_1;
  assign _zz__zz_when_Fp16Ops_l473_7_2 = _zz_when_Fp16Ops_l496_21[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_7_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_7_2};
  assign _zz__zz_dequant_fp16_7_4_1 = _zz__zz_dequant_fp16_7_4_2;
  assign _zz__zz_dequant_fp16_7_4 = _zz__zz_dequant_fp16_7_4_1[4:0];
  assign _zz__zz_dequant_fp16_7_4_2 = ($signed(6'h0e) - $signed(_zz__zz_dequant_fp16_7_4_3));
  assign _zz__zz_dequant_fp16_7_4_3 = _zz_when_Fp16Ops_l473_7[5:0];
  assign _zz__zz_dequant_fp16_7_9 = (_zz__zz_dequant_fp16_7_9_1 - 33'h000000001);
  assign _zz__zz_dequant_fp16_7_9_1 = (33'h000000001 <<< _zz_dequant_fp16_7_4);
  assign _zz__zz_dequant_fp16_7_10 = {1'd0, _zz_dequant_fp16_7_6};
  assign _zz__zz_dequant_fp16_7_10_2 = (_zz_dequant_fp16_7_7 && ((_zz_dequant_fp16_7_8 || _zz_dequant_fp16_7_9) || _zz_dequant_fp16_7_6[0]));
  assign _zz__zz_dequant_fp16_7_10_1 = {10'd0, _zz__zz_dequant_fp16_7_10_2};
  assign _zz__zz_when_Fp16Ops_l499_23 = _zz__zz_when_Fp16Ops_l499_23_1;
  assign _zz__zz_when_Fp16Ops_l499_23_2 = _zz_when_Fp16Ops_l499_22;
  assign _zz__zz_when_Fp16Ops_l499_23_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_23_2};
  assign _zz__zz_dequant_fp16_7 = _zz_when_Fp16Ops_l499_23[4 : 0];
  assign _zz__zz_pe_weight_int_0_0 = io_weights[3 : 0];
  assign _zz__zz_pe_weight_int_0_1 = io_weights[7 : 4];
  assign _zz__zz_pe_weight_int_0_2 = io_weights[11 : 8];
  assign _zz__zz_pe_weight_int_0_3 = io_weights[15 : 12];
  assign _zz__zz_pe_weight_int_0_4 = io_weights[19 : 16];
  assign _zz__zz_pe_weight_int_0_5 = io_weights[23 : 20];
  assign _zz__zz_pe_weight_int_0_6 = io_weights[27 : 24];
  assign _zz__zz_pe_weight_int_0_7 = io_weights[31 : 28];
  assign _zz__zz_pe_weight_int_0_0_1 = io_weights[3 : 0];
  assign _zz__zz_pe_weight_int_0_1_1 = io_weights[7 : 4];
  assign _zz__zz_pe_weight_int_0_2_1 = io_weights[11 : 8];
  assign _zz__zz_pe_weight_int_0_3_1 = io_weights[15 : 12];
  assign _zz__zz_pe_weight_int_0_4_1 = io_weights[19 : 16];
  assign _zz__zz_pe_weight_int_0_5_1 = io_weights[23 : 20];
  assign _zz__zz_pe_weight_int_0_6_1 = io_weights[27 : 24];
  assign _zz__zz_pe_weight_int_0_7_1 = io_weights[31 : 28];
  assign _zz__zz_when_Fp16Ops_l546_83 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_83_1);
  assign _zz__zz_when_Fp16Ops_l546_83_1 = {1'd0, _zz_when_Fp16Ops_l546_82};
  assign _zz__zz_when_Fp16Ops_l546_83_2 = {1'd0, _zz_when_Fp16Ops_l546_82};
  assign _zz__zz_when_Fp16Ops_l546_84 = ((_zz_when_Fp16Ops_l90_178 ? _zz__zz_when_Fp16Ops_l546_84_1 : _zz__zz_when_Fp16Ops_l546_84_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_84_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_84_2);
  assign _zz__zz_when_Fp16Ops_l546_84_2 = {1'd0, _zz_when_Fp16Ops_l546_83};
  assign _zz__zz_when_Fp16Ops_l546_84_3 = {1'd0, _zz_when_Fp16Ops_l546_83};
  assign _zz__zz_when_Fp16Ops_l546_80 = (8'h71 - _zz__zz_when_Fp16Ops_l546_80_1);
  assign _zz__zz_when_Fp16Ops_l546_80_1 = {3'd0, _zz_when_Fp16Ops_l546_84};
  assign _zz__zz_when_Fp16Ops_l546_80_2 = (_zz__zz_when_Fp16Ops_l546_80_3 <<< _zz_when_Fp16Ops_l546_84);
  assign _zz__zz_when_Fp16Ops_l546_80_3 = {1'd0, _zz_when_Fp16Ops_l231_16};
  assign _zz__zz_when_Fp16Ops_l546_80_4 = (_zz__zz_when_Fp16Ops_l546_80_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_80_5 = {3'd0, _zz_when_Fp16Ops_l230_41};
  assign _zz__zz_when_Fp16Ops_l546_88 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_88_1);
  assign _zz__zz_when_Fp16Ops_l546_88_1 = {1'd0, _zz_when_Fp16Ops_l546_87};
  assign _zz__zz_when_Fp16Ops_l546_88_2 = {1'd0, _zz_when_Fp16Ops_l546_87};
  assign _zz__zz_when_Fp16Ops_l546_89 = ((_zz_when_Fp16Ops_l90_185 ? _zz__zz_when_Fp16Ops_l546_89_1 : _zz__zz_when_Fp16Ops_l546_89_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_89_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_89_2);
  assign _zz__zz_when_Fp16Ops_l546_89_2 = {1'd0, _zz_when_Fp16Ops_l546_88};
  assign _zz__zz_when_Fp16Ops_l546_89_3 = {1'd0, _zz_when_Fp16Ops_l546_88};
  assign _zz__zz_when_Fp16Ops_l546_85 = (8'h71 - _zz__zz_when_Fp16Ops_l546_85_1);
  assign _zz__zz_when_Fp16Ops_l546_85_1 = {3'd0, _zz_when_Fp16Ops_l546_89};
  assign _zz__zz_when_Fp16Ops_l546_85_2 = (_zz__zz_when_Fp16Ops_l546_85_3 <<< _zz_when_Fp16Ops_l546_89);
  assign _zz__zz_when_Fp16Ops_l546_85_3 = {1'd0, _zz_when_Fp16Ops_l231_17};
  assign _zz__zz_when_Fp16Ops_l546_85_4 = (_zz__zz_when_Fp16Ops_l546_85_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_85_5 = {3'd0, _zz_when_Fp16Ops_l230_42};
  assign _zz__zz_when_Fp16Ops_l581_26 = {1'd0, _zz_when_Fp16Ops_l581_24};
  assign _zz__zz_when_Fp16Ops_l581_26_2 = _zz_when_Fp16Ops_l581_25;
  assign _zz__zz_when_Fp16Ops_l581_26_1 = {23'd0, _zz__zz_when_Fp16Ops_l581_26_2};
  assign _zz__zz_when_Fp16Ops_l584_8_1 = ($signed(_zz__zz_when_Fp16Ops_l584_8_2) + $signed(_zz__zz_when_Fp16Ops_l584_8_10));
  assign _zz__zz_when_Fp16Ops_l584_8_2 = ($signed(_zz__zz_when_Fp16Ops_l584_8_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l584_8_3 = ($signed(_zz__zz_when_Fp16Ops_l584_8_4) + $signed(_zz__zz_when_Fp16Ops_l584_8_7));
  assign _zz__zz_when_Fp16Ops_l584_8_4 = _zz__zz_when_Fp16Ops_l584_8_5;
  assign _zz__zz_when_Fp16Ops_l584_8_6 = _zz_when_Fp16Ops_l546_80[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_8_5 = {2'd0, _zz__zz_when_Fp16Ops_l584_8_6};
  assign _zz__zz_when_Fp16Ops_l584_8_7 = _zz__zz_when_Fp16Ops_l584_8_8;
  assign _zz__zz_when_Fp16Ops_l584_8_9 = _zz_when_Fp16Ops_l546_85[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_8_8 = {2'd0, _zz__zz_when_Fp16Ops_l584_8_9};
  assign _zz__zz_when_Fp16Ops_l584_8_10 = _zz__zz_when_Fp16Ops_l584_8_11;
  assign _zz__zz_when_Fp16Ops_l584_8_12 = when_Fp16Ops_l568_8;
  assign _zz__zz_when_Fp16Ops_l584_8_11 = {9'd0, _zz__zz_when_Fp16Ops_l584_8_12};
  assign _zz__zz_when_Fp16Ops_l584_8_13 = _zz__zz_when_Fp16Ops_l584_8_14;
  assign _zz__zz_when_Fp16Ops_l584_8_15 = when_Fp16Ops_l581_8;
  assign _zz__zz_when_Fp16Ops_l584_8_14 = {9'd0, _zz__zz_when_Fp16Ops_l584_8_15};
  assign _zz__zz_when_Fp16Ops_l496_24 = _zz_when_Fp16Ops_l584_8[7 : 0];
  assign _zz__zz_when_Fp16Ops_l473_8 = _zz__zz_when_Fp16Ops_l473_8_1;
  assign _zz__zz_when_Fp16Ops_l473_8_2 = _zz_when_Fp16Ops_l496_24[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_8_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_8_2};
  assign _zz__zz_when_Fp16Ops_l499_26_1 = _zz__zz_when_Fp16Ops_l499_26_2;
  assign _zz__zz_when_Fp16Ops_l499_26 = _zz__zz_when_Fp16Ops_l499_26_1[4:0];
  assign _zz__zz_when_Fp16Ops_l499_26_2 = ($signed(6'h0e) - $signed(_zz__zz_when_Fp16Ops_l499_26_3));
  assign _zz__zz_when_Fp16Ops_l499_26_3 = _zz_when_Fp16Ops_l473_8[5:0];
  assign _zz__zz_when_Fp16Ops_l499_31 = (_zz__zz_when_Fp16Ops_l499_31_1 - 33'h000000001);
  assign _zz__zz_when_Fp16Ops_l499_31_1 = (33'h000000001 <<< _zz_when_Fp16Ops_l499_26);
  assign _zz__zz_when_Fp16Ops_l499_33 = {1'd0, _zz_when_Fp16Ops_l499_28};
  assign _zz__zz_when_Fp16Ops_l499_33_2 = (_zz_when_Fp16Ops_l499_29 && ((_zz_when_Fp16Ops_l499_30 || _zz_when_Fp16Ops_l499_31) || _zz_when_Fp16Ops_l499_28[0]));
  assign _zz__zz_when_Fp16Ops_l499_33_1 = {10'd0, _zz__zz_when_Fp16Ops_l499_33_2};
  assign _zz__zz_when_Fp16Ops_l499_35 = _zz__zz_when_Fp16Ops_l499_35_1;
  assign _zz__zz_when_Fp16Ops_l499_35_2 = _zz_when_Fp16Ops_l499_34;
  assign _zz__zz_when_Fp16Ops_l499_35_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_35_2};
  assign _zz__zz_when_Fp16Ops_l230_43 = _zz_when_Fp16Ops_l499_35[4 : 0];
  assign _zz__zz_when_Fp16Ops_l297_3 = (4'b0100 + _zz__zz_when_Fp16Ops_l297_3_1);
  assign _zz__zz_when_Fp16Ops_l297_3_1 = {1'd0, _zz_when_Fp16Ops_l297_2};
  assign _zz__zz_when_Fp16Ops_l297_3_2 = {1'd0, _zz_when_Fp16Ops_l297_2};
  assign _zz__zz_when_Fp16Ops_l297_4 = ((_zz_when_Fp16Ops_l90_192 ? _zz__zz_when_Fp16Ops_l297_4_1 : _zz__zz_when_Fp16Ops_l297_4_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l297_4_1 = (5'h08 + _zz__zz_when_Fp16Ops_l297_4_2);
  assign _zz__zz_when_Fp16Ops_l297_4_2 = {1'd0, _zz_when_Fp16Ops_l297_3};
  assign _zz__zz_when_Fp16Ops_l297_4_3 = {1'd0, _zz_when_Fp16Ops_l297_3};
  assign _zz__zz_when_Fp16Ops_l297 = (8'h71 - _zz__zz_when_Fp16Ops_l297_1);
  assign _zz__zz_when_Fp16Ops_l297_1 = {3'd0, _zz_when_Fp16Ops_l297_4};
  assign _zz__zz_when_Fp16Ops_l297_2 = (_zz__zz_when_Fp16Ops_l297_5 <<< _zz_when_Fp16Ops_l297_4);
  assign _zz__zz_when_Fp16Ops_l297_5 = {1'd0, _zz_when_Fp16Ops_l231_18};
  assign _zz__zz_when_Fp16Ops_l297_6 = (_zz__zz_when_Fp16Ops_l297_7 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l297_7 = {3'd0, _zz_when_Fp16Ops_l230_46};
  assign _zz__zz_when_Fp16Ops_l342_2 = {1'd0, _zz_when_Fp16Ops_l342};
  assign _zz__zz_when_Fp16Ops_l342_2_1 = {1'd0, _zz_when_Fp16Ops_l342_1};
  assign _zz__zz_when_Fp16Ops_l342_2_2 = {1'd0, _zz_when_Fp16Ops_l342};
  assign _zz__zz_when_Fp16Ops_l342_2_3 = {1'd0, _zz_when_Fp16Ops_l342_1};
  assign _zz__zz_when_Fp16Ops_l372_5 = (4'b0100 + _zz__zz_when_Fp16Ops_l372_5_1);
  assign _zz__zz_when_Fp16Ops_l372_5_1 = {1'd0, _zz_when_Fp16Ops_l372_4};
  assign _zz__zz_when_Fp16Ops_l372_5_2 = {1'd0, _zz_when_Fp16Ops_l372_4};
  assign _zz__zz_when_Fp16Ops_l372_6 = (5'h08 + _zz__zz_when_Fp16Ops_l372_6_1);
  assign _zz__zz_when_Fp16Ops_l372_6_1 = {1'd0, _zz_when_Fp16Ops_l372_5};
  assign _zz__zz_when_Fp16Ops_l372_6_2 = {1'd0, _zz_when_Fp16Ops_l372_5};
  assign _zz__zz_when_Fp16Ops_l372_9 = (4'b0100 + _zz__zz_when_Fp16Ops_l372_9_1);
  assign _zz__zz_when_Fp16Ops_l372_9_1 = {1'd0, _zz_when_Fp16Ops_l372_8};
  assign _zz__zz_when_Fp16Ops_l372_9_2 = {1'd0, _zz_when_Fp16Ops_l372_8};
  assign _zz__zz_when_Fp16Ops_l372_10 = (6'h20 + _zz__zz_when_Fp16Ops_l372_10_1);
  assign _zz__zz_when_Fp16Ops_l372_10_2 = (_zz_when_Fp16Ops_l372_7 ? _zz__zz_when_Fp16Ops_l372_10_3 : _zz__zz_when_Fp16Ops_l372_10_5);
  assign _zz__zz_when_Fp16Ops_l372_10_1 = {1'd0, _zz__zz_when_Fp16Ops_l372_10_2};
  assign _zz__zz_when_Fp16Ops_l372_10_3 = (5'h08 + _zz__zz_when_Fp16Ops_l372_10_4);
  assign _zz__zz_when_Fp16Ops_l372_10_4 = {1'd0, _zz_when_Fp16Ops_l372_9};
  assign _zz__zz_when_Fp16Ops_l372_10_5 = {1'd0, _zz_when_Fp16Ops_l372_9};
  assign _zz__zz_when_Fp16Ops_l372_10_6 = (6'h10 + _zz__zz_when_Fp16Ops_l372_10_7);
  assign _zz__zz_when_Fp16Ops_l372_10_7 = {1'd0, _zz_when_Fp16Ops_l372_6};
  assign _zz__zz_when_Fp16Ops_l372_10_8 = {1'd0, _zz_when_Fp16Ops_l372_6};
  assign _zz__zz_when_Fp16Ops_l389_1 = (_zz_when_Fp16Ops_l372_10 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l389 = _zz__zz_when_Fp16Ops_l389_1[4:0];
  assign _zz__zz_when_Fp16Ops_l389_3 = (6'h19 - _zz_when_Fp16Ops_l372_10);
  assign _zz__zz_when_Fp16Ops_l389_2 = _zz__zz_when_Fp16Ops_l389_3[4:0];
  assign _zz__zz_when_Fp16Ops_l389_1_2 = _zz_when_Fp16Ops_l389[24 : 2];
  assign _zz__zz_when_Fp16Ops_l389_1_1 = {1'd0, _zz__zz_when_Fp16Ops_l389_1_2};
  assign _zz__zz_when_Fp16Ops_l389_1_4 = _zz_when_Fp16Ops_l389[1];
  assign _zz__zz_when_Fp16Ops_l389_1_3 = {23'd0, _zz__zz_when_Fp16Ops_l389_1_4};
  assign _zz__zz_when_Fp16Ops_l395 = ($signed(_zz__zz_when_Fp16Ops_l395_1) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l395_1 = ($signed(_zz__zz_when_Fp16Ops_l395_2) + $signed(_zz__zz_when_Fp16Ops_l395_4));
  assign _zz__zz_when_Fp16Ops_l395_2 = _zz__zz_when_Fp16Ops_l395_3;
  assign _zz__zz_when_Fp16Ops_l395_3 = {2'd0, _zz_when_Fp16Ops_l323_2};
  assign _zz__zz_when_Fp16Ops_l395_4 = _zz__zz_when_Fp16Ops_l395_5;
  assign _zz__zz_when_Fp16Ops_l395_5 = {4'd0, _zz_when_Fp16Ops_l372_10};
  assign _zz__zz_when_Fp16Ops_l395_6 = _zz__zz_when_Fp16Ops_l395_7;
  assign _zz__zz_when_Fp16Ops_l395_8 = when_Fp16Ops_l389;
  assign _zz__zz_when_Fp16Ops_l395_7 = {9'd0, _zz__zz_when_Fp16Ops_l395_8};
  assign _zz__zz_accum_fp_0 = _zz_when_Fp16Ops_l395[7 : 0];
  assign _zz_accum_int_0_1 = ($signed(_zz_accum_int_0_2) * $signed(_zz_accum_int_0_6));
  assign _zz_accum_int_0 = _zz_accum_int_0_1[31:0];
  assign _zz_accum_int_0_3 = (activeBuf ? _zz_accum_int_0_4 : _zz_accum_int_0_5);
  assign _zz_accum_int_0_2 = {{24{_zz_accum_int_0_3[7]}}, _zz_accum_int_0_3};
  assign _zz_accum_int_0_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l546_93 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_93_1);
  assign _zz__zz_when_Fp16Ops_l546_93_1 = {1'd0, _zz_when_Fp16Ops_l546_92};
  assign _zz__zz_when_Fp16Ops_l546_93_2 = {1'd0, _zz_when_Fp16Ops_l546_92};
  assign _zz__zz_when_Fp16Ops_l546_94 = ((_zz_when_Fp16Ops_l90_212 ? _zz__zz_when_Fp16Ops_l546_94_1 : _zz__zz_when_Fp16Ops_l546_94_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_94_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_94_2);
  assign _zz__zz_when_Fp16Ops_l546_94_2 = {1'd0, _zz_when_Fp16Ops_l546_93};
  assign _zz__zz_when_Fp16Ops_l546_94_3 = {1'd0, _zz_when_Fp16Ops_l546_93};
  assign _zz__zz_when_Fp16Ops_l546_90 = (8'h71 - _zz__zz_when_Fp16Ops_l546_90_1);
  assign _zz__zz_when_Fp16Ops_l546_90_1 = {3'd0, _zz_when_Fp16Ops_l546_94};
  assign _zz__zz_when_Fp16Ops_l546_90_2 = (_zz__zz_when_Fp16Ops_l546_90_3 <<< _zz_when_Fp16Ops_l546_94);
  assign _zz__zz_when_Fp16Ops_l546_90_3 = {1'd0, _zz_when_Fp16Ops_l231_19};
  assign _zz__zz_when_Fp16Ops_l546_90_4 = (_zz__zz_when_Fp16Ops_l546_90_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_90_5 = {3'd0, _zz_when_Fp16Ops_l230_48};
  assign _zz__zz_when_Fp16Ops_l546_98 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_98_1);
  assign _zz__zz_when_Fp16Ops_l546_98_1 = {1'd0, _zz_when_Fp16Ops_l546_97};
  assign _zz__zz_when_Fp16Ops_l546_98_2 = {1'd0, _zz_when_Fp16Ops_l546_97};
  assign _zz__zz_when_Fp16Ops_l546_99 = ((_zz_when_Fp16Ops_l90_219 ? _zz__zz_when_Fp16Ops_l546_99_1 : _zz__zz_when_Fp16Ops_l546_99_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_99_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_99_2);
  assign _zz__zz_when_Fp16Ops_l546_99_2 = {1'd0, _zz_when_Fp16Ops_l546_98};
  assign _zz__zz_when_Fp16Ops_l546_99_3 = {1'd0, _zz_when_Fp16Ops_l546_98};
  assign _zz__zz_when_Fp16Ops_l546_95 = (8'h71 - _zz__zz_when_Fp16Ops_l546_95_1);
  assign _zz__zz_when_Fp16Ops_l546_95_1 = {3'd0, _zz_when_Fp16Ops_l546_99};
  assign _zz__zz_when_Fp16Ops_l546_95_2 = (_zz__zz_when_Fp16Ops_l546_95_3 <<< _zz_when_Fp16Ops_l546_99);
  assign _zz__zz_when_Fp16Ops_l546_95_3 = {1'd0, _zz_when_Fp16Ops_l231_20};
  assign _zz__zz_when_Fp16Ops_l546_95_4 = (_zz__zz_when_Fp16Ops_l546_95_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_95_5 = {3'd0, _zz_when_Fp16Ops_l230_49};
  assign _zz__zz_when_Fp16Ops_l581_29 = {1'd0, _zz_when_Fp16Ops_l581_27};
  assign _zz__zz_when_Fp16Ops_l581_29_2 = _zz_when_Fp16Ops_l581_28;
  assign _zz__zz_when_Fp16Ops_l581_29_1 = {23'd0, _zz__zz_when_Fp16Ops_l581_29_2};
  assign _zz__zz_when_Fp16Ops_l584_9_1 = ($signed(_zz__zz_when_Fp16Ops_l584_9_2) + $signed(_zz__zz_when_Fp16Ops_l584_9_10));
  assign _zz__zz_when_Fp16Ops_l584_9_2 = ($signed(_zz__zz_when_Fp16Ops_l584_9_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l584_9_3 = ($signed(_zz__zz_when_Fp16Ops_l584_9_4) + $signed(_zz__zz_when_Fp16Ops_l584_9_7));
  assign _zz__zz_when_Fp16Ops_l584_9_4 = _zz__zz_when_Fp16Ops_l584_9_5;
  assign _zz__zz_when_Fp16Ops_l584_9_6 = _zz_when_Fp16Ops_l546_90[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_9_5 = {2'd0, _zz__zz_when_Fp16Ops_l584_9_6};
  assign _zz__zz_when_Fp16Ops_l584_9_7 = _zz__zz_when_Fp16Ops_l584_9_8;
  assign _zz__zz_when_Fp16Ops_l584_9_9 = _zz_when_Fp16Ops_l546_95[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_9_8 = {2'd0, _zz__zz_when_Fp16Ops_l584_9_9};
  assign _zz__zz_when_Fp16Ops_l584_9_10 = _zz__zz_when_Fp16Ops_l584_9_11;
  assign _zz__zz_when_Fp16Ops_l584_9_12 = when_Fp16Ops_l568_9;
  assign _zz__zz_when_Fp16Ops_l584_9_11 = {9'd0, _zz__zz_when_Fp16Ops_l584_9_12};
  assign _zz__zz_when_Fp16Ops_l584_9_13 = _zz__zz_when_Fp16Ops_l584_9_14;
  assign _zz__zz_when_Fp16Ops_l584_9_15 = when_Fp16Ops_l581_9;
  assign _zz__zz_when_Fp16Ops_l584_9_14 = {9'd0, _zz__zz_when_Fp16Ops_l584_9_15};
  assign _zz__zz_when_Fp16Ops_l496_27 = _zz_when_Fp16Ops_l584_9[7 : 0];
  assign _zz__zz_when_Fp16Ops_l473_9 = _zz__zz_when_Fp16Ops_l473_9_1;
  assign _zz__zz_when_Fp16Ops_l473_9_2 = _zz_when_Fp16Ops_l496_27[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_9_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_9_2};
  assign _zz__zz_when_Fp16Ops_l499_38_1 = _zz__zz_when_Fp16Ops_l499_38_2;
  assign _zz__zz_when_Fp16Ops_l499_38 = _zz__zz_when_Fp16Ops_l499_38_1[4:0];
  assign _zz__zz_when_Fp16Ops_l499_38_2 = ($signed(6'h0e) - $signed(_zz__zz_when_Fp16Ops_l499_38_3));
  assign _zz__zz_when_Fp16Ops_l499_38_3 = _zz_when_Fp16Ops_l473_9[5:0];
  assign _zz__zz_when_Fp16Ops_l499_43 = (_zz__zz_when_Fp16Ops_l499_43_1 - 33'h000000001);
  assign _zz__zz_when_Fp16Ops_l499_43_1 = (33'h000000001 <<< _zz_when_Fp16Ops_l499_38);
  assign _zz__zz_when_Fp16Ops_l499_45 = {1'd0, _zz_when_Fp16Ops_l499_40};
  assign _zz__zz_when_Fp16Ops_l499_45_2 = (_zz_when_Fp16Ops_l499_41 && ((_zz_when_Fp16Ops_l499_42 || _zz_when_Fp16Ops_l499_43) || _zz_when_Fp16Ops_l499_40[0]));
  assign _zz__zz_when_Fp16Ops_l499_45_1 = {10'd0, _zz__zz_when_Fp16Ops_l499_45_2};
  assign _zz__zz_when_Fp16Ops_l499_47 = _zz__zz_when_Fp16Ops_l499_47_1;
  assign _zz__zz_when_Fp16Ops_l499_47_2 = _zz_when_Fp16Ops_l499_46;
  assign _zz__zz_when_Fp16Ops_l499_47_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_47_2};
  assign _zz__zz_when_Fp16Ops_l230_50 = _zz_when_Fp16Ops_l499_47[4 : 0];
  assign _zz__zz_when_Fp16Ops_l297_8 = (4'b0100 + _zz__zz_when_Fp16Ops_l297_8_1);
  assign _zz__zz_when_Fp16Ops_l297_8_1 = {1'd0, _zz_when_Fp16Ops_l297_7};
  assign _zz__zz_when_Fp16Ops_l297_8_2 = {1'd0, _zz_when_Fp16Ops_l297_7};
  assign _zz__zz_when_Fp16Ops_l297_9 = ((_zz_when_Fp16Ops_l90_226 ? _zz__zz_when_Fp16Ops_l297_9_1 : _zz__zz_when_Fp16Ops_l297_9_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l297_9_1 = (5'h08 + _zz__zz_when_Fp16Ops_l297_9_2);
  assign _zz__zz_when_Fp16Ops_l297_9_2 = {1'd0, _zz_when_Fp16Ops_l297_8};
  assign _zz__zz_when_Fp16Ops_l297_9_3 = {1'd0, _zz_when_Fp16Ops_l297_8};
  assign _zz__zz_when_Fp16Ops_l297_5_1 = (8'h71 - _zz__zz_when_Fp16Ops_l297_5_2);
  assign _zz__zz_when_Fp16Ops_l297_5_2 = {3'd0, _zz_when_Fp16Ops_l297_9};
  assign _zz__zz_when_Fp16Ops_l297_5_3 = (_zz__zz_when_Fp16Ops_l297_5_4 <<< _zz_when_Fp16Ops_l297_9);
  assign _zz__zz_when_Fp16Ops_l297_5_4 = {1'd0, _zz_when_Fp16Ops_l231_21};
  assign _zz__zz_when_Fp16Ops_l297_5_5 = (_zz__zz_when_Fp16Ops_l297_5_6 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l297_5_6 = {3'd0, _zz_when_Fp16Ops_l230_53};
  assign _zz__zz_when_Fp16Ops_l342_5 = {1'd0, _zz_when_Fp16Ops_l342_3};
  assign _zz__zz_when_Fp16Ops_l342_5_1 = {1'd0, _zz_when_Fp16Ops_l342_4};
  assign _zz__zz_when_Fp16Ops_l342_5_2 = {1'd0, _zz_when_Fp16Ops_l342_3};
  assign _zz__zz_when_Fp16Ops_l342_5_3 = {1'd0, _zz_when_Fp16Ops_l342_4};
  assign _zz__zz_when_Fp16Ops_l372_16 = (4'b0100 + _zz__zz_when_Fp16Ops_l372_16_1);
  assign _zz__zz_when_Fp16Ops_l372_16_1 = {1'd0, _zz_when_Fp16Ops_l372_15};
  assign _zz__zz_when_Fp16Ops_l372_16_2 = {1'd0, _zz_when_Fp16Ops_l372_15};
  assign _zz__zz_when_Fp16Ops_l372_17 = (5'h08 + _zz__zz_when_Fp16Ops_l372_17_1);
  assign _zz__zz_when_Fp16Ops_l372_17_1 = {1'd0, _zz_when_Fp16Ops_l372_16};
  assign _zz__zz_when_Fp16Ops_l372_17_2 = {1'd0, _zz_when_Fp16Ops_l372_16};
  assign _zz__zz_when_Fp16Ops_l372_20 = (4'b0100 + _zz__zz_when_Fp16Ops_l372_20_1);
  assign _zz__zz_when_Fp16Ops_l372_20_1 = {1'd0, _zz_when_Fp16Ops_l372_19};
  assign _zz__zz_when_Fp16Ops_l372_20_2 = {1'd0, _zz_when_Fp16Ops_l372_19};
  assign _zz__zz_when_Fp16Ops_l372_21 = (6'h20 + _zz__zz_when_Fp16Ops_l372_21_1);
  assign _zz__zz_when_Fp16Ops_l372_21_2 = (_zz_when_Fp16Ops_l372_18 ? _zz__zz_when_Fp16Ops_l372_21_3 : _zz__zz_when_Fp16Ops_l372_21_5);
  assign _zz__zz_when_Fp16Ops_l372_21_1 = {1'd0, _zz__zz_when_Fp16Ops_l372_21_2};
  assign _zz__zz_when_Fp16Ops_l372_21_3 = (5'h08 + _zz__zz_when_Fp16Ops_l372_21_4);
  assign _zz__zz_when_Fp16Ops_l372_21_4 = {1'd0, _zz_when_Fp16Ops_l372_20};
  assign _zz__zz_when_Fp16Ops_l372_21_5 = {1'd0, _zz_when_Fp16Ops_l372_20};
  assign _zz__zz_when_Fp16Ops_l372_21_6 = (6'h10 + _zz__zz_when_Fp16Ops_l372_21_7);
  assign _zz__zz_when_Fp16Ops_l372_21_7 = {1'd0, _zz_when_Fp16Ops_l372_17};
  assign _zz__zz_when_Fp16Ops_l372_21_8 = {1'd0, _zz_when_Fp16Ops_l372_17};
  assign _zz__zz_when_Fp16Ops_l389_2_2 = (_zz_when_Fp16Ops_l372_21 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l389_2_1 = _zz__zz_when_Fp16Ops_l389_2_2[4:0];
  assign _zz__zz_when_Fp16Ops_l389_2_4 = (6'h19 - _zz_when_Fp16Ops_l372_21);
  assign _zz__zz_when_Fp16Ops_l389_2_3 = _zz__zz_when_Fp16Ops_l389_2_4[4:0];
  assign _zz__zz_when_Fp16Ops_l389_3_2 = _zz_when_Fp16Ops_l389_2[24 : 2];
  assign _zz__zz_when_Fp16Ops_l389_3_1 = {1'd0, _zz__zz_when_Fp16Ops_l389_3_2};
  assign _zz__zz_when_Fp16Ops_l389_3_4 = _zz_when_Fp16Ops_l389_2[1];
  assign _zz__zz_when_Fp16Ops_l389_3_3 = {23'd0, _zz__zz_when_Fp16Ops_l389_3_4};
  assign _zz__zz_when_Fp16Ops_l395_1_1 = ($signed(_zz__zz_when_Fp16Ops_l395_1_2) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l395_1_2 = ($signed(_zz__zz_when_Fp16Ops_l395_1_3) + $signed(_zz__zz_when_Fp16Ops_l395_1_5));
  assign _zz__zz_when_Fp16Ops_l395_1_3 = _zz__zz_when_Fp16Ops_l395_1_4;
  assign _zz__zz_when_Fp16Ops_l395_1_4 = {2'd0, _zz_when_Fp16Ops_l323_6};
  assign _zz__zz_when_Fp16Ops_l395_1_5 = _zz__zz_when_Fp16Ops_l395_1_6;
  assign _zz__zz_when_Fp16Ops_l395_1_6 = {4'd0, _zz_when_Fp16Ops_l372_21};
  assign _zz__zz_when_Fp16Ops_l395_1_7 = _zz__zz_when_Fp16Ops_l395_1_8;
  assign _zz__zz_when_Fp16Ops_l395_1_9 = when_Fp16Ops_l389_1;
  assign _zz__zz_when_Fp16Ops_l395_1_8 = {9'd0, _zz__zz_when_Fp16Ops_l395_1_9};
  assign _zz__zz_accum_fp_1 = _zz_when_Fp16Ops_l395_1[7 : 0];
  assign _zz_accum_int_1_1 = ($signed(_zz_accum_int_1_2) * $signed(_zz_accum_int_1_6));
  assign _zz_accum_int_1 = _zz_accum_int_1_1[31:0];
  assign _zz_accum_int_1_3 = (activeBuf ? _zz_accum_int_1_4 : _zz_accum_int_1_5);
  assign _zz_accum_int_1_2 = {{24{_zz_accum_int_1_3[7]}}, _zz_accum_int_1_3};
  assign _zz_accum_int_1_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l546_103 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_103_1);
  assign _zz__zz_when_Fp16Ops_l546_103_1 = {1'd0, _zz_when_Fp16Ops_l546_102};
  assign _zz__zz_when_Fp16Ops_l546_103_2 = {1'd0, _zz_when_Fp16Ops_l546_102};
  assign _zz__zz_when_Fp16Ops_l546_104 = ((_zz_when_Fp16Ops_l90_246 ? _zz__zz_when_Fp16Ops_l546_104_1 : _zz__zz_when_Fp16Ops_l546_104_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_104_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_104_2);
  assign _zz__zz_when_Fp16Ops_l546_104_2 = {1'd0, _zz_when_Fp16Ops_l546_103};
  assign _zz__zz_when_Fp16Ops_l546_104_3 = {1'd0, _zz_when_Fp16Ops_l546_103};
  assign _zz__zz_when_Fp16Ops_l546_100 = (8'h71 - _zz__zz_when_Fp16Ops_l546_100_1);
  assign _zz__zz_when_Fp16Ops_l546_100_1 = {3'd0, _zz_when_Fp16Ops_l546_104};
  assign _zz__zz_when_Fp16Ops_l546_100_2 = (_zz__zz_when_Fp16Ops_l546_100_3 <<< _zz_when_Fp16Ops_l546_104);
  assign _zz__zz_when_Fp16Ops_l546_100_3 = {1'd0, _zz_when_Fp16Ops_l231_22};
  assign _zz__zz_when_Fp16Ops_l546_100_4 = (_zz__zz_when_Fp16Ops_l546_100_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_100_5 = {3'd0, _zz_when_Fp16Ops_l230_55};
  assign _zz__zz_when_Fp16Ops_l546_108 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_108_1);
  assign _zz__zz_when_Fp16Ops_l546_108_1 = {1'd0, _zz_when_Fp16Ops_l546_107};
  assign _zz__zz_when_Fp16Ops_l546_108_2 = {1'd0, _zz_when_Fp16Ops_l546_107};
  assign _zz__zz_when_Fp16Ops_l546_109 = ((_zz_when_Fp16Ops_l90_253 ? _zz__zz_when_Fp16Ops_l546_109_1 : _zz__zz_when_Fp16Ops_l546_109_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_109_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_109_2);
  assign _zz__zz_when_Fp16Ops_l546_109_2 = {1'd0, _zz_when_Fp16Ops_l546_108};
  assign _zz__zz_when_Fp16Ops_l546_109_3 = {1'd0, _zz_when_Fp16Ops_l546_108};
  assign _zz__zz_when_Fp16Ops_l546_105 = (8'h71 - _zz__zz_when_Fp16Ops_l546_105_1);
  assign _zz__zz_when_Fp16Ops_l546_105_1 = {3'd0, _zz_when_Fp16Ops_l546_109};
  assign _zz__zz_when_Fp16Ops_l546_105_2 = (_zz__zz_when_Fp16Ops_l546_105_3 <<< _zz_when_Fp16Ops_l546_109);
  assign _zz__zz_when_Fp16Ops_l546_105_3 = {1'd0, _zz_when_Fp16Ops_l231_23};
  assign _zz__zz_when_Fp16Ops_l546_105_4 = (_zz__zz_when_Fp16Ops_l546_105_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_105_5 = {3'd0, _zz_when_Fp16Ops_l230_56};
  assign _zz__zz_when_Fp16Ops_l581_32 = {1'd0, _zz_when_Fp16Ops_l581_30};
  assign _zz__zz_when_Fp16Ops_l581_32_2 = _zz_when_Fp16Ops_l581_31;
  assign _zz__zz_when_Fp16Ops_l581_32_1 = {23'd0, _zz__zz_when_Fp16Ops_l581_32_2};
  assign _zz__zz_when_Fp16Ops_l584_10_1 = ($signed(_zz__zz_when_Fp16Ops_l584_10_2) + $signed(_zz__zz_when_Fp16Ops_l584_10_10));
  assign _zz__zz_when_Fp16Ops_l584_10_2 = ($signed(_zz__zz_when_Fp16Ops_l584_10_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l584_10_3 = ($signed(_zz__zz_when_Fp16Ops_l584_10_4) + $signed(_zz__zz_when_Fp16Ops_l584_10_7));
  assign _zz__zz_when_Fp16Ops_l584_10_4 = _zz__zz_when_Fp16Ops_l584_10_5;
  assign _zz__zz_when_Fp16Ops_l584_10_6 = _zz_when_Fp16Ops_l546_100[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_10_5 = {2'd0, _zz__zz_when_Fp16Ops_l584_10_6};
  assign _zz__zz_when_Fp16Ops_l584_10_7 = _zz__zz_when_Fp16Ops_l584_10_8;
  assign _zz__zz_when_Fp16Ops_l584_10_9 = _zz_when_Fp16Ops_l546_105[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_10_8 = {2'd0, _zz__zz_when_Fp16Ops_l584_10_9};
  assign _zz__zz_when_Fp16Ops_l584_10_10 = _zz__zz_when_Fp16Ops_l584_10_11;
  assign _zz__zz_when_Fp16Ops_l584_10_12 = when_Fp16Ops_l568_10;
  assign _zz__zz_when_Fp16Ops_l584_10_11 = {9'd0, _zz__zz_when_Fp16Ops_l584_10_12};
  assign _zz__zz_when_Fp16Ops_l584_10_13 = _zz__zz_when_Fp16Ops_l584_10_14;
  assign _zz__zz_when_Fp16Ops_l584_10_15 = when_Fp16Ops_l581_10;
  assign _zz__zz_when_Fp16Ops_l584_10_14 = {9'd0, _zz__zz_when_Fp16Ops_l584_10_15};
  assign _zz__zz_when_Fp16Ops_l496_30 = _zz_when_Fp16Ops_l584_10[7 : 0];
  assign _zz__zz_when_Fp16Ops_l473_10 = _zz__zz_when_Fp16Ops_l473_10_1;
  assign _zz__zz_when_Fp16Ops_l473_10_2 = _zz_when_Fp16Ops_l496_30[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_10_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_10_2};
  assign _zz__zz_when_Fp16Ops_l499_50_1 = _zz__zz_when_Fp16Ops_l499_50_2;
  assign _zz__zz_when_Fp16Ops_l499_50 = _zz__zz_when_Fp16Ops_l499_50_1[4:0];
  assign _zz__zz_when_Fp16Ops_l499_50_2 = ($signed(6'h0e) - $signed(_zz__zz_when_Fp16Ops_l499_50_3));
  assign _zz__zz_when_Fp16Ops_l499_50_3 = _zz_when_Fp16Ops_l473_10[5:0];
  assign _zz__zz_when_Fp16Ops_l499_55 = (_zz__zz_when_Fp16Ops_l499_55_1 - 33'h000000001);
  assign _zz__zz_when_Fp16Ops_l499_55_1 = (33'h000000001 <<< _zz_when_Fp16Ops_l499_50);
  assign _zz__zz_when_Fp16Ops_l499_57 = {1'd0, _zz_when_Fp16Ops_l499_52};
  assign _zz__zz_when_Fp16Ops_l499_57_2 = (_zz_when_Fp16Ops_l499_53 && ((_zz_when_Fp16Ops_l499_54 || _zz_when_Fp16Ops_l499_55) || _zz_when_Fp16Ops_l499_52[0]));
  assign _zz__zz_when_Fp16Ops_l499_57_1 = {10'd0, _zz__zz_when_Fp16Ops_l499_57_2};
  assign _zz__zz_when_Fp16Ops_l499_59 = _zz__zz_when_Fp16Ops_l499_59_1;
  assign _zz__zz_when_Fp16Ops_l499_59_2 = _zz_when_Fp16Ops_l499_58;
  assign _zz__zz_when_Fp16Ops_l499_59_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_59_2};
  assign _zz__zz_when_Fp16Ops_l230_57 = _zz_when_Fp16Ops_l499_59[4 : 0];
  assign _zz__zz_when_Fp16Ops_l297_13 = (4'b0100 + _zz__zz_when_Fp16Ops_l297_13_1);
  assign _zz__zz_when_Fp16Ops_l297_13_1 = {1'd0, _zz_when_Fp16Ops_l297_12};
  assign _zz__zz_when_Fp16Ops_l297_13_2 = {1'd0, _zz_when_Fp16Ops_l297_12};
  assign _zz__zz_when_Fp16Ops_l297_14 = ((_zz_when_Fp16Ops_l90_260 ? _zz__zz_when_Fp16Ops_l297_14_1 : _zz__zz_when_Fp16Ops_l297_14_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l297_14_1 = (5'h08 + _zz__zz_when_Fp16Ops_l297_14_2);
  assign _zz__zz_when_Fp16Ops_l297_14_2 = {1'd0, _zz_when_Fp16Ops_l297_13};
  assign _zz__zz_when_Fp16Ops_l297_14_3 = {1'd0, _zz_when_Fp16Ops_l297_13};
  assign _zz__zz_when_Fp16Ops_l297_10 = (8'h71 - _zz__zz_when_Fp16Ops_l297_10_1);
  assign _zz__zz_when_Fp16Ops_l297_10_1 = {3'd0, _zz_when_Fp16Ops_l297_14};
  assign _zz__zz_when_Fp16Ops_l297_10_2 = (_zz__zz_when_Fp16Ops_l297_10_3 <<< _zz_when_Fp16Ops_l297_14);
  assign _zz__zz_when_Fp16Ops_l297_10_3 = {1'd0, _zz_when_Fp16Ops_l231_24};
  assign _zz__zz_when_Fp16Ops_l297_10_4 = (_zz__zz_when_Fp16Ops_l297_10_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l297_10_5 = {3'd0, _zz_when_Fp16Ops_l230_60};
  assign _zz__zz_when_Fp16Ops_l342_8 = {1'd0, _zz_when_Fp16Ops_l342_6};
  assign _zz__zz_when_Fp16Ops_l342_8_1 = {1'd0, _zz_when_Fp16Ops_l342_7};
  assign _zz__zz_when_Fp16Ops_l342_8_2 = {1'd0, _zz_when_Fp16Ops_l342_6};
  assign _zz__zz_when_Fp16Ops_l342_8_3 = {1'd0, _zz_when_Fp16Ops_l342_7};
  assign _zz__zz_when_Fp16Ops_l372_27 = (4'b0100 + _zz__zz_when_Fp16Ops_l372_27_1);
  assign _zz__zz_when_Fp16Ops_l372_27_1 = {1'd0, _zz_when_Fp16Ops_l372_26};
  assign _zz__zz_when_Fp16Ops_l372_27_2 = {1'd0, _zz_when_Fp16Ops_l372_26};
  assign _zz__zz_when_Fp16Ops_l372_28 = (5'h08 + _zz__zz_when_Fp16Ops_l372_28_1);
  assign _zz__zz_when_Fp16Ops_l372_28_1 = {1'd0, _zz_when_Fp16Ops_l372_27};
  assign _zz__zz_when_Fp16Ops_l372_28_2 = {1'd0, _zz_when_Fp16Ops_l372_27};
  assign _zz__zz_when_Fp16Ops_l372_31 = (4'b0100 + _zz__zz_when_Fp16Ops_l372_31_1);
  assign _zz__zz_when_Fp16Ops_l372_31_1 = {1'd0, _zz_when_Fp16Ops_l372_30};
  assign _zz__zz_when_Fp16Ops_l372_31_2 = {1'd0, _zz_when_Fp16Ops_l372_30};
  assign _zz__zz_when_Fp16Ops_l372_32 = (6'h20 + _zz__zz_when_Fp16Ops_l372_32_1);
  assign _zz__zz_when_Fp16Ops_l372_32_2 = (_zz_when_Fp16Ops_l372_29 ? _zz__zz_when_Fp16Ops_l372_32_3 : _zz__zz_when_Fp16Ops_l372_32_5);
  assign _zz__zz_when_Fp16Ops_l372_32_1 = {1'd0, _zz__zz_when_Fp16Ops_l372_32_2};
  assign _zz__zz_when_Fp16Ops_l372_32_3 = (5'h08 + _zz__zz_when_Fp16Ops_l372_32_4);
  assign _zz__zz_when_Fp16Ops_l372_32_4 = {1'd0, _zz_when_Fp16Ops_l372_31};
  assign _zz__zz_when_Fp16Ops_l372_32_5 = {1'd0, _zz_when_Fp16Ops_l372_31};
  assign _zz__zz_when_Fp16Ops_l372_32_6 = (6'h10 + _zz__zz_when_Fp16Ops_l372_32_7);
  assign _zz__zz_when_Fp16Ops_l372_32_7 = {1'd0, _zz_when_Fp16Ops_l372_28};
  assign _zz__zz_when_Fp16Ops_l372_32_8 = {1'd0, _zz_when_Fp16Ops_l372_28};
  assign _zz__zz_when_Fp16Ops_l389_4_1 = (_zz_when_Fp16Ops_l372_32 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l389_4 = _zz__zz_when_Fp16Ops_l389_4_1[4:0];
  assign _zz__zz_when_Fp16Ops_l389_4_3 = (6'h19 - _zz_when_Fp16Ops_l372_32);
  assign _zz__zz_when_Fp16Ops_l389_4_2 = _zz__zz_when_Fp16Ops_l389_4_3[4:0];
  assign _zz__zz_when_Fp16Ops_l389_5_1 = _zz_when_Fp16Ops_l389_4[24 : 2];
  assign _zz__zz_when_Fp16Ops_l389_5 = {1'd0, _zz__zz_when_Fp16Ops_l389_5_1};
  assign _zz__zz_when_Fp16Ops_l389_5_3 = _zz_when_Fp16Ops_l389_4[1];
  assign _zz__zz_when_Fp16Ops_l389_5_2 = {23'd0, _zz__zz_when_Fp16Ops_l389_5_3};
  assign _zz__zz_when_Fp16Ops_l395_2_1 = ($signed(_zz__zz_when_Fp16Ops_l395_2_2) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l395_2_2 = ($signed(_zz__zz_when_Fp16Ops_l395_2_3) + $signed(_zz__zz_when_Fp16Ops_l395_2_5));
  assign _zz__zz_when_Fp16Ops_l395_2_3 = _zz__zz_when_Fp16Ops_l395_2_4;
  assign _zz__zz_when_Fp16Ops_l395_2_4 = {2'd0, _zz_when_Fp16Ops_l323_10};
  assign _zz__zz_when_Fp16Ops_l395_2_5 = _zz__zz_when_Fp16Ops_l395_2_6;
  assign _zz__zz_when_Fp16Ops_l395_2_6 = {4'd0, _zz_when_Fp16Ops_l372_32};
  assign _zz__zz_when_Fp16Ops_l395_2_7 = _zz__zz_when_Fp16Ops_l395_2_8;
  assign _zz__zz_when_Fp16Ops_l395_2_9 = when_Fp16Ops_l389_2;
  assign _zz__zz_when_Fp16Ops_l395_2_8 = {9'd0, _zz__zz_when_Fp16Ops_l395_2_9};
  assign _zz__zz_accum_fp_2 = _zz_when_Fp16Ops_l395_2[7 : 0];
  assign _zz_accum_int_2_1 = ($signed(_zz_accum_int_2_2) * $signed(_zz_accum_int_2_6));
  assign _zz_accum_int_2 = _zz_accum_int_2_1[31:0];
  assign _zz_accum_int_2_3 = (activeBuf ? _zz_accum_int_2_4 : _zz_accum_int_2_5);
  assign _zz_accum_int_2_2 = {{24{_zz_accum_int_2_3[7]}}, _zz_accum_int_2_3};
  assign _zz_accum_int_2_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l546_113 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_113_1);
  assign _zz__zz_when_Fp16Ops_l546_113_1 = {1'd0, _zz_when_Fp16Ops_l546_112};
  assign _zz__zz_when_Fp16Ops_l546_113_2 = {1'd0, _zz_when_Fp16Ops_l546_112};
  assign _zz__zz_when_Fp16Ops_l546_114 = ((_zz_when_Fp16Ops_l90_280 ? _zz__zz_when_Fp16Ops_l546_114_1 : _zz__zz_when_Fp16Ops_l546_114_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_114_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_114_2);
  assign _zz__zz_when_Fp16Ops_l546_114_2 = {1'd0, _zz_when_Fp16Ops_l546_113};
  assign _zz__zz_when_Fp16Ops_l546_114_3 = {1'd0, _zz_when_Fp16Ops_l546_113};
  assign _zz__zz_when_Fp16Ops_l546_110 = (8'h71 - _zz__zz_when_Fp16Ops_l546_110_1);
  assign _zz__zz_when_Fp16Ops_l546_110_1 = {3'd0, _zz_when_Fp16Ops_l546_114};
  assign _zz__zz_when_Fp16Ops_l546_110_2 = (_zz__zz_when_Fp16Ops_l546_110_3 <<< _zz_when_Fp16Ops_l546_114);
  assign _zz__zz_when_Fp16Ops_l546_110_3 = {1'd0, _zz_when_Fp16Ops_l231_25};
  assign _zz__zz_when_Fp16Ops_l546_110_4 = (_zz__zz_when_Fp16Ops_l546_110_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_110_5 = {3'd0, _zz_when_Fp16Ops_l230_62};
  assign _zz__zz_when_Fp16Ops_l546_118 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_118_1);
  assign _zz__zz_when_Fp16Ops_l546_118_1 = {1'd0, _zz_when_Fp16Ops_l546_117};
  assign _zz__zz_when_Fp16Ops_l546_118_2 = {1'd0, _zz_when_Fp16Ops_l546_117};
  assign _zz__zz_when_Fp16Ops_l546_119 = ((_zz_when_Fp16Ops_l90_287 ? _zz__zz_when_Fp16Ops_l546_119_1 : _zz__zz_when_Fp16Ops_l546_119_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_119_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_119_2);
  assign _zz__zz_when_Fp16Ops_l546_119_2 = {1'd0, _zz_when_Fp16Ops_l546_118};
  assign _zz__zz_when_Fp16Ops_l546_119_3 = {1'd0, _zz_when_Fp16Ops_l546_118};
  assign _zz__zz_when_Fp16Ops_l546_115 = (8'h71 - _zz__zz_when_Fp16Ops_l546_115_1);
  assign _zz__zz_when_Fp16Ops_l546_115_1 = {3'd0, _zz_when_Fp16Ops_l546_119};
  assign _zz__zz_when_Fp16Ops_l546_115_2 = (_zz__zz_when_Fp16Ops_l546_115_3 <<< _zz_when_Fp16Ops_l546_119);
  assign _zz__zz_when_Fp16Ops_l546_115_3 = {1'd0, _zz_when_Fp16Ops_l231_26};
  assign _zz__zz_when_Fp16Ops_l546_115_4 = (_zz__zz_when_Fp16Ops_l546_115_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_115_5 = {3'd0, _zz_when_Fp16Ops_l230_63};
  assign _zz__zz_when_Fp16Ops_l581_35 = {1'd0, _zz_when_Fp16Ops_l581_33};
  assign _zz__zz_when_Fp16Ops_l581_35_2 = _zz_when_Fp16Ops_l581_34;
  assign _zz__zz_when_Fp16Ops_l581_35_1 = {23'd0, _zz__zz_when_Fp16Ops_l581_35_2};
  assign _zz__zz_when_Fp16Ops_l584_11_1 = ($signed(_zz__zz_when_Fp16Ops_l584_11_2) + $signed(_zz__zz_when_Fp16Ops_l584_11_10));
  assign _zz__zz_when_Fp16Ops_l584_11_2 = ($signed(_zz__zz_when_Fp16Ops_l584_11_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l584_11_3 = ($signed(_zz__zz_when_Fp16Ops_l584_11_4) + $signed(_zz__zz_when_Fp16Ops_l584_11_7));
  assign _zz__zz_when_Fp16Ops_l584_11_4 = _zz__zz_when_Fp16Ops_l584_11_5;
  assign _zz__zz_when_Fp16Ops_l584_11_6 = _zz_when_Fp16Ops_l546_110[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_11_5 = {2'd0, _zz__zz_when_Fp16Ops_l584_11_6};
  assign _zz__zz_when_Fp16Ops_l584_11_7 = _zz__zz_when_Fp16Ops_l584_11_8;
  assign _zz__zz_when_Fp16Ops_l584_11_9 = _zz_when_Fp16Ops_l546_115[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_11_8 = {2'd0, _zz__zz_when_Fp16Ops_l584_11_9};
  assign _zz__zz_when_Fp16Ops_l584_11_10 = _zz__zz_when_Fp16Ops_l584_11_11;
  assign _zz__zz_when_Fp16Ops_l584_11_12 = when_Fp16Ops_l568_11;
  assign _zz__zz_when_Fp16Ops_l584_11_11 = {9'd0, _zz__zz_when_Fp16Ops_l584_11_12};
  assign _zz__zz_when_Fp16Ops_l584_11_13 = _zz__zz_when_Fp16Ops_l584_11_14;
  assign _zz__zz_when_Fp16Ops_l584_11_15 = when_Fp16Ops_l581_11;
  assign _zz__zz_when_Fp16Ops_l584_11_14 = {9'd0, _zz__zz_when_Fp16Ops_l584_11_15};
  assign _zz__zz_when_Fp16Ops_l496_33 = _zz_when_Fp16Ops_l584_11[7 : 0];
  assign _zz__zz_when_Fp16Ops_l473_11 = _zz__zz_when_Fp16Ops_l473_11_1;
  assign _zz__zz_when_Fp16Ops_l473_11_2 = _zz_when_Fp16Ops_l496_33[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_11_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_11_2};
  assign _zz__zz_when_Fp16Ops_l499_62_1 = _zz__zz_when_Fp16Ops_l499_62_2;
  assign _zz__zz_when_Fp16Ops_l499_62 = _zz__zz_when_Fp16Ops_l499_62_1[4:0];
  assign _zz__zz_when_Fp16Ops_l499_62_2 = ($signed(6'h0e) - $signed(_zz__zz_when_Fp16Ops_l499_62_3));
  assign _zz__zz_when_Fp16Ops_l499_62_3 = _zz_when_Fp16Ops_l473_11[5:0];
  assign _zz__zz_when_Fp16Ops_l499_67 = (_zz__zz_when_Fp16Ops_l499_67_1 - 33'h000000001);
  assign _zz__zz_when_Fp16Ops_l499_67_1 = (33'h000000001 <<< _zz_when_Fp16Ops_l499_62);
  assign _zz__zz_when_Fp16Ops_l499_69 = {1'd0, _zz_when_Fp16Ops_l499_64};
  assign _zz__zz_when_Fp16Ops_l499_69_2 = (_zz_when_Fp16Ops_l499_65 && ((_zz_when_Fp16Ops_l499_66 || _zz_when_Fp16Ops_l499_67) || _zz_when_Fp16Ops_l499_64[0]));
  assign _zz__zz_when_Fp16Ops_l499_69_1 = {10'd0, _zz__zz_when_Fp16Ops_l499_69_2};
  assign _zz__zz_when_Fp16Ops_l499_71 = _zz__zz_when_Fp16Ops_l499_71_1;
  assign _zz__zz_when_Fp16Ops_l499_71_2 = _zz_when_Fp16Ops_l499_70;
  assign _zz__zz_when_Fp16Ops_l499_71_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_71_2};
  assign _zz__zz_when_Fp16Ops_l230_64 = _zz_when_Fp16Ops_l499_71[4 : 0];
  assign _zz__zz_when_Fp16Ops_l297_18 = (4'b0100 + _zz__zz_when_Fp16Ops_l297_18_1);
  assign _zz__zz_when_Fp16Ops_l297_18_1 = {1'd0, _zz_when_Fp16Ops_l297_17};
  assign _zz__zz_when_Fp16Ops_l297_18_2 = {1'd0, _zz_when_Fp16Ops_l297_17};
  assign _zz__zz_when_Fp16Ops_l297_19 = ((_zz_when_Fp16Ops_l90_294 ? _zz__zz_when_Fp16Ops_l297_19_1 : _zz__zz_when_Fp16Ops_l297_19_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l297_19_1 = (5'h08 + _zz__zz_when_Fp16Ops_l297_19_2);
  assign _zz__zz_when_Fp16Ops_l297_19_2 = {1'd0, _zz_when_Fp16Ops_l297_18};
  assign _zz__zz_when_Fp16Ops_l297_19_3 = {1'd0, _zz_when_Fp16Ops_l297_18};
  assign _zz__zz_when_Fp16Ops_l297_15 = (8'h71 - _zz__zz_when_Fp16Ops_l297_15_1);
  assign _zz__zz_when_Fp16Ops_l297_15_1 = {3'd0, _zz_when_Fp16Ops_l297_19};
  assign _zz__zz_when_Fp16Ops_l297_15_2 = (_zz__zz_when_Fp16Ops_l297_15_3 <<< _zz_when_Fp16Ops_l297_19);
  assign _zz__zz_when_Fp16Ops_l297_15_3 = {1'd0, _zz_when_Fp16Ops_l231_27};
  assign _zz__zz_when_Fp16Ops_l297_15_4 = (_zz__zz_when_Fp16Ops_l297_15_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l297_15_5 = {3'd0, _zz_when_Fp16Ops_l230_67};
  assign _zz__zz_when_Fp16Ops_l342_11 = {1'd0, _zz_when_Fp16Ops_l342_9};
  assign _zz__zz_when_Fp16Ops_l342_11_1 = {1'd0, _zz_when_Fp16Ops_l342_10};
  assign _zz__zz_when_Fp16Ops_l342_11_2 = {1'd0, _zz_when_Fp16Ops_l342_9};
  assign _zz__zz_when_Fp16Ops_l342_11_3 = {1'd0, _zz_when_Fp16Ops_l342_10};
  assign _zz__zz_when_Fp16Ops_l372_38 = (4'b0100 + _zz__zz_when_Fp16Ops_l372_38_1);
  assign _zz__zz_when_Fp16Ops_l372_38_1 = {1'd0, _zz_when_Fp16Ops_l372_37};
  assign _zz__zz_when_Fp16Ops_l372_38_2 = {1'd0, _zz_when_Fp16Ops_l372_37};
  assign _zz__zz_when_Fp16Ops_l372_39 = (5'h08 + _zz__zz_when_Fp16Ops_l372_39_1);
  assign _zz__zz_when_Fp16Ops_l372_39_1 = {1'd0, _zz_when_Fp16Ops_l372_38};
  assign _zz__zz_when_Fp16Ops_l372_39_2 = {1'd0, _zz_when_Fp16Ops_l372_38};
  assign _zz__zz_when_Fp16Ops_l372_42 = (4'b0100 + _zz__zz_when_Fp16Ops_l372_42_1);
  assign _zz__zz_when_Fp16Ops_l372_42_1 = {1'd0, _zz_when_Fp16Ops_l372_41};
  assign _zz__zz_when_Fp16Ops_l372_42_2 = {1'd0, _zz_when_Fp16Ops_l372_41};
  assign _zz__zz_when_Fp16Ops_l372_43 = (6'h20 + _zz__zz_when_Fp16Ops_l372_43_1);
  assign _zz__zz_when_Fp16Ops_l372_43_2 = (_zz_when_Fp16Ops_l372_40 ? _zz__zz_when_Fp16Ops_l372_43_3 : _zz__zz_when_Fp16Ops_l372_43_5);
  assign _zz__zz_when_Fp16Ops_l372_43_1 = {1'd0, _zz__zz_when_Fp16Ops_l372_43_2};
  assign _zz__zz_when_Fp16Ops_l372_43_3 = (5'h08 + _zz__zz_when_Fp16Ops_l372_43_4);
  assign _zz__zz_when_Fp16Ops_l372_43_4 = {1'd0, _zz_when_Fp16Ops_l372_42};
  assign _zz__zz_when_Fp16Ops_l372_43_5 = {1'd0, _zz_when_Fp16Ops_l372_42};
  assign _zz__zz_when_Fp16Ops_l372_43_6 = (6'h10 + _zz__zz_when_Fp16Ops_l372_43_7);
  assign _zz__zz_when_Fp16Ops_l372_43_7 = {1'd0, _zz_when_Fp16Ops_l372_39};
  assign _zz__zz_when_Fp16Ops_l372_43_8 = {1'd0, _zz_when_Fp16Ops_l372_39};
  assign _zz__zz_when_Fp16Ops_l389_6_1 = (_zz_when_Fp16Ops_l372_43 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l389_6 = _zz__zz_when_Fp16Ops_l389_6_1[4:0];
  assign _zz__zz_when_Fp16Ops_l389_6_3 = (6'h19 - _zz_when_Fp16Ops_l372_43);
  assign _zz__zz_when_Fp16Ops_l389_6_2 = _zz__zz_when_Fp16Ops_l389_6_3[4:0];
  assign _zz__zz_when_Fp16Ops_l389_7_1 = _zz_when_Fp16Ops_l389_6[24 : 2];
  assign _zz__zz_when_Fp16Ops_l389_7 = {1'd0, _zz__zz_when_Fp16Ops_l389_7_1};
  assign _zz__zz_when_Fp16Ops_l389_7_3 = _zz_when_Fp16Ops_l389_6[1];
  assign _zz__zz_when_Fp16Ops_l389_7_2 = {23'd0, _zz__zz_when_Fp16Ops_l389_7_3};
  assign _zz__zz_when_Fp16Ops_l395_3_1 = ($signed(_zz__zz_when_Fp16Ops_l395_3_2) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l395_3_2 = ($signed(_zz__zz_when_Fp16Ops_l395_3_3) + $signed(_zz__zz_when_Fp16Ops_l395_3_5));
  assign _zz__zz_when_Fp16Ops_l395_3_3 = _zz__zz_when_Fp16Ops_l395_3_4;
  assign _zz__zz_when_Fp16Ops_l395_3_4 = {2'd0, _zz_when_Fp16Ops_l323_14};
  assign _zz__zz_when_Fp16Ops_l395_3_5 = _zz__zz_when_Fp16Ops_l395_3_6;
  assign _zz__zz_when_Fp16Ops_l395_3_6 = {4'd0, _zz_when_Fp16Ops_l372_43};
  assign _zz__zz_when_Fp16Ops_l395_3_7 = _zz__zz_when_Fp16Ops_l395_3_8;
  assign _zz__zz_when_Fp16Ops_l395_3_9 = when_Fp16Ops_l389_3;
  assign _zz__zz_when_Fp16Ops_l395_3_8 = {9'd0, _zz__zz_when_Fp16Ops_l395_3_9};
  assign _zz__zz_accum_fp_3 = _zz_when_Fp16Ops_l395_3[7 : 0];
  assign _zz_accum_int_3_1 = ($signed(_zz_accum_int_3_2) * $signed(_zz_accum_int_3_6));
  assign _zz_accum_int_3 = _zz_accum_int_3_1[31:0];
  assign _zz_accum_int_3_3 = (activeBuf ? _zz_accum_int_3_4 : _zz_accum_int_3_5);
  assign _zz_accum_int_3_2 = {{24{_zz_accum_int_3_3[7]}}, _zz_accum_int_3_3};
  assign _zz_accum_int_3_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l546_123 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_123_1);
  assign _zz__zz_when_Fp16Ops_l546_123_1 = {1'd0, _zz_when_Fp16Ops_l546_122};
  assign _zz__zz_when_Fp16Ops_l546_123_2 = {1'd0, _zz_when_Fp16Ops_l546_122};
  assign _zz__zz_when_Fp16Ops_l546_124 = ((_zz_when_Fp16Ops_l90_314 ? _zz__zz_when_Fp16Ops_l546_124_1 : _zz__zz_when_Fp16Ops_l546_124_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_124_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_124_2);
  assign _zz__zz_when_Fp16Ops_l546_124_2 = {1'd0, _zz_when_Fp16Ops_l546_123};
  assign _zz__zz_when_Fp16Ops_l546_124_3 = {1'd0, _zz_when_Fp16Ops_l546_123};
  assign _zz__zz_when_Fp16Ops_l546_120 = (8'h71 - _zz__zz_when_Fp16Ops_l546_120_1);
  assign _zz__zz_when_Fp16Ops_l546_120_1 = {3'd0, _zz_when_Fp16Ops_l546_124};
  assign _zz__zz_when_Fp16Ops_l546_120_2 = (_zz__zz_when_Fp16Ops_l546_120_3 <<< _zz_when_Fp16Ops_l546_124);
  assign _zz__zz_when_Fp16Ops_l546_120_3 = {1'd0, _zz_when_Fp16Ops_l231_28};
  assign _zz__zz_when_Fp16Ops_l546_120_4 = (_zz__zz_when_Fp16Ops_l546_120_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_120_5 = {3'd0, _zz_when_Fp16Ops_l230_69};
  assign _zz__zz_when_Fp16Ops_l546_128 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_128_1);
  assign _zz__zz_when_Fp16Ops_l546_128_1 = {1'd0, _zz_when_Fp16Ops_l546_127};
  assign _zz__zz_when_Fp16Ops_l546_128_2 = {1'd0, _zz_when_Fp16Ops_l546_127};
  assign _zz__zz_when_Fp16Ops_l546_129 = ((_zz_when_Fp16Ops_l90_321 ? _zz__zz_when_Fp16Ops_l546_129_1 : _zz__zz_when_Fp16Ops_l546_129_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_129_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_129_2);
  assign _zz__zz_when_Fp16Ops_l546_129_2 = {1'd0, _zz_when_Fp16Ops_l546_128};
  assign _zz__zz_when_Fp16Ops_l546_129_3 = {1'd0, _zz_when_Fp16Ops_l546_128};
  assign _zz__zz_when_Fp16Ops_l546_125 = (8'h71 - _zz__zz_when_Fp16Ops_l546_125_1);
  assign _zz__zz_when_Fp16Ops_l546_125_1 = {3'd0, _zz_when_Fp16Ops_l546_129};
  assign _zz__zz_when_Fp16Ops_l546_125_2 = (_zz__zz_when_Fp16Ops_l546_125_3 <<< _zz_when_Fp16Ops_l546_129);
  assign _zz__zz_when_Fp16Ops_l546_125_3 = {1'd0, _zz_when_Fp16Ops_l231_29};
  assign _zz__zz_when_Fp16Ops_l546_125_4 = (_zz__zz_when_Fp16Ops_l546_125_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_125_5 = {3'd0, _zz_when_Fp16Ops_l230_70};
  assign _zz__zz_when_Fp16Ops_l581_38 = {1'd0, _zz_when_Fp16Ops_l581_36};
  assign _zz__zz_when_Fp16Ops_l581_38_2 = _zz_when_Fp16Ops_l581_37;
  assign _zz__zz_when_Fp16Ops_l581_38_1 = {23'd0, _zz__zz_when_Fp16Ops_l581_38_2};
  assign _zz__zz_when_Fp16Ops_l584_12_1 = ($signed(_zz__zz_when_Fp16Ops_l584_12_2) + $signed(_zz__zz_when_Fp16Ops_l584_12_10));
  assign _zz__zz_when_Fp16Ops_l584_12_2 = ($signed(_zz__zz_when_Fp16Ops_l584_12_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l584_12_3 = ($signed(_zz__zz_when_Fp16Ops_l584_12_4) + $signed(_zz__zz_when_Fp16Ops_l584_12_7));
  assign _zz__zz_when_Fp16Ops_l584_12_4 = _zz__zz_when_Fp16Ops_l584_12_5;
  assign _zz__zz_when_Fp16Ops_l584_12_6 = _zz_when_Fp16Ops_l546_120[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_12_5 = {2'd0, _zz__zz_when_Fp16Ops_l584_12_6};
  assign _zz__zz_when_Fp16Ops_l584_12_7 = _zz__zz_when_Fp16Ops_l584_12_8;
  assign _zz__zz_when_Fp16Ops_l584_12_9 = _zz_when_Fp16Ops_l546_125[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_12_8 = {2'd0, _zz__zz_when_Fp16Ops_l584_12_9};
  assign _zz__zz_when_Fp16Ops_l584_12_10 = _zz__zz_when_Fp16Ops_l584_12_11;
  assign _zz__zz_when_Fp16Ops_l584_12_12 = when_Fp16Ops_l568_12;
  assign _zz__zz_when_Fp16Ops_l584_12_11 = {9'd0, _zz__zz_when_Fp16Ops_l584_12_12};
  assign _zz__zz_when_Fp16Ops_l584_12_13 = _zz__zz_when_Fp16Ops_l584_12_14;
  assign _zz__zz_when_Fp16Ops_l584_12_15 = when_Fp16Ops_l581_12;
  assign _zz__zz_when_Fp16Ops_l584_12_14 = {9'd0, _zz__zz_when_Fp16Ops_l584_12_15};
  assign _zz__zz_when_Fp16Ops_l496_36 = _zz_when_Fp16Ops_l584_12[7 : 0];
  assign _zz__zz_when_Fp16Ops_l473_12 = _zz__zz_when_Fp16Ops_l473_12_1;
  assign _zz__zz_when_Fp16Ops_l473_12_2 = _zz_when_Fp16Ops_l496_36[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_12_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_12_2};
  assign _zz__zz_when_Fp16Ops_l499_74_1 = _zz__zz_when_Fp16Ops_l499_74_2;
  assign _zz__zz_when_Fp16Ops_l499_74 = _zz__zz_when_Fp16Ops_l499_74_1[4:0];
  assign _zz__zz_when_Fp16Ops_l499_74_2 = ($signed(6'h0e) - $signed(_zz__zz_when_Fp16Ops_l499_74_3));
  assign _zz__zz_when_Fp16Ops_l499_74_3 = _zz_when_Fp16Ops_l473_12[5:0];
  assign _zz__zz_when_Fp16Ops_l499_79 = (_zz__zz_when_Fp16Ops_l499_79_1 - 33'h000000001);
  assign _zz__zz_when_Fp16Ops_l499_79_1 = (33'h000000001 <<< _zz_when_Fp16Ops_l499_74);
  assign _zz__zz_when_Fp16Ops_l499_81 = {1'd0, _zz_when_Fp16Ops_l499_76};
  assign _zz__zz_when_Fp16Ops_l499_81_2 = (_zz_when_Fp16Ops_l499_77 && ((_zz_when_Fp16Ops_l499_78 || _zz_when_Fp16Ops_l499_79) || _zz_when_Fp16Ops_l499_76[0]));
  assign _zz__zz_when_Fp16Ops_l499_81_1 = {10'd0, _zz__zz_when_Fp16Ops_l499_81_2};
  assign _zz__zz_when_Fp16Ops_l499_83 = _zz__zz_when_Fp16Ops_l499_83_1;
  assign _zz__zz_when_Fp16Ops_l499_83_2 = _zz_when_Fp16Ops_l499_82;
  assign _zz__zz_when_Fp16Ops_l499_83_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_83_2};
  assign _zz__zz_when_Fp16Ops_l230_71 = _zz_when_Fp16Ops_l499_83[4 : 0];
  assign _zz__zz_when_Fp16Ops_l297_23 = (4'b0100 + _zz__zz_when_Fp16Ops_l297_23_1);
  assign _zz__zz_when_Fp16Ops_l297_23_1 = {1'd0, _zz_when_Fp16Ops_l297_22};
  assign _zz__zz_when_Fp16Ops_l297_23_2 = {1'd0, _zz_when_Fp16Ops_l297_22};
  assign _zz__zz_when_Fp16Ops_l297_24 = ((_zz_when_Fp16Ops_l90_328 ? _zz__zz_when_Fp16Ops_l297_24_1 : _zz__zz_when_Fp16Ops_l297_24_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l297_24_1 = (5'h08 + _zz__zz_when_Fp16Ops_l297_24_2);
  assign _zz__zz_when_Fp16Ops_l297_24_2 = {1'd0, _zz_when_Fp16Ops_l297_23};
  assign _zz__zz_when_Fp16Ops_l297_24_3 = {1'd0, _zz_when_Fp16Ops_l297_23};
  assign _zz__zz_when_Fp16Ops_l297_20 = (8'h71 - _zz__zz_when_Fp16Ops_l297_20_1);
  assign _zz__zz_when_Fp16Ops_l297_20_1 = {3'd0, _zz_when_Fp16Ops_l297_24};
  assign _zz__zz_when_Fp16Ops_l297_20_2 = (_zz__zz_when_Fp16Ops_l297_20_3 <<< _zz_when_Fp16Ops_l297_24);
  assign _zz__zz_when_Fp16Ops_l297_20_3 = {1'd0, _zz_when_Fp16Ops_l231_30};
  assign _zz__zz_when_Fp16Ops_l297_20_4 = (_zz__zz_when_Fp16Ops_l297_20_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l297_20_5 = {3'd0, _zz_when_Fp16Ops_l230_74};
  assign _zz__zz_when_Fp16Ops_l342_14 = {1'd0, _zz_when_Fp16Ops_l342_12};
  assign _zz__zz_when_Fp16Ops_l342_14_1 = {1'd0, _zz_when_Fp16Ops_l342_13};
  assign _zz__zz_when_Fp16Ops_l342_14_2 = {1'd0, _zz_when_Fp16Ops_l342_12};
  assign _zz__zz_when_Fp16Ops_l342_14_3 = {1'd0, _zz_when_Fp16Ops_l342_13};
  assign _zz__zz_when_Fp16Ops_l372_49 = (4'b0100 + _zz__zz_when_Fp16Ops_l372_49_1);
  assign _zz__zz_when_Fp16Ops_l372_49_1 = {1'd0, _zz_when_Fp16Ops_l372_48};
  assign _zz__zz_when_Fp16Ops_l372_49_2 = {1'd0, _zz_when_Fp16Ops_l372_48};
  assign _zz__zz_when_Fp16Ops_l372_50 = (5'h08 + _zz__zz_when_Fp16Ops_l372_50_1);
  assign _zz__zz_when_Fp16Ops_l372_50_1 = {1'd0, _zz_when_Fp16Ops_l372_49};
  assign _zz__zz_when_Fp16Ops_l372_50_2 = {1'd0, _zz_when_Fp16Ops_l372_49};
  assign _zz__zz_when_Fp16Ops_l372_53 = (4'b0100 + _zz__zz_when_Fp16Ops_l372_53_1);
  assign _zz__zz_when_Fp16Ops_l372_53_1 = {1'd0, _zz_when_Fp16Ops_l372_52};
  assign _zz__zz_when_Fp16Ops_l372_53_2 = {1'd0, _zz_when_Fp16Ops_l372_52};
  assign _zz__zz_when_Fp16Ops_l372_54 = (6'h20 + _zz__zz_when_Fp16Ops_l372_54_1);
  assign _zz__zz_when_Fp16Ops_l372_54_2 = (_zz_when_Fp16Ops_l372_51 ? _zz__zz_when_Fp16Ops_l372_54_3 : _zz__zz_when_Fp16Ops_l372_54_5);
  assign _zz__zz_when_Fp16Ops_l372_54_1 = {1'd0, _zz__zz_when_Fp16Ops_l372_54_2};
  assign _zz__zz_when_Fp16Ops_l372_54_3 = (5'h08 + _zz__zz_when_Fp16Ops_l372_54_4);
  assign _zz__zz_when_Fp16Ops_l372_54_4 = {1'd0, _zz_when_Fp16Ops_l372_53};
  assign _zz__zz_when_Fp16Ops_l372_54_5 = {1'd0, _zz_when_Fp16Ops_l372_53};
  assign _zz__zz_when_Fp16Ops_l372_54_6 = (6'h10 + _zz__zz_when_Fp16Ops_l372_54_7);
  assign _zz__zz_when_Fp16Ops_l372_54_7 = {1'd0, _zz_when_Fp16Ops_l372_50};
  assign _zz__zz_when_Fp16Ops_l372_54_8 = {1'd0, _zz_when_Fp16Ops_l372_50};
  assign _zz__zz_when_Fp16Ops_l389_8_1 = (_zz_when_Fp16Ops_l372_54 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l389_8 = _zz__zz_when_Fp16Ops_l389_8_1[4:0];
  assign _zz__zz_when_Fp16Ops_l389_8_3 = (6'h19 - _zz_when_Fp16Ops_l372_54);
  assign _zz__zz_when_Fp16Ops_l389_8_2 = _zz__zz_when_Fp16Ops_l389_8_3[4:0];
  assign _zz__zz_when_Fp16Ops_l389_9_1 = _zz_when_Fp16Ops_l389_8[24 : 2];
  assign _zz__zz_when_Fp16Ops_l389_9 = {1'd0, _zz__zz_when_Fp16Ops_l389_9_1};
  assign _zz__zz_when_Fp16Ops_l389_9_3 = _zz_when_Fp16Ops_l389_8[1];
  assign _zz__zz_when_Fp16Ops_l389_9_2 = {23'd0, _zz__zz_when_Fp16Ops_l389_9_3};
  assign _zz__zz_when_Fp16Ops_l395_4_1 = ($signed(_zz__zz_when_Fp16Ops_l395_4_2) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l395_4_2 = ($signed(_zz__zz_when_Fp16Ops_l395_4_3) + $signed(_zz__zz_when_Fp16Ops_l395_4_5));
  assign _zz__zz_when_Fp16Ops_l395_4_3 = _zz__zz_when_Fp16Ops_l395_4_4;
  assign _zz__zz_when_Fp16Ops_l395_4_4 = {2'd0, _zz_when_Fp16Ops_l323_18};
  assign _zz__zz_when_Fp16Ops_l395_4_5 = _zz__zz_when_Fp16Ops_l395_4_6;
  assign _zz__zz_when_Fp16Ops_l395_4_6 = {4'd0, _zz_when_Fp16Ops_l372_54};
  assign _zz__zz_when_Fp16Ops_l395_4_7 = _zz__zz_when_Fp16Ops_l395_4_8;
  assign _zz__zz_when_Fp16Ops_l395_4_9 = when_Fp16Ops_l389_4;
  assign _zz__zz_when_Fp16Ops_l395_4_8 = {9'd0, _zz__zz_when_Fp16Ops_l395_4_9};
  assign _zz__zz_accum_fp_4 = _zz_when_Fp16Ops_l395_4[7 : 0];
  assign _zz_accum_int_4_1 = ($signed(_zz_accum_int_4_2) * $signed(_zz_accum_int_4_6));
  assign _zz_accum_int_4 = _zz_accum_int_4_1[31:0];
  assign _zz_accum_int_4_3 = (activeBuf ? _zz_accum_int_4_4 : _zz_accum_int_4_5);
  assign _zz_accum_int_4_2 = {{24{_zz_accum_int_4_3[7]}}, _zz_accum_int_4_3};
  assign _zz_accum_int_4_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l546_133 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_133_1);
  assign _zz__zz_when_Fp16Ops_l546_133_1 = {1'd0, _zz_when_Fp16Ops_l546_132};
  assign _zz__zz_when_Fp16Ops_l546_133_2 = {1'd0, _zz_when_Fp16Ops_l546_132};
  assign _zz__zz_when_Fp16Ops_l546_134 = ((_zz_when_Fp16Ops_l90_348 ? _zz__zz_when_Fp16Ops_l546_134_1 : _zz__zz_when_Fp16Ops_l546_134_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_134_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_134_2);
  assign _zz__zz_when_Fp16Ops_l546_134_2 = {1'd0, _zz_when_Fp16Ops_l546_133};
  assign _zz__zz_when_Fp16Ops_l546_134_3 = {1'd0, _zz_when_Fp16Ops_l546_133};
  assign _zz__zz_when_Fp16Ops_l546_130 = (8'h71 - _zz__zz_when_Fp16Ops_l546_130_1);
  assign _zz__zz_when_Fp16Ops_l546_130_1 = {3'd0, _zz_when_Fp16Ops_l546_134};
  assign _zz__zz_when_Fp16Ops_l546_130_2 = (_zz__zz_when_Fp16Ops_l546_130_3 <<< _zz_when_Fp16Ops_l546_134);
  assign _zz__zz_when_Fp16Ops_l546_130_3 = {1'd0, _zz_when_Fp16Ops_l231_31};
  assign _zz__zz_when_Fp16Ops_l546_130_4 = (_zz__zz_when_Fp16Ops_l546_130_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_130_5 = {3'd0, _zz_when_Fp16Ops_l230_76};
  assign _zz__zz_when_Fp16Ops_l546_138 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_138_1);
  assign _zz__zz_when_Fp16Ops_l546_138_1 = {1'd0, _zz_when_Fp16Ops_l546_137};
  assign _zz__zz_when_Fp16Ops_l546_138_2 = {1'd0, _zz_when_Fp16Ops_l546_137};
  assign _zz__zz_when_Fp16Ops_l546_139 = ((_zz_when_Fp16Ops_l90_355 ? _zz__zz_when_Fp16Ops_l546_139_1 : _zz__zz_when_Fp16Ops_l546_139_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_139_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_139_2);
  assign _zz__zz_when_Fp16Ops_l546_139_2 = {1'd0, _zz_when_Fp16Ops_l546_138};
  assign _zz__zz_when_Fp16Ops_l546_139_3 = {1'd0, _zz_when_Fp16Ops_l546_138};
  assign _zz__zz_when_Fp16Ops_l546_135 = (8'h71 - _zz__zz_when_Fp16Ops_l546_135_1);
  assign _zz__zz_when_Fp16Ops_l546_135_1 = {3'd0, _zz_when_Fp16Ops_l546_139};
  assign _zz__zz_when_Fp16Ops_l546_135_2 = (_zz__zz_when_Fp16Ops_l546_135_3 <<< _zz_when_Fp16Ops_l546_139);
  assign _zz__zz_when_Fp16Ops_l546_135_3 = {1'd0, _zz_when_Fp16Ops_l231_32};
  assign _zz__zz_when_Fp16Ops_l546_135_4 = (_zz__zz_when_Fp16Ops_l546_135_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_135_5 = {3'd0, _zz_when_Fp16Ops_l230_77};
  assign _zz__zz_when_Fp16Ops_l581_41 = {1'd0, _zz_when_Fp16Ops_l581_39};
  assign _zz__zz_when_Fp16Ops_l581_41_2 = _zz_when_Fp16Ops_l581_40;
  assign _zz__zz_when_Fp16Ops_l581_41_1 = {23'd0, _zz__zz_when_Fp16Ops_l581_41_2};
  assign _zz__zz_when_Fp16Ops_l584_13_1 = ($signed(_zz__zz_when_Fp16Ops_l584_13_2) + $signed(_zz__zz_when_Fp16Ops_l584_13_10));
  assign _zz__zz_when_Fp16Ops_l584_13_2 = ($signed(_zz__zz_when_Fp16Ops_l584_13_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l584_13_3 = ($signed(_zz__zz_when_Fp16Ops_l584_13_4) + $signed(_zz__zz_when_Fp16Ops_l584_13_7));
  assign _zz__zz_when_Fp16Ops_l584_13_4 = _zz__zz_when_Fp16Ops_l584_13_5;
  assign _zz__zz_when_Fp16Ops_l584_13_6 = _zz_when_Fp16Ops_l546_130[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_13_5 = {2'd0, _zz__zz_when_Fp16Ops_l584_13_6};
  assign _zz__zz_when_Fp16Ops_l584_13_7 = _zz__zz_when_Fp16Ops_l584_13_8;
  assign _zz__zz_when_Fp16Ops_l584_13_9 = _zz_when_Fp16Ops_l546_135[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_13_8 = {2'd0, _zz__zz_when_Fp16Ops_l584_13_9};
  assign _zz__zz_when_Fp16Ops_l584_13_10 = _zz__zz_when_Fp16Ops_l584_13_11;
  assign _zz__zz_when_Fp16Ops_l584_13_12 = when_Fp16Ops_l568_13;
  assign _zz__zz_when_Fp16Ops_l584_13_11 = {9'd0, _zz__zz_when_Fp16Ops_l584_13_12};
  assign _zz__zz_when_Fp16Ops_l584_13_13 = _zz__zz_when_Fp16Ops_l584_13_14;
  assign _zz__zz_when_Fp16Ops_l584_13_15 = when_Fp16Ops_l581_13;
  assign _zz__zz_when_Fp16Ops_l584_13_14 = {9'd0, _zz__zz_when_Fp16Ops_l584_13_15};
  assign _zz__zz_when_Fp16Ops_l496_39 = _zz_when_Fp16Ops_l584_13[7 : 0];
  assign _zz__zz_when_Fp16Ops_l473_13 = _zz__zz_when_Fp16Ops_l473_13_1;
  assign _zz__zz_when_Fp16Ops_l473_13_2 = _zz_when_Fp16Ops_l496_39[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_13_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_13_2};
  assign _zz__zz_when_Fp16Ops_l499_86_1 = _zz__zz_when_Fp16Ops_l499_86_2;
  assign _zz__zz_when_Fp16Ops_l499_86 = _zz__zz_when_Fp16Ops_l499_86_1[4:0];
  assign _zz__zz_when_Fp16Ops_l499_86_2 = ($signed(6'h0e) - $signed(_zz__zz_when_Fp16Ops_l499_86_3));
  assign _zz__zz_when_Fp16Ops_l499_86_3 = _zz_when_Fp16Ops_l473_13[5:0];
  assign _zz__zz_when_Fp16Ops_l499_91 = (_zz__zz_when_Fp16Ops_l499_91_1 - 33'h000000001);
  assign _zz__zz_when_Fp16Ops_l499_91_1 = (33'h000000001 <<< _zz_when_Fp16Ops_l499_86);
  assign _zz__zz_when_Fp16Ops_l499_93 = {1'd0, _zz_when_Fp16Ops_l499_88};
  assign _zz__zz_when_Fp16Ops_l499_93_2 = (_zz_when_Fp16Ops_l499_89 && ((_zz_when_Fp16Ops_l499_90 || _zz_when_Fp16Ops_l499_91) || _zz_when_Fp16Ops_l499_88[0]));
  assign _zz__zz_when_Fp16Ops_l499_93_1 = {10'd0, _zz__zz_when_Fp16Ops_l499_93_2};
  assign _zz__zz_when_Fp16Ops_l499_95 = _zz__zz_when_Fp16Ops_l499_95_1;
  assign _zz__zz_when_Fp16Ops_l499_95_2 = _zz_when_Fp16Ops_l499_94;
  assign _zz__zz_when_Fp16Ops_l499_95_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_95_2};
  assign _zz__zz_when_Fp16Ops_l230_78 = _zz_when_Fp16Ops_l499_95[4 : 0];
  assign _zz__zz_when_Fp16Ops_l297_28 = (4'b0100 + _zz__zz_when_Fp16Ops_l297_28_1);
  assign _zz__zz_when_Fp16Ops_l297_28_1 = {1'd0, _zz_when_Fp16Ops_l297_27};
  assign _zz__zz_when_Fp16Ops_l297_28_2 = {1'd0, _zz_when_Fp16Ops_l297_27};
  assign _zz__zz_when_Fp16Ops_l297_29 = ((_zz_when_Fp16Ops_l90_362 ? _zz__zz_when_Fp16Ops_l297_29_1 : _zz__zz_when_Fp16Ops_l297_29_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l297_29_1 = (5'h08 + _zz__zz_when_Fp16Ops_l297_29_2);
  assign _zz__zz_when_Fp16Ops_l297_29_2 = {1'd0, _zz_when_Fp16Ops_l297_28};
  assign _zz__zz_when_Fp16Ops_l297_29_3 = {1'd0, _zz_when_Fp16Ops_l297_28};
  assign _zz__zz_when_Fp16Ops_l297_25 = (8'h71 - _zz__zz_when_Fp16Ops_l297_25_1);
  assign _zz__zz_when_Fp16Ops_l297_25_1 = {3'd0, _zz_when_Fp16Ops_l297_29};
  assign _zz__zz_when_Fp16Ops_l297_25_2 = (_zz__zz_when_Fp16Ops_l297_25_3 <<< _zz_when_Fp16Ops_l297_29);
  assign _zz__zz_when_Fp16Ops_l297_25_3 = {1'd0, _zz_when_Fp16Ops_l231_33};
  assign _zz__zz_when_Fp16Ops_l297_25_4 = (_zz__zz_when_Fp16Ops_l297_25_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l297_25_5 = {3'd0, _zz_when_Fp16Ops_l230_81};
  assign _zz__zz_when_Fp16Ops_l342_17 = {1'd0, _zz_when_Fp16Ops_l342_15};
  assign _zz__zz_when_Fp16Ops_l342_17_1 = {1'd0, _zz_when_Fp16Ops_l342_16};
  assign _zz__zz_when_Fp16Ops_l342_17_2 = {1'd0, _zz_when_Fp16Ops_l342_15};
  assign _zz__zz_when_Fp16Ops_l342_17_3 = {1'd0, _zz_when_Fp16Ops_l342_16};
  assign _zz__zz_when_Fp16Ops_l372_60 = (4'b0100 + _zz__zz_when_Fp16Ops_l372_60_1);
  assign _zz__zz_when_Fp16Ops_l372_60_1 = {1'd0, _zz_when_Fp16Ops_l372_59};
  assign _zz__zz_when_Fp16Ops_l372_60_2 = {1'd0, _zz_when_Fp16Ops_l372_59};
  assign _zz__zz_when_Fp16Ops_l372_61 = (5'h08 + _zz__zz_when_Fp16Ops_l372_61_1);
  assign _zz__zz_when_Fp16Ops_l372_61_1 = {1'd0, _zz_when_Fp16Ops_l372_60};
  assign _zz__zz_when_Fp16Ops_l372_61_2 = {1'd0, _zz_when_Fp16Ops_l372_60};
  assign _zz__zz_when_Fp16Ops_l372_64 = (4'b0100 + _zz__zz_when_Fp16Ops_l372_64_1);
  assign _zz__zz_when_Fp16Ops_l372_64_1 = {1'd0, _zz_when_Fp16Ops_l372_63};
  assign _zz__zz_when_Fp16Ops_l372_64_2 = {1'd0, _zz_when_Fp16Ops_l372_63};
  assign _zz__zz_when_Fp16Ops_l372_65 = (6'h20 + _zz__zz_when_Fp16Ops_l372_65_1);
  assign _zz__zz_when_Fp16Ops_l372_65_2 = (_zz_when_Fp16Ops_l372_62 ? _zz__zz_when_Fp16Ops_l372_65_3 : _zz__zz_when_Fp16Ops_l372_65_5);
  assign _zz__zz_when_Fp16Ops_l372_65_1 = {1'd0, _zz__zz_when_Fp16Ops_l372_65_2};
  assign _zz__zz_when_Fp16Ops_l372_65_3 = (5'h08 + _zz__zz_when_Fp16Ops_l372_65_4);
  assign _zz__zz_when_Fp16Ops_l372_65_4 = {1'd0, _zz_when_Fp16Ops_l372_64};
  assign _zz__zz_when_Fp16Ops_l372_65_5 = {1'd0, _zz_when_Fp16Ops_l372_64};
  assign _zz__zz_when_Fp16Ops_l372_65_6 = (6'h10 + _zz__zz_when_Fp16Ops_l372_65_7);
  assign _zz__zz_when_Fp16Ops_l372_65_7 = {1'd0, _zz_when_Fp16Ops_l372_61};
  assign _zz__zz_when_Fp16Ops_l372_65_8 = {1'd0, _zz_when_Fp16Ops_l372_61};
  assign _zz__zz_when_Fp16Ops_l389_10_1 = (_zz_when_Fp16Ops_l372_65 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l389_10 = _zz__zz_when_Fp16Ops_l389_10_1[4:0];
  assign _zz__zz_when_Fp16Ops_l389_10_3 = (6'h19 - _zz_when_Fp16Ops_l372_65);
  assign _zz__zz_when_Fp16Ops_l389_10_2 = _zz__zz_when_Fp16Ops_l389_10_3[4:0];
  assign _zz__zz_when_Fp16Ops_l389_11_1 = _zz_when_Fp16Ops_l389_10[24 : 2];
  assign _zz__zz_when_Fp16Ops_l389_11 = {1'd0, _zz__zz_when_Fp16Ops_l389_11_1};
  assign _zz__zz_when_Fp16Ops_l389_11_3 = _zz_when_Fp16Ops_l389_10[1];
  assign _zz__zz_when_Fp16Ops_l389_11_2 = {23'd0, _zz__zz_when_Fp16Ops_l389_11_3};
  assign _zz__zz_when_Fp16Ops_l395_5_1 = ($signed(_zz__zz_when_Fp16Ops_l395_5_2) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l395_5_2 = ($signed(_zz__zz_when_Fp16Ops_l395_5_3) + $signed(_zz__zz_when_Fp16Ops_l395_5_5));
  assign _zz__zz_when_Fp16Ops_l395_5_3 = _zz__zz_when_Fp16Ops_l395_5_4;
  assign _zz__zz_when_Fp16Ops_l395_5_4 = {2'd0, _zz_when_Fp16Ops_l323_22};
  assign _zz__zz_when_Fp16Ops_l395_5_5 = _zz__zz_when_Fp16Ops_l395_5_6;
  assign _zz__zz_when_Fp16Ops_l395_5_6 = {4'd0, _zz_when_Fp16Ops_l372_65};
  assign _zz__zz_when_Fp16Ops_l395_5_7 = _zz__zz_when_Fp16Ops_l395_5_8;
  assign _zz__zz_when_Fp16Ops_l395_5_9 = when_Fp16Ops_l389_5;
  assign _zz__zz_when_Fp16Ops_l395_5_8 = {9'd0, _zz__zz_when_Fp16Ops_l395_5_9};
  assign _zz__zz_accum_fp_5 = _zz_when_Fp16Ops_l395_5[7 : 0];
  assign _zz_accum_int_5_1 = ($signed(_zz_accum_int_5_2) * $signed(_zz_accum_int_5_6));
  assign _zz_accum_int_5 = _zz_accum_int_5_1[31:0];
  assign _zz_accum_int_5_3 = (activeBuf ? _zz_accum_int_5_4 : _zz_accum_int_5_5);
  assign _zz_accum_int_5_2 = {{24{_zz_accum_int_5_3[7]}}, _zz_accum_int_5_3};
  assign _zz_accum_int_5_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l546_143 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_143_1);
  assign _zz__zz_when_Fp16Ops_l546_143_1 = {1'd0, _zz_when_Fp16Ops_l546_142};
  assign _zz__zz_when_Fp16Ops_l546_143_2 = {1'd0, _zz_when_Fp16Ops_l546_142};
  assign _zz__zz_when_Fp16Ops_l546_144 = ((_zz_when_Fp16Ops_l90_382 ? _zz__zz_when_Fp16Ops_l546_144_1 : _zz__zz_when_Fp16Ops_l546_144_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_144_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_144_2);
  assign _zz__zz_when_Fp16Ops_l546_144_2 = {1'd0, _zz_when_Fp16Ops_l546_143};
  assign _zz__zz_when_Fp16Ops_l546_144_3 = {1'd0, _zz_when_Fp16Ops_l546_143};
  assign _zz__zz_when_Fp16Ops_l546_140 = (8'h71 - _zz__zz_when_Fp16Ops_l546_140_1);
  assign _zz__zz_when_Fp16Ops_l546_140_1 = {3'd0, _zz_when_Fp16Ops_l546_144};
  assign _zz__zz_when_Fp16Ops_l546_140_2 = (_zz__zz_when_Fp16Ops_l546_140_3 <<< _zz_when_Fp16Ops_l546_144);
  assign _zz__zz_when_Fp16Ops_l546_140_3 = {1'd0, _zz_when_Fp16Ops_l231_34};
  assign _zz__zz_when_Fp16Ops_l546_140_4 = (_zz__zz_when_Fp16Ops_l546_140_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_140_5 = {3'd0, _zz_when_Fp16Ops_l230_83};
  assign _zz__zz_when_Fp16Ops_l546_148 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_148_1);
  assign _zz__zz_when_Fp16Ops_l546_148_1 = {1'd0, _zz_when_Fp16Ops_l546_147};
  assign _zz__zz_when_Fp16Ops_l546_148_2 = {1'd0, _zz_when_Fp16Ops_l546_147};
  assign _zz__zz_when_Fp16Ops_l546_149 = ((_zz_when_Fp16Ops_l90_389 ? _zz__zz_when_Fp16Ops_l546_149_1 : _zz__zz_when_Fp16Ops_l546_149_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_149_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_149_2);
  assign _zz__zz_when_Fp16Ops_l546_149_2 = {1'd0, _zz_when_Fp16Ops_l546_148};
  assign _zz__zz_when_Fp16Ops_l546_149_3 = {1'd0, _zz_when_Fp16Ops_l546_148};
  assign _zz__zz_when_Fp16Ops_l546_145 = (8'h71 - _zz__zz_when_Fp16Ops_l546_145_1);
  assign _zz__zz_when_Fp16Ops_l546_145_1 = {3'd0, _zz_when_Fp16Ops_l546_149};
  assign _zz__zz_when_Fp16Ops_l546_145_2 = (_zz__zz_when_Fp16Ops_l546_145_3 <<< _zz_when_Fp16Ops_l546_149);
  assign _zz__zz_when_Fp16Ops_l546_145_3 = {1'd0, _zz_when_Fp16Ops_l231_35};
  assign _zz__zz_when_Fp16Ops_l546_145_4 = (_zz__zz_when_Fp16Ops_l546_145_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_145_5 = {3'd0, _zz_when_Fp16Ops_l230_84};
  assign _zz__zz_when_Fp16Ops_l581_44 = {1'd0, _zz_when_Fp16Ops_l581_42};
  assign _zz__zz_when_Fp16Ops_l581_44_2 = _zz_when_Fp16Ops_l581_43;
  assign _zz__zz_when_Fp16Ops_l581_44_1 = {23'd0, _zz__zz_when_Fp16Ops_l581_44_2};
  assign _zz__zz_when_Fp16Ops_l584_14_1 = ($signed(_zz__zz_when_Fp16Ops_l584_14_2) + $signed(_zz__zz_when_Fp16Ops_l584_14_10));
  assign _zz__zz_when_Fp16Ops_l584_14_2 = ($signed(_zz__zz_when_Fp16Ops_l584_14_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l584_14_3 = ($signed(_zz__zz_when_Fp16Ops_l584_14_4) + $signed(_zz__zz_when_Fp16Ops_l584_14_7));
  assign _zz__zz_when_Fp16Ops_l584_14_4 = _zz__zz_when_Fp16Ops_l584_14_5;
  assign _zz__zz_when_Fp16Ops_l584_14_6 = _zz_when_Fp16Ops_l546_140[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_14_5 = {2'd0, _zz__zz_when_Fp16Ops_l584_14_6};
  assign _zz__zz_when_Fp16Ops_l584_14_7 = _zz__zz_when_Fp16Ops_l584_14_8;
  assign _zz__zz_when_Fp16Ops_l584_14_9 = _zz_when_Fp16Ops_l546_145[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_14_8 = {2'd0, _zz__zz_when_Fp16Ops_l584_14_9};
  assign _zz__zz_when_Fp16Ops_l584_14_10 = _zz__zz_when_Fp16Ops_l584_14_11;
  assign _zz__zz_when_Fp16Ops_l584_14_12 = when_Fp16Ops_l568_14;
  assign _zz__zz_when_Fp16Ops_l584_14_11 = {9'd0, _zz__zz_when_Fp16Ops_l584_14_12};
  assign _zz__zz_when_Fp16Ops_l584_14_13 = _zz__zz_when_Fp16Ops_l584_14_14;
  assign _zz__zz_when_Fp16Ops_l584_14_15 = when_Fp16Ops_l581_14;
  assign _zz__zz_when_Fp16Ops_l584_14_14 = {9'd0, _zz__zz_when_Fp16Ops_l584_14_15};
  assign _zz__zz_when_Fp16Ops_l496_42 = _zz_when_Fp16Ops_l584_14[7 : 0];
  assign _zz__zz_when_Fp16Ops_l473_14 = _zz__zz_when_Fp16Ops_l473_14_1;
  assign _zz__zz_when_Fp16Ops_l473_14_2 = _zz_when_Fp16Ops_l496_42[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_14_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_14_2};
  assign _zz__zz_when_Fp16Ops_l499_98_1 = _zz__zz_when_Fp16Ops_l499_98_2;
  assign _zz__zz_when_Fp16Ops_l499_98 = _zz__zz_when_Fp16Ops_l499_98_1[4:0];
  assign _zz__zz_when_Fp16Ops_l499_98_2 = ($signed(6'h0e) - $signed(_zz__zz_when_Fp16Ops_l499_98_3));
  assign _zz__zz_when_Fp16Ops_l499_98_3 = _zz_when_Fp16Ops_l473_14[5:0];
  assign _zz__zz_when_Fp16Ops_l499_103 = (_zz__zz_when_Fp16Ops_l499_103_1 - 33'h000000001);
  assign _zz__zz_when_Fp16Ops_l499_103_1 = (33'h000000001 <<< _zz_when_Fp16Ops_l499_98);
  assign _zz__zz_when_Fp16Ops_l499_105 = {1'd0, _zz_when_Fp16Ops_l499_100};
  assign _zz__zz_when_Fp16Ops_l499_105_2 = (_zz_when_Fp16Ops_l499_101 && ((_zz_when_Fp16Ops_l499_102 || _zz_when_Fp16Ops_l499_103) || _zz_when_Fp16Ops_l499_100[0]));
  assign _zz__zz_when_Fp16Ops_l499_105_1 = {10'd0, _zz__zz_when_Fp16Ops_l499_105_2};
  assign _zz__zz_when_Fp16Ops_l499_107 = _zz__zz_when_Fp16Ops_l499_107_1;
  assign _zz__zz_when_Fp16Ops_l499_107_2 = _zz_when_Fp16Ops_l499_106;
  assign _zz__zz_when_Fp16Ops_l499_107_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_107_2};
  assign _zz__zz_when_Fp16Ops_l230_85 = _zz_when_Fp16Ops_l499_107[4 : 0];
  assign _zz__zz_when_Fp16Ops_l297_33 = (4'b0100 + _zz__zz_when_Fp16Ops_l297_33_1);
  assign _zz__zz_when_Fp16Ops_l297_33_1 = {1'd0, _zz_when_Fp16Ops_l297_32};
  assign _zz__zz_when_Fp16Ops_l297_33_2 = {1'd0, _zz_when_Fp16Ops_l297_32};
  assign _zz__zz_when_Fp16Ops_l297_34 = ((_zz_when_Fp16Ops_l90_396 ? _zz__zz_when_Fp16Ops_l297_34_1 : _zz__zz_when_Fp16Ops_l297_34_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l297_34_1 = (5'h08 + _zz__zz_when_Fp16Ops_l297_34_2);
  assign _zz__zz_when_Fp16Ops_l297_34_2 = {1'd0, _zz_when_Fp16Ops_l297_33};
  assign _zz__zz_when_Fp16Ops_l297_34_3 = {1'd0, _zz_when_Fp16Ops_l297_33};
  assign _zz__zz_when_Fp16Ops_l297_30 = (8'h71 - _zz__zz_when_Fp16Ops_l297_30_1);
  assign _zz__zz_when_Fp16Ops_l297_30_1 = {3'd0, _zz_when_Fp16Ops_l297_34};
  assign _zz__zz_when_Fp16Ops_l297_30_2 = (_zz__zz_when_Fp16Ops_l297_30_3 <<< _zz_when_Fp16Ops_l297_34);
  assign _zz__zz_when_Fp16Ops_l297_30_3 = {1'd0, _zz_when_Fp16Ops_l231_36};
  assign _zz__zz_when_Fp16Ops_l297_30_4 = (_zz__zz_when_Fp16Ops_l297_30_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l297_30_5 = {3'd0, _zz_when_Fp16Ops_l230_88};
  assign _zz__zz_when_Fp16Ops_l342_20 = {1'd0, _zz_when_Fp16Ops_l342_18};
  assign _zz__zz_when_Fp16Ops_l342_20_1 = {1'd0, _zz_when_Fp16Ops_l342_19};
  assign _zz__zz_when_Fp16Ops_l342_20_2 = {1'd0, _zz_when_Fp16Ops_l342_18};
  assign _zz__zz_when_Fp16Ops_l342_20_3 = {1'd0, _zz_when_Fp16Ops_l342_19};
  assign _zz__zz_when_Fp16Ops_l372_71 = (4'b0100 + _zz__zz_when_Fp16Ops_l372_71_1);
  assign _zz__zz_when_Fp16Ops_l372_71_1 = {1'd0, _zz_when_Fp16Ops_l372_70};
  assign _zz__zz_when_Fp16Ops_l372_71_2 = {1'd0, _zz_when_Fp16Ops_l372_70};
  assign _zz__zz_when_Fp16Ops_l372_72 = (5'h08 + _zz__zz_when_Fp16Ops_l372_72_1);
  assign _zz__zz_when_Fp16Ops_l372_72_1 = {1'd0, _zz_when_Fp16Ops_l372_71};
  assign _zz__zz_when_Fp16Ops_l372_72_2 = {1'd0, _zz_when_Fp16Ops_l372_71};
  assign _zz__zz_when_Fp16Ops_l372_75 = (4'b0100 + _zz__zz_when_Fp16Ops_l372_75_1);
  assign _zz__zz_when_Fp16Ops_l372_75_1 = {1'd0, _zz_when_Fp16Ops_l372_74};
  assign _zz__zz_when_Fp16Ops_l372_75_2 = {1'd0, _zz_when_Fp16Ops_l372_74};
  assign _zz__zz_when_Fp16Ops_l372_76 = (6'h20 + _zz__zz_when_Fp16Ops_l372_76_1);
  assign _zz__zz_when_Fp16Ops_l372_76_2 = (_zz_when_Fp16Ops_l372_73 ? _zz__zz_when_Fp16Ops_l372_76_3 : _zz__zz_when_Fp16Ops_l372_76_5);
  assign _zz__zz_when_Fp16Ops_l372_76_1 = {1'd0, _zz__zz_when_Fp16Ops_l372_76_2};
  assign _zz__zz_when_Fp16Ops_l372_76_3 = (5'h08 + _zz__zz_when_Fp16Ops_l372_76_4);
  assign _zz__zz_when_Fp16Ops_l372_76_4 = {1'd0, _zz_when_Fp16Ops_l372_75};
  assign _zz__zz_when_Fp16Ops_l372_76_5 = {1'd0, _zz_when_Fp16Ops_l372_75};
  assign _zz__zz_when_Fp16Ops_l372_76_6 = (6'h10 + _zz__zz_when_Fp16Ops_l372_76_7);
  assign _zz__zz_when_Fp16Ops_l372_76_7 = {1'd0, _zz_when_Fp16Ops_l372_72};
  assign _zz__zz_when_Fp16Ops_l372_76_8 = {1'd0, _zz_when_Fp16Ops_l372_72};
  assign _zz__zz_when_Fp16Ops_l389_12_1 = (_zz_when_Fp16Ops_l372_76 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l389_12 = _zz__zz_when_Fp16Ops_l389_12_1[4:0];
  assign _zz__zz_when_Fp16Ops_l389_12_3 = (6'h19 - _zz_when_Fp16Ops_l372_76);
  assign _zz__zz_when_Fp16Ops_l389_12_2 = _zz__zz_when_Fp16Ops_l389_12_3[4:0];
  assign _zz__zz_when_Fp16Ops_l389_13_1 = _zz_when_Fp16Ops_l389_12[24 : 2];
  assign _zz__zz_when_Fp16Ops_l389_13 = {1'd0, _zz__zz_when_Fp16Ops_l389_13_1};
  assign _zz__zz_when_Fp16Ops_l389_13_3 = _zz_when_Fp16Ops_l389_12[1];
  assign _zz__zz_when_Fp16Ops_l389_13_2 = {23'd0, _zz__zz_when_Fp16Ops_l389_13_3};
  assign _zz__zz_when_Fp16Ops_l395_6_1 = ($signed(_zz__zz_when_Fp16Ops_l395_6_2) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l395_6_2 = ($signed(_zz__zz_when_Fp16Ops_l395_6_3) + $signed(_zz__zz_when_Fp16Ops_l395_6_5));
  assign _zz__zz_when_Fp16Ops_l395_6_3 = _zz__zz_when_Fp16Ops_l395_6_4;
  assign _zz__zz_when_Fp16Ops_l395_6_4 = {2'd0, _zz_when_Fp16Ops_l323_26};
  assign _zz__zz_when_Fp16Ops_l395_6_5 = _zz__zz_when_Fp16Ops_l395_6_6;
  assign _zz__zz_when_Fp16Ops_l395_6_6 = {4'd0, _zz_when_Fp16Ops_l372_76};
  assign _zz__zz_when_Fp16Ops_l395_6_7 = _zz__zz_when_Fp16Ops_l395_6_8;
  assign _zz__zz_when_Fp16Ops_l395_6_9 = when_Fp16Ops_l389_6;
  assign _zz__zz_when_Fp16Ops_l395_6_8 = {9'd0, _zz__zz_when_Fp16Ops_l395_6_9};
  assign _zz__zz_accum_fp_6 = _zz_when_Fp16Ops_l395_6[7 : 0];
  assign _zz_accum_int_6_1 = ($signed(_zz_accum_int_6_2) * $signed(_zz_accum_int_6_6));
  assign _zz_accum_int_6 = _zz_accum_int_6_1[31:0];
  assign _zz_accum_int_6_3 = (activeBuf ? _zz_accum_int_6_4 : _zz_accum_int_6_5);
  assign _zz_accum_int_6_2 = {{24{_zz_accum_int_6_3[7]}}, _zz_accum_int_6_3};
  assign _zz_accum_int_6_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l546_153 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_153_1);
  assign _zz__zz_when_Fp16Ops_l546_153_1 = {1'd0, _zz_when_Fp16Ops_l546_152};
  assign _zz__zz_when_Fp16Ops_l546_153_2 = {1'd0, _zz_when_Fp16Ops_l546_152};
  assign _zz__zz_when_Fp16Ops_l546_154 = ((_zz_when_Fp16Ops_l90_416 ? _zz__zz_when_Fp16Ops_l546_154_1 : _zz__zz_when_Fp16Ops_l546_154_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_154_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_154_2);
  assign _zz__zz_when_Fp16Ops_l546_154_2 = {1'd0, _zz_when_Fp16Ops_l546_153};
  assign _zz__zz_when_Fp16Ops_l546_154_3 = {1'd0, _zz_when_Fp16Ops_l546_153};
  assign _zz__zz_when_Fp16Ops_l546_150 = (8'h71 - _zz__zz_when_Fp16Ops_l546_150_1);
  assign _zz__zz_when_Fp16Ops_l546_150_1 = {3'd0, _zz_when_Fp16Ops_l546_154};
  assign _zz__zz_when_Fp16Ops_l546_150_2 = (_zz__zz_when_Fp16Ops_l546_150_3 <<< _zz_when_Fp16Ops_l546_154);
  assign _zz__zz_when_Fp16Ops_l546_150_3 = {1'd0, _zz_when_Fp16Ops_l231_37};
  assign _zz__zz_when_Fp16Ops_l546_150_4 = (_zz__zz_when_Fp16Ops_l546_150_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_150_5 = {3'd0, _zz_when_Fp16Ops_l230_90};
  assign _zz__zz_when_Fp16Ops_l546_158 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_158_1);
  assign _zz__zz_when_Fp16Ops_l546_158_1 = {1'd0, _zz_when_Fp16Ops_l546_157};
  assign _zz__zz_when_Fp16Ops_l546_158_2 = {1'd0, _zz_when_Fp16Ops_l546_157};
  assign _zz__zz_when_Fp16Ops_l546_159 = ((_zz_when_Fp16Ops_l90_423 ? _zz__zz_when_Fp16Ops_l546_159_1 : _zz__zz_when_Fp16Ops_l546_159_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_159_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_159_2);
  assign _zz__zz_when_Fp16Ops_l546_159_2 = {1'd0, _zz_when_Fp16Ops_l546_158};
  assign _zz__zz_when_Fp16Ops_l546_159_3 = {1'd0, _zz_when_Fp16Ops_l546_158};
  assign _zz__zz_when_Fp16Ops_l546_155 = (8'h71 - _zz__zz_when_Fp16Ops_l546_155_1);
  assign _zz__zz_when_Fp16Ops_l546_155_1 = {3'd0, _zz_when_Fp16Ops_l546_159};
  assign _zz__zz_when_Fp16Ops_l546_155_2 = (_zz__zz_when_Fp16Ops_l546_155_3 <<< _zz_when_Fp16Ops_l546_159);
  assign _zz__zz_when_Fp16Ops_l546_155_3 = {1'd0, _zz_when_Fp16Ops_l231_38};
  assign _zz__zz_when_Fp16Ops_l546_155_4 = (_zz__zz_when_Fp16Ops_l546_155_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_155_5 = {3'd0, _zz_when_Fp16Ops_l230_91};
  assign _zz__zz_when_Fp16Ops_l581_47 = {1'd0, _zz_when_Fp16Ops_l581_45};
  assign _zz__zz_when_Fp16Ops_l581_47_2 = _zz_when_Fp16Ops_l581_46;
  assign _zz__zz_when_Fp16Ops_l581_47_1 = {23'd0, _zz__zz_when_Fp16Ops_l581_47_2};
  assign _zz__zz_when_Fp16Ops_l584_15 = ($signed(_zz__zz_when_Fp16Ops_l584_15_1) + $signed(_zz__zz_when_Fp16Ops_l584_15_9));
  assign _zz__zz_when_Fp16Ops_l584_15_1 = ($signed(_zz__zz_when_Fp16Ops_l584_15_2) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l584_15_2 = ($signed(_zz__zz_when_Fp16Ops_l584_15_3) + $signed(_zz__zz_when_Fp16Ops_l584_15_6));
  assign _zz__zz_when_Fp16Ops_l584_15_3 = _zz__zz_when_Fp16Ops_l584_15_4;
  assign _zz__zz_when_Fp16Ops_l584_15_5 = _zz_when_Fp16Ops_l546_150[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_15_4 = {2'd0, _zz__zz_when_Fp16Ops_l584_15_5};
  assign _zz__zz_when_Fp16Ops_l584_15_6 = _zz__zz_when_Fp16Ops_l584_15_7;
  assign _zz__zz_when_Fp16Ops_l584_15_8 = _zz_when_Fp16Ops_l546_155[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_15_7 = {2'd0, _zz__zz_when_Fp16Ops_l584_15_8};
  assign _zz__zz_when_Fp16Ops_l584_15_9 = _zz__zz_when_Fp16Ops_l584_15_10;
  assign _zz__zz_when_Fp16Ops_l584_15_11 = when_Fp16Ops_l568_15;
  assign _zz__zz_when_Fp16Ops_l584_15_10 = {9'd0, _zz__zz_when_Fp16Ops_l584_15_11};
  assign _zz__zz_when_Fp16Ops_l584_15_12 = _zz__zz_when_Fp16Ops_l584_15_13;
  assign _zz__zz_when_Fp16Ops_l584_15_14 = when_Fp16Ops_l581_15;
  assign _zz__zz_when_Fp16Ops_l584_15_13 = {9'd0, _zz__zz_when_Fp16Ops_l584_15_14};
  assign _zz__zz_when_Fp16Ops_l496_45 = _zz_when_Fp16Ops_l584_15[7 : 0];
  assign _zz__zz_when_Fp16Ops_l473_15 = _zz__zz_when_Fp16Ops_l473_15_1;
  assign _zz__zz_when_Fp16Ops_l473_15_2 = _zz_when_Fp16Ops_l496_45[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_15_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_15_2};
  assign _zz__zz_when_Fp16Ops_l499_110_1 = _zz__zz_when_Fp16Ops_l499_110_2;
  assign _zz__zz_when_Fp16Ops_l499_110 = _zz__zz_when_Fp16Ops_l499_110_1[4:0];
  assign _zz__zz_when_Fp16Ops_l499_110_2 = ($signed(6'h0e) - $signed(_zz__zz_when_Fp16Ops_l499_110_3));
  assign _zz__zz_when_Fp16Ops_l499_110_3 = _zz_when_Fp16Ops_l473_15[5:0];
  assign _zz__zz_when_Fp16Ops_l499_115 = (_zz__zz_when_Fp16Ops_l499_115_1 - 33'h000000001);
  assign _zz__zz_when_Fp16Ops_l499_115_1 = (33'h000000001 <<< _zz_when_Fp16Ops_l499_110);
  assign _zz__zz_when_Fp16Ops_l499_117 = {1'd0, _zz_when_Fp16Ops_l499_112};
  assign _zz__zz_when_Fp16Ops_l499_117_2 = (_zz_when_Fp16Ops_l499_113 && ((_zz_when_Fp16Ops_l499_114 || _zz_when_Fp16Ops_l499_115) || _zz_when_Fp16Ops_l499_112[0]));
  assign _zz__zz_when_Fp16Ops_l499_117_1 = {10'd0, _zz__zz_when_Fp16Ops_l499_117_2};
  assign _zz__zz_when_Fp16Ops_l499_119 = _zz__zz_when_Fp16Ops_l499_119_1;
  assign _zz__zz_when_Fp16Ops_l499_119_2 = _zz_when_Fp16Ops_l499_118;
  assign _zz__zz_when_Fp16Ops_l499_119_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_119_2};
  assign _zz__zz_when_Fp16Ops_l230_92 = _zz_when_Fp16Ops_l499_119[4 : 0];
  assign _zz__zz_when_Fp16Ops_l297_38 = (4'b0100 + _zz__zz_when_Fp16Ops_l297_38_1);
  assign _zz__zz_when_Fp16Ops_l297_38_1 = {1'd0, _zz_when_Fp16Ops_l297_37};
  assign _zz__zz_when_Fp16Ops_l297_38_2 = {1'd0, _zz_when_Fp16Ops_l297_37};
  assign _zz__zz_when_Fp16Ops_l297_39 = ((_zz_when_Fp16Ops_l90_430 ? _zz__zz_when_Fp16Ops_l297_39_1 : _zz__zz_when_Fp16Ops_l297_39_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l297_39_1 = (5'h08 + _zz__zz_when_Fp16Ops_l297_39_2);
  assign _zz__zz_when_Fp16Ops_l297_39_2 = {1'd0, _zz_when_Fp16Ops_l297_38};
  assign _zz__zz_when_Fp16Ops_l297_39_3 = {1'd0, _zz_when_Fp16Ops_l297_38};
  assign _zz__zz_when_Fp16Ops_l297_35 = (8'h71 - _zz__zz_when_Fp16Ops_l297_35_1);
  assign _zz__zz_when_Fp16Ops_l297_35_1 = {3'd0, _zz_when_Fp16Ops_l297_39};
  assign _zz__zz_when_Fp16Ops_l297_35_2 = (_zz__zz_when_Fp16Ops_l297_35_3 <<< _zz_when_Fp16Ops_l297_39);
  assign _zz__zz_when_Fp16Ops_l297_35_3 = {1'd0, _zz_when_Fp16Ops_l231_39};
  assign _zz__zz_when_Fp16Ops_l297_35_4 = (_zz__zz_when_Fp16Ops_l297_35_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l297_35_5 = {3'd0, _zz_when_Fp16Ops_l230_95};
  assign _zz__zz_when_Fp16Ops_l342_23 = {1'd0, _zz_when_Fp16Ops_l342_21};
  assign _zz__zz_when_Fp16Ops_l342_23_1 = {1'd0, _zz_when_Fp16Ops_l342_22};
  assign _zz__zz_when_Fp16Ops_l342_23_2 = {1'd0, _zz_when_Fp16Ops_l342_21};
  assign _zz__zz_when_Fp16Ops_l342_23_3 = {1'd0, _zz_when_Fp16Ops_l342_22};
  assign _zz__zz_when_Fp16Ops_l372_82 = (4'b0100 + _zz__zz_when_Fp16Ops_l372_82_1);
  assign _zz__zz_when_Fp16Ops_l372_82_1 = {1'd0, _zz_when_Fp16Ops_l372_81};
  assign _zz__zz_when_Fp16Ops_l372_82_2 = {1'd0, _zz_when_Fp16Ops_l372_81};
  assign _zz__zz_when_Fp16Ops_l372_83 = (5'h08 + _zz__zz_when_Fp16Ops_l372_83_1);
  assign _zz__zz_when_Fp16Ops_l372_83_1 = {1'd0, _zz_when_Fp16Ops_l372_82};
  assign _zz__zz_when_Fp16Ops_l372_83_2 = {1'd0, _zz_when_Fp16Ops_l372_82};
  assign _zz__zz_when_Fp16Ops_l372_86 = (4'b0100 + _zz__zz_when_Fp16Ops_l372_86_1);
  assign _zz__zz_when_Fp16Ops_l372_86_1 = {1'd0, _zz_when_Fp16Ops_l372_85};
  assign _zz__zz_when_Fp16Ops_l372_86_2 = {1'd0, _zz_when_Fp16Ops_l372_85};
  assign _zz__zz_when_Fp16Ops_l372_87 = (6'h20 + _zz__zz_when_Fp16Ops_l372_87_1);
  assign _zz__zz_when_Fp16Ops_l372_87_2 = (_zz_when_Fp16Ops_l372_84 ? _zz__zz_when_Fp16Ops_l372_87_3 : _zz__zz_when_Fp16Ops_l372_87_5);
  assign _zz__zz_when_Fp16Ops_l372_87_1 = {1'd0, _zz__zz_when_Fp16Ops_l372_87_2};
  assign _zz__zz_when_Fp16Ops_l372_87_3 = (5'h08 + _zz__zz_when_Fp16Ops_l372_87_4);
  assign _zz__zz_when_Fp16Ops_l372_87_4 = {1'd0, _zz_when_Fp16Ops_l372_86};
  assign _zz__zz_when_Fp16Ops_l372_87_5 = {1'd0, _zz_when_Fp16Ops_l372_86};
  assign _zz__zz_when_Fp16Ops_l372_87_6 = (6'h10 + _zz__zz_when_Fp16Ops_l372_87_7);
  assign _zz__zz_when_Fp16Ops_l372_87_7 = {1'd0, _zz_when_Fp16Ops_l372_83};
  assign _zz__zz_when_Fp16Ops_l372_87_8 = {1'd0, _zz_when_Fp16Ops_l372_83};
  assign _zz__zz_when_Fp16Ops_l389_14_1 = (_zz_when_Fp16Ops_l372_87 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l389_14 = _zz__zz_when_Fp16Ops_l389_14_1[4:0];
  assign _zz__zz_when_Fp16Ops_l389_14_3 = (6'h19 - _zz_when_Fp16Ops_l372_87);
  assign _zz__zz_when_Fp16Ops_l389_14_2 = _zz__zz_when_Fp16Ops_l389_14_3[4:0];
  assign _zz__zz_when_Fp16Ops_l389_15_1 = _zz_when_Fp16Ops_l389_14[24 : 2];
  assign _zz__zz_when_Fp16Ops_l389_15 = {1'd0, _zz__zz_when_Fp16Ops_l389_15_1};
  assign _zz__zz_when_Fp16Ops_l389_15_3 = _zz_when_Fp16Ops_l389_14[1];
  assign _zz__zz_when_Fp16Ops_l389_15_2 = {23'd0, _zz__zz_when_Fp16Ops_l389_15_3};
  assign _zz__zz_when_Fp16Ops_l395_7_1 = ($signed(_zz__zz_when_Fp16Ops_l395_7_2) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l395_7_2 = ($signed(_zz__zz_when_Fp16Ops_l395_7_3) + $signed(_zz__zz_when_Fp16Ops_l395_7_5));
  assign _zz__zz_when_Fp16Ops_l395_7_3 = _zz__zz_when_Fp16Ops_l395_7_4;
  assign _zz__zz_when_Fp16Ops_l395_7_4 = {2'd0, _zz_when_Fp16Ops_l323_30};
  assign _zz__zz_when_Fp16Ops_l395_7_5 = _zz__zz_when_Fp16Ops_l395_7_6;
  assign _zz__zz_when_Fp16Ops_l395_7_6 = {4'd0, _zz_when_Fp16Ops_l372_87};
  assign _zz__zz_when_Fp16Ops_l395_7_7 = _zz__zz_when_Fp16Ops_l395_7_8;
  assign _zz__zz_when_Fp16Ops_l395_7_9 = when_Fp16Ops_l389_7;
  assign _zz__zz_when_Fp16Ops_l395_7_8 = {9'd0, _zz__zz_when_Fp16Ops_l395_7_9};
  assign _zz__zz_accum_fp_7 = _zz_when_Fp16Ops_l395_7[7 : 0];
  assign _zz_accum_int_7_1 = ($signed(_zz_accum_int_7_2) * $signed(_zz_accum_int_7_6));
  assign _zz_accum_int_7 = _zz_accum_int_7_1[31:0];
  assign _zz_accum_int_7_3 = (activeBuf ? _zz_accum_int_7_4 : _zz_accum_int_7_5);
  assign _zz_accum_int_7_2 = {{24{_zz_accum_int_7_3[7]}}, _zz_accum_int_7_3};
  assign _zz_accum_int_7_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l473_16 = _zz__zz_when_Fp16Ops_l473_16_1;
  assign _zz__zz_when_Fp16Ops_l473_16_2 = accum_fp_0[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_16_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_16_2};
  assign _zz__zz_result_raw_reg_0_4_1 = _zz__zz_result_raw_reg_0_4_2;
  assign _zz__zz_result_raw_reg_0_4 = _zz__zz_result_raw_reg_0_4_1[4:0];
  assign _zz__zz_result_raw_reg_0_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_raw_reg_0_4_3));
  assign _zz__zz_result_raw_reg_0_4_3 = _zz_when_Fp16Ops_l473_16[5:0];
  assign _zz__zz_result_raw_reg_0_9 = (_zz__zz_result_raw_reg_0_9_1 - 33'h000000001);
  assign _zz__zz_result_raw_reg_0_9_1 = (33'h000000001 <<< _zz_result_raw_reg_0_4);
  assign _zz__zz_result_raw_reg_0_10 = {1'd0, _zz_result_raw_reg_0_6};
  assign _zz__zz_result_raw_reg_0_10_2 = (_zz_result_raw_reg_0_7 && ((_zz_result_raw_reg_0_8 || _zz_result_raw_reg_0_9) || _zz_result_raw_reg_0_6[0]));
  assign _zz__zz_result_raw_reg_0_10_1 = {10'd0, _zz__zz_result_raw_reg_0_10_2};
  assign _zz__zz_when_Fp16Ops_l499_122 = _zz__zz_when_Fp16Ops_l499_122_1;
  assign _zz__zz_when_Fp16Ops_l499_122_2 = _zz_when_Fp16Ops_l499_121;
  assign _zz__zz_when_Fp16Ops_l499_122_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_122_2};
  assign _zz__zz_result_raw_reg_0 = _zz_when_Fp16Ops_l499_122[4 : 0];
  assign _zz__zz_when_Fp16Ops_l473_17 = _zz__zz_when_Fp16Ops_l473_17_1;
  assign _zz__zz_when_Fp16Ops_l473_17_2 = accum_fp_1[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_17_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_17_2};
  assign _zz__zz_result_raw_reg_1_4_1 = _zz__zz_result_raw_reg_1_4_2;
  assign _zz__zz_result_raw_reg_1_4 = _zz__zz_result_raw_reg_1_4_1[4:0];
  assign _zz__zz_result_raw_reg_1_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_raw_reg_1_4_3));
  assign _zz__zz_result_raw_reg_1_4_3 = _zz_when_Fp16Ops_l473_17[5:0];
  assign _zz__zz_result_raw_reg_1_9 = (_zz__zz_result_raw_reg_1_9_1 - 33'h000000001);
  assign _zz__zz_result_raw_reg_1_9_1 = (33'h000000001 <<< _zz_result_raw_reg_1_4);
  assign _zz__zz_result_raw_reg_1_10 = {1'd0, _zz_result_raw_reg_1_6};
  assign _zz__zz_result_raw_reg_1_10_2 = (_zz_result_raw_reg_1_7 && ((_zz_result_raw_reg_1_8 || _zz_result_raw_reg_1_9) || _zz_result_raw_reg_1_6[0]));
  assign _zz__zz_result_raw_reg_1_10_1 = {10'd0, _zz__zz_result_raw_reg_1_10_2};
  assign _zz__zz_when_Fp16Ops_l499_125 = _zz__zz_when_Fp16Ops_l499_125_1;
  assign _zz__zz_when_Fp16Ops_l499_125_2 = _zz_when_Fp16Ops_l499_124;
  assign _zz__zz_when_Fp16Ops_l499_125_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_125_2};
  assign _zz__zz_result_raw_reg_1 = _zz_when_Fp16Ops_l499_125[4 : 0];
  assign _zz__zz_when_Fp16Ops_l473_18 = _zz__zz_when_Fp16Ops_l473_18_1;
  assign _zz__zz_when_Fp16Ops_l473_18_2 = accum_fp_2[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_18_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_18_2};
  assign _zz__zz_result_raw_reg_2_4_1 = _zz__zz_result_raw_reg_2_4_2;
  assign _zz__zz_result_raw_reg_2_4 = _zz__zz_result_raw_reg_2_4_1[4:0];
  assign _zz__zz_result_raw_reg_2_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_raw_reg_2_4_3));
  assign _zz__zz_result_raw_reg_2_4_3 = _zz_when_Fp16Ops_l473_18[5:0];
  assign _zz__zz_result_raw_reg_2_9 = (_zz__zz_result_raw_reg_2_9_1 - 33'h000000001);
  assign _zz__zz_result_raw_reg_2_9_1 = (33'h000000001 <<< _zz_result_raw_reg_2_4);
  assign _zz__zz_result_raw_reg_2_10 = {1'd0, _zz_result_raw_reg_2_6};
  assign _zz__zz_result_raw_reg_2_10_2 = (_zz_result_raw_reg_2_7 && ((_zz_result_raw_reg_2_8 || _zz_result_raw_reg_2_9) || _zz_result_raw_reg_2_6[0]));
  assign _zz__zz_result_raw_reg_2_10_1 = {10'd0, _zz__zz_result_raw_reg_2_10_2};
  assign _zz__zz_when_Fp16Ops_l499_128 = _zz__zz_when_Fp16Ops_l499_128_1;
  assign _zz__zz_when_Fp16Ops_l499_128_2 = _zz_when_Fp16Ops_l499_127;
  assign _zz__zz_when_Fp16Ops_l499_128_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_128_2};
  assign _zz__zz_result_raw_reg_2 = _zz_when_Fp16Ops_l499_128[4 : 0];
  assign _zz__zz_when_Fp16Ops_l473_19 = _zz__zz_when_Fp16Ops_l473_19_1;
  assign _zz__zz_when_Fp16Ops_l473_19_2 = accum_fp_3[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_19_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_19_2};
  assign _zz__zz_result_raw_reg_3_4_1 = _zz__zz_result_raw_reg_3_4_2;
  assign _zz__zz_result_raw_reg_3_4 = _zz__zz_result_raw_reg_3_4_1[4:0];
  assign _zz__zz_result_raw_reg_3_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_raw_reg_3_4_3));
  assign _zz__zz_result_raw_reg_3_4_3 = _zz_when_Fp16Ops_l473_19[5:0];
  assign _zz__zz_result_raw_reg_3_9 = (_zz__zz_result_raw_reg_3_9_1 - 33'h000000001);
  assign _zz__zz_result_raw_reg_3_9_1 = (33'h000000001 <<< _zz_result_raw_reg_3_4);
  assign _zz__zz_result_raw_reg_3_10 = {1'd0, _zz_result_raw_reg_3_6};
  assign _zz__zz_result_raw_reg_3_10_2 = (_zz_result_raw_reg_3_7 && ((_zz_result_raw_reg_3_8 || _zz_result_raw_reg_3_9) || _zz_result_raw_reg_3_6[0]));
  assign _zz__zz_result_raw_reg_3_10_1 = {10'd0, _zz__zz_result_raw_reg_3_10_2};
  assign _zz__zz_when_Fp16Ops_l499_131 = _zz__zz_when_Fp16Ops_l499_131_1;
  assign _zz__zz_when_Fp16Ops_l499_131_2 = _zz_when_Fp16Ops_l499_130;
  assign _zz__zz_when_Fp16Ops_l499_131_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_131_2};
  assign _zz__zz_result_raw_reg_3 = _zz_when_Fp16Ops_l499_131[4 : 0];
  assign _zz__zz_when_Fp16Ops_l473_20 = _zz__zz_when_Fp16Ops_l473_20_1;
  assign _zz__zz_when_Fp16Ops_l473_20_2 = accum_fp_4[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_20_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_20_2};
  assign _zz__zz_result_raw_reg_4_4_1 = _zz__zz_result_raw_reg_4_4_2;
  assign _zz__zz_result_raw_reg_4_4 = _zz__zz_result_raw_reg_4_4_1[4:0];
  assign _zz__zz_result_raw_reg_4_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_raw_reg_4_4_3));
  assign _zz__zz_result_raw_reg_4_4_3 = _zz_when_Fp16Ops_l473_20[5:0];
  assign _zz__zz_result_raw_reg_4_9 = (_zz__zz_result_raw_reg_4_9_1 - 33'h000000001);
  assign _zz__zz_result_raw_reg_4_9_1 = (33'h000000001 <<< _zz_result_raw_reg_4_4);
  assign _zz__zz_result_raw_reg_4_10 = {1'd0, _zz_result_raw_reg_4_6};
  assign _zz__zz_result_raw_reg_4_10_2 = (_zz_result_raw_reg_4_7 && ((_zz_result_raw_reg_4_8 || _zz_result_raw_reg_4_9) || _zz_result_raw_reg_4_6[0]));
  assign _zz__zz_result_raw_reg_4_10_1 = {10'd0, _zz__zz_result_raw_reg_4_10_2};
  assign _zz__zz_when_Fp16Ops_l499_134 = _zz__zz_when_Fp16Ops_l499_134_1;
  assign _zz__zz_when_Fp16Ops_l499_134_2 = _zz_when_Fp16Ops_l499_133;
  assign _zz__zz_when_Fp16Ops_l499_134_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_134_2};
  assign _zz__zz_result_raw_reg_4 = _zz_when_Fp16Ops_l499_134[4 : 0];
  assign _zz__zz_when_Fp16Ops_l473_21 = _zz__zz_when_Fp16Ops_l473_21_1;
  assign _zz__zz_when_Fp16Ops_l473_21_2 = accum_fp_5[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_21_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_21_2};
  assign _zz__zz_result_raw_reg_5_4_1 = _zz__zz_result_raw_reg_5_4_2;
  assign _zz__zz_result_raw_reg_5_4 = _zz__zz_result_raw_reg_5_4_1[4:0];
  assign _zz__zz_result_raw_reg_5_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_raw_reg_5_4_3));
  assign _zz__zz_result_raw_reg_5_4_3 = _zz_when_Fp16Ops_l473_21[5:0];
  assign _zz__zz_result_raw_reg_5_9 = (_zz__zz_result_raw_reg_5_9_1 - 33'h000000001);
  assign _zz__zz_result_raw_reg_5_9_1 = (33'h000000001 <<< _zz_result_raw_reg_5_4);
  assign _zz__zz_result_raw_reg_5_10 = {1'd0, _zz_result_raw_reg_5_6};
  assign _zz__zz_result_raw_reg_5_10_2 = (_zz_result_raw_reg_5_7 && ((_zz_result_raw_reg_5_8 || _zz_result_raw_reg_5_9) || _zz_result_raw_reg_5_6[0]));
  assign _zz__zz_result_raw_reg_5_10_1 = {10'd0, _zz__zz_result_raw_reg_5_10_2};
  assign _zz__zz_when_Fp16Ops_l499_137 = _zz__zz_when_Fp16Ops_l499_137_1;
  assign _zz__zz_when_Fp16Ops_l499_137_2 = _zz_when_Fp16Ops_l499_136;
  assign _zz__zz_when_Fp16Ops_l499_137_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_137_2};
  assign _zz__zz_result_raw_reg_5 = _zz_when_Fp16Ops_l499_137[4 : 0];
  assign _zz__zz_when_Fp16Ops_l473_22 = _zz__zz_when_Fp16Ops_l473_22_1;
  assign _zz__zz_when_Fp16Ops_l473_22_2 = accum_fp_6[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_22_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_22_2};
  assign _zz__zz_result_raw_reg_6_4_1 = _zz__zz_result_raw_reg_6_4_2;
  assign _zz__zz_result_raw_reg_6_4 = _zz__zz_result_raw_reg_6_4_1[4:0];
  assign _zz__zz_result_raw_reg_6_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_raw_reg_6_4_3));
  assign _zz__zz_result_raw_reg_6_4_3 = _zz_when_Fp16Ops_l473_22[5:0];
  assign _zz__zz_result_raw_reg_6_9 = (_zz__zz_result_raw_reg_6_9_1 - 33'h000000001);
  assign _zz__zz_result_raw_reg_6_9_1 = (33'h000000001 <<< _zz_result_raw_reg_6_4);
  assign _zz__zz_result_raw_reg_6_10 = {1'd0, _zz_result_raw_reg_6_6};
  assign _zz__zz_result_raw_reg_6_10_2 = (_zz_result_raw_reg_6_7 && ((_zz_result_raw_reg_6_8 || _zz_result_raw_reg_6_9) || _zz_result_raw_reg_6_6[0]));
  assign _zz__zz_result_raw_reg_6_10_1 = {10'd0, _zz__zz_result_raw_reg_6_10_2};
  assign _zz__zz_when_Fp16Ops_l499_140 = _zz__zz_when_Fp16Ops_l499_140_1;
  assign _zz__zz_when_Fp16Ops_l499_140_2 = _zz_when_Fp16Ops_l499_139;
  assign _zz__zz_when_Fp16Ops_l499_140_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_140_2};
  assign _zz__zz_result_raw_reg_6 = _zz_when_Fp16Ops_l499_140[4 : 0];
  assign _zz__zz_when_Fp16Ops_l473_23 = _zz__zz_when_Fp16Ops_l473_23_1;
  assign _zz__zz_when_Fp16Ops_l473_23_2 = accum_fp_7[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_23_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_23_2};
  assign _zz__zz_result_raw_reg_7_4_1 = _zz__zz_result_raw_reg_7_4_2;
  assign _zz__zz_result_raw_reg_7_4 = _zz__zz_result_raw_reg_7_4_1[4:0];
  assign _zz__zz_result_raw_reg_7_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_raw_reg_7_4_3));
  assign _zz__zz_result_raw_reg_7_4_3 = _zz_when_Fp16Ops_l473_23[5:0];
  assign _zz__zz_result_raw_reg_7_9 = (_zz__zz_result_raw_reg_7_9_1 - 33'h000000001);
  assign _zz__zz_result_raw_reg_7_9_1 = (33'h000000001 <<< _zz_result_raw_reg_7_4);
  assign _zz__zz_result_raw_reg_7_10 = {1'd0, _zz_result_raw_reg_7_6};
  assign _zz__zz_result_raw_reg_7_10_2 = (_zz_result_raw_reg_7_7 && ((_zz_result_raw_reg_7_8 || _zz_result_raw_reg_7_9) || _zz_result_raw_reg_7_6[0]));
  assign _zz__zz_result_raw_reg_7_10_1 = {10'd0, _zz__zz_result_raw_reg_7_10_2};
  assign _zz__zz_when_Fp16Ops_l499_143 = _zz__zz_when_Fp16Ops_l499_143_1;
  assign _zz__zz_when_Fp16Ops_l499_143_2 = _zz_when_Fp16Ops_l499_142;
  assign _zz__zz_when_Fp16Ops_l499_143_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_143_2};
  assign _zz__zz_result_raw_reg_7 = _zz_when_Fp16Ops_l499_143[4 : 0];
  assign _zz__zz_when_Fp16Ops_l473_24 = _zz__zz_when_Fp16Ops_l473_24_1;
  assign _zz__zz_when_Fp16Ops_l473_24_2 = accum_fp_0[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_24_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_24_2};
  assign _zz__zz_result_fp16_reg_0_4_1 = _zz__zz_result_fp16_reg_0_4_2;
  assign _zz__zz_result_fp16_reg_0_4 = _zz__zz_result_fp16_reg_0_4_1[4:0];
  assign _zz__zz_result_fp16_reg_0_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_fp16_reg_0_4_3));
  assign _zz__zz_result_fp16_reg_0_4_3 = _zz_when_Fp16Ops_l473_24[5:0];
  assign _zz__zz_result_fp16_reg_0_9 = (_zz__zz_result_fp16_reg_0_9_1 - 33'h000000001);
  assign _zz__zz_result_fp16_reg_0_9_1 = (33'h000000001 <<< _zz_result_fp16_reg_0_4);
  assign _zz__zz_result_fp16_reg_0_10 = {1'd0, _zz_result_fp16_reg_0_6};
  assign _zz__zz_result_fp16_reg_0_10_2 = (_zz_result_fp16_reg_0_7 && ((_zz_result_fp16_reg_0_8 || _zz_result_fp16_reg_0_9) || _zz_result_fp16_reg_0_6[0]));
  assign _zz__zz_result_fp16_reg_0_10_1 = {10'd0, _zz__zz_result_fp16_reg_0_10_2};
  assign _zz__zz_when_Fp16Ops_l499_146 = _zz__zz_when_Fp16Ops_l499_146_1;
  assign _zz__zz_when_Fp16Ops_l499_146_2 = _zz_when_Fp16Ops_l499_145;
  assign _zz__zz_when_Fp16Ops_l499_146_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_146_2};
  assign _zz__zz_result_fp16_reg_0 = _zz_when_Fp16Ops_l499_146[4 : 0];
  assign _zz__zz_when_Fp16Ops_l473_25 = _zz__zz_when_Fp16Ops_l473_25_1;
  assign _zz__zz_when_Fp16Ops_l473_25_2 = accum_fp_1[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_25_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_25_2};
  assign _zz__zz_result_fp16_reg_1_4_1 = _zz__zz_result_fp16_reg_1_4_2;
  assign _zz__zz_result_fp16_reg_1_4 = _zz__zz_result_fp16_reg_1_4_1[4:0];
  assign _zz__zz_result_fp16_reg_1_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_fp16_reg_1_4_3));
  assign _zz__zz_result_fp16_reg_1_4_3 = _zz_when_Fp16Ops_l473_25[5:0];
  assign _zz__zz_result_fp16_reg_1_9 = (_zz__zz_result_fp16_reg_1_9_1 - 33'h000000001);
  assign _zz__zz_result_fp16_reg_1_9_1 = (33'h000000001 <<< _zz_result_fp16_reg_1_4);
  assign _zz__zz_result_fp16_reg_1_10 = {1'd0, _zz_result_fp16_reg_1_6};
  assign _zz__zz_result_fp16_reg_1_10_2 = (_zz_result_fp16_reg_1_7 && ((_zz_result_fp16_reg_1_8 || _zz_result_fp16_reg_1_9) || _zz_result_fp16_reg_1_6[0]));
  assign _zz__zz_result_fp16_reg_1_10_1 = {10'd0, _zz__zz_result_fp16_reg_1_10_2};
  assign _zz__zz_when_Fp16Ops_l499_149 = _zz__zz_when_Fp16Ops_l499_149_1;
  assign _zz__zz_when_Fp16Ops_l499_149_2 = _zz_when_Fp16Ops_l499_148;
  assign _zz__zz_when_Fp16Ops_l499_149_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_149_2};
  assign _zz__zz_result_fp16_reg_1 = _zz_when_Fp16Ops_l499_149[4 : 0];
  assign _zz__zz_when_Fp16Ops_l473_26 = _zz__zz_when_Fp16Ops_l473_26_1;
  assign _zz__zz_when_Fp16Ops_l473_26_2 = accum_fp_2[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_26_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_26_2};
  assign _zz__zz_result_fp16_reg_2_4_1 = _zz__zz_result_fp16_reg_2_4_2;
  assign _zz__zz_result_fp16_reg_2_4 = _zz__zz_result_fp16_reg_2_4_1[4:0];
  assign _zz__zz_result_fp16_reg_2_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_fp16_reg_2_4_3));
  assign _zz__zz_result_fp16_reg_2_4_3 = _zz_when_Fp16Ops_l473_26[5:0];
  assign _zz__zz_result_fp16_reg_2_9 = (_zz__zz_result_fp16_reg_2_9_1 - 33'h000000001);
  assign _zz__zz_result_fp16_reg_2_9_1 = (33'h000000001 <<< _zz_result_fp16_reg_2_4);
  assign _zz__zz_result_fp16_reg_2_10 = {1'd0, _zz_result_fp16_reg_2_6};
  assign _zz__zz_result_fp16_reg_2_10_2 = (_zz_result_fp16_reg_2_7 && ((_zz_result_fp16_reg_2_8 || _zz_result_fp16_reg_2_9) || _zz_result_fp16_reg_2_6[0]));
  assign _zz__zz_result_fp16_reg_2_10_1 = {10'd0, _zz__zz_result_fp16_reg_2_10_2};
  assign _zz__zz_when_Fp16Ops_l499_152 = _zz__zz_when_Fp16Ops_l499_152_1;
  assign _zz__zz_when_Fp16Ops_l499_152_2 = _zz_when_Fp16Ops_l499_151;
  assign _zz__zz_when_Fp16Ops_l499_152_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_152_2};
  assign _zz__zz_result_fp16_reg_2 = _zz_when_Fp16Ops_l499_152[4 : 0];
  assign _zz__zz_when_Fp16Ops_l473_27 = _zz__zz_when_Fp16Ops_l473_27_1;
  assign _zz__zz_when_Fp16Ops_l473_27_2 = accum_fp_3[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_27_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_27_2};
  assign _zz__zz_result_fp16_reg_3_4_1 = _zz__zz_result_fp16_reg_3_4_2;
  assign _zz__zz_result_fp16_reg_3_4 = _zz__zz_result_fp16_reg_3_4_1[4:0];
  assign _zz__zz_result_fp16_reg_3_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_fp16_reg_3_4_3));
  assign _zz__zz_result_fp16_reg_3_4_3 = _zz_when_Fp16Ops_l473_27[5:0];
  assign _zz__zz_result_fp16_reg_3_9 = (_zz__zz_result_fp16_reg_3_9_1 - 33'h000000001);
  assign _zz__zz_result_fp16_reg_3_9_1 = (33'h000000001 <<< _zz_result_fp16_reg_3_4);
  assign _zz__zz_result_fp16_reg_3_10 = {1'd0, _zz_result_fp16_reg_3_6};
  assign _zz__zz_result_fp16_reg_3_10_2 = (_zz_result_fp16_reg_3_7 && ((_zz_result_fp16_reg_3_8 || _zz_result_fp16_reg_3_9) || _zz_result_fp16_reg_3_6[0]));
  assign _zz__zz_result_fp16_reg_3_10_1 = {10'd0, _zz__zz_result_fp16_reg_3_10_2};
  assign _zz__zz_when_Fp16Ops_l499_155 = _zz__zz_when_Fp16Ops_l499_155_1;
  assign _zz__zz_when_Fp16Ops_l499_155_2 = _zz_when_Fp16Ops_l499_154;
  assign _zz__zz_when_Fp16Ops_l499_155_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_155_2};
  assign _zz__zz_result_fp16_reg_3 = _zz_when_Fp16Ops_l499_155[4 : 0];
  assign _zz__zz_when_Fp16Ops_l473_28 = _zz__zz_when_Fp16Ops_l473_28_1;
  assign _zz__zz_when_Fp16Ops_l473_28_2 = accum_fp_4[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_28_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_28_2};
  assign _zz__zz_result_fp16_reg_4_4_1 = _zz__zz_result_fp16_reg_4_4_2;
  assign _zz__zz_result_fp16_reg_4_4 = _zz__zz_result_fp16_reg_4_4_1[4:0];
  assign _zz__zz_result_fp16_reg_4_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_fp16_reg_4_4_3));
  assign _zz__zz_result_fp16_reg_4_4_3 = _zz_when_Fp16Ops_l473_28[5:0];
  assign _zz__zz_result_fp16_reg_4_9 = (_zz__zz_result_fp16_reg_4_9_1 - 33'h000000001);
  assign _zz__zz_result_fp16_reg_4_9_1 = (33'h000000001 <<< _zz_result_fp16_reg_4_4);
  assign _zz__zz_result_fp16_reg_4_10 = {1'd0, _zz_result_fp16_reg_4_6};
  assign _zz__zz_result_fp16_reg_4_10_2 = (_zz_result_fp16_reg_4_7 && ((_zz_result_fp16_reg_4_8 || _zz_result_fp16_reg_4_9) || _zz_result_fp16_reg_4_6[0]));
  assign _zz__zz_result_fp16_reg_4_10_1 = {10'd0, _zz__zz_result_fp16_reg_4_10_2};
  assign _zz__zz_when_Fp16Ops_l499_158 = _zz__zz_when_Fp16Ops_l499_158_1;
  assign _zz__zz_when_Fp16Ops_l499_158_2 = _zz_when_Fp16Ops_l499_157;
  assign _zz__zz_when_Fp16Ops_l499_158_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_158_2};
  assign _zz__zz_result_fp16_reg_4 = _zz_when_Fp16Ops_l499_158[4 : 0];
  assign _zz__zz_when_Fp16Ops_l473_29 = _zz__zz_when_Fp16Ops_l473_29_1;
  assign _zz__zz_when_Fp16Ops_l473_29_2 = accum_fp_5[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_29_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_29_2};
  assign _zz__zz_result_fp16_reg_5_4_1 = _zz__zz_result_fp16_reg_5_4_2;
  assign _zz__zz_result_fp16_reg_5_4 = _zz__zz_result_fp16_reg_5_4_1[4:0];
  assign _zz__zz_result_fp16_reg_5_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_fp16_reg_5_4_3));
  assign _zz__zz_result_fp16_reg_5_4_3 = _zz_when_Fp16Ops_l473_29[5:0];
  assign _zz__zz_result_fp16_reg_5_9 = (_zz__zz_result_fp16_reg_5_9_1 - 33'h000000001);
  assign _zz__zz_result_fp16_reg_5_9_1 = (33'h000000001 <<< _zz_result_fp16_reg_5_4);
  assign _zz__zz_result_fp16_reg_5_10 = {1'd0, _zz_result_fp16_reg_5_6};
  assign _zz__zz_result_fp16_reg_5_10_2 = (_zz_result_fp16_reg_5_7 && ((_zz_result_fp16_reg_5_8 || _zz_result_fp16_reg_5_9) || _zz_result_fp16_reg_5_6[0]));
  assign _zz__zz_result_fp16_reg_5_10_1 = {10'd0, _zz__zz_result_fp16_reg_5_10_2};
  assign _zz__zz_when_Fp16Ops_l499_161 = _zz__zz_when_Fp16Ops_l499_161_1;
  assign _zz__zz_when_Fp16Ops_l499_161_2 = _zz_when_Fp16Ops_l499_160;
  assign _zz__zz_when_Fp16Ops_l499_161_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_161_2};
  assign _zz__zz_result_fp16_reg_5 = _zz_when_Fp16Ops_l499_161[4 : 0];
  assign _zz__zz_when_Fp16Ops_l473_30 = _zz__zz_when_Fp16Ops_l473_30_1;
  assign _zz__zz_when_Fp16Ops_l473_30_2 = accum_fp_6[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_30_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_30_2};
  assign _zz__zz_result_fp16_reg_6_4_1 = _zz__zz_result_fp16_reg_6_4_2;
  assign _zz__zz_result_fp16_reg_6_4 = _zz__zz_result_fp16_reg_6_4_1[4:0];
  assign _zz__zz_result_fp16_reg_6_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_fp16_reg_6_4_3));
  assign _zz__zz_result_fp16_reg_6_4_3 = _zz_when_Fp16Ops_l473_30[5:0];
  assign _zz__zz_result_fp16_reg_6_9 = (_zz__zz_result_fp16_reg_6_9_1 - 33'h000000001);
  assign _zz__zz_result_fp16_reg_6_9_1 = (33'h000000001 <<< _zz_result_fp16_reg_6_4);
  assign _zz__zz_result_fp16_reg_6_10 = {1'd0, _zz_result_fp16_reg_6_6};
  assign _zz__zz_result_fp16_reg_6_10_2 = (_zz_result_fp16_reg_6_7 && ((_zz_result_fp16_reg_6_8 || _zz_result_fp16_reg_6_9) || _zz_result_fp16_reg_6_6[0]));
  assign _zz__zz_result_fp16_reg_6_10_1 = {10'd0, _zz__zz_result_fp16_reg_6_10_2};
  assign _zz__zz_when_Fp16Ops_l499_164 = _zz__zz_when_Fp16Ops_l499_164_1;
  assign _zz__zz_when_Fp16Ops_l499_164_2 = _zz_when_Fp16Ops_l499_163;
  assign _zz__zz_when_Fp16Ops_l499_164_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_164_2};
  assign _zz__zz_result_fp16_reg_6 = _zz_when_Fp16Ops_l499_164[4 : 0];
  assign _zz__zz_when_Fp16Ops_l473_31 = _zz__zz_when_Fp16Ops_l473_31_1;
  assign _zz__zz_when_Fp16Ops_l473_31_2 = accum_fp_7[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_31_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_31_2};
  assign _zz__zz_result_fp16_reg_7_4_1 = _zz__zz_result_fp16_reg_7_4_2;
  assign _zz__zz_result_fp16_reg_7_4 = _zz__zz_result_fp16_reg_7_4_1[4:0];
  assign _zz__zz_result_fp16_reg_7_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_fp16_reg_7_4_3));
  assign _zz__zz_result_fp16_reg_7_4_3 = _zz_when_Fp16Ops_l473_31[5:0];
  assign _zz__zz_result_fp16_reg_7_9 = (_zz__zz_result_fp16_reg_7_9_1 - 33'h000000001);
  assign _zz__zz_result_fp16_reg_7_9_1 = (33'h000000001 <<< _zz_result_fp16_reg_7_4);
  assign _zz__zz_result_fp16_reg_7_10 = {1'd0, _zz_result_fp16_reg_7_6};
  assign _zz__zz_result_fp16_reg_7_10_2 = (_zz_result_fp16_reg_7_7 && ((_zz_result_fp16_reg_7_8 || _zz_result_fp16_reg_7_9) || _zz_result_fp16_reg_7_6[0]));
  assign _zz__zz_result_fp16_reg_7_10_1 = {10'd0, _zz__zz_result_fp16_reg_7_10_2};
  assign _zz__zz_when_Fp16Ops_l499_167 = _zz__zz_when_Fp16Ops_l499_167_1;
  assign _zz__zz_when_Fp16Ops_l499_167_2 = _zz_when_Fp16Ops_l499_166;
  assign _zz__zz_when_Fp16Ops_l499_167_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_167_2};
  assign _zz__zz_result_fp16_reg_7 = _zz_when_Fp16Ops_l499_167[4 : 0];
  always @(*) begin
    case(colCnt)
      3'b000 : begin
        _zz__zz_when_Fp16Ops_l230_40 = shadow_weight_fp_0_0;
        _zz__zz_when_Fp16Ops_l230_40_1 = pe_weight_fp_0_0;
        _zz_accum_int_0_4 = shadow_weight_int_0_0;
        _zz_accum_int_0_5 = pe_weight_int_0_0;
        _zz__zz_when_Fp16Ops_l230_47 = shadow_weight_fp_1_0;
        _zz__zz_when_Fp16Ops_l230_47_1 = pe_weight_fp_1_0;
        _zz_accum_int_1_4 = shadow_weight_int_1_0;
        _zz_accum_int_1_5 = pe_weight_int_1_0;
        _zz__zz_when_Fp16Ops_l230_54 = shadow_weight_fp_2_0;
        _zz__zz_when_Fp16Ops_l230_54_1 = pe_weight_fp_2_0;
        _zz_accum_int_2_4 = shadow_weight_int_2_0;
        _zz_accum_int_2_5 = pe_weight_int_2_0;
        _zz__zz_when_Fp16Ops_l230_61 = shadow_weight_fp_3_0;
        _zz__zz_when_Fp16Ops_l230_61_1 = pe_weight_fp_3_0;
        _zz_accum_int_3_4 = shadow_weight_int_3_0;
        _zz_accum_int_3_5 = pe_weight_int_3_0;
        _zz__zz_when_Fp16Ops_l230_68 = shadow_weight_fp_4_0;
        _zz__zz_when_Fp16Ops_l230_68_1 = pe_weight_fp_4_0;
        _zz_accum_int_4_4 = shadow_weight_int_4_0;
        _zz_accum_int_4_5 = pe_weight_int_4_0;
        _zz__zz_when_Fp16Ops_l230_75 = shadow_weight_fp_5_0;
        _zz__zz_when_Fp16Ops_l230_75_1 = pe_weight_fp_5_0;
        _zz_accum_int_5_4 = shadow_weight_int_5_0;
        _zz_accum_int_5_5 = pe_weight_int_5_0;
        _zz__zz_when_Fp16Ops_l230_82 = shadow_weight_fp_6_0;
        _zz__zz_when_Fp16Ops_l230_82_1 = pe_weight_fp_6_0;
        _zz_accum_int_6_4 = shadow_weight_int_6_0;
        _zz_accum_int_6_5 = pe_weight_int_6_0;
        _zz__zz_when_Fp16Ops_l230_89 = shadow_weight_fp_7_0;
        _zz__zz_when_Fp16Ops_l230_89_1 = pe_weight_fp_7_0;
        _zz_accum_int_7_4 = shadow_weight_int_7_0;
        _zz_accum_int_7_5 = pe_weight_int_7_0;
      end
      3'b001 : begin
        _zz__zz_when_Fp16Ops_l230_40 = shadow_weight_fp_0_1;
        _zz__zz_when_Fp16Ops_l230_40_1 = pe_weight_fp_0_1;
        _zz_accum_int_0_4 = shadow_weight_int_0_1;
        _zz_accum_int_0_5 = pe_weight_int_0_1;
        _zz__zz_when_Fp16Ops_l230_47 = shadow_weight_fp_1_1;
        _zz__zz_when_Fp16Ops_l230_47_1 = pe_weight_fp_1_1;
        _zz_accum_int_1_4 = shadow_weight_int_1_1;
        _zz_accum_int_1_5 = pe_weight_int_1_1;
        _zz__zz_when_Fp16Ops_l230_54 = shadow_weight_fp_2_1;
        _zz__zz_when_Fp16Ops_l230_54_1 = pe_weight_fp_2_1;
        _zz_accum_int_2_4 = shadow_weight_int_2_1;
        _zz_accum_int_2_5 = pe_weight_int_2_1;
        _zz__zz_when_Fp16Ops_l230_61 = shadow_weight_fp_3_1;
        _zz__zz_when_Fp16Ops_l230_61_1 = pe_weight_fp_3_1;
        _zz_accum_int_3_4 = shadow_weight_int_3_1;
        _zz_accum_int_3_5 = pe_weight_int_3_1;
        _zz__zz_when_Fp16Ops_l230_68 = shadow_weight_fp_4_1;
        _zz__zz_when_Fp16Ops_l230_68_1 = pe_weight_fp_4_1;
        _zz_accum_int_4_4 = shadow_weight_int_4_1;
        _zz_accum_int_4_5 = pe_weight_int_4_1;
        _zz__zz_when_Fp16Ops_l230_75 = shadow_weight_fp_5_1;
        _zz__zz_when_Fp16Ops_l230_75_1 = pe_weight_fp_5_1;
        _zz_accum_int_5_4 = shadow_weight_int_5_1;
        _zz_accum_int_5_5 = pe_weight_int_5_1;
        _zz__zz_when_Fp16Ops_l230_82 = shadow_weight_fp_6_1;
        _zz__zz_when_Fp16Ops_l230_82_1 = pe_weight_fp_6_1;
        _zz_accum_int_6_4 = shadow_weight_int_6_1;
        _zz_accum_int_6_5 = pe_weight_int_6_1;
        _zz__zz_when_Fp16Ops_l230_89 = shadow_weight_fp_7_1;
        _zz__zz_when_Fp16Ops_l230_89_1 = pe_weight_fp_7_1;
        _zz_accum_int_7_4 = shadow_weight_int_7_1;
        _zz_accum_int_7_5 = pe_weight_int_7_1;
      end
      3'b010 : begin
        _zz__zz_when_Fp16Ops_l230_40 = shadow_weight_fp_0_2;
        _zz__zz_when_Fp16Ops_l230_40_1 = pe_weight_fp_0_2;
        _zz_accum_int_0_4 = shadow_weight_int_0_2;
        _zz_accum_int_0_5 = pe_weight_int_0_2;
        _zz__zz_when_Fp16Ops_l230_47 = shadow_weight_fp_1_2;
        _zz__zz_when_Fp16Ops_l230_47_1 = pe_weight_fp_1_2;
        _zz_accum_int_1_4 = shadow_weight_int_1_2;
        _zz_accum_int_1_5 = pe_weight_int_1_2;
        _zz__zz_when_Fp16Ops_l230_54 = shadow_weight_fp_2_2;
        _zz__zz_when_Fp16Ops_l230_54_1 = pe_weight_fp_2_2;
        _zz_accum_int_2_4 = shadow_weight_int_2_2;
        _zz_accum_int_2_5 = pe_weight_int_2_2;
        _zz__zz_when_Fp16Ops_l230_61 = shadow_weight_fp_3_2;
        _zz__zz_when_Fp16Ops_l230_61_1 = pe_weight_fp_3_2;
        _zz_accum_int_3_4 = shadow_weight_int_3_2;
        _zz_accum_int_3_5 = pe_weight_int_3_2;
        _zz__zz_when_Fp16Ops_l230_68 = shadow_weight_fp_4_2;
        _zz__zz_when_Fp16Ops_l230_68_1 = pe_weight_fp_4_2;
        _zz_accum_int_4_4 = shadow_weight_int_4_2;
        _zz_accum_int_4_5 = pe_weight_int_4_2;
        _zz__zz_when_Fp16Ops_l230_75 = shadow_weight_fp_5_2;
        _zz__zz_when_Fp16Ops_l230_75_1 = pe_weight_fp_5_2;
        _zz_accum_int_5_4 = shadow_weight_int_5_2;
        _zz_accum_int_5_5 = pe_weight_int_5_2;
        _zz__zz_when_Fp16Ops_l230_82 = shadow_weight_fp_6_2;
        _zz__zz_when_Fp16Ops_l230_82_1 = pe_weight_fp_6_2;
        _zz_accum_int_6_4 = shadow_weight_int_6_2;
        _zz_accum_int_6_5 = pe_weight_int_6_2;
        _zz__zz_when_Fp16Ops_l230_89 = shadow_weight_fp_7_2;
        _zz__zz_when_Fp16Ops_l230_89_1 = pe_weight_fp_7_2;
        _zz_accum_int_7_4 = shadow_weight_int_7_2;
        _zz_accum_int_7_5 = pe_weight_int_7_2;
      end
      3'b011 : begin
        _zz__zz_when_Fp16Ops_l230_40 = shadow_weight_fp_0_3;
        _zz__zz_when_Fp16Ops_l230_40_1 = pe_weight_fp_0_3;
        _zz_accum_int_0_4 = shadow_weight_int_0_3;
        _zz_accum_int_0_5 = pe_weight_int_0_3;
        _zz__zz_when_Fp16Ops_l230_47 = shadow_weight_fp_1_3;
        _zz__zz_when_Fp16Ops_l230_47_1 = pe_weight_fp_1_3;
        _zz_accum_int_1_4 = shadow_weight_int_1_3;
        _zz_accum_int_1_5 = pe_weight_int_1_3;
        _zz__zz_when_Fp16Ops_l230_54 = shadow_weight_fp_2_3;
        _zz__zz_when_Fp16Ops_l230_54_1 = pe_weight_fp_2_3;
        _zz_accum_int_2_4 = shadow_weight_int_2_3;
        _zz_accum_int_2_5 = pe_weight_int_2_3;
        _zz__zz_when_Fp16Ops_l230_61 = shadow_weight_fp_3_3;
        _zz__zz_when_Fp16Ops_l230_61_1 = pe_weight_fp_3_3;
        _zz_accum_int_3_4 = shadow_weight_int_3_3;
        _zz_accum_int_3_5 = pe_weight_int_3_3;
        _zz__zz_when_Fp16Ops_l230_68 = shadow_weight_fp_4_3;
        _zz__zz_when_Fp16Ops_l230_68_1 = pe_weight_fp_4_3;
        _zz_accum_int_4_4 = shadow_weight_int_4_3;
        _zz_accum_int_4_5 = pe_weight_int_4_3;
        _zz__zz_when_Fp16Ops_l230_75 = shadow_weight_fp_5_3;
        _zz__zz_when_Fp16Ops_l230_75_1 = pe_weight_fp_5_3;
        _zz_accum_int_5_4 = shadow_weight_int_5_3;
        _zz_accum_int_5_5 = pe_weight_int_5_3;
        _zz__zz_when_Fp16Ops_l230_82 = shadow_weight_fp_6_3;
        _zz__zz_when_Fp16Ops_l230_82_1 = pe_weight_fp_6_3;
        _zz_accum_int_6_4 = shadow_weight_int_6_3;
        _zz_accum_int_6_5 = pe_weight_int_6_3;
        _zz__zz_when_Fp16Ops_l230_89 = shadow_weight_fp_7_3;
        _zz__zz_when_Fp16Ops_l230_89_1 = pe_weight_fp_7_3;
        _zz_accum_int_7_4 = shadow_weight_int_7_3;
        _zz_accum_int_7_5 = pe_weight_int_7_3;
      end
      3'b100 : begin
        _zz__zz_when_Fp16Ops_l230_40 = shadow_weight_fp_0_4;
        _zz__zz_when_Fp16Ops_l230_40_1 = pe_weight_fp_0_4;
        _zz_accum_int_0_4 = shadow_weight_int_0_4;
        _zz_accum_int_0_5 = pe_weight_int_0_4;
        _zz__zz_when_Fp16Ops_l230_47 = shadow_weight_fp_1_4;
        _zz__zz_when_Fp16Ops_l230_47_1 = pe_weight_fp_1_4;
        _zz_accum_int_1_4 = shadow_weight_int_1_4;
        _zz_accum_int_1_5 = pe_weight_int_1_4;
        _zz__zz_when_Fp16Ops_l230_54 = shadow_weight_fp_2_4;
        _zz__zz_when_Fp16Ops_l230_54_1 = pe_weight_fp_2_4;
        _zz_accum_int_2_4 = shadow_weight_int_2_4;
        _zz_accum_int_2_5 = pe_weight_int_2_4;
        _zz__zz_when_Fp16Ops_l230_61 = shadow_weight_fp_3_4;
        _zz__zz_when_Fp16Ops_l230_61_1 = pe_weight_fp_3_4;
        _zz_accum_int_3_4 = shadow_weight_int_3_4;
        _zz_accum_int_3_5 = pe_weight_int_3_4;
        _zz__zz_when_Fp16Ops_l230_68 = shadow_weight_fp_4_4;
        _zz__zz_when_Fp16Ops_l230_68_1 = pe_weight_fp_4_4;
        _zz_accum_int_4_4 = shadow_weight_int_4_4;
        _zz_accum_int_4_5 = pe_weight_int_4_4;
        _zz__zz_when_Fp16Ops_l230_75 = shadow_weight_fp_5_4;
        _zz__zz_when_Fp16Ops_l230_75_1 = pe_weight_fp_5_4;
        _zz_accum_int_5_4 = shadow_weight_int_5_4;
        _zz_accum_int_5_5 = pe_weight_int_5_4;
        _zz__zz_when_Fp16Ops_l230_82 = shadow_weight_fp_6_4;
        _zz__zz_when_Fp16Ops_l230_82_1 = pe_weight_fp_6_4;
        _zz_accum_int_6_4 = shadow_weight_int_6_4;
        _zz_accum_int_6_5 = pe_weight_int_6_4;
        _zz__zz_when_Fp16Ops_l230_89 = shadow_weight_fp_7_4;
        _zz__zz_when_Fp16Ops_l230_89_1 = pe_weight_fp_7_4;
        _zz_accum_int_7_4 = shadow_weight_int_7_4;
        _zz_accum_int_7_5 = pe_weight_int_7_4;
      end
      3'b101 : begin
        _zz__zz_when_Fp16Ops_l230_40 = shadow_weight_fp_0_5;
        _zz__zz_when_Fp16Ops_l230_40_1 = pe_weight_fp_0_5;
        _zz_accum_int_0_4 = shadow_weight_int_0_5;
        _zz_accum_int_0_5 = pe_weight_int_0_5;
        _zz__zz_when_Fp16Ops_l230_47 = shadow_weight_fp_1_5;
        _zz__zz_when_Fp16Ops_l230_47_1 = pe_weight_fp_1_5;
        _zz_accum_int_1_4 = shadow_weight_int_1_5;
        _zz_accum_int_1_5 = pe_weight_int_1_5;
        _zz__zz_when_Fp16Ops_l230_54 = shadow_weight_fp_2_5;
        _zz__zz_when_Fp16Ops_l230_54_1 = pe_weight_fp_2_5;
        _zz_accum_int_2_4 = shadow_weight_int_2_5;
        _zz_accum_int_2_5 = pe_weight_int_2_5;
        _zz__zz_when_Fp16Ops_l230_61 = shadow_weight_fp_3_5;
        _zz__zz_when_Fp16Ops_l230_61_1 = pe_weight_fp_3_5;
        _zz_accum_int_3_4 = shadow_weight_int_3_5;
        _zz_accum_int_3_5 = pe_weight_int_3_5;
        _zz__zz_when_Fp16Ops_l230_68 = shadow_weight_fp_4_5;
        _zz__zz_when_Fp16Ops_l230_68_1 = pe_weight_fp_4_5;
        _zz_accum_int_4_4 = shadow_weight_int_4_5;
        _zz_accum_int_4_5 = pe_weight_int_4_5;
        _zz__zz_when_Fp16Ops_l230_75 = shadow_weight_fp_5_5;
        _zz__zz_when_Fp16Ops_l230_75_1 = pe_weight_fp_5_5;
        _zz_accum_int_5_4 = shadow_weight_int_5_5;
        _zz_accum_int_5_5 = pe_weight_int_5_5;
        _zz__zz_when_Fp16Ops_l230_82 = shadow_weight_fp_6_5;
        _zz__zz_when_Fp16Ops_l230_82_1 = pe_weight_fp_6_5;
        _zz_accum_int_6_4 = shadow_weight_int_6_5;
        _zz_accum_int_6_5 = pe_weight_int_6_5;
        _zz__zz_when_Fp16Ops_l230_89 = shadow_weight_fp_7_5;
        _zz__zz_when_Fp16Ops_l230_89_1 = pe_weight_fp_7_5;
        _zz_accum_int_7_4 = shadow_weight_int_7_5;
        _zz_accum_int_7_5 = pe_weight_int_7_5;
      end
      3'b110 : begin
        _zz__zz_when_Fp16Ops_l230_40 = shadow_weight_fp_0_6;
        _zz__zz_when_Fp16Ops_l230_40_1 = pe_weight_fp_0_6;
        _zz_accum_int_0_4 = shadow_weight_int_0_6;
        _zz_accum_int_0_5 = pe_weight_int_0_6;
        _zz__zz_when_Fp16Ops_l230_47 = shadow_weight_fp_1_6;
        _zz__zz_when_Fp16Ops_l230_47_1 = pe_weight_fp_1_6;
        _zz_accum_int_1_4 = shadow_weight_int_1_6;
        _zz_accum_int_1_5 = pe_weight_int_1_6;
        _zz__zz_when_Fp16Ops_l230_54 = shadow_weight_fp_2_6;
        _zz__zz_when_Fp16Ops_l230_54_1 = pe_weight_fp_2_6;
        _zz_accum_int_2_4 = shadow_weight_int_2_6;
        _zz_accum_int_2_5 = pe_weight_int_2_6;
        _zz__zz_when_Fp16Ops_l230_61 = shadow_weight_fp_3_6;
        _zz__zz_when_Fp16Ops_l230_61_1 = pe_weight_fp_3_6;
        _zz_accum_int_3_4 = shadow_weight_int_3_6;
        _zz_accum_int_3_5 = pe_weight_int_3_6;
        _zz__zz_when_Fp16Ops_l230_68 = shadow_weight_fp_4_6;
        _zz__zz_when_Fp16Ops_l230_68_1 = pe_weight_fp_4_6;
        _zz_accum_int_4_4 = shadow_weight_int_4_6;
        _zz_accum_int_4_5 = pe_weight_int_4_6;
        _zz__zz_when_Fp16Ops_l230_75 = shadow_weight_fp_5_6;
        _zz__zz_when_Fp16Ops_l230_75_1 = pe_weight_fp_5_6;
        _zz_accum_int_5_4 = shadow_weight_int_5_6;
        _zz_accum_int_5_5 = pe_weight_int_5_6;
        _zz__zz_when_Fp16Ops_l230_82 = shadow_weight_fp_6_6;
        _zz__zz_when_Fp16Ops_l230_82_1 = pe_weight_fp_6_6;
        _zz_accum_int_6_4 = shadow_weight_int_6_6;
        _zz_accum_int_6_5 = pe_weight_int_6_6;
        _zz__zz_when_Fp16Ops_l230_89 = shadow_weight_fp_7_6;
        _zz__zz_when_Fp16Ops_l230_89_1 = pe_weight_fp_7_6;
        _zz_accum_int_7_4 = shadow_weight_int_7_6;
        _zz_accum_int_7_5 = pe_weight_int_7_6;
      end
      default : begin
        _zz__zz_when_Fp16Ops_l230_40 = shadow_weight_fp_0_7;
        _zz__zz_when_Fp16Ops_l230_40_1 = pe_weight_fp_0_7;
        _zz_accum_int_0_4 = shadow_weight_int_0_7;
        _zz_accum_int_0_5 = pe_weight_int_0_7;
        _zz__zz_when_Fp16Ops_l230_47 = shadow_weight_fp_1_7;
        _zz__zz_when_Fp16Ops_l230_47_1 = pe_weight_fp_1_7;
        _zz_accum_int_1_4 = shadow_weight_int_1_7;
        _zz_accum_int_1_5 = pe_weight_int_1_7;
        _zz__zz_when_Fp16Ops_l230_54 = shadow_weight_fp_2_7;
        _zz__zz_when_Fp16Ops_l230_54_1 = pe_weight_fp_2_7;
        _zz_accum_int_2_4 = shadow_weight_int_2_7;
        _zz_accum_int_2_5 = pe_weight_int_2_7;
        _zz__zz_when_Fp16Ops_l230_61 = shadow_weight_fp_3_7;
        _zz__zz_when_Fp16Ops_l230_61_1 = pe_weight_fp_3_7;
        _zz_accum_int_3_4 = shadow_weight_int_3_7;
        _zz_accum_int_3_5 = pe_weight_int_3_7;
        _zz__zz_when_Fp16Ops_l230_68 = shadow_weight_fp_4_7;
        _zz__zz_when_Fp16Ops_l230_68_1 = pe_weight_fp_4_7;
        _zz_accum_int_4_4 = shadow_weight_int_4_7;
        _zz_accum_int_4_5 = pe_weight_int_4_7;
        _zz__zz_when_Fp16Ops_l230_75 = shadow_weight_fp_5_7;
        _zz__zz_when_Fp16Ops_l230_75_1 = pe_weight_fp_5_7;
        _zz_accum_int_5_4 = shadow_weight_int_5_7;
        _zz_accum_int_5_5 = pe_weight_int_5_7;
        _zz__zz_when_Fp16Ops_l230_82 = shadow_weight_fp_6_7;
        _zz__zz_when_Fp16Ops_l230_82_1 = pe_weight_fp_6_7;
        _zz_accum_int_6_4 = shadow_weight_int_6_7;
        _zz_accum_int_6_5 = pe_weight_int_6_7;
        _zz__zz_when_Fp16Ops_l230_89 = shadow_weight_fp_7_7;
        _zz__zz_when_Fp16Ops_l230_89_1 = pe_weight_fp_7_7;
        _zz_accum_int_7_4 = shadow_weight_int_7_7;
        _zz_accum_int_7_5 = pe_weight_int_7_7;
      end
    endcase
  end

  `ifndef SYNTHESIS
  always @(*) begin
    case(state_1)
      State_IDLE : state_1_string = "IDLE       ";
      State_LOAD_WEIGHT : state_1_string = "LOAD_WEIGHT";
      State_COMPUTE : state_1_string = "COMPUTE    ";
      State_DEQUANT : state_1_string = "DEQUANT    ";
      State_DONE : state_1_string = "DONE       ";
      default : state_1_string = "???????????";
    endcase
  end
  `endif

  assign MODE_W4A4 = 2'b00;
  assign MODE_W4A8 = 2'b01;
  assign MODE_FP16 = 2'b10;
  always @(*) begin
    act_int4 = 8'h0;
    if(when_MacArrayV2_l123) begin
      act_int4 = {{4{_zz_act_int4[3]}}, _zz_act_int4};
    end
    if(when_MacArrayV2_l123_1) begin
      act_int4 = {{4{_zz_act_int4_1[3]}}, _zz_act_int4_1};
    end
    if(when_MacArrayV2_l123_2) begin
      act_int4 = {{4{_zz_act_int4_2[3]}}, _zz_act_int4_2};
    end
    if(when_MacArrayV2_l123_3) begin
      act_int4 = {{4{_zz_act_int4_3[3]}}, _zz_act_int4_3};
    end
    if(when_MacArrayV2_l123_4) begin
      act_int4 = {{4{_zz_act_int4_4[3]}}, _zz_act_int4_4};
    end
    if(when_MacArrayV2_l123_5) begin
      act_int4 = {{4{_zz_act_int4_5[3]}}, _zz_act_int4_5};
    end
    if(when_MacArrayV2_l123_6) begin
      act_int4 = {{4{_zz_act_int4_6[3]}}, _zz_act_int4_6};
    end
    if(when_MacArrayV2_l123_7) begin
      act_int4 = {{4{_zz_act_int4_7[3]}}, _zz_act_int4_7};
    end
  end

  assign when_MacArrayV2_l123 = (colCnt == 3'b000);
  assign when_MacArrayV2_l123_1 = (colCnt == 3'b001);
  assign when_MacArrayV2_l123_2 = (colCnt == 3'b010);
  assign when_MacArrayV2_l123_3 = (colCnt == 3'b011);
  assign when_MacArrayV2_l123_4 = (colCnt == 3'b100);
  assign when_MacArrayV2_l123_5 = (colCnt == 3'b101);
  assign when_MacArrayV2_l123_6 = (colCnt == 3'b110);
  assign when_MacArrayV2_l123_7 = (colCnt == 3'b111);
  always @(*) begin
    act_int8 = 8'h0;
    if(when_MacArrayV2_l139) begin
      act_int8 = io_activations[7 : 0];
    end
    if(when_MacArrayV2_l139_1) begin
      act_int8 = io_activations[15 : 8];
    end
    if(when_MacArrayV2_l139_2) begin
      act_int8 = io_activations[23 : 16];
    end
    if(when_MacArrayV2_l139_3) begin
      act_int8 = io_activations[31 : 24];
    end
    if(when_MacArrayV2_l139_4) begin
      act_int8 = io_activations[39 : 32];
    end
    if(when_MacArrayV2_l139_5) begin
      act_int8 = io_activations[47 : 40];
    end
    if(when_MacArrayV2_l139_6) begin
      act_int8 = io_activations[55 : 48];
    end
    if(when_MacArrayV2_l139_7) begin
      act_int8 = io_activations[63 : 56];
    end
  end

  assign when_MacArrayV2_l139 = (colCnt == 3'b000);
  assign when_MacArrayV2_l139_1 = (colCnt == 3'b001);
  assign when_MacArrayV2_l139_2 = (colCnt == 3'b010);
  assign when_MacArrayV2_l139_3 = (colCnt == 3'b011);
  assign when_MacArrayV2_l139_4 = (colCnt == 3'b100);
  assign when_MacArrayV2_l139_5 = (colCnt == 3'b101);
  assign when_MacArrayV2_l139_6 = (colCnt == 3'b110);
  assign when_MacArrayV2_l139_7 = (colCnt == 3'b111);
  always @(*) begin
    act_fp16 = 16'h0;
    if(when_MacArrayV2_l148) begin
      act_fp16 = io_activations[15 : 0];
    end
    if(when_MacArrayV2_l148_1) begin
      act_fp16 = io_activations[31 : 16];
    end
    if(when_MacArrayV2_l148_2) begin
      act_fp16 = io_activations[47 : 32];
    end
    if(when_MacArrayV2_l148_3) begin
      act_fp16 = io_activations[63 : 48];
    end
    if(when_MacArrayV2_l148_4) begin
      act_fp16 = io_activations[79 : 64];
    end
    if(when_MacArrayV2_l148_5) begin
      act_fp16 = io_activations[95 : 80];
    end
    if(when_MacArrayV2_l148_6) begin
      act_fp16 = io_activations[111 : 96];
    end
    if(when_MacArrayV2_l148_7) begin
      act_fp16 = io_activations[127 : 112];
    end
  end

  assign when_MacArrayV2_l148 = (colCnt == 3'b000);
  assign when_MacArrayV2_l148_1 = (colCnt == 3'b001);
  assign when_MacArrayV2_l148_2 = (colCnt == 3'b010);
  assign when_MacArrayV2_l148_3 = (colCnt == 3'b011);
  assign when_MacArrayV2_l148_4 = (colCnt == 3'b100);
  assign when_MacArrayV2_l148_5 = (colCnt == 3'b101);
  assign when_MacArrayV2_l148_6 = (colCnt == 3'b110);
  assign when_MacArrayV2_l148_7 = (colCnt == 3'b111);
  assign act_int = ((lat_mode == MODE_W4A8) ? act_int8 : act_int4);
  assign _zz_when_Fp16Ops_l230_1 = accum_int_0[31];
  assign _zz_when_Fp16Ops_l159 = (_zz_when_Fp16Ops_l230_1 ? _zz__zz_when_Fp16Ops_l159 : accum_int_0);
  assign when_Fp16Ops_l139 = ($signed(accum_int_0) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l139) begin
      _zz_when_Fp16Ops_l230 = 16'h0;
    end else begin
      if(when_Fp16Ops_l165) begin
        _zz_when_Fp16Ops_l230 = {{_zz_when_Fp16Ops_l230_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l168) begin
          _zz_when_Fp16Ops_l230 = {_zz_when_Fp16Ops_l230_1,15'h0};
        end else begin
          _zz_when_Fp16Ops_l230 = {{_zz_when_Fp16Ops_l230_1,_zz_when_Fp16Ops_l165_5[4 : 0]},_zz_when_Fp16Ops_l230_2};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l90 = _zz_when_Fp16Ops_l159[31 : 16];
  assign _zz_when_Fp16Ops_l165 = (_zz_when_Fp16Ops_l90 == 16'h0);
  assign _zz_when_Fp16Ops_l90_1 = (_zz_when_Fp16Ops_l165 ? _zz_when_Fp16Ops_l159[15 : 0] : _zz_when_Fp16Ops_l90);
  assign _zz_when_Fp16Ops_l90_2 = _zz_when_Fp16Ops_l90_1[15 : 8];
  assign _zz_when_Fp16Ops_l90_3 = (_zz_when_Fp16Ops_l90_2 == 8'h0);
  assign _zz_when_Fp16Ops_l90_4 = (_zz_when_Fp16Ops_l90_3 ? _zz_when_Fp16Ops_l90_1[7 : 0] : _zz_when_Fp16Ops_l90_2);
  assign _zz_when_Fp16Ops_l90_5 = _zz_when_Fp16Ops_l90_4[7 : 4];
  assign _zz_when_Fp16Ops_l90_6 = (_zz_when_Fp16Ops_l90_5 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_7 = (_zz_when_Fp16Ops_l90_6 ? _zz_when_Fp16Ops_l90_4[3 : 0] : _zz_when_Fp16Ops_l90_5);
  assign when_Fp16Ops_l90 = _zz_when_Fp16Ops_l90_7[3];
  always @(*) begin
    if(when_Fp16Ops_l90) begin
      _zz_when_Fp16Ops_l165_1 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92) begin
        _zz_when_Fp16Ops_l165_1 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94) begin
          _zz_when_Fp16Ops_l165_1 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96) begin
            _zz_when_Fp16Ops_l165_1 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l165_1 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92 = _zz_when_Fp16Ops_l90_7[2];
  assign when_Fp16Ops_l94 = _zz_when_Fp16Ops_l90_7[1];
  assign when_Fp16Ops_l96 = _zz_when_Fp16Ops_l90_7[0];
  assign _zz_when_Fp16Ops_l165_2 = (_zz_when_Fp16Ops_l90_6 ? _zz__zz_when_Fp16Ops_l165_2 : _zz__zz_when_Fp16Ops_l165_2_2);
  assign _zz_when_Fp16Ops_l165_3 = (_zz_when_Fp16Ops_l90_3 ? _zz__zz_when_Fp16Ops_l165_3 : _zz__zz_when_Fp16Ops_l165_3_2);
  assign _zz_when_Fp16Ops_l165_4 = (_zz_when_Fp16Ops_l165 ? _zz__zz_when_Fp16Ops_l165_4 : _zz__zz_when_Fp16Ops_l165_4_2);
  assign _zz_when_Fp16Ops_l159_1 = (_zz_when_Fp16Ops_l159 <<< _zz_when_Fp16Ops_l165_4);
  assign _zz_when_Fp16Ops_l159_2 = (_zz__zz_when_Fp16Ops_l159_2 + _zz__zz_when_Fp16Ops_l159_2_2);
  assign when_Fp16Ops_l159 = _zz_when_Fp16Ops_l159_2[10];
  assign _zz_when_Fp16Ops_l165_5 = (_zz__zz_when_Fp16Ops_l165_5 + _zz__zz_when_Fp16Ops_l165_5_2);
  always @(*) begin
    if(when_Fp16Ops_l159) begin
      _zz_when_Fp16Ops_l230_2 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l230_2 = _zz_when_Fp16Ops_l159_2[9 : 0];
    end
  end

  assign when_Fp16Ops_l165 = (7'h1f <= _zz_when_Fp16Ops_l165_5);
  assign when_Fp16Ops_l168 = (_zz_when_Fp16Ops_l165_5 == 7'h0);
  assign _zz_when_Fp16Ops_l546_1 = _zz_when_Fp16Ops_l230[15];
  assign _zz_when_Fp16Ops_l230_3 = _zz_when_Fp16Ops_l230[14 : 10];
  assign _zz_when_Fp16Ops_l231 = _zz_when_Fp16Ops_l230[9 : 0];
  assign when_Fp16Ops_l230 = (_zz_when_Fp16Ops_l230_3 == 5'h0);
  assign when_Fp16Ops_l231 = (_zz_when_Fp16Ops_l231 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230) begin
      if(when_Fp16Ops_l231) begin
        _zz_when_Fp16Ops_l546 = {_zz_when_Fp16Ops_l546_1,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546 = {{_zz_when_Fp16Ops_l546_1,_zz__zz_when_Fp16Ops_l546},{_zz__zz_when_Fp16Ops_l546_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243) begin
        _zz_when_Fp16Ops_l546 = {{{_zz_when_Fp16Ops_l546_1,8'hff},_zz_when_Fp16Ops_l231},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546 = {{{_zz_when_Fp16Ops_l546_1,_zz__zz_when_Fp16Ops_l546_6},_zz_when_Fp16Ops_l231},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_8 = {6'd0, _zz_when_Fp16Ops_l231};
  assign _zz_when_Fp16Ops_l90_9 = _zz_when_Fp16Ops_l90_8[15 : 8];
  assign _zz_when_Fp16Ops_l90_10 = (_zz_when_Fp16Ops_l90_9 == 8'h0);
  assign _zz_when_Fp16Ops_l90_11 = (_zz_when_Fp16Ops_l90_10 ? _zz_when_Fp16Ops_l90_8[7 : 0] : _zz_when_Fp16Ops_l90_9);
  assign _zz_when_Fp16Ops_l90_12 = _zz_when_Fp16Ops_l90_11[7 : 4];
  assign _zz_when_Fp16Ops_l90_13 = (_zz_when_Fp16Ops_l90_12 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_14 = (_zz_when_Fp16Ops_l90_13 ? _zz_when_Fp16Ops_l90_11[3 : 0] : _zz_when_Fp16Ops_l90_12);
  assign when_Fp16Ops_l90_1 = _zz_when_Fp16Ops_l90_14[3];
  always @(*) begin
    if(when_Fp16Ops_l90_1) begin
      _zz_when_Fp16Ops_l546_2 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_1) begin
        _zz_when_Fp16Ops_l546_2 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_1) begin
          _zz_when_Fp16Ops_l546_2 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_1) begin
            _zz_when_Fp16Ops_l546_2 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_2 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_1 = _zz_when_Fp16Ops_l90_14[2];
  assign when_Fp16Ops_l94_1 = _zz_when_Fp16Ops_l90_14[1];
  assign when_Fp16Ops_l96_1 = _zz_when_Fp16Ops_l90_14[0];
  assign _zz_when_Fp16Ops_l546_3 = (_zz_when_Fp16Ops_l90_13 ? _zz__zz_when_Fp16Ops_l546_3 : _zz__zz_when_Fp16Ops_l546_3_2);
  assign _zz_when_Fp16Ops_l546_4 = (_zz__zz_when_Fp16Ops_l546_4 + 5'h01);
  assign when_Fp16Ops_l243 = (_zz_when_Fp16Ops_l230_3 == 5'h1f);
  assign _zz_when_Fp16Ops_l546_6 = scale_regs_0[15];
  assign _zz_when_Fp16Ops_l230_4 = scale_regs_0[14 : 10];
  assign _zz_when_Fp16Ops_l231_1 = scale_regs_0[9 : 0];
  assign when_Fp16Ops_l230_1 = (_zz_when_Fp16Ops_l230_4 == 5'h0);
  assign when_Fp16Ops_l231_1 = (_zz_when_Fp16Ops_l231_1 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_1) begin
      if(when_Fp16Ops_l231_1) begin
        _zz_when_Fp16Ops_l546_5 = {_zz_when_Fp16Ops_l546_6,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_5 = {{_zz_when_Fp16Ops_l546_6,_zz__zz_when_Fp16Ops_l546_5_1},{_zz__zz_when_Fp16Ops_l546_5_3[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_1) begin
        _zz_when_Fp16Ops_l546_5 = {{{_zz_when_Fp16Ops_l546_6,8'hff},_zz_when_Fp16Ops_l231_1},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_5 = {{{_zz_when_Fp16Ops_l546_6,_zz__zz_when_Fp16Ops_l546_5_5},_zz_when_Fp16Ops_l231_1},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_15 = {6'd0, _zz_when_Fp16Ops_l231_1};
  assign _zz_when_Fp16Ops_l90_16 = _zz_when_Fp16Ops_l90_15[15 : 8];
  assign _zz_when_Fp16Ops_l90_17 = (_zz_when_Fp16Ops_l90_16 == 8'h0);
  assign _zz_when_Fp16Ops_l90_18 = (_zz_when_Fp16Ops_l90_17 ? _zz_when_Fp16Ops_l90_15[7 : 0] : _zz_when_Fp16Ops_l90_16);
  assign _zz_when_Fp16Ops_l90_19 = _zz_when_Fp16Ops_l90_18[7 : 4];
  assign _zz_when_Fp16Ops_l90_20 = (_zz_when_Fp16Ops_l90_19 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_21 = (_zz_when_Fp16Ops_l90_20 ? _zz_when_Fp16Ops_l90_18[3 : 0] : _zz_when_Fp16Ops_l90_19);
  assign when_Fp16Ops_l90_2 = _zz_when_Fp16Ops_l90_21[3];
  always @(*) begin
    if(when_Fp16Ops_l90_2) begin
      _zz_when_Fp16Ops_l546_7 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_2) begin
        _zz_when_Fp16Ops_l546_7 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_2) begin
          _zz_when_Fp16Ops_l546_7 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_2) begin
            _zz_when_Fp16Ops_l546_7 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_7 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_2 = _zz_when_Fp16Ops_l90_21[2];
  assign when_Fp16Ops_l94_2 = _zz_when_Fp16Ops_l90_21[1];
  assign when_Fp16Ops_l96_2 = _zz_when_Fp16Ops_l90_21[0];
  assign _zz_when_Fp16Ops_l546_8 = (_zz_when_Fp16Ops_l90_20 ? _zz__zz_when_Fp16Ops_l546_8 : _zz__zz_when_Fp16Ops_l546_8_2);
  assign _zz_when_Fp16Ops_l546_9 = (_zz__zz_when_Fp16Ops_l546_9 + 5'h01);
  assign when_Fp16Ops_l243_1 = (_zz_when_Fp16Ops_l230_4 == 5'h1f);
  assign _zz_when_Fp16Ops_l496_1 = (_zz_when_Fp16Ops_l546[31] ^ _zz_when_Fp16Ops_l546_5[31]);
  assign when_Fp16Ops_l546 = (((_zz_when_Fp16Ops_l546[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l546_5[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_5[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l546) begin
      _zz_when_Fp16Ops_l496 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l548) begin
        _zz_when_Fp16Ops_l496 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l550) begin
          _zz_when_Fp16Ops_l496 = {{_zz_when_Fp16Ops_l496_1,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l552) begin
            _zz_when_Fp16Ops_l496 = {_zz_when_Fp16Ops_l496_1,31'h0};
          end else begin
            if(when_Fp16Ops_l584) begin
              _zz_when_Fp16Ops_l496 = {{_zz_when_Fp16Ops_l496_1,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l586) begin
                _zz_when_Fp16Ops_l496 = {_zz_when_Fp16Ops_l496_1,31'h0};
              end else begin
                _zz_when_Fp16Ops_l496 = {{_zz_when_Fp16Ops_l496_1,_zz__zz_when_Fp16Ops_l496},_zz_when_Fp16Ops_l496_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l568 = ({1'b1,_zz_when_Fp16Ops_l546[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l546_5[22 : 0]});
  assign when_Fp16Ops_l568 = _zz_when_Fp16Ops_l568[47];
  always @(*) begin
    if(when_Fp16Ops_l568) begin
      _zz_when_Fp16Ops_l581 = _zz_when_Fp16Ops_l568[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l581 = _zz_when_Fp16Ops_l568[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l568) begin
      _zz_when_Fp16Ops_l581_1 = _zz_when_Fp16Ops_l568[23];
    end else begin
      _zz_when_Fp16Ops_l581_1 = _zz_when_Fp16Ops_l568[22];
    end
  end

  assign _zz_when_Fp16Ops_l581_2 = (_zz__zz_when_Fp16Ops_l581_2 + _zz__zz_when_Fp16Ops_l581_2_1);
  assign when_Fp16Ops_l581 = _zz_when_Fp16Ops_l581_2[23];
  assign _zz_when_Fp16Ops_l584 = ($signed(_zz__zz_when_Fp16Ops_l584) + $signed(_zz__zz_when_Fp16Ops_l584_12));
  always @(*) begin
    if(when_Fp16Ops_l581) begin
      _zz_when_Fp16Ops_l496_2 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l496_2 = _zz_when_Fp16Ops_l581_2[22 : 0];
    end
  end

  assign when_Fp16Ops_l584 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l584));
  assign when_Fp16Ops_l586 = ($signed(_zz_when_Fp16Ops_l584) <= $signed(10'h0));
  assign when_Fp16Ops_l548 = ((((_zz_when_Fp16Ops_l546[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l546_5[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l546[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l546_5[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_5[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l550 = (((_zz_when_Fp16Ops_l546[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l546_5[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_5[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l552 = ((_zz_when_Fp16Ops_l546[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l546_5[30 : 0] == 31'h0));
  assign _zz_dequant_fp16_0_1 = _zz_when_Fp16Ops_l496[31];
  assign _zz_dequant_fp16_0_2 = {1'b1,_zz_when_Fp16Ops_l496[22 : 0]};
  assign _zz_when_Fp16Ops_l473 = ($signed(_zz__zz_when_Fp16Ops_l473) - $signed(10'h070));
  assign when_Fp16Ops_l473 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473));
  assign when_Fp16Ops_l461 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473)) && ($signed(_zz_when_Fp16Ops_l473) < $signed(10'h01f)));
  assign when_Fp16Ops_l467 = (($signed(_zz_when_Fp16Ops_l473) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473)));
  assign _zz_dequant_fp16_0_3 = {8'h0,_zz_dequant_fp16_0_2};
  assign _zz_dequant_fp16_0_4 = (_zz__zz_dequant_fp16_0_4 - 5'h02);
  assign _zz_dequant_fp16_0_5 = (_zz_dequant_fp16_0_3 >>> _zz_dequant_fp16_0_4);
  always @(*) begin
    if(when_Fp16Ops_l461) begin
      _zz_dequant_fp16_0_6 = _zz_dequant_fp16_0_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467) begin
        _zz_dequant_fp16_0_6 = _zz_dequant_fp16_0_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473) begin
          _zz_dequant_fp16_0_6 = 10'h0;
        end else begin
          _zz_dequant_fp16_0_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461) begin
      _zz_dequant_fp16_0_7 = _zz_dequant_fp16_0_2[12];
    end else begin
      if(when_Fp16Ops_l467) begin
        _zz_dequant_fp16_0_7 = _zz_dequant_fp16_0_5[1];
      end else begin
        if(when_Fp16Ops_l473) begin
          _zz_dequant_fp16_0_7 = 1'b0;
        end else begin
          _zz_dequant_fp16_0_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461) begin
      _zz_dequant_fp16_0_8 = _zz_dequant_fp16_0_2[11];
    end else begin
      if(when_Fp16Ops_l467) begin
        _zz_dequant_fp16_0_8 = _zz_dequant_fp16_0_5[0];
      end else begin
        if(when_Fp16Ops_l473) begin
          _zz_dequant_fp16_0_8 = 1'b0;
        end else begin
          _zz_dequant_fp16_0_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461) begin
      _zz_dequant_fp16_0_9 = (|_zz_dequant_fp16_0_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467) begin
        _zz_dequant_fp16_0_9 = (|(_zz_dequant_fp16_0_3 & _zz__zz_dequant_fp16_0_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473) begin
          _zz_dequant_fp16_0_9 = 1'b0;
        end else begin
          _zz_dequant_fp16_0_9 = (|_zz_dequant_fp16_0_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461) begin
      _zz_when_Fp16Ops_l499 = _zz_when_Fp16Ops_l473;
    end else begin
      if(when_Fp16Ops_l467) begin
        _zz_when_Fp16Ops_l499 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473) begin
          _zz_when_Fp16Ops_l499 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499 = 10'h0;
        end
      end
    end
  end

  assign _zz_dequant_fp16_0_10 = (_zz__zz_dequant_fp16_0_10 + _zz__zz_dequant_fp16_0_10_1);
  assign _zz_when_Fp16Ops_l499_1 = _zz_dequant_fp16_0_10[10];
  assign _zz_when_Fp16Ops_l499_2 = ($signed(_zz_when_Fp16Ops_l499) + $signed(_zz__zz_when_Fp16Ops_l499_2));
  assign _zz_dequant_fp16_0_11 = (_zz_when_Fp16Ops_l499_1 ? 10'h0 : _zz_dequant_fp16_0_10[9 : 0]);
  assign when_Fp16Ops_l496 = ((_zz_when_Fp16Ops_l496[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496) begin
      _zz_dequant_fp16_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497) begin
        _zz_dequant_fp16_0 = {{_zz_dequant_fp16_0_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498) begin
          _zz_dequant_fp16_0 = {_zz_dequant_fp16_0_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499) begin
            _zz_dequant_fp16_0 = {{_zz_dequant_fp16_0_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500) begin
              _zz_dequant_fp16_0 = {{_zz_dequant_fp16_0_1,5'h0},_zz_dequant_fp16_0_11};
            end else begin
              if(when_Fp16Ops_l501) begin
                _zz_dequant_fp16_0 = {{_zz_dequant_fp16_0_1,_zz__zz_dequant_fp16_0},_zz_dequant_fp16_0_11};
              end else begin
                _zz_dequant_fp16_0 = {_zz_dequant_fp16_0_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497 = ((_zz_when_Fp16Ops_l496[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498 = (_zz_when_Fp16Ops_l496[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_2));
  assign when_Fp16Ops_l500 = ($signed(_zz_when_Fp16Ops_l499_2) == $signed(10'h0));
  assign when_Fp16Ops_l501 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_2));
  assign dequant_fp16_0 = _zz_dequant_fp16_0;
  assign _zz_when_Fp16Ops_l230_6 = accum_int_1[31];
  assign _zz_when_Fp16Ops_l159_3 = (_zz_when_Fp16Ops_l230_6 ? _zz__zz_when_Fp16Ops_l159_3 : accum_int_1);
  assign when_Fp16Ops_l139_1 = ($signed(accum_int_1) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l139_1) begin
      _zz_when_Fp16Ops_l230_5 = 16'h0;
    end else begin
      if(when_Fp16Ops_l165_1) begin
        _zz_when_Fp16Ops_l230_5 = {{_zz_when_Fp16Ops_l230_6,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l168_1) begin
          _zz_when_Fp16Ops_l230_5 = {_zz_when_Fp16Ops_l230_6,15'h0};
        end else begin
          _zz_when_Fp16Ops_l230_5 = {{_zz_when_Fp16Ops_l230_6,_zz_when_Fp16Ops_l165_11[4 : 0]},_zz_when_Fp16Ops_l230_7};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_22 = _zz_when_Fp16Ops_l159_3[31 : 16];
  assign _zz_when_Fp16Ops_l165_6 = (_zz_when_Fp16Ops_l90_22 == 16'h0);
  assign _zz_when_Fp16Ops_l90_23 = (_zz_when_Fp16Ops_l165_6 ? _zz_when_Fp16Ops_l159_3[15 : 0] : _zz_when_Fp16Ops_l90_22);
  assign _zz_when_Fp16Ops_l90_24 = _zz_when_Fp16Ops_l90_23[15 : 8];
  assign _zz_when_Fp16Ops_l90_25 = (_zz_when_Fp16Ops_l90_24 == 8'h0);
  assign _zz_when_Fp16Ops_l90_26 = (_zz_when_Fp16Ops_l90_25 ? _zz_when_Fp16Ops_l90_23[7 : 0] : _zz_when_Fp16Ops_l90_24);
  assign _zz_when_Fp16Ops_l90_27 = _zz_when_Fp16Ops_l90_26[7 : 4];
  assign _zz_when_Fp16Ops_l90_28 = (_zz_when_Fp16Ops_l90_27 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_29 = (_zz_when_Fp16Ops_l90_28 ? _zz_when_Fp16Ops_l90_26[3 : 0] : _zz_when_Fp16Ops_l90_27);
  assign when_Fp16Ops_l90_3 = _zz_when_Fp16Ops_l90_29[3];
  always @(*) begin
    if(when_Fp16Ops_l90_3) begin
      _zz_when_Fp16Ops_l165_7 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_3) begin
        _zz_when_Fp16Ops_l165_7 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_3) begin
          _zz_when_Fp16Ops_l165_7 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_3) begin
            _zz_when_Fp16Ops_l165_7 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l165_7 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_3 = _zz_when_Fp16Ops_l90_29[2];
  assign when_Fp16Ops_l94_3 = _zz_when_Fp16Ops_l90_29[1];
  assign when_Fp16Ops_l96_3 = _zz_when_Fp16Ops_l90_29[0];
  assign _zz_when_Fp16Ops_l165_8 = (_zz_when_Fp16Ops_l90_28 ? _zz__zz_when_Fp16Ops_l165_8 : _zz__zz_when_Fp16Ops_l165_8_2);
  assign _zz_when_Fp16Ops_l165_9 = (_zz_when_Fp16Ops_l90_25 ? _zz__zz_when_Fp16Ops_l165_9 : _zz__zz_when_Fp16Ops_l165_9_2);
  assign _zz_when_Fp16Ops_l165_10 = (_zz_when_Fp16Ops_l165_6 ? _zz__zz_when_Fp16Ops_l165_10 : _zz__zz_when_Fp16Ops_l165_10_2);
  assign _zz_when_Fp16Ops_l159_4 = (_zz_when_Fp16Ops_l159_3 <<< _zz_when_Fp16Ops_l165_10);
  assign _zz_when_Fp16Ops_l159_5 = (_zz__zz_when_Fp16Ops_l159_5 + _zz__zz_when_Fp16Ops_l159_5_2);
  assign when_Fp16Ops_l159_1 = _zz_when_Fp16Ops_l159_5[10];
  assign _zz_when_Fp16Ops_l165_11 = (_zz__zz_when_Fp16Ops_l165_11 + _zz__zz_when_Fp16Ops_l165_11_2);
  always @(*) begin
    if(when_Fp16Ops_l159_1) begin
      _zz_when_Fp16Ops_l230_7 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l230_7 = _zz_when_Fp16Ops_l159_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l165_1 = (7'h1f <= _zz_when_Fp16Ops_l165_11);
  assign when_Fp16Ops_l168_1 = (_zz_when_Fp16Ops_l165_11 == 7'h0);
  assign _zz_when_Fp16Ops_l546_11 = _zz_when_Fp16Ops_l230_5[15];
  assign _zz_when_Fp16Ops_l230_8 = _zz_when_Fp16Ops_l230_5[14 : 10];
  assign _zz_when_Fp16Ops_l231_2 = _zz_when_Fp16Ops_l230_5[9 : 0];
  assign when_Fp16Ops_l230_2 = (_zz_when_Fp16Ops_l230_8 == 5'h0);
  assign when_Fp16Ops_l231_2 = (_zz_when_Fp16Ops_l231_2 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_2) begin
      if(when_Fp16Ops_l231_2) begin
        _zz_when_Fp16Ops_l546_10 = {_zz_when_Fp16Ops_l546_11,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_10 = {{_zz_when_Fp16Ops_l546_11,_zz__zz_when_Fp16Ops_l546_10},{_zz__zz_when_Fp16Ops_l546_10_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_2) begin
        _zz_when_Fp16Ops_l546_10 = {{{_zz_when_Fp16Ops_l546_11,8'hff},_zz_when_Fp16Ops_l231_2},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_10 = {{{_zz_when_Fp16Ops_l546_11,_zz__zz_when_Fp16Ops_l546_10_4},_zz_when_Fp16Ops_l231_2},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_30 = {6'd0, _zz_when_Fp16Ops_l231_2};
  assign _zz_when_Fp16Ops_l90_31 = _zz_when_Fp16Ops_l90_30[15 : 8];
  assign _zz_when_Fp16Ops_l90_32 = (_zz_when_Fp16Ops_l90_31 == 8'h0);
  assign _zz_when_Fp16Ops_l90_33 = (_zz_when_Fp16Ops_l90_32 ? _zz_when_Fp16Ops_l90_30[7 : 0] : _zz_when_Fp16Ops_l90_31);
  assign _zz_when_Fp16Ops_l90_34 = _zz_when_Fp16Ops_l90_33[7 : 4];
  assign _zz_when_Fp16Ops_l90_35 = (_zz_when_Fp16Ops_l90_34 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_36 = (_zz_when_Fp16Ops_l90_35 ? _zz_when_Fp16Ops_l90_33[3 : 0] : _zz_when_Fp16Ops_l90_34);
  assign when_Fp16Ops_l90_4 = _zz_when_Fp16Ops_l90_36[3];
  always @(*) begin
    if(when_Fp16Ops_l90_4) begin
      _zz_when_Fp16Ops_l546_12 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_4) begin
        _zz_when_Fp16Ops_l546_12 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_4) begin
          _zz_when_Fp16Ops_l546_12 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_4) begin
            _zz_when_Fp16Ops_l546_12 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_12 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_4 = _zz_when_Fp16Ops_l90_36[2];
  assign when_Fp16Ops_l94_4 = _zz_when_Fp16Ops_l90_36[1];
  assign when_Fp16Ops_l96_4 = _zz_when_Fp16Ops_l90_36[0];
  assign _zz_when_Fp16Ops_l546_13 = (_zz_when_Fp16Ops_l90_35 ? _zz__zz_when_Fp16Ops_l546_13 : _zz__zz_when_Fp16Ops_l546_13_2);
  assign _zz_when_Fp16Ops_l546_14 = (_zz__zz_when_Fp16Ops_l546_14 + 5'h01);
  assign when_Fp16Ops_l243_2 = (_zz_when_Fp16Ops_l230_8 == 5'h1f);
  assign _zz_when_Fp16Ops_l546_16 = scale_regs_1[15];
  assign _zz_when_Fp16Ops_l230_9 = scale_regs_1[14 : 10];
  assign _zz_when_Fp16Ops_l231_3 = scale_regs_1[9 : 0];
  assign when_Fp16Ops_l230_3 = (_zz_when_Fp16Ops_l230_9 == 5'h0);
  assign when_Fp16Ops_l231_3 = (_zz_when_Fp16Ops_l231_3 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_3) begin
      if(when_Fp16Ops_l231_3) begin
        _zz_when_Fp16Ops_l546_15 = {_zz_when_Fp16Ops_l546_16,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_15 = {{_zz_when_Fp16Ops_l546_16,_zz__zz_when_Fp16Ops_l546_15},{_zz__zz_when_Fp16Ops_l546_15_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_3) begin
        _zz_when_Fp16Ops_l546_15 = {{{_zz_when_Fp16Ops_l546_16,8'hff},_zz_when_Fp16Ops_l231_3},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_15 = {{{_zz_when_Fp16Ops_l546_16,_zz__zz_when_Fp16Ops_l546_15_4},_zz_when_Fp16Ops_l231_3},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_37 = {6'd0, _zz_when_Fp16Ops_l231_3};
  assign _zz_when_Fp16Ops_l90_38 = _zz_when_Fp16Ops_l90_37[15 : 8];
  assign _zz_when_Fp16Ops_l90_39 = (_zz_when_Fp16Ops_l90_38 == 8'h0);
  assign _zz_when_Fp16Ops_l90_40 = (_zz_when_Fp16Ops_l90_39 ? _zz_when_Fp16Ops_l90_37[7 : 0] : _zz_when_Fp16Ops_l90_38);
  assign _zz_when_Fp16Ops_l90_41 = _zz_when_Fp16Ops_l90_40[7 : 4];
  assign _zz_when_Fp16Ops_l90_42 = (_zz_when_Fp16Ops_l90_41 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_43 = (_zz_when_Fp16Ops_l90_42 ? _zz_when_Fp16Ops_l90_40[3 : 0] : _zz_when_Fp16Ops_l90_41);
  assign when_Fp16Ops_l90_5 = _zz_when_Fp16Ops_l90_43[3];
  always @(*) begin
    if(when_Fp16Ops_l90_5) begin
      _zz_when_Fp16Ops_l546_17 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_5) begin
        _zz_when_Fp16Ops_l546_17 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_5) begin
          _zz_when_Fp16Ops_l546_17 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_5) begin
            _zz_when_Fp16Ops_l546_17 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_17 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_5 = _zz_when_Fp16Ops_l90_43[2];
  assign when_Fp16Ops_l94_5 = _zz_when_Fp16Ops_l90_43[1];
  assign when_Fp16Ops_l96_5 = _zz_when_Fp16Ops_l90_43[0];
  assign _zz_when_Fp16Ops_l546_18 = (_zz_when_Fp16Ops_l90_42 ? _zz__zz_when_Fp16Ops_l546_18 : _zz__zz_when_Fp16Ops_l546_18_2);
  assign _zz_when_Fp16Ops_l546_19 = (_zz__zz_when_Fp16Ops_l546_19 + 5'h01);
  assign when_Fp16Ops_l243_3 = (_zz_when_Fp16Ops_l230_9 == 5'h1f);
  assign _zz_when_Fp16Ops_l496_4 = (_zz_when_Fp16Ops_l546_10[31] ^ _zz_when_Fp16Ops_l546_15[31]);
  assign when_Fp16Ops_l546_1 = (((_zz_when_Fp16Ops_l546_10[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_10[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l546_15[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_15[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l546_1) begin
      _zz_when_Fp16Ops_l496_3 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l548_1) begin
        _zz_when_Fp16Ops_l496_3 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l550_1) begin
          _zz_when_Fp16Ops_l496_3 = {{_zz_when_Fp16Ops_l496_4,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l552_1) begin
            _zz_when_Fp16Ops_l496_3 = {_zz_when_Fp16Ops_l496_4,31'h0};
          end else begin
            if(when_Fp16Ops_l584_1) begin
              _zz_when_Fp16Ops_l496_3 = {{_zz_when_Fp16Ops_l496_4,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l586_1) begin
                _zz_when_Fp16Ops_l496_3 = {_zz_when_Fp16Ops_l496_4,31'h0};
              end else begin
                _zz_when_Fp16Ops_l496_3 = {{_zz_when_Fp16Ops_l496_4,_zz__zz_when_Fp16Ops_l496_3},_zz_when_Fp16Ops_l496_5};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l568_1 = ({1'b1,_zz_when_Fp16Ops_l546_10[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l546_15[22 : 0]});
  assign when_Fp16Ops_l568_1 = _zz_when_Fp16Ops_l568_1[47];
  always @(*) begin
    if(when_Fp16Ops_l568_1) begin
      _zz_when_Fp16Ops_l581_3 = _zz_when_Fp16Ops_l568_1[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l581_3 = _zz_when_Fp16Ops_l568_1[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l568_1) begin
      _zz_when_Fp16Ops_l581_4 = _zz_when_Fp16Ops_l568_1[23];
    end else begin
      _zz_when_Fp16Ops_l581_4 = _zz_when_Fp16Ops_l568_1[22];
    end
  end

  assign _zz_when_Fp16Ops_l581_5 = (_zz__zz_when_Fp16Ops_l581_5 + _zz__zz_when_Fp16Ops_l581_5_1);
  assign when_Fp16Ops_l581_1 = _zz_when_Fp16Ops_l581_5[23];
  assign _zz_when_Fp16Ops_l584_1 = ($signed(_zz__zz_when_Fp16Ops_l584_1_1) + $signed(_zz__zz_when_Fp16Ops_l584_1_13));
  always @(*) begin
    if(when_Fp16Ops_l581_1) begin
      _zz_when_Fp16Ops_l496_5 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l496_5 = _zz_when_Fp16Ops_l581_5[22 : 0];
    end
  end

  assign when_Fp16Ops_l584_1 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l584_1));
  assign when_Fp16Ops_l586_1 = ($signed(_zz_when_Fp16Ops_l584_1) <= $signed(10'h0));
  assign when_Fp16Ops_l548_1 = ((((_zz_when_Fp16Ops_l546_10[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_10[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l546_15[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l546_10[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l546_15[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_15[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l550_1 = (((_zz_when_Fp16Ops_l546_10[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_10[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l546_15[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_15[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l552_1 = ((_zz_when_Fp16Ops_l546_10[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l546_15[30 : 0] == 31'h0));
  assign _zz_dequant_fp16_1_1 = _zz_when_Fp16Ops_l496_3[31];
  assign _zz_dequant_fp16_1_2 = {1'b1,_zz_when_Fp16Ops_l496_3[22 : 0]};
  assign _zz_when_Fp16Ops_l473_1 = ($signed(_zz__zz_when_Fp16Ops_l473_1_1) - $signed(10'h070));
  assign when_Fp16Ops_l473_1 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_1));
  assign when_Fp16Ops_l461_1 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_1)) && ($signed(_zz_when_Fp16Ops_l473_1) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_1 = (($signed(_zz_when_Fp16Ops_l473_1) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_1)));
  assign _zz_dequant_fp16_1_3 = {8'h0,_zz_dequant_fp16_1_2};
  assign _zz_dequant_fp16_1_4 = (_zz__zz_dequant_fp16_1_4 - 5'h02);
  assign _zz_dequant_fp16_1_5 = (_zz_dequant_fp16_1_3 >>> _zz_dequant_fp16_1_4);
  always @(*) begin
    if(when_Fp16Ops_l461_1) begin
      _zz_dequant_fp16_1_6 = _zz_dequant_fp16_1_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_1) begin
        _zz_dequant_fp16_1_6 = _zz_dequant_fp16_1_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_1) begin
          _zz_dequant_fp16_1_6 = 10'h0;
        end else begin
          _zz_dequant_fp16_1_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_1) begin
      _zz_dequant_fp16_1_7 = _zz_dequant_fp16_1_2[12];
    end else begin
      if(when_Fp16Ops_l467_1) begin
        _zz_dequant_fp16_1_7 = _zz_dequant_fp16_1_5[1];
      end else begin
        if(when_Fp16Ops_l473_1) begin
          _zz_dequant_fp16_1_7 = 1'b0;
        end else begin
          _zz_dequant_fp16_1_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_1) begin
      _zz_dequant_fp16_1_8 = _zz_dequant_fp16_1_2[11];
    end else begin
      if(when_Fp16Ops_l467_1) begin
        _zz_dequant_fp16_1_8 = _zz_dequant_fp16_1_5[0];
      end else begin
        if(when_Fp16Ops_l473_1) begin
          _zz_dequant_fp16_1_8 = 1'b0;
        end else begin
          _zz_dequant_fp16_1_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_1) begin
      _zz_dequant_fp16_1_9 = (|_zz_dequant_fp16_1_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_1) begin
        _zz_dequant_fp16_1_9 = (|(_zz_dequant_fp16_1_3 & _zz__zz_dequant_fp16_1_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_1) begin
          _zz_dequant_fp16_1_9 = 1'b0;
        end else begin
          _zz_dequant_fp16_1_9 = (|_zz_dequant_fp16_1_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_1) begin
      _zz_when_Fp16Ops_l499_3 = _zz_when_Fp16Ops_l473_1;
    end else begin
      if(when_Fp16Ops_l467_1) begin
        _zz_when_Fp16Ops_l499_3 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_1) begin
          _zz_when_Fp16Ops_l499_3 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_3 = 10'h0;
        end
      end
    end
  end

  assign _zz_dequant_fp16_1_10 = (_zz__zz_dequant_fp16_1_10 + _zz__zz_dequant_fp16_1_10_1);
  assign _zz_when_Fp16Ops_l499_4 = _zz_dequant_fp16_1_10[10];
  assign _zz_when_Fp16Ops_l499_5 = ($signed(_zz_when_Fp16Ops_l499_3) + $signed(_zz__zz_when_Fp16Ops_l499_5));
  assign _zz_dequant_fp16_1_11 = (_zz_when_Fp16Ops_l499_4 ? 10'h0 : _zz_dequant_fp16_1_10[9 : 0]);
  assign when_Fp16Ops_l496_1 = ((_zz_when_Fp16Ops_l496_3[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_3[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_1) begin
      _zz_dequant_fp16_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_1) begin
        _zz_dequant_fp16_1 = {{_zz_dequant_fp16_1_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_1) begin
          _zz_dequant_fp16_1 = {_zz_dequant_fp16_1_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499_1) begin
            _zz_dequant_fp16_1 = {{_zz_dequant_fp16_1_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_1) begin
              _zz_dequant_fp16_1 = {{_zz_dequant_fp16_1_1,5'h0},_zz_dequant_fp16_1_11};
            end else begin
              if(when_Fp16Ops_l501_1) begin
                _zz_dequant_fp16_1 = {{_zz_dequant_fp16_1_1,_zz__zz_dequant_fp16_1},_zz_dequant_fp16_1_11};
              end else begin
                _zz_dequant_fp16_1 = {_zz_dequant_fp16_1_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_1 = ((_zz_when_Fp16Ops_l496_3[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_3[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_1 = (_zz_when_Fp16Ops_l496_3[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_1 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_5));
  assign when_Fp16Ops_l500_1 = ($signed(_zz_when_Fp16Ops_l499_5) == $signed(10'h0));
  assign when_Fp16Ops_l501_1 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_5));
  assign dequant_fp16_1 = _zz_dequant_fp16_1;
  assign _zz_when_Fp16Ops_l230_11 = accum_int_2[31];
  assign _zz_when_Fp16Ops_l159_6 = (_zz_when_Fp16Ops_l230_11 ? _zz__zz_when_Fp16Ops_l159_6 : accum_int_2);
  assign when_Fp16Ops_l139_2 = ($signed(accum_int_2) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l139_2) begin
      _zz_when_Fp16Ops_l230_10 = 16'h0;
    end else begin
      if(when_Fp16Ops_l165_2) begin
        _zz_when_Fp16Ops_l230_10 = {{_zz_when_Fp16Ops_l230_11,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l168_2) begin
          _zz_when_Fp16Ops_l230_10 = {_zz_when_Fp16Ops_l230_11,15'h0};
        end else begin
          _zz_when_Fp16Ops_l230_10 = {{_zz_when_Fp16Ops_l230_11,_zz_when_Fp16Ops_l165_17[4 : 0]},_zz_when_Fp16Ops_l230_12};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_44 = _zz_when_Fp16Ops_l159_6[31 : 16];
  assign _zz_when_Fp16Ops_l165_12 = (_zz_when_Fp16Ops_l90_44 == 16'h0);
  assign _zz_when_Fp16Ops_l90_45 = (_zz_when_Fp16Ops_l165_12 ? _zz_when_Fp16Ops_l159_6[15 : 0] : _zz_when_Fp16Ops_l90_44);
  assign _zz_when_Fp16Ops_l90_46 = _zz_when_Fp16Ops_l90_45[15 : 8];
  assign _zz_when_Fp16Ops_l90_47 = (_zz_when_Fp16Ops_l90_46 == 8'h0);
  assign _zz_when_Fp16Ops_l90_48 = (_zz_when_Fp16Ops_l90_47 ? _zz_when_Fp16Ops_l90_45[7 : 0] : _zz_when_Fp16Ops_l90_46);
  assign _zz_when_Fp16Ops_l90_49 = _zz_when_Fp16Ops_l90_48[7 : 4];
  assign _zz_when_Fp16Ops_l90_50 = (_zz_when_Fp16Ops_l90_49 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_51 = (_zz_when_Fp16Ops_l90_50 ? _zz_when_Fp16Ops_l90_48[3 : 0] : _zz_when_Fp16Ops_l90_49);
  assign when_Fp16Ops_l90_6 = _zz_when_Fp16Ops_l90_51[3];
  always @(*) begin
    if(when_Fp16Ops_l90_6) begin
      _zz_when_Fp16Ops_l165_13 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_6) begin
        _zz_when_Fp16Ops_l165_13 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_6) begin
          _zz_when_Fp16Ops_l165_13 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_6) begin
            _zz_when_Fp16Ops_l165_13 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l165_13 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_6 = _zz_when_Fp16Ops_l90_51[2];
  assign when_Fp16Ops_l94_6 = _zz_when_Fp16Ops_l90_51[1];
  assign when_Fp16Ops_l96_6 = _zz_when_Fp16Ops_l90_51[0];
  assign _zz_when_Fp16Ops_l165_14 = (_zz_when_Fp16Ops_l90_50 ? _zz__zz_when_Fp16Ops_l165_14 : _zz__zz_when_Fp16Ops_l165_14_2);
  assign _zz_when_Fp16Ops_l165_15 = (_zz_when_Fp16Ops_l90_47 ? _zz__zz_when_Fp16Ops_l165_15 : _zz__zz_when_Fp16Ops_l165_15_2);
  assign _zz_when_Fp16Ops_l165_16 = (_zz_when_Fp16Ops_l165_12 ? _zz__zz_when_Fp16Ops_l165_16 : _zz__zz_when_Fp16Ops_l165_16_2);
  assign _zz_when_Fp16Ops_l159_7 = (_zz_when_Fp16Ops_l159_6 <<< _zz_when_Fp16Ops_l165_16);
  assign _zz_when_Fp16Ops_l159_8 = (_zz__zz_when_Fp16Ops_l159_8 + _zz__zz_when_Fp16Ops_l159_8_2);
  assign when_Fp16Ops_l159_2 = _zz_when_Fp16Ops_l159_8[10];
  assign _zz_when_Fp16Ops_l165_17 = (_zz__zz_when_Fp16Ops_l165_17 + _zz__zz_when_Fp16Ops_l165_17_2);
  always @(*) begin
    if(when_Fp16Ops_l159_2) begin
      _zz_when_Fp16Ops_l230_12 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l230_12 = _zz_when_Fp16Ops_l159_8[9 : 0];
    end
  end

  assign when_Fp16Ops_l165_2 = (7'h1f <= _zz_when_Fp16Ops_l165_17);
  assign when_Fp16Ops_l168_2 = (_zz_when_Fp16Ops_l165_17 == 7'h0);
  assign _zz_when_Fp16Ops_l546_21 = _zz_when_Fp16Ops_l230_10[15];
  assign _zz_when_Fp16Ops_l230_13 = _zz_when_Fp16Ops_l230_10[14 : 10];
  assign _zz_when_Fp16Ops_l231_4 = _zz_when_Fp16Ops_l230_10[9 : 0];
  assign when_Fp16Ops_l230_4 = (_zz_when_Fp16Ops_l230_13 == 5'h0);
  assign when_Fp16Ops_l231_4 = (_zz_when_Fp16Ops_l231_4 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_4) begin
      if(when_Fp16Ops_l231_4) begin
        _zz_when_Fp16Ops_l546_20 = {_zz_when_Fp16Ops_l546_21,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_20 = {{_zz_when_Fp16Ops_l546_21,_zz__zz_when_Fp16Ops_l546_20},{_zz__zz_when_Fp16Ops_l546_20_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_4) begin
        _zz_when_Fp16Ops_l546_20 = {{{_zz_when_Fp16Ops_l546_21,8'hff},_zz_when_Fp16Ops_l231_4},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_20 = {{{_zz_when_Fp16Ops_l546_21,_zz__zz_when_Fp16Ops_l546_20_4},_zz_when_Fp16Ops_l231_4},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_52 = {6'd0, _zz_when_Fp16Ops_l231_4};
  assign _zz_when_Fp16Ops_l90_53 = _zz_when_Fp16Ops_l90_52[15 : 8];
  assign _zz_when_Fp16Ops_l90_54 = (_zz_when_Fp16Ops_l90_53 == 8'h0);
  assign _zz_when_Fp16Ops_l90_55 = (_zz_when_Fp16Ops_l90_54 ? _zz_when_Fp16Ops_l90_52[7 : 0] : _zz_when_Fp16Ops_l90_53);
  assign _zz_when_Fp16Ops_l90_56 = _zz_when_Fp16Ops_l90_55[7 : 4];
  assign _zz_when_Fp16Ops_l90_57 = (_zz_when_Fp16Ops_l90_56 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_58 = (_zz_when_Fp16Ops_l90_57 ? _zz_when_Fp16Ops_l90_55[3 : 0] : _zz_when_Fp16Ops_l90_56);
  assign when_Fp16Ops_l90_7 = _zz_when_Fp16Ops_l90_58[3];
  always @(*) begin
    if(when_Fp16Ops_l90_7) begin
      _zz_when_Fp16Ops_l546_22 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_7) begin
        _zz_when_Fp16Ops_l546_22 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_7) begin
          _zz_when_Fp16Ops_l546_22 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_7) begin
            _zz_when_Fp16Ops_l546_22 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_22 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_7 = _zz_when_Fp16Ops_l90_58[2];
  assign when_Fp16Ops_l94_7 = _zz_when_Fp16Ops_l90_58[1];
  assign when_Fp16Ops_l96_7 = _zz_when_Fp16Ops_l90_58[0];
  assign _zz_when_Fp16Ops_l546_23 = (_zz_when_Fp16Ops_l90_57 ? _zz__zz_when_Fp16Ops_l546_23 : _zz__zz_when_Fp16Ops_l546_23_2);
  assign _zz_when_Fp16Ops_l546_24 = (_zz__zz_when_Fp16Ops_l546_24 + 5'h01);
  assign when_Fp16Ops_l243_4 = (_zz_when_Fp16Ops_l230_13 == 5'h1f);
  assign _zz_when_Fp16Ops_l546_26 = scale_regs_2[15];
  assign _zz_when_Fp16Ops_l230_14 = scale_regs_2[14 : 10];
  assign _zz_when_Fp16Ops_l231_5 = scale_regs_2[9 : 0];
  assign when_Fp16Ops_l230_5 = (_zz_when_Fp16Ops_l230_14 == 5'h0);
  assign when_Fp16Ops_l231_5 = (_zz_when_Fp16Ops_l231_5 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_5) begin
      if(when_Fp16Ops_l231_5) begin
        _zz_when_Fp16Ops_l546_25 = {_zz_when_Fp16Ops_l546_26,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_25 = {{_zz_when_Fp16Ops_l546_26,_zz__zz_when_Fp16Ops_l546_25},{_zz__zz_when_Fp16Ops_l546_25_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_5) begin
        _zz_when_Fp16Ops_l546_25 = {{{_zz_when_Fp16Ops_l546_26,8'hff},_zz_when_Fp16Ops_l231_5},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_25 = {{{_zz_when_Fp16Ops_l546_26,_zz__zz_when_Fp16Ops_l546_25_4},_zz_when_Fp16Ops_l231_5},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_59 = {6'd0, _zz_when_Fp16Ops_l231_5};
  assign _zz_when_Fp16Ops_l90_60 = _zz_when_Fp16Ops_l90_59[15 : 8];
  assign _zz_when_Fp16Ops_l90_61 = (_zz_when_Fp16Ops_l90_60 == 8'h0);
  assign _zz_when_Fp16Ops_l90_62 = (_zz_when_Fp16Ops_l90_61 ? _zz_when_Fp16Ops_l90_59[7 : 0] : _zz_when_Fp16Ops_l90_60);
  assign _zz_when_Fp16Ops_l90_63 = _zz_when_Fp16Ops_l90_62[7 : 4];
  assign _zz_when_Fp16Ops_l90_64 = (_zz_when_Fp16Ops_l90_63 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_65 = (_zz_when_Fp16Ops_l90_64 ? _zz_when_Fp16Ops_l90_62[3 : 0] : _zz_when_Fp16Ops_l90_63);
  assign when_Fp16Ops_l90_8 = _zz_when_Fp16Ops_l90_65[3];
  always @(*) begin
    if(when_Fp16Ops_l90_8) begin
      _zz_when_Fp16Ops_l546_27 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_8) begin
        _zz_when_Fp16Ops_l546_27 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_8) begin
          _zz_when_Fp16Ops_l546_27 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_8) begin
            _zz_when_Fp16Ops_l546_27 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_27 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_8 = _zz_when_Fp16Ops_l90_65[2];
  assign when_Fp16Ops_l94_8 = _zz_when_Fp16Ops_l90_65[1];
  assign when_Fp16Ops_l96_8 = _zz_when_Fp16Ops_l90_65[0];
  assign _zz_when_Fp16Ops_l546_28 = (_zz_when_Fp16Ops_l90_64 ? _zz__zz_when_Fp16Ops_l546_28 : _zz__zz_when_Fp16Ops_l546_28_2);
  assign _zz_when_Fp16Ops_l546_29 = (_zz__zz_when_Fp16Ops_l546_29 + 5'h01);
  assign when_Fp16Ops_l243_5 = (_zz_when_Fp16Ops_l230_14 == 5'h1f);
  assign _zz_when_Fp16Ops_l496_7 = (_zz_when_Fp16Ops_l546_20[31] ^ _zz_when_Fp16Ops_l546_25[31]);
  assign when_Fp16Ops_l546_2 = (((_zz_when_Fp16Ops_l546_20[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_20[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l546_25[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_25[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l546_2) begin
      _zz_when_Fp16Ops_l496_6 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l548_2) begin
        _zz_when_Fp16Ops_l496_6 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l550_2) begin
          _zz_when_Fp16Ops_l496_6 = {{_zz_when_Fp16Ops_l496_7,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l552_2) begin
            _zz_when_Fp16Ops_l496_6 = {_zz_when_Fp16Ops_l496_7,31'h0};
          end else begin
            if(when_Fp16Ops_l584_2) begin
              _zz_when_Fp16Ops_l496_6 = {{_zz_when_Fp16Ops_l496_7,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l586_2) begin
                _zz_when_Fp16Ops_l496_6 = {_zz_when_Fp16Ops_l496_7,31'h0};
              end else begin
                _zz_when_Fp16Ops_l496_6 = {{_zz_when_Fp16Ops_l496_7,_zz__zz_when_Fp16Ops_l496_6},_zz_when_Fp16Ops_l496_8};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l568_2 = ({1'b1,_zz_when_Fp16Ops_l546_20[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l546_25[22 : 0]});
  assign when_Fp16Ops_l568_2 = _zz_when_Fp16Ops_l568_2[47];
  always @(*) begin
    if(when_Fp16Ops_l568_2) begin
      _zz_when_Fp16Ops_l581_6 = _zz_when_Fp16Ops_l568_2[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l581_6 = _zz_when_Fp16Ops_l568_2[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l568_2) begin
      _zz_when_Fp16Ops_l581_7 = _zz_when_Fp16Ops_l568_2[23];
    end else begin
      _zz_when_Fp16Ops_l581_7 = _zz_when_Fp16Ops_l568_2[22];
    end
  end

  assign _zz_when_Fp16Ops_l581_8 = (_zz__zz_when_Fp16Ops_l581_8 + _zz__zz_when_Fp16Ops_l581_8_1);
  assign when_Fp16Ops_l581_2 = _zz_when_Fp16Ops_l581_8[23];
  assign _zz_when_Fp16Ops_l584_2 = ($signed(_zz__zz_when_Fp16Ops_l584_2_1) + $signed(_zz__zz_when_Fp16Ops_l584_2_13));
  always @(*) begin
    if(when_Fp16Ops_l581_2) begin
      _zz_when_Fp16Ops_l496_8 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l496_8 = _zz_when_Fp16Ops_l581_8[22 : 0];
    end
  end

  assign when_Fp16Ops_l584_2 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l584_2));
  assign when_Fp16Ops_l586_2 = ($signed(_zz_when_Fp16Ops_l584_2) <= $signed(10'h0));
  assign when_Fp16Ops_l548_2 = ((((_zz_when_Fp16Ops_l546_20[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_20[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l546_25[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l546_20[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l546_25[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_25[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l550_2 = (((_zz_when_Fp16Ops_l546_20[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_20[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l546_25[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_25[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l552_2 = ((_zz_when_Fp16Ops_l546_20[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l546_25[30 : 0] == 31'h0));
  assign _zz_dequant_fp16_2_1 = _zz_when_Fp16Ops_l496_6[31];
  assign _zz_dequant_fp16_2_2 = {1'b1,_zz_when_Fp16Ops_l496_6[22 : 0]};
  assign _zz_when_Fp16Ops_l473_2 = ($signed(_zz__zz_when_Fp16Ops_l473_2_1) - $signed(10'h070));
  assign when_Fp16Ops_l473_2 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_2));
  assign when_Fp16Ops_l461_2 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_2)) && ($signed(_zz_when_Fp16Ops_l473_2) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_2 = (($signed(_zz_when_Fp16Ops_l473_2) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_2)));
  assign _zz_dequant_fp16_2_3 = {8'h0,_zz_dequant_fp16_2_2};
  assign _zz_dequant_fp16_2_4 = (_zz__zz_dequant_fp16_2_4 - 5'h02);
  assign _zz_dequant_fp16_2_5 = (_zz_dequant_fp16_2_3 >>> _zz_dequant_fp16_2_4);
  always @(*) begin
    if(when_Fp16Ops_l461_2) begin
      _zz_dequant_fp16_2_6 = _zz_dequant_fp16_2_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_2) begin
        _zz_dequant_fp16_2_6 = _zz_dequant_fp16_2_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_2) begin
          _zz_dequant_fp16_2_6 = 10'h0;
        end else begin
          _zz_dequant_fp16_2_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_2) begin
      _zz_dequant_fp16_2_7 = _zz_dequant_fp16_2_2[12];
    end else begin
      if(when_Fp16Ops_l467_2) begin
        _zz_dequant_fp16_2_7 = _zz_dequant_fp16_2_5[1];
      end else begin
        if(when_Fp16Ops_l473_2) begin
          _zz_dequant_fp16_2_7 = 1'b0;
        end else begin
          _zz_dequant_fp16_2_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_2) begin
      _zz_dequant_fp16_2_8 = _zz_dequant_fp16_2_2[11];
    end else begin
      if(when_Fp16Ops_l467_2) begin
        _zz_dequant_fp16_2_8 = _zz_dequant_fp16_2_5[0];
      end else begin
        if(when_Fp16Ops_l473_2) begin
          _zz_dequant_fp16_2_8 = 1'b0;
        end else begin
          _zz_dequant_fp16_2_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_2) begin
      _zz_dequant_fp16_2_9 = (|_zz_dequant_fp16_2_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_2) begin
        _zz_dequant_fp16_2_9 = (|(_zz_dequant_fp16_2_3 & _zz__zz_dequant_fp16_2_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_2) begin
          _zz_dequant_fp16_2_9 = 1'b0;
        end else begin
          _zz_dequant_fp16_2_9 = (|_zz_dequant_fp16_2_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_2) begin
      _zz_when_Fp16Ops_l499_6 = _zz_when_Fp16Ops_l473_2;
    end else begin
      if(when_Fp16Ops_l467_2) begin
        _zz_when_Fp16Ops_l499_6 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_2) begin
          _zz_when_Fp16Ops_l499_6 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_6 = 10'h0;
        end
      end
    end
  end

  assign _zz_dequant_fp16_2_10 = (_zz__zz_dequant_fp16_2_10 + _zz__zz_dequant_fp16_2_10_1);
  assign _zz_when_Fp16Ops_l499_7 = _zz_dequant_fp16_2_10[10];
  assign _zz_when_Fp16Ops_l499_8 = ($signed(_zz_when_Fp16Ops_l499_6) + $signed(_zz__zz_when_Fp16Ops_l499_8));
  assign _zz_dequant_fp16_2_11 = (_zz_when_Fp16Ops_l499_7 ? 10'h0 : _zz_dequant_fp16_2_10[9 : 0]);
  assign when_Fp16Ops_l496_2 = ((_zz_when_Fp16Ops_l496_6[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_6[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_2) begin
      _zz_dequant_fp16_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_2) begin
        _zz_dequant_fp16_2 = {{_zz_dequant_fp16_2_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_2) begin
          _zz_dequant_fp16_2 = {_zz_dequant_fp16_2_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499_2) begin
            _zz_dequant_fp16_2 = {{_zz_dequant_fp16_2_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_2) begin
              _zz_dequant_fp16_2 = {{_zz_dequant_fp16_2_1,5'h0},_zz_dequant_fp16_2_11};
            end else begin
              if(when_Fp16Ops_l501_2) begin
                _zz_dequant_fp16_2 = {{_zz_dequant_fp16_2_1,_zz__zz_dequant_fp16_2},_zz_dequant_fp16_2_11};
              end else begin
                _zz_dequant_fp16_2 = {_zz_dequant_fp16_2_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_2 = ((_zz_when_Fp16Ops_l496_6[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_6[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_2 = (_zz_when_Fp16Ops_l496_6[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_2 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_8));
  assign when_Fp16Ops_l500_2 = ($signed(_zz_when_Fp16Ops_l499_8) == $signed(10'h0));
  assign when_Fp16Ops_l501_2 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_8));
  assign dequant_fp16_2 = _zz_dequant_fp16_2;
  assign _zz_when_Fp16Ops_l230_16 = accum_int_3[31];
  assign _zz_when_Fp16Ops_l159_9 = (_zz_when_Fp16Ops_l230_16 ? _zz__zz_when_Fp16Ops_l159_9 : accum_int_3);
  assign when_Fp16Ops_l139_3 = ($signed(accum_int_3) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l139_3) begin
      _zz_when_Fp16Ops_l230_15 = 16'h0;
    end else begin
      if(when_Fp16Ops_l165_3) begin
        _zz_when_Fp16Ops_l230_15 = {{_zz_when_Fp16Ops_l230_16,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l168_3) begin
          _zz_when_Fp16Ops_l230_15 = {_zz_when_Fp16Ops_l230_16,15'h0};
        end else begin
          _zz_when_Fp16Ops_l230_15 = {{_zz_when_Fp16Ops_l230_16,_zz_when_Fp16Ops_l165_23[4 : 0]},_zz_when_Fp16Ops_l230_17};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_66 = _zz_when_Fp16Ops_l159_9[31 : 16];
  assign _zz_when_Fp16Ops_l165_18 = (_zz_when_Fp16Ops_l90_66 == 16'h0);
  assign _zz_when_Fp16Ops_l90_67 = (_zz_when_Fp16Ops_l165_18 ? _zz_when_Fp16Ops_l159_9[15 : 0] : _zz_when_Fp16Ops_l90_66);
  assign _zz_when_Fp16Ops_l90_68 = _zz_when_Fp16Ops_l90_67[15 : 8];
  assign _zz_when_Fp16Ops_l90_69 = (_zz_when_Fp16Ops_l90_68 == 8'h0);
  assign _zz_when_Fp16Ops_l90_70 = (_zz_when_Fp16Ops_l90_69 ? _zz_when_Fp16Ops_l90_67[7 : 0] : _zz_when_Fp16Ops_l90_68);
  assign _zz_when_Fp16Ops_l90_71 = _zz_when_Fp16Ops_l90_70[7 : 4];
  assign _zz_when_Fp16Ops_l90_72 = (_zz_when_Fp16Ops_l90_71 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_73 = (_zz_when_Fp16Ops_l90_72 ? _zz_when_Fp16Ops_l90_70[3 : 0] : _zz_when_Fp16Ops_l90_71);
  assign when_Fp16Ops_l90_9 = _zz_when_Fp16Ops_l90_73[3];
  always @(*) begin
    if(when_Fp16Ops_l90_9) begin
      _zz_when_Fp16Ops_l165_19 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_9) begin
        _zz_when_Fp16Ops_l165_19 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_9) begin
          _zz_when_Fp16Ops_l165_19 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_9) begin
            _zz_when_Fp16Ops_l165_19 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l165_19 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_9 = _zz_when_Fp16Ops_l90_73[2];
  assign when_Fp16Ops_l94_9 = _zz_when_Fp16Ops_l90_73[1];
  assign when_Fp16Ops_l96_9 = _zz_when_Fp16Ops_l90_73[0];
  assign _zz_when_Fp16Ops_l165_20 = (_zz_when_Fp16Ops_l90_72 ? _zz__zz_when_Fp16Ops_l165_20 : _zz__zz_when_Fp16Ops_l165_20_2);
  assign _zz_when_Fp16Ops_l165_21 = (_zz_when_Fp16Ops_l90_69 ? _zz__zz_when_Fp16Ops_l165_21 : _zz__zz_when_Fp16Ops_l165_21_2);
  assign _zz_when_Fp16Ops_l165_22 = (_zz_when_Fp16Ops_l165_18 ? _zz__zz_when_Fp16Ops_l165_22 : _zz__zz_when_Fp16Ops_l165_22_2);
  assign _zz_when_Fp16Ops_l159_10 = (_zz_when_Fp16Ops_l159_9 <<< _zz_when_Fp16Ops_l165_22);
  assign _zz_when_Fp16Ops_l159_11 = (_zz__zz_when_Fp16Ops_l159_11 + _zz__zz_when_Fp16Ops_l159_11_2);
  assign when_Fp16Ops_l159_3 = _zz_when_Fp16Ops_l159_11[10];
  assign _zz_when_Fp16Ops_l165_23 = (_zz__zz_when_Fp16Ops_l165_23 + _zz__zz_when_Fp16Ops_l165_23_2);
  always @(*) begin
    if(when_Fp16Ops_l159_3) begin
      _zz_when_Fp16Ops_l230_17 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l230_17 = _zz_when_Fp16Ops_l159_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l165_3 = (7'h1f <= _zz_when_Fp16Ops_l165_23);
  assign when_Fp16Ops_l168_3 = (_zz_when_Fp16Ops_l165_23 == 7'h0);
  assign _zz_when_Fp16Ops_l546_31 = _zz_when_Fp16Ops_l230_15[15];
  assign _zz_when_Fp16Ops_l230_18 = _zz_when_Fp16Ops_l230_15[14 : 10];
  assign _zz_when_Fp16Ops_l231_6 = _zz_when_Fp16Ops_l230_15[9 : 0];
  assign when_Fp16Ops_l230_6 = (_zz_when_Fp16Ops_l230_18 == 5'h0);
  assign when_Fp16Ops_l231_6 = (_zz_when_Fp16Ops_l231_6 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_6) begin
      if(when_Fp16Ops_l231_6) begin
        _zz_when_Fp16Ops_l546_30 = {_zz_when_Fp16Ops_l546_31,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_30 = {{_zz_when_Fp16Ops_l546_31,_zz__zz_when_Fp16Ops_l546_30},{_zz__zz_when_Fp16Ops_l546_30_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_6) begin
        _zz_when_Fp16Ops_l546_30 = {{{_zz_when_Fp16Ops_l546_31,8'hff},_zz_when_Fp16Ops_l231_6},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_30 = {{{_zz_when_Fp16Ops_l546_31,_zz__zz_when_Fp16Ops_l546_30_4},_zz_when_Fp16Ops_l231_6},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_74 = {6'd0, _zz_when_Fp16Ops_l231_6};
  assign _zz_when_Fp16Ops_l90_75 = _zz_when_Fp16Ops_l90_74[15 : 8];
  assign _zz_when_Fp16Ops_l90_76 = (_zz_when_Fp16Ops_l90_75 == 8'h0);
  assign _zz_when_Fp16Ops_l90_77 = (_zz_when_Fp16Ops_l90_76 ? _zz_when_Fp16Ops_l90_74[7 : 0] : _zz_when_Fp16Ops_l90_75);
  assign _zz_when_Fp16Ops_l90_78 = _zz_when_Fp16Ops_l90_77[7 : 4];
  assign _zz_when_Fp16Ops_l90_79 = (_zz_when_Fp16Ops_l90_78 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_80 = (_zz_when_Fp16Ops_l90_79 ? _zz_when_Fp16Ops_l90_77[3 : 0] : _zz_when_Fp16Ops_l90_78);
  assign when_Fp16Ops_l90_10 = _zz_when_Fp16Ops_l90_80[3];
  always @(*) begin
    if(when_Fp16Ops_l90_10) begin
      _zz_when_Fp16Ops_l546_32 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_10) begin
        _zz_when_Fp16Ops_l546_32 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_10) begin
          _zz_when_Fp16Ops_l546_32 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_10) begin
            _zz_when_Fp16Ops_l546_32 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_32 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_10 = _zz_when_Fp16Ops_l90_80[2];
  assign when_Fp16Ops_l94_10 = _zz_when_Fp16Ops_l90_80[1];
  assign when_Fp16Ops_l96_10 = _zz_when_Fp16Ops_l90_80[0];
  assign _zz_when_Fp16Ops_l546_33 = (_zz_when_Fp16Ops_l90_79 ? _zz__zz_when_Fp16Ops_l546_33 : _zz__zz_when_Fp16Ops_l546_33_2);
  assign _zz_when_Fp16Ops_l546_34 = (_zz__zz_when_Fp16Ops_l546_34 + 5'h01);
  assign when_Fp16Ops_l243_6 = (_zz_when_Fp16Ops_l230_18 == 5'h1f);
  assign _zz_when_Fp16Ops_l546_36 = scale_regs_3[15];
  assign _zz_when_Fp16Ops_l230_19 = scale_regs_3[14 : 10];
  assign _zz_when_Fp16Ops_l231_7 = scale_regs_3[9 : 0];
  assign when_Fp16Ops_l230_7 = (_zz_when_Fp16Ops_l230_19 == 5'h0);
  assign when_Fp16Ops_l231_7 = (_zz_when_Fp16Ops_l231_7 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_7) begin
      if(when_Fp16Ops_l231_7) begin
        _zz_when_Fp16Ops_l546_35 = {_zz_when_Fp16Ops_l546_36,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_35 = {{_zz_when_Fp16Ops_l546_36,_zz__zz_when_Fp16Ops_l546_35},{_zz__zz_when_Fp16Ops_l546_35_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_7) begin
        _zz_when_Fp16Ops_l546_35 = {{{_zz_when_Fp16Ops_l546_36,8'hff},_zz_when_Fp16Ops_l231_7},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_35 = {{{_zz_when_Fp16Ops_l546_36,_zz__zz_when_Fp16Ops_l546_35_4},_zz_when_Fp16Ops_l231_7},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_81 = {6'd0, _zz_when_Fp16Ops_l231_7};
  assign _zz_when_Fp16Ops_l90_82 = _zz_when_Fp16Ops_l90_81[15 : 8];
  assign _zz_when_Fp16Ops_l90_83 = (_zz_when_Fp16Ops_l90_82 == 8'h0);
  assign _zz_when_Fp16Ops_l90_84 = (_zz_when_Fp16Ops_l90_83 ? _zz_when_Fp16Ops_l90_81[7 : 0] : _zz_when_Fp16Ops_l90_82);
  assign _zz_when_Fp16Ops_l90_85 = _zz_when_Fp16Ops_l90_84[7 : 4];
  assign _zz_when_Fp16Ops_l90_86 = (_zz_when_Fp16Ops_l90_85 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_87 = (_zz_when_Fp16Ops_l90_86 ? _zz_when_Fp16Ops_l90_84[3 : 0] : _zz_when_Fp16Ops_l90_85);
  assign when_Fp16Ops_l90_11 = _zz_when_Fp16Ops_l90_87[3];
  always @(*) begin
    if(when_Fp16Ops_l90_11) begin
      _zz_when_Fp16Ops_l546_37 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_11) begin
        _zz_when_Fp16Ops_l546_37 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_11) begin
          _zz_when_Fp16Ops_l546_37 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_11) begin
            _zz_when_Fp16Ops_l546_37 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_37 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_11 = _zz_when_Fp16Ops_l90_87[2];
  assign when_Fp16Ops_l94_11 = _zz_when_Fp16Ops_l90_87[1];
  assign when_Fp16Ops_l96_11 = _zz_when_Fp16Ops_l90_87[0];
  assign _zz_when_Fp16Ops_l546_38 = (_zz_when_Fp16Ops_l90_86 ? _zz__zz_when_Fp16Ops_l546_38 : _zz__zz_when_Fp16Ops_l546_38_2);
  assign _zz_when_Fp16Ops_l546_39 = (_zz__zz_when_Fp16Ops_l546_39 + 5'h01);
  assign when_Fp16Ops_l243_7 = (_zz_when_Fp16Ops_l230_19 == 5'h1f);
  assign _zz_when_Fp16Ops_l496_10 = (_zz_when_Fp16Ops_l546_30[31] ^ _zz_when_Fp16Ops_l546_35[31]);
  assign when_Fp16Ops_l546_3 = (((_zz_when_Fp16Ops_l546_30[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_30[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l546_35[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_35[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l546_3) begin
      _zz_when_Fp16Ops_l496_9 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l548_3) begin
        _zz_when_Fp16Ops_l496_9 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l550_3) begin
          _zz_when_Fp16Ops_l496_9 = {{_zz_when_Fp16Ops_l496_10,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l552_3) begin
            _zz_when_Fp16Ops_l496_9 = {_zz_when_Fp16Ops_l496_10,31'h0};
          end else begin
            if(when_Fp16Ops_l584_3) begin
              _zz_when_Fp16Ops_l496_9 = {{_zz_when_Fp16Ops_l496_10,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l586_3) begin
                _zz_when_Fp16Ops_l496_9 = {_zz_when_Fp16Ops_l496_10,31'h0};
              end else begin
                _zz_when_Fp16Ops_l496_9 = {{_zz_when_Fp16Ops_l496_10,_zz__zz_when_Fp16Ops_l496_9},_zz_when_Fp16Ops_l496_11};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l568_3 = ({1'b1,_zz_when_Fp16Ops_l546_30[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l546_35[22 : 0]});
  assign when_Fp16Ops_l568_3 = _zz_when_Fp16Ops_l568_3[47];
  always @(*) begin
    if(when_Fp16Ops_l568_3) begin
      _zz_when_Fp16Ops_l581_9 = _zz_when_Fp16Ops_l568_3[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l581_9 = _zz_when_Fp16Ops_l568_3[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l568_3) begin
      _zz_when_Fp16Ops_l581_10 = _zz_when_Fp16Ops_l568_3[23];
    end else begin
      _zz_when_Fp16Ops_l581_10 = _zz_when_Fp16Ops_l568_3[22];
    end
  end

  assign _zz_when_Fp16Ops_l581_11 = (_zz__zz_when_Fp16Ops_l581_11 + _zz__zz_when_Fp16Ops_l581_11_1);
  assign when_Fp16Ops_l581_3 = _zz_when_Fp16Ops_l581_11[23];
  assign _zz_when_Fp16Ops_l584_3 = ($signed(_zz__zz_when_Fp16Ops_l584_3_1) + $signed(_zz__zz_when_Fp16Ops_l584_3_13));
  always @(*) begin
    if(when_Fp16Ops_l581_3) begin
      _zz_when_Fp16Ops_l496_11 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l496_11 = _zz_when_Fp16Ops_l581_11[22 : 0];
    end
  end

  assign when_Fp16Ops_l584_3 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l584_3));
  assign when_Fp16Ops_l586_3 = ($signed(_zz_when_Fp16Ops_l584_3) <= $signed(10'h0));
  assign when_Fp16Ops_l548_3 = ((((_zz_when_Fp16Ops_l546_30[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_30[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l546_35[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l546_30[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l546_35[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_35[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l550_3 = (((_zz_when_Fp16Ops_l546_30[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_30[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l546_35[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_35[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l552_3 = ((_zz_when_Fp16Ops_l546_30[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l546_35[30 : 0] == 31'h0));
  assign _zz_dequant_fp16_3_1 = _zz_when_Fp16Ops_l496_9[31];
  assign _zz_dequant_fp16_3_2 = {1'b1,_zz_when_Fp16Ops_l496_9[22 : 0]};
  assign _zz_when_Fp16Ops_l473_3 = ($signed(_zz__zz_when_Fp16Ops_l473_3) - $signed(10'h070));
  assign when_Fp16Ops_l473_3 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_3));
  assign when_Fp16Ops_l461_3 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_3)) && ($signed(_zz_when_Fp16Ops_l473_3) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_3 = (($signed(_zz_when_Fp16Ops_l473_3) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_3)));
  assign _zz_dequant_fp16_3_3 = {8'h0,_zz_dequant_fp16_3_2};
  assign _zz_dequant_fp16_3_4 = (_zz__zz_dequant_fp16_3_4 - 5'h02);
  assign _zz_dequant_fp16_3_5 = (_zz_dequant_fp16_3_3 >>> _zz_dequant_fp16_3_4);
  always @(*) begin
    if(when_Fp16Ops_l461_3) begin
      _zz_dequant_fp16_3_6 = _zz_dequant_fp16_3_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_3) begin
        _zz_dequant_fp16_3_6 = _zz_dequant_fp16_3_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_3) begin
          _zz_dequant_fp16_3_6 = 10'h0;
        end else begin
          _zz_dequant_fp16_3_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_3) begin
      _zz_dequant_fp16_3_7 = _zz_dequant_fp16_3_2[12];
    end else begin
      if(when_Fp16Ops_l467_3) begin
        _zz_dequant_fp16_3_7 = _zz_dequant_fp16_3_5[1];
      end else begin
        if(when_Fp16Ops_l473_3) begin
          _zz_dequant_fp16_3_7 = 1'b0;
        end else begin
          _zz_dequant_fp16_3_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_3) begin
      _zz_dequant_fp16_3_8 = _zz_dequant_fp16_3_2[11];
    end else begin
      if(when_Fp16Ops_l467_3) begin
        _zz_dequant_fp16_3_8 = _zz_dequant_fp16_3_5[0];
      end else begin
        if(when_Fp16Ops_l473_3) begin
          _zz_dequant_fp16_3_8 = 1'b0;
        end else begin
          _zz_dequant_fp16_3_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_3) begin
      _zz_dequant_fp16_3_9 = (|_zz_dequant_fp16_3_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_3) begin
        _zz_dequant_fp16_3_9 = (|(_zz_dequant_fp16_3_3 & _zz__zz_dequant_fp16_3_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_3) begin
          _zz_dequant_fp16_3_9 = 1'b0;
        end else begin
          _zz_dequant_fp16_3_9 = (|_zz_dequant_fp16_3_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_3) begin
      _zz_when_Fp16Ops_l499_9 = _zz_when_Fp16Ops_l473_3;
    end else begin
      if(when_Fp16Ops_l467_3) begin
        _zz_when_Fp16Ops_l499_9 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_3) begin
          _zz_when_Fp16Ops_l499_9 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_9 = 10'h0;
        end
      end
    end
  end

  assign _zz_dequant_fp16_3_10 = (_zz__zz_dequant_fp16_3_10 + _zz__zz_dequant_fp16_3_10_1);
  assign _zz_when_Fp16Ops_l499_10 = _zz_dequant_fp16_3_10[10];
  assign _zz_when_Fp16Ops_l499_11 = ($signed(_zz_when_Fp16Ops_l499_9) + $signed(_zz__zz_when_Fp16Ops_l499_11));
  assign _zz_dequant_fp16_3_11 = (_zz_when_Fp16Ops_l499_10 ? 10'h0 : _zz_dequant_fp16_3_10[9 : 0]);
  assign when_Fp16Ops_l496_3 = ((_zz_when_Fp16Ops_l496_9[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_9[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_3) begin
      _zz_dequant_fp16_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_3) begin
        _zz_dequant_fp16_3 = {{_zz_dequant_fp16_3_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_3) begin
          _zz_dequant_fp16_3 = {_zz_dequant_fp16_3_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499_3) begin
            _zz_dequant_fp16_3 = {{_zz_dequant_fp16_3_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_3) begin
              _zz_dequant_fp16_3 = {{_zz_dequant_fp16_3_1,5'h0},_zz_dequant_fp16_3_11};
            end else begin
              if(when_Fp16Ops_l501_3) begin
                _zz_dequant_fp16_3 = {{_zz_dequant_fp16_3_1,_zz__zz_dequant_fp16_3},_zz_dequant_fp16_3_11};
              end else begin
                _zz_dequant_fp16_3 = {_zz_dequant_fp16_3_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_3 = ((_zz_when_Fp16Ops_l496_9[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_9[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_3 = (_zz_when_Fp16Ops_l496_9[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_3 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_11));
  assign when_Fp16Ops_l500_3 = ($signed(_zz_when_Fp16Ops_l499_11) == $signed(10'h0));
  assign when_Fp16Ops_l501_3 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_11));
  assign dequant_fp16_3 = _zz_dequant_fp16_3;
  assign _zz_when_Fp16Ops_l230_21 = accum_int_4[31];
  assign _zz_when_Fp16Ops_l159_12 = (_zz_when_Fp16Ops_l230_21 ? _zz__zz_when_Fp16Ops_l159_12 : accum_int_4);
  assign when_Fp16Ops_l139_4 = ($signed(accum_int_4) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l139_4) begin
      _zz_when_Fp16Ops_l230_20 = 16'h0;
    end else begin
      if(when_Fp16Ops_l165_4) begin
        _zz_when_Fp16Ops_l230_20 = {{_zz_when_Fp16Ops_l230_21,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l168_4) begin
          _zz_when_Fp16Ops_l230_20 = {_zz_when_Fp16Ops_l230_21,15'h0};
        end else begin
          _zz_when_Fp16Ops_l230_20 = {{_zz_when_Fp16Ops_l230_21,_zz_when_Fp16Ops_l165_29[4 : 0]},_zz_when_Fp16Ops_l230_22};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_88 = _zz_when_Fp16Ops_l159_12[31 : 16];
  assign _zz_when_Fp16Ops_l165_24 = (_zz_when_Fp16Ops_l90_88 == 16'h0);
  assign _zz_when_Fp16Ops_l90_89 = (_zz_when_Fp16Ops_l165_24 ? _zz_when_Fp16Ops_l159_12[15 : 0] : _zz_when_Fp16Ops_l90_88);
  assign _zz_when_Fp16Ops_l90_90 = _zz_when_Fp16Ops_l90_89[15 : 8];
  assign _zz_when_Fp16Ops_l90_91 = (_zz_when_Fp16Ops_l90_90 == 8'h0);
  assign _zz_when_Fp16Ops_l90_92 = (_zz_when_Fp16Ops_l90_91 ? _zz_when_Fp16Ops_l90_89[7 : 0] : _zz_when_Fp16Ops_l90_90);
  assign _zz_when_Fp16Ops_l90_93 = _zz_when_Fp16Ops_l90_92[7 : 4];
  assign _zz_when_Fp16Ops_l90_94 = (_zz_when_Fp16Ops_l90_93 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_95 = (_zz_when_Fp16Ops_l90_94 ? _zz_when_Fp16Ops_l90_92[3 : 0] : _zz_when_Fp16Ops_l90_93);
  assign when_Fp16Ops_l90_12 = _zz_when_Fp16Ops_l90_95[3];
  always @(*) begin
    if(when_Fp16Ops_l90_12) begin
      _zz_when_Fp16Ops_l165_25 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_12) begin
        _zz_when_Fp16Ops_l165_25 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_12) begin
          _zz_when_Fp16Ops_l165_25 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_12) begin
            _zz_when_Fp16Ops_l165_25 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l165_25 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_12 = _zz_when_Fp16Ops_l90_95[2];
  assign when_Fp16Ops_l94_12 = _zz_when_Fp16Ops_l90_95[1];
  assign when_Fp16Ops_l96_12 = _zz_when_Fp16Ops_l90_95[0];
  assign _zz_when_Fp16Ops_l165_26 = (_zz_when_Fp16Ops_l90_94 ? _zz__zz_when_Fp16Ops_l165_26 : _zz__zz_when_Fp16Ops_l165_26_2);
  assign _zz_when_Fp16Ops_l165_27 = (_zz_when_Fp16Ops_l90_91 ? _zz__zz_when_Fp16Ops_l165_27 : _zz__zz_when_Fp16Ops_l165_27_2);
  assign _zz_when_Fp16Ops_l165_28 = (_zz_when_Fp16Ops_l165_24 ? _zz__zz_when_Fp16Ops_l165_28 : _zz__zz_when_Fp16Ops_l165_28_2);
  assign _zz_when_Fp16Ops_l159_13 = (_zz_when_Fp16Ops_l159_12 <<< _zz_when_Fp16Ops_l165_28);
  assign _zz_when_Fp16Ops_l159_14 = (_zz__zz_when_Fp16Ops_l159_14 + _zz__zz_when_Fp16Ops_l159_14_2);
  assign when_Fp16Ops_l159_4 = _zz_when_Fp16Ops_l159_14[10];
  assign _zz_when_Fp16Ops_l165_29 = (_zz__zz_when_Fp16Ops_l165_29 + _zz__zz_when_Fp16Ops_l165_29_2);
  always @(*) begin
    if(when_Fp16Ops_l159_4) begin
      _zz_when_Fp16Ops_l230_22 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l230_22 = _zz_when_Fp16Ops_l159_14[9 : 0];
    end
  end

  assign when_Fp16Ops_l165_4 = (7'h1f <= _zz_when_Fp16Ops_l165_29);
  assign when_Fp16Ops_l168_4 = (_zz_when_Fp16Ops_l165_29 == 7'h0);
  assign _zz_when_Fp16Ops_l546_41 = _zz_when_Fp16Ops_l230_20[15];
  assign _zz_when_Fp16Ops_l230_23 = _zz_when_Fp16Ops_l230_20[14 : 10];
  assign _zz_when_Fp16Ops_l231_8 = _zz_when_Fp16Ops_l230_20[9 : 0];
  assign when_Fp16Ops_l230_8 = (_zz_when_Fp16Ops_l230_23 == 5'h0);
  assign when_Fp16Ops_l231_8 = (_zz_when_Fp16Ops_l231_8 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_8) begin
      if(when_Fp16Ops_l231_8) begin
        _zz_when_Fp16Ops_l546_40 = {_zz_when_Fp16Ops_l546_41,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_40 = {{_zz_when_Fp16Ops_l546_41,_zz__zz_when_Fp16Ops_l546_40},{_zz__zz_when_Fp16Ops_l546_40_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_8) begin
        _zz_when_Fp16Ops_l546_40 = {{{_zz_when_Fp16Ops_l546_41,8'hff},_zz_when_Fp16Ops_l231_8},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_40 = {{{_zz_when_Fp16Ops_l546_41,_zz__zz_when_Fp16Ops_l546_40_4},_zz_when_Fp16Ops_l231_8},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_96 = {6'd0, _zz_when_Fp16Ops_l231_8};
  assign _zz_when_Fp16Ops_l90_97 = _zz_when_Fp16Ops_l90_96[15 : 8];
  assign _zz_when_Fp16Ops_l90_98 = (_zz_when_Fp16Ops_l90_97 == 8'h0);
  assign _zz_when_Fp16Ops_l90_99 = (_zz_when_Fp16Ops_l90_98 ? _zz_when_Fp16Ops_l90_96[7 : 0] : _zz_when_Fp16Ops_l90_97);
  assign _zz_when_Fp16Ops_l90_100 = _zz_when_Fp16Ops_l90_99[7 : 4];
  assign _zz_when_Fp16Ops_l90_101 = (_zz_when_Fp16Ops_l90_100 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_102 = (_zz_when_Fp16Ops_l90_101 ? _zz_when_Fp16Ops_l90_99[3 : 0] : _zz_when_Fp16Ops_l90_100);
  assign when_Fp16Ops_l90_13 = _zz_when_Fp16Ops_l90_102[3];
  always @(*) begin
    if(when_Fp16Ops_l90_13) begin
      _zz_when_Fp16Ops_l546_42 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_13) begin
        _zz_when_Fp16Ops_l546_42 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_13) begin
          _zz_when_Fp16Ops_l546_42 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_13) begin
            _zz_when_Fp16Ops_l546_42 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_42 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_13 = _zz_when_Fp16Ops_l90_102[2];
  assign when_Fp16Ops_l94_13 = _zz_when_Fp16Ops_l90_102[1];
  assign when_Fp16Ops_l96_13 = _zz_when_Fp16Ops_l90_102[0];
  assign _zz_when_Fp16Ops_l546_43 = (_zz_when_Fp16Ops_l90_101 ? _zz__zz_when_Fp16Ops_l546_43 : _zz__zz_when_Fp16Ops_l546_43_2);
  assign _zz_when_Fp16Ops_l546_44 = (_zz__zz_when_Fp16Ops_l546_44 + 5'h01);
  assign when_Fp16Ops_l243_8 = (_zz_when_Fp16Ops_l230_23 == 5'h1f);
  assign _zz_when_Fp16Ops_l546_46 = scale_regs_4[15];
  assign _zz_when_Fp16Ops_l230_24 = scale_regs_4[14 : 10];
  assign _zz_when_Fp16Ops_l231_9 = scale_regs_4[9 : 0];
  assign when_Fp16Ops_l230_9 = (_zz_when_Fp16Ops_l230_24 == 5'h0);
  assign when_Fp16Ops_l231_9 = (_zz_when_Fp16Ops_l231_9 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_9) begin
      if(when_Fp16Ops_l231_9) begin
        _zz_when_Fp16Ops_l546_45 = {_zz_when_Fp16Ops_l546_46,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_45 = {{_zz_when_Fp16Ops_l546_46,_zz__zz_when_Fp16Ops_l546_45},{_zz__zz_when_Fp16Ops_l546_45_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_9) begin
        _zz_when_Fp16Ops_l546_45 = {{{_zz_when_Fp16Ops_l546_46,8'hff},_zz_when_Fp16Ops_l231_9},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_45 = {{{_zz_when_Fp16Ops_l546_46,_zz__zz_when_Fp16Ops_l546_45_4},_zz_when_Fp16Ops_l231_9},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_103 = {6'd0, _zz_when_Fp16Ops_l231_9};
  assign _zz_when_Fp16Ops_l90_104 = _zz_when_Fp16Ops_l90_103[15 : 8];
  assign _zz_when_Fp16Ops_l90_105 = (_zz_when_Fp16Ops_l90_104 == 8'h0);
  assign _zz_when_Fp16Ops_l90_106 = (_zz_when_Fp16Ops_l90_105 ? _zz_when_Fp16Ops_l90_103[7 : 0] : _zz_when_Fp16Ops_l90_104);
  assign _zz_when_Fp16Ops_l90_107 = _zz_when_Fp16Ops_l90_106[7 : 4];
  assign _zz_when_Fp16Ops_l90_108 = (_zz_when_Fp16Ops_l90_107 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_109 = (_zz_when_Fp16Ops_l90_108 ? _zz_when_Fp16Ops_l90_106[3 : 0] : _zz_when_Fp16Ops_l90_107);
  assign when_Fp16Ops_l90_14 = _zz_when_Fp16Ops_l90_109[3];
  always @(*) begin
    if(when_Fp16Ops_l90_14) begin
      _zz_when_Fp16Ops_l546_47 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_14) begin
        _zz_when_Fp16Ops_l546_47 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_14) begin
          _zz_when_Fp16Ops_l546_47 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_14) begin
            _zz_when_Fp16Ops_l546_47 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_47 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_14 = _zz_when_Fp16Ops_l90_109[2];
  assign when_Fp16Ops_l94_14 = _zz_when_Fp16Ops_l90_109[1];
  assign when_Fp16Ops_l96_14 = _zz_when_Fp16Ops_l90_109[0];
  assign _zz_when_Fp16Ops_l546_48 = (_zz_when_Fp16Ops_l90_108 ? _zz__zz_when_Fp16Ops_l546_48 : _zz__zz_when_Fp16Ops_l546_48_2);
  assign _zz_when_Fp16Ops_l546_49 = (_zz__zz_when_Fp16Ops_l546_49 + 5'h01);
  assign when_Fp16Ops_l243_9 = (_zz_when_Fp16Ops_l230_24 == 5'h1f);
  assign _zz_when_Fp16Ops_l496_13 = (_zz_when_Fp16Ops_l546_40[31] ^ _zz_when_Fp16Ops_l546_45[31]);
  assign when_Fp16Ops_l546_4 = (((_zz_when_Fp16Ops_l546_40[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_40[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l546_45[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_45[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l546_4) begin
      _zz_when_Fp16Ops_l496_12 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l548_4) begin
        _zz_when_Fp16Ops_l496_12 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l550_4) begin
          _zz_when_Fp16Ops_l496_12 = {{_zz_when_Fp16Ops_l496_13,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l552_4) begin
            _zz_when_Fp16Ops_l496_12 = {_zz_when_Fp16Ops_l496_13,31'h0};
          end else begin
            if(when_Fp16Ops_l584_4) begin
              _zz_when_Fp16Ops_l496_12 = {{_zz_when_Fp16Ops_l496_13,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l586_4) begin
                _zz_when_Fp16Ops_l496_12 = {_zz_when_Fp16Ops_l496_13,31'h0};
              end else begin
                _zz_when_Fp16Ops_l496_12 = {{_zz_when_Fp16Ops_l496_13,_zz__zz_when_Fp16Ops_l496_12},_zz_when_Fp16Ops_l496_14};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l568_4 = ({1'b1,_zz_when_Fp16Ops_l546_40[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l546_45[22 : 0]});
  assign when_Fp16Ops_l568_4 = _zz_when_Fp16Ops_l568_4[47];
  always @(*) begin
    if(when_Fp16Ops_l568_4) begin
      _zz_when_Fp16Ops_l581_12 = _zz_when_Fp16Ops_l568_4[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l581_12 = _zz_when_Fp16Ops_l568_4[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l568_4) begin
      _zz_when_Fp16Ops_l581_13 = _zz_when_Fp16Ops_l568_4[23];
    end else begin
      _zz_when_Fp16Ops_l581_13 = _zz_when_Fp16Ops_l568_4[22];
    end
  end

  assign _zz_when_Fp16Ops_l581_14 = (_zz__zz_when_Fp16Ops_l581_14 + _zz__zz_when_Fp16Ops_l581_14_1);
  assign when_Fp16Ops_l581_4 = _zz_when_Fp16Ops_l581_14[23];
  assign _zz_when_Fp16Ops_l584_4 = ($signed(_zz__zz_when_Fp16Ops_l584_4_1) + $signed(_zz__zz_when_Fp16Ops_l584_4_13));
  always @(*) begin
    if(when_Fp16Ops_l581_4) begin
      _zz_when_Fp16Ops_l496_14 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l496_14 = _zz_when_Fp16Ops_l581_14[22 : 0];
    end
  end

  assign when_Fp16Ops_l584_4 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l584_4));
  assign when_Fp16Ops_l586_4 = ($signed(_zz_when_Fp16Ops_l584_4) <= $signed(10'h0));
  assign when_Fp16Ops_l548_4 = ((((_zz_when_Fp16Ops_l546_40[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_40[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l546_45[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l546_40[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l546_45[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_45[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l550_4 = (((_zz_when_Fp16Ops_l546_40[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_40[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l546_45[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_45[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l552_4 = ((_zz_when_Fp16Ops_l546_40[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l546_45[30 : 0] == 31'h0));
  assign _zz_dequant_fp16_4_1 = _zz_when_Fp16Ops_l496_12[31];
  assign _zz_dequant_fp16_4_2 = {1'b1,_zz_when_Fp16Ops_l496_12[22 : 0]};
  assign _zz_when_Fp16Ops_l473_4 = ($signed(_zz__zz_when_Fp16Ops_l473_4) - $signed(10'h070));
  assign when_Fp16Ops_l473_4 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_4));
  assign when_Fp16Ops_l461_4 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_4)) && ($signed(_zz_when_Fp16Ops_l473_4) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_4 = (($signed(_zz_when_Fp16Ops_l473_4) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_4)));
  assign _zz_dequant_fp16_4_3 = {8'h0,_zz_dequant_fp16_4_2};
  assign _zz_dequant_fp16_4_4 = (_zz__zz_dequant_fp16_4_4 - 5'h02);
  assign _zz_dequant_fp16_4_5 = (_zz_dequant_fp16_4_3 >>> _zz_dequant_fp16_4_4);
  always @(*) begin
    if(when_Fp16Ops_l461_4) begin
      _zz_dequant_fp16_4_6 = _zz_dequant_fp16_4_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_4) begin
        _zz_dequant_fp16_4_6 = _zz_dequant_fp16_4_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_4) begin
          _zz_dequant_fp16_4_6 = 10'h0;
        end else begin
          _zz_dequant_fp16_4_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_4) begin
      _zz_dequant_fp16_4_7 = _zz_dequant_fp16_4_2[12];
    end else begin
      if(when_Fp16Ops_l467_4) begin
        _zz_dequant_fp16_4_7 = _zz_dequant_fp16_4_5[1];
      end else begin
        if(when_Fp16Ops_l473_4) begin
          _zz_dequant_fp16_4_7 = 1'b0;
        end else begin
          _zz_dequant_fp16_4_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_4) begin
      _zz_dequant_fp16_4_8 = _zz_dequant_fp16_4_2[11];
    end else begin
      if(when_Fp16Ops_l467_4) begin
        _zz_dequant_fp16_4_8 = _zz_dequant_fp16_4_5[0];
      end else begin
        if(when_Fp16Ops_l473_4) begin
          _zz_dequant_fp16_4_8 = 1'b0;
        end else begin
          _zz_dequant_fp16_4_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_4) begin
      _zz_dequant_fp16_4_9 = (|_zz_dequant_fp16_4_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_4) begin
        _zz_dequant_fp16_4_9 = (|(_zz_dequant_fp16_4_3 & _zz__zz_dequant_fp16_4_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_4) begin
          _zz_dequant_fp16_4_9 = 1'b0;
        end else begin
          _zz_dequant_fp16_4_9 = (|_zz_dequant_fp16_4_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_4) begin
      _zz_when_Fp16Ops_l499_12 = _zz_when_Fp16Ops_l473_4;
    end else begin
      if(when_Fp16Ops_l467_4) begin
        _zz_when_Fp16Ops_l499_12 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_4) begin
          _zz_when_Fp16Ops_l499_12 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_12 = 10'h0;
        end
      end
    end
  end

  assign _zz_dequant_fp16_4_10 = (_zz__zz_dequant_fp16_4_10 + _zz__zz_dequant_fp16_4_10_1);
  assign _zz_when_Fp16Ops_l499_13 = _zz_dequant_fp16_4_10[10];
  assign _zz_when_Fp16Ops_l499_14 = ($signed(_zz_when_Fp16Ops_l499_12) + $signed(_zz__zz_when_Fp16Ops_l499_14));
  assign _zz_dequant_fp16_4_11 = (_zz_when_Fp16Ops_l499_13 ? 10'h0 : _zz_dequant_fp16_4_10[9 : 0]);
  assign when_Fp16Ops_l496_4 = ((_zz_when_Fp16Ops_l496_12[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_12[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_4) begin
      _zz_dequant_fp16_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_4) begin
        _zz_dequant_fp16_4 = {{_zz_dequant_fp16_4_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_4) begin
          _zz_dequant_fp16_4 = {_zz_dequant_fp16_4_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499_4) begin
            _zz_dequant_fp16_4 = {{_zz_dequant_fp16_4_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_4) begin
              _zz_dequant_fp16_4 = {{_zz_dequant_fp16_4_1,5'h0},_zz_dequant_fp16_4_11};
            end else begin
              if(when_Fp16Ops_l501_4) begin
                _zz_dequant_fp16_4 = {{_zz_dequant_fp16_4_1,_zz__zz_dequant_fp16_4},_zz_dequant_fp16_4_11};
              end else begin
                _zz_dequant_fp16_4 = {_zz_dequant_fp16_4_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_4 = ((_zz_when_Fp16Ops_l496_12[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_12[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_4 = (_zz_when_Fp16Ops_l496_12[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_4 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_14));
  assign when_Fp16Ops_l500_4 = ($signed(_zz_when_Fp16Ops_l499_14) == $signed(10'h0));
  assign when_Fp16Ops_l501_4 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_14));
  assign dequant_fp16_4 = _zz_dequant_fp16_4;
  assign _zz_when_Fp16Ops_l230_26 = accum_int_5[31];
  assign _zz_when_Fp16Ops_l159_15 = (_zz_when_Fp16Ops_l230_26 ? _zz__zz_when_Fp16Ops_l159_15 : accum_int_5);
  assign when_Fp16Ops_l139_5 = ($signed(accum_int_5) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l139_5) begin
      _zz_when_Fp16Ops_l230_25 = 16'h0;
    end else begin
      if(when_Fp16Ops_l165_5) begin
        _zz_when_Fp16Ops_l230_25 = {{_zz_when_Fp16Ops_l230_26,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l168_5) begin
          _zz_when_Fp16Ops_l230_25 = {_zz_when_Fp16Ops_l230_26,15'h0};
        end else begin
          _zz_when_Fp16Ops_l230_25 = {{_zz_when_Fp16Ops_l230_26,_zz_when_Fp16Ops_l165_35[4 : 0]},_zz_when_Fp16Ops_l230_27};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_110 = _zz_when_Fp16Ops_l159_15[31 : 16];
  assign _zz_when_Fp16Ops_l165_30 = (_zz_when_Fp16Ops_l90_110 == 16'h0);
  assign _zz_when_Fp16Ops_l90_111 = (_zz_when_Fp16Ops_l165_30 ? _zz_when_Fp16Ops_l159_15[15 : 0] : _zz_when_Fp16Ops_l90_110);
  assign _zz_when_Fp16Ops_l90_112 = _zz_when_Fp16Ops_l90_111[15 : 8];
  assign _zz_when_Fp16Ops_l90_113 = (_zz_when_Fp16Ops_l90_112 == 8'h0);
  assign _zz_when_Fp16Ops_l90_114 = (_zz_when_Fp16Ops_l90_113 ? _zz_when_Fp16Ops_l90_111[7 : 0] : _zz_when_Fp16Ops_l90_112);
  assign _zz_when_Fp16Ops_l90_115 = _zz_when_Fp16Ops_l90_114[7 : 4];
  assign _zz_when_Fp16Ops_l90_116 = (_zz_when_Fp16Ops_l90_115 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_117 = (_zz_when_Fp16Ops_l90_116 ? _zz_when_Fp16Ops_l90_114[3 : 0] : _zz_when_Fp16Ops_l90_115);
  assign when_Fp16Ops_l90_15 = _zz_when_Fp16Ops_l90_117[3];
  always @(*) begin
    if(when_Fp16Ops_l90_15) begin
      _zz_when_Fp16Ops_l165_31 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_15) begin
        _zz_when_Fp16Ops_l165_31 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_15) begin
          _zz_when_Fp16Ops_l165_31 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_15) begin
            _zz_when_Fp16Ops_l165_31 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l165_31 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_15 = _zz_when_Fp16Ops_l90_117[2];
  assign when_Fp16Ops_l94_15 = _zz_when_Fp16Ops_l90_117[1];
  assign when_Fp16Ops_l96_15 = _zz_when_Fp16Ops_l90_117[0];
  assign _zz_when_Fp16Ops_l165_32 = (_zz_when_Fp16Ops_l90_116 ? _zz__zz_when_Fp16Ops_l165_32 : _zz__zz_when_Fp16Ops_l165_32_2);
  assign _zz_when_Fp16Ops_l165_33 = (_zz_when_Fp16Ops_l90_113 ? _zz__zz_when_Fp16Ops_l165_33 : _zz__zz_when_Fp16Ops_l165_33_2);
  assign _zz_when_Fp16Ops_l165_34 = (_zz_when_Fp16Ops_l165_30 ? _zz__zz_when_Fp16Ops_l165_34 : _zz__zz_when_Fp16Ops_l165_34_2);
  assign _zz_when_Fp16Ops_l159_16 = (_zz_when_Fp16Ops_l159_15 <<< _zz_when_Fp16Ops_l165_34);
  assign _zz_when_Fp16Ops_l159_17 = (_zz__zz_when_Fp16Ops_l159_17 + _zz__zz_when_Fp16Ops_l159_17_2);
  assign when_Fp16Ops_l159_5 = _zz_when_Fp16Ops_l159_17[10];
  assign _zz_when_Fp16Ops_l165_35 = (_zz__zz_when_Fp16Ops_l165_35 + _zz__zz_when_Fp16Ops_l165_35_2);
  always @(*) begin
    if(when_Fp16Ops_l159_5) begin
      _zz_when_Fp16Ops_l230_27 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l230_27 = _zz_when_Fp16Ops_l159_17[9 : 0];
    end
  end

  assign when_Fp16Ops_l165_5 = (7'h1f <= _zz_when_Fp16Ops_l165_35);
  assign when_Fp16Ops_l168_5 = (_zz_when_Fp16Ops_l165_35 == 7'h0);
  assign _zz_when_Fp16Ops_l546_51 = _zz_when_Fp16Ops_l230_25[15];
  assign _zz_when_Fp16Ops_l230_28 = _zz_when_Fp16Ops_l230_25[14 : 10];
  assign _zz_when_Fp16Ops_l231_10 = _zz_when_Fp16Ops_l230_25[9 : 0];
  assign when_Fp16Ops_l230_10 = (_zz_when_Fp16Ops_l230_28 == 5'h0);
  assign when_Fp16Ops_l231_10 = (_zz_when_Fp16Ops_l231_10 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_10) begin
      if(when_Fp16Ops_l231_10) begin
        _zz_when_Fp16Ops_l546_50 = {_zz_when_Fp16Ops_l546_51,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_50 = {{_zz_when_Fp16Ops_l546_51,_zz__zz_when_Fp16Ops_l546_50},{_zz__zz_when_Fp16Ops_l546_50_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_10) begin
        _zz_when_Fp16Ops_l546_50 = {{{_zz_when_Fp16Ops_l546_51,8'hff},_zz_when_Fp16Ops_l231_10},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_50 = {{{_zz_when_Fp16Ops_l546_51,_zz__zz_when_Fp16Ops_l546_50_4},_zz_when_Fp16Ops_l231_10},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_118 = {6'd0, _zz_when_Fp16Ops_l231_10};
  assign _zz_when_Fp16Ops_l90_119 = _zz_when_Fp16Ops_l90_118[15 : 8];
  assign _zz_when_Fp16Ops_l90_120 = (_zz_when_Fp16Ops_l90_119 == 8'h0);
  assign _zz_when_Fp16Ops_l90_121 = (_zz_when_Fp16Ops_l90_120 ? _zz_when_Fp16Ops_l90_118[7 : 0] : _zz_when_Fp16Ops_l90_119);
  assign _zz_when_Fp16Ops_l90_122 = _zz_when_Fp16Ops_l90_121[7 : 4];
  assign _zz_when_Fp16Ops_l90_123 = (_zz_when_Fp16Ops_l90_122 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_124 = (_zz_when_Fp16Ops_l90_123 ? _zz_when_Fp16Ops_l90_121[3 : 0] : _zz_when_Fp16Ops_l90_122);
  assign when_Fp16Ops_l90_16 = _zz_when_Fp16Ops_l90_124[3];
  always @(*) begin
    if(when_Fp16Ops_l90_16) begin
      _zz_when_Fp16Ops_l546_52 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_16) begin
        _zz_when_Fp16Ops_l546_52 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_16) begin
          _zz_when_Fp16Ops_l546_52 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_16) begin
            _zz_when_Fp16Ops_l546_52 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_52 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_16 = _zz_when_Fp16Ops_l90_124[2];
  assign when_Fp16Ops_l94_16 = _zz_when_Fp16Ops_l90_124[1];
  assign when_Fp16Ops_l96_16 = _zz_when_Fp16Ops_l90_124[0];
  assign _zz_when_Fp16Ops_l546_53 = (_zz_when_Fp16Ops_l90_123 ? _zz__zz_when_Fp16Ops_l546_53 : _zz__zz_when_Fp16Ops_l546_53_2);
  assign _zz_when_Fp16Ops_l546_54 = (_zz__zz_when_Fp16Ops_l546_54 + 5'h01);
  assign when_Fp16Ops_l243_10 = (_zz_when_Fp16Ops_l230_28 == 5'h1f);
  assign _zz_when_Fp16Ops_l546_56 = scale_regs_5[15];
  assign _zz_when_Fp16Ops_l230_29 = scale_regs_5[14 : 10];
  assign _zz_when_Fp16Ops_l231_11 = scale_regs_5[9 : 0];
  assign when_Fp16Ops_l230_11 = (_zz_when_Fp16Ops_l230_29 == 5'h0);
  assign when_Fp16Ops_l231_11 = (_zz_when_Fp16Ops_l231_11 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_11) begin
      if(when_Fp16Ops_l231_11) begin
        _zz_when_Fp16Ops_l546_55 = {_zz_when_Fp16Ops_l546_56,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_55 = {{_zz_when_Fp16Ops_l546_56,_zz__zz_when_Fp16Ops_l546_55},{_zz__zz_when_Fp16Ops_l546_55_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_11) begin
        _zz_when_Fp16Ops_l546_55 = {{{_zz_when_Fp16Ops_l546_56,8'hff},_zz_when_Fp16Ops_l231_11},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_55 = {{{_zz_when_Fp16Ops_l546_56,_zz__zz_when_Fp16Ops_l546_55_4},_zz_when_Fp16Ops_l231_11},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_125 = {6'd0, _zz_when_Fp16Ops_l231_11};
  assign _zz_when_Fp16Ops_l90_126 = _zz_when_Fp16Ops_l90_125[15 : 8];
  assign _zz_when_Fp16Ops_l90_127 = (_zz_when_Fp16Ops_l90_126 == 8'h0);
  assign _zz_when_Fp16Ops_l90_128 = (_zz_when_Fp16Ops_l90_127 ? _zz_when_Fp16Ops_l90_125[7 : 0] : _zz_when_Fp16Ops_l90_126);
  assign _zz_when_Fp16Ops_l90_129 = _zz_when_Fp16Ops_l90_128[7 : 4];
  assign _zz_when_Fp16Ops_l90_130 = (_zz_when_Fp16Ops_l90_129 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_131 = (_zz_when_Fp16Ops_l90_130 ? _zz_when_Fp16Ops_l90_128[3 : 0] : _zz_when_Fp16Ops_l90_129);
  assign when_Fp16Ops_l90_17 = _zz_when_Fp16Ops_l90_131[3];
  always @(*) begin
    if(when_Fp16Ops_l90_17) begin
      _zz_when_Fp16Ops_l546_57 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_17) begin
        _zz_when_Fp16Ops_l546_57 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_17) begin
          _zz_when_Fp16Ops_l546_57 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_17) begin
            _zz_when_Fp16Ops_l546_57 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_57 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_17 = _zz_when_Fp16Ops_l90_131[2];
  assign when_Fp16Ops_l94_17 = _zz_when_Fp16Ops_l90_131[1];
  assign when_Fp16Ops_l96_17 = _zz_when_Fp16Ops_l90_131[0];
  assign _zz_when_Fp16Ops_l546_58 = (_zz_when_Fp16Ops_l90_130 ? _zz__zz_when_Fp16Ops_l546_58 : _zz__zz_when_Fp16Ops_l546_58_2);
  assign _zz_when_Fp16Ops_l546_59 = (_zz__zz_when_Fp16Ops_l546_59 + 5'h01);
  assign when_Fp16Ops_l243_11 = (_zz_when_Fp16Ops_l230_29 == 5'h1f);
  assign _zz_when_Fp16Ops_l496_16 = (_zz_when_Fp16Ops_l546_50[31] ^ _zz_when_Fp16Ops_l546_55[31]);
  assign when_Fp16Ops_l546_5 = (((_zz_when_Fp16Ops_l546_50[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_50[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l546_55[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_55[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l546_5) begin
      _zz_when_Fp16Ops_l496_15 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l548_5) begin
        _zz_when_Fp16Ops_l496_15 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l550_5) begin
          _zz_when_Fp16Ops_l496_15 = {{_zz_when_Fp16Ops_l496_16,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l552_5) begin
            _zz_when_Fp16Ops_l496_15 = {_zz_when_Fp16Ops_l496_16,31'h0};
          end else begin
            if(when_Fp16Ops_l584_5) begin
              _zz_when_Fp16Ops_l496_15 = {{_zz_when_Fp16Ops_l496_16,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l586_5) begin
                _zz_when_Fp16Ops_l496_15 = {_zz_when_Fp16Ops_l496_16,31'h0};
              end else begin
                _zz_when_Fp16Ops_l496_15 = {{_zz_when_Fp16Ops_l496_16,_zz__zz_when_Fp16Ops_l496_15},_zz_when_Fp16Ops_l496_17};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l568_5 = ({1'b1,_zz_when_Fp16Ops_l546_50[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l546_55[22 : 0]});
  assign when_Fp16Ops_l568_5 = _zz_when_Fp16Ops_l568_5[47];
  always @(*) begin
    if(when_Fp16Ops_l568_5) begin
      _zz_when_Fp16Ops_l581_15 = _zz_when_Fp16Ops_l568_5[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l581_15 = _zz_when_Fp16Ops_l568_5[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l568_5) begin
      _zz_when_Fp16Ops_l581_16 = _zz_when_Fp16Ops_l568_5[23];
    end else begin
      _zz_when_Fp16Ops_l581_16 = _zz_when_Fp16Ops_l568_5[22];
    end
  end

  assign _zz_when_Fp16Ops_l581_17 = (_zz__zz_when_Fp16Ops_l581_17 + _zz__zz_when_Fp16Ops_l581_17_1);
  assign when_Fp16Ops_l581_5 = _zz_when_Fp16Ops_l581_17[23];
  assign _zz_when_Fp16Ops_l584_5 = ($signed(_zz__zz_when_Fp16Ops_l584_5_1) + $signed(_zz__zz_when_Fp16Ops_l584_5_13));
  always @(*) begin
    if(when_Fp16Ops_l581_5) begin
      _zz_when_Fp16Ops_l496_17 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l496_17 = _zz_when_Fp16Ops_l581_17[22 : 0];
    end
  end

  assign when_Fp16Ops_l584_5 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l584_5));
  assign when_Fp16Ops_l586_5 = ($signed(_zz_when_Fp16Ops_l584_5) <= $signed(10'h0));
  assign when_Fp16Ops_l548_5 = ((((_zz_when_Fp16Ops_l546_50[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_50[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l546_55[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l546_50[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l546_55[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_55[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l550_5 = (((_zz_when_Fp16Ops_l546_50[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_50[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l546_55[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_55[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l552_5 = ((_zz_when_Fp16Ops_l546_50[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l546_55[30 : 0] == 31'h0));
  assign _zz_dequant_fp16_5_1 = _zz_when_Fp16Ops_l496_15[31];
  assign _zz_dequant_fp16_5_2 = {1'b1,_zz_when_Fp16Ops_l496_15[22 : 0]};
  assign _zz_when_Fp16Ops_l473_5 = ($signed(_zz__zz_when_Fp16Ops_l473_5) - $signed(10'h070));
  assign when_Fp16Ops_l473_5 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_5));
  assign when_Fp16Ops_l461_5 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_5)) && ($signed(_zz_when_Fp16Ops_l473_5) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_5 = (($signed(_zz_when_Fp16Ops_l473_5) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_5)));
  assign _zz_dequant_fp16_5_3 = {8'h0,_zz_dequant_fp16_5_2};
  assign _zz_dequant_fp16_5_4 = (_zz__zz_dequant_fp16_5_4 - 5'h02);
  assign _zz_dequant_fp16_5_5 = (_zz_dequant_fp16_5_3 >>> _zz_dequant_fp16_5_4);
  always @(*) begin
    if(when_Fp16Ops_l461_5) begin
      _zz_dequant_fp16_5_6 = _zz_dequant_fp16_5_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_5) begin
        _zz_dequant_fp16_5_6 = _zz_dequant_fp16_5_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_5) begin
          _zz_dequant_fp16_5_6 = 10'h0;
        end else begin
          _zz_dequant_fp16_5_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_5) begin
      _zz_dequant_fp16_5_7 = _zz_dequant_fp16_5_2[12];
    end else begin
      if(when_Fp16Ops_l467_5) begin
        _zz_dequant_fp16_5_7 = _zz_dequant_fp16_5_5[1];
      end else begin
        if(when_Fp16Ops_l473_5) begin
          _zz_dequant_fp16_5_7 = 1'b0;
        end else begin
          _zz_dequant_fp16_5_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_5) begin
      _zz_dequant_fp16_5_8 = _zz_dequant_fp16_5_2[11];
    end else begin
      if(when_Fp16Ops_l467_5) begin
        _zz_dequant_fp16_5_8 = _zz_dequant_fp16_5_5[0];
      end else begin
        if(when_Fp16Ops_l473_5) begin
          _zz_dequant_fp16_5_8 = 1'b0;
        end else begin
          _zz_dequant_fp16_5_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_5) begin
      _zz_dequant_fp16_5_9 = (|_zz_dequant_fp16_5_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_5) begin
        _zz_dequant_fp16_5_9 = (|(_zz_dequant_fp16_5_3 & _zz__zz_dequant_fp16_5_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_5) begin
          _zz_dequant_fp16_5_9 = 1'b0;
        end else begin
          _zz_dequant_fp16_5_9 = (|_zz_dequant_fp16_5_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_5) begin
      _zz_when_Fp16Ops_l499_15 = _zz_when_Fp16Ops_l473_5;
    end else begin
      if(when_Fp16Ops_l467_5) begin
        _zz_when_Fp16Ops_l499_15 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_5) begin
          _zz_when_Fp16Ops_l499_15 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_15 = 10'h0;
        end
      end
    end
  end

  assign _zz_dequant_fp16_5_10 = (_zz__zz_dequant_fp16_5_10 + _zz__zz_dequant_fp16_5_10_1);
  assign _zz_when_Fp16Ops_l499_16 = _zz_dequant_fp16_5_10[10];
  assign _zz_when_Fp16Ops_l499_17 = ($signed(_zz_when_Fp16Ops_l499_15) + $signed(_zz__zz_when_Fp16Ops_l499_17));
  assign _zz_dequant_fp16_5_11 = (_zz_when_Fp16Ops_l499_16 ? 10'h0 : _zz_dequant_fp16_5_10[9 : 0]);
  assign when_Fp16Ops_l496_5 = ((_zz_when_Fp16Ops_l496_15[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_15[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_5) begin
      _zz_dequant_fp16_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_5) begin
        _zz_dequant_fp16_5 = {{_zz_dequant_fp16_5_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_5) begin
          _zz_dequant_fp16_5 = {_zz_dequant_fp16_5_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499_5) begin
            _zz_dequant_fp16_5 = {{_zz_dequant_fp16_5_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_5) begin
              _zz_dequant_fp16_5 = {{_zz_dequant_fp16_5_1,5'h0},_zz_dequant_fp16_5_11};
            end else begin
              if(when_Fp16Ops_l501_5) begin
                _zz_dequant_fp16_5 = {{_zz_dequant_fp16_5_1,_zz__zz_dequant_fp16_5},_zz_dequant_fp16_5_11};
              end else begin
                _zz_dequant_fp16_5 = {_zz_dequant_fp16_5_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_5 = ((_zz_when_Fp16Ops_l496_15[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_15[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_5 = (_zz_when_Fp16Ops_l496_15[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_5 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_17));
  assign when_Fp16Ops_l500_5 = ($signed(_zz_when_Fp16Ops_l499_17) == $signed(10'h0));
  assign when_Fp16Ops_l501_5 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_17));
  assign dequant_fp16_5 = _zz_dequant_fp16_5;
  assign _zz_when_Fp16Ops_l230_31 = accum_int_6[31];
  assign _zz_when_Fp16Ops_l159_18 = (_zz_when_Fp16Ops_l230_31 ? _zz__zz_when_Fp16Ops_l159_18 : accum_int_6);
  assign when_Fp16Ops_l139_6 = ($signed(accum_int_6) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l139_6) begin
      _zz_when_Fp16Ops_l230_30 = 16'h0;
    end else begin
      if(when_Fp16Ops_l165_6) begin
        _zz_when_Fp16Ops_l230_30 = {{_zz_when_Fp16Ops_l230_31,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l168_6) begin
          _zz_when_Fp16Ops_l230_30 = {_zz_when_Fp16Ops_l230_31,15'h0};
        end else begin
          _zz_when_Fp16Ops_l230_30 = {{_zz_when_Fp16Ops_l230_31,_zz_when_Fp16Ops_l165_41[4 : 0]},_zz_when_Fp16Ops_l230_32};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_132 = _zz_when_Fp16Ops_l159_18[31 : 16];
  assign _zz_when_Fp16Ops_l165_36 = (_zz_when_Fp16Ops_l90_132 == 16'h0);
  assign _zz_when_Fp16Ops_l90_133 = (_zz_when_Fp16Ops_l165_36 ? _zz_when_Fp16Ops_l159_18[15 : 0] : _zz_when_Fp16Ops_l90_132);
  assign _zz_when_Fp16Ops_l90_134 = _zz_when_Fp16Ops_l90_133[15 : 8];
  assign _zz_when_Fp16Ops_l90_135 = (_zz_when_Fp16Ops_l90_134 == 8'h0);
  assign _zz_when_Fp16Ops_l90_136 = (_zz_when_Fp16Ops_l90_135 ? _zz_when_Fp16Ops_l90_133[7 : 0] : _zz_when_Fp16Ops_l90_134);
  assign _zz_when_Fp16Ops_l90_137 = _zz_when_Fp16Ops_l90_136[7 : 4];
  assign _zz_when_Fp16Ops_l90_138 = (_zz_when_Fp16Ops_l90_137 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_139 = (_zz_when_Fp16Ops_l90_138 ? _zz_when_Fp16Ops_l90_136[3 : 0] : _zz_when_Fp16Ops_l90_137);
  assign when_Fp16Ops_l90_18 = _zz_when_Fp16Ops_l90_139[3];
  always @(*) begin
    if(when_Fp16Ops_l90_18) begin
      _zz_when_Fp16Ops_l165_37 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_18) begin
        _zz_when_Fp16Ops_l165_37 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_18) begin
          _zz_when_Fp16Ops_l165_37 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_18) begin
            _zz_when_Fp16Ops_l165_37 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l165_37 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_18 = _zz_when_Fp16Ops_l90_139[2];
  assign when_Fp16Ops_l94_18 = _zz_when_Fp16Ops_l90_139[1];
  assign when_Fp16Ops_l96_18 = _zz_when_Fp16Ops_l90_139[0];
  assign _zz_when_Fp16Ops_l165_38 = (_zz_when_Fp16Ops_l90_138 ? _zz__zz_when_Fp16Ops_l165_38 : _zz__zz_when_Fp16Ops_l165_38_2);
  assign _zz_when_Fp16Ops_l165_39 = (_zz_when_Fp16Ops_l90_135 ? _zz__zz_when_Fp16Ops_l165_39 : _zz__zz_when_Fp16Ops_l165_39_2);
  assign _zz_when_Fp16Ops_l165_40 = (_zz_when_Fp16Ops_l165_36 ? _zz__zz_when_Fp16Ops_l165_40 : _zz__zz_when_Fp16Ops_l165_40_2);
  assign _zz_when_Fp16Ops_l159_19 = (_zz_when_Fp16Ops_l159_18 <<< _zz_when_Fp16Ops_l165_40);
  assign _zz_when_Fp16Ops_l159_20 = (_zz__zz_when_Fp16Ops_l159_20 + _zz__zz_when_Fp16Ops_l159_20_2);
  assign when_Fp16Ops_l159_6 = _zz_when_Fp16Ops_l159_20[10];
  assign _zz_when_Fp16Ops_l165_41 = (_zz__zz_when_Fp16Ops_l165_41 + _zz__zz_when_Fp16Ops_l165_41_2);
  always @(*) begin
    if(when_Fp16Ops_l159_6) begin
      _zz_when_Fp16Ops_l230_32 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l230_32 = _zz_when_Fp16Ops_l159_20[9 : 0];
    end
  end

  assign when_Fp16Ops_l165_6 = (7'h1f <= _zz_when_Fp16Ops_l165_41);
  assign when_Fp16Ops_l168_6 = (_zz_when_Fp16Ops_l165_41 == 7'h0);
  assign _zz_when_Fp16Ops_l546_61 = _zz_when_Fp16Ops_l230_30[15];
  assign _zz_when_Fp16Ops_l230_33 = _zz_when_Fp16Ops_l230_30[14 : 10];
  assign _zz_when_Fp16Ops_l231_12 = _zz_when_Fp16Ops_l230_30[9 : 0];
  assign when_Fp16Ops_l230_12 = (_zz_when_Fp16Ops_l230_33 == 5'h0);
  assign when_Fp16Ops_l231_12 = (_zz_when_Fp16Ops_l231_12 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_12) begin
      if(when_Fp16Ops_l231_12) begin
        _zz_when_Fp16Ops_l546_60 = {_zz_when_Fp16Ops_l546_61,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_60 = {{_zz_when_Fp16Ops_l546_61,_zz__zz_when_Fp16Ops_l546_60},{_zz__zz_when_Fp16Ops_l546_60_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_12) begin
        _zz_when_Fp16Ops_l546_60 = {{{_zz_when_Fp16Ops_l546_61,8'hff},_zz_when_Fp16Ops_l231_12},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_60 = {{{_zz_when_Fp16Ops_l546_61,_zz__zz_when_Fp16Ops_l546_60_4},_zz_when_Fp16Ops_l231_12},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_140 = {6'd0, _zz_when_Fp16Ops_l231_12};
  assign _zz_when_Fp16Ops_l90_141 = _zz_when_Fp16Ops_l90_140[15 : 8];
  assign _zz_when_Fp16Ops_l90_142 = (_zz_when_Fp16Ops_l90_141 == 8'h0);
  assign _zz_when_Fp16Ops_l90_143 = (_zz_when_Fp16Ops_l90_142 ? _zz_when_Fp16Ops_l90_140[7 : 0] : _zz_when_Fp16Ops_l90_141);
  assign _zz_when_Fp16Ops_l90_144 = _zz_when_Fp16Ops_l90_143[7 : 4];
  assign _zz_when_Fp16Ops_l90_145 = (_zz_when_Fp16Ops_l90_144 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_146 = (_zz_when_Fp16Ops_l90_145 ? _zz_when_Fp16Ops_l90_143[3 : 0] : _zz_when_Fp16Ops_l90_144);
  assign when_Fp16Ops_l90_19 = _zz_when_Fp16Ops_l90_146[3];
  always @(*) begin
    if(when_Fp16Ops_l90_19) begin
      _zz_when_Fp16Ops_l546_62 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_19) begin
        _zz_when_Fp16Ops_l546_62 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_19) begin
          _zz_when_Fp16Ops_l546_62 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_19) begin
            _zz_when_Fp16Ops_l546_62 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_62 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_19 = _zz_when_Fp16Ops_l90_146[2];
  assign when_Fp16Ops_l94_19 = _zz_when_Fp16Ops_l90_146[1];
  assign when_Fp16Ops_l96_19 = _zz_when_Fp16Ops_l90_146[0];
  assign _zz_when_Fp16Ops_l546_63 = (_zz_when_Fp16Ops_l90_145 ? _zz__zz_when_Fp16Ops_l546_63 : _zz__zz_when_Fp16Ops_l546_63_2);
  assign _zz_when_Fp16Ops_l546_64 = (_zz__zz_when_Fp16Ops_l546_64 + 5'h01);
  assign when_Fp16Ops_l243_12 = (_zz_when_Fp16Ops_l230_33 == 5'h1f);
  assign _zz_when_Fp16Ops_l546_66 = scale_regs_6[15];
  assign _zz_when_Fp16Ops_l230_34 = scale_regs_6[14 : 10];
  assign _zz_when_Fp16Ops_l231_13 = scale_regs_6[9 : 0];
  assign when_Fp16Ops_l230_13 = (_zz_when_Fp16Ops_l230_34 == 5'h0);
  assign when_Fp16Ops_l231_13 = (_zz_when_Fp16Ops_l231_13 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_13) begin
      if(when_Fp16Ops_l231_13) begin
        _zz_when_Fp16Ops_l546_65 = {_zz_when_Fp16Ops_l546_66,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_65 = {{_zz_when_Fp16Ops_l546_66,_zz__zz_when_Fp16Ops_l546_65},{_zz__zz_when_Fp16Ops_l546_65_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_13) begin
        _zz_when_Fp16Ops_l546_65 = {{{_zz_when_Fp16Ops_l546_66,8'hff},_zz_when_Fp16Ops_l231_13},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_65 = {{{_zz_when_Fp16Ops_l546_66,_zz__zz_when_Fp16Ops_l546_65_4},_zz_when_Fp16Ops_l231_13},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_147 = {6'd0, _zz_when_Fp16Ops_l231_13};
  assign _zz_when_Fp16Ops_l90_148 = _zz_when_Fp16Ops_l90_147[15 : 8];
  assign _zz_when_Fp16Ops_l90_149 = (_zz_when_Fp16Ops_l90_148 == 8'h0);
  assign _zz_when_Fp16Ops_l90_150 = (_zz_when_Fp16Ops_l90_149 ? _zz_when_Fp16Ops_l90_147[7 : 0] : _zz_when_Fp16Ops_l90_148);
  assign _zz_when_Fp16Ops_l90_151 = _zz_when_Fp16Ops_l90_150[7 : 4];
  assign _zz_when_Fp16Ops_l90_152 = (_zz_when_Fp16Ops_l90_151 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_153 = (_zz_when_Fp16Ops_l90_152 ? _zz_when_Fp16Ops_l90_150[3 : 0] : _zz_when_Fp16Ops_l90_151);
  assign when_Fp16Ops_l90_20 = _zz_when_Fp16Ops_l90_153[3];
  always @(*) begin
    if(when_Fp16Ops_l90_20) begin
      _zz_when_Fp16Ops_l546_67 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_20) begin
        _zz_when_Fp16Ops_l546_67 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_20) begin
          _zz_when_Fp16Ops_l546_67 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_20) begin
            _zz_when_Fp16Ops_l546_67 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_67 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_20 = _zz_when_Fp16Ops_l90_153[2];
  assign when_Fp16Ops_l94_20 = _zz_when_Fp16Ops_l90_153[1];
  assign when_Fp16Ops_l96_20 = _zz_when_Fp16Ops_l90_153[0];
  assign _zz_when_Fp16Ops_l546_68 = (_zz_when_Fp16Ops_l90_152 ? _zz__zz_when_Fp16Ops_l546_68 : _zz__zz_when_Fp16Ops_l546_68_2);
  assign _zz_when_Fp16Ops_l546_69 = (_zz__zz_when_Fp16Ops_l546_69 + 5'h01);
  assign when_Fp16Ops_l243_13 = (_zz_when_Fp16Ops_l230_34 == 5'h1f);
  assign _zz_when_Fp16Ops_l496_19 = (_zz_when_Fp16Ops_l546_60[31] ^ _zz_when_Fp16Ops_l546_65[31]);
  assign when_Fp16Ops_l546_6 = (((_zz_when_Fp16Ops_l546_60[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_60[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l546_65[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_65[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l546_6) begin
      _zz_when_Fp16Ops_l496_18 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l548_6) begin
        _zz_when_Fp16Ops_l496_18 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l550_6) begin
          _zz_when_Fp16Ops_l496_18 = {{_zz_when_Fp16Ops_l496_19,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l552_6) begin
            _zz_when_Fp16Ops_l496_18 = {_zz_when_Fp16Ops_l496_19,31'h0};
          end else begin
            if(when_Fp16Ops_l584_6) begin
              _zz_when_Fp16Ops_l496_18 = {{_zz_when_Fp16Ops_l496_19,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l586_6) begin
                _zz_when_Fp16Ops_l496_18 = {_zz_when_Fp16Ops_l496_19,31'h0};
              end else begin
                _zz_when_Fp16Ops_l496_18 = {{_zz_when_Fp16Ops_l496_19,_zz__zz_when_Fp16Ops_l496_18},_zz_when_Fp16Ops_l496_20};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l568_6 = ({1'b1,_zz_when_Fp16Ops_l546_60[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l546_65[22 : 0]});
  assign when_Fp16Ops_l568_6 = _zz_when_Fp16Ops_l568_6[47];
  always @(*) begin
    if(when_Fp16Ops_l568_6) begin
      _zz_when_Fp16Ops_l581_18 = _zz_when_Fp16Ops_l568_6[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l581_18 = _zz_when_Fp16Ops_l568_6[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l568_6) begin
      _zz_when_Fp16Ops_l581_19 = _zz_when_Fp16Ops_l568_6[23];
    end else begin
      _zz_when_Fp16Ops_l581_19 = _zz_when_Fp16Ops_l568_6[22];
    end
  end

  assign _zz_when_Fp16Ops_l581_20 = (_zz__zz_when_Fp16Ops_l581_20 + _zz__zz_when_Fp16Ops_l581_20_1);
  assign when_Fp16Ops_l581_6 = _zz_when_Fp16Ops_l581_20[23];
  assign _zz_when_Fp16Ops_l584_6 = ($signed(_zz__zz_when_Fp16Ops_l584_6_1) + $signed(_zz__zz_when_Fp16Ops_l584_6_13));
  always @(*) begin
    if(when_Fp16Ops_l581_6) begin
      _zz_when_Fp16Ops_l496_20 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l496_20 = _zz_when_Fp16Ops_l581_20[22 : 0];
    end
  end

  assign when_Fp16Ops_l584_6 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l584_6));
  assign when_Fp16Ops_l586_6 = ($signed(_zz_when_Fp16Ops_l584_6) <= $signed(10'h0));
  assign when_Fp16Ops_l548_6 = ((((_zz_when_Fp16Ops_l546_60[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_60[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l546_65[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l546_60[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l546_65[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_65[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l550_6 = (((_zz_when_Fp16Ops_l546_60[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_60[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l546_65[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_65[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l552_6 = ((_zz_when_Fp16Ops_l546_60[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l546_65[30 : 0] == 31'h0));
  assign _zz_dequant_fp16_6_1 = _zz_when_Fp16Ops_l496_18[31];
  assign _zz_dequant_fp16_6_2 = {1'b1,_zz_when_Fp16Ops_l496_18[22 : 0]};
  assign _zz_when_Fp16Ops_l473_6 = ($signed(_zz__zz_when_Fp16Ops_l473_6) - $signed(10'h070));
  assign when_Fp16Ops_l473_6 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_6));
  assign when_Fp16Ops_l461_6 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_6)) && ($signed(_zz_when_Fp16Ops_l473_6) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_6 = (($signed(_zz_when_Fp16Ops_l473_6) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_6)));
  assign _zz_dequant_fp16_6_3 = {8'h0,_zz_dequant_fp16_6_2};
  assign _zz_dequant_fp16_6_4 = (_zz__zz_dequant_fp16_6_4 - 5'h02);
  assign _zz_dequant_fp16_6_5 = (_zz_dequant_fp16_6_3 >>> _zz_dequant_fp16_6_4);
  always @(*) begin
    if(when_Fp16Ops_l461_6) begin
      _zz_dequant_fp16_6_6 = _zz_dequant_fp16_6_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_6) begin
        _zz_dequant_fp16_6_6 = _zz_dequant_fp16_6_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_6) begin
          _zz_dequant_fp16_6_6 = 10'h0;
        end else begin
          _zz_dequant_fp16_6_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_6) begin
      _zz_dequant_fp16_6_7 = _zz_dequant_fp16_6_2[12];
    end else begin
      if(when_Fp16Ops_l467_6) begin
        _zz_dequant_fp16_6_7 = _zz_dequant_fp16_6_5[1];
      end else begin
        if(when_Fp16Ops_l473_6) begin
          _zz_dequant_fp16_6_7 = 1'b0;
        end else begin
          _zz_dequant_fp16_6_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_6) begin
      _zz_dequant_fp16_6_8 = _zz_dequant_fp16_6_2[11];
    end else begin
      if(when_Fp16Ops_l467_6) begin
        _zz_dequant_fp16_6_8 = _zz_dequant_fp16_6_5[0];
      end else begin
        if(when_Fp16Ops_l473_6) begin
          _zz_dequant_fp16_6_8 = 1'b0;
        end else begin
          _zz_dequant_fp16_6_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_6) begin
      _zz_dequant_fp16_6_9 = (|_zz_dequant_fp16_6_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_6) begin
        _zz_dequant_fp16_6_9 = (|(_zz_dequant_fp16_6_3 & _zz__zz_dequant_fp16_6_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_6) begin
          _zz_dequant_fp16_6_9 = 1'b0;
        end else begin
          _zz_dequant_fp16_6_9 = (|_zz_dequant_fp16_6_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_6) begin
      _zz_when_Fp16Ops_l499_18 = _zz_when_Fp16Ops_l473_6;
    end else begin
      if(when_Fp16Ops_l467_6) begin
        _zz_when_Fp16Ops_l499_18 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_6) begin
          _zz_when_Fp16Ops_l499_18 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_18 = 10'h0;
        end
      end
    end
  end

  assign _zz_dequant_fp16_6_10 = (_zz__zz_dequant_fp16_6_10 + _zz__zz_dequant_fp16_6_10_1);
  assign _zz_when_Fp16Ops_l499_19 = _zz_dequant_fp16_6_10[10];
  assign _zz_when_Fp16Ops_l499_20 = ($signed(_zz_when_Fp16Ops_l499_18) + $signed(_zz__zz_when_Fp16Ops_l499_20));
  assign _zz_dequant_fp16_6_11 = (_zz_when_Fp16Ops_l499_19 ? 10'h0 : _zz_dequant_fp16_6_10[9 : 0]);
  assign when_Fp16Ops_l496_6 = ((_zz_when_Fp16Ops_l496_18[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_18[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_6) begin
      _zz_dequant_fp16_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_6) begin
        _zz_dequant_fp16_6 = {{_zz_dequant_fp16_6_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_6) begin
          _zz_dequant_fp16_6 = {_zz_dequant_fp16_6_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499_6) begin
            _zz_dequant_fp16_6 = {{_zz_dequant_fp16_6_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_6) begin
              _zz_dequant_fp16_6 = {{_zz_dequant_fp16_6_1,5'h0},_zz_dequant_fp16_6_11};
            end else begin
              if(when_Fp16Ops_l501_6) begin
                _zz_dequant_fp16_6 = {{_zz_dequant_fp16_6_1,_zz__zz_dequant_fp16_6},_zz_dequant_fp16_6_11};
              end else begin
                _zz_dequant_fp16_6 = {_zz_dequant_fp16_6_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_6 = ((_zz_when_Fp16Ops_l496_18[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_18[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_6 = (_zz_when_Fp16Ops_l496_18[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_6 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_20));
  assign when_Fp16Ops_l500_6 = ($signed(_zz_when_Fp16Ops_l499_20) == $signed(10'h0));
  assign when_Fp16Ops_l501_6 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_20));
  assign dequant_fp16_6 = _zz_dequant_fp16_6;
  assign _zz_when_Fp16Ops_l230_36 = accum_int_7[31];
  assign _zz_when_Fp16Ops_l159_21 = (_zz_when_Fp16Ops_l230_36 ? _zz__zz_when_Fp16Ops_l159_21 : accum_int_7);
  assign when_Fp16Ops_l139_7 = ($signed(accum_int_7) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l139_7) begin
      _zz_when_Fp16Ops_l230_35 = 16'h0;
    end else begin
      if(when_Fp16Ops_l165_7) begin
        _zz_when_Fp16Ops_l230_35 = {{_zz_when_Fp16Ops_l230_36,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l168_7) begin
          _zz_when_Fp16Ops_l230_35 = {_zz_when_Fp16Ops_l230_36,15'h0};
        end else begin
          _zz_when_Fp16Ops_l230_35 = {{_zz_when_Fp16Ops_l230_36,_zz_when_Fp16Ops_l165_47[4 : 0]},_zz_when_Fp16Ops_l230_37};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_154 = _zz_when_Fp16Ops_l159_21[31 : 16];
  assign _zz_when_Fp16Ops_l165_42 = (_zz_when_Fp16Ops_l90_154 == 16'h0);
  assign _zz_when_Fp16Ops_l90_155 = (_zz_when_Fp16Ops_l165_42 ? _zz_when_Fp16Ops_l159_21[15 : 0] : _zz_when_Fp16Ops_l90_154);
  assign _zz_when_Fp16Ops_l90_156 = _zz_when_Fp16Ops_l90_155[15 : 8];
  assign _zz_when_Fp16Ops_l90_157 = (_zz_when_Fp16Ops_l90_156 == 8'h0);
  assign _zz_when_Fp16Ops_l90_158 = (_zz_when_Fp16Ops_l90_157 ? _zz_when_Fp16Ops_l90_155[7 : 0] : _zz_when_Fp16Ops_l90_156);
  assign _zz_when_Fp16Ops_l90_159 = _zz_when_Fp16Ops_l90_158[7 : 4];
  assign _zz_when_Fp16Ops_l90_160 = (_zz_when_Fp16Ops_l90_159 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_161 = (_zz_when_Fp16Ops_l90_160 ? _zz_when_Fp16Ops_l90_158[3 : 0] : _zz_when_Fp16Ops_l90_159);
  assign when_Fp16Ops_l90_21 = _zz_when_Fp16Ops_l90_161[3];
  always @(*) begin
    if(when_Fp16Ops_l90_21) begin
      _zz_when_Fp16Ops_l165_43 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_21) begin
        _zz_when_Fp16Ops_l165_43 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_21) begin
          _zz_when_Fp16Ops_l165_43 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_21) begin
            _zz_when_Fp16Ops_l165_43 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l165_43 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_21 = _zz_when_Fp16Ops_l90_161[2];
  assign when_Fp16Ops_l94_21 = _zz_when_Fp16Ops_l90_161[1];
  assign when_Fp16Ops_l96_21 = _zz_when_Fp16Ops_l90_161[0];
  assign _zz_when_Fp16Ops_l165_44 = (_zz_when_Fp16Ops_l90_160 ? _zz__zz_when_Fp16Ops_l165_44 : _zz__zz_when_Fp16Ops_l165_44_2);
  assign _zz_when_Fp16Ops_l165_45 = (_zz_when_Fp16Ops_l90_157 ? _zz__zz_when_Fp16Ops_l165_45 : _zz__zz_when_Fp16Ops_l165_45_2);
  assign _zz_when_Fp16Ops_l165_46 = (_zz_when_Fp16Ops_l165_42 ? _zz__zz_when_Fp16Ops_l165_46 : _zz__zz_when_Fp16Ops_l165_46_2);
  assign _zz_when_Fp16Ops_l159_22 = (_zz_when_Fp16Ops_l159_21 <<< _zz_when_Fp16Ops_l165_46);
  assign _zz_when_Fp16Ops_l159_23 = (_zz__zz_when_Fp16Ops_l159_23 + _zz__zz_when_Fp16Ops_l159_23_2);
  assign when_Fp16Ops_l159_7 = _zz_when_Fp16Ops_l159_23[10];
  assign _zz_when_Fp16Ops_l165_47 = (_zz__zz_when_Fp16Ops_l165_47 + _zz__zz_when_Fp16Ops_l165_47_2);
  always @(*) begin
    if(when_Fp16Ops_l159_7) begin
      _zz_when_Fp16Ops_l230_37 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l230_37 = _zz_when_Fp16Ops_l159_23[9 : 0];
    end
  end

  assign when_Fp16Ops_l165_7 = (7'h1f <= _zz_when_Fp16Ops_l165_47);
  assign when_Fp16Ops_l168_7 = (_zz_when_Fp16Ops_l165_47 == 7'h0);
  assign _zz_when_Fp16Ops_l546_71 = _zz_when_Fp16Ops_l230_35[15];
  assign _zz_when_Fp16Ops_l230_38 = _zz_when_Fp16Ops_l230_35[14 : 10];
  assign _zz_when_Fp16Ops_l231_14 = _zz_when_Fp16Ops_l230_35[9 : 0];
  assign when_Fp16Ops_l230_14 = (_zz_when_Fp16Ops_l230_38 == 5'h0);
  assign when_Fp16Ops_l231_14 = (_zz_when_Fp16Ops_l231_14 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_14) begin
      if(when_Fp16Ops_l231_14) begin
        _zz_when_Fp16Ops_l546_70 = {_zz_when_Fp16Ops_l546_71,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_70 = {{_zz_when_Fp16Ops_l546_71,_zz__zz_when_Fp16Ops_l546_70},{_zz__zz_when_Fp16Ops_l546_70_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_14) begin
        _zz_when_Fp16Ops_l546_70 = {{{_zz_when_Fp16Ops_l546_71,8'hff},_zz_when_Fp16Ops_l231_14},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_70 = {{{_zz_when_Fp16Ops_l546_71,_zz__zz_when_Fp16Ops_l546_70_4},_zz_when_Fp16Ops_l231_14},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_162 = {6'd0, _zz_when_Fp16Ops_l231_14};
  assign _zz_when_Fp16Ops_l90_163 = _zz_when_Fp16Ops_l90_162[15 : 8];
  assign _zz_when_Fp16Ops_l90_164 = (_zz_when_Fp16Ops_l90_163 == 8'h0);
  assign _zz_when_Fp16Ops_l90_165 = (_zz_when_Fp16Ops_l90_164 ? _zz_when_Fp16Ops_l90_162[7 : 0] : _zz_when_Fp16Ops_l90_163);
  assign _zz_when_Fp16Ops_l90_166 = _zz_when_Fp16Ops_l90_165[7 : 4];
  assign _zz_when_Fp16Ops_l90_167 = (_zz_when_Fp16Ops_l90_166 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_168 = (_zz_when_Fp16Ops_l90_167 ? _zz_when_Fp16Ops_l90_165[3 : 0] : _zz_when_Fp16Ops_l90_166);
  assign when_Fp16Ops_l90_22 = _zz_when_Fp16Ops_l90_168[3];
  always @(*) begin
    if(when_Fp16Ops_l90_22) begin
      _zz_when_Fp16Ops_l546_72 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_22) begin
        _zz_when_Fp16Ops_l546_72 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_22) begin
          _zz_when_Fp16Ops_l546_72 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_22) begin
            _zz_when_Fp16Ops_l546_72 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_72 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_22 = _zz_when_Fp16Ops_l90_168[2];
  assign when_Fp16Ops_l94_22 = _zz_when_Fp16Ops_l90_168[1];
  assign when_Fp16Ops_l96_22 = _zz_when_Fp16Ops_l90_168[0];
  assign _zz_when_Fp16Ops_l546_73 = (_zz_when_Fp16Ops_l90_167 ? _zz__zz_when_Fp16Ops_l546_73 : _zz__zz_when_Fp16Ops_l546_73_2);
  assign _zz_when_Fp16Ops_l546_74 = (_zz__zz_when_Fp16Ops_l546_74 + 5'h01);
  assign when_Fp16Ops_l243_14 = (_zz_when_Fp16Ops_l230_38 == 5'h1f);
  assign _zz_when_Fp16Ops_l546_76 = scale_regs_7[15];
  assign _zz_when_Fp16Ops_l230_39 = scale_regs_7[14 : 10];
  assign _zz_when_Fp16Ops_l231_15 = scale_regs_7[9 : 0];
  assign when_Fp16Ops_l230_15 = (_zz_when_Fp16Ops_l230_39 == 5'h0);
  assign when_Fp16Ops_l231_15 = (_zz_when_Fp16Ops_l231_15 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_15) begin
      if(when_Fp16Ops_l231_15) begin
        _zz_when_Fp16Ops_l546_75 = {_zz_when_Fp16Ops_l546_76,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_75 = {{_zz_when_Fp16Ops_l546_76,_zz__zz_when_Fp16Ops_l546_75},{_zz__zz_when_Fp16Ops_l546_75_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_15) begin
        _zz_when_Fp16Ops_l546_75 = {{{_zz_when_Fp16Ops_l546_76,8'hff},_zz_when_Fp16Ops_l231_15},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_75 = {{{_zz_when_Fp16Ops_l546_76,_zz__zz_when_Fp16Ops_l546_75_4},_zz_when_Fp16Ops_l231_15},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_169 = {6'd0, _zz_when_Fp16Ops_l231_15};
  assign _zz_when_Fp16Ops_l90_170 = _zz_when_Fp16Ops_l90_169[15 : 8];
  assign _zz_when_Fp16Ops_l90_171 = (_zz_when_Fp16Ops_l90_170 == 8'h0);
  assign _zz_when_Fp16Ops_l90_172 = (_zz_when_Fp16Ops_l90_171 ? _zz_when_Fp16Ops_l90_169[7 : 0] : _zz_when_Fp16Ops_l90_170);
  assign _zz_when_Fp16Ops_l90_173 = _zz_when_Fp16Ops_l90_172[7 : 4];
  assign _zz_when_Fp16Ops_l90_174 = (_zz_when_Fp16Ops_l90_173 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_175 = (_zz_when_Fp16Ops_l90_174 ? _zz_when_Fp16Ops_l90_172[3 : 0] : _zz_when_Fp16Ops_l90_173);
  assign when_Fp16Ops_l90_23 = _zz_when_Fp16Ops_l90_175[3];
  always @(*) begin
    if(when_Fp16Ops_l90_23) begin
      _zz_when_Fp16Ops_l546_77 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_23) begin
        _zz_when_Fp16Ops_l546_77 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_23) begin
          _zz_when_Fp16Ops_l546_77 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_23) begin
            _zz_when_Fp16Ops_l546_77 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_77 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_23 = _zz_when_Fp16Ops_l90_175[2];
  assign when_Fp16Ops_l94_23 = _zz_when_Fp16Ops_l90_175[1];
  assign when_Fp16Ops_l96_23 = _zz_when_Fp16Ops_l90_175[0];
  assign _zz_when_Fp16Ops_l546_78 = (_zz_when_Fp16Ops_l90_174 ? _zz__zz_when_Fp16Ops_l546_78 : _zz__zz_when_Fp16Ops_l546_78_2);
  assign _zz_when_Fp16Ops_l546_79 = (_zz__zz_when_Fp16Ops_l546_79 + 5'h01);
  assign when_Fp16Ops_l243_15 = (_zz_when_Fp16Ops_l230_39 == 5'h1f);
  assign _zz_when_Fp16Ops_l496_22 = (_zz_when_Fp16Ops_l546_70[31] ^ _zz_when_Fp16Ops_l546_75[31]);
  assign when_Fp16Ops_l546_7 = (((_zz_when_Fp16Ops_l546_70[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_70[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l546_75[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_75[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l546_7) begin
      _zz_when_Fp16Ops_l496_21 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l548_7) begin
        _zz_when_Fp16Ops_l496_21 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l550_7) begin
          _zz_when_Fp16Ops_l496_21 = {{_zz_when_Fp16Ops_l496_22,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l552_7) begin
            _zz_when_Fp16Ops_l496_21 = {_zz_when_Fp16Ops_l496_22,31'h0};
          end else begin
            if(when_Fp16Ops_l584_7) begin
              _zz_when_Fp16Ops_l496_21 = {{_zz_when_Fp16Ops_l496_22,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l586_7) begin
                _zz_when_Fp16Ops_l496_21 = {_zz_when_Fp16Ops_l496_22,31'h0};
              end else begin
                _zz_when_Fp16Ops_l496_21 = {{_zz_when_Fp16Ops_l496_22,_zz__zz_when_Fp16Ops_l496_21},_zz_when_Fp16Ops_l496_23};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l568_7 = ({1'b1,_zz_when_Fp16Ops_l546_70[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l546_75[22 : 0]});
  assign when_Fp16Ops_l568_7 = _zz_when_Fp16Ops_l568_7[47];
  always @(*) begin
    if(when_Fp16Ops_l568_7) begin
      _zz_when_Fp16Ops_l581_21 = _zz_when_Fp16Ops_l568_7[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l581_21 = _zz_when_Fp16Ops_l568_7[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l568_7) begin
      _zz_when_Fp16Ops_l581_22 = _zz_when_Fp16Ops_l568_7[23];
    end else begin
      _zz_when_Fp16Ops_l581_22 = _zz_when_Fp16Ops_l568_7[22];
    end
  end

  assign _zz_when_Fp16Ops_l581_23 = (_zz__zz_when_Fp16Ops_l581_23 + _zz__zz_when_Fp16Ops_l581_23_1);
  assign when_Fp16Ops_l581_7 = _zz_when_Fp16Ops_l581_23[23];
  assign _zz_when_Fp16Ops_l584_7 = ($signed(_zz__zz_when_Fp16Ops_l584_7_1) + $signed(_zz__zz_when_Fp16Ops_l584_7_13));
  always @(*) begin
    if(when_Fp16Ops_l581_7) begin
      _zz_when_Fp16Ops_l496_23 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l496_23 = _zz_when_Fp16Ops_l581_23[22 : 0];
    end
  end

  assign when_Fp16Ops_l584_7 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l584_7));
  assign when_Fp16Ops_l586_7 = ($signed(_zz_when_Fp16Ops_l584_7) <= $signed(10'h0));
  assign when_Fp16Ops_l548_7 = ((((_zz_when_Fp16Ops_l546_70[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_70[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l546_75[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l546_70[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l546_75[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_75[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l550_7 = (((_zz_when_Fp16Ops_l546_70[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_70[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l546_75[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_75[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l552_7 = ((_zz_when_Fp16Ops_l546_70[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l546_75[30 : 0] == 31'h0));
  assign _zz_dequant_fp16_7_1 = _zz_when_Fp16Ops_l496_21[31];
  assign _zz_dequant_fp16_7_2 = {1'b1,_zz_when_Fp16Ops_l496_21[22 : 0]};
  assign _zz_when_Fp16Ops_l473_7 = ($signed(_zz__zz_when_Fp16Ops_l473_7) - $signed(10'h070));
  assign when_Fp16Ops_l473_7 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_7));
  assign when_Fp16Ops_l461_7 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_7)) && ($signed(_zz_when_Fp16Ops_l473_7) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_7 = (($signed(_zz_when_Fp16Ops_l473_7) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_7)));
  assign _zz_dequant_fp16_7_3 = {8'h0,_zz_dequant_fp16_7_2};
  assign _zz_dequant_fp16_7_4 = (_zz__zz_dequant_fp16_7_4 - 5'h02);
  assign _zz_dequant_fp16_7_5 = (_zz_dequant_fp16_7_3 >>> _zz_dequant_fp16_7_4);
  always @(*) begin
    if(when_Fp16Ops_l461_7) begin
      _zz_dequant_fp16_7_6 = _zz_dequant_fp16_7_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_7) begin
        _zz_dequant_fp16_7_6 = _zz_dequant_fp16_7_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_7) begin
          _zz_dequant_fp16_7_6 = 10'h0;
        end else begin
          _zz_dequant_fp16_7_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_7) begin
      _zz_dequant_fp16_7_7 = _zz_dequant_fp16_7_2[12];
    end else begin
      if(when_Fp16Ops_l467_7) begin
        _zz_dequant_fp16_7_7 = _zz_dequant_fp16_7_5[1];
      end else begin
        if(when_Fp16Ops_l473_7) begin
          _zz_dequant_fp16_7_7 = 1'b0;
        end else begin
          _zz_dequant_fp16_7_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_7) begin
      _zz_dequant_fp16_7_8 = _zz_dequant_fp16_7_2[11];
    end else begin
      if(when_Fp16Ops_l467_7) begin
        _zz_dequant_fp16_7_8 = _zz_dequant_fp16_7_5[0];
      end else begin
        if(when_Fp16Ops_l473_7) begin
          _zz_dequant_fp16_7_8 = 1'b0;
        end else begin
          _zz_dequant_fp16_7_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_7) begin
      _zz_dequant_fp16_7_9 = (|_zz_dequant_fp16_7_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_7) begin
        _zz_dequant_fp16_7_9 = (|(_zz_dequant_fp16_7_3 & _zz__zz_dequant_fp16_7_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_7) begin
          _zz_dequant_fp16_7_9 = 1'b0;
        end else begin
          _zz_dequant_fp16_7_9 = (|_zz_dequant_fp16_7_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_7) begin
      _zz_when_Fp16Ops_l499_21 = _zz_when_Fp16Ops_l473_7;
    end else begin
      if(when_Fp16Ops_l467_7) begin
        _zz_when_Fp16Ops_l499_21 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_7) begin
          _zz_when_Fp16Ops_l499_21 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_21 = 10'h0;
        end
      end
    end
  end

  assign _zz_dequant_fp16_7_10 = (_zz__zz_dequant_fp16_7_10 + _zz__zz_dequant_fp16_7_10_1);
  assign _zz_when_Fp16Ops_l499_22 = _zz_dequant_fp16_7_10[10];
  assign _zz_when_Fp16Ops_l499_23 = ($signed(_zz_when_Fp16Ops_l499_21) + $signed(_zz__zz_when_Fp16Ops_l499_23));
  assign _zz_dequant_fp16_7_11 = (_zz_when_Fp16Ops_l499_22 ? 10'h0 : _zz_dequant_fp16_7_10[9 : 0]);
  assign when_Fp16Ops_l496_7 = ((_zz_when_Fp16Ops_l496_21[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_21[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_7) begin
      _zz_dequant_fp16_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_7) begin
        _zz_dequant_fp16_7 = {{_zz_dequant_fp16_7_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_7) begin
          _zz_dequant_fp16_7 = {_zz_dequant_fp16_7_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499_7) begin
            _zz_dequant_fp16_7 = {{_zz_dequant_fp16_7_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_7) begin
              _zz_dequant_fp16_7 = {{_zz_dequant_fp16_7_1,5'h0},_zz_dequant_fp16_7_11};
            end else begin
              if(when_Fp16Ops_l501_7) begin
                _zz_dequant_fp16_7 = {{_zz_dequant_fp16_7_1,_zz__zz_dequant_fp16_7},_zz_dequant_fp16_7_11};
              end else begin
                _zz_dequant_fp16_7 = {_zz_dequant_fp16_7_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_7 = ((_zz_when_Fp16Ops_l496_21[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_21[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_7 = (_zz_when_Fp16Ops_l496_21[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_7 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_23));
  assign when_Fp16Ops_l500_7 = ($signed(_zz_when_Fp16Ops_l499_23) == $signed(10'h0));
  assign when_Fp16Ops_l501_7 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_23));
  assign dequant_fp16_7 = _zz_dequant_fp16_7;
  assign when_MacArrayV2_l191 = (! io_accum);
  assign when_MacArrayV2_l210 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_0 = io_weights[15 : 0];
  assign when_MacArrayV2_l212 = (! activeBuf);
  assign _zz_1 = ({7'd0,1'b1} <<< rowCnt);
  assign _zz_2 = _zz_1[0];
  assign _zz_3 = _zz_1[1];
  assign _zz_4 = _zz_1[2];
  assign _zz_5 = _zz_1[3];
  assign _zz_6 = _zz_1[4];
  assign _zz_7 = _zz_1[5];
  assign _zz_8 = _zz_1[6];
  assign _zz_9 = _zz_1[7];
  assign _zz_10 = ({7'd0,1'b1} <<< rowCnt);
  assign _zz_11 = _zz_10[0];
  assign _zz_12 = _zz_10[1];
  assign _zz_13 = _zz_10[2];
  assign _zz_14 = _zz_10[3];
  assign _zz_15 = _zz_10[4];
  assign _zz_16 = _zz_10[5];
  assign _zz_17 = _zz_10[6];
  assign _zz_18 = _zz_10[7];
  assign _zz_pe_weight_int_0_0 = {{4{_zz__zz_pe_weight_int_0_0[3]}}, _zz__zz_pe_weight_int_0_0};
  assign when_MacArrayV2_l219 = (! activeBuf);
  assign _zz_19 = ({7'd0,1'b1} <<< rowCnt);
  assign _zz_20 = _zz_19[0];
  assign _zz_21 = _zz_19[1];
  assign _zz_22 = _zz_19[2];
  assign _zz_23 = _zz_19[3];
  assign _zz_24 = _zz_19[4];
  assign _zz_25 = _zz_19[5];
  assign _zz_26 = _zz_19[6];
  assign _zz_27 = _zz_19[7];
  assign _zz_28 = ({7'd0,1'b1} <<< rowCnt);
  assign _zz_29 = _zz_28[0];
  assign _zz_30 = _zz_28[1];
  assign _zz_31 = _zz_28[2];
  assign _zz_32 = _zz_28[3];
  assign _zz_33 = _zz_28[4];
  assign _zz_34 = _zz_28[5];
  assign _zz_35 = _zz_28[6];
  assign _zz_36 = _zz_28[7];
  assign when_MacArrayV2_l210_1 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_1 = io_weights[31 : 16];
  assign when_MacArrayV2_l212_1 = (! activeBuf);
  assign _zz_pe_weight_int_0_1 = {{4{_zz__zz_pe_weight_int_0_1[3]}}, _zz__zz_pe_weight_int_0_1};
  assign when_MacArrayV2_l219_1 = (! activeBuf);
  assign when_MacArrayV2_l210_2 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_2 = io_weights[47 : 32];
  assign when_MacArrayV2_l212_2 = (! activeBuf);
  assign _zz_pe_weight_int_0_2 = {{4{_zz__zz_pe_weight_int_0_2[3]}}, _zz__zz_pe_weight_int_0_2};
  assign when_MacArrayV2_l219_2 = (! activeBuf);
  assign when_MacArrayV2_l210_3 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_3 = io_weights[63 : 48];
  assign when_MacArrayV2_l212_3 = (! activeBuf);
  assign _zz_pe_weight_int_0_3 = {{4{_zz__zz_pe_weight_int_0_3[3]}}, _zz__zz_pe_weight_int_0_3};
  assign when_MacArrayV2_l219_3 = (! activeBuf);
  assign when_MacArrayV2_l210_4 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_4 = io_weights[79 : 64];
  assign when_MacArrayV2_l212_4 = (! activeBuf);
  assign _zz_pe_weight_int_0_4 = {{4{_zz__zz_pe_weight_int_0_4[3]}}, _zz__zz_pe_weight_int_0_4};
  assign when_MacArrayV2_l219_4 = (! activeBuf);
  assign when_MacArrayV2_l210_5 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_5 = io_weights[95 : 80];
  assign when_MacArrayV2_l212_5 = (! activeBuf);
  assign _zz_pe_weight_int_0_5 = {{4{_zz__zz_pe_weight_int_0_5[3]}}, _zz__zz_pe_weight_int_0_5};
  assign when_MacArrayV2_l219_5 = (! activeBuf);
  assign when_MacArrayV2_l210_6 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_6 = io_weights[111 : 96];
  assign when_MacArrayV2_l212_6 = (! activeBuf);
  assign _zz_pe_weight_int_0_6 = {{4{_zz__zz_pe_weight_int_0_6[3]}}, _zz__zz_pe_weight_int_0_6};
  assign when_MacArrayV2_l219_6 = (! activeBuf);
  assign when_MacArrayV2_l210_7 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_7 = io_weights[127 : 112];
  assign when_MacArrayV2_l212_7 = (! activeBuf);
  assign _zz_pe_weight_int_0_7 = {{4{_zz__zz_pe_weight_int_0_7[3]}}, _zz__zz_pe_weight_int_0_7};
  assign when_MacArrayV2_l219_7 = (! activeBuf);
  assign when_MacArrayV2_l227 = (rowCnt == 3'b111);
  assign when_MacArrayV2_l241 = (io_weightWr && io_weightWrToShadow);
  assign when_MacArrayV2_l243 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_0_1 = io_weights[15 : 0];
  assign when_MacArrayV2_l245 = (! activeBuf);
  assign _zz_37 = ({7'd0,1'b1} <<< io_weightWrRow);
  assign _zz_38 = _zz_37[0];
  assign _zz_39 = _zz_37[1];
  assign _zz_40 = _zz_37[2];
  assign _zz_41 = _zz_37[3];
  assign _zz_42 = _zz_37[4];
  assign _zz_43 = _zz_37[5];
  assign _zz_44 = _zz_37[6];
  assign _zz_45 = _zz_37[7];
  assign _zz_46 = ({7'd0,1'b1} <<< io_weightWrRow);
  assign _zz_47 = _zz_46[0];
  assign _zz_48 = _zz_46[1];
  assign _zz_49 = _zz_46[2];
  assign _zz_50 = _zz_46[3];
  assign _zz_51 = _zz_46[4];
  assign _zz_52 = _zz_46[5];
  assign _zz_53 = _zz_46[6];
  assign _zz_54 = _zz_46[7];
  assign _zz_pe_weight_int_0_0_1 = {{4{_zz__zz_pe_weight_int_0_0_1[3]}}, _zz__zz_pe_weight_int_0_0_1};
  assign when_MacArrayV2_l252 = (! activeBuf);
  assign _zz_55 = ({7'd0,1'b1} <<< io_weightWrRow);
  assign _zz_56 = _zz_55[0];
  assign _zz_57 = _zz_55[1];
  assign _zz_58 = _zz_55[2];
  assign _zz_59 = _zz_55[3];
  assign _zz_60 = _zz_55[4];
  assign _zz_61 = _zz_55[5];
  assign _zz_62 = _zz_55[6];
  assign _zz_63 = _zz_55[7];
  assign _zz_64 = ({7'd0,1'b1} <<< io_weightWrRow);
  assign _zz_65 = _zz_64[0];
  assign _zz_66 = _zz_64[1];
  assign _zz_67 = _zz_64[2];
  assign _zz_68 = _zz_64[3];
  assign _zz_69 = _zz_64[4];
  assign _zz_70 = _zz_64[5];
  assign _zz_71 = _zz_64[6];
  assign _zz_72 = _zz_64[7];
  assign when_MacArrayV2_l243_1 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_1_1 = io_weights[31 : 16];
  assign when_MacArrayV2_l245_1 = (! activeBuf);
  assign _zz_pe_weight_int_0_1_1 = {{4{_zz__zz_pe_weight_int_0_1_1[3]}}, _zz__zz_pe_weight_int_0_1_1};
  assign when_MacArrayV2_l252_1 = (! activeBuf);
  assign when_MacArrayV2_l243_2 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_2_1 = io_weights[47 : 32];
  assign when_MacArrayV2_l245_2 = (! activeBuf);
  assign _zz_pe_weight_int_0_2_1 = {{4{_zz__zz_pe_weight_int_0_2_1[3]}}, _zz__zz_pe_weight_int_0_2_1};
  assign when_MacArrayV2_l252_2 = (! activeBuf);
  assign when_MacArrayV2_l243_3 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_3_1 = io_weights[63 : 48];
  assign when_MacArrayV2_l245_3 = (! activeBuf);
  assign _zz_pe_weight_int_0_3_1 = {{4{_zz__zz_pe_weight_int_0_3_1[3]}}, _zz__zz_pe_weight_int_0_3_1};
  assign when_MacArrayV2_l252_3 = (! activeBuf);
  assign when_MacArrayV2_l243_4 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_4_1 = io_weights[79 : 64];
  assign when_MacArrayV2_l245_4 = (! activeBuf);
  assign _zz_pe_weight_int_0_4_1 = {{4{_zz__zz_pe_weight_int_0_4_1[3]}}, _zz__zz_pe_weight_int_0_4_1};
  assign when_MacArrayV2_l252_4 = (! activeBuf);
  assign when_MacArrayV2_l243_5 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_5_1 = io_weights[95 : 80];
  assign when_MacArrayV2_l245_5 = (! activeBuf);
  assign _zz_pe_weight_int_0_5_1 = {{4{_zz__zz_pe_weight_int_0_5_1[3]}}, _zz__zz_pe_weight_int_0_5_1};
  assign when_MacArrayV2_l252_5 = (! activeBuf);
  assign when_MacArrayV2_l243_6 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_6_1 = io_weights[111 : 96];
  assign when_MacArrayV2_l245_6 = (! activeBuf);
  assign _zz_pe_weight_int_0_6_1 = {{4{_zz__zz_pe_weight_int_0_6_1[3]}}, _zz__zz_pe_weight_int_0_6_1};
  assign when_MacArrayV2_l252_6 = (! activeBuf);
  assign when_MacArrayV2_l243_7 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_7_1 = io_weights[127 : 112];
  assign when_MacArrayV2_l245_7 = (! activeBuf);
  assign _zz_pe_weight_int_0_7_1 = {{4{_zz__zz_pe_weight_int_0_7_1[3]}}, _zz__zz_pe_weight_int_0_7_1};
  assign when_MacArrayV2_l252_7 = (! activeBuf);
  assign when_MacArrayV2_l264 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l230_40 = (activeBuf ? _zz__zz_when_Fp16Ops_l230_40 : _zz__zz_when_Fp16Ops_l230_40_1);
  assign _zz_when_Fp16Ops_l546_81 = _zz_when_Fp16Ops_l230_40[15];
  assign _zz_when_Fp16Ops_l230_41 = _zz_when_Fp16Ops_l230_40[14 : 10];
  assign _zz_when_Fp16Ops_l231_16 = _zz_when_Fp16Ops_l230_40[9 : 0];
  assign when_Fp16Ops_l230_16 = (_zz_when_Fp16Ops_l230_41 == 5'h0);
  assign when_Fp16Ops_l231_16 = (_zz_when_Fp16Ops_l231_16 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_16) begin
      if(when_Fp16Ops_l231_16) begin
        _zz_when_Fp16Ops_l546_80 = {_zz_when_Fp16Ops_l546_81,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_80 = {{_zz_when_Fp16Ops_l546_81,_zz__zz_when_Fp16Ops_l546_80},{_zz__zz_when_Fp16Ops_l546_80_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_16) begin
        _zz_when_Fp16Ops_l546_80 = {{{_zz_when_Fp16Ops_l546_81,8'hff},_zz_when_Fp16Ops_l231_16},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_80 = {{{_zz_when_Fp16Ops_l546_81,_zz__zz_when_Fp16Ops_l546_80_4},_zz_when_Fp16Ops_l231_16},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_176 = {6'd0, _zz_when_Fp16Ops_l231_16};
  assign _zz_when_Fp16Ops_l90_177 = _zz_when_Fp16Ops_l90_176[15 : 8];
  assign _zz_when_Fp16Ops_l90_178 = (_zz_when_Fp16Ops_l90_177 == 8'h0);
  assign _zz_when_Fp16Ops_l90_179 = (_zz_when_Fp16Ops_l90_178 ? _zz_when_Fp16Ops_l90_176[7 : 0] : _zz_when_Fp16Ops_l90_177);
  assign _zz_when_Fp16Ops_l90_180 = _zz_when_Fp16Ops_l90_179[7 : 4];
  assign _zz_when_Fp16Ops_l90_181 = (_zz_when_Fp16Ops_l90_180 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_182 = (_zz_when_Fp16Ops_l90_181 ? _zz_when_Fp16Ops_l90_179[3 : 0] : _zz_when_Fp16Ops_l90_180);
  assign when_Fp16Ops_l90_24 = _zz_when_Fp16Ops_l90_182[3];
  always @(*) begin
    if(when_Fp16Ops_l90_24) begin
      _zz_when_Fp16Ops_l546_82 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_24) begin
        _zz_when_Fp16Ops_l546_82 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_24) begin
          _zz_when_Fp16Ops_l546_82 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_24) begin
            _zz_when_Fp16Ops_l546_82 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_82 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_24 = _zz_when_Fp16Ops_l90_182[2];
  assign when_Fp16Ops_l94_24 = _zz_when_Fp16Ops_l90_182[1];
  assign when_Fp16Ops_l96_24 = _zz_when_Fp16Ops_l90_182[0];
  assign _zz_when_Fp16Ops_l546_83 = (_zz_when_Fp16Ops_l90_181 ? _zz__zz_when_Fp16Ops_l546_83 : _zz__zz_when_Fp16Ops_l546_83_2);
  assign _zz_when_Fp16Ops_l546_84 = (_zz__zz_when_Fp16Ops_l546_84 + 5'h01);
  assign when_Fp16Ops_l243_16 = (_zz_when_Fp16Ops_l230_41 == 5'h1f);
  assign _zz_when_Fp16Ops_l546_86 = act_fp16[15];
  assign _zz_when_Fp16Ops_l230_42 = act_fp16[14 : 10];
  assign _zz_when_Fp16Ops_l231_17 = act_fp16[9 : 0];
  assign when_Fp16Ops_l230_17 = (_zz_when_Fp16Ops_l230_42 == 5'h0);
  assign when_Fp16Ops_l231_17 = (_zz_when_Fp16Ops_l231_17 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_17) begin
      if(when_Fp16Ops_l231_17) begin
        _zz_when_Fp16Ops_l546_85 = {_zz_when_Fp16Ops_l546_86,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_85 = {{_zz_when_Fp16Ops_l546_86,_zz__zz_when_Fp16Ops_l546_85},{_zz__zz_when_Fp16Ops_l546_85_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_17) begin
        _zz_when_Fp16Ops_l546_85 = {{{_zz_when_Fp16Ops_l546_86,8'hff},_zz_when_Fp16Ops_l231_17},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_85 = {{{_zz_when_Fp16Ops_l546_86,_zz__zz_when_Fp16Ops_l546_85_4},_zz_when_Fp16Ops_l231_17},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_183 = {6'd0, _zz_when_Fp16Ops_l231_17};
  assign _zz_when_Fp16Ops_l90_184 = _zz_when_Fp16Ops_l90_183[15 : 8];
  assign _zz_when_Fp16Ops_l90_185 = (_zz_when_Fp16Ops_l90_184 == 8'h0);
  assign _zz_when_Fp16Ops_l90_186 = (_zz_when_Fp16Ops_l90_185 ? _zz_when_Fp16Ops_l90_183[7 : 0] : _zz_when_Fp16Ops_l90_184);
  assign _zz_when_Fp16Ops_l90_187 = _zz_when_Fp16Ops_l90_186[7 : 4];
  assign _zz_when_Fp16Ops_l90_188 = (_zz_when_Fp16Ops_l90_187 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_189 = (_zz_when_Fp16Ops_l90_188 ? _zz_when_Fp16Ops_l90_186[3 : 0] : _zz_when_Fp16Ops_l90_187);
  assign when_Fp16Ops_l90_25 = _zz_when_Fp16Ops_l90_189[3];
  always @(*) begin
    if(when_Fp16Ops_l90_25) begin
      _zz_when_Fp16Ops_l546_87 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_25) begin
        _zz_when_Fp16Ops_l546_87 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_25) begin
          _zz_when_Fp16Ops_l546_87 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_25) begin
            _zz_when_Fp16Ops_l546_87 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_87 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_25 = _zz_when_Fp16Ops_l90_189[2];
  assign when_Fp16Ops_l94_25 = _zz_when_Fp16Ops_l90_189[1];
  assign when_Fp16Ops_l96_25 = _zz_when_Fp16Ops_l90_189[0];
  assign _zz_when_Fp16Ops_l546_88 = (_zz_when_Fp16Ops_l90_188 ? _zz__zz_when_Fp16Ops_l546_88 : _zz__zz_when_Fp16Ops_l546_88_2);
  assign _zz_when_Fp16Ops_l546_89 = (_zz__zz_when_Fp16Ops_l546_89 + 5'h01);
  assign when_Fp16Ops_l243_17 = (_zz_when_Fp16Ops_l230_42 == 5'h1f);
  assign _zz_when_Fp16Ops_l496_25 = (_zz_when_Fp16Ops_l546_80[31] ^ _zz_when_Fp16Ops_l546_85[31]);
  assign when_Fp16Ops_l546_8 = (((_zz_when_Fp16Ops_l546_80[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_80[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l546_85[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_85[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l546_8) begin
      _zz_when_Fp16Ops_l496_24 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l548_8) begin
        _zz_when_Fp16Ops_l496_24 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l550_8) begin
          _zz_when_Fp16Ops_l496_24 = {{_zz_when_Fp16Ops_l496_25,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l552_8) begin
            _zz_when_Fp16Ops_l496_24 = {_zz_when_Fp16Ops_l496_25,31'h0};
          end else begin
            if(when_Fp16Ops_l584_8) begin
              _zz_when_Fp16Ops_l496_24 = {{_zz_when_Fp16Ops_l496_25,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l586_8) begin
                _zz_when_Fp16Ops_l496_24 = {_zz_when_Fp16Ops_l496_25,31'h0};
              end else begin
                _zz_when_Fp16Ops_l496_24 = {{_zz_when_Fp16Ops_l496_25,_zz__zz_when_Fp16Ops_l496_24},_zz_when_Fp16Ops_l496_26};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l568_8 = ({1'b1,_zz_when_Fp16Ops_l546_80[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l546_85[22 : 0]});
  assign when_Fp16Ops_l568_8 = _zz_when_Fp16Ops_l568_8[47];
  always @(*) begin
    if(when_Fp16Ops_l568_8) begin
      _zz_when_Fp16Ops_l581_24 = _zz_when_Fp16Ops_l568_8[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l581_24 = _zz_when_Fp16Ops_l568_8[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l568_8) begin
      _zz_when_Fp16Ops_l581_25 = _zz_when_Fp16Ops_l568_8[23];
    end else begin
      _zz_when_Fp16Ops_l581_25 = _zz_when_Fp16Ops_l568_8[22];
    end
  end

  assign _zz_when_Fp16Ops_l581_26 = (_zz__zz_when_Fp16Ops_l581_26 + _zz__zz_when_Fp16Ops_l581_26_1);
  assign when_Fp16Ops_l581_8 = _zz_when_Fp16Ops_l581_26[23];
  assign _zz_when_Fp16Ops_l584_8 = ($signed(_zz__zz_when_Fp16Ops_l584_8_1) + $signed(_zz__zz_when_Fp16Ops_l584_8_13));
  always @(*) begin
    if(when_Fp16Ops_l581_8) begin
      _zz_when_Fp16Ops_l496_26 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l496_26 = _zz_when_Fp16Ops_l581_26[22 : 0];
    end
  end

  assign when_Fp16Ops_l584_8 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l584_8));
  assign when_Fp16Ops_l586_8 = ($signed(_zz_when_Fp16Ops_l584_8) <= $signed(10'h0));
  assign when_Fp16Ops_l548_8 = ((((_zz_when_Fp16Ops_l546_80[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_80[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l546_85[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l546_80[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l546_85[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_85[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l550_8 = (((_zz_when_Fp16Ops_l546_80[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_80[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l546_85[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_85[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l552_8 = ((_zz_when_Fp16Ops_l546_80[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l546_85[30 : 0] == 31'h0));
  assign _zz_when_Fp16Ops_l230_44 = _zz_when_Fp16Ops_l496_24[31];
  assign _zz_when_Fp16Ops_l499_24 = {1'b1,_zz_when_Fp16Ops_l496_24[22 : 0]};
  assign _zz_when_Fp16Ops_l473_8 = ($signed(_zz__zz_when_Fp16Ops_l473_8) - $signed(10'h070));
  assign when_Fp16Ops_l473_8 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_8));
  assign when_Fp16Ops_l461_8 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_8)) && ($signed(_zz_when_Fp16Ops_l473_8) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_8 = (($signed(_zz_when_Fp16Ops_l473_8) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_8)));
  assign _zz_when_Fp16Ops_l499_25 = {8'h0,_zz_when_Fp16Ops_l499_24};
  assign _zz_when_Fp16Ops_l499_26 = (_zz__zz_when_Fp16Ops_l499_26 - 5'h02);
  assign _zz_when_Fp16Ops_l499_27 = (_zz_when_Fp16Ops_l499_25 >>> _zz_when_Fp16Ops_l499_26);
  always @(*) begin
    if(when_Fp16Ops_l461_8) begin
      _zz_when_Fp16Ops_l499_28 = _zz_when_Fp16Ops_l499_24[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_8) begin
        _zz_when_Fp16Ops_l499_28 = _zz_when_Fp16Ops_l499_27[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_8) begin
          _zz_when_Fp16Ops_l499_28 = 10'h0;
        end else begin
          _zz_when_Fp16Ops_l499_28 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_8) begin
      _zz_when_Fp16Ops_l499_29 = _zz_when_Fp16Ops_l499_24[12];
    end else begin
      if(when_Fp16Ops_l467_8) begin
        _zz_when_Fp16Ops_l499_29 = _zz_when_Fp16Ops_l499_27[1];
      end else begin
        if(when_Fp16Ops_l473_8) begin
          _zz_when_Fp16Ops_l499_29 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l499_29 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_8) begin
      _zz_when_Fp16Ops_l499_30 = _zz_when_Fp16Ops_l499_24[11];
    end else begin
      if(when_Fp16Ops_l467_8) begin
        _zz_when_Fp16Ops_l499_30 = _zz_when_Fp16Ops_l499_27[0];
      end else begin
        if(when_Fp16Ops_l473_8) begin
          _zz_when_Fp16Ops_l499_30 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l499_30 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_8) begin
      _zz_when_Fp16Ops_l499_31 = (|_zz_when_Fp16Ops_l499_24[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_8) begin
        _zz_when_Fp16Ops_l499_31 = (|(_zz_when_Fp16Ops_l499_25 & _zz__zz_when_Fp16Ops_l499_31[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_8) begin
          _zz_when_Fp16Ops_l499_31 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l499_31 = (|_zz_when_Fp16Ops_l499_24);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_8) begin
      _zz_when_Fp16Ops_l499_32 = _zz_when_Fp16Ops_l473_8;
    end else begin
      if(when_Fp16Ops_l467_8) begin
        _zz_when_Fp16Ops_l499_32 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_8) begin
          _zz_when_Fp16Ops_l499_32 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_32 = 10'h0;
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l499_33 = (_zz__zz_when_Fp16Ops_l499_33 + _zz__zz_when_Fp16Ops_l499_33_1);
  assign _zz_when_Fp16Ops_l499_34 = _zz_when_Fp16Ops_l499_33[10];
  assign _zz_when_Fp16Ops_l499_35 = ($signed(_zz_when_Fp16Ops_l499_32) + $signed(_zz__zz_when_Fp16Ops_l499_35));
  assign _zz_when_Fp16Ops_l230_45 = (_zz_when_Fp16Ops_l499_34 ? 10'h0 : _zz_when_Fp16Ops_l499_33[9 : 0]);
  assign when_Fp16Ops_l496_8 = ((_zz_when_Fp16Ops_l496_24[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_24[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_8) begin
      _zz_when_Fp16Ops_l230_43 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_8) begin
        _zz_when_Fp16Ops_l230_43 = {{_zz_when_Fp16Ops_l230_44,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_8) begin
          _zz_when_Fp16Ops_l230_43 = {_zz_when_Fp16Ops_l230_44,15'h0};
        end else begin
          if(when_Fp16Ops_l499_8) begin
            _zz_when_Fp16Ops_l230_43 = {{_zz_when_Fp16Ops_l230_44,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_8) begin
              _zz_when_Fp16Ops_l230_43 = {{_zz_when_Fp16Ops_l230_44,5'h0},_zz_when_Fp16Ops_l230_45};
            end else begin
              if(when_Fp16Ops_l501_8) begin
                _zz_when_Fp16Ops_l230_43 = {{_zz_when_Fp16Ops_l230_44,_zz__zz_when_Fp16Ops_l230_43},_zz_when_Fp16Ops_l230_45};
              end else begin
                _zz_when_Fp16Ops_l230_43 = {_zz_when_Fp16Ops_l230_44,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_8 = ((_zz_when_Fp16Ops_l496_24[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_24[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_8 = (_zz_when_Fp16Ops_l496_24[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_8 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_35));
  assign when_Fp16Ops_l500_8 = ($signed(_zz_when_Fp16Ops_l499_35) == $signed(10'h0));
  assign when_Fp16Ops_l501_8 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_35));
  assign _zz_when_Fp16Ops_l297_1 = _zz_when_Fp16Ops_l230_43[15];
  assign _zz_when_Fp16Ops_l230_46 = _zz_when_Fp16Ops_l230_43[14 : 10];
  assign _zz_when_Fp16Ops_l231_18 = _zz_when_Fp16Ops_l230_43[9 : 0];
  assign when_Fp16Ops_l230_18 = (_zz_when_Fp16Ops_l230_46 == 5'h0);
  assign when_Fp16Ops_l231_18 = (_zz_when_Fp16Ops_l231_18 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_18) begin
      if(when_Fp16Ops_l231_18) begin
        _zz_when_Fp16Ops_l297 = {_zz_when_Fp16Ops_l297_1,31'h0};
      end else begin
        _zz_when_Fp16Ops_l297 = {{_zz_when_Fp16Ops_l297_1,_zz__zz_when_Fp16Ops_l297},{_zz__zz_when_Fp16Ops_l297_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_18) begin
        _zz_when_Fp16Ops_l297 = {{{_zz_when_Fp16Ops_l297_1,8'hff},_zz_when_Fp16Ops_l231_18},13'h0};
      end else begin
        _zz_when_Fp16Ops_l297 = {{{_zz_when_Fp16Ops_l297_1,_zz__zz_when_Fp16Ops_l297_6},_zz_when_Fp16Ops_l231_18},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_190 = {6'd0, _zz_when_Fp16Ops_l231_18};
  assign _zz_when_Fp16Ops_l90_191 = _zz_when_Fp16Ops_l90_190[15 : 8];
  assign _zz_when_Fp16Ops_l90_192 = (_zz_when_Fp16Ops_l90_191 == 8'h0);
  assign _zz_when_Fp16Ops_l90_193 = (_zz_when_Fp16Ops_l90_192 ? _zz_when_Fp16Ops_l90_190[7 : 0] : _zz_when_Fp16Ops_l90_191);
  assign _zz_when_Fp16Ops_l90_194 = _zz_when_Fp16Ops_l90_193[7 : 4];
  assign _zz_when_Fp16Ops_l90_195 = (_zz_when_Fp16Ops_l90_194 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_196 = (_zz_when_Fp16Ops_l90_195 ? _zz_when_Fp16Ops_l90_193[3 : 0] : _zz_when_Fp16Ops_l90_194);
  assign when_Fp16Ops_l90_26 = _zz_when_Fp16Ops_l90_196[3];
  always @(*) begin
    if(when_Fp16Ops_l90_26) begin
      _zz_when_Fp16Ops_l297_2 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_26) begin
        _zz_when_Fp16Ops_l297_2 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_26) begin
          _zz_when_Fp16Ops_l297_2 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_26) begin
            _zz_when_Fp16Ops_l297_2 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l297_2 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_26 = _zz_when_Fp16Ops_l90_196[2];
  assign when_Fp16Ops_l94_26 = _zz_when_Fp16Ops_l90_196[1];
  assign when_Fp16Ops_l96_26 = _zz_when_Fp16Ops_l90_196[0];
  assign _zz_when_Fp16Ops_l297_3 = (_zz_when_Fp16Ops_l90_195 ? _zz__zz_when_Fp16Ops_l297_3 : _zz__zz_when_Fp16Ops_l297_3_2);
  assign _zz_when_Fp16Ops_l297_4 = (_zz__zz_when_Fp16Ops_l297_4 + 5'h01);
  assign when_Fp16Ops_l243_18 = (_zz_when_Fp16Ops_l230_46 == 5'h1f);
  assign _zz_when_Fp16Ops_l284 = accum_fp_0[31];
  assign _zz_when_Fp16Ops_l284_1 = _zz_when_Fp16Ops_l297[31];
  assign _zz_when_Fp16Ops_l323 = accum_fp_0[30 : 23];
  assign _zz_when_Fp16Ops_l323_1 = _zz_when_Fp16Ops_l297[30 : 23];
  assign when_Fp16Ops_l295 = (accum_fp_0[30 : 0] == 31'h0);
  assign when_Fp16Ops_l297 = (_zz_when_Fp16Ops_l297[30 : 0] == 31'h0);
  assign when_Fp16Ops_l289 = ((accum_fp_0[30 : 23] == 8'hff) && (accum_fp_0[22 : 0] == 23'h0));
  assign when_Fp16Ops_l291 = ((_zz_when_Fp16Ops_l297[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l297[22 : 0] == 23'h0));
  assign when_Fp16Ops_l280 = (((accum_fp_0[30 : 23] == 8'hff) && (accum_fp_0[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l297[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l297[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l280) begin
      _zz_accum_fp_0 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l283) begin
        if(when_Fp16Ops_l284) begin
          _zz_accum_fp_0 = 32'h7fc00000;
        end else begin
          _zz_accum_fp_0 = accum_fp_0;
        end
      end else begin
        if(when_Fp16Ops_l289) begin
          _zz_accum_fp_0 = accum_fp_0;
        end else begin
          if(when_Fp16Ops_l291) begin
            _zz_accum_fp_0 = _zz_when_Fp16Ops_l297;
          end else begin
            if(when_Fp16Ops_l293) begin
              _zz_accum_fp_0 = 32'h0;
            end else begin
              if(when_Fp16Ops_l295) begin
                _zz_accum_fp_0 = _zz_when_Fp16Ops_l297;
              end else begin
                if(when_Fp16Ops_l297) begin
                  _zz_accum_fp_0 = accum_fp_0;
                end else begin
                  if(when_Fp16Ops_l342) begin
                    _zz_accum_fp_0 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l395) begin
                      _zz_accum_fp_0 = {{_zz_when_Fp16Ops_l334_3,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l397) begin
                        _zz_accum_fp_0 = {_zz_when_Fp16Ops_l334_3,31'h0};
                      end else begin
                        _zz_accum_fp_0 = {{_zz_when_Fp16Ops_l334_3,_zz__zz_accum_fp_0},_zz_accum_fp_0_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l284 = (_zz_when_Fp16Ops_l284 != _zz_when_Fp16Ops_l284_1);
  assign _zz_when_Fp16Ops_l334 = {1'b1,accum_fp_0[22 : 0]};
  assign _zz_when_Fp16Ops_l334_1 = {1'b1,_zz_when_Fp16Ops_l297[22 : 0]};
  assign _zz_when_Fp16Ops_l334_2 = ((_zz_when_Fp16Ops_l323 < _zz_when_Fp16Ops_l323_1) || ((_zz_when_Fp16Ops_l323_1 == _zz_when_Fp16Ops_l323) && (_zz_when_Fp16Ops_l334 < _zz_when_Fp16Ops_l334_1)));
  assign _zz_when_Fp16Ops_l334_3 = (_zz_when_Fp16Ops_l334_2 ? _zz_when_Fp16Ops_l284_1 : _zz_when_Fp16Ops_l284);
  assign _zz_when_Fp16Ops_l323_2 = (_zz_when_Fp16Ops_l334_2 ? _zz_when_Fp16Ops_l323_1 : _zz_when_Fp16Ops_l323);
  assign _zz_when_Fp16Ops_l323_3 = (_zz_when_Fp16Ops_l323_2 - (_zz_when_Fp16Ops_l334_2 ? _zz_when_Fp16Ops_l323 : _zz_when_Fp16Ops_l323_1));
  assign _zz_when_Fp16Ops_l342 = {(_zz_when_Fp16Ops_l334_2 ? _zz_when_Fp16Ops_l334_1 : _zz_when_Fp16Ops_l334),2'b00};
  assign when_Fp16Ops_l323 = (8'h1a <= _zz_when_Fp16Ops_l323_3);
  always @(*) begin
    if(when_Fp16Ops_l323) begin
      _zz_when_Fp16Ops_l342_1 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l342_1 = ({(_zz_when_Fp16Ops_l334_2 ? _zz_when_Fp16Ops_l334 : _zz_when_Fp16Ops_l334_1),2'b00} >>> _zz_when_Fp16Ops_l323_3);
    end
  end

  assign when_Fp16Ops_l334 = (_zz_when_Fp16Ops_l334_3 != (_zz_when_Fp16Ops_l334_2 ? _zz_when_Fp16Ops_l284 : _zz_when_Fp16Ops_l284_1));
  always @(*) begin
    if(when_Fp16Ops_l334) begin
      _zz_when_Fp16Ops_l342_2 = (_zz__zz_when_Fp16Ops_l342_2 - _zz__zz_when_Fp16Ops_l342_2_1);
    end else begin
      _zz_when_Fp16Ops_l342_2 = (_zz__zz_when_Fp16Ops_l342_2_2 + _zz__zz_when_Fp16Ops_l342_2_3);
    end
  end

  assign when_Fp16Ops_l342 = (_zz_when_Fp16Ops_l342_2 == 27'h0);
  assign _zz_when_Fp16Ops_l372 = {21'd0, _zz_when_Fp16Ops_l342_2};
  assign _zz_when_Fp16Ops_l372_1 = _zz_when_Fp16Ops_l372[47 : 16];
  assign _zz_when_Fp16Ops_l372_2 = _zz_when_Fp16Ops_l372_1[31 : 16];
  assign _zz_when_Fp16Ops_l372_3 = (_zz_when_Fp16Ops_l372_2 == 16'h0);
  assign _zz_when_Fp16Ops_l90_197 = (_zz_when_Fp16Ops_l372_3 ? _zz_when_Fp16Ops_l372_1[15 : 0] : _zz_when_Fp16Ops_l372_2);
  assign _zz_when_Fp16Ops_l90_198 = _zz_when_Fp16Ops_l90_197[15 : 8];
  assign _zz_when_Fp16Ops_l90_199 = (_zz_when_Fp16Ops_l90_198 == 8'h0);
  assign _zz_when_Fp16Ops_l90_200 = (_zz_when_Fp16Ops_l90_199 ? _zz_when_Fp16Ops_l90_197[7 : 0] : _zz_when_Fp16Ops_l90_198);
  assign _zz_when_Fp16Ops_l90_201 = _zz_when_Fp16Ops_l90_200[7 : 4];
  assign _zz_when_Fp16Ops_l90_202 = (_zz_when_Fp16Ops_l90_201 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_203 = (_zz_when_Fp16Ops_l90_202 ? _zz_when_Fp16Ops_l90_200[3 : 0] : _zz_when_Fp16Ops_l90_201);
  assign when_Fp16Ops_l90_27 = _zz_when_Fp16Ops_l90_203[3];
  always @(*) begin
    if(when_Fp16Ops_l90_27) begin
      _zz_when_Fp16Ops_l372_4 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_27) begin
        _zz_when_Fp16Ops_l372_4 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_27) begin
          _zz_when_Fp16Ops_l372_4 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_27) begin
            _zz_when_Fp16Ops_l372_4 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_4 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_27 = _zz_when_Fp16Ops_l90_203[2];
  assign when_Fp16Ops_l94_27 = _zz_when_Fp16Ops_l90_203[1];
  assign when_Fp16Ops_l96_27 = _zz_when_Fp16Ops_l90_203[0];
  assign _zz_when_Fp16Ops_l372_5 = (_zz_when_Fp16Ops_l90_202 ? _zz__zz_when_Fp16Ops_l372_5 : _zz__zz_when_Fp16Ops_l372_5_2);
  assign _zz_when_Fp16Ops_l372_6 = (_zz_when_Fp16Ops_l90_199 ? _zz__zz_when_Fp16Ops_l372_6 : _zz__zz_when_Fp16Ops_l372_6_2);
  assign _zz_when_Fp16Ops_l90_204 = _zz_when_Fp16Ops_l372[15 : 0];
  assign _zz_when_Fp16Ops_l90_205 = _zz_when_Fp16Ops_l90_204[15 : 8];
  assign _zz_when_Fp16Ops_l372_7 = (_zz_when_Fp16Ops_l90_205 == 8'h0);
  assign _zz_when_Fp16Ops_l90_206 = (_zz_when_Fp16Ops_l372_7 ? _zz_when_Fp16Ops_l90_204[7 : 0] : _zz_when_Fp16Ops_l90_205);
  assign _zz_when_Fp16Ops_l90_207 = _zz_when_Fp16Ops_l90_206[7 : 4];
  assign _zz_when_Fp16Ops_l90_208 = (_zz_when_Fp16Ops_l90_207 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_209 = (_zz_when_Fp16Ops_l90_208 ? _zz_when_Fp16Ops_l90_206[3 : 0] : _zz_when_Fp16Ops_l90_207);
  assign when_Fp16Ops_l90_28 = _zz_when_Fp16Ops_l90_209[3];
  always @(*) begin
    if(when_Fp16Ops_l90_28) begin
      _zz_when_Fp16Ops_l372_8 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_28) begin
        _zz_when_Fp16Ops_l372_8 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_28) begin
          _zz_when_Fp16Ops_l372_8 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_28) begin
            _zz_when_Fp16Ops_l372_8 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_8 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_28 = _zz_when_Fp16Ops_l90_209[2];
  assign when_Fp16Ops_l94_28 = _zz_when_Fp16Ops_l90_209[1];
  assign when_Fp16Ops_l96_28 = _zz_when_Fp16Ops_l90_209[0];
  assign _zz_when_Fp16Ops_l372_9 = (_zz_when_Fp16Ops_l90_208 ? _zz__zz_when_Fp16Ops_l372_9 : _zz__zz_when_Fp16Ops_l372_9_2);
  assign _zz_when_Fp16Ops_l372_10 = (6'h2f - ((_zz_when_Fp16Ops_l372_1 == 32'h0) ? _zz__zz_when_Fp16Ops_l372_10 : (_zz_when_Fp16Ops_l372_3 ? _zz__zz_when_Fp16Ops_l372_10_6 : _zz__zz_when_Fp16Ops_l372_10_8)));
  assign when_Fp16Ops_l372 = (6'h19 < _zz_when_Fp16Ops_l372_10);
  always @(*) begin
    if(when_Fp16Ops_l372) begin
      _zz_when_Fp16Ops_l389 = (_zz_when_Fp16Ops_l342_2 >>> _zz__zz_when_Fp16Ops_l389);
    end else begin
      if(when_Fp16Ops_l374) begin
        _zz_when_Fp16Ops_l389 = (_zz_when_Fp16Ops_l342_2 <<< _zz__zz_when_Fp16Ops_l389_2);
      end else begin
        _zz_when_Fp16Ops_l389 = _zz_when_Fp16Ops_l342_2;
      end
    end
  end

  assign when_Fp16Ops_l374 = (_zz_when_Fp16Ops_l372_10 < 6'h19);
  assign _zz_when_Fp16Ops_l389_1 = (_zz__zz_when_Fp16Ops_l389_1_1 + _zz__zz_when_Fp16Ops_l389_1_3);
  assign when_Fp16Ops_l389 = _zz_when_Fp16Ops_l389_1[23];
  assign _zz_when_Fp16Ops_l395 = ($signed(_zz__zz_when_Fp16Ops_l395) + $signed(_zz__zz_when_Fp16Ops_l395_6));
  always @(*) begin
    if(when_Fp16Ops_l389) begin
      _zz_accum_fp_0_1 = 23'h0;
    end else begin
      _zz_accum_fp_0_1 = _zz_when_Fp16Ops_l389_1[22 : 0];
    end
  end

  assign when_Fp16Ops_l395 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l395));
  assign when_Fp16Ops_l397 = ($signed(_zz_when_Fp16Ops_l395) <= $signed(10'h0));
  assign when_Fp16Ops_l283 = (when_Fp16Ops_l289 && when_Fp16Ops_l291);
  assign when_Fp16Ops_l293 = (when_Fp16Ops_l295 && when_Fp16Ops_l297);
  assign when_MacArrayV2_l264_1 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l230_47 = (activeBuf ? _zz__zz_when_Fp16Ops_l230_47 : _zz__zz_when_Fp16Ops_l230_47_1);
  assign _zz_when_Fp16Ops_l546_91 = _zz_when_Fp16Ops_l230_47[15];
  assign _zz_when_Fp16Ops_l230_48 = _zz_when_Fp16Ops_l230_47[14 : 10];
  assign _zz_when_Fp16Ops_l231_19 = _zz_when_Fp16Ops_l230_47[9 : 0];
  assign when_Fp16Ops_l230_19 = (_zz_when_Fp16Ops_l230_48 == 5'h0);
  assign when_Fp16Ops_l231_19 = (_zz_when_Fp16Ops_l231_19 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_19) begin
      if(when_Fp16Ops_l231_19) begin
        _zz_when_Fp16Ops_l546_90 = {_zz_when_Fp16Ops_l546_91,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_90 = {{_zz_when_Fp16Ops_l546_91,_zz__zz_when_Fp16Ops_l546_90},{_zz__zz_when_Fp16Ops_l546_90_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_19) begin
        _zz_when_Fp16Ops_l546_90 = {{{_zz_when_Fp16Ops_l546_91,8'hff},_zz_when_Fp16Ops_l231_19},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_90 = {{{_zz_when_Fp16Ops_l546_91,_zz__zz_when_Fp16Ops_l546_90_4},_zz_when_Fp16Ops_l231_19},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_210 = {6'd0, _zz_when_Fp16Ops_l231_19};
  assign _zz_when_Fp16Ops_l90_211 = _zz_when_Fp16Ops_l90_210[15 : 8];
  assign _zz_when_Fp16Ops_l90_212 = (_zz_when_Fp16Ops_l90_211 == 8'h0);
  assign _zz_when_Fp16Ops_l90_213 = (_zz_when_Fp16Ops_l90_212 ? _zz_when_Fp16Ops_l90_210[7 : 0] : _zz_when_Fp16Ops_l90_211);
  assign _zz_when_Fp16Ops_l90_214 = _zz_when_Fp16Ops_l90_213[7 : 4];
  assign _zz_when_Fp16Ops_l90_215 = (_zz_when_Fp16Ops_l90_214 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_216 = (_zz_when_Fp16Ops_l90_215 ? _zz_when_Fp16Ops_l90_213[3 : 0] : _zz_when_Fp16Ops_l90_214);
  assign when_Fp16Ops_l90_29 = _zz_when_Fp16Ops_l90_216[3];
  always @(*) begin
    if(when_Fp16Ops_l90_29) begin
      _zz_when_Fp16Ops_l546_92 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_29) begin
        _zz_when_Fp16Ops_l546_92 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_29) begin
          _zz_when_Fp16Ops_l546_92 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_29) begin
            _zz_when_Fp16Ops_l546_92 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_92 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_29 = _zz_when_Fp16Ops_l90_216[2];
  assign when_Fp16Ops_l94_29 = _zz_when_Fp16Ops_l90_216[1];
  assign when_Fp16Ops_l96_29 = _zz_when_Fp16Ops_l90_216[0];
  assign _zz_when_Fp16Ops_l546_93 = (_zz_when_Fp16Ops_l90_215 ? _zz__zz_when_Fp16Ops_l546_93 : _zz__zz_when_Fp16Ops_l546_93_2);
  assign _zz_when_Fp16Ops_l546_94 = (_zz__zz_when_Fp16Ops_l546_94 + 5'h01);
  assign when_Fp16Ops_l243_19 = (_zz_when_Fp16Ops_l230_48 == 5'h1f);
  assign _zz_when_Fp16Ops_l546_96 = act_fp16[15];
  assign _zz_when_Fp16Ops_l230_49 = act_fp16[14 : 10];
  assign _zz_when_Fp16Ops_l231_20 = act_fp16[9 : 0];
  assign when_Fp16Ops_l230_20 = (_zz_when_Fp16Ops_l230_49 == 5'h0);
  assign when_Fp16Ops_l231_20 = (_zz_when_Fp16Ops_l231_20 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_20) begin
      if(when_Fp16Ops_l231_20) begin
        _zz_when_Fp16Ops_l546_95 = {_zz_when_Fp16Ops_l546_96,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_95 = {{_zz_when_Fp16Ops_l546_96,_zz__zz_when_Fp16Ops_l546_95},{_zz__zz_when_Fp16Ops_l546_95_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_20) begin
        _zz_when_Fp16Ops_l546_95 = {{{_zz_when_Fp16Ops_l546_96,8'hff},_zz_when_Fp16Ops_l231_20},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_95 = {{{_zz_when_Fp16Ops_l546_96,_zz__zz_when_Fp16Ops_l546_95_4},_zz_when_Fp16Ops_l231_20},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_217 = {6'd0, _zz_when_Fp16Ops_l231_20};
  assign _zz_when_Fp16Ops_l90_218 = _zz_when_Fp16Ops_l90_217[15 : 8];
  assign _zz_when_Fp16Ops_l90_219 = (_zz_when_Fp16Ops_l90_218 == 8'h0);
  assign _zz_when_Fp16Ops_l90_220 = (_zz_when_Fp16Ops_l90_219 ? _zz_when_Fp16Ops_l90_217[7 : 0] : _zz_when_Fp16Ops_l90_218);
  assign _zz_when_Fp16Ops_l90_221 = _zz_when_Fp16Ops_l90_220[7 : 4];
  assign _zz_when_Fp16Ops_l90_222 = (_zz_when_Fp16Ops_l90_221 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_223 = (_zz_when_Fp16Ops_l90_222 ? _zz_when_Fp16Ops_l90_220[3 : 0] : _zz_when_Fp16Ops_l90_221);
  assign when_Fp16Ops_l90_30 = _zz_when_Fp16Ops_l90_223[3];
  always @(*) begin
    if(when_Fp16Ops_l90_30) begin
      _zz_when_Fp16Ops_l546_97 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_30) begin
        _zz_when_Fp16Ops_l546_97 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_30) begin
          _zz_when_Fp16Ops_l546_97 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_30) begin
            _zz_when_Fp16Ops_l546_97 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_97 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_30 = _zz_when_Fp16Ops_l90_223[2];
  assign when_Fp16Ops_l94_30 = _zz_when_Fp16Ops_l90_223[1];
  assign when_Fp16Ops_l96_30 = _zz_when_Fp16Ops_l90_223[0];
  assign _zz_when_Fp16Ops_l546_98 = (_zz_when_Fp16Ops_l90_222 ? _zz__zz_when_Fp16Ops_l546_98 : _zz__zz_when_Fp16Ops_l546_98_2);
  assign _zz_when_Fp16Ops_l546_99 = (_zz__zz_when_Fp16Ops_l546_99 + 5'h01);
  assign when_Fp16Ops_l243_20 = (_zz_when_Fp16Ops_l230_49 == 5'h1f);
  assign _zz_when_Fp16Ops_l496_28 = (_zz_when_Fp16Ops_l546_90[31] ^ _zz_when_Fp16Ops_l546_95[31]);
  assign when_Fp16Ops_l546_9 = (((_zz_when_Fp16Ops_l546_90[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_90[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l546_95[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_95[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l546_9) begin
      _zz_when_Fp16Ops_l496_27 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l548_9) begin
        _zz_when_Fp16Ops_l496_27 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l550_9) begin
          _zz_when_Fp16Ops_l496_27 = {{_zz_when_Fp16Ops_l496_28,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l552_9) begin
            _zz_when_Fp16Ops_l496_27 = {_zz_when_Fp16Ops_l496_28,31'h0};
          end else begin
            if(when_Fp16Ops_l584_9) begin
              _zz_when_Fp16Ops_l496_27 = {{_zz_when_Fp16Ops_l496_28,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l586_9) begin
                _zz_when_Fp16Ops_l496_27 = {_zz_when_Fp16Ops_l496_28,31'h0};
              end else begin
                _zz_when_Fp16Ops_l496_27 = {{_zz_when_Fp16Ops_l496_28,_zz__zz_when_Fp16Ops_l496_27},_zz_when_Fp16Ops_l496_29};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l568_9 = ({1'b1,_zz_when_Fp16Ops_l546_90[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l546_95[22 : 0]});
  assign when_Fp16Ops_l568_9 = _zz_when_Fp16Ops_l568_9[47];
  always @(*) begin
    if(when_Fp16Ops_l568_9) begin
      _zz_when_Fp16Ops_l581_27 = _zz_when_Fp16Ops_l568_9[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l581_27 = _zz_when_Fp16Ops_l568_9[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l568_9) begin
      _zz_when_Fp16Ops_l581_28 = _zz_when_Fp16Ops_l568_9[23];
    end else begin
      _zz_when_Fp16Ops_l581_28 = _zz_when_Fp16Ops_l568_9[22];
    end
  end

  assign _zz_when_Fp16Ops_l581_29 = (_zz__zz_when_Fp16Ops_l581_29 + _zz__zz_when_Fp16Ops_l581_29_1);
  assign when_Fp16Ops_l581_9 = _zz_when_Fp16Ops_l581_29[23];
  assign _zz_when_Fp16Ops_l584_9 = ($signed(_zz__zz_when_Fp16Ops_l584_9_1) + $signed(_zz__zz_when_Fp16Ops_l584_9_13));
  always @(*) begin
    if(when_Fp16Ops_l581_9) begin
      _zz_when_Fp16Ops_l496_29 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l496_29 = _zz_when_Fp16Ops_l581_29[22 : 0];
    end
  end

  assign when_Fp16Ops_l584_9 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l584_9));
  assign when_Fp16Ops_l586_9 = ($signed(_zz_when_Fp16Ops_l584_9) <= $signed(10'h0));
  assign when_Fp16Ops_l548_9 = ((((_zz_when_Fp16Ops_l546_90[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_90[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l546_95[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l546_90[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l546_95[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_95[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l550_9 = (((_zz_when_Fp16Ops_l546_90[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_90[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l546_95[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_95[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l552_9 = ((_zz_when_Fp16Ops_l546_90[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l546_95[30 : 0] == 31'h0));
  assign _zz_when_Fp16Ops_l230_51 = _zz_when_Fp16Ops_l496_27[31];
  assign _zz_when_Fp16Ops_l499_36 = {1'b1,_zz_when_Fp16Ops_l496_27[22 : 0]};
  assign _zz_when_Fp16Ops_l473_9 = ($signed(_zz__zz_when_Fp16Ops_l473_9) - $signed(10'h070));
  assign when_Fp16Ops_l473_9 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_9));
  assign when_Fp16Ops_l461_9 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_9)) && ($signed(_zz_when_Fp16Ops_l473_9) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_9 = (($signed(_zz_when_Fp16Ops_l473_9) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_9)));
  assign _zz_when_Fp16Ops_l499_37 = {8'h0,_zz_when_Fp16Ops_l499_36};
  assign _zz_when_Fp16Ops_l499_38 = (_zz__zz_when_Fp16Ops_l499_38 - 5'h02);
  assign _zz_when_Fp16Ops_l499_39 = (_zz_when_Fp16Ops_l499_37 >>> _zz_when_Fp16Ops_l499_38);
  always @(*) begin
    if(when_Fp16Ops_l461_9) begin
      _zz_when_Fp16Ops_l499_40 = _zz_when_Fp16Ops_l499_36[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_9) begin
        _zz_when_Fp16Ops_l499_40 = _zz_when_Fp16Ops_l499_39[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_9) begin
          _zz_when_Fp16Ops_l499_40 = 10'h0;
        end else begin
          _zz_when_Fp16Ops_l499_40 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_9) begin
      _zz_when_Fp16Ops_l499_41 = _zz_when_Fp16Ops_l499_36[12];
    end else begin
      if(when_Fp16Ops_l467_9) begin
        _zz_when_Fp16Ops_l499_41 = _zz_when_Fp16Ops_l499_39[1];
      end else begin
        if(when_Fp16Ops_l473_9) begin
          _zz_when_Fp16Ops_l499_41 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l499_41 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_9) begin
      _zz_when_Fp16Ops_l499_42 = _zz_when_Fp16Ops_l499_36[11];
    end else begin
      if(when_Fp16Ops_l467_9) begin
        _zz_when_Fp16Ops_l499_42 = _zz_when_Fp16Ops_l499_39[0];
      end else begin
        if(when_Fp16Ops_l473_9) begin
          _zz_when_Fp16Ops_l499_42 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l499_42 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_9) begin
      _zz_when_Fp16Ops_l499_43 = (|_zz_when_Fp16Ops_l499_36[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_9) begin
        _zz_when_Fp16Ops_l499_43 = (|(_zz_when_Fp16Ops_l499_37 & _zz__zz_when_Fp16Ops_l499_43[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_9) begin
          _zz_when_Fp16Ops_l499_43 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l499_43 = (|_zz_when_Fp16Ops_l499_36);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_9) begin
      _zz_when_Fp16Ops_l499_44 = _zz_when_Fp16Ops_l473_9;
    end else begin
      if(when_Fp16Ops_l467_9) begin
        _zz_when_Fp16Ops_l499_44 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_9) begin
          _zz_when_Fp16Ops_l499_44 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_44 = 10'h0;
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l499_45 = (_zz__zz_when_Fp16Ops_l499_45 + _zz__zz_when_Fp16Ops_l499_45_1);
  assign _zz_when_Fp16Ops_l499_46 = _zz_when_Fp16Ops_l499_45[10];
  assign _zz_when_Fp16Ops_l499_47 = ($signed(_zz_when_Fp16Ops_l499_44) + $signed(_zz__zz_when_Fp16Ops_l499_47));
  assign _zz_when_Fp16Ops_l230_52 = (_zz_when_Fp16Ops_l499_46 ? 10'h0 : _zz_when_Fp16Ops_l499_45[9 : 0]);
  assign when_Fp16Ops_l496_9 = ((_zz_when_Fp16Ops_l496_27[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_27[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_9) begin
      _zz_when_Fp16Ops_l230_50 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_9) begin
        _zz_when_Fp16Ops_l230_50 = {{_zz_when_Fp16Ops_l230_51,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_9) begin
          _zz_when_Fp16Ops_l230_50 = {_zz_when_Fp16Ops_l230_51,15'h0};
        end else begin
          if(when_Fp16Ops_l499_9) begin
            _zz_when_Fp16Ops_l230_50 = {{_zz_when_Fp16Ops_l230_51,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_9) begin
              _zz_when_Fp16Ops_l230_50 = {{_zz_when_Fp16Ops_l230_51,5'h0},_zz_when_Fp16Ops_l230_52};
            end else begin
              if(when_Fp16Ops_l501_9) begin
                _zz_when_Fp16Ops_l230_50 = {{_zz_when_Fp16Ops_l230_51,_zz__zz_when_Fp16Ops_l230_50},_zz_when_Fp16Ops_l230_52};
              end else begin
                _zz_when_Fp16Ops_l230_50 = {_zz_when_Fp16Ops_l230_51,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_9 = ((_zz_when_Fp16Ops_l496_27[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_27[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_9 = (_zz_when_Fp16Ops_l496_27[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_9 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_47));
  assign when_Fp16Ops_l500_9 = ($signed(_zz_when_Fp16Ops_l499_47) == $signed(10'h0));
  assign when_Fp16Ops_l501_9 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_47));
  assign _zz_when_Fp16Ops_l297_6 = _zz_when_Fp16Ops_l230_50[15];
  assign _zz_when_Fp16Ops_l230_53 = _zz_when_Fp16Ops_l230_50[14 : 10];
  assign _zz_when_Fp16Ops_l231_21 = _zz_when_Fp16Ops_l230_50[9 : 0];
  assign when_Fp16Ops_l230_21 = (_zz_when_Fp16Ops_l230_53 == 5'h0);
  assign when_Fp16Ops_l231_21 = (_zz_when_Fp16Ops_l231_21 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_21) begin
      if(when_Fp16Ops_l231_21) begin
        _zz_when_Fp16Ops_l297_5 = {_zz_when_Fp16Ops_l297_6,31'h0};
      end else begin
        _zz_when_Fp16Ops_l297_5 = {{_zz_when_Fp16Ops_l297_6,_zz__zz_when_Fp16Ops_l297_5_1},{_zz__zz_when_Fp16Ops_l297_5_3[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_21) begin
        _zz_when_Fp16Ops_l297_5 = {{{_zz_when_Fp16Ops_l297_6,8'hff},_zz_when_Fp16Ops_l231_21},13'h0};
      end else begin
        _zz_when_Fp16Ops_l297_5 = {{{_zz_when_Fp16Ops_l297_6,_zz__zz_when_Fp16Ops_l297_5_5},_zz_when_Fp16Ops_l231_21},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_224 = {6'd0, _zz_when_Fp16Ops_l231_21};
  assign _zz_when_Fp16Ops_l90_225 = _zz_when_Fp16Ops_l90_224[15 : 8];
  assign _zz_when_Fp16Ops_l90_226 = (_zz_when_Fp16Ops_l90_225 == 8'h0);
  assign _zz_when_Fp16Ops_l90_227 = (_zz_when_Fp16Ops_l90_226 ? _zz_when_Fp16Ops_l90_224[7 : 0] : _zz_when_Fp16Ops_l90_225);
  assign _zz_when_Fp16Ops_l90_228 = _zz_when_Fp16Ops_l90_227[7 : 4];
  assign _zz_when_Fp16Ops_l90_229 = (_zz_when_Fp16Ops_l90_228 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_230 = (_zz_when_Fp16Ops_l90_229 ? _zz_when_Fp16Ops_l90_227[3 : 0] : _zz_when_Fp16Ops_l90_228);
  assign when_Fp16Ops_l90_31 = _zz_when_Fp16Ops_l90_230[3];
  always @(*) begin
    if(when_Fp16Ops_l90_31) begin
      _zz_when_Fp16Ops_l297_7 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_31) begin
        _zz_when_Fp16Ops_l297_7 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_31) begin
          _zz_when_Fp16Ops_l297_7 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_31) begin
            _zz_when_Fp16Ops_l297_7 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l297_7 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_31 = _zz_when_Fp16Ops_l90_230[2];
  assign when_Fp16Ops_l94_31 = _zz_when_Fp16Ops_l90_230[1];
  assign when_Fp16Ops_l96_31 = _zz_when_Fp16Ops_l90_230[0];
  assign _zz_when_Fp16Ops_l297_8 = (_zz_when_Fp16Ops_l90_229 ? _zz__zz_when_Fp16Ops_l297_8 : _zz__zz_when_Fp16Ops_l297_8_2);
  assign _zz_when_Fp16Ops_l297_9 = (_zz__zz_when_Fp16Ops_l297_9 + 5'h01);
  assign when_Fp16Ops_l243_21 = (_zz_when_Fp16Ops_l230_53 == 5'h1f);
  assign _zz_when_Fp16Ops_l284_2 = accum_fp_1[31];
  assign _zz_when_Fp16Ops_l284_3 = _zz_when_Fp16Ops_l297_5[31];
  assign _zz_when_Fp16Ops_l323_4 = accum_fp_1[30 : 23];
  assign _zz_when_Fp16Ops_l323_5 = _zz_when_Fp16Ops_l297_5[30 : 23];
  assign when_Fp16Ops_l295_1 = (accum_fp_1[30 : 0] == 31'h0);
  assign when_Fp16Ops_l297_1 = (_zz_when_Fp16Ops_l297_5[30 : 0] == 31'h0);
  assign when_Fp16Ops_l289_1 = ((accum_fp_1[30 : 23] == 8'hff) && (accum_fp_1[22 : 0] == 23'h0));
  assign when_Fp16Ops_l291_1 = ((_zz_when_Fp16Ops_l297_5[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l297_5[22 : 0] == 23'h0));
  assign when_Fp16Ops_l280_1 = (((accum_fp_1[30 : 23] == 8'hff) && (accum_fp_1[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l297_5[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l297_5[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l280_1) begin
      _zz_accum_fp_1 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l283_1) begin
        if(when_Fp16Ops_l284_1) begin
          _zz_accum_fp_1 = 32'h7fc00000;
        end else begin
          _zz_accum_fp_1 = accum_fp_1;
        end
      end else begin
        if(when_Fp16Ops_l289_1) begin
          _zz_accum_fp_1 = accum_fp_1;
        end else begin
          if(when_Fp16Ops_l291_1) begin
            _zz_accum_fp_1 = _zz_when_Fp16Ops_l297_5;
          end else begin
            if(when_Fp16Ops_l293_1) begin
              _zz_accum_fp_1 = 32'h0;
            end else begin
              if(when_Fp16Ops_l295_1) begin
                _zz_accum_fp_1 = _zz_when_Fp16Ops_l297_5;
              end else begin
                if(when_Fp16Ops_l297_1) begin
                  _zz_accum_fp_1 = accum_fp_1;
                end else begin
                  if(when_Fp16Ops_l342_1) begin
                    _zz_accum_fp_1 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l395_1) begin
                      _zz_accum_fp_1 = {{_zz_when_Fp16Ops_l334_7,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l397_1) begin
                        _zz_accum_fp_1 = {_zz_when_Fp16Ops_l334_7,31'h0};
                      end else begin
                        _zz_accum_fp_1 = {{_zz_when_Fp16Ops_l334_7,_zz__zz_accum_fp_1},_zz_accum_fp_1_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l284_1 = (_zz_when_Fp16Ops_l284_2 != _zz_when_Fp16Ops_l284_3);
  assign _zz_when_Fp16Ops_l334_4 = {1'b1,accum_fp_1[22 : 0]};
  assign _zz_when_Fp16Ops_l334_5 = {1'b1,_zz_when_Fp16Ops_l297_5[22 : 0]};
  assign _zz_when_Fp16Ops_l334_6 = ((_zz_when_Fp16Ops_l323_4 < _zz_when_Fp16Ops_l323_5) || ((_zz_when_Fp16Ops_l323_5 == _zz_when_Fp16Ops_l323_4) && (_zz_when_Fp16Ops_l334_4 < _zz_when_Fp16Ops_l334_5)));
  assign _zz_when_Fp16Ops_l334_7 = (_zz_when_Fp16Ops_l334_6 ? _zz_when_Fp16Ops_l284_3 : _zz_when_Fp16Ops_l284_2);
  assign _zz_when_Fp16Ops_l323_6 = (_zz_when_Fp16Ops_l334_6 ? _zz_when_Fp16Ops_l323_5 : _zz_when_Fp16Ops_l323_4);
  assign _zz_when_Fp16Ops_l323_7 = (_zz_when_Fp16Ops_l323_6 - (_zz_when_Fp16Ops_l334_6 ? _zz_when_Fp16Ops_l323_4 : _zz_when_Fp16Ops_l323_5));
  assign _zz_when_Fp16Ops_l342_3 = {(_zz_when_Fp16Ops_l334_6 ? _zz_when_Fp16Ops_l334_5 : _zz_when_Fp16Ops_l334_4),2'b00};
  assign when_Fp16Ops_l323_1 = (8'h1a <= _zz_when_Fp16Ops_l323_7);
  always @(*) begin
    if(when_Fp16Ops_l323_1) begin
      _zz_when_Fp16Ops_l342_4 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l342_4 = ({(_zz_when_Fp16Ops_l334_6 ? _zz_when_Fp16Ops_l334_4 : _zz_when_Fp16Ops_l334_5),2'b00} >>> _zz_when_Fp16Ops_l323_7);
    end
  end

  assign when_Fp16Ops_l334_1 = (_zz_when_Fp16Ops_l334_7 != (_zz_when_Fp16Ops_l334_6 ? _zz_when_Fp16Ops_l284_2 : _zz_when_Fp16Ops_l284_3));
  always @(*) begin
    if(when_Fp16Ops_l334_1) begin
      _zz_when_Fp16Ops_l342_5 = (_zz__zz_when_Fp16Ops_l342_5 - _zz__zz_when_Fp16Ops_l342_5_1);
    end else begin
      _zz_when_Fp16Ops_l342_5 = (_zz__zz_when_Fp16Ops_l342_5_2 + _zz__zz_when_Fp16Ops_l342_5_3);
    end
  end

  assign when_Fp16Ops_l342_1 = (_zz_when_Fp16Ops_l342_5 == 27'h0);
  assign _zz_when_Fp16Ops_l372_11 = {21'd0, _zz_when_Fp16Ops_l342_5};
  assign _zz_when_Fp16Ops_l372_12 = _zz_when_Fp16Ops_l372_11[47 : 16];
  assign _zz_when_Fp16Ops_l372_13 = _zz_when_Fp16Ops_l372_12[31 : 16];
  assign _zz_when_Fp16Ops_l372_14 = (_zz_when_Fp16Ops_l372_13 == 16'h0);
  assign _zz_when_Fp16Ops_l90_231 = (_zz_when_Fp16Ops_l372_14 ? _zz_when_Fp16Ops_l372_12[15 : 0] : _zz_when_Fp16Ops_l372_13);
  assign _zz_when_Fp16Ops_l90_232 = _zz_when_Fp16Ops_l90_231[15 : 8];
  assign _zz_when_Fp16Ops_l90_233 = (_zz_when_Fp16Ops_l90_232 == 8'h0);
  assign _zz_when_Fp16Ops_l90_234 = (_zz_when_Fp16Ops_l90_233 ? _zz_when_Fp16Ops_l90_231[7 : 0] : _zz_when_Fp16Ops_l90_232);
  assign _zz_when_Fp16Ops_l90_235 = _zz_when_Fp16Ops_l90_234[7 : 4];
  assign _zz_when_Fp16Ops_l90_236 = (_zz_when_Fp16Ops_l90_235 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_237 = (_zz_when_Fp16Ops_l90_236 ? _zz_when_Fp16Ops_l90_234[3 : 0] : _zz_when_Fp16Ops_l90_235);
  assign when_Fp16Ops_l90_32 = _zz_when_Fp16Ops_l90_237[3];
  always @(*) begin
    if(when_Fp16Ops_l90_32) begin
      _zz_when_Fp16Ops_l372_15 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_32) begin
        _zz_when_Fp16Ops_l372_15 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_32) begin
          _zz_when_Fp16Ops_l372_15 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_32) begin
            _zz_when_Fp16Ops_l372_15 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_15 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_32 = _zz_when_Fp16Ops_l90_237[2];
  assign when_Fp16Ops_l94_32 = _zz_when_Fp16Ops_l90_237[1];
  assign when_Fp16Ops_l96_32 = _zz_when_Fp16Ops_l90_237[0];
  assign _zz_when_Fp16Ops_l372_16 = (_zz_when_Fp16Ops_l90_236 ? _zz__zz_when_Fp16Ops_l372_16 : _zz__zz_when_Fp16Ops_l372_16_2);
  assign _zz_when_Fp16Ops_l372_17 = (_zz_when_Fp16Ops_l90_233 ? _zz__zz_when_Fp16Ops_l372_17 : _zz__zz_when_Fp16Ops_l372_17_2);
  assign _zz_when_Fp16Ops_l90_238 = _zz_when_Fp16Ops_l372_11[15 : 0];
  assign _zz_when_Fp16Ops_l90_239 = _zz_when_Fp16Ops_l90_238[15 : 8];
  assign _zz_when_Fp16Ops_l372_18 = (_zz_when_Fp16Ops_l90_239 == 8'h0);
  assign _zz_when_Fp16Ops_l90_240 = (_zz_when_Fp16Ops_l372_18 ? _zz_when_Fp16Ops_l90_238[7 : 0] : _zz_when_Fp16Ops_l90_239);
  assign _zz_when_Fp16Ops_l90_241 = _zz_when_Fp16Ops_l90_240[7 : 4];
  assign _zz_when_Fp16Ops_l90_242 = (_zz_when_Fp16Ops_l90_241 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_243 = (_zz_when_Fp16Ops_l90_242 ? _zz_when_Fp16Ops_l90_240[3 : 0] : _zz_when_Fp16Ops_l90_241);
  assign when_Fp16Ops_l90_33 = _zz_when_Fp16Ops_l90_243[3];
  always @(*) begin
    if(when_Fp16Ops_l90_33) begin
      _zz_when_Fp16Ops_l372_19 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_33) begin
        _zz_when_Fp16Ops_l372_19 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_33) begin
          _zz_when_Fp16Ops_l372_19 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_33) begin
            _zz_when_Fp16Ops_l372_19 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_19 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_33 = _zz_when_Fp16Ops_l90_243[2];
  assign when_Fp16Ops_l94_33 = _zz_when_Fp16Ops_l90_243[1];
  assign when_Fp16Ops_l96_33 = _zz_when_Fp16Ops_l90_243[0];
  assign _zz_when_Fp16Ops_l372_20 = (_zz_when_Fp16Ops_l90_242 ? _zz__zz_when_Fp16Ops_l372_20 : _zz__zz_when_Fp16Ops_l372_20_2);
  assign _zz_when_Fp16Ops_l372_21 = (6'h2f - ((_zz_when_Fp16Ops_l372_12 == 32'h0) ? _zz__zz_when_Fp16Ops_l372_21 : (_zz_when_Fp16Ops_l372_14 ? _zz__zz_when_Fp16Ops_l372_21_6 : _zz__zz_when_Fp16Ops_l372_21_8)));
  assign when_Fp16Ops_l372_1 = (6'h19 < _zz_when_Fp16Ops_l372_21);
  always @(*) begin
    if(when_Fp16Ops_l372_1) begin
      _zz_when_Fp16Ops_l389_2 = (_zz_when_Fp16Ops_l342_5 >>> _zz__zz_when_Fp16Ops_l389_2_1);
    end else begin
      if(when_Fp16Ops_l374_1) begin
        _zz_when_Fp16Ops_l389_2 = (_zz_when_Fp16Ops_l342_5 <<< _zz__zz_when_Fp16Ops_l389_2_3);
      end else begin
        _zz_when_Fp16Ops_l389_2 = _zz_when_Fp16Ops_l342_5;
      end
    end
  end

  assign when_Fp16Ops_l374_1 = (_zz_when_Fp16Ops_l372_21 < 6'h19);
  assign _zz_when_Fp16Ops_l389_3 = (_zz__zz_when_Fp16Ops_l389_3_1 + _zz__zz_when_Fp16Ops_l389_3_3);
  assign when_Fp16Ops_l389_1 = _zz_when_Fp16Ops_l389_3[23];
  assign _zz_when_Fp16Ops_l395_1 = ($signed(_zz__zz_when_Fp16Ops_l395_1_1) + $signed(_zz__zz_when_Fp16Ops_l395_1_7));
  always @(*) begin
    if(when_Fp16Ops_l389_1) begin
      _zz_accum_fp_1_1 = 23'h0;
    end else begin
      _zz_accum_fp_1_1 = _zz_when_Fp16Ops_l389_3[22 : 0];
    end
  end

  assign when_Fp16Ops_l395_1 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l395_1));
  assign when_Fp16Ops_l397_1 = ($signed(_zz_when_Fp16Ops_l395_1) <= $signed(10'h0));
  assign when_Fp16Ops_l283_1 = (when_Fp16Ops_l289_1 && when_Fp16Ops_l291_1);
  assign when_Fp16Ops_l293_1 = (when_Fp16Ops_l295_1 && when_Fp16Ops_l297_1);
  assign when_MacArrayV2_l264_2 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l230_54 = (activeBuf ? _zz__zz_when_Fp16Ops_l230_54 : _zz__zz_when_Fp16Ops_l230_54_1);
  assign _zz_when_Fp16Ops_l546_101 = _zz_when_Fp16Ops_l230_54[15];
  assign _zz_when_Fp16Ops_l230_55 = _zz_when_Fp16Ops_l230_54[14 : 10];
  assign _zz_when_Fp16Ops_l231_22 = _zz_when_Fp16Ops_l230_54[9 : 0];
  assign when_Fp16Ops_l230_22 = (_zz_when_Fp16Ops_l230_55 == 5'h0);
  assign when_Fp16Ops_l231_22 = (_zz_when_Fp16Ops_l231_22 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_22) begin
      if(when_Fp16Ops_l231_22) begin
        _zz_when_Fp16Ops_l546_100 = {_zz_when_Fp16Ops_l546_101,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_100 = {{_zz_when_Fp16Ops_l546_101,_zz__zz_when_Fp16Ops_l546_100},{_zz__zz_when_Fp16Ops_l546_100_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_22) begin
        _zz_when_Fp16Ops_l546_100 = {{{_zz_when_Fp16Ops_l546_101,8'hff},_zz_when_Fp16Ops_l231_22},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_100 = {{{_zz_when_Fp16Ops_l546_101,_zz__zz_when_Fp16Ops_l546_100_4},_zz_when_Fp16Ops_l231_22},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_244 = {6'd0, _zz_when_Fp16Ops_l231_22};
  assign _zz_when_Fp16Ops_l90_245 = _zz_when_Fp16Ops_l90_244[15 : 8];
  assign _zz_when_Fp16Ops_l90_246 = (_zz_when_Fp16Ops_l90_245 == 8'h0);
  assign _zz_when_Fp16Ops_l90_247 = (_zz_when_Fp16Ops_l90_246 ? _zz_when_Fp16Ops_l90_244[7 : 0] : _zz_when_Fp16Ops_l90_245);
  assign _zz_when_Fp16Ops_l90_248 = _zz_when_Fp16Ops_l90_247[7 : 4];
  assign _zz_when_Fp16Ops_l90_249 = (_zz_when_Fp16Ops_l90_248 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_250 = (_zz_when_Fp16Ops_l90_249 ? _zz_when_Fp16Ops_l90_247[3 : 0] : _zz_when_Fp16Ops_l90_248);
  assign when_Fp16Ops_l90_34 = _zz_when_Fp16Ops_l90_250[3];
  always @(*) begin
    if(when_Fp16Ops_l90_34) begin
      _zz_when_Fp16Ops_l546_102 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_34) begin
        _zz_when_Fp16Ops_l546_102 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_34) begin
          _zz_when_Fp16Ops_l546_102 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_34) begin
            _zz_when_Fp16Ops_l546_102 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_102 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_34 = _zz_when_Fp16Ops_l90_250[2];
  assign when_Fp16Ops_l94_34 = _zz_when_Fp16Ops_l90_250[1];
  assign when_Fp16Ops_l96_34 = _zz_when_Fp16Ops_l90_250[0];
  assign _zz_when_Fp16Ops_l546_103 = (_zz_when_Fp16Ops_l90_249 ? _zz__zz_when_Fp16Ops_l546_103 : _zz__zz_when_Fp16Ops_l546_103_2);
  assign _zz_when_Fp16Ops_l546_104 = (_zz__zz_when_Fp16Ops_l546_104 + 5'h01);
  assign when_Fp16Ops_l243_22 = (_zz_when_Fp16Ops_l230_55 == 5'h1f);
  assign _zz_when_Fp16Ops_l546_106 = act_fp16[15];
  assign _zz_when_Fp16Ops_l230_56 = act_fp16[14 : 10];
  assign _zz_when_Fp16Ops_l231_23 = act_fp16[9 : 0];
  assign when_Fp16Ops_l230_23 = (_zz_when_Fp16Ops_l230_56 == 5'h0);
  assign when_Fp16Ops_l231_23 = (_zz_when_Fp16Ops_l231_23 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_23) begin
      if(when_Fp16Ops_l231_23) begin
        _zz_when_Fp16Ops_l546_105 = {_zz_when_Fp16Ops_l546_106,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_105 = {{_zz_when_Fp16Ops_l546_106,_zz__zz_when_Fp16Ops_l546_105},{_zz__zz_when_Fp16Ops_l546_105_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_23) begin
        _zz_when_Fp16Ops_l546_105 = {{{_zz_when_Fp16Ops_l546_106,8'hff},_zz_when_Fp16Ops_l231_23},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_105 = {{{_zz_when_Fp16Ops_l546_106,_zz__zz_when_Fp16Ops_l546_105_4},_zz_when_Fp16Ops_l231_23},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_251 = {6'd0, _zz_when_Fp16Ops_l231_23};
  assign _zz_when_Fp16Ops_l90_252 = _zz_when_Fp16Ops_l90_251[15 : 8];
  assign _zz_when_Fp16Ops_l90_253 = (_zz_when_Fp16Ops_l90_252 == 8'h0);
  assign _zz_when_Fp16Ops_l90_254 = (_zz_when_Fp16Ops_l90_253 ? _zz_when_Fp16Ops_l90_251[7 : 0] : _zz_when_Fp16Ops_l90_252);
  assign _zz_when_Fp16Ops_l90_255 = _zz_when_Fp16Ops_l90_254[7 : 4];
  assign _zz_when_Fp16Ops_l90_256 = (_zz_when_Fp16Ops_l90_255 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_257 = (_zz_when_Fp16Ops_l90_256 ? _zz_when_Fp16Ops_l90_254[3 : 0] : _zz_when_Fp16Ops_l90_255);
  assign when_Fp16Ops_l90_35 = _zz_when_Fp16Ops_l90_257[3];
  always @(*) begin
    if(when_Fp16Ops_l90_35) begin
      _zz_when_Fp16Ops_l546_107 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_35) begin
        _zz_when_Fp16Ops_l546_107 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_35) begin
          _zz_when_Fp16Ops_l546_107 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_35) begin
            _zz_when_Fp16Ops_l546_107 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_107 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_35 = _zz_when_Fp16Ops_l90_257[2];
  assign when_Fp16Ops_l94_35 = _zz_when_Fp16Ops_l90_257[1];
  assign when_Fp16Ops_l96_35 = _zz_when_Fp16Ops_l90_257[0];
  assign _zz_when_Fp16Ops_l546_108 = (_zz_when_Fp16Ops_l90_256 ? _zz__zz_when_Fp16Ops_l546_108 : _zz__zz_when_Fp16Ops_l546_108_2);
  assign _zz_when_Fp16Ops_l546_109 = (_zz__zz_when_Fp16Ops_l546_109 + 5'h01);
  assign when_Fp16Ops_l243_23 = (_zz_when_Fp16Ops_l230_56 == 5'h1f);
  assign _zz_when_Fp16Ops_l496_31 = (_zz_when_Fp16Ops_l546_100[31] ^ _zz_when_Fp16Ops_l546_105[31]);
  assign when_Fp16Ops_l546_10 = (((_zz_when_Fp16Ops_l546_100[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_100[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l546_105[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_105[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l546_10) begin
      _zz_when_Fp16Ops_l496_30 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l548_10) begin
        _zz_when_Fp16Ops_l496_30 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l550_10) begin
          _zz_when_Fp16Ops_l496_30 = {{_zz_when_Fp16Ops_l496_31,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l552_10) begin
            _zz_when_Fp16Ops_l496_30 = {_zz_when_Fp16Ops_l496_31,31'h0};
          end else begin
            if(when_Fp16Ops_l584_10) begin
              _zz_when_Fp16Ops_l496_30 = {{_zz_when_Fp16Ops_l496_31,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l586_10) begin
                _zz_when_Fp16Ops_l496_30 = {_zz_when_Fp16Ops_l496_31,31'h0};
              end else begin
                _zz_when_Fp16Ops_l496_30 = {{_zz_when_Fp16Ops_l496_31,_zz__zz_when_Fp16Ops_l496_30},_zz_when_Fp16Ops_l496_32};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l568_10 = ({1'b1,_zz_when_Fp16Ops_l546_100[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l546_105[22 : 0]});
  assign when_Fp16Ops_l568_10 = _zz_when_Fp16Ops_l568_10[47];
  always @(*) begin
    if(when_Fp16Ops_l568_10) begin
      _zz_when_Fp16Ops_l581_30 = _zz_when_Fp16Ops_l568_10[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l581_30 = _zz_when_Fp16Ops_l568_10[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l568_10) begin
      _zz_when_Fp16Ops_l581_31 = _zz_when_Fp16Ops_l568_10[23];
    end else begin
      _zz_when_Fp16Ops_l581_31 = _zz_when_Fp16Ops_l568_10[22];
    end
  end

  assign _zz_when_Fp16Ops_l581_32 = (_zz__zz_when_Fp16Ops_l581_32 + _zz__zz_when_Fp16Ops_l581_32_1);
  assign when_Fp16Ops_l581_10 = _zz_when_Fp16Ops_l581_32[23];
  assign _zz_when_Fp16Ops_l584_10 = ($signed(_zz__zz_when_Fp16Ops_l584_10_1) + $signed(_zz__zz_when_Fp16Ops_l584_10_13));
  always @(*) begin
    if(when_Fp16Ops_l581_10) begin
      _zz_when_Fp16Ops_l496_32 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l496_32 = _zz_when_Fp16Ops_l581_32[22 : 0];
    end
  end

  assign when_Fp16Ops_l584_10 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l584_10));
  assign when_Fp16Ops_l586_10 = ($signed(_zz_when_Fp16Ops_l584_10) <= $signed(10'h0));
  assign when_Fp16Ops_l548_10 = ((((_zz_when_Fp16Ops_l546_100[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_100[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l546_105[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l546_100[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l546_105[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_105[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l550_10 = (((_zz_when_Fp16Ops_l546_100[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_100[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l546_105[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_105[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l552_10 = ((_zz_when_Fp16Ops_l546_100[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l546_105[30 : 0] == 31'h0));
  assign _zz_when_Fp16Ops_l230_58 = _zz_when_Fp16Ops_l496_30[31];
  assign _zz_when_Fp16Ops_l499_48 = {1'b1,_zz_when_Fp16Ops_l496_30[22 : 0]};
  assign _zz_when_Fp16Ops_l473_10 = ($signed(_zz__zz_when_Fp16Ops_l473_10) - $signed(10'h070));
  assign when_Fp16Ops_l473_10 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_10));
  assign when_Fp16Ops_l461_10 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_10)) && ($signed(_zz_when_Fp16Ops_l473_10) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_10 = (($signed(_zz_when_Fp16Ops_l473_10) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_10)));
  assign _zz_when_Fp16Ops_l499_49 = {8'h0,_zz_when_Fp16Ops_l499_48};
  assign _zz_when_Fp16Ops_l499_50 = (_zz__zz_when_Fp16Ops_l499_50 - 5'h02);
  assign _zz_when_Fp16Ops_l499_51 = (_zz_when_Fp16Ops_l499_49 >>> _zz_when_Fp16Ops_l499_50);
  always @(*) begin
    if(when_Fp16Ops_l461_10) begin
      _zz_when_Fp16Ops_l499_52 = _zz_when_Fp16Ops_l499_48[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_10) begin
        _zz_when_Fp16Ops_l499_52 = _zz_when_Fp16Ops_l499_51[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_10) begin
          _zz_when_Fp16Ops_l499_52 = 10'h0;
        end else begin
          _zz_when_Fp16Ops_l499_52 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_10) begin
      _zz_when_Fp16Ops_l499_53 = _zz_when_Fp16Ops_l499_48[12];
    end else begin
      if(when_Fp16Ops_l467_10) begin
        _zz_when_Fp16Ops_l499_53 = _zz_when_Fp16Ops_l499_51[1];
      end else begin
        if(when_Fp16Ops_l473_10) begin
          _zz_when_Fp16Ops_l499_53 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l499_53 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_10) begin
      _zz_when_Fp16Ops_l499_54 = _zz_when_Fp16Ops_l499_48[11];
    end else begin
      if(when_Fp16Ops_l467_10) begin
        _zz_when_Fp16Ops_l499_54 = _zz_when_Fp16Ops_l499_51[0];
      end else begin
        if(when_Fp16Ops_l473_10) begin
          _zz_when_Fp16Ops_l499_54 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l499_54 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_10) begin
      _zz_when_Fp16Ops_l499_55 = (|_zz_when_Fp16Ops_l499_48[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_10) begin
        _zz_when_Fp16Ops_l499_55 = (|(_zz_when_Fp16Ops_l499_49 & _zz__zz_when_Fp16Ops_l499_55[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_10) begin
          _zz_when_Fp16Ops_l499_55 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l499_55 = (|_zz_when_Fp16Ops_l499_48);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_10) begin
      _zz_when_Fp16Ops_l499_56 = _zz_when_Fp16Ops_l473_10;
    end else begin
      if(when_Fp16Ops_l467_10) begin
        _zz_when_Fp16Ops_l499_56 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_10) begin
          _zz_when_Fp16Ops_l499_56 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_56 = 10'h0;
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l499_57 = (_zz__zz_when_Fp16Ops_l499_57 + _zz__zz_when_Fp16Ops_l499_57_1);
  assign _zz_when_Fp16Ops_l499_58 = _zz_when_Fp16Ops_l499_57[10];
  assign _zz_when_Fp16Ops_l499_59 = ($signed(_zz_when_Fp16Ops_l499_56) + $signed(_zz__zz_when_Fp16Ops_l499_59));
  assign _zz_when_Fp16Ops_l230_59 = (_zz_when_Fp16Ops_l499_58 ? 10'h0 : _zz_when_Fp16Ops_l499_57[9 : 0]);
  assign when_Fp16Ops_l496_10 = ((_zz_when_Fp16Ops_l496_30[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_30[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_10) begin
      _zz_when_Fp16Ops_l230_57 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_10) begin
        _zz_when_Fp16Ops_l230_57 = {{_zz_when_Fp16Ops_l230_58,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_10) begin
          _zz_when_Fp16Ops_l230_57 = {_zz_when_Fp16Ops_l230_58,15'h0};
        end else begin
          if(when_Fp16Ops_l499_10) begin
            _zz_when_Fp16Ops_l230_57 = {{_zz_when_Fp16Ops_l230_58,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_10) begin
              _zz_when_Fp16Ops_l230_57 = {{_zz_when_Fp16Ops_l230_58,5'h0},_zz_when_Fp16Ops_l230_59};
            end else begin
              if(when_Fp16Ops_l501_10) begin
                _zz_when_Fp16Ops_l230_57 = {{_zz_when_Fp16Ops_l230_58,_zz__zz_when_Fp16Ops_l230_57},_zz_when_Fp16Ops_l230_59};
              end else begin
                _zz_when_Fp16Ops_l230_57 = {_zz_when_Fp16Ops_l230_58,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_10 = ((_zz_when_Fp16Ops_l496_30[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_30[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_10 = (_zz_when_Fp16Ops_l496_30[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_10 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_59));
  assign when_Fp16Ops_l500_10 = ($signed(_zz_when_Fp16Ops_l499_59) == $signed(10'h0));
  assign when_Fp16Ops_l501_10 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_59));
  assign _zz_when_Fp16Ops_l297_11 = _zz_when_Fp16Ops_l230_57[15];
  assign _zz_when_Fp16Ops_l230_60 = _zz_when_Fp16Ops_l230_57[14 : 10];
  assign _zz_when_Fp16Ops_l231_24 = _zz_when_Fp16Ops_l230_57[9 : 0];
  assign when_Fp16Ops_l230_24 = (_zz_when_Fp16Ops_l230_60 == 5'h0);
  assign when_Fp16Ops_l231_24 = (_zz_when_Fp16Ops_l231_24 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_24) begin
      if(when_Fp16Ops_l231_24) begin
        _zz_when_Fp16Ops_l297_10 = {_zz_when_Fp16Ops_l297_11,31'h0};
      end else begin
        _zz_when_Fp16Ops_l297_10 = {{_zz_when_Fp16Ops_l297_11,_zz__zz_when_Fp16Ops_l297_10},{_zz__zz_when_Fp16Ops_l297_10_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_24) begin
        _zz_when_Fp16Ops_l297_10 = {{{_zz_when_Fp16Ops_l297_11,8'hff},_zz_when_Fp16Ops_l231_24},13'h0};
      end else begin
        _zz_when_Fp16Ops_l297_10 = {{{_zz_when_Fp16Ops_l297_11,_zz__zz_when_Fp16Ops_l297_10_4},_zz_when_Fp16Ops_l231_24},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_258 = {6'd0, _zz_when_Fp16Ops_l231_24};
  assign _zz_when_Fp16Ops_l90_259 = _zz_when_Fp16Ops_l90_258[15 : 8];
  assign _zz_when_Fp16Ops_l90_260 = (_zz_when_Fp16Ops_l90_259 == 8'h0);
  assign _zz_when_Fp16Ops_l90_261 = (_zz_when_Fp16Ops_l90_260 ? _zz_when_Fp16Ops_l90_258[7 : 0] : _zz_when_Fp16Ops_l90_259);
  assign _zz_when_Fp16Ops_l90_262 = _zz_when_Fp16Ops_l90_261[7 : 4];
  assign _zz_when_Fp16Ops_l90_263 = (_zz_when_Fp16Ops_l90_262 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_264 = (_zz_when_Fp16Ops_l90_263 ? _zz_when_Fp16Ops_l90_261[3 : 0] : _zz_when_Fp16Ops_l90_262);
  assign when_Fp16Ops_l90_36 = _zz_when_Fp16Ops_l90_264[3];
  always @(*) begin
    if(when_Fp16Ops_l90_36) begin
      _zz_when_Fp16Ops_l297_12 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_36) begin
        _zz_when_Fp16Ops_l297_12 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_36) begin
          _zz_when_Fp16Ops_l297_12 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_36) begin
            _zz_when_Fp16Ops_l297_12 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l297_12 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_36 = _zz_when_Fp16Ops_l90_264[2];
  assign when_Fp16Ops_l94_36 = _zz_when_Fp16Ops_l90_264[1];
  assign when_Fp16Ops_l96_36 = _zz_when_Fp16Ops_l90_264[0];
  assign _zz_when_Fp16Ops_l297_13 = (_zz_when_Fp16Ops_l90_263 ? _zz__zz_when_Fp16Ops_l297_13 : _zz__zz_when_Fp16Ops_l297_13_2);
  assign _zz_when_Fp16Ops_l297_14 = (_zz__zz_when_Fp16Ops_l297_14 + 5'h01);
  assign when_Fp16Ops_l243_24 = (_zz_when_Fp16Ops_l230_60 == 5'h1f);
  assign _zz_when_Fp16Ops_l284_4 = accum_fp_2[31];
  assign _zz_when_Fp16Ops_l284_5 = _zz_when_Fp16Ops_l297_10[31];
  assign _zz_when_Fp16Ops_l323_8 = accum_fp_2[30 : 23];
  assign _zz_when_Fp16Ops_l323_9 = _zz_when_Fp16Ops_l297_10[30 : 23];
  assign when_Fp16Ops_l295_2 = (accum_fp_2[30 : 0] == 31'h0);
  assign when_Fp16Ops_l297_2 = (_zz_when_Fp16Ops_l297_10[30 : 0] == 31'h0);
  assign when_Fp16Ops_l289_2 = ((accum_fp_2[30 : 23] == 8'hff) && (accum_fp_2[22 : 0] == 23'h0));
  assign when_Fp16Ops_l291_2 = ((_zz_when_Fp16Ops_l297_10[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l297_10[22 : 0] == 23'h0));
  assign when_Fp16Ops_l280_2 = (((accum_fp_2[30 : 23] == 8'hff) && (accum_fp_2[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l297_10[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l297_10[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l280_2) begin
      _zz_accum_fp_2 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l283_2) begin
        if(when_Fp16Ops_l284_2) begin
          _zz_accum_fp_2 = 32'h7fc00000;
        end else begin
          _zz_accum_fp_2 = accum_fp_2;
        end
      end else begin
        if(when_Fp16Ops_l289_2) begin
          _zz_accum_fp_2 = accum_fp_2;
        end else begin
          if(when_Fp16Ops_l291_2) begin
            _zz_accum_fp_2 = _zz_when_Fp16Ops_l297_10;
          end else begin
            if(when_Fp16Ops_l293_2) begin
              _zz_accum_fp_2 = 32'h0;
            end else begin
              if(when_Fp16Ops_l295_2) begin
                _zz_accum_fp_2 = _zz_when_Fp16Ops_l297_10;
              end else begin
                if(when_Fp16Ops_l297_2) begin
                  _zz_accum_fp_2 = accum_fp_2;
                end else begin
                  if(when_Fp16Ops_l342_2) begin
                    _zz_accum_fp_2 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l395_2) begin
                      _zz_accum_fp_2 = {{_zz_when_Fp16Ops_l334_11,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l397_2) begin
                        _zz_accum_fp_2 = {_zz_when_Fp16Ops_l334_11,31'h0};
                      end else begin
                        _zz_accum_fp_2 = {{_zz_when_Fp16Ops_l334_11,_zz__zz_accum_fp_2},_zz_accum_fp_2_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l284_2 = (_zz_when_Fp16Ops_l284_4 != _zz_when_Fp16Ops_l284_5);
  assign _zz_when_Fp16Ops_l334_8 = {1'b1,accum_fp_2[22 : 0]};
  assign _zz_when_Fp16Ops_l334_9 = {1'b1,_zz_when_Fp16Ops_l297_10[22 : 0]};
  assign _zz_when_Fp16Ops_l334_10 = ((_zz_when_Fp16Ops_l323_8 < _zz_when_Fp16Ops_l323_9) || ((_zz_when_Fp16Ops_l323_9 == _zz_when_Fp16Ops_l323_8) && (_zz_when_Fp16Ops_l334_8 < _zz_when_Fp16Ops_l334_9)));
  assign _zz_when_Fp16Ops_l334_11 = (_zz_when_Fp16Ops_l334_10 ? _zz_when_Fp16Ops_l284_5 : _zz_when_Fp16Ops_l284_4);
  assign _zz_when_Fp16Ops_l323_10 = (_zz_when_Fp16Ops_l334_10 ? _zz_when_Fp16Ops_l323_9 : _zz_when_Fp16Ops_l323_8);
  assign _zz_when_Fp16Ops_l323_11 = (_zz_when_Fp16Ops_l323_10 - (_zz_when_Fp16Ops_l334_10 ? _zz_when_Fp16Ops_l323_8 : _zz_when_Fp16Ops_l323_9));
  assign _zz_when_Fp16Ops_l342_6 = {(_zz_when_Fp16Ops_l334_10 ? _zz_when_Fp16Ops_l334_9 : _zz_when_Fp16Ops_l334_8),2'b00};
  assign when_Fp16Ops_l323_2 = (8'h1a <= _zz_when_Fp16Ops_l323_11);
  always @(*) begin
    if(when_Fp16Ops_l323_2) begin
      _zz_when_Fp16Ops_l342_7 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l342_7 = ({(_zz_when_Fp16Ops_l334_10 ? _zz_when_Fp16Ops_l334_8 : _zz_when_Fp16Ops_l334_9),2'b00} >>> _zz_when_Fp16Ops_l323_11);
    end
  end

  assign when_Fp16Ops_l334_2 = (_zz_when_Fp16Ops_l334_11 != (_zz_when_Fp16Ops_l334_10 ? _zz_when_Fp16Ops_l284_4 : _zz_when_Fp16Ops_l284_5));
  always @(*) begin
    if(when_Fp16Ops_l334_2) begin
      _zz_when_Fp16Ops_l342_8 = (_zz__zz_when_Fp16Ops_l342_8 - _zz__zz_when_Fp16Ops_l342_8_1);
    end else begin
      _zz_when_Fp16Ops_l342_8 = (_zz__zz_when_Fp16Ops_l342_8_2 + _zz__zz_when_Fp16Ops_l342_8_3);
    end
  end

  assign when_Fp16Ops_l342_2 = (_zz_when_Fp16Ops_l342_8 == 27'h0);
  assign _zz_when_Fp16Ops_l372_22 = {21'd0, _zz_when_Fp16Ops_l342_8};
  assign _zz_when_Fp16Ops_l372_23 = _zz_when_Fp16Ops_l372_22[47 : 16];
  assign _zz_when_Fp16Ops_l372_24 = _zz_when_Fp16Ops_l372_23[31 : 16];
  assign _zz_when_Fp16Ops_l372_25 = (_zz_when_Fp16Ops_l372_24 == 16'h0);
  assign _zz_when_Fp16Ops_l90_265 = (_zz_when_Fp16Ops_l372_25 ? _zz_when_Fp16Ops_l372_23[15 : 0] : _zz_when_Fp16Ops_l372_24);
  assign _zz_when_Fp16Ops_l90_266 = _zz_when_Fp16Ops_l90_265[15 : 8];
  assign _zz_when_Fp16Ops_l90_267 = (_zz_when_Fp16Ops_l90_266 == 8'h0);
  assign _zz_when_Fp16Ops_l90_268 = (_zz_when_Fp16Ops_l90_267 ? _zz_when_Fp16Ops_l90_265[7 : 0] : _zz_when_Fp16Ops_l90_266);
  assign _zz_when_Fp16Ops_l90_269 = _zz_when_Fp16Ops_l90_268[7 : 4];
  assign _zz_when_Fp16Ops_l90_270 = (_zz_when_Fp16Ops_l90_269 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_271 = (_zz_when_Fp16Ops_l90_270 ? _zz_when_Fp16Ops_l90_268[3 : 0] : _zz_when_Fp16Ops_l90_269);
  assign when_Fp16Ops_l90_37 = _zz_when_Fp16Ops_l90_271[3];
  always @(*) begin
    if(when_Fp16Ops_l90_37) begin
      _zz_when_Fp16Ops_l372_26 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_37) begin
        _zz_when_Fp16Ops_l372_26 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_37) begin
          _zz_when_Fp16Ops_l372_26 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_37) begin
            _zz_when_Fp16Ops_l372_26 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_26 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_37 = _zz_when_Fp16Ops_l90_271[2];
  assign when_Fp16Ops_l94_37 = _zz_when_Fp16Ops_l90_271[1];
  assign when_Fp16Ops_l96_37 = _zz_when_Fp16Ops_l90_271[0];
  assign _zz_when_Fp16Ops_l372_27 = (_zz_when_Fp16Ops_l90_270 ? _zz__zz_when_Fp16Ops_l372_27 : _zz__zz_when_Fp16Ops_l372_27_2);
  assign _zz_when_Fp16Ops_l372_28 = (_zz_when_Fp16Ops_l90_267 ? _zz__zz_when_Fp16Ops_l372_28 : _zz__zz_when_Fp16Ops_l372_28_2);
  assign _zz_when_Fp16Ops_l90_272 = _zz_when_Fp16Ops_l372_22[15 : 0];
  assign _zz_when_Fp16Ops_l90_273 = _zz_when_Fp16Ops_l90_272[15 : 8];
  assign _zz_when_Fp16Ops_l372_29 = (_zz_when_Fp16Ops_l90_273 == 8'h0);
  assign _zz_when_Fp16Ops_l90_274 = (_zz_when_Fp16Ops_l372_29 ? _zz_when_Fp16Ops_l90_272[7 : 0] : _zz_when_Fp16Ops_l90_273);
  assign _zz_when_Fp16Ops_l90_275 = _zz_when_Fp16Ops_l90_274[7 : 4];
  assign _zz_when_Fp16Ops_l90_276 = (_zz_when_Fp16Ops_l90_275 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_277 = (_zz_when_Fp16Ops_l90_276 ? _zz_when_Fp16Ops_l90_274[3 : 0] : _zz_when_Fp16Ops_l90_275);
  assign when_Fp16Ops_l90_38 = _zz_when_Fp16Ops_l90_277[3];
  always @(*) begin
    if(when_Fp16Ops_l90_38) begin
      _zz_when_Fp16Ops_l372_30 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_38) begin
        _zz_when_Fp16Ops_l372_30 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_38) begin
          _zz_when_Fp16Ops_l372_30 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_38) begin
            _zz_when_Fp16Ops_l372_30 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_30 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_38 = _zz_when_Fp16Ops_l90_277[2];
  assign when_Fp16Ops_l94_38 = _zz_when_Fp16Ops_l90_277[1];
  assign when_Fp16Ops_l96_38 = _zz_when_Fp16Ops_l90_277[0];
  assign _zz_when_Fp16Ops_l372_31 = (_zz_when_Fp16Ops_l90_276 ? _zz__zz_when_Fp16Ops_l372_31 : _zz__zz_when_Fp16Ops_l372_31_2);
  assign _zz_when_Fp16Ops_l372_32 = (6'h2f - ((_zz_when_Fp16Ops_l372_23 == 32'h0) ? _zz__zz_when_Fp16Ops_l372_32 : (_zz_when_Fp16Ops_l372_25 ? _zz__zz_when_Fp16Ops_l372_32_6 : _zz__zz_when_Fp16Ops_l372_32_8)));
  assign when_Fp16Ops_l372_2 = (6'h19 < _zz_when_Fp16Ops_l372_32);
  always @(*) begin
    if(when_Fp16Ops_l372_2) begin
      _zz_when_Fp16Ops_l389_4 = (_zz_when_Fp16Ops_l342_8 >>> _zz__zz_when_Fp16Ops_l389_4);
    end else begin
      if(when_Fp16Ops_l374_2) begin
        _zz_when_Fp16Ops_l389_4 = (_zz_when_Fp16Ops_l342_8 <<< _zz__zz_when_Fp16Ops_l389_4_2);
      end else begin
        _zz_when_Fp16Ops_l389_4 = _zz_when_Fp16Ops_l342_8;
      end
    end
  end

  assign when_Fp16Ops_l374_2 = (_zz_when_Fp16Ops_l372_32 < 6'h19);
  assign _zz_when_Fp16Ops_l389_5 = (_zz__zz_when_Fp16Ops_l389_5 + _zz__zz_when_Fp16Ops_l389_5_2);
  assign when_Fp16Ops_l389_2 = _zz_when_Fp16Ops_l389_5[23];
  assign _zz_when_Fp16Ops_l395_2 = ($signed(_zz__zz_when_Fp16Ops_l395_2_1) + $signed(_zz__zz_when_Fp16Ops_l395_2_7));
  always @(*) begin
    if(when_Fp16Ops_l389_2) begin
      _zz_accum_fp_2_1 = 23'h0;
    end else begin
      _zz_accum_fp_2_1 = _zz_when_Fp16Ops_l389_5[22 : 0];
    end
  end

  assign when_Fp16Ops_l395_2 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l395_2));
  assign when_Fp16Ops_l397_2 = ($signed(_zz_when_Fp16Ops_l395_2) <= $signed(10'h0));
  assign when_Fp16Ops_l283_2 = (when_Fp16Ops_l289_2 && when_Fp16Ops_l291_2);
  assign when_Fp16Ops_l293_2 = (when_Fp16Ops_l295_2 && when_Fp16Ops_l297_2);
  assign when_MacArrayV2_l264_3 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l230_61 = (activeBuf ? _zz__zz_when_Fp16Ops_l230_61 : _zz__zz_when_Fp16Ops_l230_61_1);
  assign _zz_when_Fp16Ops_l546_111 = _zz_when_Fp16Ops_l230_61[15];
  assign _zz_when_Fp16Ops_l230_62 = _zz_when_Fp16Ops_l230_61[14 : 10];
  assign _zz_when_Fp16Ops_l231_25 = _zz_when_Fp16Ops_l230_61[9 : 0];
  assign when_Fp16Ops_l230_25 = (_zz_when_Fp16Ops_l230_62 == 5'h0);
  assign when_Fp16Ops_l231_25 = (_zz_when_Fp16Ops_l231_25 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_25) begin
      if(when_Fp16Ops_l231_25) begin
        _zz_when_Fp16Ops_l546_110 = {_zz_when_Fp16Ops_l546_111,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_110 = {{_zz_when_Fp16Ops_l546_111,_zz__zz_when_Fp16Ops_l546_110},{_zz__zz_when_Fp16Ops_l546_110_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_25) begin
        _zz_when_Fp16Ops_l546_110 = {{{_zz_when_Fp16Ops_l546_111,8'hff},_zz_when_Fp16Ops_l231_25},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_110 = {{{_zz_when_Fp16Ops_l546_111,_zz__zz_when_Fp16Ops_l546_110_4},_zz_when_Fp16Ops_l231_25},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_278 = {6'd0, _zz_when_Fp16Ops_l231_25};
  assign _zz_when_Fp16Ops_l90_279 = _zz_when_Fp16Ops_l90_278[15 : 8];
  assign _zz_when_Fp16Ops_l90_280 = (_zz_when_Fp16Ops_l90_279 == 8'h0);
  assign _zz_when_Fp16Ops_l90_281 = (_zz_when_Fp16Ops_l90_280 ? _zz_when_Fp16Ops_l90_278[7 : 0] : _zz_when_Fp16Ops_l90_279);
  assign _zz_when_Fp16Ops_l90_282 = _zz_when_Fp16Ops_l90_281[7 : 4];
  assign _zz_when_Fp16Ops_l90_283 = (_zz_when_Fp16Ops_l90_282 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_284 = (_zz_when_Fp16Ops_l90_283 ? _zz_when_Fp16Ops_l90_281[3 : 0] : _zz_when_Fp16Ops_l90_282);
  assign when_Fp16Ops_l90_39 = _zz_when_Fp16Ops_l90_284[3];
  always @(*) begin
    if(when_Fp16Ops_l90_39) begin
      _zz_when_Fp16Ops_l546_112 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_39) begin
        _zz_when_Fp16Ops_l546_112 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_39) begin
          _zz_when_Fp16Ops_l546_112 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_39) begin
            _zz_when_Fp16Ops_l546_112 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_112 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_39 = _zz_when_Fp16Ops_l90_284[2];
  assign when_Fp16Ops_l94_39 = _zz_when_Fp16Ops_l90_284[1];
  assign when_Fp16Ops_l96_39 = _zz_when_Fp16Ops_l90_284[0];
  assign _zz_when_Fp16Ops_l546_113 = (_zz_when_Fp16Ops_l90_283 ? _zz__zz_when_Fp16Ops_l546_113 : _zz__zz_when_Fp16Ops_l546_113_2);
  assign _zz_when_Fp16Ops_l546_114 = (_zz__zz_when_Fp16Ops_l546_114 + 5'h01);
  assign when_Fp16Ops_l243_25 = (_zz_when_Fp16Ops_l230_62 == 5'h1f);
  assign _zz_when_Fp16Ops_l546_116 = act_fp16[15];
  assign _zz_when_Fp16Ops_l230_63 = act_fp16[14 : 10];
  assign _zz_when_Fp16Ops_l231_26 = act_fp16[9 : 0];
  assign when_Fp16Ops_l230_26 = (_zz_when_Fp16Ops_l230_63 == 5'h0);
  assign when_Fp16Ops_l231_26 = (_zz_when_Fp16Ops_l231_26 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_26) begin
      if(when_Fp16Ops_l231_26) begin
        _zz_when_Fp16Ops_l546_115 = {_zz_when_Fp16Ops_l546_116,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_115 = {{_zz_when_Fp16Ops_l546_116,_zz__zz_when_Fp16Ops_l546_115},{_zz__zz_when_Fp16Ops_l546_115_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_26) begin
        _zz_when_Fp16Ops_l546_115 = {{{_zz_when_Fp16Ops_l546_116,8'hff},_zz_when_Fp16Ops_l231_26},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_115 = {{{_zz_when_Fp16Ops_l546_116,_zz__zz_when_Fp16Ops_l546_115_4},_zz_when_Fp16Ops_l231_26},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_285 = {6'd0, _zz_when_Fp16Ops_l231_26};
  assign _zz_when_Fp16Ops_l90_286 = _zz_when_Fp16Ops_l90_285[15 : 8];
  assign _zz_when_Fp16Ops_l90_287 = (_zz_when_Fp16Ops_l90_286 == 8'h0);
  assign _zz_when_Fp16Ops_l90_288 = (_zz_when_Fp16Ops_l90_287 ? _zz_when_Fp16Ops_l90_285[7 : 0] : _zz_when_Fp16Ops_l90_286);
  assign _zz_when_Fp16Ops_l90_289 = _zz_when_Fp16Ops_l90_288[7 : 4];
  assign _zz_when_Fp16Ops_l90_290 = (_zz_when_Fp16Ops_l90_289 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_291 = (_zz_when_Fp16Ops_l90_290 ? _zz_when_Fp16Ops_l90_288[3 : 0] : _zz_when_Fp16Ops_l90_289);
  assign when_Fp16Ops_l90_40 = _zz_when_Fp16Ops_l90_291[3];
  always @(*) begin
    if(when_Fp16Ops_l90_40) begin
      _zz_when_Fp16Ops_l546_117 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_40) begin
        _zz_when_Fp16Ops_l546_117 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_40) begin
          _zz_when_Fp16Ops_l546_117 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_40) begin
            _zz_when_Fp16Ops_l546_117 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_117 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_40 = _zz_when_Fp16Ops_l90_291[2];
  assign when_Fp16Ops_l94_40 = _zz_when_Fp16Ops_l90_291[1];
  assign when_Fp16Ops_l96_40 = _zz_when_Fp16Ops_l90_291[0];
  assign _zz_when_Fp16Ops_l546_118 = (_zz_when_Fp16Ops_l90_290 ? _zz__zz_when_Fp16Ops_l546_118 : _zz__zz_when_Fp16Ops_l546_118_2);
  assign _zz_when_Fp16Ops_l546_119 = (_zz__zz_when_Fp16Ops_l546_119 + 5'h01);
  assign when_Fp16Ops_l243_26 = (_zz_when_Fp16Ops_l230_63 == 5'h1f);
  assign _zz_when_Fp16Ops_l496_34 = (_zz_when_Fp16Ops_l546_110[31] ^ _zz_when_Fp16Ops_l546_115[31]);
  assign when_Fp16Ops_l546_11 = (((_zz_when_Fp16Ops_l546_110[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_110[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l546_115[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_115[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l546_11) begin
      _zz_when_Fp16Ops_l496_33 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l548_11) begin
        _zz_when_Fp16Ops_l496_33 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l550_11) begin
          _zz_when_Fp16Ops_l496_33 = {{_zz_when_Fp16Ops_l496_34,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l552_11) begin
            _zz_when_Fp16Ops_l496_33 = {_zz_when_Fp16Ops_l496_34,31'h0};
          end else begin
            if(when_Fp16Ops_l584_11) begin
              _zz_when_Fp16Ops_l496_33 = {{_zz_when_Fp16Ops_l496_34,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l586_11) begin
                _zz_when_Fp16Ops_l496_33 = {_zz_when_Fp16Ops_l496_34,31'h0};
              end else begin
                _zz_when_Fp16Ops_l496_33 = {{_zz_when_Fp16Ops_l496_34,_zz__zz_when_Fp16Ops_l496_33},_zz_when_Fp16Ops_l496_35};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l568_11 = ({1'b1,_zz_when_Fp16Ops_l546_110[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l546_115[22 : 0]});
  assign when_Fp16Ops_l568_11 = _zz_when_Fp16Ops_l568_11[47];
  always @(*) begin
    if(when_Fp16Ops_l568_11) begin
      _zz_when_Fp16Ops_l581_33 = _zz_when_Fp16Ops_l568_11[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l581_33 = _zz_when_Fp16Ops_l568_11[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l568_11) begin
      _zz_when_Fp16Ops_l581_34 = _zz_when_Fp16Ops_l568_11[23];
    end else begin
      _zz_when_Fp16Ops_l581_34 = _zz_when_Fp16Ops_l568_11[22];
    end
  end

  assign _zz_when_Fp16Ops_l581_35 = (_zz__zz_when_Fp16Ops_l581_35 + _zz__zz_when_Fp16Ops_l581_35_1);
  assign when_Fp16Ops_l581_11 = _zz_when_Fp16Ops_l581_35[23];
  assign _zz_when_Fp16Ops_l584_11 = ($signed(_zz__zz_when_Fp16Ops_l584_11_1) + $signed(_zz__zz_when_Fp16Ops_l584_11_13));
  always @(*) begin
    if(when_Fp16Ops_l581_11) begin
      _zz_when_Fp16Ops_l496_35 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l496_35 = _zz_when_Fp16Ops_l581_35[22 : 0];
    end
  end

  assign when_Fp16Ops_l584_11 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l584_11));
  assign when_Fp16Ops_l586_11 = ($signed(_zz_when_Fp16Ops_l584_11) <= $signed(10'h0));
  assign when_Fp16Ops_l548_11 = ((((_zz_when_Fp16Ops_l546_110[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_110[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l546_115[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l546_110[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l546_115[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_115[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l550_11 = (((_zz_when_Fp16Ops_l546_110[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_110[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l546_115[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_115[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l552_11 = ((_zz_when_Fp16Ops_l546_110[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l546_115[30 : 0] == 31'h0));
  assign _zz_when_Fp16Ops_l230_65 = _zz_when_Fp16Ops_l496_33[31];
  assign _zz_when_Fp16Ops_l499_60 = {1'b1,_zz_when_Fp16Ops_l496_33[22 : 0]};
  assign _zz_when_Fp16Ops_l473_11 = ($signed(_zz__zz_when_Fp16Ops_l473_11) - $signed(10'h070));
  assign when_Fp16Ops_l473_11 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_11));
  assign when_Fp16Ops_l461_11 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_11)) && ($signed(_zz_when_Fp16Ops_l473_11) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_11 = (($signed(_zz_when_Fp16Ops_l473_11) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_11)));
  assign _zz_when_Fp16Ops_l499_61 = {8'h0,_zz_when_Fp16Ops_l499_60};
  assign _zz_when_Fp16Ops_l499_62 = (_zz__zz_when_Fp16Ops_l499_62 - 5'h02);
  assign _zz_when_Fp16Ops_l499_63 = (_zz_when_Fp16Ops_l499_61 >>> _zz_when_Fp16Ops_l499_62);
  always @(*) begin
    if(when_Fp16Ops_l461_11) begin
      _zz_when_Fp16Ops_l499_64 = _zz_when_Fp16Ops_l499_60[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_11) begin
        _zz_when_Fp16Ops_l499_64 = _zz_when_Fp16Ops_l499_63[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_11) begin
          _zz_when_Fp16Ops_l499_64 = 10'h0;
        end else begin
          _zz_when_Fp16Ops_l499_64 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_11) begin
      _zz_when_Fp16Ops_l499_65 = _zz_when_Fp16Ops_l499_60[12];
    end else begin
      if(when_Fp16Ops_l467_11) begin
        _zz_when_Fp16Ops_l499_65 = _zz_when_Fp16Ops_l499_63[1];
      end else begin
        if(when_Fp16Ops_l473_11) begin
          _zz_when_Fp16Ops_l499_65 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l499_65 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_11) begin
      _zz_when_Fp16Ops_l499_66 = _zz_when_Fp16Ops_l499_60[11];
    end else begin
      if(when_Fp16Ops_l467_11) begin
        _zz_when_Fp16Ops_l499_66 = _zz_when_Fp16Ops_l499_63[0];
      end else begin
        if(when_Fp16Ops_l473_11) begin
          _zz_when_Fp16Ops_l499_66 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l499_66 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_11) begin
      _zz_when_Fp16Ops_l499_67 = (|_zz_when_Fp16Ops_l499_60[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_11) begin
        _zz_when_Fp16Ops_l499_67 = (|(_zz_when_Fp16Ops_l499_61 & _zz__zz_when_Fp16Ops_l499_67[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_11) begin
          _zz_when_Fp16Ops_l499_67 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l499_67 = (|_zz_when_Fp16Ops_l499_60);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_11) begin
      _zz_when_Fp16Ops_l499_68 = _zz_when_Fp16Ops_l473_11;
    end else begin
      if(when_Fp16Ops_l467_11) begin
        _zz_when_Fp16Ops_l499_68 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_11) begin
          _zz_when_Fp16Ops_l499_68 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_68 = 10'h0;
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l499_69 = (_zz__zz_when_Fp16Ops_l499_69 + _zz__zz_when_Fp16Ops_l499_69_1);
  assign _zz_when_Fp16Ops_l499_70 = _zz_when_Fp16Ops_l499_69[10];
  assign _zz_when_Fp16Ops_l499_71 = ($signed(_zz_when_Fp16Ops_l499_68) + $signed(_zz__zz_when_Fp16Ops_l499_71));
  assign _zz_when_Fp16Ops_l230_66 = (_zz_when_Fp16Ops_l499_70 ? 10'h0 : _zz_when_Fp16Ops_l499_69[9 : 0]);
  assign when_Fp16Ops_l496_11 = ((_zz_when_Fp16Ops_l496_33[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_33[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_11) begin
      _zz_when_Fp16Ops_l230_64 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_11) begin
        _zz_when_Fp16Ops_l230_64 = {{_zz_when_Fp16Ops_l230_65,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_11) begin
          _zz_when_Fp16Ops_l230_64 = {_zz_when_Fp16Ops_l230_65,15'h0};
        end else begin
          if(when_Fp16Ops_l499_11) begin
            _zz_when_Fp16Ops_l230_64 = {{_zz_when_Fp16Ops_l230_65,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_11) begin
              _zz_when_Fp16Ops_l230_64 = {{_zz_when_Fp16Ops_l230_65,5'h0},_zz_when_Fp16Ops_l230_66};
            end else begin
              if(when_Fp16Ops_l501_11) begin
                _zz_when_Fp16Ops_l230_64 = {{_zz_when_Fp16Ops_l230_65,_zz__zz_when_Fp16Ops_l230_64},_zz_when_Fp16Ops_l230_66};
              end else begin
                _zz_when_Fp16Ops_l230_64 = {_zz_when_Fp16Ops_l230_65,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_11 = ((_zz_when_Fp16Ops_l496_33[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_33[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_11 = (_zz_when_Fp16Ops_l496_33[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_11 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_71));
  assign when_Fp16Ops_l500_11 = ($signed(_zz_when_Fp16Ops_l499_71) == $signed(10'h0));
  assign when_Fp16Ops_l501_11 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_71));
  assign _zz_when_Fp16Ops_l297_16 = _zz_when_Fp16Ops_l230_64[15];
  assign _zz_when_Fp16Ops_l230_67 = _zz_when_Fp16Ops_l230_64[14 : 10];
  assign _zz_when_Fp16Ops_l231_27 = _zz_when_Fp16Ops_l230_64[9 : 0];
  assign when_Fp16Ops_l230_27 = (_zz_when_Fp16Ops_l230_67 == 5'h0);
  assign when_Fp16Ops_l231_27 = (_zz_when_Fp16Ops_l231_27 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_27) begin
      if(when_Fp16Ops_l231_27) begin
        _zz_when_Fp16Ops_l297_15 = {_zz_when_Fp16Ops_l297_16,31'h0};
      end else begin
        _zz_when_Fp16Ops_l297_15 = {{_zz_when_Fp16Ops_l297_16,_zz__zz_when_Fp16Ops_l297_15},{_zz__zz_when_Fp16Ops_l297_15_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_27) begin
        _zz_when_Fp16Ops_l297_15 = {{{_zz_when_Fp16Ops_l297_16,8'hff},_zz_when_Fp16Ops_l231_27},13'h0};
      end else begin
        _zz_when_Fp16Ops_l297_15 = {{{_zz_when_Fp16Ops_l297_16,_zz__zz_when_Fp16Ops_l297_15_4},_zz_when_Fp16Ops_l231_27},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_292 = {6'd0, _zz_when_Fp16Ops_l231_27};
  assign _zz_when_Fp16Ops_l90_293 = _zz_when_Fp16Ops_l90_292[15 : 8];
  assign _zz_when_Fp16Ops_l90_294 = (_zz_when_Fp16Ops_l90_293 == 8'h0);
  assign _zz_when_Fp16Ops_l90_295 = (_zz_when_Fp16Ops_l90_294 ? _zz_when_Fp16Ops_l90_292[7 : 0] : _zz_when_Fp16Ops_l90_293);
  assign _zz_when_Fp16Ops_l90_296 = _zz_when_Fp16Ops_l90_295[7 : 4];
  assign _zz_when_Fp16Ops_l90_297 = (_zz_when_Fp16Ops_l90_296 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_298 = (_zz_when_Fp16Ops_l90_297 ? _zz_when_Fp16Ops_l90_295[3 : 0] : _zz_when_Fp16Ops_l90_296);
  assign when_Fp16Ops_l90_41 = _zz_when_Fp16Ops_l90_298[3];
  always @(*) begin
    if(when_Fp16Ops_l90_41) begin
      _zz_when_Fp16Ops_l297_17 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_41) begin
        _zz_when_Fp16Ops_l297_17 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_41) begin
          _zz_when_Fp16Ops_l297_17 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_41) begin
            _zz_when_Fp16Ops_l297_17 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l297_17 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_41 = _zz_when_Fp16Ops_l90_298[2];
  assign when_Fp16Ops_l94_41 = _zz_when_Fp16Ops_l90_298[1];
  assign when_Fp16Ops_l96_41 = _zz_when_Fp16Ops_l90_298[0];
  assign _zz_when_Fp16Ops_l297_18 = (_zz_when_Fp16Ops_l90_297 ? _zz__zz_when_Fp16Ops_l297_18 : _zz__zz_when_Fp16Ops_l297_18_2);
  assign _zz_when_Fp16Ops_l297_19 = (_zz__zz_when_Fp16Ops_l297_19 + 5'h01);
  assign when_Fp16Ops_l243_27 = (_zz_when_Fp16Ops_l230_67 == 5'h1f);
  assign _zz_when_Fp16Ops_l284_6 = accum_fp_3[31];
  assign _zz_when_Fp16Ops_l284_7 = _zz_when_Fp16Ops_l297_15[31];
  assign _zz_when_Fp16Ops_l323_12 = accum_fp_3[30 : 23];
  assign _zz_when_Fp16Ops_l323_13 = _zz_when_Fp16Ops_l297_15[30 : 23];
  assign when_Fp16Ops_l295_3 = (accum_fp_3[30 : 0] == 31'h0);
  assign when_Fp16Ops_l297_3 = (_zz_when_Fp16Ops_l297_15[30 : 0] == 31'h0);
  assign when_Fp16Ops_l289_3 = ((accum_fp_3[30 : 23] == 8'hff) && (accum_fp_3[22 : 0] == 23'h0));
  assign when_Fp16Ops_l291_3 = ((_zz_when_Fp16Ops_l297_15[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l297_15[22 : 0] == 23'h0));
  assign when_Fp16Ops_l280_3 = (((accum_fp_3[30 : 23] == 8'hff) && (accum_fp_3[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l297_15[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l297_15[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l280_3) begin
      _zz_accum_fp_3 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l283_3) begin
        if(when_Fp16Ops_l284_3) begin
          _zz_accum_fp_3 = 32'h7fc00000;
        end else begin
          _zz_accum_fp_3 = accum_fp_3;
        end
      end else begin
        if(when_Fp16Ops_l289_3) begin
          _zz_accum_fp_3 = accum_fp_3;
        end else begin
          if(when_Fp16Ops_l291_3) begin
            _zz_accum_fp_3 = _zz_when_Fp16Ops_l297_15;
          end else begin
            if(when_Fp16Ops_l293_3) begin
              _zz_accum_fp_3 = 32'h0;
            end else begin
              if(when_Fp16Ops_l295_3) begin
                _zz_accum_fp_3 = _zz_when_Fp16Ops_l297_15;
              end else begin
                if(when_Fp16Ops_l297_3) begin
                  _zz_accum_fp_3 = accum_fp_3;
                end else begin
                  if(when_Fp16Ops_l342_3) begin
                    _zz_accum_fp_3 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l395_3) begin
                      _zz_accum_fp_3 = {{_zz_when_Fp16Ops_l334_15,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l397_3) begin
                        _zz_accum_fp_3 = {_zz_when_Fp16Ops_l334_15,31'h0};
                      end else begin
                        _zz_accum_fp_3 = {{_zz_when_Fp16Ops_l334_15,_zz__zz_accum_fp_3},_zz_accum_fp_3_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l284_3 = (_zz_when_Fp16Ops_l284_6 != _zz_when_Fp16Ops_l284_7);
  assign _zz_when_Fp16Ops_l334_12 = {1'b1,accum_fp_3[22 : 0]};
  assign _zz_when_Fp16Ops_l334_13 = {1'b1,_zz_when_Fp16Ops_l297_15[22 : 0]};
  assign _zz_when_Fp16Ops_l334_14 = ((_zz_when_Fp16Ops_l323_12 < _zz_when_Fp16Ops_l323_13) || ((_zz_when_Fp16Ops_l323_13 == _zz_when_Fp16Ops_l323_12) && (_zz_when_Fp16Ops_l334_12 < _zz_when_Fp16Ops_l334_13)));
  assign _zz_when_Fp16Ops_l334_15 = (_zz_when_Fp16Ops_l334_14 ? _zz_when_Fp16Ops_l284_7 : _zz_when_Fp16Ops_l284_6);
  assign _zz_when_Fp16Ops_l323_14 = (_zz_when_Fp16Ops_l334_14 ? _zz_when_Fp16Ops_l323_13 : _zz_when_Fp16Ops_l323_12);
  assign _zz_when_Fp16Ops_l323_15 = (_zz_when_Fp16Ops_l323_14 - (_zz_when_Fp16Ops_l334_14 ? _zz_when_Fp16Ops_l323_12 : _zz_when_Fp16Ops_l323_13));
  assign _zz_when_Fp16Ops_l342_9 = {(_zz_when_Fp16Ops_l334_14 ? _zz_when_Fp16Ops_l334_13 : _zz_when_Fp16Ops_l334_12),2'b00};
  assign when_Fp16Ops_l323_3 = (8'h1a <= _zz_when_Fp16Ops_l323_15);
  always @(*) begin
    if(when_Fp16Ops_l323_3) begin
      _zz_when_Fp16Ops_l342_10 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l342_10 = ({(_zz_when_Fp16Ops_l334_14 ? _zz_when_Fp16Ops_l334_12 : _zz_when_Fp16Ops_l334_13),2'b00} >>> _zz_when_Fp16Ops_l323_15);
    end
  end

  assign when_Fp16Ops_l334_3 = (_zz_when_Fp16Ops_l334_15 != (_zz_when_Fp16Ops_l334_14 ? _zz_when_Fp16Ops_l284_6 : _zz_when_Fp16Ops_l284_7));
  always @(*) begin
    if(when_Fp16Ops_l334_3) begin
      _zz_when_Fp16Ops_l342_11 = (_zz__zz_when_Fp16Ops_l342_11 - _zz__zz_when_Fp16Ops_l342_11_1);
    end else begin
      _zz_when_Fp16Ops_l342_11 = (_zz__zz_when_Fp16Ops_l342_11_2 + _zz__zz_when_Fp16Ops_l342_11_3);
    end
  end

  assign when_Fp16Ops_l342_3 = (_zz_when_Fp16Ops_l342_11 == 27'h0);
  assign _zz_when_Fp16Ops_l372_33 = {21'd0, _zz_when_Fp16Ops_l342_11};
  assign _zz_when_Fp16Ops_l372_34 = _zz_when_Fp16Ops_l372_33[47 : 16];
  assign _zz_when_Fp16Ops_l372_35 = _zz_when_Fp16Ops_l372_34[31 : 16];
  assign _zz_when_Fp16Ops_l372_36 = (_zz_when_Fp16Ops_l372_35 == 16'h0);
  assign _zz_when_Fp16Ops_l90_299 = (_zz_when_Fp16Ops_l372_36 ? _zz_when_Fp16Ops_l372_34[15 : 0] : _zz_when_Fp16Ops_l372_35);
  assign _zz_when_Fp16Ops_l90_300 = _zz_when_Fp16Ops_l90_299[15 : 8];
  assign _zz_when_Fp16Ops_l90_301 = (_zz_when_Fp16Ops_l90_300 == 8'h0);
  assign _zz_when_Fp16Ops_l90_302 = (_zz_when_Fp16Ops_l90_301 ? _zz_when_Fp16Ops_l90_299[7 : 0] : _zz_when_Fp16Ops_l90_300);
  assign _zz_when_Fp16Ops_l90_303 = _zz_when_Fp16Ops_l90_302[7 : 4];
  assign _zz_when_Fp16Ops_l90_304 = (_zz_when_Fp16Ops_l90_303 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_305 = (_zz_when_Fp16Ops_l90_304 ? _zz_when_Fp16Ops_l90_302[3 : 0] : _zz_when_Fp16Ops_l90_303);
  assign when_Fp16Ops_l90_42 = _zz_when_Fp16Ops_l90_305[3];
  always @(*) begin
    if(when_Fp16Ops_l90_42) begin
      _zz_when_Fp16Ops_l372_37 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_42) begin
        _zz_when_Fp16Ops_l372_37 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_42) begin
          _zz_when_Fp16Ops_l372_37 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_42) begin
            _zz_when_Fp16Ops_l372_37 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_37 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_42 = _zz_when_Fp16Ops_l90_305[2];
  assign when_Fp16Ops_l94_42 = _zz_when_Fp16Ops_l90_305[1];
  assign when_Fp16Ops_l96_42 = _zz_when_Fp16Ops_l90_305[0];
  assign _zz_when_Fp16Ops_l372_38 = (_zz_when_Fp16Ops_l90_304 ? _zz__zz_when_Fp16Ops_l372_38 : _zz__zz_when_Fp16Ops_l372_38_2);
  assign _zz_when_Fp16Ops_l372_39 = (_zz_when_Fp16Ops_l90_301 ? _zz__zz_when_Fp16Ops_l372_39 : _zz__zz_when_Fp16Ops_l372_39_2);
  assign _zz_when_Fp16Ops_l90_306 = _zz_when_Fp16Ops_l372_33[15 : 0];
  assign _zz_when_Fp16Ops_l90_307 = _zz_when_Fp16Ops_l90_306[15 : 8];
  assign _zz_when_Fp16Ops_l372_40 = (_zz_when_Fp16Ops_l90_307 == 8'h0);
  assign _zz_when_Fp16Ops_l90_308 = (_zz_when_Fp16Ops_l372_40 ? _zz_when_Fp16Ops_l90_306[7 : 0] : _zz_when_Fp16Ops_l90_307);
  assign _zz_when_Fp16Ops_l90_309 = _zz_when_Fp16Ops_l90_308[7 : 4];
  assign _zz_when_Fp16Ops_l90_310 = (_zz_when_Fp16Ops_l90_309 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_311 = (_zz_when_Fp16Ops_l90_310 ? _zz_when_Fp16Ops_l90_308[3 : 0] : _zz_when_Fp16Ops_l90_309);
  assign when_Fp16Ops_l90_43 = _zz_when_Fp16Ops_l90_311[3];
  always @(*) begin
    if(when_Fp16Ops_l90_43) begin
      _zz_when_Fp16Ops_l372_41 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_43) begin
        _zz_when_Fp16Ops_l372_41 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_43) begin
          _zz_when_Fp16Ops_l372_41 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_43) begin
            _zz_when_Fp16Ops_l372_41 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_41 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_43 = _zz_when_Fp16Ops_l90_311[2];
  assign when_Fp16Ops_l94_43 = _zz_when_Fp16Ops_l90_311[1];
  assign when_Fp16Ops_l96_43 = _zz_when_Fp16Ops_l90_311[0];
  assign _zz_when_Fp16Ops_l372_42 = (_zz_when_Fp16Ops_l90_310 ? _zz__zz_when_Fp16Ops_l372_42 : _zz__zz_when_Fp16Ops_l372_42_2);
  assign _zz_when_Fp16Ops_l372_43 = (6'h2f - ((_zz_when_Fp16Ops_l372_34 == 32'h0) ? _zz__zz_when_Fp16Ops_l372_43 : (_zz_when_Fp16Ops_l372_36 ? _zz__zz_when_Fp16Ops_l372_43_6 : _zz__zz_when_Fp16Ops_l372_43_8)));
  assign when_Fp16Ops_l372_3 = (6'h19 < _zz_when_Fp16Ops_l372_43);
  always @(*) begin
    if(when_Fp16Ops_l372_3) begin
      _zz_when_Fp16Ops_l389_6 = (_zz_when_Fp16Ops_l342_11 >>> _zz__zz_when_Fp16Ops_l389_6);
    end else begin
      if(when_Fp16Ops_l374_3) begin
        _zz_when_Fp16Ops_l389_6 = (_zz_when_Fp16Ops_l342_11 <<< _zz__zz_when_Fp16Ops_l389_6_2);
      end else begin
        _zz_when_Fp16Ops_l389_6 = _zz_when_Fp16Ops_l342_11;
      end
    end
  end

  assign when_Fp16Ops_l374_3 = (_zz_when_Fp16Ops_l372_43 < 6'h19);
  assign _zz_when_Fp16Ops_l389_7 = (_zz__zz_when_Fp16Ops_l389_7 + _zz__zz_when_Fp16Ops_l389_7_2);
  assign when_Fp16Ops_l389_3 = _zz_when_Fp16Ops_l389_7[23];
  assign _zz_when_Fp16Ops_l395_3 = ($signed(_zz__zz_when_Fp16Ops_l395_3_1) + $signed(_zz__zz_when_Fp16Ops_l395_3_7));
  always @(*) begin
    if(when_Fp16Ops_l389_3) begin
      _zz_accum_fp_3_1 = 23'h0;
    end else begin
      _zz_accum_fp_3_1 = _zz_when_Fp16Ops_l389_7[22 : 0];
    end
  end

  assign when_Fp16Ops_l395_3 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l395_3));
  assign when_Fp16Ops_l397_3 = ($signed(_zz_when_Fp16Ops_l395_3) <= $signed(10'h0));
  assign when_Fp16Ops_l283_3 = (when_Fp16Ops_l289_3 && when_Fp16Ops_l291_3);
  assign when_Fp16Ops_l293_3 = (when_Fp16Ops_l295_3 && when_Fp16Ops_l297_3);
  assign when_MacArrayV2_l264_4 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l230_68 = (activeBuf ? _zz__zz_when_Fp16Ops_l230_68 : _zz__zz_when_Fp16Ops_l230_68_1);
  assign _zz_when_Fp16Ops_l546_121 = _zz_when_Fp16Ops_l230_68[15];
  assign _zz_when_Fp16Ops_l230_69 = _zz_when_Fp16Ops_l230_68[14 : 10];
  assign _zz_when_Fp16Ops_l231_28 = _zz_when_Fp16Ops_l230_68[9 : 0];
  assign when_Fp16Ops_l230_28 = (_zz_when_Fp16Ops_l230_69 == 5'h0);
  assign when_Fp16Ops_l231_28 = (_zz_when_Fp16Ops_l231_28 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_28) begin
      if(when_Fp16Ops_l231_28) begin
        _zz_when_Fp16Ops_l546_120 = {_zz_when_Fp16Ops_l546_121,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_120 = {{_zz_when_Fp16Ops_l546_121,_zz__zz_when_Fp16Ops_l546_120},{_zz__zz_when_Fp16Ops_l546_120_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_28) begin
        _zz_when_Fp16Ops_l546_120 = {{{_zz_when_Fp16Ops_l546_121,8'hff},_zz_when_Fp16Ops_l231_28},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_120 = {{{_zz_when_Fp16Ops_l546_121,_zz__zz_when_Fp16Ops_l546_120_4},_zz_when_Fp16Ops_l231_28},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_312 = {6'd0, _zz_when_Fp16Ops_l231_28};
  assign _zz_when_Fp16Ops_l90_313 = _zz_when_Fp16Ops_l90_312[15 : 8];
  assign _zz_when_Fp16Ops_l90_314 = (_zz_when_Fp16Ops_l90_313 == 8'h0);
  assign _zz_when_Fp16Ops_l90_315 = (_zz_when_Fp16Ops_l90_314 ? _zz_when_Fp16Ops_l90_312[7 : 0] : _zz_when_Fp16Ops_l90_313);
  assign _zz_when_Fp16Ops_l90_316 = _zz_when_Fp16Ops_l90_315[7 : 4];
  assign _zz_when_Fp16Ops_l90_317 = (_zz_when_Fp16Ops_l90_316 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_318 = (_zz_when_Fp16Ops_l90_317 ? _zz_when_Fp16Ops_l90_315[3 : 0] : _zz_when_Fp16Ops_l90_316);
  assign when_Fp16Ops_l90_44 = _zz_when_Fp16Ops_l90_318[3];
  always @(*) begin
    if(when_Fp16Ops_l90_44) begin
      _zz_when_Fp16Ops_l546_122 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_44) begin
        _zz_when_Fp16Ops_l546_122 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_44) begin
          _zz_when_Fp16Ops_l546_122 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_44) begin
            _zz_when_Fp16Ops_l546_122 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_122 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_44 = _zz_when_Fp16Ops_l90_318[2];
  assign when_Fp16Ops_l94_44 = _zz_when_Fp16Ops_l90_318[1];
  assign when_Fp16Ops_l96_44 = _zz_when_Fp16Ops_l90_318[0];
  assign _zz_when_Fp16Ops_l546_123 = (_zz_when_Fp16Ops_l90_317 ? _zz__zz_when_Fp16Ops_l546_123 : _zz__zz_when_Fp16Ops_l546_123_2);
  assign _zz_when_Fp16Ops_l546_124 = (_zz__zz_when_Fp16Ops_l546_124 + 5'h01);
  assign when_Fp16Ops_l243_28 = (_zz_when_Fp16Ops_l230_69 == 5'h1f);
  assign _zz_when_Fp16Ops_l546_126 = act_fp16[15];
  assign _zz_when_Fp16Ops_l230_70 = act_fp16[14 : 10];
  assign _zz_when_Fp16Ops_l231_29 = act_fp16[9 : 0];
  assign when_Fp16Ops_l230_29 = (_zz_when_Fp16Ops_l230_70 == 5'h0);
  assign when_Fp16Ops_l231_29 = (_zz_when_Fp16Ops_l231_29 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_29) begin
      if(when_Fp16Ops_l231_29) begin
        _zz_when_Fp16Ops_l546_125 = {_zz_when_Fp16Ops_l546_126,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_125 = {{_zz_when_Fp16Ops_l546_126,_zz__zz_when_Fp16Ops_l546_125},{_zz__zz_when_Fp16Ops_l546_125_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_29) begin
        _zz_when_Fp16Ops_l546_125 = {{{_zz_when_Fp16Ops_l546_126,8'hff},_zz_when_Fp16Ops_l231_29},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_125 = {{{_zz_when_Fp16Ops_l546_126,_zz__zz_when_Fp16Ops_l546_125_4},_zz_when_Fp16Ops_l231_29},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_319 = {6'd0, _zz_when_Fp16Ops_l231_29};
  assign _zz_when_Fp16Ops_l90_320 = _zz_when_Fp16Ops_l90_319[15 : 8];
  assign _zz_when_Fp16Ops_l90_321 = (_zz_when_Fp16Ops_l90_320 == 8'h0);
  assign _zz_when_Fp16Ops_l90_322 = (_zz_when_Fp16Ops_l90_321 ? _zz_when_Fp16Ops_l90_319[7 : 0] : _zz_when_Fp16Ops_l90_320);
  assign _zz_when_Fp16Ops_l90_323 = _zz_when_Fp16Ops_l90_322[7 : 4];
  assign _zz_when_Fp16Ops_l90_324 = (_zz_when_Fp16Ops_l90_323 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_325 = (_zz_when_Fp16Ops_l90_324 ? _zz_when_Fp16Ops_l90_322[3 : 0] : _zz_when_Fp16Ops_l90_323);
  assign when_Fp16Ops_l90_45 = _zz_when_Fp16Ops_l90_325[3];
  always @(*) begin
    if(when_Fp16Ops_l90_45) begin
      _zz_when_Fp16Ops_l546_127 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_45) begin
        _zz_when_Fp16Ops_l546_127 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_45) begin
          _zz_when_Fp16Ops_l546_127 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_45) begin
            _zz_when_Fp16Ops_l546_127 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_127 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_45 = _zz_when_Fp16Ops_l90_325[2];
  assign when_Fp16Ops_l94_45 = _zz_when_Fp16Ops_l90_325[1];
  assign when_Fp16Ops_l96_45 = _zz_when_Fp16Ops_l90_325[0];
  assign _zz_when_Fp16Ops_l546_128 = (_zz_when_Fp16Ops_l90_324 ? _zz__zz_when_Fp16Ops_l546_128 : _zz__zz_when_Fp16Ops_l546_128_2);
  assign _zz_when_Fp16Ops_l546_129 = (_zz__zz_when_Fp16Ops_l546_129 + 5'h01);
  assign when_Fp16Ops_l243_29 = (_zz_when_Fp16Ops_l230_70 == 5'h1f);
  assign _zz_when_Fp16Ops_l496_37 = (_zz_when_Fp16Ops_l546_120[31] ^ _zz_when_Fp16Ops_l546_125[31]);
  assign when_Fp16Ops_l546_12 = (((_zz_when_Fp16Ops_l546_120[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_120[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l546_125[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_125[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l546_12) begin
      _zz_when_Fp16Ops_l496_36 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l548_12) begin
        _zz_when_Fp16Ops_l496_36 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l550_12) begin
          _zz_when_Fp16Ops_l496_36 = {{_zz_when_Fp16Ops_l496_37,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l552_12) begin
            _zz_when_Fp16Ops_l496_36 = {_zz_when_Fp16Ops_l496_37,31'h0};
          end else begin
            if(when_Fp16Ops_l584_12) begin
              _zz_when_Fp16Ops_l496_36 = {{_zz_when_Fp16Ops_l496_37,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l586_12) begin
                _zz_when_Fp16Ops_l496_36 = {_zz_when_Fp16Ops_l496_37,31'h0};
              end else begin
                _zz_when_Fp16Ops_l496_36 = {{_zz_when_Fp16Ops_l496_37,_zz__zz_when_Fp16Ops_l496_36},_zz_when_Fp16Ops_l496_38};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l568_12 = ({1'b1,_zz_when_Fp16Ops_l546_120[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l546_125[22 : 0]});
  assign when_Fp16Ops_l568_12 = _zz_when_Fp16Ops_l568_12[47];
  always @(*) begin
    if(when_Fp16Ops_l568_12) begin
      _zz_when_Fp16Ops_l581_36 = _zz_when_Fp16Ops_l568_12[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l581_36 = _zz_when_Fp16Ops_l568_12[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l568_12) begin
      _zz_when_Fp16Ops_l581_37 = _zz_when_Fp16Ops_l568_12[23];
    end else begin
      _zz_when_Fp16Ops_l581_37 = _zz_when_Fp16Ops_l568_12[22];
    end
  end

  assign _zz_when_Fp16Ops_l581_38 = (_zz__zz_when_Fp16Ops_l581_38 + _zz__zz_when_Fp16Ops_l581_38_1);
  assign when_Fp16Ops_l581_12 = _zz_when_Fp16Ops_l581_38[23];
  assign _zz_when_Fp16Ops_l584_12 = ($signed(_zz__zz_when_Fp16Ops_l584_12_1) + $signed(_zz__zz_when_Fp16Ops_l584_12_13));
  always @(*) begin
    if(when_Fp16Ops_l581_12) begin
      _zz_when_Fp16Ops_l496_38 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l496_38 = _zz_when_Fp16Ops_l581_38[22 : 0];
    end
  end

  assign when_Fp16Ops_l584_12 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l584_12));
  assign when_Fp16Ops_l586_12 = ($signed(_zz_when_Fp16Ops_l584_12) <= $signed(10'h0));
  assign when_Fp16Ops_l548_12 = ((((_zz_when_Fp16Ops_l546_120[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_120[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l546_125[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l546_120[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l546_125[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_125[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l550_12 = (((_zz_when_Fp16Ops_l546_120[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_120[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l546_125[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_125[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l552_12 = ((_zz_when_Fp16Ops_l546_120[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l546_125[30 : 0] == 31'h0));
  assign _zz_when_Fp16Ops_l230_72 = _zz_when_Fp16Ops_l496_36[31];
  assign _zz_when_Fp16Ops_l499_72 = {1'b1,_zz_when_Fp16Ops_l496_36[22 : 0]};
  assign _zz_when_Fp16Ops_l473_12 = ($signed(_zz__zz_when_Fp16Ops_l473_12) - $signed(10'h070));
  assign when_Fp16Ops_l473_12 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_12));
  assign when_Fp16Ops_l461_12 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_12)) && ($signed(_zz_when_Fp16Ops_l473_12) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_12 = (($signed(_zz_when_Fp16Ops_l473_12) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_12)));
  assign _zz_when_Fp16Ops_l499_73 = {8'h0,_zz_when_Fp16Ops_l499_72};
  assign _zz_when_Fp16Ops_l499_74 = (_zz__zz_when_Fp16Ops_l499_74 - 5'h02);
  assign _zz_when_Fp16Ops_l499_75 = (_zz_when_Fp16Ops_l499_73 >>> _zz_when_Fp16Ops_l499_74);
  always @(*) begin
    if(when_Fp16Ops_l461_12) begin
      _zz_when_Fp16Ops_l499_76 = _zz_when_Fp16Ops_l499_72[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_12) begin
        _zz_when_Fp16Ops_l499_76 = _zz_when_Fp16Ops_l499_75[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_12) begin
          _zz_when_Fp16Ops_l499_76 = 10'h0;
        end else begin
          _zz_when_Fp16Ops_l499_76 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_12) begin
      _zz_when_Fp16Ops_l499_77 = _zz_when_Fp16Ops_l499_72[12];
    end else begin
      if(when_Fp16Ops_l467_12) begin
        _zz_when_Fp16Ops_l499_77 = _zz_when_Fp16Ops_l499_75[1];
      end else begin
        if(when_Fp16Ops_l473_12) begin
          _zz_when_Fp16Ops_l499_77 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l499_77 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_12) begin
      _zz_when_Fp16Ops_l499_78 = _zz_when_Fp16Ops_l499_72[11];
    end else begin
      if(when_Fp16Ops_l467_12) begin
        _zz_when_Fp16Ops_l499_78 = _zz_when_Fp16Ops_l499_75[0];
      end else begin
        if(when_Fp16Ops_l473_12) begin
          _zz_when_Fp16Ops_l499_78 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l499_78 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_12) begin
      _zz_when_Fp16Ops_l499_79 = (|_zz_when_Fp16Ops_l499_72[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_12) begin
        _zz_when_Fp16Ops_l499_79 = (|(_zz_when_Fp16Ops_l499_73 & _zz__zz_when_Fp16Ops_l499_79[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_12) begin
          _zz_when_Fp16Ops_l499_79 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l499_79 = (|_zz_when_Fp16Ops_l499_72);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_12) begin
      _zz_when_Fp16Ops_l499_80 = _zz_when_Fp16Ops_l473_12;
    end else begin
      if(when_Fp16Ops_l467_12) begin
        _zz_when_Fp16Ops_l499_80 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_12) begin
          _zz_when_Fp16Ops_l499_80 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_80 = 10'h0;
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l499_81 = (_zz__zz_when_Fp16Ops_l499_81 + _zz__zz_when_Fp16Ops_l499_81_1);
  assign _zz_when_Fp16Ops_l499_82 = _zz_when_Fp16Ops_l499_81[10];
  assign _zz_when_Fp16Ops_l499_83 = ($signed(_zz_when_Fp16Ops_l499_80) + $signed(_zz__zz_when_Fp16Ops_l499_83));
  assign _zz_when_Fp16Ops_l230_73 = (_zz_when_Fp16Ops_l499_82 ? 10'h0 : _zz_when_Fp16Ops_l499_81[9 : 0]);
  assign when_Fp16Ops_l496_12 = ((_zz_when_Fp16Ops_l496_36[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_36[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_12) begin
      _zz_when_Fp16Ops_l230_71 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_12) begin
        _zz_when_Fp16Ops_l230_71 = {{_zz_when_Fp16Ops_l230_72,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_12) begin
          _zz_when_Fp16Ops_l230_71 = {_zz_when_Fp16Ops_l230_72,15'h0};
        end else begin
          if(when_Fp16Ops_l499_12) begin
            _zz_when_Fp16Ops_l230_71 = {{_zz_when_Fp16Ops_l230_72,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_12) begin
              _zz_when_Fp16Ops_l230_71 = {{_zz_when_Fp16Ops_l230_72,5'h0},_zz_when_Fp16Ops_l230_73};
            end else begin
              if(when_Fp16Ops_l501_12) begin
                _zz_when_Fp16Ops_l230_71 = {{_zz_when_Fp16Ops_l230_72,_zz__zz_when_Fp16Ops_l230_71},_zz_when_Fp16Ops_l230_73};
              end else begin
                _zz_when_Fp16Ops_l230_71 = {_zz_when_Fp16Ops_l230_72,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_12 = ((_zz_when_Fp16Ops_l496_36[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_36[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_12 = (_zz_when_Fp16Ops_l496_36[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_12 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_83));
  assign when_Fp16Ops_l500_12 = ($signed(_zz_when_Fp16Ops_l499_83) == $signed(10'h0));
  assign when_Fp16Ops_l501_12 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_83));
  assign _zz_when_Fp16Ops_l297_21 = _zz_when_Fp16Ops_l230_71[15];
  assign _zz_when_Fp16Ops_l230_74 = _zz_when_Fp16Ops_l230_71[14 : 10];
  assign _zz_when_Fp16Ops_l231_30 = _zz_when_Fp16Ops_l230_71[9 : 0];
  assign when_Fp16Ops_l230_30 = (_zz_when_Fp16Ops_l230_74 == 5'h0);
  assign when_Fp16Ops_l231_30 = (_zz_when_Fp16Ops_l231_30 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_30) begin
      if(when_Fp16Ops_l231_30) begin
        _zz_when_Fp16Ops_l297_20 = {_zz_when_Fp16Ops_l297_21,31'h0};
      end else begin
        _zz_when_Fp16Ops_l297_20 = {{_zz_when_Fp16Ops_l297_21,_zz__zz_when_Fp16Ops_l297_20},{_zz__zz_when_Fp16Ops_l297_20_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_30) begin
        _zz_when_Fp16Ops_l297_20 = {{{_zz_when_Fp16Ops_l297_21,8'hff},_zz_when_Fp16Ops_l231_30},13'h0};
      end else begin
        _zz_when_Fp16Ops_l297_20 = {{{_zz_when_Fp16Ops_l297_21,_zz__zz_when_Fp16Ops_l297_20_4},_zz_when_Fp16Ops_l231_30},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_326 = {6'd0, _zz_when_Fp16Ops_l231_30};
  assign _zz_when_Fp16Ops_l90_327 = _zz_when_Fp16Ops_l90_326[15 : 8];
  assign _zz_when_Fp16Ops_l90_328 = (_zz_when_Fp16Ops_l90_327 == 8'h0);
  assign _zz_when_Fp16Ops_l90_329 = (_zz_when_Fp16Ops_l90_328 ? _zz_when_Fp16Ops_l90_326[7 : 0] : _zz_when_Fp16Ops_l90_327);
  assign _zz_when_Fp16Ops_l90_330 = _zz_when_Fp16Ops_l90_329[7 : 4];
  assign _zz_when_Fp16Ops_l90_331 = (_zz_when_Fp16Ops_l90_330 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_332 = (_zz_when_Fp16Ops_l90_331 ? _zz_when_Fp16Ops_l90_329[3 : 0] : _zz_when_Fp16Ops_l90_330);
  assign when_Fp16Ops_l90_46 = _zz_when_Fp16Ops_l90_332[3];
  always @(*) begin
    if(when_Fp16Ops_l90_46) begin
      _zz_when_Fp16Ops_l297_22 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_46) begin
        _zz_when_Fp16Ops_l297_22 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_46) begin
          _zz_when_Fp16Ops_l297_22 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_46) begin
            _zz_when_Fp16Ops_l297_22 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l297_22 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_46 = _zz_when_Fp16Ops_l90_332[2];
  assign when_Fp16Ops_l94_46 = _zz_when_Fp16Ops_l90_332[1];
  assign when_Fp16Ops_l96_46 = _zz_when_Fp16Ops_l90_332[0];
  assign _zz_when_Fp16Ops_l297_23 = (_zz_when_Fp16Ops_l90_331 ? _zz__zz_when_Fp16Ops_l297_23 : _zz__zz_when_Fp16Ops_l297_23_2);
  assign _zz_when_Fp16Ops_l297_24 = (_zz__zz_when_Fp16Ops_l297_24 + 5'h01);
  assign when_Fp16Ops_l243_30 = (_zz_when_Fp16Ops_l230_74 == 5'h1f);
  assign _zz_when_Fp16Ops_l284_8 = accum_fp_4[31];
  assign _zz_when_Fp16Ops_l284_9 = _zz_when_Fp16Ops_l297_20[31];
  assign _zz_when_Fp16Ops_l323_16 = accum_fp_4[30 : 23];
  assign _zz_when_Fp16Ops_l323_17 = _zz_when_Fp16Ops_l297_20[30 : 23];
  assign when_Fp16Ops_l295_4 = (accum_fp_4[30 : 0] == 31'h0);
  assign when_Fp16Ops_l297_4 = (_zz_when_Fp16Ops_l297_20[30 : 0] == 31'h0);
  assign when_Fp16Ops_l289_4 = ((accum_fp_4[30 : 23] == 8'hff) && (accum_fp_4[22 : 0] == 23'h0));
  assign when_Fp16Ops_l291_4 = ((_zz_when_Fp16Ops_l297_20[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l297_20[22 : 0] == 23'h0));
  assign when_Fp16Ops_l280_4 = (((accum_fp_4[30 : 23] == 8'hff) && (accum_fp_4[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l297_20[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l297_20[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l280_4) begin
      _zz_accum_fp_4 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l283_4) begin
        if(when_Fp16Ops_l284_4) begin
          _zz_accum_fp_4 = 32'h7fc00000;
        end else begin
          _zz_accum_fp_4 = accum_fp_4;
        end
      end else begin
        if(when_Fp16Ops_l289_4) begin
          _zz_accum_fp_4 = accum_fp_4;
        end else begin
          if(when_Fp16Ops_l291_4) begin
            _zz_accum_fp_4 = _zz_when_Fp16Ops_l297_20;
          end else begin
            if(when_Fp16Ops_l293_4) begin
              _zz_accum_fp_4 = 32'h0;
            end else begin
              if(when_Fp16Ops_l295_4) begin
                _zz_accum_fp_4 = _zz_when_Fp16Ops_l297_20;
              end else begin
                if(when_Fp16Ops_l297_4) begin
                  _zz_accum_fp_4 = accum_fp_4;
                end else begin
                  if(when_Fp16Ops_l342_4) begin
                    _zz_accum_fp_4 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l395_4) begin
                      _zz_accum_fp_4 = {{_zz_when_Fp16Ops_l334_19,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l397_4) begin
                        _zz_accum_fp_4 = {_zz_when_Fp16Ops_l334_19,31'h0};
                      end else begin
                        _zz_accum_fp_4 = {{_zz_when_Fp16Ops_l334_19,_zz__zz_accum_fp_4},_zz_accum_fp_4_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l284_4 = (_zz_when_Fp16Ops_l284_8 != _zz_when_Fp16Ops_l284_9);
  assign _zz_when_Fp16Ops_l334_16 = {1'b1,accum_fp_4[22 : 0]};
  assign _zz_when_Fp16Ops_l334_17 = {1'b1,_zz_when_Fp16Ops_l297_20[22 : 0]};
  assign _zz_when_Fp16Ops_l334_18 = ((_zz_when_Fp16Ops_l323_16 < _zz_when_Fp16Ops_l323_17) || ((_zz_when_Fp16Ops_l323_17 == _zz_when_Fp16Ops_l323_16) && (_zz_when_Fp16Ops_l334_16 < _zz_when_Fp16Ops_l334_17)));
  assign _zz_when_Fp16Ops_l334_19 = (_zz_when_Fp16Ops_l334_18 ? _zz_when_Fp16Ops_l284_9 : _zz_when_Fp16Ops_l284_8);
  assign _zz_when_Fp16Ops_l323_18 = (_zz_when_Fp16Ops_l334_18 ? _zz_when_Fp16Ops_l323_17 : _zz_when_Fp16Ops_l323_16);
  assign _zz_when_Fp16Ops_l323_19 = (_zz_when_Fp16Ops_l323_18 - (_zz_when_Fp16Ops_l334_18 ? _zz_when_Fp16Ops_l323_16 : _zz_when_Fp16Ops_l323_17));
  assign _zz_when_Fp16Ops_l342_12 = {(_zz_when_Fp16Ops_l334_18 ? _zz_when_Fp16Ops_l334_17 : _zz_when_Fp16Ops_l334_16),2'b00};
  assign when_Fp16Ops_l323_4 = (8'h1a <= _zz_when_Fp16Ops_l323_19);
  always @(*) begin
    if(when_Fp16Ops_l323_4) begin
      _zz_when_Fp16Ops_l342_13 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l342_13 = ({(_zz_when_Fp16Ops_l334_18 ? _zz_when_Fp16Ops_l334_16 : _zz_when_Fp16Ops_l334_17),2'b00} >>> _zz_when_Fp16Ops_l323_19);
    end
  end

  assign when_Fp16Ops_l334_4 = (_zz_when_Fp16Ops_l334_19 != (_zz_when_Fp16Ops_l334_18 ? _zz_when_Fp16Ops_l284_8 : _zz_when_Fp16Ops_l284_9));
  always @(*) begin
    if(when_Fp16Ops_l334_4) begin
      _zz_when_Fp16Ops_l342_14 = (_zz__zz_when_Fp16Ops_l342_14 - _zz__zz_when_Fp16Ops_l342_14_1);
    end else begin
      _zz_when_Fp16Ops_l342_14 = (_zz__zz_when_Fp16Ops_l342_14_2 + _zz__zz_when_Fp16Ops_l342_14_3);
    end
  end

  assign when_Fp16Ops_l342_4 = (_zz_when_Fp16Ops_l342_14 == 27'h0);
  assign _zz_when_Fp16Ops_l372_44 = {21'd0, _zz_when_Fp16Ops_l342_14};
  assign _zz_when_Fp16Ops_l372_45 = _zz_when_Fp16Ops_l372_44[47 : 16];
  assign _zz_when_Fp16Ops_l372_46 = _zz_when_Fp16Ops_l372_45[31 : 16];
  assign _zz_when_Fp16Ops_l372_47 = (_zz_when_Fp16Ops_l372_46 == 16'h0);
  assign _zz_when_Fp16Ops_l90_333 = (_zz_when_Fp16Ops_l372_47 ? _zz_when_Fp16Ops_l372_45[15 : 0] : _zz_when_Fp16Ops_l372_46);
  assign _zz_when_Fp16Ops_l90_334 = _zz_when_Fp16Ops_l90_333[15 : 8];
  assign _zz_when_Fp16Ops_l90_335 = (_zz_when_Fp16Ops_l90_334 == 8'h0);
  assign _zz_when_Fp16Ops_l90_336 = (_zz_when_Fp16Ops_l90_335 ? _zz_when_Fp16Ops_l90_333[7 : 0] : _zz_when_Fp16Ops_l90_334);
  assign _zz_when_Fp16Ops_l90_337 = _zz_when_Fp16Ops_l90_336[7 : 4];
  assign _zz_when_Fp16Ops_l90_338 = (_zz_when_Fp16Ops_l90_337 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_339 = (_zz_when_Fp16Ops_l90_338 ? _zz_when_Fp16Ops_l90_336[3 : 0] : _zz_when_Fp16Ops_l90_337);
  assign when_Fp16Ops_l90_47 = _zz_when_Fp16Ops_l90_339[3];
  always @(*) begin
    if(when_Fp16Ops_l90_47) begin
      _zz_when_Fp16Ops_l372_48 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_47) begin
        _zz_when_Fp16Ops_l372_48 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_47) begin
          _zz_when_Fp16Ops_l372_48 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_47) begin
            _zz_when_Fp16Ops_l372_48 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_48 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_47 = _zz_when_Fp16Ops_l90_339[2];
  assign when_Fp16Ops_l94_47 = _zz_when_Fp16Ops_l90_339[1];
  assign when_Fp16Ops_l96_47 = _zz_when_Fp16Ops_l90_339[0];
  assign _zz_when_Fp16Ops_l372_49 = (_zz_when_Fp16Ops_l90_338 ? _zz__zz_when_Fp16Ops_l372_49 : _zz__zz_when_Fp16Ops_l372_49_2);
  assign _zz_when_Fp16Ops_l372_50 = (_zz_when_Fp16Ops_l90_335 ? _zz__zz_when_Fp16Ops_l372_50 : _zz__zz_when_Fp16Ops_l372_50_2);
  assign _zz_when_Fp16Ops_l90_340 = _zz_when_Fp16Ops_l372_44[15 : 0];
  assign _zz_when_Fp16Ops_l90_341 = _zz_when_Fp16Ops_l90_340[15 : 8];
  assign _zz_when_Fp16Ops_l372_51 = (_zz_when_Fp16Ops_l90_341 == 8'h0);
  assign _zz_when_Fp16Ops_l90_342 = (_zz_when_Fp16Ops_l372_51 ? _zz_when_Fp16Ops_l90_340[7 : 0] : _zz_when_Fp16Ops_l90_341);
  assign _zz_when_Fp16Ops_l90_343 = _zz_when_Fp16Ops_l90_342[7 : 4];
  assign _zz_when_Fp16Ops_l90_344 = (_zz_when_Fp16Ops_l90_343 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_345 = (_zz_when_Fp16Ops_l90_344 ? _zz_when_Fp16Ops_l90_342[3 : 0] : _zz_when_Fp16Ops_l90_343);
  assign when_Fp16Ops_l90_48 = _zz_when_Fp16Ops_l90_345[3];
  always @(*) begin
    if(when_Fp16Ops_l90_48) begin
      _zz_when_Fp16Ops_l372_52 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_48) begin
        _zz_when_Fp16Ops_l372_52 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_48) begin
          _zz_when_Fp16Ops_l372_52 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_48) begin
            _zz_when_Fp16Ops_l372_52 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_52 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_48 = _zz_when_Fp16Ops_l90_345[2];
  assign when_Fp16Ops_l94_48 = _zz_when_Fp16Ops_l90_345[1];
  assign when_Fp16Ops_l96_48 = _zz_when_Fp16Ops_l90_345[0];
  assign _zz_when_Fp16Ops_l372_53 = (_zz_when_Fp16Ops_l90_344 ? _zz__zz_when_Fp16Ops_l372_53 : _zz__zz_when_Fp16Ops_l372_53_2);
  assign _zz_when_Fp16Ops_l372_54 = (6'h2f - ((_zz_when_Fp16Ops_l372_45 == 32'h0) ? _zz__zz_when_Fp16Ops_l372_54 : (_zz_when_Fp16Ops_l372_47 ? _zz__zz_when_Fp16Ops_l372_54_6 : _zz__zz_when_Fp16Ops_l372_54_8)));
  assign when_Fp16Ops_l372_4 = (6'h19 < _zz_when_Fp16Ops_l372_54);
  always @(*) begin
    if(when_Fp16Ops_l372_4) begin
      _zz_when_Fp16Ops_l389_8 = (_zz_when_Fp16Ops_l342_14 >>> _zz__zz_when_Fp16Ops_l389_8);
    end else begin
      if(when_Fp16Ops_l374_4) begin
        _zz_when_Fp16Ops_l389_8 = (_zz_when_Fp16Ops_l342_14 <<< _zz__zz_when_Fp16Ops_l389_8_2);
      end else begin
        _zz_when_Fp16Ops_l389_8 = _zz_when_Fp16Ops_l342_14;
      end
    end
  end

  assign when_Fp16Ops_l374_4 = (_zz_when_Fp16Ops_l372_54 < 6'h19);
  assign _zz_when_Fp16Ops_l389_9 = (_zz__zz_when_Fp16Ops_l389_9 + _zz__zz_when_Fp16Ops_l389_9_2);
  assign when_Fp16Ops_l389_4 = _zz_when_Fp16Ops_l389_9[23];
  assign _zz_when_Fp16Ops_l395_4 = ($signed(_zz__zz_when_Fp16Ops_l395_4_1) + $signed(_zz__zz_when_Fp16Ops_l395_4_7));
  always @(*) begin
    if(when_Fp16Ops_l389_4) begin
      _zz_accum_fp_4_1 = 23'h0;
    end else begin
      _zz_accum_fp_4_1 = _zz_when_Fp16Ops_l389_9[22 : 0];
    end
  end

  assign when_Fp16Ops_l395_4 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l395_4));
  assign when_Fp16Ops_l397_4 = ($signed(_zz_when_Fp16Ops_l395_4) <= $signed(10'h0));
  assign when_Fp16Ops_l283_4 = (when_Fp16Ops_l289_4 && when_Fp16Ops_l291_4);
  assign when_Fp16Ops_l293_4 = (when_Fp16Ops_l295_4 && when_Fp16Ops_l297_4);
  assign when_MacArrayV2_l264_5 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l230_75 = (activeBuf ? _zz__zz_when_Fp16Ops_l230_75 : _zz__zz_when_Fp16Ops_l230_75_1);
  assign _zz_when_Fp16Ops_l546_131 = _zz_when_Fp16Ops_l230_75[15];
  assign _zz_when_Fp16Ops_l230_76 = _zz_when_Fp16Ops_l230_75[14 : 10];
  assign _zz_when_Fp16Ops_l231_31 = _zz_when_Fp16Ops_l230_75[9 : 0];
  assign when_Fp16Ops_l230_31 = (_zz_when_Fp16Ops_l230_76 == 5'h0);
  assign when_Fp16Ops_l231_31 = (_zz_when_Fp16Ops_l231_31 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_31) begin
      if(when_Fp16Ops_l231_31) begin
        _zz_when_Fp16Ops_l546_130 = {_zz_when_Fp16Ops_l546_131,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_130 = {{_zz_when_Fp16Ops_l546_131,_zz__zz_when_Fp16Ops_l546_130},{_zz__zz_when_Fp16Ops_l546_130_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_31) begin
        _zz_when_Fp16Ops_l546_130 = {{{_zz_when_Fp16Ops_l546_131,8'hff},_zz_when_Fp16Ops_l231_31},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_130 = {{{_zz_when_Fp16Ops_l546_131,_zz__zz_when_Fp16Ops_l546_130_4},_zz_when_Fp16Ops_l231_31},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_346 = {6'd0, _zz_when_Fp16Ops_l231_31};
  assign _zz_when_Fp16Ops_l90_347 = _zz_when_Fp16Ops_l90_346[15 : 8];
  assign _zz_when_Fp16Ops_l90_348 = (_zz_when_Fp16Ops_l90_347 == 8'h0);
  assign _zz_when_Fp16Ops_l90_349 = (_zz_when_Fp16Ops_l90_348 ? _zz_when_Fp16Ops_l90_346[7 : 0] : _zz_when_Fp16Ops_l90_347);
  assign _zz_when_Fp16Ops_l90_350 = _zz_when_Fp16Ops_l90_349[7 : 4];
  assign _zz_when_Fp16Ops_l90_351 = (_zz_when_Fp16Ops_l90_350 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_352 = (_zz_when_Fp16Ops_l90_351 ? _zz_when_Fp16Ops_l90_349[3 : 0] : _zz_when_Fp16Ops_l90_350);
  assign when_Fp16Ops_l90_49 = _zz_when_Fp16Ops_l90_352[3];
  always @(*) begin
    if(when_Fp16Ops_l90_49) begin
      _zz_when_Fp16Ops_l546_132 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_49) begin
        _zz_when_Fp16Ops_l546_132 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_49) begin
          _zz_when_Fp16Ops_l546_132 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_49) begin
            _zz_when_Fp16Ops_l546_132 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_132 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_49 = _zz_when_Fp16Ops_l90_352[2];
  assign when_Fp16Ops_l94_49 = _zz_when_Fp16Ops_l90_352[1];
  assign when_Fp16Ops_l96_49 = _zz_when_Fp16Ops_l90_352[0];
  assign _zz_when_Fp16Ops_l546_133 = (_zz_when_Fp16Ops_l90_351 ? _zz__zz_when_Fp16Ops_l546_133 : _zz__zz_when_Fp16Ops_l546_133_2);
  assign _zz_when_Fp16Ops_l546_134 = (_zz__zz_when_Fp16Ops_l546_134 + 5'h01);
  assign when_Fp16Ops_l243_31 = (_zz_when_Fp16Ops_l230_76 == 5'h1f);
  assign _zz_when_Fp16Ops_l546_136 = act_fp16[15];
  assign _zz_when_Fp16Ops_l230_77 = act_fp16[14 : 10];
  assign _zz_when_Fp16Ops_l231_32 = act_fp16[9 : 0];
  assign when_Fp16Ops_l230_32 = (_zz_when_Fp16Ops_l230_77 == 5'h0);
  assign when_Fp16Ops_l231_32 = (_zz_when_Fp16Ops_l231_32 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_32) begin
      if(when_Fp16Ops_l231_32) begin
        _zz_when_Fp16Ops_l546_135 = {_zz_when_Fp16Ops_l546_136,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_135 = {{_zz_when_Fp16Ops_l546_136,_zz__zz_when_Fp16Ops_l546_135},{_zz__zz_when_Fp16Ops_l546_135_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_32) begin
        _zz_when_Fp16Ops_l546_135 = {{{_zz_when_Fp16Ops_l546_136,8'hff},_zz_when_Fp16Ops_l231_32},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_135 = {{{_zz_when_Fp16Ops_l546_136,_zz__zz_when_Fp16Ops_l546_135_4},_zz_when_Fp16Ops_l231_32},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_353 = {6'd0, _zz_when_Fp16Ops_l231_32};
  assign _zz_when_Fp16Ops_l90_354 = _zz_when_Fp16Ops_l90_353[15 : 8];
  assign _zz_when_Fp16Ops_l90_355 = (_zz_when_Fp16Ops_l90_354 == 8'h0);
  assign _zz_when_Fp16Ops_l90_356 = (_zz_when_Fp16Ops_l90_355 ? _zz_when_Fp16Ops_l90_353[7 : 0] : _zz_when_Fp16Ops_l90_354);
  assign _zz_when_Fp16Ops_l90_357 = _zz_when_Fp16Ops_l90_356[7 : 4];
  assign _zz_when_Fp16Ops_l90_358 = (_zz_when_Fp16Ops_l90_357 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_359 = (_zz_when_Fp16Ops_l90_358 ? _zz_when_Fp16Ops_l90_356[3 : 0] : _zz_when_Fp16Ops_l90_357);
  assign when_Fp16Ops_l90_50 = _zz_when_Fp16Ops_l90_359[3];
  always @(*) begin
    if(when_Fp16Ops_l90_50) begin
      _zz_when_Fp16Ops_l546_137 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_50) begin
        _zz_when_Fp16Ops_l546_137 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_50) begin
          _zz_when_Fp16Ops_l546_137 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_50) begin
            _zz_when_Fp16Ops_l546_137 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_137 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_50 = _zz_when_Fp16Ops_l90_359[2];
  assign when_Fp16Ops_l94_50 = _zz_when_Fp16Ops_l90_359[1];
  assign when_Fp16Ops_l96_50 = _zz_when_Fp16Ops_l90_359[0];
  assign _zz_when_Fp16Ops_l546_138 = (_zz_when_Fp16Ops_l90_358 ? _zz__zz_when_Fp16Ops_l546_138 : _zz__zz_when_Fp16Ops_l546_138_2);
  assign _zz_when_Fp16Ops_l546_139 = (_zz__zz_when_Fp16Ops_l546_139 + 5'h01);
  assign when_Fp16Ops_l243_32 = (_zz_when_Fp16Ops_l230_77 == 5'h1f);
  assign _zz_when_Fp16Ops_l496_40 = (_zz_when_Fp16Ops_l546_130[31] ^ _zz_when_Fp16Ops_l546_135[31]);
  assign when_Fp16Ops_l546_13 = (((_zz_when_Fp16Ops_l546_130[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_130[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l546_135[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_135[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l546_13) begin
      _zz_when_Fp16Ops_l496_39 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l548_13) begin
        _zz_when_Fp16Ops_l496_39 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l550_13) begin
          _zz_when_Fp16Ops_l496_39 = {{_zz_when_Fp16Ops_l496_40,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l552_13) begin
            _zz_when_Fp16Ops_l496_39 = {_zz_when_Fp16Ops_l496_40,31'h0};
          end else begin
            if(when_Fp16Ops_l584_13) begin
              _zz_when_Fp16Ops_l496_39 = {{_zz_when_Fp16Ops_l496_40,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l586_13) begin
                _zz_when_Fp16Ops_l496_39 = {_zz_when_Fp16Ops_l496_40,31'h0};
              end else begin
                _zz_when_Fp16Ops_l496_39 = {{_zz_when_Fp16Ops_l496_40,_zz__zz_when_Fp16Ops_l496_39},_zz_when_Fp16Ops_l496_41};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l568_13 = ({1'b1,_zz_when_Fp16Ops_l546_130[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l546_135[22 : 0]});
  assign when_Fp16Ops_l568_13 = _zz_when_Fp16Ops_l568_13[47];
  always @(*) begin
    if(when_Fp16Ops_l568_13) begin
      _zz_when_Fp16Ops_l581_39 = _zz_when_Fp16Ops_l568_13[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l581_39 = _zz_when_Fp16Ops_l568_13[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l568_13) begin
      _zz_when_Fp16Ops_l581_40 = _zz_when_Fp16Ops_l568_13[23];
    end else begin
      _zz_when_Fp16Ops_l581_40 = _zz_when_Fp16Ops_l568_13[22];
    end
  end

  assign _zz_when_Fp16Ops_l581_41 = (_zz__zz_when_Fp16Ops_l581_41 + _zz__zz_when_Fp16Ops_l581_41_1);
  assign when_Fp16Ops_l581_13 = _zz_when_Fp16Ops_l581_41[23];
  assign _zz_when_Fp16Ops_l584_13 = ($signed(_zz__zz_when_Fp16Ops_l584_13_1) + $signed(_zz__zz_when_Fp16Ops_l584_13_13));
  always @(*) begin
    if(when_Fp16Ops_l581_13) begin
      _zz_when_Fp16Ops_l496_41 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l496_41 = _zz_when_Fp16Ops_l581_41[22 : 0];
    end
  end

  assign when_Fp16Ops_l584_13 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l584_13));
  assign when_Fp16Ops_l586_13 = ($signed(_zz_when_Fp16Ops_l584_13) <= $signed(10'h0));
  assign when_Fp16Ops_l548_13 = ((((_zz_when_Fp16Ops_l546_130[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_130[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l546_135[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l546_130[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l546_135[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_135[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l550_13 = (((_zz_when_Fp16Ops_l546_130[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_130[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l546_135[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_135[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l552_13 = ((_zz_when_Fp16Ops_l546_130[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l546_135[30 : 0] == 31'h0));
  assign _zz_when_Fp16Ops_l230_79 = _zz_when_Fp16Ops_l496_39[31];
  assign _zz_when_Fp16Ops_l499_84 = {1'b1,_zz_when_Fp16Ops_l496_39[22 : 0]};
  assign _zz_when_Fp16Ops_l473_13 = ($signed(_zz__zz_when_Fp16Ops_l473_13) - $signed(10'h070));
  assign when_Fp16Ops_l473_13 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_13));
  assign when_Fp16Ops_l461_13 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_13)) && ($signed(_zz_when_Fp16Ops_l473_13) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_13 = (($signed(_zz_when_Fp16Ops_l473_13) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_13)));
  assign _zz_when_Fp16Ops_l499_85 = {8'h0,_zz_when_Fp16Ops_l499_84};
  assign _zz_when_Fp16Ops_l499_86 = (_zz__zz_when_Fp16Ops_l499_86 - 5'h02);
  assign _zz_when_Fp16Ops_l499_87 = (_zz_when_Fp16Ops_l499_85 >>> _zz_when_Fp16Ops_l499_86);
  always @(*) begin
    if(when_Fp16Ops_l461_13) begin
      _zz_when_Fp16Ops_l499_88 = _zz_when_Fp16Ops_l499_84[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_13) begin
        _zz_when_Fp16Ops_l499_88 = _zz_when_Fp16Ops_l499_87[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_13) begin
          _zz_when_Fp16Ops_l499_88 = 10'h0;
        end else begin
          _zz_when_Fp16Ops_l499_88 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_13) begin
      _zz_when_Fp16Ops_l499_89 = _zz_when_Fp16Ops_l499_84[12];
    end else begin
      if(when_Fp16Ops_l467_13) begin
        _zz_when_Fp16Ops_l499_89 = _zz_when_Fp16Ops_l499_87[1];
      end else begin
        if(when_Fp16Ops_l473_13) begin
          _zz_when_Fp16Ops_l499_89 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l499_89 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_13) begin
      _zz_when_Fp16Ops_l499_90 = _zz_when_Fp16Ops_l499_84[11];
    end else begin
      if(when_Fp16Ops_l467_13) begin
        _zz_when_Fp16Ops_l499_90 = _zz_when_Fp16Ops_l499_87[0];
      end else begin
        if(when_Fp16Ops_l473_13) begin
          _zz_when_Fp16Ops_l499_90 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l499_90 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_13) begin
      _zz_when_Fp16Ops_l499_91 = (|_zz_when_Fp16Ops_l499_84[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_13) begin
        _zz_when_Fp16Ops_l499_91 = (|(_zz_when_Fp16Ops_l499_85 & _zz__zz_when_Fp16Ops_l499_91[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_13) begin
          _zz_when_Fp16Ops_l499_91 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l499_91 = (|_zz_when_Fp16Ops_l499_84);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_13) begin
      _zz_when_Fp16Ops_l499_92 = _zz_when_Fp16Ops_l473_13;
    end else begin
      if(when_Fp16Ops_l467_13) begin
        _zz_when_Fp16Ops_l499_92 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_13) begin
          _zz_when_Fp16Ops_l499_92 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_92 = 10'h0;
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l499_93 = (_zz__zz_when_Fp16Ops_l499_93 + _zz__zz_when_Fp16Ops_l499_93_1);
  assign _zz_when_Fp16Ops_l499_94 = _zz_when_Fp16Ops_l499_93[10];
  assign _zz_when_Fp16Ops_l499_95 = ($signed(_zz_when_Fp16Ops_l499_92) + $signed(_zz__zz_when_Fp16Ops_l499_95));
  assign _zz_when_Fp16Ops_l230_80 = (_zz_when_Fp16Ops_l499_94 ? 10'h0 : _zz_when_Fp16Ops_l499_93[9 : 0]);
  assign when_Fp16Ops_l496_13 = ((_zz_when_Fp16Ops_l496_39[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_39[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_13) begin
      _zz_when_Fp16Ops_l230_78 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_13) begin
        _zz_when_Fp16Ops_l230_78 = {{_zz_when_Fp16Ops_l230_79,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_13) begin
          _zz_when_Fp16Ops_l230_78 = {_zz_when_Fp16Ops_l230_79,15'h0};
        end else begin
          if(when_Fp16Ops_l499_13) begin
            _zz_when_Fp16Ops_l230_78 = {{_zz_when_Fp16Ops_l230_79,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_13) begin
              _zz_when_Fp16Ops_l230_78 = {{_zz_when_Fp16Ops_l230_79,5'h0},_zz_when_Fp16Ops_l230_80};
            end else begin
              if(when_Fp16Ops_l501_13) begin
                _zz_when_Fp16Ops_l230_78 = {{_zz_when_Fp16Ops_l230_79,_zz__zz_when_Fp16Ops_l230_78},_zz_when_Fp16Ops_l230_80};
              end else begin
                _zz_when_Fp16Ops_l230_78 = {_zz_when_Fp16Ops_l230_79,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_13 = ((_zz_when_Fp16Ops_l496_39[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_39[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_13 = (_zz_when_Fp16Ops_l496_39[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_13 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_95));
  assign when_Fp16Ops_l500_13 = ($signed(_zz_when_Fp16Ops_l499_95) == $signed(10'h0));
  assign when_Fp16Ops_l501_13 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_95));
  assign _zz_when_Fp16Ops_l297_26 = _zz_when_Fp16Ops_l230_78[15];
  assign _zz_when_Fp16Ops_l230_81 = _zz_when_Fp16Ops_l230_78[14 : 10];
  assign _zz_when_Fp16Ops_l231_33 = _zz_when_Fp16Ops_l230_78[9 : 0];
  assign when_Fp16Ops_l230_33 = (_zz_when_Fp16Ops_l230_81 == 5'h0);
  assign when_Fp16Ops_l231_33 = (_zz_when_Fp16Ops_l231_33 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_33) begin
      if(when_Fp16Ops_l231_33) begin
        _zz_when_Fp16Ops_l297_25 = {_zz_when_Fp16Ops_l297_26,31'h0};
      end else begin
        _zz_when_Fp16Ops_l297_25 = {{_zz_when_Fp16Ops_l297_26,_zz__zz_when_Fp16Ops_l297_25},{_zz__zz_when_Fp16Ops_l297_25_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_33) begin
        _zz_when_Fp16Ops_l297_25 = {{{_zz_when_Fp16Ops_l297_26,8'hff},_zz_when_Fp16Ops_l231_33},13'h0};
      end else begin
        _zz_when_Fp16Ops_l297_25 = {{{_zz_when_Fp16Ops_l297_26,_zz__zz_when_Fp16Ops_l297_25_4},_zz_when_Fp16Ops_l231_33},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_360 = {6'd0, _zz_when_Fp16Ops_l231_33};
  assign _zz_when_Fp16Ops_l90_361 = _zz_when_Fp16Ops_l90_360[15 : 8];
  assign _zz_when_Fp16Ops_l90_362 = (_zz_when_Fp16Ops_l90_361 == 8'h0);
  assign _zz_when_Fp16Ops_l90_363 = (_zz_when_Fp16Ops_l90_362 ? _zz_when_Fp16Ops_l90_360[7 : 0] : _zz_when_Fp16Ops_l90_361);
  assign _zz_when_Fp16Ops_l90_364 = _zz_when_Fp16Ops_l90_363[7 : 4];
  assign _zz_when_Fp16Ops_l90_365 = (_zz_when_Fp16Ops_l90_364 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_366 = (_zz_when_Fp16Ops_l90_365 ? _zz_when_Fp16Ops_l90_363[3 : 0] : _zz_when_Fp16Ops_l90_364);
  assign when_Fp16Ops_l90_51 = _zz_when_Fp16Ops_l90_366[3];
  always @(*) begin
    if(when_Fp16Ops_l90_51) begin
      _zz_when_Fp16Ops_l297_27 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_51) begin
        _zz_when_Fp16Ops_l297_27 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_51) begin
          _zz_when_Fp16Ops_l297_27 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_51) begin
            _zz_when_Fp16Ops_l297_27 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l297_27 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_51 = _zz_when_Fp16Ops_l90_366[2];
  assign when_Fp16Ops_l94_51 = _zz_when_Fp16Ops_l90_366[1];
  assign when_Fp16Ops_l96_51 = _zz_when_Fp16Ops_l90_366[0];
  assign _zz_when_Fp16Ops_l297_28 = (_zz_when_Fp16Ops_l90_365 ? _zz__zz_when_Fp16Ops_l297_28 : _zz__zz_when_Fp16Ops_l297_28_2);
  assign _zz_when_Fp16Ops_l297_29 = (_zz__zz_when_Fp16Ops_l297_29 + 5'h01);
  assign when_Fp16Ops_l243_33 = (_zz_when_Fp16Ops_l230_81 == 5'h1f);
  assign _zz_when_Fp16Ops_l284_10 = accum_fp_5[31];
  assign _zz_when_Fp16Ops_l284_11 = _zz_when_Fp16Ops_l297_25[31];
  assign _zz_when_Fp16Ops_l323_20 = accum_fp_5[30 : 23];
  assign _zz_when_Fp16Ops_l323_21 = _zz_when_Fp16Ops_l297_25[30 : 23];
  assign when_Fp16Ops_l295_5 = (accum_fp_5[30 : 0] == 31'h0);
  assign when_Fp16Ops_l297_5 = (_zz_when_Fp16Ops_l297_25[30 : 0] == 31'h0);
  assign when_Fp16Ops_l289_5 = ((accum_fp_5[30 : 23] == 8'hff) && (accum_fp_5[22 : 0] == 23'h0));
  assign when_Fp16Ops_l291_5 = ((_zz_when_Fp16Ops_l297_25[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l297_25[22 : 0] == 23'h0));
  assign when_Fp16Ops_l280_5 = (((accum_fp_5[30 : 23] == 8'hff) && (accum_fp_5[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l297_25[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l297_25[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l280_5) begin
      _zz_accum_fp_5 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l283_5) begin
        if(when_Fp16Ops_l284_5) begin
          _zz_accum_fp_5 = 32'h7fc00000;
        end else begin
          _zz_accum_fp_5 = accum_fp_5;
        end
      end else begin
        if(when_Fp16Ops_l289_5) begin
          _zz_accum_fp_5 = accum_fp_5;
        end else begin
          if(when_Fp16Ops_l291_5) begin
            _zz_accum_fp_5 = _zz_when_Fp16Ops_l297_25;
          end else begin
            if(when_Fp16Ops_l293_5) begin
              _zz_accum_fp_5 = 32'h0;
            end else begin
              if(when_Fp16Ops_l295_5) begin
                _zz_accum_fp_5 = _zz_when_Fp16Ops_l297_25;
              end else begin
                if(when_Fp16Ops_l297_5) begin
                  _zz_accum_fp_5 = accum_fp_5;
                end else begin
                  if(when_Fp16Ops_l342_5) begin
                    _zz_accum_fp_5 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l395_5) begin
                      _zz_accum_fp_5 = {{_zz_when_Fp16Ops_l334_23,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l397_5) begin
                        _zz_accum_fp_5 = {_zz_when_Fp16Ops_l334_23,31'h0};
                      end else begin
                        _zz_accum_fp_5 = {{_zz_when_Fp16Ops_l334_23,_zz__zz_accum_fp_5},_zz_accum_fp_5_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l284_5 = (_zz_when_Fp16Ops_l284_10 != _zz_when_Fp16Ops_l284_11);
  assign _zz_when_Fp16Ops_l334_20 = {1'b1,accum_fp_5[22 : 0]};
  assign _zz_when_Fp16Ops_l334_21 = {1'b1,_zz_when_Fp16Ops_l297_25[22 : 0]};
  assign _zz_when_Fp16Ops_l334_22 = ((_zz_when_Fp16Ops_l323_20 < _zz_when_Fp16Ops_l323_21) || ((_zz_when_Fp16Ops_l323_21 == _zz_when_Fp16Ops_l323_20) && (_zz_when_Fp16Ops_l334_20 < _zz_when_Fp16Ops_l334_21)));
  assign _zz_when_Fp16Ops_l334_23 = (_zz_when_Fp16Ops_l334_22 ? _zz_when_Fp16Ops_l284_11 : _zz_when_Fp16Ops_l284_10);
  assign _zz_when_Fp16Ops_l323_22 = (_zz_when_Fp16Ops_l334_22 ? _zz_when_Fp16Ops_l323_21 : _zz_when_Fp16Ops_l323_20);
  assign _zz_when_Fp16Ops_l323_23 = (_zz_when_Fp16Ops_l323_22 - (_zz_when_Fp16Ops_l334_22 ? _zz_when_Fp16Ops_l323_20 : _zz_when_Fp16Ops_l323_21));
  assign _zz_when_Fp16Ops_l342_15 = {(_zz_when_Fp16Ops_l334_22 ? _zz_when_Fp16Ops_l334_21 : _zz_when_Fp16Ops_l334_20),2'b00};
  assign when_Fp16Ops_l323_5 = (8'h1a <= _zz_when_Fp16Ops_l323_23);
  always @(*) begin
    if(when_Fp16Ops_l323_5) begin
      _zz_when_Fp16Ops_l342_16 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l342_16 = ({(_zz_when_Fp16Ops_l334_22 ? _zz_when_Fp16Ops_l334_20 : _zz_when_Fp16Ops_l334_21),2'b00} >>> _zz_when_Fp16Ops_l323_23);
    end
  end

  assign when_Fp16Ops_l334_5 = (_zz_when_Fp16Ops_l334_23 != (_zz_when_Fp16Ops_l334_22 ? _zz_when_Fp16Ops_l284_10 : _zz_when_Fp16Ops_l284_11));
  always @(*) begin
    if(when_Fp16Ops_l334_5) begin
      _zz_when_Fp16Ops_l342_17 = (_zz__zz_when_Fp16Ops_l342_17 - _zz__zz_when_Fp16Ops_l342_17_1);
    end else begin
      _zz_when_Fp16Ops_l342_17 = (_zz__zz_when_Fp16Ops_l342_17_2 + _zz__zz_when_Fp16Ops_l342_17_3);
    end
  end

  assign when_Fp16Ops_l342_5 = (_zz_when_Fp16Ops_l342_17 == 27'h0);
  assign _zz_when_Fp16Ops_l372_55 = {21'd0, _zz_when_Fp16Ops_l342_17};
  assign _zz_when_Fp16Ops_l372_56 = _zz_when_Fp16Ops_l372_55[47 : 16];
  assign _zz_when_Fp16Ops_l372_57 = _zz_when_Fp16Ops_l372_56[31 : 16];
  assign _zz_when_Fp16Ops_l372_58 = (_zz_when_Fp16Ops_l372_57 == 16'h0);
  assign _zz_when_Fp16Ops_l90_367 = (_zz_when_Fp16Ops_l372_58 ? _zz_when_Fp16Ops_l372_56[15 : 0] : _zz_when_Fp16Ops_l372_57);
  assign _zz_when_Fp16Ops_l90_368 = _zz_when_Fp16Ops_l90_367[15 : 8];
  assign _zz_when_Fp16Ops_l90_369 = (_zz_when_Fp16Ops_l90_368 == 8'h0);
  assign _zz_when_Fp16Ops_l90_370 = (_zz_when_Fp16Ops_l90_369 ? _zz_when_Fp16Ops_l90_367[7 : 0] : _zz_when_Fp16Ops_l90_368);
  assign _zz_when_Fp16Ops_l90_371 = _zz_when_Fp16Ops_l90_370[7 : 4];
  assign _zz_when_Fp16Ops_l90_372 = (_zz_when_Fp16Ops_l90_371 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_373 = (_zz_when_Fp16Ops_l90_372 ? _zz_when_Fp16Ops_l90_370[3 : 0] : _zz_when_Fp16Ops_l90_371);
  assign when_Fp16Ops_l90_52 = _zz_when_Fp16Ops_l90_373[3];
  always @(*) begin
    if(when_Fp16Ops_l90_52) begin
      _zz_when_Fp16Ops_l372_59 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_52) begin
        _zz_when_Fp16Ops_l372_59 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_52) begin
          _zz_when_Fp16Ops_l372_59 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_52) begin
            _zz_when_Fp16Ops_l372_59 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_59 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_52 = _zz_when_Fp16Ops_l90_373[2];
  assign when_Fp16Ops_l94_52 = _zz_when_Fp16Ops_l90_373[1];
  assign when_Fp16Ops_l96_52 = _zz_when_Fp16Ops_l90_373[0];
  assign _zz_when_Fp16Ops_l372_60 = (_zz_when_Fp16Ops_l90_372 ? _zz__zz_when_Fp16Ops_l372_60 : _zz__zz_when_Fp16Ops_l372_60_2);
  assign _zz_when_Fp16Ops_l372_61 = (_zz_when_Fp16Ops_l90_369 ? _zz__zz_when_Fp16Ops_l372_61 : _zz__zz_when_Fp16Ops_l372_61_2);
  assign _zz_when_Fp16Ops_l90_374 = _zz_when_Fp16Ops_l372_55[15 : 0];
  assign _zz_when_Fp16Ops_l90_375 = _zz_when_Fp16Ops_l90_374[15 : 8];
  assign _zz_when_Fp16Ops_l372_62 = (_zz_when_Fp16Ops_l90_375 == 8'h0);
  assign _zz_when_Fp16Ops_l90_376 = (_zz_when_Fp16Ops_l372_62 ? _zz_when_Fp16Ops_l90_374[7 : 0] : _zz_when_Fp16Ops_l90_375);
  assign _zz_when_Fp16Ops_l90_377 = _zz_when_Fp16Ops_l90_376[7 : 4];
  assign _zz_when_Fp16Ops_l90_378 = (_zz_when_Fp16Ops_l90_377 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_379 = (_zz_when_Fp16Ops_l90_378 ? _zz_when_Fp16Ops_l90_376[3 : 0] : _zz_when_Fp16Ops_l90_377);
  assign when_Fp16Ops_l90_53 = _zz_when_Fp16Ops_l90_379[3];
  always @(*) begin
    if(when_Fp16Ops_l90_53) begin
      _zz_when_Fp16Ops_l372_63 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_53) begin
        _zz_when_Fp16Ops_l372_63 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_53) begin
          _zz_when_Fp16Ops_l372_63 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_53) begin
            _zz_when_Fp16Ops_l372_63 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_63 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_53 = _zz_when_Fp16Ops_l90_379[2];
  assign when_Fp16Ops_l94_53 = _zz_when_Fp16Ops_l90_379[1];
  assign when_Fp16Ops_l96_53 = _zz_when_Fp16Ops_l90_379[0];
  assign _zz_when_Fp16Ops_l372_64 = (_zz_when_Fp16Ops_l90_378 ? _zz__zz_when_Fp16Ops_l372_64 : _zz__zz_when_Fp16Ops_l372_64_2);
  assign _zz_when_Fp16Ops_l372_65 = (6'h2f - ((_zz_when_Fp16Ops_l372_56 == 32'h0) ? _zz__zz_when_Fp16Ops_l372_65 : (_zz_when_Fp16Ops_l372_58 ? _zz__zz_when_Fp16Ops_l372_65_6 : _zz__zz_when_Fp16Ops_l372_65_8)));
  assign when_Fp16Ops_l372_5 = (6'h19 < _zz_when_Fp16Ops_l372_65);
  always @(*) begin
    if(when_Fp16Ops_l372_5) begin
      _zz_when_Fp16Ops_l389_10 = (_zz_when_Fp16Ops_l342_17 >>> _zz__zz_when_Fp16Ops_l389_10);
    end else begin
      if(when_Fp16Ops_l374_5) begin
        _zz_when_Fp16Ops_l389_10 = (_zz_when_Fp16Ops_l342_17 <<< _zz__zz_when_Fp16Ops_l389_10_2);
      end else begin
        _zz_when_Fp16Ops_l389_10 = _zz_when_Fp16Ops_l342_17;
      end
    end
  end

  assign when_Fp16Ops_l374_5 = (_zz_when_Fp16Ops_l372_65 < 6'h19);
  assign _zz_when_Fp16Ops_l389_11 = (_zz__zz_when_Fp16Ops_l389_11 + _zz__zz_when_Fp16Ops_l389_11_2);
  assign when_Fp16Ops_l389_5 = _zz_when_Fp16Ops_l389_11[23];
  assign _zz_when_Fp16Ops_l395_5 = ($signed(_zz__zz_when_Fp16Ops_l395_5_1) + $signed(_zz__zz_when_Fp16Ops_l395_5_7));
  always @(*) begin
    if(when_Fp16Ops_l389_5) begin
      _zz_accum_fp_5_1 = 23'h0;
    end else begin
      _zz_accum_fp_5_1 = _zz_when_Fp16Ops_l389_11[22 : 0];
    end
  end

  assign when_Fp16Ops_l395_5 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l395_5));
  assign when_Fp16Ops_l397_5 = ($signed(_zz_when_Fp16Ops_l395_5) <= $signed(10'h0));
  assign when_Fp16Ops_l283_5 = (when_Fp16Ops_l289_5 && when_Fp16Ops_l291_5);
  assign when_Fp16Ops_l293_5 = (when_Fp16Ops_l295_5 && when_Fp16Ops_l297_5);
  assign when_MacArrayV2_l264_6 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l230_82 = (activeBuf ? _zz__zz_when_Fp16Ops_l230_82 : _zz__zz_when_Fp16Ops_l230_82_1);
  assign _zz_when_Fp16Ops_l546_141 = _zz_when_Fp16Ops_l230_82[15];
  assign _zz_when_Fp16Ops_l230_83 = _zz_when_Fp16Ops_l230_82[14 : 10];
  assign _zz_when_Fp16Ops_l231_34 = _zz_when_Fp16Ops_l230_82[9 : 0];
  assign when_Fp16Ops_l230_34 = (_zz_when_Fp16Ops_l230_83 == 5'h0);
  assign when_Fp16Ops_l231_34 = (_zz_when_Fp16Ops_l231_34 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_34) begin
      if(when_Fp16Ops_l231_34) begin
        _zz_when_Fp16Ops_l546_140 = {_zz_when_Fp16Ops_l546_141,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_140 = {{_zz_when_Fp16Ops_l546_141,_zz__zz_when_Fp16Ops_l546_140},{_zz__zz_when_Fp16Ops_l546_140_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_34) begin
        _zz_when_Fp16Ops_l546_140 = {{{_zz_when_Fp16Ops_l546_141,8'hff},_zz_when_Fp16Ops_l231_34},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_140 = {{{_zz_when_Fp16Ops_l546_141,_zz__zz_when_Fp16Ops_l546_140_4},_zz_when_Fp16Ops_l231_34},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_380 = {6'd0, _zz_when_Fp16Ops_l231_34};
  assign _zz_when_Fp16Ops_l90_381 = _zz_when_Fp16Ops_l90_380[15 : 8];
  assign _zz_when_Fp16Ops_l90_382 = (_zz_when_Fp16Ops_l90_381 == 8'h0);
  assign _zz_when_Fp16Ops_l90_383 = (_zz_when_Fp16Ops_l90_382 ? _zz_when_Fp16Ops_l90_380[7 : 0] : _zz_when_Fp16Ops_l90_381);
  assign _zz_when_Fp16Ops_l90_384 = _zz_when_Fp16Ops_l90_383[7 : 4];
  assign _zz_when_Fp16Ops_l90_385 = (_zz_when_Fp16Ops_l90_384 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_386 = (_zz_when_Fp16Ops_l90_385 ? _zz_when_Fp16Ops_l90_383[3 : 0] : _zz_when_Fp16Ops_l90_384);
  assign when_Fp16Ops_l90_54 = _zz_when_Fp16Ops_l90_386[3];
  always @(*) begin
    if(when_Fp16Ops_l90_54) begin
      _zz_when_Fp16Ops_l546_142 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_54) begin
        _zz_when_Fp16Ops_l546_142 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_54) begin
          _zz_when_Fp16Ops_l546_142 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_54) begin
            _zz_when_Fp16Ops_l546_142 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_142 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_54 = _zz_when_Fp16Ops_l90_386[2];
  assign when_Fp16Ops_l94_54 = _zz_when_Fp16Ops_l90_386[1];
  assign when_Fp16Ops_l96_54 = _zz_when_Fp16Ops_l90_386[0];
  assign _zz_when_Fp16Ops_l546_143 = (_zz_when_Fp16Ops_l90_385 ? _zz__zz_when_Fp16Ops_l546_143 : _zz__zz_when_Fp16Ops_l546_143_2);
  assign _zz_when_Fp16Ops_l546_144 = (_zz__zz_when_Fp16Ops_l546_144 + 5'h01);
  assign when_Fp16Ops_l243_34 = (_zz_when_Fp16Ops_l230_83 == 5'h1f);
  assign _zz_when_Fp16Ops_l546_146 = act_fp16[15];
  assign _zz_when_Fp16Ops_l230_84 = act_fp16[14 : 10];
  assign _zz_when_Fp16Ops_l231_35 = act_fp16[9 : 0];
  assign when_Fp16Ops_l230_35 = (_zz_when_Fp16Ops_l230_84 == 5'h0);
  assign when_Fp16Ops_l231_35 = (_zz_when_Fp16Ops_l231_35 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_35) begin
      if(when_Fp16Ops_l231_35) begin
        _zz_when_Fp16Ops_l546_145 = {_zz_when_Fp16Ops_l546_146,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_145 = {{_zz_when_Fp16Ops_l546_146,_zz__zz_when_Fp16Ops_l546_145},{_zz__zz_when_Fp16Ops_l546_145_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_35) begin
        _zz_when_Fp16Ops_l546_145 = {{{_zz_when_Fp16Ops_l546_146,8'hff},_zz_when_Fp16Ops_l231_35},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_145 = {{{_zz_when_Fp16Ops_l546_146,_zz__zz_when_Fp16Ops_l546_145_4},_zz_when_Fp16Ops_l231_35},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_387 = {6'd0, _zz_when_Fp16Ops_l231_35};
  assign _zz_when_Fp16Ops_l90_388 = _zz_when_Fp16Ops_l90_387[15 : 8];
  assign _zz_when_Fp16Ops_l90_389 = (_zz_when_Fp16Ops_l90_388 == 8'h0);
  assign _zz_when_Fp16Ops_l90_390 = (_zz_when_Fp16Ops_l90_389 ? _zz_when_Fp16Ops_l90_387[7 : 0] : _zz_when_Fp16Ops_l90_388);
  assign _zz_when_Fp16Ops_l90_391 = _zz_when_Fp16Ops_l90_390[7 : 4];
  assign _zz_when_Fp16Ops_l90_392 = (_zz_when_Fp16Ops_l90_391 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_393 = (_zz_when_Fp16Ops_l90_392 ? _zz_when_Fp16Ops_l90_390[3 : 0] : _zz_when_Fp16Ops_l90_391);
  assign when_Fp16Ops_l90_55 = _zz_when_Fp16Ops_l90_393[3];
  always @(*) begin
    if(when_Fp16Ops_l90_55) begin
      _zz_when_Fp16Ops_l546_147 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_55) begin
        _zz_when_Fp16Ops_l546_147 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_55) begin
          _zz_when_Fp16Ops_l546_147 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_55) begin
            _zz_when_Fp16Ops_l546_147 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_147 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_55 = _zz_when_Fp16Ops_l90_393[2];
  assign when_Fp16Ops_l94_55 = _zz_when_Fp16Ops_l90_393[1];
  assign when_Fp16Ops_l96_55 = _zz_when_Fp16Ops_l90_393[0];
  assign _zz_when_Fp16Ops_l546_148 = (_zz_when_Fp16Ops_l90_392 ? _zz__zz_when_Fp16Ops_l546_148 : _zz__zz_when_Fp16Ops_l546_148_2);
  assign _zz_when_Fp16Ops_l546_149 = (_zz__zz_when_Fp16Ops_l546_149 + 5'h01);
  assign when_Fp16Ops_l243_35 = (_zz_when_Fp16Ops_l230_84 == 5'h1f);
  assign _zz_when_Fp16Ops_l496_43 = (_zz_when_Fp16Ops_l546_140[31] ^ _zz_when_Fp16Ops_l546_145[31]);
  assign when_Fp16Ops_l546_14 = (((_zz_when_Fp16Ops_l546_140[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_140[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l546_145[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_145[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l546_14) begin
      _zz_when_Fp16Ops_l496_42 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l548_14) begin
        _zz_when_Fp16Ops_l496_42 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l550_14) begin
          _zz_when_Fp16Ops_l496_42 = {{_zz_when_Fp16Ops_l496_43,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l552_14) begin
            _zz_when_Fp16Ops_l496_42 = {_zz_when_Fp16Ops_l496_43,31'h0};
          end else begin
            if(when_Fp16Ops_l584_14) begin
              _zz_when_Fp16Ops_l496_42 = {{_zz_when_Fp16Ops_l496_43,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l586_14) begin
                _zz_when_Fp16Ops_l496_42 = {_zz_when_Fp16Ops_l496_43,31'h0};
              end else begin
                _zz_when_Fp16Ops_l496_42 = {{_zz_when_Fp16Ops_l496_43,_zz__zz_when_Fp16Ops_l496_42},_zz_when_Fp16Ops_l496_44};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l568_14 = ({1'b1,_zz_when_Fp16Ops_l546_140[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l546_145[22 : 0]});
  assign when_Fp16Ops_l568_14 = _zz_when_Fp16Ops_l568_14[47];
  always @(*) begin
    if(when_Fp16Ops_l568_14) begin
      _zz_when_Fp16Ops_l581_42 = _zz_when_Fp16Ops_l568_14[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l581_42 = _zz_when_Fp16Ops_l568_14[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l568_14) begin
      _zz_when_Fp16Ops_l581_43 = _zz_when_Fp16Ops_l568_14[23];
    end else begin
      _zz_when_Fp16Ops_l581_43 = _zz_when_Fp16Ops_l568_14[22];
    end
  end

  assign _zz_when_Fp16Ops_l581_44 = (_zz__zz_when_Fp16Ops_l581_44 + _zz__zz_when_Fp16Ops_l581_44_1);
  assign when_Fp16Ops_l581_14 = _zz_when_Fp16Ops_l581_44[23];
  assign _zz_when_Fp16Ops_l584_14 = ($signed(_zz__zz_when_Fp16Ops_l584_14_1) + $signed(_zz__zz_when_Fp16Ops_l584_14_13));
  always @(*) begin
    if(when_Fp16Ops_l581_14) begin
      _zz_when_Fp16Ops_l496_44 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l496_44 = _zz_when_Fp16Ops_l581_44[22 : 0];
    end
  end

  assign when_Fp16Ops_l584_14 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l584_14));
  assign when_Fp16Ops_l586_14 = ($signed(_zz_when_Fp16Ops_l584_14) <= $signed(10'h0));
  assign when_Fp16Ops_l548_14 = ((((_zz_when_Fp16Ops_l546_140[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_140[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l546_145[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l546_140[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l546_145[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_145[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l550_14 = (((_zz_when_Fp16Ops_l546_140[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_140[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l546_145[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_145[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l552_14 = ((_zz_when_Fp16Ops_l546_140[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l546_145[30 : 0] == 31'h0));
  assign _zz_when_Fp16Ops_l230_86 = _zz_when_Fp16Ops_l496_42[31];
  assign _zz_when_Fp16Ops_l499_96 = {1'b1,_zz_when_Fp16Ops_l496_42[22 : 0]};
  assign _zz_when_Fp16Ops_l473_14 = ($signed(_zz__zz_when_Fp16Ops_l473_14) - $signed(10'h070));
  assign when_Fp16Ops_l473_14 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_14));
  assign when_Fp16Ops_l461_14 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_14)) && ($signed(_zz_when_Fp16Ops_l473_14) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_14 = (($signed(_zz_when_Fp16Ops_l473_14) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_14)));
  assign _zz_when_Fp16Ops_l499_97 = {8'h0,_zz_when_Fp16Ops_l499_96};
  assign _zz_when_Fp16Ops_l499_98 = (_zz__zz_when_Fp16Ops_l499_98 - 5'h02);
  assign _zz_when_Fp16Ops_l499_99 = (_zz_when_Fp16Ops_l499_97 >>> _zz_when_Fp16Ops_l499_98);
  always @(*) begin
    if(when_Fp16Ops_l461_14) begin
      _zz_when_Fp16Ops_l499_100 = _zz_when_Fp16Ops_l499_96[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_14) begin
        _zz_when_Fp16Ops_l499_100 = _zz_when_Fp16Ops_l499_99[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_14) begin
          _zz_when_Fp16Ops_l499_100 = 10'h0;
        end else begin
          _zz_when_Fp16Ops_l499_100 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_14) begin
      _zz_when_Fp16Ops_l499_101 = _zz_when_Fp16Ops_l499_96[12];
    end else begin
      if(when_Fp16Ops_l467_14) begin
        _zz_when_Fp16Ops_l499_101 = _zz_when_Fp16Ops_l499_99[1];
      end else begin
        if(when_Fp16Ops_l473_14) begin
          _zz_when_Fp16Ops_l499_101 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l499_101 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_14) begin
      _zz_when_Fp16Ops_l499_102 = _zz_when_Fp16Ops_l499_96[11];
    end else begin
      if(when_Fp16Ops_l467_14) begin
        _zz_when_Fp16Ops_l499_102 = _zz_when_Fp16Ops_l499_99[0];
      end else begin
        if(when_Fp16Ops_l473_14) begin
          _zz_when_Fp16Ops_l499_102 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l499_102 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_14) begin
      _zz_when_Fp16Ops_l499_103 = (|_zz_when_Fp16Ops_l499_96[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_14) begin
        _zz_when_Fp16Ops_l499_103 = (|(_zz_when_Fp16Ops_l499_97 & _zz__zz_when_Fp16Ops_l499_103[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_14) begin
          _zz_when_Fp16Ops_l499_103 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l499_103 = (|_zz_when_Fp16Ops_l499_96);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_14) begin
      _zz_when_Fp16Ops_l499_104 = _zz_when_Fp16Ops_l473_14;
    end else begin
      if(when_Fp16Ops_l467_14) begin
        _zz_when_Fp16Ops_l499_104 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_14) begin
          _zz_when_Fp16Ops_l499_104 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_104 = 10'h0;
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l499_105 = (_zz__zz_when_Fp16Ops_l499_105 + _zz__zz_when_Fp16Ops_l499_105_1);
  assign _zz_when_Fp16Ops_l499_106 = _zz_when_Fp16Ops_l499_105[10];
  assign _zz_when_Fp16Ops_l499_107 = ($signed(_zz_when_Fp16Ops_l499_104) + $signed(_zz__zz_when_Fp16Ops_l499_107));
  assign _zz_when_Fp16Ops_l230_87 = (_zz_when_Fp16Ops_l499_106 ? 10'h0 : _zz_when_Fp16Ops_l499_105[9 : 0]);
  assign when_Fp16Ops_l496_14 = ((_zz_when_Fp16Ops_l496_42[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_42[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_14) begin
      _zz_when_Fp16Ops_l230_85 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_14) begin
        _zz_when_Fp16Ops_l230_85 = {{_zz_when_Fp16Ops_l230_86,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_14) begin
          _zz_when_Fp16Ops_l230_85 = {_zz_when_Fp16Ops_l230_86,15'h0};
        end else begin
          if(when_Fp16Ops_l499_14) begin
            _zz_when_Fp16Ops_l230_85 = {{_zz_when_Fp16Ops_l230_86,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_14) begin
              _zz_when_Fp16Ops_l230_85 = {{_zz_when_Fp16Ops_l230_86,5'h0},_zz_when_Fp16Ops_l230_87};
            end else begin
              if(when_Fp16Ops_l501_14) begin
                _zz_when_Fp16Ops_l230_85 = {{_zz_when_Fp16Ops_l230_86,_zz__zz_when_Fp16Ops_l230_85},_zz_when_Fp16Ops_l230_87};
              end else begin
                _zz_when_Fp16Ops_l230_85 = {_zz_when_Fp16Ops_l230_86,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_14 = ((_zz_when_Fp16Ops_l496_42[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_42[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_14 = (_zz_when_Fp16Ops_l496_42[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_14 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_107));
  assign when_Fp16Ops_l500_14 = ($signed(_zz_when_Fp16Ops_l499_107) == $signed(10'h0));
  assign when_Fp16Ops_l501_14 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_107));
  assign _zz_when_Fp16Ops_l297_31 = _zz_when_Fp16Ops_l230_85[15];
  assign _zz_when_Fp16Ops_l230_88 = _zz_when_Fp16Ops_l230_85[14 : 10];
  assign _zz_when_Fp16Ops_l231_36 = _zz_when_Fp16Ops_l230_85[9 : 0];
  assign when_Fp16Ops_l230_36 = (_zz_when_Fp16Ops_l230_88 == 5'h0);
  assign when_Fp16Ops_l231_36 = (_zz_when_Fp16Ops_l231_36 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_36) begin
      if(when_Fp16Ops_l231_36) begin
        _zz_when_Fp16Ops_l297_30 = {_zz_when_Fp16Ops_l297_31,31'h0};
      end else begin
        _zz_when_Fp16Ops_l297_30 = {{_zz_when_Fp16Ops_l297_31,_zz__zz_when_Fp16Ops_l297_30},{_zz__zz_when_Fp16Ops_l297_30_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_36) begin
        _zz_when_Fp16Ops_l297_30 = {{{_zz_when_Fp16Ops_l297_31,8'hff},_zz_when_Fp16Ops_l231_36},13'h0};
      end else begin
        _zz_when_Fp16Ops_l297_30 = {{{_zz_when_Fp16Ops_l297_31,_zz__zz_when_Fp16Ops_l297_30_4},_zz_when_Fp16Ops_l231_36},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_394 = {6'd0, _zz_when_Fp16Ops_l231_36};
  assign _zz_when_Fp16Ops_l90_395 = _zz_when_Fp16Ops_l90_394[15 : 8];
  assign _zz_when_Fp16Ops_l90_396 = (_zz_when_Fp16Ops_l90_395 == 8'h0);
  assign _zz_when_Fp16Ops_l90_397 = (_zz_when_Fp16Ops_l90_396 ? _zz_when_Fp16Ops_l90_394[7 : 0] : _zz_when_Fp16Ops_l90_395);
  assign _zz_when_Fp16Ops_l90_398 = _zz_when_Fp16Ops_l90_397[7 : 4];
  assign _zz_when_Fp16Ops_l90_399 = (_zz_when_Fp16Ops_l90_398 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_400 = (_zz_when_Fp16Ops_l90_399 ? _zz_when_Fp16Ops_l90_397[3 : 0] : _zz_when_Fp16Ops_l90_398);
  assign when_Fp16Ops_l90_56 = _zz_when_Fp16Ops_l90_400[3];
  always @(*) begin
    if(when_Fp16Ops_l90_56) begin
      _zz_when_Fp16Ops_l297_32 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_56) begin
        _zz_when_Fp16Ops_l297_32 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_56) begin
          _zz_when_Fp16Ops_l297_32 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_56) begin
            _zz_when_Fp16Ops_l297_32 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l297_32 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_56 = _zz_when_Fp16Ops_l90_400[2];
  assign when_Fp16Ops_l94_56 = _zz_when_Fp16Ops_l90_400[1];
  assign when_Fp16Ops_l96_56 = _zz_when_Fp16Ops_l90_400[0];
  assign _zz_when_Fp16Ops_l297_33 = (_zz_when_Fp16Ops_l90_399 ? _zz__zz_when_Fp16Ops_l297_33 : _zz__zz_when_Fp16Ops_l297_33_2);
  assign _zz_when_Fp16Ops_l297_34 = (_zz__zz_when_Fp16Ops_l297_34 + 5'h01);
  assign when_Fp16Ops_l243_36 = (_zz_when_Fp16Ops_l230_88 == 5'h1f);
  assign _zz_when_Fp16Ops_l284_12 = accum_fp_6[31];
  assign _zz_when_Fp16Ops_l284_13 = _zz_when_Fp16Ops_l297_30[31];
  assign _zz_when_Fp16Ops_l323_24 = accum_fp_6[30 : 23];
  assign _zz_when_Fp16Ops_l323_25 = _zz_when_Fp16Ops_l297_30[30 : 23];
  assign when_Fp16Ops_l295_6 = (accum_fp_6[30 : 0] == 31'h0);
  assign when_Fp16Ops_l297_6 = (_zz_when_Fp16Ops_l297_30[30 : 0] == 31'h0);
  assign when_Fp16Ops_l289_6 = ((accum_fp_6[30 : 23] == 8'hff) && (accum_fp_6[22 : 0] == 23'h0));
  assign when_Fp16Ops_l291_6 = ((_zz_when_Fp16Ops_l297_30[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l297_30[22 : 0] == 23'h0));
  assign when_Fp16Ops_l280_6 = (((accum_fp_6[30 : 23] == 8'hff) && (accum_fp_6[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l297_30[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l297_30[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l280_6) begin
      _zz_accum_fp_6 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l283_6) begin
        if(when_Fp16Ops_l284_6) begin
          _zz_accum_fp_6 = 32'h7fc00000;
        end else begin
          _zz_accum_fp_6 = accum_fp_6;
        end
      end else begin
        if(when_Fp16Ops_l289_6) begin
          _zz_accum_fp_6 = accum_fp_6;
        end else begin
          if(when_Fp16Ops_l291_6) begin
            _zz_accum_fp_6 = _zz_when_Fp16Ops_l297_30;
          end else begin
            if(when_Fp16Ops_l293_6) begin
              _zz_accum_fp_6 = 32'h0;
            end else begin
              if(when_Fp16Ops_l295_6) begin
                _zz_accum_fp_6 = _zz_when_Fp16Ops_l297_30;
              end else begin
                if(when_Fp16Ops_l297_6) begin
                  _zz_accum_fp_6 = accum_fp_6;
                end else begin
                  if(when_Fp16Ops_l342_6) begin
                    _zz_accum_fp_6 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l395_6) begin
                      _zz_accum_fp_6 = {{_zz_when_Fp16Ops_l334_27,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l397_6) begin
                        _zz_accum_fp_6 = {_zz_when_Fp16Ops_l334_27,31'h0};
                      end else begin
                        _zz_accum_fp_6 = {{_zz_when_Fp16Ops_l334_27,_zz__zz_accum_fp_6},_zz_accum_fp_6_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l284_6 = (_zz_when_Fp16Ops_l284_12 != _zz_when_Fp16Ops_l284_13);
  assign _zz_when_Fp16Ops_l334_24 = {1'b1,accum_fp_6[22 : 0]};
  assign _zz_when_Fp16Ops_l334_25 = {1'b1,_zz_when_Fp16Ops_l297_30[22 : 0]};
  assign _zz_when_Fp16Ops_l334_26 = ((_zz_when_Fp16Ops_l323_24 < _zz_when_Fp16Ops_l323_25) || ((_zz_when_Fp16Ops_l323_25 == _zz_when_Fp16Ops_l323_24) && (_zz_when_Fp16Ops_l334_24 < _zz_when_Fp16Ops_l334_25)));
  assign _zz_when_Fp16Ops_l334_27 = (_zz_when_Fp16Ops_l334_26 ? _zz_when_Fp16Ops_l284_13 : _zz_when_Fp16Ops_l284_12);
  assign _zz_when_Fp16Ops_l323_26 = (_zz_when_Fp16Ops_l334_26 ? _zz_when_Fp16Ops_l323_25 : _zz_when_Fp16Ops_l323_24);
  assign _zz_when_Fp16Ops_l323_27 = (_zz_when_Fp16Ops_l323_26 - (_zz_when_Fp16Ops_l334_26 ? _zz_when_Fp16Ops_l323_24 : _zz_when_Fp16Ops_l323_25));
  assign _zz_when_Fp16Ops_l342_18 = {(_zz_when_Fp16Ops_l334_26 ? _zz_when_Fp16Ops_l334_25 : _zz_when_Fp16Ops_l334_24),2'b00};
  assign when_Fp16Ops_l323_6 = (8'h1a <= _zz_when_Fp16Ops_l323_27);
  always @(*) begin
    if(when_Fp16Ops_l323_6) begin
      _zz_when_Fp16Ops_l342_19 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l342_19 = ({(_zz_when_Fp16Ops_l334_26 ? _zz_when_Fp16Ops_l334_24 : _zz_when_Fp16Ops_l334_25),2'b00} >>> _zz_when_Fp16Ops_l323_27);
    end
  end

  assign when_Fp16Ops_l334_6 = (_zz_when_Fp16Ops_l334_27 != (_zz_when_Fp16Ops_l334_26 ? _zz_when_Fp16Ops_l284_12 : _zz_when_Fp16Ops_l284_13));
  always @(*) begin
    if(when_Fp16Ops_l334_6) begin
      _zz_when_Fp16Ops_l342_20 = (_zz__zz_when_Fp16Ops_l342_20 - _zz__zz_when_Fp16Ops_l342_20_1);
    end else begin
      _zz_when_Fp16Ops_l342_20 = (_zz__zz_when_Fp16Ops_l342_20_2 + _zz__zz_when_Fp16Ops_l342_20_3);
    end
  end

  assign when_Fp16Ops_l342_6 = (_zz_when_Fp16Ops_l342_20 == 27'h0);
  assign _zz_when_Fp16Ops_l372_66 = {21'd0, _zz_when_Fp16Ops_l342_20};
  assign _zz_when_Fp16Ops_l372_67 = _zz_when_Fp16Ops_l372_66[47 : 16];
  assign _zz_when_Fp16Ops_l372_68 = _zz_when_Fp16Ops_l372_67[31 : 16];
  assign _zz_when_Fp16Ops_l372_69 = (_zz_when_Fp16Ops_l372_68 == 16'h0);
  assign _zz_when_Fp16Ops_l90_401 = (_zz_when_Fp16Ops_l372_69 ? _zz_when_Fp16Ops_l372_67[15 : 0] : _zz_when_Fp16Ops_l372_68);
  assign _zz_when_Fp16Ops_l90_402 = _zz_when_Fp16Ops_l90_401[15 : 8];
  assign _zz_when_Fp16Ops_l90_403 = (_zz_when_Fp16Ops_l90_402 == 8'h0);
  assign _zz_when_Fp16Ops_l90_404 = (_zz_when_Fp16Ops_l90_403 ? _zz_when_Fp16Ops_l90_401[7 : 0] : _zz_when_Fp16Ops_l90_402);
  assign _zz_when_Fp16Ops_l90_405 = _zz_when_Fp16Ops_l90_404[7 : 4];
  assign _zz_when_Fp16Ops_l90_406 = (_zz_when_Fp16Ops_l90_405 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_407 = (_zz_when_Fp16Ops_l90_406 ? _zz_when_Fp16Ops_l90_404[3 : 0] : _zz_when_Fp16Ops_l90_405);
  assign when_Fp16Ops_l90_57 = _zz_when_Fp16Ops_l90_407[3];
  always @(*) begin
    if(when_Fp16Ops_l90_57) begin
      _zz_when_Fp16Ops_l372_70 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_57) begin
        _zz_when_Fp16Ops_l372_70 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_57) begin
          _zz_when_Fp16Ops_l372_70 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_57) begin
            _zz_when_Fp16Ops_l372_70 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_70 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_57 = _zz_when_Fp16Ops_l90_407[2];
  assign when_Fp16Ops_l94_57 = _zz_when_Fp16Ops_l90_407[1];
  assign when_Fp16Ops_l96_57 = _zz_when_Fp16Ops_l90_407[0];
  assign _zz_when_Fp16Ops_l372_71 = (_zz_when_Fp16Ops_l90_406 ? _zz__zz_when_Fp16Ops_l372_71 : _zz__zz_when_Fp16Ops_l372_71_2);
  assign _zz_when_Fp16Ops_l372_72 = (_zz_when_Fp16Ops_l90_403 ? _zz__zz_when_Fp16Ops_l372_72 : _zz__zz_when_Fp16Ops_l372_72_2);
  assign _zz_when_Fp16Ops_l90_408 = _zz_when_Fp16Ops_l372_66[15 : 0];
  assign _zz_when_Fp16Ops_l90_409 = _zz_when_Fp16Ops_l90_408[15 : 8];
  assign _zz_when_Fp16Ops_l372_73 = (_zz_when_Fp16Ops_l90_409 == 8'h0);
  assign _zz_when_Fp16Ops_l90_410 = (_zz_when_Fp16Ops_l372_73 ? _zz_when_Fp16Ops_l90_408[7 : 0] : _zz_when_Fp16Ops_l90_409);
  assign _zz_when_Fp16Ops_l90_411 = _zz_when_Fp16Ops_l90_410[7 : 4];
  assign _zz_when_Fp16Ops_l90_412 = (_zz_when_Fp16Ops_l90_411 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_413 = (_zz_when_Fp16Ops_l90_412 ? _zz_when_Fp16Ops_l90_410[3 : 0] : _zz_when_Fp16Ops_l90_411);
  assign when_Fp16Ops_l90_58 = _zz_when_Fp16Ops_l90_413[3];
  always @(*) begin
    if(when_Fp16Ops_l90_58) begin
      _zz_when_Fp16Ops_l372_74 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_58) begin
        _zz_when_Fp16Ops_l372_74 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_58) begin
          _zz_when_Fp16Ops_l372_74 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_58) begin
            _zz_when_Fp16Ops_l372_74 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_74 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_58 = _zz_when_Fp16Ops_l90_413[2];
  assign when_Fp16Ops_l94_58 = _zz_when_Fp16Ops_l90_413[1];
  assign when_Fp16Ops_l96_58 = _zz_when_Fp16Ops_l90_413[0];
  assign _zz_when_Fp16Ops_l372_75 = (_zz_when_Fp16Ops_l90_412 ? _zz__zz_when_Fp16Ops_l372_75 : _zz__zz_when_Fp16Ops_l372_75_2);
  assign _zz_when_Fp16Ops_l372_76 = (6'h2f - ((_zz_when_Fp16Ops_l372_67 == 32'h0) ? _zz__zz_when_Fp16Ops_l372_76 : (_zz_when_Fp16Ops_l372_69 ? _zz__zz_when_Fp16Ops_l372_76_6 : _zz__zz_when_Fp16Ops_l372_76_8)));
  assign when_Fp16Ops_l372_6 = (6'h19 < _zz_when_Fp16Ops_l372_76);
  always @(*) begin
    if(when_Fp16Ops_l372_6) begin
      _zz_when_Fp16Ops_l389_12 = (_zz_when_Fp16Ops_l342_20 >>> _zz__zz_when_Fp16Ops_l389_12);
    end else begin
      if(when_Fp16Ops_l374_6) begin
        _zz_when_Fp16Ops_l389_12 = (_zz_when_Fp16Ops_l342_20 <<< _zz__zz_when_Fp16Ops_l389_12_2);
      end else begin
        _zz_when_Fp16Ops_l389_12 = _zz_when_Fp16Ops_l342_20;
      end
    end
  end

  assign when_Fp16Ops_l374_6 = (_zz_when_Fp16Ops_l372_76 < 6'h19);
  assign _zz_when_Fp16Ops_l389_13 = (_zz__zz_when_Fp16Ops_l389_13 + _zz__zz_when_Fp16Ops_l389_13_2);
  assign when_Fp16Ops_l389_6 = _zz_when_Fp16Ops_l389_13[23];
  assign _zz_when_Fp16Ops_l395_6 = ($signed(_zz__zz_when_Fp16Ops_l395_6_1) + $signed(_zz__zz_when_Fp16Ops_l395_6_7));
  always @(*) begin
    if(when_Fp16Ops_l389_6) begin
      _zz_accum_fp_6_1 = 23'h0;
    end else begin
      _zz_accum_fp_6_1 = _zz_when_Fp16Ops_l389_13[22 : 0];
    end
  end

  assign when_Fp16Ops_l395_6 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l395_6));
  assign when_Fp16Ops_l397_6 = ($signed(_zz_when_Fp16Ops_l395_6) <= $signed(10'h0));
  assign when_Fp16Ops_l283_6 = (when_Fp16Ops_l289_6 && when_Fp16Ops_l291_6);
  assign when_Fp16Ops_l293_6 = (when_Fp16Ops_l295_6 && when_Fp16Ops_l297_6);
  assign when_MacArrayV2_l264_7 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l230_89 = (activeBuf ? _zz__zz_when_Fp16Ops_l230_89 : _zz__zz_when_Fp16Ops_l230_89_1);
  assign _zz_when_Fp16Ops_l546_151 = _zz_when_Fp16Ops_l230_89[15];
  assign _zz_when_Fp16Ops_l230_90 = _zz_when_Fp16Ops_l230_89[14 : 10];
  assign _zz_when_Fp16Ops_l231_37 = _zz_when_Fp16Ops_l230_89[9 : 0];
  assign when_Fp16Ops_l230_37 = (_zz_when_Fp16Ops_l230_90 == 5'h0);
  assign when_Fp16Ops_l231_37 = (_zz_when_Fp16Ops_l231_37 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_37) begin
      if(when_Fp16Ops_l231_37) begin
        _zz_when_Fp16Ops_l546_150 = {_zz_when_Fp16Ops_l546_151,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_150 = {{_zz_when_Fp16Ops_l546_151,_zz__zz_when_Fp16Ops_l546_150},{_zz__zz_when_Fp16Ops_l546_150_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_37) begin
        _zz_when_Fp16Ops_l546_150 = {{{_zz_when_Fp16Ops_l546_151,8'hff},_zz_when_Fp16Ops_l231_37},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_150 = {{{_zz_when_Fp16Ops_l546_151,_zz__zz_when_Fp16Ops_l546_150_4},_zz_when_Fp16Ops_l231_37},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_414 = {6'd0, _zz_when_Fp16Ops_l231_37};
  assign _zz_when_Fp16Ops_l90_415 = _zz_when_Fp16Ops_l90_414[15 : 8];
  assign _zz_when_Fp16Ops_l90_416 = (_zz_when_Fp16Ops_l90_415 == 8'h0);
  assign _zz_when_Fp16Ops_l90_417 = (_zz_when_Fp16Ops_l90_416 ? _zz_when_Fp16Ops_l90_414[7 : 0] : _zz_when_Fp16Ops_l90_415);
  assign _zz_when_Fp16Ops_l90_418 = _zz_when_Fp16Ops_l90_417[7 : 4];
  assign _zz_when_Fp16Ops_l90_419 = (_zz_when_Fp16Ops_l90_418 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_420 = (_zz_when_Fp16Ops_l90_419 ? _zz_when_Fp16Ops_l90_417[3 : 0] : _zz_when_Fp16Ops_l90_418);
  assign when_Fp16Ops_l90_59 = _zz_when_Fp16Ops_l90_420[3];
  always @(*) begin
    if(when_Fp16Ops_l90_59) begin
      _zz_when_Fp16Ops_l546_152 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_59) begin
        _zz_when_Fp16Ops_l546_152 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_59) begin
          _zz_when_Fp16Ops_l546_152 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_59) begin
            _zz_when_Fp16Ops_l546_152 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_152 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_59 = _zz_when_Fp16Ops_l90_420[2];
  assign when_Fp16Ops_l94_59 = _zz_when_Fp16Ops_l90_420[1];
  assign when_Fp16Ops_l96_59 = _zz_when_Fp16Ops_l90_420[0];
  assign _zz_when_Fp16Ops_l546_153 = (_zz_when_Fp16Ops_l90_419 ? _zz__zz_when_Fp16Ops_l546_153 : _zz__zz_when_Fp16Ops_l546_153_2);
  assign _zz_when_Fp16Ops_l546_154 = (_zz__zz_when_Fp16Ops_l546_154 + 5'h01);
  assign when_Fp16Ops_l243_37 = (_zz_when_Fp16Ops_l230_90 == 5'h1f);
  assign _zz_when_Fp16Ops_l546_156 = act_fp16[15];
  assign _zz_when_Fp16Ops_l230_91 = act_fp16[14 : 10];
  assign _zz_when_Fp16Ops_l231_38 = act_fp16[9 : 0];
  assign when_Fp16Ops_l230_38 = (_zz_when_Fp16Ops_l230_91 == 5'h0);
  assign when_Fp16Ops_l231_38 = (_zz_when_Fp16Ops_l231_38 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_38) begin
      if(when_Fp16Ops_l231_38) begin
        _zz_when_Fp16Ops_l546_155 = {_zz_when_Fp16Ops_l546_156,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_155 = {{_zz_when_Fp16Ops_l546_156,_zz__zz_when_Fp16Ops_l546_155},{_zz__zz_when_Fp16Ops_l546_155_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_38) begin
        _zz_when_Fp16Ops_l546_155 = {{{_zz_when_Fp16Ops_l546_156,8'hff},_zz_when_Fp16Ops_l231_38},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_155 = {{{_zz_when_Fp16Ops_l546_156,_zz__zz_when_Fp16Ops_l546_155_4},_zz_when_Fp16Ops_l231_38},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_421 = {6'd0, _zz_when_Fp16Ops_l231_38};
  assign _zz_when_Fp16Ops_l90_422 = _zz_when_Fp16Ops_l90_421[15 : 8];
  assign _zz_when_Fp16Ops_l90_423 = (_zz_when_Fp16Ops_l90_422 == 8'h0);
  assign _zz_when_Fp16Ops_l90_424 = (_zz_when_Fp16Ops_l90_423 ? _zz_when_Fp16Ops_l90_421[7 : 0] : _zz_when_Fp16Ops_l90_422);
  assign _zz_when_Fp16Ops_l90_425 = _zz_when_Fp16Ops_l90_424[7 : 4];
  assign _zz_when_Fp16Ops_l90_426 = (_zz_when_Fp16Ops_l90_425 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_427 = (_zz_when_Fp16Ops_l90_426 ? _zz_when_Fp16Ops_l90_424[3 : 0] : _zz_when_Fp16Ops_l90_425);
  assign when_Fp16Ops_l90_60 = _zz_when_Fp16Ops_l90_427[3];
  always @(*) begin
    if(when_Fp16Ops_l90_60) begin
      _zz_when_Fp16Ops_l546_157 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_60) begin
        _zz_when_Fp16Ops_l546_157 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_60) begin
          _zz_when_Fp16Ops_l546_157 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_60) begin
            _zz_when_Fp16Ops_l546_157 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_157 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_60 = _zz_when_Fp16Ops_l90_427[2];
  assign when_Fp16Ops_l94_60 = _zz_when_Fp16Ops_l90_427[1];
  assign when_Fp16Ops_l96_60 = _zz_when_Fp16Ops_l90_427[0];
  assign _zz_when_Fp16Ops_l546_158 = (_zz_when_Fp16Ops_l90_426 ? _zz__zz_when_Fp16Ops_l546_158 : _zz__zz_when_Fp16Ops_l546_158_2);
  assign _zz_when_Fp16Ops_l546_159 = (_zz__zz_when_Fp16Ops_l546_159 + 5'h01);
  assign when_Fp16Ops_l243_38 = (_zz_when_Fp16Ops_l230_91 == 5'h1f);
  assign _zz_when_Fp16Ops_l496_46 = (_zz_when_Fp16Ops_l546_150[31] ^ _zz_when_Fp16Ops_l546_155[31]);
  assign when_Fp16Ops_l546_15 = (((_zz_when_Fp16Ops_l546_150[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_150[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l546_155[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_155[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l546_15) begin
      _zz_when_Fp16Ops_l496_45 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l548_15) begin
        _zz_when_Fp16Ops_l496_45 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l550_15) begin
          _zz_when_Fp16Ops_l496_45 = {{_zz_when_Fp16Ops_l496_46,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l552_15) begin
            _zz_when_Fp16Ops_l496_45 = {_zz_when_Fp16Ops_l496_46,31'h0};
          end else begin
            if(when_Fp16Ops_l584_15) begin
              _zz_when_Fp16Ops_l496_45 = {{_zz_when_Fp16Ops_l496_46,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l586_15) begin
                _zz_when_Fp16Ops_l496_45 = {_zz_when_Fp16Ops_l496_46,31'h0};
              end else begin
                _zz_when_Fp16Ops_l496_45 = {{_zz_when_Fp16Ops_l496_46,_zz__zz_when_Fp16Ops_l496_45},_zz_when_Fp16Ops_l496_47};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l568_15 = ({1'b1,_zz_when_Fp16Ops_l546_150[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l546_155[22 : 0]});
  assign when_Fp16Ops_l568_15 = _zz_when_Fp16Ops_l568_15[47];
  always @(*) begin
    if(when_Fp16Ops_l568_15) begin
      _zz_when_Fp16Ops_l581_45 = _zz_when_Fp16Ops_l568_15[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l581_45 = _zz_when_Fp16Ops_l568_15[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l568_15) begin
      _zz_when_Fp16Ops_l581_46 = _zz_when_Fp16Ops_l568_15[23];
    end else begin
      _zz_when_Fp16Ops_l581_46 = _zz_when_Fp16Ops_l568_15[22];
    end
  end

  assign _zz_when_Fp16Ops_l581_47 = (_zz__zz_when_Fp16Ops_l581_47 + _zz__zz_when_Fp16Ops_l581_47_1);
  assign when_Fp16Ops_l581_15 = _zz_when_Fp16Ops_l581_47[23];
  assign _zz_when_Fp16Ops_l584_15 = ($signed(_zz__zz_when_Fp16Ops_l584_15) + $signed(_zz__zz_when_Fp16Ops_l584_15_12));
  always @(*) begin
    if(when_Fp16Ops_l581_15) begin
      _zz_when_Fp16Ops_l496_47 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l496_47 = _zz_when_Fp16Ops_l581_47[22 : 0];
    end
  end

  assign when_Fp16Ops_l584_15 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l584_15));
  assign when_Fp16Ops_l586_15 = ($signed(_zz_when_Fp16Ops_l584_15) <= $signed(10'h0));
  assign when_Fp16Ops_l548_15 = ((((_zz_when_Fp16Ops_l546_150[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_150[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l546_155[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l546_150[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l546_155[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_155[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l550_15 = (((_zz_when_Fp16Ops_l546_150[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_150[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l546_155[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_155[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l552_15 = ((_zz_when_Fp16Ops_l546_150[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l546_155[30 : 0] == 31'h0));
  assign _zz_when_Fp16Ops_l230_93 = _zz_when_Fp16Ops_l496_45[31];
  assign _zz_when_Fp16Ops_l499_108 = {1'b1,_zz_when_Fp16Ops_l496_45[22 : 0]};
  assign _zz_when_Fp16Ops_l473_15 = ($signed(_zz__zz_when_Fp16Ops_l473_15) - $signed(10'h070));
  assign when_Fp16Ops_l473_15 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_15));
  assign when_Fp16Ops_l461_15 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_15)) && ($signed(_zz_when_Fp16Ops_l473_15) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_15 = (($signed(_zz_when_Fp16Ops_l473_15) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_15)));
  assign _zz_when_Fp16Ops_l499_109 = {8'h0,_zz_when_Fp16Ops_l499_108};
  assign _zz_when_Fp16Ops_l499_110 = (_zz__zz_when_Fp16Ops_l499_110 - 5'h02);
  assign _zz_when_Fp16Ops_l499_111 = (_zz_when_Fp16Ops_l499_109 >>> _zz_when_Fp16Ops_l499_110);
  always @(*) begin
    if(when_Fp16Ops_l461_15) begin
      _zz_when_Fp16Ops_l499_112 = _zz_when_Fp16Ops_l499_108[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_15) begin
        _zz_when_Fp16Ops_l499_112 = _zz_when_Fp16Ops_l499_111[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_15) begin
          _zz_when_Fp16Ops_l499_112 = 10'h0;
        end else begin
          _zz_when_Fp16Ops_l499_112 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_15) begin
      _zz_when_Fp16Ops_l499_113 = _zz_when_Fp16Ops_l499_108[12];
    end else begin
      if(when_Fp16Ops_l467_15) begin
        _zz_when_Fp16Ops_l499_113 = _zz_when_Fp16Ops_l499_111[1];
      end else begin
        if(when_Fp16Ops_l473_15) begin
          _zz_when_Fp16Ops_l499_113 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l499_113 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_15) begin
      _zz_when_Fp16Ops_l499_114 = _zz_when_Fp16Ops_l499_108[11];
    end else begin
      if(when_Fp16Ops_l467_15) begin
        _zz_when_Fp16Ops_l499_114 = _zz_when_Fp16Ops_l499_111[0];
      end else begin
        if(when_Fp16Ops_l473_15) begin
          _zz_when_Fp16Ops_l499_114 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l499_114 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_15) begin
      _zz_when_Fp16Ops_l499_115 = (|_zz_when_Fp16Ops_l499_108[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_15) begin
        _zz_when_Fp16Ops_l499_115 = (|(_zz_when_Fp16Ops_l499_109 & _zz__zz_when_Fp16Ops_l499_115[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_15) begin
          _zz_when_Fp16Ops_l499_115 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l499_115 = (|_zz_when_Fp16Ops_l499_108);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_15) begin
      _zz_when_Fp16Ops_l499_116 = _zz_when_Fp16Ops_l473_15;
    end else begin
      if(when_Fp16Ops_l467_15) begin
        _zz_when_Fp16Ops_l499_116 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_15) begin
          _zz_when_Fp16Ops_l499_116 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_116 = 10'h0;
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l499_117 = (_zz__zz_when_Fp16Ops_l499_117 + _zz__zz_when_Fp16Ops_l499_117_1);
  assign _zz_when_Fp16Ops_l499_118 = _zz_when_Fp16Ops_l499_117[10];
  assign _zz_when_Fp16Ops_l499_119 = ($signed(_zz_when_Fp16Ops_l499_116) + $signed(_zz__zz_when_Fp16Ops_l499_119));
  assign _zz_when_Fp16Ops_l230_94 = (_zz_when_Fp16Ops_l499_118 ? 10'h0 : _zz_when_Fp16Ops_l499_117[9 : 0]);
  assign when_Fp16Ops_l496_15 = ((_zz_when_Fp16Ops_l496_45[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_45[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_15) begin
      _zz_when_Fp16Ops_l230_92 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_15) begin
        _zz_when_Fp16Ops_l230_92 = {{_zz_when_Fp16Ops_l230_93,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_15) begin
          _zz_when_Fp16Ops_l230_92 = {_zz_when_Fp16Ops_l230_93,15'h0};
        end else begin
          if(when_Fp16Ops_l499_15) begin
            _zz_when_Fp16Ops_l230_92 = {{_zz_when_Fp16Ops_l230_93,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_15) begin
              _zz_when_Fp16Ops_l230_92 = {{_zz_when_Fp16Ops_l230_93,5'h0},_zz_when_Fp16Ops_l230_94};
            end else begin
              if(when_Fp16Ops_l501_15) begin
                _zz_when_Fp16Ops_l230_92 = {{_zz_when_Fp16Ops_l230_93,_zz__zz_when_Fp16Ops_l230_92},_zz_when_Fp16Ops_l230_94};
              end else begin
                _zz_when_Fp16Ops_l230_92 = {_zz_when_Fp16Ops_l230_93,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_15 = ((_zz_when_Fp16Ops_l496_45[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_45[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_15 = (_zz_when_Fp16Ops_l496_45[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_15 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_119));
  assign when_Fp16Ops_l500_15 = ($signed(_zz_when_Fp16Ops_l499_119) == $signed(10'h0));
  assign when_Fp16Ops_l501_15 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_119));
  assign _zz_when_Fp16Ops_l297_36 = _zz_when_Fp16Ops_l230_92[15];
  assign _zz_when_Fp16Ops_l230_95 = _zz_when_Fp16Ops_l230_92[14 : 10];
  assign _zz_when_Fp16Ops_l231_39 = _zz_when_Fp16Ops_l230_92[9 : 0];
  assign when_Fp16Ops_l230_39 = (_zz_when_Fp16Ops_l230_95 == 5'h0);
  assign when_Fp16Ops_l231_39 = (_zz_when_Fp16Ops_l231_39 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_39) begin
      if(when_Fp16Ops_l231_39) begin
        _zz_when_Fp16Ops_l297_35 = {_zz_when_Fp16Ops_l297_36,31'h0};
      end else begin
        _zz_when_Fp16Ops_l297_35 = {{_zz_when_Fp16Ops_l297_36,_zz__zz_when_Fp16Ops_l297_35},{_zz__zz_when_Fp16Ops_l297_35_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_39) begin
        _zz_when_Fp16Ops_l297_35 = {{{_zz_when_Fp16Ops_l297_36,8'hff},_zz_when_Fp16Ops_l231_39},13'h0};
      end else begin
        _zz_when_Fp16Ops_l297_35 = {{{_zz_when_Fp16Ops_l297_36,_zz__zz_when_Fp16Ops_l297_35_4},_zz_when_Fp16Ops_l231_39},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_428 = {6'd0, _zz_when_Fp16Ops_l231_39};
  assign _zz_when_Fp16Ops_l90_429 = _zz_when_Fp16Ops_l90_428[15 : 8];
  assign _zz_when_Fp16Ops_l90_430 = (_zz_when_Fp16Ops_l90_429 == 8'h0);
  assign _zz_when_Fp16Ops_l90_431 = (_zz_when_Fp16Ops_l90_430 ? _zz_when_Fp16Ops_l90_428[7 : 0] : _zz_when_Fp16Ops_l90_429);
  assign _zz_when_Fp16Ops_l90_432 = _zz_when_Fp16Ops_l90_431[7 : 4];
  assign _zz_when_Fp16Ops_l90_433 = (_zz_when_Fp16Ops_l90_432 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_434 = (_zz_when_Fp16Ops_l90_433 ? _zz_when_Fp16Ops_l90_431[3 : 0] : _zz_when_Fp16Ops_l90_432);
  assign when_Fp16Ops_l90_61 = _zz_when_Fp16Ops_l90_434[3];
  always @(*) begin
    if(when_Fp16Ops_l90_61) begin
      _zz_when_Fp16Ops_l297_37 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_61) begin
        _zz_when_Fp16Ops_l297_37 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_61) begin
          _zz_when_Fp16Ops_l297_37 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_61) begin
            _zz_when_Fp16Ops_l297_37 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l297_37 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_61 = _zz_when_Fp16Ops_l90_434[2];
  assign when_Fp16Ops_l94_61 = _zz_when_Fp16Ops_l90_434[1];
  assign when_Fp16Ops_l96_61 = _zz_when_Fp16Ops_l90_434[0];
  assign _zz_when_Fp16Ops_l297_38 = (_zz_when_Fp16Ops_l90_433 ? _zz__zz_when_Fp16Ops_l297_38 : _zz__zz_when_Fp16Ops_l297_38_2);
  assign _zz_when_Fp16Ops_l297_39 = (_zz__zz_when_Fp16Ops_l297_39 + 5'h01);
  assign when_Fp16Ops_l243_39 = (_zz_when_Fp16Ops_l230_95 == 5'h1f);
  assign _zz_when_Fp16Ops_l284_14 = accum_fp_7[31];
  assign _zz_when_Fp16Ops_l284_15 = _zz_when_Fp16Ops_l297_35[31];
  assign _zz_when_Fp16Ops_l323_28 = accum_fp_7[30 : 23];
  assign _zz_when_Fp16Ops_l323_29 = _zz_when_Fp16Ops_l297_35[30 : 23];
  assign when_Fp16Ops_l295_7 = (accum_fp_7[30 : 0] == 31'h0);
  assign when_Fp16Ops_l297_7 = (_zz_when_Fp16Ops_l297_35[30 : 0] == 31'h0);
  assign when_Fp16Ops_l289_7 = ((accum_fp_7[30 : 23] == 8'hff) && (accum_fp_7[22 : 0] == 23'h0));
  assign when_Fp16Ops_l291_7 = ((_zz_when_Fp16Ops_l297_35[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l297_35[22 : 0] == 23'h0));
  assign when_Fp16Ops_l280_7 = (((accum_fp_7[30 : 23] == 8'hff) && (accum_fp_7[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l297_35[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l297_35[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l280_7) begin
      _zz_accum_fp_7 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l283_7) begin
        if(when_Fp16Ops_l284_7) begin
          _zz_accum_fp_7 = 32'h7fc00000;
        end else begin
          _zz_accum_fp_7 = accum_fp_7;
        end
      end else begin
        if(when_Fp16Ops_l289_7) begin
          _zz_accum_fp_7 = accum_fp_7;
        end else begin
          if(when_Fp16Ops_l291_7) begin
            _zz_accum_fp_7 = _zz_when_Fp16Ops_l297_35;
          end else begin
            if(when_Fp16Ops_l293_7) begin
              _zz_accum_fp_7 = 32'h0;
            end else begin
              if(when_Fp16Ops_l295_7) begin
                _zz_accum_fp_7 = _zz_when_Fp16Ops_l297_35;
              end else begin
                if(when_Fp16Ops_l297_7) begin
                  _zz_accum_fp_7 = accum_fp_7;
                end else begin
                  if(when_Fp16Ops_l342_7) begin
                    _zz_accum_fp_7 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l395_7) begin
                      _zz_accum_fp_7 = {{_zz_when_Fp16Ops_l334_31,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l397_7) begin
                        _zz_accum_fp_7 = {_zz_when_Fp16Ops_l334_31,31'h0};
                      end else begin
                        _zz_accum_fp_7 = {{_zz_when_Fp16Ops_l334_31,_zz__zz_accum_fp_7},_zz_accum_fp_7_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l284_7 = (_zz_when_Fp16Ops_l284_14 != _zz_when_Fp16Ops_l284_15);
  assign _zz_when_Fp16Ops_l334_28 = {1'b1,accum_fp_7[22 : 0]};
  assign _zz_when_Fp16Ops_l334_29 = {1'b1,_zz_when_Fp16Ops_l297_35[22 : 0]};
  assign _zz_when_Fp16Ops_l334_30 = ((_zz_when_Fp16Ops_l323_28 < _zz_when_Fp16Ops_l323_29) || ((_zz_when_Fp16Ops_l323_29 == _zz_when_Fp16Ops_l323_28) && (_zz_when_Fp16Ops_l334_28 < _zz_when_Fp16Ops_l334_29)));
  assign _zz_when_Fp16Ops_l334_31 = (_zz_when_Fp16Ops_l334_30 ? _zz_when_Fp16Ops_l284_15 : _zz_when_Fp16Ops_l284_14);
  assign _zz_when_Fp16Ops_l323_30 = (_zz_when_Fp16Ops_l334_30 ? _zz_when_Fp16Ops_l323_29 : _zz_when_Fp16Ops_l323_28);
  assign _zz_when_Fp16Ops_l323_31 = (_zz_when_Fp16Ops_l323_30 - (_zz_when_Fp16Ops_l334_30 ? _zz_when_Fp16Ops_l323_28 : _zz_when_Fp16Ops_l323_29));
  assign _zz_when_Fp16Ops_l342_21 = {(_zz_when_Fp16Ops_l334_30 ? _zz_when_Fp16Ops_l334_29 : _zz_when_Fp16Ops_l334_28),2'b00};
  assign when_Fp16Ops_l323_7 = (8'h1a <= _zz_when_Fp16Ops_l323_31);
  always @(*) begin
    if(when_Fp16Ops_l323_7) begin
      _zz_when_Fp16Ops_l342_22 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l342_22 = ({(_zz_when_Fp16Ops_l334_30 ? _zz_when_Fp16Ops_l334_28 : _zz_when_Fp16Ops_l334_29),2'b00} >>> _zz_when_Fp16Ops_l323_31);
    end
  end

  assign when_Fp16Ops_l334_7 = (_zz_when_Fp16Ops_l334_31 != (_zz_when_Fp16Ops_l334_30 ? _zz_when_Fp16Ops_l284_14 : _zz_when_Fp16Ops_l284_15));
  always @(*) begin
    if(when_Fp16Ops_l334_7) begin
      _zz_when_Fp16Ops_l342_23 = (_zz__zz_when_Fp16Ops_l342_23 - _zz__zz_when_Fp16Ops_l342_23_1);
    end else begin
      _zz_when_Fp16Ops_l342_23 = (_zz__zz_when_Fp16Ops_l342_23_2 + _zz__zz_when_Fp16Ops_l342_23_3);
    end
  end

  assign when_Fp16Ops_l342_7 = (_zz_when_Fp16Ops_l342_23 == 27'h0);
  assign _zz_when_Fp16Ops_l372_77 = {21'd0, _zz_when_Fp16Ops_l342_23};
  assign _zz_when_Fp16Ops_l372_78 = _zz_when_Fp16Ops_l372_77[47 : 16];
  assign _zz_when_Fp16Ops_l372_79 = _zz_when_Fp16Ops_l372_78[31 : 16];
  assign _zz_when_Fp16Ops_l372_80 = (_zz_when_Fp16Ops_l372_79 == 16'h0);
  assign _zz_when_Fp16Ops_l90_435 = (_zz_when_Fp16Ops_l372_80 ? _zz_when_Fp16Ops_l372_78[15 : 0] : _zz_when_Fp16Ops_l372_79);
  assign _zz_when_Fp16Ops_l90_436 = _zz_when_Fp16Ops_l90_435[15 : 8];
  assign _zz_when_Fp16Ops_l90_437 = (_zz_when_Fp16Ops_l90_436 == 8'h0);
  assign _zz_when_Fp16Ops_l90_438 = (_zz_when_Fp16Ops_l90_437 ? _zz_when_Fp16Ops_l90_435[7 : 0] : _zz_when_Fp16Ops_l90_436);
  assign _zz_when_Fp16Ops_l90_439 = _zz_when_Fp16Ops_l90_438[7 : 4];
  assign _zz_when_Fp16Ops_l90_440 = (_zz_when_Fp16Ops_l90_439 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_441 = (_zz_when_Fp16Ops_l90_440 ? _zz_when_Fp16Ops_l90_438[3 : 0] : _zz_when_Fp16Ops_l90_439);
  assign when_Fp16Ops_l90_62 = _zz_when_Fp16Ops_l90_441[3];
  always @(*) begin
    if(when_Fp16Ops_l90_62) begin
      _zz_when_Fp16Ops_l372_81 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_62) begin
        _zz_when_Fp16Ops_l372_81 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_62) begin
          _zz_when_Fp16Ops_l372_81 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_62) begin
            _zz_when_Fp16Ops_l372_81 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_81 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_62 = _zz_when_Fp16Ops_l90_441[2];
  assign when_Fp16Ops_l94_62 = _zz_when_Fp16Ops_l90_441[1];
  assign when_Fp16Ops_l96_62 = _zz_when_Fp16Ops_l90_441[0];
  assign _zz_when_Fp16Ops_l372_82 = (_zz_when_Fp16Ops_l90_440 ? _zz__zz_when_Fp16Ops_l372_82 : _zz__zz_when_Fp16Ops_l372_82_2);
  assign _zz_when_Fp16Ops_l372_83 = (_zz_when_Fp16Ops_l90_437 ? _zz__zz_when_Fp16Ops_l372_83 : _zz__zz_when_Fp16Ops_l372_83_2);
  assign _zz_when_Fp16Ops_l90_442 = _zz_when_Fp16Ops_l372_77[15 : 0];
  assign _zz_when_Fp16Ops_l90_443 = _zz_when_Fp16Ops_l90_442[15 : 8];
  assign _zz_when_Fp16Ops_l372_84 = (_zz_when_Fp16Ops_l90_443 == 8'h0);
  assign _zz_when_Fp16Ops_l90_444 = (_zz_when_Fp16Ops_l372_84 ? _zz_when_Fp16Ops_l90_442[7 : 0] : _zz_when_Fp16Ops_l90_443);
  assign _zz_when_Fp16Ops_l90_445 = _zz_when_Fp16Ops_l90_444[7 : 4];
  assign _zz_when_Fp16Ops_l90_446 = (_zz_when_Fp16Ops_l90_445 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_447 = (_zz_when_Fp16Ops_l90_446 ? _zz_when_Fp16Ops_l90_444[3 : 0] : _zz_when_Fp16Ops_l90_445);
  assign when_Fp16Ops_l90_63 = _zz_when_Fp16Ops_l90_447[3];
  always @(*) begin
    if(when_Fp16Ops_l90_63) begin
      _zz_when_Fp16Ops_l372_85 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_63) begin
        _zz_when_Fp16Ops_l372_85 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_63) begin
          _zz_when_Fp16Ops_l372_85 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_63) begin
            _zz_when_Fp16Ops_l372_85 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_85 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_63 = _zz_when_Fp16Ops_l90_447[2];
  assign when_Fp16Ops_l94_63 = _zz_when_Fp16Ops_l90_447[1];
  assign when_Fp16Ops_l96_63 = _zz_when_Fp16Ops_l90_447[0];
  assign _zz_when_Fp16Ops_l372_86 = (_zz_when_Fp16Ops_l90_446 ? _zz__zz_when_Fp16Ops_l372_86 : _zz__zz_when_Fp16Ops_l372_86_2);
  assign _zz_when_Fp16Ops_l372_87 = (6'h2f - ((_zz_when_Fp16Ops_l372_78 == 32'h0) ? _zz__zz_when_Fp16Ops_l372_87 : (_zz_when_Fp16Ops_l372_80 ? _zz__zz_when_Fp16Ops_l372_87_6 : _zz__zz_when_Fp16Ops_l372_87_8)));
  assign when_Fp16Ops_l372_7 = (6'h19 < _zz_when_Fp16Ops_l372_87);
  always @(*) begin
    if(when_Fp16Ops_l372_7) begin
      _zz_when_Fp16Ops_l389_14 = (_zz_when_Fp16Ops_l342_23 >>> _zz__zz_when_Fp16Ops_l389_14);
    end else begin
      if(when_Fp16Ops_l374_7) begin
        _zz_when_Fp16Ops_l389_14 = (_zz_when_Fp16Ops_l342_23 <<< _zz__zz_when_Fp16Ops_l389_14_2);
      end else begin
        _zz_when_Fp16Ops_l389_14 = _zz_when_Fp16Ops_l342_23;
      end
    end
  end

  assign when_Fp16Ops_l374_7 = (_zz_when_Fp16Ops_l372_87 < 6'h19);
  assign _zz_when_Fp16Ops_l389_15 = (_zz__zz_when_Fp16Ops_l389_15 + _zz__zz_when_Fp16Ops_l389_15_2);
  assign when_Fp16Ops_l389_7 = _zz_when_Fp16Ops_l389_15[23];
  assign _zz_when_Fp16Ops_l395_7 = ($signed(_zz__zz_when_Fp16Ops_l395_7_1) + $signed(_zz__zz_when_Fp16Ops_l395_7_7));
  always @(*) begin
    if(when_Fp16Ops_l389_7) begin
      _zz_accum_fp_7_1 = 23'h0;
    end else begin
      _zz_accum_fp_7_1 = _zz_when_Fp16Ops_l389_15[22 : 0];
    end
  end

  assign when_Fp16Ops_l395_7 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l395_7));
  assign when_Fp16Ops_l397_7 = ($signed(_zz_when_Fp16Ops_l395_7) <= $signed(10'h0));
  assign when_Fp16Ops_l283_7 = (when_Fp16Ops_l289_7 && when_Fp16Ops_l291_7);
  assign when_Fp16Ops_l293_7 = (when_Fp16Ops_l295_7 && when_Fp16Ops_l297_7);
  assign when_MacArrayV2_l279 = (colCnt == 3'b111);
  assign when_MacArrayV2_l282 = (14'h0 < kRemain);
  assign when_MacArrayV2_l311 = (lat_mode == MODE_FP16);
  assign _zz_result_raw_reg_0_1 = accum_fp_0[31];
  assign _zz_result_raw_reg_0_2 = {1'b1,accum_fp_0[22 : 0]};
  assign _zz_when_Fp16Ops_l473_16 = ($signed(_zz__zz_when_Fp16Ops_l473_16) - $signed(10'h070));
  assign when_Fp16Ops_l473_16 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_16));
  assign when_Fp16Ops_l461_16 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_16)) && ($signed(_zz_when_Fp16Ops_l473_16) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_16 = (($signed(_zz_when_Fp16Ops_l473_16) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_16)));
  assign _zz_result_raw_reg_0_3 = {8'h0,_zz_result_raw_reg_0_2};
  assign _zz_result_raw_reg_0_4 = (_zz__zz_result_raw_reg_0_4 - 5'h02);
  assign _zz_result_raw_reg_0_5 = (_zz_result_raw_reg_0_3 >>> _zz_result_raw_reg_0_4);
  always @(*) begin
    if(when_Fp16Ops_l461_16) begin
      _zz_result_raw_reg_0_6 = _zz_result_raw_reg_0_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_16) begin
        _zz_result_raw_reg_0_6 = _zz_result_raw_reg_0_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_16) begin
          _zz_result_raw_reg_0_6 = 10'h0;
        end else begin
          _zz_result_raw_reg_0_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_16) begin
      _zz_result_raw_reg_0_7 = _zz_result_raw_reg_0_2[12];
    end else begin
      if(when_Fp16Ops_l467_16) begin
        _zz_result_raw_reg_0_7 = _zz_result_raw_reg_0_5[1];
      end else begin
        if(when_Fp16Ops_l473_16) begin
          _zz_result_raw_reg_0_7 = 1'b0;
        end else begin
          _zz_result_raw_reg_0_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_16) begin
      _zz_result_raw_reg_0_8 = _zz_result_raw_reg_0_2[11];
    end else begin
      if(when_Fp16Ops_l467_16) begin
        _zz_result_raw_reg_0_8 = _zz_result_raw_reg_0_5[0];
      end else begin
        if(when_Fp16Ops_l473_16) begin
          _zz_result_raw_reg_0_8 = 1'b0;
        end else begin
          _zz_result_raw_reg_0_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_16) begin
      _zz_result_raw_reg_0_9 = (|_zz_result_raw_reg_0_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_16) begin
        _zz_result_raw_reg_0_9 = (|(_zz_result_raw_reg_0_3 & _zz__zz_result_raw_reg_0_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_16) begin
          _zz_result_raw_reg_0_9 = 1'b0;
        end else begin
          _zz_result_raw_reg_0_9 = (|_zz_result_raw_reg_0_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_16) begin
      _zz_when_Fp16Ops_l499_120 = _zz_when_Fp16Ops_l473_16;
    end else begin
      if(when_Fp16Ops_l467_16) begin
        _zz_when_Fp16Ops_l499_120 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_16) begin
          _zz_when_Fp16Ops_l499_120 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_120 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_raw_reg_0_10 = (_zz__zz_result_raw_reg_0_10 + _zz__zz_result_raw_reg_0_10_1);
  assign _zz_when_Fp16Ops_l499_121 = _zz_result_raw_reg_0_10[10];
  assign _zz_when_Fp16Ops_l499_122 = ($signed(_zz_when_Fp16Ops_l499_120) + $signed(_zz__zz_when_Fp16Ops_l499_122));
  assign _zz_result_raw_reg_0_11 = (_zz_when_Fp16Ops_l499_121 ? 10'h0 : _zz_result_raw_reg_0_10[9 : 0]);
  assign when_Fp16Ops_l496_16 = ((accum_fp_0[30 : 23] == 8'hff) && (accum_fp_0[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_16) begin
      _zz_result_raw_reg_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_16) begin
        _zz_result_raw_reg_0 = {{_zz_result_raw_reg_0_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_16) begin
          _zz_result_raw_reg_0 = {_zz_result_raw_reg_0_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499_16) begin
            _zz_result_raw_reg_0 = {{_zz_result_raw_reg_0_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_16) begin
              _zz_result_raw_reg_0 = {{_zz_result_raw_reg_0_1,5'h0},_zz_result_raw_reg_0_11};
            end else begin
              if(when_Fp16Ops_l501_16) begin
                _zz_result_raw_reg_0 = {{_zz_result_raw_reg_0_1,_zz__zz_result_raw_reg_0},_zz_result_raw_reg_0_11};
              end else begin
                _zz_result_raw_reg_0 = {_zz_result_raw_reg_0_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_16 = ((accum_fp_0[30 : 23] == 8'hff) && (accum_fp_0[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_16 = (accum_fp_0[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_16 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_122));
  assign when_Fp16Ops_l500_16 = ($signed(_zz_when_Fp16Ops_l499_122) == $signed(10'h0));
  assign when_Fp16Ops_l501_16 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_122));
  assign when_MacArrayV2_l311_1 = (lat_mode == MODE_FP16);
  assign _zz_result_raw_reg_1_1 = accum_fp_1[31];
  assign _zz_result_raw_reg_1_2 = {1'b1,accum_fp_1[22 : 0]};
  assign _zz_when_Fp16Ops_l473_17 = ($signed(_zz__zz_when_Fp16Ops_l473_17) - $signed(10'h070));
  assign when_Fp16Ops_l473_17 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_17));
  assign when_Fp16Ops_l461_17 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_17)) && ($signed(_zz_when_Fp16Ops_l473_17) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_17 = (($signed(_zz_when_Fp16Ops_l473_17) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_17)));
  assign _zz_result_raw_reg_1_3 = {8'h0,_zz_result_raw_reg_1_2};
  assign _zz_result_raw_reg_1_4 = (_zz__zz_result_raw_reg_1_4 - 5'h02);
  assign _zz_result_raw_reg_1_5 = (_zz_result_raw_reg_1_3 >>> _zz_result_raw_reg_1_4);
  always @(*) begin
    if(when_Fp16Ops_l461_17) begin
      _zz_result_raw_reg_1_6 = _zz_result_raw_reg_1_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_17) begin
        _zz_result_raw_reg_1_6 = _zz_result_raw_reg_1_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_17) begin
          _zz_result_raw_reg_1_6 = 10'h0;
        end else begin
          _zz_result_raw_reg_1_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_17) begin
      _zz_result_raw_reg_1_7 = _zz_result_raw_reg_1_2[12];
    end else begin
      if(when_Fp16Ops_l467_17) begin
        _zz_result_raw_reg_1_7 = _zz_result_raw_reg_1_5[1];
      end else begin
        if(when_Fp16Ops_l473_17) begin
          _zz_result_raw_reg_1_7 = 1'b0;
        end else begin
          _zz_result_raw_reg_1_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_17) begin
      _zz_result_raw_reg_1_8 = _zz_result_raw_reg_1_2[11];
    end else begin
      if(when_Fp16Ops_l467_17) begin
        _zz_result_raw_reg_1_8 = _zz_result_raw_reg_1_5[0];
      end else begin
        if(when_Fp16Ops_l473_17) begin
          _zz_result_raw_reg_1_8 = 1'b0;
        end else begin
          _zz_result_raw_reg_1_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_17) begin
      _zz_result_raw_reg_1_9 = (|_zz_result_raw_reg_1_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_17) begin
        _zz_result_raw_reg_1_9 = (|(_zz_result_raw_reg_1_3 & _zz__zz_result_raw_reg_1_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_17) begin
          _zz_result_raw_reg_1_9 = 1'b0;
        end else begin
          _zz_result_raw_reg_1_9 = (|_zz_result_raw_reg_1_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_17) begin
      _zz_when_Fp16Ops_l499_123 = _zz_when_Fp16Ops_l473_17;
    end else begin
      if(when_Fp16Ops_l467_17) begin
        _zz_when_Fp16Ops_l499_123 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_17) begin
          _zz_when_Fp16Ops_l499_123 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_123 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_raw_reg_1_10 = (_zz__zz_result_raw_reg_1_10 + _zz__zz_result_raw_reg_1_10_1);
  assign _zz_when_Fp16Ops_l499_124 = _zz_result_raw_reg_1_10[10];
  assign _zz_when_Fp16Ops_l499_125 = ($signed(_zz_when_Fp16Ops_l499_123) + $signed(_zz__zz_when_Fp16Ops_l499_125));
  assign _zz_result_raw_reg_1_11 = (_zz_when_Fp16Ops_l499_124 ? 10'h0 : _zz_result_raw_reg_1_10[9 : 0]);
  assign when_Fp16Ops_l496_17 = ((accum_fp_1[30 : 23] == 8'hff) && (accum_fp_1[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_17) begin
      _zz_result_raw_reg_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_17) begin
        _zz_result_raw_reg_1 = {{_zz_result_raw_reg_1_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_17) begin
          _zz_result_raw_reg_1 = {_zz_result_raw_reg_1_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499_17) begin
            _zz_result_raw_reg_1 = {{_zz_result_raw_reg_1_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_17) begin
              _zz_result_raw_reg_1 = {{_zz_result_raw_reg_1_1,5'h0},_zz_result_raw_reg_1_11};
            end else begin
              if(when_Fp16Ops_l501_17) begin
                _zz_result_raw_reg_1 = {{_zz_result_raw_reg_1_1,_zz__zz_result_raw_reg_1},_zz_result_raw_reg_1_11};
              end else begin
                _zz_result_raw_reg_1 = {_zz_result_raw_reg_1_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_17 = ((accum_fp_1[30 : 23] == 8'hff) && (accum_fp_1[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_17 = (accum_fp_1[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_17 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_125));
  assign when_Fp16Ops_l500_17 = ($signed(_zz_when_Fp16Ops_l499_125) == $signed(10'h0));
  assign when_Fp16Ops_l501_17 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_125));
  assign when_MacArrayV2_l311_2 = (lat_mode == MODE_FP16);
  assign _zz_result_raw_reg_2_1 = accum_fp_2[31];
  assign _zz_result_raw_reg_2_2 = {1'b1,accum_fp_2[22 : 0]};
  assign _zz_when_Fp16Ops_l473_18 = ($signed(_zz__zz_when_Fp16Ops_l473_18) - $signed(10'h070));
  assign when_Fp16Ops_l473_18 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_18));
  assign when_Fp16Ops_l461_18 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_18)) && ($signed(_zz_when_Fp16Ops_l473_18) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_18 = (($signed(_zz_when_Fp16Ops_l473_18) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_18)));
  assign _zz_result_raw_reg_2_3 = {8'h0,_zz_result_raw_reg_2_2};
  assign _zz_result_raw_reg_2_4 = (_zz__zz_result_raw_reg_2_4 - 5'h02);
  assign _zz_result_raw_reg_2_5 = (_zz_result_raw_reg_2_3 >>> _zz_result_raw_reg_2_4);
  always @(*) begin
    if(when_Fp16Ops_l461_18) begin
      _zz_result_raw_reg_2_6 = _zz_result_raw_reg_2_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_18) begin
        _zz_result_raw_reg_2_6 = _zz_result_raw_reg_2_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_18) begin
          _zz_result_raw_reg_2_6 = 10'h0;
        end else begin
          _zz_result_raw_reg_2_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_18) begin
      _zz_result_raw_reg_2_7 = _zz_result_raw_reg_2_2[12];
    end else begin
      if(when_Fp16Ops_l467_18) begin
        _zz_result_raw_reg_2_7 = _zz_result_raw_reg_2_5[1];
      end else begin
        if(when_Fp16Ops_l473_18) begin
          _zz_result_raw_reg_2_7 = 1'b0;
        end else begin
          _zz_result_raw_reg_2_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_18) begin
      _zz_result_raw_reg_2_8 = _zz_result_raw_reg_2_2[11];
    end else begin
      if(when_Fp16Ops_l467_18) begin
        _zz_result_raw_reg_2_8 = _zz_result_raw_reg_2_5[0];
      end else begin
        if(when_Fp16Ops_l473_18) begin
          _zz_result_raw_reg_2_8 = 1'b0;
        end else begin
          _zz_result_raw_reg_2_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_18) begin
      _zz_result_raw_reg_2_9 = (|_zz_result_raw_reg_2_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_18) begin
        _zz_result_raw_reg_2_9 = (|(_zz_result_raw_reg_2_3 & _zz__zz_result_raw_reg_2_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_18) begin
          _zz_result_raw_reg_2_9 = 1'b0;
        end else begin
          _zz_result_raw_reg_2_9 = (|_zz_result_raw_reg_2_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_18) begin
      _zz_when_Fp16Ops_l499_126 = _zz_when_Fp16Ops_l473_18;
    end else begin
      if(when_Fp16Ops_l467_18) begin
        _zz_when_Fp16Ops_l499_126 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_18) begin
          _zz_when_Fp16Ops_l499_126 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_126 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_raw_reg_2_10 = (_zz__zz_result_raw_reg_2_10 + _zz__zz_result_raw_reg_2_10_1);
  assign _zz_when_Fp16Ops_l499_127 = _zz_result_raw_reg_2_10[10];
  assign _zz_when_Fp16Ops_l499_128 = ($signed(_zz_when_Fp16Ops_l499_126) + $signed(_zz__zz_when_Fp16Ops_l499_128));
  assign _zz_result_raw_reg_2_11 = (_zz_when_Fp16Ops_l499_127 ? 10'h0 : _zz_result_raw_reg_2_10[9 : 0]);
  assign when_Fp16Ops_l496_18 = ((accum_fp_2[30 : 23] == 8'hff) && (accum_fp_2[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_18) begin
      _zz_result_raw_reg_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_18) begin
        _zz_result_raw_reg_2 = {{_zz_result_raw_reg_2_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_18) begin
          _zz_result_raw_reg_2 = {_zz_result_raw_reg_2_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499_18) begin
            _zz_result_raw_reg_2 = {{_zz_result_raw_reg_2_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_18) begin
              _zz_result_raw_reg_2 = {{_zz_result_raw_reg_2_1,5'h0},_zz_result_raw_reg_2_11};
            end else begin
              if(when_Fp16Ops_l501_18) begin
                _zz_result_raw_reg_2 = {{_zz_result_raw_reg_2_1,_zz__zz_result_raw_reg_2},_zz_result_raw_reg_2_11};
              end else begin
                _zz_result_raw_reg_2 = {_zz_result_raw_reg_2_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_18 = ((accum_fp_2[30 : 23] == 8'hff) && (accum_fp_2[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_18 = (accum_fp_2[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_18 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_128));
  assign when_Fp16Ops_l500_18 = ($signed(_zz_when_Fp16Ops_l499_128) == $signed(10'h0));
  assign when_Fp16Ops_l501_18 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_128));
  assign when_MacArrayV2_l311_3 = (lat_mode == MODE_FP16);
  assign _zz_result_raw_reg_3_1 = accum_fp_3[31];
  assign _zz_result_raw_reg_3_2 = {1'b1,accum_fp_3[22 : 0]};
  assign _zz_when_Fp16Ops_l473_19 = ($signed(_zz__zz_when_Fp16Ops_l473_19) - $signed(10'h070));
  assign when_Fp16Ops_l473_19 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_19));
  assign when_Fp16Ops_l461_19 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_19)) && ($signed(_zz_when_Fp16Ops_l473_19) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_19 = (($signed(_zz_when_Fp16Ops_l473_19) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_19)));
  assign _zz_result_raw_reg_3_3 = {8'h0,_zz_result_raw_reg_3_2};
  assign _zz_result_raw_reg_3_4 = (_zz__zz_result_raw_reg_3_4 - 5'h02);
  assign _zz_result_raw_reg_3_5 = (_zz_result_raw_reg_3_3 >>> _zz_result_raw_reg_3_4);
  always @(*) begin
    if(when_Fp16Ops_l461_19) begin
      _zz_result_raw_reg_3_6 = _zz_result_raw_reg_3_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_19) begin
        _zz_result_raw_reg_3_6 = _zz_result_raw_reg_3_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_19) begin
          _zz_result_raw_reg_3_6 = 10'h0;
        end else begin
          _zz_result_raw_reg_3_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_19) begin
      _zz_result_raw_reg_3_7 = _zz_result_raw_reg_3_2[12];
    end else begin
      if(when_Fp16Ops_l467_19) begin
        _zz_result_raw_reg_3_7 = _zz_result_raw_reg_3_5[1];
      end else begin
        if(when_Fp16Ops_l473_19) begin
          _zz_result_raw_reg_3_7 = 1'b0;
        end else begin
          _zz_result_raw_reg_3_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_19) begin
      _zz_result_raw_reg_3_8 = _zz_result_raw_reg_3_2[11];
    end else begin
      if(when_Fp16Ops_l467_19) begin
        _zz_result_raw_reg_3_8 = _zz_result_raw_reg_3_5[0];
      end else begin
        if(when_Fp16Ops_l473_19) begin
          _zz_result_raw_reg_3_8 = 1'b0;
        end else begin
          _zz_result_raw_reg_3_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_19) begin
      _zz_result_raw_reg_3_9 = (|_zz_result_raw_reg_3_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_19) begin
        _zz_result_raw_reg_3_9 = (|(_zz_result_raw_reg_3_3 & _zz__zz_result_raw_reg_3_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_19) begin
          _zz_result_raw_reg_3_9 = 1'b0;
        end else begin
          _zz_result_raw_reg_3_9 = (|_zz_result_raw_reg_3_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_19) begin
      _zz_when_Fp16Ops_l499_129 = _zz_when_Fp16Ops_l473_19;
    end else begin
      if(when_Fp16Ops_l467_19) begin
        _zz_when_Fp16Ops_l499_129 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_19) begin
          _zz_when_Fp16Ops_l499_129 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_129 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_raw_reg_3_10 = (_zz__zz_result_raw_reg_3_10 + _zz__zz_result_raw_reg_3_10_1);
  assign _zz_when_Fp16Ops_l499_130 = _zz_result_raw_reg_3_10[10];
  assign _zz_when_Fp16Ops_l499_131 = ($signed(_zz_when_Fp16Ops_l499_129) + $signed(_zz__zz_when_Fp16Ops_l499_131));
  assign _zz_result_raw_reg_3_11 = (_zz_when_Fp16Ops_l499_130 ? 10'h0 : _zz_result_raw_reg_3_10[9 : 0]);
  assign when_Fp16Ops_l496_19 = ((accum_fp_3[30 : 23] == 8'hff) && (accum_fp_3[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_19) begin
      _zz_result_raw_reg_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_19) begin
        _zz_result_raw_reg_3 = {{_zz_result_raw_reg_3_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_19) begin
          _zz_result_raw_reg_3 = {_zz_result_raw_reg_3_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499_19) begin
            _zz_result_raw_reg_3 = {{_zz_result_raw_reg_3_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_19) begin
              _zz_result_raw_reg_3 = {{_zz_result_raw_reg_3_1,5'h0},_zz_result_raw_reg_3_11};
            end else begin
              if(when_Fp16Ops_l501_19) begin
                _zz_result_raw_reg_3 = {{_zz_result_raw_reg_3_1,_zz__zz_result_raw_reg_3},_zz_result_raw_reg_3_11};
              end else begin
                _zz_result_raw_reg_3 = {_zz_result_raw_reg_3_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_19 = ((accum_fp_3[30 : 23] == 8'hff) && (accum_fp_3[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_19 = (accum_fp_3[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_19 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_131));
  assign when_Fp16Ops_l500_19 = ($signed(_zz_when_Fp16Ops_l499_131) == $signed(10'h0));
  assign when_Fp16Ops_l501_19 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_131));
  assign when_MacArrayV2_l311_4 = (lat_mode == MODE_FP16);
  assign _zz_result_raw_reg_4_1 = accum_fp_4[31];
  assign _zz_result_raw_reg_4_2 = {1'b1,accum_fp_4[22 : 0]};
  assign _zz_when_Fp16Ops_l473_20 = ($signed(_zz__zz_when_Fp16Ops_l473_20) - $signed(10'h070));
  assign when_Fp16Ops_l473_20 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_20));
  assign when_Fp16Ops_l461_20 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_20)) && ($signed(_zz_when_Fp16Ops_l473_20) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_20 = (($signed(_zz_when_Fp16Ops_l473_20) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_20)));
  assign _zz_result_raw_reg_4_3 = {8'h0,_zz_result_raw_reg_4_2};
  assign _zz_result_raw_reg_4_4 = (_zz__zz_result_raw_reg_4_4 - 5'h02);
  assign _zz_result_raw_reg_4_5 = (_zz_result_raw_reg_4_3 >>> _zz_result_raw_reg_4_4);
  always @(*) begin
    if(when_Fp16Ops_l461_20) begin
      _zz_result_raw_reg_4_6 = _zz_result_raw_reg_4_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_20) begin
        _zz_result_raw_reg_4_6 = _zz_result_raw_reg_4_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_20) begin
          _zz_result_raw_reg_4_6 = 10'h0;
        end else begin
          _zz_result_raw_reg_4_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_20) begin
      _zz_result_raw_reg_4_7 = _zz_result_raw_reg_4_2[12];
    end else begin
      if(when_Fp16Ops_l467_20) begin
        _zz_result_raw_reg_4_7 = _zz_result_raw_reg_4_5[1];
      end else begin
        if(when_Fp16Ops_l473_20) begin
          _zz_result_raw_reg_4_7 = 1'b0;
        end else begin
          _zz_result_raw_reg_4_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_20) begin
      _zz_result_raw_reg_4_8 = _zz_result_raw_reg_4_2[11];
    end else begin
      if(when_Fp16Ops_l467_20) begin
        _zz_result_raw_reg_4_8 = _zz_result_raw_reg_4_5[0];
      end else begin
        if(when_Fp16Ops_l473_20) begin
          _zz_result_raw_reg_4_8 = 1'b0;
        end else begin
          _zz_result_raw_reg_4_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_20) begin
      _zz_result_raw_reg_4_9 = (|_zz_result_raw_reg_4_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_20) begin
        _zz_result_raw_reg_4_9 = (|(_zz_result_raw_reg_4_3 & _zz__zz_result_raw_reg_4_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_20) begin
          _zz_result_raw_reg_4_9 = 1'b0;
        end else begin
          _zz_result_raw_reg_4_9 = (|_zz_result_raw_reg_4_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_20) begin
      _zz_when_Fp16Ops_l499_132 = _zz_when_Fp16Ops_l473_20;
    end else begin
      if(when_Fp16Ops_l467_20) begin
        _zz_when_Fp16Ops_l499_132 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_20) begin
          _zz_when_Fp16Ops_l499_132 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_132 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_raw_reg_4_10 = (_zz__zz_result_raw_reg_4_10 + _zz__zz_result_raw_reg_4_10_1);
  assign _zz_when_Fp16Ops_l499_133 = _zz_result_raw_reg_4_10[10];
  assign _zz_when_Fp16Ops_l499_134 = ($signed(_zz_when_Fp16Ops_l499_132) + $signed(_zz__zz_when_Fp16Ops_l499_134));
  assign _zz_result_raw_reg_4_11 = (_zz_when_Fp16Ops_l499_133 ? 10'h0 : _zz_result_raw_reg_4_10[9 : 0]);
  assign when_Fp16Ops_l496_20 = ((accum_fp_4[30 : 23] == 8'hff) && (accum_fp_4[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_20) begin
      _zz_result_raw_reg_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_20) begin
        _zz_result_raw_reg_4 = {{_zz_result_raw_reg_4_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_20) begin
          _zz_result_raw_reg_4 = {_zz_result_raw_reg_4_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499_20) begin
            _zz_result_raw_reg_4 = {{_zz_result_raw_reg_4_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_20) begin
              _zz_result_raw_reg_4 = {{_zz_result_raw_reg_4_1,5'h0},_zz_result_raw_reg_4_11};
            end else begin
              if(when_Fp16Ops_l501_20) begin
                _zz_result_raw_reg_4 = {{_zz_result_raw_reg_4_1,_zz__zz_result_raw_reg_4},_zz_result_raw_reg_4_11};
              end else begin
                _zz_result_raw_reg_4 = {_zz_result_raw_reg_4_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_20 = ((accum_fp_4[30 : 23] == 8'hff) && (accum_fp_4[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_20 = (accum_fp_4[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_20 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_134));
  assign when_Fp16Ops_l500_20 = ($signed(_zz_when_Fp16Ops_l499_134) == $signed(10'h0));
  assign when_Fp16Ops_l501_20 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_134));
  assign when_MacArrayV2_l311_5 = (lat_mode == MODE_FP16);
  assign _zz_result_raw_reg_5_1 = accum_fp_5[31];
  assign _zz_result_raw_reg_5_2 = {1'b1,accum_fp_5[22 : 0]};
  assign _zz_when_Fp16Ops_l473_21 = ($signed(_zz__zz_when_Fp16Ops_l473_21) - $signed(10'h070));
  assign when_Fp16Ops_l473_21 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_21));
  assign when_Fp16Ops_l461_21 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_21)) && ($signed(_zz_when_Fp16Ops_l473_21) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_21 = (($signed(_zz_when_Fp16Ops_l473_21) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_21)));
  assign _zz_result_raw_reg_5_3 = {8'h0,_zz_result_raw_reg_5_2};
  assign _zz_result_raw_reg_5_4 = (_zz__zz_result_raw_reg_5_4 - 5'h02);
  assign _zz_result_raw_reg_5_5 = (_zz_result_raw_reg_5_3 >>> _zz_result_raw_reg_5_4);
  always @(*) begin
    if(when_Fp16Ops_l461_21) begin
      _zz_result_raw_reg_5_6 = _zz_result_raw_reg_5_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_21) begin
        _zz_result_raw_reg_5_6 = _zz_result_raw_reg_5_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_21) begin
          _zz_result_raw_reg_5_6 = 10'h0;
        end else begin
          _zz_result_raw_reg_5_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_21) begin
      _zz_result_raw_reg_5_7 = _zz_result_raw_reg_5_2[12];
    end else begin
      if(when_Fp16Ops_l467_21) begin
        _zz_result_raw_reg_5_7 = _zz_result_raw_reg_5_5[1];
      end else begin
        if(when_Fp16Ops_l473_21) begin
          _zz_result_raw_reg_5_7 = 1'b0;
        end else begin
          _zz_result_raw_reg_5_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_21) begin
      _zz_result_raw_reg_5_8 = _zz_result_raw_reg_5_2[11];
    end else begin
      if(when_Fp16Ops_l467_21) begin
        _zz_result_raw_reg_5_8 = _zz_result_raw_reg_5_5[0];
      end else begin
        if(when_Fp16Ops_l473_21) begin
          _zz_result_raw_reg_5_8 = 1'b0;
        end else begin
          _zz_result_raw_reg_5_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_21) begin
      _zz_result_raw_reg_5_9 = (|_zz_result_raw_reg_5_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_21) begin
        _zz_result_raw_reg_5_9 = (|(_zz_result_raw_reg_5_3 & _zz__zz_result_raw_reg_5_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_21) begin
          _zz_result_raw_reg_5_9 = 1'b0;
        end else begin
          _zz_result_raw_reg_5_9 = (|_zz_result_raw_reg_5_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_21) begin
      _zz_when_Fp16Ops_l499_135 = _zz_when_Fp16Ops_l473_21;
    end else begin
      if(when_Fp16Ops_l467_21) begin
        _zz_when_Fp16Ops_l499_135 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_21) begin
          _zz_when_Fp16Ops_l499_135 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_135 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_raw_reg_5_10 = (_zz__zz_result_raw_reg_5_10 + _zz__zz_result_raw_reg_5_10_1);
  assign _zz_when_Fp16Ops_l499_136 = _zz_result_raw_reg_5_10[10];
  assign _zz_when_Fp16Ops_l499_137 = ($signed(_zz_when_Fp16Ops_l499_135) + $signed(_zz__zz_when_Fp16Ops_l499_137));
  assign _zz_result_raw_reg_5_11 = (_zz_when_Fp16Ops_l499_136 ? 10'h0 : _zz_result_raw_reg_5_10[9 : 0]);
  assign when_Fp16Ops_l496_21 = ((accum_fp_5[30 : 23] == 8'hff) && (accum_fp_5[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_21) begin
      _zz_result_raw_reg_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_21) begin
        _zz_result_raw_reg_5 = {{_zz_result_raw_reg_5_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_21) begin
          _zz_result_raw_reg_5 = {_zz_result_raw_reg_5_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499_21) begin
            _zz_result_raw_reg_5 = {{_zz_result_raw_reg_5_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_21) begin
              _zz_result_raw_reg_5 = {{_zz_result_raw_reg_5_1,5'h0},_zz_result_raw_reg_5_11};
            end else begin
              if(when_Fp16Ops_l501_21) begin
                _zz_result_raw_reg_5 = {{_zz_result_raw_reg_5_1,_zz__zz_result_raw_reg_5},_zz_result_raw_reg_5_11};
              end else begin
                _zz_result_raw_reg_5 = {_zz_result_raw_reg_5_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_21 = ((accum_fp_5[30 : 23] == 8'hff) && (accum_fp_5[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_21 = (accum_fp_5[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_21 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_137));
  assign when_Fp16Ops_l500_21 = ($signed(_zz_when_Fp16Ops_l499_137) == $signed(10'h0));
  assign when_Fp16Ops_l501_21 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_137));
  assign when_MacArrayV2_l311_6 = (lat_mode == MODE_FP16);
  assign _zz_result_raw_reg_6_1 = accum_fp_6[31];
  assign _zz_result_raw_reg_6_2 = {1'b1,accum_fp_6[22 : 0]};
  assign _zz_when_Fp16Ops_l473_22 = ($signed(_zz__zz_when_Fp16Ops_l473_22) - $signed(10'h070));
  assign when_Fp16Ops_l473_22 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_22));
  assign when_Fp16Ops_l461_22 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_22)) && ($signed(_zz_when_Fp16Ops_l473_22) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_22 = (($signed(_zz_when_Fp16Ops_l473_22) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_22)));
  assign _zz_result_raw_reg_6_3 = {8'h0,_zz_result_raw_reg_6_2};
  assign _zz_result_raw_reg_6_4 = (_zz__zz_result_raw_reg_6_4 - 5'h02);
  assign _zz_result_raw_reg_6_5 = (_zz_result_raw_reg_6_3 >>> _zz_result_raw_reg_6_4);
  always @(*) begin
    if(when_Fp16Ops_l461_22) begin
      _zz_result_raw_reg_6_6 = _zz_result_raw_reg_6_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_22) begin
        _zz_result_raw_reg_6_6 = _zz_result_raw_reg_6_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_22) begin
          _zz_result_raw_reg_6_6 = 10'h0;
        end else begin
          _zz_result_raw_reg_6_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_22) begin
      _zz_result_raw_reg_6_7 = _zz_result_raw_reg_6_2[12];
    end else begin
      if(when_Fp16Ops_l467_22) begin
        _zz_result_raw_reg_6_7 = _zz_result_raw_reg_6_5[1];
      end else begin
        if(when_Fp16Ops_l473_22) begin
          _zz_result_raw_reg_6_7 = 1'b0;
        end else begin
          _zz_result_raw_reg_6_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_22) begin
      _zz_result_raw_reg_6_8 = _zz_result_raw_reg_6_2[11];
    end else begin
      if(when_Fp16Ops_l467_22) begin
        _zz_result_raw_reg_6_8 = _zz_result_raw_reg_6_5[0];
      end else begin
        if(when_Fp16Ops_l473_22) begin
          _zz_result_raw_reg_6_8 = 1'b0;
        end else begin
          _zz_result_raw_reg_6_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_22) begin
      _zz_result_raw_reg_6_9 = (|_zz_result_raw_reg_6_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_22) begin
        _zz_result_raw_reg_6_9 = (|(_zz_result_raw_reg_6_3 & _zz__zz_result_raw_reg_6_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_22) begin
          _zz_result_raw_reg_6_9 = 1'b0;
        end else begin
          _zz_result_raw_reg_6_9 = (|_zz_result_raw_reg_6_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_22) begin
      _zz_when_Fp16Ops_l499_138 = _zz_when_Fp16Ops_l473_22;
    end else begin
      if(when_Fp16Ops_l467_22) begin
        _zz_when_Fp16Ops_l499_138 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_22) begin
          _zz_when_Fp16Ops_l499_138 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_138 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_raw_reg_6_10 = (_zz__zz_result_raw_reg_6_10 + _zz__zz_result_raw_reg_6_10_1);
  assign _zz_when_Fp16Ops_l499_139 = _zz_result_raw_reg_6_10[10];
  assign _zz_when_Fp16Ops_l499_140 = ($signed(_zz_when_Fp16Ops_l499_138) + $signed(_zz__zz_when_Fp16Ops_l499_140));
  assign _zz_result_raw_reg_6_11 = (_zz_when_Fp16Ops_l499_139 ? 10'h0 : _zz_result_raw_reg_6_10[9 : 0]);
  assign when_Fp16Ops_l496_22 = ((accum_fp_6[30 : 23] == 8'hff) && (accum_fp_6[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_22) begin
      _zz_result_raw_reg_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_22) begin
        _zz_result_raw_reg_6 = {{_zz_result_raw_reg_6_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_22) begin
          _zz_result_raw_reg_6 = {_zz_result_raw_reg_6_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499_22) begin
            _zz_result_raw_reg_6 = {{_zz_result_raw_reg_6_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_22) begin
              _zz_result_raw_reg_6 = {{_zz_result_raw_reg_6_1,5'h0},_zz_result_raw_reg_6_11};
            end else begin
              if(when_Fp16Ops_l501_22) begin
                _zz_result_raw_reg_6 = {{_zz_result_raw_reg_6_1,_zz__zz_result_raw_reg_6},_zz_result_raw_reg_6_11};
              end else begin
                _zz_result_raw_reg_6 = {_zz_result_raw_reg_6_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_22 = ((accum_fp_6[30 : 23] == 8'hff) && (accum_fp_6[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_22 = (accum_fp_6[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_22 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_140));
  assign when_Fp16Ops_l500_22 = ($signed(_zz_when_Fp16Ops_l499_140) == $signed(10'h0));
  assign when_Fp16Ops_l501_22 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_140));
  assign when_MacArrayV2_l311_7 = (lat_mode == MODE_FP16);
  assign _zz_result_raw_reg_7_1 = accum_fp_7[31];
  assign _zz_result_raw_reg_7_2 = {1'b1,accum_fp_7[22 : 0]};
  assign _zz_when_Fp16Ops_l473_23 = ($signed(_zz__zz_when_Fp16Ops_l473_23) - $signed(10'h070));
  assign when_Fp16Ops_l473_23 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_23));
  assign when_Fp16Ops_l461_23 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_23)) && ($signed(_zz_when_Fp16Ops_l473_23) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_23 = (($signed(_zz_when_Fp16Ops_l473_23) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_23)));
  assign _zz_result_raw_reg_7_3 = {8'h0,_zz_result_raw_reg_7_2};
  assign _zz_result_raw_reg_7_4 = (_zz__zz_result_raw_reg_7_4 - 5'h02);
  assign _zz_result_raw_reg_7_5 = (_zz_result_raw_reg_7_3 >>> _zz_result_raw_reg_7_4);
  always @(*) begin
    if(when_Fp16Ops_l461_23) begin
      _zz_result_raw_reg_7_6 = _zz_result_raw_reg_7_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_23) begin
        _zz_result_raw_reg_7_6 = _zz_result_raw_reg_7_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_23) begin
          _zz_result_raw_reg_7_6 = 10'h0;
        end else begin
          _zz_result_raw_reg_7_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_23) begin
      _zz_result_raw_reg_7_7 = _zz_result_raw_reg_7_2[12];
    end else begin
      if(when_Fp16Ops_l467_23) begin
        _zz_result_raw_reg_7_7 = _zz_result_raw_reg_7_5[1];
      end else begin
        if(when_Fp16Ops_l473_23) begin
          _zz_result_raw_reg_7_7 = 1'b0;
        end else begin
          _zz_result_raw_reg_7_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_23) begin
      _zz_result_raw_reg_7_8 = _zz_result_raw_reg_7_2[11];
    end else begin
      if(when_Fp16Ops_l467_23) begin
        _zz_result_raw_reg_7_8 = _zz_result_raw_reg_7_5[0];
      end else begin
        if(when_Fp16Ops_l473_23) begin
          _zz_result_raw_reg_7_8 = 1'b0;
        end else begin
          _zz_result_raw_reg_7_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_23) begin
      _zz_result_raw_reg_7_9 = (|_zz_result_raw_reg_7_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_23) begin
        _zz_result_raw_reg_7_9 = (|(_zz_result_raw_reg_7_3 & _zz__zz_result_raw_reg_7_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_23) begin
          _zz_result_raw_reg_7_9 = 1'b0;
        end else begin
          _zz_result_raw_reg_7_9 = (|_zz_result_raw_reg_7_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_23) begin
      _zz_when_Fp16Ops_l499_141 = _zz_when_Fp16Ops_l473_23;
    end else begin
      if(when_Fp16Ops_l467_23) begin
        _zz_when_Fp16Ops_l499_141 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_23) begin
          _zz_when_Fp16Ops_l499_141 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_141 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_raw_reg_7_10 = (_zz__zz_result_raw_reg_7_10 + _zz__zz_result_raw_reg_7_10_1);
  assign _zz_when_Fp16Ops_l499_142 = _zz_result_raw_reg_7_10[10];
  assign _zz_when_Fp16Ops_l499_143 = ($signed(_zz_when_Fp16Ops_l499_141) + $signed(_zz__zz_when_Fp16Ops_l499_143));
  assign _zz_result_raw_reg_7_11 = (_zz_when_Fp16Ops_l499_142 ? 10'h0 : _zz_result_raw_reg_7_10[9 : 0]);
  assign when_Fp16Ops_l496_23 = ((accum_fp_7[30 : 23] == 8'hff) && (accum_fp_7[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_23) begin
      _zz_result_raw_reg_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_23) begin
        _zz_result_raw_reg_7 = {{_zz_result_raw_reg_7_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_23) begin
          _zz_result_raw_reg_7 = {_zz_result_raw_reg_7_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499_23) begin
            _zz_result_raw_reg_7 = {{_zz_result_raw_reg_7_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_23) begin
              _zz_result_raw_reg_7 = {{_zz_result_raw_reg_7_1,5'h0},_zz_result_raw_reg_7_11};
            end else begin
              if(when_Fp16Ops_l501_23) begin
                _zz_result_raw_reg_7 = {{_zz_result_raw_reg_7_1,_zz__zz_result_raw_reg_7},_zz_result_raw_reg_7_11};
              end else begin
                _zz_result_raw_reg_7 = {_zz_result_raw_reg_7_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_23 = ((accum_fp_7[30 : 23] == 8'hff) && (accum_fp_7[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_23 = (accum_fp_7[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_23 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_143));
  assign when_Fp16Ops_l500_23 = ($signed(_zz_when_Fp16Ops_l499_143) == $signed(10'h0));
  assign when_Fp16Ops_l501_23 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_143));
  assign when_MacArrayV2_l319 = ((lat_mode == MODE_FP16) && (! lat_outmode));
  assign _zz_result_fp16_reg_0_1 = accum_fp_0[31];
  assign _zz_result_fp16_reg_0_2 = {1'b1,accum_fp_0[22 : 0]};
  assign _zz_when_Fp16Ops_l473_24 = ($signed(_zz__zz_when_Fp16Ops_l473_24) - $signed(10'h070));
  assign when_Fp16Ops_l473_24 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_24));
  assign when_Fp16Ops_l461_24 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_24)) && ($signed(_zz_when_Fp16Ops_l473_24) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_24 = (($signed(_zz_when_Fp16Ops_l473_24) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_24)));
  assign _zz_result_fp16_reg_0_3 = {8'h0,_zz_result_fp16_reg_0_2};
  assign _zz_result_fp16_reg_0_4 = (_zz__zz_result_fp16_reg_0_4 - 5'h02);
  assign _zz_result_fp16_reg_0_5 = (_zz_result_fp16_reg_0_3 >>> _zz_result_fp16_reg_0_4);
  always @(*) begin
    if(when_Fp16Ops_l461_24) begin
      _zz_result_fp16_reg_0_6 = _zz_result_fp16_reg_0_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_24) begin
        _zz_result_fp16_reg_0_6 = _zz_result_fp16_reg_0_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_24) begin
          _zz_result_fp16_reg_0_6 = 10'h0;
        end else begin
          _zz_result_fp16_reg_0_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_24) begin
      _zz_result_fp16_reg_0_7 = _zz_result_fp16_reg_0_2[12];
    end else begin
      if(when_Fp16Ops_l467_24) begin
        _zz_result_fp16_reg_0_7 = _zz_result_fp16_reg_0_5[1];
      end else begin
        if(when_Fp16Ops_l473_24) begin
          _zz_result_fp16_reg_0_7 = 1'b0;
        end else begin
          _zz_result_fp16_reg_0_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_24) begin
      _zz_result_fp16_reg_0_8 = _zz_result_fp16_reg_0_2[11];
    end else begin
      if(when_Fp16Ops_l467_24) begin
        _zz_result_fp16_reg_0_8 = _zz_result_fp16_reg_0_5[0];
      end else begin
        if(when_Fp16Ops_l473_24) begin
          _zz_result_fp16_reg_0_8 = 1'b0;
        end else begin
          _zz_result_fp16_reg_0_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_24) begin
      _zz_result_fp16_reg_0_9 = (|_zz_result_fp16_reg_0_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_24) begin
        _zz_result_fp16_reg_0_9 = (|(_zz_result_fp16_reg_0_3 & _zz__zz_result_fp16_reg_0_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_24) begin
          _zz_result_fp16_reg_0_9 = 1'b0;
        end else begin
          _zz_result_fp16_reg_0_9 = (|_zz_result_fp16_reg_0_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_24) begin
      _zz_when_Fp16Ops_l499_144 = _zz_when_Fp16Ops_l473_24;
    end else begin
      if(when_Fp16Ops_l467_24) begin
        _zz_when_Fp16Ops_l499_144 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_24) begin
          _zz_when_Fp16Ops_l499_144 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_144 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_fp16_reg_0_10 = (_zz__zz_result_fp16_reg_0_10 + _zz__zz_result_fp16_reg_0_10_1);
  assign _zz_when_Fp16Ops_l499_145 = _zz_result_fp16_reg_0_10[10];
  assign _zz_when_Fp16Ops_l499_146 = ($signed(_zz_when_Fp16Ops_l499_144) + $signed(_zz__zz_when_Fp16Ops_l499_146));
  assign _zz_result_fp16_reg_0_11 = (_zz_when_Fp16Ops_l499_145 ? 10'h0 : _zz_result_fp16_reg_0_10[9 : 0]);
  assign when_Fp16Ops_l496_24 = ((accum_fp_0[30 : 23] == 8'hff) && (accum_fp_0[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_24) begin
      _zz_result_fp16_reg_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_24) begin
        _zz_result_fp16_reg_0 = {{_zz_result_fp16_reg_0_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_24) begin
          _zz_result_fp16_reg_0 = {_zz_result_fp16_reg_0_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499_24) begin
            _zz_result_fp16_reg_0 = {{_zz_result_fp16_reg_0_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_24) begin
              _zz_result_fp16_reg_0 = {{_zz_result_fp16_reg_0_1,5'h0},_zz_result_fp16_reg_0_11};
            end else begin
              if(when_Fp16Ops_l501_24) begin
                _zz_result_fp16_reg_0 = {{_zz_result_fp16_reg_0_1,_zz__zz_result_fp16_reg_0},_zz_result_fp16_reg_0_11};
              end else begin
                _zz_result_fp16_reg_0 = {_zz_result_fp16_reg_0_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_24 = ((accum_fp_0[30 : 23] == 8'hff) && (accum_fp_0[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_24 = (accum_fp_0[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_24 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_146));
  assign when_Fp16Ops_l500_24 = ($signed(_zz_when_Fp16Ops_l499_146) == $signed(10'h0));
  assign when_Fp16Ops_l501_24 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_146));
  assign _zz_result_fp16_reg_1_1 = accum_fp_1[31];
  assign _zz_result_fp16_reg_1_2 = {1'b1,accum_fp_1[22 : 0]};
  assign _zz_when_Fp16Ops_l473_25 = ($signed(_zz__zz_when_Fp16Ops_l473_25) - $signed(10'h070));
  assign when_Fp16Ops_l473_25 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_25));
  assign when_Fp16Ops_l461_25 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_25)) && ($signed(_zz_when_Fp16Ops_l473_25) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_25 = (($signed(_zz_when_Fp16Ops_l473_25) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_25)));
  assign _zz_result_fp16_reg_1_3 = {8'h0,_zz_result_fp16_reg_1_2};
  assign _zz_result_fp16_reg_1_4 = (_zz__zz_result_fp16_reg_1_4 - 5'h02);
  assign _zz_result_fp16_reg_1_5 = (_zz_result_fp16_reg_1_3 >>> _zz_result_fp16_reg_1_4);
  always @(*) begin
    if(when_Fp16Ops_l461_25) begin
      _zz_result_fp16_reg_1_6 = _zz_result_fp16_reg_1_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_25) begin
        _zz_result_fp16_reg_1_6 = _zz_result_fp16_reg_1_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_25) begin
          _zz_result_fp16_reg_1_6 = 10'h0;
        end else begin
          _zz_result_fp16_reg_1_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_25) begin
      _zz_result_fp16_reg_1_7 = _zz_result_fp16_reg_1_2[12];
    end else begin
      if(when_Fp16Ops_l467_25) begin
        _zz_result_fp16_reg_1_7 = _zz_result_fp16_reg_1_5[1];
      end else begin
        if(when_Fp16Ops_l473_25) begin
          _zz_result_fp16_reg_1_7 = 1'b0;
        end else begin
          _zz_result_fp16_reg_1_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_25) begin
      _zz_result_fp16_reg_1_8 = _zz_result_fp16_reg_1_2[11];
    end else begin
      if(when_Fp16Ops_l467_25) begin
        _zz_result_fp16_reg_1_8 = _zz_result_fp16_reg_1_5[0];
      end else begin
        if(when_Fp16Ops_l473_25) begin
          _zz_result_fp16_reg_1_8 = 1'b0;
        end else begin
          _zz_result_fp16_reg_1_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_25) begin
      _zz_result_fp16_reg_1_9 = (|_zz_result_fp16_reg_1_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_25) begin
        _zz_result_fp16_reg_1_9 = (|(_zz_result_fp16_reg_1_3 & _zz__zz_result_fp16_reg_1_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_25) begin
          _zz_result_fp16_reg_1_9 = 1'b0;
        end else begin
          _zz_result_fp16_reg_1_9 = (|_zz_result_fp16_reg_1_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_25) begin
      _zz_when_Fp16Ops_l499_147 = _zz_when_Fp16Ops_l473_25;
    end else begin
      if(when_Fp16Ops_l467_25) begin
        _zz_when_Fp16Ops_l499_147 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_25) begin
          _zz_when_Fp16Ops_l499_147 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_147 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_fp16_reg_1_10 = (_zz__zz_result_fp16_reg_1_10 + _zz__zz_result_fp16_reg_1_10_1);
  assign _zz_when_Fp16Ops_l499_148 = _zz_result_fp16_reg_1_10[10];
  assign _zz_when_Fp16Ops_l499_149 = ($signed(_zz_when_Fp16Ops_l499_147) + $signed(_zz__zz_when_Fp16Ops_l499_149));
  assign _zz_result_fp16_reg_1_11 = (_zz_when_Fp16Ops_l499_148 ? 10'h0 : _zz_result_fp16_reg_1_10[9 : 0]);
  assign when_Fp16Ops_l496_25 = ((accum_fp_1[30 : 23] == 8'hff) && (accum_fp_1[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_25) begin
      _zz_result_fp16_reg_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_25) begin
        _zz_result_fp16_reg_1 = {{_zz_result_fp16_reg_1_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_25) begin
          _zz_result_fp16_reg_1 = {_zz_result_fp16_reg_1_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499_25) begin
            _zz_result_fp16_reg_1 = {{_zz_result_fp16_reg_1_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_25) begin
              _zz_result_fp16_reg_1 = {{_zz_result_fp16_reg_1_1,5'h0},_zz_result_fp16_reg_1_11};
            end else begin
              if(when_Fp16Ops_l501_25) begin
                _zz_result_fp16_reg_1 = {{_zz_result_fp16_reg_1_1,_zz__zz_result_fp16_reg_1},_zz_result_fp16_reg_1_11};
              end else begin
                _zz_result_fp16_reg_1 = {_zz_result_fp16_reg_1_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_25 = ((accum_fp_1[30 : 23] == 8'hff) && (accum_fp_1[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_25 = (accum_fp_1[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_25 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_149));
  assign when_Fp16Ops_l500_25 = ($signed(_zz_when_Fp16Ops_l499_149) == $signed(10'h0));
  assign when_Fp16Ops_l501_25 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_149));
  assign _zz_result_fp16_reg_2_1 = accum_fp_2[31];
  assign _zz_result_fp16_reg_2_2 = {1'b1,accum_fp_2[22 : 0]};
  assign _zz_when_Fp16Ops_l473_26 = ($signed(_zz__zz_when_Fp16Ops_l473_26) - $signed(10'h070));
  assign when_Fp16Ops_l473_26 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_26));
  assign when_Fp16Ops_l461_26 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_26)) && ($signed(_zz_when_Fp16Ops_l473_26) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_26 = (($signed(_zz_when_Fp16Ops_l473_26) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_26)));
  assign _zz_result_fp16_reg_2_3 = {8'h0,_zz_result_fp16_reg_2_2};
  assign _zz_result_fp16_reg_2_4 = (_zz__zz_result_fp16_reg_2_4 - 5'h02);
  assign _zz_result_fp16_reg_2_5 = (_zz_result_fp16_reg_2_3 >>> _zz_result_fp16_reg_2_4);
  always @(*) begin
    if(when_Fp16Ops_l461_26) begin
      _zz_result_fp16_reg_2_6 = _zz_result_fp16_reg_2_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_26) begin
        _zz_result_fp16_reg_2_6 = _zz_result_fp16_reg_2_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_26) begin
          _zz_result_fp16_reg_2_6 = 10'h0;
        end else begin
          _zz_result_fp16_reg_2_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_26) begin
      _zz_result_fp16_reg_2_7 = _zz_result_fp16_reg_2_2[12];
    end else begin
      if(when_Fp16Ops_l467_26) begin
        _zz_result_fp16_reg_2_7 = _zz_result_fp16_reg_2_5[1];
      end else begin
        if(when_Fp16Ops_l473_26) begin
          _zz_result_fp16_reg_2_7 = 1'b0;
        end else begin
          _zz_result_fp16_reg_2_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_26) begin
      _zz_result_fp16_reg_2_8 = _zz_result_fp16_reg_2_2[11];
    end else begin
      if(when_Fp16Ops_l467_26) begin
        _zz_result_fp16_reg_2_8 = _zz_result_fp16_reg_2_5[0];
      end else begin
        if(when_Fp16Ops_l473_26) begin
          _zz_result_fp16_reg_2_8 = 1'b0;
        end else begin
          _zz_result_fp16_reg_2_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_26) begin
      _zz_result_fp16_reg_2_9 = (|_zz_result_fp16_reg_2_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_26) begin
        _zz_result_fp16_reg_2_9 = (|(_zz_result_fp16_reg_2_3 & _zz__zz_result_fp16_reg_2_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_26) begin
          _zz_result_fp16_reg_2_9 = 1'b0;
        end else begin
          _zz_result_fp16_reg_2_9 = (|_zz_result_fp16_reg_2_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_26) begin
      _zz_when_Fp16Ops_l499_150 = _zz_when_Fp16Ops_l473_26;
    end else begin
      if(when_Fp16Ops_l467_26) begin
        _zz_when_Fp16Ops_l499_150 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_26) begin
          _zz_when_Fp16Ops_l499_150 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_150 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_fp16_reg_2_10 = (_zz__zz_result_fp16_reg_2_10 + _zz__zz_result_fp16_reg_2_10_1);
  assign _zz_when_Fp16Ops_l499_151 = _zz_result_fp16_reg_2_10[10];
  assign _zz_when_Fp16Ops_l499_152 = ($signed(_zz_when_Fp16Ops_l499_150) + $signed(_zz__zz_when_Fp16Ops_l499_152));
  assign _zz_result_fp16_reg_2_11 = (_zz_when_Fp16Ops_l499_151 ? 10'h0 : _zz_result_fp16_reg_2_10[9 : 0]);
  assign when_Fp16Ops_l496_26 = ((accum_fp_2[30 : 23] == 8'hff) && (accum_fp_2[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_26) begin
      _zz_result_fp16_reg_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_26) begin
        _zz_result_fp16_reg_2 = {{_zz_result_fp16_reg_2_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_26) begin
          _zz_result_fp16_reg_2 = {_zz_result_fp16_reg_2_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499_26) begin
            _zz_result_fp16_reg_2 = {{_zz_result_fp16_reg_2_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_26) begin
              _zz_result_fp16_reg_2 = {{_zz_result_fp16_reg_2_1,5'h0},_zz_result_fp16_reg_2_11};
            end else begin
              if(when_Fp16Ops_l501_26) begin
                _zz_result_fp16_reg_2 = {{_zz_result_fp16_reg_2_1,_zz__zz_result_fp16_reg_2},_zz_result_fp16_reg_2_11};
              end else begin
                _zz_result_fp16_reg_2 = {_zz_result_fp16_reg_2_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_26 = ((accum_fp_2[30 : 23] == 8'hff) && (accum_fp_2[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_26 = (accum_fp_2[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_26 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_152));
  assign when_Fp16Ops_l500_26 = ($signed(_zz_when_Fp16Ops_l499_152) == $signed(10'h0));
  assign when_Fp16Ops_l501_26 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_152));
  assign _zz_result_fp16_reg_3_1 = accum_fp_3[31];
  assign _zz_result_fp16_reg_3_2 = {1'b1,accum_fp_3[22 : 0]};
  assign _zz_when_Fp16Ops_l473_27 = ($signed(_zz__zz_when_Fp16Ops_l473_27) - $signed(10'h070));
  assign when_Fp16Ops_l473_27 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_27));
  assign when_Fp16Ops_l461_27 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_27)) && ($signed(_zz_when_Fp16Ops_l473_27) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_27 = (($signed(_zz_when_Fp16Ops_l473_27) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_27)));
  assign _zz_result_fp16_reg_3_3 = {8'h0,_zz_result_fp16_reg_3_2};
  assign _zz_result_fp16_reg_3_4 = (_zz__zz_result_fp16_reg_3_4 - 5'h02);
  assign _zz_result_fp16_reg_3_5 = (_zz_result_fp16_reg_3_3 >>> _zz_result_fp16_reg_3_4);
  always @(*) begin
    if(when_Fp16Ops_l461_27) begin
      _zz_result_fp16_reg_3_6 = _zz_result_fp16_reg_3_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_27) begin
        _zz_result_fp16_reg_3_6 = _zz_result_fp16_reg_3_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_27) begin
          _zz_result_fp16_reg_3_6 = 10'h0;
        end else begin
          _zz_result_fp16_reg_3_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_27) begin
      _zz_result_fp16_reg_3_7 = _zz_result_fp16_reg_3_2[12];
    end else begin
      if(when_Fp16Ops_l467_27) begin
        _zz_result_fp16_reg_3_7 = _zz_result_fp16_reg_3_5[1];
      end else begin
        if(when_Fp16Ops_l473_27) begin
          _zz_result_fp16_reg_3_7 = 1'b0;
        end else begin
          _zz_result_fp16_reg_3_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_27) begin
      _zz_result_fp16_reg_3_8 = _zz_result_fp16_reg_3_2[11];
    end else begin
      if(when_Fp16Ops_l467_27) begin
        _zz_result_fp16_reg_3_8 = _zz_result_fp16_reg_3_5[0];
      end else begin
        if(when_Fp16Ops_l473_27) begin
          _zz_result_fp16_reg_3_8 = 1'b0;
        end else begin
          _zz_result_fp16_reg_3_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_27) begin
      _zz_result_fp16_reg_3_9 = (|_zz_result_fp16_reg_3_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_27) begin
        _zz_result_fp16_reg_3_9 = (|(_zz_result_fp16_reg_3_3 & _zz__zz_result_fp16_reg_3_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_27) begin
          _zz_result_fp16_reg_3_9 = 1'b0;
        end else begin
          _zz_result_fp16_reg_3_9 = (|_zz_result_fp16_reg_3_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_27) begin
      _zz_when_Fp16Ops_l499_153 = _zz_when_Fp16Ops_l473_27;
    end else begin
      if(when_Fp16Ops_l467_27) begin
        _zz_when_Fp16Ops_l499_153 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_27) begin
          _zz_when_Fp16Ops_l499_153 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_153 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_fp16_reg_3_10 = (_zz__zz_result_fp16_reg_3_10 + _zz__zz_result_fp16_reg_3_10_1);
  assign _zz_when_Fp16Ops_l499_154 = _zz_result_fp16_reg_3_10[10];
  assign _zz_when_Fp16Ops_l499_155 = ($signed(_zz_when_Fp16Ops_l499_153) + $signed(_zz__zz_when_Fp16Ops_l499_155));
  assign _zz_result_fp16_reg_3_11 = (_zz_when_Fp16Ops_l499_154 ? 10'h0 : _zz_result_fp16_reg_3_10[9 : 0]);
  assign when_Fp16Ops_l496_27 = ((accum_fp_3[30 : 23] == 8'hff) && (accum_fp_3[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_27) begin
      _zz_result_fp16_reg_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_27) begin
        _zz_result_fp16_reg_3 = {{_zz_result_fp16_reg_3_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_27) begin
          _zz_result_fp16_reg_3 = {_zz_result_fp16_reg_3_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499_27) begin
            _zz_result_fp16_reg_3 = {{_zz_result_fp16_reg_3_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_27) begin
              _zz_result_fp16_reg_3 = {{_zz_result_fp16_reg_3_1,5'h0},_zz_result_fp16_reg_3_11};
            end else begin
              if(when_Fp16Ops_l501_27) begin
                _zz_result_fp16_reg_3 = {{_zz_result_fp16_reg_3_1,_zz__zz_result_fp16_reg_3},_zz_result_fp16_reg_3_11};
              end else begin
                _zz_result_fp16_reg_3 = {_zz_result_fp16_reg_3_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_27 = ((accum_fp_3[30 : 23] == 8'hff) && (accum_fp_3[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_27 = (accum_fp_3[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_27 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_155));
  assign when_Fp16Ops_l500_27 = ($signed(_zz_when_Fp16Ops_l499_155) == $signed(10'h0));
  assign when_Fp16Ops_l501_27 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_155));
  assign _zz_result_fp16_reg_4_1 = accum_fp_4[31];
  assign _zz_result_fp16_reg_4_2 = {1'b1,accum_fp_4[22 : 0]};
  assign _zz_when_Fp16Ops_l473_28 = ($signed(_zz__zz_when_Fp16Ops_l473_28) - $signed(10'h070));
  assign when_Fp16Ops_l473_28 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_28));
  assign when_Fp16Ops_l461_28 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_28)) && ($signed(_zz_when_Fp16Ops_l473_28) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_28 = (($signed(_zz_when_Fp16Ops_l473_28) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_28)));
  assign _zz_result_fp16_reg_4_3 = {8'h0,_zz_result_fp16_reg_4_2};
  assign _zz_result_fp16_reg_4_4 = (_zz__zz_result_fp16_reg_4_4 - 5'h02);
  assign _zz_result_fp16_reg_4_5 = (_zz_result_fp16_reg_4_3 >>> _zz_result_fp16_reg_4_4);
  always @(*) begin
    if(when_Fp16Ops_l461_28) begin
      _zz_result_fp16_reg_4_6 = _zz_result_fp16_reg_4_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_28) begin
        _zz_result_fp16_reg_4_6 = _zz_result_fp16_reg_4_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_28) begin
          _zz_result_fp16_reg_4_6 = 10'h0;
        end else begin
          _zz_result_fp16_reg_4_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_28) begin
      _zz_result_fp16_reg_4_7 = _zz_result_fp16_reg_4_2[12];
    end else begin
      if(when_Fp16Ops_l467_28) begin
        _zz_result_fp16_reg_4_7 = _zz_result_fp16_reg_4_5[1];
      end else begin
        if(when_Fp16Ops_l473_28) begin
          _zz_result_fp16_reg_4_7 = 1'b0;
        end else begin
          _zz_result_fp16_reg_4_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_28) begin
      _zz_result_fp16_reg_4_8 = _zz_result_fp16_reg_4_2[11];
    end else begin
      if(when_Fp16Ops_l467_28) begin
        _zz_result_fp16_reg_4_8 = _zz_result_fp16_reg_4_5[0];
      end else begin
        if(when_Fp16Ops_l473_28) begin
          _zz_result_fp16_reg_4_8 = 1'b0;
        end else begin
          _zz_result_fp16_reg_4_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_28) begin
      _zz_result_fp16_reg_4_9 = (|_zz_result_fp16_reg_4_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_28) begin
        _zz_result_fp16_reg_4_9 = (|(_zz_result_fp16_reg_4_3 & _zz__zz_result_fp16_reg_4_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_28) begin
          _zz_result_fp16_reg_4_9 = 1'b0;
        end else begin
          _zz_result_fp16_reg_4_9 = (|_zz_result_fp16_reg_4_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_28) begin
      _zz_when_Fp16Ops_l499_156 = _zz_when_Fp16Ops_l473_28;
    end else begin
      if(when_Fp16Ops_l467_28) begin
        _zz_when_Fp16Ops_l499_156 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_28) begin
          _zz_when_Fp16Ops_l499_156 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_156 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_fp16_reg_4_10 = (_zz__zz_result_fp16_reg_4_10 + _zz__zz_result_fp16_reg_4_10_1);
  assign _zz_when_Fp16Ops_l499_157 = _zz_result_fp16_reg_4_10[10];
  assign _zz_when_Fp16Ops_l499_158 = ($signed(_zz_when_Fp16Ops_l499_156) + $signed(_zz__zz_when_Fp16Ops_l499_158));
  assign _zz_result_fp16_reg_4_11 = (_zz_when_Fp16Ops_l499_157 ? 10'h0 : _zz_result_fp16_reg_4_10[9 : 0]);
  assign when_Fp16Ops_l496_28 = ((accum_fp_4[30 : 23] == 8'hff) && (accum_fp_4[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_28) begin
      _zz_result_fp16_reg_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_28) begin
        _zz_result_fp16_reg_4 = {{_zz_result_fp16_reg_4_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_28) begin
          _zz_result_fp16_reg_4 = {_zz_result_fp16_reg_4_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499_28) begin
            _zz_result_fp16_reg_4 = {{_zz_result_fp16_reg_4_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_28) begin
              _zz_result_fp16_reg_4 = {{_zz_result_fp16_reg_4_1,5'h0},_zz_result_fp16_reg_4_11};
            end else begin
              if(when_Fp16Ops_l501_28) begin
                _zz_result_fp16_reg_4 = {{_zz_result_fp16_reg_4_1,_zz__zz_result_fp16_reg_4},_zz_result_fp16_reg_4_11};
              end else begin
                _zz_result_fp16_reg_4 = {_zz_result_fp16_reg_4_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_28 = ((accum_fp_4[30 : 23] == 8'hff) && (accum_fp_4[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_28 = (accum_fp_4[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_28 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_158));
  assign when_Fp16Ops_l500_28 = ($signed(_zz_when_Fp16Ops_l499_158) == $signed(10'h0));
  assign when_Fp16Ops_l501_28 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_158));
  assign _zz_result_fp16_reg_5_1 = accum_fp_5[31];
  assign _zz_result_fp16_reg_5_2 = {1'b1,accum_fp_5[22 : 0]};
  assign _zz_when_Fp16Ops_l473_29 = ($signed(_zz__zz_when_Fp16Ops_l473_29) - $signed(10'h070));
  assign when_Fp16Ops_l473_29 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_29));
  assign when_Fp16Ops_l461_29 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_29)) && ($signed(_zz_when_Fp16Ops_l473_29) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_29 = (($signed(_zz_when_Fp16Ops_l473_29) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_29)));
  assign _zz_result_fp16_reg_5_3 = {8'h0,_zz_result_fp16_reg_5_2};
  assign _zz_result_fp16_reg_5_4 = (_zz__zz_result_fp16_reg_5_4 - 5'h02);
  assign _zz_result_fp16_reg_5_5 = (_zz_result_fp16_reg_5_3 >>> _zz_result_fp16_reg_5_4);
  always @(*) begin
    if(when_Fp16Ops_l461_29) begin
      _zz_result_fp16_reg_5_6 = _zz_result_fp16_reg_5_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_29) begin
        _zz_result_fp16_reg_5_6 = _zz_result_fp16_reg_5_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_29) begin
          _zz_result_fp16_reg_5_6 = 10'h0;
        end else begin
          _zz_result_fp16_reg_5_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_29) begin
      _zz_result_fp16_reg_5_7 = _zz_result_fp16_reg_5_2[12];
    end else begin
      if(when_Fp16Ops_l467_29) begin
        _zz_result_fp16_reg_5_7 = _zz_result_fp16_reg_5_5[1];
      end else begin
        if(when_Fp16Ops_l473_29) begin
          _zz_result_fp16_reg_5_7 = 1'b0;
        end else begin
          _zz_result_fp16_reg_5_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_29) begin
      _zz_result_fp16_reg_5_8 = _zz_result_fp16_reg_5_2[11];
    end else begin
      if(when_Fp16Ops_l467_29) begin
        _zz_result_fp16_reg_5_8 = _zz_result_fp16_reg_5_5[0];
      end else begin
        if(when_Fp16Ops_l473_29) begin
          _zz_result_fp16_reg_5_8 = 1'b0;
        end else begin
          _zz_result_fp16_reg_5_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_29) begin
      _zz_result_fp16_reg_5_9 = (|_zz_result_fp16_reg_5_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_29) begin
        _zz_result_fp16_reg_5_9 = (|(_zz_result_fp16_reg_5_3 & _zz__zz_result_fp16_reg_5_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_29) begin
          _zz_result_fp16_reg_5_9 = 1'b0;
        end else begin
          _zz_result_fp16_reg_5_9 = (|_zz_result_fp16_reg_5_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_29) begin
      _zz_when_Fp16Ops_l499_159 = _zz_when_Fp16Ops_l473_29;
    end else begin
      if(when_Fp16Ops_l467_29) begin
        _zz_when_Fp16Ops_l499_159 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_29) begin
          _zz_when_Fp16Ops_l499_159 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_159 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_fp16_reg_5_10 = (_zz__zz_result_fp16_reg_5_10 + _zz__zz_result_fp16_reg_5_10_1);
  assign _zz_when_Fp16Ops_l499_160 = _zz_result_fp16_reg_5_10[10];
  assign _zz_when_Fp16Ops_l499_161 = ($signed(_zz_when_Fp16Ops_l499_159) + $signed(_zz__zz_when_Fp16Ops_l499_161));
  assign _zz_result_fp16_reg_5_11 = (_zz_when_Fp16Ops_l499_160 ? 10'h0 : _zz_result_fp16_reg_5_10[9 : 0]);
  assign when_Fp16Ops_l496_29 = ((accum_fp_5[30 : 23] == 8'hff) && (accum_fp_5[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_29) begin
      _zz_result_fp16_reg_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_29) begin
        _zz_result_fp16_reg_5 = {{_zz_result_fp16_reg_5_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_29) begin
          _zz_result_fp16_reg_5 = {_zz_result_fp16_reg_5_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499_29) begin
            _zz_result_fp16_reg_5 = {{_zz_result_fp16_reg_5_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_29) begin
              _zz_result_fp16_reg_5 = {{_zz_result_fp16_reg_5_1,5'h0},_zz_result_fp16_reg_5_11};
            end else begin
              if(when_Fp16Ops_l501_29) begin
                _zz_result_fp16_reg_5 = {{_zz_result_fp16_reg_5_1,_zz__zz_result_fp16_reg_5},_zz_result_fp16_reg_5_11};
              end else begin
                _zz_result_fp16_reg_5 = {_zz_result_fp16_reg_5_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_29 = ((accum_fp_5[30 : 23] == 8'hff) && (accum_fp_5[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_29 = (accum_fp_5[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_29 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_161));
  assign when_Fp16Ops_l500_29 = ($signed(_zz_when_Fp16Ops_l499_161) == $signed(10'h0));
  assign when_Fp16Ops_l501_29 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_161));
  assign _zz_result_fp16_reg_6_1 = accum_fp_6[31];
  assign _zz_result_fp16_reg_6_2 = {1'b1,accum_fp_6[22 : 0]};
  assign _zz_when_Fp16Ops_l473_30 = ($signed(_zz__zz_when_Fp16Ops_l473_30) - $signed(10'h070));
  assign when_Fp16Ops_l473_30 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_30));
  assign when_Fp16Ops_l461_30 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_30)) && ($signed(_zz_when_Fp16Ops_l473_30) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_30 = (($signed(_zz_when_Fp16Ops_l473_30) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_30)));
  assign _zz_result_fp16_reg_6_3 = {8'h0,_zz_result_fp16_reg_6_2};
  assign _zz_result_fp16_reg_6_4 = (_zz__zz_result_fp16_reg_6_4 - 5'h02);
  assign _zz_result_fp16_reg_6_5 = (_zz_result_fp16_reg_6_3 >>> _zz_result_fp16_reg_6_4);
  always @(*) begin
    if(when_Fp16Ops_l461_30) begin
      _zz_result_fp16_reg_6_6 = _zz_result_fp16_reg_6_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_30) begin
        _zz_result_fp16_reg_6_6 = _zz_result_fp16_reg_6_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_30) begin
          _zz_result_fp16_reg_6_6 = 10'h0;
        end else begin
          _zz_result_fp16_reg_6_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_30) begin
      _zz_result_fp16_reg_6_7 = _zz_result_fp16_reg_6_2[12];
    end else begin
      if(when_Fp16Ops_l467_30) begin
        _zz_result_fp16_reg_6_7 = _zz_result_fp16_reg_6_5[1];
      end else begin
        if(when_Fp16Ops_l473_30) begin
          _zz_result_fp16_reg_6_7 = 1'b0;
        end else begin
          _zz_result_fp16_reg_6_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_30) begin
      _zz_result_fp16_reg_6_8 = _zz_result_fp16_reg_6_2[11];
    end else begin
      if(when_Fp16Ops_l467_30) begin
        _zz_result_fp16_reg_6_8 = _zz_result_fp16_reg_6_5[0];
      end else begin
        if(when_Fp16Ops_l473_30) begin
          _zz_result_fp16_reg_6_8 = 1'b0;
        end else begin
          _zz_result_fp16_reg_6_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_30) begin
      _zz_result_fp16_reg_6_9 = (|_zz_result_fp16_reg_6_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_30) begin
        _zz_result_fp16_reg_6_9 = (|(_zz_result_fp16_reg_6_3 & _zz__zz_result_fp16_reg_6_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_30) begin
          _zz_result_fp16_reg_6_9 = 1'b0;
        end else begin
          _zz_result_fp16_reg_6_9 = (|_zz_result_fp16_reg_6_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_30) begin
      _zz_when_Fp16Ops_l499_162 = _zz_when_Fp16Ops_l473_30;
    end else begin
      if(when_Fp16Ops_l467_30) begin
        _zz_when_Fp16Ops_l499_162 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_30) begin
          _zz_when_Fp16Ops_l499_162 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_162 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_fp16_reg_6_10 = (_zz__zz_result_fp16_reg_6_10 + _zz__zz_result_fp16_reg_6_10_1);
  assign _zz_when_Fp16Ops_l499_163 = _zz_result_fp16_reg_6_10[10];
  assign _zz_when_Fp16Ops_l499_164 = ($signed(_zz_when_Fp16Ops_l499_162) + $signed(_zz__zz_when_Fp16Ops_l499_164));
  assign _zz_result_fp16_reg_6_11 = (_zz_when_Fp16Ops_l499_163 ? 10'h0 : _zz_result_fp16_reg_6_10[9 : 0]);
  assign when_Fp16Ops_l496_30 = ((accum_fp_6[30 : 23] == 8'hff) && (accum_fp_6[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_30) begin
      _zz_result_fp16_reg_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_30) begin
        _zz_result_fp16_reg_6 = {{_zz_result_fp16_reg_6_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_30) begin
          _zz_result_fp16_reg_6 = {_zz_result_fp16_reg_6_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499_30) begin
            _zz_result_fp16_reg_6 = {{_zz_result_fp16_reg_6_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_30) begin
              _zz_result_fp16_reg_6 = {{_zz_result_fp16_reg_6_1,5'h0},_zz_result_fp16_reg_6_11};
            end else begin
              if(when_Fp16Ops_l501_30) begin
                _zz_result_fp16_reg_6 = {{_zz_result_fp16_reg_6_1,_zz__zz_result_fp16_reg_6},_zz_result_fp16_reg_6_11};
              end else begin
                _zz_result_fp16_reg_6 = {_zz_result_fp16_reg_6_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_30 = ((accum_fp_6[30 : 23] == 8'hff) && (accum_fp_6[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_30 = (accum_fp_6[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_30 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_164));
  assign when_Fp16Ops_l500_30 = ($signed(_zz_when_Fp16Ops_l499_164) == $signed(10'h0));
  assign when_Fp16Ops_l501_30 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_164));
  assign _zz_result_fp16_reg_7_1 = accum_fp_7[31];
  assign _zz_result_fp16_reg_7_2 = {1'b1,accum_fp_7[22 : 0]};
  assign _zz_when_Fp16Ops_l473_31 = ($signed(_zz__zz_when_Fp16Ops_l473_31) - $signed(10'h070));
  assign when_Fp16Ops_l473_31 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_31));
  assign when_Fp16Ops_l461_31 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_31)) && ($signed(_zz_when_Fp16Ops_l473_31) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_31 = (($signed(_zz_when_Fp16Ops_l473_31) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_31)));
  assign _zz_result_fp16_reg_7_3 = {8'h0,_zz_result_fp16_reg_7_2};
  assign _zz_result_fp16_reg_7_4 = (_zz__zz_result_fp16_reg_7_4 - 5'h02);
  assign _zz_result_fp16_reg_7_5 = (_zz_result_fp16_reg_7_3 >>> _zz_result_fp16_reg_7_4);
  always @(*) begin
    if(when_Fp16Ops_l461_31) begin
      _zz_result_fp16_reg_7_6 = _zz_result_fp16_reg_7_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_31) begin
        _zz_result_fp16_reg_7_6 = _zz_result_fp16_reg_7_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_31) begin
          _zz_result_fp16_reg_7_6 = 10'h0;
        end else begin
          _zz_result_fp16_reg_7_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_31) begin
      _zz_result_fp16_reg_7_7 = _zz_result_fp16_reg_7_2[12];
    end else begin
      if(when_Fp16Ops_l467_31) begin
        _zz_result_fp16_reg_7_7 = _zz_result_fp16_reg_7_5[1];
      end else begin
        if(when_Fp16Ops_l473_31) begin
          _zz_result_fp16_reg_7_7 = 1'b0;
        end else begin
          _zz_result_fp16_reg_7_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_31) begin
      _zz_result_fp16_reg_7_8 = _zz_result_fp16_reg_7_2[11];
    end else begin
      if(when_Fp16Ops_l467_31) begin
        _zz_result_fp16_reg_7_8 = _zz_result_fp16_reg_7_5[0];
      end else begin
        if(when_Fp16Ops_l473_31) begin
          _zz_result_fp16_reg_7_8 = 1'b0;
        end else begin
          _zz_result_fp16_reg_7_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_31) begin
      _zz_result_fp16_reg_7_9 = (|_zz_result_fp16_reg_7_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_31) begin
        _zz_result_fp16_reg_7_9 = (|(_zz_result_fp16_reg_7_3 & _zz__zz_result_fp16_reg_7_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_31) begin
          _zz_result_fp16_reg_7_9 = 1'b0;
        end else begin
          _zz_result_fp16_reg_7_9 = (|_zz_result_fp16_reg_7_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_31) begin
      _zz_when_Fp16Ops_l499_165 = _zz_when_Fp16Ops_l473_31;
    end else begin
      if(when_Fp16Ops_l467_31) begin
        _zz_when_Fp16Ops_l499_165 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_31) begin
          _zz_when_Fp16Ops_l499_165 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499_165 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_fp16_reg_7_10 = (_zz__zz_result_fp16_reg_7_10 + _zz__zz_result_fp16_reg_7_10_1);
  assign _zz_when_Fp16Ops_l499_166 = _zz_result_fp16_reg_7_10[10];
  assign _zz_when_Fp16Ops_l499_167 = ($signed(_zz_when_Fp16Ops_l499_165) + $signed(_zz__zz_when_Fp16Ops_l499_167));
  assign _zz_result_fp16_reg_7_11 = (_zz_when_Fp16Ops_l499_166 ? 10'h0 : _zz_result_fp16_reg_7_10[9 : 0]);
  assign when_Fp16Ops_l496_31 = ((accum_fp_7[30 : 23] == 8'hff) && (accum_fp_7[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_31) begin
      _zz_result_fp16_reg_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_31) begin
        _zz_result_fp16_reg_7 = {{_zz_result_fp16_reg_7_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_31) begin
          _zz_result_fp16_reg_7 = {_zz_result_fp16_reg_7_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499_31) begin
            _zz_result_fp16_reg_7 = {{_zz_result_fp16_reg_7_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_31) begin
              _zz_result_fp16_reg_7 = {{_zz_result_fp16_reg_7_1,5'h0},_zz_result_fp16_reg_7_11};
            end else begin
              if(when_Fp16Ops_l501_31) begin
                _zz_result_fp16_reg_7 = {{_zz_result_fp16_reg_7_1,_zz__zz_result_fp16_reg_7},_zz_result_fp16_reg_7_11};
              end else begin
                _zz_result_fp16_reg_7 = {_zz_result_fp16_reg_7_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_31 = ((accum_fp_7[30 : 23] == 8'hff) && (accum_fp_7[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_31 = (accum_fp_7[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_31 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_167));
  assign when_Fp16Ops_l500_31 = ($signed(_zz_when_Fp16Ops_l499_167) == $signed(10'h0));
  assign when_Fp16Ops_l501_31 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_167));
  assign io_done = done_reg;
  assign io_busy = busy_reg;
  assign io_result_raw = {{{{{{{result_raw_reg_7,result_raw_reg_6},result_raw_reg_5},result_raw_reg_4},result_raw_reg_3},result_raw_reg_2},result_raw_reg_1},result_raw_reg_0};
  assign io_result_fp16 = {{{{{{{result_fp16_reg_7,result_fp16_reg_6},result_fp16_reg_5},result_fp16_reg_4},result_fp16_reg_3},result_fp16_reg_2},result_fp16_reg_1},result_fp16_reg_0};
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      state_1 <= State_IDLE;
      lat_mode <= 2'b00;
      lat_accum <= 1'b0;
      lat_outmode <= 1'b0;
      rowCnt <= 3'b000;
      colCnt <= 3'b000;
      kRemain <= 14'h0;
      pe_weight_int_0_0 <= 8'h0;
      pe_weight_int_0_1 <= 8'h0;
      pe_weight_int_0_2 <= 8'h0;
      pe_weight_int_0_3 <= 8'h0;
      pe_weight_int_0_4 <= 8'h0;
      pe_weight_int_0_5 <= 8'h0;
      pe_weight_int_0_6 <= 8'h0;
      pe_weight_int_0_7 <= 8'h0;
      pe_weight_int_1_0 <= 8'h0;
      pe_weight_int_1_1 <= 8'h0;
      pe_weight_int_1_2 <= 8'h0;
      pe_weight_int_1_3 <= 8'h0;
      pe_weight_int_1_4 <= 8'h0;
      pe_weight_int_1_5 <= 8'h0;
      pe_weight_int_1_6 <= 8'h0;
      pe_weight_int_1_7 <= 8'h0;
      pe_weight_int_2_0 <= 8'h0;
      pe_weight_int_2_1 <= 8'h0;
      pe_weight_int_2_2 <= 8'h0;
      pe_weight_int_2_3 <= 8'h0;
      pe_weight_int_2_4 <= 8'h0;
      pe_weight_int_2_5 <= 8'h0;
      pe_weight_int_2_6 <= 8'h0;
      pe_weight_int_2_7 <= 8'h0;
      pe_weight_int_3_0 <= 8'h0;
      pe_weight_int_3_1 <= 8'h0;
      pe_weight_int_3_2 <= 8'h0;
      pe_weight_int_3_3 <= 8'h0;
      pe_weight_int_3_4 <= 8'h0;
      pe_weight_int_3_5 <= 8'h0;
      pe_weight_int_3_6 <= 8'h0;
      pe_weight_int_3_7 <= 8'h0;
      pe_weight_int_4_0 <= 8'h0;
      pe_weight_int_4_1 <= 8'h0;
      pe_weight_int_4_2 <= 8'h0;
      pe_weight_int_4_3 <= 8'h0;
      pe_weight_int_4_4 <= 8'h0;
      pe_weight_int_4_5 <= 8'h0;
      pe_weight_int_4_6 <= 8'h0;
      pe_weight_int_4_7 <= 8'h0;
      pe_weight_int_5_0 <= 8'h0;
      pe_weight_int_5_1 <= 8'h0;
      pe_weight_int_5_2 <= 8'h0;
      pe_weight_int_5_3 <= 8'h0;
      pe_weight_int_5_4 <= 8'h0;
      pe_weight_int_5_5 <= 8'h0;
      pe_weight_int_5_6 <= 8'h0;
      pe_weight_int_5_7 <= 8'h0;
      pe_weight_int_6_0 <= 8'h0;
      pe_weight_int_6_1 <= 8'h0;
      pe_weight_int_6_2 <= 8'h0;
      pe_weight_int_6_3 <= 8'h0;
      pe_weight_int_6_4 <= 8'h0;
      pe_weight_int_6_5 <= 8'h0;
      pe_weight_int_6_6 <= 8'h0;
      pe_weight_int_6_7 <= 8'h0;
      pe_weight_int_7_0 <= 8'h0;
      pe_weight_int_7_1 <= 8'h0;
      pe_weight_int_7_2 <= 8'h0;
      pe_weight_int_7_3 <= 8'h0;
      pe_weight_int_7_4 <= 8'h0;
      pe_weight_int_7_5 <= 8'h0;
      pe_weight_int_7_6 <= 8'h0;
      pe_weight_int_7_7 <= 8'h0;
      pe_weight_fp_0_0 <= 16'h0;
      pe_weight_fp_0_1 <= 16'h0;
      pe_weight_fp_0_2 <= 16'h0;
      pe_weight_fp_0_3 <= 16'h0;
      pe_weight_fp_0_4 <= 16'h0;
      pe_weight_fp_0_5 <= 16'h0;
      pe_weight_fp_0_6 <= 16'h0;
      pe_weight_fp_0_7 <= 16'h0;
      pe_weight_fp_1_0 <= 16'h0;
      pe_weight_fp_1_1 <= 16'h0;
      pe_weight_fp_1_2 <= 16'h0;
      pe_weight_fp_1_3 <= 16'h0;
      pe_weight_fp_1_4 <= 16'h0;
      pe_weight_fp_1_5 <= 16'h0;
      pe_weight_fp_1_6 <= 16'h0;
      pe_weight_fp_1_7 <= 16'h0;
      pe_weight_fp_2_0 <= 16'h0;
      pe_weight_fp_2_1 <= 16'h0;
      pe_weight_fp_2_2 <= 16'h0;
      pe_weight_fp_2_3 <= 16'h0;
      pe_weight_fp_2_4 <= 16'h0;
      pe_weight_fp_2_5 <= 16'h0;
      pe_weight_fp_2_6 <= 16'h0;
      pe_weight_fp_2_7 <= 16'h0;
      pe_weight_fp_3_0 <= 16'h0;
      pe_weight_fp_3_1 <= 16'h0;
      pe_weight_fp_3_2 <= 16'h0;
      pe_weight_fp_3_3 <= 16'h0;
      pe_weight_fp_3_4 <= 16'h0;
      pe_weight_fp_3_5 <= 16'h0;
      pe_weight_fp_3_6 <= 16'h0;
      pe_weight_fp_3_7 <= 16'h0;
      pe_weight_fp_4_0 <= 16'h0;
      pe_weight_fp_4_1 <= 16'h0;
      pe_weight_fp_4_2 <= 16'h0;
      pe_weight_fp_4_3 <= 16'h0;
      pe_weight_fp_4_4 <= 16'h0;
      pe_weight_fp_4_5 <= 16'h0;
      pe_weight_fp_4_6 <= 16'h0;
      pe_weight_fp_4_7 <= 16'h0;
      pe_weight_fp_5_0 <= 16'h0;
      pe_weight_fp_5_1 <= 16'h0;
      pe_weight_fp_5_2 <= 16'h0;
      pe_weight_fp_5_3 <= 16'h0;
      pe_weight_fp_5_4 <= 16'h0;
      pe_weight_fp_5_5 <= 16'h0;
      pe_weight_fp_5_6 <= 16'h0;
      pe_weight_fp_5_7 <= 16'h0;
      pe_weight_fp_6_0 <= 16'h0;
      pe_weight_fp_6_1 <= 16'h0;
      pe_weight_fp_6_2 <= 16'h0;
      pe_weight_fp_6_3 <= 16'h0;
      pe_weight_fp_6_4 <= 16'h0;
      pe_weight_fp_6_5 <= 16'h0;
      pe_weight_fp_6_6 <= 16'h0;
      pe_weight_fp_6_7 <= 16'h0;
      pe_weight_fp_7_0 <= 16'h0;
      pe_weight_fp_7_1 <= 16'h0;
      pe_weight_fp_7_2 <= 16'h0;
      pe_weight_fp_7_3 <= 16'h0;
      pe_weight_fp_7_4 <= 16'h0;
      pe_weight_fp_7_5 <= 16'h0;
      pe_weight_fp_7_6 <= 16'h0;
      pe_weight_fp_7_7 <= 16'h0;
      shadow_weight_int_0_0 <= 8'h0;
      shadow_weight_int_0_1 <= 8'h0;
      shadow_weight_int_0_2 <= 8'h0;
      shadow_weight_int_0_3 <= 8'h0;
      shadow_weight_int_0_4 <= 8'h0;
      shadow_weight_int_0_5 <= 8'h0;
      shadow_weight_int_0_6 <= 8'h0;
      shadow_weight_int_0_7 <= 8'h0;
      shadow_weight_int_1_0 <= 8'h0;
      shadow_weight_int_1_1 <= 8'h0;
      shadow_weight_int_1_2 <= 8'h0;
      shadow_weight_int_1_3 <= 8'h0;
      shadow_weight_int_1_4 <= 8'h0;
      shadow_weight_int_1_5 <= 8'h0;
      shadow_weight_int_1_6 <= 8'h0;
      shadow_weight_int_1_7 <= 8'h0;
      shadow_weight_int_2_0 <= 8'h0;
      shadow_weight_int_2_1 <= 8'h0;
      shadow_weight_int_2_2 <= 8'h0;
      shadow_weight_int_2_3 <= 8'h0;
      shadow_weight_int_2_4 <= 8'h0;
      shadow_weight_int_2_5 <= 8'h0;
      shadow_weight_int_2_6 <= 8'h0;
      shadow_weight_int_2_7 <= 8'h0;
      shadow_weight_int_3_0 <= 8'h0;
      shadow_weight_int_3_1 <= 8'h0;
      shadow_weight_int_3_2 <= 8'h0;
      shadow_weight_int_3_3 <= 8'h0;
      shadow_weight_int_3_4 <= 8'h0;
      shadow_weight_int_3_5 <= 8'h0;
      shadow_weight_int_3_6 <= 8'h0;
      shadow_weight_int_3_7 <= 8'h0;
      shadow_weight_int_4_0 <= 8'h0;
      shadow_weight_int_4_1 <= 8'h0;
      shadow_weight_int_4_2 <= 8'h0;
      shadow_weight_int_4_3 <= 8'h0;
      shadow_weight_int_4_4 <= 8'h0;
      shadow_weight_int_4_5 <= 8'h0;
      shadow_weight_int_4_6 <= 8'h0;
      shadow_weight_int_4_7 <= 8'h0;
      shadow_weight_int_5_0 <= 8'h0;
      shadow_weight_int_5_1 <= 8'h0;
      shadow_weight_int_5_2 <= 8'h0;
      shadow_weight_int_5_3 <= 8'h0;
      shadow_weight_int_5_4 <= 8'h0;
      shadow_weight_int_5_5 <= 8'h0;
      shadow_weight_int_5_6 <= 8'h0;
      shadow_weight_int_5_7 <= 8'h0;
      shadow_weight_int_6_0 <= 8'h0;
      shadow_weight_int_6_1 <= 8'h0;
      shadow_weight_int_6_2 <= 8'h0;
      shadow_weight_int_6_3 <= 8'h0;
      shadow_weight_int_6_4 <= 8'h0;
      shadow_weight_int_6_5 <= 8'h0;
      shadow_weight_int_6_6 <= 8'h0;
      shadow_weight_int_6_7 <= 8'h0;
      shadow_weight_int_7_0 <= 8'h0;
      shadow_weight_int_7_1 <= 8'h0;
      shadow_weight_int_7_2 <= 8'h0;
      shadow_weight_int_7_3 <= 8'h0;
      shadow_weight_int_7_4 <= 8'h0;
      shadow_weight_int_7_5 <= 8'h0;
      shadow_weight_int_7_6 <= 8'h0;
      shadow_weight_int_7_7 <= 8'h0;
      shadow_weight_fp_0_0 <= 16'h0;
      shadow_weight_fp_0_1 <= 16'h0;
      shadow_weight_fp_0_2 <= 16'h0;
      shadow_weight_fp_0_3 <= 16'h0;
      shadow_weight_fp_0_4 <= 16'h0;
      shadow_weight_fp_0_5 <= 16'h0;
      shadow_weight_fp_0_6 <= 16'h0;
      shadow_weight_fp_0_7 <= 16'h0;
      shadow_weight_fp_1_0 <= 16'h0;
      shadow_weight_fp_1_1 <= 16'h0;
      shadow_weight_fp_1_2 <= 16'h0;
      shadow_weight_fp_1_3 <= 16'h0;
      shadow_weight_fp_1_4 <= 16'h0;
      shadow_weight_fp_1_5 <= 16'h0;
      shadow_weight_fp_1_6 <= 16'h0;
      shadow_weight_fp_1_7 <= 16'h0;
      shadow_weight_fp_2_0 <= 16'h0;
      shadow_weight_fp_2_1 <= 16'h0;
      shadow_weight_fp_2_2 <= 16'h0;
      shadow_weight_fp_2_3 <= 16'h0;
      shadow_weight_fp_2_4 <= 16'h0;
      shadow_weight_fp_2_5 <= 16'h0;
      shadow_weight_fp_2_6 <= 16'h0;
      shadow_weight_fp_2_7 <= 16'h0;
      shadow_weight_fp_3_0 <= 16'h0;
      shadow_weight_fp_3_1 <= 16'h0;
      shadow_weight_fp_3_2 <= 16'h0;
      shadow_weight_fp_3_3 <= 16'h0;
      shadow_weight_fp_3_4 <= 16'h0;
      shadow_weight_fp_3_5 <= 16'h0;
      shadow_weight_fp_3_6 <= 16'h0;
      shadow_weight_fp_3_7 <= 16'h0;
      shadow_weight_fp_4_0 <= 16'h0;
      shadow_weight_fp_4_1 <= 16'h0;
      shadow_weight_fp_4_2 <= 16'h0;
      shadow_weight_fp_4_3 <= 16'h0;
      shadow_weight_fp_4_4 <= 16'h0;
      shadow_weight_fp_4_5 <= 16'h0;
      shadow_weight_fp_4_6 <= 16'h0;
      shadow_weight_fp_4_7 <= 16'h0;
      shadow_weight_fp_5_0 <= 16'h0;
      shadow_weight_fp_5_1 <= 16'h0;
      shadow_weight_fp_5_2 <= 16'h0;
      shadow_weight_fp_5_3 <= 16'h0;
      shadow_weight_fp_5_4 <= 16'h0;
      shadow_weight_fp_5_5 <= 16'h0;
      shadow_weight_fp_5_6 <= 16'h0;
      shadow_weight_fp_5_7 <= 16'h0;
      shadow_weight_fp_6_0 <= 16'h0;
      shadow_weight_fp_6_1 <= 16'h0;
      shadow_weight_fp_6_2 <= 16'h0;
      shadow_weight_fp_6_3 <= 16'h0;
      shadow_weight_fp_6_4 <= 16'h0;
      shadow_weight_fp_6_5 <= 16'h0;
      shadow_weight_fp_6_6 <= 16'h0;
      shadow_weight_fp_6_7 <= 16'h0;
      shadow_weight_fp_7_0 <= 16'h0;
      shadow_weight_fp_7_1 <= 16'h0;
      shadow_weight_fp_7_2 <= 16'h0;
      shadow_weight_fp_7_3 <= 16'h0;
      shadow_weight_fp_7_4 <= 16'h0;
      shadow_weight_fp_7_5 <= 16'h0;
      shadow_weight_fp_7_6 <= 16'h0;
      shadow_weight_fp_7_7 <= 16'h0;
      activeBuf <= 1'b0;
      accum_int_0 <= 32'h0;
      accum_int_1 <= 32'h0;
      accum_int_2 <= 32'h0;
      accum_int_3 <= 32'h0;
      accum_int_4 <= 32'h0;
      accum_int_5 <= 32'h0;
      accum_int_6 <= 32'h0;
      accum_int_7 <= 32'h0;
      accum_fp_0 <= 32'h0;
      accum_fp_1 <= 32'h0;
      accum_fp_2 <= 32'h0;
      accum_fp_3 <= 32'h0;
      accum_fp_4 <= 32'h0;
      accum_fp_5 <= 32'h0;
      accum_fp_6 <= 32'h0;
      accum_fp_7 <= 32'h0;
      scale_regs_0 <= 16'h0;
      scale_regs_1 <= 16'h0;
      scale_regs_2 <= 16'h0;
      scale_regs_3 <= 16'h0;
      scale_regs_4 <= 16'h0;
      scale_regs_5 <= 16'h0;
      scale_regs_6 <= 16'h0;
      scale_regs_7 <= 16'h0;
      result_raw_reg_0 <= 32'h0;
      result_raw_reg_1 <= 32'h0;
      result_raw_reg_2 <= 32'h0;
      result_raw_reg_3 <= 32'h0;
      result_raw_reg_4 <= 32'h0;
      result_raw_reg_5 <= 32'h0;
      result_raw_reg_6 <= 32'h0;
      result_raw_reg_7 <= 32'h0;
      result_fp16_reg_0 <= 16'h0;
      result_fp16_reg_1 <= 16'h0;
      result_fp16_reg_2 <= 16'h0;
      result_fp16_reg_3 <= 16'h0;
      result_fp16_reg_4 <= 16'h0;
      result_fp16_reg_5 <= 16'h0;
      result_fp16_reg_6 <= 16'h0;
      result_fp16_reg_7 <= 16'h0;
      done_reg <= 1'b0;
      busy_reg <= 1'b0;
    end else begin
      if(io_scale_load) begin
        scale_regs_0 <= io_scale_data[15 : 0];
        scale_regs_1 <= io_scale_data[31 : 16];
        scale_regs_2 <= io_scale_data[47 : 32];
        scale_regs_3 <= io_scale_data[63 : 48];
        scale_regs_4 <= io_scale_data[79 : 64];
        scale_regs_5 <= io_scale_data[95 : 80];
        scale_regs_6 <= io_scale_data[111 : 96];
        scale_regs_7 <= io_scale_data[127 : 112];
      end
      done_reg <= 1'b0;
      case(state_1)
        State_IDLE : begin
          busy_reg <= 1'b0;
          if(io_start) begin
            lat_mode <= io_mode;
            lat_accum <= io_accum;
            lat_outmode <= io_output_mode;
            kRemain <= io_kCount;
            if(when_MacArrayV2_l191) begin
              accum_int_0 <= 32'h0;
              accum_fp_0 <= 32'h0;
              accum_int_1 <= 32'h0;
              accum_fp_1 <= 32'h0;
              accum_int_2 <= 32'h0;
              accum_fp_2 <= 32'h0;
              accum_int_3 <= 32'h0;
              accum_fp_3 <= 32'h0;
              accum_int_4 <= 32'h0;
              accum_fp_4 <= 32'h0;
              accum_int_5 <= 32'h0;
              accum_fp_5 <= 32'h0;
              accum_int_6 <= 32'h0;
              accum_fp_6 <= 32'h0;
              accum_int_7 <= 32'h0;
              accum_fp_7 <= 32'h0;
            end
            rowCnt <= 3'b000;
            state_1 <= State_LOAD_WEIGHT;
            busy_reg <= 1'b1;
          end
        end
        State_LOAD_WEIGHT : begin
          busy_reg <= 1'b1;
          if(when_MacArrayV2_l210) begin
            if(when_MacArrayV2_l212) begin
              if(_zz_2) begin
                shadow_weight_fp_0_0 <= _zz_pe_weight_fp_0_0;
              end
              if(_zz_3) begin
                shadow_weight_fp_1_0 <= _zz_pe_weight_fp_0_0;
              end
              if(_zz_4) begin
                shadow_weight_fp_2_0 <= _zz_pe_weight_fp_0_0;
              end
              if(_zz_5) begin
                shadow_weight_fp_3_0 <= _zz_pe_weight_fp_0_0;
              end
              if(_zz_6) begin
                shadow_weight_fp_4_0 <= _zz_pe_weight_fp_0_0;
              end
              if(_zz_7) begin
                shadow_weight_fp_5_0 <= _zz_pe_weight_fp_0_0;
              end
              if(_zz_8) begin
                shadow_weight_fp_6_0 <= _zz_pe_weight_fp_0_0;
              end
              if(_zz_9) begin
                shadow_weight_fp_7_0 <= _zz_pe_weight_fp_0_0;
              end
            end else begin
              if(_zz_11) begin
                pe_weight_fp_0_0 <= _zz_pe_weight_fp_0_0;
              end
              if(_zz_12) begin
                pe_weight_fp_1_0 <= _zz_pe_weight_fp_0_0;
              end
              if(_zz_13) begin
                pe_weight_fp_2_0 <= _zz_pe_weight_fp_0_0;
              end
              if(_zz_14) begin
                pe_weight_fp_3_0 <= _zz_pe_weight_fp_0_0;
              end
              if(_zz_15) begin
                pe_weight_fp_4_0 <= _zz_pe_weight_fp_0_0;
              end
              if(_zz_16) begin
                pe_weight_fp_5_0 <= _zz_pe_weight_fp_0_0;
              end
              if(_zz_17) begin
                pe_weight_fp_6_0 <= _zz_pe_weight_fp_0_0;
              end
              if(_zz_18) begin
                pe_weight_fp_7_0 <= _zz_pe_weight_fp_0_0;
              end
            end
          end else begin
            if(when_MacArrayV2_l219) begin
              if(_zz_20) begin
                shadow_weight_int_0_0 <= _zz_pe_weight_int_0_0;
              end
              if(_zz_21) begin
                shadow_weight_int_1_0 <= _zz_pe_weight_int_0_0;
              end
              if(_zz_22) begin
                shadow_weight_int_2_0 <= _zz_pe_weight_int_0_0;
              end
              if(_zz_23) begin
                shadow_weight_int_3_0 <= _zz_pe_weight_int_0_0;
              end
              if(_zz_24) begin
                shadow_weight_int_4_0 <= _zz_pe_weight_int_0_0;
              end
              if(_zz_25) begin
                shadow_weight_int_5_0 <= _zz_pe_weight_int_0_0;
              end
              if(_zz_26) begin
                shadow_weight_int_6_0 <= _zz_pe_weight_int_0_0;
              end
              if(_zz_27) begin
                shadow_weight_int_7_0 <= _zz_pe_weight_int_0_0;
              end
            end else begin
              if(_zz_29) begin
                pe_weight_int_0_0 <= _zz_pe_weight_int_0_0;
              end
              if(_zz_30) begin
                pe_weight_int_1_0 <= _zz_pe_weight_int_0_0;
              end
              if(_zz_31) begin
                pe_weight_int_2_0 <= _zz_pe_weight_int_0_0;
              end
              if(_zz_32) begin
                pe_weight_int_3_0 <= _zz_pe_weight_int_0_0;
              end
              if(_zz_33) begin
                pe_weight_int_4_0 <= _zz_pe_weight_int_0_0;
              end
              if(_zz_34) begin
                pe_weight_int_5_0 <= _zz_pe_weight_int_0_0;
              end
              if(_zz_35) begin
                pe_weight_int_6_0 <= _zz_pe_weight_int_0_0;
              end
              if(_zz_36) begin
                pe_weight_int_7_0 <= _zz_pe_weight_int_0_0;
              end
            end
          end
          if(when_MacArrayV2_l210_1) begin
            if(when_MacArrayV2_l212_1) begin
              if(_zz_2) begin
                shadow_weight_fp_0_1 <= _zz_pe_weight_fp_0_1;
              end
              if(_zz_3) begin
                shadow_weight_fp_1_1 <= _zz_pe_weight_fp_0_1;
              end
              if(_zz_4) begin
                shadow_weight_fp_2_1 <= _zz_pe_weight_fp_0_1;
              end
              if(_zz_5) begin
                shadow_weight_fp_3_1 <= _zz_pe_weight_fp_0_1;
              end
              if(_zz_6) begin
                shadow_weight_fp_4_1 <= _zz_pe_weight_fp_0_1;
              end
              if(_zz_7) begin
                shadow_weight_fp_5_1 <= _zz_pe_weight_fp_0_1;
              end
              if(_zz_8) begin
                shadow_weight_fp_6_1 <= _zz_pe_weight_fp_0_1;
              end
              if(_zz_9) begin
                shadow_weight_fp_7_1 <= _zz_pe_weight_fp_0_1;
              end
            end else begin
              if(_zz_11) begin
                pe_weight_fp_0_1 <= _zz_pe_weight_fp_0_1;
              end
              if(_zz_12) begin
                pe_weight_fp_1_1 <= _zz_pe_weight_fp_0_1;
              end
              if(_zz_13) begin
                pe_weight_fp_2_1 <= _zz_pe_weight_fp_0_1;
              end
              if(_zz_14) begin
                pe_weight_fp_3_1 <= _zz_pe_weight_fp_0_1;
              end
              if(_zz_15) begin
                pe_weight_fp_4_1 <= _zz_pe_weight_fp_0_1;
              end
              if(_zz_16) begin
                pe_weight_fp_5_1 <= _zz_pe_weight_fp_0_1;
              end
              if(_zz_17) begin
                pe_weight_fp_6_1 <= _zz_pe_weight_fp_0_1;
              end
              if(_zz_18) begin
                pe_weight_fp_7_1 <= _zz_pe_weight_fp_0_1;
              end
            end
          end else begin
            if(when_MacArrayV2_l219_1) begin
              if(_zz_20) begin
                shadow_weight_int_0_1 <= _zz_pe_weight_int_0_1;
              end
              if(_zz_21) begin
                shadow_weight_int_1_1 <= _zz_pe_weight_int_0_1;
              end
              if(_zz_22) begin
                shadow_weight_int_2_1 <= _zz_pe_weight_int_0_1;
              end
              if(_zz_23) begin
                shadow_weight_int_3_1 <= _zz_pe_weight_int_0_1;
              end
              if(_zz_24) begin
                shadow_weight_int_4_1 <= _zz_pe_weight_int_0_1;
              end
              if(_zz_25) begin
                shadow_weight_int_5_1 <= _zz_pe_weight_int_0_1;
              end
              if(_zz_26) begin
                shadow_weight_int_6_1 <= _zz_pe_weight_int_0_1;
              end
              if(_zz_27) begin
                shadow_weight_int_7_1 <= _zz_pe_weight_int_0_1;
              end
            end else begin
              if(_zz_29) begin
                pe_weight_int_0_1 <= _zz_pe_weight_int_0_1;
              end
              if(_zz_30) begin
                pe_weight_int_1_1 <= _zz_pe_weight_int_0_1;
              end
              if(_zz_31) begin
                pe_weight_int_2_1 <= _zz_pe_weight_int_0_1;
              end
              if(_zz_32) begin
                pe_weight_int_3_1 <= _zz_pe_weight_int_0_1;
              end
              if(_zz_33) begin
                pe_weight_int_4_1 <= _zz_pe_weight_int_0_1;
              end
              if(_zz_34) begin
                pe_weight_int_5_1 <= _zz_pe_weight_int_0_1;
              end
              if(_zz_35) begin
                pe_weight_int_6_1 <= _zz_pe_weight_int_0_1;
              end
              if(_zz_36) begin
                pe_weight_int_7_1 <= _zz_pe_weight_int_0_1;
              end
            end
          end
          if(when_MacArrayV2_l210_2) begin
            if(when_MacArrayV2_l212_2) begin
              if(_zz_2) begin
                shadow_weight_fp_0_2 <= _zz_pe_weight_fp_0_2;
              end
              if(_zz_3) begin
                shadow_weight_fp_1_2 <= _zz_pe_weight_fp_0_2;
              end
              if(_zz_4) begin
                shadow_weight_fp_2_2 <= _zz_pe_weight_fp_0_2;
              end
              if(_zz_5) begin
                shadow_weight_fp_3_2 <= _zz_pe_weight_fp_0_2;
              end
              if(_zz_6) begin
                shadow_weight_fp_4_2 <= _zz_pe_weight_fp_0_2;
              end
              if(_zz_7) begin
                shadow_weight_fp_5_2 <= _zz_pe_weight_fp_0_2;
              end
              if(_zz_8) begin
                shadow_weight_fp_6_2 <= _zz_pe_weight_fp_0_2;
              end
              if(_zz_9) begin
                shadow_weight_fp_7_2 <= _zz_pe_weight_fp_0_2;
              end
            end else begin
              if(_zz_11) begin
                pe_weight_fp_0_2 <= _zz_pe_weight_fp_0_2;
              end
              if(_zz_12) begin
                pe_weight_fp_1_2 <= _zz_pe_weight_fp_0_2;
              end
              if(_zz_13) begin
                pe_weight_fp_2_2 <= _zz_pe_weight_fp_0_2;
              end
              if(_zz_14) begin
                pe_weight_fp_3_2 <= _zz_pe_weight_fp_0_2;
              end
              if(_zz_15) begin
                pe_weight_fp_4_2 <= _zz_pe_weight_fp_0_2;
              end
              if(_zz_16) begin
                pe_weight_fp_5_2 <= _zz_pe_weight_fp_0_2;
              end
              if(_zz_17) begin
                pe_weight_fp_6_2 <= _zz_pe_weight_fp_0_2;
              end
              if(_zz_18) begin
                pe_weight_fp_7_2 <= _zz_pe_weight_fp_0_2;
              end
            end
          end else begin
            if(when_MacArrayV2_l219_2) begin
              if(_zz_20) begin
                shadow_weight_int_0_2 <= _zz_pe_weight_int_0_2;
              end
              if(_zz_21) begin
                shadow_weight_int_1_2 <= _zz_pe_weight_int_0_2;
              end
              if(_zz_22) begin
                shadow_weight_int_2_2 <= _zz_pe_weight_int_0_2;
              end
              if(_zz_23) begin
                shadow_weight_int_3_2 <= _zz_pe_weight_int_0_2;
              end
              if(_zz_24) begin
                shadow_weight_int_4_2 <= _zz_pe_weight_int_0_2;
              end
              if(_zz_25) begin
                shadow_weight_int_5_2 <= _zz_pe_weight_int_0_2;
              end
              if(_zz_26) begin
                shadow_weight_int_6_2 <= _zz_pe_weight_int_0_2;
              end
              if(_zz_27) begin
                shadow_weight_int_7_2 <= _zz_pe_weight_int_0_2;
              end
            end else begin
              if(_zz_29) begin
                pe_weight_int_0_2 <= _zz_pe_weight_int_0_2;
              end
              if(_zz_30) begin
                pe_weight_int_1_2 <= _zz_pe_weight_int_0_2;
              end
              if(_zz_31) begin
                pe_weight_int_2_2 <= _zz_pe_weight_int_0_2;
              end
              if(_zz_32) begin
                pe_weight_int_3_2 <= _zz_pe_weight_int_0_2;
              end
              if(_zz_33) begin
                pe_weight_int_4_2 <= _zz_pe_weight_int_0_2;
              end
              if(_zz_34) begin
                pe_weight_int_5_2 <= _zz_pe_weight_int_0_2;
              end
              if(_zz_35) begin
                pe_weight_int_6_2 <= _zz_pe_weight_int_0_2;
              end
              if(_zz_36) begin
                pe_weight_int_7_2 <= _zz_pe_weight_int_0_2;
              end
            end
          end
          if(when_MacArrayV2_l210_3) begin
            if(when_MacArrayV2_l212_3) begin
              if(_zz_2) begin
                shadow_weight_fp_0_3 <= _zz_pe_weight_fp_0_3;
              end
              if(_zz_3) begin
                shadow_weight_fp_1_3 <= _zz_pe_weight_fp_0_3;
              end
              if(_zz_4) begin
                shadow_weight_fp_2_3 <= _zz_pe_weight_fp_0_3;
              end
              if(_zz_5) begin
                shadow_weight_fp_3_3 <= _zz_pe_weight_fp_0_3;
              end
              if(_zz_6) begin
                shadow_weight_fp_4_3 <= _zz_pe_weight_fp_0_3;
              end
              if(_zz_7) begin
                shadow_weight_fp_5_3 <= _zz_pe_weight_fp_0_3;
              end
              if(_zz_8) begin
                shadow_weight_fp_6_3 <= _zz_pe_weight_fp_0_3;
              end
              if(_zz_9) begin
                shadow_weight_fp_7_3 <= _zz_pe_weight_fp_0_3;
              end
            end else begin
              if(_zz_11) begin
                pe_weight_fp_0_3 <= _zz_pe_weight_fp_0_3;
              end
              if(_zz_12) begin
                pe_weight_fp_1_3 <= _zz_pe_weight_fp_0_3;
              end
              if(_zz_13) begin
                pe_weight_fp_2_3 <= _zz_pe_weight_fp_0_3;
              end
              if(_zz_14) begin
                pe_weight_fp_3_3 <= _zz_pe_weight_fp_0_3;
              end
              if(_zz_15) begin
                pe_weight_fp_4_3 <= _zz_pe_weight_fp_0_3;
              end
              if(_zz_16) begin
                pe_weight_fp_5_3 <= _zz_pe_weight_fp_0_3;
              end
              if(_zz_17) begin
                pe_weight_fp_6_3 <= _zz_pe_weight_fp_0_3;
              end
              if(_zz_18) begin
                pe_weight_fp_7_3 <= _zz_pe_weight_fp_0_3;
              end
            end
          end else begin
            if(when_MacArrayV2_l219_3) begin
              if(_zz_20) begin
                shadow_weight_int_0_3 <= _zz_pe_weight_int_0_3;
              end
              if(_zz_21) begin
                shadow_weight_int_1_3 <= _zz_pe_weight_int_0_3;
              end
              if(_zz_22) begin
                shadow_weight_int_2_3 <= _zz_pe_weight_int_0_3;
              end
              if(_zz_23) begin
                shadow_weight_int_3_3 <= _zz_pe_weight_int_0_3;
              end
              if(_zz_24) begin
                shadow_weight_int_4_3 <= _zz_pe_weight_int_0_3;
              end
              if(_zz_25) begin
                shadow_weight_int_5_3 <= _zz_pe_weight_int_0_3;
              end
              if(_zz_26) begin
                shadow_weight_int_6_3 <= _zz_pe_weight_int_0_3;
              end
              if(_zz_27) begin
                shadow_weight_int_7_3 <= _zz_pe_weight_int_0_3;
              end
            end else begin
              if(_zz_29) begin
                pe_weight_int_0_3 <= _zz_pe_weight_int_0_3;
              end
              if(_zz_30) begin
                pe_weight_int_1_3 <= _zz_pe_weight_int_0_3;
              end
              if(_zz_31) begin
                pe_weight_int_2_3 <= _zz_pe_weight_int_0_3;
              end
              if(_zz_32) begin
                pe_weight_int_3_3 <= _zz_pe_weight_int_0_3;
              end
              if(_zz_33) begin
                pe_weight_int_4_3 <= _zz_pe_weight_int_0_3;
              end
              if(_zz_34) begin
                pe_weight_int_5_3 <= _zz_pe_weight_int_0_3;
              end
              if(_zz_35) begin
                pe_weight_int_6_3 <= _zz_pe_weight_int_0_3;
              end
              if(_zz_36) begin
                pe_weight_int_7_3 <= _zz_pe_weight_int_0_3;
              end
            end
          end
          if(when_MacArrayV2_l210_4) begin
            if(when_MacArrayV2_l212_4) begin
              if(_zz_2) begin
                shadow_weight_fp_0_4 <= _zz_pe_weight_fp_0_4;
              end
              if(_zz_3) begin
                shadow_weight_fp_1_4 <= _zz_pe_weight_fp_0_4;
              end
              if(_zz_4) begin
                shadow_weight_fp_2_4 <= _zz_pe_weight_fp_0_4;
              end
              if(_zz_5) begin
                shadow_weight_fp_3_4 <= _zz_pe_weight_fp_0_4;
              end
              if(_zz_6) begin
                shadow_weight_fp_4_4 <= _zz_pe_weight_fp_0_4;
              end
              if(_zz_7) begin
                shadow_weight_fp_5_4 <= _zz_pe_weight_fp_0_4;
              end
              if(_zz_8) begin
                shadow_weight_fp_6_4 <= _zz_pe_weight_fp_0_4;
              end
              if(_zz_9) begin
                shadow_weight_fp_7_4 <= _zz_pe_weight_fp_0_4;
              end
            end else begin
              if(_zz_11) begin
                pe_weight_fp_0_4 <= _zz_pe_weight_fp_0_4;
              end
              if(_zz_12) begin
                pe_weight_fp_1_4 <= _zz_pe_weight_fp_0_4;
              end
              if(_zz_13) begin
                pe_weight_fp_2_4 <= _zz_pe_weight_fp_0_4;
              end
              if(_zz_14) begin
                pe_weight_fp_3_4 <= _zz_pe_weight_fp_0_4;
              end
              if(_zz_15) begin
                pe_weight_fp_4_4 <= _zz_pe_weight_fp_0_4;
              end
              if(_zz_16) begin
                pe_weight_fp_5_4 <= _zz_pe_weight_fp_0_4;
              end
              if(_zz_17) begin
                pe_weight_fp_6_4 <= _zz_pe_weight_fp_0_4;
              end
              if(_zz_18) begin
                pe_weight_fp_7_4 <= _zz_pe_weight_fp_0_4;
              end
            end
          end else begin
            if(when_MacArrayV2_l219_4) begin
              if(_zz_20) begin
                shadow_weight_int_0_4 <= _zz_pe_weight_int_0_4;
              end
              if(_zz_21) begin
                shadow_weight_int_1_4 <= _zz_pe_weight_int_0_4;
              end
              if(_zz_22) begin
                shadow_weight_int_2_4 <= _zz_pe_weight_int_0_4;
              end
              if(_zz_23) begin
                shadow_weight_int_3_4 <= _zz_pe_weight_int_0_4;
              end
              if(_zz_24) begin
                shadow_weight_int_4_4 <= _zz_pe_weight_int_0_4;
              end
              if(_zz_25) begin
                shadow_weight_int_5_4 <= _zz_pe_weight_int_0_4;
              end
              if(_zz_26) begin
                shadow_weight_int_6_4 <= _zz_pe_weight_int_0_4;
              end
              if(_zz_27) begin
                shadow_weight_int_7_4 <= _zz_pe_weight_int_0_4;
              end
            end else begin
              if(_zz_29) begin
                pe_weight_int_0_4 <= _zz_pe_weight_int_0_4;
              end
              if(_zz_30) begin
                pe_weight_int_1_4 <= _zz_pe_weight_int_0_4;
              end
              if(_zz_31) begin
                pe_weight_int_2_4 <= _zz_pe_weight_int_0_4;
              end
              if(_zz_32) begin
                pe_weight_int_3_4 <= _zz_pe_weight_int_0_4;
              end
              if(_zz_33) begin
                pe_weight_int_4_4 <= _zz_pe_weight_int_0_4;
              end
              if(_zz_34) begin
                pe_weight_int_5_4 <= _zz_pe_weight_int_0_4;
              end
              if(_zz_35) begin
                pe_weight_int_6_4 <= _zz_pe_weight_int_0_4;
              end
              if(_zz_36) begin
                pe_weight_int_7_4 <= _zz_pe_weight_int_0_4;
              end
            end
          end
          if(when_MacArrayV2_l210_5) begin
            if(when_MacArrayV2_l212_5) begin
              if(_zz_2) begin
                shadow_weight_fp_0_5 <= _zz_pe_weight_fp_0_5;
              end
              if(_zz_3) begin
                shadow_weight_fp_1_5 <= _zz_pe_weight_fp_0_5;
              end
              if(_zz_4) begin
                shadow_weight_fp_2_5 <= _zz_pe_weight_fp_0_5;
              end
              if(_zz_5) begin
                shadow_weight_fp_3_5 <= _zz_pe_weight_fp_0_5;
              end
              if(_zz_6) begin
                shadow_weight_fp_4_5 <= _zz_pe_weight_fp_0_5;
              end
              if(_zz_7) begin
                shadow_weight_fp_5_5 <= _zz_pe_weight_fp_0_5;
              end
              if(_zz_8) begin
                shadow_weight_fp_6_5 <= _zz_pe_weight_fp_0_5;
              end
              if(_zz_9) begin
                shadow_weight_fp_7_5 <= _zz_pe_weight_fp_0_5;
              end
            end else begin
              if(_zz_11) begin
                pe_weight_fp_0_5 <= _zz_pe_weight_fp_0_5;
              end
              if(_zz_12) begin
                pe_weight_fp_1_5 <= _zz_pe_weight_fp_0_5;
              end
              if(_zz_13) begin
                pe_weight_fp_2_5 <= _zz_pe_weight_fp_0_5;
              end
              if(_zz_14) begin
                pe_weight_fp_3_5 <= _zz_pe_weight_fp_0_5;
              end
              if(_zz_15) begin
                pe_weight_fp_4_5 <= _zz_pe_weight_fp_0_5;
              end
              if(_zz_16) begin
                pe_weight_fp_5_5 <= _zz_pe_weight_fp_0_5;
              end
              if(_zz_17) begin
                pe_weight_fp_6_5 <= _zz_pe_weight_fp_0_5;
              end
              if(_zz_18) begin
                pe_weight_fp_7_5 <= _zz_pe_weight_fp_0_5;
              end
            end
          end else begin
            if(when_MacArrayV2_l219_5) begin
              if(_zz_20) begin
                shadow_weight_int_0_5 <= _zz_pe_weight_int_0_5;
              end
              if(_zz_21) begin
                shadow_weight_int_1_5 <= _zz_pe_weight_int_0_5;
              end
              if(_zz_22) begin
                shadow_weight_int_2_5 <= _zz_pe_weight_int_0_5;
              end
              if(_zz_23) begin
                shadow_weight_int_3_5 <= _zz_pe_weight_int_0_5;
              end
              if(_zz_24) begin
                shadow_weight_int_4_5 <= _zz_pe_weight_int_0_5;
              end
              if(_zz_25) begin
                shadow_weight_int_5_5 <= _zz_pe_weight_int_0_5;
              end
              if(_zz_26) begin
                shadow_weight_int_6_5 <= _zz_pe_weight_int_0_5;
              end
              if(_zz_27) begin
                shadow_weight_int_7_5 <= _zz_pe_weight_int_0_5;
              end
            end else begin
              if(_zz_29) begin
                pe_weight_int_0_5 <= _zz_pe_weight_int_0_5;
              end
              if(_zz_30) begin
                pe_weight_int_1_5 <= _zz_pe_weight_int_0_5;
              end
              if(_zz_31) begin
                pe_weight_int_2_5 <= _zz_pe_weight_int_0_5;
              end
              if(_zz_32) begin
                pe_weight_int_3_5 <= _zz_pe_weight_int_0_5;
              end
              if(_zz_33) begin
                pe_weight_int_4_5 <= _zz_pe_weight_int_0_5;
              end
              if(_zz_34) begin
                pe_weight_int_5_5 <= _zz_pe_weight_int_0_5;
              end
              if(_zz_35) begin
                pe_weight_int_6_5 <= _zz_pe_weight_int_0_5;
              end
              if(_zz_36) begin
                pe_weight_int_7_5 <= _zz_pe_weight_int_0_5;
              end
            end
          end
          if(when_MacArrayV2_l210_6) begin
            if(when_MacArrayV2_l212_6) begin
              if(_zz_2) begin
                shadow_weight_fp_0_6 <= _zz_pe_weight_fp_0_6;
              end
              if(_zz_3) begin
                shadow_weight_fp_1_6 <= _zz_pe_weight_fp_0_6;
              end
              if(_zz_4) begin
                shadow_weight_fp_2_6 <= _zz_pe_weight_fp_0_6;
              end
              if(_zz_5) begin
                shadow_weight_fp_3_6 <= _zz_pe_weight_fp_0_6;
              end
              if(_zz_6) begin
                shadow_weight_fp_4_6 <= _zz_pe_weight_fp_0_6;
              end
              if(_zz_7) begin
                shadow_weight_fp_5_6 <= _zz_pe_weight_fp_0_6;
              end
              if(_zz_8) begin
                shadow_weight_fp_6_6 <= _zz_pe_weight_fp_0_6;
              end
              if(_zz_9) begin
                shadow_weight_fp_7_6 <= _zz_pe_weight_fp_0_6;
              end
            end else begin
              if(_zz_11) begin
                pe_weight_fp_0_6 <= _zz_pe_weight_fp_0_6;
              end
              if(_zz_12) begin
                pe_weight_fp_1_6 <= _zz_pe_weight_fp_0_6;
              end
              if(_zz_13) begin
                pe_weight_fp_2_6 <= _zz_pe_weight_fp_0_6;
              end
              if(_zz_14) begin
                pe_weight_fp_3_6 <= _zz_pe_weight_fp_0_6;
              end
              if(_zz_15) begin
                pe_weight_fp_4_6 <= _zz_pe_weight_fp_0_6;
              end
              if(_zz_16) begin
                pe_weight_fp_5_6 <= _zz_pe_weight_fp_0_6;
              end
              if(_zz_17) begin
                pe_weight_fp_6_6 <= _zz_pe_weight_fp_0_6;
              end
              if(_zz_18) begin
                pe_weight_fp_7_6 <= _zz_pe_weight_fp_0_6;
              end
            end
          end else begin
            if(when_MacArrayV2_l219_6) begin
              if(_zz_20) begin
                shadow_weight_int_0_6 <= _zz_pe_weight_int_0_6;
              end
              if(_zz_21) begin
                shadow_weight_int_1_6 <= _zz_pe_weight_int_0_6;
              end
              if(_zz_22) begin
                shadow_weight_int_2_6 <= _zz_pe_weight_int_0_6;
              end
              if(_zz_23) begin
                shadow_weight_int_3_6 <= _zz_pe_weight_int_0_6;
              end
              if(_zz_24) begin
                shadow_weight_int_4_6 <= _zz_pe_weight_int_0_6;
              end
              if(_zz_25) begin
                shadow_weight_int_5_6 <= _zz_pe_weight_int_0_6;
              end
              if(_zz_26) begin
                shadow_weight_int_6_6 <= _zz_pe_weight_int_0_6;
              end
              if(_zz_27) begin
                shadow_weight_int_7_6 <= _zz_pe_weight_int_0_6;
              end
            end else begin
              if(_zz_29) begin
                pe_weight_int_0_6 <= _zz_pe_weight_int_0_6;
              end
              if(_zz_30) begin
                pe_weight_int_1_6 <= _zz_pe_weight_int_0_6;
              end
              if(_zz_31) begin
                pe_weight_int_2_6 <= _zz_pe_weight_int_0_6;
              end
              if(_zz_32) begin
                pe_weight_int_3_6 <= _zz_pe_weight_int_0_6;
              end
              if(_zz_33) begin
                pe_weight_int_4_6 <= _zz_pe_weight_int_0_6;
              end
              if(_zz_34) begin
                pe_weight_int_5_6 <= _zz_pe_weight_int_0_6;
              end
              if(_zz_35) begin
                pe_weight_int_6_6 <= _zz_pe_weight_int_0_6;
              end
              if(_zz_36) begin
                pe_weight_int_7_6 <= _zz_pe_weight_int_0_6;
              end
            end
          end
          if(when_MacArrayV2_l210_7) begin
            if(when_MacArrayV2_l212_7) begin
              if(_zz_2) begin
                shadow_weight_fp_0_7 <= _zz_pe_weight_fp_0_7;
              end
              if(_zz_3) begin
                shadow_weight_fp_1_7 <= _zz_pe_weight_fp_0_7;
              end
              if(_zz_4) begin
                shadow_weight_fp_2_7 <= _zz_pe_weight_fp_0_7;
              end
              if(_zz_5) begin
                shadow_weight_fp_3_7 <= _zz_pe_weight_fp_0_7;
              end
              if(_zz_6) begin
                shadow_weight_fp_4_7 <= _zz_pe_weight_fp_0_7;
              end
              if(_zz_7) begin
                shadow_weight_fp_5_7 <= _zz_pe_weight_fp_0_7;
              end
              if(_zz_8) begin
                shadow_weight_fp_6_7 <= _zz_pe_weight_fp_0_7;
              end
              if(_zz_9) begin
                shadow_weight_fp_7_7 <= _zz_pe_weight_fp_0_7;
              end
            end else begin
              if(_zz_11) begin
                pe_weight_fp_0_7 <= _zz_pe_weight_fp_0_7;
              end
              if(_zz_12) begin
                pe_weight_fp_1_7 <= _zz_pe_weight_fp_0_7;
              end
              if(_zz_13) begin
                pe_weight_fp_2_7 <= _zz_pe_weight_fp_0_7;
              end
              if(_zz_14) begin
                pe_weight_fp_3_7 <= _zz_pe_weight_fp_0_7;
              end
              if(_zz_15) begin
                pe_weight_fp_4_7 <= _zz_pe_weight_fp_0_7;
              end
              if(_zz_16) begin
                pe_weight_fp_5_7 <= _zz_pe_weight_fp_0_7;
              end
              if(_zz_17) begin
                pe_weight_fp_6_7 <= _zz_pe_weight_fp_0_7;
              end
              if(_zz_18) begin
                pe_weight_fp_7_7 <= _zz_pe_weight_fp_0_7;
              end
            end
          end else begin
            if(when_MacArrayV2_l219_7) begin
              if(_zz_20) begin
                shadow_weight_int_0_7 <= _zz_pe_weight_int_0_7;
              end
              if(_zz_21) begin
                shadow_weight_int_1_7 <= _zz_pe_weight_int_0_7;
              end
              if(_zz_22) begin
                shadow_weight_int_2_7 <= _zz_pe_weight_int_0_7;
              end
              if(_zz_23) begin
                shadow_weight_int_3_7 <= _zz_pe_weight_int_0_7;
              end
              if(_zz_24) begin
                shadow_weight_int_4_7 <= _zz_pe_weight_int_0_7;
              end
              if(_zz_25) begin
                shadow_weight_int_5_7 <= _zz_pe_weight_int_0_7;
              end
              if(_zz_26) begin
                shadow_weight_int_6_7 <= _zz_pe_weight_int_0_7;
              end
              if(_zz_27) begin
                shadow_weight_int_7_7 <= _zz_pe_weight_int_0_7;
              end
            end else begin
              if(_zz_29) begin
                pe_weight_int_0_7 <= _zz_pe_weight_int_0_7;
              end
              if(_zz_30) begin
                pe_weight_int_1_7 <= _zz_pe_weight_int_0_7;
              end
              if(_zz_31) begin
                pe_weight_int_2_7 <= _zz_pe_weight_int_0_7;
              end
              if(_zz_32) begin
                pe_weight_int_3_7 <= _zz_pe_weight_int_0_7;
              end
              if(_zz_33) begin
                pe_weight_int_4_7 <= _zz_pe_weight_int_0_7;
              end
              if(_zz_34) begin
                pe_weight_int_5_7 <= _zz_pe_weight_int_0_7;
              end
              if(_zz_35) begin
                pe_weight_int_6_7 <= _zz_pe_weight_int_0_7;
              end
              if(_zz_36) begin
                pe_weight_int_7_7 <= _zz_pe_weight_int_0_7;
              end
            end
          end
          if(when_MacArrayV2_l227) begin
            rowCnt <= 3'b000;
            colCnt <= 3'b000;
            state_1 <= State_COMPUTE;
          end else begin
            rowCnt <= (rowCnt + 3'b001);
          end
        end
        State_COMPUTE : begin
          busy_reg <= 1'b1;
          if(when_MacArrayV2_l241) begin
            if(when_MacArrayV2_l243) begin
              if(when_MacArrayV2_l245) begin
                if(_zz_38) begin
                  shadow_weight_fp_0_0 <= _zz_pe_weight_fp_0_0_1;
                end
                if(_zz_39) begin
                  shadow_weight_fp_1_0 <= _zz_pe_weight_fp_0_0_1;
                end
                if(_zz_40) begin
                  shadow_weight_fp_2_0 <= _zz_pe_weight_fp_0_0_1;
                end
                if(_zz_41) begin
                  shadow_weight_fp_3_0 <= _zz_pe_weight_fp_0_0_1;
                end
                if(_zz_42) begin
                  shadow_weight_fp_4_0 <= _zz_pe_weight_fp_0_0_1;
                end
                if(_zz_43) begin
                  shadow_weight_fp_5_0 <= _zz_pe_weight_fp_0_0_1;
                end
                if(_zz_44) begin
                  shadow_weight_fp_6_0 <= _zz_pe_weight_fp_0_0_1;
                end
                if(_zz_45) begin
                  shadow_weight_fp_7_0 <= _zz_pe_weight_fp_0_0_1;
                end
              end else begin
                if(_zz_47) begin
                  pe_weight_fp_0_0 <= _zz_pe_weight_fp_0_0_1;
                end
                if(_zz_48) begin
                  pe_weight_fp_1_0 <= _zz_pe_weight_fp_0_0_1;
                end
                if(_zz_49) begin
                  pe_weight_fp_2_0 <= _zz_pe_weight_fp_0_0_1;
                end
                if(_zz_50) begin
                  pe_weight_fp_3_0 <= _zz_pe_weight_fp_0_0_1;
                end
                if(_zz_51) begin
                  pe_weight_fp_4_0 <= _zz_pe_weight_fp_0_0_1;
                end
                if(_zz_52) begin
                  pe_weight_fp_5_0 <= _zz_pe_weight_fp_0_0_1;
                end
                if(_zz_53) begin
                  pe_weight_fp_6_0 <= _zz_pe_weight_fp_0_0_1;
                end
                if(_zz_54) begin
                  pe_weight_fp_7_0 <= _zz_pe_weight_fp_0_0_1;
                end
              end
            end else begin
              if(when_MacArrayV2_l252) begin
                if(_zz_56) begin
                  shadow_weight_int_0_0 <= _zz_pe_weight_int_0_0_1;
                end
                if(_zz_57) begin
                  shadow_weight_int_1_0 <= _zz_pe_weight_int_0_0_1;
                end
                if(_zz_58) begin
                  shadow_weight_int_2_0 <= _zz_pe_weight_int_0_0_1;
                end
                if(_zz_59) begin
                  shadow_weight_int_3_0 <= _zz_pe_weight_int_0_0_1;
                end
                if(_zz_60) begin
                  shadow_weight_int_4_0 <= _zz_pe_weight_int_0_0_1;
                end
                if(_zz_61) begin
                  shadow_weight_int_5_0 <= _zz_pe_weight_int_0_0_1;
                end
                if(_zz_62) begin
                  shadow_weight_int_6_0 <= _zz_pe_weight_int_0_0_1;
                end
                if(_zz_63) begin
                  shadow_weight_int_7_0 <= _zz_pe_weight_int_0_0_1;
                end
              end else begin
                if(_zz_65) begin
                  pe_weight_int_0_0 <= _zz_pe_weight_int_0_0_1;
                end
                if(_zz_66) begin
                  pe_weight_int_1_0 <= _zz_pe_weight_int_0_0_1;
                end
                if(_zz_67) begin
                  pe_weight_int_2_0 <= _zz_pe_weight_int_0_0_1;
                end
                if(_zz_68) begin
                  pe_weight_int_3_0 <= _zz_pe_weight_int_0_0_1;
                end
                if(_zz_69) begin
                  pe_weight_int_4_0 <= _zz_pe_weight_int_0_0_1;
                end
                if(_zz_70) begin
                  pe_weight_int_5_0 <= _zz_pe_weight_int_0_0_1;
                end
                if(_zz_71) begin
                  pe_weight_int_6_0 <= _zz_pe_weight_int_0_0_1;
                end
                if(_zz_72) begin
                  pe_weight_int_7_0 <= _zz_pe_weight_int_0_0_1;
                end
              end
            end
            if(when_MacArrayV2_l243_1) begin
              if(when_MacArrayV2_l245_1) begin
                if(_zz_38) begin
                  shadow_weight_fp_0_1 <= _zz_pe_weight_fp_0_1_1;
                end
                if(_zz_39) begin
                  shadow_weight_fp_1_1 <= _zz_pe_weight_fp_0_1_1;
                end
                if(_zz_40) begin
                  shadow_weight_fp_2_1 <= _zz_pe_weight_fp_0_1_1;
                end
                if(_zz_41) begin
                  shadow_weight_fp_3_1 <= _zz_pe_weight_fp_0_1_1;
                end
                if(_zz_42) begin
                  shadow_weight_fp_4_1 <= _zz_pe_weight_fp_0_1_1;
                end
                if(_zz_43) begin
                  shadow_weight_fp_5_1 <= _zz_pe_weight_fp_0_1_1;
                end
                if(_zz_44) begin
                  shadow_weight_fp_6_1 <= _zz_pe_weight_fp_0_1_1;
                end
                if(_zz_45) begin
                  shadow_weight_fp_7_1 <= _zz_pe_weight_fp_0_1_1;
                end
              end else begin
                if(_zz_47) begin
                  pe_weight_fp_0_1 <= _zz_pe_weight_fp_0_1_1;
                end
                if(_zz_48) begin
                  pe_weight_fp_1_1 <= _zz_pe_weight_fp_0_1_1;
                end
                if(_zz_49) begin
                  pe_weight_fp_2_1 <= _zz_pe_weight_fp_0_1_1;
                end
                if(_zz_50) begin
                  pe_weight_fp_3_1 <= _zz_pe_weight_fp_0_1_1;
                end
                if(_zz_51) begin
                  pe_weight_fp_4_1 <= _zz_pe_weight_fp_0_1_1;
                end
                if(_zz_52) begin
                  pe_weight_fp_5_1 <= _zz_pe_weight_fp_0_1_1;
                end
                if(_zz_53) begin
                  pe_weight_fp_6_1 <= _zz_pe_weight_fp_0_1_1;
                end
                if(_zz_54) begin
                  pe_weight_fp_7_1 <= _zz_pe_weight_fp_0_1_1;
                end
              end
            end else begin
              if(when_MacArrayV2_l252_1) begin
                if(_zz_56) begin
                  shadow_weight_int_0_1 <= _zz_pe_weight_int_0_1_1;
                end
                if(_zz_57) begin
                  shadow_weight_int_1_1 <= _zz_pe_weight_int_0_1_1;
                end
                if(_zz_58) begin
                  shadow_weight_int_2_1 <= _zz_pe_weight_int_0_1_1;
                end
                if(_zz_59) begin
                  shadow_weight_int_3_1 <= _zz_pe_weight_int_0_1_1;
                end
                if(_zz_60) begin
                  shadow_weight_int_4_1 <= _zz_pe_weight_int_0_1_1;
                end
                if(_zz_61) begin
                  shadow_weight_int_5_1 <= _zz_pe_weight_int_0_1_1;
                end
                if(_zz_62) begin
                  shadow_weight_int_6_1 <= _zz_pe_weight_int_0_1_1;
                end
                if(_zz_63) begin
                  shadow_weight_int_7_1 <= _zz_pe_weight_int_0_1_1;
                end
              end else begin
                if(_zz_65) begin
                  pe_weight_int_0_1 <= _zz_pe_weight_int_0_1_1;
                end
                if(_zz_66) begin
                  pe_weight_int_1_1 <= _zz_pe_weight_int_0_1_1;
                end
                if(_zz_67) begin
                  pe_weight_int_2_1 <= _zz_pe_weight_int_0_1_1;
                end
                if(_zz_68) begin
                  pe_weight_int_3_1 <= _zz_pe_weight_int_0_1_1;
                end
                if(_zz_69) begin
                  pe_weight_int_4_1 <= _zz_pe_weight_int_0_1_1;
                end
                if(_zz_70) begin
                  pe_weight_int_5_1 <= _zz_pe_weight_int_0_1_1;
                end
                if(_zz_71) begin
                  pe_weight_int_6_1 <= _zz_pe_weight_int_0_1_1;
                end
                if(_zz_72) begin
                  pe_weight_int_7_1 <= _zz_pe_weight_int_0_1_1;
                end
              end
            end
            if(when_MacArrayV2_l243_2) begin
              if(when_MacArrayV2_l245_2) begin
                if(_zz_38) begin
                  shadow_weight_fp_0_2 <= _zz_pe_weight_fp_0_2_1;
                end
                if(_zz_39) begin
                  shadow_weight_fp_1_2 <= _zz_pe_weight_fp_0_2_1;
                end
                if(_zz_40) begin
                  shadow_weight_fp_2_2 <= _zz_pe_weight_fp_0_2_1;
                end
                if(_zz_41) begin
                  shadow_weight_fp_3_2 <= _zz_pe_weight_fp_0_2_1;
                end
                if(_zz_42) begin
                  shadow_weight_fp_4_2 <= _zz_pe_weight_fp_0_2_1;
                end
                if(_zz_43) begin
                  shadow_weight_fp_5_2 <= _zz_pe_weight_fp_0_2_1;
                end
                if(_zz_44) begin
                  shadow_weight_fp_6_2 <= _zz_pe_weight_fp_0_2_1;
                end
                if(_zz_45) begin
                  shadow_weight_fp_7_2 <= _zz_pe_weight_fp_0_2_1;
                end
              end else begin
                if(_zz_47) begin
                  pe_weight_fp_0_2 <= _zz_pe_weight_fp_0_2_1;
                end
                if(_zz_48) begin
                  pe_weight_fp_1_2 <= _zz_pe_weight_fp_0_2_1;
                end
                if(_zz_49) begin
                  pe_weight_fp_2_2 <= _zz_pe_weight_fp_0_2_1;
                end
                if(_zz_50) begin
                  pe_weight_fp_3_2 <= _zz_pe_weight_fp_0_2_1;
                end
                if(_zz_51) begin
                  pe_weight_fp_4_2 <= _zz_pe_weight_fp_0_2_1;
                end
                if(_zz_52) begin
                  pe_weight_fp_5_2 <= _zz_pe_weight_fp_0_2_1;
                end
                if(_zz_53) begin
                  pe_weight_fp_6_2 <= _zz_pe_weight_fp_0_2_1;
                end
                if(_zz_54) begin
                  pe_weight_fp_7_2 <= _zz_pe_weight_fp_0_2_1;
                end
              end
            end else begin
              if(when_MacArrayV2_l252_2) begin
                if(_zz_56) begin
                  shadow_weight_int_0_2 <= _zz_pe_weight_int_0_2_1;
                end
                if(_zz_57) begin
                  shadow_weight_int_1_2 <= _zz_pe_weight_int_0_2_1;
                end
                if(_zz_58) begin
                  shadow_weight_int_2_2 <= _zz_pe_weight_int_0_2_1;
                end
                if(_zz_59) begin
                  shadow_weight_int_3_2 <= _zz_pe_weight_int_0_2_1;
                end
                if(_zz_60) begin
                  shadow_weight_int_4_2 <= _zz_pe_weight_int_0_2_1;
                end
                if(_zz_61) begin
                  shadow_weight_int_5_2 <= _zz_pe_weight_int_0_2_1;
                end
                if(_zz_62) begin
                  shadow_weight_int_6_2 <= _zz_pe_weight_int_0_2_1;
                end
                if(_zz_63) begin
                  shadow_weight_int_7_2 <= _zz_pe_weight_int_0_2_1;
                end
              end else begin
                if(_zz_65) begin
                  pe_weight_int_0_2 <= _zz_pe_weight_int_0_2_1;
                end
                if(_zz_66) begin
                  pe_weight_int_1_2 <= _zz_pe_weight_int_0_2_1;
                end
                if(_zz_67) begin
                  pe_weight_int_2_2 <= _zz_pe_weight_int_0_2_1;
                end
                if(_zz_68) begin
                  pe_weight_int_3_2 <= _zz_pe_weight_int_0_2_1;
                end
                if(_zz_69) begin
                  pe_weight_int_4_2 <= _zz_pe_weight_int_0_2_1;
                end
                if(_zz_70) begin
                  pe_weight_int_5_2 <= _zz_pe_weight_int_0_2_1;
                end
                if(_zz_71) begin
                  pe_weight_int_6_2 <= _zz_pe_weight_int_0_2_1;
                end
                if(_zz_72) begin
                  pe_weight_int_7_2 <= _zz_pe_weight_int_0_2_1;
                end
              end
            end
            if(when_MacArrayV2_l243_3) begin
              if(when_MacArrayV2_l245_3) begin
                if(_zz_38) begin
                  shadow_weight_fp_0_3 <= _zz_pe_weight_fp_0_3_1;
                end
                if(_zz_39) begin
                  shadow_weight_fp_1_3 <= _zz_pe_weight_fp_0_3_1;
                end
                if(_zz_40) begin
                  shadow_weight_fp_2_3 <= _zz_pe_weight_fp_0_3_1;
                end
                if(_zz_41) begin
                  shadow_weight_fp_3_3 <= _zz_pe_weight_fp_0_3_1;
                end
                if(_zz_42) begin
                  shadow_weight_fp_4_3 <= _zz_pe_weight_fp_0_3_1;
                end
                if(_zz_43) begin
                  shadow_weight_fp_5_3 <= _zz_pe_weight_fp_0_3_1;
                end
                if(_zz_44) begin
                  shadow_weight_fp_6_3 <= _zz_pe_weight_fp_0_3_1;
                end
                if(_zz_45) begin
                  shadow_weight_fp_7_3 <= _zz_pe_weight_fp_0_3_1;
                end
              end else begin
                if(_zz_47) begin
                  pe_weight_fp_0_3 <= _zz_pe_weight_fp_0_3_1;
                end
                if(_zz_48) begin
                  pe_weight_fp_1_3 <= _zz_pe_weight_fp_0_3_1;
                end
                if(_zz_49) begin
                  pe_weight_fp_2_3 <= _zz_pe_weight_fp_0_3_1;
                end
                if(_zz_50) begin
                  pe_weight_fp_3_3 <= _zz_pe_weight_fp_0_3_1;
                end
                if(_zz_51) begin
                  pe_weight_fp_4_3 <= _zz_pe_weight_fp_0_3_1;
                end
                if(_zz_52) begin
                  pe_weight_fp_5_3 <= _zz_pe_weight_fp_0_3_1;
                end
                if(_zz_53) begin
                  pe_weight_fp_6_3 <= _zz_pe_weight_fp_0_3_1;
                end
                if(_zz_54) begin
                  pe_weight_fp_7_3 <= _zz_pe_weight_fp_0_3_1;
                end
              end
            end else begin
              if(when_MacArrayV2_l252_3) begin
                if(_zz_56) begin
                  shadow_weight_int_0_3 <= _zz_pe_weight_int_0_3_1;
                end
                if(_zz_57) begin
                  shadow_weight_int_1_3 <= _zz_pe_weight_int_0_3_1;
                end
                if(_zz_58) begin
                  shadow_weight_int_2_3 <= _zz_pe_weight_int_0_3_1;
                end
                if(_zz_59) begin
                  shadow_weight_int_3_3 <= _zz_pe_weight_int_0_3_1;
                end
                if(_zz_60) begin
                  shadow_weight_int_4_3 <= _zz_pe_weight_int_0_3_1;
                end
                if(_zz_61) begin
                  shadow_weight_int_5_3 <= _zz_pe_weight_int_0_3_1;
                end
                if(_zz_62) begin
                  shadow_weight_int_6_3 <= _zz_pe_weight_int_0_3_1;
                end
                if(_zz_63) begin
                  shadow_weight_int_7_3 <= _zz_pe_weight_int_0_3_1;
                end
              end else begin
                if(_zz_65) begin
                  pe_weight_int_0_3 <= _zz_pe_weight_int_0_3_1;
                end
                if(_zz_66) begin
                  pe_weight_int_1_3 <= _zz_pe_weight_int_0_3_1;
                end
                if(_zz_67) begin
                  pe_weight_int_2_3 <= _zz_pe_weight_int_0_3_1;
                end
                if(_zz_68) begin
                  pe_weight_int_3_3 <= _zz_pe_weight_int_0_3_1;
                end
                if(_zz_69) begin
                  pe_weight_int_4_3 <= _zz_pe_weight_int_0_3_1;
                end
                if(_zz_70) begin
                  pe_weight_int_5_3 <= _zz_pe_weight_int_0_3_1;
                end
                if(_zz_71) begin
                  pe_weight_int_6_3 <= _zz_pe_weight_int_0_3_1;
                end
                if(_zz_72) begin
                  pe_weight_int_7_3 <= _zz_pe_weight_int_0_3_1;
                end
              end
            end
            if(when_MacArrayV2_l243_4) begin
              if(when_MacArrayV2_l245_4) begin
                if(_zz_38) begin
                  shadow_weight_fp_0_4 <= _zz_pe_weight_fp_0_4_1;
                end
                if(_zz_39) begin
                  shadow_weight_fp_1_4 <= _zz_pe_weight_fp_0_4_1;
                end
                if(_zz_40) begin
                  shadow_weight_fp_2_4 <= _zz_pe_weight_fp_0_4_1;
                end
                if(_zz_41) begin
                  shadow_weight_fp_3_4 <= _zz_pe_weight_fp_0_4_1;
                end
                if(_zz_42) begin
                  shadow_weight_fp_4_4 <= _zz_pe_weight_fp_0_4_1;
                end
                if(_zz_43) begin
                  shadow_weight_fp_5_4 <= _zz_pe_weight_fp_0_4_1;
                end
                if(_zz_44) begin
                  shadow_weight_fp_6_4 <= _zz_pe_weight_fp_0_4_1;
                end
                if(_zz_45) begin
                  shadow_weight_fp_7_4 <= _zz_pe_weight_fp_0_4_1;
                end
              end else begin
                if(_zz_47) begin
                  pe_weight_fp_0_4 <= _zz_pe_weight_fp_0_4_1;
                end
                if(_zz_48) begin
                  pe_weight_fp_1_4 <= _zz_pe_weight_fp_0_4_1;
                end
                if(_zz_49) begin
                  pe_weight_fp_2_4 <= _zz_pe_weight_fp_0_4_1;
                end
                if(_zz_50) begin
                  pe_weight_fp_3_4 <= _zz_pe_weight_fp_0_4_1;
                end
                if(_zz_51) begin
                  pe_weight_fp_4_4 <= _zz_pe_weight_fp_0_4_1;
                end
                if(_zz_52) begin
                  pe_weight_fp_5_4 <= _zz_pe_weight_fp_0_4_1;
                end
                if(_zz_53) begin
                  pe_weight_fp_6_4 <= _zz_pe_weight_fp_0_4_1;
                end
                if(_zz_54) begin
                  pe_weight_fp_7_4 <= _zz_pe_weight_fp_0_4_1;
                end
              end
            end else begin
              if(when_MacArrayV2_l252_4) begin
                if(_zz_56) begin
                  shadow_weight_int_0_4 <= _zz_pe_weight_int_0_4_1;
                end
                if(_zz_57) begin
                  shadow_weight_int_1_4 <= _zz_pe_weight_int_0_4_1;
                end
                if(_zz_58) begin
                  shadow_weight_int_2_4 <= _zz_pe_weight_int_0_4_1;
                end
                if(_zz_59) begin
                  shadow_weight_int_3_4 <= _zz_pe_weight_int_0_4_1;
                end
                if(_zz_60) begin
                  shadow_weight_int_4_4 <= _zz_pe_weight_int_0_4_1;
                end
                if(_zz_61) begin
                  shadow_weight_int_5_4 <= _zz_pe_weight_int_0_4_1;
                end
                if(_zz_62) begin
                  shadow_weight_int_6_4 <= _zz_pe_weight_int_0_4_1;
                end
                if(_zz_63) begin
                  shadow_weight_int_7_4 <= _zz_pe_weight_int_0_4_1;
                end
              end else begin
                if(_zz_65) begin
                  pe_weight_int_0_4 <= _zz_pe_weight_int_0_4_1;
                end
                if(_zz_66) begin
                  pe_weight_int_1_4 <= _zz_pe_weight_int_0_4_1;
                end
                if(_zz_67) begin
                  pe_weight_int_2_4 <= _zz_pe_weight_int_0_4_1;
                end
                if(_zz_68) begin
                  pe_weight_int_3_4 <= _zz_pe_weight_int_0_4_1;
                end
                if(_zz_69) begin
                  pe_weight_int_4_4 <= _zz_pe_weight_int_0_4_1;
                end
                if(_zz_70) begin
                  pe_weight_int_5_4 <= _zz_pe_weight_int_0_4_1;
                end
                if(_zz_71) begin
                  pe_weight_int_6_4 <= _zz_pe_weight_int_0_4_1;
                end
                if(_zz_72) begin
                  pe_weight_int_7_4 <= _zz_pe_weight_int_0_4_1;
                end
              end
            end
            if(when_MacArrayV2_l243_5) begin
              if(when_MacArrayV2_l245_5) begin
                if(_zz_38) begin
                  shadow_weight_fp_0_5 <= _zz_pe_weight_fp_0_5_1;
                end
                if(_zz_39) begin
                  shadow_weight_fp_1_5 <= _zz_pe_weight_fp_0_5_1;
                end
                if(_zz_40) begin
                  shadow_weight_fp_2_5 <= _zz_pe_weight_fp_0_5_1;
                end
                if(_zz_41) begin
                  shadow_weight_fp_3_5 <= _zz_pe_weight_fp_0_5_1;
                end
                if(_zz_42) begin
                  shadow_weight_fp_4_5 <= _zz_pe_weight_fp_0_5_1;
                end
                if(_zz_43) begin
                  shadow_weight_fp_5_5 <= _zz_pe_weight_fp_0_5_1;
                end
                if(_zz_44) begin
                  shadow_weight_fp_6_5 <= _zz_pe_weight_fp_0_5_1;
                end
                if(_zz_45) begin
                  shadow_weight_fp_7_5 <= _zz_pe_weight_fp_0_5_1;
                end
              end else begin
                if(_zz_47) begin
                  pe_weight_fp_0_5 <= _zz_pe_weight_fp_0_5_1;
                end
                if(_zz_48) begin
                  pe_weight_fp_1_5 <= _zz_pe_weight_fp_0_5_1;
                end
                if(_zz_49) begin
                  pe_weight_fp_2_5 <= _zz_pe_weight_fp_0_5_1;
                end
                if(_zz_50) begin
                  pe_weight_fp_3_5 <= _zz_pe_weight_fp_0_5_1;
                end
                if(_zz_51) begin
                  pe_weight_fp_4_5 <= _zz_pe_weight_fp_0_5_1;
                end
                if(_zz_52) begin
                  pe_weight_fp_5_5 <= _zz_pe_weight_fp_0_5_1;
                end
                if(_zz_53) begin
                  pe_weight_fp_6_5 <= _zz_pe_weight_fp_0_5_1;
                end
                if(_zz_54) begin
                  pe_weight_fp_7_5 <= _zz_pe_weight_fp_0_5_1;
                end
              end
            end else begin
              if(when_MacArrayV2_l252_5) begin
                if(_zz_56) begin
                  shadow_weight_int_0_5 <= _zz_pe_weight_int_0_5_1;
                end
                if(_zz_57) begin
                  shadow_weight_int_1_5 <= _zz_pe_weight_int_0_5_1;
                end
                if(_zz_58) begin
                  shadow_weight_int_2_5 <= _zz_pe_weight_int_0_5_1;
                end
                if(_zz_59) begin
                  shadow_weight_int_3_5 <= _zz_pe_weight_int_0_5_1;
                end
                if(_zz_60) begin
                  shadow_weight_int_4_5 <= _zz_pe_weight_int_0_5_1;
                end
                if(_zz_61) begin
                  shadow_weight_int_5_5 <= _zz_pe_weight_int_0_5_1;
                end
                if(_zz_62) begin
                  shadow_weight_int_6_5 <= _zz_pe_weight_int_0_5_1;
                end
                if(_zz_63) begin
                  shadow_weight_int_7_5 <= _zz_pe_weight_int_0_5_1;
                end
              end else begin
                if(_zz_65) begin
                  pe_weight_int_0_5 <= _zz_pe_weight_int_0_5_1;
                end
                if(_zz_66) begin
                  pe_weight_int_1_5 <= _zz_pe_weight_int_0_5_1;
                end
                if(_zz_67) begin
                  pe_weight_int_2_5 <= _zz_pe_weight_int_0_5_1;
                end
                if(_zz_68) begin
                  pe_weight_int_3_5 <= _zz_pe_weight_int_0_5_1;
                end
                if(_zz_69) begin
                  pe_weight_int_4_5 <= _zz_pe_weight_int_0_5_1;
                end
                if(_zz_70) begin
                  pe_weight_int_5_5 <= _zz_pe_weight_int_0_5_1;
                end
                if(_zz_71) begin
                  pe_weight_int_6_5 <= _zz_pe_weight_int_0_5_1;
                end
                if(_zz_72) begin
                  pe_weight_int_7_5 <= _zz_pe_weight_int_0_5_1;
                end
              end
            end
            if(when_MacArrayV2_l243_6) begin
              if(when_MacArrayV2_l245_6) begin
                if(_zz_38) begin
                  shadow_weight_fp_0_6 <= _zz_pe_weight_fp_0_6_1;
                end
                if(_zz_39) begin
                  shadow_weight_fp_1_6 <= _zz_pe_weight_fp_0_6_1;
                end
                if(_zz_40) begin
                  shadow_weight_fp_2_6 <= _zz_pe_weight_fp_0_6_1;
                end
                if(_zz_41) begin
                  shadow_weight_fp_3_6 <= _zz_pe_weight_fp_0_6_1;
                end
                if(_zz_42) begin
                  shadow_weight_fp_4_6 <= _zz_pe_weight_fp_0_6_1;
                end
                if(_zz_43) begin
                  shadow_weight_fp_5_6 <= _zz_pe_weight_fp_0_6_1;
                end
                if(_zz_44) begin
                  shadow_weight_fp_6_6 <= _zz_pe_weight_fp_0_6_1;
                end
                if(_zz_45) begin
                  shadow_weight_fp_7_6 <= _zz_pe_weight_fp_0_6_1;
                end
              end else begin
                if(_zz_47) begin
                  pe_weight_fp_0_6 <= _zz_pe_weight_fp_0_6_1;
                end
                if(_zz_48) begin
                  pe_weight_fp_1_6 <= _zz_pe_weight_fp_0_6_1;
                end
                if(_zz_49) begin
                  pe_weight_fp_2_6 <= _zz_pe_weight_fp_0_6_1;
                end
                if(_zz_50) begin
                  pe_weight_fp_3_6 <= _zz_pe_weight_fp_0_6_1;
                end
                if(_zz_51) begin
                  pe_weight_fp_4_6 <= _zz_pe_weight_fp_0_6_1;
                end
                if(_zz_52) begin
                  pe_weight_fp_5_6 <= _zz_pe_weight_fp_0_6_1;
                end
                if(_zz_53) begin
                  pe_weight_fp_6_6 <= _zz_pe_weight_fp_0_6_1;
                end
                if(_zz_54) begin
                  pe_weight_fp_7_6 <= _zz_pe_weight_fp_0_6_1;
                end
              end
            end else begin
              if(when_MacArrayV2_l252_6) begin
                if(_zz_56) begin
                  shadow_weight_int_0_6 <= _zz_pe_weight_int_0_6_1;
                end
                if(_zz_57) begin
                  shadow_weight_int_1_6 <= _zz_pe_weight_int_0_6_1;
                end
                if(_zz_58) begin
                  shadow_weight_int_2_6 <= _zz_pe_weight_int_0_6_1;
                end
                if(_zz_59) begin
                  shadow_weight_int_3_6 <= _zz_pe_weight_int_0_6_1;
                end
                if(_zz_60) begin
                  shadow_weight_int_4_6 <= _zz_pe_weight_int_0_6_1;
                end
                if(_zz_61) begin
                  shadow_weight_int_5_6 <= _zz_pe_weight_int_0_6_1;
                end
                if(_zz_62) begin
                  shadow_weight_int_6_6 <= _zz_pe_weight_int_0_6_1;
                end
                if(_zz_63) begin
                  shadow_weight_int_7_6 <= _zz_pe_weight_int_0_6_1;
                end
              end else begin
                if(_zz_65) begin
                  pe_weight_int_0_6 <= _zz_pe_weight_int_0_6_1;
                end
                if(_zz_66) begin
                  pe_weight_int_1_6 <= _zz_pe_weight_int_0_6_1;
                end
                if(_zz_67) begin
                  pe_weight_int_2_6 <= _zz_pe_weight_int_0_6_1;
                end
                if(_zz_68) begin
                  pe_weight_int_3_6 <= _zz_pe_weight_int_0_6_1;
                end
                if(_zz_69) begin
                  pe_weight_int_4_6 <= _zz_pe_weight_int_0_6_1;
                end
                if(_zz_70) begin
                  pe_weight_int_5_6 <= _zz_pe_weight_int_0_6_1;
                end
                if(_zz_71) begin
                  pe_weight_int_6_6 <= _zz_pe_weight_int_0_6_1;
                end
                if(_zz_72) begin
                  pe_weight_int_7_6 <= _zz_pe_weight_int_0_6_1;
                end
              end
            end
            if(when_MacArrayV2_l243_7) begin
              if(when_MacArrayV2_l245_7) begin
                if(_zz_38) begin
                  shadow_weight_fp_0_7 <= _zz_pe_weight_fp_0_7_1;
                end
                if(_zz_39) begin
                  shadow_weight_fp_1_7 <= _zz_pe_weight_fp_0_7_1;
                end
                if(_zz_40) begin
                  shadow_weight_fp_2_7 <= _zz_pe_weight_fp_0_7_1;
                end
                if(_zz_41) begin
                  shadow_weight_fp_3_7 <= _zz_pe_weight_fp_0_7_1;
                end
                if(_zz_42) begin
                  shadow_weight_fp_4_7 <= _zz_pe_weight_fp_0_7_1;
                end
                if(_zz_43) begin
                  shadow_weight_fp_5_7 <= _zz_pe_weight_fp_0_7_1;
                end
                if(_zz_44) begin
                  shadow_weight_fp_6_7 <= _zz_pe_weight_fp_0_7_1;
                end
                if(_zz_45) begin
                  shadow_weight_fp_7_7 <= _zz_pe_weight_fp_0_7_1;
                end
              end else begin
                if(_zz_47) begin
                  pe_weight_fp_0_7 <= _zz_pe_weight_fp_0_7_1;
                end
                if(_zz_48) begin
                  pe_weight_fp_1_7 <= _zz_pe_weight_fp_0_7_1;
                end
                if(_zz_49) begin
                  pe_weight_fp_2_7 <= _zz_pe_weight_fp_0_7_1;
                end
                if(_zz_50) begin
                  pe_weight_fp_3_7 <= _zz_pe_weight_fp_0_7_1;
                end
                if(_zz_51) begin
                  pe_weight_fp_4_7 <= _zz_pe_weight_fp_0_7_1;
                end
                if(_zz_52) begin
                  pe_weight_fp_5_7 <= _zz_pe_weight_fp_0_7_1;
                end
                if(_zz_53) begin
                  pe_weight_fp_6_7 <= _zz_pe_weight_fp_0_7_1;
                end
                if(_zz_54) begin
                  pe_weight_fp_7_7 <= _zz_pe_weight_fp_0_7_1;
                end
              end
            end else begin
              if(when_MacArrayV2_l252_7) begin
                if(_zz_56) begin
                  shadow_weight_int_0_7 <= _zz_pe_weight_int_0_7_1;
                end
                if(_zz_57) begin
                  shadow_weight_int_1_7 <= _zz_pe_weight_int_0_7_1;
                end
                if(_zz_58) begin
                  shadow_weight_int_2_7 <= _zz_pe_weight_int_0_7_1;
                end
                if(_zz_59) begin
                  shadow_weight_int_3_7 <= _zz_pe_weight_int_0_7_1;
                end
                if(_zz_60) begin
                  shadow_weight_int_4_7 <= _zz_pe_weight_int_0_7_1;
                end
                if(_zz_61) begin
                  shadow_weight_int_5_7 <= _zz_pe_weight_int_0_7_1;
                end
                if(_zz_62) begin
                  shadow_weight_int_6_7 <= _zz_pe_weight_int_0_7_1;
                end
                if(_zz_63) begin
                  shadow_weight_int_7_7 <= _zz_pe_weight_int_0_7_1;
                end
              end else begin
                if(_zz_65) begin
                  pe_weight_int_0_7 <= _zz_pe_weight_int_0_7_1;
                end
                if(_zz_66) begin
                  pe_weight_int_1_7 <= _zz_pe_weight_int_0_7_1;
                end
                if(_zz_67) begin
                  pe_weight_int_2_7 <= _zz_pe_weight_int_0_7_1;
                end
                if(_zz_68) begin
                  pe_weight_int_3_7 <= _zz_pe_weight_int_0_7_1;
                end
                if(_zz_69) begin
                  pe_weight_int_4_7 <= _zz_pe_weight_int_0_7_1;
                end
                if(_zz_70) begin
                  pe_weight_int_5_7 <= _zz_pe_weight_int_0_7_1;
                end
                if(_zz_71) begin
                  pe_weight_int_6_7 <= _zz_pe_weight_int_0_7_1;
                end
                if(_zz_72) begin
                  pe_weight_int_7_7 <= _zz_pe_weight_int_0_7_1;
                end
              end
            end
          end
          if(when_MacArrayV2_l264) begin
            accum_fp_0 <= _zz_accum_fp_0;
          end else begin
            accum_int_0 <= ($signed(accum_int_0) + $signed(_zz_accum_int_0));
          end
          if(when_MacArrayV2_l264_1) begin
            accum_fp_1 <= _zz_accum_fp_1;
          end else begin
            accum_int_1 <= ($signed(accum_int_1) + $signed(_zz_accum_int_1));
          end
          if(when_MacArrayV2_l264_2) begin
            accum_fp_2 <= _zz_accum_fp_2;
          end else begin
            accum_int_2 <= ($signed(accum_int_2) + $signed(_zz_accum_int_2));
          end
          if(when_MacArrayV2_l264_3) begin
            accum_fp_3 <= _zz_accum_fp_3;
          end else begin
            accum_int_3 <= ($signed(accum_int_3) + $signed(_zz_accum_int_3));
          end
          if(when_MacArrayV2_l264_4) begin
            accum_fp_4 <= _zz_accum_fp_4;
          end else begin
            accum_int_4 <= ($signed(accum_int_4) + $signed(_zz_accum_int_4));
          end
          if(when_MacArrayV2_l264_5) begin
            accum_fp_5 <= _zz_accum_fp_5;
          end else begin
            accum_int_5 <= ($signed(accum_int_5) + $signed(_zz_accum_int_5));
          end
          if(when_MacArrayV2_l264_6) begin
            accum_fp_6 <= _zz_accum_fp_6;
          end else begin
            accum_int_6 <= ($signed(accum_int_6) + $signed(_zz_accum_int_6));
          end
          if(when_MacArrayV2_l264_7) begin
            accum_fp_7 <= _zz_accum_fp_7;
          end else begin
            accum_int_7 <= ($signed(accum_int_7) + $signed(_zz_accum_int_7));
          end
          if(when_MacArrayV2_l279) begin
            colCnt <= 3'b000;
            if(when_MacArrayV2_l282) begin
              kRemain <= (kRemain - 14'h0001);
              activeBuf <= (! activeBuf);
              rowCnt <= 3'b000;
              state_1 <= State_LOAD_WEIGHT;
            end else begin
              if(lat_outmode) begin
                state_1 <= State_DEQUANT;
              end else begin
                state_1 <= State_DONE;
              end
            end
          end else begin
            colCnt <= (colCnt + 3'b001);
          end
        end
        State_DEQUANT : begin
          busy_reg <= 1'b1;
          result_fp16_reg_0 <= dequant_fp16_0;
          result_fp16_reg_1 <= dequant_fp16_1;
          result_fp16_reg_2 <= dequant_fp16_2;
          result_fp16_reg_3 <= dequant_fp16_3;
          result_fp16_reg_4 <= dequant_fp16_4;
          result_fp16_reg_5 <= dequant_fp16_5;
          result_fp16_reg_6 <= dequant_fp16_6;
          result_fp16_reg_7 <= dequant_fp16_7;
          state_1 <= State_DONE;
        end
        default : begin
          if(when_MacArrayV2_l311) begin
            result_raw_reg_0 <= {16'h0,_zz_result_raw_reg_0};
          end else begin
            result_raw_reg_0 <= accum_int_0;
          end
          if(when_MacArrayV2_l311_1) begin
            result_raw_reg_1 <= {16'h0,_zz_result_raw_reg_1};
          end else begin
            result_raw_reg_1 <= accum_int_1;
          end
          if(when_MacArrayV2_l311_2) begin
            result_raw_reg_2 <= {16'h0,_zz_result_raw_reg_2};
          end else begin
            result_raw_reg_2 <= accum_int_2;
          end
          if(when_MacArrayV2_l311_3) begin
            result_raw_reg_3 <= {16'h0,_zz_result_raw_reg_3};
          end else begin
            result_raw_reg_3 <= accum_int_3;
          end
          if(when_MacArrayV2_l311_4) begin
            result_raw_reg_4 <= {16'h0,_zz_result_raw_reg_4};
          end else begin
            result_raw_reg_4 <= accum_int_4;
          end
          if(when_MacArrayV2_l311_5) begin
            result_raw_reg_5 <= {16'h0,_zz_result_raw_reg_5};
          end else begin
            result_raw_reg_5 <= accum_int_5;
          end
          if(when_MacArrayV2_l311_6) begin
            result_raw_reg_6 <= {16'h0,_zz_result_raw_reg_6};
          end else begin
            result_raw_reg_6 <= accum_int_6;
          end
          if(when_MacArrayV2_l311_7) begin
            result_raw_reg_7 <= {16'h0,_zz_result_raw_reg_7};
          end else begin
            result_raw_reg_7 <= accum_int_7;
          end
          if(when_MacArrayV2_l319) begin
            result_fp16_reg_0 <= _zz_result_fp16_reg_0;
            result_fp16_reg_1 <= _zz_result_fp16_reg_1;
            result_fp16_reg_2 <= _zz_result_fp16_reg_2;
            result_fp16_reg_3 <= _zz_result_fp16_reg_3;
            result_fp16_reg_4 <= _zz_result_fp16_reg_4;
            result_fp16_reg_5 <= _zz_result_fp16_reg_5;
            result_fp16_reg_6 <= _zz_result_fp16_reg_6;
            result_fp16_reg_7 <= _zz_result_fp16_reg_7;
          end
          done_reg <= 1'b1;
          state_1 <= State_IDLE;
        end
      endcase
    end
  end


endmodule
