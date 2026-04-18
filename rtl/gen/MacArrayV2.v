// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : MacArrayV2
// Git hash  : 97f916e756a9f5a23611d5d3cf489cbdde69c7a1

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
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_3_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_3_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_4_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_4_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_4_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_7;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_8;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_8_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_8_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_9;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_9_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_9_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_9_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_5_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_5_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_5_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_5_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_5_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_5_6;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_2;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_2_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l600_2_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_8;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_10;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_11;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_13;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_14;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l515;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_2;
  wire       [4:0]    _zz__zz_dequant_fp16_0_4;
  wire       [5:0]    _zz__zz_dequant_fp16_0_4_1;
  wire       [5:0]    _zz__zz_dequant_fp16_0_4_2;
  wire       [5:0]    _zz__zz_dequant_fp16_0_4_3;
  wire       [32:0]   _zz__zz_dequant_fp16_0_9;
  wire       [32:0]   _zz__zz_dequant_fp16_0_9_1;
  wire       [10:0]   _zz__zz_dequant_fp16_0_10;
  wire       [10:0]   _zz__zz_dequant_fp16_0_10_1;
  wire       [0:0]    _zz__zz_dequant_fp16_0_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_2_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_2_2;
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
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_13;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_13_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_13_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_14;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_14_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_14_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_14_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_10_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_10_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_10_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_10_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_10_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_18;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_18_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_18_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_19;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_19_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_19_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_19_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_15_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_15_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_15_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_15_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_15_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_5_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l600_5_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_1_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_1_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_1_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_1_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_1_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_1_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_1_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_1_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_1_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_1_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_1_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_1_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_1_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_1_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_1_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l515_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_1_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_1_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_1_3;
  wire       [4:0]    _zz__zz_dequant_fp16_1_4;
  wire       [5:0]    _zz__zz_dequant_fp16_1_4_1;
  wire       [5:0]    _zz__zz_dequant_fp16_1_4_2;
  wire       [5:0]    _zz__zz_dequant_fp16_1_4_3;
  wire       [32:0]   _zz__zz_dequant_fp16_1_9;
  wire       [32:0]   _zz__zz_dequant_fp16_1_9_1;
  wire       [10:0]   _zz__zz_dequant_fp16_1_10;
  wire       [10:0]   _zz__zz_dequant_fp16_1_10_1;
  wire       [0:0]    _zz__zz_dequant_fp16_1_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_5_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_5_2;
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
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_23;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_23_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_23_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_24;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_24_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_24_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_24_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_20;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_20_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_20_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_20_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_20_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_20_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_28;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_28_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_28_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_29;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_29_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_29_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_29_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_25;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_25_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_25_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_25_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_25_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_25_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_8;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_8_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l600_8_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_2_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_2_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_2_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_2_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_2_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_2_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_2_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_2_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_2_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_2_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_2_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_2_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_2_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_2_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_2_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l515_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_2_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_2_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_2_3;
  wire       [4:0]    _zz__zz_dequant_fp16_2_4;
  wire       [5:0]    _zz__zz_dequant_fp16_2_4_1;
  wire       [5:0]    _zz__zz_dequant_fp16_2_4_2;
  wire       [5:0]    _zz__zz_dequant_fp16_2_4_3;
  wire       [32:0]   _zz__zz_dequant_fp16_2_9;
  wire       [32:0]   _zz__zz_dequant_fp16_2_9_1;
  wire       [10:0]   _zz__zz_dequant_fp16_2_10;
  wire       [10:0]   _zz__zz_dequant_fp16_2_10_1;
  wire       [0:0]    _zz__zz_dequant_fp16_2_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_8;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_8_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_8_2;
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
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_33;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_33_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_33_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_34;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_34_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_34_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_34_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_30;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_30_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_30_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_30_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_30_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_30_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_38;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_38_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_38_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_39;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_39_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_39_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_39_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_35;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_35_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_35_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_35_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_35_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_35_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_11;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_11_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l600_11_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_3_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_3_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_3_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_3_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_3_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_3_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_3_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_3_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_3_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_3_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_3_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_3_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_3_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_3_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_3_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l515_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_3_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_3_2;
  wire       [4:0]    _zz__zz_dequant_fp16_3_4;
  wire       [5:0]    _zz__zz_dequant_fp16_3_4_1;
  wire       [5:0]    _zz__zz_dequant_fp16_3_4_2;
  wire       [5:0]    _zz__zz_dequant_fp16_3_4_3;
  wire       [32:0]   _zz__zz_dequant_fp16_3_9;
  wire       [32:0]   _zz__zz_dequant_fp16_3_9_1;
  wire       [10:0]   _zz__zz_dequant_fp16_3_10;
  wire       [10:0]   _zz__zz_dequant_fp16_3_10_1;
  wire       [0:0]    _zz__zz_dequant_fp16_3_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_11;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_11_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_11_2;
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
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_43;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_43_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_43_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_44;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_44_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_44_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_44_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_40;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_40_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_40_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_40_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_40_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_40_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_48;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_48_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_48_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_49;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_49_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_49_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_49_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_45;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_45_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_45_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_45_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_45_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_45_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_14;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_14_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l600_14_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_4_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_4_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_4_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_4_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_4_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_4_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_4_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_4_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_4_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_4_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_4_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_4_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_4_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_4_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_4_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l515_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_4_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_4_2;
  wire       [4:0]    _zz__zz_dequant_fp16_4_4;
  wire       [5:0]    _zz__zz_dequant_fp16_4_4_1;
  wire       [5:0]    _zz__zz_dequant_fp16_4_4_2;
  wire       [5:0]    _zz__zz_dequant_fp16_4_4_3;
  wire       [32:0]   _zz__zz_dequant_fp16_4_9;
  wire       [32:0]   _zz__zz_dequant_fp16_4_9_1;
  wire       [10:0]   _zz__zz_dequant_fp16_4_10;
  wire       [10:0]   _zz__zz_dequant_fp16_4_10_1;
  wire       [0:0]    _zz__zz_dequant_fp16_4_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_14;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_14_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_14_2;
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
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_53;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_53_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_53_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_54;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_54_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_54_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_54_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_50;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_50_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_50_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_50_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_50_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_50_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_58;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_58_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_58_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_59;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_59_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_59_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_59_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_55;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_55_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_55_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_55_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_55_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_55_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_17;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_17_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l600_17_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_5_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_5_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_5_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_5_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_5_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_5_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_5_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_5_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_5_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_5_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_5_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_5_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_5_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_5_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_5_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l515_15;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_5_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_5_2;
  wire       [4:0]    _zz__zz_dequant_fp16_5_4;
  wire       [5:0]    _zz__zz_dequant_fp16_5_4_1;
  wire       [5:0]    _zz__zz_dequant_fp16_5_4_2;
  wire       [5:0]    _zz__zz_dequant_fp16_5_4_3;
  wire       [32:0]   _zz__zz_dequant_fp16_5_9;
  wire       [32:0]   _zz__zz_dequant_fp16_5_9_1;
  wire       [10:0]   _zz__zz_dequant_fp16_5_10;
  wire       [10:0]   _zz__zz_dequant_fp16_5_10_1;
  wire       [0:0]    _zz__zz_dequant_fp16_5_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_17;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_17_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_17_2;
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
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_63;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_63_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_63_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_64;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_64_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_64_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_64_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_60;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_60_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_60_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_60_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_60_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_60_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_68;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_68_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_68_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_69;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_69_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_69_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_69_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_65;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_65_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_65_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_65_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_65_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_65_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_20;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_20_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l600_20_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_6_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_6_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_6_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_6_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_6_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_6_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_6_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_6_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_6_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_6_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_6_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_6_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_6_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_6_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_6_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l515_18;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_6_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_6_2;
  wire       [4:0]    _zz__zz_dequant_fp16_6_4;
  wire       [5:0]    _zz__zz_dequant_fp16_6_4_1;
  wire       [5:0]    _zz__zz_dequant_fp16_6_4_2;
  wire       [5:0]    _zz__zz_dequant_fp16_6_4_3;
  wire       [32:0]   _zz__zz_dequant_fp16_6_9;
  wire       [32:0]   _zz__zz_dequant_fp16_6_9_1;
  wire       [10:0]   _zz__zz_dequant_fp16_6_10;
  wire       [10:0]   _zz__zz_dequant_fp16_6_10_1;
  wire       [0:0]    _zz__zz_dequant_fp16_6_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_20;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_20_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_20_2;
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
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_73;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_73_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_73_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_74;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_74_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_74_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_74_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_70;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_70_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_70_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_70_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_70_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_70_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_78;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_78_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_78_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_79;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_79_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_79_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_79_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_75;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_75_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_75_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_75_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_75_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_75_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_23;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_23_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l600_23_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_7_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_7_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_7_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_7_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_7_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_7_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_7_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_7_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_7_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_7_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_7_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_7_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_7_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_7_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_7_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l515_21;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_7_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_7_2;
  wire       [4:0]    _zz__zz_dequant_fp16_7_4;
  wire       [5:0]    _zz__zz_dequant_fp16_7_4_1;
  wire       [5:0]    _zz__zz_dequant_fp16_7_4_2;
  wire       [5:0]    _zz__zz_dequant_fp16_7_4_3;
  wire       [32:0]   _zz__zz_dequant_fp16_7_9;
  wire       [32:0]   _zz__zz_dequant_fp16_7_9_1;
  wire       [10:0]   _zz__zz_dequant_fp16_7_10;
  wire       [10:0]   _zz__zz_dequant_fp16_7_10_1;
  wire       [0:0]    _zz__zz_dequant_fp16_7_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_23;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_23_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_23_2;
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
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_83;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_83_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_83_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_84;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_84_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_84_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_84_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_80;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_80_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_80_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_80_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_80_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_80_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_88;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_88_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_88_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_89;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_89_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_89_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_89_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_85;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_85_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_85_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_85_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_85_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_85_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_26;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_26_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l600_26_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_8_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_8_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_8_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_8_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_8_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_8_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_8_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_8_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_8_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_8_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_8_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_8_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_8_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_8_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_8_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l515_24;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_8;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_8_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_8_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l518_26;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l518_26_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l518_26_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l518_26_3;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l518_31;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l518_31_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l518_33;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l518_33_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_33_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_35;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_35_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_35_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l230_43;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_3_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_3_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_4_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_4_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_4_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l325_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l325_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_7;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l368_1;
  wire       [27:0]   _zz__zz_accum_fp_0_2;
  wire       [27:0]   _zz__zz_accum_fp_0_2_1;
  wire       [4:0]    _zz__zz_accum_fp_0_2_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l368_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l368_2_1;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_3;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_3_1;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_3_2;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_3_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_5_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_5_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_6;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_6_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_6_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_9;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_9_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_9_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_10;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_10_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_10_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_10_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_10_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_10_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_10_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_10_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_10_8;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_1;
  wire       [28:0]   _zz__zz_accum_fp_0_4;
  wire       [28:0]   _zz__zz_accum_fp_0_4_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_4;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_2_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_8;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_9;
  wire       [23:0]   _zz__zz_accum_fp_0_6;
  wire       [23:0]   _zz__zz_accum_fp_0_6_1;
  wire       [0:0]    _zz__zz_accum_fp_0_6_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_4_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_4_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_4_3;
  wire       [7:0]    _zz__zz_accum_fp_0;
  wire       [9:0]    _zz__zz_accum_fp_0_8;
  wire       [9:0]    _zz__zz_accum_fp_0_8_1;
  wire       [4:0]    _zz__zz_accum_fp_0_9;
  wire       [23:0]   _zz__zz_accum_fp_0_13;
  wire       [23:0]   _zz__zz_accum_fp_0_13_1;
  wire       [0:0]    _zz__zz_accum_fp_0_13_2;
  wire       [26:0]   _zz__zz_accum_fp_0_13_3;
  wire       [26:0]   _zz__zz_accum_fp_0_13_4;
  wire       [31:0]   _zz_accum_int_0;
  wire       [63:0]   _zz_accum_int_0_1;
  wire       [31:0]   _zz_accum_int_0_2;
  wire       [7:0]    _zz_accum_int_0_3;
  reg        [7:0]    _zz_accum_int_0_4;
  reg        [7:0]    _zz_accum_int_0_5;
  wire       [31:0]   _zz_accum_int_0_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_47;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_47_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_93;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_93_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_93_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_94;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_94_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_94_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_94_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_90;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_90_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_90_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_90_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_90_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_90_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_98;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_98_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_98_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_99;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_99_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_99_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_99_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_95;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_95_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_95_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_95_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_95_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_95_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_29;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_29_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l600_29_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_9_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_9_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_9_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_9_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_9_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_9_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_9_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_9_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_9_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_9_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_9_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_9_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_9_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_9_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_9_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l515_27;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_9_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_9_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l518_38;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l518_38_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l518_38_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l518_38_3;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l518_43;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l518_43_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l518_45;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l518_45_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_45_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_47;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_47_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_47_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l230_50;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_8;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_8_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_8_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_9;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_9_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_9_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_9_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_5_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_5_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l325_5_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l325_5_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_5_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_5_6;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l368_5;
  wire       [27:0]   _zz__zz_accum_fp_1_2;
  wire       [27:0]   _zz__zz_accum_fp_1_2_1;
  wire       [4:0]    _zz__zz_accum_fp_1_2_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l368_6;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l368_6_1;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_7;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_7_1;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_7_2;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_7_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_16;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_16_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_16_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_17;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_17_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_17_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_20;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_20_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_20_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_21;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_21_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_21_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_21_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_21_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_21_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_21_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_21_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_21_8;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_6_1;
  wire       [28:0]   _zz__zz_accum_fp_1_4;
  wire       [28:0]   _zz__zz_accum_fp_1_4_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_5_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_5_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_5_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_5_4;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_7_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_5_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_5_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_5_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_5_8;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_5_9;
  wire       [23:0]   _zz__zz_accum_fp_1_6;
  wire       [23:0]   _zz__zz_accum_fp_1_6_1;
  wire       [0:0]    _zz__zz_accum_fp_1_6_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_9_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_9_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_9_3;
  wire       [7:0]    _zz__zz_accum_fp_1;
  wire       [9:0]    _zz__zz_accum_fp_1_8;
  wire       [9:0]    _zz__zz_accum_fp_1_8_1;
  wire       [4:0]    _zz__zz_accum_fp_1_9;
  wire       [23:0]   _zz__zz_accum_fp_1_13;
  wire       [23:0]   _zz__zz_accum_fp_1_13_1;
  wire       [0:0]    _zz__zz_accum_fp_1_13_2;
  wire       [26:0]   _zz__zz_accum_fp_1_13_3;
  wire       [26:0]   _zz__zz_accum_fp_1_13_4;
  wire       [31:0]   _zz_accum_int_1;
  wire       [63:0]   _zz_accum_int_1_1;
  wire       [31:0]   _zz_accum_int_1_2;
  wire       [7:0]    _zz_accum_int_1_3;
  reg        [7:0]    _zz_accum_int_1_4;
  reg        [7:0]    _zz_accum_int_1_5;
  wire       [31:0]   _zz_accum_int_1_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_54;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_54_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_103;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_103_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_103_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_104;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_104_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_104_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_104_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_100;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_100_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_100_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_100_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_100_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_100_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_108;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_108_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_108_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_109;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_109_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_109_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_109_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_105;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_105_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_105_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_105_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_105_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_105_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_32;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_32_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l600_32_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_10_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_10_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_10_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_10_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_10_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_10_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_10_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_10_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_10_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_10_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_10_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_10_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_10_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_10_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l515_30;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_10_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_10_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l518_50;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l518_50_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l518_50_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l518_50_3;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l518_55;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l518_55_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l518_57;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l518_57_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_57_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_59;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_59_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_59_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l230_57;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_13;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_13_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_13_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_14;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_14_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_14_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_14_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_10_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l325_10_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l325_10_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_10_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_10_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l368_9;
  wire       [27:0]   _zz__zz_accum_fp_2_2;
  wire       [27:0]   _zz__zz_accum_fp_2_2_1;
  wire       [4:0]    _zz__zz_accum_fp_2_2_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l368_10;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l368_10_1;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_11;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_11_1;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_11_2;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_11_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_27;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_27_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_27_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_28;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_28_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_28_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_31;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_31_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_31_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_32;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_32_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_32_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_32_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_32_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_32_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_32_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_32_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_32_8;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_11;
  wire       [28:0]   _zz__zz_accum_fp_2_4;
  wire       [28:0]   _zz__zz_accum_fp_2_4_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_10_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_10_3;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_10_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_10_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_10_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_10_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_10_8;
  wire       [23:0]   _zz__zz_accum_fp_2_6;
  wire       [23:0]   _zz__zz_accum_fp_2_6_1;
  wire       [0:0]    _zz__zz_accum_fp_2_6_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_14;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_14_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_14_2;
  wire       [7:0]    _zz__zz_accum_fp_2;
  wire       [9:0]    _zz__zz_accum_fp_2_8;
  wire       [9:0]    _zz__zz_accum_fp_2_8_1;
  wire       [4:0]    _zz__zz_accum_fp_2_9;
  wire       [23:0]   _zz__zz_accum_fp_2_13;
  wire       [23:0]   _zz__zz_accum_fp_2_13_1;
  wire       [0:0]    _zz__zz_accum_fp_2_13_2;
  wire       [26:0]   _zz__zz_accum_fp_2_13_3;
  wire       [26:0]   _zz__zz_accum_fp_2_13_4;
  wire       [31:0]   _zz_accum_int_2;
  wire       [63:0]   _zz_accum_int_2_1;
  wire       [31:0]   _zz_accum_int_2_2;
  wire       [7:0]    _zz_accum_int_2_3;
  reg        [7:0]    _zz_accum_int_2_4;
  reg        [7:0]    _zz_accum_int_2_5;
  wire       [31:0]   _zz_accum_int_2_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_61;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_61_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_113;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_113_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_113_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_114;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_114_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_114_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_114_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_110;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_110_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_110_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_110_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_110_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_110_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_118;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_118_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_118_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_119;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_119_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_119_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_119_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_115;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_115_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_115_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_115_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_115_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_115_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_35;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_35_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l600_35_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_11_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_11_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_11_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_11_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_11_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_11_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_11_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_11_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_11_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_11_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_11_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_11_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_11_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_11_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_11_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l515_33;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_11;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_11_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_11_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l518_62;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l518_62_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l518_62_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l518_62_3;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l518_67;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l518_67_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l518_69;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l518_69_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_69_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_71;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_71_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_71_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l230_64;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_18;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_18_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_18_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_19;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_19_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_19_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_19_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_15_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l325_15_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l325_15_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_15_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_15_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l368_13;
  wire       [27:0]   _zz__zz_accum_fp_3_2;
  wire       [27:0]   _zz__zz_accum_fp_3_2_1;
  wire       [4:0]    _zz__zz_accum_fp_3_2_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l368_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l368_14_1;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_15;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_15_1;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_15_2;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_15_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_38;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_38_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_38_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_39;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_39_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_39_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_42;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_42_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_42_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_43;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_43_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_43_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_43_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_43_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_43_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_43_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_43_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_43_8;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_16;
  wire       [28:0]   _zz__zz_accum_fp_3_4;
  wire       [28:0]   _zz__zz_accum_fp_3_4_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_15;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_15_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_15_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_15_3;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_17;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_15_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_15_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_15_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_15_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_15_8;
  wire       [23:0]   _zz__zz_accum_fp_3_6;
  wire       [23:0]   _zz__zz_accum_fp_3_6_1;
  wire       [0:0]    _zz__zz_accum_fp_3_6_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_19;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_19_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_19_2;
  wire       [7:0]    _zz__zz_accum_fp_3;
  wire       [9:0]    _zz__zz_accum_fp_3_8;
  wire       [9:0]    _zz__zz_accum_fp_3_8_1;
  wire       [4:0]    _zz__zz_accum_fp_3_9;
  wire       [23:0]   _zz__zz_accum_fp_3_13;
  wire       [23:0]   _zz__zz_accum_fp_3_13_1;
  wire       [0:0]    _zz__zz_accum_fp_3_13_2;
  wire       [26:0]   _zz__zz_accum_fp_3_13_3;
  wire       [26:0]   _zz__zz_accum_fp_3_13_4;
  wire       [31:0]   _zz_accum_int_3;
  wire       [63:0]   _zz_accum_int_3_1;
  wire       [31:0]   _zz_accum_int_3_2;
  wire       [7:0]    _zz_accum_int_3_3;
  reg        [7:0]    _zz_accum_int_3_4;
  reg        [7:0]    _zz_accum_int_3_5;
  wire       [31:0]   _zz_accum_int_3_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_68;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_68_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_123;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_123_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_123_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_124;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_124_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_124_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_124_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_120;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_120_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_120_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_120_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_120_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_120_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_128;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_128_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_128_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_129;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_129_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_129_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_129_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_125;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_125_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_125_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_125_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_125_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_125_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_38;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_38_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l600_38_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_12_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_12_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_12_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_12_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_12_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_12_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_12_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_12_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_12_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_12_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_12_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_12_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_12_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_12_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_12_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l515_36;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_12_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_12_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l518_74;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l518_74_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l518_74_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l518_74_3;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l518_79;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l518_79_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l518_81;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l518_81_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_81_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_83;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_83_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_83_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l230_71;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_23;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_23_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_23_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_24;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_24_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_24_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_24_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_20;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_20_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l325_20_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l325_20_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_20_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_20_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l368_17;
  wire       [27:0]   _zz__zz_accum_fp_4_2;
  wire       [27:0]   _zz__zz_accum_fp_4_2_1;
  wire       [4:0]    _zz__zz_accum_fp_4_2_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l368_18;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l368_18_1;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_19;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_19_1;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_19_2;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_19_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_49;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_49_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_49_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_50;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_50_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_50_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_53;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_53_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_53_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_54;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_54_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_54_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_54_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_54_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_54_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_54_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_54_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_54_8;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_21;
  wire       [28:0]   _zz__zz_accum_fp_4_4;
  wire       [28:0]   _zz__zz_accum_fp_4_4_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_20;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_20_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_20_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_20_3;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_22;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_20_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_20_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_20_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_20_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_20_8;
  wire       [23:0]   _zz__zz_accum_fp_4_6;
  wire       [23:0]   _zz__zz_accum_fp_4_6_1;
  wire       [0:0]    _zz__zz_accum_fp_4_6_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_24;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_24_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_24_2;
  wire       [7:0]    _zz__zz_accum_fp_4;
  wire       [9:0]    _zz__zz_accum_fp_4_8;
  wire       [9:0]    _zz__zz_accum_fp_4_8_1;
  wire       [4:0]    _zz__zz_accum_fp_4_9;
  wire       [23:0]   _zz__zz_accum_fp_4_13;
  wire       [23:0]   _zz__zz_accum_fp_4_13_1;
  wire       [0:0]    _zz__zz_accum_fp_4_13_2;
  wire       [26:0]   _zz__zz_accum_fp_4_13_3;
  wire       [26:0]   _zz__zz_accum_fp_4_13_4;
  wire       [31:0]   _zz_accum_int_4;
  wire       [63:0]   _zz_accum_int_4_1;
  wire       [31:0]   _zz_accum_int_4_2;
  wire       [7:0]    _zz_accum_int_4_3;
  reg        [7:0]    _zz_accum_int_4_4;
  reg        [7:0]    _zz_accum_int_4_5;
  wire       [31:0]   _zz_accum_int_4_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_75;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_75_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_133;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_133_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_133_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_134;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_134_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_134_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_134_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_130;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_130_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_130_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_130_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_130_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_130_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_138;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_138_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_138_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_139;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_139_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_139_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_139_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_135;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_135_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_135_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_135_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_135_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_135_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_41;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_41_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l600_41_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_13_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_13_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_13_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_13_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_13_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_13_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_13_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_13_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_13_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_13_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_13_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_13_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_13_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_13_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_13_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l515_39;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_13_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_13_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l518_86;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l518_86_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l518_86_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l518_86_3;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l518_91;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l518_91_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l518_93;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l518_93_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_93_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_95;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_95_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_95_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l230_78;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_28;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_28_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_28_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_29;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_29_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_29_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_29_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_25;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_25_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l325_25_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l325_25_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_25_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_25_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l368_21;
  wire       [27:0]   _zz__zz_accum_fp_5_2;
  wire       [27:0]   _zz__zz_accum_fp_5_2_1;
  wire       [4:0]    _zz__zz_accum_fp_5_2_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l368_22;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l368_22_1;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_23;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_23_1;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_23_2;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_23_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_60;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_60_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_60_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_61;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_61_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_61_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_64;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_64_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_64_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_65;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_65_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_65_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_65_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_65_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_65_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_65_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_65_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_65_8;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_26;
  wire       [28:0]   _zz__zz_accum_fp_5_4;
  wire       [28:0]   _zz__zz_accum_fp_5_4_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_25;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_25_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_25_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_25_3;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_27;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_25_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_25_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_25_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_25_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_25_8;
  wire       [23:0]   _zz__zz_accum_fp_5_6;
  wire       [23:0]   _zz__zz_accum_fp_5_6_1;
  wire       [0:0]    _zz__zz_accum_fp_5_6_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_29;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_29_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_29_2;
  wire       [7:0]    _zz__zz_accum_fp_5;
  wire       [9:0]    _zz__zz_accum_fp_5_8;
  wire       [9:0]    _zz__zz_accum_fp_5_8_1;
  wire       [4:0]    _zz__zz_accum_fp_5_9;
  wire       [23:0]   _zz__zz_accum_fp_5_13;
  wire       [23:0]   _zz__zz_accum_fp_5_13_1;
  wire       [0:0]    _zz__zz_accum_fp_5_13_2;
  wire       [26:0]   _zz__zz_accum_fp_5_13_3;
  wire       [26:0]   _zz__zz_accum_fp_5_13_4;
  wire       [31:0]   _zz_accum_int_5;
  wire       [63:0]   _zz_accum_int_5_1;
  wire       [31:0]   _zz_accum_int_5_2;
  wire       [7:0]    _zz_accum_int_5_3;
  reg        [7:0]    _zz_accum_int_5_4;
  reg        [7:0]    _zz_accum_int_5_5;
  wire       [31:0]   _zz_accum_int_5_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_82;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_82_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_143;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_143_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_143_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_144;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_144_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_144_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_144_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_140;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_140_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_140_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_140_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_140_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_140_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_148;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_148_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_148_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_149;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_149_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_149_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_149_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_145;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_145_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_145_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_145_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_145_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_145_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_44;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_44_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l600_44_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_14_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_14_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_14_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_14_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_14_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_14_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_14_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_14_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_14_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_14_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_14_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_14_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_14_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_14_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_14_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l515_42;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_14;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_14_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_14_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l518_98;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l518_98_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l518_98_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l518_98_3;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l518_103;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l518_103_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l518_105;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l518_105_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_105_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_107;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_107_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_107_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l230_85;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_33;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_33_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_33_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_34;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_34_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_34_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_34_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_30;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_30_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l325_30_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l325_30_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_30_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_30_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l368_25;
  wire       [27:0]   _zz__zz_accum_fp_6_2;
  wire       [27:0]   _zz__zz_accum_fp_6_2_1;
  wire       [4:0]    _zz__zz_accum_fp_6_2_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l368_26;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l368_26_1;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_27;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_27_1;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_27_2;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_27_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_71;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_71_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_71_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_72;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_72_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_72_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_75;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_75_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_75_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_76;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_76_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_76_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_76_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_76_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_76_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_76_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_76_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_76_8;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_31;
  wire       [28:0]   _zz__zz_accum_fp_6_4;
  wire       [28:0]   _zz__zz_accum_fp_6_4_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_30;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_30_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_30_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_30_3;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_32;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_30_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_30_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_30_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_30_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_30_8;
  wire       [23:0]   _zz__zz_accum_fp_6_6;
  wire       [23:0]   _zz__zz_accum_fp_6_6_1;
  wire       [0:0]    _zz__zz_accum_fp_6_6_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_34;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_34_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_34_2;
  wire       [7:0]    _zz__zz_accum_fp_6;
  wire       [9:0]    _zz__zz_accum_fp_6_8;
  wire       [9:0]    _zz__zz_accum_fp_6_8_1;
  wire       [4:0]    _zz__zz_accum_fp_6_9;
  wire       [23:0]   _zz__zz_accum_fp_6_13;
  wire       [23:0]   _zz__zz_accum_fp_6_13_1;
  wire       [0:0]    _zz__zz_accum_fp_6_13_2;
  wire       [26:0]   _zz__zz_accum_fp_6_13_3;
  wire       [26:0]   _zz__zz_accum_fp_6_13_4;
  wire       [31:0]   _zz_accum_int_6;
  wire       [63:0]   _zz_accum_int_6_1;
  wire       [31:0]   _zz_accum_int_6_2;
  wire       [7:0]    _zz_accum_int_6_3;
  reg        [7:0]    _zz_accum_int_6_4;
  reg        [7:0]    _zz_accum_int_6_5;
  wire       [31:0]   _zz_accum_int_6_6;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_89;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l230_89_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_153;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_153_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_153_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_154;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_154_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_154_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_154_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_150;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_150_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_150_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_150_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_150_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_150_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_158;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_158_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l565_158_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_159;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_159_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_159_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l565_159_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_155;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_155_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_155_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l565_155_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_155_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l565_155_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_47;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l600_47_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l600_47_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_15;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_15_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_15_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_15_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_15_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_15_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_15_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_15_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l603_15_8;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_15_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_15_10;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_15_11;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_15_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l603_15_13;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l603_15_14;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l515_45;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_15;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_15_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_15_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l518_110;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l518_110_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l518_110_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l518_110_3;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l518_115;
  wire       [32:0]   _zz__zz_when_Fp16Ops_l518_115_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l518_117;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l518_117_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_117_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_119;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_119_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_119_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l230_92;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_38;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_38_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_38_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_39;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_39_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_39_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_39_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_35;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_35_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l325_35_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l325_35_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_35_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_35_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l368_29;
  wire       [27:0]   _zz__zz_accum_fp_7_2;
  wire       [27:0]   _zz__zz_accum_fp_7_2_1;
  wire       [4:0]    _zz__zz_accum_fp_7_2_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l368_30;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l368_30_1;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_31;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_31_1;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_31_2;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_31_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_82;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_82_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_82_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_83;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_83_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_83_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_86;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_86_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l377_86_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_87;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_87_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_87_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_87_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_87_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l377_87_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_87_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_87_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l377_87_8;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_36;
  wire       [28:0]   _zz__zz_accum_fp_7_4;
  wire       [28:0]   _zz__zz_accum_fp_7_4_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_35;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_35_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_35_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_35_3;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_37;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_35_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_35_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_35_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_35_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_35_8;
  wire       [23:0]   _zz__zz_accum_fp_7_6;
  wire       [23:0]   _zz__zz_accum_fp_7_6_1;
  wire       [0:0]    _zz__zz_accum_fp_7_6_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_39;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_39_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_39_2;
  wire       [7:0]    _zz__zz_accum_fp_7;
  wire       [9:0]    _zz__zz_accum_fp_7_8;
  wire       [9:0]    _zz__zz_accum_fp_7_8_1;
  wire       [4:0]    _zz__zz_accum_fp_7_9;
  wire       [23:0]   _zz__zz_accum_fp_7_13;
  wire       [23:0]   _zz__zz_accum_fp_7_13_1;
  wire       [0:0]    _zz__zz_accum_fp_7_13_2;
  wire       [26:0]   _zz__zz_accum_fp_7_13_3;
  wire       [26:0]   _zz__zz_accum_fp_7_13_4;
  wire       [31:0]   _zz_accum_int_7;
  wire       [63:0]   _zz_accum_int_7_1;
  wire       [31:0]   _zz_accum_int_7_2;
  wire       [7:0]    _zz_accum_int_7_3;
  reg        [7:0]    _zz_accum_int_7_4;
  reg        [7:0]    _zz_accum_int_7_5;
  wire       [31:0]   _zz_accum_int_7_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_16;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_16_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_16_2;
  wire       [4:0]    _zz__zz_result_raw_reg_0_4;
  wire       [5:0]    _zz__zz_result_raw_reg_0_4_1;
  wire       [5:0]    _zz__zz_result_raw_reg_0_4_2;
  wire       [5:0]    _zz__zz_result_raw_reg_0_4_3;
  wire       [32:0]   _zz__zz_result_raw_reg_0_9;
  wire       [32:0]   _zz__zz_result_raw_reg_0_9_1;
  wire       [10:0]   _zz__zz_result_raw_reg_0_10;
  wire       [10:0]   _zz__zz_result_raw_reg_0_10_1;
  wire       [0:0]    _zz__zz_result_raw_reg_0_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_122;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_122_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_122_2;
  wire       [4:0]    _zz__zz_result_raw_reg_0;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_17;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_17_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_17_2;
  wire       [4:0]    _zz__zz_result_raw_reg_1_4;
  wire       [5:0]    _zz__zz_result_raw_reg_1_4_1;
  wire       [5:0]    _zz__zz_result_raw_reg_1_4_2;
  wire       [5:0]    _zz__zz_result_raw_reg_1_4_3;
  wire       [32:0]   _zz__zz_result_raw_reg_1_9;
  wire       [32:0]   _zz__zz_result_raw_reg_1_9_1;
  wire       [10:0]   _zz__zz_result_raw_reg_1_10;
  wire       [10:0]   _zz__zz_result_raw_reg_1_10_1;
  wire       [0:0]    _zz__zz_result_raw_reg_1_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_125;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_125_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_125_2;
  wire       [4:0]    _zz__zz_result_raw_reg_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_18;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_18_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_18_2;
  wire       [4:0]    _zz__zz_result_raw_reg_2_4;
  wire       [5:0]    _zz__zz_result_raw_reg_2_4_1;
  wire       [5:0]    _zz__zz_result_raw_reg_2_4_2;
  wire       [5:0]    _zz__zz_result_raw_reg_2_4_3;
  wire       [32:0]   _zz__zz_result_raw_reg_2_9;
  wire       [32:0]   _zz__zz_result_raw_reg_2_9_1;
  wire       [10:0]   _zz__zz_result_raw_reg_2_10;
  wire       [10:0]   _zz__zz_result_raw_reg_2_10_1;
  wire       [0:0]    _zz__zz_result_raw_reg_2_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_128;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_128_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_128_2;
  wire       [4:0]    _zz__zz_result_raw_reg_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_19;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_19_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_19_2;
  wire       [4:0]    _zz__zz_result_raw_reg_3_4;
  wire       [5:0]    _zz__zz_result_raw_reg_3_4_1;
  wire       [5:0]    _zz__zz_result_raw_reg_3_4_2;
  wire       [5:0]    _zz__zz_result_raw_reg_3_4_3;
  wire       [32:0]   _zz__zz_result_raw_reg_3_9;
  wire       [32:0]   _zz__zz_result_raw_reg_3_9_1;
  wire       [10:0]   _zz__zz_result_raw_reg_3_10;
  wire       [10:0]   _zz__zz_result_raw_reg_3_10_1;
  wire       [0:0]    _zz__zz_result_raw_reg_3_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_131;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_131_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_131_2;
  wire       [4:0]    _zz__zz_result_raw_reg_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_20;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_20_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_20_2;
  wire       [4:0]    _zz__zz_result_raw_reg_4_4;
  wire       [5:0]    _zz__zz_result_raw_reg_4_4_1;
  wire       [5:0]    _zz__zz_result_raw_reg_4_4_2;
  wire       [5:0]    _zz__zz_result_raw_reg_4_4_3;
  wire       [32:0]   _zz__zz_result_raw_reg_4_9;
  wire       [32:0]   _zz__zz_result_raw_reg_4_9_1;
  wire       [10:0]   _zz__zz_result_raw_reg_4_10;
  wire       [10:0]   _zz__zz_result_raw_reg_4_10_1;
  wire       [0:0]    _zz__zz_result_raw_reg_4_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_134;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_134_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_134_2;
  wire       [4:0]    _zz__zz_result_raw_reg_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_21;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_21_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_21_2;
  wire       [4:0]    _zz__zz_result_raw_reg_5_4;
  wire       [5:0]    _zz__zz_result_raw_reg_5_4_1;
  wire       [5:0]    _zz__zz_result_raw_reg_5_4_2;
  wire       [5:0]    _zz__zz_result_raw_reg_5_4_3;
  wire       [32:0]   _zz__zz_result_raw_reg_5_9;
  wire       [32:0]   _zz__zz_result_raw_reg_5_9_1;
  wire       [10:0]   _zz__zz_result_raw_reg_5_10;
  wire       [10:0]   _zz__zz_result_raw_reg_5_10_1;
  wire       [0:0]    _zz__zz_result_raw_reg_5_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_137;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_137_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_137_2;
  wire       [4:0]    _zz__zz_result_raw_reg_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_22;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_22_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_22_2;
  wire       [4:0]    _zz__zz_result_raw_reg_6_4;
  wire       [5:0]    _zz__zz_result_raw_reg_6_4_1;
  wire       [5:0]    _zz__zz_result_raw_reg_6_4_2;
  wire       [5:0]    _zz__zz_result_raw_reg_6_4_3;
  wire       [32:0]   _zz__zz_result_raw_reg_6_9;
  wire       [32:0]   _zz__zz_result_raw_reg_6_9_1;
  wire       [10:0]   _zz__zz_result_raw_reg_6_10;
  wire       [10:0]   _zz__zz_result_raw_reg_6_10_1;
  wire       [0:0]    _zz__zz_result_raw_reg_6_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_140;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_140_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_140_2;
  wire       [4:0]    _zz__zz_result_raw_reg_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_23;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_23_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_23_2;
  wire       [4:0]    _zz__zz_result_raw_reg_7_4;
  wire       [5:0]    _zz__zz_result_raw_reg_7_4_1;
  wire       [5:0]    _zz__zz_result_raw_reg_7_4_2;
  wire       [5:0]    _zz__zz_result_raw_reg_7_4_3;
  wire       [32:0]   _zz__zz_result_raw_reg_7_9;
  wire       [32:0]   _zz__zz_result_raw_reg_7_9_1;
  wire       [10:0]   _zz__zz_result_raw_reg_7_10;
  wire       [10:0]   _zz__zz_result_raw_reg_7_10_1;
  wire       [0:0]    _zz__zz_result_raw_reg_7_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_143;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_143_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_143_2;
  wire       [4:0]    _zz__zz_result_raw_reg_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_24;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_24_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_24_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_0_4;
  wire       [5:0]    _zz__zz_result_fp16_reg_0_4_1;
  wire       [5:0]    _zz__zz_result_fp16_reg_0_4_2;
  wire       [5:0]    _zz__zz_result_fp16_reg_0_4_3;
  wire       [32:0]   _zz__zz_result_fp16_reg_0_9;
  wire       [32:0]   _zz__zz_result_fp16_reg_0_9_1;
  wire       [10:0]   _zz__zz_result_fp16_reg_0_10;
  wire       [10:0]   _zz__zz_result_fp16_reg_0_10_1;
  wire       [0:0]    _zz__zz_result_fp16_reg_0_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_146;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_146_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_146_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_0;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_25;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_25_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_25_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_1_4;
  wire       [5:0]    _zz__zz_result_fp16_reg_1_4_1;
  wire       [5:0]    _zz__zz_result_fp16_reg_1_4_2;
  wire       [5:0]    _zz__zz_result_fp16_reg_1_4_3;
  wire       [32:0]   _zz__zz_result_fp16_reg_1_9;
  wire       [32:0]   _zz__zz_result_fp16_reg_1_9_1;
  wire       [10:0]   _zz__zz_result_fp16_reg_1_10;
  wire       [10:0]   _zz__zz_result_fp16_reg_1_10_1;
  wire       [0:0]    _zz__zz_result_fp16_reg_1_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_149;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_149_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_149_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_26;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_26_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_26_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_2_4;
  wire       [5:0]    _zz__zz_result_fp16_reg_2_4_1;
  wire       [5:0]    _zz__zz_result_fp16_reg_2_4_2;
  wire       [5:0]    _zz__zz_result_fp16_reg_2_4_3;
  wire       [32:0]   _zz__zz_result_fp16_reg_2_9;
  wire       [32:0]   _zz__zz_result_fp16_reg_2_9_1;
  wire       [10:0]   _zz__zz_result_fp16_reg_2_10;
  wire       [10:0]   _zz__zz_result_fp16_reg_2_10_1;
  wire       [0:0]    _zz__zz_result_fp16_reg_2_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_152;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_152_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_152_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_27;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_27_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_27_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_3_4;
  wire       [5:0]    _zz__zz_result_fp16_reg_3_4_1;
  wire       [5:0]    _zz__zz_result_fp16_reg_3_4_2;
  wire       [5:0]    _zz__zz_result_fp16_reg_3_4_3;
  wire       [32:0]   _zz__zz_result_fp16_reg_3_9;
  wire       [32:0]   _zz__zz_result_fp16_reg_3_9_1;
  wire       [10:0]   _zz__zz_result_fp16_reg_3_10;
  wire       [10:0]   _zz__zz_result_fp16_reg_3_10_1;
  wire       [0:0]    _zz__zz_result_fp16_reg_3_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_155;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_155_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_155_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_28;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_28_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_28_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_4_4;
  wire       [5:0]    _zz__zz_result_fp16_reg_4_4_1;
  wire       [5:0]    _zz__zz_result_fp16_reg_4_4_2;
  wire       [5:0]    _zz__zz_result_fp16_reg_4_4_3;
  wire       [32:0]   _zz__zz_result_fp16_reg_4_9;
  wire       [32:0]   _zz__zz_result_fp16_reg_4_9_1;
  wire       [10:0]   _zz__zz_result_fp16_reg_4_10;
  wire       [10:0]   _zz__zz_result_fp16_reg_4_10_1;
  wire       [0:0]    _zz__zz_result_fp16_reg_4_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_158;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_158_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_158_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_29;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_29_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_29_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_5_4;
  wire       [5:0]    _zz__zz_result_fp16_reg_5_4_1;
  wire       [5:0]    _zz__zz_result_fp16_reg_5_4_2;
  wire       [5:0]    _zz__zz_result_fp16_reg_5_4_3;
  wire       [32:0]   _zz__zz_result_fp16_reg_5_9;
  wire       [32:0]   _zz__zz_result_fp16_reg_5_9_1;
  wire       [10:0]   _zz__zz_result_fp16_reg_5_10;
  wire       [10:0]   _zz__zz_result_fp16_reg_5_10_1;
  wire       [0:0]    _zz__zz_result_fp16_reg_5_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_161;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_161_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_161_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_30;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_30_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_30_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_6_4;
  wire       [5:0]    _zz__zz_result_fp16_reg_6_4_1;
  wire       [5:0]    _zz__zz_result_fp16_reg_6_4_2;
  wire       [5:0]    _zz__zz_result_fp16_reg_6_4_3;
  wire       [32:0]   _zz__zz_result_fp16_reg_6_9;
  wire       [32:0]   _zz__zz_result_fp16_reg_6_9_1;
  wire       [10:0]   _zz__zz_result_fp16_reg_6_10;
  wire       [10:0]   _zz__zz_result_fp16_reg_6_10_1;
  wire       [0:0]    _zz__zz_result_fp16_reg_6_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_164;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_164_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_164_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_31;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_31_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_31_2;
  wire       [4:0]    _zz__zz_result_fp16_reg_7_4;
  wire       [5:0]    _zz__zz_result_fp16_reg_7_4_1;
  wire       [5:0]    _zz__zz_result_fp16_reg_7_4_2;
  wire       [5:0]    _zz__zz_result_fp16_reg_7_4_3;
  wire       [32:0]   _zz__zz_result_fp16_reg_7_9;
  wire       [32:0]   _zz__zz_result_fp16_reg_7_9_1;
  wire       [10:0]   _zz__zz_result_fp16_reg_7_10;
  wire       [10:0]   _zz__zz_result_fp16_reg_7_10_1;
  wire       [0:0]    _zz__zz_result_fp16_reg_7_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_167;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_167_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_167_2;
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
  reg        [31:0]   _zz_when_Fp16Ops_l565;
  wire                _zz_when_Fp16Ops_l565_1;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_2;
  wire                when_Fp16Ops_l90_1;
  wire                when_Fp16Ops_l92_1;
  wire                when_Fp16Ops_l94_1;
  wire                when_Fp16Ops_l96_1;
  wire       [3:0]    _zz_when_Fp16Ops_l565_3;
  wire       [4:0]    _zz_when_Fp16Ops_l565_4;
  wire                when_Fp16Ops_l243;
  reg        [31:0]   _zz_when_Fp16Ops_l565_5;
  wire                _zz_when_Fp16Ops_l565_6;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_7;
  wire                when_Fp16Ops_l90_2;
  wire                when_Fp16Ops_l92_2;
  wire                when_Fp16Ops_l94_2;
  wire                when_Fp16Ops_l96_2;
  wire       [3:0]    _zz_when_Fp16Ops_l565_8;
  wire       [4:0]    _zz_when_Fp16Ops_l565_9;
  wire                when_Fp16Ops_l243_1;
  reg        [31:0]   _zz_when_Fp16Ops_l515;
  wire                _zz_when_Fp16Ops_l515_1;
  wire                when_Fp16Ops_l565;
  wire       [47:0]   _zz_when_Fp16Ops_l587;
  wire                when_Fp16Ops_l587;
  reg        [22:0]   _zz_when_Fp16Ops_l600;
  reg                 _zz_when_Fp16Ops_l600_1;
  wire       [23:0]   _zz_when_Fp16Ops_l600_2;
  wire                when_Fp16Ops_l600;
  wire       [9:0]    _zz_when_Fp16Ops_l603;
  reg        [22:0]   _zz_when_Fp16Ops_l515_2;
  wire                when_Fp16Ops_l603;
  wire                when_Fp16Ops_l605;
  wire                when_Fp16Ops_l567;
  wire                when_Fp16Ops_l569;
  wire                when_Fp16Ops_l571;
  reg        [15:0]   _zz_dequant_fp16_0;
  wire                _zz_dequant_fp16_0_1;
  wire       [23:0]   _zz_dequant_fp16_0_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492;
  wire                when_Fp16Ops_l492;
  wire                when_Fp16Ops_l480;
  wire                when_Fp16Ops_l486;
  wire       [31:0]   _zz_dequant_fp16_0_3;
  wire       [4:0]    _zz_dequant_fp16_0_4;
  wire       [31:0]   _zz_dequant_fp16_0_5;
  reg        [9:0]    _zz_dequant_fp16_0_6;
  reg                 _zz_dequant_fp16_0_7;
  reg                 _zz_dequant_fp16_0_8;
  reg                 _zz_dequant_fp16_0_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518;
  wire       [10:0]   _zz_dequant_fp16_0_10;
  wire                _zz_when_Fp16Ops_l518_1;
  wire       [9:0]    _zz_when_Fp16Ops_l518_2;
  wire       [9:0]    _zz_dequant_fp16_0_11;
  wire                when_Fp16Ops_l515;
  wire                when_Fp16Ops_l516;
  wire                when_Fp16Ops_l517;
  wire                when_Fp16Ops_l518;
  wire                when_Fp16Ops_l519;
  wire                when_Fp16Ops_l520;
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
  reg        [31:0]   _zz_when_Fp16Ops_l565_10;
  wire                _zz_when_Fp16Ops_l565_11;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_12;
  wire                when_Fp16Ops_l90_4;
  wire                when_Fp16Ops_l92_4;
  wire                when_Fp16Ops_l94_4;
  wire                when_Fp16Ops_l96_4;
  wire       [3:0]    _zz_when_Fp16Ops_l565_13;
  wire       [4:0]    _zz_when_Fp16Ops_l565_14;
  wire                when_Fp16Ops_l243_2;
  reg        [31:0]   _zz_when_Fp16Ops_l565_15;
  wire                _zz_when_Fp16Ops_l565_16;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_17;
  wire                when_Fp16Ops_l90_5;
  wire                when_Fp16Ops_l92_5;
  wire                when_Fp16Ops_l94_5;
  wire                when_Fp16Ops_l96_5;
  wire       [3:0]    _zz_when_Fp16Ops_l565_18;
  wire       [4:0]    _zz_when_Fp16Ops_l565_19;
  wire                when_Fp16Ops_l243_3;
  reg        [31:0]   _zz_when_Fp16Ops_l515_3;
  wire                _zz_when_Fp16Ops_l515_4;
  wire                when_Fp16Ops_l565_1;
  wire       [47:0]   _zz_when_Fp16Ops_l587_1;
  wire                when_Fp16Ops_l587_1;
  reg        [22:0]   _zz_when_Fp16Ops_l600_3;
  reg                 _zz_when_Fp16Ops_l600_4;
  wire       [23:0]   _zz_when_Fp16Ops_l600_5;
  wire                when_Fp16Ops_l600_1;
  wire       [9:0]    _zz_when_Fp16Ops_l603_1;
  reg        [22:0]   _zz_when_Fp16Ops_l515_5;
  wire                when_Fp16Ops_l603_1;
  wire                when_Fp16Ops_l605_1;
  wire                when_Fp16Ops_l567_1;
  wire                when_Fp16Ops_l569_1;
  wire                when_Fp16Ops_l571_1;
  reg        [15:0]   _zz_dequant_fp16_1;
  wire                _zz_dequant_fp16_1_1;
  wire       [23:0]   _zz_dequant_fp16_1_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492_1;
  wire                when_Fp16Ops_l492_1;
  wire                when_Fp16Ops_l480_1;
  wire                when_Fp16Ops_l486_1;
  wire       [31:0]   _zz_dequant_fp16_1_3;
  wire       [4:0]    _zz_dequant_fp16_1_4;
  wire       [31:0]   _zz_dequant_fp16_1_5;
  reg        [9:0]    _zz_dequant_fp16_1_6;
  reg                 _zz_dequant_fp16_1_7;
  reg                 _zz_dequant_fp16_1_8;
  reg                 _zz_dequant_fp16_1_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518_3;
  wire       [10:0]   _zz_dequant_fp16_1_10;
  wire                _zz_when_Fp16Ops_l518_4;
  wire       [9:0]    _zz_when_Fp16Ops_l518_5;
  wire       [9:0]    _zz_dequant_fp16_1_11;
  wire                when_Fp16Ops_l515_1;
  wire                when_Fp16Ops_l516_1;
  wire                when_Fp16Ops_l517_1;
  wire                when_Fp16Ops_l518_1;
  wire                when_Fp16Ops_l519_1;
  wire                when_Fp16Ops_l520_1;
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
  reg        [31:0]   _zz_when_Fp16Ops_l565_20;
  wire                _zz_when_Fp16Ops_l565_21;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_22;
  wire                when_Fp16Ops_l90_7;
  wire                when_Fp16Ops_l92_7;
  wire                when_Fp16Ops_l94_7;
  wire                when_Fp16Ops_l96_7;
  wire       [3:0]    _zz_when_Fp16Ops_l565_23;
  wire       [4:0]    _zz_when_Fp16Ops_l565_24;
  wire                when_Fp16Ops_l243_4;
  reg        [31:0]   _zz_when_Fp16Ops_l565_25;
  wire                _zz_when_Fp16Ops_l565_26;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_27;
  wire                when_Fp16Ops_l90_8;
  wire                when_Fp16Ops_l92_8;
  wire                when_Fp16Ops_l94_8;
  wire                when_Fp16Ops_l96_8;
  wire       [3:0]    _zz_when_Fp16Ops_l565_28;
  wire       [4:0]    _zz_when_Fp16Ops_l565_29;
  wire                when_Fp16Ops_l243_5;
  reg        [31:0]   _zz_when_Fp16Ops_l515_6;
  wire                _zz_when_Fp16Ops_l515_7;
  wire                when_Fp16Ops_l565_2;
  wire       [47:0]   _zz_when_Fp16Ops_l587_2;
  wire                when_Fp16Ops_l587_2;
  reg        [22:0]   _zz_when_Fp16Ops_l600_6;
  reg                 _zz_when_Fp16Ops_l600_7;
  wire       [23:0]   _zz_when_Fp16Ops_l600_8;
  wire                when_Fp16Ops_l600_2;
  wire       [9:0]    _zz_when_Fp16Ops_l603_2;
  reg        [22:0]   _zz_when_Fp16Ops_l515_8;
  wire                when_Fp16Ops_l603_2;
  wire                when_Fp16Ops_l605_2;
  wire                when_Fp16Ops_l567_2;
  wire                when_Fp16Ops_l569_2;
  wire                when_Fp16Ops_l571_2;
  reg        [15:0]   _zz_dequant_fp16_2;
  wire                _zz_dequant_fp16_2_1;
  wire       [23:0]   _zz_dequant_fp16_2_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492_2;
  wire                when_Fp16Ops_l492_2;
  wire                when_Fp16Ops_l480_2;
  wire                when_Fp16Ops_l486_2;
  wire       [31:0]   _zz_dequant_fp16_2_3;
  wire       [4:0]    _zz_dequant_fp16_2_4;
  wire       [31:0]   _zz_dequant_fp16_2_5;
  reg        [9:0]    _zz_dequant_fp16_2_6;
  reg                 _zz_dequant_fp16_2_7;
  reg                 _zz_dequant_fp16_2_8;
  reg                 _zz_dequant_fp16_2_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518_6;
  wire       [10:0]   _zz_dequant_fp16_2_10;
  wire                _zz_when_Fp16Ops_l518_7;
  wire       [9:0]    _zz_when_Fp16Ops_l518_8;
  wire       [9:0]    _zz_dequant_fp16_2_11;
  wire                when_Fp16Ops_l515_2;
  wire                when_Fp16Ops_l516_2;
  wire                when_Fp16Ops_l517_2;
  wire                when_Fp16Ops_l518_2;
  wire                when_Fp16Ops_l519_2;
  wire                when_Fp16Ops_l520_2;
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
  reg        [31:0]   _zz_when_Fp16Ops_l565_30;
  wire                _zz_when_Fp16Ops_l565_31;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_32;
  wire                when_Fp16Ops_l90_10;
  wire                when_Fp16Ops_l92_10;
  wire                when_Fp16Ops_l94_10;
  wire                when_Fp16Ops_l96_10;
  wire       [3:0]    _zz_when_Fp16Ops_l565_33;
  wire       [4:0]    _zz_when_Fp16Ops_l565_34;
  wire                when_Fp16Ops_l243_6;
  reg        [31:0]   _zz_when_Fp16Ops_l565_35;
  wire                _zz_when_Fp16Ops_l565_36;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_37;
  wire                when_Fp16Ops_l90_11;
  wire                when_Fp16Ops_l92_11;
  wire                when_Fp16Ops_l94_11;
  wire                when_Fp16Ops_l96_11;
  wire       [3:0]    _zz_when_Fp16Ops_l565_38;
  wire       [4:0]    _zz_when_Fp16Ops_l565_39;
  wire                when_Fp16Ops_l243_7;
  reg        [31:0]   _zz_when_Fp16Ops_l515_9;
  wire                _zz_when_Fp16Ops_l515_10;
  wire                when_Fp16Ops_l565_3;
  wire       [47:0]   _zz_when_Fp16Ops_l587_3;
  wire                when_Fp16Ops_l587_3;
  reg        [22:0]   _zz_when_Fp16Ops_l600_9;
  reg                 _zz_when_Fp16Ops_l600_10;
  wire       [23:0]   _zz_when_Fp16Ops_l600_11;
  wire                when_Fp16Ops_l600_3;
  wire       [9:0]    _zz_when_Fp16Ops_l603_3;
  reg        [22:0]   _zz_when_Fp16Ops_l515_11;
  wire                when_Fp16Ops_l603_3;
  wire                when_Fp16Ops_l605_3;
  wire                when_Fp16Ops_l567_3;
  wire                when_Fp16Ops_l569_3;
  wire                when_Fp16Ops_l571_3;
  reg        [15:0]   _zz_dequant_fp16_3;
  wire                _zz_dequant_fp16_3_1;
  wire       [23:0]   _zz_dequant_fp16_3_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492_3;
  wire                when_Fp16Ops_l492_3;
  wire                when_Fp16Ops_l480_3;
  wire                when_Fp16Ops_l486_3;
  wire       [31:0]   _zz_dequant_fp16_3_3;
  wire       [4:0]    _zz_dequant_fp16_3_4;
  wire       [31:0]   _zz_dequant_fp16_3_5;
  reg        [9:0]    _zz_dequant_fp16_3_6;
  reg                 _zz_dequant_fp16_3_7;
  reg                 _zz_dequant_fp16_3_8;
  reg                 _zz_dequant_fp16_3_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518_9;
  wire       [10:0]   _zz_dequant_fp16_3_10;
  wire                _zz_when_Fp16Ops_l518_10;
  wire       [9:0]    _zz_when_Fp16Ops_l518_11;
  wire       [9:0]    _zz_dequant_fp16_3_11;
  wire                when_Fp16Ops_l515_3;
  wire                when_Fp16Ops_l516_3;
  wire                when_Fp16Ops_l517_3;
  wire                when_Fp16Ops_l518_3;
  wire                when_Fp16Ops_l519_3;
  wire                when_Fp16Ops_l520_3;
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
  reg        [31:0]   _zz_when_Fp16Ops_l565_40;
  wire                _zz_when_Fp16Ops_l565_41;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_42;
  wire                when_Fp16Ops_l90_13;
  wire                when_Fp16Ops_l92_13;
  wire                when_Fp16Ops_l94_13;
  wire                when_Fp16Ops_l96_13;
  wire       [3:0]    _zz_when_Fp16Ops_l565_43;
  wire       [4:0]    _zz_when_Fp16Ops_l565_44;
  wire                when_Fp16Ops_l243_8;
  reg        [31:0]   _zz_when_Fp16Ops_l565_45;
  wire                _zz_when_Fp16Ops_l565_46;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_47;
  wire                when_Fp16Ops_l90_14;
  wire                when_Fp16Ops_l92_14;
  wire                when_Fp16Ops_l94_14;
  wire                when_Fp16Ops_l96_14;
  wire       [3:0]    _zz_when_Fp16Ops_l565_48;
  wire       [4:0]    _zz_when_Fp16Ops_l565_49;
  wire                when_Fp16Ops_l243_9;
  reg        [31:0]   _zz_when_Fp16Ops_l515_12;
  wire                _zz_when_Fp16Ops_l515_13;
  wire                when_Fp16Ops_l565_4;
  wire       [47:0]   _zz_when_Fp16Ops_l587_4;
  wire                when_Fp16Ops_l587_4;
  reg        [22:0]   _zz_when_Fp16Ops_l600_12;
  reg                 _zz_when_Fp16Ops_l600_13;
  wire       [23:0]   _zz_when_Fp16Ops_l600_14;
  wire                when_Fp16Ops_l600_4;
  wire       [9:0]    _zz_when_Fp16Ops_l603_4;
  reg        [22:0]   _zz_when_Fp16Ops_l515_14;
  wire                when_Fp16Ops_l603_4;
  wire                when_Fp16Ops_l605_4;
  wire                when_Fp16Ops_l567_4;
  wire                when_Fp16Ops_l569_4;
  wire                when_Fp16Ops_l571_4;
  reg        [15:0]   _zz_dequant_fp16_4;
  wire                _zz_dequant_fp16_4_1;
  wire       [23:0]   _zz_dequant_fp16_4_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492_4;
  wire                when_Fp16Ops_l492_4;
  wire                when_Fp16Ops_l480_4;
  wire                when_Fp16Ops_l486_4;
  wire       [31:0]   _zz_dequant_fp16_4_3;
  wire       [4:0]    _zz_dequant_fp16_4_4;
  wire       [31:0]   _zz_dequant_fp16_4_5;
  reg        [9:0]    _zz_dequant_fp16_4_6;
  reg                 _zz_dequant_fp16_4_7;
  reg                 _zz_dequant_fp16_4_8;
  reg                 _zz_dequant_fp16_4_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518_12;
  wire       [10:0]   _zz_dequant_fp16_4_10;
  wire                _zz_when_Fp16Ops_l518_13;
  wire       [9:0]    _zz_when_Fp16Ops_l518_14;
  wire       [9:0]    _zz_dequant_fp16_4_11;
  wire                when_Fp16Ops_l515_4;
  wire                when_Fp16Ops_l516_4;
  wire                when_Fp16Ops_l517_4;
  wire                when_Fp16Ops_l518_4;
  wire                when_Fp16Ops_l519_4;
  wire                when_Fp16Ops_l520_4;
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
  reg        [31:0]   _zz_when_Fp16Ops_l565_50;
  wire                _zz_when_Fp16Ops_l565_51;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_52;
  wire                when_Fp16Ops_l90_16;
  wire                when_Fp16Ops_l92_16;
  wire                when_Fp16Ops_l94_16;
  wire                when_Fp16Ops_l96_16;
  wire       [3:0]    _zz_when_Fp16Ops_l565_53;
  wire       [4:0]    _zz_when_Fp16Ops_l565_54;
  wire                when_Fp16Ops_l243_10;
  reg        [31:0]   _zz_when_Fp16Ops_l565_55;
  wire                _zz_when_Fp16Ops_l565_56;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_57;
  wire                when_Fp16Ops_l90_17;
  wire                when_Fp16Ops_l92_17;
  wire                when_Fp16Ops_l94_17;
  wire                when_Fp16Ops_l96_17;
  wire       [3:0]    _zz_when_Fp16Ops_l565_58;
  wire       [4:0]    _zz_when_Fp16Ops_l565_59;
  wire                when_Fp16Ops_l243_11;
  reg        [31:0]   _zz_when_Fp16Ops_l515_15;
  wire                _zz_when_Fp16Ops_l515_16;
  wire                when_Fp16Ops_l565_5;
  wire       [47:0]   _zz_when_Fp16Ops_l587_5;
  wire                when_Fp16Ops_l587_5;
  reg        [22:0]   _zz_when_Fp16Ops_l600_15;
  reg                 _zz_when_Fp16Ops_l600_16;
  wire       [23:0]   _zz_when_Fp16Ops_l600_17;
  wire                when_Fp16Ops_l600_5;
  wire       [9:0]    _zz_when_Fp16Ops_l603_5;
  reg        [22:0]   _zz_when_Fp16Ops_l515_17;
  wire                when_Fp16Ops_l603_5;
  wire                when_Fp16Ops_l605_5;
  wire                when_Fp16Ops_l567_5;
  wire                when_Fp16Ops_l569_5;
  wire                when_Fp16Ops_l571_5;
  reg        [15:0]   _zz_dequant_fp16_5;
  wire                _zz_dequant_fp16_5_1;
  wire       [23:0]   _zz_dequant_fp16_5_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492_5;
  wire                when_Fp16Ops_l492_5;
  wire                when_Fp16Ops_l480_5;
  wire                when_Fp16Ops_l486_5;
  wire       [31:0]   _zz_dequant_fp16_5_3;
  wire       [4:0]    _zz_dequant_fp16_5_4;
  wire       [31:0]   _zz_dequant_fp16_5_5;
  reg        [9:0]    _zz_dequant_fp16_5_6;
  reg                 _zz_dequant_fp16_5_7;
  reg                 _zz_dequant_fp16_5_8;
  reg                 _zz_dequant_fp16_5_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518_15;
  wire       [10:0]   _zz_dequant_fp16_5_10;
  wire                _zz_when_Fp16Ops_l518_16;
  wire       [9:0]    _zz_when_Fp16Ops_l518_17;
  wire       [9:0]    _zz_dequant_fp16_5_11;
  wire                when_Fp16Ops_l515_5;
  wire                when_Fp16Ops_l516_5;
  wire                when_Fp16Ops_l517_5;
  wire                when_Fp16Ops_l518_5;
  wire                when_Fp16Ops_l519_5;
  wire                when_Fp16Ops_l520_5;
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
  reg        [31:0]   _zz_when_Fp16Ops_l565_60;
  wire                _zz_when_Fp16Ops_l565_61;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_62;
  wire                when_Fp16Ops_l90_19;
  wire                when_Fp16Ops_l92_19;
  wire                when_Fp16Ops_l94_19;
  wire                when_Fp16Ops_l96_19;
  wire       [3:0]    _zz_when_Fp16Ops_l565_63;
  wire       [4:0]    _zz_when_Fp16Ops_l565_64;
  wire                when_Fp16Ops_l243_12;
  reg        [31:0]   _zz_when_Fp16Ops_l565_65;
  wire                _zz_when_Fp16Ops_l565_66;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_67;
  wire                when_Fp16Ops_l90_20;
  wire                when_Fp16Ops_l92_20;
  wire                when_Fp16Ops_l94_20;
  wire                when_Fp16Ops_l96_20;
  wire       [3:0]    _zz_when_Fp16Ops_l565_68;
  wire       [4:0]    _zz_when_Fp16Ops_l565_69;
  wire                when_Fp16Ops_l243_13;
  reg        [31:0]   _zz_when_Fp16Ops_l515_18;
  wire                _zz_when_Fp16Ops_l515_19;
  wire                when_Fp16Ops_l565_6;
  wire       [47:0]   _zz_when_Fp16Ops_l587_6;
  wire                when_Fp16Ops_l587_6;
  reg        [22:0]   _zz_when_Fp16Ops_l600_18;
  reg                 _zz_when_Fp16Ops_l600_19;
  wire       [23:0]   _zz_when_Fp16Ops_l600_20;
  wire                when_Fp16Ops_l600_6;
  wire       [9:0]    _zz_when_Fp16Ops_l603_6;
  reg        [22:0]   _zz_when_Fp16Ops_l515_20;
  wire                when_Fp16Ops_l603_6;
  wire                when_Fp16Ops_l605_6;
  wire                when_Fp16Ops_l567_6;
  wire                when_Fp16Ops_l569_6;
  wire                when_Fp16Ops_l571_6;
  reg        [15:0]   _zz_dequant_fp16_6;
  wire                _zz_dequant_fp16_6_1;
  wire       [23:0]   _zz_dequant_fp16_6_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492_6;
  wire                when_Fp16Ops_l492_6;
  wire                when_Fp16Ops_l480_6;
  wire                when_Fp16Ops_l486_6;
  wire       [31:0]   _zz_dequant_fp16_6_3;
  wire       [4:0]    _zz_dequant_fp16_6_4;
  wire       [31:0]   _zz_dequant_fp16_6_5;
  reg        [9:0]    _zz_dequant_fp16_6_6;
  reg                 _zz_dequant_fp16_6_7;
  reg                 _zz_dequant_fp16_6_8;
  reg                 _zz_dequant_fp16_6_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518_18;
  wire       [10:0]   _zz_dequant_fp16_6_10;
  wire                _zz_when_Fp16Ops_l518_19;
  wire       [9:0]    _zz_when_Fp16Ops_l518_20;
  wire       [9:0]    _zz_dequant_fp16_6_11;
  wire                when_Fp16Ops_l515_6;
  wire                when_Fp16Ops_l516_6;
  wire                when_Fp16Ops_l517_6;
  wire                when_Fp16Ops_l518_6;
  wire                when_Fp16Ops_l519_6;
  wire                when_Fp16Ops_l520_6;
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
  reg        [31:0]   _zz_when_Fp16Ops_l565_70;
  wire                _zz_when_Fp16Ops_l565_71;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_72;
  wire                when_Fp16Ops_l90_22;
  wire                when_Fp16Ops_l92_22;
  wire                when_Fp16Ops_l94_22;
  wire                when_Fp16Ops_l96_22;
  wire       [3:0]    _zz_when_Fp16Ops_l565_73;
  wire       [4:0]    _zz_when_Fp16Ops_l565_74;
  wire                when_Fp16Ops_l243_14;
  reg        [31:0]   _zz_when_Fp16Ops_l565_75;
  wire                _zz_when_Fp16Ops_l565_76;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_77;
  wire                when_Fp16Ops_l90_23;
  wire                when_Fp16Ops_l92_23;
  wire                when_Fp16Ops_l94_23;
  wire                when_Fp16Ops_l96_23;
  wire       [3:0]    _zz_when_Fp16Ops_l565_78;
  wire       [4:0]    _zz_when_Fp16Ops_l565_79;
  wire                when_Fp16Ops_l243_15;
  reg        [31:0]   _zz_when_Fp16Ops_l515_21;
  wire                _zz_when_Fp16Ops_l515_22;
  wire                when_Fp16Ops_l565_7;
  wire       [47:0]   _zz_when_Fp16Ops_l587_7;
  wire                when_Fp16Ops_l587_7;
  reg        [22:0]   _zz_when_Fp16Ops_l600_21;
  reg                 _zz_when_Fp16Ops_l600_22;
  wire       [23:0]   _zz_when_Fp16Ops_l600_23;
  wire                when_Fp16Ops_l600_7;
  wire       [9:0]    _zz_when_Fp16Ops_l603_7;
  reg        [22:0]   _zz_when_Fp16Ops_l515_23;
  wire                when_Fp16Ops_l603_7;
  wire                when_Fp16Ops_l605_7;
  wire                when_Fp16Ops_l567_7;
  wire                when_Fp16Ops_l569_7;
  wire                when_Fp16Ops_l571_7;
  reg        [15:0]   _zz_dequant_fp16_7;
  wire                _zz_dequant_fp16_7_1;
  wire       [23:0]   _zz_dequant_fp16_7_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492_7;
  wire                when_Fp16Ops_l492_7;
  wire                when_Fp16Ops_l480_7;
  wire                when_Fp16Ops_l486_7;
  wire       [31:0]   _zz_dequant_fp16_7_3;
  wire       [4:0]    _zz_dequant_fp16_7_4;
  wire       [31:0]   _zz_dequant_fp16_7_5;
  reg        [9:0]    _zz_dequant_fp16_7_6;
  reg                 _zz_dequant_fp16_7_7;
  reg                 _zz_dequant_fp16_7_8;
  reg                 _zz_dequant_fp16_7_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518_21;
  wire       [10:0]   _zz_dequant_fp16_7_10;
  wire                _zz_when_Fp16Ops_l518_22;
  wire       [9:0]    _zz_when_Fp16Ops_l518_23;
  wire       [9:0]    _zz_dequant_fp16_7_11;
  wire                when_Fp16Ops_l515_7;
  wire                when_Fp16Ops_l516_7;
  wire                when_Fp16Ops_l517_7;
  wire                when_Fp16Ops_l518_7;
  wire                when_Fp16Ops_l519_7;
  wire                when_Fp16Ops_l520_7;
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
  reg        [31:0]   _zz_when_Fp16Ops_l565_80;
  wire                _zz_when_Fp16Ops_l565_81;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_82;
  wire                when_Fp16Ops_l90_24;
  wire                when_Fp16Ops_l92_24;
  wire                when_Fp16Ops_l94_24;
  wire                when_Fp16Ops_l96_24;
  wire       [3:0]    _zz_when_Fp16Ops_l565_83;
  wire       [4:0]    _zz_when_Fp16Ops_l565_84;
  wire                when_Fp16Ops_l243_16;
  reg        [31:0]   _zz_when_Fp16Ops_l565_85;
  wire                _zz_when_Fp16Ops_l565_86;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_87;
  wire                when_Fp16Ops_l90_25;
  wire                when_Fp16Ops_l92_25;
  wire                when_Fp16Ops_l94_25;
  wire                when_Fp16Ops_l96_25;
  wire       [3:0]    _zz_when_Fp16Ops_l565_88;
  wire       [4:0]    _zz_when_Fp16Ops_l565_89;
  wire                when_Fp16Ops_l243_17;
  reg        [31:0]   _zz_when_Fp16Ops_l515_24;
  wire                _zz_when_Fp16Ops_l515_25;
  wire                when_Fp16Ops_l565_8;
  wire       [47:0]   _zz_when_Fp16Ops_l587_8;
  wire                when_Fp16Ops_l587_8;
  reg        [22:0]   _zz_when_Fp16Ops_l600_24;
  reg                 _zz_when_Fp16Ops_l600_25;
  wire       [23:0]   _zz_when_Fp16Ops_l600_26;
  wire                when_Fp16Ops_l600_8;
  wire       [9:0]    _zz_when_Fp16Ops_l603_8;
  reg        [22:0]   _zz_when_Fp16Ops_l515_26;
  wire                when_Fp16Ops_l603_8;
  wire                when_Fp16Ops_l605_8;
  wire                when_Fp16Ops_l567_8;
  wire                when_Fp16Ops_l569_8;
  wire                when_Fp16Ops_l571_8;
  reg        [15:0]   _zz_when_Fp16Ops_l230_43;
  wire                _zz_when_Fp16Ops_l230_44;
  wire       [23:0]   _zz_when_Fp16Ops_l518_24;
  wire       [9:0]    _zz_when_Fp16Ops_l492_8;
  wire                when_Fp16Ops_l492_8;
  wire                when_Fp16Ops_l480_8;
  wire                when_Fp16Ops_l486_8;
  wire       [31:0]   _zz_when_Fp16Ops_l518_25;
  wire       [4:0]    _zz_when_Fp16Ops_l518_26;
  wire       [31:0]   _zz_when_Fp16Ops_l518_27;
  reg        [9:0]    _zz_when_Fp16Ops_l518_28;
  reg                 _zz_when_Fp16Ops_l518_29;
  reg                 _zz_when_Fp16Ops_l518_30;
  reg                 _zz_when_Fp16Ops_l518_31;
  reg        [9:0]    _zz_when_Fp16Ops_l518_32;
  wire       [10:0]   _zz_when_Fp16Ops_l518_33;
  wire                _zz_when_Fp16Ops_l518_34;
  wire       [9:0]    _zz_when_Fp16Ops_l518_35;
  wire       [9:0]    _zz_when_Fp16Ops_l230_45;
  wire                when_Fp16Ops_l515_8;
  wire                when_Fp16Ops_l516_8;
  wire                when_Fp16Ops_l517_8;
  wire                when_Fp16Ops_l518_8;
  wire                when_Fp16Ops_l519_8;
  wire                when_Fp16Ops_l520_8;
  reg        [31:0]   _zz_when_Fp16Ops_l325;
  wire                _zz_when_Fp16Ops_l325_1;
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
  reg        [2:0]    _zz_when_Fp16Ops_l325_2;
  wire                when_Fp16Ops_l90_26;
  wire                when_Fp16Ops_l92_26;
  wire                when_Fp16Ops_l94_26;
  wire                when_Fp16Ops_l96_26;
  wire       [3:0]    _zz_when_Fp16Ops_l325_3;
  wire       [4:0]    _zz_when_Fp16Ops_l325_4;
  wire                when_Fp16Ops_l243_18;
  reg        [31:0]   _zz_accum_fp_0;
  wire                _zz_when_Fp16Ops_l315;
  wire                _zz_when_Fp16Ops_l315_1;
  wire       [7:0]    _zz_when_Fp16Ops_l350;
  wire       [7:0]    _zz_when_Fp16Ops_l350_1;
  wire                when_Fp16Ops_l324;
  wire                when_Fp16Ops_l325;
  wire                when_Fp16Ops_l318;
  wire                when_Fp16Ops_l319;
  wire                when_Fp16Ops_l313;
  wire                when_Fp16Ops_l315;
  wire                _zz_when_Fp16Ops_l350_2;
  wire                _zz_when_Fp16Ops_l350_3;
  wire       [7:0]    _zz_when_Fp16Ops_l350_4;
  wire       [7:0]    _zz_when_Fp16Ops_l350_5;
  wire       [23:0]   _zz_when_Fp16Ops_l364;
  wire       [23:0]   _zz_when_Fp16Ops_l364_1;
  wire                _zz_when_Fp16Ops_l364_2;
  wire                _zz_when_Fp16Ops_l364_3;
  wire       [7:0]    _zz_when_Fp16Ops_l350_6;
  wire       [7:0]    _zz_when_Fp16Ops_l350_7;
  wire       [26:0]   _zz_when_Fp16Ops_l368;
  wire       [26:0]   _zz_accum_fp_0_1;
  reg        [26:0]   _zz_when_Fp16Ops_l368_1;
  reg                 _zz_accum_fp_0_2;
  wire                when_Fp16Ops_l350;
  wire       [26:0]   _zz_when_Fp16Ops_l368_2;
  wire                when_Fp16Ops_l364;
  reg        [27:0]   _zz_when_Fp16Ops_l368_3;
  wire                when_Fp16Ops_l368;
  wire       [47:0]   _zz_when_Fp16Ops_l377;
  wire       [31:0]   _zz_when_Fp16Ops_l377_1;
  wire       [15:0]   _zz_when_Fp16Ops_l377_2;
  wire                _zz_when_Fp16Ops_l377_3;
  wire       [15:0]   _zz_when_Fp16Ops_l90_197;
  wire       [7:0]    _zz_when_Fp16Ops_l90_198;
  wire                _zz_when_Fp16Ops_l90_199;
  wire       [7:0]    _zz_when_Fp16Ops_l90_200;
  wire       [3:0]    _zz_when_Fp16Ops_l90_201;
  wire                _zz_when_Fp16Ops_l90_202;
  wire       [3:0]    _zz_when_Fp16Ops_l90_203;
  reg        [2:0]    _zz_when_Fp16Ops_l377_4;
  wire                when_Fp16Ops_l90_27;
  wire                when_Fp16Ops_l92_27;
  wire                when_Fp16Ops_l94_27;
  wire                when_Fp16Ops_l96_27;
  wire       [3:0]    _zz_when_Fp16Ops_l377_5;
  wire       [4:0]    _zz_when_Fp16Ops_l377_6;
  wire       [15:0]   _zz_when_Fp16Ops_l90_204;
  wire       [7:0]    _zz_when_Fp16Ops_l90_205;
  wire                _zz_when_Fp16Ops_l377_7;
  wire       [7:0]    _zz_when_Fp16Ops_l90_206;
  wire       [3:0]    _zz_when_Fp16Ops_l90_207;
  wire                _zz_when_Fp16Ops_l90_208;
  wire       [3:0]    _zz_when_Fp16Ops_l90_209;
  reg        [2:0]    _zz_when_Fp16Ops_l377_8;
  wire                when_Fp16Ops_l90_28;
  wire                when_Fp16Ops_l92_28;
  wire                when_Fp16Ops_l94_28;
  wire                when_Fp16Ops_l96_28;
  wire       [3:0]    _zz_when_Fp16Ops_l377_9;
  wire       [5:0]    _zz_when_Fp16Ops_l377_10;
  reg        [27:0]   _zz_accum_fp_0_3;
  reg                 _zz_accum_fp_0_4;
  reg        [9:0]    _zz_when_Fp16Ops_l406;
  wire                when_Fp16Ops_l377;
  wire       [4:0]    _zz_when_Fp16Ops_l406_1;
  wire       [4:0]    _zz_when_Fp16Ops_l406_2;
  wire                when_Fp16Ops_l383;
  wire       [22:0]   _zz_accum_fp_0_5;
  wire       [23:0]   _zz_accum_fp_0_6;
  wire                _zz_when_Fp16Ops_l406_3;
  wire       [9:0]    _zz_when_Fp16Ops_l406_4;
  wire       [22:0]   _zz_accum_fp_0_7;
  wire                when_Fp16Ops_l406;
  wire       [7:0]    _zz_accum_fp_0_8;
  wire       [4:0]    _zz_accum_fp_0_9;
  wire       [25:0]   _zz_accum_fp_0_10;
  wire       [25:0]   _zz_accum_fp_0_11;
  wire       [22:0]   _zz_accum_fp_0_12;
  wire       [23:0]   _zz_accum_fp_0_13;
  wire                _zz_accum_fp_0_14;
  wire                when_Fp16Ops_l409;
  wire                when_Fp16Ops_l412;
  wire                when_Fp16Ops_l314;
  wire                when_Fp16Ops_l320;
  wire                when_MacArrayV2_l264_1;
  wire       [15:0]   _zz_when_Fp16Ops_l230_47;
  reg        [31:0]   _zz_when_Fp16Ops_l565_90;
  wire                _zz_when_Fp16Ops_l565_91;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_92;
  wire                when_Fp16Ops_l90_29;
  wire                when_Fp16Ops_l92_29;
  wire                when_Fp16Ops_l94_29;
  wire                when_Fp16Ops_l96_29;
  wire       [3:0]    _zz_when_Fp16Ops_l565_93;
  wire       [4:0]    _zz_when_Fp16Ops_l565_94;
  wire                when_Fp16Ops_l243_19;
  reg        [31:0]   _zz_when_Fp16Ops_l565_95;
  wire                _zz_when_Fp16Ops_l565_96;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_97;
  wire                when_Fp16Ops_l90_30;
  wire                when_Fp16Ops_l92_30;
  wire                when_Fp16Ops_l94_30;
  wire                when_Fp16Ops_l96_30;
  wire       [3:0]    _zz_when_Fp16Ops_l565_98;
  wire       [4:0]    _zz_when_Fp16Ops_l565_99;
  wire                when_Fp16Ops_l243_20;
  reg        [31:0]   _zz_when_Fp16Ops_l515_27;
  wire                _zz_when_Fp16Ops_l515_28;
  wire                when_Fp16Ops_l565_9;
  wire       [47:0]   _zz_when_Fp16Ops_l587_9;
  wire                when_Fp16Ops_l587_9;
  reg        [22:0]   _zz_when_Fp16Ops_l600_27;
  reg                 _zz_when_Fp16Ops_l600_28;
  wire       [23:0]   _zz_when_Fp16Ops_l600_29;
  wire                when_Fp16Ops_l600_9;
  wire       [9:0]    _zz_when_Fp16Ops_l603_9;
  reg        [22:0]   _zz_when_Fp16Ops_l515_29;
  wire                when_Fp16Ops_l603_9;
  wire                when_Fp16Ops_l605_9;
  wire                when_Fp16Ops_l567_9;
  wire                when_Fp16Ops_l569_9;
  wire                when_Fp16Ops_l571_9;
  reg        [15:0]   _zz_when_Fp16Ops_l230_50;
  wire                _zz_when_Fp16Ops_l230_51;
  wire       [23:0]   _zz_when_Fp16Ops_l518_36;
  wire       [9:0]    _zz_when_Fp16Ops_l492_9;
  wire                when_Fp16Ops_l492_9;
  wire                when_Fp16Ops_l480_9;
  wire                when_Fp16Ops_l486_9;
  wire       [31:0]   _zz_when_Fp16Ops_l518_37;
  wire       [4:0]    _zz_when_Fp16Ops_l518_38;
  wire       [31:0]   _zz_when_Fp16Ops_l518_39;
  reg        [9:0]    _zz_when_Fp16Ops_l518_40;
  reg                 _zz_when_Fp16Ops_l518_41;
  reg                 _zz_when_Fp16Ops_l518_42;
  reg                 _zz_when_Fp16Ops_l518_43;
  reg        [9:0]    _zz_when_Fp16Ops_l518_44;
  wire       [10:0]   _zz_when_Fp16Ops_l518_45;
  wire                _zz_when_Fp16Ops_l518_46;
  wire       [9:0]    _zz_when_Fp16Ops_l518_47;
  wire       [9:0]    _zz_when_Fp16Ops_l230_52;
  wire                when_Fp16Ops_l515_9;
  wire                when_Fp16Ops_l516_9;
  wire                when_Fp16Ops_l517_9;
  wire                when_Fp16Ops_l518_9;
  wire                when_Fp16Ops_l519_9;
  wire                when_Fp16Ops_l520_9;
  reg        [31:0]   _zz_when_Fp16Ops_l325_5;
  wire                _zz_when_Fp16Ops_l325_6;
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
  reg        [2:0]    _zz_when_Fp16Ops_l325_7;
  wire                when_Fp16Ops_l90_31;
  wire                when_Fp16Ops_l92_31;
  wire                when_Fp16Ops_l94_31;
  wire                when_Fp16Ops_l96_31;
  wire       [3:0]    _zz_when_Fp16Ops_l325_8;
  wire       [4:0]    _zz_when_Fp16Ops_l325_9;
  wire                when_Fp16Ops_l243_21;
  reg        [31:0]   _zz_accum_fp_1;
  wire                _zz_when_Fp16Ops_l315_2;
  wire                _zz_when_Fp16Ops_l315_3;
  wire       [7:0]    _zz_when_Fp16Ops_l350_8;
  wire       [7:0]    _zz_when_Fp16Ops_l350_9;
  wire                when_Fp16Ops_l324_1;
  wire                when_Fp16Ops_l325_1;
  wire                when_Fp16Ops_l318_1;
  wire                when_Fp16Ops_l319_1;
  wire                when_Fp16Ops_l313_1;
  wire                when_Fp16Ops_l315_1;
  wire                _zz_when_Fp16Ops_l350_10;
  wire                _zz_when_Fp16Ops_l350_11;
  wire       [7:0]    _zz_when_Fp16Ops_l350_12;
  wire       [7:0]    _zz_when_Fp16Ops_l350_13;
  wire       [23:0]   _zz_when_Fp16Ops_l364_4;
  wire       [23:0]   _zz_when_Fp16Ops_l364_5;
  wire                _zz_when_Fp16Ops_l364_6;
  wire                _zz_when_Fp16Ops_l364_7;
  wire       [7:0]    _zz_when_Fp16Ops_l350_14;
  wire       [7:0]    _zz_when_Fp16Ops_l350_15;
  wire       [26:0]   _zz_when_Fp16Ops_l368_4;
  wire       [26:0]   _zz_accum_fp_1_1;
  reg        [26:0]   _zz_when_Fp16Ops_l368_5;
  reg                 _zz_accum_fp_1_2;
  wire                when_Fp16Ops_l350_1;
  wire       [26:0]   _zz_when_Fp16Ops_l368_6;
  wire                when_Fp16Ops_l364_1;
  reg        [27:0]   _zz_when_Fp16Ops_l368_7;
  wire                when_Fp16Ops_l368_1;
  wire       [47:0]   _zz_when_Fp16Ops_l377_11;
  wire       [31:0]   _zz_when_Fp16Ops_l377_12;
  wire       [15:0]   _zz_when_Fp16Ops_l377_13;
  wire                _zz_when_Fp16Ops_l377_14;
  wire       [15:0]   _zz_when_Fp16Ops_l90_231;
  wire       [7:0]    _zz_when_Fp16Ops_l90_232;
  wire                _zz_when_Fp16Ops_l90_233;
  wire       [7:0]    _zz_when_Fp16Ops_l90_234;
  wire       [3:0]    _zz_when_Fp16Ops_l90_235;
  wire                _zz_when_Fp16Ops_l90_236;
  wire       [3:0]    _zz_when_Fp16Ops_l90_237;
  reg        [2:0]    _zz_when_Fp16Ops_l377_15;
  wire                when_Fp16Ops_l90_32;
  wire                when_Fp16Ops_l92_32;
  wire                when_Fp16Ops_l94_32;
  wire                when_Fp16Ops_l96_32;
  wire       [3:0]    _zz_when_Fp16Ops_l377_16;
  wire       [4:0]    _zz_when_Fp16Ops_l377_17;
  wire       [15:0]   _zz_when_Fp16Ops_l90_238;
  wire       [7:0]    _zz_when_Fp16Ops_l90_239;
  wire                _zz_when_Fp16Ops_l377_18;
  wire       [7:0]    _zz_when_Fp16Ops_l90_240;
  wire       [3:0]    _zz_when_Fp16Ops_l90_241;
  wire                _zz_when_Fp16Ops_l90_242;
  wire       [3:0]    _zz_when_Fp16Ops_l90_243;
  reg        [2:0]    _zz_when_Fp16Ops_l377_19;
  wire                when_Fp16Ops_l90_33;
  wire                when_Fp16Ops_l92_33;
  wire                when_Fp16Ops_l94_33;
  wire                when_Fp16Ops_l96_33;
  wire       [3:0]    _zz_when_Fp16Ops_l377_20;
  wire       [5:0]    _zz_when_Fp16Ops_l377_21;
  reg        [27:0]   _zz_accum_fp_1_3;
  reg                 _zz_accum_fp_1_4;
  reg        [9:0]    _zz_when_Fp16Ops_l406_5;
  wire                when_Fp16Ops_l377_1;
  wire       [4:0]    _zz_when_Fp16Ops_l406_6;
  wire       [4:0]    _zz_when_Fp16Ops_l406_7;
  wire                when_Fp16Ops_l383_1;
  wire       [22:0]   _zz_accum_fp_1_5;
  wire       [23:0]   _zz_accum_fp_1_6;
  wire                _zz_when_Fp16Ops_l406_8;
  wire       [9:0]    _zz_when_Fp16Ops_l406_9;
  wire       [22:0]   _zz_accum_fp_1_7;
  wire                when_Fp16Ops_l406_1;
  wire       [7:0]    _zz_accum_fp_1_8;
  wire       [4:0]    _zz_accum_fp_1_9;
  wire       [25:0]   _zz_accum_fp_1_10;
  wire       [25:0]   _zz_accum_fp_1_11;
  wire       [22:0]   _zz_accum_fp_1_12;
  wire       [23:0]   _zz_accum_fp_1_13;
  wire                _zz_accum_fp_1_14;
  wire                when_Fp16Ops_l409_1;
  wire                when_Fp16Ops_l412_1;
  wire                when_Fp16Ops_l314_1;
  wire                when_Fp16Ops_l320_1;
  wire                when_MacArrayV2_l264_2;
  wire       [15:0]   _zz_when_Fp16Ops_l230_54;
  reg        [31:0]   _zz_when_Fp16Ops_l565_100;
  wire                _zz_when_Fp16Ops_l565_101;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_102;
  wire                when_Fp16Ops_l90_34;
  wire                when_Fp16Ops_l92_34;
  wire                when_Fp16Ops_l94_34;
  wire                when_Fp16Ops_l96_34;
  wire       [3:0]    _zz_when_Fp16Ops_l565_103;
  wire       [4:0]    _zz_when_Fp16Ops_l565_104;
  wire                when_Fp16Ops_l243_22;
  reg        [31:0]   _zz_when_Fp16Ops_l565_105;
  wire                _zz_when_Fp16Ops_l565_106;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_107;
  wire                when_Fp16Ops_l90_35;
  wire                when_Fp16Ops_l92_35;
  wire                when_Fp16Ops_l94_35;
  wire                when_Fp16Ops_l96_35;
  wire       [3:0]    _zz_when_Fp16Ops_l565_108;
  wire       [4:0]    _zz_when_Fp16Ops_l565_109;
  wire                when_Fp16Ops_l243_23;
  reg        [31:0]   _zz_when_Fp16Ops_l515_30;
  wire                _zz_when_Fp16Ops_l515_31;
  wire                when_Fp16Ops_l565_10;
  wire       [47:0]   _zz_when_Fp16Ops_l587_10;
  wire                when_Fp16Ops_l587_10;
  reg        [22:0]   _zz_when_Fp16Ops_l600_30;
  reg                 _zz_when_Fp16Ops_l600_31;
  wire       [23:0]   _zz_when_Fp16Ops_l600_32;
  wire                when_Fp16Ops_l600_10;
  wire       [9:0]    _zz_when_Fp16Ops_l603_10;
  reg        [22:0]   _zz_when_Fp16Ops_l515_32;
  wire                when_Fp16Ops_l603_10;
  wire                when_Fp16Ops_l605_10;
  wire                when_Fp16Ops_l567_10;
  wire                when_Fp16Ops_l569_10;
  wire                when_Fp16Ops_l571_10;
  reg        [15:0]   _zz_when_Fp16Ops_l230_57;
  wire                _zz_when_Fp16Ops_l230_58;
  wire       [23:0]   _zz_when_Fp16Ops_l518_48;
  wire       [9:0]    _zz_when_Fp16Ops_l492_10;
  wire                when_Fp16Ops_l492_10;
  wire                when_Fp16Ops_l480_10;
  wire                when_Fp16Ops_l486_10;
  wire       [31:0]   _zz_when_Fp16Ops_l518_49;
  wire       [4:0]    _zz_when_Fp16Ops_l518_50;
  wire       [31:0]   _zz_when_Fp16Ops_l518_51;
  reg        [9:0]    _zz_when_Fp16Ops_l518_52;
  reg                 _zz_when_Fp16Ops_l518_53;
  reg                 _zz_when_Fp16Ops_l518_54;
  reg                 _zz_when_Fp16Ops_l518_55;
  reg        [9:0]    _zz_when_Fp16Ops_l518_56;
  wire       [10:0]   _zz_when_Fp16Ops_l518_57;
  wire                _zz_when_Fp16Ops_l518_58;
  wire       [9:0]    _zz_when_Fp16Ops_l518_59;
  wire       [9:0]    _zz_when_Fp16Ops_l230_59;
  wire                when_Fp16Ops_l515_10;
  wire                when_Fp16Ops_l516_10;
  wire                when_Fp16Ops_l517_10;
  wire                when_Fp16Ops_l518_10;
  wire                when_Fp16Ops_l519_10;
  wire                when_Fp16Ops_l520_10;
  reg        [31:0]   _zz_when_Fp16Ops_l325_10;
  wire                _zz_when_Fp16Ops_l325_11;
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
  reg        [2:0]    _zz_when_Fp16Ops_l325_12;
  wire                when_Fp16Ops_l90_36;
  wire                when_Fp16Ops_l92_36;
  wire                when_Fp16Ops_l94_36;
  wire                when_Fp16Ops_l96_36;
  wire       [3:0]    _zz_when_Fp16Ops_l325_13;
  wire       [4:0]    _zz_when_Fp16Ops_l325_14;
  wire                when_Fp16Ops_l243_24;
  reg        [31:0]   _zz_accum_fp_2;
  wire                _zz_when_Fp16Ops_l315_4;
  wire                _zz_when_Fp16Ops_l315_5;
  wire       [7:0]    _zz_when_Fp16Ops_l350_16;
  wire       [7:0]    _zz_when_Fp16Ops_l350_17;
  wire                when_Fp16Ops_l324_2;
  wire                when_Fp16Ops_l325_2;
  wire                when_Fp16Ops_l318_2;
  wire                when_Fp16Ops_l319_2;
  wire                when_Fp16Ops_l313_2;
  wire                when_Fp16Ops_l315_2;
  wire                _zz_when_Fp16Ops_l350_18;
  wire                _zz_when_Fp16Ops_l350_19;
  wire       [7:0]    _zz_when_Fp16Ops_l350_20;
  wire       [7:0]    _zz_when_Fp16Ops_l350_21;
  wire       [23:0]   _zz_when_Fp16Ops_l364_8;
  wire       [23:0]   _zz_when_Fp16Ops_l364_9;
  wire                _zz_when_Fp16Ops_l364_10;
  wire                _zz_when_Fp16Ops_l364_11;
  wire       [7:0]    _zz_when_Fp16Ops_l350_22;
  wire       [7:0]    _zz_when_Fp16Ops_l350_23;
  wire       [26:0]   _zz_when_Fp16Ops_l368_8;
  wire       [26:0]   _zz_accum_fp_2_1;
  reg        [26:0]   _zz_when_Fp16Ops_l368_9;
  reg                 _zz_accum_fp_2_2;
  wire                when_Fp16Ops_l350_2;
  wire       [26:0]   _zz_when_Fp16Ops_l368_10;
  wire                when_Fp16Ops_l364_2;
  reg        [27:0]   _zz_when_Fp16Ops_l368_11;
  wire                when_Fp16Ops_l368_2;
  wire       [47:0]   _zz_when_Fp16Ops_l377_22;
  wire       [31:0]   _zz_when_Fp16Ops_l377_23;
  wire       [15:0]   _zz_when_Fp16Ops_l377_24;
  wire                _zz_when_Fp16Ops_l377_25;
  wire       [15:0]   _zz_when_Fp16Ops_l90_265;
  wire       [7:0]    _zz_when_Fp16Ops_l90_266;
  wire                _zz_when_Fp16Ops_l90_267;
  wire       [7:0]    _zz_when_Fp16Ops_l90_268;
  wire       [3:0]    _zz_when_Fp16Ops_l90_269;
  wire                _zz_when_Fp16Ops_l90_270;
  wire       [3:0]    _zz_when_Fp16Ops_l90_271;
  reg        [2:0]    _zz_when_Fp16Ops_l377_26;
  wire                when_Fp16Ops_l90_37;
  wire                when_Fp16Ops_l92_37;
  wire                when_Fp16Ops_l94_37;
  wire                when_Fp16Ops_l96_37;
  wire       [3:0]    _zz_when_Fp16Ops_l377_27;
  wire       [4:0]    _zz_when_Fp16Ops_l377_28;
  wire       [15:0]   _zz_when_Fp16Ops_l90_272;
  wire       [7:0]    _zz_when_Fp16Ops_l90_273;
  wire                _zz_when_Fp16Ops_l377_29;
  wire       [7:0]    _zz_when_Fp16Ops_l90_274;
  wire       [3:0]    _zz_when_Fp16Ops_l90_275;
  wire                _zz_when_Fp16Ops_l90_276;
  wire       [3:0]    _zz_when_Fp16Ops_l90_277;
  reg        [2:0]    _zz_when_Fp16Ops_l377_30;
  wire                when_Fp16Ops_l90_38;
  wire                when_Fp16Ops_l92_38;
  wire                when_Fp16Ops_l94_38;
  wire                when_Fp16Ops_l96_38;
  wire       [3:0]    _zz_when_Fp16Ops_l377_31;
  wire       [5:0]    _zz_when_Fp16Ops_l377_32;
  reg        [27:0]   _zz_accum_fp_2_3;
  reg                 _zz_accum_fp_2_4;
  reg        [9:0]    _zz_when_Fp16Ops_l406_10;
  wire                when_Fp16Ops_l377_2;
  wire       [4:0]    _zz_when_Fp16Ops_l406_11;
  wire       [4:0]    _zz_when_Fp16Ops_l406_12;
  wire                when_Fp16Ops_l383_2;
  wire       [22:0]   _zz_accum_fp_2_5;
  wire       [23:0]   _zz_accum_fp_2_6;
  wire                _zz_when_Fp16Ops_l406_13;
  wire       [9:0]    _zz_when_Fp16Ops_l406_14;
  wire       [22:0]   _zz_accum_fp_2_7;
  wire                when_Fp16Ops_l406_2;
  wire       [7:0]    _zz_accum_fp_2_8;
  wire       [4:0]    _zz_accum_fp_2_9;
  wire       [25:0]   _zz_accum_fp_2_10;
  wire       [25:0]   _zz_accum_fp_2_11;
  wire       [22:0]   _zz_accum_fp_2_12;
  wire       [23:0]   _zz_accum_fp_2_13;
  wire                _zz_accum_fp_2_14;
  wire                when_Fp16Ops_l409_2;
  wire                when_Fp16Ops_l412_2;
  wire                when_Fp16Ops_l314_2;
  wire                when_Fp16Ops_l320_2;
  wire                when_MacArrayV2_l264_3;
  wire       [15:0]   _zz_when_Fp16Ops_l230_61;
  reg        [31:0]   _zz_when_Fp16Ops_l565_110;
  wire                _zz_when_Fp16Ops_l565_111;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_112;
  wire                when_Fp16Ops_l90_39;
  wire                when_Fp16Ops_l92_39;
  wire                when_Fp16Ops_l94_39;
  wire                when_Fp16Ops_l96_39;
  wire       [3:0]    _zz_when_Fp16Ops_l565_113;
  wire       [4:0]    _zz_when_Fp16Ops_l565_114;
  wire                when_Fp16Ops_l243_25;
  reg        [31:0]   _zz_when_Fp16Ops_l565_115;
  wire                _zz_when_Fp16Ops_l565_116;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_117;
  wire                when_Fp16Ops_l90_40;
  wire                when_Fp16Ops_l92_40;
  wire                when_Fp16Ops_l94_40;
  wire                when_Fp16Ops_l96_40;
  wire       [3:0]    _zz_when_Fp16Ops_l565_118;
  wire       [4:0]    _zz_when_Fp16Ops_l565_119;
  wire                when_Fp16Ops_l243_26;
  reg        [31:0]   _zz_when_Fp16Ops_l515_33;
  wire                _zz_when_Fp16Ops_l515_34;
  wire                when_Fp16Ops_l565_11;
  wire       [47:0]   _zz_when_Fp16Ops_l587_11;
  wire                when_Fp16Ops_l587_11;
  reg        [22:0]   _zz_when_Fp16Ops_l600_33;
  reg                 _zz_when_Fp16Ops_l600_34;
  wire       [23:0]   _zz_when_Fp16Ops_l600_35;
  wire                when_Fp16Ops_l600_11;
  wire       [9:0]    _zz_when_Fp16Ops_l603_11;
  reg        [22:0]   _zz_when_Fp16Ops_l515_35;
  wire                when_Fp16Ops_l603_11;
  wire                when_Fp16Ops_l605_11;
  wire                when_Fp16Ops_l567_11;
  wire                when_Fp16Ops_l569_11;
  wire                when_Fp16Ops_l571_11;
  reg        [15:0]   _zz_when_Fp16Ops_l230_64;
  wire                _zz_when_Fp16Ops_l230_65;
  wire       [23:0]   _zz_when_Fp16Ops_l518_60;
  wire       [9:0]    _zz_when_Fp16Ops_l492_11;
  wire                when_Fp16Ops_l492_11;
  wire                when_Fp16Ops_l480_11;
  wire                when_Fp16Ops_l486_11;
  wire       [31:0]   _zz_when_Fp16Ops_l518_61;
  wire       [4:0]    _zz_when_Fp16Ops_l518_62;
  wire       [31:0]   _zz_when_Fp16Ops_l518_63;
  reg        [9:0]    _zz_when_Fp16Ops_l518_64;
  reg                 _zz_when_Fp16Ops_l518_65;
  reg                 _zz_when_Fp16Ops_l518_66;
  reg                 _zz_when_Fp16Ops_l518_67;
  reg        [9:0]    _zz_when_Fp16Ops_l518_68;
  wire       [10:0]   _zz_when_Fp16Ops_l518_69;
  wire                _zz_when_Fp16Ops_l518_70;
  wire       [9:0]    _zz_when_Fp16Ops_l518_71;
  wire       [9:0]    _zz_when_Fp16Ops_l230_66;
  wire                when_Fp16Ops_l515_11;
  wire                when_Fp16Ops_l516_11;
  wire                when_Fp16Ops_l517_11;
  wire                when_Fp16Ops_l518_11;
  wire                when_Fp16Ops_l519_11;
  wire                when_Fp16Ops_l520_11;
  reg        [31:0]   _zz_when_Fp16Ops_l325_15;
  wire                _zz_when_Fp16Ops_l325_16;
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
  reg        [2:0]    _zz_when_Fp16Ops_l325_17;
  wire                when_Fp16Ops_l90_41;
  wire                when_Fp16Ops_l92_41;
  wire                when_Fp16Ops_l94_41;
  wire                when_Fp16Ops_l96_41;
  wire       [3:0]    _zz_when_Fp16Ops_l325_18;
  wire       [4:0]    _zz_when_Fp16Ops_l325_19;
  wire                when_Fp16Ops_l243_27;
  reg        [31:0]   _zz_accum_fp_3;
  wire                _zz_when_Fp16Ops_l315_6;
  wire                _zz_when_Fp16Ops_l315_7;
  wire       [7:0]    _zz_when_Fp16Ops_l350_24;
  wire       [7:0]    _zz_when_Fp16Ops_l350_25;
  wire                when_Fp16Ops_l324_3;
  wire                when_Fp16Ops_l325_3;
  wire                when_Fp16Ops_l318_3;
  wire                when_Fp16Ops_l319_3;
  wire                when_Fp16Ops_l313_3;
  wire                when_Fp16Ops_l315_3;
  wire                _zz_when_Fp16Ops_l350_26;
  wire                _zz_when_Fp16Ops_l350_27;
  wire       [7:0]    _zz_when_Fp16Ops_l350_28;
  wire       [7:0]    _zz_when_Fp16Ops_l350_29;
  wire       [23:0]   _zz_when_Fp16Ops_l364_12;
  wire       [23:0]   _zz_when_Fp16Ops_l364_13;
  wire                _zz_when_Fp16Ops_l364_14;
  wire                _zz_when_Fp16Ops_l364_15;
  wire       [7:0]    _zz_when_Fp16Ops_l350_30;
  wire       [7:0]    _zz_when_Fp16Ops_l350_31;
  wire       [26:0]   _zz_when_Fp16Ops_l368_12;
  wire       [26:0]   _zz_accum_fp_3_1;
  reg        [26:0]   _zz_when_Fp16Ops_l368_13;
  reg                 _zz_accum_fp_3_2;
  wire                when_Fp16Ops_l350_3;
  wire       [26:0]   _zz_when_Fp16Ops_l368_14;
  wire                when_Fp16Ops_l364_3;
  reg        [27:0]   _zz_when_Fp16Ops_l368_15;
  wire                when_Fp16Ops_l368_3;
  wire       [47:0]   _zz_when_Fp16Ops_l377_33;
  wire       [31:0]   _zz_when_Fp16Ops_l377_34;
  wire       [15:0]   _zz_when_Fp16Ops_l377_35;
  wire                _zz_when_Fp16Ops_l377_36;
  wire       [15:0]   _zz_when_Fp16Ops_l90_299;
  wire       [7:0]    _zz_when_Fp16Ops_l90_300;
  wire                _zz_when_Fp16Ops_l90_301;
  wire       [7:0]    _zz_when_Fp16Ops_l90_302;
  wire       [3:0]    _zz_when_Fp16Ops_l90_303;
  wire                _zz_when_Fp16Ops_l90_304;
  wire       [3:0]    _zz_when_Fp16Ops_l90_305;
  reg        [2:0]    _zz_when_Fp16Ops_l377_37;
  wire                when_Fp16Ops_l90_42;
  wire                when_Fp16Ops_l92_42;
  wire                when_Fp16Ops_l94_42;
  wire                when_Fp16Ops_l96_42;
  wire       [3:0]    _zz_when_Fp16Ops_l377_38;
  wire       [4:0]    _zz_when_Fp16Ops_l377_39;
  wire       [15:0]   _zz_when_Fp16Ops_l90_306;
  wire       [7:0]    _zz_when_Fp16Ops_l90_307;
  wire                _zz_when_Fp16Ops_l377_40;
  wire       [7:0]    _zz_when_Fp16Ops_l90_308;
  wire       [3:0]    _zz_when_Fp16Ops_l90_309;
  wire                _zz_when_Fp16Ops_l90_310;
  wire       [3:0]    _zz_when_Fp16Ops_l90_311;
  reg        [2:0]    _zz_when_Fp16Ops_l377_41;
  wire                when_Fp16Ops_l90_43;
  wire                when_Fp16Ops_l92_43;
  wire                when_Fp16Ops_l94_43;
  wire                when_Fp16Ops_l96_43;
  wire       [3:0]    _zz_when_Fp16Ops_l377_42;
  wire       [5:0]    _zz_when_Fp16Ops_l377_43;
  reg        [27:0]   _zz_accum_fp_3_3;
  reg                 _zz_accum_fp_3_4;
  reg        [9:0]    _zz_when_Fp16Ops_l406_15;
  wire                when_Fp16Ops_l377_3;
  wire       [4:0]    _zz_when_Fp16Ops_l406_16;
  wire       [4:0]    _zz_when_Fp16Ops_l406_17;
  wire                when_Fp16Ops_l383_3;
  wire       [22:0]   _zz_accum_fp_3_5;
  wire       [23:0]   _zz_accum_fp_3_6;
  wire                _zz_when_Fp16Ops_l406_18;
  wire       [9:0]    _zz_when_Fp16Ops_l406_19;
  wire       [22:0]   _zz_accum_fp_3_7;
  wire                when_Fp16Ops_l406_3;
  wire       [7:0]    _zz_accum_fp_3_8;
  wire       [4:0]    _zz_accum_fp_3_9;
  wire       [25:0]   _zz_accum_fp_3_10;
  wire       [25:0]   _zz_accum_fp_3_11;
  wire       [22:0]   _zz_accum_fp_3_12;
  wire       [23:0]   _zz_accum_fp_3_13;
  wire                _zz_accum_fp_3_14;
  wire                when_Fp16Ops_l409_3;
  wire                when_Fp16Ops_l412_3;
  wire                when_Fp16Ops_l314_3;
  wire                when_Fp16Ops_l320_3;
  wire                when_MacArrayV2_l264_4;
  wire       [15:0]   _zz_when_Fp16Ops_l230_68;
  reg        [31:0]   _zz_when_Fp16Ops_l565_120;
  wire                _zz_when_Fp16Ops_l565_121;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_122;
  wire                when_Fp16Ops_l90_44;
  wire                when_Fp16Ops_l92_44;
  wire                when_Fp16Ops_l94_44;
  wire                when_Fp16Ops_l96_44;
  wire       [3:0]    _zz_when_Fp16Ops_l565_123;
  wire       [4:0]    _zz_when_Fp16Ops_l565_124;
  wire                when_Fp16Ops_l243_28;
  reg        [31:0]   _zz_when_Fp16Ops_l565_125;
  wire                _zz_when_Fp16Ops_l565_126;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_127;
  wire                when_Fp16Ops_l90_45;
  wire                when_Fp16Ops_l92_45;
  wire                when_Fp16Ops_l94_45;
  wire                when_Fp16Ops_l96_45;
  wire       [3:0]    _zz_when_Fp16Ops_l565_128;
  wire       [4:0]    _zz_when_Fp16Ops_l565_129;
  wire                when_Fp16Ops_l243_29;
  reg        [31:0]   _zz_when_Fp16Ops_l515_36;
  wire                _zz_when_Fp16Ops_l515_37;
  wire                when_Fp16Ops_l565_12;
  wire       [47:0]   _zz_when_Fp16Ops_l587_12;
  wire                when_Fp16Ops_l587_12;
  reg        [22:0]   _zz_when_Fp16Ops_l600_36;
  reg                 _zz_when_Fp16Ops_l600_37;
  wire       [23:0]   _zz_when_Fp16Ops_l600_38;
  wire                when_Fp16Ops_l600_12;
  wire       [9:0]    _zz_when_Fp16Ops_l603_12;
  reg        [22:0]   _zz_when_Fp16Ops_l515_38;
  wire                when_Fp16Ops_l603_12;
  wire                when_Fp16Ops_l605_12;
  wire                when_Fp16Ops_l567_12;
  wire                when_Fp16Ops_l569_12;
  wire                when_Fp16Ops_l571_12;
  reg        [15:0]   _zz_when_Fp16Ops_l230_71;
  wire                _zz_when_Fp16Ops_l230_72;
  wire       [23:0]   _zz_when_Fp16Ops_l518_72;
  wire       [9:0]    _zz_when_Fp16Ops_l492_12;
  wire                when_Fp16Ops_l492_12;
  wire                when_Fp16Ops_l480_12;
  wire                when_Fp16Ops_l486_12;
  wire       [31:0]   _zz_when_Fp16Ops_l518_73;
  wire       [4:0]    _zz_when_Fp16Ops_l518_74;
  wire       [31:0]   _zz_when_Fp16Ops_l518_75;
  reg        [9:0]    _zz_when_Fp16Ops_l518_76;
  reg                 _zz_when_Fp16Ops_l518_77;
  reg                 _zz_when_Fp16Ops_l518_78;
  reg                 _zz_when_Fp16Ops_l518_79;
  reg        [9:0]    _zz_when_Fp16Ops_l518_80;
  wire       [10:0]   _zz_when_Fp16Ops_l518_81;
  wire                _zz_when_Fp16Ops_l518_82;
  wire       [9:0]    _zz_when_Fp16Ops_l518_83;
  wire       [9:0]    _zz_when_Fp16Ops_l230_73;
  wire                when_Fp16Ops_l515_12;
  wire                when_Fp16Ops_l516_12;
  wire                when_Fp16Ops_l517_12;
  wire                when_Fp16Ops_l518_12;
  wire                when_Fp16Ops_l519_12;
  wire                when_Fp16Ops_l520_12;
  reg        [31:0]   _zz_when_Fp16Ops_l325_20;
  wire                _zz_when_Fp16Ops_l325_21;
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
  reg        [2:0]    _zz_when_Fp16Ops_l325_22;
  wire                when_Fp16Ops_l90_46;
  wire                when_Fp16Ops_l92_46;
  wire                when_Fp16Ops_l94_46;
  wire                when_Fp16Ops_l96_46;
  wire       [3:0]    _zz_when_Fp16Ops_l325_23;
  wire       [4:0]    _zz_when_Fp16Ops_l325_24;
  wire                when_Fp16Ops_l243_30;
  reg        [31:0]   _zz_accum_fp_4;
  wire                _zz_when_Fp16Ops_l315_8;
  wire                _zz_when_Fp16Ops_l315_9;
  wire       [7:0]    _zz_when_Fp16Ops_l350_32;
  wire       [7:0]    _zz_when_Fp16Ops_l350_33;
  wire                when_Fp16Ops_l324_4;
  wire                when_Fp16Ops_l325_4;
  wire                when_Fp16Ops_l318_4;
  wire                when_Fp16Ops_l319_4;
  wire                when_Fp16Ops_l313_4;
  wire                when_Fp16Ops_l315_4;
  wire                _zz_when_Fp16Ops_l350_34;
  wire                _zz_when_Fp16Ops_l350_35;
  wire       [7:0]    _zz_when_Fp16Ops_l350_36;
  wire       [7:0]    _zz_when_Fp16Ops_l350_37;
  wire       [23:0]   _zz_when_Fp16Ops_l364_16;
  wire       [23:0]   _zz_when_Fp16Ops_l364_17;
  wire                _zz_when_Fp16Ops_l364_18;
  wire                _zz_when_Fp16Ops_l364_19;
  wire       [7:0]    _zz_when_Fp16Ops_l350_38;
  wire       [7:0]    _zz_when_Fp16Ops_l350_39;
  wire       [26:0]   _zz_when_Fp16Ops_l368_16;
  wire       [26:0]   _zz_accum_fp_4_1;
  reg        [26:0]   _zz_when_Fp16Ops_l368_17;
  reg                 _zz_accum_fp_4_2;
  wire                when_Fp16Ops_l350_4;
  wire       [26:0]   _zz_when_Fp16Ops_l368_18;
  wire                when_Fp16Ops_l364_4;
  reg        [27:0]   _zz_when_Fp16Ops_l368_19;
  wire                when_Fp16Ops_l368_4;
  wire       [47:0]   _zz_when_Fp16Ops_l377_44;
  wire       [31:0]   _zz_when_Fp16Ops_l377_45;
  wire       [15:0]   _zz_when_Fp16Ops_l377_46;
  wire                _zz_when_Fp16Ops_l377_47;
  wire       [15:0]   _zz_when_Fp16Ops_l90_333;
  wire       [7:0]    _zz_when_Fp16Ops_l90_334;
  wire                _zz_when_Fp16Ops_l90_335;
  wire       [7:0]    _zz_when_Fp16Ops_l90_336;
  wire       [3:0]    _zz_when_Fp16Ops_l90_337;
  wire                _zz_when_Fp16Ops_l90_338;
  wire       [3:0]    _zz_when_Fp16Ops_l90_339;
  reg        [2:0]    _zz_when_Fp16Ops_l377_48;
  wire                when_Fp16Ops_l90_47;
  wire                when_Fp16Ops_l92_47;
  wire                when_Fp16Ops_l94_47;
  wire                when_Fp16Ops_l96_47;
  wire       [3:0]    _zz_when_Fp16Ops_l377_49;
  wire       [4:0]    _zz_when_Fp16Ops_l377_50;
  wire       [15:0]   _zz_when_Fp16Ops_l90_340;
  wire       [7:0]    _zz_when_Fp16Ops_l90_341;
  wire                _zz_when_Fp16Ops_l377_51;
  wire       [7:0]    _zz_when_Fp16Ops_l90_342;
  wire       [3:0]    _zz_when_Fp16Ops_l90_343;
  wire                _zz_when_Fp16Ops_l90_344;
  wire       [3:0]    _zz_when_Fp16Ops_l90_345;
  reg        [2:0]    _zz_when_Fp16Ops_l377_52;
  wire                when_Fp16Ops_l90_48;
  wire                when_Fp16Ops_l92_48;
  wire                when_Fp16Ops_l94_48;
  wire                when_Fp16Ops_l96_48;
  wire       [3:0]    _zz_when_Fp16Ops_l377_53;
  wire       [5:0]    _zz_when_Fp16Ops_l377_54;
  reg        [27:0]   _zz_accum_fp_4_3;
  reg                 _zz_accum_fp_4_4;
  reg        [9:0]    _zz_when_Fp16Ops_l406_20;
  wire                when_Fp16Ops_l377_4;
  wire       [4:0]    _zz_when_Fp16Ops_l406_21;
  wire       [4:0]    _zz_when_Fp16Ops_l406_22;
  wire                when_Fp16Ops_l383_4;
  wire       [22:0]   _zz_accum_fp_4_5;
  wire       [23:0]   _zz_accum_fp_4_6;
  wire                _zz_when_Fp16Ops_l406_23;
  wire       [9:0]    _zz_when_Fp16Ops_l406_24;
  wire       [22:0]   _zz_accum_fp_4_7;
  wire                when_Fp16Ops_l406_4;
  wire       [7:0]    _zz_accum_fp_4_8;
  wire       [4:0]    _zz_accum_fp_4_9;
  wire       [25:0]   _zz_accum_fp_4_10;
  wire       [25:0]   _zz_accum_fp_4_11;
  wire       [22:0]   _zz_accum_fp_4_12;
  wire       [23:0]   _zz_accum_fp_4_13;
  wire                _zz_accum_fp_4_14;
  wire                when_Fp16Ops_l409_4;
  wire                when_Fp16Ops_l412_4;
  wire                when_Fp16Ops_l314_4;
  wire                when_Fp16Ops_l320_4;
  wire                when_MacArrayV2_l264_5;
  wire       [15:0]   _zz_when_Fp16Ops_l230_75;
  reg        [31:0]   _zz_when_Fp16Ops_l565_130;
  wire                _zz_when_Fp16Ops_l565_131;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_132;
  wire                when_Fp16Ops_l90_49;
  wire                when_Fp16Ops_l92_49;
  wire                when_Fp16Ops_l94_49;
  wire                when_Fp16Ops_l96_49;
  wire       [3:0]    _zz_when_Fp16Ops_l565_133;
  wire       [4:0]    _zz_when_Fp16Ops_l565_134;
  wire                when_Fp16Ops_l243_31;
  reg        [31:0]   _zz_when_Fp16Ops_l565_135;
  wire                _zz_when_Fp16Ops_l565_136;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_137;
  wire                when_Fp16Ops_l90_50;
  wire                when_Fp16Ops_l92_50;
  wire                when_Fp16Ops_l94_50;
  wire                when_Fp16Ops_l96_50;
  wire       [3:0]    _zz_when_Fp16Ops_l565_138;
  wire       [4:0]    _zz_when_Fp16Ops_l565_139;
  wire                when_Fp16Ops_l243_32;
  reg        [31:0]   _zz_when_Fp16Ops_l515_39;
  wire                _zz_when_Fp16Ops_l515_40;
  wire                when_Fp16Ops_l565_13;
  wire       [47:0]   _zz_when_Fp16Ops_l587_13;
  wire                when_Fp16Ops_l587_13;
  reg        [22:0]   _zz_when_Fp16Ops_l600_39;
  reg                 _zz_when_Fp16Ops_l600_40;
  wire       [23:0]   _zz_when_Fp16Ops_l600_41;
  wire                when_Fp16Ops_l600_13;
  wire       [9:0]    _zz_when_Fp16Ops_l603_13;
  reg        [22:0]   _zz_when_Fp16Ops_l515_41;
  wire                when_Fp16Ops_l603_13;
  wire                when_Fp16Ops_l605_13;
  wire                when_Fp16Ops_l567_13;
  wire                when_Fp16Ops_l569_13;
  wire                when_Fp16Ops_l571_13;
  reg        [15:0]   _zz_when_Fp16Ops_l230_78;
  wire                _zz_when_Fp16Ops_l230_79;
  wire       [23:0]   _zz_when_Fp16Ops_l518_84;
  wire       [9:0]    _zz_when_Fp16Ops_l492_13;
  wire                when_Fp16Ops_l492_13;
  wire                when_Fp16Ops_l480_13;
  wire                when_Fp16Ops_l486_13;
  wire       [31:0]   _zz_when_Fp16Ops_l518_85;
  wire       [4:0]    _zz_when_Fp16Ops_l518_86;
  wire       [31:0]   _zz_when_Fp16Ops_l518_87;
  reg        [9:0]    _zz_when_Fp16Ops_l518_88;
  reg                 _zz_when_Fp16Ops_l518_89;
  reg                 _zz_when_Fp16Ops_l518_90;
  reg                 _zz_when_Fp16Ops_l518_91;
  reg        [9:0]    _zz_when_Fp16Ops_l518_92;
  wire       [10:0]   _zz_when_Fp16Ops_l518_93;
  wire                _zz_when_Fp16Ops_l518_94;
  wire       [9:0]    _zz_when_Fp16Ops_l518_95;
  wire       [9:0]    _zz_when_Fp16Ops_l230_80;
  wire                when_Fp16Ops_l515_13;
  wire                when_Fp16Ops_l516_13;
  wire                when_Fp16Ops_l517_13;
  wire                when_Fp16Ops_l518_13;
  wire                when_Fp16Ops_l519_13;
  wire                when_Fp16Ops_l520_13;
  reg        [31:0]   _zz_when_Fp16Ops_l325_25;
  wire                _zz_when_Fp16Ops_l325_26;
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
  reg        [2:0]    _zz_when_Fp16Ops_l325_27;
  wire                when_Fp16Ops_l90_51;
  wire                when_Fp16Ops_l92_51;
  wire                when_Fp16Ops_l94_51;
  wire                when_Fp16Ops_l96_51;
  wire       [3:0]    _zz_when_Fp16Ops_l325_28;
  wire       [4:0]    _zz_when_Fp16Ops_l325_29;
  wire                when_Fp16Ops_l243_33;
  reg        [31:0]   _zz_accum_fp_5;
  wire                _zz_when_Fp16Ops_l315_10;
  wire                _zz_when_Fp16Ops_l315_11;
  wire       [7:0]    _zz_when_Fp16Ops_l350_40;
  wire       [7:0]    _zz_when_Fp16Ops_l350_41;
  wire                when_Fp16Ops_l324_5;
  wire                when_Fp16Ops_l325_5;
  wire                when_Fp16Ops_l318_5;
  wire                when_Fp16Ops_l319_5;
  wire                when_Fp16Ops_l313_5;
  wire                when_Fp16Ops_l315_5;
  wire                _zz_when_Fp16Ops_l350_42;
  wire                _zz_when_Fp16Ops_l350_43;
  wire       [7:0]    _zz_when_Fp16Ops_l350_44;
  wire       [7:0]    _zz_when_Fp16Ops_l350_45;
  wire       [23:0]   _zz_when_Fp16Ops_l364_20;
  wire       [23:0]   _zz_when_Fp16Ops_l364_21;
  wire                _zz_when_Fp16Ops_l364_22;
  wire                _zz_when_Fp16Ops_l364_23;
  wire       [7:0]    _zz_when_Fp16Ops_l350_46;
  wire       [7:0]    _zz_when_Fp16Ops_l350_47;
  wire       [26:0]   _zz_when_Fp16Ops_l368_20;
  wire       [26:0]   _zz_accum_fp_5_1;
  reg        [26:0]   _zz_when_Fp16Ops_l368_21;
  reg                 _zz_accum_fp_5_2;
  wire                when_Fp16Ops_l350_5;
  wire       [26:0]   _zz_when_Fp16Ops_l368_22;
  wire                when_Fp16Ops_l364_5;
  reg        [27:0]   _zz_when_Fp16Ops_l368_23;
  wire                when_Fp16Ops_l368_5;
  wire       [47:0]   _zz_when_Fp16Ops_l377_55;
  wire       [31:0]   _zz_when_Fp16Ops_l377_56;
  wire       [15:0]   _zz_when_Fp16Ops_l377_57;
  wire                _zz_when_Fp16Ops_l377_58;
  wire       [15:0]   _zz_when_Fp16Ops_l90_367;
  wire       [7:0]    _zz_when_Fp16Ops_l90_368;
  wire                _zz_when_Fp16Ops_l90_369;
  wire       [7:0]    _zz_when_Fp16Ops_l90_370;
  wire       [3:0]    _zz_when_Fp16Ops_l90_371;
  wire                _zz_when_Fp16Ops_l90_372;
  wire       [3:0]    _zz_when_Fp16Ops_l90_373;
  reg        [2:0]    _zz_when_Fp16Ops_l377_59;
  wire                when_Fp16Ops_l90_52;
  wire                when_Fp16Ops_l92_52;
  wire                when_Fp16Ops_l94_52;
  wire                when_Fp16Ops_l96_52;
  wire       [3:0]    _zz_when_Fp16Ops_l377_60;
  wire       [4:0]    _zz_when_Fp16Ops_l377_61;
  wire       [15:0]   _zz_when_Fp16Ops_l90_374;
  wire       [7:0]    _zz_when_Fp16Ops_l90_375;
  wire                _zz_when_Fp16Ops_l377_62;
  wire       [7:0]    _zz_when_Fp16Ops_l90_376;
  wire       [3:0]    _zz_when_Fp16Ops_l90_377;
  wire                _zz_when_Fp16Ops_l90_378;
  wire       [3:0]    _zz_when_Fp16Ops_l90_379;
  reg        [2:0]    _zz_when_Fp16Ops_l377_63;
  wire                when_Fp16Ops_l90_53;
  wire                when_Fp16Ops_l92_53;
  wire                when_Fp16Ops_l94_53;
  wire                when_Fp16Ops_l96_53;
  wire       [3:0]    _zz_when_Fp16Ops_l377_64;
  wire       [5:0]    _zz_when_Fp16Ops_l377_65;
  reg        [27:0]   _zz_accum_fp_5_3;
  reg                 _zz_accum_fp_5_4;
  reg        [9:0]    _zz_when_Fp16Ops_l406_25;
  wire                when_Fp16Ops_l377_5;
  wire       [4:0]    _zz_when_Fp16Ops_l406_26;
  wire       [4:0]    _zz_when_Fp16Ops_l406_27;
  wire                when_Fp16Ops_l383_5;
  wire       [22:0]   _zz_accum_fp_5_5;
  wire       [23:0]   _zz_accum_fp_5_6;
  wire                _zz_when_Fp16Ops_l406_28;
  wire       [9:0]    _zz_when_Fp16Ops_l406_29;
  wire       [22:0]   _zz_accum_fp_5_7;
  wire                when_Fp16Ops_l406_5;
  wire       [7:0]    _zz_accum_fp_5_8;
  wire       [4:0]    _zz_accum_fp_5_9;
  wire       [25:0]   _zz_accum_fp_5_10;
  wire       [25:0]   _zz_accum_fp_5_11;
  wire       [22:0]   _zz_accum_fp_5_12;
  wire       [23:0]   _zz_accum_fp_5_13;
  wire                _zz_accum_fp_5_14;
  wire                when_Fp16Ops_l409_5;
  wire                when_Fp16Ops_l412_5;
  wire                when_Fp16Ops_l314_5;
  wire                when_Fp16Ops_l320_5;
  wire                when_MacArrayV2_l264_6;
  wire       [15:0]   _zz_when_Fp16Ops_l230_82;
  reg        [31:0]   _zz_when_Fp16Ops_l565_140;
  wire                _zz_when_Fp16Ops_l565_141;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_142;
  wire                when_Fp16Ops_l90_54;
  wire                when_Fp16Ops_l92_54;
  wire                when_Fp16Ops_l94_54;
  wire                when_Fp16Ops_l96_54;
  wire       [3:0]    _zz_when_Fp16Ops_l565_143;
  wire       [4:0]    _zz_when_Fp16Ops_l565_144;
  wire                when_Fp16Ops_l243_34;
  reg        [31:0]   _zz_when_Fp16Ops_l565_145;
  wire                _zz_when_Fp16Ops_l565_146;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_147;
  wire                when_Fp16Ops_l90_55;
  wire                when_Fp16Ops_l92_55;
  wire                when_Fp16Ops_l94_55;
  wire                when_Fp16Ops_l96_55;
  wire       [3:0]    _zz_when_Fp16Ops_l565_148;
  wire       [4:0]    _zz_when_Fp16Ops_l565_149;
  wire                when_Fp16Ops_l243_35;
  reg        [31:0]   _zz_when_Fp16Ops_l515_42;
  wire                _zz_when_Fp16Ops_l515_43;
  wire                when_Fp16Ops_l565_14;
  wire       [47:0]   _zz_when_Fp16Ops_l587_14;
  wire                when_Fp16Ops_l587_14;
  reg        [22:0]   _zz_when_Fp16Ops_l600_42;
  reg                 _zz_when_Fp16Ops_l600_43;
  wire       [23:0]   _zz_when_Fp16Ops_l600_44;
  wire                when_Fp16Ops_l600_14;
  wire       [9:0]    _zz_when_Fp16Ops_l603_14;
  reg        [22:0]   _zz_when_Fp16Ops_l515_44;
  wire                when_Fp16Ops_l603_14;
  wire                when_Fp16Ops_l605_14;
  wire                when_Fp16Ops_l567_14;
  wire                when_Fp16Ops_l569_14;
  wire                when_Fp16Ops_l571_14;
  reg        [15:0]   _zz_when_Fp16Ops_l230_85;
  wire                _zz_when_Fp16Ops_l230_86;
  wire       [23:0]   _zz_when_Fp16Ops_l518_96;
  wire       [9:0]    _zz_when_Fp16Ops_l492_14;
  wire                when_Fp16Ops_l492_14;
  wire                when_Fp16Ops_l480_14;
  wire                when_Fp16Ops_l486_14;
  wire       [31:0]   _zz_when_Fp16Ops_l518_97;
  wire       [4:0]    _zz_when_Fp16Ops_l518_98;
  wire       [31:0]   _zz_when_Fp16Ops_l518_99;
  reg        [9:0]    _zz_when_Fp16Ops_l518_100;
  reg                 _zz_when_Fp16Ops_l518_101;
  reg                 _zz_when_Fp16Ops_l518_102;
  reg                 _zz_when_Fp16Ops_l518_103;
  reg        [9:0]    _zz_when_Fp16Ops_l518_104;
  wire       [10:0]   _zz_when_Fp16Ops_l518_105;
  wire                _zz_when_Fp16Ops_l518_106;
  wire       [9:0]    _zz_when_Fp16Ops_l518_107;
  wire       [9:0]    _zz_when_Fp16Ops_l230_87;
  wire                when_Fp16Ops_l515_14;
  wire                when_Fp16Ops_l516_14;
  wire                when_Fp16Ops_l517_14;
  wire                when_Fp16Ops_l518_14;
  wire                when_Fp16Ops_l519_14;
  wire                when_Fp16Ops_l520_14;
  reg        [31:0]   _zz_when_Fp16Ops_l325_30;
  wire                _zz_when_Fp16Ops_l325_31;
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
  reg        [2:0]    _zz_when_Fp16Ops_l325_32;
  wire                when_Fp16Ops_l90_56;
  wire                when_Fp16Ops_l92_56;
  wire                when_Fp16Ops_l94_56;
  wire                when_Fp16Ops_l96_56;
  wire       [3:0]    _zz_when_Fp16Ops_l325_33;
  wire       [4:0]    _zz_when_Fp16Ops_l325_34;
  wire                when_Fp16Ops_l243_36;
  reg        [31:0]   _zz_accum_fp_6;
  wire                _zz_when_Fp16Ops_l315_12;
  wire                _zz_when_Fp16Ops_l315_13;
  wire       [7:0]    _zz_when_Fp16Ops_l350_48;
  wire       [7:0]    _zz_when_Fp16Ops_l350_49;
  wire                when_Fp16Ops_l324_6;
  wire                when_Fp16Ops_l325_6;
  wire                when_Fp16Ops_l318_6;
  wire                when_Fp16Ops_l319_6;
  wire                when_Fp16Ops_l313_6;
  wire                when_Fp16Ops_l315_6;
  wire                _zz_when_Fp16Ops_l350_50;
  wire                _zz_when_Fp16Ops_l350_51;
  wire       [7:0]    _zz_when_Fp16Ops_l350_52;
  wire       [7:0]    _zz_when_Fp16Ops_l350_53;
  wire       [23:0]   _zz_when_Fp16Ops_l364_24;
  wire       [23:0]   _zz_when_Fp16Ops_l364_25;
  wire                _zz_when_Fp16Ops_l364_26;
  wire                _zz_when_Fp16Ops_l364_27;
  wire       [7:0]    _zz_when_Fp16Ops_l350_54;
  wire       [7:0]    _zz_when_Fp16Ops_l350_55;
  wire       [26:0]   _zz_when_Fp16Ops_l368_24;
  wire       [26:0]   _zz_accum_fp_6_1;
  reg        [26:0]   _zz_when_Fp16Ops_l368_25;
  reg                 _zz_accum_fp_6_2;
  wire                when_Fp16Ops_l350_6;
  wire       [26:0]   _zz_when_Fp16Ops_l368_26;
  wire                when_Fp16Ops_l364_6;
  reg        [27:0]   _zz_when_Fp16Ops_l368_27;
  wire                when_Fp16Ops_l368_6;
  wire       [47:0]   _zz_when_Fp16Ops_l377_66;
  wire       [31:0]   _zz_when_Fp16Ops_l377_67;
  wire       [15:0]   _zz_when_Fp16Ops_l377_68;
  wire                _zz_when_Fp16Ops_l377_69;
  wire       [15:0]   _zz_when_Fp16Ops_l90_401;
  wire       [7:0]    _zz_when_Fp16Ops_l90_402;
  wire                _zz_when_Fp16Ops_l90_403;
  wire       [7:0]    _zz_when_Fp16Ops_l90_404;
  wire       [3:0]    _zz_when_Fp16Ops_l90_405;
  wire                _zz_when_Fp16Ops_l90_406;
  wire       [3:0]    _zz_when_Fp16Ops_l90_407;
  reg        [2:0]    _zz_when_Fp16Ops_l377_70;
  wire                when_Fp16Ops_l90_57;
  wire                when_Fp16Ops_l92_57;
  wire                when_Fp16Ops_l94_57;
  wire                when_Fp16Ops_l96_57;
  wire       [3:0]    _zz_when_Fp16Ops_l377_71;
  wire       [4:0]    _zz_when_Fp16Ops_l377_72;
  wire       [15:0]   _zz_when_Fp16Ops_l90_408;
  wire       [7:0]    _zz_when_Fp16Ops_l90_409;
  wire                _zz_when_Fp16Ops_l377_73;
  wire       [7:0]    _zz_when_Fp16Ops_l90_410;
  wire       [3:0]    _zz_when_Fp16Ops_l90_411;
  wire                _zz_when_Fp16Ops_l90_412;
  wire       [3:0]    _zz_when_Fp16Ops_l90_413;
  reg        [2:0]    _zz_when_Fp16Ops_l377_74;
  wire                when_Fp16Ops_l90_58;
  wire                when_Fp16Ops_l92_58;
  wire                when_Fp16Ops_l94_58;
  wire                when_Fp16Ops_l96_58;
  wire       [3:0]    _zz_when_Fp16Ops_l377_75;
  wire       [5:0]    _zz_when_Fp16Ops_l377_76;
  reg        [27:0]   _zz_accum_fp_6_3;
  reg                 _zz_accum_fp_6_4;
  reg        [9:0]    _zz_when_Fp16Ops_l406_30;
  wire                when_Fp16Ops_l377_6;
  wire       [4:0]    _zz_when_Fp16Ops_l406_31;
  wire       [4:0]    _zz_when_Fp16Ops_l406_32;
  wire                when_Fp16Ops_l383_6;
  wire       [22:0]   _zz_accum_fp_6_5;
  wire       [23:0]   _zz_accum_fp_6_6;
  wire                _zz_when_Fp16Ops_l406_33;
  wire       [9:0]    _zz_when_Fp16Ops_l406_34;
  wire       [22:0]   _zz_accum_fp_6_7;
  wire                when_Fp16Ops_l406_6;
  wire       [7:0]    _zz_accum_fp_6_8;
  wire       [4:0]    _zz_accum_fp_6_9;
  wire       [25:0]   _zz_accum_fp_6_10;
  wire       [25:0]   _zz_accum_fp_6_11;
  wire       [22:0]   _zz_accum_fp_6_12;
  wire       [23:0]   _zz_accum_fp_6_13;
  wire                _zz_accum_fp_6_14;
  wire                when_Fp16Ops_l409_6;
  wire                when_Fp16Ops_l412_6;
  wire                when_Fp16Ops_l314_6;
  wire                when_Fp16Ops_l320_6;
  wire                when_MacArrayV2_l264_7;
  wire       [15:0]   _zz_when_Fp16Ops_l230_89;
  reg        [31:0]   _zz_when_Fp16Ops_l565_150;
  wire                _zz_when_Fp16Ops_l565_151;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_152;
  wire                when_Fp16Ops_l90_59;
  wire                when_Fp16Ops_l92_59;
  wire                when_Fp16Ops_l94_59;
  wire                when_Fp16Ops_l96_59;
  wire       [3:0]    _zz_when_Fp16Ops_l565_153;
  wire       [4:0]    _zz_when_Fp16Ops_l565_154;
  wire                when_Fp16Ops_l243_37;
  reg        [31:0]   _zz_when_Fp16Ops_l565_155;
  wire                _zz_when_Fp16Ops_l565_156;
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
  reg        [2:0]    _zz_when_Fp16Ops_l565_157;
  wire                when_Fp16Ops_l90_60;
  wire                when_Fp16Ops_l92_60;
  wire                when_Fp16Ops_l94_60;
  wire                when_Fp16Ops_l96_60;
  wire       [3:0]    _zz_when_Fp16Ops_l565_158;
  wire       [4:0]    _zz_when_Fp16Ops_l565_159;
  wire                when_Fp16Ops_l243_38;
  reg        [31:0]   _zz_when_Fp16Ops_l515_45;
  wire                _zz_when_Fp16Ops_l515_46;
  wire                when_Fp16Ops_l565_15;
  wire       [47:0]   _zz_when_Fp16Ops_l587_15;
  wire                when_Fp16Ops_l587_15;
  reg        [22:0]   _zz_when_Fp16Ops_l600_45;
  reg                 _zz_when_Fp16Ops_l600_46;
  wire       [23:0]   _zz_when_Fp16Ops_l600_47;
  wire                when_Fp16Ops_l600_15;
  wire       [9:0]    _zz_when_Fp16Ops_l603_15;
  reg        [22:0]   _zz_when_Fp16Ops_l515_47;
  wire                when_Fp16Ops_l603_15;
  wire                when_Fp16Ops_l605_15;
  wire                when_Fp16Ops_l567_15;
  wire                when_Fp16Ops_l569_15;
  wire                when_Fp16Ops_l571_15;
  reg        [15:0]   _zz_when_Fp16Ops_l230_92;
  wire                _zz_when_Fp16Ops_l230_93;
  wire       [23:0]   _zz_when_Fp16Ops_l518_108;
  wire       [9:0]    _zz_when_Fp16Ops_l492_15;
  wire                when_Fp16Ops_l492_15;
  wire                when_Fp16Ops_l480_15;
  wire                when_Fp16Ops_l486_15;
  wire       [31:0]   _zz_when_Fp16Ops_l518_109;
  wire       [4:0]    _zz_when_Fp16Ops_l518_110;
  wire       [31:0]   _zz_when_Fp16Ops_l518_111;
  reg        [9:0]    _zz_when_Fp16Ops_l518_112;
  reg                 _zz_when_Fp16Ops_l518_113;
  reg                 _zz_when_Fp16Ops_l518_114;
  reg                 _zz_when_Fp16Ops_l518_115;
  reg        [9:0]    _zz_when_Fp16Ops_l518_116;
  wire       [10:0]   _zz_when_Fp16Ops_l518_117;
  wire                _zz_when_Fp16Ops_l518_118;
  wire       [9:0]    _zz_when_Fp16Ops_l518_119;
  wire       [9:0]    _zz_when_Fp16Ops_l230_94;
  wire                when_Fp16Ops_l515_15;
  wire                when_Fp16Ops_l516_15;
  wire                when_Fp16Ops_l517_15;
  wire                when_Fp16Ops_l518_15;
  wire                when_Fp16Ops_l519_15;
  wire                when_Fp16Ops_l520_15;
  reg        [31:0]   _zz_when_Fp16Ops_l325_35;
  wire                _zz_when_Fp16Ops_l325_36;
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
  reg        [2:0]    _zz_when_Fp16Ops_l325_37;
  wire                when_Fp16Ops_l90_61;
  wire                when_Fp16Ops_l92_61;
  wire                when_Fp16Ops_l94_61;
  wire                when_Fp16Ops_l96_61;
  wire       [3:0]    _zz_when_Fp16Ops_l325_38;
  wire       [4:0]    _zz_when_Fp16Ops_l325_39;
  wire                when_Fp16Ops_l243_39;
  reg        [31:0]   _zz_accum_fp_7;
  wire                _zz_when_Fp16Ops_l315_14;
  wire                _zz_when_Fp16Ops_l315_15;
  wire       [7:0]    _zz_when_Fp16Ops_l350_56;
  wire       [7:0]    _zz_when_Fp16Ops_l350_57;
  wire                when_Fp16Ops_l324_7;
  wire                when_Fp16Ops_l325_7;
  wire                when_Fp16Ops_l318_7;
  wire                when_Fp16Ops_l319_7;
  wire                when_Fp16Ops_l313_7;
  wire                when_Fp16Ops_l315_7;
  wire                _zz_when_Fp16Ops_l350_58;
  wire                _zz_when_Fp16Ops_l350_59;
  wire       [7:0]    _zz_when_Fp16Ops_l350_60;
  wire       [7:0]    _zz_when_Fp16Ops_l350_61;
  wire       [23:0]   _zz_when_Fp16Ops_l364_28;
  wire       [23:0]   _zz_when_Fp16Ops_l364_29;
  wire                _zz_when_Fp16Ops_l364_30;
  wire                _zz_when_Fp16Ops_l364_31;
  wire       [7:0]    _zz_when_Fp16Ops_l350_62;
  wire       [7:0]    _zz_when_Fp16Ops_l350_63;
  wire       [26:0]   _zz_when_Fp16Ops_l368_28;
  wire       [26:0]   _zz_accum_fp_7_1;
  reg        [26:0]   _zz_when_Fp16Ops_l368_29;
  reg                 _zz_accum_fp_7_2;
  wire                when_Fp16Ops_l350_7;
  wire       [26:0]   _zz_when_Fp16Ops_l368_30;
  wire                when_Fp16Ops_l364_7;
  reg        [27:0]   _zz_when_Fp16Ops_l368_31;
  wire                when_Fp16Ops_l368_7;
  wire       [47:0]   _zz_when_Fp16Ops_l377_77;
  wire       [31:0]   _zz_when_Fp16Ops_l377_78;
  wire       [15:0]   _zz_when_Fp16Ops_l377_79;
  wire                _zz_when_Fp16Ops_l377_80;
  wire       [15:0]   _zz_when_Fp16Ops_l90_435;
  wire       [7:0]    _zz_when_Fp16Ops_l90_436;
  wire                _zz_when_Fp16Ops_l90_437;
  wire       [7:0]    _zz_when_Fp16Ops_l90_438;
  wire       [3:0]    _zz_when_Fp16Ops_l90_439;
  wire                _zz_when_Fp16Ops_l90_440;
  wire       [3:0]    _zz_when_Fp16Ops_l90_441;
  reg        [2:0]    _zz_when_Fp16Ops_l377_81;
  wire                when_Fp16Ops_l90_62;
  wire                when_Fp16Ops_l92_62;
  wire                when_Fp16Ops_l94_62;
  wire                when_Fp16Ops_l96_62;
  wire       [3:0]    _zz_when_Fp16Ops_l377_82;
  wire       [4:0]    _zz_when_Fp16Ops_l377_83;
  wire       [15:0]   _zz_when_Fp16Ops_l90_442;
  wire       [7:0]    _zz_when_Fp16Ops_l90_443;
  wire                _zz_when_Fp16Ops_l377_84;
  wire       [7:0]    _zz_when_Fp16Ops_l90_444;
  wire       [3:0]    _zz_when_Fp16Ops_l90_445;
  wire                _zz_when_Fp16Ops_l90_446;
  wire       [3:0]    _zz_when_Fp16Ops_l90_447;
  reg        [2:0]    _zz_when_Fp16Ops_l377_85;
  wire                when_Fp16Ops_l90_63;
  wire                when_Fp16Ops_l92_63;
  wire                when_Fp16Ops_l94_63;
  wire                when_Fp16Ops_l96_63;
  wire       [3:0]    _zz_when_Fp16Ops_l377_86;
  wire       [5:0]    _zz_when_Fp16Ops_l377_87;
  reg        [27:0]   _zz_accum_fp_7_3;
  reg                 _zz_accum_fp_7_4;
  reg        [9:0]    _zz_when_Fp16Ops_l406_35;
  wire                when_Fp16Ops_l377_7;
  wire       [4:0]    _zz_when_Fp16Ops_l406_36;
  wire       [4:0]    _zz_when_Fp16Ops_l406_37;
  wire                when_Fp16Ops_l383_7;
  wire       [22:0]   _zz_accum_fp_7_5;
  wire       [23:0]   _zz_accum_fp_7_6;
  wire                _zz_when_Fp16Ops_l406_38;
  wire       [9:0]    _zz_when_Fp16Ops_l406_39;
  wire       [22:0]   _zz_accum_fp_7_7;
  wire                when_Fp16Ops_l406_7;
  wire       [7:0]    _zz_accum_fp_7_8;
  wire       [4:0]    _zz_accum_fp_7_9;
  wire       [25:0]   _zz_accum_fp_7_10;
  wire       [25:0]   _zz_accum_fp_7_11;
  wire       [22:0]   _zz_accum_fp_7_12;
  wire       [23:0]   _zz_accum_fp_7_13;
  wire                _zz_accum_fp_7_14;
  wire                when_Fp16Ops_l409_7;
  wire                when_Fp16Ops_l412_7;
  wire                when_Fp16Ops_l314_7;
  wire                when_Fp16Ops_l320_7;
  wire                when_MacArrayV2_l279;
  wire                when_MacArrayV2_l282;
  wire                when_MacArrayV2_l311;
  reg        [15:0]   _zz_result_raw_reg_0;
  wire                _zz_result_raw_reg_0_1;
  wire       [23:0]   _zz_result_raw_reg_0_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492_16;
  wire                when_Fp16Ops_l492_16;
  wire                when_Fp16Ops_l480_16;
  wire                when_Fp16Ops_l486_16;
  wire       [31:0]   _zz_result_raw_reg_0_3;
  wire       [4:0]    _zz_result_raw_reg_0_4;
  wire       [31:0]   _zz_result_raw_reg_0_5;
  reg        [9:0]    _zz_result_raw_reg_0_6;
  reg                 _zz_result_raw_reg_0_7;
  reg                 _zz_result_raw_reg_0_8;
  reg                 _zz_result_raw_reg_0_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518_120;
  wire       [10:0]   _zz_result_raw_reg_0_10;
  wire                _zz_when_Fp16Ops_l518_121;
  wire       [9:0]    _zz_when_Fp16Ops_l518_122;
  wire       [9:0]    _zz_result_raw_reg_0_11;
  wire                when_Fp16Ops_l515_16;
  wire                when_Fp16Ops_l516_16;
  wire                when_Fp16Ops_l517_16;
  wire                when_Fp16Ops_l518_16;
  wire                when_Fp16Ops_l519_16;
  wire                when_Fp16Ops_l520_16;
  wire                when_MacArrayV2_l311_1;
  reg        [15:0]   _zz_result_raw_reg_1;
  wire                _zz_result_raw_reg_1_1;
  wire       [23:0]   _zz_result_raw_reg_1_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492_17;
  wire                when_Fp16Ops_l492_17;
  wire                when_Fp16Ops_l480_17;
  wire                when_Fp16Ops_l486_17;
  wire       [31:0]   _zz_result_raw_reg_1_3;
  wire       [4:0]    _zz_result_raw_reg_1_4;
  wire       [31:0]   _zz_result_raw_reg_1_5;
  reg        [9:0]    _zz_result_raw_reg_1_6;
  reg                 _zz_result_raw_reg_1_7;
  reg                 _zz_result_raw_reg_1_8;
  reg                 _zz_result_raw_reg_1_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518_123;
  wire       [10:0]   _zz_result_raw_reg_1_10;
  wire                _zz_when_Fp16Ops_l518_124;
  wire       [9:0]    _zz_when_Fp16Ops_l518_125;
  wire       [9:0]    _zz_result_raw_reg_1_11;
  wire                when_Fp16Ops_l515_17;
  wire                when_Fp16Ops_l516_17;
  wire                when_Fp16Ops_l517_17;
  wire                when_Fp16Ops_l518_17;
  wire                when_Fp16Ops_l519_17;
  wire                when_Fp16Ops_l520_17;
  wire                when_MacArrayV2_l311_2;
  reg        [15:0]   _zz_result_raw_reg_2;
  wire                _zz_result_raw_reg_2_1;
  wire       [23:0]   _zz_result_raw_reg_2_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492_18;
  wire                when_Fp16Ops_l492_18;
  wire                when_Fp16Ops_l480_18;
  wire                when_Fp16Ops_l486_18;
  wire       [31:0]   _zz_result_raw_reg_2_3;
  wire       [4:0]    _zz_result_raw_reg_2_4;
  wire       [31:0]   _zz_result_raw_reg_2_5;
  reg        [9:0]    _zz_result_raw_reg_2_6;
  reg                 _zz_result_raw_reg_2_7;
  reg                 _zz_result_raw_reg_2_8;
  reg                 _zz_result_raw_reg_2_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518_126;
  wire       [10:0]   _zz_result_raw_reg_2_10;
  wire                _zz_when_Fp16Ops_l518_127;
  wire       [9:0]    _zz_when_Fp16Ops_l518_128;
  wire       [9:0]    _zz_result_raw_reg_2_11;
  wire                when_Fp16Ops_l515_18;
  wire                when_Fp16Ops_l516_18;
  wire                when_Fp16Ops_l517_18;
  wire                when_Fp16Ops_l518_18;
  wire                when_Fp16Ops_l519_18;
  wire                when_Fp16Ops_l520_18;
  wire                when_MacArrayV2_l311_3;
  reg        [15:0]   _zz_result_raw_reg_3;
  wire                _zz_result_raw_reg_3_1;
  wire       [23:0]   _zz_result_raw_reg_3_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492_19;
  wire                when_Fp16Ops_l492_19;
  wire                when_Fp16Ops_l480_19;
  wire                when_Fp16Ops_l486_19;
  wire       [31:0]   _zz_result_raw_reg_3_3;
  wire       [4:0]    _zz_result_raw_reg_3_4;
  wire       [31:0]   _zz_result_raw_reg_3_5;
  reg        [9:0]    _zz_result_raw_reg_3_6;
  reg                 _zz_result_raw_reg_3_7;
  reg                 _zz_result_raw_reg_3_8;
  reg                 _zz_result_raw_reg_3_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518_129;
  wire       [10:0]   _zz_result_raw_reg_3_10;
  wire                _zz_when_Fp16Ops_l518_130;
  wire       [9:0]    _zz_when_Fp16Ops_l518_131;
  wire       [9:0]    _zz_result_raw_reg_3_11;
  wire                when_Fp16Ops_l515_19;
  wire                when_Fp16Ops_l516_19;
  wire                when_Fp16Ops_l517_19;
  wire                when_Fp16Ops_l518_19;
  wire                when_Fp16Ops_l519_19;
  wire                when_Fp16Ops_l520_19;
  wire                when_MacArrayV2_l311_4;
  reg        [15:0]   _zz_result_raw_reg_4;
  wire                _zz_result_raw_reg_4_1;
  wire       [23:0]   _zz_result_raw_reg_4_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492_20;
  wire                when_Fp16Ops_l492_20;
  wire                when_Fp16Ops_l480_20;
  wire                when_Fp16Ops_l486_20;
  wire       [31:0]   _zz_result_raw_reg_4_3;
  wire       [4:0]    _zz_result_raw_reg_4_4;
  wire       [31:0]   _zz_result_raw_reg_4_5;
  reg        [9:0]    _zz_result_raw_reg_4_6;
  reg                 _zz_result_raw_reg_4_7;
  reg                 _zz_result_raw_reg_4_8;
  reg                 _zz_result_raw_reg_4_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518_132;
  wire       [10:0]   _zz_result_raw_reg_4_10;
  wire                _zz_when_Fp16Ops_l518_133;
  wire       [9:0]    _zz_when_Fp16Ops_l518_134;
  wire       [9:0]    _zz_result_raw_reg_4_11;
  wire                when_Fp16Ops_l515_20;
  wire                when_Fp16Ops_l516_20;
  wire                when_Fp16Ops_l517_20;
  wire                when_Fp16Ops_l518_20;
  wire                when_Fp16Ops_l519_20;
  wire                when_Fp16Ops_l520_20;
  wire                when_MacArrayV2_l311_5;
  reg        [15:0]   _zz_result_raw_reg_5;
  wire                _zz_result_raw_reg_5_1;
  wire       [23:0]   _zz_result_raw_reg_5_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492_21;
  wire                when_Fp16Ops_l492_21;
  wire                when_Fp16Ops_l480_21;
  wire                when_Fp16Ops_l486_21;
  wire       [31:0]   _zz_result_raw_reg_5_3;
  wire       [4:0]    _zz_result_raw_reg_5_4;
  wire       [31:0]   _zz_result_raw_reg_5_5;
  reg        [9:0]    _zz_result_raw_reg_5_6;
  reg                 _zz_result_raw_reg_5_7;
  reg                 _zz_result_raw_reg_5_8;
  reg                 _zz_result_raw_reg_5_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518_135;
  wire       [10:0]   _zz_result_raw_reg_5_10;
  wire                _zz_when_Fp16Ops_l518_136;
  wire       [9:0]    _zz_when_Fp16Ops_l518_137;
  wire       [9:0]    _zz_result_raw_reg_5_11;
  wire                when_Fp16Ops_l515_21;
  wire                when_Fp16Ops_l516_21;
  wire                when_Fp16Ops_l517_21;
  wire                when_Fp16Ops_l518_21;
  wire                when_Fp16Ops_l519_21;
  wire                when_Fp16Ops_l520_21;
  wire                when_MacArrayV2_l311_6;
  reg        [15:0]   _zz_result_raw_reg_6;
  wire                _zz_result_raw_reg_6_1;
  wire       [23:0]   _zz_result_raw_reg_6_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492_22;
  wire                when_Fp16Ops_l492_22;
  wire                when_Fp16Ops_l480_22;
  wire                when_Fp16Ops_l486_22;
  wire       [31:0]   _zz_result_raw_reg_6_3;
  wire       [4:0]    _zz_result_raw_reg_6_4;
  wire       [31:0]   _zz_result_raw_reg_6_5;
  reg        [9:0]    _zz_result_raw_reg_6_6;
  reg                 _zz_result_raw_reg_6_7;
  reg                 _zz_result_raw_reg_6_8;
  reg                 _zz_result_raw_reg_6_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518_138;
  wire       [10:0]   _zz_result_raw_reg_6_10;
  wire                _zz_when_Fp16Ops_l518_139;
  wire       [9:0]    _zz_when_Fp16Ops_l518_140;
  wire       [9:0]    _zz_result_raw_reg_6_11;
  wire                when_Fp16Ops_l515_22;
  wire                when_Fp16Ops_l516_22;
  wire                when_Fp16Ops_l517_22;
  wire                when_Fp16Ops_l518_22;
  wire                when_Fp16Ops_l519_22;
  wire                when_Fp16Ops_l520_22;
  wire                when_MacArrayV2_l311_7;
  reg        [15:0]   _zz_result_raw_reg_7;
  wire                _zz_result_raw_reg_7_1;
  wire       [23:0]   _zz_result_raw_reg_7_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492_23;
  wire                when_Fp16Ops_l492_23;
  wire                when_Fp16Ops_l480_23;
  wire                when_Fp16Ops_l486_23;
  wire       [31:0]   _zz_result_raw_reg_7_3;
  wire       [4:0]    _zz_result_raw_reg_7_4;
  wire       [31:0]   _zz_result_raw_reg_7_5;
  reg        [9:0]    _zz_result_raw_reg_7_6;
  reg                 _zz_result_raw_reg_7_7;
  reg                 _zz_result_raw_reg_7_8;
  reg                 _zz_result_raw_reg_7_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518_141;
  wire       [10:0]   _zz_result_raw_reg_7_10;
  wire                _zz_when_Fp16Ops_l518_142;
  wire       [9:0]    _zz_when_Fp16Ops_l518_143;
  wire       [9:0]    _zz_result_raw_reg_7_11;
  wire                when_Fp16Ops_l515_23;
  wire                when_Fp16Ops_l516_23;
  wire                when_Fp16Ops_l517_23;
  wire                when_Fp16Ops_l518_23;
  wire                when_Fp16Ops_l519_23;
  wire                when_Fp16Ops_l520_23;
  wire                when_MacArrayV2_l319;
  reg        [15:0]   _zz_result_fp16_reg_0;
  wire                _zz_result_fp16_reg_0_1;
  wire       [23:0]   _zz_result_fp16_reg_0_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492_24;
  wire                when_Fp16Ops_l492_24;
  wire                when_Fp16Ops_l480_24;
  wire                when_Fp16Ops_l486_24;
  wire       [31:0]   _zz_result_fp16_reg_0_3;
  wire       [4:0]    _zz_result_fp16_reg_0_4;
  wire       [31:0]   _zz_result_fp16_reg_0_5;
  reg        [9:0]    _zz_result_fp16_reg_0_6;
  reg                 _zz_result_fp16_reg_0_7;
  reg                 _zz_result_fp16_reg_0_8;
  reg                 _zz_result_fp16_reg_0_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518_144;
  wire       [10:0]   _zz_result_fp16_reg_0_10;
  wire                _zz_when_Fp16Ops_l518_145;
  wire       [9:0]    _zz_when_Fp16Ops_l518_146;
  wire       [9:0]    _zz_result_fp16_reg_0_11;
  wire                when_Fp16Ops_l515_24;
  wire                when_Fp16Ops_l516_24;
  wire                when_Fp16Ops_l517_24;
  wire                when_Fp16Ops_l518_24;
  wire                when_Fp16Ops_l519_24;
  wire                when_Fp16Ops_l520_24;
  reg        [15:0]   _zz_result_fp16_reg_1;
  wire                _zz_result_fp16_reg_1_1;
  wire       [23:0]   _zz_result_fp16_reg_1_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492_25;
  wire                when_Fp16Ops_l492_25;
  wire                when_Fp16Ops_l480_25;
  wire                when_Fp16Ops_l486_25;
  wire       [31:0]   _zz_result_fp16_reg_1_3;
  wire       [4:0]    _zz_result_fp16_reg_1_4;
  wire       [31:0]   _zz_result_fp16_reg_1_5;
  reg        [9:0]    _zz_result_fp16_reg_1_6;
  reg                 _zz_result_fp16_reg_1_7;
  reg                 _zz_result_fp16_reg_1_8;
  reg                 _zz_result_fp16_reg_1_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518_147;
  wire       [10:0]   _zz_result_fp16_reg_1_10;
  wire                _zz_when_Fp16Ops_l518_148;
  wire       [9:0]    _zz_when_Fp16Ops_l518_149;
  wire       [9:0]    _zz_result_fp16_reg_1_11;
  wire                when_Fp16Ops_l515_25;
  wire                when_Fp16Ops_l516_25;
  wire                when_Fp16Ops_l517_25;
  wire                when_Fp16Ops_l518_25;
  wire                when_Fp16Ops_l519_25;
  wire                when_Fp16Ops_l520_25;
  reg        [15:0]   _zz_result_fp16_reg_2;
  wire                _zz_result_fp16_reg_2_1;
  wire       [23:0]   _zz_result_fp16_reg_2_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492_26;
  wire                when_Fp16Ops_l492_26;
  wire                when_Fp16Ops_l480_26;
  wire                when_Fp16Ops_l486_26;
  wire       [31:0]   _zz_result_fp16_reg_2_3;
  wire       [4:0]    _zz_result_fp16_reg_2_4;
  wire       [31:0]   _zz_result_fp16_reg_2_5;
  reg        [9:0]    _zz_result_fp16_reg_2_6;
  reg                 _zz_result_fp16_reg_2_7;
  reg                 _zz_result_fp16_reg_2_8;
  reg                 _zz_result_fp16_reg_2_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518_150;
  wire       [10:0]   _zz_result_fp16_reg_2_10;
  wire                _zz_when_Fp16Ops_l518_151;
  wire       [9:0]    _zz_when_Fp16Ops_l518_152;
  wire       [9:0]    _zz_result_fp16_reg_2_11;
  wire                when_Fp16Ops_l515_26;
  wire                when_Fp16Ops_l516_26;
  wire                when_Fp16Ops_l517_26;
  wire                when_Fp16Ops_l518_26;
  wire                when_Fp16Ops_l519_26;
  wire                when_Fp16Ops_l520_26;
  reg        [15:0]   _zz_result_fp16_reg_3;
  wire                _zz_result_fp16_reg_3_1;
  wire       [23:0]   _zz_result_fp16_reg_3_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492_27;
  wire                when_Fp16Ops_l492_27;
  wire                when_Fp16Ops_l480_27;
  wire                when_Fp16Ops_l486_27;
  wire       [31:0]   _zz_result_fp16_reg_3_3;
  wire       [4:0]    _zz_result_fp16_reg_3_4;
  wire       [31:0]   _zz_result_fp16_reg_3_5;
  reg        [9:0]    _zz_result_fp16_reg_3_6;
  reg                 _zz_result_fp16_reg_3_7;
  reg                 _zz_result_fp16_reg_3_8;
  reg                 _zz_result_fp16_reg_3_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518_153;
  wire       [10:0]   _zz_result_fp16_reg_3_10;
  wire                _zz_when_Fp16Ops_l518_154;
  wire       [9:0]    _zz_when_Fp16Ops_l518_155;
  wire       [9:0]    _zz_result_fp16_reg_3_11;
  wire                when_Fp16Ops_l515_27;
  wire                when_Fp16Ops_l516_27;
  wire                when_Fp16Ops_l517_27;
  wire                when_Fp16Ops_l518_27;
  wire                when_Fp16Ops_l519_27;
  wire                when_Fp16Ops_l520_27;
  reg        [15:0]   _zz_result_fp16_reg_4;
  wire                _zz_result_fp16_reg_4_1;
  wire       [23:0]   _zz_result_fp16_reg_4_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492_28;
  wire                when_Fp16Ops_l492_28;
  wire                when_Fp16Ops_l480_28;
  wire                when_Fp16Ops_l486_28;
  wire       [31:0]   _zz_result_fp16_reg_4_3;
  wire       [4:0]    _zz_result_fp16_reg_4_4;
  wire       [31:0]   _zz_result_fp16_reg_4_5;
  reg        [9:0]    _zz_result_fp16_reg_4_6;
  reg                 _zz_result_fp16_reg_4_7;
  reg                 _zz_result_fp16_reg_4_8;
  reg                 _zz_result_fp16_reg_4_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518_156;
  wire       [10:0]   _zz_result_fp16_reg_4_10;
  wire                _zz_when_Fp16Ops_l518_157;
  wire       [9:0]    _zz_when_Fp16Ops_l518_158;
  wire       [9:0]    _zz_result_fp16_reg_4_11;
  wire                when_Fp16Ops_l515_28;
  wire                when_Fp16Ops_l516_28;
  wire                when_Fp16Ops_l517_28;
  wire                when_Fp16Ops_l518_28;
  wire                when_Fp16Ops_l519_28;
  wire                when_Fp16Ops_l520_28;
  reg        [15:0]   _zz_result_fp16_reg_5;
  wire                _zz_result_fp16_reg_5_1;
  wire       [23:0]   _zz_result_fp16_reg_5_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492_29;
  wire                when_Fp16Ops_l492_29;
  wire                when_Fp16Ops_l480_29;
  wire                when_Fp16Ops_l486_29;
  wire       [31:0]   _zz_result_fp16_reg_5_3;
  wire       [4:0]    _zz_result_fp16_reg_5_4;
  wire       [31:0]   _zz_result_fp16_reg_5_5;
  reg        [9:0]    _zz_result_fp16_reg_5_6;
  reg                 _zz_result_fp16_reg_5_7;
  reg                 _zz_result_fp16_reg_5_8;
  reg                 _zz_result_fp16_reg_5_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518_159;
  wire       [10:0]   _zz_result_fp16_reg_5_10;
  wire                _zz_when_Fp16Ops_l518_160;
  wire       [9:0]    _zz_when_Fp16Ops_l518_161;
  wire       [9:0]    _zz_result_fp16_reg_5_11;
  wire                when_Fp16Ops_l515_29;
  wire                when_Fp16Ops_l516_29;
  wire                when_Fp16Ops_l517_29;
  wire                when_Fp16Ops_l518_29;
  wire                when_Fp16Ops_l519_29;
  wire                when_Fp16Ops_l520_29;
  reg        [15:0]   _zz_result_fp16_reg_6;
  wire                _zz_result_fp16_reg_6_1;
  wire       [23:0]   _zz_result_fp16_reg_6_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492_30;
  wire                when_Fp16Ops_l492_30;
  wire                when_Fp16Ops_l480_30;
  wire                when_Fp16Ops_l486_30;
  wire       [31:0]   _zz_result_fp16_reg_6_3;
  wire       [4:0]    _zz_result_fp16_reg_6_4;
  wire       [31:0]   _zz_result_fp16_reg_6_5;
  reg        [9:0]    _zz_result_fp16_reg_6_6;
  reg                 _zz_result_fp16_reg_6_7;
  reg                 _zz_result_fp16_reg_6_8;
  reg                 _zz_result_fp16_reg_6_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518_162;
  wire       [10:0]   _zz_result_fp16_reg_6_10;
  wire                _zz_when_Fp16Ops_l518_163;
  wire       [9:0]    _zz_when_Fp16Ops_l518_164;
  wire       [9:0]    _zz_result_fp16_reg_6_11;
  wire                when_Fp16Ops_l515_30;
  wire                when_Fp16Ops_l516_30;
  wire                when_Fp16Ops_l517_30;
  wire                when_Fp16Ops_l518_30;
  wire                when_Fp16Ops_l519_30;
  wire                when_Fp16Ops_l520_30;
  reg        [15:0]   _zz_result_fp16_reg_7;
  wire                _zz_result_fp16_reg_7_1;
  wire       [23:0]   _zz_result_fp16_reg_7_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492_31;
  wire                when_Fp16Ops_l492_31;
  wire                when_Fp16Ops_l480_31;
  wire                when_Fp16Ops_l486_31;
  wire       [31:0]   _zz_result_fp16_reg_7_3;
  wire       [4:0]    _zz_result_fp16_reg_7_4;
  wire       [31:0]   _zz_result_fp16_reg_7_5;
  reg        [9:0]    _zz_result_fp16_reg_7_6;
  reg                 _zz_result_fp16_reg_7_7;
  reg                 _zz_result_fp16_reg_7_8;
  reg                 _zz_result_fp16_reg_7_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518_165;
  wire       [10:0]   _zz_result_fp16_reg_7_10;
  wire                _zz_when_Fp16Ops_l518_166;
  wire       [9:0]    _zz_when_Fp16Ops_l518_167;
  wire       [9:0]    _zz_result_fp16_reg_7_11;
  wire                when_Fp16Ops_l515_31;
  wire                when_Fp16Ops_l516_31;
  wire                when_Fp16Ops_l517_31;
  wire                when_Fp16Ops_l518_31;
  wire                when_Fp16Ops_l519_31;
  wire                when_Fp16Ops_l520_31;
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
  assign _zz__zz_when_Fp16Ops_l565_3 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_3_1);
  assign _zz__zz_when_Fp16Ops_l565_3_1 = {1'd0, _zz_when_Fp16Ops_l565_2};
  assign _zz__zz_when_Fp16Ops_l565_3_2 = {1'd0, _zz_when_Fp16Ops_l565_2};
  assign _zz__zz_when_Fp16Ops_l565_4 = ((_zz_when_Fp16Ops_l90_10 ? _zz__zz_when_Fp16Ops_l565_4_1 : _zz__zz_when_Fp16Ops_l565_4_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_4_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_4_2);
  assign _zz__zz_when_Fp16Ops_l565_4_2 = {1'd0, _zz_when_Fp16Ops_l565_3};
  assign _zz__zz_when_Fp16Ops_l565_4_3 = {1'd0, _zz_when_Fp16Ops_l565_3};
  assign _zz__zz_when_Fp16Ops_l565 = (8'h71 - _zz__zz_when_Fp16Ops_l565_1);
  assign _zz__zz_when_Fp16Ops_l565_1 = {3'd0, _zz_when_Fp16Ops_l565_4};
  assign _zz__zz_when_Fp16Ops_l565_2 = (_zz__zz_when_Fp16Ops_l565_5 <<< _zz_when_Fp16Ops_l565_4);
  assign _zz__zz_when_Fp16Ops_l565_5 = {1'd0, _zz_when_Fp16Ops_l231};
  assign _zz__zz_when_Fp16Ops_l565_6 = (_zz__zz_when_Fp16Ops_l565_7 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_7 = {3'd0, _zz_when_Fp16Ops_l230_3};
  assign _zz__zz_when_Fp16Ops_l565_8 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_8_1);
  assign _zz__zz_when_Fp16Ops_l565_8_1 = {1'd0, _zz_when_Fp16Ops_l565_7};
  assign _zz__zz_when_Fp16Ops_l565_8_2 = {1'd0, _zz_when_Fp16Ops_l565_7};
  assign _zz__zz_when_Fp16Ops_l565_9 = ((_zz_when_Fp16Ops_l90_17 ? _zz__zz_when_Fp16Ops_l565_9_1 : _zz__zz_when_Fp16Ops_l565_9_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_9_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_9_2);
  assign _zz__zz_when_Fp16Ops_l565_9_2 = {1'd0, _zz_when_Fp16Ops_l565_8};
  assign _zz__zz_when_Fp16Ops_l565_9_3 = {1'd0, _zz_when_Fp16Ops_l565_8};
  assign _zz__zz_when_Fp16Ops_l565_5_1 = (8'h71 - _zz__zz_when_Fp16Ops_l565_5_2);
  assign _zz__zz_when_Fp16Ops_l565_5_2 = {3'd0, _zz_when_Fp16Ops_l565_9};
  assign _zz__zz_when_Fp16Ops_l565_5_3 = (_zz__zz_when_Fp16Ops_l565_5_4 <<< _zz_when_Fp16Ops_l565_9);
  assign _zz__zz_when_Fp16Ops_l565_5_4 = {1'd0, _zz_when_Fp16Ops_l231_1};
  assign _zz__zz_when_Fp16Ops_l565_5_5 = (_zz__zz_when_Fp16Ops_l565_5_6 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_5_6 = {3'd0, _zz_when_Fp16Ops_l230_4};
  assign _zz__zz_when_Fp16Ops_l600_2 = {1'd0, _zz_when_Fp16Ops_l600};
  assign _zz__zz_when_Fp16Ops_l600_2_2 = _zz_when_Fp16Ops_l600_1;
  assign _zz__zz_when_Fp16Ops_l600_2_1 = {23'd0, _zz__zz_when_Fp16Ops_l600_2_2};
  assign _zz__zz_when_Fp16Ops_l603 = ($signed(_zz__zz_when_Fp16Ops_l603_1) + $signed(_zz__zz_when_Fp16Ops_l603_9));
  assign _zz__zz_when_Fp16Ops_l603_1 = ($signed(_zz__zz_when_Fp16Ops_l603_2) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l603_2 = ($signed(_zz__zz_when_Fp16Ops_l603_3) + $signed(_zz__zz_when_Fp16Ops_l603_6));
  assign _zz__zz_when_Fp16Ops_l603_3 = _zz__zz_when_Fp16Ops_l603_4;
  assign _zz__zz_when_Fp16Ops_l603_5 = _zz_when_Fp16Ops_l565[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_4 = {2'd0, _zz__zz_when_Fp16Ops_l603_5};
  assign _zz__zz_when_Fp16Ops_l603_6 = _zz__zz_when_Fp16Ops_l603_7;
  assign _zz__zz_when_Fp16Ops_l603_8 = _zz_when_Fp16Ops_l565_5[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_7 = {2'd0, _zz__zz_when_Fp16Ops_l603_8};
  assign _zz__zz_when_Fp16Ops_l603_9 = _zz__zz_when_Fp16Ops_l603_10;
  assign _zz__zz_when_Fp16Ops_l603_11 = when_Fp16Ops_l587;
  assign _zz__zz_when_Fp16Ops_l603_10 = {9'd0, _zz__zz_when_Fp16Ops_l603_11};
  assign _zz__zz_when_Fp16Ops_l603_12 = _zz__zz_when_Fp16Ops_l603_13;
  assign _zz__zz_when_Fp16Ops_l603_14 = when_Fp16Ops_l600;
  assign _zz__zz_when_Fp16Ops_l603_13 = {9'd0, _zz__zz_when_Fp16Ops_l603_14};
  assign _zz__zz_when_Fp16Ops_l515 = _zz_when_Fp16Ops_l603[7 : 0];
  assign _zz__zz_when_Fp16Ops_l492 = _zz__zz_when_Fp16Ops_l492_1;
  assign _zz__zz_when_Fp16Ops_l492_2 = _zz_when_Fp16Ops_l515[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_2};
  assign _zz__zz_dequant_fp16_0_4_1 = _zz__zz_dequant_fp16_0_4_2;
  assign _zz__zz_dequant_fp16_0_4 = _zz__zz_dequant_fp16_0_4_1[4:0];
  assign _zz__zz_dequant_fp16_0_4_2 = ($signed(6'h0e) - $signed(_zz__zz_dequant_fp16_0_4_3));
  assign _zz__zz_dequant_fp16_0_4_3 = _zz_when_Fp16Ops_l492[5:0];
  assign _zz__zz_dequant_fp16_0_9 = (_zz__zz_dequant_fp16_0_9_1 - 33'h000000001);
  assign _zz__zz_dequant_fp16_0_9_1 = (33'h000000001 <<< _zz_dequant_fp16_0_4);
  assign _zz__zz_dequant_fp16_0_10 = {1'd0, _zz_dequant_fp16_0_6};
  assign _zz__zz_dequant_fp16_0_10_2 = (_zz_dequant_fp16_0_7 && ((_zz_dequant_fp16_0_8 || _zz_dequant_fp16_0_9) || _zz_dequant_fp16_0_6[0]));
  assign _zz__zz_dequant_fp16_0_10_1 = {10'd0, _zz__zz_dequant_fp16_0_10_2};
  assign _zz__zz_when_Fp16Ops_l518_2 = _zz__zz_when_Fp16Ops_l518_2_1;
  assign _zz__zz_when_Fp16Ops_l518_2_2 = _zz_when_Fp16Ops_l518_1;
  assign _zz__zz_when_Fp16Ops_l518_2_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_2_2};
  assign _zz__zz_dequant_fp16_0 = _zz_when_Fp16Ops_l518_2[4 : 0];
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
  assign _zz__zz_when_Fp16Ops_l565_13 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_13_1);
  assign _zz__zz_when_Fp16Ops_l565_13_1 = {1'd0, _zz_when_Fp16Ops_l565_12};
  assign _zz__zz_when_Fp16Ops_l565_13_2 = {1'd0, _zz_when_Fp16Ops_l565_12};
  assign _zz__zz_when_Fp16Ops_l565_14 = ((_zz_when_Fp16Ops_l90_32 ? _zz__zz_when_Fp16Ops_l565_14_1 : _zz__zz_when_Fp16Ops_l565_14_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_14_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_14_2);
  assign _zz__zz_when_Fp16Ops_l565_14_2 = {1'd0, _zz_when_Fp16Ops_l565_13};
  assign _zz__zz_when_Fp16Ops_l565_14_3 = {1'd0, _zz_when_Fp16Ops_l565_13};
  assign _zz__zz_when_Fp16Ops_l565_10 = (8'h71 - _zz__zz_when_Fp16Ops_l565_10_1);
  assign _zz__zz_when_Fp16Ops_l565_10_1 = {3'd0, _zz_when_Fp16Ops_l565_14};
  assign _zz__zz_when_Fp16Ops_l565_10_2 = (_zz__zz_when_Fp16Ops_l565_10_3 <<< _zz_when_Fp16Ops_l565_14);
  assign _zz__zz_when_Fp16Ops_l565_10_3 = {1'd0, _zz_when_Fp16Ops_l231_2};
  assign _zz__zz_when_Fp16Ops_l565_10_4 = (_zz__zz_when_Fp16Ops_l565_10_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_10_5 = {3'd0, _zz_when_Fp16Ops_l230_8};
  assign _zz__zz_when_Fp16Ops_l565_18 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_18_1);
  assign _zz__zz_when_Fp16Ops_l565_18_1 = {1'd0, _zz_when_Fp16Ops_l565_17};
  assign _zz__zz_when_Fp16Ops_l565_18_2 = {1'd0, _zz_when_Fp16Ops_l565_17};
  assign _zz__zz_when_Fp16Ops_l565_19 = ((_zz_when_Fp16Ops_l90_39 ? _zz__zz_when_Fp16Ops_l565_19_1 : _zz__zz_when_Fp16Ops_l565_19_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_19_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_19_2);
  assign _zz__zz_when_Fp16Ops_l565_19_2 = {1'd0, _zz_when_Fp16Ops_l565_18};
  assign _zz__zz_when_Fp16Ops_l565_19_3 = {1'd0, _zz_when_Fp16Ops_l565_18};
  assign _zz__zz_when_Fp16Ops_l565_15 = (8'h71 - _zz__zz_when_Fp16Ops_l565_15_1);
  assign _zz__zz_when_Fp16Ops_l565_15_1 = {3'd0, _zz_when_Fp16Ops_l565_19};
  assign _zz__zz_when_Fp16Ops_l565_15_2 = (_zz__zz_when_Fp16Ops_l565_15_3 <<< _zz_when_Fp16Ops_l565_19);
  assign _zz__zz_when_Fp16Ops_l565_15_3 = {1'd0, _zz_when_Fp16Ops_l231_3};
  assign _zz__zz_when_Fp16Ops_l565_15_4 = (_zz__zz_when_Fp16Ops_l565_15_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_15_5 = {3'd0, _zz_when_Fp16Ops_l230_9};
  assign _zz__zz_when_Fp16Ops_l600_5 = {1'd0, _zz_when_Fp16Ops_l600_3};
  assign _zz__zz_when_Fp16Ops_l600_5_2 = _zz_when_Fp16Ops_l600_4;
  assign _zz__zz_when_Fp16Ops_l600_5_1 = {23'd0, _zz__zz_when_Fp16Ops_l600_5_2};
  assign _zz__zz_when_Fp16Ops_l603_1_1 = ($signed(_zz__zz_when_Fp16Ops_l603_1_2) + $signed(_zz__zz_when_Fp16Ops_l603_1_10));
  assign _zz__zz_when_Fp16Ops_l603_1_2 = ($signed(_zz__zz_when_Fp16Ops_l603_1_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l603_1_3 = ($signed(_zz__zz_when_Fp16Ops_l603_1_4) + $signed(_zz__zz_when_Fp16Ops_l603_1_7));
  assign _zz__zz_when_Fp16Ops_l603_1_4 = _zz__zz_when_Fp16Ops_l603_1_5;
  assign _zz__zz_when_Fp16Ops_l603_1_6 = _zz_when_Fp16Ops_l565_10[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_1_5 = {2'd0, _zz__zz_when_Fp16Ops_l603_1_6};
  assign _zz__zz_when_Fp16Ops_l603_1_7 = _zz__zz_when_Fp16Ops_l603_1_8;
  assign _zz__zz_when_Fp16Ops_l603_1_9 = _zz_when_Fp16Ops_l565_15[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_1_8 = {2'd0, _zz__zz_when_Fp16Ops_l603_1_9};
  assign _zz__zz_when_Fp16Ops_l603_1_10 = _zz__zz_when_Fp16Ops_l603_1_11;
  assign _zz__zz_when_Fp16Ops_l603_1_12 = when_Fp16Ops_l587_1;
  assign _zz__zz_when_Fp16Ops_l603_1_11 = {9'd0, _zz__zz_when_Fp16Ops_l603_1_12};
  assign _zz__zz_when_Fp16Ops_l603_1_13 = _zz__zz_when_Fp16Ops_l603_1_14;
  assign _zz__zz_when_Fp16Ops_l603_1_15 = when_Fp16Ops_l600_1;
  assign _zz__zz_when_Fp16Ops_l603_1_14 = {9'd0, _zz__zz_when_Fp16Ops_l603_1_15};
  assign _zz__zz_when_Fp16Ops_l515_3 = _zz_when_Fp16Ops_l603_1[7 : 0];
  assign _zz__zz_when_Fp16Ops_l492_1_1 = _zz__zz_when_Fp16Ops_l492_1_2;
  assign _zz__zz_when_Fp16Ops_l492_1_3 = _zz_when_Fp16Ops_l515_3[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_1_2 = {2'd0, _zz__zz_when_Fp16Ops_l492_1_3};
  assign _zz__zz_dequant_fp16_1_4_1 = _zz__zz_dequant_fp16_1_4_2;
  assign _zz__zz_dequant_fp16_1_4 = _zz__zz_dequant_fp16_1_4_1[4:0];
  assign _zz__zz_dequant_fp16_1_4_2 = ($signed(6'h0e) - $signed(_zz__zz_dequant_fp16_1_4_3));
  assign _zz__zz_dequant_fp16_1_4_3 = _zz_when_Fp16Ops_l492_1[5:0];
  assign _zz__zz_dequant_fp16_1_9 = (_zz__zz_dequant_fp16_1_9_1 - 33'h000000001);
  assign _zz__zz_dequant_fp16_1_9_1 = (33'h000000001 <<< _zz_dequant_fp16_1_4);
  assign _zz__zz_dequant_fp16_1_10 = {1'd0, _zz_dequant_fp16_1_6};
  assign _zz__zz_dequant_fp16_1_10_2 = (_zz_dequant_fp16_1_7 && ((_zz_dequant_fp16_1_8 || _zz_dequant_fp16_1_9) || _zz_dequant_fp16_1_6[0]));
  assign _zz__zz_dequant_fp16_1_10_1 = {10'd0, _zz__zz_dequant_fp16_1_10_2};
  assign _zz__zz_when_Fp16Ops_l518_5 = _zz__zz_when_Fp16Ops_l518_5_1;
  assign _zz__zz_when_Fp16Ops_l518_5_2 = _zz_when_Fp16Ops_l518_4;
  assign _zz__zz_when_Fp16Ops_l518_5_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_5_2};
  assign _zz__zz_dequant_fp16_1 = _zz_when_Fp16Ops_l518_5[4 : 0];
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
  assign _zz__zz_when_Fp16Ops_l565_23 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_23_1);
  assign _zz__zz_when_Fp16Ops_l565_23_1 = {1'd0, _zz_when_Fp16Ops_l565_22};
  assign _zz__zz_when_Fp16Ops_l565_23_2 = {1'd0, _zz_when_Fp16Ops_l565_22};
  assign _zz__zz_when_Fp16Ops_l565_24 = ((_zz_when_Fp16Ops_l90_54 ? _zz__zz_when_Fp16Ops_l565_24_1 : _zz__zz_when_Fp16Ops_l565_24_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_24_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_24_2);
  assign _zz__zz_when_Fp16Ops_l565_24_2 = {1'd0, _zz_when_Fp16Ops_l565_23};
  assign _zz__zz_when_Fp16Ops_l565_24_3 = {1'd0, _zz_when_Fp16Ops_l565_23};
  assign _zz__zz_when_Fp16Ops_l565_20 = (8'h71 - _zz__zz_when_Fp16Ops_l565_20_1);
  assign _zz__zz_when_Fp16Ops_l565_20_1 = {3'd0, _zz_when_Fp16Ops_l565_24};
  assign _zz__zz_when_Fp16Ops_l565_20_2 = (_zz__zz_when_Fp16Ops_l565_20_3 <<< _zz_when_Fp16Ops_l565_24);
  assign _zz__zz_when_Fp16Ops_l565_20_3 = {1'd0, _zz_when_Fp16Ops_l231_4};
  assign _zz__zz_when_Fp16Ops_l565_20_4 = (_zz__zz_when_Fp16Ops_l565_20_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_20_5 = {3'd0, _zz_when_Fp16Ops_l230_13};
  assign _zz__zz_when_Fp16Ops_l565_28 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_28_1);
  assign _zz__zz_when_Fp16Ops_l565_28_1 = {1'd0, _zz_when_Fp16Ops_l565_27};
  assign _zz__zz_when_Fp16Ops_l565_28_2 = {1'd0, _zz_when_Fp16Ops_l565_27};
  assign _zz__zz_when_Fp16Ops_l565_29 = ((_zz_when_Fp16Ops_l90_61 ? _zz__zz_when_Fp16Ops_l565_29_1 : _zz__zz_when_Fp16Ops_l565_29_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_29_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_29_2);
  assign _zz__zz_when_Fp16Ops_l565_29_2 = {1'd0, _zz_when_Fp16Ops_l565_28};
  assign _zz__zz_when_Fp16Ops_l565_29_3 = {1'd0, _zz_when_Fp16Ops_l565_28};
  assign _zz__zz_when_Fp16Ops_l565_25 = (8'h71 - _zz__zz_when_Fp16Ops_l565_25_1);
  assign _zz__zz_when_Fp16Ops_l565_25_1 = {3'd0, _zz_when_Fp16Ops_l565_29};
  assign _zz__zz_when_Fp16Ops_l565_25_2 = (_zz__zz_when_Fp16Ops_l565_25_3 <<< _zz_when_Fp16Ops_l565_29);
  assign _zz__zz_when_Fp16Ops_l565_25_3 = {1'd0, _zz_when_Fp16Ops_l231_5};
  assign _zz__zz_when_Fp16Ops_l565_25_4 = (_zz__zz_when_Fp16Ops_l565_25_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_25_5 = {3'd0, _zz_when_Fp16Ops_l230_14};
  assign _zz__zz_when_Fp16Ops_l600_8 = {1'd0, _zz_when_Fp16Ops_l600_6};
  assign _zz__zz_when_Fp16Ops_l600_8_2 = _zz_when_Fp16Ops_l600_7;
  assign _zz__zz_when_Fp16Ops_l600_8_1 = {23'd0, _zz__zz_when_Fp16Ops_l600_8_2};
  assign _zz__zz_when_Fp16Ops_l603_2_1 = ($signed(_zz__zz_when_Fp16Ops_l603_2_2) + $signed(_zz__zz_when_Fp16Ops_l603_2_10));
  assign _zz__zz_when_Fp16Ops_l603_2_2 = ($signed(_zz__zz_when_Fp16Ops_l603_2_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l603_2_3 = ($signed(_zz__zz_when_Fp16Ops_l603_2_4) + $signed(_zz__zz_when_Fp16Ops_l603_2_7));
  assign _zz__zz_when_Fp16Ops_l603_2_4 = _zz__zz_when_Fp16Ops_l603_2_5;
  assign _zz__zz_when_Fp16Ops_l603_2_6 = _zz_when_Fp16Ops_l565_20[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_2_5 = {2'd0, _zz__zz_when_Fp16Ops_l603_2_6};
  assign _zz__zz_when_Fp16Ops_l603_2_7 = _zz__zz_when_Fp16Ops_l603_2_8;
  assign _zz__zz_when_Fp16Ops_l603_2_9 = _zz_when_Fp16Ops_l565_25[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_2_8 = {2'd0, _zz__zz_when_Fp16Ops_l603_2_9};
  assign _zz__zz_when_Fp16Ops_l603_2_10 = _zz__zz_when_Fp16Ops_l603_2_11;
  assign _zz__zz_when_Fp16Ops_l603_2_12 = when_Fp16Ops_l587_2;
  assign _zz__zz_when_Fp16Ops_l603_2_11 = {9'd0, _zz__zz_when_Fp16Ops_l603_2_12};
  assign _zz__zz_when_Fp16Ops_l603_2_13 = _zz__zz_when_Fp16Ops_l603_2_14;
  assign _zz__zz_when_Fp16Ops_l603_2_15 = when_Fp16Ops_l600_2;
  assign _zz__zz_when_Fp16Ops_l603_2_14 = {9'd0, _zz__zz_when_Fp16Ops_l603_2_15};
  assign _zz__zz_when_Fp16Ops_l515_6 = _zz_when_Fp16Ops_l603_2[7 : 0];
  assign _zz__zz_when_Fp16Ops_l492_2_1 = _zz__zz_when_Fp16Ops_l492_2_2;
  assign _zz__zz_when_Fp16Ops_l492_2_3 = _zz_when_Fp16Ops_l515_6[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_2_2 = {2'd0, _zz__zz_when_Fp16Ops_l492_2_3};
  assign _zz__zz_dequant_fp16_2_4_1 = _zz__zz_dequant_fp16_2_4_2;
  assign _zz__zz_dequant_fp16_2_4 = _zz__zz_dequant_fp16_2_4_1[4:0];
  assign _zz__zz_dequant_fp16_2_4_2 = ($signed(6'h0e) - $signed(_zz__zz_dequant_fp16_2_4_3));
  assign _zz__zz_dequant_fp16_2_4_3 = _zz_when_Fp16Ops_l492_2[5:0];
  assign _zz__zz_dequant_fp16_2_9 = (_zz__zz_dequant_fp16_2_9_1 - 33'h000000001);
  assign _zz__zz_dequant_fp16_2_9_1 = (33'h000000001 <<< _zz_dequant_fp16_2_4);
  assign _zz__zz_dequant_fp16_2_10 = {1'd0, _zz_dequant_fp16_2_6};
  assign _zz__zz_dequant_fp16_2_10_2 = (_zz_dequant_fp16_2_7 && ((_zz_dequant_fp16_2_8 || _zz_dequant_fp16_2_9) || _zz_dequant_fp16_2_6[0]));
  assign _zz__zz_dequant_fp16_2_10_1 = {10'd0, _zz__zz_dequant_fp16_2_10_2};
  assign _zz__zz_when_Fp16Ops_l518_8 = _zz__zz_when_Fp16Ops_l518_8_1;
  assign _zz__zz_when_Fp16Ops_l518_8_2 = _zz_when_Fp16Ops_l518_7;
  assign _zz__zz_when_Fp16Ops_l518_8_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_8_2};
  assign _zz__zz_dequant_fp16_2 = _zz_when_Fp16Ops_l518_8[4 : 0];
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
  assign _zz__zz_when_Fp16Ops_l565_33 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_33_1);
  assign _zz__zz_when_Fp16Ops_l565_33_1 = {1'd0, _zz_when_Fp16Ops_l565_32};
  assign _zz__zz_when_Fp16Ops_l565_33_2 = {1'd0, _zz_when_Fp16Ops_l565_32};
  assign _zz__zz_when_Fp16Ops_l565_34 = ((_zz_when_Fp16Ops_l90_76 ? _zz__zz_when_Fp16Ops_l565_34_1 : _zz__zz_when_Fp16Ops_l565_34_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_34_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_34_2);
  assign _zz__zz_when_Fp16Ops_l565_34_2 = {1'd0, _zz_when_Fp16Ops_l565_33};
  assign _zz__zz_when_Fp16Ops_l565_34_3 = {1'd0, _zz_when_Fp16Ops_l565_33};
  assign _zz__zz_when_Fp16Ops_l565_30 = (8'h71 - _zz__zz_when_Fp16Ops_l565_30_1);
  assign _zz__zz_when_Fp16Ops_l565_30_1 = {3'd0, _zz_when_Fp16Ops_l565_34};
  assign _zz__zz_when_Fp16Ops_l565_30_2 = (_zz__zz_when_Fp16Ops_l565_30_3 <<< _zz_when_Fp16Ops_l565_34);
  assign _zz__zz_when_Fp16Ops_l565_30_3 = {1'd0, _zz_when_Fp16Ops_l231_6};
  assign _zz__zz_when_Fp16Ops_l565_30_4 = (_zz__zz_when_Fp16Ops_l565_30_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_30_5 = {3'd0, _zz_when_Fp16Ops_l230_18};
  assign _zz__zz_when_Fp16Ops_l565_38 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_38_1);
  assign _zz__zz_when_Fp16Ops_l565_38_1 = {1'd0, _zz_when_Fp16Ops_l565_37};
  assign _zz__zz_when_Fp16Ops_l565_38_2 = {1'd0, _zz_when_Fp16Ops_l565_37};
  assign _zz__zz_when_Fp16Ops_l565_39 = ((_zz_when_Fp16Ops_l90_83 ? _zz__zz_when_Fp16Ops_l565_39_1 : _zz__zz_when_Fp16Ops_l565_39_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_39_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_39_2);
  assign _zz__zz_when_Fp16Ops_l565_39_2 = {1'd0, _zz_when_Fp16Ops_l565_38};
  assign _zz__zz_when_Fp16Ops_l565_39_3 = {1'd0, _zz_when_Fp16Ops_l565_38};
  assign _zz__zz_when_Fp16Ops_l565_35 = (8'h71 - _zz__zz_when_Fp16Ops_l565_35_1);
  assign _zz__zz_when_Fp16Ops_l565_35_1 = {3'd0, _zz_when_Fp16Ops_l565_39};
  assign _zz__zz_when_Fp16Ops_l565_35_2 = (_zz__zz_when_Fp16Ops_l565_35_3 <<< _zz_when_Fp16Ops_l565_39);
  assign _zz__zz_when_Fp16Ops_l565_35_3 = {1'd0, _zz_when_Fp16Ops_l231_7};
  assign _zz__zz_when_Fp16Ops_l565_35_4 = (_zz__zz_when_Fp16Ops_l565_35_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_35_5 = {3'd0, _zz_when_Fp16Ops_l230_19};
  assign _zz__zz_when_Fp16Ops_l600_11 = {1'd0, _zz_when_Fp16Ops_l600_9};
  assign _zz__zz_when_Fp16Ops_l600_11_2 = _zz_when_Fp16Ops_l600_10;
  assign _zz__zz_when_Fp16Ops_l600_11_1 = {23'd0, _zz__zz_when_Fp16Ops_l600_11_2};
  assign _zz__zz_when_Fp16Ops_l603_3_1 = ($signed(_zz__zz_when_Fp16Ops_l603_3_2) + $signed(_zz__zz_when_Fp16Ops_l603_3_10));
  assign _zz__zz_when_Fp16Ops_l603_3_2 = ($signed(_zz__zz_when_Fp16Ops_l603_3_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l603_3_3 = ($signed(_zz__zz_when_Fp16Ops_l603_3_4) + $signed(_zz__zz_when_Fp16Ops_l603_3_7));
  assign _zz__zz_when_Fp16Ops_l603_3_4 = _zz__zz_when_Fp16Ops_l603_3_5;
  assign _zz__zz_when_Fp16Ops_l603_3_6 = _zz_when_Fp16Ops_l565_30[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_3_5 = {2'd0, _zz__zz_when_Fp16Ops_l603_3_6};
  assign _zz__zz_when_Fp16Ops_l603_3_7 = _zz__zz_when_Fp16Ops_l603_3_8;
  assign _zz__zz_when_Fp16Ops_l603_3_9 = _zz_when_Fp16Ops_l565_35[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_3_8 = {2'd0, _zz__zz_when_Fp16Ops_l603_3_9};
  assign _zz__zz_when_Fp16Ops_l603_3_10 = _zz__zz_when_Fp16Ops_l603_3_11;
  assign _zz__zz_when_Fp16Ops_l603_3_12 = when_Fp16Ops_l587_3;
  assign _zz__zz_when_Fp16Ops_l603_3_11 = {9'd0, _zz__zz_when_Fp16Ops_l603_3_12};
  assign _zz__zz_when_Fp16Ops_l603_3_13 = _zz__zz_when_Fp16Ops_l603_3_14;
  assign _zz__zz_when_Fp16Ops_l603_3_15 = when_Fp16Ops_l600_3;
  assign _zz__zz_when_Fp16Ops_l603_3_14 = {9'd0, _zz__zz_when_Fp16Ops_l603_3_15};
  assign _zz__zz_when_Fp16Ops_l515_9 = _zz_when_Fp16Ops_l603_3[7 : 0];
  assign _zz__zz_when_Fp16Ops_l492_3 = _zz__zz_when_Fp16Ops_l492_3_1;
  assign _zz__zz_when_Fp16Ops_l492_3_2 = _zz_when_Fp16Ops_l515_9[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_3_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_3_2};
  assign _zz__zz_dequant_fp16_3_4_1 = _zz__zz_dequant_fp16_3_4_2;
  assign _zz__zz_dequant_fp16_3_4 = _zz__zz_dequant_fp16_3_4_1[4:0];
  assign _zz__zz_dequant_fp16_3_4_2 = ($signed(6'h0e) - $signed(_zz__zz_dequant_fp16_3_4_3));
  assign _zz__zz_dequant_fp16_3_4_3 = _zz_when_Fp16Ops_l492_3[5:0];
  assign _zz__zz_dequant_fp16_3_9 = (_zz__zz_dequant_fp16_3_9_1 - 33'h000000001);
  assign _zz__zz_dequant_fp16_3_9_1 = (33'h000000001 <<< _zz_dequant_fp16_3_4);
  assign _zz__zz_dequant_fp16_3_10 = {1'd0, _zz_dequant_fp16_3_6};
  assign _zz__zz_dequant_fp16_3_10_2 = (_zz_dequant_fp16_3_7 && ((_zz_dequant_fp16_3_8 || _zz_dequant_fp16_3_9) || _zz_dequant_fp16_3_6[0]));
  assign _zz__zz_dequant_fp16_3_10_1 = {10'd0, _zz__zz_dequant_fp16_3_10_2};
  assign _zz__zz_when_Fp16Ops_l518_11 = _zz__zz_when_Fp16Ops_l518_11_1;
  assign _zz__zz_when_Fp16Ops_l518_11_2 = _zz_when_Fp16Ops_l518_10;
  assign _zz__zz_when_Fp16Ops_l518_11_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_11_2};
  assign _zz__zz_dequant_fp16_3 = _zz_when_Fp16Ops_l518_11[4 : 0];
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
  assign _zz__zz_when_Fp16Ops_l565_43 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_43_1);
  assign _zz__zz_when_Fp16Ops_l565_43_1 = {1'd0, _zz_when_Fp16Ops_l565_42};
  assign _zz__zz_when_Fp16Ops_l565_43_2 = {1'd0, _zz_when_Fp16Ops_l565_42};
  assign _zz__zz_when_Fp16Ops_l565_44 = ((_zz_when_Fp16Ops_l90_98 ? _zz__zz_when_Fp16Ops_l565_44_1 : _zz__zz_when_Fp16Ops_l565_44_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_44_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_44_2);
  assign _zz__zz_when_Fp16Ops_l565_44_2 = {1'd0, _zz_when_Fp16Ops_l565_43};
  assign _zz__zz_when_Fp16Ops_l565_44_3 = {1'd0, _zz_when_Fp16Ops_l565_43};
  assign _zz__zz_when_Fp16Ops_l565_40 = (8'h71 - _zz__zz_when_Fp16Ops_l565_40_1);
  assign _zz__zz_when_Fp16Ops_l565_40_1 = {3'd0, _zz_when_Fp16Ops_l565_44};
  assign _zz__zz_when_Fp16Ops_l565_40_2 = (_zz__zz_when_Fp16Ops_l565_40_3 <<< _zz_when_Fp16Ops_l565_44);
  assign _zz__zz_when_Fp16Ops_l565_40_3 = {1'd0, _zz_when_Fp16Ops_l231_8};
  assign _zz__zz_when_Fp16Ops_l565_40_4 = (_zz__zz_when_Fp16Ops_l565_40_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_40_5 = {3'd0, _zz_when_Fp16Ops_l230_23};
  assign _zz__zz_when_Fp16Ops_l565_48 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_48_1);
  assign _zz__zz_when_Fp16Ops_l565_48_1 = {1'd0, _zz_when_Fp16Ops_l565_47};
  assign _zz__zz_when_Fp16Ops_l565_48_2 = {1'd0, _zz_when_Fp16Ops_l565_47};
  assign _zz__zz_when_Fp16Ops_l565_49 = ((_zz_when_Fp16Ops_l90_105 ? _zz__zz_when_Fp16Ops_l565_49_1 : _zz__zz_when_Fp16Ops_l565_49_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_49_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_49_2);
  assign _zz__zz_when_Fp16Ops_l565_49_2 = {1'd0, _zz_when_Fp16Ops_l565_48};
  assign _zz__zz_when_Fp16Ops_l565_49_3 = {1'd0, _zz_when_Fp16Ops_l565_48};
  assign _zz__zz_when_Fp16Ops_l565_45 = (8'h71 - _zz__zz_when_Fp16Ops_l565_45_1);
  assign _zz__zz_when_Fp16Ops_l565_45_1 = {3'd0, _zz_when_Fp16Ops_l565_49};
  assign _zz__zz_when_Fp16Ops_l565_45_2 = (_zz__zz_when_Fp16Ops_l565_45_3 <<< _zz_when_Fp16Ops_l565_49);
  assign _zz__zz_when_Fp16Ops_l565_45_3 = {1'd0, _zz_when_Fp16Ops_l231_9};
  assign _zz__zz_when_Fp16Ops_l565_45_4 = (_zz__zz_when_Fp16Ops_l565_45_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_45_5 = {3'd0, _zz_when_Fp16Ops_l230_24};
  assign _zz__zz_when_Fp16Ops_l600_14 = {1'd0, _zz_when_Fp16Ops_l600_12};
  assign _zz__zz_when_Fp16Ops_l600_14_2 = _zz_when_Fp16Ops_l600_13;
  assign _zz__zz_when_Fp16Ops_l600_14_1 = {23'd0, _zz__zz_when_Fp16Ops_l600_14_2};
  assign _zz__zz_when_Fp16Ops_l603_4_1 = ($signed(_zz__zz_when_Fp16Ops_l603_4_2) + $signed(_zz__zz_when_Fp16Ops_l603_4_10));
  assign _zz__zz_when_Fp16Ops_l603_4_2 = ($signed(_zz__zz_when_Fp16Ops_l603_4_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l603_4_3 = ($signed(_zz__zz_when_Fp16Ops_l603_4_4) + $signed(_zz__zz_when_Fp16Ops_l603_4_7));
  assign _zz__zz_when_Fp16Ops_l603_4_4 = _zz__zz_when_Fp16Ops_l603_4_5;
  assign _zz__zz_when_Fp16Ops_l603_4_6 = _zz_when_Fp16Ops_l565_40[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_4_5 = {2'd0, _zz__zz_when_Fp16Ops_l603_4_6};
  assign _zz__zz_when_Fp16Ops_l603_4_7 = _zz__zz_when_Fp16Ops_l603_4_8;
  assign _zz__zz_when_Fp16Ops_l603_4_9 = _zz_when_Fp16Ops_l565_45[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_4_8 = {2'd0, _zz__zz_when_Fp16Ops_l603_4_9};
  assign _zz__zz_when_Fp16Ops_l603_4_10 = _zz__zz_when_Fp16Ops_l603_4_11;
  assign _zz__zz_when_Fp16Ops_l603_4_12 = when_Fp16Ops_l587_4;
  assign _zz__zz_when_Fp16Ops_l603_4_11 = {9'd0, _zz__zz_when_Fp16Ops_l603_4_12};
  assign _zz__zz_when_Fp16Ops_l603_4_13 = _zz__zz_when_Fp16Ops_l603_4_14;
  assign _zz__zz_when_Fp16Ops_l603_4_15 = when_Fp16Ops_l600_4;
  assign _zz__zz_when_Fp16Ops_l603_4_14 = {9'd0, _zz__zz_when_Fp16Ops_l603_4_15};
  assign _zz__zz_when_Fp16Ops_l515_12 = _zz_when_Fp16Ops_l603_4[7 : 0];
  assign _zz__zz_when_Fp16Ops_l492_4 = _zz__zz_when_Fp16Ops_l492_4_1;
  assign _zz__zz_when_Fp16Ops_l492_4_2 = _zz_when_Fp16Ops_l515_12[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_4_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_4_2};
  assign _zz__zz_dequant_fp16_4_4_1 = _zz__zz_dequant_fp16_4_4_2;
  assign _zz__zz_dequant_fp16_4_4 = _zz__zz_dequant_fp16_4_4_1[4:0];
  assign _zz__zz_dequant_fp16_4_4_2 = ($signed(6'h0e) - $signed(_zz__zz_dequant_fp16_4_4_3));
  assign _zz__zz_dequant_fp16_4_4_3 = _zz_when_Fp16Ops_l492_4[5:0];
  assign _zz__zz_dequant_fp16_4_9 = (_zz__zz_dequant_fp16_4_9_1 - 33'h000000001);
  assign _zz__zz_dequant_fp16_4_9_1 = (33'h000000001 <<< _zz_dequant_fp16_4_4);
  assign _zz__zz_dequant_fp16_4_10 = {1'd0, _zz_dequant_fp16_4_6};
  assign _zz__zz_dequant_fp16_4_10_2 = (_zz_dequant_fp16_4_7 && ((_zz_dequant_fp16_4_8 || _zz_dequant_fp16_4_9) || _zz_dequant_fp16_4_6[0]));
  assign _zz__zz_dequant_fp16_4_10_1 = {10'd0, _zz__zz_dequant_fp16_4_10_2};
  assign _zz__zz_when_Fp16Ops_l518_14 = _zz__zz_when_Fp16Ops_l518_14_1;
  assign _zz__zz_when_Fp16Ops_l518_14_2 = _zz_when_Fp16Ops_l518_13;
  assign _zz__zz_when_Fp16Ops_l518_14_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_14_2};
  assign _zz__zz_dequant_fp16_4 = _zz_when_Fp16Ops_l518_14[4 : 0];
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
  assign _zz__zz_when_Fp16Ops_l565_53 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_53_1);
  assign _zz__zz_when_Fp16Ops_l565_53_1 = {1'd0, _zz_when_Fp16Ops_l565_52};
  assign _zz__zz_when_Fp16Ops_l565_53_2 = {1'd0, _zz_when_Fp16Ops_l565_52};
  assign _zz__zz_when_Fp16Ops_l565_54 = ((_zz_when_Fp16Ops_l90_120 ? _zz__zz_when_Fp16Ops_l565_54_1 : _zz__zz_when_Fp16Ops_l565_54_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_54_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_54_2);
  assign _zz__zz_when_Fp16Ops_l565_54_2 = {1'd0, _zz_when_Fp16Ops_l565_53};
  assign _zz__zz_when_Fp16Ops_l565_54_3 = {1'd0, _zz_when_Fp16Ops_l565_53};
  assign _zz__zz_when_Fp16Ops_l565_50 = (8'h71 - _zz__zz_when_Fp16Ops_l565_50_1);
  assign _zz__zz_when_Fp16Ops_l565_50_1 = {3'd0, _zz_when_Fp16Ops_l565_54};
  assign _zz__zz_when_Fp16Ops_l565_50_2 = (_zz__zz_when_Fp16Ops_l565_50_3 <<< _zz_when_Fp16Ops_l565_54);
  assign _zz__zz_when_Fp16Ops_l565_50_3 = {1'd0, _zz_when_Fp16Ops_l231_10};
  assign _zz__zz_when_Fp16Ops_l565_50_4 = (_zz__zz_when_Fp16Ops_l565_50_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_50_5 = {3'd0, _zz_when_Fp16Ops_l230_28};
  assign _zz__zz_when_Fp16Ops_l565_58 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_58_1);
  assign _zz__zz_when_Fp16Ops_l565_58_1 = {1'd0, _zz_when_Fp16Ops_l565_57};
  assign _zz__zz_when_Fp16Ops_l565_58_2 = {1'd0, _zz_when_Fp16Ops_l565_57};
  assign _zz__zz_when_Fp16Ops_l565_59 = ((_zz_when_Fp16Ops_l90_127 ? _zz__zz_when_Fp16Ops_l565_59_1 : _zz__zz_when_Fp16Ops_l565_59_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_59_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_59_2);
  assign _zz__zz_when_Fp16Ops_l565_59_2 = {1'd0, _zz_when_Fp16Ops_l565_58};
  assign _zz__zz_when_Fp16Ops_l565_59_3 = {1'd0, _zz_when_Fp16Ops_l565_58};
  assign _zz__zz_when_Fp16Ops_l565_55 = (8'h71 - _zz__zz_when_Fp16Ops_l565_55_1);
  assign _zz__zz_when_Fp16Ops_l565_55_1 = {3'd0, _zz_when_Fp16Ops_l565_59};
  assign _zz__zz_when_Fp16Ops_l565_55_2 = (_zz__zz_when_Fp16Ops_l565_55_3 <<< _zz_when_Fp16Ops_l565_59);
  assign _zz__zz_when_Fp16Ops_l565_55_3 = {1'd0, _zz_when_Fp16Ops_l231_11};
  assign _zz__zz_when_Fp16Ops_l565_55_4 = (_zz__zz_when_Fp16Ops_l565_55_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_55_5 = {3'd0, _zz_when_Fp16Ops_l230_29};
  assign _zz__zz_when_Fp16Ops_l600_17 = {1'd0, _zz_when_Fp16Ops_l600_15};
  assign _zz__zz_when_Fp16Ops_l600_17_2 = _zz_when_Fp16Ops_l600_16;
  assign _zz__zz_when_Fp16Ops_l600_17_1 = {23'd0, _zz__zz_when_Fp16Ops_l600_17_2};
  assign _zz__zz_when_Fp16Ops_l603_5_1 = ($signed(_zz__zz_when_Fp16Ops_l603_5_2) + $signed(_zz__zz_when_Fp16Ops_l603_5_10));
  assign _zz__zz_when_Fp16Ops_l603_5_2 = ($signed(_zz__zz_when_Fp16Ops_l603_5_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l603_5_3 = ($signed(_zz__zz_when_Fp16Ops_l603_5_4) + $signed(_zz__zz_when_Fp16Ops_l603_5_7));
  assign _zz__zz_when_Fp16Ops_l603_5_4 = _zz__zz_when_Fp16Ops_l603_5_5;
  assign _zz__zz_when_Fp16Ops_l603_5_6 = _zz_when_Fp16Ops_l565_50[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_5_5 = {2'd0, _zz__zz_when_Fp16Ops_l603_5_6};
  assign _zz__zz_when_Fp16Ops_l603_5_7 = _zz__zz_when_Fp16Ops_l603_5_8;
  assign _zz__zz_when_Fp16Ops_l603_5_9 = _zz_when_Fp16Ops_l565_55[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_5_8 = {2'd0, _zz__zz_when_Fp16Ops_l603_5_9};
  assign _zz__zz_when_Fp16Ops_l603_5_10 = _zz__zz_when_Fp16Ops_l603_5_11;
  assign _zz__zz_when_Fp16Ops_l603_5_12 = when_Fp16Ops_l587_5;
  assign _zz__zz_when_Fp16Ops_l603_5_11 = {9'd0, _zz__zz_when_Fp16Ops_l603_5_12};
  assign _zz__zz_when_Fp16Ops_l603_5_13 = _zz__zz_when_Fp16Ops_l603_5_14;
  assign _zz__zz_when_Fp16Ops_l603_5_15 = when_Fp16Ops_l600_5;
  assign _zz__zz_when_Fp16Ops_l603_5_14 = {9'd0, _zz__zz_when_Fp16Ops_l603_5_15};
  assign _zz__zz_when_Fp16Ops_l515_15 = _zz_when_Fp16Ops_l603_5[7 : 0];
  assign _zz__zz_when_Fp16Ops_l492_5 = _zz__zz_when_Fp16Ops_l492_5_1;
  assign _zz__zz_when_Fp16Ops_l492_5_2 = _zz_when_Fp16Ops_l515_15[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_5_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_5_2};
  assign _zz__zz_dequant_fp16_5_4_1 = _zz__zz_dequant_fp16_5_4_2;
  assign _zz__zz_dequant_fp16_5_4 = _zz__zz_dequant_fp16_5_4_1[4:0];
  assign _zz__zz_dequant_fp16_5_4_2 = ($signed(6'h0e) - $signed(_zz__zz_dequant_fp16_5_4_3));
  assign _zz__zz_dequant_fp16_5_4_3 = _zz_when_Fp16Ops_l492_5[5:0];
  assign _zz__zz_dequant_fp16_5_9 = (_zz__zz_dequant_fp16_5_9_1 - 33'h000000001);
  assign _zz__zz_dequant_fp16_5_9_1 = (33'h000000001 <<< _zz_dequant_fp16_5_4);
  assign _zz__zz_dequant_fp16_5_10 = {1'd0, _zz_dequant_fp16_5_6};
  assign _zz__zz_dequant_fp16_5_10_2 = (_zz_dequant_fp16_5_7 && ((_zz_dequant_fp16_5_8 || _zz_dequant_fp16_5_9) || _zz_dequant_fp16_5_6[0]));
  assign _zz__zz_dequant_fp16_5_10_1 = {10'd0, _zz__zz_dequant_fp16_5_10_2};
  assign _zz__zz_when_Fp16Ops_l518_17 = _zz__zz_when_Fp16Ops_l518_17_1;
  assign _zz__zz_when_Fp16Ops_l518_17_2 = _zz_when_Fp16Ops_l518_16;
  assign _zz__zz_when_Fp16Ops_l518_17_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_17_2};
  assign _zz__zz_dequant_fp16_5 = _zz_when_Fp16Ops_l518_17[4 : 0];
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
  assign _zz__zz_when_Fp16Ops_l565_63 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_63_1);
  assign _zz__zz_when_Fp16Ops_l565_63_1 = {1'd0, _zz_when_Fp16Ops_l565_62};
  assign _zz__zz_when_Fp16Ops_l565_63_2 = {1'd0, _zz_when_Fp16Ops_l565_62};
  assign _zz__zz_when_Fp16Ops_l565_64 = ((_zz_when_Fp16Ops_l90_142 ? _zz__zz_when_Fp16Ops_l565_64_1 : _zz__zz_when_Fp16Ops_l565_64_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_64_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_64_2);
  assign _zz__zz_when_Fp16Ops_l565_64_2 = {1'd0, _zz_when_Fp16Ops_l565_63};
  assign _zz__zz_when_Fp16Ops_l565_64_3 = {1'd0, _zz_when_Fp16Ops_l565_63};
  assign _zz__zz_when_Fp16Ops_l565_60 = (8'h71 - _zz__zz_when_Fp16Ops_l565_60_1);
  assign _zz__zz_when_Fp16Ops_l565_60_1 = {3'd0, _zz_when_Fp16Ops_l565_64};
  assign _zz__zz_when_Fp16Ops_l565_60_2 = (_zz__zz_when_Fp16Ops_l565_60_3 <<< _zz_when_Fp16Ops_l565_64);
  assign _zz__zz_when_Fp16Ops_l565_60_3 = {1'd0, _zz_when_Fp16Ops_l231_12};
  assign _zz__zz_when_Fp16Ops_l565_60_4 = (_zz__zz_when_Fp16Ops_l565_60_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_60_5 = {3'd0, _zz_when_Fp16Ops_l230_33};
  assign _zz__zz_when_Fp16Ops_l565_68 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_68_1);
  assign _zz__zz_when_Fp16Ops_l565_68_1 = {1'd0, _zz_when_Fp16Ops_l565_67};
  assign _zz__zz_when_Fp16Ops_l565_68_2 = {1'd0, _zz_when_Fp16Ops_l565_67};
  assign _zz__zz_when_Fp16Ops_l565_69 = ((_zz_when_Fp16Ops_l90_149 ? _zz__zz_when_Fp16Ops_l565_69_1 : _zz__zz_when_Fp16Ops_l565_69_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_69_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_69_2);
  assign _zz__zz_when_Fp16Ops_l565_69_2 = {1'd0, _zz_when_Fp16Ops_l565_68};
  assign _zz__zz_when_Fp16Ops_l565_69_3 = {1'd0, _zz_when_Fp16Ops_l565_68};
  assign _zz__zz_when_Fp16Ops_l565_65 = (8'h71 - _zz__zz_when_Fp16Ops_l565_65_1);
  assign _zz__zz_when_Fp16Ops_l565_65_1 = {3'd0, _zz_when_Fp16Ops_l565_69};
  assign _zz__zz_when_Fp16Ops_l565_65_2 = (_zz__zz_when_Fp16Ops_l565_65_3 <<< _zz_when_Fp16Ops_l565_69);
  assign _zz__zz_when_Fp16Ops_l565_65_3 = {1'd0, _zz_when_Fp16Ops_l231_13};
  assign _zz__zz_when_Fp16Ops_l565_65_4 = (_zz__zz_when_Fp16Ops_l565_65_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_65_5 = {3'd0, _zz_when_Fp16Ops_l230_34};
  assign _zz__zz_when_Fp16Ops_l600_20 = {1'd0, _zz_when_Fp16Ops_l600_18};
  assign _zz__zz_when_Fp16Ops_l600_20_2 = _zz_when_Fp16Ops_l600_19;
  assign _zz__zz_when_Fp16Ops_l600_20_1 = {23'd0, _zz__zz_when_Fp16Ops_l600_20_2};
  assign _zz__zz_when_Fp16Ops_l603_6_1 = ($signed(_zz__zz_when_Fp16Ops_l603_6_2) + $signed(_zz__zz_when_Fp16Ops_l603_6_10));
  assign _zz__zz_when_Fp16Ops_l603_6_2 = ($signed(_zz__zz_when_Fp16Ops_l603_6_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l603_6_3 = ($signed(_zz__zz_when_Fp16Ops_l603_6_4) + $signed(_zz__zz_when_Fp16Ops_l603_6_7));
  assign _zz__zz_when_Fp16Ops_l603_6_4 = _zz__zz_when_Fp16Ops_l603_6_5;
  assign _zz__zz_when_Fp16Ops_l603_6_6 = _zz_when_Fp16Ops_l565_60[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_6_5 = {2'd0, _zz__zz_when_Fp16Ops_l603_6_6};
  assign _zz__zz_when_Fp16Ops_l603_6_7 = _zz__zz_when_Fp16Ops_l603_6_8;
  assign _zz__zz_when_Fp16Ops_l603_6_9 = _zz_when_Fp16Ops_l565_65[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_6_8 = {2'd0, _zz__zz_when_Fp16Ops_l603_6_9};
  assign _zz__zz_when_Fp16Ops_l603_6_10 = _zz__zz_when_Fp16Ops_l603_6_11;
  assign _zz__zz_when_Fp16Ops_l603_6_12 = when_Fp16Ops_l587_6;
  assign _zz__zz_when_Fp16Ops_l603_6_11 = {9'd0, _zz__zz_when_Fp16Ops_l603_6_12};
  assign _zz__zz_when_Fp16Ops_l603_6_13 = _zz__zz_when_Fp16Ops_l603_6_14;
  assign _zz__zz_when_Fp16Ops_l603_6_15 = when_Fp16Ops_l600_6;
  assign _zz__zz_when_Fp16Ops_l603_6_14 = {9'd0, _zz__zz_when_Fp16Ops_l603_6_15};
  assign _zz__zz_when_Fp16Ops_l515_18 = _zz_when_Fp16Ops_l603_6[7 : 0];
  assign _zz__zz_when_Fp16Ops_l492_6 = _zz__zz_when_Fp16Ops_l492_6_1;
  assign _zz__zz_when_Fp16Ops_l492_6_2 = _zz_when_Fp16Ops_l515_18[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_6_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_6_2};
  assign _zz__zz_dequant_fp16_6_4_1 = _zz__zz_dequant_fp16_6_4_2;
  assign _zz__zz_dequant_fp16_6_4 = _zz__zz_dequant_fp16_6_4_1[4:0];
  assign _zz__zz_dequant_fp16_6_4_2 = ($signed(6'h0e) - $signed(_zz__zz_dequant_fp16_6_4_3));
  assign _zz__zz_dequant_fp16_6_4_3 = _zz_when_Fp16Ops_l492_6[5:0];
  assign _zz__zz_dequant_fp16_6_9 = (_zz__zz_dequant_fp16_6_9_1 - 33'h000000001);
  assign _zz__zz_dequant_fp16_6_9_1 = (33'h000000001 <<< _zz_dequant_fp16_6_4);
  assign _zz__zz_dequant_fp16_6_10 = {1'd0, _zz_dequant_fp16_6_6};
  assign _zz__zz_dequant_fp16_6_10_2 = (_zz_dequant_fp16_6_7 && ((_zz_dequant_fp16_6_8 || _zz_dequant_fp16_6_9) || _zz_dequant_fp16_6_6[0]));
  assign _zz__zz_dequant_fp16_6_10_1 = {10'd0, _zz__zz_dequant_fp16_6_10_2};
  assign _zz__zz_when_Fp16Ops_l518_20 = _zz__zz_when_Fp16Ops_l518_20_1;
  assign _zz__zz_when_Fp16Ops_l518_20_2 = _zz_when_Fp16Ops_l518_19;
  assign _zz__zz_when_Fp16Ops_l518_20_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_20_2};
  assign _zz__zz_dequant_fp16_6 = _zz_when_Fp16Ops_l518_20[4 : 0];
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
  assign _zz__zz_when_Fp16Ops_l565_73 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_73_1);
  assign _zz__zz_when_Fp16Ops_l565_73_1 = {1'd0, _zz_when_Fp16Ops_l565_72};
  assign _zz__zz_when_Fp16Ops_l565_73_2 = {1'd0, _zz_when_Fp16Ops_l565_72};
  assign _zz__zz_when_Fp16Ops_l565_74 = ((_zz_when_Fp16Ops_l90_164 ? _zz__zz_when_Fp16Ops_l565_74_1 : _zz__zz_when_Fp16Ops_l565_74_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_74_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_74_2);
  assign _zz__zz_when_Fp16Ops_l565_74_2 = {1'd0, _zz_when_Fp16Ops_l565_73};
  assign _zz__zz_when_Fp16Ops_l565_74_3 = {1'd0, _zz_when_Fp16Ops_l565_73};
  assign _zz__zz_when_Fp16Ops_l565_70 = (8'h71 - _zz__zz_when_Fp16Ops_l565_70_1);
  assign _zz__zz_when_Fp16Ops_l565_70_1 = {3'd0, _zz_when_Fp16Ops_l565_74};
  assign _zz__zz_when_Fp16Ops_l565_70_2 = (_zz__zz_when_Fp16Ops_l565_70_3 <<< _zz_when_Fp16Ops_l565_74);
  assign _zz__zz_when_Fp16Ops_l565_70_3 = {1'd0, _zz_when_Fp16Ops_l231_14};
  assign _zz__zz_when_Fp16Ops_l565_70_4 = (_zz__zz_when_Fp16Ops_l565_70_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_70_5 = {3'd0, _zz_when_Fp16Ops_l230_38};
  assign _zz__zz_when_Fp16Ops_l565_78 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_78_1);
  assign _zz__zz_when_Fp16Ops_l565_78_1 = {1'd0, _zz_when_Fp16Ops_l565_77};
  assign _zz__zz_when_Fp16Ops_l565_78_2 = {1'd0, _zz_when_Fp16Ops_l565_77};
  assign _zz__zz_when_Fp16Ops_l565_79 = ((_zz_when_Fp16Ops_l90_171 ? _zz__zz_when_Fp16Ops_l565_79_1 : _zz__zz_when_Fp16Ops_l565_79_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_79_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_79_2);
  assign _zz__zz_when_Fp16Ops_l565_79_2 = {1'd0, _zz_when_Fp16Ops_l565_78};
  assign _zz__zz_when_Fp16Ops_l565_79_3 = {1'd0, _zz_when_Fp16Ops_l565_78};
  assign _zz__zz_when_Fp16Ops_l565_75 = (8'h71 - _zz__zz_when_Fp16Ops_l565_75_1);
  assign _zz__zz_when_Fp16Ops_l565_75_1 = {3'd0, _zz_when_Fp16Ops_l565_79};
  assign _zz__zz_when_Fp16Ops_l565_75_2 = (_zz__zz_when_Fp16Ops_l565_75_3 <<< _zz_when_Fp16Ops_l565_79);
  assign _zz__zz_when_Fp16Ops_l565_75_3 = {1'd0, _zz_when_Fp16Ops_l231_15};
  assign _zz__zz_when_Fp16Ops_l565_75_4 = (_zz__zz_when_Fp16Ops_l565_75_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_75_5 = {3'd0, _zz_when_Fp16Ops_l230_39};
  assign _zz__zz_when_Fp16Ops_l600_23 = {1'd0, _zz_when_Fp16Ops_l600_21};
  assign _zz__zz_when_Fp16Ops_l600_23_2 = _zz_when_Fp16Ops_l600_22;
  assign _zz__zz_when_Fp16Ops_l600_23_1 = {23'd0, _zz__zz_when_Fp16Ops_l600_23_2};
  assign _zz__zz_when_Fp16Ops_l603_7_1 = ($signed(_zz__zz_when_Fp16Ops_l603_7_2) + $signed(_zz__zz_when_Fp16Ops_l603_7_10));
  assign _zz__zz_when_Fp16Ops_l603_7_2 = ($signed(_zz__zz_when_Fp16Ops_l603_7_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l603_7_3 = ($signed(_zz__zz_when_Fp16Ops_l603_7_4) + $signed(_zz__zz_when_Fp16Ops_l603_7_7));
  assign _zz__zz_when_Fp16Ops_l603_7_4 = _zz__zz_when_Fp16Ops_l603_7_5;
  assign _zz__zz_when_Fp16Ops_l603_7_6 = _zz_when_Fp16Ops_l565_70[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_7_5 = {2'd0, _zz__zz_when_Fp16Ops_l603_7_6};
  assign _zz__zz_when_Fp16Ops_l603_7_7 = _zz__zz_when_Fp16Ops_l603_7_8;
  assign _zz__zz_when_Fp16Ops_l603_7_9 = _zz_when_Fp16Ops_l565_75[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_7_8 = {2'd0, _zz__zz_when_Fp16Ops_l603_7_9};
  assign _zz__zz_when_Fp16Ops_l603_7_10 = _zz__zz_when_Fp16Ops_l603_7_11;
  assign _zz__zz_when_Fp16Ops_l603_7_12 = when_Fp16Ops_l587_7;
  assign _zz__zz_when_Fp16Ops_l603_7_11 = {9'd0, _zz__zz_when_Fp16Ops_l603_7_12};
  assign _zz__zz_when_Fp16Ops_l603_7_13 = _zz__zz_when_Fp16Ops_l603_7_14;
  assign _zz__zz_when_Fp16Ops_l603_7_15 = when_Fp16Ops_l600_7;
  assign _zz__zz_when_Fp16Ops_l603_7_14 = {9'd0, _zz__zz_when_Fp16Ops_l603_7_15};
  assign _zz__zz_when_Fp16Ops_l515_21 = _zz_when_Fp16Ops_l603_7[7 : 0];
  assign _zz__zz_when_Fp16Ops_l492_7 = _zz__zz_when_Fp16Ops_l492_7_1;
  assign _zz__zz_when_Fp16Ops_l492_7_2 = _zz_when_Fp16Ops_l515_21[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_7_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_7_2};
  assign _zz__zz_dequant_fp16_7_4_1 = _zz__zz_dequant_fp16_7_4_2;
  assign _zz__zz_dequant_fp16_7_4 = _zz__zz_dequant_fp16_7_4_1[4:0];
  assign _zz__zz_dequant_fp16_7_4_2 = ($signed(6'h0e) - $signed(_zz__zz_dequant_fp16_7_4_3));
  assign _zz__zz_dequant_fp16_7_4_3 = _zz_when_Fp16Ops_l492_7[5:0];
  assign _zz__zz_dequant_fp16_7_9 = (_zz__zz_dequant_fp16_7_9_1 - 33'h000000001);
  assign _zz__zz_dequant_fp16_7_9_1 = (33'h000000001 <<< _zz_dequant_fp16_7_4);
  assign _zz__zz_dequant_fp16_7_10 = {1'd0, _zz_dequant_fp16_7_6};
  assign _zz__zz_dequant_fp16_7_10_2 = (_zz_dequant_fp16_7_7 && ((_zz_dequant_fp16_7_8 || _zz_dequant_fp16_7_9) || _zz_dequant_fp16_7_6[0]));
  assign _zz__zz_dequant_fp16_7_10_1 = {10'd0, _zz__zz_dequant_fp16_7_10_2};
  assign _zz__zz_when_Fp16Ops_l518_23 = _zz__zz_when_Fp16Ops_l518_23_1;
  assign _zz__zz_when_Fp16Ops_l518_23_2 = _zz_when_Fp16Ops_l518_22;
  assign _zz__zz_when_Fp16Ops_l518_23_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_23_2};
  assign _zz__zz_dequant_fp16_7 = _zz_when_Fp16Ops_l518_23[4 : 0];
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
  assign _zz__zz_when_Fp16Ops_l565_83 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_83_1);
  assign _zz__zz_when_Fp16Ops_l565_83_1 = {1'd0, _zz_when_Fp16Ops_l565_82};
  assign _zz__zz_when_Fp16Ops_l565_83_2 = {1'd0, _zz_when_Fp16Ops_l565_82};
  assign _zz__zz_when_Fp16Ops_l565_84 = ((_zz_when_Fp16Ops_l90_178 ? _zz__zz_when_Fp16Ops_l565_84_1 : _zz__zz_when_Fp16Ops_l565_84_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_84_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_84_2);
  assign _zz__zz_when_Fp16Ops_l565_84_2 = {1'd0, _zz_when_Fp16Ops_l565_83};
  assign _zz__zz_when_Fp16Ops_l565_84_3 = {1'd0, _zz_when_Fp16Ops_l565_83};
  assign _zz__zz_when_Fp16Ops_l565_80 = (8'h71 - _zz__zz_when_Fp16Ops_l565_80_1);
  assign _zz__zz_when_Fp16Ops_l565_80_1 = {3'd0, _zz_when_Fp16Ops_l565_84};
  assign _zz__zz_when_Fp16Ops_l565_80_2 = (_zz__zz_when_Fp16Ops_l565_80_3 <<< _zz_when_Fp16Ops_l565_84);
  assign _zz__zz_when_Fp16Ops_l565_80_3 = {1'd0, _zz_when_Fp16Ops_l231_16};
  assign _zz__zz_when_Fp16Ops_l565_80_4 = (_zz__zz_when_Fp16Ops_l565_80_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_80_5 = {3'd0, _zz_when_Fp16Ops_l230_41};
  assign _zz__zz_when_Fp16Ops_l565_88 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_88_1);
  assign _zz__zz_when_Fp16Ops_l565_88_1 = {1'd0, _zz_when_Fp16Ops_l565_87};
  assign _zz__zz_when_Fp16Ops_l565_88_2 = {1'd0, _zz_when_Fp16Ops_l565_87};
  assign _zz__zz_when_Fp16Ops_l565_89 = ((_zz_when_Fp16Ops_l90_185 ? _zz__zz_when_Fp16Ops_l565_89_1 : _zz__zz_when_Fp16Ops_l565_89_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_89_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_89_2);
  assign _zz__zz_when_Fp16Ops_l565_89_2 = {1'd0, _zz_when_Fp16Ops_l565_88};
  assign _zz__zz_when_Fp16Ops_l565_89_3 = {1'd0, _zz_when_Fp16Ops_l565_88};
  assign _zz__zz_when_Fp16Ops_l565_85 = (8'h71 - _zz__zz_when_Fp16Ops_l565_85_1);
  assign _zz__zz_when_Fp16Ops_l565_85_1 = {3'd0, _zz_when_Fp16Ops_l565_89};
  assign _zz__zz_when_Fp16Ops_l565_85_2 = (_zz__zz_when_Fp16Ops_l565_85_3 <<< _zz_when_Fp16Ops_l565_89);
  assign _zz__zz_when_Fp16Ops_l565_85_3 = {1'd0, _zz_when_Fp16Ops_l231_17};
  assign _zz__zz_when_Fp16Ops_l565_85_4 = (_zz__zz_when_Fp16Ops_l565_85_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_85_5 = {3'd0, _zz_when_Fp16Ops_l230_42};
  assign _zz__zz_when_Fp16Ops_l600_26 = {1'd0, _zz_when_Fp16Ops_l600_24};
  assign _zz__zz_when_Fp16Ops_l600_26_2 = _zz_when_Fp16Ops_l600_25;
  assign _zz__zz_when_Fp16Ops_l600_26_1 = {23'd0, _zz__zz_when_Fp16Ops_l600_26_2};
  assign _zz__zz_when_Fp16Ops_l603_8_1 = ($signed(_zz__zz_when_Fp16Ops_l603_8_2) + $signed(_zz__zz_when_Fp16Ops_l603_8_10));
  assign _zz__zz_when_Fp16Ops_l603_8_2 = ($signed(_zz__zz_when_Fp16Ops_l603_8_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l603_8_3 = ($signed(_zz__zz_when_Fp16Ops_l603_8_4) + $signed(_zz__zz_when_Fp16Ops_l603_8_7));
  assign _zz__zz_when_Fp16Ops_l603_8_4 = _zz__zz_when_Fp16Ops_l603_8_5;
  assign _zz__zz_when_Fp16Ops_l603_8_6 = _zz_when_Fp16Ops_l565_80[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_8_5 = {2'd0, _zz__zz_when_Fp16Ops_l603_8_6};
  assign _zz__zz_when_Fp16Ops_l603_8_7 = _zz__zz_when_Fp16Ops_l603_8_8;
  assign _zz__zz_when_Fp16Ops_l603_8_9 = _zz_when_Fp16Ops_l565_85[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_8_8 = {2'd0, _zz__zz_when_Fp16Ops_l603_8_9};
  assign _zz__zz_when_Fp16Ops_l603_8_10 = _zz__zz_when_Fp16Ops_l603_8_11;
  assign _zz__zz_when_Fp16Ops_l603_8_12 = when_Fp16Ops_l587_8;
  assign _zz__zz_when_Fp16Ops_l603_8_11 = {9'd0, _zz__zz_when_Fp16Ops_l603_8_12};
  assign _zz__zz_when_Fp16Ops_l603_8_13 = _zz__zz_when_Fp16Ops_l603_8_14;
  assign _zz__zz_when_Fp16Ops_l603_8_15 = when_Fp16Ops_l600_8;
  assign _zz__zz_when_Fp16Ops_l603_8_14 = {9'd0, _zz__zz_when_Fp16Ops_l603_8_15};
  assign _zz__zz_when_Fp16Ops_l515_24 = _zz_when_Fp16Ops_l603_8[7 : 0];
  assign _zz__zz_when_Fp16Ops_l492_8 = _zz__zz_when_Fp16Ops_l492_8_1;
  assign _zz__zz_when_Fp16Ops_l492_8_2 = _zz_when_Fp16Ops_l515_24[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_8_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_8_2};
  assign _zz__zz_when_Fp16Ops_l518_26_1 = _zz__zz_when_Fp16Ops_l518_26_2;
  assign _zz__zz_when_Fp16Ops_l518_26 = _zz__zz_when_Fp16Ops_l518_26_1[4:0];
  assign _zz__zz_when_Fp16Ops_l518_26_2 = ($signed(6'h0e) - $signed(_zz__zz_when_Fp16Ops_l518_26_3));
  assign _zz__zz_when_Fp16Ops_l518_26_3 = _zz_when_Fp16Ops_l492_8[5:0];
  assign _zz__zz_when_Fp16Ops_l518_31 = (_zz__zz_when_Fp16Ops_l518_31_1 - 33'h000000001);
  assign _zz__zz_when_Fp16Ops_l518_31_1 = (33'h000000001 <<< _zz_when_Fp16Ops_l518_26);
  assign _zz__zz_when_Fp16Ops_l518_33 = {1'd0, _zz_when_Fp16Ops_l518_28};
  assign _zz__zz_when_Fp16Ops_l518_33_2 = (_zz_when_Fp16Ops_l518_29 && ((_zz_when_Fp16Ops_l518_30 || _zz_when_Fp16Ops_l518_31) || _zz_when_Fp16Ops_l518_28[0]));
  assign _zz__zz_when_Fp16Ops_l518_33_1 = {10'd0, _zz__zz_when_Fp16Ops_l518_33_2};
  assign _zz__zz_when_Fp16Ops_l518_35 = _zz__zz_when_Fp16Ops_l518_35_1;
  assign _zz__zz_when_Fp16Ops_l518_35_2 = _zz_when_Fp16Ops_l518_34;
  assign _zz__zz_when_Fp16Ops_l518_35_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_35_2};
  assign _zz__zz_when_Fp16Ops_l230_43 = _zz_when_Fp16Ops_l518_35[4 : 0];
  assign _zz__zz_when_Fp16Ops_l325_3 = (4'b0100 + _zz__zz_when_Fp16Ops_l325_3_1);
  assign _zz__zz_when_Fp16Ops_l325_3_1 = {1'd0, _zz_when_Fp16Ops_l325_2};
  assign _zz__zz_when_Fp16Ops_l325_3_2 = {1'd0, _zz_when_Fp16Ops_l325_2};
  assign _zz__zz_when_Fp16Ops_l325_4 = ((_zz_when_Fp16Ops_l90_192 ? _zz__zz_when_Fp16Ops_l325_4_1 : _zz__zz_when_Fp16Ops_l325_4_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l325_4_1 = (5'h08 + _zz__zz_when_Fp16Ops_l325_4_2);
  assign _zz__zz_when_Fp16Ops_l325_4_2 = {1'd0, _zz_when_Fp16Ops_l325_3};
  assign _zz__zz_when_Fp16Ops_l325_4_3 = {1'd0, _zz_when_Fp16Ops_l325_3};
  assign _zz__zz_when_Fp16Ops_l325 = (8'h71 - _zz__zz_when_Fp16Ops_l325_1);
  assign _zz__zz_when_Fp16Ops_l325_1 = {3'd0, _zz_when_Fp16Ops_l325_4};
  assign _zz__zz_when_Fp16Ops_l325_2 = (_zz__zz_when_Fp16Ops_l325_5 <<< _zz_when_Fp16Ops_l325_4);
  assign _zz__zz_when_Fp16Ops_l325_5 = {1'd0, _zz_when_Fp16Ops_l231_18};
  assign _zz__zz_when_Fp16Ops_l325_6 = (_zz__zz_when_Fp16Ops_l325_7 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l325_7 = {3'd0, _zz_when_Fp16Ops_l230_46};
  assign _zz__zz_when_Fp16Ops_l368_1 = _zz_when_Fp16Ops_l350_7[4:0];
  assign _zz__zz_accum_fp_0_2 = (_zz__zz_accum_fp_0_2_1 - 28'h0000001);
  assign _zz__zz_accum_fp_0_2_1 = (28'h0000001 <<< _zz__zz_accum_fp_0_2_2);
  assign _zz__zz_accum_fp_0_2_2 = _zz_when_Fp16Ops_l350_7[4:0];
  assign _zz__zz_when_Fp16Ops_l368_2_1 = _zz_accum_fp_0_2;
  assign _zz__zz_when_Fp16Ops_l368_2 = {26'd0, _zz__zz_when_Fp16Ops_l368_2_1};
  assign _zz__zz_when_Fp16Ops_l368_3 = {1'd0, _zz_when_Fp16Ops_l368};
  assign _zz__zz_when_Fp16Ops_l368_3_1 = {1'd0, _zz_when_Fp16Ops_l368_2};
  assign _zz__zz_when_Fp16Ops_l368_3_2 = {1'd0, _zz_when_Fp16Ops_l368};
  assign _zz__zz_when_Fp16Ops_l368_3_3 = {1'd0, _zz_when_Fp16Ops_l368_2};
  assign _zz__zz_when_Fp16Ops_l377_5 = (4'b0100 + _zz__zz_when_Fp16Ops_l377_5_1);
  assign _zz__zz_when_Fp16Ops_l377_5_1 = {1'd0, _zz_when_Fp16Ops_l377_4};
  assign _zz__zz_when_Fp16Ops_l377_5_2 = {1'd0, _zz_when_Fp16Ops_l377_4};
  assign _zz__zz_when_Fp16Ops_l377_6 = (5'h08 + _zz__zz_when_Fp16Ops_l377_6_1);
  assign _zz__zz_when_Fp16Ops_l377_6_1 = {1'd0, _zz_when_Fp16Ops_l377_5};
  assign _zz__zz_when_Fp16Ops_l377_6_2 = {1'd0, _zz_when_Fp16Ops_l377_5};
  assign _zz__zz_when_Fp16Ops_l377_9 = (4'b0100 + _zz__zz_when_Fp16Ops_l377_9_1);
  assign _zz__zz_when_Fp16Ops_l377_9_1 = {1'd0, _zz_when_Fp16Ops_l377_8};
  assign _zz__zz_when_Fp16Ops_l377_9_2 = {1'd0, _zz_when_Fp16Ops_l377_8};
  assign _zz__zz_when_Fp16Ops_l377_10 = (6'h20 + _zz__zz_when_Fp16Ops_l377_10_1);
  assign _zz__zz_when_Fp16Ops_l377_10_2 = (_zz_when_Fp16Ops_l377_7 ? _zz__zz_when_Fp16Ops_l377_10_3 : _zz__zz_when_Fp16Ops_l377_10_5);
  assign _zz__zz_when_Fp16Ops_l377_10_1 = {1'd0, _zz__zz_when_Fp16Ops_l377_10_2};
  assign _zz__zz_when_Fp16Ops_l377_10_3 = (5'h08 + _zz__zz_when_Fp16Ops_l377_10_4);
  assign _zz__zz_when_Fp16Ops_l377_10_4 = {1'd0, _zz_when_Fp16Ops_l377_9};
  assign _zz__zz_when_Fp16Ops_l377_10_5 = {1'd0, _zz_when_Fp16Ops_l377_9};
  assign _zz__zz_when_Fp16Ops_l377_10_6 = (6'h10 + _zz__zz_when_Fp16Ops_l377_10_7);
  assign _zz__zz_when_Fp16Ops_l377_10_7 = {1'd0, _zz_when_Fp16Ops_l377_6};
  assign _zz__zz_when_Fp16Ops_l377_10_8 = {1'd0, _zz_when_Fp16Ops_l377_6};
  assign _zz__zz_when_Fp16Ops_l406_1 = (_zz_when_Fp16Ops_l377_10 - 6'h1a);
  assign _zz__zz_accum_fp_0_4 = (_zz__zz_accum_fp_0_4_1 - 29'h00000001);
  assign _zz__zz_accum_fp_0_4_1 = (29'h00000001 <<< _zz_when_Fp16Ops_l406_1);
  assign _zz__zz_when_Fp16Ops_l406 = _zz__zz_when_Fp16Ops_l406_2;
  assign _zz__zz_when_Fp16Ops_l406_2 = {2'd0, _zz_when_Fp16Ops_l350_6};
  assign _zz__zz_when_Fp16Ops_l406_3 = _zz__zz_when_Fp16Ops_l406_4;
  assign _zz__zz_when_Fp16Ops_l406_4 = {5'd0, _zz_when_Fp16Ops_l406_1};
  assign _zz__zz_when_Fp16Ops_l406_2_1 = (6'h1a - _zz_when_Fp16Ops_l377_10);
  assign _zz__zz_when_Fp16Ops_l406_5 = _zz__zz_when_Fp16Ops_l406_6;
  assign _zz__zz_when_Fp16Ops_l406_6 = {2'd0, _zz_when_Fp16Ops_l350_6};
  assign _zz__zz_when_Fp16Ops_l406_7 = _zz__zz_when_Fp16Ops_l406_8;
  assign _zz__zz_when_Fp16Ops_l406_8 = {5'd0, _zz_when_Fp16Ops_l406_2};
  assign _zz__zz_when_Fp16Ops_l406_9 = {2'd0, _zz_when_Fp16Ops_l350_6};
  assign _zz__zz_accum_fp_0_6 = {1'd0, _zz_accum_fp_0_5};
  assign _zz__zz_accum_fp_0_6_2 = (_zz_accum_fp_0_3[2] && ((_zz_accum_fp_0_3[1] || ((_zz_accum_fp_0_3[0] || _zz_accum_fp_0_2) || _zz_accum_fp_0_4)) || _zz_accum_fp_0_5[0]));
  assign _zz__zz_accum_fp_0_6_1 = {23'd0, _zz__zz_accum_fp_0_6_2};
  assign _zz__zz_when_Fp16Ops_l406_4_1 = _zz__zz_when_Fp16Ops_l406_4_2;
  assign _zz__zz_when_Fp16Ops_l406_4_3 = _zz_when_Fp16Ops_l406_3;
  assign _zz__zz_when_Fp16Ops_l406_4_2 = {9'd0, _zz__zz_when_Fp16Ops_l406_4_3};
  assign _zz__zz_accum_fp_0 = _zz_when_Fp16Ops_l406_4[7 : 0];
  assign _zz__zz_accum_fp_0_8 = _zz__zz_accum_fp_0_8_1;
  assign _zz__zz_accum_fp_0_8_1 = ($signed(10'h001) - $signed(_zz_when_Fp16Ops_l406_4));
  assign _zz__zz_accum_fp_0_9 = _zz_accum_fp_0_8[4:0];
  assign _zz__zz_accum_fp_0_13 = {1'd0, _zz_accum_fp_0_12};
  assign _zz__zz_accum_fp_0_13_2 = (_zz_accum_fp_0_11[1] && ((_zz_accum_fp_0_11[0] || (((|(_zz_accum_fp_0_10 & _zz__zz_accum_fp_0_13_3[25 : 0])) || (_zz_accum_fp_0_2 || _zz_accum_fp_0_4)) || ((8'h1a < _zz_accum_fp_0_8) && (|_zz_accum_fp_0_10)))) || _zz_accum_fp_0_12[0]));
  assign _zz__zz_accum_fp_0_13_1 = {23'd0, _zz__zz_accum_fp_0_13_2};
  assign _zz__zz_accum_fp_0_13_3 = (_zz__zz_accum_fp_0_13_4 - 27'h0000001);
  assign _zz__zz_accum_fp_0_13_4 = (27'h0000001 <<< _zz_accum_fp_0_9);
  assign _zz_accum_int_0_1 = ($signed(_zz_accum_int_0_2) * $signed(_zz_accum_int_0_6));
  assign _zz_accum_int_0 = _zz_accum_int_0_1[31:0];
  assign _zz_accum_int_0_3 = (activeBuf ? _zz_accum_int_0_4 : _zz_accum_int_0_5);
  assign _zz_accum_int_0_2 = {{24{_zz_accum_int_0_3[7]}}, _zz_accum_int_0_3};
  assign _zz_accum_int_0_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l565_93 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_93_1);
  assign _zz__zz_when_Fp16Ops_l565_93_1 = {1'd0, _zz_when_Fp16Ops_l565_92};
  assign _zz__zz_when_Fp16Ops_l565_93_2 = {1'd0, _zz_when_Fp16Ops_l565_92};
  assign _zz__zz_when_Fp16Ops_l565_94 = ((_zz_when_Fp16Ops_l90_212 ? _zz__zz_when_Fp16Ops_l565_94_1 : _zz__zz_when_Fp16Ops_l565_94_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_94_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_94_2);
  assign _zz__zz_when_Fp16Ops_l565_94_2 = {1'd0, _zz_when_Fp16Ops_l565_93};
  assign _zz__zz_when_Fp16Ops_l565_94_3 = {1'd0, _zz_when_Fp16Ops_l565_93};
  assign _zz__zz_when_Fp16Ops_l565_90 = (8'h71 - _zz__zz_when_Fp16Ops_l565_90_1);
  assign _zz__zz_when_Fp16Ops_l565_90_1 = {3'd0, _zz_when_Fp16Ops_l565_94};
  assign _zz__zz_when_Fp16Ops_l565_90_2 = (_zz__zz_when_Fp16Ops_l565_90_3 <<< _zz_when_Fp16Ops_l565_94);
  assign _zz__zz_when_Fp16Ops_l565_90_3 = {1'd0, _zz_when_Fp16Ops_l231_19};
  assign _zz__zz_when_Fp16Ops_l565_90_4 = (_zz__zz_when_Fp16Ops_l565_90_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_90_5 = {3'd0, _zz_when_Fp16Ops_l230_48};
  assign _zz__zz_when_Fp16Ops_l565_98 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_98_1);
  assign _zz__zz_when_Fp16Ops_l565_98_1 = {1'd0, _zz_when_Fp16Ops_l565_97};
  assign _zz__zz_when_Fp16Ops_l565_98_2 = {1'd0, _zz_when_Fp16Ops_l565_97};
  assign _zz__zz_when_Fp16Ops_l565_99 = ((_zz_when_Fp16Ops_l90_219 ? _zz__zz_when_Fp16Ops_l565_99_1 : _zz__zz_when_Fp16Ops_l565_99_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_99_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_99_2);
  assign _zz__zz_when_Fp16Ops_l565_99_2 = {1'd0, _zz_when_Fp16Ops_l565_98};
  assign _zz__zz_when_Fp16Ops_l565_99_3 = {1'd0, _zz_when_Fp16Ops_l565_98};
  assign _zz__zz_when_Fp16Ops_l565_95 = (8'h71 - _zz__zz_when_Fp16Ops_l565_95_1);
  assign _zz__zz_when_Fp16Ops_l565_95_1 = {3'd0, _zz_when_Fp16Ops_l565_99};
  assign _zz__zz_when_Fp16Ops_l565_95_2 = (_zz__zz_when_Fp16Ops_l565_95_3 <<< _zz_when_Fp16Ops_l565_99);
  assign _zz__zz_when_Fp16Ops_l565_95_3 = {1'd0, _zz_when_Fp16Ops_l231_20};
  assign _zz__zz_when_Fp16Ops_l565_95_4 = (_zz__zz_when_Fp16Ops_l565_95_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_95_5 = {3'd0, _zz_when_Fp16Ops_l230_49};
  assign _zz__zz_when_Fp16Ops_l600_29 = {1'd0, _zz_when_Fp16Ops_l600_27};
  assign _zz__zz_when_Fp16Ops_l600_29_2 = _zz_when_Fp16Ops_l600_28;
  assign _zz__zz_when_Fp16Ops_l600_29_1 = {23'd0, _zz__zz_when_Fp16Ops_l600_29_2};
  assign _zz__zz_when_Fp16Ops_l603_9_1 = ($signed(_zz__zz_when_Fp16Ops_l603_9_2) + $signed(_zz__zz_when_Fp16Ops_l603_9_10));
  assign _zz__zz_when_Fp16Ops_l603_9_2 = ($signed(_zz__zz_when_Fp16Ops_l603_9_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l603_9_3 = ($signed(_zz__zz_when_Fp16Ops_l603_9_4) + $signed(_zz__zz_when_Fp16Ops_l603_9_7));
  assign _zz__zz_when_Fp16Ops_l603_9_4 = _zz__zz_when_Fp16Ops_l603_9_5;
  assign _zz__zz_when_Fp16Ops_l603_9_6 = _zz_when_Fp16Ops_l565_90[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_9_5 = {2'd0, _zz__zz_when_Fp16Ops_l603_9_6};
  assign _zz__zz_when_Fp16Ops_l603_9_7 = _zz__zz_when_Fp16Ops_l603_9_8;
  assign _zz__zz_when_Fp16Ops_l603_9_9 = _zz_when_Fp16Ops_l565_95[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_9_8 = {2'd0, _zz__zz_when_Fp16Ops_l603_9_9};
  assign _zz__zz_when_Fp16Ops_l603_9_10 = _zz__zz_when_Fp16Ops_l603_9_11;
  assign _zz__zz_when_Fp16Ops_l603_9_12 = when_Fp16Ops_l587_9;
  assign _zz__zz_when_Fp16Ops_l603_9_11 = {9'd0, _zz__zz_when_Fp16Ops_l603_9_12};
  assign _zz__zz_when_Fp16Ops_l603_9_13 = _zz__zz_when_Fp16Ops_l603_9_14;
  assign _zz__zz_when_Fp16Ops_l603_9_15 = when_Fp16Ops_l600_9;
  assign _zz__zz_when_Fp16Ops_l603_9_14 = {9'd0, _zz__zz_when_Fp16Ops_l603_9_15};
  assign _zz__zz_when_Fp16Ops_l515_27 = _zz_when_Fp16Ops_l603_9[7 : 0];
  assign _zz__zz_when_Fp16Ops_l492_9 = _zz__zz_when_Fp16Ops_l492_9_1;
  assign _zz__zz_when_Fp16Ops_l492_9_2 = _zz_when_Fp16Ops_l515_27[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_9_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_9_2};
  assign _zz__zz_when_Fp16Ops_l518_38_1 = _zz__zz_when_Fp16Ops_l518_38_2;
  assign _zz__zz_when_Fp16Ops_l518_38 = _zz__zz_when_Fp16Ops_l518_38_1[4:0];
  assign _zz__zz_when_Fp16Ops_l518_38_2 = ($signed(6'h0e) - $signed(_zz__zz_when_Fp16Ops_l518_38_3));
  assign _zz__zz_when_Fp16Ops_l518_38_3 = _zz_when_Fp16Ops_l492_9[5:0];
  assign _zz__zz_when_Fp16Ops_l518_43 = (_zz__zz_when_Fp16Ops_l518_43_1 - 33'h000000001);
  assign _zz__zz_when_Fp16Ops_l518_43_1 = (33'h000000001 <<< _zz_when_Fp16Ops_l518_38);
  assign _zz__zz_when_Fp16Ops_l518_45 = {1'd0, _zz_when_Fp16Ops_l518_40};
  assign _zz__zz_when_Fp16Ops_l518_45_2 = (_zz_when_Fp16Ops_l518_41 && ((_zz_when_Fp16Ops_l518_42 || _zz_when_Fp16Ops_l518_43) || _zz_when_Fp16Ops_l518_40[0]));
  assign _zz__zz_when_Fp16Ops_l518_45_1 = {10'd0, _zz__zz_when_Fp16Ops_l518_45_2};
  assign _zz__zz_when_Fp16Ops_l518_47 = _zz__zz_when_Fp16Ops_l518_47_1;
  assign _zz__zz_when_Fp16Ops_l518_47_2 = _zz_when_Fp16Ops_l518_46;
  assign _zz__zz_when_Fp16Ops_l518_47_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_47_2};
  assign _zz__zz_when_Fp16Ops_l230_50 = _zz_when_Fp16Ops_l518_47[4 : 0];
  assign _zz__zz_when_Fp16Ops_l325_8 = (4'b0100 + _zz__zz_when_Fp16Ops_l325_8_1);
  assign _zz__zz_when_Fp16Ops_l325_8_1 = {1'd0, _zz_when_Fp16Ops_l325_7};
  assign _zz__zz_when_Fp16Ops_l325_8_2 = {1'd0, _zz_when_Fp16Ops_l325_7};
  assign _zz__zz_when_Fp16Ops_l325_9 = ((_zz_when_Fp16Ops_l90_226 ? _zz__zz_when_Fp16Ops_l325_9_1 : _zz__zz_when_Fp16Ops_l325_9_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l325_9_1 = (5'h08 + _zz__zz_when_Fp16Ops_l325_9_2);
  assign _zz__zz_when_Fp16Ops_l325_9_2 = {1'd0, _zz_when_Fp16Ops_l325_8};
  assign _zz__zz_when_Fp16Ops_l325_9_3 = {1'd0, _zz_when_Fp16Ops_l325_8};
  assign _zz__zz_when_Fp16Ops_l325_5_1 = (8'h71 - _zz__zz_when_Fp16Ops_l325_5_2);
  assign _zz__zz_when_Fp16Ops_l325_5_2 = {3'd0, _zz_when_Fp16Ops_l325_9};
  assign _zz__zz_when_Fp16Ops_l325_5_3 = (_zz__zz_when_Fp16Ops_l325_5_4 <<< _zz_when_Fp16Ops_l325_9);
  assign _zz__zz_when_Fp16Ops_l325_5_4 = {1'd0, _zz_when_Fp16Ops_l231_21};
  assign _zz__zz_when_Fp16Ops_l325_5_5 = (_zz__zz_when_Fp16Ops_l325_5_6 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l325_5_6 = {3'd0, _zz_when_Fp16Ops_l230_53};
  assign _zz__zz_when_Fp16Ops_l368_5 = _zz_when_Fp16Ops_l350_15[4:0];
  assign _zz__zz_accum_fp_1_2 = (_zz__zz_accum_fp_1_2_1 - 28'h0000001);
  assign _zz__zz_accum_fp_1_2_1 = (28'h0000001 <<< _zz__zz_accum_fp_1_2_2);
  assign _zz__zz_accum_fp_1_2_2 = _zz_when_Fp16Ops_l350_15[4:0];
  assign _zz__zz_when_Fp16Ops_l368_6_1 = _zz_accum_fp_1_2;
  assign _zz__zz_when_Fp16Ops_l368_6 = {26'd0, _zz__zz_when_Fp16Ops_l368_6_1};
  assign _zz__zz_when_Fp16Ops_l368_7 = {1'd0, _zz_when_Fp16Ops_l368_4};
  assign _zz__zz_when_Fp16Ops_l368_7_1 = {1'd0, _zz_when_Fp16Ops_l368_6};
  assign _zz__zz_when_Fp16Ops_l368_7_2 = {1'd0, _zz_when_Fp16Ops_l368_4};
  assign _zz__zz_when_Fp16Ops_l368_7_3 = {1'd0, _zz_when_Fp16Ops_l368_6};
  assign _zz__zz_when_Fp16Ops_l377_16 = (4'b0100 + _zz__zz_when_Fp16Ops_l377_16_1);
  assign _zz__zz_when_Fp16Ops_l377_16_1 = {1'd0, _zz_when_Fp16Ops_l377_15};
  assign _zz__zz_when_Fp16Ops_l377_16_2 = {1'd0, _zz_when_Fp16Ops_l377_15};
  assign _zz__zz_when_Fp16Ops_l377_17 = (5'h08 + _zz__zz_when_Fp16Ops_l377_17_1);
  assign _zz__zz_when_Fp16Ops_l377_17_1 = {1'd0, _zz_when_Fp16Ops_l377_16};
  assign _zz__zz_when_Fp16Ops_l377_17_2 = {1'd0, _zz_when_Fp16Ops_l377_16};
  assign _zz__zz_when_Fp16Ops_l377_20 = (4'b0100 + _zz__zz_when_Fp16Ops_l377_20_1);
  assign _zz__zz_when_Fp16Ops_l377_20_1 = {1'd0, _zz_when_Fp16Ops_l377_19};
  assign _zz__zz_when_Fp16Ops_l377_20_2 = {1'd0, _zz_when_Fp16Ops_l377_19};
  assign _zz__zz_when_Fp16Ops_l377_21 = (6'h20 + _zz__zz_when_Fp16Ops_l377_21_1);
  assign _zz__zz_when_Fp16Ops_l377_21_2 = (_zz_when_Fp16Ops_l377_18 ? _zz__zz_when_Fp16Ops_l377_21_3 : _zz__zz_when_Fp16Ops_l377_21_5);
  assign _zz__zz_when_Fp16Ops_l377_21_1 = {1'd0, _zz__zz_when_Fp16Ops_l377_21_2};
  assign _zz__zz_when_Fp16Ops_l377_21_3 = (5'h08 + _zz__zz_when_Fp16Ops_l377_21_4);
  assign _zz__zz_when_Fp16Ops_l377_21_4 = {1'd0, _zz_when_Fp16Ops_l377_20};
  assign _zz__zz_when_Fp16Ops_l377_21_5 = {1'd0, _zz_when_Fp16Ops_l377_20};
  assign _zz__zz_when_Fp16Ops_l377_21_6 = (6'h10 + _zz__zz_when_Fp16Ops_l377_21_7);
  assign _zz__zz_when_Fp16Ops_l377_21_7 = {1'd0, _zz_when_Fp16Ops_l377_17};
  assign _zz__zz_when_Fp16Ops_l377_21_8 = {1'd0, _zz_when_Fp16Ops_l377_17};
  assign _zz__zz_when_Fp16Ops_l406_6_1 = (_zz_when_Fp16Ops_l377_21 - 6'h1a);
  assign _zz__zz_accum_fp_1_4 = (_zz__zz_accum_fp_1_4_1 - 29'h00000001);
  assign _zz__zz_accum_fp_1_4_1 = (29'h00000001 <<< _zz_when_Fp16Ops_l406_6);
  assign _zz__zz_when_Fp16Ops_l406_5_1 = _zz__zz_when_Fp16Ops_l406_5_2;
  assign _zz__zz_when_Fp16Ops_l406_5_2 = {2'd0, _zz_when_Fp16Ops_l350_14};
  assign _zz__zz_when_Fp16Ops_l406_5_3 = _zz__zz_when_Fp16Ops_l406_5_4;
  assign _zz__zz_when_Fp16Ops_l406_5_4 = {5'd0, _zz_when_Fp16Ops_l406_6};
  assign _zz__zz_when_Fp16Ops_l406_7_1 = (6'h1a - _zz_when_Fp16Ops_l377_21);
  assign _zz__zz_when_Fp16Ops_l406_5_5 = _zz__zz_when_Fp16Ops_l406_5_6;
  assign _zz__zz_when_Fp16Ops_l406_5_6 = {2'd0, _zz_when_Fp16Ops_l350_14};
  assign _zz__zz_when_Fp16Ops_l406_5_7 = _zz__zz_when_Fp16Ops_l406_5_8;
  assign _zz__zz_when_Fp16Ops_l406_5_8 = {5'd0, _zz_when_Fp16Ops_l406_7};
  assign _zz__zz_when_Fp16Ops_l406_5_9 = {2'd0, _zz_when_Fp16Ops_l350_14};
  assign _zz__zz_accum_fp_1_6 = {1'd0, _zz_accum_fp_1_5};
  assign _zz__zz_accum_fp_1_6_2 = (_zz_accum_fp_1_3[2] && ((_zz_accum_fp_1_3[1] || ((_zz_accum_fp_1_3[0] || _zz_accum_fp_1_2) || _zz_accum_fp_1_4)) || _zz_accum_fp_1_5[0]));
  assign _zz__zz_accum_fp_1_6_1 = {23'd0, _zz__zz_accum_fp_1_6_2};
  assign _zz__zz_when_Fp16Ops_l406_9_1 = _zz__zz_when_Fp16Ops_l406_9_2;
  assign _zz__zz_when_Fp16Ops_l406_9_3 = _zz_when_Fp16Ops_l406_8;
  assign _zz__zz_when_Fp16Ops_l406_9_2 = {9'd0, _zz__zz_when_Fp16Ops_l406_9_3};
  assign _zz__zz_accum_fp_1 = _zz_when_Fp16Ops_l406_9[7 : 0];
  assign _zz__zz_accum_fp_1_8 = _zz__zz_accum_fp_1_8_1;
  assign _zz__zz_accum_fp_1_8_1 = ($signed(10'h001) - $signed(_zz_when_Fp16Ops_l406_9));
  assign _zz__zz_accum_fp_1_9 = _zz_accum_fp_1_8[4:0];
  assign _zz__zz_accum_fp_1_13 = {1'd0, _zz_accum_fp_1_12};
  assign _zz__zz_accum_fp_1_13_2 = (_zz_accum_fp_1_11[1] && ((_zz_accum_fp_1_11[0] || (((|(_zz_accum_fp_1_10 & _zz__zz_accum_fp_1_13_3[25 : 0])) || (_zz_accum_fp_1_2 || _zz_accum_fp_1_4)) || ((8'h1a < _zz_accum_fp_1_8) && (|_zz_accum_fp_1_10)))) || _zz_accum_fp_1_12[0]));
  assign _zz__zz_accum_fp_1_13_1 = {23'd0, _zz__zz_accum_fp_1_13_2};
  assign _zz__zz_accum_fp_1_13_3 = (_zz__zz_accum_fp_1_13_4 - 27'h0000001);
  assign _zz__zz_accum_fp_1_13_4 = (27'h0000001 <<< _zz_accum_fp_1_9);
  assign _zz_accum_int_1_1 = ($signed(_zz_accum_int_1_2) * $signed(_zz_accum_int_1_6));
  assign _zz_accum_int_1 = _zz_accum_int_1_1[31:0];
  assign _zz_accum_int_1_3 = (activeBuf ? _zz_accum_int_1_4 : _zz_accum_int_1_5);
  assign _zz_accum_int_1_2 = {{24{_zz_accum_int_1_3[7]}}, _zz_accum_int_1_3};
  assign _zz_accum_int_1_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l565_103 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_103_1);
  assign _zz__zz_when_Fp16Ops_l565_103_1 = {1'd0, _zz_when_Fp16Ops_l565_102};
  assign _zz__zz_when_Fp16Ops_l565_103_2 = {1'd0, _zz_when_Fp16Ops_l565_102};
  assign _zz__zz_when_Fp16Ops_l565_104 = ((_zz_when_Fp16Ops_l90_246 ? _zz__zz_when_Fp16Ops_l565_104_1 : _zz__zz_when_Fp16Ops_l565_104_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_104_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_104_2);
  assign _zz__zz_when_Fp16Ops_l565_104_2 = {1'd0, _zz_when_Fp16Ops_l565_103};
  assign _zz__zz_when_Fp16Ops_l565_104_3 = {1'd0, _zz_when_Fp16Ops_l565_103};
  assign _zz__zz_when_Fp16Ops_l565_100 = (8'h71 - _zz__zz_when_Fp16Ops_l565_100_1);
  assign _zz__zz_when_Fp16Ops_l565_100_1 = {3'd0, _zz_when_Fp16Ops_l565_104};
  assign _zz__zz_when_Fp16Ops_l565_100_2 = (_zz__zz_when_Fp16Ops_l565_100_3 <<< _zz_when_Fp16Ops_l565_104);
  assign _zz__zz_when_Fp16Ops_l565_100_3 = {1'd0, _zz_when_Fp16Ops_l231_22};
  assign _zz__zz_when_Fp16Ops_l565_100_4 = (_zz__zz_when_Fp16Ops_l565_100_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_100_5 = {3'd0, _zz_when_Fp16Ops_l230_55};
  assign _zz__zz_when_Fp16Ops_l565_108 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_108_1);
  assign _zz__zz_when_Fp16Ops_l565_108_1 = {1'd0, _zz_when_Fp16Ops_l565_107};
  assign _zz__zz_when_Fp16Ops_l565_108_2 = {1'd0, _zz_when_Fp16Ops_l565_107};
  assign _zz__zz_when_Fp16Ops_l565_109 = ((_zz_when_Fp16Ops_l90_253 ? _zz__zz_when_Fp16Ops_l565_109_1 : _zz__zz_when_Fp16Ops_l565_109_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_109_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_109_2);
  assign _zz__zz_when_Fp16Ops_l565_109_2 = {1'd0, _zz_when_Fp16Ops_l565_108};
  assign _zz__zz_when_Fp16Ops_l565_109_3 = {1'd0, _zz_when_Fp16Ops_l565_108};
  assign _zz__zz_when_Fp16Ops_l565_105 = (8'h71 - _zz__zz_when_Fp16Ops_l565_105_1);
  assign _zz__zz_when_Fp16Ops_l565_105_1 = {3'd0, _zz_when_Fp16Ops_l565_109};
  assign _zz__zz_when_Fp16Ops_l565_105_2 = (_zz__zz_when_Fp16Ops_l565_105_3 <<< _zz_when_Fp16Ops_l565_109);
  assign _zz__zz_when_Fp16Ops_l565_105_3 = {1'd0, _zz_when_Fp16Ops_l231_23};
  assign _zz__zz_when_Fp16Ops_l565_105_4 = (_zz__zz_when_Fp16Ops_l565_105_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_105_5 = {3'd0, _zz_when_Fp16Ops_l230_56};
  assign _zz__zz_when_Fp16Ops_l600_32 = {1'd0, _zz_when_Fp16Ops_l600_30};
  assign _zz__zz_when_Fp16Ops_l600_32_2 = _zz_when_Fp16Ops_l600_31;
  assign _zz__zz_when_Fp16Ops_l600_32_1 = {23'd0, _zz__zz_when_Fp16Ops_l600_32_2};
  assign _zz__zz_when_Fp16Ops_l603_10_1 = ($signed(_zz__zz_when_Fp16Ops_l603_10_2) + $signed(_zz__zz_when_Fp16Ops_l603_10_10));
  assign _zz__zz_when_Fp16Ops_l603_10_2 = ($signed(_zz__zz_when_Fp16Ops_l603_10_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l603_10_3 = ($signed(_zz__zz_when_Fp16Ops_l603_10_4) + $signed(_zz__zz_when_Fp16Ops_l603_10_7));
  assign _zz__zz_when_Fp16Ops_l603_10_4 = _zz__zz_when_Fp16Ops_l603_10_5;
  assign _zz__zz_when_Fp16Ops_l603_10_6 = _zz_when_Fp16Ops_l565_100[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_10_5 = {2'd0, _zz__zz_when_Fp16Ops_l603_10_6};
  assign _zz__zz_when_Fp16Ops_l603_10_7 = _zz__zz_when_Fp16Ops_l603_10_8;
  assign _zz__zz_when_Fp16Ops_l603_10_9 = _zz_when_Fp16Ops_l565_105[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_10_8 = {2'd0, _zz__zz_when_Fp16Ops_l603_10_9};
  assign _zz__zz_when_Fp16Ops_l603_10_10 = _zz__zz_when_Fp16Ops_l603_10_11;
  assign _zz__zz_when_Fp16Ops_l603_10_12 = when_Fp16Ops_l587_10;
  assign _zz__zz_when_Fp16Ops_l603_10_11 = {9'd0, _zz__zz_when_Fp16Ops_l603_10_12};
  assign _zz__zz_when_Fp16Ops_l603_10_13 = _zz__zz_when_Fp16Ops_l603_10_14;
  assign _zz__zz_when_Fp16Ops_l603_10_15 = when_Fp16Ops_l600_10;
  assign _zz__zz_when_Fp16Ops_l603_10_14 = {9'd0, _zz__zz_when_Fp16Ops_l603_10_15};
  assign _zz__zz_when_Fp16Ops_l515_30 = _zz_when_Fp16Ops_l603_10[7 : 0];
  assign _zz__zz_when_Fp16Ops_l492_10 = _zz__zz_when_Fp16Ops_l492_10_1;
  assign _zz__zz_when_Fp16Ops_l492_10_2 = _zz_when_Fp16Ops_l515_30[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_10_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_10_2};
  assign _zz__zz_when_Fp16Ops_l518_50_1 = _zz__zz_when_Fp16Ops_l518_50_2;
  assign _zz__zz_when_Fp16Ops_l518_50 = _zz__zz_when_Fp16Ops_l518_50_1[4:0];
  assign _zz__zz_when_Fp16Ops_l518_50_2 = ($signed(6'h0e) - $signed(_zz__zz_when_Fp16Ops_l518_50_3));
  assign _zz__zz_when_Fp16Ops_l518_50_3 = _zz_when_Fp16Ops_l492_10[5:0];
  assign _zz__zz_when_Fp16Ops_l518_55 = (_zz__zz_when_Fp16Ops_l518_55_1 - 33'h000000001);
  assign _zz__zz_when_Fp16Ops_l518_55_1 = (33'h000000001 <<< _zz_when_Fp16Ops_l518_50);
  assign _zz__zz_when_Fp16Ops_l518_57 = {1'd0, _zz_when_Fp16Ops_l518_52};
  assign _zz__zz_when_Fp16Ops_l518_57_2 = (_zz_when_Fp16Ops_l518_53 && ((_zz_when_Fp16Ops_l518_54 || _zz_when_Fp16Ops_l518_55) || _zz_when_Fp16Ops_l518_52[0]));
  assign _zz__zz_when_Fp16Ops_l518_57_1 = {10'd0, _zz__zz_when_Fp16Ops_l518_57_2};
  assign _zz__zz_when_Fp16Ops_l518_59 = _zz__zz_when_Fp16Ops_l518_59_1;
  assign _zz__zz_when_Fp16Ops_l518_59_2 = _zz_when_Fp16Ops_l518_58;
  assign _zz__zz_when_Fp16Ops_l518_59_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_59_2};
  assign _zz__zz_when_Fp16Ops_l230_57 = _zz_when_Fp16Ops_l518_59[4 : 0];
  assign _zz__zz_when_Fp16Ops_l325_13 = (4'b0100 + _zz__zz_when_Fp16Ops_l325_13_1);
  assign _zz__zz_when_Fp16Ops_l325_13_1 = {1'd0, _zz_when_Fp16Ops_l325_12};
  assign _zz__zz_when_Fp16Ops_l325_13_2 = {1'd0, _zz_when_Fp16Ops_l325_12};
  assign _zz__zz_when_Fp16Ops_l325_14 = ((_zz_when_Fp16Ops_l90_260 ? _zz__zz_when_Fp16Ops_l325_14_1 : _zz__zz_when_Fp16Ops_l325_14_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l325_14_1 = (5'h08 + _zz__zz_when_Fp16Ops_l325_14_2);
  assign _zz__zz_when_Fp16Ops_l325_14_2 = {1'd0, _zz_when_Fp16Ops_l325_13};
  assign _zz__zz_when_Fp16Ops_l325_14_3 = {1'd0, _zz_when_Fp16Ops_l325_13};
  assign _zz__zz_when_Fp16Ops_l325_10 = (8'h71 - _zz__zz_when_Fp16Ops_l325_10_1);
  assign _zz__zz_when_Fp16Ops_l325_10_1 = {3'd0, _zz_when_Fp16Ops_l325_14};
  assign _zz__zz_when_Fp16Ops_l325_10_2 = (_zz__zz_when_Fp16Ops_l325_10_3 <<< _zz_when_Fp16Ops_l325_14);
  assign _zz__zz_when_Fp16Ops_l325_10_3 = {1'd0, _zz_when_Fp16Ops_l231_24};
  assign _zz__zz_when_Fp16Ops_l325_10_4 = (_zz__zz_when_Fp16Ops_l325_10_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l325_10_5 = {3'd0, _zz_when_Fp16Ops_l230_60};
  assign _zz__zz_when_Fp16Ops_l368_9 = _zz_when_Fp16Ops_l350_23[4:0];
  assign _zz__zz_accum_fp_2_2 = (_zz__zz_accum_fp_2_2_1 - 28'h0000001);
  assign _zz__zz_accum_fp_2_2_1 = (28'h0000001 <<< _zz__zz_accum_fp_2_2_2);
  assign _zz__zz_accum_fp_2_2_2 = _zz_when_Fp16Ops_l350_23[4:0];
  assign _zz__zz_when_Fp16Ops_l368_10_1 = _zz_accum_fp_2_2;
  assign _zz__zz_when_Fp16Ops_l368_10 = {26'd0, _zz__zz_when_Fp16Ops_l368_10_1};
  assign _zz__zz_when_Fp16Ops_l368_11 = {1'd0, _zz_when_Fp16Ops_l368_8};
  assign _zz__zz_when_Fp16Ops_l368_11_1 = {1'd0, _zz_when_Fp16Ops_l368_10};
  assign _zz__zz_when_Fp16Ops_l368_11_2 = {1'd0, _zz_when_Fp16Ops_l368_8};
  assign _zz__zz_when_Fp16Ops_l368_11_3 = {1'd0, _zz_when_Fp16Ops_l368_10};
  assign _zz__zz_when_Fp16Ops_l377_27 = (4'b0100 + _zz__zz_when_Fp16Ops_l377_27_1);
  assign _zz__zz_when_Fp16Ops_l377_27_1 = {1'd0, _zz_when_Fp16Ops_l377_26};
  assign _zz__zz_when_Fp16Ops_l377_27_2 = {1'd0, _zz_when_Fp16Ops_l377_26};
  assign _zz__zz_when_Fp16Ops_l377_28 = (5'h08 + _zz__zz_when_Fp16Ops_l377_28_1);
  assign _zz__zz_when_Fp16Ops_l377_28_1 = {1'd0, _zz_when_Fp16Ops_l377_27};
  assign _zz__zz_when_Fp16Ops_l377_28_2 = {1'd0, _zz_when_Fp16Ops_l377_27};
  assign _zz__zz_when_Fp16Ops_l377_31 = (4'b0100 + _zz__zz_when_Fp16Ops_l377_31_1);
  assign _zz__zz_when_Fp16Ops_l377_31_1 = {1'd0, _zz_when_Fp16Ops_l377_30};
  assign _zz__zz_when_Fp16Ops_l377_31_2 = {1'd0, _zz_when_Fp16Ops_l377_30};
  assign _zz__zz_when_Fp16Ops_l377_32 = (6'h20 + _zz__zz_when_Fp16Ops_l377_32_1);
  assign _zz__zz_when_Fp16Ops_l377_32_2 = (_zz_when_Fp16Ops_l377_29 ? _zz__zz_when_Fp16Ops_l377_32_3 : _zz__zz_when_Fp16Ops_l377_32_5);
  assign _zz__zz_when_Fp16Ops_l377_32_1 = {1'd0, _zz__zz_when_Fp16Ops_l377_32_2};
  assign _zz__zz_when_Fp16Ops_l377_32_3 = (5'h08 + _zz__zz_when_Fp16Ops_l377_32_4);
  assign _zz__zz_when_Fp16Ops_l377_32_4 = {1'd0, _zz_when_Fp16Ops_l377_31};
  assign _zz__zz_when_Fp16Ops_l377_32_5 = {1'd0, _zz_when_Fp16Ops_l377_31};
  assign _zz__zz_when_Fp16Ops_l377_32_6 = (6'h10 + _zz__zz_when_Fp16Ops_l377_32_7);
  assign _zz__zz_when_Fp16Ops_l377_32_7 = {1'd0, _zz_when_Fp16Ops_l377_28};
  assign _zz__zz_when_Fp16Ops_l377_32_8 = {1'd0, _zz_when_Fp16Ops_l377_28};
  assign _zz__zz_when_Fp16Ops_l406_11 = (_zz_when_Fp16Ops_l377_32 - 6'h1a);
  assign _zz__zz_accum_fp_2_4 = (_zz__zz_accum_fp_2_4_1 - 29'h00000001);
  assign _zz__zz_accum_fp_2_4_1 = (29'h00000001 <<< _zz_when_Fp16Ops_l406_11);
  assign _zz__zz_when_Fp16Ops_l406_10 = _zz__zz_when_Fp16Ops_l406_10_1;
  assign _zz__zz_when_Fp16Ops_l406_10_1 = {2'd0, _zz_when_Fp16Ops_l350_22};
  assign _zz__zz_when_Fp16Ops_l406_10_2 = _zz__zz_when_Fp16Ops_l406_10_3;
  assign _zz__zz_when_Fp16Ops_l406_10_3 = {5'd0, _zz_when_Fp16Ops_l406_11};
  assign _zz__zz_when_Fp16Ops_l406_12 = (6'h1a - _zz_when_Fp16Ops_l377_32);
  assign _zz__zz_when_Fp16Ops_l406_10_4 = _zz__zz_when_Fp16Ops_l406_10_5;
  assign _zz__zz_when_Fp16Ops_l406_10_5 = {2'd0, _zz_when_Fp16Ops_l350_22};
  assign _zz__zz_when_Fp16Ops_l406_10_6 = _zz__zz_when_Fp16Ops_l406_10_7;
  assign _zz__zz_when_Fp16Ops_l406_10_7 = {5'd0, _zz_when_Fp16Ops_l406_12};
  assign _zz__zz_when_Fp16Ops_l406_10_8 = {2'd0, _zz_when_Fp16Ops_l350_22};
  assign _zz__zz_accum_fp_2_6 = {1'd0, _zz_accum_fp_2_5};
  assign _zz__zz_accum_fp_2_6_2 = (_zz_accum_fp_2_3[2] && ((_zz_accum_fp_2_3[1] || ((_zz_accum_fp_2_3[0] || _zz_accum_fp_2_2) || _zz_accum_fp_2_4)) || _zz_accum_fp_2_5[0]));
  assign _zz__zz_accum_fp_2_6_1 = {23'd0, _zz__zz_accum_fp_2_6_2};
  assign _zz__zz_when_Fp16Ops_l406_14 = _zz__zz_when_Fp16Ops_l406_14_1;
  assign _zz__zz_when_Fp16Ops_l406_14_2 = _zz_when_Fp16Ops_l406_13;
  assign _zz__zz_when_Fp16Ops_l406_14_1 = {9'd0, _zz__zz_when_Fp16Ops_l406_14_2};
  assign _zz__zz_accum_fp_2 = _zz_when_Fp16Ops_l406_14[7 : 0];
  assign _zz__zz_accum_fp_2_8 = _zz__zz_accum_fp_2_8_1;
  assign _zz__zz_accum_fp_2_8_1 = ($signed(10'h001) - $signed(_zz_when_Fp16Ops_l406_14));
  assign _zz__zz_accum_fp_2_9 = _zz_accum_fp_2_8[4:0];
  assign _zz__zz_accum_fp_2_13 = {1'd0, _zz_accum_fp_2_12};
  assign _zz__zz_accum_fp_2_13_2 = (_zz_accum_fp_2_11[1] && ((_zz_accum_fp_2_11[0] || (((|(_zz_accum_fp_2_10 & _zz__zz_accum_fp_2_13_3[25 : 0])) || (_zz_accum_fp_2_2 || _zz_accum_fp_2_4)) || ((8'h1a < _zz_accum_fp_2_8) && (|_zz_accum_fp_2_10)))) || _zz_accum_fp_2_12[0]));
  assign _zz__zz_accum_fp_2_13_1 = {23'd0, _zz__zz_accum_fp_2_13_2};
  assign _zz__zz_accum_fp_2_13_3 = (_zz__zz_accum_fp_2_13_4 - 27'h0000001);
  assign _zz__zz_accum_fp_2_13_4 = (27'h0000001 <<< _zz_accum_fp_2_9);
  assign _zz_accum_int_2_1 = ($signed(_zz_accum_int_2_2) * $signed(_zz_accum_int_2_6));
  assign _zz_accum_int_2 = _zz_accum_int_2_1[31:0];
  assign _zz_accum_int_2_3 = (activeBuf ? _zz_accum_int_2_4 : _zz_accum_int_2_5);
  assign _zz_accum_int_2_2 = {{24{_zz_accum_int_2_3[7]}}, _zz_accum_int_2_3};
  assign _zz_accum_int_2_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l565_113 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_113_1);
  assign _zz__zz_when_Fp16Ops_l565_113_1 = {1'd0, _zz_when_Fp16Ops_l565_112};
  assign _zz__zz_when_Fp16Ops_l565_113_2 = {1'd0, _zz_when_Fp16Ops_l565_112};
  assign _zz__zz_when_Fp16Ops_l565_114 = ((_zz_when_Fp16Ops_l90_280 ? _zz__zz_when_Fp16Ops_l565_114_1 : _zz__zz_when_Fp16Ops_l565_114_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_114_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_114_2);
  assign _zz__zz_when_Fp16Ops_l565_114_2 = {1'd0, _zz_when_Fp16Ops_l565_113};
  assign _zz__zz_when_Fp16Ops_l565_114_3 = {1'd0, _zz_when_Fp16Ops_l565_113};
  assign _zz__zz_when_Fp16Ops_l565_110 = (8'h71 - _zz__zz_when_Fp16Ops_l565_110_1);
  assign _zz__zz_when_Fp16Ops_l565_110_1 = {3'd0, _zz_when_Fp16Ops_l565_114};
  assign _zz__zz_when_Fp16Ops_l565_110_2 = (_zz__zz_when_Fp16Ops_l565_110_3 <<< _zz_when_Fp16Ops_l565_114);
  assign _zz__zz_when_Fp16Ops_l565_110_3 = {1'd0, _zz_when_Fp16Ops_l231_25};
  assign _zz__zz_when_Fp16Ops_l565_110_4 = (_zz__zz_when_Fp16Ops_l565_110_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_110_5 = {3'd0, _zz_when_Fp16Ops_l230_62};
  assign _zz__zz_when_Fp16Ops_l565_118 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_118_1);
  assign _zz__zz_when_Fp16Ops_l565_118_1 = {1'd0, _zz_when_Fp16Ops_l565_117};
  assign _zz__zz_when_Fp16Ops_l565_118_2 = {1'd0, _zz_when_Fp16Ops_l565_117};
  assign _zz__zz_when_Fp16Ops_l565_119 = ((_zz_when_Fp16Ops_l90_287 ? _zz__zz_when_Fp16Ops_l565_119_1 : _zz__zz_when_Fp16Ops_l565_119_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_119_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_119_2);
  assign _zz__zz_when_Fp16Ops_l565_119_2 = {1'd0, _zz_when_Fp16Ops_l565_118};
  assign _zz__zz_when_Fp16Ops_l565_119_3 = {1'd0, _zz_when_Fp16Ops_l565_118};
  assign _zz__zz_when_Fp16Ops_l565_115 = (8'h71 - _zz__zz_when_Fp16Ops_l565_115_1);
  assign _zz__zz_when_Fp16Ops_l565_115_1 = {3'd0, _zz_when_Fp16Ops_l565_119};
  assign _zz__zz_when_Fp16Ops_l565_115_2 = (_zz__zz_when_Fp16Ops_l565_115_3 <<< _zz_when_Fp16Ops_l565_119);
  assign _zz__zz_when_Fp16Ops_l565_115_3 = {1'd0, _zz_when_Fp16Ops_l231_26};
  assign _zz__zz_when_Fp16Ops_l565_115_4 = (_zz__zz_when_Fp16Ops_l565_115_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_115_5 = {3'd0, _zz_when_Fp16Ops_l230_63};
  assign _zz__zz_when_Fp16Ops_l600_35 = {1'd0, _zz_when_Fp16Ops_l600_33};
  assign _zz__zz_when_Fp16Ops_l600_35_2 = _zz_when_Fp16Ops_l600_34;
  assign _zz__zz_when_Fp16Ops_l600_35_1 = {23'd0, _zz__zz_when_Fp16Ops_l600_35_2};
  assign _zz__zz_when_Fp16Ops_l603_11_1 = ($signed(_zz__zz_when_Fp16Ops_l603_11_2) + $signed(_zz__zz_when_Fp16Ops_l603_11_10));
  assign _zz__zz_when_Fp16Ops_l603_11_2 = ($signed(_zz__zz_when_Fp16Ops_l603_11_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l603_11_3 = ($signed(_zz__zz_when_Fp16Ops_l603_11_4) + $signed(_zz__zz_when_Fp16Ops_l603_11_7));
  assign _zz__zz_when_Fp16Ops_l603_11_4 = _zz__zz_when_Fp16Ops_l603_11_5;
  assign _zz__zz_when_Fp16Ops_l603_11_6 = _zz_when_Fp16Ops_l565_110[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_11_5 = {2'd0, _zz__zz_when_Fp16Ops_l603_11_6};
  assign _zz__zz_when_Fp16Ops_l603_11_7 = _zz__zz_when_Fp16Ops_l603_11_8;
  assign _zz__zz_when_Fp16Ops_l603_11_9 = _zz_when_Fp16Ops_l565_115[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_11_8 = {2'd0, _zz__zz_when_Fp16Ops_l603_11_9};
  assign _zz__zz_when_Fp16Ops_l603_11_10 = _zz__zz_when_Fp16Ops_l603_11_11;
  assign _zz__zz_when_Fp16Ops_l603_11_12 = when_Fp16Ops_l587_11;
  assign _zz__zz_when_Fp16Ops_l603_11_11 = {9'd0, _zz__zz_when_Fp16Ops_l603_11_12};
  assign _zz__zz_when_Fp16Ops_l603_11_13 = _zz__zz_when_Fp16Ops_l603_11_14;
  assign _zz__zz_when_Fp16Ops_l603_11_15 = when_Fp16Ops_l600_11;
  assign _zz__zz_when_Fp16Ops_l603_11_14 = {9'd0, _zz__zz_when_Fp16Ops_l603_11_15};
  assign _zz__zz_when_Fp16Ops_l515_33 = _zz_when_Fp16Ops_l603_11[7 : 0];
  assign _zz__zz_when_Fp16Ops_l492_11 = _zz__zz_when_Fp16Ops_l492_11_1;
  assign _zz__zz_when_Fp16Ops_l492_11_2 = _zz_when_Fp16Ops_l515_33[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_11_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_11_2};
  assign _zz__zz_when_Fp16Ops_l518_62_1 = _zz__zz_when_Fp16Ops_l518_62_2;
  assign _zz__zz_when_Fp16Ops_l518_62 = _zz__zz_when_Fp16Ops_l518_62_1[4:0];
  assign _zz__zz_when_Fp16Ops_l518_62_2 = ($signed(6'h0e) - $signed(_zz__zz_when_Fp16Ops_l518_62_3));
  assign _zz__zz_when_Fp16Ops_l518_62_3 = _zz_when_Fp16Ops_l492_11[5:0];
  assign _zz__zz_when_Fp16Ops_l518_67 = (_zz__zz_when_Fp16Ops_l518_67_1 - 33'h000000001);
  assign _zz__zz_when_Fp16Ops_l518_67_1 = (33'h000000001 <<< _zz_when_Fp16Ops_l518_62);
  assign _zz__zz_when_Fp16Ops_l518_69 = {1'd0, _zz_when_Fp16Ops_l518_64};
  assign _zz__zz_when_Fp16Ops_l518_69_2 = (_zz_when_Fp16Ops_l518_65 && ((_zz_when_Fp16Ops_l518_66 || _zz_when_Fp16Ops_l518_67) || _zz_when_Fp16Ops_l518_64[0]));
  assign _zz__zz_when_Fp16Ops_l518_69_1 = {10'd0, _zz__zz_when_Fp16Ops_l518_69_2};
  assign _zz__zz_when_Fp16Ops_l518_71 = _zz__zz_when_Fp16Ops_l518_71_1;
  assign _zz__zz_when_Fp16Ops_l518_71_2 = _zz_when_Fp16Ops_l518_70;
  assign _zz__zz_when_Fp16Ops_l518_71_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_71_2};
  assign _zz__zz_when_Fp16Ops_l230_64 = _zz_when_Fp16Ops_l518_71[4 : 0];
  assign _zz__zz_when_Fp16Ops_l325_18 = (4'b0100 + _zz__zz_when_Fp16Ops_l325_18_1);
  assign _zz__zz_when_Fp16Ops_l325_18_1 = {1'd0, _zz_when_Fp16Ops_l325_17};
  assign _zz__zz_when_Fp16Ops_l325_18_2 = {1'd0, _zz_when_Fp16Ops_l325_17};
  assign _zz__zz_when_Fp16Ops_l325_19 = ((_zz_when_Fp16Ops_l90_294 ? _zz__zz_when_Fp16Ops_l325_19_1 : _zz__zz_when_Fp16Ops_l325_19_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l325_19_1 = (5'h08 + _zz__zz_when_Fp16Ops_l325_19_2);
  assign _zz__zz_when_Fp16Ops_l325_19_2 = {1'd0, _zz_when_Fp16Ops_l325_18};
  assign _zz__zz_when_Fp16Ops_l325_19_3 = {1'd0, _zz_when_Fp16Ops_l325_18};
  assign _zz__zz_when_Fp16Ops_l325_15 = (8'h71 - _zz__zz_when_Fp16Ops_l325_15_1);
  assign _zz__zz_when_Fp16Ops_l325_15_1 = {3'd0, _zz_when_Fp16Ops_l325_19};
  assign _zz__zz_when_Fp16Ops_l325_15_2 = (_zz__zz_when_Fp16Ops_l325_15_3 <<< _zz_when_Fp16Ops_l325_19);
  assign _zz__zz_when_Fp16Ops_l325_15_3 = {1'd0, _zz_when_Fp16Ops_l231_27};
  assign _zz__zz_when_Fp16Ops_l325_15_4 = (_zz__zz_when_Fp16Ops_l325_15_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l325_15_5 = {3'd0, _zz_when_Fp16Ops_l230_67};
  assign _zz__zz_when_Fp16Ops_l368_13 = _zz_when_Fp16Ops_l350_31[4:0];
  assign _zz__zz_accum_fp_3_2 = (_zz__zz_accum_fp_3_2_1 - 28'h0000001);
  assign _zz__zz_accum_fp_3_2_1 = (28'h0000001 <<< _zz__zz_accum_fp_3_2_2);
  assign _zz__zz_accum_fp_3_2_2 = _zz_when_Fp16Ops_l350_31[4:0];
  assign _zz__zz_when_Fp16Ops_l368_14_1 = _zz_accum_fp_3_2;
  assign _zz__zz_when_Fp16Ops_l368_14 = {26'd0, _zz__zz_when_Fp16Ops_l368_14_1};
  assign _zz__zz_when_Fp16Ops_l368_15 = {1'd0, _zz_when_Fp16Ops_l368_12};
  assign _zz__zz_when_Fp16Ops_l368_15_1 = {1'd0, _zz_when_Fp16Ops_l368_14};
  assign _zz__zz_when_Fp16Ops_l368_15_2 = {1'd0, _zz_when_Fp16Ops_l368_12};
  assign _zz__zz_when_Fp16Ops_l368_15_3 = {1'd0, _zz_when_Fp16Ops_l368_14};
  assign _zz__zz_when_Fp16Ops_l377_38 = (4'b0100 + _zz__zz_when_Fp16Ops_l377_38_1);
  assign _zz__zz_when_Fp16Ops_l377_38_1 = {1'd0, _zz_when_Fp16Ops_l377_37};
  assign _zz__zz_when_Fp16Ops_l377_38_2 = {1'd0, _zz_when_Fp16Ops_l377_37};
  assign _zz__zz_when_Fp16Ops_l377_39 = (5'h08 + _zz__zz_when_Fp16Ops_l377_39_1);
  assign _zz__zz_when_Fp16Ops_l377_39_1 = {1'd0, _zz_when_Fp16Ops_l377_38};
  assign _zz__zz_when_Fp16Ops_l377_39_2 = {1'd0, _zz_when_Fp16Ops_l377_38};
  assign _zz__zz_when_Fp16Ops_l377_42 = (4'b0100 + _zz__zz_when_Fp16Ops_l377_42_1);
  assign _zz__zz_when_Fp16Ops_l377_42_1 = {1'd0, _zz_when_Fp16Ops_l377_41};
  assign _zz__zz_when_Fp16Ops_l377_42_2 = {1'd0, _zz_when_Fp16Ops_l377_41};
  assign _zz__zz_when_Fp16Ops_l377_43 = (6'h20 + _zz__zz_when_Fp16Ops_l377_43_1);
  assign _zz__zz_when_Fp16Ops_l377_43_2 = (_zz_when_Fp16Ops_l377_40 ? _zz__zz_when_Fp16Ops_l377_43_3 : _zz__zz_when_Fp16Ops_l377_43_5);
  assign _zz__zz_when_Fp16Ops_l377_43_1 = {1'd0, _zz__zz_when_Fp16Ops_l377_43_2};
  assign _zz__zz_when_Fp16Ops_l377_43_3 = (5'h08 + _zz__zz_when_Fp16Ops_l377_43_4);
  assign _zz__zz_when_Fp16Ops_l377_43_4 = {1'd0, _zz_when_Fp16Ops_l377_42};
  assign _zz__zz_when_Fp16Ops_l377_43_5 = {1'd0, _zz_when_Fp16Ops_l377_42};
  assign _zz__zz_when_Fp16Ops_l377_43_6 = (6'h10 + _zz__zz_when_Fp16Ops_l377_43_7);
  assign _zz__zz_when_Fp16Ops_l377_43_7 = {1'd0, _zz_when_Fp16Ops_l377_39};
  assign _zz__zz_when_Fp16Ops_l377_43_8 = {1'd0, _zz_when_Fp16Ops_l377_39};
  assign _zz__zz_when_Fp16Ops_l406_16 = (_zz_when_Fp16Ops_l377_43 - 6'h1a);
  assign _zz__zz_accum_fp_3_4 = (_zz__zz_accum_fp_3_4_1 - 29'h00000001);
  assign _zz__zz_accum_fp_3_4_1 = (29'h00000001 <<< _zz_when_Fp16Ops_l406_16);
  assign _zz__zz_when_Fp16Ops_l406_15 = _zz__zz_when_Fp16Ops_l406_15_1;
  assign _zz__zz_when_Fp16Ops_l406_15_1 = {2'd0, _zz_when_Fp16Ops_l350_30};
  assign _zz__zz_when_Fp16Ops_l406_15_2 = _zz__zz_when_Fp16Ops_l406_15_3;
  assign _zz__zz_when_Fp16Ops_l406_15_3 = {5'd0, _zz_when_Fp16Ops_l406_16};
  assign _zz__zz_when_Fp16Ops_l406_17 = (6'h1a - _zz_when_Fp16Ops_l377_43);
  assign _zz__zz_when_Fp16Ops_l406_15_4 = _zz__zz_when_Fp16Ops_l406_15_5;
  assign _zz__zz_when_Fp16Ops_l406_15_5 = {2'd0, _zz_when_Fp16Ops_l350_30};
  assign _zz__zz_when_Fp16Ops_l406_15_6 = _zz__zz_when_Fp16Ops_l406_15_7;
  assign _zz__zz_when_Fp16Ops_l406_15_7 = {5'd0, _zz_when_Fp16Ops_l406_17};
  assign _zz__zz_when_Fp16Ops_l406_15_8 = {2'd0, _zz_when_Fp16Ops_l350_30};
  assign _zz__zz_accum_fp_3_6 = {1'd0, _zz_accum_fp_3_5};
  assign _zz__zz_accum_fp_3_6_2 = (_zz_accum_fp_3_3[2] && ((_zz_accum_fp_3_3[1] || ((_zz_accum_fp_3_3[0] || _zz_accum_fp_3_2) || _zz_accum_fp_3_4)) || _zz_accum_fp_3_5[0]));
  assign _zz__zz_accum_fp_3_6_1 = {23'd0, _zz__zz_accum_fp_3_6_2};
  assign _zz__zz_when_Fp16Ops_l406_19 = _zz__zz_when_Fp16Ops_l406_19_1;
  assign _zz__zz_when_Fp16Ops_l406_19_2 = _zz_when_Fp16Ops_l406_18;
  assign _zz__zz_when_Fp16Ops_l406_19_1 = {9'd0, _zz__zz_when_Fp16Ops_l406_19_2};
  assign _zz__zz_accum_fp_3 = _zz_when_Fp16Ops_l406_19[7 : 0];
  assign _zz__zz_accum_fp_3_8 = _zz__zz_accum_fp_3_8_1;
  assign _zz__zz_accum_fp_3_8_1 = ($signed(10'h001) - $signed(_zz_when_Fp16Ops_l406_19));
  assign _zz__zz_accum_fp_3_9 = _zz_accum_fp_3_8[4:0];
  assign _zz__zz_accum_fp_3_13 = {1'd0, _zz_accum_fp_3_12};
  assign _zz__zz_accum_fp_3_13_2 = (_zz_accum_fp_3_11[1] && ((_zz_accum_fp_3_11[0] || (((|(_zz_accum_fp_3_10 & _zz__zz_accum_fp_3_13_3[25 : 0])) || (_zz_accum_fp_3_2 || _zz_accum_fp_3_4)) || ((8'h1a < _zz_accum_fp_3_8) && (|_zz_accum_fp_3_10)))) || _zz_accum_fp_3_12[0]));
  assign _zz__zz_accum_fp_3_13_1 = {23'd0, _zz__zz_accum_fp_3_13_2};
  assign _zz__zz_accum_fp_3_13_3 = (_zz__zz_accum_fp_3_13_4 - 27'h0000001);
  assign _zz__zz_accum_fp_3_13_4 = (27'h0000001 <<< _zz_accum_fp_3_9);
  assign _zz_accum_int_3_1 = ($signed(_zz_accum_int_3_2) * $signed(_zz_accum_int_3_6));
  assign _zz_accum_int_3 = _zz_accum_int_3_1[31:0];
  assign _zz_accum_int_3_3 = (activeBuf ? _zz_accum_int_3_4 : _zz_accum_int_3_5);
  assign _zz_accum_int_3_2 = {{24{_zz_accum_int_3_3[7]}}, _zz_accum_int_3_3};
  assign _zz_accum_int_3_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l565_123 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_123_1);
  assign _zz__zz_when_Fp16Ops_l565_123_1 = {1'd0, _zz_when_Fp16Ops_l565_122};
  assign _zz__zz_when_Fp16Ops_l565_123_2 = {1'd0, _zz_when_Fp16Ops_l565_122};
  assign _zz__zz_when_Fp16Ops_l565_124 = ((_zz_when_Fp16Ops_l90_314 ? _zz__zz_when_Fp16Ops_l565_124_1 : _zz__zz_when_Fp16Ops_l565_124_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_124_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_124_2);
  assign _zz__zz_when_Fp16Ops_l565_124_2 = {1'd0, _zz_when_Fp16Ops_l565_123};
  assign _zz__zz_when_Fp16Ops_l565_124_3 = {1'd0, _zz_when_Fp16Ops_l565_123};
  assign _zz__zz_when_Fp16Ops_l565_120 = (8'h71 - _zz__zz_when_Fp16Ops_l565_120_1);
  assign _zz__zz_when_Fp16Ops_l565_120_1 = {3'd0, _zz_when_Fp16Ops_l565_124};
  assign _zz__zz_when_Fp16Ops_l565_120_2 = (_zz__zz_when_Fp16Ops_l565_120_3 <<< _zz_when_Fp16Ops_l565_124);
  assign _zz__zz_when_Fp16Ops_l565_120_3 = {1'd0, _zz_when_Fp16Ops_l231_28};
  assign _zz__zz_when_Fp16Ops_l565_120_4 = (_zz__zz_when_Fp16Ops_l565_120_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_120_5 = {3'd0, _zz_when_Fp16Ops_l230_69};
  assign _zz__zz_when_Fp16Ops_l565_128 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_128_1);
  assign _zz__zz_when_Fp16Ops_l565_128_1 = {1'd0, _zz_when_Fp16Ops_l565_127};
  assign _zz__zz_when_Fp16Ops_l565_128_2 = {1'd0, _zz_when_Fp16Ops_l565_127};
  assign _zz__zz_when_Fp16Ops_l565_129 = ((_zz_when_Fp16Ops_l90_321 ? _zz__zz_when_Fp16Ops_l565_129_1 : _zz__zz_when_Fp16Ops_l565_129_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_129_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_129_2);
  assign _zz__zz_when_Fp16Ops_l565_129_2 = {1'd0, _zz_when_Fp16Ops_l565_128};
  assign _zz__zz_when_Fp16Ops_l565_129_3 = {1'd0, _zz_when_Fp16Ops_l565_128};
  assign _zz__zz_when_Fp16Ops_l565_125 = (8'h71 - _zz__zz_when_Fp16Ops_l565_125_1);
  assign _zz__zz_when_Fp16Ops_l565_125_1 = {3'd0, _zz_when_Fp16Ops_l565_129};
  assign _zz__zz_when_Fp16Ops_l565_125_2 = (_zz__zz_when_Fp16Ops_l565_125_3 <<< _zz_when_Fp16Ops_l565_129);
  assign _zz__zz_when_Fp16Ops_l565_125_3 = {1'd0, _zz_when_Fp16Ops_l231_29};
  assign _zz__zz_when_Fp16Ops_l565_125_4 = (_zz__zz_when_Fp16Ops_l565_125_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_125_5 = {3'd0, _zz_when_Fp16Ops_l230_70};
  assign _zz__zz_when_Fp16Ops_l600_38 = {1'd0, _zz_when_Fp16Ops_l600_36};
  assign _zz__zz_when_Fp16Ops_l600_38_2 = _zz_when_Fp16Ops_l600_37;
  assign _zz__zz_when_Fp16Ops_l600_38_1 = {23'd0, _zz__zz_when_Fp16Ops_l600_38_2};
  assign _zz__zz_when_Fp16Ops_l603_12_1 = ($signed(_zz__zz_when_Fp16Ops_l603_12_2) + $signed(_zz__zz_when_Fp16Ops_l603_12_10));
  assign _zz__zz_when_Fp16Ops_l603_12_2 = ($signed(_zz__zz_when_Fp16Ops_l603_12_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l603_12_3 = ($signed(_zz__zz_when_Fp16Ops_l603_12_4) + $signed(_zz__zz_when_Fp16Ops_l603_12_7));
  assign _zz__zz_when_Fp16Ops_l603_12_4 = _zz__zz_when_Fp16Ops_l603_12_5;
  assign _zz__zz_when_Fp16Ops_l603_12_6 = _zz_when_Fp16Ops_l565_120[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_12_5 = {2'd0, _zz__zz_when_Fp16Ops_l603_12_6};
  assign _zz__zz_when_Fp16Ops_l603_12_7 = _zz__zz_when_Fp16Ops_l603_12_8;
  assign _zz__zz_when_Fp16Ops_l603_12_9 = _zz_when_Fp16Ops_l565_125[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_12_8 = {2'd0, _zz__zz_when_Fp16Ops_l603_12_9};
  assign _zz__zz_when_Fp16Ops_l603_12_10 = _zz__zz_when_Fp16Ops_l603_12_11;
  assign _zz__zz_when_Fp16Ops_l603_12_12 = when_Fp16Ops_l587_12;
  assign _zz__zz_when_Fp16Ops_l603_12_11 = {9'd0, _zz__zz_when_Fp16Ops_l603_12_12};
  assign _zz__zz_when_Fp16Ops_l603_12_13 = _zz__zz_when_Fp16Ops_l603_12_14;
  assign _zz__zz_when_Fp16Ops_l603_12_15 = when_Fp16Ops_l600_12;
  assign _zz__zz_when_Fp16Ops_l603_12_14 = {9'd0, _zz__zz_when_Fp16Ops_l603_12_15};
  assign _zz__zz_when_Fp16Ops_l515_36 = _zz_when_Fp16Ops_l603_12[7 : 0];
  assign _zz__zz_when_Fp16Ops_l492_12 = _zz__zz_when_Fp16Ops_l492_12_1;
  assign _zz__zz_when_Fp16Ops_l492_12_2 = _zz_when_Fp16Ops_l515_36[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_12_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_12_2};
  assign _zz__zz_when_Fp16Ops_l518_74_1 = _zz__zz_when_Fp16Ops_l518_74_2;
  assign _zz__zz_when_Fp16Ops_l518_74 = _zz__zz_when_Fp16Ops_l518_74_1[4:0];
  assign _zz__zz_when_Fp16Ops_l518_74_2 = ($signed(6'h0e) - $signed(_zz__zz_when_Fp16Ops_l518_74_3));
  assign _zz__zz_when_Fp16Ops_l518_74_3 = _zz_when_Fp16Ops_l492_12[5:0];
  assign _zz__zz_when_Fp16Ops_l518_79 = (_zz__zz_when_Fp16Ops_l518_79_1 - 33'h000000001);
  assign _zz__zz_when_Fp16Ops_l518_79_1 = (33'h000000001 <<< _zz_when_Fp16Ops_l518_74);
  assign _zz__zz_when_Fp16Ops_l518_81 = {1'd0, _zz_when_Fp16Ops_l518_76};
  assign _zz__zz_when_Fp16Ops_l518_81_2 = (_zz_when_Fp16Ops_l518_77 && ((_zz_when_Fp16Ops_l518_78 || _zz_when_Fp16Ops_l518_79) || _zz_when_Fp16Ops_l518_76[0]));
  assign _zz__zz_when_Fp16Ops_l518_81_1 = {10'd0, _zz__zz_when_Fp16Ops_l518_81_2};
  assign _zz__zz_when_Fp16Ops_l518_83 = _zz__zz_when_Fp16Ops_l518_83_1;
  assign _zz__zz_when_Fp16Ops_l518_83_2 = _zz_when_Fp16Ops_l518_82;
  assign _zz__zz_when_Fp16Ops_l518_83_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_83_2};
  assign _zz__zz_when_Fp16Ops_l230_71 = _zz_when_Fp16Ops_l518_83[4 : 0];
  assign _zz__zz_when_Fp16Ops_l325_23 = (4'b0100 + _zz__zz_when_Fp16Ops_l325_23_1);
  assign _zz__zz_when_Fp16Ops_l325_23_1 = {1'd0, _zz_when_Fp16Ops_l325_22};
  assign _zz__zz_when_Fp16Ops_l325_23_2 = {1'd0, _zz_when_Fp16Ops_l325_22};
  assign _zz__zz_when_Fp16Ops_l325_24 = ((_zz_when_Fp16Ops_l90_328 ? _zz__zz_when_Fp16Ops_l325_24_1 : _zz__zz_when_Fp16Ops_l325_24_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l325_24_1 = (5'h08 + _zz__zz_when_Fp16Ops_l325_24_2);
  assign _zz__zz_when_Fp16Ops_l325_24_2 = {1'd0, _zz_when_Fp16Ops_l325_23};
  assign _zz__zz_when_Fp16Ops_l325_24_3 = {1'd0, _zz_when_Fp16Ops_l325_23};
  assign _zz__zz_when_Fp16Ops_l325_20 = (8'h71 - _zz__zz_when_Fp16Ops_l325_20_1);
  assign _zz__zz_when_Fp16Ops_l325_20_1 = {3'd0, _zz_when_Fp16Ops_l325_24};
  assign _zz__zz_when_Fp16Ops_l325_20_2 = (_zz__zz_when_Fp16Ops_l325_20_3 <<< _zz_when_Fp16Ops_l325_24);
  assign _zz__zz_when_Fp16Ops_l325_20_3 = {1'd0, _zz_when_Fp16Ops_l231_30};
  assign _zz__zz_when_Fp16Ops_l325_20_4 = (_zz__zz_when_Fp16Ops_l325_20_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l325_20_5 = {3'd0, _zz_when_Fp16Ops_l230_74};
  assign _zz__zz_when_Fp16Ops_l368_17 = _zz_when_Fp16Ops_l350_39[4:0];
  assign _zz__zz_accum_fp_4_2 = (_zz__zz_accum_fp_4_2_1 - 28'h0000001);
  assign _zz__zz_accum_fp_4_2_1 = (28'h0000001 <<< _zz__zz_accum_fp_4_2_2);
  assign _zz__zz_accum_fp_4_2_2 = _zz_when_Fp16Ops_l350_39[4:0];
  assign _zz__zz_when_Fp16Ops_l368_18_1 = _zz_accum_fp_4_2;
  assign _zz__zz_when_Fp16Ops_l368_18 = {26'd0, _zz__zz_when_Fp16Ops_l368_18_1};
  assign _zz__zz_when_Fp16Ops_l368_19 = {1'd0, _zz_when_Fp16Ops_l368_16};
  assign _zz__zz_when_Fp16Ops_l368_19_1 = {1'd0, _zz_when_Fp16Ops_l368_18};
  assign _zz__zz_when_Fp16Ops_l368_19_2 = {1'd0, _zz_when_Fp16Ops_l368_16};
  assign _zz__zz_when_Fp16Ops_l368_19_3 = {1'd0, _zz_when_Fp16Ops_l368_18};
  assign _zz__zz_when_Fp16Ops_l377_49 = (4'b0100 + _zz__zz_when_Fp16Ops_l377_49_1);
  assign _zz__zz_when_Fp16Ops_l377_49_1 = {1'd0, _zz_when_Fp16Ops_l377_48};
  assign _zz__zz_when_Fp16Ops_l377_49_2 = {1'd0, _zz_when_Fp16Ops_l377_48};
  assign _zz__zz_when_Fp16Ops_l377_50 = (5'h08 + _zz__zz_when_Fp16Ops_l377_50_1);
  assign _zz__zz_when_Fp16Ops_l377_50_1 = {1'd0, _zz_when_Fp16Ops_l377_49};
  assign _zz__zz_when_Fp16Ops_l377_50_2 = {1'd0, _zz_when_Fp16Ops_l377_49};
  assign _zz__zz_when_Fp16Ops_l377_53 = (4'b0100 + _zz__zz_when_Fp16Ops_l377_53_1);
  assign _zz__zz_when_Fp16Ops_l377_53_1 = {1'd0, _zz_when_Fp16Ops_l377_52};
  assign _zz__zz_when_Fp16Ops_l377_53_2 = {1'd0, _zz_when_Fp16Ops_l377_52};
  assign _zz__zz_when_Fp16Ops_l377_54 = (6'h20 + _zz__zz_when_Fp16Ops_l377_54_1);
  assign _zz__zz_when_Fp16Ops_l377_54_2 = (_zz_when_Fp16Ops_l377_51 ? _zz__zz_when_Fp16Ops_l377_54_3 : _zz__zz_when_Fp16Ops_l377_54_5);
  assign _zz__zz_when_Fp16Ops_l377_54_1 = {1'd0, _zz__zz_when_Fp16Ops_l377_54_2};
  assign _zz__zz_when_Fp16Ops_l377_54_3 = (5'h08 + _zz__zz_when_Fp16Ops_l377_54_4);
  assign _zz__zz_when_Fp16Ops_l377_54_4 = {1'd0, _zz_when_Fp16Ops_l377_53};
  assign _zz__zz_when_Fp16Ops_l377_54_5 = {1'd0, _zz_when_Fp16Ops_l377_53};
  assign _zz__zz_when_Fp16Ops_l377_54_6 = (6'h10 + _zz__zz_when_Fp16Ops_l377_54_7);
  assign _zz__zz_when_Fp16Ops_l377_54_7 = {1'd0, _zz_when_Fp16Ops_l377_50};
  assign _zz__zz_when_Fp16Ops_l377_54_8 = {1'd0, _zz_when_Fp16Ops_l377_50};
  assign _zz__zz_when_Fp16Ops_l406_21 = (_zz_when_Fp16Ops_l377_54 - 6'h1a);
  assign _zz__zz_accum_fp_4_4 = (_zz__zz_accum_fp_4_4_1 - 29'h00000001);
  assign _zz__zz_accum_fp_4_4_1 = (29'h00000001 <<< _zz_when_Fp16Ops_l406_21);
  assign _zz__zz_when_Fp16Ops_l406_20 = _zz__zz_when_Fp16Ops_l406_20_1;
  assign _zz__zz_when_Fp16Ops_l406_20_1 = {2'd0, _zz_when_Fp16Ops_l350_38};
  assign _zz__zz_when_Fp16Ops_l406_20_2 = _zz__zz_when_Fp16Ops_l406_20_3;
  assign _zz__zz_when_Fp16Ops_l406_20_3 = {5'd0, _zz_when_Fp16Ops_l406_21};
  assign _zz__zz_when_Fp16Ops_l406_22 = (6'h1a - _zz_when_Fp16Ops_l377_54);
  assign _zz__zz_when_Fp16Ops_l406_20_4 = _zz__zz_when_Fp16Ops_l406_20_5;
  assign _zz__zz_when_Fp16Ops_l406_20_5 = {2'd0, _zz_when_Fp16Ops_l350_38};
  assign _zz__zz_when_Fp16Ops_l406_20_6 = _zz__zz_when_Fp16Ops_l406_20_7;
  assign _zz__zz_when_Fp16Ops_l406_20_7 = {5'd0, _zz_when_Fp16Ops_l406_22};
  assign _zz__zz_when_Fp16Ops_l406_20_8 = {2'd0, _zz_when_Fp16Ops_l350_38};
  assign _zz__zz_accum_fp_4_6 = {1'd0, _zz_accum_fp_4_5};
  assign _zz__zz_accum_fp_4_6_2 = (_zz_accum_fp_4_3[2] && ((_zz_accum_fp_4_3[1] || ((_zz_accum_fp_4_3[0] || _zz_accum_fp_4_2) || _zz_accum_fp_4_4)) || _zz_accum_fp_4_5[0]));
  assign _zz__zz_accum_fp_4_6_1 = {23'd0, _zz__zz_accum_fp_4_6_2};
  assign _zz__zz_when_Fp16Ops_l406_24 = _zz__zz_when_Fp16Ops_l406_24_1;
  assign _zz__zz_when_Fp16Ops_l406_24_2 = _zz_when_Fp16Ops_l406_23;
  assign _zz__zz_when_Fp16Ops_l406_24_1 = {9'd0, _zz__zz_when_Fp16Ops_l406_24_2};
  assign _zz__zz_accum_fp_4 = _zz_when_Fp16Ops_l406_24[7 : 0];
  assign _zz__zz_accum_fp_4_8 = _zz__zz_accum_fp_4_8_1;
  assign _zz__zz_accum_fp_4_8_1 = ($signed(10'h001) - $signed(_zz_when_Fp16Ops_l406_24));
  assign _zz__zz_accum_fp_4_9 = _zz_accum_fp_4_8[4:0];
  assign _zz__zz_accum_fp_4_13 = {1'd0, _zz_accum_fp_4_12};
  assign _zz__zz_accum_fp_4_13_2 = (_zz_accum_fp_4_11[1] && ((_zz_accum_fp_4_11[0] || (((|(_zz_accum_fp_4_10 & _zz__zz_accum_fp_4_13_3[25 : 0])) || (_zz_accum_fp_4_2 || _zz_accum_fp_4_4)) || ((8'h1a < _zz_accum_fp_4_8) && (|_zz_accum_fp_4_10)))) || _zz_accum_fp_4_12[0]));
  assign _zz__zz_accum_fp_4_13_1 = {23'd0, _zz__zz_accum_fp_4_13_2};
  assign _zz__zz_accum_fp_4_13_3 = (_zz__zz_accum_fp_4_13_4 - 27'h0000001);
  assign _zz__zz_accum_fp_4_13_4 = (27'h0000001 <<< _zz_accum_fp_4_9);
  assign _zz_accum_int_4_1 = ($signed(_zz_accum_int_4_2) * $signed(_zz_accum_int_4_6));
  assign _zz_accum_int_4 = _zz_accum_int_4_1[31:0];
  assign _zz_accum_int_4_3 = (activeBuf ? _zz_accum_int_4_4 : _zz_accum_int_4_5);
  assign _zz_accum_int_4_2 = {{24{_zz_accum_int_4_3[7]}}, _zz_accum_int_4_3};
  assign _zz_accum_int_4_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l565_133 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_133_1);
  assign _zz__zz_when_Fp16Ops_l565_133_1 = {1'd0, _zz_when_Fp16Ops_l565_132};
  assign _zz__zz_when_Fp16Ops_l565_133_2 = {1'd0, _zz_when_Fp16Ops_l565_132};
  assign _zz__zz_when_Fp16Ops_l565_134 = ((_zz_when_Fp16Ops_l90_348 ? _zz__zz_when_Fp16Ops_l565_134_1 : _zz__zz_when_Fp16Ops_l565_134_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_134_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_134_2);
  assign _zz__zz_when_Fp16Ops_l565_134_2 = {1'd0, _zz_when_Fp16Ops_l565_133};
  assign _zz__zz_when_Fp16Ops_l565_134_3 = {1'd0, _zz_when_Fp16Ops_l565_133};
  assign _zz__zz_when_Fp16Ops_l565_130 = (8'h71 - _zz__zz_when_Fp16Ops_l565_130_1);
  assign _zz__zz_when_Fp16Ops_l565_130_1 = {3'd0, _zz_when_Fp16Ops_l565_134};
  assign _zz__zz_when_Fp16Ops_l565_130_2 = (_zz__zz_when_Fp16Ops_l565_130_3 <<< _zz_when_Fp16Ops_l565_134);
  assign _zz__zz_when_Fp16Ops_l565_130_3 = {1'd0, _zz_when_Fp16Ops_l231_31};
  assign _zz__zz_when_Fp16Ops_l565_130_4 = (_zz__zz_when_Fp16Ops_l565_130_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_130_5 = {3'd0, _zz_when_Fp16Ops_l230_76};
  assign _zz__zz_when_Fp16Ops_l565_138 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_138_1);
  assign _zz__zz_when_Fp16Ops_l565_138_1 = {1'd0, _zz_when_Fp16Ops_l565_137};
  assign _zz__zz_when_Fp16Ops_l565_138_2 = {1'd0, _zz_when_Fp16Ops_l565_137};
  assign _zz__zz_when_Fp16Ops_l565_139 = ((_zz_when_Fp16Ops_l90_355 ? _zz__zz_when_Fp16Ops_l565_139_1 : _zz__zz_when_Fp16Ops_l565_139_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_139_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_139_2);
  assign _zz__zz_when_Fp16Ops_l565_139_2 = {1'd0, _zz_when_Fp16Ops_l565_138};
  assign _zz__zz_when_Fp16Ops_l565_139_3 = {1'd0, _zz_when_Fp16Ops_l565_138};
  assign _zz__zz_when_Fp16Ops_l565_135 = (8'h71 - _zz__zz_when_Fp16Ops_l565_135_1);
  assign _zz__zz_when_Fp16Ops_l565_135_1 = {3'd0, _zz_when_Fp16Ops_l565_139};
  assign _zz__zz_when_Fp16Ops_l565_135_2 = (_zz__zz_when_Fp16Ops_l565_135_3 <<< _zz_when_Fp16Ops_l565_139);
  assign _zz__zz_when_Fp16Ops_l565_135_3 = {1'd0, _zz_when_Fp16Ops_l231_32};
  assign _zz__zz_when_Fp16Ops_l565_135_4 = (_zz__zz_when_Fp16Ops_l565_135_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_135_5 = {3'd0, _zz_when_Fp16Ops_l230_77};
  assign _zz__zz_when_Fp16Ops_l600_41 = {1'd0, _zz_when_Fp16Ops_l600_39};
  assign _zz__zz_when_Fp16Ops_l600_41_2 = _zz_when_Fp16Ops_l600_40;
  assign _zz__zz_when_Fp16Ops_l600_41_1 = {23'd0, _zz__zz_when_Fp16Ops_l600_41_2};
  assign _zz__zz_when_Fp16Ops_l603_13_1 = ($signed(_zz__zz_when_Fp16Ops_l603_13_2) + $signed(_zz__zz_when_Fp16Ops_l603_13_10));
  assign _zz__zz_when_Fp16Ops_l603_13_2 = ($signed(_zz__zz_when_Fp16Ops_l603_13_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l603_13_3 = ($signed(_zz__zz_when_Fp16Ops_l603_13_4) + $signed(_zz__zz_when_Fp16Ops_l603_13_7));
  assign _zz__zz_when_Fp16Ops_l603_13_4 = _zz__zz_when_Fp16Ops_l603_13_5;
  assign _zz__zz_when_Fp16Ops_l603_13_6 = _zz_when_Fp16Ops_l565_130[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_13_5 = {2'd0, _zz__zz_when_Fp16Ops_l603_13_6};
  assign _zz__zz_when_Fp16Ops_l603_13_7 = _zz__zz_when_Fp16Ops_l603_13_8;
  assign _zz__zz_when_Fp16Ops_l603_13_9 = _zz_when_Fp16Ops_l565_135[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_13_8 = {2'd0, _zz__zz_when_Fp16Ops_l603_13_9};
  assign _zz__zz_when_Fp16Ops_l603_13_10 = _zz__zz_when_Fp16Ops_l603_13_11;
  assign _zz__zz_when_Fp16Ops_l603_13_12 = when_Fp16Ops_l587_13;
  assign _zz__zz_when_Fp16Ops_l603_13_11 = {9'd0, _zz__zz_when_Fp16Ops_l603_13_12};
  assign _zz__zz_when_Fp16Ops_l603_13_13 = _zz__zz_when_Fp16Ops_l603_13_14;
  assign _zz__zz_when_Fp16Ops_l603_13_15 = when_Fp16Ops_l600_13;
  assign _zz__zz_when_Fp16Ops_l603_13_14 = {9'd0, _zz__zz_when_Fp16Ops_l603_13_15};
  assign _zz__zz_when_Fp16Ops_l515_39 = _zz_when_Fp16Ops_l603_13[7 : 0];
  assign _zz__zz_when_Fp16Ops_l492_13 = _zz__zz_when_Fp16Ops_l492_13_1;
  assign _zz__zz_when_Fp16Ops_l492_13_2 = _zz_when_Fp16Ops_l515_39[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_13_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_13_2};
  assign _zz__zz_when_Fp16Ops_l518_86_1 = _zz__zz_when_Fp16Ops_l518_86_2;
  assign _zz__zz_when_Fp16Ops_l518_86 = _zz__zz_when_Fp16Ops_l518_86_1[4:0];
  assign _zz__zz_when_Fp16Ops_l518_86_2 = ($signed(6'h0e) - $signed(_zz__zz_when_Fp16Ops_l518_86_3));
  assign _zz__zz_when_Fp16Ops_l518_86_3 = _zz_when_Fp16Ops_l492_13[5:0];
  assign _zz__zz_when_Fp16Ops_l518_91 = (_zz__zz_when_Fp16Ops_l518_91_1 - 33'h000000001);
  assign _zz__zz_when_Fp16Ops_l518_91_1 = (33'h000000001 <<< _zz_when_Fp16Ops_l518_86);
  assign _zz__zz_when_Fp16Ops_l518_93 = {1'd0, _zz_when_Fp16Ops_l518_88};
  assign _zz__zz_when_Fp16Ops_l518_93_2 = (_zz_when_Fp16Ops_l518_89 && ((_zz_when_Fp16Ops_l518_90 || _zz_when_Fp16Ops_l518_91) || _zz_when_Fp16Ops_l518_88[0]));
  assign _zz__zz_when_Fp16Ops_l518_93_1 = {10'd0, _zz__zz_when_Fp16Ops_l518_93_2};
  assign _zz__zz_when_Fp16Ops_l518_95 = _zz__zz_when_Fp16Ops_l518_95_1;
  assign _zz__zz_when_Fp16Ops_l518_95_2 = _zz_when_Fp16Ops_l518_94;
  assign _zz__zz_when_Fp16Ops_l518_95_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_95_2};
  assign _zz__zz_when_Fp16Ops_l230_78 = _zz_when_Fp16Ops_l518_95[4 : 0];
  assign _zz__zz_when_Fp16Ops_l325_28 = (4'b0100 + _zz__zz_when_Fp16Ops_l325_28_1);
  assign _zz__zz_when_Fp16Ops_l325_28_1 = {1'd0, _zz_when_Fp16Ops_l325_27};
  assign _zz__zz_when_Fp16Ops_l325_28_2 = {1'd0, _zz_when_Fp16Ops_l325_27};
  assign _zz__zz_when_Fp16Ops_l325_29 = ((_zz_when_Fp16Ops_l90_362 ? _zz__zz_when_Fp16Ops_l325_29_1 : _zz__zz_when_Fp16Ops_l325_29_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l325_29_1 = (5'h08 + _zz__zz_when_Fp16Ops_l325_29_2);
  assign _zz__zz_when_Fp16Ops_l325_29_2 = {1'd0, _zz_when_Fp16Ops_l325_28};
  assign _zz__zz_when_Fp16Ops_l325_29_3 = {1'd0, _zz_when_Fp16Ops_l325_28};
  assign _zz__zz_when_Fp16Ops_l325_25 = (8'h71 - _zz__zz_when_Fp16Ops_l325_25_1);
  assign _zz__zz_when_Fp16Ops_l325_25_1 = {3'd0, _zz_when_Fp16Ops_l325_29};
  assign _zz__zz_when_Fp16Ops_l325_25_2 = (_zz__zz_when_Fp16Ops_l325_25_3 <<< _zz_when_Fp16Ops_l325_29);
  assign _zz__zz_when_Fp16Ops_l325_25_3 = {1'd0, _zz_when_Fp16Ops_l231_33};
  assign _zz__zz_when_Fp16Ops_l325_25_4 = (_zz__zz_when_Fp16Ops_l325_25_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l325_25_5 = {3'd0, _zz_when_Fp16Ops_l230_81};
  assign _zz__zz_when_Fp16Ops_l368_21 = _zz_when_Fp16Ops_l350_47[4:0];
  assign _zz__zz_accum_fp_5_2 = (_zz__zz_accum_fp_5_2_1 - 28'h0000001);
  assign _zz__zz_accum_fp_5_2_1 = (28'h0000001 <<< _zz__zz_accum_fp_5_2_2);
  assign _zz__zz_accum_fp_5_2_2 = _zz_when_Fp16Ops_l350_47[4:0];
  assign _zz__zz_when_Fp16Ops_l368_22_1 = _zz_accum_fp_5_2;
  assign _zz__zz_when_Fp16Ops_l368_22 = {26'd0, _zz__zz_when_Fp16Ops_l368_22_1};
  assign _zz__zz_when_Fp16Ops_l368_23 = {1'd0, _zz_when_Fp16Ops_l368_20};
  assign _zz__zz_when_Fp16Ops_l368_23_1 = {1'd0, _zz_when_Fp16Ops_l368_22};
  assign _zz__zz_when_Fp16Ops_l368_23_2 = {1'd0, _zz_when_Fp16Ops_l368_20};
  assign _zz__zz_when_Fp16Ops_l368_23_3 = {1'd0, _zz_when_Fp16Ops_l368_22};
  assign _zz__zz_when_Fp16Ops_l377_60 = (4'b0100 + _zz__zz_when_Fp16Ops_l377_60_1);
  assign _zz__zz_when_Fp16Ops_l377_60_1 = {1'd0, _zz_when_Fp16Ops_l377_59};
  assign _zz__zz_when_Fp16Ops_l377_60_2 = {1'd0, _zz_when_Fp16Ops_l377_59};
  assign _zz__zz_when_Fp16Ops_l377_61 = (5'h08 + _zz__zz_when_Fp16Ops_l377_61_1);
  assign _zz__zz_when_Fp16Ops_l377_61_1 = {1'd0, _zz_when_Fp16Ops_l377_60};
  assign _zz__zz_when_Fp16Ops_l377_61_2 = {1'd0, _zz_when_Fp16Ops_l377_60};
  assign _zz__zz_when_Fp16Ops_l377_64 = (4'b0100 + _zz__zz_when_Fp16Ops_l377_64_1);
  assign _zz__zz_when_Fp16Ops_l377_64_1 = {1'd0, _zz_when_Fp16Ops_l377_63};
  assign _zz__zz_when_Fp16Ops_l377_64_2 = {1'd0, _zz_when_Fp16Ops_l377_63};
  assign _zz__zz_when_Fp16Ops_l377_65 = (6'h20 + _zz__zz_when_Fp16Ops_l377_65_1);
  assign _zz__zz_when_Fp16Ops_l377_65_2 = (_zz_when_Fp16Ops_l377_62 ? _zz__zz_when_Fp16Ops_l377_65_3 : _zz__zz_when_Fp16Ops_l377_65_5);
  assign _zz__zz_when_Fp16Ops_l377_65_1 = {1'd0, _zz__zz_when_Fp16Ops_l377_65_2};
  assign _zz__zz_when_Fp16Ops_l377_65_3 = (5'h08 + _zz__zz_when_Fp16Ops_l377_65_4);
  assign _zz__zz_when_Fp16Ops_l377_65_4 = {1'd0, _zz_when_Fp16Ops_l377_64};
  assign _zz__zz_when_Fp16Ops_l377_65_5 = {1'd0, _zz_when_Fp16Ops_l377_64};
  assign _zz__zz_when_Fp16Ops_l377_65_6 = (6'h10 + _zz__zz_when_Fp16Ops_l377_65_7);
  assign _zz__zz_when_Fp16Ops_l377_65_7 = {1'd0, _zz_when_Fp16Ops_l377_61};
  assign _zz__zz_when_Fp16Ops_l377_65_8 = {1'd0, _zz_when_Fp16Ops_l377_61};
  assign _zz__zz_when_Fp16Ops_l406_26 = (_zz_when_Fp16Ops_l377_65 - 6'h1a);
  assign _zz__zz_accum_fp_5_4 = (_zz__zz_accum_fp_5_4_1 - 29'h00000001);
  assign _zz__zz_accum_fp_5_4_1 = (29'h00000001 <<< _zz_when_Fp16Ops_l406_26);
  assign _zz__zz_when_Fp16Ops_l406_25 = _zz__zz_when_Fp16Ops_l406_25_1;
  assign _zz__zz_when_Fp16Ops_l406_25_1 = {2'd0, _zz_when_Fp16Ops_l350_46};
  assign _zz__zz_when_Fp16Ops_l406_25_2 = _zz__zz_when_Fp16Ops_l406_25_3;
  assign _zz__zz_when_Fp16Ops_l406_25_3 = {5'd0, _zz_when_Fp16Ops_l406_26};
  assign _zz__zz_when_Fp16Ops_l406_27 = (6'h1a - _zz_when_Fp16Ops_l377_65);
  assign _zz__zz_when_Fp16Ops_l406_25_4 = _zz__zz_when_Fp16Ops_l406_25_5;
  assign _zz__zz_when_Fp16Ops_l406_25_5 = {2'd0, _zz_when_Fp16Ops_l350_46};
  assign _zz__zz_when_Fp16Ops_l406_25_6 = _zz__zz_when_Fp16Ops_l406_25_7;
  assign _zz__zz_when_Fp16Ops_l406_25_7 = {5'd0, _zz_when_Fp16Ops_l406_27};
  assign _zz__zz_when_Fp16Ops_l406_25_8 = {2'd0, _zz_when_Fp16Ops_l350_46};
  assign _zz__zz_accum_fp_5_6 = {1'd0, _zz_accum_fp_5_5};
  assign _zz__zz_accum_fp_5_6_2 = (_zz_accum_fp_5_3[2] && ((_zz_accum_fp_5_3[1] || ((_zz_accum_fp_5_3[0] || _zz_accum_fp_5_2) || _zz_accum_fp_5_4)) || _zz_accum_fp_5_5[0]));
  assign _zz__zz_accum_fp_5_6_1 = {23'd0, _zz__zz_accum_fp_5_6_2};
  assign _zz__zz_when_Fp16Ops_l406_29 = _zz__zz_when_Fp16Ops_l406_29_1;
  assign _zz__zz_when_Fp16Ops_l406_29_2 = _zz_when_Fp16Ops_l406_28;
  assign _zz__zz_when_Fp16Ops_l406_29_1 = {9'd0, _zz__zz_when_Fp16Ops_l406_29_2};
  assign _zz__zz_accum_fp_5 = _zz_when_Fp16Ops_l406_29[7 : 0];
  assign _zz__zz_accum_fp_5_8 = _zz__zz_accum_fp_5_8_1;
  assign _zz__zz_accum_fp_5_8_1 = ($signed(10'h001) - $signed(_zz_when_Fp16Ops_l406_29));
  assign _zz__zz_accum_fp_5_9 = _zz_accum_fp_5_8[4:0];
  assign _zz__zz_accum_fp_5_13 = {1'd0, _zz_accum_fp_5_12};
  assign _zz__zz_accum_fp_5_13_2 = (_zz_accum_fp_5_11[1] && ((_zz_accum_fp_5_11[0] || (((|(_zz_accum_fp_5_10 & _zz__zz_accum_fp_5_13_3[25 : 0])) || (_zz_accum_fp_5_2 || _zz_accum_fp_5_4)) || ((8'h1a < _zz_accum_fp_5_8) && (|_zz_accum_fp_5_10)))) || _zz_accum_fp_5_12[0]));
  assign _zz__zz_accum_fp_5_13_1 = {23'd0, _zz__zz_accum_fp_5_13_2};
  assign _zz__zz_accum_fp_5_13_3 = (_zz__zz_accum_fp_5_13_4 - 27'h0000001);
  assign _zz__zz_accum_fp_5_13_4 = (27'h0000001 <<< _zz_accum_fp_5_9);
  assign _zz_accum_int_5_1 = ($signed(_zz_accum_int_5_2) * $signed(_zz_accum_int_5_6));
  assign _zz_accum_int_5 = _zz_accum_int_5_1[31:0];
  assign _zz_accum_int_5_3 = (activeBuf ? _zz_accum_int_5_4 : _zz_accum_int_5_5);
  assign _zz_accum_int_5_2 = {{24{_zz_accum_int_5_3[7]}}, _zz_accum_int_5_3};
  assign _zz_accum_int_5_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l565_143 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_143_1);
  assign _zz__zz_when_Fp16Ops_l565_143_1 = {1'd0, _zz_when_Fp16Ops_l565_142};
  assign _zz__zz_when_Fp16Ops_l565_143_2 = {1'd0, _zz_when_Fp16Ops_l565_142};
  assign _zz__zz_when_Fp16Ops_l565_144 = ((_zz_when_Fp16Ops_l90_382 ? _zz__zz_when_Fp16Ops_l565_144_1 : _zz__zz_when_Fp16Ops_l565_144_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_144_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_144_2);
  assign _zz__zz_when_Fp16Ops_l565_144_2 = {1'd0, _zz_when_Fp16Ops_l565_143};
  assign _zz__zz_when_Fp16Ops_l565_144_3 = {1'd0, _zz_when_Fp16Ops_l565_143};
  assign _zz__zz_when_Fp16Ops_l565_140 = (8'h71 - _zz__zz_when_Fp16Ops_l565_140_1);
  assign _zz__zz_when_Fp16Ops_l565_140_1 = {3'd0, _zz_when_Fp16Ops_l565_144};
  assign _zz__zz_when_Fp16Ops_l565_140_2 = (_zz__zz_when_Fp16Ops_l565_140_3 <<< _zz_when_Fp16Ops_l565_144);
  assign _zz__zz_when_Fp16Ops_l565_140_3 = {1'd0, _zz_when_Fp16Ops_l231_34};
  assign _zz__zz_when_Fp16Ops_l565_140_4 = (_zz__zz_when_Fp16Ops_l565_140_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_140_5 = {3'd0, _zz_when_Fp16Ops_l230_83};
  assign _zz__zz_when_Fp16Ops_l565_148 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_148_1);
  assign _zz__zz_when_Fp16Ops_l565_148_1 = {1'd0, _zz_when_Fp16Ops_l565_147};
  assign _zz__zz_when_Fp16Ops_l565_148_2 = {1'd0, _zz_when_Fp16Ops_l565_147};
  assign _zz__zz_when_Fp16Ops_l565_149 = ((_zz_when_Fp16Ops_l90_389 ? _zz__zz_when_Fp16Ops_l565_149_1 : _zz__zz_when_Fp16Ops_l565_149_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_149_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_149_2);
  assign _zz__zz_when_Fp16Ops_l565_149_2 = {1'd0, _zz_when_Fp16Ops_l565_148};
  assign _zz__zz_when_Fp16Ops_l565_149_3 = {1'd0, _zz_when_Fp16Ops_l565_148};
  assign _zz__zz_when_Fp16Ops_l565_145 = (8'h71 - _zz__zz_when_Fp16Ops_l565_145_1);
  assign _zz__zz_when_Fp16Ops_l565_145_1 = {3'd0, _zz_when_Fp16Ops_l565_149};
  assign _zz__zz_when_Fp16Ops_l565_145_2 = (_zz__zz_when_Fp16Ops_l565_145_3 <<< _zz_when_Fp16Ops_l565_149);
  assign _zz__zz_when_Fp16Ops_l565_145_3 = {1'd0, _zz_when_Fp16Ops_l231_35};
  assign _zz__zz_when_Fp16Ops_l565_145_4 = (_zz__zz_when_Fp16Ops_l565_145_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_145_5 = {3'd0, _zz_when_Fp16Ops_l230_84};
  assign _zz__zz_when_Fp16Ops_l600_44 = {1'd0, _zz_when_Fp16Ops_l600_42};
  assign _zz__zz_when_Fp16Ops_l600_44_2 = _zz_when_Fp16Ops_l600_43;
  assign _zz__zz_when_Fp16Ops_l600_44_1 = {23'd0, _zz__zz_when_Fp16Ops_l600_44_2};
  assign _zz__zz_when_Fp16Ops_l603_14_1 = ($signed(_zz__zz_when_Fp16Ops_l603_14_2) + $signed(_zz__zz_when_Fp16Ops_l603_14_10));
  assign _zz__zz_when_Fp16Ops_l603_14_2 = ($signed(_zz__zz_when_Fp16Ops_l603_14_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l603_14_3 = ($signed(_zz__zz_when_Fp16Ops_l603_14_4) + $signed(_zz__zz_when_Fp16Ops_l603_14_7));
  assign _zz__zz_when_Fp16Ops_l603_14_4 = _zz__zz_when_Fp16Ops_l603_14_5;
  assign _zz__zz_when_Fp16Ops_l603_14_6 = _zz_when_Fp16Ops_l565_140[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_14_5 = {2'd0, _zz__zz_when_Fp16Ops_l603_14_6};
  assign _zz__zz_when_Fp16Ops_l603_14_7 = _zz__zz_when_Fp16Ops_l603_14_8;
  assign _zz__zz_when_Fp16Ops_l603_14_9 = _zz_when_Fp16Ops_l565_145[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_14_8 = {2'd0, _zz__zz_when_Fp16Ops_l603_14_9};
  assign _zz__zz_when_Fp16Ops_l603_14_10 = _zz__zz_when_Fp16Ops_l603_14_11;
  assign _zz__zz_when_Fp16Ops_l603_14_12 = when_Fp16Ops_l587_14;
  assign _zz__zz_when_Fp16Ops_l603_14_11 = {9'd0, _zz__zz_when_Fp16Ops_l603_14_12};
  assign _zz__zz_when_Fp16Ops_l603_14_13 = _zz__zz_when_Fp16Ops_l603_14_14;
  assign _zz__zz_when_Fp16Ops_l603_14_15 = when_Fp16Ops_l600_14;
  assign _zz__zz_when_Fp16Ops_l603_14_14 = {9'd0, _zz__zz_when_Fp16Ops_l603_14_15};
  assign _zz__zz_when_Fp16Ops_l515_42 = _zz_when_Fp16Ops_l603_14[7 : 0];
  assign _zz__zz_when_Fp16Ops_l492_14 = _zz__zz_when_Fp16Ops_l492_14_1;
  assign _zz__zz_when_Fp16Ops_l492_14_2 = _zz_when_Fp16Ops_l515_42[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_14_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_14_2};
  assign _zz__zz_when_Fp16Ops_l518_98_1 = _zz__zz_when_Fp16Ops_l518_98_2;
  assign _zz__zz_when_Fp16Ops_l518_98 = _zz__zz_when_Fp16Ops_l518_98_1[4:0];
  assign _zz__zz_when_Fp16Ops_l518_98_2 = ($signed(6'h0e) - $signed(_zz__zz_when_Fp16Ops_l518_98_3));
  assign _zz__zz_when_Fp16Ops_l518_98_3 = _zz_when_Fp16Ops_l492_14[5:0];
  assign _zz__zz_when_Fp16Ops_l518_103 = (_zz__zz_when_Fp16Ops_l518_103_1 - 33'h000000001);
  assign _zz__zz_when_Fp16Ops_l518_103_1 = (33'h000000001 <<< _zz_when_Fp16Ops_l518_98);
  assign _zz__zz_when_Fp16Ops_l518_105 = {1'd0, _zz_when_Fp16Ops_l518_100};
  assign _zz__zz_when_Fp16Ops_l518_105_2 = (_zz_when_Fp16Ops_l518_101 && ((_zz_when_Fp16Ops_l518_102 || _zz_when_Fp16Ops_l518_103) || _zz_when_Fp16Ops_l518_100[0]));
  assign _zz__zz_when_Fp16Ops_l518_105_1 = {10'd0, _zz__zz_when_Fp16Ops_l518_105_2};
  assign _zz__zz_when_Fp16Ops_l518_107 = _zz__zz_when_Fp16Ops_l518_107_1;
  assign _zz__zz_when_Fp16Ops_l518_107_2 = _zz_when_Fp16Ops_l518_106;
  assign _zz__zz_when_Fp16Ops_l518_107_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_107_2};
  assign _zz__zz_when_Fp16Ops_l230_85 = _zz_when_Fp16Ops_l518_107[4 : 0];
  assign _zz__zz_when_Fp16Ops_l325_33 = (4'b0100 + _zz__zz_when_Fp16Ops_l325_33_1);
  assign _zz__zz_when_Fp16Ops_l325_33_1 = {1'd0, _zz_when_Fp16Ops_l325_32};
  assign _zz__zz_when_Fp16Ops_l325_33_2 = {1'd0, _zz_when_Fp16Ops_l325_32};
  assign _zz__zz_when_Fp16Ops_l325_34 = ((_zz_when_Fp16Ops_l90_396 ? _zz__zz_when_Fp16Ops_l325_34_1 : _zz__zz_when_Fp16Ops_l325_34_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l325_34_1 = (5'h08 + _zz__zz_when_Fp16Ops_l325_34_2);
  assign _zz__zz_when_Fp16Ops_l325_34_2 = {1'd0, _zz_when_Fp16Ops_l325_33};
  assign _zz__zz_when_Fp16Ops_l325_34_3 = {1'd0, _zz_when_Fp16Ops_l325_33};
  assign _zz__zz_when_Fp16Ops_l325_30 = (8'h71 - _zz__zz_when_Fp16Ops_l325_30_1);
  assign _zz__zz_when_Fp16Ops_l325_30_1 = {3'd0, _zz_when_Fp16Ops_l325_34};
  assign _zz__zz_when_Fp16Ops_l325_30_2 = (_zz__zz_when_Fp16Ops_l325_30_3 <<< _zz_when_Fp16Ops_l325_34);
  assign _zz__zz_when_Fp16Ops_l325_30_3 = {1'd0, _zz_when_Fp16Ops_l231_36};
  assign _zz__zz_when_Fp16Ops_l325_30_4 = (_zz__zz_when_Fp16Ops_l325_30_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l325_30_5 = {3'd0, _zz_when_Fp16Ops_l230_88};
  assign _zz__zz_when_Fp16Ops_l368_25 = _zz_when_Fp16Ops_l350_55[4:0];
  assign _zz__zz_accum_fp_6_2 = (_zz__zz_accum_fp_6_2_1 - 28'h0000001);
  assign _zz__zz_accum_fp_6_2_1 = (28'h0000001 <<< _zz__zz_accum_fp_6_2_2);
  assign _zz__zz_accum_fp_6_2_2 = _zz_when_Fp16Ops_l350_55[4:0];
  assign _zz__zz_when_Fp16Ops_l368_26_1 = _zz_accum_fp_6_2;
  assign _zz__zz_when_Fp16Ops_l368_26 = {26'd0, _zz__zz_when_Fp16Ops_l368_26_1};
  assign _zz__zz_when_Fp16Ops_l368_27 = {1'd0, _zz_when_Fp16Ops_l368_24};
  assign _zz__zz_when_Fp16Ops_l368_27_1 = {1'd0, _zz_when_Fp16Ops_l368_26};
  assign _zz__zz_when_Fp16Ops_l368_27_2 = {1'd0, _zz_when_Fp16Ops_l368_24};
  assign _zz__zz_when_Fp16Ops_l368_27_3 = {1'd0, _zz_when_Fp16Ops_l368_26};
  assign _zz__zz_when_Fp16Ops_l377_71 = (4'b0100 + _zz__zz_when_Fp16Ops_l377_71_1);
  assign _zz__zz_when_Fp16Ops_l377_71_1 = {1'd0, _zz_when_Fp16Ops_l377_70};
  assign _zz__zz_when_Fp16Ops_l377_71_2 = {1'd0, _zz_when_Fp16Ops_l377_70};
  assign _zz__zz_when_Fp16Ops_l377_72 = (5'h08 + _zz__zz_when_Fp16Ops_l377_72_1);
  assign _zz__zz_when_Fp16Ops_l377_72_1 = {1'd0, _zz_when_Fp16Ops_l377_71};
  assign _zz__zz_when_Fp16Ops_l377_72_2 = {1'd0, _zz_when_Fp16Ops_l377_71};
  assign _zz__zz_when_Fp16Ops_l377_75 = (4'b0100 + _zz__zz_when_Fp16Ops_l377_75_1);
  assign _zz__zz_when_Fp16Ops_l377_75_1 = {1'd0, _zz_when_Fp16Ops_l377_74};
  assign _zz__zz_when_Fp16Ops_l377_75_2 = {1'd0, _zz_when_Fp16Ops_l377_74};
  assign _zz__zz_when_Fp16Ops_l377_76 = (6'h20 + _zz__zz_when_Fp16Ops_l377_76_1);
  assign _zz__zz_when_Fp16Ops_l377_76_2 = (_zz_when_Fp16Ops_l377_73 ? _zz__zz_when_Fp16Ops_l377_76_3 : _zz__zz_when_Fp16Ops_l377_76_5);
  assign _zz__zz_when_Fp16Ops_l377_76_1 = {1'd0, _zz__zz_when_Fp16Ops_l377_76_2};
  assign _zz__zz_when_Fp16Ops_l377_76_3 = (5'h08 + _zz__zz_when_Fp16Ops_l377_76_4);
  assign _zz__zz_when_Fp16Ops_l377_76_4 = {1'd0, _zz_when_Fp16Ops_l377_75};
  assign _zz__zz_when_Fp16Ops_l377_76_5 = {1'd0, _zz_when_Fp16Ops_l377_75};
  assign _zz__zz_when_Fp16Ops_l377_76_6 = (6'h10 + _zz__zz_when_Fp16Ops_l377_76_7);
  assign _zz__zz_when_Fp16Ops_l377_76_7 = {1'd0, _zz_when_Fp16Ops_l377_72};
  assign _zz__zz_when_Fp16Ops_l377_76_8 = {1'd0, _zz_when_Fp16Ops_l377_72};
  assign _zz__zz_when_Fp16Ops_l406_31 = (_zz_when_Fp16Ops_l377_76 - 6'h1a);
  assign _zz__zz_accum_fp_6_4 = (_zz__zz_accum_fp_6_4_1 - 29'h00000001);
  assign _zz__zz_accum_fp_6_4_1 = (29'h00000001 <<< _zz_when_Fp16Ops_l406_31);
  assign _zz__zz_when_Fp16Ops_l406_30 = _zz__zz_when_Fp16Ops_l406_30_1;
  assign _zz__zz_when_Fp16Ops_l406_30_1 = {2'd0, _zz_when_Fp16Ops_l350_54};
  assign _zz__zz_when_Fp16Ops_l406_30_2 = _zz__zz_when_Fp16Ops_l406_30_3;
  assign _zz__zz_when_Fp16Ops_l406_30_3 = {5'd0, _zz_when_Fp16Ops_l406_31};
  assign _zz__zz_when_Fp16Ops_l406_32 = (6'h1a - _zz_when_Fp16Ops_l377_76);
  assign _zz__zz_when_Fp16Ops_l406_30_4 = _zz__zz_when_Fp16Ops_l406_30_5;
  assign _zz__zz_when_Fp16Ops_l406_30_5 = {2'd0, _zz_when_Fp16Ops_l350_54};
  assign _zz__zz_when_Fp16Ops_l406_30_6 = _zz__zz_when_Fp16Ops_l406_30_7;
  assign _zz__zz_when_Fp16Ops_l406_30_7 = {5'd0, _zz_when_Fp16Ops_l406_32};
  assign _zz__zz_when_Fp16Ops_l406_30_8 = {2'd0, _zz_when_Fp16Ops_l350_54};
  assign _zz__zz_accum_fp_6_6 = {1'd0, _zz_accum_fp_6_5};
  assign _zz__zz_accum_fp_6_6_2 = (_zz_accum_fp_6_3[2] && ((_zz_accum_fp_6_3[1] || ((_zz_accum_fp_6_3[0] || _zz_accum_fp_6_2) || _zz_accum_fp_6_4)) || _zz_accum_fp_6_5[0]));
  assign _zz__zz_accum_fp_6_6_1 = {23'd0, _zz__zz_accum_fp_6_6_2};
  assign _zz__zz_when_Fp16Ops_l406_34 = _zz__zz_when_Fp16Ops_l406_34_1;
  assign _zz__zz_when_Fp16Ops_l406_34_2 = _zz_when_Fp16Ops_l406_33;
  assign _zz__zz_when_Fp16Ops_l406_34_1 = {9'd0, _zz__zz_when_Fp16Ops_l406_34_2};
  assign _zz__zz_accum_fp_6 = _zz_when_Fp16Ops_l406_34[7 : 0];
  assign _zz__zz_accum_fp_6_8 = _zz__zz_accum_fp_6_8_1;
  assign _zz__zz_accum_fp_6_8_1 = ($signed(10'h001) - $signed(_zz_when_Fp16Ops_l406_34));
  assign _zz__zz_accum_fp_6_9 = _zz_accum_fp_6_8[4:0];
  assign _zz__zz_accum_fp_6_13 = {1'd0, _zz_accum_fp_6_12};
  assign _zz__zz_accum_fp_6_13_2 = (_zz_accum_fp_6_11[1] && ((_zz_accum_fp_6_11[0] || (((|(_zz_accum_fp_6_10 & _zz__zz_accum_fp_6_13_3[25 : 0])) || (_zz_accum_fp_6_2 || _zz_accum_fp_6_4)) || ((8'h1a < _zz_accum_fp_6_8) && (|_zz_accum_fp_6_10)))) || _zz_accum_fp_6_12[0]));
  assign _zz__zz_accum_fp_6_13_1 = {23'd0, _zz__zz_accum_fp_6_13_2};
  assign _zz__zz_accum_fp_6_13_3 = (_zz__zz_accum_fp_6_13_4 - 27'h0000001);
  assign _zz__zz_accum_fp_6_13_4 = (27'h0000001 <<< _zz_accum_fp_6_9);
  assign _zz_accum_int_6_1 = ($signed(_zz_accum_int_6_2) * $signed(_zz_accum_int_6_6));
  assign _zz_accum_int_6 = _zz_accum_int_6_1[31:0];
  assign _zz_accum_int_6_3 = (activeBuf ? _zz_accum_int_6_4 : _zz_accum_int_6_5);
  assign _zz_accum_int_6_2 = {{24{_zz_accum_int_6_3[7]}}, _zz_accum_int_6_3};
  assign _zz_accum_int_6_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l565_153 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_153_1);
  assign _zz__zz_when_Fp16Ops_l565_153_1 = {1'd0, _zz_when_Fp16Ops_l565_152};
  assign _zz__zz_when_Fp16Ops_l565_153_2 = {1'd0, _zz_when_Fp16Ops_l565_152};
  assign _zz__zz_when_Fp16Ops_l565_154 = ((_zz_when_Fp16Ops_l90_416 ? _zz__zz_when_Fp16Ops_l565_154_1 : _zz__zz_when_Fp16Ops_l565_154_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_154_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_154_2);
  assign _zz__zz_when_Fp16Ops_l565_154_2 = {1'd0, _zz_when_Fp16Ops_l565_153};
  assign _zz__zz_when_Fp16Ops_l565_154_3 = {1'd0, _zz_when_Fp16Ops_l565_153};
  assign _zz__zz_when_Fp16Ops_l565_150 = (8'h71 - _zz__zz_when_Fp16Ops_l565_150_1);
  assign _zz__zz_when_Fp16Ops_l565_150_1 = {3'd0, _zz_when_Fp16Ops_l565_154};
  assign _zz__zz_when_Fp16Ops_l565_150_2 = (_zz__zz_when_Fp16Ops_l565_150_3 <<< _zz_when_Fp16Ops_l565_154);
  assign _zz__zz_when_Fp16Ops_l565_150_3 = {1'd0, _zz_when_Fp16Ops_l231_37};
  assign _zz__zz_when_Fp16Ops_l565_150_4 = (_zz__zz_when_Fp16Ops_l565_150_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_150_5 = {3'd0, _zz_when_Fp16Ops_l230_90};
  assign _zz__zz_when_Fp16Ops_l565_158 = (4'b0100 + _zz__zz_when_Fp16Ops_l565_158_1);
  assign _zz__zz_when_Fp16Ops_l565_158_1 = {1'd0, _zz_when_Fp16Ops_l565_157};
  assign _zz__zz_when_Fp16Ops_l565_158_2 = {1'd0, _zz_when_Fp16Ops_l565_157};
  assign _zz__zz_when_Fp16Ops_l565_159 = ((_zz_when_Fp16Ops_l90_423 ? _zz__zz_when_Fp16Ops_l565_159_1 : _zz__zz_when_Fp16Ops_l565_159_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l565_159_1 = (5'h08 + _zz__zz_when_Fp16Ops_l565_159_2);
  assign _zz__zz_when_Fp16Ops_l565_159_2 = {1'd0, _zz_when_Fp16Ops_l565_158};
  assign _zz__zz_when_Fp16Ops_l565_159_3 = {1'd0, _zz_when_Fp16Ops_l565_158};
  assign _zz__zz_when_Fp16Ops_l565_155 = (8'h71 - _zz__zz_when_Fp16Ops_l565_155_1);
  assign _zz__zz_when_Fp16Ops_l565_155_1 = {3'd0, _zz_when_Fp16Ops_l565_159};
  assign _zz__zz_when_Fp16Ops_l565_155_2 = (_zz__zz_when_Fp16Ops_l565_155_3 <<< _zz_when_Fp16Ops_l565_159);
  assign _zz__zz_when_Fp16Ops_l565_155_3 = {1'd0, _zz_when_Fp16Ops_l231_38};
  assign _zz__zz_when_Fp16Ops_l565_155_4 = (_zz__zz_when_Fp16Ops_l565_155_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l565_155_5 = {3'd0, _zz_when_Fp16Ops_l230_91};
  assign _zz__zz_when_Fp16Ops_l600_47 = {1'd0, _zz_when_Fp16Ops_l600_45};
  assign _zz__zz_when_Fp16Ops_l600_47_2 = _zz_when_Fp16Ops_l600_46;
  assign _zz__zz_when_Fp16Ops_l600_47_1 = {23'd0, _zz__zz_when_Fp16Ops_l600_47_2};
  assign _zz__zz_when_Fp16Ops_l603_15 = ($signed(_zz__zz_when_Fp16Ops_l603_15_1) + $signed(_zz__zz_when_Fp16Ops_l603_15_9));
  assign _zz__zz_when_Fp16Ops_l603_15_1 = ($signed(_zz__zz_when_Fp16Ops_l603_15_2) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l603_15_2 = ($signed(_zz__zz_when_Fp16Ops_l603_15_3) + $signed(_zz__zz_when_Fp16Ops_l603_15_6));
  assign _zz__zz_when_Fp16Ops_l603_15_3 = _zz__zz_when_Fp16Ops_l603_15_4;
  assign _zz__zz_when_Fp16Ops_l603_15_5 = _zz_when_Fp16Ops_l565_150[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_15_4 = {2'd0, _zz__zz_when_Fp16Ops_l603_15_5};
  assign _zz__zz_when_Fp16Ops_l603_15_6 = _zz__zz_when_Fp16Ops_l603_15_7;
  assign _zz__zz_when_Fp16Ops_l603_15_8 = _zz_when_Fp16Ops_l565_155[30 : 23];
  assign _zz__zz_when_Fp16Ops_l603_15_7 = {2'd0, _zz__zz_when_Fp16Ops_l603_15_8};
  assign _zz__zz_when_Fp16Ops_l603_15_9 = _zz__zz_when_Fp16Ops_l603_15_10;
  assign _zz__zz_when_Fp16Ops_l603_15_11 = when_Fp16Ops_l587_15;
  assign _zz__zz_when_Fp16Ops_l603_15_10 = {9'd0, _zz__zz_when_Fp16Ops_l603_15_11};
  assign _zz__zz_when_Fp16Ops_l603_15_12 = _zz__zz_when_Fp16Ops_l603_15_13;
  assign _zz__zz_when_Fp16Ops_l603_15_14 = when_Fp16Ops_l600_15;
  assign _zz__zz_when_Fp16Ops_l603_15_13 = {9'd0, _zz__zz_when_Fp16Ops_l603_15_14};
  assign _zz__zz_when_Fp16Ops_l515_45 = _zz_when_Fp16Ops_l603_15[7 : 0];
  assign _zz__zz_when_Fp16Ops_l492_15 = _zz__zz_when_Fp16Ops_l492_15_1;
  assign _zz__zz_when_Fp16Ops_l492_15_2 = _zz_when_Fp16Ops_l515_45[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_15_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_15_2};
  assign _zz__zz_when_Fp16Ops_l518_110_1 = _zz__zz_when_Fp16Ops_l518_110_2;
  assign _zz__zz_when_Fp16Ops_l518_110 = _zz__zz_when_Fp16Ops_l518_110_1[4:0];
  assign _zz__zz_when_Fp16Ops_l518_110_2 = ($signed(6'h0e) - $signed(_zz__zz_when_Fp16Ops_l518_110_3));
  assign _zz__zz_when_Fp16Ops_l518_110_3 = _zz_when_Fp16Ops_l492_15[5:0];
  assign _zz__zz_when_Fp16Ops_l518_115 = (_zz__zz_when_Fp16Ops_l518_115_1 - 33'h000000001);
  assign _zz__zz_when_Fp16Ops_l518_115_1 = (33'h000000001 <<< _zz_when_Fp16Ops_l518_110);
  assign _zz__zz_when_Fp16Ops_l518_117 = {1'd0, _zz_when_Fp16Ops_l518_112};
  assign _zz__zz_when_Fp16Ops_l518_117_2 = (_zz_when_Fp16Ops_l518_113 && ((_zz_when_Fp16Ops_l518_114 || _zz_when_Fp16Ops_l518_115) || _zz_when_Fp16Ops_l518_112[0]));
  assign _zz__zz_when_Fp16Ops_l518_117_1 = {10'd0, _zz__zz_when_Fp16Ops_l518_117_2};
  assign _zz__zz_when_Fp16Ops_l518_119 = _zz__zz_when_Fp16Ops_l518_119_1;
  assign _zz__zz_when_Fp16Ops_l518_119_2 = _zz_when_Fp16Ops_l518_118;
  assign _zz__zz_when_Fp16Ops_l518_119_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_119_2};
  assign _zz__zz_when_Fp16Ops_l230_92 = _zz_when_Fp16Ops_l518_119[4 : 0];
  assign _zz__zz_when_Fp16Ops_l325_38 = (4'b0100 + _zz__zz_when_Fp16Ops_l325_38_1);
  assign _zz__zz_when_Fp16Ops_l325_38_1 = {1'd0, _zz_when_Fp16Ops_l325_37};
  assign _zz__zz_when_Fp16Ops_l325_38_2 = {1'd0, _zz_when_Fp16Ops_l325_37};
  assign _zz__zz_when_Fp16Ops_l325_39 = ((_zz_when_Fp16Ops_l90_430 ? _zz__zz_when_Fp16Ops_l325_39_1 : _zz__zz_when_Fp16Ops_l325_39_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l325_39_1 = (5'h08 + _zz__zz_when_Fp16Ops_l325_39_2);
  assign _zz__zz_when_Fp16Ops_l325_39_2 = {1'd0, _zz_when_Fp16Ops_l325_38};
  assign _zz__zz_when_Fp16Ops_l325_39_3 = {1'd0, _zz_when_Fp16Ops_l325_38};
  assign _zz__zz_when_Fp16Ops_l325_35 = (8'h71 - _zz__zz_when_Fp16Ops_l325_35_1);
  assign _zz__zz_when_Fp16Ops_l325_35_1 = {3'd0, _zz_when_Fp16Ops_l325_39};
  assign _zz__zz_when_Fp16Ops_l325_35_2 = (_zz__zz_when_Fp16Ops_l325_35_3 <<< _zz_when_Fp16Ops_l325_39);
  assign _zz__zz_when_Fp16Ops_l325_35_3 = {1'd0, _zz_when_Fp16Ops_l231_39};
  assign _zz__zz_when_Fp16Ops_l325_35_4 = (_zz__zz_when_Fp16Ops_l325_35_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l325_35_5 = {3'd0, _zz_when_Fp16Ops_l230_95};
  assign _zz__zz_when_Fp16Ops_l368_29 = _zz_when_Fp16Ops_l350_63[4:0];
  assign _zz__zz_accum_fp_7_2 = (_zz__zz_accum_fp_7_2_1 - 28'h0000001);
  assign _zz__zz_accum_fp_7_2_1 = (28'h0000001 <<< _zz__zz_accum_fp_7_2_2);
  assign _zz__zz_accum_fp_7_2_2 = _zz_when_Fp16Ops_l350_63[4:0];
  assign _zz__zz_when_Fp16Ops_l368_30_1 = _zz_accum_fp_7_2;
  assign _zz__zz_when_Fp16Ops_l368_30 = {26'd0, _zz__zz_when_Fp16Ops_l368_30_1};
  assign _zz__zz_when_Fp16Ops_l368_31 = {1'd0, _zz_when_Fp16Ops_l368_28};
  assign _zz__zz_when_Fp16Ops_l368_31_1 = {1'd0, _zz_when_Fp16Ops_l368_30};
  assign _zz__zz_when_Fp16Ops_l368_31_2 = {1'd0, _zz_when_Fp16Ops_l368_28};
  assign _zz__zz_when_Fp16Ops_l368_31_3 = {1'd0, _zz_when_Fp16Ops_l368_30};
  assign _zz__zz_when_Fp16Ops_l377_82 = (4'b0100 + _zz__zz_when_Fp16Ops_l377_82_1);
  assign _zz__zz_when_Fp16Ops_l377_82_1 = {1'd0, _zz_when_Fp16Ops_l377_81};
  assign _zz__zz_when_Fp16Ops_l377_82_2 = {1'd0, _zz_when_Fp16Ops_l377_81};
  assign _zz__zz_when_Fp16Ops_l377_83 = (5'h08 + _zz__zz_when_Fp16Ops_l377_83_1);
  assign _zz__zz_when_Fp16Ops_l377_83_1 = {1'd0, _zz_when_Fp16Ops_l377_82};
  assign _zz__zz_when_Fp16Ops_l377_83_2 = {1'd0, _zz_when_Fp16Ops_l377_82};
  assign _zz__zz_when_Fp16Ops_l377_86 = (4'b0100 + _zz__zz_when_Fp16Ops_l377_86_1);
  assign _zz__zz_when_Fp16Ops_l377_86_1 = {1'd0, _zz_when_Fp16Ops_l377_85};
  assign _zz__zz_when_Fp16Ops_l377_86_2 = {1'd0, _zz_when_Fp16Ops_l377_85};
  assign _zz__zz_when_Fp16Ops_l377_87 = (6'h20 + _zz__zz_when_Fp16Ops_l377_87_1);
  assign _zz__zz_when_Fp16Ops_l377_87_2 = (_zz_when_Fp16Ops_l377_84 ? _zz__zz_when_Fp16Ops_l377_87_3 : _zz__zz_when_Fp16Ops_l377_87_5);
  assign _zz__zz_when_Fp16Ops_l377_87_1 = {1'd0, _zz__zz_when_Fp16Ops_l377_87_2};
  assign _zz__zz_when_Fp16Ops_l377_87_3 = (5'h08 + _zz__zz_when_Fp16Ops_l377_87_4);
  assign _zz__zz_when_Fp16Ops_l377_87_4 = {1'd0, _zz_when_Fp16Ops_l377_86};
  assign _zz__zz_when_Fp16Ops_l377_87_5 = {1'd0, _zz_when_Fp16Ops_l377_86};
  assign _zz__zz_when_Fp16Ops_l377_87_6 = (6'h10 + _zz__zz_when_Fp16Ops_l377_87_7);
  assign _zz__zz_when_Fp16Ops_l377_87_7 = {1'd0, _zz_when_Fp16Ops_l377_83};
  assign _zz__zz_when_Fp16Ops_l377_87_8 = {1'd0, _zz_when_Fp16Ops_l377_83};
  assign _zz__zz_when_Fp16Ops_l406_36 = (_zz_when_Fp16Ops_l377_87 - 6'h1a);
  assign _zz__zz_accum_fp_7_4 = (_zz__zz_accum_fp_7_4_1 - 29'h00000001);
  assign _zz__zz_accum_fp_7_4_1 = (29'h00000001 <<< _zz_when_Fp16Ops_l406_36);
  assign _zz__zz_when_Fp16Ops_l406_35 = _zz__zz_when_Fp16Ops_l406_35_1;
  assign _zz__zz_when_Fp16Ops_l406_35_1 = {2'd0, _zz_when_Fp16Ops_l350_62};
  assign _zz__zz_when_Fp16Ops_l406_35_2 = _zz__zz_when_Fp16Ops_l406_35_3;
  assign _zz__zz_when_Fp16Ops_l406_35_3 = {5'd0, _zz_when_Fp16Ops_l406_36};
  assign _zz__zz_when_Fp16Ops_l406_37 = (6'h1a - _zz_when_Fp16Ops_l377_87);
  assign _zz__zz_when_Fp16Ops_l406_35_4 = _zz__zz_when_Fp16Ops_l406_35_5;
  assign _zz__zz_when_Fp16Ops_l406_35_5 = {2'd0, _zz_when_Fp16Ops_l350_62};
  assign _zz__zz_when_Fp16Ops_l406_35_6 = _zz__zz_when_Fp16Ops_l406_35_7;
  assign _zz__zz_when_Fp16Ops_l406_35_7 = {5'd0, _zz_when_Fp16Ops_l406_37};
  assign _zz__zz_when_Fp16Ops_l406_35_8 = {2'd0, _zz_when_Fp16Ops_l350_62};
  assign _zz__zz_accum_fp_7_6 = {1'd0, _zz_accum_fp_7_5};
  assign _zz__zz_accum_fp_7_6_2 = (_zz_accum_fp_7_3[2] && ((_zz_accum_fp_7_3[1] || ((_zz_accum_fp_7_3[0] || _zz_accum_fp_7_2) || _zz_accum_fp_7_4)) || _zz_accum_fp_7_5[0]));
  assign _zz__zz_accum_fp_7_6_1 = {23'd0, _zz__zz_accum_fp_7_6_2};
  assign _zz__zz_when_Fp16Ops_l406_39 = _zz__zz_when_Fp16Ops_l406_39_1;
  assign _zz__zz_when_Fp16Ops_l406_39_2 = _zz_when_Fp16Ops_l406_38;
  assign _zz__zz_when_Fp16Ops_l406_39_1 = {9'd0, _zz__zz_when_Fp16Ops_l406_39_2};
  assign _zz__zz_accum_fp_7 = _zz_when_Fp16Ops_l406_39[7 : 0];
  assign _zz__zz_accum_fp_7_8 = _zz__zz_accum_fp_7_8_1;
  assign _zz__zz_accum_fp_7_8_1 = ($signed(10'h001) - $signed(_zz_when_Fp16Ops_l406_39));
  assign _zz__zz_accum_fp_7_9 = _zz_accum_fp_7_8[4:0];
  assign _zz__zz_accum_fp_7_13 = {1'd0, _zz_accum_fp_7_12};
  assign _zz__zz_accum_fp_7_13_2 = (_zz_accum_fp_7_11[1] && ((_zz_accum_fp_7_11[0] || (((|(_zz_accum_fp_7_10 & _zz__zz_accum_fp_7_13_3[25 : 0])) || (_zz_accum_fp_7_2 || _zz_accum_fp_7_4)) || ((8'h1a < _zz_accum_fp_7_8) && (|_zz_accum_fp_7_10)))) || _zz_accum_fp_7_12[0]));
  assign _zz__zz_accum_fp_7_13_1 = {23'd0, _zz__zz_accum_fp_7_13_2};
  assign _zz__zz_accum_fp_7_13_3 = (_zz__zz_accum_fp_7_13_4 - 27'h0000001);
  assign _zz__zz_accum_fp_7_13_4 = (27'h0000001 <<< _zz_accum_fp_7_9);
  assign _zz_accum_int_7_1 = ($signed(_zz_accum_int_7_2) * $signed(_zz_accum_int_7_6));
  assign _zz_accum_int_7 = _zz_accum_int_7_1[31:0];
  assign _zz_accum_int_7_3 = (activeBuf ? _zz_accum_int_7_4 : _zz_accum_int_7_5);
  assign _zz_accum_int_7_2 = {{24{_zz_accum_int_7_3[7]}}, _zz_accum_int_7_3};
  assign _zz_accum_int_7_6 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l492_16 = _zz__zz_when_Fp16Ops_l492_16_1;
  assign _zz__zz_when_Fp16Ops_l492_16_2 = accum_fp_0[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_16_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_16_2};
  assign _zz__zz_result_raw_reg_0_4_1 = _zz__zz_result_raw_reg_0_4_2;
  assign _zz__zz_result_raw_reg_0_4 = _zz__zz_result_raw_reg_0_4_1[4:0];
  assign _zz__zz_result_raw_reg_0_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_raw_reg_0_4_3));
  assign _zz__zz_result_raw_reg_0_4_3 = _zz_when_Fp16Ops_l492_16[5:0];
  assign _zz__zz_result_raw_reg_0_9 = (_zz__zz_result_raw_reg_0_9_1 - 33'h000000001);
  assign _zz__zz_result_raw_reg_0_9_1 = (33'h000000001 <<< _zz_result_raw_reg_0_4);
  assign _zz__zz_result_raw_reg_0_10 = {1'd0, _zz_result_raw_reg_0_6};
  assign _zz__zz_result_raw_reg_0_10_2 = (_zz_result_raw_reg_0_7 && ((_zz_result_raw_reg_0_8 || _zz_result_raw_reg_0_9) || _zz_result_raw_reg_0_6[0]));
  assign _zz__zz_result_raw_reg_0_10_1 = {10'd0, _zz__zz_result_raw_reg_0_10_2};
  assign _zz__zz_when_Fp16Ops_l518_122 = _zz__zz_when_Fp16Ops_l518_122_1;
  assign _zz__zz_when_Fp16Ops_l518_122_2 = _zz_when_Fp16Ops_l518_121;
  assign _zz__zz_when_Fp16Ops_l518_122_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_122_2};
  assign _zz__zz_result_raw_reg_0 = _zz_when_Fp16Ops_l518_122[4 : 0];
  assign _zz__zz_when_Fp16Ops_l492_17 = _zz__zz_when_Fp16Ops_l492_17_1;
  assign _zz__zz_when_Fp16Ops_l492_17_2 = accum_fp_1[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_17_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_17_2};
  assign _zz__zz_result_raw_reg_1_4_1 = _zz__zz_result_raw_reg_1_4_2;
  assign _zz__zz_result_raw_reg_1_4 = _zz__zz_result_raw_reg_1_4_1[4:0];
  assign _zz__zz_result_raw_reg_1_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_raw_reg_1_4_3));
  assign _zz__zz_result_raw_reg_1_4_3 = _zz_when_Fp16Ops_l492_17[5:0];
  assign _zz__zz_result_raw_reg_1_9 = (_zz__zz_result_raw_reg_1_9_1 - 33'h000000001);
  assign _zz__zz_result_raw_reg_1_9_1 = (33'h000000001 <<< _zz_result_raw_reg_1_4);
  assign _zz__zz_result_raw_reg_1_10 = {1'd0, _zz_result_raw_reg_1_6};
  assign _zz__zz_result_raw_reg_1_10_2 = (_zz_result_raw_reg_1_7 && ((_zz_result_raw_reg_1_8 || _zz_result_raw_reg_1_9) || _zz_result_raw_reg_1_6[0]));
  assign _zz__zz_result_raw_reg_1_10_1 = {10'd0, _zz__zz_result_raw_reg_1_10_2};
  assign _zz__zz_when_Fp16Ops_l518_125 = _zz__zz_when_Fp16Ops_l518_125_1;
  assign _zz__zz_when_Fp16Ops_l518_125_2 = _zz_when_Fp16Ops_l518_124;
  assign _zz__zz_when_Fp16Ops_l518_125_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_125_2};
  assign _zz__zz_result_raw_reg_1 = _zz_when_Fp16Ops_l518_125[4 : 0];
  assign _zz__zz_when_Fp16Ops_l492_18 = _zz__zz_when_Fp16Ops_l492_18_1;
  assign _zz__zz_when_Fp16Ops_l492_18_2 = accum_fp_2[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_18_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_18_2};
  assign _zz__zz_result_raw_reg_2_4_1 = _zz__zz_result_raw_reg_2_4_2;
  assign _zz__zz_result_raw_reg_2_4 = _zz__zz_result_raw_reg_2_4_1[4:0];
  assign _zz__zz_result_raw_reg_2_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_raw_reg_2_4_3));
  assign _zz__zz_result_raw_reg_2_4_3 = _zz_when_Fp16Ops_l492_18[5:0];
  assign _zz__zz_result_raw_reg_2_9 = (_zz__zz_result_raw_reg_2_9_1 - 33'h000000001);
  assign _zz__zz_result_raw_reg_2_9_1 = (33'h000000001 <<< _zz_result_raw_reg_2_4);
  assign _zz__zz_result_raw_reg_2_10 = {1'd0, _zz_result_raw_reg_2_6};
  assign _zz__zz_result_raw_reg_2_10_2 = (_zz_result_raw_reg_2_7 && ((_zz_result_raw_reg_2_8 || _zz_result_raw_reg_2_9) || _zz_result_raw_reg_2_6[0]));
  assign _zz__zz_result_raw_reg_2_10_1 = {10'd0, _zz__zz_result_raw_reg_2_10_2};
  assign _zz__zz_when_Fp16Ops_l518_128 = _zz__zz_when_Fp16Ops_l518_128_1;
  assign _zz__zz_when_Fp16Ops_l518_128_2 = _zz_when_Fp16Ops_l518_127;
  assign _zz__zz_when_Fp16Ops_l518_128_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_128_2};
  assign _zz__zz_result_raw_reg_2 = _zz_when_Fp16Ops_l518_128[4 : 0];
  assign _zz__zz_when_Fp16Ops_l492_19 = _zz__zz_when_Fp16Ops_l492_19_1;
  assign _zz__zz_when_Fp16Ops_l492_19_2 = accum_fp_3[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_19_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_19_2};
  assign _zz__zz_result_raw_reg_3_4_1 = _zz__zz_result_raw_reg_3_4_2;
  assign _zz__zz_result_raw_reg_3_4 = _zz__zz_result_raw_reg_3_4_1[4:0];
  assign _zz__zz_result_raw_reg_3_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_raw_reg_3_4_3));
  assign _zz__zz_result_raw_reg_3_4_3 = _zz_when_Fp16Ops_l492_19[5:0];
  assign _zz__zz_result_raw_reg_3_9 = (_zz__zz_result_raw_reg_3_9_1 - 33'h000000001);
  assign _zz__zz_result_raw_reg_3_9_1 = (33'h000000001 <<< _zz_result_raw_reg_3_4);
  assign _zz__zz_result_raw_reg_3_10 = {1'd0, _zz_result_raw_reg_3_6};
  assign _zz__zz_result_raw_reg_3_10_2 = (_zz_result_raw_reg_3_7 && ((_zz_result_raw_reg_3_8 || _zz_result_raw_reg_3_9) || _zz_result_raw_reg_3_6[0]));
  assign _zz__zz_result_raw_reg_3_10_1 = {10'd0, _zz__zz_result_raw_reg_3_10_2};
  assign _zz__zz_when_Fp16Ops_l518_131 = _zz__zz_when_Fp16Ops_l518_131_1;
  assign _zz__zz_when_Fp16Ops_l518_131_2 = _zz_when_Fp16Ops_l518_130;
  assign _zz__zz_when_Fp16Ops_l518_131_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_131_2};
  assign _zz__zz_result_raw_reg_3 = _zz_when_Fp16Ops_l518_131[4 : 0];
  assign _zz__zz_when_Fp16Ops_l492_20 = _zz__zz_when_Fp16Ops_l492_20_1;
  assign _zz__zz_when_Fp16Ops_l492_20_2 = accum_fp_4[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_20_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_20_2};
  assign _zz__zz_result_raw_reg_4_4_1 = _zz__zz_result_raw_reg_4_4_2;
  assign _zz__zz_result_raw_reg_4_4 = _zz__zz_result_raw_reg_4_4_1[4:0];
  assign _zz__zz_result_raw_reg_4_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_raw_reg_4_4_3));
  assign _zz__zz_result_raw_reg_4_4_3 = _zz_when_Fp16Ops_l492_20[5:0];
  assign _zz__zz_result_raw_reg_4_9 = (_zz__zz_result_raw_reg_4_9_1 - 33'h000000001);
  assign _zz__zz_result_raw_reg_4_9_1 = (33'h000000001 <<< _zz_result_raw_reg_4_4);
  assign _zz__zz_result_raw_reg_4_10 = {1'd0, _zz_result_raw_reg_4_6};
  assign _zz__zz_result_raw_reg_4_10_2 = (_zz_result_raw_reg_4_7 && ((_zz_result_raw_reg_4_8 || _zz_result_raw_reg_4_9) || _zz_result_raw_reg_4_6[0]));
  assign _zz__zz_result_raw_reg_4_10_1 = {10'd0, _zz__zz_result_raw_reg_4_10_2};
  assign _zz__zz_when_Fp16Ops_l518_134 = _zz__zz_when_Fp16Ops_l518_134_1;
  assign _zz__zz_when_Fp16Ops_l518_134_2 = _zz_when_Fp16Ops_l518_133;
  assign _zz__zz_when_Fp16Ops_l518_134_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_134_2};
  assign _zz__zz_result_raw_reg_4 = _zz_when_Fp16Ops_l518_134[4 : 0];
  assign _zz__zz_when_Fp16Ops_l492_21 = _zz__zz_when_Fp16Ops_l492_21_1;
  assign _zz__zz_when_Fp16Ops_l492_21_2 = accum_fp_5[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_21_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_21_2};
  assign _zz__zz_result_raw_reg_5_4_1 = _zz__zz_result_raw_reg_5_4_2;
  assign _zz__zz_result_raw_reg_5_4 = _zz__zz_result_raw_reg_5_4_1[4:0];
  assign _zz__zz_result_raw_reg_5_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_raw_reg_5_4_3));
  assign _zz__zz_result_raw_reg_5_4_3 = _zz_when_Fp16Ops_l492_21[5:0];
  assign _zz__zz_result_raw_reg_5_9 = (_zz__zz_result_raw_reg_5_9_1 - 33'h000000001);
  assign _zz__zz_result_raw_reg_5_9_1 = (33'h000000001 <<< _zz_result_raw_reg_5_4);
  assign _zz__zz_result_raw_reg_5_10 = {1'd0, _zz_result_raw_reg_5_6};
  assign _zz__zz_result_raw_reg_5_10_2 = (_zz_result_raw_reg_5_7 && ((_zz_result_raw_reg_5_8 || _zz_result_raw_reg_5_9) || _zz_result_raw_reg_5_6[0]));
  assign _zz__zz_result_raw_reg_5_10_1 = {10'd0, _zz__zz_result_raw_reg_5_10_2};
  assign _zz__zz_when_Fp16Ops_l518_137 = _zz__zz_when_Fp16Ops_l518_137_1;
  assign _zz__zz_when_Fp16Ops_l518_137_2 = _zz_when_Fp16Ops_l518_136;
  assign _zz__zz_when_Fp16Ops_l518_137_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_137_2};
  assign _zz__zz_result_raw_reg_5 = _zz_when_Fp16Ops_l518_137[4 : 0];
  assign _zz__zz_when_Fp16Ops_l492_22 = _zz__zz_when_Fp16Ops_l492_22_1;
  assign _zz__zz_when_Fp16Ops_l492_22_2 = accum_fp_6[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_22_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_22_2};
  assign _zz__zz_result_raw_reg_6_4_1 = _zz__zz_result_raw_reg_6_4_2;
  assign _zz__zz_result_raw_reg_6_4 = _zz__zz_result_raw_reg_6_4_1[4:0];
  assign _zz__zz_result_raw_reg_6_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_raw_reg_6_4_3));
  assign _zz__zz_result_raw_reg_6_4_3 = _zz_when_Fp16Ops_l492_22[5:0];
  assign _zz__zz_result_raw_reg_6_9 = (_zz__zz_result_raw_reg_6_9_1 - 33'h000000001);
  assign _zz__zz_result_raw_reg_6_9_1 = (33'h000000001 <<< _zz_result_raw_reg_6_4);
  assign _zz__zz_result_raw_reg_6_10 = {1'd0, _zz_result_raw_reg_6_6};
  assign _zz__zz_result_raw_reg_6_10_2 = (_zz_result_raw_reg_6_7 && ((_zz_result_raw_reg_6_8 || _zz_result_raw_reg_6_9) || _zz_result_raw_reg_6_6[0]));
  assign _zz__zz_result_raw_reg_6_10_1 = {10'd0, _zz__zz_result_raw_reg_6_10_2};
  assign _zz__zz_when_Fp16Ops_l518_140 = _zz__zz_when_Fp16Ops_l518_140_1;
  assign _zz__zz_when_Fp16Ops_l518_140_2 = _zz_when_Fp16Ops_l518_139;
  assign _zz__zz_when_Fp16Ops_l518_140_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_140_2};
  assign _zz__zz_result_raw_reg_6 = _zz_when_Fp16Ops_l518_140[4 : 0];
  assign _zz__zz_when_Fp16Ops_l492_23 = _zz__zz_when_Fp16Ops_l492_23_1;
  assign _zz__zz_when_Fp16Ops_l492_23_2 = accum_fp_7[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_23_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_23_2};
  assign _zz__zz_result_raw_reg_7_4_1 = _zz__zz_result_raw_reg_7_4_2;
  assign _zz__zz_result_raw_reg_7_4 = _zz__zz_result_raw_reg_7_4_1[4:0];
  assign _zz__zz_result_raw_reg_7_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_raw_reg_7_4_3));
  assign _zz__zz_result_raw_reg_7_4_3 = _zz_when_Fp16Ops_l492_23[5:0];
  assign _zz__zz_result_raw_reg_7_9 = (_zz__zz_result_raw_reg_7_9_1 - 33'h000000001);
  assign _zz__zz_result_raw_reg_7_9_1 = (33'h000000001 <<< _zz_result_raw_reg_7_4);
  assign _zz__zz_result_raw_reg_7_10 = {1'd0, _zz_result_raw_reg_7_6};
  assign _zz__zz_result_raw_reg_7_10_2 = (_zz_result_raw_reg_7_7 && ((_zz_result_raw_reg_7_8 || _zz_result_raw_reg_7_9) || _zz_result_raw_reg_7_6[0]));
  assign _zz__zz_result_raw_reg_7_10_1 = {10'd0, _zz__zz_result_raw_reg_7_10_2};
  assign _zz__zz_when_Fp16Ops_l518_143 = _zz__zz_when_Fp16Ops_l518_143_1;
  assign _zz__zz_when_Fp16Ops_l518_143_2 = _zz_when_Fp16Ops_l518_142;
  assign _zz__zz_when_Fp16Ops_l518_143_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_143_2};
  assign _zz__zz_result_raw_reg_7 = _zz_when_Fp16Ops_l518_143[4 : 0];
  assign _zz__zz_when_Fp16Ops_l492_24 = _zz__zz_when_Fp16Ops_l492_24_1;
  assign _zz__zz_when_Fp16Ops_l492_24_2 = accum_fp_0[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_24_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_24_2};
  assign _zz__zz_result_fp16_reg_0_4_1 = _zz__zz_result_fp16_reg_0_4_2;
  assign _zz__zz_result_fp16_reg_0_4 = _zz__zz_result_fp16_reg_0_4_1[4:0];
  assign _zz__zz_result_fp16_reg_0_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_fp16_reg_0_4_3));
  assign _zz__zz_result_fp16_reg_0_4_3 = _zz_when_Fp16Ops_l492_24[5:0];
  assign _zz__zz_result_fp16_reg_0_9 = (_zz__zz_result_fp16_reg_0_9_1 - 33'h000000001);
  assign _zz__zz_result_fp16_reg_0_9_1 = (33'h000000001 <<< _zz_result_fp16_reg_0_4);
  assign _zz__zz_result_fp16_reg_0_10 = {1'd0, _zz_result_fp16_reg_0_6};
  assign _zz__zz_result_fp16_reg_0_10_2 = (_zz_result_fp16_reg_0_7 && ((_zz_result_fp16_reg_0_8 || _zz_result_fp16_reg_0_9) || _zz_result_fp16_reg_0_6[0]));
  assign _zz__zz_result_fp16_reg_0_10_1 = {10'd0, _zz__zz_result_fp16_reg_0_10_2};
  assign _zz__zz_when_Fp16Ops_l518_146 = _zz__zz_when_Fp16Ops_l518_146_1;
  assign _zz__zz_when_Fp16Ops_l518_146_2 = _zz_when_Fp16Ops_l518_145;
  assign _zz__zz_when_Fp16Ops_l518_146_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_146_2};
  assign _zz__zz_result_fp16_reg_0 = _zz_when_Fp16Ops_l518_146[4 : 0];
  assign _zz__zz_when_Fp16Ops_l492_25 = _zz__zz_when_Fp16Ops_l492_25_1;
  assign _zz__zz_when_Fp16Ops_l492_25_2 = accum_fp_1[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_25_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_25_2};
  assign _zz__zz_result_fp16_reg_1_4_1 = _zz__zz_result_fp16_reg_1_4_2;
  assign _zz__zz_result_fp16_reg_1_4 = _zz__zz_result_fp16_reg_1_4_1[4:0];
  assign _zz__zz_result_fp16_reg_1_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_fp16_reg_1_4_3));
  assign _zz__zz_result_fp16_reg_1_4_3 = _zz_when_Fp16Ops_l492_25[5:0];
  assign _zz__zz_result_fp16_reg_1_9 = (_zz__zz_result_fp16_reg_1_9_1 - 33'h000000001);
  assign _zz__zz_result_fp16_reg_1_9_1 = (33'h000000001 <<< _zz_result_fp16_reg_1_4);
  assign _zz__zz_result_fp16_reg_1_10 = {1'd0, _zz_result_fp16_reg_1_6};
  assign _zz__zz_result_fp16_reg_1_10_2 = (_zz_result_fp16_reg_1_7 && ((_zz_result_fp16_reg_1_8 || _zz_result_fp16_reg_1_9) || _zz_result_fp16_reg_1_6[0]));
  assign _zz__zz_result_fp16_reg_1_10_1 = {10'd0, _zz__zz_result_fp16_reg_1_10_2};
  assign _zz__zz_when_Fp16Ops_l518_149 = _zz__zz_when_Fp16Ops_l518_149_1;
  assign _zz__zz_when_Fp16Ops_l518_149_2 = _zz_when_Fp16Ops_l518_148;
  assign _zz__zz_when_Fp16Ops_l518_149_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_149_2};
  assign _zz__zz_result_fp16_reg_1 = _zz_when_Fp16Ops_l518_149[4 : 0];
  assign _zz__zz_when_Fp16Ops_l492_26 = _zz__zz_when_Fp16Ops_l492_26_1;
  assign _zz__zz_when_Fp16Ops_l492_26_2 = accum_fp_2[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_26_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_26_2};
  assign _zz__zz_result_fp16_reg_2_4_1 = _zz__zz_result_fp16_reg_2_4_2;
  assign _zz__zz_result_fp16_reg_2_4 = _zz__zz_result_fp16_reg_2_4_1[4:0];
  assign _zz__zz_result_fp16_reg_2_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_fp16_reg_2_4_3));
  assign _zz__zz_result_fp16_reg_2_4_3 = _zz_when_Fp16Ops_l492_26[5:0];
  assign _zz__zz_result_fp16_reg_2_9 = (_zz__zz_result_fp16_reg_2_9_1 - 33'h000000001);
  assign _zz__zz_result_fp16_reg_2_9_1 = (33'h000000001 <<< _zz_result_fp16_reg_2_4);
  assign _zz__zz_result_fp16_reg_2_10 = {1'd0, _zz_result_fp16_reg_2_6};
  assign _zz__zz_result_fp16_reg_2_10_2 = (_zz_result_fp16_reg_2_7 && ((_zz_result_fp16_reg_2_8 || _zz_result_fp16_reg_2_9) || _zz_result_fp16_reg_2_6[0]));
  assign _zz__zz_result_fp16_reg_2_10_1 = {10'd0, _zz__zz_result_fp16_reg_2_10_2};
  assign _zz__zz_when_Fp16Ops_l518_152 = _zz__zz_when_Fp16Ops_l518_152_1;
  assign _zz__zz_when_Fp16Ops_l518_152_2 = _zz_when_Fp16Ops_l518_151;
  assign _zz__zz_when_Fp16Ops_l518_152_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_152_2};
  assign _zz__zz_result_fp16_reg_2 = _zz_when_Fp16Ops_l518_152[4 : 0];
  assign _zz__zz_when_Fp16Ops_l492_27 = _zz__zz_when_Fp16Ops_l492_27_1;
  assign _zz__zz_when_Fp16Ops_l492_27_2 = accum_fp_3[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_27_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_27_2};
  assign _zz__zz_result_fp16_reg_3_4_1 = _zz__zz_result_fp16_reg_3_4_2;
  assign _zz__zz_result_fp16_reg_3_4 = _zz__zz_result_fp16_reg_3_4_1[4:0];
  assign _zz__zz_result_fp16_reg_3_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_fp16_reg_3_4_3));
  assign _zz__zz_result_fp16_reg_3_4_3 = _zz_when_Fp16Ops_l492_27[5:0];
  assign _zz__zz_result_fp16_reg_3_9 = (_zz__zz_result_fp16_reg_3_9_1 - 33'h000000001);
  assign _zz__zz_result_fp16_reg_3_9_1 = (33'h000000001 <<< _zz_result_fp16_reg_3_4);
  assign _zz__zz_result_fp16_reg_3_10 = {1'd0, _zz_result_fp16_reg_3_6};
  assign _zz__zz_result_fp16_reg_3_10_2 = (_zz_result_fp16_reg_3_7 && ((_zz_result_fp16_reg_3_8 || _zz_result_fp16_reg_3_9) || _zz_result_fp16_reg_3_6[0]));
  assign _zz__zz_result_fp16_reg_3_10_1 = {10'd0, _zz__zz_result_fp16_reg_3_10_2};
  assign _zz__zz_when_Fp16Ops_l518_155 = _zz__zz_when_Fp16Ops_l518_155_1;
  assign _zz__zz_when_Fp16Ops_l518_155_2 = _zz_when_Fp16Ops_l518_154;
  assign _zz__zz_when_Fp16Ops_l518_155_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_155_2};
  assign _zz__zz_result_fp16_reg_3 = _zz_when_Fp16Ops_l518_155[4 : 0];
  assign _zz__zz_when_Fp16Ops_l492_28 = _zz__zz_when_Fp16Ops_l492_28_1;
  assign _zz__zz_when_Fp16Ops_l492_28_2 = accum_fp_4[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_28_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_28_2};
  assign _zz__zz_result_fp16_reg_4_4_1 = _zz__zz_result_fp16_reg_4_4_2;
  assign _zz__zz_result_fp16_reg_4_4 = _zz__zz_result_fp16_reg_4_4_1[4:0];
  assign _zz__zz_result_fp16_reg_4_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_fp16_reg_4_4_3));
  assign _zz__zz_result_fp16_reg_4_4_3 = _zz_when_Fp16Ops_l492_28[5:0];
  assign _zz__zz_result_fp16_reg_4_9 = (_zz__zz_result_fp16_reg_4_9_1 - 33'h000000001);
  assign _zz__zz_result_fp16_reg_4_9_1 = (33'h000000001 <<< _zz_result_fp16_reg_4_4);
  assign _zz__zz_result_fp16_reg_4_10 = {1'd0, _zz_result_fp16_reg_4_6};
  assign _zz__zz_result_fp16_reg_4_10_2 = (_zz_result_fp16_reg_4_7 && ((_zz_result_fp16_reg_4_8 || _zz_result_fp16_reg_4_9) || _zz_result_fp16_reg_4_6[0]));
  assign _zz__zz_result_fp16_reg_4_10_1 = {10'd0, _zz__zz_result_fp16_reg_4_10_2};
  assign _zz__zz_when_Fp16Ops_l518_158 = _zz__zz_when_Fp16Ops_l518_158_1;
  assign _zz__zz_when_Fp16Ops_l518_158_2 = _zz_when_Fp16Ops_l518_157;
  assign _zz__zz_when_Fp16Ops_l518_158_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_158_2};
  assign _zz__zz_result_fp16_reg_4 = _zz_when_Fp16Ops_l518_158[4 : 0];
  assign _zz__zz_when_Fp16Ops_l492_29 = _zz__zz_when_Fp16Ops_l492_29_1;
  assign _zz__zz_when_Fp16Ops_l492_29_2 = accum_fp_5[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_29_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_29_2};
  assign _zz__zz_result_fp16_reg_5_4_1 = _zz__zz_result_fp16_reg_5_4_2;
  assign _zz__zz_result_fp16_reg_5_4 = _zz__zz_result_fp16_reg_5_4_1[4:0];
  assign _zz__zz_result_fp16_reg_5_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_fp16_reg_5_4_3));
  assign _zz__zz_result_fp16_reg_5_4_3 = _zz_when_Fp16Ops_l492_29[5:0];
  assign _zz__zz_result_fp16_reg_5_9 = (_zz__zz_result_fp16_reg_5_9_1 - 33'h000000001);
  assign _zz__zz_result_fp16_reg_5_9_1 = (33'h000000001 <<< _zz_result_fp16_reg_5_4);
  assign _zz__zz_result_fp16_reg_5_10 = {1'd0, _zz_result_fp16_reg_5_6};
  assign _zz__zz_result_fp16_reg_5_10_2 = (_zz_result_fp16_reg_5_7 && ((_zz_result_fp16_reg_5_8 || _zz_result_fp16_reg_5_9) || _zz_result_fp16_reg_5_6[0]));
  assign _zz__zz_result_fp16_reg_5_10_1 = {10'd0, _zz__zz_result_fp16_reg_5_10_2};
  assign _zz__zz_when_Fp16Ops_l518_161 = _zz__zz_when_Fp16Ops_l518_161_1;
  assign _zz__zz_when_Fp16Ops_l518_161_2 = _zz_when_Fp16Ops_l518_160;
  assign _zz__zz_when_Fp16Ops_l518_161_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_161_2};
  assign _zz__zz_result_fp16_reg_5 = _zz_when_Fp16Ops_l518_161[4 : 0];
  assign _zz__zz_when_Fp16Ops_l492_30 = _zz__zz_when_Fp16Ops_l492_30_1;
  assign _zz__zz_when_Fp16Ops_l492_30_2 = accum_fp_6[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_30_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_30_2};
  assign _zz__zz_result_fp16_reg_6_4_1 = _zz__zz_result_fp16_reg_6_4_2;
  assign _zz__zz_result_fp16_reg_6_4 = _zz__zz_result_fp16_reg_6_4_1[4:0];
  assign _zz__zz_result_fp16_reg_6_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_fp16_reg_6_4_3));
  assign _zz__zz_result_fp16_reg_6_4_3 = _zz_when_Fp16Ops_l492_30[5:0];
  assign _zz__zz_result_fp16_reg_6_9 = (_zz__zz_result_fp16_reg_6_9_1 - 33'h000000001);
  assign _zz__zz_result_fp16_reg_6_9_1 = (33'h000000001 <<< _zz_result_fp16_reg_6_4);
  assign _zz__zz_result_fp16_reg_6_10 = {1'd0, _zz_result_fp16_reg_6_6};
  assign _zz__zz_result_fp16_reg_6_10_2 = (_zz_result_fp16_reg_6_7 && ((_zz_result_fp16_reg_6_8 || _zz_result_fp16_reg_6_9) || _zz_result_fp16_reg_6_6[0]));
  assign _zz__zz_result_fp16_reg_6_10_1 = {10'd0, _zz__zz_result_fp16_reg_6_10_2};
  assign _zz__zz_when_Fp16Ops_l518_164 = _zz__zz_when_Fp16Ops_l518_164_1;
  assign _zz__zz_when_Fp16Ops_l518_164_2 = _zz_when_Fp16Ops_l518_163;
  assign _zz__zz_when_Fp16Ops_l518_164_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_164_2};
  assign _zz__zz_result_fp16_reg_6 = _zz_when_Fp16Ops_l518_164[4 : 0];
  assign _zz__zz_when_Fp16Ops_l492_31 = _zz__zz_when_Fp16Ops_l492_31_1;
  assign _zz__zz_when_Fp16Ops_l492_31_2 = accum_fp_7[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_31_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_31_2};
  assign _zz__zz_result_fp16_reg_7_4_1 = _zz__zz_result_fp16_reg_7_4_2;
  assign _zz__zz_result_fp16_reg_7_4 = _zz__zz_result_fp16_reg_7_4_1[4:0];
  assign _zz__zz_result_fp16_reg_7_4_2 = ($signed(6'h0e) - $signed(_zz__zz_result_fp16_reg_7_4_3));
  assign _zz__zz_result_fp16_reg_7_4_3 = _zz_when_Fp16Ops_l492_31[5:0];
  assign _zz__zz_result_fp16_reg_7_9 = (_zz__zz_result_fp16_reg_7_9_1 - 33'h000000001);
  assign _zz__zz_result_fp16_reg_7_9_1 = (33'h000000001 <<< _zz_result_fp16_reg_7_4);
  assign _zz__zz_result_fp16_reg_7_10 = {1'd0, _zz_result_fp16_reg_7_6};
  assign _zz__zz_result_fp16_reg_7_10_2 = (_zz_result_fp16_reg_7_7 && ((_zz_result_fp16_reg_7_8 || _zz_result_fp16_reg_7_9) || _zz_result_fp16_reg_7_6[0]));
  assign _zz__zz_result_fp16_reg_7_10_1 = {10'd0, _zz__zz_result_fp16_reg_7_10_2};
  assign _zz__zz_when_Fp16Ops_l518_167 = _zz__zz_when_Fp16Ops_l518_167_1;
  assign _zz__zz_when_Fp16Ops_l518_167_2 = _zz_when_Fp16Ops_l518_166;
  assign _zz__zz_when_Fp16Ops_l518_167_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_167_2};
  assign _zz__zz_result_fp16_reg_7 = _zz_when_Fp16Ops_l518_167[4 : 0];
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
  assign _zz_when_Fp16Ops_l565_1 = _zz_when_Fp16Ops_l230[15];
  assign _zz_when_Fp16Ops_l230_3 = _zz_when_Fp16Ops_l230[14 : 10];
  assign _zz_when_Fp16Ops_l231 = _zz_when_Fp16Ops_l230[9 : 0];
  assign when_Fp16Ops_l230 = (_zz_when_Fp16Ops_l230_3 == 5'h0);
  assign when_Fp16Ops_l231 = (_zz_when_Fp16Ops_l231 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230) begin
      if(when_Fp16Ops_l231) begin
        _zz_when_Fp16Ops_l565 = {_zz_when_Fp16Ops_l565_1,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565 = {{_zz_when_Fp16Ops_l565_1,_zz__zz_when_Fp16Ops_l565},{_zz__zz_when_Fp16Ops_l565_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243) begin
        _zz_when_Fp16Ops_l565 = {{{_zz_when_Fp16Ops_l565_1,8'hff},_zz_when_Fp16Ops_l231},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565 = {{{_zz_when_Fp16Ops_l565_1,_zz__zz_when_Fp16Ops_l565_6},_zz_when_Fp16Ops_l231},13'h0};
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
      _zz_when_Fp16Ops_l565_2 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_1) begin
        _zz_when_Fp16Ops_l565_2 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_1) begin
          _zz_when_Fp16Ops_l565_2 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_1) begin
            _zz_when_Fp16Ops_l565_2 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_2 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_1 = _zz_when_Fp16Ops_l90_14[2];
  assign when_Fp16Ops_l94_1 = _zz_when_Fp16Ops_l90_14[1];
  assign when_Fp16Ops_l96_1 = _zz_when_Fp16Ops_l90_14[0];
  assign _zz_when_Fp16Ops_l565_3 = (_zz_when_Fp16Ops_l90_13 ? _zz__zz_when_Fp16Ops_l565_3 : _zz__zz_when_Fp16Ops_l565_3_2);
  assign _zz_when_Fp16Ops_l565_4 = (_zz__zz_when_Fp16Ops_l565_4 + 5'h01);
  assign when_Fp16Ops_l243 = (_zz_when_Fp16Ops_l230_3 == 5'h1f);
  assign _zz_when_Fp16Ops_l565_6 = scale_regs_0[15];
  assign _zz_when_Fp16Ops_l230_4 = scale_regs_0[14 : 10];
  assign _zz_when_Fp16Ops_l231_1 = scale_regs_0[9 : 0];
  assign when_Fp16Ops_l230_1 = (_zz_when_Fp16Ops_l230_4 == 5'h0);
  assign when_Fp16Ops_l231_1 = (_zz_when_Fp16Ops_l231_1 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_1) begin
      if(when_Fp16Ops_l231_1) begin
        _zz_when_Fp16Ops_l565_5 = {_zz_when_Fp16Ops_l565_6,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_5 = {{_zz_when_Fp16Ops_l565_6,_zz__zz_when_Fp16Ops_l565_5_1},{_zz__zz_when_Fp16Ops_l565_5_3[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_1) begin
        _zz_when_Fp16Ops_l565_5 = {{{_zz_when_Fp16Ops_l565_6,8'hff},_zz_when_Fp16Ops_l231_1},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_5 = {{{_zz_when_Fp16Ops_l565_6,_zz__zz_when_Fp16Ops_l565_5_5},_zz_when_Fp16Ops_l231_1},13'h0};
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
      _zz_when_Fp16Ops_l565_7 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_2) begin
        _zz_when_Fp16Ops_l565_7 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_2) begin
          _zz_when_Fp16Ops_l565_7 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_2) begin
            _zz_when_Fp16Ops_l565_7 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_7 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_2 = _zz_when_Fp16Ops_l90_21[2];
  assign when_Fp16Ops_l94_2 = _zz_when_Fp16Ops_l90_21[1];
  assign when_Fp16Ops_l96_2 = _zz_when_Fp16Ops_l90_21[0];
  assign _zz_when_Fp16Ops_l565_8 = (_zz_when_Fp16Ops_l90_20 ? _zz__zz_when_Fp16Ops_l565_8 : _zz__zz_when_Fp16Ops_l565_8_2);
  assign _zz_when_Fp16Ops_l565_9 = (_zz__zz_when_Fp16Ops_l565_9 + 5'h01);
  assign when_Fp16Ops_l243_1 = (_zz_when_Fp16Ops_l230_4 == 5'h1f);
  assign _zz_when_Fp16Ops_l515_1 = (_zz_when_Fp16Ops_l565[31] ^ _zz_when_Fp16Ops_l565_5[31]);
  assign when_Fp16Ops_l565 = (((_zz_when_Fp16Ops_l565[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l565_5[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_5[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l565) begin
      _zz_when_Fp16Ops_l515 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l567) begin
        _zz_when_Fp16Ops_l515 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l569) begin
          _zz_when_Fp16Ops_l515 = {{_zz_when_Fp16Ops_l515_1,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l571) begin
            _zz_when_Fp16Ops_l515 = {_zz_when_Fp16Ops_l515_1,31'h0};
          end else begin
            if(when_Fp16Ops_l603) begin
              _zz_when_Fp16Ops_l515 = {{_zz_when_Fp16Ops_l515_1,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l605) begin
                _zz_when_Fp16Ops_l515 = {_zz_when_Fp16Ops_l515_1,31'h0};
              end else begin
                _zz_when_Fp16Ops_l515 = {{_zz_when_Fp16Ops_l515_1,_zz__zz_when_Fp16Ops_l515},_zz_when_Fp16Ops_l515_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l587 = ({1'b1,_zz_when_Fp16Ops_l565[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l565_5[22 : 0]});
  assign when_Fp16Ops_l587 = _zz_when_Fp16Ops_l587[47];
  always @(*) begin
    if(when_Fp16Ops_l587) begin
      _zz_when_Fp16Ops_l600 = _zz_when_Fp16Ops_l587[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l600 = _zz_when_Fp16Ops_l587[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l587) begin
      _zz_when_Fp16Ops_l600_1 = _zz_when_Fp16Ops_l587[23];
    end else begin
      _zz_when_Fp16Ops_l600_1 = _zz_when_Fp16Ops_l587[22];
    end
  end

  assign _zz_when_Fp16Ops_l600_2 = (_zz__zz_when_Fp16Ops_l600_2 + _zz__zz_when_Fp16Ops_l600_2_1);
  assign when_Fp16Ops_l600 = _zz_when_Fp16Ops_l600_2[23];
  assign _zz_when_Fp16Ops_l603 = ($signed(_zz__zz_when_Fp16Ops_l603) + $signed(_zz__zz_when_Fp16Ops_l603_12));
  always @(*) begin
    if(when_Fp16Ops_l600) begin
      _zz_when_Fp16Ops_l515_2 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l515_2 = _zz_when_Fp16Ops_l600_2[22 : 0];
    end
  end

  assign when_Fp16Ops_l603 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l603));
  assign when_Fp16Ops_l605 = ($signed(_zz_when_Fp16Ops_l603) <= $signed(10'h0));
  assign when_Fp16Ops_l567 = ((((_zz_when_Fp16Ops_l565[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l565_5[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l565[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l565_5[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_5[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l569 = (((_zz_when_Fp16Ops_l565[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l565_5[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_5[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l571 = ((_zz_when_Fp16Ops_l565[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l565_5[30 : 0] == 31'h0));
  assign _zz_dequant_fp16_0_1 = _zz_when_Fp16Ops_l515[31];
  assign _zz_dequant_fp16_0_2 = {1'b1,_zz_when_Fp16Ops_l515[22 : 0]};
  assign _zz_when_Fp16Ops_l492 = ($signed(_zz__zz_when_Fp16Ops_l492) - $signed(10'h070));
  assign when_Fp16Ops_l492 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492));
  assign when_Fp16Ops_l480 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492)) && ($signed(_zz_when_Fp16Ops_l492) < $signed(10'h01f)));
  assign when_Fp16Ops_l486 = (($signed(_zz_when_Fp16Ops_l492) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492)));
  assign _zz_dequant_fp16_0_3 = {8'h0,_zz_dequant_fp16_0_2};
  assign _zz_dequant_fp16_0_4 = (_zz__zz_dequant_fp16_0_4 - 5'h02);
  assign _zz_dequant_fp16_0_5 = (_zz_dequant_fp16_0_3 >>> _zz_dequant_fp16_0_4);
  always @(*) begin
    if(when_Fp16Ops_l480) begin
      _zz_dequant_fp16_0_6 = _zz_dequant_fp16_0_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486) begin
        _zz_dequant_fp16_0_6 = _zz_dequant_fp16_0_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492) begin
          _zz_dequant_fp16_0_6 = 10'h0;
        end else begin
          _zz_dequant_fp16_0_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480) begin
      _zz_dequant_fp16_0_7 = _zz_dequant_fp16_0_2[12];
    end else begin
      if(when_Fp16Ops_l486) begin
        _zz_dequant_fp16_0_7 = _zz_dequant_fp16_0_5[1];
      end else begin
        if(when_Fp16Ops_l492) begin
          _zz_dequant_fp16_0_7 = 1'b0;
        end else begin
          _zz_dequant_fp16_0_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480) begin
      _zz_dequant_fp16_0_8 = _zz_dequant_fp16_0_2[11];
    end else begin
      if(when_Fp16Ops_l486) begin
        _zz_dequant_fp16_0_8 = _zz_dequant_fp16_0_5[0];
      end else begin
        if(when_Fp16Ops_l492) begin
          _zz_dequant_fp16_0_8 = 1'b0;
        end else begin
          _zz_dequant_fp16_0_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480) begin
      _zz_dequant_fp16_0_9 = (|_zz_dequant_fp16_0_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486) begin
        _zz_dequant_fp16_0_9 = (|(_zz_dequant_fp16_0_3 & _zz__zz_dequant_fp16_0_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492) begin
          _zz_dequant_fp16_0_9 = 1'b0;
        end else begin
          _zz_dequant_fp16_0_9 = (|_zz_dequant_fp16_0_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480) begin
      _zz_when_Fp16Ops_l518 = _zz_when_Fp16Ops_l492;
    end else begin
      if(when_Fp16Ops_l486) begin
        _zz_when_Fp16Ops_l518 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492) begin
          _zz_when_Fp16Ops_l518 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518 = 10'h0;
        end
      end
    end
  end

  assign _zz_dequant_fp16_0_10 = (_zz__zz_dequant_fp16_0_10 + _zz__zz_dequant_fp16_0_10_1);
  assign _zz_when_Fp16Ops_l518_1 = _zz_dequant_fp16_0_10[10];
  assign _zz_when_Fp16Ops_l518_2 = ($signed(_zz_when_Fp16Ops_l518) + $signed(_zz__zz_when_Fp16Ops_l518_2));
  assign _zz_dequant_fp16_0_11 = (_zz_when_Fp16Ops_l518_1 ? 10'h0 : _zz_dequant_fp16_0_10[9 : 0]);
  assign when_Fp16Ops_l515 = ((_zz_when_Fp16Ops_l515[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515) begin
      _zz_dequant_fp16_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516) begin
        _zz_dequant_fp16_0 = {{_zz_dequant_fp16_0_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517) begin
          _zz_dequant_fp16_0 = {_zz_dequant_fp16_0_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518) begin
            _zz_dequant_fp16_0 = {{_zz_dequant_fp16_0_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519) begin
              _zz_dequant_fp16_0 = {{_zz_dequant_fp16_0_1,5'h0},_zz_dequant_fp16_0_11};
            end else begin
              if(when_Fp16Ops_l520) begin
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

  assign when_Fp16Ops_l516 = ((_zz_when_Fp16Ops_l515[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517 = (_zz_when_Fp16Ops_l515[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_2));
  assign when_Fp16Ops_l519 = ($signed(_zz_when_Fp16Ops_l518_2) == $signed(10'h0));
  assign when_Fp16Ops_l520 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_2));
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
  assign _zz_when_Fp16Ops_l565_11 = _zz_when_Fp16Ops_l230_5[15];
  assign _zz_when_Fp16Ops_l230_8 = _zz_when_Fp16Ops_l230_5[14 : 10];
  assign _zz_when_Fp16Ops_l231_2 = _zz_when_Fp16Ops_l230_5[9 : 0];
  assign when_Fp16Ops_l230_2 = (_zz_when_Fp16Ops_l230_8 == 5'h0);
  assign when_Fp16Ops_l231_2 = (_zz_when_Fp16Ops_l231_2 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_2) begin
      if(when_Fp16Ops_l231_2) begin
        _zz_when_Fp16Ops_l565_10 = {_zz_when_Fp16Ops_l565_11,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_10 = {{_zz_when_Fp16Ops_l565_11,_zz__zz_when_Fp16Ops_l565_10},{_zz__zz_when_Fp16Ops_l565_10_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_2) begin
        _zz_when_Fp16Ops_l565_10 = {{{_zz_when_Fp16Ops_l565_11,8'hff},_zz_when_Fp16Ops_l231_2},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_10 = {{{_zz_when_Fp16Ops_l565_11,_zz__zz_when_Fp16Ops_l565_10_4},_zz_when_Fp16Ops_l231_2},13'h0};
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
      _zz_when_Fp16Ops_l565_12 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_4) begin
        _zz_when_Fp16Ops_l565_12 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_4) begin
          _zz_when_Fp16Ops_l565_12 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_4) begin
            _zz_when_Fp16Ops_l565_12 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_12 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_4 = _zz_when_Fp16Ops_l90_36[2];
  assign when_Fp16Ops_l94_4 = _zz_when_Fp16Ops_l90_36[1];
  assign when_Fp16Ops_l96_4 = _zz_when_Fp16Ops_l90_36[0];
  assign _zz_when_Fp16Ops_l565_13 = (_zz_when_Fp16Ops_l90_35 ? _zz__zz_when_Fp16Ops_l565_13 : _zz__zz_when_Fp16Ops_l565_13_2);
  assign _zz_when_Fp16Ops_l565_14 = (_zz__zz_when_Fp16Ops_l565_14 + 5'h01);
  assign when_Fp16Ops_l243_2 = (_zz_when_Fp16Ops_l230_8 == 5'h1f);
  assign _zz_when_Fp16Ops_l565_16 = scale_regs_1[15];
  assign _zz_when_Fp16Ops_l230_9 = scale_regs_1[14 : 10];
  assign _zz_when_Fp16Ops_l231_3 = scale_regs_1[9 : 0];
  assign when_Fp16Ops_l230_3 = (_zz_when_Fp16Ops_l230_9 == 5'h0);
  assign when_Fp16Ops_l231_3 = (_zz_when_Fp16Ops_l231_3 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_3) begin
      if(when_Fp16Ops_l231_3) begin
        _zz_when_Fp16Ops_l565_15 = {_zz_when_Fp16Ops_l565_16,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_15 = {{_zz_when_Fp16Ops_l565_16,_zz__zz_when_Fp16Ops_l565_15},{_zz__zz_when_Fp16Ops_l565_15_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_3) begin
        _zz_when_Fp16Ops_l565_15 = {{{_zz_when_Fp16Ops_l565_16,8'hff},_zz_when_Fp16Ops_l231_3},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_15 = {{{_zz_when_Fp16Ops_l565_16,_zz__zz_when_Fp16Ops_l565_15_4},_zz_when_Fp16Ops_l231_3},13'h0};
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
      _zz_when_Fp16Ops_l565_17 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_5) begin
        _zz_when_Fp16Ops_l565_17 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_5) begin
          _zz_when_Fp16Ops_l565_17 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_5) begin
            _zz_when_Fp16Ops_l565_17 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_17 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_5 = _zz_when_Fp16Ops_l90_43[2];
  assign when_Fp16Ops_l94_5 = _zz_when_Fp16Ops_l90_43[1];
  assign when_Fp16Ops_l96_5 = _zz_when_Fp16Ops_l90_43[0];
  assign _zz_when_Fp16Ops_l565_18 = (_zz_when_Fp16Ops_l90_42 ? _zz__zz_when_Fp16Ops_l565_18 : _zz__zz_when_Fp16Ops_l565_18_2);
  assign _zz_when_Fp16Ops_l565_19 = (_zz__zz_when_Fp16Ops_l565_19 + 5'h01);
  assign when_Fp16Ops_l243_3 = (_zz_when_Fp16Ops_l230_9 == 5'h1f);
  assign _zz_when_Fp16Ops_l515_4 = (_zz_when_Fp16Ops_l565_10[31] ^ _zz_when_Fp16Ops_l565_15[31]);
  assign when_Fp16Ops_l565_1 = (((_zz_when_Fp16Ops_l565_10[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_10[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l565_15[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_15[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l565_1) begin
      _zz_when_Fp16Ops_l515_3 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l567_1) begin
        _zz_when_Fp16Ops_l515_3 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l569_1) begin
          _zz_when_Fp16Ops_l515_3 = {{_zz_when_Fp16Ops_l515_4,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l571_1) begin
            _zz_when_Fp16Ops_l515_3 = {_zz_when_Fp16Ops_l515_4,31'h0};
          end else begin
            if(when_Fp16Ops_l603_1) begin
              _zz_when_Fp16Ops_l515_3 = {{_zz_when_Fp16Ops_l515_4,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l605_1) begin
                _zz_when_Fp16Ops_l515_3 = {_zz_when_Fp16Ops_l515_4,31'h0};
              end else begin
                _zz_when_Fp16Ops_l515_3 = {{_zz_when_Fp16Ops_l515_4,_zz__zz_when_Fp16Ops_l515_3},_zz_when_Fp16Ops_l515_5};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l587_1 = ({1'b1,_zz_when_Fp16Ops_l565_10[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l565_15[22 : 0]});
  assign when_Fp16Ops_l587_1 = _zz_when_Fp16Ops_l587_1[47];
  always @(*) begin
    if(when_Fp16Ops_l587_1) begin
      _zz_when_Fp16Ops_l600_3 = _zz_when_Fp16Ops_l587_1[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l600_3 = _zz_when_Fp16Ops_l587_1[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l587_1) begin
      _zz_when_Fp16Ops_l600_4 = _zz_when_Fp16Ops_l587_1[23];
    end else begin
      _zz_when_Fp16Ops_l600_4 = _zz_when_Fp16Ops_l587_1[22];
    end
  end

  assign _zz_when_Fp16Ops_l600_5 = (_zz__zz_when_Fp16Ops_l600_5 + _zz__zz_when_Fp16Ops_l600_5_1);
  assign when_Fp16Ops_l600_1 = _zz_when_Fp16Ops_l600_5[23];
  assign _zz_when_Fp16Ops_l603_1 = ($signed(_zz__zz_when_Fp16Ops_l603_1_1) + $signed(_zz__zz_when_Fp16Ops_l603_1_13));
  always @(*) begin
    if(when_Fp16Ops_l600_1) begin
      _zz_when_Fp16Ops_l515_5 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l515_5 = _zz_when_Fp16Ops_l600_5[22 : 0];
    end
  end

  assign when_Fp16Ops_l603_1 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l603_1));
  assign when_Fp16Ops_l605_1 = ($signed(_zz_when_Fp16Ops_l603_1) <= $signed(10'h0));
  assign when_Fp16Ops_l567_1 = ((((_zz_when_Fp16Ops_l565_10[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_10[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l565_15[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l565_10[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l565_15[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_15[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l569_1 = (((_zz_when_Fp16Ops_l565_10[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_10[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l565_15[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_15[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l571_1 = ((_zz_when_Fp16Ops_l565_10[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l565_15[30 : 0] == 31'h0));
  assign _zz_dequant_fp16_1_1 = _zz_when_Fp16Ops_l515_3[31];
  assign _zz_dequant_fp16_1_2 = {1'b1,_zz_when_Fp16Ops_l515_3[22 : 0]};
  assign _zz_when_Fp16Ops_l492_1 = ($signed(_zz__zz_when_Fp16Ops_l492_1_1) - $signed(10'h070));
  assign when_Fp16Ops_l492_1 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_1));
  assign when_Fp16Ops_l480_1 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_1)) && ($signed(_zz_when_Fp16Ops_l492_1) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_1 = (($signed(_zz_when_Fp16Ops_l492_1) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_1)));
  assign _zz_dequant_fp16_1_3 = {8'h0,_zz_dequant_fp16_1_2};
  assign _zz_dequant_fp16_1_4 = (_zz__zz_dequant_fp16_1_4 - 5'h02);
  assign _zz_dequant_fp16_1_5 = (_zz_dequant_fp16_1_3 >>> _zz_dequant_fp16_1_4);
  always @(*) begin
    if(when_Fp16Ops_l480_1) begin
      _zz_dequant_fp16_1_6 = _zz_dequant_fp16_1_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_1) begin
        _zz_dequant_fp16_1_6 = _zz_dequant_fp16_1_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_1) begin
          _zz_dequant_fp16_1_6 = 10'h0;
        end else begin
          _zz_dequant_fp16_1_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_1) begin
      _zz_dequant_fp16_1_7 = _zz_dequant_fp16_1_2[12];
    end else begin
      if(when_Fp16Ops_l486_1) begin
        _zz_dequant_fp16_1_7 = _zz_dequant_fp16_1_5[1];
      end else begin
        if(when_Fp16Ops_l492_1) begin
          _zz_dequant_fp16_1_7 = 1'b0;
        end else begin
          _zz_dequant_fp16_1_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_1) begin
      _zz_dequant_fp16_1_8 = _zz_dequant_fp16_1_2[11];
    end else begin
      if(when_Fp16Ops_l486_1) begin
        _zz_dequant_fp16_1_8 = _zz_dequant_fp16_1_5[0];
      end else begin
        if(when_Fp16Ops_l492_1) begin
          _zz_dequant_fp16_1_8 = 1'b0;
        end else begin
          _zz_dequant_fp16_1_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_1) begin
      _zz_dequant_fp16_1_9 = (|_zz_dequant_fp16_1_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_1) begin
        _zz_dequant_fp16_1_9 = (|(_zz_dequant_fp16_1_3 & _zz__zz_dequant_fp16_1_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_1) begin
          _zz_dequant_fp16_1_9 = 1'b0;
        end else begin
          _zz_dequant_fp16_1_9 = (|_zz_dequant_fp16_1_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_1) begin
      _zz_when_Fp16Ops_l518_3 = _zz_when_Fp16Ops_l492_1;
    end else begin
      if(when_Fp16Ops_l486_1) begin
        _zz_when_Fp16Ops_l518_3 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_1) begin
          _zz_when_Fp16Ops_l518_3 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_3 = 10'h0;
        end
      end
    end
  end

  assign _zz_dequant_fp16_1_10 = (_zz__zz_dequant_fp16_1_10 + _zz__zz_dequant_fp16_1_10_1);
  assign _zz_when_Fp16Ops_l518_4 = _zz_dequant_fp16_1_10[10];
  assign _zz_when_Fp16Ops_l518_5 = ($signed(_zz_when_Fp16Ops_l518_3) + $signed(_zz__zz_when_Fp16Ops_l518_5));
  assign _zz_dequant_fp16_1_11 = (_zz_when_Fp16Ops_l518_4 ? 10'h0 : _zz_dequant_fp16_1_10[9 : 0]);
  assign when_Fp16Ops_l515_1 = ((_zz_when_Fp16Ops_l515_3[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_3[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_1) begin
      _zz_dequant_fp16_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_1) begin
        _zz_dequant_fp16_1 = {{_zz_dequant_fp16_1_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_1) begin
          _zz_dequant_fp16_1 = {_zz_dequant_fp16_1_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518_1) begin
            _zz_dequant_fp16_1 = {{_zz_dequant_fp16_1_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_1) begin
              _zz_dequant_fp16_1 = {{_zz_dequant_fp16_1_1,5'h0},_zz_dequant_fp16_1_11};
            end else begin
              if(when_Fp16Ops_l520_1) begin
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

  assign when_Fp16Ops_l516_1 = ((_zz_when_Fp16Ops_l515_3[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_3[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_1 = (_zz_when_Fp16Ops_l515_3[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_1 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_5));
  assign when_Fp16Ops_l519_1 = ($signed(_zz_when_Fp16Ops_l518_5) == $signed(10'h0));
  assign when_Fp16Ops_l520_1 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_5));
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
  assign _zz_when_Fp16Ops_l565_21 = _zz_when_Fp16Ops_l230_10[15];
  assign _zz_when_Fp16Ops_l230_13 = _zz_when_Fp16Ops_l230_10[14 : 10];
  assign _zz_when_Fp16Ops_l231_4 = _zz_when_Fp16Ops_l230_10[9 : 0];
  assign when_Fp16Ops_l230_4 = (_zz_when_Fp16Ops_l230_13 == 5'h0);
  assign when_Fp16Ops_l231_4 = (_zz_when_Fp16Ops_l231_4 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_4) begin
      if(when_Fp16Ops_l231_4) begin
        _zz_when_Fp16Ops_l565_20 = {_zz_when_Fp16Ops_l565_21,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_20 = {{_zz_when_Fp16Ops_l565_21,_zz__zz_when_Fp16Ops_l565_20},{_zz__zz_when_Fp16Ops_l565_20_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_4) begin
        _zz_when_Fp16Ops_l565_20 = {{{_zz_when_Fp16Ops_l565_21,8'hff},_zz_when_Fp16Ops_l231_4},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_20 = {{{_zz_when_Fp16Ops_l565_21,_zz__zz_when_Fp16Ops_l565_20_4},_zz_when_Fp16Ops_l231_4},13'h0};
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
      _zz_when_Fp16Ops_l565_22 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_7) begin
        _zz_when_Fp16Ops_l565_22 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_7) begin
          _zz_when_Fp16Ops_l565_22 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_7) begin
            _zz_when_Fp16Ops_l565_22 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_22 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_7 = _zz_when_Fp16Ops_l90_58[2];
  assign when_Fp16Ops_l94_7 = _zz_when_Fp16Ops_l90_58[1];
  assign when_Fp16Ops_l96_7 = _zz_when_Fp16Ops_l90_58[0];
  assign _zz_when_Fp16Ops_l565_23 = (_zz_when_Fp16Ops_l90_57 ? _zz__zz_when_Fp16Ops_l565_23 : _zz__zz_when_Fp16Ops_l565_23_2);
  assign _zz_when_Fp16Ops_l565_24 = (_zz__zz_when_Fp16Ops_l565_24 + 5'h01);
  assign when_Fp16Ops_l243_4 = (_zz_when_Fp16Ops_l230_13 == 5'h1f);
  assign _zz_when_Fp16Ops_l565_26 = scale_regs_2[15];
  assign _zz_when_Fp16Ops_l230_14 = scale_regs_2[14 : 10];
  assign _zz_when_Fp16Ops_l231_5 = scale_regs_2[9 : 0];
  assign when_Fp16Ops_l230_5 = (_zz_when_Fp16Ops_l230_14 == 5'h0);
  assign when_Fp16Ops_l231_5 = (_zz_when_Fp16Ops_l231_5 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_5) begin
      if(when_Fp16Ops_l231_5) begin
        _zz_when_Fp16Ops_l565_25 = {_zz_when_Fp16Ops_l565_26,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_25 = {{_zz_when_Fp16Ops_l565_26,_zz__zz_when_Fp16Ops_l565_25},{_zz__zz_when_Fp16Ops_l565_25_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_5) begin
        _zz_when_Fp16Ops_l565_25 = {{{_zz_when_Fp16Ops_l565_26,8'hff},_zz_when_Fp16Ops_l231_5},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_25 = {{{_zz_when_Fp16Ops_l565_26,_zz__zz_when_Fp16Ops_l565_25_4},_zz_when_Fp16Ops_l231_5},13'h0};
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
      _zz_when_Fp16Ops_l565_27 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_8) begin
        _zz_when_Fp16Ops_l565_27 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_8) begin
          _zz_when_Fp16Ops_l565_27 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_8) begin
            _zz_when_Fp16Ops_l565_27 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_27 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_8 = _zz_when_Fp16Ops_l90_65[2];
  assign when_Fp16Ops_l94_8 = _zz_when_Fp16Ops_l90_65[1];
  assign when_Fp16Ops_l96_8 = _zz_when_Fp16Ops_l90_65[0];
  assign _zz_when_Fp16Ops_l565_28 = (_zz_when_Fp16Ops_l90_64 ? _zz__zz_when_Fp16Ops_l565_28 : _zz__zz_when_Fp16Ops_l565_28_2);
  assign _zz_when_Fp16Ops_l565_29 = (_zz__zz_when_Fp16Ops_l565_29 + 5'h01);
  assign when_Fp16Ops_l243_5 = (_zz_when_Fp16Ops_l230_14 == 5'h1f);
  assign _zz_when_Fp16Ops_l515_7 = (_zz_when_Fp16Ops_l565_20[31] ^ _zz_when_Fp16Ops_l565_25[31]);
  assign when_Fp16Ops_l565_2 = (((_zz_when_Fp16Ops_l565_20[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_20[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l565_25[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_25[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l565_2) begin
      _zz_when_Fp16Ops_l515_6 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l567_2) begin
        _zz_when_Fp16Ops_l515_6 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l569_2) begin
          _zz_when_Fp16Ops_l515_6 = {{_zz_when_Fp16Ops_l515_7,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l571_2) begin
            _zz_when_Fp16Ops_l515_6 = {_zz_when_Fp16Ops_l515_7,31'h0};
          end else begin
            if(when_Fp16Ops_l603_2) begin
              _zz_when_Fp16Ops_l515_6 = {{_zz_when_Fp16Ops_l515_7,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l605_2) begin
                _zz_when_Fp16Ops_l515_6 = {_zz_when_Fp16Ops_l515_7,31'h0};
              end else begin
                _zz_when_Fp16Ops_l515_6 = {{_zz_when_Fp16Ops_l515_7,_zz__zz_when_Fp16Ops_l515_6},_zz_when_Fp16Ops_l515_8};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l587_2 = ({1'b1,_zz_when_Fp16Ops_l565_20[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l565_25[22 : 0]});
  assign when_Fp16Ops_l587_2 = _zz_when_Fp16Ops_l587_2[47];
  always @(*) begin
    if(when_Fp16Ops_l587_2) begin
      _zz_when_Fp16Ops_l600_6 = _zz_when_Fp16Ops_l587_2[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l600_6 = _zz_when_Fp16Ops_l587_2[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l587_2) begin
      _zz_when_Fp16Ops_l600_7 = _zz_when_Fp16Ops_l587_2[23];
    end else begin
      _zz_when_Fp16Ops_l600_7 = _zz_when_Fp16Ops_l587_2[22];
    end
  end

  assign _zz_when_Fp16Ops_l600_8 = (_zz__zz_when_Fp16Ops_l600_8 + _zz__zz_when_Fp16Ops_l600_8_1);
  assign when_Fp16Ops_l600_2 = _zz_when_Fp16Ops_l600_8[23];
  assign _zz_when_Fp16Ops_l603_2 = ($signed(_zz__zz_when_Fp16Ops_l603_2_1) + $signed(_zz__zz_when_Fp16Ops_l603_2_13));
  always @(*) begin
    if(when_Fp16Ops_l600_2) begin
      _zz_when_Fp16Ops_l515_8 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l515_8 = _zz_when_Fp16Ops_l600_8[22 : 0];
    end
  end

  assign when_Fp16Ops_l603_2 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l603_2));
  assign when_Fp16Ops_l605_2 = ($signed(_zz_when_Fp16Ops_l603_2) <= $signed(10'h0));
  assign when_Fp16Ops_l567_2 = ((((_zz_when_Fp16Ops_l565_20[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_20[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l565_25[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l565_20[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l565_25[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_25[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l569_2 = (((_zz_when_Fp16Ops_l565_20[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_20[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l565_25[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_25[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l571_2 = ((_zz_when_Fp16Ops_l565_20[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l565_25[30 : 0] == 31'h0));
  assign _zz_dequant_fp16_2_1 = _zz_when_Fp16Ops_l515_6[31];
  assign _zz_dequant_fp16_2_2 = {1'b1,_zz_when_Fp16Ops_l515_6[22 : 0]};
  assign _zz_when_Fp16Ops_l492_2 = ($signed(_zz__zz_when_Fp16Ops_l492_2_1) - $signed(10'h070));
  assign when_Fp16Ops_l492_2 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_2));
  assign when_Fp16Ops_l480_2 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_2)) && ($signed(_zz_when_Fp16Ops_l492_2) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_2 = (($signed(_zz_when_Fp16Ops_l492_2) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_2)));
  assign _zz_dequant_fp16_2_3 = {8'h0,_zz_dequant_fp16_2_2};
  assign _zz_dequant_fp16_2_4 = (_zz__zz_dequant_fp16_2_4 - 5'h02);
  assign _zz_dequant_fp16_2_5 = (_zz_dequant_fp16_2_3 >>> _zz_dequant_fp16_2_4);
  always @(*) begin
    if(when_Fp16Ops_l480_2) begin
      _zz_dequant_fp16_2_6 = _zz_dequant_fp16_2_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_2) begin
        _zz_dequant_fp16_2_6 = _zz_dequant_fp16_2_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_2) begin
          _zz_dequant_fp16_2_6 = 10'h0;
        end else begin
          _zz_dequant_fp16_2_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_2) begin
      _zz_dequant_fp16_2_7 = _zz_dequant_fp16_2_2[12];
    end else begin
      if(when_Fp16Ops_l486_2) begin
        _zz_dequant_fp16_2_7 = _zz_dequant_fp16_2_5[1];
      end else begin
        if(when_Fp16Ops_l492_2) begin
          _zz_dequant_fp16_2_7 = 1'b0;
        end else begin
          _zz_dequant_fp16_2_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_2) begin
      _zz_dequant_fp16_2_8 = _zz_dequant_fp16_2_2[11];
    end else begin
      if(when_Fp16Ops_l486_2) begin
        _zz_dequant_fp16_2_8 = _zz_dequant_fp16_2_5[0];
      end else begin
        if(when_Fp16Ops_l492_2) begin
          _zz_dequant_fp16_2_8 = 1'b0;
        end else begin
          _zz_dequant_fp16_2_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_2) begin
      _zz_dequant_fp16_2_9 = (|_zz_dequant_fp16_2_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_2) begin
        _zz_dequant_fp16_2_9 = (|(_zz_dequant_fp16_2_3 & _zz__zz_dequant_fp16_2_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_2) begin
          _zz_dequant_fp16_2_9 = 1'b0;
        end else begin
          _zz_dequant_fp16_2_9 = (|_zz_dequant_fp16_2_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_2) begin
      _zz_when_Fp16Ops_l518_6 = _zz_when_Fp16Ops_l492_2;
    end else begin
      if(when_Fp16Ops_l486_2) begin
        _zz_when_Fp16Ops_l518_6 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_2) begin
          _zz_when_Fp16Ops_l518_6 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_6 = 10'h0;
        end
      end
    end
  end

  assign _zz_dequant_fp16_2_10 = (_zz__zz_dequant_fp16_2_10 + _zz__zz_dequant_fp16_2_10_1);
  assign _zz_when_Fp16Ops_l518_7 = _zz_dequant_fp16_2_10[10];
  assign _zz_when_Fp16Ops_l518_8 = ($signed(_zz_when_Fp16Ops_l518_6) + $signed(_zz__zz_when_Fp16Ops_l518_8));
  assign _zz_dequant_fp16_2_11 = (_zz_when_Fp16Ops_l518_7 ? 10'h0 : _zz_dequant_fp16_2_10[9 : 0]);
  assign when_Fp16Ops_l515_2 = ((_zz_when_Fp16Ops_l515_6[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_6[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_2) begin
      _zz_dequant_fp16_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_2) begin
        _zz_dequant_fp16_2 = {{_zz_dequant_fp16_2_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_2) begin
          _zz_dequant_fp16_2 = {_zz_dequant_fp16_2_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518_2) begin
            _zz_dequant_fp16_2 = {{_zz_dequant_fp16_2_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_2) begin
              _zz_dequant_fp16_2 = {{_zz_dequant_fp16_2_1,5'h0},_zz_dequant_fp16_2_11};
            end else begin
              if(when_Fp16Ops_l520_2) begin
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

  assign when_Fp16Ops_l516_2 = ((_zz_when_Fp16Ops_l515_6[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_6[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_2 = (_zz_when_Fp16Ops_l515_6[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_2 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_8));
  assign when_Fp16Ops_l519_2 = ($signed(_zz_when_Fp16Ops_l518_8) == $signed(10'h0));
  assign when_Fp16Ops_l520_2 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_8));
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
  assign _zz_when_Fp16Ops_l565_31 = _zz_when_Fp16Ops_l230_15[15];
  assign _zz_when_Fp16Ops_l230_18 = _zz_when_Fp16Ops_l230_15[14 : 10];
  assign _zz_when_Fp16Ops_l231_6 = _zz_when_Fp16Ops_l230_15[9 : 0];
  assign when_Fp16Ops_l230_6 = (_zz_when_Fp16Ops_l230_18 == 5'h0);
  assign when_Fp16Ops_l231_6 = (_zz_when_Fp16Ops_l231_6 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_6) begin
      if(when_Fp16Ops_l231_6) begin
        _zz_when_Fp16Ops_l565_30 = {_zz_when_Fp16Ops_l565_31,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_30 = {{_zz_when_Fp16Ops_l565_31,_zz__zz_when_Fp16Ops_l565_30},{_zz__zz_when_Fp16Ops_l565_30_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_6) begin
        _zz_when_Fp16Ops_l565_30 = {{{_zz_when_Fp16Ops_l565_31,8'hff},_zz_when_Fp16Ops_l231_6},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_30 = {{{_zz_when_Fp16Ops_l565_31,_zz__zz_when_Fp16Ops_l565_30_4},_zz_when_Fp16Ops_l231_6},13'h0};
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
      _zz_when_Fp16Ops_l565_32 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_10) begin
        _zz_when_Fp16Ops_l565_32 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_10) begin
          _zz_when_Fp16Ops_l565_32 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_10) begin
            _zz_when_Fp16Ops_l565_32 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_32 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_10 = _zz_when_Fp16Ops_l90_80[2];
  assign when_Fp16Ops_l94_10 = _zz_when_Fp16Ops_l90_80[1];
  assign when_Fp16Ops_l96_10 = _zz_when_Fp16Ops_l90_80[0];
  assign _zz_when_Fp16Ops_l565_33 = (_zz_when_Fp16Ops_l90_79 ? _zz__zz_when_Fp16Ops_l565_33 : _zz__zz_when_Fp16Ops_l565_33_2);
  assign _zz_when_Fp16Ops_l565_34 = (_zz__zz_when_Fp16Ops_l565_34 + 5'h01);
  assign when_Fp16Ops_l243_6 = (_zz_when_Fp16Ops_l230_18 == 5'h1f);
  assign _zz_when_Fp16Ops_l565_36 = scale_regs_3[15];
  assign _zz_when_Fp16Ops_l230_19 = scale_regs_3[14 : 10];
  assign _zz_when_Fp16Ops_l231_7 = scale_regs_3[9 : 0];
  assign when_Fp16Ops_l230_7 = (_zz_when_Fp16Ops_l230_19 == 5'h0);
  assign when_Fp16Ops_l231_7 = (_zz_when_Fp16Ops_l231_7 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_7) begin
      if(when_Fp16Ops_l231_7) begin
        _zz_when_Fp16Ops_l565_35 = {_zz_when_Fp16Ops_l565_36,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_35 = {{_zz_when_Fp16Ops_l565_36,_zz__zz_when_Fp16Ops_l565_35},{_zz__zz_when_Fp16Ops_l565_35_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_7) begin
        _zz_when_Fp16Ops_l565_35 = {{{_zz_when_Fp16Ops_l565_36,8'hff},_zz_when_Fp16Ops_l231_7},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_35 = {{{_zz_when_Fp16Ops_l565_36,_zz__zz_when_Fp16Ops_l565_35_4},_zz_when_Fp16Ops_l231_7},13'h0};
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
      _zz_when_Fp16Ops_l565_37 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_11) begin
        _zz_when_Fp16Ops_l565_37 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_11) begin
          _zz_when_Fp16Ops_l565_37 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_11) begin
            _zz_when_Fp16Ops_l565_37 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_37 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_11 = _zz_when_Fp16Ops_l90_87[2];
  assign when_Fp16Ops_l94_11 = _zz_when_Fp16Ops_l90_87[1];
  assign when_Fp16Ops_l96_11 = _zz_when_Fp16Ops_l90_87[0];
  assign _zz_when_Fp16Ops_l565_38 = (_zz_when_Fp16Ops_l90_86 ? _zz__zz_when_Fp16Ops_l565_38 : _zz__zz_when_Fp16Ops_l565_38_2);
  assign _zz_when_Fp16Ops_l565_39 = (_zz__zz_when_Fp16Ops_l565_39 + 5'h01);
  assign when_Fp16Ops_l243_7 = (_zz_when_Fp16Ops_l230_19 == 5'h1f);
  assign _zz_when_Fp16Ops_l515_10 = (_zz_when_Fp16Ops_l565_30[31] ^ _zz_when_Fp16Ops_l565_35[31]);
  assign when_Fp16Ops_l565_3 = (((_zz_when_Fp16Ops_l565_30[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_30[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l565_35[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_35[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l565_3) begin
      _zz_when_Fp16Ops_l515_9 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l567_3) begin
        _zz_when_Fp16Ops_l515_9 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l569_3) begin
          _zz_when_Fp16Ops_l515_9 = {{_zz_when_Fp16Ops_l515_10,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l571_3) begin
            _zz_when_Fp16Ops_l515_9 = {_zz_when_Fp16Ops_l515_10,31'h0};
          end else begin
            if(when_Fp16Ops_l603_3) begin
              _zz_when_Fp16Ops_l515_9 = {{_zz_when_Fp16Ops_l515_10,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l605_3) begin
                _zz_when_Fp16Ops_l515_9 = {_zz_when_Fp16Ops_l515_10,31'h0};
              end else begin
                _zz_when_Fp16Ops_l515_9 = {{_zz_when_Fp16Ops_l515_10,_zz__zz_when_Fp16Ops_l515_9},_zz_when_Fp16Ops_l515_11};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l587_3 = ({1'b1,_zz_when_Fp16Ops_l565_30[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l565_35[22 : 0]});
  assign when_Fp16Ops_l587_3 = _zz_when_Fp16Ops_l587_3[47];
  always @(*) begin
    if(when_Fp16Ops_l587_3) begin
      _zz_when_Fp16Ops_l600_9 = _zz_when_Fp16Ops_l587_3[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l600_9 = _zz_when_Fp16Ops_l587_3[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l587_3) begin
      _zz_when_Fp16Ops_l600_10 = _zz_when_Fp16Ops_l587_3[23];
    end else begin
      _zz_when_Fp16Ops_l600_10 = _zz_when_Fp16Ops_l587_3[22];
    end
  end

  assign _zz_when_Fp16Ops_l600_11 = (_zz__zz_when_Fp16Ops_l600_11 + _zz__zz_when_Fp16Ops_l600_11_1);
  assign when_Fp16Ops_l600_3 = _zz_when_Fp16Ops_l600_11[23];
  assign _zz_when_Fp16Ops_l603_3 = ($signed(_zz__zz_when_Fp16Ops_l603_3_1) + $signed(_zz__zz_when_Fp16Ops_l603_3_13));
  always @(*) begin
    if(when_Fp16Ops_l600_3) begin
      _zz_when_Fp16Ops_l515_11 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l515_11 = _zz_when_Fp16Ops_l600_11[22 : 0];
    end
  end

  assign when_Fp16Ops_l603_3 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l603_3));
  assign when_Fp16Ops_l605_3 = ($signed(_zz_when_Fp16Ops_l603_3) <= $signed(10'h0));
  assign when_Fp16Ops_l567_3 = ((((_zz_when_Fp16Ops_l565_30[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_30[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l565_35[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l565_30[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l565_35[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_35[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l569_3 = (((_zz_when_Fp16Ops_l565_30[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_30[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l565_35[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_35[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l571_3 = ((_zz_when_Fp16Ops_l565_30[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l565_35[30 : 0] == 31'h0));
  assign _zz_dequant_fp16_3_1 = _zz_when_Fp16Ops_l515_9[31];
  assign _zz_dequant_fp16_3_2 = {1'b1,_zz_when_Fp16Ops_l515_9[22 : 0]};
  assign _zz_when_Fp16Ops_l492_3 = ($signed(_zz__zz_when_Fp16Ops_l492_3) - $signed(10'h070));
  assign when_Fp16Ops_l492_3 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_3));
  assign when_Fp16Ops_l480_3 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_3)) && ($signed(_zz_when_Fp16Ops_l492_3) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_3 = (($signed(_zz_when_Fp16Ops_l492_3) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_3)));
  assign _zz_dequant_fp16_3_3 = {8'h0,_zz_dequant_fp16_3_2};
  assign _zz_dequant_fp16_3_4 = (_zz__zz_dequant_fp16_3_4 - 5'h02);
  assign _zz_dequant_fp16_3_5 = (_zz_dequant_fp16_3_3 >>> _zz_dequant_fp16_3_4);
  always @(*) begin
    if(when_Fp16Ops_l480_3) begin
      _zz_dequant_fp16_3_6 = _zz_dequant_fp16_3_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_3) begin
        _zz_dequant_fp16_3_6 = _zz_dequant_fp16_3_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_3) begin
          _zz_dequant_fp16_3_6 = 10'h0;
        end else begin
          _zz_dequant_fp16_3_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_3) begin
      _zz_dequant_fp16_3_7 = _zz_dequant_fp16_3_2[12];
    end else begin
      if(when_Fp16Ops_l486_3) begin
        _zz_dequant_fp16_3_7 = _zz_dequant_fp16_3_5[1];
      end else begin
        if(when_Fp16Ops_l492_3) begin
          _zz_dequant_fp16_3_7 = 1'b0;
        end else begin
          _zz_dequant_fp16_3_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_3) begin
      _zz_dequant_fp16_3_8 = _zz_dequant_fp16_3_2[11];
    end else begin
      if(when_Fp16Ops_l486_3) begin
        _zz_dequant_fp16_3_8 = _zz_dequant_fp16_3_5[0];
      end else begin
        if(when_Fp16Ops_l492_3) begin
          _zz_dequant_fp16_3_8 = 1'b0;
        end else begin
          _zz_dequant_fp16_3_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_3) begin
      _zz_dequant_fp16_3_9 = (|_zz_dequant_fp16_3_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_3) begin
        _zz_dequant_fp16_3_9 = (|(_zz_dequant_fp16_3_3 & _zz__zz_dequant_fp16_3_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_3) begin
          _zz_dequant_fp16_3_9 = 1'b0;
        end else begin
          _zz_dequant_fp16_3_9 = (|_zz_dequant_fp16_3_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_3) begin
      _zz_when_Fp16Ops_l518_9 = _zz_when_Fp16Ops_l492_3;
    end else begin
      if(when_Fp16Ops_l486_3) begin
        _zz_when_Fp16Ops_l518_9 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_3) begin
          _zz_when_Fp16Ops_l518_9 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_9 = 10'h0;
        end
      end
    end
  end

  assign _zz_dequant_fp16_3_10 = (_zz__zz_dequant_fp16_3_10 + _zz__zz_dequant_fp16_3_10_1);
  assign _zz_when_Fp16Ops_l518_10 = _zz_dequant_fp16_3_10[10];
  assign _zz_when_Fp16Ops_l518_11 = ($signed(_zz_when_Fp16Ops_l518_9) + $signed(_zz__zz_when_Fp16Ops_l518_11));
  assign _zz_dequant_fp16_3_11 = (_zz_when_Fp16Ops_l518_10 ? 10'h0 : _zz_dequant_fp16_3_10[9 : 0]);
  assign when_Fp16Ops_l515_3 = ((_zz_when_Fp16Ops_l515_9[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_9[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_3) begin
      _zz_dequant_fp16_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_3) begin
        _zz_dequant_fp16_3 = {{_zz_dequant_fp16_3_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_3) begin
          _zz_dequant_fp16_3 = {_zz_dequant_fp16_3_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518_3) begin
            _zz_dequant_fp16_3 = {{_zz_dequant_fp16_3_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_3) begin
              _zz_dequant_fp16_3 = {{_zz_dequant_fp16_3_1,5'h0},_zz_dequant_fp16_3_11};
            end else begin
              if(when_Fp16Ops_l520_3) begin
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

  assign when_Fp16Ops_l516_3 = ((_zz_when_Fp16Ops_l515_9[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_9[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_3 = (_zz_when_Fp16Ops_l515_9[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_3 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_11));
  assign when_Fp16Ops_l519_3 = ($signed(_zz_when_Fp16Ops_l518_11) == $signed(10'h0));
  assign when_Fp16Ops_l520_3 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_11));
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
  assign _zz_when_Fp16Ops_l565_41 = _zz_when_Fp16Ops_l230_20[15];
  assign _zz_when_Fp16Ops_l230_23 = _zz_when_Fp16Ops_l230_20[14 : 10];
  assign _zz_when_Fp16Ops_l231_8 = _zz_when_Fp16Ops_l230_20[9 : 0];
  assign when_Fp16Ops_l230_8 = (_zz_when_Fp16Ops_l230_23 == 5'h0);
  assign when_Fp16Ops_l231_8 = (_zz_when_Fp16Ops_l231_8 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_8) begin
      if(when_Fp16Ops_l231_8) begin
        _zz_when_Fp16Ops_l565_40 = {_zz_when_Fp16Ops_l565_41,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_40 = {{_zz_when_Fp16Ops_l565_41,_zz__zz_when_Fp16Ops_l565_40},{_zz__zz_when_Fp16Ops_l565_40_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_8) begin
        _zz_when_Fp16Ops_l565_40 = {{{_zz_when_Fp16Ops_l565_41,8'hff},_zz_when_Fp16Ops_l231_8},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_40 = {{{_zz_when_Fp16Ops_l565_41,_zz__zz_when_Fp16Ops_l565_40_4},_zz_when_Fp16Ops_l231_8},13'h0};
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
      _zz_when_Fp16Ops_l565_42 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_13) begin
        _zz_when_Fp16Ops_l565_42 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_13) begin
          _zz_when_Fp16Ops_l565_42 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_13) begin
            _zz_when_Fp16Ops_l565_42 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_42 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_13 = _zz_when_Fp16Ops_l90_102[2];
  assign when_Fp16Ops_l94_13 = _zz_when_Fp16Ops_l90_102[1];
  assign when_Fp16Ops_l96_13 = _zz_when_Fp16Ops_l90_102[0];
  assign _zz_when_Fp16Ops_l565_43 = (_zz_when_Fp16Ops_l90_101 ? _zz__zz_when_Fp16Ops_l565_43 : _zz__zz_when_Fp16Ops_l565_43_2);
  assign _zz_when_Fp16Ops_l565_44 = (_zz__zz_when_Fp16Ops_l565_44 + 5'h01);
  assign when_Fp16Ops_l243_8 = (_zz_when_Fp16Ops_l230_23 == 5'h1f);
  assign _zz_when_Fp16Ops_l565_46 = scale_regs_4[15];
  assign _zz_when_Fp16Ops_l230_24 = scale_regs_4[14 : 10];
  assign _zz_when_Fp16Ops_l231_9 = scale_regs_4[9 : 0];
  assign when_Fp16Ops_l230_9 = (_zz_when_Fp16Ops_l230_24 == 5'h0);
  assign when_Fp16Ops_l231_9 = (_zz_when_Fp16Ops_l231_9 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_9) begin
      if(when_Fp16Ops_l231_9) begin
        _zz_when_Fp16Ops_l565_45 = {_zz_when_Fp16Ops_l565_46,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_45 = {{_zz_when_Fp16Ops_l565_46,_zz__zz_when_Fp16Ops_l565_45},{_zz__zz_when_Fp16Ops_l565_45_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_9) begin
        _zz_when_Fp16Ops_l565_45 = {{{_zz_when_Fp16Ops_l565_46,8'hff},_zz_when_Fp16Ops_l231_9},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_45 = {{{_zz_when_Fp16Ops_l565_46,_zz__zz_when_Fp16Ops_l565_45_4},_zz_when_Fp16Ops_l231_9},13'h0};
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
      _zz_when_Fp16Ops_l565_47 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_14) begin
        _zz_when_Fp16Ops_l565_47 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_14) begin
          _zz_when_Fp16Ops_l565_47 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_14) begin
            _zz_when_Fp16Ops_l565_47 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_47 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_14 = _zz_when_Fp16Ops_l90_109[2];
  assign when_Fp16Ops_l94_14 = _zz_when_Fp16Ops_l90_109[1];
  assign when_Fp16Ops_l96_14 = _zz_when_Fp16Ops_l90_109[0];
  assign _zz_when_Fp16Ops_l565_48 = (_zz_when_Fp16Ops_l90_108 ? _zz__zz_when_Fp16Ops_l565_48 : _zz__zz_when_Fp16Ops_l565_48_2);
  assign _zz_when_Fp16Ops_l565_49 = (_zz__zz_when_Fp16Ops_l565_49 + 5'h01);
  assign when_Fp16Ops_l243_9 = (_zz_when_Fp16Ops_l230_24 == 5'h1f);
  assign _zz_when_Fp16Ops_l515_13 = (_zz_when_Fp16Ops_l565_40[31] ^ _zz_when_Fp16Ops_l565_45[31]);
  assign when_Fp16Ops_l565_4 = (((_zz_when_Fp16Ops_l565_40[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_40[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l565_45[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_45[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l565_4) begin
      _zz_when_Fp16Ops_l515_12 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l567_4) begin
        _zz_when_Fp16Ops_l515_12 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l569_4) begin
          _zz_when_Fp16Ops_l515_12 = {{_zz_when_Fp16Ops_l515_13,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l571_4) begin
            _zz_when_Fp16Ops_l515_12 = {_zz_when_Fp16Ops_l515_13,31'h0};
          end else begin
            if(when_Fp16Ops_l603_4) begin
              _zz_when_Fp16Ops_l515_12 = {{_zz_when_Fp16Ops_l515_13,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l605_4) begin
                _zz_when_Fp16Ops_l515_12 = {_zz_when_Fp16Ops_l515_13,31'h0};
              end else begin
                _zz_when_Fp16Ops_l515_12 = {{_zz_when_Fp16Ops_l515_13,_zz__zz_when_Fp16Ops_l515_12},_zz_when_Fp16Ops_l515_14};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l587_4 = ({1'b1,_zz_when_Fp16Ops_l565_40[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l565_45[22 : 0]});
  assign when_Fp16Ops_l587_4 = _zz_when_Fp16Ops_l587_4[47];
  always @(*) begin
    if(when_Fp16Ops_l587_4) begin
      _zz_when_Fp16Ops_l600_12 = _zz_when_Fp16Ops_l587_4[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l600_12 = _zz_when_Fp16Ops_l587_4[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l587_4) begin
      _zz_when_Fp16Ops_l600_13 = _zz_when_Fp16Ops_l587_4[23];
    end else begin
      _zz_when_Fp16Ops_l600_13 = _zz_when_Fp16Ops_l587_4[22];
    end
  end

  assign _zz_when_Fp16Ops_l600_14 = (_zz__zz_when_Fp16Ops_l600_14 + _zz__zz_when_Fp16Ops_l600_14_1);
  assign when_Fp16Ops_l600_4 = _zz_when_Fp16Ops_l600_14[23];
  assign _zz_when_Fp16Ops_l603_4 = ($signed(_zz__zz_when_Fp16Ops_l603_4_1) + $signed(_zz__zz_when_Fp16Ops_l603_4_13));
  always @(*) begin
    if(when_Fp16Ops_l600_4) begin
      _zz_when_Fp16Ops_l515_14 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l515_14 = _zz_when_Fp16Ops_l600_14[22 : 0];
    end
  end

  assign when_Fp16Ops_l603_4 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l603_4));
  assign when_Fp16Ops_l605_4 = ($signed(_zz_when_Fp16Ops_l603_4) <= $signed(10'h0));
  assign when_Fp16Ops_l567_4 = ((((_zz_when_Fp16Ops_l565_40[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_40[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l565_45[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l565_40[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l565_45[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_45[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l569_4 = (((_zz_when_Fp16Ops_l565_40[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_40[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l565_45[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_45[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l571_4 = ((_zz_when_Fp16Ops_l565_40[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l565_45[30 : 0] == 31'h0));
  assign _zz_dequant_fp16_4_1 = _zz_when_Fp16Ops_l515_12[31];
  assign _zz_dequant_fp16_4_2 = {1'b1,_zz_when_Fp16Ops_l515_12[22 : 0]};
  assign _zz_when_Fp16Ops_l492_4 = ($signed(_zz__zz_when_Fp16Ops_l492_4) - $signed(10'h070));
  assign when_Fp16Ops_l492_4 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_4));
  assign when_Fp16Ops_l480_4 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_4)) && ($signed(_zz_when_Fp16Ops_l492_4) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_4 = (($signed(_zz_when_Fp16Ops_l492_4) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_4)));
  assign _zz_dequant_fp16_4_3 = {8'h0,_zz_dequant_fp16_4_2};
  assign _zz_dequant_fp16_4_4 = (_zz__zz_dequant_fp16_4_4 - 5'h02);
  assign _zz_dequant_fp16_4_5 = (_zz_dequant_fp16_4_3 >>> _zz_dequant_fp16_4_4);
  always @(*) begin
    if(when_Fp16Ops_l480_4) begin
      _zz_dequant_fp16_4_6 = _zz_dequant_fp16_4_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_4) begin
        _zz_dequant_fp16_4_6 = _zz_dequant_fp16_4_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_4) begin
          _zz_dequant_fp16_4_6 = 10'h0;
        end else begin
          _zz_dequant_fp16_4_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_4) begin
      _zz_dequant_fp16_4_7 = _zz_dequant_fp16_4_2[12];
    end else begin
      if(when_Fp16Ops_l486_4) begin
        _zz_dequant_fp16_4_7 = _zz_dequant_fp16_4_5[1];
      end else begin
        if(when_Fp16Ops_l492_4) begin
          _zz_dequant_fp16_4_7 = 1'b0;
        end else begin
          _zz_dequant_fp16_4_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_4) begin
      _zz_dequant_fp16_4_8 = _zz_dequant_fp16_4_2[11];
    end else begin
      if(when_Fp16Ops_l486_4) begin
        _zz_dequant_fp16_4_8 = _zz_dequant_fp16_4_5[0];
      end else begin
        if(when_Fp16Ops_l492_4) begin
          _zz_dequant_fp16_4_8 = 1'b0;
        end else begin
          _zz_dequant_fp16_4_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_4) begin
      _zz_dequant_fp16_4_9 = (|_zz_dequant_fp16_4_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_4) begin
        _zz_dequant_fp16_4_9 = (|(_zz_dequant_fp16_4_3 & _zz__zz_dequant_fp16_4_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_4) begin
          _zz_dequant_fp16_4_9 = 1'b0;
        end else begin
          _zz_dequant_fp16_4_9 = (|_zz_dequant_fp16_4_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_4) begin
      _zz_when_Fp16Ops_l518_12 = _zz_when_Fp16Ops_l492_4;
    end else begin
      if(when_Fp16Ops_l486_4) begin
        _zz_when_Fp16Ops_l518_12 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_4) begin
          _zz_when_Fp16Ops_l518_12 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_12 = 10'h0;
        end
      end
    end
  end

  assign _zz_dequant_fp16_4_10 = (_zz__zz_dequant_fp16_4_10 + _zz__zz_dequant_fp16_4_10_1);
  assign _zz_when_Fp16Ops_l518_13 = _zz_dequant_fp16_4_10[10];
  assign _zz_when_Fp16Ops_l518_14 = ($signed(_zz_when_Fp16Ops_l518_12) + $signed(_zz__zz_when_Fp16Ops_l518_14));
  assign _zz_dequant_fp16_4_11 = (_zz_when_Fp16Ops_l518_13 ? 10'h0 : _zz_dequant_fp16_4_10[9 : 0]);
  assign when_Fp16Ops_l515_4 = ((_zz_when_Fp16Ops_l515_12[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_12[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_4) begin
      _zz_dequant_fp16_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_4) begin
        _zz_dequant_fp16_4 = {{_zz_dequant_fp16_4_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_4) begin
          _zz_dequant_fp16_4 = {_zz_dequant_fp16_4_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518_4) begin
            _zz_dequant_fp16_4 = {{_zz_dequant_fp16_4_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_4) begin
              _zz_dequant_fp16_4 = {{_zz_dequant_fp16_4_1,5'h0},_zz_dequant_fp16_4_11};
            end else begin
              if(when_Fp16Ops_l520_4) begin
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

  assign when_Fp16Ops_l516_4 = ((_zz_when_Fp16Ops_l515_12[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_12[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_4 = (_zz_when_Fp16Ops_l515_12[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_4 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_14));
  assign when_Fp16Ops_l519_4 = ($signed(_zz_when_Fp16Ops_l518_14) == $signed(10'h0));
  assign when_Fp16Ops_l520_4 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_14));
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
  assign _zz_when_Fp16Ops_l565_51 = _zz_when_Fp16Ops_l230_25[15];
  assign _zz_when_Fp16Ops_l230_28 = _zz_when_Fp16Ops_l230_25[14 : 10];
  assign _zz_when_Fp16Ops_l231_10 = _zz_when_Fp16Ops_l230_25[9 : 0];
  assign when_Fp16Ops_l230_10 = (_zz_when_Fp16Ops_l230_28 == 5'h0);
  assign when_Fp16Ops_l231_10 = (_zz_when_Fp16Ops_l231_10 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_10) begin
      if(when_Fp16Ops_l231_10) begin
        _zz_when_Fp16Ops_l565_50 = {_zz_when_Fp16Ops_l565_51,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_50 = {{_zz_when_Fp16Ops_l565_51,_zz__zz_when_Fp16Ops_l565_50},{_zz__zz_when_Fp16Ops_l565_50_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_10) begin
        _zz_when_Fp16Ops_l565_50 = {{{_zz_when_Fp16Ops_l565_51,8'hff},_zz_when_Fp16Ops_l231_10},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_50 = {{{_zz_when_Fp16Ops_l565_51,_zz__zz_when_Fp16Ops_l565_50_4},_zz_when_Fp16Ops_l231_10},13'h0};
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
      _zz_when_Fp16Ops_l565_52 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_16) begin
        _zz_when_Fp16Ops_l565_52 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_16) begin
          _zz_when_Fp16Ops_l565_52 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_16) begin
            _zz_when_Fp16Ops_l565_52 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_52 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_16 = _zz_when_Fp16Ops_l90_124[2];
  assign when_Fp16Ops_l94_16 = _zz_when_Fp16Ops_l90_124[1];
  assign when_Fp16Ops_l96_16 = _zz_when_Fp16Ops_l90_124[0];
  assign _zz_when_Fp16Ops_l565_53 = (_zz_when_Fp16Ops_l90_123 ? _zz__zz_when_Fp16Ops_l565_53 : _zz__zz_when_Fp16Ops_l565_53_2);
  assign _zz_when_Fp16Ops_l565_54 = (_zz__zz_when_Fp16Ops_l565_54 + 5'h01);
  assign when_Fp16Ops_l243_10 = (_zz_when_Fp16Ops_l230_28 == 5'h1f);
  assign _zz_when_Fp16Ops_l565_56 = scale_regs_5[15];
  assign _zz_when_Fp16Ops_l230_29 = scale_regs_5[14 : 10];
  assign _zz_when_Fp16Ops_l231_11 = scale_regs_5[9 : 0];
  assign when_Fp16Ops_l230_11 = (_zz_when_Fp16Ops_l230_29 == 5'h0);
  assign when_Fp16Ops_l231_11 = (_zz_when_Fp16Ops_l231_11 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_11) begin
      if(when_Fp16Ops_l231_11) begin
        _zz_when_Fp16Ops_l565_55 = {_zz_when_Fp16Ops_l565_56,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_55 = {{_zz_when_Fp16Ops_l565_56,_zz__zz_when_Fp16Ops_l565_55},{_zz__zz_when_Fp16Ops_l565_55_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_11) begin
        _zz_when_Fp16Ops_l565_55 = {{{_zz_when_Fp16Ops_l565_56,8'hff},_zz_when_Fp16Ops_l231_11},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_55 = {{{_zz_when_Fp16Ops_l565_56,_zz__zz_when_Fp16Ops_l565_55_4},_zz_when_Fp16Ops_l231_11},13'h0};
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
      _zz_when_Fp16Ops_l565_57 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_17) begin
        _zz_when_Fp16Ops_l565_57 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_17) begin
          _zz_when_Fp16Ops_l565_57 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_17) begin
            _zz_when_Fp16Ops_l565_57 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_57 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_17 = _zz_when_Fp16Ops_l90_131[2];
  assign when_Fp16Ops_l94_17 = _zz_when_Fp16Ops_l90_131[1];
  assign when_Fp16Ops_l96_17 = _zz_when_Fp16Ops_l90_131[0];
  assign _zz_when_Fp16Ops_l565_58 = (_zz_when_Fp16Ops_l90_130 ? _zz__zz_when_Fp16Ops_l565_58 : _zz__zz_when_Fp16Ops_l565_58_2);
  assign _zz_when_Fp16Ops_l565_59 = (_zz__zz_when_Fp16Ops_l565_59 + 5'h01);
  assign when_Fp16Ops_l243_11 = (_zz_when_Fp16Ops_l230_29 == 5'h1f);
  assign _zz_when_Fp16Ops_l515_16 = (_zz_when_Fp16Ops_l565_50[31] ^ _zz_when_Fp16Ops_l565_55[31]);
  assign when_Fp16Ops_l565_5 = (((_zz_when_Fp16Ops_l565_50[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_50[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l565_55[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_55[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l565_5) begin
      _zz_when_Fp16Ops_l515_15 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l567_5) begin
        _zz_when_Fp16Ops_l515_15 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l569_5) begin
          _zz_when_Fp16Ops_l515_15 = {{_zz_when_Fp16Ops_l515_16,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l571_5) begin
            _zz_when_Fp16Ops_l515_15 = {_zz_when_Fp16Ops_l515_16,31'h0};
          end else begin
            if(when_Fp16Ops_l603_5) begin
              _zz_when_Fp16Ops_l515_15 = {{_zz_when_Fp16Ops_l515_16,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l605_5) begin
                _zz_when_Fp16Ops_l515_15 = {_zz_when_Fp16Ops_l515_16,31'h0};
              end else begin
                _zz_when_Fp16Ops_l515_15 = {{_zz_when_Fp16Ops_l515_16,_zz__zz_when_Fp16Ops_l515_15},_zz_when_Fp16Ops_l515_17};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l587_5 = ({1'b1,_zz_when_Fp16Ops_l565_50[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l565_55[22 : 0]});
  assign when_Fp16Ops_l587_5 = _zz_when_Fp16Ops_l587_5[47];
  always @(*) begin
    if(when_Fp16Ops_l587_5) begin
      _zz_when_Fp16Ops_l600_15 = _zz_when_Fp16Ops_l587_5[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l600_15 = _zz_when_Fp16Ops_l587_5[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l587_5) begin
      _zz_when_Fp16Ops_l600_16 = _zz_when_Fp16Ops_l587_5[23];
    end else begin
      _zz_when_Fp16Ops_l600_16 = _zz_when_Fp16Ops_l587_5[22];
    end
  end

  assign _zz_when_Fp16Ops_l600_17 = (_zz__zz_when_Fp16Ops_l600_17 + _zz__zz_when_Fp16Ops_l600_17_1);
  assign when_Fp16Ops_l600_5 = _zz_when_Fp16Ops_l600_17[23];
  assign _zz_when_Fp16Ops_l603_5 = ($signed(_zz__zz_when_Fp16Ops_l603_5_1) + $signed(_zz__zz_when_Fp16Ops_l603_5_13));
  always @(*) begin
    if(when_Fp16Ops_l600_5) begin
      _zz_when_Fp16Ops_l515_17 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l515_17 = _zz_when_Fp16Ops_l600_17[22 : 0];
    end
  end

  assign when_Fp16Ops_l603_5 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l603_5));
  assign when_Fp16Ops_l605_5 = ($signed(_zz_when_Fp16Ops_l603_5) <= $signed(10'h0));
  assign when_Fp16Ops_l567_5 = ((((_zz_when_Fp16Ops_l565_50[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_50[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l565_55[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l565_50[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l565_55[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_55[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l569_5 = (((_zz_when_Fp16Ops_l565_50[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_50[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l565_55[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_55[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l571_5 = ((_zz_when_Fp16Ops_l565_50[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l565_55[30 : 0] == 31'h0));
  assign _zz_dequant_fp16_5_1 = _zz_when_Fp16Ops_l515_15[31];
  assign _zz_dequant_fp16_5_2 = {1'b1,_zz_when_Fp16Ops_l515_15[22 : 0]};
  assign _zz_when_Fp16Ops_l492_5 = ($signed(_zz__zz_when_Fp16Ops_l492_5) - $signed(10'h070));
  assign when_Fp16Ops_l492_5 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_5));
  assign when_Fp16Ops_l480_5 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_5)) && ($signed(_zz_when_Fp16Ops_l492_5) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_5 = (($signed(_zz_when_Fp16Ops_l492_5) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_5)));
  assign _zz_dequant_fp16_5_3 = {8'h0,_zz_dequant_fp16_5_2};
  assign _zz_dequant_fp16_5_4 = (_zz__zz_dequant_fp16_5_4 - 5'h02);
  assign _zz_dequant_fp16_5_5 = (_zz_dequant_fp16_5_3 >>> _zz_dequant_fp16_5_4);
  always @(*) begin
    if(when_Fp16Ops_l480_5) begin
      _zz_dequant_fp16_5_6 = _zz_dequant_fp16_5_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_5) begin
        _zz_dequant_fp16_5_6 = _zz_dequant_fp16_5_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_5) begin
          _zz_dequant_fp16_5_6 = 10'h0;
        end else begin
          _zz_dequant_fp16_5_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_5) begin
      _zz_dequant_fp16_5_7 = _zz_dequant_fp16_5_2[12];
    end else begin
      if(when_Fp16Ops_l486_5) begin
        _zz_dequant_fp16_5_7 = _zz_dequant_fp16_5_5[1];
      end else begin
        if(when_Fp16Ops_l492_5) begin
          _zz_dequant_fp16_5_7 = 1'b0;
        end else begin
          _zz_dequant_fp16_5_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_5) begin
      _zz_dequant_fp16_5_8 = _zz_dequant_fp16_5_2[11];
    end else begin
      if(when_Fp16Ops_l486_5) begin
        _zz_dequant_fp16_5_8 = _zz_dequant_fp16_5_5[0];
      end else begin
        if(when_Fp16Ops_l492_5) begin
          _zz_dequant_fp16_5_8 = 1'b0;
        end else begin
          _zz_dequant_fp16_5_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_5) begin
      _zz_dequant_fp16_5_9 = (|_zz_dequant_fp16_5_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_5) begin
        _zz_dequant_fp16_5_9 = (|(_zz_dequant_fp16_5_3 & _zz__zz_dequant_fp16_5_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_5) begin
          _zz_dequant_fp16_5_9 = 1'b0;
        end else begin
          _zz_dequant_fp16_5_9 = (|_zz_dequant_fp16_5_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_5) begin
      _zz_when_Fp16Ops_l518_15 = _zz_when_Fp16Ops_l492_5;
    end else begin
      if(when_Fp16Ops_l486_5) begin
        _zz_when_Fp16Ops_l518_15 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_5) begin
          _zz_when_Fp16Ops_l518_15 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_15 = 10'h0;
        end
      end
    end
  end

  assign _zz_dequant_fp16_5_10 = (_zz__zz_dequant_fp16_5_10 + _zz__zz_dequant_fp16_5_10_1);
  assign _zz_when_Fp16Ops_l518_16 = _zz_dequant_fp16_5_10[10];
  assign _zz_when_Fp16Ops_l518_17 = ($signed(_zz_when_Fp16Ops_l518_15) + $signed(_zz__zz_when_Fp16Ops_l518_17));
  assign _zz_dequant_fp16_5_11 = (_zz_when_Fp16Ops_l518_16 ? 10'h0 : _zz_dequant_fp16_5_10[9 : 0]);
  assign when_Fp16Ops_l515_5 = ((_zz_when_Fp16Ops_l515_15[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_15[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_5) begin
      _zz_dequant_fp16_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_5) begin
        _zz_dequant_fp16_5 = {{_zz_dequant_fp16_5_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_5) begin
          _zz_dequant_fp16_5 = {_zz_dequant_fp16_5_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518_5) begin
            _zz_dequant_fp16_5 = {{_zz_dequant_fp16_5_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_5) begin
              _zz_dequant_fp16_5 = {{_zz_dequant_fp16_5_1,5'h0},_zz_dequant_fp16_5_11};
            end else begin
              if(when_Fp16Ops_l520_5) begin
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

  assign when_Fp16Ops_l516_5 = ((_zz_when_Fp16Ops_l515_15[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_15[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_5 = (_zz_when_Fp16Ops_l515_15[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_5 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_17));
  assign when_Fp16Ops_l519_5 = ($signed(_zz_when_Fp16Ops_l518_17) == $signed(10'h0));
  assign when_Fp16Ops_l520_5 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_17));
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
  assign _zz_when_Fp16Ops_l565_61 = _zz_when_Fp16Ops_l230_30[15];
  assign _zz_when_Fp16Ops_l230_33 = _zz_when_Fp16Ops_l230_30[14 : 10];
  assign _zz_when_Fp16Ops_l231_12 = _zz_when_Fp16Ops_l230_30[9 : 0];
  assign when_Fp16Ops_l230_12 = (_zz_when_Fp16Ops_l230_33 == 5'h0);
  assign when_Fp16Ops_l231_12 = (_zz_when_Fp16Ops_l231_12 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_12) begin
      if(when_Fp16Ops_l231_12) begin
        _zz_when_Fp16Ops_l565_60 = {_zz_when_Fp16Ops_l565_61,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_60 = {{_zz_when_Fp16Ops_l565_61,_zz__zz_when_Fp16Ops_l565_60},{_zz__zz_when_Fp16Ops_l565_60_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_12) begin
        _zz_when_Fp16Ops_l565_60 = {{{_zz_when_Fp16Ops_l565_61,8'hff},_zz_when_Fp16Ops_l231_12},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_60 = {{{_zz_when_Fp16Ops_l565_61,_zz__zz_when_Fp16Ops_l565_60_4},_zz_when_Fp16Ops_l231_12},13'h0};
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
      _zz_when_Fp16Ops_l565_62 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_19) begin
        _zz_when_Fp16Ops_l565_62 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_19) begin
          _zz_when_Fp16Ops_l565_62 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_19) begin
            _zz_when_Fp16Ops_l565_62 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_62 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_19 = _zz_when_Fp16Ops_l90_146[2];
  assign when_Fp16Ops_l94_19 = _zz_when_Fp16Ops_l90_146[1];
  assign when_Fp16Ops_l96_19 = _zz_when_Fp16Ops_l90_146[0];
  assign _zz_when_Fp16Ops_l565_63 = (_zz_when_Fp16Ops_l90_145 ? _zz__zz_when_Fp16Ops_l565_63 : _zz__zz_when_Fp16Ops_l565_63_2);
  assign _zz_when_Fp16Ops_l565_64 = (_zz__zz_when_Fp16Ops_l565_64 + 5'h01);
  assign when_Fp16Ops_l243_12 = (_zz_when_Fp16Ops_l230_33 == 5'h1f);
  assign _zz_when_Fp16Ops_l565_66 = scale_regs_6[15];
  assign _zz_when_Fp16Ops_l230_34 = scale_regs_6[14 : 10];
  assign _zz_when_Fp16Ops_l231_13 = scale_regs_6[9 : 0];
  assign when_Fp16Ops_l230_13 = (_zz_when_Fp16Ops_l230_34 == 5'h0);
  assign when_Fp16Ops_l231_13 = (_zz_when_Fp16Ops_l231_13 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_13) begin
      if(when_Fp16Ops_l231_13) begin
        _zz_when_Fp16Ops_l565_65 = {_zz_when_Fp16Ops_l565_66,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_65 = {{_zz_when_Fp16Ops_l565_66,_zz__zz_when_Fp16Ops_l565_65},{_zz__zz_when_Fp16Ops_l565_65_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_13) begin
        _zz_when_Fp16Ops_l565_65 = {{{_zz_when_Fp16Ops_l565_66,8'hff},_zz_when_Fp16Ops_l231_13},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_65 = {{{_zz_when_Fp16Ops_l565_66,_zz__zz_when_Fp16Ops_l565_65_4},_zz_when_Fp16Ops_l231_13},13'h0};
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
      _zz_when_Fp16Ops_l565_67 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_20) begin
        _zz_when_Fp16Ops_l565_67 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_20) begin
          _zz_when_Fp16Ops_l565_67 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_20) begin
            _zz_when_Fp16Ops_l565_67 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_67 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_20 = _zz_when_Fp16Ops_l90_153[2];
  assign when_Fp16Ops_l94_20 = _zz_when_Fp16Ops_l90_153[1];
  assign when_Fp16Ops_l96_20 = _zz_when_Fp16Ops_l90_153[0];
  assign _zz_when_Fp16Ops_l565_68 = (_zz_when_Fp16Ops_l90_152 ? _zz__zz_when_Fp16Ops_l565_68 : _zz__zz_when_Fp16Ops_l565_68_2);
  assign _zz_when_Fp16Ops_l565_69 = (_zz__zz_when_Fp16Ops_l565_69 + 5'h01);
  assign when_Fp16Ops_l243_13 = (_zz_when_Fp16Ops_l230_34 == 5'h1f);
  assign _zz_when_Fp16Ops_l515_19 = (_zz_when_Fp16Ops_l565_60[31] ^ _zz_when_Fp16Ops_l565_65[31]);
  assign when_Fp16Ops_l565_6 = (((_zz_when_Fp16Ops_l565_60[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_60[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l565_65[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_65[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l565_6) begin
      _zz_when_Fp16Ops_l515_18 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l567_6) begin
        _zz_when_Fp16Ops_l515_18 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l569_6) begin
          _zz_when_Fp16Ops_l515_18 = {{_zz_when_Fp16Ops_l515_19,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l571_6) begin
            _zz_when_Fp16Ops_l515_18 = {_zz_when_Fp16Ops_l515_19,31'h0};
          end else begin
            if(when_Fp16Ops_l603_6) begin
              _zz_when_Fp16Ops_l515_18 = {{_zz_when_Fp16Ops_l515_19,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l605_6) begin
                _zz_when_Fp16Ops_l515_18 = {_zz_when_Fp16Ops_l515_19,31'h0};
              end else begin
                _zz_when_Fp16Ops_l515_18 = {{_zz_when_Fp16Ops_l515_19,_zz__zz_when_Fp16Ops_l515_18},_zz_when_Fp16Ops_l515_20};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l587_6 = ({1'b1,_zz_when_Fp16Ops_l565_60[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l565_65[22 : 0]});
  assign when_Fp16Ops_l587_6 = _zz_when_Fp16Ops_l587_6[47];
  always @(*) begin
    if(when_Fp16Ops_l587_6) begin
      _zz_when_Fp16Ops_l600_18 = _zz_when_Fp16Ops_l587_6[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l600_18 = _zz_when_Fp16Ops_l587_6[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l587_6) begin
      _zz_when_Fp16Ops_l600_19 = _zz_when_Fp16Ops_l587_6[23];
    end else begin
      _zz_when_Fp16Ops_l600_19 = _zz_when_Fp16Ops_l587_6[22];
    end
  end

  assign _zz_when_Fp16Ops_l600_20 = (_zz__zz_when_Fp16Ops_l600_20 + _zz__zz_when_Fp16Ops_l600_20_1);
  assign when_Fp16Ops_l600_6 = _zz_when_Fp16Ops_l600_20[23];
  assign _zz_when_Fp16Ops_l603_6 = ($signed(_zz__zz_when_Fp16Ops_l603_6_1) + $signed(_zz__zz_when_Fp16Ops_l603_6_13));
  always @(*) begin
    if(when_Fp16Ops_l600_6) begin
      _zz_when_Fp16Ops_l515_20 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l515_20 = _zz_when_Fp16Ops_l600_20[22 : 0];
    end
  end

  assign when_Fp16Ops_l603_6 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l603_6));
  assign when_Fp16Ops_l605_6 = ($signed(_zz_when_Fp16Ops_l603_6) <= $signed(10'h0));
  assign when_Fp16Ops_l567_6 = ((((_zz_when_Fp16Ops_l565_60[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_60[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l565_65[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l565_60[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l565_65[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_65[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l569_6 = (((_zz_when_Fp16Ops_l565_60[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_60[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l565_65[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_65[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l571_6 = ((_zz_when_Fp16Ops_l565_60[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l565_65[30 : 0] == 31'h0));
  assign _zz_dequant_fp16_6_1 = _zz_when_Fp16Ops_l515_18[31];
  assign _zz_dequant_fp16_6_2 = {1'b1,_zz_when_Fp16Ops_l515_18[22 : 0]};
  assign _zz_when_Fp16Ops_l492_6 = ($signed(_zz__zz_when_Fp16Ops_l492_6) - $signed(10'h070));
  assign when_Fp16Ops_l492_6 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_6));
  assign when_Fp16Ops_l480_6 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_6)) && ($signed(_zz_when_Fp16Ops_l492_6) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_6 = (($signed(_zz_when_Fp16Ops_l492_6) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_6)));
  assign _zz_dequant_fp16_6_3 = {8'h0,_zz_dequant_fp16_6_2};
  assign _zz_dequant_fp16_6_4 = (_zz__zz_dequant_fp16_6_4 - 5'h02);
  assign _zz_dequant_fp16_6_5 = (_zz_dequant_fp16_6_3 >>> _zz_dequant_fp16_6_4);
  always @(*) begin
    if(when_Fp16Ops_l480_6) begin
      _zz_dequant_fp16_6_6 = _zz_dequant_fp16_6_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_6) begin
        _zz_dequant_fp16_6_6 = _zz_dequant_fp16_6_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_6) begin
          _zz_dequant_fp16_6_6 = 10'h0;
        end else begin
          _zz_dequant_fp16_6_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_6) begin
      _zz_dequant_fp16_6_7 = _zz_dequant_fp16_6_2[12];
    end else begin
      if(when_Fp16Ops_l486_6) begin
        _zz_dequant_fp16_6_7 = _zz_dequant_fp16_6_5[1];
      end else begin
        if(when_Fp16Ops_l492_6) begin
          _zz_dequant_fp16_6_7 = 1'b0;
        end else begin
          _zz_dequant_fp16_6_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_6) begin
      _zz_dequant_fp16_6_8 = _zz_dequant_fp16_6_2[11];
    end else begin
      if(when_Fp16Ops_l486_6) begin
        _zz_dequant_fp16_6_8 = _zz_dequant_fp16_6_5[0];
      end else begin
        if(when_Fp16Ops_l492_6) begin
          _zz_dequant_fp16_6_8 = 1'b0;
        end else begin
          _zz_dequant_fp16_6_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_6) begin
      _zz_dequant_fp16_6_9 = (|_zz_dequant_fp16_6_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_6) begin
        _zz_dequant_fp16_6_9 = (|(_zz_dequant_fp16_6_3 & _zz__zz_dequant_fp16_6_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_6) begin
          _zz_dequant_fp16_6_9 = 1'b0;
        end else begin
          _zz_dequant_fp16_6_9 = (|_zz_dequant_fp16_6_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_6) begin
      _zz_when_Fp16Ops_l518_18 = _zz_when_Fp16Ops_l492_6;
    end else begin
      if(when_Fp16Ops_l486_6) begin
        _zz_when_Fp16Ops_l518_18 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_6) begin
          _zz_when_Fp16Ops_l518_18 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_18 = 10'h0;
        end
      end
    end
  end

  assign _zz_dequant_fp16_6_10 = (_zz__zz_dequant_fp16_6_10 + _zz__zz_dequant_fp16_6_10_1);
  assign _zz_when_Fp16Ops_l518_19 = _zz_dequant_fp16_6_10[10];
  assign _zz_when_Fp16Ops_l518_20 = ($signed(_zz_when_Fp16Ops_l518_18) + $signed(_zz__zz_when_Fp16Ops_l518_20));
  assign _zz_dequant_fp16_6_11 = (_zz_when_Fp16Ops_l518_19 ? 10'h0 : _zz_dequant_fp16_6_10[9 : 0]);
  assign when_Fp16Ops_l515_6 = ((_zz_when_Fp16Ops_l515_18[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_18[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_6) begin
      _zz_dequant_fp16_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_6) begin
        _zz_dequant_fp16_6 = {{_zz_dequant_fp16_6_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_6) begin
          _zz_dequant_fp16_6 = {_zz_dequant_fp16_6_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518_6) begin
            _zz_dequant_fp16_6 = {{_zz_dequant_fp16_6_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_6) begin
              _zz_dequant_fp16_6 = {{_zz_dequant_fp16_6_1,5'h0},_zz_dequant_fp16_6_11};
            end else begin
              if(when_Fp16Ops_l520_6) begin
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

  assign when_Fp16Ops_l516_6 = ((_zz_when_Fp16Ops_l515_18[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_18[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_6 = (_zz_when_Fp16Ops_l515_18[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_6 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_20));
  assign when_Fp16Ops_l519_6 = ($signed(_zz_when_Fp16Ops_l518_20) == $signed(10'h0));
  assign when_Fp16Ops_l520_6 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_20));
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
  assign _zz_when_Fp16Ops_l565_71 = _zz_when_Fp16Ops_l230_35[15];
  assign _zz_when_Fp16Ops_l230_38 = _zz_when_Fp16Ops_l230_35[14 : 10];
  assign _zz_when_Fp16Ops_l231_14 = _zz_when_Fp16Ops_l230_35[9 : 0];
  assign when_Fp16Ops_l230_14 = (_zz_when_Fp16Ops_l230_38 == 5'h0);
  assign when_Fp16Ops_l231_14 = (_zz_when_Fp16Ops_l231_14 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_14) begin
      if(when_Fp16Ops_l231_14) begin
        _zz_when_Fp16Ops_l565_70 = {_zz_when_Fp16Ops_l565_71,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_70 = {{_zz_when_Fp16Ops_l565_71,_zz__zz_when_Fp16Ops_l565_70},{_zz__zz_when_Fp16Ops_l565_70_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_14) begin
        _zz_when_Fp16Ops_l565_70 = {{{_zz_when_Fp16Ops_l565_71,8'hff},_zz_when_Fp16Ops_l231_14},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_70 = {{{_zz_when_Fp16Ops_l565_71,_zz__zz_when_Fp16Ops_l565_70_4},_zz_when_Fp16Ops_l231_14},13'h0};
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
      _zz_when_Fp16Ops_l565_72 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_22) begin
        _zz_when_Fp16Ops_l565_72 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_22) begin
          _zz_when_Fp16Ops_l565_72 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_22) begin
            _zz_when_Fp16Ops_l565_72 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_72 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_22 = _zz_when_Fp16Ops_l90_168[2];
  assign when_Fp16Ops_l94_22 = _zz_when_Fp16Ops_l90_168[1];
  assign when_Fp16Ops_l96_22 = _zz_when_Fp16Ops_l90_168[0];
  assign _zz_when_Fp16Ops_l565_73 = (_zz_when_Fp16Ops_l90_167 ? _zz__zz_when_Fp16Ops_l565_73 : _zz__zz_when_Fp16Ops_l565_73_2);
  assign _zz_when_Fp16Ops_l565_74 = (_zz__zz_when_Fp16Ops_l565_74 + 5'h01);
  assign when_Fp16Ops_l243_14 = (_zz_when_Fp16Ops_l230_38 == 5'h1f);
  assign _zz_when_Fp16Ops_l565_76 = scale_regs_7[15];
  assign _zz_when_Fp16Ops_l230_39 = scale_regs_7[14 : 10];
  assign _zz_when_Fp16Ops_l231_15 = scale_regs_7[9 : 0];
  assign when_Fp16Ops_l230_15 = (_zz_when_Fp16Ops_l230_39 == 5'h0);
  assign when_Fp16Ops_l231_15 = (_zz_when_Fp16Ops_l231_15 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_15) begin
      if(when_Fp16Ops_l231_15) begin
        _zz_when_Fp16Ops_l565_75 = {_zz_when_Fp16Ops_l565_76,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_75 = {{_zz_when_Fp16Ops_l565_76,_zz__zz_when_Fp16Ops_l565_75},{_zz__zz_when_Fp16Ops_l565_75_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_15) begin
        _zz_when_Fp16Ops_l565_75 = {{{_zz_when_Fp16Ops_l565_76,8'hff},_zz_when_Fp16Ops_l231_15},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_75 = {{{_zz_when_Fp16Ops_l565_76,_zz__zz_when_Fp16Ops_l565_75_4},_zz_when_Fp16Ops_l231_15},13'h0};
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
      _zz_when_Fp16Ops_l565_77 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_23) begin
        _zz_when_Fp16Ops_l565_77 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_23) begin
          _zz_when_Fp16Ops_l565_77 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_23) begin
            _zz_when_Fp16Ops_l565_77 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_77 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_23 = _zz_when_Fp16Ops_l90_175[2];
  assign when_Fp16Ops_l94_23 = _zz_when_Fp16Ops_l90_175[1];
  assign when_Fp16Ops_l96_23 = _zz_when_Fp16Ops_l90_175[0];
  assign _zz_when_Fp16Ops_l565_78 = (_zz_when_Fp16Ops_l90_174 ? _zz__zz_when_Fp16Ops_l565_78 : _zz__zz_when_Fp16Ops_l565_78_2);
  assign _zz_when_Fp16Ops_l565_79 = (_zz__zz_when_Fp16Ops_l565_79 + 5'h01);
  assign when_Fp16Ops_l243_15 = (_zz_when_Fp16Ops_l230_39 == 5'h1f);
  assign _zz_when_Fp16Ops_l515_22 = (_zz_when_Fp16Ops_l565_70[31] ^ _zz_when_Fp16Ops_l565_75[31]);
  assign when_Fp16Ops_l565_7 = (((_zz_when_Fp16Ops_l565_70[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_70[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l565_75[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_75[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l565_7) begin
      _zz_when_Fp16Ops_l515_21 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l567_7) begin
        _zz_when_Fp16Ops_l515_21 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l569_7) begin
          _zz_when_Fp16Ops_l515_21 = {{_zz_when_Fp16Ops_l515_22,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l571_7) begin
            _zz_when_Fp16Ops_l515_21 = {_zz_when_Fp16Ops_l515_22,31'h0};
          end else begin
            if(when_Fp16Ops_l603_7) begin
              _zz_when_Fp16Ops_l515_21 = {{_zz_when_Fp16Ops_l515_22,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l605_7) begin
                _zz_when_Fp16Ops_l515_21 = {_zz_when_Fp16Ops_l515_22,31'h0};
              end else begin
                _zz_when_Fp16Ops_l515_21 = {{_zz_when_Fp16Ops_l515_22,_zz__zz_when_Fp16Ops_l515_21},_zz_when_Fp16Ops_l515_23};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l587_7 = ({1'b1,_zz_when_Fp16Ops_l565_70[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l565_75[22 : 0]});
  assign when_Fp16Ops_l587_7 = _zz_when_Fp16Ops_l587_7[47];
  always @(*) begin
    if(when_Fp16Ops_l587_7) begin
      _zz_when_Fp16Ops_l600_21 = _zz_when_Fp16Ops_l587_7[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l600_21 = _zz_when_Fp16Ops_l587_7[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l587_7) begin
      _zz_when_Fp16Ops_l600_22 = _zz_when_Fp16Ops_l587_7[23];
    end else begin
      _zz_when_Fp16Ops_l600_22 = _zz_when_Fp16Ops_l587_7[22];
    end
  end

  assign _zz_when_Fp16Ops_l600_23 = (_zz__zz_when_Fp16Ops_l600_23 + _zz__zz_when_Fp16Ops_l600_23_1);
  assign when_Fp16Ops_l600_7 = _zz_when_Fp16Ops_l600_23[23];
  assign _zz_when_Fp16Ops_l603_7 = ($signed(_zz__zz_when_Fp16Ops_l603_7_1) + $signed(_zz__zz_when_Fp16Ops_l603_7_13));
  always @(*) begin
    if(when_Fp16Ops_l600_7) begin
      _zz_when_Fp16Ops_l515_23 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l515_23 = _zz_when_Fp16Ops_l600_23[22 : 0];
    end
  end

  assign when_Fp16Ops_l603_7 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l603_7));
  assign when_Fp16Ops_l605_7 = ($signed(_zz_when_Fp16Ops_l603_7) <= $signed(10'h0));
  assign when_Fp16Ops_l567_7 = ((((_zz_when_Fp16Ops_l565_70[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_70[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l565_75[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l565_70[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l565_75[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_75[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l569_7 = (((_zz_when_Fp16Ops_l565_70[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_70[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l565_75[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_75[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l571_7 = ((_zz_when_Fp16Ops_l565_70[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l565_75[30 : 0] == 31'h0));
  assign _zz_dequant_fp16_7_1 = _zz_when_Fp16Ops_l515_21[31];
  assign _zz_dequant_fp16_7_2 = {1'b1,_zz_when_Fp16Ops_l515_21[22 : 0]};
  assign _zz_when_Fp16Ops_l492_7 = ($signed(_zz__zz_when_Fp16Ops_l492_7) - $signed(10'h070));
  assign when_Fp16Ops_l492_7 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_7));
  assign when_Fp16Ops_l480_7 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_7)) && ($signed(_zz_when_Fp16Ops_l492_7) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_7 = (($signed(_zz_when_Fp16Ops_l492_7) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_7)));
  assign _zz_dequant_fp16_7_3 = {8'h0,_zz_dequant_fp16_7_2};
  assign _zz_dequant_fp16_7_4 = (_zz__zz_dequant_fp16_7_4 - 5'h02);
  assign _zz_dequant_fp16_7_5 = (_zz_dequant_fp16_7_3 >>> _zz_dequant_fp16_7_4);
  always @(*) begin
    if(when_Fp16Ops_l480_7) begin
      _zz_dequant_fp16_7_6 = _zz_dequant_fp16_7_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_7) begin
        _zz_dequant_fp16_7_6 = _zz_dequant_fp16_7_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_7) begin
          _zz_dequant_fp16_7_6 = 10'h0;
        end else begin
          _zz_dequant_fp16_7_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_7) begin
      _zz_dequant_fp16_7_7 = _zz_dequant_fp16_7_2[12];
    end else begin
      if(when_Fp16Ops_l486_7) begin
        _zz_dequant_fp16_7_7 = _zz_dequant_fp16_7_5[1];
      end else begin
        if(when_Fp16Ops_l492_7) begin
          _zz_dequant_fp16_7_7 = 1'b0;
        end else begin
          _zz_dequant_fp16_7_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_7) begin
      _zz_dequant_fp16_7_8 = _zz_dequant_fp16_7_2[11];
    end else begin
      if(when_Fp16Ops_l486_7) begin
        _zz_dequant_fp16_7_8 = _zz_dequant_fp16_7_5[0];
      end else begin
        if(when_Fp16Ops_l492_7) begin
          _zz_dequant_fp16_7_8 = 1'b0;
        end else begin
          _zz_dequant_fp16_7_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_7) begin
      _zz_dequant_fp16_7_9 = (|_zz_dequant_fp16_7_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_7) begin
        _zz_dequant_fp16_7_9 = (|(_zz_dequant_fp16_7_3 & _zz__zz_dequant_fp16_7_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_7) begin
          _zz_dequant_fp16_7_9 = 1'b0;
        end else begin
          _zz_dequant_fp16_7_9 = (|_zz_dequant_fp16_7_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_7) begin
      _zz_when_Fp16Ops_l518_21 = _zz_when_Fp16Ops_l492_7;
    end else begin
      if(when_Fp16Ops_l486_7) begin
        _zz_when_Fp16Ops_l518_21 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_7) begin
          _zz_when_Fp16Ops_l518_21 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_21 = 10'h0;
        end
      end
    end
  end

  assign _zz_dequant_fp16_7_10 = (_zz__zz_dequant_fp16_7_10 + _zz__zz_dequant_fp16_7_10_1);
  assign _zz_when_Fp16Ops_l518_22 = _zz_dequant_fp16_7_10[10];
  assign _zz_when_Fp16Ops_l518_23 = ($signed(_zz_when_Fp16Ops_l518_21) + $signed(_zz__zz_when_Fp16Ops_l518_23));
  assign _zz_dequant_fp16_7_11 = (_zz_when_Fp16Ops_l518_22 ? 10'h0 : _zz_dequant_fp16_7_10[9 : 0]);
  assign when_Fp16Ops_l515_7 = ((_zz_when_Fp16Ops_l515_21[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_21[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_7) begin
      _zz_dequant_fp16_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_7) begin
        _zz_dequant_fp16_7 = {{_zz_dequant_fp16_7_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_7) begin
          _zz_dequant_fp16_7 = {_zz_dequant_fp16_7_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518_7) begin
            _zz_dequant_fp16_7 = {{_zz_dequant_fp16_7_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_7) begin
              _zz_dequant_fp16_7 = {{_zz_dequant_fp16_7_1,5'h0},_zz_dequant_fp16_7_11};
            end else begin
              if(when_Fp16Ops_l520_7) begin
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

  assign when_Fp16Ops_l516_7 = ((_zz_when_Fp16Ops_l515_21[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_21[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_7 = (_zz_when_Fp16Ops_l515_21[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_7 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_23));
  assign when_Fp16Ops_l519_7 = ($signed(_zz_when_Fp16Ops_l518_23) == $signed(10'h0));
  assign when_Fp16Ops_l520_7 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_23));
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
  assign _zz_when_Fp16Ops_l565_81 = _zz_when_Fp16Ops_l230_40[15];
  assign _zz_when_Fp16Ops_l230_41 = _zz_when_Fp16Ops_l230_40[14 : 10];
  assign _zz_when_Fp16Ops_l231_16 = _zz_when_Fp16Ops_l230_40[9 : 0];
  assign when_Fp16Ops_l230_16 = (_zz_when_Fp16Ops_l230_41 == 5'h0);
  assign when_Fp16Ops_l231_16 = (_zz_when_Fp16Ops_l231_16 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_16) begin
      if(when_Fp16Ops_l231_16) begin
        _zz_when_Fp16Ops_l565_80 = {_zz_when_Fp16Ops_l565_81,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_80 = {{_zz_when_Fp16Ops_l565_81,_zz__zz_when_Fp16Ops_l565_80},{_zz__zz_when_Fp16Ops_l565_80_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_16) begin
        _zz_when_Fp16Ops_l565_80 = {{{_zz_when_Fp16Ops_l565_81,8'hff},_zz_when_Fp16Ops_l231_16},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_80 = {{{_zz_when_Fp16Ops_l565_81,_zz__zz_when_Fp16Ops_l565_80_4},_zz_when_Fp16Ops_l231_16},13'h0};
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
      _zz_when_Fp16Ops_l565_82 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_24) begin
        _zz_when_Fp16Ops_l565_82 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_24) begin
          _zz_when_Fp16Ops_l565_82 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_24) begin
            _zz_when_Fp16Ops_l565_82 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_82 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_24 = _zz_when_Fp16Ops_l90_182[2];
  assign when_Fp16Ops_l94_24 = _zz_when_Fp16Ops_l90_182[1];
  assign when_Fp16Ops_l96_24 = _zz_when_Fp16Ops_l90_182[0];
  assign _zz_when_Fp16Ops_l565_83 = (_zz_when_Fp16Ops_l90_181 ? _zz__zz_when_Fp16Ops_l565_83 : _zz__zz_when_Fp16Ops_l565_83_2);
  assign _zz_when_Fp16Ops_l565_84 = (_zz__zz_when_Fp16Ops_l565_84 + 5'h01);
  assign when_Fp16Ops_l243_16 = (_zz_when_Fp16Ops_l230_41 == 5'h1f);
  assign _zz_when_Fp16Ops_l565_86 = act_fp16[15];
  assign _zz_when_Fp16Ops_l230_42 = act_fp16[14 : 10];
  assign _zz_when_Fp16Ops_l231_17 = act_fp16[9 : 0];
  assign when_Fp16Ops_l230_17 = (_zz_when_Fp16Ops_l230_42 == 5'h0);
  assign when_Fp16Ops_l231_17 = (_zz_when_Fp16Ops_l231_17 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_17) begin
      if(when_Fp16Ops_l231_17) begin
        _zz_when_Fp16Ops_l565_85 = {_zz_when_Fp16Ops_l565_86,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_85 = {{_zz_when_Fp16Ops_l565_86,_zz__zz_when_Fp16Ops_l565_85},{_zz__zz_when_Fp16Ops_l565_85_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_17) begin
        _zz_when_Fp16Ops_l565_85 = {{{_zz_when_Fp16Ops_l565_86,8'hff},_zz_when_Fp16Ops_l231_17},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_85 = {{{_zz_when_Fp16Ops_l565_86,_zz__zz_when_Fp16Ops_l565_85_4},_zz_when_Fp16Ops_l231_17},13'h0};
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
      _zz_when_Fp16Ops_l565_87 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_25) begin
        _zz_when_Fp16Ops_l565_87 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_25) begin
          _zz_when_Fp16Ops_l565_87 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_25) begin
            _zz_when_Fp16Ops_l565_87 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_87 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_25 = _zz_when_Fp16Ops_l90_189[2];
  assign when_Fp16Ops_l94_25 = _zz_when_Fp16Ops_l90_189[1];
  assign when_Fp16Ops_l96_25 = _zz_when_Fp16Ops_l90_189[0];
  assign _zz_when_Fp16Ops_l565_88 = (_zz_when_Fp16Ops_l90_188 ? _zz__zz_when_Fp16Ops_l565_88 : _zz__zz_when_Fp16Ops_l565_88_2);
  assign _zz_when_Fp16Ops_l565_89 = (_zz__zz_when_Fp16Ops_l565_89 + 5'h01);
  assign when_Fp16Ops_l243_17 = (_zz_when_Fp16Ops_l230_42 == 5'h1f);
  assign _zz_when_Fp16Ops_l515_25 = (_zz_when_Fp16Ops_l565_80[31] ^ _zz_when_Fp16Ops_l565_85[31]);
  assign when_Fp16Ops_l565_8 = (((_zz_when_Fp16Ops_l565_80[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_80[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l565_85[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_85[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l565_8) begin
      _zz_when_Fp16Ops_l515_24 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l567_8) begin
        _zz_when_Fp16Ops_l515_24 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l569_8) begin
          _zz_when_Fp16Ops_l515_24 = {{_zz_when_Fp16Ops_l515_25,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l571_8) begin
            _zz_when_Fp16Ops_l515_24 = {_zz_when_Fp16Ops_l515_25,31'h0};
          end else begin
            if(when_Fp16Ops_l603_8) begin
              _zz_when_Fp16Ops_l515_24 = {{_zz_when_Fp16Ops_l515_25,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l605_8) begin
                _zz_when_Fp16Ops_l515_24 = {_zz_when_Fp16Ops_l515_25,31'h0};
              end else begin
                _zz_when_Fp16Ops_l515_24 = {{_zz_when_Fp16Ops_l515_25,_zz__zz_when_Fp16Ops_l515_24},_zz_when_Fp16Ops_l515_26};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l587_8 = ({1'b1,_zz_when_Fp16Ops_l565_80[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l565_85[22 : 0]});
  assign when_Fp16Ops_l587_8 = _zz_when_Fp16Ops_l587_8[47];
  always @(*) begin
    if(when_Fp16Ops_l587_8) begin
      _zz_when_Fp16Ops_l600_24 = _zz_when_Fp16Ops_l587_8[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l600_24 = _zz_when_Fp16Ops_l587_8[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l587_8) begin
      _zz_when_Fp16Ops_l600_25 = _zz_when_Fp16Ops_l587_8[23];
    end else begin
      _zz_when_Fp16Ops_l600_25 = _zz_when_Fp16Ops_l587_8[22];
    end
  end

  assign _zz_when_Fp16Ops_l600_26 = (_zz__zz_when_Fp16Ops_l600_26 + _zz__zz_when_Fp16Ops_l600_26_1);
  assign when_Fp16Ops_l600_8 = _zz_when_Fp16Ops_l600_26[23];
  assign _zz_when_Fp16Ops_l603_8 = ($signed(_zz__zz_when_Fp16Ops_l603_8_1) + $signed(_zz__zz_when_Fp16Ops_l603_8_13));
  always @(*) begin
    if(when_Fp16Ops_l600_8) begin
      _zz_when_Fp16Ops_l515_26 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l515_26 = _zz_when_Fp16Ops_l600_26[22 : 0];
    end
  end

  assign when_Fp16Ops_l603_8 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l603_8));
  assign when_Fp16Ops_l605_8 = ($signed(_zz_when_Fp16Ops_l603_8) <= $signed(10'h0));
  assign when_Fp16Ops_l567_8 = ((((_zz_when_Fp16Ops_l565_80[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_80[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l565_85[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l565_80[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l565_85[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_85[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l569_8 = (((_zz_when_Fp16Ops_l565_80[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_80[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l565_85[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_85[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l571_8 = ((_zz_when_Fp16Ops_l565_80[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l565_85[30 : 0] == 31'h0));
  assign _zz_when_Fp16Ops_l230_44 = _zz_when_Fp16Ops_l515_24[31];
  assign _zz_when_Fp16Ops_l518_24 = {1'b1,_zz_when_Fp16Ops_l515_24[22 : 0]};
  assign _zz_when_Fp16Ops_l492_8 = ($signed(_zz__zz_when_Fp16Ops_l492_8) - $signed(10'h070));
  assign when_Fp16Ops_l492_8 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_8));
  assign when_Fp16Ops_l480_8 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_8)) && ($signed(_zz_when_Fp16Ops_l492_8) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_8 = (($signed(_zz_when_Fp16Ops_l492_8) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_8)));
  assign _zz_when_Fp16Ops_l518_25 = {8'h0,_zz_when_Fp16Ops_l518_24};
  assign _zz_when_Fp16Ops_l518_26 = (_zz__zz_when_Fp16Ops_l518_26 - 5'h02);
  assign _zz_when_Fp16Ops_l518_27 = (_zz_when_Fp16Ops_l518_25 >>> _zz_when_Fp16Ops_l518_26);
  always @(*) begin
    if(when_Fp16Ops_l480_8) begin
      _zz_when_Fp16Ops_l518_28 = _zz_when_Fp16Ops_l518_24[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_8) begin
        _zz_when_Fp16Ops_l518_28 = _zz_when_Fp16Ops_l518_27[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_8) begin
          _zz_when_Fp16Ops_l518_28 = 10'h0;
        end else begin
          _zz_when_Fp16Ops_l518_28 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_8) begin
      _zz_when_Fp16Ops_l518_29 = _zz_when_Fp16Ops_l518_24[12];
    end else begin
      if(when_Fp16Ops_l486_8) begin
        _zz_when_Fp16Ops_l518_29 = _zz_when_Fp16Ops_l518_27[1];
      end else begin
        if(when_Fp16Ops_l492_8) begin
          _zz_when_Fp16Ops_l518_29 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l518_29 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_8) begin
      _zz_when_Fp16Ops_l518_30 = _zz_when_Fp16Ops_l518_24[11];
    end else begin
      if(when_Fp16Ops_l486_8) begin
        _zz_when_Fp16Ops_l518_30 = _zz_when_Fp16Ops_l518_27[0];
      end else begin
        if(when_Fp16Ops_l492_8) begin
          _zz_when_Fp16Ops_l518_30 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l518_30 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_8) begin
      _zz_when_Fp16Ops_l518_31 = (|_zz_when_Fp16Ops_l518_24[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_8) begin
        _zz_when_Fp16Ops_l518_31 = (|(_zz_when_Fp16Ops_l518_25 & _zz__zz_when_Fp16Ops_l518_31[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_8) begin
          _zz_when_Fp16Ops_l518_31 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l518_31 = (|_zz_when_Fp16Ops_l518_24);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_8) begin
      _zz_when_Fp16Ops_l518_32 = _zz_when_Fp16Ops_l492_8;
    end else begin
      if(when_Fp16Ops_l486_8) begin
        _zz_when_Fp16Ops_l518_32 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_8) begin
          _zz_when_Fp16Ops_l518_32 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_32 = 10'h0;
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l518_33 = (_zz__zz_when_Fp16Ops_l518_33 + _zz__zz_when_Fp16Ops_l518_33_1);
  assign _zz_when_Fp16Ops_l518_34 = _zz_when_Fp16Ops_l518_33[10];
  assign _zz_when_Fp16Ops_l518_35 = ($signed(_zz_when_Fp16Ops_l518_32) + $signed(_zz__zz_when_Fp16Ops_l518_35));
  assign _zz_when_Fp16Ops_l230_45 = (_zz_when_Fp16Ops_l518_34 ? 10'h0 : _zz_when_Fp16Ops_l518_33[9 : 0]);
  assign when_Fp16Ops_l515_8 = ((_zz_when_Fp16Ops_l515_24[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_24[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_8) begin
      _zz_when_Fp16Ops_l230_43 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_8) begin
        _zz_when_Fp16Ops_l230_43 = {{_zz_when_Fp16Ops_l230_44,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_8) begin
          _zz_when_Fp16Ops_l230_43 = {_zz_when_Fp16Ops_l230_44,15'h0};
        end else begin
          if(when_Fp16Ops_l518_8) begin
            _zz_when_Fp16Ops_l230_43 = {{_zz_when_Fp16Ops_l230_44,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_8) begin
              _zz_when_Fp16Ops_l230_43 = {{_zz_when_Fp16Ops_l230_44,5'h0},_zz_when_Fp16Ops_l230_45};
            end else begin
              if(when_Fp16Ops_l520_8) begin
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

  assign when_Fp16Ops_l516_8 = ((_zz_when_Fp16Ops_l515_24[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_24[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_8 = (_zz_when_Fp16Ops_l515_24[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_8 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_35));
  assign when_Fp16Ops_l519_8 = ($signed(_zz_when_Fp16Ops_l518_35) == $signed(10'h0));
  assign when_Fp16Ops_l520_8 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_35));
  assign _zz_when_Fp16Ops_l325_1 = _zz_when_Fp16Ops_l230_43[15];
  assign _zz_when_Fp16Ops_l230_46 = _zz_when_Fp16Ops_l230_43[14 : 10];
  assign _zz_when_Fp16Ops_l231_18 = _zz_when_Fp16Ops_l230_43[9 : 0];
  assign when_Fp16Ops_l230_18 = (_zz_when_Fp16Ops_l230_46 == 5'h0);
  assign when_Fp16Ops_l231_18 = (_zz_when_Fp16Ops_l231_18 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_18) begin
      if(when_Fp16Ops_l231_18) begin
        _zz_when_Fp16Ops_l325 = {_zz_when_Fp16Ops_l325_1,31'h0};
      end else begin
        _zz_when_Fp16Ops_l325 = {{_zz_when_Fp16Ops_l325_1,_zz__zz_when_Fp16Ops_l325},{_zz__zz_when_Fp16Ops_l325_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_18) begin
        _zz_when_Fp16Ops_l325 = {{{_zz_when_Fp16Ops_l325_1,8'hff},_zz_when_Fp16Ops_l231_18},13'h0};
      end else begin
        _zz_when_Fp16Ops_l325 = {{{_zz_when_Fp16Ops_l325_1,_zz__zz_when_Fp16Ops_l325_6},_zz_when_Fp16Ops_l231_18},13'h0};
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
      _zz_when_Fp16Ops_l325_2 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_26) begin
        _zz_when_Fp16Ops_l325_2 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_26) begin
          _zz_when_Fp16Ops_l325_2 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_26) begin
            _zz_when_Fp16Ops_l325_2 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l325_2 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_26 = _zz_when_Fp16Ops_l90_196[2];
  assign when_Fp16Ops_l94_26 = _zz_when_Fp16Ops_l90_196[1];
  assign when_Fp16Ops_l96_26 = _zz_when_Fp16Ops_l90_196[0];
  assign _zz_when_Fp16Ops_l325_3 = (_zz_when_Fp16Ops_l90_195 ? _zz__zz_when_Fp16Ops_l325_3 : _zz__zz_when_Fp16Ops_l325_3_2);
  assign _zz_when_Fp16Ops_l325_4 = (_zz__zz_when_Fp16Ops_l325_4 + 5'h01);
  assign when_Fp16Ops_l243_18 = (_zz_when_Fp16Ops_l230_46 == 5'h1f);
  assign _zz_when_Fp16Ops_l315 = accum_fp_0[31];
  assign _zz_when_Fp16Ops_l315_1 = _zz_when_Fp16Ops_l325[31];
  assign _zz_when_Fp16Ops_l350 = accum_fp_0[30 : 23];
  assign _zz_when_Fp16Ops_l350_1 = _zz_when_Fp16Ops_l325[30 : 23];
  assign when_Fp16Ops_l324 = (accum_fp_0[30 : 0] == 31'h0);
  assign when_Fp16Ops_l325 = (_zz_when_Fp16Ops_l325[30 : 0] == 31'h0);
  assign when_Fp16Ops_l318 = ((accum_fp_0[30 : 23] == 8'hff) && (accum_fp_0[22 : 0] == 23'h0));
  assign when_Fp16Ops_l319 = ((_zz_when_Fp16Ops_l325[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l325[22 : 0] == 23'h0));
  assign when_Fp16Ops_l313 = (((accum_fp_0[30 : 23] == 8'hff) && (accum_fp_0[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l325[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l325[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l313) begin
      _zz_accum_fp_0 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l314) begin
        if(when_Fp16Ops_l315) begin
          _zz_accum_fp_0 = 32'h7fc00000;
        end else begin
          _zz_accum_fp_0 = accum_fp_0;
        end
      end else begin
        if(when_Fp16Ops_l318) begin
          _zz_accum_fp_0 = accum_fp_0;
        end else begin
          if(when_Fp16Ops_l319) begin
            _zz_accum_fp_0 = _zz_when_Fp16Ops_l325;
          end else begin
            if(when_Fp16Ops_l320) begin
              _zz_accum_fp_0 = {(_zz_when_Fp16Ops_l315 && _zz_when_Fp16Ops_l315_1),31'h0};
            end else begin
              if(when_Fp16Ops_l324) begin
                _zz_accum_fp_0 = _zz_when_Fp16Ops_l325;
              end else begin
                if(when_Fp16Ops_l325) begin
                  _zz_accum_fp_0 = accum_fp_0;
                end else begin
                  if(when_Fp16Ops_l368) begin
                    _zz_accum_fp_0 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l406) begin
                      _zz_accum_fp_0 = {{_zz_when_Fp16Ops_l364_3,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l409) begin
                        _zz_accum_fp_0 = {{_zz_when_Fp16Ops_l364_3,_zz__zz_accum_fp_0},_zz_accum_fp_0_7};
                      end else begin
                        if(when_Fp16Ops_l412) begin
                          _zz_accum_fp_0 = {{_zz_when_Fp16Ops_l364_3,(_zz_accum_fp_0_14 ? 8'h01 : 8'h0)},(_zz_accum_fp_0_14 ? 23'h0 : _zz_accum_fp_0_13[22 : 0])};
                        end else begin
                          _zz_accum_fp_0 = {_zz_when_Fp16Ops_l364_3,31'h0};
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

  assign when_Fp16Ops_l315 = (_zz_when_Fp16Ops_l315 != _zz_when_Fp16Ops_l315_1);
  assign _zz_when_Fp16Ops_l350_2 = (_zz_when_Fp16Ops_l350 == 8'h0);
  assign _zz_when_Fp16Ops_l350_3 = (_zz_when_Fp16Ops_l350_1 == 8'h0);
  assign _zz_when_Fp16Ops_l350_4 = (_zz_when_Fp16Ops_l350_2 ? 8'h01 : _zz_when_Fp16Ops_l350);
  assign _zz_when_Fp16Ops_l350_5 = (_zz_when_Fp16Ops_l350_3 ? 8'h01 : _zz_when_Fp16Ops_l350_1);
  assign _zz_when_Fp16Ops_l364 = {(_zz_when_Fp16Ops_l350_2 ? 1'b0 : 1'b1),accum_fp_0[22 : 0]};
  assign _zz_when_Fp16Ops_l364_1 = {(_zz_when_Fp16Ops_l350_3 ? 1'b0 : 1'b1),_zz_when_Fp16Ops_l325[22 : 0]};
  assign _zz_when_Fp16Ops_l364_2 = ((_zz_when_Fp16Ops_l350_4 < _zz_when_Fp16Ops_l350_5) || ((_zz_when_Fp16Ops_l350_5 == _zz_when_Fp16Ops_l350_4) && (_zz_when_Fp16Ops_l364 < _zz_when_Fp16Ops_l364_1)));
  assign _zz_when_Fp16Ops_l364_3 = (_zz_when_Fp16Ops_l364_2 ? _zz_when_Fp16Ops_l315_1 : _zz_when_Fp16Ops_l315);
  assign _zz_when_Fp16Ops_l350_6 = (_zz_when_Fp16Ops_l364_2 ? _zz_when_Fp16Ops_l350_5 : _zz_when_Fp16Ops_l350_4);
  assign _zz_when_Fp16Ops_l350_7 = (_zz_when_Fp16Ops_l350_6 - (_zz_when_Fp16Ops_l364_2 ? _zz_when_Fp16Ops_l350_4 : _zz_when_Fp16Ops_l350_5));
  assign _zz_when_Fp16Ops_l368 = {(_zz_when_Fp16Ops_l364_2 ? _zz_when_Fp16Ops_l364_1 : _zz_when_Fp16Ops_l364),3'b000};
  assign _zz_accum_fp_0_1 = {(_zz_when_Fp16Ops_l364_2 ? _zz_when_Fp16Ops_l364 : _zz_when_Fp16Ops_l364_1),3'b000};
  assign when_Fp16Ops_l350 = (8'h1b <= _zz_when_Fp16Ops_l350_7);
  always @(*) begin
    if(when_Fp16Ops_l350) begin
      _zz_when_Fp16Ops_l368_1 = 27'h0;
    end else begin
      _zz_when_Fp16Ops_l368_1 = (_zz_accum_fp_0_1 >>> _zz__zz_when_Fp16Ops_l368_1);
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l350) begin
      _zz_accum_fp_0_2 = (|_zz_accum_fp_0_1);
    end else begin
      _zz_accum_fp_0_2 = (|(_zz_accum_fp_0_1 & _zz__zz_accum_fp_0_2[26 : 0]));
    end
  end

  assign _zz_when_Fp16Ops_l368_2 = (_zz_when_Fp16Ops_l368_1 | _zz__zz_when_Fp16Ops_l368_2);
  assign when_Fp16Ops_l364 = (_zz_when_Fp16Ops_l364_3 != (_zz_when_Fp16Ops_l364_2 ? _zz_when_Fp16Ops_l315 : _zz_when_Fp16Ops_l315_1));
  always @(*) begin
    if(when_Fp16Ops_l364) begin
      _zz_when_Fp16Ops_l368_3 = (_zz__zz_when_Fp16Ops_l368_3 - _zz__zz_when_Fp16Ops_l368_3_1);
    end else begin
      _zz_when_Fp16Ops_l368_3 = (_zz__zz_when_Fp16Ops_l368_3_2 + _zz__zz_when_Fp16Ops_l368_3_3);
    end
  end

  assign when_Fp16Ops_l368 = (_zz_when_Fp16Ops_l368_3 == 28'h0);
  assign _zz_when_Fp16Ops_l377 = {20'd0, _zz_when_Fp16Ops_l368_3};
  assign _zz_when_Fp16Ops_l377_1 = _zz_when_Fp16Ops_l377[47 : 16];
  assign _zz_when_Fp16Ops_l377_2 = _zz_when_Fp16Ops_l377_1[31 : 16];
  assign _zz_when_Fp16Ops_l377_3 = (_zz_when_Fp16Ops_l377_2 == 16'h0);
  assign _zz_when_Fp16Ops_l90_197 = (_zz_when_Fp16Ops_l377_3 ? _zz_when_Fp16Ops_l377_1[15 : 0] : _zz_when_Fp16Ops_l377_2);
  assign _zz_when_Fp16Ops_l90_198 = _zz_when_Fp16Ops_l90_197[15 : 8];
  assign _zz_when_Fp16Ops_l90_199 = (_zz_when_Fp16Ops_l90_198 == 8'h0);
  assign _zz_when_Fp16Ops_l90_200 = (_zz_when_Fp16Ops_l90_199 ? _zz_when_Fp16Ops_l90_197[7 : 0] : _zz_when_Fp16Ops_l90_198);
  assign _zz_when_Fp16Ops_l90_201 = _zz_when_Fp16Ops_l90_200[7 : 4];
  assign _zz_when_Fp16Ops_l90_202 = (_zz_when_Fp16Ops_l90_201 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_203 = (_zz_when_Fp16Ops_l90_202 ? _zz_when_Fp16Ops_l90_200[3 : 0] : _zz_when_Fp16Ops_l90_201);
  assign when_Fp16Ops_l90_27 = _zz_when_Fp16Ops_l90_203[3];
  always @(*) begin
    if(when_Fp16Ops_l90_27) begin
      _zz_when_Fp16Ops_l377_4 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_27) begin
        _zz_when_Fp16Ops_l377_4 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_27) begin
          _zz_when_Fp16Ops_l377_4 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_27) begin
            _zz_when_Fp16Ops_l377_4 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l377_4 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_27 = _zz_when_Fp16Ops_l90_203[2];
  assign when_Fp16Ops_l94_27 = _zz_when_Fp16Ops_l90_203[1];
  assign when_Fp16Ops_l96_27 = _zz_when_Fp16Ops_l90_203[0];
  assign _zz_when_Fp16Ops_l377_5 = (_zz_when_Fp16Ops_l90_202 ? _zz__zz_when_Fp16Ops_l377_5 : _zz__zz_when_Fp16Ops_l377_5_2);
  assign _zz_when_Fp16Ops_l377_6 = (_zz_when_Fp16Ops_l90_199 ? _zz__zz_when_Fp16Ops_l377_6 : _zz__zz_when_Fp16Ops_l377_6_2);
  assign _zz_when_Fp16Ops_l90_204 = _zz_when_Fp16Ops_l377[15 : 0];
  assign _zz_when_Fp16Ops_l90_205 = _zz_when_Fp16Ops_l90_204[15 : 8];
  assign _zz_when_Fp16Ops_l377_7 = (_zz_when_Fp16Ops_l90_205 == 8'h0);
  assign _zz_when_Fp16Ops_l90_206 = (_zz_when_Fp16Ops_l377_7 ? _zz_when_Fp16Ops_l90_204[7 : 0] : _zz_when_Fp16Ops_l90_205);
  assign _zz_when_Fp16Ops_l90_207 = _zz_when_Fp16Ops_l90_206[7 : 4];
  assign _zz_when_Fp16Ops_l90_208 = (_zz_when_Fp16Ops_l90_207 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_209 = (_zz_when_Fp16Ops_l90_208 ? _zz_when_Fp16Ops_l90_206[3 : 0] : _zz_when_Fp16Ops_l90_207);
  assign when_Fp16Ops_l90_28 = _zz_when_Fp16Ops_l90_209[3];
  always @(*) begin
    if(when_Fp16Ops_l90_28) begin
      _zz_when_Fp16Ops_l377_8 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_28) begin
        _zz_when_Fp16Ops_l377_8 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_28) begin
          _zz_when_Fp16Ops_l377_8 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_28) begin
            _zz_when_Fp16Ops_l377_8 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l377_8 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_28 = _zz_when_Fp16Ops_l90_209[2];
  assign when_Fp16Ops_l94_28 = _zz_when_Fp16Ops_l90_209[1];
  assign when_Fp16Ops_l96_28 = _zz_when_Fp16Ops_l90_209[0];
  assign _zz_when_Fp16Ops_l377_9 = (_zz_when_Fp16Ops_l90_208 ? _zz__zz_when_Fp16Ops_l377_9 : _zz__zz_when_Fp16Ops_l377_9_2);
  assign _zz_when_Fp16Ops_l377_10 = (6'h2f - ((_zz_when_Fp16Ops_l377_1 == 32'h0) ? _zz__zz_when_Fp16Ops_l377_10 : (_zz_when_Fp16Ops_l377_3 ? _zz__zz_when_Fp16Ops_l377_10_6 : _zz__zz_when_Fp16Ops_l377_10_8)));
  assign when_Fp16Ops_l377 = (6'h1a < _zz_when_Fp16Ops_l377_10);
  assign _zz_when_Fp16Ops_l406_1 = _zz__zz_when_Fp16Ops_l406_1[4:0];
  always @(*) begin
    if(when_Fp16Ops_l377) begin
      _zz_accum_fp_0_3 = (_zz_when_Fp16Ops_l368_3 >>> _zz_when_Fp16Ops_l406_1);
    end else begin
      if(when_Fp16Ops_l383) begin
        _zz_accum_fp_0_3 = (_zz_when_Fp16Ops_l368_3 <<< _zz_when_Fp16Ops_l406_2);
      end else begin
        _zz_accum_fp_0_3 = _zz_when_Fp16Ops_l368_3;
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l377) begin
      _zz_accum_fp_0_4 = (|(_zz_when_Fp16Ops_l368_3 & _zz__zz_accum_fp_0_4[27 : 0]));
    end else begin
      if(when_Fp16Ops_l383) begin
        _zz_accum_fp_0_4 = 1'b0;
      end else begin
        _zz_accum_fp_0_4 = 1'b0;
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l377) begin
      _zz_when_Fp16Ops_l406 = ($signed(_zz__zz_when_Fp16Ops_l406) + $signed(_zz__zz_when_Fp16Ops_l406_3));
    end else begin
      if(when_Fp16Ops_l383) begin
        _zz_when_Fp16Ops_l406 = ($signed(_zz__zz_when_Fp16Ops_l406_5) - $signed(_zz__zz_when_Fp16Ops_l406_7));
      end else begin
        _zz_when_Fp16Ops_l406 = _zz__zz_when_Fp16Ops_l406_9;
      end
    end
  end

  assign _zz_when_Fp16Ops_l406_2 = _zz__zz_when_Fp16Ops_l406_2_1[4:0];
  assign when_Fp16Ops_l383 = (_zz_when_Fp16Ops_l377_10 < 6'h1a);
  assign _zz_accum_fp_0_5 = _zz_accum_fp_0_3[25 : 3];
  assign _zz_accum_fp_0_6 = (_zz__zz_accum_fp_0_6 + _zz__zz_accum_fp_0_6_1);
  assign _zz_when_Fp16Ops_l406_3 = _zz_accum_fp_0_6[23];
  assign _zz_when_Fp16Ops_l406_4 = ($signed(_zz_when_Fp16Ops_l406) + $signed(_zz__zz_when_Fp16Ops_l406_4_1));
  assign _zz_accum_fp_0_7 = (_zz_when_Fp16Ops_l406_3 ? 23'h0 : _zz_accum_fp_0_6[22 : 0]);
  assign when_Fp16Ops_l406 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l406_4));
  assign _zz_accum_fp_0_8 = _zz__zz_accum_fp_0_8[7:0];
  assign _zz_accum_fp_0_9 = ((8'h1a < _zz_accum_fp_0_8) ? 5'h1a : _zz__zz_accum_fp_0_9);
  assign _zz_accum_fp_0_10 = {{1'b1,_zz_accum_fp_0_7},2'b00};
  assign _zz_accum_fp_0_11 = (_zz_accum_fp_0_10 >>> _zz_accum_fp_0_9);
  assign _zz_accum_fp_0_12 = _zz_accum_fp_0_11[24 : 2];
  assign _zz_accum_fp_0_13 = (_zz__zz_accum_fp_0_13 + _zz__zz_accum_fp_0_13_1);
  assign _zz_accum_fp_0_14 = _zz_accum_fp_0_13[23];
  assign when_Fp16Ops_l409 = ($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l406_4));
  assign when_Fp16Ops_l412 = ($signed(10'h36b) <= $signed(_zz_when_Fp16Ops_l406_4));
  assign when_Fp16Ops_l314 = (when_Fp16Ops_l318 && when_Fp16Ops_l319);
  assign when_Fp16Ops_l320 = (when_Fp16Ops_l324 && when_Fp16Ops_l325);
  assign when_MacArrayV2_l264_1 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l230_47 = (activeBuf ? _zz__zz_when_Fp16Ops_l230_47 : _zz__zz_when_Fp16Ops_l230_47_1);
  assign _zz_when_Fp16Ops_l565_91 = _zz_when_Fp16Ops_l230_47[15];
  assign _zz_when_Fp16Ops_l230_48 = _zz_when_Fp16Ops_l230_47[14 : 10];
  assign _zz_when_Fp16Ops_l231_19 = _zz_when_Fp16Ops_l230_47[9 : 0];
  assign when_Fp16Ops_l230_19 = (_zz_when_Fp16Ops_l230_48 == 5'h0);
  assign when_Fp16Ops_l231_19 = (_zz_when_Fp16Ops_l231_19 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_19) begin
      if(when_Fp16Ops_l231_19) begin
        _zz_when_Fp16Ops_l565_90 = {_zz_when_Fp16Ops_l565_91,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_90 = {{_zz_when_Fp16Ops_l565_91,_zz__zz_when_Fp16Ops_l565_90},{_zz__zz_when_Fp16Ops_l565_90_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_19) begin
        _zz_when_Fp16Ops_l565_90 = {{{_zz_when_Fp16Ops_l565_91,8'hff},_zz_when_Fp16Ops_l231_19},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_90 = {{{_zz_when_Fp16Ops_l565_91,_zz__zz_when_Fp16Ops_l565_90_4},_zz_when_Fp16Ops_l231_19},13'h0};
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
      _zz_when_Fp16Ops_l565_92 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_29) begin
        _zz_when_Fp16Ops_l565_92 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_29) begin
          _zz_when_Fp16Ops_l565_92 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_29) begin
            _zz_when_Fp16Ops_l565_92 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_92 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_29 = _zz_when_Fp16Ops_l90_216[2];
  assign when_Fp16Ops_l94_29 = _zz_when_Fp16Ops_l90_216[1];
  assign when_Fp16Ops_l96_29 = _zz_when_Fp16Ops_l90_216[0];
  assign _zz_when_Fp16Ops_l565_93 = (_zz_when_Fp16Ops_l90_215 ? _zz__zz_when_Fp16Ops_l565_93 : _zz__zz_when_Fp16Ops_l565_93_2);
  assign _zz_when_Fp16Ops_l565_94 = (_zz__zz_when_Fp16Ops_l565_94 + 5'h01);
  assign when_Fp16Ops_l243_19 = (_zz_when_Fp16Ops_l230_48 == 5'h1f);
  assign _zz_when_Fp16Ops_l565_96 = act_fp16[15];
  assign _zz_when_Fp16Ops_l230_49 = act_fp16[14 : 10];
  assign _zz_when_Fp16Ops_l231_20 = act_fp16[9 : 0];
  assign when_Fp16Ops_l230_20 = (_zz_when_Fp16Ops_l230_49 == 5'h0);
  assign when_Fp16Ops_l231_20 = (_zz_when_Fp16Ops_l231_20 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_20) begin
      if(when_Fp16Ops_l231_20) begin
        _zz_when_Fp16Ops_l565_95 = {_zz_when_Fp16Ops_l565_96,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_95 = {{_zz_when_Fp16Ops_l565_96,_zz__zz_when_Fp16Ops_l565_95},{_zz__zz_when_Fp16Ops_l565_95_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_20) begin
        _zz_when_Fp16Ops_l565_95 = {{{_zz_when_Fp16Ops_l565_96,8'hff},_zz_when_Fp16Ops_l231_20},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_95 = {{{_zz_when_Fp16Ops_l565_96,_zz__zz_when_Fp16Ops_l565_95_4},_zz_when_Fp16Ops_l231_20},13'h0};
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
      _zz_when_Fp16Ops_l565_97 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_30) begin
        _zz_when_Fp16Ops_l565_97 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_30) begin
          _zz_when_Fp16Ops_l565_97 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_30) begin
            _zz_when_Fp16Ops_l565_97 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_97 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_30 = _zz_when_Fp16Ops_l90_223[2];
  assign when_Fp16Ops_l94_30 = _zz_when_Fp16Ops_l90_223[1];
  assign when_Fp16Ops_l96_30 = _zz_when_Fp16Ops_l90_223[0];
  assign _zz_when_Fp16Ops_l565_98 = (_zz_when_Fp16Ops_l90_222 ? _zz__zz_when_Fp16Ops_l565_98 : _zz__zz_when_Fp16Ops_l565_98_2);
  assign _zz_when_Fp16Ops_l565_99 = (_zz__zz_when_Fp16Ops_l565_99 + 5'h01);
  assign when_Fp16Ops_l243_20 = (_zz_when_Fp16Ops_l230_49 == 5'h1f);
  assign _zz_when_Fp16Ops_l515_28 = (_zz_when_Fp16Ops_l565_90[31] ^ _zz_when_Fp16Ops_l565_95[31]);
  assign when_Fp16Ops_l565_9 = (((_zz_when_Fp16Ops_l565_90[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_90[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l565_95[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_95[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l565_9) begin
      _zz_when_Fp16Ops_l515_27 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l567_9) begin
        _zz_when_Fp16Ops_l515_27 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l569_9) begin
          _zz_when_Fp16Ops_l515_27 = {{_zz_when_Fp16Ops_l515_28,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l571_9) begin
            _zz_when_Fp16Ops_l515_27 = {_zz_when_Fp16Ops_l515_28,31'h0};
          end else begin
            if(when_Fp16Ops_l603_9) begin
              _zz_when_Fp16Ops_l515_27 = {{_zz_when_Fp16Ops_l515_28,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l605_9) begin
                _zz_when_Fp16Ops_l515_27 = {_zz_when_Fp16Ops_l515_28,31'h0};
              end else begin
                _zz_when_Fp16Ops_l515_27 = {{_zz_when_Fp16Ops_l515_28,_zz__zz_when_Fp16Ops_l515_27},_zz_when_Fp16Ops_l515_29};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l587_9 = ({1'b1,_zz_when_Fp16Ops_l565_90[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l565_95[22 : 0]});
  assign when_Fp16Ops_l587_9 = _zz_when_Fp16Ops_l587_9[47];
  always @(*) begin
    if(when_Fp16Ops_l587_9) begin
      _zz_when_Fp16Ops_l600_27 = _zz_when_Fp16Ops_l587_9[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l600_27 = _zz_when_Fp16Ops_l587_9[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l587_9) begin
      _zz_when_Fp16Ops_l600_28 = _zz_when_Fp16Ops_l587_9[23];
    end else begin
      _zz_when_Fp16Ops_l600_28 = _zz_when_Fp16Ops_l587_9[22];
    end
  end

  assign _zz_when_Fp16Ops_l600_29 = (_zz__zz_when_Fp16Ops_l600_29 + _zz__zz_when_Fp16Ops_l600_29_1);
  assign when_Fp16Ops_l600_9 = _zz_when_Fp16Ops_l600_29[23];
  assign _zz_when_Fp16Ops_l603_9 = ($signed(_zz__zz_when_Fp16Ops_l603_9_1) + $signed(_zz__zz_when_Fp16Ops_l603_9_13));
  always @(*) begin
    if(when_Fp16Ops_l600_9) begin
      _zz_when_Fp16Ops_l515_29 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l515_29 = _zz_when_Fp16Ops_l600_29[22 : 0];
    end
  end

  assign when_Fp16Ops_l603_9 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l603_9));
  assign when_Fp16Ops_l605_9 = ($signed(_zz_when_Fp16Ops_l603_9) <= $signed(10'h0));
  assign when_Fp16Ops_l567_9 = ((((_zz_when_Fp16Ops_l565_90[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_90[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l565_95[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l565_90[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l565_95[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_95[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l569_9 = (((_zz_when_Fp16Ops_l565_90[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_90[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l565_95[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_95[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l571_9 = ((_zz_when_Fp16Ops_l565_90[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l565_95[30 : 0] == 31'h0));
  assign _zz_when_Fp16Ops_l230_51 = _zz_when_Fp16Ops_l515_27[31];
  assign _zz_when_Fp16Ops_l518_36 = {1'b1,_zz_when_Fp16Ops_l515_27[22 : 0]};
  assign _zz_when_Fp16Ops_l492_9 = ($signed(_zz__zz_when_Fp16Ops_l492_9) - $signed(10'h070));
  assign when_Fp16Ops_l492_9 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_9));
  assign when_Fp16Ops_l480_9 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_9)) && ($signed(_zz_when_Fp16Ops_l492_9) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_9 = (($signed(_zz_when_Fp16Ops_l492_9) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_9)));
  assign _zz_when_Fp16Ops_l518_37 = {8'h0,_zz_when_Fp16Ops_l518_36};
  assign _zz_when_Fp16Ops_l518_38 = (_zz__zz_when_Fp16Ops_l518_38 - 5'h02);
  assign _zz_when_Fp16Ops_l518_39 = (_zz_when_Fp16Ops_l518_37 >>> _zz_when_Fp16Ops_l518_38);
  always @(*) begin
    if(when_Fp16Ops_l480_9) begin
      _zz_when_Fp16Ops_l518_40 = _zz_when_Fp16Ops_l518_36[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_9) begin
        _zz_when_Fp16Ops_l518_40 = _zz_when_Fp16Ops_l518_39[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_9) begin
          _zz_when_Fp16Ops_l518_40 = 10'h0;
        end else begin
          _zz_when_Fp16Ops_l518_40 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_9) begin
      _zz_when_Fp16Ops_l518_41 = _zz_when_Fp16Ops_l518_36[12];
    end else begin
      if(when_Fp16Ops_l486_9) begin
        _zz_when_Fp16Ops_l518_41 = _zz_when_Fp16Ops_l518_39[1];
      end else begin
        if(when_Fp16Ops_l492_9) begin
          _zz_when_Fp16Ops_l518_41 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l518_41 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_9) begin
      _zz_when_Fp16Ops_l518_42 = _zz_when_Fp16Ops_l518_36[11];
    end else begin
      if(when_Fp16Ops_l486_9) begin
        _zz_when_Fp16Ops_l518_42 = _zz_when_Fp16Ops_l518_39[0];
      end else begin
        if(when_Fp16Ops_l492_9) begin
          _zz_when_Fp16Ops_l518_42 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l518_42 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_9) begin
      _zz_when_Fp16Ops_l518_43 = (|_zz_when_Fp16Ops_l518_36[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_9) begin
        _zz_when_Fp16Ops_l518_43 = (|(_zz_when_Fp16Ops_l518_37 & _zz__zz_when_Fp16Ops_l518_43[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_9) begin
          _zz_when_Fp16Ops_l518_43 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l518_43 = (|_zz_when_Fp16Ops_l518_36);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_9) begin
      _zz_when_Fp16Ops_l518_44 = _zz_when_Fp16Ops_l492_9;
    end else begin
      if(when_Fp16Ops_l486_9) begin
        _zz_when_Fp16Ops_l518_44 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_9) begin
          _zz_when_Fp16Ops_l518_44 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_44 = 10'h0;
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l518_45 = (_zz__zz_when_Fp16Ops_l518_45 + _zz__zz_when_Fp16Ops_l518_45_1);
  assign _zz_when_Fp16Ops_l518_46 = _zz_when_Fp16Ops_l518_45[10];
  assign _zz_when_Fp16Ops_l518_47 = ($signed(_zz_when_Fp16Ops_l518_44) + $signed(_zz__zz_when_Fp16Ops_l518_47));
  assign _zz_when_Fp16Ops_l230_52 = (_zz_when_Fp16Ops_l518_46 ? 10'h0 : _zz_when_Fp16Ops_l518_45[9 : 0]);
  assign when_Fp16Ops_l515_9 = ((_zz_when_Fp16Ops_l515_27[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_27[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_9) begin
      _zz_when_Fp16Ops_l230_50 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_9) begin
        _zz_when_Fp16Ops_l230_50 = {{_zz_when_Fp16Ops_l230_51,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_9) begin
          _zz_when_Fp16Ops_l230_50 = {_zz_when_Fp16Ops_l230_51,15'h0};
        end else begin
          if(when_Fp16Ops_l518_9) begin
            _zz_when_Fp16Ops_l230_50 = {{_zz_when_Fp16Ops_l230_51,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_9) begin
              _zz_when_Fp16Ops_l230_50 = {{_zz_when_Fp16Ops_l230_51,5'h0},_zz_when_Fp16Ops_l230_52};
            end else begin
              if(when_Fp16Ops_l520_9) begin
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

  assign when_Fp16Ops_l516_9 = ((_zz_when_Fp16Ops_l515_27[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_27[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_9 = (_zz_when_Fp16Ops_l515_27[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_9 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_47));
  assign when_Fp16Ops_l519_9 = ($signed(_zz_when_Fp16Ops_l518_47) == $signed(10'h0));
  assign when_Fp16Ops_l520_9 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_47));
  assign _zz_when_Fp16Ops_l325_6 = _zz_when_Fp16Ops_l230_50[15];
  assign _zz_when_Fp16Ops_l230_53 = _zz_when_Fp16Ops_l230_50[14 : 10];
  assign _zz_when_Fp16Ops_l231_21 = _zz_when_Fp16Ops_l230_50[9 : 0];
  assign when_Fp16Ops_l230_21 = (_zz_when_Fp16Ops_l230_53 == 5'h0);
  assign when_Fp16Ops_l231_21 = (_zz_when_Fp16Ops_l231_21 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_21) begin
      if(when_Fp16Ops_l231_21) begin
        _zz_when_Fp16Ops_l325_5 = {_zz_when_Fp16Ops_l325_6,31'h0};
      end else begin
        _zz_when_Fp16Ops_l325_5 = {{_zz_when_Fp16Ops_l325_6,_zz__zz_when_Fp16Ops_l325_5_1},{_zz__zz_when_Fp16Ops_l325_5_3[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_21) begin
        _zz_when_Fp16Ops_l325_5 = {{{_zz_when_Fp16Ops_l325_6,8'hff},_zz_when_Fp16Ops_l231_21},13'h0};
      end else begin
        _zz_when_Fp16Ops_l325_5 = {{{_zz_when_Fp16Ops_l325_6,_zz__zz_when_Fp16Ops_l325_5_5},_zz_when_Fp16Ops_l231_21},13'h0};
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
      _zz_when_Fp16Ops_l325_7 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_31) begin
        _zz_when_Fp16Ops_l325_7 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_31) begin
          _zz_when_Fp16Ops_l325_7 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_31) begin
            _zz_when_Fp16Ops_l325_7 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l325_7 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_31 = _zz_when_Fp16Ops_l90_230[2];
  assign when_Fp16Ops_l94_31 = _zz_when_Fp16Ops_l90_230[1];
  assign when_Fp16Ops_l96_31 = _zz_when_Fp16Ops_l90_230[0];
  assign _zz_when_Fp16Ops_l325_8 = (_zz_when_Fp16Ops_l90_229 ? _zz__zz_when_Fp16Ops_l325_8 : _zz__zz_when_Fp16Ops_l325_8_2);
  assign _zz_when_Fp16Ops_l325_9 = (_zz__zz_when_Fp16Ops_l325_9 + 5'h01);
  assign when_Fp16Ops_l243_21 = (_zz_when_Fp16Ops_l230_53 == 5'h1f);
  assign _zz_when_Fp16Ops_l315_2 = accum_fp_1[31];
  assign _zz_when_Fp16Ops_l315_3 = _zz_when_Fp16Ops_l325_5[31];
  assign _zz_when_Fp16Ops_l350_8 = accum_fp_1[30 : 23];
  assign _zz_when_Fp16Ops_l350_9 = _zz_when_Fp16Ops_l325_5[30 : 23];
  assign when_Fp16Ops_l324_1 = (accum_fp_1[30 : 0] == 31'h0);
  assign when_Fp16Ops_l325_1 = (_zz_when_Fp16Ops_l325_5[30 : 0] == 31'h0);
  assign when_Fp16Ops_l318_1 = ((accum_fp_1[30 : 23] == 8'hff) && (accum_fp_1[22 : 0] == 23'h0));
  assign when_Fp16Ops_l319_1 = ((_zz_when_Fp16Ops_l325_5[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l325_5[22 : 0] == 23'h0));
  assign when_Fp16Ops_l313_1 = (((accum_fp_1[30 : 23] == 8'hff) && (accum_fp_1[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l325_5[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l325_5[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l313_1) begin
      _zz_accum_fp_1 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l314_1) begin
        if(when_Fp16Ops_l315_1) begin
          _zz_accum_fp_1 = 32'h7fc00000;
        end else begin
          _zz_accum_fp_1 = accum_fp_1;
        end
      end else begin
        if(when_Fp16Ops_l318_1) begin
          _zz_accum_fp_1 = accum_fp_1;
        end else begin
          if(when_Fp16Ops_l319_1) begin
            _zz_accum_fp_1 = _zz_when_Fp16Ops_l325_5;
          end else begin
            if(when_Fp16Ops_l320_1) begin
              _zz_accum_fp_1 = {(_zz_when_Fp16Ops_l315_2 && _zz_when_Fp16Ops_l315_3),31'h0};
            end else begin
              if(when_Fp16Ops_l324_1) begin
                _zz_accum_fp_1 = _zz_when_Fp16Ops_l325_5;
              end else begin
                if(when_Fp16Ops_l325_1) begin
                  _zz_accum_fp_1 = accum_fp_1;
                end else begin
                  if(when_Fp16Ops_l368_1) begin
                    _zz_accum_fp_1 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l406_1) begin
                      _zz_accum_fp_1 = {{_zz_when_Fp16Ops_l364_7,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l409_1) begin
                        _zz_accum_fp_1 = {{_zz_when_Fp16Ops_l364_7,_zz__zz_accum_fp_1},_zz_accum_fp_1_7};
                      end else begin
                        if(when_Fp16Ops_l412_1) begin
                          _zz_accum_fp_1 = {{_zz_when_Fp16Ops_l364_7,(_zz_accum_fp_1_14 ? 8'h01 : 8'h0)},(_zz_accum_fp_1_14 ? 23'h0 : _zz_accum_fp_1_13[22 : 0])};
                        end else begin
                          _zz_accum_fp_1 = {_zz_when_Fp16Ops_l364_7,31'h0};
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

  assign when_Fp16Ops_l315_1 = (_zz_when_Fp16Ops_l315_2 != _zz_when_Fp16Ops_l315_3);
  assign _zz_when_Fp16Ops_l350_10 = (_zz_when_Fp16Ops_l350_8 == 8'h0);
  assign _zz_when_Fp16Ops_l350_11 = (_zz_when_Fp16Ops_l350_9 == 8'h0);
  assign _zz_when_Fp16Ops_l350_12 = (_zz_when_Fp16Ops_l350_10 ? 8'h01 : _zz_when_Fp16Ops_l350_8);
  assign _zz_when_Fp16Ops_l350_13 = (_zz_when_Fp16Ops_l350_11 ? 8'h01 : _zz_when_Fp16Ops_l350_9);
  assign _zz_when_Fp16Ops_l364_4 = {(_zz_when_Fp16Ops_l350_10 ? 1'b0 : 1'b1),accum_fp_1[22 : 0]};
  assign _zz_when_Fp16Ops_l364_5 = {(_zz_when_Fp16Ops_l350_11 ? 1'b0 : 1'b1),_zz_when_Fp16Ops_l325_5[22 : 0]};
  assign _zz_when_Fp16Ops_l364_6 = ((_zz_when_Fp16Ops_l350_12 < _zz_when_Fp16Ops_l350_13) || ((_zz_when_Fp16Ops_l350_13 == _zz_when_Fp16Ops_l350_12) && (_zz_when_Fp16Ops_l364_4 < _zz_when_Fp16Ops_l364_5)));
  assign _zz_when_Fp16Ops_l364_7 = (_zz_when_Fp16Ops_l364_6 ? _zz_when_Fp16Ops_l315_3 : _zz_when_Fp16Ops_l315_2);
  assign _zz_when_Fp16Ops_l350_14 = (_zz_when_Fp16Ops_l364_6 ? _zz_when_Fp16Ops_l350_13 : _zz_when_Fp16Ops_l350_12);
  assign _zz_when_Fp16Ops_l350_15 = (_zz_when_Fp16Ops_l350_14 - (_zz_when_Fp16Ops_l364_6 ? _zz_when_Fp16Ops_l350_12 : _zz_when_Fp16Ops_l350_13));
  assign _zz_when_Fp16Ops_l368_4 = {(_zz_when_Fp16Ops_l364_6 ? _zz_when_Fp16Ops_l364_5 : _zz_when_Fp16Ops_l364_4),3'b000};
  assign _zz_accum_fp_1_1 = {(_zz_when_Fp16Ops_l364_6 ? _zz_when_Fp16Ops_l364_4 : _zz_when_Fp16Ops_l364_5),3'b000};
  assign when_Fp16Ops_l350_1 = (8'h1b <= _zz_when_Fp16Ops_l350_15);
  always @(*) begin
    if(when_Fp16Ops_l350_1) begin
      _zz_when_Fp16Ops_l368_5 = 27'h0;
    end else begin
      _zz_when_Fp16Ops_l368_5 = (_zz_accum_fp_1_1 >>> _zz__zz_when_Fp16Ops_l368_5);
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l350_1) begin
      _zz_accum_fp_1_2 = (|_zz_accum_fp_1_1);
    end else begin
      _zz_accum_fp_1_2 = (|(_zz_accum_fp_1_1 & _zz__zz_accum_fp_1_2[26 : 0]));
    end
  end

  assign _zz_when_Fp16Ops_l368_6 = (_zz_when_Fp16Ops_l368_5 | _zz__zz_when_Fp16Ops_l368_6);
  assign when_Fp16Ops_l364_1 = (_zz_when_Fp16Ops_l364_7 != (_zz_when_Fp16Ops_l364_6 ? _zz_when_Fp16Ops_l315_2 : _zz_when_Fp16Ops_l315_3));
  always @(*) begin
    if(when_Fp16Ops_l364_1) begin
      _zz_when_Fp16Ops_l368_7 = (_zz__zz_when_Fp16Ops_l368_7 - _zz__zz_when_Fp16Ops_l368_7_1);
    end else begin
      _zz_when_Fp16Ops_l368_7 = (_zz__zz_when_Fp16Ops_l368_7_2 + _zz__zz_when_Fp16Ops_l368_7_3);
    end
  end

  assign when_Fp16Ops_l368_1 = (_zz_when_Fp16Ops_l368_7 == 28'h0);
  assign _zz_when_Fp16Ops_l377_11 = {20'd0, _zz_when_Fp16Ops_l368_7};
  assign _zz_when_Fp16Ops_l377_12 = _zz_when_Fp16Ops_l377_11[47 : 16];
  assign _zz_when_Fp16Ops_l377_13 = _zz_when_Fp16Ops_l377_12[31 : 16];
  assign _zz_when_Fp16Ops_l377_14 = (_zz_when_Fp16Ops_l377_13 == 16'h0);
  assign _zz_when_Fp16Ops_l90_231 = (_zz_when_Fp16Ops_l377_14 ? _zz_when_Fp16Ops_l377_12[15 : 0] : _zz_when_Fp16Ops_l377_13);
  assign _zz_when_Fp16Ops_l90_232 = _zz_when_Fp16Ops_l90_231[15 : 8];
  assign _zz_when_Fp16Ops_l90_233 = (_zz_when_Fp16Ops_l90_232 == 8'h0);
  assign _zz_when_Fp16Ops_l90_234 = (_zz_when_Fp16Ops_l90_233 ? _zz_when_Fp16Ops_l90_231[7 : 0] : _zz_when_Fp16Ops_l90_232);
  assign _zz_when_Fp16Ops_l90_235 = _zz_when_Fp16Ops_l90_234[7 : 4];
  assign _zz_when_Fp16Ops_l90_236 = (_zz_when_Fp16Ops_l90_235 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_237 = (_zz_when_Fp16Ops_l90_236 ? _zz_when_Fp16Ops_l90_234[3 : 0] : _zz_when_Fp16Ops_l90_235);
  assign when_Fp16Ops_l90_32 = _zz_when_Fp16Ops_l90_237[3];
  always @(*) begin
    if(when_Fp16Ops_l90_32) begin
      _zz_when_Fp16Ops_l377_15 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_32) begin
        _zz_when_Fp16Ops_l377_15 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_32) begin
          _zz_when_Fp16Ops_l377_15 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_32) begin
            _zz_when_Fp16Ops_l377_15 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l377_15 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_32 = _zz_when_Fp16Ops_l90_237[2];
  assign when_Fp16Ops_l94_32 = _zz_when_Fp16Ops_l90_237[1];
  assign when_Fp16Ops_l96_32 = _zz_when_Fp16Ops_l90_237[0];
  assign _zz_when_Fp16Ops_l377_16 = (_zz_when_Fp16Ops_l90_236 ? _zz__zz_when_Fp16Ops_l377_16 : _zz__zz_when_Fp16Ops_l377_16_2);
  assign _zz_when_Fp16Ops_l377_17 = (_zz_when_Fp16Ops_l90_233 ? _zz__zz_when_Fp16Ops_l377_17 : _zz__zz_when_Fp16Ops_l377_17_2);
  assign _zz_when_Fp16Ops_l90_238 = _zz_when_Fp16Ops_l377_11[15 : 0];
  assign _zz_when_Fp16Ops_l90_239 = _zz_when_Fp16Ops_l90_238[15 : 8];
  assign _zz_when_Fp16Ops_l377_18 = (_zz_when_Fp16Ops_l90_239 == 8'h0);
  assign _zz_when_Fp16Ops_l90_240 = (_zz_when_Fp16Ops_l377_18 ? _zz_when_Fp16Ops_l90_238[7 : 0] : _zz_when_Fp16Ops_l90_239);
  assign _zz_when_Fp16Ops_l90_241 = _zz_when_Fp16Ops_l90_240[7 : 4];
  assign _zz_when_Fp16Ops_l90_242 = (_zz_when_Fp16Ops_l90_241 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_243 = (_zz_when_Fp16Ops_l90_242 ? _zz_when_Fp16Ops_l90_240[3 : 0] : _zz_when_Fp16Ops_l90_241);
  assign when_Fp16Ops_l90_33 = _zz_when_Fp16Ops_l90_243[3];
  always @(*) begin
    if(when_Fp16Ops_l90_33) begin
      _zz_when_Fp16Ops_l377_19 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_33) begin
        _zz_when_Fp16Ops_l377_19 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_33) begin
          _zz_when_Fp16Ops_l377_19 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_33) begin
            _zz_when_Fp16Ops_l377_19 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l377_19 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_33 = _zz_when_Fp16Ops_l90_243[2];
  assign when_Fp16Ops_l94_33 = _zz_when_Fp16Ops_l90_243[1];
  assign when_Fp16Ops_l96_33 = _zz_when_Fp16Ops_l90_243[0];
  assign _zz_when_Fp16Ops_l377_20 = (_zz_when_Fp16Ops_l90_242 ? _zz__zz_when_Fp16Ops_l377_20 : _zz__zz_when_Fp16Ops_l377_20_2);
  assign _zz_when_Fp16Ops_l377_21 = (6'h2f - ((_zz_when_Fp16Ops_l377_12 == 32'h0) ? _zz__zz_when_Fp16Ops_l377_21 : (_zz_when_Fp16Ops_l377_14 ? _zz__zz_when_Fp16Ops_l377_21_6 : _zz__zz_when_Fp16Ops_l377_21_8)));
  assign when_Fp16Ops_l377_1 = (6'h1a < _zz_when_Fp16Ops_l377_21);
  assign _zz_when_Fp16Ops_l406_6 = _zz__zz_when_Fp16Ops_l406_6_1[4:0];
  always @(*) begin
    if(when_Fp16Ops_l377_1) begin
      _zz_accum_fp_1_3 = (_zz_when_Fp16Ops_l368_7 >>> _zz_when_Fp16Ops_l406_6);
    end else begin
      if(when_Fp16Ops_l383_1) begin
        _zz_accum_fp_1_3 = (_zz_when_Fp16Ops_l368_7 <<< _zz_when_Fp16Ops_l406_7);
      end else begin
        _zz_accum_fp_1_3 = _zz_when_Fp16Ops_l368_7;
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l377_1) begin
      _zz_accum_fp_1_4 = (|(_zz_when_Fp16Ops_l368_7 & _zz__zz_accum_fp_1_4[27 : 0]));
    end else begin
      if(when_Fp16Ops_l383_1) begin
        _zz_accum_fp_1_4 = 1'b0;
      end else begin
        _zz_accum_fp_1_4 = 1'b0;
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l377_1) begin
      _zz_when_Fp16Ops_l406_5 = ($signed(_zz__zz_when_Fp16Ops_l406_5_1) + $signed(_zz__zz_when_Fp16Ops_l406_5_3));
    end else begin
      if(when_Fp16Ops_l383_1) begin
        _zz_when_Fp16Ops_l406_5 = ($signed(_zz__zz_when_Fp16Ops_l406_5_5) - $signed(_zz__zz_when_Fp16Ops_l406_5_7));
      end else begin
        _zz_when_Fp16Ops_l406_5 = _zz__zz_when_Fp16Ops_l406_5_9;
      end
    end
  end

  assign _zz_when_Fp16Ops_l406_7 = _zz__zz_when_Fp16Ops_l406_7_1[4:0];
  assign when_Fp16Ops_l383_1 = (_zz_when_Fp16Ops_l377_21 < 6'h1a);
  assign _zz_accum_fp_1_5 = _zz_accum_fp_1_3[25 : 3];
  assign _zz_accum_fp_1_6 = (_zz__zz_accum_fp_1_6 + _zz__zz_accum_fp_1_6_1);
  assign _zz_when_Fp16Ops_l406_8 = _zz_accum_fp_1_6[23];
  assign _zz_when_Fp16Ops_l406_9 = ($signed(_zz_when_Fp16Ops_l406_5) + $signed(_zz__zz_when_Fp16Ops_l406_9_1));
  assign _zz_accum_fp_1_7 = (_zz_when_Fp16Ops_l406_8 ? 23'h0 : _zz_accum_fp_1_6[22 : 0]);
  assign when_Fp16Ops_l406_1 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l406_9));
  assign _zz_accum_fp_1_8 = _zz__zz_accum_fp_1_8[7:0];
  assign _zz_accum_fp_1_9 = ((8'h1a < _zz_accum_fp_1_8) ? 5'h1a : _zz__zz_accum_fp_1_9);
  assign _zz_accum_fp_1_10 = {{1'b1,_zz_accum_fp_1_7},2'b00};
  assign _zz_accum_fp_1_11 = (_zz_accum_fp_1_10 >>> _zz_accum_fp_1_9);
  assign _zz_accum_fp_1_12 = _zz_accum_fp_1_11[24 : 2];
  assign _zz_accum_fp_1_13 = (_zz__zz_accum_fp_1_13 + _zz__zz_accum_fp_1_13_1);
  assign _zz_accum_fp_1_14 = _zz_accum_fp_1_13[23];
  assign when_Fp16Ops_l409_1 = ($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l406_9));
  assign when_Fp16Ops_l412_1 = ($signed(10'h36b) <= $signed(_zz_when_Fp16Ops_l406_9));
  assign when_Fp16Ops_l314_1 = (when_Fp16Ops_l318_1 && when_Fp16Ops_l319_1);
  assign when_Fp16Ops_l320_1 = (when_Fp16Ops_l324_1 && when_Fp16Ops_l325_1);
  assign when_MacArrayV2_l264_2 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l230_54 = (activeBuf ? _zz__zz_when_Fp16Ops_l230_54 : _zz__zz_when_Fp16Ops_l230_54_1);
  assign _zz_when_Fp16Ops_l565_101 = _zz_when_Fp16Ops_l230_54[15];
  assign _zz_when_Fp16Ops_l230_55 = _zz_when_Fp16Ops_l230_54[14 : 10];
  assign _zz_when_Fp16Ops_l231_22 = _zz_when_Fp16Ops_l230_54[9 : 0];
  assign when_Fp16Ops_l230_22 = (_zz_when_Fp16Ops_l230_55 == 5'h0);
  assign when_Fp16Ops_l231_22 = (_zz_when_Fp16Ops_l231_22 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_22) begin
      if(when_Fp16Ops_l231_22) begin
        _zz_when_Fp16Ops_l565_100 = {_zz_when_Fp16Ops_l565_101,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_100 = {{_zz_when_Fp16Ops_l565_101,_zz__zz_when_Fp16Ops_l565_100},{_zz__zz_when_Fp16Ops_l565_100_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_22) begin
        _zz_when_Fp16Ops_l565_100 = {{{_zz_when_Fp16Ops_l565_101,8'hff},_zz_when_Fp16Ops_l231_22},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_100 = {{{_zz_when_Fp16Ops_l565_101,_zz__zz_when_Fp16Ops_l565_100_4},_zz_when_Fp16Ops_l231_22},13'h0};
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
      _zz_when_Fp16Ops_l565_102 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_34) begin
        _zz_when_Fp16Ops_l565_102 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_34) begin
          _zz_when_Fp16Ops_l565_102 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_34) begin
            _zz_when_Fp16Ops_l565_102 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_102 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_34 = _zz_when_Fp16Ops_l90_250[2];
  assign when_Fp16Ops_l94_34 = _zz_when_Fp16Ops_l90_250[1];
  assign when_Fp16Ops_l96_34 = _zz_when_Fp16Ops_l90_250[0];
  assign _zz_when_Fp16Ops_l565_103 = (_zz_when_Fp16Ops_l90_249 ? _zz__zz_when_Fp16Ops_l565_103 : _zz__zz_when_Fp16Ops_l565_103_2);
  assign _zz_when_Fp16Ops_l565_104 = (_zz__zz_when_Fp16Ops_l565_104 + 5'h01);
  assign when_Fp16Ops_l243_22 = (_zz_when_Fp16Ops_l230_55 == 5'h1f);
  assign _zz_when_Fp16Ops_l565_106 = act_fp16[15];
  assign _zz_when_Fp16Ops_l230_56 = act_fp16[14 : 10];
  assign _zz_when_Fp16Ops_l231_23 = act_fp16[9 : 0];
  assign when_Fp16Ops_l230_23 = (_zz_when_Fp16Ops_l230_56 == 5'h0);
  assign when_Fp16Ops_l231_23 = (_zz_when_Fp16Ops_l231_23 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_23) begin
      if(when_Fp16Ops_l231_23) begin
        _zz_when_Fp16Ops_l565_105 = {_zz_when_Fp16Ops_l565_106,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_105 = {{_zz_when_Fp16Ops_l565_106,_zz__zz_when_Fp16Ops_l565_105},{_zz__zz_when_Fp16Ops_l565_105_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_23) begin
        _zz_when_Fp16Ops_l565_105 = {{{_zz_when_Fp16Ops_l565_106,8'hff},_zz_when_Fp16Ops_l231_23},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_105 = {{{_zz_when_Fp16Ops_l565_106,_zz__zz_when_Fp16Ops_l565_105_4},_zz_when_Fp16Ops_l231_23},13'h0};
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
      _zz_when_Fp16Ops_l565_107 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_35) begin
        _zz_when_Fp16Ops_l565_107 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_35) begin
          _zz_when_Fp16Ops_l565_107 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_35) begin
            _zz_when_Fp16Ops_l565_107 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_107 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_35 = _zz_when_Fp16Ops_l90_257[2];
  assign when_Fp16Ops_l94_35 = _zz_when_Fp16Ops_l90_257[1];
  assign when_Fp16Ops_l96_35 = _zz_when_Fp16Ops_l90_257[0];
  assign _zz_when_Fp16Ops_l565_108 = (_zz_when_Fp16Ops_l90_256 ? _zz__zz_when_Fp16Ops_l565_108 : _zz__zz_when_Fp16Ops_l565_108_2);
  assign _zz_when_Fp16Ops_l565_109 = (_zz__zz_when_Fp16Ops_l565_109 + 5'h01);
  assign when_Fp16Ops_l243_23 = (_zz_when_Fp16Ops_l230_56 == 5'h1f);
  assign _zz_when_Fp16Ops_l515_31 = (_zz_when_Fp16Ops_l565_100[31] ^ _zz_when_Fp16Ops_l565_105[31]);
  assign when_Fp16Ops_l565_10 = (((_zz_when_Fp16Ops_l565_100[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_100[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l565_105[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_105[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l565_10) begin
      _zz_when_Fp16Ops_l515_30 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l567_10) begin
        _zz_when_Fp16Ops_l515_30 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l569_10) begin
          _zz_when_Fp16Ops_l515_30 = {{_zz_when_Fp16Ops_l515_31,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l571_10) begin
            _zz_when_Fp16Ops_l515_30 = {_zz_when_Fp16Ops_l515_31,31'h0};
          end else begin
            if(when_Fp16Ops_l603_10) begin
              _zz_when_Fp16Ops_l515_30 = {{_zz_when_Fp16Ops_l515_31,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l605_10) begin
                _zz_when_Fp16Ops_l515_30 = {_zz_when_Fp16Ops_l515_31,31'h0};
              end else begin
                _zz_when_Fp16Ops_l515_30 = {{_zz_when_Fp16Ops_l515_31,_zz__zz_when_Fp16Ops_l515_30},_zz_when_Fp16Ops_l515_32};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l587_10 = ({1'b1,_zz_when_Fp16Ops_l565_100[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l565_105[22 : 0]});
  assign when_Fp16Ops_l587_10 = _zz_when_Fp16Ops_l587_10[47];
  always @(*) begin
    if(when_Fp16Ops_l587_10) begin
      _zz_when_Fp16Ops_l600_30 = _zz_when_Fp16Ops_l587_10[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l600_30 = _zz_when_Fp16Ops_l587_10[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l587_10) begin
      _zz_when_Fp16Ops_l600_31 = _zz_when_Fp16Ops_l587_10[23];
    end else begin
      _zz_when_Fp16Ops_l600_31 = _zz_when_Fp16Ops_l587_10[22];
    end
  end

  assign _zz_when_Fp16Ops_l600_32 = (_zz__zz_when_Fp16Ops_l600_32 + _zz__zz_when_Fp16Ops_l600_32_1);
  assign when_Fp16Ops_l600_10 = _zz_when_Fp16Ops_l600_32[23];
  assign _zz_when_Fp16Ops_l603_10 = ($signed(_zz__zz_when_Fp16Ops_l603_10_1) + $signed(_zz__zz_when_Fp16Ops_l603_10_13));
  always @(*) begin
    if(when_Fp16Ops_l600_10) begin
      _zz_when_Fp16Ops_l515_32 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l515_32 = _zz_when_Fp16Ops_l600_32[22 : 0];
    end
  end

  assign when_Fp16Ops_l603_10 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l603_10));
  assign when_Fp16Ops_l605_10 = ($signed(_zz_when_Fp16Ops_l603_10) <= $signed(10'h0));
  assign when_Fp16Ops_l567_10 = ((((_zz_when_Fp16Ops_l565_100[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_100[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l565_105[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l565_100[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l565_105[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_105[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l569_10 = (((_zz_when_Fp16Ops_l565_100[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_100[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l565_105[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_105[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l571_10 = ((_zz_when_Fp16Ops_l565_100[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l565_105[30 : 0] == 31'h0));
  assign _zz_when_Fp16Ops_l230_58 = _zz_when_Fp16Ops_l515_30[31];
  assign _zz_when_Fp16Ops_l518_48 = {1'b1,_zz_when_Fp16Ops_l515_30[22 : 0]};
  assign _zz_when_Fp16Ops_l492_10 = ($signed(_zz__zz_when_Fp16Ops_l492_10) - $signed(10'h070));
  assign when_Fp16Ops_l492_10 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_10));
  assign when_Fp16Ops_l480_10 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_10)) && ($signed(_zz_when_Fp16Ops_l492_10) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_10 = (($signed(_zz_when_Fp16Ops_l492_10) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_10)));
  assign _zz_when_Fp16Ops_l518_49 = {8'h0,_zz_when_Fp16Ops_l518_48};
  assign _zz_when_Fp16Ops_l518_50 = (_zz__zz_when_Fp16Ops_l518_50 - 5'h02);
  assign _zz_when_Fp16Ops_l518_51 = (_zz_when_Fp16Ops_l518_49 >>> _zz_when_Fp16Ops_l518_50);
  always @(*) begin
    if(when_Fp16Ops_l480_10) begin
      _zz_when_Fp16Ops_l518_52 = _zz_when_Fp16Ops_l518_48[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_10) begin
        _zz_when_Fp16Ops_l518_52 = _zz_when_Fp16Ops_l518_51[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_10) begin
          _zz_when_Fp16Ops_l518_52 = 10'h0;
        end else begin
          _zz_when_Fp16Ops_l518_52 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_10) begin
      _zz_when_Fp16Ops_l518_53 = _zz_when_Fp16Ops_l518_48[12];
    end else begin
      if(when_Fp16Ops_l486_10) begin
        _zz_when_Fp16Ops_l518_53 = _zz_when_Fp16Ops_l518_51[1];
      end else begin
        if(when_Fp16Ops_l492_10) begin
          _zz_when_Fp16Ops_l518_53 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l518_53 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_10) begin
      _zz_when_Fp16Ops_l518_54 = _zz_when_Fp16Ops_l518_48[11];
    end else begin
      if(when_Fp16Ops_l486_10) begin
        _zz_when_Fp16Ops_l518_54 = _zz_when_Fp16Ops_l518_51[0];
      end else begin
        if(when_Fp16Ops_l492_10) begin
          _zz_when_Fp16Ops_l518_54 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l518_54 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_10) begin
      _zz_when_Fp16Ops_l518_55 = (|_zz_when_Fp16Ops_l518_48[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_10) begin
        _zz_when_Fp16Ops_l518_55 = (|(_zz_when_Fp16Ops_l518_49 & _zz__zz_when_Fp16Ops_l518_55[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_10) begin
          _zz_when_Fp16Ops_l518_55 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l518_55 = (|_zz_when_Fp16Ops_l518_48);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_10) begin
      _zz_when_Fp16Ops_l518_56 = _zz_when_Fp16Ops_l492_10;
    end else begin
      if(when_Fp16Ops_l486_10) begin
        _zz_when_Fp16Ops_l518_56 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_10) begin
          _zz_when_Fp16Ops_l518_56 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_56 = 10'h0;
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l518_57 = (_zz__zz_when_Fp16Ops_l518_57 + _zz__zz_when_Fp16Ops_l518_57_1);
  assign _zz_when_Fp16Ops_l518_58 = _zz_when_Fp16Ops_l518_57[10];
  assign _zz_when_Fp16Ops_l518_59 = ($signed(_zz_when_Fp16Ops_l518_56) + $signed(_zz__zz_when_Fp16Ops_l518_59));
  assign _zz_when_Fp16Ops_l230_59 = (_zz_when_Fp16Ops_l518_58 ? 10'h0 : _zz_when_Fp16Ops_l518_57[9 : 0]);
  assign when_Fp16Ops_l515_10 = ((_zz_when_Fp16Ops_l515_30[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_30[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_10) begin
      _zz_when_Fp16Ops_l230_57 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_10) begin
        _zz_when_Fp16Ops_l230_57 = {{_zz_when_Fp16Ops_l230_58,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_10) begin
          _zz_when_Fp16Ops_l230_57 = {_zz_when_Fp16Ops_l230_58,15'h0};
        end else begin
          if(when_Fp16Ops_l518_10) begin
            _zz_when_Fp16Ops_l230_57 = {{_zz_when_Fp16Ops_l230_58,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_10) begin
              _zz_when_Fp16Ops_l230_57 = {{_zz_when_Fp16Ops_l230_58,5'h0},_zz_when_Fp16Ops_l230_59};
            end else begin
              if(when_Fp16Ops_l520_10) begin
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

  assign when_Fp16Ops_l516_10 = ((_zz_when_Fp16Ops_l515_30[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_30[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_10 = (_zz_when_Fp16Ops_l515_30[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_10 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_59));
  assign when_Fp16Ops_l519_10 = ($signed(_zz_when_Fp16Ops_l518_59) == $signed(10'h0));
  assign when_Fp16Ops_l520_10 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_59));
  assign _zz_when_Fp16Ops_l325_11 = _zz_when_Fp16Ops_l230_57[15];
  assign _zz_when_Fp16Ops_l230_60 = _zz_when_Fp16Ops_l230_57[14 : 10];
  assign _zz_when_Fp16Ops_l231_24 = _zz_when_Fp16Ops_l230_57[9 : 0];
  assign when_Fp16Ops_l230_24 = (_zz_when_Fp16Ops_l230_60 == 5'h0);
  assign when_Fp16Ops_l231_24 = (_zz_when_Fp16Ops_l231_24 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_24) begin
      if(when_Fp16Ops_l231_24) begin
        _zz_when_Fp16Ops_l325_10 = {_zz_when_Fp16Ops_l325_11,31'h0};
      end else begin
        _zz_when_Fp16Ops_l325_10 = {{_zz_when_Fp16Ops_l325_11,_zz__zz_when_Fp16Ops_l325_10},{_zz__zz_when_Fp16Ops_l325_10_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_24) begin
        _zz_when_Fp16Ops_l325_10 = {{{_zz_when_Fp16Ops_l325_11,8'hff},_zz_when_Fp16Ops_l231_24},13'h0};
      end else begin
        _zz_when_Fp16Ops_l325_10 = {{{_zz_when_Fp16Ops_l325_11,_zz__zz_when_Fp16Ops_l325_10_4},_zz_when_Fp16Ops_l231_24},13'h0};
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
      _zz_when_Fp16Ops_l325_12 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_36) begin
        _zz_when_Fp16Ops_l325_12 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_36) begin
          _zz_when_Fp16Ops_l325_12 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_36) begin
            _zz_when_Fp16Ops_l325_12 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l325_12 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_36 = _zz_when_Fp16Ops_l90_264[2];
  assign when_Fp16Ops_l94_36 = _zz_when_Fp16Ops_l90_264[1];
  assign when_Fp16Ops_l96_36 = _zz_when_Fp16Ops_l90_264[0];
  assign _zz_when_Fp16Ops_l325_13 = (_zz_when_Fp16Ops_l90_263 ? _zz__zz_when_Fp16Ops_l325_13 : _zz__zz_when_Fp16Ops_l325_13_2);
  assign _zz_when_Fp16Ops_l325_14 = (_zz__zz_when_Fp16Ops_l325_14 + 5'h01);
  assign when_Fp16Ops_l243_24 = (_zz_when_Fp16Ops_l230_60 == 5'h1f);
  assign _zz_when_Fp16Ops_l315_4 = accum_fp_2[31];
  assign _zz_when_Fp16Ops_l315_5 = _zz_when_Fp16Ops_l325_10[31];
  assign _zz_when_Fp16Ops_l350_16 = accum_fp_2[30 : 23];
  assign _zz_when_Fp16Ops_l350_17 = _zz_when_Fp16Ops_l325_10[30 : 23];
  assign when_Fp16Ops_l324_2 = (accum_fp_2[30 : 0] == 31'h0);
  assign when_Fp16Ops_l325_2 = (_zz_when_Fp16Ops_l325_10[30 : 0] == 31'h0);
  assign when_Fp16Ops_l318_2 = ((accum_fp_2[30 : 23] == 8'hff) && (accum_fp_2[22 : 0] == 23'h0));
  assign when_Fp16Ops_l319_2 = ((_zz_when_Fp16Ops_l325_10[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l325_10[22 : 0] == 23'h0));
  assign when_Fp16Ops_l313_2 = (((accum_fp_2[30 : 23] == 8'hff) && (accum_fp_2[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l325_10[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l325_10[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l313_2) begin
      _zz_accum_fp_2 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l314_2) begin
        if(when_Fp16Ops_l315_2) begin
          _zz_accum_fp_2 = 32'h7fc00000;
        end else begin
          _zz_accum_fp_2 = accum_fp_2;
        end
      end else begin
        if(when_Fp16Ops_l318_2) begin
          _zz_accum_fp_2 = accum_fp_2;
        end else begin
          if(when_Fp16Ops_l319_2) begin
            _zz_accum_fp_2 = _zz_when_Fp16Ops_l325_10;
          end else begin
            if(when_Fp16Ops_l320_2) begin
              _zz_accum_fp_2 = {(_zz_when_Fp16Ops_l315_4 && _zz_when_Fp16Ops_l315_5),31'h0};
            end else begin
              if(when_Fp16Ops_l324_2) begin
                _zz_accum_fp_2 = _zz_when_Fp16Ops_l325_10;
              end else begin
                if(when_Fp16Ops_l325_2) begin
                  _zz_accum_fp_2 = accum_fp_2;
                end else begin
                  if(when_Fp16Ops_l368_2) begin
                    _zz_accum_fp_2 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l406_2) begin
                      _zz_accum_fp_2 = {{_zz_when_Fp16Ops_l364_11,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l409_2) begin
                        _zz_accum_fp_2 = {{_zz_when_Fp16Ops_l364_11,_zz__zz_accum_fp_2},_zz_accum_fp_2_7};
                      end else begin
                        if(when_Fp16Ops_l412_2) begin
                          _zz_accum_fp_2 = {{_zz_when_Fp16Ops_l364_11,(_zz_accum_fp_2_14 ? 8'h01 : 8'h0)},(_zz_accum_fp_2_14 ? 23'h0 : _zz_accum_fp_2_13[22 : 0])};
                        end else begin
                          _zz_accum_fp_2 = {_zz_when_Fp16Ops_l364_11,31'h0};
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

  assign when_Fp16Ops_l315_2 = (_zz_when_Fp16Ops_l315_4 != _zz_when_Fp16Ops_l315_5);
  assign _zz_when_Fp16Ops_l350_18 = (_zz_when_Fp16Ops_l350_16 == 8'h0);
  assign _zz_when_Fp16Ops_l350_19 = (_zz_when_Fp16Ops_l350_17 == 8'h0);
  assign _zz_when_Fp16Ops_l350_20 = (_zz_when_Fp16Ops_l350_18 ? 8'h01 : _zz_when_Fp16Ops_l350_16);
  assign _zz_when_Fp16Ops_l350_21 = (_zz_when_Fp16Ops_l350_19 ? 8'h01 : _zz_when_Fp16Ops_l350_17);
  assign _zz_when_Fp16Ops_l364_8 = {(_zz_when_Fp16Ops_l350_18 ? 1'b0 : 1'b1),accum_fp_2[22 : 0]};
  assign _zz_when_Fp16Ops_l364_9 = {(_zz_when_Fp16Ops_l350_19 ? 1'b0 : 1'b1),_zz_when_Fp16Ops_l325_10[22 : 0]};
  assign _zz_when_Fp16Ops_l364_10 = ((_zz_when_Fp16Ops_l350_20 < _zz_when_Fp16Ops_l350_21) || ((_zz_when_Fp16Ops_l350_21 == _zz_when_Fp16Ops_l350_20) && (_zz_when_Fp16Ops_l364_8 < _zz_when_Fp16Ops_l364_9)));
  assign _zz_when_Fp16Ops_l364_11 = (_zz_when_Fp16Ops_l364_10 ? _zz_when_Fp16Ops_l315_5 : _zz_when_Fp16Ops_l315_4);
  assign _zz_when_Fp16Ops_l350_22 = (_zz_when_Fp16Ops_l364_10 ? _zz_when_Fp16Ops_l350_21 : _zz_when_Fp16Ops_l350_20);
  assign _zz_when_Fp16Ops_l350_23 = (_zz_when_Fp16Ops_l350_22 - (_zz_when_Fp16Ops_l364_10 ? _zz_when_Fp16Ops_l350_20 : _zz_when_Fp16Ops_l350_21));
  assign _zz_when_Fp16Ops_l368_8 = {(_zz_when_Fp16Ops_l364_10 ? _zz_when_Fp16Ops_l364_9 : _zz_when_Fp16Ops_l364_8),3'b000};
  assign _zz_accum_fp_2_1 = {(_zz_when_Fp16Ops_l364_10 ? _zz_when_Fp16Ops_l364_8 : _zz_when_Fp16Ops_l364_9),3'b000};
  assign when_Fp16Ops_l350_2 = (8'h1b <= _zz_when_Fp16Ops_l350_23);
  always @(*) begin
    if(when_Fp16Ops_l350_2) begin
      _zz_when_Fp16Ops_l368_9 = 27'h0;
    end else begin
      _zz_when_Fp16Ops_l368_9 = (_zz_accum_fp_2_1 >>> _zz__zz_when_Fp16Ops_l368_9);
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l350_2) begin
      _zz_accum_fp_2_2 = (|_zz_accum_fp_2_1);
    end else begin
      _zz_accum_fp_2_2 = (|(_zz_accum_fp_2_1 & _zz__zz_accum_fp_2_2[26 : 0]));
    end
  end

  assign _zz_when_Fp16Ops_l368_10 = (_zz_when_Fp16Ops_l368_9 | _zz__zz_when_Fp16Ops_l368_10);
  assign when_Fp16Ops_l364_2 = (_zz_when_Fp16Ops_l364_11 != (_zz_when_Fp16Ops_l364_10 ? _zz_when_Fp16Ops_l315_4 : _zz_when_Fp16Ops_l315_5));
  always @(*) begin
    if(when_Fp16Ops_l364_2) begin
      _zz_when_Fp16Ops_l368_11 = (_zz__zz_when_Fp16Ops_l368_11 - _zz__zz_when_Fp16Ops_l368_11_1);
    end else begin
      _zz_when_Fp16Ops_l368_11 = (_zz__zz_when_Fp16Ops_l368_11_2 + _zz__zz_when_Fp16Ops_l368_11_3);
    end
  end

  assign when_Fp16Ops_l368_2 = (_zz_when_Fp16Ops_l368_11 == 28'h0);
  assign _zz_when_Fp16Ops_l377_22 = {20'd0, _zz_when_Fp16Ops_l368_11};
  assign _zz_when_Fp16Ops_l377_23 = _zz_when_Fp16Ops_l377_22[47 : 16];
  assign _zz_when_Fp16Ops_l377_24 = _zz_when_Fp16Ops_l377_23[31 : 16];
  assign _zz_when_Fp16Ops_l377_25 = (_zz_when_Fp16Ops_l377_24 == 16'h0);
  assign _zz_when_Fp16Ops_l90_265 = (_zz_when_Fp16Ops_l377_25 ? _zz_when_Fp16Ops_l377_23[15 : 0] : _zz_when_Fp16Ops_l377_24);
  assign _zz_when_Fp16Ops_l90_266 = _zz_when_Fp16Ops_l90_265[15 : 8];
  assign _zz_when_Fp16Ops_l90_267 = (_zz_when_Fp16Ops_l90_266 == 8'h0);
  assign _zz_when_Fp16Ops_l90_268 = (_zz_when_Fp16Ops_l90_267 ? _zz_when_Fp16Ops_l90_265[7 : 0] : _zz_when_Fp16Ops_l90_266);
  assign _zz_when_Fp16Ops_l90_269 = _zz_when_Fp16Ops_l90_268[7 : 4];
  assign _zz_when_Fp16Ops_l90_270 = (_zz_when_Fp16Ops_l90_269 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_271 = (_zz_when_Fp16Ops_l90_270 ? _zz_when_Fp16Ops_l90_268[3 : 0] : _zz_when_Fp16Ops_l90_269);
  assign when_Fp16Ops_l90_37 = _zz_when_Fp16Ops_l90_271[3];
  always @(*) begin
    if(when_Fp16Ops_l90_37) begin
      _zz_when_Fp16Ops_l377_26 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_37) begin
        _zz_when_Fp16Ops_l377_26 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_37) begin
          _zz_when_Fp16Ops_l377_26 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_37) begin
            _zz_when_Fp16Ops_l377_26 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l377_26 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_37 = _zz_when_Fp16Ops_l90_271[2];
  assign when_Fp16Ops_l94_37 = _zz_when_Fp16Ops_l90_271[1];
  assign when_Fp16Ops_l96_37 = _zz_when_Fp16Ops_l90_271[0];
  assign _zz_when_Fp16Ops_l377_27 = (_zz_when_Fp16Ops_l90_270 ? _zz__zz_when_Fp16Ops_l377_27 : _zz__zz_when_Fp16Ops_l377_27_2);
  assign _zz_when_Fp16Ops_l377_28 = (_zz_when_Fp16Ops_l90_267 ? _zz__zz_when_Fp16Ops_l377_28 : _zz__zz_when_Fp16Ops_l377_28_2);
  assign _zz_when_Fp16Ops_l90_272 = _zz_when_Fp16Ops_l377_22[15 : 0];
  assign _zz_when_Fp16Ops_l90_273 = _zz_when_Fp16Ops_l90_272[15 : 8];
  assign _zz_when_Fp16Ops_l377_29 = (_zz_when_Fp16Ops_l90_273 == 8'h0);
  assign _zz_when_Fp16Ops_l90_274 = (_zz_when_Fp16Ops_l377_29 ? _zz_when_Fp16Ops_l90_272[7 : 0] : _zz_when_Fp16Ops_l90_273);
  assign _zz_when_Fp16Ops_l90_275 = _zz_when_Fp16Ops_l90_274[7 : 4];
  assign _zz_when_Fp16Ops_l90_276 = (_zz_when_Fp16Ops_l90_275 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_277 = (_zz_when_Fp16Ops_l90_276 ? _zz_when_Fp16Ops_l90_274[3 : 0] : _zz_when_Fp16Ops_l90_275);
  assign when_Fp16Ops_l90_38 = _zz_when_Fp16Ops_l90_277[3];
  always @(*) begin
    if(when_Fp16Ops_l90_38) begin
      _zz_when_Fp16Ops_l377_30 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_38) begin
        _zz_when_Fp16Ops_l377_30 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_38) begin
          _zz_when_Fp16Ops_l377_30 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_38) begin
            _zz_when_Fp16Ops_l377_30 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l377_30 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_38 = _zz_when_Fp16Ops_l90_277[2];
  assign when_Fp16Ops_l94_38 = _zz_when_Fp16Ops_l90_277[1];
  assign when_Fp16Ops_l96_38 = _zz_when_Fp16Ops_l90_277[0];
  assign _zz_when_Fp16Ops_l377_31 = (_zz_when_Fp16Ops_l90_276 ? _zz__zz_when_Fp16Ops_l377_31 : _zz__zz_when_Fp16Ops_l377_31_2);
  assign _zz_when_Fp16Ops_l377_32 = (6'h2f - ((_zz_when_Fp16Ops_l377_23 == 32'h0) ? _zz__zz_when_Fp16Ops_l377_32 : (_zz_when_Fp16Ops_l377_25 ? _zz__zz_when_Fp16Ops_l377_32_6 : _zz__zz_when_Fp16Ops_l377_32_8)));
  assign when_Fp16Ops_l377_2 = (6'h1a < _zz_when_Fp16Ops_l377_32);
  assign _zz_when_Fp16Ops_l406_11 = _zz__zz_when_Fp16Ops_l406_11[4:0];
  always @(*) begin
    if(when_Fp16Ops_l377_2) begin
      _zz_accum_fp_2_3 = (_zz_when_Fp16Ops_l368_11 >>> _zz_when_Fp16Ops_l406_11);
    end else begin
      if(when_Fp16Ops_l383_2) begin
        _zz_accum_fp_2_3 = (_zz_when_Fp16Ops_l368_11 <<< _zz_when_Fp16Ops_l406_12);
      end else begin
        _zz_accum_fp_2_3 = _zz_when_Fp16Ops_l368_11;
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l377_2) begin
      _zz_accum_fp_2_4 = (|(_zz_when_Fp16Ops_l368_11 & _zz__zz_accum_fp_2_4[27 : 0]));
    end else begin
      if(when_Fp16Ops_l383_2) begin
        _zz_accum_fp_2_4 = 1'b0;
      end else begin
        _zz_accum_fp_2_4 = 1'b0;
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l377_2) begin
      _zz_when_Fp16Ops_l406_10 = ($signed(_zz__zz_when_Fp16Ops_l406_10) + $signed(_zz__zz_when_Fp16Ops_l406_10_2));
    end else begin
      if(when_Fp16Ops_l383_2) begin
        _zz_when_Fp16Ops_l406_10 = ($signed(_zz__zz_when_Fp16Ops_l406_10_4) - $signed(_zz__zz_when_Fp16Ops_l406_10_6));
      end else begin
        _zz_when_Fp16Ops_l406_10 = _zz__zz_when_Fp16Ops_l406_10_8;
      end
    end
  end

  assign _zz_when_Fp16Ops_l406_12 = _zz__zz_when_Fp16Ops_l406_12[4:0];
  assign when_Fp16Ops_l383_2 = (_zz_when_Fp16Ops_l377_32 < 6'h1a);
  assign _zz_accum_fp_2_5 = _zz_accum_fp_2_3[25 : 3];
  assign _zz_accum_fp_2_6 = (_zz__zz_accum_fp_2_6 + _zz__zz_accum_fp_2_6_1);
  assign _zz_when_Fp16Ops_l406_13 = _zz_accum_fp_2_6[23];
  assign _zz_when_Fp16Ops_l406_14 = ($signed(_zz_when_Fp16Ops_l406_10) + $signed(_zz__zz_when_Fp16Ops_l406_14));
  assign _zz_accum_fp_2_7 = (_zz_when_Fp16Ops_l406_13 ? 23'h0 : _zz_accum_fp_2_6[22 : 0]);
  assign when_Fp16Ops_l406_2 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l406_14));
  assign _zz_accum_fp_2_8 = _zz__zz_accum_fp_2_8[7:0];
  assign _zz_accum_fp_2_9 = ((8'h1a < _zz_accum_fp_2_8) ? 5'h1a : _zz__zz_accum_fp_2_9);
  assign _zz_accum_fp_2_10 = {{1'b1,_zz_accum_fp_2_7},2'b00};
  assign _zz_accum_fp_2_11 = (_zz_accum_fp_2_10 >>> _zz_accum_fp_2_9);
  assign _zz_accum_fp_2_12 = _zz_accum_fp_2_11[24 : 2];
  assign _zz_accum_fp_2_13 = (_zz__zz_accum_fp_2_13 + _zz__zz_accum_fp_2_13_1);
  assign _zz_accum_fp_2_14 = _zz_accum_fp_2_13[23];
  assign when_Fp16Ops_l409_2 = ($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l406_14));
  assign when_Fp16Ops_l412_2 = ($signed(10'h36b) <= $signed(_zz_when_Fp16Ops_l406_14));
  assign when_Fp16Ops_l314_2 = (when_Fp16Ops_l318_2 && when_Fp16Ops_l319_2);
  assign when_Fp16Ops_l320_2 = (when_Fp16Ops_l324_2 && when_Fp16Ops_l325_2);
  assign when_MacArrayV2_l264_3 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l230_61 = (activeBuf ? _zz__zz_when_Fp16Ops_l230_61 : _zz__zz_when_Fp16Ops_l230_61_1);
  assign _zz_when_Fp16Ops_l565_111 = _zz_when_Fp16Ops_l230_61[15];
  assign _zz_when_Fp16Ops_l230_62 = _zz_when_Fp16Ops_l230_61[14 : 10];
  assign _zz_when_Fp16Ops_l231_25 = _zz_when_Fp16Ops_l230_61[9 : 0];
  assign when_Fp16Ops_l230_25 = (_zz_when_Fp16Ops_l230_62 == 5'h0);
  assign when_Fp16Ops_l231_25 = (_zz_when_Fp16Ops_l231_25 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_25) begin
      if(when_Fp16Ops_l231_25) begin
        _zz_when_Fp16Ops_l565_110 = {_zz_when_Fp16Ops_l565_111,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_110 = {{_zz_when_Fp16Ops_l565_111,_zz__zz_when_Fp16Ops_l565_110},{_zz__zz_when_Fp16Ops_l565_110_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_25) begin
        _zz_when_Fp16Ops_l565_110 = {{{_zz_when_Fp16Ops_l565_111,8'hff},_zz_when_Fp16Ops_l231_25},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_110 = {{{_zz_when_Fp16Ops_l565_111,_zz__zz_when_Fp16Ops_l565_110_4},_zz_when_Fp16Ops_l231_25},13'h0};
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
      _zz_when_Fp16Ops_l565_112 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_39) begin
        _zz_when_Fp16Ops_l565_112 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_39) begin
          _zz_when_Fp16Ops_l565_112 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_39) begin
            _zz_when_Fp16Ops_l565_112 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_112 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_39 = _zz_when_Fp16Ops_l90_284[2];
  assign when_Fp16Ops_l94_39 = _zz_when_Fp16Ops_l90_284[1];
  assign when_Fp16Ops_l96_39 = _zz_when_Fp16Ops_l90_284[0];
  assign _zz_when_Fp16Ops_l565_113 = (_zz_when_Fp16Ops_l90_283 ? _zz__zz_when_Fp16Ops_l565_113 : _zz__zz_when_Fp16Ops_l565_113_2);
  assign _zz_when_Fp16Ops_l565_114 = (_zz__zz_when_Fp16Ops_l565_114 + 5'h01);
  assign when_Fp16Ops_l243_25 = (_zz_when_Fp16Ops_l230_62 == 5'h1f);
  assign _zz_when_Fp16Ops_l565_116 = act_fp16[15];
  assign _zz_when_Fp16Ops_l230_63 = act_fp16[14 : 10];
  assign _zz_when_Fp16Ops_l231_26 = act_fp16[9 : 0];
  assign when_Fp16Ops_l230_26 = (_zz_when_Fp16Ops_l230_63 == 5'h0);
  assign when_Fp16Ops_l231_26 = (_zz_when_Fp16Ops_l231_26 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_26) begin
      if(when_Fp16Ops_l231_26) begin
        _zz_when_Fp16Ops_l565_115 = {_zz_when_Fp16Ops_l565_116,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_115 = {{_zz_when_Fp16Ops_l565_116,_zz__zz_when_Fp16Ops_l565_115},{_zz__zz_when_Fp16Ops_l565_115_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_26) begin
        _zz_when_Fp16Ops_l565_115 = {{{_zz_when_Fp16Ops_l565_116,8'hff},_zz_when_Fp16Ops_l231_26},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_115 = {{{_zz_when_Fp16Ops_l565_116,_zz__zz_when_Fp16Ops_l565_115_4},_zz_when_Fp16Ops_l231_26},13'h0};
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
      _zz_when_Fp16Ops_l565_117 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_40) begin
        _zz_when_Fp16Ops_l565_117 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_40) begin
          _zz_when_Fp16Ops_l565_117 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_40) begin
            _zz_when_Fp16Ops_l565_117 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_117 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_40 = _zz_when_Fp16Ops_l90_291[2];
  assign when_Fp16Ops_l94_40 = _zz_when_Fp16Ops_l90_291[1];
  assign when_Fp16Ops_l96_40 = _zz_when_Fp16Ops_l90_291[0];
  assign _zz_when_Fp16Ops_l565_118 = (_zz_when_Fp16Ops_l90_290 ? _zz__zz_when_Fp16Ops_l565_118 : _zz__zz_when_Fp16Ops_l565_118_2);
  assign _zz_when_Fp16Ops_l565_119 = (_zz__zz_when_Fp16Ops_l565_119 + 5'h01);
  assign when_Fp16Ops_l243_26 = (_zz_when_Fp16Ops_l230_63 == 5'h1f);
  assign _zz_when_Fp16Ops_l515_34 = (_zz_when_Fp16Ops_l565_110[31] ^ _zz_when_Fp16Ops_l565_115[31]);
  assign when_Fp16Ops_l565_11 = (((_zz_when_Fp16Ops_l565_110[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_110[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l565_115[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_115[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l565_11) begin
      _zz_when_Fp16Ops_l515_33 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l567_11) begin
        _zz_when_Fp16Ops_l515_33 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l569_11) begin
          _zz_when_Fp16Ops_l515_33 = {{_zz_when_Fp16Ops_l515_34,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l571_11) begin
            _zz_when_Fp16Ops_l515_33 = {_zz_when_Fp16Ops_l515_34,31'h0};
          end else begin
            if(when_Fp16Ops_l603_11) begin
              _zz_when_Fp16Ops_l515_33 = {{_zz_when_Fp16Ops_l515_34,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l605_11) begin
                _zz_when_Fp16Ops_l515_33 = {_zz_when_Fp16Ops_l515_34,31'h0};
              end else begin
                _zz_when_Fp16Ops_l515_33 = {{_zz_when_Fp16Ops_l515_34,_zz__zz_when_Fp16Ops_l515_33},_zz_when_Fp16Ops_l515_35};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l587_11 = ({1'b1,_zz_when_Fp16Ops_l565_110[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l565_115[22 : 0]});
  assign when_Fp16Ops_l587_11 = _zz_when_Fp16Ops_l587_11[47];
  always @(*) begin
    if(when_Fp16Ops_l587_11) begin
      _zz_when_Fp16Ops_l600_33 = _zz_when_Fp16Ops_l587_11[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l600_33 = _zz_when_Fp16Ops_l587_11[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l587_11) begin
      _zz_when_Fp16Ops_l600_34 = _zz_when_Fp16Ops_l587_11[23];
    end else begin
      _zz_when_Fp16Ops_l600_34 = _zz_when_Fp16Ops_l587_11[22];
    end
  end

  assign _zz_when_Fp16Ops_l600_35 = (_zz__zz_when_Fp16Ops_l600_35 + _zz__zz_when_Fp16Ops_l600_35_1);
  assign when_Fp16Ops_l600_11 = _zz_when_Fp16Ops_l600_35[23];
  assign _zz_when_Fp16Ops_l603_11 = ($signed(_zz__zz_when_Fp16Ops_l603_11_1) + $signed(_zz__zz_when_Fp16Ops_l603_11_13));
  always @(*) begin
    if(when_Fp16Ops_l600_11) begin
      _zz_when_Fp16Ops_l515_35 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l515_35 = _zz_when_Fp16Ops_l600_35[22 : 0];
    end
  end

  assign when_Fp16Ops_l603_11 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l603_11));
  assign when_Fp16Ops_l605_11 = ($signed(_zz_when_Fp16Ops_l603_11) <= $signed(10'h0));
  assign when_Fp16Ops_l567_11 = ((((_zz_when_Fp16Ops_l565_110[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_110[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l565_115[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l565_110[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l565_115[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_115[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l569_11 = (((_zz_when_Fp16Ops_l565_110[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_110[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l565_115[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_115[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l571_11 = ((_zz_when_Fp16Ops_l565_110[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l565_115[30 : 0] == 31'h0));
  assign _zz_when_Fp16Ops_l230_65 = _zz_when_Fp16Ops_l515_33[31];
  assign _zz_when_Fp16Ops_l518_60 = {1'b1,_zz_when_Fp16Ops_l515_33[22 : 0]};
  assign _zz_when_Fp16Ops_l492_11 = ($signed(_zz__zz_when_Fp16Ops_l492_11) - $signed(10'h070));
  assign when_Fp16Ops_l492_11 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_11));
  assign when_Fp16Ops_l480_11 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_11)) && ($signed(_zz_when_Fp16Ops_l492_11) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_11 = (($signed(_zz_when_Fp16Ops_l492_11) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_11)));
  assign _zz_when_Fp16Ops_l518_61 = {8'h0,_zz_when_Fp16Ops_l518_60};
  assign _zz_when_Fp16Ops_l518_62 = (_zz__zz_when_Fp16Ops_l518_62 - 5'h02);
  assign _zz_when_Fp16Ops_l518_63 = (_zz_when_Fp16Ops_l518_61 >>> _zz_when_Fp16Ops_l518_62);
  always @(*) begin
    if(when_Fp16Ops_l480_11) begin
      _zz_when_Fp16Ops_l518_64 = _zz_when_Fp16Ops_l518_60[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_11) begin
        _zz_when_Fp16Ops_l518_64 = _zz_when_Fp16Ops_l518_63[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_11) begin
          _zz_when_Fp16Ops_l518_64 = 10'h0;
        end else begin
          _zz_when_Fp16Ops_l518_64 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_11) begin
      _zz_when_Fp16Ops_l518_65 = _zz_when_Fp16Ops_l518_60[12];
    end else begin
      if(when_Fp16Ops_l486_11) begin
        _zz_when_Fp16Ops_l518_65 = _zz_when_Fp16Ops_l518_63[1];
      end else begin
        if(when_Fp16Ops_l492_11) begin
          _zz_when_Fp16Ops_l518_65 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l518_65 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_11) begin
      _zz_when_Fp16Ops_l518_66 = _zz_when_Fp16Ops_l518_60[11];
    end else begin
      if(when_Fp16Ops_l486_11) begin
        _zz_when_Fp16Ops_l518_66 = _zz_when_Fp16Ops_l518_63[0];
      end else begin
        if(when_Fp16Ops_l492_11) begin
          _zz_when_Fp16Ops_l518_66 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l518_66 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_11) begin
      _zz_when_Fp16Ops_l518_67 = (|_zz_when_Fp16Ops_l518_60[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_11) begin
        _zz_when_Fp16Ops_l518_67 = (|(_zz_when_Fp16Ops_l518_61 & _zz__zz_when_Fp16Ops_l518_67[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_11) begin
          _zz_when_Fp16Ops_l518_67 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l518_67 = (|_zz_when_Fp16Ops_l518_60);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_11) begin
      _zz_when_Fp16Ops_l518_68 = _zz_when_Fp16Ops_l492_11;
    end else begin
      if(when_Fp16Ops_l486_11) begin
        _zz_when_Fp16Ops_l518_68 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_11) begin
          _zz_when_Fp16Ops_l518_68 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_68 = 10'h0;
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l518_69 = (_zz__zz_when_Fp16Ops_l518_69 + _zz__zz_when_Fp16Ops_l518_69_1);
  assign _zz_when_Fp16Ops_l518_70 = _zz_when_Fp16Ops_l518_69[10];
  assign _zz_when_Fp16Ops_l518_71 = ($signed(_zz_when_Fp16Ops_l518_68) + $signed(_zz__zz_when_Fp16Ops_l518_71));
  assign _zz_when_Fp16Ops_l230_66 = (_zz_when_Fp16Ops_l518_70 ? 10'h0 : _zz_when_Fp16Ops_l518_69[9 : 0]);
  assign when_Fp16Ops_l515_11 = ((_zz_when_Fp16Ops_l515_33[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_33[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_11) begin
      _zz_when_Fp16Ops_l230_64 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_11) begin
        _zz_when_Fp16Ops_l230_64 = {{_zz_when_Fp16Ops_l230_65,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_11) begin
          _zz_when_Fp16Ops_l230_64 = {_zz_when_Fp16Ops_l230_65,15'h0};
        end else begin
          if(when_Fp16Ops_l518_11) begin
            _zz_when_Fp16Ops_l230_64 = {{_zz_when_Fp16Ops_l230_65,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_11) begin
              _zz_when_Fp16Ops_l230_64 = {{_zz_when_Fp16Ops_l230_65,5'h0},_zz_when_Fp16Ops_l230_66};
            end else begin
              if(when_Fp16Ops_l520_11) begin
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

  assign when_Fp16Ops_l516_11 = ((_zz_when_Fp16Ops_l515_33[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_33[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_11 = (_zz_when_Fp16Ops_l515_33[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_11 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_71));
  assign when_Fp16Ops_l519_11 = ($signed(_zz_when_Fp16Ops_l518_71) == $signed(10'h0));
  assign when_Fp16Ops_l520_11 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_71));
  assign _zz_when_Fp16Ops_l325_16 = _zz_when_Fp16Ops_l230_64[15];
  assign _zz_when_Fp16Ops_l230_67 = _zz_when_Fp16Ops_l230_64[14 : 10];
  assign _zz_when_Fp16Ops_l231_27 = _zz_when_Fp16Ops_l230_64[9 : 0];
  assign when_Fp16Ops_l230_27 = (_zz_when_Fp16Ops_l230_67 == 5'h0);
  assign when_Fp16Ops_l231_27 = (_zz_when_Fp16Ops_l231_27 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_27) begin
      if(when_Fp16Ops_l231_27) begin
        _zz_when_Fp16Ops_l325_15 = {_zz_when_Fp16Ops_l325_16,31'h0};
      end else begin
        _zz_when_Fp16Ops_l325_15 = {{_zz_when_Fp16Ops_l325_16,_zz__zz_when_Fp16Ops_l325_15},{_zz__zz_when_Fp16Ops_l325_15_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_27) begin
        _zz_when_Fp16Ops_l325_15 = {{{_zz_when_Fp16Ops_l325_16,8'hff},_zz_when_Fp16Ops_l231_27},13'h0};
      end else begin
        _zz_when_Fp16Ops_l325_15 = {{{_zz_when_Fp16Ops_l325_16,_zz__zz_when_Fp16Ops_l325_15_4},_zz_when_Fp16Ops_l231_27},13'h0};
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
      _zz_when_Fp16Ops_l325_17 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_41) begin
        _zz_when_Fp16Ops_l325_17 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_41) begin
          _zz_when_Fp16Ops_l325_17 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_41) begin
            _zz_when_Fp16Ops_l325_17 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l325_17 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_41 = _zz_when_Fp16Ops_l90_298[2];
  assign when_Fp16Ops_l94_41 = _zz_when_Fp16Ops_l90_298[1];
  assign when_Fp16Ops_l96_41 = _zz_when_Fp16Ops_l90_298[0];
  assign _zz_when_Fp16Ops_l325_18 = (_zz_when_Fp16Ops_l90_297 ? _zz__zz_when_Fp16Ops_l325_18 : _zz__zz_when_Fp16Ops_l325_18_2);
  assign _zz_when_Fp16Ops_l325_19 = (_zz__zz_when_Fp16Ops_l325_19 + 5'h01);
  assign when_Fp16Ops_l243_27 = (_zz_when_Fp16Ops_l230_67 == 5'h1f);
  assign _zz_when_Fp16Ops_l315_6 = accum_fp_3[31];
  assign _zz_when_Fp16Ops_l315_7 = _zz_when_Fp16Ops_l325_15[31];
  assign _zz_when_Fp16Ops_l350_24 = accum_fp_3[30 : 23];
  assign _zz_when_Fp16Ops_l350_25 = _zz_when_Fp16Ops_l325_15[30 : 23];
  assign when_Fp16Ops_l324_3 = (accum_fp_3[30 : 0] == 31'h0);
  assign when_Fp16Ops_l325_3 = (_zz_when_Fp16Ops_l325_15[30 : 0] == 31'h0);
  assign when_Fp16Ops_l318_3 = ((accum_fp_3[30 : 23] == 8'hff) && (accum_fp_3[22 : 0] == 23'h0));
  assign when_Fp16Ops_l319_3 = ((_zz_when_Fp16Ops_l325_15[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l325_15[22 : 0] == 23'h0));
  assign when_Fp16Ops_l313_3 = (((accum_fp_3[30 : 23] == 8'hff) && (accum_fp_3[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l325_15[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l325_15[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l313_3) begin
      _zz_accum_fp_3 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l314_3) begin
        if(when_Fp16Ops_l315_3) begin
          _zz_accum_fp_3 = 32'h7fc00000;
        end else begin
          _zz_accum_fp_3 = accum_fp_3;
        end
      end else begin
        if(when_Fp16Ops_l318_3) begin
          _zz_accum_fp_3 = accum_fp_3;
        end else begin
          if(when_Fp16Ops_l319_3) begin
            _zz_accum_fp_3 = _zz_when_Fp16Ops_l325_15;
          end else begin
            if(when_Fp16Ops_l320_3) begin
              _zz_accum_fp_3 = {(_zz_when_Fp16Ops_l315_6 && _zz_when_Fp16Ops_l315_7),31'h0};
            end else begin
              if(when_Fp16Ops_l324_3) begin
                _zz_accum_fp_3 = _zz_when_Fp16Ops_l325_15;
              end else begin
                if(when_Fp16Ops_l325_3) begin
                  _zz_accum_fp_3 = accum_fp_3;
                end else begin
                  if(when_Fp16Ops_l368_3) begin
                    _zz_accum_fp_3 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l406_3) begin
                      _zz_accum_fp_3 = {{_zz_when_Fp16Ops_l364_15,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l409_3) begin
                        _zz_accum_fp_3 = {{_zz_when_Fp16Ops_l364_15,_zz__zz_accum_fp_3},_zz_accum_fp_3_7};
                      end else begin
                        if(when_Fp16Ops_l412_3) begin
                          _zz_accum_fp_3 = {{_zz_when_Fp16Ops_l364_15,(_zz_accum_fp_3_14 ? 8'h01 : 8'h0)},(_zz_accum_fp_3_14 ? 23'h0 : _zz_accum_fp_3_13[22 : 0])};
                        end else begin
                          _zz_accum_fp_3 = {_zz_when_Fp16Ops_l364_15,31'h0};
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

  assign when_Fp16Ops_l315_3 = (_zz_when_Fp16Ops_l315_6 != _zz_when_Fp16Ops_l315_7);
  assign _zz_when_Fp16Ops_l350_26 = (_zz_when_Fp16Ops_l350_24 == 8'h0);
  assign _zz_when_Fp16Ops_l350_27 = (_zz_when_Fp16Ops_l350_25 == 8'h0);
  assign _zz_when_Fp16Ops_l350_28 = (_zz_when_Fp16Ops_l350_26 ? 8'h01 : _zz_when_Fp16Ops_l350_24);
  assign _zz_when_Fp16Ops_l350_29 = (_zz_when_Fp16Ops_l350_27 ? 8'h01 : _zz_when_Fp16Ops_l350_25);
  assign _zz_when_Fp16Ops_l364_12 = {(_zz_when_Fp16Ops_l350_26 ? 1'b0 : 1'b1),accum_fp_3[22 : 0]};
  assign _zz_when_Fp16Ops_l364_13 = {(_zz_when_Fp16Ops_l350_27 ? 1'b0 : 1'b1),_zz_when_Fp16Ops_l325_15[22 : 0]};
  assign _zz_when_Fp16Ops_l364_14 = ((_zz_when_Fp16Ops_l350_28 < _zz_when_Fp16Ops_l350_29) || ((_zz_when_Fp16Ops_l350_29 == _zz_when_Fp16Ops_l350_28) && (_zz_when_Fp16Ops_l364_12 < _zz_when_Fp16Ops_l364_13)));
  assign _zz_when_Fp16Ops_l364_15 = (_zz_when_Fp16Ops_l364_14 ? _zz_when_Fp16Ops_l315_7 : _zz_when_Fp16Ops_l315_6);
  assign _zz_when_Fp16Ops_l350_30 = (_zz_when_Fp16Ops_l364_14 ? _zz_when_Fp16Ops_l350_29 : _zz_when_Fp16Ops_l350_28);
  assign _zz_when_Fp16Ops_l350_31 = (_zz_when_Fp16Ops_l350_30 - (_zz_when_Fp16Ops_l364_14 ? _zz_when_Fp16Ops_l350_28 : _zz_when_Fp16Ops_l350_29));
  assign _zz_when_Fp16Ops_l368_12 = {(_zz_when_Fp16Ops_l364_14 ? _zz_when_Fp16Ops_l364_13 : _zz_when_Fp16Ops_l364_12),3'b000};
  assign _zz_accum_fp_3_1 = {(_zz_when_Fp16Ops_l364_14 ? _zz_when_Fp16Ops_l364_12 : _zz_when_Fp16Ops_l364_13),3'b000};
  assign when_Fp16Ops_l350_3 = (8'h1b <= _zz_when_Fp16Ops_l350_31);
  always @(*) begin
    if(when_Fp16Ops_l350_3) begin
      _zz_when_Fp16Ops_l368_13 = 27'h0;
    end else begin
      _zz_when_Fp16Ops_l368_13 = (_zz_accum_fp_3_1 >>> _zz__zz_when_Fp16Ops_l368_13);
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l350_3) begin
      _zz_accum_fp_3_2 = (|_zz_accum_fp_3_1);
    end else begin
      _zz_accum_fp_3_2 = (|(_zz_accum_fp_3_1 & _zz__zz_accum_fp_3_2[26 : 0]));
    end
  end

  assign _zz_when_Fp16Ops_l368_14 = (_zz_when_Fp16Ops_l368_13 | _zz__zz_when_Fp16Ops_l368_14);
  assign when_Fp16Ops_l364_3 = (_zz_when_Fp16Ops_l364_15 != (_zz_when_Fp16Ops_l364_14 ? _zz_when_Fp16Ops_l315_6 : _zz_when_Fp16Ops_l315_7));
  always @(*) begin
    if(when_Fp16Ops_l364_3) begin
      _zz_when_Fp16Ops_l368_15 = (_zz__zz_when_Fp16Ops_l368_15 - _zz__zz_when_Fp16Ops_l368_15_1);
    end else begin
      _zz_when_Fp16Ops_l368_15 = (_zz__zz_when_Fp16Ops_l368_15_2 + _zz__zz_when_Fp16Ops_l368_15_3);
    end
  end

  assign when_Fp16Ops_l368_3 = (_zz_when_Fp16Ops_l368_15 == 28'h0);
  assign _zz_when_Fp16Ops_l377_33 = {20'd0, _zz_when_Fp16Ops_l368_15};
  assign _zz_when_Fp16Ops_l377_34 = _zz_when_Fp16Ops_l377_33[47 : 16];
  assign _zz_when_Fp16Ops_l377_35 = _zz_when_Fp16Ops_l377_34[31 : 16];
  assign _zz_when_Fp16Ops_l377_36 = (_zz_when_Fp16Ops_l377_35 == 16'h0);
  assign _zz_when_Fp16Ops_l90_299 = (_zz_when_Fp16Ops_l377_36 ? _zz_when_Fp16Ops_l377_34[15 : 0] : _zz_when_Fp16Ops_l377_35);
  assign _zz_when_Fp16Ops_l90_300 = _zz_when_Fp16Ops_l90_299[15 : 8];
  assign _zz_when_Fp16Ops_l90_301 = (_zz_when_Fp16Ops_l90_300 == 8'h0);
  assign _zz_when_Fp16Ops_l90_302 = (_zz_when_Fp16Ops_l90_301 ? _zz_when_Fp16Ops_l90_299[7 : 0] : _zz_when_Fp16Ops_l90_300);
  assign _zz_when_Fp16Ops_l90_303 = _zz_when_Fp16Ops_l90_302[7 : 4];
  assign _zz_when_Fp16Ops_l90_304 = (_zz_when_Fp16Ops_l90_303 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_305 = (_zz_when_Fp16Ops_l90_304 ? _zz_when_Fp16Ops_l90_302[3 : 0] : _zz_when_Fp16Ops_l90_303);
  assign when_Fp16Ops_l90_42 = _zz_when_Fp16Ops_l90_305[3];
  always @(*) begin
    if(when_Fp16Ops_l90_42) begin
      _zz_when_Fp16Ops_l377_37 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_42) begin
        _zz_when_Fp16Ops_l377_37 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_42) begin
          _zz_when_Fp16Ops_l377_37 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_42) begin
            _zz_when_Fp16Ops_l377_37 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l377_37 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_42 = _zz_when_Fp16Ops_l90_305[2];
  assign when_Fp16Ops_l94_42 = _zz_when_Fp16Ops_l90_305[1];
  assign when_Fp16Ops_l96_42 = _zz_when_Fp16Ops_l90_305[0];
  assign _zz_when_Fp16Ops_l377_38 = (_zz_when_Fp16Ops_l90_304 ? _zz__zz_when_Fp16Ops_l377_38 : _zz__zz_when_Fp16Ops_l377_38_2);
  assign _zz_when_Fp16Ops_l377_39 = (_zz_when_Fp16Ops_l90_301 ? _zz__zz_when_Fp16Ops_l377_39 : _zz__zz_when_Fp16Ops_l377_39_2);
  assign _zz_when_Fp16Ops_l90_306 = _zz_when_Fp16Ops_l377_33[15 : 0];
  assign _zz_when_Fp16Ops_l90_307 = _zz_when_Fp16Ops_l90_306[15 : 8];
  assign _zz_when_Fp16Ops_l377_40 = (_zz_when_Fp16Ops_l90_307 == 8'h0);
  assign _zz_when_Fp16Ops_l90_308 = (_zz_when_Fp16Ops_l377_40 ? _zz_when_Fp16Ops_l90_306[7 : 0] : _zz_when_Fp16Ops_l90_307);
  assign _zz_when_Fp16Ops_l90_309 = _zz_when_Fp16Ops_l90_308[7 : 4];
  assign _zz_when_Fp16Ops_l90_310 = (_zz_when_Fp16Ops_l90_309 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_311 = (_zz_when_Fp16Ops_l90_310 ? _zz_when_Fp16Ops_l90_308[3 : 0] : _zz_when_Fp16Ops_l90_309);
  assign when_Fp16Ops_l90_43 = _zz_when_Fp16Ops_l90_311[3];
  always @(*) begin
    if(when_Fp16Ops_l90_43) begin
      _zz_when_Fp16Ops_l377_41 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_43) begin
        _zz_when_Fp16Ops_l377_41 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_43) begin
          _zz_when_Fp16Ops_l377_41 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_43) begin
            _zz_when_Fp16Ops_l377_41 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l377_41 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_43 = _zz_when_Fp16Ops_l90_311[2];
  assign when_Fp16Ops_l94_43 = _zz_when_Fp16Ops_l90_311[1];
  assign when_Fp16Ops_l96_43 = _zz_when_Fp16Ops_l90_311[0];
  assign _zz_when_Fp16Ops_l377_42 = (_zz_when_Fp16Ops_l90_310 ? _zz__zz_when_Fp16Ops_l377_42 : _zz__zz_when_Fp16Ops_l377_42_2);
  assign _zz_when_Fp16Ops_l377_43 = (6'h2f - ((_zz_when_Fp16Ops_l377_34 == 32'h0) ? _zz__zz_when_Fp16Ops_l377_43 : (_zz_when_Fp16Ops_l377_36 ? _zz__zz_when_Fp16Ops_l377_43_6 : _zz__zz_when_Fp16Ops_l377_43_8)));
  assign when_Fp16Ops_l377_3 = (6'h1a < _zz_when_Fp16Ops_l377_43);
  assign _zz_when_Fp16Ops_l406_16 = _zz__zz_when_Fp16Ops_l406_16[4:0];
  always @(*) begin
    if(when_Fp16Ops_l377_3) begin
      _zz_accum_fp_3_3 = (_zz_when_Fp16Ops_l368_15 >>> _zz_when_Fp16Ops_l406_16);
    end else begin
      if(when_Fp16Ops_l383_3) begin
        _zz_accum_fp_3_3 = (_zz_when_Fp16Ops_l368_15 <<< _zz_when_Fp16Ops_l406_17);
      end else begin
        _zz_accum_fp_3_3 = _zz_when_Fp16Ops_l368_15;
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l377_3) begin
      _zz_accum_fp_3_4 = (|(_zz_when_Fp16Ops_l368_15 & _zz__zz_accum_fp_3_4[27 : 0]));
    end else begin
      if(when_Fp16Ops_l383_3) begin
        _zz_accum_fp_3_4 = 1'b0;
      end else begin
        _zz_accum_fp_3_4 = 1'b0;
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l377_3) begin
      _zz_when_Fp16Ops_l406_15 = ($signed(_zz__zz_when_Fp16Ops_l406_15) + $signed(_zz__zz_when_Fp16Ops_l406_15_2));
    end else begin
      if(when_Fp16Ops_l383_3) begin
        _zz_when_Fp16Ops_l406_15 = ($signed(_zz__zz_when_Fp16Ops_l406_15_4) - $signed(_zz__zz_when_Fp16Ops_l406_15_6));
      end else begin
        _zz_when_Fp16Ops_l406_15 = _zz__zz_when_Fp16Ops_l406_15_8;
      end
    end
  end

  assign _zz_when_Fp16Ops_l406_17 = _zz__zz_when_Fp16Ops_l406_17[4:0];
  assign when_Fp16Ops_l383_3 = (_zz_when_Fp16Ops_l377_43 < 6'h1a);
  assign _zz_accum_fp_3_5 = _zz_accum_fp_3_3[25 : 3];
  assign _zz_accum_fp_3_6 = (_zz__zz_accum_fp_3_6 + _zz__zz_accum_fp_3_6_1);
  assign _zz_when_Fp16Ops_l406_18 = _zz_accum_fp_3_6[23];
  assign _zz_when_Fp16Ops_l406_19 = ($signed(_zz_when_Fp16Ops_l406_15) + $signed(_zz__zz_when_Fp16Ops_l406_19));
  assign _zz_accum_fp_3_7 = (_zz_when_Fp16Ops_l406_18 ? 23'h0 : _zz_accum_fp_3_6[22 : 0]);
  assign when_Fp16Ops_l406_3 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l406_19));
  assign _zz_accum_fp_3_8 = _zz__zz_accum_fp_3_8[7:0];
  assign _zz_accum_fp_3_9 = ((8'h1a < _zz_accum_fp_3_8) ? 5'h1a : _zz__zz_accum_fp_3_9);
  assign _zz_accum_fp_3_10 = {{1'b1,_zz_accum_fp_3_7},2'b00};
  assign _zz_accum_fp_3_11 = (_zz_accum_fp_3_10 >>> _zz_accum_fp_3_9);
  assign _zz_accum_fp_3_12 = _zz_accum_fp_3_11[24 : 2];
  assign _zz_accum_fp_3_13 = (_zz__zz_accum_fp_3_13 + _zz__zz_accum_fp_3_13_1);
  assign _zz_accum_fp_3_14 = _zz_accum_fp_3_13[23];
  assign when_Fp16Ops_l409_3 = ($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l406_19));
  assign when_Fp16Ops_l412_3 = ($signed(10'h36b) <= $signed(_zz_when_Fp16Ops_l406_19));
  assign when_Fp16Ops_l314_3 = (when_Fp16Ops_l318_3 && when_Fp16Ops_l319_3);
  assign when_Fp16Ops_l320_3 = (when_Fp16Ops_l324_3 && when_Fp16Ops_l325_3);
  assign when_MacArrayV2_l264_4 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l230_68 = (activeBuf ? _zz__zz_when_Fp16Ops_l230_68 : _zz__zz_when_Fp16Ops_l230_68_1);
  assign _zz_when_Fp16Ops_l565_121 = _zz_when_Fp16Ops_l230_68[15];
  assign _zz_when_Fp16Ops_l230_69 = _zz_when_Fp16Ops_l230_68[14 : 10];
  assign _zz_when_Fp16Ops_l231_28 = _zz_when_Fp16Ops_l230_68[9 : 0];
  assign when_Fp16Ops_l230_28 = (_zz_when_Fp16Ops_l230_69 == 5'h0);
  assign when_Fp16Ops_l231_28 = (_zz_when_Fp16Ops_l231_28 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_28) begin
      if(when_Fp16Ops_l231_28) begin
        _zz_when_Fp16Ops_l565_120 = {_zz_when_Fp16Ops_l565_121,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_120 = {{_zz_when_Fp16Ops_l565_121,_zz__zz_when_Fp16Ops_l565_120},{_zz__zz_when_Fp16Ops_l565_120_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_28) begin
        _zz_when_Fp16Ops_l565_120 = {{{_zz_when_Fp16Ops_l565_121,8'hff},_zz_when_Fp16Ops_l231_28},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_120 = {{{_zz_when_Fp16Ops_l565_121,_zz__zz_when_Fp16Ops_l565_120_4},_zz_when_Fp16Ops_l231_28},13'h0};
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
      _zz_when_Fp16Ops_l565_122 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_44) begin
        _zz_when_Fp16Ops_l565_122 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_44) begin
          _zz_when_Fp16Ops_l565_122 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_44) begin
            _zz_when_Fp16Ops_l565_122 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_122 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_44 = _zz_when_Fp16Ops_l90_318[2];
  assign when_Fp16Ops_l94_44 = _zz_when_Fp16Ops_l90_318[1];
  assign when_Fp16Ops_l96_44 = _zz_when_Fp16Ops_l90_318[0];
  assign _zz_when_Fp16Ops_l565_123 = (_zz_when_Fp16Ops_l90_317 ? _zz__zz_when_Fp16Ops_l565_123 : _zz__zz_when_Fp16Ops_l565_123_2);
  assign _zz_when_Fp16Ops_l565_124 = (_zz__zz_when_Fp16Ops_l565_124 + 5'h01);
  assign when_Fp16Ops_l243_28 = (_zz_when_Fp16Ops_l230_69 == 5'h1f);
  assign _zz_when_Fp16Ops_l565_126 = act_fp16[15];
  assign _zz_when_Fp16Ops_l230_70 = act_fp16[14 : 10];
  assign _zz_when_Fp16Ops_l231_29 = act_fp16[9 : 0];
  assign when_Fp16Ops_l230_29 = (_zz_when_Fp16Ops_l230_70 == 5'h0);
  assign when_Fp16Ops_l231_29 = (_zz_when_Fp16Ops_l231_29 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_29) begin
      if(when_Fp16Ops_l231_29) begin
        _zz_when_Fp16Ops_l565_125 = {_zz_when_Fp16Ops_l565_126,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_125 = {{_zz_when_Fp16Ops_l565_126,_zz__zz_when_Fp16Ops_l565_125},{_zz__zz_when_Fp16Ops_l565_125_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_29) begin
        _zz_when_Fp16Ops_l565_125 = {{{_zz_when_Fp16Ops_l565_126,8'hff},_zz_when_Fp16Ops_l231_29},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_125 = {{{_zz_when_Fp16Ops_l565_126,_zz__zz_when_Fp16Ops_l565_125_4},_zz_when_Fp16Ops_l231_29},13'h0};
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
      _zz_when_Fp16Ops_l565_127 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_45) begin
        _zz_when_Fp16Ops_l565_127 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_45) begin
          _zz_when_Fp16Ops_l565_127 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_45) begin
            _zz_when_Fp16Ops_l565_127 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_127 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_45 = _zz_when_Fp16Ops_l90_325[2];
  assign when_Fp16Ops_l94_45 = _zz_when_Fp16Ops_l90_325[1];
  assign when_Fp16Ops_l96_45 = _zz_when_Fp16Ops_l90_325[0];
  assign _zz_when_Fp16Ops_l565_128 = (_zz_when_Fp16Ops_l90_324 ? _zz__zz_when_Fp16Ops_l565_128 : _zz__zz_when_Fp16Ops_l565_128_2);
  assign _zz_when_Fp16Ops_l565_129 = (_zz__zz_when_Fp16Ops_l565_129 + 5'h01);
  assign when_Fp16Ops_l243_29 = (_zz_when_Fp16Ops_l230_70 == 5'h1f);
  assign _zz_when_Fp16Ops_l515_37 = (_zz_when_Fp16Ops_l565_120[31] ^ _zz_when_Fp16Ops_l565_125[31]);
  assign when_Fp16Ops_l565_12 = (((_zz_when_Fp16Ops_l565_120[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_120[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l565_125[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_125[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l565_12) begin
      _zz_when_Fp16Ops_l515_36 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l567_12) begin
        _zz_when_Fp16Ops_l515_36 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l569_12) begin
          _zz_when_Fp16Ops_l515_36 = {{_zz_when_Fp16Ops_l515_37,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l571_12) begin
            _zz_when_Fp16Ops_l515_36 = {_zz_when_Fp16Ops_l515_37,31'h0};
          end else begin
            if(when_Fp16Ops_l603_12) begin
              _zz_when_Fp16Ops_l515_36 = {{_zz_when_Fp16Ops_l515_37,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l605_12) begin
                _zz_when_Fp16Ops_l515_36 = {_zz_when_Fp16Ops_l515_37,31'h0};
              end else begin
                _zz_when_Fp16Ops_l515_36 = {{_zz_when_Fp16Ops_l515_37,_zz__zz_when_Fp16Ops_l515_36},_zz_when_Fp16Ops_l515_38};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l587_12 = ({1'b1,_zz_when_Fp16Ops_l565_120[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l565_125[22 : 0]});
  assign when_Fp16Ops_l587_12 = _zz_when_Fp16Ops_l587_12[47];
  always @(*) begin
    if(when_Fp16Ops_l587_12) begin
      _zz_when_Fp16Ops_l600_36 = _zz_when_Fp16Ops_l587_12[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l600_36 = _zz_when_Fp16Ops_l587_12[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l587_12) begin
      _zz_when_Fp16Ops_l600_37 = _zz_when_Fp16Ops_l587_12[23];
    end else begin
      _zz_when_Fp16Ops_l600_37 = _zz_when_Fp16Ops_l587_12[22];
    end
  end

  assign _zz_when_Fp16Ops_l600_38 = (_zz__zz_when_Fp16Ops_l600_38 + _zz__zz_when_Fp16Ops_l600_38_1);
  assign when_Fp16Ops_l600_12 = _zz_when_Fp16Ops_l600_38[23];
  assign _zz_when_Fp16Ops_l603_12 = ($signed(_zz__zz_when_Fp16Ops_l603_12_1) + $signed(_zz__zz_when_Fp16Ops_l603_12_13));
  always @(*) begin
    if(when_Fp16Ops_l600_12) begin
      _zz_when_Fp16Ops_l515_38 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l515_38 = _zz_when_Fp16Ops_l600_38[22 : 0];
    end
  end

  assign when_Fp16Ops_l603_12 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l603_12));
  assign when_Fp16Ops_l605_12 = ($signed(_zz_when_Fp16Ops_l603_12) <= $signed(10'h0));
  assign when_Fp16Ops_l567_12 = ((((_zz_when_Fp16Ops_l565_120[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_120[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l565_125[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l565_120[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l565_125[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_125[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l569_12 = (((_zz_when_Fp16Ops_l565_120[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_120[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l565_125[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_125[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l571_12 = ((_zz_when_Fp16Ops_l565_120[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l565_125[30 : 0] == 31'h0));
  assign _zz_when_Fp16Ops_l230_72 = _zz_when_Fp16Ops_l515_36[31];
  assign _zz_when_Fp16Ops_l518_72 = {1'b1,_zz_when_Fp16Ops_l515_36[22 : 0]};
  assign _zz_when_Fp16Ops_l492_12 = ($signed(_zz__zz_when_Fp16Ops_l492_12) - $signed(10'h070));
  assign when_Fp16Ops_l492_12 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_12));
  assign when_Fp16Ops_l480_12 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_12)) && ($signed(_zz_when_Fp16Ops_l492_12) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_12 = (($signed(_zz_when_Fp16Ops_l492_12) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_12)));
  assign _zz_when_Fp16Ops_l518_73 = {8'h0,_zz_when_Fp16Ops_l518_72};
  assign _zz_when_Fp16Ops_l518_74 = (_zz__zz_when_Fp16Ops_l518_74 - 5'h02);
  assign _zz_when_Fp16Ops_l518_75 = (_zz_when_Fp16Ops_l518_73 >>> _zz_when_Fp16Ops_l518_74);
  always @(*) begin
    if(when_Fp16Ops_l480_12) begin
      _zz_when_Fp16Ops_l518_76 = _zz_when_Fp16Ops_l518_72[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_12) begin
        _zz_when_Fp16Ops_l518_76 = _zz_when_Fp16Ops_l518_75[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_12) begin
          _zz_when_Fp16Ops_l518_76 = 10'h0;
        end else begin
          _zz_when_Fp16Ops_l518_76 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_12) begin
      _zz_when_Fp16Ops_l518_77 = _zz_when_Fp16Ops_l518_72[12];
    end else begin
      if(when_Fp16Ops_l486_12) begin
        _zz_when_Fp16Ops_l518_77 = _zz_when_Fp16Ops_l518_75[1];
      end else begin
        if(when_Fp16Ops_l492_12) begin
          _zz_when_Fp16Ops_l518_77 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l518_77 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_12) begin
      _zz_when_Fp16Ops_l518_78 = _zz_when_Fp16Ops_l518_72[11];
    end else begin
      if(when_Fp16Ops_l486_12) begin
        _zz_when_Fp16Ops_l518_78 = _zz_when_Fp16Ops_l518_75[0];
      end else begin
        if(when_Fp16Ops_l492_12) begin
          _zz_when_Fp16Ops_l518_78 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l518_78 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_12) begin
      _zz_when_Fp16Ops_l518_79 = (|_zz_when_Fp16Ops_l518_72[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_12) begin
        _zz_when_Fp16Ops_l518_79 = (|(_zz_when_Fp16Ops_l518_73 & _zz__zz_when_Fp16Ops_l518_79[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_12) begin
          _zz_when_Fp16Ops_l518_79 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l518_79 = (|_zz_when_Fp16Ops_l518_72);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_12) begin
      _zz_when_Fp16Ops_l518_80 = _zz_when_Fp16Ops_l492_12;
    end else begin
      if(when_Fp16Ops_l486_12) begin
        _zz_when_Fp16Ops_l518_80 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_12) begin
          _zz_when_Fp16Ops_l518_80 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_80 = 10'h0;
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l518_81 = (_zz__zz_when_Fp16Ops_l518_81 + _zz__zz_when_Fp16Ops_l518_81_1);
  assign _zz_when_Fp16Ops_l518_82 = _zz_when_Fp16Ops_l518_81[10];
  assign _zz_when_Fp16Ops_l518_83 = ($signed(_zz_when_Fp16Ops_l518_80) + $signed(_zz__zz_when_Fp16Ops_l518_83));
  assign _zz_when_Fp16Ops_l230_73 = (_zz_when_Fp16Ops_l518_82 ? 10'h0 : _zz_when_Fp16Ops_l518_81[9 : 0]);
  assign when_Fp16Ops_l515_12 = ((_zz_when_Fp16Ops_l515_36[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_36[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_12) begin
      _zz_when_Fp16Ops_l230_71 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_12) begin
        _zz_when_Fp16Ops_l230_71 = {{_zz_when_Fp16Ops_l230_72,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_12) begin
          _zz_when_Fp16Ops_l230_71 = {_zz_when_Fp16Ops_l230_72,15'h0};
        end else begin
          if(when_Fp16Ops_l518_12) begin
            _zz_when_Fp16Ops_l230_71 = {{_zz_when_Fp16Ops_l230_72,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_12) begin
              _zz_when_Fp16Ops_l230_71 = {{_zz_when_Fp16Ops_l230_72,5'h0},_zz_when_Fp16Ops_l230_73};
            end else begin
              if(when_Fp16Ops_l520_12) begin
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

  assign when_Fp16Ops_l516_12 = ((_zz_when_Fp16Ops_l515_36[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_36[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_12 = (_zz_when_Fp16Ops_l515_36[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_12 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_83));
  assign when_Fp16Ops_l519_12 = ($signed(_zz_when_Fp16Ops_l518_83) == $signed(10'h0));
  assign when_Fp16Ops_l520_12 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_83));
  assign _zz_when_Fp16Ops_l325_21 = _zz_when_Fp16Ops_l230_71[15];
  assign _zz_when_Fp16Ops_l230_74 = _zz_when_Fp16Ops_l230_71[14 : 10];
  assign _zz_when_Fp16Ops_l231_30 = _zz_when_Fp16Ops_l230_71[9 : 0];
  assign when_Fp16Ops_l230_30 = (_zz_when_Fp16Ops_l230_74 == 5'h0);
  assign when_Fp16Ops_l231_30 = (_zz_when_Fp16Ops_l231_30 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_30) begin
      if(when_Fp16Ops_l231_30) begin
        _zz_when_Fp16Ops_l325_20 = {_zz_when_Fp16Ops_l325_21,31'h0};
      end else begin
        _zz_when_Fp16Ops_l325_20 = {{_zz_when_Fp16Ops_l325_21,_zz__zz_when_Fp16Ops_l325_20},{_zz__zz_when_Fp16Ops_l325_20_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_30) begin
        _zz_when_Fp16Ops_l325_20 = {{{_zz_when_Fp16Ops_l325_21,8'hff},_zz_when_Fp16Ops_l231_30},13'h0};
      end else begin
        _zz_when_Fp16Ops_l325_20 = {{{_zz_when_Fp16Ops_l325_21,_zz__zz_when_Fp16Ops_l325_20_4},_zz_when_Fp16Ops_l231_30},13'h0};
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
      _zz_when_Fp16Ops_l325_22 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_46) begin
        _zz_when_Fp16Ops_l325_22 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_46) begin
          _zz_when_Fp16Ops_l325_22 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_46) begin
            _zz_when_Fp16Ops_l325_22 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l325_22 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_46 = _zz_when_Fp16Ops_l90_332[2];
  assign when_Fp16Ops_l94_46 = _zz_when_Fp16Ops_l90_332[1];
  assign when_Fp16Ops_l96_46 = _zz_when_Fp16Ops_l90_332[0];
  assign _zz_when_Fp16Ops_l325_23 = (_zz_when_Fp16Ops_l90_331 ? _zz__zz_when_Fp16Ops_l325_23 : _zz__zz_when_Fp16Ops_l325_23_2);
  assign _zz_when_Fp16Ops_l325_24 = (_zz__zz_when_Fp16Ops_l325_24 + 5'h01);
  assign when_Fp16Ops_l243_30 = (_zz_when_Fp16Ops_l230_74 == 5'h1f);
  assign _zz_when_Fp16Ops_l315_8 = accum_fp_4[31];
  assign _zz_when_Fp16Ops_l315_9 = _zz_when_Fp16Ops_l325_20[31];
  assign _zz_when_Fp16Ops_l350_32 = accum_fp_4[30 : 23];
  assign _zz_when_Fp16Ops_l350_33 = _zz_when_Fp16Ops_l325_20[30 : 23];
  assign when_Fp16Ops_l324_4 = (accum_fp_4[30 : 0] == 31'h0);
  assign when_Fp16Ops_l325_4 = (_zz_when_Fp16Ops_l325_20[30 : 0] == 31'h0);
  assign when_Fp16Ops_l318_4 = ((accum_fp_4[30 : 23] == 8'hff) && (accum_fp_4[22 : 0] == 23'h0));
  assign when_Fp16Ops_l319_4 = ((_zz_when_Fp16Ops_l325_20[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l325_20[22 : 0] == 23'h0));
  assign when_Fp16Ops_l313_4 = (((accum_fp_4[30 : 23] == 8'hff) && (accum_fp_4[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l325_20[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l325_20[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l313_4) begin
      _zz_accum_fp_4 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l314_4) begin
        if(when_Fp16Ops_l315_4) begin
          _zz_accum_fp_4 = 32'h7fc00000;
        end else begin
          _zz_accum_fp_4 = accum_fp_4;
        end
      end else begin
        if(when_Fp16Ops_l318_4) begin
          _zz_accum_fp_4 = accum_fp_4;
        end else begin
          if(when_Fp16Ops_l319_4) begin
            _zz_accum_fp_4 = _zz_when_Fp16Ops_l325_20;
          end else begin
            if(when_Fp16Ops_l320_4) begin
              _zz_accum_fp_4 = {(_zz_when_Fp16Ops_l315_8 && _zz_when_Fp16Ops_l315_9),31'h0};
            end else begin
              if(when_Fp16Ops_l324_4) begin
                _zz_accum_fp_4 = _zz_when_Fp16Ops_l325_20;
              end else begin
                if(when_Fp16Ops_l325_4) begin
                  _zz_accum_fp_4 = accum_fp_4;
                end else begin
                  if(when_Fp16Ops_l368_4) begin
                    _zz_accum_fp_4 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l406_4) begin
                      _zz_accum_fp_4 = {{_zz_when_Fp16Ops_l364_19,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l409_4) begin
                        _zz_accum_fp_4 = {{_zz_when_Fp16Ops_l364_19,_zz__zz_accum_fp_4},_zz_accum_fp_4_7};
                      end else begin
                        if(when_Fp16Ops_l412_4) begin
                          _zz_accum_fp_4 = {{_zz_when_Fp16Ops_l364_19,(_zz_accum_fp_4_14 ? 8'h01 : 8'h0)},(_zz_accum_fp_4_14 ? 23'h0 : _zz_accum_fp_4_13[22 : 0])};
                        end else begin
                          _zz_accum_fp_4 = {_zz_when_Fp16Ops_l364_19,31'h0};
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

  assign when_Fp16Ops_l315_4 = (_zz_when_Fp16Ops_l315_8 != _zz_when_Fp16Ops_l315_9);
  assign _zz_when_Fp16Ops_l350_34 = (_zz_when_Fp16Ops_l350_32 == 8'h0);
  assign _zz_when_Fp16Ops_l350_35 = (_zz_when_Fp16Ops_l350_33 == 8'h0);
  assign _zz_when_Fp16Ops_l350_36 = (_zz_when_Fp16Ops_l350_34 ? 8'h01 : _zz_when_Fp16Ops_l350_32);
  assign _zz_when_Fp16Ops_l350_37 = (_zz_when_Fp16Ops_l350_35 ? 8'h01 : _zz_when_Fp16Ops_l350_33);
  assign _zz_when_Fp16Ops_l364_16 = {(_zz_when_Fp16Ops_l350_34 ? 1'b0 : 1'b1),accum_fp_4[22 : 0]};
  assign _zz_when_Fp16Ops_l364_17 = {(_zz_when_Fp16Ops_l350_35 ? 1'b0 : 1'b1),_zz_when_Fp16Ops_l325_20[22 : 0]};
  assign _zz_when_Fp16Ops_l364_18 = ((_zz_when_Fp16Ops_l350_36 < _zz_when_Fp16Ops_l350_37) || ((_zz_when_Fp16Ops_l350_37 == _zz_when_Fp16Ops_l350_36) && (_zz_when_Fp16Ops_l364_16 < _zz_when_Fp16Ops_l364_17)));
  assign _zz_when_Fp16Ops_l364_19 = (_zz_when_Fp16Ops_l364_18 ? _zz_when_Fp16Ops_l315_9 : _zz_when_Fp16Ops_l315_8);
  assign _zz_when_Fp16Ops_l350_38 = (_zz_when_Fp16Ops_l364_18 ? _zz_when_Fp16Ops_l350_37 : _zz_when_Fp16Ops_l350_36);
  assign _zz_when_Fp16Ops_l350_39 = (_zz_when_Fp16Ops_l350_38 - (_zz_when_Fp16Ops_l364_18 ? _zz_when_Fp16Ops_l350_36 : _zz_when_Fp16Ops_l350_37));
  assign _zz_when_Fp16Ops_l368_16 = {(_zz_when_Fp16Ops_l364_18 ? _zz_when_Fp16Ops_l364_17 : _zz_when_Fp16Ops_l364_16),3'b000};
  assign _zz_accum_fp_4_1 = {(_zz_when_Fp16Ops_l364_18 ? _zz_when_Fp16Ops_l364_16 : _zz_when_Fp16Ops_l364_17),3'b000};
  assign when_Fp16Ops_l350_4 = (8'h1b <= _zz_when_Fp16Ops_l350_39);
  always @(*) begin
    if(when_Fp16Ops_l350_4) begin
      _zz_when_Fp16Ops_l368_17 = 27'h0;
    end else begin
      _zz_when_Fp16Ops_l368_17 = (_zz_accum_fp_4_1 >>> _zz__zz_when_Fp16Ops_l368_17);
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l350_4) begin
      _zz_accum_fp_4_2 = (|_zz_accum_fp_4_1);
    end else begin
      _zz_accum_fp_4_2 = (|(_zz_accum_fp_4_1 & _zz__zz_accum_fp_4_2[26 : 0]));
    end
  end

  assign _zz_when_Fp16Ops_l368_18 = (_zz_when_Fp16Ops_l368_17 | _zz__zz_when_Fp16Ops_l368_18);
  assign when_Fp16Ops_l364_4 = (_zz_when_Fp16Ops_l364_19 != (_zz_when_Fp16Ops_l364_18 ? _zz_when_Fp16Ops_l315_8 : _zz_when_Fp16Ops_l315_9));
  always @(*) begin
    if(when_Fp16Ops_l364_4) begin
      _zz_when_Fp16Ops_l368_19 = (_zz__zz_when_Fp16Ops_l368_19 - _zz__zz_when_Fp16Ops_l368_19_1);
    end else begin
      _zz_when_Fp16Ops_l368_19 = (_zz__zz_when_Fp16Ops_l368_19_2 + _zz__zz_when_Fp16Ops_l368_19_3);
    end
  end

  assign when_Fp16Ops_l368_4 = (_zz_when_Fp16Ops_l368_19 == 28'h0);
  assign _zz_when_Fp16Ops_l377_44 = {20'd0, _zz_when_Fp16Ops_l368_19};
  assign _zz_when_Fp16Ops_l377_45 = _zz_when_Fp16Ops_l377_44[47 : 16];
  assign _zz_when_Fp16Ops_l377_46 = _zz_when_Fp16Ops_l377_45[31 : 16];
  assign _zz_when_Fp16Ops_l377_47 = (_zz_when_Fp16Ops_l377_46 == 16'h0);
  assign _zz_when_Fp16Ops_l90_333 = (_zz_when_Fp16Ops_l377_47 ? _zz_when_Fp16Ops_l377_45[15 : 0] : _zz_when_Fp16Ops_l377_46);
  assign _zz_when_Fp16Ops_l90_334 = _zz_when_Fp16Ops_l90_333[15 : 8];
  assign _zz_when_Fp16Ops_l90_335 = (_zz_when_Fp16Ops_l90_334 == 8'h0);
  assign _zz_when_Fp16Ops_l90_336 = (_zz_when_Fp16Ops_l90_335 ? _zz_when_Fp16Ops_l90_333[7 : 0] : _zz_when_Fp16Ops_l90_334);
  assign _zz_when_Fp16Ops_l90_337 = _zz_when_Fp16Ops_l90_336[7 : 4];
  assign _zz_when_Fp16Ops_l90_338 = (_zz_when_Fp16Ops_l90_337 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_339 = (_zz_when_Fp16Ops_l90_338 ? _zz_when_Fp16Ops_l90_336[3 : 0] : _zz_when_Fp16Ops_l90_337);
  assign when_Fp16Ops_l90_47 = _zz_when_Fp16Ops_l90_339[3];
  always @(*) begin
    if(when_Fp16Ops_l90_47) begin
      _zz_when_Fp16Ops_l377_48 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_47) begin
        _zz_when_Fp16Ops_l377_48 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_47) begin
          _zz_when_Fp16Ops_l377_48 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_47) begin
            _zz_when_Fp16Ops_l377_48 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l377_48 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_47 = _zz_when_Fp16Ops_l90_339[2];
  assign when_Fp16Ops_l94_47 = _zz_when_Fp16Ops_l90_339[1];
  assign when_Fp16Ops_l96_47 = _zz_when_Fp16Ops_l90_339[0];
  assign _zz_when_Fp16Ops_l377_49 = (_zz_when_Fp16Ops_l90_338 ? _zz__zz_when_Fp16Ops_l377_49 : _zz__zz_when_Fp16Ops_l377_49_2);
  assign _zz_when_Fp16Ops_l377_50 = (_zz_when_Fp16Ops_l90_335 ? _zz__zz_when_Fp16Ops_l377_50 : _zz__zz_when_Fp16Ops_l377_50_2);
  assign _zz_when_Fp16Ops_l90_340 = _zz_when_Fp16Ops_l377_44[15 : 0];
  assign _zz_when_Fp16Ops_l90_341 = _zz_when_Fp16Ops_l90_340[15 : 8];
  assign _zz_when_Fp16Ops_l377_51 = (_zz_when_Fp16Ops_l90_341 == 8'h0);
  assign _zz_when_Fp16Ops_l90_342 = (_zz_when_Fp16Ops_l377_51 ? _zz_when_Fp16Ops_l90_340[7 : 0] : _zz_when_Fp16Ops_l90_341);
  assign _zz_when_Fp16Ops_l90_343 = _zz_when_Fp16Ops_l90_342[7 : 4];
  assign _zz_when_Fp16Ops_l90_344 = (_zz_when_Fp16Ops_l90_343 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_345 = (_zz_when_Fp16Ops_l90_344 ? _zz_when_Fp16Ops_l90_342[3 : 0] : _zz_when_Fp16Ops_l90_343);
  assign when_Fp16Ops_l90_48 = _zz_when_Fp16Ops_l90_345[3];
  always @(*) begin
    if(when_Fp16Ops_l90_48) begin
      _zz_when_Fp16Ops_l377_52 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_48) begin
        _zz_when_Fp16Ops_l377_52 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_48) begin
          _zz_when_Fp16Ops_l377_52 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_48) begin
            _zz_when_Fp16Ops_l377_52 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l377_52 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_48 = _zz_when_Fp16Ops_l90_345[2];
  assign when_Fp16Ops_l94_48 = _zz_when_Fp16Ops_l90_345[1];
  assign when_Fp16Ops_l96_48 = _zz_when_Fp16Ops_l90_345[0];
  assign _zz_when_Fp16Ops_l377_53 = (_zz_when_Fp16Ops_l90_344 ? _zz__zz_when_Fp16Ops_l377_53 : _zz__zz_when_Fp16Ops_l377_53_2);
  assign _zz_when_Fp16Ops_l377_54 = (6'h2f - ((_zz_when_Fp16Ops_l377_45 == 32'h0) ? _zz__zz_when_Fp16Ops_l377_54 : (_zz_when_Fp16Ops_l377_47 ? _zz__zz_when_Fp16Ops_l377_54_6 : _zz__zz_when_Fp16Ops_l377_54_8)));
  assign when_Fp16Ops_l377_4 = (6'h1a < _zz_when_Fp16Ops_l377_54);
  assign _zz_when_Fp16Ops_l406_21 = _zz__zz_when_Fp16Ops_l406_21[4:0];
  always @(*) begin
    if(when_Fp16Ops_l377_4) begin
      _zz_accum_fp_4_3 = (_zz_when_Fp16Ops_l368_19 >>> _zz_when_Fp16Ops_l406_21);
    end else begin
      if(when_Fp16Ops_l383_4) begin
        _zz_accum_fp_4_3 = (_zz_when_Fp16Ops_l368_19 <<< _zz_when_Fp16Ops_l406_22);
      end else begin
        _zz_accum_fp_4_3 = _zz_when_Fp16Ops_l368_19;
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l377_4) begin
      _zz_accum_fp_4_4 = (|(_zz_when_Fp16Ops_l368_19 & _zz__zz_accum_fp_4_4[27 : 0]));
    end else begin
      if(when_Fp16Ops_l383_4) begin
        _zz_accum_fp_4_4 = 1'b0;
      end else begin
        _zz_accum_fp_4_4 = 1'b0;
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l377_4) begin
      _zz_when_Fp16Ops_l406_20 = ($signed(_zz__zz_when_Fp16Ops_l406_20) + $signed(_zz__zz_when_Fp16Ops_l406_20_2));
    end else begin
      if(when_Fp16Ops_l383_4) begin
        _zz_when_Fp16Ops_l406_20 = ($signed(_zz__zz_when_Fp16Ops_l406_20_4) - $signed(_zz__zz_when_Fp16Ops_l406_20_6));
      end else begin
        _zz_when_Fp16Ops_l406_20 = _zz__zz_when_Fp16Ops_l406_20_8;
      end
    end
  end

  assign _zz_when_Fp16Ops_l406_22 = _zz__zz_when_Fp16Ops_l406_22[4:0];
  assign when_Fp16Ops_l383_4 = (_zz_when_Fp16Ops_l377_54 < 6'h1a);
  assign _zz_accum_fp_4_5 = _zz_accum_fp_4_3[25 : 3];
  assign _zz_accum_fp_4_6 = (_zz__zz_accum_fp_4_6 + _zz__zz_accum_fp_4_6_1);
  assign _zz_when_Fp16Ops_l406_23 = _zz_accum_fp_4_6[23];
  assign _zz_when_Fp16Ops_l406_24 = ($signed(_zz_when_Fp16Ops_l406_20) + $signed(_zz__zz_when_Fp16Ops_l406_24));
  assign _zz_accum_fp_4_7 = (_zz_when_Fp16Ops_l406_23 ? 23'h0 : _zz_accum_fp_4_6[22 : 0]);
  assign when_Fp16Ops_l406_4 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l406_24));
  assign _zz_accum_fp_4_8 = _zz__zz_accum_fp_4_8[7:0];
  assign _zz_accum_fp_4_9 = ((8'h1a < _zz_accum_fp_4_8) ? 5'h1a : _zz__zz_accum_fp_4_9);
  assign _zz_accum_fp_4_10 = {{1'b1,_zz_accum_fp_4_7},2'b00};
  assign _zz_accum_fp_4_11 = (_zz_accum_fp_4_10 >>> _zz_accum_fp_4_9);
  assign _zz_accum_fp_4_12 = _zz_accum_fp_4_11[24 : 2];
  assign _zz_accum_fp_4_13 = (_zz__zz_accum_fp_4_13 + _zz__zz_accum_fp_4_13_1);
  assign _zz_accum_fp_4_14 = _zz_accum_fp_4_13[23];
  assign when_Fp16Ops_l409_4 = ($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l406_24));
  assign when_Fp16Ops_l412_4 = ($signed(10'h36b) <= $signed(_zz_when_Fp16Ops_l406_24));
  assign when_Fp16Ops_l314_4 = (when_Fp16Ops_l318_4 && when_Fp16Ops_l319_4);
  assign when_Fp16Ops_l320_4 = (when_Fp16Ops_l324_4 && when_Fp16Ops_l325_4);
  assign when_MacArrayV2_l264_5 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l230_75 = (activeBuf ? _zz__zz_when_Fp16Ops_l230_75 : _zz__zz_when_Fp16Ops_l230_75_1);
  assign _zz_when_Fp16Ops_l565_131 = _zz_when_Fp16Ops_l230_75[15];
  assign _zz_when_Fp16Ops_l230_76 = _zz_when_Fp16Ops_l230_75[14 : 10];
  assign _zz_when_Fp16Ops_l231_31 = _zz_when_Fp16Ops_l230_75[9 : 0];
  assign when_Fp16Ops_l230_31 = (_zz_when_Fp16Ops_l230_76 == 5'h0);
  assign when_Fp16Ops_l231_31 = (_zz_when_Fp16Ops_l231_31 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_31) begin
      if(when_Fp16Ops_l231_31) begin
        _zz_when_Fp16Ops_l565_130 = {_zz_when_Fp16Ops_l565_131,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_130 = {{_zz_when_Fp16Ops_l565_131,_zz__zz_when_Fp16Ops_l565_130},{_zz__zz_when_Fp16Ops_l565_130_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_31) begin
        _zz_when_Fp16Ops_l565_130 = {{{_zz_when_Fp16Ops_l565_131,8'hff},_zz_when_Fp16Ops_l231_31},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_130 = {{{_zz_when_Fp16Ops_l565_131,_zz__zz_when_Fp16Ops_l565_130_4},_zz_when_Fp16Ops_l231_31},13'h0};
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
      _zz_when_Fp16Ops_l565_132 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_49) begin
        _zz_when_Fp16Ops_l565_132 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_49) begin
          _zz_when_Fp16Ops_l565_132 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_49) begin
            _zz_when_Fp16Ops_l565_132 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_132 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_49 = _zz_when_Fp16Ops_l90_352[2];
  assign when_Fp16Ops_l94_49 = _zz_when_Fp16Ops_l90_352[1];
  assign when_Fp16Ops_l96_49 = _zz_when_Fp16Ops_l90_352[0];
  assign _zz_when_Fp16Ops_l565_133 = (_zz_when_Fp16Ops_l90_351 ? _zz__zz_when_Fp16Ops_l565_133 : _zz__zz_when_Fp16Ops_l565_133_2);
  assign _zz_when_Fp16Ops_l565_134 = (_zz__zz_when_Fp16Ops_l565_134 + 5'h01);
  assign when_Fp16Ops_l243_31 = (_zz_when_Fp16Ops_l230_76 == 5'h1f);
  assign _zz_when_Fp16Ops_l565_136 = act_fp16[15];
  assign _zz_when_Fp16Ops_l230_77 = act_fp16[14 : 10];
  assign _zz_when_Fp16Ops_l231_32 = act_fp16[9 : 0];
  assign when_Fp16Ops_l230_32 = (_zz_when_Fp16Ops_l230_77 == 5'h0);
  assign when_Fp16Ops_l231_32 = (_zz_when_Fp16Ops_l231_32 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_32) begin
      if(when_Fp16Ops_l231_32) begin
        _zz_when_Fp16Ops_l565_135 = {_zz_when_Fp16Ops_l565_136,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_135 = {{_zz_when_Fp16Ops_l565_136,_zz__zz_when_Fp16Ops_l565_135},{_zz__zz_when_Fp16Ops_l565_135_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_32) begin
        _zz_when_Fp16Ops_l565_135 = {{{_zz_when_Fp16Ops_l565_136,8'hff},_zz_when_Fp16Ops_l231_32},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_135 = {{{_zz_when_Fp16Ops_l565_136,_zz__zz_when_Fp16Ops_l565_135_4},_zz_when_Fp16Ops_l231_32},13'h0};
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
      _zz_when_Fp16Ops_l565_137 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_50) begin
        _zz_when_Fp16Ops_l565_137 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_50) begin
          _zz_when_Fp16Ops_l565_137 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_50) begin
            _zz_when_Fp16Ops_l565_137 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_137 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_50 = _zz_when_Fp16Ops_l90_359[2];
  assign when_Fp16Ops_l94_50 = _zz_when_Fp16Ops_l90_359[1];
  assign when_Fp16Ops_l96_50 = _zz_when_Fp16Ops_l90_359[0];
  assign _zz_when_Fp16Ops_l565_138 = (_zz_when_Fp16Ops_l90_358 ? _zz__zz_when_Fp16Ops_l565_138 : _zz__zz_when_Fp16Ops_l565_138_2);
  assign _zz_when_Fp16Ops_l565_139 = (_zz__zz_when_Fp16Ops_l565_139 + 5'h01);
  assign when_Fp16Ops_l243_32 = (_zz_when_Fp16Ops_l230_77 == 5'h1f);
  assign _zz_when_Fp16Ops_l515_40 = (_zz_when_Fp16Ops_l565_130[31] ^ _zz_when_Fp16Ops_l565_135[31]);
  assign when_Fp16Ops_l565_13 = (((_zz_when_Fp16Ops_l565_130[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_130[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l565_135[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_135[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l565_13) begin
      _zz_when_Fp16Ops_l515_39 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l567_13) begin
        _zz_when_Fp16Ops_l515_39 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l569_13) begin
          _zz_when_Fp16Ops_l515_39 = {{_zz_when_Fp16Ops_l515_40,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l571_13) begin
            _zz_when_Fp16Ops_l515_39 = {_zz_when_Fp16Ops_l515_40,31'h0};
          end else begin
            if(when_Fp16Ops_l603_13) begin
              _zz_when_Fp16Ops_l515_39 = {{_zz_when_Fp16Ops_l515_40,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l605_13) begin
                _zz_when_Fp16Ops_l515_39 = {_zz_when_Fp16Ops_l515_40,31'h0};
              end else begin
                _zz_when_Fp16Ops_l515_39 = {{_zz_when_Fp16Ops_l515_40,_zz__zz_when_Fp16Ops_l515_39},_zz_when_Fp16Ops_l515_41};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l587_13 = ({1'b1,_zz_when_Fp16Ops_l565_130[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l565_135[22 : 0]});
  assign when_Fp16Ops_l587_13 = _zz_when_Fp16Ops_l587_13[47];
  always @(*) begin
    if(when_Fp16Ops_l587_13) begin
      _zz_when_Fp16Ops_l600_39 = _zz_when_Fp16Ops_l587_13[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l600_39 = _zz_when_Fp16Ops_l587_13[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l587_13) begin
      _zz_when_Fp16Ops_l600_40 = _zz_when_Fp16Ops_l587_13[23];
    end else begin
      _zz_when_Fp16Ops_l600_40 = _zz_when_Fp16Ops_l587_13[22];
    end
  end

  assign _zz_when_Fp16Ops_l600_41 = (_zz__zz_when_Fp16Ops_l600_41 + _zz__zz_when_Fp16Ops_l600_41_1);
  assign when_Fp16Ops_l600_13 = _zz_when_Fp16Ops_l600_41[23];
  assign _zz_when_Fp16Ops_l603_13 = ($signed(_zz__zz_when_Fp16Ops_l603_13_1) + $signed(_zz__zz_when_Fp16Ops_l603_13_13));
  always @(*) begin
    if(when_Fp16Ops_l600_13) begin
      _zz_when_Fp16Ops_l515_41 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l515_41 = _zz_when_Fp16Ops_l600_41[22 : 0];
    end
  end

  assign when_Fp16Ops_l603_13 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l603_13));
  assign when_Fp16Ops_l605_13 = ($signed(_zz_when_Fp16Ops_l603_13) <= $signed(10'h0));
  assign when_Fp16Ops_l567_13 = ((((_zz_when_Fp16Ops_l565_130[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_130[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l565_135[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l565_130[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l565_135[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_135[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l569_13 = (((_zz_when_Fp16Ops_l565_130[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_130[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l565_135[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_135[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l571_13 = ((_zz_when_Fp16Ops_l565_130[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l565_135[30 : 0] == 31'h0));
  assign _zz_when_Fp16Ops_l230_79 = _zz_when_Fp16Ops_l515_39[31];
  assign _zz_when_Fp16Ops_l518_84 = {1'b1,_zz_when_Fp16Ops_l515_39[22 : 0]};
  assign _zz_when_Fp16Ops_l492_13 = ($signed(_zz__zz_when_Fp16Ops_l492_13) - $signed(10'h070));
  assign when_Fp16Ops_l492_13 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_13));
  assign when_Fp16Ops_l480_13 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_13)) && ($signed(_zz_when_Fp16Ops_l492_13) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_13 = (($signed(_zz_when_Fp16Ops_l492_13) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_13)));
  assign _zz_when_Fp16Ops_l518_85 = {8'h0,_zz_when_Fp16Ops_l518_84};
  assign _zz_when_Fp16Ops_l518_86 = (_zz__zz_when_Fp16Ops_l518_86 - 5'h02);
  assign _zz_when_Fp16Ops_l518_87 = (_zz_when_Fp16Ops_l518_85 >>> _zz_when_Fp16Ops_l518_86);
  always @(*) begin
    if(when_Fp16Ops_l480_13) begin
      _zz_when_Fp16Ops_l518_88 = _zz_when_Fp16Ops_l518_84[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_13) begin
        _zz_when_Fp16Ops_l518_88 = _zz_when_Fp16Ops_l518_87[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_13) begin
          _zz_when_Fp16Ops_l518_88 = 10'h0;
        end else begin
          _zz_when_Fp16Ops_l518_88 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_13) begin
      _zz_when_Fp16Ops_l518_89 = _zz_when_Fp16Ops_l518_84[12];
    end else begin
      if(when_Fp16Ops_l486_13) begin
        _zz_when_Fp16Ops_l518_89 = _zz_when_Fp16Ops_l518_87[1];
      end else begin
        if(when_Fp16Ops_l492_13) begin
          _zz_when_Fp16Ops_l518_89 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l518_89 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_13) begin
      _zz_when_Fp16Ops_l518_90 = _zz_when_Fp16Ops_l518_84[11];
    end else begin
      if(when_Fp16Ops_l486_13) begin
        _zz_when_Fp16Ops_l518_90 = _zz_when_Fp16Ops_l518_87[0];
      end else begin
        if(when_Fp16Ops_l492_13) begin
          _zz_when_Fp16Ops_l518_90 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l518_90 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_13) begin
      _zz_when_Fp16Ops_l518_91 = (|_zz_when_Fp16Ops_l518_84[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_13) begin
        _zz_when_Fp16Ops_l518_91 = (|(_zz_when_Fp16Ops_l518_85 & _zz__zz_when_Fp16Ops_l518_91[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_13) begin
          _zz_when_Fp16Ops_l518_91 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l518_91 = (|_zz_when_Fp16Ops_l518_84);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_13) begin
      _zz_when_Fp16Ops_l518_92 = _zz_when_Fp16Ops_l492_13;
    end else begin
      if(when_Fp16Ops_l486_13) begin
        _zz_when_Fp16Ops_l518_92 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_13) begin
          _zz_when_Fp16Ops_l518_92 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_92 = 10'h0;
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l518_93 = (_zz__zz_when_Fp16Ops_l518_93 + _zz__zz_when_Fp16Ops_l518_93_1);
  assign _zz_when_Fp16Ops_l518_94 = _zz_when_Fp16Ops_l518_93[10];
  assign _zz_when_Fp16Ops_l518_95 = ($signed(_zz_when_Fp16Ops_l518_92) + $signed(_zz__zz_when_Fp16Ops_l518_95));
  assign _zz_when_Fp16Ops_l230_80 = (_zz_when_Fp16Ops_l518_94 ? 10'h0 : _zz_when_Fp16Ops_l518_93[9 : 0]);
  assign when_Fp16Ops_l515_13 = ((_zz_when_Fp16Ops_l515_39[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_39[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_13) begin
      _zz_when_Fp16Ops_l230_78 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_13) begin
        _zz_when_Fp16Ops_l230_78 = {{_zz_when_Fp16Ops_l230_79,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_13) begin
          _zz_when_Fp16Ops_l230_78 = {_zz_when_Fp16Ops_l230_79,15'h0};
        end else begin
          if(when_Fp16Ops_l518_13) begin
            _zz_when_Fp16Ops_l230_78 = {{_zz_when_Fp16Ops_l230_79,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_13) begin
              _zz_when_Fp16Ops_l230_78 = {{_zz_when_Fp16Ops_l230_79,5'h0},_zz_when_Fp16Ops_l230_80};
            end else begin
              if(when_Fp16Ops_l520_13) begin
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

  assign when_Fp16Ops_l516_13 = ((_zz_when_Fp16Ops_l515_39[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_39[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_13 = (_zz_when_Fp16Ops_l515_39[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_13 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_95));
  assign when_Fp16Ops_l519_13 = ($signed(_zz_when_Fp16Ops_l518_95) == $signed(10'h0));
  assign when_Fp16Ops_l520_13 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_95));
  assign _zz_when_Fp16Ops_l325_26 = _zz_when_Fp16Ops_l230_78[15];
  assign _zz_when_Fp16Ops_l230_81 = _zz_when_Fp16Ops_l230_78[14 : 10];
  assign _zz_when_Fp16Ops_l231_33 = _zz_when_Fp16Ops_l230_78[9 : 0];
  assign when_Fp16Ops_l230_33 = (_zz_when_Fp16Ops_l230_81 == 5'h0);
  assign when_Fp16Ops_l231_33 = (_zz_when_Fp16Ops_l231_33 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_33) begin
      if(when_Fp16Ops_l231_33) begin
        _zz_when_Fp16Ops_l325_25 = {_zz_when_Fp16Ops_l325_26,31'h0};
      end else begin
        _zz_when_Fp16Ops_l325_25 = {{_zz_when_Fp16Ops_l325_26,_zz__zz_when_Fp16Ops_l325_25},{_zz__zz_when_Fp16Ops_l325_25_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_33) begin
        _zz_when_Fp16Ops_l325_25 = {{{_zz_when_Fp16Ops_l325_26,8'hff},_zz_when_Fp16Ops_l231_33},13'h0};
      end else begin
        _zz_when_Fp16Ops_l325_25 = {{{_zz_when_Fp16Ops_l325_26,_zz__zz_when_Fp16Ops_l325_25_4},_zz_when_Fp16Ops_l231_33},13'h0};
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
      _zz_when_Fp16Ops_l325_27 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_51) begin
        _zz_when_Fp16Ops_l325_27 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_51) begin
          _zz_when_Fp16Ops_l325_27 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_51) begin
            _zz_when_Fp16Ops_l325_27 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l325_27 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_51 = _zz_when_Fp16Ops_l90_366[2];
  assign when_Fp16Ops_l94_51 = _zz_when_Fp16Ops_l90_366[1];
  assign when_Fp16Ops_l96_51 = _zz_when_Fp16Ops_l90_366[0];
  assign _zz_when_Fp16Ops_l325_28 = (_zz_when_Fp16Ops_l90_365 ? _zz__zz_when_Fp16Ops_l325_28 : _zz__zz_when_Fp16Ops_l325_28_2);
  assign _zz_when_Fp16Ops_l325_29 = (_zz__zz_when_Fp16Ops_l325_29 + 5'h01);
  assign when_Fp16Ops_l243_33 = (_zz_when_Fp16Ops_l230_81 == 5'h1f);
  assign _zz_when_Fp16Ops_l315_10 = accum_fp_5[31];
  assign _zz_when_Fp16Ops_l315_11 = _zz_when_Fp16Ops_l325_25[31];
  assign _zz_when_Fp16Ops_l350_40 = accum_fp_5[30 : 23];
  assign _zz_when_Fp16Ops_l350_41 = _zz_when_Fp16Ops_l325_25[30 : 23];
  assign when_Fp16Ops_l324_5 = (accum_fp_5[30 : 0] == 31'h0);
  assign when_Fp16Ops_l325_5 = (_zz_when_Fp16Ops_l325_25[30 : 0] == 31'h0);
  assign when_Fp16Ops_l318_5 = ((accum_fp_5[30 : 23] == 8'hff) && (accum_fp_5[22 : 0] == 23'h0));
  assign when_Fp16Ops_l319_5 = ((_zz_when_Fp16Ops_l325_25[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l325_25[22 : 0] == 23'h0));
  assign when_Fp16Ops_l313_5 = (((accum_fp_5[30 : 23] == 8'hff) && (accum_fp_5[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l325_25[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l325_25[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l313_5) begin
      _zz_accum_fp_5 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l314_5) begin
        if(when_Fp16Ops_l315_5) begin
          _zz_accum_fp_5 = 32'h7fc00000;
        end else begin
          _zz_accum_fp_5 = accum_fp_5;
        end
      end else begin
        if(when_Fp16Ops_l318_5) begin
          _zz_accum_fp_5 = accum_fp_5;
        end else begin
          if(when_Fp16Ops_l319_5) begin
            _zz_accum_fp_5 = _zz_when_Fp16Ops_l325_25;
          end else begin
            if(when_Fp16Ops_l320_5) begin
              _zz_accum_fp_5 = {(_zz_when_Fp16Ops_l315_10 && _zz_when_Fp16Ops_l315_11),31'h0};
            end else begin
              if(when_Fp16Ops_l324_5) begin
                _zz_accum_fp_5 = _zz_when_Fp16Ops_l325_25;
              end else begin
                if(when_Fp16Ops_l325_5) begin
                  _zz_accum_fp_5 = accum_fp_5;
                end else begin
                  if(when_Fp16Ops_l368_5) begin
                    _zz_accum_fp_5 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l406_5) begin
                      _zz_accum_fp_5 = {{_zz_when_Fp16Ops_l364_23,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l409_5) begin
                        _zz_accum_fp_5 = {{_zz_when_Fp16Ops_l364_23,_zz__zz_accum_fp_5},_zz_accum_fp_5_7};
                      end else begin
                        if(when_Fp16Ops_l412_5) begin
                          _zz_accum_fp_5 = {{_zz_when_Fp16Ops_l364_23,(_zz_accum_fp_5_14 ? 8'h01 : 8'h0)},(_zz_accum_fp_5_14 ? 23'h0 : _zz_accum_fp_5_13[22 : 0])};
                        end else begin
                          _zz_accum_fp_5 = {_zz_when_Fp16Ops_l364_23,31'h0};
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

  assign when_Fp16Ops_l315_5 = (_zz_when_Fp16Ops_l315_10 != _zz_when_Fp16Ops_l315_11);
  assign _zz_when_Fp16Ops_l350_42 = (_zz_when_Fp16Ops_l350_40 == 8'h0);
  assign _zz_when_Fp16Ops_l350_43 = (_zz_when_Fp16Ops_l350_41 == 8'h0);
  assign _zz_when_Fp16Ops_l350_44 = (_zz_when_Fp16Ops_l350_42 ? 8'h01 : _zz_when_Fp16Ops_l350_40);
  assign _zz_when_Fp16Ops_l350_45 = (_zz_when_Fp16Ops_l350_43 ? 8'h01 : _zz_when_Fp16Ops_l350_41);
  assign _zz_when_Fp16Ops_l364_20 = {(_zz_when_Fp16Ops_l350_42 ? 1'b0 : 1'b1),accum_fp_5[22 : 0]};
  assign _zz_when_Fp16Ops_l364_21 = {(_zz_when_Fp16Ops_l350_43 ? 1'b0 : 1'b1),_zz_when_Fp16Ops_l325_25[22 : 0]};
  assign _zz_when_Fp16Ops_l364_22 = ((_zz_when_Fp16Ops_l350_44 < _zz_when_Fp16Ops_l350_45) || ((_zz_when_Fp16Ops_l350_45 == _zz_when_Fp16Ops_l350_44) && (_zz_when_Fp16Ops_l364_20 < _zz_when_Fp16Ops_l364_21)));
  assign _zz_when_Fp16Ops_l364_23 = (_zz_when_Fp16Ops_l364_22 ? _zz_when_Fp16Ops_l315_11 : _zz_when_Fp16Ops_l315_10);
  assign _zz_when_Fp16Ops_l350_46 = (_zz_when_Fp16Ops_l364_22 ? _zz_when_Fp16Ops_l350_45 : _zz_when_Fp16Ops_l350_44);
  assign _zz_when_Fp16Ops_l350_47 = (_zz_when_Fp16Ops_l350_46 - (_zz_when_Fp16Ops_l364_22 ? _zz_when_Fp16Ops_l350_44 : _zz_when_Fp16Ops_l350_45));
  assign _zz_when_Fp16Ops_l368_20 = {(_zz_when_Fp16Ops_l364_22 ? _zz_when_Fp16Ops_l364_21 : _zz_when_Fp16Ops_l364_20),3'b000};
  assign _zz_accum_fp_5_1 = {(_zz_when_Fp16Ops_l364_22 ? _zz_when_Fp16Ops_l364_20 : _zz_when_Fp16Ops_l364_21),3'b000};
  assign when_Fp16Ops_l350_5 = (8'h1b <= _zz_when_Fp16Ops_l350_47);
  always @(*) begin
    if(when_Fp16Ops_l350_5) begin
      _zz_when_Fp16Ops_l368_21 = 27'h0;
    end else begin
      _zz_when_Fp16Ops_l368_21 = (_zz_accum_fp_5_1 >>> _zz__zz_when_Fp16Ops_l368_21);
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l350_5) begin
      _zz_accum_fp_5_2 = (|_zz_accum_fp_5_1);
    end else begin
      _zz_accum_fp_5_2 = (|(_zz_accum_fp_5_1 & _zz__zz_accum_fp_5_2[26 : 0]));
    end
  end

  assign _zz_when_Fp16Ops_l368_22 = (_zz_when_Fp16Ops_l368_21 | _zz__zz_when_Fp16Ops_l368_22);
  assign when_Fp16Ops_l364_5 = (_zz_when_Fp16Ops_l364_23 != (_zz_when_Fp16Ops_l364_22 ? _zz_when_Fp16Ops_l315_10 : _zz_when_Fp16Ops_l315_11));
  always @(*) begin
    if(when_Fp16Ops_l364_5) begin
      _zz_when_Fp16Ops_l368_23 = (_zz__zz_when_Fp16Ops_l368_23 - _zz__zz_when_Fp16Ops_l368_23_1);
    end else begin
      _zz_when_Fp16Ops_l368_23 = (_zz__zz_when_Fp16Ops_l368_23_2 + _zz__zz_when_Fp16Ops_l368_23_3);
    end
  end

  assign when_Fp16Ops_l368_5 = (_zz_when_Fp16Ops_l368_23 == 28'h0);
  assign _zz_when_Fp16Ops_l377_55 = {20'd0, _zz_when_Fp16Ops_l368_23};
  assign _zz_when_Fp16Ops_l377_56 = _zz_when_Fp16Ops_l377_55[47 : 16];
  assign _zz_when_Fp16Ops_l377_57 = _zz_when_Fp16Ops_l377_56[31 : 16];
  assign _zz_when_Fp16Ops_l377_58 = (_zz_when_Fp16Ops_l377_57 == 16'h0);
  assign _zz_when_Fp16Ops_l90_367 = (_zz_when_Fp16Ops_l377_58 ? _zz_when_Fp16Ops_l377_56[15 : 0] : _zz_when_Fp16Ops_l377_57);
  assign _zz_when_Fp16Ops_l90_368 = _zz_when_Fp16Ops_l90_367[15 : 8];
  assign _zz_when_Fp16Ops_l90_369 = (_zz_when_Fp16Ops_l90_368 == 8'h0);
  assign _zz_when_Fp16Ops_l90_370 = (_zz_when_Fp16Ops_l90_369 ? _zz_when_Fp16Ops_l90_367[7 : 0] : _zz_when_Fp16Ops_l90_368);
  assign _zz_when_Fp16Ops_l90_371 = _zz_when_Fp16Ops_l90_370[7 : 4];
  assign _zz_when_Fp16Ops_l90_372 = (_zz_when_Fp16Ops_l90_371 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_373 = (_zz_when_Fp16Ops_l90_372 ? _zz_when_Fp16Ops_l90_370[3 : 0] : _zz_when_Fp16Ops_l90_371);
  assign when_Fp16Ops_l90_52 = _zz_when_Fp16Ops_l90_373[3];
  always @(*) begin
    if(when_Fp16Ops_l90_52) begin
      _zz_when_Fp16Ops_l377_59 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_52) begin
        _zz_when_Fp16Ops_l377_59 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_52) begin
          _zz_when_Fp16Ops_l377_59 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_52) begin
            _zz_when_Fp16Ops_l377_59 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l377_59 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_52 = _zz_when_Fp16Ops_l90_373[2];
  assign when_Fp16Ops_l94_52 = _zz_when_Fp16Ops_l90_373[1];
  assign when_Fp16Ops_l96_52 = _zz_when_Fp16Ops_l90_373[0];
  assign _zz_when_Fp16Ops_l377_60 = (_zz_when_Fp16Ops_l90_372 ? _zz__zz_when_Fp16Ops_l377_60 : _zz__zz_when_Fp16Ops_l377_60_2);
  assign _zz_when_Fp16Ops_l377_61 = (_zz_when_Fp16Ops_l90_369 ? _zz__zz_when_Fp16Ops_l377_61 : _zz__zz_when_Fp16Ops_l377_61_2);
  assign _zz_when_Fp16Ops_l90_374 = _zz_when_Fp16Ops_l377_55[15 : 0];
  assign _zz_when_Fp16Ops_l90_375 = _zz_when_Fp16Ops_l90_374[15 : 8];
  assign _zz_when_Fp16Ops_l377_62 = (_zz_when_Fp16Ops_l90_375 == 8'h0);
  assign _zz_when_Fp16Ops_l90_376 = (_zz_when_Fp16Ops_l377_62 ? _zz_when_Fp16Ops_l90_374[7 : 0] : _zz_when_Fp16Ops_l90_375);
  assign _zz_when_Fp16Ops_l90_377 = _zz_when_Fp16Ops_l90_376[7 : 4];
  assign _zz_when_Fp16Ops_l90_378 = (_zz_when_Fp16Ops_l90_377 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_379 = (_zz_when_Fp16Ops_l90_378 ? _zz_when_Fp16Ops_l90_376[3 : 0] : _zz_when_Fp16Ops_l90_377);
  assign when_Fp16Ops_l90_53 = _zz_when_Fp16Ops_l90_379[3];
  always @(*) begin
    if(when_Fp16Ops_l90_53) begin
      _zz_when_Fp16Ops_l377_63 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_53) begin
        _zz_when_Fp16Ops_l377_63 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_53) begin
          _zz_when_Fp16Ops_l377_63 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_53) begin
            _zz_when_Fp16Ops_l377_63 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l377_63 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_53 = _zz_when_Fp16Ops_l90_379[2];
  assign when_Fp16Ops_l94_53 = _zz_when_Fp16Ops_l90_379[1];
  assign when_Fp16Ops_l96_53 = _zz_when_Fp16Ops_l90_379[0];
  assign _zz_when_Fp16Ops_l377_64 = (_zz_when_Fp16Ops_l90_378 ? _zz__zz_when_Fp16Ops_l377_64 : _zz__zz_when_Fp16Ops_l377_64_2);
  assign _zz_when_Fp16Ops_l377_65 = (6'h2f - ((_zz_when_Fp16Ops_l377_56 == 32'h0) ? _zz__zz_when_Fp16Ops_l377_65 : (_zz_when_Fp16Ops_l377_58 ? _zz__zz_when_Fp16Ops_l377_65_6 : _zz__zz_when_Fp16Ops_l377_65_8)));
  assign when_Fp16Ops_l377_5 = (6'h1a < _zz_when_Fp16Ops_l377_65);
  assign _zz_when_Fp16Ops_l406_26 = _zz__zz_when_Fp16Ops_l406_26[4:0];
  always @(*) begin
    if(when_Fp16Ops_l377_5) begin
      _zz_accum_fp_5_3 = (_zz_when_Fp16Ops_l368_23 >>> _zz_when_Fp16Ops_l406_26);
    end else begin
      if(when_Fp16Ops_l383_5) begin
        _zz_accum_fp_5_3 = (_zz_when_Fp16Ops_l368_23 <<< _zz_when_Fp16Ops_l406_27);
      end else begin
        _zz_accum_fp_5_3 = _zz_when_Fp16Ops_l368_23;
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l377_5) begin
      _zz_accum_fp_5_4 = (|(_zz_when_Fp16Ops_l368_23 & _zz__zz_accum_fp_5_4[27 : 0]));
    end else begin
      if(when_Fp16Ops_l383_5) begin
        _zz_accum_fp_5_4 = 1'b0;
      end else begin
        _zz_accum_fp_5_4 = 1'b0;
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l377_5) begin
      _zz_when_Fp16Ops_l406_25 = ($signed(_zz__zz_when_Fp16Ops_l406_25) + $signed(_zz__zz_when_Fp16Ops_l406_25_2));
    end else begin
      if(when_Fp16Ops_l383_5) begin
        _zz_when_Fp16Ops_l406_25 = ($signed(_zz__zz_when_Fp16Ops_l406_25_4) - $signed(_zz__zz_when_Fp16Ops_l406_25_6));
      end else begin
        _zz_when_Fp16Ops_l406_25 = _zz__zz_when_Fp16Ops_l406_25_8;
      end
    end
  end

  assign _zz_when_Fp16Ops_l406_27 = _zz__zz_when_Fp16Ops_l406_27[4:0];
  assign when_Fp16Ops_l383_5 = (_zz_when_Fp16Ops_l377_65 < 6'h1a);
  assign _zz_accum_fp_5_5 = _zz_accum_fp_5_3[25 : 3];
  assign _zz_accum_fp_5_6 = (_zz__zz_accum_fp_5_6 + _zz__zz_accum_fp_5_6_1);
  assign _zz_when_Fp16Ops_l406_28 = _zz_accum_fp_5_6[23];
  assign _zz_when_Fp16Ops_l406_29 = ($signed(_zz_when_Fp16Ops_l406_25) + $signed(_zz__zz_when_Fp16Ops_l406_29));
  assign _zz_accum_fp_5_7 = (_zz_when_Fp16Ops_l406_28 ? 23'h0 : _zz_accum_fp_5_6[22 : 0]);
  assign when_Fp16Ops_l406_5 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l406_29));
  assign _zz_accum_fp_5_8 = _zz__zz_accum_fp_5_8[7:0];
  assign _zz_accum_fp_5_9 = ((8'h1a < _zz_accum_fp_5_8) ? 5'h1a : _zz__zz_accum_fp_5_9);
  assign _zz_accum_fp_5_10 = {{1'b1,_zz_accum_fp_5_7},2'b00};
  assign _zz_accum_fp_5_11 = (_zz_accum_fp_5_10 >>> _zz_accum_fp_5_9);
  assign _zz_accum_fp_5_12 = _zz_accum_fp_5_11[24 : 2];
  assign _zz_accum_fp_5_13 = (_zz__zz_accum_fp_5_13 + _zz__zz_accum_fp_5_13_1);
  assign _zz_accum_fp_5_14 = _zz_accum_fp_5_13[23];
  assign when_Fp16Ops_l409_5 = ($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l406_29));
  assign when_Fp16Ops_l412_5 = ($signed(10'h36b) <= $signed(_zz_when_Fp16Ops_l406_29));
  assign when_Fp16Ops_l314_5 = (when_Fp16Ops_l318_5 && when_Fp16Ops_l319_5);
  assign when_Fp16Ops_l320_5 = (when_Fp16Ops_l324_5 && when_Fp16Ops_l325_5);
  assign when_MacArrayV2_l264_6 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l230_82 = (activeBuf ? _zz__zz_when_Fp16Ops_l230_82 : _zz__zz_when_Fp16Ops_l230_82_1);
  assign _zz_when_Fp16Ops_l565_141 = _zz_when_Fp16Ops_l230_82[15];
  assign _zz_when_Fp16Ops_l230_83 = _zz_when_Fp16Ops_l230_82[14 : 10];
  assign _zz_when_Fp16Ops_l231_34 = _zz_when_Fp16Ops_l230_82[9 : 0];
  assign when_Fp16Ops_l230_34 = (_zz_when_Fp16Ops_l230_83 == 5'h0);
  assign when_Fp16Ops_l231_34 = (_zz_when_Fp16Ops_l231_34 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_34) begin
      if(when_Fp16Ops_l231_34) begin
        _zz_when_Fp16Ops_l565_140 = {_zz_when_Fp16Ops_l565_141,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_140 = {{_zz_when_Fp16Ops_l565_141,_zz__zz_when_Fp16Ops_l565_140},{_zz__zz_when_Fp16Ops_l565_140_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_34) begin
        _zz_when_Fp16Ops_l565_140 = {{{_zz_when_Fp16Ops_l565_141,8'hff},_zz_when_Fp16Ops_l231_34},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_140 = {{{_zz_when_Fp16Ops_l565_141,_zz__zz_when_Fp16Ops_l565_140_4},_zz_when_Fp16Ops_l231_34},13'h0};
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
      _zz_when_Fp16Ops_l565_142 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_54) begin
        _zz_when_Fp16Ops_l565_142 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_54) begin
          _zz_when_Fp16Ops_l565_142 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_54) begin
            _zz_when_Fp16Ops_l565_142 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_142 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_54 = _zz_when_Fp16Ops_l90_386[2];
  assign when_Fp16Ops_l94_54 = _zz_when_Fp16Ops_l90_386[1];
  assign when_Fp16Ops_l96_54 = _zz_when_Fp16Ops_l90_386[0];
  assign _zz_when_Fp16Ops_l565_143 = (_zz_when_Fp16Ops_l90_385 ? _zz__zz_when_Fp16Ops_l565_143 : _zz__zz_when_Fp16Ops_l565_143_2);
  assign _zz_when_Fp16Ops_l565_144 = (_zz__zz_when_Fp16Ops_l565_144 + 5'h01);
  assign when_Fp16Ops_l243_34 = (_zz_when_Fp16Ops_l230_83 == 5'h1f);
  assign _zz_when_Fp16Ops_l565_146 = act_fp16[15];
  assign _zz_when_Fp16Ops_l230_84 = act_fp16[14 : 10];
  assign _zz_when_Fp16Ops_l231_35 = act_fp16[9 : 0];
  assign when_Fp16Ops_l230_35 = (_zz_when_Fp16Ops_l230_84 == 5'h0);
  assign when_Fp16Ops_l231_35 = (_zz_when_Fp16Ops_l231_35 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_35) begin
      if(when_Fp16Ops_l231_35) begin
        _zz_when_Fp16Ops_l565_145 = {_zz_when_Fp16Ops_l565_146,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_145 = {{_zz_when_Fp16Ops_l565_146,_zz__zz_when_Fp16Ops_l565_145},{_zz__zz_when_Fp16Ops_l565_145_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_35) begin
        _zz_when_Fp16Ops_l565_145 = {{{_zz_when_Fp16Ops_l565_146,8'hff},_zz_when_Fp16Ops_l231_35},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_145 = {{{_zz_when_Fp16Ops_l565_146,_zz__zz_when_Fp16Ops_l565_145_4},_zz_when_Fp16Ops_l231_35},13'h0};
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
      _zz_when_Fp16Ops_l565_147 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_55) begin
        _zz_when_Fp16Ops_l565_147 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_55) begin
          _zz_when_Fp16Ops_l565_147 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_55) begin
            _zz_when_Fp16Ops_l565_147 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_147 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_55 = _zz_when_Fp16Ops_l90_393[2];
  assign when_Fp16Ops_l94_55 = _zz_when_Fp16Ops_l90_393[1];
  assign when_Fp16Ops_l96_55 = _zz_when_Fp16Ops_l90_393[0];
  assign _zz_when_Fp16Ops_l565_148 = (_zz_when_Fp16Ops_l90_392 ? _zz__zz_when_Fp16Ops_l565_148 : _zz__zz_when_Fp16Ops_l565_148_2);
  assign _zz_when_Fp16Ops_l565_149 = (_zz__zz_when_Fp16Ops_l565_149 + 5'h01);
  assign when_Fp16Ops_l243_35 = (_zz_when_Fp16Ops_l230_84 == 5'h1f);
  assign _zz_when_Fp16Ops_l515_43 = (_zz_when_Fp16Ops_l565_140[31] ^ _zz_when_Fp16Ops_l565_145[31]);
  assign when_Fp16Ops_l565_14 = (((_zz_when_Fp16Ops_l565_140[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_140[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l565_145[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_145[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l565_14) begin
      _zz_when_Fp16Ops_l515_42 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l567_14) begin
        _zz_when_Fp16Ops_l515_42 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l569_14) begin
          _zz_when_Fp16Ops_l515_42 = {{_zz_when_Fp16Ops_l515_43,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l571_14) begin
            _zz_when_Fp16Ops_l515_42 = {_zz_when_Fp16Ops_l515_43,31'h0};
          end else begin
            if(when_Fp16Ops_l603_14) begin
              _zz_when_Fp16Ops_l515_42 = {{_zz_when_Fp16Ops_l515_43,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l605_14) begin
                _zz_when_Fp16Ops_l515_42 = {_zz_when_Fp16Ops_l515_43,31'h0};
              end else begin
                _zz_when_Fp16Ops_l515_42 = {{_zz_when_Fp16Ops_l515_43,_zz__zz_when_Fp16Ops_l515_42},_zz_when_Fp16Ops_l515_44};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l587_14 = ({1'b1,_zz_when_Fp16Ops_l565_140[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l565_145[22 : 0]});
  assign when_Fp16Ops_l587_14 = _zz_when_Fp16Ops_l587_14[47];
  always @(*) begin
    if(when_Fp16Ops_l587_14) begin
      _zz_when_Fp16Ops_l600_42 = _zz_when_Fp16Ops_l587_14[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l600_42 = _zz_when_Fp16Ops_l587_14[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l587_14) begin
      _zz_when_Fp16Ops_l600_43 = _zz_when_Fp16Ops_l587_14[23];
    end else begin
      _zz_when_Fp16Ops_l600_43 = _zz_when_Fp16Ops_l587_14[22];
    end
  end

  assign _zz_when_Fp16Ops_l600_44 = (_zz__zz_when_Fp16Ops_l600_44 + _zz__zz_when_Fp16Ops_l600_44_1);
  assign when_Fp16Ops_l600_14 = _zz_when_Fp16Ops_l600_44[23];
  assign _zz_when_Fp16Ops_l603_14 = ($signed(_zz__zz_when_Fp16Ops_l603_14_1) + $signed(_zz__zz_when_Fp16Ops_l603_14_13));
  always @(*) begin
    if(when_Fp16Ops_l600_14) begin
      _zz_when_Fp16Ops_l515_44 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l515_44 = _zz_when_Fp16Ops_l600_44[22 : 0];
    end
  end

  assign when_Fp16Ops_l603_14 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l603_14));
  assign when_Fp16Ops_l605_14 = ($signed(_zz_when_Fp16Ops_l603_14) <= $signed(10'h0));
  assign when_Fp16Ops_l567_14 = ((((_zz_when_Fp16Ops_l565_140[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_140[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l565_145[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l565_140[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l565_145[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_145[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l569_14 = (((_zz_when_Fp16Ops_l565_140[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_140[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l565_145[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_145[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l571_14 = ((_zz_when_Fp16Ops_l565_140[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l565_145[30 : 0] == 31'h0));
  assign _zz_when_Fp16Ops_l230_86 = _zz_when_Fp16Ops_l515_42[31];
  assign _zz_when_Fp16Ops_l518_96 = {1'b1,_zz_when_Fp16Ops_l515_42[22 : 0]};
  assign _zz_when_Fp16Ops_l492_14 = ($signed(_zz__zz_when_Fp16Ops_l492_14) - $signed(10'h070));
  assign when_Fp16Ops_l492_14 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_14));
  assign when_Fp16Ops_l480_14 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_14)) && ($signed(_zz_when_Fp16Ops_l492_14) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_14 = (($signed(_zz_when_Fp16Ops_l492_14) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_14)));
  assign _zz_when_Fp16Ops_l518_97 = {8'h0,_zz_when_Fp16Ops_l518_96};
  assign _zz_when_Fp16Ops_l518_98 = (_zz__zz_when_Fp16Ops_l518_98 - 5'h02);
  assign _zz_when_Fp16Ops_l518_99 = (_zz_when_Fp16Ops_l518_97 >>> _zz_when_Fp16Ops_l518_98);
  always @(*) begin
    if(when_Fp16Ops_l480_14) begin
      _zz_when_Fp16Ops_l518_100 = _zz_when_Fp16Ops_l518_96[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_14) begin
        _zz_when_Fp16Ops_l518_100 = _zz_when_Fp16Ops_l518_99[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_14) begin
          _zz_when_Fp16Ops_l518_100 = 10'h0;
        end else begin
          _zz_when_Fp16Ops_l518_100 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_14) begin
      _zz_when_Fp16Ops_l518_101 = _zz_when_Fp16Ops_l518_96[12];
    end else begin
      if(when_Fp16Ops_l486_14) begin
        _zz_when_Fp16Ops_l518_101 = _zz_when_Fp16Ops_l518_99[1];
      end else begin
        if(when_Fp16Ops_l492_14) begin
          _zz_when_Fp16Ops_l518_101 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l518_101 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_14) begin
      _zz_when_Fp16Ops_l518_102 = _zz_when_Fp16Ops_l518_96[11];
    end else begin
      if(when_Fp16Ops_l486_14) begin
        _zz_when_Fp16Ops_l518_102 = _zz_when_Fp16Ops_l518_99[0];
      end else begin
        if(when_Fp16Ops_l492_14) begin
          _zz_when_Fp16Ops_l518_102 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l518_102 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_14) begin
      _zz_when_Fp16Ops_l518_103 = (|_zz_when_Fp16Ops_l518_96[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_14) begin
        _zz_when_Fp16Ops_l518_103 = (|(_zz_when_Fp16Ops_l518_97 & _zz__zz_when_Fp16Ops_l518_103[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_14) begin
          _zz_when_Fp16Ops_l518_103 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l518_103 = (|_zz_when_Fp16Ops_l518_96);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_14) begin
      _zz_when_Fp16Ops_l518_104 = _zz_when_Fp16Ops_l492_14;
    end else begin
      if(when_Fp16Ops_l486_14) begin
        _zz_when_Fp16Ops_l518_104 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_14) begin
          _zz_when_Fp16Ops_l518_104 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_104 = 10'h0;
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l518_105 = (_zz__zz_when_Fp16Ops_l518_105 + _zz__zz_when_Fp16Ops_l518_105_1);
  assign _zz_when_Fp16Ops_l518_106 = _zz_when_Fp16Ops_l518_105[10];
  assign _zz_when_Fp16Ops_l518_107 = ($signed(_zz_when_Fp16Ops_l518_104) + $signed(_zz__zz_when_Fp16Ops_l518_107));
  assign _zz_when_Fp16Ops_l230_87 = (_zz_when_Fp16Ops_l518_106 ? 10'h0 : _zz_when_Fp16Ops_l518_105[9 : 0]);
  assign when_Fp16Ops_l515_14 = ((_zz_when_Fp16Ops_l515_42[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_42[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_14) begin
      _zz_when_Fp16Ops_l230_85 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_14) begin
        _zz_when_Fp16Ops_l230_85 = {{_zz_when_Fp16Ops_l230_86,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_14) begin
          _zz_when_Fp16Ops_l230_85 = {_zz_when_Fp16Ops_l230_86,15'h0};
        end else begin
          if(when_Fp16Ops_l518_14) begin
            _zz_when_Fp16Ops_l230_85 = {{_zz_when_Fp16Ops_l230_86,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_14) begin
              _zz_when_Fp16Ops_l230_85 = {{_zz_when_Fp16Ops_l230_86,5'h0},_zz_when_Fp16Ops_l230_87};
            end else begin
              if(when_Fp16Ops_l520_14) begin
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

  assign when_Fp16Ops_l516_14 = ((_zz_when_Fp16Ops_l515_42[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_42[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_14 = (_zz_when_Fp16Ops_l515_42[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_14 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_107));
  assign when_Fp16Ops_l519_14 = ($signed(_zz_when_Fp16Ops_l518_107) == $signed(10'h0));
  assign when_Fp16Ops_l520_14 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_107));
  assign _zz_when_Fp16Ops_l325_31 = _zz_when_Fp16Ops_l230_85[15];
  assign _zz_when_Fp16Ops_l230_88 = _zz_when_Fp16Ops_l230_85[14 : 10];
  assign _zz_when_Fp16Ops_l231_36 = _zz_when_Fp16Ops_l230_85[9 : 0];
  assign when_Fp16Ops_l230_36 = (_zz_when_Fp16Ops_l230_88 == 5'h0);
  assign when_Fp16Ops_l231_36 = (_zz_when_Fp16Ops_l231_36 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_36) begin
      if(when_Fp16Ops_l231_36) begin
        _zz_when_Fp16Ops_l325_30 = {_zz_when_Fp16Ops_l325_31,31'h0};
      end else begin
        _zz_when_Fp16Ops_l325_30 = {{_zz_when_Fp16Ops_l325_31,_zz__zz_when_Fp16Ops_l325_30},{_zz__zz_when_Fp16Ops_l325_30_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_36) begin
        _zz_when_Fp16Ops_l325_30 = {{{_zz_when_Fp16Ops_l325_31,8'hff},_zz_when_Fp16Ops_l231_36},13'h0};
      end else begin
        _zz_when_Fp16Ops_l325_30 = {{{_zz_when_Fp16Ops_l325_31,_zz__zz_when_Fp16Ops_l325_30_4},_zz_when_Fp16Ops_l231_36},13'h0};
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
      _zz_when_Fp16Ops_l325_32 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_56) begin
        _zz_when_Fp16Ops_l325_32 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_56) begin
          _zz_when_Fp16Ops_l325_32 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_56) begin
            _zz_when_Fp16Ops_l325_32 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l325_32 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_56 = _zz_when_Fp16Ops_l90_400[2];
  assign when_Fp16Ops_l94_56 = _zz_when_Fp16Ops_l90_400[1];
  assign when_Fp16Ops_l96_56 = _zz_when_Fp16Ops_l90_400[0];
  assign _zz_when_Fp16Ops_l325_33 = (_zz_when_Fp16Ops_l90_399 ? _zz__zz_when_Fp16Ops_l325_33 : _zz__zz_when_Fp16Ops_l325_33_2);
  assign _zz_when_Fp16Ops_l325_34 = (_zz__zz_when_Fp16Ops_l325_34 + 5'h01);
  assign when_Fp16Ops_l243_36 = (_zz_when_Fp16Ops_l230_88 == 5'h1f);
  assign _zz_when_Fp16Ops_l315_12 = accum_fp_6[31];
  assign _zz_when_Fp16Ops_l315_13 = _zz_when_Fp16Ops_l325_30[31];
  assign _zz_when_Fp16Ops_l350_48 = accum_fp_6[30 : 23];
  assign _zz_when_Fp16Ops_l350_49 = _zz_when_Fp16Ops_l325_30[30 : 23];
  assign when_Fp16Ops_l324_6 = (accum_fp_6[30 : 0] == 31'h0);
  assign when_Fp16Ops_l325_6 = (_zz_when_Fp16Ops_l325_30[30 : 0] == 31'h0);
  assign when_Fp16Ops_l318_6 = ((accum_fp_6[30 : 23] == 8'hff) && (accum_fp_6[22 : 0] == 23'h0));
  assign when_Fp16Ops_l319_6 = ((_zz_when_Fp16Ops_l325_30[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l325_30[22 : 0] == 23'h0));
  assign when_Fp16Ops_l313_6 = (((accum_fp_6[30 : 23] == 8'hff) && (accum_fp_6[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l325_30[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l325_30[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l313_6) begin
      _zz_accum_fp_6 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l314_6) begin
        if(when_Fp16Ops_l315_6) begin
          _zz_accum_fp_6 = 32'h7fc00000;
        end else begin
          _zz_accum_fp_6 = accum_fp_6;
        end
      end else begin
        if(when_Fp16Ops_l318_6) begin
          _zz_accum_fp_6 = accum_fp_6;
        end else begin
          if(when_Fp16Ops_l319_6) begin
            _zz_accum_fp_6 = _zz_when_Fp16Ops_l325_30;
          end else begin
            if(when_Fp16Ops_l320_6) begin
              _zz_accum_fp_6 = {(_zz_when_Fp16Ops_l315_12 && _zz_when_Fp16Ops_l315_13),31'h0};
            end else begin
              if(when_Fp16Ops_l324_6) begin
                _zz_accum_fp_6 = _zz_when_Fp16Ops_l325_30;
              end else begin
                if(when_Fp16Ops_l325_6) begin
                  _zz_accum_fp_6 = accum_fp_6;
                end else begin
                  if(when_Fp16Ops_l368_6) begin
                    _zz_accum_fp_6 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l406_6) begin
                      _zz_accum_fp_6 = {{_zz_when_Fp16Ops_l364_27,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l409_6) begin
                        _zz_accum_fp_6 = {{_zz_when_Fp16Ops_l364_27,_zz__zz_accum_fp_6},_zz_accum_fp_6_7};
                      end else begin
                        if(when_Fp16Ops_l412_6) begin
                          _zz_accum_fp_6 = {{_zz_when_Fp16Ops_l364_27,(_zz_accum_fp_6_14 ? 8'h01 : 8'h0)},(_zz_accum_fp_6_14 ? 23'h0 : _zz_accum_fp_6_13[22 : 0])};
                        end else begin
                          _zz_accum_fp_6 = {_zz_when_Fp16Ops_l364_27,31'h0};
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

  assign when_Fp16Ops_l315_6 = (_zz_when_Fp16Ops_l315_12 != _zz_when_Fp16Ops_l315_13);
  assign _zz_when_Fp16Ops_l350_50 = (_zz_when_Fp16Ops_l350_48 == 8'h0);
  assign _zz_when_Fp16Ops_l350_51 = (_zz_when_Fp16Ops_l350_49 == 8'h0);
  assign _zz_when_Fp16Ops_l350_52 = (_zz_when_Fp16Ops_l350_50 ? 8'h01 : _zz_when_Fp16Ops_l350_48);
  assign _zz_when_Fp16Ops_l350_53 = (_zz_when_Fp16Ops_l350_51 ? 8'h01 : _zz_when_Fp16Ops_l350_49);
  assign _zz_when_Fp16Ops_l364_24 = {(_zz_when_Fp16Ops_l350_50 ? 1'b0 : 1'b1),accum_fp_6[22 : 0]};
  assign _zz_when_Fp16Ops_l364_25 = {(_zz_when_Fp16Ops_l350_51 ? 1'b0 : 1'b1),_zz_when_Fp16Ops_l325_30[22 : 0]};
  assign _zz_when_Fp16Ops_l364_26 = ((_zz_when_Fp16Ops_l350_52 < _zz_when_Fp16Ops_l350_53) || ((_zz_when_Fp16Ops_l350_53 == _zz_when_Fp16Ops_l350_52) && (_zz_when_Fp16Ops_l364_24 < _zz_when_Fp16Ops_l364_25)));
  assign _zz_when_Fp16Ops_l364_27 = (_zz_when_Fp16Ops_l364_26 ? _zz_when_Fp16Ops_l315_13 : _zz_when_Fp16Ops_l315_12);
  assign _zz_when_Fp16Ops_l350_54 = (_zz_when_Fp16Ops_l364_26 ? _zz_when_Fp16Ops_l350_53 : _zz_when_Fp16Ops_l350_52);
  assign _zz_when_Fp16Ops_l350_55 = (_zz_when_Fp16Ops_l350_54 - (_zz_when_Fp16Ops_l364_26 ? _zz_when_Fp16Ops_l350_52 : _zz_when_Fp16Ops_l350_53));
  assign _zz_when_Fp16Ops_l368_24 = {(_zz_when_Fp16Ops_l364_26 ? _zz_when_Fp16Ops_l364_25 : _zz_when_Fp16Ops_l364_24),3'b000};
  assign _zz_accum_fp_6_1 = {(_zz_when_Fp16Ops_l364_26 ? _zz_when_Fp16Ops_l364_24 : _zz_when_Fp16Ops_l364_25),3'b000};
  assign when_Fp16Ops_l350_6 = (8'h1b <= _zz_when_Fp16Ops_l350_55);
  always @(*) begin
    if(when_Fp16Ops_l350_6) begin
      _zz_when_Fp16Ops_l368_25 = 27'h0;
    end else begin
      _zz_when_Fp16Ops_l368_25 = (_zz_accum_fp_6_1 >>> _zz__zz_when_Fp16Ops_l368_25);
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l350_6) begin
      _zz_accum_fp_6_2 = (|_zz_accum_fp_6_1);
    end else begin
      _zz_accum_fp_6_2 = (|(_zz_accum_fp_6_1 & _zz__zz_accum_fp_6_2[26 : 0]));
    end
  end

  assign _zz_when_Fp16Ops_l368_26 = (_zz_when_Fp16Ops_l368_25 | _zz__zz_when_Fp16Ops_l368_26);
  assign when_Fp16Ops_l364_6 = (_zz_when_Fp16Ops_l364_27 != (_zz_when_Fp16Ops_l364_26 ? _zz_when_Fp16Ops_l315_12 : _zz_when_Fp16Ops_l315_13));
  always @(*) begin
    if(when_Fp16Ops_l364_6) begin
      _zz_when_Fp16Ops_l368_27 = (_zz__zz_when_Fp16Ops_l368_27 - _zz__zz_when_Fp16Ops_l368_27_1);
    end else begin
      _zz_when_Fp16Ops_l368_27 = (_zz__zz_when_Fp16Ops_l368_27_2 + _zz__zz_when_Fp16Ops_l368_27_3);
    end
  end

  assign when_Fp16Ops_l368_6 = (_zz_when_Fp16Ops_l368_27 == 28'h0);
  assign _zz_when_Fp16Ops_l377_66 = {20'd0, _zz_when_Fp16Ops_l368_27};
  assign _zz_when_Fp16Ops_l377_67 = _zz_when_Fp16Ops_l377_66[47 : 16];
  assign _zz_when_Fp16Ops_l377_68 = _zz_when_Fp16Ops_l377_67[31 : 16];
  assign _zz_when_Fp16Ops_l377_69 = (_zz_when_Fp16Ops_l377_68 == 16'h0);
  assign _zz_when_Fp16Ops_l90_401 = (_zz_when_Fp16Ops_l377_69 ? _zz_when_Fp16Ops_l377_67[15 : 0] : _zz_when_Fp16Ops_l377_68);
  assign _zz_when_Fp16Ops_l90_402 = _zz_when_Fp16Ops_l90_401[15 : 8];
  assign _zz_when_Fp16Ops_l90_403 = (_zz_when_Fp16Ops_l90_402 == 8'h0);
  assign _zz_when_Fp16Ops_l90_404 = (_zz_when_Fp16Ops_l90_403 ? _zz_when_Fp16Ops_l90_401[7 : 0] : _zz_when_Fp16Ops_l90_402);
  assign _zz_when_Fp16Ops_l90_405 = _zz_when_Fp16Ops_l90_404[7 : 4];
  assign _zz_when_Fp16Ops_l90_406 = (_zz_when_Fp16Ops_l90_405 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_407 = (_zz_when_Fp16Ops_l90_406 ? _zz_when_Fp16Ops_l90_404[3 : 0] : _zz_when_Fp16Ops_l90_405);
  assign when_Fp16Ops_l90_57 = _zz_when_Fp16Ops_l90_407[3];
  always @(*) begin
    if(when_Fp16Ops_l90_57) begin
      _zz_when_Fp16Ops_l377_70 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_57) begin
        _zz_when_Fp16Ops_l377_70 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_57) begin
          _zz_when_Fp16Ops_l377_70 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_57) begin
            _zz_when_Fp16Ops_l377_70 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l377_70 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_57 = _zz_when_Fp16Ops_l90_407[2];
  assign when_Fp16Ops_l94_57 = _zz_when_Fp16Ops_l90_407[1];
  assign when_Fp16Ops_l96_57 = _zz_when_Fp16Ops_l90_407[0];
  assign _zz_when_Fp16Ops_l377_71 = (_zz_when_Fp16Ops_l90_406 ? _zz__zz_when_Fp16Ops_l377_71 : _zz__zz_when_Fp16Ops_l377_71_2);
  assign _zz_when_Fp16Ops_l377_72 = (_zz_when_Fp16Ops_l90_403 ? _zz__zz_when_Fp16Ops_l377_72 : _zz__zz_when_Fp16Ops_l377_72_2);
  assign _zz_when_Fp16Ops_l90_408 = _zz_when_Fp16Ops_l377_66[15 : 0];
  assign _zz_when_Fp16Ops_l90_409 = _zz_when_Fp16Ops_l90_408[15 : 8];
  assign _zz_when_Fp16Ops_l377_73 = (_zz_when_Fp16Ops_l90_409 == 8'h0);
  assign _zz_when_Fp16Ops_l90_410 = (_zz_when_Fp16Ops_l377_73 ? _zz_when_Fp16Ops_l90_408[7 : 0] : _zz_when_Fp16Ops_l90_409);
  assign _zz_when_Fp16Ops_l90_411 = _zz_when_Fp16Ops_l90_410[7 : 4];
  assign _zz_when_Fp16Ops_l90_412 = (_zz_when_Fp16Ops_l90_411 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_413 = (_zz_when_Fp16Ops_l90_412 ? _zz_when_Fp16Ops_l90_410[3 : 0] : _zz_when_Fp16Ops_l90_411);
  assign when_Fp16Ops_l90_58 = _zz_when_Fp16Ops_l90_413[3];
  always @(*) begin
    if(when_Fp16Ops_l90_58) begin
      _zz_when_Fp16Ops_l377_74 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_58) begin
        _zz_when_Fp16Ops_l377_74 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_58) begin
          _zz_when_Fp16Ops_l377_74 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_58) begin
            _zz_when_Fp16Ops_l377_74 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l377_74 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_58 = _zz_when_Fp16Ops_l90_413[2];
  assign when_Fp16Ops_l94_58 = _zz_when_Fp16Ops_l90_413[1];
  assign when_Fp16Ops_l96_58 = _zz_when_Fp16Ops_l90_413[0];
  assign _zz_when_Fp16Ops_l377_75 = (_zz_when_Fp16Ops_l90_412 ? _zz__zz_when_Fp16Ops_l377_75 : _zz__zz_when_Fp16Ops_l377_75_2);
  assign _zz_when_Fp16Ops_l377_76 = (6'h2f - ((_zz_when_Fp16Ops_l377_67 == 32'h0) ? _zz__zz_when_Fp16Ops_l377_76 : (_zz_when_Fp16Ops_l377_69 ? _zz__zz_when_Fp16Ops_l377_76_6 : _zz__zz_when_Fp16Ops_l377_76_8)));
  assign when_Fp16Ops_l377_6 = (6'h1a < _zz_when_Fp16Ops_l377_76);
  assign _zz_when_Fp16Ops_l406_31 = _zz__zz_when_Fp16Ops_l406_31[4:0];
  always @(*) begin
    if(when_Fp16Ops_l377_6) begin
      _zz_accum_fp_6_3 = (_zz_when_Fp16Ops_l368_27 >>> _zz_when_Fp16Ops_l406_31);
    end else begin
      if(when_Fp16Ops_l383_6) begin
        _zz_accum_fp_6_3 = (_zz_when_Fp16Ops_l368_27 <<< _zz_when_Fp16Ops_l406_32);
      end else begin
        _zz_accum_fp_6_3 = _zz_when_Fp16Ops_l368_27;
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l377_6) begin
      _zz_accum_fp_6_4 = (|(_zz_when_Fp16Ops_l368_27 & _zz__zz_accum_fp_6_4[27 : 0]));
    end else begin
      if(when_Fp16Ops_l383_6) begin
        _zz_accum_fp_6_4 = 1'b0;
      end else begin
        _zz_accum_fp_6_4 = 1'b0;
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l377_6) begin
      _zz_when_Fp16Ops_l406_30 = ($signed(_zz__zz_when_Fp16Ops_l406_30) + $signed(_zz__zz_when_Fp16Ops_l406_30_2));
    end else begin
      if(when_Fp16Ops_l383_6) begin
        _zz_when_Fp16Ops_l406_30 = ($signed(_zz__zz_when_Fp16Ops_l406_30_4) - $signed(_zz__zz_when_Fp16Ops_l406_30_6));
      end else begin
        _zz_when_Fp16Ops_l406_30 = _zz__zz_when_Fp16Ops_l406_30_8;
      end
    end
  end

  assign _zz_when_Fp16Ops_l406_32 = _zz__zz_when_Fp16Ops_l406_32[4:0];
  assign when_Fp16Ops_l383_6 = (_zz_when_Fp16Ops_l377_76 < 6'h1a);
  assign _zz_accum_fp_6_5 = _zz_accum_fp_6_3[25 : 3];
  assign _zz_accum_fp_6_6 = (_zz__zz_accum_fp_6_6 + _zz__zz_accum_fp_6_6_1);
  assign _zz_when_Fp16Ops_l406_33 = _zz_accum_fp_6_6[23];
  assign _zz_when_Fp16Ops_l406_34 = ($signed(_zz_when_Fp16Ops_l406_30) + $signed(_zz__zz_when_Fp16Ops_l406_34));
  assign _zz_accum_fp_6_7 = (_zz_when_Fp16Ops_l406_33 ? 23'h0 : _zz_accum_fp_6_6[22 : 0]);
  assign when_Fp16Ops_l406_6 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l406_34));
  assign _zz_accum_fp_6_8 = _zz__zz_accum_fp_6_8[7:0];
  assign _zz_accum_fp_6_9 = ((8'h1a < _zz_accum_fp_6_8) ? 5'h1a : _zz__zz_accum_fp_6_9);
  assign _zz_accum_fp_6_10 = {{1'b1,_zz_accum_fp_6_7},2'b00};
  assign _zz_accum_fp_6_11 = (_zz_accum_fp_6_10 >>> _zz_accum_fp_6_9);
  assign _zz_accum_fp_6_12 = _zz_accum_fp_6_11[24 : 2];
  assign _zz_accum_fp_6_13 = (_zz__zz_accum_fp_6_13 + _zz__zz_accum_fp_6_13_1);
  assign _zz_accum_fp_6_14 = _zz_accum_fp_6_13[23];
  assign when_Fp16Ops_l409_6 = ($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l406_34));
  assign when_Fp16Ops_l412_6 = ($signed(10'h36b) <= $signed(_zz_when_Fp16Ops_l406_34));
  assign when_Fp16Ops_l314_6 = (when_Fp16Ops_l318_6 && when_Fp16Ops_l319_6);
  assign when_Fp16Ops_l320_6 = (when_Fp16Ops_l324_6 && when_Fp16Ops_l325_6);
  assign when_MacArrayV2_l264_7 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l230_89 = (activeBuf ? _zz__zz_when_Fp16Ops_l230_89 : _zz__zz_when_Fp16Ops_l230_89_1);
  assign _zz_when_Fp16Ops_l565_151 = _zz_when_Fp16Ops_l230_89[15];
  assign _zz_when_Fp16Ops_l230_90 = _zz_when_Fp16Ops_l230_89[14 : 10];
  assign _zz_when_Fp16Ops_l231_37 = _zz_when_Fp16Ops_l230_89[9 : 0];
  assign when_Fp16Ops_l230_37 = (_zz_when_Fp16Ops_l230_90 == 5'h0);
  assign when_Fp16Ops_l231_37 = (_zz_when_Fp16Ops_l231_37 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_37) begin
      if(when_Fp16Ops_l231_37) begin
        _zz_when_Fp16Ops_l565_150 = {_zz_when_Fp16Ops_l565_151,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_150 = {{_zz_when_Fp16Ops_l565_151,_zz__zz_when_Fp16Ops_l565_150},{_zz__zz_when_Fp16Ops_l565_150_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_37) begin
        _zz_when_Fp16Ops_l565_150 = {{{_zz_when_Fp16Ops_l565_151,8'hff},_zz_when_Fp16Ops_l231_37},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_150 = {{{_zz_when_Fp16Ops_l565_151,_zz__zz_when_Fp16Ops_l565_150_4},_zz_when_Fp16Ops_l231_37},13'h0};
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
      _zz_when_Fp16Ops_l565_152 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_59) begin
        _zz_when_Fp16Ops_l565_152 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_59) begin
          _zz_when_Fp16Ops_l565_152 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_59) begin
            _zz_when_Fp16Ops_l565_152 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_152 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_59 = _zz_when_Fp16Ops_l90_420[2];
  assign when_Fp16Ops_l94_59 = _zz_when_Fp16Ops_l90_420[1];
  assign when_Fp16Ops_l96_59 = _zz_when_Fp16Ops_l90_420[0];
  assign _zz_when_Fp16Ops_l565_153 = (_zz_when_Fp16Ops_l90_419 ? _zz__zz_when_Fp16Ops_l565_153 : _zz__zz_when_Fp16Ops_l565_153_2);
  assign _zz_when_Fp16Ops_l565_154 = (_zz__zz_when_Fp16Ops_l565_154 + 5'h01);
  assign when_Fp16Ops_l243_37 = (_zz_when_Fp16Ops_l230_90 == 5'h1f);
  assign _zz_when_Fp16Ops_l565_156 = act_fp16[15];
  assign _zz_when_Fp16Ops_l230_91 = act_fp16[14 : 10];
  assign _zz_when_Fp16Ops_l231_38 = act_fp16[9 : 0];
  assign when_Fp16Ops_l230_38 = (_zz_when_Fp16Ops_l230_91 == 5'h0);
  assign when_Fp16Ops_l231_38 = (_zz_when_Fp16Ops_l231_38 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_38) begin
      if(when_Fp16Ops_l231_38) begin
        _zz_when_Fp16Ops_l565_155 = {_zz_when_Fp16Ops_l565_156,31'h0};
      end else begin
        _zz_when_Fp16Ops_l565_155 = {{_zz_when_Fp16Ops_l565_156,_zz__zz_when_Fp16Ops_l565_155},{_zz__zz_when_Fp16Ops_l565_155_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_38) begin
        _zz_when_Fp16Ops_l565_155 = {{{_zz_when_Fp16Ops_l565_156,8'hff},_zz_when_Fp16Ops_l231_38},13'h0};
      end else begin
        _zz_when_Fp16Ops_l565_155 = {{{_zz_when_Fp16Ops_l565_156,_zz__zz_when_Fp16Ops_l565_155_4},_zz_when_Fp16Ops_l231_38},13'h0};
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
      _zz_when_Fp16Ops_l565_157 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_60) begin
        _zz_when_Fp16Ops_l565_157 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_60) begin
          _zz_when_Fp16Ops_l565_157 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_60) begin
            _zz_when_Fp16Ops_l565_157 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l565_157 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_60 = _zz_when_Fp16Ops_l90_427[2];
  assign when_Fp16Ops_l94_60 = _zz_when_Fp16Ops_l90_427[1];
  assign when_Fp16Ops_l96_60 = _zz_when_Fp16Ops_l90_427[0];
  assign _zz_when_Fp16Ops_l565_158 = (_zz_when_Fp16Ops_l90_426 ? _zz__zz_when_Fp16Ops_l565_158 : _zz__zz_when_Fp16Ops_l565_158_2);
  assign _zz_when_Fp16Ops_l565_159 = (_zz__zz_when_Fp16Ops_l565_159 + 5'h01);
  assign when_Fp16Ops_l243_38 = (_zz_when_Fp16Ops_l230_91 == 5'h1f);
  assign _zz_when_Fp16Ops_l515_46 = (_zz_when_Fp16Ops_l565_150[31] ^ _zz_when_Fp16Ops_l565_155[31]);
  assign when_Fp16Ops_l565_15 = (((_zz_when_Fp16Ops_l565_150[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_150[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l565_155[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_155[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l565_15) begin
      _zz_when_Fp16Ops_l515_45 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l567_15) begin
        _zz_when_Fp16Ops_l515_45 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l569_15) begin
          _zz_when_Fp16Ops_l515_45 = {{_zz_when_Fp16Ops_l515_46,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l571_15) begin
            _zz_when_Fp16Ops_l515_45 = {_zz_when_Fp16Ops_l515_46,31'h0};
          end else begin
            if(when_Fp16Ops_l603_15) begin
              _zz_when_Fp16Ops_l515_45 = {{_zz_when_Fp16Ops_l515_46,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l605_15) begin
                _zz_when_Fp16Ops_l515_45 = {_zz_when_Fp16Ops_l515_46,31'h0};
              end else begin
                _zz_when_Fp16Ops_l515_45 = {{_zz_when_Fp16Ops_l515_46,_zz__zz_when_Fp16Ops_l515_45},_zz_when_Fp16Ops_l515_47};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l587_15 = ({1'b1,_zz_when_Fp16Ops_l565_150[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l565_155[22 : 0]});
  assign when_Fp16Ops_l587_15 = _zz_when_Fp16Ops_l587_15[47];
  always @(*) begin
    if(when_Fp16Ops_l587_15) begin
      _zz_when_Fp16Ops_l600_45 = _zz_when_Fp16Ops_l587_15[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l600_45 = _zz_when_Fp16Ops_l587_15[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l587_15) begin
      _zz_when_Fp16Ops_l600_46 = _zz_when_Fp16Ops_l587_15[23];
    end else begin
      _zz_when_Fp16Ops_l600_46 = _zz_when_Fp16Ops_l587_15[22];
    end
  end

  assign _zz_when_Fp16Ops_l600_47 = (_zz__zz_when_Fp16Ops_l600_47 + _zz__zz_when_Fp16Ops_l600_47_1);
  assign when_Fp16Ops_l600_15 = _zz_when_Fp16Ops_l600_47[23];
  assign _zz_when_Fp16Ops_l603_15 = ($signed(_zz__zz_when_Fp16Ops_l603_15) + $signed(_zz__zz_when_Fp16Ops_l603_15_12));
  always @(*) begin
    if(when_Fp16Ops_l600_15) begin
      _zz_when_Fp16Ops_l515_47 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l515_47 = _zz_when_Fp16Ops_l600_47[22 : 0];
    end
  end

  assign when_Fp16Ops_l603_15 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l603_15));
  assign when_Fp16Ops_l605_15 = ($signed(_zz_when_Fp16Ops_l603_15) <= $signed(10'h0));
  assign when_Fp16Ops_l567_15 = ((((_zz_when_Fp16Ops_l565_150[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_150[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l565_155[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l565_150[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l565_155[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_155[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l569_15 = (((_zz_when_Fp16Ops_l565_150[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_150[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l565_155[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l565_155[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l571_15 = ((_zz_when_Fp16Ops_l565_150[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l565_155[30 : 0] == 31'h0));
  assign _zz_when_Fp16Ops_l230_93 = _zz_when_Fp16Ops_l515_45[31];
  assign _zz_when_Fp16Ops_l518_108 = {1'b1,_zz_when_Fp16Ops_l515_45[22 : 0]};
  assign _zz_when_Fp16Ops_l492_15 = ($signed(_zz__zz_when_Fp16Ops_l492_15) - $signed(10'h070));
  assign when_Fp16Ops_l492_15 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_15));
  assign when_Fp16Ops_l480_15 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_15)) && ($signed(_zz_when_Fp16Ops_l492_15) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_15 = (($signed(_zz_when_Fp16Ops_l492_15) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_15)));
  assign _zz_when_Fp16Ops_l518_109 = {8'h0,_zz_when_Fp16Ops_l518_108};
  assign _zz_when_Fp16Ops_l518_110 = (_zz__zz_when_Fp16Ops_l518_110 - 5'h02);
  assign _zz_when_Fp16Ops_l518_111 = (_zz_when_Fp16Ops_l518_109 >>> _zz_when_Fp16Ops_l518_110);
  always @(*) begin
    if(when_Fp16Ops_l480_15) begin
      _zz_when_Fp16Ops_l518_112 = _zz_when_Fp16Ops_l518_108[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_15) begin
        _zz_when_Fp16Ops_l518_112 = _zz_when_Fp16Ops_l518_111[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_15) begin
          _zz_when_Fp16Ops_l518_112 = 10'h0;
        end else begin
          _zz_when_Fp16Ops_l518_112 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_15) begin
      _zz_when_Fp16Ops_l518_113 = _zz_when_Fp16Ops_l518_108[12];
    end else begin
      if(when_Fp16Ops_l486_15) begin
        _zz_when_Fp16Ops_l518_113 = _zz_when_Fp16Ops_l518_111[1];
      end else begin
        if(when_Fp16Ops_l492_15) begin
          _zz_when_Fp16Ops_l518_113 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l518_113 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_15) begin
      _zz_when_Fp16Ops_l518_114 = _zz_when_Fp16Ops_l518_108[11];
    end else begin
      if(when_Fp16Ops_l486_15) begin
        _zz_when_Fp16Ops_l518_114 = _zz_when_Fp16Ops_l518_111[0];
      end else begin
        if(when_Fp16Ops_l492_15) begin
          _zz_when_Fp16Ops_l518_114 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l518_114 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_15) begin
      _zz_when_Fp16Ops_l518_115 = (|_zz_when_Fp16Ops_l518_108[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_15) begin
        _zz_when_Fp16Ops_l518_115 = (|(_zz_when_Fp16Ops_l518_109 & _zz__zz_when_Fp16Ops_l518_115[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_15) begin
          _zz_when_Fp16Ops_l518_115 = 1'b0;
        end else begin
          _zz_when_Fp16Ops_l518_115 = (|_zz_when_Fp16Ops_l518_108);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_15) begin
      _zz_when_Fp16Ops_l518_116 = _zz_when_Fp16Ops_l492_15;
    end else begin
      if(when_Fp16Ops_l486_15) begin
        _zz_when_Fp16Ops_l518_116 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_15) begin
          _zz_when_Fp16Ops_l518_116 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_116 = 10'h0;
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l518_117 = (_zz__zz_when_Fp16Ops_l518_117 + _zz__zz_when_Fp16Ops_l518_117_1);
  assign _zz_when_Fp16Ops_l518_118 = _zz_when_Fp16Ops_l518_117[10];
  assign _zz_when_Fp16Ops_l518_119 = ($signed(_zz_when_Fp16Ops_l518_116) + $signed(_zz__zz_when_Fp16Ops_l518_119));
  assign _zz_when_Fp16Ops_l230_94 = (_zz_when_Fp16Ops_l518_118 ? 10'h0 : _zz_when_Fp16Ops_l518_117[9 : 0]);
  assign when_Fp16Ops_l515_15 = ((_zz_when_Fp16Ops_l515_45[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_45[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_15) begin
      _zz_when_Fp16Ops_l230_92 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_15) begin
        _zz_when_Fp16Ops_l230_92 = {{_zz_when_Fp16Ops_l230_93,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_15) begin
          _zz_when_Fp16Ops_l230_92 = {_zz_when_Fp16Ops_l230_93,15'h0};
        end else begin
          if(when_Fp16Ops_l518_15) begin
            _zz_when_Fp16Ops_l230_92 = {{_zz_when_Fp16Ops_l230_93,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_15) begin
              _zz_when_Fp16Ops_l230_92 = {{_zz_when_Fp16Ops_l230_93,5'h0},_zz_when_Fp16Ops_l230_94};
            end else begin
              if(when_Fp16Ops_l520_15) begin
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

  assign when_Fp16Ops_l516_15 = ((_zz_when_Fp16Ops_l515_45[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_45[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_15 = (_zz_when_Fp16Ops_l515_45[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_15 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_119));
  assign when_Fp16Ops_l519_15 = ($signed(_zz_when_Fp16Ops_l518_119) == $signed(10'h0));
  assign when_Fp16Ops_l520_15 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_119));
  assign _zz_when_Fp16Ops_l325_36 = _zz_when_Fp16Ops_l230_92[15];
  assign _zz_when_Fp16Ops_l230_95 = _zz_when_Fp16Ops_l230_92[14 : 10];
  assign _zz_when_Fp16Ops_l231_39 = _zz_when_Fp16Ops_l230_92[9 : 0];
  assign when_Fp16Ops_l230_39 = (_zz_when_Fp16Ops_l230_95 == 5'h0);
  assign when_Fp16Ops_l231_39 = (_zz_when_Fp16Ops_l231_39 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_39) begin
      if(when_Fp16Ops_l231_39) begin
        _zz_when_Fp16Ops_l325_35 = {_zz_when_Fp16Ops_l325_36,31'h0};
      end else begin
        _zz_when_Fp16Ops_l325_35 = {{_zz_when_Fp16Ops_l325_36,_zz__zz_when_Fp16Ops_l325_35},{_zz__zz_when_Fp16Ops_l325_35_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_39) begin
        _zz_when_Fp16Ops_l325_35 = {{{_zz_when_Fp16Ops_l325_36,8'hff},_zz_when_Fp16Ops_l231_39},13'h0};
      end else begin
        _zz_when_Fp16Ops_l325_35 = {{{_zz_when_Fp16Ops_l325_36,_zz__zz_when_Fp16Ops_l325_35_4},_zz_when_Fp16Ops_l231_39},13'h0};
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
      _zz_when_Fp16Ops_l325_37 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_61) begin
        _zz_when_Fp16Ops_l325_37 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_61) begin
          _zz_when_Fp16Ops_l325_37 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_61) begin
            _zz_when_Fp16Ops_l325_37 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l325_37 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_61 = _zz_when_Fp16Ops_l90_434[2];
  assign when_Fp16Ops_l94_61 = _zz_when_Fp16Ops_l90_434[1];
  assign when_Fp16Ops_l96_61 = _zz_when_Fp16Ops_l90_434[0];
  assign _zz_when_Fp16Ops_l325_38 = (_zz_when_Fp16Ops_l90_433 ? _zz__zz_when_Fp16Ops_l325_38 : _zz__zz_when_Fp16Ops_l325_38_2);
  assign _zz_when_Fp16Ops_l325_39 = (_zz__zz_when_Fp16Ops_l325_39 + 5'h01);
  assign when_Fp16Ops_l243_39 = (_zz_when_Fp16Ops_l230_95 == 5'h1f);
  assign _zz_when_Fp16Ops_l315_14 = accum_fp_7[31];
  assign _zz_when_Fp16Ops_l315_15 = _zz_when_Fp16Ops_l325_35[31];
  assign _zz_when_Fp16Ops_l350_56 = accum_fp_7[30 : 23];
  assign _zz_when_Fp16Ops_l350_57 = _zz_when_Fp16Ops_l325_35[30 : 23];
  assign when_Fp16Ops_l324_7 = (accum_fp_7[30 : 0] == 31'h0);
  assign when_Fp16Ops_l325_7 = (_zz_when_Fp16Ops_l325_35[30 : 0] == 31'h0);
  assign when_Fp16Ops_l318_7 = ((accum_fp_7[30 : 23] == 8'hff) && (accum_fp_7[22 : 0] == 23'h0));
  assign when_Fp16Ops_l319_7 = ((_zz_when_Fp16Ops_l325_35[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l325_35[22 : 0] == 23'h0));
  assign when_Fp16Ops_l313_7 = (((accum_fp_7[30 : 23] == 8'hff) && (accum_fp_7[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l325_35[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l325_35[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l313_7) begin
      _zz_accum_fp_7 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l314_7) begin
        if(when_Fp16Ops_l315_7) begin
          _zz_accum_fp_7 = 32'h7fc00000;
        end else begin
          _zz_accum_fp_7 = accum_fp_7;
        end
      end else begin
        if(when_Fp16Ops_l318_7) begin
          _zz_accum_fp_7 = accum_fp_7;
        end else begin
          if(when_Fp16Ops_l319_7) begin
            _zz_accum_fp_7 = _zz_when_Fp16Ops_l325_35;
          end else begin
            if(when_Fp16Ops_l320_7) begin
              _zz_accum_fp_7 = {(_zz_when_Fp16Ops_l315_14 && _zz_when_Fp16Ops_l315_15),31'h0};
            end else begin
              if(when_Fp16Ops_l324_7) begin
                _zz_accum_fp_7 = _zz_when_Fp16Ops_l325_35;
              end else begin
                if(when_Fp16Ops_l325_7) begin
                  _zz_accum_fp_7 = accum_fp_7;
                end else begin
                  if(when_Fp16Ops_l368_7) begin
                    _zz_accum_fp_7 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l406_7) begin
                      _zz_accum_fp_7 = {{_zz_when_Fp16Ops_l364_31,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l409_7) begin
                        _zz_accum_fp_7 = {{_zz_when_Fp16Ops_l364_31,_zz__zz_accum_fp_7},_zz_accum_fp_7_7};
                      end else begin
                        if(when_Fp16Ops_l412_7) begin
                          _zz_accum_fp_7 = {{_zz_when_Fp16Ops_l364_31,(_zz_accum_fp_7_14 ? 8'h01 : 8'h0)},(_zz_accum_fp_7_14 ? 23'h0 : _zz_accum_fp_7_13[22 : 0])};
                        end else begin
                          _zz_accum_fp_7 = {_zz_when_Fp16Ops_l364_31,31'h0};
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

  assign when_Fp16Ops_l315_7 = (_zz_when_Fp16Ops_l315_14 != _zz_when_Fp16Ops_l315_15);
  assign _zz_when_Fp16Ops_l350_58 = (_zz_when_Fp16Ops_l350_56 == 8'h0);
  assign _zz_when_Fp16Ops_l350_59 = (_zz_when_Fp16Ops_l350_57 == 8'h0);
  assign _zz_when_Fp16Ops_l350_60 = (_zz_when_Fp16Ops_l350_58 ? 8'h01 : _zz_when_Fp16Ops_l350_56);
  assign _zz_when_Fp16Ops_l350_61 = (_zz_when_Fp16Ops_l350_59 ? 8'h01 : _zz_when_Fp16Ops_l350_57);
  assign _zz_when_Fp16Ops_l364_28 = {(_zz_when_Fp16Ops_l350_58 ? 1'b0 : 1'b1),accum_fp_7[22 : 0]};
  assign _zz_when_Fp16Ops_l364_29 = {(_zz_when_Fp16Ops_l350_59 ? 1'b0 : 1'b1),_zz_when_Fp16Ops_l325_35[22 : 0]};
  assign _zz_when_Fp16Ops_l364_30 = ((_zz_when_Fp16Ops_l350_60 < _zz_when_Fp16Ops_l350_61) || ((_zz_when_Fp16Ops_l350_61 == _zz_when_Fp16Ops_l350_60) && (_zz_when_Fp16Ops_l364_28 < _zz_when_Fp16Ops_l364_29)));
  assign _zz_when_Fp16Ops_l364_31 = (_zz_when_Fp16Ops_l364_30 ? _zz_when_Fp16Ops_l315_15 : _zz_when_Fp16Ops_l315_14);
  assign _zz_when_Fp16Ops_l350_62 = (_zz_when_Fp16Ops_l364_30 ? _zz_when_Fp16Ops_l350_61 : _zz_when_Fp16Ops_l350_60);
  assign _zz_when_Fp16Ops_l350_63 = (_zz_when_Fp16Ops_l350_62 - (_zz_when_Fp16Ops_l364_30 ? _zz_when_Fp16Ops_l350_60 : _zz_when_Fp16Ops_l350_61));
  assign _zz_when_Fp16Ops_l368_28 = {(_zz_when_Fp16Ops_l364_30 ? _zz_when_Fp16Ops_l364_29 : _zz_when_Fp16Ops_l364_28),3'b000};
  assign _zz_accum_fp_7_1 = {(_zz_when_Fp16Ops_l364_30 ? _zz_when_Fp16Ops_l364_28 : _zz_when_Fp16Ops_l364_29),3'b000};
  assign when_Fp16Ops_l350_7 = (8'h1b <= _zz_when_Fp16Ops_l350_63);
  always @(*) begin
    if(when_Fp16Ops_l350_7) begin
      _zz_when_Fp16Ops_l368_29 = 27'h0;
    end else begin
      _zz_when_Fp16Ops_l368_29 = (_zz_accum_fp_7_1 >>> _zz__zz_when_Fp16Ops_l368_29);
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l350_7) begin
      _zz_accum_fp_7_2 = (|_zz_accum_fp_7_1);
    end else begin
      _zz_accum_fp_7_2 = (|(_zz_accum_fp_7_1 & _zz__zz_accum_fp_7_2[26 : 0]));
    end
  end

  assign _zz_when_Fp16Ops_l368_30 = (_zz_when_Fp16Ops_l368_29 | _zz__zz_when_Fp16Ops_l368_30);
  assign when_Fp16Ops_l364_7 = (_zz_when_Fp16Ops_l364_31 != (_zz_when_Fp16Ops_l364_30 ? _zz_when_Fp16Ops_l315_14 : _zz_when_Fp16Ops_l315_15));
  always @(*) begin
    if(when_Fp16Ops_l364_7) begin
      _zz_when_Fp16Ops_l368_31 = (_zz__zz_when_Fp16Ops_l368_31 - _zz__zz_when_Fp16Ops_l368_31_1);
    end else begin
      _zz_when_Fp16Ops_l368_31 = (_zz__zz_when_Fp16Ops_l368_31_2 + _zz__zz_when_Fp16Ops_l368_31_3);
    end
  end

  assign when_Fp16Ops_l368_7 = (_zz_when_Fp16Ops_l368_31 == 28'h0);
  assign _zz_when_Fp16Ops_l377_77 = {20'd0, _zz_when_Fp16Ops_l368_31};
  assign _zz_when_Fp16Ops_l377_78 = _zz_when_Fp16Ops_l377_77[47 : 16];
  assign _zz_when_Fp16Ops_l377_79 = _zz_when_Fp16Ops_l377_78[31 : 16];
  assign _zz_when_Fp16Ops_l377_80 = (_zz_when_Fp16Ops_l377_79 == 16'h0);
  assign _zz_when_Fp16Ops_l90_435 = (_zz_when_Fp16Ops_l377_80 ? _zz_when_Fp16Ops_l377_78[15 : 0] : _zz_when_Fp16Ops_l377_79);
  assign _zz_when_Fp16Ops_l90_436 = _zz_when_Fp16Ops_l90_435[15 : 8];
  assign _zz_when_Fp16Ops_l90_437 = (_zz_when_Fp16Ops_l90_436 == 8'h0);
  assign _zz_when_Fp16Ops_l90_438 = (_zz_when_Fp16Ops_l90_437 ? _zz_when_Fp16Ops_l90_435[7 : 0] : _zz_when_Fp16Ops_l90_436);
  assign _zz_when_Fp16Ops_l90_439 = _zz_when_Fp16Ops_l90_438[7 : 4];
  assign _zz_when_Fp16Ops_l90_440 = (_zz_when_Fp16Ops_l90_439 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_441 = (_zz_when_Fp16Ops_l90_440 ? _zz_when_Fp16Ops_l90_438[3 : 0] : _zz_when_Fp16Ops_l90_439);
  assign when_Fp16Ops_l90_62 = _zz_when_Fp16Ops_l90_441[3];
  always @(*) begin
    if(when_Fp16Ops_l90_62) begin
      _zz_when_Fp16Ops_l377_81 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_62) begin
        _zz_when_Fp16Ops_l377_81 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_62) begin
          _zz_when_Fp16Ops_l377_81 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_62) begin
            _zz_when_Fp16Ops_l377_81 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l377_81 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_62 = _zz_when_Fp16Ops_l90_441[2];
  assign when_Fp16Ops_l94_62 = _zz_when_Fp16Ops_l90_441[1];
  assign when_Fp16Ops_l96_62 = _zz_when_Fp16Ops_l90_441[0];
  assign _zz_when_Fp16Ops_l377_82 = (_zz_when_Fp16Ops_l90_440 ? _zz__zz_when_Fp16Ops_l377_82 : _zz__zz_when_Fp16Ops_l377_82_2);
  assign _zz_when_Fp16Ops_l377_83 = (_zz_when_Fp16Ops_l90_437 ? _zz__zz_when_Fp16Ops_l377_83 : _zz__zz_when_Fp16Ops_l377_83_2);
  assign _zz_when_Fp16Ops_l90_442 = _zz_when_Fp16Ops_l377_77[15 : 0];
  assign _zz_when_Fp16Ops_l90_443 = _zz_when_Fp16Ops_l90_442[15 : 8];
  assign _zz_when_Fp16Ops_l377_84 = (_zz_when_Fp16Ops_l90_443 == 8'h0);
  assign _zz_when_Fp16Ops_l90_444 = (_zz_when_Fp16Ops_l377_84 ? _zz_when_Fp16Ops_l90_442[7 : 0] : _zz_when_Fp16Ops_l90_443);
  assign _zz_when_Fp16Ops_l90_445 = _zz_when_Fp16Ops_l90_444[7 : 4];
  assign _zz_when_Fp16Ops_l90_446 = (_zz_when_Fp16Ops_l90_445 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_447 = (_zz_when_Fp16Ops_l90_446 ? _zz_when_Fp16Ops_l90_444[3 : 0] : _zz_when_Fp16Ops_l90_445);
  assign when_Fp16Ops_l90_63 = _zz_when_Fp16Ops_l90_447[3];
  always @(*) begin
    if(when_Fp16Ops_l90_63) begin
      _zz_when_Fp16Ops_l377_85 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_63) begin
        _zz_when_Fp16Ops_l377_85 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_63) begin
          _zz_when_Fp16Ops_l377_85 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_63) begin
            _zz_when_Fp16Ops_l377_85 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l377_85 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_63 = _zz_when_Fp16Ops_l90_447[2];
  assign when_Fp16Ops_l94_63 = _zz_when_Fp16Ops_l90_447[1];
  assign when_Fp16Ops_l96_63 = _zz_when_Fp16Ops_l90_447[0];
  assign _zz_when_Fp16Ops_l377_86 = (_zz_when_Fp16Ops_l90_446 ? _zz__zz_when_Fp16Ops_l377_86 : _zz__zz_when_Fp16Ops_l377_86_2);
  assign _zz_when_Fp16Ops_l377_87 = (6'h2f - ((_zz_when_Fp16Ops_l377_78 == 32'h0) ? _zz__zz_when_Fp16Ops_l377_87 : (_zz_when_Fp16Ops_l377_80 ? _zz__zz_when_Fp16Ops_l377_87_6 : _zz__zz_when_Fp16Ops_l377_87_8)));
  assign when_Fp16Ops_l377_7 = (6'h1a < _zz_when_Fp16Ops_l377_87);
  assign _zz_when_Fp16Ops_l406_36 = _zz__zz_when_Fp16Ops_l406_36[4:0];
  always @(*) begin
    if(when_Fp16Ops_l377_7) begin
      _zz_accum_fp_7_3 = (_zz_when_Fp16Ops_l368_31 >>> _zz_when_Fp16Ops_l406_36);
    end else begin
      if(when_Fp16Ops_l383_7) begin
        _zz_accum_fp_7_3 = (_zz_when_Fp16Ops_l368_31 <<< _zz_when_Fp16Ops_l406_37);
      end else begin
        _zz_accum_fp_7_3 = _zz_when_Fp16Ops_l368_31;
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l377_7) begin
      _zz_accum_fp_7_4 = (|(_zz_when_Fp16Ops_l368_31 & _zz__zz_accum_fp_7_4[27 : 0]));
    end else begin
      if(when_Fp16Ops_l383_7) begin
        _zz_accum_fp_7_4 = 1'b0;
      end else begin
        _zz_accum_fp_7_4 = 1'b0;
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l377_7) begin
      _zz_when_Fp16Ops_l406_35 = ($signed(_zz__zz_when_Fp16Ops_l406_35) + $signed(_zz__zz_when_Fp16Ops_l406_35_2));
    end else begin
      if(when_Fp16Ops_l383_7) begin
        _zz_when_Fp16Ops_l406_35 = ($signed(_zz__zz_when_Fp16Ops_l406_35_4) - $signed(_zz__zz_when_Fp16Ops_l406_35_6));
      end else begin
        _zz_when_Fp16Ops_l406_35 = _zz__zz_when_Fp16Ops_l406_35_8;
      end
    end
  end

  assign _zz_when_Fp16Ops_l406_37 = _zz__zz_when_Fp16Ops_l406_37[4:0];
  assign when_Fp16Ops_l383_7 = (_zz_when_Fp16Ops_l377_87 < 6'h1a);
  assign _zz_accum_fp_7_5 = _zz_accum_fp_7_3[25 : 3];
  assign _zz_accum_fp_7_6 = (_zz__zz_accum_fp_7_6 + _zz__zz_accum_fp_7_6_1);
  assign _zz_when_Fp16Ops_l406_38 = _zz_accum_fp_7_6[23];
  assign _zz_when_Fp16Ops_l406_39 = ($signed(_zz_when_Fp16Ops_l406_35) + $signed(_zz__zz_when_Fp16Ops_l406_39));
  assign _zz_accum_fp_7_7 = (_zz_when_Fp16Ops_l406_38 ? 23'h0 : _zz_accum_fp_7_6[22 : 0]);
  assign when_Fp16Ops_l406_7 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l406_39));
  assign _zz_accum_fp_7_8 = _zz__zz_accum_fp_7_8[7:0];
  assign _zz_accum_fp_7_9 = ((8'h1a < _zz_accum_fp_7_8) ? 5'h1a : _zz__zz_accum_fp_7_9);
  assign _zz_accum_fp_7_10 = {{1'b1,_zz_accum_fp_7_7},2'b00};
  assign _zz_accum_fp_7_11 = (_zz_accum_fp_7_10 >>> _zz_accum_fp_7_9);
  assign _zz_accum_fp_7_12 = _zz_accum_fp_7_11[24 : 2];
  assign _zz_accum_fp_7_13 = (_zz__zz_accum_fp_7_13 + _zz__zz_accum_fp_7_13_1);
  assign _zz_accum_fp_7_14 = _zz_accum_fp_7_13[23];
  assign when_Fp16Ops_l409_7 = ($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l406_39));
  assign when_Fp16Ops_l412_7 = ($signed(10'h36b) <= $signed(_zz_when_Fp16Ops_l406_39));
  assign when_Fp16Ops_l314_7 = (when_Fp16Ops_l318_7 && when_Fp16Ops_l319_7);
  assign when_Fp16Ops_l320_7 = (when_Fp16Ops_l324_7 && when_Fp16Ops_l325_7);
  assign when_MacArrayV2_l279 = (colCnt == 3'b111);
  assign when_MacArrayV2_l282 = (14'h0 < kRemain);
  assign when_MacArrayV2_l311 = (lat_mode == MODE_FP16);
  assign _zz_result_raw_reg_0_1 = accum_fp_0[31];
  assign _zz_result_raw_reg_0_2 = {1'b1,accum_fp_0[22 : 0]};
  assign _zz_when_Fp16Ops_l492_16 = ($signed(_zz__zz_when_Fp16Ops_l492_16) - $signed(10'h070));
  assign when_Fp16Ops_l492_16 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_16));
  assign when_Fp16Ops_l480_16 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_16)) && ($signed(_zz_when_Fp16Ops_l492_16) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_16 = (($signed(_zz_when_Fp16Ops_l492_16) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_16)));
  assign _zz_result_raw_reg_0_3 = {8'h0,_zz_result_raw_reg_0_2};
  assign _zz_result_raw_reg_0_4 = (_zz__zz_result_raw_reg_0_4 - 5'h02);
  assign _zz_result_raw_reg_0_5 = (_zz_result_raw_reg_0_3 >>> _zz_result_raw_reg_0_4);
  always @(*) begin
    if(when_Fp16Ops_l480_16) begin
      _zz_result_raw_reg_0_6 = _zz_result_raw_reg_0_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_16) begin
        _zz_result_raw_reg_0_6 = _zz_result_raw_reg_0_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_16) begin
          _zz_result_raw_reg_0_6 = 10'h0;
        end else begin
          _zz_result_raw_reg_0_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_16) begin
      _zz_result_raw_reg_0_7 = _zz_result_raw_reg_0_2[12];
    end else begin
      if(when_Fp16Ops_l486_16) begin
        _zz_result_raw_reg_0_7 = _zz_result_raw_reg_0_5[1];
      end else begin
        if(when_Fp16Ops_l492_16) begin
          _zz_result_raw_reg_0_7 = 1'b0;
        end else begin
          _zz_result_raw_reg_0_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_16) begin
      _zz_result_raw_reg_0_8 = _zz_result_raw_reg_0_2[11];
    end else begin
      if(when_Fp16Ops_l486_16) begin
        _zz_result_raw_reg_0_8 = _zz_result_raw_reg_0_5[0];
      end else begin
        if(when_Fp16Ops_l492_16) begin
          _zz_result_raw_reg_0_8 = 1'b0;
        end else begin
          _zz_result_raw_reg_0_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_16) begin
      _zz_result_raw_reg_0_9 = (|_zz_result_raw_reg_0_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_16) begin
        _zz_result_raw_reg_0_9 = (|(_zz_result_raw_reg_0_3 & _zz__zz_result_raw_reg_0_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_16) begin
          _zz_result_raw_reg_0_9 = 1'b0;
        end else begin
          _zz_result_raw_reg_0_9 = (|_zz_result_raw_reg_0_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_16) begin
      _zz_when_Fp16Ops_l518_120 = _zz_when_Fp16Ops_l492_16;
    end else begin
      if(when_Fp16Ops_l486_16) begin
        _zz_when_Fp16Ops_l518_120 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_16) begin
          _zz_when_Fp16Ops_l518_120 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_120 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_raw_reg_0_10 = (_zz__zz_result_raw_reg_0_10 + _zz__zz_result_raw_reg_0_10_1);
  assign _zz_when_Fp16Ops_l518_121 = _zz_result_raw_reg_0_10[10];
  assign _zz_when_Fp16Ops_l518_122 = ($signed(_zz_when_Fp16Ops_l518_120) + $signed(_zz__zz_when_Fp16Ops_l518_122));
  assign _zz_result_raw_reg_0_11 = (_zz_when_Fp16Ops_l518_121 ? 10'h0 : _zz_result_raw_reg_0_10[9 : 0]);
  assign when_Fp16Ops_l515_16 = ((accum_fp_0[30 : 23] == 8'hff) && (accum_fp_0[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_16) begin
      _zz_result_raw_reg_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_16) begin
        _zz_result_raw_reg_0 = {{_zz_result_raw_reg_0_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_16) begin
          _zz_result_raw_reg_0 = {_zz_result_raw_reg_0_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518_16) begin
            _zz_result_raw_reg_0 = {{_zz_result_raw_reg_0_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_16) begin
              _zz_result_raw_reg_0 = {{_zz_result_raw_reg_0_1,5'h0},_zz_result_raw_reg_0_11};
            end else begin
              if(when_Fp16Ops_l520_16) begin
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

  assign when_Fp16Ops_l516_16 = ((accum_fp_0[30 : 23] == 8'hff) && (accum_fp_0[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_16 = (accum_fp_0[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_16 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_122));
  assign when_Fp16Ops_l519_16 = ($signed(_zz_when_Fp16Ops_l518_122) == $signed(10'h0));
  assign when_Fp16Ops_l520_16 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_122));
  assign when_MacArrayV2_l311_1 = (lat_mode == MODE_FP16);
  assign _zz_result_raw_reg_1_1 = accum_fp_1[31];
  assign _zz_result_raw_reg_1_2 = {1'b1,accum_fp_1[22 : 0]};
  assign _zz_when_Fp16Ops_l492_17 = ($signed(_zz__zz_when_Fp16Ops_l492_17) - $signed(10'h070));
  assign when_Fp16Ops_l492_17 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_17));
  assign when_Fp16Ops_l480_17 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_17)) && ($signed(_zz_when_Fp16Ops_l492_17) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_17 = (($signed(_zz_when_Fp16Ops_l492_17) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_17)));
  assign _zz_result_raw_reg_1_3 = {8'h0,_zz_result_raw_reg_1_2};
  assign _zz_result_raw_reg_1_4 = (_zz__zz_result_raw_reg_1_4 - 5'h02);
  assign _zz_result_raw_reg_1_5 = (_zz_result_raw_reg_1_3 >>> _zz_result_raw_reg_1_4);
  always @(*) begin
    if(when_Fp16Ops_l480_17) begin
      _zz_result_raw_reg_1_6 = _zz_result_raw_reg_1_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_17) begin
        _zz_result_raw_reg_1_6 = _zz_result_raw_reg_1_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_17) begin
          _zz_result_raw_reg_1_6 = 10'h0;
        end else begin
          _zz_result_raw_reg_1_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_17) begin
      _zz_result_raw_reg_1_7 = _zz_result_raw_reg_1_2[12];
    end else begin
      if(when_Fp16Ops_l486_17) begin
        _zz_result_raw_reg_1_7 = _zz_result_raw_reg_1_5[1];
      end else begin
        if(when_Fp16Ops_l492_17) begin
          _zz_result_raw_reg_1_7 = 1'b0;
        end else begin
          _zz_result_raw_reg_1_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_17) begin
      _zz_result_raw_reg_1_8 = _zz_result_raw_reg_1_2[11];
    end else begin
      if(when_Fp16Ops_l486_17) begin
        _zz_result_raw_reg_1_8 = _zz_result_raw_reg_1_5[0];
      end else begin
        if(when_Fp16Ops_l492_17) begin
          _zz_result_raw_reg_1_8 = 1'b0;
        end else begin
          _zz_result_raw_reg_1_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_17) begin
      _zz_result_raw_reg_1_9 = (|_zz_result_raw_reg_1_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_17) begin
        _zz_result_raw_reg_1_9 = (|(_zz_result_raw_reg_1_3 & _zz__zz_result_raw_reg_1_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_17) begin
          _zz_result_raw_reg_1_9 = 1'b0;
        end else begin
          _zz_result_raw_reg_1_9 = (|_zz_result_raw_reg_1_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_17) begin
      _zz_when_Fp16Ops_l518_123 = _zz_when_Fp16Ops_l492_17;
    end else begin
      if(when_Fp16Ops_l486_17) begin
        _zz_when_Fp16Ops_l518_123 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_17) begin
          _zz_when_Fp16Ops_l518_123 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_123 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_raw_reg_1_10 = (_zz__zz_result_raw_reg_1_10 + _zz__zz_result_raw_reg_1_10_1);
  assign _zz_when_Fp16Ops_l518_124 = _zz_result_raw_reg_1_10[10];
  assign _zz_when_Fp16Ops_l518_125 = ($signed(_zz_when_Fp16Ops_l518_123) + $signed(_zz__zz_when_Fp16Ops_l518_125));
  assign _zz_result_raw_reg_1_11 = (_zz_when_Fp16Ops_l518_124 ? 10'h0 : _zz_result_raw_reg_1_10[9 : 0]);
  assign when_Fp16Ops_l515_17 = ((accum_fp_1[30 : 23] == 8'hff) && (accum_fp_1[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_17) begin
      _zz_result_raw_reg_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_17) begin
        _zz_result_raw_reg_1 = {{_zz_result_raw_reg_1_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_17) begin
          _zz_result_raw_reg_1 = {_zz_result_raw_reg_1_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518_17) begin
            _zz_result_raw_reg_1 = {{_zz_result_raw_reg_1_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_17) begin
              _zz_result_raw_reg_1 = {{_zz_result_raw_reg_1_1,5'h0},_zz_result_raw_reg_1_11};
            end else begin
              if(when_Fp16Ops_l520_17) begin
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

  assign when_Fp16Ops_l516_17 = ((accum_fp_1[30 : 23] == 8'hff) && (accum_fp_1[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_17 = (accum_fp_1[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_17 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_125));
  assign when_Fp16Ops_l519_17 = ($signed(_zz_when_Fp16Ops_l518_125) == $signed(10'h0));
  assign when_Fp16Ops_l520_17 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_125));
  assign when_MacArrayV2_l311_2 = (lat_mode == MODE_FP16);
  assign _zz_result_raw_reg_2_1 = accum_fp_2[31];
  assign _zz_result_raw_reg_2_2 = {1'b1,accum_fp_2[22 : 0]};
  assign _zz_when_Fp16Ops_l492_18 = ($signed(_zz__zz_when_Fp16Ops_l492_18) - $signed(10'h070));
  assign when_Fp16Ops_l492_18 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_18));
  assign when_Fp16Ops_l480_18 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_18)) && ($signed(_zz_when_Fp16Ops_l492_18) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_18 = (($signed(_zz_when_Fp16Ops_l492_18) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_18)));
  assign _zz_result_raw_reg_2_3 = {8'h0,_zz_result_raw_reg_2_2};
  assign _zz_result_raw_reg_2_4 = (_zz__zz_result_raw_reg_2_4 - 5'h02);
  assign _zz_result_raw_reg_2_5 = (_zz_result_raw_reg_2_3 >>> _zz_result_raw_reg_2_4);
  always @(*) begin
    if(when_Fp16Ops_l480_18) begin
      _zz_result_raw_reg_2_6 = _zz_result_raw_reg_2_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_18) begin
        _zz_result_raw_reg_2_6 = _zz_result_raw_reg_2_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_18) begin
          _zz_result_raw_reg_2_6 = 10'h0;
        end else begin
          _zz_result_raw_reg_2_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_18) begin
      _zz_result_raw_reg_2_7 = _zz_result_raw_reg_2_2[12];
    end else begin
      if(when_Fp16Ops_l486_18) begin
        _zz_result_raw_reg_2_7 = _zz_result_raw_reg_2_5[1];
      end else begin
        if(when_Fp16Ops_l492_18) begin
          _zz_result_raw_reg_2_7 = 1'b0;
        end else begin
          _zz_result_raw_reg_2_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_18) begin
      _zz_result_raw_reg_2_8 = _zz_result_raw_reg_2_2[11];
    end else begin
      if(when_Fp16Ops_l486_18) begin
        _zz_result_raw_reg_2_8 = _zz_result_raw_reg_2_5[0];
      end else begin
        if(when_Fp16Ops_l492_18) begin
          _zz_result_raw_reg_2_8 = 1'b0;
        end else begin
          _zz_result_raw_reg_2_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_18) begin
      _zz_result_raw_reg_2_9 = (|_zz_result_raw_reg_2_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_18) begin
        _zz_result_raw_reg_2_9 = (|(_zz_result_raw_reg_2_3 & _zz__zz_result_raw_reg_2_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_18) begin
          _zz_result_raw_reg_2_9 = 1'b0;
        end else begin
          _zz_result_raw_reg_2_9 = (|_zz_result_raw_reg_2_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_18) begin
      _zz_when_Fp16Ops_l518_126 = _zz_when_Fp16Ops_l492_18;
    end else begin
      if(when_Fp16Ops_l486_18) begin
        _zz_when_Fp16Ops_l518_126 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_18) begin
          _zz_when_Fp16Ops_l518_126 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_126 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_raw_reg_2_10 = (_zz__zz_result_raw_reg_2_10 + _zz__zz_result_raw_reg_2_10_1);
  assign _zz_when_Fp16Ops_l518_127 = _zz_result_raw_reg_2_10[10];
  assign _zz_when_Fp16Ops_l518_128 = ($signed(_zz_when_Fp16Ops_l518_126) + $signed(_zz__zz_when_Fp16Ops_l518_128));
  assign _zz_result_raw_reg_2_11 = (_zz_when_Fp16Ops_l518_127 ? 10'h0 : _zz_result_raw_reg_2_10[9 : 0]);
  assign when_Fp16Ops_l515_18 = ((accum_fp_2[30 : 23] == 8'hff) && (accum_fp_2[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_18) begin
      _zz_result_raw_reg_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_18) begin
        _zz_result_raw_reg_2 = {{_zz_result_raw_reg_2_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_18) begin
          _zz_result_raw_reg_2 = {_zz_result_raw_reg_2_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518_18) begin
            _zz_result_raw_reg_2 = {{_zz_result_raw_reg_2_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_18) begin
              _zz_result_raw_reg_2 = {{_zz_result_raw_reg_2_1,5'h0},_zz_result_raw_reg_2_11};
            end else begin
              if(when_Fp16Ops_l520_18) begin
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

  assign when_Fp16Ops_l516_18 = ((accum_fp_2[30 : 23] == 8'hff) && (accum_fp_2[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_18 = (accum_fp_2[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_18 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_128));
  assign when_Fp16Ops_l519_18 = ($signed(_zz_when_Fp16Ops_l518_128) == $signed(10'h0));
  assign when_Fp16Ops_l520_18 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_128));
  assign when_MacArrayV2_l311_3 = (lat_mode == MODE_FP16);
  assign _zz_result_raw_reg_3_1 = accum_fp_3[31];
  assign _zz_result_raw_reg_3_2 = {1'b1,accum_fp_3[22 : 0]};
  assign _zz_when_Fp16Ops_l492_19 = ($signed(_zz__zz_when_Fp16Ops_l492_19) - $signed(10'h070));
  assign when_Fp16Ops_l492_19 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_19));
  assign when_Fp16Ops_l480_19 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_19)) && ($signed(_zz_when_Fp16Ops_l492_19) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_19 = (($signed(_zz_when_Fp16Ops_l492_19) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_19)));
  assign _zz_result_raw_reg_3_3 = {8'h0,_zz_result_raw_reg_3_2};
  assign _zz_result_raw_reg_3_4 = (_zz__zz_result_raw_reg_3_4 - 5'h02);
  assign _zz_result_raw_reg_3_5 = (_zz_result_raw_reg_3_3 >>> _zz_result_raw_reg_3_4);
  always @(*) begin
    if(when_Fp16Ops_l480_19) begin
      _zz_result_raw_reg_3_6 = _zz_result_raw_reg_3_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_19) begin
        _zz_result_raw_reg_3_6 = _zz_result_raw_reg_3_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_19) begin
          _zz_result_raw_reg_3_6 = 10'h0;
        end else begin
          _zz_result_raw_reg_3_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_19) begin
      _zz_result_raw_reg_3_7 = _zz_result_raw_reg_3_2[12];
    end else begin
      if(when_Fp16Ops_l486_19) begin
        _zz_result_raw_reg_3_7 = _zz_result_raw_reg_3_5[1];
      end else begin
        if(when_Fp16Ops_l492_19) begin
          _zz_result_raw_reg_3_7 = 1'b0;
        end else begin
          _zz_result_raw_reg_3_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_19) begin
      _zz_result_raw_reg_3_8 = _zz_result_raw_reg_3_2[11];
    end else begin
      if(when_Fp16Ops_l486_19) begin
        _zz_result_raw_reg_3_8 = _zz_result_raw_reg_3_5[0];
      end else begin
        if(when_Fp16Ops_l492_19) begin
          _zz_result_raw_reg_3_8 = 1'b0;
        end else begin
          _zz_result_raw_reg_3_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_19) begin
      _zz_result_raw_reg_3_9 = (|_zz_result_raw_reg_3_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_19) begin
        _zz_result_raw_reg_3_9 = (|(_zz_result_raw_reg_3_3 & _zz__zz_result_raw_reg_3_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_19) begin
          _zz_result_raw_reg_3_9 = 1'b0;
        end else begin
          _zz_result_raw_reg_3_9 = (|_zz_result_raw_reg_3_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_19) begin
      _zz_when_Fp16Ops_l518_129 = _zz_when_Fp16Ops_l492_19;
    end else begin
      if(when_Fp16Ops_l486_19) begin
        _zz_when_Fp16Ops_l518_129 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_19) begin
          _zz_when_Fp16Ops_l518_129 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_129 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_raw_reg_3_10 = (_zz__zz_result_raw_reg_3_10 + _zz__zz_result_raw_reg_3_10_1);
  assign _zz_when_Fp16Ops_l518_130 = _zz_result_raw_reg_3_10[10];
  assign _zz_when_Fp16Ops_l518_131 = ($signed(_zz_when_Fp16Ops_l518_129) + $signed(_zz__zz_when_Fp16Ops_l518_131));
  assign _zz_result_raw_reg_3_11 = (_zz_when_Fp16Ops_l518_130 ? 10'h0 : _zz_result_raw_reg_3_10[9 : 0]);
  assign when_Fp16Ops_l515_19 = ((accum_fp_3[30 : 23] == 8'hff) && (accum_fp_3[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_19) begin
      _zz_result_raw_reg_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_19) begin
        _zz_result_raw_reg_3 = {{_zz_result_raw_reg_3_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_19) begin
          _zz_result_raw_reg_3 = {_zz_result_raw_reg_3_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518_19) begin
            _zz_result_raw_reg_3 = {{_zz_result_raw_reg_3_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_19) begin
              _zz_result_raw_reg_3 = {{_zz_result_raw_reg_3_1,5'h0},_zz_result_raw_reg_3_11};
            end else begin
              if(when_Fp16Ops_l520_19) begin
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

  assign when_Fp16Ops_l516_19 = ((accum_fp_3[30 : 23] == 8'hff) && (accum_fp_3[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_19 = (accum_fp_3[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_19 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_131));
  assign when_Fp16Ops_l519_19 = ($signed(_zz_when_Fp16Ops_l518_131) == $signed(10'h0));
  assign when_Fp16Ops_l520_19 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_131));
  assign when_MacArrayV2_l311_4 = (lat_mode == MODE_FP16);
  assign _zz_result_raw_reg_4_1 = accum_fp_4[31];
  assign _zz_result_raw_reg_4_2 = {1'b1,accum_fp_4[22 : 0]};
  assign _zz_when_Fp16Ops_l492_20 = ($signed(_zz__zz_when_Fp16Ops_l492_20) - $signed(10'h070));
  assign when_Fp16Ops_l492_20 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_20));
  assign when_Fp16Ops_l480_20 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_20)) && ($signed(_zz_when_Fp16Ops_l492_20) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_20 = (($signed(_zz_when_Fp16Ops_l492_20) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_20)));
  assign _zz_result_raw_reg_4_3 = {8'h0,_zz_result_raw_reg_4_2};
  assign _zz_result_raw_reg_4_4 = (_zz__zz_result_raw_reg_4_4 - 5'h02);
  assign _zz_result_raw_reg_4_5 = (_zz_result_raw_reg_4_3 >>> _zz_result_raw_reg_4_4);
  always @(*) begin
    if(when_Fp16Ops_l480_20) begin
      _zz_result_raw_reg_4_6 = _zz_result_raw_reg_4_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_20) begin
        _zz_result_raw_reg_4_6 = _zz_result_raw_reg_4_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_20) begin
          _zz_result_raw_reg_4_6 = 10'h0;
        end else begin
          _zz_result_raw_reg_4_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_20) begin
      _zz_result_raw_reg_4_7 = _zz_result_raw_reg_4_2[12];
    end else begin
      if(when_Fp16Ops_l486_20) begin
        _zz_result_raw_reg_4_7 = _zz_result_raw_reg_4_5[1];
      end else begin
        if(when_Fp16Ops_l492_20) begin
          _zz_result_raw_reg_4_7 = 1'b0;
        end else begin
          _zz_result_raw_reg_4_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_20) begin
      _zz_result_raw_reg_4_8 = _zz_result_raw_reg_4_2[11];
    end else begin
      if(when_Fp16Ops_l486_20) begin
        _zz_result_raw_reg_4_8 = _zz_result_raw_reg_4_5[0];
      end else begin
        if(when_Fp16Ops_l492_20) begin
          _zz_result_raw_reg_4_8 = 1'b0;
        end else begin
          _zz_result_raw_reg_4_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_20) begin
      _zz_result_raw_reg_4_9 = (|_zz_result_raw_reg_4_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_20) begin
        _zz_result_raw_reg_4_9 = (|(_zz_result_raw_reg_4_3 & _zz__zz_result_raw_reg_4_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_20) begin
          _zz_result_raw_reg_4_9 = 1'b0;
        end else begin
          _zz_result_raw_reg_4_9 = (|_zz_result_raw_reg_4_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_20) begin
      _zz_when_Fp16Ops_l518_132 = _zz_when_Fp16Ops_l492_20;
    end else begin
      if(when_Fp16Ops_l486_20) begin
        _zz_when_Fp16Ops_l518_132 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_20) begin
          _zz_when_Fp16Ops_l518_132 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_132 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_raw_reg_4_10 = (_zz__zz_result_raw_reg_4_10 + _zz__zz_result_raw_reg_4_10_1);
  assign _zz_when_Fp16Ops_l518_133 = _zz_result_raw_reg_4_10[10];
  assign _zz_when_Fp16Ops_l518_134 = ($signed(_zz_when_Fp16Ops_l518_132) + $signed(_zz__zz_when_Fp16Ops_l518_134));
  assign _zz_result_raw_reg_4_11 = (_zz_when_Fp16Ops_l518_133 ? 10'h0 : _zz_result_raw_reg_4_10[9 : 0]);
  assign when_Fp16Ops_l515_20 = ((accum_fp_4[30 : 23] == 8'hff) && (accum_fp_4[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_20) begin
      _zz_result_raw_reg_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_20) begin
        _zz_result_raw_reg_4 = {{_zz_result_raw_reg_4_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_20) begin
          _zz_result_raw_reg_4 = {_zz_result_raw_reg_4_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518_20) begin
            _zz_result_raw_reg_4 = {{_zz_result_raw_reg_4_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_20) begin
              _zz_result_raw_reg_4 = {{_zz_result_raw_reg_4_1,5'h0},_zz_result_raw_reg_4_11};
            end else begin
              if(when_Fp16Ops_l520_20) begin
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

  assign when_Fp16Ops_l516_20 = ((accum_fp_4[30 : 23] == 8'hff) && (accum_fp_4[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_20 = (accum_fp_4[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_20 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_134));
  assign when_Fp16Ops_l519_20 = ($signed(_zz_when_Fp16Ops_l518_134) == $signed(10'h0));
  assign when_Fp16Ops_l520_20 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_134));
  assign when_MacArrayV2_l311_5 = (lat_mode == MODE_FP16);
  assign _zz_result_raw_reg_5_1 = accum_fp_5[31];
  assign _zz_result_raw_reg_5_2 = {1'b1,accum_fp_5[22 : 0]};
  assign _zz_when_Fp16Ops_l492_21 = ($signed(_zz__zz_when_Fp16Ops_l492_21) - $signed(10'h070));
  assign when_Fp16Ops_l492_21 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_21));
  assign when_Fp16Ops_l480_21 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_21)) && ($signed(_zz_when_Fp16Ops_l492_21) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_21 = (($signed(_zz_when_Fp16Ops_l492_21) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_21)));
  assign _zz_result_raw_reg_5_3 = {8'h0,_zz_result_raw_reg_5_2};
  assign _zz_result_raw_reg_5_4 = (_zz__zz_result_raw_reg_5_4 - 5'h02);
  assign _zz_result_raw_reg_5_5 = (_zz_result_raw_reg_5_3 >>> _zz_result_raw_reg_5_4);
  always @(*) begin
    if(when_Fp16Ops_l480_21) begin
      _zz_result_raw_reg_5_6 = _zz_result_raw_reg_5_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_21) begin
        _zz_result_raw_reg_5_6 = _zz_result_raw_reg_5_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_21) begin
          _zz_result_raw_reg_5_6 = 10'h0;
        end else begin
          _zz_result_raw_reg_5_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_21) begin
      _zz_result_raw_reg_5_7 = _zz_result_raw_reg_5_2[12];
    end else begin
      if(when_Fp16Ops_l486_21) begin
        _zz_result_raw_reg_5_7 = _zz_result_raw_reg_5_5[1];
      end else begin
        if(when_Fp16Ops_l492_21) begin
          _zz_result_raw_reg_5_7 = 1'b0;
        end else begin
          _zz_result_raw_reg_5_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_21) begin
      _zz_result_raw_reg_5_8 = _zz_result_raw_reg_5_2[11];
    end else begin
      if(when_Fp16Ops_l486_21) begin
        _zz_result_raw_reg_5_8 = _zz_result_raw_reg_5_5[0];
      end else begin
        if(when_Fp16Ops_l492_21) begin
          _zz_result_raw_reg_5_8 = 1'b0;
        end else begin
          _zz_result_raw_reg_5_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_21) begin
      _zz_result_raw_reg_5_9 = (|_zz_result_raw_reg_5_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_21) begin
        _zz_result_raw_reg_5_9 = (|(_zz_result_raw_reg_5_3 & _zz__zz_result_raw_reg_5_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_21) begin
          _zz_result_raw_reg_5_9 = 1'b0;
        end else begin
          _zz_result_raw_reg_5_9 = (|_zz_result_raw_reg_5_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_21) begin
      _zz_when_Fp16Ops_l518_135 = _zz_when_Fp16Ops_l492_21;
    end else begin
      if(when_Fp16Ops_l486_21) begin
        _zz_when_Fp16Ops_l518_135 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_21) begin
          _zz_when_Fp16Ops_l518_135 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_135 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_raw_reg_5_10 = (_zz__zz_result_raw_reg_5_10 + _zz__zz_result_raw_reg_5_10_1);
  assign _zz_when_Fp16Ops_l518_136 = _zz_result_raw_reg_5_10[10];
  assign _zz_when_Fp16Ops_l518_137 = ($signed(_zz_when_Fp16Ops_l518_135) + $signed(_zz__zz_when_Fp16Ops_l518_137));
  assign _zz_result_raw_reg_5_11 = (_zz_when_Fp16Ops_l518_136 ? 10'h0 : _zz_result_raw_reg_5_10[9 : 0]);
  assign when_Fp16Ops_l515_21 = ((accum_fp_5[30 : 23] == 8'hff) && (accum_fp_5[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_21) begin
      _zz_result_raw_reg_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_21) begin
        _zz_result_raw_reg_5 = {{_zz_result_raw_reg_5_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_21) begin
          _zz_result_raw_reg_5 = {_zz_result_raw_reg_5_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518_21) begin
            _zz_result_raw_reg_5 = {{_zz_result_raw_reg_5_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_21) begin
              _zz_result_raw_reg_5 = {{_zz_result_raw_reg_5_1,5'h0},_zz_result_raw_reg_5_11};
            end else begin
              if(when_Fp16Ops_l520_21) begin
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

  assign when_Fp16Ops_l516_21 = ((accum_fp_5[30 : 23] == 8'hff) && (accum_fp_5[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_21 = (accum_fp_5[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_21 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_137));
  assign when_Fp16Ops_l519_21 = ($signed(_zz_when_Fp16Ops_l518_137) == $signed(10'h0));
  assign when_Fp16Ops_l520_21 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_137));
  assign when_MacArrayV2_l311_6 = (lat_mode == MODE_FP16);
  assign _zz_result_raw_reg_6_1 = accum_fp_6[31];
  assign _zz_result_raw_reg_6_2 = {1'b1,accum_fp_6[22 : 0]};
  assign _zz_when_Fp16Ops_l492_22 = ($signed(_zz__zz_when_Fp16Ops_l492_22) - $signed(10'h070));
  assign when_Fp16Ops_l492_22 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_22));
  assign when_Fp16Ops_l480_22 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_22)) && ($signed(_zz_when_Fp16Ops_l492_22) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_22 = (($signed(_zz_when_Fp16Ops_l492_22) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_22)));
  assign _zz_result_raw_reg_6_3 = {8'h0,_zz_result_raw_reg_6_2};
  assign _zz_result_raw_reg_6_4 = (_zz__zz_result_raw_reg_6_4 - 5'h02);
  assign _zz_result_raw_reg_6_5 = (_zz_result_raw_reg_6_3 >>> _zz_result_raw_reg_6_4);
  always @(*) begin
    if(when_Fp16Ops_l480_22) begin
      _zz_result_raw_reg_6_6 = _zz_result_raw_reg_6_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_22) begin
        _zz_result_raw_reg_6_6 = _zz_result_raw_reg_6_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_22) begin
          _zz_result_raw_reg_6_6 = 10'h0;
        end else begin
          _zz_result_raw_reg_6_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_22) begin
      _zz_result_raw_reg_6_7 = _zz_result_raw_reg_6_2[12];
    end else begin
      if(when_Fp16Ops_l486_22) begin
        _zz_result_raw_reg_6_7 = _zz_result_raw_reg_6_5[1];
      end else begin
        if(when_Fp16Ops_l492_22) begin
          _zz_result_raw_reg_6_7 = 1'b0;
        end else begin
          _zz_result_raw_reg_6_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_22) begin
      _zz_result_raw_reg_6_8 = _zz_result_raw_reg_6_2[11];
    end else begin
      if(when_Fp16Ops_l486_22) begin
        _zz_result_raw_reg_6_8 = _zz_result_raw_reg_6_5[0];
      end else begin
        if(when_Fp16Ops_l492_22) begin
          _zz_result_raw_reg_6_8 = 1'b0;
        end else begin
          _zz_result_raw_reg_6_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_22) begin
      _zz_result_raw_reg_6_9 = (|_zz_result_raw_reg_6_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_22) begin
        _zz_result_raw_reg_6_9 = (|(_zz_result_raw_reg_6_3 & _zz__zz_result_raw_reg_6_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_22) begin
          _zz_result_raw_reg_6_9 = 1'b0;
        end else begin
          _zz_result_raw_reg_6_9 = (|_zz_result_raw_reg_6_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_22) begin
      _zz_when_Fp16Ops_l518_138 = _zz_when_Fp16Ops_l492_22;
    end else begin
      if(when_Fp16Ops_l486_22) begin
        _zz_when_Fp16Ops_l518_138 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_22) begin
          _zz_when_Fp16Ops_l518_138 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_138 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_raw_reg_6_10 = (_zz__zz_result_raw_reg_6_10 + _zz__zz_result_raw_reg_6_10_1);
  assign _zz_when_Fp16Ops_l518_139 = _zz_result_raw_reg_6_10[10];
  assign _zz_when_Fp16Ops_l518_140 = ($signed(_zz_when_Fp16Ops_l518_138) + $signed(_zz__zz_when_Fp16Ops_l518_140));
  assign _zz_result_raw_reg_6_11 = (_zz_when_Fp16Ops_l518_139 ? 10'h0 : _zz_result_raw_reg_6_10[9 : 0]);
  assign when_Fp16Ops_l515_22 = ((accum_fp_6[30 : 23] == 8'hff) && (accum_fp_6[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_22) begin
      _zz_result_raw_reg_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_22) begin
        _zz_result_raw_reg_6 = {{_zz_result_raw_reg_6_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_22) begin
          _zz_result_raw_reg_6 = {_zz_result_raw_reg_6_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518_22) begin
            _zz_result_raw_reg_6 = {{_zz_result_raw_reg_6_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_22) begin
              _zz_result_raw_reg_6 = {{_zz_result_raw_reg_6_1,5'h0},_zz_result_raw_reg_6_11};
            end else begin
              if(when_Fp16Ops_l520_22) begin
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

  assign when_Fp16Ops_l516_22 = ((accum_fp_6[30 : 23] == 8'hff) && (accum_fp_6[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_22 = (accum_fp_6[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_22 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_140));
  assign when_Fp16Ops_l519_22 = ($signed(_zz_when_Fp16Ops_l518_140) == $signed(10'h0));
  assign when_Fp16Ops_l520_22 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_140));
  assign when_MacArrayV2_l311_7 = (lat_mode == MODE_FP16);
  assign _zz_result_raw_reg_7_1 = accum_fp_7[31];
  assign _zz_result_raw_reg_7_2 = {1'b1,accum_fp_7[22 : 0]};
  assign _zz_when_Fp16Ops_l492_23 = ($signed(_zz__zz_when_Fp16Ops_l492_23) - $signed(10'h070));
  assign when_Fp16Ops_l492_23 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_23));
  assign when_Fp16Ops_l480_23 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_23)) && ($signed(_zz_when_Fp16Ops_l492_23) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_23 = (($signed(_zz_when_Fp16Ops_l492_23) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_23)));
  assign _zz_result_raw_reg_7_3 = {8'h0,_zz_result_raw_reg_7_2};
  assign _zz_result_raw_reg_7_4 = (_zz__zz_result_raw_reg_7_4 - 5'h02);
  assign _zz_result_raw_reg_7_5 = (_zz_result_raw_reg_7_3 >>> _zz_result_raw_reg_7_4);
  always @(*) begin
    if(when_Fp16Ops_l480_23) begin
      _zz_result_raw_reg_7_6 = _zz_result_raw_reg_7_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_23) begin
        _zz_result_raw_reg_7_6 = _zz_result_raw_reg_7_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_23) begin
          _zz_result_raw_reg_7_6 = 10'h0;
        end else begin
          _zz_result_raw_reg_7_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_23) begin
      _zz_result_raw_reg_7_7 = _zz_result_raw_reg_7_2[12];
    end else begin
      if(when_Fp16Ops_l486_23) begin
        _zz_result_raw_reg_7_7 = _zz_result_raw_reg_7_5[1];
      end else begin
        if(when_Fp16Ops_l492_23) begin
          _zz_result_raw_reg_7_7 = 1'b0;
        end else begin
          _zz_result_raw_reg_7_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_23) begin
      _zz_result_raw_reg_7_8 = _zz_result_raw_reg_7_2[11];
    end else begin
      if(when_Fp16Ops_l486_23) begin
        _zz_result_raw_reg_7_8 = _zz_result_raw_reg_7_5[0];
      end else begin
        if(when_Fp16Ops_l492_23) begin
          _zz_result_raw_reg_7_8 = 1'b0;
        end else begin
          _zz_result_raw_reg_7_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_23) begin
      _zz_result_raw_reg_7_9 = (|_zz_result_raw_reg_7_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_23) begin
        _zz_result_raw_reg_7_9 = (|(_zz_result_raw_reg_7_3 & _zz__zz_result_raw_reg_7_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_23) begin
          _zz_result_raw_reg_7_9 = 1'b0;
        end else begin
          _zz_result_raw_reg_7_9 = (|_zz_result_raw_reg_7_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_23) begin
      _zz_when_Fp16Ops_l518_141 = _zz_when_Fp16Ops_l492_23;
    end else begin
      if(when_Fp16Ops_l486_23) begin
        _zz_when_Fp16Ops_l518_141 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_23) begin
          _zz_when_Fp16Ops_l518_141 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_141 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_raw_reg_7_10 = (_zz__zz_result_raw_reg_7_10 + _zz__zz_result_raw_reg_7_10_1);
  assign _zz_when_Fp16Ops_l518_142 = _zz_result_raw_reg_7_10[10];
  assign _zz_when_Fp16Ops_l518_143 = ($signed(_zz_when_Fp16Ops_l518_141) + $signed(_zz__zz_when_Fp16Ops_l518_143));
  assign _zz_result_raw_reg_7_11 = (_zz_when_Fp16Ops_l518_142 ? 10'h0 : _zz_result_raw_reg_7_10[9 : 0]);
  assign when_Fp16Ops_l515_23 = ((accum_fp_7[30 : 23] == 8'hff) && (accum_fp_7[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_23) begin
      _zz_result_raw_reg_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_23) begin
        _zz_result_raw_reg_7 = {{_zz_result_raw_reg_7_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_23) begin
          _zz_result_raw_reg_7 = {_zz_result_raw_reg_7_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518_23) begin
            _zz_result_raw_reg_7 = {{_zz_result_raw_reg_7_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_23) begin
              _zz_result_raw_reg_7 = {{_zz_result_raw_reg_7_1,5'h0},_zz_result_raw_reg_7_11};
            end else begin
              if(when_Fp16Ops_l520_23) begin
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

  assign when_Fp16Ops_l516_23 = ((accum_fp_7[30 : 23] == 8'hff) && (accum_fp_7[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_23 = (accum_fp_7[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_23 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_143));
  assign when_Fp16Ops_l519_23 = ($signed(_zz_when_Fp16Ops_l518_143) == $signed(10'h0));
  assign when_Fp16Ops_l520_23 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_143));
  assign when_MacArrayV2_l319 = ((lat_mode == MODE_FP16) && (! lat_outmode));
  assign _zz_result_fp16_reg_0_1 = accum_fp_0[31];
  assign _zz_result_fp16_reg_0_2 = {1'b1,accum_fp_0[22 : 0]};
  assign _zz_when_Fp16Ops_l492_24 = ($signed(_zz__zz_when_Fp16Ops_l492_24) - $signed(10'h070));
  assign when_Fp16Ops_l492_24 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_24));
  assign when_Fp16Ops_l480_24 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_24)) && ($signed(_zz_when_Fp16Ops_l492_24) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_24 = (($signed(_zz_when_Fp16Ops_l492_24) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_24)));
  assign _zz_result_fp16_reg_0_3 = {8'h0,_zz_result_fp16_reg_0_2};
  assign _zz_result_fp16_reg_0_4 = (_zz__zz_result_fp16_reg_0_4 - 5'h02);
  assign _zz_result_fp16_reg_0_5 = (_zz_result_fp16_reg_0_3 >>> _zz_result_fp16_reg_0_4);
  always @(*) begin
    if(when_Fp16Ops_l480_24) begin
      _zz_result_fp16_reg_0_6 = _zz_result_fp16_reg_0_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_24) begin
        _zz_result_fp16_reg_0_6 = _zz_result_fp16_reg_0_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_24) begin
          _zz_result_fp16_reg_0_6 = 10'h0;
        end else begin
          _zz_result_fp16_reg_0_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_24) begin
      _zz_result_fp16_reg_0_7 = _zz_result_fp16_reg_0_2[12];
    end else begin
      if(when_Fp16Ops_l486_24) begin
        _zz_result_fp16_reg_0_7 = _zz_result_fp16_reg_0_5[1];
      end else begin
        if(when_Fp16Ops_l492_24) begin
          _zz_result_fp16_reg_0_7 = 1'b0;
        end else begin
          _zz_result_fp16_reg_0_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_24) begin
      _zz_result_fp16_reg_0_8 = _zz_result_fp16_reg_0_2[11];
    end else begin
      if(when_Fp16Ops_l486_24) begin
        _zz_result_fp16_reg_0_8 = _zz_result_fp16_reg_0_5[0];
      end else begin
        if(when_Fp16Ops_l492_24) begin
          _zz_result_fp16_reg_0_8 = 1'b0;
        end else begin
          _zz_result_fp16_reg_0_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_24) begin
      _zz_result_fp16_reg_0_9 = (|_zz_result_fp16_reg_0_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_24) begin
        _zz_result_fp16_reg_0_9 = (|(_zz_result_fp16_reg_0_3 & _zz__zz_result_fp16_reg_0_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_24) begin
          _zz_result_fp16_reg_0_9 = 1'b0;
        end else begin
          _zz_result_fp16_reg_0_9 = (|_zz_result_fp16_reg_0_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_24) begin
      _zz_when_Fp16Ops_l518_144 = _zz_when_Fp16Ops_l492_24;
    end else begin
      if(when_Fp16Ops_l486_24) begin
        _zz_when_Fp16Ops_l518_144 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_24) begin
          _zz_when_Fp16Ops_l518_144 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_144 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_fp16_reg_0_10 = (_zz__zz_result_fp16_reg_0_10 + _zz__zz_result_fp16_reg_0_10_1);
  assign _zz_when_Fp16Ops_l518_145 = _zz_result_fp16_reg_0_10[10];
  assign _zz_when_Fp16Ops_l518_146 = ($signed(_zz_when_Fp16Ops_l518_144) + $signed(_zz__zz_when_Fp16Ops_l518_146));
  assign _zz_result_fp16_reg_0_11 = (_zz_when_Fp16Ops_l518_145 ? 10'h0 : _zz_result_fp16_reg_0_10[9 : 0]);
  assign when_Fp16Ops_l515_24 = ((accum_fp_0[30 : 23] == 8'hff) && (accum_fp_0[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_24) begin
      _zz_result_fp16_reg_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_24) begin
        _zz_result_fp16_reg_0 = {{_zz_result_fp16_reg_0_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_24) begin
          _zz_result_fp16_reg_0 = {_zz_result_fp16_reg_0_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518_24) begin
            _zz_result_fp16_reg_0 = {{_zz_result_fp16_reg_0_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_24) begin
              _zz_result_fp16_reg_0 = {{_zz_result_fp16_reg_0_1,5'h0},_zz_result_fp16_reg_0_11};
            end else begin
              if(when_Fp16Ops_l520_24) begin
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

  assign when_Fp16Ops_l516_24 = ((accum_fp_0[30 : 23] == 8'hff) && (accum_fp_0[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_24 = (accum_fp_0[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_24 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_146));
  assign when_Fp16Ops_l519_24 = ($signed(_zz_when_Fp16Ops_l518_146) == $signed(10'h0));
  assign when_Fp16Ops_l520_24 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_146));
  assign _zz_result_fp16_reg_1_1 = accum_fp_1[31];
  assign _zz_result_fp16_reg_1_2 = {1'b1,accum_fp_1[22 : 0]};
  assign _zz_when_Fp16Ops_l492_25 = ($signed(_zz__zz_when_Fp16Ops_l492_25) - $signed(10'h070));
  assign when_Fp16Ops_l492_25 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_25));
  assign when_Fp16Ops_l480_25 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_25)) && ($signed(_zz_when_Fp16Ops_l492_25) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_25 = (($signed(_zz_when_Fp16Ops_l492_25) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_25)));
  assign _zz_result_fp16_reg_1_3 = {8'h0,_zz_result_fp16_reg_1_2};
  assign _zz_result_fp16_reg_1_4 = (_zz__zz_result_fp16_reg_1_4 - 5'h02);
  assign _zz_result_fp16_reg_1_5 = (_zz_result_fp16_reg_1_3 >>> _zz_result_fp16_reg_1_4);
  always @(*) begin
    if(when_Fp16Ops_l480_25) begin
      _zz_result_fp16_reg_1_6 = _zz_result_fp16_reg_1_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_25) begin
        _zz_result_fp16_reg_1_6 = _zz_result_fp16_reg_1_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_25) begin
          _zz_result_fp16_reg_1_6 = 10'h0;
        end else begin
          _zz_result_fp16_reg_1_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_25) begin
      _zz_result_fp16_reg_1_7 = _zz_result_fp16_reg_1_2[12];
    end else begin
      if(when_Fp16Ops_l486_25) begin
        _zz_result_fp16_reg_1_7 = _zz_result_fp16_reg_1_5[1];
      end else begin
        if(when_Fp16Ops_l492_25) begin
          _zz_result_fp16_reg_1_7 = 1'b0;
        end else begin
          _zz_result_fp16_reg_1_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_25) begin
      _zz_result_fp16_reg_1_8 = _zz_result_fp16_reg_1_2[11];
    end else begin
      if(when_Fp16Ops_l486_25) begin
        _zz_result_fp16_reg_1_8 = _zz_result_fp16_reg_1_5[0];
      end else begin
        if(when_Fp16Ops_l492_25) begin
          _zz_result_fp16_reg_1_8 = 1'b0;
        end else begin
          _zz_result_fp16_reg_1_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_25) begin
      _zz_result_fp16_reg_1_9 = (|_zz_result_fp16_reg_1_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_25) begin
        _zz_result_fp16_reg_1_9 = (|(_zz_result_fp16_reg_1_3 & _zz__zz_result_fp16_reg_1_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_25) begin
          _zz_result_fp16_reg_1_9 = 1'b0;
        end else begin
          _zz_result_fp16_reg_1_9 = (|_zz_result_fp16_reg_1_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_25) begin
      _zz_when_Fp16Ops_l518_147 = _zz_when_Fp16Ops_l492_25;
    end else begin
      if(when_Fp16Ops_l486_25) begin
        _zz_when_Fp16Ops_l518_147 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_25) begin
          _zz_when_Fp16Ops_l518_147 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_147 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_fp16_reg_1_10 = (_zz__zz_result_fp16_reg_1_10 + _zz__zz_result_fp16_reg_1_10_1);
  assign _zz_when_Fp16Ops_l518_148 = _zz_result_fp16_reg_1_10[10];
  assign _zz_when_Fp16Ops_l518_149 = ($signed(_zz_when_Fp16Ops_l518_147) + $signed(_zz__zz_when_Fp16Ops_l518_149));
  assign _zz_result_fp16_reg_1_11 = (_zz_when_Fp16Ops_l518_148 ? 10'h0 : _zz_result_fp16_reg_1_10[9 : 0]);
  assign when_Fp16Ops_l515_25 = ((accum_fp_1[30 : 23] == 8'hff) && (accum_fp_1[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_25) begin
      _zz_result_fp16_reg_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_25) begin
        _zz_result_fp16_reg_1 = {{_zz_result_fp16_reg_1_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_25) begin
          _zz_result_fp16_reg_1 = {_zz_result_fp16_reg_1_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518_25) begin
            _zz_result_fp16_reg_1 = {{_zz_result_fp16_reg_1_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_25) begin
              _zz_result_fp16_reg_1 = {{_zz_result_fp16_reg_1_1,5'h0},_zz_result_fp16_reg_1_11};
            end else begin
              if(when_Fp16Ops_l520_25) begin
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

  assign when_Fp16Ops_l516_25 = ((accum_fp_1[30 : 23] == 8'hff) && (accum_fp_1[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_25 = (accum_fp_1[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_25 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_149));
  assign when_Fp16Ops_l519_25 = ($signed(_zz_when_Fp16Ops_l518_149) == $signed(10'h0));
  assign when_Fp16Ops_l520_25 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_149));
  assign _zz_result_fp16_reg_2_1 = accum_fp_2[31];
  assign _zz_result_fp16_reg_2_2 = {1'b1,accum_fp_2[22 : 0]};
  assign _zz_when_Fp16Ops_l492_26 = ($signed(_zz__zz_when_Fp16Ops_l492_26) - $signed(10'h070));
  assign when_Fp16Ops_l492_26 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_26));
  assign when_Fp16Ops_l480_26 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_26)) && ($signed(_zz_when_Fp16Ops_l492_26) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_26 = (($signed(_zz_when_Fp16Ops_l492_26) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_26)));
  assign _zz_result_fp16_reg_2_3 = {8'h0,_zz_result_fp16_reg_2_2};
  assign _zz_result_fp16_reg_2_4 = (_zz__zz_result_fp16_reg_2_4 - 5'h02);
  assign _zz_result_fp16_reg_2_5 = (_zz_result_fp16_reg_2_3 >>> _zz_result_fp16_reg_2_4);
  always @(*) begin
    if(when_Fp16Ops_l480_26) begin
      _zz_result_fp16_reg_2_6 = _zz_result_fp16_reg_2_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_26) begin
        _zz_result_fp16_reg_2_6 = _zz_result_fp16_reg_2_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_26) begin
          _zz_result_fp16_reg_2_6 = 10'h0;
        end else begin
          _zz_result_fp16_reg_2_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_26) begin
      _zz_result_fp16_reg_2_7 = _zz_result_fp16_reg_2_2[12];
    end else begin
      if(when_Fp16Ops_l486_26) begin
        _zz_result_fp16_reg_2_7 = _zz_result_fp16_reg_2_5[1];
      end else begin
        if(when_Fp16Ops_l492_26) begin
          _zz_result_fp16_reg_2_7 = 1'b0;
        end else begin
          _zz_result_fp16_reg_2_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_26) begin
      _zz_result_fp16_reg_2_8 = _zz_result_fp16_reg_2_2[11];
    end else begin
      if(when_Fp16Ops_l486_26) begin
        _zz_result_fp16_reg_2_8 = _zz_result_fp16_reg_2_5[0];
      end else begin
        if(when_Fp16Ops_l492_26) begin
          _zz_result_fp16_reg_2_8 = 1'b0;
        end else begin
          _zz_result_fp16_reg_2_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_26) begin
      _zz_result_fp16_reg_2_9 = (|_zz_result_fp16_reg_2_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_26) begin
        _zz_result_fp16_reg_2_9 = (|(_zz_result_fp16_reg_2_3 & _zz__zz_result_fp16_reg_2_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_26) begin
          _zz_result_fp16_reg_2_9 = 1'b0;
        end else begin
          _zz_result_fp16_reg_2_9 = (|_zz_result_fp16_reg_2_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_26) begin
      _zz_when_Fp16Ops_l518_150 = _zz_when_Fp16Ops_l492_26;
    end else begin
      if(when_Fp16Ops_l486_26) begin
        _zz_when_Fp16Ops_l518_150 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_26) begin
          _zz_when_Fp16Ops_l518_150 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_150 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_fp16_reg_2_10 = (_zz__zz_result_fp16_reg_2_10 + _zz__zz_result_fp16_reg_2_10_1);
  assign _zz_when_Fp16Ops_l518_151 = _zz_result_fp16_reg_2_10[10];
  assign _zz_when_Fp16Ops_l518_152 = ($signed(_zz_when_Fp16Ops_l518_150) + $signed(_zz__zz_when_Fp16Ops_l518_152));
  assign _zz_result_fp16_reg_2_11 = (_zz_when_Fp16Ops_l518_151 ? 10'h0 : _zz_result_fp16_reg_2_10[9 : 0]);
  assign when_Fp16Ops_l515_26 = ((accum_fp_2[30 : 23] == 8'hff) && (accum_fp_2[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_26) begin
      _zz_result_fp16_reg_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_26) begin
        _zz_result_fp16_reg_2 = {{_zz_result_fp16_reg_2_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_26) begin
          _zz_result_fp16_reg_2 = {_zz_result_fp16_reg_2_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518_26) begin
            _zz_result_fp16_reg_2 = {{_zz_result_fp16_reg_2_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_26) begin
              _zz_result_fp16_reg_2 = {{_zz_result_fp16_reg_2_1,5'h0},_zz_result_fp16_reg_2_11};
            end else begin
              if(when_Fp16Ops_l520_26) begin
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

  assign when_Fp16Ops_l516_26 = ((accum_fp_2[30 : 23] == 8'hff) && (accum_fp_2[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_26 = (accum_fp_2[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_26 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_152));
  assign when_Fp16Ops_l519_26 = ($signed(_zz_when_Fp16Ops_l518_152) == $signed(10'h0));
  assign when_Fp16Ops_l520_26 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_152));
  assign _zz_result_fp16_reg_3_1 = accum_fp_3[31];
  assign _zz_result_fp16_reg_3_2 = {1'b1,accum_fp_3[22 : 0]};
  assign _zz_when_Fp16Ops_l492_27 = ($signed(_zz__zz_when_Fp16Ops_l492_27) - $signed(10'h070));
  assign when_Fp16Ops_l492_27 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_27));
  assign when_Fp16Ops_l480_27 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_27)) && ($signed(_zz_when_Fp16Ops_l492_27) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_27 = (($signed(_zz_when_Fp16Ops_l492_27) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_27)));
  assign _zz_result_fp16_reg_3_3 = {8'h0,_zz_result_fp16_reg_3_2};
  assign _zz_result_fp16_reg_3_4 = (_zz__zz_result_fp16_reg_3_4 - 5'h02);
  assign _zz_result_fp16_reg_3_5 = (_zz_result_fp16_reg_3_3 >>> _zz_result_fp16_reg_3_4);
  always @(*) begin
    if(when_Fp16Ops_l480_27) begin
      _zz_result_fp16_reg_3_6 = _zz_result_fp16_reg_3_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_27) begin
        _zz_result_fp16_reg_3_6 = _zz_result_fp16_reg_3_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_27) begin
          _zz_result_fp16_reg_3_6 = 10'h0;
        end else begin
          _zz_result_fp16_reg_3_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_27) begin
      _zz_result_fp16_reg_3_7 = _zz_result_fp16_reg_3_2[12];
    end else begin
      if(when_Fp16Ops_l486_27) begin
        _zz_result_fp16_reg_3_7 = _zz_result_fp16_reg_3_5[1];
      end else begin
        if(when_Fp16Ops_l492_27) begin
          _zz_result_fp16_reg_3_7 = 1'b0;
        end else begin
          _zz_result_fp16_reg_3_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_27) begin
      _zz_result_fp16_reg_3_8 = _zz_result_fp16_reg_3_2[11];
    end else begin
      if(when_Fp16Ops_l486_27) begin
        _zz_result_fp16_reg_3_8 = _zz_result_fp16_reg_3_5[0];
      end else begin
        if(when_Fp16Ops_l492_27) begin
          _zz_result_fp16_reg_3_8 = 1'b0;
        end else begin
          _zz_result_fp16_reg_3_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_27) begin
      _zz_result_fp16_reg_3_9 = (|_zz_result_fp16_reg_3_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_27) begin
        _zz_result_fp16_reg_3_9 = (|(_zz_result_fp16_reg_3_3 & _zz__zz_result_fp16_reg_3_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_27) begin
          _zz_result_fp16_reg_3_9 = 1'b0;
        end else begin
          _zz_result_fp16_reg_3_9 = (|_zz_result_fp16_reg_3_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_27) begin
      _zz_when_Fp16Ops_l518_153 = _zz_when_Fp16Ops_l492_27;
    end else begin
      if(when_Fp16Ops_l486_27) begin
        _zz_when_Fp16Ops_l518_153 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_27) begin
          _zz_when_Fp16Ops_l518_153 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_153 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_fp16_reg_3_10 = (_zz__zz_result_fp16_reg_3_10 + _zz__zz_result_fp16_reg_3_10_1);
  assign _zz_when_Fp16Ops_l518_154 = _zz_result_fp16_reg_3_10[10];
  assign _zz_when_Fp16Ops_l518_155 = ($signed(_zz_when_Fp16Ops_l518_153) + $signed(_zz__zz_when_Fp16Ops_l518_155));
  assign _zz_result_fp16_reg_3_11 = (_zz_when_Fp16Ops_l518_154 ? 10'h0 : _zz_result_fp16_reg_3_10[9 : 0]);
  assign when_Fp16Ops_l515_27 = ((accum_fp_3[30 : 23] == 8'hff) && (accum_fp_3[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_27) begin
      _zz_result_fp16_reg_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_27) begin
        _zz_result_fp16_reg_3 = {{_zz_result_fp16_reg_3_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_27) begin
          _zz_result_fp16_reg_3 = {_zz_result_fp16_reg_3_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518_27) begin
            _zz_result_fp16_reg_3 = {{_zz_result_fp16_reg_3_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_27) begin
              _zz_result_fp16_reg_3 = {{_zz_result_fp16_reg_3_1,5'h0},_zz_result_fp16_reg_3_11};
            end else begin
              if(when_Fp16Ops_l520_27) begin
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

  assign when_Fp16Ops_l516_27 = ((accum_fp_3[30 : 23] == 8'hff) && (accum_fp_3[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_27 = (accum_fp_3[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_27 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_155));
  assign when_Fp16Ops_l519_27 = ($signed(_zz_when_Fp16Ops_l518_155) == $signed(10'h0));
  assign when_Fp16Ops_l520_27 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_155));
  assign _zz_result_fp16_reg_4_1 = accum_fp_4[31];
  assign _zz_result_fp16_reg_4_2 = {1'b1,accum_fp_4[22 : 0]};
  assign _zz_when_Fp16Ops_l492_28 = ($signed(_zz__zz_when_Fp16Ops_l492_28) - $signed(10'h070));
  assign when_Fp16Ops_l492_28 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_28));
  assign when_Fp16Ops_l480_28 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_28)) && ($signed(_zz_when_Fp16Ops_l492_28) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_28 = (($signed(_zz_when_Fp16Ops_l492_28) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_28)));
  assign _zz_result_fp16_reg_4_3 = {8'h0,_zz_result_fp16_reg_4_2};
  assign _zz_result_fp16_reg_4_4 = (_zz__zz_result_fp16_reg_4_4 - 5'h02);
  assign _zz_result_fp16_reg_4_5 = (_zz_result_fp16_reg_4_3 >>> _zz_result_fp16_reg_4_4);
  always @(*) begin
    if(when_Fp16Ops_l480_28) begin
      _zz_result_fp16_reg_4_6 = _zz_result_fp16_reg_4_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_28) begin
        _zz_result_fp16_reg_4_6 = _zz_result_fp16_reg_4_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_28) begin
          _zz_result_fp16_reg_4_6 = 10'h0;
        end else begin
          _zz_result_fp16_reg_4_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_28) begin
      _zz_result_fp16_reg_4_7 = _zz_result_fp16_reg_4_2[12];
    end else begin
      if(when_Fp16Ops_l486_28) begin
        _zz_result_fp16_reg_4_7 = _zz_result_fp16_reg_4_5[1];
      end else begin
        if(when_Fp16Ops_l492_28) begin
          _zz_result_fp16_reg_4_7 = 1'b0;
        end else begin
          _zz_result_fp16_reg_4_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_28) begin
      _zz_result_fp16_reg_4_8 = _zz_result_fp16_reg_4_2[11];
    end else begin
      if(when_Fp16Ops_l486_28) begin
        _zz_result_fp16_reg_4_8 = _zz_result_fp16_reg_4_5[0];
      end else begin
        if(when_Fp16Ops_l492_28) begin
          _zz_result_fp16_reg_4_8 = 1'b0;
        end else begin
          _zz_result_fp16_reg_4_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_28) begin
      _zz_result_fp16_reg_4_9 = (|_zz_result_fp16_reg_4_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_28) begin
        _zz_result_fp16_reg_4_9 = (|(_zz_result_fp16_reg_4_3 & _zz__zz_result_fp16_reg_4_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_28) begin
          _zz_result_fp16_reg_4_9 = 1'b0;
        end else begin
          _zz_result_fp16_reg_4_9 = (|_zz_result_fp16_reg_4_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_28) begin
      _zz_when_Fp16Ops_l518_156 = _zz_when_Fp16Ops_l492_28;
    end else begin
      if(when_Fp16Ops_l486_28) begin
        _zz_when_Fp16Ops_l518_156 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_28) begin
          _zz_when_Fp16Ops_l518_156 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_156 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_fp16_reg_4_10 = (_zz__zz_result_fp16_reg_4_10 + _zz__zz_result_fp16_reg_4_10_1);
  assign _zz_when_Fp16Ops_l518_157 = _zz_result_fp16_reg_4_10[10];
  assign _zz_when_Fp16Ops_l518_158 = ($signed(_zz_when_Fp16Ops_l518_156) + $signed(_zz__zz_when_Fp16Ops_l518_158));
  assign _zz_result_fp16_reg_4_11 = (_zz_when_Fp16Ops_l518_157 ? 10'h0 : _zz_result_fp16_reg_4_10[9 : 0]);
  assign when_Fp16Ops_l515_28 = ((accum_fp_4[30 : 23] == 8'hff) && (accum_fp_4[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_28) begin
      _zz_result_fp16_reg_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_28) begin
        _zz_result_fp16_reg_4 = {{_zz_result_fp16_reg_4_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_28) begin
          _zz_result_fp16_reg_4 = {_zz_result_fp16_reg_4_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518_28) begin
            _zz_result_fp16_reg_4 = {{_zz_result_fp16_reg_4_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_28) begin
              _zz_result_fp16_reg_4 = {{_zz_result_fp16_reg_4_1,5'h0},_zz_result_fp16_reg_4_11};
            end else begin
              if(when_Fp16Ops_l520_28) begin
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

  assign when_Fp16Ops_l516_28 = ((accum_fp_4[30 : 23] == 8'hff) && (accum_fp_4[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_28 = (accum_fp_4[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_28 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_158));
  assign when_Fp16Ops_l519_28 = ($signed(_zz_when_Fp16Ops_l518_158) == $signed(10'h0));
  assign when_Fp16Ops_l520_28 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_158));
  assign _zz_result_fp16_reg_5_1 = accum_fp_5[31];
  assign _zz_result_fp16_reg_5_2 = {1'b1,accum_fp_5[22 : 0]};
  assign _zz_when_Fp16Ops_l492_29 = ($signed(_zz__zz_when_Fp16Ops_l492_29) - $signed(10'h070));
  assign when_Fp16Ops_l492_29 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_29));
  assign when_Fp16Ops_l480_29 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_29)) && ($signed(_zz_when_Fp16Ops_l492_29) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_29 = (($signed(_zz_when_Fp16Ops_l492_29) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_29)));
  assign _zz_result_fp16_reg_5_3 = {8'h0,_zz_result_fp16_reg_5_2};
  assign _zz_result_fp16_reg_5_4 = (_zz__zz_result_fp16_reg_5_4 - 5'h02);
  assign _zz_result_fp16_reg_5_5 = (_zz_result_fp16_reg_5_3 >>> _zz_result_fp16_reg_5_4);
  always @(*) begin
    if(when_Fp16Ops_l480_29) begin
      _zz_result_fp16_reg_5_6 = _zz_result_fp16_reg_5_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_29) begin
        _zz_result_fp16_reg_5_6 = _zz_result_fp16_reg_5_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_29) begin
          _zz_result_fp16_reg_5_6 = 10'h0;
        end else begin
          _zz_result_fp16_reg_5_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_29) begin
      _zz_result_fp16_reg_5_7 = _zz_result_fp16_reg_5_2[12];
    end else begin
      if(when_Fp16Ops_l486_29) begin
        _zz_result_fp16_reg_5_7 = _zz_result_fp16_reg_5_5[1];
      end else begin
        if(when_Fp16Ops_l492_29) begin
          _zz_result_fp16_reg_5_7 = 1'b0;
        end else begin
          _zz_result_fp16_reg_5_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_29) begin
      _zz_result_fp16_reg_5_8 = _zz_result_fp16_reg_5_2[11];
    end else begin
      if(when_Fp16Ops_l486_29) begin
        _zz_result_fp16_reg_5_8 = _zz_result_fp16_reg_5_5[0];
      end else begin
        if(when_Fp16Ops_l492_29) begin
          _zz_result_fp16_reg_5_8 = 1'b0;
        end else begin
          _zz_result_fp16_reg_5_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_29) begin
      _zz_result_fp16_reg_5_9 = (|_zz_result_fp16_reg_5_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_29) begin
        _zz_result_fp16_reg_5_9 = (|(_zz_result_fp16_reg_5_3 & _zz__zz_result_fp16_reg_5_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_29) begin
          _zz_result_fp16_reg_5_9 = 1'b0;
        end else begin
          _zz_result_fp16_reg_5_9 = (|_zz_result_fp16_reg_5_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_29) begin
      _zz_when_Fp16Ops_l518_159 = _zz_when_Fp16Ops_l492_29;
    end else begin
      if(when_Fp16Ops_l486_29) begin
        _zz_when_Fp16Ops_l518_159 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_29) begin
          _zz_when_Fp16Ops_l518_159 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_159 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_fp16_reg_5_10 = (_zz__zz_result_fp16_reg_5_10 + _zz__zz_result_fp16_reg_5_10_1);
  assign _zz_when_Fp16Ops_l518_160 = _zz_result_fp16_reg_5_10[10];
  assign _zz_when_Fp16Ops_l518_161 = ($signed(_zz_when_Fp16Ops_l518_159) + $signed(_zz__zz_when_Fp16Ops_l518_161));
  assign _zz_result_fp16_reg_5_11 = (_zz_when_Fp16Ops_l518_160 ? 10'h0 : _zz_result_fp16_reg_5_10[9 : 0]);
  assign when_Fp16Ops_l515_29 = ((accum_fp_5[30 : 23] == 8'hff) && (accum_fp_5[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_29) begin
      _zz_result_fp16_reg_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_29) begin
        _zz_result_fp16_reg_5 = {{_zz_result_fp16_reg_5_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_29) begin
          _zz_result_fp16_reg_5 = {_zz_result_fp16_reg_5_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518_29) begin
            _zz_result_fp16_reg_5 = {{_zz_result_fp16_reg_5_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_29) begin
              _zz_result_fp16_reg_5 = {{_zz_result_fp16_reg_5_1,5'h0},_zz_result_fp16_reg_5_11};
            end else begin
              if(when_Fp16Ops_l520_29) begin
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

  assign when_Fp16Ops_l516_29 = ((accum_fp_5[30 : 23] == 8'hff) && (accum_fp_5[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_29 = (accum_fp_5[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_29 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_161));
  assign when_Fp16Ops_l519_29 = ($signed(_zz_when_Fp16Ops_l518_161) == $signed(10'h0));
  assign when_Fp16Ops_l520_29 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_161));
  assign _zz_result_fp16_reg_6_1 = accum_fp_6[31];
  assign _zz_result_fp16_reg_6_2 = {1'b1,accum_fp_6[22 : 0]};
  assign _zz_when_Fp16Ops_l492_30 = ($signed(_zz__zz_when_Fp16Ops_l492_30) - $signed(10'h070));
  assign when_Fp16Ops_l492_30 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_30));
  assign when_Fp16Ops_l480_30 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_30)) && ($signed(_zz_when_Fp16Ops_l492_30) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_30 = (($signed(_zz_when_Fp16Ops_l492_30) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_30)));
  assign _zz_result_fp16_reg_6_3 = {8'h0,_zz_result_fp16_reg_6_2};
  assign _zz_result_fp16_reg_6_4 = (_zz__zz_result_fp16_reg_6_4 - 5'h02);
  assign _zz_result_fp16_reg_6_5 = (_zz_result_fp16_reg_6_3 >>> _zz_result_fp16_reg_6_4);
  always @(*) begin
    if(when_Fp16Ops_l480_30) begin
      _zz_result_fp16_reg_6_6 = _zz_result_fp16_reg_6_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_30) begin
        _zz_result_fp16_reg_6_6 = _zz_result_fp16_reg_6_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_30) begin
          _zz_result_fp16_reg_6_6 = 10'h0;
        end else begin
          _zz_result_fp16_reg_6_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_30) begin
      _zz_result_fp16_reg_6_7 = _zz_result_fp16_reg_6_2[12];
    end else begin
      if(when_Fp16Ops_l486_30) begin
        _zz_result_fp16_reg_6_7 = _zz_result_fp16_reg_6_5[1];
      end else begin
        if(when_Fp16Ops_l492_30) begin
          _zz_result_fp16_reg_6_7 = 1'b0;
        end else begin
          _zz_result_fp16_reg_6_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_30) begin
      _zz_result_fp16_reg_6_8 = _zz_result_fp16_reg_6_2[11];
    end else begin
      if(when_Fp16Ops_l486_30) begin
        _zz_result_fp16_reg_6_8 = _zz_result_fp16_reg_6_5[0];
      end else begin
        if(when_Fp16Ops_l492_30) begin
          _zz_result_fp16_reg_6_8 = 1'b0;
        end else begin
          _zz_result_fp16_reg_6_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_30) begin
      _zz_result_fp16_reg_6_9 = (|_zz_result_fp16_reg_6_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_30) begin
        _zz_result_fp16_reg_6_9 = (|(_zz_result_fp16_reg_6_3 & _zz__zz_result_fp16_reg_6_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_30) begin
          _zz_result_fp16_reg_6_9 = 1'b0;
        end else begin
          _zz_result_fp16_reg_6_9 = (|_zz_result_fp16_reg_6_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_30) begin
      _zz_when_Fp16Ops_l518_162 = _zz_when_Fp16Ops_l492_30;
    end else begin
      if(when_Fp16Ops_l486_30) begin
        _zz_when_Fp16Ops_l518_162 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_30) begin
          _zz_when_Fp16Ops_l518_162 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_162 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_fp16_reg_6_10 = (_zz__zz_result_fp16_reg_6_10 + _zz__zz_result_fp16_reg_6_10_1);
  assign _zz_when_Fp16Ops_l518_163 = _zz_result_fp16_reg_6_10[10];
  assign _zz_when_Fp16Ops_l518_164 = ($signed(_zz_when_Fp16Ops_l518_162) + $signed(_zz__zz_when_Fp16Ops_l518_164));
  assign _zz_result_fp16_reg_6_11 = (_zz_when_Fp16Ops_l518_163 ? 10'h0 : _zz_result_fp16_reg_6_10[9 : 0]);
  assign when_Fp16Ops_l515_30 = ((accum_fp_6[30 : 23] == 8'hff) && (accum_fp_6[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_30) begin
      _zz_result_fp16_reg_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_30) begin
        _zz_result_fp16_reg_6 = {{_zz_result_fp16_reg_6_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_30) begin
          _zz_result_fp16_reg_6 = {_zz_result_fp16_reg_6_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518_30) begin
            _zz_result_fp16_reg_6 = {{_zz_result_fp16_reg_6_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_30) begin
              _zz_result_fp16_reg_6 = {{_zz_result_fp16_reg_6_1,5'h0},_zz_result_fp16_reg_6_11};
            end else begin
              if(when_Fp16Ops_l520_30) begin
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

  assign when_Fp16Ops_l516_30 = ((accum_fp_6[30 : 23] == 8'hff) && (accum_fp_6[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_30 = (accum_fp_6[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_30 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_164));
  assign when_Fp16Ops_l519_30 = ($signed(_zz_when_Fp16Ops_l518_164) == $signed(10'h0));
  assign when_Fp16Ops_l520_30 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_164));
  assign _zz_result_fp16_reg_7_1 = accum_fp_7[31];
  assign _zz_result_fp16_reg_7_2 = {1'b1,accum_fp_7[22 : 0]};
  assign _zz_when_Fp16Ops_l492_31 = ($signed(_zz__zz_when_Fp16Ops_l492_31) - $signed(10'h070));
  assign when_Fp16Ops_l492_31 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_31));
  assign when_Fp16Ops_l480_31 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_31)) && ($signed(_zz_when_Fp16Ops_l492_31) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_31 = (($signed(_zz_when_Fp16Ops_l492_31) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_31)));
  assign _zz_result_fp16_reg_7_3 = {8'h0,_zz_result_fp16_reg_7_2};
  assign _zz_result_fp16_reg_7_4 = (_zz__zz_result_fp16_reg_7_4 - 5'h02);
  assign _zz_result_fp16_reg_7_5 = (_zz_result_fp16_reg_7_3 >>> _zz_result_fp16_reg_7_4);
  always @(*) begin
    if(when_Fp16Ops_l480_31) begin
      _zz_result_fp16_reg_7_6 = _zz_result_fp16_reg_7_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_31) begin
        _zz_result_fp16_reg_7_6 = _zz_result_fp16_reg_7_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_31) begin
          _zz_result_fp16_reg_7_6 = 10'h0;
        end else begin
          _zz_result_fp16_reg_7_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_31) begin
      _zz_result_fp16_reg_7_7 = _zz_result_fp16_reg_7_2[12];
    end else begin
      if(when_Fp16Ops_l486_31) begin
        _zz_result_fp16_reg_7_7 = _zz_result_fp16_reg_7_5[1];
      end else begin
        if(when_Fp16Ops_l492_31) begin
          _zz_result_fp16_reg_7_7 = 1'b0;
        end else begin
          _zz_result_fp16_reg_7_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_31) begin
      _zz_result_fp16_reg_7_8 = _zz_result_fp16_reg_7_2[11];
    end else begin
      if(when_Fp16Ops_l486_31) begin
        _zz_result_fp16_reg_7_8 = _zz_result_fp16_reg_7_5[0];
      end else begin
        if(when_Fp16Ops_l492_31) begin
          _zz_result_fp16_reg_7_8 = 1'b0;
        end else begin
          _zz_result_fp16_reg_7_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_31) begin
      _zz_result_fp16_reg_7_9 = (|_zz_result_fp16_reg_7_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_31) begin
        _zz_result_fp16_reg_7_9 = (|(_zz_result_fp16_reg_7_3 & _zz__zz_result_fp16_reg_7_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_31) begin
          _zz_result_fp16_reg_7_9 = 1'b0;
        end else begin
          _zz_result_fp16_reg_7_9 = (|_zz_result_fp16_reg_7_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_31) begin
      _zz_when_Fp16Ops_l518_165 = _zz_when_Fp16Ops_l492_31;
    end else begin
      if(when_Fp16Ops_l486_31) begin
        _zz_when_Fp16Ops_l518_165 = 10'h0;
      end else begin
        if(when_Fp16Ops_l492_31) begin
          _zz_when_Fp16Ops_l518_165 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l518_165 = 10'h0;
        end
      end
    end
  end

  assign _zz_result_fp16_reg_7_10 = (_zz__zz_result_fp16_reg_7_10 + _zz__zz_result_fp16_reg_7_10_1);
  assign _zz_when_Fp16Ops_l518_166 = _zz_result_fp16_reg_7_10[10];
  assign _zz_when_Fp16Ops_l518_167 = ($signed(_zz_when_Fp16Ops_l518_165) + $signed(_zz__zz_when_Fp16Ops_l518_167));
  assign _zz_result_fp16_reg_7_11 = (_zz_when_Fp16Ops_l518_166 ? 10'h0 : _zz_result_fp16_reg_7_10[9 : 0]);
  assign when_Fp16Ops_l515_31 = ((accum_fp_7[30 : 23] == 8'hff) && (accum_fp_7[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_31) begin
      _zz_result_fp16_reg_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_31) begin
        _zz_result_fp16_reg_7 = {{_zz_result_fp16_reg_7_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_31) begin
          _zz_result_fp16_reg_7 = {_zz_result_fp16_reg_7_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518_31) begin
            _zz_result_fp16_reg_7 = {{_zz_result_fp16_reg_7_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_31) begin
              _zz_result_fp16_reg_7 = {{_zz_result_fp16_reg_7_1,5'h0},_zz_result_fp16_reg_7_11};
            end else begin
              if(when_Fp16Ops_l520_31) begin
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

  assign when_Fp16Ops_l516_31 = ((accum_fp_7[30 : 23] == 8'hff) && (accum_fp_7[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_31 = (accum_fp_7[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_31 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_167));
  assign when_Fp16Ops_l519_31 = ($signed(_zz_when_Fp16Ops_l518_167) == $signed(10'h0));
  assign when_Fp16Ops_l520_31 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_167));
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
