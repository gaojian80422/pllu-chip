// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : MacArrayV2
// Git hash  : bedfae7549fc6939b4891f5c382f73aa3d3c8402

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
  wire       [31:0]   _zz__zz_when_Fp16Ops_l398;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l404_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l404_2_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l404_2_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l404_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l404_3_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l404_3_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l404_4;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l404_4_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l404_4_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l398_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l398_2_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l398_2_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l398_2_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l404_5;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l404_5_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l404_5_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l404_5_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_2_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l123_2_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_7;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_10;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_11;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_13;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_14;
  wire       [4:0]    _zz__zz_dequant_fp16_0;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l398_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l404_8;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l404_8_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l404_8_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l404_9;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l404_9_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l404_9_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l404_10;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l404_10_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l404_10_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l398_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l398_5_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l398_5_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l398_5_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l404_11;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l404_11_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l404_11_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l404_11_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_5;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_5_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l123_5_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_1_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_1_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_1_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_1_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_1_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_1_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_1_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_1_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_1_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_1_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_1_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_1_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_1_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_1_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_1_15;
  wire       [4:0]    _zz__zz_dequant_fp16_1;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l398_6;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l404_14;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l404_14_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l404_14_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l404_15;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l404_15_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l404_15_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l404_16;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l404_16_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l404_16_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l398_8;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l398_8_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l398_8_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l398_8_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l404_17;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l404_17_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l404_17_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l404_17_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_8;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_8_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l123_8_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_2_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_2_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_2_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_2_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_2_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_2_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_2_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_2_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_2_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_2_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_2_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_2_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_2_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_2_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_2_15;
  wire       [4:0]    _zz__zz_dequant_fp16_2;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l398_9;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l404_20;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l404_20_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l404_20_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l404_21;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l404_21_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l404_21_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l404_22;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l404_22_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l404_22_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l398_11;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l398_11_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l398_11_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l398_11_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l404_23;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l404_23_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l404_23_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l404_23_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_11;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_11_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l123_11_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_3_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_3_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_3_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_3_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_3_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_3_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_3_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_3_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_3_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_3_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_3_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_3_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_3_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_3_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_3_15;
  wire       [4:0]    _zz__zz_dequant_fp16_3;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l398_12;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l404_26;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l404_26_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l404_26_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l404_27;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l404_27_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l404_27_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l404_28;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l404_28_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l404_28_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l398_14;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l398_14_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l398_14_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l398_14_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l404_29;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l404_29_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l404_29_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l404_29_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_14;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_14_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l123_14_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_4_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_4_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_4_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_4_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_4_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_4_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_4_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_4_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_4_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_4_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_4_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_4_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_4_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_4_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_4_15;
  wire       [4:0]    _zz__zz_dequant_fp16_4;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l398_15;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l404_32;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l404_32_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l404_32_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l404_33;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l404_33_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l404_33_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l404_34;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l404_34_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l404_34_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l398_17;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l398_17_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l398_17_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l398_17_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l404_35;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l404_35_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l404_35_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l404_35_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_17;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_17_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l123_17_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_5_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_5_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_5_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_5_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_5_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_5_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_5_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_5_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_5_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_5_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_5_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_5_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_5_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_5_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_5_15;
  wire       [4:0]    _zz__zz_dequant_fp16_5;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l398_18;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l404_38;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l404_38_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l404_38_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l404_39;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l404_39_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l404_39_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l404_40;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l404_40_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l404_40_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l398_20;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l398_20_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l398_20_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l398_20_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l404_41;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l404_41_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l404_41_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l404_41_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_20;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_20_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l123_20_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_6_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_6_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_6_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_6_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_6_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_6_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_6_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_6_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_6_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_6_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_6_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_6_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_6_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_6_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_6_15;
  wire       [4:0]    _zz__zz_dequant_fp16_6;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l398_21;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l404_44;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l404_44_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l404_44_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l404_45;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l404_45_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l404_45_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l404_46;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l404_46_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l404_46_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l398_23;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l398_23_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l398_23_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l398_23_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l404_47;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l404_47_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l404_47_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l404_47_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_23;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_23_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l123_23_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_7_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_7_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_7_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_7_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_7_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_7_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_7_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_7_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_7_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_7_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_7_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_7_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_7_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_7_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_7_15;
  wire       [4:0]    _zz__zz_dequant_fp16_7;
  wire       [3:0]    _zz__zz_pe_weight_int_0_0;
  wire       [3:0]    _zz__zz_pe_weight_int_0_1;
  wire       [3:0]    _zz__zz_pe_weight_int_0_2;
  wire       [3:0]    _zz__zz_pe_weight_int_0_3;
  wire       [3:0]    _zz__zz_pe_weight_int_0_4;
  wire       [3:0]    _zz__zz_pe_weight_int_0_5;
  wire       [3:0]    _zz__zz_pe_weight_int_0_6;
  wire       [3:0]    _zz__zz_pe_weight_int_0_7;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l78_40;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l78_40_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_26;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_26_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l123_26_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_8_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_8_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_8_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_8_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_8_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_8_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_8_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_8_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_8_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_8_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_8_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_8_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_8_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_8_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_8_15;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l188;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_2_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_2_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_2_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l300_1_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_1_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l300_1_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l306_8;
  wire       [4:0]    _zz__zz_accum_fp_0;
  wire       [31:0]   _zz_accum_int_0;
  wire       [63:0]   _zz_accum_int_0_1;
  wire       [31:0]   _zz_accum_int_0_2;
  wire       [7:0]    _zz_accum_int_0_3;
  reg        [7:0]    _zz_accum_int_0_4;
  reg        [7:0]    _zz_accum_int_0_5;
  wire       [31:0]   _zz_accum_int_0_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l78_43;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l78_43_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_29;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_29_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l123_29_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_9_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_9_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_9_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_9_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_9_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_9_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_9_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_9_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_9_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_9_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_9_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_9_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_9_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_9_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_9_15;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l188_4;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_5;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_5_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_5_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_5_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l300_3_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_3_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l300_3_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_1_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_1_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_1_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_1_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_1_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_1_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_1_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_1_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l306_1_9;
  wire       [4:0]    _zz__zz_accum_fp_1;
  wire       [31:0]   _zz_accum_int_1;
  wire       [63:0]   _zz_accum_int_1_1;
  wire       [31:0]   _zz_accum_int_1_2;
  wire       [7:0]    _zz_accum_int_1_3;
  reg        [7:0]    _zz_accum_int_1_4;
  reg        [7:0]    _zz_accum_int_1_5;
  wire       [31:0]   _zz_accum_int_1_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l78_46;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l78_46_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_32;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_32_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l123_32_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_10_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_10_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_10_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_10_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_10_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_10_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_10_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_10_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_10_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_10_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_10_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_10_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_10_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_10_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_10_15;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l188_8;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_8;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_8_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_8_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_8_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l300_5_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_5_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l300_5_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_2_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_2_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_2_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_2_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_2_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_2_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_2_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_2_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l306_2_9;
  wire       [4:0]    _zz__zz_accum_fp_2;
  wire       [31:0]   _zz_accum_int_2;
  wire       [63:0]   _zz_accum_int_2_1;
  wire       [31:0]   _zz_accum_int_2_2;
  wire       [7:0]    _zz_accum_int_2_3;
  reg        [7:0]    _zz_accum_int_2_4;
  reg        [7:0]    _zz_accum_int_2_5;
  wire       [31:0]   _zz_accum_int_2_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l78_49;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l78_49_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_35;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_35_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l123_35_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_11_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_11_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_11_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_11_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_11_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_11_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_11_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_11_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_11_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_11_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_11_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_11_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_11_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_11_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_11_15;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l188_12;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_11;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_11_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_11_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_11_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l300_7_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_7_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l300_7_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_3_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_3_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_3_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_3_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_3_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_3_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_3_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_3_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l306_3_9;
  wire       [4:0]    _zz__zz_accum_fp_3;
  wire       [31:0]   _zz_accum_int_3;
  wire       [63:0]   _zz_accum_int_3_1;
  wire       [31:0]   _zz_accum_int_3_2;
  wire       [7:0]    _zz_accum_int_3_3;
  reg        [7:0]    _zz_accum_int_3_4;
  reg        [7:0]    _zz_accum_int_3_5;
  wire       [31:0]   _zz_accum_int_3_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l78_52;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l78_52_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_38;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_38_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l123_38_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_12_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_12_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_12_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_12_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_12_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_12_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_12_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_12_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_12_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_12_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_12_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_12_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_12_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_12_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_12_15;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l188_16;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_14;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_14_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_14_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_14_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l300_9_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_9_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l300_9_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_4_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_4_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_4_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_4_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_4_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_4_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_4_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_4_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l306_4_9;
  wire       [4:0]    _zz__zz_accum_fp_4;
  wire       [31:0]   _zz_accum_int_4;
  wire       [63:0]   _zz_accum_int_4_1;
  wire       [31:0]   _zz_accum_int_4_2;
  wire       [7:0]    _zz_accum_int_4_3;
  reg        [7:0]    _zz_accum_int_4_4;
  reg        [7:0]    _zz_accum_int_4_5;
  wire       [31:0]   _zz_accum_int_4_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l78_55;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l78_55_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_41;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_41_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l123_41_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_13_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_13_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_13_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_13_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_13_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_13_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_13_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_13_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_13_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_13_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_13_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_13_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_13_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_13_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_13_15;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l188_20;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_17;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_17_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_17_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_17_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_11;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l300_11_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_11_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l300_11_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_5_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_5_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_5_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_5_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_5_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_5_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_5_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_5_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l306_5_9;
  wire       [4:0]    _zz__zz_accum_fp_5;
  wire       [31:0]   _zz_accum_int_5;
  wire       [63:0]   _zz_accum_int_5_1;
  wire       [31:0]   _zz_accum_int_5_2;
  wire       [7:0]    _zz_accum_int_5_3;
  reg        [7:0]    _zz_accum_int_5_4;
  reg        [7:0]    _zz_accum_int_5_5;
  wire       [31:0]   _zz_accum_int_5_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l78_58;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l78_58_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_44;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_44_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l123_44_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_14_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_14_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_14_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_14_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_14_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_14_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_14_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_14_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_14_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_14_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_14_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_14_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_14_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_14_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_14_15;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l188_24;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_20;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_20_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_20_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_20_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l300_13_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_13_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l300_13_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_6_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_6_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_6_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_6_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_6_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_6_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_6_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_6_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l306_6_9;
  wire       [4:0]    _zz__zz_accum_fp_6;
  wire       [31:0]   _zz_accum_int_6;
  wire       [63:0]   _zz_accum_int_6_1;
  wire       [31:0]   _zz_accum_int_6_2;
  wire       [7:0]    _zz_accum_int_6_3;
  reg        [7:0]    _zz_accum_int_6_4;
  reg        [7:0]    _zz_accum_int_6_5;
  wire       [31:0]   _zz_accum_int_6_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l78_61;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l78_61_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_47;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l123_47_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l123_47_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_15_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_15_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_15_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_15_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_15_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_15_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_15_7;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l130_15_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_15_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_15_10;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_15_11;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_15_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l130_15_13;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l130_15_14;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l188_28;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_23;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_23_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_23_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_23_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_15;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l300_15_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_15_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l300_15_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_7_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_7_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_7_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_7_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_7_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_7_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_7_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_7_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l306_7_9;
  wire       [4:0]    _zz__zz_accum_fp_7;
  wire       [31:0]   _zz_accum_int_7;
  wire       [63:0]   _zz_accum_int_7_1;
  wire       [31:0]   _zz_accum_int_7_2;
  wire       [7:0]    _zz_accum_int_7_3;
  reg        [7:0]    _zz_accum_int_7_4;
  reg        [7:0]    _zz_accum_int_7_5;
  wire       [31:0]   _zz_accum_int_7_6;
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
  reg        [15:0]   accum_fp_0;
  reg        [15:0]   accum_fp_1;
  reg        [15:0]   accum_fp_2;
  reg        [15:0]   accum_fp_3;
  reg        [15:0]   accum_fp_4;
  reg        [15:0]   accum_fp_5;
  reg        [15:0]   accum_fp_6;
  reg        [15:0]   accum_fp_7;
  reg        [15:0]   scale_regs_0;
  reg        [15:0]   scale_regs_1;
  reg        [15:0]   scale_regs_2;
  reg        [15:0]   scale_regs_3;
  reg        [15:0]   scale_regs_4;
  reg        [15:0]   scale_regs_5;
  reg        [15:0]   scale_regs_6;
  reg        [15:0]   scale_regs_7;
  reg        [7:0]    act_int4;
  wire                when_MacArrayV2_l122;
  wire                when_MacArrayV2_l122_1;
  wire                when_MacArrayV2_l122_2;
  wire                when_MacArrayV2_l122_3;
  wire                when_MacArrayV2_l122_4;
  wire                when_MacArrayV2_l122_5;
  wire                when_MacArrayV2_l122_6;
  wire                when_MacArrayV2_l122_7;
  reg        [7:0]    act_int8;
  wire                when_MacArrayV2_l138;
  wire                when_MacArrayV2_l138_1;
  wire                when_MacArrayV2_l138_2;
  wire                when_MacArrayV2_l138_3;
  wire                when_MacArrayV2_l138_4;
  wire                when_MacArrayV2_l138_5;
  wire                when_MacArrayV2_l138_6;
  wire                when_MacArrayV2_l138_7;
  reg        [15:0]   act_fp16;
  wire                when_MacArrayV2_l147;
  wire                when_MacArrayV2_l147_1;
  wire                when_MacArrayV2_l147_2;
  wire                when_MacArrayV2_l147_3;
  wire                when_MacArrayV2_l147_4;
  wire                when_MacArrayV2_l147_5;
  wire                when_MacArrayV2_l147_6;
  wire                when_MacArrayV2_l147_7;
  wire       [7:0]    act_int;
  wire       [15:0]   dequant_fp16_0;
  wire       [15:0]   dequant_fp16_1;
  wire       [15:0]   dequant_fp16_2;
  wire       [15:0]   dequant_fp16_3;
  wire       [15:0]   dequant_fp16_4;
  wire       [15:0]   dequant_fp16_5;
  wire       [15:0]   dequant_fp16_6;
  wire       [15:0]   dequant_fp16_7;
  reg        [15:0]   _zz_when_Fp16Ops_l78;
  wire                _zz_when_Fp16Ops_l78_1;
  wire       [31:0]   _zz_when_Fp16Ops_l398;
  wire                when_Fp16Ops_l378;
  wire       [15:0]   _zz_when_Fp16Ops_l329;
  wire                _zz_when_Fp16Ops_l404;
  wire       [15:0]   _zz_when_Fp16Ops_l329_1;
  wire       [7:0]    _zz_when_Fp16Ops_l329_2;
  wire                _zz_when_Fp16Ops_l329_3;
  wire       [7:0]    _zz_when_Fp16Ops_l329_4;
  wire       [3:0]    _zz_when_Fp16Ops_l329_5;
  wire                _zz_when_Fp16Ops_l329_6;
  wire       [3:0]    _zz_when_Fp16Ops_l329_7;
  reg        [2:0]    _zz_when_Fp16Ops_l404_1;
  wire                when_Fp16Ops_l329;
  wire                when_Fp16Ops_l331;
  wire                when_Fp16Ops_l333;
  wire                when_Fp16Ops_l335;
  wire       [3:0]    _zz_when_Fp16Ops_l404_2;
  wire       [4:0]    _zz_when_Fp16Ops_l404_3;
  wire       [5:0]    _zz_when_Fp16Ops_l404_4;
  wire       [31:0]   _zz_when_Fp16Ops_l398_1;
  wire       [10:0]   _zz_when_Fp16Ops_l398_2;
  wire                when_Fp16Ops_l398;
  wire       [6:0]    _zz_when_Fp16Ops_l404_5;
  reg        [9:0]    _zz_when_Fp16Ops_l78_2;
  wire                when_Fp16Ops_l404;
  wire                when_Fp16Ops_l407;
  wire       [15:0]   _zz_when_Fp16Ops_l78_3;
  wire       [15:0]   _zz_when_Fp16Ops_l78_4;
  reg        [15:0]   _zz_dequant_fp16_0;
  wire                _zz_dequant_fp16_0_1;
  wire                _zz_when_Fp16Ops_l80;
  wire                _zz_when_Fp16Ops_l80_1;
  wire                _zz_when_Fp16Ops_l80_2;
  wire                _zz_when_Fp16Ops_l80_3;
  wire                when_Fp16Ops_l78;
  wire       [21:0]   _zz_when_Fp16Ops_l110;
  wire                when_Fp16Ops_l110;
  reg        [9:0]    _zz_when_Fp16Ops_l123;
  reg                 _zz_when_Fp16Ops_l123_1;
  wire       [10:0]   _zz_when_Fp16Ops_l123_2;
  wire                when_Fp16Ops_l123;
  wire       [7:0]    _zz_when_Fp16Ops_l130;
  reg        [9:0]    _zz_dequant_fp16_0_2;
  wire                when_Fp16Ops_l130;
  wire                when_Fp16Ops_l132;
  wire                when_Fp16Ops_l80;
  wire                when_Fp16Ops_l82;
  wire                when_Fp16Ops_l84;
  reg        [15:0]   _zz_when_Fp16Ops_l78_5;
  wire                _zz_when_Fp16Ops_l78_6;
  wire       [31:0]   _zz_when_Fp16Ops_l398_3;
  wire                when_Fp16Ops_l378_1;
  wire       [15:0]   _zz_when_Fp16Ops_l329_8;
  wire                _zz_when_Fp16Ops_l404_6;
  wire       [15:0]   _zz_when_Fp16Ops_l329_9;
  wire       [7:0]    _zz_when_Fp16Ops_l329_10;
  wire                _zz_when_Fp16Ops_l329_11;
  wire       [7:0]    _zz_when_Fp16Ops_l329_12;
  wire       [3:0]    _zz_when_Fp16Ops_l329_13;
  wire                _zz_when_Fp16Ops_l329_14;
  wire       [3:0]    _zz_when_Fp16Ops_l329_15;
  reg        [2:0]    _zz_when_Fp16Ops_l404_7;
  wire                when_Fp16Ops_l329_1;
  wire                when_Fp16Ops_l331_1;
  wire                when_Fp16Ops_l333_1;
  wire                when_Fp16Ops_l335_1;
  wire       [3:0]    _zz_when_Fp16Ops_l404_8;
  wire       [4:0]    _zz_when_Fp16Ops_l404_9;
  wire       [5:0]    _zz_when_Fp16Ops_l404_10;
  wire       [31:0]   _zz_when_Fp16Ops_l398_4;
  wire       [10:0]   _zz_when_Fp16Ops_l398_5;
  wire                when_Fp16Ops_l398_1;
  wire       [6:0]    _zz_when_Fp16Ops_l404_11;
  reg        [9:0]    _zz_when_Fp16Ops_l78_7;
  wire                when_Fp16Ops_l404_1;
  wire                when_Fp16Ops_l407_1;
  wire       [15:0]   _zz_when_Fp16Ops_l78_8;
  wire       [15:0]   _zz_when_Fp16Ops_l78_9;
  reg        [15:0]   _zz_dequant_fp16_1;
  wire                _zz_dequant_fp16_1_1;
  wire                _zz_when_Fp16Ops_l80_4;
  wire                _zz_when_Fp16Ops_l80_5;
  wire                _zz_when_Fp16Ops_l80_6;
  wire                _zz_when_Fp16Ops_l80_7;
  wire                when_Fp16Ops_l78_1;
  wire       [21:0]   _zz_when_Fp16Ops_l110_1;
  wire                when_Fp16Ops_l110_1;
  reg        [9:0]    _zz_when_Fp16Ops_l123_3;
  reg                 _zz_when_Fp16Ops_l123_4;
  wire       [10:0]   _zz_when_Fp16Ops_l123_5;
  wire                when_Fp16Ops_l123_1;
  wire       [7:0]    _zz_when_Fp16Ops_l130_1;
  reg        [9:0]    _zz_dequant_fp16_1_2;
  wire                when_Fp16Ops_l130_1;
  wire                when_Fp16Ops_l132_1;
  wire                when_Fp16Ops_l80_1;
  wire                when_Fp16Ops_l82_1;
  wire                when_Fp16Ops_l84_1;
  reg        [15:0]   _zz_when_Fp16Ops_l78_10;
  wire                _zz_when_Fp16Ops_l78_11;
  wire       [31:0]   _zz_when_Fp16Ops_l398_6;
  wire                when_Fp16Ops_l378_2;
  wire       [15:0]   _zz_when_Fp16Ops_l329_16;
  wire                _zz_when_Fp16Ops_l404_12;
  wire       [15:0]   _zz_when_Fp16Ops_l329_17;
  wire       [7:0]    _zz_when_Fp16Ops_l329_18;
  wire                _zz_when_Fp16Ops_l329_19;
  wire       [7:0]    _zz_when_Fp16Ops_l329_20;
  wire       [3:0]    _zz_when_Fp16Ops_l329_21;
  wire                _zz_when_Fp16Ops_l329_22;
  wire       [3:0]    _zz_when_Fp16Ops_l329_23;
  reg        [2:0]    _zz_when_Fp16Ops_l404_13;
  wire                when_Fp16Ops_l329_2;
  wire                when_Fp16Ops_l331_2;
  wire                when_Fp16Ops_l333_2;
  wire                when_Fp16Ops_l335_2;
  wire       [3:0]    _zz_when_Fp16Ops_l404_14;
  wire       [4:0]    _zz_when_Fp16Ops_l404_15;
  wire       [5:0]    _zz_when_Fp16Ops_l404_16;
  wire       [31:0]   _zz_when_Fp16Ops_l398_7;
  wire       [10:0]   _zz_when_Fp16Ops_l398_8;
  wire                when_Fp16Ops_l398_2;
  wire       [6:0]    _zz_when_Fp16Ops_l404_17;
  reg        [9:0]    _zz_when_Fp16Ops_l78_12;
  wire                when_Fp16Ops_l404_2;
  wire                when_Fp16Ops_l407_2;
  wire       [15:0]   _zz_when_Fp16Ops_l78_13;
  wire       [15:0]   _zz_when_Fp16Ops_l78_14;
  reg        [15:0]   _zz_dequant_fp16_2;
  wire                _zz_dequant_fp16_2_1;
  wire                _zz_when_Fp16Ops_l80_8;
  wire                _zz_when_Fp16Ops_l80_9;
  wire                _zz_when_Fp16Ops_l80_10;
  wire                _zz_when_Fp16Ops_l80_11;
  wire                when_Fp16Ops_l78_2;
  wire       [21:0]   _zz_when_Fp16Ops_l110_2;
  wire                when_Fp16Ops_l110_2;
  reg        [9:0]    _zz_when_Fp16Ops_l123_6;
  reg                 _zz_when_Fp16Ops_l123_7;
  wire       [10:0]   _zz_when_Fp16Ops_l123_8;
  wire                when_Fp16Ops_l123_2;
  wire       [7:0]    _zz_when_Fp16Ops_l130_2;
  reg        [9:0]    _zz_dequant_fp16_2_2;
  wire                when_Fp16Ops_l130_2;
  wire                when_Fp16Ops_l132_2;
  wire                when_Fp16Ops_l80_2;
  wire                when_Fp16Ops_l82_2;
  wire                when_Fp16Ops_l84_2;
  reg        [15:0]   _zz_when_Fp16Ops_l78_15;
  wire                _zz_when_Fp16Ops_l78_16;
  wire       [31:0]   _zz_when_Fp16Ops_l398_9;
  wire                when_Fp16Ops_l378_3;
  wire       [15:0]   _zz_when_Fp16Ops_l329_24;
  wire                _zz_when_Fp16Ops_l404_18;
  wire       [15:0]   _zz_when_Fp16Ops_l329_25;
  wire       [7:0]    _zz_when_Fp16Ops_l329_26;
  wire                _zz_when_Fp16Ops_l329_27;
  wire       [7:0]    _zz_when_Fp16Ops_l329_28;
  wire       [3:0]    _zz_when_Fp16Ops_l329_29;
  wire                _zz_when_Fp16Ops_l329_30;
  wire       [3:0]    _zz_when_Fp16Ops_l329_31;
  reg        [2:0]    _zz_when_Fp16Ops_l404_19;
  wire                when_Fp16Ops_l329_3;
  wire                when_Fp16Ops_l331_3;
  wire                when_Fp16Ops_l333_3;
  wire                when_Fp16Ops_l335_3;
  wire       [3:0]    _zz_when_Fp16Ops_l404_20;
  wire       [4:0]    _zz_when_Fp16Ops_l404_21;
  wire       [5:0]    _zz_when_Fp16Ops_l404_22;
  wire       [31:0]   _zz_when_Fp16Ops_l398_10;
  wire       [10:0]   _zz_when_Fp16Ops_l398_11;
  wire                when_Fp16Ops_l398_3;
  wire       [6:0]    _zz_when_Fp16Ops_l404_23;
  reg        [9:0]    _zz_when_Fp16Ops_l78_17;
  wire                when_Fp16Ops_l404_3;
  wire                when_Fp16Ops_l407_3;
  wire       [15:0]   _zz_when_Fp16Ops_l78_18;
  wire       [15:0]   _zz_when_Fp16Ops_l78_19;
  reg        [15:0]   _zz_dequant_fp16_3;
  wire                _zz_dequant_fp16_3_1;
  wire                _zz_when_Fp16Ops_l80_12;
  wire                _zz_when_Fp16Ops_l80_13;
  wire                _zz_when_Fp16Ops_l80_14;
  wire                _zz_when_Fp16Ops_l80_15;
  wire                when_Fp16Ops_l78_3;
  wire       [21:0]   _zz_when_Fp16Ops_l110_3;
  wire                when_Fp16Ops_l110_3;
  reg        [9:0]    _zz_when_Fp16Ops_l123_9;
  reg                 _zz_when_Fp16Ops_l123_10;
  wire       [10:0]   _zz_when_Fp16Ops_l123_11;
  wire                when_Fp16Ops_l123_3;
  wire       [7:0]    _zz_when_Fp16Ops_l130_3;
  reg        [9:0]    _zz_dequant_fp16_3_2;
  wire                when_Fp16Ops_l130_3;
  wire                when_Fp16Ops_l132_3;
  wire                when_Fp16Ops_l80_3;
  wire                when_Fp16Ops_l82_3;
  wire                when_Fp16Ops_l84_3;
  reg        [15:0]   _zz_when_Fp16Ops_l78_20;
  wire                _zz_when_Fp16Ops_l78_21;
  wire       [31:0]   _zz_when_Fp16Ops_l398_12;
  wire                when_Fp16Ops_l378_4;
  wire       [15:0]   _zz_when_Fp16Ops_l329_32;
  wire                _zz_when_Fp16Ops_l404_24;
  wire       [15:0]   _zz_when_Fp16Ops_l329_33;
  wire       [7:0]    _zz_when_Fp16Ops_l329_34;
  wire                _zz_when_Fp16Ops_l329_35;
  wire       [7:0]    _zz_when_Fp16Ops_l329_36;
  wire       [3:0]    _zz_when_Fp16Ops_l329_37;
  wire                _zz_when_Fp16Ops_l329_38;
  wire       [3:0]    _zz_when_Fp16Ops_l329_39;
  reg        [2:0]    _zz_when_Fp16Ops_l404_25;
  wire                when_Fp16Ops_l329_4;
  wire                when_Fp16Ops_l331_4;
  wire                when_Fp16Ops_l333_4;
  wire                when_Fp16Ops_l335_4;
  wire       [3:0]    _zz_when_Fp16Ops_l404_26;
  wire       [4:0]    _zz_when_Fp16Ops_l404_27;
  wire       [5:0]    _zz_when_Fp16Ops_l404_28;
  wire       [31:0]   _zz_when_Fp16Ops_l398_13;
  wire       [10:0]   _zz_when_Fp16Ops_l398_14;
  wire                when_Fp16Ops_l398_4;
  wire       [6:0]    _zz_when_Fp16Ops_l404_29;
  reg        [9:0]    _zz_when_Fp16Ops_l78_22;
  wire                when_Fp16Ops_l404_4;
  wire                when_Fp16Ops_l407_4;
  wire       [15:0]   _zz_when_Fp16Ops_l78_23;
  wire       [15:0]   _zz_when_Fp16Ops_l78_24;
  reg        [15:0]   _zz_dequant_fp16_4;
  wire                _zz_dequant_fp16_4_1;
  wire                _zz_when_Fp16Ops_l80_16;
  wire                _zz_when_Fp16Ops_l80_17;
  wire                _zz_when_Fp16Ops_l80_18;
  wire                _zz_when_Fp16Ops_l80_19;
  wire                when_Fp16Ops_l78_4;
  wire       [21:0]   _zz_when_Fp16Ops_l110_4;
  wire                when_Fp16Ops_l110_4;
  reg        [9:0]    _zz_when_Fp16Ops_l123_12;
  reg                 _zz_when_Fp16Ops_l123_13;
  wire       [10:0]   _zz_when_Fp16Ops_l123_14;
  wire                when_Fp16Ops_l123_4;
  wire       [7:0]    _zz_when_Fp16Ops_l130_4;
  reg        [9:0]    _zz_dequant_fp16_4_2;
  wire                when_Fp16Ops_l130_4;
  wire                when_Fp16Ops_l132_4;
  wire                when_Fp16Ops_l80_4;
  wire                when_Fp16Ops_l82_4;
  wire                when_Fp16Ops_l84_4;
  reg        [15:0]   _zz_when_Fp16Ops_l78_25;
  wire                _zz_when_Fp16Ops_l78_26;
  wire       [31:0]   _zz_when_Fp16Ops_l398_15;
  wire                when_Fp16Ops_l378_5;
  wire       [15:0]   _zz_when_Fp16Ops_l329_40;
  wire                _zz_when_Fp16Ops_l404_30;
  wire       [15:0]   _zz_when_Fp16Ops_l329_41;
  wire       [7:0]    _zz_when_Fp16Ops_l329_42;
  wire                _zz_when_Fp16Ops_l329_43;
  wire       [7:0]    _zz_when_Fp16Ops_l329_44;
  wire       [3:0]    _zz_when_Fp16Ops_l329_45;
  wire                _zz_when_Fp16Ops_l329_46;
  wire       [3:0]    _zz_when_Fp16Ops_l329_47;
  reg        [2:0]    _zz_when_Fp16Ops_l404_31;
  wire                when_Fp16Ops_l329_5;
  wire                when_Fp16Ops_l331_5;
  wire                when_Fp16Ops_l333_5;
  wire                when_Fp16Ops_l335_5;
  wire       [3:0]    _zz_when_Fp16Ops_l404_32;
  wire       [4:0]    _zz_when_Fp16Ops_l404_33;
  wire       [5:0]    _zz_when_Fp16Ops_l404_34;
  wire       [31:0]   _zz_when_Fp16Ops_l398_16;
  wire       [10:0]   _zz_when_Fp16Ops_l398_17;
  wire                when_Fp16Ops_l398_5;
  wire       [6:0]    _zz_when_Fp16Ops_l404_35;
  reg        [9:0]    _zz_when_Fp16Ops_l78_27;
  wire                when_Fp16Ops_l404_5;
  wire                when_Fp16Ops_l407_5;
  wire       [15:0]   _zz_when_Fp16Ops_l78_28;
  wire       [15:0]   _zz_when_Fp16Ops_l78_29;
  reg        [15:0]   _zz_dequant_fp16_5;
  wire                _zz_dequant_fp16_5_1;
  wire                _zz_when_Fp16Ops_l80_20;
  wire                _zz_when_Fp16Ops_l80_21;
  wire                _zz_when_Fp16Ops_l80_22;
  wire                _zz_when_Fp16Ops_l80_23;
  wire                when_Fp16Ops_l78_5;
  wire       [21:0]   _zz_when_Fp16Ops_l110_5;
  wire                when_Fp16Ops_l110_5;
  reg        [9:0]    _zz_when_Fp16Ops_l123_15;
  reg                 _zz_when_Fp16Ops_l123_16;
  wire       [10:0]   _zz_when_Fp16Ops_l123_17;
  wire                when_Fp16Ops_l123_5;
  wire       [7:0]    _zz_when_Fp16Ops_l130_5;
  reg        [9:0]    _zz_dequant_fp16_5_2;
  wire                when_Fp16Ops_l130_5;
  wire                when_Fp16Ops_l132_5;
  wire                when_Fp16Ops_l80_5;
  wire                when_Fp16Ops_l82_5;
  wire                when_Fp16Ops_l84_5;
  reg        [15:0]   _zz_when_Fp16Ops_l78_30;
  wire                _zz_when_Fp16Ops_l78_31;
  wire       [31:0]   _zz_when_Fp16Ops_l398_18;
  wire                when_Fp16Ops_l378_6;
  wire       [15:0]   _zz_when_Fp16Ops_l329_48;
  wire                _zz_when_Fp16Ops_l404_36;
  wire       [15:0]   _zz_when_Fp16Ops_l329_49;
  wire       [7:0]    _zz_when_Fp16Ops_l329_50;
  wire                _zz_when_Fp16Ops_l329_51;
  wire       [7:0]    _zz_when_Fp16Ops_l329_52;
  wire       [3:0]    _zz_when_Fp16Ops_l329_53;
  wire                _zz_when_Fp16Ops_l329_54;
  wire       [3:0]    _zz_when_Fp16Ops_l329_55;
  reg        [2:0]    _zz_when_Fp16Ops_l404_37;
  wire                when_Fp16Ops_l329_6;
  wire                when_Fp16Ops_l331_6;
  wire                when_Fp16Ops_l333_6;
  wire                when_Fp16Ops_l335_6;
  wire       [3:0]    _zz_when_Fp16Ops_l404_38;
  wire       [4:0]    _zz_when_Fp16Ops_l404_39;
  wire       [5:0]    _zz_when_Fp16Ops_l404_40;
  wire       [31:0]   _zz_when_Fp16Ops_l398_19;
  wire       [10:0]   _zz_when_Fp16Ops_l398_20;
  wire                when_Fp16Ops_l398_6;
  wire       [6:0]    _zz_when_Fp16Ops_l404_41;
  reg        [9:0]    _zz_when_Fp16Ops_l78_32;
  wire                when_Fp16Ops_l404_6;
  wire                when_Fp16Ops_l407_6;
  wire       [15:0]   _zz_when_Fp16Ops_l78_33;
  wire       [15:0]   _zz_when_Fp16Ops_l78_34;
  reg        [15:0]   _zz_dequant_fp16_6;
  wire                _zz_dequant_fp16_6_1;
  wire                _zz_when_Fp16Ops_l80_24;
  wire                _zz_when_Fp16Ops_l80_25;
  wire                _zz_when_Fp16Ops_l80_26;
  wire                _zz_when_Fp16Ops_l80_27;
  wire                when_Fp16Ops_l78_6;
  wire       [21:0]   _zz_when_Fp16Ops_l110_6;
  wire                when_Fp16Ops_l110_6;
  reg        [9:0]    _zz_when_Fp16Ops_l123_18;
  reg                 _zz_when_Fp16Ops_l123_19;
  wire       [10:0]   _zz_when_Fp16Ops_l123_20;
  wire                when_Fp16Ops_l123_6;
  wire       [7:0]    _zz_when_Fp16Ops_l130_6;
  reg        [9:0]    _zz_dequant_fp16_6_2;
  wire                when_Fp16Ops_l130_6;
  wire                when_Fp16Ops_l132_6;
  wire                when_Fp16Ops_l80_6;
  wire                when_Fp16Ops_l82_6;
  wire                when_Fp16Ops_l84_6;
  reg        [15:0]   _zz_when_Fp16Ops_l78_35;
  wire                _zz_when_Fp16Ops_l78_36;
  wire       [31:0]   _zz_when_Fp16Ops_l398_21;
  wire                when_Fp16Ops_l378_7;
  wire       [15:0]   _zz_when_Fp16Ops_l329_56;
  wire                _zz_when_Fp16Ops_l404_42;
  wire       [15:0]   _zz_when_Fp16Ops_l329_57;
  wire       [7:0]    _zz_when_Fp16Ops_l329_58;
  wire                _zz_when_Fp16Ops_l329_59;
  wire       [7:0]    _zz_when_Fp16Ops_l329_60;
  wire       [3:0]    _zz_when_Fp16Ops_l329_61;
  wire                _zz_when_Fp16Ops_l329_62;
  wire       [3:0]    _zz_when_Fp16Ops_l329_63;
  reg        [2:0]    _zz_when_Fp16Ops_l404_43;
  wire                when_Fp16Ops_l329_7;
  wire                when_Fp16Ops_l331_7;
  wire                when_Fp16Ops_l333_7;
  wire                when_Fp16Ops_l335_7;
  wire       [3:0]    _zz_when_Fp16Ops_l404_44;
  wire       [4:0]    _zz_when_Fp16Ops_l404_45;
  wire       [5:0]    _zz_when_Fp16Ops_l404_46;
  wire       [31:0]   _zz_when_Fp16Ops_l398_22;
  wire       [10:0]   _zz_when_Fp16Ops_l398_23;
  wire                when_Fp16Ops_l398_7;
  wire       [6:0]    _zz_when_Fp16Ops_l404_47;
  reg        [9:0]    _zz_when_Fp16Ops_l78_37;
  wire                when_Fp16Ops_l404_7;
  wire                when_Fp16Ops_l407_7;
  wire       [15:0]   _zz_when_Fp16Ops_l78_38;
  wire       [15:0]   _zz_when_Fp16Ops_l78_39;
  reg        [15:0]   _zz_dequant_fp16_7;
  wire                _zz_dequant_fp16_7_1;
  wire                _zz_when_Fp16Ops_l80_28;
  wire                _zz_when_Fp16Ops_l80_29;
  wire                _zz_when_Fp16Ops_l80_30;
  wire                _zz_when_Fp16Ops_l80_31;
  wire                when_Fp16Ops_l78_7;
  wire       [21:0]   _zz_when_Fp16Ops_l110_7;
  wire                when_Fp16Ops_l110_7;
  reg        [9:0]    _zz_when_Fp16Ops_l123_21;
  reg                 _zz_when_Fp16Ops_l123_22;
  wire       [10:0]   _zz_when_Fp16Ops_l123_23;
  wire                when_Fp16Ops_l123_7;
  wire       [7:0]    _zz_when_Fp16Ops_l130_7;
  reg        [9:0]    _zz_dequant_fp16_7_2;
  wire                when_Fp16Ops_l130_7;
  wire                when_Fp16Ops_l132_7;
  wire                when_Fp16Ops_l80_7;
  wire                when_Fp16Ops_l82_7;
  wire                when_Fp16Ops_l84_7;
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
  wire                when_MacArrayV2_l190;
  wire                when_MacArrayV2_l209;
  wire       [15:0]   _zz_pe_weight_fp_0_0;
  wire                when_MacArrayV2_l211;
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
  wire                when_MacArrayV2_l218;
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
  wire                when_MacArrayV2_l209_1;
  wire       [15:0]   _zz_pe_weight_fp_0_1;
  wire                when_MacArrayV2_l211_1;
  wire       [7:0]    _zz_pe_weight_int_0_1;
  wire                when_MacArrayV2_l218_1;
  wire                when_MacArrayV2_l209_2;
  wire       [15:0]   _zz_pe_weight_fp_0_2;
  wire                when_MacArrayV2_l211_2;
  wire       [7:0]    _zz_pe_weight_int_0_2;
  wire                when_MacArrayV2_l218_2;
  wire                when_MacArrayV2_l209_3;
  wire       [15:0]   _zz_pe_weight_fp_0_3;
  wire                when_MacArrayV2_l211_3;
  wire       [7:0]    _zz_pe_weight_int_0_3;
  wire                when_MacArrayV2_l218_3;
  wire                when_MacArrayV2_l209_4;
  wire       [15:0]   _zz_pe_weight_fp_0_4;
  wire                when_MacArrayV2_l211_4;
  wire       [7:0]    _zz_pe_weight_int_0_4;
  wire                when_MacArrayV2_l218_4;
  wire                when_MacArrayV2_l209_5;
  wire       [15:0]   _zz_pe_weight_fp_0_5;
  wire                when_MacArrayV2_l211_5;
  wire       [7:0]    _zz_pe_weight_int_0_5;
  wire                when_MacArrayV2_l218_5;
  wire                when_MacArrayV2_l209_6;
  wire       [15:0]   _zz_pe_weight_fp_0_6;
  wire                when_MacArrayV2_l211_6;
  wire       [7:0]    _zz_pe_weight_int_0_6;
  wire                when_MacArrayV2_l218_6;
  wire                when_MacArrayV2_l209_7;
  wire       [15:0]   _zz_pe_weight_fp_0_7;
  wire                when_MacArrayV2_l211_7;
  wire       [7:0]    _zz_pe_weight_int_0_7;
  wire                when_MacArrayV2_l218_7;
  wire                when_MacArrayV2_l226;
  wire                when_MacArrayV2_l240;
  wire       [15:0]   _zz_when_Fp16Ops_l78_40;
  wire       [15:0]   _zz_when_Fp16Ops_l78_41;
  wire       [15:0]   _zz_when_Fp16Ops_l78_42;
  reg        [15:0]   _zz_when_Fp16Ops_l188;
  wire                _zz_when_Fp16Ops_l188_1;
  wire                _zz_when_Fp16Ops_l80_32;
  wire                _zz_when_Fp16Ops_l80_33;
  wire                _zz_when_Fp16Ops_l80_34;
  wire                _zz_when_Fp16Ops_l80_35;
  wire                when_Fp16Ops_l78_8;
  wire       [21:0]   _zz_when_Fp16Ops_l110_8;
  wire                when_Fp16Ops_l110_8;
  reg        [9:0]    _zz_when_Fp16Ops_l123_24;
  reg                 _zz_when_Fp16Ops_l123_25;
  wire       [10:0]   _zz_when_Fp16Ops_l123_26;
  wire                when_Fp16Ops_l123_8;
  wire       [7:0]    _zz_when_Fp16Ops_l130_8;
  reg        [9:0]    _zz_when_Fp16Ops_l188_2;
  wire                when_Fp16Ops_l130_8;
  wire                when_Fp16Ops_l132_8;
  wire                when_Fp16Ops_l80_8;
  wire                when_Fp16Ops_l82_8;
  wire                when_Fp16Ops_l84_8;
  wire       [15:0]   _zz_when_Fp16Ops_l186;
  wire       [15:0]   _zz_when_Fp16Ops_l188_3;
  reg        [15:0]   _zz_accum_fp_0;
  wire                _zz_when_Fp16Ops_l175;
  wire                _zz_when_Fp16Ops_l175_1;
  wire       [4:0]    _zz_when_Fp16Ops_l215;
  wire       [4:0]    _zz_when_Fp16Ops_l215_1;
  wire                when_Fp16Ops_l186;
  wire                when_Fp16Ops_l188;
  wire                when_Fp16Ops_l180;
  wire                when_Fp16Ops_l182;
  wire                when_Fp16Ops_l172;
  wire                when_Fp16Ops_l175;
  wire       [10:0]   _zz_when_Fp16Ops_l226;
  wire       [10:0]   _zz_when_Fp16Ops_l226_1;
  wire                _zz_when_Fp16Ops_l226_2;
  wire                _zz_when_Fp16Ops_l226_3;
  wire       [4:0]    _zz_when_Fp16Ops_l215_2;
  wire       [4:0]    _zz_when_Fp16Ops_l215_3;
  wire       [12:0]   _zz_when_Fp16Ops_l234;
  reg        [12:0]   _zz_when_Fp16Ops_l234_1;
  wire                when_Fp16Ops_l215;
  wire                when_Fp16Ops_l226;
  reg        [13:0]   _zz_when_Fp16Ops_l234_2;
  wire                when_Fp16Ops_l234;
  reg        [3:0]    switch_Fp16Ops_l274;
  wire                when_Fp16Ops_l246;
  wire                when_Fp16Ops_l247;
  wire                when_Fp16Ops_l248;
  wire                when_Fp16Ops_l249;
  wire                when_Fp16Ops_l250;
  wire                when_Fp16Ops_l251;
  wire                when_Fp16Ops_l252;
  wire                when_Fp16Ops_l253;
  wire                when_Fp16Ops_l254;
  wire                when_Fp16Ops_l255;
  wire                when_Fp16Ops_l256;
  wire                when_Fp16Ops_l257;
  wire                when_Fp16Ops_l258;
  reg        [13:0]   _zz_when_Fp16Ops_l300;
  wire       [10:0]   _zz_when_Fp16Ops_l300_1;
  wire                when_Fp16Ops_l300;
  wire       [7:0]    _zz_when_Fp16Ops_l306;
  reg        [9:0]    _zz_accum_fp_0_1;
  wire                when_Fp16Ops_l306;
  wire                when_Fp16Ops_l308;
  wire                when_Fp16Ops_l174;
  wire                when_Fp16Ops_l184;
  wire                when_MacArrayV2_l240_1;
  wire       [15:0]   _zz_when_Fp16Ops_l78_43;
  wire       [15:0]   _zz_when_Fp16Ops_l78_44;
  wire       [15:0]   _zz_when_Fp16Ops_l78_45;
  reg        [15:0]   _zz_when_Fp16Ops_l188_4;
  wire                _zz_when_Fp16Ops_l188_5;
  wire                _zz_when_Fp16Ops_l80_36;
  wire                _zz_when_Fp16Ops_l80_37;
  wire                _zz_when_Fp16Ops_l80_38;
  wire                _zz_when_Fp16Ops_l80_39;
  wire                when_Fp16Ops_l78_9;
  wire       [21:0]   _zz_when_Fp16Ops_l110_9;
  wire                when_Fp16Ops_l110_9;
  reg        [9:0]    _zz_when_Fp16Ops_l123_27;
  reg                 _zz_when_Fp16Ops_l123_28;
  wire       [10:0]   _zz_when_Fp16Ops_l123_29;
  wire                when_Fp16Ops_l123_9;
  wire       [7:0]    _zz_when_Fp16Ops_l130_9;
  reg        [9:0]    _zz_when_Fp16Ops_l188_6;
  wire                when_Fp16Ops_l130_9;
  wire                when_Fp16Ops_l132_9;
  wire                when_Fp16Ops_l80_9;
  wire                when_Fp16Ops_l82_9;
  wire                when_Fp16Ops_l84_9;
  wire       [15:0]   _zz_when_Fp16Ops_l186_1;
  wire       [15:0]   _zz_when_Fp16Ops_l188_7;
  reg        [15:0]   _zz_accum_fp_1;
  wire                _zz_when_Fp16Ops_l175_2;
  wire                _zz_when_Fp16Ops_l175_3;
  wire       [4:0]    _zz_when_Fp16Ops_l215_4;
  wire       [4:0]    _zz_when_Fp16Ops_l215_5;
  wire                when_Fp16Ops_l186_1;
  wire                when_Fp16Ops_l188_1;
  wire                when_Fp16Ops_l180_1;
  wire                when_Fp16Ops_l182_1;
  wire                when_Fp16Ops_l172_1;
  wire                when_Fp16Ops_l175_1;
  wire       [10:0]   _zz_when_Fp16Ops_l226_4;
  wire       [10:0]   _zz_when_Fp16Ops_l226_5;
  wire                _zz_when_Fp16Ops_l226_6;
  wire                _zz_when_Fp16Ops_l226_7;
  wire       [4:0]    _zz_when_Fp16Ops_l215_6;
  wire       [4:0]    _zz_when_Fp16Ops_l215_7;
  wire       [12:0]   _zz_when_Fp16Ops_l234_3;
  reg        [12:0]   _zz_when_Fp16Ops_l234_4;
  wire                when_Fp16Ops_l215_1;
  wire                when_Fp16Ops_l226_1;
  reg        [13:0]   _zz_when_Fp16Ops_l234_5;
  wire                when_Fp16Ops_l234_1;
  reg        [3:0]    switch_Fp16Ops_l274_1;
  wire                when_Fp16Ops_l246_1;
  wire                when_Fp16Ops_l247_1;
  wire                when_Fp16Ops_l248_1;
  wire                when_Fp16Ops_l249_1;
  wire                when_Fp16Ops_l250_1;
  wire                when_Fp16Ops_l251_1;
  wire                when_Fp16Ops_l252_1;
  wire                when_Fp16Ops_l253_1;
  wire                when_Fp16Ops_l254_1;
  wire                when_Fp16Ops_l255_1;
  wire                when_Fp16Ops_l256_1;
  wire                when_Fp16Ops_l257_1;
  wire                when_Fp16Ops_l258_1;
  reg        [13:0]   _zz_when_Fp16Ops_l300_2;
  wire       [10:0]   _zz_when_Fp16Ops_l300_3;
  wire                when_Fp16Ops_l300_1;
  wire       [7:0]    _zz_when_Fp16Ops_l306_1;
  reg        [9:0]    _zz_accum_fp_1_1;
  wire                when_Fp16Ops_l306_1;
  wire                when_Fp16Ops_l308_1;
  wire                when_Fp16Ops_l174_1;
  wire                when_Fp16Ops_l184_1;
  wire                when_MacArrayV2_l240_2;
  wire       [15:0]   _zz_when_Fp16Ops_l78_46;
  wire       [15:0]   _zz_when_Fp16Ops_l78_47;
  wire       [15:0]   _zz_when_Fp16Ops_l78_48;
  reg        [15:0]   _zz_when_Fp16Ops_l188_8;
  wire                _zz_when_Fp16Ops_l188_9;
  wire                _zz_when_Fp16Ops_l80_40;
  wire                _zz_when_Fp16Ops_l80_41;
  wire                _zz_when_Fp16Ops_l80_42;
  wire                _zz_when_Fp16Ops_l80_43;
  wire                when_Fp16Ops_l78_10;
  wire       [21:0]   _zz_when_Fp16Ops_l110_10;
  wire                when_Fp16Ops_l110_10;
  reg        [9:0]    _zz_when_Fp16Ops_l123_30;
  reg                 _zz_when_Fp16Ops_l123_31;
  wire       [10:0]   _zz_when_Fp16Ops_l123_32;
  wire                when_Fp16Ops_l123_10;
  wire       [7:0]    _zz_when_Fp16Ops_l130_10;
  reg        [9:0]    _zz_when_Fp16Ops_l188_10;
  wire                when_Fp16Ops_l130_10;
  wire                when_Fp16Ops_l132_10;
  wire                when_Fp16Ops_l80_10;
  wire                when_Fp16Ops_l82_10;
  wire                when_Fp16Ops_l84_10;
  wire       [15:0]   _zz_when_Fp16Ops_l186_2;
  wire       [15:0]   _zz_when_Fp16Ops_l188_11;
  reg        [15:0]   _zz_accum_fp_2;
  wire                _zz_when_Fp16Ops_l175_4;
  wire                _zz_when_Fp16Ops_l175_5;
  wire       [4:0]    _zz_when_Fp16Ops_l215_8;
  wire       [4:0]    _zz_when_Fp16Ops_l215_9;
  wire                when_Fp16Ops_l186_2;
  wire                when_Fp16Ops_l188_2;
  wire                when_Fp16Ops_l180_2;
  wire                when_Fp16Ops_l182_2;
  wire                when_Fp16Ops_l172_2;
  wire                when_Fp16Ops_l175_2;
  wire       [10:0]   _zz_when_Fp16Ops_l226_8;
  wire       [10:0]   _zz_when_Fp16Ops_l226_9;
  wire                _zz_when_Fp16Ops_l226_10;
  wire                _zz_when_Fp16Ops_l226_11;
  wire       [4:0]    _zz_when_Fp16Ops_l215_10;
  wire       [4:0]    _zz_when_Fp16Ops_l215_11;
  wire       [12:0]   _zz_when_Fp16Ops_l234_6;
  reg        [12:0]   _zz_when_Fp16Ops_l234_7;
  wire                when_Fp16Ops_l215_2;
  wire                when_Fp16Ops_l226_2;
  reg        [13:0]   _zz_when_Fp16Ops_l234_8;
  wire                when_Fp16Ops_l234_2;
  reg        [3:0]    switch_Fp16Ops_l274_2;
  wire                when_Fp16Ops_l246_2;
  wire                when_Fp16Ops_l247_2;
  wire                when_Fp16Ops_l248_2;
  wire                when_Fp16Ops_l249_2;
  wire                when_Fp16Ops_l250_2;
  wire                when_Fp16Ops_l251_2;
  wire                when_Fp16Ops_l252_2;
  wire                when_Fp16Ops_l253_2;
  wire                when_Fp16Ops_l254_2;
  wire                when_Fp16Ops_l255_2;
  wire                when_Fp16Ops_l256_2;
  wire                when_Fp16Ops_l257_2;
  wire                when_Fp16Ops_l258_2;
  reg        [13:0]   _zz_when_Fp16Ops_l300_4;
  wire       [10:0]   _zz_when_Fp16Ops_l300_5;
  wire                when_Fp16Ops_l300_2;
  wire       [7:0]    _zz_when_Fp16Ops_l306_2;
  reg        [9:0]    _zz_accum_fp_2_1;
  wire                when_Fp16Ops_l306_2;
  wire                when_Fp16Ops_l308_2;
  wire                when_Fp16Ops_l174_2;
  wire                when_Fp16Ops_l184_2;
  wire                when_MacArrayV2_l240_3;
  wire       [15:0]   _zz_when_Fp16Ops_l78_49;
  wire       [15:0]   _zz_when_Fp16Ops_l78_50;
  wire       [15:0]   _zz_when_Fp16Ops_l78_51;
  reg        [15:0]   _zz_when_Fp16Ops_l188_12;
  wire                _zz_when_Fp16Ops_l188_13;
  wire                _zz_when_Fp16Ops_l80_44;
  wire                _zz_when_Fp16Ops_l80_45;
  wire                _zz_when_Fp16Ops_l80_46;
  wire                _zz_when_Fp16Ops_l80_47;
  wire                when_Fp16Ops_l78_11;
  wire       [21:0]   _zz_when_Fp16Ops_l110_11;
  wire                when_Fp16Ops_l110_11;
  reg        [9:0]    _zz_when_Fp16Ops_l123_33;
  reg                 _zz_when_Fp16Ops_l123_34;
  wire       [10:0]   _zz_when_Fp16Ops_l123_35;
  wire                when_Fp16Ops_l123_11;
  wire       [7:0]    _zz_when_Fp16Ops_l130_11;
  reg        [9:0]    _zz_when_Fp16Ops_l188_14;
  wire                when_Fp16Ops_l130_11;
  wire                when_Fp16Ops_l132_11;
  wire                when_Fp16Ops_l80_11;
  wire                when_Fp16Ops_l82_11;
  wire                when_Fp16Ops_l84_11;
  wire       [15:0]   _zz_when_Fp16Ops_l186_3;
  wire       [15:0]   _zz_when_Fp16Ops_l188_15;
  reg        [15:0]   _zz_accum_fp_3;
  wire                _zz_when_Fp16Ops_l175_6;
  wire                _zz_when_Fp16Ops_l175_7;
  wire       [4:0]    _zz_when_Fp16Ops_l215_12;
  wire       [4:0]    _zz_when_Fp16Ops_l215_13;
  wire                when_Fp16Ops_l186_3;
  wire                when_Fp16Ops_l188_3;
  wire                when_Fp16Ops_l180_3;
  wire                when_Fp16Ops_l182_3;
  wire                when_Fp16Ops_l172_3;
  wire                when_Fp16Ops_l175_3;
  wire       [10:0]   _zz_when_Fp16Ops_l226_12;
  wire       [10:0]   _zz_when_Fp16Ops_l226_13;
  wire                _zz_when_Fp16Ops_l226_14;
  wire                _zz_when_Fp16Ops_l226_15;
  wire       [4:0]    _zz_when_Fp16Ops_l215_14;
  wire       [4:0]    _zz_when_Fp16Ops_l215_15;
  wire       [12:0]   _zz_when_Fp16Ops_l234_9;
  reg        [12:0]   _zz_when_Fp16Ops_l234_10;
  wire                when_Fp16Ops_l215_3;
  wire                when_Fp16Ops_l226_3;
  reg        [13:0]   _zz_when_Fp16Ops_l234_11;
  wire                when_Fp16Ops_l234_3;
  reg        [3:0]    switch_Fp16Ops_l274_3;
  wire                when_Fp16Ops_l246_3;
  wire                when_Fp16Ops_l247_3;
  wire                when_Fp16Ops_l248_3;
  wire                when_Fp16Ops_l249_3;
  wire                when_Fp16Ops_l250_3;
  wire                when_Fp16Ops_l251_3;
  wire                when_Fp16Ops_l252_3;
  wire                when_Fp16Ops_l253_3;
  wire                when_Fp16Ops_l254_3;
  wire                when_Fp16Ops_l255_3;
  wire                when_Fp16Ops_l256_3;
  wire                when_Fp16Ops_l257_3;
  wire                when_Fp16Ops_l258_3;
  reg        [13:0]   _zz_when_Fp16Ops_l300_6;
  wire       [10:0]   _zz_when_Fp16Ops_l300_7;
  wire                when_Fp16Ops_l300_3;
  wire       [7:0]    _zz_when_Fp16Ops_l306_3;
  reg        [9:0]    _zz_accum_fp_3_1;
  wire                when_Fp16Ops_l306_3;
  wire                when_Fp16Ops_l308_3;
  wire                when_Fp16Ops_l174_3;
  wire                when_Fp16Ops_l184_3;
  wire                when_MacArrayV2_l240_4;
  wire       [15:0]   _zz_when_Fp16Ops_l78_52;
  wire       [15:0]   _zz_when_Fp16Ops_l78_53;
  wire       [15:0]   _zz_when_Fp16Ops_l78_54;
  reg        [15:0]   _zz_when_Fp16Ops_l188_16;
  wire                _zz_when_Fp16Ops_l188_17;
  wire                _zz_when_Fp16Ops_l80_48;
  wire                _zz_when_Fp16Ops_l80_49;
  wire                _zz_when_Fp16Ops_l80_50;
  wire                _zz_when_Fp16Ops_l80_51;
  wire                when_Fp16Ops_l78_12;
  wire       [21:0]   _zz_when_Fp16Ops_l110_12;
  wire                when_Fp16Ops_l110_12;
  reg        [9:0]    _zz_when_Fp16Ops_l123_36;
  reg                 _zz_when_Fp16Ops_l123_37;
  wire       [10:0]   _zz_when_Fp16Ops_l123_38;
  wire                when_Fp16Ops_l123_12;
  wire       [7:0]    _zz_when_Fp16Ops_l130_12;
  reg        [9:0]    _zz_when_Fp16Ops_l188_18;
  wire                when_Fp16Ops_l130_12;
  wire                when_Fp16Ops_l132_12;
  wire                when_Fp16Ops_l80_12;
  wire                when_Fp16Ops_l82_12;
  wire                when_Fp16Ops_l84_12;
  wire       [15:0]   _zz_when_Fp16Ops_l186_4;
  wire       [15:0]   _zz_when_Fp16Ops_l188_19;
  reg        [15:0]   _zz_accum_fp_4;
  wire                _zz_when_Fp16Ops_l175_8;
  wire                _zz_when_Fp16Ops_l175_9;
  wire       [4:0]    _zz_when_Fp16Ops_l215_16;
  wire       [4:0]    _zz_when_Fp16Ops_l215_17;
  wire                when_Fp16Ops_l186_4;
  wire                when_Fp16Ops_l188_4;
  wire                when_Fp16Ops_l180_4;
  wire                when_Fp16Ops_l182_4;
  wire                when_Fp16Ops_l172_4;
  wire                when_Fp16Ops_l175_4;
  wire       [10:0]   _zz_when_Fp16Ops_l226_16;
  wire       [10:0]   _zz_when_Fp16Ops_l226_17;
  wire                _zz_when_Fp16Ops_l226_18;
  wire                _zz_when_Fp16Ops_l226_19;
  wire       [4:0]    _zz_when_Fp16Ops_l215_18;
  wire       [4:0]    _zz_when_Fp16Ops_l215_19;
  wire       [12:0]   _zz_when_Fp16Ops_l234_12;
  reg        [12:0]   _zz_when_Fp16Ops_l234_13;
  wire                when_Fp16Ops_l215_4;
  wire                when_Fp16Ops_l226_4;
  reg        [13:0]   _zz_when_Fp16Ops_l234_14;
  wire                when_Fp16Ops_l234_4;
  reg        [3:0]    switch_Fp16Ops_l274_4;
  wire                when_Fp16Ops_l246_4;
  wire                when_Fp16Ops_l247_4;
  wire                when_Fp16Ops_l248_4;
  wire                when_Fp16Ops_l249_4;
  wire                when_Fp16Ops_l250_4;
  wire                when_Fp16Ops_l251_4;
  wire                when_Fp16Ops_l252_4;
  wire                when_Fp16Ops_l253_4;
  wire                when_Fp16Ops_l254_4;
  wire                when_Fp16Ops_l255_4;
  wire                when_Fp16Ops_l256_4;
  wire                when_Fp16Ops_l257_4;
  wire                when_Fp16Ops_l258_4;
  reg        [13:0]   _zz_when_Fp16Ops_l300_8;
  wire       [10:0]   _zz_when_Fp16Ops_l300_9;
  wire                when_Fp16Ops_l300_4;
  wire       [7:0]    _zz_when_Fp16Ops_l306_4;
  reg        [9:0]    _zz_accum_fp_4_1;
  wire                when_Fp16Ops_l306_4;
  wire                when_Fp16Ops_l308_4;
  wire                when_Fp16Ops_l174_4;
  wire                when_Fp16Ops_l184_4;
  wire                when_MacArrayV2_l240_5;
  wire       [15:0]   _zz_when_Fp16Ops_l78_55;
  wire       [15:0]   _zz_when_Fp16Ops_l78_56;
  wire       [15:0]   _zz_when_Fp16Ops_l78_57;
  reg        [15:0]   _zz_when_Fp16Ops_l188_20;
  wire                _zz_when_Fp16Ops_l188_21;
  wire                _zz_when_Fp16Ops_l80_52;
  wire                _zz_when_Fp16Ops_l80_53;
  wire                _zz_when_Fp16Ops_l80_54;
  wire                _zz_when_Fp16Ops_l80_55;
  wire                when_Fp16Ops_l78_13;
  wire       [21:0]   _zz_when_Fp16Ops_l110_13;
  wire                when_Fp16Ops_l110_13;
  reg        [9:0]    _zz_when_Fp16Ops_l123_39;
  reg                 _zz_when_Fp16Ops_l123_40;
  wire       [10:0]   _zz_when_Fp16Ops_l123_41;
  wire                when_Fp16Ops_l123_13;
  wire       [7:0]    _zz_when_Fp16Ops_l130_13;
  reg        [9:0]    _zz_when_Fp16Ops_l188_22;
  wire                when_Fp16Ops_l130_13;
  wire                when_Fp16Ops_l132_13;
  wire                when_Fp16Ops_l80_13;
  wire                when_Fp16Ops_l82_13;
  wire                when_Fp16Ops_l84_13;
  wire       [15:0]   _zz_when_Fp16Ops_l186_5;
  wire       [15:0]   _zz_when_Fp16Ops_l188_23;
  reg        [15:0]   _zz_accum_fp_5;
  wire                _zz_when_Fp16Ops_l175_10;
  wire                _zz_when_Fp16Ops_l175_11;
  wire       [4:0]    _zz_when_Fp16Ops_l215_20;
  wire       [4:0]    _zz_when_Fp16Ops_l215_21;
  wire                when_Fp16Ops_l186_5;
  wire                when_Fp16Ops_l188_5;
  wire                when_Fp16Ops_l180_5;
  wire                when_Fp16Ops_l182_5;
  wire                when_Fp16Ops_l172_5;
  wire                when_Fp16Ops_l175_5;
  wire       [10:0]   _zz_when_Fp16Ops_l226_20;
  wire       [10:0]   _zz_when_Fp16Ops_l226_21;
  wire                _zz_when_Fp16Ops_l226_22;
  wire                _zz_when_Fp16Ops_l226_23;
  wire       [4:0]    _zz_when_Fp16Ops_l215_22;
  wire       [4:0]    _zz_when_Fp16Ops_l215_23;
  wire       [12:0]   _zz_when_Fp16Ops_l234_15;
  reg        [12:0]   _zz_when_Fp16Ops_l234_16;
  wire                when_Fp16Ops_l215_5;
  wire                when_Fp16Ops_l226_5;
  reg        [13:0]   _zz_when_Fp16Ops_l234_17;
  wire                when_Fp16Ops_l234_5;
  reg        [3:0]    switch_Fp16Ops_l274_5;
  wire                when_Fp16Ops_l246_5;
  wire                when_Fp16Ops_l247_5;
  wire                when_Fp16Ops_l248_5;
  wire                when_Fp16Ops_l249_5;
  wire                when_Fp16Ops_l250_5;
  wire                when_Fp16Ops_l251_5;
  wire                when_Fp16Ops_l252_5;
  wire                when_Fp16Ops_l253_5;
  wire                when_Fp16Ops_l254_5;
  wire                when_Fp16Ops_l255_5;
  wire                when_Fp16Ops_l256_5;
  wire                when_Fp16Ops_l257_5;
  wire                when_Fp16Ops_l258_5;
  reg        [13:0]   _zz_when_Fp16Ops_l300_10;
  wire       [10:0]   _zz_when_Fp16Ops_l300_11;
  wire                when_Fp16Ops_l300_5;
  wire       [7:0]    _zz_when_Fp16Ops_l306_5;
  reg        [9:0]    _zz_accum_fp_5_1;
  wire                when_Fp16Ops_l306_5;
  wire                when_Fp16Ops_l308_5;
  wire                when_Fp16Ops_l174_5;
  wire                when_Fp16Ops_l184_5;
  wire                when_MacArrayV2_l240_6;
  wire       [15:0]   _zz_when_Fp16Ops_l78_58;
  wire       [15:0]   _zz_when_Fp16Ops_l78_59;
  wire       [15:0]   _zz_when_Fp16Ops_l78_60;
  reg        [15:0]   _zz_when_Fp16Ops_l188_24;
  wire                _zz_when_Fp16Ops_l188_25;
  wire                _zz_when_Fp16Ops_l80_56;
  wire                _zz_when_Fp16Ops_l80_57;
  wire                _zz_when_Fp16Ops_l80_58;
  wire                _zz_when_Fp16Ops_l80_59;
  wire                when_Fp16Ops_l78_14;
  wire       [21:0]   _zz_when_Fp16Ops_l110_14;
  wire                when_Fp16Ops_l110_14;
  reg        [9:0]    _zz_when_Fp16Ops_l123_42;
  reg                 _zz_when_Fp16Ops_l123_43;
  wire       [10:0]   _zz_when_Fp16Ops_l123_44;
  wire                when_Fp16Ops_l123_14;
  wire       [7:0]    _zz_when_Fp16Ops_l130_14;
  reg        [9:0]    _zz_when_Fp16Ops_l188_26;
  wire                when_Fp16Ops_l130_14;
  wire                when_Fp16Ops_l132_14;
  wire                when_Fp16Ops_l80_14;
  wire                when_Fp16Ops_l82_14;
  wire                when_Fp16Ops_l84_14;
  wire       [15:0]   _zz_when_Fp16Ops_l186_6;
  wire       [15:0]   _zz_when_Fp16Ops_l188_27;
  reg        [15:0]   _zz_accum_fp_6;
  wire                _zz_when_Fp16Ops_l175_12;
  wire                _zz_when_Fp16Ops_l175_13;
  wire       [4:0]    _zz_when_Fp16Ops_l215_24;
  wire       [4:0]    _zz_when_Fp16Ops_l215_25;
  wire                when_Fp16Ops_l186_6;
  wire                when_Fp16Ops_l188_6;
  wire                when_Fp16Ops_l180_6;
  wire                when_Fp16Ops_l182_6;
  wire                when_Fp16Ops_l172_6;
  wire                when_Fp16Ops_l175_6;
  wire       [10:0]   _zz_when_Fp16Ops_l226_24;
  wire       [10:0]   _zz_when_Fp16Ops_l226_25;
  wire                _zz_when_Fp16Ops_l226_26;
  wire                _zz_when_Fp16Ops_l226_27;
  wire       [4:0]    _zz_when_Fp16Ops_l215_26;
  wire       [4:0]    _zz_when_Fp16Ops_l215_27;
  wire       [12:0]   _zz_when_Fp16Ops_l234_18;
  reg        [12:0]   _zz_when_Fp16Ops_l234_19;
  wire                when_Fp16Ops_l215_6;
  wire                when_Fp16Ops_l226_6;
  reg        [13:0]   _zz_when_Fp16Ops_l234_20;
  wire                when_Fp16Ops_l234_6;
  reg        [3:0]    switch_Fp16Ops_l274_6;
  wire                when_Fp16Ops_l246_6;
  wire                when_Fp16Ops_l247_6;
  wire                when_Fp16Ops_l248_6;
  wire                when_Fp16Ops_l249_6;
  wire                when_Fp16Ops_l250_6;
  wire                when_Fp16Ops_l251_6;
  wire                when_Fp16Ops_l252_6;
  wire                when_Fp16Ops_l253_6;
  wire                when_Fp16Ops_l254_6;
  wire                when_Fp16Ops_l255_6;
  wire                when_Fp16Ops_l256_6;
  wire                when_Fp16Ops_l257_6;
  wire                when_Fp16Ops_l258_6;
  reg        [13:0]   _zz_when_Fp16Ops_l300_12;
  wire       [10:0]   _zz_when_Fp16Ops_l300_13;
  wire                when_Fp16Ops_l300_6;
  wire       [7:0]    _zz_when_Fp16Ops_l306_6;
  reg        [9:0]    _zz_accum_fp_6_1;
  wire                when_Fp16Ops_l306_6;
  wire                when_Fp16Ops_l308_6;
  wire                when_Fp16Ops_l174_6;
  wire                when_Fp16Ops_l184_6;
  wire                when_MacArrayV2_l240_7;
  wire       [15:0]   _zz_when_Fp16Ops_l78_61;
  wire       [15:0]   _zz_when_Fp16Ops_l78_62;
  wire       [15:0]   _zz_when_Fp16Ops_l78_63;
  reg        [15:0]   _zz_when_Fp16Ops_l188_28;
  wire                _zz_when_Fp16Ops_l188_29;
  wire                _zz_when_Fp16Ops_l80_60;
  wire                _zz_when_Fp16Ops_l80_61;
  wire                _zz_when_Fp16Ops_l80_62;
  wire                _zz_when_Fp16Ops_l80_63;
  wire                when_Fp16Ops_l78_15;
  wire       [21:0]   _zz_when_Fp16Ops_l110_15;
  wire                when_Fp16Ops_l110_15;
  reg        [9:0]    _zz_when_Fp16Ops_l123_45;
  reg                 _zz_when_Fp16Ops_l123_46;
  wire       [10:0]   _zz_when_Fp16Ops_l123_47;
  wire                when_Fp16Ops_l123_15;
  wire       [7:0]    _zz_when_Fp16Ops_l130_15;
  reg        [9:0]    _zz_when_Fp16Ops_l188_30;
  wire                when_Fp16Ops_l130_15;
  wire                when_Fp16Ops_l132_15;
  wire                when_Fp16Ops_l80_15;
  wire                when_Fp16Ops_l82_15;
  wire                when_Fp16Ops_l84_15;
  wire       [15:0]   _zz_when_Fp16Ops_l186_7;
  wire       [15:0]   _zz_when_Fp16Ops_l188_31;
  reg        [15:0]   _zz_accum_fp_7;
  wire                _zz_when_Fp16Ops_l175_14;
  wire                _zz_when_Fp16Ops_l175_15;
  wire       [4:0]    _zz_when_Fp16Ops_l215_28;
  wire       [4:0]    _zz_when_Fp16Ops_l215_29;
  wire                when_Fp16Ops_l186_7;
  wire                when_Fp16Ops_l188_7;
  wire                when_Fp16Ops_l180_7;
  wire                when_Fp16Ops_l182_7;
  wire                when_Fp16Ops_l172_7;
  wire                when_Fp16Ops_l175_7;
  wire       [10:0]   _zz_when_Fp16Ops_l226_28;
  wire       [10:0]   _zz_when_Fp16Ops_l226_29;
  wire                _zz_when_Fp16Ops_l226_30;
  wire                _zz_when_Fp16Ops_l226_31;
  wire       [4:0]    _zz_when_Fp16Ops_l215_30;
  wire       [4:0]    _zz_when_Fp16Ops_l215_31;
  wire       [12:0]   _zz_when_Fp16Ops_l234_21;
  reg        [12:0]   _zz_when_Fp16Ops_l234_22;
  wire                when_Fp16Ops_l215_7;
  wire                when_Fp16Ops_l226_7;
  reg        [13:0]   _zz_when_Fp16Ops_l234_23;
  wire                when_Fp16Ops_l234_7;
  reg        [3:0]    switch_Fp16Ops_l274_7;
  wire                when_Fp16Ops_l246_7;
  wire                when_Fp16Ops_l247_7;
  wire                when_Fp16Ops_l248_7;
  wire                when_Fp16Ops_l249_7;
  wire                when_Fp16Ops_l250_7;
  wire                when_Fp16Ops_l251_7;
  wire                when_Fp16Ops_l252_7;
  wire                when_Fp16Ops_l253_7;
  wire                when_Fp16Ops_l254_7;
  wire                when_Fp16Ops_l255_7;
  wire                when_Fp16Ops_l256_7;
  wire                when_Fp16Ops_l257_7;
  wire                when_Fp16Ops_l258_7;
  reg        [13:0]   _zz_when_Fp16Ops_l300_14;
  wire       [10:0]   _zz_when_Fp16Ops_l300_15;
  wire                when_Fp16Ops_l300_7;
  wire       [7:0]    _zz_when_Fp16Ops_l306_7;
  reg        [9:0]    _zz_accum_fp_7_1;
  wire                when_Fp16Ops_l306_7;
  wire                when_Fp16Ops_l308_7;
  wire                when_Fp16Ops_l174_7;
  wire                when_Fp16Ops_l184_7;
  wire                when_MacArrayV2_l254;
  wire                when_MacArrayV2_l257;
  wire                when_MacArrayV2_l286;
  wire                when_MacArrayV2_l286_1;
  wire                when_MacArrayV2_l286_2;
  wire                when_MacArrayV2_l286_3;
  wire                when_MacArrayV2_l286_4;
  wire                when_MacArrayV2_l286_5;
  wire                when_MacArrayV2_l286_6;
  wire                when_MacArrayV2_l286_7;
  wire                when_MacArrayV2_l293;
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
  assign _zz__zz_when_Fp16Ops_l398 = (- accum_int_0);
  assign _zz__zz_when_Fp16Ops_l404_2 = (4'b0100 + _zz__zz_when_Fp16Ops_l404_2_1);
  assign _zz__zz_when_Fp16Ops_l404_2_1 = {1'd0, _zz_when_Fp16Ops_l404_1};
  assign _zz__zz_when_Fp16Ops_l404_2_2 = {1'd0, _zz_when_Fp16Ops_l404_1};
  assign _zz__zz_when_Fp16Ops_l404_3 = (5'h08 + _zz__zz_when_Fp16Ops_l404_3_1);
  assign _zz__zz_when_Fp16Ops_l404_3_1 = {1'd0, _zz_when_Fp16Ops_l404_2};
  assign _zz__zz_when_Fp16Ops_l404_3_2 = {1'd0, _zz_when_Fp16Ops_l404_2};
  assign _zz__zz_when_Fp16Ops_l404_4 = (6'h10 + _zz__zz_when_Fp16Ops_l404_4_1);
  assign _zz__zz_when_Fp16Ops_l404_4_1 = {1'd0, _zz_when_Fp16Ops_l404_3};
  assign _zz__zz_when_Fp16Ops_l404_4_2 = {1'd0, _zz_when_Fp16Ops_l404_3};
  assign _zz__zz_when_Fp16Ops_l398_2_1 = _zz_when_Fp16Ops_l398_1[30 : 21];
  assign _zz__zz_when_Fp16Ops_l398_2 = {1'd0, _zz__zz_when_Fp16Ops_l398_2_1};
  assign _zz__zz_when_Fp16Ops_l398_2_3 = _zz_when_Fp16Ops_l398_1[20];
  assign _zz__zz_when_Fp16Ops_l398_2_2 = {10'd0, _zz__zz_when_Fp16Ops_l398_2_3};
  assign _zz__zz_when_Fp16Ops_l404_5 = (7'h2e - _zz__zz_when_Fp16Ops_l404_5_1);
  assign _zz__zz_when_Fp16Ops_l404_5_1 = {1'd0, _zz_when_Fp16Ops_l404_4};
  assign _zz__zz_when_Fp16Ops_l404_5_3 = when_Fp16Ops_l398;
  assign _zz__zz_when_Fp16Ops_l404_5_2 = {6'd0, _zz__zz_when_Fp16Ops_l404_5_3};
  assign _zz__zz_when_Fp16Ops_l123_2 = {1'd0, _zz_when_Fp16Ops_l123};
  assign _zz__zz_when_Fp16Ops_l123_2_2 = _zz_when_Fp16Ops_l123_1;
  assign _zz__zz_when_Fp16Ops_l123_2_1 = {10'd0, _zz__zz_when_Fp16Ops_l123_2_2};
  assign _zz__zz_when_Fp16Ops_l130 = ($signed(_zz__zz_when_Fp16Ops_l130_1) + $signed(_zz__zz_when_Fp16Ops_l130_9));
  assign _zz__zz_when_Fp16Ops_l130_1 = ($signed(_zz__zz_when_Fp16Ops_l130_2) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l130_2 = ($signed(_zz__zz_when_Fp16Ops_l130_3) + $signed(_zz__zz_when_Fp16Ops_l130_6));
  assign _zz__zz_when_Fp16Ops_l130_3 = _zz__zz_when_Fp16Ops_l130_4;
  assign _zz__zz_when_Fp16Ops_l130_5 = _zz_when_Fp16Ops_l78_3[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_4 = {3'd0, _zz__zz_when_Fp16Ops_l130_5};
  assign _zz__zz_when_Fp16Ops_l130_6 = _zz__zz_when_Fp16Ops_l130_7;
  assign _zz__zz_when_Fp16Ops_l130_8 = _zz_when_Fp16Ops_l78_4[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_7 = {3'd0, _zz__zz_when_Fp16Ops_l130_8};
  assign _zz__zz_when_Fp16Ops_l130_9 = _zz__zz_when_Fp16Ops_l130_10;
  assign _zz__zz_when_Fp16Ops_l130_11 = when_Fp16Ops_l110;
  assign _zz__zz_when_Fp16Ops_l130_10 = {7'd0, _zz__zz_when_Fp16Ops_l130_11};
  assign _zz__zz_when_Fp16Ops_l130_12 = _zz__zz_when_Fp16Ops_l130_13;
  assign _zz__zz_when_Fp16Ops_l130_14 = when_Fp16Ops_l123;
  assign _zz__zz_when_Fp16Ops_l130_13 = {7'd0, _zz__zz_when_Fp16Ops_l130_14};
  assign _zz__zz_dequant_fp16_0 = _zz_when_Fp16Ops_l130[4 : 0];
  assign _zz__zz_when_Fp16Ops_l398_3 = (- accum_int_1);
  assign _zz__zz_when_Fp16Ops_l404_8 = (4'b0100 + _zz__zz_when_Fp16Ops_l404_8_1);
  assign _zz__zz_when_Fp16Ops_l404_8_1 = {1'd0, _zz_when_Fp16Ops_l404_7};
  assign _zz__zz_when_Fp16Ops_l404_8_2 = {1'd0, _zz_when_Fp16Ops_l404_7};
  assign _zz__zz_when_Fp16Ops_l404_9 = (5'h08 + _zz__zz_when_Fp16Ops_l404_9_1);
  assign _zz__zz_when_Fp16Ops_l404_9_1 = {1'd0, _zz_when_Fp16Ops_l404_8};
  assign _zz__zz_when_Fp16Ops_l404_9_2 = {1'd0, _zz_when_Fp16Ops_l404_8};
  assign _zz__zz_when_Fp16Ops_l404_10 = (6'h10 + _zz__zz_when_Fp16Ops_l404_10_1);
  assign _zz__zz_when_Fp16Ops_l404_10_1 = {1'd0, _zz_when_Fp16Ops_l404_9};
  assign _zz__zz_when_Fp16Ops_l404_10_2 = {1'd0, _zz_when_Fp16Ops_l404_9};
  assign _zz__zz_when_Fp16Ops_l398_5_1 = _zz_when_Fp16Ops_l398_4[30 : 21];
  assign _zz__zz_when_Fp16Ops_l398_5 = {1'd0, _zz__zz_when_Fp16Ops_l398_5_1};
  assign _zz__zz_when_Fp16Ops_l398_5_3 = _zz_when_Fp16Ops_l398_4[20];
  assign _zz__zz_when_Fp16Ops_l398_5_2 = {10'd0, _zz__zz_when_Fp16Ops_l398_5_3};
  assign _zz__zz_when_Fp16Ops_l404_11 = (7'h2e - _zz__zz_when_Fp16Ops_l404_11_1);
  assign _zz__zz_when_Fp16Ops_l404_11_1 = {1'd0, _zz_when_Fp16Ops_l404_10};
  assign _zz__zz_when_Fp16Ops_l404_11_3 = when_Fp16Ops_l398_1;
  assign _zz__zz_when_Fp16Ops_l404_11_2 = {6'd0, _zz__zz_when_Fp16Ops_l404_11_3};
  assign _zz__zz_when_Fp16Ops_l123_5 = {1'd0, _zz_when_Fp16Ops_l123_3};
  assign _zz__zz_when_Fp16Ops_l123_5_2 = _zz_when_Fp16Ops_l123_4;
  assign _zz__zz_when_Fp16Ops_l123_5_1 = {10'd0, _zz__zz_when_Fp16Ops_l123_5_2};
  assign _zz__zz_when_Fp16Ops_l130_1_1 = ($signed(_zz__zz_when_Fp16Ops_l130_1_2) + $signed(_zz__zz_when_Fp16Ops_l130_1_10));
  assign _zz__zz_when_Fp16Ops_l130_1_2 = ($signed(_zz__zz_when_Fp16Ops_l130_1_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l130_1_3 = ($signed(_zz__zz_when_Fp16Ops_l130_1_4) + $signed(_zz__zz_when_Fp16Ops_l130_1_7));
  assign _zz__zz_when_Fp16Ops_l130_1_4 = _zz__zz_when_Fp16Ops_l130_1_5;
  assign _zz__zz_when_Fp16Ops_l130_1_6 = _zz_when_Fp16Ops_l78_8[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_1_5 = {3'd0, _zz__zz_when_Fp16Ops_l130_1_6};
  assign _zz__zz_when_Fp16Ops_l130_1_7 = _zz__zz_when_Fp16Ops_l130_1_8;
  assign _zz__zz_when_Fp16Ops_l130_1_9 = _zz_when_Fp16Ops_l78_9[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_1_8 = {3'd0, _zz__zz_when_Fp16Ops_l130_1_9};
  assign _zz__zz_when_Fp16Ops_l130_1_10 = _zz__zz_when_Fp16Ops_l130_1_11;
  assign _zz__zz_when_Fp16Ops_l130_1_12 = when_Fp16Ops_l110_1;
  assign _zz__zz_when_Fp16Ops_l130_1_11 = {7'd0, _zz__zz_when_Fp16Ops_l130_1_12};
  assign _zz__zz_when_Fp16Ops_l130_1_13 = _zz__zz_when_Fp16Ops_l130_1_14;
  assign _zz__zz_when_Fp16Ops_l130_1_15 = when_Fp16Ops_l123_1;
  assign _zz__zz_when_Fp16Ops_l130_1_14 = {7'd0, _zz__zz_when_Fp16Ops_l130_1_15};
  assign _zz__zz_dequant_fp16_1 = _zz_when_Fp16Ops_l130_1[4 : 0];
  assign _zz__zz_when_Fp16Ops_l398_6 = (- accum_int_2);
  assign _zz__zz_when_Fp16Ops_l404_14 = (4'b0100 + _zz__zz_when_Fp16Ops_l404_14_1);
  assign _zz__zz_when_Fp16Ops_l404_14_1 = {1'd0, _zz_when_Fp16Ops_l404_13};
  assign _zz__zz_when_Fp16Ops_l404_14_2 = {1'd0, _zz_when_Fp16Ops_l404_13};
  assign _zz__zz_when_Fp16Ops_l404_15 = (5'h08 + _zz__zz_when_Fp16Ops_l404_15_1);
  assign _zz__zz_when_Fp16Ops_l404_15_1 = {1'd0, _zz_when_Fp16Ops_l404_14};
  assign _zz__zz_when_Fp16Ops_l404_15_2 = {1'd0, _zz_when_Fp16Ops_l404_14};
  assign _zz__zz_when_Fp16Ops_l404_16 = (6'h10 + _zz__zz_when_Fp16Ops_l404_16_1);
  assign _zz__zz_when_Fp16Ops_l404_16_1 = {1'd0, _zz_when_Fp16Ops_l404_15};
  assign _zz__zz_when_Fp16Ops_l404_16_2 = {1'd0, _zz_when_Fp16Ops_l404_15};
  assign _zz__zz_when_Fp16Ops_l398_8_1 = _zz_when_Fp16Ops_l398_7[30 : 21];
  assign _zz__zz_when_Fp16Ops_l398_8 = {1'd0, _zz__zz_when_Fp16Ops_l398_8_1};
  assign _zz__zz_when_Fp16Ops_l398_8_3 = _zz_when_Fp16Ops_l398_7[20];
  assign _zz__zz_when_Fp16Ops_l398_8_2 = {10'd0, _zz__zz_when_Fp16Ops_l398_8_3};
  assign _zz__zz_when_Fp16Ops_l404_17 = (7'h2e - _zz__zz_when_Fp16Ops_l404_17_1);
  assign _zz__zz_when_Fp16Ops_l404_17_1 = {1'd0, _zz_when_Fp16Ops_l404_16};
  assign _zz__zz_when_Fp16Ops_l404_17_3 = when_Fp16Ops_l398_2;
  assign _zz__zz_when_Fp16Ops_l404_17_2 = {6'd0, _zz__zz_when_Fp16Ops_l404_17_3};
  assign _zz__zz_when_Fp16Ops_l123_8 = {1'd0, _zz_when_Fp16Ops_l123_6};
  assign _zz__zz_when_Fp16Ops_l123_8_2 = _zz_when_Fp16Ops_l123_7;
  assign _zz__zz_when_Fp16Ops_l123_8_1 = {10'd0, _zz__zz_when_Fp16Ops_l123_8_2};
  assign _zz__zz_when_Fp16Ops_l130_2_1 = ($signed(_zz__zz_when_Fp16Ops_l130_2_2) + $signed(_zz__zz_when_Fp16Ops_l130_2_10));
  assign _zz__zz_when_Fp16Ops_l130_2_2 = ($signed(_zz__zz_when_Fp16Ops_l130_2_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l130_2_3 = ($signed(_zz__zz_when_Fp16Ops_l130_2_4) + $signed(_zz__zz_when_Fp16Ops_l130_2_7));
  assign _zz__zz_when_Fp16Ops_l130_2_4 = _zz__zz_when_Fp16Ops_l130_2_5;
  assign _zz__zz_when_Fp16Ops_l130_2_6 = _zz_when_Fp16Ops_l78_13[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_2_5 = {3'd0, _zz__zz_when_Fp16Ops_l130_2_6};
  assign _zz__zz_when_Fp16Ops_l130_2_7 = _zz__zz_when_Fp16Ops_l130_2_8;
  assign _zz__zz_when_Fp16Ops_l130_2_9 = _zz_when_Fp16Ops_l78_14[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_2_8 = {3'd0, _zz__zz_when_Fp16Ops_l130_2_9};
  assign _zz__zz_when_Fp16Ops_l130_2_10 = _zz__zz_when_Fp16Ops_l130_2_11;
  assign _zz__zz_when_Fp16Ops_l130_2_12 = when_Fp16Ops_l110_2;
  assign _zz__zz_when_Fp16Ops_l130_2_11 = {7'd0, _zz__zz_when_Fp16Ops_l130_2_12};
  assign _zz__zz_when_Fp16Ops_l130_2_13 = _zz__zz_when_Fp16Ops_l130_2_14;
  assign _zz__zz_when_Fp16Ops_l130_2_15 = when_Fp16Ops_l123_2;
  assign _zz__zz_when_Fp16Ops_l130_2_14 = {7'd0, _zz__zz_when_Fp16Ops_l130_2_15};
  assign _zz__zz_dequant_fp16_2 = _zz_when_Fp16Ops_l130_2[4 : 0];
  assign _zz__zz_when_Fp16Ops_l398_9 = (- accum_int_3);
  assign _zz__zz_when_Fp16Ops_l404_20 = (4'b0100 + _zz__zz_when_Fp16Ops_l404_20_1);
  assign _zz__zz_when_Fp16Ops_l404_20_1 = {1'd0, _zz_when_Fp16Ops_l404_19};
  assign _zz__zz_when_Fp16Ops_l404_20_2 = {1'd0, _zz_when_Fp16Ops_l404_19};
  assign _zz__zz_when_Fp16Ops_l404_21 = (5'h08 + _zz__zz_when_Fp16Ops_l404_21_1);
  assign _zz__zz_when_Fp16Ops_l404_21_1 = {1'd0, _zz_when_Fp16Ops_l404_20};
  assign _zz__zz_when_Fp16Ops_l404_21_2 = {1'd0, _zz_when_Fp16Ops_l404_20};
  assign _zz__zz_when_Fp16Ops_l404_22 = (6'h10 + _zz__zz_when_Fp16Ops_l404_22_1);
  assign _zz__zz_when_Fp16Ops_l404_22_1 = {1'd0, _zz_when_Fp16Ops_l404_21};
  assign _zz__zz_when_Fp16Ops_l404_22_2 = {1'd0, _zz_when_Fp16Ops_l404_21};
  assign _zz__zz_when_Fp16Ops_l398_11_1 = _zz_when_Fp16Ops_l398_10[30 : 21];
  assign _zz__zz_when_Fp16Ops_l398_11 = {1'd0, _zz__zz_when_Fp16Ops_l398_11_1};
  assign _zz__zz_when_Fp16Ops_l398_11_3 = _zz_when_Fp16Ops_l398_10[20];
  assign _zz__zz_when_Fp16Ops_l398_11_2 = {10'd0, _zz__zz_when_Fp16Ops_l398_11_3};
  assign _zz__zz_when_Fp16Ops_l404_23 = (7'h2e - _zz__zz_when_Fp16Ops_l404_23_1);
  assign _zz__zz_when_Fp16Ops_l404_23_1 = {1'd0, _zz_when_Fp16Ops_l404_22};
  assign _zz__zz_when_Fp16Ops_l404_23_3 = when_Fp16Ops_l398_3;
  assign _zz__zz_when_Fp16Ops_l404_23_2 = {6'd0, _zz__zz_when_Fp16Ops_l404_23_3};
  assign _zz__zz_when_Fp16Ops_l123_11 = {1'd0, _zz_when_Fp16Ops_l123_9};
  assign _zz__zz_when_Fp16Ops_l123_11_2 = _zz_when_Fp16Ops_l123_10;
  assign _zz__zz_when_Fp16Ops_l123_11_1 = {10'd0, _zz__zz_when_Fp16Ops_l123_11_2};
  assign _zz__zz_when_Fp16Ops_l130_3_1 = ($signed(_zz__zz_when_Fp16Ops_l130_3_2) + $signed(_zz__zz_when_Fp16Ops_l130_3_10));
  assign _zz__zz_when_Fp16Ops_l130_3_2 = ($signed(_zz__zz_when_Fp16Ops_l130_3_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l130_3_3 = ($signed(_zz__zz_when_Fp16Ops_l130_3_4) + $signed(_zz__zz_when_Fp16Ops_l130_3_7));
  assign _zz__zz_when_Fp16Ops_l130_3_4 = _zz__zz_when_Fp16Ops_l130_3_5;
  assign _zz__zz_when_Fp16Ops_l130_3_6 = _zz_when_Fp16Ops_l78_18[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_3_5 = {3'd0, _zz__zz_when_Fp16Ops_l130_3_6};
  assign _zz__zz_when_Fp16Ops_l130_3_7 = _zz__zz_when_Fp16Ops_l130_3_8;
  assign _zz__zz_when_Fp16Ops_l130_3_9 = _zz_when_Fp16Ops_l78_19[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_3_8 = {3'd0, _zz__zz_when_Fp16Ops_l130_3_9};
  assign _zz__zz_when_Fp16Ops_l130_3_10 = _zz__zz_when_Fp16Ops_l130_3_11;
  assign _zz__zz_when_Fp16Ops_l130_3_12 = when_Fp16Ops_l110_3;
  assign _zz__zz_when_Fp16Ops_l130_3_11 = {7'd0, _zz__zz_when_Fp16Ops_l130_3_12};
  assign _zz__zz_when_Fp16Ops_l130_3_13 = _zz__zz_when_Fp16Ops_l130_3_14;
  assign _zz__zz_when_Fp16Ops_l130_3_15 = when_Fp16Ops_l123_3;
  assign _zz__zz_when_Fp16Ops_l130_3_14 = {7'd0, _zz__zz_when_Fp16Ops_l130_3_15};
  assign _zz__zz_dequant_fp16_3 = _zz_when_Fp16Ops_l130_3[4 : 0];
  assign _zz__zz_when_Fp16Ops_l398_12 = (- accum_int_4);
  assign _zz__zz_when_Fp16Ops_l404_26 = (4'b0100 + _zz__zz_when_Fp16Ops_l404_26_1);
  assign _zz__zz_when_Fp16Ops_l404_26_1 = {1'd0, _zz_when_Fp16Ops_l404_25};
  assign _zz__zz_when_Fp16Ops_l404_26_2 = {1'd0, _zz_when_Fp16Ops_l404_25};
  assign _zz__zz_when_Fp16Ops_l404_27 = (5'h08 + _zz__zz_when_Fp16Ops_l404_27_1);
  assign _zz__zz_when_Fp16Ops_l404_27_1 = {1'd0, _zz_when_Fp16Ops_l404_26};
  assign _zz__zz_when_Fp16Ops_l404_27_2 = {1'd0, _zz_when_Fp16Ops_l404_26};
  assign _zz__zz_when_Fp16Ops_l404_28 = (6'h10 + _zz__zz_when_Fp16Ops_l404_28_1);
  assign _zz__zz_when_Fp16Ops_l404_28_1 = {1'd0, _zz_when_Fp16Ops_l404_27};
  assign _zz__zz_when_Fp16Ops_l404_28_2 = {1'd0, _zz_when_Fp16Ops_l404_27};
  assign _zz__zz_when_Fp16Ops_l398_14_1 = _zz_when_Fp16Ops_l398_13[30 : 21];
  assign _zz__zz_when_Fp16Ops_l398_14 = {1'd0, _zz__zz_when_Fp16Ops_l398_14_1};
  assign _zz__zz_when_Fp16Ops_l398_14_3 = _zz_when_Fp16Ops_l398_13[20];
  assign _zz__zz_when_Fp16Ops_l398_14_2 = {10'd0, _zz__zz_when_Fp16Ops_l398_14_3};
  assign _zz__zz_when_Fp16Ops_l404_29 = (7'h2e - _zz__zz_when_Fp16Ops_l404_29_1);
  assign _zz__zz_when_Fp16Ops_l404_29_1 = {1'd0, _zz_when_Fp16Ops_l404_28};
  assign _zz__zz_when_Fp16Ops_l404_29_3 = when_Fp16Ops_l398_4;
  assign _zz__zz_when_Fp16Ops_l404_29_2 = {6'd0, _zz__zz_when_Fp16Ops_l404_29_3};
  assign _zz__zz_when_Fp16Ops_l123_14 = {1'd0, _zz_when_Fp16Ops_l123_12};
  assign _zz__zz_when_Fp16Ops_l123_14_2 = _zz_when_Fp16Ops_l123_13;
  assign _zz__zz_when_Fp16Ops_l123_14_1 = {10'd0, _zz__zz_when_Fp16Ops_l123_14_2};
  assign _zz__zz_when_Fp16Ops_l130_4_1 = ($signed(_zz__zz_when_Fp16Ops_l130_4_2) + $signed(_zz__zz_when_Fp16Ops_l130_4_10));
  assign _zz__zz_when_Fp16Ops_l130_4_2 = ($signed(_zz__zz_when_Fp16Ops_l130_4_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l130_4_3 = ($signed(_zz__zz_when_Fp16Ops_l130_4_4) + $signed(_zz__zz_when_Fp16Ops_l130_4_7));
  assign _zz__zz_when_Fp16Ops_l130_4_4 = _zz__zz_when_Fp16Ops_l130_4_5;
  assign _zz__zz_when_Fp16Ops_l130_4_6 = _zz_when_Fp16Ops_l78_23[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_4_5 = {3'd0, _zz__zz_when_Fp16Ops_l130_4_6};
  assign _zz__zz_when_Fp16Ops_l130_4_7 = _zz__zz_when_Fp16Ops_l130_4_8;
  assign _zz__zz_when_Fp16Ops_l130_4_9 = _zz_when_Fp16Ops_l78_24[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_4_8 = {3'd0, _zz__zz_when_Fp16Ops_l130_4_9};
  assign _zz__zz_when_Fp16Ops_l130_4_10 = _zz__zz_when_Fp16Ops_l130_4_11;
  assign _zz__zz_when_Fp16Ops_l130_4_12 = when_Fp16Ops_l110_4;
  assign _zz__zz_when_Fp16Ops_l130_4_11 = {7'd0, _zz__zz_when_Fp16Ops_l130_4_12};
  assign _zz__zz_when_Fp16Ops_l130_4_13 = _zz__zz_when_Fp16Ops_l130_4_14;
  assign _zz__zz_when_Fp16Ops_l130_4_15 = when_Fp16Ops_l123_4;
  assign _zz__zz_when_Fp16Ops_l130_4_14 = {7'd0, _zz__zz_when_Fp16Ops_l130_4_15};
  assign _zz__zz_dequant_fp16_4 = _zz_when_Fp16Ops_l130_4[4 : 0];
  assign _zz__zz_when_Fp16Ops_l398_15 = (- accum_int_5);
  assign _zz__zz_when_Fp16Ops_l404_32 = (4'b0100 + _zz__zz_when_Fp16Ops_l404_32_1);
  assign _zz__zz_when_Fp16Ops_l404_32_1 = {1'd0, _zz_when_Fp16Ops_l404_31};
  assign _zz__zz_when_Fp16Ops_l404_32_2 = {1'd0, _zz_when_Fp16Ops_l404_31};
  assign _zz__zz_when_Fp16Ops_l404_33 = (5'h08 + _zz__zz_when_Fp16Ops_l404_33_1);
  assign _zz__zz_when_Fp16Ops_l404_33_1 = {1'd0, _zz_when_Fp16Ops_l404_32};
  assign _zz__zz_when_Fp16Ops_l404_33_2 = {1'd0, _zz_when_Fp16Ops_l404_32};
  assign _zz__zz_when_Fp16Ops_l404_34 = (6'h10 + _zz__zz_when_Fp16Ops_l404_34_1);
  assign _zz__zz_when_Fp16Ops_l404_34_1 = {1'd0, _zz_when_Fp16Ops_l404_33};
  assign _zz__zz_when_Fp16Ops_l404_34_2 = {1'd0, _zz_when_Fp16Ops_l404_33};
  assign _zz__zz_when_Fp16Ops_l398_17_1 = _zz_when_Fp16Ops_l398_16[30 : 21];
  assign _zz__zz_when_Fp16Ops_l398_17 = {1'd0, _zz__zz_when_Fp16Ops_l398_17_1};
  assign _zz__zz_when_Fp16Ops_l398_17_3 = _zz_when_Fp16Ops_l398_16[20];
  assign _zz__zz_when_Fp16Ops_l398_17_2 = {10'd0, _zz__zz_when_Fp16Ops_l398_17_3};
  assign _zz__zz_when_Fp16Ops_l404_35 = (7'h2e - _zz__zz_when_Fp16Ops_l404_35_1);
  assign _zz__zz_when_Fp16Ops_l404_35_1 = {1'd0, _zz_when_Fp16Ops_l404_34};
  assign _zz__zz_when_Fp16Ops_l404_35_3 = when_Fp16Ops_l398_5;
  assign _zz__zz_when_Fp16Ops_l404_35_2 = {6'd0, _zz__zz_when_Fp16Ops_l404_35_3};
  assign _zz__zz_when_Fp16Ops_l123_17 = {1'd0, _zz_when_Fp16Ops_l123_15};
  assign _zz__zz_when_Fp16Ops_l123_17_2 = _zz_when_Fp16Ops_l123_16;
  assign _zz__zz_when_Fp16Ops_l123_17_1 = {10'd0, _zz__zz_when_Fp16Ops_l123_17_2};
  assign _zz__zz_when_Fp16Ops_l130_5_1 = ($signed(_zz__zz_when_Fp16Ops_l130_5_2) + $signed(_zz__zz_when_Fp16Ops_l130_5_10));
  assign _zz__zz_when_Fp16Ops_l130_5_2 = ($signed(_zz__zz_when_Fp16Ops_l130_5_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l130_5_3 = ($signed(_zz__zz_when_Fp16Ops_l130_5_4) + $signed(_zz__zz_when_Fp16Ops_l130_5_7));
  assign _zz__zz_when_Fp16Ops_l130_5_4 = _zz__zz_when_Fp16Ops_l130_5_5;
  assign _zz__zz_when_Fp16Ops_l130_5_6 = _zz_when_Fp16Ops_l78_28[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_5_5 = {3'd0, _zz__zz_when_Fp16Ops_l130_5_6};
  assign _zz__zz_when_Fp16Ops_l130_5_7 = _zz__zz_when_Fp16Ops_l130_5_8;
  assign _zz__zz_when_Fp16Ops_l130_5_9 = _zz_when_Fp16Ops_l78_29[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_5_8 = {3'd0, _zz__zz_when_Fp16Ops_l130_5_9};
  assign _zz__zz_when_Fp16Ops_l130_5_10 = _zz__zz_when_Fp16Ops_l130_5_11;
  assign _zz__zz_when_Fp16Ops_l130_5_12 = when_Fp16Ops_l110_5;
  assign _zz__zz_when_Fp16Ops_l130_5_11 = {7'd0, _zz__zz_when_Fp16Ops_l130_5_12};
  assign _zz__zz_when_Fp16Ops_l130_5_13 = _zz__zz_when_Fp16Ops_l130_5_14;
  assign _zz__zz_when_Fp16Ops_l130_5_15 = when_Fp16Ops_l123_5;
  assign _zz__zz_when_Fp16Ops_l130_5_14 = {7'd0, _zz__zz_when_Fp16Ops_l130_5_15};
  assign _zz__zz_dequant_fp16_5 = _zz_when_Fp16Ops_l130_5[4 : 0];
  assign _zz__zz_when_Fp16Ops_l398_18 = (- accum_int_6);
  assign _zz__zz_when_Fp16Ops_l404_38 = (4'b0100 + _zz__zz_when_Fp16Ops_l404_38_1);
  assign _zz__zz_when_Fp16Ops_l404_38_1 = {1'd0, _zz_when_Fp16Ops_l404_37};
  assign _zz__zz_when_Fp16Ops_l404_38_2 = {1'd0, _zz_when_Fp16Ops_l404_37};
  assign _zz__zz_when_Fp16Ops_l404_39 = (5'h08 + _zz__zz_when_Fp16Ops_l404_39_1);
  assign _zz__zz_when_Fp16Ops_l404_39_1 = {1'd0, _zz_when_Fp16Ops_l404_38};
  assign _zz__zz_when_Fp16Ops_l404_39_2 = {1'd0, _zz_when_Fp16Ops_l404_38};
  assign _zz__zz_when_Fp16Ops_l404_40 = (6'h10 + _zz__zz_when_Fp16Ops_l404_40_1);
  assign _zz__zz_when_Fp16Ops_l404_40_1 = {1'd0, _zz_when_Fp16Ops_l404_39};
  assign _zz__zz_when_Fp16Ops_l404_40_2 = {1'd0, _zz_when_Fp16Ops_l404_39};
  assign _zz__zz_when_Fp16Ops_l398_20_1 = _zz_when_Fp16Ops_l398_19[30 : 21];
  assign _zz__zz_when_Fp16Ops_l398_20 = {1'd0, _zz__zz_when_Fp16Ops_l398_20_1};
  assign _zz__zz_when_Fp16Ops_l398_20_3 = _zz_when_Fp16Ops_l398_19[20];
  assign _zz__zz_when_Fp16Ops_l398_20_2 = {10'd0, _zz__zz_when_Fp16Ops_l398_20_3};
  assign _zz__zz_when_Fp16Ops_l404_41 = (7'h2e - _zz__zz_when_Fp16Ops_l404_41_1);
  assign _zz__zz_when_Fp16Ops_l404_41_1 = {1'd0, _zz_when_Fp16Ops_l404_40};
  assign _zz__zz_when_Fp16Ops_l404_41_3 = when_Fp16Ops_l398_6;
  assign _zz__zz_when_Fp16Ops_l404_41_2 = {6'd0, _zz__zz_when_Fp16Ops_l404_41_3};
  assign _zz__zz_when_Fp16Ops_l123_20 = {1'd0, _zz_when_Fp16Ops_l123_18};
  assign _zz__zz_when_Fp16Ops_l123_20_2 = _zz_when_Fp16Ops_l123_19;
  assign _zz__zz_when_Fp16Ops_l123_20_1 = {10'd0, _zz__zz_when_Fp16Ops_l123_20_2};
  assign _zz__zz_when_Fp16Ops_l130_6_1 = ($signed(_zz__zz_when_Fp16Ops_l130_6_2) + $signed(_zz__zz_when_Fp16Ops_l130_6_10));
  assign _zz__zz_when_Fp16Ops_l130_6_2 = ($signed(_zz__zz_when_Fp16Ops_l130_6_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l130_6_3 = ($signed(_zz__zz_when_Fp16Ops_l130_6_4) + $signed(_zz__zz_when_Fp16Ops_l130_6_7));
  assign _zz__zz_when_Fp16Ops_l130_6_4 = _zz__zz_when_Fp16Ops_l130_6_5;
  assign _zz__zz_when_Fp16Ops_l130_6_6 = _zz_when_Fp16Ops_l78_33[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_6_5 = {3'd0, _zz__zz_when_Fp16Ops_l130_6_6};
  assign _zz__zz_when_Fp16Ops_l130_6_7 = _zz__zz_when_Fp16Ops_l130_6_8;
  assign _zz__zz_when_Fp16Ops_l130_6_9 = _zz_when_Fp16Ops_l78_34[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_6_8 = {3'd0, _zz__zz_when_Fp16Ops_l130_6_9};
  assign _zz__zz_when_Fp16Ops_l130_6_10 = _zz__zz_when_Fp16Ops_l130_6_11;
  assign _zz__zz_when_Fp16Ops_l130_6_12 = when_Fp16Ops_l110_6;
  assign _zz__zz_when_Fp16Ops_l130_6_11 = {7'd0, _zz__zz_when_Fp16Ops_l130_6_12};
  assign _zz__zz_when_Fp16Ops_l130_6_13 = _zz__zz_when_Fp16Ops_l130_6_14;
  assign _zz__zz_when_Fp16Ops_l130_6_15 = when_Fp16Ops_l123_6;
  assign _zz__zz_when_Fp16Ops_l130_6_14 = {7'd0, _zz__zz_when_Fp16Ops_l130_6_15};
  assign _zz__zz_dequant_fp16_6 = _zz_when_Fp16Ops_l130_6[4 : 0];
  assign _zz__zz_when_Fp16Ops_l398_21 = (- accum_int_7);
  assign _zz__zz_when_Fp16Ops_l404_44 = (4'b0100 + _zz__zz_when_Fp16Ops_l404_44_1);
  assign _zz__zz_when_Fp16Ops_l404_44_1 = {1'd0, _zz_when_Fp16Ops_l404_43};
  assign _zz__zz_when_Fp16Ops_l404_44_2 = {1'd0, _zz_when_Fp16Ops_l404_43};
  assign _zz__zz_when_Fp16Ops_l404_45 = (5'h08 + _zz__zz_when_Fp16Ops_l404_45_1);
  assign _zz__zz_when_Fp16Ops_l404_45_1 = {1'd0, _zz_when_Fp16Ops_l404_44};
  assign _zz__zz_when_Fp16Ops_l404_45_2 = {1'd0, _zz_when_Fp16Ops_l404_44};
  assign _zz__zz_when_Fp16Ops_l404_46 = (6'h10 + _zz__zz_when_Fp16Ops_l404_46_1);
  assign _zz__zz_when_Fp16Ops_l404_46_1 = {1'd0, _zz_when_Fp16Ops_l404_45};
  assign _zz__zz_when_Fp16Ops_l404_46_2 = {1'd0, _zz_when_Fp16Ops_l404_45};
  assign _zz__zz_when_Fp16Ops_l398_23_1 = _zz_when_Fp16Ops_l398_22[30 : 21];
  assign _zz__zz_when_Fp16Ops_l398_23 = {1'd0, _zz__zz_when_Fp16Ops_l398_23_1};
  assign _zz__zz_when_Fp16Ops_l398_23_3 = _zz_when_Fp16Ops_l398_22[20];
  assign _zz__zz_when_Fp16Ops_l398_23_2 = {10'd0, _zz__zz_when_Fp16Ops_l398_23_3};
  assign _zz__zz_when_Fp16Ops_l404_47 = (7'h2e - _zz__zz_when_Fp16Ops_l404_47_1);
  assign _zz__zz_when_Fp16Ops_l404_47_1 = {1'd0, _zz_when_Fp16Ops_l404_46};
  assign _zz__zz_when_Fp16Ops_l404_47_3 = when_Fp16Ops_l398_7;
  assign _zz__zz_when_Fp16Ops_l404_47_2 = {6'd0, _zz__zz_when_Fp16Ops_l404_47_3};
  assign _zz__zz_when_Fp16Ops_l123_23 = {1'd0, _zz_when_Fp16Ops_l123_21};
  assign _zz__zz_when_Fp16Ops_l123_23_2 = _zz_when_Fp16Ops_l123_22;
  assign _zz__zz_when_Fp16Ops_l123_23_1 = {10'd0, _zz__zz_when_Fp16Ops_l123_23_2};
  assign _zz__zz_when_Fp16Ops_l130_7_1 = ($signed(_zz__zz_when_Fp16Ops_l130_7_2) + $signed(_zz__zz_when_Fp16Ops_l130_7_10));
  assign _zz__zz_when_Fp16Ops_l130_7_2 = ($signed(_zz__zz_when_Fp16Ops_l130_7_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l130_7_3 = ($signed(_zz__zz_when_Fp16Ops_l130_7_4) + $signed(_zz__zz_when_Fp16Ops_l130_7_7));
  assign _zz__zz_when_Fp16Ops_l130_7_4 = _zz__zz_when_Fp16Ops_l130_7_5;
  assign _zz__zz_when_Fp16Ops_l130_7_6 = _zz_when_Fp16Ops_l78_38[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_7_5 = {3'd0, _zz__zz_when_Fp16Ops_l130_7_6};
  assign _zz__zz_when_Fp16Ops_l130_7_7 = _zz__zz_when_Fp16Ops_l130_7_8;
  assign _zz__zz_when_Fp16Ops_l130_7_9 = _zz_when_Fp16Ops_l78_39[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_7_8 = {3'd0, _zz__zz_when_Fp16Ops_l130_7_9};
  assign _zz__zz_when_Fp16Ops_l130_7_10 = _zz__zz_when_Fp16Ops_l130_7_11;
  assign _zz__zz_when_Fp16Ops_l130_7_12 = when_Fp16Ops_l110_7;
  assign _zz__zz_when_Fp16Ops_l130_7_11 = {7'd0, _zz__zz_when_Fp16Ops_l130_7_12};
  assign _zz__zz_when_Fp16Ops_l130_7_13 = _zz__zz_when_Fp16Ops_l130_7_14;
  assign _zz__zz_when_Fp16Ops_l130_7_15 = when_Fp16Ops_l123_7;
  assign _zz__zz_when_Fp16Ops_l130_7_14 = {7'd0, _zz__zz_when_Fp16Ops_l130_7_15};
  assign _zz__zz_dequant_fp16_7 = _zz_when_Fp16Ops_l130_7[4 : 0];
  assign _zz__zz_pe_weight_int_0_0 = io_weights[3 : 0];
  assign _zz__zz_pe_weight_int_0_1 = io_weights[7 : 4];
  assign _zz__zz_pe_weight_int_0_2 = io_weights[11 : 8];
  assign _zz__zz_pe_weight_int_0_3 = io_weights[15 : 12];
  assign _zz__zz_pe_weight_int_0_4 = io_weights[19 : 16];
  assign _zz__zz_pe_weight_int_0_5 = io_weights[23 : 20];
  assign _zz__zz_pe_weight_int_0_6 = io_weights[27 : 24];
  assign _zz__zz_pe_weight_int_0_7 = io_weights[31 : 28];
  assign _zz__zz_when_Fp16Ops_l123_26 = {1'd0, _zz_when_Fp16Ops_l123_24};
  assign _zz__zz_when_Fp16Ops_l123_26_2 = _zz_when_Fp16Ops_l123_25;
  assign _zz__zz_when_Fp16Ops_l123_26_1 = {10'd0, _zz__zz_when_Fp16Ops_l123_26_2};
  assign _zz__zz_when_Fp16Ops_l130_8_1 = ($signed(_zz__zz_when_Fp16Ops_l130_8_2) + $signed(_zz__zz_when_Fp16Ops_l130_8_10));
  assign _zz__zz_when_Fp16Ops_l130_8_2 = ($signed(_zz__zz_when_Fp16Ops_l130_8_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l130_8_3 = ($signed(_zz__zz_when_Fp16Ops_l130_8_4) + $signed(_zz__zz_when_Fp16Ops_l130_8_7));
  assign _zz__zz_when_Fp16Ops_l130_8_4 = _zz__zz_when_Fp16Ops_l130_8_5;
  assign _zz__zz_when_Fp16Ops_l130_8_6 = _zz_when_Fp16Ops_l78_41[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_8_5 = {3'd0, _zz__zz_when_Fp16Ops_l130_8_6};
  assign _zz__zz_when_Fp16Ops_l130_8_7 = _zz__zz_when_Fp16Ops_l130_8_8;
  assign _zz__zz_when_Fp16Ops_l130_8_9 = _zz_when_Fp16Ops_l78_42[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_8_8 = {3'd0, _zz__zz_when_Fp16Ops_l130_8_9};
  assign _zz__zz_when_Fp16Ops_l130_8_10 = _zz__zz_when_Fp16Ops_l130_8_11;
  assign _zz__zz_when_Fp16Ops_l130_8_12 = when_Fp16Ops_l110_8;
  assign _zz__zz_when_Fp16Ops_l130_8_11 = {7'd0, _zz__zz_when_Fp16Ops_l130_8_12};
  assign _zz__zz_when_Fp16Ops_l130_8_13 = _zz__zz_when_Fp16Ops_l130_8_14;
  assign _zz__zz_when_Fp16Ops_l130_8_15 = when_Fp16Ops_l123_8;
  assign _zz__zz_when_Fp16Ops_l130_8_14 = {7'd0, _zz__zz_when_Fp16Ops_l130_8_15};
  assign _zz__zz_when_Fp16Ops_l188 = _zz_when_Fp16Ops_l130_8[4 : 0];
  assign _zz__zz_when_Fp16Ops_l234_2 = {1'd0, _zz_when_Fp16Ops_l234};
  assign _zz__zz_when_Fp16Ops_l234_2_1 = {1'd0, _zz_when_Fp16Ops_l234_1};
  assign _zz__zz_when_Fp16Ops_l234_2_2 = {1'd0, _zz_when_Fp16Ops_l234};
  assign _zz__zz_when_Fp16Ops_l234_2_3 = {1'd0, _zz_when_Fp16Ops_l234_1};
  assign _zz__zz_when_Fp16Ops_l300_1_1 = _zz_when_Fp16Ops_l300[11 : 2];
  assign _zz__zz_when_Fp16Ops_l300_1 = {1'd0, _zz__zz_when_Fp16Ops_l300_1_1};
  assign _zz__zz_when_Fp16Ops_l300_1_3 = _zz_when_Fp16Ops_l300[1];
  assign _zz__zz_when_Fp16Ops_l300_1_2 = {10'd0, _zz__zz_when_Fp16Ops_l300_1_3};
  assign _zz__zz_when_Fp16Ops_l306 = ($signed(_zz__zz_when_Fp16Ops_l306_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l306_1 = ($signed(_zz__zz_when_Fp16Ops_l306_2) + $signed(_zz__zz_when_Fp16Ops_l306_4));
  assign _zz__zz_when_Fp16Ops_l306_2 = _zz__zz_when_Fp16Ops_l306_3;
  assign _zz__zz_when_Fp16Ops_l306_3 = {3'd0, _zz_when_Fp16Ops_l215_2};
  assign _zz__zz_when_Fp16Ops_l306_4 = _zz__zz_when_Fp16Ops_l306_5;
  assign _zz__zz_when_Fp16Ops_l306_5 = {4'd0, switch_Fp16Ops_l274};
  assign _zz__zz_when_Fp16Ops_l306_6 = _zz__zz_when_Fp16Ops_l306_7;
  assign _zz__zz_when_Fp16Ops_l306_8 = when_Fp16Ops_l300;
  assign _zz__zz_when_Fp16Ops_l306_7 = {7'd0, _zz__zz_when_Fp16Ops_l306_8};
  assign _zz__zz_accum_fp_0 = _zz_when_Fp16Ops_l306[4 : 0];
  assign _zz_accum_int_0_1 = ($signed(_zz_accum_int_0_2) * $signed(_zz_accum_int_0_6));
  assign _zz_accum_int_0 = _zz_accum_int_0_1[31:0];
  assign _zz_accum_int_0_3 = (activeBuf ? _zz_accum_int_0_4 : _zz_accum_int_0_5);
  assign _zz_accum_int_0_2 = {{24{_zz_accum_int_0_3[7]}}, _zz_accum_int_0_3};
  assign _zz_accum_int_0_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l123_29 = {1'd0, _zz_when_Fp16Ops_l123_27};
  assign _zz__zz_when_Fp16Ops_l123_29_2 = _zz_when_Fp16Ops_l123_28;
  assign _zz__zz_when_Fp16Ops_l123_29_1 = {10'd0, _zz__zz_when_Fp16Ops_l123_29_2};
  assign _zz__zz_when_Fp16Ops_l130_9_1 = ($signed(_zz__zz_when_Fp16Ops_l130_9_2) + $signed(_zz__zz_when_Fp16Ops_l130_9_10));
  assign _zz__zz_when_Fp16Ops_l130_9_2 = ($signed(_zz__zz_when_Fp16Ops_l130_9_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l130_9_3 = ($signed(_zz__zz_when_Fp16Ops_l130_9_4) + $signed(_zz__zz_when_Fp16Ops_l130_9_7));
  assign _zz__zz_when_Fp16Ops_l130_9_4 = _zz__zz_when_Fp16Ops_l130_9_5;
  assign _zz__zz_when_Fp16Ops_l130_9_6 = _zz_when_Fp16Ops_l78_44[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_9_5 = {3'd0, _zz__zz_when_Fp16Ops_l130_9_6};
  assign _zz__zz_when_Fp16Ops_l130_9_7 = _zz__zz_when_Fp16Ops_l130_9_8;
  assign _zz__zz_when_Fp16Ops_l130_9_9 = _zz_when_Fp16Ops_l78_45[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_9_8 = {3'd0, _zz__zz_when_Fp16Ops_l130_9_9};
  assign _zz__zz_when_Fp16Ops_l130_9_10 = _zz__zz_when_Fp16Ops_l130_9_11;
  assign _zz__zz_when_Fp16Ops_l130_9_12 = when_Fp16Ops_l110_9;
  assign _zz__zz_when_Fp16Ops_l130_9_11 = {7'd0, _zz__zz_when_Fp16Ops_l130_9_12};
  assign _zz__zz_when_Fp16Ops_l130_9_13 = _zz__zz_when_Fp16Ops_l130_9_14;
  assign _zz__zz_when_Fp16Ops_l130_9_15 = when_Fp16Ops_l123_9;
  assign _zz__zz_when_Fp16Ops_l130_9_14 = {7'd0, _zz__zz_when_Fp16Ops_l130_9_15};
  assign _zz__zz_when_Fp16Ops_l188_4 = _zz_when_Fp16Ops_l130_9[4 : 0];
  assign _zz__zz_when_Fp16Ops_l234_5 = {1'd0, _zz_when_Fp16Ops_l234_3};
  assign _zz__zz_when_Fp16Ops_l234_5_1 = {1'd0, _zz_when_Fp16Ops_l234_4};
  assign _zz__zz_when_Fp16Ops_l234_5_2 = {1'd0, _zz_when_Fp16Ops_l234_3};
  assign _zz__zz_when_Fp16Ops_l234_5_3 = {1'd0, _zz_when_Fp16Ops_l234_4};
  assign _zz__zz_when_Fp16Ops_l300_3_1 = _zz_when_Fp16Ops_l300_2[11 : 2];
  assign _zz__zz_when_Fp16Ops_l300_3 = {1'd0, _zz__zz_when_Fp16Ops_l300_3_1};
  assign _zz__zz_when_Fp16Ops_l300_3_3 = _zz_when_Fp16Ops_l300_2[1];
  assign _zz__zz_when_Fp16Ops_l300_3_2 = {10'd0, _zz__zz_when_Fp16Ops_l300_3_3};
  assign _zz__zz_when_Fp16Ops_l306_1_1 = ($signed(_zz__zz_when_Fp16Ops_l306_1_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l306_1_2 = ($signed(_zz__zz_when_Fp16Ops_l306_1_3) + $signed(_zz__zz_when_Fp16Ops_l306_1_5));
  assign _zz__zz_when_Fp16Ops_l306_1_3 = _zz__zz_when_Fp16Ops_l306_1_4;
  assign _zz__zz_when_Fp16Ops_l306_1_4 = {3'd0, _zz_when_Fp16Ops_l215_6};
  assign _zz__zz_when_Fp16Ops_l306_1_5 = _zz__zz_when_Fp16Ops_l306_1_6;
  assign _zz__zz_when_Fp16Ops_l306_1_6 = {4'd0, switch_Fp16Ops_l274_1};
  assign _zz__zz_when_Fp16Ops_l306_1_7 = _zz__zz_when_Fp16Ops_l306_1_8;
  assign _zz__zz_when_Fp16Ops_l306_1_9 = when_Fp16Ops_l300_1;
  assign _zz__zz_when_Fp16Ops_l306_1_8 = {7'd0, _zz__zz_when_Fp16Ops_l306_1_9};
  assign _zz__zz_accum_fp_1 = _zz_when_Fp16Ops_l306_1[4 : 0];
  assign _zz_accum_int_1_1 = ($signed(_zz_accum_int_1_2) * $signed(_zz_accum_int_1_6));
  assign _zz_accum_int_1 = _zz_accum_int_1_1[31:0];
  assign _zz_accum_int_1_3 = (activeBuf ? _zz_accum_int_1_4 : _zz_accum_int_1_5);
  assign _zz_accum_int_1_2 = {{24{_zz_accum_int_1_3[7]}}, _zz_accum_int_1_3};
  assign _zz_accum_int_1_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l123_32 = {1'd0, _zz_when_Fp16Ops_l123_30};
  assign _zz__zz_when_Fp16Ops_l123_32_2 = _zz_when_Fp16Ops_l123_31;
  assign _zz__zz_when_Fp16Ops_l123_32_1 = {10'd0, _zz__zz_when_Fp16Ops_l123_32_2};
  assign _zz__zz_when_Fp16Ops_l130_10_1 = ($signed(_zz__zz_when_Fp16Ops_l130_10_2) + $signed(_zz__zz_when_Fp16Ops_l130_10_10));
  assign _zz__zz_when_Fp16Ops_l130_10_2 = ($signed(_zz__zz_when_Fp16Ops_l130_10_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l130_10_3 = ($signed(_zz__zz_when_Fp16Ops_l130_10_4) + $signed(_zz__zz_when_Fp16Ops_l130_10_7));
  assign _zz__zz_when_Fp16Ops_l130_10_4 = _zz__zz_when_Fp16Ops_l130_10_5;
  assign _zz__zz_when_Fp16Ops_l130_10_6 = _zz_when_Fp16Ops_l78_47[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_10_5 = {3'd0, _zz__zz_when_Fp16Ops_l130_10_6};
  assign _zz__zz_when_Fp16Ops_l130_10_7 = _zz__zz_when_Fp16Ops_l130_10_8;
  assign _zz__zz_when_Fp16Ops_l130_10_9 = _zz_when_Fp16Ops_l78_48[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_10_8 = {3'd0, _zz__zz_when_Fp16Ops_l130_10_9};
  assign _zz__zz_when_Fp16Ops_l130_10_10 = _zz__zz_when_Fp16Ops_l130_10_11;
  assign _zz__zz_when_Fp16Ops_l130_10_12 = when_Fp16Ops_l110_10;
  assign _zz__zz_when_Fp16Ops_l130_10_11 = {7'd0, _zz__zz_when_Fp16Ops_l130_10_12};
  assign _zz__zz_when_Fp16Ops_l130_10_13 = _zz__zz_when_Fp16Ops_l130_10_14;
  assign _zz__zz_when_Fp16Ops_l130_10_15 = when_Fp16Ops_l123_10;
  assign _zz__zz_when_Fp16Ops_l130_10_14 = {7'd0, _zz__zz_when_Fp16Ops_l130_10_15};
  assign _zz__zz_when_Fp16Ops_l188_8 = _zz_when_Fp16Ops_l130_10[4 : 0];
  assign _zz__zz_when_Fp16Ops_l234_8 = {1'd0, _zz_when_Fp16Ops_l234_6};
  assign _zz__zz_when_Fp16Ops_l234_8_1 = {1'd0, _zz_when_Fp16Ops_l234_7};
  assign _zz__zz_when_Fp16Ops_l234_8_2 = {1'd0, _zz_when_Fp16Ops_l234_6};
  assign _zz__zz_when_Fp16Ops_l234_8_3 = {1'd0, _zz_when_Fp16Ops_l234_7};
  assign _zz__zz_when_Fp16Ops_l300_5_1 = _zz_when_Fp16Ops_l300_4[11 : 2];
  assign _zz__zz_when_Fp16Ops_l300_5 = {1'd0, _zz__zz_when_Fp16Ops_l300_5_1};
  assign _zz__zz_when_Fp16Ops_l300_5_3 = _zz_when_Fp16Ops_l300_4[1];
  assign _zz__zz_when_Fp16Ops_l300_5_2 = {10'd0, _zz__zz_when_Fp16Ops_l300_5_3};
  assign _zz__zz_when_Fp16Ops_l306_2_1 = ($signed(_zz__zz_when_Fp16Ops_l306_2_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l306_2_2 = ($signed(_zz__zz_when_Fp16Ops_l306_2_3) + $signed(_zz__zz_when_Fp16Ops_l306_2_5));
  assign _zz__zz_when_Fp16Ops_l306_2_3 = _zz__zz_when_Fp16Ops_l306_2_4;
  assign _zz__zz_when_Fp16Ops_l306_2_4 = {3'd0, _zz_when_Fp16Ops_l215_10};
  assign _zz__zz_when_Fp16Ops_l306_2_5 = _zz__zz_when_Fp16Ops_l306_2_6;
  assign _zz__zz_when_Fp16Ops_l306_2_6 = {4'd0, switch_Fp16Ops_l274_2};
  assign _zz__zz_when_Fp16Ops_l306_2_7 = _zz__zz_when_Fp16Ops_l306_2_8;
  assign _zz__zz_when_Fp16Ops_l306_2_9 = when_Fp16Ops_l300_2;
  assign _zz__zz_when_Fp16Ops_l306_2_8 = {7'd0, _zz__zz_when_Fp16Ops_l306_2_9};
  assign _zz__zz_accum_fp_2 = _zz_when_Fp16Ops_l306_2[4 : 0];
  assign _zz_accum_int_2_1 = ($signed(_zz_accum_int_2_2) * $signed(_zz_accum_int_2_6));
  assign _zz_accum_int_2 = _zz_accum_int_2_1[31:0];
  assign _zz_accum_int_2_3 = (activeBuf ? _zz_accum_int_2_4 : _zz_accum_int_2_5);
  assign _zz_accum_int_2_2 = {{24{_zz_accum_int_2_3[7]}}, _zz_accum_int_2_3};
  assign _zz_accum_int_2_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l123_35 = {1'd0, _zz_when_Fp16Ops_l123_33};
  assign _zz__zz_when_Fp16Ops_l123_35_2 = _zz_when_Fp16Ops_l123_34;
  assign _zz__zz_when_Fp16Ops_l123_35_1 = {10'd0, _zz__zz_when_Fp16Ops_l123_35_2};
  assign _zz__zz_when_Fp16Ops_l130_11_1 = ($signed(_zz__zz_when_Fp16Ops_l130_11_2) + $signed(_zz__zz_when_Fp16Ops_l130_11_10));
  assign _zz__zz_when_Fp16Ops_l130_11_2 = ($signed(_zz__zz_when_Fp16Ops_l130_11_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l130_11_3 = ($signed(_zz__zz_when_Fp16Ops_l130_11_4) + $signed(_zz__zz_when_Fp16Ops_l130_11_7));
  assign _zz__zz_when_Fp16Ops_l130_11_4 = _zz__zz_when_Fp16Ops_l130_11_5;
  assign _zz__zz_when_Fp16Ops_l130_11_6 = _zz_when_Fp16Ops_l78_50[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_11_5 = {3'd0, _zz__zz_when_Fp16Ops_l130_11_6};
  assign _zz__zz_when_Fp16Ops_l130_11_7 = _zz__zz_when_Fp16Ops_l130_11_8;
  assign _zz__zz_when_Fp16Ops_l130_11_9 = _zz_when_Fp16Ops_l78_51[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_11_8 = {3'd0, _zz__zz_when_Fp16Ops_l130_11_9};
  assign _zz__zz_when_Fp16Ops_l130_11_10 = _zz__zz_when_Fp16Ops_l130_11_11;
  assign _zz__zz_when_Fp16Ops_l130_11_12 = when_Fp16Ops_l110_11;
  assign _zz__zz_when_Fp16Ops_l130_11_11 = {7'd0, _zz__zz_when_Fp16Ops_l130_11_12};
  assign _zz__zz_when_Fp16Ops_l130_11_13 = _zz__zz_when_Fp16Ops_l130_11_14;
  assign _zz__zz_when_Fp16Ops_l130_11_15 = when_Fp16Ops_l123_11;
  assign _zz__zz_when_Fp16Ops_l130_11_14 = {7'd0, _zz__zz_when_Fp16Ops_l130_11_15};
  assign _zz__zz_when_Fp16Ops_l188_12 = _zz_when_Fp16Ops_l130_11[4 : 0];
  assign _zz__zz_when_Fp16Ops_l234_11 = {1'd0, _zz_when_Fp16Ops_l234_9};
  assign _zz__zz_when_Fp16Ops_l234_11_1 = {1'd0, _zz_when_Fp16Ops_l234_10};
  assign _zz__zz_when_Fp16Ops_l234_11_2 = {1'd0, _zz_when_Fp16Ops_l234_9};
  assign _zz__zz_when_Fp16Ops_l234_11_3 = {1'd0, _zz_when_Fp16Ops_l234_10};
  assign _zz__zz_when_Fp16Ops_l300_7_1 = _zz_when_Fp16Ops_l300_6[11 : 2];
  assign _zz__zz_when_Fp16Ops_l300_7 = {1'd0, _zz__zz_when_Fp16Ops_l300_7_1};
  assign _zz__zz_when_Fp16Ops_l300_7_3 = _zz_when_Fp16Ops_l300_6[1];
  assign _zz__zz_when_Fp16Ops_l300_7_2 = {10'd0, _zz__zz_when_Fp16Ops_l300_7_3};
  assign _zz__zz_when_Fp16Ops_l306_3_1 = ($signed(_zz__zz_when_Fp16Ops_l306_3_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l306_3_2 = ($signed(_zz__zz_when_Fp16Ops_l306_3_3) + $signed(_zz__zz_when_Fp16Ops_l306_3_5));
  assign _zz__zz_when_Fp16Ops_l306_3_3 = _zz__zz_when_Fp16Ops_l306_3_4;
  assign _zz__zz_when_Fp16Ops_l306_3_4 = {3'd0, _zz_when_Fp16Ops_l215_14};
  assign _zz__zz_when_Fp16Ops_l306_3_5 = _zz__zz_when_Fp16Ops_l306_3_6;
  assign _zz__zz_when_Fp16Ops_l306_3_6 = {4'd0, switch_Fp16Ops_l274_3};
  assign _zz__zz_when_Fp16Ops_l306_3_7 = _zz__zz_when_Fp16Ops_l306_3_8;
  assign _zz__zz_when_Fp16Ops_l306_3_9 = when_Fp16Ops_l300_3;
  assign _zz__zz_when_Fp16Ops_l306_3_8 = {7'd0, _zz__zz_when_Fp16Ops_l306_3_9};
  assign _zz__zz_accum_fp_3 = _zz_when_Fp16Ops_l306_3[4 : 0];
  assign _zz_accum_int_3_1 = ($signed(_zz_accum_int_3_2) * $signed(_zz_accum_int_3_6));
  assign _zz_accum_int_3 = _zz_accum_int_3_1[31:0];
  assign _zz_accum_int_3_3 = (activeBuf ? _zz_accum_int_3_4 : _zz_accum_int_3_5);
  assign _zz_accum_int_3_2 = {{24{_zz_accum_int_3_3[7]}}, _zz_accum_int_3_3};
  assign _zz_accum_int_3_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l123_38 = {1'd0, _zz_when_Fp16Ops_l123_36};
  assign _zz__zz_when_Fp16Ops_l123_38_2 = _zz_when_Fp16Ops_l123_37;
  assign _zz__zz_when_Fp16Ops_l123_38_1 = {10'd0, _zz__zz_when_Fp16Ops_l123_38_2};
  assign _zz__zz_when_Fp16Ops_l130_12_1 = ($signed(_zz__zz_when_Fp16Ops_l130_12_2) + $signed(_zz__zz_when_Fp16Ops_l130_12_10));
  assign _zz__zz_when_Fp16Ops_l130_12_2 = ($signed(_zz__zz_when_Fp16Ops_l130_12_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l130_12_3 = ($signed(_zz__zz_when_Fp16Ops_l130_12_4) + $signed(_zz__zz_when_Fp16Ops_l130_12_7));
  assign _zz__zz_when_Fp16Ops_l130_12_4 = _zz__zz_when_Fp16Ops_l130_12_5;
  assign _zz__zz_when_Fp16Ops_l130_12_6 = _zz_when_Fp16Ops_l78_53[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_12_5 = {3'd0, _zz__zz_when_Fp16Ops_l130_12_6};
  assign _zz__zz_when_Fp16Ops_l130_12_7 = _zz__zz_when_Fp16Ops_l130_12_8;
  assign _zz__zz_when_Fp16Ops_l130_12_9 = _zz_when_Fp16Ops_l78_54[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_12_8 = {3'd0, _zz__zz_when_Fp16Ops_l130_12_9};
  assign _zz__zz_when_Fp16Ops_l130_12_10 = _zz__zz_when_Fp16Ops_l130_12_11;
  assign _zz__zz_when_Fp16Ops_l130_12_12 = when_Fp16Ops_l110_12;
  assign _zz__zz_when_Fp16Ops_l130_12_11 = {7'd0, _zz__zz_when_Fp16Ops_l130_12_12};
  assign _zz__zz_when_Fp16Ops_l130_12_13 = _zz__zz_when_Fp16Ops_l130_12_14;
  assign _zz__zz_when_Fp16Ops_l130_12_15 = when_Fp16Ops_l123_12;
  assign _zz__zz_when_Fp16Ops_l130_12_14 = {7'd0, _zz__zz_when_Fp16Ops_l130_12_15};
  assign _zz__zz_when_Fp16Ops_l188_16 = _zz_when_Fp16Ops_l130_12[4 : 0];
  assign _zz__zz_when_Fp16Ops_l234_14 = {1'd0, _zz_when_Fp16Ops_l234_12};
  assign _zz__zz_when_Fp16Ops_l234_14_1 = {1'd0, _zz_when_Fp16Ops_l234_13};
  assign _zz__zz_when_Fp16Ops_l234_14_2 = {1'd0, _zz_when_Fp16Ops_l234_12};
  assign _zz__zz_when_Fp16Ops_l234_14_3 = {1'd0, _zz_when_Fp16Ops_l234_13};
  assign _zz__zz_when_Fp16Ops_l300_9_1 = _zz_when_Fp16Ops_l300_8[11 : 2];
  assign _zz__zz_when_Fp16Ops_l300_9 = {1'd0, _zz__zz_when_Fp16Ops_l300_9_1};
  assign _zz__zz_when_Fp16Ops_l300_9_3 = _zz_when_Fp16Ops_l300_8[1];
  assign _zz__zz_when_Fp16Ops_l300_9_2 = {10'd0, _zz__zz_when_Fp16Ops_l300_9_3};
  assign _zz__zz_when_Fp16Ops_l306_4_1 = ($signed(_zz__zz_when_Fp16Ops_l306_4_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l306_4_2 = ($signed(_zz__zz_when_Fp16Ops_l306_4_3) + $signed(_zz__zz_when_Fp16Ops_l306_4_5));
  assign _zz__zz_when_Fp16Ops_l306_4_3 = _zz__zz_when_Fp16Ops_l306_4_4;
  assign _zz__zz_when_Fp16Ops_l306_4_4 = {3'd0, _zz_when_Fp16Ops_l215_18};
  assign _zz__zz_when_Fp16Ops_l306_4_5 = _zz__zz_when_Fp16Ops_l306_4_6;
  assign _zz__zz_when_Fp16Ops_l306_4_6 = {4'd0, switch_Fp16Ops_l274_4};
  assign _zz__zz_when_Fp16Ops_l306_4_7 = _zz__zz_when_Fp16Ops_l306_4_8;
  assign _zz__zz_when_Fp16Ops_l306_4_9 = when_Fp16Ops_l300_4;
  assign _zz__zz_when_Fp16Ops_l306_4_8 = {7'd0, _zz__zz_when_Fp16Ops_l306_4_9};
  assign _zz__zz_accum_fp_4 = _zz_when_Fp16Ops_l306_4[4 : 0];
  assign _zz_accum_int_4_1 = ($signed(_zz_accum_int_4_2) * $signed(_zz_accum_int_4_6));
  assign _zz_accum_int_4 = _zz_accum_int_4_1[31:0];
  assign _zz_accum_int_4_3 = (activeBuf ? _zz_accum_int_4_4 : _zz_accum_int_4_5);
  assign _zz_accum_int_4_2 = {{24{_zz_accum_int_4_3[7]}}, _zz_accum_int_4_3};
  assign _zz_accum_int_4_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l123_41 = {1'd0, _zz_when_Fp16Ops_l123_39};
  assign _zz__zz_when_Fp16Ops_l123_41_2 = _zz_when_Fp16Ops_l123_40;
  assign _zz__zz_when_Fp16Ops_l123_41_1 = {10'd0, _zz__zz_when_Fp16Ops_l123_41_2};
  assign _zz__zz_when_Fp16Ops_l130_13_1 = ($signed(_zz__zz_when_Fp16Ops_l130_13_2) + $signed(_zz__zz_when_Fp16Ops_l130_13_10));
  assign _zz__zz_when_Fp16Ops_l130_13_2 = ($signed(_zz__zz_when_Fp16Ops_l130_13_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l130_13_3 = ($signed(_zz__zz_when_Fp16Ops_l130_13_4) + $signed(_zz__zz_when_Fp16Ops_l130_13_7));
  assign _zz__zz_when_Fp16Ops_l130_13_4 = _zz__zz_when_Fp16Ops_l130_13_5;
  assign _zz__zz_when_Fp16Ops_l130_13_6 = _zz_when_Fp16Ops_l78_56[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_13_5 = {3'd0, _zz__zz_when_Fp16Ops_l130_13_6};
  assign _zz__zz_when_Fp16Ops_l130_13_7 = _zz__zz_when_Fp16Ops_l130_13_8;
  assign _zz__zz_when_Fp16Ops_l130_13_9 = _zz_when_Fp16Ops_l78_57[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_13_8 = {3'd0, _zz__zz_when_Fp16Ops_l130_13_9};
  assign _zz__zz_when_Fp16Ops_l130_13_10 = _zz__zz_when_Fp16Ops_l130_13_11;
  assign _zz__zz_when_Fp16Ops_l130_13_12 = when_Fp16Ops_l110_13;
  assign _zz__zz_when_Fp16Ops_l130_13_11 = {7'd0, _zz__zz_when_Fp16Ops_l130_13_12};
  assign _zz__zz_when_Fp16Ops_l130_13_13 = _zz__zz_when_Fp16Ops_l130_13_14;
  assign _zz__zz_when_Fp16Ops_l130_13_15 = when_Fp16Ops_l123_13;
  assign _zz__zz_when_Fp16Ops_l130_13_14 = {7'd0, _zz__zz_when_Fp16Ops_l130_13_15};
  assign _zz__zz_when_Fp16Ops_l188_20 = _zz_when_Fp16Ops_l130_13[4 : 0];
  assign _zz__zz_when_Fp16Ops_l234_17 = {1'd0, _zz_when_Fp16Ops_l234_15};
  assign _zz__zz_when_Fp16Ops_l234_17_1 = {1'd0, _zz_when_Fp16Ops_l234_16};
  assign _zz__zz_when_Fp16Ops_l234_17_2 = {1'd0, _zz_when_Fp16Ops_l234_15};
  assign _zz__zz_when_Fp16Ops_l234_17_3 = {1'd0, _zz_when_Fp16Ops_l234_16};
  assign _zz__zz_when_Fp16Ops_l300_11_1 = _zz_when_Fp16Ops_l300_10[11 : 2];
  assign _zz__zz_when_Fp16Ops_l300_11 = {1'd0, _zz__zz_when_Fp16Ops_l300_11_1};
  assign _zz__zz_when_Fp16Ops_l300_11_3 = _zz_when_Fp16Ops_l300_10[1];
  assign _zz__zz_when_Fp16Ops_l300_11_2 = {10'd0, _zz__zz_when_Fp16Ops_l300_11_3};
  assign _zz__zz_when_Fp16Ops_l306_5_1 = ($signed(_zz__zz_when_Fp16Ops_l306_5_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l306_5_2 = ($signed(_zz__zz_when_Fp16Ops_l306_5_3) + $signed(_zz__zz_when_Fp16Ops_l306_5_5));
  assign _zz__zz_when_Fp16Ops_l306_5_3 = _zz__zz_when_Fp16Ops_l306_5_4;
  assign _zz__zz_when_Fp16Ops_l306_5_4 = {3'd0, _zz_when_Fp16Ops_l215_22};
  assign _zz__zz_when_Fp16Ops_l306_5_5 = _zz__zz_when_Fp16Ops_l306_5_6;
  assign _zz__zz_when_Fp16Ops_l306_5_6 = {4'd0, switch_Fp16Ops_l274_5};
  assign _zz__zz_when_Fp16Ops_l306_5_7 = _zz__zz_when_Fp16Ops_l306_5_8;
  assign _zz__zz_when_Fp16Ops_l306_5_9 = when_Fp16Ops_l300_5;
  assign _zz__zz_when_Fp16Ops_l306_5_8 = {7'd0, _zz__zz_when_Fp16Ops_l306_5_9};
  assign _zz__zz_accum_fp_5 = _zz_when_Fp16Ops_l306_5[4 : 0];
  assign _zz_accum_int_5_1 = ($signed(_zz_accum_int_5_2) * $signed(_zz_accum_int_5_6));
  assign _zz_accum_int_5 = _zz_accum_int_5_1[31:0];
  assign _zz_accum_int_5_3 = (activeBuf ? _zz_accum_int_5_4 : _zz_accum_int_5_5);
  assign _zz_accum_int_5_2 = {{24{_zz_accum_int_5_3[7]}}, _zz_accum_int_5_3};
  assign _zz_accum_int_5_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l123_44 = {1'd0, _zz_when_Fp16Ops_l123_42};
  assign _zz__zz_when_Fp16Ops_l123_44_2 = _zz_when_Fp16Ops_l123_43;
  assign _zz__zz_when_Fp16Ops_l123_44_1 = {10'd0, _zz__zz_when_Fp16Ops_l123_44_2};
  assign _zz__zz_when_Fp16Ops_l130_14_1 = ($signed(_zz__zz_when_Fp16Ops_l130_14_2) + $signed(_zz__zz_when_Fp16Ops_l130_14_10));
  assign _zz__zz_when_Fp16Ops_l130_14_2 = ($signed(_zz__zz_when_Fp16Ops_l130_14_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l130_14_3 = ($signed(_zz__zz_when_Fp16Ops_l130_14_4) + $signed(_zz__zz_when_Fp16Ops_l130_14_7));
  assign _zz__zz_when_Fp16Ops_l130_14_4 = _zz__zz_when_Fp16Ops_l130_14_5;
  assign _zz__zz_when_Fp16Ops_l130_14_6 = _zz_when_Fp16Ops_l78_59[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_14_5 = {3'd0, _zz__zz_when_Fp16Ops_l130_14_6};
  assign _zz__zz_when_Fp16Ops_l130_14_7 = _zz__zz_when_Fp16Ops_l130_14_8;
  assign _zz__zz_when_Fp16Ops_l130_14_9 = _zz_when_Fp16Ops_l78_60[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_14_8 = {3'd0, _zz__zz_when_Fp16Ops_l130_14_9};
  assign _zz__zz_when_Fp16Ops_l130_14_10 = _zz__zz_when_Fp16Ops_l130_14_11;
  assign _zz__zz_when_Fp16Ops_l130_14_12 = when_Fp16Ops_l110_14;
  assign _zz__zz_when_Fp16Ops_l130_14_11 = {7'd0, _zz__zz_when_Fp16Ops_l130_14_12};
  assign _zz__zz_when_Fp16Ops_l130_14_13 = _zz__zz_when_Fp16Ops_l130_14_14;
  assign _zz__zz_when_Fp16Ops_l130_14_15 = when_Fp16Ops_l123_14;
  assign _zz__zz_when_Fp16Ops_l130_14_14 = {7'd0, _zz__zz_when_Fp16Ops_l130_14_15};
  assign _zz__zz_when_Fp16Ops_l188_24 = _zz_when_Fp16Ops_l130_14[4 : 0];
  assign _zz__zz_when_Fp16Ops_l234_20 = {1'd0, _zz_when_Fp16Ops_l234_18};
  assign _zz__zz_when_Fp16Ops_l234_20_1 = {1'd0, _zz_when_Fp16Ops_l234_19};
  assign _zz__zz_when_Fp16Ops_l234_20_2 = {1'd0, _zz_when_Fp16Ops_l234_18};
  assign _zz__zz_when_Fp16Ops_l234_20_3 = {1'd0, _zz_when_Fp16Ops_l234_19};
  assign _zz__zz_when_Fp16Ops_l300_13_1 = _zz_when_Fp16Ops_l300_12[11 : 2];
  assign _zz__zz_when_Fp16Ops_l300_13 = {1'd0, _zz__zz_when_Fp16Ops_l300_13_1};
  assign _zz__zz_when_Fp16Ops_l300_13_3 = _zz_when_Fp16Ops_l300_12[1];
  assign _zz__zz_when_Fp16Ops_l300_13_2 = {10'd0, _zz__zz_when_Fp16Ops_l300_13_3};
  assign _zz__zz_when_Fp16Ops_l306_6_1 = ($signed(_zz__zz_when_Fp16Ops_l306_6_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l306_6_2 = ($signed(_zz__zz_when_Fp16Ops_l306_6_3) + $signed(_zz__zz_when_Fp16Ops_l306_6_5));
  assign _zz__zz_when_Fp16Ops_l306_6_3 = _zz__zz_when_Fp16Ops_l306_6_4;
  assign _zz__zz_when_Fp16Ops_l306_6_4 = {3'd0, _zz_when_Fp16Ops_l215_26};
  assign _zz__zz_when_Fp16Ops_l306_6_5 = _zz__zz_when_Fp16Ops_l306_6_6;
  assign _zz__zz_when_Fp16Ops_l306_6_6 = {4'd0, switch_Fp16Ops_l274_6};
  assign _zz__zz_when_Fp16Ops_l306_6_7 = _zz__zz_when_Fp16Ops_l306_6_8;
  assign _zz__zz_when_Fp16Ops_l306_6_9 = when_Fp16Ops_l300_6;
  assign _zz__zz_when_Fp16Ops_l306_6_8 = {7'd0, _zz__zz_when_Fp16Ops_l306_6_9};
  assign _zz__zz_accum_fp_6 = _zz_when_Fp16Ops_l306_6[4 : 0];
  assign _zz_accum_int_6_1 = ($signed(_zz_accum_int_6_2) * $signed(_zz_accum_int_6_6));
  assign _zz_accum_int_6 = _zz_accum_int_6_1[31:0];
  assign _zz_accum_int_6_3 = (activeBuf ? _zz_accum_int_6_4 : _zz_accum_int_6_5);
  assign _zz_accum_int_6_2 = {{24{_zz_accum_int_6_3[7]}}, _zz_accum_int_6_3};
  assign _zz_accum_int_6_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l123_47 = {1'd0, _zz_when_Fp16Ops_l123_45};
  assign _zz__zz_when_Fp16Ops_l123_47_2 = _zz_when_Fp16Ops_l123_46;
  assign _zz__zz_when_Fp16Ops_l123_47_1 = {10'd0, _zz__zz_when_Fp16Ops_l123_47_2};
  assign _zz__zz_when_Fp16Ops_l130_15 = ($signed(_zz__zz_when_Fp16Ops_l130_15_1) + $signed(_zz__zz_when_Fp16Ops_l130_15_9));
  assign _zz__zz_when_Fp16Ops_l130_15_1 = ($signed(_zz__zz_when_Fp16Ops_l130_15_2) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l130_15_2 = ($signed(_zz__zz_when_Fp16Ops_l130_15_3) + $signed(_zz__zz_when_Fp16Ops_l130_15_6));
  assign _zz__zz_when_Fp16Ops_l130_15_3 = _zz__zz_when_Fp16Ops_l130_15_4;
  assign _zz__zz_when_Fp16Ops_l130_15_5 = _zz_when_Fp16Ops_l78_62[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_15_4 = {3'd0, _zz__zz_when_Fp16Ops_l130_15_5};
  assign _zz__zz_when_Fp16Ops_l130_15_6 = _zz__zz_when_Fp16Ops_l130_15_7;
  assign _zz__zz_when_Fp16Ops_l130_15_8 = _zz_when_Fp16Ops_l78_63[14 : 10];
  assign _zz__zz_when_Fp16Ops_l130_15_7 = {3'd0, _zz__zz_when_Fp16Ops_l130_15_8};
  assign _zz__zz_when_Fp16Ops_l130_15_9 = _zz__zz_when_Fp16Ops_l130_15_10;
  assign _zz__zz_when_Fp16Ops_l130_15_11 = when_Fp16Ops_l110_15;
  assign _zz__zz_when_Fp16Ops_l130_15_10 = {7'd0, _zz__zz_when_Fp16Ops_l130_15_11};
  assign _zz__zz_when_Fp16Ops_l130_15_12 = _zz__zz_when_Fp16Ops_l130_15_13;
  assign _zz__zz_when_Fp16Ops_l130_15_14 = when_Fp16Ops_l123_15;
  assign _zz__zz_when_Fp16Ops_l130_15_13 = {7'd0, _zz__zz_when_Fp16Ops_l130_15_14};
  assign _zz__zz_when_Fp16Ops_l188_28 = _zz_when_Fp16Ops_l130_15[4 : 0];
  assign _zz__zz_when_Fp16Ops_l234_23 = {1'd0, _zz_when_Fp16Ops_l234_21};
  assign _zz__zz_when_Fp16Ops_l234_23_1 = {1'd0, _zz_when_Fp16Ops_l234_22};
  assign _zz__zz_when_Fp16Ops_l234_23_2 = {1'd0, _zz_when_Fp16Ops_l234_21};
  assign _zz__zz_when_Fp16Ops_l234_23_3 = {1'd0, _zz_when_Fp16Ops_l234_22};
  assign _zz__zz_when_Fp16Ops_l300_15_1 = _zz_when_Fp16Ops_l300_14[11 : 2];
  assign _zz__zz_when_Fp16Ops_l300_15 = {1'd0, _zz__zz_when_Fp16Ops_l300_15_1};
  assign _zz__zz_when_Fp16Ops_l300_15_3 = _zz_when_Fp16Ops_l300_14[1];
  assign _zz__zz_when_Fp16Ops_l300_15_2 = {10'd0, _zz__zz_when_Fp16Ops_l300_15_3};
  assign _zz__zz_when_Fp16Ops_l306_7_1 = ($signed(_zz__zz_when_Fp16Ops_l306_7_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l306_7_2 = ($signed(_zz__zz_when_Fp16Ops_l306_7_3) + $signed(_zz__zz_when_Fp16Ops_l306_7_5));
  assign _zz__zz_when_Fp16Ops_l306_7_3 = _zz__zz_when_Fp16Ops_l306_7_4;
  assign _zz__zz_when_Fp16Ops_l306_7_4 = {3'd0, _zz_when_Fp16Ops_l215_30};
  assign _zz__zz_when_Fp16Ops_l306_7_5 = _zz__zz_when_Fp16Ops_l306_7_6;
  assign _zz__zz_when_Fp16Ops_l306_7_6 = {4'd0, switch_Fp16Ops_l274_7};
  assign _zz__zz_when_Fp16Ops_l306_7_7 = _zz__zz_when_Fp16Ops_l306_7_8;
  assign _zz__zz_when_Fp16Ops_l306_7_9 = when_Fp16Ops_l300_7;
  assign _zz__zz_when_Fp16Ops_l306_7_8 = {7'd0, _zz__zz_when_Fp16Ops_l306_7_9};
  assign _zz__zz_accum_fp_7 = _zz_when_Fp16Ops_l306_7[4 : 0];
  assign _zz_accum_int_7_1 = ($signed(_zz_accum_int_7_2) * $signed(_zz_accum_int_7_6));
  assign _zz_accum_int_7 = _zz_accum_int_7_1[31:0];
  assign _zz_accum_int_7_3 = (activeBuf ? _zz_accum_int_7_4 : _zz_accum_int_7_5);
  assign _zz_accum_int_7_2 = {{24{_zz_accum_int_7_3[7]}}, _zz_accum_int_7_3};
  assign _zz_accum_int_7_6 = {{24{act_int[7]}}, act_int};
  always @(*) begin
    case(colCnt)
      3'b000 : begin
        _zz__zz_when_Fp16Ops_l78_40 = shadow_weight_fp_0_0;
        _zz__zz_when_Fp16Ops_l78_40_1 = pe_weight_fp_0_0;
        _zz_accum_int_0_4 = shadow_weight_int_0_0;
        _zz_accum_int_0_5 = pe_weight_int_0_0;
        _zz__zz_when_Fp16Ops_l78_43 = shadow_weight_fp_1_0;
        _zz__zz_when_Fp16Ops_l78_43_1 = pe_weight_fp_1_0;
        _zz_accum_int_1_4 = shadow_weight_int_1_0;
        _zz_accum_int_1_5 = pe_weight_int_1_0;
        _zz__zz_when_Fp16Ops_l78_46 = shadow_weight_fp_2_0;
        _zz__zz_when_Fp16Ops_l78_46_1 = pe_weight_fp_2_0;
        _zz_accum_int_2_4 = shadow_weight_int_2_0;
        _zz_accum_int_2_5 = pe_weight_int_2_0;
        _zz__zz_when_Fp16Ops_l78_49 = shadow_weight_fp_3_0;
        _zz__zz_when_Fp16Ops_l78_49_1 = pe_weight_fp_3_0;
        _zz_accum_int_3_4 = shadow_weight_int_3_0;
        _zz_accum_int_3_5 = pe_weight_int_3_0;
        _zz__zz_when_Fp16Ops_l78_52 = shadow_weight_fp_4_0;
        _zz__zz_when_Fp16Ops_l78_52_1 = pe_weight_fp_4_0;
        _zz_accum_int_4_4 = shadow_weight_int_4_0;
        _zz_accum_int_4_5 = pe_weight_int_4_0;
        _zz__zz_when_Fp16Ops_l78_55 = shadow_weight_fp_5_0;
        _zz__zz_when_Fp16Ops_l78_55_1 = pe_weight_fp_5_0;
        _zz_accum_int_5_4 = shadow_weight_int_5_0;
        _zz_accum_int_5_5 = pe_weight_int_5_0;
        _zz__zz_when_Fp16Ops_l78_58 = shadow_weight_fp_6_0;
        _zz__zz_when_Fp16Ops_l78_58_1 = pe_weight_fp_6_0;
        _zz_accum_int_6_4 = shadow_weight_int_6_0;
        _zz_accum_int_6_5 = pe_weight_int_6_0;
        _zz__zz_when_Fp16Ops_l78_61 = shadow_weight_fp_7_0;
        _zz__zz_when_Fp16Ops_l78_61_1 = pe_weight_fp_7_0;
        _zz_accum_int_7_4 = shadow_weight_int_7_0;
        _zz_accum_int_7_5 = pe_weight_int_7_0;
      end
      3'b001 : begin
        _zz__zz_when_Fp16Ops_l78_40 = shadow_weight_fp_0_1;
        _zz__zz_when_Fp16Ops_l78_40_1 = pe_weight_fp_0_1;
        _zz_accum_int_0_4 = shadow_weight_int_0_1;
        _zz_accum_int_0_5 = pe_weight_int_0_1;
        _zz__zz_when_Fp16Ops_l78_43 = shadow_weight_fp_1_1;
        _zz__zz_when_Fp16Ops_l78_43_1 = pe_weight_fp_1_1;
        _zz_accum_int_1_4 = shadow_weight_int_1_1;
        _zz_accum_int_1_5 = pe_weight_int_1_1;
        _zz__zz_when_Fp16Ops_l78_46 = shadow_weight_fp_2_1;
        _zz__zz_when_Fp16Ops_l78_46_1 = pe_weight_fp_2_1;
        _zz_accum_int_2_4 = shadow_weight_int_2_1;
        _zz_accum_int_2_5 = pe_weight_int_2_1;
        _zz__zz_when_Fp16Ops_l78_49 = shadow_weight_fp_3_1;
        _zz__zz_when_Fp16Ops_l78_49_1 = pe_weight_fp_3_1;
        _zz_accum_int_3_4 = shadow_weight_int_3_1;
        _zz_accum_int_3_5 = pe_weight_int_3_1;
        _zz__zz_when_Fp16Ops_l78_52 = shadow_weight_fp_4_1;
        _zz__zz_when_Fp16Ops_l78_52_1 = pe_weight_fp_4_1;
        _zz_accum_int_4_4 = shadow_weight_int_4_1;
        _zz_accum_int_4_5 = pe_weight_int_4_1;
        _zz__zz_when_Fp16Ops_l78_55 = shadow_weight_fp_5_1;
        _zz__zz_when_Fp16Ops_l78_55_1 = pe_weight_fp_5_1;
        _zz_accum_int_5_4 = shadow_weight_int_5_1;
        _zz_accum_int_5_5 = pe_weight_int_5_1;
        _zz__zz_when_Fp16Ops_l78_58 = shadow_weight_fp_6_1;
        _zz__zz_when_Fp16Ops_l78_58_1 = pe_weight_fp_6_1;
        _zz_accum_int_6_4 = shadow_weight_int_6_1;
        _zz_accum_int_6_5 = pe_weight_int_6_1;
        _zz__zz_when_Fp16Ops_l78_61 = shadow_weight_fp_7_1;
        _zz__zz_when_Fp16Ops_l78_61_1 = pe_weight_fp_7_1;
        _zz_accum_int_7_4 = shadow_weight_int_7_1;
        _zz_accum_int_7_5 = pe_weight_int_7_1;
      end
      3'b010 : begin
        _zz__zz_when_Fp16Ops_l78_40 = shadow_weight_fp_0_2;
        _zz__zz_when_Fp16Ops_l78_40_1 = pe_weight_fp_0_2;
        _zz_accum_int_0_4 = shadow_weight_int_0_2;
        _zz_accum_int_0_5 = pe_weight_int_0_2;
        _zz__zz_when_Fp16Ops_l78_43 = shadow_weight_fp_1_2;
        _zz__zz_when_Fp16Ops_l78_43_1 = pe_weight_fp_1_2;
        _zz_accum_int_1_4 = shadow_weight_int_1_2;
        _zz_accum_int_1_5 = pe_weight_int_1_2;
        _zz__zz_when_Fp16Ops_l78_46 = shadow_weight_fp_2_2;
        _zz__zz_when_Fp16Ops_l78_46_1 = pe_weight_fp_2_2;
        _zz_accum_int_2_4 = shadow_weight_int_2_2;
        _zz_accum_int_2_5 = pe_weight_int_2_2;
        _zz__zz_when_Fp16Ops_l78_49 = shadow_weight_fp_3_2;
        _zz__zz_when_Fp16Ops_l78_49_1 = pe_weight_fp_3_2;
        _zz_accum_int_3_4 = shadow_weight_int_3_2;
        _zz_accum_int_3_5 = pe_weight_int_3_2;
        _zz__zz_when_Fp16Ops_l78_52 = shadow_weight_fp_4_2;
        _zz__zz_when_Fp16Ops_l78_52_1 = pe_weight_fp_4_2;
        _zz_accum_int_4_4 = shadow_weight_int_4_2;
        _zz_accum_int_4_5 = pe_weight_int_4_2;
        _zz__zz_when_Fp16Ops_l78_55 = shadow_weight_fp_5_2;
        _zz__zz_when_Fp16Ops_l78_55_1 = pe_weight_fp_5_2;
        _zz_accum_int_5_4 = shadow_weight_int_5_2;
        _zz_accum_int_5_5 = pe_weight_int_5_2;
        _zz__zz_when_Fp16Ops_l78_58 = shadow_weight_fp_6_2;
        _zz__zz_when_Fp16Ops_l78_58_1 = pe_weight_fp_6_2;
        _zz_accum_int_6_4 = shadow_weight_int_6_2;
        _zz_accum_int_6_5 = pe_weight_int_6_2;
        _zz__zz_when_Fp16Ops_l78_61 = shadow_weight_fp_7_2;
        _zz__zz_when_Fp16Ops_l78_61_1 = pe_weight_fp_7_2;
        _zz_accum_int_7_4 = shadow_weight_int_7_2;
        _zz_accum_int_7_5 = pe_weight_int_7_2;
      end
      3'b011 : begin
        _zz__zz_when_Fp16Ops_l78_40 = shadow_weight_fp_0_3;
        _zz__zz_when_Fp16Ops_l78_40_1 = pe_weight_fp_0_3;
        _zz_accum_int_0_4 = shadow_weight_int_0_3;
        _zz_accum_int_0_5 = pe_weight_int_0_3;
        _zz__zz_when_Fp16Ops_l78_43 = shadow_weight_fp_1_3;
        _zz__zz_when_Fp16Ops_l78_43_1 = pe_weight_fp_1_3;
        _zz_accum_int_1_4 = shadow_weight_int_1_3;
        _zz_accum_int_1_5 = pe_weight_int_1_3;
        _zz__zz_when_Fp16Ops_l78_46 = shadow_weight_fp_2_3;
        _zz__zz_when_Fp16Ops_l78_46_1 = pe_weight_fp_2_3;
        _zz_accum_int_2_4 = shadow_weight_int_2_3;
        _zz_accum_int_2_5 = pe_weight_int_2_3;
        _zz__zz_when_Fp16Ops_l78_49 = shadow_weight_fp_3_3;
        _zz__zz_when_Fp16Ops_l78_49_1 = pe_weight_fp_3_3;
        _zz_accum_int_3_4 = shadow_weight_int_3_3;
        _zz_accum_int_3_5 = pe_weight_int_3_3;
        _zz__zz_when_Fp16Ops_l78_52 = shadow_weight_fp_4_3;
        _zz__zz_when_Fp16Ops_l78_52_1 = pe_weight_fp_4_3;
        _zz_accum_int_4_4 = shadow_weight_int_4_3;
        _zz_accum_int_4_5 = pe_weight_int_4_3;
        _zz__zz_when_Fp16Ops_l78_55 = shadow_weight_fp_5_3;
        _zz__zz_when_Fp16Ops_l78_55_1 = pe_weight_fp_5_3;
        _zz_accum_int_5_4 = shadow_weight_int_5_3;
        _zz_accum_int_5_5 = pe_weight_int_5_3;
        _zz__zz_when_Fp16Ops_l78_58 = shadow_weight_fp_6_3;
        _zz__zz_when_Fp16Ops_l78_58_1 = pe_weight_fp_6_3;
        _zz_accum_int_6_4 = shadow_weight_int_6_3;
        _zz_accum_int_6_5 = pe_weight_int_6_3;
        _zz__zz_when_Fp16Ops_l78_61 = shadow_weight_fp_7_3;
        _zz__zz_when_Fp16Ops_l78_61_1 = pe_weight_fp_7_3;
        _zz_accum_int_7_4 = shadow_weight_int_7_3;
        _zz_accum_int_7_5 = pe_weight_int_7_3;
      end
      3'b100 : begin
        _zz__zz_when_Fp16Ops_l78_40 = shadow_weight_fp_0_4;
        _zz__zz_when_Fp16Ops_l78_40_1 = pe_weight_fp_0_4;
        _zz_accum_int_0_4 = shadow_weight_int_0_4;
        _zz_accum_int_0_5 = pe_weight_int_0_4;
        _zz__zz_when_Fp16Ops_l78_43 = shadow_weight_fp_1_4;
        _zz__zz_when_Fp16Ops_l78_43_1 = pe_weight_fp_1_4;
        _zz_accum_int_1_4 = shadow_weight_int_1_4;
        _zz_accum_int_1_5 = pe_weight_int_1_4;
        _zz__zz_when_Fp16Ops_l78_46 = shadow_weight_fp_2_4;
        _zz__zz_when_Fp16Ops_l78_46_1 = pe_weight_fp_2_4;
        _zz_accum_int_2_4 = shadow_weight_int_2_4;
        _zz_accum_int_2_5 = pe_weight_int_2_4;
        _zz__zz_when_Fp16Ops_l78_49 = shadow_weight_fp_3_4;
        _zz__zz_when_Fp16Ops_l78_49_1 = pe_weight_fp_3_4;
        _zz_accum_int_3_4 = shadow_weight_int_3_4;
        _zz_accum_int_3_5 = pe_weight_int_3_4;
        _zz__zz_when_Fp16Ops_l78_52 = shadow_weight_fp_4_4;
        _zz__zz_when_Fp16Ops_l78_52_1 = pe_weight_fp_4_4;
        _zz_accum_int_4_4 = shadow_weight_int_4_4;
        _zz_accum_int_4_5 = pe_weight_int_4_4;
        _zz__zz_when_Fp16Ops_l78_55 = shadow_weight_fp_5_4;
        _zz__zz_when_Fp16Ops_l78_55_1 = pe_weight_fp_5_4;
        _zz_accum_int_5_4 = shadow_weight_int_5_4;
        _zz_accum_int_5_5 = pe_weight_int_5_4;
        _zz__zz_when_Fp16Ops_l78_58 = shadow_weight_fp_6_4;
        _zz__zz_when_Fp16Ops_l78_58_1 = pe_weight_fp_6_4;
        _zz_accum_int_6_4 = shadow_weight_int_6_4;
        _zz_accum_int_6_5 = pe_weight_int_6_4;
        _zz__zz_when_Fp16Ops_l78_61 = shadow_weight_fp_7_4;
        _zz__zz_when_Fp16Ops_l78_61_1 = pe_weight_fp_7_4;
        _zz_accum_int_7_4 = shadow_weight_int_7_4;
        _zz_accum_int_7_5 = pe_weight_int_7_4;
      end
      3'b101 : begin
        _zz__zz_when_Fp16Ops_l78_40 = shadow_weight_fp_0_5;
        _zz__zz_when_Fp16Ops_l78_40_1 = pe_weight_fp_0_5;
        _zz_accum_int_0_4 = shadow_weight_int_0_5;
        _zz_accum_int_0_5 = pe_weight_int_0_5;
        _zz__zz_when_Fp16Ops_l78_43 = shadow_weight_fp_1_5;
        _zz__zz_when_Fp16Ops_l78_43_1 = pe_weight_fp_1_5;
        _zz_accum_int_1_4 = shadow_weight_int_1_5;
        _zz_accum_int_1_5 = pe_weight_int_1_5;
        _zz__zz_when_Fp16Ops_l78_46 = shadow_weight_fp_2_5;
        _zz__zz_when_Fp16Ops_l78_46_1 = pe_weight_fp_2_5;
        _zz_accum_int_2_4 = shadow_weight_int_2_5;
        _zz_accum_int_2_5 = pe_weight_int_2_5;
        _zz__zz_when_Fp16Ops_l78_49 = shadow_weight_fp_3_5;
        _zz__zz_when_Fp16Ops_l78_49_1 = pe_weight_fp_3_5;
        _zz_accum_int_3_4 = shadow_weight_int_3_5;
        _zz_accum_int_3_5 = pe_weight_int_3_5;
        _zz__zz_when_Fp16Ops_l78_52 = shadow_weight_fp_4_5;
        _zz__zz_when_Fp16Ops_l78_52_1 = pe_weight_fp_4_5;
        _zz_accum_int_4_4 = shadow_weight_int_4_5;
        _zz_accum_int_4_5 = pe_weight_int_4_5;
        _zz__zz_when_Fp16Ops_l78_55 = shadow_weight_fp_5_5;
        _zz__zz_when_Fp16Ops_l78_55_1 = pe_weight_fp_5_5;
        _zz_accum_int_5_4 = shadow_weight_int_5_5;
        _zz_accum_int_5_5 = pe_weight_int_5_5;
        _zz__zz_when_Fp16Ops_l78_58 = shadow_weight_fp_6_5;
        _zz__zz_when_Fp16Ops_l78_58_1 = pe_weight_fp_6_5;
        _zz_accum_int_6_4 = shadow_weight_int_6_5;
        _zz_accum_int_6_5 = pe_weight_int_6_5;
        _zz__zz_when_Fp16Ops_l78_61 = shadow_weight_fp_7_5;
        _zz__zz_when_Fp16Ops_l78_61_1 = pe_weight_fp_7_5;
        _zz_accum_int_7_4 = shadow_weight_int_7_5;
        _zz_accum_int_7_5 = pe_weight_int_7_5;
      end
      3'b110 : begin
        _zz__zz_when_Fp16Ops_l78_40 = shadow_weight_fp_0_6;
        _zz__zz_when_Fp16Ops_l78_40_1 = pe_weight_fp_0_6;
        _zz_accum_int_0_4 = shadow_weight_int_0_6;
        _zz_accum_int_0_5 = pe_weight_int_0_6;
        _zz__zz_when_Fp16Ops_l78_43 = shadow_weight_fp_1_6;
        _zz__zz_when_Fp16Ops_l78_43_1 = pe_weight_fp_1_6;
        _zz_accum_int_1_4 = shadow_weight_int_1_6;
        _zz_accum_int_1_5 = pe_weight_int_1_6;
        _zz__zz_when_Fp16Ops_l78_46 = shadow_weight_fp_2_6;
        _zz__zz_when_Fp16Ops_l78_46_1 = pe_weight_fp_2_6;
        _zz_accum_int_2_4 = shadow_weight_int_2_6;
        _zz_accum_int_2_5 = pe_weight_int_2_6;
        _zz__zz_when_Fp16Ops_l78_49 = shadow_weight_fp_3_6;
        _zz__zz_when_Fp16Ops_l78_49_1 = pe_weight_fp_3_6;
        _zz_accum_int_3_4 = shadow_weight_int_3_6;
        _zz_accum_int_3_5 = pe_weight_int_3_6;
        _zz__zz_when_Fp16Ops_l78_52 = shadow_weight_fp_4_6;
        _zz__zz_when_Fp16Ops_l78_52_1 = pe_weight_fp_4_6;
        _zz_accum_int_4_4 = shadow_weight_int_4_6;
        _zz_accum_int_4_5 = pe_weight_int_4_6;
        _zz__zz_when_Fp16Ops_l78_55 = shadow_weight_fp_5_6;
        _zz__zz_when_Fp16Ops_l78_55_1 = pe_weight_fp_5_6;
        _zz_accum_int_5_4 = shadow_weight_int_5_6;
        _zz_accum_int_5_5 = pe_weight_int_5_6;
        _zz__zz_when_Fp16Ops_l78_58 = shadow_weight_fp_6_6;
        _zz__zz_when_Fp16Ops_l78_58_1 = pe_weight_fp_6_6;
        _zz_accum_int_6_4 = shadow_weight_int_6_6;
        _zz_accum_int_6_5 = pe_weight_int_6_6;
        _zz__zz_when_Fp16Ops_l78_61 = shadow_weight_fp_7_6;
        _zz__zz_when_Fp16Ops_l78_61_1 = pe_weight_fp_7_6;
        _zz_accum_int_7_4 = shadow_weight_int_7_6;
        _zz_accum_int_7_5 = pe_weight_int_7_6;
      end
      default : begin
        _zz__zz_when_Fp16Ops_l78_40 = shadow_weight_fp_0_7;
        _zz__zz_when_Fp16Ops_l78_40_1 = pe_weight_fp_0_7;
        _zz_accum_int_0_4 = shadow_weight_int_0_7;
        _zz_accum_int_0_5 = pe_weight_int_0_7;
        _zz__zz_when_Fp16Ops_l78_43 = shadow_weight_fp_1_7;
        _zz__zz_when_Fp16Ops_l78_43_1 = pe_weight_fp_1_7;
        _zz_accum_int_1_4 = shadow_weight_int_1_7;
        _zz_accum_int_1_5 = pe_weight_int_1_7;
        _zz__zz_when_Fp16Ops_l78_46 = shadow_weight_fp_2_7;
        _zz__zz_when_Fp16Ops_l78_46_1 = pe_weight_fp_2_7;
        _zz_accum_int_2_4 = shadow_weight_int_2_7;
        _zz_accum_int_2_5 = pe_weight_int_2_7;
        _zz__zz_when_Fp16Ops_l78_49 = shadow_weight_fp_3_7;
        _zz__zz_when_Fp16Ops_l78_49_1 = pe_weight_fp_3_7;
        _zz_accum_int_3_4 = shadow_weight_int_3_7;
        _zz_accum_int_3_5 = pe_weight_int_3_7;
        _zz__zz_when_Fp16Ops_l78_52 = shadow_weight_fp_4_7;
        _zz__zz_when_Fp16Ops_l78_52_1 = pe_weight_fp_4_7;
        _zz_accum_int_4_4 = shadow_weight_int_4_7;
        _zz_accum_int_4_5 = pe_weight_int_4_7;
        _zz__zz_when_Fp16Ops_l78_55 = shadow_weight_fp_5_7;
        _zz__zz_when_Fp16Ops_l78_55_1 = pe_weight_fp_5_7;
        _zz_accum_int_5_4 = shadow_weight_int_5_7;
        _zz_accum_int_5_5 = pe_weight_int_5_7;
        _zz__zz_when_Fp16Ops_l78_58 = shadow_weight_fp_6_7;
        _zz__zz_when_Fp16Ops_l78_58_1 = pe_weight_fp_6_7;
        _zz_accum_int_6_4 = shadow_weight_int_6_7;
        _zz_accum_int_6_5 = pe_weight_int_6_7;
        _zz__zz_when_Fp16Ops_l78_61 = shadow_weight_fp_7_7;
        _zz__zz_when_Fp16Ops_l78_61_1 = pe_weight_fp_7_7;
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
    if(when_MacArrayV2_l122) begin
      act_int4 = {{4{_zz_act_int4[3]}}, _zz_act_int4};
    end
    if(when_MacArrayV2_l122_1) begin
      act_int4 = {{4{_zz_act_int4_1[3]}}, _zz_act_int4_1};
    end
    if(when_MacArrayV2_l122_2) begin
      act_int4 = {{4{_zz_act_int4_2[3]}}, _zz_act_int4_2};
    end
    if(when_MacArrayV2_l122_3) begin
      act_int4 = {{4{_zz_act_int4_3[3]}}, _zz_act_int4_3};
    end
    if(when_MacArrayV2_l122_4) begin
      act_int4 = {{4{_zz_act_int4_4[3]}}, _zz_act_int4_4};
    end
    if(when_MacArrayV2_l122_5) begin
      act_int4 = {{4{_zz_act_int4_5[3]}}, _zz_act_int4_5};
    end
    if(when_MacArrayV2_l122_6) begin
      act_int4 = {{4{_zz_act_int4_6[3]}}, _zz_act_int4_6};
    end
    if(when_MacArrayV2_l122_7) begin
      act_int4 = {{4{_zz_act_int4_7[3]}}, _zz_act_int4_7};
    end
  end

  assign when_MacArrayV2_l122 = (colCnt == 3'b000);
  assign when_MacArrayV2_l122_1 = (colCnt == 3'b001);
  assign when_MacArrayV2_l122_2 = (colCnt == 3'b010);
  assign when_MacArrayV2_l122_3 = (colCnt == 3'b011);
  assign when_MacArrayV2_l122_4 = (colCnt == 3'b100);
  assign when_MacArrayV2_l122_5 = (colCnt == 3'b101);
  assign when_MacArrayV2_l122_6 = (colCnt == 3'b110);
  assign when_MacArrayV2_l122_7 = (colCnt == 3'b111);
  always @(*) begin
    act_int8 = 8'h0;
    if(when_MacArrayV2_l138) begin
      act_int8 = io_activations[7 : 0];
    end
    if(when_MacArrayV2_l138_1) begin
      act_int8 = io_activations[15 : 8];
    end
    if(when_MacArrayV2_l138_2) begin
      act_int8 = io_activations[23 : 16];
    end
    if(when_MacArrayV2_l138_3) begin
      act_int8 = io_activations[31 : 24];
    end
    if(when_MacArrayV2_l138_4) begin
      act_int8 = io_activations[39 : 32];
    end
    if(when_MacArrayV2_l138_5) begin
      act_int8 = io_activations[47 : 40];
    end
    if(when_MacArrayV2_l138_6) begin
      act_int8 = io_activations[55 : 48];
    end
    if(when_MacArrayV2_l138_7) begin
      act_int8 = io_activations[63 : 56];
    end
  end

  assign when_MacArrayV2_l138 = (colCnt == 3'b000);
  assign when_MacArrayV2_l138_1 = (colCnt == 3'b001);
  assign when_MacArrayV2_l138_2 = (colCnt == 3'b010);
  assign when_MacArrayV2_l138_3 = (colCnt == 3'b011);
  assign when_MacArrayV2_l138_4 = (colCnt == 3'b100);
  assign when_MacArrayV2_l138_5 = (colCnt == 3'b101);
  assign when_MacArrayV2_l138_6 = (colCnt == 3'b110);
  assign when_MacArrayV2_l138_7 = (colCnt == 3'b111);
  always @(*) begin
    act_fp16 = 16'h0;
    if(when_MacArrayV2_l147) begin
      act_fp16 = io_activations[15 : 0];
    end
    if(when_MacArrayV2_l147_1) begin
      act_fp16 = io_activations[31 : 16];
    end
    if(when_MacArrayV2_l147_2) begin
      act_fp16 = io_activations[47 : 32];
    end
    if(when_MacArrayV2_l147_3) begin
      act_fp16 = io_activations[63 : 48];
    end
    if(when_MacArrayV2_l147_4) begin
      act_fp16 = io_activations[79 : 64];
    end
    if(when_MacArrayV2_l147_5) begin
      act_fp16 = io_activations[95 : 80];
    end
    if(when_MacArrayV2_l147_6) begin
      act_fp16 = io_activations[111 : 96];
    end
    if(when_MacArrayV2_l147_7) begin
      act_fp16 = io_activations[127 : 112];
    end
  end

  assign when_MacArrayV2_l147 = (colCnt == 3'b000);
  assign when_MacArrayV2_l147_1 = (colCnt == 3'b001);
  assign when_MacArrayV2_l147_2 = (colCnt == 3'b010);
  assign when_MacArrayV2_l147_3 = (colCnt == 3'b011);
  assign when_MacArrayV2_l147_4 = (colCnt == 3'b100);
  assign when_MacArrayV2_l147_5 = (colCnt == 3'b101);
  assign when_MacArrayV2_l147_6 = (colCnt == 3'b110);
  assign when_MacArrayV2_l147_7 = (colCnt == 3'b111);
  assign act_int = ((lat_mode == MODE_W4A8) ? act_int8 : act_int4);
  assign _zz_when_Fp16Ops_l78_1 = accum_int_0[31];
  assign _zz_when_Fp16Ops_l398 = (_zz_when_Fp16Ops_l78_1 ? _zz__zz_when_Fp16Ops_l398 : accum_int_0);
  assign when_Fp16Ops_l378 = ($signed(accum_int_0) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l378) begin
      _zz_when_Fp16Ops_l78 = 16'h0;
    end else begin
      if(when_Fp16Ops_l404) begin
        _zz_when_Fp16Ops_l78 = {{_zz_when_Fp16Ops_l78_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l407) begin
          _zz_when_Fp16Ops_l78 = {_zz_when_Fp16Ops_l78_1,15'h0};
        end else begin
          _zz_when_Fp16Ops_l78 = {{_zz_when_Fp16Ops_l78_1,_zz_when_Fp16Ops_l404_5[4 : 0]},_zz_when_Fp16Ops_l78_2};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l329 = _zz_when_Fp16Ops_l398[31 : 16];
  assign _zz_when_Fp16Ops_l404 = (_zz_when_Fp16Ops_l329 == 16'h0);
  assign _zz_when_Fp16Ops_l329_1 = (_zz_when_Fp16Ops_l404 ? _zz_when_Fp16Ops_l398[15 : 0] : _zz_when_Fp16Ops_l329);
  assign _zz_when_Fp16Ops_l329_2 = _zz_when_Fp16Ops_l329_1[15 : 8];
  assign _zz_when_Fp16Ops_l329_3 = (_zz_when_Fp16Ops_l329_2 == 8'h0);
  assign _zz_when_Fp16Ops_l329_4 = (_zz_when_Fp16Ops_l329_3 ? _zz_when_Fp16Ops_l329_1[7 : 0] : _zz_when_Fp16Ops_l329_2);
  assign _zz_when_Fp16Ops_l329_5 = _zz_when_Fp16Ops_l329_4[7 : 4];
  assign _zz_when_Fp16Ops_l329_6 = (_zz_when_Fp16Ops_l329_5 == 4'b0000);
  assign _zz_when_Fp16Ops_l329_7 = (_zz_when_Fp16Ops_l329_6 ? _zz_when_Fp16Ops_l329_4[3 : 0] : _zz_when_Fp16Ops_l329_5);
  assign when_Fp16Ops_l329 = _zz_when_Fp16Ops_l329_7[3];
  always @(*) begin
    if(when_Fp16Ops_l329) begin
      _zz_when_Fp16Ops_l404_1 = 3'b000;
    end else begin
      if(when_Fp16Ops_l331) begin
        _zz_when_Fp16Ops_l404_1 = 3'b001;
      end else begin
        if(when_Fp16Ops_l333) begin
          _zz_when_Fp16Ops_l404_1 = 3'b010;
        end else begin
          if(when_Fp16Ops_l335) begin
            _zz_when_Fp16Ops_l404_1 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l404_1 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l331 = _zz_when_Fp16Ops_l329_7[2];
  assign when_Fp16Ops_l333 = _zz_when_Fp16Ops_l329_7[1];
  assign when_Fp16Ops_l335 = _zz_when_Fp16Ops_l329_7[0];
  assign _zz_when_Fp16Ops_l404_2 = (_zz_when_Fp16Ops_l329_6 ? _zz__zz_when_Fp16Ops_l404_2 : _zz__zz_when_Fp16Ops_l404_2_2);
  assign _zz_when_Fp16Ops_l404_3 = (_zz_when_Fp16Ops_l329_3 ? _zz__zz_when_Fp16Ops_l404_3 : _zz__zz_when_Fp16Ops_l404_3_2);
  assign _zz_when_Fp16Ops_l404_4 = (_zz_when_Fp16Ops_l404 ? _zz__zz_when_Fp16Ops_l404_4 : _zz__zz_when_Fp16Ops_l404_4_2);
  assign _zz_when_Fp16Ops_l398_1 = (_zz_when_Fp16Ops_l398 <<< _zz_when_Fp16Ops_l404_4);
  assign _zz_when_Fp16Ops_l398_2 = (_zz__zz_when_Fp16Ops_l398_2 + _zz__zz_when_Fp16Ops_l398_2_2);
  assign when_Fp16Ops_l398 = _zz_when_Fp16Ops_l398_2[10];
  assign _zz_when_Fp16Ops_l404_5 = (_zz__zz_when_Fp16Ops_l404_5 + _zz__zz_when_Fp16Ops_l404_5_2);
  always @(*) begin
    if(when_Fp16Ops_l398) begin
      _zz_when_Fp16Ops_l78_2 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l78_2 = _zz_when_Fp16Ops_l398_2[9 : 0];
    end
  end

  assign when_Fp16Ops_l404 = (7'h1f <= _zz_when_Fp16Ops_l404_5);
  assign when_Fp16Ops_l407 = (_zz_when_Fp16Ops_l404_5 == 7'h0);
  assign _zz_when_Fp16Ops_l78_3 = (((_zz_when_Fp16Ops_l78[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l78[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l78[15],15'h0} : _zz_when_Fp16Ops_l78);
  assign _zz_when_Fp16Ops_l78_4 = (((scale_regs_0[14 : 10] == 5'h0) && (scale_regs_0[9 : 0] != 10'h0)) ? {scale_regs_0[15],15'h0} : scale_regs_0);
  assign _zz_dequant_fp16_0_1 = (_zz_when_Fp16Ops_l78_3[15] ^ _zz_when_Fp16Ops_l78_4[15]);
  assign _zz_when_Fp16Ops_l80 = (_zz_when_Fp16Ops_l78_3[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_1 = (_zz_when_Fp16Ops_l78_4[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_2 = ((_zz_when_Fp16Ops_l78_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_3[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l80_3 = ((_zz_when_Fp16Ops_l78_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_4[9 : 0] == 10'h0));
  assign when_Fp16Ops_l78 = (((_zz_when_Fp16Ops_l78_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_3[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l78_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_4[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l78) begin
      _zz_dequant_fp16_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l80) begin
        _zz_dequant_fp16_0 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l82) begin
          _zz_dequant_fp16_0 = {{_zz_dequant_fp16_0_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l84) begin
            _zz_dequant_fp16_0 = {_zz_dequant_fp16_0_1,15'h0};
          end else begin
            if(when_Fp16Ops_l130) begin
              _zz_dequant_fp16_0 = {{_zz_dequant_fp16_0_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l132) begin
                _zz_dequant_fp16_0 = {_zz_dequant_fp16_0_1,15'h0};
              end else begin
                _zz_dequant_fp16_0 = {{_zz_dequant_fp16_0_1,_zz__zz_dequant_fp16_0},_zz_dequant_fp16_0_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l110 = ({1'b1,_zz_when_Fp16Ops_l78_3[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l78_4[9 : 0]});
  assign when_Fp16Ops_l110 = _zz_when_Fp16Ops_l110[21];
  always @(*) begin
    if(when_Fp16Ops_l110) begin
      _zz_when_Fp16Ops_l123 = _zz_when_Fp16Ops_l110[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l123 = _zz_when_Fp16Ops_l110[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l110) begin
      _zz_when_Fp16Ops_l123_1 = _zz_when_Fp16Ops_l110[10];
    end else begin
      _zz_when_Fp16Ops_l123_1 = _zz_when_Fp16Ops_l110[9];
    end
  end

  assign _zz_when_Fp16Ops_l123_2 = (_zz__zz_when_Fp16Ops_l123_2 + _zz__zz_when_Fp16Ops_l123_2_1);
  assign when_Fp16Ops_l123 = _zz_when_Fp16Ops_l123_2[10];
  assign _zz_when_Fp16Ops_l130 = ($signed(_zz__zz_when_Fp16Ops_l130) + $signed(_zz__zz_when_Fp16Ops_l130_12));
  always @(*) begin
    if(when_Fp16Ops_l123) begin
      _zz_dequant_fp16_0_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_0_2 = _zz_when_Fp16Ops_l123_2[9 : 0];
    end
  end

  assign when_Fp16Ops_l130 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l130));
  assign when_Fp16Ops_l132 = ($signed(_zz_when_Fp16Ops_l130) <= $signed(8'h0));
  assign when_Fp16Ops_l80 = ((_zz_when_Fp16Ops_l80_2 && _zz_when_Fp16Ops_l80_1) || (_zz_when_Fp16Ops_l80 && _zz_when_Fp16Ops_l80_3));
  assign when_Fp16Ops_l82 = (_zz_when_Fp16Ops_l80_2 || _zz_when_Fp16Ops_l80_3);
  assign when_Fp16Ops_l84 = (_zz_when_Fp16Ops_l80 || _zz_when_Fp16Ops_l80_1);
  assign dequant_fp16_0 = _zz_dequant_fp16_0;
  assign _zz_when_Fp16Ops_l78_6 = accum_int_1[31];
  assign _zz_when_Fp16Ops_l398_3 = (_zz_when_Fp16Ops_l78_6 ? _zz__zz_when_Fp16Ops_l398_3 : accum_int_1);
  assign when_Fp16Ops_l378_1 = ($signed(accum_int_1) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l378_1) begin
      _zz_when_Fp16Ops_l78_5 = 16'h0;
    end else begin
      if(when_Fp16Ops_l404_1) begin
        _zz_when_Fp16Ops_l78_5 = {{_zz_when_Fp16Ops_l78_6,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l407_1) begin
          _zz_when_Fp16Ops_l78_5 = {_zz_when_Fp16Ops_l78_6,15'h0};
        end else begin
          _zz_when_Fp16Ops_l78_5 = {{_zz_when_Fp16Ops_l78_6,_zz_when_Fp16Ops_l404_11[4 : 0]},_zz_when_Fp16Ops_l78_7};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l329_8 = _zz_when_Fp16Ops_l398_3[31 : 16];
  assign _zz_when_Fp16Ops_l404_6 = (_zz_when_Fp16Ops_l329_8 == 16'h0);
  assign _zz_when_Fp16Ops_l329_9 = (_zz_when_Fp16Ops_l404_6 ? _zz_when_Fp16Ops_l398_3[15 : 0] : _zz_when_Fp16Ops_l329_8);
  assign _zz_when_Fp16Ops_l329_10 = _zz_when_Fp16Ops_l329_9[15 : 8];
  assign _zz_when_Fp16Ops_l329_11 = (_zz_when_Fp16Ops_l329_10 == 8'h0);
  assign _zz_when_Fp16Ops_l329_12 = (_zz_when_Fp16Ops_l329_11 ? _zz_when_Fp16Ops_l329_9[7 : 0] : _zz_when_Fp16Ops_l329_10);
  assign _zz_when_Fp16Ops_l329_13 = _zz_when_Fp16Ops_l329_12[7 : 4];
  assign _zz_when_Fp16Ops_l329_14 = (_zz_when_Fp16Ops_l329_13 == 4'b0000);
  assign _zz_when_Fp16Ops_l329_15 = (_zz_when_Fp16Ops_l329_14 ? _zz_when_Fp16Ops_l329_12[3 : 0] : _zz_when_Fp16Ops_l329_13);
  assign when_Fp16Ops_l329_1 = _zz_when_Fp16Ops_l329_15[3];
  always @(*) begin
    if(when_Fp16Ops_l329_1) begin
      _zz_when_Fp16Ops_l404_7 = 3'b000;
    end else begin
      if(when_Fp16Ops_l331_1) begin
        _zz_when_Fp16Ops_l404_7 = 3'b001;
      end else begin
        if(when_Fp16Ops_l333_1) begin
          _zz_when_Fp16Ops_l404_7 = 3'b010;
        end else begin
          if(when_Fp16Ops_l335_1) begin
            _zz_when_Fp16Ops_l404_7 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l404_7 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l331_1 = _zz_when_Fp16Ops_l329_15[2];
  assign when_Fp16Ops_l333_1 = _zz_when_Fp16Ops_l329_15[1];
  assign when_Fp16Ops_l335_1 = _zz_when_Fp16Ops_l329_15[0];
  assign _zz_when_Fp16Ops_l404_8 = (_zz_when_Fp16Ops_l329_14 ? _zz__zz_when_Fp16Ops_l404_8 : _zz__zz_when_Fp16Ops_l404_8_2);
  assign _zz_when_Fp16Ops_l404_9 = (_zz_when_Fp16Ops_l329_11 ? _zz__zz_when_Fp16Ops_l404_9 : _zz__zz_when_Fp16Ops_l404_9_2);
  assign _zz_when_Fp16Ops_l404_10 = (_zz_when_Fp16Ops_l404_6 ? _zz__zz_when_Fp16Ops_l404_10 : _zz__zz_when_Fp16Ops_l404_10_2);
  assign _zz_when_Fp16Ops_l398_4 = (_zz_when_Fp16Ops_l398_3 <<< _zz_when_Fp16Ops_l404_10);
  assign _zz_when_Fp16Ops_l398_5 = (_zz__zz_when_Fp16Ops_l398_5 + _zz__zz_when_Fp16Ops_l398_5_2);
  assign when_Fp16Ops_l398_1 = _zz_when_Fp16Ops_l398_5[10];
  assign _zz_when_Fp16Ops_l404_11 = (_zz__zz_when_Fp16Ops_l404_11 + _zz__zz_when_Fp16Ops_l404_11_2);
  always @(*) begin
    if(when_Fp16Ops_l398_1) begin
      _zz_when_Fp16Ops_l78_7 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l78_7 = _zz_when_Fp16Ops_l398_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l404_1 = (7'h1f <= _zz_when_Fp16Ops_l404_11);
  assign when_Fp16Ops_l407_1 = (_zz_when_Fp16Ops_l404_11 == 7'h0);
  assign _zz_when_Fp16Ops_l78_8 = (((_zz_when_Fp16Ops_l78_5[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l78_5[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l78_5[15],15'h0} : _zz_when_Fp16Ops_l78_5);
  assign _zz_when_Fp16Ops_l78_9 = (((scale_regs_1[14 : 10] == 5'h0) && (scale_regs_1[9 : 0] != 10'h0)) ? {scale_regs_1[15],15'h0} : scale_regs_1);
  assign _zz_dequant_fp16_1_1 = (_zz_when_Fp16Ops_l78_8[15] ^ _zz_when_Fp16Ops_l78_9[15]);
  assign _zz_when_Fp16Ops_l80_4 = (_zz_when_Fp16Ops_l78_8[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_5 = (_zz_when_Fp16Ops_l78_9[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_6 = ((_zz_when_Fp16Ops_l78_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_8[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l80_7 = ((_zz_when_Fp16Ops_l78_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_9[9 : 0] == 10'h0));
  assign when_Fp16Ops_l78_1 = (((_zz_when_Fp16Ops_l78_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_8[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l78_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_9[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l78_1) begin
      _zz_dequant_fp16_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l80_1) begin
        _zz_dequant_fp16_1 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l82_1) begin
          _zz_dequant_fp16_1 = {{_zz_dequant_fp16_1_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l84_1) begin
            _zz_dequant_fp16_1 = {_zz_dequant_fp16_1_1,15'h0};
          end else begin
            if(when_Fp16Ops_l130_1) begin
              _zz_dequant_fp16_1 = {{_zz_dequant_fp16_1_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l132_1) begin
                _zz_dequant_fp16_1 = {_zz_dequant_fp16_1_1,15'h0};
              end else begin
                _zz_dequant_fp16_1 = {{_zz_dequant_fp16_1_1,_zz__zz_dequant_fp16_1},_zz_dequant_fp16_1_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l110_1 = ({1'b1,_zz_when_Fp16Ops_l78_8[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l78_9[9 : 0]});
  assign when_Fp16Ops_l110_1 = _zz_when_Fp16Ops_l110_1[21];
  always @(*) begin
    if(when_Fp16Ops_l110_1) begin
      _zz_when_Fp16Ops_l123_3 = _zz_when_Fp16Ops_l110_1[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l123_3 = _zz_when_Fp16Ops_l110_1[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l110_1) begin
      _zz_when_Fp16Ops_l123_4 = _zz_when_Fp16Ops_l110_1[10];
    end else begin
      _zz_when_Fp16Ops_l123_4 = _zz_when_Fp16Ops_l110_1[9];
    end
  end

  assign _zz_when_Fp16Ops_l123_5 = (_zz__zz_when_Fp16Ops_l123_5 + _zz__zz_when_Fp16Ops_l123_5_1);
  assign when_Fp16Ops_l123_1 = _zz_when_Fp16Ops_l123_5[10];
  assign _zz_when_Fp16Ops_l130_1 = ($signed(_zz__zz_when_Fp16Ops_l130_1_1) + $signed(_zz__zz_when_Fp16Ops_l130_1_13));
  always @(*) begin
    if(when_Fp16Ops_l123_1) begin
      _zz_dequant_fp16_1_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_1_2 = _zz_when_Fp16Ops_l123_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l130_1 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l130_1));
  assign when_Fp16Ops_l132_1 = ($signed(_zz_when_Fp16Ops_l130_1) <= $signed(8'h0));
  assign when_Fp16Ops_l80_1 = ((_zz_when_Fp16Ops_l80_6 && _zz_when_Fp16Ops_l80_5) || (_zz_when_Fp16Ops_l80_4 && _zz_when_Fp16Ops_l80_7));
  assign when_Fp16Ops_l82_1 = (_zz_when_Fp16Ops_l80_6 || _zz_when_Fp16Ops_l80_7);
  assign when_Fp16Ops_l84_1 = (_zz_when_Fp16Ops_l80_4 || _zz_when_Fp16Ops_l80_5);
  assign dequant_fp16_1 = _zz_dequant_fp16_1;
  assign _zz_when_Fp16Ops_l78_11 = accum_int_2[31];
  assign _zz_when_Fp16Ops_l398_6 = (_zz_when_Fp16Ops_l78_11 ? _zz__zz_when_Fp16Ops_l398_6 : accum_int_2);
  assign when_Fp16Ops_l378_2 = ($signed(accum_int_2) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l378_2) begin
      _zz_when_Fp16Ops_l78_10 = 16'h0;
    end else begin
      if(when_Fp16Ops_l404_2) begin
        _zz_when_Fp16Ops_l78_10 = {{_zz_when_Fp16Ops_l78_11,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l407_2) begin
          _zz_when_Fp16Ops_l78_10 = {_zz_when_Fp16Ops_l78_11,15'h0};
        end else begin
          _zz_when_Fp16Ops_l78_10 = {{_zz_when_Fp16Ops_l78_11,_zz_when_Fp16Ops_l404_17[4 : 0]},_zz_when_Fp16Ops_l78_12};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l329_16 = _zz_when_Fp16Ops_l398_6[31 : 16];
  assign _zz_when_Fp16Ops_l404_12 = (_zz_when_Fp16Ops_l329_16 == 16'h0);
  assign _zz_when_Fp16Ops_l329_17 = (_zz_when_Fp16Ops_l404_12 ? _zz_when_Fp16Ops_l398_6[15 : 0] : _zz_when_Fp16Ops_l329_16);
  assign _zz_when_Fp16Ops_l329_18 = _zz_when_Fp16Ops_l329_17[15 : 8];
  assign _zz_when_Fp16Ops_l329_19 = (_zz_when_Fp16Ops_l329_18 == 8'h0);
  assign _zz_when_Fp16Ops_l329_20 = (_zz_when_Fp16Ops_l329_19 ? _zz_when_Fp16Ops_l329_17[7 : 0] : _zz_when_Fp16Ops_l329_18);
  assign _zz_when_Fp16Ops_l329_21 = _zz_when_Fp16Ops_l329_20[7 : 4];
  assign _zz_when_Fp16Ops_l329_22 = (_zz_when_Fp16Ops_l329_21 == 4'b0000);
  assign _zz_when_Fp16Ops_l329_23 = (_zz_when_Fp16Ops_l329_22 ? _zz_when_Fp16Ops_l329_20[3 : 0] : _zz_when_Fp16Ops_l329_21);
  assign when_Fp16Ops_l329_2 = _zz_when_Fp16Ops_l329_23[3];
  always @(*) begin
    if(when_Fp16Ops_l329_2) begin
      _zz_when_Fp16Ops_l404_13 = 3'b000;
    end else begin
      if(when_Fp16Ops_l331_2) begin
        _zz_when_Fp16Ops_l404_13 = 3'b001;
      end else begin
        if(when_Fp16Ops_l333_2) begin
          _zz_when_Fp16Ops_l404_13 = 3'b010;
        end else begin
          if(when_Fp16Ops_l335_2) begin
            _zz_when_Fp16Ops_l404_13 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l404_13 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l331_2 = _zz_when_Fp16Ops_l329_23[2];
  assign when_Fp16Ops_l333_2 = _zz_when_Fp16Ops_l329_23[1];
  assign when_Fp16Ops_l335_2 = _zz_when_Fp16Ops_l329_23[0];
  assign _zz_when_Fp16Ops_l404_14 = (_zz_when_Fp16Ops_l329_22 ? _zz__zz_when_Fp16Ops_l404_14 : _zz__zz_when_Fp16Ops_l404_14_2);
  assign _zz_when_Fp16Ops_l404_15 = (_zz_when_Fp16Ops_l329_19 ? _zz__zz_when_Fp16Ops_l404_15 : _zz__zz_when_Fp16Ops_l404_15_2);
  assign _zz_when_Fp16Ops_l404_16 = (_zz_when_Fp16Ops_l404_12 ? _zz__zz_when_Fp16Ops_l404_16 : _zz__zz_when_Fp16Ops_l404_16_2);
  assign _zz_when_Fp16Ops_l398_7 = (_zz_when_Fp16Ops_l398_6 <<< _zz_when_Fp16Ops_l404_16);
  assign _zz_when_Fp16Ops_l398_8 = (_zz__zz_when_Fp16Ops_l398_8 + _zz__zz_when_Fp16Ops_l398_8_2);
  assign when_Fp16Ops_l398_2 = _zz_when_Fp16Ops_l398_8[10];
  assign _zz_when_Fp16Ops_l404_17 = (_zz__zz_when_Fp16Ops_l404_17 + _zz__zz_when_Fp16Ops_l404_17_2);
  always @(*) begin
    if(when_Fp16Ops_l398_2) begin
      _zz_when_Fp16Ops_l78_12 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l78_12 = _zz_when_Fp16Ops_l398_8[9 : 0];
    end
  end

  assign when_Fp16Ops_l404_2 = (7'h1f <= _zz_when_Fp16Ops_l404_17);
  assign when_Fp16Ops_l407_2 = (_zz_when_Fp16Ops_l404_17 == 7'h0);
  assign _zz_when_Fp16Ops_l78_13 = (((_zz_when_Fp16Ops_l78_10[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l78_10[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l78_10[15],15'h0} : _zz_when_Fp16Ops_l78_10);
  assign _zz_when_Fp16Ops_l78_14 = (((scale_regs_2[14 : 10] == 5'h0) && (scale_regs_2[9 : 0] != 10'h0)) ? {scale_regs_2[15],15'h0} : scale_regs_2);
  assign _zz_dequant_fp16_2_1 = (_zz_when_Fp16Ops_l78_13[15] ^ _zz_when_Fp16Ops_l78_14[15]);
  assign _zz_when_Fp16Ops_l80_8 = (_zz_when_Fp16Ops_l78_13[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_9 = (_zz_when_Fp16Ops_l78_14[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_10 = ((_zz_when_Fp16Ops_l78_13[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_13[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l80_11 = ((_zz_when_Fp16Ops_l78_14[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_14[9 : 0] == 10'h0));
  assign when_Fp16Ops_l78_2 = (((_zz_when_Fp16Ops_l78_13[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_13[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l78_14[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_14[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l78_2) begin
      _zz_dequant_fp16_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l80_2) begin
        _zz_dequant_fp16_2 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l82_2) begin
          _zz_dequant_fp16_2 = {{_zz_dequant_fp16_2_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l84_2) begin
            _zz_dequant_fp16_2 = {_zz_dequant_fp16_2_1,15'h0};
          end else begin
            if(when_Fp16Ops_l130_2) begin
              _zz_dequant_fp16_2 = {{_zz_dequant_fp16_2_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l132_2) begin
                _zz_dequant_fp16_2 = {_zz_dequant_fp16_2_1,15'h0};
              end else begin
                _zz_dequant_fp16_2 = {{_zz_dequant_fp16_2_1,_zz__zz_dequant_fp16_2},_zz_dequant_fp16_2_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l110_2 = ({1'b1,_zz_when_Fp16Ops_l78_13[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l78_14[9 : 0]});
  assign when_Fp16Ops_l110_2 = _zz_when_Fp16Ops_l110_2[21];
  always @(*) begin
    if(when_Fp16Ops_l110_2) begin
      _zz_when_Fp16Ops_l123_6 = _zz_when_Fp16Ops_l110_2[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l123_6 = _zz_when_Fp16Ops_l110_2[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l110_2) begin
      _zz_when_Fp16Ops_l123_7 = _zz_when_Fp16Ops_l110_2[10];
    end else begin
      _zz_when_Fp16Ops_l123_7 = _zz_when_Fp16Ops_l110_2[9];
    end
  end

  assign _zz_when_Fp16Ops_l123_8 = (_zz__zz_when_Fp16Ops_l123_8 + _zz__zz_when_Fp16Ops_l123_8_1);
  assign when_Fp16Ops_l123_2 = _zz_when_Fp16Ops_l123_8[10];
  assign _zz_when_Fp16Ops_l130_2 = ($signed(_zz__zz_when_Fp16Ops_l130_2_1) + $signed(_zz__zz_when_Fp16Ops_l130_2_13));
  always @(*) begin
    if(when_Fp16Ops_l123_2) begin
      _zz_dequant_fp16_2_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_2_2 = _zz_when_Fp16Ops_l123_8[9 : 0];
    end
  end

  assign when_Fp16Ops_l130_2 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l130_2));
  assign when_Fp16Ops_l132_2 = ($signed(_zz_when_Fp16Ops_l130_2) <= $signed(8'h0));
  assign when_Fp16Ops_l80_2 = ((_zz_when_Fp16Ops_l80_10 && _zz_when_Fp16Ops_l80_9) || (_zz_when_Fp16Ops_l80_8 && _zz_when_Fp16Ops_l80_11));
  assign when_Fp16Ops_l82_2 = (_zz_when_Fp16Ops_l80_10 || _zz_when_Fp16Ops_l80_11);
  assign when_Fp16Ops_l84_2 = (_zz_when_Fp16Ops_l80_8 || _zz_when_Fp16Ops_l80_9);
  assign dequant_fp16_2 = _zz_dequant_fp16_2;
  assign _zz_when_Fp16Ops_l78_16 = accum_int_3[31];
  assign _zz_when_Fp16Ops_l398_9 = (_zz_when_Fp16Ops_l78_16 ? _zz__zz_when_Fp16Ops_l398_9 : accum_int_3);
  assign when_Fp16Ops_l378_3 = ($signed(accum_int_3) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l378_3) begin
      _zz_when_Fp16Ops_l78_15 = 16'h0;
    end else begin
      if(when_Fp16Ops_l404_3) begin
        _zz_when_Fp16Ops_l78_15 = {{_zz_when_Fp16Ops_l78_16,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l407_3) begin
          _zz_when_Fp16Ops_l78_15 = {_zz_when_Fp16Ops_l78_16,15'h0};
        end else begin
          _zz_when_Fp16Ops_l78_15 = {{_zz_when_Fp16Ops_l78_16,_zz_when_Fp16Ops_l404_23[4 : 0]},_zz_when_Fp16Ops_l78_17};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l329_24 = _zz_when_Fp16Ops_l398_9[31 : 16];
  assign _zz_when_Fp16Ops_l404_18 = (_zz_when_Fp16Ops_l329_24 == 16'h0);
  assign _zz_when_Fp16Ops_l329_25 = (_zz_when_Fp16Ops_l404_18 ? _zz_when_Fp16Ops_l398_9[15 : 0] : _zz_when_Fp16Ops_l329_24);
  assign _zz_when_Fp16Ops_l329_26 = _zz_when_Fp16Ops_l329_25[15 : 8];
  assign _zz_when_Fp16Ops_l329_27 = (_zz_when_Fp16Ops_l329_26 == 8'h0);
  assign _zz_when_Fp16Ops_l329_28 = (_zz_when_Fp16Ops_l329_27 ? _zz_when_Fp16Ops_l329_25[7 : 0] : _zz_when_Fp16Ops_l329_26);
  assign _zz_when_Fp16Ops_l329_29 = _zz_when_Fp16Ops_l329_28[7 : 4];
  assign _zz_when_Fp16Ops_l329_30 = (_zz_when_Fp16Ops_l329_29 == 4'b0000);
  assign _zz_when_Fp16Ops_l329_31 = (_zz_when_Fp16Ops_l329_30 ? _zz_when_Fp16Ops_l329_28[3 : 0] : _zz_when_Fp16Ops_l329_29);
  assign when_Fp16Ops_l329_3 = _zz_when_Fp16Ops_l329_31[3];
  always @(*) begin
    if(when_Fp16Ops_l329_3) begin
      _zz_when_Fp16Ops_l404_19 = 3'b000;
    end else begin
      if(when_Fp16Ops_l331_3) begin
        _zz_when_Fp16Ops_l404_19 = 3'b001;
      end else begin
        if(when_Fp16Ops_l333_3) begin
          _zz_when_Fp16Ops_l404_19 = 3'b010;
        end else begin
          if(when_Fp16Ops_l335_3) begin
            _zz_when_Fp16Ops_l404_19 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l404_19 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l331_3 = _zz_when_Fp16Ops_l329_31[2];
  assign when_Fp16Ops_l333_3 = _zz_when_Fp16Ops_l329_31[1];
  assign when_Fp16Ops_l335_3 = _zz_when_Fp16Ops_l329_31[0];
  assign _zz_when_Fp16Ops_l404_20 = (_zz_when_Fp16Ops_l329_30 ? _zz__zz_when_Fp16Ops_l404_20 : _zz__zz_when_Fp16Ops_l404_20_2);
  assign _zz_when_Fp16Ops_l404_21 = (_zz_when_Fp16Ops_l329_27 ? _zz__zz_when_Fp16Ops_l404_21 : _zz__zz_when_Fp16Ops_l404_21_2);
  assign _zz_when_Fp16Ops_l404_22 = (_zz_when_Fp16Ops_l404_18 ? _zz__zz_when_Fp16Ops_l404_22 : _zz__zz_when_Fp16Ops_l404_22_2);
  assign _zz_when_Fp16Ops_l398_10 = (_zz_when_Fp16Ops_l398_9 <<< _zz_when_Fp16Ops_l404_22);
  assign _zz_when_Fp16Ops_l398_11 = (_zz__zz_when_Fp16Ops_l398_11 + _zz__zz_when_Fp16Ops_l398_11_2);
  assign when_Fp16Ops_l398_3 = _zz_when_Fp16Ops_l398_11[10];
  assign _zz_when_Fp16Ops_l404_23 = (_zz__zz_when_Fp16Ops_l404_23 + _zz__zz_when_Fp16Ops_l404_23_2);
  always @(*) begin
    if(when_Fp16Ops_l398_3) begin
      _zz_when_Fp16Ops_l78_17 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l78_17 = _zz_when_Fp16Ops_l398_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l404_3 = (7'h1f <= _zz_when_Fp16Ops_l404_23);
  assign when_Fp16Ops_l407_3 = (_zz_when_Fp16Ops_l404_23 == 7'h0);
  assign _zz_when_Fp16Ops_l78_18 = (((_zz_when_Fp16Ops_l78_15[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l78_15[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l78_15[15],15'h0} : _zz_when_Fp16Ops_l78_15);
  assign _zz_when_Fp16Ops_l78_19 = (((scale_regs_3[14 : 10] == 5'h0) && (scale_regs_3[9 : 0] != 10'h0)) ? {scale_regs_3[15],15'h0} : scale_regs_3);
  assign _zz_dequant_fp16_3_1 = (_zz_when_Fp16Ops_l78_18[15] ^ _zz_when_Fp16Ops_l78_19[15]);
  assign _zz_when_Fp16Ops_l80_12 = (_zz_when_Fp16Ops_l78_18[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_13 = (_zz_when_Fp16Ops_l78_19[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_14 = ((_zz_when_Fp16Ops_l78_18[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_18[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l80_15 = ((_zz_when_Fp16Ops_l78_19[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_19[9 : 0] == 10'h0));
  assign when_Fp16Ops_l78_3 = (((_zz_when_Fp16Ops_l78_18[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_18[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l78_19[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_19[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l78_3) begin
      _zz_dequant_fp16_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l80_3) begin
        _zz_dequant_fp16_3 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l82_3) begin
          _zz_dequant_fp16_3 = {{_zz_dequant_fp16_3_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l84_3) begin
            _zz_dequant_fp16_3 = {_zz_dequant_fp16_3_1,15'h0};
          end else begin
            if(when_Fp16Ops_l130_3) begin
              _zz_dequant_fp16_3 = {{_zz_dequant_fp16_3_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l132_3) begin
                _zz_dequant_fp16_3 = {_zz_dequant_fp16_3_1,15'h0};
              end else begin
                _zz_dequant_fp16_3 = {{_zz_dequant_fp16_3_1,_zz__zz_dequant_fp16_3},_zz_dequant_fp16_3_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l110_3 = ({1'b1,_zz_when_Fp16Ops_l78_18[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l78_19[9 : 0]});
  assign when_Fp16Ops_l110_3 = _zz_when_Fp16Ops_l110_3[21];
  always @(*) begin
    if(when_Fp16Ops_l110_3) begin
      _zz_when_Fp16Ops_l123_9 = _zz_when_Fp16Ops_l110_3[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l123_9 = _zz_when_Fp16Ops_l110_3[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l110_3) begin
      _zz_when_Fp16Ops_l123_10 = _zz_when_Fp16Ops_l110_3[10];
    end else begin
      _zz_when_Fp16Ops_l123_10 = _zz_when_Fp16Ops_l110_3[9];
    end
  end

  assign _zz_when_Fp16Ops_l123_11 = (_zz__zz_when_Fp16Ops_l123_11 + _zz__zz_when_Fp16Ops_l123_11_1);
  assign when_Fp16Ops_l123_3 = _zz_when_Fp16Ops_l123_11[10];
  assign _zz_when_Fp16Ops_l130_3 = ($signed(_zz__zz_when_Fp16Ops_l130_3_1) + $signed(_zz__zz_when_Fp16Ops_l130_3_13));
  always @(*) begin
    if(when_Fp16Ops_l123_3) begin
      _zz_dequant_fp16_3_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_3_2 = _zz_when_Fp16Ops_l123_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l130_3 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l130_3));
  assign when_Fp16Ops_l132_3 = ($signed(_zz_when_Fp16Ops_l130_3) <= $signed(8'h0));
  assign when_Fp16Ops_l80_3 = ((_zz_when_Fp16Ops_l80_14 && _zz_when_Fp16Ops_l80_13) || (_zz_when_Fp16Ops_l80_12 && _zz_when_Fp16Ops_l80_15));
  assign when_Fp16Ops_l82_3 = (_zz_when_Fp16Ops_l80_14 || _zz_when_Fp16Ops_l80_15);
  assign when_Fp16Ops_l84_3 = (_zz_when_Fp16Ops_l80_12 || _zz_when_Fp16Ops_l80_13);
  assign dequant_fp16_3 = _zz_dequant_fp16_3;
  assign _zz_when_Fp16Ops_l78_21 = accum_int_4[31];
  assign _zz_when_Fp16Ops_l398_12 = (_zz_when_Fp16Ops_l78_21 ? _zz__zz_when_Fp16Ops_l398_12 : accum_int_4);
  assign when_Fp16Ops_l378_4 = ($signed(accum_int_4) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l378_4) begin
      _zz_when_Fp16Ops_l78_20 = 16'h0;
    end else begin
      if(when_Fp16Ops_l404_4) begin
        _zz_when_Fp16Ops_l78_20 = {{_zz_when_Fp16Ops_l78_21,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l407_4) begin
          _zz_when_Fp16Ops_l78_20 = {_zz_when_Fp16Ops_l78_21,15'h0};
        end else begin
          _zz_when_Fp16Ops_l78_20 = {{_zz_when_Fp16Ops_l78_21,_zz_when_Fp16Ops_l404_29[4 : 0]},_zz_when_Fp16Ops_l78_22};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l329_32 = _zz_when_Fp16Ops_l398_12[31 : 16];
  assign _zz_when_Fp16Ops_l404_24 = (_zz_when_Fp16Ops_l329_32 == 16'h0);
  assign _zz_when_Fp16Ops_l329_33 = (_zz_when_Fp16Ops_l404_24 ? _zz_when_Fp16Ops_l398_12[15 : 0] : _zz_when_Fp16Ops_l329_32);
  assign _zz_when_Fp16Ops_l329_34 = _zz_when_Fp16Ops_l329_33[15 : 8];
  assign _zz_when_Fp16Ops_l329_35 = (_zz_when_Fp16Ops_l329_34 == 8'h0);
  assign _zz_when_Fp16Ops_l329_36 = (_zz_when_Fp16Ops_l329_35 ? _zz_when_Fp16Ops_l329_33[7 : 0] : _zz_when_Fp16Ops_l329_34);
  assign _zz_when_Fp16Ops_l329_37 = _zz_when_Fp16Ops_l329_36[7 : 4];
  assign _zz_when_Fp16Ops_l329_38 = (_zz_when_Fp16Ops_l329_37 == 4'b0000);
  assign _zz_when_Fp16Ops_l329_39 = (_zz_when_Fp16Ops_l329_38 ? _zz_when_Fp16Ops_l329_36[3 : 0] : _zz_when_Fp16Ops_l329_37);
  assign when_Fp16Ops_l329_4 = _zz_when_Fp16Ops_l329_39[3];
  always @(*) begin
    if(when_Fp16Ops_l329_4) begin
      _zz_when_Fp16Ops_l404_25 = 3'b000;
    end else begin
      if(when_Fp16Ops_l331_4) begin
        _zz_when_Fp16Ops_l404_25 = 3'b001;
      end else begin
        if(when_Fp16Ops_l333_4) begin
          _zz_when_Fp16Ops_l404_25 = 3'b010;
        end else begin
          if(when_Fp16Ops_l335_4) begin
            _zz_when_Fp16Ops_l404_25 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l404_25 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l331_4 = _zz_when_Fp16Ops_l329_39[2];
  assign when_Fp16Ops_l333_4 = _zz_when_Fp16Ops_l329_39[1];
  assign when_Fp16Ops_l335_4 = _zz_when_Fp16Ops_l329_39[0];
  assign _zz_when_Fp16Ops_l404_26 = (_zz_when_Fp16Ops_l329_38 ? _zz__zz_when_Fp16Ops_l404_26 : _zz__zz_when_Fp16Ops_l404_26_2);
  assign _zz_when_Fp16Ops_l404_27 = (_zz_when_Fp16Ops_l329_35 ? _zz__zz_when_Fp16Ops_l404_27 : _zz__zz_when_Fp16Ops_l404_27_2);
  assign _zz_when_Fp16Ops_l404_28 = (_zz_when_Fp16Ops_l404_24 ? _zz__zz_when_Fp16Ops_l404_28 : _zz__zz_when_Fp16Ops_l404_28_2);
  assign _zz_when_Fp16Ops_l398_13 = (_zz_when_Fp16Ops_l398_12 <<< _zz_when_Fp16Ops_l404_28);
  assign _zz_when_Fp16Ops_l398_14 = (_zz__zz_when_Fp16Ops_l398_14 + _zz__zz_when_Fp16Ops_l398_14_2);
  assign when_Fp16Ops_l398_4 = _zz_when_Fp16Ops_l398_14[10];
  assign _zz_when_Fp16Ops_l404_29 = (_zz__zz_when_Fp16Ops_l404_29 + _zz__zz_when_Fp16Ops_l404_29_2);
  always @(*) begin
    if(when_Fp16Ops_l398_4) begin
      _zz_when_Fp16Ops_l78_22 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l78_22 = _zz_when_Fp16Ops_l398_14[9 : 0];
    end
  end

  assign when_Fp16Ops_l404_4 = (7'h1f <= _zz_when_Fp16Ops_l404_29);
  assign when_Fp16Ops_l407_4 = (_zz_when_Fp16Ops_l404_29 == 7'h0);
  assign _zz_when_Fp16Ops_l78_23 = (((_zz_when_Fp16Ops_l78_20[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l78_20[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l78_20[15],15'h0} : _zz_when_Fp16Ops_l78_20);
  assign _zz_when_Fp16Ops_l78_24 = (((scale_regs_4[14 : 10] == 5'h0) && (scale_regs_4[9 : 0] != 10'h0)) ? {scale_regs_4[15],15'h0} : scale_regs_4);
  assign _zz_dequant_fp16_4_1 = (_zz_when_Fp16Ops_l78_23[15] ^ _zz_when_Fp16Ops_l78_24[15]);
  assign _zz_when_Fp16Ops_l80_16 = (_zz_when_Fp16Ops_l78_23[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_17 = (_zz_when_Fp16Ops_l78_24[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_18 = ((_zz_when_Fp16Ops_l78_23[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_23[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l80_19 = ((_zz_when_Fp16Ops_l78_24[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_24[9 : 0] == 10'h0));
  assign when_Fp16Ops_l78_4 = (((_zz_when_Fp16Ops_l78_23[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_23[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l78_24[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_24[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l78_4) begin
      _zz_dequant_fp16_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l80_4) begin
        _zz_dequant_fp16_4 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l82_4) begin
          _zz_dequant_fp16_4 = {{_zz_dequant_fp16_4_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l84_4) begin
            _zz_dequant_fp16_4 = {_zz_dequant_fp16_4_1,15'h0};
          end else begin
            if(when_Fp16Ops_l130_4) begin
              _zz_dequant_fp16_4 = {{_zz_dequant_fp16_4_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l132_4) begin
                _zz_dequant_fp16_4 = {_zz_dequant_fp16_4_1,15'h0};
              end else begin
                _zz_dequant_fp16_4 = {{_zz_dequant_fp16_4_1,_zz__zz_dequant_fp16_4},_zz_dequant_fp16_4_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l110_4 = ({1'b1,_zz_when_Fp16Ops_l78_23[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l78_24[9 : 0]});
  assign when_Fp16Ops_l110_4 = _zz_when_Fp16Ops_l110_4[21];
  always @(*) begin
    if(when_Fp16Ops_l110_4) begin
      _zz_when_Fp16Ops_l123_12 = _zz_when_Fp16Ops_l110_4[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l123_12 = _zz_when_Fp16Ops_l110_4[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l110_4) begin
      _zz_when_Fp16Ops_l123_13 = _zz_when_Fp16Ops_l110_4[10];
    end else begin
      _zz_when_Fp16Ops_l123_13 = _zz_when_Fp16Ops_l110_4[9];
    end
  end

  assign _zz_when_Fp16Ops_l123_14 = (_zz__zz_when_Fp16Ops_l123_14 + _zz__zz_when_Fp16Ops_l123_14_1);
  assign when_Fp16Ops_l123_4 = _zz_when_Fp16Ops_l123_14[10];
  assign _zz_when_Fp16Ops_l130_4 = ($signed(_zz__zz_when_Fp16Ops_l130_4_1) + $signed(_zz__zz_when_Fp16Ops_l130_4_13));
  always @(*) begin
    if(when_Fp16Ops_l123_4) begin
      _zz_dequant_fp16_4_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_4_2 = _zz_when_Fp16Ops_l123_14[9 : 0];
    end
  end

  assign when_Fp16Ops_l130_4 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l130_4));
  assign when_Fp16Ops_l132_4 = ($signed(_zz_when_Fp16Ops_l130_4) <= $signed(8'h0));
  assign when_Fp16Ops_l80_4 = ((_zz_when_Fp16Ops_l80_18 && _zz_when_Fp16Ops_l80_17) || (_zz_when_Fp16Ops_l80_16 && _zz_when_Fp16Ops_l80_19));
  assign when_Fp16Ops_l82_4 = (_zz_when_Fp16Ops_l80_18 || _zz_when_Fp16Ops_l80_19);
  assign when_Fp16Ops_l84_4 = (_zz_when_Fp16Ops_l80_16 || _zz_when_Fp16Ops_l80_17);
  assign dequant_fp16_4 = _zz_dequant_fp16_4;
  assign _zz_when_Fp16Ops_l78_26 = accum_int_5[31];
  assign _zz_when_Fp16Ops_l398_15 = (_zz_when_Fp16Ops_l78_26 ? _zz__zz_when_Fp16Ops_l398_15 : accum_int_5);
  assign when_Fp16Ops_l378_5 = ($signed(accum_int_5) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l378_5) begin
      _zz_when_Fp16Ops_l78_25 = 16'h0;
    end else begin
      if(when_Fp16Ops_l404_5) begin
        _zz_when_Fp16Ops_l78_25 = {{_zz_when_Fp16Ops_l78_26,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l407_5) begin
          _zz_when_Fp16Ops_l78_25 = {_zz_when_Fp16Ops_l78_26,15'h0};
        end else begin
          _zz_when_Fp16Ops_l78_25 = {{_zz_when_Fp16Ops_l78_26,_zz_when_Fp16Ops_l404_35[4 : 0]},_zz_when_Fp16Ops_l78_27};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l329_40 = _zz_when_Fp16Ops_l398_15[31 : 16];
  assign _zz_when_Fp16Ops_l404_30 = (_zz_when_Fp16Ops_l329_40 == 16'h0);
  assign _zz_when_Fp16Ops_l329_41 = (_zz_when_Fp16Ops_l404_30 ? _zz_when_Fp16Ops_l398_15[15 : 0] : _zz_when_Fp16Ops_l329_40);
  assign _zz_when_Fp16Ops_l329_42 = _zz_when_Fp16Ops_l329_41[15 : 8];
  assign _zz_when_Fp16Ops_l329_43 = (_zz_when_Fp16Ops_l329_42 == 8'h0);
  assign _zz_when_Fp16Ops_l329_44 = (_zz_when_Fp16Ops_l329_43 ? _zz_when_Fp16Ops_l329_41[7 : 0] : _zz_when_Fp16Ops_l329_42);
  assign _zz_when_Fp16Ops_l329_45 = _zz_when_Fp16Ops_l329_44[7 : 4];
  assign _zz_when_Fp16Ops_l329_46 = (_zz_when_Fp16Ops_l329_45 == 4'b0000);
  assign _zz_when_Fp16Ops_l329_47 = (_zz_when_Fp16Ops_l329_46 ? _zz_when_Fp16Ops_l329_44[3 : 0] : _zz_when_Fp16Ops_l329_45);
  assign when_Fp16Ops_l329_5 = _zz_when_Fp16Ops_l329_47[3];
  always @(*) begin
    if(when_Fp16Ops_l329_5) begin
      _zz_when_Fp16Ops_l404_31 = 3'b000;
    end else begin
      if(when_Fp16Ops_l331_5) begin
        _zz_when_Fp16Ops_l404_31 = 3'b001;
      end else begin
        if(when_Fp16Ops_l333_5) begin
          _zz_when_Fp16Ops_l404_31 = 3'b010;
        end else begin
          if(when_Fp16Ops_l335_5) begin
            _zz_when_Fp16Ops_l404_31 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l404_31 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l331_5 = _zz_when_Fp16Ops_l329_47[2];
  assign when_Fp16Ops_l333_5 = _zz_when_Fp16Ops_l329_47[1];
  assign when_Fp16Ops_l335_5 = _zz_when_Fp16Ops_l329_47[0];
  assign _zz_when_Fp16Ops_l404_32 = (_zz_when_Fp16Ops_l329_46 ? _zz__zz_when_Fp16Ops_l404_32 : _zz__zz_when_Fp16Ops_l404_32_2);
  assign _zz_when_Fp16Ops_l404_33 = (_zz_when_Fp16Ops_l329_43 ? _zz__zz_when_Fp16Ops_l404_33 : _zz__zz_when_Fp16Ops_l404_33_2);
  assign _zz_when_Fp16Ops_l404_34 = (_zz_when_Fp16Ops_l404_30 ? _zz__zz_when_Fp16Ops_l404_34 : _zz__zz_when_Fp16Ops_l404_34_2);
  assign _zz_when_Fp16Ops_l398_16 = (_zz_when_Fp16Ops_l398_15 <<< _zz_when_Fp16Ops_l404_34);
  assign _zz_when_Fp16Ops_l398_17 = (_zz__zz_when_Fp16Ops_l398_17 + _zz__zz_when_Fp16Ops_l398_17_2);
  assign when_Fp16Ops_l398_5 = _zz_when_Fp16Ops_l398_17[10];
  assign _zz_when_Fp16Ops_l404_35 = (_zz__zz_when_Fp16Ops_l404_35 + _zz__zz_when_Fp16Ops_l404_35_2);
  always @(*) begin
    if(when_Fp16Ops_l398_5) begin
      _zz_when_Fp16Ops_l78_27 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l78_27 = _zz_when_Fp16Ops_l398_17[9 : 0];
    end
  end

  assign when_Fp16Ops_l404_5 = (7'h1f <= _zz_when_Fp16Ops_l404_35);
  assign when_Fp16Ops_l407_5 = (_zz_when_Fp16Ops_l404_35 == 7'h0);
  assign _zz_when_Fp16Ops_l78_28 = (((_zz_when_Fp16Ops_l78_25[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l78_25[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l78_25[15],15'h0} : _zz_when_Fp16Ops_l78_25);
  assign _zz_when_Fp16Ops_l78_29 = (((scale_regs_5[14 : 10] == 5'h0) && (scale_regs_5[9 : 0] != 10'h0)) ? {scale_regs_5[15],15'h0} : scale_regs_5);
  assign _zz_dequant_fp16_5_1 = (_zz_when_Fp16Ops_l78_28[15] ^ _zz_when_Fp16Ops_l78_29[15]);
  assign _zz_when_Fp16Ops_l80_20 = (_zz_when_Fp16Ops_l78_28[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_21 = (_zz_when_Fp16Ops_l78_29[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_22 = ((_zz_when_Fp16Ops_l78_28[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_28[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l80_23 = ((_zz_when_Fp16Ops_l78_29[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_29[9 : 0] == 10'h0));
  assign when_Fp16Ops_l78_5 = (((_zz_when_Fp16Ops_l78_28[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_28[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l78_29[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_29[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l78_5) begin
      _zz_dequant_fp16_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l80_5) begin
        _zz_dequant_fp16_5 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l82_5) begin
          _zz_dequant_fp16_5 = {{_zz_dequant_fp16_5_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l84_5) begin
            _zz_dequant_fp16_5 = {_zz_dequant_fp16_5_1,15'h0};
          end else begin
            if(when_Fp16Ops_l130_5) begin
              _zz_dequant_fp16_5 = {{_zz_dequant_fp16_5_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l132_5) begin
                _zz_dequant_fp16_5 = {_zz_dequant_fp16_5_1,15'h0};
              end else begin
                _zz_dequant_fp16_5 = {{_zz_dequant_fp16_5_1,_zz__zz_dequant_fp16_5},_zz_dequant_fp16_5_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l110_5 = ({1'b1,_zz_when_Fp16Ops_l78_28[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l78_29[9 : 0]});
  assign when_Fp16Ops_l110_5 = _zz_when_Fp16Ops_l110_5[21];
  always @(*) begin
    if(when_Fp16Ops_l110_5) begin
      _zz_when_Fp16Ops_l123_15 = _zz_when_Fp16Ops_l110_5[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l123_15 = _zz_when_Fp16Ops_l110_5[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l110_5) begin
      _zz_when_Fp16Ops_l123_16 = _zz_when_Fp16Ops_l110_5[10];
    end else begin
      _zz_when_Fp16Ops_l123_16 = _zz_when_Fp16Ops_l110_5[9];
    end
  end

  assign _zz_when_Fp16Ops_l123_17 = (_zz__zz_when_Fp16Ops_l123_17 + _zz__zz_when_Fp16Ops_l123_17_1);
  assign when_Fp16Ops_l123_5 = _zz_when_Fp16Ops_l123_17[10];
  assign _zz_when_Fp16Ops_l130_5 = ($signed(_zz__zz_when_Fp16Ops_l130_5_1) + $signed(_zz__zz_when_Fp16Ops_l130_5_13));
  always @(*) begin
    if(when_Fp16Ops_l123_5) begin
      _zz_dequant_fp16_5_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_5_2 = _zz_when_Fp16Ops_l123_17[9 : 0];
    end
  end

  assign when_Fp16Ops_l130_5 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l130_5));
  assign when_Fp16Ops_l132_5 = ($signed(_zz_when_Fp16Ops_l130_5) <= $signed(8'h0));
  assign when_Fp16Ops_l80_5 = ((_zz_when_Fp16Ops_l80_22 && _zz_when_Fp16Ops_l80_21) || (_zz_when_Fp16Ops_l80_20 && _zz_when_Fp16Ops_l80_23));
  assign when_Fp16Ops_l82_5 = (_zz_when_Fp16Ops_l80_22 || _zz_when_Fp16Ops_l80_23);
  assign when_Fp16Ops_l84_5 = (_zz_when_Fp16Ops_l80_20 || _zz_when_Fp16Ops_l80_21);
  assign dequant_fp16_5 = _zz_dequant_fp16_5;
  assign _zz_when_Fp16Ops_l78_31 = accum_int_6[31];
  assign _zz_when_Fp16Ops_l398_18 = (_zz_when_Fp16Ops_l78_31 ? _zz__zz_when_Fp16Ops_l398_18 : accum_int_6);
  assign when_Fp16Ops_l378_6 = ($signed(accum_int_6) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l378_6) begin
      _zz_when_Fp16Ops_l78_30 = 16'h0;
    end else begin
      if(when_Fp16Ops_l404_6) begin
        _zz_when_Fp16Ops_l78_30 = {{_zz_when_Fp16Ops_l78_31,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l407_6) begin
          _zz_when_Fp16Ops_l78_30 = {_zz_when_Fp16Ops_l78_31,15'h0};
        end else begin
          _zz_when_Fp16Ops_l78_30 = {{_zz_when_Fp16Ops_l78_31,_zz_when_Fp16Ops_l404_41[4 : 0]},_zz_when_Fp16Ops_l78_32};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l329_48 = _zz_when_Fp16Ops_l398_18[31 : 16];
  assign _zz_when_Fp16Ops_l404_36 = (_zz_when_Fp16Ops_l329_48 == 16'h0);
  assign _zz_when_Fp16Ops_l329_49 = (_zz_when_Fp16Ops_l404_36 ? _zz_when_Fp16Ops_l398_18[15 : 0] : _zz_when_Fp16Ops_l329_48);
  assign _zz_when_Fp16Ops_l329_50 = _zz_when_Fp16Ops_l329_49[15 : 8];
  assign _zz_when_Fp16Ops_l329_51 = (_zz_when_Fp16Ops_l329_50 == 8'h0);
  assign _zz_when_Fp16Ops_l329_52 = (_zz_when_Fp16Ops_l329_51 ? _zz_when_Fp16Ops_l329_49[7 : 0] : _zz_when_Fp16Ops_l329_50);
  assign _zz_when_Fp16Ops_l329_53 = _zz_when_Fp16Ops_l329_52[7 : 4];
  assign _zz_when_Fp16Ops_l329_54 = (_zz_when_Fp16Ops_l329_53 == 4'b0000);
  assign _zz_when_Fp16Ops_l329_55 = (_zz_when_Fp16Ops_l329_54 ? _zz_when_Fp16Ops_l329_52[3 : 0] : _zz_when_Fp16Ops_l329_53);
  assign when_Fp16Ops_l329_6 = _zz_when_Fp16Ops_l329_55[3];
  always @(*) begin
    if(when_Fp16Ops_l329_6) begin
      _zz_when_Fp16Ops_l404_37 = 3'b000;
    end else begin
      if(when_Fp16Ops_l331_6) begin
        _zz_when_Fp16Ops_l404_37 = 3'b001;
      end else begin
        if(when_Fp16Ops_l333_6) begin
          _zz_when_Fp16Ops_l404_37 = 3'b010;
        end else begin
          if(when_Fp16Ops_l335_6) begin
            _zz_when_Fp16Ops_l404_37 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l404_37 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l331_6 = _zz_when_Fp16Ops_l329_55[2];
  assign when_Fp16Ops_l333_6 = _zz_when_Fp16Ops_l329_55[1];
  assign when_Fp16Ops_l335_6 = _zz_when_Fp16Ops_l329_55[0];
  assign _zz_when_Fp16Ops_l404_38 = (_zz_when_Fp16Ops_l329_54 ? _zz__zz_when_Fp16Ops_l404_38 : _zz__zz_when_Fp16Ops_l404_38_2);
  assign _zz_when_Fp16Ops_l404_39 = (_zz_when_Fp16Ops_l329_51 ? _zz__zz_when_Fp16Ops_l404_39 : _zz__zz_when_Fp16Ops_l404_39_2);
  assign _zz_when_Fp16Ops_l404_40 = (_zz_when_Fp16Ops_l404_36 ? _zz__zz_when_Fp16Ops_l404_40 : _zz__zz_when_Fp16Ops_l404_40_2);
  assign _zz_when_Fp16Ops_l398_19 = (_zz_when_Fp16Ops_l398_18 <<< _zz_when_Fp16Ops_l404_40);
  assign _zz_when_Fp16Ops_l398_20 = (_zz__zz_when_Fp16Ops_l398_20 + _zz__zz_when_Fp16Ops_l398_20_2);
  assign when_Fp16Ops_l398_6 = _zz_when_Fp16Ops_l398_20[10];
  assign _zz_when_Fp16Ops_l404_41 = (_zz__zz_when_Fp16Ops_l404_41 + _zz__zz_when_Fp16Ops_l404_41_2);
  always @(*) begin
    if(when_Fp16Ops_l398_6) begin
      _zz_when_Fp16Ops_l78_32 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l78_32 = _zz_when_Fp16Ops_l398_20[9 : 0];
    end
  end

  assign when_Fp16Ops_l404_6 = (7'h1f <= _zz_when_Fp16Ops_l404_41);
  assign when_Fp16Ops_l407_6 = (_zz_when_Fp16Ops_l404_41 == 7'h0);
  assign _zz_when_Fp16Ops_l78_33 = (((_zz_when_Fp16Ops_l78_30[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l78_30[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l78_30[15],15'h0} : _zz_when_Fp16Ops_l78_30);
  assign _zz_when_Fp16Ops_l78_34 = (((scale_regs_6[14 : 10] == 5'h0) && (scale_regs_6[9 : 0] != 10'h0)) ? {scale_regs_6[15],15'h0} : scale_regs_6);
  assign _zz_dequant_fp16_6_1 = (_zz_when_Fp16Ops_l78_33[15] ^ _zz_when_Fp16Ops_l78_34[15]);
  assign _zz_when_Fp16Ops_l80_24 = (_zz_when_Fp16Ops_l78_33[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_25 = (_zz_when_Fp16Ops_l78_34[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_26 = ((_zz_when_Fp16Ops_l78_33[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_33[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l80_27 = ((_zz_when_Fp16Ops_l78_34[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_34[9 : 0] == 10'h0));
  assign when_Fp16Ops_l78_6 = (((_zz_when_Fp16Ops_l78_33[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_33[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l78_34[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_34[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l78_6) begin
      _zz_dequant_fp16_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l80_6) begin
        _zz_dequant_fp16_6 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l82_6) begin
          _zz_dequant_fp16_6 = {{_zz_dequant_fp16_6_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l84_6) begin
            _zz_dequant_fp16_6 = {_zz_dequant_fp16_6_1,15'h0};
          end else begin
            if(when_Fp16Ops_l130_6) begin
              _zz_dequant_fp16_6 = {{_zz_dequant_fp16_6_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l132_6) begin
                _zz_dequant_fp16_6 = {_zz_dequant_fp16_6_1,15'h0};
              end else begin
                _zz_dequant_fp16_6 = {{_zz_dequant_fp16_6_1,_zz__zz_dequant_fp16_6},_zz_dequant_fp16_6_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l110_6 = ({1'b1,_zz_when_Fp16Ops_l78_33[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l78_34[9 : 0]});
  assign when_Fp16Ops_l110_6 = _zz_when_Fp16Ops_l110_6[21];
  always @(*) begin
    if(when_Fp16Ops_l110_6) begin
      _zz_when_Fp16Ops_l123_18 = _zz_when_Fp16Ops_l110_6[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l123_18 = _zz_when_Fp16Ops_l110_6[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l110_6) begin
      _zz_when_Fp16Ops_l123_19 = _zz_when_Fp16Ops_l110_6[10];
    end else begin
      _zz_when_Fp16Ops_l123_19 = _zz_when_Fp16Ops_l110_6[9];
    end
  end

  assign _zz_when_Fp16Ops_l123_20 = (_zz__zz_when_Fp16Ops_l123_20 + _zz__zz_when_Fp16Ops_l123_20_1);
  assign when_Fp16Ops_l123_6 = _zz_when_Fp16Ops_l123_20[10];
  assign _zz_when_Fp16Ops_l130_6 = ($signed(_zz__zz_when_Fp16Ops_l130_6_1) + $signed(_zz__zz_when_Fp16Ops_l130_6_13));
  always @(*) begin
    if(when_Fp16Ops_l123_6) begin
      _zz_dequant_fp16_6_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_6_2 = _zz_when_Fp16Ops_l123_20[9 : 0];
    end
  end

  assign when_Fp16Ops_l130_6 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l130_6));
  assign when_Fp16Ops_l132_6 = ($signed(_zz_when_Fp16Ops_l130_6) <= $signed(8'h0));
  assign when_Fp16Ops_l80_6 = ((_zz_when_Fp16Ops_l80_26 && _zz_when_Fp16Ops_l80_25) || (_zz_when_Fp16Ops_l80_24 && _zz_when_Fp16Ops_l80_27));
  assign when_Fp16Ops_l82_6 = (_zz_when_Fp16Ops_l80_26 || _zz_when_Fp16Ops_l80_27);
  assign when_Fp16Ops_l84_6 = (_zz_when_Fp16Ops_l80_24 || _zz_when_Fp16Ops_l80_25);
  assign dequant_fp16_6 = _zz_dequant_fp16_6;
  assign _zz_when_Fp16Ops_l78_36 = accum_int_7[31];
  assign _zz_when_Fp16Ops_l398_21 = (_zz_when_Fp16Ops_l78_36 ? _zz__zz_when_Fp16Ops_l398_21 : accum_int_7);
  assign when_Fp16Ops_l378_7 = ($signed(accum_int_7) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l378_7) begin
      _zz_when_Fp16Ops_l78_35 = 16'h0;
    end else begin
      if(when_Fp16Ops_l404_7) begin
        _zz_when_Fp16Ops_l78_35 = {{_zz_when_Fp16Ops_l78_36,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l407_7) begin
          _zz_when_Fp16Ops_l78_35 = {_zz_when_Fp16Ops_l78_36,15'h0};
        end else begin
          _zz_when_Fp16Ops_l78_35 = {{_zz_when_Fp16Ops_l78_36,_zz_when_Fp16Ops_l404_47[4 : 0]},_zz_when_Fp16Ops_l78_37};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l329_56 = _zz_when_Fp16Ops_l398_21[31 : 16];
  assign _zz_when_Fp16Ops_l404_42 = (_zz_when_Fp16Ops_l329_56 == 16'h0);
  assign _zz_when_Fp16Ops_l329_57 = (_zz_when_Fp16Ops_l404_42 ? _zz_when_Fp16Ops_l398_21[15 : 0] : _zz_when_Fp16Ops_l329_56);
  assign _zz_when_Fp16Ops_l329_58 = _zz_when_Fp16Ops_l329_57[15 : 8];
  assign _zz_when_Fp16Ops_l329_59 = (_zz_when_Fp16Ops_l329_58 == 8'h0);
  assign _zz_when_Fp16Ops_l329_60 = (_zz_when_Fp16Ops_l329_59 ? _zz_when_Fp16Ops_l329_57[7 : 0] : _zz_when_Fp16Ops_l329_58);
  assign _zz_when_Fp16Ops_l329_61 = _zz_when_Fp16Ops_l329_60[7 : 4];
  assign _zz_when_Fp16Ops_l329_62 = (_zz_when_Fp16Ops_l329_61 == 4'b0000);
  assign _zz_when_Fp16Ops_l329_63 = (_zz_when_Fp16Ops_l329_62 ? _zz_when_Fp16Ops_l329_60[3 : 0] : _zz_when_Fp16Ops_l329_61);
  assign when_Fp16Ops_l329_7 = _zz_when_Fp16Ops_l329_63[3];
  always @(*) begin
    if(when_Fp16Ops_l329_7) begin
      _zz_when_Fp16Ops_l404_43 = 3'b000;
    end else begin
      if(when_Fp16Ops_l331_7) begin
        _zz_when_Fp16Ops_l404_43 = 3'b001;
      end else begin
        if(when_Fp16Ops_l333_7) begin
          _zz_when_Fp16Ops_l404_43 = 3'b010;
        end else begin
          if(when_Fp16Ops_l335_7) begin
            _zz_when_Fp16Ops_l404_43 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l404_43 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l331_7 = _zz_when_Fp16Ops_l329_63[2];
  assign when_Fp16Ops_l333_7 = _zz_when_Fp16Ops_l329_63[1];
  assign when_Fp16Ops_l335_7 = _zz_when_Fp16Ops_l329_63[0];
  assign _zz_when_Fp16Ops_l404_44 = (_zz_when_Fp16Ops_l329_62 ? _zz__zz_when_Fp16Ops_l404_44 : _zz__zz_when_Fp16Ops_l404_44_2);
  assign _zz_when_Fp16Ops_l404_45 = (_zz_when_Fp16Ops_l329_59 ? _zz__zz_when_Fp16Ops_l404_45 : _zz__zz_when_Fp16Ops_l404_45_2);
  assign _zz_when_Fp16Ops_l404_46 = (_zz_when_Fp16Ops_l404_42 ? _zz__zz_when_Fp16Ops_l404_46 : _zz__zz_when_Fp16Ops_l404_46_2);
  assign _zz_when_Fp16Ops_l398_22 = (_zz_when_Fp16Ops_l398_21 <<< _zz_when_Fp16Ops_l404_46);
  assign _zz_when_Fp16Ops_l398_23 = (_zz__zz_when_Fp16Ops_l398_23 + _zz__zz_when_Fp16Ops_l398_23_2);
  assign when_Fp16Ops_l398_7 = _zz_when_Fp16Ops_l398_23[10];
  assign _zz_when_Fp16Ops_l404_47 = (_zz__zz_when_Fp16Ops_l404_47 + _zz__zz_when_Fp16Ops_l404_47_2);
  always @(*) begin
    if(when_Fp16Ops_l398_7) begin
      _zz_when_Fp16Ops_l78_37 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l78_37 = _zz_when_Fp16Ops_l398_23[9 : 0];
    end
  end

  assign when_Fp16Ops_l404_7 = (7'h1f <= _zz_when_Fp16Ops_l404_47);
  assign when_Fp16Ops_l407_7 = (_zz_when_Fp16Ops_l404_47 == 7'h0);
  assign _zz_when_Fp16Ops_l78_38 = (((_zz_when_Fp16Ops_l78_35[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l78_35[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l78_35[15],15'h0} : _zz_when_Fp16Ops_l78_35);
  assign _zz_when_Fp16Ops_l78_39 = (((scale_regs_7[14 : 10] == 5'h0) && (scale_regs_7[9 : 0] != 10'h0)) ? {scale_regs_7[15],15'h0} : scale_regs_7);
  assign _zz_dequant_fp16_7_1 = (_zz_when_Fp16Ops_l78_38[15] ^ _zz_when_Fp16Ops_l78_39[15]);
  assign _zz_when_Fp16Ops_l80_28 = (_zz_when_Fp16Ops_l78_38[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_29 = (_zz_when_Fp16Ops_l78_39[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_30 = ((_zz_when_Fp16Ops_l78_38[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_38[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l80_31 = ((_zz_when_Fp16Ops_l78_39[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_39[9 : 0] == 10'h0));
  assign when_Fp16Ops_l78_7 = (((_zz_when_Fp16Ops_l78_38[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_38[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l78_39[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_39[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l78_7) begin
      _zz_dequant_fp16_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l80_7) begin
        _zz_dequant_fp16_7 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l82_7) begin
          _zz_dequant_fp16_7 = {{_zz_dequant_fp16_7_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l84_7) begin
            _zz_dequant_fp16_7 = {_zz_dequant_fp16_7_1,15'h0};
          end else begin
            if(when_Fp16Ops_l130_7) begin
              _zz_dequant_fp16_7 = {{_zz_dequant_fp16_7_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l132_7) begin
                _zz_dequant_fp16_7 = {_zz_dequant_fp16_7_1,15'h0};
              end else begin
                _zz_dequant_fp16_7 = {{_zz_dequant_fp16_7_1,_zz__zz_dequant_fp16_7},_zz_dequant_fp16_7_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l110_7 = ({1'b1,_zz_when_Fp16Ops_l78_38[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l78_39[9 : 0]});
  assign when_Fp16Ops_l110_7 = _zz_when_Fp16Ops_l110_7[21];
  always @(*) begin
    if(when_Fp16Ops_l110_7) begin
      _zz_when_Fp16Ops_l123_21 = _zz_when_Fp16Ops_l110_7[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l123_21 = _zz_when_Fp16Ops_l110_7[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l110_7) begin
      _zz_when_Fp16Ops_l123_22 = _zz_when_Fp16Ops_l110_7[10];
    end else begin
      _zz_when_Fp16Ops_l123_22 = _zz_when_Fp16Ops_l110_7[9];
    end
  end

  assign _zz_when_Fp16Ops_l123_23 = (_zz__zz_when_Fp16Ops_l123_23 + _zz__zz_when_Fp16Ops_l123_23_1);
  assign when_Fp16Ops_l123_7 = _zz_when_Fp16Ops_l123_23[10];
  assign _zz_when_Fp16Ops_l130_7 = ($signed(_zz__zz_when_Fp16Ops_l130_7_1) + $signed(_zz__zz_when_Fp16Ops_l130_7_13));
  always @(*) begin
    if(when_Fp16Ops_l123_7) begin
      _zz_dequant_fp16_7_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_7_2 = _zz_when_Fp16Ops_l123_23[9 : 0];
    end
  end

  assign when_Fp16Ops_l130_7 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l130_7));
  assign when_Fp16Ops_l132_7 = ($signed(_zz_when_Fp16Ops_l130_7) <= $signed(8'h0));
  assign when_Fp16Ops_l80_7 = ((_zz_when_Fp16Ops_l80_30 && _zz_when_Fp16Ops_l80_29) || (_zz_when_Fp16Ops_l80_28 && _zz_when_Fp16Ops_l80_31));
  assign when_Fp16Ops_l82_7 = (_zz_when_Fp16Ops_l80_30 || _zz_when_Fp16Ops_l80_31);
  assign when_Fp16Ops_l84_7 = (_zz_when_Fp16Ops_l80_28 || _zz_when_Fp16Ops_l80_29);
  assign dequant_fp16_7 = _zz_dequant_fp16_7;
  assign when_MacArrayV2_l190 = (! io_accum);
  assign when_MacArrayV2_l209 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_0 = io_weights[15 : 0];
  assign when_MacArrayV2_l211 = (! activeBuf);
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
  assign when_MacArrayV2_l218 = (! activeBuf);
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
  assign when_MacArrayV2_l209_1 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_1 = io_weights[31 : 16];
  assign when_MacArrayV2_l211_1 = (! activeBuf);
  assign _zz_pe_weight_int_0_1 = {{4{_zz__zz_pe_weight_int_0_1[3]}}, _zz__zz_pe_weight_int_0_1};
  assign when_MacArrayV2_l218_1 = (! activeBuf);
  assign when_MacArrayV2_l209_2 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_2 = io_weights[47 : 32];
  assign when_MacArrayV2_l211_2 = (! activeBuf);
  assign _zz_pe_weight_int_0_2 = {{4{_zz__zz_pe_weight_int_0_2[3]}}, _zz__zz_pe_weight_int_0_2};
  assign when_MacArrayV2_l218_2 = (! activeBuf);
  assign when_MacArrayV2_l209_3 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_3 = io_weights[63 : 48];
  assign when_MacArrayV2_l211_3 = (! activeBuf);
  assign _zz_pe_weight_int_0_3 = {{4{_zz__zz_pe_weight_int_0_3[3]}}, _zz__zz_pe_weight_int_0_3};
  assign when_MacArrayV2_l218_3 = (! activeBuf);
  assign when_MacArrayV2_l209_4 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_4 = io_weights[79 : 64];
  assign when_MacArrayV2_l211_4 = (! activeBuf);
  assign _zz_pe_weight_int_0_4 = {{4{_zz__zz_pe_weight_int_0_4[3]}}, _zz__zz_pe_weight_int_0_4};
  assign when_MacArrayV2_l218_4 = (! activeBuf);
  assign when_MacArrayV2_l209_5 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_5 = io_weights[95 : 80];
  assign when_MacArrayV2_l211_5 = (! activeBuf);
  assign _zz_pe_weight_int_0_5 = {{4{_zz__zz_pe_weight_int_0_5[3]}}, _zz__zz_pe_weight_int_0_5};
  assign when_MacArrayV2_l218_5 = (! activeBuf);
  assign when_MacArrayV2_l209_6 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_6 = io_weights[111 : 96];
  assign when_MacArrayV2_l211_6 = (! activeBuf);
  assign _zz_pe_weight_int_0_6 = {{4{_zz__zz_pe_weight_int_0_6[3]}}, _zz__zz_pe_weight_int_0_6};
  assign when_MacArrayV2_l218_6 = (! activeBuf);
  assign when_MacArrayV2_l209_7 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_7 = io_weights[127 : 112];
  assign when_MacArrayV2_l211_7 = (! activeBuf);
  assign _zz_pe_weight_int_0_7 = {{4{_zz__zz_pe_weight_int_0_7[3]}}, _zz__zz_pe_weight_int_0_7};
  assign when_MacArrayV2_l218_7 = (! activeBuf);
  assign when_MacArrayV2_l226 = (rowCnt == 3'b111);
  assign when_MacArrayV2_l240 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l78_40 = (activeBuf ? _zz__zz_when_Fp16Ops_l78_40 : _zz__zz_when_Fp16Ops_l78_40_1);
  assign _zz_when_Fp16Ops_l78_41 = (((_zz_when_Fp16Ops_l78_40[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l78_40[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l78_40[15],15'h0} : _zz_when_Fp16Ops_l78_40);
  assign _zz_when_Fp16Ops_l78_42 = (((act_fp16[14 : 10] == 5'h0) && (act_fp16[9 : 0] != 10'h0)) ? {act_fp16[15],15'h0} : act_fp16);
  assign _zz_when_Fp16Ops_l188_1 = (_zz_when_Fp16Ops_l78_41[15] ^ _zz_when_Fp16Ops_l78_42[15]);
  assign _zz_when_Fp16Ops_l80_32 = (_zz_when_Fp16Ops_l78_41[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_33 = (_zz_when_Fp16Ops_l78_42[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_34 = ((_zz_when_Fp16Ops_l78_41[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_41[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l80_35 = ((_zz_when_Fp16Ops_l78_42[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_42[9 : 0] == 10'h0));
  assign when_Fp16Ops_l78_8 = (((_zz_when_Fp16Ops_l78_41[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_41[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l78_42[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_42[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l78_8) begin
      _zz_when_Fp16Ops_l188 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l80_8) begin
        _zz_when_Fp16Ops_l188 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l82_8) begin
          _zz_when_Fp16Ops_l188 = {{_zz_when_Fp16Ops_l188_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l84_8) begin
            _zz_when_Fp16Ops_l188 = {_zz_when_Fp16Ops_l188_1,15'h0};
          end else begin
            if(when_Fp16Ops_l130_8) begin
              _zz_when_Fp16Ops_l188 = {{_zz_when_Fp16Ops_l188_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l132_8) begin
                _zz_when_Fp16Ops_l188 = {_zz_when_Fp16Ops_l188_1,15'h0};
              end else begin
                _zz_when_Fp16Ops_l188 = {{_zz_when_Fp16Ops_l188_1,_zz__zz_when_Fp16Ops_l188},_zz_when_Fp16Ops_l188_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l110_8 = ({1'b1,_zz_when_Fp16Ops_l78_41[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l78_42[9 : 0]});
  assign when_Fp16Ops_l110_8 = _zz_when_Fp16Ops_l110_8[21];
  always @(*) begin
    if(when_Fp16Ops_l110_8) begin
      _zz_when_Fp16Ops_l123_24 = _zz_when_Fp16Ops_l110_8[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l123_24 = _zz_when_Fp16Ops_l110_8[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l110_8) begin
      _zz_when_Fp16Ops_l123_25 = _zz_when_Fp16Ops_l110_8[10];
    end else begin
      _zz_when_Fp16Ops_l123_25 = _zz_when_Fp16Ops_l110_8[9];
    end
  end

  assign _zz_when_Fp16Ops_l123_26 = (_zz__zz_when_Fp16Ops_l123_26 + _zz__zz_when_Fp16Ops_l123_26_1);
  assign when_Fp16Ops_l123_8 = _zz_when_Fp16Ops_l123_26[10];
  assign _zz_when_Fp16Ops_l130_8 = ($signed(_zz__zz_when_Fp16Ops_l130_8_1) + $signed(_zz__zz_when_Fp16Ops_l130_8_13));
  always @(*) begin
    if(when_Fp16Ops_l123_8) begin
      _zz_when_Fp16Ops_l188_2 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l188_2 = _zz_when_Fp16Ops_l123_26[9 : 0];
    end
  end

  assign when_Fp16Ops_l130_8 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l130_8));
  assign when_Fp16Ops_l132_8 = ($signed(_zz_when_Fp16Ops_l130_8) <= $signed(8'h0));
  assign when_Fp16Ops_l80_8 = ((_zz_when_Fp16Ops_l80_34 && _zz_when_Fp16Ops_l80_33) || (_zz_when_Fp16Ops_l80_32 && _zz_when_Fp16Ops_l80_35));
  assign when_Fp16Ops_l82_8 = (_zz_when_Fp16Ops_l80_34 || _zz_when_Fp16Ops_l80_35);
  assign when_Fp16Ops_l84_8 = (_zz_when_Fp16Ops_l80_32 || _zz_when_Fp16Ops_l80_33);
  assign _zz_when_Fp16Ops_l186 = (((accum_fp_0[14 : 10] == 5'h0) && (accum_fp_0[9 : 0] != 10'h0)) ? {accum_fp_0[15],15'h0} : accum_fp_0);
  assign _zz_when_Fp16Ops_l188_3 = (((_zz_when_Fp16Ops_l188[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l188[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l188[15],15'h0} : _zz_when_Fp16Ops_l188);
  assign _zz_when_Fp16Ops_l175 = _zz_when_Fp16Ops_l186[15];
  assign _zz_when_Fp16Ops_l175_1 = _zz_when_Fp16Ops_l188_3[15];
  assign _zz_when_Fp16Ops_l215 = _zz_when_Fp16Ops_l186[14 : 10];
  assign _zz_when_Fp16Ops_l215_1 = _zz_when_Fp16Ops_l188_3[14 : 10];
  assign when_Fp16Ops_l186 = (_zz_when_Fp16Ops_l186[14 : 0] == 15'h0);
  assign when_Fp16Ops_l188 = (_zz_when_Fp16Ops_l188_3[14 : 0] == 15'h0);
  assign when_Fp16Ops_l180 = ((_zz_when_Fp16Ops_l186[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186[9 : 0] == 10'h0));
  assign when_Fp16Ops_l182 = ((_zz_when_Fp16Ops_l188_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l172 = (((_zz_when_Fp16Ops_l186[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l188_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_3[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l172) begin
      _zz_accum_fp_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l174) begin
        if(when_Fp16Ops_l175) begin
          _zz_accum_fp_0 = 16'h7e00;
        end else begin
          _zz_accum_fp_0 = _zz_when_Fp16Ops_l186;
        end
      end else begin
        if(when_Fp16Ops_l180) begin
          _zz_accum_fp_0 = _zz_when_Fp16Ops_l186;
        end else begin
          if(when_Fp16Ops_l182) begin
            _zz_accum_fp_0 = _zz_when_Fp16Ops_l188_3;
          end else begin
            if(when_Fp16Ops_l184) begin
              _zz_accum_fp_0 = 16'h0;
            end else begin
              if(when_Fp16Ops_l186) begin
                _zz_accum_fp_0 = _zz_when_Fp16Ops_l188_3;
              end else begin
                if(when_Fp16Ops_l188) begin
                  _zz_accum_fp_0 = _zz_when_Fp16Ops_l186;
                end else begin
                  if(when_Fp16Ops_l234) begin
                    _zz_accum_fp_0 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l306) begin
                      _zz_accum_fp_0 = {{_zz_when_Fp16Ops_l226_3,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l308) begin
                        _zz_accum_fp_0 = {_zz_when_Fp16Ops_l226_3,15'h0};
                      end else begin
                        _zz_accum_fp_0 = {{_zz_when_Fp16Ops_l226_3,_zz__zz_accum_fp_0},_zz_accum_fp_0_1};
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

  assign when_Fp16Ops_l175 = (_zz_when_Fp16Ops_l175 != _zz_when_Fp16Ops_l175_1);
  assign _zz_when_Fp16Ops_l226 = {1'b1,_zz_when_Fp16Ops_l186[9 : 0]};
  assign _zz_when_Fp16Ops_l226_1 = {1'b1,_zz_when_Fp16Ops_l188_3[9 : 0]};
  assign _zz_when_Fp16Ops_l226_2 = ((_zz_when_Fp16Ops_l215 < _zz_when_Fp16Ops_l215_1) || ((_zz_when_Fp16Ops_l215_1 == _zz_when_Fp16Ops_l215) && (_zz_when_Fp16Ops_l226 < _zz_when_Fp16Ops_l226_1)));
  assign _zz_when_Fp16Ops_l226_3 = (_zz_when_Fp16Ops_l226_2 ? _zz_when_Fp16Ops_l175_1 : _zz_when_Fp16Ops_l175);
  assign _zz_when_Fp16Ops_l215_2 = (_zz_when_Fp16Ops_l226_2 ? _zz_when_Fp16Ops_l215_1 : _zz_when_Fp16Ops_l215);
  assign _zz_when_Fp16Ops_l215_3 = (_zz_when_Fp16Ops_l215_2 - (_zz_when_Fp16Ops_l226_2 ? _zz_when_Fp16Ops_l215 : _zz_when_Fp16Ops_l215_1));
  assign _zz_when_Fp16Ops_l234 = {(_zz_when_Fp16Ops_l226_2 ? _zz_when_Fp16Ops_l226_1 : _zz_when_Fp16Ops_l226),2'b00};
  assign when_Fp16Ops_l215 = (5'h0d <= _zz_when_Fp16Ops_l215_3);
  always @(*) begin
    if(when_Fp16Ops_l215) begin
      _zz_when_Fp16Ops_l234_1 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l234_1 = ({(_zz_when_Fp16Ops_l226_2 ? _zz_when_Fp16Ops_l226 : _zz_when_Fp16Ops_l226_1),2'b00} >>> _zz_when_Fp16Ops_l215_3);
    end
  end

  assign when_Fp16Ops_l226 = (_zz_when_Fp16Ops_l226_3 != (_zz_when_Fp16Ops_l226_2 ? _zz_when_Fp16Ops_l175 : _zz_when_Fp16Ops_l175_1));
  always @(*) begin
    if(when_Fp16Ops_l226) begin
      _zz_when_Fp16Ops_l234_2 = (_zz__zz_when_Fp16Ops_l234_2 - _zz__zz_when_Fp16Ops_l234_2_1);
    end else begin
      _zz_when_Fp16Ops_l234_2 = (_zz__zz_when_Fp16Ops_l234_2_2 + _zz__zz_when_Fp16Ops_l234_2_3);
    end
  end

  assign when_Fp16Ops_l234 = (_zz_when_Fp16Ops_l234_2 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l274 = 4'b0000;
    if(when_Fp16Ops_l246) begin
      switch_Fp16Ops_l274 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l247) begin
        switch_Fp16Ops_l274 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l248) begin
          switch_Fp16Ops_l274 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l249) begin
            switch_Fp16Ops_l274 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l250) begin
              switch_Fp16Ops_l274 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l251) begin
                switch_Fp16Ops_l274 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l252) begin
                  switch_Fp16Ops_l274 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l253) begin
                    switch_Fp16Ops_l274 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l254) begin
                      switch_Fp16Ops_l274 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l255) begin
                        switch_Fp16Ops_l274 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l256) begin
                          switch_Fp16Ops_l274 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l257) begin
                            switch_Fp16Ops_l274 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l258) begin
                              switch_Fp16Ops_l274 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l274 = 4'b0000;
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
      end
    end
  end

  assign when_Fp16Ops_l246 = _zz_when_Fp16Ops_l234_2[13];
  assign when_Fp16Ops_l247 = _zz_when_Fp16Ops_l234_2[12];
  assign when_Fp16Ops_l248 = _zz_when_Fp16Ops_l234_2[11];
  assign when_Fp16Ops_l249 = _zz_when_Fp16Ops_l234_2[10];
  assign when_Fp16Ops_l250 = _zz_when_Fp16Ops_l234_2[9];
  assign when_Fp16Ops_l251 = _zz_when_Fp16Ops_l234_2[8];
  assign when_Fp16Ops_l252 = _zz_when_Fp16Ops_l234_2[7];
  assign when_Fp16Ops_l253 = _zz_when_Fp16Ops_l234_2[6];
  assign when_Fp16Ops_l254 = _zz_when_Fp16Ops_l234_2[5];
  assign when_Fp16Ops_l255 = _zz_when_Fp16Ops_l234_2[4];
  assign when_Fp16Ops_l256 = _zz_when_Fp16Ops_l234_2[3];
  assign when_Fp16Ops_l257 = _zz_when_Fp16Ops_l234_2[2];
  assign when_Fp16Ops_l258 = _zz_when_Fp16Ops_l234_2[1];
  always @(*) begin
    case(switch_Fp16Ops_l274)
      4'b1101 : begin
        _zz_when_Fp16Ops_l300 = (_zz_when_Fp16Ops_l234_2 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l300 = _zz_when_Fp16Ops_l234_2;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l300 = (_zz_when_Fp16Ops_l234_2 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l300 = (_zz_when_Fp16Ops_l234_2 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l300 = (_zz_when_Fp16Ops_l234_2 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l300 = (_zz_when_Fp16Ops_l234_2 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l300 = (_zz_when_Fp16Ops_l234_2 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l300 = (_zz_when_Fp16Ops_l234_2 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l300 = (_zz_when_Fp16Ops_l234_2 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l300 = (_zz_when_Fp16Ops_l234_2 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l300 = (_zz_when_Fp16Ops_l234_2 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l300 = (_zz_when_Fp16Ops_l234_2 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l300 = (_zz_when_Fp16Ops_l234_2 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l300 = (_zz_when_Fp16Ops_l234_2 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l300_1 = (_zz__zz_when_Fp16Ops_l300_1 + _zz__zz_when_Fp16Ops_l300_1_2);
  assign when_Fp16Ops_l300 = _zz_when_Fp16Ops_l300_1[10];
  assign _zz_when_Fp16Ops_l306 = ($signed(_zz__zz_when_Fp16Ops_l306) + $signed(_zz__zz_when_Fp16Ops_l306_6));
  always @(*) begin
    if(when_Fp16Ops_l300) begin
      _zz_accum_fp_0_1 = 10'h0;
    end else begin
      _zz_accum_fp_0_1 = _zz_when_Fp16Ops_l300_1[9 : 0];
    end
  end

  assign when_Fp16Ops_l306 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l306));
  assign when_Fp16Ops_l308 = ($signed(_zz_when_Fp16Ops_l306) <= $signed(8'h0));
  assign when_Fp16Ops_l174 = (when_Fp16Ops_l180 && when_Fp16Ops_l182);
  assign when_Fp16Ops_l184 = (when_Fp16Ops_l186 && when_Fp16Ops_l188);
  assign when_MacArrayV2_l240_1 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l78_43 = (activeBuf ? _zz__zz_when_Fp16Ops_l78_43 : _zz__zz_when_Fp16Ops_l78_43_1);
  assign _zz_when_Fp16Ops_l78_44 = (((_zz_when_Fp16Ops_l78_43[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l78_43[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l78_43[15],15'h0} : _zz_when_Fp16Ops_l78_43);
  assign _zz_when_Fp16Ops_l78_45 = (((act_fp16[14 : 10] == 5'h0) && (act_fp16[9 : 0] != 10'h0)) ? {act_fp16[15],15'h0} : act_fp16);
  assign _zz_when_Fp16Ops_l188_5 = (_zz_when_Fp16Ops_l78_44[15] ^ _zz_when_Fp16Ops_l78_45[15]);
  assign _zz_when_Fp16Ops_l80_36 = (_zz_when_Fp16Ops_l78_44[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_37 = (_zz_when_Fp16Ops_l78_45[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_38 = ((_zz_when_Fp16Ops_l78_44[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_44[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l80_39 = ((_zz_when_Fp16Ops_l78_45[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_45[9 : 0] == 10'h0));
  assign when_Fp16Ops_l78_9 = (((_zz_when_Fp16Ops_l78_44[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_44[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l78_45[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_45[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l78_9) begin
      _zz_when_Fp16Ops_l188_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l80_9) begin
        _zz_when_Fp16Ops_l188_4 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l82_9) begin
          _zz_when_Fp16Ops_l188_4 = {{_zz_when_Fp16Ops_l188_5,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l84_9) begin
            _zz_when_Fp16Ops_l188_4 = {_zz_when_Fp16Ops_l188_5,15'h0};
          end else begin
            if(when_Fp16Ops_l130_9) begin
              _zz_when_Fp16Ops_l188_4 = {{_zz_when_Fp16Ops_l188_5,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l132_9) begin
                _zz_when_Fp16Ops_l188_4 = {_zz_when_Fp16Ops_l188_5,15'h0};
              end else begin
                _zz_when_Fp16Ops_l188_4 = {{_zz_when_Fp16Ops_l188_5,_zz__zz_when_Fp16Ops_l188_4},_zz_when_Fp16Ops_l188_6};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l110_9 = ({1'b1,_zz_when_Fp16Ops_l78_44[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l78_45[9 : 0]});
  assign when_Fp16Ops_l110_9 = _zz_when_Fp16Ops_l110_9[21];
  always @(*) begin
    if(when_Fp16Ops_l110_9) begin
      _zz_when_Fp16Ops_l123_27 = _zz_when_Fp16Ops_l110_9[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l123_27 = _zz_when_Fp16Ops_l110_9[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l110_9) begin
      _zz_when_Fp16Ops_l123_28 = _zz_when_Fp16Ops_l110_9[10];
    end else begin
      _zz_when_Fp16Ops_l123_28 = _zz_when_Fp16Ops_l110_9[9];
    end
  end

  assign _zz_when_Fp16Ops_l123_29 = (_zz__zz_when_Fp16Ops_l123_29 + _zz__zz_when_Fp16Ops_l123_29_1);
  assign when_Fp16Ops_l123_9 = _zz_when_Fp16Ops_l123_29[10];
  assign _zz_when_Fp16Ops_l130_9 = ($signed(_zz__zz_when_Fp16Ops_l130_9_1) + $signed(_zz__zz_when_Fp16Ops_l130_9_13));
  always @(*) begin
    if(when_Fp16Ops_l123_9) begin
      _zz_when_Fp16Ops_l188_6 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l188_6 = _zz_when_Fp16Ops_l123_29[9 : 0];
    end
  end

  assign when_Fp16Ops_l130_9 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l130_9));
  assign when_Fp16Ops_l132_9 = ($signed(_zz_when_Fp16Ops_l130_9) <= $signed(8'h0));
  assign when_Fp16Ops_l80_9 = ((_zz_when_Fp16Ops_l80_38 && _zz_when_Fp16Ops_l80_37) || (_zz_when_Fp16Ops_l80_36 && _zz_when_Fp16Ops_l80_39));
  assign when_Fp16Ops_l82_9 = (_zz_when_Fp16Ops_l80_38 || _zz_when_Fp16Ops_l80_39);
  assign when_Fp16Ops_l84_9 = (_zz_when_Fp16Ops_l80_36 || _zz_when_Fp16Ops_l80_37);
  assign _zz_when_Fp16Ops_l186_1 = (((accum_fp_1[14 : 10] == 5'h0) && (accum_fp_1[9 : 0] != 10'h0)) ? {accum_fp_1[15],15'h0} : accum_fp_1);
  assign _zz_when_Fp16Ops_l188_7 = (((_zz_when_Fp16Ops_l188_4[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l188_4[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l188_4[15],15'h0} : _zz_when_Fp16Ops_l188_4);
  assign _zz_when_Fp16Ops_l175_2 = _zz_when_Fp16Ops_l186_1[15];
  assign _zz_when_Fp16Ops_l175_3 = _zz_when_Fp16Ops_l188_7[15];
  assign _zz_when_Fp16Ops_l215_4 = _zz_when_Fp16Ops_l186_1[14 : 10];
  assign _zz_when_Fp16Ops_l215_5 = _zz_when_Fp16Ops_l188_7[14 : 10];
  assign when_Fp16Ops_l186_1 = (_zz_when_Fp16Ops_l186_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l188_1 = (_zz_when_Fp16Ops_l188_7[14 : 0] == 15'h0);
  assign when_Fp16Ops_l180_1 = ((_zz_when_Fp16Ops_l186_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l182_1 = ((_zz_when_Fp16Ops_l188_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l172_1 = (((_zz_when_Fp16Ops_l186_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_1[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l188_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_7[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l172_1) begin
      _zz_accum_fp_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l174_1) begin
        if(when_Fp16Ops_l175_1) begin
          _zz_accum_fp_1 = 16'h7e00;
        end else begin
          _zz_accum_fp_1 = _zz_when_Fp16Ops_l186_1;
        end
      end else begin
        if(when_Fp16Ops_l180_1) begin
          _zz_accum_fp_1 = _zz_when_Fp16Ops_l186_1;
        end else begin
          if(when_Fp16Ops_l182_1) begin
            _zz_accum_fp_1 = _zz_when_Fp16Ops_l188_7;
          end else begin
            if(when_Fp16Ops_l184_1) begin
              _zz_accum_fp_1 = 16'h0;
            end else begin
              if(when_Fp16Ops_l186_1) begin
                _zz_accum_fp_1 = _zz_when_Fp16Ops_l188_7;
              end else begin
                if(when_Fp16Ops_l188_1) begin
                  _zz_accum_fp_1 = _zz_when_Fp16Ops_l186_1;
                end else begin
                  if(when_Fp16Ops_l234_1) begin
                    _zz_accum_fp_1 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l306_1) begin
                      _zz_accum_fp_1 = {{_zz_when_Fp16Ops_l226_7,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l308_1) begin
                        _zz_accum_fp_1 = {_zz_when_Fp16Ops_l226_7,15'h0};
                      end else begin
                        _zz_accum_fp_1 = {{_zz_when_Fp16Ops_l226_7,_zz__zz_accum_fp_1},_zz_accum_fp_1_1};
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

  assign when_Fp16Ops_l175_1 = (_zz_when_Fp16Ops_l175_2 != _zz_when_Fp16Ops_l175_3);
  assign _zz_when_Fp16Ops_l226_4 = {1'b1,_zz_when_Fp16Ops_l186_1[9 : 0]};
  assign _zz_when_Fp16Ops_l226_5 = {1'b1,_zz_when_Fp16Ops_l188_7[9 : 0]};
  assign _zz_when_Fp16Ops_l226_6 = ((_zz_when_Fp16Ops_l215_4 < _zz_when_Fp16Ops_l215_5) || ((_zz_when_Fp16Ops_l215_5 == _zz_when_Fp16Ops_l215_4) && (_zz_when_Fp16Ops_l226_4 < _zz_when_Fp16Ops_l226_5)));
  assign _zz_when_Fp16Ops_l226_7 = (_zz_when_Fp16Ops_l226_6 ? _zz_when_Fp16Ops_l175_3 : _zz_when_Fp16Ops_l175_2);
  assign _zz_when_Fp16Ops_l215_6 = (_zz_when_Fp16Ops_l226_6 ? _zz_when_Fp16Ops_l215_5 : _zz_when_Fp16Ops_l215_4);
  assign _zz_when_Fp16Ops_l215_7 = (_zz_when_Fp16Ops_l215_6 - (_zz_when_Fp16Ops_l226_6 ? _zz_when_Fp16Ops_l215_4 : _zz_when_Fp16Ops_l215_5));
  assign _zz_when_Fp16Ops_l234_3 = {(_zz_when_Fp16Ops_l226_6 ? _zz_when_Fp16Ops_l226_5 : _zz_when_Fp16Ops_l226_4),2'b00};
  assign when_Fp16Ops_l215_1 = (5'h0d <= _zz_when_Fp16Ops_l215_7);
  always @(*) begin
    if(when_Fp16Ops_l215_1) begin
      _zz_when_Fp16Ops_l234_4 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l234_4 = ({(_zz_when_Fp16Ops_l226_6 ? _zz_when_Fp16Ops_l226_4 : _zz_when_Fp16Ops_l226_5),2'b00} >>> _zz_when_Fp16Ops_l215_7);
    end
  end

  assign when_Fp16Ops_l226_1 = (_zz_when_Fp16Ops_l226_7 != (_zz_when_Fp16Ops_l226_6 ? _zz_when_Fp16Ops_l175_2 : _zz_when_Fp16Ops_l175_3));
  always @(*) begin
    if(when_Fp16Ops_l226_1) begin
      _zz_when_Fp16Ops_l234_5 = (_zz__zz_when_Fp16Ops_l234_5 - _zz__zz_when_Fp16Ops_l234_5_1);
    end else begin
      _zz_when_Fp16Ops_l234_5 = (_zz__zz_when_Fp16Ops_l234_5_2 + _zz__zz_when_Fp16Ops_l234_5_3);
    end
  end

  assign when_Fp16Ops_l234_1 = (_zz_when_Fp16Ops_l234_5 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l274_1 = 4'b0000;
    if(when_Fp16Ops_l246_1) begin
      switch_Fp16Ops_l274_1 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l247_1) begin
        switch_Fp16Ops_l274_1 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l248_1) begin
          switch_Fp16Ops_l274_1 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l249_1) begin
            switch_Fp16Ops_l274_1 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l250_1) begin
              switch_Fp16Ops_l274_1 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l251_1) begin
                switch_Fp16Ops_l274_1 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l252_1) begin
                  switch_Fp16Ops_l274_1 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l253_1) begin
                    switch_Fp16Ops_l274_1 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l254_1) begin
                      switch_Fp16Ops_l274_1 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l255_1) begin
                        switch_Fp16Ops_l274_1 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l256_1) begin
                          switch_Fp16Ops_l274_1 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l257_1) begin
                            switch_Fp16Ops_l274_1 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l258_1) begin
                              switch_Fp16Ops_l274_1 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l274_1 = 4'b0000;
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
      end
    end
  end

  assign when_Fp16Ops_l246_1 = _zz_when_Fp16Ops_l234_5[13];
  assign when_Fp16Ops_l247_1 = _zz_when_Fp16Ops_l234_5[12];
  assign when_Fp16Ops_l248_1 = _zz_when_Fp16Ops_l234_5[11];
  assign when_Fp16Ops_l249_1 = _zz_when_Fp16Ops_l234_5[10];
  assign when_Fp16Ops_l250_1 = _zz_when_Fp16Ops_l234_5[9];
  assign when_Fp16Ops_l251_1 = _zz_when_Fp16Ops_l234_5[8];
  assign when_Fp16Ops_l252_1 = _zz_when_Fp16Ops_l234_5[7];
  assign when_Fp16Ops_l253_1 = _zz_when_Fp16Ops_l234_5[6];
  assign when_Fp16Ops_l254_1 = _zz_when_Fp16Ops_l234_5[5];
  assign when_Fp16Ops_l255_1 = _zz_when_Fp16Ops_l234_5[4];
  assign when_Fp16Ops_l256_1 = _zz_when_Fp16Ops_l234_5[3];
  assign when_Fp16Ops_l257_1 = _zz_when_Fp16Ops_l234_5[2];
  assign when_Fp16Ops_l258_1 = _zz_when_Fp16Ops_l234_5[1];
  always @(*) begin
    case(switch_Fp16Ops_l274_1)
      4'b1101 : begin
        _zz_when_Fp16Ops_l300_2 = (_zz_when_Fp16Ops_l234_5 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l300_2 = _zz_when_Fp16Ops_l234_5;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l300_2 = (_zz_when_Fp16Ops_l234_5 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l300_2 = (_zz_when_Fp16Ops_l234_5 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l300_2 = (_zz_when_Fp16Ops_l234_5 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l300_2 = (_zz_when_Fp16Ops_l234_5 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l300_2 = (_zz_when_Fp16Ops_l234_5 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l300_2 = (_zz_when_Fp16Ops_l234_5 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l300_2 = (_zz_when_Fp16Ops_l234_5 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l300_2 = (_zz_when_Fp16Ops_l234_5 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l300_2 = (_zz_when_Fp16Ops_l234_5 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l300_2 = (_zz_when_Fp16Ops_l234_5 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l300_2 = (_zz_when_Fp16Ops_l234_5 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l300_2 = (_zz_when_Fp16Ops_l234_5 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l300_3 = (_zz__zz_when_Fp16Ops_l300_3 + _zz__zz_when_Fp16Ops_l300_3_2);
  assign when_Fp16Ops_l300_1 = _zz_when_Fp16Ops_l300_3[10];
  assign _zz_when_Fp16Ops_l306_1 = ($signed(_zz__zz_when_Fp16Ops_l306_1_1) + $signed(_zz__zz_when_Fp16Ops_l306_1_7));
  always @(*) begin
    if(when_Fp16Ops_l300_1) begin
      _zz_accum_fp_1_1 = 10'h0;
    end else begin
      _zz_accum_fp_1_1 = _zz_when_Fp16Ops_l300_3[9 : 0];
    end
  end

  assign when_Fp16Ops_l306_1 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l306_1));
  assign when_Fp16Ops_l308_1 = ($signed(_zz_when_Fp16Ops_l306_1) <= $signed(8'h0));
  assign when_Fp16Ops_l174_1 = (when_Fp16Ops_l180_1 && when_Fp16Ops_l182_1);
  assign when_Fp16Ops_l184_1 = (when_Fp16Ops_l186_1 && when_Fp16Ops_l188_1);
  assign when_MacArrayV2_l240_2 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l78_46 = (activeBuf ? _zz__zz_when_Fp16Ops_l78_46 : _zz__zz_when_Fp16Ops_l78_46_1);
  assign _zz_when_Fp16Ops_l78_47 = (((_zz_when_Fp16Ops_l78_46[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l78_46[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l78_46[15],15'h0} : _zz_when_Fp16Ops_l78_46);
  assign _zz_when_Fp16Ops_l78_48 = (((act_fp16[14 : 10] == 5'h0) && (act_fp16[9 : 0] != 10'h0)) ? {act_fp16[15],15'h0} : act_fp16);
  assign _zz_when_Fp16Ops_l188_9 = (_zz_when_Fp16Ops_l78_47[15] ^ _zz_when_Fp16Ops_l78_48[15]);
  assign _zz_when_Fp16Ops_l80_40 = (_zz_when_Fp16Ops_l78_47[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_41 = (_zz_when_Fp16Ops_l78_48[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_42 = ((_zz_when_Fp16Ops_l78_47[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_47[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l80_43 = ((_zz_when_Fp16Ops_l78_48[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_48[9 : 0] == 10'h0));
  assign when_Fp16Ops_l78_10 = (((_zz_when_Fp16Ops_l78_47[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_47[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l78_48[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_48[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l78_10) begin
      _zz_when_Fp16Ops_l188_8 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l80_10) begin
        _zz_when_Fp16Ops_l188_8 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l82_10) begin
          _zz_when_Fp16Ops_l188_8 = {{_zz_when_Fp16Ops_l188_9,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l84_10) begin
            _zz_when_Fp16Ops_l188_8 = {_zz_when_Fp16Ops_l188_9,15'h0};
          end else begin
            if(when_Fp16Ops_l130_10) begin
              _zz_when_Fp16Ops_l188_8 = {{_zz_when_Fp16Ops_l188_9,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l132_10) begin
                _zz_when_Fp16Ops_l188_8 = {_zz_when_Fp16Ops_l188_9,15'h0};
              end else begin
                _zz_when_Fp16Ops_l188_8 = {{_zz_when_Fp16Ops_l188_9,_zz__zz_when_Fp16Ops_l188_8},_zz_when_Fp16Ops_l188_10};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l110_10 = ({1'b1,_zz_when_Fp16Ops_l78_47[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l78_48[9 : 0]});
  assign when_Fp16Ops_l110_10 = _zz_when_Fp16Ops_l110_10[21];
  always @(*) begin
    if(when_Fp16Ops_l110_10) begin
      _zz_when_Fp16Ops_l123_30 = _zz_when_Fp16Ops_l110_10[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l123_30 = _zz_when_Fp16Ops_l110_10[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l110_10) begin
      _zz_when_Fp16Ops_l123_31 = _zz_when_Fp16Ops_l110_10[10];
    end else begin
      _zz_when_Fp16Ops_l123_31 = _zz_when_Fp16Ops_l110_10[9];
    end
  end

  assign _zz_when_Fp16Ops_l123_32 = (_zz__zz_when_Fp16Ops_l123_32 + _zz__zz_when_Fp16Ops_l123_32_1);
  assign when_Fp16Ops_l123_10 = _zz_when_Fp16Ops_l123_32[10];
  assign _zz_when_Fp16Ops_l130_10 = ($signed(_zz__zz_when_Fp16Ops_l130_10_1) + $signed(_zz__zz_when_Fp16Ops_l130_10_13));
  always @(*) begin
    if(when_Fp16Ops_l123_10) begin
      _zz_when_Fp16Ops_l188_10 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l188_10 = _zz_when_Fp16Ops_l123_32[9 : 0];
    end
  end

  assign when_Fp16Ops_l130_10 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l130_10));
  assign when_Fp16Ops_l132_10 = ($signed(_zz_when_Fp16Ops_l130_10) <= $signed(8'h0));
  assign when_Fp16Ops_l80_10 = ((_zz_when_Fp16Ops_l80_42 && _zz_when_Fp16Ops_l80_41) || (_zz_when_Fp16Ops_l80_40 && _zz_when_Fp16Ops_l80_43));
  assign when_Fp16Ops_l82_10 = (_zz_when_Fp16Ops_l80_42 || _zz_when_Fp16Ops_l80_43);
  assign when_Fp16Ops_l84_10 = (_zz_when_Fp16Ops_l80_40 || _zz_when_Fp16Ops_l80_41);
  assign _zz_when_Fp16Ops_l186_2 = (((accum_fp_2[14 : 10] == 5'h0) && (accum_fp_2[9 : 0] != 10'h0)) ? {accum_fp_2[15],15'h0} : accum_fp_2);
  assign _zz_when_Fp16Ops_l188_11 = (((_zz_when_Fp16Ops_l188_8[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l188_8[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l188_8[15],15'h0} : _zz_when_Fp16Ops_l188_8);
  assign _zz_when_Fp16Ops_l175_4 = _zz_when_Fp16Ops_l186_2[15];
  assign _zz_when_Fp16Ops_l175_5 = _zz_when_Fp16Ops_l188_11[15];
  assign _zz_when_Fp16Ops_l215_8 = _zz_when_Fp16Ops_l186_2[14 : 10];
  assign _zz_when_Fp16Ops_l215_9 = _zz_when_Fp16Ops_l188_11[14 : 10];
  assign when_Fp16Ops_l186_2 = (_zz_when_Fp16Ops_l186_2[14 : 0] == 15'h0);
  assign when_Fp16Ops_l188_2 = (_zz_when_Fp16Ops_l188_11[14 : 0] == 15'h0);
  assign when_Fp16Ops_l180_2 = ((_zz_when_Fp16Ops_l186_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l182_2 = ((_zz_when_Fp16Ops_l188_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_11[9 : 0] == 10'h0));
  assign when_Fp16Ops_l172_2 = (((_zz_when_Fp16Ops_l186_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_2[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l188_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_11[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l172_2) begin
      _zz_accum_fp_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l174_2) begin
        if(when_Fp16Ops_l175_2) begin
          _zz_accum_fp_2 = 16'h7e00;
        end else begin
          _zz_accum_fp_2 = _zz_when_Fp16Ops_l186_2;
        end
      end else begin
        if(when_Fp16Ops_l180_2) begin
          _zz_accum_fp_2 = _zz_when_Fp16Ops_l186_2;
        end else begin
          if(when_Fp16Ops_l182_2) begin
            _zz_accum_fp_2 = _zz_when_Fp16Ops_l188_11;
          end else begin
            if(when_Fp16Ops_l184_2) begin
              _zz_accum_fp_2 = 16'h0;
            end else begin
              if(when_Fp16Ops_l186_2) begin
                _zz_accum_fp_2 = _zz_when_Fp16Ops_l188_11;
              end else begin
                if(when_Fp16Ops_l188_2) begin
                  _zz_accum_fp_2 = _zz_when_Fp16Ops_l186_2;
                end else begin
                  if(when_Fp16Ops_l234_2) begin
                    _zz_accum_fp_2 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l306_2) begin
                      _zz_accum_fp_2 = {{_zz_when_Fp16Ops_l226_11,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l308_2) begin
                        _zz_accum_fp_2 = {_zz_when_Fp16Ops_l226_11,15'h0};
                      end else begin
                        _zz_accum_fp_2 = {{_zz_when_Fp16Ops_l226_11,_zz__zz_accum_fp_2},_zz_accum_fp_2_1};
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

  assign when_Fp16Ops_l175_2 = (_zz_when_Fp16Ops_l175_4 != _zz_when_Fp16Ops_l175_5);
  assign _zz_when_Fp16Ops_l226_8 = {1'b1,_zz_when_Fp16Ops_l186_2[9 : 0]};
  assign _zz_when_Fp16Ops_l226_9 = {1'b1,_zz_when_Fp16Ops_l188_11[9 : 0]};
  assign _zz_when_Fp16Ops_l226_10 = ((_zz_when_Fp16Ops_l215_8 < _zz_when_Fp16Ops_l215_9) || ((_zz_when_Fp16Ops_l215_9 == _zz_when_Fp16Ops_l215_8) && (_zz_when_Fp16Ops_l226_8 < _zz_when_Fp16Ops_l226_9)));
  assign _zz_when_Fp16Ops_l226_11 = (_zz_when_Fp16Ops_l226_10 ? _zz_when_Fp16Ops_l175_5 : _zz_when_Fp16Ops_l175_4);
  assign _zz_when_Fp16Ops_l215_10 = (_zz_when_Fp16Ops_l226_10 ? _zz_when_Fp16Ops_l215_9 : _zz_when_Fp16Ops_l215_8);
  assign _zz_when_Fp16Ops_l215_11 = (_zz_when_Fp16Ops_l215_10 - (_zz_when_Fp16Ops_l226_10 ? _zz_when_Fp16Ops_l215_8 : _zz_when_Fp16Ops_l215_9));
  assign _zz_when_Fp16Ops_l234_6 = {(_zz_when_Fp16Ops_l226_10 ? _zz_when_Fp16Ops_l226_9 : _zz_when_Fp16Ops_l226_8),2'b00};
  assign when_Fp16Ops_l215_2 = (5'h0d <= _zz_when_Fp16Ops_l215_11);
  always @(*) begin
    if(when_Fp16Ops_l215_2) begin
      _zz_when_Fp16Ops_l234_7 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l234_7 = ({(_zz_when_Fp16Ops_l226_10 ? _zz_when_Fp16Ops_l226_8 : _zz_when_Fp16Ops_l226_9),2'b00} >>> _zz_when_Fp16Ops_l215_11);
    end
  end

  assign when_Fp16Ops_l226_2 = (_zz_when_Fp16Ops_l226_11 != (_zz_when_Fp16Ops_l226_10 ? _zz_when_Fp16Ops_l175_4 : _zz_when_Fp16Ops_l175_5));
  always @(*) begin
    if(when_Fp16Ops_l226_2) begin
      _zz_when_Fp16Ops_l234_8 = (_zz__zz_when_Fp16Ops_l234_8 - _zz__zz_when_Fp16Ops_l234_8_1);
    end else begin
      _zz_when_Fp16Ops_l234_8 = (_zz__zz_when_Fp16Ops_l234_8_2 + _zz__zz_when_Fp16Ops_l234_8_3);
    end
  end

  assign when_Fp16Ops_l234_2 = (_zz_when_Fp16Ops_l234_8 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l274_2 = 4'b0000;
    if(when_Fp16Ops_l246_2) begin
      switch_Fp16Ops_l274_2 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l247_2) begin
        switch_Fp16Ops_l274_2 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l248_2) begin
          switch_Fp16Ops_l274_2 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l249_2) begin
            switch_Fp16Ops_l274_2 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l250_2) begin
              switch_Fp16Ops_l274_2 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l251_2) begin
                switch_Fp16Ops_l274_2 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l252_2) begin
                  switch_Fp16Ops_l274_2 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l253_2) begin
                    switch_Fp16Ops_l274_2 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l254_2) begin
                      switch_Fp16Ops_l274_2 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l255_2) begin
                        switch_Fp16Ops_l274_2 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l256_2) begin
                          switch_Fp16Ops_l274_2 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l257_2) begin
                            switch_Fp16Ops_l274_2 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l258_2) begin
                              switch_Fp16Ops_l274_2 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l274_2 = 4'b0000;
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
      end
    end
  end

  assign when_Fp16Ops_l246_2 = _zz_when_Fp16Ops_l234_8[13];
  assign when_Fp16Ops_l247_2 = _zz_when_Fp16Ops_l234_8[12];
  assign when_Fp16Ops_l248_2 = _zz_when_Fp16Ops_l234_8[11];
  assign when_Fp16Ops_l249_2 = _zz_when_Fp16Ops_l234_8[10];
  assign when_Fp16Ops_l250_2 = _zz_when_Fp16Ops_l234_8[9];
  assign when_Fp16Ops_l251_2 = _zz_when_Fp16Ops_l234_8[8];
  assign when_Fp16Ops_l252_2 = _zz_when_Fp16Ops_l234_8[7];
  assign when_Fp16Ops_l253_2 = _zz_when_Fp16Ops_l234_8[6];
  assign when_Fp16Ops_l254_2 = _zz_when_Fp16Ops_l234_8[5];
  assign when_Fp16Ops_l255_2 = _zz_when_Fp16Ops_l234_8[4];
  assign when_Fp16Ops_l256_2 = _zz_when_Fp16Ops_l234_8[3];
  assign when_Fp16Ops_l257_2 = _zz_when_Fp16Ops_l234_8[2];
  assign when_Fp16Ops_l258_2 = _zz_when_Fp16Ops_l234_8[1];
  always @(*) begin
    case(switch_Fp16Ops_l274_2)
      4'b1101 : begin
        _zz_when_Fp16Ops_l300_4 = (_zz_when_Fp16Ops_l234_8 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l300_4 = _zz_when_Fp16Ops_l234_8;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l300_4 = (_zz_when_Fp16Ops_l234_8 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l300_4 = (_zz_when_Fp16Ops_l234_8 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l300_4 = (_zz_when_Fp16Ops_l234_8 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l300_4 = (_zz_when_Fp16Ops_l234_8 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l300_4 = (_zz_when_Fp16Ops_l234_8 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l300_4 = (_zz_when_Fp16Ops_l234_8 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l300_4 = (_zz_when_Fp16Ops_l234_8 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l300_4 = (_zz_when_Fp16Ops_l234_8 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l300_4 = (_zz_when_Fp16Ops_l234_8 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l300_4 = (_zz_when_Fp16Ops_l234_8 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l300_4 = (_zz_when_Fp16Ops_l234_8 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l300_4 = (_zz_when_Fp16Ops_l234_8 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l300_5 = (_zz__zz_when_Fp16Ops_l300_5 + _zz__zz_when_Fp16Ops_l300_5_2);
  assign when_Fp16Ops_l300_2 = _zz_when_Fp16Ops_l300_5[10];
  assign _zz_when_Fp16Ops_l306_2 = ($signed(_zz__zz_when_Fp16Ops_l306_2_1) + $signed(_zz__zz_when_Fp16Ops_l306_2_7));
  always @(*) begin
    if(when_Fp16Ops_l300_2) begin
      _zz_accum_fp_2_1 = 10'h0;
    end else begin
      _zz_accum_fp_2_1 = _zz_when_Fp16Ops_l300_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l306_2 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l306_2));
  assign when_Fp16Ops_l308_2 = ($signed(_zz_when_Fp16Ops_l306_2) <= $signed(8'h0));
  assign when_Fp16Ops_l174_2 = (when_Fp16Ops_l180_2 && when_Fp16Ops_l182_2);
  assign when_Fp16Ops_l184_2 = (when_Fp16Ops_l186_2 && when_Fp16Ops_l188_2);
  assign when_MacArrayV2_l240_3 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l78_49 = (activeBuf ? _zz__zz_when_Fp16Ops_l78_49 : _zz__zz_when_Fp16Ops_l78_49_1);
  assign _zz_when_Fp16Ops_l78_50 = (((_zz_when_Fp16Ops_l78_49[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l78_49[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l78_49[15],15'h0} : _zz_when_Fp16Ops_l78_49);
  assign _zz_when_Fp16Ops_l78_51 = (((act_fp16[14 : 10] == 5'h0) && (act_fp16[9 : 0] != 10'h0)) ? {act_fp16[15],15'h0} : act_fp16);
  assign _zz_when_Fp16Ops_l188_13 = (_zz_when_Fp16Ops_l78_50[15] ^ _zz_when_Fp16Ops_l78_51[15]);
  assign _zz_when_Fp16Ops_l80_44 = (_zz_when_Fp16Ops_l78_50[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_45 = (_zz_when_Fp16Ops_l78_51[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_46 = ((_zz_when_Fp16Ops_l78_50[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_50[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l80_47 = ((_zz_when_Fp16Ops_l78_51[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_51[9 : 0] == 10'h0));
  assign when_Fp16Ops_l78_11 = (((_zz_when_Fp16Ops_l78_50[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_50[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l78_51[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_51[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l78_11) begin
      _zz_when_Fp16Ops_l188_12 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l80_11) begin
        _zz_when_Fp16Ops_l188_12 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l82_11) begin
          _zz_when_Fp16Ops_l188_12 = {{_zz_when_Fp16Ops_l188_13,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l84_11) begin
            _zz_when_Fp16Ops_l188_12 = {_zz_when_Fp16Ops_l188_13,15'h0};
          end else begin
            if(when_Fp16Ops_l130_11) begin
              _zz_when_Fp16Ops_l188_12 = {{_zz_when_Fp16Ops_l188_13,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l132_11) begin
                _zz_when_Fp16Ops_l188_12 = {_zz_when_Fp16Ops_l188_13,15'h0};
              end else begin
                _zz_when_Fp16Ops_l188_12 = {{_zz_when_Fp16Ops_l188_13,_zz__zz_when_Fp16Ops_l188_12},_zz_when_Fp16Ops_l188_14};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l110_11 = ({1'b1,_zz_when_Fp16Ops_l78_50[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l78_51[9 : 0]});
  assign when_Fp16Ops_l110_11 = _zz_when_Fp16Ops_l110_11[21];
  always @(*) begin
    if(when_Fp16Ops_l110_11) begin
      _zz_when_Fp16Ops_l123_33 = _zz_when_Fp16Ops_l110_11[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l123_33 = _zz_when_Fp16Ops_l110_11[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l110_11) begin
      _zz_when_Fp16Ops_l123_34 = _zz_when_Fp16Ops_l110_11[10];
    end else begin
      _zz_when_Fp16Ops_l123_34 = _zz_when_Fp16Ops_l110_11[9];
    end
  end

  assign _zz_when_Fp16Ops_l123_35 = (_zz__zz_when_Fp16Ops_l123_35 + _zz__zz_when_Fp16Ops_l123_35_1);
  assign when_Fp16Ops_l123_11 = _zz_when_Fp16Ops_l123_35[10];
  assign _zz_when_Fp16Ops_l130_11 = ($signed(_zz__zz_when_Fp16Ops_l130_11_1) + $signed(_zz__zz_when_Fp16Ops_l130_11_13));
  always @(*) begin
    if(when_Fp16Ops_l123_11) begin
      _zz_when_Fp16Ops_l188_14 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l188_14 = _zz_when_Fp16Ops_l123_35[9 : 0];
    end
  end

  assign when_Fp16Ops_l130_11 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l130_11));
  assign when_Fp16Ops_l132_11 = ($signed(_zz_when_Fp16Ops_l130_11) <= $signed(8'h0));
  assign when_Fp16Ops_l80_11 = ((_zz_when_Fp16Ops_l80_46 && _zz_when_Fp16Ops_l80_45) || (_zz_when_Fp16Ops_l80_44 && _zz_when_Fp16Ops_l80_47));
  assign when_Fp16Ops_l82_11 = (_zz_when_Fp16Ops_l80_46 || _zz_when_Fp16Ops_l80_47);
  assign when_Fp16Ops_l84_11 = (_zz_when_Fp16Ops_l80_44 || _zz_when_Fp16Ops_l80_45);
  assign _zz_when_Fp16Ops_l186_3 = (((accum_fp_3[14 : 10] == 5'h0) && (accum_fp_3[9 : 0] != 10'h0)) ? {accum_fp_3[15],15'h0} : accum_fp_3);
  assign _zz_when_Fp16Ops_l188_15 = (((_zz_when_Fp16Ops_l188_12[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l188_12[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l188_12[15],15'h0} : _zz_when_Fp16Ops_l188_12);
  assign _zz_when_Fp16Ops_l175_6 = _zz_when_Fp16Ops_l186_3[15];
  assign _zz_when_Fp16Ops_l175_7 = _zz_when_Fp16Ops_l188_15[15];
  assign _zz_when_Fp16Ops_l215_12 = _zz_when_Fp16Ops_l186_3[14 : 10];
  assign _zz_when_Fp16Ops_l215_13 = _zz_when_Fp16Ops_l188_15[14 : 10];
  assign when_Fp16Ops_l186_3 = (_zz_when_Fp16Ops_l186_3[14 : 0] == 15'h0);
  assign when_Fp16Ops_l188_3 = (_zz_when_Fp16Ops_l188_15[14 : 0] == 15'h0);
  assign when_Fp16Ops_l180_3 = ((_zz_when_Fp16Ops_l186_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l182_3 = ((_zz_when_Fp16Ops_l188_15[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_15[9 : 0] == 10'h0));
  assign when_Fp16Ops_l172_3 = (((_zz_when_Fp16Ops_l186_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_3[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l188_15[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_15[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l172_3) begin
      _zz_accum_fp_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l174_3) begin
        if(when_Fp16Ops_l175_3) begin
          _zz_accum_fp_3 = 16'h7e00;
        end else begin
          _zz_accum_fp_3 = _zz_when_Fp16Ops_l186_3;
        end
      end else begin
        if(when_Fp16Ops_l180_3) begin
          _zz_accum_fp_3 = _zz_when_Fp16Ops_l186_3;
        end else begin
          if(when_Fp16Ops_l182_3) begin
            _zz_accum_fp_3 = _zz_when_Fp16Ops_l188_15;
          end else begin
            if(when_Fp16Ops_l184_3) begin
              _zz_accum_fp_3 = 16'h0;
            end else begin
              if(when_Fp16Ops_l186_3) begin
                _zz_accum_fp_3 = _zz_when_Fp16Ops_l188_15;
              end else begin
                if(when_Fp16Ops_l188_3) begin
                  _zz_accum_fp_3 = _zz_when_Fp16Ops_l186_3;
                end else begin
                  if(when_Fp16Ops_l234_3) begin
                    _zz_accum_fp_3 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l306_3) begin
                      _zz_accum_fp_3 = {{_zz_when_Fp16Ops_l226_15,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l308_3) begin
                        _zz_accum_fp_3 = {_zz_when_Fp16Ops_l226_15,15'h0};
                      end else begin
                        _zz_accum_fp_3 = {{_zz_when_Fp16Ops_l226_15,_zz__zz_accum_fp_3},_zz_accum_fp_3_1};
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

  assign when_Fp16Ops_l175_3 = (_zz_when_Fp16Ops_l175_6 != _zz_when_Fp16Ops_l175_7);
  assign _zz_when_Fp16Ops_l226_12 = {1'b1,_zz_when_Fp16Ops_l186_3[9 : 0]};
  assign _zz_when_Fp16Ops_l226_13 = {1'b1,_zz_when_Fp16Ops_l188_15[9 : 0]};
  assign _zz_when_Fp16Ops_l226_14 = ((_zz_when_Fp16Ops_l215_12 < _zz_when_Fp16Ops_l215_13) || ((_zz_when_Fp16Ops_l215_13 == _zz_when_Fp16Ops_l215_12) && (_zz_when_Fp16Ops_l226_12 < _zz_when_Fp16Ops_l226_13)));
  assign _zz_when_Fp16Ops_l226_15 = (_zz_when_Fp16Ops_l226_14 ? _zz_when_Fp16Ops_l175_7 : _zz_when_Fp16Ops_l175_6);
  assign _zz_when_Fp16Ops_l215_14 = (_zz_when_Fp16Ops_l226_14 ? _zz_when_Fp16Ops_l215_13 : _zz_when_Fp16Ops_l215_12);
  assign _zz_when_Fp16Ops_l215_15 = (_zz_when_Fp16Ops_l215_14 - (_zz_when_Fp16Ops_l226_14 ? _zz_when_Fp16Ops_l215_12 : _zz_when_Fp16Ops_l215_13));
  assign _zz_when_Fp16Ops_l234_9 = {(_zz_when_Fp16Ops_l226_14 ? _zz_when_Fp16Ops_l226_13 : _zz_when_Fp16Ops_l226_12),2'b00};
  assign when_Fp16Ops_l215_3 = (5'h0d <= _zz_when_Fp16Ops_l215_15);
  always @(*) begin
    if(when_Fp16Ops_l215_3) begin
      _zz_when_Fp16Ops_l234_10 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l234_10 = ({(_zz_when_Fp16Ops_l226_14 ? _zz_when_Fp16Ops_l226_12 : _zz_when_Fp16Ops_l226_13),2'b00} >>> _zz_when_Fp16Ops_l215_15);
    end
  end

  assign when_Fp16Ops_l226_3 = (_zz_when_Fp16Ops_l226_15 != (_zz_when_Fp16Ops_l226_14 ? _zz_when_Fp16Ops_l175_6 : _zz_when_Fp16Ops_l175_7));
  always @(*) begin
    if(when_Fp16Ops_l226_3) begin
      _zz_when_Fp16Ops_l234_11 = (_zz__zz_when_Fp16Ops_l234_11 - _zz__zz_when_Fp16Ops_l234_11_1);
    end else begin
      _zz_when_Fp16Ops_l234_11 = (_zz__zz_when_Fp16Ops_l234_11_2 + _zz__zz_when_Fp16Ops_l234_11_3);
    end
  end

  assign when_Fp16Ops_l234_3 = (_zz_when_Fp16Ops_l234_11 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l274_3 = 4'b0000;
    if(when_Fp16Ops_l246_3) begin
      switch_Fp16Ops_l274_3 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l247_3) begin
        switch_Fp16Ops_l274_3 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l248_3) begin
          switch_Fp16Ops_l274_3 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l249_3) begin
            switch_Fp16Ops_l274_3 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l250_3) begin
              switch_Fp16Ops_l274_3 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l251_3) begin
                switch_Fp16Ops_l274_3 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l252_3) begin
                  switch_Fp16Ops_l274_3 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l253_3) begin
                    switch_Fp16Ops_l274_3 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l254_3) begin
                      switch_Fp16Ops_l274_3 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l255_3) begin
                        switch_Fp16Ops_l274_3 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l256_3) begin
                          switch_Fp16Ops_l274_3 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l257_3) begin
                            switch_Fp16Ops_l274_3 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l258_3) begin
                              switch_Fp16Ops_l274_3 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l274_3 = 4'b0000;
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
      end
    end
  end

  assign when_Fp16Ops_l246_3 = _zz_when_Fp16Ops_l234_11[13];
  assign when_Fp16Ops_l247_3 = _zz_when_Fp16Ops_l234_11[12];
  assign when_Fp16Ops_l248_3 = _zz_when_Fp16Ops_l234_11[11];
  assign when_Fp16Ops_l249_3 = _zz_when_Fp16Ops_l234_11[10];
  assign when_Fp16Ops_l250_3 = _zz_when_Fp16Ops_l234_11[9];
  assign when_Fp16Ops_l251_3 = _zz_when_Fp16Ops_l234_11[8];
  assign when_Fp16Ops_l252_3 = _zz_when_Fp16Ops_l234_11[7];
  assign when_Fp16Ops_l253_3 = _zz_when_Fp16Ops_l234_11[6];
  assign when_Fp16Ops_l254_3 = _zz_when_Fp16Ops_l234_11[5];
  assign when_Fp16Ops_l255_3 = _zz_when_Fp16Ops_l234_11[4];
  assign when_Fp16Ops_l256_3 = _zz_when_Fp16Ops_l234_11[3];
  assign when_Fp16Ops_l257_3 = _zz_when_Fp16Ops_l234_11[2];
  assign when_Fp16Ops_l258_3 = _zz_when_Fp16Ops_l234_11[1];
  always @(*) begin
    case(switch_Fp16Ops_l274_3)
      4'b1101 : begin
        _zz_when_Fp16Ops_l300_6 = (_zz_when_Fp16Ops_l234_11 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l300_6 = _zz_when_Fp16Ops_l234_11;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l300_6 = (_zz_when_Fp16Ops_l234_11 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l300_6 = (_zz_when_Fp16Ops_l234_11 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l300_6 = (_zz_when_Fp16Ops_l234_11 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l300_6 = (_zz_when_Fp16Ops_l234_11 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l300_6 = (_zz_when_Fp16Ops_l234_11 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l300_6 = (_zz_when_Fp16Ops_l234_11 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l300_6 = (_zz_when_Fp16Ops_l234_11 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l300_6 = (_zz_when_Fp16Ops_l234_11 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l300_6 = (_zz_when_Fp16Ops_l234_11 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l300_6 = (_zz_when_Fp16Ops_l234_11 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l300_6 = (_zz_when_Fp16Ops_l234_11 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l300_6 = (_zz_when_Fp16Ops_l234_11 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l300_7 = (_zz__zz_when_Fp16Ops_l300_7 + _zz__zz_when_Fp16Ops_l300_7_2);
  assign when_Fp16Ops_l300_3 = _zz_when_Fp16Ops_l300_7[10];
  assign _zz_when_Fp16Ops_l306_3 = ($signed(_zz__zz_when_Fp16Ops_l306_3_1) + $signed(_zz__zz_when_Fp16Ops_l306_3_7));
  always @(*) begin
    if(when_Fp16Ops_l300_3) begin
      _zz_accum_fp_3_1 = 10'h0;
    end else begin
      _zz_accum_fp_3_1 = _zz_when_Fp16Ops_l300_7[9 : 0];
    end
  end

  assign when_Fp16Ops_l306_3 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l306_3));
  assign when_Fp16Ops_l308_3 = ($signed(_zz_when_Fp16Ops_l306_3) <= $signed(8'h0));
  assign when_Fp16Ops_l174_3 = (when_Fp16Ops_l180_3 && when_Fp16Ops_l182_3);
  assign when_Fp16Ops_l184_3 = (when_Fp16Ops_l186_3 && when_Fp16Ops_l188_3);
  assign when_MacArrayV2_l240_4 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l78_52 = (activeBuf ? _zz__zz_when_Fp16Ops_l78_52 : _zz__zz_when_Fp16Ops_l78_52_1);
  assign _zz_when_Fp16Ops_l78_53 = (((_zz_when_Fp16Ops_l78_52[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l78_52[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l78_52[15],15'h0} : _zz_when_Fp16Ops_l78_52);
  assign _zz_when_Fp16Ops_l78_54 = (((act_fp16[14 : 10] == 5'h0) && (act_fp16[9 : 0] != 10'h0)) ? {act_fp16[15],15'h0} : act_fp16);
  assign _zz_when_Fp16Ops_l188_17 = (_zz_when_Fp16Ops_l78_53[15] ^ _zz_when_Fp16Ops_l78_54[15]);
  assign _zz_when_Fp16Ops_l80_48 = (_zz_when_Fp16Ops_l78_53[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_49 = (_zz_when_Fp16Ops_l78_54[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_50 = ((_zz_when_Fp16Ops_l78_53[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_53[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l80_51 = ((_zz_when_Fp16Ops_l78_54[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_54[9 : 0] == 10'h0));
  assign when_Fp16Ops_l78_12 = (((_zz_when_Fp16Ops_l78_53[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_53[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l78_54[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_54[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l78_12) begin
      _zz_when_Fp16Ops_l188_16 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l80_12) begin
        _zz_when_Fp16Ops_l188_16 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l82_12) begin
          _zz_when_Fp16Ops_l188_16 = {{_zz_when_Fp16Ops_l188_17,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l84_12) begin
            _zz_when_Fp16Ops_l188_16 = {_zz_when_Fp16Ops_l188_17,15'h0};
          end else begin
            if(when_Fp16Ops_l130_12) begin
              _zz_when_Fp16Ops_l188_16 = {{_zz_when_Fp16Ops_l188_17,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l132_12) begin
                _zz_when_Fp16Ops_l188_16 = {_zz_when_Fp16Ops_l188_17,15'h0};
              end else begin
                _zz_when_Fp16Ops_l188_16 = {{_zz_when_Fp16Ops_l188_17,_zz__zz_when_Fp16Ops_l188_16},_zz_when_Fp16Ops_l188_18};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l110_12 = ({1'b1,_zz_when_Fp16Ops_l78_53[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l78_54[9 : 0]});
  assign when_Fp16Ops_l110_12 = _zz_when_Fp16Ops_l110_12[21];
  always @(*) begin
    if(when_Fp16Ops_l110_12) begin
      _zz_when_Fp16Ops_l123_36 = _zz_when_Fp16Ops_l110_12[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l123_36 = _zz_when_Fp16Ops_l110_12[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l110_12) begin
      _zz_when_Fp16Ops_l123_37 = _zz_when_Fp16Ops_l110_12[10];
    end else begin
      _zz_when_Fp16Ops_l123_37 = _zz_when_Fp16Ops_l110_12[9];
    end
  end

  assign _zz_when_Fp16Ops_l123_38 = (_zz__zz_when_Fp16Ops_l123_38 + _zz__zz_when_Fp16Ops_l123_38_1);
  assign when_Fp16Ops_l123_12 = _zz_when_Fp16Ops_l123_38[10];
  assign _zz_when_Fp16Ops_l130_12 = ($signed(_zz__zz_when_Fp16Ops_l130_12_1) + $signed(_zz__zz_when_Fp16Ops_l130_12_13));
  always @(*) begin
    if(when_Fp16Ops_l123_12) begin
      _zz_when_Fp16Ops_l188_18 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l188_18 = _zz_when_Fp16Ops_l123_38[9 : 0];
    end
  end

  assign when_Fp16Ops_l130_12 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l130_12));
  assign when_Fp16Ops_l132_12 = ($signed(_zz_when_Fp16Ops_l130_12) <= $signed(8'h0));
  assign when_Fp16Ops_l80_12 = ((_zz_when_Fp16Ops_l80_50 && _zz_when_Fp16Ops_l80_49) || (_zz_when_Fp16Ops_l80_48 && _zz_when_Fp16Ops_l80_51));
  assign when_Fp16Ops_l82_12 = (_zz_when_Fp16Ops_l80_50 || _zz_when_Fp16Ops_l80_51);
  assign when_Fp16Ops_l84_12 = (_zz_when_Fp16Ops_l80_48 || _zz_when_Fp16Ops_l80_49);
  assign _zz_when_Fp16Ops_l186_4 = (((accum_fp_4[14 : 10] == 5'h0) && (accum_fp_4[9 : 0] != 10'h0)) ? {accum_fp_4[15],15'h0} : accum_fp_4);
  assign _zz_when_Fp16Ops_l188_19 = (((_zz_when_Fp16Ops_l188_16[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l188_16[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l188_16[15],15'h0} : _zz_when_Fp16Ops_l188_16);
  assign _zz_when_Fp16Ops_l175_8 = _zz_when_Fp16Ops_l186_4[15];
  assign _zz_when_Fp16Ops_l175_9 = _zz_when_Fp16Ops_l188_19[15];
  assign _zz_when_Fp16Ops_l215_16 = _zz_when_Fp16Ops_l186_4[14 : 10];
  assign _zz_when_Fp16Ops_l215_17 = _zz_when_Fp16Ops_l188_19[14 : 10];
  assign when_Fp16Ops_l186_4 = (_zz_when_Fp16Ops_l186_4[14 : 0] == 15'h0);
  assign when_Fp16Ops_l188_4 = (_zz_when_Fp16Ops_l188_19[14 : 0] == 15'h0);
  assign when_Fp16Ops_l180_4 = ((_zz_when_Fp16Ops_l186_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_4[9 : 0] == 10'h0));
  assign when_Fp16Ops_l182_4 = ((_zz_when_Fp16Ops_l188_19[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_19[9 : 0] == 10'h0));
  assign when_Fp16Ops_l172_4 = (((_zz_when_Fp16Ops_l186_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_4[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l188_19[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_19[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l172_4) begin
      _zz_accum_fp_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l174_4) begin
        if(when_Fp16Ops_l175_4) begin
          _zz_accum_fp_4 = 16'h7e00;
        end else begin
          _zz_accum_fp_4 = _zz_when_Fp16Ops_l186_4;
        end
      end else begin
        if(when_Fp16Ops_l180_4) begin
          _zz_accum_fp_4 = _zz_when_Fp16Ops_l186_4;
        end else begin
          if(when_Fp16Ops_l182_4) begin
            _zz_accum_fp_4 = _zz_when_Fp16Ops_l188_19;
          end else begin
            if(when_Fp16Ops_l184_4) begin
              _zz_accum_fp_4 = 16'h0;
            end else begin
              if(when_Fp16Ops_l186_4) begin
                _zz_accum_fp_4 = _zz_when_Fp16Ops_l188_19;
              end else begin
                if(when_Fp16Ops_l188_4) begin
                  _zz_accum_fp_4 = _zz_when_Fp16Ops_l186_4;
                end else begin
                  if(when_Fp16Ops_l234_4) begin
                    _zz_accum_fp_4 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l306_4) begin
                      _zz_accum_fp_4 = {{_zz_when_Fp16Ops_l226_19,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l308_4) begin
                        _zz_accum_fp_4 = {_zz_when_Fp16Ops_l226_19,15'h0};
                      end else begin
                        _zz_accum_fp_4 = {{_zz_when_Fp16Ops_l226_19,_zz__zz_accum_fp_4},_zz_accum_fp_4_1};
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

  assign when_Fp16Ops_l175_4 = (_zz_when_Fp16Ops_l175_8 != _zz_when_Fp16Ops_l175_9);
  assign _zz_when_Fp16Ops_l226_16 = {1'b1,_zz_when_Fp16Ops_l186_4[9 : 0]};
  assign _zz_when_Fp16Ops_l226_17 = {1'b1,_zz_when_Fp16Ops_l188_19[9 : 0]};
  assign _zz_when_Fp16Ops_l226_18 = ((_zz_when_Fp16Ops_l215_16 < _zz_when_Fp16Ops_l215_17) || ((_zz_when_Fp16Ops_l215_17 == _zz_when_Fp16Ops_l215_16) && (_zz_when_Fp16Ops_l226_16 < _zz_when_Fp16Ops_l226_17)));
  assign _zz_when_Fp16Ops_l226_19 = (_zz_when_Fp16Ops_l226_18 ? _zz_when_Fp16Ops_l175_9 : _zz_when_Fp16Ops_l175_8);
  assign _zz_when_Fp16Ops_l215_18 = (_zz_when_Fp16Ops_l226_18 ? _zz_when_Fp16Ops_l215_17 : _zz_when_Fp16Ops_l215_16);
  assign _zz_when_Fp16Ops_l215_19 = (_zz_when_Fp16Ops_l215_18 - (_zz_when_Fp16Ops_l226_18 ? _zz_when_Fp16Ops_l215_16 : _zz_when_Fp16Ops_l215_17));
  assign _zz_when_Fp16Ops_l234_12 = {(_zz_when_Fp16Ops_l226_18 ? _zz_when_Fp16Ops_l226_17 : _zz_when_Fp16Ops_l226_16),2'b00};
  assign when_Fp16Ops_l215_4 = (5'h0d <= _zz_when_Fp16Ops_l215_19);
  always @(*) begin
    if(when_Fp16Ops_l215_4) begin
      _zz_when_Fp16Ops_l234_13 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l234_13 = ({(_zz_when_Fp16Ops_l226_18 ? _zz_when_Fp16Ops_l226_16 : _zz_when_Fp16Ops_l226_17),2'b00} >>> _zz_when_Fp16Ops_l215_19);
    end
  end

  assign when_Fp16Ops_l226_4 = (_zz_when_Fp16Ops_l226_19 != (_zz_when_Fp16Ops_l226_18 ? _zz_when_Fp16Ops_l175_8 : _zz_when_Fp16Ops_l175_9));
  always @(*) begin
    if(when_Fp16Ops_l226_4) begin
      _zz_when_Fp16Ops_l234_14 = (_zz__zz_when_Fp16Ops_l234_14 - _zz__zz_when_Fp16Ops_l234_14_1);
    end else begin
      _zz_when_Fp16Ops_l234_14 = (_zz__zz_when_Fp16Ops_l234_14_2 + _zz__zz_when_Fp16Ops_l234_14_3);
    end
  end

  assign when_Fp16Ops_l234_4 = (_zz_when_Fp16Ops_l234_14 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l274_4 = 4'b0000;
    if(when_Fp16Ops_l246_4) begin
      switch_Fp16Ops_l274_4 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l247_4) begin
        switch_Fp16Ops_l274_4 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l248_4) begin
          switch_Fp16Ops_l274_4 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l249_4) begin
            switch_Fp16Ops_l274_4 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l250_4) begin
              switch_Fp16Ops_l274_4 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l251_4) begin
                switch_Fp16Ops_l274_4 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l252_4) begin
                  switch_Fp16Ops_l274_4 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l253_4) begin
                    switch_Fp16Ops_l274_4 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l254_4) begin
                      switch_Fp16Ops_l274_4 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l255_4) begin
                        switch_Fp16Ops_l274_4 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l256_4) begin
                          switch_Fp16Ops_l274_4 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l257_4) begin
                            switch_Fp16Ops_l274_4 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l258_4) begin
                              switch_Fp16Ops_l274_4 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l274_4 = 4'b0000;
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
      end
    end
  end

  assign when_Fp16Ops_l246_4 = _zz_when_Fp16Ops_l234_14[13];
  assign when_Fp16Ops_l247_4 = _zz_when_Fp16Ops_l234_14[12];
  assign when_Fp16Ops_l248_4 = _zz_when_Fp16Ops_l234_14[11];
  assign when_Fp16Ops_l249_4 = _zz_when_Fp16Ops_l234_14[10];
  assign when_Fp16Ops_l250_4 = _zz_when_Fp16Ops_l234_14[9];
  assign when_Fp16Ops_l251_4 = _zz_when_Fp16Ops_l234_14[8];
  assign when_Fp16Ops_l252_4 = _zz_when_Fp16Ops_l234_14[7];
  assign when_Fp16Ops_l253_4 = _zz_when_Fp16Ops_l234_14[6];
  assign when_Fp16Ops_l254_4 = _zz_when_Fp16Ops_l234_14[5];
  assign when_Fp16Ops_l255_4 = _zz_when_Fp16Ops_l234_14[4];
  assign when_Fp16Ops_l256_4 = _zz_when_Fp16Ops_l234_14[3];
  assign when_Fp16Ops_l257_4 = _zz_when_Fp16Ops_l234_14[2];
  assign when_Fp16Ops_l258_4 = _zz_when_Fp16Ops_l234_14[1];
  always @(*) begin
    case(switch_Fp16Ops_l274_4)
      4'b1101 : begin
        _zz_when_Fp16Ops_l300_8 = (_zz_when_Fp16Ops_l234_14 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l300_8 = _zz_when_Fp16Ops_l234_14;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l300_8 = (_zz_when_Fp16Ops_l234_14 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l300_8 = (_zz_when_Fp16Ops_l234_14 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l300_8 = (_zz_when_Fp16Ops_l234_14 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l300_8 = (_zz_when_Fp16Ops_l234_14 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l300_8 = (_zz_when_Fp16Ops_l234_14 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l300_8 = (_zz_when_Fp16Ops_l234_14 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l300_8 = (_zz_when_Fp16Ops_l234_14 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l300_8 = (_zz_when_Fp16Ops_l234_14 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l300_8 = (_zz_when_Fp16Ops_l234_14 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l300_8 = (_zz_when_Fp16Ops_l234_14 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l300_8 = (_zz_when_Fp16Ops_l234_14 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l300_8 = (_zz_when_Fp16Ops_l234_14 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l300_9 = (_zz__zz_when_Fp16Ops_l300_9 + _zz__zz_when_Fp16Ops_l300_9_2);
  assign when_Fp16Ops_l300_4 = _zz_when_Fp16Ops_l300_9[10];
  assign _zz_when_Fp16Ops_l306_4 = ($signed(_zz__zz_when_Fp16Ops_l306_4_1) + $signed(_zz__zz_when_Fp16Ops_l306_4_7));
  always @(*) begin
    if(when_Fp16Ops_l300_4) begin
      _zz_accum_fp_4_1 = 10'h0;
    end else begin
      _zz_accum_fp_4_1 = _zz_when_Fp16Ops_l300_9[9 : 0];
    end
  end

  assign when_Fp16Ops_l306_4 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l306_4));
  assign when_Fp16Ops_l308_4 = ($signed(_zz_when_Fp16Ops_l306_4) <= $signed(8'h0));
  assign when_Fp16Ops_l174_4 = (when_Fp16Ops_l180_4 && when_Fp16Ops_l182_4);
  assign when_Fp16Ops_l184_4 = (when_Fp16Ops_l186_4 && when_Fp16Ops_l188_4);
  assign when_MacArrayV2_l240_5 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l78_55 = (activeBuf ? _zz__zz_when_Fp16Ops_l78_55 : _zz__zz_when_Fp16Ops_l78_55_1);
  assign _zz_when_Fp16Ops_l78_56 = (((_zz_when_Fp16Ops_l78_55[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l78_55[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l78_55[15],15'h0} : _zz_when_Fp16Ops_l78_55);
  assign _zz_when_Fp16Ops_l78_57 = (((act_fp16[14 : 10] == 5'h0) && (act_fp16[9 : 0] != 10'h0)) ? {act_fp16[15],15'h0} : act_fp16);
  assign _zz_when_Fp16Ops_l188_21 = (_zz_when_Fp16Ops_l78_56[15] ^ _zz_when_Fp16Ops_l78_57[15]);
  assign _zz_when_Fp16Ops_l80_52 = (_zz_when_Fp16Ops_l78_56[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_53 = (_zz_when_Fp16Ops_l78_57[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_54 = ((_zz_when_Fp16Ops_l78_56[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_56[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l80_55 = ((_zz_when_Fp16Ops_l78_57[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_57[9 : 0] == 10'h0));
  assign when_Fp16Ops_l78_13 = (((_zz_when_Fp16Ops_l78_56[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_56[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l78_57[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_57[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l78_13) begin
      _zz_when_Fp16Ops_l188_20 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l80_13) begin
        _zz_when_Fp16Ops_l188_20 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l82_13) begin
          _zz_when_Fp16Ops_l188_20 = {{_zz_when_Fp16Ops_l188_21,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l84_13) begin
            _zz_when_Fp16Ops_l188_20 = {_zz_when_Fp16Ops_l188_21,15'h0};
          end else begin
            if(when_Fp16Ops_l130_13) begin
              _zz_when_Fp16Ops_l188_20 = {{_zz_when_Fp16Ops_l188_21,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l132_13) begin
                _zz_when_Fp16Ops_l188_20 = {_zz_when_Fp16Ops_l188_21,15'h0};
              end else begin
                _zz_when_Fp16Ops_l188_20 = {{_zz_when_Fp16Ops_l188_21,_zz__zz_when_Fp16Ops_l188_20},_zz_when_Fp16Ops_l188_22};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l110_13 = ({1'b1,_zz_when_Fp16Ops_l78_56[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l78_57[9 : 0]});
  assign when_Fp16Ops_l110_13 = _zz_when_Fp16Ops_l110_13[21];
  always @(*) begin
    if(when_Fp16Ops_l110_13) begin
      _zz_when_Fp16Ops_l123_39 = _zz_when_Fp16Ops_l110_13[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l123_39 = _zz_when_Fp16Ops_l110_13[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l110_13) begin
      _zz_when_Fp16Ops_l123_40 = _zz_when_Fp16Ops_l110_13[10];
    end else begin
      _zz_when_Fp16Ops_l123_40 = _zz_when_Fp16Ops_l110_13[9];
    end
  end

  assign _zz_when_Fp16Ops_l123_41 = (_zz__zz_when_Fp16Ops_l123_41 + _zz__zz_when_Fp16Ops_l123_41_1);
  assign when_Fp16Ops_l123_13 = _zz_when_Fp16Ops_l123_41[10];
  assign _zz_when_Fp16Ops_l130_13 = ($signed(_zz__zz_when_Fp16Ops_l130_13_1) + $signed(_zz__zz_when_Fp16Ops_l130_13_13));
  always @(*) begin
    if(when_Fp16Ops_l123_13) begin
      _zz_when_Fp16Ops_l188_22 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l188_22 = _zz_when_Fp16Ops_l123_41[9 : 0];
    end
  end

  assign when_Fp16Ops_l130_13 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l130_13));
  assign when_Fp16Ops_l132_13 = ($signed(_zz_when_Fp16Ops_l130_13) <= $signed(8'h0));
  assign when_Fp16Ops_l80_13 = ((_zz_when_Fp16Ops_l80_54 && _zz_when_Fp16Ops_l80_53) || (_zz_when_Fp16Ops_l80_52 && _zz_when_Fp16Ops_l80_55));
  assign when_Fp16Ops_l82_13 = (_zz_when_Fp16Ops_l80_54 || _zz_when_Fp16Ops_l80_55);
  assign when_Fp16Ops_l84_13 = (_zz_when_Fp16Ops_l80_52 || _zz_when_Fp16Ops_l80_53);
  assign _zz_when_Fp16Ops_l186_5 = (((accum_fp_5[14 : 10] == 5'h0) && (accum_fp_5[9 : 0] != 10'h0)) ? {accum_fp_5[15],15'h0} : accum_fp_5);
  assign _zz_when_Fp16Ops_l188_23 = (((_zz_when_Fp16Ops_l188_20[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l188_20[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l188_20[15],15'h0} : _zz_when_Fp16Ops_l188_20);
  assign _zz_when_Fp16Ops_l175_10 = _zz_when_Fp16Ops_l186_5[15];
  assign _zz_when_Fp16Ops_l175_11 = _zz_when_Fp16Ops_l188_23[15];
  assign _zz_when_Fp16Ops_l215_20 = _zz_when_Fp16Ops_l186_5[14 : 10];
  assign _zz_when_Fp16Ops_l215_21 = _zz_when_Fp16Ops_l188_23[14 : 10];
  assign when_Fp16Ops_l186_5 = (_zz_when_Fp16Ops_l186_5[14 : 0] == 15'h0);
  assign when_Fp16Ops_l188_5 = (_zz_when_Fp16Ops_l188_23[14 : 0] == 15'h0);
  assign when_Fp16Ops_l180_5 = ((_zz_when_Fp16Ops_l186_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l182_5 = ((_zz_when_Fp16Ops_l188_23[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_23[9 : 0] == 10'h0));
  assign when_Fp16Ops_l172_5 = (((_zz_when_Fp16Ops_l186_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_5[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l188_23[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_23[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l172_5) begin
      _zz_accum_fp_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l174_5) begin
        if(when_Fp16Ops_l175_5) begin
          _zz_accum_fp_5 = 16'h7e00;
        end else begin
          _zz_accum_fp_5 = _zz_when_Fp16Ops_l186_5;
        end
      end else begin
        if(when_Fp16Ops_l180_5) begin
          _zz_accum_fp_5 = _zz_when_Fp16Ops_l186_5;
        end else begin
          if(when_Fp16Ops_l182_5) begin
            _zz_accum_fp_5 = _zz_when_Fp16Ops_l188_23;
          end else begin
            if(when_Fp16Ops_l184_5) begin
              _zz_accum_fp_5 = 16'h0;
            end else begin
              if(when_Fp16Ops_l186_5) begin
                _zz_accum_fp_5 = _zz_when_Fp16Ops_l188_23;
              end else begin
                if(when_Fp16Ops_l188_5) begin
                  _zz_accum_fp_5 = _zz_when_Fp16Ops_l186_5;
                end else begin
                  if(when_Fp16Ops_l234_5) begin
                    _zz_accum_fp_5 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l306_5) begin
                      _zz_accum_fp_5 = {{_zz_when_Fp16Ops_l226_23,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l308_5) begin
                        _zz_accum_fp_5 = {_zz_when_Fp16Ops_l226_23,15'h0};
                      end else begin
                        _zz_accum_fp_5 = {{_zz_when_Fp16Ops_l226_23,_zz__zz_accum_fp_5},_zz_accum_fp_5_1};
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

  assign when_Fp16Ops_l175_5 = (_zz_when_Fp16Ops_l175_10 != _zz_when_Fp16Ops_l175_11);
  assign _zz_when_Fp16Ops_l226_20 = {1'b1,_zz_when_Fp16Ops_l186_5[9 : 0]};
  assign _zz_when_Fp16Ops_l226_21 = {1'b1,_zz_when_Fp16Ops_l188_23[9 : 0]};
  assign _zz_when_Fp16Ops_l226_22 = ((_zz_when_Fp16Ops_l215_20 < _zz_when_Fp16Ops_l215_21) || ((_zz_when_Fp16Ops_l215_21 == _zz_when_Fp16Ops_l215_20) && (_zz_when_Fp16Ops_l226_20 < _zz_when_Fp16Ops_l226_21)));
  assign _zz_when_Fp16Ops_l226_23 = (_zz_when_Fp16Ops_l226_22 ? _zz_when_Fp16Ops_l175_11 : _zz_when_Fp16Ops_l175_10);
  assign _zz_when_Fp16Ops_l215_22 = (_zz_when_Fp16Ops_l226_22 ? _zz_when_Fp16Ops_l215_21 : _zz_when_Fp16Ops_l215_20);
  assign _zz_when_Fp16Ops_l215_23 = (_zz_when_Fp16Ops_l215_22 - (_zz_when_Fp16Ops_l226_22 ? _zz_when_Fp16Ops_l215_20 : _zz_when_Fp16Ops_l215_21));
  assign _zz_when_Fp16Ops_l234_15 = {(_zz_when_Fp16Ops_l226_22 ? _zz_when_Fp16Ops_l226_21 : _zz_when_Fp16Ops_l226_20),2'b00};
  assign when_Fp16Ops_l215_5 = (5'h0d <= _zz_when_Fp16Ops_l215_23);
  always @(*) begin
    if(when_Fp16Ops_l215_5) begin
      _zz_when_Fp16Ops_l234_16 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l234_16 = ({(_zz_when_Fp16Ops_l226_22 ? _zz_when_Fp16Ops_l226_20 : _zz_when_Fp16Ops_l226_21),2'b00} >>> _zz_when_Fp16Ops_l215_23);
    end
  end

  assign when_Fp16Ops_l226_5 = (_zz_when_Fp16Ops_l226_23 != (_zz_when_Fp16Ops_l226_22 ? _zz_when_Fp16Ops_l175_10 : _zz_when_Fp16Ops_l175_11));
  always @(*) begin
    if(when_Fp16Ops_l226_5) begin
      _zz_when_Fp16Ops_l234_17 = (_zz__zz_when_Fp16Ops_l234_17 - _zz__zz_when_Fp16Ops_l234_17_1);
    end else begin
      _zz_when_Fp16Ops_l234_17 = (_zz__zz_when_Fp16Ops_l234_17_2 + _zz__zz_when_Fp16Ops_l234_17_3);
    end
  end

  assign when_Fp16Ops_l234_5 = (_zz_when_Fp16Ops_l234_17 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l274_5 = 4'b0000;
    if(when_Fp16Ops_l246_5) begin
      switch_Fp16Ops_l274_5 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l247_5) begin
        switch_Fp16Ops_l274_5 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l248_5) begin
          switch_Fp16Ops_l274_5 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l249_5) begin
            switch_Fp16Ops_l274_5 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l250_5) begin
              switch_Fp16Ops_l274_5 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l251_5) begin
                switch_Fp16Ops_l274_5 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l252_5) begin
                  switch_Fp16Ops_l274_5 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l253_5) begin
                    switch_Fp16Ops_l274_5 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l254_5) begin
                      switch_Fp16Ops_l274_5 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l255_5) begin
                        switch_Fp16Ops_l274_5 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l256_5) begin
                          switch_Fp16Ops_l274_5 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l257_5) begin
                            switch_Fp16Ops_l274_5 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l258_5) begin
                              switch_Fp16Ops_l274_5 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l274_5 = 4'b0000;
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
      end
    end
  end

  assign when_Fp16Ops_l246_5 = _zz_when_Fp16Ops_l234_17[13];
  assign when_Fp16Ops_l247_5 = _zz_when_Fp16Ops_l234_17[12];
  assign when_Fp16Ops_l248_5 = _zz_when_Fp16Ops_l234_17[11];
  assign when_Fp16Ops_l249_5 = _zz_when_Fp16Ops_l234_17[10];
  assign when_Fp16Ops_l250_5 = _zz_when_Fp16Ops_l234_17[9];
  assign when_Fp16Ops_l251_5 = _zz_when_Fp16Ops_l234_17[8];
  assign when_Fp16Ops_l252_5 = _zz_when_Fp16Ops_l234_17[7];
  assign when_Fp16Ops_l253_5 = _zz_when_Fp16Ops_l234_17[6];
  assign when_Fp16Ops_l254_5 = _zz_when_Fp16Ops_l234_17[5];
  assign when_Fp16Ops_l255_5 = _zz_when_Fp16Ops_l234_17[4];
  assign when_Fp16Ops_l256_5 = _zz_when_Fp16Ops_l234_17[3];
  assign when_Fp16Ops_l257_5 = _zz_when_Fp16Ops_l234_17[2];
  assign when_Fp16Ops_l258_5 = _zz_when_Fp16Ops_l234_17[1];
  always @(*) begin
    case(switch_Fp16Ops_l274_5)
      4'b1101 : begin
        _zz_when_Fp16Ops_l300_10 = (_zz_when_Fp16Ops_l234_17 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l300_10 = _zz_when_Fp16Ops_l234_17;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l300_10 = (_zz_when_Fp16Ops_l234_17 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l300_10 = (_zz_when_Fp16Ops_l234_17 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l300_10 = (_zz_when_Fp16Ops_l234_17 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l300_10 = (_zz_when_Fp16Ops_l234_17 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l300_10 = (_zz_when_Fp16Ops_l234_17 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l300_10 = (_zz_when_Fp16Ops_l234_17 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l300_10 = (_zz_when_Fp16Ops_l234_17 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l300_10 = (_zz_when_Fp16Ops_l234_17 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l300_10 = (_zz_when_Fp16Ops_l234_17 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l300_10 = (_zz_when_Fp16Ops_l234_17 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l300_10 = (_zz_when_Fp16Ops_l234_17 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l300_10 = (_zz_when_Fp16Ops_l234_17 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l300_11 = (_zz__zz_when_Fp16Ops_l300_11 + _zz__zz_when_Fp16Ops_l300_11_2);
  assign when_Fp16Ops_l300_5 = _zz_when_Fp16Ops_l300_11[10];
  assign _zz_when_Fp16Ops_l306_5 = ($signed(_zz__zz_when_Fp16Ops_l306_5_1) + $signed(_zz__zz_when_Fp16Ops_l306_5_7));
  always @(*) begin
    if(when_Fp16Ops_l300_5) begin
      _zz_accum_fp_5_1 = 10'h0;
    end else begin
      _zz_accum_fp_5_1 = _zz_when_Fp16Ops_l300_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l306_5 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l306_5));
  assign when_Fp16Ops_l308_5 = ($signed(_zz_when_Fp16Ops_l306_5) <= $signed(8'h0));
  assign when_Fp16Ops_l174_5 = (when_Fp16Ops_l180_5 && when_Fp16Ops_l182_5);
  assign when_Fp16Ops_l184_5 = (when_Fp16Ops_l186_5 && when_Fp16Ops_l188_5);
  assign when_MacArrayV2_l240_6 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l78_58 = (activeBuf ? _zz__zz_when_Fp16Ops_l78_58 : _zz__zz_when_Fp16Ops_l78_58_1);
  assign _zz_when_Fp16Ops_l78_59 = (((_zz_when_Fp16Ops_l78_58[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l78_58[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l78_58[15],15'h0} : _zz_when_Fp16Ops_l78_58);
  assign _zz_when_Fp16Ops_l78_60 = (((act_fp16[14 : 10] == 5'h0) && (act_fp16[9 : 0] != 10'h0)) ? {act_fp16[15],15'h0} : act_fp16);
  assign _zz_when_Fp16Ops_l188_25 = (_zz_when_Fp16Ops_l78_59[15] ^ _zz_when_Fp16Ops_l78_60[15]);
  assign _zz_when_Fp16Ops_l80_56 = (_zz_when_Fp16Ops_l78_59[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_57 = (_zz_when_Fp16Ops_l78_60[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_58 = ((_zz_when_Fp16Ops_l78_59[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_59[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l80_59 = ((_zz_when_Fp16Ops_l78_60[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_60[9 : 0] == 10'h0));
  assign when_Fp16Ops_l78_14 = (((_zz_when_Fp16Ops_l78_59[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_59[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l78_60[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_60[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l78_14) begin
      _zz_when_Fp16Ops_l188_24 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l80_14) begin
        _zz_when_Fp16Ops_l188_24 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l82_14) begin
          _zz_when_Fp16Ops_l188_24 = {{_zz_when_Fp16Ops_l188_25,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l84_14) begin
            _zz_when_Fp16Ops_l188_24 = {_zz_when_Fp16Ops_l188_25,15'h0};
          end else begin
            if(when_Fp16Ops_l130_14) begin
              _zz_when_Fp16Ops_l188_24 = {{_zz_when_Fp16Ops_l188_25,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l132_14) begin
                _zz_when_Fp16Ops_l188_24 = {_zz_when_Fp16Ops_l188_25,15'h0};
              end else begin
                _zz_when_Fp16Ops_l188_24 = {{_zz_when_Fp16Ops_l188_25,_zz__zz_when_Fp16Ops_l188_24},_zz_when_Fp16Ops_l188_26};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l110_14 = ({1'b1,_zz_when_Fp16Ops_l78_59[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l78_60[9 : 0]});
  assign when_Fp16Ops_l110_14 = _zz_when_Fp16Ops_l110_14[21];
  always @(*) begin
    if(when_Fp16Ops_l110_14) begin
      _zz_when_Fp16Ops_l123_42 = _zz_when_Fp16Ops_l110_14[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l123_42 = _zz_when_Fp16Ops_l110_14[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l110_14) begin
      _zz_when_Fp16Ops_l123_43 = _zz_when_Fp16Ops_l110_14[10];
    end else begin
      _zz_when_Fp16Ops_l123_43 = _zz_when_Fp16Ops_l110_14[9];
    end
  end

  assign _zz_when_Fp16Ops_l123_44 = (_zz__zz_when_Fp16Ops_l123_44 + _zz__zz_when_Fp16Ops_l123_44_1);
  assign when_Fp16Ops_l123_14 = _zz_when_Fp16Ops_l123_44[10];
  assign _zz_when_Fp16Ops_l130_14 = ($signed(_zz__zz_when_Fp16Ops_l130_14_1) + $signed(_zz__zz_when_Fp16Ops_l130_14_13));
  always @(*) begin
    if(when_Fp16Ops_l123_14) begin
      _zz_when_Fp16Ops_l188_26 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l188_26 = _zz_when_Fp16Ops_l123_44[9 : 0];
    end
  end

  assign when_Fp16Ops_l130_14 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l130_14));
  assign when_Fp16Ops_l132_14 = ($signed(_zz_when_Fp16Ops_l130_14) <= $signed(8'h0));
  assign when_Fp16Ops_l80_14 = ((_zz_when_Fp16Ops_l80_58 && _zz_when_Fp16Ops_l80_57) || (_zz_when_Fp16Ops_l80_56 && _zz_when_Fp16Ops_l80_59));
  assign when_Fp16Ops_l82_14 = (_zz_when_Fp16Ops_l80_58 || _zz_when_Fp16Ops_l80_59);
  assign when_Fp16Ops_l84_14 = (_zz_when_Fp16Ops_l80_56 || _zz_when_Fp16Ops_l80_57);
  assign _zz_when_Fp16Ops_l186_6 = (((accum_fp_6[14 : 10] == 5'h0) && (accum_fp_6[9 : 0] != 10'h0)) ? {accum_fp_6[15],15'h0} : accum_fp_6);
  assign _zz_when_Fp16Ops_l188_27 = (((_zz_when_Fp16Ops_l188_24[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l188_24[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l188_24[15],15'h0} : _zz_when_Fp16Ops_l188_24);
  assign _zz_when_Fp16Ops_l175_12 = _zz_when_Fp16Ops_l186_6[15];
  assign _zz_when_Fp16Ops_l175_13 = _zz_when_Fp16Ops_l188_27[15];
  assign _zz_when_Fp16Ops_l215_24 = _zz_when_Fp16Ops_l186_6[14 : 10];
  assign _zz_when_Fp16Ops_l215_25 = _zz_when_Fp16Ops_l188_27[14 : 10];
  assign when_Fp16Ops_l186_6 = (_zz_when_Fp16Ops_l186_6[14 : 0] == 15'h0);
  assign when_Fp16Ops_l188_6 = (_zz_when_Fp16Ops_l188_27[14 : 0] == 15'h0);
  assign when_Fp16Ops_l180_6 = ((_zz_when_Fp16Ops_l186_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_6[9 : 0] == 10'h0));
  assign when_Fp16Ops_l182_6 = ((_zz_when_Fp16Ops_l188_27[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_27[9 : 0] == 10'h0));
  assign when_Fp16Ops_l172_6 = (((_zz_when_Fp16Ops_l186_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_6[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l188_27[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_27[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l172_6) begin
      _zz_accum_fp_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l174_6) begin
        if(when_Fp16Ops_l175_6) begin
          _zz_accum_fp_6 = 16'h7e00;
        end else begin
          _zz_accum_fp_6 = _zz_when_Fp16Ops_l186_6;
        end
      end else begin
        if(when_Fp16Ops_l180_6) begin
          _zz_accum_fp_6 = _zz_when_Fp16Ops_l186_6;
        end else begin
          if(when_Fp16Ops_l182_6) begin
            _zz_accum_fp_6 = _zz_when_Fp16Ops_l188_27;
          end else begin
            if(when_Fp16Ops_l184_6) begin
              _zz_accum_fp_6 = 16'h0;
            end else begin
              if(when_Fp16Ops_l186_6) begin
                _zz_accum_fp_6 = _zz_when_Fp16Ops_l188_27;
              end else begin
                if(when_Fp16Ops_l188_6) begin
                  _zz_accum_fp_6 = _zz_when_Fp16Ops_l186_6;
                end else begin
                  if(when_Fp16Ops_l234_6) begin
                    _zz_accum_fp_6 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l306_6) begin
                      _zz_accum_fp_6 = {{_zz_when_Fp16Ops_l226_27,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l308_6) begin
                        _zz_accum_fp_6 = {_zz_when_Fp16Ops_l226_27,15'h0};
                      end else begin
                        _zz_accum_fp_6 = {{_zz_when_Fp16Ops_l226_27,_zz__zz_accum_fp_6},_zz_accum_fp_6_1};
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

  assign when_Fp16Ops_l175_6 = (_zz_when_Fp16Ops_l175_12 != _zz_when_Fp16Ops_l175_13);
  assign _zz_when_Fp16Ops_l226_24 = {1'b1,_zz_when_Fp16Ops_l186_6[9 : 0]};
  assign _zz_when_Fp16Ops_l226_25 = {1'b1,_zz_when_Fp16Ops_l188_27[9 : 0]};
  assign _zz_when_Fp16Ops_l226_26 = ((_zz_when_Fp16Ops_l215_24 < _zz_when_Fp16Ops_l215_25) || ((_zz_when_Fp16Ops_l215_25 == _zz_when_Fp16Ops_l215_24) && (_zz_when_Fp16Ops_l226_24 < _zz_when_Fp16Ops_l226_25)));
  assign _zz_when_Fp16Ops_l226_27 = (_zz_when_Fp16Ops_l226_26 ? _zz_when_Fp16Ops_l175_13 : _zz_when_Fp16Ops_l175_12);
  assign _zz_when_Fp16Ops_l215_26 = (_zz_when_Fp16Ops_l226_26 ? _zz_when_Fp16Ops_l215_25 : _zz_when_Fp16Ops_l215_24);
  assign _zz_when_Fp16Ops_l215_27 = (_zz_when_Fp16Ops_l215_26 - (_zz_when_Fp16Ops_l226_26 ? _zz_when_Fp16Ops_l215_24 : _zz_when_Fp16Ops_l215_25));
  assign _zz_when_Fp16Ops_l234_18 = {(_zz_when_Fp16Ops_l226_26 ? _zz_when_Fp16Ops_l226_25 : _zz_when_Fp16Ops_l226_24),2'b00};
  assign when_Fp16Ops_l215_6 = (5'h0d <= _zz_when_Fp16Ops_l215_27);
  always @(*) begin
    if(when_Fp16Ops_l215_6) begin
      _zz_when_Fp16Ops_l234_19 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l234_19 = ({(_zz_when_Fp16Ops_l226_26 ? _zz_when_Fp16Ops_l226_24 : _zz_when_Fp16Ops_l226_25),2'b00} >>> _zz_when_Fp16Ops_l215_27);
    end
  end

  assign when_Fp16Ops_l226_6 = (_zz_when_Fp16Ops_l226_27 != (_zz_when_Fp16Ops_l226_26 ? _zz_when_Fp16Ops_l175_12 : _zz_when_Fp16Ops_l175_13));
  always @(*) begin
    if(when_Fp16Ops_l226_6) begin
      _zz_when_Fp16Ops_l234_20 = (_zz__zz_when_Fp16Ops_l234_20 - _zz__zz_when_Fp16Ops_l234_20_1);
    end else begin
      _zz_when_Fp16Ops_l234_20 = (_zz__zz_when_Fp16Ops_l234_20_2 + _zz__zz_when_Fp16Ops_l234_20_3);
    end
  end

  assign when_Fp16Ops_l234_6 = (_zz_when_Fp16Ops_l234_20 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l274_6 = 4'b0000;
    if(when_Fp16Ops_l246_6) begin
      switch_Fp16Ops_l274_6 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l247_6) begin
        switch_Fp16Ops_l274_6 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l248_6) begin
          switch_Fp16Ops_l274_6 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l249_6) begin
            switch_Fp16Ops_l274_6 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l250_6) begin
              switch_Fp16Ops_l274_6 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l251_6) begin
                switch_Fp16Ops_l274_6 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l252_6) begin
                  switch_Fp16Ops_l274_6 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l253_6) begin
                    switch_Fp16Ops_l274_6 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l254_6) begin
                      switch_Fp16Ops_l274_6 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l255_6) begin
                        switch_Fp16Ops_l274_6 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l256_6) begin
                          switch_Fp16Ops_l274_6 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l257_6) begin
                            switch_Fp16Ops_l274_6 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l258_6) begin
                              switch_Fp16Ops_l274_6 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l274_6 = 4'b0000;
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
      end
    end
  end

  assign when_Fp16Ops_l246_6 = _zz_when_Fp16Ops_l234_20[13];
  assign when_Fp16Ops_l247_6 = _zz_when_Fp16Ops_l234_20[12];
  assign when_Fp16Ops_l248_6 = _zz_when_Fp16Ops_l234_20[11];
  assign when_Fp16Ops_l249_6 = _zz_when_Fp16Ops_l234_20[10];
  assign when_Fp16Ops_l250_6 = _zz_when_Fp16Ops_l234_20[9];
  assign when_Fp16Ops_l251_6 = _zz_when_Fp16Ops_l234_20[8];
  assign when_Fp16Ops_l252_6 = _zz_when_Fp16Ops_l234_20[7];
  assign when_Fp16Ops_l253_6 = _zz_when_Fp16Ops_l234_20[6];
  assign when_Fp16Ops_l254_6 = _zz_when_Fp16Ops_l234_20[5];
  assign when_Fp16Ops_l255_6 = _zz_when_Fp16Ops_l234_20[4];
  assign when_Fp16Ops_l256_6 = _zz_when_Fp16Ops_l234_20[3];
  assign when_Fp16Ops_l257_6 = _zz_when_Fp16Ops_l234_20[2];
  assign when_Fp16Ops_l258_6 = _zz_when_Fp16Ops_l234_20[1];
  always @(*) begin
    case(switch_Fp16Ops_l274_6)
      4'b1101 : begin
        _zz_when_Fp16Ops_l300_12 = (_zz_when_Fp16Ops_l234_20 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l300_12 = _zz_when_Fp16Ops_l234_20;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l300_12 = (_zz_when_Fp16Ops_l234_20 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l300_12 = (_zz_when_Fp16Ops_l234_20 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l300_12 = (_zz_when_Fp16Ops_l234_20 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l300_12 = (_zz_when_Fp16Ops_l234_20 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l300_12 = (_zz_when_Fp16Ops_l234_20 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l300_12 = (_zz_when_Fp16Ops_l234_20 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l300_12 = (_zz_when_Fp16Ops_l234_20 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l300_12 = (_zz_when_Fp16Ops_l234_20 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l300_12 = (_zz_when_Fp16Ops_l234_20 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l300_12 = (_zz_when_Fp16Ops_l234_20 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l300_12 = (_zz_when_Fp16Ops_l234_20 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l300_12 = (_zz_when_Fp16Ops_l234_20 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l300_13 = (_zz__zz_when_Fp16Ops_l300_13 + _zz__zz_when_Fp16Ops_l300_13_2);
  assign when_Fp16Ops_l300_6 = _zz_when_Fp16Ops_l300_13[10];
  assign _zz_when_Fp16Ops_l306_6 = ($signed(_zz__zz_when_Fp16Ops_l306_6_1) + $signed(_zz__zz_when_Fp16Ops_l306_6_7));
  always @(*) begin
    if(when_Fp16Ops_l300_6) begin
      _zz_accum_fp_6_1 = 10'h0;
    end else begin
      _zz_accum_fp_6_1 = _zz_when_Fp16Ops_l300_13[9 : 0];
    end
  end

  assign when_Fp16Ops_l306_6 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l306_6));
  assign when_Fp16Ops_l308_6 = ($signed(_zz_when_Fp16Ops_l306_6) <= $signed(8'h0));
  assign when_Fp16Ops_l174_6 = (when_Fp16Ops_l180_6 && when_Fp16Ops_l182_6);
  assign when_Fp16Ops_l184_6 = (when_Fp16Ops_l186_6 && when_Fp16Ops_l188_6);
  assign when_MacArrayV2_l240_7 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l78_61 = (activeBuf ? _zz__zz_when_Fp16Ops_l78_61 : _zz__zz_when_Fp16Ops_l78_61_1);
  assign _zz_when_Fp16Ops_l78_62 = (((_zz_when_Fp16Ops_l78_61[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l78_61[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l78_61[15],15'h0} : _zz_when_Fp16Ops_l78_61);
  assign _zz_when_Fp16Ops_l78_63 = (((act_fp16[14 : 10] == 5'h0) && (act_fp16[9 : 0] != 10'h0)) ? {act_fp16[15],15'h0} : act_fp16);
  assign _zz_when_Fp16Ops_l188_29 = (_zz_when_Fp16Ops_l78_62[15] ^ _zz_when_Fp16Ops_l78_63[15]);
  assign _zz_when_Fp16Ops_l80_60 = (_zz_when_Fp16Ops_l78_62[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_61 = (_zz_when_Fp16Ops_l78_63[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l80_62 = ((_zz_when_Fp16Ops_l78_62[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_62[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l80_63 = ((_zz_when_Fp16Ops_l78_63[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_63[9 : 0] == 10'h0));
  assign when_Fp16Ops_l78_15 = (((_zz_when_Fp16Ops_l78_62[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_62[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l78_63[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l78_63[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l78_15) begin
      _zz_when_Fp16Ops_l188_28 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l80_15) begin
        _zz_when_Fp16Ops_l188_28 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l82_15) begin
          _zz_when_Fp16Ops_l188_28 = {{_zz_when_Fp16Ops_l188_29,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l84_15) begin
            _zz_when_Fp16Ops_l188_28 = {_zz_when_Fp16Ops_l188_29,15'h0};
          end else begin
            if(when_Fp16Ops_l130_15) begin
              _zz_when_Fp16Ops_l188_28 = {{_zz_when_Fp16Ops_l188_29,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l132_15) begin
                _zz_when_Fp16Ops_l188_28 = {_zz_when_Fp16Ops_l188_29,15'h0};
              end else begin
                _zz_when_Fp16Ops_l188_28 = {{_zz_when_Fp16Ops_l188_29,_zz__zz_when_Fp16Ops_l188_28},_zz_when_Fp16Ops_l188_30};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l110_15 = ({1'b1,_zz_when_Fp16Ops_l78_62[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l78_63[9 : 0]});
  assign when_Fp16Ops_l110_15 = _zz_when_Fp16Ops_l110_15[21];
  always @(*) begin
    if(when_Fp16Ops_l110_15) begin
      _zz_when_Fp16Ops_l123_45 = _zz_when_Fp16Ops_l110_15[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l123_45 = _zz_when_Fp16Ops_l110_15[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l110_15) begin
      _zz_when_Fp16Ops_l123_46 = _zz_when_Fp16Ops_l110_15[10];
    end else begin
      _zz_when_Fp16Ops_l123_46 = _zz_when_Fp16Ops_l110_15[9];
    end
  end

  assign _zz_when_Fp16Ops_l123_47 = (_zz__zz_when_Fp16Ops_l123_47 + _zz__zz_when_Fp16Ops_l123_47_1);
  assign when_Fp16Ops_l123_15 = _zz_when_Fp16Ops_l123_47[10];
  assign _zz_when_Fp16Ops_l130_15 = ($signed(_zz__zz_when_Fp16Ops_l130_15) + $signed(_zz__zz_when_Fp16Ops_l130_15_12));
  always @(*) begin
    if(when_Fp16Ops_l123_15) begin
      _zz_when_Fp16Ops_l188_30 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l188_30 = _zz_when_Fp16Ops_l123_47[9 : 0];
    end
  end

  assign when_Fp16Ops_l130_15 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l130_15));
  assign when_Fp16Ops_l132_15 = ($signed(_zz_when_Fp16Ops_l130_15) <= $signed(8'h0));
  assign when_Fp16Ops_l80_15 = ((_zz_when_Fp16Ops_l80_62 && _zz_when_Fp16Ops_l80_61) || (_zz_when_Fp16Ops_l80_60 && _zz_when_Fp16Ops_l80_63));
  assign when_Fp16Ops_l82_15 = (_zz_when_Fp16Ops_l80_62 || _zz_when_Fp16Ops_l80_63);
  assign when_Fp16Ops_l84_15 = (_zz_when_Fp16Ops_l80_60 || _zz_when_Fp16Ops_l80_61);
  assign _zz_when_Fp16Ops_l186_7 = (((accum_fp_7[14 : 10] == 5'h0) && (accum_fp_7[9 : 0] != 10'h0)) ? {accum_fp_7[15],15'h0} : accum_fp_7);
  assign _zz_when_Fp16Ops_l188_31 = (((_zz_when_Fp16Ops_l188_28[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l188_28[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l188_28[15],15'h0} : _zz_when_Fp16Ops_l188_28);
  assign _zz_when_Fp16Ops_l175_14 = _zz_when_Fp16Ops_l186_7[15];
  assign _zz_when_Fp16Ops_l175_15 = _zz_when_Fp16Ops_l188_31[15];
  assign _zz_when_Fp16Ops_l215_28 = _zz_when_Fp16Ops_l186_7[14 : 10];
  assign _zz_when_Fp16Ops_l215_29 = _zz_when_Fp16Ops_l188_31[14 : 10];
  assign when_Fp16Ops_l186_7 = (_zz_when_Fp16Ops_l186_7[14 : 0] == 15'h0);
  assign when_Fp16Ops_l188_7 = (_zz_when_Fp16Ops_l188_31[14 : 0] == 15'h0);
  assign when_Fp16Ops_l180_7 = ((_zz_when_Fp16Ops_l186_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l182_7 = ((_zz_when_Fp16Ops_l188_31[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_31[9 : 0] == 10'h0));
  assign when_Fp16Ops_l172_7 = (((_zz_when_Fp16Ops_l186_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_7[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l188_31[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_31[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l172_7) begin
      _zz_accum_fp_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l174_7) begin
        if(when_Fp16Ops_l175_7) begin
          _zz_accum_fp_7 = 16'h7e00;
        end else begin
          _zz_accum_fp_7 = _zz_when_Fp16Ops_l186_7;
        end
      end else begin
        if(when_Fp16Ops_l180_7) begin
          _zz_accum_fp_7 = _zz_when_Fp16Ops_l186_7;
        end else begin
          if(when_Fp16Ops_l182_7) begin
            _zz_accum_fp_7 = _zz_when_Fp16Ops_l188_31;
          end else begin
            if(when_Fp16Ops_l184_7) begin
              _zz_accum_fp_7 = 16'h0;
            end else begin
              if(when_Fp16Ops_l186_7) begin
                _zz_accum_fp_7 = _zz_when_Fp16Ops_l188_31;
              end else begin
                if(when_Fp16Ops_l188_7) begin
                  _zz_accum_fp_7 = _zz_when_Fp16Ops_l186_7;
                end else begin
                  if(when_Fp16Ops_l234_7) begin
                    _zz_accum_fp_7 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l306_7) begin
                      _zz_accum_fp_7 = {{_zz_when_Fp16Ops_l226_31,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l308_7) begin
                        _zz_accum_fp_7 = {_zz_when_Fp16Ops_l226_31,15'h0};
                      end else begin
                        _zz_accum_fp_7 = {{_zz_when_Fp16Ops_l226_31,_zz__zz_accum_fp_7},_zz_accum_fp_7_1};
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

  assign when_Fp16Ops_l175_7 = (_zz_when_Fp16Ops_l175_14 != _zz_when_Fp16Ops_l175_15);
  assign _zz_when_Fp16Ops_l226_28 = {1'b1,_zz_when_Fp16Ops_l186_7[9 : 0]};
  assign _zz_when_Fp16Ops_l226_29 = {1'b1,_zz_when_Fp16Ops_l188_31[9 : 0]};
  assign _zz_when_Fp16Ops_l226_30 = ((_zz_when_Fp16Ops_l215_28 < _zz_when_Fp16Ops_l215_29) || ((_zz_when_Fp16Ops_l215_29 == _zz_when_Fp16Ops_l215_28) && (_zz_when_Fp16Ops_l226_28 < _zz_when_Fp16Ops_l226_29)));
  assign _zz_when_Fp16Ops_l226_31 = (_zz_when_Fp16Ops_l226_30 ? _zz_when_Fp16Ops_l175_15 : _zz_when_Fp16Ops_l175_14);
  assign _zz_when_Fp16Ops_l215_30 = (_zz_when_Fp16Ops_l226_30 ? _zz_when_Fp16Ops_l215_29 : _zz_when_Fp16Ops_l215_28);
  assign _zz_when_Fp16Ops_l215_31 = (_zz_when_Fp16Ops_l215_30 - (_zz_when_Fp16Ops_l226_30 ? _zz_when_Fp16Ops_l215_28 : _zz_when_Fp16Ops_l215_29));
  assign _zz_when_Fp16Ops_l234_21 = {(_zz_when_Fp16Ops_l226_30 ? _zz_when_Fp16Ops_l226_29 : _zz_when_Fp16Ops_l226_28),2'b00};
  assign when_Fp16Ops_l215_7 = (5'h0d <= _zz_when_Fp16Ops_l215_31);
  always @(*) begin
    if(when_Fp16Ops_l215_7) begin
      _zz_when_Fp16Ops_l234_22 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l234_22 = ({(_zz_when_Fp16Ops_l226_30 ? _zz_when_Fp16Ops_l226_28 : _zz_when_Fp16Ops_l226_29),2'b00} >>> _zz_when_Fp16Ops_l215_31);
    end
  end

  assign when_Fp16Ops_l226_7 = (_zz_when_Fp16Ops_l226_31 != (_zz_when_Fp16Ops_l226_30 ? _zz_when_Fp16Ops_l175_14 : _zz_when_Fp16Ops_l175_15));
  always @(*) begin
    if(when_Fp16Ops_l226_7) begin
      _zz_when_Fp16Ops_l234_23 = (_zz__zz_when_Fp16Ops_l234_23 - _zz__zz_when_Fp16Ops_l234_23_1);
    end else begin
      _zz_when_Fp16Ops_l234_23 = (_zz__zz_when_Fp16Ops_l234_23_2 + _zz__zz_when_Fp16Ops_l234_23_3);
    end
  end

  assign when_Fp16Ops_l234_7 = (_zz_when_Fp16Ops_l234_23 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l274_7 = 4'b0000;
    if(when_Fp16Ops_l246_7) begin
      switch_Fp16Ops_l274_7 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l247_7) begin
        switch_Fp16Ops_l274_7 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l248_7) begin
          switch_Fp16Ops_l274_7 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l249_7) begin
            switch_Fp16Ops_l274_7 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l250_7) begin
              switch_Fp16Ops_l274_7 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l251_7) begin
                switch_Fp16Ops_l274_7 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l252_7) begin
                  switch_Fp16Ops_l274_7 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l253_7) begin
                    switch_Fp16Ops_l274_7 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l254_7) begin
                      switch_Fp16Ops_l274_7 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l255_7) begin
                        switch_Fp16Ops_l274_7 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l256_7) begin
                          switch_Fp16Ops_l274_7 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l257_7) begin
                            switch_Fp16Ops_l274_7 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l258_7) begin
                              switch_Fp16Ops_l274_7 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l274_7 = 4'b0000;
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
      end
    end
  end

  assign when_Fp16Ops_l246_7 = _zz_when_Fp16Ops_l234_23[13];
  assign when_Fp16Ops_l247_7 = _zz_when_Fp16Ops_l234_23[12];
  assign when_Fp16Ops_l248_7 = _zz_when_Fp16Ops_l234_23[11];
  assign when_Fp16Ops_l249_7 = _zz_when_Fp16Ops_l234_23[10];
  assign when_Fp16Ops_l250_7 = _zz_when_Fp16Ops_l234_23[9];
  assign when_Fp16Ops_l251_7 = _zz_when_Fp16Ops_l234_23[8];
  assign when_Fp16Ops_l252_7 = _zz_when_Fp16Ops_l234_23[7];
  assign when_Fp16Ops_l253_7 = _zz_when_Fp16Ops_l234_23[6];
  assign when_Fp16Ops_l254_7 = _zz_when_Fp16Ops_l234_23[5];
  assign when_Fp16Ops_l255_7 = _zz_when_Fp16Ops_l234_23[4];
  assign when_Fp16Ops_l256_7 = _zz_when_Fp16Ops_l234_23[3];
  assign when_Fp16Ops_l257_7 = _zz_when_Fp16Ops_l234_23[2];
  assign when_Fp16Ops_l258_7 = _zz_when_Fp16Ops_l234_23[1];
  always @(*) begin
    case(switch_Fp16Ops_l274_7)
      4'b1101 : begin
        _zz_when_Fp16Ops_l300_14 = (_zz_when_Fp16Ops_l234_23 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l300_14 = _zz_when_Fp16Ops_l234_23;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l300_14 = (_zz_when_Fp16Ops_l234_23 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l300_14 = (_zz_when_Fp16Ops_l234_23 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l300_14 = (_zz_when_Fp16Ops_l234_23 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l300_14 = (_zz_when_Fp16Ops_l234_23 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l300_14 = (_zz_when_Fp16Ops_l234_23 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l300_14 = (_zz_when_Fp16Ops_l234_23 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l300_14 = (_zz_when_Fp16Ops_l234_23 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l300_14 = (_zz_when_Fp16Ops_l234_23 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l300_14 = (_zz_when_Fp16Ops_l234_23 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l300_14 = (_zz_when_Fp16Ops_l234_23 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l300_14 = (_zz_when_Fp16Ops_l234_23 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l300_14 = (_zz_when_Fp16Ops_l234_23 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l300_15 = (_zz__zz_when_Fp16Ops_l300_15 + _zz__zz_when_Fp16Ops_l300_15_2);
  assign when_Fp16Ops_l300_7 = _zz_when_Fp16Ops_l300_15[10];
  assign _zz_when_Fp16Ops_l306_7 = ($signed(_zz__zz_when_Fp16Ops_l306_7_1) + $signed(_zz__zz_when_Fp16Ops_l306_7_7));
  always @(*) begin
    if(when_Fp16Ops_l300_7) begin
      _zz_accum_fp_7_1 = 10'h0;
    end else begin
      _zz_accum_fp_7_1 = _zz_when_Fp16Ops_l300_15[9 : 0];
    end
  end

  assign when_Fp16Ops_l306_7 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l306_7));
  assign when_Fp16Ops_l308_7 = ($signed(_zz_when_Fp16Ops_l306_7) <= $signed(8'h0));
  assign when_Fp16Ops_l174_7 = (when_Fp16Ops_l180_7 && when_Fp16Ops_l182_7);
  assign when_Fp16Ops_l184_7 = (when_Fp16Ops_l186_7 && when_Fp16Ops_l188_7);
  assign when_MacArrayV2_l254 = (colCnt == 3'b111);
  assign when_MacArrayV2_l257 = (14'h0 < kRemain);
  assign when_MacArrayV2_l286 = (lat_mode == MODE_FP16);
  assign when_MacArrayV2_l286_1 = (lat_mode == MODE_FP16);
  assign when_MacArrayV2_l286_2 = (lat_mode == MODE_FP16);
  assign when_MacArrayV2_l286_3 = (lat_mode == MODE_FP16);
  assign when_MacArrayV2_l286_4 = (lat_mode == MODE_FP16);
  assign when_MacArrayV2_l286_5 = (lat_mode == MODE_FP16);
  assign when_MacArrayV2_l286_6 = (lat_mode == MODE_FP16);
  assign when_MacArrayV2_l286_7 = (lat_mode == MODE_FP16);
  assign when_MacArrayV2_l293 = ((lat_mode == MODE_FP16) && (! lat_outmode));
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
      accum_fp_0 <= 16'h0;
      accum_fp_1 <= 16'h0;
      accum_fp_2 <= 16'h0;
      accum_fp_3 <= 16'h0;
      accum_fp_4 <= 16'h0;
      accum_fp_5 <= 16'h0;
      accum_fp_6 <= 16'h0;
      accum_fp_7 <= 16'h0;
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
            if(when_MacArrayV2_l190) begin
              accum_int_0 <= 32'h0;
              accum_fp_0 <= 16'h0;
              accum_int_1 <= 32'h0;
              accum_fp_1 <= 16'h0;
              accum_int_2 <= 32'h0;
              accum_fp_2 <= 16'h0;
              accum_int_3 <= 32'h0;
              accum_fp_3 <= 16'h0;
              accum_int_4 <= 32'h0;
              accum_fp_4 <= 16'h0;
              accum_int_5 <= 32'h0;
              accum_fp_5 <= 16'h0;
              accum_int_6 <= 32'h0;
              accum_fp_6 <= 16'h0;
              accum_int_7 <= 32'h0;
              accum_fp_7 <= 16'h0;
            end
            rowCnt <= 3'b000;
            state_1 <= State_LOAD_WEIGHT;
            busy_reg <= 1'b1;
          end
        end
        State_LOAD_WEIGHT : begin
          busy_reg <= 1'b1;
          if(when_MacArrayV2_l209) begin
            if(when_MacArrayV2_l211) begin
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
            if(when_MacArrayV2_l218) begin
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
          if(when_MacArrayV2_l209_1) begin
            if(when_MacArrayV2_l211_1) begin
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
            if(when_MacArrayV2_l218_1) begin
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
          if(when_MacArrayV2_l209_2) begin
            if(when_MacArrayV2_l211_2) begin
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
            if(when_MacArrayV2_l218_2) begin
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
          if(when_MacArrayV2_l209_3) begin
            if(when_MacArrayV2_l211_3) begin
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
            if(when_MacArrayV2_l218_3) begin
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
          if(when_MacArrayV2_l209_4) begin
            if(when_MacArrayV2_l211_4) begin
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
            if(when_MacArrayV2_l218_4) begin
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
          if(when_MacArrayV2_l209_5) begin
            if(when_MacArrayV2_l211_5) begin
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
            if(when_MacArrayV2_l218_5) begin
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
          if(when_MacArrayV2_l209_6) begin
            if(when_MacArrayV2_l211_6) begin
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
            if(when_MacArrayV2_l218_6) begin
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
          if(when_MacArrayV2_l209_7) begin
            if(when_MacArrayV2_l211_7) begin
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
            if(when_MacArrayV2_l218_7) begin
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
          if(when_MacArrayV2_l226) begin
            rowCnt <= 3'b000;
            colCnt <= 3'b000;
            state_1 <= State_COMPUTE;
          end else begin
            rowCnt <= (rowCnt + 3'b001);
          end
        end
        State_COMPUTE : begin
          busy_reg <= 1'b1;
          if(when_MacArrayV2_l240) begin
            accum_fp_0 <= _zz_accum_fp_0;
          end else begin
            accum_int_0 <= ($signed(accum_int_0) + $signed(_zz_accum_int_0));
          end
          if(when_MacArrayV2_l240_1) begin
            accum_fp_1 <= _zz_accum_fp_1;
          end else begin
            accum_int_1 <= ($signed(accum_int_1) + $signed(_zz_accum_int_1));
          end
          if(when_MacArrayV2_l240_2) begin
            accum_fp_2 <= _zz_accum_fp_2;
          end else begin
            accum_int_2 <= ($signed(accum_int_2) + $signed(_zz_accum_int_2));
          end
          if(when_MacArrayV2_l240_3) begin
            accum_fp_3 <= _zz_accum_fp_3;
          end else begin
            accum_int_3 <= ($signed(accum_int_3) + $signed(_zz_accum_int_3));
          end
          if(when_MacArrayV2_l240_4) begin
            accum_fp_4 <= _zz_accum_fp_4;
          end else begin
            accum_int_4 <= ($signed(accum_int_4) + $signed(_zz_accum_int_4));
          end
          if(when_MacArrayV2_l240_5) begin
            accum_fp_5 <= _zz_accum_fp_5;
          end else begin
            accum_int_5 <= ($signed(accum_int_5) + $signed(_zz_accum_int_5));
          end
          if(when_MacArrayV2_l240_6) begin
            accum_fp_6 <= _zz_accum_fp_6;
          end else begin
            accum_int_6 <= ($signed(accum_int_6) + $signed(_zz_accum_int_6));
          end
          if(when_MacArrayV2_l240_7) begin
            accum_fp_7 <= _zz_accum_fp_7;
          end else begin
            accum_int_7 <= ($signed(accum_int_7) + $signed(_zz_accum_int_7));
          end
          if(when_MacArrayV2_l254) begin
            colCnt <= 3'b000;
            if(when_MacArrayV2_l257) begin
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
          if(when_MacArrayV2_l286) begin
            result_raw_reg_0 <= {16'h0,accum_fp_0};
          end else begin
            result_raw_reg_0 <= accum_int_0;
          end
          if(when_MacArrayV2_l286_1) begin
            result_raw_reg_1 <= {16'h0,accum_fp_1};
          end else begin
            result_raw_reg_1 <= accum_int_1;
          end
          if(when_MacArrayV2_l286_2) begin
            result_raw_reg_2 <= {16'h0,accum_fp_2};
          end else begin
            result_raw_reg_2 <= accum_int_2;
          end
          if(when_MacArrayV2_l286_3) begin
            result_raw_reg_3 <= {16'h0,accum_fp_3};
          end else begin
            result_raw_reg_3 <= accum_int_3;
          end
          if(when_MacArrayV2_l286_4) begin
            result_raw_reg_4 <= {16'h0,accum_fp_4};
          end else begin
            result_raw_reg_4 <= accum_int_4;
          end
          if(when_MacArrayV2_l286_5) begin
            result_raw_reg_5 <= {16'h0,accum_fp_5};
          end else begin
            result_raw_reg_5 <= accum_int_5;
          end
          if(when_MacArrayV2_l286_6) begin
            result_raw_reg_6 <= {16'h0,accum_fp_6};
          end else begin
            result_raw_reg_6 <= accum_int_6;
          end
          if(when_MacArrayV2_l286_7) begin
            result_raw_reg_7 <= {16'h0,accum_fp_7};
          end else begin
            result_raw_reg_7 <= accum_int_7;
          end
          if(when_MacArrayV2_l293) begin
            result_fp16_reg_0 <= accum_fp_0;
            result_fp16_reg_1 <= accum_fp_1;
            result_fp16_reg_2 <= accum_fp_2;
            result_fp16_reg_3 <= accum_fp_3;
            result_fp16_reg_4 <= accum_fp_4;
            result_fp16_reg_5 <= accum_fp_5;
            result_fp16_reg_6 <= accum_fp_6;
            result_fp16_reg_7 <= accum_fp_7;
          end
          done_reg <= 1'b1;
          state_1 <= State_IDLE;
        end
      endcase
    end
  end


endmodule
