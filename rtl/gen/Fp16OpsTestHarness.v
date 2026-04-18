// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : Fp16OpsTestHarness
// Git hash  : 88bb3a91a05eee176d8f6cd8ce4cd40cfcd3c2e3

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
  wire       [7:0]    _zz__zz_sum32;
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
  wire       [7:0]    _zz__zz_prod32;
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
  wire       [7:0]    _zz__zz_sub32;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_2;
  wire       [4:0]    _zz__zz_a32_to_fp16_4;
  wire       [5:0]    _zz__zz_a32_to_fp16_4_1;
  wire       [5:0]    _zz__zz_a32_to_fp16_4_2;
  wire       [5:0]    _zz__zz_a32_to_fp16_4_3;
  wire       [32:0]   _zz__zz_a32_to_fp16_9;
  wire       [32:0]   _zz__zz_a32_to_fp16_9_1;
  wire       [10:0]   _zz__zz_a32_to_fp16_10;
  wire       [10:0]   _zz__zz_a32_to_fp16_10_1;
  wire       [0:0]    _zz__zz_a32_to_fp16_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_2_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_2_2;
  wire       [4:0]    _zz__zz_a32_to_fp16;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l295_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l295_3_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l295_3_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l295_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l295_4_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l295_4_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l295_4_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l295;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l295_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l295_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l295_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l295_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l295_7;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_4;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_4_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l297_4_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_5_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_5_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l297_5_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_1_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l297_1_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l297_1_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_1_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l297_1_5;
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
  wire       [7:0]    _zz__zz_when_Fp16Ops_l496;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_1_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_1_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_1_3;
  wire       [4:0]    _zz__zz_sum16_4;
  wire       [5:0]    _zz__zz_sum16_4_1;
  wire       [5:0]    _zz__zz_sum16_4_2;
  wire       [5:0]    _zz__zz_sum16_4_3;
  wire       [32:0]   _zz__zz_sum16_9;
  wire       [32:0]   _zz__zz_sum16_9_1;
  wire       [10:0]   _zz__zz_sum16_10;
  wire       [10:0]   _zz__zz_sum16_10_1;
  wire       [0:0]    _zz__zz_sum16_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_5_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_5_2;
  wire       [4:0]    _zz__zz_sum16;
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
  wire       [7:0]    _zz__zz_when_Fp16Ops_l496_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_2_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_2_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_2_3;
  wire       [4:0]    _zz__zz_prod16_4;
  wire       [5:0]    _zz__zz_prod16_4_1;
  wire       [5:0]    _zz__zz_prod16_4_2;
  wire       [5:0]    _zz__zz_prod16_4_3;
  wire       [32:0]   _zz__zz_prod16_9;
  wire       [32:0]   _zz__zz_prod16_9_1;
  wire       [10:0]   _zz__zz_prod16_10;
  wire       [10:0]   _zz__zz_prod16_10_1;
  wire       [0:0]    _zz__zz_prod16_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_8;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_8_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_8_2;
  wire       [4:0]    _zz__zz_prod16;
  reg        [31:0]   _zz_sum32;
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
  wire       [15:0]   _zz_when_Fp16Ops_l90;
  wire       [7:0]    _zz_when_Fp16Ops_l90_1;
  wire                _zz_when_Fp16Ops_l90_2;
  wire       [7:0]    _zz_when_Fp16Ops_l90_3;
  wire       [3:0]    _zz_when_Fp16Ops_l90_4;
  wire                _zz_when_Fp16Ops_l90_5;
  wire       [3:0]    _zz_when_Fp16Ops_l90_6;
  reg        [2:0]    _zz_when_Fp16Ops_l372_4;
  wire                when_Fp16Ops_l90;
  wire                when_Fp16Ops_l92;
  wire                when_Fp16Ops_l94;
  wire                when_Fp16Ops_l96;
  wire       [3:0]    _zz_when_Fp16Ops_l372_5;
  wire       [4:0]    _zz_when_Fp16Ops_l372_6;
  wire       [15:0]   _zz_when_Fp16Ops_l90_7;
  wire       [7:0]    _zz_when_Fp16Ops_l90_8;
  wire                _zz_when_Fp16Ops_l372_7;
  wire       [7:0]    _zz_when_Fp16Ops_l90_9;
  wire       [3:0]    _zz_when_Fp16Ops_l90_10;
  wire                _zz_when_Fp16Ops_l90_11;
  wire       [3:0]    _zz_when_Fp16Ops_l90_12;
  reg        [2:0]    _zz_when_Fp16Ops_l372_8;
  wire                when_Fp16Ops_l90_1;
  wire                when_Fp16Ops_l92_1;
  wire                when_Fp16Ops_l94_1;
  wire                when_Fp16Ops_l96_1;
  wire       [3:0]    _zz_when_Fp16Ops_l372_9;
  wire       [5:0]    _zz_when_Fp16Ops_l372_10;
  reg        [26:0]   _zz_when_Fp16Ops_l389;
  wire                when_Fp16Ops_l372;
  wire                when_Fp16Ops_l374;
  wire       [23:0]   _zz_when_Fp16Ops_l389_1;
  wire                when_Fp16Ops_l389;
  wire       [9:0]    _zz_when_Fp16Ops_l395;
  reg        [22:0]   _zz_sum32_1;
  wire                when_Fp16Ops_l395;
  wire                when_Fp16Ops_l397;
  wire                when_Fp16Ops_l283;
  wire                when_Fp16Ops_l293;
  reg        [31:0]   _zz_prod32;
  wire                _zz_prod32_1;
  wire                when_Fp16Ops_l546;
  wire       [47:0]   _zz_when_Fp16Ops_l568;
  wire                when_Fp16Ops_l568;
  reg        [22:0]   _zz_when_Fp16Ops_l581;
  reg                 _zz_when_Fp16Ops_l581_1;
  wire       [23:0]   _zz_when_Fp16Ops_l581_2;
  wire                when_Fp16Ops_l581;
  wire       [9:0]    _zz_when_Fp16Ops_l584;
  reg        [22:0]   _zz_prod32_2;
  wire                when_Fp16Ops_l584;
  wire                when_Fp16Ops_l586;
  wire                when_Fp16Ops_l548;
  wire                when_Fp16Ops_l550;
  wire                when_Fp16Ops_l552;
  wire       [31:0]   _zz_when_Fp16Ops_l297;
  reg        [31:0]   _zz_sub32;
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
  wire       [15:0]   _zz_when_Fp16Ops_l90_13;
  wire       [7:0]    _zz_when_Fp16Ops_l90_14;
  wire                _zz_when_Fp16Ops_l90_15;
  wire       [7:0]    _zz_when_Fp16Ops_l90_16;
  wire       [3:0]    _zz_when_Fp16Ops_l90_17;
  wire                _zz_when_Fp16Ops_l90_18;
  wire       [3:0]    _zz_when_Fp16Ops_l90_19;
  reg        [2:0]    _zz_when_Fp16Ops_l372_15;
  wire                when_Fp16Ops_l90_2;
  wire                when_Fp16Ops_l92_2;
  wire                when_Fp16Ops_l94_2;
  wire                when_Fp16Ops_l96_2;
  wire       [3:0]    _zz_when_Fp16Ops_l372_16;
  wire       [4:0]    _zz_when_Fp16Ops_l372_17;
  wire       [15:0]   _zz_when_Fp16Ops_l90_20;
  wire       [7:0]    _zz_when_Fp16Ops_l90_21;
  wire                _zz_when_Fp16Ops_l372_18;
  wire       [7:0]    _zz_when_Fp16Ops_l90_22;
  wire       [3:0]    _zz_when_Fp16Ops_l90_23;
  wire                _zz_when_Fp16Ops_l90_24;
  wire       [3:0]    _zz_when_Fp16Ops_l90_25;
  reg        [2:0]    _zz_when_Fp16Ops_l372_19;
  wire                when_Fp16Ops_l90_3;
  wire                when_Fp16Ops_l92_3;
  wire                when_Fp16Ops_l94_3;
  wire                when_Fp16Ops_l96_3;
  wire       [3:0]    _zz_when_Fp16Ops_l372_20;
  wire       [5:0]    _zz_when_Fp16Ops_l372_21;
  reg        [26:0]   _zz_when_Fp16Ops_l389_2;
  wire                when_Fp16Ops_l372_1;
  wire                when_Fp16Ops_l374_1;
  wire       [23:0]   _zz_when_Fp16Ops_l389_3;
  wire                when_Fp16Ops_l389_1;
  wire       [9:0]    _zz_when_Fp16Ops_l395_1;
  reg        [22:0]   _zz_sub32_1;
  wire                when_Fp16Ops_l395_1;
  wire                when_Fp16Ops_l397_1;
  wire                when_Fp16Ops_l283_1;
  wire                when_Fp16Ops_l293_1;
  reg        [15:0]   _zz_a32_to_fp16;
  wire                _zz_a32_to_fp16_1;
  wire       [23:0]   _zz_a32_to_fp16_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473;
  wire                when_Fp16Ops_l473;
  wire                when_Fp16Ops_l461;
  wire                when_Fp16Ops_l467;
  wire       [31:0]   _zz_a32_to_fp16_3;
  wire       [4:0]    _zz_a32_to_fp16_4;
  wire       [31:0]   _zz_a32_to_fp16_5;
  reg        [9:0]    _zz_a32_to_fp16_6;
  reg                 _zz_a32_to_fp16_7;
  reg                 _zz_a32_to_fp16_8;
  reg                 _zz_a32_to_fp16_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499;
  wire       [10:0]   _zz_a32_to_fp16_10;
  wire                _zz_when_Fp16Ops_l499_1;
  wire       [9:0]    _zz_when_Fp16Ops_l499_2;
  wire       [9:0]    _zz_a32_to_fp16_11;
  wire                when_Fp16Ops_l496;
  wire                when_Fp16Ops_l497;
  wire                when_Fp16Ops_l498;
  wire                when_Fp16Ops_l499;
  wire                when_Fp16Ops_l500;
  wire                when_Fp16Ops_l501;
  reg        [31:0]   _zz_when_Fp16Ops_l295;
  wire                _zz_when_Fp16Ops_l295_1;
  wire       [4:0]    _zz_when_Fp16Ops_l230;
  wire       [9:0]    _zz_when_Fp16Ops_l231;
  wire                when_Fp16Ops_l230;
  wire                when_Fp16Ops_l231;
  wire       [15:0]   _zz_when_Fp16Ops_l90_26;
  wire       [7:0]    _zz_when_Fp16Ops_l90_27;
  wire                _zz_when_Fp16Ops_l90_28;
  wire       [7:0]    _zz_when_Fp16Ops_l90_29;
  wire       [3:0]    _zz_when_Fp16Ops_l90_30;
  wire                _zz_when_Fp16Ops_l90_31;
  wire       [3:0]    _zz_when_Fp16Ops_l90_32;
  reg        [2:0]    _zz_when_Fp16Ops_l295_2;
  wire                when_Fp16Ops_l90_4;
  wire                when_Fp16Ops_l92_4;
  wire                when_Fp16Ops_l94_4;
  wire                when_Fp16Ops_l96_4;
  wire       [3:0]    _zz_when_Fp16Ops_l295_3;
  wire       [4:0]    _zz_when_Fp16Ops_l295_4;
  wire                when_Fp16Ops_l243;
  reg        [31:0]   _zz_when_Fp16Ops_l297_1;
  wire                _zz_when_Fp16Ops_l297_2;
  wire       [4:0]    _zz_when_Fp16Ops_l230_1;
  wire       [9:0]    _zz_when_Fp16Ops_l231_1;
  wire                when_Fp16Ops_l230_1;
  wire                when_Fp16Ops_l231_1;
  wire       [15:0]   _zz_when_Fp16Ops_l90_33;
  wire       [7:0]    _zz_when_Fp16Ops_l90_34;
  wire                _zz_when_Fp16Ops_l90_35;
  wire       [7:0]    _zz_when_Fp16Ops_l90_36;
  wire       [3:0]    _zz_when_Fp16Ops_l90_37;
  wire                _zz_when_Fp16Ops_l90_38;
  wire       [3:0]    _zz_when_Fp16Ops_l90_39;
  reg        [2:0]    _zz_when_Fp16Ops_l297_3;
  wire                when_Fp16Ops_l90_5;
  wire                when_Fp16Ops_l92_5;
  wire                when_Fp16Ops_l94_5;
  wire                when_Fp16Ops_l96_5;
  wire       [3:0]    _zz_when_Fp16Ops_l297_4;
  wire       [4:0]    _zz_when_Fp16Ops_l297_5;
  wire                when_Fp16Ops_l243_1;
  reg        [31:0]   _zz_when_Fp16Ops_l496;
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
  wire       [15:0]   _zz_when_Fp16Ops_l90_40;
  wire       [7:0]    _zz_when_Fp16Ops_l90_41;
  wire                _zz_when_Fp16Ops_l90_42;
  wire       [7:0]    _zz_when_Fp16Ops_l90_43;
  wire       [3:0]    _zz_when_Fp16Ops_l90_44;
  wire                _zz_when_Fp16Ops_l90_45;
  wire       [3:0]    _zz_when_Fp16Ops_l90_46;
  reg        [2:0]    _zz_when_Fp16Ops_l372_26;
  wire                when_Fp16Ops_l90_6;
  wire                when_Fp16Ops_l92_6;
  wire                when_Fp16Ops_l94_6;
  wire                when_Fp16Ops_l96_6;
  wire       [3:0]    _zz_when_Fp16Ops_l372_27;
  wire       [4:0]    _zz_when_Fp16Ops_l372_28;
  wire       [15:0]   _zz_when_Fp16Ops_l90_47;
  wire       [7:0]    _zz_when_Fp16Ops_l90_48;
  wire                _zz_when_Fp16Ops_l372_29;
  wire       [7:0]    _zz_when_Fp16Ops_l90_49;
  wire       [3:0]    _zz_when_Fp16Ops_l90_50;
  wire                _zz_when_Fp16Ops_l90_51;
  wire       [3:0]    _zz_when_Fp16Ops_l90_52;
  reg        [2:0]    _zz_when_Fp16Ops_l372_30;
  wire                when_Fp16Ops_l90_7;
  wire                when_Fp16Ops_l92_7;
  wire                when_Fp16Ops_l94_7;
  wire                when_Fp16Ops_l96_7;
  wire       [3:0]    _zz_when_Fp16Ops_l372_31;
  wire       [5:0]    _zz_when_Fp16Ops_l372_32;
  reg        [26:0]   _zz_when_Fp16Ops_l389_4;
  wire                when_Fp16Ops_l372_2;
  wire                when_Fp16Ops_l374_2;
  wire       [23:0]   _zz_when_Fp16Ops_l389_5;
  wire                when_Fp16Ops_l389_2;
  wire       [9:0]    _zz_when_Fp16Ops_l395_2;
  reg        [22:0]   _zz_when_Fp16Ops_l496_1;
  wire                when_Fp16Ops_l395_2;
  wire                when_Fp16Ops_l397_2;
  wire                when_Fp16Ops_l283_2;
  wire                when_Fp16Ops_l293_2;
  reg        [15:0]   _zz_sum16;
  wire                _zz_sum16_1;
  wire       [23:0]   _zz_sum16_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473_1;
  wire                when_Fp16Ops_l473_1;
  wire                when_Fp16Ops_l461_1;
  wire                when_Fp16Ops_l467_1;
  wire       [31:0]   _zz_sum16_3;
  wire       [4:0]    _zz_sum16_4;
  wire       [31:0]   _zz_sum16_5;
  reg        [9:0]    _zz_sum16_6;
  reg                 _zz_sum16_7;
  reg                 _zz_sum16_8;
  reg                 _zz_sum16_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499_3;
  wire       [10:0]   _zz_sum16_10;
  wire                _zz_when_Fp16Ops_l499_4;
  wire       [9:0]    _zz_when_Fp16Ops_l499_5;
  wire       [9:0]    _zz_sum16_11;
  wire                when_Fp16Ops_l496_1;
  wire                when_Fp16Ops_l497_1;
  wire                when_Fp16Ops_l498_1;
  wire                when_Fp16Ops_l499_1;
  wire                when_Fp16Ops_l500_1;
  wire                when_Fp16Ops_l501_1;
  reg        [31:0]   _zz_when_Fp16Ops_l546;
  wire                _zz_when_Fp16Ops_l546_1;
  wire       [4:0]    _zz_when_Fp16Ops_l230_2;
  wire       [9:0]    _zz_when_Fp16Ops_l231_2;
  wire                when_Fp16Ops_l230_2;
  wire                when_Fp16Ops_l231_2;
  wire       [15:0]   _zz_when_Fp16Ops_l90_53;
  wire       [7:0]    _zz_when_Fp16Ops_l90_54;
  wire                _zz_when_Fp16Ops_l90_55;
  wire       [7:0]    _zz_when_Fp16Ops_l90_56;
  wire       [3:0]    _zz_when_Fp16Ops_l90_57;
  wire                _zz_when_Fp16Ops_l90_58;
  wire       [3:0]    _zz_when_Fp16Ops_l90_59;
  reg        [2:0]    _zz_when_Fp16Ops_l546_2;
  wire                when_Fp16Ops_l90_8;
  wire                when_Fp16Ops_l92_8;
  wire                when_Fp16Ops_l94_8;
  wire                when_Fp16Ops_l96_8;
  wire       [3:0]    _zz_when_Fp16Ops_l546_3;
  wire       [4:0]    _zz_when_Fp16Ops_l546_4;
  wire                when_Fp16Ops_l243_2;
  reg        [31:0]   _zz_when_Fp16Ops_l546_5;
  wire                _zz_when_Fp16Ops_l546_6;
  wire       [4:0]    _zz_when_Fp16Ops_l230_3;
  wire       [9:0]    _zz_when_Fp16Ops_l231_3;
  wire                when_Fp16Ops_l230_3;
  wire                when_Fp16Ops_l231_3;
  wire       [15:0]   _zz_when_Fp16Ops_l90_60;
  wire       [7:0]    _zz_when_Fp16Ops_l90_61;
  wire                _zz_when_Fp16Ops_l90_62;
  wire       [7:0]    _zz_when_Fp16Ops_l90_63;
  wire       [3:0]    _zz_when_Fp16Ops_l90_64;
  wire                _zz_when_Fp16Ops_l90_65;
  wire       [3:0]    _zz_when_Fp16Ops_l90_66;
  reg        [2:0]    _zz_when_Fp16Ops_l546_7;
  wire                when_Fp16Ops_l90_9;
  wire                when_Fp16Ops_l92_9;
  wire                when_Fp16Ops_l94_9;
  wire                when_Fp16Ops_l96_9;
  wire       [3:0]    _zz_when_Fp16Ops_l546_8;
  wire       [4:0]    _zz_when_Fp16Ops_l546_9;
  wire                when_Fp16Ops_l243_3;
  reg        [31:0]   _zz_when_Fp16Ops_l496_2;
  wire                _zz_when_Fp16Ops_l496_3;
  wire                when_Fp16Ops_l546_1;
  wire       [47:0]   _zz_when_Fp16Ops_l568_1;
  wire                when_Fp16Ops_l568_1;
  reg        [22:0]   _zz_when_Fp16Ops_l581_3;
  reg                 _zz_when_Fp16Ops_l581_4;
  wire       [23:0]   _zz_when_Fp16Ops_l581_5;
  wire                when_Fp16Ops_l581_1;
  wire       [9:0]    _zz_when_Fp16Ops_l584_1;
  reg        [22:0]   _zz_when_Fp16Ops_l496_4;
  wire                when_Fp16Ops_l584_1;
  wire                when_Fp16Ops_l586_1;
  wire                when_Fp16Ops_l548_1;
  wire                when_Fp16Ops_l550_1;
  wire                when_Fp16Ops_l552_1;
  reg        [15:0]   _zz_prod16;
  wire                _zz_prod16_1;
  wire       [23:0]   _zz_prod16_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473_2;
  wire                when_Fp16Ops_l473_2;
  wire                when_Fp16Ops_l461_2;
  wire                when_Fp16Ops_l467_2;
  wire       [31:0]   _zz_prod16_3;
  wire       [4:0]    _zz_prod16_4;
  wire       [31:0]   _zz_prod16_5;
  reg        [9:0]    _zz_prod16_6;
  reg                 _zz_prod16_7;
  reg                 _zz_prod16_8;
  reg                 _zz_prod16_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499_6;
  wire       [10:0]   _zz_prod16_10;
  wire                _zz_when_Fp16Ops_l499_7;
  wire       [9:0]    _zz_when_Fp16Ops_l499_8;
  wire       [9:0]    _zz_prod16_11;
  wire                when_Fp16Ops_l496_2;
  wire                when_Fp16Ops_l497_2;
  wire                when_Fp16Ops_l498_2;
  wire                when_Fp16Ops_l499_2;
  wire                when_Fp16Ops_l500_2;
  wire                when_Fp16Ops_l501_2;
  wire                _zz_when_Fp16Ops_l525;
  wire                _zz_when_Fp16Ops_l525_1;
  wire       [30:0]   _zz_a32_gt_b32;
  wire       [30:0]   _zz_a32_gt_b32_1;
  wire                _zz_when_Fp16Ops_l523;
  wire                _zz_when_Fp16Ops_l523_1;
  reg                 _zz_a32_gt_b32_2;
  wire                when_Fp16Ops_l521;
  wire                when_Fp16Ops_l523;
  wire                when_Fp16Ops_l525;
  wire                when_Fp16Ops_l528;
  wire                when_Fp16Ops_l530;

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
  assign _zz__zz_sum32 = _zz_when_Fp16Ops_l395[7 : 0];
  assign _zz__zz_when_Fp16Ops_l581_2 = {1'd0, _zz_when_Fp16Ops_l581};
  assign _zz__zz_when_Fp16Ops_l581_2_2 = _zz_when_Fp16Ops_l581_1;
  assign _zz__zz_when_Fp16Ops_l581_2_1 = {23'd0, _zz__zz_when_Fp16Ops_l581_2_2};
  assign _zz__zz_when_Fp16Ops_l584 = ($signed(_zz__zz_when_Fp16Ops_l584_1) + $signed(_zz__zz_when_Fp16Ops_l584_9));
  assign _zz__zz_when_Fp16Ops_l584_1 = ($signed(_zz__zz_when_Fp16Ops_l584_2) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l584_2 = ($signed(_zz__zz_when_Fp16Ops_l584_3) + $signed(_zz__zz_when_Fp16Ops_l584_6));
  assign _zz__zz_when_Fp16Ops_l584_3 = _zz__zz_when_Fp16Ops_l584_4;
  assign _zz__zz_when_Fp16Ops_l584_5 = a32[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_4 = {2'd0, _zz__zz_when_Fp16Ops_l584_5};
  assign _zz__zz_when_Fp16Ops_l584_6 = _zz__zz_when_Fp16Ops_l584_7;
  assign _zz__zz_when_Fp16Ops_l584_8 = b32[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_7 = {2'd0, _zz__zz_when_Fp16Ops_l584_8};
  assign _zz__zz_when_Fp16Ops_l584_9 = _zz__zz_when_Fp16Ops_l584_10;
  assign _zz__zz_when_Fp16Ops_l584_11 = when_Fp16Ops_l568;
  assign _zz__zz_when_Fp16Ops_l584_10 = {9'd0, _zz__zz_when_Fp16Ops_l584_11};
  assign _zz__zz_when_Fp16Ops_l584_12 = _zz__zz_when_Fp16Ops_l584_13;
  assign _zz__zz_when_Fp16Ops_l584_14 = when_Fp16Ops_l581;
  assign _zz__zz_when_Fp16Ops_l584_13 = {9'd0, _zz__zz_when_Fp16Ops_l584_14};
  assign _zz__zz_prod32 = _zz_when_Fp16Ops_l584[7 : 0];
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
  assign _zz__zz_sub32 = _zz_when_Fp16Ops_l395_1[7 : 0];
  assign _zz__zz_when_Fp16Ops_l473 = _zz__zz_when_Fp16Ops_l473_1;
  assign _zz__zz_when_Fp16Ops_l473_2 = a32[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_2};
  assign _zz__zz_a32_to_fp16_4_1 = _zz__zz_a32_to_fp16_4_2;
  assign _zz__zz_a32_to_fp16_4 = _zz__zz_a32_to_fp16_4_1[4:0];
  assign _zz__zz_a32_to_fp16_4_2 = ($signed(6'h0e) - $signed(_zz__zz_a32_to_fp16_4_3));
  assign _zz__zz_a32_to_fp16_4_3 = _zz_when_Fp16Ops_l473[5:0];
  assign _zz__zz_a32_to_fp16_9 = (_zz__zz_a32_to_fp16_9_1 - 33'h000000001);
  assign _zz__zz_a32_to_fp16_9_1 = (33'h000000001 <<< _zz_a32_to_fp16_4);
  assign _zz__zz_a32_to_fp16_10 = {1'd0, _zz_a32_to_fp16_6};
  assign _zz__zz_a32_to_fp16_10_2 = (_zz_a32_to_fp16_7 && ((_zz_a32_to_fp16_8 || _zz_a32_to_fp16_9) || _zz_a32_to_fp16_6[0]));
  assign _zz__zz_a32_to_fp16_10_1 = {10'd0, _zz__zz_a32_to_fp16_10_2};
  assign _zz__zz_when_Fp16Ops_l499_2 = _zz__zz_when_Fp16Ops_l499_2_1;
  assign _zz__zz_when_Fp16Ops_l499_2_2 = _zz_when_Fp16Ops_l499_1;
  assign _zz__zz_when_Fp16Ops_l499_2_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_2_2};
  assign _zz__zz_a32_to_fp16 = _zz_when_Fp16Ops_l499_2[4 : 0];
  assign _zz__zz_when_Fp16Ops_l295_3 = (4'b0100 + _zz__zz_when_Fp16Ops_l295_3_1);
  assign _zz__zz_when_Fp16Ops_l295_3_1 = {1'd0, _zz_when_Fp16Ops_l295_2};
  assign _zz__zz_when_Fp16Ops_l295_3_2 = {1'd0, _zz_when_Fp16Ops_l295_2};
  assign _zz__zz_when_Fp16Ops_l295_4 = ((_zz_when_Fp16Ops_l90_28 ? _zz__zz_when_Fp16Ops_l295_4_1 : _zz__zz_when_Fp16Ops_l295_4_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l295_4_1 = (5'h08 + _zz__zz_when_Fp16Ops_l295_4_2);
  assign _zz__zz_when_Fp16Ops_l295_4_2 = {1'd0, _zz_when_Fp16Ops_l295_3};
  assign _zz__zz_when_Fp16Ops_l295_4_3 = {1'd0, _zz_when_Fp16Ops_l295_3};
  assign _zz__zz_when_Fp16Ops_l295 = (8'h71 - _zz__zz_when_Fp16Ops_l295_1);
  assign _zz__zz_when_Fp16Ops_l295_1 = {3'd0, _zz_when_Fp16Ops_l295_4};
  assign _zz__zz_when_Fp16Ops_l295_2 = (_zz__zz_when_Fp16Ops_l295_5 <<< _zz_when_Fp16Ops_l295_4);
  assign _zz__zz_when_Fp16Ops_l295_5 = {1'd0, _zz_when_Fp16Ops_l231};
  assign _zz__zz_when_Fp16Ops_l295_6 = (_zz__zz_when_Fp16Ops_l295_7 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l295_7 = {3'd0, _zz_when_Fp16Ops_l230};
  assign _zz__zz_when_Fp16Ops_l297_4 = (4'b0100 + _zz__zz_when_Fp16Ops_l297_4_1);
  assign _zz__zz_when_Fp16Ops_l297_4_1 = {1'd0, _zz_when_Fp16Ops_l297_3};
  assign _zz__zz_when_Fp16Ops_l297_4_2 = {1'd0, _zz_when_Fp16Ops_l297_3};
  assign _zz__zz_when_Fp16Ops_l297_5 = ((_zz_when_Fp16Ops_l90_35 ? _zz__zz_when_Fp16Ops_l297_5_1 : _zz__zz_when_Fp16Ops_l297_5_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l297_5_1 = (5'h08 + _zz__zz_when_Fp16Ops_l297_5_2);
  assign _zz__zz_when_Fp16Ops_l297_5_2 = {1'd0, _zz_when_Fp16Ops_l297_4};
  assign _zz__zz_when_Fp16Ops_l297_5_3 = {1'd0, _zz_when_Fp16Ops_l297_4};
  assign _zz__zz_when_Fp16Ops_l297_1 = (8'h71 - _zz__zz_when_Fp16Ops_l297_1_1);
  assign _zz__zz_when_Fp16Ops_l297_1_1 = {3'd0, _zz_when_Fp16Ops_l297_5};
  assign _zz__zz_when_Fp16Ops_l297_1_2 = (_zz__zz_when_Fp16Ops_l297_1_3 <<< _zz_when_Fp16Ops_l297_5);
  assign _zz__zz_when_Fp16Ops_l297_1_3 = {1'd0, _zz_when_Fp16Ops_l231_1};
  assign _zz__zz_when_Fp16Ops_l297_1_4 = (_zz__zz_when_Fp16Ops_l297_1_5 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l297_1_5 = {3'd0, _zz_when_Fp16Ops_l230_1};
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
  assign _zz__zz_when_Fp16Ops_l496 = _zz_when_Fp16Ops_l395_2[7 : 0];
  assign _zz__zz_when_Fp16Ops_l473_1_1 = _zz__zz_when_Fp16Ops_l473_1_2;
  assign _zz__zz_when_Fp16Ops_l473_1_3 = _zz_when_Fp16Ops_l496[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_1_2 = {2'd0, _zz__zz_when_Fp16Ops_l473_1_3};
  assign _zz__zz_sum16_4_1 = _zz__zz_sum16_4_2;
  assign _zz__zz_sum16_4 = _zz__zz_sum16_4_1[4:0];
  assign _zz__zz_sum16_4_2 = ($signed(6'h0e) - $signed(_zz__zz_sum16_4_3));
  assign _zz__zz_sum16_4_3 = _zz_when_Fp16Ops_l473_1[5:0];
  assign _zz__zz_sum16_9 = (_zz__zz_sum16_9_1 - 33'h000000001);
  assign _zz__zz_sum16_9_1 = (33'h000000001 <<< _zz_sum16_4);
  assign _zz__zz_sum16_10 = {1'd0, _zz_sum16_6};
  assign _zz__zz_sum16_10_2 = (_zz_sum16_7 && ((_zz_sum16_8 || _zz_sum16_9) || _zz_sum16_6[0]));
  assign _zz__zz_sum16_10_1 = {10'd0, _zz__zz_sum16_10_2};
  assign _zz__zz_when_Fp16Ops_l499_5 = _zz__zz_when_Fp16Ops_l499_5_1;
  assign _zz__zz_when_Fp16Ops_l499_5_2 = _zz_when_Fp16Ops_l499_4;
  assign _zz__zz_when_Fp16Ops_l499_5_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_5_2};
  assign _zz__zz_sum16 = _zz_when_Fp16Ops_l499_5[4 : 0];
  assign _zz__zz_when_Fp16Ops_l546_3 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_3_1);
  assign _zz__zz_when_Fp16Ops_l546_3_1 = {1'd0, _zz_when_Fp16Ops_l546_2};
  assign _zz__zz_when_Fp16Ops_l546_3_2 = {1'd0, _zz_when_Fp16Ops_l546_2};
  assign _zz__zz_when_Fp16Ops_l546_4 = ((_zz_when_Fp16Ops_l90_55 ? _zz__zz_when_Fp16Ops_l546_4_1 : _zz__zz_when_Fp16Ops_l546_4_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_4_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_4_2);
  assign _zz__zz_when_Fp16Ops_l546_4_2 = {1'd0, _zz_when_Fp16Ops_l546_3};
  assign _zz__zz_when_Fp16Ops_l546_4_3 = {1'd0, _zz_when_Fp16Ops_l546_3};
  assign _zz__zz_when_Fp16Ops_l546 = (8'h71 - _zz__zz_when_Fp16Ops_l546_1);
  assign _zz__zz_when_Fp16Ops_l546_1 = {3'd0, _zz_when_Fp16Ops_l546_4};
  assign _zz__zz_when_Fp16Ops_l546_2 = (_zz__zz_when_Fp16Ops_l546_5 <<< _zz_when_Fp16Ops_l546_4);
  assign _zz__zz_when_Fp16Ops_l546_5 = {1'd0, _zz_when_Fp16Ops_l231_2};
  assign _zz__zz_when_Fp16Ops_l546_6 = (_zz__zz_when_Fp16Ops_l546_7 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_7 = {3'd0, _zz_when_Fp16Ops_l230_2};
  assign _zz__zz_when_Fp16Ops_l546_8 = (4'b0100 + _zz__zz_when_Fp16Ops_l546_8_1);
  assign _zz__zz_when_Fp16Ops_l546_8_1 = {1'd0, _zz_when_Fp16Ops_l546_7};
  assign _zz__zz_when_Fp16Ops_l546_8_2 = {1'd0, _zz_when_Fp16Ops_l546_7};
  assign _zz__zz_when_Fp16Ops_l546_9 = ((_zz_when_Fp16Ops_l90_62 ? _zz__zz_when_Fp16Ops_l546_9_1 : _zz__zz_when_Fp16Ops_l546_9_3) - 5'h06);
  assign _zz__zz_when_Fp16Ops_l546_9_1 = (5'h08 + _zz__zz_when_Fp16Ops_l546_9_2);
  assign _zz__zz_when_Fp16Ops_l546_9_2 = {1'd0, _zz_when_Fp16Ops_l546_8};
  assign _zz__zz_when_Fp16Ops_l546_9_3 = {1'd0, _zz_when_Fp16Ops_l546_8};
  assign _zz__zz_when_Fp16Ops_l546_5_1 = (8'h71 - _zz__zz_when_Fp16Ops_l546_5_2);
  assign _zz__zz_when_Fp16Ops_l546_5_2 = {3'd0, _zz_when_Fp16Ops_l546_9};
  assign _zz__zz_when_Fp16Ops_l546_5_3 = (_zz__zz_when_Fp16Ops_l546_5_4 <<< _zz_when_Fp16Ops_l546_9);
  assign _zz__zz_when_Fp16Ops_l546_5_4 = {1'd0, _zz_when_Fp16Ops_l231_3};
  assign _zz__zz_when_Fp16Ops_l546_5_5 = (_zz__zz_when_Fp16Ops_l546_5_6 + 8'h70);
  assign _zz__zz_when_Fp16Ops_l546_5_6 = {3'd0, _zz_when_Fp16Ops_l230_3};
  assign _zz__zz_when_Fp16Ops_l581_5 = {1'd0, _zz_when_Fp16Ops_l581_3};
  assign _zz__zz_when_Fp16Ops_l581_5_2 = _zz_when_Fp16Ops_l581_4;
  assign _zz__zz_when_Fp16Ops_l581_5_1 = {23'd0, _zz__zz_when_Fp16Ops_l581_5_2};
  assign _zz__zz_when_Fp16Ops_l584_1_1 = ($signed(_zz__zz_when_Fp16Ops_l584_1_2) + $signed(_zz__zz_when_Fp16Ops_l584_1_10));
  assign _zz__zz_when_Fp16Ops_l584_1_2 = ($signed(_zz__zz_when_Fp16Ops_l584_1_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l584_1_3 = ($signed(_zz__zz_when_Fp16Ops_l584_1_4) + $signed(_zz__zz_when_Fp16Ops_l584_1_7));
  assign _zz__zz_when_Fp16Ops_l584_1_4 = _zz__zz_when_Fp16Ops_l584_1_5;
  assign _zz__zz_when_Fp16Ops_l584_1_6 = _zz_when_Fp16Ops_l546[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_1_5 = {2'd0, _zz__zz_when_Fp16Ops_l584_1_6};
  assign _zz__zz_when_Fp16Ops_l584_1_7 = _zz__zz_when_Fp16Ops_l584_1_8;
  assign _zz__zz_when_Fp16Ops_l584_1_9 = _zz_when_Fp16Ops_l546_5[30 : 23];
  assign _zz__zz_when_Fp16Ops_l584_1_8 = {2'd0, _zz__zz_when_Fp16Ops_l584_1_9};
  assign _zz__zz_when_Fp16Ops_l584_1_10 = _zz__zz_when_Fp16Ops_l584_1_11;
  assign _zz__zz_when_Fp16Ops_l584_1_12 = when_Fp16Ops_l568_1;
  assign _zz__zz_when_Fp16Ops_l584_1_11 = {9'd0, _zz__zz_when_Fp16Ops_l584_1_12};
  assign _zz__zz_when_Fp16Ops_l584_1_13 = _zz__zz_when_Fp16Ops_l584_1_14;
  assign _zz__zz_when_Fp16Ops_l584_1_15 = when_Fp16Ops_l581_1;
  assign _zz__zz_when_Fp16Ops_l584_1_14 = {9'd0, _zz__zz_when_Fp16Ops_l584_1_15};
  assign _zz__zz_when_Fp16Ops_l496_2 = _zz_when_Fp16Ops_l584_1[7 : 0];
  assign _zz__zz_when_Fp16Ops_l473_2_1 = _zz__zz_when_Fp16Ops_l473_2_2;
  assign _zz__zz_when_Fp16Ops_l473_2_3 = _zz_when_Fp16Ops_l496_2[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_2_2 = {2'd0, _zz__zz_when_Fp16Ops_l473_2_3};
  assign _zz__zz_prod16_4_1 = _zz__zz_prod16_4_2;
  assign _zz__zz_prod16_4 = _zz__zz_prod16_4_1[4:0];
  assign _zz__zz_prod16_4_2 = ($signed(6'h0e) - $signed(_zz__zz_prod16_4_3));
  assign _zz__zz_prod16_4_3 = _zz_when_Fp16Ops_l473_2[5:0];
  assign _zz__zz_prod16_9 = (_zz__zz_prod16_9_1 - 33'h000000001);
  assign _zz__zz_prod16_9_1 = (33'h000000001 <<< _zz_prod16_4);
  assign _zz__zz_prod16_10 = {1'd0, _zz_prod16_6};
  assign _zz__zz_prod16_10_2 = (_zz_prod16_7 && ((_zz_prod16_8 || _zz_prod16_9) || _zz_prod16_6[0]));
  assign _zz__zz_prod16_10_1 = {10'd0, _zz__zz_prod16_10_2};
  assign _zz__zz_when_Fp16Ops_l499_8 = _zz__zz_when_Fp16Ops_l499_8_1;
  assign _zz__zz_when_Fp16Ops_l499_8_2 = _zz_when_Fp16Ops_l499_7;
  assign _zz__zz_when_Fp16Ops_l499_8_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_8_2};
  assign _zz__zz_prod16 = _zz_when_Fp16Ops_l499_8[4 : 0];
  assign _zz_when_Fp16Ops_l284 = a32[31];
  assign _zz_when_Fp16Ops_l284_1 = b32[31];
  assign _zz_when_Fp16Ops_l323 = a32[30 : 23];
  assign _zz_when_Fp16Ops_l323_1 = b32[30 : 23];
  assign when_Fp16Ops_l295 = (a32[30 : 0] == 31'h0);
  assign when_Fp16Ops_l297 = (b32[30 : 0] == 31'h0);
  assign when_Fp16Ops_l289 = ((a32[30 : 23] == 8'hff) && (a32[22 : 0] == 23'h0));
  assign when_Fp16Ops_l291 = ((b32[30 : 23] == 8'hff) && (b32[22 : 0] == 23'h0));
  assign when_Fp16Ops_l280 = (((a32[30 : 23] == 8'hff) && (a32[22 : 0] != 23'h0)) || ((b32[30 : 23] == 8'hff) && (b32[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l280) begin
      _zz_sum32 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l283) begin
        if(when_Fp16Ops_l284) begin
          _zz_sum32 = 32'h7fc00000;
        end else begin
          _zz_sum32 = a32;
        end
      end else begin
        if(when_Fp16Ops_l289) begin
          _zz_sum32 = a32;
        end else begin
          if(when_Fp16Ops_l291) begin
            _zz_sum32 = b32;
          end else begin
            if(when_Fp16Ops_l293) begin
              _zz_sum32 = 32'h0;
            end else begin
              if(when_Fp16Ops_l295) begin
                _zz_sum32 = b32;
              end else begin
                if(when_Fp16Ops_l297) begin
                  _zz_sum32 = a32;
                end else begin
                  if(when_Fp16Ops_l342) begin
                    _zz_sum32 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l395) begin
                      _zz_sum32 = {{_zz_when_Fp16Ops_l334_3,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l397) begin
                        _zz_sum32 = {_zz_when_Fp16Ops_l334_3,31'h0};
                      end else begin
                        _zz_sum32 = {{_zz_when_Fp16Ops_l334_3,_zz__zz_sum32},_zz_sum32_1};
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
  assign _zz_when_Fp16Ops_l334 = {1'b1,a32[22 : 0]};
  assign _zz_when_Fp16Ops_l334_1 = {1'b1,b32[22 : 0]};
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
  assign _zz_when_Fp16Ops_l90 = (_zz_when_Fp16Ops_l372_3 ? _zz_when_Fp16Ops_l372_1[15 : 0] : _zz_when_Fp16Ops_l372_2);
  assign _zz_when_Fp16Ops_l90_1 = _zz_when_Fp16Ops_l90[15 : 8];
  assign _zz_when_Fp16Ops_l90_2 = (_zz_when_Fp16Ops_l90_1 == 8'h0);
  assign _zz_when_Fp16Ops_l90_3 = (_zz_when_Fp16Ops_l90_2 ? _zz_when_Fp16Ops_l90[7 : 0] : _zz_when_Fp16Ops_l90_1);
  assign _zz_when_Fp16Ops_l90_4 = _zz_when_Fp16Ops_l90_3[7 : 4];
  assign _zz_when_Fp16Ops_l90_5 = (_zz_when_Fp16Ops_l90_4 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_6 = (_zz_when_Fp16Ops_l90_5 ? _zz_when_Fp16Ops_l90_3[3 : 0] : _zz_when_Fp16Ops_l90_4);
  assign when_Fp16Ops_l90 = _zz_when_Fp16Ops_l90_6[3];
  always @(*) begin
    if(when_Fp16Ops_l90) begin
      _zz_when_Fp16Ops_l372_4 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92) begin
        _zz_when_Fp16Ops_l372_4 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94) begin
          _zz_when_Fp16Ops_l372_4 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96) begin
            _zz_when_Fp16Ops_l372_4 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_4 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92 = _zz_when_Fp16Ops_l90_6[2];
  assign when_Fp16Ops_l94 = _zz_when_Fp16Ops_l90_6[1];
  assign when_Fp16Ops_l96 = _zz_when_Fp16Ops_l90_6[0];
  assign _zz_when_Fp16Ops_l372_5 = (_zz_when_Fp16Ops_l90_5 ? _zz__zz_when_Fp16Ops_l372_5 : _zz__zz_when_Fp16Ops_l372_5_2);
  assign _zz_when_Fp16Ops_l372_6 = (_zz_when_Fp16Ops_l90_2 ? _zz__zz_when_Fp16Ops_l372_6 : _zz__zz_when_Fp16Ops_l372_6_2);
  assign _zz_when_Fp16Ops_l90_7 = _zz_when_Fp16Ops_l372[15 : 0];
  assign _zz_when_Fp16Ops_l90_8 = _zz_when_Fp16Ops_l90_7[15 : 8];
  assign _zz_when_Fp16Ops_l372_7 = (_zz_when_Fp16Ops_l90_8 == 8'h0);
  assign _zz_when_Fp16Ops_l90_9 = (_zz_when_Fp16Ops_l372_7 ? _zz_when_Fp16Ops_l90_7[7 : 0] : _zz_when_Fp16Ops_l90_8);
  assign _zz_when_Fp16Ops_l90_10 = _zz_when_Fp16Ops_l90_9[7 : 4];
  assign _zz_when_Fp16Ops_l90_11 = (_zz_when_Fp16Ops_l90_10 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_12 = (_zz_when_Fp16Ops_l90_11 ? _zz_when_Fp16Ops_l90_9[3 : 0] : _zz_when_Fp16Ops_l90_10);
  assign when_Fp16Ops_l90_1 = _zz_when_Fp16Ops_l90_12[3];
  always @(*) begin
    if(when_Fp16Ops_l90_1) begin
      _zz_when_Fp16Ops_l372_8 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_1) begin
        _zz_when_Fp16Ops_l372_8 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_1) begin
          _zz_when_Fp16Ops_l372_8 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_1) begin
            _zz_when_Fp16Ops_l372_8 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_8 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_1 = _zz_when_Fp16Ops_l90_12[2];
  assign when_Fp16Ops_l94_1 = _zz_when_Fp16Ops_l90_12[1];
  assign when_Fp16Ops_l96_1 = _zz_when_Fp16Ops_l90_12[0];
  assign _zz_when_Fp16Ops_l372_9 = (_zz_when_Fp16Ops_l90_11 ? _zz__zz_when_Fp16Ops_l372_9 : _zz__zz_when_Fp16Ops_l372_9_2);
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
      _zz_sum32_1 = 23'h0;
    end else begin
      _zz_sum32_1 = _zz_when_Fp16Ops_l389_1[22 : 0];
    end
  end

  assign when_Fp16Ops_l395 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l395));
  assign when_Fp16Ops_l397 = ($signed(_zz_when_Fp16Ops_l395) <= $signed(10'h0));
  assign when_Fp16Ops_l283 = (when_Fp16Ops_l289 && when_Fp16Ops_l291);
  assign when_Fp16Ops_l293 = (when_Fp16Ops_l295 && when_Fp16Ops_l297);
  assign sum32 = _zz_sum32;
  assign _zz_prod32_1 = (a32[31] ^ b32[31]);
  assign when_Fp16Ops_l546 = (((a32[30 : 23] == 8'hff) && (a32[22 : 0] != 23'h0)) || ((b32[30 : 23] == 8'hff) && (b32[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l546) begin
      _zz_prod32 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l548) begin
        _zz_prod32 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l550) begin
          _zz_prod32 = {{_zz_prod32_1,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l552) begin
            _zz_prod32 = {_zz_prod32_1,31'h0};
          end else begin
            if(when_Fp16Ops_l584) begin
              _zz_prod32 = {{_zz_prod32_1,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l586) begin
                _zz_prod32 = {_zz_prod32_1,31'h0};
              end else begin
                _zz_prod32 = {{_zz_prod32_1,_zz__zz_prod32},_zz_prod32_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l568 = ({1'b1,a32[22 : 0]} * {1'b1,b32[22 : 0]});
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
      _zz_prod32_2 = 23'h0;
    end else begin
      _zz_prod32_2 = _zz_when_Fp16Ops_l581_2[22 : 0];
    end
  end

  assign when_Fp16Ops_l584 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l584));
  assign when_Fp16Ops_l586 = ($signed(_zz_when_Fp16Ops_l584) <= $signed(10'h0));
  assign when_Fp16Ops_l548 = ((((a32[30 : 23] == 8'hff) && (a32[22 : 0] == 23'h0)) && (b32[30 : 0] == 31'h0)) || ((a32[30 : 0] == 31'h0) && ((b32[30 : 23] == 8'hff) && (b32[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l550 = (((a32[30 : 23] == 8'hff) && (a32[22 : 0] == 23'h0)) || ((b32[30 : 23] == 8'hff) && (b32[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l552 = ((a32[30 : 0] == 31'h0) || (b32[30 : 0] == 31'h0));
  assign prod32 = _zz_prod32;
  assign _zz_when_Fp16Ops_l297 = {(! b32[31]),b32[30 : 0]};
  assign _zz_when_Fp16Ops_l284_2 = a32[31];
  assign _zz_when_Fp16Ops_l284_3 = _zz_when_Fp16Ops_l297[31];
  assign _zz_when_Fp16Ops_l323_4 = a32[30 : 23];
  assign _zz_when_Fp16Ops_l323_5 = _zz_when_Fp16Ops_l297[30 : 23];
  assign when_Fp16Ops_l295_1 = (a32[30 : 0] == 31'h0);
  assign when_Fp16Ops_l297_1 = (_zz_when_Fp16Ops_l297[30 : 0] == 31'h0);
  assign when_Fp16Ops_l289_1 = ((a32[30 : 23] == 8'hff) && (a32[22 : 0] == 23'h0));
  assign when_Fp16Ops_l291_1 = ((_zz_when_Fp16Ops_l297[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l297[22 : 0] == 23'h0));
  assign when_Fp16Ops_l280_1 = (((a32[30 : 23] == 8'hff) && (a32[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l297[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l297[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l280_1) begin
      _zz_sub32 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l283_1) begin
        if(when_Fp16Ops_l284_1) begin
          _zz_sub32 = 32'h7fc00000;
        end else begin
          _zz_sub32 = a32;
        end
      end else begin
        if(when_Fp16Ops_l289_1) begin
          _zz_sub32 = a32;
        end else begin
          if(when_Fp16Ops_l291_1) begin
            _zz_sub32 = _zz_when_Fp16Ops_l297;
          end else begin
            if(when_Fp16Ops_l293_1) begin
              _zz_sub32 = 32'h0;
            end else begin
              if(when_Fp16Ops_l295_1) begin
                _zz_sub32 = _zz_when_Fp16Ops_l297;
              end else begin
                if(when_Fp16Ops_l297_1) begin
                  _zz_sub32 = a32;
                end else begin
                  if(when_Fp16Ops_l342_1) begin
                    _zz_sub32 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l395_1) begin
                      _zz_sub32 = {{_zz_when_Fp16Ops_l334_7,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l397_1) begin
                        _zz_sub32 = {_zz_when_Fp16Ops_l334_7,31'h0};
                      end else begin
                        _zz_sub32 = {{_zz_when_Fp16Ops_l334_7,_zz__zz_sub32},_zz_sub32_1};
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
  assign _zz_when_Fp16Ops_l334_4 = {1'b1,a32[22 : 0]};
  assign _zz_when_Fp16Ops_l334_5 = {1'b1,_zz_when_Fp16Ops_l297[22 : 0]};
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
  assign _zz_when_Fp16Ops_l90_13 = (_zz_when_Fp16Ops_l372_14 ? _zz_when_Fp16Ops_l372_12[15 : 0] : _zz_when_Fp16Ops_l372_13);
  assign _zz_when_Fp16Ops_l90_14 = _zz_when_Fp16Ops_l90_13[15 : 8];
  assign _zz_when_Fp16Ops_l90_15 = (_zz_when_Fp16Ops_l90_14 == 8'h0);
  assign _zz_when_Fp16Ops_l90_16 = (_zz_when_Fp16Ops_l90_15 ? _zz_when_Fp16Ops_l90_13[7 : 0] : _zz_when_Fp16Ops_l90_14);
  assign _zz_when_Fp16Ops_l90_17 = _zz_when_Fp16Ops_l90_16[7 : 4];
  assign _zz_when_Fp16Ops_l90_18 = (_zz_when_Fp16Ops_l90_17 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_19 = (_zz_when_Fp16Ops_l90_18 ? _zz_when_Fp16Ops_l90_16[3 : 0] : _zz_when_Fp16Ops_l90_17);
  assign when_Fp16Ops_l90_2 = _zz_when_Fp16Ops_l90_19[3];
  always @(*) begin
    if(when_Fp16Ops_l90_2) begin
      _zz_when_Fp16Ops_l372_15 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_2) begin
        _zz_when_Fp16Ops_l372_15 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_2) begin
          _zz_when_Fp16Ops_l372_15 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_2) begin
            _zz_when_Fp16Ops_l372_15 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_15 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_2 = _zz_when_Fp16Ops_l90_19[2];
  assign when_Fp16Ops_l94_2 = _zz_when_Fp16Ops_l90_19[1];
  assign when_Fp16Ops_l96_2 = _zz_when_Fp16Ops_l90_19[0];
  assign _zz_when_Fp16Ops_l372_16 = (_zz_when_Fp16Ops_l90_18 ? _zz__zz_when_Fp16Ops_l372_16 : _zz__zz_when_Fp16Ops_l372_16_2);
  assign _zz_when_Fp16Ops_l372_17 = (_zz_when_Fp16Ops_l90_15 ? _zz__zz_when_Fp16Ops_l372_17 : _zz__zz_when_Fp16Ops_l372_17_2);
  assign _zz_when_Fp16Ops_l90_20 = _zz_when_Fp16Ops_l372_11[15 : 0];
  assign _zz_when_Fp16Ops_l90_21 = _zz_when_Fp16Ops_l90_20[15 : 8];
  assign _zz_when_Fp16Ops_l372_18 = (_zz_when_Fp16Ops_l90_21 == 8'h0);
  assign _zz_when_Fp16Ops_l90_22 = (_zz_when_Fp16Ops_l372_18 ? _zz_when_Fp16Ops_l90_20[7 : 0] : _zz_when_Fp16Ops_l90_21);
  assign _zz_when_Fp16Ops_l90_23 = _zz_when_Fp16Ops_l90_22[7 : 4];
  assign _zz_when_Fp16Ops_l90_24 = (_zz_when_Fp16Ops_l90_23 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_25 = (_zz_when_Fp16Ops_l90_24 ? _zz_when_Fp16Ops_l90_22[3 : 0] : _zz_when_Fp16Ops_l90_23);
  assign when_Fp16Ops_l90_3 = _zz_when_Fp16Ops_l90_25[3];
  always @(*) begin
    if(when_Fp16Ops_l90_3) begin
      _zz_when_Fp16Ops_l372_19 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_3) begin
        _zz_when_Fp16Ops_l372_19 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_3) begin
          _zz_when_Fp16Ops_l372_19 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_3) begin
            _zz_when_Fp16Ops_l372_19 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_19 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_3 = _zz_when_Fp16Ops_l90_25[2];
  assign when_Fp16Ops_l94_3 = _zz_when_Fp16Ops_l90_25[1];
  assign when_Fp16Ops_l96_3 = _zz_when_Fp16Ops_l90_25[0];
  assign _zz_when_Fp16Ops_l372_20 = (_zz_when_Fp16Ops_l90_24 ? _zz__zz_when_Fp16Ops_l372_20 : _zz__zz_when_Fp16Ops_l372_20_2);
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
      _zz_sub32_1 = 23'h0;
    end else begin
      _zz_sub32_1 = _zz_when_Fp16Ops_l389_3[22 : 0];
    end
  end

  assign when_Fp16Ops_l395_1 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l395_1));
  assign when_Fp16Ops_l397_1 = ($signed(_zz_when_Fp16Ops_l395_1) <= $signed(10'h0));
  assign when_Fp16Ops_l283_1 = (when_Fp16Ops_l289_1 && when_Fp16Ops_l291_1);
  assign when_Fp16Ops_l293_1 = (when_Fp16Ops_l295_1 && when_Fp16Ops_l297_1);
  assign sub32 = _zz_sub32;
  assign _zz_a32_to_fp16_1 = a32[31];
  assign _zz_a32_to_fp16_2 = {1'b1,a32[22 : 0]};
  assign _zz_when_Fp16Ops_l473 = ($signed(_zz__zz_when_Fp16Ops_l473) - $signed(10'h070));
  assign when_Fp16Ops_l473 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473));
  assign when_Fp16Ops_l461 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473)) && ($signed(_zz_when_Fp16Ops_l473) < $signed(10'h01f)));
  assign when_Fp16Ops_l467 = (($signed(_zz_when_Fp16Ops_l473) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473)));
  assign _zz_a32_to_fp16_3 = {8'h0,_zz_a32_to_fp16_2};
  assign _zz_a32_to_fp16_4 = (_zz__zz_a32_to_fp16_4 - 5'h02);
  assign _zz_a32_to_fp16_5 = (_zz_a32_to_fp16_3 >>> _zz_a32_to_fp16_4);
  always @(*) begin
    if(when_Fp16Ops_l461) begin
      _zz_a32_to_fp16_6 = _zz_a32_to_fp16_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467) begin
        _zz_a32_to_fp16_6 = _zz_a32_to_fp16_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473) begin
          _zz_a32_to_fp16_6 = 10'h0;
        end else begin
          _zz_a32_to_fp16_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461) begin
      _zz_a32_to_fp16_7 = _zz_a32_to_fp16_2[12];
    end else begin
      if(when_Fp16Ops_l467) begin
        _zz_a32_to_fp16_7 = _zz_a32_to_fp16_5[1];
      end else begin
        if(when_Fp16Ops_l473) begin
          _zz_a32_to_fp16_7 = 1'b0;
        end else begin
          _zz_a32_to_fp16_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461) begin
      _zz_a32_to_fp16_8 = _zz_a32_to_fp16_2[11];
    end else begin
      if(when_Fp16Ops_l467) begin
        _zz_a32_to_fp16_8 = _zz_a32_to_fp16_5[0];
      end else begin
        if(when_Fp16Ops_l473) begin
          _zz_a32_to_fp16_8 = 1'b0;
        end else begin
          _zz_a32_to_fp16_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461) begin
      _zz_a32_to_fp16_9 = (|_zz_a32_to_fp16_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467) begin
        _zz_a32_to_fp16_9 = (|(_zz_a32_to_fp16_3 & _zz__zz_a32_to_fp16_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473) begin
          _zz_a32_to_fp16_9 = 1'b0;
        end else begin
          _zz_a32_to_fp16_9 = (|_zz_a32_to_fp16_2);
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

  assign _zz_a32_to_fp16_10 = (_zz__zz_a32_to_fp16_10 + _zz__zz_a32_to_fp16_10_1);
  assign _zz_when_Fp16Ops_l499_1 = _zz_a32_to_fp16_10[10];
  assign _zz_when_Fp16Ops_l499_2 = ($signed(_zz_when_Fp16Ops_l499) + $signed(_zz__zz_when_Fp16Ops_l499_2));
  assign _zz_a32_to_fp16_11 = (_zz_when_Fp16Ops_l499_1 ? 10'h0 : _zz_a32_to_fp16_10[9 : 0]);
  assign when_Fp16Ops_l496 = ((a32[30 : 23] == 8'hff) && (a32[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496) begin
      _zz_a32_to_fp16 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497) begin
        _zz_a32_to_fp16 = {{_zz_a32_to_fp16_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498) begin
          _zz_a32_to_fp16 = {_zz_a32_to_fp16_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499) begin
            _zz_a32_to_fp16 = {{_zz_a32_to_fp16_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500) begin
              _zz_a32_to_fp16 = {{_zz_a32_to_fp16_1,5'h0},_zz_a32_to_fp16_11};
            end else begin
              if(when_Fp16Ops_l501) begin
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

  assign when_Fp16Ops_l497 = ((a32[30 : 23] == 8'hff) && (a32[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498 = (a32[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_2));
  assign when_Fp16Ops_l500 = ($signed(_zz_when_Fp16Ops_l499_2) == $signed(10'h0));
  assign when_Fp16Ops_l501 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_2));
  assign a32_to_fp16 = _zz_a32_to_fp16;
  assign _zz_when_Fp16Ops_l295_1 = a16[15];
  assign _zz_when_Fp16Ops_l230 = a16[14 : 10];
  assign _zz_when_Fp16Ops_l231 = a16[9 : 0];
  assign when_Fp16Ops_l230 = (_zz_when_Fp16Ops_l230 == 5'h0);
  assign when_Fp16Ops_l231 = (_zz_when_Fp16Ops_l231 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230) begin
      if(when_Fp16Ops_l231) begin
        _zz_when_Fp16Ops_l295 = {_zz_when_Fp16Ops_l295_1,31'h0};
      end else begin
        _zz_when_Fp16Ops_l295 = {{_zz_when_Fp16Ops_l295_1,_zz__zz_when_Fp16Ops_l295},{_zz__zz_when_Fp16Ops_l295_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243) begin
        _zz_when_Fp16Ops_l295 = {{{_zz_when_Fp16Ops_l295_1,8'hff},_zz_when_Fp16Ops_l231},13'h0};
      end else begin
        _zz_when_Fp16Ops_l295 = {{{_zz_when_Fp16Ops_l295_1,_zz__zz_when_Fp16Ops_l295_6},_zz_when_Fp16Ops_l231},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_26 = {6'd0, _zz_when_Fp16Ops_l231};
  assign _zz_when_Fp16Ops_l90_27 = _zz_when_Fp16Ops_l90_26[15 : 8];
  assign _zz_when_Fp16Ops_l90_28 = (_zz_when_Fp16Ops_l90_27 == 8'h0);
  assign _zz_when_Fp16Ops_l90_29 = (_zz_when_Fp16Ops_l90_28 ? _zz_when_Fp16Ops_l90_26[7 : 0] : _zz_when_Fp16Ops_l90_27);
  assign _zz_when_Fp16Ops_l90_30 = _zz_when_Fp16Ops_l90_29[7 : 4];
  assign _zz_when_Fp16Ops_l90_31 = (_zz_when_Fp16Ops_l90_30 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_32 = (_zz_when_Fp16Ops_l90_31 ? _zz_when_Fp16Ops_l90_29[3 : 0] : _zz_when_Fp16Ops_l90_30);
  assign when_Fp16Ops_l90_4 = _zz_when_Fp16Ops_l90_32[3];
  always @(*) begin
    if(when_Fp16Ops_l90_4) begin
      _zz_when_Fp16Ops_l295_2 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_4) begin
        _zz_when_Fp16Ops_l295_2 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_4) begin
          _zz_when_Fp16Ops_l295_2 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_4) begin
            _zz_when_Fp16Ops_l295_2 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l295_2 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_4 = _zz_when_Fp16Ops_l90_32[2];
  assign when_Fp16Ops_l94_4 = _zz_when_Fp16Ops_l90_32[1];
  assign when_Fp16Ops_l96_4 = _zz_when_Fp16Ops_l90_32[0];
  assign _zz_when_Fp16Ops_l295_3 = (_zz_when_Fp16Ops_l90_31 ? _zz__zz_when_Fp16Ops_l295_3 : _zz__zz_when_Fp16Ops_l295_3_2);
  assign _zz_when_Fp16Ops_l295_4 = (_zz__zz_when_Fp16Ops_l295_4 + 5'h01);
  assign when_Fp16Ops_l243 = (_zz_when_Fp16Ops_l230 == 5'h1f);
  assign _zz_when_Fp16Ops_l297_2 = b16[15];
  assign _zz_when_Fp16Ops_l230_1 = b16[14 : 10];
  assign _zz_when_Fp16Ops_l231_1 = b16[9 : 0];
  assign when_Fp16Ops_l230_1 = (_zz_when_Fp16Ops_l230_1 == 5'h0);
  assign when_Fp16Ops_l231_1 = (_zz_when_Fp16Ops_l231_1 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_1) begin
      if(when_Fp16Ops_l231_1) begin
        _zz_when_Fp16Ops_l297_1 = {_zz_when_Fp16Ops_l297_2,31'h0};
      end else begin
        _zz_when_Fp16Ops_l297_1 = {{_zz_when_Fp16Ops_l297_2,_zz__zz_when_Fp16Ops_l297_1},{_zz__zz_when_Fp16Ops_l297_1_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_1) begin
        _zz_when_Fp16Ops_l297_1 = {{{_zz_when_Fp16Ops_l297_2,8'hff},_zz_when_Fp16Ops_l231_1},13'h0};
      end else begin
        _zz_when_Fp16Ops_l297_1 = {{{_zz_when_Fp16Ops_l297_2,_zz__zz_when_Fp16Ops_l297_1_4},_zz_when_Fp16Ops_l231_1},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_33 = {6'd0, _zz_when_Fp16Ops_l231_1};
  assign _zz_when_Fp16Ops_l90_34 = _zz_when_Fp16Ops_l90_33[15 : 8];
  assign _zz_when_Fp16Ops_l90_35 = (_zz_when_Fp16Ops_l90_34 == 8'h0);
  assign _zz_when_Fp16Ops_l90_36 = (_zz_when_Fp16Ops_l90_35 ? _zz_when_Fp16Ops_l90_33[7 : 0] : _zz_when_Fp16Ops_l90_34);
  assign _zz_when_Fp16Ops_l90_37 = _zz_when_Fp16Ops_l90_36[7 : 4];
  assign _zz_when_Fp16Ops_l90_38 = (_zz_when_Fp16Ops_l90_37 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_39 = (_zz_when_Fp16Ops_l90_38 ? _zz_when_Fp16Ops_l90_36[3 : 0] : _zz_when_Fp16Ops_l90_37);
  assign when_Fp16Ops_l90_5 = _zz_when_Fp16Ops_l90_39[3];
  always @(*) begin
    if(when_Fp16Ops_l90_5) begin
      _zz_when_Fp16Ops_l297_3 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_5) begin
        _zz_when_Fp16Ops_l297_3 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_5) begin
          _zz_when_Fp16Ops_l297_3 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_5) begin
            _zz_when_Fp16Ops_l297_3 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l297_3 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_5 = _zz_when_Fp16Ops_l90_39[2];
  assign when_Fp16Ops_l94_5 = _zz_when_Fp16Ops_l90_39[1];
  assign when_Fp16Ops_l96_5 = _zz_when_Fp16Ops_l90_39[0];
  assign _zz_when_Fp16Ops_l297_4 = (_zz_when_Fp16Ops_l90_38 ? _zz__zz_when_Fp16Ops_l297_4 : _zz__zz_when_Fp16Ops_l297_4_2);
  assign _zz_when_Fp16Ops_l297_5 = (_zz__zz_when_Fp16Ops_l297_5 + 5'h01);
  assign when_Fp16Ops_l243_1 = (_zz_when_Fp16Ops_l230_1 == 5'h1f);
  assign _zz_when_Fp16Ops_l284_4 = _zz_when_Fp16Ops_l295[31];
  assign _zz_when_Fp16Ops_l284_5 = _zz_when_Fp16Ops_l297_1[31];
  assign _zz_when_Fp16Ops_l323_8 = _zz_when_Fp16Ops_l295[30 : 23];
  assign _zz_when_Fp16Ops_l323_9 = _zz_when_Fp16Ops_l297_1[30 : 23];
  assign when_Fp16Ops_l295_2 = (_zz_when_Fp16Ops_l295[30 : 0] == 31'h0);
  assign when_Fp16Ops_l297_2 = (_zz_when_Fp16Ops_l297_1[30 : 0] == 31'h0);
  assign when_Fp16Ops_l289_2 = ((_zz_when_Fp16Ops_l295[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l295[22 : 0] == 23'h0));
  assign when_Fp16Ops_l291_2 = ((_zz_when_Fp16Ops_l297_1[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l297_1[22 : 0] == 23'h0));
  assign when_Fp16Ops_l280_2 = (((_zz_when_Fp16Ops_l295[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l295[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l297_1[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l297_1[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l280_2) begin
      _zz_when_Fp16Ops_l496 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l283_2) begin
        if(when_Fp16Ops_l284_2) begin
          _zz_when_Fp16Ops_l496 = 32'h7fc00000;
        end else begin
          _zz_when_Fp16Ops_l496 = _zz_when_Fp16Ops_l295;
        end
      end else begin
        if(when_Fp16Ops_l289_2) begin
          _zz_when_Fp16Ops_l496 = _zz_when_Fp16Ops_l295;
        end else begin
          if(when_Fp16Ops_l291_2) begin
            _zz_when_Fp16Ops_l496 = _zz_when_Fp16Ops_l297_1;
          end else begin
            if(when_Fp16Ops_l293_2) begin
              _zz_when_Fp16Ops_l496 = 32'h0;
            end else begin
              if(when_Fp16Ops_l295_2) begin
                _zz_when_Fp16Ops_l496 = _zz_when_Fp16Ops_l297_1;
              end else begin
                if(when_Fp16Ops_l297_2) begin
                  _zz_when_Fp16Ops_l496 = _zz_when_Fp16Ops_l295;
                end else begin
                  if(when_Fp16Ops_l342_2) begin
                    _zz_when_Fp16Ops_l496 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l395_2) begin
                      _zz_when_Fp16Ops_l496 = {{_zz_when_Fp16Ops_l334_11,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l397_2) begin
                        _zz_when_Fp16Ops_l496 = {_zz_when_Fp16Ops_l334_11,31'h0};
                      end else begin
                        _zz_when_Fp16Ops_l496 = {{_zz_when_Fp16Ops_l334_11,_zz__zz_when_Fp16Ops_l496},_zz_when_Fp16Ops_l496_1};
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
  assign _zz_when_Fp16Ops_l334_8 = {1'b1,_zz_when_Fp16Ops_l295[22 : 0]};
  assign _zz_when_Fp16Ops_l334_9 = {1'b1,_zz_when_Fp16Ops_l297_1[22 : 0]};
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
  assign _zz_when_Fp16Ops_l90_40 = (_zz_when_Fp16Ops_l372_25 ? _zz_when_Fp16Ops_l372_23[15 : 0] : _zz_when_Fp16Ops_l372_24);
  assign _zz_when_Fp16Ops_l90_41 = _zz_when_Fp16Ops_l90_40[15 : 8];
  assign _zz_when_Fp16Ops_l90_42 = (_zz_when_Fp16Ops_l90_41 == 8'h0);
  assign _zz_when_Fp16Ops_l90_43 = (_zz_when_Fp16Ops_l90_42 ? _zz_when_Fp16Ops_l90_40[7 : 0] : _zz_when_Fp16Ops_l90_41);
  assign _zz_when_Fp16Ops_l90_44 = _zz_when_Fp16Ops_l90_43[7 : 4];
  assign _zz_when_Fp16Ops_l90_45 = (_zz_when_Fp16Ops_l90_44 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_46 = (_zz_when_Fp16Ops_l90_45 ? _zz_when_Fp16Ops_l90_43[3 : 0] : _zz_when_Fp16Ops_l90_44);
  assign when_Fp16Ops_l90_6 = _zz_when_Fp16Ops_l90_46[3];
  always @(*) begin
    if(when_Fp16Ops_l90_6) begin
      _zz_when_Fp16Ops_l372_26 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_6) begin
        _zz_when_Fp16Ops_l372_26 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_6) begin
          _zz_when_Fp16Ops_l372_26 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_6) begin
            _zz_when_Fp16Ops_l372_26 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_26 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_6 = _zz_when_Fp16Ops_l90_46[2];
  assign when_Fp16Ops_l94_6 = _zz_when_Fp16Ops_l90_46[1];
  assign when_Fp16Ops_l96_6 = _zz_when_Fp16Ops_l90_46[0];
  assign _zz_when_Fp16Ops_l372_27 = (_zz_when_Fp16Ops_l90_45 ? _zz__zz_when_Fp16Ops_l372_27 : _zz__zz_when_Fp16Ops_l372_27_2);
  assign _zz_when_Fp16Ops_l372_28 = (_zz_when_Fp16Ops_l90_42 ? _zz__zz_when_Fp16Ops_l372_28 : _zz__zz_when_Fp16Ops_l372_28_2);
  assign _zz_when_Fp16Ops_l90_47 = _zz_when_Fp16Ops_l372_22[15 : 0];
  assign _zz_when_Fp16Ops_l90_48 = _zz_when_Fp16Ops_l90_47[15 : 8];
  assign _zz_when_Fp16Ops_l372_29 = (_zz_when_Fp16Ops_l90_48 == 8'h0);
  assign _zz_when_Fp16Ops_l90_49 = (_zz_when_Fp16Ops_l372_29 ? _zz_when_Fp16Ops_l90_47[7 : 0] : _zz_when_Fp16Ops_l90_48);
  assign _zz_when_Fp16Ops_l90_50 = _zz_when_Fp16Ops_l90_49[7 : 4];
  assign _zz_when_Fp16Ops_l90_51 = (_zz_when_Fp16Ops_l90_50 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_52 = (_zz_when_Fp16Ops_l90_51 ? _zz_when_Fp16Ops_l90_49[3 : 0] : _zz_when_Fp16Ops_l90_50);
  assign when_Fp16Ops_l90_7 = _zz_when_Fp16Ops_l90_52[3];
  always @(*) begin
    if(when_Fp16Ops_l90_7) begin
      _zz_when_Fp16Ops_l372_30 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_7) begin
        _zz_when_Fp16Ops_l372_30 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_7) begin
          _zz_when_Fp16Ops_l372_30 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_7) begin
            _zz_when_Fp16Ops_l372_30 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_30 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_7 = _zz_when_Fp16Ops_l90_52[2];
  assign when_Fp16Ops_l94_7 = _zz_when_Fp16Ops_l90_52[1];
  assign when_Fp16Ops_l96_7 = _zz_when_Fp16Ops_l90_52[0];
  assign _zz_when_Fp16Ops_l372_31 = (_zz_when_Fp16Ops_l90_51 ? _zz__zz_when_Fp16Ops_l372_31 : _zz__zz_when_Fp16Ops_l372_31_2);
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
      _zz_when_Fp16Ops_l496_1 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l496_1 = _zz_when_Fp16Ops_l389_5[22 : 0];
    end
  end

  assign when_Fp16Ops_l395_2 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l395_2));
  assign when_Fp16Ops_l397_2 = ($signed(_zz_when_Fp16Ops_l395_2) <= $signed(10'h0));
  assign when_Fp16Ops_l283_2 = (when_Fp16Ops_l289_2 && when_Fp16Ops_l291_2);
  assign when_Fp16Ops_l293_2 = (when_Fp16Ops_l295_2 && when_Fp16Ops_l297_2);
  assign _zz_sum16_1 = _zz_when_Fp16Ops_l496[31];
  assign _zz_sum16_2 = {1'b1,_zz_when_Fp16Ops_l496[22 : 0]};
  assign _zz_when_Fp16Ops_l473_1 = ($signed(_zz__zz_when_Fp16Ops_l473_1_1) - $signed(10'h070));
  assign when_Fp16Ops_l473_1 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_1));
  assign when_Fp16Ops_l461_1 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_1)) && ($signed(_zz_when_Fp16Ops_l473_1) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_1 = (($signed(_zz_when_Fp16Ops_l473_1) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_1)));
  assign _zz_sum16_3 = {8'h0,_zz_sum16_2};
  assign _zz_sum16_4 = (_zz__zz_sum16_4 - 5'h02);
  assign _zz_sum16_5 = (_zz_sum16_3 >>> _zz_sum16_4);
  always @(*) begin
    if(when_Fp16Ops_l461_1) begin
      _zz_sum16_6 = _zz_sum16_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_1) begin
        _zz_sum16_6 = _zz_sum16_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_1) begin
          _zz_sum16_6 = 10'h0;
        end else begin
          _zz_sum16_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_1) begin
      _zz_sum16_7 = _zz_sum16_2[12];
    end else begin
      if(when_Fp16Ops_l467_1) begin
        _zz_sum16_7 = _zz_sum16_5[1];
      end else begin
        if(when_Fp16Ops_l473_1) begin
          _zz_sum16_7 = 1'b0;
        end else begin
          _zz_sum16_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_1) begin
      _zz_sum16_8 = _zz_sum16_2[11];
    end else begin
      if(when_Fp16Ops_l467_1) begin
        _zz_sum16_8 = _zz_sum16_5[0];
      end else begin
        if(when_Fp16Ops_l473_1) begin
          _zz_sum16_8 = 1'b0;
        end else begin
          _zz_sum16_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_1) begin
      _zz_sum16_9 = (|_zz_sum16_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_1) begin
        _zz_sum16_9 = (|(_zz_sum16_3 & _zz__zz_sum16_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_1) begin
          _zz_sum16_9 = 1'b0;
        end else begin
          _zz_sum16_9 = (|_zz_sum16_2);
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

  assign _zz_sum16_10 = (_zz__zz_sum16_10 + _zz__zz_sum16_10_1);
  assign _zz_when_Fp16Ops_l499_4 = _zz_sum16_10[10];
  assign _zz_when_Fp16Ops_l499_5 = ($signed(_zz_when_Fp16Ops_l499_3) + $signed(_zz__zz_when_Fp16Ops_l499_5));
  assign _zz_sum16_11 = (_zz_when_Fp16Ops_l499_4 ? 10'h0 : _zz_sum16_10[9 : 0]);
  assign when_Fp16Ops_l496_1 = ((_zz_when_Fp16Ops_l496[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_1) begin
      _zz_sum16 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_1) begin
        _zz_sum16 = {{_zz_sum16_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_1) begin
          _zz_sum16 = {_zz_sum16_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499_1) begin
            _zz_sum16 = {{_zz_sum16_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_1) begin
              _zz_sum16 = {{_zz_sum16_1,5'h0},_zz_sum16_11};
            end else begin
              if(when_Fp16Ops_l501_1) begin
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

  assign when_Fp16Ops_l497_1 = ((_zz_when_Fp16Ops_l496[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_1 = (_zz_when_Fp16Ops_l496[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_1 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_5));
  assign when_Fp16Ops_l500_1 = ($signed(_zz_when_Fp16Ops_l499_5) == $signed(10'h0));
  assign when_Fp16Ops_l501_1 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_5));
  assign sum16 = _zz_sum16;
  assign _zz_when_Fp16Ops_l546_1 = a16[15];
  assign _zz_when_Fp16Ops_l230_2 = a16[14 : 10];
  assign _zz_when_Fp16Ops_l231_2 = a16[9 : 0];
  assign when_Fp16Ops_l230_2 = (_zz_when_Fp16Ops_l230_2 == 5'h0);
  assign when_Fp16Ops_l231_2 = (_zz_when_Fp16Ops_l231_2 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_2) begin
      if(when_Fp16Ops_l231_2) begin
        _zz_when_Fp16Ops_l546 = {_zz_when_Fp16Ops_l546_1,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546 = {{_zz_when_Fp16Ops_l546_1,_zz__zz_when_Fp16Ops_l546},{_zz__zz_when_Fp16Ops_l546_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_2) begin
        _zz_when_Fp16Ops_l546 = {{{_zz_when_Fp16Ops_l546_1,8'hff},_zz_when_Fp16Ops_l231_2},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546 = {{{_zz_when_Fp16Ops_l546_1,_zz__zz_when_Fp16Ops_l546_6},_zz_when_Fp16Ops_l231_2},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_53 = {6'd0, _zz_when_Fp16Ops_l231_2};
  assign _zz_when_Fp16Ops_l90_54 = _zz_when_Fp16Ops_l90_53[15 : 8];
  assign _zz_when_Fp16Ops_l90_55 = (_zz_when_Fp16Ops_l90_54 == 8'h0);
  assign _zz_when_Fp16Ops_l90_56 = (_zz_when_Fp16Ops_l90_55 ? _zz_when_Fp16Ops_l90_53[7 : 0] : _zz_when_Fp16Ops_l90_54);
  assign _zz_when_Fp16Ops_l90_57 = _zz_when_Fp16Ops_l90_56[7 : 4];
  assign _zz_when_Fp16Ops_l90_58 = (_zz_when_Fp16Ops_l90_57 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_59 = (_zz_when_Fp16Ops_l90_58 ? _zz_when_Fp16Ops_l90_56[3 : 0] : _zz_when_Fp16Ops_l90_57);
  assign when_Fp16Ops_l90_8 = _zz_when_Fp16Ops_l90_59[3];
  always @(*) begin
    if(when_Fp16Ops_l90_8) begin
      _zz_when_Fp16Ops_l546_2 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_8) begin
        _zz_when_Fp16Ops_l546_2 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_8) begin
          _zz_when_Fp16Ops_l546_2 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_8) begin
            _zz_when_Fp16Ops_l546_2 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_2 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_8 = _zz_when_Fp16Ops_l90_59[2];
  assign when_Fp16Ops_l94_8 = _zz_when_Fp16Ops_l90_59[1];
  assign when_Fp16Ops_l96_8 = _zz_when_Fp16Ops_l90_59[0];
  assign _zz_when_Fp16Ops_l546_3 = (_zz_when_Fp16Ops_l90_58 ? _zz__zz_when_Fp16Ops_l546_3 : _zz__zz_when_Fp16Ops_l546_3_2);
  assign _zz_when_Fp16Ops_l546_4 = (_zz__zz_when_Fp16Ops_l546_4 + 5'h01);
  assign when_Fp16Ops_l243_2 = (_zz_when_Fp16Ops_l230_2 == 5'h1f);
  assign _zz_when_Fp16Ops_l546_6 = b16[15];
  assign _zz_when_Fp16Ops_l230_3 = b16[14 : 10];
  assign _zz_when_Fp16Ops_l231_3 = b16[9 : 0];
  assign when_Fp16Ops_l230_3 = (_zz_when_Fp16Ops_l230_3 == 5'h0);
  assign when_Fp16Ops_l231_3 = (_zz_when_Fp16Ops_l231_3 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_3) begin
      if(when_Fp16Ops_l231_3) begin
        _zz_when_Fp16Ops_l546_5 = {_zz_when_Fp16Ops_l546_6,31'h0};
      end else begin
        _zz_when_Fp16Ops_l546_5 = {{_zz_when_Fp16Ops_l546_6,_zz__zz_when_Fp16Ops_l546_5_1},{_zz__zz_when_Fp16Ops_l546_5_3[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_3) begin
        _zz_when_Fp16Ops_l546_5 = {{{_zz_when_Fp16Ops_l546_6,8'hff},_zz_when_Fp16Ops_l231_3},13'h0};
      end else begin
        _zz_when_Fp16Ops_l546_5 = {{{_zz_when_Fp16Ops_l546_6,_zz__zz_when_Fp16Ops_l546_5_5},_zz_when_Fp16Ops_l231_3},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_60 = {6'd0, _zz_when_Fp16Ops_l231_3};
  assign _zz_when_Fp16Ops_l90_61 = _zz_when_Fp16Ops_l90_60[15 : 8];
  assign _zz_when_Fp16Ops_l90_62 = (_zz_when_Fp16Ops_l90_61 == 8'h0);
  assign _zz_when_Fp16Ops_l90_63 = (_zz_when_Fp16Ops_l90_62 ? _zz_when_Fp16Ops_l90_60[7 : 0] : _zz_when_Fp16Ops_l90_61);
  assign _zz_when_Fp16Ops_l90_64 = _zz_when_Fp16Ops_l90_63[7 : 4];
  assign _zz_when_Fp16Ops_l90_65 = (_zz_when_Fp16Ops_l90_64 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_66 = (_zz_when_Fp16Ops_l90_65 ? _zz_when_Fp16Ops_l90_63[3 : 0] : _zz_when_Fp16Ops_l90_64);
  assign when_Fp16Ops_l90_9 = _zz_when_Fp16Ops_l90_66[3];
  always @(*) begin
    if(when_Fp16Ops_l90_9) begin
      _zz_when_Fp16Ops_l546_7 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_9) begin
        _zz_when_Fp16Ops_l546_7 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_9) begin
          _zz_when_Fp16Ops_l546_7 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_9) begin
            _zz_when_Fp16Ops_l546_7 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l546_7 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_9 = _zz_when_Fp16Ops_l90_66[2];
  assign when_Fp16Ops_l94_9 = _zz_when_Fp16Ops_l90_66[1];
  assign when_Fp16Ops_l96_9 = _zz_when_Fp16Ops_l90_66[0];
  assign _zz_when_Fp16Ops_l546_8 = (_zz_when_Fp16Ops_l90_65 ? _zz__zz_when_Fp16Ops_l546_8 : _zz__zz_when_Fp16Ops_l546_8_2);
  assign _zz_when_Fp16Ops_l546_9 = (_zz__zz_when_Fp16Ops_l546_9 + 5'h01);
  assign when_Fp16Ops_l243_3 = (_zz_when_Fp16Ops_l230_3 == 5'h1f);
  assign _zz_when_Fp16Ops_l496_3 = (_zz_when_Fp16Ops_l546[31] ^ _zz_when_Fp16Ops_l546_5[31]);
  assign when_Fp16Ops_l546_1 = (((_zz_when_Fp16Ops_l546[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l546_5[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_5[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l546_1) begin
      _zz_when_Fp16Ops_l496_2 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l548_1) begin
        _zz_when_Fp16Ops_l496_2 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l550_1) begin
          _zz_when_Fp16Ops_l496_2 = {{_zz_when_Fp16Ops_l496_3,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l552_1) begin
            _zz_when_Fp16Ops_l496_2 = {_zz_when_Fp16Ops_l496_3,31'h0};
          end else begin
            if(when_Fp16Ops_l584_1) begin
              _zz_when_Fp16Ops_l496_2 = {{_zz_when_Fp16Ops_l496_3,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l586_1) begin
                _zz_when_Fp16Ops_l496_2 = {_zz_when_Fp16Ops_l496_3,31'h0};
              end else begin
                _zz_when_Fp16Ops_l496_2 = {{_zz_when_Fp16Ops_l496_3,_zz__zz_when_Fp16Ops_l496_2},_zz_when_Fp16Ops_l496_4};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l568_1 = ({1'b1,_zz_when_Fp16Ops_l546[22 : 0]} * {1'b1,_zz_when_Fp16Ops_l546_5[22 : 0]});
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
      _zz_when_Fp16Ops_l496_4 = 23'h0;
    end else begin
      _zz_when_Fp16Ops_l496_4 = _zz_when_Fp16Ops_l581_5[22 : 0];
    end
  end

  assign when_Fp16Ops_l584_1 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l584_1));
  assign when_Fp16Ops_l586_1 = ($signed(_zz_when_Fp16Ops_l584_1) <= $signed(10'h0));
  assign when_Fp16Ops_l548_1 = ((((_zz_when_Fp16Ops_l546[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546[22 : 0] == 23'h0)) && (_zz_when_Fp16Ops_l546_5[30 : 0] == 31'h0)) || ((_zz_when_Fp16Ops_l546[30 : 0] == 31'h0) && ((_zz_when_Fp16Ops_l546_5[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_5[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l550_1 = (((_zz_when_Fp16Ops_l546[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546[22 : 0] == 23'h0)) || ((_zz_when_Fp16Ops_l546_5[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l546_5[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l552_1 = ((_zz_when_Fp16Ops_l546[30 : 0] == 31'h0) || (_zz_when_Fp16Ops_l546_5[30 : 0] == 31'h0));
  assign _zz_prod16_1 = _zz_when_Fp16Ops_l496_2[31];
  assign _zz_prod16_2 = {1'b1,_zz_when_Fp16Ops_l496_2[22 : 0]};
  assign _zz_when_Fp16Ops_l473_2 = ($signed(_zz__zz_when_Fp16Ops_l473_2_1) - $signed(10'h070));
  assign when_Fp16Ops_l473_2 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_2));
  assign when_Fp16Ops_l461_2 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_2)) && ($signed(_zz_when_Fp16Ops_l473_2) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_2 = (($signed(_zz_when_Fp16Ops_l473_2) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_2)));
  assign _zz_prod16_3 = {8'h0,_zz_prod16_2};
  assign _zz_prod16_4 = (_zz__zz_prod16_4 - 5'h02);
  assign _zz_prod16_5 = (_zz_prod16_3 >>> _zz_prod16_4);
  always @(*) begin
    if(when_Fp16Ops_l461_2) begin
      _zz_prod16_6 = _zz_prod16_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_2) begin
        _zz_prod16_6 = _zz_prod16_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_2) begin
          _zz_prod16_6 = 10'h0;
        end else begin
          _zz_prod16_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_2) begin
      _zz_prod16_7 = _zz_prod16_2[12];
    end else begin
      if(when_Fp16Ops_l467_2) begin
        _zz_prod16_7 = _zz_prod16_5[1];
      end else begin
        if(when_Fp16Ops_l473_2) begin
          _zz_prod16_7 = 1'b0;
        end else begin
          _zz_prod16_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_2) begin
      _zz_prod16_8 = _zz_prod16_2[11];
    end else begin
      if(when_Fp16Ops_l467_2) begin
        _zz_prod16_8 = _zz_prod16_5[0];
      end else begin
        if(when_Fp16Ops_l473_2) begin
          _zz_prod16_8 = 1'b0;
        end else begin
          _zz_prod16_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_2) begin
      _zz_prod16_9 = (|_zz_prod16_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_2) begin
        _zz_prod16_9 = (|(_zz_prod16_3 & _zz__zz_prod16_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_2) begin
          _zz_prod16_9 = 1'b0;
        end else begin
          _zz_prod16_9 = (|_zz_prod16_2);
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

  assign _zz_prod16_10 = (_zz__zz_prod16_10 + _zz__zz_prod16_10_1);
  assign _zz_when_Fp16Ops_l499_7 = _zz_prod16_10[10];
  assign _zz_when_Fp16Ops_l499_8 = ($signed(_zz_when_Fp16Ops_l499_6) + $signed(_zz__zz_when_Fp16Ops_l499_8));
  assign _zz_prod16_11 = (_zz_when_Fp16Ops_l499_7 ? 10'h0 : _zz_prod16_10[9 : 0]);
  assign when_Fp16Ops_l496_2 = ((_zz_when_Fp16Ops_l496_2[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_2[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_2) begin
      _zz_prod16 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_2) begin
        _zz_prod16 = {{_zz_prod16_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_2) begin
          _zz_prod16 = {_zz_prod16_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499_2) begin
            _zz_prod16 = {{_zz_prod16_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_2) begin
              _zz_prod16 = {{_zz_prod16_1,5'h0},_zz_prod16_11};
            end else begin
              if(when_Fp16Ops_l501_2) begin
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

  assign when_Fp16Ops_l497_2 = ((_zz_when_Fp16Ops_l496_2[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l496_2[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_2 = (_zz_when_Fp16Ops_l496_2[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_2 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_8));
  assign when_Fp16Ops_l500_2 = ($signed(_zz_when_Fp16Ops_l499_8) == $signed(10'h0));
  assign when_Fp16Ops_l501_2 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_8));
  assign prod16 = _zz_prod16;
  assign _zz_when_Fp16Ops_l525 = a32[31];
  assign _zz_when_Fp16Ops_l525_1 = b32[31];
  assign _zz_a32_gt_b32 = a32[30 : 0];
  assign _zz_a32_gt_b32_1 = b32[30 : 0];
  assign _zz_when_Fp16Ops_l523 = (a32[30 : 0] == 31'h0);
  assign _zz_when_Fp16Ops_l523_1 = (b32[30 : 0] == 31'h0);
  assign when_Fp16Ops_l521 = (((a32[30 : 23] == 8'hff) && (a32[22 : 0] != 23'h0)) || ((b32[30 : 23] == 8'hff) && (b32[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l521) begin
      _zz_a32_gt_b32_2 = 1'b0;
    end else begin
      if(when_Fp16Ops_l523) begin
        _zz_a32_gt_b32_2 = 1'b0;
      end else begin
        if(when_Fp16Ops_l525) begin
          _zz_a32_gt_b32_2 = (! (_zz_when_Fp16Ops_l523 && _zz_when_Fp16Ops_l523_1));
        end else begin
          if(when_Fp16Ops_l528) begin
            _zz_a32_gt_b32_2 = 1'b0;
          end else begin
            if(when_Fp16Ops_l530) begin
              _zz_a32_gt_b32_2 = (_zz_a32_gt_b32_1 < _zz_a32_gt_b32);
            end else begin
              _zz_a32_gt_b32_2 = (_zz_a32_gt_b32 < _zz_a32_gt_b32_1);
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l523 = (_zz_when_Fp16Ops_l523 && _zz_when_Fp16Ops_l523_1);
  assign when_Fp16Ops_l525 = ((! _zz_when_Fp16Ops_l525) && _zz_when_Fp16Ops_l525_1);
  assign when_Fp16Ops_l528 = (_zz_when_Fp16Ops_l525 && (! _zz_when_Fp16Ops_l525_1));
  assign when_Fp16Ops_l530 = (! _zz_when_Fp16Ops_l525);
  assign a32_gt_b32 = _zz_a32_gt_b32_2;

endmodule
