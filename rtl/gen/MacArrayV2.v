// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : MacArrayV2
// Git hash  : 8ca1c9ed2fc6fcd70ae582b32452ee872ad2a9a9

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
  wire       [31:0]   _zz__zz_when_Fp16Ops_l400;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_2_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_2_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_3_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_3_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_4;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_4_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_4_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l400_2_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_2_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l400_2_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_5;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_5_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_5_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_5_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_2_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l125_2_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_7;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_10;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_11;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_13;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_14;
  wire       [4:0]    _zz__zz_dequant_fp16_0;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l400_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_8;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_8_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_8_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_9;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_9_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_9_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_10;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_10_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_10_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l400_5_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_5_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l400_5_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_11;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_11_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_11_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_11_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_5;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_5_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l125_5_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_1_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_1_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_1_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_1_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_1_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_1_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_1_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_1_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_1_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_1_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_1_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_1_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_1_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_1_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_1_15;
  wire       [4:0]    _zz__zz_dequant_fp16_1;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l400_6;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_14;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_14_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_14_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_15;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_15_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_15_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_16;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_16_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_16_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_8;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l400_8_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_8_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l400_8_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_17;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_17_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_17_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_17_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_8;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_8_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l125_8_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_2_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_2_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_2_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_2_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_2_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_2_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_2_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_2_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_2_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_2_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_2_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_2_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_2_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_2_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_2_15;
  wire       [4:0]    _zz__zz_dequant_fp16_2;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l400_9;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_20;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_20_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_20_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_21;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_21_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_21_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_22;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_22_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_22_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_11;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l400_11_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_11_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l400_11_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_23;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_23_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_23_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_23_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_11;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_11_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l125_11_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_3_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_3_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_3_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_3_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_3_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_3_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_3_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_3_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_3_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_3_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_3_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_3_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_3_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_3_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_3_15;
  wire       [4:0]    _zz__zz_dequant_fp16_3;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l400_12;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_26;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_26_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_26_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_27;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_27_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_27_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_28;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_28_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_28_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_14;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l400_14_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_14_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l400_14_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_29;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_29_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_29_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_29_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_14;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_14_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l125_14_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_4_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_4_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_4_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_4_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_4_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_4_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_4_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_4_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_4_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_4_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_4_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_4_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_4_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_4_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_4_15;
  wire       [4:0]    _zz__zz_dequant_fp16_4;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l400_15;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_32;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_32_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_32_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_33;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_33_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_33_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_34;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_34_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_34_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_17;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l400_17_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_17_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l400_17_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_35;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_35_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_35_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_35_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_17;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_17_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l125_17_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_5_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_5_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_5_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_5_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_5_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_5_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_5_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_5_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_5_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_5_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_5_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_5_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_5_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_5_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_5_15;
  wire       [4:0]    _zz__zz_dequant_fp16_5;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l400_18;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_38;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_38_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_38_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_39;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_39_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_39_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_40;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_40_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_40_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_20;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l400_20_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_20_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l400_20_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_41;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_41_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_41_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_41_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_20;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_20_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l125_20_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_6_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_6_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_6_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_6_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_6_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_6_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_6_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_6_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_6_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_6_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_6_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_6_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_6_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_6_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_6_15;
  wire       [4:0]    _zz__zz_dequant_fp16_6;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l400_21;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_44;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_44_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_44_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_45;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_45_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_45_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_46;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_46_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_46_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_23;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l400_23_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_23_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l400_23_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_47;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_47_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_47_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_47_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_23;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_23_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l125_23_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_7_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_7_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_7_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_7_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_7_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_7_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_7_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_7_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_7_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_7_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_7_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_7_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_7_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_7_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_7_15;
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
  reg        [15:0]   _zz__zz_when_Fp16Ops_l80_40;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l80_40_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_26;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_26_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l125_26_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_8_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_8_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_8_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_8_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_8_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_8_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_8_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_8_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_8_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_8_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_8_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_8_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_8_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_8_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_8_15;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l473;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l534_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_2_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_2_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_2_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_5_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_5_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_6;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_6_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_6_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_9;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_9_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_9_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_10;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_10_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_10_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_10_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_10_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_10_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_10_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_10_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_10_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_1_1;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l626_1_2;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_1_3;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l626_1_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l632_8;
  wire       [7:0]    _zz__zz_accum_fp_0;
  wire       [31:0]   _zz_accum_int_0;
  wire       [63:0]   _zz_accum_int_0_1;
  wire       [31:0]   _zz_accum_int_0_2;
  wire       [7:0]    _zz_accum_int_0_3;
  reg        [7:0]    _zz_accum_int_0_4;
  reg        [7:0]    _zz_accum_int_0_5;
  wire       [31:0]   _zz_accum_int_0_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l80_43;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l80_43_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_29;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_29_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l125_29_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_9_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_9_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_9_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_9_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_9_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_9_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_9_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_9_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_9_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_9_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_9_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_9_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_9_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_9_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_9_15;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l473_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l534_3;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_5;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_5_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_5_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_5_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_16;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_16_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_16_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_17;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_17_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_17_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_20;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_20_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_20_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_21;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_21_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_21_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_21_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_21_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_21_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_21_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_21_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_21_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_2_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_2_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_2_3;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_2_4;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_3_1;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l626_3_2;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_3_3;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l626_3_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_1_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_1_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_1_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_1_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_1_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_1_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_1_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_1_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l632_1_9;
  wire       [7:0]    _zz__zz_accum_fp_1;
  wire       [31:0]   _zz_accum_int_1;
  wire       [63:0]   _zz_accum_int_1_1;
  wire       [31:0]   _zz_accum_int_1_2;
  wire       [7:0]    _zz_accum_int_1_3;
  reg        [7:0]    _zz_accum_int_1_4;
  reg        [7:0]    _zz_accum_int_1_5;
  wire       [31:0]   _zz_accum_int_1_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l80_46;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l80_46_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_32;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_32_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l125_32_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_10_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_10_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_10_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_10_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_10_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_10_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_10_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_10_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_10_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_10_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_10_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_10_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_10_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_10_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_10_15;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l473_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l534_5;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_8;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_8_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_8_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_8_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_27;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_27_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_27_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_28;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_28_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_28_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_31;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_31_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_31_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_32;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_32_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_32_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_32_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_32_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_32_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_32_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_32_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_32_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_4;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_4_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_4_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_4_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_5;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l626_5_1;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_5_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l626_5_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_2_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_2_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_2_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_2_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_2_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_2_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_2_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_2_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l632_2_9;
  wire       [7:0]    _zz__zz_accum_fp_2;
  wire       [31:0]   _zz_accum_int_2;
  wire       [63:0]   _zz_accum_int_2_1;
  wire       [31:0]   _zz_accum_int_2_2;
  wire       [7:0]    _zz_accum_int_2_3;
  reg        [7:0]    _zz_accum_int_2_4;
  reg        [7:0]    _zz_accum_int_2_5;
  wire       [31:0]   _zz_accum_int_2_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l80_49;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l80_49_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_35;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_35_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l125_35_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_11_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_11_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_11_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_11_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_11_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_11_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_11_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_11_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_11_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_11_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_11_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_11_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_11_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_11_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_11_15;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l473_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l534_7;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_11;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_11_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_11_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_11_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_38;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_38_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_38_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_39;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_39_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_39_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_42;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_42_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_42_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_43;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_43_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_43_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_43_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_43_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_43_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_43_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_43_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_43_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_6_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_6_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_6_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_7;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l626_7_1;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_7_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l626_7_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_3_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_3_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_3_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_3_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_3_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_3_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_3_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_3_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l632_3_9;
  wire       [7:0]    _zz__zz_accum_fp_3;
  wire       [31:0]   _zz_accum_int_3;
  wire       [63:0]   _zz_accum_int_3_1;
  wire       [31:0]   _zz_accum_int_3_2;
  wire       [7:0]    _zz_accum_int_3_3;
  reg        [7:0]    _zz_accum_int_3_4;
  reg        [7:0]    _zz_accum_int_3_5;
  wire       [31:0]   _zz_accum_int_3_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l80_52;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l80_52_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_38;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_38_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l125_38_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_12_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_12_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_12_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_12_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_12_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_12_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_12_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_12_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_12_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_12_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_12_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_12_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_12_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_12_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_12_15;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l473_20;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l534_9;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_14;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_14_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_14_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_14_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_49;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_49_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_49_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_50;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_50_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_50_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_53;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_53_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_53_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_54;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_54_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_54_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_54_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_54_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_54_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_54_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_54_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_54_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_8;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_8_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_8_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_8_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_9;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l626_9_1;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_9_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l626_9_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_4_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_4_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_4_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_4_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_4_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_4_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_4_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_4_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l632_4_9;
  wire       [7:0]    _zz__zz_accum_fp_4;
  wire       [31:0]   _zz_accum_int_4;
  wire       [63:0]   _zz_accum_int_4_1;
  wire       [31:0]   _zz_accum_int_4_2;
  wire       [7:0]    _zz_accum_int_4_3;
  reg        [7:0]    _zz_accum_int_4_4;
  reg        [7:0]    _zz_accum_int_4_5;
  wire       [31:0]   _zz_accum_int_4_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l80_55;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l80_55_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_41;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_41_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l125_41_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_13_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_13_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_13_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_13_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_13_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_13_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_13_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_13_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_13_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_13_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_13_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_13_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_13_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_13_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_13_15;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l473_25;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l534_11;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_17;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_17_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_17_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_17_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_60;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_60_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_60_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_61;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_61_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_61_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_64;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_64_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_64_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_65;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_65_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_65_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_65_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_65_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_65_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_65_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_65_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_65_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_10;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_10_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_10_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_10_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_11;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l626_11_1;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_11_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l626_11_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_5_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_5_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_5_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_5_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_5_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_5_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_5_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_5_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l632_5_9;
  wire       [7:0]    _zz__zz_accum_fp_5;
  wire       [31:0]   _zz_accum_int_5;
  wire       [63:0]   _zz_accum_int_5_1;
  wire       [31:0]   _zz_accum_int_5_2;
  wire       [7:0]    _zz_accum_int_5_3;
  reg        [7:0]    _zz_accum_int_5_4;
  reg        [7:0]    _zz_accum_int_5_5;
  wire       [31:0]   _zz_accum_int_5_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l80_58;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l80_58_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_44;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_44_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l125_44_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_14_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_14_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_14_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_14_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_14_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_14_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_14_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_14_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_14_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_14_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_14_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_14_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_14_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_14_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_14_15;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l473_30;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l534_13;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_20;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_20_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_20_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_20_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_71;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_71_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_71_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_72;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_72_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_72_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_75;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_75_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_75_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_76;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_76_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_76_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_76_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_76_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_76_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_76_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_76_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_76_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_12;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_12_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_12_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_12_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_13;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l626_13_1;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_13_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l626_13_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_6_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_6_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_6_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_6_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_6_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_6_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_6_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_6_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l632_6_9;
  wire       [7:0]    _zz__zz_accum_fp_6;
  wire       [31:0]   _zz_accum_int_6;
  wire       [63:0]   _zz_accum_int_6_1;
  wire       [31:0]   _zz_accum_int_6_2;
  wire       [7:0]    _zz_accum_int_6_3;
  reg        [7:0]    _zz_accum_int_6_4;
  reg        [7:0]    _zz_accum_int_6_5;
  wire       [31:0]   _zz_accum_int_6_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l80_61;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l80_61_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_47;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_47_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l125_47_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_15_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_15_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_15_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_15_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_15_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_15_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_15_7;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l132_15_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_15_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_15_10;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_15_11;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_15_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l132_15_13;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l132_15_14;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l473_35;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l534_15;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_23;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_23_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_23_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_23_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_82;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_82_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_82_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_83;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_83_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_83_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_86;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_86_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_86_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_87;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_87_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_87_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_87_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_87_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_87_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_87_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_87_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_87_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_14;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_14_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_14_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_14_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_15;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l626_15_1;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_15_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l626_15_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_7_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_7_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_7_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_7_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_7_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_7_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_7_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_7_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l632_7_9;
  wire       [7:0]    _zz__zz_accum_fp_7;
  wire       [31:0]   _zz_accum_int_7;
  wire       [63:0]   _zz_accum_int_7_1;
  wire       [31:0]   _zz_accum_int_7_2;
  wire       [7:0]    _zz_accum_int_7_3;
  reg        [7:0]    _zz_accum_int_7_4;
  reg        [7:0]    _zz_accum_int_7_5;
  wire       [31:0]   _zz_accum_int_7_6;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l682_1_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_1_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l682_1_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_4;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l688_5;
  wire       [4:0]    _zz__zz_result_raw_reg_0;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l682_3_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_3_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l682_3_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_1_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_1_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_1_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_1_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_1_5;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l688_1_6;
  wire       [4:0]    _zz__zz_result_raw_reg_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l682_5_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_5_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l682_5_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_2_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_2_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_2_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_2_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_2_5;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l688_2_6;
  wire       [4:0]    _zz__zz_result_raw_reg_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l682_7_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_7_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l682_7_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_3_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_3_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_3_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_3_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_3_5;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l688_3_6;
  wire       [4:0]    _zz__zz_result_raw_reg_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l682_9_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_9_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l682_9_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_4_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_4_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_4_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_4_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_4_5;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l688_4_6;
  wire       [4:0]    _zz__zz_result_raw_reg_4;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_11;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l682_11_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_11_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l682_11_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_5_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_5_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_5_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_5_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_5_5;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l688_5_6;
  wire       [4:0]    _zz__zz_result_raw_reg_5;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l682_13_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_13_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l682_13_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_6_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_6_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_6_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_6_4;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l688_6_5;
  wire       [4:0]    _zz__zz_result_raw_reg_6;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_15;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l682_15_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_15_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l682_15_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_7_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_7_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_7_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_7_4;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l688_7_5;
  wire       [4:0]    _zz__zz_result_raw_reg_7;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_17;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l682_17_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_17_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l682_17_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_8;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_8_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_8_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_8_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_8_4;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l688_8_5;
  wire       [4:0]    _zz__zz_result_fp16_reg_0;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_19;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l682_19_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_19_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l682_19_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_9_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_9_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_9_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_9_4;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l688_9_5;
  wire       [4:0]    _zz__zz_result_fp16_reg_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_21;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l682_21_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_21_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l682_21_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_10_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_10_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_10_4;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l688_10_5;
  wire       [4:0]    _zz__zz_result_fp16_reg_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_23;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l682_23_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_23_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l682_23_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_11;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_11_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_11_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_11_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_11_4;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l688_11_5;
  wire       [4:0]    _zz__zz_result_fp16_reg_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_25;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l682_25_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_25_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l682_25_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_12_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_12_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_12_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_12_4;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l688_12_5;
  wire       [4:0]    _zz__zz_result_fp16_reg_4;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_27;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l682_27_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_27_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l682_27_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_13_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_13_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_13_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_13_4;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l688_13_5;
  wire       [4:0]    _zz__zz_result_fp16_reg_5;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_29;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l682_29_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_29_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l682_29_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_14;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_14_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_14_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_14_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_14_4;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l688_14_5;
  wire       [4:0]    _zz__zz_result_fp16_reg_6;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_31;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l682_31_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_31_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l682_31_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_15;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_15_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_15_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_15_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_15_4;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l688_15_5;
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
  reg        [15:0]   _zz_when_Fp16Ops_l80;
  wire                _zz_when_Fp16Ops_l80_1;
  wire       [31:0]   _zz_when_Fp16Ops_l400;
  wire                when_Fp16Ops_l380;
  wire       [15:0]   _zz_when_Fp16Ops_l331;
  wire                _zz_when_Fp16Ops_l406;
  wire       [15:0]   _zz_when_Fp16Ops_l331_1;
  wire       [7:0]    _zz_when_Fp16Ops_l331_2;
  wire                _zz_when_Fp16Ops_l331_3;
  wire       [7:0]    _zz_when_Fp16Ops_l331_4;
  wire       [3:0]    _zz_when_Fp16Ops_l331_5;
  wire                _zz_when_Fp16Ops_l331_6;
  wire       [3:0]    _zz_when_Fp16Ops_l331_7;
  reg        [2:0]    _zz_when_Fp16Ops_l406_1;
  wire                when_Fp16Ops_l331;
  wire                when_Fp16Ops_l333;
  wire                when_Fp16Ops_l335;
  wire                when_Fp16Ops_l337;
  wire       [3:0]    _zz_when_Fp16Ops_l406_2;
  wire       [4:0]    _zz_when_Fp16Ops_l406_3;
  wire       [5:0]    _zz_when_Fp16Ops_l406_4;
  wire       [31:0]   _zz_when_Fp16Ops_l400_1;
  wire       [10:0]   _zz_when_Fp16Ops_l400_2;
  wire                when_Fp16Ops_l400;
  wire       [6:0]    _zz_when_Fp16Ops_l406_5;
  reg        [9:0]    _zz_when_Fp16Ops_l80_2;
  wire                when_Fp16Ops_l406;
  wire                when_Fp16Ops_l409;
  wire       [15:0]   _zz_when_Fp16Ops_l80_3;
  wire       [15:0]   _zz_when_Fp16Ops_l80_4;
  reg        [15:0]   _zz_dequant_fp16_0;
  wire                _zz_dequant_fp16_0_1;
  wire                _zz_when_Fp16Ops_l82;
  wire                _zz_when_Fp16Ops_l82_1;
  wire                _zz_when_Fp16Ops_l82_2;
  wire                _zz_when_Fp16Ops_l82_3;
  wire                when_Fp16Ops_l80;
  wire       [21:0]   _zz_when_Fp16Ops_l112;
  wire                when_Fp16Ops_l112;
  reg        [9:0]    _zz_when_Fp16Ops_l125;
  reg                 _zz_when_Fp16Ops_l125_1;
  wire       [10:0]   _zz_when_Fp16Ops_l125_2;
  wire                when_Fp16Ops_l125;
  wire       [7:0]    _zz_when_Fp16Ops_l132;
  reg        [9:0]    _zz_dequant_fp16_0_2;
  wire                when_Fp16Ops_l132;
  wire                when_Fp16Ops_l134;
  wire                when_Fp16Ops_l82;
  wire                when_Fp16Ops_l84;
  wire                when_Fp16Ops_l86;
  reg        [15:0]   _zz_when_Fp16Ops_l80_5;
  wire                _zz_when_Fp16Ops_l80_6;
  wire       [31:0]   _zz_when_Fp16Ops_l400_3;
  wire                when_Fp16Ops_l380_1;
  wire       [15:0]   _zz_when_Fp16Ops_l331_8;
  wire                _zz_when_Fp16Ops_l406_6;
  wire       [15:0]   _zz_when_Fp16Ops_l331_9;
  wire       [7:0]    _zz_when_Fp16Ops_l331_10;
  wire                _zz_when_Fp16Ops_l331_11;
  wire       [7:0]    _zz_when_Fp16Ops_l331_12;
  wire       [3:0]    _zz_when_Fp16Ops_l331_13;
  wire                _zz_when_Fp16Ops_l331_14;
  wire       [3:0]    _zz_when_Fp16Ops_l331_15;
  reg        [2:0]    _zz_when_Fp16Ops_l406_7;
  wire                when_Fp16Ops_l331_1;
  wire                when_Fp16Ops_l333_1;
  wire                when_Fp16Ops_l335_1;
  wire                when_Fp16Ops_l337_1;
  wire       [3:0]    _zz_when_Fp16Ops_l406_8;
  wire       [4:0]    _zz_when_Fp16Ops_l406_9;
  wire       [5:0]    _zz_when_Fp16Ops_l406_10;
  wire       [31:0]   _zz_when_Fp16Ops_l400_4;
  wire       [10:0]   _zz_when_Fp16Ops_l400_5;
  wire                when_Fp16Ops_l400_1;
  wire       [6:0]    _zz_when_Fp16Ops_l406_11;
  reg        [9:0]    _zz_when_Fp16Ops_l80_7;
  wire                when_Fp16Ops_l406_1;
  wire                when_Fp16Ops_l409_1;
  wire       [15:0]   _zz_when_Fp16Ops_l80_8;
  wire       [15:0]   _zz_when_Fp16Ops_l80_9;
  reg        [15:0]   _zz_dequant_fp16_1;
  wire                _zz_dequant_fp16_1_1;
  wire                _zz_when_Fp16Ops_l82_4;
  wire                _zz_when_Fp16Ops_l82_5;
  wire                _zz_when_Fp16Ops_l82_6;
  wire                _zz_when_Fp16Ops_l82_7;
  wire                when_Fp16Ops_l80_1;
  wire       [21:0]   _zz_when_Fp16Ops_l112_1;
  wire                when_Fp16Ops_l112_1;
  reg        [9:0]    _zz_when_Fp16Ops_l125_3;
  reg                 _zz_when_Fp16Ops_l125_4;
  wire       [10:0]   _zz_when_Fp16Ops_l125_5;
  wire                when_Fp16Ops_l125_1;
  wire       [7:0]    _zz_when_Fp16Ops_l132_1;
  reg        [9:0]    _zz_dequant_fp16_1_2;
  wire                when_Fp16Ops_l132_1;
  wire                when_Fp16Ops_l134_1;
  wire                when_Fp16Ops_l82_1;
  wire                when_Fp16Ops_l84_1;
  wire                when_Fp16Ops_l86_1;
  reg        [15:0]   _zz_when_Fp16Ops_l80_10;
  wire                _zz_when_Fp16Ops_l80_11;
  wire       [31:0]   _zz_when_Fp16Ops_l400_6;
  wire                when_Fp16Ops_l380_2;
  wire       [15:0]   _zz_when_Fp16Ops_l331_16;
  wire                _zz_when_Fp16Ops_l406_12;
  wire       [15:0]   _zz_when_Fp16Ops_l331_17;
  wire       [7:0]    _zz_when_Fp16Ops_l331_18;
  wire                _zz_when_Fp16Ops_l331_19;
  wire       [7:0]    _zz_when_Fp16Ops_l331_20;
  wire       [3:0]    _zz_when_Fp16Ops_l331_21;
  wire                _zz_when_Fp16Ops_l331_22;
  wire       [3:0]    _zz_when_Fp16Ops_l331_23;
  reg        [2:0]    _zz_when_Fp16Ops_l406_13;
  wire                when_Fp16Ops_l331_2;
  wire                when_Fp16Ops_l333_2;
  wire                when_Fp16Ops_l335_2;
  wire                when_Fp16Ops_l337_2;
  wire       [3:0]    _zz_when_Fp16Ops_l406_14;
  wire       [4:0]    _zz_when_Fp16Ops_l406_15;
  wire       [5:0]    _zz_when_Fp16Ops_l406_16;
  wire       [31:0]   _zz_when_Fp16Ops_l400_7;
  wire       [10:0]   _zz_when_Fp16Ops_l400_8;
  wire                when_Fp16Ops_l400_2;
  wire       [6:0]    _zz_when_Fp16Ops_l406_17;
  reg        [9:0]    _zz_when_Fp16Ops_l80_12;
  wire                when_Fp16Ops_l406_2;
  wire                when_Fp16Ops_l409_2;
  wire       [15:0]   _zz_when_Fp16Ops_l80_13;
  wire       [15:0]   _zz_when_Fp16Ops_l80_14;
  reg        [15:0]   _zz_dequant_fp16_2;
  wire                _zz_dequant_fp16_2_1;
  wire                _zz_when_Fp16Ops_l82_8;
  wire                _zz_when_Fp16Ops_l82_9;
  wire                _zz_when_Fp16Ops_l82_10;
  wire                _zz_when_Fp16Ops_l82_11;
  wire                when_Fp16Ops_l80_2;
  wire       [21:0]   _zz_when_Fp16Ops_l112_2;
  wire                when_Fp16Ops_l112_2;
  reg        [9:0]    _zz_when_Fp16Ops_l125_6;
  reg                 _zz_when_Fp16Ops_l125_7;
  wire       [10:0]   _zz_when_Fp16Ops_l125_8;
  wire                when_Fp16Ops_l125_2;
  wire       [7:0]    _zz_when_Fp16Ops_l132_2;
  reg        [9:0]    _zz_dequant_fp16_2_2;
  wire                when_Fp16Ops_l132_2;
  wire                when_Fp16Ops_l134_2;
  wire                when_Fp16Ops_l82_2;
  wire                when_Fp16Ops_l84_2;
  wire                when_Fp16Ops_l86_2;
  reg        [15:0]   _zz_when_Fp16Ops_l80_15;
  wire                _zz_when_Fp16Ops_l80_16;
  wire       [31:0]   _zz_when_Fp16Ops_l400_9;
  wire                when_Fp16Ops_l380_3;
  wire       [15:0]   _zz_when_Fp16Ops_l331_24;
  wire                _zz_when_Fp16Ops_l406_18;
  wire       [15:0]   _zz_when_Fp16Ops_l331_25;
  wire       [7:0]    _zz_when_Fp16Ops_l331_26;
  wire                _zz_when_Fp16Ops_l331_27;
  wire       [7:0]    _zz_when_Fp16Ops_l331_28;
  wire       [3:0]    _zz_when_Fp16Ops_l331_29;
  wire                _zz_when_Fp16Ops_l331_30;
  wire       [3:0]    _zz_when_Fp16Ops_l331_31;
  reg        [2:0]    _zz_when_Fp16Ops_l406_19;
  wire                when_Fp16Ops_l331_3;
  wire                when_Fp16Ops_l333_3;
  wire                when_Fp16Ops_l335_3;
  wire                when_Fp16Ops_l337_3;
  wire       [3:0]    _zz_when_Fp16Ops_l406_20;
  wire       [4:0]    _zz_when_Fp16Ops_l406_21;
  wire       [5:0]    _zz_when_Fp16Ops_l406_22;
  wire       [31:0]   _zz_when_Fp16Ops_l400_10;
  wire       [10:0]   _zz_when_Fp16Ops_l400_11;
  wire                when_Fp16Ops_l400_3;
  wire       [6:0]    _zz_when_Fp16Ops_l406_23;
  reg        [9:0]    _zz_when_Fp16Ops_l80_17;
  wire                when_Fp16Ops_l406_3;
  wire                when_Fp16Ops_l409_3;
  wire       [15:0]   _zz_when_Fp16Ops_l80_18;
  wire       [15:0]   _zz_when_Fp16Ops_l80_19;
  reg        [15:0]   _zz_dequant_fp16_3;
  wire                _zz_dequant_fp16_3_1;
  wire                _zz_when_Fp16Ops_l82_12;
  wire                _zz_when_Fp16Ops_l82_13;
  wire                _zz_when_Fp16Ops_l82_14;
  wire                _zz_when_Fp16Ops_l82_15;
  wire                when_Fp16Ops_l80_3;
  wire       [21:0]   _zz_when_Fp16Ops_l112_3;
  wire                when_Fp16Ops_l112_3;
  reg        [9:0]    _zz_when_Fp16Ops_l125_9;
  reg                 _zz_when_Fp16Ops_l125_10;
  wire       [10:0]   _zz_when_Fp16Ops_l125_11;
  wire                when_Fp16Ops_l125_3;
  wire       [7:0]    _zz_when_Fp16Ops_l132_3;
  reg        [9:0]    _zz_dequant_fp16_3_2;
  wire                when_Fp16Ops_l132_3;
  wire                when_Fp16Ops_l134_3;
  wire                when_Fp16Ops_l82_3;
  wire                when_Fp16Ops_l84_3;
  wire                when_Fp16Ops_l86_3;
  reg        [15:0]   _zz_when_Fp16Ops_l80_20;
  wire                _zz_when_Fp16Ops_l80_21;
  wire       [31:0]   _zz_when_Fp16Ops_l400_12;
  wire                when_Fp16Ops_l380_4;
  wire       [15:0]   _zz_when_Fp16Ops_l331_32;
  wire                _zz_when_Fp16Ops_l406_24;
  wire       [15:0]   _zz_when_Fp16Ops_l331_33;
  wire       [7:0]    _zz_when_Fp16Ops_l331_34;
  wire                _zz_when_Fp16Ops_l331_35;
  wire       [7:0]    _zz_when_Fp16Ops_l331_36;
  wire       [3:0]    _zz_when_Fp16Ops_l331_37;
  wire                _zz_when_Fp16Ops_l331_38;
  wire       [3:0]    _zz_when_Fp16Ops_l331_39;
  reg        [2:0]    _zz_when_Fp16Ops_l406_25;
  wire                when_Fp16Ops_l331_4;
  wire                when_Fp16Ops_l333_4;
  wire                when_Fp16Ops_l335_4;
  wire                when_Fp16Ops_l337_4;
  wire       [3:0]    _zz_when_Fp16Ops_l406_26;
  wire       [4:0]    _zz_when_Fp16Ops_l406_27;
  wire       [5:0]    _zz_when_Fp16Ops_l406_28;
  wire       [31:0]   _zz_when_Fp16Ops_l400_13;
  wire       [10:0]   _zz_when_Fp16Ops_l400_14;
  wire                when_Fp16Ops_l400_4;
  wire       [6:0]    _zz_when_Fp16Ops_l406_29;
  reg        [9:0]    _zz_when_Fp16Ops_l80_22;
  wire                when_Fp16Ops_l406_4;
  wire                when_Fp16Ops_l409_4;
  wire       [15:0]   _zz_when_Fp16Ops_l80_23;
  wire       [15:0]   _zz_when_Fp16Ops_l80_24;
  reg        [15:0]   _zz_dequant_fp16_4;
  wire                _zz_dequant_fp16_4_1;
  wire                _zz_when_Fp16Ops_l82_16;
  wire                _zz_when_Fp16Ops_l82_17;
  wire                _zz_when_Fp16Ops_l82_18;
  wire                _zz_when_Fp16Ops_l82_19;
  wire                when_Fp16Ops_l80_4;
  wire       [21:0]   _zz_when_Fp16Ops_l112_4;
  wire                when_Fp16Ops_l112_4;
  reg        [9:0]    _zz_when_Fp16Ops_l125_12;
  reg                 _zz_when_Fp16Ops_l125_13;
  wire       [10:0]   _zz_when_Fp16Ops_l125_14;
  wire                when_Fp16Ops_l125_4;
  wire       [7:0]    _zz_when_Fp16Ops_l132_4;
  reg        [9:0]    _zz_dequant_fp16_4_2;
  wire                when_Fp16Ops_l132_4;
  wire                when_Fp16Ops_l134_4;
  wire                when_Fp16Ops_l82_4;
  wire                when_Fp16Ops_l84_4;
  wire                when_Fp16Ops_l86_4;
  reg        [15:0]   _zz_when_Fp16Ops_l80_25;
  wire                _zz_when_Fp16Ops_l80_26;
  wire       [31:0]   _zz_when_Fp16Ops_l400_15;
  wire                when_Fp16Ops_l380_5;
  wire       [15:0]   _zz_when_Fp16Ops_l331_40;
  wire                _zz_when_Fp16Ops_l406_30;
  wire       [15:0]   _zz_when_Fp16Ops_l331_41;
  wire       [7:0]    _zz_when_Fp16Ops_l331_42;
  wire                _zz_when_Fp16Ops_l331_43;
  wire       [7:0]    _zz_when_Fp16Ops_l331_44;
  wire       [3:0]    _zz_when_Fp16Ops_l331_45;
  wire                _zz_when_Fp16Ops_l331_46;
  wire       [3:0]    _zz_when_Fp16Ops_l331_47;
  reg        [2:0]    _zz_when_Fp16Ops_l406_31;
  wire                when_Fp16Ops_l331_5;
  wire                when_Fp16Ops_l333_5;
  wire                when_Fp16Ops_l335_5;
  wire                when_Fp16Ops_l337_5;
  wire       [3:0]    _zz_when_Fp16Ops_l406_32;
  wire       [4:0]    _zz_when_Fp16Ops_l406_33;
  wire       [5:0]    _zz_when_Fp16Ops_l406_34;
  wire       [31:0]   _zz_when_Fp16Ops_l400_16;
  wire       [10:0]   _zz_when_Fp16Ops_l400_17;
  wire                when_Fp16Ops_l400_5;
  wire       [6:0]    _zz_when_Fp16Ops_l406_35;
  reg        [9:0]    _zz_when_Fp16Ops_l80_27;
  wire                when_Fp16Ops_l406_5;
  wire                when_Fp16Ops_l409_5;
  wire       [15:0]   _zz_when_Fp16Ops_l80_28;
  wire       [15:0]   _zz_when_Fp16Ops_l80_29;
  reg        [15:0]   _zz_dequant_fp16_5;
  wire                _zz_dequant_fp16_5_1;
  wire                _zz_when_Fp16Ops_l82_20;
  wire                _zz_when_Fp16Ops_l82_21;
  wire                _zz_when_Fp16Ops_l82_22;
  wire                _zz_when_Fp16Ops_l82_23;
  wire                when_Fp16Ops_l80_5;
  wire       [21:0]   _zz_when_Fp16Ops_l112_5;
  wire                when_Fp16Ops_l112_5;
  reg        [9:0]    _zz_when_Fp16Ops_l125_15;
  reg                 _zz_when_Fp16Ops_l125_16;
  wire       [10:0]   _zz_when_Fp16Ops_l125_17;
  wire                when_Fp16Ops_l125_5;
  wire       [7:0]    _zz_when_Fp16Ops_l132_5;
  reg        [9:0]    _zz_dequant_fp16_5_2;
  wire                when_Fp16Ops_l132_5;
  wire                when_Fp16Ops_l134_5;
  wire                when_Fp16Ops_l82_5;
  wire                when_Fp16Ops_l84_5;
  wire                when_Fp16Ops_l86_5;
  reg        [15:0]   _zz_when_Fp16Ops_l80_30;
  wire                _zz_when_Fp16Ops_l80_31;
  wire       [31:0]   _zz_when_Fp16Ops_l400_18;
  wire                when_Fp16Ops_l380_6;
  wire       [15:0]   _zz_when_Fp16Ops_l331_48;
  wire                _zz_when_Fp16Ops_l406_36;
  wire       [15:0]   _zz_when_Fp16Ops_l331_49;
  wire       [7:0]    _zz_when_Fp16Ops_l331_50;
  wire                _zz_when_Fp16Ops_l331_51;
  wire       [7:0]    _zz_when_Fp16Ops_l331_52;
  wire       [3:0]    _zz_when_Fp16Ops_l331_53;
  wire                _zz_when_Fp16Ops_l331_54;
  wire       [3:0]    _zz_when_Fp16Ops_l331_55;
  reg        [2:0]    _zz_when_Fp16Ops_l406_37;
  wire                when_Fp16Ops_l331_6;
  wire                when_Fp16Ops_l333_6;
  wire                when_Fp16Ops_l335_6;
  wire                when_Fp16Ops_l337_6;
  wire       [3:0]    _zz_when_Fp16Ops_l406_38;
  wire       [4:0]    _zz_when_Fp16Ops_l406_39;
  wire       [5:0]    _zz_when_Fp16Ops_l406_40;
  wire       [31:0]   _zz_when_Fp16Ops_l400_19;
  wire       [10:0]   _zz_when_Fp16Ops_l400_20;
  wire                when_Fp16Ops_l400_6;
  wire       [6:0]    _zz_when_Fp16Ops_l406_41;
  reg        [9:0]    _zz_when_Fp16Ops_l80_32;
  wire                when_Fp16Ops_l406_6;
  wire                when_Fp16Ops_l409_6;
  wire       [15:0]   _zz_when_Fp16Ops_l80_33;
  wire       [15:0]   _zz_when_Fp16Ops_l80_34;
  reg        [15:0]   _zz_dequant_fp16_6;
  wire                _zz_dequant_fp16_6_1;
  wire                _zz_when_Fp16Ops_l82_24;
  wire                _zz_when_Fp16Ops_l82_25;
  wire                _zz_when_Fp16Ops_l82_26;
  wire                _zz_when_Fp16Ops_l82_27;
  wire                when_Fp16Ops_l80_6;
  wire       [21:0]   _zz_when_Fp16Ops_l112_6;
  wire                when_Fp16Ops_l112_6;
  reg        [9:0]    _zz_when_Fp16Ops_l125_18;
  reg                 _zz_when_Fp16Ops_l125_19;
  wire       [10:0]   _zz_when_Fp16Ops_l125_20;
  wire                when_Fp16Ops_l125_6;
  wire       [7:0]    _zz_when_Fp16Ops_l132_6;
  reg        [9:0]    _zz_dequant_fp16_6_2;
  wire                when_Fp16Ops_l132_6;
  wire                when_Fp16Ops_l134_6;
  wire                when_Fp16Ops_l82_6;
  wire                when_Fp16Ops_l84_6;
  wire                when_Fp16Ops_l86_6;
  reg        [15:0]   _zz_when_Fp16Ops_l80_35;
  wire                _zz_when_Fp16Ops_l80_36;
  wire       [31:0]   _zz_when_Fp16Ops_l400_21;
  wire                when_Fp16Ops_l380_7;
  wire       [15:0]   _zz_when_Fp16Ops_l331_56;
  wire                _zz_when_Fp16Ops_l406_42;
  wire       [15:0]   _zz_when_Fp16Ops_l331_57;
  wire       [7:0]    _zz_when_Fp16Ops_l331_58;
  wire                _zz_when_Fp16Ops_l331_59;
  wire       [7:0]    _zz_when_Fp16Ops_l331_60;
  wire       [3:0]    _zz_when_Fp16Ops_l331_61;
  wire                _zz_when_Fp16Ops_l331_62;
  wire       [3:0]    _zz_when_Fp16Ops_l331_63;
  reg        [2:0]    _zz_when_Fp16Ops_l406_43;
  wire                when_Fp16Ops_l331_7;
  wire                when_Fp16Ops_l333_7;
  wire                when_Fp16Ops_l335_7;
  wire                when_Fp16Ops_l337_7;
  wire       [3:0]    _zz_when_Fp16Ops_l406_44;
  wire       [4:0]    _zz_when_Fp16Ops_l406_45;
  wire       [5:0]    _zz_when_Fp16Ops_l406_46;
  wire       [31:0]   _zz_when_Fp16Ops_l400_22;
  wire       [10:0]   _zz_when_Fp16Ops_l400_23;
  wire                when_Fp16Ops_l400_7;
  wire       [6:0]    _zz_when_Fp16Ops_l406_47;
  reg        [9:0]    _zz_when_Fp16Ops_l80_37;
  wire                when_Fp16Ops_l406_7;
  wire                when_Fp16Ops_l409_7;
  wire       [15:0]   _zz_when_Fp16Ops_l80_38;
  wire       [15:0]   _zz_when_Fp16Ops_l80_39;
  reg        [15:0]   _zz_dequant_fp16_7;
  wire                _zz_dequant_fp16_7_1;
  wire                _zz_when_Fp16Ops_l82_28;
  wire                _zz_when_Fp16Ops_l82_29;
  wire                _zz_when_Fp16Ops_l82_30;
  wire                _zz_when_Fp16Ops_l82_31;
  wire                when_Fp16Ops_l80_7;
  wire       [21:0]   _zz_when_Fp16Ops_l112_7;
  wire                when_Fp16Ops_l112_7;
  reg        [9:0]    _zz_when_Fp16Ops_l125_21;
  reg                 _zz_when_Fp16Ops_l125_22;
  wire       [10:0]   _zz_when_Fp16Ops_l125_23;
  wire                when_Fp16Ops_l125_7;
  wire       [7:0]    _zz_when_Fp16Ops_l132_7;
  reg        [9:0]    _zz_dequant_fp16_7_2;
  wire                when_Fp16Ops_l132_7;
  wire                when_Fp16Ops_l134_7;
  wire                when_Fp16Ops_l82_7;
  wire                when_Fp16Ops_l84_7;
  wire                when_Fp16Ops_l86_7;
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
  wire       [15:0]   _zz_when_Fp16Ops_l80_40;
  wire       [15:0]   _zz_when_Fp16Ops_l80_41;
  wire       [15:0]   _zz_when_Fp16Ops_l80_42;
  reg        [15:0]   _zz_when_Fp16Ops_l473;
  wire                _zz_when_Fp16Ops_l473_1;
  wire                _zz_when_Fp16Ops_l82_32;
  wire                _zz_when_Fp16Ops_l82_33;
  wire                _zz_when_Fp16Ops_l82_34;
  wire                _zz_when_Fp16Ops_l82_35;
  wire                when_Fp16Ops_l80_8;
  wire       [21:0]   _zz_when_Fp16Ops_l112_8;
  wire                when_Fp16Ops_l112_8;
  reg        [9:0]    _zz_when_Fp16Ops_l125_24;
  reg                 _zz_when_Fp16Ops_l125_25;
  wire       [10:0]   _zz_when_Fp16Ops_l125_26;
  wire                when_Fp16Ops_l125_8;
  wire       [7:0]    _zz_when_Fp16Ops_l132_8;
  reg        [9:0]    _zz_when_Fp16Ops_l473_2;
  wire                when_Fp16Ops_l132_8;
  wire                when_Fp16Ops_l134_8;
  wire                when_Fp16Ops_l82_8;
  wire                when_Fp16Ops_l84_8;
  wire                when_Fp16Ops_l86_8;
  wire       [15:0]   _zz_when_Fp16Ops_l473_3;
  wire       [31:0]   _zz_when_Fp16Ops_l534;
  wire       [4:0]    _zz_when_Fp16Ops_l473_4;
  reg        [7:0]    _zz_when_Fp16Ops_l534_1;
  wire                when_Fp16Ops_l473;
  wire                when_Fp16Ops_l475;
  reg        [31:0]   _zz_accum_fp_0;
  wire                _zz_when_Fp16Ops_l521;
  wire                _zz_when_Fp16Ops_l521_1;
  wire       [7:0]    _zz_when_Fp16Ops_l560;
  wire       [7:0]    _zz_when_Fp16Ops_l560_1;
  wire                when_Fp16Ops_l532;
  wire                when_Fp16Ops_l534;
  wire                when_Fp16Ops_l526;
  wire                when_Fp16Ops_l528;
  wire                when_Fp16Ops_l517;
  wire                when_Fp16Ops_l521;
  wire       [23:0]   _zz_when_Fp16Ops_l571;
  wire       [23:0]   _zz_when_Fp16Ops_l571_1;
  wire                _zz_when_Fp16Ops_l571_2;
  wire                _zz_when_Fp16Ops_l571_3;
  wire       [7:0]    _zz_when_Fp16Ops_l560_2;
  wire       [7:0]    _zz_when_Fp16Ops_l560_3;
  wire       [25:0]   _zz_when_Fp16Ops_l579;
  reg        [25:0]   _zz_when_Fp16Ops_l579_1;
  wire                when_Fp16Ops_l560;
  wire                when_Fp16Ops_l571;
  reg        [26:0]   _zz_when_Fp16Ops_l579_2;
  wire                when_Fp16Ops_l579;
  wire       [47:0]   _zz_when_Fp16Ops_l609;
  wire       [31:0]   _zz_when_Fp16Ops_l609_1;
  wire       [15:0]   _zz_when_Fp16Ops_l609_2;
  wire                _zz_when_Fp16Ops_l609_3;
  wire       [15:0]   _zz_when_Fp16Ops_l331_64;
  wire       [7:0]    _zz_when_Fp16Ops_l331_65;
  wire                _zz_when_Fp16Ops_l331_66;
  wire       [7:0]    _zz_when_Fp16Ops_l331_67;
  wire       [3:0]    _zz_when_Fp16Ops_l331_68;
  wire                _zz_when_Fp16Ops_l331_69;
  wire       [3:0]    _zz_when_Fp16Ops_l331_70;
  reg        [2:0]    _zz_when_Fp16Ops_l609_4;
  wire                when_Fp16Ops_l331_8;
  wire                when_Fp16Ops_l333_8;
  wire                when_Fp16Ops_l335_8;
  wire                when_Fp16Ops_l337_8;
  wire       [3:0]    _zz_when_Fp16Ops_l609_5;
  wire       [4:0]    _zz_when_Fp16Ops_l609_6;
  wire       [15:0]   _zz_when_Fp16Ops_l331_71;
  wire       [7:0]    _zz_when_Fp16Ops_l331_72;
  wire                _zz_when_Fp16Ops_l609_7;
  wire       [7:0]    _zz_when_Fp16Ops_l331_73;
  wire       [3:0]    _zz_when_Fp16Ops_l331_74;
  wire                _zz_when_Fp16Ops_l331_75;
  wire       [3:0]    _zz_when_Fp16Ops_l331_76;
  reg        [2:0]    _zz_when_Fp16Ops_l609_8;
  wire                when_Fp16Ops_l331_9;
  wire                when_Fp16Ops_l333_9;
  wire                when_Fp16Ops_l335_9;
  wire                when_Fp16Ops_l337_9;
  wire       [3:0]    _zz_when_Fp16Ops_l609_9;
  wire       [5:0]    _zz_when_Fp16Ops_l609_10;
  reg        [26:0]   _zz_when_Fp16Ops_l626;
  wire                when_Fp16Ops_l609;
  wire                when_Fp16Ops_l611;
  wire       [23:0]   _zz_when_Fp16Ops_l626_1;
  wire                when_Fp16Ops_l626;
  wire       [9:0]    _zz_when_Fp16Ops_l632;
  reg        [22:0]   _zz_accum_fp_0_1;
  wire                when_Fp16Ops_l632;
  wire                when_Fp16Ops_l634;
  wire                when_Fp16Ops_l520;
  wire                when_Fp16Ops_l530;
  wire                when_MacArrayV2_l264_1;
  wire       [15:0]   _zz_when_Fp16Ops_l80_43;
  wire       [15:0]   _zz_when_Fp16Ops_l80_44;
  wire       [15:0]   _zz_when_Fp16Ops_l80_45;
  reg        [15:0]   _zz_when_Fp16Ops_l473_5;
  wire                _zz_when_Fp16Ops_l473_6;
  wire                _zz_when_Fp16Ops_l82_36;
  wire                _zz_when_Fp16Ops_l82_37;
  wire                _zz_when_Fp16Ops_l82_38;
  wire                _zz_when_Fp16Ops_l82_39;
  wire                when_Fp16Ops_l80_9;
  wire       [21:0]   _zz_when_Fp16Ops_l112_9;
  wire                when_Fp16Ops_l112_9;
  reg        [9:0]    _zz_when_Fp16Ops_l125_27;
  reg                 _zz_when_Fp16Ops_l125_28;
  wire       [10:0]   _zz_when_Fp16Ops_l125_29;
  wire                when_Fp16Ops_l125_9;
  wire       [7:0]    _zz_when_Fp16Ops_l132_9;
  reg        [9:0]    _zz_when_Fp16Ops_l473_7;
  wire                when_Fp16Ops_l132_9;
  wire                when_Fp16Ops_l134_9;
  wire                when_Fp16Ops_l82_9;
  wire                when_Fp16Ops_l84_9;
  wire                when_Fp16Ops_l86_9;
  wire       [15:0]   _zz_when_Fp16Ops_l473_8;
  wire       [31:0]   _zz_when_Fp16Ops_l534_2;
  wire       [4:0]    _zz_when_Fp16Ops_l473_9;
  reg        [7:0]    _zz_when_Fp16Ops_l534_3;
  wire                when_Fp16Ops_l473_1;
  wire                when_Fp16Ops_l475_1;
  reg        [31:0]   _zz_accum_fp_1;
  wire                _zz_when_Fp16Ops_l521_2;
  wire                _zz_when_Fp16Ops_l521_3;
  wire       [7:0]    _zz_when_Fp16Ops_l560_4;
  wire       [7:0]    _zz_when_Fp16Ops_l560_5;
  wire                when_Fp16Ops_l532_1;
  wire                when_Fp16Ops_l534_1;
  wire                when_Fp16Ops_l526_1;
  wire                when_Fp16Ops_l528_1;
  wire                when_Fp16Ops_l517_1;
  wire                when_Fp16Ops_l521_1;
  wire       [23:0]   _zz_when_Fp16Ops_l571_4;
  wire       [23:0]   _zz_when_Fp16Ops_l571_5;
  wire                _zz_when_Fp16Ops_l571_6;
  wire                _zz_when_Fp16Ops_l571_7;
  wire       [7:0]    _zz_when_Fp16Ops_l560_6;
  wire       [7:0]    _zz_when_Fp16Ops_l560_7;
  wire       [25:0]   _zz_when_Fp16Ops_l579_3;
  reg        [25:0]   _zz_when_Fp16Ops_l579_4;
  wire                when_Fp16Ops_l560_1;
  wire                when_Fp16Ops_l571_1;
  reg        [26:0]   _zz_when_Fp16Ops_l579_5;
  wire                when_Fp16Ops_l579_1;
  wire       [47:0]   _zz_when_Fp16Ops_l609_11;
  wire       [31:0]   _zz_when_Fp16Ops_l609_12;
  wire       [15:0]   _zz_when_Fp16Ops_l609_13;
  wire                _zz_when_Fp16Ops_l609_14;
  wire       [15:0]   _zz_when_Fp16Ops_l331_77;
  wire       [7:0]    _zz_when_Fp16Ops_l331_78;
  wire                _zz_when_Fp16Ops_l331_79;
  wire       [7:0]    _zz_when_Fp16Ops_l331_80;
  wire       [3:0]    _zz_when_Fp16Ops_l331_81;
  wire                _zz_when_Fp16Ops_l331_82;
  wire       [3:0]    _zz_when_Fp16Ops_l331_83;
  reg        [2:0]    _zz_when_Fp16Ops_l609_15;
  wire                when_Fp16Ops_l331_10;
  wire                when_Fp16Ops_l333_10;
  wire                when_Fp16Ops_l335_10;
  wire                when_Fp16Ops_l337_10;
  wire       [3:0]    _zz_when_Fp16Ops_l609_16;
  wire       [4:0]    _zz_when_Fp16Ops_l609_17;
  wire       [15:0]   _zz_when_Fp16Ops_l331_84;
  wire       [7:0]    _zz_when_Fp16Ops_l331_85;
  wire                _zz_when_Fp16Ops_l609_18;
  wire       [7:0]    _zz_when_Fp16Ops_l331_86;
  wire       [3:0]    _zz_when_Fp16Ops_l331_87;
  wire                _zz_when_Fp16Ops_l331_88;
  wire       [3:0]    _zz_when_Fp16Ops_l331_89;
  reg        [2:0]    _zz_when_Fp16Ops_l609_19;
  wire                when_Fp16Ops_l331_11;
  wire                when_Fp16Ops_l333_11;
  wire                when_Fp16Ops_l335_11;
  wire                when_Fp16Ops_l337_11;
  wire       [3:0]    _zz_when_Fp16Ops_l609_20;
  wire       [5:0]    _zz_when_Fp16Ops_l609_21;
  reg        [26:0]   _zz_when_Fp16Ops_l626_2;
  wire                when_Fp16Ops_l609_1;
  wire                when_Fp16Ops_l611_1;
  wire       [23:0]   _zz_when_Fp16Ops_l626_3;
  wire                when_Fp16Ops_l626_1;
  wire       [9:0]    _zz_when_Fp16Ops_l632_1;
  reg        [22:0]   _zz_accum_fp_1_1;
  wire                when_Fp16Ops_l632_1;
  wire                when_Fp16Ops_l634_1;
  wire                when_Fp16Ops_l520_1;
  wire                when_Fp16Ops_l530_1;
  wire                when_MacArrayV2_l264_2;
  wire       [15:0]   _zz_when_Fp16Ops_l80_46;
  wire       [15:0]   _zz_when_Fp16Ops_l80_47;
  wire       [15:0]   _zz_when_Fp16Ops_l80_48;
  reg        [15:0]   _zz_when_Fp16Ops_l473_10;
  wire                _zz_when_Fp16Ops_l473_11;
  wire                _zz_when_Fp16Ops_l82_40;
  wire                _zz_when_Fp16Ops_l82_41;
  wire                _zz_when_Fp16Ops_l82_42;
  wire                _zz_when_Fp16Ops_l82_43;
  wire                when_Fp16Ops_l80_10;
  wire       [21:0]   _zz_when_Fp16Ops_l112_10;
  wire                when_Fp16Ops_l112_10;
  reg        [9:0]    _zz_when_Fp16Ops_l125_30;
  reg                 _zz_when_Fp16Ops_l125_31;
  wire       [10:0]   _zz_when_Fp16Ops_l125_32;
  wire                when_Fp16Ops_l125_10;
  wire       [7:0]    _zz_when_Fp16Ops_l132_10;
  reg        [9:0]    _zz_when_Fp16Ops_l473_12;
  wire                when_Fp16Ops_l132_10;
  wire                when_Fp16Ops_l134_10;
  wire                when_Fp16Ops_l82_10;
  wire                when_Fp16Ops_l84_10;
  wire                when_Fp16Ops_l86_10;
  wire       [15:0]   _zz_when_Fp16Ops_l473_13;
  wire       [31:0]   _zz_when_Fp16Ops_l534_4;
  wire       [4:0]    _zz_when_Fp16Ops_l473_14;
  reg        [7:0]    _zz_when_Fp16Ops_l534_5;
  wire                when_Fp16Ops_l473_2;
  wire                when_Fp16Ops_l475_2;
  reg        [31:0]   _zz_accum_fp_2;
  wire                _zz_when_Fp16Ops_l521_4;
  wire                _zz_when_Fp16Ops_l521_5;
  wire       [7:0]    _zz_when_Fp16Ops_l560_8;
  wire       [7:0]    _zz_when_Fp16Ops_l560_9;
  wire                when_Fp16Ops_l532_2;
  wire                when_Fp16Ops_l534_2;
  wire                when_Fp16Ops_l526_2;
  wire                when_Fp16Ops_l528_2;
  wire                when_Fp16Ops_l517_2;
  wire                when_Fp16Ops_l521_2;
  wire       [23:0]   _zz_when_Fp16Ops_l571_8;
  wire       [23:0]   _zz_when_Fp16Ops_l571_9;
  wire                _zz_when_Fp16Ops_l571_10;
  wire                _zz_when_Fp16Ops_l571_11;
  wire       [7:0]    _zz_when_Fp16Ops_l560_10;
  wire       [7:0]    _zz_when_Fp16Ops_l560_11;
  wire       [25:0]   _zz_when_Fp16Ops_l579_6;
  reg        [25:0]   _zz_when_Fp16Ops_l579_7;
  wire                when_Fp16Ops_l560_2;
  wire                when_Fp16Ops_l571_2;
  reg        [26:0]   _zz_when_Fp16Ops_l579_8;
  wire                when_Fp16Ops_l579_2;
  wire       [47:0]   _zz_when_Fp16Ops_l609_22;
  wire       [31:0]   _zz_when_Fp16Ops_l609_23;
  wire       [15:0]   _zz_when_Fp16Ops_l609_24;
  wire                _zz_when_Fp16Ops_l609_25;
  wire       [15:0]   _zz_when_Fp16Ops_l331_90;
  wire       [7:0]    _zz_when_Fp16Ops_l331_91;
  wire                _zz_when_Fp16Ops_l331_92;
  wire       [7:0]    _zz_when_Fp16Ops_l331_93;
  wire       [3:0]    _zz_when_Fp16Ops_l331_94;
  wire                _zz_when_Fp16Ops_l331_95;
  wire       [3:0]    _zz_when_Fp16Ops_l331_96;
  reg        [2:0]    _zz_when_Fp16Ops_l609_26;
  wire                when_Fp16Ops_l331_12;
  wire                when_Fp16Ops_l333_12;
  wire                when_Fp16Ops_l335_12;
  wire                when_Fp16Ops_l337_12;
  wire       [3:0]    _zz_when_Fp16Ops_l609_27;
  wire       [4:0]    _zz_when_Fp16Ops_l609_28;
  wire       [15:0]   _zz_when_Fp16Ops_l331_97;
  wire       [7:0]    _zz_when_Fp16Ops_l331_98;
  wire                _zz_when_Fp16Ops_l609_29;
  wire       [7:0]    _zz_when_Fp16Ops_l331_99;
  wire       [3:0]    _zz_when_Fp16Ops_l331_100;
  wire                _zz_when_Fp16Ops_l331_101;
  wire       [3:0]    _zz_when_Fp16Ops_l331_102;
  reg        [2:0]    _zz_when_Fp16Ops_l609_30;
  wire                when_Fp16Ops_l331_13;
  wire                when_Fp16Ops_l333_13;
  wire                when_Fp16Ops_l335_13;
  wire                when_Fp16Ops_l337_13;
  wire       [3:0]    _zz_when_Fp16Ops_l609_31;
  wire       [5:0]    _zz_when_Fp16Ops_l609_32;
  reg        [26:0]   _zz_when_Fp16Ops_l626_4;
  wire                when_Fp16Ops_l609_2;
  wire                when_Fp16Ops_l611_2;
  wire       [23:0]   _zz_when_Fp16Ops_l626_5;
  wire                when_Fp16Ops_l626_2;
  wire       [9:0]    _zz_when_Fp16Ops_l632_2;
  reg        [22:0]   _zz_accum_fp_2_1;
  wire                when_Fp16Ops_l632_2;
  wire                when_Fp16Ops_l634_2;
  wire                when_Fp16Ops_l520_2;
  wire                when_Fp16Ops_l530_2;
  wire                when_MacArrayV2_l264_3;
  wire       [15:0]   _zz_when_Fp16Ops_l80_49;
  wire       [15:0]   _zz_when_Fp16Ops_l80_50;
  wire       [15:0]   _zz_when_Fp16Ops_l80_51;
  reg        [15:0]   _zz_when_Fp16Ops_l473_15;
  wire                _zz_when_Fp16Ops_l473_16;
  wire                _zz_when_Fp16Ops_l82_44;
  wire                _zz_when_Fp16Ops_l82_45;
  wire                _zz_when_Fp16Ops_l82_46;
  wire                _zz_when_Fp16Ops_l82_47;
  wire                when_Fp16Ops_l80_11;
  wire       [21:0]   _zz_when_Fp16Ops_l112_11;
  wire                when_Fp16Ops_l112_11;
  reg        [9:0]    _zz_when_Fp16Ops_l125_33;
  reg                 _zz_when_Fp16Ops_l125_34;
  wire       [10:0]   _zz_when_Fp16Ops_l125_35;
  wire                when_Fp16Ops_l125_11;
  wire       [7:0]    _zz_when_Fp16Ops_l132_11;
  reg        [9:0]    _zz_when_Fp16Ops_l473_17;
  wire                when_Fp16Ops_l132_11;
  wire                when_Fp16Ops_l134_11;
  wire                when_Fp16Ops_l82_11;
  wire                when_Fp16Ops_l84_11;
  wire                when_Fp16Ops_l86_11;
  wire       [15:0]   _zz_when_Fp16Ops_l473_18;
  wire       [31:0]   _zz_when_Fp16Ops_l534_6;
  wire       [4:0]    _zz_when_Fp16Ops_l473_19;
  reg        [7:0]    _zz_when_Fp16Ops_l534_7;
  wire                when_Fp16Ops_l473_3;
  wire                when_Fp16Ops_l475_3;
  reg        [31:0]   _zz_accum_fp_3;
  wire                _zz_when_Fp16Ops_l521_6;
  wire                _zz_when_Fp16Ops_l521_7;
  wire       [7:0]    _zz_when_Fp16Ops_l560_12;
  wire       [7:0]    _zz_when_Fp16Ops_l560_13;
  wire                when_Fp16Ops_l532_3;
  wire                when_Fp16Ops_l534_3;
  wire                when_Fp16Ops_l526_3;
  wire                when_Fp16Ops_l528_3;
  wire                when_Fp16Ops_l517_3;
  wire                when_Fp16Ops_l521_3;
  wire       [23:0]   _zz_when_Fp16Ops_l571_12;
  wire       [23:0]   _zz_when_Fp16Ops_l571_13;
  wire                _zz_when_Fp16Ops_l571_14;
  wire                _zz_when_Fp16Ops_l571_15;
  wire       [7:0]    _zz_when_Fp16Ops_l560_14;
  wire       [7:0]    _zz_when_Fp16Ops_l560_15;
  wire       [25:0]   _zz_when_Fp16Ops_l579_9;
  reg        [25:0]   _zz_when_Fp16Ops_l579_10;
  wire                when_Fp16Ops_l560_3;
  wire                when_Fp16Ops_l571_3;
  reg        [26:0]   _zz_when_Fp16Ops_l579_11;
  wire                when_Fp16Ops_l579_3;
  wire       [47:0]   _zz_when_Fp16Ops_l609_33;
  wire       [31:0]   _zz_when_Fp16Ops_l609_34;
  wire       [15:0]   _zz_when_Fp16Ops_l609_35;
  wire                _zz_when_Fp16Ops_l609_36;
  wire       [15:0]   _zz_when_Fp16Ops_l331_103;
  wire       [7:0]    _zz_when_Fp16Ops_l331_104;
  wire                _zz_when_Fp16Ops_l331_105;
  wire       [7:0]    _zz_when_Fp16Ops_l331_106;
  wire       [3:0]    _zz_when_Fp16Ops_l331_107;
  wire                _zz_when_Fp16Ops_l331_108;
  wire       [3:0]    _zz_when_Fp16Ops_l331_109;
  reg        [2:0]    _zz_when_Fp16Ops_l609_37;
  wire                when_Fp16Ops_l331_14;
  wire                when_Fp16Ops_l333_14;
  wire                when_Fp16Ops_l335_14;
  wire                when_Fp16Ops_l337_14;
  wire       [3:0]    _zz_when_Fp16Ops_l609_38;
  wire       [4:0]    _zz_when_Fp16Ops_l609_39;
  wire       [15:0]   _zz_when_Fp16Ops_l331_110;
  wire       [7:0]    _zz_when_Fp16Ops_l331_111;
  wire                _zz_when_Fp16Ops_l609_40;
  wire       [7:0]    _zz_when_Fp16Ops_l331_112;
  wire       [3:0]    _zz_when_Fp16Ops_l331_113;
  wire                _zz_when_Fp16Ops_l331_114;
  wire       [3:0]    _zz_when_Fp16Ops_l331_115;
  reg        [2:0]    _zz_when_Fp16Ops_l609_41;
  wire                when_Fp16Ops_l331_15;
  wire                when_Fp16Ops_l333_15;
  wire                when_Fp16Ops_l335_15;
  wire                when_Fp16Ops_l337_15;
  wire       [3:0]    _zz_when_Fp16Ops_l609_42;
  wire       [5:0]    _zz_when_Fp16Ops_l609_43;
  reg        [26:0]   _zz_when_Fp16Ops_l626_6;
  wire                when_Fp16Ops_l609_3;
  wire                when_Fp16Ops_l611_3;
  wire       [23:0]   _zz_when_Fp16Ops_l626_7;
  wire                when_Fp16Ops_l626_3;
  wire       [9:0]    _zz_when_Fp16Ops_l632_3;
  reg        [22:0]   _zz_accum_fp_3_1;
  wire                when_Fp16Ops_l632_3;
  wire                when_Fp16Ops_l634_3;
  wire                when_Fp16Ops_l520_3;
  wire                when_Fp16Ops_l530_3;
  wire                when_MacArrayV2_l264_4;
  wire       [15:0]   _zz_when_Fp16Ops_l80_52;
  wire       [15:0]   _zz_when_Fp16Ops_l80_53;
  wire       [15:0]   _zz_when_Fp16Ops_l80_54;
  reg        [15:0]   _zz_when_Fp16Ops_l473_20;
  wire                _zz_when_Fp16Ops_l473_21;
  wire                _zz_when_Fp16Ops_l82_48;
  wire                _zz_when_Fp16Ops_l82_49;
  wire                _zz_when_Fp16Ops_l82_50;
  wire                _zz_when_Fp16Ops_l82_51;
  wire                when_Fp16Ops_l80_12;
  wire       [21:0]   _zz_when_Fp16Ops_l112_12;
  wire                when_Fp16Ops_l112_12;
  reg        [9:0]    _zz_when_Fp16Ops_l125_36;
  reg                 _zz_when_Fp16Ops_l125_37;
  wire       [10:0]   _zz_when_Fp16Ops_l125_38;
  wire                when_Fp16Ops_l125_12;
  wire       [7:0]    _zz_when_Fp16Ops_l132_12;
  reg        [9:0]    _zz_when_Fp16Ops_l473_22;
  wire                when_Fp16Ops_l132_12;
  wire                when_Fp16Ops_l134_12;
  wire                when_Fp16Ops_l82_12;
  wire                when_Fp16Ops_l84_12;
  wire                when_Fp16Ops_l86_12;
  wire       [15:0]   _zz_when_Fp16Ops_l473_23;
  wire       [31:0]   _zz_when_Fp16Ops_l534_8;
  wire       [4:0]    _zz_when_Fp16Ops_l473_24;
  reg        [7:0]    _zz_when_Fp16Ops_l534_9;
  wire                when_Fp16Ops_l473_4;
  wire                when_Fp16Ops_l475_4;
  reg        [31:0]   _zz_accum_fp_4;
  wire                _zz_when_Fp16Ops_l521_8;
  wire                _zz_when_Fp16Ops_l521_9;
  wire       [7:0]    _zz_when_Fp16Ops_l560_16;
  wire       [7:0]    _zz_when_Fp16Ops_l560_17;
  wire                when_Fp16Ops_l532_4;
  wire                when_Fp16Ops_l534_4;
  wire                when_Fp16Ops_l526_4;
  wire                when_Fp16Ops_l528_4;
  wire                when_Fp16Ops_l517_4;
  wire                when_Fp16Ops_l521_4;
  wire       [23:0]   _zz_when_Fp16Ops_l571_16;
  wire       [23:0]   _zz_when_Fp16Ops_l571_17;
  wire                _zz_when_Fp16Ops_l571_18;
  wire                _zz_when_Fp16Ops_l571_19;
  wire       [7:0]    _zz_when_Fp16Ops_l560_18;
  wire       [7:0]    _zz_when_Fp16Ops_l560_19;
  wire       [25:0]   _zz_when_Fp16Ops_l579_12;
  reg        [25:0]   _zz_when_Fp16Ops_l579_13;
  wire                when_Fp16Ops_l560_4;
  wire                when_Fp16Ops_l571_4;
  reg        [26:0]   _zz_when_Fp16Ops_l579_14;
  wire                when_Fp16Ops_l579_4;
  wire       [47:0]   _zz_when_Fp16Ops_l609_44;
  wire       [31:0]   _zz_when_Fp16Ops_l609_45;
  wire       [15:0]   _zz_when_Fp16Ops_l609_46;
  wire                _zz_when_Fp16Ops_l609_47;
  wire       [15:0]   _zz_when_Fp16Ops_l331_116;
  wire       [7:0]    _zz_when_Fp16Ops_l331_117;
  wire                _zz_when_Fp16Ops_l331_118;
  wire       [7:0]    _zz_when_Fp16Ops_l331_119;
  wire       [3:0]    _zz_when_Fp16Ops_l331_120;
  wire                _zz_when_Fp16Ops_l331_121;
  wire       [3:0]    _zz_when_Fp16Ops_l331_122;
  reg        [2:0]    _zz_when_Fp16Ops_l609_48;
  wire                when_Fp16Ops_l331_16;
  wire                when_Fp16Ops_l333_16;
  wire                when_Fp16Ops_l335_16;
  wire                when_Fp16Ops_l337_16;
  wire       [3:0]    _zz_when_Fp16Ops_l609_49;
  wire       [4:0]    _zz_when_Fp16Ops_l609_50;
  wire       [15:0]   _zz_when_Fp16Ops_l331_123;
  wire       [7:0]    _zz_when_Fp16Ops_l331_124;
  wire                _zz_when_Fp16Ops_l609_51;
  wire       [7:0]    _zz_when_Fp16Ops_l331_125;
  wire       [3:0]    _zz_when_Fp16Ops_l331_126;
  wire                _zz_when_Fp16Ops_l331_127;
  wire       [3:0]    _zz_when_Fp16Ops_l331_128;
  reg        [2:0]    _zz_when_Fp16Ops_l609_52;
  wire                when_Fp16Ops_l331_17;
  wire                when_Fp16Ops_l333_17;
  wire                when_Fp16Ops_l335_17;
  wire                when_Fp16Ops_l337_17;
  wire       [3:0]    _zz_when_Fp16Ops_l609_53;
  wire       [5:0]    _zz_when_Fp16Ops_l609_54;
  reg        [26:0]   _zz_when_Fp16Ops_l626_8;
  wire                when_Fp16Ops_l609_4;
  wire                when_Fp16Ops_l611_4;
  wire       [23:0]   _zz_when_Fp16Ops_l626_9;
  wire                when_Fp16Ops_l626_4;
  wire       [9:0]    _zz_when_Fp16Ops_l632_4;
  reg        [22:0]   _zz_accum_fp_4_1;
  wire                when_Fp16Ops_l632_4;
  wire                when_Fp16Ops_l634_4;
  wire                when_Fp16Ops_l520_4;
  wire                when_Fp16Ops_l530_4;
  wire                when_MacArrayV2_l264_5;
  wire       [15:0]   _zz_when_Fp16Ops_l80_55;
  wire       [15:0]   _zz_when_Fp16Ops_l80_56;
  wire       [15:0]   _zz_when_Fp16Ops_l80_57;
  reg        [15:0]   _zz_when_Fp16Ops_l473_25;
  wire                _zz_when_Fp16Ops_l473_26;
  wire                _zz_when_Fp16Ops_l82_52;
  wire                _zz_when_Fp16Ops_l82_53;
  wire                _zz_when_Fp16Ops_l82_54;
  wire                _zz_when_Fp16Ops_l82_55;
  wire                when_Fp16Ops_l80_13;
  wire       [21:0]   _zz_when_Fp16Ops_l112_13;
  wire                when_Fp16Ops_l112_13;
  reg        [9:0]    _zz_when_Fp16Ops_l125_39;
  reg                 _zz_when_Fp16Ops_l125_40;
  wire       [10:0]   _zz_when_Fp16Ops_l125_41;
  wire                when_Fp16Ops_l125_13;
  wire       [7:0]    _zz_when_Fp16Ops_l132_13;
  reg        [9:0]    _zz_when_Fp16Ops_l473_27;
  wire                when_Fp16Ops_l132_13;
  wire                when_Fp16Ops_l134_13;
  wire                when_Fp16Ops_l82_13;
  wire                when_Fp16Ops_l84_13;
  wire                when_Fp16Ops_l86_13;
  wire       [15:0]   _zz_when_Fp16Ops_l473_28;
  wire       [31:0]   _zz_when_Fp16Ops_l534_10;
  wire       [4:0]    _zz_when_Fp16Ops_l473_29;
  reg        [7:0]    _zz_when_Fp16Ops_l534_11;
  wire                when_Fp16Ops_l473_5;
  wire                when_Fp16Ops_l475_5;
  reg        [31:0]   _zz_accum_fp_5;
  wire                _zz_when_Fp16Ops_l521_10;
  wire                _zz_when_Fp16Ops_l521_11;
  wire       [7:0]    _zz_when_Fp16Ops_l560_20;
  wire       [7:0]    _zz_when_Fp16Ops_l560_21;
  wire                when_Fp16Ops_l532_5;
  wire                when_Fp16Ops_l534_5;
  wire                when_Fp16Ops_l526_5;
  wire                when_Fp16Ops_l528_5;
  wire                when_Fp16Ops_l517_5;
  wire                when_Fp16Ops_l521_5;
  wire       [23:0]   _zz_when_Fp16Ops_l571_20;
  wire       [23:0]   _zz_when_Fp16Ops_l571_21;
  wire                _zz_when_Fp16Ops_l571_22;
  wire                _zz_when_Fp16Ops_l571_23;
  wire       [7:0]    _zz_when_Fp16Ops_l560_22;
  wire       [7:0]    _zz_when_Fp16Ops_l560_23;
  wire       [25:0]   _zz_when_Fp16Ops_l579_15;
  reg        [25:0]   _zz_when_Fp16Ops_l579_16;
  wire                when_Fp16Ops_l560_5;
  wire                when_Fp16Ops_l571_5;
  reg        [26:0]   _zz_when_Fp16Ops_l579_17;
  wire                when_Fp16Ops_l579_5;
  wire       [47:0]   _zz_when_Fp16Ops_l609_55;
  wire       [31:0]   _zz_when_Fp16Ops_l609_56;
  wire       [15:0]   _zz_when_Fp16Ops_l609_57;
  wire                _zz_when_Fp16Ops_l609_58;
  wire       [15:0]   _zz_when_Fp16Ops_l331_129;
  wire       [7:0]    _zz_when_Fp16Ops_l331_130;
  wire                _zz_when_Fp16Ops_l331_131;
  wire       [7:0]    _zz_when_Fp16Ops_l331_132;
  wire       [3:0]    _zz_when_Fp16Ops_l331_133;
  wire                _zz_when_Fp16Ops_l331_134;
  wire       [3:0]    _zz_when_Fp16Ops_l331_135;
  reg        [2:0]    _zz_when_Fp16Ops_l609_59;
  wire                when_Fp16Ops_l331_18;
  wire                when_Fp16Ops_l333_18;
  wire                when_Fp16Ops_l335_18;
  wire                when_Fp16Ops_l337_18;
  wire       [3:0]    _zz_when_Fp16Ops_l609_60;
  wire       [4:0]    _zz_when_Fp16Ops_l609_61;
  wire       [15:0]   _zz_when_Fp16Ops_l331_136;
  wire       [7:0]    _zz_when_Fp16Ops_l331_137;
  wire                _zz_when_Fp16Ops_l609_62;
  wire       [7:0]    _zz_when_Fp16Ops_l331_138;
  wire       [3:0]    _zz_when_Fp16Ops_l331_139;
  wire                _zz_when_Fp16Ops_l331_140;
  wire       [3:0]    _zz_when_Fp16Ops_l331_141;
  reg        [2:0]    _zz_when_Fp16Ops_l609_63;
  wire                when_Fp16Ops_l331_19;
  wire                when_Fp16Ops_l333_19;
  wire                when_Fp16Ops_l335_19;
  wire                when_Fp16Ops_l337_19;
  wire       [3:0]    _zz_when_Fp16Ops_l609_64;
  wire       [5:0]    _zz_when_Fp16Ops_l609_65;
  reg        [26:0]   _zz_when_Fp16Ops_l626_10;
  wire                when_Fp16Ops_l609_5;
  wire                when_Fp16Ops_l611_5;
  wire       [23:0]   _zz_when_Fp16Ops_l626_11;
  wire                when_Fp16Ops_l626_5;
  wire       [9:0]    _zz_when_Fp16Ops_l632_5;
  reg        [22:0]   _zz_accum_fp_5_1;
  wire                when_Fp16Ops_l632_5;
  wire                when_Fp16Ops_l634_5;
  wire                when_Fp16Ops_l520_5;
  wire                when_Fp16Ops_l530_5;
  wire                when_MacArrayV2_l264_6;
  wire       [15:0]   _zz_when_Fp16Ops_l80_58;
  wire       [15:0]   _zz_when_Fp16Ops_l80_59;
  wire       [15:0]   _zz_when_Fp16Ops_l80_60;
  reg        [15:0]   _zz_when_Fp16Ops_l473_30;
  wire                _zz_when_Fp16Ops_l473_31;
  wire                _zz_when_Fp16Ops_l82_56;
  wire                _zz_when_Fp16Ops_l82_57;
  wire                _zz_when_Fp16Ops_l82_58;
  wire                _zz_when_Fp16Ops_l82_59;
  wire                when_Fp16Ops_l80_14;
  wire       [21:0]   _zz_when_Fp16Ops_l112_14;
  wire                when_Fp16Ops_l112_14;
  reg        [9:0]    _zz_when_Fp16Ops_l125_42;
  reg                 _zz_when_Fp16Ops_l125_43;
  wire       [10:0]   _zz_when_Fp16Ops_l125_44;
  wire                when_Fp16Ops_l125_14;
  wire       [7:0]    _zz_when_Fp16Ops_l132_14;
  reg        [9:0]    _zz_when_Fp16Ops_l473_32;
  wire                when_Fp16Ops_l132_14;
  wire                when_Fp16Ops_l134_14;
  wire                when_Fp16Ops_l82_14;
  wire                when_Fp16Ops_l84_14;
  wire                when_Fp16Ops_l86_14;
  wire       [15:0]   _zz_when_Fp16Ops_l473_33;
  wire       [31:0]   _zz_when_Fp16Ops_l534_12;
  wire       [4:0]    _zz_when_Fp16Ops_l473_34;
  reg        [7:0]    _zz_when_Fp16Ops_l534_13;
  wire                when_Fp16Ops_l473_6;
  wire                when_Fp16Ops_l475_6;
  reg        [31:0]   _zz_accum_fp_6;
  wire                _zz_when_Fp16Ops_l521_12;
  wire                _zz_when_Fp16Ops_l521_13;
  wire       [7:0]    _zz_when_Fp16Ops_l560_24;
  wire       [7:0]    _zz_when_Fp16Ops_l560_25;
  wire                when_Fp16Ops_l532_6;
  wire                when_Fp16Ops_l534_6;
  wire                when_Fp16Ops_l526_6;
  wire                when_Fp16Ops_l528_6;
  wire                when_Fp16Ops_l517_6;
  wire                when_Fp16Ops_l521_6;
  wire       [23:0]   _zz_when_Fp16Ops_l571_24;
  wire       [23:0]   _zz_when_Fp16Ops_l571_25;
  wire                _zz_when_Fp16Ops_l571_26;
  wire                _zz_when_Fp16Ops_l571_27;
  wire       [7:0]    _zz_when_Fp16Ops_l560_26;
  wire       [7:0]    _zz_when_Fp16Ops_l560_27;
  wire       [25:0]   _zz_when_Fp16Ops_l579_18;
  reg        [25:0]   _zz_when_Fp16Ops_l579_19;
  wire                when_Fp16Ops_l560_6;
  wire                when_Fp16Ops_l571_6;
  reg        [26:0]   _zz_when_Fp16Ops_l579_20;
  wire                when_Fp16Ops_l579_6;
  wire       [47:0]   _zz_when_Fp16Ops_l609_66;
  wire       [31:0]   _zz_when_Fp16Ops_l609_67;
  wire       [15:0]   _zz_when_Fp16Ops_l609_68;
  wire                _zz_when_Fp16Ops_l609_69;
  wire       [15:0]   _zz_when_Fp16Ops_l331_142;
  wire       [7:0]    _zz_when_Fp16Ops_l331_143;
  wire                _zz_when_Fp16Ops_l331_144;
  wire       [7:0]    _zz_when_Fp16Ops_l331_145;
  wire       [3:0]    _zz_when_Fp16Ops_l331_146;
  wire                _zz_when_Fp16Ops_l331_147;
  wire       [3:0]    _zz_when_Fp16Ops_l331_148;
  reg        [2:0]    _zz_when_Fp16Ops_l609_70;
  wire                when_Fp16Ops_l331_20;
  wire                when_Fp16Ops_l333_20;
  wire                when_Fp16Ops_l335_20;
  wire                when_Fp16Ops_l337_20;
  wire       [3:0]    _zz_when_Fp16Ops_l609_71;
  wire       [4:0]    _zz_when_Fp16Ops_l609_72;
  wire       [15:0]   _zz_when_Fp16Ops_l331_149;
  wire       [7:0]    _zz_when_Fp16Ops_l331_150;
  wire                _zz_when_Fp16Ops_l609_73;
  wire       [7:0]    _zz_when_Fp16Ops_l331_151;
  wire       [3:0]    _zz_when_Fp16Ops_l331_152;
  wire                _zz_when_Fp16Ops_l331_153;
  wire       [3:0]    _zz_when_Fp16Ops_l331_154;
  reg        [2:0]    _zz_when_Fp16Ops_l609_74;
  wire                when_Fp16Ops_l331_21;
  wire                when_Fp16Ops_l333_21;
  wire                when_Fp16Ops_l335_21;
  wire                when_Fp16Ops_l337_21;
  wire       [3:0]    _zz_when_Fp16Ops_l609_75;
  wire       [5:0]    _zz_when_Fp16Ops_l609_76;
  reg        [26:0]   _zz_when_Fp16Ops_l626_12;
  wire                when_Fp16Ops_l609_6;
  wire                when_Fp16Ops_l611_6;
  wire       [23:0]   _zz_when_Fp16Ops_l626_13;
  wire                when_Fp16Ops_l626_6;
  wire       [9:0]    _zz_when_Fp16Ops_l632_6;
  reg        [22:0]   _zz_accum_fp_6_1;
  wire                when_Fp16Ops_l632_6;
  wire                when_Fp16Ops_l634_6;
  wire                when_Fp16Ops_l520_6;
  wire                when_Fp16Ops_l530_6;
  wire                when_MacArrayV2_l264_7;
  wire       [15:0]   _zz_when_Fp16Ops_l80_61;
  wire       [15:0]   _zz_when_Fp16Ops_l80_62;
  wire       [15:0]   _zz_when_Fp16Ops_l80_63;
  reg        [15:0]   _zz_when_Fp16Ops_l473_35;
  wire                _zz_when_Fp16Ops_l473_36;
  wire                _zz_when_Fp16Ops_l82_60;
  wire                _zz_when_Fp16Ops_l82_61;
  wire                _zz_when_Fp16Ops_l82_62;
  wire                _zz_when_Fp16Ops_l82_63;
  wire                when_Fp16Ops_l80_15;
  wire       [21:0]   _zz_when_Fp16Ops_l112_15;
  wire                when_Fp16Ops_l112_15;
  reg        [9:0]    _zz_when_Fp16Ops_l125_45;
  reg                 _zz_when_Fp16Ops_l125_46;
  wire       [10:0]   _zz_when_Fp16Ops_l125_47;
  wire                when_Fp16Ops_l125_15;
  wire       [7:0]    _zz_when_Fp16Ops_l132_15;
  reg        [9:0]    _zz_when_Fp16Ops_l473_37;
  wire                when_Fp16Ops_l132_15;
  wire                when_Fp16Ops_l134_15;
  wire                when_Fp16Ops_l82_15;
  wire                when_Fp16Ops_l84_15;
  wire                when_Fp16Ops_l86_15;
  wire       [15:0]   _zz_when_Fp16Ops_l473_38;
  wire       [31:0]   _zz_when_Fp16Ops_l534_14;
  wire       [4:0]    _zz_when_Fp16Ops_l473_39;
  reg        [7:0]    _zz_when_Fp16Ops_l534_15;
  wire                when_Fp16Ops_l473_7;
  wire                when_Fp16Ops_l475_7;
  reg        [31:0]   _zz_accum_fp_7;
  wire                _zz_when_Fp16Ops_l521_14;
  wire                _zz_when_Fp16Ops_l521_15;
  wire       [7:0]    _zz_when_Fp16Ops_l560_28;
  wire       [7:0]    _zz_when_Fp16Ops_l560_29;
  wire                when_Fp16Ops_l532_7;
  wire                when_Fp16Ops_l534_7;
  wire                when_Fp16Ops_l526_7;
  wire                when_Fp16Ops_l528_7;
  wire                when_Fp16Ops_l517_7;
  wire                when_Fp16Ops_l521_7;
  wire       [23:0]   _zz_when_Fp16Ops_l571_28;
  wire       [23:0]   _zz_when_Fp16Ops_l571_29;
  wire                _zz_when_Fp16Ops_l571_30;
  wire                _zz_when_Fp16Ops_l571_31;
  wire       [7:0]    _zz_when_Fp16Ops_l560_30;
  wire       [7:0]    _zz_when_Fp16Ops_l560_31;
  wire       [25:0]   _zz_when_Fp16Ops_l579_21;
  reg        [25:0]   _zz_when_Fp16Ops_l579_22;
  wire                when_Fp16Ops_l560_7;
  wire                when_Fp16Ops_l571_7;
  reg        [26:0]   _zz_when_Fp16Ops_l579_23;
  wire                when_Fp16Ops_l579_7;
  wire       [47:0]   _zz_when_Fp16Ops_l609_77;
  wire       [31:0]   _zz_when_Fp16Ops_l609_78;
  wire       [15:0]   _zz_when_Fp16Ops_l609_79;
  wire                _zz_when_Fp16Ops_l609_80;
  wire       [15:0]   _zz_when_Fp16Ops_l331_155;
  wire       [7:0]    _zz_when_Fp16Ops_l331_156;
  wire                _zz_when_Fp16Ops_l331_157;
  wire       [7:0]    _zz_when_Fp16Ops_l331_158;
  wire       [3:0]    _zz_when_Fp16Ops_l331_159;
  wire                _zz_when_Fp16Ops_l331_160;
  wire       [3:0]    _zz_when_Fp16Ops_l331_161;
  reg        [2:0]    _zz_when_Fp16Ops_l609_81;
  wire                when_Fp16Ops_l331_22;
  wire                when_Fp16Ops_l333_22;
  wire                when_Fp16Ops_l335_22;
  wire                when_Fp16Ops_l337_22;
  wire       [3:0]    _zz_when_Fp16Ops_l609_82;
  wire       [4:0]    _zz_when_Fp16Ops_l609_83;
  wire       [15:0]   _zz_when_Fp16Ops_l331_162;
  wire       [7:0]    _zz_when_Fp16Ops_l331_163;
  wire                _zz_when_Fp16Ops_l609_84;
  wire       [7:0]    _zz_when_Fp16Ops_l331_164;
  wire       [3:0]    _zz_when_Fp16Ops_l331_165;
  wire                _zz_when_Fp16Ops_l331_166;
  wire       [3:0]    _zz_when_Fp16Ops_l331_167;
  reg        [2:0]    _zz_when_Fp16Ops_l609_85;
  wire                when_Fp16Ops_l331_23;
  wire                when_Fp16Ops_l333_23;
  wire                when_Fp16Ops_l335_23;
  wire                when_Fp16Ops_l337_23;
  wire       [3:0]    _zz_when_Fp16Ops_l609_86;
  wire       [5:0]    _zz_when_Fp16Ops_l609_87;
  reg        [26:0]   _zz_when_Fp16Ops_l626_14;
  wire                when_Fp16Ops_l609_7;
  wire                when_Fp16Ops_l611_7;
  wire       [23:0]   _zz_when_Fp16Ops_l626_15;
  wire                when_Fp16Ops_l626_7;
  wire       [9:0]    _zz_when_Fp16Ops_l632_7;
  reg        [22:0]   _zz_accum_fp_7_1;
  wire                when_Fp16Ops_l632_7;
  wire                when_Fp16Ops_l634_7;
  wire                when_Fp16Ops_l520_7;
  wire                when_Fp16Ops_l530_7;
  wire                when_MacArrayV2_l279;
  wire                when_MacArrayV2_l282;
  wire                when_MacArrayV2_l311;
  reg        [15:0]   _zz_result_raw_reg_0;
  wire                _zz_result_raw_reg_0_1;
  wire       [7:0]    _zz_when_Fp16Ops_l665;
  wire       [22:0]   _zz_when_Fp16Ops_l682;
  wire                when_Fp16Ops_l659;
  wire       [10:0]   _zz_when_Fp16Ops_l682_1;
  wire                when_Fp16Ops_l682;
  wire       [9:0]    _zz_when_Fp16Ops_l688;
  reg        [9:0]    _zz_result_raw_reg_0_2;
  wire                when_Fp16Ops_l688;
  wire                when_Fp16Ops_l691;
  wire                when_Fp16Ops_l661;
  wire                when_Fp16Ops_l663;
  wire                when_Fp16Ops_l665;
  wire                when_MacArrayV2_l311_1;
  reg        [15:0]   _zz_result_raw_reg_1;
  wire                _zz_result_raw_reg_1_1;
  wire       [7:0]    _zz_when_Fp16Ops_l665_1;
  wire       [22:0]   _zz_when_Fp16Ops_l682_2;
  wire                when_Fp16Ops_l659_1;
  wire       [10:0]   _zz_when_Fp16Ops_l682_3;
  wire                when_Fp16Ops_l682_1;
  wire       [9:0]    _zz_when_Fp16Ops_l688_1;
  reg        [9:0]    _zz_result_raw_reg_1_2;
  wire                when_Fp16Ops_l688_1;
  wire                when_Fp16Ops_l691_1;
  wire                when_Fp16Ops_l661_1;
  wire                when_Fp16Ops_l663_1;
  wire                when_Fp16Ops_l665_1;
  wire                when_MacArrayV2_l311_2;
  reg        [15:0]   _zz_result_raw_reg_2;
  wire                _zz_result_raw_reg_2_1;
  wire       [7:0]    _zz_when_Fp16Ops_l665_2;
  wire       [22:0]   _zz_when_Fp16Ops_l682_4;
  wire                when_Fp16Ops_l659_2;
  wire       [10:0]   _zz_when_Fp16Ops_l682_5;
  wire                when_Fp16Ops_l682_2;
  wire       [9:0]    _zz_when_Fp16Ops_l688_2;
  reg        [9:0]    _zz_result_raw_reg_2_2;
  wire                when_Fp16Ops_l688_2;
  wire                when_Fp16Ops_l691_2;
  wire                when_Fp16Ops_l661_2;
  wire                when_Fp16Ops_l663_2;
  wire                when_Fp16Ops_l665_2;
  wire                when_MacArrayV2_l311_3;
  reg        [15:0]   _zz_result_raw_reg_3;
  wire                _zz_result_raw_reg_3_1;
  wire       [7:0]    _zz_when_Fp16Ops_l665_3;
  wire       [22:0]   _zz_when_Fp16Ops_l682_6;
  wire                when_Fp16Ops_l659_3;
  wire       [10:0]   _zz_when_Fp16Ops_l682_7;
  wire                when_Fp16Ops_l682_3;
  wire       [9:0]    _zz_when_Fp16Ops_l688_3;
  reg        [9:0]    _zz_result_raw_reg_3_2;
  wire                when_Fp16Ops_l688_3;
  wire                when_Fp16Ops_l691_3;
  wire                when_Fp16Ops_l661_3;
  wire                when_Fp16Ops_l663_3;
  wire                when_Fp16Ops_l665_3;
  wire                when_MacArrayV2_l311_4;
  reg        [15:0]   _zz_result_raw_reg_4;
  wire                _zz_result_raw_reg_4_1;
  wire       [7:0]    _zz_when_Fp16Ops_l665_4;
  wire       [22:0]   _zz_when_Fp16Ops_l682_8;
  wire                when_Fp16Ops_l659_4;
  wire       [10:0]   _zz_when_Fp16Ops_l682_9;
  wire                when_Fp16Ops_l682_4;
  wire       [9:0]    _zz_when_Fp16Ops_l688_4;
  reg        [9:0]    _zz_result_raw_reg_4_2;
  wire                when_Fp16Ops_l688_4;
  wire                when_Fp16Ops_l691_4;
  wire                when_Fp16Ops_l661_4;
  wire                when_Fp16Ops_l663_4;
  wire                when_Fp16Ops_l665_4;
  wire                when_MacArrayV2_l311_5;
  reg        [15:0]   _zz_result_raw_reg_5;
  wire                _zz_result_raw_reg_5_1;
  wire       [7:0]    _zz_when_Fp16Ops_l665_5;
  wire       [22:0]   _zz_when_Fp16Ops_l682_10;
  wire                when_Fp16Ops_l659_5;
  wire       [10:0]   _zz_when_Fp16Ops_l682_11;
  wire                when_Fp16Ops_l682_5;
  wire       [9:0]    _zz_when_Fp16Ops_l688_5;
  reg        [9:0]    _zz_result_raw_reg_5_2;
  wire                when_Fp16Ops_l688_5;
  wire                when_Fp16Ops_l691_5;
  wire                when_Fp16Ops_l661_5;
  wire                when_Fp16Ops_l663_5;
  wire                when_Fp16Ops_l665_5;
  wire                when_MacArrayV2_l311_6;
  reg        [15:0]   _zz_result_raw_reg_6;
  wire                _zz_result_raw_reg_6_1;
  wire       [7:0]    _zz_when_Fp16Ops_l665_6;
  wire       [22:0]   _zz_when_Fp16Ops_l682_12;
  wire                when_Fp16Ops_l659_6;
  wire       [10:0]   _zz_when_Fp16Ops_l682_13;
  wire                when_Fp16Ops_l682_6;
  wire       [9:0]    _zz_when_Fp16Ops_l688_6;
  reg        [9:0]    _zz_result_raw_reg_6_2;
  wire                when_Fp16Ops_l688_6;
  wire                when_Fp16Ops_l691_6;
  wire                when_Fp16Ops_l661_6;
  wire                when_Fp16Ops_l663_6;
  wire                when_Fp16Ops_l665_6;
  wire                when_MacArrayV2_l311_7;
  reg        [15:0]   _zz_result_raw_reg_7;
  wire                _zz_result_raw_reg_7_1;
  wire       [7:0]    _zz_when_Fp16Ops_l665_7;
  wire       [22:0]   _zz_when_Fp16Ops_l682_14;
  wire                when_Fp16Ops_l659_7;
  wire       [10:0]   _zz_when_Fp16Ops_l682_15;
  wire                when_Fp16Ops_l682_7;
  wire       [9:0]    _zz_when_Fp16Ops_l688_7;
  reg        [9:0]    _zz_result_raw_reg_7_2;
  wire                when_Fp16Ops_l688_7;
  wire                when_Fp16Ops_l691_7;
  wire                when_Fp16Ops_l661_7;
  wire                when_Fp16Ops_l663_7;
  wire                when_Fp16Ops_l665_7;
  wire                when_MacArrayV2_l319;
  reg        [15:0]   _zz_result_fp16_reg_0;
  wire                _zz_result_fp16_reg_0_1;
  wire       [7:0]    _zz_when_Fp16Ops_l665_8;
  wire       [22:0]   _zz_when_Fp16Ops_l682_16;
  wire                when_Fp16Ops_l659_8;
  wire       [10:0]   _zz_when_Fp16Ops_l682_17;
  wire                when_Fp16Ops_l682_8;
  wire       [9:0]    _zz_when_Fp16Ops_l688_8;
  reg        [9:0]    _zz_result_fp16_reg_0_2;
  wire                when_Fp16Ops_l688_8;
  wire                when_Fp16Ops_l691_8;
  wire                when_Fp16Ops_l661_8;
  wire                when_Fp16Ops_l663_8;
  wire                when_Fp16Ops_l665_8;
  reg        [15:0]   _zz_result_fp16_reg_1;
  wire                _zz_result_fp16_reg_1_1;
  wire       [7:0]    _zz_when_Fp16Ops_l665_9;
  wire       [22:0]   _zz_when_Fp16Ops_l682_18;
  wire                when_Fp16Ops_l659_9;
  wire       [10:0]   _zz_when_Fp16Ops_l682_19;
  wire                when_Fp16Ops_l682_9;
  wire       [9:0]    _zz_when_Fp16Ops_l688_9;
  reg        [9:0]    _zz_result_fp16_reg_1_2;
  wire                when_Fp16Ops_l688_9;
  wire                when_Fp16Ops_l691_9;
  wire                when_Fp16Ops_l661_9;
  wire                when_Fp16Ops_l663_9;
  wire                when_Fp16Ops_l665_9;
  reg        [15:0]   _zz_result_fp16_reg_2;
  wire                _zz_result_fp16_reg_2_1;
  wire       [7:0]    _zz_when_Fp16Ops_l665_10;
  wire       [22:0]   _zz_when_Fp16Ops_l682_20;
  wire                when_Fp16Ops_l659_10;
  wire       [10:0]   _zz_when_Fp16Ops_l682_21;
  wire                when_Fp16Ops_l682_10;
  wire       [9:0]    _zz_when_Fp16Ops_l688_10;
  reg        [9:0]    _zz_result_fp16_reg_2_2;
  wire                when_Fp16Ops_l688_10;
  wire                when_Fp16Ops_l691_10;
  wire                when_Fp16Ops_l661_10;
  wire                when_Fp16Ops_l663_10;
  wire                when_Fp16Ops_l665_10;
  reg        [15:0]   _zz_result_fp16_reg_3;
  wire                _zz_result_fp16_reg_3_1;
  wire       [7:0]    _zz_when_Fp16Ops_l665_11;
  wire       [22:0]   _zz_when_Fp16Ops_l682_22;
  wire                when_Fp16Ops_l659_11;
  wire       [10:0]   _zz_when_Fp16Ops_l682_23;
  wire                when_Fp16Ops_l682_11;
  wire       [9:0]    _zz_when_Fp16Ops_l688_11;
  reg        [9:0]    _zz_result_fp16_reg_3_2;
  wire                when_Fp16Ops_l688_11;
  wire                when_Fp16Ops_l691_11;
  wire                when_Fp16Ops_l661_11;
  wire                when_Fp16Ops_l663_11;
  wire                when_Fp16Ops_l665_11;
  reg        [15:0]   _zz_result_fp16_reg_4;
  wire                _zz_result_fp16_reg_4_1;
  wire       [7:0]    _zz_when_Fp16Ops_l665_12;
  wire       [22:0]   _zz_when_Fp16Ops_l682_24;
  wire                when_Fp16Ops_l659_12;
  wire       [10:0]   _zz_when_Fp16Ops_l682_25;
  wire                when_Fp16Ops_l682_12;
  wire       [9:0]    _zz_when_Fp16Ops_l688_12;
  reg        [9:0]    _zz_result_fp16_reg_4_2;
  wire                when_Fp16Ops_l688_12;
  wire                when_Fp16Ops_l691_12;
  wire                when_Fp16Ops_l661_12;
  wire                when_Fp16Ops_l663_12;
  wire                when_Fp16Ops_l665_12;
  reg        [15:0]   _zz_result_fp16_reg_5;
  wire                _zz_result_fp16_reg_5_1;
  wire       [7:0]    _zz_when_Fp16Ops_l665_13;
  wire       [22:0]   _zz_when_Fp16Ops_l682_26;
  wire                when_Fp16Ops_l659_13;
  wire       [10:0]   _zz_when_Fp16Ops_l682_27;
  wire                when_Fp16Ops_l682_13;
  wire       [9:0]    _zz_when_Fp16Ops_l688_13;
  reg        [9:0]    _zz_result_fp16_reg_5_2;
  wire                when_Fp16Ops_l688_13;
  wire                when_Fp16Ops_l691_13;
  wire                when_Fp16Ops_l661_13;
  wire                when_Fp16Ops_l663_13;
  wire                when_Fp16Ops_l665_13;
  reg        [15:0]   _zz_result_fp16_reg_6;
  wire                _zz_result_fp16_reg_6_1;
  wire       [7:0]    _zz_when_Fp16Ops_l665_14;
  wire       [22:0]   _zz_when_Fp16Ops_l682_28;
  wire                when_Fp16Ops_l659_14;
  wire       [10:0]   _zz_when_Fp16Ops_l682_29;
  wire                when_Fp16Ops_l682_14;
  wire       [9:0]    _zz_when_Fp16Ops_l688_14;
  reg        [9:0]    _zz_result_fp16_reg_6_2;
  wire                when_Fp16Ops_l688_14;
  wire                when_Fp16Ops_l691_14;
  wire                when_Fp16Ops_l661_14;
  wire                when_Fp16Ops_l663_14;
  wire                when_Fp16Ops_l665_14;
  reg        [15:0]   _zz_result_fp16_reg_7;
  wire                _zz_result_fp16_reg_7_1;
  wire       [7:0]    _zz_when_Fp16Ops_l665_15;
  wire       [22:0]   _zz_when_Fp16Ops_l682_30;
  wire                when_Fp16Ops_l659_15;
  wire       [10:0]   _zz_when_Fp16Ops_l682_31;
  wire                when_Fp16Ops_l682_15;
  wire       [9:0]    _zz_when_Fp16Ops_l688_15;
  reg        [9:0]    _zz_result_fp16_reg_7_2;
  wire                when_Fp16Ops_l688_15;
  wire                when_Fp16Ops_l691_15;
  wire                when_Fp16Ops_l661_15;
  wire                when_Fp16Ops_l663_15;
  wire                when_Fp16Ops_l665_15;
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
  assign _zz__zz_when_Fp16Ops_l400 = (- accum_int_0);
  assign _zz__zz_when_Fp16Ops_l406_2 = (4'b0100 + _zz__zz_when_Fp16Ops_l406_2_1);
  assign _zz__zz_when_Fp16Ops_l406_2_1 = {1'd0, _zz_when_Fp16Ops_l406_1};
  assign _zz__zz_when_Fp16Ops_l406_2_2 = {1'd0, _zz_when_Fp16Ops_l406_1};
  assign _zz__zz_when_Fp16Ops_l406_3 = (5'h08 + _zz__zz_when_Fp16Ops_l406_3_1);
  assign _zz__zz_when_Fp16Ops_l406_3_1 = {1'd0, _zz_when_Fp16Ops_l406_2};
  assign _zz__zz_when_Fp16Ops_l406_3_2 = {1'd0, _zz_when_Fp16Ops_l406_2};
  assign _zz__zz_when_Fp16Ops_l406_4 = (6'h10 + _zz__zz_when_Fp16Ops_l406_4_1);
  assign _zz__zz_when_Fp16Ops_l406_4_1 = {1'd0, _zz_when_Fp16Ops_l406_3};
  assign _zz__zz_when_Fp16Ops_l406_4_2 = {1'd0, _zz_when_Fp16Ops_l406_3};
  assign _zz__zz_when_Fp16Ops_l400_2_1 = _zz_when_Fp16Ops_l400_1[30 : 21];
  assign _zz__zz_when_Fp16Ops_l400_2 = {1'd0, _zz__zz_when_Fp16Ops_l400_2_1};
  assign _zz__zz_when_Fp16Ops_l400_2_3 = _zz_when_Fp16Ops_l400_1[20];
  assign _zz__zz_when_Fp16Ops_l400_2_2 = {10'd0, _zz__zz_when_Fp16Ops_l400_2_3};
  assign _zz__zz_when_Fp16Ops_l406_5 = (7'h2e - _zz__zz_when_Fp16Ops_l406_5_1);
  assign _zz__zz_when_Fp16Ops_l406_5_1 = {1'd0, _zz_when_Fp16Ops_l406_4};
  assign _zz__zz_when_Fp16Ops_l406_5_3 = when_Fp16Ops_l400;
  assign _zz__zz_when_Fp16Ops_l406_5_2 = {6'd0, _zz__zz_when_Fp16Ops_l406_5_3};
  assign _zz__zz_when_Fp16Ops_l125_2 = {1'd0, _zz_when_Fp16Ops_l125};
  assign _zz__zz_when_Fp16Ops_l125_2_2 = _zz_when_Fp16Ops_l125_1;
  assign _zz__zz_when_Fp16Ops_l125_2_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_2_2};
  assign _zz__zz_when_Fp16Ops_l132 = ($signed(_zz__zz_when_Fp16Ops_l132_1) + $signed(_zz__zz_when_Fp16Ops_l132_9));
  assign _zz__zz_when_Fp16Ops_l132_1 = ($signed(_zz__zz_when_Fp16Ops_l132_2) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_2 = ($signed(_zz__zz_when_Fp16Ops_l132_3) + $signed(_zz__zz_when_Fp16Ops_l132_6));
  assign _zz__zz_when_Fp16Ops_l132_3 = _zz__zz_when_Fp16Ops_l132_4;
  assign _zz__zz_when_Fp16Ops_l132_5 = _zz_when_Fp16Ops_l80_3[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_4 = {3'd0, _zz__zz_when_Fp16Ops_l132_5};
  assign _zz__zz_when_Fp16Ops_l132_6 = _zz__zz_when_Fp16Ops_l132_7;
  assign _zz__zz_when_Fp16Ops_l132_8 = _zz_when_Fp16Ops_l80_4[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_7 = {3'd0, _zz__zz_when_Fp16Ops_l132_8};
  assign _zz__zz_when_Fp16Ops_l132_9 = _zz__zz_when_Fp16Ops_l132_10;
  assign _zz__zz_when_Fp16Ops_l132_11 = when_Fp16Ops_l112;
  assign _zz__zz_when_Fp16Ops_l132_10 = {7'd0, _zz__zz_when_Fp16Ops_l132_11};
  assign _zz__zz_when_Fp16Ops_l132_12 = _zz__zz_when_Fp16Ops_l132_13;
  assign _zz__zz_when_Fp16Ops_l132_14 = when_Fp16Ops_l125;
  assign _zz__zz_when_Fp16Ops_l132_13 = {7'd0, _zz__zz_when_Fp16Ops_l132_14};
  assign _zz__zz_dequant_fp16_0 = _zz_when_Fp16Ops_l132[4 : 0];
  assign _zz__zz_when_Fp16Ops_l400_3 = (- accum_int_1);
  assign _zz__zz_when_Fp16Ops_l406_8 = (4'b0100 + _zz__zz_when_Fp16Ops_l406_8_1);
  assign _zz__zz_when_Fp16Ops_l406_8_1 = {1'd0, _zz_when_Fp16Ops_l406_7};
  assign _zz__zz_when_Fp16Ops_l406_8_2 = {1'd0, _zz_when_Fp16Ops_l406_7};
  assign _zz__zz_when_Fp16Ops_l406_9 = (5'h08 + _zz__zz_when_Fp16Ops_l406_9_1);
  assign _zz__zz_when_Fp16Ops_l406_9_1 = {1'd0, _zz_when_Fp16Ops_l406_8};
  assign _zz__zz_when_Fp16Ops_l406_9_2 = {1'd0, _zz_when_Fp16Ops_l406_8};
  assign _zz__zz_when_Fp16Ops_l406_10 = (6'h10 + _zz__zz_when_Fp16Ops_l406_10_1);
  assign _zz__zz_when_Fp16Ops_l406_10_1 = {1'd0, _zz_when_Fp16Ops_l406_9};
  assign _zz__zz_when_Fp16Ops_l406_10_2 = {1'd0, _zz_when_Fp16Ops_l406_9};
  assign _zz__zz_when_Fp16Ops_l400_5_1 = _zz_when_Fp16Ops_l400_4[30 : 21];
  assign _zz__zz_when_Fp16Ops_l400_5 = {1'd0, _zz__zz_when_Fp16Ops_l400_5_1};
  assign _zz__zz_when_Fp16Ops_l400_5_3 = _zz_when_Fp16Ops_l400_4[20];
  assign _zz__zz_when_Fp16Ops_l400_5_2 = {10'd0, _zz__zz_when_Fp16Ops_l400_5_3};
  assign _zz__zz_when_Fp16Ops_l406_11 = (7'h2e - _zz__zz_when_Fp16Ops_l406_11_1);
  assign _zz__zz_when_Fp16Ops_l406_11_1 = {1'd0, _zz_when_Fp16Ops_l406_10};
  assign _zz__zz_when_Fp16Ops_l406_11_3 = when_Fp16Ops_l400_1;
  assign _zz__zz_when_Fp16Ops_l406_11_2 = {6'd0, _zz__zz_when_Fp16Ops_l406_11_3};
  assign _zz__zz_when_Fp16Ops_l125_5 = {1'd0, _zz_when_Fp16Ops_l125_3};
  assign _zz__zz_when_Fp16Ops_l125_5_2 = _zz_when_Fp16Ops_l125_4;
  assign _zz__zz_when_Fp16Ops_l125_5_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_5_2};
  assign _zz__zz_when_Fp16Ops_l132_1_1 = ($signed(_zz__zz_when_Fp16Ops_l132_1_2) + $signed(_zz__zz_when_Fp16Ops_l132_1_10));
  assign _zz__zz_when_Fp16Ops_l132_1_2 = ($signed(_zz__zz_when_Fp16Ops_l132_1_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_1_3 = ($signed(_zz__zz_when_Fp16Ops_l132_1_4) + $signed(_zz__zz_when_Fp16Ops_l132_1_7));
  assign _zz__zz_when_Fp16Ops_l132_1_4 = _zz__zz_when_Fp16Ops_l132_1_5;
  assign _zz__zz_when_Fp16Ops_l132_1_6 = _zz_when_Fp16Ops_l80_8[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_1_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_1_6};
  assign _zz__zz_when_Fp16Ops_l132_1_7 = _zz__zz_when_Fp16Ops_l132_1_8;
  assign _zz__zz_when_Fp16Ops_l132_1_9 = _zz_when_Fp16Ops_l80_9[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_1_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_1_9};
  assign _zz__zz_when_Fp16Ops_l132_1_10 = _zz__zz_when_Fp16Ops_l132_1_11;
  assign _zz__zz_when_Fp16Ops_l132_1_12 = when_Fp16Ops_l112_1;
  assign _zz__zz_when_Fp16Ops_l132_1_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_1_12};
  assign _zz__zz_when_Fp16Ops_l132_1_13 = _zz__zz_when_Fp16Ops_l132_1_14;
  assign _zz__zz_when_Fp16Ops_l132_1_15 = when_Fp16Ops_l125_1;
  assign _zz__zz_when_Fp16Ops_l132_1_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_1_15};
  assign _zz__zz_dequant_fp16_1 = _zz_when_Fp16Ops_l132_1[4 : 0];
  assign _zz__zz_when_Fp16Ops_l400_6 = (- accum_int_2);
  assign _zz__zz_when_Fp16Ops_l406_14 = (4'b0100 + _zz__zz_when_Fp16Ops_l406_14_1);
  assign _zz__zz_when_Fp16Ops_l406_14_1 = {1'd0, _zz_when_Fp16Ops_l406_13};
  assign _zz__zz_when_Fp16Ops_l406_14_2 = {1'd0, _zz_when_Fp16Ops_l406_13};
  assign _zz__zz_when_Fp16Ops_l406_15 = (5'h08 + _zz__zz_when_Fp16Ops_l406_15_1);
  assign _zz__zz_when_Fp16Ops_l406_15_1 = {1'd0, _zz_when_Fp16Ops_l406_14};
  assign _zz__zz_when_Fp16Ops_l406_15_2 = {1'd0, _zz_when_Fp16Ops_l406_14};
  assign _zz__zz_when_Fp16Ops_l406_16 = (6'h10 + _zz__zz_when_Fp16Ops_l406_16_1);
  assign _zz__zz_when_Fp16Ops_l406_16_1 = {1'd0, _zz_when_Fp16Ops_l406_15};
  assign _zz__zz_when_Fp16Ops_l406_16_2 = {1'd0, _zz_when_Fp16Ops_l406_15};
  assign _zz__zz_when_Fp16Ops_l400_8_1 = _zz_when_Fp16Ops_l400_7[30 : 21];
  assign _zz__zz_when_Fp16Ops_l400_8 = {1'd0, _zz__zz_when_Fp16Ops_l400_8_1};
  assign _zz__zz_when_Fp16Ops_l400_8_3 = _zz_when_Fp16Ops_l400_7[20];
  assign _zz__zz_when_Fp16Ops_l400_8_2 = {10'd0, _zz__zz_when_Fp16Ops_l400_8_3};
  assign _zz__zz_when_Fp16Ops_l406_17 = (7'h2e - _zz__zz_when_Fp16Ops_l406_17_1);
  assign _zz__zz_when_Fp16Ops_l406_17_1 = {1'd0, _zz_when_Fp16Ops_l406_16};
  assign _zz__zz_when_Fp16Ops_l406_17_3 = when_Fp16Ops_l400_2;
  assign _zz__zz_when_Fp16Ops_l406_17_2 = {6'd0, _zz__zz_when_Fp16Ops_l406_17_3};
  assign _zz__zz_when_Fp16Ops_l125_8 = {1'd0, _zz_when_Fp16Ops_l125_6};
  assign _zz__zz_when_Fp16Ops_l125_8_2 = _zz_when_Fp16Ops_l125_7;
  assign _zz__zz_when_Fp16Ops_l125_8_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_8_2};
  assign _zz__zz_when_Fp16Ops_l132_2_1 = ($signed(_zz__zz_when_Fp16Ops_l132_2_2) + $signed(_zz__zz_when_Fp16Ops_l132_2_10));
  assign _zz__zz_when_Fp16Ops_l132_2_2 = ($signed(_zz__zz_when_Fp16Ops_l132_2_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_2_3 = ($signed(_zz__zz_when_Fp16Ops_l132_2_4) + $signed(_zz__zz_when_Fp16Ops_l132_2_7));
  assign _zz__zz_when_Fp16Ops_l132_2_4 = _zz__zz_when_Fp16Ops_l132_2_5;
  assign _zz__zz_when_Fp16Ops_l132_2_6 = _zz_when_Fp16Ops_l80_13[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_2_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_2_6};
  assign _zz__zz_when_Fp16Ops_l132_2_7 = _zz__zz_when_Fp16Ops_l132_2_8;
  assign _zz__zz_when_Fp16Ops_l132_2_9 = _zz_when_Fp16Ops_l80_14[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_2_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_2_9};
  assign _zz__zz_when_Fp16Ops_l132_2_10 = _zz__zz_when_Fp16Ops_l132_2_11;
  assign _zz__zz_when_Fp16Ops_l132_2_12 = when_Fp16Ops_l112_2;
  assign _zz__zz_when_Fp16Ops_l132_2_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_2_12};
  assign _zz__zz_when_Fp16Ops_l132_2_13 = _zz__zz_when_Fp16Ops_l132_2_14;
  assign _zz__zz_when_Fp16Ops_l132_2_15 = when_Fp16Ops_l125_2;
  assign _zz__zz_when_Fp16Ops_l132_2_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_2_15};
  assign _zz__zz_dequant_fp16_2 = _zz_when_Fp16Ops_l132_2[4 : 0];
  assign _zz__zz_when_Fp16Ops_l400_9 = (- accum_int_3);
  assign _zz__zz_when_Fp16Ops_l406_20 = (4'b0100 + _zz__zz_when_Fp16Ops_l406_20_1);
  assign _zz__zz_when_Fp16Ops_l406_20_1 = {1'd0, _zz_when_Fp16Ops_l406_19};
  assign _zz__zz_when_Fp16Ops_l406_20_2 = {1'd0, _zz_when_Fp16Ops_l406_19};
  assign _zz__zz_when_Fp16Ops_l406_21 = (5'h08 + _zz__zz_when_Fp16Ops_l406_21_1);
  assign _zz__zz_when_Fp16Ops_l406_21_1 = {1'd0, _zz_when_Fp16Ops_l406_20};
  assign _zz__zz_when_Fp16Ops_l406_21_2 = {1'd0, _zz_when_Fp16Ops_l406_20};
  assign _zz__zz_when_Fp16Ops_l406_22 = (6'h10 + _zz__zz_when_Fp16Ops_l406_22_1);
  assign _zz__zz_when_Fp16Ops_l406_22_1 = {1'd0, _zz_when_Fp16Ops_l406_21};
  assign _zz__zz_when_Fp16Ops_l406_22_2 = {1'd0, _zz_when_Fp16Ops_l406_21};
  assign _zz__zz_when_Fp16Ops_l400_11_1 = _zz_when_Fp16Ops_l400_10[30 : 21];
  assign _zz__zz_when_Fp16Ops_l400_11 = {1'd0, _zz__zz_when_Fp16Ops_l400_11_1};
  assign _zz__zz_when_Fp16Ops_l400_11_3 = _zz_when_Fp16Ops_l400_10[20];
  assign _zz__zz_when_Fp16Ops_l400_11_2 = {10'd0, _zz__zz_when_Fp16Ops_l400_11_3};
  assign _zz__zz_when_Fp16Ops_l406_23 = (7'h2e - _zz__zz_when_Fp16Ops_l406_23_1);
  assign _zz__zz_when_Fp16Ops_l406_23_1 = {1'd0, _zz_when_Fp16Ops_l406_22};
  assign _zz__zz_when_Fp16Ops_l406_23_3 = when_Fp16Ops_l400_3;
  assign _zz__zz_when_Fp16Ops_l406_23_2 = {6'd0, _zz__zz_when_Fp16Ops_l406_23_3};
  assign _zz__zz_when_Fp16Ops_l125_11 = {1'd0, _zz_when_Fp16Ops_l125_9};
  assign _zz__zz_when_Fp16Ops_l125_11_2 = _zz_when_Fp16Ops_l125_10;
  assign _zz__zz_when_Fp16Ops_l125_11_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_11_2};
  assign _zz__zz_when_Fp16Ops_l132_3_1 = ($signed(_zz__zz_when_Fp16Ops_l132_3_2) + $signed(_zz__zz_when_Fp16Ops_l132_3_10));
  assign _zz__zz_when_Fp16Ops_l132_3_2 = ($signed(_zz__zz_when_Fp16Ops_l132_3_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_3_3 = ($signed(_zz__zz_when_Fp16Ops_l132_3_4) + $signed(_zz__zz_when_Fp16Ops_l132_3_7));
  assign _zz__zz_when_Fp16Ops_l132_3_4 = _zz__zz_when_Fp16Ops_l132_3_5;
  assign _zz__zz_when_Fp16Ops_l132_3_6 = _zz_when_Fp16Ops_l80_18[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_3_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_3_6};
  assign _zz__zz_when_Fp16Ops_l132_3_7 = _zz__zz_when_Fp16Ops_l132_3_8;
  assign _zz__zz_when_Fp16Ops_l132_3_9 = _zz_when_Fp16Ops_l80_19[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_3_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_3_9};
  assign _zz__zz_when_Fp16Ops_l132_3_10 = _zz__zz_when_Fp16Ops_l132_3_11;
  assign _zz__zz_when_Fp16Ops_l132_3_12 = when_Fp16Ops_l112_3;
  assign _zz__zz_when_Fp16Ops_l132_3_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_3_12};
  assign _zz__zz_when_Fp16Ops_l132_3_13 = _zz__zz_when_Fp16Ops_l132_3_14;
  assign _zz__zz_when_Fp16Ops_l132_3_15 = when_Fp16Ops_l125_3;
  assign _zz__zz_when_Fp16Ops_l132_3_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_3_15};
  assign _zz__zz_dequant_fp16_3 = _zz_when_Fp16Ops_l132_3[4 : 0];
  assign _zz__zz_when_Fp16Ops_l400_12 = (- accum_int_4);
  assign _zz__zz_when_Fp16Ops_l406_26 = (4'b0100 + _zz__zz_when_Fp16Ops_l406_26_1);
  assign _zz__zz_when_Fp16Ops_l406_26_1 = {1'd0, _zz_when_Fp16Ops_l406_25};
  assign _zz__zz_when_Fp16Ops_l406_26_2 = {1'd0, _zz_when_Fp16Ops_l406_25};
  assign _zz__zz_when_Fp16Ops_l406_27 = (5'h08 + _zz__zz_when_Fp16Ops_l406_27_1);
  assign _zz__zz_when_Fp16Ops_l406_27_1 = {1'd0, _zz_when_Fp16Ops_l406_26};
  assign _zz__zz_when_Fp16Ops_l406_27_2 = {1'd0, _zz_when_Fp16Ops_l406_26};
  assign _zz__zz_when_Fp16Ops_l406_28 = (6'h10 + _zz__zz_when_Fp16Ops_l406_28_1);
  assign _zz__zz_when_Fp16Ops_l406_28_1 = {1'd0, _zz_when_Fp16Ops_l406_27};
  assign _zz__zz_when_Fp16Ops_l406_28_2 = {1'd0, _zz_when_Fp16Ops_l406_27};
  assign _zz__zz_when_Fp16Ops_l400_14_1 = _zz_when_Fp16Ops_l400_13[30 : 21];
  assign _zz__zz_when_Fp16Ops_l400_14 = {1'd0, _zz__zz_when_Fp16Ops_l400_14_1};
  assign _zz__zz_when_Fp16Ops_l400_14_3 = _zz_when_Fp16Ops_l400_13[20];
  assign _zz__zz_when_Fp16Ops_l400_14_2 = {10'd0, _zz__zz_when_Fp16Ops_l400_14_3};
  assign _zz__zz_when_Fp16Ops_l406_29 = (7'h2e - _zz__zz_when_Fp16Ops_l406_29_1);
  assign _zz__zz_when_Fp16Ops_l406_29_1 = {1'd0, _zz_when_Fp16Ops_l406_28};
  assign _zz__zz_when_Fp16Ops_l406_29_3 = when_Fp16Ops_l400_4;
  assign _zz__zz_when_Fp16Ops_l406_29_2 = {6'd0, _zz__zz_when_Fp16Ops_l406_29_3};
  assign _zz__zz_when_Fp16Ops_l125_14 = {1'd0, _zz_when_Fp16Ops_l125_12};
  assign _zz__zz_when_Fp16Ops_l125_14_2 = _zz_when_Fp16Ops_l125_13;
  assign _zz__zz_when_Fp16Ops_l125_14_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_14_2};
  assign _zz__zz_when_Fp16Ops_l132_4_1 = ($signed(_zz__zz_when_Fp16Ops_l132_4_2) + $signed(_zz__zz_when_Fp16Ops_l132_4_10));
  assign _zz__zz_when_Fp16Ops_l132_4_2 = ($signed(_zz__zz_when_Fp16Ops_l132_4_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_4_3 = ($signed(_zz__zz_when_Fp16Ops_l132_4_4) + $signed(_zz__zz_when_Fp16Ops_l132_4_7));
  assign _zz__zz_when_Fp16Ops_l132_4_4 = _zz__zz_when_Fp16Ops_l132_4_5;
  assign _zz__zz_when_Fp16Ops_l132_4_6 = _zz_when_Fp16Ops_l80_23[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_4_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_4_6};
  assign _zz__zz_when_Fp16Ops_l132_4_7 = _zz__zz_when_Fp16Ops_l132_4_8;
  assign _zz__zz_when_Fp16Ops_l132_4_9 = _zz_when_Fp16Ops_l80_24[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_4_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_4_9};
  assign _zz__zz_when_Fp16Ops_l132_4_10 = _zz__zz_when_Fp16Ops_l132_4_11;
  assign _zz__zz_when_Fp16Ops_l132_4_12 = when_Fp16Ops_l112_4;
  assign _zz__zz_when_Fp16Ops_l132_4_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_4_12};
  assign _zz__zz_when_Fp16Ops_l132_4_13 = _zz__zz_when_Fp16Ops_l132_4_14;
  assign _zz__zz_when_Fp16Ops_l132_4_15 = when_Fp16Ops_l125_4;
  assign _zz__zz_when_Fp16Ops_l132_4_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_4_15};
  assign _zz__zz_dequant_fp16_4 = _zz_when_Fp16Ops_l132_4[4 : 0];
  assign _zz__zz_when_Fp16Ops_l400_15 = (- accum_int_5);
  assign _zz__zz_when_Fp16Ops_l406_32 = (4'b0100 + _zz__zz_when_Fp16Ops_l406_32_1);
  assign _zz__zz_when_Fp16Ops_l406_32_1 = {1'd0, _zz_when_Fp16Ops_l406_31};
  assign _zz__zz_when_Fp16Ops_l406_32_2 = {1'd0, _zz_when_Fp16Ops_l406_31};
  assign _zz__zz_when_Fp16Ops_l406_33 = (5'h08 + _zz__zz_when_Fp16Ops_l406_33_1);
  assign _zz__zz_when_Fp16Ops_l406_33_1 = {1'd0, _zz_when_Fp16Ops_l406_32};
  assign _zz__zz_when_Fp16Ops_l406_33_2 = {1'd0, _zz_when_Fp16Ops_l406_32};
  assign _zz__zz_when_Fp16Ops_l406_34 = (6'h10 + _zz__zz_when_Fp16Ops_l406_34_1);
  assign _zz__zz_when_Fp16Ops_l406_34_1 = {1'd0, _zz_when_Fp16Ops_l406_33};
  assign _zz__zz_when_Fp16Ops_l406_34_2 = {1'd0, _zz_when_Fp16Ops_l406_33};
  assign _zz__zz_when_Fp16Ops_l400_17_1 = _zz_when_Fp16Ops_l400_16[30 : 21];
  assign _zz__zz_when_Fp16Ops_l400_17 = {1'd0, _zz__zz_when_Fp16Ops_l400_17_1};
  assign _zz__zz_when_Fp16Ops_l400_17_3 = _zz_when_Fp16Ops_l400_16[20];
  assign _zz__zz_when_Fp16Ops_l400_17_2 = {10'd0, _zz__zz_when_Fp16Ops_l400_17_3};
  assign _zz__zz_when_Fp16Ops_l406_35 = (7'h2e - _zz__zz_when_Fp16Ops_l406_35_1);
  assign _zz__zz_when_Fp16Ops_l406_35_1 = {1'd0, _zz_when_Fp16Ops_l406_34};
  assign _zz__zz_when_Fp16Ops_l406_35_3 = when_Fp16Ops_l400_5;
  assign _zz__zz_when_Fp16Ops_l406_35_2 = {6'd0, _zz__zz_when_Fp16Ops_l406_35_3};
  assign _zz__zz_when_Fp16Ops_l125_17 = {1'd0, _zz_when_Fp16Ops_l125_15};
  assign _zz__zz_when_Fp16Ops_l125_17_2 = _zz_when_Fp16Ops_l125_16;
  assign _zz__zz_when_Fp16Ops_l125_17_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_17_2};
  assign _zz__zz_when_Fp16Ops_l132_5_1 = ($signed(_zz__zz_when_Fp16Ops_l132_5_2) + $signed(_zz__zz_when_Fp16Ops_l132_5_10));
  assign _zz__zz_when_Fp16Ops_l132_5_2 = ($signed(_zz__zz_when_Fp16Ops_l132_5_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_5_3 = ($signed(_zz__zz_when_Fp16Ops_l132_5_4) + $signed(_zz__zz_when_Fp16Ops_l132_5_7));
  assign _zz__zz_when_Fp16Ops_l132_5_4 = _zz__zz_when_Fp16Ops_l132_5_5;
  assign _zz__zz_when_Fp16Ops_l132_5_6 = _zz_when_Fp16Ops_l80_28[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_5_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_5_6};
  assign _zz__zz_when_Fp16Ops_l132_5_7 = _zz__zz_when_Fp16Ops_l132_5_8;
  assign _zz__zz_when_Fp16Ops_l132_5_9 = _zz_when_Fp16Ops_l80_29[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_5_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_5_9};
  assign _zz__zz_when_Fp16Ops_l132_5_10 = _zz__zz_when_Fp16Ops_l132_5_11;
  assign _zz__zz_when_Fp16Ops_l132_5_12 = when_Fp16Ops_l112_5;
  assign _zz__zz_when_Fp16Ops_l132_5_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_5_12};
  assign _zz__zz_when_Fp16Ops_l132_5_13 = _zz__zz_when_Fp16Ops_l132_5_14;
  assign _zz__zz_when_Fp16Ops_l132_5_15 = when_Fp16Ops_l125_5;
  assign _zz__zz_when_Fp16Ops_l132_5_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_5_15};
  assign _zz__zz_dequant_fp16_5 = _zz_when_Fp16Ops_l132_5[4 : 0];
  assign _zz__zz_when_Fp16Ops_l400_18 = (- accum_int_6);
  assign _zz__zz_when_Fp16Ops_l406_38 = (4'b0100 + _zz__zz_when_Fp16Ops_l406_38_1);
  assign _zz__zz_when_Fp16Ops_l406_38_1 = {1'd0, _zz_when_Fp16Ops_l406_37};
  assign _zz__zz_when_Fp16Ops_l406_38_2 = {1'd0, _zz_when_Fp16Ops_l406_37};
  assign _zz__zz_when_Fp16Ops_l406_39 = (5'h08 + _zz__zz_when_Fp16Ops_l406_39_1);
  assign _zz__zz_when_Fp16Ops_l406_39_1 = {1'd0, _zz_when_Fp16Ops_l406_38};
  assign _zz__zz_when_Fp16Ops_l406_39_2 = {1'd0, _zz_when_Fp16Ops_l406_38};
  assign _zz__zz_when_Fp16Ops_l406_40 = (6'h10 + _zz__zz_when_Fp16Ops_l406_40_1);
  assign _zz__zz_when_Fp16Ops_l406_40_1 = {1'd0, _zz_when_Fp16Ops_l406_39};
  assign _zz__zz_when_Fp16Ops_l406_40_2 = {1'd0, _zz_when_Fp16Ops_l406_39};
  assign _zz__zz_when_Fp16Ops_l400_20_1 = _zz_when_Fp16Ops_l400_19[30 : 21];
  assign _zz__zz_when_Fp16Ops_l400_20 = {1'd0, _zz__zz_when_Fp16Ops_l400_20_1};
  assign _zz__zz_when_Fp16Ops_l400_20_3 = _zz_when_Fp16Ops_l400_19[20];
  assign _zz__zz_when_Fp16Ops_l400_20_2 = {10'd0, _zz__zz_when_Fp16Ops_l400_20_3};
  assign _zz__zz_when_Fp16Ops_l406_41 = (7'h2e - _zz__zz_when_Fp16Ops_l406_41_1);
  assign _zz__zz_when_Fp16Ops_l406_41_1 = {1'd0, _zz_when_Fp16Ops_l406_40};
  assign _zz__zz_when_Fp16Ops_l406_41_3 = when_Fp16Ops_l400_6;
  assign _zz__zz_when_Fp16Ops_l406_41_2 = {6'd0, _zz__zz_when_Fp16Ops_l406_41_3};
  assign _zz__zz_when_Fp16Ops_l125_20 = {1'd0, _zz_when_Fp16Ops_l125_18};
  assign _zz__zz_when_Fp16Ops_l125_20_2 = _zz_when_Fp16Ops_l125_19;
  assign _zz__zz_when_Fp16Ops_l125_20_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_20_2};
  assign _zz__zz_when_Fp16Ops_l132_6_1 = ($signed(_zz__zz_when_Fp16Ops_l132_6_2) + $signed(_zz__zz_when_Fp16Ops_l132_6_10));
  assign _zz__zz_when_Fp16Ops_l132_6_2 = ($signed(_zz__zz_when_Fp16Ops_l132_6_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_6_3 = ($signed(_zz__zz_when_Fp16Ops_l132_6_4) + $signed(_zz__zz_when_Fp16Ops_l132_6_7));
  assign _zz__zz_when_Fp16Ops_l132_6_4 = _zz__zz_when_Fp16Ops_l132_6_5;
  assign _zz__zz_when_Fp16Ops_l132_6_6 = _zz_when_Fp16Ops_l80_33[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_6_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_6_6};
  assign _zz__zz_when_Fp16Ops_l132_6_7 = _zz__zz_when_Fp16Ops_l132_6_8;
  assign _zz__zz_when_Fp16Ops_l132_6_9 = _zz_when_Fp16Ops_l80_34[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_6_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_6_9};
  assign _zz__zz_when_Fp16Ops_l132_6_10 = _zz__zz_when_Fp16Ops_l132_6_11;
  assign _zz__zz_when_Fp16Ops_l132_6_12 = when_Fp16Ops_l112_6;
  assign _zz__zz_when_Fp16Ops_l132_6_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_6_12};
  assign _zz__zz_when_Fp16Ops_l132_6_13 = _zz__zz_when_Fp16Ops_l132_6_14;
  assign _zz__zz_when_Fp16Ops_l132_6_15 = when_Fp16Ops_l125_6;
  assign _zz__zz_when_Fp16Ops_l132_6_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_6_15};
  assign _zz__zz_dequant_fp16_6 = _zz_when_Fp16Ops_l132_6[4 : 0];
  assign _zz__zz_when_Fp16Ops_l400_21 = (- accum_int_7);
  assign _zz__zz_when_Fp16Ops_l406_44 = (4'b0100 + _zz__zz_when_Fp16Ops_l406_44_1);
  assign _zz__zz_when_Fp16Ops_l406_44_1 = {1'd0, _zz_when_Fp16Ops_l406_43};
  assign _zz__zz_when_Fp16Ops_l406_44_2 = {1'd0, _zz_when_Fp16Ops_l406_43};
  assign _zz__zz_when_Fp16Ops_l406_45 = (5'h08 + _zz__zz_when_Fp16Ops_l406_45_1);
  assign _zz__zz_when_Fp16Ops_l406_45_1 = {1'd0, _zz_when_Fp16Ops_l406_44};
  assign _zz__zz_when_Fp16Ops_l406_45_2 = {1'd0, _zz_when_Fp16Ops_l406_44};
  assign _zz__zz_when_Fp16Ops_l406_46 = (6'h10 + _zz__zz_when_Fp16Ops_l406_46_1);
  assign _zz__zz_when_Fp16Ops_l406_46_1 = {1'd0, _zz_when_Fp16Ops_l406_45};
  assign _zz__zz_when_Fp16Ops_l406_46_2 = {1'd0, _zz_when_Fp16Ops_l406_45};
  assign _zz__zz_when_Fp16Ops_l400_23_1 = _zz_when_Fp16Ops_l400_22[30 : 21];
  assign _zz__zz_when_Fp16Ops_l400_23 = {1'd0, _zz__zz_when_Fp16Ops_l400_23_1};
  assign _zz__zz_when_Fp16Ops_l400_23_3 = _zz_when_Fp16Ops_l400_22[20];
  assign _zz__zz_when_Fp16Ops_l400_23_2 = {10'd0, _zz__zz_when_Fp16Ops_l400_23_3};
  assign _zz__zz_when_Fp16Ops_l406_47 = (7'h2e - _zz__zz_when_Fp16Ops_l406_47_1);
  assign _zz__zz_when_Fp16Ops_l406_47_1 = {1'd0, _zz_when_Fp16Ops_l406_46};
  assign _zz__zz_when_Fp16Ops_l406_47_3 = when_Fp16Ops_l400_7;
  assign _zz__zz_when_Fp16Ops_l406_47_2 = {6'd0, _zz__zz_when_Fp16Ops_l406_47_3};
  assign _zz__zz_when_Fp16Ops_l125_23 = {1'd0, _zz_when_Fp16Ops_l125_21};
  assign _zz__zz_when_Fp16Ops_l125_23_2 = _zz_when_Fp16Ops_l125_22;
  assign _zz__zz_when_Fp16Ops_l125_23_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_23_2};
  assign _zz__zz_when_Fp16Ops_l132_7_1 = ($signed(_zz__zz_when_Fp16Ops_l132_7_2) + $signed(_zz__zz_when_Fp16Ops_l132_7_10));
  assign _zz__zz_when_Fp16Ops_l132_7_2 = ($signed(_zz__zz_when_Fp16Ops_l132_7_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_7_3 = ($signed(_zz__zz_when_Fp16Ops_l132_7_4) + $signed(_zz__zz_when_Fp16Ops_l132_7_7));
  assign _zz__zz_when_Fp16Ops_l132_7_4 = _zz__zz_when_Fp16Ops_l132_7_5;
  assign _zz__zz_when_Fp16Ops_l132_7_6 = _zz_when_Fp16Ops_l80_38[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_7_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_7_6};
  assign _zz__zz_when_Fp16Ops_l132_7_7 = _zz__zz_when_Fp16Ops_l132_7_8;
  assign _zz__zz_when_Fp16Ops_l132_7_9 = _zz_when_Fp16Ops_l80_39[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_7_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_7_9};
  assign _zz__zz_when_Fp16Ops_l132_7_10 = _zz__zz_when_Fp16Ops_l132_7_11;
  assign _zz__zz_when_Fp16Ops_l132_7_12 = when_Fp16Ops_l112_7;
  assign _zz__zz_when_Fp16Ops_l132_7_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_7_12};
  assign _zz__zz_when_Fp16Ops_l132_7_13 = _zz__zz_when_Fp16Ops_l132_7_14;
  assign _zz__zz_when_Fp16Ops_l132_7_15 = when_Fp16Ops_l125_7;
  assign _zz__zz_when_Fp16Ops_l132_7_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_7_15};
  assign _zz__zz_dequant_fp16_7 = _zz_when_Fp16Ops_l132_7[4 : 0];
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
  assign _zz__zz_when_Fp16Ops_l125_26 = {1'd0, _zz_when_Fp16Ops_l125_24};
  assign _zz__zz_when_Fp16Ops_l125_26_2 = _zz_when_Fp16Ops_l125_25;
  assign _zz__zz_when_Fp16Ops_l125_26_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_26_2};
  assign _zz__zz_when_Fp16Ops_l132_8_1 = ($signed(_zz__zz_when_Fp16Ops_l132_8_2) + $signed(_zz__zz_when_Fp16Ops_l132_8_10));
  assign _zz__zz_when_Fp16Ops_l132_8_2 = ($signed(_zz__zz_when_Fp16Ops_l132_8_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_8_3 = ($signed(_zz__zz_when_Fp16Ops_l132_8_4) + $signed(_zz__zz_when_Fp16Ops_l132_8_7));
  assign _zz__zz_when_Fp16Ops_l132_8_4 = _zz__zz_when_Fp16Ops_l132_8_5;
  assign _zz__zz_when_Fp16Ops_l132_8_6 = _zz_when_Fp16Ops_l80_41[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_8_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_8_6};
  assign _zz__zz_when_Fp16Ops_l132_8_7 = _zz__zz_when_Fp16Ops_l132_8_8;
  assign _zz__zz_when_Fp16Ops_l132_8_9 = _zz_when_Fp16Ops_l80_42[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_8_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_8_9};
  assign _zz__zz_when_Fp16Ops_l132_8_10 = _zz__zz_when_Fp16Ops_l132_8_11;
  assign _zz__zz_when_Fp16Ops_l132_8_12 = when_Fp16Ops_l112_8;
  assign _zz__zz_when_Fp16Ops_l132_8_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_8_12};
  assign _zz__zz_when_Fp16Ops_l132_8_13 = _zz__zz_when_Fp16Ops_l132_8_14;
  assign _zz__zz_when_Fp16Ops_l132_8_15 = when_Fp16Ops_l125_8;
  assign _zz__zz_when_Fp16Ops_l132_8_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_8_15};
  assign _zz__zz_when_Fp16Ops_l473 = _zz_when_Fp16Ops_l132_8[4 : 0];
  assign _zz__zz_when_Fp16Ops_l534_1 = {3'd0, _zz_when_Fp16Ops_l473_4};
  assign _zz__zz_when_Fp16Ops_l579_2 = {1'd0, _zz_when_Fp16Ops_l579};
  assign _zz__zz_when_Fp16Ops_l579_2_1 = {1'd0, _zz_when_Fp16Ops_l579_1};
  assign _zz__zz_when_Fp16Ops_l579_2_2 = {1'd0, _zz_when_Fp16Ops_l579};
  assign _zz__zz_when_Fp16Ops_l579_2_3 = {1'd0, _zz_when_Fp16Ops_l579_1};
  assign _zz__zz_when_Fp16Ops_l609_5 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_5_1);
  assign _zz__zz_when_Fp16Ops_l609_5_1 = {1'd0, _zz_when_Fp16Ops_l609_4};
  assign _zz__zz_when_Fp16Ops_l609_5_2 = {1'd0, _zz_when_Fp16Ops_l609_4};
  assign _zz__zz_when_Fp16Ops_l609_6 = (5'h08 + _zz__zz_when_Fp16Ops_l609_6_1);
  assign _zz__zz_when_Fp16Ops_l609_6_1 = {1'd0, _zz_when_Fp16Ops_l609_5};
  assign _zz__zz_when_Fp16Ops_l609_6_2 = {1'd0, _zz_when_Fp16Ops_l609_5};
  assign _zz__zz_when_Fp16Ops_l609_9 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_9_1);
  assign _zz__zz_when_Fp16Ops_l609_9_1 = {1'd0, _zz_when_Fp16Ops_l609_8};
  assign _zz__zz_when_Fp16Ops_l609_9_2 = {1'd0, _zz_when_Fp16Ops_l609_8};
  assign _zz__zz_when_Fp16Ops_l609_10 = (6'h20 + _zz__zz_when_Fp16Ops_l609_10_1);
  assign _zz__zz_when_Fp16Ops_l609_10_2 = (_zz_when_Fp16Ops_l609_7 ? _zz__zz_when_Fp16Ops_l609_10_3 : _zz__zz_when_Fp16Ops_l609_10_5);
  assign _zz__zz_when_Fp16Ops_l609_10_1 = {1'd0, _zz__zz_when_Fp16Ops_l609_10_2};
  assign _zz__zz_when_Fp16Ops_l609_10_3 = (5'h08 + _zz__zz_when_Fp16Ops_l609_10_4);
  assign _zz__zz_when_Fp16Ops_l609_10_4 = {1'd0, _zz_when_Fp16Ops_l609_9};
  assign _zz__zz_when_Fp16Ops_l609_10_5 = {1'd0, _zz_when_Fp16Ops_l609_9};
  assign _zz__zz_when_Fp16Ops_l609_10_6 = (6'h10 + _zz__zz_when_Fp16Ops_l609_10_7);
  assign _zz__zz_when_Fp16Ops_l609_10_7 = {1'd0, _zz_when_Fp16Ops_l609_6};
  assign _zz__zz_when_Fp16Ops_l609_10_8 = {1'd0, _zz_when_Fp16Ops_l609_6};
  assign _zz__zz_when_Fp16Ops_l626_1 = (_zz_when_Fp16Ops_l609_10 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l626 = _zz__zz_when_Fp16Ops_l626_1[4:0];
  assign _zz__zz_when_Fp16Ops_l626_3 = (6'h19 - _zz_when_Fp16Ops_l609_10);
  assign _zz__zz_when_Fp16Ops_l626_2 = _zz__zz_when_Fp16Ops_l626_3[4:0];
  assign _zz__zz_when_Fp16Ops_l626_1_2 = _zz_when_Fp16Ops_l626[24 : 2];
  assign _zz__zz_when_Fp16Ops_l626_1_1 = {1'd0, _zz__zz_when_Fp16Ops_l626_1_2};
  assign _zz__zz_when_Fp16Ops_l626_1_4 = _zz_when_Fp16Ops_l626[1];
  assign _zz__zz_when_Fp16Ops_l626_1_3 = {23'd0, _zz__zz_when_Fp16Ops_l626_1_4};
  assign _zz__zz_when_Fp16Ops_l632 = ($signed(_zz__zz_when_Fp16Ops_l632_1) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l632_1 = ($signed(_zz__zz_when_Fp16Ops_l632_2) + $signed(_zz__zz_when_Fp16Ops_l632_4));
  assign _zz__zz_when_Fp16Ops_l632_2 = _zz__zz_when_Fp16Ops_l632_3;
  assign _zz__zz_when_Fp16Ops_l632_3 = {2'd0, _zz_when_Fp16Ops_l560_2};
  assign _zz__zz_when_Fp16Ops_l632_4 = _zz__zz_when_Fp16Ops_l632_5;
  assign _zz__zz_when_Fp16Ops_l632_5 = {4'd0, _zz_when_Fp16Ops_l609_10};
  assign _zz__zz_when_Fp16Ops_l632_6 = _zz__zz_when_Fp16Ops_l632_7;
  assign _zz__zz_when_Fp16Ops_l632_8 = when_Fp16Ops_l626;
  assign _zz__zz_when_Fp16Ops_l632_7 = {9'd0, _zz__zz_when_Fp16Ops_l632_8};
  assign _zz__zz_accum_fp_0 = _zz_when_Fp16Ops_l632[7 : 0];
  assign _zz_accum_int_0_1 = ($signed(_zz_accum_int_0_2) * $signed(_zz_accum_int_0_6));
  assign _zz_accum_int_0 = _zz_accum_int_0_1[31:0];
  assign _zz_accum_int_0_3 = (activeBuf ? _zz_accum_int_0_4 : _zz_accum_int_0_5);
  assign _zz_accum_int_0_2 = {{24{_zz_accum_int_0_3[7]}}, _zz_accum_int_0_3};
  assign _zz_accum_int_0_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l125_29 = {1'd0, _zz_when_Fp16Ops_l125_27};
  assign _zz__zz_when_Fp16Ops_l125_29_2 = _zz_when_Fp16Ops_l125_28;
  assign _zz__zz_when_Fp16Ops_l125_29_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_29_2};
  assign _zz__zz_when_Fp16Ops_l132_9_1 = ($signed(_zz__zz_when_Fp16Ops_l132_9_2) + $signed(_zz__zz_when_Fp16Ops_l132_9_10));
  assign _zz__zz_when_Fp16Ops_l132_9_2 = ($signed(_zz__zz_when_Fp16Ops_l132_9_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_9_3 = ($signed(_zz__zz_when_Fp16Ops_l132_9_4) + $signed(_zz__zz_when_Fp16Ops_l132_9_7));
  assign _zz__zz_when_Fp16Ops_l132_9_4 = _zz__zz_when_Fp16Ops_l132_9_5;
  assign _zz__zz_when_Fp16Ops_l132_9_6 = _zz_when_Fp16Ops_l80_44[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_9_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_9_6};
  assign _zz__zz_when_Fp16Ops_l132_9_7 = _zz__zz_when_Fp16Ops_l132_9_8;
  assign _zz__zz_when_Fp16Ops_l132_9_9 = _zz_when_Fp16Ops_l80_45[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_9_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_9_9};
  assign _zz__zz_when_Fp16Ops_l132_9_10 = _zz__zz_when_Fp16Ops_l132_9_11;
  assign _zz__zz_when_Fp16Ops_l132_9_12 = when_Fp16Ops_l112_9;
  assign _zz__zz_when_Fp16Ops_l132_9_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_9_12};
  assign _zz__zz_when_Fp16Ops_l132_9_13 = _zz__zz_when_Fp16Ops_l132_9_14;
  assign _zz__zz_when_Fp16Ops_l132_9_15 = when_Fp16Ops_l125_9;
  assign _zz__zz_when_Fp16Ops_l132_9_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_9_15};
  assign _zz__zz_when_Fp16Ops_l473_5 = _zz_when_Fp16Ops_l132_9[4 : 0];
  assign _zz__zz_when_Fp16Ops_l534_3 = {3'd0, _zz_when_Fp16Ops_l473_9};
  assign _zz__zz_when_Fp16Ops_l579_5 = {1'd0, _zz_when_Fp16Ops_l579_3};
  assign _zz__zz_when_Fp16Ops_l579_5_1 = {1'd0, _zz_when_Fp16Ops_l579_4};
  assign _zz__zz_when_Fp16Ops_l579_5_2 = {1'd0, _zz_when_Fp16Ops_l579_3};
  assign _zz__zz_when_Fp16Ops_l579_5_3 = {1'd0, _zz_when_Fp16Ops_l579_4};
  assign _zz__zz_when_Fp16Ops_l609_16 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_16_1);
  assign _zz__zz_when_Fp16Ops_l609_16_1 = {1'd0, _zz_when_Fp16Ops_l609_15};
  assign _zz__zz_when_Fp16Ops_l609_16_2 = {1'd0, _zz_when_Fp16Ops_l609_15};
  assign _zz__zz_when_Fp16Ops_l609_17 = (5'h08 + _zz__zz_when_Fp16Ops_l609_17_1);
  assign _zz__zz_when_Fp16Ops_l609_17_1 = {1'd0, _zz_when_Fp16Ops_l609_16};
  assign _zz__zz_when_Fp16Ops_l609_17_2 = {1'd0, _zz_when_Fp16Ops_l609_16};
  assign _zz__zz_when_Fp16Ops_l609_20 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_20_1);
  assign _zz__zz_when_Fp16Ops_l609_20_1 = {1'd0, _zz_when_Fp16Ops_l609_19};
  assign _zz__zz_when_Fp16Ops_l609_20_2 = {1'd0, _zz_when_Fp16Ops_l609_19};
  assign _zz__zz_when_Fp16Ops_l609_21 = (6'h20 + _zz__zz_when_Fp16Ops_l609_21_1);
  assign _zz__zz_when_Fp16Ops_l609_21_2 = (_zz_when_Fp16Ops_l609_18 ? _zz__zz_when_Fp16Ops_l609_21_3 : _zz__zz_when_Fp16Ops_l609_21_5);
  assign _zz__zz_when_Fp16Ops_l609_21_1 = {1'd0, _zz__zz_when_Fp16Ops_l609_21_2};
  assign _zz__zz_when_Fp16Ops_l609_21_3 = (5'h08 + _zz__zz_when_Fp16Ops_l609_21_4);
  assign _zz__zz_when_Fp16Ops_l609_21_4 = {1'd0, _zz_when_Fp16Ops_l609_20};
  assign _zz__zz_when_Fp16Ops_l609_21_5 = {1'd0, _zz_when_Fp16Ops_l609_20};
  assign _zz__zz_when_Fp16Ops_l609_21_6 = (6'h10 + _zz__zz_when_Fp16Ops_l609_21_7);
  assign _zz__zz_when_Fp16Ops_l609_21_7 = {1'd0, _zz_when_Fp16Ops_l609_17};
  assign _zz__zz_when_Fp16Ops_l609_21_8 = {1'd0, _zz_when_Fp16Ops_l609_17};
  assign _zz__zz_when_Fp16Ops_l626_2_2 = (_zz_when_Fp16Ops_l609_21 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l626_2_1 = _zz__zz_when_Fp16Ops_l626_2_2[4:0];
  assign _zz__zz_when_Fp16Ops_l626_2_4 = (6'h19 - _zz_when_Fp16Ops_l609_21);
  assign _zz__zz_when_Fp16Ops_l626_2_3 = _zz__zz_when_Fp16Ops_l626_2_4[4:0];
  assign _zz__zz_when_Fp16Ops_l626_3_2 = _zz_when_Fp16Ops_l626_2[24 : 2];
  assign _zz__zz_when_Fp16Ops_l626_3_1 = {1'd0, _zz__zz_when_Fp16Ops_l626_3_2};
  assign _zz__zz_when_Fp16Ops_l626_3_4 = _zz_when_Fp16Ops_l626_2[1];
  assign _zz__zz_when_Fp16Ops_l626_3_3 = {23'd0, _zz__zz_when_Fp16Ops_l626_3_4};
  assign _zz__zz_when_Fp16Ops_l632_1_1 = ($signed(_zz__zz_when_Fp16Ops_l632_1_2) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l632_1_2 = ($signed(_zz__zz_when_Fp16Ops_l632_1_3) + $signed(_zz__zz_when_Fp16Ops_l632_1_5));
  assign _zz__zz_when_Fp16Ops_l632_1_3 = _zz__zz_when_Fp16Ops_l632_1_4;
  assign _zz__zz_when_Fp16Ops_l632_1_4 = {2'd0, _zz_when_Fp16Ops_l560_6};
  assign _zz__zz_when_Fp16Ops_l632_1_5 = _zz__zz_when_Fp16Ops_l632_1_6;
  assign _zz__zz_when_Fp16Ops_l632_1_6 = {4'd0, _zz_when_Fp16Ops_l609_21};
  assign _zz__zz_when_Fp16Ops_l632_1_7 = _zz__zz_when_Fp16Ops_l632_1_8;
  assign _zz__zz_when_Fp16Ops_l632_1_9 = when_Fp16Ops_l626_1;
  assign _zz__zz_when_Fp16Ops_l632_1_8 = {9'd0, _zz__zz_when_Fp16Ops_l632_1_9};
  assign _zz__zz_accum_fp_1 = _zz_when_Fp16Ops_l632_1[7 : 0];
  assign _zz_accum_int_1_1 = ($signed(_zz_accum_int_1_2) * $signed(_zz_accum_int_1_6));
  assign _zz_accum_int_1 = _zz_accum_int_1_1[31:0];
  assign _zz_accum_int_1_3 = (activeBuf ? _zz_accum_int_1_4 : _zz_accum_int_1_5);
  assign _zz_accum_int_1_2 = {{24{_zz_accum_int_1_3[7]}}, _zz_accum_int_1_3};
  assign _zz_accum_int_1_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l125_32 = {1'd0, _zz_when_Fp16Ops_l125_30};
  assign _zz__zz_when_Fp16Ops_l125_32_2 = _zz_when_Fp16Ops_l125_31;
  assign _zz__zz_when_Fp16Ops_l125_32_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_32_2};
  assign _zz__zz_when_Fp16Ops_l132_10_1 = ($signed(_zz__zz_when_Fp16Ops_l132_10_2) + $signed(_zz__zz_when_Fp16Ops_l132_10_10));
  assign _zz__zz_when_Fp16Ops_l132_10_2 = ($signed(_zz__zz_when_Fp16Ops_l132_10_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_10_3 = ($signed(_zz__zz_when_Fp16Ops_l132_10_4) + $signed(_zz__zz_when_Fp16Ops_l132_10_7));
  assign _zz__zz_when_Fp16Ops_l132_10_4 = _zz__zz_when_Fp16Ops_l132_10_5;
  assign _zz__zz_when_Fp16Ops_l132_10_6 = _zz_when_Fp16Ops_l80_47[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_10_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_10_6};
  assign _zz__zz_when_Fp16Ops_l132_10_7 = _zz__zz_when_Fp16Ops_l132_10_8;
  assign _zz__zz_when_Fp16Ops_l132_10_9 = _zz_when_Fp16Ops_l80_48[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_10_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_10_9};
  assign _zz__zz_when_Fp16Ops_l132_10_10 = _zz__zz_when_Fp16Ops_l132_10_11;
  assign _zz__zz_when_Fp16Ops_l132_10_12 = when_Fp16Ops_l112_10;
  assign _zz__zz_when_Fp16Ops_l132_10_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_10_12};
  assign _zz__zz_when_Fp16Ops_l132_10_13 = _zz__zz_when_Fp16Ops_l132_10_14;
  assign _zz__zz_when_Fp16Ops_l132_10_15 = when_Fp16Ops_l125_10;
  assign _zz__zz_when_Fp16Ops_l132_10_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_10_15};
  assign _zz__zz_when_Fp16Ops_l473_10 = _zz_when_Fp16Ops_l132_10[4 : 0];
  assign _zz__zz_when_Fp16Ops_l534_5 = {3'd0, _zz_when_Fp16Ops_l473_14};
  assign _zz__zz_when_Fp16Ops_l579_8 = {1'd0, _zz_when_Fp16Ops_l579_6};
  assign _zz__zz_when_Fp16Ops_l579_8_1 = {1'd0, _zz_when_Fp16Ops_l579_7};
  assign _zz__zz_when_Fp16Ops_l579_8_2 = {1'd0, _zz_when_Fp16Ops_l579_6};
  assign _zz__zz_when_Fp16Ops_l579_8_3 = {1'd0, _zz_when_Fp16Ops_l579_7};
  assign _zz__zz_when_Fp16Ops_l609_27 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_27_1);
  assign _zz__zz_when_Fp16Ops_l609_27_1 = {1'd0, _zz_when_Fp16Ops_l609_26};
  assign _zz__zz_when_Fp16Ops_l609_27_2 = {1'd0, _zz_when_Fp16Ops_l609_26};
  assign _zz__zz_when_Fp16Ops_l609_28 = (5'h08 + _zz__zz_when_Fp16Ops_l609_28_1);
  assign _zz__zz_when_Fp16Ops_l609_28_1 = {1'd0, _zz_when_Fp16Ops_l609_27};
  assign _zz__zz_when_Fp16Ops_l609_28_2 = {1'd0, _zz_when_Fp16Ops_l609_27};
  assign _zz__zz_when_Fp16Ops_l609_31 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_31_1);
  assign _zz__zz_when_Fp16Ops_l609_31_1 = {1'd0, _zz_when_Fp16Ops_l609_30};
  assign _zz__zz_when_Fp16Ops_l609_31_2 = {1'd0, _zz_when_Fp16Ops_l609_30};
  assign _zz__zz_when_Fp16Ops_l609_32 = (6'h20 + _zz__zz_when_Fp16Ops_l609_32_1);
  assign _zz__zz_when_Fp16Ops_l609_32_2 = (_zz_when_Fp16Ops_l609_29 ? _zz__zz_when_Fp16Ops_l609_32_3 : _zz__zz_when_Fp16Ops_l609_32_5);
  assign _zz__zz_when_Fp16Ops_l609_32_1 = {1'd0, _zz__zz_when_Fp16Ops_l609_32_2};
  assign _zz__zz_when_Fp16Ops_l609_32_3 = (5'h08 + _zz__zz_when_Fp16Ops_l609_32_4);
  assign _zz__zz_when_Fp16Ops_l609_32_4 = {1'd0, _zz_when_Fp16Ops_l609_31};
  assign _zz__zz_when_Fp16Ops_l609_32_5 = {1'd0, _zz_when_Fp16Ops_l609_31};
  assign _zz__zz_when_Fp16Ops_l609_32_6 = (6'h10 + _zz__zz_when_Fp16Ops_l609_32_7);
  assign _zz__zz_when_Fp16Ops_l609_32_7 = {1'd0, _zz_when_Fp16Ops_l609_28};
  assign _zz__zz_when_Fp16Ops_l609_32_8 = {1'd0, _zz_when_Fp16Ops_l609_28};
  assign _zz__zz_when_Fp16Ops_l626_4_1 = (_zz_when_Fp16Ops_l609_32 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l626_4 = _zz__zz_when_Fp16Ops_l626_4_1[4:0];
  assign _zz__zz_when_Fp16Ops_l626_4_3 = (6'h19 - _zz_when_Fp16Ops_l609_32);
  assign _zz__zz_when_Fp16Ops_l626_4_2 = _zz__zz_when_Fp16Ops_l626_4_3[4:0];
  assign _zz__zz_when_Fp16Ops_l626_5_1 = _zz_when_Fp16Ops_l626_4[24 : 2];
  assign _zz__zz_when_Fp16Ops_l626_5 = {1'd0, _zz__zz_when_Fp16Ops_l626_5_1};
  assign _zz__zz_when_Fp16Ops_l626_5_3 = _zz_when_Fp16Ops_l626_4[1];
  assign _zz__zz_when_Fp16Ops_l626_5_2 = {23'd0, _zz__zz_when_Fp16Ops_l626_5_3};
  assign _zz__zz_when_Fp16Ops_l632_2_1 = ($signed(_zz__zz_when_Fp16Ops_l632_2_2) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l632_2_2 = ($signed(_zz__zz_when_Fp16Ops_l632_2_3) + $signed(_zz__zz_when_Fp16Ops_l632_2_5));
  assign _zz__zz_when_Fp16Ops_l632_2_3 = _zz__zz_when_Fp16Ops_l632_2_4;
  assign _zz__zz_when_Fp16Ops_l632_2_4 = {2'd0, _zz_when_Fp16Ops_l560_10};
  assign _zz__zz_when_Fp16Ops_l632_2_5 = _zz__zz_when_Fp16Ops_l632_2_6;
  assign _zz__zz_when_Fp16Ops_l632_2_6 = {4'd0, _zz_when_Fp16Ops_l609_32};
  assign _zz__zz_when_Fp16Ops_l632_2_7 = _zz__zz_when_Fp16Ops_l632_2_8;
  assign _zz__zz_when_Fp16Ops_l632_2_9 = when_Fp16Ops_l626_2;
  assign _zz__zz_when_Fp16Ops_l632_2_8 = {9'd0, _zz__zz_when_Fp16Ops_l632_2_9};
  assign _zz__zz_accum_fp_2 = _zz_when_Fp16Ops_l632_2[7 : 0];
  assign _zz_accum_int_2_1 = ($signed(_zz_accum_int_2_2) * $signed(_zz_accum_int_2_6));
  assign _zz_accum_int_2 = _zz_accum_int_2_1[31:0];
  assign _zz_accum_int_2_3 = (activeBuf ? _zz_accum_int_2_4 : _zz_accum_int_2_5);
  assign _zz_accum_int_2_2 = {{24{_zz_accum_int_2_3[7]}}, _zz_accum_int_2_3};
  assign _zz_accum_int_2_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l125_35 = {1'd0, _zz_when_Fp16Ops_l125_33};
  assign _zz__zz_when_Fp16Ops_l125_35_2 = _zz_when_Fp16Ops_l125_34;
  assign _zz__zz_when_Fp16Ops_l125_35_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_35_2};
  assign _zz__zz_when_Fp16Ops_l132_11_1 = ($signed(_zz__zz_when_Fp16Ops_l132_11_2) + $signed(_zz__zz_when_Fp16Ops_l132_11_10));
  assign _zz__zz_when_Fp16Ops_l132_11_2 = ($signed(_zz__zz_when_Fp16Ops_l132_11_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_11_3 = ($signed(_zz__zz_when_Fp16Ops_l132_11_4) + $signed(_zz__zz_when_Fp16Ops_l132_11_7));
  assign _zz__zz_when_Fp16Ops_l132_11_4 = _zz__zz_when_Fp16Ops_l132_11_5;
  assign _zz__zz_when_Fp16Ops_l132_11_6 = _zz_when_Fp16Ops_l80_50[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_11_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_11_6};
  assign _zz__zz_when_Fp16Ops_l132_11_7 = _zz__zz_when_Fp16Ops_l132_11_8;
  assign _zz__zz_when_Fp16Ops_l132_11_9 = _zz_when_Fp16Ops_l80_51[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_11_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_11_9};
  assign _zz__zz_when_Fp16Ops_l132_11_10 = _zz__zz_when_Fp16Ops_l132_11_11;
  assign _zz__zz_when_Fp16Ops_l132_11_12 = when_Fp16Ops_l112_11;
  assign _zz__zz_when_Fp16Ops_l132_11_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_11_12};
  assign _zz__zz_when_Fp16Ops_l132_11_13 = _zz__zz_when_Fp16Ops_l132_11_14;
  assign _zz__zz_when_Fp16Ops_l132_11_15 = when_Fp16Ops_l125_11;
  assign _zz__zz_when_Fp16Ops_l132_11_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_11_15};
  assign _zz__zz_when_Fp16Ops_l473_15 = _zz_when_Fp16Ops_l132_11[4 : 0];
  assign _zz__zz_when_Fp16Ops_l534_7 = {3'd0, _zz_when_Fp16Ops_l473_19};
  assign _zz__zz_when_Fp16Ops_l579_11 = {1'd0, _zz_when_Fp16Ops_l579_9};
  assign _zz__zz_when_Fp16Ops_l579_11_1 = {1'd0, _zz_when_Fp16Ops_l579_10};
  assign _zz__zz_when_Fp16Ops_l579_11_2 = {1'd0, _zz_when_Fp16Ops_l579_9};
  assign _zz__zz_when_Fp16Ops_l579_11_3 = {1'd0, _zz_when_Fp16Ops_l579_10};
  assign _zz__zz_when_Fp16Ops_l609_38 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_38_1);
  assign _zz__zz_when_Fp16Ops_l609_38_1 = {1'd0, _zz_when_Fp16Ops_l609_37};
  assign _zz__zz_when_Fp16Ops_l609_38_2 = {1'd0, _zz_when_Fp16Ops_l609_37};
  assign _zz__zz_when_Fp16Ops_l609_39 = (5'h08 + _zz__zz_when_Fp16Ops_l609_39_1);
  assign _zz__zz_when_Fp16Ops_l609_39_1 = {1'd0, _zz_when_Fp16Ops_l609_38};
  assign _zz__zz_when_Fp16Ops_l609_39_2 = {1'd0, _zz_when_Fp16Ops_l609_38};
  assign _zz__zz_when_Fp16Ops_l609_42 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_42_1);
  assign _zz__zz_when_Fp16Ops_l609_42_1 = {1'd0, _zz_when_Fp16Ops_l609_41};
  assign _zz__zz_when_Fp16Ops_l609_42_2 = {1'd0, _zz_when_Fp16Ops_l609_41};
  assign _zz__zz_when_Fp16Ops_l609_43 = (6'h20 + _zz__zz_when_Fp16Ops_l609_43_1);
  assign _zz__zz_when_Fp16Ops_l609_43_2 = (_zz_when_Fp16Ops_l609_40 ? _zz__zz_when_Fp16Ops_l609_43_3 : _zz__zz_when_Fp16Ops_l609_43_5);
  assign _zz__zz_when_Fp16Ops_l609_43_1 = {1'd0, _zz__zz_when_Fp16Ops_l609_43_2};
  assign _zz__zz_when_Fp16Ops_l609_43_3 = (5'h08 + _zz__zz_when_Fp16Ops_l609_43_4);
  assign _zz__zz_when_Fp16Ops_l609_43_4 = {1'd0, _zz_when_Fp16Ops_l609_42};
  assign _zz__zz_when_Fp16Ops_l609_43_5 = {1'd0, _zz_when_Fp16Ops_l609_42};
  assign _zz__zz_when_Fp16Ops_l609_43_6 = (6'h10 + _zz__zz_when_Fp16Ops_l609_43_7);
  assign _zz__zz_when_Fp16Ops_l609_43_7 = {1'd0, _zz_when_Fp16Ops_l609_39};
  assign _zz__zz_when_Fp16Ops_l609_43_8 = {1'd0, _zz_when_Fp16Ops_l609_39};
  assign _zz__zz_when_Fp16Ops_l626_6_1 = (_zz_when_Fp16Ops_l609_43 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l626_6 = _zz__zz_when_Fp16Ops_l626_6_1[4:0];
  assign _zz__zz_when_Fp16Ops_l626_6_3 = (6'h19 - _zz_when_Fp16Ops_l609_43);
  assign _zz__zz_when_Fp16Ops_l626_6_2 = _zz__zz_when_Fp16Ops_l626_6_3[4:0];
  assign _zz__zz_when_Fp16Ops_l626_7_1 = _zz_when_Fp16Ops_l626_6[24 : 2];
  assign _zz__zz_when_Fp16Ops_l626_7 = {1'd0, _zz__zz_when_Fp16Ops_l626_7_1};
  assign _zz__zz_when_Fp16Ops_l626_7_3 = _zz_when_Fp16Ops_l626_6[1];
  assign _zz__zz_when_Fp16Ops_l626_7_2 = {23'd0, _zz__zz_when_Fp16Ops_l626_7_3};
  assign _zz__zz_when_Fp16Ops_l632_3_1 = ($signed(_zz__zz_when_Fp16Ops_l632_3_2) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l632_3_2 = ($signed(_zz__zz_when_Fp16Ops_l632_3_3) + $signed(_zz__zz_when_Fp16Ops_l632_3_5));
  assign _zz__zz_when_Fp16Ops_l632_3_3 = _zz__zz_when_Fp16Ops_l632_3_4;
  assign _zz__zz_when_Fp16Ops_l632_3_4 = {2'd0, _zz_when_Fp16Ops_l560_14};
  assign _zz__zz_when_Fp16Ops_l632_3_5 = _zz__zz_when_Fp16Ops_l632_3_6;
  assign _zz__zz_when_Fp16Ops_l632_3_6 = {4'd0, _zz_when_Fp16Ops_l609_43};
  assign _zz__zz_when_Fp16Ops_l632_3_7 = _zz__zz_when_Fp16Ops_l632_3_8;
  assign _zz__zz_when_Fp16Ops_l632_3_9 = when_Fp16Ops_l626_3;
  assign _zz__zz_when_Fp16Ops_l632_3_8 = {9'd0, _zz__zz_when_Fp16Ops_l632_3_9};
  assign _zz__zz_accum_fp_3 = _zz_when_Fp16Ops_l632_3[7 : 0];
  assign _zz_accum_int_3_1 = ($signed(_zz_accum_int_3_2) * $signed(_zz_accum_int_3_6));
  assign _zz_accum_int_3 = _zz_accum_int_3_1[31:0];
  assign _zz_accum_int_3_3 = (activeBuf ? _zz_accum_int_3_4 : _zz_accum_int_3_5);
  assign _zz_accum_int_3_2 = {{24{_zz_accum_int_3_3[7]}}, _zz_accum_int_3_3};
  assign _zz_accum_int_3_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l125_38 = {1'd0, _zz_when_Fp16Ops_l125_36};
  assign _zz__zz_when_Fp16Ops_l125_38_2 = _zz_when_Fp16Ops_l125_37;
  assign _zz__zz_when_Fp16Ops_l125_38_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_38_2};
  assign _zz__zz_when_Fp16Ops_l132_12_1 = ($signed(_zz__zz_when_Fp16Ops_l132_12_2) + $signed(_zz__zz_when_Fp16Ops_l132_12_10));
  assign _zz__zz_when_Fp16Ops_l132_12_2 = ($signed(_zz__zz_when_Fp16Ops_l132_12_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_12_3 = ($signed(_zz__zz_when_Fp16Ops_l132_12_4) + $signed(_zz__zz_when_Fp16Ops_l132_12_7));
  assign _zz__zz_when_Fp16Ops_l132_12_4 = _zz__zz_when_Fp16Ops_l132_12_5;
  assign _zz__zz_when_Fp16Ops_l132_12_6 = _zz_when_Fp16Ops_l80_53[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_12_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_12_6};
  assign _zz__zz_when_Fp16Ops_l132_12_7 = _zz__zz_when_Fp16Ops_l132_12_8;
  assign _zz__zz_when_Fp16Ops_l132_12_9 = _zz_when_Fp16Ops_l80_54[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_12_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_12_9};
  assign _zz__zz_when_Fp16Ops_l132_12_10 = _zz__zz_when_Fp16Ops_l132_12_11;
  assign _zz__zz_when_Fp16Ops_l132_12_12 = when_Fp16Ops_l112_12;
  assign _zz__zz_when_Fp16Ops_l132_12_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_12_12};
  assign _zz__zz_when_Fp16Ops_l132_12_13 = _zz__zz_when_Fp16Ops_l132_12_14;
  assign _zz__zz_when_Fp16Ops_l132_12_15 = when_Fp16Ops_l125_12;
  assign _zz__zz_when_Fp16Ops_l132_12_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_12_15};
  assign _zz__zz_when_Fp16Ops_l473_20 = _zz_when_Fp16Ops_l132_12[4 : 0];
  assign _zz__zz_when_Fp16Ops_l534_9 = {3'd0, _zz_when_Fp16Ops_l473_24};
  assign _zz__zz_when_Fp16Ops_l579_14 = {1'd0, _zz_when_Fp16Ops_l579_12};
  assign _zz__zz_when_Fp16Ops_l579_14_1 = {1'd0, _zz_when_Fp16Ops_l579_13};
  assign _zz__zz_when_Fp16Ops_l579_14_2 = {1'd0, _zz_when_Fp16Ops_l579_12};
  assign _zz__zz_when_Fp16Ops_l579_14_3 = {1'd0, _zz_when_Fp16Ops_l579_13};
  assign _zz__zz_when_Fp16Ops_l609_49 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_49_1);
  assign _zz__zz_when_Fp16Ops_l609_49_1 = {1'd0, _zz_when_Fp16Ops_l609_48};
  assign _zz__zz_when_Fp16Ops_l609_49_2 = {1'd0, _zz_when_Fp16Ops_l609_48};
  assign _zz__zz_when_Fp16Ops_l609_50 = (5'h08 + _zz__zz_when_Fp16Ops_l609_50_1);
  assign _zz__zz_when_Fp16Ops_l609_50_1 = {1'd0, _zz_when_Fp16Ops_l609_49};
  assign _zz__zz_when_Fp16Ops_l609_50_2 = {1'd0, _zz_when_Fp16Ops_l609_49};
  assign _zz__zz_when_Fp16Ops_l609_53 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_53_1);
  assign _zz__zz_when_Fp16Ops_l609_53_1 = {1'd0, _zz_when_Fp16Ops_l609_52};
  assign _zz__zz_when_Fp16Ops_l609_53_2 = {1'd0, _zz_when_Fp16Ops_l609_52};
  assign _zz__zz_when_Fp16Ops_l609_54 = (6'h20 + _zz__zz_when_Fp16Ops_l609_54_1);
  assign _zz__zz_when_Fp16Ops_l609_54_2 = (_zz_when_Fp16Ops_l609_51 ? _zz__zz_when_Fp16Ops_l609_54_3 : _zz__zz_when_Fp16Ops_l609_54_5);
  assign _zz__zz_when_Fp16Ops_l609_54_1 = {1'd0, _zz__zz_when_Fp16Ops_l609_54_2};
  assign _zz__zz_when_Fp16Ops_l609_54_3 = (5'h08 + _zz__zz_when_Fp16Ops_l609_54_4);
  assign _zz__zz_when_Fp16Ops_l609_54_4 = {1'd0, _zz_when_Fp16Ops_l609_53};
  assign _zz__zz_when_Fp16Ops_l609_54_5 = {1'd0, _zz_when_Fp16Ops_l609_53};
  assign _zz__zz_when_Fp16Ops_l609_54_6 = (6'h10 + _zz__zz_when_Fp16Ops_l609_54_7);
  assign _zz__zz_when_Fp16Ops_l609_54_7 = {1'd0, _zz_when_Fp16Ops_l609_50};
  assign _zz__zz_when_Fp16Ops_l609_54_8 = {1'd0, _zz_when_Fp16Ops_l609_50};
  assign _zz__zz_when_Fp16Ops_l626_8_1 = (_zz_when_Fp16Ops_l609_54 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l626_8 = _zz__zz_when_Fp16Ops_l626_8_1[4:0];
  assign _zz__zz_when_Fp16Ops_l626_8_3 = (6'h19 - _zz_when_Fp16Ops_l609_54);
  assign _zz__zz_when_Fp16Ops_l626_8_2 = _zz__zz_when_Fp16Ops_l626_8_3[4:0];
  assign _zz__zz_when_Fp16Ops_l626_9_1 = _zz_when_Fp16Ops_l626_8[24 : 2];
  assign _zz__zz_when_Fp16Ops_l626_9 = {1'd0, _zz__zz_when_Fp16Ops_l626_9_1};
  assign _zz__zz_when_Fp16Ops_l626_9_3 = _zz_when_Fp16Ops_l626_8[1];
  assign _zz__zz_when_Fp16Ops_l626_9_2 = {23'd0, _zz__zz_when_Fp16Ops_l626_9_3};
  assign _zz__zz_when_Fp16Ops_l632_4_1 = ($signed(_zz__zz_when_Fp16Ops_l632_4_2) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l632_4_2 = ($signed(_zz__zz_when_Fp16Ops_l632_4_3) + $signed(_zz__zz_when_Fp16Ops_l632_4_5));
  assign _zz__zz_when_Fp16Ops_l632_4_3 = _zz__zz_when_Fp16Ops_l632_4_4;
  assign _zz__zz_when_Fp16Ops_l632_4_4 = {2'd0, _zz_when_Fp16Ops_l560_18};
  assign _zz__zz_when_Fp16Ops_l632_4_5 = _zz__zz_when_Fp16Ops_l632_4_6;
  assign _zz__zz_when_Fp16Ops_l632_4_6 = {4'd0, _zz_when_Fp16Ops_l609_54};
  assign _zz__zz_when_Fp16Ops_l632_4_7 = _zz__zz_when_Fp16Ops_l632_4_8;
  assign _zz__zz_when_Fp16Ops_l632_4_9 = when_Fp16Ops_l626_4;
  assign _zz__zz_when_Fp16Ops_l632_4_8 = {9'd0, _zz__zz_when_Fp16Ops_l632_4_9};
  assign _zz__zz_accum_fp_4 = _zz_when_Fp16Ops_l632_4[7 : 0];
  assign _zz_accum_int_4_1 = ($signed(_zz_accum_int_4_2) * $signed(_zz_accum_int_4_6));
  assign _zz_accum_int_4 = _zz_accum_int_4_1[31:0];
  assign _zz_accum_int_4_3 = (activeBuf ? _zz_accum_int_4_4 : _zz_accum_int_4_5);
  assign _zz_accum_int_4_2 = {{24{_zz_accum_int_4_3[7]}}, _zz_accum_int_4_3};
  assign _zz_accum_int_4_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l125_41 = {1'd0, _zz_when_Fp16Ops_l125_39};
  assign _zz__zz_when_Fp16Ops_l125_41_2 = _zz_when_Fp16Ops_l125_40;
  assign _zz__zz_when_Fp16Ops_l125_41_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_41_2};
  assign _zz__zz_when_Fp16Ops_l132_13_1 = ($signed(_zz__zz_when_Fp16Ops_l132_13_2) + $signed(_zz__zz_when_Fp16Ops_l132_13_10));
  assign _zz__zz_when_Fp16Ops_l132_13_2 = ($signed(_zz__zz_when_Fp16Ops_l132_13_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_13_3 = ($signed(_zz__zz_when_Fp16Ops_l132_13_4) + $signed(_zz__zz_when_Fp16Ops_l132_13_7));
  assign _zz__zz_when_Fp16Ops_l132_13_4 = _zz__zz_when_Fp16Ops_l132_13_5;
  assign _zz__zz_when_Fp16Ops_l132_13_6 = _zz_when_Fp16Ops_l80_56[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_13_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_13_6};
  assign _zz__zz_when_Fp16Ops_l132_13_7 = _zz__zz_when_Fp16Ops_l132_13_8;
  assign _zz__zz_when_Fp16Ops_l132_13_9 = _zz_when_Fp16Ops_l80_57[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_13_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_13_9};
  assign _zz__zz_when_Fp16Ops_l132_13_10 = _zz__zz_when_Fp16Ops_l132_13_11;
  assign _zz__zz_when_Fp16Ops_l132_13_12 = when_Fp16Ops_l112_13;
  assign _zz__zz_when_Fp16Ops_l132_13_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_13_12};
  assign _zz__zz_when_Fp16Ops_l132_13_13 = _zz__zz_when_Fp16Ops_l132_13_14;
  assign _zz__zz_when_Fp16Ops_l132_13_15 = when_Fp16Ops_l125_13;
  assign _zz__zz_when_Fp16Ops_l132_13_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_13_15};
  assign _zz__zz_when_Fp16Ops_l473_25 = _zz_when_Fp16Ops_l132_13[4 : 0];
  assign _zz__zz_when_Fp16Ops_l534_11 = {3'd0, _zz_when_Fp16Ops_l473_29};
  assign _zz__zz_when_Fp16Ops_l579_17 = {1'd0, _zz_when_Fp16Ops_l579_15};
  assign _zz__zz_when_Fp16Ops_l579_17_1 = {1'd0, _zz_when_Fp16Ops_l579_16};
  assign _zz__zz_when_Fp16Ops_l579_17_2 = {1'd0, _zz_when_Fp16Ops_l579_15};
  assign _zz__zz_when_Fp16Ops_l579_17_3 = {1'd0, _zz_when_Fp16Ops_l579_16};
  assign _zz__zz_when_Fp16Ops_l609_60 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_60_1);
  assign _zz__zz_when_Fp16Ops_l609_60_1 = {1'd0, _zz_when_Fp16Ops_l609_59};
  assign _zz__zz_when_Fp16Ops_l609_60_2 = {1'd0, _zz_when_Fp16Ops_l609_59};
  assign _zz__zz_when_Fp16Ops_l609_61 = (5'h08 + _zz__zz_when_Fp16Ops_l609_61_1);
  assign _zz__zz_when_Fp16Ops_l609_61_1 = {1'd0, _zz_when_Fp16Ops_l609_60};
  assign _zz__zz_when_Fp16Ops_l609_61_2 = {1'd0, _zz_when_Fp16Ops_l609_60};
  assign _zz__zz_when_Fp16Ops_l609_64 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_64_1);
  assign _zz__zz_when_Fp16Ops_l609_64_1 = {1'd0, _zz_when_Fp16Ops_l609_63};
  assign _zz__zz_when_Fp16Ops_l609_64_2 = {1'd0, _zz_when_Fp16Ops_l609_63};
  assign _zz__zz_when_Fp16Ops_l609_65 = (6'h20 + _zz__zz_when_Fp16Ops_l609_65_1);
  assign _zz__zz_when_Fp16Ops_l609_65_2 = (_zz_when_Fp16Ops_l609_62 ? _zz__zz_when_Fp16Ops_l609_65_3 : _zz__zz_when_Fp16Ops_l609_65_5);
  assign _zz__zz_when_Fp16Ops_l609_65_1 = {1'd0, _zz__zz_when_Fp16Ops_l609_65_2};
  assign _zz__zz_when_Fp16Ops_l609_65_3 = (5'h08 + _zz__zz_when_Fp16Ops_l609_65_4);
  assign _zz__zz_when_Fp16Ops_l609_65_4 = {1'd0, _zz_when_Fp16Ops_l609_64};
  assign _zz__zz_when_Fp16Ops_l609_65_5 = {1'd0, _zz_when_Fp16Ops_l609_64};
  assign _zz__zz_when_Fp16Ops_l609_65_6 = (6'h10 + _zz__zz_when_Fp16Ops_l609_65_7);
  assign _zz__zz_when_Fp16Ops_l609_65_7 = {1'd0, _zz_when_Fp16Ops_l609_61};
  assign _zz__zz_when_Fp16Ops_l609_65_8 = {1'd0, _zz_when_Fp16Ops_l609_61};
  assign _zz__zz_when_Fp16Ops_l626_10_1 = (_zz_when_Fp16Ops_l609_65 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l626_10 = _zz__zz_when_Fp16Ops_l626_10_1[4:0];
  assign _zz__zz_when_Fp16Ops_l626_10_3 = (6'h19 - _zz_when_Fp16Ops_l609_65);
  assign _zz__zz_when_Fp16Ops_l626_10_2 = _zz__zz_when_Fp16Ops_l626_10_3[4:0];
  assign _zz__zz_when_Fp16Ops_l626_11_1 = _zz_when_Fp16Ops_l626_10[24 : 2];
  assign _zz__zz_when_Fp16Ops_l626_11 = {1'd0, _zz__zz_when_Fp16Ops_l626_11_1};
  assign _zz__zz_when_Fp16Ops_l626_11_3 = _zz_when_Fp16Ops_l626_10[1];
  assign _zz__zz_when_Fp16Ops_l626_11_2 = {23'd0, _zz__zz_when_Fp16Ops_l626_11_3};
  assign _zz__zz_when_Fp16Ops_l632_5_1 = ($signed(_zz__zz_when_Fp16Ops_l632_5_2) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l632_5_2 = ($signed(_zz__zz_when_Fp16Ops_l632_5_3) + $signed(_zz__zz_when_Fp16Ops_l632_5_5));
  assign _zz__zz_when_Fp16Ops_l632_5_3 = _zz__zz_when_Fp16Ops_l632_5_4;
  assign _zz__zz_when_Fp16Ops_l632_5_4 = {2'd0, _zz_when_Fp16Ops_l560_22};
  assign _zz__zz_when_Fp16Ops_l632_5_5 = _zz__zz_when_Fp16Ops_l632_5_6;
  assign _zz__zz_when_Fp16Ops_l632_5_6 = {4'd0, _zz_when_Fp16Ops_l609_65};
  assign _zz__zz_when_Fp16Ops_l632_5_7 = _zz__zz_when_Fp16Ops_l632_5_8;
  assign _zz__zz_when_Fp16Ops_l632_5_9 = when_Fp16Ops_l626_5;
  assign _zz__zz_when_Fp16Ops_l632_5_8 = {9'd0, _zz__zz_when_Fp16Ops_l632_5_9};
  assign _zz__zz_accum_fp_5 = _zz_when_Fp16Ops_l632_5[7 : 0];
  assign _zz_accum_int_5_1 = ($signed(_zz_accum_int_5_2) * $signed(_zz_accum_int_5_6));
  assign _zz_accum_int_5 = _zz_accum_int_5_1[31:0];
  assign _zz_accum_int_5_3 = (activeBuf ? _zz_accum_int_5_4 : _zz_accum_int_5_5);
  assign _zz_accum_int_5_2 = {{24{_zz_accum_int_5_3[7]}}, _zz_accum_int_5_3};
  assign _zz_accum_int_5_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l125_44 = {1'd0, _zz_when_Fp16Ops_l125_42};
  assign _zz__zz_when_Fp16Ops_l125_44_2 = _zz_when_Fp16Ops_l125_43;
  assign _zz__zz_when_Fp16Ops_l125_44_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_44_2};
  assign _zz__zz_when_Fp16Ops_l132_14_1 = ($signed(_zz__zz_when_Fp16Ops_l132_14_2) + $signed(_zz__zz_when_Fp16Ops_l132_14_10));
  assign _zz__zz_when_Fp16Ops_l132_14_2 = ($signed(_zz__zz_when_Fp16Ops_l132_14_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_14_3 = ($signed(_zz__zz_when_Fp16Ops_l132_14_4) + $signed(_zz__zz_when_Fp16Ops_l132_14_7));
  assign _zz__zz_when_Fp16Ops_l132_14_4 = _zz__zz_when_Fp16Ops_l132_14_5;
  assign _zz__zz_when_Fp16Ops_l132_14_6 = _zz_when_Fp16Ops_l80_59[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_14_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_14_6};
  assign _zz__zz_when_Fp16Ops_l132_14_7 = _zz__zz_when_Fp16Ops_l132_14_8;
  assign _zz__zz_when_Fp16Ops_l132_14_9 = _zz_when_Fp16Ops_l80_60[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_14_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_14_9};
  assign _zz__zz_when_Fp16Ops_l132_14_10 = _zz__zz_when_Fp16Ops_l132_14_11;
  assign _zz__zz_when_Fp16Ops_l132_14_12 = when_Fp16Ops_l112_14;
  assign _zz__zz_when_Fp16Ops_l132_14_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_14_12};
  assign _zz__zz_when_Fp16Ops_l132_14_13 = _zz__zz_when_Fp16Ops_l132_14_14;
  assign _zz__zz_when_Fp16Ops_l132_14_15 = when_Fp16Ops_l125_14;
  assign _zz__zz_when_Fp16Ops_l132_14_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_14_15};
  assign _zz__zz_when_Fp16Ops_l473_30 = _zz_when_Fp16Ops_l132_14[4 : 0];
  assign _zz__zz_when_Fp16Ops_l534_13 = {3'd0, _zz_when_Fp16Ops_l473_34};
  assign _zz__zz_when_Fp16Ops_l579_20 = {1'd0, _zz_when_Fp16Ops_l579_18};
  assign _zz__zz_when_Fp16Ops_l579_20_1 = {1'd0, _zz_when_Fp16Ops_l579_19};
  assign _zz__zz_when_Fp16Ops_l579_20_2 = {1'd0, _zz_when_Fp16Ops_l579_18};
  assign _zz__zz_when_Fp16Ops_l579_20_3 = {1'd0, _zz_when_Fp16Ops_l579_19};
  assign _zz__zz_when_Fp16Ops_l609_71 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_71_1);
  assign _zz__zz_when_Fp16Ops_l609_71_1 = {1'd0, _zz_when_Fp16Ops_l609_70};
  assign _zz__zz_when_Fp16Ops_l609_71_2 = {1'd0, _zz_when_Fp16Ops_l609_70};
  assign _zz__zz_when_Fp16Ops_l609_72 = (5'h08 + _zz__zz_when_Fp16Ops_l609_72_1);
  assign _zz__zz_when_Fp16Ops_l609_72_1 = {1'd0, _zz_when_Fp16Ops_l609_71};
  assign _zz__zz_when_Fp16Ops_l609_72_2 = {1'd0, _zz_when_Fp16Ops_l609_71};
  assign _zz__zz_when_Fp16Ops_l609_75 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_75_1);
  assign _zz__zz_when_Fp16Ops_l609_75_1 = {1'd0, _zz_when_Fp16Ops_l609_74};
  assign _zz__zz_when_Fp16Ops_l609_75_2 = {1'd0, _zz_when_Fp16Ops_l609_74};
  assign _zz__zz_when_Fp16Ops_l609_76 = (6'h20 + _zz__zz_when_Fp16Ops_l609_76_1);
  assign _zz__zz_when_Fp16Ops_l609_76_2 = (_zz_when_Fp16Ops_l609_73 ? _zz__zz_when_Fp16Ops_l609_76_3 : _zz__zz_when_Fp16Ops_l609_76_5);
  assign _zz__zz_when_Fp16Ops_l609_76_1 = {1'd0, _zz__zz_when_Fp16Ops_l609_76_2};
  assign _zz__zz_when_Fp16Ops_l609_76_3 = (5'h08 + _zz__zz_when_Fp16Ops_l609_76_4);
  assign _zz__zz_when_Fp16Ops_l609_76_4 = {1'd0, _zz_when_Fp16Ops_l609_75};
  assign _zz__zz_when_Fp16Ops_l609_76_5 = {1'd0, _zz_when_Fp16Ops_l609_75};
  assign _zz__zz_when_Fp16Ops_l609_76_6 = (6'h10 + _zz__zz_when_Fp16Ops_l609_76_7);
  assign _zz__zz_when_Fp16Ops_l609_76_7 = {1'd0, _zz_when_Fp16Ops_l609_72};
  assign _zz__zz_when_Fp16Ops_l609_76_8 = {1'd0, _zz_when_Fp16Ops_l609_72};
  assign _zz__zz_when_Fp16Ops_l626_12_1 = (_zz_when_Fp16Ops_l609_76 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l626_12 = _zz__zz_when_Fp16Ops_l626_12_1[4:0];
  assign _zz__zz_when_Fp16Ops_l626_12_3 = (6'h19 - _zz_when_Fp16Ops_l609_76);
  assign _zz__zz_when_Fp16Ops_l626_12_2 = _zz__zz_when_Fp16Ops_l626_12_3[4:0];
  assign _zz__zz_when_Fp16Ops_l626_13_1 = _zz_when_Fp16Ops_l626_12[24 : 2];
  assign _zz__zz_when_Fp16Ops_l626_13 = {1'd0, _zz__zz_when_Fp16Ops_l626_13_1};
  assign _zz__zz_when_Fp16Ops_l626_13_3 = _zz_when_Fp16Ops_l626_12[1];
  assign _zz__zz_when_Fp16Ops_l626_13_2 = {23'd0, _zz__zz_when_Fp16Ops_l626_13_3};
  assign _zz__zz_when_Fp16Ops_l632_6_1 = ($signed(_zz__zz_when_Fp16Ops_l632_6_2) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l632_6_2 = ($signed(_zz__zz_when_Fp16Ops_l632_6_3) + $signed(_zz__zz_when_Fp16Ops_l632_6_5));
  assign _zz__zz_when_Fp16Ops_l632_6_3 = _zz__zz_when_Fp16Ops_l632_6_4;
  assign _zz__zz_when_Fp16Ops_l632_6_4 = {2'd0, _zz_when_Fp16Ops_l560_26};
  assign _zz__zz_when_Fp16Ops_l632_6_5 = _zz__zz_when_Fp16Ops_l632_6_6;
  assign _zz__zz_when_Fp16Ops_l632_6_6 = {4'd0, _zz_when_Fp16Ops_l609_76};
  assign _zz__zz_when_Fp16Ops_l632_6_7 = _zz__zz_when_Fp16Ops_l632_6_8;
  assign _zz__zz_when_Fp16Ops_l632_6_9 = when_Fp16Ops_l626_6;
  assign _zz__zz_when_Fp16Ops_l632_6_8 = {9'd0, _zz__zz_when_Fp16Ops_l632_6_9};
  assign _zz__zz_accum_fp_6 = _zz_when_Fp16Ops_l632_6[7 : 0];
  assign _zz_accum_int_6_1 = ($signed(_zz_accum_int_6_2) * $signed(_zz_accum_int_6_6));
  assign _zz_accum_int_6 = _zz_accum_int_6_1[31:0];
  assign _zz_accum_int_6_3 = (activeBuf ? _zz_accum_int_6_4 : _zz_accum_int_6_5);
  assign _zz_accum_int_6_2 = {{24{_zz_accum_int_6_3[7]}}, _zz_accum_int_6_3};
  assign _zz_accum_int_6_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l125_47 = {1'd0, _zz_when_Fp16Ops_l125_45};
  assign _zz__zz_when_Fp16Ops_l125_47_2 = _zz_when_Fp16Ops_l125_46;
  assign _zz__zz_when_Fp16Ops_l125_47_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_47_2};
  assign _zz__zz_when_Fp16Ops_l132_15 = ($signed(_zz__zz_when_Fp16Ops_l132_15_1) + $signed(_zz__zz_when_Fp16Ops_l132_15_9));
  assign _zz__zz_when_Fp16Ops_l132_15_1 = ($signed(_zz__zz_when_Fp16Ops_l132_15_2) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_15_2 = ($signed(_zz__zz_when_Fp16Ops_l132_15_3) + $signed(_zz__zz_when_Fp16Ops_l132_15_6));
  assign _zz__zz_when_Fp16Ops_l132_15_3 = _zz__zz_when_Fp16Ops_l132_15_4;
  assign _zz__zz_when_Fp16Ops_l132_15_5 = _zz_when_Fp16Ops_l80_62[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_15_4 = {3'd0, _zz__zz_when_Fp16Ops_l132_15_5};
  assign _zz__zz_when_Fp16Ops_l132_15_6 = _zz__zz_when_Fp16Ops_l132_15_7;
  assign _zz__zz_when_Fp16Ops_l132_15_8 = _zz_when_Fp16Ops_l80_63[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_15_7 = {3'd0, _zz__zz_when_Fp16Ops_l132_15_8};
  assign _zz__zz_when_Fp16Ops_l132_15_9 = _zz__zz_when_Fp16Ops_l132_15_10;
  assign _zz__zz_when_Fp16Ops_l132_15_11 = when_Fp16Ops_l112_15;
  assign _zz__zz_when_Fp16Ops_l132_15_10 = {7'd0, _zz__zz_when_Fp16Ops_l132_15_11};
  assign _zz__zz_when_Fp16Ops_l132_15_12 = _zz__zz_when_Fp16Ops_l132_15_13;
  assign _zz__zz_when_Fp16Ops_l132_15_14 = when_Fp16Ops_l125_15;
  assign _zz__zz_when_Fp16Ops_l132_15_13 = {7'd0, _zz__zz_when_Fp16Ops_l132_15_14};
  assign _zz__zz_when_Fp16Ops_l473_35 = _zz_when_Fp16Ops_l132_15[4 : 0];
  assign _zz__zz_when_Fp16Ops_l534_15 = {3'd0, _zz_when_Fp16Ops_l473_39};
  assign _zz__zz_when_Fp16Ops_l579_23 = {1'd0, _zz_when_Fp16Ops_l579_21};
  assign _zz__zz_when_Fp16Ops_l579_23_1 = {1'd0, _zz_when_Fp16Ops_l579_22};
  assign _zz__zz_when_Fp16Ops_l579_23_2 = {1'd0, _zz_when_Fp16Ops_l579_21};
  assign _zz__zz_when_Fp16Ops_l579_23_3 = {1'd0, _zz_when_Fp16Ops_l579_22};
  assign _zz__zz_when_Fp16Ops_l609_82 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_82_1);
  assign _zz__zz_when_Fp16Ops_l609_82_1 = {1'd0, _zz_when_Fp16Ops_l609_81};
  assign _zz__zz_when_Fp16Ops_l609_82_2 = {1'd0, _zz_when_Fp16Ops_l609_81};
  assign _zz__zz_when_Fp16Ops_l609_83 = (5'h08 + _zz__zz_when_Fp16Ops_l609_83_1);
  assign _zz__zz_when_Fp16Ops_l609_83_1 = {1'd0, _zz_when_Fp16Ops_l609_82};
  assign _zz__zz_when_Fp16Ops_l609_83_2 = {1'd0, _zz_when_Fp16Ops_l609_82};
  assign _zz__zz_when_Fp16Ops_l609_86 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_86_1);
  assign _zz__zz_when_Fp16Ops_l609_86_1 = {1'd0, _zz_when_Fp16Ops_l609_85};
  assign _zz__zz_when_Fp16Ops_l609_86_2 = {1'd0, _zz_when_Fp16Ops_l609_85};
  assign _zz__zz_when_Fp16Ops_l609_87 = (6'h20 + _zz__zz_when_Fp16Ops_l609_87_1);
  assign _zz__zz_when_Fp16Ops_l609_87_2 = (_zz_when_Fp16Ops_l609_84 ? _zz__zz_when_Fp16Ops_l609_87_3 : _zz__zz_when_Fp16Ops_l609_87_5);
  assign _zz__zz_when_Fp16Ops_l609_87_1 = {1'd0, _zz__zz_when_Fp16Ops_l609_87_2};
  assign _zz__zz_when_Fp16Ops_l609_87_3 = (5'h08 + _zz__zz_when_Fp16Ops_l609_87_4);
  assign _zz__zz_when_Fp16Ops_l609_87_4 = {1'd0, _zz_when_Fp16Ops_l609_86};
  assign _zz__zz_when_Fp16Ops_l609_87_5 = {1'd0, _zz_when_Fp16Ops_l609_86};
  assign _zz__zz_when_Fp16Ops_l609_87_6 = (6'h10 + _zz__zz_when_Fp16Ops_l609_87_7);
  assign _zz__zz_when_Fp16Ops_l609_87_7 = {1'd0, _zz_when_Fp16Ops_l609_83};
  assign _zz__zz_when_Fp16Ops_l609_87_8 = {1'd0, _zz_when_Fp16Ops_l609_83};
  assign _zz__zz_when_Fp16Ops_l626_14_1 = (_zz_when_Fp16Ops_l609_87 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l626_14 = _zz__zz_when_Fp16Ops_l626_14_1[4:0];
  assign _zz__zz_when_Fp16Ops_l626_14_3 = (6'h19 - _zz_when_Fp16Ops_l609_87);
  assign _zz__zz_when_Fp16Ops_l626_14_2 = _zz__zz_when_Fp16Ops_l626_14_3[4:0];
  assign _zz__zz_when_Fp16Ops_l626_15_1 = _zz_when_Fp16Ops_l626_14[24 : 2];
  assign _zz__zz_when_Fp16Ops_l626_15 = {1'd0, _zz__zz_when_Fp16Ops_l626_15_1};
  assign _zz__zz_when_Fp16Ops_l626_15_3 = _zz_when_Fp16Ops_l626_14[1];
  assign _zz__zz_when_Fp16Ops_l626_15_2 = {23'd0, _zz__zz_when_Fp16Ops_l626_15_3};
  assign _zz__zz_when_Fp16Ops_l632_7_1 = ($signed(_zz__zz_when_Fp16Ops_l632_7_2) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l632_7_2 = ($signed(_zz__zz_when_Fp16Ops_l632_7_3) + $signed(_zz__zz_when_Fp16Ops_l632_7_5));
  assign _zz__zz_when_Fp16Ops_l632_7_3 = _zz__zz_when_Fp16Ops_l632_7_4;
  assign _zz__zz_when_Fp16Ops_l632_7_4 = {2'd0, _zz_when_Fp16Ops_l560_30};
  assign _zz__zz_when_Fp16Ops_l632_7_5 = _zz__zz_when_Fp16Ops_l632_7_6;
  assign _zz__zz_when_Fp16Ops_l632_7_6 = {4'd0, _zz_when_Fp16Ops_l609_87};
  assign _zz__zz_when_Fp16Ops_l632_7_7 = _zz__zz_when_Fp16Ops_l632_7_8;
  assign _zz__zz_when_Fp16Ops_l632_7_9 = when_Fp16Ops_l626_7;
  assign _zz__zz_when_Fp16Ops_l632_7_8 = {9'd0, _zz__zz_when_Fp16Ops_l632_7_9};
  assign _zz__zz_accum_fp_7 = _zz_when_Fp16Ops_l632_7[7 : 0];
  assign _zz_accum_int_7_1 = ($signed(_zz_accum_int_7_2) * $signed(_zz_accum_int_7_6));
  assign _zz_accum_int_7 = _zz_accum_int_7_1[31:0];
  assign _zz_accum_int_7_3 = (activeBuf ? _zz_accum_int_7_4 : _zz_accum_int_7_5);
  assign _zz_accum_int_7_2 = {{24{_zz_accum_int_7_3[7]}}, _zz_accum_int_7_3};
  assign _zz_accum_int_7_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l682_1_1 = _zz_when_Fp16Ops_l682[22 : 13];
  assign _zz__zz_when_Fp16Ops_l682_1 = {1'd0, _zz__zz_when_Fp16Ops_l682_1_1};
  assign _zz__zz_when_Fp16Ops_l682_1_3 = _zz_when_Fp16Ops_l682[12];
  assign _zz__zz_when_Fp16Ops_l682_1_2 = {10'd0, _zz__zz_when_Fp16Ops_l682_1_3};
  assign _zz__zz_when_Fp16Ops_l688 = ($signed(_zz__zz_when_Fp16Ops_l688_1) - $signed(10'h070));
  assign _zz__zz_when_Fp16Ops_l688_1 = _zz__zz_when_Fp16Ops_l688_2;
  assign _zz__zz_when_Fp16Ops_l688_2 = {2'd0, _zz_when_Fp16Ops_l665};
  assign _zz__zz_when_Fp16Ops_l688_3 = _zz__zz_when_Fp16Ops_l688_4;
  assign _zz__zz_when_Fp16Ops_l688_5 = when_Fp16Ops_l682;
  assign _zz__zz_when_Fp16Ops_l688_4 = {9'd0, _zz__zz_when_Fp16Ops_l688_5};
  assign _zz__zz_result_raw_reg_0 = _zz_when_Fp16Ops_l688[4 : 0];
  assign _zz__zz_when_Fp16Ops_l682_3_1 = _zz_when_Fp16Ops_l682_2[22 : 13];
  assign _zz__zz_when_Fp16Ops_l682_3 = {1'd0, _zz__zz_when_Fp16Ops_l682_3_1};
  assign _zz__zz_when_Fp16Ops_l682_3_3 = _zz_when_Fp16Ops_l682_2[12];
  assign _zz__zz_when_Fp16Ops_l682_3_2 = {10'd0, _zz__zz_when_Fp16Ops_l682_3_3};
  assign _zz__zz_when_Fp16Ops_l688_1_1 = ($signed(_zz__zz_when_Fp16Ops_l688_1_2) - $signed(10'h070));
  assign _zz__zz_when_Fp16Ops_l688_1_2 = _zz__zz_when_Fp16Ops_l688_1_3;
  assign _zz__zz_when_Fp16Ops_l688_1_3 = {2'd0, _zz_when_Fp16Ops_l665_1};
  assign _zz__zz_when_Fp16Ops_l688_1_4 = _zz__zz_when_Fp16Ops_l688_1_5;
  assign _zz__zz_when_Fp16Ops_l688_1_6 = when_Fp16Ops_l682_1;
  assign _zz__zz_when_Fp16Ops_l688_1_5 = {9'd0, _zz__zz_when_Fp16Ops_l688_1_6};
  assign _zz__zz_result_raw_reg_1 = _zz_when_Fp16Ops_l688_1[4 : 0];
  assign _zz__zz_when_Fp16Ops_l682_5_1 = _zz_when_Fp16Ops_l682_4[22 : 13];
  assign _zz__zz_when_Fp16Ops_l682_5 = {1'd0, _zz__zz_when_Fp16Ops_l682_5_1};
  assign _zz__zz_when_Fp16Ops_l682_5_3 = _zz_when_Fp16Ops_l682_4[12];
  assign _zz__zz_when_Fp16Ops_l682_5_2 = {10'd0, _zz__zz_when_Fp16Ops_l682_5_3};
  assign _zz__zz_when_Fp16Ops_l688_2_1 = ($signed(_zz__zz_when_Fp16Ops_l688_2_2) - $signed(10'h070));
  assign _zz__zz_when_Fp16Ops_l688_2_2 = _zz__zz_when_Fp16Ops_l688_2_3;
  assign _zz__zz_when_Fp16Ops_l688_2_3 = {2'd0, _zz_when_Fp16Ops_l665_2};
  assign _zz__zz_when_Fp16Ops_l688_2_4 = _zz__zz_when_Fp16Ops_l688_2_5;
  assign _zz__zz_when_Fp16Ops_l688_2_6 = when_Fp16Ops_l682_2;
  assign _zz__zz_when_Fp16Ops_l688_2_5 = {9'd0, _zz__zz_when_Fp16Ops_l688_2_6};
  assign _zz__zz_result_raw_reg_2 = _zz_when_Fp16Ops_l688_2[4 : 0];
  assign _zz__zz_when_Fp16Ops_l682_7_1 = _zz_when_Fp16Ops_l682_6[22 : 13];
  assign _zz__zz_when_Fp16Ops_l682_7 = {1'd0, _zz__zz_when_Fp16Ops_l682_7_1};
  assign _zz__zz_when_Fp16Ops_l682_7_3 = _zz_when_Fp16Ops_l682_6[12];
  assign _zz__zz_when_Fp16Ops_l682_7_2 = {10'd0, _zz__zz_when_Fp16Ops_l682_7_3};
  assign _zz__zz_when_Fp16Ops_l688_3_1 = ($signed(_zz__zz_when_Fp16Ops_l688_3_2) - $signed(10'h070));
  assign _zz__zz_when_Fp16Ops_l688_3_2 = _zz__zz_when_Fp16Ops_l688_3_3;
  assign _zz__zz_when_Fp16Ops_l688_3_3 = {2'd0, _zz_when_Fp16Ops_l665_3};
  assign _zz__zz_when_Fp16Ops_l688_3_4 = _zz__zz_when_Fp16Ops_l688_3_5;
  assign _zz__zz_when_Fp16Ops_l688_3_6 = when_Fp16Ops_l682_3;
  assign _zz__zz_when_Fp16Ops_l688_3_5 = {9'd0, _zz__zz_when_Fp16Ops_l688_3_6};
  assign _zz__zz_result_raw_reg_3 = _zz_when_Fp16Ops_l688_3[4 : 0];
  assign _zz__zz_when_Fp16Ops_l682_9_1 = _zz_when_Fp16Ops_l682_8[22 : 13];
  assign _zz__zz_when_Fp16Ops_l682_9 = {1'd0, _zz__zz_when_Fp16Ops_l682_9_1};
  assign _zz__zz_when_Fp16Ops_l682_9_3 = _zz_when_Fp16Ops_l682_8[12];
  assign _zz__zz_when_Fp16Ops_l682_9_2 = {10'd0, _zz__zz_when_Fp16Ops_l682_9_3};
  assign _zz__zz_when_Fp16Ops_l688_4_1 = ($signed(_zz__zz_when_Fp16Ops_l688_4_2) - $signed(10'h070));
  assign _zz__zz_when_Fp16Ops_l688_4_2 = _zz__zz_when_Fp16Ops_l688_4_3;
  assign _zz__zz_when_Fp16Ops_l688_4_3 = {2'd0, _zz_when_Fp16Ops_l665_4};
  assign _zz__zz_when_Fp16Ops_l688_4_4 = _zz__zz_when_Fp16Ops_l688_4_5;
  assign _zz__zz_when_Fp16Ops_l688_4_6 = when_Fp16Ops_l682_4;
  assign _zz__zz_when_Fp16Ops_l688_4_5 = {9'd0, _zz__zz_when_Fp16Ops_l688_4_6};
  assign _zz__zz_result_raw_reg_4 = _zz_when_Fp16Ops_l688_4[4 : 0];
  assign _zz__zz_when_Fp16Ops_l682_11_1 = _zz_when_Fp16Ops_l682_10[22 : 13];
  assign _zz__zz_when_Fp16Ops_l682_11 = {1'd0, _zz__zz_when_Fp16Ops_l682_11_1};
  assign _zz__zz_when_Fp16Ops_l682_11_3 = _zz_when_Fp16Ops_l682_10[12];
  assign _zz__zz_when_Fp16Ops_l682_11_2 = {10'd0, _zz__zz_when_Fp16Ops_l682_11_3};
  assign _zz__zz_when_Fp16Ops_l688_5_1 = ($signed(_zz__zz_when_Fp16Ops_l688_5_2) - $signed(10'h070));
  assign _zz__zz_when_Fp16Ops_l688_5_2 = _zz__zz_when_Fp16Ops_l688_5_3;
  assign _zz__zz_when_Fp16Ops_l688_5_3 = {2'd0, _zz_when_Fp16Ops_l665_5};
  assign _zz__zz_when_Fp16Ops_l688_5_4 = _zz__zz_when_Fp16Ops_l688_5_5;
  assign _zz__zz_when_Fp16Ops_l688_5_6 = when_Fp16Ops_l682_5;
  assign _zz__zz_when_Fp16Ops_l688_5_5 = {9'd0, _zz__zz_when_Fp16Ops_l688_5_6};
  assign _zz__zz_result_raw_reg_5 = _zz_when_Fp16Ops_l688_5[4 : 0];
  assign _zz__zz_when_Fp16Ops_l682_13_1 = _zz_when_Fp16Ops_l682_12[22 : 13];
  assign _zz__zz_when_Fp16Ops_l682_13 = {1'd0, _zz__zz_when_Fp16Ops_l682_13_1};
  assign _zz__zz_when_Fp16Ops_l682_13_3 = _zz_when_Fp16Ops_l682_12[12];
  assign _zz__zz_when_Fp16Ops_l682_13_2 = {10'd0, _zz__zz_when_Fp16Ops_l682_13_3};
  assign _zz__zz_when_Fp16Ops_l688_6 = ($signed(_zz__zz_when_Fp16Ops_l688_6_1) - $signed(10'h070));
  assign _zz__zz_when_Fp16Ops_l688_6_1 = _zz__zz_when_Fp16Ops_l688_6_2;
  assign _zz__zz_when_Fp16Ops_l688_6_2 = {2'd0, _zz_when_Fp16Ops_l665_6};
  assign _zz__zz_when_Fp16Ops_l688_6_3 = _zz__zz_when_Fp16Ops_l688_6_4;
  assign _zz__zz_when_Fp16Ops_l688_6_5 = when_Fp16Ops_l682_6;
  assign _zz__zz_when_Fp16Ops_l688_6_4 = {9'd0, _zz__zz_when_Fp16Ops_l688_6_5};
  assign _zz__zz_result_raw_reg_6 = _zz_when_Fp16Ops_l688_6[4 : 0];
  assign _zz__zz_when_Fp16Ops_l682_15_1 = _zz_when_Fp16Ops_l682_14[22 : 13];
  assign _zz__zz_when_Fp16Ops_l682_15 = {1'd0, _zz__zz_when_Fp16Ops_l682_15_1};
  assign _zz__zz_when_Fp16Ops_l682_15_3 = _zz_when_Fp16Ops_l682_14[12];
  assign _zz__zz_when_Fp16Ops_l682_15_2 = {10'd0, _zz__zz_when_Fp16Ops_l682_15_3};
  assign _zz__zz_when_Fp16Ops_l688_7 = ($signed(_zz__zz_when_Fp16Ops_l688_7_1) - $signed(10'h070));
  assign _zz__zz_when_Fp16Ops_l688_7_1 = _zz__zz_when_Fp16Ops_l688_7_2;
  assign _zz__zz_when_Fp16Ops_l688_7_2 = {2'd0, _zz_when_Fp16Ops_l665_7};
  assign _zz__zz_when_Fp16Ops_l688_7_3 = _zz__zz_when_Fp16Ops_l688_7_4;
  assign _zz__zz_when_Fp16Ops_l688_7_5 = when_Fp16Ops_l682_7;
  assign _zz__zz_when_Fp16Ops_l688_7_4 = {9'd0, _zz__zz_when_Fp16Ops_l688_7_5};
  assign _zz__zz_result_raw_reg_7 = _zz_when_Fp16Ops_l688_7[4 : 0];
  assign _zz__zz_when_Fp16Ops_l682_17_1 = _zz_when_Fp16Ops_l682_16[22 : 13];
  assign _zz__zz_when_Fp16Ops_l682_17 = {1'd0, _zz__zz_when_Fp16Ops_l682_17_1};
  assign _zz__zz_when_Fp16Ops_l682_17_3 = _zz_when_Fp16Ops_l682_16[12];
  assign _zz__zz_when_Fp16Ops_l682_17_2 = {10'd0, _zz__zz_when_Fp16Ops_l682_17_3};
  assign _zz__zz_when_Fp16Ops_l688_8 = ($signed(_zz__zz_when_Fp16Ops_l688_8_1) - $signed(10'h070));
  assign _zz__zz_when_Fp16Ops_l688_8_1 = _zz__zz_when_Fp16Ops_l688_8_2;
  assign _zz__zz_when_Fp16Ops_l688_8_2 = {2'd0, _zz_when_Fp16Ops_l665_8};
  assign _zz__zz_when_Fp16Ops_l688_8_3 = _zz__zz_when_Fp16Ops_l688_8_4;
  assign _zz__zz_when_Fp16Ops_l688_8_5 = when_Fp16Ops_l682_8;
  assign _zz__zz_when_Fp16Ops_l688_8_4 = {9'd0, _zz__zz_when_Fp16Ops_l688_8_5};
  assign _zz__zz_result_fp16_reg_0 = _zz_when_Fp16Ops_l688_8[4 : 0];
  assign _zz__zz_when_Fp16Ops_l682_19_1 = _zz_when_Fp16Ops_l682_18[22 : 13];
  assign _zz__zz_when_Fp16Ops_l682_19 = {1'd0, _zz__zz_when_Fp16Ops_l682_19_1};
  assign _zz__zz_when_Fp16Ops_l682_19_3 = _zz_when_Fp16Ops_l682_18[12];
  assign _zz__zz_when_Fp16Ops_l682_19_2 = {10'd0, _zz__zz_when_Fp16Ops_l682_19_3};
  assign _zz__zz_when_Fp16Ops_l688_9 = ($signed(_zz__zz_when_Fp16Ops_l688_9_1) - $signed(10'h070));
  assign _zz__zz_when_Fp16Ops_l688_9_1 = _zz__zz_when_Fp16Ops_l688_9_2;
  assign _zz__zz_when_Fp16Ops_l688_9_2 = {2'd0, _zz_when_Fp16Ops_l665_9};
  assign _zz__zz_when_Fp16Ops_l688_9_3 = _zz__zz_when_Fp16Ops_l688_9_4;
  assign _zz__zz_when_Fp16Ops_l688_9_5 = when_Fp16Ops_l682_9;
  assign _zz__zz_when_Fp16Ops_l688_9_4 = {9'd0, _zz__zz_when_Fp16Ops_l688_9_5};
  assign _zz__zz_result_fp16_reg_1 = _zz_when_Fp16Ops_l688_9[4 : 0];
  assign _zz__zz_when_Fp16Ops_l682_21_1 = _zz_when_Fp16Ops_l682_20[22 : 13];
  assign _zz__zz_when_Fp16Ops_l682_21 = {1'd0, _zz__zz_when_Fp16Ops_l682_21_1};
  assign _zz__zz_when_Fp16Ops_l682_21_3 = _zz_when_Fp16Ops_l682_20[12];
  assign _zz__zz_when_Fp16Ops_l682_21_2 = {10'd0, _zz__zz_when_Fp16Ops_l682_21_3};
  assign _zz__zz_when_Fp16Ops_l688_10 = ($signed(_zz__zz_when_Fp16Ops_l688_10_1) - $signed(10'h070));
  assign _zz__zz_when_Fp16Ops_l688_10_1 = _zz__zz_when_Fp16Ops_l688_10_2;
  assign _zz__zz_when_Fp16Ops_l688_10_2 = {2'd0, _zz_when_Fp16Ops_l665_10};
  assign _zz__zz_when_Fp16Ops_l688_10_3 = _zz__zz_when_Fp16Ops_l688_10_4;
  assign _zz__zz_when_Fp16Ops_l688_10_5 = when_Fp16Ops_l682_10;
  assign _zz__zz_when_Fp16Ops_l688_10_4 = {9'd0, _zz__zz_when_Fp16Ops_l688_10_5};
  assign _zz__zz_result_fp16_reg_2 = _zz_when_Fp16Ops_l688_10[4 : 0];
  assign _zz__zz_when_Fp16Ops_l682_23_1 = _zz_when_Fp16Ops_l682_22[22 : 13];
  assign _zz__zz_when_Fp16Ops_l682_23 = {1'd0, _zz__zz_when_Fp16Ops_l682_23_1};
  assign _zz__zz_when_Fp16Ops_l682_23_3 = _zz_when_Fp16Ops_l682_22[12];
  assign _zz__zz_when_Fp16Ops_l682_23_2 = {10'd0, _zz__zz_when_Fp16Ops_l682_23_3};
  assign _zz__zz_when_Fp16Ops_l688_11 = ($signed(_zz__zz_when_Fp16Ops_l688_11_1) - $signed(10'h070));
  assign _zz__zz_when_Fp16Ops_l688_11_1 = _zz__zz_when_Fp16Ops_l688_11_2;
  assign _zz__zz_when_Fp16Ops_l688_11_2 = {2'd0, _zz_when_Fp16Ops_l665_11};
  assign _zz__zz_when_Fp16Ops_l688_11_3 = _zz__zz_when_Fp16Ops_l688_11_4;
  assign _zz__zz_when_Fp16Ops_l688_11_5 = when_Fp16Ops_l682_11;
  assign _zz__zz_when_Fp16Ops_l688_11_4 = {9'd0, _zz__zz_when_Fp16Ops_l688_11_5};
  assign _zz__zz_result_fp16_reg_3 = _zz_when_Fp16Ops_l688_11[4 : 0];
  assign _zz__zz_when_Fp16Ops_l682_25_1 = _zz_when_Fp16Ops_l682_24[22 : 13];
  assign _zz__zz_when_Fp16Ops_l682_25 = {1'd0, _zz__zz_when_Fp16Ops_l682_25_1};
  assign _zz__zz_when_Fp16Ops_l682_25_3 = _zz_when_Fp16Ops_l682_24[12];
  assign _zz__zz_when_Fp16Ops_l682_25_2 = {10'd0, _zz__zz_when_Fp16Ops_l682_25_3};
  assign _zz__zz_when_Fp16Ops_l688_12 = ($signed(_zz__zz_when_Fp16Ops_l688_12_1) - $signed(10'h070));
  assign _zz__zz_when_Fp16Ops_l688_12_1 = _zz__zz_when_Fp16Ops_l688_12_2;
  assign _zz__zz_when_Fp16Ops_l688_12_2 = {2'd0, _zz_when_Fp16Ops_l665_12};
  assign _zz__zz_when_Fp16Ops_l688_12_3 = _zz__zz_when_Fp16Ops_l688_12_4;
  assign _zz__zz_when_Fp16Ops_l688_12_5 = when_Fp16Ops_l682_12;
  assign _zz__zz_when_Fp16Ops_l688_12_4 = {9'd0, _zz__zz_when_Fp16Ops_l688_12_5};
  assign _zz__zz_result_fp16_reg_4 = _zz_when_Fp16Ops_l688_12[4 : 0];
  assign _zz__zz_when_Fp16Ops_l682_27_1 = _zz_when_Fp16Ops_l682_26[22 : 13];
  assign _zz__zz_when_Fp16Ops_l682_27 = {1'd0, _zz__zz_when_Fp16Ops_l682_27_1};
  assign _zz__zz_when_Fp16Ops_l682_27_3 = _zz_when_Fp16Ops_l682_26[12];
  assign _zz__zz_when_Fp16Ops_l682_27_2 = {10'd0, _zz__zz_when_Fp16Ops_l682_27_3};
  assign _zz__zz_when_Fp16Ops_l688_13 = ($signed(_zz__zz_when_Fp16Ops_l688_13_1) - $signed(10'h070));
  assign _zz__zz_when_Fp16Ops_l688_13_1 = _zz__zz_when_Fp16Ops_l688_13_2;
  assign _zz__zz_when_Fp16Ops_l688_13_2 = {2'd0, _zz_when_Fp16Ops_l665_13};
  assign _zz__zz_when_Fp16Ops_l688_13_3 = _zz__zz_when_Fp16Ops_l688_13_4;
  assign _zz__zz_when_Fp16Ops_l688_13_5 = when_Fp16Ops_l682_13;
  assign _zz__zz_when_Fp16Ops_l688_13_4 = {9'd0, _zz__zz_when_Fp16Ops_l688_13_5};
  assign _zz__zz_result_fp16_reg_5 = _zz_when_Fp16Ops_l688_13[4 : 0];
  assign _zz__zz_when_Fp16Ops_l682_29_1 = _zz_when_Fp16Ops_l682_28[22 : 13];
  assign _zz__zz_when_Fp16Ops_l682_29 = {1'd0, _zz__zz_when_Fp16Ops_l682_29_1};
  assign _zz__zz_when_Fp16Ops_l682_29_3 = _zz_when_Fp16Ops_l682_28[12];
  assign _zz__zz_when_Fp16Ops_l682_29_2 = {10'd0, _zz__zz_when_Fp16Ops_l682_29_3};
  assign _zz__zz_when_Fp16Ops_l688_14 = ($signed(_zz__zz_when_Fp16Ops_l688_14_1) - $signed(10'h070));
  assign _zz__zz_when_Fp16Ops_l688_14_1 = _zz__zz_when_Fp16Ops_l688_14_2;
  assign _zz__zz_when_Fp16Ops_l688_14_2 = {2'd0, _zz_when_Fp16Ops_l665_14};
  assign _zz__zz_when_Fp16Ops_l688_14_3 = _zz__zz_when_Fp16Ops_l688_14_4;
  assign _zz__zz_when_Fp16Ops_l688_14_5 = when_Fp16Ops_l682_14;
  assign _zz__zz_when_Fp16Ops_l688_14_4 = {9'd0, _zz__zz_when_Fp16Ops_l688_14_5};
  assign _zz__zz_result_fp16_reg_6 = _zz_when_Fp16Ops_l688_14[4 : 0];
  assign _zz__zz_when_Fp16Ops_l682_31_1 = _zz_when_Fp16Ops_l682_30[22 : 13];
  assign _zz__zz_when_Fp16Ops_l682_31 = {1'd0, _zz__zz_when_Fp16Ops_l682_31_1};
  assign _zz__zz_when_Fp16Ops_l682_31_3 = _zz_when_Fp16Ops_l682_30[12];
  assign _zz__zz_when_Fp16Ops_l682_31_2 = {10'd0, _zz__zz_when_Fp16Ops_l682_31_3};
  assign _zz__zz_when_Fp16Ops_l688_15 = ($signed(_zz__zz_when_Fp16Ops_l688_15_1) - $signed(10'h070));
  assign _zz__zz_when_Fp16Ops_l688_15_1 = _zz__zz_when_Fp16Ops_l688_15_2;
  assign _zz__zz_when_Fp16Ops_l688_15_2 = {2'd0, _zz_when_Fp16Ops_l665_15};
  assign _zz__zz_when_Fp16Ops_l688_15_3 = _zz__zz_when_Fp16Ops_l688_15_4;
  assign _zz__zz_when_Fp16Ops_l688_15_5 = when_Fp16Ops_l682_15;
  assign _zz__zz_when_Fp16Ops_l688_15_4 = {9'd0, _zz__zz_when_Fp16Ops_l688_15_5};
  assign _zz__zz_result_fp16_reg_7 = _zz_when_Fp16Ops_l688_15[4 : 0];
  always @(*) begin
    case(colCnt)
      3'b000 : begin
        _zz__zz_when_Fp16Ops_l80_40 = shadow_weight_fp_0_0;
        _zz__zz_when_Fp16Ops_l80_40_1 = pe_weight_fp_0_0;
        _zz_accum_int_0_4 = shadow_weight_int_0_0;
        _zz_accum_int_0_5 = pe_weight_int_0_0;
        _zz__zz_when_Fp16Ops_l80_43 = shadow_weight_fp_1_0;
        _zz__zz_when_Fp16Ops_l80_43_1 = pe_weight_fp_1_0;
        _zz_accum_int_1_4 = shadow_weight_int_1_0;
        _zz_accum_int_1_5 = pe_weight_int_1_0;
        _zz__zz_when_Fp16Ops_l80_46 = shadow_weight_fp_2_0;
        _zz__zz_when_Fp16Ops_l80_46_1 = pe_weight_fp_2_0;
        _zz_accum_int_2_4 = shadow_weight_int_2_0;
        _zz_accum_int_2_5 = pe_weight_int_2_0;
        _zz__zz_when_Fp16Ops_l80_49 = shadow_weight_fp_3_0;
        _zz__zz_when_Fp16Ops_l80_49_1 = pe_weight_fp_3_0;
        _zz_accum_int_3_4 = shadow_weight_int_3_0;
        _zz_accum_int_3_5 = pe_weight_int_3_0;
        _zz__zz_when_Fp16Ops_l80_52 = shadow_weight_fp_4_0;
        _zz__zz_when_Fp16Ops_l80_52_1 = pe_weight_fp_4_0;
        _zz_accum_int_4_4 = shadow_weight_int_4_0;
        _zz_accum_int_4_5 = pe_weight_int_4_0;
        _zz__zz_when_Fp16Ops_l80_55 = shadow_weight_fp_5_0;
        _zz__zz_when_Fp16Ops_l80_55_1 = pe_weight_fp_5_0;
        _zz_accum_int_5_4 = shadow_weight_int_5_0;
        _zz_accum_int_5_5 = pe_weight_int_5_0;
        _zz__zz_when_Fp16Ops_l80_58 = shadow_weight_fp_6_0;
        _zz__zz_when_Fp16Ops_l80_58_1 = pe_weight_fp_6_0;
        _zz_accum_int_6_4 = shadow_weight_int_6_0;
        _zz_accum_int_6_5 = pe_weight_int_6_0;
        _zz__zz_when_Fp16Ops_l80_61 = shadow_weight_fp_7_0;
        _zz__zz_when_Fp16Ops_l80_61_1 = pe_weight_fp_7_0;
        _zz_accum_int_7_4 = shadow_weight_int_7_0;
        _zz_accum_int_7_5 = pe_weight_int_7_0;
      end
      3'b001 : begin
        _zz__zz_when_Fp16Ops_l80_40 = shadow_weight_fp_0_1;
        _zz__zz_when_Fp16Ops_l80_40_1 = pe_weight_fp_0_1;
        _zz_accum_int_0_4 = shadow_weight_int_0_1;
        _zz_accum_int_0_5 = pe_weight_int_0_1;
        _zz__zz_when_Fp16Ops_l80_43 = shadow_weight_fp_1_1;
        _zz__zz_when_Fp16Ops_l80_43_1 = pe_weight_fp_1_1;
        _zz_accum_int_1_4 = shadow_weight_int_1_1;
        _zz_accum_int_1_5 = pe_weight_int_1_1;
        _zz__zz_when_Fp16Ops_l80_46 = shadow_weight_fp_2_1;
        _zz__zz_when_Fp16Ops_l80_46_1 = pe_weight_fp_2_1;
        _zz_accum_int_2_4 = shadow_weight_int_2_1;
        _zz_accum_int_2_5 = pe_weight_int_2_1;
        _zz__zz_when_Fp16Ops_l80_49 = shadow_weight_fp_3_1;
        _zz__zz_when_Fp16Ops_l80_49_1 = pe_weight_fp_3_1;
        _zz_accum_int_3_4 = shadow_weight_int_3_1;
        _zz_accum_int_3_5 = pe_weight_int_3_1;
        _zz__zz_when_Fp16Ops_l80_52 = shadow_weight_fp_4_1;
        _zz__zz_when_Fp16Ops_l80_52_1 = pe_weight_fp_4_1;
        _zz_accum_int_4_4 = shadow_weight_int_4_1;
        _zz_accum_int_4_5 = pe_weight_int_4_1;
        _zz__zz_when_Fp16Ops_l80_55 = shadow_weight_fp_5_1;
        _zz__zz_when_Fp16Ops_l80_55_1 = pe_weight_fp_5_1;
        _zz_accum_int_5_4 = shadow_weight_int_5_1;
        _zz_accum_int_5_5 = pe_weight_int_5_1;
        _zz__zz_when_Fp16Ops_l80_58 = shadow_weight_fp_6_1;
        _zz__zz_when_Fp16Ops_l80_58_1 = pe_weight_fp_6_1;
        _zz_accum_int_6_4 = shadow_weight_int_6_1;
        _zz_accum_int_6_5 = pe_weight_int_6_1;
        _zz__zz_when_Fp16Ops_l80_61 = shadow_weight_fp_7_1;
        _zz__zz_when_Fp16Ops_l80_61_1 = pe_weight_fp_7_1;
        _zz_accum_int_7_4 = shadow_weight_int_7_1;
        _zz_accum_int_7_5 = pe_weight_int_7_1;
      end
      3'b010 : begin
        _zz__zz_when_Fp16Ops_l80_40 = shadow_weight_fp_0_2;
        _zz__zz_when_Fp16Ops_l80_40_1 = pe_weight_fp_0_2;
        _zz_accum_int_0_4 = shadow_weight_int_0_2;
        _zz_accum_int_0_5 = pe_weight_int_0_2;
        _zz__zz_when_Fp16Ops_l80_43 = shadow_weight_fp_1_2;
        _zz__zz_when_Fp16Ops_l80_43_1 = pe_weight_fp_1_2;
        _zz_accum_int_1_4 = shadow_weight_int_1_2;
        _zz_accum_int_1_5 = pe_weight_int_1_2;
        _zz__zz_when_Fp16Ops_l80_46 = shadow_weight_fp_2_2;
        _zz__zz_when_Fp16Ops_l80_46_1 = pe_weight_fp_2_2;
        _zz_accum_int_2_4 = shadow_weight_int_2_2;
        _zz_accum_int_2_5 = pe_weight_int_2_2;
        _zz__zz_when_Fp16Ops_l80_49 = shadow_weight_fp_3_2;
        _zz__zz_when_Fp16Ops_l80_49_1 = pe_weight_fp_3_2;
        _zz_accum_int_3_4 = shadow_weight_int_3_2;
        _zz_accum_int_3_5 = pe_weight_int_3_2;
        _zz__zz_when_Fp16Ops_l80_52 = shadow_weight_fp_4_2;
        _zz__zz_when_Fp16Ops_l80_52_1 = pe_weight_fp_4_2;
        _zz_accum_int_4_4 = shadow_weight_int_4_2;
        _zz_accum_int_4_5 = pe_weight_int_4_2;
        _zz__zz_when_Fp16Ops_l80_55 = shadow_weight_fp_5_2;
        _zz__zz_when_Fp16Ops_l80_55_1 = pe_weight_fp_5_2;
        _zz_accum_int_5_4 = shadow_weight_int_5_2;
        _zz_accum_int_5_5 = pe_weight_int_5_2;
        _zz__zz_when_Fp16Ops_l80_58 = shadow_weight_fp_6_2;
        _zz__zz_when_Fp16Ops_l80_58_1 = pe_weight_fp_6_2;
        _zz_accum_int_6_4 = shadow_weight_int_6_2;
        _zz_accum_int_6_5 = pe_weight_int_6_2;
        _zz__zz_when_Fp16Ops_l80_61 = shadow_weight_fp_7_2;
        _zz__zz_when_Fp16Ops_l80_61_1 = pe_weight_fp_7_2;
        _zz_accum_int_7_4 = shadow_weight_int_7_2;
        _zz_accum_int_7_5 = pe_weight_int_7_2;
      end
      3'b011 : begin
        _zz__zz_when_Fp16Ops_l80_40 = shadow_weight_fp_0_3;
        _zz__zz_when_Fp16Ops_l80_40_1 = pe_weight_fp_0_3;
        _zz_accum_int_0_4 = shadow_weight_int_0_3;
        _zz_accum_int_0_5 = pe_weight_int_0_3;
        _zz__zz_when_Fp16Ops_l80_43 = shadow_weight_fp_1_3;
        _zz__zz_when_Fp16Ops_l80_43_1 = pe_weight_fp_1_3;
        _zz_accum_int_1_4 = shadow_weight_int_1_3;
        _zz_accum_int_1_5 = pe_weight_int_1_3;
        _zz__zz_when_Fp16Ops_l80_46 = shadow_weight_fp_2_3;
        _zz__zz_when_Fp16Ops_l80_46_1 = pe_weight_fp_2_3;
        _zz_accum_int_2_4 = shadow_weight_int_2_3;
        _zz_accum_int_2_5 = pe_weight_int_2_3;
        _zz__zz_when_Fp16Ops_l80_49 = shadow_weight_fp_3_3;
        _zz__zz_when_Fp16Ops_l80_49_1 = pe_weight_fp_3_3;
        _zz_accum_int_3_4 = shadow_weight_int_3_3;
        _zz_accum_int_3_5 = pe_weight_int_3_3;
        _zz__zz_when_Fp16Ops_l80_52 = shadow_weight_fp_4_3;
        _zz__zz_when_Fp16Ops_l80_52_1 = pe_weight_fp_4_3;
        _zz_accum_int_4_4 = shadow_weight_int_4_3;
        _zz_accum_int_4_5 = pe_weight_int_4_3;
        _zz__zz_when_Fp16Ops_l80_55 = shadow_weight_fp_5_3;
        _zz__zz_when_Fp16Ops_l80_55_1 = pe_weight_fp_5_3;
        _zz_accum_int_5_4 = shadow_weight_int_5_3;
        _zz_accum_int_5_5 = pe_weight_int_5_3;
        _zz__zz_when_Fp16Ops_l80_58 = shadow_weight_fp_6_3;
        _zz__zz_when_Fp16Ops_l80_58_1 = pe_weight_fp_6_3;
        _zz_accum_int_6_4 = shadow_weight_int_6_3;
        _zz_accum_int_6_5 = pe_weight_int_6_3;
        _zz__zz_when_Fp16Ops_l80_61 = shadow_weight_fp_7_3;
        _zz__zz_when_Fp16Ops_l80_61_1 = pe_weight_fp_7_3;
        _zz_accum_int_7_4 = shadow_weight_int_7_3;
        _zz_accum_int_7_5 = pe_weight_int_7_3;
      end
      3'b100 : begin
        _zz__zz_when_Fp16Ops_l80_40 = shadow_weight_fp_0_4;
        _zz__zz_when_Fp16Ops_l80_40_1 = pe_weight_fp_0_4;
        _zz_accum_int_0_4 = shadow_weight_int_0_4;
        _zz_accum_int_0_5 = pe_weight_int_0_4;
        _zz__zz_when_Fp16Ops_l80_43 = shadow_weight_fp_1_4;
        _zz__zz_when_Fp16Ops_l80_43_1 = pe_weight_fp_1_4;
        _zz_accum_int_1_4 = shadow_weight_int_1_4;
        _zz_accum_int_1_5 = pe_weight_int_1_4;
        _zz__zz_when_Fp16Ops_l80_46 = shadow_weight_fp_2_4;
        _zz__zz_when_Fp16Ops_l80_46_1 = pe_weight_fp_2_4;
        _zz_accum_int_2_4 = shadow_weight_int_2_4;
        _zz_accum_int_2_5 = pe_weight_int_2_4;
        _zz__zz_when_Fp16Ops_l80_49 = shadow_weight_fp_3_4;
        _zz__zz_when_Fp16Ops_l80_49_1 = pe_weight_fp_3_4;
        _zz_accum_int_3_4 = shadow_weight_int_3_4;
        _zz_accum_int_3_5 = pe_weight_int_3_4;
        _zz__zz_when_Fp16Ops_l80_52 = shadow_weight_fp_4_4;
        _zz__zz_when_Fp16Ops_l80_52_1 = pe_weight_fp_4_4;
        _zz_accum_int_4_4 = shadow_weight_int_4_4;
        _zz_accum_int_4_5 = pe_weight_int_4_4;
        _zz__zz_when_Fp16Ops_l80_55 = shadow_weight_fp_5_4;
        _zz__zz_when_Fp16Ops_l80_55_1 = pe_weight_fp_5_4;
        _zz_accum_int_5_4 = shadow_weight_int_5_4;
        _zz_accum_int_5_5 = pe_weight_int_5_4;
        _zz__zz_when_Fp16Ops_l80_58 = shadow_weight_fp_6_4;
        _zz__zz_when_Fp16Ops_l80_58_1 = pe_weight_fp_6_4;
        _zz_accum_int_6_4 = shadow_weight_int_6_4;
        _zz_accum_int_6_5 = pe_weight_int_6_4;
        _zz__zz_when_Fp16Ops_l80_61 = shadow_weight_fp_7_4;
        _zz__zz_when_Fp16Ops_l80_61_1 = pe_weight_fp_7_4;
        _zz_accum_int_7_4 = shadow_weight_int_7_4;
        _zz_accum_int_7_5 = pe_weight_int_7_4;
      end
      3'b101 : begin
        _zz__zz_when_Fp16Ops_l80_40 = shadow_weight_fp_0_5;
        _zz__zz_when_Fp16Ops_l80_40_1 = pe_weight_fp_0_5;
        _zz_accum_int_0_4 = shadow_weight_int_0_5;
        _zz_accum_int_0_5 = pe_weight_int_0_5;
        _zz__zz_when_Fp16Ops_l80_43 = shadow_weight_fp_1_5;
        _zz__zz_when_Fp16Ops_l80_43_1 = pe_weight_fp_1_5;
        _zz_accum_int_1_4 = shadow_weight_int_1_5;
        _zz_accum_int_1_5 = pe_weight_int_1_5;
        _zz__zz_when_Fp16Ops_l80_46 = shadow_weight_fp_2_5;
        _zz__zz_when_Fp16Ops_l80_46_1 = pe_weight_fp_2_5;
        _zz_accum_int_2_4 = shadow_weight_int_2_5;
        _zz_accum_int_2_5 = pe_weight_int_2_5;
        _zz__zz_when_Fp16Ops_l80_49 = shadow_weight_fp_3_5;
        _zz__zz_when_Fp16Ops_l80_49_1 = pe_weight_fp_3_5;
        _zz_accum_int_3_4 = shadow_weight_int_3_5;
        _zz_accum_int_3_5 = pe_weight_int_3_5;
        _zz__zz_when_Fp16Ops_l80_52 = shadow_weight_fp_4_5;
        _zz__zz_when_Fp16Ops_l80_52_1 = pe_weight_fp_4_5;
        _zz_accum_int_4_4 = shadow_weight_int_4_5;
        _zz_accum_int_4_5 = pe_weight_int_4_5;
        _zz__zz_when_Fp16Ops_l80_55 = shadow_weight_fp_5_5;
        _zz__zz_when_Fp16Ops_l80_55_1 = pe_weight_fp_5_5;
        _zz_accum_int_5_4 = shadow_weight_int_5_5;
        _zz_accum_int_5_5 = pe_weight_int_5_5;
        _zz__zz_when_Fp16Ops_l80_58 = shadow_weight_fp_6_5;
        _zz__zz_when_Fp16Ops_l80_58_1 = pe_weight_fp_6_5;
        _zz_accum_int_6_4 = shadow_weight_int_6_5;
        _zz_accum_int_6_5 = pe_weight_int_6_5;
        _zz__zz_when_Fp16Ops_l80_61 = shadow_weight_fp_7_5;
        _zz__zz_when_Fp16Ops_l80_61_1 = pe_weight_fp_7_5;
        _zz_accum_int_7_4 = shadow_weight_int_7_5;
        _zz_accum_int_7_5 = pe_weight_int_7_5;
      end
      3'b110 : begin
        _zz__zz_when_Fp16Ops_l80_40 = shadow_weight_fp_0_6;
        _zz__zz_when_Fp16Ops_l80_40_1 = pe_weight_fp_0_6;
        _zz_accum_int_0_4 = shadow_weight_int_0_6;
        _zz_accum_int_0_5 = pe_weight_int_0_6;
        _zz__zz_when_Fp16Ops_l80_43 = shadow_weight_fp_1_6;
        _zz__zz_when_Fp16Ops_l80_43_1 = pe_weight_fp_1_6;
        _zz_accum_int_1_4 = shadow_weight_int_1_6;
        _zz_accum_int_1_5 = pe_weight_int_1_6;
        _zz__zz_when_Fp16Ops_l80_46 = shadow_weight_fp_2_6;
        _zz__zz_when_Fp16Ops_l80_46_1 = pe_weight_fp_2_6;
        _zz_accum_int_2_4 = shadow_weight_int_2_6;
        _zz_accum_int_2_5 = pe_weight_int_2_6;
        _zz__zz_when_Fp16Ops_l80_49 = shadow_weight_fp_3_6;
        _zz__zz_when_Fp16Ops_l80_49_1 = pe_weight_fp_3_6;
        _zz_accum_int_3_4 = shadow_weight_int_3_6;
        _zz_accum_int_3_5 = pe_weight_int_3_6;
        _zz__zz_when_Fp16Ops_l80_52 = shadow_weight_fp_4_6;
        _zz__zz_when_Fp16Ops_l80_52_1 = pe_weight_fp_4_6;
        _zz_accum_int_4_4 = shadow_weight_int_4_6;
        _zz_accum_int_4_5 = pe_weight_int_4_6;
        _zz__zz_when_Fp16Ops_l80_55 = shadow_weight_fp_5_6;
        _zz__zz_when_Fp16Ops_l80_55_1 = pe_weight_fp_5_6;
        _zz_accum_int_5_4 = shadow_weight_int_5_6;
        _zz_accum_int_5_5 = pe_weight_int_5_6;
        _zz__zz_when_Fp16Ops_l80_58 = shadow_weight_fp_6_6;
        _zz__zz_when_Fp16Ops_l80_58_1 = pe_weight_fp_6_6;
        _zz_accum_int_6_4 = shadow_weight_int_6_6;
        _zz_accum_int_6_5 = pe_weight_int_6_6;
        _zz__zz_when_Fp16Ops_l80_61 = shadow_weight_fp_7_6;
        _zz__zz_when_Fp16Ops_l80_61_1 = pe_weight_fp_7_6;
        _zz_accum_int_7_4 = shadow_weight_int_7_6;
        _zz_accum_int_7_5 = pe_weight_int_7_6;
      end
      default : begin
        _zz__zz_when_Fp16Ops_l80_40 = shadow_weight_fp_0_7;
        _zz__zz_when_Fp16Ops_l80_40_1 = pe_weight_fp_0_7;
        _zz_accum_int_0_4 = shadow_weight_int_0_7;
        _zz_accum_int_0_5 = pe_weight_int_0_7;
        _zz__zz_when_Fp16Ops_l80_43 = shadow_weight_fp_1_7;
        _zz__zz_when_Fp16Ops_l80_43_1 = pe_weight_fp_1_7;
        _zz_accum_int_1_4 = shadow_weight_int_1_7;
        _zz_accum_int_1_5 = pe_weight_int_1_7;
        _zz__zz_when_Fp16Ops_l80_46 = shadow_weight_fp_2_7;
        _zz__zz_when_Fp16Ops_l80_46_1 = pe_weight_fp_2_7;
        _zz_accum_int_2_4 = shadow_weight_int_2_7;
        _zz_accum_int_2_5 = pe_weight_int_2_7;
        _zz__zz_when_Fp16Ops_l80_49 = shadow_weight_fp_3_7;
        _zz__zz_when_Fp16Ops_l80_49_1 = pe_weight_fp_3_7;
        _zz_accum_int_3_4 = shadow_weight_int_3_7;
        _zz_accum_int_3_5 = pe_weight_int_3_7;
        _zz__zz_when_Fp16Ops_l80_52 = shadow_weight_fp_4_7;
        _zz__zz_when_Fp16Ops_l80_52_1 = pe_weight_fp_4_7;
        _zz_accum_int_4_4 = shadow_weight_int_4_7;
        _zz_accum_int_4_5 = pe_weight_int_4_7;
        _zz__zz_when_Fp16Ops_l80_55 = shadow_weight_fp_5_7;
        _zz__zz_when_Fp16Ops_l80_55_1 = pe_weight_fp_5_7;
        _zz_accum_int_5_4 = shadow_weight_int_5_7;
        _zz_accum_int_5_5 = pe_weight_int_5_7;
        _zz__zz_when_Fp16Ops_l80_58 = shadow_weight_fp_6_7;
        _zz__zz_when_Fp16Ops_l80_58_1 = pe_weight_fp_6_7;
        _zz_accum_int_6_4 = shadow_weight_int_6_7;
        _zz_accum_int_6_5 = pe_weight_int_6_7;
        _zz__zz_when_Fp16Ops_l80_61 = shadow_weight_fp_7_7;
        _zz__zz_when_Fp16Ops_l80_61_1 = pe_weight_fp_7_7;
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
  assign _zz_when_Fp16Ops_l80_1 = accum_int_0[31];
  assign _zz_when_Fp16Ops_l400 = (_zz_when_Fp16Ops_l80_1 ? _zz__zz_when_Fp16Ops_l400 : accum_int_0);
  assign when_Fp16Ops_l380 = ($signed(accum_int_0) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l380) begin
      _zz_when_Fp16Ops_l80 = 16'h0;
    end else begin
      if(when_Fp16Ops_l406) begin
        _zz_when_Fp16Ops_l80 = {{_zz_when_Fp16Ops_l80_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l409) begin
          _zz_when_Fp16Ops_l80 = {_zz_when_Fp16Ops_l80_1,15'h0};
        end else begin
          _zz_when_Fp16Ops_l80 = {{_zz_when_Fp16Ops_l80_1,_zz_when_Fp16Ops_l406_5[4 : 0]},_zz_when_Fp16Ops_l80_2};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l331 = _zz_when_Fp16Ops_l400[31 : 16];
  assign _zz_when_Fp16Ops_l406 = (_zz_when_Fp16Ops_l331 == 16'h0);
  assign _zz_when_Fp16Ops_l331_1 = (_zz_when_Fp16Ops_l406 ? _zz_when_Fp16Ops_l400[15 : 0] : _zz_when_Fp16Ops_l331);
  assign _zz_when_Fp16Ops_l331_2 = _zz_when_Fp16Ops_l331_1[15 : 8];
  assign _zz_when_Fp16Ops_l331_3 = (_zz_when_Fp16Ops_l331_2 == 8'h0);
  assign _zz_when_Fp16Ops_l331_4 = (_zz_when_Fp16Ops_l331_3 ? _zz_when_Fp16Ops_l331_1[7 : 0] : _zz_when_Fp16Ops_l331_2);
  assign _zz_when_Fp16Ops_l331_5 = _zz_when_Fp16Ops_l331_4[7 : 4];
  assign _zz_when_Fp16Ops_l331_6 = (_zz_when_Fp16Ops_l331_5 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_7 = (_zz_when_Fp16Ops_l331_6 ? _zz_when_Fp16Ops_l331_4[3 : 0] : _zz_when_Fp16Ops_l331_5);
  assign when_Fp16Ops_l331 = _zz_when_Fp16Ops_l331_7[3];
  always @(*) begin
    if(when_Fp16Ops_l331) begin
      _zz_when_Fp16Ops_l406_1 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333) begin
        _zz_when_Fp16Ops_l406_1 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335) begin
          _zz_when_Fp16Ops_l406_1 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337) begin
            _zz_when_Fp16Ops_l406_1 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l406_1 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333 = _zz_when_Fp16Ops_l331_7[2];
  assign when_Fp16Ops_l335 = _zz_when_Fp16Ops_l331_7[1];
  assign when_Fp16Ops_l337 = _zz_when_Fp16Ops_l331_7[0];
  assign _zz_when_Fp16Ops_l406_2 = (_zz_when_Fp16Ops_l331_6 ? _zz__zz_when_Fp16Ops_l406_2 : _zz__zz_when_Fp16Ops_l406_2_2);
  assign _zz_when_Fp16Ops_l406_3 = (_zz_when_Fp16Ops_l331_3 ? _zz__zz_when_Fp16Ops_l406_3 : _zz__zz_when_Fp16Ops_l406_3_2);
  assign _zz_when_Fp16Ops_l406_4 = (_zz_when_Fp16Ops_l406 ? _zz__zz_when_Fp16Ops_l406_4 : _zz__zz_when_Fp16Ops_l406_4_2);
  assign _zz_when_Fp16Ops_l400_1 = (_zz_when_Fp16Ops_l400 <<< _zz_when_Fp16Ops_l406_4);
  assign _zz_when_Fp16Ops_l400_2 = (_zz__zz_when_Fp16Ops_l400_2 + _zz__zz_when_Fp16Ops_l400_2_2);
  assign when_Fp16Ops_l400 = _zz_when_Fp16Ops_l400_2[10];
  assign _zz_when_Fp16Ops_l406_5 = (_zz__zz_when_Fp16Ops_l406_5 + _zz__zz_when_Fp16Ops_l406_5_2);
  always @(*) begin
    if(when_Fp16Ops_l400) begin
      _zz_when_Fp16Ops_l80_2 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l80_2 = _zz_when_Fp16Ops_l400_2[9 : 0];
    end
  end

  assign when_Fp16Ops_l406 = (7'h1f <= _zz_when_Fp16Ops_l406_5);
  assign when_Fp16Ops_l409 = (_zz_when_Fp16Ops_l406_5 == 7'h0);
  assign _zz_when_Fp16Ops_l80_3 = (((_zz_when_Fp16Ops_l80[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80[15],15'h0} : _zz_when_Fp16Ops_l80);
  assign _zz_when_Fp16Ops_l80_4 = (((scale_regs_0[14 : 10] == 5'h0) && (scale_regs_0[9 : 0] != 10'h0)) ? {scale_regs_0[15],15'h0} : scale_regs_0);
  assign _zz_dequant_fp16_0_1 = (_zz_when_Fp16Ops_l80_3[15] ^ _zz_when_Fp16Ops_l80_4[15]);
  assign _zz_when_Fp16Ops_l82 = (_zz_when_Fp16Ops_l80_3[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_1 = (_zz_when_Fp16Ops_l80_4[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_2 = ((_zz_when_Fp16Ops_l80_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_3[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_3 = ((_zz_when_Fp16Ops_l80_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_4[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80 = (((_zz_when_Fp16Ops_l80_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_3[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_4[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80) begin
      _zz_dequant_fp16_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82) begin
        _zz_dequant_fp16_0 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84) begin
          _zz_dequant_fp16_0 = {{_zz_dequant_fp16_0_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86) begin
            _zz_dequant_fp16_0 = {_zz_dequant_fp16_0_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132) begin
              _zz_dequant_fp16_0 = {{_zz_dequant_fp16_0_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134) begin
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

  assign _zz_when_Fp16Ops_l112 = ({1'b1,_zz_when_Fp16Ops_l80_3[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_4[9 : 0]});
  assign when_Fp16Ops_l112 = _zz_when_Fp16Ops_l112[21];
  always @(*) begin
    if(when_Fp16Ops_l112) begin
      _zz_when_Fp16Ops_l125 = _zz_when_Fp16Ops_l112[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l125 = _zz_when_Fp16Ops_l112[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l112) begin
      _zz_when_Fp16Ops_l125_1 = _zz_when_Fp16Ops_l112[10];
    end else begin
      _zz_when_Fp16Ops_l125_1 = _zz_when_Fp16Ops_l112[9];
    end
  end

  assign _zz_when_Fp16Ops_l125_2 = (_zz__zz_when_Fp16Ops_l125_2 + _zz__zz_when_Fp16Ops_l125_2_1);
  assign when_Fp16Ops_l125 = _zz_when_Fp16Ops_l125_2[10];
  assign _zz_when_Fp16Ops_l132 = ($signed(_zz__zz_when_Fp16Ops_l132) + $signed(_zz__zz_when_Fp16Ops_l132_12));
  always @(*) begin
    if(when_Fp16Ops_l125) begin
      _zz_dequant_fp16_0_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_0_2 = _zz_when_Fp16Ops_l125_2[9 : 0];
    end
  end

  assign when_Fp16Ops_l132 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132));
  assign when_Fp16Ops_l134 = ($signed(_zz_when_Fp16Ops_l132) <= $signed(8'h0));
  assign when_Fp16Ops_l82 = ((_zz_when_Fp16Ops_l82_2 && _zz_when_Fp16Ops_l82_1) || (_zz_when_Fp16Ops_l82 && _zz_when_Fp16Ops_l82_3));
  assign when_Fp16Ops_l84 = (_zz_when_Fp16Ops_l82_2 || _zz_when_Fp16Ops_l82_3);
  assign when_Fp16Ops_l86 = (_zz_when_Fp16Ops_l82 || _zz_when_Fp16Ops_l82_1);
  assign dequant_fp16_0 = _zz_dequant_fp16_0;
  assign _zz_when_Fp16Ops_l80_6 = accum_int_1[31];
  assign _zz_when_Fp16Ops_l400_3 = (_zz_when_Fp16Ops_l80_6 ? _zz__zz_when_Fp16Ops_l400_3 : accum_int_1);
  assign when_Fp16Ops_l380_1 = ($signed(accum_int_1) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l380_1) begin
      _zz_when_Fp16Ops_l80_5 = 16'h0;
    end else begin
      if(when_Fp16Ops_l406_1) begin
        _zz_when_Fp16Ops_l80_5 = {{_zz_when_Fp16Ops_l80_6,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l409_1) begin
          _zz_when_Fp16Ops_l80_5 = {_zz_when_Fp16Ops_l80_6,15'h0};
        end else begin
          _zz_when_Fp16Ops_l80_5 = {{_zz_when_Fp16Ops_l80_6,_zz_when_Fp16Ops_l406_11[4 : 0]},_zz_when_Fp16Ops_l80_7};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l331_8 = _zz_when_Fp16Ops_l400_3[31 : 16];
  assign _zz_when_Fp16Ops_l406_6 = (_zz_when_Fp16Ops_l331_8 == 16'h0);
  assign _zz_when_Fp16Ops_l331_9 = (_zz_when_Fp16Ops_l406_6 ? _zz_when_Fp16Ops_l400_3[15 : 0] : _zz_when_Fp16Ops_l331_8);
  assign _zz_when_Fp16Ops_l331_10 = _zz_when_Fp16Ops_l331_9[15 : 8];
  assign _zz_when_Fp16Ops_l331_11 = (_zz_when_Fp16Ops_l331_10 == 8'h0);
  assign _zz_when_Fp16Ops_l331_12 = (_zz_when_Fp16Ops_l331_11 ? _zz_when_Fp16Ops_l331_9[7 : 0] : _zz_when_Fp16Ops_l331_10);
  assign _zz_when_Fp16Ops_l331_13 = _zz_when_Fp16Ops_l331_12[7 : 4];
  assign _zz_when_Fp16Ops_l331_14 = (_zz_when_Fp16Ops_l331_13 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_15 = (_zz_when_Fp16Ops_l331_14 ? _zz_when_Fp16Ops_l331_12[3 : 0] : _zz_when_Fp16Ops_l331_13);
  assign when_Fp16Ops_l331_1 = _zz_when_Fp16Ops_l331_15[3];
  always @(*) begin
    if(when_Fp16Ops_l331_1) begin
      _zz_when_Fp16Ops_l406_7 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_1) begin
        _zz_when_Fp16Ops_l406_7 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_1) begin
          _zz_when_Fp16Ops_l406_7 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_1) begin
            _zz_when_Fp16Ops_l406_7 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l406_7 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_1 = _zz_when_Fp16Ops_l331_15[2];
  assign when_Fp16Ops_l335_1 = _zz_when_Fp16Ops_l331_15[1];
  assign when_Fp16Ops_l337_1 = _zz_when_Fp16Ops_l331_15[0];
  assign _zz_when_Fp16Ops_l406_8 = (_zz_when_Fp16Ops_l331_14 ? _zz__zz_when_Fp16Ops_l406_8 : _zz__zz_when_Fp16Ops_l406_8_2);
  assign _zz_when_Fp16Ops_l406_9 = (_zz_when_Fp16Ops_l331_11 ? _zz__zz_when_Fp16Ops_l406_9 : _zz__zz_when_Fp16Ops_l406_9_2);
  assign _zz_when_Fp16Ops_l406_10 = (_zz_when_Fp16Ops_l406_6 ? _zz__zz_when_Fp16Ops_l406_10 : _zz__zz_when_Fp16Ops_l406_10_2);
  assign _zz_when_Fp16Ops_l400_4 = (_zz_when_Fp16Ops_l400_3 <<< _zz_when_Fp16Ops_l406_10);
  assign _zz_when_Fp16Ops_l400_5 = (_zz__zz_when_Fp16Ops_l400_5 + _zz__zz_when_Fp16Ops_l400_5_2);
  assign when_Fp16Ops_l400_1 = _zz_when_Fp16Ops_l400_5[10];
  assign _zz_when_Fp16Ops_l406_11 = (_zz__zz_when_Fp16Ops_l406_11 + _zz__zz_when_Fp16Ops_l406_11_2);
  always @(*) begin
    if(when_Fp16Ops_l400_1) begin
      _zz_when_Fp16Ops_l80_7 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l80_7 = _zz_when_Fp16Ops_l400_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l406_1 = (7'h1f <= _zz_when_Fp16Ops_l406_11);
  assign when_Fp16Ops_l409_1 = (_zz_when_Fp16Ops_l406_11 == 7'h0);
  assign _zz_when_Fp16Ops_l80_8 = (((_zz_when_Fp16Ops_l80_5[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_5[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_5[15],15'h0} : _zz_when_Fp16Ops_l80_5);
  assign _zz_when_Fp16Ops_l80_9 = (((scale_regs_1[14 : 10] == 5'h0) && (scale_regs_1[9 : 0] != 10'h0)) ? {scale_regs_1[15],15'h0} : scale_regs_1);
  assign _zz_dequant_fp16_1_1 = (_zz_when_Fp16Ops_l80_8[15] ^ _zz_when_Fp16Ops_l80_9[15]);
  assign _zz_when_Fp16Ops_l82_4 = (_zz_when_Fp16Ops_l80_8[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_5 = (_zz_when_Fp16Ops_l80_9[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_6 = ((_zz_when_Fp16Ops_l80_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_8[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_7 = ((_zz_when_Fp16Ops_l80_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_9[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_1 = (((_zz_when_Fp16Ops_l80_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_8[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_9[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_1) begin
      _zz_dequant_fp16_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_1) begin
        _zz_dequant_fp16_1 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_1) begin
          _zz_dequant_fp16_1 = {{_zz_dequant_fp16_1_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_1) begin
            _zz_dequant_fp16_1 = {_zz_dequant_fp16_1_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_1) begin
              _zz_dequant_fp16_1 = {{_zz_dequant_fp16_1_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_1) begin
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

  assign _zz_when_Fp16Ops_l112_1 = ({1'b1,_zz_when_Fp16Ops_l80_8[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_9[9 : 0]});
  assign when_Fp16Ops_l112_1 = _zz_when_Fp16Ops_l112_1[21];
  always @(*) begin
    if(when_Fp16Ops_l112_1) begin
      _zz_when_Fp16Ops_l125_3 = _zz_when_Fp16Ops_l112_1[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l125_3 = _zz_when_Fp16Ops_l112_1[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l112_1) begin
      _zz_when_Fp16Ops_l125_4 = _zz_when_Fp16Ops_l112_1[10];
    end else begin
      _zz_when_Fp16Ops_l125_4 = _zz_when_Fp16Ops_l112_1[9];
    end
  end

  assign _zz_when_Fp16Ops_l125_5 = (_zz__zz_when_Fp16Ops_l125_5 + _zz__zz_when_Fp16Ops_l125_5_1);
  assign when_Fp16Ops_l125_1 = _zz_when_Fp16Ops_l125_5[10];
  assign _zz_when_Fp16Ops_l132_1 = ($signed(_zz__zz_when_Fp16Ops_l132_1_1) + $signed(_zz__zz_when_Fp16Ops_l132_1_13));
  always @(*) begin
    if(when_Fp16Ops_l125_1) begin
      _zz_dequant_fp16_1_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_1_2 = _zz_when_Fp16Ops_l125_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_1 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_1));
  assign when_Fp16Ops_l134_1 = ($signed(_zz_when_Fp16Ops_l132_1) <= $signed(8'h0));
  assign when_Fp16Ops_l82_1 = ((_zz_when_Fp16Ops_l82_6 && _zz_when_Fp16Ops_l82_5) || (_zz_when_Fp16Ops_l82_4 && _zz_when_Fp16Ops_l82_7));
  assign when_Fp16Ops_l84_1 = (_zz_when_Fp16Ops_l82_6 || _zz_when_Fp16Ops_l82_7);
  assign when_Fp16Ops_l86_1 = (_zz_when_Fp16Ops_l82_4 || _zz_when_Fp16Ops_l82_5);
  assign dequant_fp16_1 = _zz_dequant_fp16_1;
  assign _zz_when_Fp16Ops_l80_11 = accum_int_2[31];
  assign _zz_when_Fp16Ops_l400_6 = (_zz_when_Fp16Ops_l80_11 ? _zz__zz_when_Fp16Ops_l400_6 : accum_int_2);
  assign when_Fp16Ops_l380_2 = ($signed(accum_int_2) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l380_2) begin
      _zz_when_Fp16Ops_l80_10 = 16'h0;
    end else begin
      if(when_Fp16Ops_l406_2) begin
        _zz_when_Fp16Ops_l80_10 = {{_zz_when_Fp16Ops_l80_11,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l409_2) begin
          _zz_when_Fp16Ops_l80_10 = {_zz_when_Fp16Ops_l80_11,15'h0};
        end else begin
          _zz_when_Fp16Ops_l80_10 = {{_zz_when_Fp16Ops_l80_11,_zz_when_Fp16Ops_l406_17[4 : 0]},_zz_when_Fp16Ops_l80_12};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l331_16 = _zz_when_Fp16Ops_l400_6[31 : 16];
  assign _zz_when_Fp16Ops_l406_12 = (_zz_when_Fp16Ops_l331_16 == 16'h0);
  assign _zz_when_Fp16Ops_l331_17 = (_zz_when_Fp16Ops_l406_12 ? _zz_when_Fp16Ops_l400_6[15 : 0] : _zz_when_Fp16Ops_l331_16);
  assign _zz_when_Fp16Ops_l331_18 = _zz_when_Fp16Ops_l331_17[15 : 8];
  assign _zz_when_Fp16Ops_l331_19 = (_zz_when_Fp16Ops_l331_18 == 8'h0);
  assign _zz_when_Fp16Ops_l331_20 = (_zz_when_Fp16Ops_l331_19 ? _zz_when_Fp16Ops_l331_17[7 : 0] : _zz_when_Fp16Ops_l331_18);
  assign _zz_when_Fp16Ops_l331_21 = _zz_when_Fp16Ops_l331_20[7 : 4];
  assign _zz_when_Fp16Ops_l331_22 = (_zz_when_Fp16Ops_l331_21 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_23 = (_zz_when_Fp16Ops_l331_22 ? _zz_when_Fp16Ops_l331_20[3 : 0] : _zz_when_Fp16Ops_l331_21);
  assign when_Fp16Ops_l331_2 = _zz_when_Fp16Ops_l331_23[3];
  always @(*) begin
    if(when_Fp16Ops_l331_2) begin
      _zz_when_Fp16Ops_l406_13 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_2) begin
        _zz_when_Fp16Ops_l406_13 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_2) begin
          _zz_when_Fp16Ops_l406_13 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_2) begin
            _zz_when_Fp16Ops_l406_13 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l406_13 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_2 = _zz_when_Fp16Ops_l331_23[2];
  assign when_Fp16Ops_l335_2 = _zz_when_Fp16Ops_l331_23[1];
  assign when_Fp16Ops_l337_2 = _zz_when_Fp16Ops_l331_23[0];
  assign _zz_when_Fp16Ops_l406_14 = (_zz_when_Fp16Ops_l331_22 ? _zz__zz_when_Fp16Ops_l406_14 : _zz__zz_when_Fp16Ops_l406_14_2);
  assign _zz_when_Fp16Ops_l406_15 = (_zz_when_Fp16Ops_l331_19 ? _zz__zz_when_Fp16Ops_l406_15 : _zz__zz_when_Fp16Ops_l406_15_2);
  assign _zz_when_Fp16Ops_l406_16 = (_zz_when_Fp16Ops_l406_12 ? _zz__zz_when_Fp16Ops_l406_16 : _zz__zz_when_Fp16Ops_l406_16_2);
  assign _zz_when_Fp16Ops_l400_7 = (_zz_when_Fp16Ops_l400_6 <<< _zz_when_Fp16Ops_l406_16);
  assign _zz_when_Fp16Ops_l400_8 = (_zz__zz_when_Fp16Ops_l400_8 + _zz__zz_when_Fp16Ops_l400_8_2);
  assign when_Fp16Ops_l400_2 = _zz_when_Fp16Ops_l400_8[10];
  assign _zz_when_Fp16Ops_l406_17 = (_zz__zz_when_Fp16Ops_l406_17 + _zz__zz_when_Fp16Ops_l406_17_2);
  always @(*) begin
    if(when_Fp16Ops_l400_2) begin
      _zz_when_Fp16Ops_l80_12 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l80_12 = _zz_when_Fp16Ops_l400_8[9 : 0];
    end
  end

  assign when_Fp16Ops_l406_2 = (7'h1f <= _zz_when_Fp16Ops_l406_17);
  assign when_Fp16Ops_l409_2 = (_zz_when_Fp16Ops_l406_17 == 7'h0);
  assign _zz_when_Fp16Ops_l80_13 = (((_zz_when_Fp16Ops_l80_10[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_10[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_10[15],15'h0} : _zz_when_Fp16Ops_l80_10);
  assign _zz_when_Fp16Ops_l80_14 = (((scale_regs_2[14 : 10] == 5'h0) && (scale_regs_2[9 : 0] != 10'h0)) ? {scale_regs_2[15],15'h0} : scale_regs_2);
  assign _zz_dequant_fp16_2_1 = (_zz_when_Fp16Ops_l80_13[15] ^ _zz_when_Fp16Ops_l80_14[15]);
  assign _zz_when_Fp16Ops_l82_8 = (_zz_when_Fp16Ops_l80_13[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_9 = (_zz_when_Fp16Ops_l80_14[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_10 = ((_zz_when_Fp16Ops_l80_13[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_13[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_11 = ((_zz_when_Fp16Ops_l80_14[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_14[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_2 = (((_zz_when_Fp16Ops_l80_13[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_13[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_14[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_14[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_2) begin
      _zz_dequant_fp16_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_2) begin
        _zz_dequant_fp16_2 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_2) begin
          _zz_dequant_fp16_2 = {{_zz_dequant_fp16_2_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_2) begin
            _zz_dequant_fp16_2 = {_zz_dequant_fp16_2_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_2) begin
              _zz_dequant_fp16_2 = {{_zz_dequant_fp16_2_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_2) begin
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

  assign _zz_when_Fp16Ops_l112_2 = ({1'b1,_zz_when_Fp16Ops_l80_13[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_14[9 : 0]});
  assign when_Fp16Ops_l112_2 = _zz_when_Fp16Ops_l112_2[21];
  always @(*) begin
    if(when_Fp16Ops_l112_2) begin
      _zz_when_Fp16Ops_l125_6 = _zz_when_Fp16Ops_l112_2[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l125_6 = _zz_when_Fp16Ops_l112_2[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l112_2) begin
      _zz_when_Fp16Ops_l125_7 = _zz_when_Fp16Ops_l112_2[10];
    end else begin
      _zz_when_Fp16Ops_l125_7 = _zz_when_Fp16Ops_l112_2[9];
    end
  end

  assign _zz_when_Fp16Ops_l125_8 = (_zz__zz_when_Fp16Ops_l125_8 + _zz__zz_when_Fp16Ops_l125_8_1);
  assign when_Fp16Ops_l125_2 = _zz_when_Fp16Ops_l125_8[10];
  assign _zz_when_Fp16Ops_l132_2 = ($signed(_zz__zz_when_Fp16Ops_l132_2_1) + $signed(_zz__zz_when_Fp16Ops_l132_2_13));
  always @(*) begin
    if(when_Fp16Ops_l125_2) begin
      _zz_dequant_fp16_2_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_2_2 = _zz_when_Fp16Ops_l125_8[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_2 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_2));
  assign when_Fp16Ops_l134_2 = ($signed(_zz_when_Fp16Ops_l132_2) <= $signed(8'h0));
  assign when_Fp16Ops_l82_2 = ((_zz_when_Fp16Ops_l82_10 && _zz_when_Fp16Ops_l82_9) || (_zz_when_Fp16Ops_l82_8 && _zz_when_Fp16Ops_l82_11));
  assign when_Fp16Ops_l84_2 = (_zz_when_Fp16Ops_l82_10 || _zz_when_Fp16Ops_l82_11);
  assign when_Fp16Ops_l86_2 = (_zz_when_Fp16Ops_l82_8 || _zz_when_Fp16Ops_l82_9);
  assign dequant_fp16_2 = _zz_dequant_fp16_2;
  assign _zz_when_Fp16Ops_l80_16 = accum_int_3[31];
  assign _zz_when_Fp16Ops_l400_9 = (_zz_when_Fp16Ops_l80_16 ? _zz__zz_when_Fp16Ops_l400_9 : accum_int_3);
  assign when_Fp16Ops_l380_3 = ($signed(accum_int_3) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l380_3) begin
      _zz_when_Fp16Ops_l80_15 = 16'h0;
    end else begin
      if(when_Fp16Ops_l406_3) begin
        _zz_when_Fp16Ops_l80_15 = {{_zz_when_Fp16Ops_l80_16,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l409_3) begin
          _zz_when_Fp16Ops_l80_15 = {_zz_when_Fp16Ops_l80_16,15'h0};
        end else begin
          _zz_when_Fp16Ops_l80_15 = {{_zz_when_Fp16Ops_l80_16,_zz_when_Fp16Ops_l406_23[4 : 0]},_zz_when_Fp16Ops_l80_17};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l331_24 = _zz_when_Fp16Ops_l400_9[31 : 16];
  assign _zz_when_Fp16Ops_l406_18 = (_zz_when_Fp16Ops_l331_24 == 16'h0);
  assign _zz_when_Fp16Ops_l331_25 = (_zz_when_Fp16Ops_l406_18 ? _zz_when_Fp16Ops_l400_9[15 : 0] : _zz_when_Fp16Ops_l331_24);
  assign _zz_when_Fp16Ops_l331_26 = _zz_when_Fp16Ops_l331_25[15 : 8];
  assign _zz_when_Fp16Ops_l331_27 = (_zz_when_Fp16Ops_l331_26 == 8'h0);
  assign _zz_when_Fp16Ops_l331_28 = (_zz_when_Fp16Ops_l331_27 ? _zz_when_Fp16Ops_l331_25[7 : 0] : _zz_when_Fp16Ops_l331_26);
  assign _zz_when_Fp16Ops_l331_29 = _zz_when_Fp16Ops_l331_28[7 : 4];
  assign _zz_when_Fp16Ops_l331_30 = (_zz_when_Fp16Ops_l331_29 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_31 = (_zz_when_Fp16Ops_l331_30 ? _zz_when_Fp16Ops_l331_28[3 : 0] : _zz_when_Fp16Ops_l331_29);
  assign when_Fp16Ops_l331_3 = _zz_when_Fp16Ops_l331_31[3];
  always @(*) begin
    if(when_Fp16Ops_l331_3) begin
      _zz_when_Fp16Ops_l406_19 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_3) begin
        _zz_when_Fp16Ops_l406_19 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_3) begin
          _zz_when_Fp16Ops_l406_19 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_3) begin
            _zz_when_Fp16Ops_l406_19 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l406_19 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_3 = _zz_when_Fp16Ops_l331_31[2];
  assign when_Fp16Ops_l335_3 = _zz_when_Fp16Ops_l331_31[1];
  assign when_Fp16Ops_l337_3 = _zz_when_Fp16Ops_l331_31[0];
  assign _zz_when_Fp16Ops_l406_20 = (_zz_when_Fp16Ops_l331_30 ? _zz__zz_when_Fp16Ops_l406_20 : _zz__zz_when_Fp16Ops_l406_20_2);
  assign _zz_when_Fp16Ops_l406_21 = (_zz_when_Fp16Ops_l331_27 ? _zz__zz_when_Fp16Ops_l406_21 : _zz__zz_when_Fp16Ops_l406_21_2);
  assign _zz_when_Fp16Ops_l406_22 = (_zz_when_Fp16Ops_l406_18 ? _zz__zz_when_Fp16Ops_l406_22 : _zz__zz_when_Fp16Ops_l406_22_2);
  assign _zz_when_Fp16Ops_l400_10 = (_zz_when_Fp16Ops_l400_9 <<< _zz_when_Fp16Ops_l406_22);
  assign _zz_when_Fp16Ops_l400_11 = (_zz__zz_when_Fp16Ops_l400_11 + _zz__zz_when_Fp16Ops_l400_11_2);
  assign when_Fp16Ops_l400_3 = _zz_when_Fp16Ops_l400_11[10];
  assign _zz_when_Fp16Ops_l406_23 = (_zz__zz_when_Fp16Ops_l406_23 + _zz__zz_when_Fp16Ops_l406_23_2);
  always @(*) begin
    if(when_Fp16Ops_l400_3) begin
      _zz_when_Fp16Ops_l80_17 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l80_17 = _zz_when_Fp16Ops_l400_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l406_3 = (7'h1f <= _zz_when_Fp16Ops_l406_23);
  assign when_Fp16Ops_l409_3 = (_zz_when_Fp16Ops_l406_23 == 7'h0);
  assign _zz_when_Fp16Ops_l80_18 = (((_zz_when_Fp16Ops_l80_15[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_15[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_15[15],15'h0} : _zz_when_Fp16Ops_l80_15);
  assign _zz_when_Fp16Ops_l80_19 = (((scale_regs_3[14 : 10] == 5'h0) && (scale_regs_3[9 : 0] != 10'h0)) ? {scale_regs_3[15],15'h0} : scale_regs_3);
  assign _zz_dequant_fp16_3_1 = (_zz_when_Fp16Ops_l80_18[15] ^ _zz_when_Fp16Ops_l80_19[15]);
  assign _zz_when_Fp16Ops_l82_12 = (_zz_when_Fp16Ops_l80_18[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_13 = (_zz_when_Fp16Ops_l80_19[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_14 = ((_zz_when_Fp16Ops_l80_18[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_18[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_15 = ((_zz_when_Fp16Ops_l80_19[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_19[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_3 = (((_zz_when_Fp16Ops_l80_18[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_18[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_19[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_19[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_3) begin
      _zz_dequant_fp16_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_3) begin
        _zz_dequant_fp16_3 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_3) begin
          _zz_dequant_fp16_3 = {{_zz_dequant_fp16_3_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_3) begin
            _zz_dequant_fp16_3 = {_zz_dequant_fp16_3_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_3) begin
              _zz_dequant_fp16_3 = {{_zz_dequant_fp16_3_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_3) begin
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

  assign _zz_when_Fp16Ops_l112_3 = ({1'b1,_zz_when_Fp16Ops_l80_18[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_19[9 : 0]});
  assign when_Fp16Ops_l112_3 = _zz_when_Fp16Ops_l112_3[21];
  always @(*) begin
    if(when_Fp16Ops_l112_3) begin
      _zz_when_Fp16Ops_l125_9 = _zz_when_Fp16Ops_l112_3[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l125_9 = _zz_when_Fp16Ops_l112_3[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l112_3) begin
      _zz_when_Fp16Ops_l125_10 = _zz_when_Fp16Ops_l112_3[10];
    end else begin
      _zz_when_Fp16Ops_l125_10 = _zz_when_Fp16Ops_l112_3[9];
    end
  end

  assign _zz_when_Fp16Ops_l125_11 = (_zz__zz_when_Fp16Ops_l125_11 + _zz__zz_when_Fp16Ops_l125_11_1);
  assign when_Fp16Ops_l125_3 = _zz_when_Fp16Ops_l125_11[10];
  assign _zz_when_Fp16Ops_l132_3 = ($signed(_zz__zz_when_Fp16Ops_l132_3_1) + $signed(_zz__zz_when_Fp16Ops_l132_3_13));
  always @(*) begin
    if(when_Fp16Ops_l125_3) begin
      _zz_dequant_fp16_3_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_3_2 = _zz_when_Fp16Ops_l125_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_3 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_3));
  assign when_Fp16Ops_l134_3 = ($signed(_zz_when_Fp16Ops_l132_3) <= $signed(8'h0));
  assign when_Fp16Ops_l82_3 = ((_zz_when_Fp16Ops_l82_14 && _zz_when_Fp16Ops_l82_13) || (_zz_when_Fp16Ops_l82_12 && _zz_when_Fp16Ops_l82_15));
  assign when_Fp16Ops_l84_3 = (_zz_when_Fp16Ops_l82_14 || _zz_when_Fp16Ops_l82_15);
  assign when_Fp16Ops_l86_3 = (_zz_when_Fp16Ops_l82_12 || _zz_when_Fp16Ops_l82_13);
  assign dequant_fp16_3 = _zz_dequant_fp16_3;
  assign _zz_when_Fp16Ops_l80_21 = accum_int_4[31];
  assign _zz_when_Fp16Ops_l400_12 = (_zz_when_Fp16Ops_l80_21 ? _zz__zz_when_Fp16Ops_l400_12 : accum_int_4);
  assign when_Fp16Ops_l380_4 = ($signed(accum_int_4) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l380_4) begin
      _zz_when_Fp16Ops_l80_20 = 16'h0;
    end else begin
      if(when_Fp16Ops_l406_4) begin
        _zz_when_Fp16Ops_l80_20 = {{_zz_when_Fp16Ops_l80_21,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l409_4) begin
          _zz_when_Fp16Ops_l80_20 = {_zz_when_Fp16Ops_l80_21,15'h0};
        end else begin
          _zz_when_Fp16Ops_l80_20 = {{_zz_when_Fp16Ops_l80_21,_zz_when_Fp16Ops_l406_29[4 : 0]},_zz_when_Fp16Ops_l80_22};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l331_32 = _zz_when_Fp16Ops_l400_12[31 : 16];
  assign _zz_when_Fp16Ops_l406_24 = (_zz_when_Fp16Ops_l331_32 == 16'h0);
  assign _zz_when_Fp16Ops_l331_33 = (_zz_when_Fp16Ops_l406_24 ? _zz_when_Fp16Ops_l400_12[15 : 0] : _zz_when_Fp16Ops_l331_32);
  assign _zz_when_Fp16Ops_l331_34 = _zz_when_Fp16Ops_l331_33[15 : 8];
  assign _zz_when_Fp16Ops_l331_35 = (_zz_when_Fp16Ops_l331_34 == 8'h0);
  assign _zz_when_Fp16Ops_l331_36 = (_zz_when_Fp16Ops_l331_35 ? _zz_when_Fp16Ops_l331_33[7 : 0] : _zz_when_Fp16Ops_l331_34);
  assign _zz_when_Fp16Ops_l331_37 = _zz_when_Fp16Ops_l331_36[7 : 4];
  assign _zz_when_Fp16Ops_l331_38 = (_zz_when_Fp16Ops_l331_37 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_39 = (_zz_when_Fp16Ops_l331_38 ? _zz_when_Fp16Ops_l331_36[3 : 0] : _zz_when_Fp16Ops_l331_37);
  assign when_Fp16Ops_l331_4 = _zz_when_Fp16Ops_l331_39[3];
  always @(*) begin
    if(when_Fp16Ops_l331_4) begin
      _zz_when_Fp16Ops_l406_25 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_4) begin
        _zz_when_Fp16Ops_l406_25 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_4) begin
          _zz_when_Fp16Ops_l406_25 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_4) begin
            _zz_when_Fp16Ops_l406_25 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l406_25 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_4 = _zz_when_Fp16Ops_l331_39[2];
  assign when_Fp16Ops_l335_4 = _zz_when_Fp16Ops_l331_39[1];
  assign when_Fp16Ops_l337_4 = _zz_when_Fp16Ops_l331_39[0];
  assign _zz_when_Fp16Ops_l406_26 = (_zz_when_Fp16Ops_l331_38 ? _zz__zz_when_Fp16Ops_l406_26 : _zz__zz_when_Fp16Ops_l406_26_2);
  assign _zz_when_Fp16Ops_l406_27 = (_zz_when_Fp16Ops_l331_35 ? _zz__zz_when_Fp16Ops_l406_27 : _zz__zz_when_Fp16Ops_l406_27_2);
  assign _zz_when_Fp16Ops_l406_28 = (_zz_when_Fp16Ops_l406_24 ? _zz__zz_when_Fp16Ops_l406_28 : _zz__zz_when_Fp16Ops_l406_28_2);
  assign _zz_when_Fp16Ops_l400_13 = (_zz_when_Fp16Ops_l400_12 <<< _zz_when_Fp16Ops_l406_28);
  assign _zz_when_Fp16Ops_l400_14 = (_zz__zz_when_Fp16Ops_l400_14 + _zz__zz_when_Fp16Ops_l400_14_2);
  assign when_Fp16Ops_l400_4 = _zz_when_Fp16Ops_l400_14[10];
  assign _zz_when_Fp16Ops_l406_29 = (_zz__zz_when_Fp16Ops_l406_29 + _zz__zz_when_Fp16Ops_l406_29_2);
  always @(*) begin
    if(when_Fp16Ops_l400_4) begin
      _zz_when_Fp16Ops_l80_22 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l80_22 = _zz_when_Fp16Ops_l400_14[9 : 0];
    end
  end

  assign when_Fp16Ops_l406_4 = (7'h1f <= _zz_when_Fp16Ops_l406_29);
  assign when_Fp16Ops_l409_4 = (_zz_when_Fp16Ops_l406_29 == 7'h0);
  assign _zz_when_Fp16Ops_l80_23 = (((_zz_when_Fp16Ops_l80_20[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_20[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_20[15],15'h0} : _zz_when_Fp16Ops_l80_20);
  assign _zz_when_Fp16Ops_l80_24 = (((scale_regs_4[14 : 10] == 5'h0) && (scale_regs_4[9 : 0] != 10'h0)) ? {scale_regs_4[15],15'h0} : scale_regs_4);
  assign _zz_dequant_fp16_4_1 = (_zz_when_Fp16Ops_l80_23[15] ^ _zz_when_Fp16Ops_l80_24[15]);
  assign _zz_when_Fp16Ops_l82_16 = (_zz_when_Fp16Ops_l80_23[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_17 = (_zz_when_Fp16Ops_l80_24[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_18 = ((_zz_when_Fp16Ops_l80_23[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_23[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_19 = ((_zz_when_Fp16Ops_l80_24[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_24[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_4 = (((_zz_when_Fp16Ops_l80_23[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_23[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_24[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_24[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_4) begin
      _zz_dequant_fp16_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_4) begin
        _zz_dequant_fp16_4 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_4) begin
          _zz_dequant_fp16_4 = {{_zz_dequant_fp16_4_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_4) begin
            _zz_dequant_fp16_4 = {_zz_dequant_fp16_4_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_4) begin
              _zz_dequant_fp16_4 = {{_zz_dequant_fp16_4_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_4) begin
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

  assign _zz_when_Fp16Ops_l112_4 = ({1'b1,_zz_when_Fp16Ops_l80_23[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_24[9 : 0]});
  assign when_Fp16Ops_l112_4 = _zz_when_Fp16Ops_l112_4[21];
  always @(*) begin
    if(when_Fp16Ops_l112_4) begin
      _zz_when_Fp16Ops_l125_12 = _zz_when_Fp16Ops_l112_4[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l125_12 = _zz_when_Fp16Ops_l112_4[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l112_4) begin
      _zz_when_Fp16Ops_l125_13 = _zz_when_Fp16Ops_l112_4[10];
    end else begin
      _zz_when_Fp16Ops_l125_13 = _zz_when_Fp16Ops_l112_4[9];
    end
  end

  assign _zz_when_Fp16Ops_l125_14 = (_zz__zz_when_Fp16Ops_l125_14 + _zz__zz_when_Fp16Ops_l125_14_1);
  assign when_Fp16Ops_l125_4 = _zz_when_Fp16Ops_l125_14[10];
  assign _zz_when_Fp16Ops_l132_4 = ($signed(_zz__zz_when_Fp16Ops_l132_4_1) + $signed(_zz__zz_when_Fp16Ops_l132_4_13));
  always @(*) begin
    if(when_Fp16Ops_l125_4) begin
      _zz_dequant_fp16_4_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_4_2 = _zz_when_Fp16Ops_l125_14[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_4 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_4));
  assign when_Fp16Ops_l134_4 = ($signed(_zz_when_Fp16Ops_l132_4) <= $signed(8'h0));
  assign when_Fp16Ops_l82_4 = ((_zz_when_Fp16Ops_l82_18 && _zz_when_Fp16Ops_l82_17) || (_zz_when_Fp16Ops_l82_16 && _zz_when_Fp16Ops_l82_19));
  assign when_Fp16Ops_l84_4 = (_zz_when_Fp16Ops_l82_18 || _zz_when_Fp16Ops_l82_19);
  assign when_Fp16Ops_l86_4 = (_zz_when_Fp16Ops_l82_16 || _zz_when_Fp16Ops_l82_17);
  assign dequant_fp16_4 = _zz_dequant_fp16_4;
  assign _zz_when_Fp16Ops_l80_26 = accum_int_5[31];
  assign _zz_when_Fp16Ops_l400_15 = (_zz_when_Fp16Ops_l80_26 ? _zz__zz_when_Fp16Ops_l400_15 : accum_int_5);
  assign when_Fp16Ops_l380_5 = ($signed(accum_int_5) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l380_5) begin
      _zz_when_Fp16Ops_l80_25 = 16'h0;
    end else begin
      if(when_Fp16Ops_l406_5) begin
        _zz_when_Fp16Ops_l80_25 = {{_zz_when_Fp16Ops_l80_26,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l409_5) begin
          _zz_when_Fp16Ops_l80_25 = {_zz_when_Fp16Ops_l80_26,15'h0};
        end else begin
          _zz_when_Fp16Ops_l80_25 = {{_zz_when_Fp16Ops_l80_26,_zz_when_Fp16Ops_l406_35[4 : 0]},_zz_when_Fp16Ops_l80_27};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l331_40 = _zz_when_Fp16Ops_l400_15[31 : 16];
  assign _zz_when_Fp16Ops_l406_30 = (_zz_when_Fp16Ops_l331_40 == 16'h0);
  assign _zz_when_Fp16Ops_l331_41 = (_zz_when_Fp16Ops_l406_30 ? _zz_when_Fp16Ops_l400_15[15 : 0] : _zz_when_Fp16Ops_l331_40);
  assign _zz_when_Fp16Ops_l331_42 = _zz_when_Fp16Ops_l331_41[15 : 8];
  assign _zz_when_Fp16Ops_l331_43 = (_zz_when_Fp16Ops_l331_42 == 8'h0);
  assign _zz_when_Fp16Ops_l331_44 = (_zz_when_Fp16Ops_l331_43 ? _zz_when_Fp16Ops_l331_41[7 : 0] : _zz_when_Fp16Ops_l331_42);
  assign _zz_when_Fp16Ops_l331_45 = _zz_when_Fp16Ops_l331_44[7 : 4];
  assign _zz_when_Fp16Ops_l331_46 = (_zz_when_Fp16Ops_l331_45 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_47 = (_zz_when_Fp16Ops_l331_46 ? _zz_when_Fp16Ops_l331_44[3 : 0] : _zz_when_Fp16Ops_l331_45);
  assign when_Fp16Ops_l331_5 = _zz_when_Fp16Ops_l331_47[3];
  always @(*) begin
    if(when_Fp16Ops_l331_5) begin
      _zz_when_Fp16Ops_l406_31 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_5) begin
        _zz_when_Fp16Ops_l406_31 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_5) begin
          _zz_when_Fp16Ops_l406_31 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_5) begin
            _zz_when_Fp16Ops_l406_31 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l406_31 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_5 = _zz_when_Fp16Ops_l331_47[2];
  assign when_Fp16Ops_l335_5 = _zz_when_Fp16Ops_l331_47[1];
  assign when_Fp16Ops_l337_5 = _zz_when_Fp16Ops_l331_47[0];
  assign _zz_when_Fp16Ops_l406_32 = (_zz_when_Fp16Ops_l331_46 ? _zz__zz_when_Fp16Ops_l406_32 : _zz__zz_when_Fp16Ops_l406_32_2);
  assign _zz_when_Fp16Ops_l406_33 = (_zz_when_Fp16Ops_l331_43 ? _zz__zz_when_Fp16Ops_l406_33 : _zz__zz_when_Fp16Ops_l406_33_2);
  assign _zz_when_Fp16Ops_l406_34 = (_zz_when_Fp16Ops_l406_30 ? _zz__zz_when_Fp16Ops_l406_34 : _zz__zz_when_Fp16Ops_l406_34_2);
  assign _zz_when_Fp16Ops_l400_16 = (_zz_when_Fp16Ops_l400_15 <<< _zz_when_Fp16Ops_l406_34);
  assign _zz_when_Fp16Ops_l400_17 = (_zz__zz_when_Fp16Ops_l400_17 + _zz__zz_when_Fp16Ops_l400_17_2);
  assign when_Fp16Ops_l400_5 = _zz_when_Fp16Ops_l400_17[10];
  assign _zz_when_Fp16Ops_l406_35 = (_zz__zz_when_Fp16Ops_l406_35 + _zz__zz_when_Fp16Ops_l406_35_2);
  always @(*) begin
    if(when_Fp16Ops_l400_5) begin
      _zz_when_Fp16Ops_l80_27 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l80_27 = _zz_when_Fp16Ops_l400_17[9 : 0];
    end
  end

  assign when_Fp16Ops_l406_5 = (7'h1f <= _zz_when_Fp16Ops_l406_35);
  assign when_Fp16Ops_l409_5 = (_zz_when_Fp16Ops_l406_35 == 7'h0);
  assign _zz_when_Fp16Ops_l80_28 = (((_zz_when_Fp16Ops_l80_25[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_25[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_25[15],15'h0} : _zz_when_Fp16Ops_l80_25);
  assign _zz_when_Fp16Ops_l80_29 = (((scale_regs_5[14 : 10] == 5'h0) && (scale_regs_5[9 : 0] != 10'h0)) ? {scale_regs_5[15],15'h0} : scale_regs_5);
  assign _zz_dequant_fp16_5_1 = (_zz_when_Fp16Ops_l80_28[15] ^ _zz_when_Fp16Ops_l80_29[15]);
  assign _zz_when_Fp16Ops_l82_20 = (_zz_when_Fp16Ops_l80_28[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_21 = (_zz_when_Fp16Ops_l80_29[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_22 = ((_zz_when_Fp16Ops_l80_28[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_28[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_23 = ((_zz_when_Fp16Ops_l80_29[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_29[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_5 = (((_zz_when_Fp16Ops_l80_28[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_28[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_29[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_29[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_5) begin
      _zz_dequant_fp16_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_5) begin
        _zz_dequant_fp16_5 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_5) begin
          _zz_dequant_fp16_5 = {{_zz_dequant_fp16_5_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_5) begin
            _zz_dequant_fp16_5 = {_zz_dequant_fp16_5_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_5) begin
              _zz_dequant_fp16_5 = {{_zz_dequant_fp16_5_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_5) begin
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

  assign _zz_when_Fp16Ops_l112_5 = ({1'b1,_zz_when_Fp16Ops_l80_28[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_29[9 : 0]});
  assign when_Fp16Ops_l112_5 = _zz_when_Fp16Ops_l112_5[21];
  always @(*) begin
    if(when_Fp16Ops_l112_5) begin
      _zz_when_Fp16Ops_l125_15 = _zz_when_Fp16Ops_l112_5[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l125_15 = _zz_when_Fp16Ops_l112_5[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l112_5) begin
      _zz_when_Fp16Ops_l125_16 = _zz_when_Fp16Ops_l112_5[10];
    end else begin
      _zz_when_Fp16Ops_l125_16 = _zz_when_Fp16Ops_l112_5[9];
    end
  end

  assign _zz_when_Fp16Ops_l125_17 = (_zz__zz_when_Fp16Ops_l125_17 + _zz__zz_when_Fp16Ops_l125_17_1);
  assign when_Fp16Ops_l125_5 = _zz_when_Fp16Ops_l125_17[10];
  assign _zz_when_Fp16Ops_l132_5 = ($signed(_zz__zz_when_Fp16Ops_l132_5_1) + $signed(_zz__zz_when_Fp16Ops_l132_5_13));
  always @(*) begin
    if(when_Fp16Ops_l125_5) begin
      _zz_dequant_fp16_5_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_5_2 = _zz_when_Fp16Ops_l125_17[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_5 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_5));
  assign when_Fp16Ops_l134_5 = ($signed(_zz_when_Fp16Ops_l132_5) <= $signed(8'h0));
  assign when_Fp16Ops_l82_5 = ((_zz_when_Fp16Ops_l82_22 && _zz_when_Fp16Ops_l82_21) || (_zz_when_Fp16Ops_l82_20 && _zz_when_Fp16Ops_l82_23));
  assign when_Fp16Ops_l84_5 = (_zz_when_Fp16Ops_l82_22 || _zz_when_Fp16Ops_l82_23);
  assign when_Fp16Ops_l86_5 = (_zz_when_Fp16Ops_l82_20 || _zz_when_Fp16Ops_l82_21);
  assign dequant_fp16_5 = _zz_dequant_fp16_5;
  assign _zz_when_Fp16Ops_l80_31 = accum_int_6[31];
  assign _zz_when_Fp16Ops_l400_18 = (_zz_when_Fp16Ops_l80_31 ? _zz__zz_when_Fp16Ops_l400_18 : accum_int_6);
  assign when_Fp16Ops_l380_6 = ($signed(accum_int_6) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l380_6) begin
      _zz_when_Fp16Ops_l80_30 = 16'h0;
    end else begin
      if(when_Fp16Ops_l406_6) begin
        _zz_when_Fp16Ops_l80_30 = {{_zz_when_Fp16Ops_l80_31,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l409_6) begin
          _zz_when_Fp16Ops_l80_30 = {_zz_when_Fp16Ops_l80_31,15'h0};
        end else begin
          _zz_when_Fp16Ops_l80_30 = {{_zz_when_Fp16Ops_l80_31,_zz_when_Fp16Ops_l406_41[4 : 0]},_zz_when_Fp16Ops_l80_32};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l331_48 = _zz_when_Fp16Ops_l400_18[31 : 16];
  assign _zz_when_Fp16Ops_l406_36 = (_zz_when_Fp16Ops_l331_48 == 16'h0);
  assign _zz_when_Fp16Ops_l331_49 = (_zz_when_Fp16Ops_l406_36 ? _zz_when_Fp16Ops_l400_18[15 : 0] : _zz_when_Fp16Ops_l331_48);
  assign _zz_when_Fp16Ops_l331_50 = _zz_when_Fp16Ops_l331_49[15 : 8];
  assign _zz_when_Fp16Ops_l331_51 = (_zz_when_Fp16Ops_l331_50 == 8'h0);
  assign _zz_when_Fp16Ops_l331_52 = (_zz_when_Fp16Ops_l331_51 ? _zz_when_Fp16Ops_l331_49[7 : 0] : _zz_when_Fp16Ops_l331_50);
  assign _zz_when_Fp16Ops_l331_53 = _zz_when_Fp16Ops_l331_52[7 : 4];
  assign _zz_when_Fp16Ops_l331_54 = (_zz_when_Fp16Ops_l331_53 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_55 = (_zz_when_Fp16Ops_l331_54 ? _zz_when_Fp16Ops_l331_52[3 : 0] : _zz_when_Fp16Ops_l331_53);
  assign when_Fp16Ops_l331_6 = _zz_when_Fp16Ops_l331_55[3];
  always @(*) begin
    if(when_Fp16Ops_l331_6) begin
      _zz_when_Fp16Ops_l406_37 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_6) begin
        _zz_when_Fp16Ops_l406_37 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_6) begin
          _zz_when_Fp16Ops_l406_37 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_6) begin
            _zz_when_Fp16Ops_l406_37 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l406_37 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_6 = _zz_when_Fp16Ops_l331_55[2];
  assign when_Fp16Ops_l335_6 = _zz_when_Fp16Ops_l331_55[1];
  assign when_Fp16Ops_l337_6 = _zz_when_Fp16Ops_l331_55[0];
  assign _zz_when_Fp16Ops_l406_38 = (_zz_when_Fp16Ops_l331_54 ? _zz__zz_when_Fp16Ops_l406_38 : _zz__zz_when_Fp16Ops_l406_38_2);
  assign _zz_when_Fp16Ops_l406_39 = (_zz_when_Fp16Ops_l331_51 ? _zz__zz_when_Fp16Ops_l406_39 : _zz__zz_when_Fp16Ops_l406_39_2);
  assign _zz_when_Fp16Ops_l406_40 = (_zz_when_Fp16Ops_l406_36 ? _zz__zz_when_Fp16Ops_l406_40 : _zz__zz_when_Fp16Ops_l406_40_2);
  assign _zz_when_Fp16Ops_l400_19 = (_zz_when_Fp16Ops_l400_18 <<< _zz_when_Fp16Ops_l406_40);
  assign _zz_when_Fp16Ops_l400_20 = (_zz__zz_when_Fp16Ops_l400_20 + _zz__zz_when_Fp16Ops_l400_20_2);
  assign when_Fp16Ops_l400_6 = _zz_when_Fp16Ops_l400_20[10];
  assign _zz_when_Fp16Ops_l406_41 = (_zz__zz_when_Fp16Ops_l406_41 + _zz__zz_when_Fp16Ops_l406_41_2);
  always @(*) begin
    if(when_Fp16Ops_l400_6) begin
      _zz_when_Fp16Ops_l80_32 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l80_32 = _zz_when_Fp16Ops_l400_20[9 : 0];
    end
  end

  assign when_Fp16Ops_l406_6 = (7'h1f <= _zz_when_Fp16Ops_l406_41);
  assign when_Fp16Ops_l409_6 = (_zz_when_Fp16Ops_l406_41 == 7'h0);
  assign _zz_when_Fp16Ops_l80_33 = (((_zz_when_Fp16Ops_l80_30[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_30[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_30[15],15'h0} : _zz_when_Fp16Ops_l80_30);
  assign _zz_when_Fp16Ops_l80_34 = (((scale_regs_6[14 : 10] == 5'h0) && (scale_regs_6[9 : 0] != 10'h0)) ? {scale_regs_6[15],15'h0} : scale_regs_6);
  assign _zz_dequant_fp16_6_1 = (_zz_when_Fp16Ops_l80_33[15] ^ _zz_when_Fp16Ops_l80_34[15]);
  assign _zz_when_Fp16Ops_l82_24 = (_zz_when_Fp16Ops_l80_33[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_25 = (_zz_when_Fp16Ops_l80_34[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_26 = ((_zz_when_Fp16Ops_l80_33[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_33[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_27 = ((_zz_when_Fp16Ops_l80_34[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_34[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_6 = (((_zz_when_Fp16Ops_l80_33[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_33[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_34[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_34[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_6) begin
      _zz_dequant_fp16_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_6) begin
        _zz_dequant_fp16_6 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_6) begin
          _zz_dequant_fp16_6 = {{_zz_dequant_fp16_6_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_6) begin
            _zz_dequant_fp16_6 = {_zz_dequant_fp16_6_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_6) begin
              _zz_dequant_fp16_6 = {{_zz_dequant_fp16_6_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_6) begin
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

  assign _zz_when_Fp16Ops_l112_6 = ({1'b1,_zz_when_Fp16Ops_l80_33[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_34[9 : 0]});
  assign when_Fp16Ops_l112_6 = _zz_when_Fp16Ops_l112_6[21];
  always @(*) begin
    if(when_Fp16Ops_l112_6) begin
      _zz_when_Fp16Ops_l125_18 = _zz_when_Fp16Ops_l112_6[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l125_18 = _zz_when_Fp16Ops_l112_6[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l112_6) begin
      _zz_when_Fp16Ops_l125_19 = _zz_when_Fp16Ops_l112_6[10];
    end else begin
      _zz_when_Fp16Ops_l125_19 = _zz_when_Fp16Ops_l112_6[9];
    end
  end

  assign _zz_when_Fp16Ops_l125_20 = (_zz__zz_when_Fp16Ops_l125_20 + _zz__zz_when_Fp16Ops_l125_20_1);
  assign when_Fp16Ops_l125_6 = _zz_when_Fp16Ops_l125_20[10];
  assign _zz_when_Fp16Ops_l132_6 = ($signed(_zz__zz_when_Fp16Ops_l132_6_1) + $signed(_zz__zz_when_Fp16Ops_l132_6_13));
  always @(*) begin
    if(when_Fp16Ops_l125_6) begin
      _zz_dequant_fp16_6_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_6_2 = _zz_when_Fp16Ops_l125_20[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_6 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_6));
  assign when_Fp16Ops_l134_6 = ($signed(_zz_when_Fp16Ops_l132_6) <= $signed(8'h0));
  assign when_Fp16Ops_l82_6 = ((_zz_when_Fp16Ops_l82_26 && _zz_when_Fp16Ops_l82_25) || (_zz_when_Fp16Ops_l82_24 && _zz_when_Fp16Ops_l82_27));
  assign when_Fp16Ops_l84_6 = (_zz_when_Fp16Ops_l82_26 || _zz_when_Fp16Ops_l82_27);
  assign when_Fp16Ops_l86_6 = (_zz_when_Fp16Ops_l82_24 || _zz_when_Fp16Ops_l82_25);
  assign dequant_fp16_6 = _zz_dequant_fp16_6;
  assign _zz_when_Fp16Ops_l80_36 = accum_int_7[31];
  assign _zz_when_Fp16Ops_l400_21 = (_zz_when_Fp16Ops_l80_36 ? _zz__zz_when_Fp16Ops_l400_21 : accum_int_7);
  assign when_Fp16Ops_l380_7 = ($signed(accum_int_7) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l380_7) begin
      _zz_when_Fp16Ops_l80_35 = 16'h0;
    end else begin
      if(when_Fp16Ops_l406_7) begin
        _zz_when_Fp16Ops_l80_35 = {{_zz_when_Fp16Ops_l80_36,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l409_7) begin
          _zz_when_Fp16Ops_l80_35 = {_zz_when_Fp16Ops_l80_36,15'h0};
        end else begin
          _zz_when_Fp16Ops_l80_35 = {{_zz_when_Fp16Ops_l80_36,_zz_when_Fp16Ops_l406_47[4 : 0]},_zz_when_Fp16Ops_l80_37};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l331_56 = _zz_when_Fp16Ops_l400_21[31 : 16];
  assign _zz_when_Fp16Ops_l406_42 = (_zz_when_Fp16Ops_l331_56 == 16'h0);
  assign _zz_when_Fp16Ops_l331_57 = (_zz_when_Fp16Ops_l406_42 ? _zz_when_Fp16Ops_l400_21[15 : 0] : _zz_when_Fp16Ops_l331_56);
  assign _zz_when_Fp16Ops_l331_58 = _zz_when_Fp16Ops_l331_57[15 : 8];
  assign _zz_when_Fp16Ops_l331_59 = (_zz_when_Fp16Ops_l331_58 == 8'h0);
  assign _zz_when_Fp16Ops_l331_60 = (_zz_when_Fp16Ops_l331_59 ? _zz_when_Fp16Ops_l331_57[7 : 0] : _zz_when_Fp16Ops_l331_58);
  assign _zz_when_Fp16Ops_l331_61 = _zz_when_Fp16Ops_l331_60[7 : 4];
  assign _zz_when_Fp16Ops_l331_62 = (_zz_when_Fp16Ops_l331_61 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_63 = (_zz_when_Fp16Ops_l331_62 ? _zz_when_Fp16Ops_l331_60[3 : 0] : _zz_when_Fp16Ops_l331_61);
  assign when_Fp16Ops_l331_7 = _zz_when_Fp16Ops_l331_63[3];
  always @(*) begin
    if(when_Fp16Ops_l331_7) begin
      _zz_when_Fp16Ops_l406_43 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_7) begin
        _zz_when_Fp16Ops_l406_43 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_7) begin
          _zz_when_Fp16Ops_l406_43 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_7) begin
            _zz_when_Fp16Ops_l406_43 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l406_43 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_7 = _zz_when_Fp16Ops_l331_63[2];
  assign when_Fp16Ops_l335_7 = _zz_when_Fp16Ops_l331_63[1];
  assign when_Fp16Ops_l337_7 = _zz_when_Fp16Ops_l331_63[0];
  assign _zz_when_Fp16Ops_l406_44 = (_zz_when_Fp16Ops_l331_62 ? _zz__zz_when_Fp16Ops_l406_44 : _zz__zz_when_Fp16Ops_l406_44_2);
  assign _zz_when_Fp16Ops_l406_45 = (_zz_when_Fp16Ops_l331_59 ? _zz__zz_when_Fp16Ops_l406_45 : _zz__zz_when_Fp16Ops_l406_45_2);
  assign _zz_when_Fp16Ops_l406_46 = (_zz_when_Fp16Ops_l406_42 ? _zz__zz_when_Fp16Ops_l406_46 : _zz__zz_when_Fp16Ops_l406_46_2);
  assign _zz_when_Fp16Ops_l400_22 = (_zz_when_Fp16Ops_l400_21 <<< _zz_when_Fp16Ops_l406_46);
  assign _zz_when_Fp16Ops_l400_23 = (_zz__zz_when_Fp16Ops_l400_23 + _zz__zz_when_Fp16Ops_l400_23_2);
  assign when_Fp16Ops_l400_7 = _zz_when_Fp16Ops_l400_23[10];
  assign _zz_when_Fp16Ops_l406_47 = (_zz__zz_when_Fp16Ops_l406_47 + _zz__zz_when_Fp16Ops_l406_47_2);
  always @(*) begin
    if(when_Fp16Ops_l400_7) begin
      _zz_when_Fp16Ops_l80_37 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l80_37 = _zz_when_Fp16Ops_l400_23[9 : 0];
    end
  end

  assign when_Fp16Ops_l406_7 = (7'h1f <= _zz_when_Fp16Ops_l406_47);
  assign when_Fp16Ops_l409_7 = (_zz_when_Fp16Ops_l406_47 == 7'h0);
  assign _zz_when_Fp16Ops_l80_38 = (((_zz_when_Fp16Ops_l80_35[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_35[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_35[15],15'h0} : _zz_when_Fp16Ops_l80_35);
  assign _zz_when_Fp16Ops_l80_39 = (((scale_regs_7[14 : 10] == 5'h0) && (scale_regs_7[9 : 0] != 10'h0)) ? {scale_regs_7[15],15'h0} : scale_regs_7);
  assign _zz_dequant_fp16_7_1 = (_zz_when_Fp16Ops_l80_38[15] ^ _zz_when_Fp16Ops_l80_39[15]);
  assign _zz_when_Fp16Ops_l82_28 = (_zz_when_Fp16Ops_l80_38[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_29 = (_zz_when_Fp16Ops_l80_39[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_30 = ((_zz_when_Fp16Ops_l80_38[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_38[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_31 = ((_zz_when_Fp16Ops_l80_39[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_39[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_7 = (((_zz_when_Fp16Ops_l80_38[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_38[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_39[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_39[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_7) begin
      _zz_dequant_fp16_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_7) begin
        _zz_dequant_fp16_7 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_7) begin
          _zz_dequant_fp16_7 = {{_zz_dequant_fp16_7_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_7) begin
            _zz_dequant_fp16_7 = {_zz_dequant_fp16_7_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_7) begin
              _zz_dequant_fp16_7 = {{_zz_dequant_fp16_7_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_7) begin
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

  assign _zz_when_Fp16Ops_l112_7 = ({1'b1,_zz_when_Fp16Ops_l80_38[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_39[9 : 0]});
  assign when_Fp16Ops_l112_7 = _zz_when_Fp16Ops_l112_7[21];
  always @(*) begin
    if(when_Fp16Ops_l112_7) begin
      _zz_when_Fp16Ops_l125_21 = _zz_when_Fp16Ops_l112_7[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l125_21 = _zz_when_Fp16Ops_l112_7[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l112_7) begin
      _zz_when_Fp16Ops_l125_22 = _zz_when_Fp16Ops_l112_7[10];
    end else begin
      _zz_when_Fp16Ops_l125_22 = _zz_when_Fp16Ops_l112_7[9];
    end
  end

  assign _zz_when_Fp16Ops_l125_23 = (_zz__zz_when_Fp16Ops_l125_23 + _zz__zz_when_Fp16Ops_l125_23_1);
  assign when_Fp16Ops_l125_7 = _zz_when_Fp16Ops_l125_23[10];
  assign _zz_when_Fp16Ops_l132_7 = ($signed(_zz__zz_when_Fp16Ops_l132_7_1) + $signed(_zz__zz_when_Fp16Ops_l132_7_13));
  always @(*) begin
    if(when_Fp16Ops_l125_7) begin
      _zz_dequant_fp16_7_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_7_2 = _zz_when_Fp16Ops_l125_23[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_7 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_7));
  assign when_Fp16Ops_l134_7 = ($signed(_zz_when_Fp16Ops_l132_7) <= $signed(8'h0));
  assign when_Fp16Ops_l82_7 = ((_zz_when_Fp16Ops_l82_30 && _zz_when_Fp16Ops_l82_29) || (_zz_when_Fp16Ops_l82_28 && _zz_when_Fp16Ops_l82_31));
  assign when_Fp16Ops_l84_7 = (_zz_when_Fp16Ops_l82_30 || _zz_when_Fp16Ops_l82_31);
  assign when_Fp16Ops_l86_7 = (_zz_when_Fp16Ops_l82_28 || _zz_when_Fp16Ops_l82_29);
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
  assign _zz_when_Fp16Ops_l80_40 = (activeBuf ? _zz__zz_when_Fp16Ops_l80_40 : _zz__zz_when_Fp16Ops_l80_40_1);
  assign _zz_when_Fp16Ops_l80_41 = (((_zz_when_Fp16Ops_l80_40[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_40[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_40[15],15'h0} : _zz_when_Fp16Ops_l80_40);
  assign _zz_when_Fp16Ops_l80_42 = (((act_fp16[14 : 10] == 5'h0) && (act_fp16[9 : 0] != 10'h0)) ? {act_fp16[15],15'h0} : act_fp16);
  assign _zz_when_Fp16Ops_l473_1 = (_zz_when_Fp16Ops_l80_41[15] ^ _zz_when_Fp16Ops_l80_42[15]);
  assign _zz_when_Fp16Ops_l82_32 = (_zz_when_Fp16Ops_l80_41[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_33 = (_zz_when_Fp16Ops_l80_42[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_34 = ((_zz_when_Fp16Ops_l80_41[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_41[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_35 = ((_zz_when_Fp16Ops_l80_42[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_42[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_8 = (((_zz_when_Fp16Ops_l80_41[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_41[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_42[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_42[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_8) begin
      _zz_when_Fp16Ops_l473 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_8) begin
        _zz_when_Fp16Ops_l473 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_8) begin
          _zz_when_Fp16Ops_l473 = {{_zz_when_Fp16Ops_l473_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_8) begin
            _zz_when_Fp16Ops_l473 = {_zz_when_Fp16Ops_l473_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_8) begin
              _zz_when_Fp16Ops_l473 = {{_zz_when_Fp16Ops_l473_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_8) begin
                _zz_when_Fp16Ops_l473 = {_zz_when_Fp16Ops_l473_1,15'h0};
              end else begin
                _zz_when_Fp16Ops_l473 = {{_zz_when_Fp16Ops_l473_1,_zz__zz_when_Fp16Ops_l473},_zz_when_Fp16Ops_l473_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l112_8 = ({1'b1,_zz_when_Fp16Ops_l80_41[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_42[9 : 0]});
  assign when_Fp16Ops_l112_8 = _zz_when_Fp16Ops_l112_8[21];
  always @(*) begin
    if(when_Fp16Ops_l112_8) begin
      _zz_when_Fp16Ops_l125_24 = _zz_when_Fp16Ops_l112_8[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l125_24 = _zz_when_Fp16Ops_l112_8[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l112_8) begin
      _zz_when_Fp16Ops_l125_25 = _zz_when_Fp16Ops_l112_8[10];
    end else begin
      _zz_when_Fp16Ops_l125_25 = _zz_when_Fp16Ops_l112_8[9];
    end
  end

  assign _zz_when_Fp16Ops_l125_26 = (_zz__zz_when_Fp16Ops_l125_26 + _zz__zz_when_Fp16Ops_l125_26_1);
  assign when_Fp16Ops_l125_8 = _zz_when_Fp16Ops_l125_26[10];
  assign _zz_when_Fp16Ops_l132_8 = ($signed(_zz__zz_when_Fp16Ops_l132_8_1) + $signed(_zz__zz_when_Fp16Ops_l132_8_13));
  always @(*) begin
    if(when_Fp16Ops_l125_8) begin
      _zz_when_Fp16Ops_l473_2 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l473_2 = _zz_when_Fp16Ops_l125_26[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_8 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_8));
  assign when_Fp16Ops_l134_8 = ($signed(_zz_when_Fp16Ops_l132_8) <= $signed(8'h0));
  assign when_Fp16Ops_l82_8 = ((_zz_when_Fp16Ops_l82_34 && _zz_when_Fp16Ops_l82_33) || (_zz_when_Fp16Ops_l82_32 && _zz_when_Fp16Ops_l82_35));
  assign when_Fp16Ops_l84_8 = (_zz_when_Fp16Ops_l82_34 || _zz_when_Fp16Ops_l82_35);
  assign when_Fp16Ops_l86_8 = (_zz_when_Fp16Ops_l82_32 || _zz_when_Fp16Ops_l82_33);
  assign _zz_when_Fp16Ops_l473_3 = (((_zz_when_Fp16Ops_l473[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l473[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l473[15],15'h0} : _zz_when_Fp16Ops_l473);
  assign _zz_when_Fp16Ops_l473_4 = _zz_when_Fp16Ops_l473_3[14 : 10];
  assign when_Fp16Ops_l473 = (_zz_when_Fp16Ops_l473_4 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473) begin
      _zz_when_Fp16Ops_l534_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475) begin
        _zz_when_Fp16Ops_l534_1 = 8'hff;
      end else begin
        _zz_when_Fp16Ops_l534_1 = (_zz__zz_when_Fp16Ops_l534_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475 = (_zz_when_Fp16Ops_l473_4 == 5'h1f);
  assign _zz_when_Fp16Ops_l534 = {{_zz_when_Fp16Ops_l473_3[15],_zz_when_Fp16Ops_l534_1},{_zz_when_Fp16Ops_l473_3[9 : 0],13'h0}};
  assign _zz_when_Fp16Ops_l521 = accum_fp_0[31];
  assign _zz_when_Fp16Ops_l521_1 = _zz_when_Fp16Ops_l534[31];
  assign _zz_when_Fp16Ops_l560 = accum_fp_0[30 : 23];
  assign _zz_when_Fp16Ops_l560_1 = _zz_when_Fp16Ops_l534[30 : 23];
  assign when_Fp16Ops_l532 = (accum_fp_0[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534 = (_zz_when_Fp16Ops_l534[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526 = ((accum_fp_0[30 : 23] == 8'hff) && (accum_fp_0[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528 = ((_zz_when_Fp16Ops_l534[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517 = (((accum_fp_0[30 : 23] == 8'hff) && (accum_fp_0[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l534[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517) begin
      _zz_accum_fp_0 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520) begin
        if(when_Fp16Ops_l521) begin
          _zz_accum_fp_0 = 32'h7fc00000;
        end else begin
          _zz_accum_fp_0 = accum_fp_0;
        end
      end else begin
        if(when_Fp16Ops_l526) begin
          _zz_accum_fp_0 = accum_fp_0;
        end else begin
          if(when_Fp16Ops_l528) begin
            _zz_accum_fp_0 = _zz_when_Fp16Ops_l534;
          end else begin
            if(when_Fp16Ops_l530) begin
              _zz_accum_fp_0 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532) begin
                _zz_accum_fp_0 = _zz_when_Fp16Ops_l534;
              end else begin
                if(when_Fp16Ops_l534) begin
                  _zz_accum_fp_0 = accum_fp_0;
                end else begin
                  if(when_Fp16Ops_l579) begin
                    _zz_accum_fp_0 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632) begin
                      _zz_accum_fp_0 = {{_zz_when_Fp16Ops_l571_3,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634) begin
                        _zz_accum_fp_0 = {_zz_when_Fp16Ops_l571_3,31'h0};
                      end else begin
                        _zz_accum_fp_0 = {{_zz_when_Fp16Ops_l571_3,_zz__zz_accum_fp_0},_zz_accum_fp_0_1};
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

  assign when_Fp16Ops_l521 = (_zz_when_Fp16Ops_l521 != _zz_when_Fp16Ops_l521_1);
  assign _zz_when_Fp16Ops_l571 = {1'b1,accum_fp_0[22 : 0]};
  assign _zz_when_Fp16Ops_l571_1 = {1'b1,_zz_when_Fp16Ops_l534[22 : 0]};
  assign _zz_when_Fp16Ops_l571_2 = ((_zz_when_Fp16Ops_l560 < _zz_when_Fp16Ops_l560_1) || ((_zz_when_Fp16Ops_l560_1 == _zz_when_Fp16Ops_l560) && (_zz_when_Fp16Ops_l571 < _zz_when_Fp16Ops_l571_1)));
  assign _zz_when_Fp16Ops_l571_3 = (_zz_when_Fp16Ops_l571_2 ? _zz_when_Fp16Ops_l521_1 : _zz_when_Fp16Ops_l521);
  assign _zz_when_Fp16Ops_l560_2 = (_zz_when_Fp16Ops_l571_2 ? _zz_when_Fp16Ops_l560_1 : _zz_when_Fp16Ops_l560);
  assign _zz_when_Fp16Ops_l560_3 = (_zz_when_Fp16Ops_l560_2 - (_zz_when_Fp16Ops_l571_2 ? _zz_when_Fp16Ops_l560 : _zz_when_Fp16Ops_l560_1));
  assign _zz_when_Fp16Ops_l579 = {(_zz_when_Fp16Ops_l571_2 ? _zz_when_Fp16Ops_l571_1 : _zz_when_Fp16Ops_l571),2'b00};
  assign when_Fp16Ops_l560 = (8'h1a <= _zz_when_Fp16Ops_l560_3);
  always @(*) begin
    if(when_Fp16Ops_l560) begin
      _zz_when_Fp16Ops_l579_1 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_1 = ({(_zz_when_Fp16Ops_l571_2 ? _zz_when_Fp16Ops_l571 : _zz_when_Fp16Ops_l571_1),2'b00} >>> _zz_when_Fp16Ops_l560_3);
    end
  end

  assign when_Fp16Ops_l571 = (_zz_when_Fp16Ops_l571_3 != (_zz_when_Fp16Ops_l571_2 ? _zz_when_Fp16Ops_l521 : _zz_when_Fp16Ops_l521_1));
  always @(*) begin
    if(when_Fp16Ops_l571) begin
      _zz_when_Fp16Ops_l579_2 = (_zz__zz_when_Fp16Ops_l579_2 - _zz__zz_when_Fp16Ops_l579_2_1);
    end else begin
      _zz_when_Fp16Ops_l579_2 = (_zz__zz_when_Fp16Ops_l579_2_2 + _zz__zz_when_Fp16Ops_l579_2_3);
    end
  end

  assign when_Fp16Ops_l579 = (_zz_when_Fp16Ops_l579_2 == 27'h0);
  assign _zz_when_Fp16Ops_l609 = {21'd0, _zz_when_Fp16Ops_l579_2};
  assign _zz_when_Fp16Ops_l609_1 = _zz_when_Fp16Ops_l609[47 : 16];
  assign _zz_when_Fp16Ops_l609_2 = _zz_when_Fp16Ops_l609_1[31 : 16];
  assign _zz_when_Fp16Ops_l609_3 = (_zz_when_Fp16Ops_l609_2 == 16'h0);
  assign _zz_when_Fp16Ops_l331_64 = (_zz_when_Fp16Ops_l609_3 ? _zz_when_Fp16Ops_l609_1[15 : 0] : _zz_when_Fp16Ops_l609_2);
  assign _zz_when_Fp16Ops_l331_65 = _zz_when_Fp16Ops_l331_64[15 : 8];
  assign _zz_when_Fp16Ops_l331_66 = (_zz_when_Fp16Ops_l331_65 == 8'h0);
  assign _zz_when_Fp16Ops_l331_67 = (_zz_when_Fp16Ops_l331_66 ? _zz_when_Fp16Ops_l331_64[7 : 0] : _zz_when_Fp16Ops_l331_65);
  assign _zz_when_Fp16Ops_l331_68 = _zz_when_Fp16Ops_l331_67[7 : 4];
  assign _zz_when_Fp16Ops_l331_69 = (_zz_when_Fp16Ops_l331_68 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_70 = (_zz_when_Fp16Ops_l331_69 ? _zz_when_Fp16Ops_l331_67[3 : 0] : _zz_when_Fp16Ops_l331_68);
  assign when_Fp16Ops_l331_8 = _zz_when_Fp16Ops_l331_70[3];
  always @(*) begin
    if(when_Fp16Ops_l331_8) begin
      _zz_when_Fp16Ops_l609_4 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_8) begin
        _zz_when_Fp16Ops_l609_4 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_8) begin
          _zz_when_Fp16Ops_l609_4 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_8) begin
            _zz_when_Fp16Ops_l609_4 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_4 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_8 = _zz_when_Fp16Ops_l331_70[2];
  assign when_Fp16Ops_l335_8 = _zz_when_Fp16Ops_l331_70[1];
  assign when_Fp16Ops_l337_8 = _zz_when_Fp16Ops_l331_70[0];
  assign _zz_when_Fp16Ops_l609_5 = (_zz_when_Fp16Ops_l331_69 ? _zz__zz_when_Fp16Ops_l609_5 : _zz__zz_when_Fp16Ops_l609_5_2);
  assign _zz_when_Fp16Ops_l609_6 = (_zz_when_Fp16Ops_l331_66 ? _zz__zz_when_Fp16Ops_l609_6 : _zz__zz_when_Fp16Ops_l609_6_2);
  assign _zz_when_Fp16Ops_l331_71 = _zz_when_Fp16Ops_l609[15 : 0];
  assign _zz_when_Fp16Ops_l331_72 = _zz_when_Fp16Ops_l331_71[15 : 8];
  assign _zz_when_Fp16Ops_l609_7 = (_zz_when_Fp16Ops_l331_72 == 8'h0);
  assign _zz_when_Fp16Ops_l331_73 = (_zz_when_Fp16Ops_l609_7 ? _zz_when_Fp16Ops_l331_71[7 : 0] : _zz_when_Fp16Ops_l331_72);
  assign _zz_when_Fp16Ops_l331_74 = _zz_when_Fp16Ops_l331_73[7 : 4];
  assign _zz_when_Fp16Ops_l331_75 = (_zz_when_Fp16Ops_l331_74 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_76 = (_zz_when_Fp16Ops_l331_75 ? _zz_when_Fp16Ops_l331_73[3 : 0] : _zz_when_Fp16Ops_l331_74);
  assign when_Fp16Ops_l331_9 = _zz_when_Fp16Ops_l331_76[3];
  always @(*) begin
    if(when_Fp16Ops_l331_9) begin
      _zz_when_Fp16Ops_l609_8 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_9) begin
        _zz_when_Fp16Ops_l609_8 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_9) begin
          _zz_when_Fp16Ops_l609_8 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_9) begin
            _zz_when_Fp16Ops_l609_8 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_8 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_9 = _zz_when_Fp16Ops_l331_76[2];
  assign when_Fp16Ops_l335_9 = _zz_when_Fp16Ops_l331_76[1];
  assign when_Fp16Ops_l337_9 = _zz_when_Fp16Ops_l331_76[0];
  assign _zz_when_Fp16Ops_l609_9 = (_zz_when_Fp16Ops_l331_75 ? _zz__zz_when_Fp16Ops_l609_9 : _zz__zz_when_Fp16Ops_l609_9_2);
  assign _zz_when_Fp16Ops_l609_10 = (6'h2f - ((_zz_when_Fp16Ops_l609_1 == 32'h0) ? _zz__zz_when_Fp16Ops_l609_10 : (_zz_when_Fp16Ops_l609_3 ? _zz__zz_when_Fp16Ops_l609_10_6 : _zz__zz_when_Fp16Ops_l609_10_8)));
  assign when_Fp16Ops_l609 = (6'h19 < _zz_when_Fp16Ops_l609_10);
  always @(*) begin
    if(when_Fp16Ops_l609) begin
      _zz_when_Fp16Ops_l626 = (_zz_when_Fp16Ops_l579_2 >>> _zz__zz_when_Fp16Ops_l626);
    end else begin
      if(when_Fp16Ops_l611) begin
        _zz_when_Fp16Ops_l626 = (_zz_when_Fp16Ops_l579_2 <<< _zz__zz_when_Fp16Ops_l626_2);
      end else begin
        _zz_when_Fp16Ops_l626 = _zz_when_Fp16Ops_l579_2;
      end
    end
  end

  assign when_Fp16Ops_l611 = (_zz_when_Fp16Ops_l609_10 < 6'h19);
  assign _zz_when_Fp16Ops_l626_1 = (_zz__zz_when_Fp16Ops_l626_1_1 + _zz__zz_when_Fp16Ops_l626_1_3);
  assign when_Fp16Ops_l626 = _zz_when_Fp16Ops_l626_1[23];
  assign _zz_when_Fp16Ops_l632 = ($signed(_zz__zz_when_Fp16Ops_l632) + $signed(_zz__zz_when_Fp16Ops_l632_6));
  always @(*) begin
    if(when_Fp16Ops_l626) begin
      _zz_accum_fp_0_1 = 23'h0;
    end else begin
      _zz_accum_fp_0_1 = _zz_when_Fp16Ops_l626_1[22 : 0];
    end
  end

  assign when_Fp16Ops_l632 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632));
  assign when_Fp16Ops_l634 = ($signed(_zz_when_Fp16Ops_l632) <= $signed(10'h0));
  assign when_Fp16Ops_l520 = (when_Fp16Ops_l526 && when_Fp16Ops_l528);
  assign when_Fp16Ops_l530 = (when_Fp16Ops_l532 && when_Fp16Ops_l534);
  assign when_MacArrayV2_l264_1 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l80_43 = (activeBuf ? _zz__zz_when_Fp16Ops_l80_43 : _zz__zz_when_Fp16Ops_l80_43_1);
  assign _zz_when_Fp16Ops_l80_44 = (((_zz_when_Fp16Ops_l80_43[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_43[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_43[15],15'h0} : _zz_when_Fp16Ops_l80_43);
  assign _zz_when_Fp16Ops_l80_45 = (((act_fp16[14 : 10] == 5'h0) && (act_fp16[9 : 0] != 10'h0)) ? {act_fp16[15],15'h0} : act_fp16);
  assign _zz_when_Fp16Ops_l473_6 = (_zz_when_Fp16Ops_l80_44[15] ^ _zz_when_Fp16Ops_l80_45[15]);
  assign _zz_when_Fp16Ops_l82_36 = (_zz_when_Fp16Ops_l80_44[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_37 = (_zz_when_Fp16Ops_l80_45[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_38 = ((_zz_when_Fp16Ops_l80_44[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_44[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_39 = ((_zz_when_Fp16Ops_l80_45[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_45[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_9 = (((_zz_when_Fp16Ops_l80_44[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_44[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_45[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_45[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_9) begin
      _zz_when_Fp16Ops_l473_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_9) begin
        _zz_when_Fp16Ops_l473_5 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_9) begin
          _zz_when_Fp16Ops_l473_5 = {{_zz_when_Fp16Ops_l473_6,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_9) begin
            _zz_when_Fp16Ops_l473_5 = {_zz_when_Fp16Ops_l473_6,15'h0};
          end else begin
            if(when_Fp16Ops_l132_9) begin
              _zz_when_Fp16Ops_l473_5 = {{_zz_when_Fp16Ops_l473_6,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_9) begin
                _zz_when_Fp16Ops_l473_5 = {_zz_when_Fp16Ops_l473_6,15'h0};
              end else begin
                _zz_when_Fp16Ops_l473_5 = {{_zz_when_Fp16Ops_l473_6,_zz__zz_when_Fp16Ops_l473_5},_zz_when_Fp16Ops_l473_7};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l112_9 = ({1'b1,_zz_when_Fp16Ops_l80_44[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_45[9 : 0]});
  assign when_Fp16Ops_l112_9 = _zz_when_Fp16Ops_l112_9[21];
  always @(*) begin
    if(when_Fp16Ops_l112_9) begin
      _zz_when_Fp16Ops_l125_27 = _zz_when_Fp16Ops_l112_9[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l125_27 = _zz_when_Fp16Ops_l112_9[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l112_9) begin
      _zz_when_Fp16Ops_l125_28 = _zz_when_Fp16Ops_l112_9[10];
    end else begin
      _zz_when_Fp16Ops_l125_28 = _zz_when_Fp16Ops_l112_9[9];
    end
  end

  assign _zz_when_Fp16Ops_l125_29 = (_zz__zz_when_Fp16Ops_l125_29 + _zz__zz_when_Fp16Ops_l125_29_1);
  assign when_Fp16Ops_l125_9 = _zz_when_Fp16Ops_l125_29[10];
  assign _zz_when_Fp16Ops_l132_9 = ($signed(_zz__zz_when_Fp16Ops_l132_9_1) + $signed(_zz__zz_when_Fp16Ops_l132_9_13));
  always @(*) begin
    if(when_Fp16Ops_l125_9) begin
      _zz_when_Fp16Ops_l473_7 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l473_7 = _zz_when_Fp16Ops_l125_29[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_9 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_9));
  assign when_Fp16Ops_l134_9 = ($signed(_zz_when_Fp16Ops_l132_9) <= $signed(8'h0));
  assign when_Fp16Ops_l82_9 = ((_zz_when_Fp16Ops_l82_38 && _zz_when_Fp16Ops_l82_37) || (_zz_when_Fp16Ops_l82_36 && _zz_when_Fp16Ops_l82_39));
  assign when_Fp16Ops_l84_9 = (_zz_when_Fp16Ops_l82_38 || _zz_when_Fp16Ops_l82_39);
  assign when_Fp16Ops_l86_9 = (_zz_when_Fp16Ops_l82_36 || _zz_when_Fp16Ops_l82_37);
  assign _zz_when_Fp16Ops_l473_8 = (((_zz_when_Fp16Ops_l473_5[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l473_5[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l473_5[15],15'h0} : _zz_when_Fp16Ops_l473_5);
  assign _zz_when_Fp16Ops_l473_9 = _zz_when_Fp16Ops_l473_8[14 : 10];
  assign when_Fp16Ops_l473_1 = (_zz_when_Fp16Ops_l473_9 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_1) begin
      _zz_when_Fp16Ops_l534_3 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_1) begin
        _zz_when_Fp16Ops_l534_3 = 8'hff;
      end else begin
        _zz_when_Fp16Ops_l534_3 = (_zz__zz_when_Fp16Ops_l534_3 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_1 = (_zz_when_Fp16Ops_l473_9 == 5'h1f);
  assign _zz_when_Fp16Ops_l534_2 = {{_zz_when_Fp16Ops_l473_8[15],_zz_when_Fp16Ops_l534_3},{_zz_when_Fp16Ops_l473_8[9 : 0],13'h0}};
  assign _zz_when_Fp16Ops_l521_2 = accum_fp_1[31];
  assign _zz_when_Fp16Ops_l521_3 = _zz_when_Fp16Ops_l534_2[31];
  assign _zz_when_Fp16Ops_l560_4 = accum_fp_1[30 : 23];
  assign _zz_when_Fp16Ops_l560_5 = _zz_when_Fp16Ops_l534_2[30 : 23];
  assign when_Fp16Ops_l532_1 = (accum_fp_1[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_1 = (_zz_when_Fp16Ops_l534_2[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_1 = ((accum_fp_1[30 : 23] == 8'hff) && (accum_fp_1[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_1 = ((_zz_when_Fp16Ops_l534_2[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_2[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_1 = (((accum_fp_1[30 : 23] == 8'hff) && (accum_fp_1[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l534_2[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_2[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_1) begin
      _zz_accum_fp_1 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_1) begin
        if(when_Fp16Ops_l521_1) begin
          _zz_accum_fp_1 = 32'h7fc00000;
        end else begin
          _zz_accum_fp_1 = accum_fp_1;
        end
      end else begin
        if(when_Fp16Ops_l526_1) begin
          _zz_accum_fp_1 = accum_fp_1;
        end else begin
          if(when_Fp16Ops_l528_1) begin
            _zz_accum_fp_1 = _zz_when_Fp16Ops_l534_2;
          end else begin
            if(when_Fp16Ops_l530_1) begin
              _zz_accum_fp_1 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_1) begin
                _zz_accum_fp_1 = _zz_when_Fp16Ops_l534_2;
              end else begin
                if(when_Fp16Ops_l534_1) begin
                  _zz_accum_fp_1 = accum_fp_1;
                end else begin
                  if(when_Fp16Ops_l579_1) begin
                    _zz_accum_fp_1 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_1) begin
                      _zz_accum_fp_1 = {{_zz_when_Fp16Ops_l571_7,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_1) begin
                        _zz_accum_fp_1 = {_zz_when_Fp16Ops_l571_7,31'h0};
                      end else begin
                        _zz_accum_fp_1 = {{_zz_when_Fp16Ops_l571_7,_zz__zz_accum_fp_1},_zz_accum_fp_1_1};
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

  assign when_Fp16Ops_l521_1 = (_zz_when_Fp16Ops_l521_2 != _zz_when_Fp16Ops_l521_3);
  assign _zz_when_Fp16Ops_l571_4 = {1'b1,accum_fp_1[22 : 0]};
  assign _zz_when_Fp16Ops_l571_5 = {1'b1,_zz_when_Fp16Ops_l534_2[22 : 0]};
  assign _zz_when_Fp16Ops_l571_6 = ((_zz_when_Fp16Ops_l560_4 < _zz_when_Fp16Ops_l560_5) || ((_zz_when_Fp16Ops_l560_5 == _zz_when_Fp16Ops_l560_4) && (_zz_when_Fp16Ops_l571_4 < _zz_when_Fp16Ops_l571_5)));
  assign _zz_when_Fp16Ops_l571_7 = (_zz_when_Fp16Ops_l571_6 ? _zz_when_Fp16Ops_l521_3 : _zz_when_Fp16Ops_l521_2);
  assign _zz_when_Fp16Ops_l560_6 = (_zz_when_Fp16Ops_l571_6 ? _zz_when_Fp16Ops_l560_5 : _zz_when_Fp16Ops_l560_4);
  assign _zz_when_Fp16Ops_l560_7 = (_zz_when_Fp16Ops_l560_6 - (_zz_when_Fp16Ops_l571_6 ? _zz_when_Fp16Ops_l560_4 : _zz_when_Fp16Ops_l560_5));
  assign _zz_when_Fp16Ops_l579_3 = {(_zz_when_Fp16Ops_l571_6 ? _zz_when_Fp16Ops_l571_5 : _zz_when_Fp16Ops_l571_4),2'b00};
  assign when_Fp16Ops_l560_1 = (8'h1a <= _zz_when_Fp16Ops_l560_7);
  always @(*) begin
    if(when_Fp16Ops_l560_1) begin
      _zz_when_Fp16Ops_l579_4 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_4 = ({(_zz_when_Fp16Ops_l571_6 ? _zz_when_Fp16Ops_l571_4 : _zz_when_Fp16Ops_l571_5),2'b00} >>> _zz_when_Fp16Ops_l560_7);
    end
  end

  assign when_Fp16Ops_l571_1 = (_zz_when_Fp16Ops_l571_7 != (_zz_when_Fp16Ops_l571_6 ? _zz_when_Fp16Ops_l521_2 : _zz_when_Fp16Ops_l521_3));
  always @(*) begin
    if(when_Fp16Ops_l571_1) begin
      _zz_when_Fp16Ops_l579_5 = (_zz__zz_when_Fp16Ops_l579_5 - _zz__zz_when_Fp16Ops_l579_5_1);
    end else begin
      _zz_when_Fp16Ops_l579_5 = (_zz__zz_when_Fp16Ops_l579_5_2 + _zz__zz_when_Fp16Ops_l579_5_3);
    end
  end

  assign when_Fp16Ops_l579_1 = (_zz_when_Fp16Ops_l579_5 == 27'h0);
  assign _zz_when_Fp16Ops_l609_11 = {21'd0, _zz_when_Fp16Ops_l579_5};
  assign _zz_when_Fp16Ops_l609_12 = _zz_when_Fp16Ops_l609_11[47 : 16];
  assign _zz_when_Fp16Ops_l609_13 = _zz_when_Fp16Ops_l609_12[31 : 16];
  assign _zz_when_Fp16Ops_l609_14 = (_zz_when_Fp16Ops_l609_13 == 16'h0);
  assign _zz_when_Fp16Ops_l331_77 = (_zz_when_Fp16Ops_l609_14 ? _zz_when_Fp16Ops_l609_12[15 : 0] : _zz_when_Fp16Ops_l609_13);
  assign _zz_when_Fp16Ops_l331_78 = _zz_when_Fp16Ops_l331_77[15 : 8];
  assign _zz_when_Fp16Ops_l331_79 = (_zz_when_Fp16Ops_l331_78 == 8'h0);
  assign _zz_when_Fp16Ops_l331_80 = (_zz_when_Fp16Ops_l331_79 ? _zz_when_Fp16Ops_l331_77[7 : 0] : _zz_when_Fp16Ops_l331_78);
  assign _zz_when_Fp16Ops_l331_81 = _zz_when_Fp16Ops_l331_80[7 : 4];
  assign _zz_when_Fp16Ops_l331_82 = (_zz_when_Fp16Ops_l331_81 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_83 = (_zz_when_Fp16Ops_l331_82 ? _zz_when_Fp16Ops_l331_80[3 : 0] : _zz_when_Fp16Ops_l331_81);
  assign when_Fp16Ops_l331_10 = _zz_when_Fp16Ops_l331_83[3];
  always @(*) begin
    if(when_Fp16Ops_l331_10) begin
      _zz_when_Fp16Ops_l609_15 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_10) begin
        _zz_when_Fp16Ops_l609_15 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_10) begin
          _zz_when_Fp16Ops_l609_15 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_10) begin
            _zz_when_Fp16Ops_l609_15 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_15 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_10 = _zz_when_Fp16Ops_l331_83[2];
  assign when_Fp16Ops_l335_10 = _zz_when_Fp16Ops_l331_83[1];
  assign when_Fp16Ops_l337_10 = _zz_when_Fp16Ops_l331_83[0];
  assign _zz_when_Fp16Ops_l609_16 = (_zz_when_Fp16Ops_l331_82 ? _zz__zz_when_Fp16Ops_l609_16 : _zz__zz_when_Fp16Ops_l609_16_2);
  assign _zz_when_Fp16Ops_l609_17 = (_zz_when_Fp16Ops_l331_79 ? _zz__zz_when_Fp16Ops_l609_17 : _zz__zz_when_Fp16Ops_l609_17_2);
  assign _zz_when_Fp16Ops_l331_84 = _zz_when_Fp16Ops_l609_11[15 : 0];
  assign _zz_when_Fp16Ops_l331_85 = _zz_when_Fp16Ops_l331_84[15 : 8];
  assign _zz_when_Fp16Ops_l609_18 = (_zz_when_Fp16Ops_l331_85 == 8'h0);
  assign _zz_when_Fp16Ops_l331_86 = (_zz_when_Fp16Ops_l609_18 ? _zz_when_Fp16Ops_l331_84[7 : 0] : _zz_when_Fp16Ops_l331_85);
  assign _zz_when_Fp16Ops_l331_87 = _zz_when_Fp16Ops_l331_86[7 : 4];
  assign _zz_when_Fp16Ops_l331_88 = (_zz_when_Fp16Ops_l331_87 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_89 = (_zz_when_Fp16Ops_l331_88 ? _zz_when_Fp16Ops_l331_86[3 : 0] : _zz_when_Fp16Ops_l331_87);
  assign when_Fp16Ops_l331_11 = _zz_when_Fp16Ops_l331_89[3];
  always @(*) begin
    if(when_Fp16Ops_l331_11) begin
      _zz_when_Fp16Ops_l609_19 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_11) begin
        _zz_when_Fp16Ops_l609_19 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_11) begin
          _zz_when_Fp16Ops_l609_19 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_11) begin
            _zz_when_Fp16Ops_l609_19 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_19 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_11 = _zz_when_Fp16Ops_l331_89[2];
  assign when_Fp16Ops_l335_11 = _zz_when_Fp16Ops_l331_89[1];
  assign when_Fp16Ops_l337_11 = _zz_when_Fp16Ops_l331_89[0];
  assign _zz_when_Fp16Ops_l609_20 = (_zz_when_Fp16Ops_l331_88 ? _zz__zz_when_Fp16Ops_l609_20 : _zz__zz_when_Fp16Ops_l609_20_2);
  assign _zz_when_Fp16Ops_l609_21 = (6'h2f - ((_zz_when_Fp16Ops_l609_12 == 32'h0) ? _zz__zz_when_Fp16Ops_l609_21 : (_zz_when_Fp16Ops_l609_14 ? _zz__zz_when_Fp16Ops_l609_21_6 : _zz__zz_when_Fp16Ops_l609_21_8)));
  assign when_Fp16Ops_l609_1 = (6'h19 < _zz_when_Fp16Ops_l609_21);
  always @(*) begin
    if(when_Fp16Ops_l609_1) begin
      _zz_when_Fp16Ops_l626_2 = (_zz_when_Fp16Ops_l579_5 >>> _zz__zz_when_Fp16Ops_l626_2_1);
    end else begin
      if(when_Fp16Ops_l611_1) begin
        _zz_when_Fp16Ops_l626_2 = (_zz_when_Fp16Ops_l579_5 <<< _zz__zz_when_Fp16Ops_l626_2_3);
      end else begin
        _zz_when_Fp16Ops_l626_2 = _zz_when_Fp16Ops_l579_5;
      end
    end
  end

  assign when_Fp16Ops_l611_1 = (_zz_when_Fp16Ops_l609_21 < 6'h19);
  assign _zz_when_Fp16Ops_l626_3 = (_zz__zz_when_Fp16Ops_l626_3_1 + _zz__zz_when_Fp16Ops_l626_3_3);
  assign when_Fp16Ops_l626_1 = _zz_when_Fp16Ops_l626_3[23];
  assign _zz_when_Fp16Ops_l632_1 = ($signed(_zz__zz_when_Fp16Ops_l632_1_1) + $signed(_zz__zz_when_Fp16Ops_l632_1_7));
  always @(*) begin
    if(when_Fp16Ops_l626_1) begin
      _zz_accum_fp_1_1 = 23'h0;
    end else begin
      _zz_accum_fp_1_1 = _zz_when_Fp16Ops_l626_3[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_1 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_1));
  assign when_Fp16Ops_l634_1 = ($signed(_zz_when_Fp16Ops_l632_1) <= $signed(10'h0));
  assign when_Fp16Ops_l520_1 = (when_Fp16Ops_l526_1 && when_Fp16Ops_l528_1);
  assign when_Fp16Ops_l530_1 = (when_Fp16Ops_l532_1 && when_Fp16Ops_l534_1);
  assign when_MacArrayV2_l264_2 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l80_46 = (activeBuf ? _zz__zz_when_Fp16Ops_l80_46 : _zz__zz_when_Fp16Ops_l80_46_1);
  assign _zz_when_Fp16Ops_l80_47 = (((_zz_when_Fp16Ops_l80_46[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_46[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_46[15],15'h0} : _zz_when_Fp16Ops_l80_46);
  assign _zz_when_Fp16Ops_l80_48 = (((act_fp16[14 : 10] == 5'h0) && (act_fp16[9 : 0] != 10'h0)) ? {act_fp16[15],15'h0} : act_fp16);
  assign _zz_when_Fp16Ops_l473_11 = (_zz_when_Fp16Ops_l80_47[15] ^ _zz_when_Fp16Ops_l80_48[15]);
  assign _zz_when_Fp16Ops_l82_40 = (_zz_when_Fp16Ops_l80_47[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_41 = (_zz_when_Fp16Ops_l80_48[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_42 = ((_zz_when_Fp16Ops_l80_47[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_47[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_43 = ((_zz_when_Fp16Ops_l80_48[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_48[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_10 = (((_zz_when_Fp16Ops_l80_47[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_47[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_48[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_48[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_10) begin
      _zz_when_Fp16Ops_l473_10 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_10) begin
        _zz_when_Fp16Ops_l473_10 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_10) begin
          _zz_when_Fp16Ops_l473_10 = {{_zz_when_Fp16Ops_l473_11,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_10) begin
            _zz_when_Fp16Ops_l473_10 = {_zz_when_Fp16Ops_l473_11,15'h0};
          end else begin
            if(when_Fp16Ops_l132_10) begin
              _zz_when_Fp16Ops_l473_10 = {{_zz_when_Fp16Ops_l473_11,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_10) begin
                _zz_when_Fp16Ops_l473_10 = {_zz_when_Fp16Ops_l473_11,15'h0};
              end else begin
                _zz_when_Fp16Ops_l473_10 = {{_zz_when_Fp16Ops_l473_11,_zz__zz_when_Fp16Ops_l473_10},_zz_when_Fp16Ops_l473_12};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l112_10 = ({1'b1,_zz_when_Fp16Ops_l80_47[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_48[9 : 0]});
  assign when_Fp16Ops_l112_10 = _zz_when_Fp16Ops_l112_10[21];
  always @(*) begin
    if(when_Fp16Ops_l112_10) begin
      _zz_when_Fp16Ops_l125_30 = _zz_when_Fp16Ops_l112_10[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l125_30 = _zz_when_Fp16Ops_l112_10[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l112_10) begin
      _zz_when_Fp16Ops_l125_31 = _zz_when_Fp16Ops_l112_10[10];
    end else begin
      _zz_when_Fp16Ops_l125_31 = _zz_when_Fp16Ops_l112_10[9];
    end
  end

  assign _zz_when_Fp16Ops_l125_32 = (_zz__zz_when_Fp16Ops_l125_32 + _zz__zz_when_Fp16Ops_l125_32_1);
  assign when_Fp16Ops_l125_10 = _zz_when_Fp16Ops_l125_32[10];
  assign _zz_when_Fp16Ops_l132_10 = ($signed(_zz__zz_when_Fp16Ops_l132_10_1) + $signed(_zz__zz_when_Fp16Ops_l132_10_13));
  always @(*) begin
    if(when_Fp16Ops_l125_10) begin
      _zz_when_Fp16Ops_l473_12 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l473_12 = _zz_when_Fp16Ops_l125_32[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_10 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_10));
  assign when_Fp16Ops_l134_10 = ($signed(_zz_when_Fp16Ops_l132_10) <= $signed(8'h0));
  assign when_Fp16Ops_l82_10 = ((_zz_when_Fp16Ops_l82_42 && _zz_when_Fp16Ops_l82_41) || (_zz_when_Fp16Ops_l82_40 && _zz_when_Fp16Ops_l82_43));
  assign when_Fp16Ops_l84_10 = (_zz_when_Fp16Ops_l82_42 || _zz_when_Fp16Ops_l82_43);
  assign when_Fp16Ops_l86_10 = (_zz_when_Fp16Ops_l82_40 || _zz_when_Fp16Ops_l82_41);
  assign _zz_when_Fp16Ops_l473_13 = (((_zz_when_Fp16Ops_l473_10[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l473_10[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l473_10[15],15'h0} : _zz_when_Fp16Ops_l473_10);
  assign _zz_when_Fp16Ops_l473_14 = _zz_when_Fp16Ops_l473_13[14 : 10];
  assign when_Fp16Ops_l473_2 = (_zz_when_Fp16Ops_l473_14 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_2) begin
      _zz_when_Fp16Ops_l534_5 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_2) begin
        _zz_when_Fp16Ops_l534_5 = 8'hff;
      end else begin
        _zz_when_Fp16Ops_l534_5 = (_zz__zz_when_Fp16Ops_l534_5 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_2 = (_zz_when_Fp16Ops_l473_14 == 5'h1f);
  assign _zz_when_Fp16Ops_l534_4 = {{_zz_when_Fp16Ops_l473_13[15],_zz_when_Fp16Ops_l534_5},{_zz_when_Fp16Ops_l473_13[9 : 0],13'h0}};
  assign _zz_when_Fp16Ops_l521_4 = accum_fp_2[31];
  assign _zz_when_Fp16Ops_l521_5 = _zz_when_Fp16Ops_l534_4[31];
  assign _zz_when_Fp16Ops_l560_8 = accum_fp_2[30 : 23];
  assign _zz_when_Fp16Ops_l560_9 = _zz_when_Fp16Ops_l534_4[30 : 23];
  assign when_Fp16Ops_l532_2 = (accum_fp_2[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_2 = (_zz_when_Fp16Ops_l534_4[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_2 = ((accum_fp_2[30 : 23] == 8'hff) && (accum_fp_2[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_2 = ((_zz_when_Fp16Ops_l534_4[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_4[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_2 = (((accum_fp_2[30 : 23] == 8'hff) && (accum_fp_2[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l534_4[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_4[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_2) begin
      _zz_accum_fp_2 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_2) begin
        if(when_Fp16Ops_l521_2) begin
          _zz_accum_fp_2 = 32'h7fc00000;
        end else begin
          _zz_accum_fp_2 = accum_fp_2;
        end
      end else begin
        if(when_Fp16Ops_l526_2) begin
          _zz_accum_fp_2 = accum_fp_2;
        end else begin
          if(when_Fp16Ops_l528_2) begin
            _zz_accum_fp_2 = _zz_when_Fp16Ops_l534_4;
          end else begin
            if(when_Fp16Ops_l530_2) begin
              _zz_accum_fp_2 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_2) begin
                _zz_accum_fp_2 = _zz_when_Fp16Ops_l534_4;
              end else begin
                if(when_Fp16Ops_l534_2) begin
                  _zz_accum_fp_2 = accum_fp_2;
                end else begin
                  if(when_Fp16Ops_l579_2) begin
                    _zz_accum_fp_2 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_2) begin
                      _zz_accum_fp_2 = {{_zz_when_Fp16Ops_l571_11,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_2) begin
                        _zz_accum_fp_2 = {_zz_when_Fp16Ops_l571_11,31'h0};
                      end else begin
                        _zz_accum_fp_2 = {{_zz_when_Fp16Ops_l571_11,_zz__zz_accum_fp_2},_zz_accum_fp_2_1};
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

  assign when_Fp16Ops_l521_2 = (_zz_when_Fp16Ops_l521_4 != _zz_when_Fp16Ops_l521_5);
  assign _zz_when_Fp16Ops_l571_8 = {1'b1,accum_fp_2[22 : 0]};
  assign _zz_when_Fp16Ops_l571_9 = {1'b1,_zz_when_Fp16Ops_l534_4[22 : 0]};
  assign _zz_when_Fp16Ops_l571_10 = ((_zz_when_Fp16Ops_l560_8 < _zz_when_Fp16Ops_l560_9) || ((_zz_when_Fp16Ops_l560_9 == _zz_when_Fp16Ops_l560_8) && (_zz_when_Fp16Ops_l571_8 < _zz_when_Fp16Ops_l571_9)));
  assign _zz_when_Fp16Ops_l571_11 = (_zz_when_Fp16Ops_l571_10 ? _zz_when_Fp16Ops_l521_5 : _zz_when_Fp16Ops_l521_4);
  assign _zz_when_Fp16Ops_l560_10 = (_zz_when_Fp16Ops_l571_10 ? _zz_when_Fp16Ops_l560_9 : _zz_when_Fp16Ops_l560_8);
  assign _zz_when_Fp16Ops_l560_11 = (_zz_when_Fp16Ops_l560_10 - (_zz_when_Fp16Ops_l571_10 ? _zz_when_Fp16Ops_l560_8 : _zz_when_Fp16Ops_l560_9));
  assign _zz_when_Fp16Ops_l579_6 = {(_zz_when_Fp16Ops_l571_10 ? _zz_when_Fp16Ops_l571_9 : _zz_when_Fp16Ops_l571_8),2'b00};
  assign when_Fp16Ops_l560_2 = (8'h1a <= _zz_when_Fp16Ops_l560_11);
  always @(*) begin
    if(when_Fp16Ops_l560_2) begin
      _zz_when_Fp16Ops_l579_7 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_7 = ({(_zz_when_Fp16Ops_l571_10 ? _zz_when_Fp16Ops_l571_8 : _zz_when_Fp16Ops_l571_9),2'b00} >>> _zz_when_Fp16Ops_l560_11);
    end
  end

  assign when_Fp16Ops_l571_2 = (_zz_when_Fp16Ops_l571_11 != (_zz_when_Fp16Ops_l571_10 ? _zz_when_Fp16Ops_l521_4 : _zz_when_Fp16Ops_l521_5));
  always @(*) begin
    if(when_Fp16Ops_l571_2) begin
      _zz_when_Fp16Ops_l579_8 = (_zz__zz_when_Fp16Ops_l579_8 - _zz__zz_when_Fp16Ops_l579_8_1);
    end else begin
      _zz_when_Fp16Ops_l579_8 = (_zz__zz_when_Fp16Ops_l579_8_2 + _zz__zz_when_Fp16Ops_l579_8_3);
    end
  end

  assign when_Fp16Ops_l579_2 = (_zz_when_Fp16Ops_l579_8 == 27'h0);
  assign _zz_when_Fp16Ops_l609_22 = {21'd0, _zz_when_Fp16Ops_l579_8};
  assign _zz_when_Fp16Ops_l609_23 = _zz_when_Fp16Ops_l609_22[47 : 16];
  assign _zz_when_Fp16Ops_l609_24 = _zz_when_Fp16Ops_l609_23[31 : 16];
  assign _zz_when_Fp16Ops_l609_25 = (_zz_when_Fp16Ops_l609_24 == 16'h0);
  assign _zz_when_Fp16Ops_l331_90 = (_zz_when_Fp16Ops_l609_25 ? _zz_when_Fp16Ops_l609_23[15 : 0] : _zz_when_Fp16Ops_l609_24);
  assign _zz_when_Fp16Ops_l331_91 = _zz_when_Fp16Ops_l331_90[15 : 8];
  assign _zz_when_Fp16Ops_l331_92 = (_zz_when_Fp16Ops_l331_91 == 8'h0);
  assign _zz_when_Fp16Ops_l331_93 = (_zz_when_Fp16Ops_l331_92 ? _zz_when_Fp16Ops_l331_90[7 : 0] : _zz_when_Fp16Ops_l331_91);
  assign _zz_when_Fp16Ops_l331_94 = _zz_when_Fp16Ops_l331_93[7 : 4];
  assign _zz_when_Fp16Ops_l331_95 = (_zz_when_Fp16Ops_l331_94 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_96 = (_zz_when_Fp16Ops_l331_95 ? _zz_when_Fp16Ops_l331_93[3 : 0] : _zz_when_Fp16Ops_l331_94);
  assign when_Fp16Ops_l331_12 = _zz_when_Fp16Ops_l331_96[3];
  always @(*) begin
    if(when_Fp16Ops_l331_12) begin
      _zz_when_Fp16Ops_l609_26 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_12) begin
        _zz_when_Fp16Ops_l609_26 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_12) begin
          _zz_when_Fp16Ops_l609_26 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_12) begin
            _zz_when_Fp16Ops_l609_26 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_26 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_12 = _zz_when_Fp16Ops_l331_96[2];
  assign when_Fp16Ops_l335_12 = _zz_when_Fp16Ops_l331_96[1];
  assign when_Fp16Ops_l337_12 = _zz_when_Fp16Ops_l331_96[0];
  assign _zz_when_Fp16Ops_l609_27 = (_zz_when_Fp16Ops_l331_95 ? _zz__zz_when_Fp16Ops_l609_27 : _zz__zz_when_Fp16Ops_l609_27_2);
  assign _zz_when_Fp16Ops_l609_28 = (_zz_when_Fp16Ops_l331_92 ? _zz__zz_when_Fp16Ops_l609_28 : _zz__zz_when_Fp16Ops_l609_28_2);
  assign _zz_when_Fp16Ops_l331_97 = _zz_when_Fp16Ops_l609_22[15 : 0];
  assign _zz_when_Fp16Ops_l331_98 = _zz_when_Fp16Ops_l331_97[15 : 8];
  assign _zz_when_Fp16Ops_l609_29 = (_zz_when_Fp16Ops_l331_98 == 8'h0);
  assign _zz_when_Fp16Ops_l331_99 = (_zz_when_Fp16Ops_l609_29 ? _zz_when_Fp16Ops_l331_97[7 : 0] : _zz_when_Fp16Ops_l331_98);
  assign _zz_when_Fp16Ops_l331_100 = _zz_when_Fp16Ops_l331_99[7 : 4];
  assign _zz_when_Fp16Ops_l331_101 = (_zz_when_Fp16Ops_l331_100 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_102 = (_zz_when_Fp16Ops_l331_101 ? _zz_when_Fp16Ops_l331_99[3 : 0] : _zz_when_Fp16Ops_l331_100);
  assign when_Fp16Ops_l331_13 = _zz_when_Fp16Ops_l331_102[3];
  always @(*) begin
    if(when_Fp16Ops_l331_13) begin
      _zz_when_Fp16Ops_l609_30 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_13) begin
        _zz_when_Fp16Ops_l609_30 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_13) begin
          _zz_when_Fp16Ops_l609_30 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_13) begin
            _zz_when_Fp16Ops_l609_30 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_30 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_13 = _zz_when_Fp16Ops_l331_102[2];
  assign when_Fp16Ops_l335_13 = _zz_when_Fp16Ops_l331_102[1];
  assign when_Fp16Ops_l337_13 = _zz_when_Fp16Ops_l331_102[0];
  assign _zz_when_Fp16Ops_l609_31 = (_zz_when_Fp16Ops_l331_101 ? _zz__zz_when_Fp16Ops_l609_31 : _zz__zz_when_Fp16Ops_l609_31_2);
  assign _zz_when_Fp16Ops_l609_32 = (6'h2f - ((_zz_when_Fp16Ops_l609_23 == 32'h0) ? _zz__zz_when_Fp16Ops_l609_32 : (_zz_when_Fp16Ops_l609_25 ? _zz__zz_when_Fp16Ops_l609_32_6 : _zz__zz_when_Fp16Ops_l609_32_8)));
  assign when_Fp16Ops_l609_2 = (6'h19 < _zz_when_Fp16Ops_l609_32);
  always @(*) begin
    if(when_Fp16Ops_l609_2) begin
      _zz_when_Fp16Ops_l626_4 = (_zz_when_Fp16Ops_l579_8 >>> _zz__zz_when_Fp16Ops_l626_4);
    end else begin
      if(when_Fp16Ops_l611_2) begin
        _zz_when_Fp16Ops_l626_4 = (_zz_when_Fp16Ops_l579_8 <<< _zz__zz_when_Fp16Ops_l626_4_2);
      end else begin
        _zz_when_Fp16Ops_l626_4 = _zz_when_Fp16Ops_l579_8;
      end
    end
  end

  assign when_Fp16Ops_l611_2 = (_zz_when_Fp16Ops_l609_32 < 6'h19);
  assign _zz_when_Fp16Ops_l626_5 = (_zz__zz_when_Fp16Ops_l626_5 + _zz__zz_when_Fp16Ops_l626_5_2);
  assign when_Fp16Ops_l626_2 = _zz_when_Fp16Ops_l626_5[23];
  assign _zz_when_Fp16Ops_l632_2 = ($signed(_zz__zz_when_Fp16Ops_l632_2_1) + $signed(_zz__zz_when_Fp16Ops_l632_2_7));
  always @(*) begin
    if(when_Fp16Ops_l626_2) begin
      _zz_accum_fp_2_1 = 23'h0;
    end else begin
      _zz_accum_fp_2_1 = _zz_when_Fp16Ops_l626_5[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_2 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_2));
  assign when_Fp16Ops_l634_2 = ($signed(_zz_when_Fp16Ops_l632_2) <= $signed(10'h0));
  assign when_Fp16Ops_l520_2 = (when_Fp16Ops_l526_2 && when_Fp16Ops_l528_2);
  assign when_Fp16Ops_l530_2 = (when_Fp16Ops_l532_2 && when_Fp16Ops_l534_2);
  assign when_MacArrayV2_l264_3 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l80_49 = (activeBuf ? _zz__zz_when_Fp16Ops_l80_49 : _zz__zz_when_Fp16Ops_l80_49_1);
  assign _zz_when_Fp16Ops_l80_50 = (((_zz_when_Fp16Ops_l80_49[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_49[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_49[15],15'h0} : _zz_when_Fp16Ops_l80_49);
  assign _zz_when_Fp16Ops_l80_51 = (((act_fp16[14 : 10] == 5'h0) && (act_fp16[9 : 0] != 10'h0)) ? {act_fp16[15],15'h0} : act_fp16);
  assign _zz_when_Fp16Ops_l473_16 = (_zz_when_Fp16Ops_l80_50[15] ^ _zz_when_Fp16Ops_l80_51[15]);
  assign _zz_when_Fp16Ops_l82_44 = (_zz_when_Fp16Ops_l80_50[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_45 = (_zz_when_Fp16Ops_l80_51[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_46 = ((_zz_when_Fp16Ops_l80_50[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_50[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_47 = ((_zz_when_Fp16Ops_l80_51[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_51[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_11 = (((_zz_when_Fp16Ops_l80_50[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_50[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_51[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_51[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_11) begin
      _zz_when_Fp16Ops_l473_15 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_11) begin
        _zz_when_Fp16Ops_l473_15 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_11) begin
          _zz_when_Fp16Ops_l473_15 = {{_zz_when_Fp16Ops_l473_16,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_11) begin
            _zz_when_Fp16Ops_l473_15 = {_zz_when_Fp16Ops_l473_16,15'h0};
          end else begin
            if(when_Fp16Ops_l132_11) begin
              _zz_when_Fp16Ops_l473_15 = {{_zz_when_Fp16Ops_l473_16,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_11) begin
                _zz_when_Fp16Ops_l473_15 = {_zz_when_Fp16Ops_l473_16,15'h0};
              end else begin
                _zz_when_Fp16Ops_l473_15 = {{_zz_when_Fp16Ops_l473_16,_zz__zz_when_Fp16Ops_l473_15},_zz_when_Fp16Ops_l473_17};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l112_11 = ({1'b1,_zz_when_Fp16Ops_l80_50[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_51[9 : 0]});
  assign when_Fp16Ops_l112_11 = _zz_when_Fp16Ops_l112_11[21];
  always @(*) begin
    if(when_Fp16Ops_l112_11) begin
      _zz_when_Fp16Ops_l125_33 = _zz_when_Fp16Ops_l112_11[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l125_33 = _zz_when_Fp16Ops_l112_11[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l112_11) begin
      _zz_when_Fp16Ops_l125_34 = _zz_when_Fp16Ops_l112_11[10];
    end else begin
      _zz_when_Fp16Ops_l125_34 = _zz_when_Fp16Ops_l112_11[9];
    end
  end

  assign _zz_when_Fp16Ops_l125_35 = (_zz__zz_when_Fp16Ops_l125_35 + _zz__zz_when_Fp16Ops_l125_35_1);
  assign when_Fp16Ops_l125_11 = _zz_when_Fp16Ops_l125_35[10];
  assign _zz_when_Fp16Ops_l132_11 = ($signed(_zz__zz_when_Fp16Ops_l132_11_1) + $signed(_zz__zz_when_Fp16Ops_l132_11_13));
  always @(*) begin
    if(when_Fp16Ops_l125_11) begin
      _zz_when_Fp16Ops_l473_17 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l473_17 = _zz_when_Fp16Ops_l125_35[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_11 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_11));
  assign when_Fp16Ops_l134_11 = ($signed(_zz_when_Fp16Ops_l132_11) <= $signed(8'h0));
  assign when_Fp16Ops_l82_11 = ((_zz_when_Fp16Ops_l82_46 && _zz_when_Fp16Ops_l82_45) || (_zz_when_Fp16Ops_l82_44 && _zz_when_Fp16Ops_l82_47));
  assign when_Fp16Ops_l84_11 = (_zz_when_Fp16Ops_l82_46 || _zz_when_Fp16Ops_l82_47);
  assign when_Fp16Ops_l86_11 = (_zz_when_Fp16Ops_l82_44 || _zz_when_Fp16Ops_l82_45);
  assign _zz_when_Fp16Ops_l473_18 = (((_zz_when_Fp16Ops_l473_15[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l473_15[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l473_15[15],15'h0} : _zz_when_Fp16Ops_l473_15);
  assign _zz_when_Fp16Ops_l473_19 = _zz_when_Fp16Ops_l473_18[14 : 10];
  assign when_Fp16Ops_l473_3 = (_zz_when_Fp16Ops_l473_19 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_3) begin
      _zz_when_Fp16Ops_l534_7 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_3) begin
        _zz_when_Fp16Ops_l534_7 = 8'hff;
      end else begin
        _zz_when_Fp16Ops_l534_7 = (_zz__zz_when_Fp16Ops_l534_7 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_3 = (_zz_when_Fp16Ops_l473_19 == 5'h1f);
  assign _zz_when_Fp16Ops_l534_6 = {{_zz_when_Fp16Ops_l473_18[15],_zz_when_Fp16Ops_l534_7},{_zz_when_Fp16Ops_l473_18[9 : 0],13'h0}};
  assign _zz_when_Fp16Ops_l521_6 = accum_fp_3[31];
  assign _zz_when_Fp16Ops_l521_7 = _zz_when_Fp16Ops_l534_6[31];
  assign _zz_when_Fp16Ops_l560_12 = accum_fp_3[30 : 23];
  assign _zz_when_Fp16Ops_l560_13 = _zz_when_Fp16Ops_l534_6[30 : 23];
  assign when_Fp16Ops_l532_3 = (accum_fp_3[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_3 = (_zz_when_Fp16Ops_l534_6[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_3 = ((accum_fp_3[30 : 23] == 8'hff) && (accum_fp_3[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_3 = ((_zz_when_Fp16Ops_l534_6[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_6[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_3 = (((accum_fp_3[30 : 23] == 8'hff) && (accum_fp_3[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l534_6[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_6[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_3) begin
      _zz_accum_fp_3 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_3) begin
        if(when_Fp16Ops_l521_3) begin
          _zz_accum_fp_3 = 32'h7fc00000;
        end else begin
          _zz_accum_fp_3 = accum_fp_3;
        end
      end else begin
        if(when_Fp16Ops_l526_3) begin
          _zz_accum_fp_3 = accum_fp_3;
        end else begin
          if(when_Fp16Ops_l528_3) begin
            _zz_accum_fp_3 = _zz_when_Fp16Ops_l534_6;
          end else begin
            if(when_Fp16Ops_l530_3) begin
              _zz_accum_fp_3 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_3) begin
                _zz_accum_fp_3 = _zz_when_Fp16Ops_l534_6;
              end else begin
                if(when_Fp16Ops_l534_3) begin
                  _zz_accum_fp_3 = accum_fp_3;
                end else begin
                  if(when_Fp16Ops_l579_3) begin
                    _zz_accum_fp_3 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_3) begin
                      _zz_accum_fp_3 = {{_zz_when_Fp16Ops_l571_15,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_3) begin
                        _zz_accum_fp_3 = {_zz_when_Fp16Ops_l571_15,31'h0};
                      end else begin
                        _zz_accum_fp_3 = {{_zz_when_Fp16Ops_l571_15,_zz__zz_accum_fp_3},_zz_accum_fp_3_1};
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

  assign when_Fp16Ops_l521_3 = (_zz_when_Fp16Ops_l521_6 != _zz_when_Fp16Ops_l521_7);
  assign _zz_when_Fp16Ops_l571_12 = {1'b1,accum_fp_3[22 : 0]};
  assign _zz_when_Fp16Ops_l571_13 = {1'b1,_zz_when_Fp16Ops_l534_6[22 : 0]};
  assign _zz_when_Fp16Ops_l571_14 = ((_zz_when_Fp16Ops_l560_12 < _zz_when_Fp16Ops_l560_13) || ((_zz_when_Fp16Ops_l560_13 == _zz_when_Fp16Ops_l560_12) && (_zz_when_Fp16Ops_l571_12 < _zz_when_Fp16Ops_l571_13)));
  assign _zz_when_Fp16Ops_l571_15 = (_zz_when_Fp16Ops_l571_14 ? _zz_when_Fp16Ops_l521_7 : _zz_when_Fp16Ops_l521_6);
  assign _zz_when_Fp16Ops_l560_14 = (_zz_when_Fp16Ops_l571_14 ? _zz_when_Fp16Ops_l560_13 : _zz_when_Fp16Ops_l560_12);
  assign _zz_when_Fp16Ops_l560_15 = (_zz_when_Fp16Ops_l560_14 - (_zz_when_Fp16Ops_l571_14 ? _zz_when_Fp16Ops_l560_12 : _zz_when_Fp16Ops_l560_13));
  assign _zz_when_Fp16Ops_l579_9 = {(_zz_when_Fp16Ops_l571_14 ? _zz_when_Fp16Ops_l571_13 : _zz_when_Fp16Ops_l571_12),2'b00};
  assign when_Fp16Ops_l560_3 = (8'h1a <= _zz_when_Fp16Ops_l560_15);
  always @(*) begin
    if(when_Fp16Ops_l560_3) begin
      _zz_when_Fp16Ops_l579_10 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_10 = ({(_zz_when_Fp16Ops_l571_14 ? _zz_when_Fp16Ops_l571_12 : _zz_when_Fp16Ops_l571_13),2'b00} >>> _zz_when_Fp16Ops_l560_15);
    end
  end

  assign when_Fp16Ops_l571_3 = (_zz_when_Fp16Ops_l571_15 != (_zz_when_Fp16Ops_l571_14 ? _zz_when_Fp16Ops_l521_6 : _zz_when_Fp16Ops_l521_7));
  always @(*) begin
    if(when_Fp16Ops_l571_3) begin
      _zz_when_Fp16Ops_l579_11 = (_zz__zz_when_Fp16Ops_l579_11 - _zz__zz_when_Fp16Ops_l579_11_1);
    end else begin
      _zz_when_Fp16Ops_l579_11 = (_zz__zz_when_Fp16Ops_l579_11_2 + _zz__zz_when_Fp16Ops_l579_11_3);
    end
  end

  assign when_Fp16Ops_l579_3 = (_zz_when_Fp16Ops_l579_11 == 27'h0);
  assign _zz_when_Fp16Ops_l609_33 = {21'd0, _zz_when_Fp16Ops_l579_11};
  assign _zz_when_Fp16Ops_l609_34 = _zz_when_Fp16Ops_l609_33[47 : 16];
  assign _zz_when_Fp16Ops_l609_35 = _zz_when_Fp16Ops_l609_34[31 : 16];
  assign _zz_when_Fp16Ops_l609_36 = (_zz_when_Fp16Ops_l609_35 == 16'h0);
  assign _zz_when_Fp16Ops_l331_103 = (_zz_when_Fp16Ops_l609_36 ? _zz_when_Fp16Ops_l609_34[15 : 0] : _zz_when_Fp16Ops_l609_35);
  assign _zz_when_Fp16Ops_l331_104 = _zz_when_Fp16Ops_l331_103[15 : 8];
  assign _zz_when_Fp16Ops_l331_105 = (_zz_when_Fp16Ops_l331_104 == 8'h0);
  assign _zz_when_Fp16Ops_l331_106 = (_zz_when_Fp16Ops_l331_105 ? _zz_when_Fp16Ops_l331_103[7 : 0] : _zz_when_Fp16Ops_l331_104);
  assign _zz_when_Fp16Ops_l331_107 = _zz_when_Fp16Ops_l331_106[7 : 4];
  assign _zz_when_Fp16Ops_l331_108 = (_zz_when_Fp16Ops_l331_107 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_109 = (_zz_when_Fp16Ops_l331_108 ? _zz_when_Fp16Ops_l331_106[3 : 0] : _zz_when_Fp16Ops_l331_107);
  assign when_Fp16Ops_l331_14 = _zz_when_Fp16Ops_l331_109[3];
  always @(*) begin
    if(when_Fp16Ops_l331_14) begin
      _zz_when_Fp16Ops_l609_37 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_14) begin
        _zz_when_Fp16Ops_l609_37 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_14) begin
          _zz_when_Fp16Ops_l609_37 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_14) begin
            _zz_when_Fp16Ops_l609_37 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_37 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_14 = _zz_when_Fp16Ops_l331_109[2];
  assign when_Fp16Ops_l335_14 = _zz_when_Fp16Ops_l331_109[1];
  assign when_Fp16Ops_l337_14 = _zz_when_Fp16Ops_l331_109[0];
  assign _zz_when_Fp16Ops_l609_38 = (_zz_when_Fp16Ops_l331_108 ? _zz__zz_when_Fp16Ops_l609_38 : _zz__zz_when_Fp16Ops_l609_38_2);
  assign _zz_when_Fp16Ops_l609_39 = (_zz_when_Fp16Ops_l331_105 ? _zz__zz_when_Fp16Ops_l609_39 : _zz__zz_when_Fp16Ops_l609_39_2);
  assign _zz_when_Fp16Ops_l331_110 = _zz_when_Fp16Ops_l609_33[15 : 0];
  assign _zz_when_Fp16Ops_l331_111 = _zz_when_Fp16Ops_l331_110[15 : 8];
  assign _zz_when_Fp16Ops_l609_40 = (_zz_when_Fp16Ops_l331_111 == 8'h0);
  assign _zz_when_Fp16Ops_l331_112 = (_zz_when_Fp16Ops_l609_40 ? _zz_when_Fp16Ops_l331_110[7 : 0] : _zz_when_Fp16Ops_l331_111);
  assign _zz_when_Fp16Ops_l331_113 = _zz_when_Fp16Ops_l331_112[7 : 4];
  assign _zz_when_Fp16Ops_l331_114 = (_zz_when_Fp16Ops_l331_113 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_115 = (_zz_when_Fp16Ops_l331_114 ? _zz_when_Fp16Ops_l331_112[3 : 0] : _zz_when_Fp16Ops_l331_113);
  assign when_Fp16Ops_l331_15 = _zz_when_Fp16Ops_l331_115[3];
  always @(*) begin
    if(when_Fp16Ops_l331_15) begin
      _zz_when_Fp16Ops_l609_41 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_15) begin
        _zz_when_Fp16Ops_l609_41 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_15) begin
          _zz_when_Fp16Ops_l609_41 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_15) begin
            _zz_when_Fp16Ops_l609_41 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_41 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_15 = _zz_when_Fp16Ops_l331_115[2];
  assign when_Fp16Ops_l335_15 = _zz_when_Fp16Ops_l331_115[1];
  assign when_Fp16Ops_l337_15 = _zz_when_Fp16Ops_l331_115[0];
  assign _zz_when_Fp16Ops_l609_42 = (_zz_when_Fp16Ops_l331_114 ? _zz__zz_when_Fp16Ops_l609_42 : _zz__zz_when_Fp16Ops_l609_42_2);
  assign _zz_when_Fp16Ops_l609_43 = (6'h2f - ((_zz_when_Fp16Ops_l609_34 == 32'h0) ? _zz__zz_when_Fp16Ops_l609_43 : (_zz_when_Fp16Ops_l609_36 ? _zz__zz_when_Fp16Ops_l609_43_6 : _zz__zz_when_Fp16Ops_l609_43_8)));
  assign when_Fp16Ops_l609_3 = (6'h19 < _zz_when_Fp16Ops_l609_43);
  always @(*) begin
    if(when_Fp16Ops_l609_3) begin
      _zz_when_Fp16Ops_l626_6 = (_zz_when_Fp16Ops_l579_11 >>> _zz__zz_when_Fp16Ops_l626_6);
    end else begin
      if(when_Fp16Ops_l611_3) begin
        _zz_when_Fp16Ops_l626_6 = (_zz_when_Fp16Ops_l579_11 <<< _zz__zz_when_Fp16Ops_l626_6_2);
      end else begin
        _zz_when_Fp16Ops_l626_6 = _zz_when_Fp16Ops_l579_11;
      end
    end
  end

  assign when_Fp16Ops_l611_3 = (_zz_when_Fp16Ops_l609_43 < 6'h19);
  assign _zz_when_Fp16Ops_l626_7 = (_zz__zz_when_Fp16Ops_l626_7 + _zz__zz_when_Fp16Ops_l626_7_2);
  assign when_Fp16Ops_l626_3 = _zz_when_Fp16Ops_l626_7[23];
  assign _zz_when_Fp16Ops_l632_3 = ($signed(_zz__zz_when_Fp16Ops_l632_3_1) + $signed(_zz__zz_when_Fp16Ops_l632_3_7));
  always @(*) begin
    if(when_Fp16Ops_l626_3) begin
      _zz_accum_fp_3_1 = 23'h0;
    end else begin
      _zz_accum_fp_3_1 = _zz_when_Fp16Ops_l626_7[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_3 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_3));
  assign when_Fp16Ops_l634_3 = ($signed(_zz_when_Fp16Ops_l632_3) <= $signed(10'h0));
  assign when_Fp16Ops_l520_3 = (when_Fp16Ops_l526_3 && when_Fp16Ops_l528_3);
  assign when_Fp16Ops_l530_3 = (when_Fp16Ops_l532_3 && when_Fp16Ops_l534_3);
  assign when_MacArrayV2_l264_4 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l80_52 = (activeBuf ? _zz__zz_when_Fp16Ops_l80_52 : _zz__zz_when_Fp16Ops_l80_52_1);
  assign _zz_when_Fp16Ops_l80_53 = (((_zz_when_Fp16Ops_l80_52[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_52[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_52[15],15'h0} : _zz_when_Fp16Ops_l80_52);
  assign _zz_when_Fp16Ops_l80_54 = (((act_fp16[14 : 10] == 5'h0) && (act_fp16[9 : 0] != 10'h0)) ? {act_fp16[15],15'h0} : act_fp16);
  assign _zz_when_Fp16Ops_l473_21 = (_zz_when_Fp16Ops_l80_53[15] ^ _zz_when_Fp16Ops_l80_54[15]);
  assign _zz_when_Fp16Ops_l82_48 = (_zz_when_Fp16Ops_l80_53[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_49 = (_zz_when_Fp16Ops_l80_54[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_50 = ((_zz_when_Fp16Ops_l80_53[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_53[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_51 = ((_zz_when_Fp16Ops_l80_54[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_54[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_12 = (((_zz_when_Fp16Ops_l80_53[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_53[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_54[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_54[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_12) begin
      _zz_when_Fp16Ops_l473_20 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_12) begin
        _zz_when_Fp16Ops_l473_20 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_12) begin
          _zz_when_Fp16Ops_l473_20 = {{_zz_when_Fp16Ops_l473_21,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_12) begin
            _zz_when_Fp16Ops_l473_20 = {_zz_when_Fp16Ops_l473_21,15'h0};
          end else begin
            if(when_Fp16Ops_l132_12) begin
              _zz_when_Fp16Ops_l473_20 = {{_zz_when_Fp16Ops_l473_21,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_12) begin
                _zz_when_Fp16Ops_l473_20 = {_zz_when_Fp16Ops_l473_21,15'h0};
              end else begin
                _zz_when_Fp16Ops_l473_20 = {{_zz_when_Fp16Ops_l473_21,_zz__zz_when_Fp16Ops_l473_20},_zz_when_Fp16Ops_l473_22};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l112_12 = ({1'b1,_zz_when_Fp16Ops_l80_53[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_54[9 : 0]});
  assign when_Fp16Ops_l112_12 = _zz_when_Fp16Ops_l112_12[21];
  always @(*) begin
    if(when_Fp16Ops_l112_12) begin
      _zz_when_Fp16Ops_l125_36 = _zz_when_Fp16Ops_l112_12[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l125_36 = _zz_when_Fp16Ops_l112_12[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l112_12) begin
      _zz_when_Fp16Ops_l125_37 = _zz_when_Fp16Ops_l112_12[10];
    end else begin
      _zz_when_Fp16Ops_l125_37 = _zz_when_Fp16Ops_l112_12[9];
    end
  end

  assign _zz_when_Fp16Ops_l125_38 = (_zz__zz_when_Fp16Ops_l125_38 + _zz__zz_when_Fp16Ops_l125_38_1);
  assign when_Fp16Ops_l125_12 = _zz_when_Fp16Ops_l125_38[10];
  assign _zz_when_Fp16Ops_l132_12 = ($signed(_zz__zz_when_Fp16Ops_l132_12_1) + $signed(_zz__zz_when_Fp16Ops_l132_12_13));
  always @(*) begin
    if(when_Fp16Ops_l125_12) begin
      _zz_when_Fp16Ops_l473_22 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l473_22 = _zz_when_Fp16Ops_l125_38[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_12 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_12));
  assign when_Fp16Ops_l134_12 = ($signed(_zz_when_Fp16Ops_l132_12) <= $signed(8'h0));
  assign when_Fp16Ops_l82_12 = ((_zz_when_Fp16Ops_l82_50 && _zz_when_Fp16Ops_l82_49) || (_zz_when_Fp16Ops_l82_48 && _zz_when_Fp16Ops_l82_51));
  assign when_Fp16Ops_l84_12 = (_zz_when_Fp16Ops_l82_50 || _zz_when_Fp16Ops_l82_51);
  assign when_Fp16Ops_l86_12 = (_zz_when_Fp16Ops_l82_48 || _zz_when_Fp16Ops_l82_49);
  assign _zz_when_Fp16Ops_l473_23 = (((_zz_when_Fp16Ops_l473_20[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l473_20[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l473_20[15],15'h0} : _zz_when_Fp16Ops_l473_20);
  assign _zz_when_Fp16Ops_l473_24 = _zz_when_Fp16Ops_l473_23[14 : 10];
  assign when_Fp16Ops_l473_4 = (_zz_when_Fp16Ops_l473_24 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_4) begin
      _zz_when_Fp16Ops_l534_9 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_4) begin
        _zz_when_Fp16Ops_l534_9 = 8'hff;
      end else begin
        _zz_when_Fp16Ops_l534_9 = (_zz__zz_when_Fp16Ops_l534_9 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_4 = (_zz_when_Fp16Ops_l473_24 == 5'h1f);
  assign _zz_when_Fp16Ops_l534_8 = {{_zz_when_Fp16Ops_l473_23[15],_zz_when_Fp16Ops_l534_9},{_zz_when_Fp16Ops_l473_23[9 : 0],13'h0}};
  assign _zz_when_Fp16Ops_l521_8 = accum_fp_4[31];
  assign _zz_when_Fp16Ops_l521_9 = _zz_when_Fp16Ops_l534_8[31];
  assign _zz_when_Fp16Ops_l560_16 = accum_fp_4[30 : 23];
  assign _zz_when_Fp16Ops_l560_17 = _zz_when_Fp16Ops_l534_8[30 : 23];
  assign when_Fp16Ops_l532_4 = (accum_fp_4[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_4 = (_zz_when_Fp16Ops_l534_8[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_4 = ((accum_fp_4[30 : 23] == 8'hff) && (accum_fp_4[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_4 = ((_zz_when_Fp16Ops_l534_8[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_8[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_4 = (((accum_fp_4[30 : 23] == 8'hff) && (accum_fp_4[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l534_8[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_8[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_4) begin
      _zz_accum_fp_4 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_4) begin
        if(when_Fp16Ops_l521_4) begin
          _zz_accum_fp_4 = 32'h7fc00000;
        end else begin
          _zz_accum_fp_4 = accum_fp_4;
        end
      end else begin
        if(when_Fp16Ops_l526_4) begin
          _zz_accum_fp_4 = accum_fp_4;
        end else begin
          if(when_Fp16Ops_l528_4) begin
            _zz_accum_fp_4 = _zz_when_Fp16Ops_l534_8;
          end else begin
            if(when_Fp16Ops_l530_4) begin
              _zz_accum_fp_4 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_4) begin
                _zz_accum_fp_4 = _zz_when_Fp16Ops_l534_8;
              end else begin
                if(when_Fp16Ops_l534_4) begin
                  _zz_accum_fp_4 = accum_fp_4;
                end else begin
                  if(when_Fp16Ops_l579_4) begin
                    _zz_accum_fp_4 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_4) begin
                      _zz_accum_fp_4 = {{_zz_when_Fp16Ops_l571_19,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_4) begin
                        _zz_accum_fp_4 = {_zz_when_Fp16Ops_l571_19,31'h0};
                      end else begin
                        _zz_accum_fp_4 = {{_zz_when_Fp16Ops_l571_19,_zz__zz_accum_fp_4},_zz_accum_fp_4_1};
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

  assign when_Fp16Ops_l521_4 = (_zz_when_Fp16Ops_l521_8 != _zz_when_Fp16Ops_l521_9);
  assign _zz_when_Fp16Ops_l571_16 = {1'b1,accum_fp_4[22 : 0]};
  assign _zz_when_Fp16Ops_l571_17 = {1'b1,_zz_when_Fp16Ops_l534_8[22 : 0]};
  assign _zz_when_Fp16Ops_l571_18 = ((_zz_when_Fp16Ops_l560_16 < _zz_when_Fp16Ops_l560_17) || ((_zz_when_Fp16Ops_l560_17 == _zz_when_Fp16Ops_l560_16) && (_zz_when_Fp16Ops_l571_16 < _zz_when_Fp16Ops_l571_17)));
  assign _zz_when_Fp16Ops_l571_19 = (_zz_when_Fp16Ops_l571_18 ? _zz_when_Fp16Ops_l521_9 : _zz_when_Fp16Ops_l521_8);
  assign _zz_when_Fp16Ops_l560_18 = (_zz_when_Fp16Ops_l571_18 ? _zz_when_Fp16Ops_l560_17 : _zz_when_Fp16Ops_l560_16);
  assign _zz_when_Fp16Ops_l560_19 = (_zz_when_Fp16Ops_l560_18 - (_zz_when_Fp16Ops_l571_18 ? _zz_when_Fp16Ops_l560_16 : _zz_when_Fp16Ops_l560_17));
  assign _zz_when_Fp16Ops_l579_12 = {(_zz_when_Fp16Ops_l571_18 ? _zz_when_Fp16Ops_l571_17 : _zz_when_Fp16Ops_l571_16),2'b00};
  assign when_Fp16Ops_l560_4 = (8'h1a <= _zz_when_Fp16Ops_l560_19);
  always @(*) begin
    if(when_Fp16Ops_l560_4) begin
      _zz_when_Fp16Ops_l579_13 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_13 = ({(_zz_when_Fp16Ops_l571_18 ? _zz_when_Fp16Ops_l571_16 : _zz_when_Fp16Ops_l571_17),2'b00} >>> _zz_when_Fp16Ops_l560_19);
    end
  end

  assign when_Fp16Ops_l571_4 = (_zz_when_Fp16Ops_l571_19 != (_zz_when_Fp16Ops_l571_18 ? _zz_when_Fp16Ops_l521_8 : _zz_when_Fp16Ops_l521_9));
  always @(*) begin
    if(when_Fp16Ops_l571_4) begin
      _zz_when_Fp16Ops_l579_14 = (_zz__zz_when_Fp16Ops_l579_14 - _zz__zz_when_Fp16Ops_l579_14_1);
    end else begin
      _zz_when_Fp16Ops_l579_14 = (_zz__zz_when_Fp16Ops_l579_14_2 + _zz__zz_when_Fp16Ops_l579_14_3);
    end
  end

  assign when_Fp16Ops_l579_4 = (_zz_when_Fp16Ops_l579_14 == 27'h0);
  assign _zz_when_Fp16Ops_l609_44 = {21'd0, _zz_when_Fp16Ops_l579_14};
  assign _zz_when_Fp16Ops_l609_45 = _zz_when_Fp16Ops_l609_44[47 : 16];
  assign _zz_when_Fp16Ops_l609_46 = _zz_when_Fp16Ops_l609_45[31 : 16];
  assign _zz_when_Fp16Ops_l609_47 = (_zz_when_Fp16Ops_l609_46 == 16'h0);
  assign _zz_when_Fp16Ops_l331_116 = (_zz_when_Fp16Ops_l609_47 ? _zz_when_Fp16Ops_l609_45[15 : 0] : _zz_when_Fp16Ops_l609_46);
  assign _zz_when_Fp16Ops_l331_117 = _zz_when_Fp16Ops_l331_116[15 : 8];
  assign _zz_when_Fp16Ops_l331_118 = (_zz_when_Fp16Ops_l331_117 == 8'h0);
  assign _zz_when_Fp16Ops_l331_119 = (_zz_when_Fp16Ops_l331_118 ? _zz_when_Fp16Ops_l331_116[7 : 0] : _zz_when_Fp16Ops_l331_117);
  assign _zz_when_Fp16Ops_l331_120 = _zz_when_Fp16Ops_l331_119[7 : 4];
  assign _zz_when_Fp16Ops_l331_121 = (_zz_when_Fp16Ops_l331_120 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_122 = (_zz_when_Fp16Ops_l331_121 ? _zz_when_Fp16Ops_l331_119[3 : 0] : _zz_when_Fp16Ops_l331_120);
  assign when_Fp16Ops_l331_16 = _zz_when_Fp16Ops_l331_122[3];
  always @(*) begin
    if(when_Fp16Ops_l331_16) begin
      _zz_when_Fp16Ops_l609_48 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_16) begin
        _zz_when_Fp16Ops_l609_48 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_16) begin
          _zz_when_Fp16Ops_l609_48 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_16) begin
            _zz_when_Fp16Ops_l609_48 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_48 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_16 = _zz_when_Fp16Ops_l331_122[2];
  assign when_Fp16Ops_l335_16 = _zz_when_Fp16Ops_l331_122[1];
  assign when_Fp16Ops_l337_16 = _zz_when_Fp16Ops_l331_122[0];
  assign _zz_when_Fp16Ops_l609_49 = (_zz_when_Fp16Ops_l331_121 ? _zz__zz_when_Fp16Ops_l609_49 : _zz__zz_when_Fp16Ops_l609_49_2);
  assign _zz_when_Fp16Ops_l609_50 = (_zz_when_Fp16Ops_l331_118 ? _zz__zz_when_Fp16Ops_l609_50 : _zz__zz_when_Fp16Ops_l609_50_2);
  assign _zz_when_Fp16Ops_l331_123 = _zz_when_Fp16Ops_l609_44[15 : 0];
  assign _zz_when_Fp16Ops_l331_124 = _zz_when_Fp16Ops_l331_123[15 : 8];
  assign _zz_when_Fp16Ops_l609_51 = (_zz_when_Fp16Ops_l331_124 == 8'h0);
  assign _zz_when_Fp16Ops_l331_125 = (_zz_when_Fp16Ops_l609_51 ? _zz_when_Fp16Ops_l331_123[7 : 0] : _zz_when_Fp16Ops_l331_124);
  assign _zz_when_Fp16Ops_l331_126 = _zz_when_Fp16Ops_l331_125[7 : 4];
  assign _zz_when_Fp16Ops_l331_127 = (_zz_when_Fp16Ops_l331_126 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_128 = (_zz_when_Fp16Ops_l331_127 ? _zz_when_Fp16Ops_l331_125[3 : 0] : _zz_when_Fp16Ops_l331_126);
  assign when_Fp16Ops_l331_17 = _zz_when_Fp16Ops_l331_128[3];
  always @(*) begin
    if(when_Fp16Ops_l331_17) begin
      _zz_when_Fp16Ops_l609_52 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_17) begin
        _zz_when_Fp16Ops_l609_52 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_17) begin
          _zz_when_Fp16Ops_l609_52 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_17) begin
            _zz_when_Fp16Ops_l609_52 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_52 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_17 = _zz_when_Fp16Ops_l331_128[2];
  assign when_Fp16Ops_l335_17 = _zz_when_Fp16Ops_l331_128[1];
  assign when_Fp16Ops_l337_17 = _zz_when_Fp16Ops_l331_128[0];
  assign _zz_when_Fp16Ops_l609_53 = (_zz_when_Fp16Ops_l331_127 ? _zz__zz_when_Fp16Ops_l609_53 : _zz__zz_when_Fp16Ops_l609_53_2);
  assign _zz_when_Fp16Ops_l609_54 = (6'h2f - ((_zz_when_Fp16Ops_l609_45 == 32'h0) ? _zz__zz_when_Fp16Ops_l609_54 : (_zz_when_Fp16Ops_l609_47 ? _zz__zz_when_Fp16Ops_l609_54_6 : _zz__zz_when_Fp16Ops_l609_54_8)));
  assign when_Fp16Ops_l609_4 = (6'h19 < _zz_when_Fp16Ops_l609_54);
  always @(*) begin
    if(when_Fp16Ops_l609_4) begin
      _zz_when_Fp16Ops_l626_8 = (_zz_when_Fp16Ops_l579_14 >>> _zz__zz_when_Fp16Ops_l626_8);
    end else begin
      if(when_Fp16Ops_l611_4) begin
        _zz_when_Fp16Ops_l626_8 = (_zz_when_Fp16Ops_l579_14 <<< _zz__zz_when_Fp16Ops_l626_8_2);
      end else begin
        _zz_when_Fp16Ops_l626_8 = _zz_when_Fp16Ops_l579_14;
      end
    end
  end

  assign when_Fp16Ops_l611_4 = (_zz_when_Fp16Ops_l609_54 < 6'h19);
  assign _zz_when_Fp16Ops_l626_9 = (_zz__zz_when_Fp16Ops_l626_9 + _zz__zz_when_Fp16Ops_l626_9_2);
  assign when_Fp16Ops_l626_4 = _zz_when_Fp16Ops_l626_9[23];
  assign _zz_when_Fp16Ops_l632_4 = ($signed(_zz__zz_when_Fp16Ops_l632_4_1) + $signed(_zz__zz_when_Fp16Ops_l632_4_7));
  always @(*) begin
    if(when_Fp16Ops_l626_4) begin
      _zz_accum_fp_4_1 = 23'h0;
    end else begin
      _zz_accum_fp_4_1 = _zz_when_Fp16Ops_l626_9[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_4 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_4));
  assign when_Fp16Ops_l634_4 = ($signed(_zz_when_Fp16Ops_l632_4) <= $signed(10'h0));
  assign when_Fp16Ops_l520_4 = (when_Fp16Ops_l526_4 && when_Fp16Ops_l528_4);
  assign when_Fp16Ops_l530_4 = (when_Fp16Ops_l532_4 && when_Fp16Ops_l534_4);
  assign when_MacArrayV2_l264_5 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l80_55 = (activeBuf ? _zz__zz_when_Fp16Ops_l80_55 : _zz__zz_when_Fp16Ops_l80_55_1);
  assign _zz_when_Fp16Ops_l80_56 = (((_zz_when_Fp16Ops_l80_55[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_55[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_55[15],15'h0} : _zz_when_Fp16Ops_l80_55);
  assign _zz_when_Fp16Ops_l80_57 = (((act_fp16[14 : 10] == 5'h0) && (act_fp16[9 : 0] != 10'h0)) ? {act_fp16[15],15'h0} : act_fp16);
  assign _zz_when_Fp16Ops_l473_26 = (_zz_when_Fp16Ops_l80_56[15] ^ _zz_when_Fp16Ops_l80_57[15]);
  assign _zz_when_Fp16Ops_l82_52 = (_zz_when_Fp16Ops_l80_56[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_53 = (_zz_when_Fp16Ops_l80_57[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_54 = ((_zz_when_Fp16Ops_l80_56[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_56[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_55 = ((_zz_when_Fp16Ops_l80_57[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_57[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_13 = (((_zz_when_Fp16Ops_l80_56[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_56[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_57[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_57[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_13) begin
      _zz_when_Fp16Ops_l473_25 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_13) begin
        _zz_when_Fp16Ops_l473_25 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_13) begin
          _zz_when_Fp16Ops_l473_25 = {{_zz_when_Fp16Ops_l473_26,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_13) begin
            _zz_when_Fp16Ops_l473_25 = {_zz_when_Fp16Ops_l473_26,15'h0};
          end else begin
            if(when_Fp16Ops_l132_13) begin
              _zz_when_Fp16Ops_l473_25 = {{_zz_when_Fp16Ops_l473_26,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_13) begin
                _zz_when_Fp16Ops_l473_25 = {_zz_when_Fp16Ops_l473_26,15'h0};
              end else begin
                _zz_when_Fp16Ops_l473_25 = {{_zz_when_Fp16Ops_l473_26,_zz__zz_when_Fp16Ops_l473_25},_zz_when_Fp16Ops_l473_27};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l112_13 = ({1'b1,_zz_when_Fp16Ops_l80_56[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_57[9 : 0]});
  assign when_Fp16Ops_l112_13 = _zz_when_Fp16Ops_l112_13[21];
  always @(*) begin
    if(when_Fp16Ops_l112_13) begin
      _zz_when_Fp16Ops_l125_39 = _zz_when_Fp16Ops_l112_13[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l125_39 = _zz_when_Fp16Ops_l112_13[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l112_13) begin
      _zz_when_Fp16Ops_l125_40 = _zz_when_Fp16Ops_l112_13[10];
    end else begin
      _zz_when_Fp16Ops_l125_40 = _zz_when_Fp16Ops_l112_13[9];
    end
  end

  assign _zz_when_Fp16Ops_l125_41 = (_zz__zz_when_Fp16Ops_l125_41 + _zz__zz_when_Fp16Ops_l125_41_1);
  assign when_Fp16Ops_l125_13 = _zz_when_Fp16Ops_l125_41[10];
  assign _zz_when_Fp16Ops_l132_13 = ($signed(_zz__zz_when_Fp16Ops_l132_13_1) + $signed(_zz__zz_when_Fp16Ops_l132_13_13));
  always @(*) begin
    if(when_Fp16Ops_l125_13) begin
      _zz_when_Fp16Ops_l473_27 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l473_27 = _zz_when_Fp16Ops_l125_41[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_13 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_13));
  assign when_Fp16Ops_l134_13 = ($signed(_zz_when_Fp16Ops_l132_13) <= $signed(8'h0));
  assign when_Fp16Ops_l82_13 = ((_zz_when_Fp16Ops_l82_54 && _zz_when_Fp16Ops_l82_53) || (_zz_when_Fp16Ops_l82_52 && _zz_when_Fp16Ops_l82_55));
  assign when_Fp16Ops_l84_13 = (_zz_when_Fp16Ops_l82_54 || _zz_when_Fp16Ops_l82_55);
  assign when_Fp16Ops_l86_13 = (_zz_when_Fp16Ops_l82_52 || _zz_when_Fp16Ops_l82_53);
  assign _zz_when_Fp16Ops_l473_28 = (((_zz_when_Fp16Ops_l473_25[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l473_25[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l473_25[15],15'h0} : _zz_when_Fp16Ops_l473_25);
  assign _zz_when_Fp16Ops_l473_29 = _zz_when_Fp16Ops_l473_28[14 : 10];
  assign when_Fp16Ops_l473_5 = (_zz_when_Fp16Ops_l473_29 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_5) begin
      _zz_when_Fp16Ops_l534_11 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_5) begin
        _zz_when_Fp16Ops_l534_11 = 8'hff;
      end else begin
        _zz_when_Fp16Ops_l534_11 = (_zz__zz_when_Fp16Ops_l534_11 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_5 = (_zz_when_Fp16Ops_l473_29 == 5'h1f);
  assign _zz_when_Fp16Ops_l534_10 = {{_zz_when_Fp16Ops_l473_28[15],_zz_when_Fp16Ops_l534_11},{_zz_when_Fp16Ops_l473_28[9 : 0],13'h0}};
  assign _zz_when_Fp16Ops_l521_10 = accum_fp_5[31];
  assign _zz_when_Fp16Ops_l521_11 = _zz_when_Fp16Ops_l534_10[31];
  assign _zz_when_Fp16Ops_l560_20 = accum_fp_5[30 : 23];
  assign _zz_when_Fp16Ops_l560_21 = _zz_when_Fp16Ops_l534_10[30 : 23];
  assign when_Fp16Ops_l532_5 = (accum_fp_5[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_5 = (_zz_when_Fp16Ops_l534_10[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_5 = ((accum_fp_5[30 : 23] == 8'hff) && (accum_fp_5[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_5 = ((_zz_when_Fp16Ops_l534_10[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_10[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_5 = (((accum_fp_5[30 : 23] == 8'hff) && (accum_fp_5[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l534_10[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_10[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_5) begin
      _zz_accum_fp_5 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_5) begin
        if(when_Fp16Ops_l521_5) begin
          _zz_accum_fp_5 = 32'h7fc00000;
        end else begin
          _zz_accum_fp_5 = accum_fp_5;
        end
      end else begin
        if(when_Fp16Ops_l526_5) begin
          _zz_accum_fp_5 = accum_fp_5;
        end else begin
          if(when_Fp16Ops_l528_5) begin
            _zz_accum_fp_5 = _zz_when_Fp16Ops_l534_10;
          end else begin
            if(when_Fp16Ops_l530_5) begin
              _zz_accum_fp_5 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_5) begin
                _zz_accum_fp_5 = _zz_when_Fp16Ops_l534_10;
              end else begin
                if(when_Fp16Ops_l534_5) begin
                  _zz_accum_fp_5 = accum_fp_5;
                end else begin
                  if(when_Fp16Ops_l579_5) begin
                    _zz_accum_fp_5 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_5) begin
                      _zz_accum_fp_5 = {{_zz_when_Fp16Ops_l571_23,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_5) begin
                        _zz_accum_fp_5 = {_zz_when_Fp16Ops_l571_23,31'h0};
                      end else begin
                        _zz_accum_fp_5 = {{_zz_when_Fp16Ops_l571_23,_zz__zz_accum_fp_5},_zz_accum_fp_5_1};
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

  assign when_Fp16Ops_l521_5 = (_zz_when_Fp16Ops_l521_10 != _zz_when_Fp16Ops_l521_11);
  assign _zz_when_Fp16Ops_l571_20 = {1'b1,accum_fp_5[22 : 0]};
  assign _zz_when_Fp16Ops_l571_21 = {1'b1,_zz_when_Fp16Ops_l534_10[22 : 0]};
  assign _zz_when_Fp16Ops_l571_22 = ((_zz_when_Fp16Ops_l560_20 < _zz_when_Fp16Ops_l560_21) || ((_zz_when_Fp16Ops_l560_21 == _zz_when_Fp16Ops_l560_20) && (_zz_when_Fp16Ops_l571_20 < _zz_when_Fp16Ops_l571_21)));
  assign _zz_when_Fp16Ops_l571_23 = (_zz_when_Fp16Ops_l571_22 ? _zz_when_Fp16Ops_l521_11 : _zz_when_Fp16Ops_l521_10);
  assign _zz_when_Fp16Ops_l560_22 = (_zz_when_Fp16Ops_l571_22 ? _zz_when_Fp16Ops_l560_21 : _zz_when_Fp16Ops_l560_20);
  assign _zz_when_Fp16Ops_l560_23 = (_zz_when_Fp16Ops_l560_22 - (_zz_when_Fp16Ops_l571_22 ? _zz_when_Fp16Ops_l560_20 : _zz_when_Fp16Ops_l560_21));
  assign _zz_when_Fp16Ops_l579_15 = {(_zz_when_Fp16Ops_l571_22 ? _zz_when_Fp16Ops_l571_21 : _zz_when_Fp16Ops_l571_20),2'b00};
  assign when_Fp16Ops_l560_5 = (8'h1a <= _zz_when_Fp16Ops_l560_23);
  always @(*) begin
    if(when_Fp16Ops_l560_5) begin
      _zz_when_Fp16Ops_l579_16 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_16 = ({(_zz_when_Fp16Ops_l571_22 ? _zz_when_Fp16Ops_l571_20 : _zz_when_Fp16Ops_l571_21),2'b00} >>> _zz_when_Fp16Ops_l560_23);
    end
  end

  assign when_Fp16Ops_l571_5 = (_zz_when_Fp16Ops_l571_23 != (_zz_when_Fp16Ops_l571_22 ? _zz_when_Fp16Ops_l521_10 : _zz_when_Fp16Ops_l521_11));
  always @(*) begin
    if(when_Fp16Ops_l571_5) begin
      _zz_when_Fp16Ops_l579_17 = (_zz__zz_when_Fp16Ops_l579_17 - _zz__zz_when_Fp16Ops_l579_17_1);
    end else begin
      _zz_when_Fp16Ops_l579_17 = (_zz__zz_when_Fp16Ops_l579_17_2 + _zz__zz_when_Fp16Ops_l579_17_3);
    end
  end

  assign when_Fp16Ops_l579_5 = (_zz_when_Fp16Ops_l579_17 == 27'h0);
  assign _zz_when_Fp16Ops_l609_55 = {21'd0, _zz_when_Fp16Ops_l579_17};
  assign _zz_when_Fp16Ops_l609_56 = _zz_when_Fp16Ops_l609_55[47 : 16];
  assign _zz_when_Fp16Ops_l609_57 = _zz_when_Fp16Ops_l609_56[31 : 16];
  assign _zz_when_Fp16Ops_l609_58 = (_zz_when_Fp16Ops_l609_57 == 16'h0);
  assign _zz_when_Fp16Ops_l331_129 = (_zz_when_Fp16Ops_l609_58 ? _zz_when_Fp16Ops_l609_56[15 : 0] : _zz_when_Fp16Ops_l609_57);
  assign _zz_when_Fp16Ops_l331_130 = _zz_when_Fp16Ops_l331_129[15 : 8];
  assign _zz_when_Fp16Ops_l331_131 = (_zz_when_Fp16Ops_l331_130 == 8'h0);
  assign _zz_when_Fp16Ops_l331_132 = (_zz_when_Fp16Ops_l331_131 ? _zz_when_Fp16Ops_l331_129[7 : 0] : _zz_when_Fp16Ops_l331_130);
  assign _zz_when_Fp16Ops_l331_133 = _zz_when_Fp16Ops_l331_132[7 : 4];
  assign _zz_when_Fp16Ops_l331_134 = (_zz_when_Fp16Ops_l331_133 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_135 = (_zz_when_Fp16Ops_l331_134 ? _zz_when_Fp16Ops_l331_132[3 : 0] : _zz_when_Fp16Ops_l331_133);
  assign when_Fp16Ops_l331_18 = _zz_when_Fp16Ops_l331_135[3];
  always @(*) begin
    if(when_Fp16Ops_l331_18) begin
      _zz_when_Fp16Ops_l609_59 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_18) begin
        _zz_when_Fp16Ops_l609_59 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_18) begin
          _zz_when_Fp16Ops_l609_59 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_18) begin
            _zz_when_Fp16Ops_l609_59 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_59 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_18 = _zz_when_Fp16Ops_l331_135[2];
  assign when_Fp16Ops_l335_18 = _zz_when_Fp16Ops_l331_135[1];
  assign when_Fp16Ops_l337_18 = _zz_when_Fp16Ops_l331_135[0];
  assign _zz_when_Fp16Ops_l609_60 = (_zz_when_Fp16Ops_l331_134 ? _zz__zz_when_Fp16Ops_l609_60 : _zz__zz_when_Fp16Ops_l609_60_2);
  assign _zz_when_Fp16Ops_l609_61 = (_zz_when_Fp16Ops_l331_131 ? _zz__zz_when_Fp16Ops_l609_61 : _zz__zz_when_Fp16Ops_l609_61_2);
  assign _zz_when_Fp16Ops_l331_136 = _zz_when_Fp16Ops_l609_55[15 : 0];
  assign _zz_when_Fp16Ops_l331_137 = _zz_when_Fp16Ops_l331_136[15 : 8];
  assign _zz_when_Fp16Ops_l609_62 = (_zz_when_Fp16Ops_l331_137 == 8'h0);
  assign _zz_when_Fp16Ops_l331_138 = (_zz_when_Fp16Ops_l609_62 ? _zz_when_Fp16Ops_l331_136[7 : 0] : _zz_when_Fp16Ops_l331_137);
  assign _zz_when_Fp16Ops_l331_139 = _zz_when_Fp16Ops_l331_138[7 : 4];
  assign _zz_when_Fp16Ops_l331_140 = (_zz_when_Fp16Ops_l331_139 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_141 = (_zz_when_Fp16Ops_l331_140 ? _zz_when_Fp16Ops_l331_138[3 : 0] : _zz_when_Fp16Ops_l331_139);
  assign when_Fp16Ops_l331_19 = _zz_when_Fp16Ops_l331_141[3];
  always @(*) begin
    if(when_Fp16Ops_l331_19) begin
      _zz_when_Fp16Ops_l609_63 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_19) begin
        _zz_when_Fp16Ops_l609_63 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_19) begin
          _zz_when_Fp16Ops_l609_63 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_19) begin
            _zz_when_Fp16Ops_l609_63 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_63 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_19 = _zz_when_Fp16Ops_l331_141[2];
  assign when_Fp16Ops_l335_19 = _zz_when_Fp16Ops_l331_141[1];
  assign when_Fp16Ops_l337_19 = _zz_when_Fp16Ops_l331_141[0];
  assign _zz_when_Fp16Ops_l609_64 = (_zz_when_Fp16Ops_l331_140 ? _zz__zz_when_Fp16Ops_l609_64 : _zz__zz_when_Fp16Ops_l609_64_2);
  assign _zz_when_Fp16Ops_l609_65 = (6'h2f - ((_zz_when_Fp16Ops_l609_56 == 32'h0) ? _zz__zz_when_Fp16Ops_l609_65 : (_zz_when_Fp16Ops_l609_58 ? _zz__zz_when_Fp16Ops_l609_65_6 : _zz__zz_when_Fp16Ops_l609_65_8)));
  assign when_Fp16Ops_l609_5 = (6'h19 < _zz_when_Fp16Ops_l609_65);
  always @(*) begin
    if(when_Fp16Ops_l609_5) begin
      _zz_when_Fp16Ops_l626_10 = (_zz_when_Fp16Ops_l579_17 >>> _zz__zz_when_Fp16Ops_l626_10);
    end else begin
      if(when_Fp16Ops_l611_5) begin
        _zz_when_Fp16Ops_l626_10 = (_zz_when_Fp16Ops_l579_17 <<< _zz__zz_when_Fp16Ops_l626_10_2);
      end else begin
        _zz_when_Fp16Ops_l626_10 = _zz_when_Fp16Ops_l579_17;
      end
    end
  end

  assign when_Fp16Ops_l611_5 = (_zz_when_Fp16Ops_l609_65 < 6'h19);
  assign _zz_when_Fp16Ops_l626_11 = (_zz__zz_when_Fp16Ops_l626_11 + _zz__zz_when_Fp16Ops_l626_11_2);
  assign when_Fp16Ops_l626_5 = _zz_when_Fp16Ops_l626_11[23];
  assign _zz_when_Fp16Ops_l632_5 = ($signed(_zz__zz_when_Fp16Ops_l632_5_1) + $signed(_zz__zz_when_Fp16Ops_l632_5_7));
  always @(*) begin
    if(when_Fp16Ops_l626_5) begin
      _zz_accum_fp_5_1 = 23'h0;
    end else begin
      _zz_accum_fp_5_1 = _zz_when_Fp16Ops_l626_11[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_5 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_5));
  assign when_Fp16Ops_l634_5 = ($signed(_zz_when_Fp16Ops_l632_5) <= $signed(10'h0));
  assign when_Fp16Ops_l520_5 = (when_Fp16Ops_l526_5 && when_Fp16Ops_l528_5);
  assign when_Fp16Ops_l530_5 = (when_Fp16Ops_l532_5 && when_Fp16Ops_l534_5);
  assign when_MacArrayV2_l264_6 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l80_58 = (activeBuf ? _zz__zz_when_Fp16Ops_l80_58 : _zz__zz_when_Fp16Ops_l80_58_1);
  assign _zz_when_Fp16Ops_l80_59 = (((_zz_when_Fp16Ops_l80_58[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_58[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_58[15],15'h0} : _zz_when_Fp16Ops_l80_58);
  assign _zz_when_Fp16Ops_l80_60 = (((act_fp16[14 : 10] == 5'h0) && (act_fp16[9 : 0] != 10'h0)) ? {act_fp16[15],15'h0} : act_fp16);
  assign _zz_when_Fp16Ops_l473_31 = (_zz_when_Fp16Ops_l80_59[15] ^ _zz_when_Fp16Ops_l80_60[15]);
  assign _zz_when_Fp16Ops_l82_56 = (_zz_when_Fp16Ops_l80_59[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_57 = (_zz_when_Fp16Ops_l80_60[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_58 = ((_zz_when_Fp16Ops_l80_59[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_59[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_59 = ((_zz_when_Fp16Ops_l80_60[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_60[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_14 = (((_zz_when_Fp16Ops_l80_59[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_59[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_60[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_60[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_14) begin
      _zz_when_Fp16Ops_l473_30 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_14) begin
        _zz_when_Fp16Ops_l473_30 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_14) begin
          _zz_when_Fp16Ops_l473_30 = {{_zz_when_Fp16Ops_l473_31,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_14) begin
            _zz_when_Fp16Ops_l473_30 = {_zz_when_Fp16Ops_l473_31,15'h0};
          end else begin
            if(when_Fp16Ops_l132_14) begin
              _zz_when_Fp16Ops_l473_30 = {{_zz_when_Fp16Ops_l473_31,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_14) begin
                _zz_when_Fp16Ops_l473_30 = {_zz_when_Fp16Ops_l473_31,15'h0};
              end else begin
                _zz_when_Fp16Ops_l473_30 = {{_zz_when_Fp16Ops_l473_31,_zz__zz_when_Fp16Ops_l473_30},_zz_when_Fp16Ops_l473_32};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l112_14 = ({1'b1,_zz_when_Fp16Ops_l80_59[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_60[9 : 0]});
  assign when_Fp16Ops_l112_14 = _zz_when_Fp16Ops_l112_14[21];
  always @(*) begin
    if(when_Fp16Ops_l112_14) begin
      _zz_when_Fp16Ops_l125_42 = _zz_when_Fp16Ops_l112_14[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l125_42 = _zz_when_Fp16Ops_l112_14[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l112_14) begin
      _zz_when_Fp16Ops_l125_43 = _zz_when_Fp16Ops_l112_14[10];
    end else begin
      _zz_when_Fp16Ops_l125_43 = _zz_when_Fp16Ops_l112_14[9];
    end
  end

  assign _zz_when_Fp16Ops_l125_44 = (_zz__zz_when_Fp16Ops_l125_44 + _zz__zz_when_Fp16Ops_l125_44_1);
  assign when_Fp16Ops_l125_14 = _zz_when_Fp16Ops_l125_44[10];
  assign _zz_when_Fp16Ops_l132_14 = ($signed(_zz__zz_when_Fp16Ops_l132_14_1) + $signed(_zz__zz_when_Fp16Ops_l132_14_13));
  always @(*) begin
    if(when_Fp16Ops_l125_14) begin
      _zz_when_Fp16Ops_l473_32 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l473_32 = _zz_when_Fp16Ops_l125_44[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_14 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_14));
  assign when_Fp16Ops_l134_14 = ($signed(_zz_when_Fp16Ops_l132_14) <= $signed(8'h0));
  assign when_Fp16Ops_l82_14 = ((_zz_when_Fp16Ops_l82_58 && _zz_when_Fp16Ops_l82_57) || (_zz_when_Fp16Ops_l82_56 && _zz_when_Fp16Ops_l82_59));
  assign when_Fp16Ops_l84_14 = (_zz_when_Fp16Ops_l82_58 || _zz_when_Fp16Ops_l82_59);
  assign when_Fp16Ops_l86_14 = (_zz_when_Fp16Ops_l82_56 || _zz_when_Fp16Ops_l82_57);
  assign _zz_when_Fp16Ops_l473_33 = (((_zz_when_Fp16Ops_l473_30[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l473_30[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l473_30[15],15'h0} : _zz_when_Fp16Ops_l473_30);
  assign _zz_when_Fp16Ops_l473_34 = _zz_when_Fp16Ops_l473_33[14 : 10];
  assign when_Fp16Ops_l473_6 = (_zz_when_Fp16Ops_l473_34 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_6) begin
      _zz_when_Fp16Ops_l534_13 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_6) begin
        _zz_when_Fp16Ops_l534_13 = 8'hff;
      end else begin
        _zz_when_Fp16Ops_l534_13 = (_zz__zz_when_Fp16Ops_l534_13 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_6 = (_zz_when_Fp16Ops_l473_34 == 5'h1f);
  assign _zz_when_Fp16Ops_l534_12 = {{_zz_when_Fp16Ops_l473_33[15],_zz_when_Fp16Ops_l534_13},{_zz_when_Fp16Ops_l473_33[9 : 0],13'h0}};
  assign _zz_when_Fp16Ops_l521_12 = accum_fp_6[31];
  assign _zz_when_Fp16Ops_l521_13 = _zz_when_Fp16Ops_l534_12[31];
  assign _zz_when_Fp16Ops_l560_24 = accum_fp_6[30 : 23];
  assign _zz_when_Fp16Ops_l560_25 = _zz_when_Fp16Ops_l534_12[30 : 23];
  assign when_Fp16Ops_l532_6 = (accum_fp_6[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_6 = (_zz_when_Fp16Ops_l534_12[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_6 = ((accum_fp_6[30 : 23] == 8'hff) && (accum_fp_6[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_6 = ((_zz_when_Fp16Ops_l534_12[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_12[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_6 = (((accum_fp_6[30 : 23] == 8'hff) && (accum_fp_6[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l534_12[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_12[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_6) begin
      _zz_accum_fp_6 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_6) begin
        if(when_Fp16Ops_l521_6) begin
          _zz_accum_fp_6 = 32'h7fc00000;
        end else begin
          _zz_accum_fp_6 = accum_fp_6;
        end
      end else begin
        if(when_Fp16Ops_l526_6) begin
          _zz_accum_fp_6 = accum_fp_6;
        end else begin
          if(when_Fp16Ops_l528_6) begin
            _zz_accum_fp_6 = _zz_when_Fp16Ops_l534_12;
          end else begin
            if(when_Fp16Ops_l530_6) begin
              _zz_accum_fp_6 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_6) begin
                _zz_accum_fp_6 = _zz_when_Fp16Ops_l534_12;
              end else begin
                if(when_Fp16Ops_l534_6) begin
                  _zz_accum_fp_6 = accum_fp_6;
                end else begin
                  if(when_Fp16Ops_l579_6) begin
                    _zz_accum_fp_6 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_6) begin
                      _zz_accum_fp_6 = {{_zz_when_Fp16Ops_l571_27,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_6) begin
                        _zz_accum_fp_6 = {_zz_when_Fp16Ops_l571_27,31'h0};
                      end else begin
                        _zz_accum_fp_6 = {{_zz_when_Fp16Ops_l571_27,_zz__zz_accum_fp_6},_zz_accum_fp_6_1};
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

  assign when_Fp16Ops_l521_6 = (_zz_when_Fp16Ops_l521_12 != _zz_when_Fp16Ops_l521_13);
  assign _zz_when_Fp16Ops_l571_24 = {1'b1,accum_fp_6[22 : 0]};
  assign _zz_when_Fp16Ops_l571_25 = {1'b1,_zz_when_Fp16Ops_l534_12[22 : 0]};
  assign _zz_when_Fp16Ops_l571_26 = ((_zz_when_Fp16Ops_l560_24 < _zz_when_Fp16Ops_l560_25) || ((_zz_when_Fp16Ops_l560_25 == _zz_when_Fp16Ops_l560_24) && (_zz_when_Fp16Ops_l571_24 < _zz_when_Fp16Ops_l571_25)));
  assign _zz_when_Fp16Ops_l571_27 = (_zz_when_Fp16Ops_l571_26 ? _zz_when_Fp16Ops_l521_13 : _zz_when_Fp16Ops_l521_12);
  assign _zz_when_Fp16Ops_l560_26 = (_zz_when_Fp16Ops_l571_26 ? _zz_when_Fp16Ops_l560_25 : _zz_when_Fp16Ops_l560_24);
  assign _zz_when_Fp16Ops_l560_27 = (_zz_when_Fp16Ops_l560_26 - (_zz_when_Fp16Ops_l571_26 ? _zz_when_Fp16Ops_l560_24 : _zz_when_Fp16Ops_l560_25));
  assign _zz_when_Fp16Ops_l579_18 = {(_zz_when_Fp16Ops_l571_26 ? _zz_when_Fp16Ops_l571_25 : _zz_when_Fp16Ops_l571_24),2'b00};
  assign when_Fp16Ops_l560_6 = (8'h1a <= _zz_when_Fp16Ops_l560_27);
  always @(*) begin
    if(when_Fp16Ops_l560_6) begin
      _zz_when_Fp16Ops_l579_19 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_19 = ({(_zz_when_Fp16Ops_l571_26 ? _zz_when_Fp16Ops_l571_24 : _zz_when_Fp16Ops_l571_25),2'b00} >>> _zz_when_Fp16Ops_l560_27);
    end
  end

  assign when_Fp16Ops_l571_6 = (_zz_when_Fp16Ops_l571_27 != (_zz_when_Fp16Ops_l571_26 ? _zz_when_Fp16Ops_l521_12 : _zz_when_Fp16Ops_l521_13));
  always @(*) begin
    if(when_Fp16Ops_l571_6) begin
      _zz_when_Fp16Ops_l579_20 = (_zz__zz_when_Fp16Ops_l579_20 - _zz__zz_when_Fp16Ops_l579_20_1);
    end else begin
      _zz_when_Fp16Ops_l579_20 = (_zz__zz_when_Fp16Ops_l579_20_2 + _zz__zz_when_Fp16Ops_l579_20_3);
    end
  end

  assign when_Fp16Ops_l579_6 = (_zz_when_Fp16Ops_l579_20 == 27'h0);
  assign _zz_when_Fp16Ops_l609_66 = {21'd0, _zz_when_Fp16Ops_l579_20};
  assign _zz_when_Fp16Ops_l609_67 = _zz_when_Fp16Ops_l609_66[47 : 16];
  assign _zz_when_Fp16Ops_l609_68 = _zz_when_Fp16Ops_l609_67[31 : 16];
  assign _zz_when_Fp16Ops_l609_69 = (_zz_when_Fp16Ops_l609_68 == 16'h0);
  assign _zz_when_Fp16Ops_l331_142 = (_zz_when_Fp16Ops_l609_69 ? _zz_when_Fp16Ops_l609_67[15 : 0] : _zz_when_Fp16Ops_l609_68);
  assign _zz_when_Fp16Ops_l331_143 = _zz_when_Fp16Ops_l331_142[15 : 8];
  assign _zz_when_Fp16Ops_l331_144 = (_zz_when_Fp16Ops_l331_143 == 8'h0);
  assign _zz_when_Fp16Ops_l331_145 = (_zz_when_Fp16Ops_l331_144 ? _zz_when_Fp16Ops_l331_142[7 : 0] : _zz_when_Fp16Ops_l331_143);
  assign _zz_when_Fp16Ops_l331_146 = _zz_when_Fp16Ops_l331_145[7 : 4];
  assign _zz_when_Fp16Ops_l331_147 = (_zz_when_Fp16Ops_l331_146 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_148 = (_zz_when_Fp16Ops_l331_147 ? _zz_when_Fp16Ops_l331_145[3 : 0] : _zz_when_Fp16Ops_l331_146);
  assign when_Fp16Ops_l331_20 = _zz_when_Fp16Ops_l331_148[3];
  always @(*) begin
    if(when_Fp16Ops_l331_20) begin
      _zz_when_Fp16Ops_l609_70 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_20) begin
        _zz_when_Fp16Ops_l609_70 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_20) begin
          _zz_when_Fp16Ops_l609_70 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_20) begin
            _zz_when_Fp16Ops_l609_70 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_70 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_20 = _zz_when_Fp16Ops_l331_148[2];
  assign when_Fp16Ops_l335_20 = _zz_when_Fp16Ops_l331_148[1];
  assign when_Fp16Ops_l337_20 = _zz_when_Fp16Ops_l331_148[0];
  assign _zz_when_Fp16Ops_l609_71 = (_zz_when_Fp16Ops_l331_147 ? _zz__zz_when_Fp16Ops_l609_71 : _zz__zz_when_Fp16Ops_l609_71_2);
  assign _zz_when_Fp16Ops_l609_72 = (_zz_when_Fp16Ops_l331_144 ? _zz__zz_when_Fp16Ops_l609_72 : _zz__zz_when_Fp16Ops_l609_72_2);
  assign _zz_when_Fp16Ops_l331_149 = _zz_when_Fp16Ops_l609_66[15 : 0];
  assign _zz_when_Fp16Ops_l331_150 = _zz_when_Fp16Ops_l331_149[15 : 8];
  assign _zz_when_Fp16Ops_l609_73 = (_zz_when_Fp16Ops_l331_150 == 8'h0);
  assign _zz_when_Fp16Ops_l331_151 = (_zz_when_Fp16Ops_l609_73 ? _zz_when_Fp16Ops_l331_149[7 : 0] : _zz_when_Fp16Ops_l331_150);
  assign _zz_when_Fp16Ops_l331_152 = _zz_when_Fp16Ops_l331_151[7 : 4];
  assign _zz_when_Fp16Ops_l331_153 = (_zz_when_Fp16Ops_l331_152 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_154 = (_zz_when_Fp16Ops_l331_153 ? _zz_when_Fp16Ops_l331_151[3 : 0] : _zz_when_Fp16Ops_l331_152);
  assign when_Fp16Ops_l331_21 = _zz_when_Fp16Ops_l331_154[3];
  always @(*) begin
    if(when_Fp16Ops_l331_21) begin
      _zz_when_Fp16Ops_l609_74 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_21) begin
        _zz_when_Fp16Ops_l609_74 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_21) begin
          _zz_when_Fp16Ops_l609_74 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_21) begin
            _zz_when_Fp16Ops_l609_74 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_74 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_21 = _zz_when_Fp16Ops_l331_154[2];
  assign when_Fp16Ops_l335_21 = _zz_when_Fp16Ops_l331_154[1];
  assign when_Fp16Ops_l337_21 = _zz_when_Fp16Ops_l331_154[0];
  assign _zz_when_Fp16Ops_l609_75 = (_zz_when_Fp16Ops_l331_153 ? _zz__zz_when_Fp16Ops_l609_75 : _zz__zz_when_Fp16Ops_l609_75_2);
  assign _zz_when_Fp16Ops_l609_76 = (6'h2f - ((_zz_when_Fp16Ops_l609_67 == 32'h0) ? _zz__zz_when_Fp16Ops_l609_76 : (_zz_when_Fp16Ops_l609_69 ? _zz__zz_when_Fp16Ops_l609_76_6 : _zz__zz_when_Fp16Ops_l609_76_8)));
  assign when_Fp16Ops_l609_6 = (6'h19 < _zz_when_Fp16Ops_l609_76);
  always @(*) begin
    if(when_Fp16Ops_l609_6) begin
      _zz_when_Fp16Ops_l626_12 = (_zz_when_Fp16Ops_l579_20 >>> _zz__zz_when_Fp16Ops_l626_12);
    end else begin
      if(when_Fp16Ops_l611_6) begin
        _zz_when_Fp16Ops_l626_12 = (_zz_when_Fp16Ops_l579_20 <<< _zz__zz_when_Fp16Ops_l626_12_2);
      end else begin
        _zz_when_Fp16Ops_l626_12 = _zz_when_Fp16Ops_l579_20;
      end
    end
  end

  assign when_Fp16Ops_l611_6 = (_zz_when_Fp16Ops_l609_76 < 6'h19);
  assign _zz_when_Fp16Ops_l626_13 = (_zz__zz_when_Fp16Ops_l626_13 + _zz__zz_when_Fp16Ops_l626_13_2);
  assign when_Fp16Ops_l626_6 = _zz_when_Fp16Ops_l626_13[23];
  assign _zz_when_Fp16Ops_l632_6 = ($signed(_zz__zz_when_Fp16Ops_l632_6_1) + $signed(_zz__zz_when_Fp16Ops_l632_6_7));
  always @(*) begin
    if(when_Fp16Ops_l626_6) begin
      _zz_accum_fp_6_1 = 23'h0;
    end else begin
      _zz_accum_fp_6_1 = _zz_when_Fp16Ops_l626_13[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_6 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_6));
  assign when_Fp16Ops_l634_6 = ($signed(_zz_when_Fp16Ops_l632_6) <= $signed(10'h0));
  assign when_Fp16Ops_l520_6 = (when_Fp16Ops_l526_6 && when_Fp16Ops_l528_6);
  assign when_Fp16Ops_l530_6 = (when_Fp16Ops_l532_6 && when_Fp16Ops_l534_6);
  assign when_MacArrayV2_l264_7 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l80_61 = (activeBuf ? _zz__zz_when_Fp16Ops_l80_61 : _zz__zz_when_Fp16Ops_l80_61_1);
  assign _zz_when_Fp16Ops_l80_62 = (((_zz_when_Fp16Ops_l80_61[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_61[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_61[15],15'h0} : _zz_when_Fp16Ops_l80_61);
  assign _zz_when_Fp16Ops_l80_63 = (((act_fp16[14 : 10] == 5'h0) && (act_fp16[9 : 0] != 10'h0)) ? {act_fp16[15],15'h0} : act_fp16);
  assign _zz_when_Fp16Ops_l473_36 = (_zz_when_Fp16Ops_l80_62[15] ^ _zz_when_Fp16Ops_l80_63[15]);
  assign _zz_when_Fp16Ops_l82_60 = (_zz_when_Fp16Ops_l80_62[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_61 = (_zz_when_Fp16Ops_l80_63[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_62 = ((_zz_when_Fp16Ops_l80_62[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_62[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_63 = ((_zz_when_Fp16Ops_l80_63[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_63[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_15 = (((_zz_when_Fp16Ops_l80_62[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_62[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_63[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_63[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_15) begin
      _zz_when_Fp16Ops_l473_35 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_15) begin
        _zz_when_Fp16Ops_l473_35 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_15) begin
          _zz_when_Fp16Ops_l473_35 = {{_zz_when_Fp16Ops_l473_36,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_15) begin
            _zz_when_Fp16Ops_l473_35 = {_zz_when_Fp16Ops_l473_36,15'h0};
          end else begin
            if(when_Fp16Ops_l132_15) begin
              _zz_when_Fp16Ops_l473_35 = {{_zz_when_Fp16Ops_l473_36,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_15) begin
                _zz_when_Fp16Ops_l473_35 = {_zz_when_Fp16Ops_l473_36,15'h0};
              end else begin
                _zz_when_Fp16Ops_l473_35 = {{_zz_when_Fp16Ops_l473_36,_zz__zz_when_Fp16Ops_l473_35},_zz_when_Fp16Ops_l473_37};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l112_15 = ({1'b1,_zz_when_Fp16Ops_l80_62[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_63[9 : 0]});
  assign when_Fp16Ops_l112_15 = _zz_when_Fp16Ops_l112_15[21];
  always @(*) begin
    if(when_Fp16Ops_l112_15) begin
      _zz_when_Fp16Ops_l125_45 = _zz_when_Fp16Ops_l112_15[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l125_45 = _zz_when_Fp16Ops_l112_15[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l112_15) begin
      _zz_when_Fp16Ops_l125_46 = _zz_when_Fp16Ops_l112_15[10];
    end else begin
      _zz_when_Fp16Ops_l125_46 = _zz_when_Fp16Ops_l112_15[9];
    end
  end

  assign _zz_when_Fp16Ops_l125_47 = (_zz__zz_when_Fp16Ops_l125_47 + _zz__zz_when_Fp16Ops_l125_47_1);
  assign when_Fp16Ops_l125_15 = _zz_when_Fp16Ops_l125_47[10];
  assign _zz_when_Fp16Ops_l132_15 = ($signed(_zz__zz_when_Fp16Ops_l132_15) + $signed(_zz__zz_when_Fp16Ops_l132_15_12));
  always @(*) begin
    if(when_Fp16Ops_l125_15) begin
      _zz_when_Fp16Ops_l473_37 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l473_37 = _zz_when_Fp16Ops_l125_47[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_15 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_15));
  assign when_Fp16Ops_l134_15 = ($signed(_zz_when_Fp16Ops_l132_15) <= $signed(8'h0));
  assign when_Fp16Ops_l82_15 = ((_zz_when_Fp16Ops_l82_62 && _zz_when_Fp16Ops_l82_61) || (_zz_when_Fp16Ops_l82_60 && _zz_when_Fp16Ops_l82_63));
  assign when_Fp16Ops_l84_15 = (_zz_when_Fp16Ops_l82_62 || _zz_when_Fp16Ops_l82_63);
  assign when_Fp16Ops_l86_15 = (_zz_when_Fp16Ops_l82_60 || _zz_when_Fp16Ops_l82_61);
  assign _zz_when_Fp16Ops_l473_38 = (((_zz_when_Fp16Ops_l473_35[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l473_35[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l473_35[15],15'h0} : _zz_when_Fp16Ops_l473_35);
  assign _zz_when_Fp16Ops_l473_39 = _zz_when_Fp16Ops_l473_38[14 : 10];
  assign when_Fp16Ops_l473_7 = (_zz_when_Fp16Ops_l473_39 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_7) begin
      _zz_when_Fp16Ops_l534_15 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_7) begin
        _zz_when_Fp16Ops_l534_15 = 8'hff;
      end else begin
        _zz_when_Fp16Ops_l534_15 = (_zz__zz_when_Fp16Ops_l534_15 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_7 = (_zz_when_Fp16Ops_l473_39 == 5'h1f);
  assign _zz_when_Fp16Ops_l534_14 = {{_zz_when_Fp16Ops_l473_38[15],_zz_when_Fp16Ops_l534_15},{_zz_when_Fp16Ops_l473_38[9 : 0],13'h0}};
  assign _zz_when_Fp16Ops_l521_14 = accum_fp_7[31];
  assign _zz_when_Fp16Ops_l521_15 = _zz_when_Fp16Ops_l534_14[31];
  assign _zz_when_Fp16Ops_l560_28 = accum_fp_7[30 : 23];
  assign _zz_when_Fp16Ops_l560_29 = _zz_when_Fp16Ops_l534_14[30 : 23];
  assign when_Fp16Ops_l532_7 = (accum_fp_7[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_7 = (_zz_when_Fp16Ops_l534_14[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_7 = ((accum_fp_7[30 : 23] == 8'hff) && (accum_fp_7[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_7 = ((_zz_when_Fp16Ops_l534_14[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_14[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_7 = (((accum_fp_7[30 : 23] == 8'hff) && (accum_fp_7[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l534_14[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_14[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_7) begin
      _zz_accum_fp_7 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_7) begin
        if(when_Fp16Ops_l521_7) begin
          _zz_accum_fp_7 = 32'h7fc00000;
        end else begin
          _zz_accum_fp_7 = accum_fp_7;
        end
      end else begin
        if(when_Fp16Ops_l526_7) begin
          _zz_accum_fp_7 = accum_fp_7;
        end else begin
          if(when_Fp16Ops_l528_7) begin
            _zz_accum_fp_7 = _zz_when_Fp16Ops_l534_14;
          end else begin
            if(when_Fp16Ops_l530_7) begin
              _zz_accum_fp_7 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_7) begin
                _zz_accum_fp_7 = _zz_when_Fp16Ops_l534_14;
              end else begin
                if(when_Fp16Ops_l534_7) begin
                  _zz_accum_fp_7 = accum_fp_7;
                end else begin
                  if(when_Fp16Ops_l579_7) begin
                    _zz_accum_fp_7 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_7) begin
                      _zz_accum_fp_7 = {{_zz_when_Fp16Ops_l571_31,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_7) begin
                        _zz_accum_fp_7 = {_zz_when_Fp16Ops_l571_31,31'h0};
                      end else begin
                        _zz_accum_fp_7 = {{_zz_when_Fp16Ops_l571_31,_zz__zz_accum_fp_7},_zz_accum_fp_7_1};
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

  assign when_Fp16Ops_l521_7 = (_zz_when_Fp16Ops_l521_14 != _zz_when_Fp16Ops_l521_15);
  assign _zz_when_Fp16Ops_l571_28 = {1'b1,accum_fp_7[22 : 0]};
  assign _zz_when_Fp16Ops_l571_29 = {1'b1,_zz_when_Fp16Ops_l534_14[22 : 0]};
  assign _zz_when_Fp16Ops_l571_30 = ((_zz_when_Fp16Ops_l560_28 < _zz_when_Fp16Ops_l560_29) || ((_zz_when_Fp16Ops_l560_29 == _zz_when_Fp16Ops_l560_28) && (_zz_when_Fp16Ops_l571_28 < _zz_when_Fp16Ops_l571_29)));
  assign _zz_when_Fp16Ops_l571_31 = (_zz_when_Fp16Ops_l571_30 ? _zz_when_Fp16Ops_l521_15 : _zz_when_Fp16Ops_l521_14);
  assign _zz_when_Fp16Ops_l560_30 = (_zz_when_Fp16Ops_l571_30 ? _zz_when_Fp16Ops_l560_29 : _zz_when_Fp16Ops_l560_28);
  assign _zz_when_Fp16Ops_l560_31 = (_zz_when_Fp16Ops_l560_30 - (_zz_when_Fp16Ops_l571_30 ? _zz_when_Fp16Ops_l560_28 : _zz_when_Fp16Ops_l560_29));
  assign _zz_when_Fp16Ops_l579_21 = {(_zz_when_Fp16Ops_l571_30 ? _zz_when_Fp16Ops_l571_29 : _zz_when_Fp16Ops_l571_28),2'b00};
  assign when_Fp16Ops_l560_7 = (8'h1a <= _zz_when_Fp16Ops_l560_31);
  always @(*) begin
    if(when_Fp16Ops_l560_7) begin
      _zz_when_Fp16Ops_l579_22 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_22 = ({(_zz_when_Fp16Ops_l571_30 ? _zz_when_Fp16Ops_l571_28 : _zz_when_Fp16Ops_l571_29),2'b00} >>> _zz_when_Fp16Ops_l560_31);
    end
  end

  assign when_Fp16Ops_l571_7 = (_zz_when_Fp16Ops_l571_31 != (_zz_when_Fp16Ops_l571_30 ? _zz_when_Fp16Ops_l521_14 : _zz_when_Fp16Ops_l521_15));
  always @(*) begin
    if(when_Fp16Ops_l571_7) begin
      _zz_when_Fp16Ops_l579_23 = (_zz__zz_when_Fp16Ops_l579_23 - _zz__zz_when_Fp16Ops_l579_23_1);
    end else begin
      _zz_when_Fp16Ops_l579_23 = (_zz__zz_when_Fp16Ops_l579_23_2 + _zz__zz_when_Fp16Ops_l579_23_3);
    end
  end

  assign when_Fp16Ops_l579_7 = (_zz_when_Fp16Ops_l579_23 == 27'h0);
  assign _zz_when_Fp16Ops_l609_77 = {21'd0, _zz_when_Fp16Ops_l579_23};
  assign _zz_when_Fp16Ops_l609_78 = _zz_when_Fp16Ops_l609_77[47 : 16];
  assign _zz_when_Fp16Ops_l609_79 = _zz_when_Fp16Ops_l609_78[31 : 16];
  assign _zz_when_Fp16Ops_l609_80 = (_zz_when_Fp16Ops_l609_79 == 16'h0);
  assign _zz_when_Fp16Ops_l331_155 = (_zz_when_Fp16Ops_l609_80 ? _zz_when_Fp16Ops_l609_78[15 : 0] : _zz_when_Fp16Ops_l609_79);
  assign _zz_when_Fp16Ops_l331_156 = _zz_when_Fp16Ops_l331_155[15 : 8];
  assign _zz_when_Fp16Ops_l331_157 = (_zz_when_Fp16Ops_l331_156 == 8'h0);
  assign _zz_when_Fp16Ops_l331_158 = (_zz_when_Fp16Ops_l331_157 ? _zz_when_Fp16Ops_l331_155[7 : 0] : _zz_when_Fp16Ops_l331_156);
  assign _zz_when_Fp16Ops_l331_159 = _zz_when_Fp16Ops_l331_158[7 : 4];
  assign _zz_when_Fp16Ops_l331_160 = (_zz_when_Fp16Ops_l331_159 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_161 = (_zz_when_Fp16Ops_l331_160 ? _zz_when_Fp16Ops_l331_158[3 : 0] : _zz_when_Fp16Ops_l331_159);
  assign when_Fp16Ops_l331_22 = _zz_when_Fp16Ops_l331_161[3];
  always @(*) begin
    if(when_Fp16Ops_l331_22) begin
      _zz_when_Fp16Ops_l609_81 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_22) begin
        _zz_when_Fp16Ops_l609_81 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_22) begin
          _zz_when_Fp16Ops_l609_81 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_22) begin
            _zz_when_Fp16Ops_l609_81 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_81 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_22 = _zz_when_Fp16Ops_l331_161[2];
  assign when_Fp16Ops_l335_22 = _zz_when_Fp16Ops_l331_161[1];
  assign when_Fp16Ops_l337_22 = _zz_when_Fp16Ops_l331_161[0];
  assign _zz_when_Fp16Ops_l609_82 = (_zz_when_Fp16Ops_l331_160 ? _zz__zz_when_Fp16Ops_l609_82 : _zz__zz_when_Fp16Ops_l609_82_2);
  assign _zz_when_Fp16Ops_l609_83 = (_zz_when_Fp16Ops_l331_157 ? _zz__zz_when_Fp16Ops_l609_83 : _zz__zz_when_Fp16Ops_l609_83_2);
  assign _zz_when_Fp16Ops_l331_162 = _zz_when_Fp16Ops_l609_77[15 : 0];
  assign _zz_when_Fp16Ops_l331_163 = _zz_when_Fp16Ops_l331_162[15 : 8];
  assign _zz_when_Fp16Ops_l609_84 = (_zz_when_Fp16Ops_l331_163 == 8'h0);
  assign _zz_when_Fp16Ops_l331_164 = (_zz_when_Fp16Ops_l609_84 ? _zz_when_Fp16Ops_l331_162[7 : 0] : _zz_when_Fp16Ops_l331_163);
  assign _zz_when_Fp16Ops_l331_165 = _zz_when_Fp16Ops_l331_164[7 : 4];
  assign _zz_when_Fp16Ops_l331_166 = (_zz_when_Fp16Ops_l331_165 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_167 = (_zz_when_Fp16Ops_l331_166 ? _zz_when_Fp16Ops_l331_164[3 : 0] : _zz_when_Fp16Ops_l331_165);
  assign when_Fp16Ops_l331_23 = _zz_when_Fp16Ops_l331_167[3];
  always @(*) begin
    if(when_Fp16Ops_l331_23) begin
      _zz_when_Fp16Ops_l609_85 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_23) begin
        _zz_when_Fp16Ops_l609_85 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_23) begin
          _zz_when_Fp16Ops_l609_85 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_23) begin
            _zz_when_Fp16Ops_l609_85 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_85 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_23 = _zz_when_Fp16Ops_l331_167[2];
  assign when_Fp16Ops_l335_23 = _zz_when_Fp16Ops_l331_167[1];
  assign when_Fp16Ops_l337_23 = _zz_when_Fp16Ops_l331_167[0];
  assign _zz_when_Fp16Ops_l609_86 = (_zz_when_Fp16Ops_l331_166 ? _zz__zz_when_Fp16Ops_l609_86 : _zz__zz_when_Fp16Ops_l609_86_2);
  assign _zz_when_Fp16Ops_l609_87 = (6'h2f - ((_zz_when_Fp16Ops_l609_78 == 32'h0) ? _zz__zz_when_Fp16Ops_l609_87 : (_zz_when_Fp16Ops_l609_80 ? _zz__zz_when_Fp16Ops_l609_87_6 : _zz__zz_when_Fp16Ops_l609_87_8)));
  assign when_Fp16Ops_l609_7 = (6'h19 < _zz_when_Fp16Ops_l609_87);
  always @(*) begin
    if(when_Fp16Ops_l609_7) begin
      _zz_when_Fp16Ops_l626_14 = (_zz_when_Fp16Ops_l579_23 >>> _zz__zz_when_Fp16Ops_l626_14);
    end else begin
      if(when_Fp16Ops_l611_7) begin
        _zz_when_Fp16Ops_l626_14 = (_zz_when_Fp16Ops_l579_23 <<< _zz__zz_when_Fp16Ops_l626_14_2);
      end else begin
        _zz_when_Fp16Ops_l626_14 = _zz_when_Fp16Ops_l579_23;
      end
    end
  end

  assign when_Fp16Ops_l611_7 = (_zz_when_Fp16Ops_l609_87 < 6'h19);
  assign _zz_when_Fp16Ops_l626_15 = (_zz__zz_when_Fp16Ops_l626_15 + _zz__zz_when_Fp16Ops_l626_15_2);
  assign when_Fp16Ops_l626_7 = _zz_when_Fp16Ops_l626_15[23];
  assign _zz_when_Fp16Ops_l632_7 = ($signed(_zz__zz_when_Fp16Ops_l632_7_1) + $signed(_zz__zz_when_Fp16Ops_l632_7_7));
  always @(*) begin
    if(when_Fp16Ops_l626_7) begin
      _zz_accum_fp_7_1 = 23'h0;
    end else begin
      _zz_accum_fp_7_1 = _zz_when_Fp16Ops_l626_15[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_7 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_7));
  assign when_Fp16Ops_l634_7 = ($signed(_zz_when_Fp16Ops_l632_7) <= $signed(10'h0));
  assign when_Fp16Ops_l520_7 = (when_Fp16Ops_l526_7 && when_Fp16Ops_l528_7);
  assign when_Fp16Ops_l530_7 = (when_Fp16Ops_l532_7 && when_Fp16Ops_l534_7);
  assign when_MacArrayV2_l279 = (colCnt == 3'b111);
  assign when_MacArrayV2_l282 = (14'h0 < kRemain);
  assign when_MacArrayV2_l311 = (lat_mode == MODE_FP16);
  assign _zz_result_raw_reg_0_1 = accum_fp_0[31];
  assign _zz_when_Fp16Ops_l665 = accum_fp_0[30 : 23];
  assign _zz_when_Fp16Ops_l682 = accum_fp_0[22 : 0];
  assign when_Fp16Ops_l659 = ((accum_fp_0[30 : 23] == 8'hff) && (accum_fp_0[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659) begin
      _zz_result_raw_reg_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661) begin
        _zz_result_raw_reg_0 = {{_zz_result_raw_reg_0_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663) begin
          _zz_result_raw_reg_0 = {_zz_result_raw_reg_0_1,15'h0};
        end else begin
          if(when_Fp16Ops_l665) begin
            _zz_result_raw_reg_0 = {_zz_result_raw_reg_0_1,15'h0};
          end else begin
            if(when_Fp16Ops_l688) begin
              _zz_result_raw_reg_0 = {{_zz_result_raw_reg_0_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691) begin
                _zz_result_raw_reg_0 = {_zz_result_raw_reg_0_1,15'h0};
              end else begin
                _zz_result_raw_reg_0 = {{_zz_result_raw_reg_0_1,_zz__zz_result_raw_reg_0},_zz_result_raw_reg_0_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l682_1 = (_zz__zz_when_Fp16Ops_l682_1 + _zz__zz_when_Fp16Ops_l682_1_2);
  assign when_Fp16Ops_l682 = _zz_when_Fp16Ops_l682_1[10];
  assign _zz_when_Fp16Ops_l688 = ($signed(_zz__zz_when_Fp16Ops_l688) + $signed(_zz__zz_when_Fp16Ops_l688_3));
  always @(*) begin
    if(when_Fp16Ops_l682) begin
      _zz_result_raw_reg_0_2 = 10'h0;
    end else begin
      _zz_result_raw_reg_0_2 = _zz_when_Fp16Ops_l682_1[9 : 0];
    end
  end

  assign when_Fp16Ops_l688 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688));
  assign when_Fp16Ops_l691 = ($signed(_zz_when_Fp16Ops_l688) <= $signed(10'h0));
  assign when_Fp16Ops_l661 = ((accum_fp_0[30 : 23] == 8'hff) && (accum_fp_0[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663 = (accum_fp_0[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665 = (_zz_when_Fp16Ops_l665 == 8'h0);
  assign when_MacArrayV2_l311_1 = (lat_mode == MODE_FP16);
  assign _zz_result_raw_reg_1_1 = accum_fp_1[31];
  assign _zz_when_Fp16Ops_l665_1 = accum_fp_1[30 : 23];
  assign _zz_when_Fp16Ops_l682_2 = accum_fp_1[22 : 0];
  assign when_Fp16Ops_l659_1 = ((accum_fp_1[30 : 23] == 8'hff) && (accum_fp_1[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_1) begin
      _zz_result_raw_reg_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_1) begin
        _zz_result_raw_reg_1 = {{_zz_result_raw_reg_1_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_1) begin
          _zz_result_raw_reg_1 = {_zz_result_raw_reg_1_1,15'h0};
        end else begin
          if(when_Fp16Ops_l665_1) begin
            _zz_result_raw_reg_1 = {_zz_result_raw_reg_1_1,15'h0};
          end else begin
            if(when_Fp16Ops_l688_1) begin
              _zz_result_raw_reg_1 = {{_zz_result_raw_reg_1_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_1) begin
                _zz_result_raw_reg_1 = {_zz_result_raw_reg_1_1,15'h0};
              end else begin
                _zz_result_raw_reg_1 = {{_zz_result_raw_reg_1_1,_zz__zz_result_raw_reg_1},_zz_result_raw_reg_1_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l682_3 = (_zz__zz_when_Fp16Ops_l682_3 + _zz__zz_when_Fp16Ops_l682_3_2);
  assign when_Fp16Ops_l682_1 = _zz_when_Fp16Ops_l682_3[10];
  assign _zz_when_Fp16Ops_l688_1 = ($signed(_zz__zz_when_Fp16Ops_l688_1_1) + $signed(_zz__zz_when_Fp16Ops_l688_1_4));
  always @(*) begin
    if(when_Fp16Ops_l682_1) begin
      _zz_result_raw_reg_1_2 = 10'h0;
    end else begin
      _zz_result_raw_reg_1_2 = _zz_when_Fp16Ops_l682_3[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_1 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_1));
  assign when_Fp16Ops_l691_1 = ($signed(_zz_when_Fp16Ops_l688_1) <= $signed(10'h0));
  assign when_Fp16Ops_l661_1 = ((accum_fp_1[30 : 23] == 8'hff) && (accum_fp_1[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_1 = (accum_fp_1[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_1 = (_zz_when_Fp16Ops_l665_1 == 8'h0);
  assign when_MacArrayV2_l311_2 = (lat_mode == MODE_FP16);
  assign _zz_result_raw_reg_2_1 = accum_fp_2[31];
  assign _zz_when_Fp16Ops_l665_2 = accum_fp_2[30 : 23];
  assign _zz_when_Fp16Ops_l682_4 = accum_fp_2[22 : 0];
  assign when_Fp16Ops_l659_2 = ((accum_fp_2[30 : 23] == 8'hff) && (accum_fp_2[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_2) begin
      _zz_result_raw_reg_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_2) begin
        _zz_result_raw_reg_2 = {{_zz_result_raw_reg_2_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_2) begin
          _zz_result_raw_reg_2 = {_zz_result_raw_reg_2_1,15'h0};
        end else begin
          if(when_Fp16Ops_l665_2) begin
            _zz_result_raw_reg_2 = {_zz_result_raw_reg_2_1,15'h0};
          end else begin
            if(when_Fp16Ops_l688_2) begin
              _zz_result_raw_reg_2 = {{_zz_result_raw_reg_2_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_2) begin
                _zz_result_raw_reg_2 = {_zz_result_raw_reg_2_1,15'h0};
              end else begin
                _zz_result_raw_reg_2 = {{_zz_result_raw_reg_2_1,_zz__zz_result_raw_reg_2},_zz_result_raw_reg_2_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l682_5 = (_zz__zz_when_Fp16Ops_l682_5 + _zz__zz_when_Fp16Ops_l682_5_2);
  assign when_Fp16Ops_l682_2 = _zz_when_Fp16Ops_l682_5[10];
  assign _zz_when_Fp16Ops_l688_2 = ($signed(_zz__zz_when_Fp16Ops_l688_2_1) + $signed(_zz__zz_when_Fp16Ops_l688_2_4));
  always @(*) begin
    if(when_Fp16Ops_l682_2) begin
      _zz_result_raw_reg_2_2 = 10'h0;
    end else begin
      _zz_result_raw_reg_2_2 = _zz_when_Fp16Ops_l682_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_2 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_2));
  assign when_Fp16Ops_l691_2 = ($signed(_zz_when_Fp16Ops_l688_2) <= $signed(10'h0));
  assign when_Fp16Ops_l661_2 = ((accum_fp_2[30 : 23] == 8'hff) && (accum_fp_2[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_2 = (accum_fp_2[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_2 = (_zz_when_Fp16Ops_l665_2 == 8'h0);
  assign when_MacArrayV2_l311_3 = (lat_mode == MODE_FP16);
  assign _zz_result_raw_reg_3_1 = accum_fp_3[31];
  assign _zz_when_Fp16Ops_l665_3 = accum_fp_3[30 : 23];
  assign _zz_when_Fp16Ops_l682_6 = accum_fp_3[22 : 0];
  assign when_Fp16Ops_l659_3 = ((accum_fp_3[30 : 23] == 8'hff) && (accum_fp_3[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_3) begin
      _zz_result_raw_reg_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_3) begin
        _zz_result_raw_reg_3 = {{_zz_result_raw_reg_3_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_3) begin
          _zz_result_raw_reg_3 = {_zz_result_raw_reg_3_1,15'h0};
        end else begin
          if(when_Fp16Ops_l665_3) begin
            _zz_result_raw_reg_3 = {_zz_result_raw_reg_3_1,15'h0};
          end else begin
            if(when_Fp16Ops_l688_3) begin
              _zz_result_raw_reg_3 = {{_zz_result_raw_reg_3_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_3) begin
                _zz_result_raw_reg_3 = {_zz_result_raw_reg_3_1,15'h0};
              end else begin
                _zz_result_raw_reg_3 = {{_zz_result_raw_reg_3_1,_zz__zz_result_raw_reg_3},_zz_result_raw_reg_3_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l682_7 = (_zz__zz_when_Fp16Ops_l682_7 + _zz__zz_when_Fp16Ops_l682_7_2);
  assign when_Fp16Ops_l682_3 = _zz_when_Fp16Ops_l682_7[10];
  assign _zz_when_Fp16Ops_l688_3 = ($signed(_zz__zz_when_Fp16Ops_l688_3_1) + $signed(_zz__zz_when_Fp16Ops_l688_3_4));
  always @(*) begin
    if(when_Fp16Ops_l682_3) begin
      _zz_result_raw_reg_3_2 = 10'h0;
    end else begin
      _zz_result_raw_reg_3_2 = _zz_when_Fp16Ops_l682_7[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_3 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_3));
  assign when_Fp16Ops_l691_3 = ($signed(_zz_when_Fp16Ops_l688_3) <= $signed(10'h0));
  assign when_Fp16Ops_l661_3 = ((accum_fp_3[30 : 23] == 8'hff) && (accum_fp_3[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_3 = (accum_fp_3[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_3 = (_zz_when_Fp16Ops_l665_3 == 8'h0);
  assign when_MacArrayV2_l311_4 = (lat_mode == MODE_FP16);
  assign _zz_result_raw_reg_4_1 = accum_fp_4[31];
  assign _zz_when_Fp16Ops_l665_4 = accum_fp_4[30 : 23];
  assign _zz_when_Fp16Ops_l682_8 = accum_fp_4[22 : 0];
  assign when_Fp16Ops_l659_4 = ((accum_fp_4[30 : 23] == 8'hff) && (accum_fp_4[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_4) begin
      _zz_result_raw_reg_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_4) begin
        _zz_result_raw_reg_4 = {{_zz_result_raw_reg_4_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_4) begin
          _zz_result_raw_reg_4 = {_zz_result_raw_reg_4_1,15'h0};
        end else begin
          if(when_Fp16Ops_l665_4) begin
            _zz_result_raw_reg_4 = {_zz_result_raw_reg_4_1,15'h0};
          end else begin
            if(when_Fp16Ops_l688_4) begin
              _zz_result_raw_reg_4 = {{_zz_result_raw_reg_4_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_4) begin
                _zz_result_raw_reg_4 = {_zz_result_raw_reg_4_1,15'h0};
              end else begin
                _zz_result_raw_reg_4 = {{_zz_result_raw_reg_4_1,_zz__zz_result_raw_reg_4},_zz_result_raw_reg_4_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l682_9 = (_zz__zz_when_Fp16Ops_l682_9 + _zz__zz_when_Fp16Ops_l682_9_2);
  assign when_Fp16Ops_l682_4 = _zz_when_Fp16Ops_l682_9[10];
  assign _zz_when_Fp16Ops_l688_4 = ($signed(_zz__zz_when_Fp16Ops_l688_4_1) + $signed(_zz__zz_when_Fp16Ops_l688_4_4));
  always @(*) begin
    if(when_Fp16Ops_l682_4) begin
      _zz_result_raw_reg_4_2 = 10'h0;
    end else begin
      _zz_result_raw_reg_4_2 = _zz_when_Fp16Ops_l682_9[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_4 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_4));
  assign when_Fp16Ops_l691_4 = ($signed(_zz_when_Fp16Ops_l688_4) <= $signed(10'h0));
  assign when_Fp16Ops_l661_4 = ((accum_fp_4[30 : 23] == 8'hff) && (accum_fp_4[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_4 = (accum_fp_4[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_4 = (_zz_when_Fp16Ops_l665_4 == 8'h0);
  assign when_MacArrayV2_l311_5 = (lat_mode == MODE_FP16);
  assign _zz_result_raw_reg_5_1 = accum_fp_5[31];
  assign _zz_when_Fp16Ops_l665_5 = accum_fp_5[30 : 23];
  assign _zz_when_Fp16Ops_l682_10 = accum_fp_5[22 : 0];
  assign when_Fp16Ops_l659_5 = ((accum_fp_5[30 : 23] == 8'hff) && (accum_fp_5[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_5) begin
      _zz_result_raw_reg_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_5) begin
        _zz_result_raw_reg_5 = {{_zz_result_raw_reg_5_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_5) begin
          _zz_result_raw_reg_5 = {_zz_result_raw_reg_5_1,15'h0};
        end else begin
          if(when_Fp16Ops_l665_5) begin
            _zz_result_raw_reg_5 = {_zz_result_raw_reg_5_1,15'h0};
          end else begin
            if(when_Fp16Ops_l688_5) begin
              _zz_result_raw_reg_5 = {{_zz_result_raw_reg_5_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_5) begin
                _zz_result_raw_reg_5 = {_zz_result_raw_reg_5_1,15'h0};
              end else begin
                _zz_result_raw_reg_5 = {{_zz_result_raw_reg_5_1,_zz__zz_result_raw_reg_5},_zz_result_raw_reg_5_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l682_11 = (_zz__zz_when_Fp16Ops_l682_11 + _zz__zz_when_Fp16Ops_l682_11_2);
  assign when_Fp16Ops_l682_5 = _zz_when_Fp16Ops_l682_11[10];
  assign _zz_when_Fp16Ops_l688_5 = ($signed(_zz__zz_when_Fp16Ops_l688_5_1) + $signed(_zz__zz_when_Fp16Ops_l688_5_4));
  always @(*) begin
    if(when_Fp16Ops_l682_5) begin
      _zz_result_raw_reg_5_2 = 10'h0;
    end else begin
      _zz_result_raw_reg_5_2 = _zz_when_Fp16Ops_l682_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_5 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_5));
  assign when_Fp16Ops_l691_5 = ($signed(_zz_when_Fp16Ops_l688_5) <= $signed(10'h0));
  assign when_Fp16Ops_l661_5 = ((accum_fp_5[30 : 23] == 8'hff) && (accum_fp_5[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_5 = (accum_fp_5[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_5 = (_zz_when_Fp16Ops_l665_5 == 8'h0);
  assign when_MacArrayV2_l311_6 = (lat_mode == MODE_FP16);
  assign _zz_result_raw_reg_6_1 = accum_fp_6[31];
  assign _zz_when_Fp16Ops_l665_6 = accum_fp_6[30 : 23];
  assign _zz_when_Fp16Ops_l682_12 = accum_fp_6[22 : 0];
  assign when_Fp16Ops_l659_6 = ((accum_fp_6[30 : 23] == 8'hff) && (accum_fp_6[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_6) begin
      _zz_result_raw_reg_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_6) begin
        _zz_result_raw_reg_6 = {{_zz_result_raw_reg_6_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_6) begin
          _zz_result_raw_reg_6 = {_zz_result_raw_reg_6_1,15'h0};
        end else begin
          if(when_Fp16Ops_l665_6) begin
            _zz_result_raw_reg_6 = {_zz_result_raw_reg_6_1,15'h0};
          end else begin
            if(when_Fp16Ops_l688_6) begin
              _zz_result_raw_reg_6 = {{_zz_result_raw_reg_6_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_6) begin
                _zz_result_raw_reg_6 = {_zz_result_raw_reg_6_1,15'h0};
              end else begin
                _zz_result_raw_reg_6 = {{_zz_result_raw_reg_6_1,_zz__zz_result_raw_reg_6},_zz_result_raw_reg_6_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l682_13 = (_zz__zz_when_Fp16Ops_l682_13 + _zz__zz_when_Fp16Ops_l682_13_2);
  assign when_Fp16Ops_l682_6 = _zz_when_Fp16Ops_l682_13[10];
  assign _zz_when_Fp16Ops_l688_6 = ($signed(_zz__zz_when_Fp16Ops_l688_6) + $signed(_zz__zz_when_Fp16Ops_l688_6_3));
  always @(*) begin
    if(when_Fp16Ops_l682_6) begin
      _zz_result_raw_reg_6_2 = 10'h0;
    end else begin
      _zz_result_raw_reg_6_2 = _zz_when_Fp16Ops_l682_13[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_6 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_6));
  assign when_Fp16Ops_l691_6 = ($signed(_zz_when_Fp16Ops_l688_6) <= $signed(10'h0));
  assign when_Fp16Ops_l661_6 = ((accum_fp_6[30 : 23] == 8'hff) && (accum_fp_6[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_6 = (accum_fp_6[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_6 = (_zz_when_Fp16Ops_l665_6 == 8'h0);
  assign when_MacArrayV2_l311_7 = (lat_mode == MODE_FP16);
  assign _zz_result_raw_reg_7_1 = accum_fp_7[31];
  assign _zz_when_Fp16Ops_l665_7 = accum_fp_7[30 : 23];
  assign _zz_when_Fp16Ops_l682_14 = accum_fp_7[22 : 0];
  assign when_Fp16Ops_l659_7 = ((accum_fp_7[30 : 23] == 8'hff) && (accum_fp_7[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_7) begin
      _zz_result_raw_reg_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_7) begin
        _zz_result_raw_reg_7 = {{_zz_result_raw_reg_7_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_7) begin
          _zz_result_raw_reg_7 = {_zz_result_raw_reg_7_1,15'h0};
        end else begin
          if(when_Fp16Ops_l665_7) begin
            _zz_result_raw_reg_7 = {_zz_result_raw_reg_7_1,15'h0};
          end else begin
            if(when_Fp16Ops_l688_7) begin
              _zz_result_raw_reg_7 = {{_zz_result_raw_reg_7_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_7) begin
                _zz_result_raw_reg_7 = {_zz_result_raw_reg_7_1,15'h0};
              end else begin
                _zz_result_raw_reg_7 = {{_zz_result_raw_reg_7_1,_zz__zz_result_raw_reg_7},_zz_result_raw_reg_7_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l682_15 = (_zz__zz_when_Fp16Ops_l682_15 + _zz__zz_when_Fp16Ops_l682_15_2);
  assign when_Fp16Ops_l682_7 = _zz_when_Fp16Ops_l682_15[10];
  assign _zz_when_Fp16Ops_l688_7 = ($signed(_zz__zz_when_Fp16Ops_l688_7) + $signed(_zz__zz_when_Fp16Ops_l688_7_3));
  always @(*) begin
    if(when_Fp16Ops_l682_7) begin
      _zz_result_raw_reg_7_2 = 10'h0;
    end else begin
      _zz_result_raw_reg_7_2 = _zz_when_Fp16Ops_l682_15[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_7 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_7));
  assign when_Fp16Ops_l691_7 = ($signed(_zz_when_Fp16Ops_l688_7) <= $signed(10'h0));
  assign when_Fp16Ops_l661_7 = ((accum_fp_7[30 : 23] == 8'hff) && (accum_fp_7[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_7 = (accum_fp_7[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_7 = (_zz_when_Fp16Ops_l665_7 == 8'h0);
  assign when_MacArrayV2_l319 = ((lat_mode == MODE_FP16) && (! lat_outmode));
  assign _zz_result_fp16_reg_0_1 = accum_fp_0[31];
  assign _zz_when_Fp16Ops_l665_8 = accum_fp_0[30 : 23];
  assign _zz_when_Fp16Ops_l682_16 = accum_fp_0[22 : 0];
  assign when_Fp16Ops_l659_8 = ((accum_fp_0[30 : 23] == 8'hff) && (accum_fp_0[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_8) begin
      _zz_result_fp16_reg_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_8) begin
        _zz_result_fp16_reg_0 = {{_zz_result_fp16_reg_0_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_8) begin
          _zz_result_fp16_reg_0 = {_zz_result_fp16_reg_0_1,15'h0};
        end else begin
          if(when_Fp16Ops_l665_8) begin
            _zz_result_fp16_reg_0 = {_zz_result_fp16_reg_0_1,15'h0};
          end else begin
            if(when_Fp16Ops_l688_8) begin
              _zz_result_fp16_reg_0 = {{_zz_result_fp16_reg_0_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_8) begin
                _zz_result_fp16_reg_0 = {_zz_result_fp16_reg_0_1,15'h0};
              end else begin
                _zz_result_fp16_reg_0 = {{_zz_result_fp16_reg_0_1,_zz__zz_result_fp16_reg_0},_zz_result_fp16_reg_0_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l682_17 = (_zz__zz_when_Fp16Ops_l682_17 + _zz__zz_when_Fp16Ops_l682_17_2);
  assign when_Fp16Ops_l682_8 = _zz_when_Fp16Ops_l682_17[10];
  assign _zz_when_Fp16Ops_l688_8 = ($signed(_zz__zz_when_Fp16Ops_l688_8) + $signed(_zz__zz_when_Fp16Ops_l688_8_3));
  always @(*) begin
    if(when_Fp16Ops_l682_8) begin
      _zz_result_fp16_reg_0_2 = 10'h0;
    end else begin
      _zz_result_fp16_reg_0_2 = _zz_when_Fp16Ops_l682_17[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_8 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_8));
  assign when_Fp16Ops_l691_8 = ($signed(_zz_when_Fp16Ops_l688_8) <= $signed(10'h0));
  assign when_Fp16Ops_l661_8 = ((accum_fp_0[30 : 23] == 8'hff) && (accum_fp_0[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_8 = (accum_fp_0[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_8 = (_zz_when_Fp16Ops_l665_8 == 8'h0);
  assign _zz_result_fp16_reg_1_1 = accum_fp_1[31];
  assign _zz_when_Fp16Ops_l665_9 = accum_fp_1[30 : 23];
  assign _zz_when_Fp16Ops_l682_18 = accum_fp_1[22 : 0];
  assign when_Fp16Ops_l659_9 = ((accum_fp_1[30 : 23] == 8'hff) && (accum_fp_1[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_9) begin
      _zz_result_fp16_reg_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_9) begin
        _zz_result_fp16_reg_1 = {{_zz_result_fp16_reg_1_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_9) begin
          _zz_result_fp16_reg_1 = {_zz_result_fp16_reg_1_1,15'h0};
        end else begin
          if(when_Fp16Ops_l665_9) begin
            _zz_result_fp16_reg_1 = {_zz_result_fp16_reg_1_1,15'h0};
          end else begin
            if(when_Fp16Ops_l688_9) begin
              _zz_result_fp16_reg_1 = {{_zz_result_fp16_reg_1_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_9) begin
                _zz_result_fp16_reg_1 = {_zz_result_fp16_reg_1_1,15'h0};
              end else begin
                _zz_result_fp16_reg_1 = {{_zz_result_fp16_reg_1_1,_zz__zz_result_fp16_reg_1},_zz_result_fp16_reg_1_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l682_19 = (_zz__zz_when_Fp16Ops_l682_19 + _zz__zz_when_Fp16Ops_l682_19_2);
  assign when_Fp16Ops_l682_9 = _zz_when_Fp16Ops_l682_19[10];
  assign _zz_when_Fp16Ops_l688_9 = ($signed(_zz__zz_when_Fp16Ops_l688_9) + $signed(_zz__zz_when_Fp16Ops_l688_9_3));
  always @(*) begin
    if(when_Fp16Ops_l682_9) begin
      _zz_result_fp16_reg_1_2 = 10'h0;
    end else begin
      _zz_result_fp16_reg_1_2 = _zz_when_Fp16Ops_l682_19[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_9 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_9));
  assign when_Fp16Ops_l691_9 = ($signed(_zz_when_Fp16Ops_l688_9) <= $signed(10'h0));
  assign when_Fp16Ops_l661_9 = ((accum_fp_1[30 : 23] == 8'hff) && (accum_fp_1[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_9 = (accum_fp_1[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_9 = (_zz_when_Fp16Ops_l665_9 == 8'h0);
  assign _zz_result_fp16_reg_2_1 = accum_fp_2[31];
  assign _zz_when_Fp16Ops_l665_10 = accum_fp_2[30 : 23];
  assign _zz_when_Fp16Ops_l682_20 = accum_fp_2[22 : 0];
  assign when_Fp16Ops_l659_10 = ((accum_fp_2[30 : 23] == 8'hff) && (accum_fp_2[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_10) begin
      _zz_result_fp16_reg_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_10) begin
        _zz_result_fp16_reg_2 = {{_zz_result_fp16_reg_2_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_10) begin
          _zz_result_fp16_reg_2 = {_zz_result_fp16_reg_2_1,15'h0};
        end else begin
          if(when_Fp16Ops_l665_10) begin
            _zz_result_fp16_reg_2 = {_zz_result_fp16_reg_2_1,15'h0};
          end else begin
            if(when_Fp16Ops_l688_10) begin
              _zz_result_fp16_reg_2 = {{_zz_result_fp16_reg_2_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_10) begin
                _zz_result_fp16_reg_2 = {_zz_result_fp16_reg_2_1,15'h0};
              end else begin
                _zz_result_fp16_reg_2 = {{_zz_result_fp16_reg_2_1,_zz__zz_result_fp16_reg_2},_zz_result_fp16_reg_2_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l682_21 = (_zz__zz_when_Fp16Ops_l682_21 + _zz__zz_when_Fp16Ops_l682_21_2);
  assign when_Fp16Ops_l682_10 = _zz_when_Fp16Ops_l682_21[10];
  assign _zz_when_Fp16Ops_l688_10 = ($signed(_zz__zz_when_Fp16Ops_l688_10) + $signed(_zz__zz_when_Fp16Ops_l688_10_3));
  always @(*) begin
    if(when_Fp16Ops_l682_10) begin
      _zz_result_fp16_reg_2_2 = 10'h0;
    end else begin
      _zz_result_fp16_reg_2_2 = _zz_when_Fp16Ops_l682_21[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_10 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_10));
  assign when_Fp16Ops_l691_10 = ($signed(_zz_when_Fp16Ops_l688_10) <= $signed(10'h0));
  assign when_Fp16Ops_l661_10 = ((accum_fp_2[30 : 23] == 8'hff) && (accum_fp_2[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_10 = (accum_fp_2[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_10 = (_zz_when_Fp16Ops_l665_10 == 8'h0);
  assign _zz_result_fp16_reg_3_1 = accum_fp_3[31];
  assign _zz_when_Fp16Ops_l665_11 = accum_fp_3[30 : 23];
  assign _zz_when_Fp16Ops_l682_22 = accum_fp_3[22 : 0];
  assign when_Fp16Ops_l659_11 = ((accum_fp_3[30 : 23] == 8'hff) && (accum_fp_3[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_11) begin
      _zz_result_fp16_reg_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_11) begin
        _zz_result_fp16_reg_3 = {{_zz_result_fp16_reg_3_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_11) begin
          _zz_result_fp16_reg_3 = {_zz_result_fp16_reg_3_1,15'h0};
        end else begin
          if(when_Fp16Ops_l665_11) begin
            _zz_result_fp16_reg_3 = {_zz_result_fp16_reg_3_1,15'h0};
          end else begin
            if(when_Fp16Ops_l688_11) begin
              _zz_result_fp16_reg_3 = {{_zz_result_fp16_reg_3_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_11) begin
                _zz_result_fp16_reg_3 = {_zz_result_fp16_reg_3_1,15'h0};
              end else begin
                _zz_result_fp16_reg_3 = {{_zz_result_fp16_reg_3_1,_zz__zz_result_fp16_reg_3},_zz_result_fp16_reg_3_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l682_23 = (_zz__zz_when_Fp16Ops_l682_23 + _zz__zz_when_Fp16Ops_l682_23_2);
  assign when_Fp16Ops_l682_11 = _zz_when_Fp16Ops_l682_23[10];
  assign _zz_when_Fp16Ops_l688_11 = ($signed(_zz__zz_when_Fp16Ops_l688_11) + $signed(_zz__zz_when_Fp16Ops_l688_11_3));
  always @(*) begin
    if(when_Fp16Ops_l682_11) begin
      _zz_result_fp16_reg_3_2 = 10'h0;
    end else begin
      _zz_result_fp16_reg_3_2 = _zz_when_Fp16Ops_l682_23[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_11 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_11));
  assign when_Fp16Ops_l691_11 = ($signed(_zz_when_Fp16Ops_l688_11) <= $signed(10'h0));
  assign when_Fp16Ops_l661_11 = ((accum_fp_3[30 : 23] == 8'hff) && (accum_fp_3[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_11 = (accum_fp_3[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_11 = (_zz_when_Fp16Ops_l665_11 == 8'h0);
  assign _zz_result_fp16_reg_4_1 = accum_fp_4[31];
  assign _zz_when_Fp16Ops_l665_12 = accum_fp_4[30 : 23];
  assign _zz_when_Fp16Ops_l682_24 = accum_fp_4[22 : 0];
  assign when_Fp16Ops_l659_12 = ((accum_fp_4[30 : 23] == 8'hff) && (accum_fp_4[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_12) begin
      _zz_result_fp16_reg_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_12) begin
        _zz_result_fp16_reg_4 = {{_zz_result_fp16_reg_4_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_12) begin
          _zz_result_fp16_reg_4 = {_zz_result_fp16_reg_4_1,15'h0};
        end else begin
          if(when_Fp16Ops_l665_12) begin
            _zz_result_fp16_reg_4 = {_zz_result_fp16_reg_4_1,15'h0};
          end else begin
            if(when_Fp16Ops_l688_12) begin
              _zz_result_fp16_reg_4 = {{_zz_result_fp16_reg_4_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_12) begin
                _zz_result_fp16_reg_4 = {_zz_result_fp16_reg_4_1,15'h0};
              end else begin
                _zz_result_fp16_reg_4 = {{_zz_result_fp16_reg_4_1,_zz__zz_result_fp16_reg_4},_zz_result_fp16_reg_4_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l682_25 = (_zz__zz_when_Fp16Ops_l682_25 + _zz__zz_when_Fp16Ops_l682_25_2);
  assign when_Fp16Ops_l682_12 = _zz_when_Fp16Ops_l682_25[10];
  assign _zz_when_Fp16Ops_l688_12 = ($signed(_zz__zz_when_Fp16Ops_l688_12) + $signed(_zz__zz_when_Fp16Ops_l688_12_3));
  always @(*) begin
    if(when_Fp16Ops_l682_12) begin
      _zz_result_fp16_reg_4_2 = 10'h0;
    end else begin
      _zz_result_fp16_reg_4_2 = _zz_when_Fp16Ops_l682_25[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_12 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_12));
  assign when_Fp16Ops_l691_12 = ($signed(_zz_when_Fp16Ops_l688_12) <= $signed(10'h0));
  assign when_Fp16Ops_l661_12 = ((accum_fp_4[30 : 23] == 8'hff) && (accum_fp_4[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_12 = (accum_fp_4[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_12 = (_zz_when_Fp16Ops_l665_12 == 8'h0);
  assign _zz_result_fp16_reg_5_1 = accum_fp_5[31];
  assign _zz_when_Fp16Ops_l665_13 = accum_fp_5[30 : 23];
  assign _zz_when_Fp16Ops_l682_26 = accum_fp_5[22 : 0];
  assign when_Fp16Ops_l659_13 = ((accum_fp_5[30 : 23] == 8'hff) && (accum_fp_5[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_13) begin
      _zz_result_fp16_reg_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_13) begin
        _zz_result_fp16_reg_5 = {{_zz_result_fp16_reg_5_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_13) begin
          _zz_result_fp16_reg_5 = {_zz_result_fp16_reg_5_1,15'h0};
        end else begin
          if(when_Fp16Ops_l665_13) begin
            _zz_result_fp16_reg_5 = {_zz_result_fp16_reg_5_1,15'h0};
          end else begin
            if(when_Fp16Ops_l688_13) begin
              _zz_result_fp16_reg_5 = {{_zz_result_fp16_reg_5_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_13) begin
                _zz_result_fp16_reg_5 = {_zz_result_fp16_reg_5_1,15'h0};
              end else begin
                _zz_result_fp16_reg_5 = {{_zz_result_fp16_reg_5_1,_zz__zz_result_fp16_reg_5},_zz_result_fp16_reg_5_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l682_27 = (_zz__zz_when_Fp16Ops_l682_27 + _zz__zz_when_Fp16Ops_l682_27_2);
  assign when_Fp16Ops_l682_13 = _zz_when_Fp16Ops_l682_27[10];
  assign _zz_when_Fp16Ops_l688_13 = ($signed(_zz__zz_when_Fp16Ops_l688_13) + $signed(_zz__zz_when_Fp16Ops_l688_13_3));
  always @(*) begin
    if(when_Fp16Ops_l682_13) begin
      _zz_result_fp16_reg_5_2 = 10'h0;
    end else begin
      _zz_result_fp16_reg_5_2 = _zz_when_Fp16Ops_l682_27[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_13 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_13));
  assign when_Fp16Ops_l691_13 = ($signed(_zz_when_Fp16Ops_l688_13) <= $signed(10'h0));
  assign when_Fp16Ops_l661_13 = ((accum_fp_5[30 : 23] == 8'hff) && (accum_fp_5[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_13 = (accum_fp_5[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_13 = (_zz_when_Fp16Ops_l665_13 == 8'h0);
  assign _zz_result_fp16_reg_6_1 = accum_fp_6[31];
  assign _zz_when_Fp16Ops_l665_14 = accum_fp_6[30 : 23];
  assign _zz_when_Fp16Ops_l682_28 = accum_fp_6[22 : 0];
  assign when_Fp16Ops_l659_14 = ((accum_fp_6[30 : 23] == 8'hff) && (accum_fp_6[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_14) begin
      _zz_result_fp16_reg_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_14) begin
        _zz_result_fp16_reg_6 = {{_zz_result_fp16_reg_6_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_14) begin
          _zz_result_fp16_reg_6 = {_zz_result_fp16_reg_6_1,15'h0};
        end else begin
          if(when_Fp16Ops_l665_14) begin
            _zz_result_fp16_reg_6 = {_zz_result_fp16_reg_6_1,15'h0};
          end else begin
            if(when_Fp16Ops_l688_14) begin
              _zz_result_fp16_reg_6 = {{_zz_result_fp16_reg_6_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_14) begin
                _zz_result_fp16_reg_6 = {_zz_result_fp16_reg_6_1,15'h0};
              end else begin
                _zz_result_fp16_reg_6 = {{_zz_result_fp16_reg_6_1,_zz__zz_result_fp16_reg_6},_zz_result_fp16_reg_6_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l682_29 = (_zz__zz_when_Fp16Ops_l682_29 + _zz__zz_when_Fp16Ops_l682_29_2);
  assign when_Fp16Ops_l682_14 = _zz_when_Fp16Ops_l682_29[10];
  assign _zz_when_Fp16Ops_l688_14 = ($signed(_zz__zz_when_Fp16Ops_l688_14) + $signed(_zz__zz_when_Fp16Ops_l688_14_3));
  always @(*) begin
    if(when_Fp16Ops_l682_14) begin
      _zz_result_fp16_reg_6_2 = 10'h0;
    end else begin
      _zz_result_fp16_reg_6_2 = _zz_when_Fp16Ops_l682_29[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_14 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_14));
  assign when_Fp16Ops_l691_14 = ($signed(_zz_when_Fp16Ops_l688_14) <= $signed(10'h0));
  assign when_Fp16Ops_l661_14 = ((accum_fp_6[30 : 23] == 8'hff) && (accum_fp_6[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_14 = (accum_fp_6[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_14 = (_zz_when_Fp16Ops_l665_14 == 8'h0);
  assign _zz_result_fp16_reg_7_1 = accum_fp_7[31];
  assign _zz_when_Fp16Ops_l665_15 = accum_fp_7[30 : 23];
  assign _zz_when_Fp16Ops_l682_30 = accum_fp_7[22 : 0];
  assign when_Fp16Ops_l659_15 = ((accum_fp_7[30 : 23] == 8'hff) && (accum_fp_7[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_15) begin
      _zz_result_fp16_reg_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_15) begin
        _zz_result_fp16_reg_7 = {{_zz_result_fp16_reg_7_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_15) begin
          _zz_result_fp16_reg_7 = {_zz_result_fp16_reg_7_1,15'h0};
        end else begin
          if(when_Fp16Ops_l665_15) begin
            _zz_result_fp16_reg_7 = {_zz_result_fp16_reg_7_1,15'h0};
          end else begin
            if(when_Fp16Ops_l688_15) begin
              _zz_result_fp16_reg_7 = {{_zz_result_fp16_reg_7_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_15) begin
                _zz_result_fp16_reg_7 = {_zz_result_fp16_reg_7_1,15'h0};
              end else begin
                _zz_result_fp16_reg_7 = {{_zz_result_fp16_reg_7_1,_zz__zz_result_fp16_reg_7},_zz_result_fp16_reg_7_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l682_31 = (_zz__zz_when_Fp16Ops_l682_31 + _zz__zz_when_Fp16Ops_l682_31_2);
  assign when_Fp16Ops_l682_15 = _zz_when_Fp16Ops_l682_31[10];
  assign _zz_when_Fp16Ops_l688_15 = ($signed(_zz__zz_when_Fp16Ops_l688_15) + $signed(_zz__zz_when_Fp16Ops_l688_15_3));
  always @(*) begin
    if(when_Fp16Ops_l682_15) begin
      _zz_result_fp16_reg_7_2 = 10'h0;
    end else begin
      _zz_result_fp16_reg_7_2 = _zz_when_Fp16Ops_l682_31[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_15 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_15));
  assign when_Fp16Ops_l691_15 = ($signed(_zz_when_Fp16Ops_l688_15) <= $signed(10'h0));
  assign when_Fp16Ops_l661_15 = ((accum_fp_7[30 : 23] == 8'hff) && (accum_fp_7[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_15 = (accum_fp_7[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_15 = (_zz_when_Fp16Ops_l665_15 == 8'h0);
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
