// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : Fp16OpsTestHarness
// Git hash  : f336eb24dde6d7e76de09ce6e61ec105c940b3e4

`timescale 1ns/1ps

module Fp16OpsTestHarness (
  input  wire [31:0]   a32,
  input  wire [31:0]   b32,
  input  wire [15:0]   a16,
  input  wire [15:0]   b16,
  output wire [31:0]   sum32,
  output wire [31:0]   prod32,
  output wire [31:0]   sub32,
  output wire [15:0]   a32_to_fp16,
  output wire [15:0]   sum16,
  output wire [15:0]   prod16,
  output wire          a32_gt_b32
);

  wire       [4:0]    _zz__zz_when_Fp16Ops_l368_1;
  wire       [27:0]   _zz__zz_sum32_2;
  wire       [27:0]   _zz__zz_sum32_2_1;
  wire       [4:0]    _zz__zz_sum32_2_2;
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
  wire       [28:0]   _zz__zz_sum32_4;
  wire       [28:0]   _zz__zz_sum32_4_1;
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
  wire       [23:0]   _zz__zz_sum32_6;
  wire       [23:0]   _zz__zz_sum32_6_1;
  wire       [0:0]    _zz__zz_sum32_6_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_4_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_4_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_4_3;
  wire       [7:0]    _zz__zz_sum32;
  wire       [9:0]    _zz__zz_sum32_8;
  wire       [9:0]    _zz__zz_sum32_8_1;
  wire       [4:0]    _zz__zz_sum32_9;
  wire       [23:0]   _zz__zz_sum32_13;
  wire       [23:0]   _zz__zz_sum32_13_1;
  wire       [0:0]    _zz__zz_sum32_13_2;
  wire       [26:0]   _zz__zz_sum32_13_3;
  wire       [26:0]   _zz__zz_sum32_13_4;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l626_9;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l626_9_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l626_9_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_10;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_10_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_10_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l626_12;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l626_12_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l626_12_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_13;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_13_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_13_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_13_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_13_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_13_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_13_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_13_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_13_8;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l626_14;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l626_14_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l626_14_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l626_14_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l626_14_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l626_14_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l626_14_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l626_14_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l626_14_8;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l626_14_9;
  wire       [23:0]   _zz__zz_prod32_5;
  wire       [23:0]   _zz__zz_prod32_5_1;
  wire       [0:0]    _zz__zz_prod32_5_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l622;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l622_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l622_2;
  wire       [7:0]    _zz__zz_prod32;
  wire       [9:0]    _zz__zz_prod32_7;
  wire       [9:0]    _zz__zz_prod32_7_1;
  wire       [4:0]    _zz__zz_prod32_8;
  wire       [23:0]   _zz__zz_prod32_12;
  wire       [23:0]   _zz__zz_prod32_12_1;
  wire       [0:0]    _zz__zz_prod32_12_2;
  wire       [26:0]   _zz__zz_prod32_12_3;
  wire       [26:0]   _zz__zz_prod32_12_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l368_5;
  wire       [27:0]   _zz__zz_sub32_2;
  wire       [27:0]   _zz__zz_sub32_2_1;
  wire       [4:0]    _zz__zz_sub32_2_2;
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
  wire       [28:0]   _zz__zz_sub32_4;
  wire       [28:0]   _zz__zz_sub32_4_1;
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
  wire       [23:0]   _zz__zz_sub32_6;
  wire       [23:0]   _zz__zz_sub32_6_1;
  wire       [0:0]    _zz__zz_sub32_6_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_9_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_9_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_9_3;
  wire       [7:0]    _zz__zz_sub32;
  wire       [9:0]    _zz__zz_sub32_8;
  wire       [9:0]    _zz__zz_sub32_8_1;
  wire       [4:0]    _zz__zz_sub32_9;
  wire       [23:0]   _zz__zz_sub32_13;
  wire       [23:0]   _zz__zz_sub32_13_1;
  wire       [0:0]    _zz__zz_sub32_13_2;
  wire       [26:0]   _zz__zz_sub32_13_3;
  wire       [26:0]   _zz__zz_sub32_13_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_2;
  wire       [4:0]    _zz__zz_a32_to_fp16_4;
  wire       [5:0]    _zz__zz_a32_to_fp16_4_1;
  wire       [5:0]    _zz__zz_a32_to_fp16_4_2;
  wire       [5:0]    _zz__zz_a32_to_fp16_4_3;
  wire       [32:0]   _zz__zz_a32_to_fp16_9;
  wire       [32:0]   _zz__zz_a32_to_fp16_9_1;
  wire       [10:0]   _zz__zz_a32_to_fp16_10;
  wire       [10:0]   _zz__zz_a32_to_fp16_10_1;
  wire       [0:0]    _zz__zz_a32_to_fp16_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_2_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_2_2;
  wire       [4:0]    _zz__zz_a32_to_fp16;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l324_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l324_3_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l324_3_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l324_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l324_4_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l324_4_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l324_4_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l324;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l324_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l324_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l324_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l324_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l324_7;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_4;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_4_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l325_4_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_5_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_5_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l325_5_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_1_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l325_1_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l325_1_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_1_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l325_1_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l368_10;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_11;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_11_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l368_11_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l368_12;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l368_12_1;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_13;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_13_1;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_13_2;
  wire       [27:0]   _zz__zz_when_Fp16Ops_l368_13_3;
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
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_12;
  wire       [28:0]   _zz__zz_when_Fp16Ops_l515_1;
  wire       [28:0]   _zz__zz_when_Fp16Ops_l515_1_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_11;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_11_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_11_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_11_3;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_11_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_11_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_11_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_11_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_11_8;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l406_15;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l406_15_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_15_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_17;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l406_17_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_17_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l515;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l515_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l515_3_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l515_4;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l515_8;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l515_8_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l515_8_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l515_8_3;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l515_8_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_1_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_1_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_1_3;
  wire       [4:0]    _zz__zz_sum16_4;
  wire       [5:0]    _zz__zz_sum16_4_1;
  wire       [5:0]    _zz__zz_sum16_4_2;
  wire       [5:0]    _zz__zz_sum16_4_3;
  wire       [32:0]   _zz__zz_sum16_9;
  wire       [32:0]   _zz__zz_sum16_9_1;
  wire       [10:0]   _zz__zz_sum16_10;
  wire       [10:0]   _zz__zz_sum16_10_1;
  wire       [0:0]    _zz__zz_sum16_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_5_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_5_2;
  wire       [4:0]    _zz__zz_sum16;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l579_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l579_3_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l579_3_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l579_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l579_4_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l579_4_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l579_4_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l579;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l579_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l579_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l579_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l579_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l579_7;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l579_8;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l579_8_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l579_8_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l579_9;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l579_9_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l579_9_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l579_9_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l579_5_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l579_5_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l579_5_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l579_5_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l579_5_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l579_5_6;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l626_24;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l626_24_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l626_24_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_25;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_25_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_25_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l626_27;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l626_27_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l626_27_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_28;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_28_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_28_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_28_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_28_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_28_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_28_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_28_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_28_8;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l626_29;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l626_29_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l626_29_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l626_29_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l626_29_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l626_29_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l626_29_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l626_29_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l626_29_8;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l626_29_9;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l515_14;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l515_14_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l515_14_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l622_2_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l622_2_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l622_2_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l515_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l515_15;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l515_15_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l515_16;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l515_20;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l515_20_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l515_20_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l515_20_3;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l515_20_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_2_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l492_2_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l492_2_3;
  wire       [4:0]    _zz__zz_prod16_4;
  wire       [5:0]    _zz__zz_prod16_4_1;
  wire       [5:0]    _zz__zz_prod16_4_2;
  wire       [5:0]    _zz__zz_prod16_4_3;
  wire       [32:0]   _zz__zz_prod16_9;
  wire       [32:0]   _zz__zz_prod16_9_1;
  wire       [10:0]   _zz__zz_prod16_10;
  wire       [10:0]   _zz__zz_prod16_10_1;
  wire       [0:0]    _zz__zz_prod16_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_8;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l518_8_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l518_8_2;
  wire       [4:0]    _zz__zz_prod16;
  reg        [31:0]   _zz_sum32;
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
  wire       [26:0]   _zz_sum32_1;
  reg        [26:0]   _zz_when_Fp16Ops_l368_1;
  reg                 _zz_sum32_2;
  wire                when_Fp16Ops_l350;
  wire       [26:0]   _zz_when_Fp16Ops_l368_2;
  wire                when_Fp16Ops_l364;
  reg        [27:0]   _zz_when_Fp16Ops_l368_3;
  wire                when_Fp16Ops_l368;
  wire       [47:0]   _zz_when_Fp16Ops_l377;
  wire       [31:0]   _zz_when_Fp16Ops_l377_1;
  wire       [15:0]   _zz_when_Fp16Ops_l377_2;
  wire                _zz_when_Fp16Ops_l377_3;
  wire       [15:0]   _zz_when_Fp16Ops_l90;
  wire       [7:0]    _zz_when_Fp16Ops_l90_1;
  wire                _zz_when_Fp16Ops_l90_2;
  wire       [7:0]    _zz_when_Fp16Ops_l90_3;
  wire       [3:0]    _zz_when_Fp16Ops_l90_4;
  wire                _zz_when_Fp16Ops_l90_5;
  wire       [3:0]    _zz_when_Fp16Ops_l90_6;
  reg        [2:0]    _zz_when_Fp16Ops_l377_4;
  wire                when_Fp16Ops_l90;
  wire                when_Fp16Ops_l92;
  wire                when_Fp16Ops_l94;
  wire                when_Fp16Ops_l96;
  wire       [3:0]    _zz_when_Fp16Ops_l377_5;
  wire       [4:0]    _zz_when_Fp16Ops_l377_6;
  wire       [15:0]   _zz_when_Fp16Ops_l90_7;
  wire       [7:0]    _zz_when_Fp16Ops_l90_8;
  wire                _zz_when_Fp16Ops_l377_7;
  wire       [7:0]    _zz_when_Fp16Ops_l90_9;
  wire       [3:0]    _zz_when_Fp16Ops_l90_10;
  wire                _zz_when_Fp16Ops_l90_11;
  wire       [3:0]    _zz_when_Fp16Ops_l90_12;
  reg        [2:0]    _zz_when_Fp16Ops_l377_8;
  wire                when_Fp16Ops_l90_1;
  wire                when_Fp16Ops_l92_1;
  wire                when_Fp16Ops_l94_1;
  wire                when_Fp16Ops_l96_1;
  wire       [3:0]    _zz_when_Fp16Ops_l377_9;
  wire       [5:0]    _zz_when_Fp16Ops_l377_10;
  reg        [27:0]   _zz_sum32_3;
  reg                 _zz_sum32_4;
  reg        [9:0]    _zz_when_Fp16Ops_l406;
  wire                when_Fp16Ops_l377;
  wire       [4:0]    _zz_when_Fp16Ops_l406_1;
  wire       [4:0]    _zz_when_Fp16Ops_l406_2;
  wire                when_Fp16Ops_l383;
  wire       [22:0]   _zz_sum32_5;
  wire       [23:0]   _zz_sum32_6;
  wire                _zz_when_Fp16Ops_l406_3;
  wire       [9:0]    _zz_when_Fp16Ops_l406_4;
  wire       [22:0]   _zz_sum32_7;
  wire                when_Fp16Ops_l406;
  wire       [7:0]    _zz_sum32_8;
  wire       [4:0]    _zz_sum32_9;
  wire       [25:0]   _zz_sum32_10;
  wire       [25:0]   _zz_sum32_11;
  wire       [22:0]   _zz_sum32_12;
  wire       [23:0]   _zz_sum32_13;
  wire                _zz_sum32_14;
  wire                when_Fp16Ops_l409;
  wire                when_Fp16Ops_l412;
  wire                when_Fp16Ops_l314;
  wire                when_Fp16Ops_l320;
  reg        [31:0]   _zz_prod32;
  wire       [7:0]    _zz_when_Fp16Ops_l626;
  wire       [7:0]    _zz_when_Fp16Ops_l626_1;
  wire       [22:0]   _zz_when_Fp16Ops_l626_2;
  wire       [22:0]   _zz_when_Fp16Ops_l626_3;
  wire                _zz_when_Fp16Ops_l581;
  wire                _zz_when_Fp16Ops_l581_1;
  wire                _zz_when_Fp16Ops_l581_2;
  wire                _zz_when_Fp16Ops_l581_3;
  wire                _zz_when_Fp16Ops_l626_4;
  wire                _zz_when_Fp16Ops_l626_5;
  wire                _zz_prod32_1;
  wire                when_Fp16Ops_l579;
  wire       [47:0]   _zz_prod32_2;
  wire       [31:0]   _zz_when_Fp16Ops_l626_6;
  wire       [15:0]   _zz_when_Fp16Ops_l90_13;
  wire                _zz_when_Fp16Ops_l626_7;
  wire       [15:0]   _zz_when_Fp16Ops_l90_14;
  wire       [7:0]    _zz_when_Fp16Ops_l90_15;
  wire                _zz_when_Fp16Ops_l90_16;
  wire       [7:0]    _zz_when_Fp16Ops_l90_17;
  wire       [3:0]    _zz_when_Fp16Ops_l90_18;
  wire                _zz_when_Fp16Ops_l90_19;
  wire       [3:0]    _zz_when_Fp16Ops_l90_20;
  reg        [2:0]    _zz_when_Fp16Ops_l626_8;
  wire                when_Fp16Ops_l90_2;
  wire                when_Fp16Ops_l92_2;
  wire                when_Fp16Ops_l94_2;
  wire                when_Fp16Ops_l96_2;
  wire       [3:0]    _zz_when_Fp16Ops_l626_9;
  wire       [4:0]    _zz_when_Fp16Ops_l626_10;
  wire       [15:0]   _zz_when_Fp16Ops_l90_21;
  wire       [7:0]    _zz_when_Fp16Ops_l90_22;
  wire                _zz_when_Fp16Ops_l90_23;
  wire       [7:0]    _zz_when_Fp16Ops_l90_24;
  wire       [3:0]    _zz_when_Fp16Ops_l90_25;
  wire                _zz_when_Fp16Ops_l90_26;
  wire       [3:0]    _zz_when_Fp16Ops_l90_27;
  reg        [2:0]    _zz_when_Fp16Ops_l626_11;
  wire                when_Fp16Ops_l90_3;
  wire                when_Fp16Ops_l92_3;
  wire                when_Fp16Ops_l94_3;
  wire                when_Fp16Ops_l96_3;
  wire       [3:0]    _zz_when_Fp16Ops_l626_12;
  wire       [5:0]    _zz_when_Fp16Ops_l626_13;
  wire       [47:0]   _zz_prod32_3;
  wire       [9:0]    _zz_when_Fp16Ops_l626_14;
  wire       [22:0]   _zz_prod32_4;
  wire       [23:0]   _zz_prod32_5;
  wire                _zz_prod32_6;
  wire       [9:0]    _zz_when_Fp16Ops_l622;
  wire                when_Fp16Ops_l622;
  wire       [7:0]    _zz_prod32_7;
  wire       [4:0]    _zz_prod32_8;
  wire       [25:0]   _zz_prod32_9;
  wire       [25:0]   _zz_prod32_10;
  wire       [22:0]   _zz_prod32_11;
  wire       [23:0]   _zz_prod32_12;
  wire                _zz_prod32_13;
  wire                when_Fp16Ops_l624;
  wire                when_Fp16Ops_l626;
  wire                when_Fp16Ops_l581;
  wire                when_Fp16Ops_l583;
  wire                when_Fp16Ops_l585;
  wire       [31:0]   _zz_when_Fp16Ops_l325;
  reg        [31:0]   _zz_sub32;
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
  wire       [26:0]   _zz_sub32_1;
  reg        [26:0]   _zz_when_Fp16Ops_l368_5;
  reg                 _zz_sub32_2;
  wire                when_Fp16Ops_l350_1;
  wire       [26:0]   _zz_when_Fp16Ops_l368_6;
  wire                when_Fp16Ops_l364_1;
  reg        [27:0]   _zz_when_Fp16Ops_l368_7;
  wire                when_Fp16Ops_l368_1;
  wire       [47:0]   _zz_when_Fp16Ops_l377_11;
  wire       [31:0]   _zz_when_Fp16Ops_l377_12;
  wire       [15:0]   _zz_when_Fp16Ops_l377_13;
  wire                _zz_when_Fp16Ops_l377_14;
  wire       [15:0]   _zz_when_Fp16Ops_l90_28;
  wire       [7:0]    _zz_when_Fp16Ops_l90_29;
  wire                _zz_when_Fp16Ops_l90_30;
  wire       [7:0]    _zz_when_Fp16Ops_l90_31;
  wire       [3:0]    _zz_when_Fp16Ops_l90_32;
  wire                _zz_when_Fp16Ops_l90_33;
  wire       [3:0]    _zz_when_Fp16Ops_l90_34;
  reg        [2:0]    _zz_when_Fp16Ops_l377_15;
  wire                when_Fp16Ops_l90_4;
  wire                when_Fp16Ops_l92_4;
  wire                when_Fp16Ops_l94_4;
  wire                when_Fp16Ops_l96_4;
  wire       [3:0]    _zz_when_Fp16Ops_l377_16;
  wire       [4:0]    _zz_when_Fp16Ops_l377_17;
  wire       [15:0]   _zz_when_Fp16Ops_l90_35;
  wire       [7:0]    _zz_when_Fp16Ops_l90_36;
  wire                _zz_when_Fp16Ops_l377_18;
  wire       [7:0]    _zz_when_Fp16Ops_l90_37;
  wire       [3:0]    _zz_when_Fp16Ops_l90_38;
  wire                _zz_when_Fp16Ops_l90_39;
  wire       [3:0]    _zz_when_Fp16Ops_l90_40;
  reg        [2:0]    _zz_when_Fp16Ops_l377_19;
  wire                when_Fp16Ops_l90_5;
  wire                when_Fp16Ops_l92_5;
  wire                when_Fp16Ops_l94_5;
  wire                when_Fp16Ops_l96_5;
  wire       [3:0]    _zz_when_Fp16Ops_l377_20;
  wire       [5:0]    _zz_when_Fp16Ops_l377_21;
  reg        [27:0]   _zz_sub32_3;
  reg                 _zz_sub32_4;
  reg        [9:0]    _zz_when_Fp16Ops_l406_5;
  wire                when_Fp16Ops_l377_1;
  wire       [4:0]    _zz_when_Fp16Ops_l406_6;
  wire       [4:0]    _zz_when_Fp16Ops_l406_7;
  wire                when_Fp16Ops_l383_1;
  wire       [22:0]   _zz_sub32_5;
  wire       [23:0]   _zz_sub32_6;
  wire                _zz_when_Fp16Ops_l406_8;
  wire       [9:0]    _zz_when_Fp16Ops_l406_9;
  wire       [22:0]   _zz_sub32_7;
  wire                when_Fp16Ops_l406_1;
  wire       [7:0]    _zz_sub32_8;
  wire       [4:0]    _zz_sub32_9;
  wire       [25:0]   _zz_sub32_10;
  wire       [25:0]   _zz_sub32_11;
  wire       [22:0]   _zz_sub32_12;
  wire       [23:0]   _zz_sub32_13;
  wire                _zz_sub32_14;
  wire                when_Fp16Ops_l409_1;
  wire                when_Fp16Ops_l412_1;
  wire                when_Fp16Ops_l314_1;
  wire                when_Fp16Ops_l320_1;
  reg        [15:0]   _zz_a32_to_fp16;
  wire                _zz_a32_to_fp16_1;
  wire       [23:0]   _zz_a32_to_fp16_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492;
  wire                when_Fp16Ops_l492;
  wire                when_Fp16Ops_l480;
  wire                when_Fp16Ops_l486;
  wire       [31:0]   _zz_a32_to_fp16_3;
  wire       [4:0]    _zz_a32_to_fp16_4;
  wire       [31:0]   _zz_a32_to_fp16_5;
  reg        [9:0]    _zz_a32_to_fp16_6;
  reg                 _zz_a32_to_fp16_7;
  reg                 _zz_a32_to_fp16_8;
  reg                 _zz_a32_to_fp16_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518;
  wire       [10:0]   _zz_a32_to_fp16_10;
  wire                _zz_when_Fp16Ops_l518_1;
  wire       [9:0]    _zz_when_Fp16Ops_l518_2;
  wire       [9:0]    _zz_a32_to_fp16_11;
  wire                when_Fp16Ops_l515;
  wire                when_Fp16Ops_l516;
  wire                when_Fp16Ops_l517;
  wire                when_Fp16Ops_l518;
  wire                when_Fp16Ops_l519;
  wire                when_Fp16Ops_l520;
  reg        [31:0]   _zz_when_Fp16Ops_l324;
  wire                _zz_when_Fp16Ops_l324_1;
  wire       [4:0]    _zz_when_Fp16Ops_l230;
  wire       [9:0]    _zz_when_Fp16Ops_l231;
  wire                when_Fp16Ops_l230;
  wire                when_Fp16Ops_l231;
  wire       [15:0]   _zz_when_Fp16Ops_l90_41;
  wire       [7:0]    _zz_when_Fp16Ops_l90_42;
  wire                _zz_when_Fp16Ops_l90_43;
  wire       [7:0]    _zz_when_Fp16Ops_l90_44;
  wire       [3:0]    _zz_when_Fp16Ops_l90_45;
  wire                _zz_when_Fp16Ops_l90_46;
  wire       [3:0]    _zz_when_Fp16Ops_l90_47;
  reg        [2:0]    _zz_when_Fp16Ops_l324_2;
  wire                when_Fp16Ops_l90_6;
  wire                when_Fp16Ops_l92_6;
  wire                when_Fp16Ops_l94_6;
  wire                when_Fp16Ops_l96_6;
  wire       [3:0]    _zz_when_Fp16Ops_l324_3;
  wire       [4:0]    _zz_when_Fp16Ops_l324_4;
  wire                when_Fp16Ops_l243;
  reg        [31:0]   _zz_when_Fp16Ops_l325_1;
  wire                _zz_when_Fp16Ops_l325_2;
  wire       [4:0]    _zz_when_Fp16Ops_l230_1;
  wire       [9:0]    _zz_when_Fp16Ops_l231_1;
  wire                when_Fp16Ops_l230_1;
  wire                when_Fp16Ops_l231_1;
  wire       [15:0]   _zz_when_Fp16Ops_l90_48;
  wire       [7:0]    _zz_when_Fp16Ops_l90_49;
  wire                _zz_when_Fp16Ops_l90_50;
  wire       [7:0]    _zz_when_Fp16Ops_l90_51;
  wire       [3:0]    _zz_when_Fp16Ops_l90_52;
  wire                _zz_when_Fp16Ops_l90_53;
  wire       [3:0]    _zz_when_Fp16Ops_l90_54;
  reg        [2:0]    _zz_when_Fp16Ops_l325_3;
  wire                when_Fp16Ops_l90_7;
  wire                when_Fp16Ops_l92_7;
  wire                when_Fp16Ops_l94_7;
  wire                when_Fp16Ops_l96_7;
  wire       [3:0]    _zz_when_Fp16Ops_l325_4;
  wire       [4:0]    _zz_when_Fp16Ops_l325_5;
  wire                when_Fp16Ops_l243_1;
  reg        [31:0]   _zz_when_Fp16Ops_l515;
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
  wire       [26:0]   _zz_when_Fp16Ops_l368_9;
  reg        [26:0]   _zz_when_Fp16Ops_l368_10;
  reg                 _zz_when_Fp16Ops_l368_11;
  wire                when_Fp16Ops_l350_2;
  wire       [26:0]   _zz_when_Fp16Ops_l368_12;
  wire                when_Fp16Ops_l364_2;
  reg        [27:0]   _zz_when_Fp16Ops_l368_13;
  wire                when_Fp16Ops_l368_2;
  wire       [47:0]   _zz_when_Fp16Ops_l377_22;
  wire       [31:0]   _zz_when_Fp16Ops_l377_23;
  wire       [15:0]   _zz_when_Fp16Ops_l377_24;
  wire                _zz_when_Fp16Ops_l377_25;
  wire       [15:0]   _zz_when_Fp16Ops_l90_55;
  wire       [7:0]    _zz_when_Fp16Ops_l90_56;
  wire                _zz_when_Fp16Ops_l90_57;
  wire       [7:0]    _zz_when_Fp16Ops_l90_58;
  wire       [3:0]    _zz_when_Fp16Ops_l90_59;
  wire                _zz_when_Fp16Ops_l90_60;
  wire       [3:0]    _zz_when_Fp16Ops_l90_61;
  reg        [2:0]    _zz_when_Fp16Ops_l377_26;
  wire                when_Fp16Ops_l90_8;
  wire                when_Fp16Ops_l92_8;
  wire                when_Fp16Ops_l94_8;
  wire                when_Fp16Ops_l96_8;
  wire       [3:0]    _zz_when_Fp16Ops_l377_27;
  wire       [4:0]    _zz_when_Fp16Ops_l377_28;
  wire       [15:0]   _zz_when_Fp16Ops_l90_62;
  wire       [7:0]    _zz_when_Fp16Ops_l90_63;
  wire                _zz_when_Fp16Ops_l377_29;
  wire       [7:0]    _zz_when_Fp16Ops_l90_64;
  wire       [3:0]    _zz_when_Fp16Ops_l90_65;
  wire                _zz_when_Fp16Ops_l90_66;
  wire       [3:0]    _zz_when_Fp16Ops_l90_67;
  reg        [2:0]    _zz_when_Fp16Ops_l377_30;
  wire                when_Fp16Ops_l90_9;
  wire                when_Fp16Ops_l92_9;
  wire                when_Fp16Ops_l94_9;
  wire                when_Fp16Ops_l96_9;
  wire       [3:0]    _zz_when_Fp16Ops_l377_31;
  wire       [5:0]    _zz_when_Fp16Ops_l377_32;
  reg        [27:0]   _zz_when_Fp16Ops_l406_10;
  reg                 _zz_when_Fp16Ops_l515_1;
  reg        [9:0]    _zz_when_Fp16Ops_l406_11;
  wire                when_Fp16Ops_l377_2;
  wire       [4:0]    _zz_when_Fp16Ops_l406_12;
  wire       [4:0]    _zz_when_Fp16Ops_l406_13;
  wire                when_Fp16Ops_l383_2;
  wire       [22:0]   _zz_when_Fp16Ops_l406_14;
  wire       [23:0]   _zz_when_Fp16Ops_l406_15;
  wire                _zz_when_Fp16Ops_l406_16;
  wire       [9:0]    _zz_when_Fp16Ops_l406_17;
  wire       [22:0]   _zz_when_Fp16Ops_l515_2;
  wire                when_Fp16Ops_l406_2;
  wire       [7:0]    _zz_when_Fp16Ops_l515_3;
  wire       [4:0]    _zz_when_Fp16Ops_l515_4;
  wire       [25:0]   _zz_when_Fp16Ops_l515_5;
  wire       [25:0]   _zz_when_Fp16Ops_l515_6;
  wire       [22:0]   _zz_when_Fp16Ops_l515_7;
  wire       [23:0]   _zz_when_Fp16Ops_l515_8;
  wire                _zz_when_Fp16Ops_l515_9;
  wire                when_Fp16Ops_l409_2;
  wire                when_Fp16Ops_l412_2;
  wire                when_Fp16Ops_l314_2;
  wire                when_Fp16Ops_l320_2;
  reg        [15:0]   _zz_sum16;
  wire                _zz_sum16_1;
  wire       [23:0]   _zz_sum16_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492_1;
  wire                when_Fp16Ops_l492_1;
  wire                when_Fp16Ops_l480_1;
  wire                when_Fp16Ops_l486_1;
  wire       [31:0]   _zz_sum16_3;
  wire       [4:0]    _zz_sum16_4;
  wire       [31:0]   _zz_sum16_5;
  reg        [9:0]    _zz_sum16_6;
  reg                 _zz_sum16_7;
  reg                 _zz_sum16_8;
  reg                 _zz_sum16_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518_3;
  wire       [10:0]   _zz_sum16_10;
  wire                _zz_when_Fp16Ops_l518_4;
  wire       [9:0]    _zz_when_Fp16Ops_l518_5;
  wire       [9:0]    _zz_sum16_11;
  wire                when_Fp16Ops_l515_1;
  wire                when_Fp16Ops_l516_1;
  wire                when_Fp16Ops_l517_1;
  wire                when_Fp16Ops_l518_1;
  wire                when_Fp16Ops_l519_1;
  wire                when_Fp16Ops_l520_1;
  reg        [31:0]   _zz_when_Fp16Ops_l579;
  wire                _zz_when_Fp16Ops_l579_1;
  wire       [4:0]    _zz_when_Fp16Ops_l230_2;
  wire       [9:0]    _zz_when_Fp16Ops_l231_2;
  wire                when_Fp16Ops_l230_2;
  wire                when_Fp16Ops_l231_2;
  wire       [15:0]   _zz_when_Fp16Ops_l90_68;
  wire       [7:0]    _zz_when_Fp16Ops_l90_69;
  wire                _zz_when_Fp16Ops_l90_70;
  wire       [7:0]    _zz_when_Fp16Ops_l90_71;
  wire       [3:0]    _zz_when_Fp16Ops_l90_72;
  wire                _zz_when_Fp16Ops_l90_73;
  wire       [3:0]    _zz_when_Fp16Ops_l90_74;
  reg        [2:0]    _zz_when_Fp16Ops_l579_2;
  wire                when_Fp16Ops_l90_10;
  wire                when_Fp16Ops_l92_10;
  wire                when_Fp16Ops_l94_10;
  wire                when_Fp16Ops_l96_10;
  wire       [3:0]    _zz_when_Fp16Ops_l579_3;
  wire       [4:0]    _zz_when_Fp16Ops_l579_4;
  wire                when_Fp16Ops_l243_2;
  reg        [31:0]   _zz_when_Fp16Ops_l579_5;
  wire                _zz_when_Fp16Ops_l579_6;
  wire       [4:0]    _zz_when_Fp16Ops_l230_3;
  wire       [9:0]    _zz_when_Fp16Ops_l231_3;
  wire                when_Fp16Ops_l230_3;
  wire                when_Fp16Ops_l231_3;
  wire       [15:0]   _zz_when_Fp16Ops_l90_75;
  wire       [7:0]    _zz_when_Fp16Ops_l90_76;
  wire                _zz_when_Fp16Ops_l90_77;
  wire       [7:0]    _zz_when_Fp16Ops_l90_78;
  wire       [3:0]    _zz_when_Fp16Ops_l90_79;
  wire                _zz_when_Fp16Ops_l90_80;
  wire       [3:0]    _zz_when_Fp16Ops_l90_81;
  reg        [2:0]    _zz_when_Fp16Ops_l579_7;
  wire                when_Fp16Ops_l90_11;
  wire                when_Fp16Ops_l92_11;
  wire                when_Fp16Ops_l94_11;
  wire                when_Fp16Ops_l96_11;
  wire       [3:0]    _zz_when_Fp16Ops_l579_8;
  wire       [4:0]    _zz_when_Fp16Ops_l579_9;
  wire                when_Fp16Ops_l243_3;
  reg        [31:0]   _zz_when_Fp16Ops_l515_10;
  wire       [7:0]    _zz_when_Fp16Ops_l626_15;
  wire       [7:0]    _zz_when_Fp16Ops_l626_16;
  wire       [22:0]   _zz_when_Fp16Ops_l626_17;
  wire       [22:0]   _zz_when_Fp16Ops_l626_18;
  wire                _zz_when_Fp16Ops_l581_4;
  wire                _zz_when_Fp16Ops_l581_5;
  wire                _zz_when_Fp16Ops_l581_6;
  wire                _zz_when_Fp16Ops_l581_7;
  wire                _zz_when_Fp16Ops_l626_19;
  wire                _zz_when_Fp16Ops_l626_20;
  wire                _zz_when_Fp16Ops_l515_11;
  wire                when_Fp16Ops_l579_1;
  wire       [47:0]   _zz_when_Fp16Ops_l90_82;
  wire       [31:0]   _zz_when_Fp16Ops_l626_21;
  wire       [15:0]   _zz_when_Fp16Ops_l90_83;
  wire                _zz_when_Fp16Ops_l626_22;
  wire       [15:0]   _zz_when_Fp16Ops_l90_84;
  wire       [7:0]    _zz_when_Fp16Ops_l90_85;
  wire                _zz_when_Fp16Ops_l90_86;
  wire       [7:0]    _zz_when_Fp16Ops_l90_87;
  wire       [3:0]    _zz_when_Fp16Ops_l90_88;
  wire                _zz_when_Fp16Ops_l90_89;
  wire       [3:0]    _zz_when_Fp16Ops_l90_90;
  reg        [2:0]    _zz_when_Fp16Ops_l626_23;
  wire                when_Fp16Ops_l90_12;
  wire                when_Fp16Ops_l92_12;
  wire                when_Fp16Ops_l94_12;
  wire                when_Fp16Ops_l96_12;
  wire       [3:0]    _zz_when_Fp16Ops_l626_24;
  wire       [4:0]    _zz_when_Fp16Ops_l626_25;
  wire       [15:0]   _zz_when_Fp16Ops_l90_91;
  wire       [7:0]    _zz_when_Fp16Ops_l90_92;
  wire                _zz_when_Fp16Ops_l90_93;
  wire       [7:0]    _zz_when_Fp16Ops_l90_94;
  wire       [3:0]    _zz_when_Fp16Ops_l90_95;
  wire                _zz_when_Fp16Ops_l90_96;
  wire       [3:0]    _zz_when_Fp16Ops_l90_97;
  reg        [2:0]    _zz_when_Fp16Ops_l626_26;
  wire                when_Fp16Ops_l90_13;
  wire                when_Fp16Ops_l92_13;
  wire                when_Fp16Ops_l94_13;
  wire                when_Fp16Ops_l96_13;
  wire       [3:0]    _zz_when_Fp16Ops_l626_27;
  wire       [5:0]    _zz_when_Fp16Ops_l626_28;
  wire       [47:0]   _zz_when_Fp16Ops_l515_12;
  wire       [9:0]    _zz_when_Fp16Ops_l626_29;
  wire       [22:0]   _zz_when_Fp16Ops_l515_13;
  wire       [23:0]   _zz_when_Fp16Ops_l515_14;
  wire                _zz_when_Fp16Ops_l622_1;
  wire       [9:0]    _zz_when_Fp16Ops_l622_2;
  wire                when_Fp16Ops_l622_1;
  wire       [7:0]    _zz_when_Fp16Ops_l515_15;
  wire       [4:0]    _zz_when_Fp16Ops_l515_16;
  wire       [25:0]   _zz_when_Fp16Ops_l515_17;
  wire       [25:0]   _zz_when_Fp16Ops_l515_18;
  wire       [22:0]   _zz_when_Fp16Ops_l515_19;
  wire       [23:0]   _zz_when_Fp16Ops_l515_20;
  wire                _zz_when_Fp16Ops_l515_21;
  wire                when_Fp16Ops_l624_1;
  wire                when_Fp16Ops_l626_1;
  wire                when_Fp16Ops_l581_1;
  wire                when_Fp16Ops_l583_1;
  wire                when_Fp16Ops_l585_1;
  reg        [15:0]   _zz_prod16;
  wire                _zz_prod16_1;
  wire       [23:0]   _zz_prod16_2;
  wire       [9:0]    _zz_when_Fp16Ops_l492_2;
  wire                when_Fp16Ops_l492_2;
  wire                when_Fp16Ops_l480_2;
  wire                when_Fp16Ops_l486_2;
  wire       [31:0]   _zz_prod16_3;
  wire       [4:0]    _zz_prod16_4;
  wire       [31:0]   _zz_prod16_5;
  reg        [9:0]    _zz_prod16_6;
  reg                 _zz_prod16_7;
  reg                 _zz_prod16_8;
  reg                 _zz_prod16_9;
  reg        [9:0]    _zz_when_Fp16Ops_l518_6;
  wire       [10:0]   _zz_prod16_10;
  wire                _zz_when_Fp16Ops_l518_7;
  wire       [9:0]    _zz_when_Fp16Ops_l518_8;
  wire       [9:0]    _zz_prod16_11;
  wire                when_Fp16Ops_l515_2;
  wire                when_Fp16Ops_l516_2;
  wire                when_Fp16Ops_l517_2;
  wire                when_Fp16Ops_l518_2;
  wire                when_Fp16Ops_l519_2;
  wire                when_Fp16Ops_l520_2;
  wire                _zz_when_Fp16Ops_l544;
  wire                _zz_when_Fp16Ops_l544_1;
  wire       [30:0]   _zz_a32_gt_b32;
  wire       [30:0]   _zz_a32_gt_b32_1;
  wire                _zz_when_Fp16Ops_l542;
  wire                _zz_when_Fp16Ops_l542_1;
  reg                 _zz_a32_gt_b32_2;
  wire                when_Fp16Ops_l540;
  wire                when_Fp16Ops_l542;
  wire                when_Fp16Ops_l544;
  wire                when_Fp16Ops_l547;
  wire                when_Fp16Ops_l549;

  assign _zz__zz_when_Fp16Ops_l368_1 = _zz_when_Fp16Ops_l350_7[4:0];
  assign _zz__zz_sum32_2 = (_zz__zz_sum32_2_1 - 28'h0000001);
  assign _zz__zz_sum32_2_1 = (28'h0000001 <<< _zz__zz_sum32_2_2);
  assign _zz__zz_sum32_2_2 = _zz_when_Fp16Ops_l350_7[4:0];
  assign _zz__zz_when_Fp16Ops_l368_2_1 = _zz_sum32_2;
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
  assign _zz__zz_sum32_4 = (_zz__zz_sum32_4_1 - 29'h00000001);
  assign _zz__zz_sum32_4_1 = (29'h00000001 <<< _zz_when_Fp16Ops_l406_1);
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
  assign _zz__zz_sum32_6 = {1'd0, _zz_sum32_5};
  assign _zz__zz_sum32_6_2 = (_zz_sum32_3[2] && ((_zz_sum32_3[1] || ((_zz_sum32_3[0] || _zz_sum32_2) || _zz_sum32_4)) || _zz_sum32_5[0]));
  assign _zz__zz_sum32_6_1 = {23'd0, _zz__zz_sum32_6_2};
  assign _zz__zz_when_Fp16Ops_l406_4_1 = _zz__zz_when_Fp16Ops_l406_4_2;
  assign _zz__zz_when_Fp16Ops_l406_4_3 = _zz_when_Fp16Ops_l406_3;
  assign _zz__zz_when_Fp16Ops_l406_4_2 = {9'd0, _zz__zz_when_Fp16Ops_l406_4_3};
  assign _zz__zz_sum32 = _zz_when_Fp16Ops_l406_4[7 : 0];
  assign _zz__zz_sum32_8 = _zz__zz_sum32_8_1;
  assign _zz__zz_sum32_8_1 = ($signed(10'h001) - $signed(_zz_when_Fp16Ops_l406_4));
  assign _zz__zz_sum32_9 = _zz_sum32_8[4:0];
  assign _zz__zz_sum32_13 = {1'd0, _zz_sum32_12};
  assign _zz__zz_sum32_13_2 = (_zz_sum32_11[1] && ((_zz_sum32_11[0] || (((|(_zz_sum32_10 & _zz__zz_sum32_13_3[25 : 0])) || (_zz_sum32_2 || _zz_sum32_4)) || ((8'h1a < _zz_sum32_8) && (|_zz_sum32_10)))) || _zz_sum32_12[0]));
  assign _zz__zz_sum32_13_1 = {23'd0, _zz__zz_sum32_13_2};
  assign _zz__zz_sum32_13_3 = (_zz__zz_sum32_13_4 - 27'h0000001);
  assign _zz__zz_sum32_13_4 = (27'h0000001 <<< _zz_sum32_9);
  assign _zz__zz_when_Fp16Ops_l626_9 = (4'b0100 + _zz__zz_when_Fp16Ops_l626_9_1);
  assign _zz__zz_when_Fp16Ops_l626_9_1 = {1'd0, _zz_when_Fp16Ops_l626_8};
  assign _zz__zz_when_Fp16Ops_l626_9_2 = {1'd0, _zz_when_Fp16Ops_l626_8};
  assign _zz__zz_when_Fp16Ops_l626_10 = (5'h08 + _zz__zz_when_Fp16Ops_l626_10_1);
  assign _zz__zz_when_Fp16Ops_l626_10_1 = {1'd0, _zz_when_Fp16Ops_l626_9};
  assign _zz__zz_when_Fp16Ops_l626_10_2 = {1'd0, _zz_when_Fp16Ops_l626_9};
  assign _zz__zz_when_Fp16Ops_l626_12 = (4'b0100 + _zz__zz_when_Fp16Ops_l626_12_1);
  assign _zz__zz_when_Fp16Ops_l626_12_1 = {1'd0, _zz_when_Fp16Ops_l626_11};
  assign _zz__zz_when_Fp16Ops_l626_12_2 = {1'd0, _zz_when_Fp16Ops_l626_11};
  assign _zz__zz_when_Fp16Ops_l626_13 = (6'h20 + _zz__zz_when_Fp16Ops_l626_13_1);
  assign _zz__zz_when_Fp16Ops_l626_13_2 = (_zz_when_Fp16Ops_l90_23 ? _zz__zz_when_Fp16Ops_l626_13_3 : _zz__zz_when_Fp16Ops_l626_13_5);
  assign _zz__zz_when_Fp16Ops_l626_13_1 = {1'd0, _zz__zz_when_Fp16Ops_l626_13_2};
  assign _zz__zz_when_Fp16Ops_l626_13_3 = (5'h08 + _zz__zz_when_Fp16Ops_l626_13_4);
  assign _zz__zz_when_Fp16Ops_l626_13_4 = {1'd0, _zz_when_Fp16Ops_l626_12};
  assign _zz__zz_when_Fp16Ops_l626_13_5 = {1'd0, _zz_when_Fp16Ops_l626_12};
  assign _zz__zz_when_Fp16Ops_l626_13_6 = (6'h10 + _zz__zz_when_Fp16Ops_l626_13_7);
  assign _zz__zz_when_Fp16Ops_l626_13_7 = {1'd0, _zz_when_Fp16Ops_l626_10};
  assign _zz__zz_when_Fp16Ops_l626_13_8 = {1'd0, _zz_when_Fp16Ops_l626_10};
  assign _zz__zz_when_Fp16Ops_l626_14 = ($signed(_zz__zz_when_Fp16Ops_l626_14_1) - $signed(10'h07e));
  assign _zz__zz_when_Fp16Ops_l626_14_1 = ($signed(_zz__zz_when_Fp16Ops_l626_14_2) + $signed(_zz__zz_when_Fp16Ops_l626_14_5));
  assign _zz__zz_when_Fp16Ops_l626_14_2 = _zz__zz_when_Fp16Ops_l626_14_3;
  assign _zz__zz_when_Fp16Ops_l626_14_4 = (_zz_when_Fp16Ops_l626_4 ? 8'h01 : _zz_when_Fp16Ops_l626);
  assign _zz__zz_when_Fp16Ops_l626_14_3 = {2'd0, _zz__zz_when_Fp16Ops_l626_14_4};
  assign _zz__zz_when_Fp16Ops_l626_14_5 = _zz__zz_when_Fp16Ops_l626_14_6;
  assign _zz__zz_when_Fp16Ops_l626_14_7 = (_zz_when_Fp16Ops_l626_5 ? 8'h01 : _zz_when_Fp16Ops_l626_1);
  assign _zz__zz_when_Fp16Ops_l626_14_6 = {2'd0, _zz__zz_when_Fp16Ops_l626_14_7};
  assign _zz__zz_when_Fp16Ops_l626_14_8 = _zz__zz_when_Fp16Ops_l626_14_9;
  assign _zz__zz_when_Fp16Ops_l626_14_9 = {4'd0, _zz_when_Fp16Ops_l626_13};
  assign _zz__zz_prod32_5 = {1'd0, _zz_prod32_4};
  assign _zz__zz_prod32_5_2 = (_zz_prod32_3[23] && ((_zz_prod32_3[22] || (|_zz_prod32_3[21 : 0])) || _zz_prod32_4[0]));
  assign _zz__zz_prod32_5_1 = {23'd0, _zz__zz_prod32_5_2};
  assign _zz__zz_when_Fp16Ops_l622 = _zz__zz_when_Fp16Ops_l622_1;
  assign _zz__zz_when_Fp16Ops_l622_2 = _zz_prod32_6;
  assign _zz__zz_when_Fp16Ops_l622_1 = {9'd0, _zz__zz_when_Fp16Ops_l622_2};
  assign _zz__zz_prod32 = _zz_when_Fp16Ops_l622[7 : 0];
  assign _zz__zz_prod32_7 = _zz__zz_prod32_7_1;
  assign _zz__zz_prod32_7_1 = ($signed(10'h001) - $signed(_zz_when_Fp16Ops_l626_14));
  assign _zz__zz_prod32_8 = _zz_prod32_7[4:0];
  assign _zz__zz_prod32_12 = {1'd0, _zz_prod32_11};
  assign _zz__zz_prod32_12_2 = (_zz_prod32_10[1] && ((_zz_prod32_10[0] || (((|(_zz_prod32_9 & _zz__zz_prod32_12_3[25 : 0])) || (|_zz_prod32_3[23 : 0])) || ((8'h1a < _zz_prod32_7) && (|_zz_prod32_9)))) || _zz_prod32_11[0]));
  assign _zz__zz_prod32_12_1 = {23'd0, _zz__zz_prod32_12_2};
  assign _zz__zz_prod32_12_3 = (_zz__zz_prod32_12_4 - 27'h0000001);
  assign _zz__zz_prod32_12_4 = (27'h0000001 <<< _zz_prod32_8);
  assign _zz__zz_when_Fp16Ops_l368_5 = _zz_when_Fp16Ops_l350_15[4:0];
  assign _zz__zz_sub32_2 = (_zz__zz_sub32_2_1 - 28'h0000001);
  assign _zz__zz_sub32_2_1 = (28'h0000001 <<< _zz__zz_sub32_2_2);
  assign _zz__zz_sub32_2_2 = _zz_when_Fp16Ops_l350_15[4:0];
  assign _zz__zz_when_Fp16Ops_l368_6_1 = _zz_sub32_2;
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
  assign _zz__zz_sub32_4 = (_zz__zz_sub32_4_1 - 29'h00000001);
  assign _zz__zz_sub32_4_1 = (29'h00000001 <<< _zz_when_Fp16Ops_l406_6);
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
  assign _zz__zz_sub32_6 = {1'd0, _zz_sub32_5};
  assign _zz__zz_sub32_6_2 = (_zz_sub32_3[2] && ((_zz_sub32_3[1] || ((_zz_sub32_3[0] || _zz_sub32_2) || _zz_sub32_4)) || _zz_sub32_5[0]));
  assign _zz__zz_sub32_6_1 = {23'd0, _zz__zz_sub32_6_2};
  assign _zz__zz_when_Fp16Ops_l406_9_1 = _zz__zz_when_Fp16Ops_l406_9_2;
  assign _zz__zz_when_Fp16Ops_l406_9_3 = _zz_when_Fp16Ops_l406_8;
  assign _zz__zz_when_Fp16Ops_l406_9_2 = {9'd0, _zz__zz_when_Fp16Ops_l406_9_3};
  assign _zz__zz_sub32 = _zz_when_Fp16Ops_l406_9[7 : 0];
  assign _zz__zz_sub32_8 = _zz__zz_sub32_8_1;
  assign _zz__zz_sub32_8_1 = ($signed(10'h001) - $signed(_zz_when_Fp16Ops_l406_9));
  assign _zz__zz_sub32_9 = _zz_sub32_8[4:0];
  assign _zz__zz_sub32_13 = {1'd0, _zz_sub32_12};
  assign _zz__zz_sub32_13_2 = (_zz_sub32_11[1] && ((_zz_sub32_11[0] || (((|(_zz_sub32_10 & _zz__zz_sub32_13_3[25 : 0])) || (_zz_sub32_2 || _zz_sub32_4)) || ((8'h1a < _zz_sub32_8) && (|_zz_sub32_10)))) || _zz_sub32_12[0]));
  assign _zz__zz_sub32_13_1 = {23'd0, _zz__zz_sub32_13_2};
  assign _zz__zz_sub32_13_3 = (_zz__zz_sub32_13_4 - 27'h0000001);
  assign _zz__zz_sub32_13_4 = (27'h0000001 <<< _zz_sub32_9);
  assign _zz__zz_when_Fp16Ops_l492 = _zz__zz_when_Fp16Ops_l492_1;
  assign _zz__zz_when_Fp16Ops_l492_2 = a32[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_1 = {2'd0, _zz__zz_when_Fp16Ops_l492_2};
  assign _zz__zz_a32_to_fp16_4_1 = _zz__zz_a32_to_fp16_4_2;
  assign _zz__zz_a32_to_fp16_4 = _zz__zz_a32_to_fp16_4_1[4:0];
  assign _zz__zz_a32_to_fp16_4_2 = ($signed(6'h0e) - $signed(_zz__zz_a32_to_fp16_4_3));
  assign _zz__zz_a32_to_fp16_4_3 = _zz_when_Fp16Ops_l492[5:0];
  assign _zz__zz_a32_to_fp16_9 = (_zz__zz_a32_to_fp16_9_1 - 33'h000000001);
  assign _zz__zz_a32_to_fp16_9_1 = (33'h000000001 <<< _zz_a32_to_fp16_4);
  assign _zz__zz_a32_to_fp16_10 = {1'd0, _zz_a32_to_fp16_6};
  assign _zz__zz_a32_to_fp16_10_2 = (_zz_a32_to_fp16_7 && ((_zz_a32_to_fp16_8 || _zz_a32_to_fp16_9) || _zz_a32_to_fp16_6[0]));
  assign _zz__zz_a32_to_fp16_10_1 = {10'd0, _zz__zz_a32_to_fp16_10_2};
  assign _zz__zz_when_Fp16Ops_l518_2 = _zz__zz_when_Fp16Ops_l518_2_1;
  assign _zz__zz_when_Fp16Ops_l518_2_2 = _zz_when_Fp16Ops_l518_1;
  assign _zz__zz_when_Fp16Ops_l518_2_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_2_2};
  assign _zz__zz_a32_to_fp16 = _zz_when_Fp16Ops_l518_2[4 : 0];
  assign _zz__zz_when_Fp16Ops_l324_3 = (4'b0100 + _zz__zz_when_Fp16Ops_l324_3_1);
  assign _zz__zz_when_Fp16Ops_l324_3_1 = {1'd0, _zz_when_Fp16Ops_l324_2};
  assign _zz__zz_when_Fp16Ops_l324_3_2 = {1'd0, _zz_when_Fp16Ops_l324_2};
  assign _zz__zz_when_Fp16Ops_l324_4 = ((_zz_when_Fp16Ops_l90_43 ? _zz__zz_when_Fp16Ops_l324_4_1 : _zz__zz_when_Fp16Ops_l324_4_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l324_4_1 = (5'h08 + _zz__zz_when_Fp16Ops_l324_4_2);
  assign _zz__zz_when_Fp16Ops_l324_4_2 = {1'd0, _zz_when_Fp16Ops_l324_3};
  assign _zz__zz_when_Fp16Ops_l324_4_3 = {1'd0, _zz_when_Fp16Ops_l324_3};
  assign _zz__zz_when_Fp16Ops_l324 = (8'h71 - _zz__zz_when_Fp16Ops_l324_1);
  assign _zz__zz_when_Fp16Ops_l324_1 = {3'd0, _zz_when_Fp16Ops_l324_4};
  assign _zz__zz_when_Fp16Ops_l324_2 = (_zz__zz_when_Fp16Ops_l324_5 <<< _zz_when_Fp16Ops_l324_4);
  assign _zz__zz_when_Fp16Ops_l324_5 = {1'd0, _zz_when_Fp16Ops_l231};
  assign _zz__zz_when_Fp16Ops_l324_6 = (_zz__zz_when_Fp16Ops_l324_7 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l324_7 = {3'd0, _zz_when_Fp16Ops_l230};
  assign _zz__zz_when_Fp16Ops_l325_4 = (4'b0100 + _zz__zz_when_Fp16Ops_l325_4_1);
  assign _zz__zz_when_Fp16Ops_l325_4_1 = {1'd0, _zz_when_Fp16Ops_l325_3};
  assign _zz__zz_when_Fp16Ops_l325_4_2 = {1'd0, _zz_when_Fp16Ops_l325_3};
  assign _zz__zz_when_Fp16Ops_l325_5 = ((_zz_when_Fp16Ops_l90_50 ? _zz__zz_when_Fp16Ops_l325_5_1 : _zz__zz_when_Fp16Ops_l325_5_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l325_5_1 = (5'h08 + _zz__zz_when_Fp16Ops_l325_5_2);
  assign _zz__zz_when_Fp16Ops_l325_5_2 = {1'd0, _zz_when_Fp16Ops_l325_4};
  assign _zz__zz_when_Fp16Ops_l325_5_3 = {1'd0, _zz_when_Fp16Ops_l325_4};
  assign _zz__zz_when_Fp16Ops_l325_1 = (8'h71 - _zz__zz_when_Fp16Ops_l325_1_1);
  assign _zz__zz_when_Fp16Ops_l325_1_1 = {3'd0, _zz_when_Fp16Ops_l325_5};
  assign _zz__zz_when_Fp16Ops_l325_1_2 = (_zz__zz_when_Fp16Ops_l325_1_3 <<< _zz_when_Fp16Ops_l325_5);
  assign _zz__zz_when_Fp16Ops_l325_1_3 = {1'd0, _zz_when_Fp16Ops_l231_1};
  assign _zz__zz_when_Fp16Ops_l325_1_4 = (_zz__zz_when_Fp16Ops_l325_1_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l325_1_5 = {3'd0, _zz_when_Fp16Ops_l230_1};
  assign _zz__zz_when_Fp16Ops_l368_10 = _zz_when_Fp16Ops_l350_23[4:0];
  assign _zz__zz_when_Fp16Ops_l368_11 = (_zz__zz_when_Fp16Ops_l368_11_1 - 28'h0000001);
  assign _zz__zz_when_Fp16Ops_l368_11_1 = (28'h0000001 <<< _zz__zz_when_Fp16Ops_l368_11_2);
  assign _zz__zz_when_Fp16Ops_l368_11_2 = _zz_when_Fp16Ops_l350_23[4:0];
  assign _zz__zz_when_Fp16Ops_l368_12_1 = _zz_when_Fp16Ops_l368_11;
  assign _zz__zz_when_Fp16Ops_l368_12 = {26'd0, _zz__zz_when_Fp16Ops_l368_12_1};
  assign _zz__zz_when_Fp16Ops_l368_13 = {1'd0, _zz_when_Fp16Ops_l368_8};
  assign _zz__zz_when_Fp16Ops_l368_13_1 = {1'd0, _zz_when_Fp16Ops_l368_12};
  assign _zz__zz_when_Fp16Ops_l368_13_2 = {1'd0, _zz_when_Fp16Ops_l368_8};
  assign _zz__zz_when_Fp16Ops_l368_13_3 = {1'd0, _zz_when_Fp16Ops_l368_12};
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
  assign _zz__zz_when_Fp16Ops_l406_12 = (_zz_when_Fp16Ops_l377_32 - 6'h1a);
  assign _zz__zz_when_Fp16Ops_l515_1 = (_zz__zz_when_Fp16Ops_l515_1_1 - 29'h00000001);
  assign _zz__zz_when_Fp16Ops_l515_1_1 = (29'h00000001 <<< _zz_when_Fp16Ops_l406_12);
  assign _zz__zz_when_Fp16Ops_l406_11 = _zz__zz_when_Fp16Ops_l406_11_1;
  assign _zz__zz_when_Fp16Ops_l406_11_1 = {2'd0, _zz_when_Fp16Ops_l350_22};
  assign _zz__zz_when_Fp16Ops_l406_11_2 = _zz__zz_when_Fp16Ops_l406_11_3;
  assign _zz__zz_when_Fp16Ops_l406_11_3 = {5'd0, _zz_when_Fp16Ops_l406_12};
  assign _zz__zz_when_Fp16Ops_l406_13 = (6'h1a - _zz_when_Fp16Ops_l377_32);
  assign _zz__zz_when_Fp16Ops_l406_11_4 = _zz__zz_when_Fp16Ops_l406_11_5;
  assign _zz__zz_when_Fp16Ops_l406_11_5 = {2'd0, _zz_when_Fp16Ops_l350_22};
  assign _zz__zz_when_Fp16Ops_l406_11_6 = _zz__zz_when_Fp16Ops_l406_11_7;
  assign _zz__zz_when_Fp16Ops_l406_11_7 = {5'd0, _zz_when_Fp16Ops_l406_13};
  assign _zz__zz_when_Fp16Ops_l406_11_8 = {2'd0, _zz_when_Fp16Ops_l350_22};
  assign _zz__zz_when_Fp16Ops_l406_15 = {1'd0, _zz_when_Fp16Ops_l406_14};
  assign _zz__zz_when_Fp16Ops_l406_15_2 = (_zz_when_Fp16Ops_l406_10[2] && ((_zz_when_Fp16Ops_l406_10[1] || ((_zz_when_Fp16Ops_l406_10[0] || _zz_when_Fp16Ops_l368_11) || _zz_when_Fp16Ops_l515_1)) || _zz_when_Fp16Ops_l406_14[0]));
  assign _zz__zz_when_Fp16Ops_l406_15_1 = {23'd0, _zz__zz_when_Fp16Ops_l406_15_2};
  assign _zz__zz_when_Fp16Ops_l406_17 = _zz__zz_when_Fp16Ops_l406_17_1;
  assign _zz__zz_when_Fp16Ops_l406_17_2 = _zz_when_Fp16Ops_l406_16;
  assign _zz__zz_when_Fp16Ops_l406_17_1 = {9'd0, _zz__zz_when_Fp16Ops_l406_17_2};
  assign _zz__zz_when_Fp16Ops_l515 = _zz_when_Fp16Ops_l406_17[7 : 0];
  assign _zz__zz_when_Fp16Ops_l515_3 = _zz__zz_when_Fp16Ops_l515_3_1;
  assign _zz__zz_when_Fp16Ops_l515_3_1 = ($signed(10'h001) - $signed(_zz_when_Fp16Ops_l406_17));
  assign _zz__zz_when_Fp16Ops_l515_4 = _zz_when_Fp16Ops_l515_3[4:0];
  assign _zz__zz_when_Fp16Ops_l515_8 = {1'd0, _zz_when_Fp16Ops_l515_7};
  assign _zz__zz_when_Fp16Ops_l515_8_2 = (_zz_when_Fp16Ops_l515_6[1] && ((_zz_when_Fp16Ops_l515_6[0] || (((|(_zz_when_Fp16Ops_l515_5 & _zz__zz_when_Fp16Ops_l515_8_3[25 : 0])) || (_zz_when_Fp16Ops_l368_11 || _zz_when_Fp16Ops_l515_1)) || ((8'h1a < _zz_when_Fp16Ops_l515_3) && (|_zz_when_Fp16Ops_l515_5)))) || _zz_when_Fp16Ops_l515_7[0]));
  assign _zz__zz_when_Fp16Ops_l515_8_1 = {23'd0, _zz__zz_when_Fp16Ops_l515_8_2};
  assign _zz__zz_when_Fp16Ops_l515_8_3 = (_zz__zz_when_Fp16Ops_l515_8_4 - 27'h0000001);
  assign _zz__zz_when_Fp16Ops_l515_8_4 = (27'h0000001 <<< _zz_when_Fp16Ops_l515_4);
  assign _zz__zz_when_Fp16Ops_l492_1_1 = _zz__zz_when_Fp16Ops_l492_1_2;
  assign _zz__zz_when_Fp16Ops_l492_1_3 = _zz_when_Fp16Ops_l515[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_1_2 = {2'd0, _zz__zz_when_Fp16Ops_l492_1_3};
  assign _zz__zz_sum16_4_1 = _zz__zz_sum16_4_2;
  assign _zz__zz_sum16_4 = _zz__zz_sum16_4_1[4:0];
  assign _zz__zz_sum16_4_2 = ($signed(6'h0e) - $signed(_zz__zz_sum16_4_3));
  assign _zz__zz_sum16_4_3 = _zz_when_Fp16Ops_l492_1[5:0];
  assign _zz__zz_sum16_9 = (_zz__zz_sum16_9_1 - 33'h000000001);
  assign _zz__zz_sum16_9_1 = (33'h000000001 <<< _zz_sum16_4);
  assign _zz__zz_sum16_10 = {1'd0, _zz_sum16_6};
  assign _zz__zz_sum16_10_2 = (_zz_sum16_7 && ((_zz_sum16_8 || _zz_sum16_9) || _zz_sum16_6[0]));
  assign _zz__zz_sum16_10_1 = {10'd0, _zz__zz_sum16_10_2};
  assign _zz__zz_when_Fp16Ops_l518_5 = _zz__zz_when_Fp16Ops_l518_5_1;
  assign _zz__zz_when_Fp16Ops_l518_5_2 = _zz_when_Fp16Ops_l518_4;
  assign _zz__zz_when_Fp16Ops_l518_5_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_5_2};
  assign _zz__zz_sum16 = _zz_when_Fp16Ops_l518_5[4 : 0];
  assign _zz__zz_when_Fp16Ops_l579_3 = (4'b0100 + _zz__zz_when_Fp16Ops_l579_3_1);
  assign _zz__zz_when_Fp16Ops_l579_3_1 = {1'd0, _zz_when_Fp16Ops_l579_2};
  assign _zz__zz_when_Fp16Ops_l579_3_2 = {1'd0, _zz_when_Fp16Ops_l579_2};
  assign _zz__zz_when_Fp16Ops_l579_4 = ((_zz_when_Fp16Ops_l90_70 ? _zz__zz_when_Fp16Ops_l579_4_1 : _zz__zz_when_Fp16Ops_l579_4_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l579_4_1 = (5'h08 + _zz__zz_when_Fp16Ops_l579_4_2);
  assign _zz__zz_when_Fp16Ops_l579_4_2 = {1'd0, _zz_when_Fp16Ops_l579_3};
  assign _zz__zz_when_Fp16Ops_l579_4_3 = {1'd0, _zz_when_Fp16Ops_l579_3};
  assign _zz__zz_when_Fp16Ops_l579 = (8'h71 - _zz__zz_when_Fp16Ops_l579_1);
  assign _zz__zz_when_Fp16Ops_l579_1 = {3'd0, _zz_when_Fp16Ops_l579_4};
  assign _zz__zz_when_Fp16Ops_l579_2 = (_zz__zz_when_Fp16Ops_l579_5 <<< _zz_when_Fp16Ops_l579_4);
  assign _zz__zz_when_Fp16Ops_l579_5 = {1'd0, _zz_when_Fp16Ops_l231_2};
  assign _zz__zz_when_Fp16Ops_l579_6 = (_zz__zz_when_Fp16Ops_l579_7 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l579_7 = {3'd0, _zz_when_Fp16Ops_l230_2};
  assign _zz__zz_when_Fp16Ops_l579_8 = (4'b0100 + _zz__zz_when_Fp16Ops_l579_8_1);
  assign _zz__zz_when_Fp16Ops_l579_8_1 = {1'd0, _zz_when_Fp16Ops_l579_7};
  assign _zz__zz_when_Fp16Ops_l579_8_2 = {1'd0, _zz_when_Fp16Ops_l579_7};
  assign _zz__zz_when_Fp16Ops_l579_9 = ((_zz_when_Fp16Ops_l90_77 ? _zz__zz_when_Fp16Ops_l579_9_1 : _zz__zz_when_Fp16Ops_l579_9_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l579_9_1 = (5'h08 + _zz__zz_when_Fp16Ops_l579_9_2);
  assign _zz__zz_when_Fp16Ops_l579_9_2 = {1'd0, _zz_when_Fp16Ops_l579_8};
  assign _zz__zz_when_Fp16Ops_l579_9_3 = {1'd0, _zz_when_Fp16Ops_l579_8};
  assign _zz__zz_when_Fp16Ops_l579_5_1 = (8'h71 - _zz__zz_when_Fp16Ops_l579_5_2);
  assign _zz__zz_when_Fp16Ops_l579_5_2 = {3'd0, _zz_when_Fp16Ops_l579_9};
  assign _zz__zz_when_Fp16Ops_l579_5_3 = (_zz__zz_when_Fp16Ops_l579_5_4 <<< _zz_when_Fp16Ops_l579_9);
  assign _zz__zz_when_Fp16Ops_l579_5_4 = {1'd0, _zz_when_Fp16Ops_l231_3};
  assign _zz__zz_when_Fp16Ops_l579_5_5 = (_zz__zz_when_Fp16Ops_l579_5_6 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l579_5_6 = {3'd0, _zz_when_Fp16Ops_l230_3};
  assign _zz__zz_when_Fp16Ops_l626_24 = (4'b0100 + _zz__zz_when_Fp16Ops_l626_24_1);
  assign _zz__zz_when_Fp16Ops_l626_24_1 = {1'd0, _zz_when_Fp16Ops_l626_23};
  assign _zz__zz_when_Fp16Ops_l626_24_2 = {1'd0, _zz_when_Fp16Ops_l626_23};
  assign _zz__zz_when_Fp16Ops_l626_25 = (5'h08 + _zz__zz_when_Fp16Ops_l626_25_1);
  assign _zz__zz_when_Fp16Ops_l626_25_1 = {1'd0, _zz_when_Fp16Ops_l626_24};
  assign _zz__zz_when_Fp16Ops_l626_25_2 = {1'd0, _zz_when_Fp16Ops_l626_24};
  assign _zz__zz_when_Fp16Ops_l626_27 = (4'b0100 + _zz__zz_when_Fp16Ops_l626_27_1);
  assign _zz__zz_when_Fp16Ops_l626_27_1 = {1'd0, _zz_when_Fp16Ops_l626_26};
  assign _zz__zz_when_Fp16Ops_l626_27_2 = {1'd0, _zz_when_Fp16Ops_l626_26};
  assign _zz__zz_when_Fp16Ops_l626_28 = (6'h20 + _zz__zz_when_Fp16Ops_l626_28_1);
  assign _zz__zz_when_Fp16Ops_l626_28_2 = (_zz_when_Fp16Ops_l90_93 ? _zz__zz_when_Fp16Ops_l626_28_3 : _zz__zz_when_Fp16Ops_l626_28_5);
  assign _zz__zz_when_Fp16Ops_l626_28_1 = {1'd0, _zz__zz_when_Fp16Ops_l626_28_2};
  assign _zz__zz_when_Fp16Ops_l626_28_3 = (5'h08 + _zz__zz_when_Fp16Ops_l626_28_4);
  assign _zz__zz_when_Fp16Ops_l626_28_4 = {1'd0, _zz_when_Fp16Ops_l626_27};
  assign _zz__zz_when_Fp16Ops_l626_28_5 = {1'd0, _zz_when_Fp16Ops_l626_27};
  assign _zz__zz_when_Fp16Ops_l626_28_6 = (6'h10 + _zz__zz_when_Fp16Ops_l626_28_7);
  assign _zz__zz_when_Fp16Ops_l626_28_7 = {1'd0, _zz_when_Fp16Ops_l626_25};
  assign _zz__zz_when_Fp16Ops_l626_28_8 = {1'd0, _zz_when_Fp16Ops_l626_25};
  assign _zz__zz_when_Fp16Ops_l626_29 = ($signed(_zz__zz_when_Fp16Ops_l626_29_1) - $signed(10'h07e));
  assign _zz__zz_when_Fp16Ops_l626_29_1 = ($signed(_zz__zz_when_Fp16Ops_l626_29_2) + $signed(_zz__zz_when_Fp16Ops_l626_29_5));
  assign _zz__zz_when_Fp16Ops_l626_29_2 = _zz__zz_when_Fp16Ops_l626_29_3;
  assign _zz__zz_when_Fp16Ops_l626_29_4 = (_zz_when_Fp16Ops_l626_19 ? 8'h01 : _zz_when_Fp16Ops_l626_15);
  assign _zz__zz_when_Fp16Ops_l626_29_3 = {2'd0, _zz__zz_when_Fp16Ops_l626_29_4};
  assign _zz__zz_when_Fp16Ops_l626_29_5 = _zz__zz_when_Fp16Ops_l626_29_6;
  assign _zz__zz_when_Fp16Ops_l626_29_7 = (_zz_when_Fp16Ops_l626_20 ? 8'h01 : _zz_when_Fp16Ops_l626_16);
  assign _zz__zz_when_Fp16Ops_l626_29_6 = {2'd0, _zz__zz_when_Fp16Ops_l626_29_7};
  assign _zz__zz_when_Fp16Ops_l626_29_8 = _zz__zz_when_Fp16Ops_l626_29_9;
  assign _zz__zz_when_Fp16Ops_l626_29_9 = {4'd0, _zz_when_Fp16Ops_l626_28};
  assign _zz__zz_when_Fp16Ops_l515_14 = {1'd0, _zz_when_Fp16Ops_l515_13};
  assign _zz__zz_when_Fp16Ops_l515_14_2 = (_zz_when_Fp16Ops_l515_12[23] && ((_zz_when_Fp16Ops_l515_12[22] || (|_zz_when_Fp16Ops_l515_12[21 : 0])) || _zz_when_Fp16Ops_l515_13[0]));
  assign _zz__zz_when_Fp16Ops_l515_14_1 = {23'd0, _zz__zz_when_Fp16Ops_l515_14_2};
  assign _zz__zz_when_Fp16Ops_l622_2_1 = _zz__zz_when_Fp16Ops_l622_2_2;
  assign _zz__zz_when_Fp16Ops_l622_2_3 = _zz_when_Fp16Ops_l622_1;
  assign _zz__zz_when_Fp16Ops_l622_2_2 = {9'd0, _zz__zz_when_Fp16Ops_l622_2_3};
  assign _zz__zz_when_Fp16Ops_l515_10 = _zz_when_Fp16Ops_l622_2[7 : 0];
  assign _zz__zz_when_Fp16Ops_l515_15 = _zz__zz_when_Fp16Ops_l515_15_1;
  assign _zz__zz_when_Fp16Ops_l515_15_1 = ($signed(10'h001) - $signed(_zz_when_Fp16Ops_l626_29));
  assign _zz__zz_when_Fp16Ops_l515_16 = _zz_when_Fp16Ops_l515_15[4:0];
  assign _zz__zz_when_Fp16Ops_l515_20 = {1'd0, _zz_when_Fp16Ops_l515_19};
  assign _zz__zz_when_Fp16Ops_l515_20_2 = (_zz_when_Fp16Ops_l515_18[1] && ((_zz_when_Fp16Ops_l515_18[0] || (((|(_zz_when_Fp16Ops_l515_17 & _zz__zz_when_Fp16Ops_l515_20_3[25 : 0])) || (|_zz_when_Fp16Ops_l515_12[23 : 0])) || ((8'h1a < _zz_when_Fp16Ops_l515_15) && (|_zz_when_Fp16Ops_l515_17)))) || _zz_when_Fp16Ops_l515_19[0]));
  assign _zz__zz_when_Fp16Ops_l515_20_1 = {23'd0, _zz__zz_when_Fp16Ops_l515_20_2};
  assign _zz__zz_when_Fp16Ops_l515_20_3 = (_zz__zz_when_Fp16Ops_l515_20_4 - 27'h0000001);
  assign _zz__zz_when_Fp16Ops_l515_20_4 = (27'h0000001 <<< _zz_when_Fp16Ops_l515_16);
  assign _zz__zz_when_Fp16Ops_l492_2_1 = _zz__zz_when_Fp16Ops_l492_2_2;
  assign _zz__zz_when_Fp16Ops_l492_2_3 = _zz_when_Fp16Ops_l515_10[30 : 23];
  assign _zz__zz_when_Fp16Ops_l492_2_2 = {2'd0, _zz__zz_when_Fp16Ops_l492_2_3};
  assign _zz__zz_prod16_4_1 = _zz__zz_prod16_4_2;
  assign _zz__zz_prod16_4 = _zz__zz_prod16_4_1[4:0];
  assign _zz__zz_prod16_4_2 = ($signed(6'h0e) - $signed(_zz__zz_prod16_4_3));
  assign _zz__zz_prod16_4_3 = _zz_when_Fp16Ops_l492_2[5:0];
  assign _zz__zz_prod16_9 = (_zz__zz_prod16_9_1 - 33'h000000001);
  assign _zz__zz_prod16_9_1 = (33'h000000001 <<< _zz_prod16_4);
  assign _zz__zz_prod16_10 = {1'd0, _zz_prod16_6};
  assign _zz__zz_prod16_10_2 = (_zz_prod16_7 && ((_zz_prod16_8 || _zz_prod16_9) || _zz_prod16_6[0]));
  assign _zz__zz_prod16_10_1 = {10'd0, _zz__zz_prod16_10_2};
  assign _zz__zz_when_Fp16Ops_l518_8 = _zz__zz_when_Fp16Ops_l518_8_1;
  assign _zz__zz_when_Fp16Ops_l518_8_2 = _zz_when_Fp16Ops_l518_7;
  assign _zz__zz_when_Fp16Ops_l518_8_1 = {9'd0, _zz__zz_when_Fp16Ops_l518_8_2};
  assign _zz__zz_prod16 = _zz_when_Fp16Ops_l518_8[4 : 0];
  assign _zz_when_Fp16Ops_l315 = a32[31];
  assign _zz_when_Fp16Ops_l315_1 = b32[31];
  assign _zz_when_Fp16Ops_l350 = a32[30 : 23];
  assign _zz_when_Fp16Ops_l350_1 = b32[30 : 23];
  assign when_Fp16Ops_l324 = (a32[30 : 0] == 31'h0);
  assign when_Fp16Ops_l325 = (b32[30 : 0] == 31'h0);
  assign when_Fp16Ops_l318 = ((a32[30 : 23] == 8'hff) && (a32[22 : 0] == 23'h0));
  assign when_Fp16Ops_l319 = ((b32[30 : 23] == 8'hff) && (b32[22 : 0] == 23'h0));
  assign when_Fp16Ops_l313 = (((a32[30 : 23] == 8'hff) && (a32[22 : 0] != 23'h0)) || ((b32[30 : 23] == 8'hff) && (b32[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l313) begin
      _zz_sum32 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l314) begin
        if(when_Fp16Ops_l315) begin
          _zz_sum32 = 32'h7fc00000;
        end else begin
          _zz_sum32 = a32;
        end
      end else begin
        if(when_Fp16Ops_l318) begin
          _zz_sum32 = a32;
        end else begin
          if(when_Fp16Ops_l319) begin
            _zz_sum32 = b32;
          end else begin
            if(when_Fp16Ops_l320) begin
              _zz_sum32 = {(_zz_when_Fp16Ops_l315 && _zz_when_Fp16Ops_l315_1),31'h0};
            end else begin
              if(when_Fp16Ops_l324) begin
                _zz_sum32 = b32;
              end else begin
                if(when_Fp16Ops_l325) begin
                  _zz_sum32 = a32;
                end else begin
                  if(when_Fp16Ops_l368) begin
                    _zz_sum32 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l406) begin
                      _zz_sum32 = {{_zz_when_Fp16Ops_l364_3,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l409) begin
                        _zz_sum32 = {{_zz_when_Fp16Ops_l364_3,_zz__zz_sum32},_zz_sum32_7};
                      end else begin
                        if(when_Fp16Ops_l412) begin
                          _zz_sum32 = {{_zz_when_Fp16Ops_l364_3,(_zz_sum32_14 ? 8'h01 : 8'h0)},(_zz_sum32_14 ? 23'h0 : _zz_sum32_13[22 : 0])};
                        end else begin
                          _zz_sum32 = {_zz_when_Fp16Ops_l364_3,31'h0};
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
  assign _zz_when_Fp16Ops_l364 = {(_zz_when_Fp16Ops_l350_2 ? 1'b0 : 1'b1),a32[22 : 0]};
  assign _zz_when_Fp16Ops_l364_1 = {(_zz_when_Fp16Ops_l350_3 ? 1'b0 : 1'b1),b32[22 : 0]};
  assign _zz_when_Fp16Ops_l364_2 = ((_zz_when_Fp16Ops_l350_4 < _zz_when_Fp16Ops_l350_5) || ((_zz_when_Fp16Ops_l350_5 == _zz_when_Fp16Ops_l350_4) && (_zz_when_Fp16Ops_l364 < _zz_when_Fp16Ops_l364_1)));
  assign _zz_when_Fp16Ops_l364_3 = (_zz_when_Fp16Ops_l364_2 ? _zz_when_Fp16Ops_l315_1 : _zz_when_Fp16Ops_l315);
  assign _zz_when_Fp16Ops_l350_6 = (_zz_when_Fp16Ops_l364_2 ? _zz_when_Fp16Ops_l350_5 : _zz_when_Fp16Ops_l350_4);
  assign _zz_when_Fp16Ops_l350_7 = (_zz_when_Fp16Ops_l350_6 - (_zz_when_Fp16Ops_l364_2 ? _zz_when_Fp16Ops_l350_4 : _zz_when_Fp16Ops_l350_5));
  assign _zz_when_Fp16Ops_l368 = {(_zz_when_Fp16Ops_l364_2 ? _zz_when_Fp16Ops_l364_1 : _zz_when_Fp16Ops_l364),3'b000};
  assign _zz_sum32_1 = {(_zz_when_Fp16Ops_l364_2 ? _zz_when_Fp16Ops_l364 : _zz_when_Fp16Ops_l364_1),3'b000};
  assign when_Fp16Ops_l350 = (8'h1b <= _zz_when_Fp16Ops_l350_7);
  always @(*) begin
    if(when_Fp16Ops_l350) begin
      _zz_when_Fp16Ops_l368_1 = 27'h0;
    end else begin
      _zz_when_Fp16Ops_l368_1 = (_zz_sum32_1 >>> _zz__zz_when_Fp16Ops_l368_1);
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l350) begin
      _zz_sum32_2 = (|_zz_sum32_1);
    end else begin
      _zz_sum32_2 = (|(_zz_sum32_1 & _zz__zz_sum32_2[26 : 0]));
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
  assign _zz_when_Fp16Ops_l90 = (_zz_when_Fp16Ops_l377_3 ? _zz_when_Fp16Ops_l377_1[15 : 0] : _zz_when_Fp16Ops_l377_2);
  assign _zz_when_Fp16Ops_l90_1 = _zz_when_Fp16Ops_l90[15 : 8];
  assign _zz_when_Fp16Ops_l90_2 = (_zz_when_Fp16Ops_l90_1 == 8'h0);
  assign _zz_when_Fp16Ops_l90_3 = (_zz_when_Fp16Ops_l90_2 ? _zz_when_Fp16Ops_l90[7 : 0] : _zz_when_Fp16Ops_l90_1);
  assign _zz_when_Fp16Ops_l90_4 = _zz_when_Fp16Ops_l90_3[7 : 4];
  assign _zz_when_Fp16Ops_l90_5 = (_zz_when_Fp16Ops_l90_4 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_6 = (_zz_when_Fp16Ops_l90_5 ? _zz_when_Fp16Ops_l90_3[3 : 0] : _zz_when_Fp16Ops_l90_4);
  assign when_Fp16Ops_l90 = _zz_when_Fp16Ops_l90_6[3];
  always @(*) begin
    if(when_Fp16Ops_l90) begin
      _zz_when_Fp16Ops_l377_4 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92) begin
        _zz_when_Fp16Ops_l377_4 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94) begin
          _zz_when_Fp16Ops_l377_4 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96) begin
            _zz_when_Fp16Ops_l377_4 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l377_4 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92 = _zz_when_Fp16Ops_l90_6[2];
  assign when_Fp16Ops_l94 = _zz_when_Fp16Ops_l90_6[1];
  assign when_Fp16Ops_l96 = _zz_when_Fp16Ops_l90_6[0];
  assign _zz_when_Fp16Ops_l377_5 = (_zz_when_Fp16Ops_l90_5 ? _zz__zz_when_Fp16Ops_l377_5 : _zz__zz_when_Fp16Ops_l377_5_2);
  assign _zz_when_Fp16Ops_l377_6 = (_zz_when_Fp16Ops_l90_2 ? _zz__zz_when_Fp16Ops_l377_6 : _zz__zz_when_Fp16Ops_l377_6_2);
  assign _zz_when_Fp16Ops_l90_7 = _zz_when_Fp16Ops_l377[15 : 0];
  assign _zz_when_Fp16Ops_l90_8 = _zz_when_Fp16Ops_l90_7[15 : 8];
  assign _zz_when_Fp16Ops_l377_7 = (_zz_when_Fp16Ops_l90_8 == 8'h0);
  assign _zz_when_Fp16Ops_l90_9 = (_zz_when_Fp16Ops_l377_7 ? _zz_when_Fp16Ops_l90_7[7 : 0] : _zz_when_Fp16Ops_l90_8);
  assign _zz_when_Fp16Ops_l90_10 = _zz_when_Fp16Ops_l90_9[7 : 4];
  assign _zz_when_Fp16Ops_l90_11 = (_zz_when_Fp16Ops_l90_10 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_12 = (_zz_when_Fp16Ops_l90_11 ? _zz_when_Fp16Ops_l90_9[3 : 0] : _zz_when_Fp16Ops_l90_10);
  assign when_Fp16Ops_l90_1 = _zz_when_Fp16Ops_l90_12[3];
  always @(*) begin
    if(when_Fp16Ops_l90_1) begin
      _zz_when_Fp16Ops_l377_8 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_1) begin
        _zz_when_Fp16Ops_l377_8 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_1) begin
          _zz_when_Fp16Ops_l377_8 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_1) begin
            _zz_when_Fp16Ops_l377_8 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l377_8 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_1 = _zz_when_Fp16Ops_l90_12[2];
  assign when_Fp16Ops_l94_1 = _zz_when_Fp16Ops_l90_12[1];
  assign when_Fp16Ops_l96_1 = _zz_when_Fp16Ops_l90_12[0];
  assign _zz_when_Fp16Ops_l377_9 = (_zz_when_Fp16Ops_l90_11 ? _zz__zz_when_Fp16Ops_l377_9 : _zz__zz_when_Fp16Ops_l377_9_2);
  assign _zz_when_Fp16Ops_l377_10 = (6'h2f - ((_zz_when_Fp16Ops_l377_1 == 32'h0) ? _zz__zz_when_Fp16Ops_l377_10 : (_zz_when_Fp16Ops_l377_3 ? _zz__zz_when_Fp16Ops_l377_10_6 : _zz__zz_when_Fp16Ops_l377_10_8)));
  assign when_Fp16Ops_l377 = (6'h1a < _zz_when_Fp16Ops_l377_10);
  assign _zz_when_Fp16Ops_l406_1 = _zz__zz_when_Fp16Ops_l406_1[4:0];
  always @(*) begin
    if(when_Fp16Ops_l377) begin
      _zz_sum32_3 = (_zz_when_Fp16Ops_l368_3 >>> _zz_when_Fp16Ops_l406_1);
    end else begin
      if(when_Fp16Ops_l383) begin
        _zz_sum32_3 = (_zz_when_Fp16Ops_l368_3 <<< _zz_when_Fp16Ops_l406_2);
      end else begin
        _zz_sum32_3 = _zz_when_Fp16Ops_l368_3;
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l377) begin
      _zz_sum32_4 = (|(_zz_when_Fp16Ops_l368_3 & _zz__zz_sum32_4[27 : 0]));
    end else begin
      if(when_Fp16Ops_l383) begin
        _zz_sum32_4 = 1'b0;
      end else begin
        _zz_sum32_4 = 1'b0;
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
  assign _zz_sum32_5 = _zz_sum32_3[25 : 3];
  assign _zz_sum32_6 = (_zz__zz_sum32_6 + _zz__zz_sum32_6_1);
  assign _zz_when_Fp16Ops_l406_3 = _zz_sum32_6[23];
  assign _zz_when_Fp16Ops_l406_4 = ($signed(_zz_when_Fp16Ops_l406) + $signed(_zz__zz_when_Fp16Ops_l406_4_1));
  assign _zz_sum32_7 = (_zz_when_Fp16Ops_l406_3 ? 23'h0 : _zz_sum32_6[22 : 0]);
  assign when_Fp16Ops_l406 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l406_4));
  assign _zz_sum32_8 = _zz__zz_sum32_8[7:0];
  assign _zz_sum32_9 = ((8'h1a < _zz_sum32_8) ? 5'h1a : _zz__zz_sum32_9);
  assign _zz_sum32_10 = {{1'b1,_zz_sum32_7},2'b00};
  assign _zz_sum32_11 = (_zz_sum32_10 >>> _zz_sum32_9);
  assign _zz_sum32_12 = _zz_sum32_11[24 : 2];
  assign _zz_sum32_13 = (_zz__zz_sum32_13 + _zz__zz_sum32_13_1);
  assign _zz_sum32_14 = _zz_sum32_13[23];
  assign when_Fp16Ops_l409 = ($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l406_4));
  assign when_Fp16Ops_l412 = ($signed(10'h36b) <= $signed(_zz_when_Fp16Ops_l406_4));
  assign when_Fp16Ops_l314 = (when_Fp16Ops_l318 && when_Fp16Ops_l319);
  assign when_Fp16Ops_l320 = (when_Fp16Ops_l324 && when_Fp16Ops_l325);
  assign sum32 = _zz_sum32;
  assign _zz_when_Fp16Ops_l626 = a32[30 : 23];
  assign _zz_when_Fp16Ops_l626_1 = b32[30 : 23];
  assign _zz_when_Fp16Ops_l626_2 = a32[22 : 0];
  assign _zz_when_Fp16Ops_l626_3 = b32[22 : 0];
  assign _zz_when_Fp16Ops_l581 = (a32[30 : 0] == 31'h0);
  assign _zz_when_Fp16Ops_l581_1 = (b32[30 : 0] == 31'h0);
  assign _zz_when_Fp16Ops_l581_2 = ((a32[30 : 23] == 8'hff) && (a32[22 : 0] == 23'h0));
  assign _zz_when_Fp16Ops_l581_3 = ((b32[30 : 23] == 8'hff) && (b32[22 : 0] == 23'h0));
  assign _zz_when_Fp16Ops_l626_4 = ((_zz_when_Fp16Ops_l626 == 8'h0) && (_zz_when_Fp16Ops_l626_2 != 23'h0));
  assign _zz_when_Fp16Ops_l626_5 = ((_zz_when_Fp16Ops_l626_1 == 8'h0) && (_zz_when_Fp16Ops_l626_3 != 23'h0));
  assign _zz_prod32_1 = (a32[31] ^ b32[31]);
  assign when_Fp16Ops_l579 = (((a32[30 : 23] == 8'hff) && (a32[22 : 0] != 23'h0)) || ((b32[30 : 23] == 8'hff) && (b32[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l579) begin
      _zz_prod32 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l581) begin
        _zz_prod32 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l583) begin
          _zz_prod32 = {{_zz_prod32_1,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l585) begin
            _zz_prod32 = {_zz_prod32_1,31'h0};
          end else begin
            if(when_Fp16Ops_l622) begin
              _zz_prod32 = {{_zz_prod32_1,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l624) begin
                _zz_prod32 = {{_zz_prod32_1,_zz__zz_prod32},(_zz_prod32_6 ? 23'h0 : _zz_prod32_5[22 : 0])};
              end else begin
                if(when_Fp16Ops_l626) begin
                  _zz_prod32 = {{_zz_prod32_1,(_zz_prod32_13 ? 8'h01 : 8'h0)},(_zz_prod32_13 ? 23'h0 : _zz_prod32_12[22 : 0])};
                end else begin
                  _zz_prod32 = {_zz_prod32_1,31'h0};
                end
              end
            end
          end
        end
      end
    end
  end

  assign _zz_prod32_2 = ((_zz_when_Fp16Ops_l626_4 ? {1'b0,_zz_when_Fp16Ops_l626_2} : {1'b1,_zz_when_Fp16Ops_l626_2}) * (_zz_when_Fp16Ops_l626_5 ? {1'b0,_zz_when_Fp16Ops_l626_3} : {1'b1,_zz_when_Fp16Ops_l626_3}));
  assign _zz_when_Fp16Ops_l626_6 = _zz_prod32_2[47 : 16];
  assign _zz_when_Fp16Ops_l90_13 = _zz_when_Fp16Ops_l626_6[31 : 16];
  assign _zz_when_Fp16Ops_l626_7 = (_zz_when_Fp16Ops_l90_13 == 16'h0);
  assign _zz_when_Fp16Ops_l90_14 = (_zz_when_Fp16Ops_l626_7 ? _zz_when_Fp16Ops_l626_6[15 : 0] : _zz_when_Fp16Ops_l90_13);
  assign _zz_when_Fp16Ops_l90_15 = _zz_when_Fp16Ops_l90_14[15 : 8];
  assign _zz_when_Fp16Ops_l90_16 = (_zz_when_Fp16Ops_l90_15 == 8'h0);
  assign _zz_when_Fp16Ops_l90_17 = (_zz_when_Fp16Ops_l90_16 ? _zz_when_Fp16Ops_l90_14[7 : 0] : _zz_when_Fp16Ops_l90_15);
  assign _zz_when_Fp16Ops_l90_18 = _zz_when_Fp16Ops_l90_17[7 : 4];
  assign _zz_when_Fp16Ops_l90_19 = (_zz_when_Fp16Ops_l90_18 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_20 = (_zz_when_Fp16Ops_l90_19 ? _zz_when_Fp16Ops_l90_17[3 : 0] : _zz_when_Fp16Ops_l90_18);
  assign when_Fp16Ops_l90_2 = _zz_when_Fp16Ops_l90_20[3];
  always @(*) begin
    if(when_Fp16Ops_l90_2) begin
      _zz_when_Fp16Ops_l626_8 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_2) begin
        _zz_when_Fp16Ops_l626_8 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_2) begin
          _zz_when_Fp16Ops_l626_8 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_2) begin
            _zz_when_Fp16Ops_l626_8 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l626_8 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_2 = _zz_when_Fp16Ops_l90_20[2];
  assign when_Fp16Ops_l94_2 = _zz_when_Fp16Ops_l90_20[1];
  assign when_Fp16Ops_l96_2 = _zz_when_Fp16Ops_l90_20[0];
  assign _zz_when_Fp16Ops_l626_9 = (_zz_when_Fp16Ops_l90_19 ? _zz__zz_when_Fp16Ops_l626_9 : _zz__zz_when_Fp16Ops_l626_9_2);
  assign _zz_when_Fp16Ops_l626_10 = (_zz_when_Fp16Ops_l90_16 ? _zz__zz_when_Fp16Ops_l626_10 : _zz__zz_when_Fp16Ops_l626_10_2);
  assign _zz_when_Fp16Ops_l90_21 = _zz_prod32_2[15 : 0];
  assign _zz_when_Fp16Ops_l90_22 = _zz_when_Fp16Ops_l90_21[15 : 8];
  assign _zz_when_Fp16Ops_l90_23 = (_zz_when_Fp16Ops_l90_22 == 8'h0);
  assign _zz_when_Fp16Ops_l90_24 = (_zz_when_Fp16Ops_l90_23 ? _zz_when_Fp16Ops_l90_21[7 : 0] : _zz_when_Fp16Ops_l90_22);
  assign _zz_when_Fp16Ops_l90_25 = _zz_when_Fp16Ops_l90_24[7 : 4];
  assign _zz_when_Fp16Ops_l90_26 = (_zz_when_Fp16Ops_l90_25 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_27 = (_zz_when_Fp16Ops_l90_26 ? _zz_when_Fp16Ops_l90_24[3 : 0] : _zz_when_Fp16Ops_l90_25);
  assign when_Fp16Ops_l90_3 = _zz_when_Fp16Ops_l90_27[3];
  always @(*) begin
    if(when_Fp16Ops_l90_3) begin
      _zz_when_Fp16Ops_l626_11 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_3) begin
        _zz_when_Fp16Ops_l626_11 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_3) begin
          _zz_when_Fp16Ops_l626_11 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_3) begin
            _zz_when_Fp16Ops_l626_11 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l626_11 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_3 = _zz_when_Fp16Ops_l90_27[2];
  assign when_Fp16Ops_l94_3 = _zz_when_Fp16Ops_l90_27[1];
  assign when_Fp16Ops_l96_3 = _zz_when_Fp16Ops_l90_27[0];
  assign _zz_when_Fp16Ops_l626_12 = (_zz_when_Fp16Ops_l90_26 ? _zz__zz_when_Fp16Ops_l626_12 : _zz__zz_when_Fp16Ops_l626_12_2);
  assign _zz_when_Fp16Ops_l626_13 = ((_zz_when_Fp16Ops_l626_6 == 32'h0) ? _zz__zz_when_Fp16Ops_l626_13 : (_zz_when_Fp16Ops_l626_7 ? _zz__zz_when_Fp16Ops_l626_13_6 : _zz__zz_when_Fp16Ops_l626_13_8));
  assign _zz_prod32_3 = (_zz_prod32_2 <<< _zz_when_Fp16Ops_l626_13);
  assign _zz_when_Fp16Ops_l626_14 = ($signed(_zz__zz_when_Fp16Ops_l626_14) - $signed(_zz__zz_when_Fp16Ops_l626_14_8));
  assign _zz_prod32_4 = _zz_prod32_3[46 : 24];
  assign _zz_prod32_5 = (_zz__zz_prod32_5 + _zz__zz_prod32_5_1);
  assign _zz_prod32_6 = _zz_prod32_5[23];
  assign _zz_when_Fp16Ops_l622 = ($signed(_zz_when_Fp16Ops_l626_14) + $signed(_zz__zz_when_Fp16Ops_l622));
  assign when_Fp16Ops_l622 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l622));
  assign _zz_prod32_7 = _zz__zz_prod32_7[7:0];
  assign _zz_prod32_8 = ((8'h1a < _zz_prod32_7) ? 5'h1a : _zz__zz_prod32_8);
  assign _zz_prod32_9 = {_zz_prod32_3[47 : 24],2'b00};
  assign _zz_prod32_10 = (_zz_prod32_9 >>> _zz_prod32_8);
  assign _zz_prod32_11 = _zz_prod32_10[24 : 2];
  assign _zz_prod32_12 = (_zz__zz_prod32_12 + _zz__zz_prod32_12_1);
  assign _zz_prod32_13 = _zz_prod32_12[23];
  assign when_Fp16Ops_l624 = ($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l622));
  assign when_Fp16Ops_l626 = ($signed(10'h36b) <= $signed(_zz_when_Fp16Ops_l626_14));
  assign when_Fp16Ops_l581 = ((_zz_when_Fp16Ops_l581_2 && _zz_when_Fp16Ops_l581_1) || (_zz_when_Fp16Ops_l581 && _zz_when_Fp16Ops_l581_3));
  assign when_Fp16Ops_l583 = (_zz_when_Fp16Ops_l581_2 || _zz_when_Fp16Ops_l581_3);
  assign when_Fp16Ops_l585 = (_zz_when_Fp16Ops_l581 || _zz_when_Fp16Ops_l581_1);
  assign prod32 = _zz_prod32;
  assign _zz_when_Fp16Ops_l325 = {(! b32[31]),b32[30 : 0]};
  assign _zz_when_Fp16Ops_l315_2 = a32[31];
  assign _zz_when_Fp16Ops_l315_3 = _zz_when_Fp16Ops_l325[31];
  assign _zz_when_Fp16Ops_l350_8 = a32[30 : 23];
  assign _zz_when_Fp16Ops_l350_9 = _zz_when_Fp16Ops_l325[30 : 23];
  assign when_Fp16Ops_l324_1 = (a32[30 : 0] == 31'h0);
  assign when_Fp16Ops_l325_1 = (_zz_when_Fp16Ops_l325[30 : 0] == 31'h0);
  assign when_Fp16Ops_l318_1 = ((a32[30 : 23] == 8'hff) && (a32[22 : 0] == 23'h0));
  assign when_Fp16Ops_l319_1 = ((_zz_when_Fp16Ops_l325[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l325[22 : 0] == 23'h0));
  assign when_Fp16Ops_l313_1 = (((a32[30 : 23] == 8'hff) && (a32[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l325[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l325[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l313_1) begin
      _zz_sub32 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l314_1) begin
        if(when_Fp16Ops_l315_1) begin
          _zz_sub32 = 32'h7fc00000;
        end else begin
          _zz_sub32 = a32;
        end
      end else begin
        if(when_Fp16Ops_l318_1) begin
          _zz_sub32 = a32;
        end else begin
          if(when_Fp16Ops_l319_1) begin
            _zz_sub32 = _zz_when_Fp16Ops_l325;
          end else begin
            if(when_Fp16Ops_l320_1) begin
              _zz_sub32 = {(_zz_when_Fp16Ops_l315_2 && _zz_when_Fp16Ops_l315_3),31'h0};
            end else begin
              if(when_Fp16Ops_l324_1) begin
                _zz_sub32 = _zz_when_Fp16Ops_l325;
              end else begin
                if(when_Fp16Ops_l325_1) begin
                  _zz_sub32 = a32;
                end else begin
                  if(when_Fp16Ops_l368_1) begin
                    _zz_sub32 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l406_1) begin
                      _zz_sub32 = {{_zz_when_Fp16Ops_l364_7,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l409_1) begin
                        _zz_sub32 = {{_zz_when_Fp16Ops_l364_7,_zz__zz_sub32},_zz_sub32_7};
                      end else begin
                        if(when_Fp16Ops_l412_1) begin
                          _zz_sub32 = {{_zz_when_Fp16Ops_l364_7,(_zz_sub32_14 ? 8'h01 : 8'h0)},(_zz_sub32_14 ? 23'h0 : _zz_sub32_13[22 : 0])};
                        end else begin
                          _zz_sub32 = {_zz_when_Fp16Ops_l364_7,31'h0};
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
  assign _zz_when_Fp16Ops_l364_4 = {(_zz_when_Fp16Ops_l350_10 ? 1'b0 : 1'b1),a32[22 : 0]};
  assign _zz_when_Fp16Ops_l364_5 = {(_zz_when_Fp16Ops_l350_11 ? 1'b0 : 1'b1),_zz_when_Fp16Ops_l325[22 : 0]};
  assign _zz_when_Fp16Ops_l364_6 = ((_zz_when_Fp16Ops_l350_12 < _zz_when_Fp16Ops_l350_13) || ((_zz_when_Fp16Ops_l350_13 == _zz_when_Fp16Ops_l350_12) && (_zz_when_Fp16Ops_l364_4 < _zz_when_Fp16Ops_l364_5)));
  assign _zz_when_Fp16Ops_l364_7 = (_zz_when_Fp16Ops_l364_6 ? _zz_when_Fp16Ops_l315_3 : _zz_when_Fp16Ops_l315_2);
  assign _zz_when_Fp16Ops_l350_14 = (_zz_when_Fp16Ops_l364_6 ? _zz_when_Fp16Ops_l350_13 : _zz_when_Fp16Ops_l350_12);
  assign _zz_when_Fp16Ops_l350_15 = (_zz_when_Fp16Ops_l350_14 - (_zz_when_Fp16Ops_l364_6 ? _zz_when_Fp16Ops_l350_12 : _zz_when_Fp16Ops_l350_13));
  assign _zz_when_Fp16Ops_l368_4 = {(_zz_when_Fp16Ops_l364_6 ? _zz_when_Fp16Ops_l364_5 : _zz_when_Fp16Ops_l364_4),3'b000};
  assign _zz_sub32_1 = {(_zz_when_Fp16Ops_l364_6 ? _zz_when_Fp16Ops_l364_4 : _zz_when_Fp16Ops_l364_5),3'b000};
  assign when_Fp16Ops_l350_1 = (8'h1b <= _zz_when_Fp16Ops_l350_15);
  always @(*) begin
    if(when_Fp16Ops_l350_1) begin
      _zz_when_Fp16Ops_l368_5 = 27'h0;
    end else begin
      _zz_when_Fp16Ops_l368_5 = (_zz_sub32_1 >>> _zz__zz_when_Fp16Ops_l368_5);
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l350_1) begin
      _zz_sub32_2 = (|_zz_sub32_1);
    end else begin
      _zz_sub32_2 = (|(_zz_sub32_1 & _zz__zz_sub32_2[26 : 0]));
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
  assign _zz_when_Fp16Ops_l90_28 = (_zz_when_Fp16Ops_l377_14 ? _zz_when_Fp16Ops_l377_12[15 : 0] : _zz_when_Fp16Ops_l377_13);
  assign _zz_when_Fp16Ops_l90_29 = _zz_when_Fp16Ops_l90_28[15 : 8];
  assign _zz_when_Fp16Ops_l90_30 = (_zz_when_Fp16Ops_l90_29 == 8'h0);
  assign _zz_when_Fp16Ops_l90_31 = (_zz_when_Fp16Ops_l90_30 ? _zz_when_Fp16Ops_l90_28[7 : 0] : _zz_when_Fp16Ops_l90_29);
  assign _zz_when_Fp16Ops_l90_32 = _zz_when_Fp16Ops_l90_31[7 : 4];
  assign _zz_when_Fp16Ops_l90_33 = (_zz_when_Fp16Ops_l90_32 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_34 = (_zz_when_Fp16Ops_l90_33 ? _zz_when_Fp16Ops_l90_31[3 : 0] : _zz_when_Fp16Ops_l90_32);
  assign when_Fp16Ops_l90_4 = _zz_when_Fp16Ops_l90_34[3];
  always @(*) begin
    if(when_Fp16Ops_l90_4) begin
      _zz_when_Fp16Ops_l377_15 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_4) begin
        _zz_when_Fp16Ops_l377_15 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_4) begin
          _zz_when_Fp16Ops_l377_15 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_4) begin
            _zz_when_Fp16Ops_l377_15 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l377_15 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_4 = _zz_when_Fp16Ops_l90_34[2];
  assign when_Fp16Ops_l94_4 = _zz_when_Fp16Ops_l90_34[1];
  assign when_Fp16Ops_l96_4 = _zz_when_Fp16Ops_l90_34[0];
  assign _zz_when_Fp16Ops_l377_16 = (_zz_when_Fp16Ops_l90_33 ? _zz__zz_when_Fp16Ops_l377_16 : _zz__zz_when_Fp16Ops_l377_16_2);
  assign _zz_when_Fp16Ops_l377_17 = (_zz_when_Fp16Ops_l90_30 ? _zz__zz_when_Fp16Ops_l377_17 : _zz__zz_when_Fp16Ops_l377_17_2);
  assign _zz_when_Fp16Ops_l90_35 = _zz_when_Fp16Ops_l377_11[15 : 0];
  assign _zz_when_Fp16Ops_l90_36 = _zz_when_Fp16Ops_l90_35[15 : 8];
  assign _zz_when_Fp16Ops_l377_18 = (_zz_when_Fp16Ops_l90_36 == 8'h0);
  assign _zz_when_Fp16Ops_l90_37 = (_zz_when_Fp16Ops_l377_18 ? _zz_when_Fp16Ops_l90_35[7 : 0] : _zz_when_Fp16Ops_l90_36);
  assign _zz_when_Fp16Ops_l90_38 = _zz_when_Fp16Ops_l90_37[7 : 4];
  assign _zz_when_Fp16Ops_l90_39 = (_zz_when_Fp16Ops_l90_38 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_40 = (_zz_when_Fp16Ops_l90_39 ? _zz_when_Fp16Ops_l90_37[3 : 0] : _zz_when_Fp16Ops_l90_38);
  assign when_Fp16Ops_l90_5 = _zz_when_Fp16Ops_l90_40[3];
  always @(*) begin
    if(when_Fp16Ops_l90_5) begin
      _zz_when_Fp16Ops_l377_19 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_5) begin
        _zz_when_Fp16Ops_l377_19 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_5) begin
          _zz_when_Fp16Ops_l377_19 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_5) begin
            _zz_when_Fp16Ops_l377_19 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l377_19 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_5 = _zz_when_Fp16Ops_l90_40[2];
  assign when_Fp16Ops_l94_5 = _zz_when_Fp16Ops_l90_40[1];
  assign when_Fp16Ops_l96_5 = _zz_when_Fp16Ops_l90_40[0];
  assign _zz_when_Fp16Ops_l377_20 = (_zz_when_Fp16Ops_l90_39 ? _zz__zz_when_Fp16Ops_l377_20 : _zz__zz_when_Fp16Ops_l377_20_2);
  assign _zz_when_Fp16Ops_l377_21 = (6'h2f - ((_zz_when_Fp16Ops_l377_12 == 32'h0) ? _zz__zz_when_Fp16Ops_l377_21 : (_zz_when_Fp16Ops_l377_14 ? _zz__zz_when_Fp16Ops_l377_21_6 : _zz__zz_when_Fp16Ops_l377_21_8)));
  assign when_Fp16Ops_l377_1 = (6'h1a < _zz_when_Fp16Ops_l377_21);
  assign _zz_when_Fp16Ops_l406_6 = _zz__zz_when_Fp16Ops_l406_6_1[4:0];
  always @(*) begin
    if(when_Fp16Ops_l377_1) begin
      _zz_sub32_3 = (_zz_when_Fp16Ops_l368_7 >>> _zz_when_Fp16Ops_l406_6);
    end else begin
      if(when_Fp16Ops_l383_1) begin
        _zz_sub32_3 = (_zz_when_Fp16Ops_l368_7 <<< _zz_when_Fp16Ops_l406_7);
      end else begin
        _zz_sub32_3 = _zz_when_Fp16Ops_l368_7;
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l377_1) begin
      _zz_sub32_4 = (|(_zz_when_Fp16Ops_l368_7 & _zz__zz_sub32_4[27 : 0]));
    end else begin
      if(when_Fp16Ops_l383_1) begin
        _zz_sub32_4 = 1'b0;
      end else begin
        _zz_sub32_4 = 1'b0;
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
  assign _zz_sub32_5 = _zz_sub32_3[25 : 3];
  assign _zz_sub32_6 = (_zz__zz_sub32_6 + _zz__zz_sub32_6_1);
  assign _zz_when_Fp16Ops_l406_8 = _zz_sub32_6[23];
  assign _zz_when_Fp16Ops_l406_9 = ($signed(_zz_when_Fp16Ops_l406_5) + $signed(_zz__zz_when_Fp16Ops_l406_9_1));
  assign _zz_sub32_7 = (_zz_when_Fp16Ops_l406_8 ? 23'h0 : _zz_sub32_6[22 : 0]);
  assign when_Fp16Ops_l406_1 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l406_9));
  assign _zz_sub32_8 = _zz__zz_sub32_8[7:0];
  assign _zz_sub32_9 = ((8'h1a < _zz_sub32_8) ? 5'h1a : _zz__zz_sub32_9);
  assign _zz_sub32_10 = {{1'b1,_zz_sub32_7},2'b00};
  assign _zz_sub32_11 = (_zz_sub32_10 >>> _zz_sub32_9);
  assign _zz_sub32_12 = _zz_sub32_11[24 : 2];
  assign _zz_sub32_13 = (_zz__zz_sub32_13 + _zz__zz_sub32_13_1);
  assign _zz_sub32_14 = _zz_sub32_13[23];
  assign when_Fp16Ops_l409_1 = ($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l406_9));
  assign when_Fp16Ops_l412_1 = ($signed(10'h36b) <= $signed(_zz_when_Fp16Ops_l406_9));
  assign when_Fp16Ops_l314_1 = (when_Fp16Ops_l318_1 && when_Fp16Ops_l319_1);
  assign when_Fp16Ops_l320_1 = (when_Fp16Ops_l324_1 && when_Fp16Ops_l325_1);
  assign sub32 = _zz_sub32;
  assign _zz_a32_to_fp16_1 = a32[31];
  assign _zz_a32_to_fp16_2 = {1'b1,a32[22 : 0]};
  assign _zz_when_Fp16Ops_l492 = ($signed(_zz__zz_when_Fp16Ops_l492) - $signed(10'h070));
  assign when_Fp16Ops_l492 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492));
  assign when_Fp16Ops_l480 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492)) && ($signed(_zz_when_Fp16Ops_l492) < $signed(10'h01f)));
  assign when_Fp16Ops_l486 = (($signed(_zz_when_Fp16Ops_l492) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492)));
  assign _zz_a32_to_fp16_3 = {8'h0,_zz_a32_to_fp16_2};
  assign _zz_a32_to_fp16_4 = (_zz__zz_a32_to_fp16_4 - 5'h02);
  assign _zz_a32_to_fp16_5 = (_zz_a32_to_fp16_3 >>> _zz_a32_to_fp16_4);
  always @(*) begin
    if(when_Fp16Ops_l480) begin
      _zz_a32_to_fp16_6 = _zz_a32_to_fp16_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486) begin
        _zz_a32_to_fp16_6 = _zz_a32_to_fp16_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492) begin
          _zz_a32_to_fp16_6 = 10'h0;
        end else begin
          _zz_a32_to_fp16_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480) begin
      _zz_a32_to_fp16_7 = _zz_a32_to_fp16_2[12];
    end else begin
      if(when_Fp16Ops_l486) begin
        _zz_a32_to_fp16_7 = _zz_a32_to_fp16_5[1];
      end else begin
        if(when_Fp16Ops_l492) begin
          _zz_a32_to_fp16_7 = 1'b0;
        end else begin
          _zz_a32_to_fp16_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480) begin
      _zz_a32_to_fp16_8 = _zz_a32_to_fp16_2[11];
    end else begin
      if(when_Fp16Ops_l486) begin
        _zz_a32_to_fp16_8 = _zz_a32_to_fp16_5[0];
      end else begin
        if(when_Fp16Ops_l492) begin
          _zz_a32_to_fp16_8 = 1'b0;
        end else begin
          _zz_a32_to_fp16_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480) begin
      _zz_a32_to_fp16_9 = (|_zz_a32_to_fp16_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486) begin
        _zz_a32_to_fp16_9 = (|(_zz_a32_to_fp16_3 & _zz__zz_a32_to_fp16_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492) begin
          _zz_a32_to_fp16_9 = 1'b0;
        end else begin
          _zz_a32_to_fp16_9 = (|_zz_a32_to_fp16_2);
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

  assign _zz_a32_to_fp16_10 = (_zz__zz_a32_to_fp16_10 + _zz__zz_a32_to_fp16_10_1);
  assign _zz_when_Fp16Ops_l518_1 = _zz_a32_to_fp16_10[10];
  assign _zz_when_Fp16Ops_l518_2 = ($signed(_zz_when_Fp16Ops_l518) + $signed(_zz__zz_when_Fp16Ops_l518_2));
  assign _zz_a32_to_fp16_11 = (_zz_when_Fp16Ops_l518_1 ? 10'h0 : _zz_a32_to_fp16_10[9 : 0]);
  assign when_Fp16Ops_l515 = ((a32[30 : 23] == 8'hff) && (a32[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515) begin
      _zz_a32_to_fp16 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516) begin
        _zz_a32_to_fp16 = {{_zz_a32_to_fp16_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517) begin
          _zz_a32_to_fp16 = {_zz_a32_to_fp16_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518) begin
            _zz_a32_to_fp16 = {{_zz_a32_to_fp16_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519) begin
              _zz_a32_to_fp16 = {{_zz_a32_to_fp16_1,5'h0},_zz_a32_to_fp16_11};
            end else begin
              if(when_Fp16Ops_l520) begin
                _zz_a32_to_fp16 = {{_zz_a32_to_fp16_1,_zz__zz_a32_to_fp16},_zz_a32_to_fp16_11};
              end else begin
                _zz_a32_to_fp16 = {_zz_a32_to_fp16_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l516 = ((a32[30 : 23] == 8'hff) && (a32[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517 = (a32[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_2));
  assign when_Fp16Ops_l519 = ($signed(_zz_when_Fp16Ops_l518_2) == $signed(10'h0));
  assign when_Fp16Ops_l520 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_2));
  assign a32_to_fp16 = _zz_a32_to_fp16;
  assign _zz_when_Fp16Ops_l324_1 = a16[15];
  assign _zz_when_Fp16Ops_l230 = a16[14 : 10];
  assign _zz_when_Fp16Ops_l231 = a16[9 : 0];
  assign when_Fp16Ops_l230 = (_zz_when_Fp16Ops_l230 == 5'h0);
  assign when_Fp16Ops_l231 = (_zz_when_Fp16Ops_l231 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230) begin
      if(when_Fp16Ops_l231) begin
        _zz_when_Fp16Ops_l324 = {_zz_when_Fp16Ops_l324_1,31'h0};
      end else begin
        _zz_when_Fp16Ops_l324 = {{_zz_when_Fp16Ops_l324_1,_zz__zz_when_Fp16Ops_l324},{_zz__zz_when_Fp16Ops_l324_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243) begin
        _zz_when_Fp16Ops_l324 = {{{_zz_when_Fp16Ops_l324_1,8'hff},_zz_when_Fp16Ops_l231},13'h0};
      end else begin
        _zz_when_Fp16Ops_l324 = {{{_zz_when_Fp16Ops_l324_1,_zz__zz_when_Fp16Ops_l324_6},_zz_when_Fp16Ops_l231},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_41 = {6'd0, _zz_when_Fp16Ops_l231};
  assign _zz_when_Fp16Ops_l90_42 = _zz_when_Fp16Ops_l90_41[15 : 8];
  assign _zz_when_Fp16Ops_l90_43 = (_zz_when_Fp16Ops_l90_42 == 8'h0);
  assign _zz_when_Fp16Ops_l90_44 = (_zz_when_Fp16Ops_l90_43 ? _zz_when_Fp16Ops_l90_41[7 : 0] : _zz_when_Fp16Ops_l90_42);
  assign _zz_when_Fp16Ops_l90_45 = _zz_when_Fp16Ops_l90_44[7 : 4];
  assign _zz_when_Fp16Ops_l90_46 = (_zz_when_Fp16Ops_l90_45 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_47 = (_zz_when_Fp16Ops_l90_46 ? _zz_when_Fp16Ops_l90_44[3 : 0] : _zz_when_Fp16Ops_l90_45);
  assign when_Fp16Ops_l90_6 = _zz_when_Fp16Ops_l90_47[3];
  always @(*) begin
    if(when_Fp16Ops_l90_6) begin
      _zz_when_Fp16Ops_l324_2 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_6) begin
        _zz_when_Fp16Ops_l324_2 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_6) begin
          _zz_when_Fp16Ops_l324_2 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_6) begin
            _zz_when_Fp16Ops_l324_2 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l324_2 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_6 = _zz_when_Fp16Ops_l90_47[2];
  assign when_Fp16Ops_l94_6 = _zz_when_Fp16Ops_l90_47[1];
  assign when_Fp16Ops_l96_6 = _zz_when_Fp16Ops_l90_47[0];
  assign _zz_when_Fp16Ops_l324_3 = (_zz_when_Fp16Ops_l90_46 ? _zz__zz_when_Fp16Ops_l324_3 : _zz__zz_when_Fp16Ops_l324_3_2);
  assign _zz_when_Fp16Ops_l324_4 = (_zz__zz_when_Fp16Ops_l324_4 + 5'h01);
  assign when_Fp16Ops_l243 = (_zz_when_Fp16Ops_l230 == 5'h1f);
  assign _zz_when_Fp16Ops_l325_2 = b16[15];
  assign _zz_when_Fp16Ops_l230_1 = b16[14 : 10];
  assign _zz_when_Fp16Ops_l231_1 = b16[9 : 0];
  assign when_Fp16Ops_l230_1 = (_zz_when_Fp16Ops_l230_1 == 5'h0);
  assign when_Fp16Ops_l231_1 = (_zz_when_Fp16Ops_l231_1 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_1) begin
      if(when_Fp16Ops_l231_1) begin
        _zz_when_Fp16Ops_l325_1 = {_zz_when_Fp16Ops_l325_2,31'h0};
      end else begin
        _zz_when_Fp16Ops_l325_1 = {{_zz_when_Fp16Ops_l325_2,_zz__zz_when_Fp16Ops_l325_1},{_zz__zz_when_Fp16Ops_l325_1_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_1) begin
        _zz_when_Fp16Ops_l325_1 = {{{_zz_when_Fp16Ops_l325_2,8'hff},_zz_when_Fp16Ops_l231_1},13'h0};
      end else begin
        _zz_when_Fp16Ops_l325_1 = {{{_zz_when_Fp16Ops_l325_2,_zz__zz_when_Fp16Ops_l325_1_4},_zz_when_Fp16Ops_l231_1},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_48 = {6'd0, _zz_when_Fp16Ops_l231_1};
  assign _zz_when_Fp16Ops_l90_49 = _zz_when_Fp16Ops_l90_48[15 : 8];
  assign _zz_when_Fp16Ops_l90_50 = (_zz_when_Fp16Ops_l90_49 == 8'h0);
  assign _zz_when_Fp16Ops_l90_51 = (_zz_when_Fp16Ops_l90_50 ? _zz_when_Fp16Ops_l90_48[7 : 0] : _zz_when_Fp16Ops_l90_49);
  assign _zz_when_Fp16Ops_l90_52 = _zz_when_Fp16Ops_l90_51[7 : 4];
  assign _zz_when_Fp16Ops_l90_53 = (_zz_when_Fp16Ops_l90_52 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_54 = (_zz_when_Fp16Ops_l90_53 ? _zz_when_Fp16Ops_l90_51[3 : 0] : _zz_when_Fp16Ops_l90_52);
  assign when_Fp16Ops_l90_7 = _zz_when_Fp16Ops_l90_54[3];
  always @(*) begin
    if(when_Fp16Ops_l90_7) begin
      _zz_when_Fp16Ops_l325_3 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_7) begin
        _zz_when_Fp16Ops_l325_3 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_7) begin
          _zz_when_Fp16Ops_l325_3 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_7) begin
            _zz_when_Fp16Ops_l325_3 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l325_3 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_7 = _zz_when_Fp16Ops_l90_54[2];
  assign when_Fp16Ops_l94_7 = _zz_when_Fp16Ops_l90_54[1];
  assign when_Fp16Ops_l96_7 = _zz_when_Fp16Ops_l90_54[0];
  assign _zz_when_Fp16Ops_l325_4 = (_zz_when_Fp16Ops_l90_53 ? _zz__zz_when_Fp16Ops_l325_4 : _zz__zz_when_Fp16Ops_l325_4_2);
  assign _zz_when_Fp16Ops_l325_5 = (_zz__zz_when_Fp16Ops_l325_5 + 5'h01);
  assign when_Fp16Ops_l243_1 = (_zz_when_Fp16Ops_l230_1 == 5'h1f);
  assign _zz_when_Fp16Ops_l315_4 = _zz_when_Fp16Ops_l324[31];
  assign _zz_when_Fp16Ops_l315_5 = _zz_when_Fp16Ops_l325_1[31];
  assign _zz_when_Fp16Ops_l350_16 = _zz_when_Fp16Ops_l324[30 : 23];
  assign _zz_when_Fp16Ops_l350_17 = _zz_when_Fp16Ops_l325_1[30 : 23];
  assign when_Fp16Ops_l324_2 = (_zz_when_Fp16Ops_l324[30 : 0] == 31'h0);
  assign when_Fp16Ops_l325_2 = (_zz_when_Fp16Ops_l325_1[30 : 0] == 31'h0);
  assign when_Fp16Ops_l318_2 = ((_zz_when_Fp16Ops_l324[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l324[22 : 0] == 23'h0));
  assign when_Fp16Ops_l319_2 = ((_zz_when_Fp16Ops_l325_1[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l325_1[22 : 0] == 23'h0));
  assign when_Fp16Ops_l313_2 = (((_zz_when_Fp16Ops_l324[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l324[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l325_1[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l325_1[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l313_2) begin
      _zz_when_Fp16Ops_l515 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l314_2) begin
        if(when_Fp16Ops_l315_2) begin
          _zz_when_Fp16Ops_l515 = 32'h7fc00000;
        end else begin
          _zz_when_Fp16Ops_l515 = _zz_when_Fp16Ops_l324;
        end
      end else begin
        if(when_Fp16Ops_l318_2) begin
          _zz_when_Fp16Ops_l515 = _zz_when_Fp16Ops_l324;
        end else begin
          if(when_Fp16Ops_l319_2) begin
            _zz_when_Fp16Ops_l515 = _zz_when_Fp16Ops_l325_1;
          end else begin
            if(when_Fp16Ops_l320_2) begin
              _zz_when_Fp16Ops_l515 = {(_zz_when_Fp16Ops_l315_4 && _zz_when_Fp16Ops_l315_5),31'h0};
            end else begin
              if(when_Fp16Ops_l324_2) begin
                _zz_when_Fp16Ops_l515 = _zz_when_Fp16Ops_l325_1;
              end else begin
                if(when_Fp16Ops_l325_2) begin
                  _zz_when_Fp16Ops_l515 = _zz_when_Fp16Ops_l324;
                end else begin
                  if(when_Fp16Ops_l368_2) begin
                    _zz_when_Fp16Ops_l515 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l406_2) begin
                      _zz_when_Fp16Ops_l515 = {{_zz_when_Fp16Ops_l364_11,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l409_2) begin
                        _zz_when_Fp16Ops_l515 = {{_zz_when_Fp16Ops_l364_11,_zz__zz_when_Fp16Ops_l515},_zz_when_Fp16Ops_l515_2};
                      end else begin
                        if(when_Fp16Ops_l412_2) begin
                          _zz_when_Fp16Ops_l515 = {{_zz_when_Fp16Ops_l364_11,(_zz_when_Fp16Ops_l515_9 ? 8'h01 : 8'h0)},(_zz_when_Fp16Ops_l515_9 ? 23'h0 : _zz_when_Fp16Ops_l515_8[22 : 0])};
                        end else begin
                          _zz_when_Fp16Ops_l515 = {_zz_when_Fp16Ops_l364_11,31'h0};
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
  assign _zz_when_Fp16Ops_l364_8 = {(_zz_when_Fp16Ops_l350_18 ? 1'b0 : 1'b1),_zz_when_Fp16Ops_l324[22 : 0]};
  assign _zz_when_Fp16Ops_l364_9 = {(_zz_when_Fp16Ops_l350_19 ? 1'b0 : 1'b1),_zz_when_Fp16Ops_l325_1[22 : 0]};
  assign _zz_when_Fp16Ops_l364_10 = ((_zz_when_Fp16Ops_l350_20 < _zz_when_Fp16Ops_l350_21) || ((_zz_when_Fp16Ops_l350_21 == _zz_when_Fp16Ops_l350_20) && (_zz_when_Fp16Ops_l364_8 < _zz_when_Fp16Ops_l364_9)));
  assign _zz_when_Fp16Ops_l364_11 = (_zz_when_Fp16Ops_l364_10 ? _zz_when_Fp16Ops_l315_5 : _zz_when_Fp16Ops_l315_4);
  assign _zz_when_Fp16Ops_l350_22 = (_zz_when_Fp16Ops_l364_10 ? _zz_when_Fp16Ops_l350_21 : _zz_when_Fp16Ops_l350_20);
  assign _zz_when_Fp16Ops_l350_23 = (_zz_when_Fp16Ops_l350_22 - (_zz_when_Fp16Ops_l364_10 ? _zz_when_Fp16Ops_l350_20 : _zz_when_Fp16Ops_l350_21));
  assign _zz_when_Fp16Ops_l368_8 = {(_zz_when_Fp16Ops_l364_10 ? _zz_when_Fp16Ops_l364_9 : _zz_when_Fp16Ops_l364_8),3'b000};
  assign _zz_when_Fp16Ops_l368_9 = {(_zz_when_Fp16Ops_l364_10 ? _zz_when_Fp16Ops_l364_8 : _zz_when_Fp16Ops_l364_9),3'b000};
  assign when_Fp16Ops_l350_2 = (8'h1b <= _zz_when_Fp16Ops_l350_23);
  always @(*) begin
    if(when_Fp16Ops_l350_2) begin
      _zz_when_Fp16Ops_l368_10 = 27'h0;
    end else begin
      _zz_when_Fp16Ops_l368_10 = (_zz_when_Fp16Ops_l368_9 >>> _zz__zz_when_Fp16Ops_l368_10);
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l350_2) begin
      _zz_when_Fp16Ops_l368_11 = (|_zz_when_Fp16Ops_l368_9);
    end else begin
      _zz_when_Fp16Ops_l368_11 = (|(_zz_when_Fp16Ops_l368_9 & _zz__zz_when_Fp16Ops_l368_11[26 : 0]));
    end
  end

  assign _zz_when_Fp16Ops_l368_12 = (_zz_when_Fp16Ops_l368_10 | _zz__zz_when_Fp16Ops_l368_12);
  assign when_Fp16Ops_l364_2 = (_zz_when_Fp16Ops_l364_11 != (_zz_when_Fp16Ops_l364_10 ? _zz_when_Fp16Ops_l315_4 : _zz_when_Fp16Ops_l315_5));
  always @(*) begin
    if(when_Fp16Ops_l364_2) begin
      _zz_when_Fp16Ops_l368_13 = (_zz__zz_when_Fp16Ops_l368_13 - _zz__zz_when_Fp16Ops_l368_13_1);
    end else begin
      _zz_when_Fp16Ops_l368_13 = (_zz__zz_when_Fp16Ops_l368_13_2 + _zz__zz_when_Fp16Ops_l368_13_3);
    end
  end

  assign when_Fp16Ops_l368_2 = (_zz_when_Fp16Ops_l368_13 == 28'h0);
  assign _zz_when_Fp16Ops_l377_22 = {20'd0, _zz_when_Fp16Ops_l368_13};
  assign _zz_when_Fp16Ops_l377_23 = _zz_when_Fp16Ops_l377_22[47 : 16];
  assign _zz_when_Fp16Ops_l377_24 = _zz_when_Fp16Ops_l377_23[31 : 16];
  assign _zz_when_Fp16Ops_l377_25 = (_zz_when_Fp16Ops_l377_24 == 16'h0);
  assign _zz_when_Fp16Ops_l90_55 = (_zz_when_Fp16Ops_l377_25 ? _zz_when_Fp16Ops_l377_23[15 : 0] : _zz_when_Fp16Ops_l377_24);
  assign _zz_when_Fp16Ops_l90_56 = _zz_when_Fp16Ops_l90_55[15 : 8];
  assign _zz_when_Fp16Ops_l90_57 = (_zz_when_Fp16Ops_l90_56 == 8'h0);
  assign _zz_when_Fp16Ops_l90_58 = (_zz_when_Fp16Ops_l90_57 ? _zz_when_Fp16Ops_l90_55[7 : 0] : _zz_when_Fp16Ops_l90_56);
  assign _zz_when_Fp16Ops_l90_59 = _zz_when_Fp16Ops_l90_58[7 : 4];
  assign _zz_when_Fp16Ops_l90_60 = (_zz_when_Fp16Ops_l90_59 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_61 = (_zz_when_Fp16Ops_l90_60 ? _zz_when_Fp16Ops_l90_58[3 : 0] : _zz_when_Fp16Ops_l90_59);
  assign when_Fp16Ops_l90_8 = _zz_when_Fp16Ops_l90_61[3];
  always @(*) begin
    if(when_Fp16Ops_l90_8) begin
      _zz_when_Fp16Ops_l377_26 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_8) begin
        _zz_when_Fp16Ops_l377_26 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_8) begin
          _zz_when_Fp16Ops_l377_26 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_8) begin
            _zz_when_Fp16Ops_l377_26 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l377_26 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_8 = _zz_when_Fp16Ops_l90_61[2];
  assign when_Fp16Ops_l94_8 = _zz_when_Fp16Ops_l90_61[1];
  assign when_Fp16Ops_l96_8 = _zz_when_Fp16Ops_l90_61[0];
  assign _zz_when_Fp16Ops_l377_27 = (_zz_when_Fp16Ops_l90_60 ? _zz__zz_when_Fp16Ops_l377_27 : _zz__zz_when_Fp16Ops_l377_27_2);
  assign _zz_when_Fp16Ops_l377_28 = (_zz_when_Fp16Ops_l90_57 ? _zz__zz_when_Fp16Ops_l377_28 : _zz__zz_when_Fp16Ops_l377_28_2);
  assign _zz_when_Fp16Ops_l90_62 = _zz_when_Fp16Ops_l377_22[15 : 0];
  assign _zz_when_Fp16Ops_l90_63 = _zz_when_Fp16Ops_l90_62[15 : 8];
  assign _zz_when_Fp16Ops_l377_29 = (_zz_when_Fp16Ops_l90_63 == 8'h0);
  assign _zz_when_Fp16Ops_l90_64 = (_zz_when_Fp16Ops_l377_29 ? _zz_when_Fp16Ops_l90_62[7 : 0] : _zz_when_Fp16Ops_l90_63);
  assign _zz_when_Fp16Ops_l90_65 = _zz_when_Fp16Ops_l90_64[7 : 4];
  assign _zz_when_Fp16Ops_l90_66 = (_zz_when_Fp16Ops_l90_65 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_67 = (_zz_when_Fp16Ops_l90_66 ? _zz_when_Fp16Ops_l90_64[3 : 0] : _zz_when_Fp16Ops_l90_65);
  assign when_Fp16Ops_l90_9 = _zz_when_Fp16Ops_l90_67[3];
  always @(*) begin
    if(when_Fp16Ops_l90_9) begin
      _zz_when_Fp16Ops_l377_30 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_9) begin
        _zz_when_Fp16Ops_l377_30 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_9) begin
          _zz_when_Fp16Ops_l377_30 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_9) begin
            _zz_when_Fp16Ops_l377_30 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l377_30 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_9 = _zz_when_Fp16Ops_l90_67[2];
  assign when_Fp16Ops_l94_9 = _zz_when_Fp16Ops_l90_67[1];
  assign when_Fp16Ops_l96_9 = _zz_when_Fp16Ops_l90_67[0];
  assign _zz_when_Fp16Ops_l377_31 = (_zz_when_Fp16Ops_l90_66 ? _zz__zz_when_Fp16Ops_l377_31 : _zz__zz_when_Fp16Ops_l377_31_2);
  assign _zz_when_Fp16Ops_l377_32 = (6'h2f - ((_zz_when_Fp16Ops_l377_23 == 32'h0) ? _zz__zz_when_Fp16Ops_l377_32 : (_zz_when_Fp16Ops_l377_25 ? _zz__zz_when_Fp16Ops_l377_32_6 : _zz__zz_when_Fp16Ops_l377_32_8)));
  assign when_Fp16Ops_l377_2 = (6'h1a < _zz_when_Fp16Ops_l377_32);
  assign _zz_when_Fp16Ops_l406_12 = _zz__zz_when_Fp16Ops_l406_12[4:0];
  always @(*) begin
    if(when_Fp16Ops_l377_2) begin
      _zz_when_Fp16Ops_l406_10 = (_zz_when_Fp16Ops_l368_13 >>> _zz_when_Fp16Ops_l406_12);
    end else begin
      if(when_Fp16Ops_l383_2) begin
        _zz_when_Fp16Ops_l406_10 = (_zz_when_Fp16Ops_l368_13 <<< _zz_when_Fp16Ops_l406_13);
      end else begin
        _zz_when_Fp16Ops_l406_10 = _zz_when_Fp16Ops_l368_13;
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l377_2) begin
      _zz_when_Fp16Ops_l515_1 = (|(_zz_when_Fp16Ops_l368_13 & _zz__zz_when_Fp16Ops_l515_1[27 : 0]));
    end else begin
      if(when_Fp16Ops_l383_2) begin
        _zz_when_Fp16Ops_l515_1 = 1'b0;
      end else begin
        _zz_when_Fp16Ops_l515_1 = 1'b0;
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l377_2) begin
      _zz_when_Fp16Ops_l406_11 = ($signed(_zz__zz_when_Fp16Ops_l406_11) + $signed(_zz__zz_when_Fp16Ops_l406_11_2));
    end else begin
      if(when_Fp16Ops_l383_2) begin
        _zz_when_Fp16Ops_l406_11 = ($signed(_zz__zz_when_Fp16Ops_l406_11_4) - $signed(_zz__zz_when_Fp16Ops_l406_11_6));
      end else begin
        _zz_when_Fp16Ops_l406_11 = _zz__zz_when_Fp16Ops_l406_11_8;
      end
    end
  end

  assign _zz_when_Fp16Ops_l406_13 = _zz__zz_when_Fp16Ops_l406_13[4:0];
  assign when_Fp16Ops_l383_2 = (_zz_when_Fp16Ops_l377_32 < 6'h1a);
  assign _zz_when_Fp16Ops_l406_14 = _zz_when_Fp16Ops_l406_10[25 : 3];
  assign _zz_when_Fp16Ops_l406_15 = (_zz__zz_when_Fp16Ops_l406_15 + _zz__zz_when_Fp16Ops_l406_15_1);
  assign _zz_when_Fp16Ops_l406_16 = _zz_when_Fp16Ops_l406_15[23];
  assign _zz_when_Fp16Ops_l406_17 = ($signed(_zz_when_Fp16Ops_l406_11) + $signed(_zz__zz_when_Fp16Ops_l406_17));
  assign _zz_when_Fp16Ops_l515_2 = (_zz_when_Fp16Ops_l406_16 ? 23'h0 : _zz_when_Fp16Ops_l406_15[22 : 0]);
  assign when_Fp16Ops_l406_2 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l406_17));
  assign _zz_when_Fp16Ops_l515_3 = _zz__zz_when_Fp16Ops_l515_3[7:0];
  assign _zz_when_Fp16Ops_l515_4 = ((8'h1a < _zz_when_Fp16Ops_l515_3) ? 5'h1a : _zz__zz_when_Fp16Ops_l515_4);
  assign _zz_when_Fp16Ops_l515_5 = {{1'b1,_zz_when_Fp16Ops_l515_2},2'b00};
  assign _zz_when_Fp16Ops_l515_6 = (_zz_when_Fp16Ops_l515_5 >>> _zz_when_Fp16Ops_l515_4);
  assign _zz_when_Fp16Ops_l515_7 = _zz_when_Fp16Ops_l515_6[24 : 2];
  assign _zz_when_Fp16Ops_l515_8 = (_zz__zz_when_Fp16Ops_l515_8 + _zz__zz_when_Fp16Ops_l515_8_1);
  assign _zz_when_Fp16Ops_l515_9 = _zz_when_Fp16Ops_l515_8[23];
  assign when_Fp16Ops_l409_2 = ($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l406_17));
  assign when_Fp16Ops_l412_2 = ($signed(10'h36b) <= $signed(_zz_when_Fp16Ops_l406_17));
  assign when_Fp16Ops_l314_2 = (when_Fp16Ops_l318_2 && when_Fp16Ops_l319_2);
  assign when_Fp16Ops_l320_2 = (when_Fp16Ops_l324_2 && when_Fp16Ops_l325_2);
  assign _zz_sum16_1 = _zz_when_Fp16Ops_l515[31];
  assign _zz_sum16_2 = {1'b1,_zz_when_Fp16Ops_l515[22 : 0]};
  assign _zz_when_Fp16Ops_l492_1 = ($signed(_zz__zz_when_Fp16Ops_l492_1_1) - $signed(10'h070));
  assign when_Fp16Ops_l492_1 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_1));
  assign when_Fp16Ops_l480_1 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_1)) && ($signed(_zz_when_Fp16Ops_l492_1) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_1 = (($signed(_zz_when_Fp16Ops_l492_1) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_1)));
  assign _zz_sum16_3 = {8'h0,_zz_sum16_2};
  assign _zz_sum16_4 = (_zz__zz_sum16_4 - 5'h02);
  assign _zz_sum16_5 = (_zz_sum16_3 >>> _zz_sum16_4);
  always @(*) begin
    if(when_Fp16Ops_l480_1) begin
      _zz_sum16_6 = _zz_sum16_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_1) begin
        _zz_sum16_6 = _zz_sum16_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_1) begin
          _zz_sum16_6 = 10'h0;
        end else begin
          _zz_sum16_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_1) begin
      _zz_sum16_7 = _zz_sum16_2[12];
    end else begin
      if(when_Fp16Ops_l486_1) begin
        _zz_sum16_7 = _zz_sum16_5[1];
      end else begin
        if(when_Fp16Ops_l492_1) begin
          _zz_sum16_7 = 1'b0;
        end else begin
          _zz_sum16_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_1) begin
      _zz_sum16_8 = _zz_sum16_2[11];
    end else begin
      if(when_Fp16Ops_l486_1) begin
        _zz_sum16_8 = _zz_sum16_5[0];
      end else begin
        if(when_Fp16Ops_l492_1) begin
          _zz_sum16_8 = 1'b0;
        end else begin
          _zz_sum16_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_1) begin
      _zz_sum16_9 = (|_zz_sum16_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_1) begin
        _zz_sum16_9 = (|(_zz_sum16_3 & _zz__zz_sum16_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_1) begin
          _zz_sum16_9 = 1'b0;
        end else begin
          _zz_sum16_9 = (|_zz_sum16_2);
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

  assign _zz_sum16_10 = (_zz__zz_sum16_10 + _zz__zz_sum16_10_1);
  assign _zz_when_Fp16Ops_l518_4 = _zz_sum16_10[10];
  assign _zz_when_Fp16Ops_l518_5 = ($signed(_zz_when_Fp16Ops_l518_3) + $signed(_zz__zz_when_Fp16Ops_l518_5));
  assign _zz_sum16_11 = (_zz_when_Fp16Ops_l518_4 ? 10'h0 : _zz_sum16_10[9 : 0]);
  assign when_Fp16Ops_l515_1 = ((_zz_when_Fp16Ops_l515[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_1) begin
      _zz_sum16 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_1) begin
        _zz_sum16 = {{_zz_sum16_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_1) begin
          _zz_sum16 = {_zz_sum16_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518_1) begin
            _zz_sum16 = {{_zz_sum16_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_1) begin
              _zz_sum16 = {{_zz_sum16_1,5'h0},_zz_sum16_11};
            end else begin
              if(when_Fp16Ops_l520_1) begin
                _zz_sum16 = {{_zz_sum16_1,_zz__zz_sum16},_zz_sum16_11};
              end else begin
                _zz_sum16 = {_zz_sum16_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l516_1 = ((_zz_when_Fp16Ops_l515[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_1 = (_zz_when_Fp16Ops_l515[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_1 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_5));
  assign when_Fp16Ops_l519_1 = ($signed(_zz_when_Fp16Ops_l518_5) == $signed(10'h0));
  assign when_Fp16Ops_l520_1 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_5));
  assign sum16 = _zz_sum16;
  assign _zz_when_Fp16Ops_l579_1 = a16[15];
  assign _zz_when_Fp16Ops_l230_2 = a16[14 : 10];
  assign _zz_when_Fp16Ops_l231_2 = a16[9 : 0];
  assign when_Fp16Ops_l230_2 = (_zz_when_Fp16Ops_l230_2 == 5'h0);
  assign when_Fp16Ops_l231_2 = (_zz_when_Fp16Ops_l231_2 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_2) begin
      if(when_Fp16Ops_l231_2) begin
        _zz_when_Fp16Ops_l579 = {_zz_when_Fp16Ops_l579_1,31'h0};
      end else begin
        _zz_when_Fp16Ops_l579 = {{_zz_when_Fp16Ops_l579_1,_zz__zz_when_Fp16Ops_l579},{_zz__zz_when_Fp16Ops_l579_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_2) begin
        _zz_when_Fp16Ops_l579 = {{{_zz_when_Fp16Ops_l579_1,8'hff},_zz_when_Fp16Ops_l231_2},13'h0};
      end else begin
        _zz_when_Fp16Ops_l579 = {{{_zz_when_Fp16Ops_l579_1,_zz__zz_when_Fp16Ops_l579_6},_zz_when_Fp16Ops_l231_2},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_68 = {6'd0, _zz_when_Fp16Ops_l231_2};
  assign _zz_when_Fp16Ops_l90_69 = _zz_when_Fp16Ops_l90_68[15 : 8];
  assign _zz_when_Fp16Ops_l90_70 = (_zz_when_Fp16Ops_l90_69 == 8'h0);
  assign _zz_when_Fp16Ops_l90_71 = (_zz_when_Fp16Ops_l90_70 ? _zz_when_Fp16Ops_l90_68[7 : 0] : _zz_when_Fp16Ops_l90_69);
  assign _zz_when_Fp16Ops_l90_72 = _zz_when_Fp16Ops_l90_71[7 : 4];
  assign _zz_when_Fp16Ops_l90_73 = (_zz_when_Fp16Ops_l90_72 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_74 = (_zz_when_Fp16Ops_l90_73 ? _zz_when_Fp16Ops_l90_71[3 : 0] : _zz_when_Fp16Ops_l90_72);
  assign when_Fp16Ops_l90_10 = _zz_when_Fp16Ops_l90_74[3];
  always @(*) begin
    if(when_Fp16Ops_l90_10) begin
      _zz_when_Fp16Ops_l579_2 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_10) begin
        _zz_when_Fp16Ops_l579_2 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_10) begin
          _zz_when_Fp16Ops_l579_2 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_10) begin
            _zz_when_Fp16Ops_l579_2 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l579_2 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_10 = _zz_when_Fp16Ops_l90_74[2];
  assign when_Fp16Ops_l94_10 = _zz_when_Fp16Ops_l90_74[1];
  assign when_Fp16Ops_l96_10 = _zz_when_Fp16Ops_l90_74[0];
  assign _zz_when_Fp16Ops_l579_3 = (_zz_when_Fp16Ops_l90_73 ? _zz__zz_when_Fp16Ops_l579_3 : _zz__zz_when_Fp16Ops_l579_3_2);
  assign _zz_when_Fp16Ops_l579_4 = (_zz__zz_when_Fp16Ops_l579_4 + 5'h01);
  assign when_Fp16Ops_l243_2 = (_zz_when_Fp16Ops_l230_2 == 5'h1f);
  assign _zz_when_Fp16Ops_l579_6 = b16[15];
  assign _zz_when_Fp16Ops_l230_3 = b16[14 : 10];
  assign _zz_when_Fp16Ops_l231_3 = b16[9 : 0];
  assign when_Fp16Ops_l230_3 = (_zz_when_Fp16Ops_l230_3 == 5'h0);
  assign when_Fp16Ops_l231_3 = (_zz_when_Fp16Ops_l231_3 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_3) begin
      if(when_Fp16Ops_l231_3) begin
        _zz_when_Fp16Ops_l579_5 = {_zz_when_Fp16Ops_l579_6,31'h0};
      end else begin
        _zz_when_Fp16Ops_l579_5 = {{_zz_when_Fp16Ops_l579_6,_zz__zz_when_Fp16Ops_l579_5_1},{_zz__zz_when_Fp16Ops_l579_5_3[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_3) begin
        _zz_when_Fp16Ops_l579_5 = {{{_zz_when_Fp16Ops_l579_6,8'hff},_zz_when_Fp16Ops_l231_3},13'h0};
      end else begin
        _zz_when_Fp16Ops_l579_5 = {{{_zz_when_Fp16Ops_l579_6,_zz__zz_when_Fp16Ops_l579_5_5},_zz_when_Fp16Ops_l231_3},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_75 = {6'd0, _zz_when_Fp16Ops_l231_3};
  assign _zz_when_Fp16Ops_l90_76 = _zz_when_Fp16Ops_l90_75[15 : 8];
  assign _zz_when_Fp16Ops_l90_77 = (_zz_when_Fp16Ops_l90_76 == 8'h0);
  assign _zz_when_Fp16Ops_l90_78 = (_zz_when_Fp16Ops_l90_77 ? _zz_when_Fp16Ops_l90_75[7 : 0] : _zz_when_Fp16Ops_l90_76);
  assign _zz_when_Fp16Ops_l90_79 = _zz_when_Fp16Ops_l90_78[7 : 4];
  assign _zz_when_Fp16Ops_l90_80 = (_zz_when_Fp16Ops_l90_79 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_81 = (_zz_when_Fp16Ops_l90_80 ? _zz_when_Fp16Ops_l90_78[3 : 0] : _zz_when_Fp16Ops_l90_79);
  assign when_Fp16Ops_l90_11 = _zz_when_Fp16Ops_l90_81[3];
  always @(*) begin
    if(when_Fp16Ops_l90_11) begin
      _zz_when_Fp16Ops_l579_7 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_11) begin
        _zz_when_Fp16Ops_l579_7 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_11) begin
          _zz_when_Fp16Ops_l579_7 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_11) begin
            _zz_when_Fp16Ops_l579_7 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l579_7 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_11 = _zz_when_Fp16Ops_l90_81[2];
  assign when_Fp16Ops_l94_11 = _zz_when_Fp16Ops_l90_81[1];
  assign when_Fp16Ops_l96_11 = _zz_when_Fp16Ops_l90_81[0];
  assign _zz_when_Fp16Ops_l579_8 = (_zz_when_Fp16Ops_l90_80 ? _zz__zz_when_Fp16Ops_l579_8 : _zz__zz_when_Fp16Ops_l579_8_2);
  assign _zz_when_Fp16Ops_l579_9 = (_zz__zz_when_Fp16Ops_l579_9 + 5'h01);
  assign when_Fp16Ops_l243_3 = (_zz_when_Fp16Ops_l230_3 == 5'h1f);
  assign _zz_when_Fp16Ops_l626_15 = _zz_when_Fp16Ops_l579[30 : 23];
  assign _zz_when_Fp16Ops_l626_16 = _zz_when_Fp16Ops_l579_5[30 : 23];
  assign _zz_when_Fp16Ops_l626_17 = _zz_when_Fp16Ops_l579[22 : 0];
  assign _zz_when_Fp16Ops_l626_18 = _zz_when_Fp16Ops_l579_5[22 : 0];
  assign _zz_when_Fp16Ops_l581_4 = (_zz_when_Fp16Ops_l579[30 : 0] == 31'h0);
  assign _zz_when_Fp16Ops_l581_5 = (_zz_when_Fp16Ops_l579_5[30 : 0] == 31'h0);
  assign _zz_when_Fp16Ops_l581_6 = ((_zz_when_Fp16Ops_l579[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l579[22 : 0] == 23'h0));
  assign _zz_when_Fp16Ops_l581_7 = ((_zz_when_Fp16Ops_l579_5[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l579_5[22 : 0] == 23'h0));
  assign _zz_when_Fp16Ops_l626_19 = ((_zz_when_Fp16Ops_l626_15 == 8'h0) && (_zz_when_Fp16Ops_l626_17 != 23'h0));
  assign _zz_when_Fp16Ops_l626_20 = ((_zz_when_Fp16Ops_l626_16 == 8'h0) && (_zz_when_Fp16Ops_l626_18 != 23'h0));
  assign _zz_when_Fp16Ops_l515_11 = (_zz_when_Fp16Ops_l579[31] ^ _zz_when_Fp16Ops_l579_5[31]);
  assign when_Fp16Ops_l579_1 = (((_zz_when_Fp16Ops_l579[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l579[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l579_5[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l579_5[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l579_1) begin
      _zz_when_Fp16Ops_l515_10 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l581_1) begin
        _zz_when_Fp16Ops_l515_10 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l583_1) begin
          _zz_when_Fp16Ops_l515_10 = {{_zz_when_Fp16Ops_l515_11,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l585_1) begin
            _zz_when_Fp16Ops_l515_10 = {_zz_when_Fp16Ops_l515_11,31'h0};
          end else begin
            if(when_Fp16Ops_l622_1) begin
              _zz_when_Fp16Ops_l515_10 = {{_zz_when_Fp16Ops_l515_11,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l624_1) begin
                _zz_when_Fp16Ops_l515_10 = {{_zz_when_Fp16Ops_l515_11,_zz__zz_when_Fp16Ops_l515_10},(_zz_when_Fp16Ops_l622_1 ? 23'h0 : _zz_when_Fp16Ops_l515_14[22 : 0])};
              end else begin
                if(when_Fp16Ops_l626_1) begin
                  _zz_when_Fp16Ops_l515_10 = {{_zz_when_Fp16Ops_l515_11,(_zz_when_Fp16Ops_l515_21 ? 8'h01 : 8'h0)},(_zz_when_Fp16Ops_l515_21 ? 23'h0 : _zz_when_Fp16Ops_l515_20[22 : 0])};
                end else begin
                  _zz_when_Fp16Ops_l515_10 = {_zz_when_Fp16Ops_l515_11,31'h0};
                end
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_82 = ((_zz_when_Fp16Ops_l626_19 ? {1'b0,_zz_when_Fp16Ops_l626_17} : {1'b1,_zz_when_Fp16Ops_l626_17}) * (_zz_when_Fp16Ops_l626_20 ? {1'b0,_zz_when_Fp16Ops_l626_18} : {1'b1,_zz_when_Fp16Ops_l626_18}));
  assign _zz_when_Fp16Ops_l626_21 = _zz_when_Fp16Ops_l90_82[47 : 16];
  assign _zz_when_Fp16Ops_l90_83 = _zz_when_Fp16Ops_l626_21[31 : 16];
  assign _zz_when_Fp16Ops_l626_22 = (_zz_when_Fp16Ops_l90_83 == 16'h0);
  assign _zz_when_Fp16Ops_l90_84 = (_zz_when_Fp16Ops_l626_22 ? _zz_when_Fp16Ops_l626_21[15 : 0] : _zz_when_Fp16Ops_l90_83);
  assign _zz_when_Fp16Ops_l90_85 = _zz_when_Fp16Ops_l90_84[15 : 8];
  assign _zz_when_Fp16Ops_l90_86 = (_zz_when_Fp16Ops_l90_85 == 8'h0);
  assign _zz_when_Fp16Ops_l90_87 = (_zz_when_Fp16Ops_l90_86 ? _zz_when_Fp16Ops_l90_84[7 : 0] : _zz_when_Fp16Ops_l90_85);
  assign _zz_when_Fp16Ops_l90_88 = _zz_when_Fp16Ops_l90_87[7 : 4];
  assign _zz_when_Fp16Ops_l90_89 = (_zz_when_Fp16Ops_l90_88 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_90 = (_zz_when_Fp16Ops_l90_89 ? _zz_when_Fp16Ops_l90_87[3 : 0] : _zz_when_Fp16Ops_l90_88);
  assign when_Fp16Ops_l90_12 = _zz_when_Fp16Ops_l90_90[3];
  always @(*) begin
    if(when_Fp16Ops_l90_12) begin
      _zz_when_Fp16Ops_l626_23 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_12) begin
        _zz_when_Fp16Ops_l626_23 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_12) begin
          _zz_when_Fp16Ops_l626_23 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_12) begin
            _zz_when_Fp16Ops_l626_23 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l626_23 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_12 = _zz_when_Fp16Ops_l90_90[2];
  assign when_Fp16Ops_l94_12 = _zz_when_Fp16Ops_l90_90[1];
  assign when_Fp16Ops_l96_12 = _zz_when_Fp16Ops_l90_90[0];
  assign _zz_when_Fp16Ops_l626_24 = (_zz_when_Fp16Ops_l90_89 ? _zz__zz_when_Fp16Ops_l626_24 : _zz__zz_when_Fp16Ops_l626_24_2);
  assign _zz_when_Fp16Ops_l626_25 = (_zz_when_Fp16Ops_l90_86 ? _zz__zz_when_Fp16Ops_l626_25 : _zz__zz_when_Fp16Ops_l626_25_2);
  assign _zz_when_Fp16Ops_l90_91 = _zz_when_Fp16Ops_l90_82[15 : 0];
  assign _zz_when_Fp16Ops_l90_92 = _zz_when_Fp16Ops_l90_91[15 : 8];
  assign _zz_when_Fp16Ops_l90_93 = (_zz_when_Fp16Ops_l90_92 == 8'h0);
  assign _zz_when_Fp16Ops_l90_94 = (_zz_when_Fp16Ops_l90_93 ? _zz_when_Fp16Ops_l90_91[7 : 0] : _zz_when_Fp16Ops_l90_92);
  assign _zz_when_Fp16Ops_l90_95 = _zz_when_Fp16Ops_l90_94[7 : 4];
  assign _zz_when_Fp16Ops_l90_96 = (_zz_when_Fp16Ops_l90_95 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_97 = (_zz_when_Fp16Ops_l90_96 ? _zz_when_Fp16Ops_l90_94[3 : 0] : _zz_when_Fp16Ops_l90_95);
  assign when_Fp16Ops_l90_13 = _zz_when_Fp16Ops_l90_97[3];
  always @(*) begin
    if(when_Fp16Ops_l90_13) begin
      _zz_when_Fp16Ops_l626_26 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_13) begin
        _zz_when_Fp16Ops_l626_26 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_13) begin
          _zz_when_Fp16Ops_l626_26 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_13) begin
            _zz_when_Fp16Ops_l626_26 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l626_26 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_13 = _zz_when_Fp16Ops_l90_97[2];
  assign when_Fp16Ops_l94_13 = _zz_when_Fp16Ops_l90_97[1];
  assign when_Fp16Ops_l96_13 = _zz_when_Fp16Ops_l90_97[0];
  assign _zz_when_Fp16Ops_l626_27 = (_zz_when_Fp16Ops_l90_96 ? _zz__zz_when_Fp16Ops_l626_27 : _zz__zz_when_Fp16Ops_l626_27_2);
  assign _zz_when_Fp16Ops_l626_28 = ((_zz_when_Fp16Ops_l626_21 == 32'h0) ? _zz__zz_when_Fp16Ops_l626_28 : (_zz_when_Fp16Ops_l626_22 ? _zz__zz_when_Fp16Ops_l626_28_6 : _zz__zz_when_Fp16Ops_l626_28_8));
  assign _zz_when_Fp16Ops_l515_12 = (_zz_when_Fp16Ops_l90_82 <<< _zz_when_Fp16Ops_l626_28);
  assign _zz_when_Fp16Ops_l626_29 = ($signed(_zz__zz_when_Fp16Ops_l626_29) - $signed(_zz__zz_when_Fp16Ops_l626_29_8));
  assign _zz_when_Fp16Ops_l515_13 = _zz_when_Fp16Ops_l515_12[46 : 24];
  assign _zz_when_Fp16Ops_l515_14 = (_zz__zz_when_Fp16Ops_l515_14 + _zz__zz_when_Fp16Ops_l515_14_1);
  assign _zz_when_Fp16Ops_l622_1 = _zz_when_Fp16Ops_l515_14[23];
  assign _zz_when_Fp16Ops_l622_2 = ($signed(_zz_when_Fp16Ops_l626_29) + $signed(_zz__zz_when_Fp16Ops_l622_2_1));
  assign when_Fp16Ops_l622_1 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l622_2));
  assign _zz_when_Fp16Ops_l515_15 = _zz__zz_when_Fp16Ops_l515_15[7:0];
  assign _zz_when_Fp16Ops_l515_16 = ((8'h1a < _zz_when_Fp16Ops_l515_15) ? 5'h1a : _zz__zz_when_Fp16Ops_l515_16);
  assign _zz_when_Fp16Ops_l515_17 = {_zz_when_Fp16Ops_l515_12[47 : 24],2'b00};
  assign _zz_when_Fp16Ops_l515_18 = (_zz_when_Fp16Ops_l515_17 >>> _zz_when_Fp16Ops_l515_16);
  assign _zz_when_Fp16Ops_l515_19 = _zz_when_Fp16Ops_l515_18[24 : 2];
  assign _zz_when_Fp16Ops_l515_20 = (_zz__zz_when_Fp16Ops_l515_20 + _zz__zz_when_Fp16Ops_l515_20_1);
  assign _zz_when_Fp16Ops_l515_21 = _zz_when_Fp16Ops_l515_20[23];
  assign when_Fp16Ops_l624_1 = ($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l622_2));
  assign when_Fp16Ops_l626_1 = ($signed(10'h36b) <= $signed(_zz_when_Fp16Ops_l626_29));
  assign when_Fp16Ops_l581_1 = ((_zz_when_Fp16Ops_l581_6 && _zz_when_Fp16Ops_l581_5) || (_zz_when_Fp16Ops_l581_4 && _zz_when_Fp16Ops_l581_7));
  assign when_Fp16Ops_l583_1 = (_zz_when_Fp16Ops_l581_6 || _zz_when_Fp16Ops_l581_7);
  assign when_Fp16Ops_l585_1 = (_zz_when_Fp16Ops_l581_4 || _zz_when_Fp16Ops_l581_5);
  assign _zz_prod16_1 = _zz_when_Fp16Ops_l515_10[31];
  assign _zz_prod16_2 = {1'b1,_zz_when_Fp16Ops_l515_10[22 : 0]};
  assign _zz_when_Fp16Ops_l492_2 = ($signed(_zz__zz_when_Fp16Ops_l492_2_1) - $signed(10'h070));
  assign when_Fp16Ops_l492_2 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l492_2));
  assign when_Fp16Ops_l480_2 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l492_2)) && ($signed(_zz_when_Fp16Ops_l492_2) < $signed(10'h01f)));
  assign when_Fp16Ops_l486_2 = (($signed(_zz_when_Fp16Ops_l492_2) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l492_2)));
  assign _zz_prod16_3 = {8'h0,_zz_prod16_2};
  assign _zz_prod16_4 = (_zz__zz_prod16_4 - 5'h02);
  assign _zz_prod16_5 = (_zz_prod16_3 >>> _zz_prod16_4);
  always @(*) begin
    if(when_Fp16Ops_l480_2) begin
      _zz_prod16_6 = _zz_prod16_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l486_2) begin
        _zz_prod16_6 = _zz_prod16_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l492_2) begin
          _zz_prod16_6 = 10'h0;
        end else begin
          _zz_prod16_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_2) begin
      _zz_prod16_7 = _zz_prod16_2[12];
    end else begin
      if(when_Fp16Ops_l486_2) begin
        _zz_prod16_7 = _zz_prod16_5[1];
      end else begin
        if(when_Fp16Ops_l492_2) begin
          _zz_prod16_7 = 1'b0;
        end else begin
          _zz_prod16_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_2) begin
      _zz_prod16_8 = _zz_prod16_2[11];
    end else begin
      if(when_Fp16Ops_l486_2) begin
        _zz_prod16_8 = _zz_prod16_5[0];
      end else begin
        if(when_Fp16Ops_l492_2) begin
          _zz_prod16_8 = 1'b0;
        end else begin
          _zz_prod16_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l480_2) begin
      _zz_prod16_9 = (|_zz_prod16_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l486_2) begin
        _zz_prod16_9 = (|(_zz_prod16_3 & _zz__zz_prod16_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l492_2) begin
          _zz_prod16_9 = 1'b0;
        end else begin
          _zz_prod16_9 = (|_zz_prod16_2);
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

  assign _zz_prod16_10 = (_zz__zz_prod16_10 + _zz__zz_prod16_10_1);
  assign _zz_when_Fp16Ops_l518_7 = _zz_prod16_10[10];
  assign _zz_when_Fp16Ops_l518_8 = ($signed(_zz_when_Fp16Ops_l518_6) + $signed(_zz__zz_when_Fp16Ops_l518_8));
  assign _zz_prod16_11 = (_zz_when_Fp16Ops_l518_7 ? 10'h0 : _zz_prod16_10[9 : 0]);
  assign when_Fp16Ops_l515_2 = ((_zz_when_Fp16Ops_l515_10[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_10[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l515_2) begin
      _zz_prod16 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l516_2) begin
        _zz_prod16 = {{_zz_prod16_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l517_2) begin
          _zz_prod16 = {_zz_prod16_1,15'h0};
        end else begin
          if(when_Fp16Ops_l518_2) begin
            _zz_prod16 = {{_zz_prod16_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l519_2) begin
              _zz_prod16 = {{_zz_prod16_1,5'h0},_zz_prod16_11};
            end else begin
              if(when_Fp16Ops_l520_2) begin
                _zz_prod16 = {{_zz_prod16_1,_zz__zz_prod16},_zz_prod16_11};
              end else begin
                _zz_prod16 = {_zz_prod16_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l516_2 = ((_zz_when_Fp16Ops_l515_10[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l515_10[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_2 = (_zz_when_Fp16Ops_l515_10[30 : 0] == 31'h0);
  assign when_Fp16Ops_l518_2 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l518_8));
  assign when_Fp16Ops_l519_2 = ($signed(_zz_when_Fp16Ops_l518_8) == $signed(10'h0));
  assign when_Fp16Ops_l520_2 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l518_8));
  assign prod16 = _zz_prod16;
  assign _zz_when_Fp16Ops_l544 = a32[31];
  assign _zz_when_Fp16Ops_l544_1 = b32[31];
  assign _zz_a32_gt_b32 = a32[30 : 0];
  assign _zz_a32_gt_b32_1 = b32[30 : 0];
  assign _zz_when_Fp16Ops_l542 = (a32[30 : 0] == 31'h0);
  assign _zz_when_Fp16Ops_l542_1 = (b32[30 : 0] == 31'h0);
  assign when_Fp16Ops_l540 = (((a32[30 : 23] == 8'hff) && (a32[22 : 0] != 23'h0)) || ((b32[30 : 23] == 8'hff) && (b32[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l540) begin
      _zz_a32_gt_b32_2 = 1'b0;
    end else begin
      if(when_Fp16Ops_l542) begin
        _zz_a32_gt_b32_2 = 1'b0;
      end else begin
        if(when_Fp16Ops_l544) begin
          _zz_a32_gt_b32_2 = (! (_zz_when_Fp16Ops_l542 && _zz_when_Fp16Ops_l542_1));
        end else begin
          if(when_Fp16Ops_l547) begin
            _zz_a32_gt_b32_2 = 1'b0;
          end else begin
            if(when_Fp16Ops_l549) begin
              _zz_a32_gt_b32_2 = (_zz_a32_gt_b32_1 < _zz_a32_gt_b32);
            end else begin
              _zz_a32_gt_b32_2 = (_zz_a32_gt_b32 < _zz_a32_gt_b32_1);
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l542 = (_zz_when_Fp16Ops_l542 && _zz_when_Fp16Ops_l542_1);
  assign when_Fp16Ops_l544 = ((! _zz_when_Fp16Ops_l544) && _zz_when_Fp16Ops_l544_1);
  assign when_Fp16Ops_l547 = (_zz_when_Fp16Ops_l544 && (! _zz_when_Fp16Ops_l544_1));
  assign when_Fp16Ops_l549 = (! _zz_when_Fp16Ops_l544);
  assign a32_gt_b32 = _zz_a32_gt_b32_2;

endmodule
