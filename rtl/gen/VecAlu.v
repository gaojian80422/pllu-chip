// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : VecAlu
// Git hash  : 40ff922d14b2a5d20492fdd6b224e4d85659e9f0

`timescale 1ns/1ps

module VecAlu (
  input  wire          io_start,
  input  wire [3:0]    io_opcode,
  input  wire [7:0]    io_lane_mask,
  input  wire [127:0]  io_a_data,
  input  wire [127:0]  io_b_data,
  output wire          io_done,
  output wire [127:0]  io_result
);

  reg        [15:0]   _zz_gather_result_0;
  reg        [15:0]   _zz_gather_result_1;
  reg        [15:0]   _zz_gather_result_2;
  reg        [15:0]   _zz_gather_result_3;
  reg        [15:0]   _zz_gather_result_4;
  reg        [15:0]   _zz_gather_result_5;
  reg        [15:0]   _zz_gather_result_6;
  reg        [15:0]   _zz_gather_result_7;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_2_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l113_2_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_7;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_10;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_11;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_13;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_14;
  wire       [4:0]    _zz__zz_scale_result_0;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_5;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_5_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l113_5_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_1_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_1_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_1_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_1_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_1_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_1_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_1_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_1_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_1_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_1_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_1_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_1_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_1_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_1_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_1_15;
  wire       [4:0]    _zz__zz_scale_result_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_8;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_8_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l113_8_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_2_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_2_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_2_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_2_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_2_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_2_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_2_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_2_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_2_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_2_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_2_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_2_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_2_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_2_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_2_15;
  wire       [4:0]    _zz__zz_scale_result_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_11;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_11_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l113_11_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_3_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_3_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_3_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_3_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_3_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_3_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_3_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_3_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_3_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_3_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_3_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_3_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_3_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_3_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_3_15;
  wire       [4:0]    _zz__zz_scale_result_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_14;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_14_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l113_14_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_4_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_4_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_4_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_4_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_4_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_4_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_4_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_4_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_4_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_4_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_4_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_4_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_4_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_4_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_4_15;
  wire       [4:0]    _zz__zz_scale_result_4;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_17;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_17_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l113_17_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_5_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_5_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_5_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_5_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_5_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_5_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_5_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_5_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_5_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_5_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_5_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_5_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_5_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_5_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_5_15;
  wire       [4:0]    _zz__zz_scale_result_5;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_20;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_20_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l113_20_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_6_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_6_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_6_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_6_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_6_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_6_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_6_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_6_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_6_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_6_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_6_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_6_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_6_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_6_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_6_15;
  wire       [4:0]    _zz__zz_scale_result_6;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_23;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_23_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l113_23_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_7_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_7_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_7_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_7_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_7_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_7_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_7_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_7_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_7_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_7_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_7_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_7_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_7_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_7_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_7_15;
  wire       [4:0]    _zz__zz_scale_result_7;
  wire       [3:0]    _zz_switch_VecAlu_l178;
  wire       [3:0]    _zz_switch_VecAlu_l178_1;
  wire       [3:0]    _zz_switch_VecAlu_l178_2;
  wire       [3:0]    _zz_switch_VecAlu_l178_3;
  wire       [3:0]    _zz_switch_VecAlu_l178_4;
  wire       [3:0]    _zz_switch_VecAlu_l178_5;
  wire       [3:0]    _zz_switch_VecAlu_l178_6;
  wire       [3:0]    _zz_switch_VecAlu_l178_7;
  wire       [15:0]   _zz__zz_cast_f16_i4_result_0_4;
  wire       [15:0]   _zz__zz_cast_f16_i4_result_0_4_1;
  wire       [15:0]   _zz__zz_cast_f16_i4_result_0_4_2;
  wire       [15:0]   _zz__zz_cast_f16_i4_result_1_4;
  wire       [15:0]   _zz__zz_cast_f16_i4_result_1_4_1;
  wire       [15:0]   _zz__zz_cast_f16_i4_result_1_4_2;
  wire       [15:0]   _zz__zz_cast_f16_i4_result_2_4;
  wire       [15:0]   _zz__zz_cast_f16_i4_result_2_4_1;
  wire       [15:0]   _zz__zz_cast_f16_i4_result_2_4_2;
  wire       [15:0]   _zz__zz_cast_f16_i4_result_3_4;
  wire       [15:0]   _zz__zz_cast_f16_i4_result_3_4_1;
  wire       [15:0]   _zz__zz_cast_f16_i4_result_3_4_2;
  wire       [15:0]   _zz__zz_cast_f16_i4_result_4_4;
  wire       [15:0]   _zz__zz_cast_f16_i4_result_4_4_1;
  wire       [15:0]   _zz__zz_cast_f16_i4_result_4_4_2;
  wire       [15:0]   _zz__zz_cast_f16_i4_result_5_4;
  wire       [15:0]   _zz__zz_cast_f16_i4_result_5_4_1;
  wire       [15:0]   _zz__zz_cast_f16_i4_result_5_4_2;
  wire       [15:0]   _zz__zz_cast_f16_i4_result_6_4;
  wire       [15:0]   _zz__zz_cast_f16_i4_result_6_4_1;
  wire       [15:0]   _zz__zz_cast_f16_i4_result_6_4_2;
  wire       [15:0]   _zz__zz_cast_f16_i4_result_7_4;
  wire       [15:0]   _zz__zz_cast_f16_i4_result_7_4_1;
  wire       [15:0]   _zz__zz_cast_f16_i4_result_7_4_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_2_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_2_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_2_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_1_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_1_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_1_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l294_8;
  wire       [4:0]    _zz__zz_add_result_0;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_5;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_5_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_5_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_5_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_3_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_3_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_3_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_1_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_1_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_1_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_1_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_1_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_1_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_1_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_1_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l294_1_9;
  wire       [4:0]    _zz__zz_sub_result_0;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_26;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_26_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l113_26_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_8_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_8_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_8_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_8_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_8_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_8_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_8_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_8_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_8_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_8_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_8_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_8_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_8_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_8_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_8_15;
  wire       [4:0]    _zz__zz_mul_result_0;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_8;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_8_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_8_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_8_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_5_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_5_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_5_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_2_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_2_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_2_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_2_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_2_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_2_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_2_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_2_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l294_2_9;
  wire       [4:0]    _zz__zz_add_result_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_11;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_11_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_11_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_11_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_7_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_7_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_7_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_3_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_3_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_3_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_3_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_3_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_3_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_3_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_3_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l294_3_9;
  wire       [4:0]    _zz__zz_sub_result_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_29;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_29_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l113_29_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_9_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_9_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_9_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_9_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_9_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_9_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_9_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_9_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_9_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_9_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_9_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_9_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_9_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_9_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_9_15;
  wire       [4:0]    _zz__zz_mul_result_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_14;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_14_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_14_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_14_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_9_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_9_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_9_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_4_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_4_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_4_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_4_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_4_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_4_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_4_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_4_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l294_4_9;
  wire       [4:0]    _zz__zz_add_result_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_17;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_17_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_17_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_17_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_11;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_11_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_11_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_11_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_5_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_5_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_5_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_5_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_5_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_5_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_5_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_5_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l294_5_9;
  wire       [4:0]    _zz__zz_sub_result_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_32;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_32_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l113_32_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_10_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_10_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_10_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_10_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_10_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_10_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_10_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_10_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_10_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_10_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_10_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_10_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_10_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_10_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_10_15;
  wire       [4:0]    _zz__zz_mul_result_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_20;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_20_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_20_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_20_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_13_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_13_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_13_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_6_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_6_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_6_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_6_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_6_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_6_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_6_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_6_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l294_6_9;
  wire       [4:0]    _zz__zz_add_result_3;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_23;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_23_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_23_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_23_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_15;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_15_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_15_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_15_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_7_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_7_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_7_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_7_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_7_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_7_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_7_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_7_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l294_7_9;
  wire       [4:0]    _zz__zz_sub_result_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_35;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_35_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l113_35_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_11_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_11_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_11_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_11_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_11_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_11_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_11_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_11_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_11_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_11_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_11_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_11_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_11_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_11_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_11_15;
  wire       [4:0]    _zz__zz_mul_result_3;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_26;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_26_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_26_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_26_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_17;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_17_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_17_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_17_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_8_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_8_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_8_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_8_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_8_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_8_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_8_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_8_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l294_8_9;
  wire       [4:0]    _zz__zz_add_result_4;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_29;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_29_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_29_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_29_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_19;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_19_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_19_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_19_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_9_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_9_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_9_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_9_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_9_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_9_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_9_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l294_9_8;
  wire       [4:0]    _zz__zz_sub_result_4;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_38;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_38_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l113_38_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_12_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_12_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_12_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_12_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_12_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_12_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_12_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_12_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_12_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_12_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_12_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_12_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_12_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_12_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_12_15;
  wire       [4:0]    _zz__zz_mul_result_4;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_32;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_32_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_32_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_32_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_21;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_21_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_21_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_21_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_10_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_10_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_10_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_10_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_10_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_10_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_10_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l294_10_8;
  wire       [4:0]    _zz__zz_add_result_5;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_35;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_35_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_35_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_35_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_23;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_23_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_23_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_23_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_11;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_11_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_11_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_11_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_11_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_11_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_11_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_11_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l294_11_8;
  wire       [4:0]    _zz__zz_sub_result_5;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_41;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_41_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l113_41_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_13_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_13_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_13_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_13_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_13_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_13_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_13_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_13_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_13_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_13_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_13_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_13_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_13_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_13_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_13_15;
  wire       [4:0]    _zz__zz_mul_result_5;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_38;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_38_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_38_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_38_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_25;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_25_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_25_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_25_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_12_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_12_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_12_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_12_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_12_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_12_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_12_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l294_12_8;
  wire       [4:0]    _zz__zz_add_result_6;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_41;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_41_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_41_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_41_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_27;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_27_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_27_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_27_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_13_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_13_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_13_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_13_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_13_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_13_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_13_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l294_13_8;
  wire       [4:0]    _zz__zz_sub_result_6;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_44;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_44_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l113_44_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_14_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_14_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_14_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_14_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_14_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_14_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_14_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_14_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_14_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_14_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_14_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_14_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_14_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_14_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_14_15;
  wire       [4:0]    _zz__zz_mul_result_6;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_44;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_44_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_44_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_44_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_29;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_29_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_29_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_29_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_14;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_14_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_14_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_14_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_14_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_14_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_14_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_14_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l294_14_8;
  wire       [4:0]    _zz__zz_add_result_7;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_47;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_47_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_47_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_47_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_31;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_31_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_31_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_31_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_15_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_15_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_15_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_15_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_15_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_15_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_15_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l294_15_8;
  wire       [4:0]    _zz__zz_sub_result_7;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_47;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_47_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l113_47_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_15_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_15_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_15_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_15_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_15_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_15_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_15_7;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l120_15_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_15_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_15_10;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_15_11;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_15_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l120_15_13;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l120_15_14;
  wire       [4:0]    _zz__zz_mul_result_7;
  wire       [14:0]   _zz_max_result_0_4;
  wire       [14:0]   _zz_max_result_0_5;
  wire       [14:0]   _zz_max_result_0_6;
  wire       [14:0]   _zz_max_result_0_7;
  wire       [14:0]   _zz_min_result_0_4;
  wire       [14:0]   _zz_min_result_0_5;
  wire       [14:0]   _zz_min_result_0_6;
  wire       [14:0]   _zz_min_result_0_7;
  wire       [14:0]   _zz_max_result_1_4;
  wire       [14:0]   _zz_max_result_1_5;
  wire       [14:0]   _zz_max_result_1_6;
  wire       [14:0]   _zz_max_result_1_7;
  wire       [14:0]   _zz_min_result_1_4;
  wire       [14:0]   _zz_min_result_1_5;
  wire       [14:0]   _zz_min_result_1_6;
  wire       [14:0]   _zz_min_result_1_7;
  wire       [14:0]   _zz_max_result_2_4;
  wire       [14:0]   _zz_max_result_2_5;
  wire       [14:0]   _zz_max_result_2_6;
  wire       [14:0]   _zz_max_result_2_7;
  wire       [14:0]   _zz_min_result_2_4;
  wire       [14:0]   _zz_min_result_2_5;
  wire       [14:0]   _zz_min_result_2_6;
  wire       [14:0]   _zz_min_result_2_7;
  wire       [14:0]   _zz_max_result_3_4;
  wire       [14:0]   _zz_max_result_3_5;
  wire       [14:0]   _zz_max_result_3_6;
  wire       [14:0]   _zz_max_result_3_7;
  wire       [14:0]   _zz_min_result_3_4;
  wire       [14:0]   _zz_min_result_3_5;
  wire       [14:0]   _zz_min_result_3_6;
  wire       [14:0]   _zz_min_result_3_7;
  wire       [14:0]   _zz_max_result_4_4;
  wire       [14:0]   _zz_max_result_4_5;
  wire       [14:0]   _zz_max_result_4_6;
  wire       [14:0]   _zz_max_result_4_7;
  wire       [14:0]   _zz_min_result_4_4;
  wire       [14:0]   _zz_min_result_4_5;
  wire       [14:0]   _zz_min_result_4_6;
  wire       [14:0]   _zz_min_result_4_7;
  wire       [14:0]   _zz_max_result_5_4;
  wire       [14:0]   _zz_max_result_5_5;
  wire       [14:0]   _zz_max_result_5_6;
  wire       [14:0]   _zz_max_result_5_7;
  wire       [14:0]   _zz_min_result_5_4;
  wire       [14:0]   _zz_min_result_5_5;
  wire       [14:0]   _zz_min_result_5_6;
  wire       [14:0]   _zz_min_result_5_7;
  wire       [14:0]   _zz_max_result_6_4;
  wire       [14:0]   _zz_max_result_6_5;
  wire       [14:0]   _zz_max_result_6_6;
  wire       [14:0]   _zz_max_result_6_7;
  wire       [14:0]   _zz_min_result_6_4;
  wire       [14:0]   _zz_min_result_6_5;
  wire       [14:0]   _zz_min_result_6_6;
  wire       [14:0]   _zz_min_result_6_7;
  wire       [14:0]   _zz_max_result_7_4;
  wire       [14:0]   _zz_max_result_7_5;
  wire       [14:0]   _zz_max_result_7_6;
  wire       [14:0]   _zz_max_result_7_7;
  wire       [14:0]   _zz_min_result_7_4;
  wire       [14:0]   _zz_min_result_7_5;
  wire       [14:0]   _zz_min_result_7_6;
  wire       [14:0]   _zz_min_result_7_7;
  wire       [15:0]   a_lanes_0;
  wire       [15:0]   a_lanes_1;
  wire       [15:0]   a_lanes_2;
  wire       [15:0]   a_lanes_3;
  wire       [15:0]   a_lanes_4;
  wire       [15:0]   a_lanes_5;
  wire       [15:0]   a_lanes_6;
  wire       [15:0]   a_lanes_7;
  wire       [15:0]   b_lanes_0;
  wire       [15:0]   b_lanes_1;
  wire       [15:0]   b_lanes_2;
  wire       [15:0]   b_lanes_3;
  wire       [15:0]   b_lanes_4;
  wire       [15:0]   b_lanes_5;
  wire       [15:0]   b_lanes_6;
  wire       [15:0]   b_lanes_7;
  reg        [15:0]   res_lanes_0;
  reg        [15:0]   res_lanes_1;
  reg        [15:0]   res_lanes_2;
  reg        [15:0]   res_lanes_3;
  reg        [15:0]   res_lanes_4;
  reg        [15:0]   res_lanes_5;
  reg        [15:0]   res_lanes_6;
  reg        [15:0]   res_lanes_7;
  wire       [3:0]    OP_ADD;
  wire       [3:0]    OP_SUB;
  wire       [3:0]    OP_MUL;
  wire       [3:0]    OP_MAX;
  wire       [3:0]    OP_MIN;
  wire       [3:0]    OP_ABS;
  wire       [3:0]    OP_NEG;
  wire       [3:0]    OP_SELECT;
  wire       [3:0]    OP_GATHER;
  wire       [3:0]    OP_SCATTER;
  wire       [3:0]    OP_CLAMP;
  wire       [3:0]    OP_CAST_I4_F;
  wire       [3:0]    OP_CAST_F_I4;
  wire       [3:0]    OP_SCALE;
  wire       [2:0]    b_indices_0;
  wire       [2:0]    b_indices_1;
  wire       [2:0]    b_indices_2;
  wire       [2:0]    b_indices_3;
  wire       [2:0]    b_indices_4;
  wire       [2:0]    b_indices_5;
  wire       [2:0]    b_indices_6;
  wire       [2:0]    b_indices_7;
  reg        [2:0]    _zz_b_indices_0;
  wire       [14:0]   _zz_when_VecAlu_l78;
  wire                when_VecAlu_l76;
  wire                when_VecAlu_l78;
  wire                when_VecAlu_l79;
  wire                when_VecAlu_l80;
  wire                when_VecAlu_l81;
  wire                when_VecAlu_l82;
  wire                when_VecAlu_l83;
  wire                when_VecAlu_l84;
  reg        [2:0]    _zz_b_indices_1;
  wire       [14:0]   _zz_when_VecAlu_l78_1;
  wire                when_VecAlu_l76_1;
  wire                when_VecAlu_l78_1;
  wire                when_VecAlu_l79_1;
  wire                when_VecAlu_l80_1;
  wire                when_VecAlu_l81_1;
  wire                when_VecAlu_l82_1;
  wire                when_VecAlu_l83_1;
  wire                when_VecAlu_l84_1;
  reg        [2:0]    _zz_b_indices_2;
  wire       [14:0]   _zz_when_VecAlu_l78_2;
  wire                when_VecAlu_l76_2;
  wire                when_VecAlu_l78_2;
  wire                when_VecAlu_l79_2;
  wire                when_VecAlu_l80_2;
  wire                when_VecAlu_l81_2;
  wire                when_VecAlu_l82_2;
  wire                when_VecAlu_l83_2;
  wire                when_VecAlu_l84_2;
  reg        [2:0]    _zz_b_indices_3;
  wire       [14:0]   _zz_when_VecAlu_l78_3;
  wire                when_VecAlu_l76_3;
  wire                when_VecAlu_l78_3;
  wire                when_VecAlu_l79_3;
  wire                when_VecAlu_l80_3;
  wire                when_VecAlu_l81_3;
  wire                when_VecAlu_l82_3;
  wire                when_VecAlu_l83_3;
  wire                when_VecAlu_l84_3;
  reg        [2:0]    _zz_b_indices_4;
  wire       [14:0]   _zz_when_VecAlu_l78_4;
  wire                when_VecAlu_l76_4;
  wire                when_VecAlu_l78_4;
  wire                when_VecAlu_l79_4;
  wire                when_VecAlu_l80_4;
  wire                when_VecAlu_l81_4;
  wire                when_VecAlu_l82_4;
  wire                when_VecAlu_l83_4;
  wire                when_VecAlu_l84_4;
  reg        [2:0]    _zz_b_indices_5;
  wire       [14:0]   _zz_when_VecAlu_l78_5;
  wire                when_VecAlu_l76_5;
  wire                when_VecAlu_l78_5;
  wire                when_VecAlu_l79_5;
  wire                when_VecAlu_l80_5;
  wire                when_VecAlu_l81_5;
  wire                when_VecAlu_l82_5;
  wire                when_VecAlu_l83_5;
  wire                when_VecAlu_l84_5;
  reg        [2:0]    _zz_b_indices_6;
  wire       [14:0]   _zz_when_VecAlu_l78_6;
  wire                when_VecAlu_l76_6;
  wire                when_VecAlu_l78_6;
  wire                when_VecAlu_l79_6;
  wire                when_VecAlu_l80_6;
  wire                when_VecAlu_l81_6;
  wire                when_VecAlu_l82_6;
  wire                when_VecAlu_l83_6;
  wire                when_VecAlu_l84_6;
  reg        [2:0]    _zz_b_indices_7;
  wire       [14:0]   _zz_when_VecAlu_l78_7;
  wire                when_VecAlu_l76_7;
  wire                when_VecAlu_l78_7;
  wire                when_VecAlu_l79_7;
  wire                when_VecAlu_l80_7;
  wire                when_VecAlu_l81_7;
  wire                when_VecAlu_l82_7;
  wire                when_VecAlu_l83_7;
  wire                when_VecAlu_l84_7;
  wire       [15:0]   gather_result_0;
  wire       [15:0]   gather_result_1;
  wire       [15:0]   gather_result_2;
  wire       [15:0]   gather_result_3;
  wire       [15:0]   gather_result_4;
  wire       [15:0]   gather_result_5;
  wire       [15:0]   gather_result_6;
  wire       [15:0]   gather_result_7;
  reg        [15:0]   scatter_result_0;
  reg        [15:0]   scatter_result_1;
  reg        [15:0]   scatter_result_2;
  reg        [15:0]   scatter_result_3;
  reg        [15:0]   scatter_result_4;
  reg        [15:0]   scatter_result_5;
  reg        [15:0]   scatter_result_6;
  reg        [15:0]   scatter_result_7;
  wire                when_VecAlu_l109;
  wire                when_VecAlu_l109_1;
  wire                when_VecAlu_l109_2;
  wire                when_VecAlu_l109_3;
  wire                when_VecAlu_l109_4;
  wire                when_VecAlu_l109_5;
  wire                when_VecAlu_l109_6;
  wire                when_VecAlu_l109_7;
  wire                when_VecAlu_l109_8;
  wire                when_VecAlu_l109_9;
  wire                when_VecAlu_l109_10;
  wire                when_VecAlu_l109_11;
  wire                when_VecAlu_l109_12;
  wire                when_VecAlu_l109_13;
  wire                when_VecAlu_l109_14;
  wire                when_VecAlu_l109_15;
  wire                when_VecAlu_l109_16;
  wire                when_VecAlu_l109_17;
  wire                when_VecAlu_l109_18;
  wire                when_VecAlu_l109_19;
  wire                when_VecAlu_l109_20;
  wire                when_VecAlu_l109_21;
  wire                when_VecAlu_l109_22;
  wire                when_VecAlu_l109_23;
  wire                when_VecAlu_l109_24;
  wire                when_VecAlu_l109_25;
  wire                when_VecAlu_l109_26;
  wire                when_VecAlu_l109_27;
  wire                when_VecAlu_l109_28;
  wire                when_VecAlu_l109_29;
  wire                when_VecAlu_l109_30;
  wire                when_VecAlu_l109_31;
  wire                when_VecAlu_l109_32;
  wire                when_VecAlu_l109_33;
  wire                when_VecAlu_l109_34;
  wire                when_VecAlu_l109_35;
  wire                when_VecAlu_l109_36;
  wire                when_VecAlu_l109_37;
  wire                when_VecAlu_l109_38;
  wire                when_VecAlu_l109_39;
  wire                when_VecAlu_l109_40;
  wire                when_VecAlu_l109_41;
  wire                when_VecAlu_l109_42;
  wire                when_VecAlu_l109_43;
  wire                when_VecAlu_l109_44;
  wire                when_VecAlu_l109_45;
  wire                when_VecAlu_l109_46;
  wire                when_VecAlu_l109_47;
  wire                when_VecAlu_l109_48;
  wire                when_VecAlu_l109_49;
  wire                when_VecAlu_l109_50;
  wire                when_VecAlu_l109_51;
  wire                when_VecAlu_l109_52;
  wire                when_VecAlu_l109_53;
  wire                when_VecAlu_l109_54;
  wire                when_VecAlu_l109_55;
  wire                when_VecAlu_l109_56;
  wire                when_VecAlu_l109_57;
  wire                when_VecAlu_l109_58;
  wire                when_VecAlu_l109_59;
  wire                when_VecAlu_l109_60;
  wire                when_VecAlu_l109_61;
  wire                when_VecAlu_l109_62;
  wire                when_VecAlu_l109_63;
  wire       [15:0]   scale_result_0;
  wire       [15:0]   scale_result_1;
  wire       [15:0]   scale_result_2;
  wire       [15:0]   scale_result_3;
  wire       [15:0]   scale_result_4;
  wire       [15:0]   scale_result_5;
  wire       [15:0]   scale_result_6;
  wire       [15:0]   scale_result_7;
  reg        [15:0]   _zz_scale_result_0;
  wire                _zz_scale_result_0_1;
  wire                _zz_when_Fp16Ops_l70;
  wire                _zz_when_Fp16Ops_l70_1;
  wire                _zz_when_Fp16Ops_l70_2;
  wire                _zz_when_Fp16Ops_l70_3;
  wire                when_Fp16Ops_l68;
  wire       [21:0]   _zz_when_Fp16Ops_l100;
  wire                when_Fp16Ops_l100;
  reg        [9:0]    _zz_when_Fp16Ops_l113;
  reg                 _zz_when_Fp16Ops_l113_1;
  wire       [10:0]   _zz_when_Fp16Ops_l113_2;
  wire                when_Fp16Ops_l113;
  wire       [7:0]    _zz_when_Fp16Ops_l120;
  reg        [9:0]    _zz_scale_result_0_2;
  wire                when_Fp16Ops_l120;
  wire                when_Fp16Ops_l122;
  wire                when_Fp16Ops_l70;
  wire                when_Fp16Ops_l72;
  wire                when_Fp16Ops_l74;
  reg        [15:0]   _zz_scale_result_1;
  wire                _zz_scale_result_1_1;
  wire                _zz_when_Fp16Ops_l70_4;
  wire                _zz_when_Fp16Ops_l70_5;
  wire                _zz_when_Fp16Ops_l70_6;
  wire                _zz_when_Fp16Ops_l70_7;
  wire                when_Fp16Ops_l68_1;
  wire       [21:0]   _zz_when_Fp16Ops_l100_1;
  wire                when_Fp16Ops_l100_1;
  reg        [9:0]    _zz_when_Fp16Ops_l113_3;
  reg                 _zz_when_Fp16Ops_l113_4;
  wire       [10:0]   _zz_when_Fp16Ops_l113_5;
  wire                when_Fp16Ops_l113_1;
  wire       [7:0]    _zz_when_Fp16Ops_l120_1;
  reg        [9:0]    _zz_scale_result_1_2;
  wire                when_Fp16Ops_l120_1;
  wire                when_Fp16Ops_l122_1;
  wire                when_Fp16Ops_l70_1;
  wire                when_Fp16Ops_l72_1;
  wire                when_Fp16Ops_l74_1;
  reg        [15:0]   _zz_scale_result_2;
  wire                _zz_scale_result_2_1;
  wire                _zz_when_Fp16Ops_l70_8;
  wire                _zz_when_Fp16Ops_l70_9;
  wire                _zz_when_Fp16Ops_l70_10;
  wire                _zz_when_Fp16Ops_l70_11;
  wire                when_Fp16Ops_l68_2;
  wire       [21:0]   _zz_when_Fp16Ops_l100_2;
  wire                when_Fp16Ops_l100_2;
  reg        [9:0]    _zz_when_Fp16Ops_l113_6;
  reg                 _zz_when_Fp16Ops_l113_7;
  wire       [10:0]   _zz_when_Fp16Ops_l113_8;
  wire                when_Fp16Ops_l113_2;
  wire       [7:0]    _zz_when_Fp16Ops_l120_2;
  reg        [9:0]    _zz_scale_result_2_2;
  wire                when_Fp16Ops_l120_2;
  wire                when_Fp16Ops_l122_2;
  wire                when_Fp16Ops_l70_2;
  wire                when_Fp16Ops_l72_2;
  wire                when_Fp16Ops_l74_2;
  reg        [15:0]   _zz_scale_result_3;
  wire                _zz_scale_result_3_1;
  wire                _zz_when_Fp16Ops_l70_12;
  wire                _zz_when_Fp16Ops_l70_13;
  wire                _zz_when_Fp16Ops_l70_14;
  wire                _zz_when_Fp16Ops_l70_15;
  wire                when_Fp16Ops_l68_3;
  wire       [21:0]   _zz_when_Fp16Ops_l100_3;
  wire                when_Fp16Ops_l100_3;
  reg        [9:0]    _zz_when_Fp16Ops_l113_9;
  reg                 _zz_when_Fp16Ops_l113_10;
  wire       [10:0]   _zz_when_Fp16Ops_l113_11;
  wire                when_Fp16Ops_l113_3;
  wire       [7:0]    _zz_when_Fp16Ops_l120_3;
  reg        [9:0]    _zz_scale_result_3_2;
  wire                when_Fp16Ops_l120_3;
  wire                when_Fp16Ops_l122_3;
  wire                when_Fp16Ops_l70_3;
  wire                when_Fp16Ops_l72_3;
  wire                when_Fp16Ops_l74_3;
  reg        [15:0]   _zz_scale_result_4;
  wire                _zz_scale_result_4_1;
  wire                _zz_when_Fp16Ops_l70_16;
  wire                _zz_when_Fp16Ops_l70_17;
  wire                _zz_when_Fp16Ops_l70_18;
  wire                _zz_when_Fp16Ops_l70_19;
  wire                when_Fp16Ops_l68_4;
  wire       [21:0]   _zz_when_Fp16Ops_l100_4;
  wire                when_Fp16Ops_l100_4;
  reg        [9:0]    _zz_when_Fp16Ops_l113_12;
  reg                 _zz_when_Fp16Ops_l113_13;
  wire       [10:0]   _zz_when_Fp16Ops_l113_14;
  wire                when_Fp16Ops_l113_4;
  wire       [7:0]    _zz_when_Fp16Ops_l120_4;
  reg        [9:0]    _zz_scale_result_4_2;
  wire                when_Fp16Ops_l120_4;
  wire                when_Fp16Ops_l122_4;
  wire                when_Fp16Ops_l70_4;
  wire                when_Fp16Ops_l72_4;
  wire                when_Fp16Ops_l74_4;
  reg        [15:0]   _zz_scale_result_5;
  wire                _zz_scale_result_5_1;
  wire                _zz_when_Fp16Ops_l70_20;
  wire                _zz_when_Fp16Ops_l70_21;
  wire                _zz_when_Fp16Ops_l70_22;
  wire                _zz_when_Fp16Ops_l70_23;
  wire                when_Fp16Ops_l68_5;
  wire       [21:0]   _zz_when_Fp16Ops_l100_5;
  wire                when_Fp16Ops_l100_5;
  reg        [9:0]    _zz_when_Fp16Ops_l113_15;
  reg                 _zz_when_Fp16Ops_l113_16;
  wire       [10:0]   _zz_when_Fp16Ops_l113_17;
  wire                when_Fp16Ops_l113_5;
  wire       [7:0]    _zz_when_Fp16Ops_l120_5;
  reg        [9:0]    _zz_scale_result_5_2;
  wire                when_Fp16Ops_l120_5;
  wire                when_Fp16Ops_l122_5;
  wire                when_Fp16Ops_l70_5;
  wire                when_Fp16Ops_l72_5;
  wire                when_Fp16Ops_l74_5;
  reg        [15:0]   _zz_scale_result_6;
  wire                _zz_scale_result_6_1;
  wire                _zz_when_Fp16Ops_l70_24;
  wire                _zz_when_Fp16Ops_l70_25;
  wire                _zz_when_Fp16Ops_l70_26;
  wire                _zz_when_Fp16Ops_l70_27;
  wire                when_Fp16Ops_l68_6;
  wire       [21:0]   _zz_when_Fp16Ops_l100_6;
  wire                when_Fp16Ops_l100_6;
  reg        [9:0]    _zz_when_Fp16Ops_l113_18;
  reg                 _zz_when_Fp16Ops_l113_19;
  wire       [10:0]   _zz_when_Fp16Ops_l113_20;
  wire                when_Fp16Ops_l113_6;
  wire       [7:0]    _zz_when_Fp16Ops_l120_6;
  reg        [9:0]    _zz_scale_result_6_2;
  wire                when_Fp16Ops_l120_6;
  wire                when_Fp16Ops_l122_6;
  wire                when_Fp16Ops_l70_6;
  wire                when_Fp16Ops_l72_6;
  wire                when_Fp16Ops_l74_6;
  reg        [15:0]   _zz_scale_result_7;
  wire                _zz_scale_result_7_1;
  wire                _zz_when_Fp16Ops_l70_28;
  wire                _zz_when_Fp16Ops_l70_29;
  wire                _zz_when_Fp16Ops_l70_30;
  wire                _zz_when_Fp16Ops_l70_31;
  wire                when_Fp16Ops_l68_7;
  wire       [21:0]   _zz_when_Fp16Ops_l100_7;
  wire                when_Fp16Ops_l100_7;
  reg        [9:0]    _zz_when_Fp16Ops_l113_21;
  reg                 _zz_when_Fp16Ops_l113_22;
  wire       [10:0]   _zz_when_Fp16Ops_l113_23;
  wire                when_Fp16Ops_l113_7;
  wire       [7:0]    _zz_when_Fp16Ops_l120_7;
  reg        [9:0]    _zz_scale_result_7_2;
  wire                when_Fp16Ops_l120_7;
  wire                when_Fp16Ops_l122_7;
  wire                when_Fp16Ops_l70_7;
  wire                when_Fp16Ops_l72_7;
  wire                when_Fp16Ops_l74_7;
  reg        [15:0]   clamp_result_0;
  reg        [15:0]   clamp_result_1;
  reg        [15:0]   clamp_result_2;
  reg        [15:0]   clamp_result_3;
  reg        [15:0]   clamp_result_4;
  reg        [15:0]   clamp_result_5;
  reg        [15:0]   clamp_result_6;
  reg        [15:0]   clamp_result_7;
  wire                _zz_when_VecAlu_l136;
  wire                _zz_when_VecAlu_l136_1;
  wire       [14:0]   _zz_when_VecAlu_l136_2;
  wire       [14:0]   _zz_when_VecAlu_l136_3;
  wire                when_VecAlu_l136;
  wire                _zz_when_VecAlu_l138;
  wire                _zz_when_VecAlu_l138_1;
  wire       [14:0]   _zz_when_VecAlu_l138_2;
  wire       [14:0]   _zz_when_VecAlu_l138_3;
  wire                when_VecAlu_l138;
  wire                _zz_when_VecAlu_l136_4;
  wire                _zz_when_VecAlu_l136_5;
  wire       [14:0]   _zz_when_VecAlu_l136_6;
  wire       [14:0]   _zz_when_VecAlu_l136_7;
  wire                when_VecAlu_l136_1;
  wire                _zz_when_VecAlu_l138_4;
  wire                _zz_when_VecAlu_l138_5;
  wire       [14:0]   _zz_when_VecAlu_l138_6;
  wire       [14:0]   _zz_when_VecAlu_l138_7;
  wire                when_VecAlu_l138_1;
  wire                _zz_when_VecAlu_l136_8;
  wire                _zz_when_VecAlu_l136_9;
  wire       [14:0]   _zz_when_VecAlu_l136_10;
  wire       [14:0]   _zz_when_VecAlu_l136_11;
  wire                when_VecAlu_l136_2;
  wire                _zz_when_VecAlu_l138_8;
  wire                _zz_when_VecAlu_l138_9;
  wire       [14:0]   _zz_when_VecAlu_l138_10;
  wire       [14:0]   _zz_when_VecAlu_l138_11;
  wire                when_VecAlu_l138_2;
  wire                _zz_when_VecAlu_l136_12;
  wire                _zz_when_VecAlu_l136_13;
  wire       [14:0]   _zz_when_VecAlu_l136_14;
  wire       [14:0]   _zz_when_VecAlu_l136_15;
  wire                when_VecAlu_l136_3;
  wire                _zz_when_VecAlu_l138_12;
  wire                _zz_when_VecAlu_l138_13;
  wire       [14:0]   _zz_when_VecAlu_l138_14;
  wire       [14:0]   _zz_when_VecAlu_l138_15;
  wire                when_VecAlu_l138_3;
  wire                _zz_when_VecAlu_l136_16;
  wire                _zz_when_VecAlu_l136_17;
  wire       [14:0]   _zz_when_VecAlu_l136_18;
  wire       [14:0]   _zz_when_VecAlu_l136_19;
  wire                when_VecAlu_l136_4;
  wire                _zz_when_VecAlu_l138_16;
  wire                _zz_when_VecAlu_l138_17;
  wire       [14:0]   _zz_when_VecAlu_l138_18;
  wire       [14:0]   _zz_when_VecAlu_l138_19;
  wire                when_VecAlu_l138_4;
  wire                _zz_when_VecAlu_l136_20;
  wire                _zz_when_VecAlu_l136_21;
  wire       [14:0]   _zz_when_VecAlu_l136_22;
  wire       [14:0]   _zz_when_VecAlu_l136_23;
  wire                when_VecAlu_l136_5;
  wire                _zz_when_VecAlu_l138_20;
  wire                _zz_when_VecAlu_l138_21;
  wire       [14:0]   _zz_when_VecAlu_l138_22;
  wire       [14:0]   _zz_when_VecAlu_l138_23;
  wire                when_VecAlu_l138_5;
  wire                _zz_when_VecAlu_l136_24;
  wire                _zz_when_VecAlu_l136_25;
  wire       [14:0]   _zz_when_VecAlu_l136_26;
  wire       [14:0]   _zz_when_VecAlu_l136_27;
  wire                when_VecAlu_l136_6;
  wire                _zz_when_VecAlu_l138_24;
  wire                _zz_when_VecAlu_l138_25;
  wire       [14:0]   _zz_when_VecAlu_l138_26;
  wire       [14:0]   _zz_when_VecAlu_l138_27;
  wire                when_VecAlu_l138_6;
  wire                _zz_when_VecAlu_l136_28;
  wire                _zz_when_VecAlu_l136_29;
  wire       [14:0]   _zz_when_VecAlu_l136_30;
  wire       [14:0]   _zz_when_VecAlu_l136_31;
  wire                when_VecAlu_l136_7;
  wire                _zz_when_VecAlu_l138_28;
  wire                _zz_when_VecAlu_l138_29;
  wire       [14:0]   _zz_when_VecAlu_l138_30;
  wire       [14:0]   _zz_when_VecAlu_l138_31;
  wire                when_VecAlu_l138_7;
  wire       [15:0]   cast_i4_f16_result_0;
  wire       [15:0]   cast_i4_f16_result_1;
  wire       [15:0]   cast_i4_f16_result_2;
  wire       [15:0]   cast_i4_f16_result_3;
  wire       [15:0]   cast_i4_f16_result_4;
  wire       [15:0]   cast_i4_f16_result_5;
  wire       [15:0]   cast_i4_f16_result_6;
  wire       [15:0]   cast_i4_f16_result_7;
  wire       [3:0]    _zz_when_VecAlu_l159;
  wire                when_VecAlu_l159;
  reg        [3:0]    switch_VecAlu_l178;
  reg        [14:0]   _zz_cast_i4_f16_result_0;
  wire       [3:0]    _zz_when_VecAlu_l159_1;
  wire                when_VecAlu_l159_1;
  reg        [3:0]    switch_VecAlu_l178_1;
  reg        [14:0]   _zz_cast_i4_f16_result_1;
  wire       [3:0]    _zz_when_VecAlu_l159_2;
  wire                when_VecAlu_l159_2;
  reg        [3:0]    switch_VecAlu_l178_2;
  reg        [14:0]   _zz_cast_i4_f16_result_2;
  wire       [3:0]    _zz_when_VecAlu_l159_3;
  wire                when_VecAlu_l159_3;
  reg        [3:0]    switch_VecAlu_l178_3;
  reg        [14:0]   _zz_cast_i4_f16_result_3;
  wire       [3:0]    _zz_when_VecAlu_l159_4;
  wire                when_VecAlu_l159_4;
  reg        [3:0]    switch_VecAlu_l178_4;
  reg        [14:0]   _zz_cast_i4_f16_result_4;
  wire       [3:0]    _zz_when_VecAlu_l159_5;
  wire                when_VecAlu_l159_5;
  reg        [3:0]    switch_VecAlu_l178_5;
  reg        [14:0]   _zz_cast_i4_f16_result_5;
  wire       [3:0]    _zz_when_VecAlu_l159_6;
  wire                when_VecAlu_l159_6;
  reg        [3:0]    switch_VecAlu_l178_6;
  reg        [14:0]   _zz_cast_i4_f16_result_6;
  wire       [3:0]    _zz_when_VecAlu_l159_7;
  wire                when_VecAlu_l159_7;
  reg        [3:0]    switch_VecAlu_l178_7;
  reg        [14:0]   _zz_cast_i4_f16_result_7;
  wire       [15:0]   cast_f16_i4_result_0;
  wire       [15:0]   cast_f16_i4_result_1;
  wire       [15:0]   cast_f16_i4_result_2;
  wire       [15:0]   cast_f16_i4_result_3;
  wire       [15:0]   cast_f16_i4_result_4;
  wire       [15:0]   cast_f16_i4_result_5;
  wire       [15:0]   cast_f16_i4_result_6;
  wire       [15:0]   cast_f16_i4_result_7;
  wire                when_VecAlu_l248;
  wire                when_VecAlu_l260;
  wire       [15:0]   _zz_when_VecAlu_l236;
  reg        [3:0]    _zz_cast_f16_i4_result_0;
  wire                when_VecAlu_l236;
  wire                when_VecAlu_l237;
  wire                when_VecAlu_l238;
  wire                when_VecAlu_l239;
  wire                when_VecAlu_l240;
  wire                when_VecAlu_l241;
  wire                when_VecAlu_l242;
  wire                when_VecAlu_l243;
  reg        [3:0]    _zz_cast_f16_i4_result_0_1;
  wire       [3:0]    _zz_cast_f16_i4_result_0_2;
  wire       [3:0]    _zz_cast_f16_i4_result_0_3;
  reg        [15:0]   _zz_cast_f16_i4_result_0_4;
  wire                when_VecAlu_l248_1;
  wire                when_VecAlu_l260_1;
  wire       [15:0]   _zz_when_VecAlu_l236_1;
  reg        [3:0]    _zz_cast_f16_i4_result_1;
  wire                when_VecAlu_l236_1;
  wire                when_VecAlu_l237_1;
  wire                when_VecAlu_l238_1;
  wire                when_VecAlu_l239_1;
  wire                when_VecAlu_l240_1;
  wire                when_VecAlu_l241_1;
  wire                when_VecAlu_l242_1;
  wire                when_VecAlu_l243_1;
  reg        [3:0]    _zz_cast_f16_i4_result_1_1;
  wire       [3:0]    _zz_cast_f16_i4_result_1_2;
  wire       [3:0]    _zz_cast_f16_i4_result_1_3;
  reg        [15:0]   _zz_cast_f16_i4_result_1_4;
  wire                when_VecAlu_l248_2;
  wire                when_VecAlu_l260_2;
  wire       [15:0]   _zz_when_VecAlu_l236_2;
  reg        [3:0]    _zz_cast_f16_i4_result_2;
  wire                when_VecAlu_l236_2;
  wire                when_VecAlu_l237_2;
  wire                when_VecAlu_l238_2;
  wire                when_VecAlu_l239_2;
  wire                when_VecAlu_l240_2;
  wire                when_VecAlu_l241_2;
  wire                when_VecAlu_l242_2;
  wire                when_VecAlu_l243_2;
  reg        [3:0]    _zz_cast_f16_i4_result_2_1;
  wire       [3:0]    _zz_cast_f16_i4_result_2_2;
  wire       [3:0]    _zz_cast_f16_i4_result_2_3;
  reg        [15:0]   _zz_cast_f16_i4_result_2_4;
  wire                when_VecAlu_l248_3;
  wire                when_VecAlu_l260_3;
  wire       [15:0]   _zz_when_VecAlu_l236_3;
  reg        [3:0]    _zz_cast_f16_i4_result_3;
  wire                when_VecAlu_l236_3;
  wire                when_VecAlu_l237_3;
  wire                when_VecAlu_l238_3;
  wire                when_VecAlu_l239_3;
  wire                when_VecAlu_l240_3;
  wire                when_VecAlu_l241_3;
  wire                when_VecAlu_l242_3;
  wire                when_VecAlu_l243_3;
  reg        [3:0]    _zz_cast_f16_i4_result_3_1;
  wire       [3:0]    _zz_cast_f16_i4_result_3_2;
  wire       [3:0]    _zz_cast_f16_i4_result_3_3;
  reg        [15:0]   _zz_cast_f16_i4_result_3_4;
  wire                when_VecAlu_l248_4;
  wire                when_VecAlu_l260_4;
  wire       [15:0]   _zz_when_VecAlu_l236_4;
  reg        [3:0]    _zz_cast_f16_i4_result_4;
  wire                when_VecAlu_l236_4;
  wire                when_VecAlu_l237_4;
  wire                when_VecAlu_l238_4;
  wire                when_VecAlu_l239_4;
  wire                when_VecAlu_l240_4;
  wire                when_VecAlu_l241_4;
  wire                when_VecAlu_l242_4;
  wire                when_VecAlu_l243_4;
  reg        [3:0]    _zz_cast_f16_i4_result_4_1;
  wire       [3:0]    _zz_cast_f16_i4_result_4_2;
  wire       [3:0]    _zz_cast_f16_i4_result_4_3;
  reg        [15:0]   _zz_cast_f16_i4_result_4_4;
  wire                when_VecAlu_l248_5;
  wire                when_VecAlu_l260_5;
  wire       [15:0]   _zz_when_VecAlu_l236_5;
  reg        [3:0]    _zz_cast_f16_i4_result_5;
  wire                when_VecAlu_l236_5;
  wire                when_VecAlu_l237_5;
  wire                when_VecAlu_l238_5;
  wire                when_VecAlu_l239_5;
  wire                when_VecAlu_l240_5;
  wire                when_VecAlu_l241_5;
  wire                when_VecAlu_l242_5;
  wire                when_VecAlu_l243_5;
  reg        [3:0]    _zz_cast_f16_i4_result_5_1;
  wire       [3:0]    _zz_cast_f16_i4_result_5_2;
  wire       [3:0]    _zz_cast_f16_i4_result_5_3;
  reg        [15:0]   _zz_cast_f16_i4_result_5_4;
  wire                when_VecAlu_l248_6;
  wire                when_VecAlu_l260_6;
  wire       [15:0]   _zz_when_VecAlu_l236_6;
  reg        [3:0]    _zz_cast_f16_i4_result_6;
  wire                when_VecAlu_l236_6;
  wire                when_VecAlu_l237_6;
  wire                when_VecAlu_l238_6;
  wire                when_VecAlu_l239_6;
  wire                when_VecAlu_l240_6;
  wire                when_VecAlu_l241_6;
  wire                when_VecAlu_l242_6;
  wire                when_VecAlu_l243_6;
  reg        [3:0]    _zz_cast_f16_i4_result_6_1;
  wire       [3:0]    _zz_cast_f16_i4_result_6_2;
  wire       [3:0]    _zz_cast_f16_i4_result_6_3;
  reg        [15:0]   _zz_cast_f16_i4_result_6_4;
  wire                when_VecAlu_l248_7;
  wire                when_VecAlu_l260_7;
  wire       [15:0]   _zz_when_VecAlu_l236_7;
  reg        [3:0]    _zz_cast_f16_i4_result_7;
  wire                when_VecAlu_l236_7;
  wire                when_VecAlu_l237_7;
  wire                when_VecAlu_l238_7;
  wire                when_VecAlu_l239_7;
  wire                when_VecAlu_l240_7;
  wire                when_VecAlu_l241_7;
  wire                when_VecAlu_l242_7;
  wire                when_VecAlu_l243_7;
  reg        [3:0]    _zz_cast_f16_i4_result_7_1;
  wire       [3:0]    _zz_cast_f16_i4_result_7_2;
  wire       [3:0]    _zz_cast_f16_i4_result_7_3;
  reg        [15:0]   _zz_cast_f16_i4_result_7_4;
  wire       [15:0]   add_result_0;
  wire       [15:0]   add_result_1;
  wire       [15:0]   add_result_2;
  wire       [15:0]   add_result_3;
  wire       [15:0]   add_result_4;
  wire       [15:0]   add_result_5;
  wire       [15:0]   add_result_6;
  wire       [15:0]   add_result_7;
  wire       [15:0]   sub_result_0;
  wire       [15:0]   sub_result_1;
  wire       [15:0]   sub_result_2;
  wire       [15:0]   sub_result_3;
  wire       [15:0]   sub_result_4;
  wire       [15:0]   sub_result_5;
  wire       [15:0]   sub_result_6;
  wire       [15:0]   sub_result_7;
  wire       [15:0]   mul_result_0;
  wire       [15:0]   mul_result_1;
  wire       [15:0]   mul_result_2;
  wire       [15:0]   mul_result_3;
  wire       [15:0]   mul_result_4;
  wire       [15:0]   mul_result_5;
  wire       [15:0]   mul_result_6;
  wire       [15:0]   mul_result_7;
  reg        [15:0]   _zz_add_result_0;
  wire                _zz_when_Fp16Ops_l163;
  wire                _zz_when_Fp16Ops_l163_1;
  wire       [4:0]    _zz_when_Fp16Ops_l203;
  wire       [4:0]    _zz_when_Fp16Ops_l203_1;
  wire                when_Fp16Ops_l174;
  wire                when_Fp16Ops_l176;
  wire                when_Fp16Ops_l168;
  wire                when_Fp16Ops_l170;
  wire                when_Fp16Ops_l160;
  wire                when_Fp16Ops_l163;
  wire       [10:0]   _zz_when_Fp16Ops_l214;
  wire       [10:0]   _zz_when_Fp16Ops_l214_1;
  wire                _zz_when_Fp16Ops_l214_2;
  wire                _zz_when_Fp16Ops_l214_3;
  wire       [4:0]    _zz_when_Fp16Ops_l203_2;
  wire       [4:0]    _zz_when_Fp16Ops_l203_3;
  wire       [12:0]   _zz_when_Fp16Ops_l222;
  reg        [12:0]   _zz_when_Fp16Ops_l222_1;
  wire                when_Fp16Ops_l203;
  wire                when_Fp16Ops_l214;
  reg        [13:0]   _zz_when_Fp16Ops_l222_2;
  wire                when_Fp16Ops_l222;
  reg        [3:0]    switch_Fp16Ops_l262;
  wire                when_Fp16Ops_l234;
  wire                when_Fp16Ops_l235;
  wire                when_Fp16Ops_l236;
  wire                when_Fp16Ops_l237;
  wire                when_Fp16Ops_l238;
  wire                when_Fp16Ops_l239;
  wire                when_Fp16Ops_l240;
  wire                when_Fp16Ops_l241;
  wire                when_Fp16Ops_l242;
  wire                when_Fp16Ops_l243;
  wire                when_Fp16Ops_l244;
  wire                when_Fp16Ops_l245;
  wire                when_Fp16Ops_l246;
  reg        [13:0]   _zz_when_Fp16Ops_l288;
  wire       [10:0]   _zz_when_Fp16Ops_l288_1;
  wire                when_Fp16Ops_l288;
  wire       [7:0]    _zz_when_Fp16Ops_l294;
  reg        [9:0]    _zz_add_result_0_1;
  wire                when_Fp16Ops_l294;
  wire                when_Fp16Ops_l296;
  wire                when_Fp16Ops_l162;
  wire                when_Fp16Ops_l172;
  wire       [15:0]   _zz_when_Fp16Ops_l176;
  reg        [15:0]   _zz_sub_result_0;
  wire                _zz_when_Fp16Ops_l163_2;
  wire                _zz_when_Fp16Ops_l163_3;
  wire       [4:0]    _zz_when_Fp16Ops_l203_4;
  wire       [4:0]    _zz_when_Fp16Ops_l203_5;
  wire                when_Fp16Ops_l174_1;
  wire                when_Fp16Ops_l176_1;
  wire                when_Fp16Ops_l168_1;
  wire                when_Fp16Ops_l170_1;
  wire                when_Fp16Ops_l160_1;
  wire                when_Fp16Ops_l163_1;
  wire       [10:0]   _zz_when_Fp16Ops_l214_4;
  wire       [10:0]   _zz_when_Fp16Ops_l214_5;
  wire                _zz_when_Fp16Ops_l214_6;
  wire                _zz_when_Fp16Ops_l214_7;
  wire       [4:0]    _zz_when_Fp16Ops_l203_6;
  wire       [4:0]    _zz_when_Fp16Ops_l203_7;
  wire       [12:0]   _zz_when_Fp16Ops_l222_3;
  reg        [12:0]   _zz_when_Fp16Ops_l222_4;
  wire                when_Fp16Ops_l203_1;
  wire                when_Fp16Ops_l214_1;
  reg        [13:0]   _zz_when_Fp16Ops_l222_5;
  wire                when_Fp16Ops_l222_1;
  reg        [3:0]    switch_Fp16Ops_l262_1;
  wire                when_Fp16Ops_l234_1;
  wire                when_Fp16Ops_l235_1;
  wire                when_Fp16Ops_l236_1;
  wire                when_Fp16Ops_l237_1;
  wire                when_Fp16Ops_l238_1;
  wire                when_Fp16Ops_l239_1;
  wire                when_Fp16Ops_l240_1;
  wire                when_Fp16Ops_l241_1;
  wire                when_Fp16Ops_l242_1;
  wire                when_Fp16Ops_l243_1;
  wire                when_Fp16Ops_l244_1;
  wire                when_Fp16Ops_l245_1;
  wire                when_Fp16Ops_l246_1;
  reg        [13:0]   _zz_when_Fp16Ops_l288_2;
  wire       [10:0]   _zz_when_Fp16Ops_l288_3;
  wire                when_Fp16Ops_l288_1;
  wire       [7:0]    _zz_when_Fp16Ops_l294_1;
  reg        [9:0]    _zz_sub_result_0_1;
  wire                when_Fp16Ops_l294_1;
  wire                when_Fp16Ops_l296_1;
  wire                when_Fp16Ops_l162_1;
  wire                when_Fp16Ops_l172_1;
  reg        [15:0]   _zz_mul_result_0;
  wire                _zz_mul_result_0_1;
  wire                _zz_when_Fp16Ops_l70_32;
  wire                _zz_when_Fp16Ops_l70_33;
  wire                _zz_when_Fp16Ops_l70_34;
  wire                _zz_when_Fp16Ops_l70_35;
  wire                when_Fp16Ops_l68_8;
  wire       [21:0]   _zz_when_Fp16Ops_l100_8;
  wire                when_Fp16Ops_l100_8;
  reg        [9:0]    _zz_when_Fp16Ops_l113_24;
  reg                 _zz_when_Fp16Ops_l113_25;
  wire       [10:0]   _zz_when_Fp16Ops_l113_26;
  wire                when_Fp16Ops_l113_8;
  wire       [7:0]    _zz_when_Fp16Ops_l120_8;
  reg        [9:0]    _zz_mul_result_0_2;
  wire                when_Fp16Ops_l120_8;
  wire                when_Fp16Ops_l122_8;
  wire                when_Fp16Ops_l70_8;
  wire                when_Fp16Ops_l72_8;
  wire                when_Fp16Ops_l74_8;
  reg        [15:0]   _zz_add_result_1;
  wire                _zz_when_Fp16Ops_l163_4;
  wire                _zz_when_Fp16Ops_l163_5;
  wire       [4:0]    _zz_when_Fp16Ops_l203_8;
  wire       [4:0]    _zz_when_Fp16Ops_l203_9;
  wire                when_Fp16Ops_l174_2;
  wire                when_Fp16Ops_l176_2;
  wire                when_Fp16Ops_l168_2;
  wire                when_Fp16Ops_l170_2;
  wire                when_Fp16Ops_l160_2;
  wire                when_Fp16Ops_l163_2;
  wire       [10:0]   _zz_when_Fp16Ops_l214_8;
  wire       [10:0]   _zz_when_Fp16Ops_l214_9;
  wire                _zz_when_Fp16Ops_l214_10;
  wire                _zz_when_Fp16Ops_l214_11;
  wire       [4:0]    _zz_when_Fp16Ops_l203_10;
  wire       [4:0]    _zz_when_Fp16Ops_l203_11;
  wire       [12:0]   _zz_when_Fp16Ops_l222_6;
  reg        [12:0]   _zz_when_Fp16Ops_l222_7;
  wire                when_Fp16Ops_l203_2;
  wire                when_Fp16Ops_l214_2;
  reg        [13:0]   _zz_when_Fp16Ops_l222_8;
  wire                when_Fp16Ops_l222_2;
  reg        [3:0]    switch_Fp16Ops_l262_2;
  wire                when_Fp16Ops_l234_2;
  wire                when_Fp16Ops_l235_2;
  wire                when_Fp16Ops_l236_2;
  wire                when_Fp16Ops_l237_2;
  wire                when_Fp16Ops_l238_2;
  wire                when_Fp16Ops_l239_2;
  wire                when_Fp16Ops_l240_2;
  wire                when_Fp16Ops_l241_2;
  wire                when_Fp16Ops_l242_2;
  wire                when_Fp16Ops_l243_2;
  wire                when_Fp16Ops_l244_2;
  wire                when_Fp16Ops_l245_2;
  wire                when_Fp16Ops_l246_2;
  reg        [13:0]   _zz_when_Fp16Ops_l288_4;
  wire       [10:0]   _zz_when_Fp16Ops_l288_5;
  wire                when_Fp16Ops_l288_2;
  wire       [7:0]    _zz_when_Fp16Ops_l294_2;
  reg        [9:0]    _zz_add_result_1_1;
  wire                when_Fp16Ops_l294_2;
  wire                when_Fp16Ops_l296_2;
  wire                when_Fp16Ops_l162_2;
  wire                when_Fp16Ops_l172_2;
  wire       [15:0]   _zz_when_Fp16Ops_l176_1;
  reg        [15:0]   _zz_sub_result_1;
  wire                _zz_when_Fp16Ops_l163_6;
  wire                _zz_when_Fp16Ops_l163_7;
  wire       [4:0]    _zz_when_Fp16Ops_l203_12;
  wire       [4:0]    _zz_when_Fp16Ops_l203_13;
  wire                when_Fp16Ops_l174_3;
  wire                when_Fp16Ops_l176_3;
  wire                when_Fp16Ops_l168_3;
  wire                when_Fp16Ops_l170_3;
  wire                when_Fp16Ops_l160_3;
  wire                when_Fp16Ops_l163_3;
  wire       [10:0]   _zz_when_Fp16Ops_l214_12;
  wire       [10:0]   _zz_when_Fp16Ops_l214_13;
  wire                _zz_when_Fp16Ops_l214_14;
  wire                _zz_when_Fp16Ops_l214_15;
  wire       [4:0]    _zz_when_Fp16Ops_l203_14;
  wire       [4:0]    _zz_when_Fp16Ops_l203_15;
  wire       [12:0]   _zz_when_Fp16Ops_l222_9;
  reg        [12:0]   _zz_when_Fp16Ops_l222_10;
  wire                when_Fp16Ops_l203_3;
  wire                when_Fp16Ops_l214_3;
  reg        [13:0]   _zz_when_Fp16Ops_l222_11;
  wire                when_Fp16Ops_l222_3;
  reg        [3:0]    switch_Fp16Ops_l262_3;
  wire                when_Fp16Ops_l234_3;
  wire                when_Fp16Ops_l235_3;
  wire                when_Fp16Ops_l236_3;
  wire                when_Fp16Ops_l237_3;
  wire                when_Fp16Ops_l238_3;
  wire                when_Fp16Ops_l239_3;
  wire                when_Fp16Ops_l240_3;
  wire                when_Fp16Ops_l241_3;
  wire                when_Fp16Ops_l242_3;
  wire                when_Fp16Ops_l243_3;
  wire                when_Fp16Ops_l244_3;
  wire                when_Fp16Ops_l245_3;
  wire                when_Fp16Ops_l246_3;
  reg        [13:0]   _zz_when_Fp16Ops_l288_6;
  wire       [10:0]   _zz_when_Fp16Ops_l288_7;
  wire                when_Fp16Ops_l288_3;
  wire       [7:0]    _zz_when_Fp16Ops_l294_3;
  reg        [9:0]    _zz_sub_result_1_1;
  wire                when_Fp16Ops_l294_3;
  wire                when_Fp16Ops_l296_3;
  wire                when_Fp16Ops_l162_3;
  wire                when_Fp16Ops_l172_3;
  reg        [15:0]   _zz_mul_result_1;
  wire                _zz_mul_result_1_1;
  wire                _zz_when_Fp16Ops_l70_36;
  wire                _zz_when_Fp16Ops_l70_37;
  wire                _zz_when_Fp16Ops_l70_38;
  wire                _zz_when_Fp16Ops_l70_39;
  wire                when_Fp16Ops_l68_9;
  wire       [21:0]   _zz_when_Fp16Ops_l100_9;
  wire                when_Fp16Ops_l100_9;
  reg        [9:0]    _zz_when_Fp16Ops_l113_27;
  reg                 _zz_when_Fp16Ops_l113_28;
  wire       [10:0]   _zz_when_Fp16Ops_l113_29;
  wire                when_Fp16Ops_l113_9;
  wire       [7:0]    _zz_when_Fp16Ops_l120_9;
  reg        [9:0]    _zz_mul_result_1_2;
  wire                when_Fp16Ops_l120_9;
  wire                when_Fp16Ops_l122_9;
  wire                when_Fp16Ops_l70_9;
  wire                when_Fp16Ops_l72_9;
  wire                when_Fp16Ops_l74_9;
  reg        [15:0]   _zz_add_result_2;
  wire                _zz_when_Fp16Ops_l163_8;
  wire                _zz_when_Fp16Ops_l163_9;
  wire       [4:0]    _zz_when_Fp16Ops_l203_16;
  wire       [4:0]    _zz_when_Fp16Ops_l203_17;
  wire                when_Fp16Ops_l174_4;
  wire                when_Fp16Ops_l176_4;
  wire                when_Fp16Ops_l168_4;
  wire                when_Fp16Ops_l170_4;
  wire                when_Fp16Ops_l160_4;
  wire                when_Fp16Ops_l163_4;
  wire       [10:0]   _zz_when_Fp16Ops_l214_16;
  wire       [10:0]   _zz_when_Fp16Ops_l214_17;
  wire                _zz_when_Fp16Ops_l214_18;
  wire                _zz_when_Fp16Ops_l214_19;
  wire       [4:0]    _zz_when_Fp16Ops_l203_18;
  wire       [4:0]    _zz_when_Fp16Ops_l203_19;
  wire       [12:0]   _zz_when_Fp16Ops_l222_12;
  reg        [12:0]   _zz_when_Fp16Ops_l222_13;
  wire                when_Fp16Ops_l203_4;
  wire                when_Fp16Ops_l214_4;
  reg        [13:0]   _zz_when_Fp16Ops_l222_14;
  wire                when_Fp16Ops_l222_4;
  reg        [3:0]    switch_Fp16Ops_l262_4;
  wire                when_Fp16Ops_l234_4;
  wire                when_Fp16Ops_l235_4;
  wire                when_Fp16Ops_l236_4;
  wire                when_Fp16Ops_l237_4;
  wire                when_Fp16Ops_l238_4;
  wire                when_Fp16Ops_l239_4;
  wire                when_Fp16Ops_l240_4;
  wire                when_Fp16Ops_l241_4;
  wire                when_Fp16Ops_l242_4;
  wire                when_Fp16Ops_l243_4;
  wire                when_Fp16Ops_l244_4;
  wire                when_Fp16Ops_l245_4;
  wire                when_Fp16Ops_l246_4;
  reg        [13:0]   _zz_when_Fp16Ops_l288_8;
  wire       [10:0]   _zz_when_Fp16Ops_l288_9;
  wire                when_Fp16Ops_l288_4;
  wire       [7:0]    _zz_when_Fp16Ops_l294_4;
  reg        [9:0]    _zz_add_result_2_1;
  wire                when_Fp16Ops_l294_4;
  wire                when_Fp16Ops_l296_4;
  wire                when_Fp16Ops_l162_4;
  wire                when_Fp16Ops_l172_4;
  wire       [15:0]   _zz_when_Fp16Ops_l176_2;
  reg        [15:0]   _zz_sub_result_2;
  wire                _zz_when_Fp16Ops_l163_10;
  wire                _zz_when_Fp16Ops_l163_11;
  wire       [4:0]    _zz_when_Fp16Ops_l203_20;
  wire       [4:0]    _zz_when_Fp16Ops_l203_21;
  wire                when_Fp16Ops_l174_5;
  wire                when_Fp16Ops_l176_5;
  wire                when_Fp16Ops_l168_5;
  wire                when_Fp16Ops_l170_5;
  wire                when_Fp16Ops_l160_5;
  wire                when_Fp16Ops_l163_5;
  wire       [10:0]   _zz_when_Fp16Ops_l214_20;
  wire       [10:0]   _zz_when_Fp16Ops_l214_21;
  wire                _zz_when_Fp16Ops_l214_22;
  wire                _zz_when_Fp16Ops_l214_23;
  wire       [4:0]    _zz_when_Fp16Ops_l203_22;
  wire       [4:0]    _zz_when_Fp16Ops_l203_23;
  wire       [12:0]   _zz_when_Fp16Ops_l222_15;
  reg        [12:0]   _zz_when_Fp16Ops_l222_16;
  wire                when_Fp16Ops_l203_5;
  wire                when_Fp16Ops_l214_5;
  reg        [13:0]   _zz_when_Fp16Ops_l222_17;
  wire                when_Fp16Ops_l222_5;
  reg        [3:0]    switch_Fp16Ops_l262_5;
  wire                when_Fp16Ops_l234_5;
  wire                when_Fp16Ops_l235_5;
  wire                when_Fp16Ops_l236_5;
  wire                when_Fp16Ops_l237_5;
  wire                when_Fp16Ops_l238_5;
  wire                when_Fp16Ops_l239_5;
  wire                when_Fp16Ops_l240_5;
  wire                when_Fp16Ops_l241_5;
  wire                when_Fp16Ops_l242_5;
  wire                when_Fp16Ops_l243_5;
  wire                when_Fp16Ops_l244_5;
  wire                when_Fp16Ops_l245_5;
  wire                when_Fp16Ops_l246_5;
  reg        [13:0]   _zz_when_Fp16Ops_l288_10;
  wire       [10:0]   _zz_when_Fp16Ops_l288_11;
  wire                when_Fp16Ops_l288_5;
  wire       [7:0]    _zz_when_Fp16Ops_l294_5;
  reg        [9:0]    _zz_sub_result_2_1;
  wire                when_Fp16Ops_l294_5;
  wire                when_Fp16Ops_l296_5;
  wire                when_Fp16Ops_l162_5;
  wire                when_Fp16Ops_l172_5;
  reg        [15:0]   _zz_mul_result_2;
  wire                _zz_mul_result_2_1;
  wire                _zz_when_Fp16Ops_l70_40;
  wire                _zz_when_Fp16Ops_l70_41;
  wire                _zz_when_Fp16Ops_l70_42;
  wire                _zz_when_Fp16Ops_l70_43;
  wire                when_Fp16Ops_l68_10;
  wire       [21:0]   _zz_when_Fp16Ops_l100_10;
  wire                when_Fp16Ops_l100_10;
  reg        [9:0]    _zz_when_Fp16Ops_l113_30;
  reg                 _zz_when_Fp16Ops_l113_31;
  wire       [10:0]   _zz_when_Fp16Ops_l113_32;
  wire                when_Fp16Ops_l113_10;
  wire       [7:0]    _zz_when_Fp16Ops_l120_10;
  reg        [9:0]    _zz_mul_result_2_2;
  wire                when_Fp16Ops_l120_10;
  wire                when_Fp16Ops_l122_10;
  wire                when_Fp16Ops_l70_10;
  wire                when_Fp16Ops_l72_10;
  wire                when_Fp16Ops_l74_10;
  reg        [15:0]   _zz_add_result_3;
  wire                _zz_when_Fp16Ops_l163_12;
  wire                _zz_when_Fp16Ops_l163_13;
  wire       [4:0]    _zz_when_Fp16Ops_l203_24;
  wire       [4:0]    _zz_when_Fp16Ops_l203_25;
  wire                when_Fp16Ops_l174_6;
  wire                when_Fp16Ops_l176_6;
  wire                when_Fp16Ops_l168_6;
  wire                when_Fp16Ops_l170_6;
  wire                when_Fp16Ops_l160_6;
  wire                when_Fp16Ops_l163_6;
  wire       [10:0]   _zz_when_Fp16Ops_l214_24;
  wire       [10:0]   _zz_when_Fp16Ops_l214_25;
  wire                _zz_when_Fp16Ops_l214_26;
  wire                _zz_when_Fp16Ops_l214_27;
  wire       [4:0]    _zz_when_Fp16Ops_l203_26;
  wire       [4:0]    _zz_when_Fp16Ops_l203_27;
  wire       [12:0]   _zz_when_Fp16Ops_l222_18;
  reg        [12:0]   _zz_when_Fp16Ops_l222_19;
  wire                when_Fp16Ops_l203_6;
  wire                when_Fp16Ops_l214_6;
  reg        [13:0]   _zz_when_Fp16Ops_l222_20;
  wire                when_Fp16Ops_l222_6;
  reg        [3:0]    switch_Fp16Ops_l262_6;
  wire                when_Fp16Ops_l234_6;
  wire                when_Fp16Ops_l235_6;
  wire                when_Fp16Ops_l236_6;
  wire                when_Fp16Ops_l237_6;
  wire                when_Fp16Ops_l238_6;
  wire                when_Fp16Ops_l239_6;
  wire                when_Fp16Ops_l240_6;
  wire                when_Fp16Ops_l241_6;
  wire                when_Fp16Ops_l242_6;
  wire                when_Fp16Ops_l243_6;
  wire                when_Fp16Ops_l244_6;
  wire                when_Fp16Ops_l245_6;
  wire                when_Fp16Ops_l246_6;
  reg        [13:0]   _zz_when_Fp16Ops_l288_12;
  wire       [10:0]   _zz_when_Fp16Ops_l288_13;
  wire                when_Fp16Ops_l288_6;
  wire       [7:0]    _zz_when_Fp16Ops_l294_6;
  reg        [9:0]    _zz_add_result_3_1;
  wire                when_Fp16Ops_l294_6;
  wire                when_Fp16Ops_l296_6;
  wire                when_Fp16Ops_l162_6;
  wire                when_Fp16Ops_l172_6;
  wire       [15:0]   _zz_when_Fp16Ops_l176_3;
  reg        [15:0]   _zz_sub_result_3;
  wire                _zz_when_Fp16Ops_l163_14;
  wire                _zz_when_Fp16Ops_l163_15;
  wire       [4:0]    _zz_when_Fp16Ops_l203_28;
  wire       [4:0]    _zz_when_Fp16Ops_l203_29;
  wire                when_Fp16Ops_l174_7;
  wire                when_Fp16Ops_l176_7;
  wire                when_Fp16Ops_l168_7;
  wire                when_Fp16Ops_l170_7;
  wire                when_Fp16Ops_l160_7;
  wire                when_Fp16Ops_l163_7;
  wire       [10:0]   _zz_when_Fp16Ops_l214_28;
  wire       [10:0]   _zz_when_Fp16Ops_l214_29;
  wire                _zz_when_Fp16Ops_l214_30;
  wire                _zz_when_Fp16Ops_l214_31;
  wire       [4:0]    _zz_when_Fp16Ops_l203_30;
  wire       [4:0]    _zz_when_Fp16Ops_l203_31;
  wire       [12:0]   _zz_when_Fp16Ops_l222_21;
  reg        [12:0]   _zz_when_Fp16Ops_l222_22;
  wire                when_Fp16Ops_l203_7;
  wire                when_Fp16Ops_l214_7;
  reg        [13:0]   _zz_when_Fp16Ops_l222_23;
  wire                when_Fp16Ops_l222_7;
  reg        [3:0]    switch_Fp16Ops_l262_7;
  wire                when_Fp16Ops_l234_7;
  wire                when_Fp16Ops_l235_7;
  wire                when_Fp16Ops_l236_7;
  wire                when_Fp16Ops_l237_7;
  wire                when_Fp16Ops_l238_7;
  wire                when_Fp16Ops_l239_7;
  wire                when_Fp16Ops_l240_7;
  wire                when_Fp16Ops_l241_7;
  wire                when_Fp16Ops_l242_7;
  wire                when_Fp16Ops_l243_7;
  wire                when_Fp16Ops_l244_7;
  wire                when_Fp16Ops_l245_7;
  wire                when_Fp16Ops_l246_7;
  reg        [13:0]   _zz_when_Fp16Ops_l288_14;
  wire       [10:0]   _zz_when_Fp16Ops_l288_15;
  wire                when_Fp16Ops_l288_7;
  wire       [7:0]    _zz_when_Fp16Ops_l294_7;
  reg        [9:0]    _zz_sub_result_3_1;
  wire                when_Fp16Ops_l294_7;
  wire                when_Fp16Ops_l296_7;
  wire                when_Fp16Ops_l162_7;
  wire                when_Fp16Ops_l172_7;
  reg        [15:0]   _zz_mul_result_3;
  wire                _zz_mul_result_3_1;
  wire                _zz_when_Fp16Ops_l70_44;
  wire                _zz_when_Fp16Ops_l70_45;
  wire                _zz_when_Fp16Ops_l70_46;
  wire                _zz_when_Fp16Ops_l70_47;
  wire                when_Fp16Ops_l68_11;
  wire       [21:0]   _zz_when_Fp16Ops_l100_11;
  wire                when_Fp16Ops_l100_11;
  reg        [9:0]    _zz_when_Fp16Ops_l113_33;
  reg                 _zz_when_Fp16Ops_l113_34;
  wire       [10:0]   _zz_when_Fp16Ops_l113_35;
  wire                when_Fp16Ops_l113_11;
  wire       [7:0]    _zz_when_Fp16Ops_l120_11;
  reg        [9:0]    _zz_mul_result_3_2;
  wire                when_Fp16Ops_l120_11;
  wire                when_Fp16Ops_l122_11;
  wire                when_Fp16Ops_l70_11;
  wire                when_Fp16Ops_l72_11;
  wire                when_Fp16Ops_l74_11;
  reg        [15:0]   _zz_add_result_4;
  wire                _zz_when_Fp16Ops_l163_16;
  wire                _zz_when_Fp16Ops_l163_17;
  wire       [4:0]    _zz_when_Fp16Ops_l203_32;
  wire       [4:0]    _zz_when_Fp16Ops_l203_33;
  wire                when_Fp16Ops_l174_8;
  wire                when_Fp16Ops_l176_8;
  wire                when_Fp16Ops_l168_8;
  wire                when_Fp16Ops_l170_8;
  wire                when_Fp16Ops_l160_8;
  wire                when_Fp16Ops_l163_8;
  wire       [10:0]   _zz_when_Fp16Ops_l214_32;
  wire       [10:0]   _zz_when_Fp16Ops_l214_33;
  wire                _zz_when_Fp16Ops_l214_34;
  wire                _zz_when_Fp16Ops_l214_35;
  wire       [4:0]    _zz_when_Fp16Ops_l203_34;
  wire       [4:0]    _zz_when_Fp16Ops_l203_35;
  wire       [12:0]   _zz_when_Fp16Ops_l222_24;
  reg        [12:0]   _zz_when_Fp16Ops_l222_25;
  wire                when_Fp16Ops_l203_8;
  wire                when_Fp16Ops_l214_8;
  reg        [13:0]   _zz_when_Fp16Ops_l222_26;
  wire                when_Fp16Ops_l222_8;
  reg        [3:0]    switch_Fp16Ops_l262_8;
  wire                when_Fp16Ops_l234_8;
  wire                when_Fp16Ops_l235_8;
  wire                when_Fp16Ops_l236_8;
  wire                when_Fp16Ops_l237_8;
  wire                when_Fp16Ops_l238_8;
  wire                when_Fp16Ops_l239_8;
  wire                when_Fp16Ops_l240_8;
  wire                when_Fp16Ops_l241_8;
  wire                when_Fp16Ops_l242_8;
  wire                when_Fp16Ops_l243_8;
  wire                when_Fp16Ops_l244_8;
  wire                when_Fp16Ops_l245_8;
  wire                when_Fp16Ops_l246_8;
  reg        [13:0]   _zz_when_Fp16Ops_l288_16;
  wire       [10:0]   _zz_when_Fp16Ops_l288_17;
  wire                when_Fp16Ops_l288_8;
  wire       [7:0]    _zz_when_Fp16Ops_l294_8;
  reg        [9:0]    _zz_add_result_4_1;
  wire                when_Fp16Ops_l294_8;
  wire                when_Fp16Ops_l296_8;
  wire                when_Fp16Ops_l162_8;
  wire                when_Fp16Ops_l172_8;
  wire       [15:0]   _zz_when_Fp16Ops_l176_4;
  reg        [15:0]   _zz_sub_result_4;
  wire                _zz_when_Fp16Ops_l163_18;
  wire                _zz_when_Fp16Ops_l163_19;
  wire       [4:0]    _zz_when_Fp16Ops_l203_36;
  wire       [4:0]    _zz_when_Fp16Ops_l203_37;
  wire                when_Fp16Ops_l174_9;
  wire                when_Fp16Ops_l176_9;
  wire                when_Fp16Ops_l168_9;
  wire                when_Fp16Ops_l170_9;
  wire                when_Fp16Ops_l160_9;
  wire                when_Fp16Ops_l163_9;
  wire       [10:0]   _zz_when_Fp16Ops_l214_36;
  wire       [10:0]   _zz_when_Fp16Ops_l214_37;
  wire                _zz_when_Fp16Ops_l214_38;
  wire                _zz_when_Fp16Ops_l214_39;
  wire       [4:0]    _zz_when_Fp16Ops_l203_38;
  wire       [4:0]    _zz_when_Fp16Ops_l203_39;
  wire       [12:0]   _zz_when_Fp16Ops_l222_27;
  reg        [12:0]   _zz_when_Fp16Ops_l222_28;
  wire                when_Fp16Ops_l203_9;
  wire                when_Fp16Ops_l214_9;
  reg        [13:0]   _zz_when_Fp16Ops_l222_29;
  wire                when_Fp16Ops_l222_9;
  reg        [3:0]    switch_Fp16Ops_l262_9;
  wire                when_Fp16Ops_l234_9;
  wire                when_Fp16Ops_l235_9;
  wire                when_Fp16Ops_l236_9;
  wire                when_Fp16Ops_l237_9;
  wire                when_Fp16Ops_l238_9;
  wire                when_Fp16Ops_l239_9;
  wire                when_Fp16Ops_l240_9;
  wire                when_Fp16Ops_l241_9;
  wire                when_Fp16Ops_l242_9;
  wire                when_Fp16Ops_l243_9;
  wire                when_Fp16Ops_l244_9;
  wire                when_Fp16Ops_l245_9;
  wire                when_Fp16Ops_l246_9;
  reg        [13:0]   _zz_when_Fp16Ops_l288_18;
  wire       [10:0]   _zz_when_Fp16Ops_l288_19;
  wire                when_Fp16Ops_l288_9;
  wire       [7:0]    _zz_when_Fp16Ops_l294_9;
  reg        [9:0]    _zz_sub_result_4_1;
  wire                when_Fp16Ops_l294_9;
  wire                when_Fp16Ops_l296_9;
  wire                when_Fp16Ops_l162_9;
  wire                when_Fp16Ops_l172_9;
  reg        [15:0]   _zz_mul_result_4;
  wire                _zz_mul_result_4_1;
  wire                _zz_when_Fp16Ops_l70_48;
  wire                _zz_when_Fp16Ops_l70_49;
  wire                _zz_when_Fp16Ops_l70_50;
  wire                _zz_when_Fp16Ops_l70_51;
  wire                when_Fp16Ops_l68_12;
  wire       [21:0]   _zz_when_Fp16Ops_l100_12;
  wire                when_Fp16Ops_l100_12;
  reg        [9:0]    _zz_when_Fp16Ops_l113_36;
  reg                 _zz_when_Fp16Ops_l113_37;
  wire       [10:0]   _zz_when_Fp16Ops_l113_38;
  wire                when_Fp16Ops_l113_12;
  wire       [7:0]    _zz_when_Fp16Ops_l120_12;
  reg        [9:0]    _zz_mul_result_4_2;
  wire                when_Fp16Ops_l120_12;
  wire                when_Fp16Ops_l122_12;
  wire                when_Fp16Ops_l70_12;
  wire                when_Fp16Ops_l72_12;
  wire                when_Fp16Ops_l74_12;
  reg        [15:0]   _zz_add_result_5;
  wire                _zz_when_Fp16Ops_l163_20;
  wire                _zz_when_Fp16Ops_l163_21;
  wire       [4:0]    _zz_when_Fp16Ops_l203_40;
  wire       [4:0]    _zz_when_Fp16Ops_l203_41;
  wire                when_Fp16Ops_l174_10;
  wire                when_Fp16Ops_l176_10;
  wire                when_Fp16Ops_l168_10;
  wire                when_Fp16Ops_l170_10;
  wire                when_Fp16Ops_l160_10;
  wire                when_Fp16Ops_l163_10;
  wire       [10:0]   _zz_when_Fp16Ops_l214_40;
  wire       [10:0]   _zz_when_Fp16Ops_l214_41;
  wire                _zz_when_Fp16Ops_l214_42;
  wire                _zz_when_Fp16Ops_l214_43;
  wire       [4:0]    _zz_when_Fp16Ops_l203_42;
  wire       [4:0]    _zz_when_Fp16Ops_l203_43;
  wire       [12:0]   _zz_when_Fp16Ops_l222_30;
  reg        [12:0]   _zz_when_Fp16Ops_l222_31;
  wire                when_Fp16Ops_l203_10;
  wire                when_Fp16Ops_l214_10;
  reg        [13:0]   _zz_when_Fp16Ops_l222_32;
  wire                when_Fp16Ops_l222_10;
  reg        [3:0]    switch_Fp16Ops_l262_10;
  wire                when_Fp16Ops_l234_10;
  wire                when_Fp16Ops_l235_10;
  wire                when_Fp16Ops_l236_10;
  wire                when_Fp16Ops_l237_10;
  wire                when_Fp16Ops_l238_10;
  wire                when_Fp16Ops_l239_10;
  wire                when_Fp16Ops_l240_10;
  wire                when_Fp16Ops_l241_10;
  wire                when_Fp16Ops_l242_10;
  wire                when_Fp16Ops_l243_10;
  wire                when_Fp16Ops_l244_10;
  wire                when_Fp16Ops_l245_10;
  wire                when_Fp16Ops_l246_10;
  reg        [13:0]   _zz_when_Fp16Ops_l288_20;
  wire       [10:0]   _zz_when_Fp16Ops_l288_21;
  wire                when_Fp16Ops_l288_10;
  wire       [7:0]    _zz_when_Fp16Ops_l294_10;
  reg        [9:0]    _zz_add_result_5_1;
  wire                when_Fp16Ops_l294_10;
  wire                when_Fp16Ops_l296_10;
  wire                when_Fp16Ops_l162_10;
  wire                when_Fp16Ops_l172_10;
  wire       [15:0]   _zz_when_Fp16Ops_l176_5;
  reg        [15:0]   _zz_sub_result_5;
  wire                _zz_when_Fp16Ops_l163_22;
  wire                _zz_when_Fp16Ops_l163_23;
  wire       [4:0]    _zz_when_Fp16Ops_l203_44;
  wire       [4:0]    _zz_when_Fp16Ops_l203_45;
  wire                when_Fp16Ops_l174_11;
  wire                when_Fp16Ops_l176_11;
  wire                when_Fp16Ops_l168_11;
  wire                when_Fp16Ops_l170_11;
  wire                when_Fp16Ops_l160_11;
  wire                when_Fp16Ops_l163_11;
  wire       [10:0]   _zz_when_Fp16Ops_l214_44;
  wire       [10:0]   _zz_when_Fp16Ops_l214_45;
  wire                _zz_when_Fp16Ops_l214_46;
  wire                _zz_when_Fp16Ops_l214_47;
  wire       [4:0]    _zz_when_Fp16Ops_l203_46;
  wire       [4:0]    _zz_when_Fp16Ops_l203_47;
  wire       [12:0]   _zz_when_Fp16Ops_l222_33;
  reg        [12:0]   _zz_when_Fp16Ops_l222_34;
  wire                when_Fp16Ops_l203_11;
  wire                when_Fp16Ops_l214_11;
  reg        [13:0]   _zz_when_Fp16Ops_l222_35;
  wire                when_Fp16Ops_l222_11;
  reg        [3:0]    switch_Fp16Ops_l262_11;
  wire                when_Fp16Ops_l234_11;
  wire                when_Fp16Ops_l235_11;
  wire                when_Fp16Ops_l236_11;
  wire                when_Fp16Ops_l237_11;
  wire                when_Fp16Ops_l238_11;
  wire                when_Fp16Ops_l239_11;
  wire                when_Fp16Ops_l240_11;
  wire                when_Fp16Ops_l241_11;
  wire                when_Fp16Ops_l242_11;
  wire                when_Fp16Ops_l243_11;
  wire                when_Fp16Ops_l244_11;
  wire                when_Fp16Ops_l245_11;
  wire                when_Fp16Ops_l246_11;
  reg        [13:0]   _zz_when_Fp16Ops_l288_22;
  wire       [10:0]   _zz_when_Fp16Ops_l288_23;
  wire                when_Fp16Ops_l288_11;
  wire       [7:0]    _zz_when_Fp16Ops_l294_11;
  reg        [9:0]    _zz_sub_result_5_1;
  wire                when_Fp16Ops_l294_11;
  wire                when_Fp16Ops_l296_11;
  wire                when_Fp16Ops_l162_11;
  wire                when_Fp16Ops_l172_11;
  reg        [15:0]   _zz_mul_result_5;
  wire                _zz_mul_result_5_1;
  wire                _zz_when_Fp16Ops_l70_52;
  wire                _zz_when_Fp16Ops_l70_53;
  wire                _zz_when_Fp16Ops_l70_54;
  wire                _zz_when_Fp16Ops_l70_55;
  wire                when_Fp16Ops_l68_13;
  wire       [21:0]   _zz_when_Fp16Ops_l100_13;
  wire                when_Fp16Ops_l100_13;
  reg        [9:0]    _zz_when_Fp16Ops_l113_39;
  reg                 _zz_when_Fp16Ops_l113_40;
  wire       [10:0]   _zz_when_Fp16Ops_l113_41;
  wire                when_Fp16Ops_l113_13;
  wire       [7:0]    _zz_when_Fp16Ops_l120_13;
  reg        [9:0]    _zz_mul_result_5_2;
  wire                when_Fp16Ops_l120_13;
  wire                when_Fp16Ops_l122_13;
  wire                when_Fp16Ops_l70_13;
  wire                when_Fp16Ops_l72_13;
  wire                when_Fp16Ops_l74_13;
  reg        [15:0]   _zz_add_result_6;
  wire                _zz_when_Fp16Ops_l163_24;
  wire                _zz_when_Fp16Ops_l163_25;
  wire       [4:0]    _zz_when_Fp16Ops_l203_48;
  wire       [4:0]    _zz_when_Fp16Ops_l203_49;
  wire                when_Fp16Ops_l174_12;
  wire                when_Fp16Ops_l176_12;
  wire                when_Fp16Ops_l168_12;
  wire                when_Fp16Ops_l170_12;
  wire                when_Fp16Ops_l160_12;
  wire                when_Fp16Ops_l163_12;
  wire       [10:0]   _zz_when_Fp16Ops_l214_48;
  wire       [10:0]   _zz_when_Fp16Ops_l214_49;
  wire                _zz_when_Fp16Ops_l214_50;
  wire                _zz_when_Fp16Ops_l214_51;
  wire       [4:0]    _zz_when_Fp16Ops_l203_50;
  wire       [4:0]    _zz_when_Fp16Ops_l203_51;
  wire       [12:0]   _zz_when_Fp16Ops_l222_36;
  reg        [12:0]   _zz_when_Fp16Ops_l222_37;
  wire                when_Fp16Ops_l203_12;
  wire                when_Fp16Ops_l214_12;
  reg        [13:0]   _zz_when_Fp16Ops_l222_38;
  wire                when_Fp16Ops_l222_12;
  reg        [3:0]    switch_Fp16Ops_l262_12;
  wire                when_Fp16Ops_l234_12;
  wire                when_Fp16Ops_l235_12;
  wire                when_Fp16Ops_l236_12;
  wire                when_Fp16Ops_l237_12;
  wire                when_Fp16Ops_l238_12;
  wire                when_Fp16Ops_l239_12;
  wire                when_Fp16Ops_l240_12;
  wire                when_Fp16Ops_l241_12;
  wire                when_Fp16Ops_l242_12;
  wire                when_Fp16Ops_l243_12;
  wire                when_Fp16Ops_l244_12;
  wire                when_Fp16Ops_l245_12;
  wire                when_Fp16Ops_l246_12;
  reg        [13:0]   _zz_when_Fp16Ops_l288_24;
  wire       [10:0]   _zz_when_Fp16Ops_l288_25;
  wire                when_Fp16Ops_l288_12;
  wire       [7:0]    _zz_when_Fp16Ops_l294_12;
  reg        [9:0]    _zz_add_result_6_1;
  wire                when_Fp16Ops_l294_12;
  wire                when_Fp16Ops_l296_12;
  wire                when_Fp16Ops_l162_12;
  wire                when_Fp16Ops_l172_12;
  wire       [15:0]   _zz_when_Fp16Ops_l176_6;
  reg        [15:0]   _zz_sub_result_6;
  wire                _zz_when_Fp16Ops_l163_26;
  wire                _zz_when_Fp16Ops_l163_27;
  wire       [4:0]    _zz_when_Fp16Ops_l203_52;
  wire       [4:0]    _zz_when_Fp16Ops_l203_53;
  wire                when_Fp16Ops_l174_13;
  wire                when_Fp16Ops_l176_13;
  wire                when_Fp16Ops_l168_13;
  wire                when_Fp16Ops_l170_13;
  wire                when_Fp16Ops_l160_13;
  wire                when_Fp16Ops_l163_13;
  wire       [10:0]   _zz_when_Fp16Ops_l214_52;
  wire       [10:0]   _zz_when_Fp16Ops_l214_53;
  wire                _zz_when_Fp16Ops_l214_54;
  wire                _zz_when_Fp16Ops_l214_55;
  wire       [4:0]    _zz_when_Fp16Ops_l203_54;
  wire       [4:0]    _zz_when_Fp16Ops_l203_55;
  wire       [12:0]   _zz_when_Fp16Ops_l222_39;
  reg        [12:0]   _zz_when_Fp16Ops_l222_40;
  wire                when_Fp16Ops_l203_13;
  wire                when_Fp16Ops_l214_13;
  reg        [13:0]   _zz_when_Fp16Ops_l222_41;
  wire                when_Fp16Ops_l222_13;
  reg        [3:0]    switch_Fp16Ops_l262_13;
  wire                when_Fp16Ops_l234_13;
  wire                when_Fp16Ops_l235_13;
  wire                when_Fp16Ops_l236_13;
  wire                when_Fp16Ops_l237_13;
  wire                when_Fp16Ops_l238_13;
  wire                when_Fp16Ops_l239_13;
  wire                when_Fp16Ops_l240_13;
  wire                when_Fp16Ops_l241_13;
  wire                when_Fp16Ops_l242_13;
  wire                when_Fp16Ops_l243_13;
  wire                when_Fp16Ops_l244_13;
  wire                when_Fp16Ops_l245_13;
  wire                when_Fp16Ops_l246_13;
  reg        [13:0]   _zz_when_Fp16Ops_l288_26;
  wire       [10:0]   _zz_when_Fp16Ops_l288_27;
  wire                when_Fp16Ops_l288_13;
  wire       [7:0]    _zz_when_Fp16Ops_l294_13;
  reg        [9:0]    _zz_sub_result_6_1;
  wire                when_Fp16Ops_l294_13;
  wire                when_Fp16Ops_l296_13;
  wire                when_Fp16Ops_l162_13;
  wire                when_Fp16Ops_l172_13;
  reg        [15:0]   _zz_mul_result_6;
  wire                _zz_mul_result_6_1;
  wire                _zz_when_Fp16Ops_l70_56;
  wire                _zz_when_Fp16Ops_l70_57;
  wire                _zz_when_Fp16Ops_l70_58;
  wire                _zz_when_Fp16Ops_l70_59;
  wire                when_Fp16Ops_l68_14;
  wire       [21:0]   _zz_when_Fp16Ops_l100_14;
  wire                when_Fp16Ops_l100_14;
  reg        [9:0]    _zz_when_Fp16Ops_l113_42;
  reg                 _zz_when_Fp16Ops_l113_43;
  wire       [10:0]   _zz_when_Fp16Ops_l113_44;
  wire                when_Fp16Ops_l113_14;
  wire       [7:0]    _zz_when_Fp16Ops_l120_14;
  reg        [9:0]    _zz_mul_result_6_2;
  wire                when_Fp16Ops_l120_14;
  wire                when_Fp16Ops_l122_14;
  wire                when_Fp16Ops_l70_14;
  wire                when_Fp16Ops_l72_14;
  wire                when_Fp16Ops_l74_14;
  reg        [15:0]   _zz_add_result_7;
  wire                _zz_when_Fp16Ops_l163_28;
  wire                _zz_when_Fp16Ops_l163_29;
  wire       [4:0]    _zz_when_Fp16Ops_l203_56;
  wire       [4:0]    _zz_when_Fp16Ops_l203_57;
  wire                when_Fp16Ops_l174_14;
  wire                when_Fp16Ops_l176_14;
  wire                when_Fp16Ops_l168_14;
  wire                when_Fp16Ops_l170_14;
  wire                when_Fp16Ops_l160_14;
  wire                when_Fp16Ops_l163_14;
  wire       [10:0]   _zz_when_Fp16Ops_l214_56;
  wire       [10:0]   _zz_when_Fp16Ops_l214_57;
  wire                _zz_when_Fp16Ops_l214_58;
  wire                _zz_when_Fp16Ops_l214_59;
  wire       [4:0]    _zz_when_Fp16Ops_l203_58;
  wire       [4:0]    _zz_when_Fp16Ops_l203_59;
  wire       [12:0]   _zz_when_Fp16Ops_l222_42;
  reg        [12:0]   _zz_when_Fp16Ops_l222_43;
  wire                when_Fp16Ops_l203_14;
  wire                when_Fp16Ops_l214_14;
  reg        [13:0]   _zz_when_Fp16Ops_l222_44;
  wire                when_Fp16Ops_l222_14;
  reg        [3:0]    switch_Fp16Ops_l262_14;
  wire                when_Fp16Ops_l234_14;
  wire                when_Fp16Ops_l235_14;
  wire                when_Fp16Ops_l236_14;
  wire                when_Fp16Ops_l237_14;
  wire                when_Fp16Ops_l238_14;
  wire                when_Fp16Ops_l239_14;
  wire                when_Fp16Ops_l240_14;
  wire                when_Fp16Ops_l241_14;
  wire                when_Fp16Ops_l242_14;
  wire                when_Fp16Ops_l243_14;
  wire                when_Fp16Ops_l244_14;
  wire                when_Fp16Ops_l245_14;
  wire                when_Fp16Ops_l246_14;
  reg        [13:0]   _zz_when_Fp16Ops_l288_28;
  wire       [10:0]   _zz_when_Fp16Ops_l288_29;
  wire                when_Fp16Ops_l288_14;
  wire       [7:0]    _zz_when_Fp16Ops_l294_14;
  reg        [9:0]    _zz_add_result_7_1;
  wire                when_Fp16Ops_l294_14;
  wire                when_Fp16Ops_l296_14;
  wire                when_Fp16Ops_l162_14;
  wire                when_Fp16Ops_l172_14;
  wire       [15:0]   _zz_when_Fp16Ops_l176_7;
  reg        [15:0]   _zz_sub_result_7;
  wire                _zz_when_Fp16Ops_l163_30;
  wire                _zz_when_Fp16Ops_l163_31;
  wire       [4:0]    _zz_when_Fp16Ops_l203_60;
  wire       [4:0]    _zz_when_Fp16Ops_l203_61;
  wire                when_Fp16Ops_l174_15;
  wire                when_Fp16Ops_l176_15;
  wire                when_Fp16Ops_l168_15;
  wire                when_Fp16Ops_l170_15;
  wire                when_Fp16Ops_l160_15;
  wire                when_Fp16Ops_l163_15;
  wire       [10:0]   _zz_when_Fp16Ops_l214_60;
  wire       [10:0]   _zz_when_Fp16Ops_l214_61;
  wire                _zz_when_Fp16Ops_l214_62;
  wire                _zz_when_Fp16Ops_l214_63;
  wire       [4:0]    _zz_when_Fp16Ops_l203_62;
  wire       [4:0]    _zz_when_Fp16Ops_l203_63;
  wire       [12:0]   _zz_when_Fp16Ops_l222_45;
  reg        [12:0]   _zz_when_Fp16Ops_l222_46;
  wire                when_Fp16Ops_l203_15;
  wire                when_Fp16Ops_l214_15;
  reg        [13:0]   _zz_when_Fp16Ops_l222_47;
  wire                when_Fp16Ops_l222_15;
  reg        [3:0]    switch_Fp16Ops_l262_15;
  wire                when_Fp16Ops_l234_15;
  wire                when_Fp16Ops_l235_15;
  wire                when_Fp16Ops_l236_15;
  wire                when_Fp16Ops_l237_15;
  wire                when_Fp16Ops_l238_15;
  wire                when_Fp16Ops_l239_15;
  wire                when_Fp16Ops_l240_15;
  wire                when_Fp16Ops_l241_15;
  wire                when_Fp16Ops_l242_15;
  wire                when_Fp16Ops_l243_15;
  wire                when_Fp16Ops_l244_15;
  wire                when_Fp16Ops_l245_15;
  wire                when_Fp16Ops_l246_15;
  reg        [13:0]   _zz_when_Fp16Ops_l288_30;
  wire       [10:0]   _zz_when_Fp16Ops_l288_31;
  wire                when_Fp16Ops_l288_15;
  wire       [7:0]    _zz_when_Fp16Ops_l294_15;
  reg        [9:0]    _zz_sub_result_7_1;
  wire                when_Fp16Ops_l294_15;
  wire                when_Fp16Ops_l296_15;
  wire                when_Fp16Ops_l162_15;
  wire                when_Fp16Ops_l172_15;
  reg        [15:0]   _zz_mul_result_7;
  wire                _zz_mul_result_7_1;
  wire                _zz_when_Fp16Ops_l70_60;
  wire                _zz_when_Fp16Ops_l70_61;
  wire                _zz_when_Fp16Ops_l70_62;
  wire                _zz_when_Fp16Ops_l70_63;
  wire                when_Fp16Ops_l68_15;
  wire       [21:0]   _zz_when_Fp16Ops_l100_15;
  wire                when_Fp16Ops_l100_15;
  reg        [9:0]    _zz_when_Fp16Ops_l113_45;
  reg                 _zz_when_Fp16Ops_l113_46;
  wire       [10:0]   _zz_when_Fp16Ops_l113_47;
  wire                when_Fp16Ops_l113_15;
  wire       [7:0]    _zz_when_Fp16Ops_l120_15;
  reg        [9:0]    _zz_mul_result_7_2;
  wire                when_Fp16Ops_l120_15;
  wire                when_Fp16Ops_l122_15;
  wire                when_Fp16Ops_l70_15;
  wire                when_Fp16Ops_l72_15;
  wire                when_Fp16Ops_l74_15;
  wire       [15:0]   max_result_0;
  wire       [15:0]   max_result_1;
  wire       [15:0]   max_result_2;
  wire       [15:0]   max_result_3;
  wire       [15:0]   max_result_4;
  wire       [15:0]   max_result_5;
  wire       [15:0]   max_result_6;
  wire       [15:0]   max_result_7;
  wire       [15:0]   min_result_0;
  wire       [15:0]   min_result_1;
  wire       [15:0]   min_result_2;
  wire       [15:0]   min_result_3;
  wire       [15:0]   min_result_4;
  wire       [15:0]   min_result_5;
  wire       [15:0]   min_result_6;
  wire       [15:0]   min_result_7;
  wire                _zz_max_result_0;
  wire                _zz_max_result_0_1;
  wire       [14:0]   _zz_max_result_0_2;
  wire       [14:0]   _zz_max_result_0_3;
  wire                _zz_min_result_0;
  wire                _zz_min_result_0_1;
  wire       [14:0]   _zz_min_result_0_2;
  wire       [14:0]   _zz_min_result_0_3;
  wire                _zz_max_result_1;
  wire                _zz_max_result_1_1;
  wire       [14:0]   _zz_max_result_1_2;
  wire       [14:0]   _zz_max_result_1_3;
  wire                _zz_min_result_1;
  wire                _zz_min_result_1_1;
  wire       [14:0]   _zz_min_result_1_2;
  wire       [14:0]   _zz_min_result_1_3;
  wire                _zz_max_result_2;
  wire                _zz_max_result_2_1;
  wire       [14:0]   _zz_max_result_2_2;
  wire       [14:0]   _zz_max_result_2_3;
  wire                _zz_min_result_2;
  wire                _zz_min_result_2_1;
  wire       [14:0]   _zz_min_result_2_2;
  wire       [14:0]   _zz_min_result_2_3;
  wire                _zz_max_result_3;
  wire                _zz_max_result_3_1;
  wire       [14:0]   _zz_max_result_3_2;
  wire       [14:0]   _zz_max_result_3_3;
  wire                _zz_min_result_3;
  wire                _zz_min_result_3_1;
  wire       [14:0]   _zz_min_result_3_2;
  wire       [14:0]   _zz_min_result_3_3;
  wire                _zz_max_result_4;
  wire                _zz_max_result_4_1;
  wire       [14:0]   _zz_max_result_4_2;
  wire       [14:0]   _zz_max_result_4_3;
  wire                _zz_min_result_4;
  wire                _zz_min_result_4_1;
  wire       [14:0]   _zz_min_result_4_2;
  wire       [14:0]   _zz_min_result_4_3;
  wire                _zz_max_result_5;
  wire                _zz_max_result_5_1;
  wire       [14:0]   _zz_max_result_5_2;
  wire       [14:0]   _zz_max_result_5_3;
  wire                _zz_min_result_5;
  wire                _zz_min_result_5_1;
  wire       [14:0]   _zz_min_result_5_2;
  wire       [14:0]   _zz_min_result_5_3;
  wire                _zz_max_result_6;
  wire                _zz_max_result_6_1;
  wire       [14:0]   _zz_max_result_6_2;
  wire       [14:0]   _zz_max_result_6_3;
  wire                _zz_min_result_6;
  wire                _zz_min_result_6_1;
  wire       [14:0]   _zz_min_result_6_2;
  wire       [14:0]   _zz_min_result_6_3;
  wire                _zz_max_result_7;
  wire                _zz_max_result_7_1;
  wire       [14:0]   _zz_max_result_7_2;
  wire       [14:0]   _zz_max_result_7_3;
  wire                _zz_min_result_7;
  wire                _zz_min_result_7_1;
  wire       [14:0]   _zz_min_result_7_2;
  wire       [14:0]   _zz_min_result_7_3;
  wire       [15:0]   masked_lanes_0;
  wire       [15:0]   masked_lanes_1;
  wire       [15:0]   masked_lanes_2;
  wire       [15:0]   masked_lanes_3;
  wire       [15:0]   masked_lanes_4;
  wire       [15:0]   masked_lanes_5;
  wire       [15:0]   masked_lanes_6;
  wire       [15:0]   masked_lanes_7;

  assign _zz__zz_when_Fp16Ops_l113_2 = {1'd0, _zz_when_Fp16Ops_l113};
  assign _zz__zz_when_Fp16Ops_l113_2_2 = _zz_when_Fp16Ops_l113_1;
  assign _zz__zz_when_Fp16Ops_l113_2_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_2_2};
  assign _zz__zz_when_Fp16Ops_l120 = ($signed(_zz__zz_when_Fp16Ops_l120_1) + $signed(_zz__zz_when_Fp16Ops_l120_9));
  assign _zz__zz_when_Fp16Ops_l120_1 = ($signed(_zz__zz_when_Fp16Ops_l120_2) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_2 = ($signed(_zz__zz_when_Fp16Ops_l120_3) + $signed(_zz__zz_when_Fp16Ops_l120_6));
  assign _zz__zz_when_Fp16Ops_l120_3 = _zz__zz_when_Fp16Ops_l120_4;
  assign _zz__zz_when_Fp16Ops_l120_5 = a_lanes_0[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_4 = {3'd0, _zz__zz_when_Fp16Ops_l120_5};
  assign _zz__zz_when_Fp16Ops_l120_6 = _zz__zz_when_Fp16Ops_l120_7;
  assign _zz__zz_when_Fp16Ops_l120_8 = b_lanes_0[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_7 = {3'd0, _zz__zz_when_Fp16Ops_l120_8};
  assign _zz__zz_when_Fp16Ops_l120_9 = _zz__zz_when_Fp16Ops_l120_10;
  assign _zz__zz_when_Fp16Ops_l120_11 = when_Fp16Ops_l100;
  assign _zz__zz_when_Fp16Ops_l120_10 = {7'd0, _zz__zz_when_Fp16Ops_l120_11};
  assign _zz__zz_when_Fp16Ops_l120_12 = _zz__zz_when_Fp16Ops_l120_13;
  assign _zz__zz_when_Fp16Ops_l120_14 = when_Fp16Ops_l113;
  assign _zz__zz_when_Fp16Ops_l120_13 = {7'd0, _zz__zz_when_Fp16Ops_l120_14};
  assign _zz__zz_scale_result_0 = _zz_when_Fp16Ops_l120[4 : 0];
  assign _zz__zz_when_Fp16Ops_l113_5 = {1'd0, _zz_when_Fp16Ops_l113_3};
  assign _zz__zz_when_Fp16Ops_l113_5_2 = _zz_when_Fp16Ops_l113_4;
  assign _zz__zz_when_Fp16Ops_l113_5_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_5_2};
  assign _zz__zz_when_Fp16Ops_l120_1_1 = ($signed(_zz__zz_when_Fp16Ops_l120_1_2) + $signed(_zz__zz_when_Fp16Ops_l120_1_10));
  assign _zz__zz_when_Fp16Ops_l120_1_2 = ($signed(_zz__zz_when_Fp16Ops_l120_1_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_1_3 = ($signed(_zz__zz_when_Fp16Ops_l120_1_4) + $signed(_zz__zz_when_Fp16Ops_l120_1_7));
  assign _zz__zz_when_Fp16Ops_l120_1_4 = _zz__zz_when_Fp16Ops_l120_1_5;
  assign _zz__zz_when_Fp16Ops_l120_1_6 = a_lanes_1[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_1_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_1_6};
  assign _zz__zz_when_Fp16Ops_l120_1_7 = _zz__zz_when_Fp16Ops_l120_1_8;
  assign _zz__zz_when_Fp16Ops_l120_1_9 = b_lanes_0[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_1_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_1_9};
  assign _zz__zz_when_Fp16Ops_l120_1_10 = _zz__zz_when_Fp16Ops_l120_1_11;
  assign _zz__zz_when_Fp16Ops_l120_1_12 = when_Fp16Ops_l100_1;
  assign _zz__zz_when_Fp16Ops_l120_1_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_1_12};
  assign _zz__zz_when_Fp16Ops_l120_1_13 = _zz__zz_when_Fp16Ops_l120_1_14;
  assign _zz__zz_when_Fp16Ops_l120_1_15 = when_Fp16Ops_l113_1;
  assign _zz__zz_when_Fp16Ops_l120_1_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_1_15};
  assign _zz__zz_scale_result_1 = _zz_when_Fp16Ops_l120_1[4 : 0];
  assign _zz__zz_when_Fp16Ops_l113_8 = {1'd0, _zz_when_Fp16Ops_l113_6};
  assign _zz__zz_when_Fp16Ops_l113_8_2 = _zz_when_Fp16Ops_l113_7;
  assign _zz__zz_when_Fp16Ops_l113_8_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_8_2};
  assign _zz__zz_when_Fp16Ops_l120_2_1 = ($signed(_zz__zz_when_Fp16Ops_l120_2_2) + $signed(_zz__zz_when_Fp16Ops_l120_2_10));
  assign _zz__zz_when_Fp16Ops_l120_2_2 = ($signed(_zz__zz_when_Fp16Ops_l120_2_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_2_3 = ($signed(_zz__zz_when_Fp16Ops_l120_2_4) + $signed(_zz__zz_when_Fp16Ops_l120_2_7));
  assign _zz__zz_when_Fp16Ops_l120_2_4 = _zz__zz_when_Fp16Ops_l120_2_5;
  assign _zz__zz_when_Fp16Ops_l120_2_6 = a_lanes_2[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_2_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_2_6};
  assign _zz__zz_when_Fp16Ops_l120_2_7 = _zz__zz_when_Fp16Ops_l120_2_8;
  assign _zz__zz_when_Fp16Ops_l120_2_9 = b_lanes_0[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_2_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_2_9};
  assign _zz__zz_when_Fp16Ops_l120_2_10 = _zz__zz_when_Fp16Ops_l120_2_11;
  assign _zz__zz_when_Fp16Ops_l120_2_12 = when_Fp16Ops_l100_2;
  assign _zz__zz_when_Fp16Ops_l120_2_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_2_12};
  assign _zz__zz_when_Fp16Ops_l120_2_13 = _zz__zz_when_Fp16Ops_l120_2_14;
  assign _zz__zz_when_Fp16Ops_l120_2_15 = when_Fp16Ops_l113_2;
  assign _zz__zz_when_Fp16Ops_l120_2_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_2_15};
  assign _zz__zz_scale_result_2 = _zz_when_Fp16Ops_l120_2[4 : 0];
  assign _zz__zz_when_Fp16Ops_l113_11 = {1'd0, _zz_when_Fp16Ops_l113_9};
  assign _zz__zz_when_Fp16Ops_l113_11_2 = _zz_when_Fp16Ops_l113_10;
  assign _zz__zz_when_Fp16Ops_l113_11_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_11_2};
  assign _zz__zz_when_Fp16Ops_l120_3_1 = ($signed(_zz__zz_when_Fp16Ops_l120_3_2) + $signed(_zz__zz_when_Fp16Ops_l120_3_10));
  assign _zz__zz_when_Fp16Ops_l120_3_2 = ($signed(_zz__zz_when_Fp16Ops_l120_3_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_3_3 = ($signed(_zz__zz_when_Fp16Ops_l120_3_4) + $signed(_zz__zz_when_Fp16Ops_l120_3_7));
  assign _zz__zz_when_Fp16Ops_l120_3_4 = _zz__zz_when_Fp16Ops_l120_3_5;
  assign _zz__zz_when_Fp16Ops_l120_3_6 = a_lanes_3[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_3_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_3_6};
  assign _zz__zz_when_Fp16Ops_l120_3_7 = _zz__zz_when_Fp16Ops_l120_3_8;
  assign _zz__zz_when_Fp16Ops_l120_3_9 = b_lanes_0[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_3_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_3_9};
  assign _zz__zz_when_Fp16Ops_l120_3_10 = _zz__zz_when_Fp16Ops_l120_3_11;
  assign _zz__zz_when_Fp16Ops_l120_3_12 = when_Fp16Ops_l100_3;
  assign _zz__zz_when_Fp16Ops_l120_3_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_3_12};
  assign _zz__zz_when_Fp16Ops_l120_3_13 = _zz__zz_when_Fp16Ops_l120_3_14;
  assign _zz__zz_when_Fp16Ops_l120_3_15 = when_Fp16Ops_l113_3;
  assign _zz__zz_when_Fp16Ops_l120_3_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_3_15};
  assign _zz__zz_scale_result_3 = _zz_when_Fp16Ops_l120_3[4 : 0];
  assign _zz__zz_when_Fp16Ops_l113_14 = {1'd0, _zz_when_Fp16Ops_l113_12};
  assign _zz__zz_when_Fp16Ops_l113_14_2 = _zz_when_Fp16Ops_l113_13;
  assign _zz__zz_when_Fp16Ops_l113_14_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_14_2};
  assign _zz__zz_when_Fp16Ops_l120_4_1 = ($signed(_zz__zz_when_Fp16Ops_l120_4_2) + $signed(_zz__zz_when_Fp16Ops_l120_4_10));
  assign _zz__zz_when_Fp16Ops_l120_4_2 = ($signed(_zz__zz_when_Fp16Ops_l120_4_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_4_3 = ($signed(_zz__zz_when_Fp16Ops_l120_4_4) + $signed(_zz__zz_when_Fp16Ops_l120_4_7));
  assign _zz__zz_when_Fp16Ops_l120_4_4 = _zz__zz_when_Fp16Ops_l120_4_5;
  assign _zz__zz_when_Fp16Ops_l120_4_6 = a_lanes_4[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_4_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_4_6};
  assign _zz__zz_when_Fp16Ops_l120_4_7 = _zz__zz_when_Fp16Ops_l120_4_8;
  assign _zz__zz_when_Fp16Ops_l120_4_9 = b_lanes_0[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_4_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_4_9};
  assign _zz__zz_when_Fp16Ops_l120_4_10 = _zz__zz_when_Fp16Ops_l120_4_11;
  assign _zz__zz_when_Fp16Ops_l120_4_12 = when_Fp16Ops_l100_4;
  assign _zz__zz_when_Fp16Ops_l120_4_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_4_12};
  assign _zz__zz_when_Fp16Ops_l120_4_13 = _zz__zz_when_Fp16Ops_l120_4_14;
  assign _zz__zz_when_Fp16Ops_l120_4_15 = when_Fp16Ops_l113_4;
  assign _zz__zz_when_Fp16Ops_l120_4_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_4_15};
  assign _zz__zz_scale_result_4 = _zz_when_Fp16Ops_l120_4[4 : 0];
  assign _zz__zz_when_Fp16Ops_l113_17 = {1'd0, _zz_when_Fp16Ops_l113_15};
  assign _zz__zz_when_Fp16Ops_l113_17_2 = _zz_when_Fp16Ops_l113_16;
  assign _zz__zz_when_Fp16Ops_l113_17_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_17_2};
  assign _zz__zz_when_Fp16Ops_l120_5_1 = ($signed(_zz__zz_when_Fp16Ops_l120_5_2) + $signed(_zz__zz_when_Fp16Ops_l120_5_10));
  assign _zz__zz_when_Fp16Ops_l120_5_2 = ($signed(_zz__zz_when_Fp16Ops_l120_5_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_5_3 = ($signed(_zz__zz_when_Fp16Ops_l120_5_4) + $signed(_zz__zz_when_Fp16Ops_l120_5_7));
  assign _zz__zz_when_Fp16Ops_l120_5_4 = _zz__zz_when_Fp16Ops_l120_5_5;
  assign _zz__zz_when_Fp16Ops_l120_5_6 = a_lanes_5[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_5_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_5_6};
  assign _zz__zz_when_Fp16Ops_l120_5_7 = _zz__zz_when_Fp16Ops_l120_5_8;
  assign _zz__zz_when_Fp16Ops_l120_5_9 = b_lanes_0[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_5_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_5_9};
  assign _zz__zz_when_Fp16Ops_l120_5_10 = _zz__zz_when_Fp16Ops_l120_5_11;
  assign _zz__zz_when_Fp16Ops_l120_5_12 = when_Fp16Ops_l100_5;
  assign _zz__zz_when_Fp16Ops_l120_5_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_5_12};
  assign _zz__zz_when_Fp16Ops_l120_5_13 = _zz__zz_when_Fp16Ops_l120_5_14;
  assign _zz__zz_when_Fp16Ops_l120_5_15 = when_Fp16Ops_l113_5;
  assign _zz__zz_when_Fp16Ops_l120_5_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_5_15};
  assign _zz__zz_scale_result_5 = _zz_when_Fp16Ops_l120_5[4 : 0];
  assign _zz__zz_when_Fp16Ops_l113_20 = {1'd0, _zz_when_Fp16Ops_l113_18};
  assign _zz__zz_when_Fp16Ops_l113_20_2 = _zz_when_Fp16Ops_l113_19;
  assign _zz__zz_when_Fp16Ops_l113_20_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_20_2};
  assign _zz__zz_when_Fp16Ops_l120_6_1 = ($signed(_zz__zz_when_Fp16Ops_l120_6_2) + $signed(_zz__zz_when_Fp16Ops_l120_6_10));
  assign _zz__zz_when_Fp16Ops_l120_6_2 = ($signed(_zz__zz_when_Fp16Ops_l120_6_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_6_3 = ($signed(_zz__zz_when_Fp16Ops_l120_6_4) + $signed(_zz__zz_when_Fp16Ops_l120_6_7));
  assign _zz__zz_when_Fp16Ops_l120_6_4 = _zz__zz_when_Fp16Ops_l120_6_5;
  assign _zz__zz_when_Fp16Ops_l120_6_6 = a_lanes_6[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_6_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_6_6};
  assign _zz__zz_when_Fp16Ops_l120_6_7 = _zz__zz_when_Fp16Ops_l120_6_8;
  assign _zz__zz_when_Fp16Ops_l120_6_9 = b_lanes_0[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_6_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_6_9};
  assign _zz__zz_when_Fp16Ops_l120_6_10 = _zz__zz_when_Fp16Ops_l120_6_11;
  assign _zz__zz_when_Fp16Ops_l120_6_12 = when_Fp16Ops_l100_6;
  assign _zz__zz_when_Fp16Ops_l120_6_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_6_12};
  assign _zz__zz_when_Fp16Ops_l120_6_13 = _zz__zz_when_Fp16Ops_l120_6_14;
  assign _zz__zz_when_Fp16Ops_l120_6_15 = when_Fp16Ops_l113_6;
  assign _zz__zz_when_Fp16Ops_l120_6_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_6_15};
  assign _zz__zz_scale_result_6 = _zz_when_Fp16Ops_l120_6[4 : 0];
  assign _zz__zz_when_Fp16Ops_l113_23 = {1'd0, _zz_when_Fp16Ops_l113_21};
  assign _zz__zz_when_Fp16Ops_l113_23_2 = _zz_when_Fp16Ops_l113_22;
  assign _zz__zz_when_Fp16Ops_l113_23_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_23_2};
  assign _zz__zz_when_Fp16Ops_l120_7_1 = ($signed(_zz__zz_when_Fp16Ops_l120_7_2) + $signed(_zz__zz_when_Fp16Ops_l120_7_10));
  assign _zz__zz_when_Fp16Ops_l120_7_2 = ($signed(_zz__zz_when_Fp16Ops_l120_7_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_7_3 = ($signed(_zz__zz_when_Fp16Ops_l120_7_4) + $signed(_zz__zz_when_Fp16Ops_l120_7_7));
  assign _zz__zz_when_Fp16Ops_l120_7_4 = _zz__zz_when_Fp16Ops_l120_7_5;
  assign _zz__zz_when_Fp16Ops_l120_7_6 = a_lanes_7[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_7_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_7_6};
  assign _zz__zz_when_Fp16Ops_l120_7_7 = _zz__zz_when_Fp16Ops_l120_7_8;
  assign _zz__zz_when_Fp16Ops_l120_7_9 = b_lanes_0[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_7_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_7_9};
  assign _zz__zz_when_Fp16Ops_l120_7_10 = _zz__zz_when_Fp16Ops_l120_7_11;
  assign _zz__zz_when_Fp16Ops_l120_7_12 = when_Fp16Ops_l100_7;
  assign _zz__zz_when_Fp16Ops_l120_7_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_7_12};
  assign _zz__zz_when_Fp16Ops_l120_7_13 = _zz__zz_when_Fp16Ops_l120_7_14;
  assign _zz__zz_when_Fp16Ops_l120_7_15 = when_Fp16Ops_l113_7;
  assign _zz__zz_when_Fp16Ops_l120_7_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_7_15};
  assign _zz__zz_scale_result_7 = _zz_when_Fp16Ops_l120_7[4 : 0];
  assign _zz_switch_VecAlu_l178 = ((~ _zz_when_VecAlu_l159) + 4'b0001);
  assign _zz_switch_VecAlu_l178_1 = ((~ _zz_when_VecAlu_l159_1) + 4'b0001);
  assign _zz_switch_VecAlu_l178_2 = ((~ _zz_when_VecAlu_l159_2) + 4'b0001);
  assign _zz_switch_VecAlu_l178_3 = ((~ _zz_when_VecAlu_l159_3) + 4'b0001);
  assign _zz_switch_VecAlu_l178_4 = ((~ _zz_when_VecAlu_l159_4) + 4'b0001);
  assign _zz_switch_VecAlu_l178_5 = ((~ _zz_when_VecAlu_l159_5) + 4'b0001);
  assign _zz_switch_VecAlu_l178_6 = ((~ _zz_when_VecAlu_l159_6) + 4'b0001);
  assign _zz_switch_VecAlu_l178_7 = ((~ _zz_when_VecAlu_l159_7) + 4'b0001);
  assign _zz__zz_cast_f16_i4_result_0_4 = _zz__zz_cast_f16_i4_result_0_4_1;
  assign _zz__zz_cast_f16_i4_result_0_4_1 = {12'd0, _zz_cast_f16_i4_result_0_1};
  assign _zz__zz_cast_f16_i4_result_0_4_2 = {12'd0, _zz_cast_f16_i4_result_0_1};
  assign _zz__zz_cast_f16_i4_result_1_4 = _zz__zz_cast_f16_i4_result_1_4_1;
  assign _zz__zz_cast_f16_i4_result_1_4_1 = {12'd0, _zz_cast_f16_i4_result_1_1};
  assign _zz__zz_cast_f16_i4_result_1_4_2 = {12'd0, _zz_cast_f16_i4_result_1_1};
  assign _zz__zz_cast_f16_i4_result_2_4 = _zz__zz_cast_f16_i4_result_2_4_1;
  assign _zz__zz_cast_f16_i4_result_2_4_1 = {12'd0, _zz_cast_f16_i4_result_2_1};
  assign _zz__zz_cast_f16_i4_result_2_4_2 = {12'd0, _zz_cast_f16_i4_result_2_1};
  assign _zz__zz_cast_f16_i4_result_3_4 = _zz__zz_cast_f16_i4_result_3_4_1;
  assign _zz__zz_cast_f16_i4_result_3_4_1 = {12'd0, _zz_cast_f16_i4_result_3_1};
  assign _zz__zz_cast_f16_i4_result_3_4_2 = {12'd0, _zz_cast_f16_i4_result_3_1};
  assign _zz__zz_cast_f16_i4_result_4_4 = _zz__zz_cast_f16_i4_result_4_4_1;
  assign _zz__zz_cast_f16_i4_result_4_4_1 = {12'd0, _zz_cast_f16_i4_result_4_1};
  assign _zz__zz_cast_f16_i4_result_4_4_2 = {12'd0, _zz_cast_f16_i4_result_4_1};
  assign _zz__zz_cast_f16_i4_result_5_4 = _zz__zz_cast_f16_i4_result_5_4_1;
  assign _zz__zz_cast_f16_i4_result_5_4_1 = {12'd0, _zz_cast_f16_i4_result_5_1};
  assign _zz__zz_cast_f16_i4_result_5_4_2 = {12'd0, _zz_cast_f16_i4_result_5_1};
  assign _zz__zz_cast_f16_i4_result_6_4 = _zz__zz_cast_f16_i4_result_6_4_1;
  assign _zz__zz_cast_f16_i4_result_6_4_1 = {12'd0, _zz_cast_f16_i4_result_6_1};
  assign _zz__zz_cast_f16_i4_result_6_4_2 = {12'd0, _zz_cast_f16_i4_result_6_1};
  assign _zz__zz_cast_f16_i4_result_7_4 = _zz__zz_cast_f16_i4_result_7_4_1;
  assign _zz__zz_cast_f16_i4_result_7_4_1 = {12'd0, _zz_cast_f16_i4_result_7_1};
  assign _zz__zz_cast_f16_i4_result_7_4_2 = {12'd0, _zz_cast_f16_i4_result_7_1};
  assign _zz__zz_when_Fp16Ops_l222_2 = {1'd0, _zz_when_Fp16Ops_l222};
  assign _zz__zz_when_Fp16Ops_l222_2_1 = {1'd0, _zz_when_Fp16Ops_l222_1};
  assign _zz__zz_when_Fp16Ops_l222_2_2 = {1'd0, _zz_when_Fp16Ops_l222};
  assign _zz__zz_when_Fp16Ops_l222_2_3 = {1'd0, _zz_when_Fp16Ops_l222_1};
  assign _zz__zz_when_Fp16Ops_l288_1_1 = _zz_when_Fp16Ops_l288[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_1 = {1'd0, _zz__zz_when_Fp16Ops_l288_1_1};
  assign _zz__zz_when_Fp16Ops_l288_1_3 = _zz_when_Fp16Ops_l288[1];
  assign _zz__zz_when_Fp16Ops_l288_1_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_1_3};
  assign _zz__zz_when_Fp16Ops_l294 = ($signed(_zz__zz_when_Fp16Ops_l294_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l294_1 = ($signed(_zz__zz_when_Fp16Ops_l294_2) + $signed(_zz__zz_when_Fp16Ops_l294_4));
  assign _zz__zz_when_Fp16Ops_l294_2 = _zz__zz_when_Fp16Ops_l294_3;
  assign _zz__zz_when_Fp16Ops_l294_3 = {3'd0, _zz_when_Fp16Ops_l203_2};
  assign _zz__zz_when_Fp16Ops_l294_4 = _zz__zz_when_Fp16Ops_l294_5;
  assign _zz__zz_when_Fp16Ops_l294_5 = {4'd0, switch_Fp16Ops_l262};
  assign _zz__zz_when_Fp16Ops_l294_6 = _zz__zz_when_Fp16Ops_l294_7;
  assign _zz__zz_when_Fp16Ops_l294_8 = when_Fp16Ops_l288;
  assign _zz__zz_when_Fp16Ops_l294_7 = {7'd0, _zz__zz_when_Fp16Ops_l294_8};
  assign _zz__zz_add_result_0 = _zz_when_Fp16Ops_l294[4 : 0];
  assign _zz__zz_when_Fp16Ops_l222_5 = {1'd0, _zz_when_Fp16Ops_l222_3};
  assign _zz__zz_when_Fp16Ops_l222_5_1 = {1'd0, _zz_when_Fp16Ops_l222_4};
  assign _zz__zz_when_Fp16Ops_l222_5_2 = {1'd0, _zz_when_Fp16Ops_l222_3};
  assign _zz__zz_when_Fp16Ops_l222_5_3 = {1'd0, _zz_when_Fp16Ops_l222_4};
  assign _zz__zz_when_Fp16Ops_l288_3_1 = _zz_when_Fp16Ops_l288_2[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_3 = {1'd0, _zz__zz_when_Fp16Ops_l288_3_1};
  assign _zz__zz_when_Fp16Ops_l288_3_3 = _zz_when_Fp16Ops_l288_2[1];
  assign _zz__zz_when_Fp16Ops_l288_3_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_3_3};
  assign _zz__zz_when_Fp16Ops_l294_1_1 = ($signed(_zz__zz_when_Fp16Ops_l294_1_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l294_1_2 = ($signed(_zz__zz_when_Fp16Ops_l294_1_3) + $signed(_zz__zz_when_Fp16Ops_l294_1_5));
  assign _zz__zz_when_Fp16Ops_l294_1_3 = _zz__zz_when_Fp16Ops_l294_1_4;
  assign _zz__zz_when_Fp16Ops_l294_1_4 = {3'd0, _zz_when_Fp16Ops_l203_6};
  assign _zz__zz_when_Fp16Ops_l294_1_5 = _zz__zz_when_Fp16Ops_l294_1_6;
  assign _zz__zz_when_Fp16Ops_l294_1_6 = {4'd0, switch_Fp16Ops_l262_1};
  assign _zz__zz_when_Fp16Ops_l294_1_7 = _zz__zz_when_Fp16Ops_l294_1_8;
  assign _zz__zz_when_Fp16Ops_l294_1_9 = when_Fp16Ops_l288_1;
  assign _zz__zz_when_Fp16Ops_l294_1_8 = {7'd0, _zz__zz_when_Fp16Ops_l294_1_9};
  assign _zz__zz_sub_result_0 = _zz_when_Fp16Ops_l294_1[4 : 0];
  assign _zz__zz_when_Fp16Ops_l113_26 = {1'd0, _zz_when_Fp16Ops_l113_24};
  assign _zz__zz_when_Fp16Ops_l113_26_2 = _zz_when_Fp16Ops_l113_25;
  assign _zz__zz_when_Fp16Ops_l113_26_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_26_2};
  assign _zz__zz_when_Fp16Ops_l120_8_1 = ($signed(_zz__zz_when_Fp16Ops_l120_8_2) + $signed(_zz__zz_when_Fp16Ops_l120_8_10));
  assign _zz__zz_when_Fp16Ops_l120_8_2 = ($signed(_zz__zz_when_Fp16Ops_l120_8_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_8_3 = ($signed(_zz__zz_when_Fp16Ops_l120_8_4) + $signed(_zz__zz_when_Fp16Ops_l120_8_7));
  assign _zz__zz_when_Fp16Ops_l120_8_4 = _zz__zz_when_Fp16Ops_l120_8_5;
  assign _zz__zz_when_Fp16Ops_l120_8_6 = a_lanes_0[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_8_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_8_6};
  assign _zz__zz_when_Fp16Ops_l120_8_7 = _zz__zz_when_Fp16Ops_l120_8_8;
  assign _zz__zz_when_Fp16Ops_l120_8_9 = b_lanes_0[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_8_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_8_9};
  assign _zz__zz_when_Fp16Ops_l120_8_10 = _zz__zz_when_Fp16Ops_l120_8_11;
  assign _zz__zz_when_Fp16Ops_l120_8_12 = when_Fp16Ops_l100_8;
  assign _zz__zz_when_Fp16Ops_l120_8_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_8_12};
  assign _zz__zz_when_Fp16Ops_l120_8_13 = _zz__zz_when_Fp16Ops_l120_8_14;
  assign _zz__zz_when_Fp16Ops_l120_8_15 = when_Fp16Ops_l113_8;
  assign _zz__zz_when_Fp16Ops_l120_8_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_8_15};
  assign _zz__zz_mul_result_0 = _zz_when_Fp16Ops_l120_8[4 : 0];
  assign _zz__zz_when_Fp16Ops_l222_8 = {1'd0, _zz_when_Fp16Ops_l222_6};
  assign _zz__zz_when_Fp16Ops_l222_8_1 = {1'd0, _zz_when_Fp16Ops_l222_7};
  assign _zz__zz_when_Fp16Ops_l222_8_2 = {1'd0, _zz_when_Fp16Ops_l222_6};
  assign _zz__zz_when_Fp16Ops_l222_8_3 = {1'd0, _zz_when_Fp16Ops_l222_7};
  assign _zz__zz_when_Fp16Ops_l288_5_1 = _zz_when_Fp16Ops_l288_4[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_5 = {1'd0, _zz__zz_when_Fp16Ops_l288_5_1};
  assign _zz__zz_when_Fp16Ops_l288_5_3 = _zz_when_Fp16Ops_l288_4[1];
  assign _zz__zz_when_Fp16Ops_l288_5_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_5_3};
  assign _zz__zz_when_Fp16Ops_l294_2_1 = ($signed(_zz__zz_when_Fp16Ops_l294_2_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l294_2_2 = ($signed(_zz__zz_when_Fp16Ops_l294_2_3) + $signed(_zz__zz_when_Fp16Ops_l294_2_5));
  assign _zz__zz_when_Fp16Ops_l294_2_3 = _zz__zz_when_Fp16Ops_l294_2_4;
  assign _zz__zz_when_Fp16Ops_l294_2_4 = {3'd0, _zz_when_Fp16Ops_l203_10};
  assign _zz__zz_when_Fp16Ops_l294_2_5 = _zz__zz_when_Fp16Ops_l294_2_6;
  assign _zz__zz_when_Fp16Ops_l294_2_6 = {4'd0, switch_Fp16Ops_l262_2};
  assign _zz__zz_when_Fp16Ops_l294_2_7 = _zz__zz_when_Fp16Ops_l294_2_8;
  assign _zz__zz_when_Fp16Ops_l294_2_9 = when_Fp16Ops_l288_2;
  assign _zz__zz_when_Fp16Ops_l294_2_8 = {7'd0, _zz__zz_when_Fp16Ops_l294_2_9};
  assign _zz__zz_add_result_1 = _zz_when_Fp16Ops_l294_2[4 : 0];
  assign _zz__zz_when_Fp16Ops_l222_11 = {1'd0, _zz_when_Fp16Ops_l222_9};
  assign _zz__zz_when_Fp16Ops_l222_11_1 = {1'd0, _zz_when_Fp16Ops_l222_10};
  assign _zz__zz_when_Fp16Ops_l222_11_2 = {1'd0, _zz_when_Fp16Ops_l222_9};
  assign _zz__zz_when_Fp16Ops_l222_11_3 = {1'd0, _zz_when_Fp16Ops_l222_10};
  assign _zz__zz_when_Fp16Ops_l288_7_1 = _zz_when_Fp16Ops_l288_6[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_7 = {1'd0, _zz__zz_when_Fp16Ops_l288_7_1};
  assign _zz__zz_when_Fp16Ops_l288_7_3 = _zz_when_Fp16Ops_l288_6[1];
  assign _zz__zz_when_Fp16Ops_l288_7_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_7_3};
  assign _zz__zz_when_Fp16Ops_l294_3_1 = ($signed(_zz__zz_when_Fp16Ops_l294_3_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l294_3_2 = ($signed(_zz__zz_when_Fp16Ops_l294_3_3) + $signed(_zz__zz_when_Fp16Ops_l294_3_5));
  assign _zz__zz_when_Fp16Ops_l294_3_3 = _zz__zz_when_Fp16Ops_l294_3_4;
  assign _zz__zz_when_Fp16Ops_l294_3_4 = {3'd0, _zz_when_Fp16Ops_l203_14};
  assign _zz__zz_when_Fp16Ops_l294_3_5 = _zz__zz_when_Fp16Ops_l294_3_6;
  assign _zz__zz_when_Fp16Ops_l294_3_6 = {4'd0, switch_Fp16Ops_l262_3};
  assign _zz__zz_when_Fp16Ops_l294_3_7 = _zz__zz_when_Fp16Ops_l294_3_8;
  assign _zz__zz_when_Fp16Ops_l294_3_9 = when_Fp16Ops_l288_3;
  assign _zz__zz_when_Fp16Ops_l294_3_8 = {7'd0, _zz__zz_when_Fp16Ops_l294_3_9};
  assign _zz__zz_sub_result_1 = _zz_when_Fp16Ops_l294_3[4 : 0];
  assign _zz__zz_when_Fp16Ops_l113_29 = {1'd0, _zz_when_Fp16Ops_l113_27};
  assign _zz__zz_when_Fp16Ops_l113_29_2 = _zz_when_Fp16Ops_l113_28;
  assign _zz__zz_when_Fp16Ops_l113_29_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_29_2};
  assign _zz__zz_when_Fp16Ops_l120_9_1 = ($signed(_zz__zz_when_Fp16Ops_l120_9_2) + $signed(_zz__zz_when_Fp16Ops_l120_9_10));
  assign _zz__zz_when_Fp16Ops_l120_9_2 = ($signed(_zz__zz_when_Fp16Ops_l120_9_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_9_3 = ($signed(_zz__zz_when_Fp16Ops_l120_9_4) + $signed(_zz__zz_when_Fp16Ops_l120_9_7));
  assign _zz__zz_when_Fp16Ops_l120_9_4 = _zz__zz_when_Fp16Ops_l120_9_5;
  assign _zz__zz_when_Fp16Ops_l120_9_6 = a_lanes_1[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_9_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_9_6};
  assign _zz__zz_when_Fp16Ops_l120_9_7 = _zz__zz_when_Fp16Ops_l120_9_8;
  assign _zz__zz_when_Fp16Ops_l120_9_9 = b_lanes_1[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_9_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_9_9};
  assign _zz__zz_when_Fp16Ops_l120_9_10 = _zz__zz_when_Fp16Ops_l120_9_11;
  assign _zz__zz_when_Fp16Ops_l120_9_12 = when_Fp16Ops_l100_9;
  assign _zz__zz_when_Fp16Ops_l120_9_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_9_12};
  assign _zz__zz_when_Fp16Ops_l120_9_13 = _zz__zz_when_Fp16Ops_l120_9_14;
  assign _zz__zz_when_Fp16Ops_l120_9_15 = when_Fp16Ops_l113_9;
  assign _zz__zz_when_Fp16Ops_l120_9_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_9_15};
  assign _zz__zz_mul_result_1 = _zz_when_Fp16Ops_l120_9[4 : 0];
  assign _zz__zz_when_Fp16Ops_l222_14 = {1'd0, _zz_when_Fp16Ops_l222_12};
  assign _zz__zz_when_Fp16Ops_l222_14_1 = {1'd0, _zz_when_Fp16Ops_l222_13};
  assign _zz__zz_when_Fp16Ops_l222_14_2 = {1'd0, _zz_when_Fp16Ops_l222_12};
  assign _zz__zz_when_Fp16Ops_l222_14_3 = {1'd0, _zz_when_Fp16Ops_l222_13};
  assign _zz__zz_when_Fp16Ops_l288_9_1 = _zz_when_Fp16Ops_l288_8[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_9 = {1'd0, _zz__zz_when_Fp16Ops_l288_9_1};
  assign _zz__zz_when_Fp16Ops_l288_9_3 = _zz_when_Fp16Ops_l288_8[1];
  assign _zz__zz_when_Fp16Ops_l288_9_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_9_3};
  assign _zz__zz_when_Fp16Ops_l294_4_1 = ($signed(_zz__zz_when_Fp16Ops_l294_4_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l294_4_2 = ($signed(_zz__zz_when_Fp16Ops_l294_4_3) + $signed(_zz__zz_when_Fp16Ops_l294_4_5));
  assign _zz__zz_when_Fp16Ops_l294_4_3 = _zz__zz_when_Fp16Ops_l294_4_4;
  assign _zz__zz_when_Fp16Ops_l294_4_4 = {3'd0, _zz_when_Fp16Ops_l203_18};
  assign _zz__zz_when_Fp16Ops_l294_4_5 = _zz__zz_when_Fp16Ops_l294_4_6;
  assign _zz__zz_when_Fp16Ops_l294_4_6 = {4'd0, switch_Fp16Ops_l262_4};
  assign _zz__zz_when_Fp16Ops_l294_4_7 = _zz__zz_when_Fp16Ops_l294_4_8;
  assign _zz__zz_when_Fp16Ops_l294_4_9 = when_Fp16Ops_l288_4;
  assign _zz__zz_when_Fp16Ops_l294_4_8 = {7'd0, _zz__zz_when_Fp16Ops_l294_4_9};
  assign _zz__zz_add_result_2 = _zz_when_Fp16Ops_l294_4[4 : 0];
  assign _zz__zz_when_Fp16Ops_l222_17 = {1'd0, _zz_when_Fp16Ops_l222_15};
  assign _zz__zz_when_Fp16Ops_l222_17_1 = {1'd0, _zz_when_Fp16Ops_l222_16};
  assign _zz__zz_when_Fp16Ops_l222_17_2 = {1'd0, _zz_when_Fp16Ops_l222_15};
  assign _zz__zz_when_Fp16Ops_l222_17_3 = {1'd0, _zz_when_Fp16Ops_l222_16};
  assign _zz__zz_when_Fp16Ops_l288_11_1 = _zz_when_Fp16Ops_l288_10[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_11 = {1'd0, _zz__zz_when_Fp16Ops_l288_11_1};
  assign _zz__zz_when_Fp16Ops_l288_11_3 = _zz_when_Fp16Ops_l288_10[1];
  assign _zz__zz_when_Fp16Ops_l288_11_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_11_3};
  assign _zz__zz_when_Fp16Ops_l294_5_1 = ($signed(_zz__zz_when_Fp16Ops_l294_5_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l294_5_2 = ($signed(_zz__zz_when_Fp16Ops_l294_5_3) + $signed(_zz__zz_when_Fp16Ops_l294_5_5));
  assign _zz__zz_when_Fp16Ops_l294_5_3 = _zz__zz_when_Fp16Ops_l294_5_4;
  assign _zz__zz_when_Fp16Ops_l294_5_4 = {3'd0, _zz_when_Fp16Ops_l203_22};
  assign _zz__zz_when_Fp16Ops_l294_5_5 = _zz__zz_when_Fp16Ops_l294_5_6;
  assign _zz__zz_when_Fp16Ops_l294_5_6 = {4'd0, switch_Fp16Ops_l262_5};
  assign _zz__zz_when_Fp16Ops_l294_5_7 = _zz__zz_when_Fp16Ops_l294_5_8;
  assign _zz__zz_when_Fp16Ops_l294_5_9 = when_Fp16Ops_l288_5;
  assign _zz__zz_when_Fp16Ops_l294_5_8 = {7'd0, _zz__zz_when_Fp16Ops_l294_5_9};
  assign _zz__zz_sub_result_2 = _zz_when_Fp16Ops_l294_5[4 : 0];
  assign _zz__zz_when_Fp16Ops_l113_32 = {1'd0, _zz_when_Fp16Ops_l113_30};
  assign _zz__zz_when_Fp16Ops_l113_32_2 = _zz_when_Fp16Ops_l113_31;
  assign _zz__zz_when_Fp16Ops_l113_32_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_32_2};
  assign _zz__zz_when_Fp16Ops_l120_10_1 = ($signed(_zz__zz_when_Fp16Ops_l120_10_2) + $signed(_zz__zz_when_Fp16Ops_l120_10_10));
  assign _zz__zz_when_Fp16Ops_l120_10_2 = ($signed(_zz__zz_when_Fp16Ops_l120_10_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_10_3 = ($signed(_zz__zz_when_Fp16Ops_l120_10_4) + $signed(_zz__zz_when_Fp16Ops_l120_10_7));
  assign _zz__zz_when_Fp16Ops_l120_10_4 = _zz__zz_when_Fp16Ops_l120_10_5;
  assign _zz__zz_when_Fp16Ops_l120_10_6 = a_lanes_2[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_10_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_10_6};
  assign _zz__zz_when_Fp16Ops_l120_10_7 = _zz__zz_when_Fp16Ops_l120_10_8;
  assign _zz__zz_when_Fp16Ops_l120_10_9 = b_lanes_2[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_10_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_10_9};
  assign _zz__zz_when_Fp16Ops_l120_10_10 = _zz__zz_when_Fp16Ops_l120_10_11;
  assign _zz__zz_when_Fp16Ops_l120_10_12 = when_Fp16Ops_l100_10;
  assign _zz__zz_when_Fp16Ops_l120_10_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_10_12};
  assign _zz__zz_when_Fp16Ops_l120_10_13 = _zz__zz_when_Fp16Ops_l120_10_14;
  assign _zz__zz_when_Fp16Ops_l120_10_15 = when_Fp16Ops_l113_10;
  assign _zz__zz_when_Fp16Ops_l120_10_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_10_15};
  assign _zz__zz_mul_result_2 = _zz_when_Fp16Ops_l120_10[4 : 0];
  assign _zz__zz_when_Fp16Ops_l222_20 = {1'd0, _zz_when_Fp16Ops_l222_18};
  assign _zz__zz_when_Fp16Ops_l222_20_1 = {1'd0, _zz_when_Fp16Ops_l222_19};
  assign _zz__zz_when_Fp16Ops_l222_20_2 = {1'd0, _zz_when_Fp16Ops_l222_18};
  assign _zz__zz_when_Fp16Ops_l222_20_3 = {1'd0, _zz_when_Fp16Ops_l222_19};
  assign _zz__zz_when_Fp16Ops_l288_13_1 = _zz_when_Fp16Ops_l288_12[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_13 = {1'd0, _zz__zz_when_Fp16Ops_l288_13_1};
  assign _zz__zz_when_Fp16Ops_l288_13_3 = _zz_when_Fp16Ops_l288_12[1];
  assign _zz__zz_when_Fp16Ops_l288_13_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_13_3};
  assign _zz__zz_when_Fp16Ops_l294_6_1 = ($signed(_zz__zz_when_Fp16Ops_l294_6_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l294_6_2 = ($signed(_zz__zz_when_Fp16Ops_l294_6_3) + $signed(_zz__zz_when_Fp16Ops_l294_6_5));
  assign _zz__zz_when_Fp16Ops_l294_6_3 = _zz__zz_when_Fp16Ops_l294_6_4;
  assign _zz__zz_when_Fp16Ops_l294_6_4 = {3'd0, _zz_when_Fp16Ops_l203_26};
  assign _zz__zz_when_Fp16Ops_l294_6_5 = _zz__zz_when_Fp16Ops_l294_6_6;
  assign _zz__zz_when_Fp16Ops_l294_6_6 = {4'd0, switch_Fp16Ops_l262_6};
  assign _zz__zz_when_Fp16Ops_l294_6_7 = _zz__zz_when_Fp16Ops_l294_6_8;
  assign _zz__zz_when_Fp16Ops_l294_6_9 = when_Fp16Ops_l288_6;
  assign _zz__zz_when_Fp16Ops_l294_6_8 = {7'd0, _zz__zz_when_Fp16Ops_l294_6_9};
  assign _zz__zz_add_result_3 = _zz_when_Fp16Ops_l294_6[4 : 0];
  assign _zz__zz_when_Fp16Ops_l222_23 = {1'd0, _zz_when_Fp16Ops_l222_21};
  assign _zz__zz_when_Fp16Ops_l222_23_1 = {1'd0, _zz_when_Fp16Ops_l222_22};
  assign _zz__zz_when_Fp16Ops_l222_23_2 = {1'd0, _zz_when_Fp16Ops_l222_21};
  assign _zz__zz_when_Fp16Ops_l222_23_3 = {1'd0, _zz_when_Fp16Ops_l222_22};
  assign _zz__zz_when_Fp16Ops_l288_15_1 = _zz_when_Fp16Ops_l288_14[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_15 = {1'd0, _zz__zz_when_Fp16Ops_l288_15_1};
  assign _zz__zz_when_Fp16Ops_l288_15_3 = _zz_when_Fp16Ops_l288_14[1];
  assign _zz__zz_when_Fp16Ops_l288_15_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_15_3};
  assign _zz__zz_when_Fp16Ops_l294_7_1 = ($signed(_zz__zz_when_Fp16Ops_l294_7_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l294_7_2 = ($signed(_zz__zz_when_Fp16Ops_l294_7_3) + $signed(_zz__zz_when_Fp16Ops_l294_7_5));
  assign _zz__zz_when_Fp16Ops_l294_7_3 = _zz__zz_when_Fp16Ops_l294_7_4;
  assign _zz__zz_when_Fp16Ops_l294_7_4 = {3'd0, _zz_when_Fp16Ops_l203_30};
  assign _zz__zz_when_Fp16Ops_l294_7_5 = _zz__zz_when_Fp16Ops_l294_7_6;
  assign _zz__zz_when_Fp16Ops_l294_7_6 = {4'd0, switch_Fp16Ops_l262_7};
  assign _zz__zz_when_Fp16Ops_l294_7_7 = _zz__zz_when_Fp16Ops_l294_7_8;
  assign _zz__zz_when_Fp16Ops_l294_7_9 = when_Fp16Ops_l288_7;
  assign _zz__zz_when_Fp16Ops_l294_7_8 = {7'd0, _zz__zz_when_Fp16Ops_l294_7_9};
  assign _zz__zz_sub_result_3 = _zz_when_Fp16Ops_l294_7[4 : 0];
  assign _zz__zz_when_Fp16Ops_l113_35 = {1'd0, _zz_when_Fp16Ops_l113_33};
  assign _zz__zz_when_Fp16Ops_l113_35_2 = _zz_when_Fp16Ops_l113_34;
  assign _zz__zz_when_Fp16Ops_l113_35_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_35_2};
  assign _zz__zz_when_Fp16Ops_l120_11_1 = ($signed(_zz__zz_when_Fp16Ops_l120_11_2) + $signed(_zz__zz_when_Fp16Ops_l120_11_10));
  assign _zz__zz_when_Fp16Ops_l120_11_2 = ($signed(_zz__zz_when_Fp16Ops_l120_11_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_11_3 = ($signed(_zz__zz_when_Fp16Ops_l120_11_4) + $signed(_zz__zz_when_Fp16Ops_l120_11_7));
  assign _zz__zz_when_Fp16Ops_l120_11_4 = _zz__zz_when_Fp16Ops_l120_11_5;
  assign _zz__zz_when_Fp16Ops_l120_11_6 = a_lanes_3[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_11_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_11_6};
  assign _zz__zz_when_Fp16Ops_l120_11_7 = _zz__zz_when_Fp16Ops_l120_11_8;
  assign _zz__zz_when_Fp16Ops_l120_11_9 = b_lanes_3[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_11_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_11_9};
  assign _zz__zz_when_Fp16Ops_l120_11_10 = _zz__zz_when_Fp16Ops_l120_11_11;
  assign _zz__zz_when_Fp16Ops_l120_11_12 = when_Fp16Ops_l100_11;
  assign _zz__zz_when_Fp16Ops_l120_11_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_11_12};
  assign _zz__zz_when_Fp16Ops_l120_11_13 = _zz__zz_when_Fp16Ops_l120_11_14;
  assign _zz__zz_when_Fp16Ops_l120_11_15 = when_Fp16Ops_l113_11;
  assign _zz__zz_when_Fp16Ops_l120_11_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_11_15};
  assign _zz__zz_mul_result_3 = _zz_when_Fp16Ops_l120_11[4 : 0];
  assign _zz__zz_when_Fp16Ops_l222_26 = {1'd0, _zz_when_Fp16Ops_l222_24};
  assign _zz__zz_when_Fp16Ops_l222_26_1 = {1'd0, _zz_when_Fp16Ops_l222_25};
  assign _zz__zz_when_Fp16Ops_l222_26_2 = {1'd0, _zz_when_Fp16Ops_l222_24};
  assign _zz__zz_when_Fp16Ops_l222_26_3 = {1'd0, _zz_when_Fp16Ops_l222_25};
  assign _zz__zz_when_Fp16Ops_l288_17_1 = _zz_when_Fp16Ops_l288_16[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_17 = {1'd0, _zz__zz_when_Fp16Ops_l288_17_1};
  assign _zz__zz_when_Fp16Ops_l288_17_3 = _zz_when_Fp16Ops_l288_16[1];
  assign _zz__zz_when_Fp16Ops_l288_17_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_17_3};
  assign _zz__zz_when_Fp16Ops_l294_8_1 = ($signed(_zz__zz_when_Fp16Ops_l294_8_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l294_8_2 = ($signed(_zz__zz_when_Fp16Ops_l294_8_3) + $signed(_zz__zz_when_Fp16Ops_l294_8_5));
  assign _zz__zz_when_Fp16Ops_l294_8_3 = _zz__zz_when_Fp16Ops_l294_8_4;
  assign _zz__zz_when_Fp16Ops_l294_8_4 = {3'd0, _zz_when_Fp16Ops_l203_34};
  assign _zz__zz_when_Fp16Ops_l294_8_5 = _zz__zz_when_Fp16Ops_l294_8_6;
  assign _zz__zz_when_Fp16Ops_l294_8_6 = {4'd0, switch_Fp16Ops_l262_8};
  assign _zz__zz_when_Fp16Ops_l294_8_7 = _zz__zz_when_Fp16Ops_l294_8_8;
  assign _zz__zz_when_Fp16Ops_l294_8_9 = when_Fp16Ops_l288_8;
  assign _zz__zz_when_Fp16Ops_l294_8_8 = {7'd0, _zz__zz_when_Fp16Ops_l294_8_9};
  assign _zz__zz_add_result_4 = _zz_when_Fp16Ops_l294_8[4 : 0];
  assign _zz__zz_when_Fp16Ops_l222_29 = {1'd0, _zz_when_Fp16Ops_l222_27};
  assign _zz__zz_when_Fp16Ops_l222_29_1 = {1'd0, _zz_when_Fp16Ops_l222_28};
  assign _zz__zz_when_Fp16Ops_l222_29_2 = {1'd0, _zz_when_Fp16Ops_l222_27};
  assign _zz__zz_when_Fp16Ops_l222_29_3 = {1'd0, _zz_when_Fp16Ops_l222_28};
  assign _zz__zz_when_Fp16Ops_l288_19_1 = _zz_when_Fp16Ops_l288_18[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_19 = {1'd0, _zz__zz_when_Fp16Ops_l288_19_1};
  assign _zz__zz_when_Fp16Ops_l288_19_3 = _zz_when_Fp16Ops_l288_18[1];
  assign _zz__zz_when_Fp16Ops_l288_19_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_19_3};
  assign _zz__zz_when_Fp16Ops_l294_9 = ($signed(_zz__zz_when_Fp16Ops_l294_9_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l294_9_1 = ($signed(_zz__zz_when_Fp16Ops_l294_9_2) + $signed(_zz__zz_when_Fp16Ops_l294_9_4));
  assign _zz__zz_when_Fp16Ops_l294_9_2 = _zz__zz_when_Fp16Ops_l294_9_3;
  assign _zz__zz_when_Fp16Ops_l294_9_3 = {3'd0, _zz_when_Fp16Ops_l203_38};
  assign _zz__zz_when_Fp16Ops_l294_9_4 = _zz__zz_when_Fp16Ops_l294_9_5;
  assign _zz__zz_when_Fp16Ops_l294_9_5 = {4'd0, switch_Fp16Ops_l262_9};
  assign _zz__zz_when_Fp16Ops_l294_9_6 = _zz__zz_when_Fp16Ops_l294_9_7;
  assign _zz__zz_when_Fp16Ops_l294_9_8 = when_Fp16Ops_l288_9;
  assign _zz__zz_when_Fp16Ops_l294_9_7 = {7'd0, _zz__zz_when_Fp16Ops_l294_9_8};
  assign _zz__zz_sub_result_4 = _zz_when_Fp16Ops_l294_9[4 : 0];
  assign _zz__zz_when_Fp16Ops_l113_38 = {1'd0, _zz_when_Fp16Ops_l113_36};
  assign _zz__zz_when_Fp16Ops_l113_38_2 = _zz_when_Fp16Ops_l113_37;
  assign _zz__zz_when_Fp16Ops_l113_38_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_38_2};
  assign _zz__zz_when_Fp16Ops_l120_12_1 = ($signed(_zz__zz_when_Fp16Ops_l120_12_2) + $signed(_zz__zz_when_Fp16Ops_l120_12_10));
  assign _zz__zz_when_Fp16Ops_l120_12_2 = ($signed(_zz__zz_when_Fp16Ops_l120_12_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_12_3 = ($signed(_zz__zz_when_Fp16Ops_l120_12_4) + $signed(_zz__zz_when_Fp16Ops_l120_12_7));
  assign _zz__zz_when_Fp16Ops_l120_12_4 = _zz__zz_when_Fp16Ops_l120_12_5;
  assign _zz__zz_when_Fp16Ops_l120_12_6 = a_lanes_4[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_12_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_12_6};
  assign _zz__zz_when_Fp16Ops_l120_12_7 = _zz__zz_when_Fp16Ops_l120_12_8;
  assign _zz__zz_when_Fp16Ops_l120_12_9 = b_lanes_4[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_12_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_12_9};
  assign _zz__zz_when_Fp16Ops_l120_12_10 = _zz__zz_when_Fp16Ops_l120_12_11;
  assign _zz__zz_when_Fp16Ops_l120_12_12 = when_Fp16Ops_l100_12;
  assign _zz__zz_when_Fp16Ops_l120_12_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_12_12};
  assign _zz__zz_when_Fp16Ops_l120_12_13 = _zz__zz_when_Fp16Ops_l120_12_14;
  assign _zz__zz_when_Fp16Ops_l120_12_15 = when_Fp16Ops_l113_12;
  assign _zz__zz_when_Fp16Ops_l120_12_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_12_15};
  assign _zz__zz_mul_result_4 = _zz_when_Fp16Ops_l120_12[4 : 0];
  assign _zz__zz_when_Fp16Ops_l222_32 = {1'd0, _zz_when_Fp16Ops_l222_30};
  assign _zz__zz_when_Fp16Ops_l222_32_1 = {1'd0, _zz_when_Fp16Ops_l222_31};
  assign _zz__zz_when_Fp16Ops_l222_32_2 = {1'd0, _zz_when_Fp16Ops_l222_30};
  assign _zz__zz_when_Fp16Ops_l222_32_3 = {1'd0, _zz_when_Fp16Ops_l222_31};
  assign _zz__zz_when_Fp16Ops_l288_21_1 = _zz_when_Fp16Ops_l288_20[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_21 = {1'd0, _zz__zz_when_Fp16Ops_l288_21_1};
  assign _zz__zz_when_Fp16Ops_l288_21_3 = _zz_when_Fp16Ops_l288_20[1];
  assign _zz__zz_when_Fp16Ops_l288_21_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_21_3};
  assign _zz__zz_when_Fp16Ops_l294_10 = ($signed(_zz__zz_when_Fp16Ops_l294_10_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l294_10_1 = ($signed(_zz__zz_when_Fp16Ops_l294_10_2) + $signed(_zz__zz_when_Fp16Ops_l294_10_4));
  assign _zz__zz_when_Fp16Ops_l294_10_2 = _zz__zz_when_Fp16Ops_l294_10_3;
  assign _zz__zz_when_Fp16Ops_l294_10_3 = {3'd0, _zz_when_Fp16Ops_l203_42};
  assign _zz__zz_when_Fp16Ops_l294_10_4 = _zz__zz_when_Fp16Ops_l294_10_5;
  assign _zz__zz_when_Fp16Ops_l294_10_5 = {4'd0, switch_Fp16Ops_l262_10};
  assign _zz__zz_when_Fp16Ops_l294_10_6 = _zz__zz_when_Fp16Ops_l294_10_7;
  assign _zz__zz_when_Fp16Ops_l294_10_8 = when_Fp16Ops_l288_10;
  assign _zz__zz_when_Fp16Ops_l294_10_7 = {7'd0, _zz__zz_when_Fp16Ops_l294_10_8};
  assign _zz__zz_add_result_5 = _zz_when_Fp16Ops_l294_10[4 : 0];
  assign _zz__zz_when_Fp16Ops_l222_35 = {1'd0, _zz_when_Fp16Ops_l222_33};
  assign _zz__zz_when_Fp16Ops_l222_35_1 = {1'd0, _zz_when_Fp16Ops_l222_34};
  assign _zz__zz_when_Fp16Ops_l222_35_2 = {1'd0, _zz_when_Fp16Ops_l222_33};
  assign _zz__zz_when_Fp16Ops_l222_35_3 = {1'd0, _zz_when_Fp16Ops_l222_34};
  assign _zz__zz_when_Fp16Ops_l288_23_1 = _zz_when_Fp16Ops_l288_22[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_23 = {1'd0, _zz__zz_when_Fp16Ops_l288_23_1};
  assign _zz__zz_when_Fp16Ops_l288_23_3 = _zz_when_Fp16Ops_l288_22[1];
  assign _zz__zz_when_Fp16Ops_l288_23_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_23_3};
  assign _zz__zz_when_Fp16Ops_l294_11 = ($signed(_zz__zz_when_Fp16Ops_l294_11_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l294_11_1 = ($signed(_zz__zz_when_Fp16Ops_l294_11_2) + $signed(_zz__zz_when_Fp16Ops_l294_11_4));
  assign _zz__zz_when_Fp16Ops_l294_11_2 = _zz__zz_when_Fp16Ops_l294_11_3;
  assign _zz__zz_when_Fp16Ops_l294_11_3 = {3'd0, _zz_when_Fp16Ops_l203_46};
  assign _zz__zz_when_Fp16Ops_l294_11_4 = _zz__zz_when_Fp16Ops_l294_11_5;
  assign _zz__zz_when_Fp16Ops_l294_11_5 = {4'd0, switch_Fp16Ops_l262_11};
  assign _zz__zz_when_Fp16Ops_l294_11_6 = _zz__zz_when_Fp16Ops_l294_11_7;
  assign _zz__zz_when_Fp16Ops_l294_11_8 = when_Fp16Ops_l288_11;
  assign _zz__zz_when_Fp16Ops_l294_11_7 = {7'd0, _zz__zz_when_Fp16Ops_l294_11_8};
  assign _zz__zz_sub_result_5 = _zz_when_Fp16Ops_l294_11[4 : 0];
  assign _zz__zz_when_Fp16Ops_l113_41 = {1'd0, _zz_when_Fp16Ops_l113_39};
  assign _zz__zz_when_Fp16Ops_l113_41_2 = _zz_when_Fp16Ops_l113_40;
  assign _zz__zz_when_Fp16Ops_l113_41_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_41_2};
  assign _zz__zz_when_Fp16Ops_l120_13_1 = ($signed(_zz__zz_when_Fp16Ops_l120_13_2) + $signed(_zz__zz_when_Fp16Ops_l120_13_10));
  assign _zz__zz_when_Fp16Ops_l120_13_2 = ($signed(_zz__zz_when_Fp16Ops_l120_13_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_13_3 = ($signed(_zz__zz_when_Fp16Ops_l120_13_4) + $signed(_zz__zz_when_Fp16Ops_l120_13_7));
  assign _zz__zz_when_Fp16Ops_l120_13_4 = _zz__zz_when_Fp16Ops_l120_13_5;
  assign _zz__zz_when_Fp16Ops_l120_13_6 = a_lanes_5[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_13_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_13_6};
  assign _zz__zz_when_Fp16Ops_l120_13_7 = _zz__zz_when_Fp16Ops_l120_13_8;
  assign _zz__zz_when_Fp16Ops_l120_13_9 = b_lanes_5[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_13_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_13_9};
  assign _zz__zz_when_Fp16Ops_l120_13_10 = _zz__zz_when_Fp16Ops_l120_13_11;
  assign _zz__zz_when_Fp16Ops_l120_13_12 = when_Fp16Ops_l100_13;
  assign _zz__zz_when_Fp16Ops_l120_13_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_13_12};
  assign _zz__zz_when_Fp16Ops_l120_13_13 = _zz__zz_when_Fp16Ops_l120_13_14;
  assign _zz__zz_when_Fp16Ops_l120_13_15 = when_Fp16Ops_l113_13;
  assign _zz__zz_when_Fp16Ops_l120_13_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_13_15};
  assign _zz__zz_mul_result_5 = _zz_when_Fp16Ops_l120_13[4 : 0];
  assign _zz__zz_when_Fp16Ops_l222_38 = {1'd0, _zz_when_Fp16Ops_l222_36};
  assign _zz__zz_when_Fp16Ops_l222_38_1 = {1'd0, _zz_when_Fp16Ops_l222_37};
  assign _zz__zz_when_Fp16Ops_l222_38_2 = {1'd0, _zz_when_Fp16Ops_l222_36};
  assign _zz__zz_when_Fp16Ops_l222_38_3 = {1'd0, _zz_when_Fp16Ops_l222_37};
  assign _zz__zz_when_Fp16Ops_l288_25_1 = _zz_when_Fp16Ops_l288_24[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_25 = {1'd0, _zz__zz_when_Fp16Ops_l288_25_1};
  assign _zz__zz_when_Fp16Ops_l288_25_3 = _zz_when_Fp16Ops_l288_24[1];
  assign _zz__zz_when_Fp16Ops_l288_25_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_25_3};
  assign _zz__zz_when_Fp16Ops_l294_12 = ($signed(_zz__zz_when_Fp16Ops_l294_12_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l294_12_1 = ($signed(_zz__zz_when_Fp16Ops_l294_12_2) + $signed(_zz__zz_when_Fp16Ops_l294_12_4));
  assign _zz__zz_when_Fp16Ops_l294_12_2 = _zz__zz_when_Fp16Ops_l294_12_3;
  assign _zz__zz_when_Fp16Ops_l294_12_3 = {3'd0, _zz_when_Fp16Ops_l203_50};
  assign _zz__zz_when_Fp16Ops_l294_12_4 = _zz__zz_when_Fp16Ops_l294_12_5;
  assign _zz__zz_when_Fp16Ops_l294_12_5 = {4'd0, switch_Fp16Ops_l262_12};
  assign _zz__zz_when_Fp16Ops_l294_12_6 = _zz__zz_when_Fp16Ops_l294_12_7;
  assign _zz__zz_when_Fp16Ops_l294_12_8 = when_Fp16Ops_l288_12;
  assign _zz__zz_when_Fp16Ops_l294_12_7 = {7'd0, _zz__zz_when_Fp16Ops_l294_12_8};
  assign _zz__zz_add_result_6 = _zz_when_Fp16Ops_l294_12[4 : 0];
  assign _zz__zz_when_Fp16Ops_l222_41 = {1'd0, _zz_when_Fp16Ops_l222_39};
  assign _zz__zz_when_Fp16Ops_l222_41_1 = {1'd0, _zz_when_Fp16Ops_l222_40};
  assign _zz__zz_when_Fp16Ops_l222_41_2 = {1'd0, _zz_when_Fp16Ops_l222_39};
  assign _zz__zz_when_Fp16Ops_l222_41_3 = {1'd0, _zz_when_Fp16Ops_l222_40};
  assign _zz__zz_when_Fp16Ops_l288_27_1 = _zz_when_Fp16Ops_l288_26[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_27 = {1'd0, _zz__zz_when_Fp16Ops_l288_27_1};
  assign _zz__zz_when_Fp16Ops_l288_27_3 = _zz_when_Fp16Ops_l288_26[1];
  assign _zz__zz_when_Fp16Ops_l288_27_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_27_3};
  assign _zz__zz_when_Fp16Ops_l294_13 = ($signed(_zz__zz_when_Fp16Ops_l294_13_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l294_13_1 = ($signed(_zz__zz_when_Fp16Ops_l294_13_2) + $signed(_zz__zz_when_Fp16Ops_l294_13_4));
  assign _zz__zz_when_Fp16Ops_l294_13_2 = _zz__zz_when_Fp16Ops_l294_13_3;
  assign _zz__zz_when_Fp16Ops_l294_13_3 = {3'd0, _zz_when_Fp16Ops_l203_54};
  assign _zz__zz_when_Fp16Ops_l294_13_4 = _zz__zz_when_Fp16Ops_l294_13_5;
  assign _zz__zz_when_Fp16Ops_l294_13_5 = {4'd0, switch_Fp16Ops_l262_13};
  assign _zz__zz_when_Fp16Ops_l294_13_6 = _zz__zz_when_Fp16Ops_l294_13_7;
  assign _zz__zz_when_Fp16Ops_l294_13_8 = when_Fp16Ops_l288_13;
  assign _zz__zz_when_Fp16Ops_l294_13_7 = {7'd0, _zz__zz_when_Fp16Ops_l294_13_8};
  assign _zz__zz_sub_result_6 = _zz_when_Fp16Ops_l294_13[4 : 0];
  assign _zz__zz_when_Fp16Ops_l113_44 = {1'd0, _zz_when_Fp16Ops_l113_42};
  assign _zz__zz_when_Fp16Ops_l113_44_2 = _zz_when_Fp16Ops_l113_43;
  assign _zz__zz_when_Fp16Ops_l113_44_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_44_2};
  assign _zz__zz_when_Fp16Ops_l120_14_1 = ($signed(_zz__zz_when_Fp16Ops_l120_14_2) + $signed(_zz__zz_when_Fp16Ops_l120_14_10));
  assign _zz__zz_when_Fp16Ops_l120_14_2 = ($signed(_zz__zz_when_Fp16Ops_l120_14_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_14_3 = ($signed(_zz__zz_when_Fp16Ops_l120_14_4) + $signed(_zz__zz_when_Fp16Ops_l120_14_7));
  assign _zz__zz_when_Fp16Ops_l120_14_4 = _zz__zz_when_Fp16Ops_l120_14_5;
  assign _zz__zz_when_Fp16Ops_l120_14_6 = a_lanes_6[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_14_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_14_6};
  assign _zz__zz_when_Fp16Ops_l120_14_7 = _zz__zz_when_Fp16Ops_l120_14_8;
  assign _zz__zz_when_Fp16Ops_l120_14_9 = b_lanes_6[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_14_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_14_9};
  assign _zz__zz_when_Fp16Ops_l120_14_10 = _zz__zz_when_Fp16Ops_l120_14_11;
  assign _zz__zz_when_Fp16Ops_l120_14_12 = when_Fp16Ops_l100_14;
  assign _zz__zz_when_Fp16Ops_l120_14_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_14_12};
  assign _zz__zz_when_Fp16Ops_l120_14_13 = _zz__zz_when_Fp16Ops_l120_14_14;
  assign _zz__zz_when_Fp16Ops_l120_14_15 = when_Fp16Ops_l113_14;
  assign _zz__zz_when_Fp16Ops_l120_14_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_14_15};
  assign _zz__zz_mul_result_6 = _zz_when_Fp16Ops_l120_14[4 : 0];
  assign _zz__zz_when_Fp16Ops_l222_44 = {1'd0, _zz_when_Fp16Ops_l222_42};
  assign _zz__zz_when_Fp16Ops_l222_44_1 = {1'd0, _zz_when_Fp16Ops_l222_43};
  assign _zz__zz_when_Fp16Ops_l222_44_2 = {1'd0, _zz_when_Fp16Ops_l222_42};
  assign _zz__zz_when_Fp16Ops_l222_44_3 = {1'd0, _zz_when_Fp16Ops_l222_43};
  assign _zz__zz_when_Fp16Ops_l288_29_1 = _zz_when_Fp16Ops_l288_28[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_29 = {1'd0, _zz__zz_when_Fp16Ops_l288_29_1};
  assign _zz__zz_when_Fp16Ops_l288_29_3 = _zz_when_Fp16Ops_l288_28[1];
  assign _zz__zz_when_Fp16Ops_l288_29_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_29_3};
  assign _zz__zz_when_Fp16Ops_l294_14 = ($signed(_zz__zz_when_Fp16Ops_l294_14_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l294_14_1 = ($signed(_zz__zz_when_Fp16Ops_l294_14_2) + $signed(_zz__zz_when_Fp16Ops_l294_14_4));
  assign _zz__zz_when_Fp16Ops_l294_14_2 = _zz__zz_when_Fp16Ops_l294_14_3;
  assign _zz__zz_when_Fp16Ops_l294_14_3 = {3'd0, _zz_when_Fp16Ops_l203_58};
  assign _zz__zz_when_Fp16Ops_l294_14_4 = _zz__zz_when_Fp16Ops_l294_14_5;
  assign _zz__zz_when_Fp16Ops_l294_14_5 = {4'd0, switch_Fp16Ops_l262_14};
  assign _zz__zz_when_Fp16Ops_l294_14_6 = _zz__zz_when_Fp16Ops_l294_14_7;
  assign _zz__zz_when_Fp16Ops_l294_14_8 = when_Fp16Ops_l288_14;
  assign _zz__zz_when_Fp16Ops_l294_14_7 = {7'd0, _zz__zz_when_Fp16Ops_l294_14_8};
  assign _zz__zz_add_result_7 = _zz_when_Fp16Ops_l294_14[4 : 0];
  assign _zz__zz_when_Fp16Ops_l222_47 = {1'd0, _zz_when_Fp16Ops_l222_45};
  assign _zz__zz_when_Fp16Ops_l222_47_1 = {1'd0, _zz_when_Fp16Ops_l222_46};
  assign _zz__zz_when_Fp16Ops_l222_47_2 = {1'd0, _zz_when_Fp16Ops_l222_45};
  assign _zz__zz_when_Fp16Ops_l222_47_3 = {1'd0, _zz_when_Fp16Ops_l222_46};
  assign _zz__zz_when_Fp16Ops_l288_31_1 = _zz_when_Fp16Ops_l288_30[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_31 = {1'd0, _zz__zz_when_Fp16Ops_l288_31_1};
  assign _zz__zz_when_Fp16Ops_l288_31_3 = _zz_when_Fp16Ops_l288_30[1];
  assign _zz__zz_when_Fp16Ops_l288_31_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_31_3};
  assign _zz__zz_when_Fp16Ops_l294_15 = ($signed(_zz__zz_when_Fp16Ops_l294_15_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l294_15_1 = ($signed(_zz__zz_when_Fp16Ops_l294_15_2) + $signed(_zz__zz_when_Fp16Ops_l294_15_4));
  assign _zz__zz_when_Fp16Ops_l294_15_2 = _zz__zz_when_Fp16Ops_l294_15_3;
  assign _zz__zz_when_Fp16Ops_l294_15_3 = {3'd0, _zz_when_Fp16Ops_l203_62};
  assign _zz__zz_when_Fp16Ops_l294_15_4 = _zz__zz_when_Fp16Ops_l294_15_5;
  assign _zz__zz_when_Fp16Ops_l294_15_5 = {4'd0, switch_Fp16Ops_l262_15};
  assign _zz__zz_when_Fp16Ops_l294_15_6 = _zz__zz_when_Fp16Ops_l294_15_7;
  assign _zz__zz_when_Fp16Ops_l294_15_8 = when_Fp16Ops_l288_15;
  assign _zz__zz_when_Fp16Ops_l294_15_7 = {7'd0, _zz__zz_when_Fp16Ops_l294_15_8};
  assign _zz__zz_sub_result_7 = _zz_when_Fp16Ops_l294_15[4 : 0];
  assign _zz__zz_when_Fp16Ops_l113_47 = {1'd0, _zz_when_Fp16Ops_l113_45};
  assign _zz__zz_when_Fp16Ops_l113_47_2 = _zz_when_Fp16Ops_l113_46;
  assign _zz__zz_when_Fp16Ops_l113_47_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_47_2};
  assign _zz__zz_when_Fp16Ops_l120_15 = ($signed(_zz__zz_when_Fp16Ops_l120_15_1) + $signed(_zz__zz_when_Fp16Ops_l120_15_9));
  assign _zz__zz_when_Fp16Ops_l120_15_1 = ($signed(_zz__zz_when_Fp16Ops_l120_15_2) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_15_2 = ($signed(_zz__zz_when_Fp16Ops_l120_15_3) + $signed(_zz__zz_when_Fp16Ops_l120_15_6));
  assign _zz__zz_when_Fp16Ops_l120_15_3 = _zz__zz_when_Fp16Ops_l120_15_4;
  assign _zz__zz_when_Fp16Ops_l120_15_5 = a_lanes_7[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_15_4 = {3'd0, _zz__zz_when_Fp16Ops_l120_15_5};
  assign _zz__zz_when_Fp16Ops_l120_15_6 = _zz__zz_when_Fp16Ops_l120_15_7;
  assign _zz__zz_when_Fp16Ops_l120_15_8 = b_lanes_7[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_15_7 = {3'd0, _zz__zz_when_Fp16Ops_l120_15_8};
  assign _zz__zz_when_Fp16Ops_l120_15_9 = _zz__zz_when_Fp16Ops_l120_15_10;
  assign _zz__zz_when_Fp16Ops_l120_15_11 = when_Fp16Ops_l100_15;
  assign _zz__zz_when_Fp16Ops_l120_15_10 = {7'd0, _zz__zz_when_Fp16Ops_l120_15_11};
  assign _zz__zz_when_Fp16Ops_l120_15_12 = _zz__zz_when_Fp16Ops_l120_15_13;
  assign _zz__zz_when_Fp16Ops_l120_15_14 = when_Fp16Ops_l113_15;
  assign _zz__zz_when_Fp16Ops_l120_15_13 = {7'd0, _zz__zz_when_Fp16Ops_l120_15_14};
  assign _zz__zz_mul_result_7 = _zz_when_Fp16Ops_l120_15[4 : 0];
  assign _zz_max_result_0_4 = a_lanes_0[14 : 0];
  assign _zz_max_result_0_5 = 15'h0;
  assign _zz_max_result_0_6 = b_lanes_0[14 : 0];
  assign _zz_max_result_0_7 = 15'h0;
  assign _zz_min_result_0_4 = b_lanes_0[14 : 0];
  assign _zz_min_result_0_5 = 15'h0;
  assign _zz_min_result_0_6 = a_lanes_0[14 : 0];
  assign _zz_min_result_0_7 = 15'h0;
  assign _zz_max_result_1_4 = a_lanes_1[14 : 0];
  assign _zz_max_result_1_5 = 15'h0;
  assign _zz_max_result_1_6 = b_lanes_1[14 : 0];
  assign _zz_max_result_1_7 = 15'h0;
  assign _zz_min_result_1_4 = b_lanes_1[14 : 0];
  assign _zz_min_result_1_5 = 15'h0;
  assign _zz_min_result_1_6 = a_lanes_1[14 : 0];
  assign _zz_min_result_1_7 = 15'h0;
  assign _zz_max_result_2_4 = a_lanes_2[14 : 0];
  assign _zz_max_result_2_5 = 15'h0;
  assign _zz_max_result_2_6 = b_lanes_2[14 : 0];
  assign _zz_max_result_2_7 = 15'h0;
  assign _zz_min_result_2_4 = b_lanes_2[14 : 0];
  assign _zz_min_result_2_5 = 15'h0;
  assign _zz_min_result_2_6 = a_lanes_2[14 : 0];
  assign _zz_min_result_2_7 = 15'h0;
  assign _zz_max_result_3_4 = a_lanes_3[14 : 0];
  assign _zz_max_result_3_5 = 15'h0;
  assign _zz_max_result_3_6 = b_lanes_3[14 : 0];
  assign _zz_max_result_3_7 = 15'h0;
  assign _zz_min_result_3_4 = b_lanes_3[14 : 0];
  assign _zz_min_result_3_5 = 15'h0;
  assign _zz_min_result_3_6 = a_lanes_3[14 : 0];
  assign _zz_min_result_3_7 = 15'h0;
  assign _zz_max_result_4_4 = a_lanes_4[14 : 0];
  assign _zz_max_result_4_5 = 15'h0;
  assign _zz_max_result_4_6 = b_lanes_4[14 : 0];
  assign _zz_max_result_4_7 = 15'h0;
  assign _zz_min_result_4_4 = b_lanes_4[14 : 0];
  assign _zz_min_result_4_5 = 15'h0;
  assign _zz_min_result_4_6 = a_lanes_4[14 : 0];
  assign _zz_min_result_4_7 = 15'h0;
  assign _zz_max_result_5_4 = a_lanes_5[14 : 0];
  assign _zz_max_result_5_5 = 15'h0;
  assign _zz_max_result_5_6 = b_lanes_5[14 : 0];
  assign _zz_max_result_5_7 = 15'h0;
  assign _zz_min_result_5_4 = b_lanes_5[14 : 0];
  assign _zz_min_result_5_5 = 15'h0;
  assign _zz_min_result_5_6 = a_lanes_5[14 : 0];
  assign _zz_min_result_5_7 = 15'h0;
  assign _zz_max_result_6_4 = a_lanes_6[14 : 0];
  assign _zz_max_result_6_5 = 15'h0;
  assign _zz_max_result_6_6 = b_lanes_6[14 : 0];
  assign _zz_max_result_6_7 = 15'h0;
  assign _zz_min_result_6_4 = b_lanes_6[14 : 0];
  assign _zz_min_result_6_5 = 15'h0;
  assign _zz_min_result_6_6 = a_lanes_6[14 : 0];
  assign _zz_min_result_6_7 = 15'h0;
  assign _zz_max_result_7_4 = a_lanes_7[14 : 0];
  assign _zz_max_result_7_5 = 15'h0;
  assign _zz_max_result_7_6 = b_lanes_7[14 : 0];
  assign _zz_max_result_7_7 = 15'h0;
  assign _zz_min_result_7_4 = b_lanes_7[14 : 0];
  assign _zz_min_result_7_5 = 15'h0;
  assign _zz_min_result_7_6 = a_lanes_7[14 : 0];
  assign _zz_min_result_7_7 = 15'h0;
  always @(*) begin
    case(b_indices_0)
      3'b000 : _zz_gather_result_0 = a_lanes_0;
      3'b001 : _zz_gather_result_0 = a_lanes_1;
      3'b010 : _zz_gather_result_0 = a_lanes_2;
      3'b011 : _zz_gather_result_0 = a_lanes_3;
      3'b100 : _zz_gather_result_0 = a_lanes_4;
      3'b101 : _zz_gather_result_0 = a_lanes_5;
      3'b110 : _zz_gather_result_0 = a_lanes_6;
      default : _zz_gather_result_0 = a_lanes_7;
    endcase
  end

  always @(*) begin
    case(b_indices_1)
      3'b000 : _zz_gather_result_1 = a_lanes_0;
      3'b001 : _zz_gather_result_1 = a_lanes_1;
      3'b010 : _zz_gather_result_1 = a_lanes_2;
      3'b011 : _zz_gather_result_1 = a_lanes_3;
      3'b100 : _zz_gather_result_1 = a_lanes_4;
      3'b101 : _zz_gather_result_1 = a_lanes_5;
      3'b110 : _zz_gather_result_1 = a_lanes_6;
      default : _zz_gather_result_1 = a_lanes_7;
    endcase
  end

  always @(*) begin
    case(b_indices_2)
      3'b000 : _zz_gather_result_2 = a_lanes_0;
      3'b001 : _zz_gather_result_2 = a_lanes_1;
      3'b010 : _zz_gather_result_2 = a_lanes_2;
      3'b011 : _zz_gather_result_2 = a_lanes_3;
      3'b100 : _zz_gather_result_2 = a_lanes_4;
      3'b101 : _zz_gather_result_2 = a_lanes_5;
      3'b110 : _zz_gather_result_2 = a_lanes_6;
      default : _zz_gather_result_2 = a_lanes_7;
    endcase
  end

  always @(*) begin
    case(b_indices_3)
      3'b000 : _zz_gather_result_3 = a_lanes_0;
      3'b001 : _zz_gather_result_3 = a_lanes_1;
      3'b010 : _zz_gather_result_3 = a_lanes_2;
      3'b011 : _zz_gather_result_3 = a_lanes_3;
      3'b100 : _zz_gather_result_3 = a_lanes_4;
      3'b101 : _zz_gather_result_3 = a_lanes_5;
      3'b110 : _zz_gather_result_3 = a_lanes_6;
      default : _zz_gather_result_3 = a_lanes_7;
    endcase
  end

  always @(*) begin
    case(b_indices_4)
      3'b000 : _zz_gather_result_4 = a_lanes_0;
      3'b001 : _zz_gather_result_4 = a_lanes_1;
      3'b010 : _zz_gather_result_4 = a_lanes_2;
      3'b011 : _zz_gather_result_4 = a_lanes_3;
      3'b100 : _zz_gather_result_4 = a_lanes_4;
      3'b101 : _zz_gather_result_4 = a_lanes_5;
      3'b110 : _zz_gather_result_4 = a_lanes_6;
      default : _zz_gather_result_4 = a_lanes_7;
    endcase
  end

  always @(*) begin
    case(b_indices_5)
      3'b000 : _zz_gather_result_5 = a_lanes_0;
      3'b001 : _zz_gather_result_5 = a_lanes_1;
      3'b010 : _zz_gather_result_5 = a_lanes_2;
      3'b011 : _zz_gather_result_5 = a_lanes_3;
      3'b100 : _zz_gather_result_5 = a_lanes_4;
      3'b101 : _zz_gather_result_5 = a_lanes_5;
      3'b110 : _zz_gather_result_5 = a_lanes_6;
      default : _zz_gather_result_5 = a_lanes_7;
    endcase
  end

  always @(*) begin
    case(b_indices_6)
      3'b000 : _zz_gather_result_6 = a_lanes_0;
      3'b001 : _zz_gather_result_6 = a_lanes_1;
      3'b010 : _zz_gather_result_6 = a_lanes_2;
      3'b011 : _zz_gather_result_6 = a_lanes_3;
      3'b100 : _zz_gather_result_6 = a_lanes_4;
      3'b101 : _zz_gather_result_6 = a_lanes_5;
      3'b110 : _zz_gather_result_6 = a_lanes_6;
      default : _zz_gather_result_6 = a_lanes_7;
    endcase
  end

  always @(*) begin
    case(b_indices_7)
      3'b000 : _zz_gather_result_7 = a_lanes_0;
      3'b001 : _zz_gather_result_7 = a_lanes_1;
      3'b010 : _zz_gather_result_7 = a_lanes_2;
      3'b011 : _zz_gather_result_7 = a_lanes_3;
      3'b100 : _zz_gather_result_7 = a_lanes_4;
      3'b101 : _zz_gather_result_7 = a_lanes_5;
      3'b110 : _zz_gather_result_7 = a_lanes_6;
      default : _zz_gather_result_7 = a_lanes_7;
    endcase
  end

  assign io_done = io_start;
  assign a_lanes_0 = io_a_data[15 : 0];
  assign b_lanes_0 = io_b_data[15 : 0];
  assign a_lanes_1 = io_a_data[31 : 16];
  assign b_lanes_1 = io_b_data[31 : 16];
  assign a_lanes_2 = io_a_data[47 : 32];
  assign b_lanes_2 = io_b_data[47 : 32];
  assign a_lanes_3 = io_a_data[63 : 48];
  assign b_lanes_3 = io_b_data[63 : 48];
  assign a_lanes_4 = io_a_data[79 : 64];
  assign b_lanes_4 = io_b_data[79 : 64];
  assign a_lanes_5 = io_a_data[95 : 80];
  assign b_lanes_5 = io_b_data[95 : 80];
  assign a_lanes_6 = io_a_data[111 : 96];
  assign b_lanes_6 = io_b_data[111 : 96];
  assign a_lanes_7 = io_a_data[127 : 112];
  assign b_lanes_7 = io_b_data[127 : 112];
  assign OP_ADD = 4'b0000;
  assign OP_SUB = 4'b0001;
  assign OP_MUL = 4'b0010;
  assign OP_MAX = 4'b0100;
  assign OP_MIN = 4'b0101;
  assign OP_ABS = 4'b0110;
  assign OP_NEG = 4'b0111;
  assign OP_SELECT = 4'b1000;
  assign OP_GATHER = 4'b1001;
  assign OP_SCATTER = 4'b1010;
  assign OP_CLAMP = 4'b1011;
  assign OP_CAST_I4_F = 4'b1100;
  assign OP_CAST_F_I4 = 4'b1101;
  assign OP_SCALE = 4'b1110;
  assign _zz_when_VecAlu_l78 = b_lanes_0[14 : 0];
  assign when_VecAlu_l76 = ((b_lanes_0[14 : 10] == 5'h1f) && (b_lanes_0[9 : 0] != 10'h0));
  always @(*) begin
    if(when_VecAlu_l76) begin
      _zz_b_indices_0 = 3'b000;
    end else begin
      if(when_VecAlu_l78) begin
        _zz_b_indices_0 = 3'b000;
      end else begin
        if(when_VecAlu_l79) begin
          _zz_b_indices_0 = 3'b001;
        end else begin
          if(when_VecAlu_l80) begin
            _zz_b_indices_0 = 3'b010;
          end else begin
            if(when_VecAlu_l81) begin
              _zz_b_indices_0 = 3'b011;
            end else begin
              if(when_VecAlu_l82) begin
                _zz_b_indices_0 = 3'b100;
              end else begin
                if(when_VecAlu_l83) begin
                  _zz_b_indices_0 = 3'b101;
                end else begin
                  if(when_VecAlu_l84) begin
                    _zz_b_indices_0 = 3'b110;
                  end else begin
                    _zz_b_indices_0 = 3'b111;
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_VecAlu_l78 = (_zz_when_VecAlu_l78 < 15'h3c00);
  assign when_VecAlu_l79 = (_zz_when_VecAlu_l78 < 15'h4000);
  assign when_VecAlu_l80 = (_zz_when_VecAlu_l78 < 15'h4200);
  assign when_VecAlu_l81 = (_zz_when_VecAlu_l78 < 15'h4400);
  assign when_VecAlu_l82 = (_zz_when_VecAlu_l78 < 15'h4500);
  assign when_VecAlu_l83 = (_zz_when_VecAlu_l78 < 15'h4600);
  assign when_VecAlu_l84 = (_zz_when_VecAlu_l78 < 15'h4700);
  assign b_indices_0 = _zz_b_indices_0;
  assign _zz_when_VecAlu_l78_1 = b_lanes_1[14 : 0];
  assign when_VecAlu_l76_1 = ((b_lanes_1[14 : 10] == 5'h1f) && (b_lanes_1[9 : 0] != 10'h0));
  always @(*) begin
    if(when_VecAlu_l76_1) begin
      _zz_b_indices_1 = 3'b000;
    end else begin
      if(when_VecAlu_l78_1) begin
        _zz_b_indices_1 = 3'b000;
      end else begin
        if(when_VecAlu_l79_1) begin
          _zz_b_indices_1 = 3'b001;
        end else begin
          if(when_VecAlu_l80_1) begin
            _zz_b_indices_1 = 3'b010;
          end else begin
            if(when_VecAlu_l81_1) begin
              _zz_b_indices_1 = 3'b011;
            end else begin
              if(when_VecAlu_l82_1) begin
                _zz_b_indices_1 = 3'b100;
              end else begin
                if(when_VecAlu_l83_1) begin
                  _zz_b_indices_1 = 3'b101;
                end else begin
                  if(when_VecAlu_l84_1) begin
                    _zz_b_indices_1 = 3'b110;
                  end else begin
                    _zz_b_indices_1 = 3'b111;
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_VecAlu_l78_1 = (_zz_when_VecAlu_l78_1 < 15'h3c00);
  assign when_VecAlu_l79_1 = (_zz_when_VecAlu_l78_1 < 15'h4000);
  assign when_VecAlu_l80_1 = (_zz_when_VecAlu_l78_1 < 15'h4200);
  assign when_VecAlu_l81_1 = (_zz_when_VecAlu_l78_1 < 15'h4400);
  assign when_VecAlu_l82_1 = (_zz_when_VecAlu_l78_1 < 15'h4500);
  assign when_VecAlu_l83_1 = (_zz_when_VecAlu_l78_1 < 15'h4600);
  assign when_VecAlu_l84_1 = (_zz_when_VecAlu_l78_1 < 15'h4700);
  assign b_indices_1 = _zz_b_indices_1;
  assign _zz_when_VecAlu_l78_2 = b_lanes_2[14 : 0];
  assign when_VecAlu_l76_2 = ((b_lanes_2[14 : 10] == 5'h1f) && (b_lanes_2[9 : 0] != 10'h0));
  always @(*) begin
    if(when_VecAlu_l76_2) begin
      _zz_b_indices_2 = 3'b000;
    end else begin
      if(when_VecAlu_l78_2) begin
        _zz_b_indices_2 = 3'b000;
      end else begin
        if(when_VecAlu_l79_2) begin
          _zz_b_indices_2 = 3'b001;
        end else begin
          if(when_VecAlu_l80_2) begin
            _zz_b_indices_2 = 3'b010;
          end else begin
            if(when_VecAlu_l81_2) begin
              _zz_b_indices_2 = 3'b011;
            end else begin
              if(when_VecAlu_l82_2) begin
                _zz_b_indices_2 = 3'b100;
              end else begin
                if(when_VecAlu_l83_2) begin
                  _zz_b_indices_2 = 3'b101;
                end else begin
                  if(when_VecAlu_l84_2) begin
                    _zz_b_indices_2 = 3'b110;
                  end else begin
                    _zz_b_indices_2 = 3'b111;
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_VecAlu_l78_2 = (_zz_when_VecAlu_l78_2 < 15'h3c00);
  assign when_VecAlu_l79_2 = (_zz_when_VecAlu_l78_2 < 15'h4000);
  assign when_VecAlu_l80_2 = (_zz_when_VecAlu_l78_2 < 15'h4200);
  assign when_VecAlu_l81_2 = (_zz_when_VecAlu_l78_2 < 15'h4400);
  assign when_VecAlu_l82_2 = (_zz_when_VecAlu_l78_2 < 15'h4500);
  assign when_VecAlu_l83_2 = (_zz_when_VecAlu_l78_2 < 15'h4600);
  assign when_VecAlu_l84_2 = (_zz_when_VecAlu_l78_2 < 15'h4700);
  assign b_indices_2 = _zz_b_indices_2;
  assign _zz_when_VecAlu_l78_3 = b_lanes_3[14 : 0];
  assign when_VecAlu_l76_3 = ((b_lanes_3[14 : 10] == 5'h1f) && (b_lanes_3[9 : 0] != 10'h0));
  always @(*) begin
    if(when_VecAlu_l76_3) begin
      _zz_b_indices_3 = 3'b000;
    end else begin
      if(when_VecAlu_l78_3) begin
        _zz_b_indices_3 = 3'b000;
      end else begin
        if(when_VecAlu_l79_3) begin
          _zz_b_indices_3 = 3'b001;
        end else begin
          if(when_VecAlu_l80_3) begin
            _zz_b_indices_3 = 3'b010;
          end else begin
            if(when_VecAlu_l81_3) begin
              _zz_b_indices_3 = 3'b011;
            end else begin
              if(when_VecAlu_l82_3) begin
                _zz_b_indices_3 = 3'b100;
              end else begin
                if(when_VecAlu_l83_3) begin
                  _zz_b_indices_3 = 3'b101;
                end else begin
                  if(when_VecAlu_l84_3) begin
                    _zz_b_indices_3 = 3'b110;
                  end else begin
                    _zz_b_indices_3 = 3'b111;
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_VecAlu_l78_3 = (_zz_when_VecAlu_l78_3 < 15'h3c00);
  assign when_VecAlu_l79_3 = (_zz_when_VecAlu_l78_3 < 15'h4000);
  assign when_VecAlu_l80_3 = (_zz_when_VecAlu_l78_3 < 15'h4200);
  assign when_VecAlu_l81_3 = (_zz_when_VecAlu_l78_3 < 15'h4400);
  assign when_VecAlu_l82_3 = (_zz_when_VecAlu_l78_3 < 15'h4500);
  assign when_VecAlu_l83_3 = (_zz_when_VecAlu_l78_3 < 15'h4600);
  assign when_VecAlu_l84_3 = (_zz_when_VecAlu_l78_3 < 15'h4700);
  assign b_indices_3 = _zz_b_indices_3;
  assign _zz_when_VecAlu_l78_4 = b_lanes_4[14 : 0];
  assign when_VecAlu_l76_4 = ((b_lanes_4[14 : 10] == 5'h1f) && (b_lanes_4[9 : 0] != 10'h0));
  always @(*) begin
    if(when_VecAlu_l76_4) begin
      _zz_b_indices_4 = 3'b000;
    end else begin
      if(when_VecAlu_l78_4) begin
        _zz_b_indices_4 = 3'b000;
      end else begin
        if(when_VecAlu_l79_4) begin
          _zz_b_indices_4 = 3'b001;
        end else begin
          if(when_VecAlu_l80_4) begin
            _zz_b_indices_4 = 3'b010;
          end else begin
            if(when_VecAlu_l81_4) begin
              _zz_b_indices_4 = 3'b011;
            end else begin
              if(when_VecAlu_l82_4) begin
                _zz_b_indices_4 = 3'b100;
              end else begin
                if(when_VecAlu_l83_4) begin
                  _zz_b_indices_4 = 3'b101;
                end else begin
                  if(when_VecAlu_l84_4) begin
                    _zz_b_indices_4 = 3'b110;
                  end else begin
                    _zz_b_indices_4 = 3'b111;
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_VecAlu_l78_4 = (_zz_when_VecAlu_l78_4 < 15'h3c00);
  assign when_VecAlu_l79_4 = (_zz_when_VecAlu_l78_4 < 15'h4000);
  assign when_VecAlu_l80_4 = (_zz_when_VecAlu_l78_4 < 15'h4200);
  assign when_VecAlu_l81_4 = (_zz_when_VecAlu_l78_4 < 15'h4400);
  assign when_VecAlu_l82_4 = (_zz_when_VecAlu_l78_4 < 15'h4500);
  assign when_VecAlu_l83_4 = (_zz_when_VecAlu_l78_4 < 15'h4600);
  assign when_VecAlu_l84_4 = (_zz_when_VecAlu_l78_4 < 15'h4700);
  assign b_indices_4 = _zz_b_indices_4;
  assign _zz_when_VecAlu_l78_5 = b_lanes_5[14 : 0];
  assign when_VecAlu_l76_5 = ((b_lanes_5[14 : 10] == 5'h1f) && (b_lanes_5[9 : 0] != 10'h0));
  always @(*) begin
    if(when_VecAlu_l76_5) begin
      _zz_b_indices_5 = 3'b000;
    end else begin
      if(when_VecAlu_l78_5) begin
        _zz_b_indices_5 = 3'b000;
      end else begin
        if(when_VecAlu_l79_5) begin
          _zz_b_indices_5 = 3'b001;
        end else begin
          if(when_VecAlu_l80_5) begin
            _zz_b_indices_5 = 3'b010;
          end else begin
            if(when_VecAlu_l81_5) begin
              _zz_b_indices_5 = 3'b011;
            end else begin
              if(when_VecAlu_l82_5) begin
                _zz_b_indices_5 = 3'b100;
              end else begin
                if(when_VecAlu_l83_5) begin
                  _zz_b_indices_5 = 3'b101;
                end else begin
                  if(when_VecAlu_l84_5) begin
                    _zz_b_indices_5 = 3'b110;
                  end else begin
                    _zz_b_indices_5 = 3'b111;
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_VecAlu_l78_5 = (_zz_when_VecAlu_l78_5 < 15'h3c00);
  assign when_VecAlu_l79_5 = (_zz_when_VecAlu_l78_5 < 15'h4000);
  assign when_VecAlu_l80_5 = (_zz_when_VecAlu_l78_5 < 15'h4200);
  assign when_VecAlu_l81_5 = (_zz_when_VecAlu_l78_5 < 15'h4400);
  assign when_VecAlu_l82_5 = (_zz_when_VecAlu_l78_5 < 15'h4500);
  assign when_VecAlu_l83_5 = (_zz_when_VecAlu_l78_5 < 15'h4600);
  assign when_VecAlu_l84_5 = (_zz_when_VecAlu_l78_5 < 15'h4700);
  assign b_indices_5 = _zz_b_indices_5;
  assign _zz_when_VecAlu_l78_6 = b_lanes_6[14 : 0];
  assign when_VecAlu_l76_6 = ((b_lanes_6[14 : 10] == 5'h1f) && (b_lanes_6[9 : 0] != 10'h0));
  always @(*) begin
    if(when_VecAlu_l76_6) begin
      _zz_b_indices_6 = 3'b000;
    end else begin
      if(when_VecAlu_l78_6) begin
        _zz_b_indices_6 = 3'b000;
      end else begin
        if(when_VecAlu_l79_6) begin
          _zz_b_indices_6 = 3'b001;
        end else begin
          if(when_VecAlu_l80_6) begin
            _zz_b_indices_6 = 3'b010;
          end else begin
            if(when_VecAlu_l81_6) begin
              _zz_b_indices_6 = 3'b011;
            end else begin
              if(when_VecAlu_l82_6) begin
                _zz_b_indices_6 = 3'b100;
              end else begin
                if(when_VecAlu_l83_6) begin
                  _zz_b_indices_6 = 3'b101;
                end else begin
                  if(when_VecAlu_l84_6) begin
                    _zz_b_indices_6 = 3'b110;
                  end else begin
                    _zz_b_indices_6 = 3'b111;
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_VecAlu_l78_6 = (_zz_when_VecAlu_l78_6 < 15'h3c00);
  assign when_VecAlu_l79_6 = (_zz_when_VecAlu_l78_6 < 15'h4000);
  assign when_VecAlu_l80_6 = (_zz_when_VecAlu_l78_6 < 15'h4200);
  assign when_VecAlu_l81_6 = (_zz_when_VecAlu_l78_6 < 15'h4400);
  assign when_VecAlu_l82_6 = (_zz_when_VecAlu_l78_6 < 15'h4500);
  assign when_VecAlu_l83_6 = (_zz_when_VecAlu_l78_6 < 15'h4600);
  assign when_VecAlu_l84_6 = (_zz_when_VecAlu_l78_6 < 15'h4700);
  assign b_indices_6 = _zz_b_indices_6;
  assign _zz_when_VecAlu_l78_7 = b_lanes_7[14 : 0];
  assign when_VecAlu_l76_7 = ((b_lanes_7[14 : 10] == 5'h1f) && (b_lanes_7[9 : 0] != 10'h0));
  always @(*) begin
    if(when_VecAlu_l76_7) begin
      _zz_b_indices_7 = 3'b000;
    end else begin
      if(when_VecAlu_l78_7) begin
        _zz_b_indices_7 = 3'b000;
      end else begin
        if(when_VecAlu_l79_7) begin
          _zz_b_indices_7 = 3'b001;
        end else begin
          if(when_VecAlu_l80_7) begin
            _zz_b_indices_7 = 3'b010;
          end else begin
            if(when_VecAlu_l81_7) begin
              _zz_b_indices_7 = 3'b011;
            end else begin
              if(when_VecAlu_l82_7) begin
                _zz_b_indices_7 = 3'b100;
              end else begin
                if(when_VecAlu_l83_7) begin
                  _zz_b_indices_7 = 3'b101;
                end else begin
                  if(when_VecAlu_l84_7) begin
                    _zz_b_indices_7 = 3'b110;
                  end else begin
                    _zz_b_indices_7 = 3'b111;
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_VecAlu_l78_7 = (_zz_when_VecAlu_l78_7 < 15'h3c00);
  assign when_VecAlu_l79_7 = (_zz_when_VecAlu_l78_7 < 15'h4000);
  assign when_VecAlu_l80_7 = (_zz_when_VecAlu_l78_7 < 15'h4200);
  assign when_VecAlu_l81_7 = (_zz_when_VecAlu_l78_7 < 15'h4400);
  assign when_VecAlu_l82_7 = (_zz_when_VecAlu_l78_7 < 15'h4500);
  assign when_VecAlu_l83_7 = (_zz_when_VecAlu_l78_7 < 15'h4600);
  assign when_VecAlu_l84_7 = (_zz_when_VecAlu_l78_7 < 15'h4700);
  assign b_indices_7 = _zz_b_indices_7;
  assign gather_result_0 = _zz_gather_result_0;
  assign gather_result_1 = _zz_gather_result_1;
  assign gather_result_2 = _zz_gather_result_2;
  assign gather_result_3 = _zz_gather_result_3;
  assign gather_result_4 = _zz_gather_result_4;
  assign gather_result_5 = _zz_gather_result_5;
  assign gather_result_6 = _zz_gather_result_6;
  assign gather_result_7 = _zz_gather_result_7;
  always @(*) begin
    scatter_result_0 = 16'h0;
    if(when_VecAlu_l109) begin
      scatter_result_0 = a_lanes_0;
    end
    if(when_VecAlu_l109_1) begin
      scatter_result_0 = a_lanes_1;
    end
    if(when_VecAlu_l109_2) begin
      scatter_result_0 = a_lanes_2;
    end
    if(when_VecAlu_l109_3) begin
      scatter_result_0 = a_lanes_3;
    end
    if(when_VecAlu_l109_4) begin
      scatter_result_0 = a_lanes_4;
    end
    if(when_VecAlu_l109_5) begin
      scatter_result_0 = a_lanes_5;
    end
    if(when_VecAlu_l109_6) begin
      scatter_result_0 = a_lanes_6;
    end
    if(when_VecAlu_l109_7) begin
      scatter_result_0 = a_lanes_7;
    end
  end

  assign when_VecAlu_l109 = (b_indices_0 == 3'b000);
  assign when_VecAlu_l109_1 = (b_indices_1 == 3'b000);
  assign when_VecAlu_l109_2 = (b_indices_2 == 3'b000);
  assign when_VecAlu_l109_3 = (b_indices_3 == 3'b000);
  assign when_VecAlu_l109_4 = (b_indices_4 == 3'b000);
  assign when_VecAlu_l109_5 = (b_indices_5 == 3'b000);
  assign when_VecAlu_l109_6 = (b_indices_6 == 3'b000);
  assign when_VecAlu_l109_7 = (b_indices_7 == 3'b000);
  always @(*) begin
    scatter_result_1 = 16'h0;
    if(when_VecAlu_l109_8) begin
      scatter_result_1 = a_lanes_0;
    end
    if(when_VecAlu_l109_9) begin
      scatter_result_1 = a_lanes_1;
    end
    if(when_VecAlu_l109_10) begin
      scatter_result_1 = a_lanes_2;
    end
    if(when_VecAlu_l109_11) begin
      scatter_result_1 = a_lanes_3;
    end
    if(when_VecAlu_l109_12) begin
      scatter_result_1 = a_lanes_4;
    end
    if(when_VecAlu_l109_13) begin
      scatter_result_1 = a_lanes_5;
    end
    if(when_VecAlu_l109_14) begin
      scatter_result_1 = a_lanes_6;
    end
    if(when_VecAlu_l109_15) begin
      scatter_result_1 = a_lanes_7;
    end
  end

  assign when_VecAlu_l109_8 = (b_indices_0 == 3'b001);
  assign when_VecAlu_l109_9 = (b_indices_1 == 3'b001);
  assign when_VecAlu_l109_10 = (b_indices_2 == 3'b001);
  assign when_VecAlu_l109_11 = (b_indices_3 == 3'b001);
  assign when_VecAlu_l109_12 = (b_indices_4 == 3'b001);
  assign when_VecAlu_l109_13 = (b_indices_5 == 3'b001);
  assign when_VecAlu_l109_14 = (b_indices_6 == 3'b001);
  assign when_VecAlu_l109_15 = (b_indices_7 == 3'b001);
  always @(*) begin
    scatter_result_2 = 16'h0;
    if(when_VecAlu_l109_16) begin
      scatter_result_2 = a_lanes_0;
    end
    if(when_VecAlu_l109_17) begin
      scatter_result_2 = a_lanes_1;
    end
    if(when_VecAlu_l109_18) begin
      scatter_result_2 = a_lanes_2;
    end
    if(when_VecAlu_l109_19) begin
      scatter_result_2 = a_lanes_3;
    end
    if(when_VecAlu_l109_20) begin
      scatter_result_2 = a_lanes_4;
    end
    if(when_VecAlu_l109_21) begin
      scatter_result_2 = a_lanes_5;
    end
    if(when_VecAlu_l109_22) begin
      scatter_result_2 = a_lanes_6;
    end
    if(when_VecAlu_l109_23) begin
      scatter_result_2 = a_lanes_7;
    end
  end

  assign when_VecAlu_l109_16 = (b_indices_0 == 3'b010);
  assign when_VecAlu_l109_17 = (b_indices_1 == 3'b010);
  assign when_VecAlu_l109_18 = (b_indices_2 == 3'b010);
  assign when_VecAlu_l109_19 = (b_indices_3 == 3'b010);
  assign when_VecAlu_l109_20 = (b_indices_4 == 3'b010);
  assign when_VecAlu_l109_21 = (b_indices_5 == 3'b010);
  assign when_VecAlu_l109_22 = (b_indices_6 == 3'b010);
  assign when_VecAlu_l109_23 = (b_indices_7 == 3'b010);
  always @(*) begin
    scatter_result_3 = 16'h0;
    if(when_VecAlu_l109_24) begin
      scatter_result_3 = a_lanes_0;
    end
    if(when_VecAlu_l109_25) begin
      scatter_result_3 = a_lanes_1;
    end
    if(when_VecAlu_l109_26) begin
      scatter_result_3 = a_lanes_2;
    end
    if(when_VecAlu_l109_27) begin
      scatter_result_3 = a_lanes_3;
    end
    if(when_VecAlu_l109_28) begin
      scatter_result_3 = a_lanes_4;
    end
    if(when_VecAlu_l109_29) begin
      scatter_result_3 = a_lanes_5;
    end
    if(when_VecAlu_l109_30) begin
      scatter_result_3 = a_lanes_6;
    end
    if(when_VecAlu_l109_31) begin
      scatter_result_3 = a_lanes_7;
    end
  end

  assign when_VecAlu_l109_24 = (b_indices_0 == 3'b011);
  assign when_VecAlu_l109_25 = (b_indices_1 == 3'b011);
  assign when_VecAlu_l109_26 = (b_indices_2 == 3'b011);
  assign when_VecAlu_l109_27 = (b_indices_3 == 3'b011);
  assign when_VecAlu_l109_28 = (b_indices_4 == 3'b011);
  assign when_VecAlu_l109_29 = (b_indices_5 == 3'b011);
  assign when_VecAlu_l109_30 = (b_indices_6 == 3'b011);
  assign when_VecAlu_l109_31 = (b_indices_7 == 3'b011);
  always @(*) begin
    scatter_result_4 = 16'h0;
    if(when_VecAlu_l109_32) begin
      scatter_result_4 = a_lanes_0;
    end
    if(when_VecAlu_l109_33) begin
      scatter_result_4 = a_lanes_1;
    end
    if(when_VecAlu_l109_34) begin
      scatter_result_4 = a_lanes_2;
    end
    if(when_VecAlu_l109_35) begin
      scatter_result_4 = a_lanes_3;
    end
    if(when_VecAlu_l109_36) begin
      scatter_result_4 = a_lanes_4;
    end
    if(when_VecAlu_l109_37) begin
      scatter_result_4 = a_lanes_5;
    end
    if(when_VecAlu_l109_38) begin
      scatter_result_4 = a_lanes_6;
    end
    if(when_VecAlu_l109_39) begin
      scatter_result_4 = a_lanes_7;
    end
  end

  assign when_VecAlu_l109_32 = (b_indices_0 == 3'b100);
  assign when_VecAlu_l109_33 = (b_indices_1 == 3'b100);
  assign when_VecAlu_l109_34 = (b_indices_2 == 3'b100);
  assign when_VecAlu_l109_35 = (b_indices_3 == 3'b100);
  assign when_VecAlu_l109_36 = (b_indices_4 == 3'b100);
  assign when_VecAlu_l109_37 = (b_indices_5 == 3'b100);
  assign when_VecAlu_l109_38 = (b_indices_6 == 3'b100);
  assign when_VecAlu_l109_39 = (b_indices_7 == 3'b100);
  always @(*) begin
    scatter_result_5 = 16'h0;
    if(when_VecAlu_l109_40) begin
      scatter_result_5 = a_lanes_0;
    end
    if(when_VecAlu_l109_41) begin
      scatter_result_5 = a_lanes_1;
    end
    if(when_VecAlu_l109_42) begin
      scatter_result_5 = a_lanes_2;
    end
    if(when_VecAlu_l109_43) begin
      scatter_result_5 = a_lanes_3;
    end
    if(when_VecAlu_l109_44) begin
      scatter_result_5 = a_lanes_4;
    end
    if(when_VecAlu_l109_45) begin
      scatter_result_5 = a_lanes_5;
    end
    if(when_VecAlu_l109_46) begin
      scatter_result_5 = a_lanes_6;
    end
    if(when_VecAlu_l109_47) begin
      scatter_result_5 = a_lanes_7;
    end
  end

  assign when_VecAlu_l109_40 = (b_indices_0 == 3'b101);
  assign when_VecAlu_l109_41 = (b_indices_1 == 3'b101);
  assign when_VecAlu_l109_42 = (b_indices_2 == 3'b101);
  assign when_VecAlu_l109_43 = (b_indices_3 == 3'b101);
  assign when_VecAlu_l109_44 = (b_indices_4 == 3'b101);
  assign when_VecAlu_l109_45 = (b_indices_5 == 3'b101);
  assign when_VecAlu_l109_46 = (b_indices_6 == 3'b101);
  assign when_VecAlu_l109_47 = (b_indices_7 == 3'b101);
  always @(*) begin
    scatter_result_6 = 16'h0;
    if(when_VecAlu_l109_48) begin
      scatter_result_6 = a_lanes_0;
    end
    if(when_VecAlu_l109_49) begin
      scatter_result_6 = a_lanes_1;
    end
    if(when_VecAlu_l109_50) begin
      scatter_result_6 = a_lanes_2;
    end
    if(when_VecAlu_l109_51) begin
      scatter_result_6 = a_lanes_3;
    end
    if(when_VecAlu_l109_52) begin
      scatter_result_6 = a_lanes_4;
    end
    if(when_VecAlu_l109_53) begin
      scatter_result_6 = a_lanes_5;
    end
    if(when_VecAlu_l109_54) begin
      scatter_result_6 = a_lanes_6;
    end
    if(when_VecAlu_l109_55) begin
      scatter_result_6 = a_lanes_7;
    end
  end

  assign when_VecAlu_l109_48 = (b_indices_0 == 3'b110);
  assign when_VecAlu_l109_49 = (b_indices_1 == 3'b110);
  assign when_VecAlu_l109_50 = (b_indices_2 == 3'b110);
  assign when_VecAlu_l109_51 = (b_indices_3 == 3'b110);
  assign when_VecAlu_l109_52 = (b_indices_4 == 3'b110);
  assign when_VecAlu_l109_53 = (b_indices_5 == 3'b110);
  assign when_VecAlu_l109_54 = (b_indices_6 == 3'b110);
  assign when_VecAlu_l109_55 = (b_indices_7 == 3'b110);
  always @(*) begin
    scatter_result_7 = 16'h0;
    if(when_VecAlu_l109_56) begin
      scatter_result_7 = a_lanes_0;
    end
    if(when_VecAlu_l109_57) begin
      scatter_result_7 = a_lanes_1;
    end
    if(when_VecAlu_l109_58) begin
      scatter_result_7 = a_lanes_2;
    end
    if(when_VecAlu_l109_59) begin
      scatter_result_7 = a_lanes_3;
    end
    if(when_VecAlu_l109_60) begin
      scatter_result_7 = a_lanes_4;
    end
    if(when_VecAlu_l109_61) begin
      scatter_result_7 = a_lanes_5;
    end
    if(when_VecAlu_l109_62) begin
      scatter_result_7 = a_lanes_6;
    end
    if(when_VecAlu_l109_63) begin
      scatter_result_7 = a_lanes_7;
    end
  end

  assign when_VecAlu_l109_56 = (b_indices_0 == 3'b111);
  assign when_VecAlu_l109_57 = (b_indices_1 == 3'b111);
  assign when_VecAlu_l109_58 = (b_indices_2 == 3'b111);
  assign when_VecAlu_l109_59 = (b_indices_3 == 3'b111);
  assign when_VecAlu_l109_60 = (b_indices_4 == 3'b111);
  assign when_VecAlu_l109_61 = (b_indices_5 == 3'b111);
  assign when_VecAlu_l109_62 = (b_indices_6 == 3'b111);
  assign when_VecAlu_l109_63 = (b_indices_7 == 3'b111);
  assign _zz_scale_result_0_1 = (a_lanes_0[15] ^ b_lanes_0[15]);
  assign _zz_when_Fp16Ops_l70 = (a_lanes_0[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_1 = (b_lanes_0[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_2 = ((a_lanes_0[14 : 10] == 5'h1f) && (a_lanes_0[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_3 = ((b_lanes_0[14 : 10] == 5'h1f) && (b_lanes_0[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68 = (((a_lanes_0[14 : 10] == 5'h1f) && (a_lanes_0[9 : 0] != 10'h0)) || ((b_lanes_0[14 : 10] == 5'h1f) && (b_lanes_0[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68) begin
      _zz_scale_result_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70) begin
        _zz_scale_result_0 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72) begin
          _zz_scale_result_0 = {{_zz_scale_result_0_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74) begin
            _zz_scale_result_0 = {_zz_scale_result_0_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120) begin
              _zz_scale_result_0 = {{_zz_scale_result_0_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122) begin
                _zz_scale_result_0 = {_zz_scale_result_0_1,15'h0};
              end else begin
                _zz_scale_result_0 = {{_zz_scale_result_0_1,_zz__zz_scale_result_0},_zz_scale_result_0_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100 = ({1'b1,a_lanes_0[9 : 0]} * {1'b1,b_lanes_0[9 : 0]});
  assign when_Fp16Ops_l100 = _zz_when_Fp16Ops_l100[21];
  always @(*) begin
    if(when_Fp16Ops_l100) begin
      _zz_when_Fp16Ops_l113 = _zz_when_Fp16Ops_l100[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l113 = _zz_when_Fp16Ops_l100[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l100) begin
      _zz_when_Fp16Ops_l113_1 = _zz_when_Fp16Ops_l100[10];
    end else begin
      _zz_when_Fp16Ops_l113_1 = _zz_when_Fp16Ops_l100[9];
    end
  end

  assign _zz_when_Fp16Ops_l113_2 = (_zz__zz_when_Fp16Ops_l113_2 + _zz__zz_when_Fp16Ops_l113_2_1);
  assign when_Fp16Ops_l113 = _zz_when_Fp16Ops_l113_2[10];
  assign _zz_when_Fp16Ops_l120 = ($signed(_zz__zz_when_Fp16Ops_l120) + $signed(_zz__zz_when_Fp16Ops_l120_12));
  always @(*) begin
    if(when_Fp16Ops_l113) begin
      _zz_scale_result_0_2 = 10'h0;
    end else begin
      _zz_scale_result_0_2 = _zz_when_Fp16Ops_l113_2[9 : 0];
    end
  end

  assign when_Fp16Ops_l120 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120));
  assign when_Fp16Ops_l122 = ($signed(_zz_when_Fp16Ops_l120) <= $signed(8'h0));
  assign when_Fp16Ops_l70 = ((_zz_when_Fp16Ops_l70_2 && _zz_when_Fp16Ops_l70_1) || (_zz_when_Fp16Ops_l70 && _zz_when_Fp16Ops_l70_3));
  assign when_Fp16Ops_l72 = (_zz_when_Fp16Ops_l70_2 || _zz_when_Fp16Ops_l70_3);
  assign when_Fp16Ops_l74 = (_zz_when_Fp16Ops_l70 || _zz_when_Fp16Ops_l70_1);
  assign scale_result_0 = _zz_scale_result_0;
  assign _zz_scale_result_1_1 = (a_lanes_1[15] ^ b_lanes_0[15]);
  assign _zz_when_Fp16Ops_l70_4 = (a_lanes_1[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_5 = (b_lanes_0[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_6 = ((a_lanes_1[14 : 10] == 5'h1f) && (a_lanes_1[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_7 = ((b_lanes_0[14 : 10] == 5'h1f) && (b_lanes_0[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_1 = (((a_lanes_1[14 : 10] == 5'h1f) && (a_lanes_1[9 : 0] != 10'h0)) || ((b_lanes_0[14 : 10] == 5'h1f) && (b_lanes_0[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_1) begin
      _zz_scale_result_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_1) begin
        _zz_scale_result_1 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_1) begin
          _zz_scale_result_1 = {{_zz_scale_result_1_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_1) begin
            _zz_scale_result_1 = {_zz_scale_result_1_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_1) begin
              _zz_scale_result_1 = {{_zz_scale_result_1_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_1) begin
                _zz_scale_result_1 = {_zz_scale_result_1_1,15'h0};
              end else begin
                _zz_scale_result_1 = {{_zz_scale_result_1_1,_zz__zz_scale_result_1},_zz_scale_result_1_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100_1 = ({1'b1,a_lanes_1[9 : 0]} * {1'b1,b_lanes_0[9 : 0]});
  assign when_Fp16Ops_l100_1 = _zz_when_Fp16Ops_l100_1[21];
  always @(*) begin
    if(when_Fp16Ops_l100_1) begin
      _zz_when_Fp16Ops_l113_3 = _zz_when_Fp16Ops_l100_1[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l113_3 = _zz_when_Fp16Ops_l100_1[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l100_1) begin
      _zz_when_Fp16Ops_l113_4 = _zz_when_Fp16Ops_l100_1[10];
    end else begin
      _zz_when_Fp16Ops_l113_4 = _zz_when_Fp16Ops_l100_1[9];
    end
  end

  assign _zz_when_Fp16Ops_l113_5 = (_zz__zz_when_Fp16Ops_l113_5 + _zz__zz_when_Fp16Ops_l113_5_1);
  assign when_Fp16Ops_l113_1 = _zz_when_Fp16Ops_l113_5[10];
  assign _zz_when_Fp16Ops_l120_1 = ($signed(_zz__zz_when_Fp16Ops_l120_1_1) + $signed(_zz__zz_when_Fp16Ops_l120_1_13));
  always @(*) begin
    if(when_Fp16Ops_l113_1) begin
      _zz_scale_result_1_2 = 10'h0;
    end else begin
      _zz_scale_result_1_2 = _zz_when_Fp16Ops_l113_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_1 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_1));
  assign when_Fp16Ops_l122_1 = ($signed(_zz_when_Fp16Ops_l120_1) <= $signed(8'h0));
  assign when_Fp16Ops_l70_1 = ((_zz_when_Fp16Ops_l70_6 && _zz_when_Fp16Ops_l70_5) || (_zz_when_Fp16Ops_l70_4 && _zz_when_Fp16Ops_l70_7));
  assign when_Fp16Ops_l72_1 = (_zz_when_Fp16Ops_l70_6 || _zz_when_Fp16Ops_l70_7);
  assign when_Fp16Ops_l74_1 = (_zz_when_Fp16Ops_l70_4 || _zz_when_Fp16Ops_l70_5);
  assign scale_result_1 = _zz_scale_result_1;
  assign _zz_scale_result_2_1 = (a_lanes_2[15] ^ b_lanes_0[15]);
  assign _zz_when_Fp16Ops_l70_8 = (a_lanes_2[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_9 = (b_lanes_0[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_10 = ((a_lanes_2[14 : 10] == 5'h1f) && (a_lanes_2[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_11 = ((b_lanes_0[14 : 10] == 5'h1f) && (b_lanes_0[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_2 = (((a_lanes_2[14 : 10] == 5'h1f) && (a_lanes_2[9 : 0] != 10'h0)) || ((b_lanes_0[14 : 10] == 5'h1f) && (b_lanes_0[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_2) begin
      _zz_scale_result_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_2) begin
        _zz_scale_result_2 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_2) begin
          _zz_scale_result_2 = {{_zz_scale_result_2_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_2) begin
            _zz_scale_result_2 = {_zz_scale_result_2_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_2) begin
              _zz_scale_result_2 = {{_zz_scale_result_2_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_2) begin
                _zz_scale_result_2 = {_zz_scale_result_2_1,15'h0};
              end else begin
                _zz_scale_result_2 = {{_zz_scale_result_2_1,_zz__zz_scale_result_2},_zz_scale_result_2_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100_2 = ({1'b1,a_lanes_2[9 : 0]} * {1'b1,b_lanes_0[9 : 0]});
  assign when_Fp16Ops_l100_2 = _zz_when_Fp16Ops_l100_2[21];
  always @(*) begin
    if(when_Fp16Ops_l100_2) begin
      _zz_when_Fp16Ops_l113_6 = _zz_when_Fp16Ops_l100_2[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l113_6 = _zz_when_Fp16Ops_l100_2[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l100_2) begin
      _zz_when_Fp16Ops_l113_7 = _zz_when_Fp16Ops_l100_2[10];
    end else begin
      _zz_when_Fp16Ops_l113_7 = _zz_when_Fp16Ops_l100_2[9];
    end
  end

  assign _zz_when_Fp16Ops_l113_8 = (_zz__zz_when_Fp16Ops_l113_8 + _zz__zz_when_Fp16Ops_l113_8_1);
  assign when_Fp16Ops_l113_2 = _zz_when_Fp16Ops_l113_8[10];
  assign _zz_when_Fp16Ops_l120_2 = ($signed(_zz__zz_when_Fp16Ops_l120_2_1) + $signed(_zz__zz_when_Fp16Ops_l120_2_13));
  always @(*) begin
    if(when_Fp16Ops_l113_2) begin
      _zz_scale_result_2_2 = 10'h0;
    end else begin
      _zz_scale_result_2_2 = _zz_when_Fp16Ops_l113_8[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_2 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_2));
  assign when_Fp16Ops_l122_2 = ($signed(_zz_when_Fp16Ops_l120_2) <= $signed(8'h0));
  assign when_Fp16Ops_l70_2 = ((_zz_when_Fp16Ops_l70_10 && _zz_when_Fp16Ops_l70_9) || (_zz_when_Fp16Ops_l70_8 && _zz_when_Fp16Ops_l70_11));
  assign when_Fp16Ops_l72_2 = (_zz_when_Fp16Ops_l70_10 || _zz_when_Fp16Ops_l70_11);
  assign when_Fp16Ops_l74_2 = (_zz_when_Fp16Ops_l70_8 || _zz_when_Fp16Ops_l70_9);
  assign scale_result_2 = _zz_scale_result_2;
  assign _zz_scale_result_3_1 = (a_lanes_3[15] ^ b_lanes_0[15]);
  assign _zz_when_Fp16Ops_l70_12 = (a_lanes_3[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_13 = (b_lanes_0[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_14 = ((a_lanes_3[14 : 10] == 5'h1f) && (a_lanes_3[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_15 = ((b_lanes_0[14 : 10] == 5'h1f) && (b_lanes_0[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_3 = (((a_lanes_3[14 : 10] == 5'h1f) && (a_lanes_3[9 : 0] != 10'h0)) || ((b_lanes_0[14 : 10] == 5'h1f) && (b_lanes_0[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_3) begin
      _zz_scale_result_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_3) begin
        _zz_scale_result_3 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_3) begin
          _zz_scale_result_3 = {{_zz_scale_result_3_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_3) begin
            _zz_scale_result_3 = {_zz_scale_result_3_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_3) begin
              _zz_scale_result_3 = {{_zz_scale_result_3_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_3) begin
                _zz_scale_result_3 = {_zz_scale_result_3_1,15'h0};
              end else begin
                _zz_scale_result_3 = {{_zz_scale_result_3_1,_zz__zz_scale_result_3},_zz_scale_result_3_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100_3 = ({1'b1,a_lanes_3[9 : 0]} * {1'b1,b_lanes_0[9 : 0]});
  assign when_Fp16Ops_l100_3 = _zz_when_Fp16Ops_l100_3[21];
  always @(*) begin
    if(when_Fp16Ops_l100_3) begin
      _zz_when_Fp16Ops_l113_9 = _zz_when_Fp16Ops_l100_3[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l113_9 = _zz_when_Fp16Ops_l100_3[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l100_3) begin
      _zz_when_Fp16Ops_l113_10 = _zz_when_Fp16Ops_l100_3[10];
    end else begin
      _zz_when_Fp16Ops_l113_10 = _zz_when_Fp16Ops_l100_3[9];
    end
  end

  assign _zz_when_Fp16Ops_l113_11 = (_zz__zz_when_Fp16Ops_l113_11 + _zz__zz_when_Fp16Ops_l113_11_1);
  assign when_Fp16Ops_l113_3 = _zz_when_Fp16Ops_l113_11[10];
  assign _zz_when_Fp16Ops_l120_3 = ($signed(_zz__zz_when_Fp16Ops_l120_3_1) + $signed(_zz__zz_when_Fp16Ops_l120_3_13));
  always @(*) begin
    if(when_Fp16Ops_l113_3) begin
      _zz_scale_result_3_2 = 10'h0;
    end else begin
      _zz_scale_result_3_2 = _zz_when_Fp16Ops_l113_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_3 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_3));
  assign when_Fp16Ops_l122_3 = ($signed(_zz_when_Fp16Ops_l120_3) <= $signed(8'h0));
  assign when_Fp16Ops_l70_3 = ((_zz_when_Fp16Ops_l70_14 && _zz_when_Fp16Ops_l70_13) || (_zz_when_Fp16Ops_l70_12 && _zz_when_Fp16Ops_l70_15));
  assign when_Fp16Ops_l72_3 = (_zz_when_Fp16Ops_l70_14 || _zz_when_Fp16Ops_l70_15);
  assign when_Fp16Ops_l74_3 = (_zz_when_Fp16Ops_l70_12 || _zz_when_Fp16Ops_l70_13);
  assign scale_result_3 = _zz_scale_result_3;
  assign _zz_scale_result_4_1 = (a_lanes_4[15] ^ b_lanes_0[15]);
  assign _zz_when_Fp16Ops_l70_16 = (a_lanes_4[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_17 = (b_lanes_0[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_18 = ((a_lanes_4[14 : 10] == 5'h1f) && (a_lanes_4[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_19 = ((b_lanes_0[14 : 10] == 5'h1f) && (b_lanes_0[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_4 = (((a_lanes_4[14 : 10] == 5'h1f) && (a_lanes_4[9 : 0] != 10'h0)) || ((b_lanes_0[14 : 10] == 5'h1f) && (b_lanes_0[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_4) begin
      _zz_scale_result_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_4) begin
        _zz_scale_result_4 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_4) begin
          _zz_scale_result_4 = {{_zz_scale_result_4_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_4) begin
            _zz_scale_result_4 = {_zz_scale_result_4_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_4) begin
              _zz_scale_result_4 = {{_zz_scale_result_4_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_4) begin
                _zz_scale_result_4 = {_zz_scale_result_4_1,15'h0};
              end else begin
                _zz_scale_result_4 = {{_zz_scale_result_4_1,_zz__zz_scale_result_4},_zz_scale_result_4_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100_4 = ({1'b1,a_lanes_4[9 : 0]} * {1'b1,b_lanes_0[9 : 0]});
  assign when_Fp16Ops_l100_4 = _zz_when_Fp16Ops_l100_4[21];
  always @(*) begin
    if(when_Fp16Ops_l100_4) begin
      _zz_when_Fp16Ops_l113_12 = _zz_when_Fp16Ops_l100_4[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l113_12 = _zz_when_Fp16Ops_l100_4[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l100_4) begin
      _zz_when_Fp16Ops_l113_13 = _zz_when_Fp16Ops_l100_4[10];
    end else begin
      _zz_when_Fp16Ops_l113_13 = _zz_when_Fp16Ops_l100_4[9];
    end
  end

  assign _zz_when_Fp16Ops_l113_14 = (_zz__zz_when_Fp16Ops_l113_14 + _zz__zz_when_Fp16Ops_l113_14_1);
  assign when_Fp16Ops_l113_4 = _zz_when_Fp16Ops_l113_14[10];
  assign _zz_when_Fp16Ops_l120_4 = ($signed(_zz__zz_when_Fp16Ops_l120_4_1) + $signed(_zz__zz_when_Fp16Ops_l120_4_13));
  always @(*) begin
    if(when_Fp16Ops_l113_4) begin
      _zz_scale_result_4_2 = 10'h0;
    end else begin
      _zz_scale_result_4_2 = _zz_when_Fp16Ops_l113_14[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_4 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_4));
  assign when_Fp16Ops_l122_4 = ($signed(_zz_when_Fp16Ops_l120_4) <= $signed(8'h0));
  assign when_Fp16Ops_l70_4 = ((_zz_when_Fp16Ops_l70_18 && _zz_when_Fp16Ops_l70_17) || (_zz_when_Fp16Ops_l70_16 && _zz_when_Fp16Ops_l70_19));
  assign when_Fp16Ops_l72_4 = (_zz_when_Fp16Ops_l70_18 || _zz_when_Fp16Ops_l70_19);
  assign when_Fp16Ops_l74_4 = (_zz_when_Fp16Ops_l70_16 || _zz_when_Fp16Ops_l70_17);
  assign scale_result_4 = _zz_scale_result_4;
  assign _zz_scale_result_5_1 = (a_lanes_5[15] ^ b_lanes_0[15]);
  assign _zz_when_Fp16Ops_l70_20 = (a_lanes_5[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_21 = (b_lanes_0[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_22 = ((a_lanes_5[14 : 10] == 5'h1f) && (a_lanes_5[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_23 = ((b_lanes_0[14 : 10] == 5'h1f) && (b_lanes_0[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_5 = (((a_lanes_5[14 : 10] == 5'h1f) && (a_lanes_5[9 : 0] != 10'h0)) || ((b_lanes_0[14 : 10] == 5'h1f) && (b_lanes_0[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_5) begin
      _zz_scale_result_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_5) begin
        _zz_scale_result_5 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_5) begin
          _zz_scale_result_5 = {{_zz_scale_result_5_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_5) begin
            _zz_scale_result_5 = {_zz_scale_result_5_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_5) begin
              _zz_scale_result_5 = {{_zz_scale_result_5_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_5) begin
                _zz_scale_result_5 = {_zz_scale_result_5_1,15'h0};
              end else begin
                _zz_scale_result_5 = {{_zz_scale_result_5_1,_zz__zz_scale_result_5},_zz_scale_result_5_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100_5 = ({1'b1,a_lanes_5[9 : 0]} * {1'b1,b_lanes_0[9 : 0]});
  assign when_Fp16Ops_l100_5 = _zz_when_Fp16Ops_l100_5[21];
  always @(*) begin
    if(when_Fp16Ops_l100_5) begin
      _zz_when_Fp16Ops_l113_15 = _zz_when_Fp16Ops_l100_5[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l113_15 = _zz_when_Fp16Ops_l100_5[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l100_5) begin
      _zz_when_Fp16Ops_l113_16 = _zz_when_Fp16Ops_l100_5[10];
    end else begin
      _zz_when_Fp16Ops_l113_16 = _zz_when_Fp16Ops_l100_5[9];
    end
  end

  assign _zz_when_Fp16Ops_l113_17 = (_zz__zz_when_Fp16Ops_l113_17 + _zz__zz_when_Fp16Ops_l113_17_1);
  assign when_Fp16Ops_l113_5 = _zz_when_Fp16Ops_l113_17[10];
  assign _zz_when_Fp16Ops_l120_5 = ($signed(_zz__zz_when_Fp16Ops_l120_5_1) + $signed(_zz__zz_when_Fp16Ops_l120_5_13));
  always @(*) begin
    if(when_Fp16Ops_l113_5) begin
      _zz_scale_result_5_2 = 10'h0;
    end else begin
      _zz_scale_result_5_2 = _zz_when_Fp16Ops_l113_17[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_5 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_5));
  assign when_Fp16Ops_l122_5 = ($signed(_zz_when_Fp16Ops_l120_5) <= $signed(8'h0));
  assign when_Fp16Ops_l70_5 = ((_zz_when_Fp16Ops_l70_22 && _zz_when_Fp16Ops_l70_21) || (_zz_when_Fp16Ops_l70_20 && _zz_when_Fp16Ops_l70_23));
  assign when_Fp16Ops_l72_5 = (_zz_when_Fp16Ops_l70_22 || _zz_when_Fp16Ops_l70_23);
  assign when_Fp16Ops_l74_5 = (_zz_when_Fp16Ops_l70_20 || _zz_when_Fp16Ops_l70_21);
  assign scale_result_5 = _zz_scale_result_5;
  assign _zz_scale_result_6_1 = (a_lanes_6[15] ^ b_lanes_0[15]);
  assign _zz_when_Fp16Ops_l70_24 = (a_lanes_6[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_25 = (b_lanes_0[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_26 = ((a_lanes_6[14 : 10] == 5'h1f) && (a_lanes_6[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_27 = ((b_lanes_0[14 : 10] == 5'h1f) && (b_lanes_0[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_6 = (((a_lanes_6[14 : 10] == 5'h1f) && (a_lanes_6[9 : 0] != 10'h0)) || ((b_lanes_0[14 : 10] == 5'h1f) && (b_lanes_0[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_6) begin
      _zz_scale_result_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_6) begin
        _zz_scale_result_6 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_6) begin
          _zz_scale_result_6 = {{_zz_scale_result_6_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_6) begin
            _zz_scale_result_6 = {_zz_scale_result_6_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_6) begin
              _zz_scale_result_6 = {{_zz_scale_result_6_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_6) begin
                _zz_scale_result_6 = {_zz_scale_result_6_1,15'h0};
              end else begin
                _zz_scale_result_6 = {{_zz_scale_result_6_1,_zz__zz_scale_result_6},_zz_scale_result_6_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100_6 = ({1'b1,a_lanes_6[9 : 0]} * {1'b1,b_lanes_0[9 : 0]});
  assign when_Fp16Ops_l100_6 = _zz_when_Fp16Ops_l100_6[21];
  always @(*) begin
    if(when_Fp16Ops_l100_6) begin
      _zz_when_Fp16Ops_l113_18 = _zz_when_Fp16Ops_l100_6[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l113_18 = _zz_when_Fp16Ops_l100_6[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l100_6) begin
      _zz_when_Fp16Ops_l113_19 = _zz_when_Fp16Ops_l100_6[10];
    end else begin
      _zz_when_Fp16Ops_l113_19 = _zz_when_Fp16Ops_l100_6[9];
    end
  end

  assign _zz_when_Fp16Ops_l113_20 = (_zz__zz_when_Fp16Ops_l113_20 + _zz__zz_when_Fp16Ops_l113_20_1);
  assign when_Fp16Ops_l113_6 = _zz_when_Fp16Ops_l113_20[10];
  assign _zz_when_Fp16Ops_l120_6 = ($signed(_zz__zz_when_Fp16Ops_l120_6_1) + $signed(_zz__zz_when_Fp16Ops_l120_6_13));
  always @(*) begin
    if(when_Fp16Ops_l113_6) begin
      _zz_scale_result_6_2 = 10'h0;
    end else begin
      _zz_scale_result_6_2 = _zz_when_Fp16Ops_l113_20[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_6 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_6));
  assign when_Fp16Ops_l122_6 = ($signed(_zz_when_Fp16Ops_l120_6) <= $signed(8'h0));
  assign when_Fp16Ops_l70_6 = ((_zz_when_Fp16Ops_l70_26 && _zz_when_Fp16Ops_l70_25) || (_zz_when_Fp16Ops_l70_24 && _zz_when_Fp16Ops_l70_27));
  assign when_Fp16Ops_l72_6 = (_zz_when_Fp16Ops_l70_26 || _zz_when_Fp16Ops_l70_27);
  assign when_Fp16Ops_l74_6 = (_zz_when_Fp16Ops_l70_24 || _zz_when_Fp16Ops_l70_25);
  assign scale_result_6 = _zz_scale_result_6;
  assign _zz_scale_result_7_1 = (a_lanes_7[15] ^ b_lanes_0[15]);
  assign _zz_when_Fp16Ops_l70_28 = (a_lanes_7[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_29 = (b_lanes_0[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_30 = ((a_lanes_7[14 : 10] == 5'h1f) && (a_lanes_7[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_31 = ((b_lanes_0[14 : 10] == 5'h1f) && (b_lanes_0[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_7 = (((a_lanes_7[14 : 10] == 5'h1f) && (a_lanes_7[9 : 0] != 10'h0)) || ((b_lanes_0[14 : 10] == 5'h1f) && (b_lanes_0[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_7) begin
      _zz_scale_result_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_7) begin
        _zz_scale_result_7 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_7) begin
          _zz_scale_result_7 = {{_zz_scale_result_7_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_7) begin
            _zz_scale_result_7 = {_zz_scale_result_7_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_7) begin
              _zz_scale_result_7 = {{_zz_scale_result_7_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_7) begin
                _zz_scale_result_7 = {_zz_scale_result_7_1,15'h0};
              end else begin
                _zz_scale_result_7 = {{_zz_scale_result_7_1,_zz__zz_scale_result_7},_zz_scale_result_7_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100_7 = ({1'b1,a_lanes_7[9 : 0]} * {1'b1,b_lanes_0[9 : 0]});
  assign when_Fp16Ops_l100_7 = _zz_when_Fp16Ops_l100_7[21];
  always @(*) begin
    if(when_Fp16Ops_l100_7) begin
      _zz_when_Fp16Ops_l113_21 = _zz_when_Fp16Ops_l100_7[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l113_21 = _zz_when_Fp16Ops_l100_7[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l100_7) begin
      _zz_when_Fp16Ops_l113_22 = _zz_when_Fp16Ops_l100_7[10];
    end else begin
      _zz_when_Fp16Ops_l113_22 = _zz_when_Fp16Ops_l100_7[9];
    end
  end

  assign _zz_when_Fp16Ops_l113_23 = (_zz__zz_when_Fp16Ops_l113_23 + _zz__zz_when_Fp16Ops_l113_23_1);
  assign when_Fp16Ops_l113_7 = _zz_when_Fp16Ops_l113_23[10];
  assign _zz_when_Fp16Ops_l120_7 = ($signed(_zz__zz_when_Fp16Ops_l120_7_1) + $signed(_zz__zz_when_Fp16Ops_l120_7_13));
  always @(*) begin
    if(when_Fp16Ops_l113_7) begin
      _zz_scale_result_7_2 = 10'h0;
    end else begin
      _zz_scale_result_7_2 = _zz_when_Fp16Ops_l113_23[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_7 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_7));
  assign when_Fp16Ops_l122_7 = ($signed(_zz_when_Fp16Ops_l120_7) <= $signed(8'h0));
  assign when_Fp16Ops_l70_7 = ((_zz_when_Fp16Ops_l70_30 && _zz_when_Fp16Ops_l70_29) || (_zz_when_Fp16Ops_l70_28 && _zz_when_Fp16Ops_l70_31));
  assign when_Fp16Ops_l72_7 = (_zz_when_Fp16Ops_l70_30 || _zz_when_Fp16Ops_l70_31);
  assign when_Fp16Ops_l74_7 = (_zz_when_Fp16Ops_l70_28 || _zz_when_Fp16Ops_l70_29);
  assign scale_result_7 = _zz_scale_result_7;
  assign _zz_when_VecAlu_l136 = b_lanes_0[15];
  assign _zz_when_VecAlu_l136_1 = a_lanes_0[15];
  assign _zz_when_VecAlu_l136_2 = b_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l136_3 = a_lanes_0[14 : 0];
  assign when_VecAlu_l136 = (((((! _zz_when_VecAlu_l136) && _zz_when_VecAlu_l136_1) && (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_0[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l136) && (! _zz_when_VecAlu_l136_1)) && (_zz_when_VecAlu_l136_3 < _zz_when_VecAlu_l136_2))) || ((_zz_when_VecAlu_l136 && _zz_when_VecAlu_l136_1) && (_zz_when_VecAlu_l136_2 < _zz_when_VecAlu_l136_3)));
  assign _zz_when_VecAlu_l138 = a_lanes_0[15];
  assign _zz_when_VecAlu_l138_1 = b_lanes_1[15];
  assign _zz_when_VecAlu_l138_2 = a_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l138_3 = b_lanes_1[14 : 0];
  assign when_VecAlu_l138 = (((((! _zz_when_VecAlu_l138) && _zz_when_VecAlu_l138_1) && (! ((a_lanes_0[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l138) && (! _zz_when_VecAlu_l138_1)) && (_zz_when_VecAlu_l138_3 < _zz_when_VecAlu_l138_2))) || ((_zz_when_VecAlu_l138 && _zz_when_VecAlu_l138_1) && (_zz_when_VecAlu_l138_2 < _zz_when_VecAlu_l138_3)));
  always @(*) begin
    if(when_VecAlu_l136) begin
      clamp_result_0 = b_lanes_0;
    end else begin
      if(when_VecAlu_l138) begin
        clamp_result_0 = b_lanes_1;
      end else begin
        clamp_result_0 = a_lanes_0;
      end
    end
  end

  assign _zz_when_VecAlu_l136_4 = b_lanes_0[15];
  assign _zz_when_VecAlu_l136_5 = a_lanes_1[15];
  assign _zz_when_VecAlu_l136_6 = b_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l136_7 = a_lanes_1[14 : 0];
  assign when_VecAlu_l136_1 = (((((! _zz_when_VecAlu_l136_4) && _zz_when_VecAlu_l136_5) && (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_1[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l136_4) && (! _zz_when_VecAlu_l136_5)) && (_zz_when_VecAlu_l136_7 < _zz_when_VecAlu_l136_6))) || ((_zz_when_VecAlu_l136_4 && _zz_when_VecAlu_l136_5) && (_zz_when_VecAlu_l136_6 < _zz_when_VecAlu_l136_7)));
  assign _zz_when_VecAlu_l138_4 = a_lanes_1[15];
  assign _zz_when_VecAlu_l138_5 = b_lanes_1[15];
  assign _zz_when_VecAlu_l138_6 = a_lanes_1[14 : 0];
  assign _zz_when_VecAlu_l138_7 = b_lanes_1[14 : 0];
  assign when_VecAlu_l138_1 = (((((! _zz_when_VecAlu_l138_4) && _zz_when_VecAlu_l138_5) && (! ((a_lanes_1[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l138_4) && (! _zz_when_VecAlu_l138_5)) && (_zz_when_VecAlu_l138_7 < _zz_when_VecAlu_l138_6))) || ((_zz_when_VecAlu_l138_4 && _zz_when_VecAlu_l138_5) && (_zz_when_VecAlu_l138_6 < _zz_when_VecAlu_l138_7)));
  always @(*) begin
    if(when_VecAlu_l136_1) begin
      clamp_result_1 = b_lanes_0;
    end else begin
      if(when_VecAlu_l138_1) begin
        clamp_result_1 = b_lanes_1;
      end else begin
        clamp_result_1 = a_lanes_1;
      end
    end
  end

  assign _zz_when_VecAlu_l136_8 = b_lanes_0[15];
  assign _zz_when_VecAlu_l136_9 = a_lanes_2[15];
  assign _zz_when_VecAlu_l136_10 = b_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l136_11 = a_lanes_2[14 : 0];
  assign when_VecAlu_l136_2 = (((((! _zz_when_VecAlu_l136_8) && _zz_when_VecAlu_l136_9) && (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_2[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l136_8) && (! _zz_when_VecAlu_l136_9)) && (_zz_when_VecAlu_l136_11 < _zz_when_VecAlu_l136_10))) || ((_zz_when_VecAlu_l136_8 && _zz_when_VecAlu_l136_9) && (_zz_when_VecAlu_l136_10 < _zz_when_VecAlu_l136_11)));
  assign _zz_when_VecAlu_l138_8 = a_lanes_2[15];
  assign _zz_when_VecAlu_l138_9 = b_lanes_1[15];
  assign _zz_when_VecAlu_l138_10 = a_lanes_2[14 : 0];
  assign _zz_when_VecAlu_l138_11 = b_lanes_1[14 : 0];
  assign when_VecAlu_l138_2 = (((((! _zz_when_VecAlu_l138_8) && _zz_when_VecAlu_l138_9) && (! ((a_lanes_2[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l138_8) && (! _zz_when_VecAlu_l138_9)) && (_zz_when_VecAlu_l138_11 < _zz_when_VecAlu_l138_10))) || ((_zz_when_VecAlu_l138_8 && _zz_when_VecAlu_l138_9) && (_zz_when_VecAlu_l138_10 < _zz_when_VecAlu_l138_11)));
  always @(*) begin
    if(when_VecAlu_l136_2) begin
      clamp_result_2 = b_lanes_0;
    end else begin
      if(when_VecAlu_l138_2) begin
        clamp_result_2 = b_lanes_1;
      end else begin
        clamp_result_2 = a_lanes_2;
      end
    end
  end

  assign _zz_when_VecAlu_l136_12 = b_lanes_0[15];
  assign _zz_when_VecAlu_l136_13 = a_lanes_3[15];
  assign _zz_when_VecAlu_l136_14 = b_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l136_15 = a_lanes_3[14 : 0];
  assign when_VecAlu_l136_3 = (((((! _zz_when_VecAlu_l136_12) && _zz_when_VecAlu_l136_13) && (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_3[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l136_12) && (! _zz_when_VecAlu_l136_13)) && (_zz_when_VecAlu_l136_15 < _zz_when_VecAlu_l136_14))) || ((_zz_when_VecAlu_l136_12 && _zz_when_VecAlu_l136_13) && (_zz_when_VecAlu_l136_14 < _zz_when_VecAlu_l136_15)));
  assign _zz_when_VecAlu_l138_12 = a_lanes_3[15];
  assign _zz_when_VecAlu_l138_13 = b_lanes_1[15];
  assign _zz_when_VecAlu_l138_14 = a_lanes_3[14 : 0];
  assign _zz_when_VecAlu_l138_15 = b_lanes_1[14 : 0];
  assign when_VecAlu_l138_3 = (((((! _zz_when_VecAlu_l138_12) && _zz_when_VecAlu_l138_13) && (! ((a_lanes_3[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l138_12) && (! _zz_when_VecAlu_l138_13)) && (_zz_when_VecAlu_l138_15 < _zz_when_VecAlu_l138_14))) || ((_zz_when_VecAlu_l138_12 && _zz_when_VecAlu_l138_13) && (_zz_when_VecAlu_l138_14 < _zz_when_VecAlu_l138_15)));
  always @(*) begin
    if(when_VecAlu_l136_3) begin
      clamp_result_3 = b_lanes_0;
    end else begin
      if(when_VecAlu_l138_3) begin
        clamp_result_3 = b_lanes_1;
      end else begin
        clamp_result_3 = a_lanes_3;
      end
    end
  end

  assign _zz_when_VecAlu_l136_16 = b_lanes_0[15];
  assign _zz_when_VecAlu_l136_17 = a_lanes_4[15];
  assign _zz_when_VecAlu_l136_18 = b_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l136_19 = a_lanes_4[14 : 0];
  assign when_VecAlu_l136_4 = (((((! _zz_when_VecAlu_l136_16) && _zz_when_VecAlu_l136_17) && (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_4[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l136_16) && (! _zz_when_VecAlu_l136_17)) && (_zz_when_VecAlu_l136_19 < _zz_when_VecAlu_l136_18))) || ((_zz_when_VecAlu_l136_16 && _zz_when_VecAlu_l136_17) && (_zz_when_VecAlu_l136_18 < _zz_when_VecAlu_l136_19)));
  assign _zz_when_VecAlu_l138_16 = a_lanes_4[15];
  assign _zz_when_VecAlu_l138_17 = b_lanes_1[15];
  assign _zz_when_VecAlu_l138_18 = a_lanes_4[14 : 0];
  assign _zz_when_VecAlu_l138_19 = b_lanes_1[14 : 0];
  assign when_VecAlu_l138_4 = (((((! _zz_when_VecAlu_l138_16) && _zz_when_VecAlu_l138_17) && (! ((a_lanes_4[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l138_16) && (! _zz_when_VecAlu_l138_17)) && (_zz_when_VecAlu_l138_19 < _zz_when_VecAlu_l138_18))) || ((_zz_when_VecAlu_l138_16 && _zz_when_VecAlu_l138_17) && (_zz_when_VecAlu_l138_18 < _zz_when_VecAlu_l138_19)));
  always @(*) begin
    if(when_VecAlu_l136_4) begin
      clamp_result_4 = b_lanes_0;
    end else begin
      if(when_VecAlu_l138_4) begin
        clamp_result_4 = b_lanes_1;
      end else begin
        clamp_result_4 = a_lanes_4;
      end
    end
  end

  assign _zz_when_VecAlu_l136_20 = b_lanes_0[15];
  assign _zz_when_VecAlu_l136_21 = a_lanes_5[15];
  assign _zz_when_VecAlu_l136_22 = b_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l136_23 = a_lanes_5[14 : 0];
  assign when_VecAlu_l136_5 = (((((! _zz_when_VecAlu_l136_20) && _zz_when_VecAlu_l136_21) && (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_5[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l136_20) && (! _zz_when_VecAlu_l136_21)) && (_zz_when_VecAlu_l136_23 < _zz_when_VecAlu_l136_22))) || ((_zz_when_VecAlu_l136_20 && _zz_when_VecAlu_l136_21) && (_zz_when_VecAlu_l136_22 < _zz_when_VecAlu_l136_23)));
  assign _zz_when_VecAlu_l138_20 = a_lanes_5[15];
  assign _zz_when_VecAlu_l138_21 = b_lanes_1[15];
  assign _zz_when_VecAlu_l138_22 = a_lanes_5[14 : 0];
  assign _zz_when_VecAlu_l138_23 = b_lanes_1[14 : 0];
  assign when_VecAlu_l138_5 = (((((! _zz_when_VecAlu_l138_20) && _zz_when_VecAlu_l138_21) && (! ((a_lanes_5[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l138_20) && (! _zz_when_VecAlu_l138_21)) && (_zz_when_VecAlu_l138_23 < _zz_when_VecAlu_l138_22))) || ((_zz_when_VecAlu_l138_20 && _zz_when_VecAlu_l138_21) && (_zz_when_VecAlu_l138_22 < _zz_when_VecAlu_l138_23)));
  always @(*) begin
    if(when_VecAlu_l136_5) begin
      clamp_result_5 = b_lanes_0;
    end else begin
      if(when_VecAlu_l138_5) begin
        clamp_result_5 = b_lanes_1;
      end else begin
        clamp_result_5 = a_lanes_5;
      end
    end
  end

  assign _zz_when_VecAlu_l136_24 = b_lanes_0[15];
  assign _zz_when_VecAlu_l136_25 = a_lanes_6[15];
  assign _zz_when_VecAlu_l136_26 = b_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l136_27 = a_lanes_6[14 : 0];
  assign when_VecAlu_l136_6 = (((((! _zz_when_VecAlu_l136_24) && _zz_when_VecAlu_l136_25) && (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_6[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l136_24) && (! _zz_when_VecAlu_l136_25)) && (_zz_when_VecAlu_l136_27 < _zz_when_VecAlu_l136_26))) || ((_zz_when_VecAlu_l136_24 && _zz_when_VecAlu_l136_25) && (_zz_when_VecAlu_l136_26 < _zz_when_VecAlu_l136_27)));
  assign _zz_when_VecAlu_l138_24 = a_lanes_6[15];
  assign _zz_when_VecAlu_l138_25 = b_lanes_1[15];
  assign _zz_when_VecAlu_l138_26 = a_lanes_6[14 : 0];
  assign _zz_when_VecAlu_l138_27 = b_lanes_1[14 : 0];
  assign when_VecAlu_l138_6 = (((((! _zz_when_VecAlu_l138_24) && _zz_when_VecAlu_l138_25) && (! ((a_lanes_6[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l138_24) && (! _zz_when_VecAlu_l138_25)) && (_zz_when_VecAlu_l138_27 < _zz_when_VecAlu_l138_26))) || ((_zz_when_VecAlu_l138_24 && _zz_when_VecAlu_l138_25) && (_zz_when_VecAlu_l138_26 < _zz_when_VecAlu_l138_27)));
  always @(*) begin
    if(when_VecAlu_l136_6) begin
      clamp_result_6 = b_lanes_0;
    end else begin
      if(when_VecAlu_l138_6) begin
        clamp_result_6 = b_lanes_1;
      end else begin
        clamp_result_6 = a_lanes_6;
      end
    end
  end

  assign _zz_when_VecAlu_l136_28 = b_lanes_0[15];
  assign _zz_when_VecAlu_l136_29 = a_lanes_7[15];
  assign _zz_when_VecAlu_l136_30 = b_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l136_31 = a_lanes_7[14 : 0];
  assign when_VecAlu_l136_7 = (((((! _zz_when_VecAlu_l136_28) && _zz_when_VecAlu_l136_29) && (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_7[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l136_28) && (! _zz_when_VecAlu_l136_29)) && (_zz_when_VecAlu_l136_31 < _zz_when_VecAlu_l136_30))) || ((_zz_when_VecAlu_l136_28 && _zz_when_VecAlu_l136_29) && (_zz_when_VecAlu_l136_30 < _zz_when_VecAlu_l136_31)));
  assign _zz_when_VecAlu_l138_28 = a_lanes_7[15];
  assign _zz_when_VecAlu_l138_29 = b_lanes_1[15];
  assign _zz_when_VecAlu_l138_30 = a_lanes_7[14 : 0];
  assign _zz_when_VecAlu_l138_31 = b_lanes_1[14 : 0];
  assign when_VecAlu_l138_7 = (((((! _zz_when_VecAlu_l138_28) && _zz_when_VecAlu_l138_29) && (! ((a_lanes_7[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l138_28) && (! _zz_when_VecAlu_l138_29)) && (_zz_when_VecAlu_l138_31 < _zz_when_VecAlu_l138_30))) || ((_zz_when_VecAlu_l138_28 && _zz_when_VecAlu_l138_29) && (_zz_when_VecAlu_l138_30 < _zz_when_VecAlu_l138_31)));
  always @(*) begin
    if(when_VecAlu_l136_7) begin
      clamp_result_7 = b_lanes_0;
    end else begin
      if(when_VecAlu_l138_7) begin
        clamp_result_7 = b_lanes_1;
      end else begin
        clamp_result_7 = a_lanes_7;
      end
    end
  end

  assign _zz_when_VecAlu_l159 = a_lanes_0[3 : 0];
  assign when_VecAlu_l159 = _zz_when_VecAlu_l159[3];
  always @(*) begin
    if(when_VecAlu_l159) begin
      switch_VecAlu_l178 = _zz_switch_VecAlu_l178[3 : 0];
    end else begin
      switch_VecAlu_l178 = _zz_when_VecAlu_l159;
    end
  end

  always @(*) begin
    case(switch_VecAlu_l178)
      4'b0000 : begin
        _zz_cast_i4_f16_result_0 = 15'h0;
      end
      4'b0001 : begin
        _zz_cast_i4_f16_result_0 = 15'h3c00;
      end
      4'b0010 : begin
        _zz_cast_i4_f16_result_0 = 15'h4000;
      end
      4'b0011 : begin
        _zz_cast_i4_f16_result_0 = 15'h4200;
      end
      4'b0100 : begin
        _zz_cast_i4_f16_result_0 = 15'h4400;
      end
      4'b0101 : begin
        _zz_cast_i4_f16_result_0 = 15'h4500;
      end
      4'b0110 : begin
        _zz_cast_i4_f16_result_0 = 15'h4600;
      end
      4'b0111 : begin
        _zz_cast_i4_f16_result_0 = 15'h4700;
      end
      default : begin
        _zz_cast_i4_f16_result_0 = 15'h4800;
      end
    endcase
  end

  assign cast_i4_f16_result_0 = {when_VecAlu_l159,_zz_cast_i4_f16_result_0};
  assign _zz_when_VecAlu_l159_1 = a_lanes_1[3 : 0];
  assign when_VecAlu_l159_1 = _zz_when_VecAlu_l159_1[3];
  always @(*) begin
    if(when_VecAlu_l159_1) begin
      switch_VecAlu_l178_1 = _zz_switch_VecAlu_l178_1[3 : 0];
    end else begin
      switch_VecAlu_l178_1 = _zz_when_VecAlu_l159_1;
    end
  end

  always @(*) begin
    case(switch_VecAlu_l178_1)
      4'b0000 : begin
        _zz_cast_i4_f16_result_1 = 15'h0;
      end
      4'b0001 : begin
        _zz_cast_i4_f16_result_1 = 15'h3c00;
      end
      4'b0010 : begin
        _zz_cast_i4_f16_result_1 = 15'h4000;
      end
      4'b0011 : begin
        _zz_cast_i4_f16_result_1 = 15'h4200;
      end
      4'b0100 : begin
        _zz_cast_i4_f16_result_1 = 15'h4400;
      end
      4'b0101 : begin
        _zz_cast_i4_f16_result_1 = 15'h4500;
      end
      4'b0110 : begin
        _zz_cast_i4_f16_result_1 = 15'h4600;
      end
      4'b0111 : begin
        _zz_cast_i4_f16_result_1 = 15'h4700;
      end
      default : begin
        _zz_cast_i4_f16_result_1 = 15'h4800;
      end
    endcase
  end

  assign cast_i4_f16_result_1 = {when_VecAlu_l159_1,_zz_cast_i4_f16_result_1};
  assign _zz_when_VecAlu_l159_2 = a_lanes_2[3 : 0];
  assign when_VecAlu_l159_2 = _zz_when_VecAlu_l159_2[3];
  always @(*) begin
    if(when_VecAlu_l159_2) begin
      switch_VecAlu_l178_2 = _zz_switch_VecAlu_l178_2[3 : 0];
    end else begin
      switch_VecAlu_l178_2 = _zz_when_VecAlu_l159_2;
    end
  end

  always @(*) begin
    case(switch_VecAlu_l178_2)
      4'b0000 : begin
        _zz_cast_i4_f16_result_2 = 15'h0;
      end
      4'b0001 : begin
        _zz_cast_i4_f16_result_2 = 15'h3c00;
      end
      4'b0010 : begin
        _zz_cast_i4_f16_result_2 = 15'h4000;
      end
      4'b0011 : begin
        _zz_cast_i4_f16_result_2 = 15'h4200;
      end
      4'b0100 : begin
        _zz_cast_i4_f16_result_2 = 15'h4400;
      end
      4'b0101 : begin
        _zz_cast_i4_f16_result_2 = 15'h4500;
      end
      4'b0110 : begin
        _zz_cast_i4_f16_result_2 = 15'h4600;
      end
      4'b0111 : begin
        _zz_cast_i4_f16_result_2 = 15'h4700;
      end
      default : begin
        _zz_cast_i4_f16_result_2 = 15'h4800;
      end
    endcase
  end

  assign cast_i4_f16_result_2 = {when_VecAlu_l159_2,_zz_cast_i4_f16_result_2};
  assign _zz_when_VecAlu_l159_3 = a_lanes_3[3 : 0];
  assign when_VecAlu_l159_3 = _zz_when_VecAlu_l159_3[3];
  always @(*) begin
    if(when_VecAlu_l159_3) begin
      switch_VecAlu_l178_3 = _zz_switch_VecAlu_l178_3[3 : 0];
    end else begin
      switch_VecAlu_l178_3 = _zz_when_VecAlu_l159_3;
    end
  end

  always @(*) begin
    case(switch_VecAlu_l178_3)
      4'b0000 : begin
        _zz_cast_i4_f16_result_3 = 15'h0;
      end
      4'b0001 : begin
        _zz_cast_i4_f16_result_3 = 15'h3c00;
      end
      4'b0010 : begin
        _zz_cast_i4_f16_result_3 = 15'h4000;
      end
      4'b0011 : begin
        _zz_cast_i4_f16_result_3 = 15'h4200;
      end
      4'b0100 : begin
        _zz_cast_i4_f16_result_3 = 15'h4400;
      end
      4'b0101 : begin
        _zz_cast_i4_f16_result_3 = 15'h4500;
      end
      4'b0110 : begin
        _zz_cast_i4_f16_result_3 = 15'h4600;
      end
      4'b0111 : begin
        _zz_cast_i4_f16_result_3 = 15'h4700;
      end
      default : begin
        _zz_cast_i4_f16_result_3 = 15'h4800;
      end
    endcase
  end

  assign cast_i4_f16_result_3 = {when_VecAlu_l159_3,_zz_cast_i4_f16_result_3};
  assign _zz_when_VecAlu_l159_4 = a_lanes_4[3 : 0];
  assign when_VecAlu_l159_4 = _zz_when_VecAlu_l159_4[3];
  always @(*) begin
    if(when_VecAlu_l159_4) begin
      switch_VecAlu_l178_4 = _zz_switch_VecAlu_l178_4[3 : 0];
    end else begin
      switch_VecAlu_l178_4 = _zz_when_VecAlu_l159_4;
    end
  end

  always @(*) begin
    case(switch_VecAlu_l178_4)
      4'b0000 : begin
        _zz_cast_i4_f16_result_4 = 15'h0;
      end
      4'b0001 : begin
        _zz_cast_i4_f16_result_4 = 15'h3c00;
      end
      4'b0010 : begin
        _zz_cast_i4_f16_result_4 = 15'h4000;
      end
      4'b0011 : begin
        _zz_cast_i4_f16_result_4 = 15'h4200;
      end
      4'b0100 : begin
        _zz_cast_i4_f16_result_4 = 15'h4400;
      end
      4'b0101 : begin
        _zz_cast_i4_f16_result_4 = 15'h4500;
      end
      4'b0110 : begin
        _zz_cast_i4_f16_result_4 = 15'h4600;
      end
      4'b0111 : begin
        _zz_cast_i4_f16_result_4 = 15'h4700;
      end
      default : begin
        _zz_cast_i4_f16_result_4 = 15'h4800;
      end
    endcase
  end

  assign cast_i4_f16_result_4 = {when_VecAlu_l159_4,_zz_cast_i4_f16_result_4};
  assign _zz_when_VecAlu_l159_5 = a_lanes_5[3 : 0];
  assign when_VecAlu_l159_5 = _zz_when_VecAlu_l159_5[3];
  always @(*) begin
    if(when_VecAlu_l159_5) begin
      switch_VecAlu_l178_5 = _zz_switch_VecAlu_l178_5[3 : 0];
    end else begin
      switch_VecAlu_l178_5 = _zz_when_VecAlu_l159_5;
    end
  end

  always @(*) begin
    case(switch_VecAlu_l178_5)
      4'b0000 : begin
        _zz_cast_i4_f16_result_5 = 15'h0;
      end
      4'b0001 : begin
        _zz_cast_i4_f16_result_5 = 15'h3c00;
      end
      4'b0010 : begin
        _zz_cast_i4_f16_result_5 = 15'h4000;
      end
      4'b0011 : begin
        _zz_cast_i4_f16_result_5 = 15'h4200;
      end
      4'b0100 : begin
        _zz_cast_i4_f16_result_5 = 15'h4400;
      end
      4'b0101 : begin
        _zz_cast_i4_f16_result_5 = 15'h4500;
      end
      4'b0110 : begin
        _zz_cast_i4_f16_result_5 = 15'h4600;
      end
      4'b0111 : begin
        _zz_cast_i4_f16_result_5 = 15'h4700;
      end
      default : begin
        _zz_cast_i4_f16_result_5 = 15'h4800;
      end
    endcase
  end

  assign cast_i4_f16_result_5 = {when_VecAlu_l159_5,_zz_cast_i4_f16_result_5};
  assign _zz_when_VecAlu_l159_6 = a_lanes_6[3 : 0];
  assign when_VecAlu_l159_6 = _zz_when_VecAlu_l159_6[3];
  always @(*) begin
    if(when_VecAlu_l159_6) begin
      switch_VecAlu_l178_6 = _zz_switch_VecAlu_l178_6[3 : 0];
    end else begin
      switch_VecAlu_l178_6 = _zz_when_VecAlu_l159_6;
    end
  end

  always @(*) begin
    case(switch_VecAlu_l178_6)
      4'b0000 : begin
        _zz_cast_i4_f16_result_6 = 15'h0;
      end
      4'b0001 : begin
        _zz_cast_i4_f16_result_6 = 15'h3c00;
      end
      4'b0010 : begin
        _zz_cast_i4_f16_result_6 = 15'h4000;
      end
      4'b0011 : begin
        _zz_cast_i4_f16_result_6 = 15'h4200;
      end
      4'b0100 : begin
        _zz_cast_i4_f16_result_6 = 15'h4400;
      end
      4'b0101 : begin
        _zz_cast_i4_f16_result_6 = 15'h4500;
      end
      4'b0110 : begin
        _zz_cast_i4_f16_result_6 = 15'h4600;
      end
      4'b0111 : begin
        _zz_cast_i4_f16_result_6 = 15'h4700;
      end
      default : begin
        _zz_cast_i4_f16_result_6 = 15'h4800;
      end
    endcase
  end

  assign cast_i4_f16_result_6 = {when_VecAlu_l159_6,_zz_cast_i4_f16_result_6};
  assign _zz_when_VecAlu_l159_7 = a_lanes_7[3 : 0];
  assign when_VecAlu_l159_7 = _zz_when_VecAlu_l159_7[3];
  always @(*) begin
    if(when_VecAlu_l159_7) begin
      switch_VecAlu_l178_7 = _zz_switch_VecAlu_l178_7[3 : 0];
    end else begin
      switch_VecAlu_l178_7 = _zz_when_VecAlu_l159_7;
    end
  end

  always @(*) begin
    case(switch_VecAlu_l178_7)
      4'b0000 : begin
        _zz_cast_i4_f16_result_7 = 15'h0;
      end
      4'b0001 : begin
        _zz_cast_i4_f16_result_7 = 15'h3c00;
      end
      4'b0010 : begin
        _zz_cast_i4_f16_result_7 = 15'h4000;
      end
      4'b0011 : begin
        _zz_cast_i4_f16_result_7 = 15'h4200;
      end
      4'b0100 : begin
        _zz_cast_i4_f16_result_7 = 15'h4400;
      end
      4'b0101 : begin
        _zz_cast_i4_f16_result_7 = 15'h4500;
      end
      4'b0110 : begin
        _zz_cast_i4_f16_result_7 = 15'h4600;
      end
      4'b0111 : begin
        _zz_cast_i4_f16_result_7 = 15'h4700;
      end
      default : begin
        _zz_cast_i4_f16_result_7 = 15'h4800;
      end
    endcase
  end

  assign cast_i4_f16_result_7 = {when_VecAlu_l159_7,_zz_cast_i4_f16_result_7};
  assign when_VecAlu_l248 = a_lanes_0[15];
  assign when_VecAlu_l260 = (a_lanes_0[14 : 0] == 15'h0);
  assign _zz_when_VecAlu_l236 = {1'b0,a_lanes_0[14 : 0]};
  always @(*) begin
    _zz_cast_f16_i4_result_0 = 4'b1000;
    if(when_VecAlu_l236) begin
      _zz_cast_f16_i4_result_0 = 4'b0000;
    end else begin
      if(when_VecAlu_l237) begin
        _zz_cast_f16_i4_result_0 = 4'b0001;
      end else begin
        if(when_VecAlu_l238) begin
          _zz_cast_f16_i4_result_0 = 4'b0010;
        end else begin
          if(when_VecAlu_l239) begin
            _zz_cast_f16_i4_result_0 = 4'b0011;
          end else begin
            if(when_VecAlu_l240) begin
              _zz_cast_f16_i4_result_0 = 4'b0100;
            end else begin
              if(when_VecAlu_l241) begin
                _zz_cast_f16_i4_result_0 = 4'b0101;
              end else begin
                if(when_VecAlu_l242) begin
                  _zz_cast_f16_i4_result_0 = 4'b0110;
                end else begin
                  if(when_VecAlu_l243) begin
                    _zz_cast_f16_i4_result_0 = 4'b0111;
                  end else begin
                    _zz_cast_f16_i4_result_0 = 4'b1000;
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_VecAlu_l236 = (_zz_when_VecAlu_l236[14 : 0] < 15'h3800);
  assign when_VecAlu_l237 = (_zz_when_VecAlu_l236[14 : 0] < 15'h3e00);
  assign when_VecAlu_l238 = (_zz_when_VecAlu_l236[14 : 0] < 15'h4100);
  assign when_VecAlu_l239 = (_zz_when_VecAlu_l236[14 : 0] < 15'h4300);
  assign when_VecAlu_l240 = (_zz_when_VecAlu_l236[14 : 0] < 15'h4480);
  assign when_VecAlu_l241 = (_zz_when_VecAlu_l236[14 : 0] < 15'h4580);
  assign when_VecAlu_l242 = (_zz_when_VecAlu_l236[14 : 0] < 15'h4680);
  assign when_VecAlu_l243 = (_zz_when_VecAlu_l236[14 : 0] < 15'h4780);
  assign _zz_cast_f16_i4_result_0_2 = 4'b1000;
  always @(*) begin
    if(when_VecAlu_l248) begin
      _zz_cast_f16_i4_result_0_1 = ((_zz_cast_f16_i4_result_0 < _zz_cast_f16_i4_result_0_2) ? _zz_cast_f16_i4_result_0 : _zz_cast_f16_i4_result_0_2);
    end else begin
      _zz_cast_f16_i4_result_0_1 = ((_zz_cast_f16_i4_result_0 < _zz_cast_f16_i4_result_0_3) ? _zz_cast_f16_i4_result_0 : _zz_cast_f16_i4_result_0_3);
    end
  end

  assign _zz_cast_f16_i4_result_0_3 = 4'b0111;
  always @(*) begin
    if(when_VecAlu_l260) begin
      _zz_cast_f16_i4_result_0_4 = 16'h0;
    end else begin
      if(when_VecAlu_l248) begin
        _zz_cast_f16_i4_result_0_4 = (- _zz__zz_cast_f16_i4_result_0_4);
      end else begin
        _zz_cast_f16_i4_result_0_4 = _zz__zz_cast_f16_i4_result_0_4_2;
      end
    end
  end

  assign cast_f16_i4_result_0 = _zz_cast_f16_i4_result_0_4;
  assign when_VecAlu_l248_1 = a_lanes_1[15];
  assign when_VecAlu_l260_1 = (a_lanes_1[14 : 0] == 15'h0);
  assign _zz_when_VecAlu_l236_1 = {1'b0,a_lanes_1[14 : 0]};
  always @(*) begin
    _zz_cast_f16_i4_result_1 = 4'b1000;
    if(when_VecAlu_l236_1) begin
      _zz_cast_f16_i4_result_1 = 4'b0000;
    end else begin
      if(when_VecAlu_l237_1) begin
        _zz_cast_f16_i4_result_1 = 4'b0001;
      end else begin
        if(when_VecAlu_l238_1) begin
          _zz_cast_f16_i4_result_1 = 4'b0010;
        end else begin
          if(when_VecAlu_l239_1) begin
            _zz_cast_f16_i4_result_1 = 4'b0011;
          end else begin
            if(when_VecAlu_l240_1) begin
              _zz_cast_f16_i4_result_1 = 4'b0100;
            end else begin
              if(when_VecAlu_l241_1) begin
                _zz_cast_f16_i4_result_1 = 4'b0101;
              end else begin
                if(when_VecAlu_l242_1) begin
                  _zz_cast_f16_i4_result_1 = 4'b0110;
                end else begin
                  if(when_VecAlu_l243_1) begin
                    _zz_cast_f16_i4_result_1 = 4'b0111;
                  end else begin
                    _zz_cast_f16_i4_result_1 = 4'b1000;
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_VecAlu_l236_1 = (_zz_when_VecAlu_l236_1[14 : 0] < 15'h3800);
  assign when_VecAlu_l237_1 = (_zz_when_VecAlu_l236_1[14 : 0] < 15'h3e00);
  assign when_VecAlu_l238_1 = (_zz_when_VecAlu_l236_1[14 : 0] < 15'h4100);
  assign when_VecAlu_l239_1 = (_zz_when_VecAlu_l236_1[14 : 0] < 15'h4300);
  assign when_VecAlu_l240_1 = (_zz_when_VecAlu_l236_1[14 : 0] < 15'h4480);
  assign when_VecAlu_l241_1 = (_zz_when_VecAlu_l236_1[14 : 0] < 15'h4580);
  assign when_VecAlu_l242_1 = (_zz_when_VecAlu_l236_1[14 : 0] < 15'h4680);
  assign when_VecAlu_l243_1 = (_zz_when_VecAlu_l236_1[14 : 0] < 15'h4780);
  assign _zz_cast_f16_i4_result_1_2 = 4'b1000;
  always @(*) begin
    if(when_VecAlu_l248_1) begin
      _zz_cast_f16_i4_result_1_1 = ((_zz_cast_f16_i4_result_1 < _zz_cast_f16_i4_result_1_2) ? _zz_cast_f16_i4_result_1 : _zz_cast_f16_i4_result_1_2);
    end else begin
      _zz_cast_f16_i4_result_1_1 = ((_zz_cast_f16_i4_result_1 < _zz_cast_f16_i4_result_1_3) ? _zz_cast_f16_i4_result_1 : _zz_cast_f16_i4_result_1_3);
    end
  end

  assign _zz_cast_f16_i4_result_1_3 = 4'b0111;
  always @(*) begin
    if(when_VecAlu_l260_1) begin
      _zz_cast_f16_i4_result_1_4 = 16'h0;
    end else begin
      if(when_VecAlu_l248_1) begin
        _zz_cast_f16_i4_result_1_4 = (- _zz__zz_cast_f16_i4_result_1_4);
      end else begin
        _zz_cast_f16_i4_result_1_4 = _zz__zz_cast_f16_i4_result_1_4_2;
      end
    end
  end

  assign cast_f16_i4_result_1 = _zz_cast_f16_i4_result_1_4;
  assign when_VecAlu_l248_2 = a_lanes_2[15];
  assign when_VecAlu_l260_2 = (a_lanes_2[14 : 0] == 15'h0);
  assign _zz_when_VecAlu_l236_2 = {1'b0,a_lanes_2[14 : 0]};
  always @(*) begin
    _zz_cast_f16_i4_result_2 = 4'b1000;
    if(when_VecAlu_l236_2) begin
      _zz_cast_f16_i4_result_2 = 4'b0000;
    end else begin
      if(when_VecAlu_l237_2) begin
        _zz_cast_f16_i4_result_2 = 4'b0001;
      end else begin
        if(when_VecAlu_l238_2) begin
          _zz_cast_f16_i4_result_2 = 4'b0010;
        end else begin
          if(when_VecAlu_l239_2) begin
            _zz_cast_f16_i4_result_2 = 4'b0011;
          end else begin
            if(when_VecAlu_l240_2) begin
              _zz_cast_f16_i4_result_2 = 4'b0100;
            end else begin
              if(when_VecAlu_l241_2) begin
                _zz_cast_f16_i4_result_2 = 4'b0101;
              end else begin
                if(when_VecAlu_l242_2) begin
                  _zz_cast_f16_i4_result_2 = 4'b0110;
                end else begin
                  if(when_VecAlu_l243_2) begin
                    _zz_cast_f16_i4_result_2 = 4'b0111;
                  end else begin
                    _zz_cast_f16_i4_result_2 = 4'b1000;
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_VecAlu_l236_2 = (_zz_when_VecAlu_l236_2[14 : 0] < 15'h3800);
  assign when_VecAlu_l237_2 = (_zz_when_VecAlu_l236_2[14 : 0] < 15'h3e00);
  assign when_VecAlu_l238_2 = (_zz_when_VecAlu_l236_2[14 : 0] < 15'h4100);
  assign when_VecAlu_l239_2 = (_zz_when_VecAlu_l236_2[14 : 0] < 15'h4300);
  assign when_VecAlu_l240_2 = (_zz_when_VecAlu_l236_2[14 : 0] < 15'h4480);
  assign when_VecAlu_l241_2 = (_zz_when_VecAlu_l236_2[14 : 0] < 15'h4580);
  assign when_VecAlu_l242_2 = (_zz_when_VecAlu_l236_2[14 : 0] < 15'h4680);
  assign when_VecAlu_l243_2 = (_zz_when_VecAlu_l236_2[14 : 0] < 15'h4780);
  assign _zz_cast_f16_i4_result_2_2 = 4'b1000;
  always @(*) begin
    if(when_VecAlu_l248_2) begin
      _zz_cast_f16_i4_result_2_1 = ((_zz_cast_f16_i4_result_2 < _zz_cast_f16_i4_result_2_2) ? _zz_cast_f16_i4_result_2 : _zz_cast_f16_i4_result_2_2);
    end else begin
      _zz_cast_f16_i4_result_2_1 = ((_zz_cast_f16_i4_result_2 < _zz_cast_f16_i4_result_2_3) ? _zz_cast_f16_i4_result_2 : _zz_cast_f16_i4_result_2_3);
    end
  end

  assign _zz_cast_f16_i4_result_2_3 = 4'b0111;
  always @(*) begin
    if(when_VecAlu_l260_2) begin
      _zz_cast_f16_i4_result_2_4 = 16'h0;
    end else begin
      if(when_VecAlu_l248_2) begin
        _zz_cast_f16_i4_result_2_4 = (- _zz__zz_cast_f16_i4_result_2_4);
      end else begin
        _zz_cast_f16_i4_result_2_4 = _zz__zz_cast_f16_i4_result_2_4_2;
      end
    end
  end

  assign cast_f16_i4_result_2 = _zz_cast_f16_i4_result_2_4;
  assign when_VecAlu_l248_3 = a_lanes_3[15];
  assign when_VecAlu_l260_3 = (a_lanes_3[14 : 0] == 15'h0);
  assign _zz_when_VecAlu_l236_3 = {1'b0,a_lanes_3[14 : 0]};
  always @(*) begin
    _zz_cast_f16_i4_result_3 = 4'b1000;
    if(when_VecAlu_l236_3) begin
      _zz_cast_f16_i4_result_3 = 4'b0000;
    end else begin
      if(when_VecAlu_l237_3) begin
        _zz_cast_f16_i4_result_3 = 4'b0001;
      end else begin
        if(when_VecAlu_l238_3) begin
          _zz_cast_f16_i4_result_3 = 4'b0010;
        end else begin
          if(when_VecAlu_l239_3) begin
            _zz_cast_f16_i4_result_3 = 4'b0011;
          end else begin
            if(when_VecAlu_l240_3) begin
              _zz_cast_f16_i4_result_3 = 4'b0100;
            end else begin
              if(when_VecAlu_l241_3) begin
                _zz_cast_f16_i4_result_3 = 4'b0101;
              end else begin
                if(when_VecAlu_l242_3) begin
                  _zz_cast_f16_i4_result_3 = 4'b0110;
                end else begin
                  if(when_VecAlu_l243_3) begin
                    _zz_cast_f16_i4_result_3 = 4'b0111;
                  end else begin
                    _zz_cast_f16_i4_result_3 = 4'b1000;
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_VecAlu_l236_3 = (_zz_when_VecAlu_l236_3[14 : 0] < 15'h3800);
  assign when_VecAlu_l237_3 = (_zz_when_VecAlu_l236_3[14 : 0] < 15'h3e00);
  assign when_VecAlu_l238_3 = (_zz_when_VecAlu_l236_3[14 : 0] < 15'h4100);
  assign when_VecAlu_l239_3 = (_zz_when_VecAlu_l236_3[14 : 0] < 15'h4300);
  assign when_VecAlu_l240_3 = (_zz_when_VecAlu_l236_3[14 : 0] < 15'h4480);
  assign when_VecAlu_l241_3 = (_zz_when_VecAlu_l236_3[14 : 0] < 15'h4580);
  assign when_VecAlu_l242_3 = (_zz_when_VecAlu_l236_3[14 : 0] < 15'h4680);
  assign when_VecAlu_l243_3 = (_zz_when_VecAlu_l236_3[14 : 0] < 15'h4780);
  assign _zz_cast_f16_i4_result_3_2 = 4'b1000;
  always @(*) begin
    if(when_VecAlu_l248_3) begin
      _zz_cast_f16_i4_result_3_1 = ((_zz_cast_f16_i4_result_3 < _zz_cast_f16_i4_result_3_2) ? _zz_cast_f16_i4_result_3 : _zz_cast_f16_i4_result_3_2);
    end else begin
      _zz_cast_f16_i4_result_3_1 = ((_zz_cast_f16_i4_result_3 < _zz_cast_f16_i4_result_3_3) ? _zz_cast_f16_i4_result_3 : _zz_cast_f16_i4_result_3_3);
    end
  end

  assign _zz_cast_f16_i4_result_3_3 = 4'b0111;
  always @(*) begin
    if(when_VecAlu_l260_3) begin
      _zz_cast_f16_i4_result_3_4 = 16'h0;
    end else begin
      if(when_VecAlu_l248_3) begin
        _zz_cast_f16_i4_result_3_4 = (- _zz__zz_cast_f16_i4_result_3_4);
      end else begin
        _zz_cast_f16_i4_result_3_4 = _zz__zz_cast_f16_i4_result_3_4_2;
      end
    end
  end

  assign cast_f16_i4_result_3 = _zz_cast_f16_i4_result_3_4;
  assign when_VecAlu_l248_4 = a_lanes_4[15];
  assign when_VecAlu_l260_4 = (a_lanes_4[14 : 0] == 15'h0);
  assign _zz_when_VecAlu_l236_4 = {1'b0,a_lanes_4[14 : 0]};
  always @(*) begin
    _zz_cast_f16_i4_result_4 = 4'b1000;
    if(when_VecAlu_l236_4) begin
      _zz_cast_f16_i4_result_4 = 4'b0000;
    end else begin
      if(when_VecAlu_l237_4) begin
        _zz_cast_f16_i4_result_4 = 4'b0001;
      end else begin
        if(when_VecAlu_l238_4) begin
          _zz_cast_f16_i4_result_4 = 4'b0010;
        end else begin
          if(when_VecAlu_l239_4) begin
            _zz_cast_f16_i4_result_4 = 4'b0011;
          end else begin
            if(when_VecAlu_l240_4) begin
              _zz_cast_f16_i4_result_4 = 4'b0100;
            end else begin
              if(when_VecAlu_l241_4) begin
                _zz_cast_f16_i4_result_4 = 4'b0101;
              end else begin
                if(when_VecAlu_l242_4) begin
                  _zz_cast_f16_i4_result_4 = 4'b0110;
                end else begin
                  if(when_VecAlu_l243_4) begin
                    _zz_cast_f16_i4_result_4 = 4'b0111;
                  end else begin
                    _zz_cast_f16_i4_result_4 = 4'b1000;
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_VecAlu_l236_4 = (_zz_when_VecAlu_l236_4[14 : 0] < 15'h3800);
  assign when_VecAlu_l237_4 = (_zz_when_VecAlu_l236_4[14 : 0] < 15'h3e00);
  assign when_VecAlu_l238_4 = (_zz_when_VecAlu_l236_4[14 : 0] < 15'h4100);
  assign when_VecAlu_l239_4 = (_zz_when_VecAlu_l236_4[14 : 0] < 15'h4300);
  assign when_VecAlu_l240_4 = (_zz_when_VecAlu_l236_4[14 : 0] < 15'h4480);
  assign when_VecAlu_l241_4 = (_zz_when_VecAlu_l236_4[14 : 0] < 15'h4580);
  assign when_VecAlu_l242_4 = (_zz_when_VecAlu_l236_4[14 : 0] < 15'h4680);
  assign when_VecAlu_l243_4 = (_zz_when_VecAlu_l236_4[14 : 0] < 15'h4780);
  assign _zz_cast_f16_i4_result_4_2 = 4'b1000;
  always @(*) begin
    if(when_VecAlu_l248_4) begin
      _zz_cast_f16_i4_result_4_1 = ((_zz_cast_f16_i4_result_4 < _zz_cast_f16_i4_result_4_2) ? _zz_cast_f16_i4_result_4 : _zz_cast_f16_i4_result_4_2);
    end else begin
      _zz_cast_f16_i4_result_4_1 = ((_zz_cast_f16_i4_result_4 < _zz_cast_f16_i4_result_4_3) ? _zz_cast_f16_i4_result_4 : _zz_cast_f16_i4_result_4_3);
    end
  end

  assign _zz_cast_f16_i4_result_4_3 = 4'b0111;
  always @(*) begin
    if(when_VecAlu_l260_4) begin
      _zz_cast_f16_i4_result_4_4 = 16'h0;
    end else begin
      if(when_VecAlu_l248_4) begin
        _zz_cast_f16_i4_result_4_4 = (- _zz__zz_cast_f16_i4_result_4_4);
      end else begin
        _zz_cast_f16_i4_result_4_4 = _zz__zz_cast_f16_i4_result_4_4_2;
      end
    end
  end

  assign cast_f16_i4_result_4 = _zz_cast_f16_i4_result_4_4;
  assign when_VecAlu_l248_5 = a_lanes_5[15];
  assign when_VecAlu_l260_5 = (a_lanes_5[14 : 0] == 15'h0);
  assign _zz_when_VecAlu_l236_5 = {1'b0,a_lanes_5[14 : 0]};
  always @(*) begin
    _zz_cast_f16_i4_result_5 = 4'b1000;
    if(when_VecAlu_l236_5) begin
      _zz_cast_f16_i4_result_5 = 4'b0000;
    end else begin
      if(when_VecAlu_l237_5) begin
        _zz_cast_f16_i4_result_5 = 4'b0001;
      end else begin
        if(when_VecAlu_l238_5) begin
          _zz_cast_f16_i4_result_5 = 4'b0010;
        end else begin
          if(when_VecAlu_l239_5) begin
            _zz_cast_f16_i4_result_5 = 4'b0011;
          end else begin
            if(when_VecAlu_l240_5) begin
              _zz_cast_f16_i4_result_5 = 4'b0100;
            end else begin
              if(when_VecAlu_l241_5) begin
                _zz_cast_f16_i4_result_5 = 4'b0101;
              end else begin
                if(when_VecAlu_l242_5) begin
                  _zz_cast_f16_i4_result_5 = 4'b0110;
                end else begin
                  if(when_VecAlu_l243_5) begin
                    _zz_cast_f16_i4_result_5 = 4'b0111;
                  end else begin
                    _zz_cast_f16_i4_result_5 = 4'b1000;
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_VecAlu_l236_5 = (_zz_when_VecAlu_l236_5[14 : 0] < 15'h3800);
  assign when_VecAlu_l237_5 = (_zz_when_VecAlu_l236_5[14 : 0] < 15'h3e00);
  assign when_VecAlu_l238_5 = (_zz_when_VecAlu_l236_5[14 : 0] < 15'h4100);
  assign when_VecAlu_l239_5 = (_zz_when_VecAlu_l236_5[14 : 0] < 15'h4300);
  assign when_VecAlu_l240_5 = (_zz_when_VecAlu_l236_5[14 : 0] < 15'h4480);
  assign when_VecAlu_l241_5 = (_zz_when_VecAlu_l236_5[14 : 0] < 15'h4580);
  assign when_VecAlu_l242_5 = (_zz_when_VecAlu_l236_5[14 : 0] < 15'h4680);
  assign when_VecAlu_l243_5 = (_zz_when_VecAlu_l236_5[14 : 0] < 15'h4780);
  assign _zz_cast_f16_i4_result_5_2 = 4'b1000;
  always @(*) begin
    if(when_VecAlu_l248_5) begin
      _zz_cast_f16_i4_result_5_1 = ((_zz_cast_f16_i4_result_5 < _zz_cast_f16_i4_result_5_2) ? _zz_cast_f16_i4_result_5 : _zz_cast_f16_i4_result_5_2);
    end else begin
      _zz_cast_f16_i4_result_5_1 = ((_zz_cast_f16_i4_result_5 < _zz_cast_f16_i4_result_5_3) ? _zz_cast_f16_i4_result_5 : _zz_cast_f16_i4_result_5_3);
    end
  end

  assign _zz_cast_f16_i4_result_5_3 = 4'b0111;
  always @(*) begin
    if(when_VecAlu_l260_5) begin
      _zz_cast_f16_i4_result_5_4 = 16'h0;
    end else begin
      if(when_VecAlu_l248_5) begin
        _zz_cast_f16_i4_result_5_4 = (- _zz__zz_cast_f16_i4_result_5_4);
      end else begin
        _zz_cast_f16_i4_result_5_4 = _zz__zz_cast_f16_i4_result_5_4_2;
      end
    end
  end

  assign cast_f16_i4_result_5 = _zz_cast_f16_i4_result_5_4;
  assign when_VecAlu_l248_6 = a_lanes_6[15];
  assign when_VecAlu_l260_6 = (a_lanes_6[14 : 0] == 15'h0);
  assign _zz_when_VecAlu_l236_6 = {1'b0,a_lanes_6[14 : 0]};
  always @(*) begin
    _zz_cast_f16_i4_result_6 = 4'b1000;
    if(when_VecAlu_l236_6) begin
      _zz_cast_f16_i4_result_6 = 4'b0000;
    end else begin
      if(when_VecAlu_l237_6) begin
        _zz_cast_f16_i4_result_6 = 4'b0001;
      end else begin
        if(when_VecAlu_l238_6) begin
          _zz_cast_f16_i4_result_6 = 4'b0010;
        end else begin
          if(when_VecAlu_l239_6) begin
            _zz_cast_f16_i4_result_6 = 4'b0011;
          end else begin
            if(when_VecAlu_l240_6) begin
              _zz_cast_f16_i4_result_6 = 4'b0100;
            end else begin
              if(when_VecAlu_l241_6) begin
                _zz_cast_f16_i4_result_6 = 4'b0101;
              end else begin
                if(when_VecAlu_l242_6) begin
                  _zz_cast_f16_i4_result_6 = 4'b0110;
                end else begin
                  if(when_VecAlu_l243_6) begin
                    _zz_cast_f16_i4_result_6 = 4'b0111;
                  end else begin
                    _zz_cast_f16_i4_result_6 = 4'b1000;
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_VecAlu_l236_6 = (_zz_when_VecAlu_l236_6[14 : 0] < 15'h3800);
  assign when_VecAlu_l237_6 = (_zz_when_VecAlu_l236_6[14 : 0] < 15'h3e00);
  assign when_VecAlu_l238_6 = (_zz_when_VecAlu_l236_6[14 : 0] < 15'h4100);
  assign when_VecAlu_l239_6 = (_zz_when_VecAlu_l236_6[14 : 0] < 15'h4300);
  assign when_VecAlu_l240_6 = (_zz_when_VecAlu_l236_6[14 : 0] < 15'h4480);
  assign when_VecAlu_l241_6 = (_zz_when_VecAlu_l236_6[14 : 0] < 15'h4580);
  assign when_VecAlu_l242_6 = (_zz_when_VecAlu_l236_6[14 : 0] < 15'h4680);
  assign when_VecAlu_l243_6 = (_zz_when_VecAlu_l236_6[14 : 0] < 15'h4780);
  assign _zz_cast_f16_i4_result_6_2 = 4'b1000;
  always @(*) begin
    if(when_VecAlu_l248_6) begin
      _zz_cast_f16_i4_result_6_1 = ((_zz_cast_f16_i4_result_6 < _zz_cast_f16_i4_result_6_2) ? _zz_cast_f16_i4_result_6 : _zz_cast_f16_i4_result_6_2);
    end else begin
      _zz_cast_f16_i4_result_6_1 = ((_zz_cast_f16_i4_result_6 < _zz_cast_f16_i4_result_6_3) ? _zz_cast_f16_i4_result_6 : _zz_cast_f16_i4_result_6_3);
    end
  end

  assign _zz_cast_f16_i4_result_6_3 = 4'b0111;
  always @(*) begin
    if(when_VecAlu_l260_6) begin
      _zz_cast_f16_i4_result_6_4 = 16'h0;
    end else begin
      if(when_VecAlu_l248_6) begin
        _zz_cast_f16_i4_result_6_4 = (- _zz__zz_cast_f16_i4_result_6_4);
      end else begin
        _zz_cast_f16_i4_result_6_4 = _zz__zz_cast_f16_i4_result_6_4_2;
      end
    end
  end

  assign cast_f16_i4_result_6 = _zz_cast_f16_i4_result_6_4;
  assign when_VecAlu_l248_7 = a_lanes_7[15];
  assign when_VecAlu_l260_7 = (a_lanes_7[14 : 0] == 15'h0);
  assign _zz_when_VecAlu_l236_7 = {1'b0,a_lanes_7[14 : 0]};
  always @(*) begin
    _zz_cast_f16_i4_result_7 = 4'b1000;
    if(when_VecAlu_l236_7) begin
      _zz_cast_f16_i4_result_7 = 4'b0000;
    end else begin
      if(when_VecAlu_l237_7) begin
        _zz_cast_f16_i4_result_7 = 4'b0001;
      end else begin
        if(when_VecAlu_l238_7) begin
          _zz_cast_f16_i4_result_7 = 4'b0010;
        end else begin
          if(when_VecAlu_l239_7) begin
            _zz_cast_f16_i4_result_7 = 4'b0011;
          end else begin
            if(when_VecAlu_l240_7) begin
              _zz_cast_f16_i4_result_7 = 4'b0100;
            end else begin
              if(when_VecAlu_l241_7) begin
                _zz_cast_f16_i4_result_7 = 4'b0101;
              end else begin
                if(when_VecAlu_l242_7) begin
                  _zz_cast_f16_i4_result_7 = 4'b0110;
                end else begin
                  if(when_VecAlu_l243_7) begin
                    _zz_cast_f16_i4_result_7 = 4'b0111;
                  end else begin
                    _zz_cast_f16_i4_result_7 = 4'b1000;
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_VecAlu_l236_7 = (_zz_when_VecAlu_l236_7[14 : 0] < 15'h3800);
  assign when_VecAlu_l237_7 = (_zz_when_VecAlu_l236_7[14 : 0] < 15'h3e00);
  assign when_VecAlu_l238_7 = (_zz_when_VecAlu_l236_7[14 : 0] < 15'h4100);
  assign when_VecAlu_l239_7 = (_zz_when_VecAlu_l236_7[14 : 0] < 15'h4300);
  assign when_VecAlu_l240_7 = (_zz_when_VecAlu_l236_7[14 : 0] < 15'h4480);
  assign when_VecAlu_l241_7 = (_zz_when_VecAlu_l236_7[14 : 0] < 15'h4580);
  assign when_VecAlu_l242_7 = (_zz_when_VecAlu_l236_7[14 : 0] < 15'h4680);
  assign when_VecAlu_l243_7 = (_zz_when_VecAlu_l236_7[14 : 0] < 15'h4780);
  assign _zz_cast_f16_i4_result_7_2 = 4'b1000;
  always @(*) begin
    if(when_VecAlu_l248_7) begin
      _zz_cast_f16_i4_result_7_1 = ((_zz_cast_f16_i4_result_7 < _zz_cast_f16_i4_result_7_2) ? _zz_cast_f16_i4_result_7 : _zz_cast_f16_i4_result_7_2);
    end else begin
      _zz_cast_f16_i4_result_7_1 = ((_zz_cast_f16_i4_result_7 < _zz_cast_f16_i4_result_7_3) ? _zz_cast_f16_i4_result_7 : _zz_cast_f16_i4_result_7_3);
    end
  end

  assign _zz_cast_f16_i4_result_7_3 = 4'b0111;
  always @(*) begin
    if(when_VecAlu_l260_7) begin
      _zz_cast_f16_i4_result_7_4 = 16'h0;
    end else begin
      if(when_VecAlu_l248_7) begin
        _zz_cast_f16_i4_result_7_4 = (- _zz__zz_cast_f16_i4_result_7_4);
      end else begin
        _zz_cast_f16_i4_result_7_4 = _zz__zz_cast_f16_i4_result_7_4_2;
      end
    end
  end

  assign cast_f16_i4_result_7 = _zz_cast_f16_i4_result_7_4;
  assign _zz_when_Fp16Ops_l163 = a_lanes_0[15];
  assign _zz_when_Fp16Ops_l163_1 = b_lanes_0[15];
  assign _zz_when_Fp16Ops_l203 = a_lanes_0[14 : 10];
  assign _zz_when_Fp16Ops_l203_1 = b_lanes_0[14 : 10];
  assign when_Fp16Ops_l174 = (a_lanes_0[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176 = (b_lanes_0[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168 = ((a_lanes_0[14 : 10] == 5'h1f) && (a_lanes_0[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170 = ((b_lanes_0[14 : 10] == 5'h1f) && (b_lanes_0[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160 = (((a_lanes_0[14 : 10] == 5'h1f) && (a_lanes_0[9 : 0] != 10'h0)) || ((b_lanes_0[14 : 10] == 5'h1f) && (b_lanes_0[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160) begin
      _zz_add_result_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162) begin
        if(when_Fp16Ops_l163) begin
          _zz_add_result_0 = 16'h7e00;
        end else begin
          _zz_add_result_0 = a_lanes_0;
        end
      end else begin
        if(when_Fp16Ops_l168) begin
          _zz_add_result_0 = a_lanes_0;
        end else begin
          if(when_Fp16Ops_l170) begin
            _zz_add_result_0 = b_lanes_0;
          end else begin
            if(when_Fp16Ops_l172) begin
              _zz_add_result_0 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174) begin
                _zz_add_result_0 = b_lanes_0;
              end else begin
                if(when_Fp16Ops_l176) begin
                  _zz_add_result_0 = a_lanes_0;
                end else begin
                  if(when_Fp16Ops_l222) begin
                    _zz_add_result_0 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294) begin
                      _zz_add_result_0 = {{_zz_when_Fp16Ops_l214_3,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296) begin
                        _zz_add_result_0 = {_zz_when_Fp16Ops_l214_3,15'h0};
                      end else begin
                        _zz_add_result_0 = {{_zz_when_Fp16Ops_l214_3,_zz__zz_add_result_0},_zz_add_result_0_1};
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

  assign when_Fp16Ops_l163 = (_zz_when_Fp16Ops_l163 != _zz_when_Fp16Ops_l163_1);
  assign _zz_when_Fp16Ops_l214 = {1'b1,a_lanes_0[9 : 0]};
  assign _zz_when_Fp16Ops_l214_1 = {1'b1,b_lanes_0[9 : 0]};
  assign _zz_when_Fp16Ops_l214_2 = ((_zz_when_Fp16Ops_l203 < _zz_when_Fp16Ops_l203_1) || ((_zz_when_Fp16Ops_l203_1 == _zz_when_Fp16Ops_l203) && (_zz_when_Fp16Ops_l214 < _zz_when_Fp16Ops_l214_1)));
  assign _zz_when_Fp16Ops_l214_3 = (_zz_when_Fp16Ops_l214_2 ? _zz_when_Fp16Ops_l163_1 : _zz_when_Fp16Ops_l163);
  assign _zz_when_Fp16Ops_l203_2 = (_zz_when_Fp16Ops_l214_2 ? _zz_when_Fp16Ops_l203_1 : _zz_when_Fp16Ops_l203);
  assign _zz_when_Fp16Ops_l203_3 = (_zz_when_Fp16Ops_l203_2 - (_zz_when_Fp16Ops_l214_2 ? _zz_when_Fp16Ops_l203 : _zz_when_Fp16Ops_l203_1));
  assign _zz_when_Fp16Ops_l222 = {(_zz_when_Fp16Ops_l214_2 ? _zz_when_Fp16Ops_l214_1 : _zz_when_Fp16Ops_l214),2'b00};
  assign when_Fp16Ops_l203 = (5'h0d <= _zz_when_Fp16Ops_l203_3);
  always @(*) begin
    if(when_Fp16Ops_l203) begin
      _zz_when_Fp16Ops_l222_1 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_1 = ({(_zz_when_Fp16Ops_l214_2 ? _zz_when_Fp16Ops_l214 : _zz_when_Fp16Ops_l214_1),2'b00} >>> _zz_when_Fp16Ops_l203_3);
    end
  end

  assign when_Fp16Ops_l214 = (_zz_when_Fp16Ops_l214_3 != (_zz_when_Fp16Ops_l214_2 ? _zz_when_Fp16Ops_l163 : _zz_when_Fp16Ops_l163_1));
  always @(*) begin
    if(when_Fp16Ops_l214) begin
      _zz_when_Fp16Ops_l222_2 = (_zz__zz_when_Fp16Ops_l222_2 - _zz__zz_when_Fp16Ops_l222_2_1);
    end else begin
      _zz_when_Fp16Ops_l222_2 = (_zz__zz_when_Fp16Ops_l222_2_2 + _zz__zz_when_Fp16Ops_l222_2_3);
    end
  end

  assign when_Fp16Ops_l222 = (_zz_when_Fp16Ops_l222_2 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l262 = 4'b0000;
    if(when_Fp16Ops_l234) begin
      switch_Fp16Ops_l262 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l235) begin
        switch_Fp16Ops_l262 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l236) begin
          switch_Fp16Ops_l262 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l237) begin
            switch_Fp16Ops_l262 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l238) begin
              switch_Fp16Ops_l262 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l239) begin
                switch_Fp16Ops_l262 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l240) begin
                  switch_Fp16Ops_l262 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l241) begin
                    switch_Fp16Ops_l262 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l242) begin
                      switch_Fp16Ops_l262 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l243) begin
                        switch_Fp16Ops_l262 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l244) begin
                          switch_Fp16Ops_l262 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l245) begin
                            switch_Fp16Ops_l262 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l246) begin
                              switch_Fp16Ops_l262 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l262 = 4'b0000;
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

  assign when_Fp16Ops_l234 = _zz_when_Fp16Ops_l222_2[13];
  assign when_Fp16Ops_l235 = _zz_when_Fp16Ops_l222_2[12];
  assign when_Fp16Ops_l236 = _zz_when_Fp16Ops_l222_2[11];
  assign when_Fp16Ops_l237 = _zz_when_Fp16Ops_l222_2[10];
  assign when_Fp16Ops_l238 = _zz_when_Fp16Ops_l222_2[9];
  assign when_Fp16Ops_l239 = _zz_when_Fp16Ops_l222_2[8];
  assign when_Fp16Ops_l240 = _zz_when_Fp16Ops_l222_2[7];
  assign when_Fp16Ops_l241 = _zz_when_Fp16Ops_l222_2[6];
  assign when_Fp16Ops_l242 = _zz_when_Fp16Ops_l222_2[5];
  assign when_Fp16Ops_l243 = _zz_when_Fp16Ops_l222_2[4];
  assign when_Fp16Ops_l244 = _zz_when_Fp16Ops_l222_2[3];
  assign when_Fp16Ops_l245 = _zz_when_Fp16Ops_l222_2[2];
  assign when_Fp16Ops_l246 = _zz_when_Fp16Ops_l222_2[1];
  always @(*) begin
    case(switch_Fp16Ops_l262)
      4'b1101 : begin
        _zz_when_Fp16Ops_l288 = (_zz_when_Fp16Ops_l222_2 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l288 = _zz_when_Fp16Ops_l222_2;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l288 = (_zz_when_Fp16Ops_l222_2 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l288 = (_zz_when_Fp16Ops_l222_2 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l288 = (_zz_when_Fp16Ops_l222_2 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l288 = (_zz_when_Fp16Ops_l222_2 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l288 = (_zz_when_Fp16Ops_l222_2 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l288 = (_zz_when_Fp16Ops_l222_2 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l288 = (_zz_when_Fp16Ops_l222_2 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l288 = (_zz_when_Fp16Ops_l222_2 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l288 = (_zz_when_Fp16Ops_l222_2 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l288 = (_zz_when_Fp16Ops_l222_2 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l288 = (_zz_when_Fp16Ops_l222_2 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l288 = (_zz_when_Fp16Ops_l222_2 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l288_1 = (_zz__zz_when_Fp16Ops_l288_1 + _zz__zz_when_Fp16Ops_l288_1_2);
  assign when_Fp16Ops_l288 = _zz_when_Fp16Ops_l288_1[10];
  assign _zz_when_Fp16Ops_l294 = ($signed(_zz__zz_when_Fp16Ops_l294) + $signed(_zz__zz_when_Fp16Ops_l294_6));
  always @(*) begin
    if(when_Fp16Ops_l288) begin
      _zz_add_result_0_1 = 10'h0;
    end else begin
      _zz_add_result_0_1 = _zz_when_Fp16Ops_l288_1[9 : 0];
    end
  end

  assign when_Fp16Ops_l294 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294));
  assign when_Fp16Ops_l296 = ($signed(_zz_when_Fp16Ops_l294) <= $signed(8'h0));
  assign when_Fp16Ops_l162 = (when_Fp16Ops_l168 && when_Fp16Ops_l170);
  assign when_Fp16Ops_l172 = (when_Fp16Ops_l174 && when_Fp16Ops_l176);
  assign add_result_0 = _zz_add_result_0;
  assign _zz_when_Fp16Ops_l176 = {(! b_lanes_0[15]),b_lanes_0[14 : 0]};
  assign _zz_when_Fp16Ops_l163_2 = a_lanes_0[15];
  assign _zz_when_Fp16Ops_l163_3 = _zz_when_Fp16Ops_l176[15];
  assign _zz_when_Fp16Ops_l203_4 = a_lanes_0[14 : 10];
  assign _zz_when_Fp16Ops_l203_5 = _zz_when_Fp16Ops_l176[14 : 10];
  assign when_Fp16Ops_l174_1 = (a_lanes_0[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_1 = (_zz_when_Fp16Ops_l176[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_1 = ((a_lanes_0[14 : 10] == 5'h1f) && (a_lanes_0[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_1 = ((_zz_when_Fp16Ops_l176[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l176[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_1 = (((a_lanes_0[14 : 10] == 5'h1f) && (a_lanes_0[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l176[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l176[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_1) begin
      _zz_sub_result_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_1) begin
        if(when_Fp16Ops_l163_1) begin
          _zz_sub_result_0 = 16'h7e00;
        end else begin
          _zz_sub_result_0 = a_lanes_0;
        end
      end else begin
        if(when_Fp16Ops_l168_1) begin
          _zz_sub_result_0 = a_lanes_0;
        end else begin
          if(when_Fp16Ops_l170_1) begin
            _zz_sub_result_0 = _zz_when_Fp16Ops_l176;
          end else begin
            if(when_Fp16Ops_l172_1) begin
              _zz_sub_result_0 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_1) begin
                _zz_sub_result_0 = _zz_when_Fp16Ops_l176;
              end else begin
                if(when_Fp16Ops_l176_1) begin
                  _zz_sub_result_0 = a_lanes_0;
                end else begin
                  if(when_Fp16Ops_l222_1) begin
                    _zz_sub_result_0 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_1) begin
                      _zz_sub_result_0 = {{_zz_when_Fp16Ops_l214_7,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_1) begin
                        _zz_sub_result_0 = {_zz_when_Fp16Ops_l214_7,15'h0};
                      end else begin
                        _zz_sub_result_0 = {{_zz_when_Fp16Ops_l214_7,_zz__zz_sub_result_0},_zz_sub_result_0_1};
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

  assign when_Fp16Ops_l163_1 = (_zz_when_Fp16Ops_l163_2 != _zz_when_Fp16Ops_l163_3);
  assign _zz_when_Fp16Ops_l214_4 = {1'b1,a_lanes_0[9 : 0]};
  assign _zz_when_Fp16Ops_l214_5 = {1'b1,_zz_when_Fp16Ops_l176[9 : 0]};
  assign _zz_when_Fp16Ops_l214_6 = ((_zz_when_Fp16Ops_l203_4 < _zz_when_Fp16Ops_l203_5) || ((_zz_when_Fp16Ops_l203_5 == _zz_when_Fp16Ops_l203_4) && (_zz_when_Fp16Ops_l214_4 < _zz_when_Fp16Ops_l214_5)));
  assign _zz_when_Fp16Ops_l214_7 = (_zz_when_Fp16Ops_l214_6 ? _zz_when_Fp16Ops_l163_3 : _zz_when_Fp16Ops_l163_2);
  assign _zz_when_Fp16Ops_l203_6 = (_zz_when_Fp16Ops_l214_6 ? _zz_when_Fp16Ops_l203_5 : _zz_when_Fp16Ops_l203_4);
  assign _zz_when_Fp16Ops_l203_7 = (_zz_when_Fp16Ops_l203_6 - (_zz_when_Fp16Ops_l214_6 ? _zz_when_Fp16Ops_l203_4 : _zz_when_Fp16Ops_l203_5));
  assign _zz_when_Fp16Ops_l222_3 = {(_zz_when_Fp16Ops_l214_6 ? _zz_when_Fp16Ops_l214_5 : _zz_when_Fp16Ops_l214_4),2'b00};
  assign when_Fp16Ops_l203_1 = (5'h0d <= _zz_when_Fp16Ops_l203_7);
  always @(*) begin
    if(when_Fp16Ops_l203_1) begin
      _zz_when_Fp16Ops_l222_4 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_4 = ({(_zz_when_Fp16Ops_l214_6 ? _zz_when_Fp16Ops_l214_4 : _zz_when_Fp16Ops_l214_5),2'b00} >>> _zz_when_Fp16Ops_l203_7);
    end
  end

  assign when_Fp16Ops_l214_1 = (_zz_when_Fp16Ops_l214_7 != (_zz_when_Fp16Ops_l214_6 ? _zz_when_Fp16Ops_l163_2 : _zz_when_Fp16Ops_l163_3));
  always @(*) begin
    if(when_Fp16Ops_l214_1) begin
      _zz_when_Fp16Ops_l222_5 = (_zz__zz_when_Fp16Ops_l222_5 - _zz__zz_when_Fp16Ops_l222_5_1);
    end else begin
      _zz_when_Fp16Ops_l222_5 = (_zz__zz_when_Fp16Ops_l222_5_2 + _zz__zz_when_Fp16Ops_l222_5_3);
    end
  end

  assign when_Fp16Ops_l222_1 = (_zz_when_Fp16Ops_l222_5 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l262_1 = 4'b0000;
    if(when_Fp16Ops_l234_1) begin
      switch_Fp16Ops_l262_1 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l235_1) begin
        switch_Fp16Ops_l262_1 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l236_1) begin
          switch_Fp16Ops_l262_1 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l237_1) begin
            switch_Fp16Ops_l262_1 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l238_1) begin
              switch_Fp16Ops_l262_1 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l239_1) begin
                switch_Fp16Ops_l262_1 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l240_1) begin
                  switch_Fp16Ops_l262_1 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l241_1) begin
                    switch_Fp16Ops_l262_1 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l242_1) begin
                      switch_Fp16Ops_l262_1 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l243_1) begin
                        switch_Fp16Ops_l262_1 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l244_1) begin
                          switch_Fp16Ops_l262_1 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l245_1) begin
                            switch_Fp16Ops_l262_1 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l246_1) begin
                              switch_Fp16Ops_l262_1 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l262_1 = 4'b0000;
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

  assign when_Fp16Ops_l234_1 = _zz_when_Fp16Ops_l222_5[13];
  assign when_Fp16Ops_l235_1 = _zz_when_Fp16Ops_l222_5[12];
  assign when_Fp16Ops_l236_1 = _zz_when_Fp16Ops_l222_5[11];
  assign when_Fp16Ops_l237_1 = _zz_when_Fp16Ops_l222_5[10];
  assign when_Fp16Ops_l238_1 = _zz_when_Fp16Ops_l222_5[9];
  assign when_Fp16Ops_l239_1 = _zz_when_Fp16Ops_l222_5[8];
  assign when_Fp16Ops_l240_1 = _zz_when_Fp16Ops_l222_5[7];
  assign when_Fp16Ops_l241_1 = _zz_when_Fp16Ops_l222_5[6];
  assign when_Fp16Ops_l242_1 = _zz_when_Fp16Ops_l222_5[5];
  assign when_Fp16Ops_l243_1 = _zz_when_Fp16Ops_l222_5[4];
  assign when_Fp16Ops_l244_1 = _zz_when_Fp16Ops_l222_5[3];
  assign when_Fp16Ops_l245_1 = _zz_when_Fp16Ops_l222_5[2];
  assign when_Fp16Ops_l246_1 = _zz_when_Fp16Ops_l222_5[1];
  always @(*) begin
    case(switch_Fp16Ops_l262_1)
      4'b1101 : begin
        _zz_when_Fp16Ops_l288_2 = (_zz_when_Fp16Ops_l222_5 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l288_2 = _zz_when_Fp16Ops_l222_5;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l288_2 = (_zz_when_Fp16Ops_l222_5 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l288_2 = (_zz_when_Fp16Ops_l222_5 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l288_2 = (_zz_when_Fp16Ops_l222_5 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l288_2 = (_zz_when_Fp16Ops_l222_5 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l288_2 = (_zz_when_Fp16Ops_l222_5 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l288_2 = (_zz_when_Fp16Ops_l222_5 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l288_2 = (_zz_when_Fp16Ops_l222_5 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l288_2 = (_zz_when_Fp16Ops_l222_5 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l288_2 = (_zz_when_Fp16Ops_l222_5 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l288_2 = (_zz_when_Fp16Ops_l222_5 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l288_2 = (_zz_when_Fp16Ops_l222_5 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l288_2 = (_zz_when_Fp16Ops_l222_5 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l288_3 = (_zz__zz_when_Fp16Ops_l288_3 + _zz__zz_when_Fp16Ops_l288_3_2);
  assign when_Fp16Ops_l288_1 = _zz_when_Fp16Ops_l288_3[10];
  assign _zz_when_Fp16Ops_l294_1 = ($signed(_zz__zz_when_Fp16Ops_l294_1_1) + $signed(_zz__zz_when_Fp16Ops_l294_1_7));
  always @(*) begin
    if(when_Fp16Ops_l288_1) begin
      _zz_sub_result_0_1 = 10'h0;
    end else begin
      _zz_sub_result_0_1 = _zz_when_Fp16Ops_l288_3[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_1 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_1));
  assign when_Fp16Ops_l296_1 = ($signed(_zz_when_Fp16Ops_l294_1) <= $signed(8'h0));
  assign when_Fp16Ops_l162_1 = (when_Fp16Ops_l168_1 && when_Fp16Ops_l170_1);
  assign when_Fp16Ops_l172_1 = (when_Fp16Ops_l174_1 && when_Fp16Ops_l176_1);
  assign sub_result_0 = _zz_sub_result_0;
  assign _zz_mul_result_0_1 = (a_lanes_0[15] ^ b_lanes_0[15]);
  assign _zz_when_Fp16Ops_l70_32 = (a_lanes_0[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_33 = (b_lanes_0[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_34 = ((a_lanes_0[14 : 10] == 5'h1f) && (a_lanes_0[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_35 = ((b_lanes_0[14 : 10] == 5'h1f) && (b_lanes_0[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_8 = (((a_lanes_0[14 : 10] == 5'h1f) && (a_lanes_0[9 : 0] != 10'h0)) || ((b_lanes_0[14 : 10] == 5'h1f) && (b_lanes_0[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_8) begin
      _zz_mul_result_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_8) begin
        _zz_mul_result_0 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_8) begin
          _zz_mul_result_0 = {{_zz_mul_result_0_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_8) begin
            _zz_mul_result_0 = {_zz_mul_result_0_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_8) begin
              _zz_mul_result_0 = {{_zz_mul_result_0_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_8) begin
                _zz_mul_result_0 = {_zz_mul_result_0_1,15'h0};
              end else begin
                _zz_mul_result_0 = {{_zz_mul_result_0_1,_zz__zz_mul_result_0},_zz_mul_result_0_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100_8 = ({1'b1,a_lanes_0[9 : 0]} * {1'b1,b_lanes_0[9 : 0]});
  assign when_Fp16Ops_l100_8 = _zz_when_Fp16Ops_l100_8[21];
  always @(*) begin
    if(when_Fp16Ops_l100_8) begin
      _zz_when_Fp16Ops_l113_24 = _zz_when_Fp16Ops_l100_8[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l113_24 = _zz_when_Fp16Ops_l100_8[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l100_8) begin
      _zz_when_Fp16Ops_l113_25 = _zz_when_Fp16Ops_l100_8[10];
    end else begin
      _zz_when_Fp16Ops_l113_25 = _zz_when_Fp16Ops_l100_8[9];
    end
  end

  assign _zz_when_Fp16Ops_l113_26 = (_zz__zz_when_Fp16Ops_l113_26 + _zz__zz_when_Fp16Ops_l113_26_1);
  assign when_Fp16Ops_l113_8 = _zz_when_Fp16Ops_l113_26[10];
  assign _zz_when_Fp16Ops_l120_8 = ($signed(_zz__zz_when_Fp16Ops_l120_8_1) + $signed(_zz__zz_when_Fp16Ops_l120_8_13));
  always @(*) begin
    if(when_Fp16Ops_l113_8) begin
      _zz_mul_result_0_2 = 10'h0;
    end else begin
      _zz_mul_result_0_2 = _zz_when_Fp16Ops_l113_26[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_8 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_8));
  assign when_Fp16Ops_l122_8 = ($signed(_zz_when_Fp16Ops_l120_8) <= $signed(8'h0));
  assign when_Fp16Ops_l70_8 = ((_zz_when_Fp16Ops_l70_34 && _zz_when_Fp16Ops_l70_33) || (_zz_when_Fp16Ops_l70_32 && _zz_when_Fp16Ops_l70_35));
  assign when_Fp16Ops_l72_8 = (_zz_when_Fp16Ops_l70_34 || _zz_when_Fp16Ops_l70_35);
  assign when_Fp16Ops_l74_8 = (_zz_when_Fp16Ops_l70_32 || _zz_when_Fp16Ops_l70_33);
  assign mul_result_0 = _zz_mul_result_0;
  assign _zz_when_Fp16Ops_l163_4 = a_lanes_1[15];
  assign _zz_when_Fp16Ops_l163_5 = b_lanes_1[15];
  assign _zz_when_Fp16Ops_l203_8 = a_lanes_1[14 : 10];
  assign _zz_when_Fp16Ops_l203_9 = b_lanes_1[14 : 10];
  assign when_Fp16Ops_l174_2 = (a_lanes_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_2 = (b_lanes_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_2 = ((a_lanes_1[14 : 10] == 5'h1f) && (a_lanes_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_2 = ((b_lanes_1[14 : 10] == 5'h1f) && (b_lanes_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_2 = (((a_lanes_1[14 : 10] == 5'h1f) && (a_lanes_1[9 : 0] != 10'h0)) || ((b_lanes_1[14 : 10] == 5'h1f) && (b_lanes_1[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_2) begin
      _zz_add_result_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_2) begin
        if(when_Fp16Ops_l163_2) begin
          _zz_add_result_1 = 16'h7e00;
        end else begin
          _zz_add_result_1 = a_lanes_1;
        end
      end else begin
        if(when_Fp16Ops_l168_2) begin
          _zz_add_result_1 = a_lanes_1;
        end else begin
          if(when_Fp16Ops_l170_2) begin
            _zz_add_result_1 = b_lanes_1;
          end else begin
            if(when_Fp16Ops_l172_2) begin
              _zz_add_result_1 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_2) begin
                _zz_add_result_1 = b_lanes_1;
              end else begin
                if(when_Fp16Ops_l176_2) begin
                  _zz_add_result_1 = a_lanes_1;
                end else begin
                  if(when_Fp16Ops_l222_2) begin
                    _zz_add_result_1 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_2) begin
                      _zz_add_result_1 = {{_zz_when_Fp16Ops_l214_11,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_2) begin
                        _zz_add_result_1 = {_zz_when_Fp16Ops_l214_11,15'h0};
                      end else begin
                        _zz_add_result_1 = {{_zz_when_Fp16Ops_l214_11,_zz__zz_add_result_1},_zz_add_result_1_1};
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

  assign when_Fp16Ops_l163_2 = (_zz_when_Fp16Ops_l163_4 != _zz_when_Fp16Ops_l163_5);
  assign _zz_when_Fp16Ops_l214_8 = {1'b1,a_lanes_1[9 : 0]};
  assign _zz_when_Fp16Ops_l214_9 = {1'b1,b_lanes_1[9 : 0]};
  assign _zz_when_Fp16Ops_l214_10 = ((_zz_when_Fp16Ops_l203_8 < _zz_when_Fp16Ops_l203_9) || ((_zz_when_Fp16Ops_l203_9 == _zz_when_Fp16Ops_l203_8) && (_zz_when_Fp16Ops_l214_8 < _zz_when_Fp16Ops_l214_9)));
  assign _zz_when_Fp16Ops_l214_11 = (_zz_when_Fp16Ops_l214_10 ? _zz_when_Fp16Ops_l163_5 : _zz_when_Fp16Ops_l163_4);
  assign _zz_when_Fp16Ops_l203_10 = (_zz_when_Fp16Ops_l214_10 ? _zz_when_Fp16Ops_l203_9 : _zz_when_Fp16Ops_l203_8);
  assign _zz_when_Fp16Ops_l203_11 = (_zz_when_Fp16Ops_l203_10 - (_zz_when_Fp16Ops_l214_10 ? _zz_when_Fp16Ops_l203_8 : _zz_when_Fp16Ops_l203_9));
  assign _zz_when_Fp16Ops_l222_6 = {(_zz_when_Fp16Ops_l214_10 ? _zz_when_Fp16Ops_l214_9 : _zz_when_Fp16Ops_l214_8),2'b00};
  assign when_Fp16Ops_l203_2 = (5'h0d <= _zz_when_Fp16Ops_l203_11);
  always @(*) begin
    if(when_Fp16Ops_l203_2) begin
      _zz_when_Fp16Ops_l222_7 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_7 = ({(_zz_when_Fp16Ops_l214_10 ? _zz_when_Fp16Ops_l214_8 : _zz_when_Fp16Ops_l214_9),2'b00} >>> _zz_when_Fp16Ops_l203_11);
    end
  end

  assign when_Fp16Ops_l214_2 = (_zz_when_Fp16Ops_l214_11 != (_zz_when_Fp16Ops_l214_10 ? _zz_when_Fp16Ops_l163_4 : _zz_when_Fp16Ops_l163_5));
  always @(*) begin
    if(when_Fp16Ops_l214_2) begin
      _zz_when_Fp16Ops_l222_8 = (_zz__zz_when_Fp16Ops_l222_8 - _zz__zz_when_Fp16Ops_l222_8_1);
    end else begin
      _zz_when_Fp16Ops_l222_8 = (_zz__zz_when_Fp16Ops_l222_8_2 + _zz__zz_when_Fp16Ops_l222_8_3);
    end
  end

  assign when_Fp16Ops_l222_2 = (_zz_when_Fp16Ops_l222_8 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l262_2 = 4'b0000;
    if(when_Fp16Ops_l234_2) begin
      switch_Fp16Ops_l262_2 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l235_2) begin
        switch_Fp16Ops_l262_2 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l236_2) begin
          switch_Fp16Ops_l262_2 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l237_2) begin
            switch_Fp16Ops_l262_2 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l238_2) begin
              switch_Fp16Ops_l262_2 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l239_2) begin
                switch_Fp16Ops_l262_2 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l240_2) begin
                  switch_Fp16Ops_l262_2 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l241_2) begin
                    switch_Fp16Ops_l262_2 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l242_2) begin
                      switch_Fp16Ops_l262_2 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l243_2) begin
                        switch_Fp16Ops_l262_2 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l244_2) begin
                          switch_Fp16Ops_l262_2 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l245_2) begin
                            switch_Fp16Ops_l262_2 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l246_2) begin
                              switch_Fp16Ops_l262_2 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l262_2 = 4'b0000;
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

  assign when_Fp16Ops_l234_2 = _zz_when_Fp16Ops_l222_8[13];
  assign when_Fp16Ops_l235_2 = _zz_when_Fp16Ops_l222_8[12];
  assign when_Fp16Ops_l236_2 = _zz_when_Fp16Ops_l222_8[11];
  assign when_Fp16Ops_l237_2 = _zz_when_Fp16Ops_l222_8[10];
  assign when_Fp16Ops_l238_2 = _zz_when_Fp16Ops_l222_8[9];
  assign when_Fp16Ops_l239_2 = _zz_when_Fp16Ops_l222_8[8];
  assign when_Fp16Ops_l240_2 = _zz_when_Fp16Ops_l222_8[7];
  assign when_Fp16Ops_l241_2 = _zz_when_Fp16Ops_l222_8[6];
  assign when_Fp16Ops_l242_2 = _zz_when_Fp16Ops_l222_8[5];
  assign when_Fp16Ops_l243_2 = _zz_when_Fp16Ops_l222_8[4];
  assign when_Fp16Ops_l244_2 = _zz_when_Fp16Ops_l222_8[3];
  assign when_Fp16Ops_l245_2 = _zz_when_Fp16Ops_l222_8[2];
  assign when_Fp16Ops_l246_2 = _zz_when_Fp16Ops_l222_8[1];
  always @(*) begin
    case(switch_Fp16Ops_l262_2)
      4'b1101 : begin
        _zz_when_Fp16Ops_l288_4 = (_zz_when_Fp16Ops_l222_8 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l288_4 = _zz_when_Fp16Ops_l222_8;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l288_4 = (_zz_when_Fp16Ops_l222_8 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l288_4 = (_zz_when_Fp16Ops_l222_8 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l288_4 = (_zz_when_Fp16Ops_l222_8 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l288_4 = (_zz_when_Fp16Ops_l222_8 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l288_4 = (_zz_when_Fp16Ops_l222_8 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l288_4 = (_zz_when_Fp16Ops_l222_8 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l288_4 = (_zz_when_Fp16Ops_l222_8 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l288_4 = (_zz_when_Fp16Ops_l222_8 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l288_4 = (_zz_when_Fp16Ops_l222_8 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l288_4 = (_zz_when_Fp16Ops_l222_8 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l288_4 = (_zz_when_Fp16Ops_l222_8 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l288_4 = (_zz_when_Fp16Ops_l222_8 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l288_5 = (_zz__zz_when_Fp16Ops_l288_5 + _zz__zz_when_Fp16Ops_l288_5_2);
  assign when_Fp16Ops_l288_2 = _zz_when_Fp16Ops_l288_5[10];
  assign _zz_when_Fp16Ops_l294_2 = ($signed(_zz__zz_when_Fp16Ops_l294_2_1) + $signed(_zz__zz_when_Fp16Ops_l294_2_7));
  always @(*) begin
    if(when_Fp16Ops_l288_2) begin
      _zz_add_result_1_1 = 10'h0;
    end else begin
      _zz_add_result_1_1 = _zz_when_Fp16Ops_l288_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_2 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_2));
  assign when_Fp16Ops_l296_2 = ($signed(_zz_when_Fp16Ops_l294_2) <= $signed(8'h0));
  assign when_Fp16Ops_l162_2 = (when_Fp16Ops_l168_2 && when_Fp16Ops_l170_2);
  assign when_Fp16Ops_l172_2 = (when_Fp16Ops_l174_2 && when_Fp16Ops_l176_2);
  assign add_result_1 = _zz_add_result_1;
  assign _zz_when_Fp16Ops_l176_1 = {(! b_lanes_1[15]),b_lanes_1[14 : 0]};
  assign _zz_when_Fp16Ops_l163_6 = a_lanes_1[15];
  assign _zz_when_Fp16Ops_l163_7 = _zz_when_Fp16Ops_l176_1[15];
  assign _zz_when_Fp16Ops_l203_12 = a_lanes_1[14 : 10];
  assign _zz_when_Fp16Ops_l203_13 = _zz_when_Fp16Ops_l176_1[14 : 10];
  assign when_Fp16Ops_l174_3 = (a_lanes_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_3 = (_zz_when_Fp16Ops_l176_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_3 = ((a_lanes_1[14 : 10] == 5'h1f) && (a_lanes_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_3 = ((_zz_when_Fp16Ops_l176_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l176_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_3 = (((a_lanes_1[14 : 10] == 5'h1f) && (a_lanes_1[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l176_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l176_1[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_3) begin
      _zz_sub_result_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_3) begin
        if(when_Fp16Ops_l163_3) begin
          _zz_sub_result_1 = 16'h7e00;
        end else begin
          _zz_sub_result_1 = a_lanes_1;
        end
      end else begin
        if(when_Fp16Ops_l168_3) begin
          _zz_sub_result_1 = a_lanes_1;
        end else begin
          if(when_Fp16Ops_l170_3) begin
            _zz_sub_result_1 = _zz_when_Fp16Ops_l176_1;
          end else begin
            if(when_Fp16Ops_l172_3) begin
              _zz_sub_result_1 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_3) begin
                _zz_sub_result_1 = _zz_when_Fp16Ops_l176_1;
              end else begin
                if(when_Fp16Ops_l176_3) begin
                  _zz_sub_result_1 = a_lanes_1;
                end else begin
                  if(when_Fp16Ops_l222_3) begin
                    _zz_sub_result_1 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_3) begin
                      _zz_sub_result_1 = {{_zz_when_Fp16Ops_l214_15,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_3) begin
                        _zz_sub_result_1 = {_zz_when_Fp16Ops_l214_15,15'h0};
                      end else begin
                        _zz_sub_result_1 = {{_zz_when_Fp16Ops_l214_15,_zz__zz_sub_result_1},_zz_sub_result_1_1};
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

  assign when_Fp16Ops_l163_3 = (_zz_when_Fp16Ops_l163_6 != _zz_when_Fp16Ops_l163_7);
  assign _zz_when_Fp16Ops_l214_12 = {1'b1,a_lanes_1[9 : 0]};
  assign _zz_when_Fp16Ops_l214_13 = {1'b1,_zz_when_Fp16Ops_l176_1[9 : 0]};
  assign _zz_when_Fp16Ops_l214_14 = ((_zz_when_Fp16Ops_l203_12 < _zz_when_Fp16Ops_l203_13) || ((_zz_when_Fp16Ops_l203_13 == _zz_when_Fp16Ops_l203_12) && (_zz_when_Fp16Ops_l214_12 < _zz_when_Fp16Ops_l214_13)));
  assign _zz_when_Fp16Ops_l214_15 = (_zz_when_Fp16Ops_l214_14 ? _zz_when_Fp16Ops_l163_7 : _zz_when_Fp16Ops_l163_6);
  assign _zz_when_Fp16Ops_l203_14 = (_zz_when_Fp16Ops_l214_14 ? _zz_when_Fp16Ops_l203_13 : _zz_when_Fp16Ops_l203_12);
  assign _zz_when_Fp16Ops_l203_15 = (_zz_when_Fp16Ops_l203_14 - (_zz_when_Fp16Ops_l214_14 ? _zz_when_Fp16Ops_l203_12 : _zz_when_Fp16Ops_l203_13));
  assign _zz_when_Fp16Ops_l222_9 = {(_zz_when_Fp16Ops_l214_14 ? _zz_when_Fp16Ops_l214_13 : _zz_when_Fp16Ops_l214_12),2'b00};
  assign when_Fp16Ops_l203_3 = (5'h0d <= _zz_when_Fp16Ops_l203_15);
  always @(*) begin
    if(when_Fp16Ops_l203_3) begin
      _zz_when_Fp16Ops_l222_10 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_10 = ({(_zz_when_Fp16Ops_l214_14 ? _zz_when_Fp16Ops_l214_12 : _zz_when_Fp16Ops_l214_13),2'b00} >>> _zz_when_Fp16Ops_l203_15);
    end
  end

  assign when_Fp16Ops_l214_3 = (_zz_when_Fp16Ops_l214_15 != (_zz_when_Fp16Ops_l214_14 ? _zz_when_Fp16Ops_l163_6 : _zz_when_Fp16Ops_l163_7));
  always @(*) begin
    if(when_Fp16Ops_l214_3) begin
      _zz_when_Fp16Ops_l222_11 = (_zz__zz_when_Fp16Ops_l222_11 - _zz__zz_when_Fp16Ops_l222_11_1);
    end else begin
      _zz_when_Fp16Ops_l222_11 = (_zz__zz_when_Fp16Ops_l222_11_2 + _zz__zz_when_Fp16Ops_l222_11_3);
    end
  end

  assign when_Fp16Ops_l222_3 = (_zz_when_Fp16Ops_l222_11 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l262_3 = 4'b0000;
    if(when_Fp16Ops_l234_3) begin
      switch_Fp16Ops_l262_3 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l235_3) begin
        switch_Fp16Ops_l262_3 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l236_3) begin
          switch_Fp16Ops_l262_3 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l237_3) begin
            switch_Fp16Ops_l262_3 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l238_3) begin
              switch_Fp16Ops_l262_3 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l239_3) begin
                switch_Fp16Ops_l262_3 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l240_3) begin
                  switch_Fp16Ops_l262_3 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l241_3) begin
                    switch_Fp16Ops_l262_3 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l242_3) begin
                      switch_Fp16Ops_l262_3 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l243_3) begin
                        switch_Fp16Ops_l262_3 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l244_3) begin
                          switch_Fp16Ops_l262_3 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l245_3) begin
                            switch_Fp16Ops_l262_3 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l246_3) begin
                              switch_Fp16Ops_l262_3 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l262_3 = 4'b0000;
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

  assign when_Fp16Ops_l234_3 = _zz_when_Fp16Ops_l222_11[13];
  assign when_Fp16Ops_l235_3 = _zz_when_Fp16Ops_l222_11[12];
  assign when_Fp16Ops_l236_3 = _zz_when_Fp16Ops_l222_11[11];
  assign when_Fp16Ops_l237_3 = _zz_when_Fp16Ops_l222_11[10];
  assign when_Fp16Ops_l238_3 = _zz_when_Fp16Ops_l222_11[9];
  assign when_Fp16Ops_l239_3 = _zz_when_Fp16Ops_l222_11[8];
  assign when_Fp16Ops_l240_3 = _zz_when_Fp16Ops_l222_11[7];
  assign when_Fp16Ops_l241_3 = _zz_when_Fp16Ops_l222_11[6];
  assign when_Fp16Ops_l242_3 = _zz_when_Fp16Ops_l222_11[5];
  assign when_Fp16Ops_l243_3 = _zz_when_Fp16Ops_l222_11[4];
  assign when_Fp16Ops_l244_3 = _zz_when_Fp16Ops_l222_11[3];
  assign when_Fp16Ops_l245_3 = _zz_when_Fp16Ops_l222_11[2];
  assign when_Fp16Ops_l246_3 = _zz_when_Fp16Ops_l222_11[1];
  always @(*) begin
    case(switch_Fp16Ops_l262_3)
      4'b1101 : begin
        _zz_when_Fp16Ops_l288_6 = (_zz_when_Fp16Ops_l222_11 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l288_6 = _zz_when_Fp16Ops_l222_11;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l288_6 = (_zz_when_Fp16Ops_l222_11 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l288_6 = (_zz_when_Fp16Ops_l222_11 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l288_6 = (_zz_when_Fp16Ops_l222_11 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l288_6 = (_zz_when_Fp16Ops_l222_11 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l288_6 = (_zz_when_Fp16Ops_l222_11 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l288_6 = (_zz_when_Fp16Ops_l222_11 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l288_6 = (_zz_when_Fp16Ops_l222_11 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l288_6 = (_zz_when_Fp16Ops_l222_11 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l288_6 = (_zz_when_Fp16Ops_l222_11 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l288_6 = (_zz_when_Fp16Ops_l222_11 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l288_6 = (_zz_when_Fp16Ops_l222_11 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l288_6 = (_zz_when_Fp16Ops_l222_11 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l288_7 = (_zz__zz_when_Fp16Ops_l288_7 + _zz__zz_when_Fp16Ops_l288_7_2);
  assign when_Fp16Ops_l288_3 = _zz_when_Fp16Ops_l288_7[10];
  assign _zz_when_Fp16Ops_l294_3 = ($signed(_zz__zz_when_Fp16Ops_l294_3_1) + $signed(_zz__zz_when_Fp16Ops_l294_3_7));
  always @(*) begin
    if(when_Fp16Ops_l288_3) begin
      _zz_sub_result_1_1 = 10'h0;
    end else begin
      _zz_sub_result_1_1 = _zz_when_Fp16Ops_l288_7[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_3 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_3));
  assign when_Fp16Ops_l296_3 = ($signed(_zz_when_Fp16Ops_l294_3) <= $signed(8'h0));
  assign when_Fp16Ops_l162_3 = (when_Fp16Ops_l168_3 && when_Fp16Ops_l170_3);
  assign when_Fp16Ops_l172_3 = (when_Fp16Ops_l174_3 && when_Fp16Ops_l176_3);
  assign sub_result_1 = _zz_sub_result_1;
  assign _zz_mul_result_1_1 = (a_lanes_1[15] ^ b_lanes_1[15]);
  assign _zz_when_Fp16Ops_l70_36 = (a_lanes_1[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_37 = (b_lanes_1[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_38 = ((a_lanes_1[14 : 10] == 5'h1f) && (a_lanes_1[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_39 = ((b_lanes_1[14 : 10] == 5'h1f) && (b_lanes_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_9 = (((a_lanes_1[14 : 10] == 5'h1f) && (a_lanes_1[9 : 0] != 10'h0)) || ((b_lanes_1[14 : 10] == 5'h1f) && (b_lanes_1[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_9) begin
      _zz_mul_result_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_9) begin
        _zz_mul_result_1 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_9) begin
          _zz_mul_result_1 = {{_zz_mul_result_1_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_9) begin
            _zz_mul_result_1 = {_zz_mul_result_1_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_9) begin
              _zz_mul_result_1 = {{_zz_mul_result_1_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_9) begin
                _zz_mul_result_1 = {_zz_mul_result_1_1,15'h0};
              end else begin
                _zz_mul_result_1 = {{_zz_mul_result_1_1,_zz__zz_mul_result_1},_zz_mul_result_1_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100_9 = ({1'b1,a_lanes_1[9 : 0]} * {1'b1,b_lanes_1[9 : 0]});
  assign when_Fp16Ops_l100_9 = _zz_when_Fp16Ops_l100_9[21];
  always @(*) begin
    if(when_Fp16Ops_l100_9) begin
      _zz_when_Fp16Ops_l113_27 = _zz_when_Fp16Ops_l100_9[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l113_27 = _zz_when_Fp16Ops_l100_9[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l100_9) begin
      _zz_when_Fp16Ops_l113_28 = _zz_when_Fp16Ops_l100_9[10];
    end else begin
      _zz_when_Fp16Ops_l113_28 = _zz_when_Fp16Ops_l100_9[9];
    end
  end

  assign _zz_when_Fp16Ops_l113_29 = (_zz__zz_when_Fp16Ops_l113_29 + _zz__zz_when_Fp16Ops_l113_29_1);
  assign when_Fp16Ops_l113_9 = _zz_when_Fp16Ops_l113_29[10];
  assign _zz_when_Fp16Ops_l120_9 = ($signed(_zz__zz_when_Fp16Ops_l120_9_1) + $signed(_zz__zz_when_Fp16Ops_l120_9_13));
  always @(*) begin
    if(when_Fp16Ops_l113_9) begin
      _zz_mul_result_1_2 = 10'h0;
    end else begin
      _zz_mul_result_1_2 = _zz_when_Fp16Ops_l113_29[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_9 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_9));
  assign when_Fp16Ops_l122_9 = ($signed(_zz_when_Fp16Ops_l120_9) <= $signed(8'h0));
  assign when_Fp16Ops_l70_9 = ((_zz_when_Fp16Ops_l70_38 && _zz_when_Fp16Ops_l70_37) || (_zz_when_Fp16Ops_l70_36 && _zz_when_Fp16Ops_l70_39));
  assign when_Fp16Ops_l72_9 = (_zz_when_Fp16Ops_l70_38 || _zz_when_Fp16Ops_l70_39);
  assign when_Fp16Ops_l74_9 = (_zz_when_Fp16Ops_l70_36 || _zz_when_Fp16Ops_l70_37);
  assign mul_result_1 = _zz_mul_result_1;
  assign _zz_when_Fp16Ops_l163_8 = a_lanes_2[15];
  assign _zz_when_Fp16Ops_l163_9 = b_lanes_2[15];
  assign _zz_when_Fp16Ops_l203_16 = a_lanes_2[14 : 10];
  assign _zz_when_Fp16Ops_l203_17 = b_lanes_2[14 : 10];
  assign when_Fp16Ops_l174_4 = (a_lanes_2[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_4 = (b_lanes_2[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_4 = ((a_lanes_2[14 : 10] == 5'h1f) && (a_lanes_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_4 = ((b_lanes_2[14 : 10] == 5'h1f) && (b_lanes_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_4 = (((a_lanes_2[14 : 10] == 5'h1f) && (a_lanes_2[9 : 0] != 10'h0)) || ((b_lanes_2[14 : 10] == 5'h1f) && (b_lanes_2[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_4) begin
      _zz_add_result_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_4) begin
        if(when_Fp16Ops_l163_4) begin
          _zz_add_result_2 = 16'h7e00;
        end else begin
          _zz_add_result_2 = a_lanes_2;
        end
      end else begin
        if(when_Fp16Ops_l168_4) begin
          _zz_add_result_2 = a_lanes_2;
        end else begin
          if(when_Fp16Ops_l170_4) begin
            _zz_add_result_2 = b_lanes_2;
          end else begin
            if(when_Fp16Ops_l172_4) begin
              _zz_add_result_2 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_4) begin
                _zz_add_result_2 = b_lanes_2;
              end else begin
                if(when_Fp16Ops_l176_4) begin
                  _zz_add_result_2 = a_lanes_2;
                end else begin
                  if(when_Fp16Ops_l222_4) begin
                    _zz_add_result_2 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_4) begin
                      _zz_add_result_2 = {{_zz_when_Fp16Ops_l214_19,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_4) begin
                        _zz_add_result_2 = {_zz_when_Fp16Ops_l214_19,15'h0};
                      end else begin
                        _zz_add_result_2 = {{_zz_when_Fp16Ops_l214_19,_zz__zz_add_result_2},_zz_add_result_2_1};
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

  assign when_Fp16Ops_l163_4 = (_zz_when_Fp16Ops_l163_8 != _zz_when_Fp16Ops_l163_9);
  assign _zz_when_Fp16Ops_l214_16 = {1'b1,a_lanes_2[9 : 0]};
  assign _zz_when_Fp16Ops_l214_17 = {1'b1,b_lanes_2[9 : 0]};
  assign _zz_when_Fp16Ops_l214_18 = ((_zz_when_Fp16Ops_l203_16 < _zz_when_Fp16Ops_l203_17) || ((_zz_when_Fp16Ops_l203_17 == _zz_when_Fp16Ops_l203_16) && (_zz_when_Fp16Ops_l214_16 < _zz_when_Fp16Ops_l214_17)));
  assign _zz_when_Fp16Ops_l214_19 = (_zz_when_Fp16Ops_l214_18 ? _zz_when_Fp16Ops_l163_9 : _zz_when_Fp16Ops_l163_8);
  assign _zz_when_Fp16Ops_l203_18 = (_zz_when_Fp16Ops_l214_18 ? _zz_when_Fp16Ops_l203_17 : _zz_when_Fp16Ops_l203_16);
  assign _zz_when_Fp16Ops_l203_19 = (_zz_when_Fp16Ops_l203_18 - (_zz_when_Fp16Ops_l214_18 ? _zz_when_Fp16Ops_l203_16 : _zz_when_Fp16Ops_l203_17));
  assign _zz_when_Fp16Ops_l222_12 = {(_zz_when_Fp16Ops_l214_18 ? _zz_when_Fp16Ops_l214_17 : _zz_when_Fp16Ops_l214_16),2'b00};
  assign when_Fp16Ops_l203_4 = (5'h0d <= _zz_when_Fp16Ops_l203_19);
  always @(*) begin
    if(when_Fp16Ops_l203_4) begin
      _zz_when_Fp16Ops_l222_13 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_13 = ({(_zz_when_Fp16Ops_l214_18 ? _zz_when_Fp16Ops_l214_16 : _zz_when_Fp16Ops_l214_17),2'b00} >>> _zz_when_Fp16Ops_l203_19);
    end
  end

  assign when_Fp16Ops_l214_4 = (_zz_when_Fp16Ops_l214_19 != (_zz_when_Fp16Ops_l214_18 ? _zz_when_Fp16Ops_l163_8 : _zz_when_Fp16Ops_l163_9));
  always @(*) begin
    if(when_Fp16Ops_l214_4) begin
      _zz_when_Fp16Ops_l222_14 = (_zz__zz_when_Fp16Ops_l222_14 - _zz__zz_when_Fp16Ops_l222_14_1);
    end else begin
      _zz_when_Fp16Ops_l222_14 = (_zz__zz_when_Fp16Ops_l222_14_2 + _zz__zz_when_Fp16Ops_l222_14_3);
    end
  end

  assign when_Fp16Ops_l222_4 = (_zz_when_Fp16Ops_l222_14 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l262_4 = 4'b0000;
    if(when_Fp16Ops_l234_4) begin
      switch_Fp16Ops_l262_4 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l235_4) begin
        switch_Fp16Ops_l262_4 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l236_4) begin
          switch_Fp16Ops_l262_4 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l237_4) begin
            switch_Fp16Ops_l262_4 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l238_4) begin
              switch_Fp16Ops_l262_4 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l239_4) begin
                switch_Fp16Ops_l262_4 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l240_4) begin
                  switch_Fp16Ops_l262_4 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l241_4) begin
                    switch_Fp16Ops_l262_4 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l242_4) begin
                      switch_Fp16Ops_l262_4 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l243_4) begin
                        switch_Fp16Ops_l262_4 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l244_4) begin
                          switch_Fp16Ops_l262_4 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l245_4) begin
                            switch_Fp16Ops_l262_4 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l246_4) begin
                              switch_Fp16Ops_l262_4 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l262_4 = 4'b0000;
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

  assign when_Fp16Ops_l234_4 = _zz_when_Fp16Ops_l222_14[13];
  assign when_Fp16Ops_l235_4 = _zz_when_Fp16Ops_l222_14[12];
  assign when_Fp16Ops_l236_4 = _zz_when_Fp16Ops_l222_14[11];
  assign when_Fp16Ops_l237_4 = _zz_when_Fp16Ops_l222_14[10];
  assign when_Fp16Ops_l238_4 = _zz_when_Fp16Ops_l222_14[9];
  assign when_Fp16Ops_l239_4 = _zz_when_Fp16Ops_l222_14[8];
  assign when_Fp16Ops_l240_4 = _zz_when_Fp16Ops_l222_14[7];
  assign when_Fp16Ops_l241_4 = _zz_when_Fp16Ops_l222_14[6];
  assign when_Fp16Ops_l242_4 = _zz_when_Fp16Ops_l222_14[5];
  assign when_Fp16Ops_l243_4 = _zz_when_Fp16Ops_l222_14[4];
  assign when_Fp16Ops_l244_4 = _zz_when_Fp16Ops_l222_14[3];
  assign when_Fp16Ops_l245_4 = _zz_when_Fp16Ops_l222_14[2];
  assign when_Fp16Ops_l246_4 = _zz_when_Fp16Ops_l222_14[1];
  always @(*) begin
    case(switch_Fp16Ops_l262_4)
      4'b1101 : begin
        _zz_when_Fp16Ops_l288_8 = (_zz_when_Fp16Ops_l222_14 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l288_8 = _zz_when_Fp16Ops_l222_14;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l288_8 = (_zz_when_Fp16Ops_l222_14 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l288_8 = (_zz_when_Fp16Ops_l222_14 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l288_8 = (_zz_when_Fp16Ops_l222_14 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l288_8 = (_zz_when_Fp16Ops_l222_14 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l288_8 = (_zz_when_Fp16Ops_l222_14 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l288_8 = (_zz_when_Fp16Ops_l222_14 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l288_8 = (_zz_when_Fp16Ops_l222_14 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l288_8 = (_zz_when_Fp16Ops_l222_14 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l288_8 = (_zz_when_Fp16Ops_l222_14 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l288_8 = (_zz_when_Fp16Ops_l222_14 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l288_8 = (_zz_when_Fp16Ops_l222_14 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l288_8 = (_zz_when_Fp16Ops_l222_14 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l288_9 = (_zz__zz_when_Fp16Ops_l288_9 + _zz__zz_when_Fp16Ops_l288_9_2);
  assign when_Fp16Ops_l288_4 = _zz_when_Fp16Ops_l288_9[10];
  assign _zz_when_Fp16Ops_l294_4 = ($signed(_zz__zz_when_Fp16Ops_l294_4_1) + $signed(_zz__zz_when_Fp16Ops_l294_4_7));
  always @(*) begin
    if(when_Fp16Ops_l288_4) begin
      _zz_add_result_2_1 = 10'h0;
    end else begin
      _zz_add_result_2_1 = _zz_when_Fp16Ops_l288_9[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_4 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_4));
  assign when_Fp16Ops_l296_4 = ($signed(_zz_when_Fp16Ops_l294_4) <= $signed(8'h0));
  assign when_Fp16Ops_l162_4 = (when_Fp16Ops_l168_4 && when_Fp16Ops_l170_4);
  assign when_Fp16Ops_l172_4 = (when_Fp16Ops_l174_4 && when_Fp16Ops_l176_4);
  assign add_result_2 = _zz_add_result_2;
  assign _zz_when_Fp16Ops_l176_2 = {(! b_lanes_2[15]),b_lanes_2[14 : 0]};
  assign _zz_when_Fp16Ops_l163_10 = a_lanes_2[15];
  assign _zz_when_Fp16Ops_l163_11 = _zz_when_Fp16Ops_l176_2[15];
  assign _zz_when_Fp16Ops_l203_20 = a_lanes_2[14 : 10];
  assign _zz_when_Fp16Ops_l203_21 = _zz_when_Fp16Ops_l176_2[14 : 10];
  assign when_Fp16Ops_l174_5 = (a_lanes_2[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_5 = (_zz_when_Fp16Ops_l176_2[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_5 = ((a_lanes_2[14 : 10] == 5'h1f) && (a_lanes_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_5 = ((_zz_when_Fp16Ops_l176_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l176_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_5 = (((a_lanes_2[14 : 10] == 5'h1f) && (a_lanes_2[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l176_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l176_2[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_5) begin
      _zz_sub_result_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_5) begin
        if(when_Fp16Ops_l163_5) begin
          _zz_sub_result_2 = 16'h7e00;
        end else begin
          _zz_sub_result_2 = a_lanes_2;
        end
      end else begin
        if(when_Fp16Ops_l168_5) begin
          _zz_sub_result_2 = a_lanes_2;
        end else begin
          if(when_Fp16Ops_l170_5) begin
            _zz_sub_result_2 = _zz_when_Fp16Ops_l176_2;
          end else begin
            if(when_Fp16Ops_l172_5) begin
              _zz_sub_result_2 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_5) begin
                _zz_sub_result_2 = _zz_when_Fp16Ops_l176_2;
              end else begin
                if(when_Fp16Ops_l176_5) begin
                  _zz_sub_result_2 = a_lanes_2;
                end else begin
                  if(when_Fp16Ops_l222_5) begin
                    _zz_sub_result_2 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_5) begin
                      _zz_sub_result_2 = {{_zz_when_Fp16Ops_l214_23,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_5) begin
                        _zz_sub_result_2 = {_zz_when_Fp16Ops_l214_23,15'h0};
                      end else begin
                        _zz_sub_result_2 = {{_zz_when_Fp16Ops_l214_23,_zz__zz_sub_result_2},_zz_sub_result_2_1};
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

  assign when_Fp16Ops_l163_5 = (_zz_when_Fp16Ops_l163_10 != _zz_when_Fp16Ops_l163_11);
  assign _zz_when_Fp16Ops_l214_20 = {1'b1,a_lanes_2[9 : 0]};
  assign _zz_when_Fp16Ops_l214_21 = {1'b1,_zz_when_Fp16Ops_l176_2[9 : 0]};
  assign _zz_when_Fp16Ops_l214_22 = ((_zz_when_Fp16Ops_l203_20 < _zz_when_Fp16Ops_l203_21) || ((_zz_when_Fp16Ops_l203_21 == _zz_when_Fp16Ops_l203_20) && (_zz_when_Fp16Ops_l214_20 < _zz_when_Fp16Ops_l214_21)));
  assign _zz_when_Fp16Ops_l214_23 = (_zz_when_Fp16Ops_l214_22 ? _zz_when_Fp16Ops_l163_11 : _zz_when_Fp16Ops_l163_10);
  assign _zz_when_Fp16Ops_l203_22 = (_zz_when_Fp16Ops_l214_22 ? _zz_when_Fp16Ops_l203_21 : _zz_when_Fp16Ops_l203_20);
  assign _zz_when_Fp16Ops_l203_23 = (_zz_when_Fp16Ops_l203_22 - (_zz_when_Fp16Ops_l214_22 ? _zz_when_Fp16Ops_l203_20 : _zz_when_Fp16Ops_l203_21));
  assign _zz_when_Fp16Ops_l222_15 = {(_zz_when_Fp16Ops_l214_22 ? _zz_when_Fp16Ops_l214_21 : _zz_when_Fp16Ops_l214_20),2'b00};
  assign when_Fp16Ops_l203_5 = (5'h0d <= _zz_when_Fp16Ops_l203_23);
  always @(*) begin
    if(when_Fp16Ops_l203_5) begin
      _zz_when_Fp16Ops_l222_16 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_16 = ({(_zz_when_Fp16Ops_l214_22 ? _zz_when_Fp16Ops_l214_20 : _zz_when_Fp16Ops_l214_21),2'b00} >>> _zz_when_Fp16Ops_l203_23);
    end
  end

  assign when_Fp16Ops_l214_5 = (_zz_when_Fp16Ops_l214_23 != (_zz_when_Fp16Ops_l214_22 ? _zz_when_Fp16Ops_l163_10 : _zz_when_Fp16Ops_l163_11));
  always @(*) begin
    if(when_Fp16Ops_l214_5) begin
      _zz_when_Fp16Ops_l222_17 = (_zz__zz_when_Fp16Ops_l222_17 - _zz__zz_when_Fp16Ops_l222_17_1);
    end else begin
      _zz_when_Fp16Ops_l222_17 = (_zz__zz_when_Fp16Ops_l222_17_2 + _zz__zz_when_Fp16Ops_l222_17_3);
    end
  end

  assign when_Fp16Ops_l222_5 = (_zz_when_Fp16Ops_l222_17 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l262_5 = 4'b0000;
    if(when_Fp16Ops_l234_5) begin
      switch_Fp16Ops_l262_5 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l235_5) begin
        switch_Fp16Ops_l262_5 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l236_5) begin
          switch_Fp16Ops_l262_5 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l237_5) begin
            switch_Fp16Ops_l262_5 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l238_5) begin
              switch_Fp16Ops_l262_5 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l239_5) begin
                switch_Fp16Ops_l262_5 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l240_5) begin
                  switch_Fp16Ops_l262_5 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l241_5) begin
                    switch_Fp16Ops_l262_5 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l242_5) begin
                      switch_Fp16Ops_l262_5 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l243_5) begin
                        switch_Fp16Ops_l262_5 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l244_5) begin
                          switch_Fp16Ops_l262_5 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l245_5) begin
                            switch_Fp16Ops_l262_5 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l246_5) begin
                              switch_Fp16Ops_l262_5 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l262_5 = 4'b0000;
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

  assign when_Fp16Ops_l234_5 = _zz_when_Fp16Ops_l222_17[13];
  assign when_Fp16Ops_l235_5 = _zz_when_Fp16Ops_l222_17[12];
  assign when_Fp16Ops_l236_5 = _zz_when_Fp16Ops_l222_17[11];
  assign when_Fp16Ops_l237_5 = _zz_when_Fp16Ops_l222_17[10];
  assign when_Fp16Ops_l238_5 = _zz_when_Fp16Ops_l222_17[9];
  assign when_Fp16Ops_l239_5 = _zz_when_Fp16Ops_l222_17[8];
  assign when_Fp16Ops_l240_5 = _zz_when_Fp16Ops_l222_17[7];
  assign when_Fp16Ops_l241_5 = _zz_when_Fp16Ops_l222_17[6];
  assign when_Fp16Ops_l242_5 = _zz_when_Fp16Ops_l222_17[5];
  assign when_Fp16Ops_l243_5 = _zz_when_Fp16Ops_l222_17[4];
  assign when_Fp16Ops_l244_5 = _zz_when_Fp16Ops_l222_17[3];
  assign when_Fp16Ops_l245_5 = _zz_when_Fp16Ops_l222_17[2];
  assign when_Fp16Ops_l246_5 = _zz_when_Fp16Ops_l222_17[1];
  always @(*) begin
    case(switch_Fp16Ops_l262_5)
      4'b1101 : begin
        _zz_when_Fp16Ops_l288_10 = (_zz_when_Fp16Ops_l222_17 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l288_10 = _zz_when_Fp16Ops_l222_17;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l288_10 = (_zz_when_Fp16Ops_l222_17 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l288_10 = (_zz_when_Fp16Ops_l222_17 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l288_10 = (_zz_when_Fp16Ops_l222_17 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l288_10 = (_zz_when_Fp16Ops_l222_17 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l288_10 = (_zz_when_Fp16Ops_l222_17 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l288_10 = (_zz_when_Fp16Ops_l222_17 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l288_10 = (_zz_when_Fp16Ops_l222_17 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l288_10 = (_zz_when_Fp16Ops_l222_17 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l288_10 = (_zz_when_Fp16Ops_l222_17 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l288_10 = (_zz_when_Fp16Ops_l222_17 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l288_10 = (_zz_when_Fp16Ops_l222_17 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l288_10 = (_zz_when_Fp16Ops_l222_17 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l288_11 = (_zz__zz_when_Fp16Ops_l288_11 + _zz__zz_when_Fp16Ops_l288_11_2);
  assign when_Fp16Ops_l288_5 = _zz_when_Fp16Ops_l288_11[10];
  assign _zz_when_Fp16Ops_l294_5 = ($signed(_zz__zz_when_Fp16Ops_l294_5_1) + $signed(_zz__zz_when_Fp16Ops_l294_5_7));
  always @(*) begin
    if(when_Fp16Ops_l288_5) begin
      _zz_sub_result_2_1 = 10'h0;
    end else begin
      _zz_sub_result_2_1 = _zz_when_Fp16Ops_l288_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_5 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_5));
  assign when_Fp16Ops_l296_5 = ($signed(_zz_when_Fp16Ops_l294_5) <= $signed(8'h0));
  assign when_Fp16Ops_l162_5 = (when_Fp16Ops_l168_5 && when_Fp16Ops_l170_5);
  assign when_Fp16Ops_l172_5 = (when_Fp16Ops_l174_5 && when_Fp16Ops_l176_5);
  assign sub_result_2 = _zz_sub_result_2;
  assign _zz_mul_result_2_1 = (a_lanes_2[15] ^ b_lanes_2[15]);
  assign _zz_when_Fp16Ops_l70_40 = (a_lanes_2[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_41 = (b_lanes_2[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_42 = ((a_lanes_2[14 : 10] == 5'h1f) && (a_lanes_2[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_43 = ((b_lanes_2[14 : 10] == 5'h1f) && (b_lanes_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_10 = (((a_lanes_2[14 : 10] == 5'h1f) && (a_lanes_2[9 : 0] != 10'h0)) || ((b_lanes_2[14 : 10] == 5'h1f) && (b_lanes_2[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_10) begin
      _zz_mul_result_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_10) begin
        _zz_mul_result_2 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_10) begin
          _zz_mul_result_2 = {{_zz_mul_result_2_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_10) begin
            _zz_mul_result_2 = {_zz_mul_result_2_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_10) begin
              _zz_mul_result_2 = {{_zz_mul_result_2_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_10) begin
                _zz_mul_result_2 = {_zz_mul_result_2_1,15'h0};
              end else begin
                _zz_mul_result_2 = {{_zz_mul_result_2_1,_zz__zz_mul_result_2},_zz_mul_result_2_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100_10 = ({1'b1,a_lanes_2[9 : 0]} * {1'b1,b_lanes_2[9 : 0]});
  assign when_Fp16Ops_l100_10 = _zz_when_Fp16Ops_l100_10[21];
  always @(*) begin
    if(when_Fp16Ops_l100_10) begin
      _zz_when_Fp16Ops_l113_30 = _zz_when_Fp16Ops_l100_10[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l113_30 = _zz_when_Fp16Ops_l100_10[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l100_10) begin
      _zz_when_Fp16Ops_l113_31 = _zz_when_Fp16Ops_l100_10[10];
    end else begin
      _zz_when_Fp16Ops_l113_31 = _zz_when_Fp16Ops_l100_10[9];
    end
  end

  assign _zz_when_Fp16Ops_l113_32 = (_zz__zz_when_Fp16Ops_l113_32 + _zz__zz_when_Fp16Ops_l113_32_1);
  assign when_Fp16Ops_l113_10 = _zz_when_Fp16Ops_l113_32[10];
  assign _zz_when_Fp16Ops_l120_10 = ($signed(_zz__zz_when_Fp16Ops_l120_10_1) + $signed(_zz__zz_when_Fp16Ops_l120_10_13));
  always @(*) begin
    if(when_Fp16Ops_l113_10) begin
      _zz_mul_result_2_2 = 10'h0;
    end else begin
      _zz_mul_result_2_2 = _zz_when_Fp16Ops_l113_32[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_10 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_10));
  assign when_Fp16Ops_l122_10 = ($signed(_zz_when_Fp16Ops_l120_10) <= $signed(8'h0));
  assign when_Fp16Ops_l70_10 = ((_zz_when_Fp16Ops_l70_42 && _zz_when_Fp16Ops_l70_41) || (_zz_when_Fp16Ops_l70_40 && _zz_when_Fp16Ops_l70_43));
  assign when_Fp16Ops_l72_10 = (_zz_when_Fp16Ops_l70_42 || _zz_when_Fp16Ops_l70_43);
  assign when_Fp16Ops_l74_10 = (_zz_when_Fp16Ops_l70_40 || _zz_when_Fp16Ops_l70_41);
  assign mul_result_2 = _zz_mul_result_2;
  assign _zz_when_Fp16Ops_l163_12 = a_lanes_3[15];
  assign _zz_when_Fp16Ops_l163_13 = b_lanes_3[15];
  assign _zz_when_Fp16Ops_l203_24 = a_lanes_3[14 : 10];
  assign _zz_when_Fp16Ops_l203_25 = b_lanes_3[14 : 10];
  assign when_Fp16Ops_l174_6 = (a_lanes_3[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_6 = (b_lanes_3[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_6 = ((a_lanes_3[14 : 10] == 5'h1f) && (a_lanes_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_6 = ((b_lanes_3[14 : 10] == 5'h1f) && (b_lanes_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_6 = (((a_lanes_3[14 : 10] == 5'h1f) && (a_lanes_3[9 : 0] != 10'h0)) || ((b_lanes_3[14 : 10] == 5'h1f) && (b_lanes_3[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_6) begin
      _zz_add_result_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_6) begin
        if(when_Fp16Ops_l163_6) begin
          _zz_add_result_3 = 16'h7e00;
        end else begin
          _zz_add_result_3 = a_lanes_3;
        end
      end else begin
        if(when_Fp16Ops_l168_6) begin
          _zz_add_result_3 = a_lanes_3;
        end else begin
          if(when_Fp16Ops_l170_6) begin
            _zz_add_result_3 = b_lanes_3;
          end else begin
            if(when_Fp16Ops_l172_6) begin
              _zz_add_result_3 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_6) begin
                _zz_add_result_3 = b_lanes_3;
              end else begin
                if(when_Fp16Ops_l176_6) begin
                  _zz_add_result_3 = a_lanes_3;
                end else begin
                  if(when_Fp16Ops_l222_6) begin
                    _zz_add_result_3 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_6) begin
                      _zz_add_result_3 = {{_zz_when_Fp16Ops_l214_27,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_6) begin
                        _zz_add_result_3 = {_zz_when_Fp16Ops_l214_27,15'h0};
                      end else begin
                        _zz_add_result_3 = {{_zz_when_Fp16Ops_l214_27,_zz__zz_add_result_3},_zz_add_result_3_1};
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

  assign when_Fp16Ops_l163_6 = (_zz_when_Fp16Ops_l163_12 != _zz_when_Fp16Ops_l163_13);
  assign _zz_when_Fp16Ops_l214_24 = {1'b1,a_lanes_3[9 : 0]};
  assign _zz_when_Fp16Ops_l214_25 = {1'b1,b_lanes_3[9 : 0]};
  assign _zz_when_Fp16Ops_l214_26 = ((_zz_when_Fp16Ops_l203_24 < _zz_when_Fp16Ops_l203_25) || ((_zz_when_Fp16Ops_l203_25 == _zz_when_Fp16Ops_l203_24) && (_zz_when_Fp16Ops_l214_24 < _zz_when_Fp16Ops_l214_25)));
  assign _zz_when_Fp16Ops_l214_27 = (_zz_when_Fp16Ops_l214_26 ? _zz_when_Fp16Ops_l163_13 : _zz_when_Fp16Ops_l163_12);
  assign _zz_when_Fp16Ops_l203_26 = (_zz_when_Fp16Ops_l214_26 ? _zz_when_Fp16Ops_l203_25 : _zz_when_Fp16Ops_l203_24);
  assign _zz_when_Fp16Ops_l203_27 = (_zz_when_Fp16Ops_l203_26 - (_zz_when_Fp16Ops_l214_26 ? _zz_when_Fp16Ops_l203_24 : _zz_when_Fp16Ops_l203_25));
  assign _zz_when_Fp16Ops_l222_18 = {(_zz_when_Fp16Ops_l214_26 ? _zz_when_Fp16Ops_l214_25 : _zz_when_Fp16Ops_l214_24),2'b00};
  assign when_Fp16Ops_l203_6 = (5'h0d <= _zz_when_Fp16Ops_l203_27);
  always @(*) begin
    if(when_Fp16Ops_l203_6) begin
      _zz_when_Fp16Ops_l222_19 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_19 = ({(_zz_when_Fp16Ops_l214_26 ? _zz_when_Fp16Ops_l214_24 : _zz_when_Fp16Ops_l214_25),2'b00} >>> _zz_when_Fp16Ops_l203_27);
    end
  end

  assign when_Fp16Ops_l214_6 = (_zz_when_Fp16Ops_l214_27 != (_zz_when_Fp16Ops_l214_26 ? _zz_when_Fp16Ops_l163_12 : _zz_when_Fp16Ops_l163_13));
  always @(*) begin
    if(when_Fp16Ops_l214_6) begin
      _zz_when_Fp16Ops_l222_20 = (_zz__zz_when_Fp16Ops_l222_20 - _zz__zz_when_Fp16Ops_l222_20_1);
    end else begin
      _zz_when_Fp16Ops_l222_20 = (_zz__zz_when_Fp16Ops_l222_20_2 + _zz__zz_when_Fp16Ops_l222_20_3);
    end
  end

  assign when_Fp16Ops_l222_6 = (_zz_when_Fp16Ops_l222_20 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l262_6 = 4'b0000;
    if(when_Fp16Ops_l234_6) begin
      switch_Fp16Ops_l262_6 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l235_6) begin
        switch_Fp16Ops_l262_6 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l236_6) begin
          switch_Fp16Ops_l262_6 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l237_6) begin
            switch_Fp16Ops_l262_6 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l238_6) begin
              switch_Fp16Ops_l262_6 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l239_6) begin
                switch_Fp16Ops_l262_6 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l240_6) begin
                  switch_Fp16Ops_l262_6 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l241_6) begin
                    switch_Fp16Ops_l262_6 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l242_6) begin
                      switch_Fp16Ops_l262_6 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l243_6) begin
                        switch_Fp16Ops_l262_6 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l244_6) begin
                          switch_Fp16Ops_l262_6 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l245_6) begin
                            switch_Fp16Ops_l262_6 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l246_6) begin
                              switch_Fp16Ops_l262_6 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l262_6 = 4'b0000;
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

  assign when_Fp16Ops_l234_6 = _zz_when_Fp16Ops_l222_20[13];
  assign when_Fp16Ops_l235_6 = _zz_when_Fp16Ops_l222_20[12];
  assign when_Fp16Ops_l236_6 = _zz_when_Fp16Ops_l222_20[11];
  assign when_Fp16Ops_l237_6 = _zz_when_Fp16Ops_l222_20[10];
  assign when_Fp16Ops_l238_6 = _zz_when_Fp16Ops_l222_20[9];
  assign when_Fp16Ops_l239_6 = _zz_when_Fp16Ops_l222_20[8];
  assign when_Fp16Ops_l240_6 = _zz_when_Fp16Ops_l222_20[7];
  assign when_Fp16Ops_l241_6 = _zz_when_Fp16Ops_l222_20[6];
  assign when_Fp16Ops_l242_6 = _zz_when_Fp16Ops_l222_20[5];
  assign when_Fp16Ops_l243_6 = _zz_when_Fp16Ops_l222_20[4];
  assign when_Fp16Ops_l244_6 = _zz_when_Fp16Ops_l222_20[3];
  assign when_Fp16Ops_l245_6 = _zz_when_Fp16Ops_l222_20[2];
  assign when_Fp16Ops_l246_6 = _zz_when_Fp16Ops_l222_20[1];
  always @(*) begin
    case(switch_Fp16Ops_l262_6)
      4'b1101 : begin
        _zz_when_Fp16Ops_l288_12 = (_zz_when_Fp16Ops_l222_20 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l288_12 = _zz_when_Fp16Ops_l222_20;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l288_12 = (_zz_when_Fp16Ops_l222_20 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l288_12 = (_zz_when_Fp16Ops_l222_20 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l288_12 = (_zz_when_Fp16Ops_l222_20 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l288_12 = (_zz_when_Fp16Ops_l222_20 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l288_12 = (_zz_when_Fp16Ops_l222_20 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l288_12 = (_zz_when_Fp16Ops_l222_20 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l288_12 = (_zz_when_Fp16Ops_l222_20 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l288_12 = (_zz_when_Fp16Ops_l222_20 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l288_12 = (_zz_when_Fp16Ops_l222_20 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l288_12 = (_zz_when_Fp16Ops_l222_20 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l288_12 = (_zz_when_Fp16Ops_l222_20 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l288_12 = (_zz_when_Fp16Ops_l222_20 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l288_13 = (_zz__zz_when_Fp16Ops_l288_13 + _zz__zz_when_Fp16Ops_l288_13_2);
  assign when_Fp16Ops_l288_6 = _zz_when_Fp16Ops_l288_13[10];
  assign _zz_when_Fp16Ops_l294_6 = ($signed(_zz__zz_when_Fp16Ops_l294_6_1) + $signed(_zz__zz_when_Fp16Ops_l294_6_7));
  always @(*) begin
    if(when_Fp16Ops_l288_6) begin
      _zz_add_result_3_1 = 10'h0;
    end else begin
      _zz_add_result_3_1 = _zz_when_Fp16Ops_l288_13[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_6 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_6));
  assign when_Fp16Ops_l296_6 = ($signed(_zz_when_Fp16Ops_l294_6) <= $signed(8'h0));
  assign when_Fp16Ops_l162_6 = (when_Fp16Ops_l168_6 && when_Fp16Ops_l170_6);
  assign when_Fp16Ops_l172_6 = (when_Fp16Ops_l174_6 && when_Fp16Ops_l176_6);
  assign add_result_3 = _zz_add_result_3;
  assign _zz_when_Fp16Ops_l176_3 = {(! b_lanes_3[15]),b_lanes_3[14 : 0]};
  assign _zz_when_Fp16Ops_l163_14 = a_lanes_3[15];
  assign _zz_when_Fp16Ops_l163_15 = _zz_when_Fp16Ops_l176_3[15];
  assign _zz_when_Fp16Ops_l203_28 = a_lanes_3[14 : 10];
  assign _zz_when_Fp16Ops_l203_29 = _zz_when_Fp16Ops_l176_3[14 : 10];
  assign when_Fp16Ops_l174_7 = (a_lanes_3[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_7 = (_zz_when_Fp16Ops_l176_3[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_7 = ((a_lanes_3[14 : 10] == 5'h1f) && (a_lanes_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_7 = ((_zz_when_Fp16Ops_l176_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l176_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_7 = (((a_lanes_3[14 : 10] == 5'h1f) && (a_lanes_3[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l176_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l176_3[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_7) begin
      _zz_sub_result_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_7) begin
        if(when_Fp16Ops_l163_7) begin
          _zz_sub_result_3 = 16'h7e00;
        end else begin
          _zz_sub_result_3 = a_lanes_3;
        end
      end else begin
        if(when_Fp16Ops_l168_7) begin
          _zz_sub_result_3 = a_lanes_3;
        end else begin
          if(when_Fp16Ops_l170_7) begin
            _zz_sub_result_3 = _zz_when_Fp16Ops_l176_3;
          end else begin
            if(when_Fp16Ops_l172_7) begin
              _zz_sub_result_3 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_7) begin
                _zz_sub_result_3 = _zz_when_Fp16Ops_l176_3;
              end else begin
                if(when_Fp16Ops_l176_7) begin
                  _zz_sub_result_3 = a_lanes_3;
                end else begin
                  if(when_Fp16Ops_l222_7) begin
                    _zz_sub_result_3 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_7) begin
                      _zz_sub_result_3 = {{_zz_when_Fp16Ops_l214_31,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_7) begin
                        _zz_sub_result_3 = {_zz_when_Fp16Ops_l214_31,15'h0};
                      end else begin
                        _zz_sub_result_3 = {{_zz_when_Fp16Ops_l214_31,_zz__zz_sub_result_3},_zz_sub_result_3_1};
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

  assign when_Fp16Ops_l163_7 = (_zz_when_Fp16Ops_l163_14 != _zz_when_Fp16Ops_l163_15);
  assign _zz_when_Fp16Ops_l214_28 = {1'b1,a_lanes_3[9 : 0]};
  assign _zz_when_Fp16Ops_l214_29 = {1'b1,_zz_when_Fp16Ops_l176_3[9 : 0]};
  assign _zz_when_Fp16Ops_l214_30 = ((_zz_when_Fp16Ops_l203_28 < _zz_when_Fp16Ops_l203_29) || ((_zz_when_Fp16Ops_l203_29 == _zz_when_Fp16Ops_l203_28) && (_zz_when_Fp16Ops_l214_28 < _zz_when_Fp16Ops_l214_29)));
  assign _zz_when_Fp16Ops_l214_31 = (_zz_when_Fp16Ops_l214_30 ? _zz_when_Fp16Ops_l163_15 : _zz_when_Fp16Ops_l163_14);
  assign _zz_when_Fp16Ops_l203_30 = (_zz_when_Fp16Ops_l214_30 ? _zz_when_Fp16Ops_l203_29 : _zz_when_Fp16Ops_l203_28);
  assign _zz_when_Fp16Ops_l203_31 = (_zz_when_Fp16Ops_l203_30 - (_zz_when_Fp16Ops_l214_30 ? _zz_when_Fp16Ops_l203_28 : _zz_when_Fp16Ops_l203_29));
  assign _zz_when_Fp16Ops_l222_21 = {(_zz_when_Fp16Ops_l214_30 ? _zz_when_Fp16Ops_l214_29 : _zz_when_Fp16Ops_l214_28),2'b00};
  assign when_Fp16Ops_l203_7 = (5'h0d <= _zz_when_Fp16Ops_l203_31);
  always @(*) begin
    if(when_Fp16Ops_l203_7) begin
      _zz_when_Fp16Ops_l222_22 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_22 = ({(_zz_when_Fp16Ops_l214_30 ? _zz_when_Fp16Ops_l214_28 : _zz_when_Fp16Ops_l214_29),2'b00} >>> _zz_when_Fp16Ops_l203_31);
    end
  end

  assign when_Fp16Ops_l214_7 = (_zz_when_Fp16Ops_l214_31 != (_zz_when_Fp16Ops_l214_30 ? _zz_when_Fp16Ops_l163_14 : _zz_when_Fp16Ops_l163_15));
  always @(*) begin
    if(when_Fp16Ops_l214_7) begin
      _zz_when_Fp16Ops_l222_23 = (_zz__zz_when_Fp16Ops_l222_23 - _zz__zz_when_Fp16Ops_l222_23_1);
    end else begin
      _zz_when_Fp16Ops_l222_23 = (_zz__zz_when_Fp16Ops_l222_23_2 + _zz__zz_when_Fp16Ops_l222_23_3);
    end
  end

  assign when_Fp16Ops_l222_7 = (_zz_when_Fp16Ops_l222_23 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l262_7 = 4'b0000;
    if(when_Fp16Ops_l234_7) begin
      switch_Fp16Ops_l262_7 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l235_7) begin
        switch_Fp16Ops_l262_7 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l236_7) begin
          switch_Fp16Ops_l262_7 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l237_7) begin
            switch_Fp16Ops_l262_7 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l238_7) begin
              switch_Fp16Ops_l262_7 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l239_7) begin
                switch_Fp16Ops_l262_7 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l240_7) begin
                  switch_Fp16Ops_l262_7 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l241_7) begin
                    switch_Fp16Ops_l262_7 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l242_7) begin
                      switch_Fp16Ops_l262_7 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l243_7) begin
                        switch_Fp16Ops_l262_7 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l244_7) begin
                          switch_Fp16Ops_l262_7 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l245_7) begin
                            switch_Fp16Ops_l262_7 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l246_7) begin
                              switch_Fp16Ops_l262_7 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l262_7 = 4'b0000;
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

  assign when_Fp16Ops_l234_7 = _zz_when_Fp16Ops_l222_23[13];
  assign when_Fp16Ops_l235_7 = _zz_when_Fp16Ops_l222_23[12];
  assign when_Fp16Ops_l236_7 = _zz_when_Fp16Ops_l222_23[11];
  assign when_Fp16Ops_l237_7 = _zz_when_Fp16Ops_l222_23[10];
  assign when_Fp16Ops_l238_7 = _zz_when_Fp16Ops_l222_23[9];
  assign when_Fp16Ops_l239_7 = _zz_when_Fp16Ops_l222_23[8];
  assign when_Fp16Ops_l240_7 = _zz_when_Fp16Ops_l222_23[7];
  assign when_Fp16Ops_l241_7 = _zz_when_Fp16Ops_l222_23[6];
  assign when_Fp16Ops_l242_7 = _zz_when_Fp16Ops_l222_23[5];
  assign when_Fp16Ops_l243_7 = _zz_when_Fp16Ops_l222_23[4];
  assign when_Fp16Ops_l244_7 = _zz_when_Fp16Ops_l222_23[3];
  assign when_Fp16Ops_l245_7 = _zz_when_Fp16Ops_l222_23[2];
  assign when_Fp16Ops_l246_7 = _zz_when_Fp16Ops_l222_23[1];
  always @(*) begin
    case(switch_Fp16Ops_l262_7)
      4'b1101 : begin
        _zz_when_Fp16Ops_l288_14 = (_zz_when_Fp16Ops_l222_23 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l288_14 = _zz_when_Fp16Ops_l222_23;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l288_14 = (_zz_when_Fp16Ops_l222_23 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l288_14 = (_zz_when_Fp16Ops_l222_23 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l288_14 = (_zz_when_Fp16Ops_l222_23 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l288_14 = (_zz_when_Fp16Ops_l222_23 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l288_14 = (_zz_when_Fp16Ops_l222_23 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l288_14 = (_zz_when_Fp16Ops_l222_23 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l288_14 = (_zz_when_Fp16Ops_l222_23 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l288_14 = (_zz_when_Fp16Ops_l222_23 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l288_14 = (_zz_when_Fp16Ops_l222_23 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l288_14 = (_zz_when_Fp16Ops_l222_23 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l288_14 = (_zz_when_Fp16Ops_l222_23 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l288_14 = (_zz_when_Fp16Ops_l222_23 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l288_15 = (_zz__zz_when_Fp16Ops_l288_15 + _zz__zz_when_Fp16Ops_l288_15_2);
  assign when_Fp16Ops_l288_7 = _zz_when_Fp16Ops_l288_15[10];
  assign _zz_when_Fp16Ops_l294_7 = ($signed(_zz__zz_when_Fp16Ops_l294_7_1) + $signed(_zz__zz_when_Fp16Ops_l294_7_7));
  always @(*) begin
    if(when_Fp16Ops_l288_7) begin
      _zz_sub_result_3_1 = 10'h0;
    end else begin
      _zz_sub_result_3_1 = _zz_when_Fp16Ops_l288_15[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_7 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_7));
  assign when_Fp16Ops_l296_7 = ($signed(_zz_when_Fp16Ops_l294_7) <= $signed(8'h0));
  assign when_Fp16Ops_l162_7 = (when_Fp16Ops_l168_7 && when_Fp16Ops_l170_7);
  assign when_Fp16Ops_l172_7 = (when_Fp16Ops_l174_7 && when_Fp16Ops_l176_7);
  assign sub_result_3 = _zz_sub_result_3;
  assign _zz_mul_result_3_1 = (a_lanes_3[15] ^ b_lanes_3[15]);
  assign _zz_when_Fp16Ops_l70_44 = (a_lanes_3[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_45 = (b_lanes_3[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_46 = ((a_lanes_3[14 : 10] == 5'h1f) && (a_lanes_3[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_47 = ((b_lanes_3[14 : 10] == 5'h1f) && (b_lanes_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_11 = (((a_lanes_3[14 : 10] == 5'h1f) && (a_lanes_3[9 : 0] != 10'h0)) || ((b_lanes_3[14 : 10] == 5'h1f) && (b_lanes_3[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_11) begin
      _zz_mul_result_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_11) begin
        _zz_mul_result_3 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_11) begin
          _zz_mul_result_3 = {{_zz_mul_result_3_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_11) begin
            _zz_mul_result_3 = {_zz_mul_result_3_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_11) begin
              _zz_mul_result_3 = {{_zz_mul_result_3_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_11) begin
                _zz_mul_result_3 = {_zz_mul_result_3_1,15'h0};
              end else begin
                _zz_mul_result_3 = {{_zz_mul_result_3_1,_zz__zz_mul_result_3},_zz_mul_result_3_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100_11 = ({1'b1,a_lanes_3[9 : 0]} * {1'b1,b_lanes_3[9 : 0]});
  assign when_Fp16Ops_l100_11 = _zz_when_Fp16Ops_l100_11[21];
  always @(*) begin
    if(when_Fp16Ops_l100_11) begin
      _zz_when_Fp16Ops_l113_33 = _zz_when_Fp16Ops_l100_11[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l113_33 = _zz_when_Fp16Ops_l100_11[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l100_11) begin
      _zz_when_Fp16Ops_l113_34 = _zz_when_Fp16Ops_l100_11[10];
    end else begin
      _zz_when_Fp16Ops_l113_34 = _zz_when_Fp16Ops_l100_11[9];
    end
  end

  assign _zz_when_Fp16Ops_l113_35 = (_zz__zz_when_Fp16Ops_l113_35 + _zz__zz_when_Fp16Ops_l113_35_1);
  assign when_Fp16Ops_l113_11 = _zz_when_Fp16Ops_l113_35[10];
  assign _zz_when_Fp16Ops_l120_11 = ($signed(_zz__zz_when_Fp16Ops_l120_11_1) + $signed(_zz__zz_when_Fp16Ops_l120_11_13));
  always @(*) begin
    if(when_Fp16Ops_l113_11) begin
      _zz_mul_result_3_2 = 10'h0;
    end else begin
      _zz_mul_result_3_2 = _zz_when_Fp16Ops_l113_35[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_11 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_11));
  assign when_Fp16Ops_l122_11 = ($signed(_zz_when_Fp16Ops_l120_11) <= $signed(8'h0));
  assign when_Fp16Ops_l70_11 = ((_zz_when_Fp16Ops_l70_46 && _zz_when_Fp16Ops_l70_45) || (_zz_when_Fp16Ops_l70_44 && _zz_when_Fp16Ops_l70_47));
  assign when_Fp16Ops_l72_11 = (_zz_when_Fp16Ops_l70_46 || _zz_when_Fp16Ops_l70_47);
  assign when_Fp16Ops_l74_11 = (_zz_when_Fp16Ops_l70_44 || _zz_when_Fp16Ops_l70_45);
  assign mul_result_3 = _zz_mul_result_3;
  assign _zz_when_Fp16Ops_l163_16 = a_lanes_4[15];
  assign _zz_when_Fp16Ops_l163_17 = b_lanes_4[15];
  assign _zz_when_Fp16Ops_l203_32 = a_lanes_4[14 : 10];
  assign _zz_when_Fp16Ops_l203_33 = b_lanes_4[14 : 10];
  assign when_Fp16Ops_l174_8 = (a_lanes_4[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_8 = (b_lanes_4[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_8 = ((a_lanes_4[14 : 10] == 5'h1f) && (a_lanes_4[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_8 = ((b_lanes_4[14 : 10] == 5'h1f) && (b_lanes_4[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_8 = (((a_lanes_4[14 : 10] == 5'h1f) && (a_lanes_4[9 : 0] != 10'h0)) || ((b_lanes_4[14 : 10] == 5'h1f) && (b_lanes_4[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_8) begin
      _zz_add_result_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_8) begin
        if(when_Fp16Ops_l163_8) begin
          _zz_add_result_4 = 16'h7e00;
        end else begin
          _zz_add_result_4 = a_lanes_4;
        end
      end else begin
        if(when_Fp16Ops_l168_8) begin
          _zz_add_result_4 = a_lanes_4;
        end else begin
          if(when_Fp16Ops_l170_8) begin
            _zz_add_result_4 = b_lanes_4;
          end else begin
            if(when_Fp16Ops_l172_8) begin
              _zz_add_result_4 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_8) begin
                _zz_add_result_4 = b_lanes_4;
              end else begin
                if(when_Fp16Ops_l176_8) begin
                  _zz_add_result_4 = a_lanes_4;
                end else begin
                  if(when_Fp16Ops_l222_8) begin
                    _zz_add_result_4 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_8) begin
                      _zz_add_result_4 = {{_zz_when_Fp16Ops_l214_35,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_8) begin
                        _zz_add_result_4 = {_zz_when_Fp16Ops_l214_35,15'h0};
                      end else begin
                        _zz_add_result_4 = {{_zz_when_Fp16Ops_l214_35,_zz__zz_add_result_4},_zz_add_result_4_1};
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

  assign when_Fp16Ops_l163_8 = (_zz_when_Fp16Ops_l163_16 != _zz_when_Fp16Ops_l163_17);
  assign _zz_when_Fp16Ops_l214_32 = {1'b1,a_lanes_4[9 : 0]};
  assign _zz_when_Fp16Ops_l214_33 = {1'b1,b_lanes_4[9 : 0]};
  assign _zz_when_Fp16Ops_l214_34 = ((_zz_when_Fp16Ops_l203_32 < _zz_when_Fp16Ops_l203_33) || ((_zz_when_Fp16Ops_l203_33 == _zz_when_Fp16Ops_l203_32) && (_zz_when_Fp16Ops_l214_32 < _zz_when_Fp16Ops_l214_33)));
  assign _zz_when_Fp16Ops_l214_35 = (_zz_when_Fp16Ops_l214_34 ? _zz_when_Fp16Ops_l163_17 : _zz_when_Fp16Ops_l163_16);
  assign _zz_when_Fp16Ops_l203_34 = (_zz_when_Fp16Ops_l214_34 ? _zz_when_Fp16Ops_l203_33 : _zz_when_Fp16Ops_l203_32);
  assign _zz_when_Fp16Ops_l203_35 = (_zz_when_Fp16Ops_l203_34 - (_zz_when_Fp16Ops_l214_34 ? _zz_when_Fp16Ops_l203_32 : _zz_when_Fp16Ops_l203_33));
  assign _zz_when_Fp16Ops_l222_24 = {(_zz_when_Fp16Ops_l214_34 ? _zz_when_Fp16Ops_l214_33 : _zz_when_Fp16Ops_l214_32),2'b00};
  assign when_Fp16Ops_l203_8 = (5'h0d <= _zz_when_Fp16Ops_l203_35);
  always @(*) begin
    if(when_Fp16Ops_l203_8) begin
      _zz_when_Fp16Ops_l222_25 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_25 = ({(_zz_when_Fp16Ops_l214_34 ? _zz_when_Fp16Ops_l214_32 : _zz_when_Fp16Ops_l214_33),2'b00} >>> _zz_when_Fp16Ops_l203_35);
    end
  end

  assign when_Fp16Ops_l214_8 = (_zz_when_Fp16Ops_l214_35 != (_zz_when_Fp16Ops_l214_34 ? _zz_when_Fp16Ops_l163_16 : _zz_when_Fp16Ops_l163_17));
  always @(*) begin
    if(when_Fp16Ops_l214_8) begin
      _zz_when_Fp16Ops_l222_26 = (_zz__zz_when_Fp16Ops_l222_26 - _zz__zz_when_Fp16Ops_l222_26_1);
    end else begin
      _zz_when_Fp16Ops_l222_26 = (_zz__zz_when_Fp16Ops_l222_26_2 + _zz__zz_when_Fp16Ops_l222_26_3);
    end
  end

  assign when_Fp16Ops_l222_8 = (_zz_when_Fp16Ops_l222_26 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l262_8 = 4'b0000;
    if(when_Fp16Ops_l234_8) begin
      switch_Fp16Ops_l262_8 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l235_8) begin
        switch_Fp16Ops_l262_8 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l236_8) begin
          switch_Fp16Ops_l262_8 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l237_8) begin
            switch_Fp16Ops_l262_8 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l238_8) begin
              switch_Fp16Ops_l262_8 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l239_8) begin
                switch_Fp16Ops_l262_8 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l240_8) begin
                  switch_Fp16Ops_l262_8 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l241_8) begin
                    switch_Fp16Ops_l262_8 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l242_8) begin
                      switch_Fp16Ops_l262_8 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l243_8) begin
                        switch_Fp16Ops_l262_8 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l244_8) begin
                          switch_Fp16Ops_l262_8 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l245_8) begin
                            switch_Fp16Ops_l262_8 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l246_8) begin
                              switch_Fp16Ops_l262_8 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l262_8 = 4'b0000;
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

  assign when_Fp16Ops_l234_8 = _zz_when_Fp16Ops_l222_26[13];
  assign when_Fp16Ops_l235_8 = _zz_when_Fp16Ops_l222_26[12];
  assign when_Fp16Ops_l236_8 = _zz_when_Fp16Ops_l222_26[11];
  assign when_Fp16Ops_l237_8 = _zz_when_Fp16Ops_l222_26[10];
  assign when_Fp16Ops_l238_8 = _zz_when_Fp16Ops_l222_26[9];
  assign when_Fp16Ops_l239_8 = _zz_when_Fp16Ops_l222_26[8];
  assign when_Fp16Ops_l240_8 = _zz_when_Fp16Ops_l222_26[7];
  assign when_Fp16Ops_l241_8 = _zz_when_Fp16Ops_l222_26[6];
  assign when_Fp16Ops_l242_8 = _zz_when_Fp16Ops_l222_26[5];
  assign when_Fp16Ops_l243_8 = _zz_when_Fp16Ops_l222_26[4];
  assign when_Fp16Ops_l244_8 = _zz_when_Fp16Ops_l222_26[3];
  assign when_Fp16Ops_l245_8 = _zz_when_Fp16Ops_l222_26[2];
  assign when_Fp16Ops_l246_8 = _zz_when_Fp16Ops_l222_26[1];
  always @(*) begin
    case(switch_Fp16Ops_l262_8)
      4'b1101 : begin
        _zz_when_Fp16Ops_l288_16 = (_zz_when_Fp16Ops_l222_26 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l288_16 = _zz_when_Fp16Ops_l222_26;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l288_16 = (_zz_when_Fp16Ops_l222_26 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l288_16 = (_zz_when_Fp16Ops_l222_26 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l288_16 = (_zz_when_Fp16Ops_l222_26 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l288_16 = (_zz_when_Fp16Ops_l222_26 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l288_16 = (_zz_when_Fp16Ops_l222_26 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l288_16 = (_zz_when_Fp16Ops_l222_26 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l288_16 = (_zz_when_Fp16Ops_l222_26 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l288_16 = (_zz_when_Fp16Ops_l222_26 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l288_16 = (_zz_when_Fp16Ops_l222_26 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l288_16 = (_zz_when_Fp16Ops_l222_26 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l288_16 = (_zz_when_Fp16Ops_l222_26 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l288_16 = (_zz_when_Fp16Ops_l222_26 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l288_17 = (_zz__zz_when_Fp16Ops_l288_17 + _zz__zz_when_Fp16Ops_l288_17_2);
  assign when_Fp16Ops_l288_8 = _zz_when_Fp16Ops_l288_17[10];
  assign _zz_when_Fp16Ops_l294_8 = ($signed(_zz__zz_when_Fp16Ops_l294_8_1) + $signed(_zz__zz_when_Fp16Ops_l294_8_7));
  always @(*) begin
    if(when_Fp16Ops_l288_8) begin
      _zz_add_result_4_1 = 10'h0;
    end else begin
      _zz_add_result_4_1 = _zz_when_Fp16Ops_l288_17[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_8 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_8));
  assign when_Fp16Ops_l296_8 = ($signed(_zz_when_Fp16Ops_l294_8) <= $signed(8'h0));
  assign when_Fp16Ops_l162_8 = (when_Fp16Ops_l168_8 && when_Fp16Ops_l170_8);
  assign when_Fp16Ops_l172_8 = (when_Fp16Ops_l174_8 && when_Fp16Ops_l176_8);
  assign add_result_4 = _zz_add_result_4;
  assign _zz_when_Fp16Ops_l176_4 = {(! b_lanes_4[15]),b_lanes_4[14 : 0]};
  assign _zz_when_Fp16Ops_l163_18 = a_lanes_4[15];
  assign _zz_when_Fp16Ops_l163_19 = _zz_when_Fp16Ops_l176_4[15];
  assign _zz_when_Fp16Ops_l203_36 = a_lanes_4[14 : 10];
  assign _zz_when_Fp16Ops_l203_37 = _zz_when_Fp16Ops_l176_4[14 : 10];
  assign when_Fp16Ops_l174_9 = (a_lanes_4[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_9 = (_zz_when_Fp16Ops_l176_4[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_9 = ((a_lanes_4[14 : 10] == 5'h1f) && (a_lanes_4[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_9 = ((_zz_when_Fp16Ops_l176_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l176_4[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_9 = (((a_lanes_4[14 : 10] == 5'h1f) && (a_lanes_4[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l176_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l176_4[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_9) begin
      _zz_sub_result_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_9) begin
        if(when_Fp16Ops_l163_9) begin
          _zz_sub_result_4 = 16'h7e00;
        end else begin
          _zz_sub_result_4 = a_lanes_4;
        end
      end else begin
        if(when_Fp16Ops_l168_9) begin
          _zz_sub_result_4 = a_lanes_4;
        end else begin
          if(when_Fp16Ops_l170_9) begin
            _zz_sub_result_4 = _zz_when_Fp16Ops_l176_4;
          end else begin
            if(when_Fp16Ops_l172_9) begin
              _zz_sub_result_4 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_9) begin
                _zz_sub_result_4 = _zz_when_Fp16Ops_l176_4;
              end else begin
                if(when_Fp16Ops_l176_9) begin
                  _zz_sub_result_4 = a_lanes_4;
                end else begin
                  if(when_Fp16Ops_l222_9) begin
                    _zz_sub_result_4 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_9) begin
                      _zz_sub_result_4 = {{_zz_when_Fp16Ops_l214_39,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_9) begin
                        _zz_sub_result_4 = {_zz_when_Fp16Ops_l214_39,15'h0};
                      end else begin
                        _zz_sub_result_4 = {{_zz_when_Fp16Ops_l214_39,_zz__zz_sub_result_4},_zz_sub_result_4_1};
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

  assign when_Fp16Ops_l163_9 = (_zz_when_Fp16Ops_l163_18 != _zz_when_Fp16Ops_l163_19);
  assign _zz_when_Fp16Ops_l214_36 = {1'b1,a_lanes_4[9 : 0]};
  assign _zz_when_Fp16Ops_l214_37 = {1'b1,_zz_when_Fp16Ops_l176_4[9 : 0]};
  assign _zz_when_Fp16Ops_l214_38 = ((_zz_when_Fp16Ops_l203_36 < _zz_when_Fp16Ops_l203_37) || ((_zz_when_Fp16Ops_l203_37 == _zz_when_Fp16Ops_l203_36) && (_zz_when_Fp16Ops_l214_36 < _zz_when_Fp16Ops_l214_37)));
  assign _zz_when_Fp16Ops_l214_39 = (_zz_when_Fp16Ops_l214_38 ? _zz_when_Fp16Ops_l163_19 : _zz_when_Fp16Ops_l163_18);
  assign _zz_when_Fp16Ops_l203_38 = (_zz_when_Fp16Ops_l214_38 ? _zz_when_Fp16Ops_l203_37 : _zz_when_Fp16Ops_l203_36);
  assign _zz_when_Fp16Ops_l203_39 = (_zz_when_Fp16Ops_l203_38 - (_zz_when_Fp16Ops_l214_38 ? _zz_when_Fp16Ops_l203_36 : _zz_when_Fp16Ops_l203_37));
  assign _zz_when_Fp16Ops_l222_27 = {(_zz_when_Fp16Ops_l214_38 ? _zz_when_Fp16Ops_l214_37 : _zz_when_Fp16Ops_l214_36),2'b00};
  assign when_Fp16Ops_l203_9 = (5'h0d <= _zz_when_Fp16Ops_l203_39);
  always @(*) begin
    if(when_Fp16Ops_l203_9) begin
      _zz_when_Fp16Ops_l222_28 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_28 = ({(_zz_when_Fp16Ops_l214_38 ? _zz_when_Fp16Ops_l214_36 : _zz_when_Fp16Ops_l214_37),2'b00} >>> _zz_when_Fp16Ops_l203_39);
    end
  end

  assign when_Fp16Ops_l214_9 = (_zz_when_Fp16Ops_l214_39 != (_zz_when_Fp16Ops_l214_38 ? _zz_when_Fp16Ops_l163_18 : _zz_when_Fp16Ops_l163_19));
  always @(*) begin
    if(when_Fp16Ops_l214_9) begin
      _zz_when_Fp16Ops_l222_29 = (_zz__zz_when_Fp16Ops_l222_29 - _zz__zz_when_Fp16Ops_l222_29_1);
    end else begin
      _zz_when_Fp16Ops_l222_29 = (_zz__zz_when_Fp16Ops_l222_29_2 + _zz__zz_when_Fp16Ops_l222_29_3);
    end
  end

  assign when_Fp16Ops_l222_9 = (_zz_when_Fp16Ops_l222_29 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l262_9 = 4'b0000;
    if(when_Fp16Ops_l234_9) begin
      switch_Fp16Ops_l262_9 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l235_9) begin
        switch_Fp16Ops_l262_9 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l236_9) begin
          switch_Fp16Ops_l262_9 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l237_9) begin
            switch_Fp16Ops_l262_9 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l238_9) begin
              switch_Fp16Ops_l262_9 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l239_9) begin
                switch_Fp16Ops_l262_9 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l240_9) begin
                  switch_Fp16Ops_l262_9 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l241_9) begin
                    switch_Fp16Ops_l262_9 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l242_9) begin
                      switch_Fp16Ops_l262_9 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l243_9) begin
                        switch_Fp16Ops_l262_9 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l244_9) begin
                          switch_Fp16Ops_l262_9 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l245_9) begin
                            switch_Fp16Ops_l262_9 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l246_9) begin
                              switch_Fp16Ops_l262_9 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l262_9 = 4'b0000;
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

  assign when_Fp16Ops_l234_9 = _zz_when_Fp16Ops_l222_29[13];
  assign when_Fp16Ops_l235_9 = _zz_when_Fp16Ops_l222_29[12];
  assign when_Fp16Ops_l236_9 = _zz_when_Fp16Ops_l222_29[11];
  assign when_Fp16Ops_l237_9 = _zz_when_Fp16Ops_l222_29[10];
  assign when_Fp16Ops_l238_9 = _zz_when_Fp16Ops_l222_29[9];
  assign when_Fp16Ops_l239_9 = _zz_when_Fp16Ops_l222_29[8];
  assign when_Fp16Ops_l240_9 = _zz_when_Fp16Ops_l222_29[7];
  assign when_Fp16Ops_l241_9 = _zz_when_Fp16Ops_l222_29[6];
  assign when_Fp16Ops_l242_9 = _zz_when_Fp16Ops_l222_29[5];
  assign when_Fp16Ops_l243_9 = _zz_when_Fp16Ops_l222_29[4];
  assign when_Fp16Ops_l244_9 = _zz_when_Fp16Ops_l222_29[3];
  assign when_Fp16Ops_l245_9 = _zz_when_Fp16Ops_l222_29[2];
  assign when_Fp16Ops_l246_9 = _zz_when_Fp16Ops_l222_29[1];
  always @(*) begin
    case(switch_Fp16Ops_l262_9)
      4'b1101 : begin
        _zz_when_Fp16Ops_l288_18 = (_zz_when_Fp16Ops_l222_29 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l288_18 = _zz_when_Fp16Ops_l222_29;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l288_18 = (_zz_when_Fp16Ops_l222_29 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l288_18 = (_zz_when_Fp16Ops_l222_29 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l288_18 = (_zz_when_Fp16Ops_l222_29 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l288_18 = (_zz_when_Fp16Ops_l222_29 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l288_18 = (_zz_when_Fp16Ops_l222_29 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l288_18 = (_zz_when_Fp16Ops_l222_29 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l288_18 = (_zz_when_Fp16Ops_l222_29 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l288_18 = (_zz_when_Fp16Ops_l222_29 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l288_18 = (_zz_when_Fp16Ops_l222_29 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l288_18 = (_zz_when_Fp16Ops_l222_29 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l288_18 = (_zz_when_Fp16Ops_l222_29 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l288_18 = (_zz_when_Fp16Ops_l222_29 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l288_19 = (_zz__zz_when_Fp16Ops_l288_19 + _zz__zz_when_Fp16Ops_l288_19_2);
  assign when_Fp16Ops_l288_9 = _zz_when_Fp16Ops_l288_19[10];
  assign _zz_when_Fp16Ops_l294_9 = ($signed(_zz__zz_when_Fp16Ops_l294_9) + $signed(_zz__zz_when_Fp16Ops_l294_9_6));
  always @(*) begin
    if(when_Fp16Ops_l288_9) begin
      _zz_sub_result_4_1 = 10'h0;
    end else begin
      _zz_sub_result_4_1 = _zz_when_Fp16Ops_l288_19[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_9 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_9));
  assign when_Fp16Ops_l296_9 = ($signed(_zz_when_Fp16Ops_l294_9) <= $signed(8'h0));
  assign when_Fp16Ops_l162_9 = (when_Fp16Ops_l168_9 && when_Fp16Ops_l170_9);
  assign when_Fp16Ops_l172_9 = (when_Fp16Ops_l174_9 && when_Fp16Ops_l176_9);
  assign sub_result_4 = _zz_sub_result_4;
  assign _zz_mul_result_4_1 = (a_lanes_4[15] ^ b_lanes_4[15]);
  assign _zz_when_Fp16Ops_l70_48 = (a_lanes_4[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_49 = (b_lanes_4[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_50 = ((a_lanes_4[14 : 10] == 5'h1f) && (a_lanes_4[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_51 = ((b_lanes_4[14 : 10] == 5'h1f) && (b_lanes_4[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_12 = (((a_lanes_4[14 : 10] == 5'h1f) && (a_lanes_4[9 : 0] != 10'h0)) || ((b_lanes_4[14 : 10] == 5'h1f) && (b_lanes_4[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_12) begin
      _zz_mul_result_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_12) begin
        _zz_mul_result_4 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_12) begin
          _zz_mul_result_4 = {{_zz_mul_result_4_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_12) begin
            _zz_mul_result_4 = {_zz_mul_result_4_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_12) begin
              _zz_mul_result_4 = {{_zz_mul_result_4_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_12) begin
                _zz_mul_result_4 = {_zz_mul_result_4_1,15'h0};
              end else begin
                _zz_mul_result_4 = {{_zz_mul_result_4_1,_zz__zz_mul_result_4},_zz_mul_result_4_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100_12 = ({1'b1,a_lanes_4[9 : 0]} * {1'b1,b_lanes_4[9 : 0]});
  assign when_Fp16Ops_l100_12 = _zz_when_Fp16Ops_l100_12[21];
  always @(*) begin
    if(when_Fp16Ops_l100_12) begin
      _zz_when_Fp16Ops_l113_36 = _zz_when_Fp16Ops_l100_12[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l113_36 = _zz_when_Fp16Ops_l100_12[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l100_12) begin
      _zz_when_Fp16Ops_l113_37 = _zz_when_Fp16Ops_l100_12[10];
    end else begin
      _zz_when_Fp16Ops_l113_37 = _zz_when_Fp16Ops_l100_12[9];
    end
  end

  assign _zz_when_Fp16Ops_l113_38 = (_zz__zz_when_Fp16Ops_l113_38 + _zz__zz_when_Fp16Ops_l113_38_1);
  assign when_Fp16Ops_l113_12 = _zz_when_Fp16Ops_l113_38[10];
  assign _zz_when_Fp16Ops_l120_12 = ($signed(_zz__zz_when_Fp16Ops_l120_12_1) + $signed(_zz__zz_when_Fp16Ops_l120_12_13));
  always @(*) begin
    if(when_Fp16Ops_l113_12) begin
      _zz_mul_result_4_2 = 10'h0;
    end else begin
      _zz_mul_result_4_2 = _zz_when_Fp16Ops_l113_38[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_12 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_12));
  assign when_Fp16Ops_l122_12 = ($signed(_zz_when_Fp16Ops_l120_12) <= $signed(8'h0));
  assign when_Fp16Ops_l70_12 = ((_zz_when_Fp16Ops_l70_50 && _zz_when_Fp16Ops_l70_49) || (_zz_when_Fp16Ops_l70_48 && _zz_when_Fp16Ops_l70_51));
  assign when_Fp16Ops_l72_12 = (_zz_when_Fp16Ops_l70_50 || _zz_when_Fp16Ops_l70_51);
  assign when_Fp16Ops_l74_12 = (_zz_when_Fp16Ops_l70_48 || _zz_when_Fp16Ops_l70_49);
  assign mul_result_4 = _zz_mul_result_4;
  assign _zz_when_Fp16Ops_l163_20 = a_lanes_5[15];
  assign _zz_when_Fp16Ops_l163_21 = b_lanes_5[15];
  assign _zz_when_Fp16Ops_l203_40 = a_lanes_5[14 : 10];
  assign _zz_when_Fp16Ops_l203_41 = b_lanes_5[14 : 10];
  assign when_Fp16Ops_l174_10 = (a_lanes_5[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_10 = (b_lanes_5[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_10 = ((a_lanes_5[14 : 10] == 5'h1f) && (a_lanes_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_10 = ((b_lanes_5[14 : 10] == 5'h1f) && (b_lanes_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_10 = (((a_lanes_5[14 : 10] == 5'h1f) && (a_lanes_5[9 : 0] != 10'h0)) || ((b_lanes_5[14 : 10] == 5'h1f) && (b_lanes_5[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_10) begin
      _zz_add_result_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_10) begin
        if(when_Fp16Ops_l163_10) begin
          _zz_add_result_5 = 16'h7e00;
        end else begin
          _zz_add_result_5 = a_lanes_5;
        end
      end else begin
        if(when_Fp16Ops_l168_10) begin
          _zz_add_result_5 = a_lanes_5;
        end else begin
          if(when_Fp16Ops_l170_10) begin
            _zz_add_result_5 = b_lanes_5;
          end else begin
            if(when_Fp16Ops_l172_10) begin
              _zz_add_result_5 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_10) begin
                _zz_add_result_5 = b_lanes_5;
              end else begin
                if(when_Fp16Ops_l176_10) begin
                  _zz_add_result_5 = a_lanes_5;
                end else begin
                  if(when_Fp16Ops_l222_10) begin
                    _zz_add_result_5 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_10) begin
                      _zz_add_result_5 = {{_zz_when_Fp16Ops_l214_43,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_10) begin
                        _zz_add_result_5 = {_zz_when_Fp16Ops_l214_43,15'h0};
                      end else begin
                        _zz_add_result_5 = {{_zz_when_Fp16Ops_l214_43,_zz__zz_add_result_5},_zz_add_result_5_1};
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

  assign when_Fp16Ops_l163_10 = (_zz_when_Fp16Ops_l163_20 != _zz_when_Fp16Ops_l163_21);
  assign _zz_when_Fp16Ops_l214_40 = {1'b1,a_lanes_5[9 : 0]};
  assign _zz_when_Fp16Ops_l214_41 = {1'b1,b_lanes_5[9 : 0]};
  assign _zz_when_Fp16Ops_l214_42 = ((_zz_when_Fp16Ops_l203_40 < _zz_when_Fp16Ops_l203_41) || ((_zz_when_Fp16Ops_l203_41 == _zz_when_Fp16Ops_l203_40) && (_zz_when_Fp16Ops_l214_40 < _zz_when_Fp16Ops_l214_41)));
  assign _zz_when_Fp16Ops_l214_43 = (_zz_when_Fp16Ops_l214_42 ? _zz_when_Fp16Ops_l163_21 : _zz_when_Fp16Ops_l163_20);
  assign _zz_when_Fp16Ops_l203_42 = (_zz_when_Fp16Ops_l214_42 ? _zz_when_Fp16Ops_l203_41 : _zz_when_Fp16Ops_l203_40);
  assign _zz_when_Fp16Ops_l203_43 = (_zz_when_Fp16Ops_l203_42 - (_zz_when_Fp16Ops_l214_42 ? _zz_when_Fp16Ops_l203_40 : _zz_when_Fp16Ops_l203_41));
  assign _zz_when_Fp16Ops_l222_30 = {(_zz_when_Fp16Ops_l214_42 ? _zz_when_Fp16Ops_l214_41 : _zz_when_Fp16Ops_l214_40),2'b00};
  assign when_Fp16Ops_l203_10 = (5'h0d <= _zz_when_Fp16Ops_l203_43);
  always @(*) begin
    if(when_Fp16Ops_l203_10) begin
      _zz_when_Fp16Ops_l222_31 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_31 = ({(_zz_when_Fp16Ops_l214_42 ? _zz_when_Fp16Ops_l214_40 : _zz_when_Fp16Ops_l214_41),2'b00} >>> _zz_when_Fp16Ops_l203_43);
    end
  end

  assign when_Fp16Ops_l214_10 = (_zz_when_Fp16Ops_l214_43 != (_zz_when_Fp16Ops_l214_42 ? _zz_when_Fp16Ops_l163_20 : _zz_when_Fp16Ops_l163_21));
  always @(*) begin
    if(when_Fp16Ops_l214_10) begin
      _zz_when_Fp16Ops_l222_32 = (_zz__zz_when_Fp16Ops_l222_32 - _zz__zz_when_Fp16Ops_l222_32_1);
    end else begin
      _zz_when_Fp16Ops_l222_32 = (_zz__zz_when_Fp16Ops_l222_32_2 + _zz__zz_when_Fp16Ops_l222_32_3);
    end
  end

  assign when_Fp16Ops_l222_10 = (_zz_when_Fp16Ops_l222_32 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l262_10 = 4'b0000;
    if(when_Fp16Ops_l234_10) begin
      switch_Fp16Ops_l262_10 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l235_10) begin
        switch_Fp16Ops_l262_10 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l236_10) begin
          switch_Fp16Ops_l262_10 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l237_10) begin
            switch_Fp16Ops_l262_10 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l238_10) begin
              switch_Fp16Ops_l262_10 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l239_10) begin
                switch_Fp16Ops_l262_10 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l240_10) begin
                  switch_Fp16Ops_l262_10 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l241_10) begin
                    switch_Fp16Ops_l262_10 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l242_10) begin
                      switch_Fp16Ops_l262_10 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l243_10) begin
                        switch_Fp16Ops_l262_10 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l244_10) begin
                          switch_Fp16Ops_l262_10 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l245_10) begin
                            switch_Fp16Ops_l262_10 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l246_10) begin
                              switch_Fp16Ops_l262_10 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l262_10 = 4'b0000;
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

  assign when_Fp16Ops_l234_10 = _zz_when_Fp16Ops_l222_32[13];
  assign when_Fp16Ops_l235_10 = _zz_when_Fp16Ops_l222_32[12];
  assign when_Fp16Ops_l236_10 = _zz_when_Fp16Ops_l222_32[11];
  assign when_Fp16Ops_l237_10 = _zz_when_Fp16Ops_l222_32[10];
  assign when_Fp16Ops_l238_10 = _zz_when_Fp16Ops_l222_32[9];
  assign when_Fp16Ops_l239_10 = _zz_when_Fp16Ops_l222_32[8];
  assign when_Fp16Ops_l240_10 = _zz_when_Fp16Ops_l222_32[7];
  assign when_Fp16Ops_l241_10 = _zz_when_Fp16Ops_l222_32[6];
  assign when_Fp16Ops_l242_10 = _zz_when_Fp16Ops_l222_32[5];
  assign when_Fp16Ops_l243_10 = _zz_when_Fp16Ops_l222_32[4];
  assign when_Fp16Ops_l244_10 = _zz_when_Fp16Ops_l222_32[3];
  assign when_Fp16Ops_l245_10 = _zz_when_Fp16Ops_l222_32[2];
  assign when_Fp16Ops_l246_10 = _zz_when_Fp16Ops_l222_32[1];
  always @(*) begin
    case(switch_Fp16Ops_l262_10)
      4'b1101 : begin
        _zz_when_Fp16Ops_l288_20 = (_zz_when_Fp16Ops_l222_32 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l288_20 = _zz_when_Fp16Ops_l222_32;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l288_20 = (_zz_when_Fp16Ops_l222_32 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l288_20 = (_zz_when_Fp16Ops_l222_32 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l288_20 = (_zz_when_Fp16Ops_l222_32 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l288_20 = (_zz_when_Fp16Ops_l222_32 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l288_20 = (_zz_when_Fp16Ops_l222_32 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l288_20 = (_zz_when_Fp16Ops_l222_32 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l288_20 = (_zz_when_Fp16Ops_l222_32 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l288_20 = (_zz_when_Fp16Ops_l222_32 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l288_20 = (_zz_when_Fp16Ops_l222_32 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l288_20 = (_zz_when_Fp16Ops_l222_32 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l288_20 = (_zz_when_Fp16Ops_l222_32 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l288_20 = (_zz_when_Fp16Ops_l222_32 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l288_21 = (_zz__zz_when_Fp16Ops_l288_21 + _zz__zz_when_Fp16Ops_l288_21_2);
  assign when_Fp16Ops_l288_10 = _zz_when_Fp16Ops_l288_21[10];
  assign _zz_when_Fp16Ops_l294_10 = ($signed(_zz__zz_when_Fp16Ops_l294_10) + $signed(_zz__zz_when_Fp16Ops_l294_10_6));
  always @(*) begin
    if(when_Fp16Ops_l288_10) begin
      _zz_add_result_5_1 = 10'h0;
    end else begin
      _zz_add_result_5_1 = _zz_when_Fp16Ops_l288_21[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_10 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_10));
  assign when_Fp16Ops_l296_10 = ($signed(_zz_when_Fp16Ops_l294_10) <= $signed(8'h0));
  assign when_Fp16Ops_l162_10 = (when_Fp16Ops_l168_10 && when_Fp16Ops_l170_10);
  assign when_Fp16Ops_l172_10 = (when_Fp16Ops_l174_10 && when_Fp16Ops_l176_10);
  assign add_result_5 = _zz_add_result_5;
  assign _zz_when_Fp16Ops_l176_5 = {(! b_lanes_5[15]),b_lanes_5[14 : 0]};
  assign _zz_when_Fp16Ops_l163_22 = a_lanes_5[15];
  assign _zz_when_Fp16Ops_l163_23 = _zz_when_Fp16Ops_l176_5[15];
  assign _zz_when_Fp16Ops_l203_44 = a_lanes_5[14 : 10];
  assign _zz_when_Fp16Ops_l203_45 = _zz_when_Fp16Ops_l176_5[14 : 10];
  assign when_Fp16Ops_l174_11 = (a_lanes_5[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_11 = (_zz_when_Fp16Ops_l176_5[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_11 = ((a_lanes_5[14 : 10] == 5'h1f) && (a_lanes_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_11 = ((_zz_when_Fp16Ops_l176_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l176_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_11 = (((a_lanes_5[14 : 10] == 5'h1f) && (a_lanes_5[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l176_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l176_5[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_11) begin
      _zz_sub_result_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_11) begin
        if(when_Fp16Ops_l163_11) begin
          _zz_sub_result_5 = 16'h7e00;
        end else begin
          _zz_sub_result_5 = a_lanes_5;
        end
      end else begin
        if(when_Fp16Ops_l168_11) begin
          _zz_sub_result_5 = a_lanes_5;
        end else begin
          if(when_Fp16Ops_l170_11) begin
            _zz_sub_result_5 = _zz_when_Fp16Ops_l176_5;
          end else begin
            if(when_Fp16Ops_l172_11) begin
              _zz_sub_result_5 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_11) begin
                _zz_sub_result_5 = _zz_when_Fp16Ops_l176_5;
              end else begin
                if(when_Fp16Ops_l176_11) begin
                  _zz_sub_result_5 = a_lanes_5;
                end else begin
                  if(when_Fp16Ops_l222_11) begin
                    _zz_sub_result_5 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_11) begin
                      _zz_sub_result_5 = {{_zz_when_Fp16Ops_l214_47,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_11) begin
                        _zz_sub_result_5 = {_zz_when_Fp16Ops_l214_47,15'h0};
                      end else begin
                        _zz_sub_result_5 = {{_zz_when_Fp16Ops_l214_47,_zz__zz_sub_result_5},_zz_sub_result_5_1};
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

  assign when_Fp16Ops_l163_11 = (_zz_when_Fp16Ops_l163_22 != _zz_when_Fp16Ops_l163_23);
  assign _zz_when_Fp16Ops_l214_44 = {1'b1,a_lanes_5[9 : 0]};
  assign _zz_when_Fp16Ops_l214_45 = {1'b1,_zz_when_Fp16Ops_l176_5[9 : 0]};
  assign _zz_when_Fp16Ops_l214_46 = ((_zz_when_Fp16Ops_l203_44 < _zz_when_Fp16Ops_l203_45) || ((_zz_when_Fp16Ops_l203_45 == _zz_when_Fp16Ops_l203_44) && (_zz_when_Fp16Ops_l214_44 < _zz_when_Fp16Ops_l214_45)));
  assign _zz_when_Fp16Ops_l214_47 = (_zz_when_Fp16Ops_l214_46 ? _zz_when_Fp16Ops_l163_23 : _zz_when_Fp16Ops_l163_22);
  assign _zz_when_Fp16Ops_l203_46 = (_zz_when_Fp16Ops_l214_46 ? _zz_when_Fp16Ops_l203_45 : _zz_when_Fp16Ops_l203_44);
  assign _zz_when_Fp16Ops_l203_47 = (_zz_when_Fp16Ops_l203_46 - (_zz_when_Fp16Ops_l214_46 ? _zz_when_Fp16Ops_l203_44 : _zz_when_Fp16Ops_l203_45));
  assign _zz_when_Fp16Ops_l222_33 = {(_zz_when_Fp16Ops_l214_46 ? _zz_when_Fp16Ops_l214_45 : _zz_when_Fp16Ops_l214_44),2'b00};
  assign when_Fp16Ops_l203_11 = (5'h0d <= _zz_when_Fp16Ops_l203_47);
  always @(*) begin
    if(when_Fp16Ops_l203_11) begin
      _zz_when_Fp16Ops_l222_34 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_34 = ({(_zz_when_Fp16Ops_l214_46 ? _zz_when_Fp16Ops_l214_44 : _zz_when_Fp16Ops_l214_45),2'b00} >>> _zz_when_Fp16Ops_l203_47);
    end
  end

  assign when_Fp16Ops_l214_11 = (_zz_when_Fp16Ops_l214_47 != (_zz_when_Fp16Ops_l214_46 ? _zz_when_Fp16Ops_l163_22 : _zz_when_Fp16Ops_l163_23));
  always @(*) begin
    if(when_Fp16Ops_l214_11) begin
      _zz_when_Fp16Ops_l222_35 = (_zz__zz_when_Fp16Ops_l222_35 - _zz__zz_when_Fp16Ops_l222_35_1);
    end else begin
      _zz_when_Fp16Ops_l222_35 = (_zz__zz_when_Fp16Ops_l222_35_2 + _zz__zz_when_Fp16Ops_l222_35_3);
    end
  end

  assign when_Fp16Ops_l222_11 = (_zz_when_Fp16Ops_l222_35 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l262_11 = 4'b0000;
    if(when_Fp16Ops_l234_11) begin
      switch_Fp16Ops_l262_11 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l235_11) begin
        switch_Fp16Ops_l262_11 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l236_11) begin
          switch_Fp16Ops_l262_11 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l237_11) begin
            switch_Fp16Ops_l262_11 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l238_11) begin
              switch_Fp16Ops_l262_11 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l239_11) begin
                switch_Fp16Ops_l262_11 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l240_11) begin
                  switch_Fp16Ops_l262_11 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l241_11) begin
                    switch_Fp16Ops_l262_11 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l242_11) begin
                      switch_Fp16Ops_l262_11 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l243_11) begin
                        switch_Fp16Ops_l262_11 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l244_11) begin
                          switch_Fp16Ops_l262_11 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l245_11) begin
                            switch_Fp16Ops_l262_11 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l246_11) begin
                              switch_Fp16Ops_l262_11 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l262_11 = 4'b0000;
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

  assign when_Fp16Ops_l234_11 = _zz_when_Fp16Ops_l222_35[13];
  assign when_Fp16Ops_l235_11 = _zz_when_Fp16Ops_l222_35[12];
  assign when_Fp16Ops_l236_11 = _zz_when_Fp16Ops_l222_35[11];
  assign when_Fp16Ops_l237_11 = _zz_when_Fp16Ops_l222_35[10];
  assign when_Fp16Ops_l238_11 = _zz_when_Fp16Ops_l222_35[9];
  assign when_Fp16Ops_l239_11 = _zz_when_Fp16Ops_l222_35[8];
  assign when_Fp16Ops_l240_11 = _zz_when_Fp16Ops_l222_35[7];
  assign when_Fp16Ops_l241_11 = _zz_when_Fp16Ops_l222_35[6];
  assign when_Fp16Ops_l242_11 = _zz_when_Fp16Ops_l222_35[5];
  assign when_Fp16Ops_l243_11 = _zz_when_Fp16Ops_l222_35[4];
  assign when_Fp16Ops_l244_11 = _zz_when_Fp16Ops_l222_35[3];
  assign when_Fp16Ops_l245_11 = _zz_when_Fp16Ops_l222_35[2];
  assign when_Fp16Ops_l246_11 = _zz_when_Fp16Ops_l222_35[1];
  always @(*) begin
    case(switch_Fp16Ops_l262_11)
      4'b1101 : begin
        _zz_when_Fp16Ops_l288_22 = (_zz_when_Fp16Ops_l222_35 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l288_22 = _zz_when_Fp16Ops_l222_35;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l288_22 = (_zz_when_Fp16Ops_l222_35 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l288_22 = (_zz_when_Fp16Ops_l222_35 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l288_22 = (_zz_when_Fp16Ops_l222_35 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l288_22 = (_zz_when_Fp16Ops_l222_35 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l288_22 = (_zz_when_Fp16Ops_l222_35 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l288_22 = (_zz_when_Fp16Ops_l222_35 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l288_22 = (_zz_when_Fp16Ops_l222_35 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l288_22 = (_zz_when_Fp16Ops_l222_35 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l288_22 = (_zz_when_Fp16Ops_l222_35 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l288_22 = (_zz_when_Fp16Ops_l222_35 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l288_22 = (_zz_when_Fp16Ops_l222_35 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l288_22 = (_zz_when_Fp16Ops_l222_35 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l288_23 = (_zz__zz_when_Fp16Ops_l288_23 + _zz__zz_when_Fp16Ops_l288_23_2);
  assign when_Fp16Ops_l288_11 = _zz_when_Fp16Ops_l288_23[10];
  assign _zz_when_Fp16Ops_l294_11 = ($signed(_zz__zz_when_Fp16Ops_l294_11) + $signed(_zz__zz_when_Fp16Ops_l294_11_6));
  always @(*) begin
    if(when_Fp16Ops_l288_11) begin
      _zz_sub_result_5_1 = 10'h0;
    end else begin
      _zz_sub_result_5_1 = _zz_when_Fp16Ops_l288_23[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_11 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_11));
  assign when_Fp16Ops_l296_11 = ($signed(_zz_when_Fp16Ops_l294_11) <= $signed(8'h0));
  assign when_Fp16Ops_l162_11 = (when_Fp16Ops_l168_11 && when_Fp16Ops_l170_11);
  assign when_Fp16Ops_l172_11 = (when_Fp16Ops_l174_11 && when_Fp16Ops_l176_11);
  assign sub_result_5 = _zz_sub_result_5;
  assign _zz_mul_result_5_1 = (a_lanes_5[15] ^ b_lanes_5[15]);
  assign _zz_when_Fp16Ops_l70_52 = (a_lanes_5[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_53 = (b_lanes_5[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_54 = ((a_lanes_5[14 : 10] == 5'h1f) && (a_lanes_5[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_55 = ((b_lanes_5[14 : 10] == 5'h1f) && (b_lanes_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_13 = (((a_lanes_5[14 : 10] == 5'h1f) && (a_lanes_5[9 : 0] != 10'h0)) || ((b_lanes_5[14 : 10] == 5'h1f) && (b_lanes_5[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_13) begin
      _zz_mul_result_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_13) begin
        _zz_mul_result_5 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_13) begin
          _zz_mul_result_5 = {{_zz_mul_result_5_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_13) begin
            _zz_mul_result_5 = {_zz_mul_result_5_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_13) begin
              _zz_mul_result_5 = {{_zz_mul_result_5_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_13) begin
                _zz_mul_result_5 = {_zz_mul_result_5_1,15'h0};
              end else begin
                _zz_mul_result_5 = {{_zz_mul_result_5_1,_zz__zz_mul_result_5},_zz_mul_result_5_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100_13 = ({1'b1,a_lanes_5[9 : 0]} * {1'b1,b_lanes_5[9 : 0]});
  assign when_Fp16Ops_l100_13 = _zz_when_Fp16Ops_l100_13[21];
  always @(*) begin
    if(when_Fp16Ops_l100_13) begin
      _zz_when_Fp16Ops_l113_39 = _zz_when_Fp16Ops_l100_13[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l113_39 = _zz_when_Fp16Ops_l100_13[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l100_13) begin
      _zz_when_Fp16Ops_l113_40 = _zz_when_Fp16Ops_l100_13[10];
    end else begin
      _zz_when_Fp16Ops_l113_40 = _zz_when_Fp16Ops_l100_13[9];
    end
  end

  assign _zz_when_Fp16Ops_l113_41 = (_zz__zz_when_Fp16Ops_l113_41 + _zz__zz_when_Fp16Ops_l113_41_1);
  assign when_Fp16Ops_l113_13 = _zz_when_Fp16Ops_l113_41[10];
  assign _zz_when_Fp16Ops_l120_13 = ($signed(_zz__zz_when_Fp16Ops_l120_13_1) + $signed(_zz__zz_when_Fp16Ops_l120_13_13));
  always @(*) begin
    if(when_Fp16Ops_l113_13) begin
      _zz_mul_result_5_2 = 10'h0;
    end else begin
      _zz_mul_result_5_2 = _zz_when_Fp16Ops_l113_41[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_13 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_13));
  assign when_Fp16Ops_l122_13 = ($signed(_zz_when_Fp16Ops_l120_13) <= $signed(8'h0));
  assign when_Fp16Ops_l70_13 = ((_zz_when_Fp16Ops_l70_54 && _zz_when_Fp16Ops_l70_53) || (_zz_when_Fp16Ops_l70_52 && _zz_when_Fp16Ops_l70_55));
  assign when_Fp16Ops_l72_13 = (_zz_when_Fp16Ops_l70_54 || _zz_when_Fp16Ops_l70_55);
  assign when_Fp16Ops_l74_13 = (_zz_when_Fp16Ops_l70_52 || _zz_when_Fp16Ops_l70_53);
  assign mul_result_5 = _zz_mul_result_5;
  assign _zz_when_Fp16Ops_l163_24 = a_lanes_6[15];
  assign _zz_when_Fp16Ops_l163_25 = b_lanes_6[15];
  assign _zz_when_Fp16Ops_l203_48 = a_lanes_6[14 : 10];
  assign _zz_when_Fp16Ops_l203_49 = b_lanes_6[14 : 10];
  assign when_Fp16Ops_l174_12 = (a_lanes_6[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_12 = (b_lanes_6[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_12 = ((a_lanes_6[14 : 10] == 5'h1f) && (a_lanes_6[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_12 = ((b_lanes_6[14 : 10] == 5'h1f) && (b_lanes_6[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_12 = (((a_lanes_6[14 : 10] == 5'h1f) && (a_lanes_6[9 : 0] != 10'h0)) || ((b_lanes_6[14 : 10] == 5'h1f) && (b_lanes_6[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_12) begin
      _zz_add_result_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_12) begin
        if(when_Fp16Ops_l163_12) begin
          _zz_add_result_6 = 16'h7e00;
        end else begin
          _zz_add_result_6 = a_lanes_6;
        end
      end else begin
        if(when_Fp16Ops_l168_12) begin
          _zz_add_result_6 = a_lanes_6;
        end else begin
          if(when_Fp16Ops_l170_12) begin
            _zz_add_result_6 = b_lanes_6;
          end else begin
            if(when_Fp16Ops_l172_12) begin
              _zz_add_result_6 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_12) begin
                _zz_add_result_6 = b_lanes_6;
              end else begin
                if(when_Fp16Ops_l176_12) begin
                  _zz_add_result_6 = a_lanes_6;
                end else begin
                  if(when_Fp16Ops_l222_12) begin
                    _zz_add_result_6 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_12) begin
                      _zz_add_result_6 = {{_zz_when_Fp16Ops_l214_51,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_12) begin
                        _zz_add_result_6 = {_zz_when_Fp16Ops_l214_51,15'h0};
                      end else begin
                        _zz_add_result_6 = {{_zz_when_Fp16Ops_l214_51,_zz__zz_add_result_6},_zz_add_result_6_1};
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

  assign when_Fp16Ops_l163_12 = (_zz_when_Fp16Ops_l163_24 != _zz_when_Fp16Ops_l163_25);
  assign _zz_when_Fp16Ops_l214_48 = {1'b1,a_lanes_6[9 : 0]};
  assign _zz_when_Fp16Ops_l214_49 = {1'b1,b_lanes_6[9 : 0]};
  assign _zz_when_Fp16Ops_l214_50 = ((_zz_when_Fp16Ops_l203_48 < _zz_when_Fp16Ops_l203_49) || ((_zz_when_Fp16Ops_l203_49 == _zz_when_Fp16Ops_l203_48) && (_zz_when_Fp16Ops_l214_48 < _zz_when_Fp16Ops_l214_49)));
  assign _zz_when_Fp16Ops_l214_51 = (_zz_when_Fp16Ops_l214_50 ? _zz_when_Fp16Ops_l163_25 : _zz_when_Fp16Ops_l163_24);
  assign _zz_when_Fp16Ops_l203_50 = (_zz_when_Fp16Ops_l214_50 ? _zz_when_Fp16Ops_l203_49 : _zz_when_Fp16Ops_l203_48);
  assign _zz_when_Fp16Ops_l203_51 = (_zz_when_Fp16Ops_l203_50 - (_zz_when_Fp16Ops_l214_50 ? _zz_when_Fp16Ops_l203_48 : _zz_when_Fp16Ops_l203_49));
  assign _zz_when_Fp16Ops_l222_36 = {(_zz_when_Fp16Ops_l214_50 ? _zz_when_Fp16Ops_l214_49 : _zz_when_Fp16Ops_l214_48),2'b00};
  assign when_Fp16Ops_l203_12 = (5'h0d <= _zz_when_Fp16Ops_l203_51);
  always @(*) begin
    if(when_Fp16Ops_l203_12) begin
      _zz_when_Fp16Ops_l222_37 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_37 = ({(_zz_when_Fp16Ops_l214_50 ? _zz_when_Fp16Ops_l214_48 : _zz_when_Fp16Ops_l214_49),2'b00} >>> _zz_when_Fp16Ops_l203_51);
    end
  end

  assign when_Fp16Ops_l214_12 = (_zz_when_Fp16Ops_l214_51 != (_zz_when_Fp16Ops_l214_50 ? _zz_when_Fp16Ops_l163_24 : _zz_when_Fp16Ops_l163_25));
  always @(*) begin
    if(when_Fp16Ops_l214_12) begin
      _zz_when_Fp16Ops_l222_38 = (_zz__zz_when_Fp16Ops_l222_38 - _zz__zz_when_Fp16Ops_l222_38_1);
    end else begin
      _zz_when_Fp16Ops_l222_38 = (_zz__zz_when_Fp16Ops_l222_38_2 + _zz__zz_when_Fp16Ops_l222_38_3);
    end
  end

  assign when_Fp16Ops_l222_12 = (_zz_when_Fp16Ops_l222_38 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l262_12 = 4'b0000;
    if(when_Fp16Ops_l234_12) begin
      switch_Fp16Ops_l262_12 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l235_12) begin
        switch_Fp16Ops_l262_12 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l236_12) begin
          switch_Fp16Ops_l262_12 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l237_12) begin
            switch_Fp16Ops_l262_12 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l238_12) begin
              switch_Fp16Ops_l262_12 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l239_12) begin
                switch_Fp16Ops_l262_12 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l240_12) begin
                  switch_Fp16Ops_l262_12 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l241_12) begin
                    switch_Fp16Ops_l262_12 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l242_12) begin
                      switch_Fp16Ops_l262_12 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l243_12) begin
                        switch_Fp16Ops_l262_12 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l244_12) begin
                          switch_Fp16Ops_l262_12 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l245_12) begin
                            switch_Fp16Ops_l262_12 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l246_12) begin
                              switch_Fp16Ops_l262_12 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l262_12 = 4'b0000;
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

  assign when_Fp16Ops_l234_12 = _zz_when_Fp16Ops_l222_38[13];
  assign when_Fp16Ops_l235_12 = _zz_when_Fp16Ops_l222_38[12];
  assign when_Fp16Ops_l236_12 = _zz_when_Fp16Ops_l222_38[11];
  assign when_Fp16Ops_l237_12 = _zz_when_Fp16Ops_l222_38[10];
  assign when_Fp16Ops_l238_12 = _zz_when_Fp16Ops_l222_38[9];
  assign when_Fp16Ops_l239_12 = _zz_when_Fp16Ops_l222_38[8];
  assign when_Fp16Ops_l240_12 = _zz_when_Fp16Ops_l222_38[7];
  assign when_Fp16Ops_l241_12 = _zz_when_Fp16Ops_l222_38[6];
  assign when_Fp16Ops_l242_12 = _zz_when_Fp16Ops_l222_38[5];
  assign when_Fp16Ops_l243_12 = _zz_when_Fp16Ops_l222_38[4];
  assign when_Fp16Ops_l244_12 = _zz_when_Fp16Ops_l222_38[3];
  assign when_Fp16Ops_l245_12 = _zz_when_Fp16Ops_l222_38[2];
  assign when_Fp16Ops_l246_12 = _zz_when_Fp16Ops_l222_38[1];
  always @(*) begin
    case(switch_Fp16Ops_l262_12)
      4'b1101 : begin
        _zz_when_Fp16Ops_l288_24 = (_zz_when_Fp16Ops_l222_38 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l288_24 = _zz_when_Fp16Ops_l222_38;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l288_24 = (_zz_when_Fp16Ops_l222_38 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l288_24 = (_zz_when_Fp16Ops_l222_38 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l288_24 = (_zz_when_Fp16Ops_l222_38 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l288_24 = (_zz_when_Fp16Ops_l222_38 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l288_24 = (_zz_when_Fp16Ops_l222_38 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l288_24 = (_zz_when_Fp16Ops_l222_38 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l288_24 = (_zz_when_Fp16Ops_l222_38 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l288_24 = (_zz_when_Fp16Ops_l222_38 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l288_24 = (_zz_when_Fp16Ops_l222_38 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l288_24 = (_zz_when_Fp16Ops_l222_38 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l288_24 = (_zz_when_Fp16Ops_l222_38 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l288_24 = (_zz_when_Fp16Ops_l222_38 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l288_25 = (_zz__zz_when_Fp16Ops_l288_25 + _zz__zz_when_Fp16Ops_l288_25_2);
  assign when_Fp16Ops_l288_12 = _zz_when_Fp16Ops_l288_25[10];
  assign _zz_when_Fp16Ops_l294_12 = ($signed(_zz__zz_when_Fp16Ops_l294_12) + $signed(_zz__zz_when_Fp16Ops_l294_12_6));
  always @(*) begin
    if(when_Fp16Ops_l288_12) begin
      _zz_add_result_6_1 = 10'h0;
    end else begin
      _zz_add_result_6_1 = _zz_when_Fp16Ops_l288_25[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_12 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_12));
  assign when_Fp16Ops_l296_12 = ($signed(_zz_when_Fp16Ops_l294_12) <= $signed(8'h0));
  assign when_Fp16Ops_l162_12 = (when_Fp16Ops_l168_12 && when_Fp16Ops_l170_12);
  assign when_Fp16Ops_l172_12 = (when_Fp16Ops_l174_12 && when_Fp16Ops_l176_12);
  assign add_result_6 = _zz_add_result_6;
  assign _zz_when_Fp16Ops_l176_6 = {(! b_lanes_6[15]),b_lanes_6[14 : 0]};
  assign _zz_when_Fp16Ops_l163_26 = a_lanes_6[15];
  assign _zz_when_Fp16Ops_l163_27 = _zz_when_Fp16Ops_l176_6[15];
  assign _zz_when_Fp16Ops_l203_52 = a_lanes_6[14 : 10];
  assign _zz_when_Fp16Ops_l203_53 = _zz_when_Fp16Ops_l176_6[14 : 10];
  assign when_Fp16Ops_l174_13 = (a_lanes_6[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_13 = (_zz_when_Fp16Ops_l176_6[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_13 = ((a_lanes_6[14 : 10] == 5'h1f) && (a_lanes_6[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_13 = ((_zz_when_Fp16Ops_l176_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l176_6[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_13 = (((a_lanes_6[14 : 10] == 5'h1f) && (a_lanes_6[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l176_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l176_6[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_13) begin
      _zz_sub_result_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_13) begin
        if(when_Fp16Ops_l163_13) begin
          _zz_sub_result_6 = 16'h7e00;
        end else begin
          _zz_sub_result_6 = a_lanes_6;
        end
      end else begin
        if(when_Fp16Ops_l168_13) begin
          _zz_sub_result_6 = a_lanes_6;
        end else begin
          if(when_Fp16Ops_l170_13) begin
            _zz_sub_result_6 = _zz_when_Fp16Ops_l176_6;
          end else begin
            if(when_Fp16Ops_l172_13) begin
              _zz_sub_result_6 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_13) begin
                _zz_sub_result_6 = _zz_when_Fp16Ops_l176_6;
              end else begin
                if(when_Fp16Ops_l176_13) begin
                  _zz_sub_result_6 = a_lanes_6;
                end else begin
                  if(when_Fp16Ops_l222_13) begin
                    _zz_sub_result_6 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_13) begin
                      _zz_sub_result_6 = {{_zz_when_Fp16Ops_l214_55,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_13) begin
                        _zz_sub_result_6 = {_zz_when_Fp16Ops_l214_55,15'h0};
                      end else begin
                        _zz_sub_result_6 = {{_zz_when_Fp16Ops_l214_55,_zz__zz_sub_result_6},_zz_sub_result_6_1};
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

  assign when_Fp16Ops_l163_13 = (_zz_when_Fp16Ops_l163_26 != _zz_when_Fp16Ops_l163_27);
  assign _zz_when_Fp16Ops_l214_52 = {1'b1,a_lanes_6[9 : 0]};
  assign _zz_when_Fp16Ops_l214_53 = {1'b1,_zz_when_Fp16Ops_l176_6[9 : 0]};
  assign _zz_when_Fp16Ops_l214_54 = ((_zz_when_Fp16Ops_l203_52 < _zz_when_Fp16Ops_l203_53) || ((_zz_when_Fp16Ops_l203_53 == _zz_when_Fp16Ops_l203_52) && (_zz_when_Fp16Ops_l214_52 < _zz_when_Fp16Ops_l214_53)));
  assign _zz_when_Fp16Ops_l214_55 = (_zz_when_Fp16Ops_l214_54 ? _zz_when_Fp16Ops_l163_27 : _zz_when_Fp16Ops_l163_26);
  assign _zz_when_Fp16Ops_l203_54 = (_zz_when_Fp16Ops_l214_54 ? _zz_when_Fp16Ops_l203_53 : _zz_when_Fp16Ops_l203_52);
  assign _zz_when_Fp16Ops_l203_55 = (_zz_when_Fp16Ops_l203_54 - (_zz_when_Fp16Ops_l214_54 ? _zz_when_Fp16Ops_l203_52 : _zz_when_Fp16Ops_l203_53));
  assign _zz_when_Fp16Ops_l222_39 = {(_zz_when_Fp16Ops_l214_54 ? _zz_when_Fp16Ops_l214_53 : _zz_when_Fp16Ops_l214_52),2'b00};
  assign when_Fp16Ops_l203_13 = (5'h0d <= _zz_when_Fp16Ops_l203_55);
  always @(*) begin
    if(when_Fp16Ops_l203_13) begin
      _zz_when_Fp16Ops_l222_40 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_40 = ({(_zz_when_Fp16Ops_l214_54 ? _zz_when_Fp16Ops_l214_52 : _zz_when_Fp16Ops_l214_53),2'b00} >>> _zz_when_Fp16Ops_l203_55);
    end
  end

  assign when_Fp16Ops_l214_13 = (_zz_when_Fp16Ops_l214_55 != (_zz_when_Fp16Ops_l214_54 ? _zz_when_Fp16Ops_l163_26 : _zz_when_Fp16Ops_l163_27));
  always @(*) begin
    if(when_Fp16Ops_l214_13) begin
      _zz_when_Fp16Ops_l222_41 = (_zz__zz_when_Fp16Ops_l222_41 - _zz__zz_when_Fp16Ops_l222_41_1);
    end else begin
      _zz_when_Fp16Ops_l222_41 = (_zz__zz_when_Fp16Ops_l222_41_2 + _zz__zz_when_Fp16Ops_l222_41_3);
    end
  end

  assign when_Fp16Ops_l222_13 = (_zz_when_Fp16Ops_l222_41 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l262_13 = 4'b0000;
    if(when_Fp16Ops_l234_13) begin
      switch_Fp16Ops_l262_13 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l235_13) begin
        switch_Fp16Ops_l262_13 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l236_13) begin
          switch_Fp16Ops_l262_13 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l237_13) begin
            switch_Fp16Ops_l262_13 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l238_13) begin
              switch_Fp16Ops_l262_13 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l239_13) begin
                switch_Fp16Ops_l262_13 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l240_13) begin
                  switch_Fp16Ops_l262_13 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l241_13) begin
                    switch_Fp16Ops_l262_13 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l242_13) begin
                      switch_Fp16Ops_l262_13 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l243_13) begin
                        switch_Fp16Ops_l262_13 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l244_13) begin
                          switch_Fp16Ops_l262_13 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l245_13) begin
                            switch_Fp16Ops_l262_13 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l246_13) begin
                              switch_Fp16Ops_l262_13 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l262_13 = 4'b0000;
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

  assign when_Fp16Ops_l234_13 = _zz_when_Fp16Ops_l222_41[13];
  assign when_Fp16Ops_l235_13 = _zz_when_Fp16Ops_l222_41[12];
  assign when_Fp16Ops_l236_13 = _zz_when_Fp16Ops_l222_41[11];
  assign when_Fp16Ops_l237_13 = _zz_when_Fp16Ops_l222_41[10];
  assign when_Fp16Ops_l238_13 = _zz_when_Fp16Ops_l222_41[9];
  assign when_Fp16Ops_l239_13 = _zz_when_Fp16Ops_l222_41[8];
  assign when_Fp16Ops_l240_13 = _zz_when_Fp16Ops_l222_41[7];
  assign when_Fp16Ops_l241_13 = _zz_when_Fp16Ops_l222_41[6];
  assign when_Fp16Ops_l242_13 = _zz_when_Fp16Ops_l222_41[5];
  assign when_Fp16Ops_l243_13 = _zz_when_Fp16Ops_l222_41[4];
  assign when_Fp16Ops_l244_13 = _zz_when_Fp16Ops_l222_41[3];
  assign when_Fp16Ops_l245_13 = _zz_when_Fp16Ops_l222_41[2];
  assign when_Fp16Ops_l246_13 = _zz_when_Fp16Ops_l222_41[1];
  always @(*) begin
    case(switch_Fp16Ops_l262_13)
      4'b1101 : begin
        _zz_when_Fp16Ops_l288_26 = (_zz_when_Fp16Ops_l222_41 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l288_26 = _zz_when_Fp16Ops_l222_41;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l288_26 = (_zz_when_Fp16Ops_l222_41 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l288_26 = (_zz_when_Fp16Ops_l222_41 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l288_26 = (_zz_when_Fp16Ops_l222_41 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l288_26 = (_zz_when_Fp16Ops_l222_41 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l288_26 = (_zz_when_Fp16Ops_l222_41 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l288_26 = (_zz_when_Fp16Ops_l222_41 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l288_26 = (_zz_when_Fp16Ops_l222_41 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l288_26 = (_zz_when_Fp16Ops_l222_41 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l288_26 = (_zz_when_Fp16Ops_l222_41 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l288_26 = (_zz_when_Fp16Ops_l222_41 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l288_26 = (_zz_when_Fp16Ops_l222_41 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l288_26 = (_zz_when_Fp16Ops_l222_41 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l288_27 = (_zz__zz_when_Fp16Ops_l288_27 + _zz__zz_when_Fp16Ops_l288_27_2);
  assign when_Fp16Ops_l288_13 = _zz_when_Fp16Ops_l288_27[10];
  assign _zz_when_Fp16Ops_l294_13 = ($signed(_zz__zz_when_Fp16Ops_l294_13) + $signed(_zz__zz_when_Fp16Ops_l294_13_6));
  always @(*) begin
    if(when_Fp16Ops_l288_13) begin
      _zz_sub_result_6_1 = 10'h0;
    end else begin
      _zz_sub_result_6_1 = _zz_when_Fp16Ops_l288_27[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_13 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_13));
  assign when_Fp16Ops_l296_13 = ($signed(_zz_when_Fp16Ops_l294_13) <= $signed(8'h0));
  assign when_Fp16Ops_l162_13 = (when_Fp16Ops_l168_13 && when_Fp16Ops_l170_13);
  assign when_Fp16Ops_l172_13 = (when_Fp16Ops_l174_13 && when_Fp16Ops_l176_13);
  assign sub_result_6 = _zz_sub_result_6;
  assign _zz_mul_result_6_1 = (a_lanes_6[15] ^ b_lanes_6[15]);
  assign _zz_when_Fp16Ops_l70_56 = (a_lanes_6[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_57 = (b_lanes_6[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_58 = ((a_lanes_6[14 : 10] == 5'h1f) && (a_lanes_6[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_59 = ((b_lanes_6[14 : 10] == 5'h1f) && (b_lanes_6[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_14 = (((a_lanes_6[14 : 10] == 5'h1f) && (a_lanes_6[9 : 0] != 10'h0)) || ((b_lanes_6[14 : 10] == 5'h1f) && (b_lanes_6[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_14) begin
      _zz_mul_result_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_14) begin
        _zz_mul_result_6 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_14) begin
          _zz_mul_result_6 = {{_zz_mul_result_6_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_14) begin
            _zz_mul_result_6 = {_zz_mul_result_6_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_14) begin
              _zz_mul_result_6 = {{_zz_mul_result_6_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_14) begin
                _zz_mul_result_6 = {_zz_mul_result_6_1,15'h0};
              end else begin
                _zz_mul_result_6 = {{_zz_mul_result_6_1,_zz__zz_mul_result_6},_zz_mul_result_6_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100_14 = ({1'b1,a_lanes_6[9 : 0]} * {1'b1,b_lanes_6[9 : 0]});
  assign when_Fp16Ops_l100_14 = _zz_when_Fp16Ops_l100_14[21];
  always @(*) begin
    if(when_Fp16Ops_l100_14) begin
      _zz_when_Fp16Ops_l113_42 = _zz_when_Fp16Ops_l100_14[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l113_42 = _zz_when_Fp16Ops_l100_14[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l100_14) begin
      _zz_when_Fp16Ops_l113_43 = _zz_when_Fp16Ops_l100_14[10];
    end else begin
      _zz_when_Fp16Ops_l113_43 = _zz_when_Fp16Ops_l100_14[9];
    end
  end

  assign _zz_when_Fp16Ops_l113_44 = (_zz__zz_when_Fp16Ops_l113_44 + _zz__zz_when_Fp16Ops_l113_44_1);
  assign when_Fp16Ops_l113_14 = _zz_when_Fp16Ops_l113_44[10];
  assign _zz_when_Fp16Ops_l120_14 = ($signed(_zz__zz_when_Fp16Ops_l120_14_1) + $signed(_zz__zz_when_Fp16Ops_l120_14_13));
  always @(*) begin
    if(when_Fp16Ops_l113_14) begin
      _zz_mul_result_6_2 = 10'h0;
    end else begin
      _zz_mul_result_6_2 = _zz_when_Fp16Ops_l113_44[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_14 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_14));
  assign when_Fp16Ops_l122_14 = ($signed(_zz_when_Fp16Ops_l120_14) <= $signed(8'h0));
  assign when_Fp16Ops_l70_14 = ((_zz_when_Fp16Ops_l70_58 && _zz_when_Fp16Ops_l70_57) || (_zz_when_Fp16Ops_l70_56 && _zz_when_Fp16Ops_l70_59));
  assign when_Fp16Ops_l72_14 = (_zz_when_Fp16Ops_l70_58 || _zz_when_Fp16Ops_l70_59);
  assign when_Fp16Ops_l74_14 = (_zz_when_Fp16Ops_l70_56 || _zz_when_Fp16Ops_l70_57);
  assign mul_result_6 = _zz_mul_result_6;
  assign _zz_when_Fp16Ops_l163_28 = a_lanes_7[15];
  assign _zz_when_Fp16Ops_l163_29 = b_lanes_7[15];
  assign _zz_when_Fp16Ops_l203_56 = a_lanes_7[14 : 10];
  assign _zz_when_Fp16Ops_l203_57 = b_lanes_7[14 : 10];
  assign when_Fp16Ops_l174_14 = (a_lanes_7[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_14 = (b_lanes_7[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_14 = ((a_lanes_7[14 : 10] == 5'h1f) && (a_lanes_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_14 = ((b_lanes_7[14 : 10] == 5'h1f) && (b_lanes_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_14 = (((a_lanes_7[14 : 10] == 5'h1f) && (a_lanes_7[9 : 0] != 10'h0)) || ((b_lanes_7[14 : 10] == 5'h1f) && (b_lanes_7[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_14) begin
      _zz_add_result_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_14) begin
        if(when_Fp16Ops_l163_14) begin
          _zz_add_result_7 = 16'h7e00;
        end else begin
          _zz_add_result_7 = a_lanes_7;
        end
      end else begin
        if(when_Fp16Ops_l168_14) begin
          _zz_add_result_7 = a_lanes_7;
        end else begin
          if(when_Fp16Ops_l170_14) begin
            _zz_add_result_7 = b_lanes_7;
          end else begin
            if(when_Fp16Ops_l172_14) begin
              _zz_add_result_7 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_14) begin
                _zz_add_result_7 = b_lanes_7;
              end else begin
                if(when_Fp16Ops_l176_14) begin
                  _zz_add_result_7 = a_lanes_7;
                end else begin
                  if(when_Fp16Ops_l222_14) begin
                    _zz_add_result_7 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_14) begin
                      _zz_add_result_7 = {{_zz_when_Fp16Ops_l214_59,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_14) begin
                        _zz_add_result_7 = {_zz_when_Fp16Ops_l214_59,15'h0};
                      end else begin
                        _zz_add_result_7 = {{_zz_when_Fp16Ops_l214_59,_zz__zz_add_result_7},_zz_add_result_7_1};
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

  assign when_Fp16Ops_l163_14 = (_zz_when_Fp16Ops_l163_28 != _zz_when_Fp16Ops_l163_29);
  assign _zz_when_Fp16Ops_l214_56 = {1'b1,a_lanes_7[9 : 0]};
  assign _zz_when_Fp16Ops_l214_57 = {1'b1,b_lanes_7[9 : 0]};
  assign _zz_when_Fp16Ops_l214_58 = ((_zz_when_Fp16Ops_l203_56 < _zz_when_Fp16Ops_l203_57) || ((_zz_when_Fp16Ops_l203_57 == _zz_when_Fp16Ops_l203_56) && (_zz_when_Fp16Ops_l214_56 < _zz_when_Fp16Ops_l214_57)));
  assign _zz_when_Fp16Ops_l214_59 = (_zz_when_Fp16Ops_l214_58 ? _zz_when_Fp16Ops_l163_29 : _zz_when_Fp16Ops_l163_28);
  assign _zz_when_Fp16Ops_l203_58 = (_zz_when_Fp16Ops_l214_58 ? _zz_when_Fp16Ops_l203_57 : _zz_when_Fp16Ops_l203_56);
  assign _zz_when_Fp16Ops_l203_59 = (_zz_when_Fp16Ops_l203_58 - (_zz_when_Fp16Ops_l214_58 ? _zz_when_Fp16Ops_l203_56 : _zz_when_Fp16Ops_l203_57));
  assign _zz_when_Fp16Ops_l222_42 = {(_zz_when_Fp16Ops_l214_58 ? _zz_when_Fp16Ops_l214_57 : _zz_when_Fp16Ops_l214_56),2'b00};
  assign when_Fp16Ops_l203_14 = (5'h0d <= _zz_when_Fp16Ops_l203_59);
  always @(*) begin
    if(when_Fp16Ops_l203_14) begin
      _zz_when_Fp16Ops_l222_43 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_43 = ({(_zz_when_Fp16Ops_l214_58 ? _zz_when_Fp16Ops_l214_56 : _zz_when_Fp16Ops_l214_57),2'b00} >>> _zz_when_Fp16Ops_l203_59);
    end
  end

  assign when_Fp16Ops_l214_14 = (_zz_when_Fp16Ops_l214_59 != (_zz_when_Fp16Ops_l214_58 ? _zz_when_Fp16Ops_l163_28 : _zz_when_Fp16Ops_l163_29));
  always @(*) begin
    if(when_Fp16Ops_l214_14) begin
      _zz_when_Fp16Ops_l222_44 = (_zz__zz_when_Fp16Ops_l222_44 - _zz__zz_when_Fp16Ops_l222_44_1);
    end else begin
      _zz_when_Fp16Ops_l222_44 = (_zz__zz_when_Fp16Ops_l222_44_2 + _zz__zz_when_Fp16Ops_l222_44_3);
    end
  end

  assign when_Fp16Ops_l222_14 = (_zz_when_Fp16Ops_l222_44 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l262_14 = 4'b0000;
    if(when_Fp16Ops_l234_14) begin
      switch_Fp16Ops_l262_14 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l235_14) begin
        switch_Fp16Ops_l262_14 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l236_14) begin
          switch_Fp16Ops_l262_14 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l237_14) begin
            switch_Fp16Ops_l262_14 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l238_14) begin
              switch_Fp16Ops_l262_14 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l239_14) begin
                switch_Fp16Ops_l262_14 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l240_14) begin
                  switch_Fp16Ops_l262_14 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l241_14) begin
                    switch_Fp16Ops_l262_14 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l242_14) begin
                      switch_Fp16Ops_l262_14 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l243_14) begin
                        switch_Fp16Ops_l262_14 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l244_14) begin
                          switch_Fp16Ops_l262_14 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l245_14) begin
                            switch_Fp16Ops_l262_14 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l246_14) begin
                              switch_Fp16Ops_l262_14 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l262_14 = 4'b0000;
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

  assign when_Fp16Ops_l234_14 = _zz_when_Fp16Ops_l222_44[13];
  assign when_Fp16Ops_l235_14 = _zz_when_Fp16Ops_l222_44[12];
  assign when_Fp16Ops_l236_14 = _zz_when_Fp16Ops_l222_44[11];
  assign when_Fp16Ops_l237_14 = _zz_when_Fp16Ops_l222_44[10];
  assign when_Fp16Ops_l238_14 = _zz_when_Fp16Ops_l222_44[9];
  assign when_Fp16Ops_l239_14 = _zz_when_Fp16Ops_l222_44[8];
  assign when_Fp16Ops_l240_14 = _zz_when_Fp16Ops_l222_44[7];
  assign when_Fp16Ops_l241_14 = _zz_when_Fp16Ops_l222_44[6];
  assign when_Fp16Ops_l242_14 = _zz_when_Fp16Ops_l222_44[5];
  assign when_Fp16Ops_l243_14 = _zz_when_Fp16Ops_l222_44[4];
  assign when_Fp16Ops_l244_14 = _zz_when_Fp16Ops_l222_44[3];
  assign when_Fp16Ops_l245_14 = _zz_when_Fp16Ops_l222_44[2];
  assign when_Fp16Ops_l246_14 = _zz_when_Fp16Ops_l222_44[1];
  always @(*) begin
    case(switch_Fp16Ops_l262_14)
      4'b1101 : begin
        _zz_when_Fp16Ops_l288_28 = (_zz_when_Fp16Ops_l222_44 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l288_28 = _zz_when_Fp16Ops_l222_44;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l288_28 = (_zz_when_Fp16Ops_l222_44 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l288_28 = (_zz_when_Fp16Ops_l222_44 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l288_28 = (_zz_when_Fp16Ops_l222_44 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l288_28 = (_zz_when_Fp16Ops_l222_44 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l288_28 = (_zz_when_Fp16Ops_l222_44 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l288_28 = (_zz_when_Fp16Ops_l222_44 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l288_28 = (_zz_when_Fp16Ops_l222_44 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l288_28 = (_zz_when_Fp16Ops_l222_44 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l288_28 = (_zz_when_Fp16Ops_l222_44 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l288_28 = (_zz_when_Fp16Ops_l222_44 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l288_28 = (_zz_when_Fp16Ops_l222_44 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l288_28 = (_zz_when_Fp16Ops_l222_44 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l288_29 = (_zz__zz_when_Fp16Ops_l288_29 + _zz__zz_when_Fp16Ops_l288_29_2);
  assign when_Fp16Ops_l288_14 = _zz_when_Fp16Ops_l288_29[10];
  assign _zz_when_Fp16Ops_l294_14 = ($signed(_zz__zz_when_Fp16Ops_l294_14) + $signed(_zz__zz_when_Fp16Ops_l294_14_6));
  always @(*) begin
    if(when_Fp16Ops_l288_14) begin
      _zz_add_result_7_1 = 10'h0;
    end else begin
      _zz_add_result_7_1 = _zz_when_Fp16Ops_l288_29[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_14 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_14));
  assign when_Fp16Ops_l296_14 = ($signed(_zz_when_Fp16Ops_l294_14) <= $signed(8'h0));
  assign when_Fp16Ops_l162_14 = (when_Fp16Ops_l168_14 && when_Fp16Ops_l170_14);
  assign when_Fp16Ops_l172_14 = (when_Fp16Ops_l174_14 && when_Fp16Ops_l176_14);
  assign add_result_7 = _zz_add_result_7;
  assign _zz_when_Fp16Ops_l176_7 = {(! b_lanes_7[15]),b_lanes_7[14 : 0]};
  assign _zz_when_Fp16Ops_l163_30 = a_lanes_7[15];
  assign _zz_when_Fp16Ops_l163_31 = _zz_when_Fp16Ops_l176_7[15];
  assign _zz_when_Fp16Ops_l203_60 = a_lanes_7[14 : 10];
  assign _zz_when_Fp16Ops_l203_61 = _zz_when_Fp16Ops_l176_7[14 : 10];
  assign when_Fp16Ops_l174_15 = (a_lanes_7[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_15 = (_zz_when_Fp16Ops_l176_7[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_15 = ((a_lanes_7[14 : 10] == 5'h1f) && (a_lanes_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_15 = ((_zz_when_Fp16Ops_l176_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l176_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_15 = (((a_lanes_7[14 : 10] == 5'h1f) && (a_lanes_7[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l176_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l176_7[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_15) begin
      _zz_sub_result_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_15) begin
        if(when_Fp16Ops_l163_15) begin
          _zz_sub_result_7 = 16'h7e00;
        end else begin
          _zz_sub_result_7 = a_lanes_7;
        end
      end else begin
        if(when_Fp16Ops_l168_15) begin
          _zz_sub_result_7 = a_lanes_7;
        end else begin
          if(when_Fp16Ops_l170_15) begin
            _zz_sub_result_7 = _zz_when_Fp16Ops_l176_7;
          end else begin
            if(when_Fp16Ops_l172_15) begin
              _zz_sub_result_7 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_15) begin
                _zz_sub_result_7 = _zz_when_Fp16Ops_l176_7;
              end else begin
                if(when_Fp16Ops_l176_15) begin
                  _zz_sub_result_7 = a_lanes_7;
                end else begin
                  if(when_Fp16Ops_l222_15) begin
                    _zz_sub_result_7 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_15) begin
                      _zz_sub_result_7 = {{_zz_when_Fp16Ops_l214_63,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_15) begin
                        _zz_sub_result_7 = {_zz_when_Fp16Ops_l214_63,15'h0};
                      end else begin
                        _zz_sub_result_7 = {{_zz_when_Fp16Ops_l214_63,_zz__zz_sub_result_7},_zz_sub_result_7_1};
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

  assign when_Fp16Ops_l163_15 = (_zz_when_Fp16Ops_l163_30 != _zz_when_Fp16Ops_l163_31);
  assign _zz_when_Fp16Ops_l214_60 = {1'b1,a_lanes_7[9 : 0]};
  assign _zz_when_Fp16Ops_l214_61 = {1'b1,_zz_when_Fp16Ops_l176_7[9 : 0]};
  assign _zz_when_Fp16Ops_l214_62 = ((_zz_when_Fp16Ops_l203_60 < _zz_when_Fp16Ops_l203_61) || ((_zz_when_Fp16Ops_l203_61 == _zz_when_Fp16Ops_l203_60) && (_zz_when_Fp16Ops_l214_60 < _zz_when_Fp16Ops_l214_61)));
  assign _zz_when_Fp16Ops_l214_63 = (_zz_when_Fp16Ops_l214_62 ? _zz_when_Fp16Ops_l163_31 : _zz_when_Fp16Ops_l163_30);
  assign _zz_when_Fp16Ops_l203_62 = (_zz_when_Fp16Ops_l214_62 ? _zz_when_Fp16Ops_l203_61 : _zz_when_Fp16Ops_l203_60);
  assign _zz_when_Fp16Ops_l203_63 = (_zz_when_Fp16Ops_l203_62 - (_zz_when_Fp16Ops_l214_62 ? _zz_when_Fp16Ops_l203_60 : _zz_when_Fp16Ops_l203_61));
  assign _zz_when_Fp16Ops_l222_45 = {(_zz_when_Fp16Ops_l214_62 ? _zz_when_Fp16Ops_l214_61 : _zz_when_Fp16Ops_l214_60),2'b00};
  assign when_Fp16Ops_l203_15 = (5'h0d <= _zz_when_Fp16Ops_l203_63);
  always @(*) begin
    if(when_Fp16Ops_l203_15) begin
      _zz_when_Fp16Ops_l222_46 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_46 = ({(_zz_when_Fp16Ops_l214_62 ? _zz_when_Fp16Ops_l214_60 : _zz_when_Fp16Ops_l214_61),2'b00} >>> _zz_when_Fp16Ops_l203_63);
    end
  end

  assign when_Fp16Ops_l214_15 = (_zz_when_Fp16Ops_l214_63 != (_zz_when_Fp16Ops_l214_62 ? _zz_when_Fp16Ops_l163_30 : _zz_when_Fp16Ops_l163_31));
  always @(*) begin
    if(when_Fp16Ops_l214_15) begin
      _zz_when_Fp16Ops_l222_47 = (_zz__zz_when_Fp16Ops_l222_47 - _zz__zz_when_Fp16Ops_l222_47_1);
    end else begin
      _zz_when_Fp16Ops_l222_47 = (_zz__zz_when_Fp16Ops_l222_47_2 + _zz__zz_when_Fp16Ops_l222_47_3);
    end
  end

  assign when_Fp16Ops_l222_15 = (_zz_when_Fp16Ops_l222_47 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l262_15 = 4'b0000;
    if(when_Fp16Ops_l234_15) begin
      switch_Fp16Ops_l262_15 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l235_15) begin
        switch_Fp16Ops_l262_15 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l236_15) begin
          switch_Fp16Ops_l262_15 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l237_15) begin
            switch_Fp16Ops_l262_15 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l238_15) begin
              switch_Fp16Ops_l262_15 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l239_15) begin
                switch_Fp16Ops_l262_15 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l240_15) begin
                  switch_Fp16Ops_l262_15 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l241_15) begin
                    switch_Fp16Ops_l262_15 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l242_15) begin
                      switch_Fp16Ops_l262_15 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l243_15) begin
                        switch_Fp16Ops_l262_15 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l244_15) begin
                          switch_Fp16Ops_l262_15 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l245_15) begin
                            switch_Fp16Ops_l262_15 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l246_15) begin
                              switch_Fp16Ops_l262_15 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l262_15 = 4'b0000;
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

  assign when_Fp16Ops_l234_15 = _zz_when_Fp16Ops_l222_47[13];
  assign when_Fp16Ops_l235_15 = _zz_when_Fp16Ops_l222_47[12];
  assign when_Fp16Ops_l236_15 = _zz_when_Fp16Ops_l222_47[11];
  assign when_Fp16Ops_l237_15 = _zz_when_Fp16Ops_l222_47[10];
  assign when_Fp16Ops_l238_15 = _zz_when_Fp16Ops_l222_47[9];
  assign when_Fp16Ops_l239_15 = _zz_when_Fp16Ops_l222_47[8];
  assign when_Fp16Ops_l240_15 = _zz_when_Fp16Ops_l222_47[7];
  assign when_Fp16Ops_l241_15 = _zz_when_Fp16Ops_l222_47[6];
  assign when_Fp16Ops_l242_15 = _zz_when_Fp16Ops_l222_47[5];
  assign when_Fp16Ops_l243_15 = _zz_when_Fp16Ops_l222_47[4];
  assign when_Fp16Ops_l244_15 = _zz_when_Fp16Ops_l222_47[3];
  assign when_Fp16Ops_l245_15 = _zz_when_Fp16Ops_l222_47[2];
  assign when_Fp16Ops_l246_15 = _zz_when_Fp16Ops_l222_47[1];
  always @(*) begin
    case(switch_Fp16Ops_l262_15)
      4'b1101 : begin
        _zz_when_Fp16Ops_l288_30 = (_zz_when_Fp16Ops_l222_47 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l288_30 = _zz_when_Fp16Ops_l222_47;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l288_30 = (_zz_when_Fp16Ops_l222_47 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l288_30 = (_zz_when_Fp16Ops_l222_47 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l288_30 = (_zz_when_Fp16Ops_l222_47 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l288_30 = (_zz_when_Fp16Ops_l222_47 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l288_30 = (_zz_when_Fp16Ops_l222_47 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l288_30 = (_zz_when_Fp16Ops_l222_47 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l288_30 = (_zz_when_Fp16Ops_l222_47 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l288_30 = (_zz_when_Fp16Ops_l222_47 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l288_30 = (_zz_when_Fp16Ops_l222_47 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l288_30 = (_zz_when_Fp16Ops_l222_47 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l288_30 = (_zz_when_Fp16Ops_l222_47 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l288_30 = (_zz_when_Fp16Ops_l222_47 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l288_31 = (_zz__zz_when_Fp16Ops_l288_31 + _zz__zz_when_Fp16Ops_l288_31_2);
  assign when_Fp16Ops_l288_15 = _zz_when_Fp16Ops_l288_31[10];
  assign _zz_when_Fp16Ops_l294_15 = ($signed(_zz__zz_when_Fp16Ops_l294_15) + $signed(_zz__zz_when_Fp16Ops_l294_15_6));
  always @(*) begin
    if(when_Fp16Ops_l288_15) begin
      _zz_sub_result_7_1 = 10'h0;
    end else begin
      _zz_sub_result_7_1 = _zz_when_Fp16Ops_l288_31[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_15 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_15));
  assign when_Fp16Ops_l296_15 = ($signed(_zz_when_Fp16Ops_l294_15) <= $signed(8'h0));
  assign when_Fp16Ops_l162_15 = (when_Fp16Ops_l168_15 && when_Fp16Ops_l170_15);
  assign when_Fp16Ops_l172_15 = (when_Fp16Ops_l174_15 && when_Fp16Ops_l176_15);
  assign sub_result_7 = _zz_sub_result_7;
  assign _zz_mul_result_7_1 = (a_lanes_7[15] ^ b_lanes_7[15]);
  assign _zz_when_Fp16Ops_l70_60 = (a_lanes_7[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_61 = (b_lanes_7[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_62 = ((a_lanes_7[14 : 10] == 5'h1f) && (a_lanes_7[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_63 = ((b_lanes_7[14 : 10] == 5'h1f) && (b_lanes_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_15 = (((a_lanes_7[14 : 10] == 5'h1f) && (a_lanes_7[9 : 0] != 10'h0)) || ((b_lanes_7[14 : 10] == 5'h1f) && (b_lanes_7[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_15) begin
      _zz_mul_result_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_15) begin
        _zz_mul_result_7 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_15) begin
          _zz_mul_result_7 = {{_zz_mul_result_7_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_15) begin
            _zz_mul_result_7 = {_zz_mul_result_7_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_15) begin
              _zz_mul_result_7 = {{_zz_mul_result_7_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_15) begin
                _zz_mul_result_7 = {_zz_mul_result_7_1,15'h0};
              end else begin
                _zz_mul_result_7 = {{_zz_mul_result_7_1,_zz__zz_mul_result_7},_zz_mul_result_7_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100_15 = ({1'b1,a_lanes_7[9 : 0]} * {1'b1,b_lanes_7[9 : 0]});
  assign when_Fp16Ops_l100_15 = _zz_when_Fp16Ops_l100_15[21];
  always @(*) begin
    if(when_Fp16Ops_l100_15) begin
      _zz_when_Fp16Ops_l113_45 = _zz_when_Fp16Ops_l100_15[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l113_45 = _zz_when_Fp16Ops_l100_15[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l100_15) begin
      _zz_when_Fp16Ops_l113_46 = _zz_when_Fp16Ops_l100_15[10];
    end else begin
      _zz_when_Fp16Ops_l113_46 = _zz_when_Fp16Ops_l100_15[9];
    end
  end

  assign _zz_when_Fp16Ops_l113_47 = (_zz__zz_when_Fp16Ops_l113_47 + _zz__zz_when_Fp16Ops_l113_47_1);
  assign when_Fp16Ops_l113_15 = _zz_when_Fp16Ops_l113_47[10];
  assign _zz_when_Fp16Ops_l120_15 = ($signed(_zz__zz_when_Fp16Ops_l120_15) + $signed(_zz__zz_when_Fp16Ops_l120_15_12));
  always @(*) begin
    if(when_Fp16Ops_l113_15) begin
      _zz_mul_result_7_2 = 10'h0;
    end else begin
      _zz_mul_result_7_2 = _zz_when_Fp16Ops_l113_47[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_15 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_15));
  assign when_Fp16Ops_l122_15 = ($signed(_zz_when_Fp16Ops_l120_15) <= $signed(8'h0));
  assign when_Fp16Ops_l70_15 = ((_zz_when_Fp16Ops_l70_62 && _zz_when_Fp16Ops_l70_61) || (_zz_when_Fp16Ops_l70_60 && _zz_when_Fp16Ops_l70_63));
  assign when_Fp16Ops_l72_15 = (_zz_when_Fp16Ops_l70_62 || _zz_when_Fp16Ops_l70_63);
  assign when_Fp16Ops_l74_15 = (_zz_when_Fp16Ops_l70_60 || _zz_when_Fp16Ops_l70_61);
  assign mul_result_7 = _zz_mul_result_7;
  assign _zz_max_result_0 = a_lanes_0[15];
  assign _zz_max_result_0_1 = b_lanes_0[15];
  assign _zz_max_result_0_2 = a_lanes_0[14 : 0];
  assign _zz_max_result_0_3 = b_lanes_0[14 : 0];
  assign max_result_0 = ((((((! _zz_max_result_0) && _zz_max_result_0_1) && (! ((_zz_max_result_0_4 == _zz_max_result_0_5) && (_zz_max_result_0_6 == _zz_max_result_0_7)))) || (((! _zz_max_result_0) && (! _zz_max_result_0_1)) && (_zz_max_result_0_3 < _zz_max_result_0_2))) || ((_zz_max_result_0 && _zz_max_result_0_1) && (_zz_max_result_0_2 < _zz_max_result_0_3))) ? a_lanes_0 : b_lanes_0);
  assign _zz_min_result_0 = b_lanes_0[15];
  assign _zz_min_result_0_1 = a_lanes_0[15];
  assign _zz_min_result_0_2 = b_lanes_0[14 : 0];
  assign _zz_min_result_0_3 = a_lanes_0[14 : 0];
  assign min_result_0 = ((((((! _zz_min_result_0) && _zz_min_result_0_1) && (! ((_zz_min_result_0_4 == _zz_min_result_0_5) && (_zz_min_result_0_6 == _zz_min_result_0_7)))) || (((! _zz_min_result_0) && (! _zz_min_result_0_1)) && (_zz_min_result_0_3 < _zz_min_result_0_2))) || ((_zz_min_result_0 && _zz_min_result_0_1) && (_zz_min_result_0_2 < _zz_min_result_0_3))) ? a_lanes_0 : b_lanes_0);
  assign _zz_max_result_1 = a_lanes_1[15];
  assign _zz_max_result_1_1 = b_lanes_1[15];
  assign _zz_max_result_1_2 = a_lanes_1[14 : 0];
  assign _zz_max_result_1_3 = b_lanes_1[14 : 0];
  assign max_result_1 = ((((((! _zz_max_result_1) && _zz_max_result_1_1) && (! ((_zz_max_result_1_4 == _zz_max_result_1_5) && (_zz_max_result_1_6 == _zz_max_result_1_7)))) || (((! _zz_max_result_1) && (! _zz_max_result_1_1)) && (_zz_max_result_1_3 < _zz_max_result_1_2))) || ((_zz_max_result_1 && _zz_max_result_1_1) && (_zz_max_result_1_2 < _zz_max_result_1_3))) ? a_lanes_1 : b_lanes_1);
  assign _zz_min_result_1 = b_lanes_1[15];
  assign _zz_min_result_1_1 = a_lanes_1[15];
  assign _zz_min_result_1_2 = b_lanes_1[14 : 0];
  assign _zz_min_result_1_3 = a_lanes_1[14 : 0];
  assign min_result_1 = ((((((! _zz_min_result_1) && _zz_min_result_1_1) && (! ((_zz_min_result_1_4 == _zz_min_result_1_5) && (_zz_min_result_1_6 == _zz_min_result_1_7)))) || (((! _zz_min_result_1) && (! _zz_min_result_1_1)) && (_zz_min_result_1_3 < _zz_min_result_1_2))) || ((_zz_min_result_1 && _zz_min_result_1_1) && (_zz_min_result_1_2 < _zz_min_result_1_3))) ? a_lanes_1 : b_lanes_1);
  assign _zz_max_result_2 = a_lanes_2[15];
  assign _zz_max_result_2_1 = b_lanes_2[15];
  assign _zz_max_result_2_2 = a_lanes_2[14 : 0];
  assign _zz_max_result_2_3 = b_lanes_2[14 : 0];
  assign max_result_2 = ((((((! _zz_max_result_2) && _zz_max_result_2_1) && (! ((_zz_max_result_2_4 == _zz_max_result_2_5) && (_zz_max_result_2_6 == _zz_max_result_2_7)))) || (((! _zz_max_result_2) && (! _zz_max_result_2_1)) && (_zz_max_result_2_3 < _zz_max_result_2_2))) || ((_zz_max_result_2 && _zz_max_result_2_1) && (_zz_max_result_2_2 < _zz_max_result_2_3))) ? a_lanes_2 : b_lanes_2);
  assign _zz_min_result_2 = b_lanes_2[15];
  assign _zz_min_result_2_1 = a_lanes_2[15];
  assign _zz_min_result_2_2 = b_lanes_2[14 : 0];
  assign _zz_min_result_2_3 = a_lanes_2[14 : 0];
  assign min_result_2 = ((((((! _zz_min_result_2) && _zz_min_result_2_1) && (! ((_zz_min_result_2_4 == _zz_min_result_2_5) && (_zz_min_result_2_6 == _zz_min_result_2_7)))) || (((! _zz_min_result_2) && (! _zz_min_result_2_1)) && (_zz_min_result_2_3 < _zz_min_result_2_2))) || ((_zz_min_result_2 && _zz_min_result_2_1) && (_zz_min_result_2_2 < _zz_min_result_2_3))) ? a_lanes_2 : b_lanes_2);
  assign _zz_max_result_3 = a_lanes_3[15];
  assign _zz_max_result_3_1 = b_lanes_3[15];
  assign _zz_max_result_3_2 = a_lanes_3[14 : 0];
  assign _zz_max_result_3_3 = b_lanes_3[14 : 0];
  assign max_result_3 = ((((((! _zz_max_result_3) && _zz_max_result_3_1) && (! ((_zz_max_result_3_4 == _zz_max_result_3_5) && (_zz_max_result_3_6 == _zz_max_result_3_7)))) || (((! _zz_max_result_3) && (! _zz_max_result_3_1)) && (_zz_max_result_3_3 < _zz_max_result_3_2))) || ((_zz_max_result_3 && _zz_max_result_3_1) && (_zz_max_result_3_2 < _zz_max_result_3_3))) ? a_lanes_3 : b_lanes_3);
  assign _zz_min_result_3 = b_lanes_3[15];
  assign _zz_min_result_3_1 = a_lanes_3[15];
  assign _zz_min_result_3_2 = b_lanes_3[14 : 0];
  assign _zz_min_result_3_3 = a_lanes_3[14 : 0];
  assign min_result_3 = ((((((! _zz_min_result_3) && _zz_min_result_3_1) && (! ((_zz_min_result_3_4 == _zz_min_result_3_5) && (_zz_min_result_3_6 == _zz_min_result_3_7)))) || (((! _zz_min_result_3) && (! _zz_min_result_3_1)) && (_zz_min_result_3_3 < _zz_min_result_3_2))) || ((_zz_min_result_3 && _zz_min_result_3_1) && (_zz_min_result_3_2 < _zz_min_result_3_3))) ? a_lanes_3 : b_lanes_3);
  assign _zz_max_result_4 = a_lanes_4[15];
  assign _zz_max_result_4_1 = b_lanes_4[15];
  assign _zz_max_result_4_2 = a_lanes_4[14 : 0];
  assign _zz_max_result_4_3 = b_lanes_4[14 : 0];
  assign max_result_4 = ((((((! _zz_max_result_4) && _zz_max_result_4_1) && (! ((_zz_max_result_4_4 == _zz_max_result_4_5) && (_zz_max_result_4_6 == _zz_max_result_4_7)))) || (((! _zz_max_result_4) && (! _zz_max_result_4_1)) && (_zz_max_result_4_3 < _zz_max_result_4_2))) || ((_zz_max_result_4 && _zz_max_result_4_1) && (_zz_max_result_4_2 < _zz_max_result_4_3))) ? a_lanes_4 : b_lanes_4);
  assign _zz_min_result_4 = b_lanes_4[15];
  assign _zz_min_result_4_1 = a_lanes_4[15];
  assign _zz_min_result_4_2 = b_lanes_4[14 : 0];
  assign _zz_min_result_4_3 = a_lanes_4[14 : 0];
  assign min_result_4 = ((((((! _zz_min_result_4) && _zz_min_result_4_1) && (! ((_zz_min_result_4_4 == _zz_min_result_4_5) && (_zz_min_result_4_6 == _zz_min_result_4_7)))) || (((! _zz_min_result_4) && (! _zz_min_result_4_1)) && (_zz_min_result_4_3 < _zz_min_result_4_2))) || ((_zz_min_result_4 && _zz_min_result_4_1) && (_zz_min_result_4_2 < _zz_min_result_4_3))) ? a_lanes_4 : b_lanes_4);
  assign _zz_max_result_5 = a_lanes_5[15];
  assign _zz_max_result_5_1 = b_lanes_5[15];
  assign _zz_max_result_5_2 = a_lanes_5[14 : 0];
  assign _zz_max_result_5_3 = b_lanes_5[14 : 0];
  assign max_result_5 = ((((((! _zz_max_result_5) && _zz_max_result_5_1) && (! ((_zz_max_result_5_4 == _zz_max_result_5_5) && (_zz_max_result_5_6 == _zz_max_result_5_7)))) || (((! _zz_max_result_5) && (! _zz_max_result_5_1)) && (_zz_max_result_5_3 < _zz_max_result_5_2))) || ((_zz_max_result_5 && _zz_max_result_5_1) && (_zz_max_result_5_2 < _zz_max_result_5_3))) ? a_lanes_5 : b_lanes_5);
  assign _zz_min_result_5 = b_lanes_5[15];
  assign _zz_min_result_5_1 = a_lanes_5[15];
  assign _zz_min_result_5_2 = b_lanes_5[14 : 0];
  assign _zz_min_result_5_3 = a_lanes_5[14 : 0];
  assign min_result_5 = ((((((! _zz_min_result_5) && _zz_min_result_5_1) && (! ((_zz_min_result_5_4 == _zz_min_result_5_5) && (_zz_min_result_5_6 == _zz_min_result_5_7)))) || (((! _zz_min_result_5) && (! _zz_min_result_5_1)) && (_zz_min_result_5_3 < _zz_min_result_5_2))) || ((_zz_min_result_5 && _zz_min_result_5_1) && (_zz_min_result_5_2 < _zz_min_result_5_3))) ? a_lanes_5 : b_lanes_5);
  assign _zz_max_result_6 = a_lanes_6[15];
  assign _zz_max_result_6_1 = b_lanes_6[15];
  assign _zz_max_result_6_2 = a_lanes_6[14 : 0];
  assign _zz_max_result_6_3 = b_lanes_6[14 : 0];
  assign max_result_6 = ((((((! _zz_max_result_6) && _zz_max_result_6_1) && (! ((_zz_max_result_6_4 == _zz_max_result_6_5) && (_zz_max_result_6_6 == _zz_max_result_6_7)))) || (((! _zz_max_result_6) && (! _zz_max_result_6_1)) && (_zz_max_result_6_3 < _zz_max_result_6_2))) || ((_zz_max_result_6 && _zz_max_result_6_1) && (_zz_max_result_6_2 < _zz_max_result_6_3))) ? a_lanes_6 : b_lanes_6);
  assign _zz_min_result_6 = b_lanes_6[15];
  assign _zz_min_result_6_1 = a_lanes_6[15];
  assign _zz_min_result_6_2 = b_lanes_6[14 : 0];
  assign _zz_min_result_6_3 = a_lanes_6[14 : 0];
  assign min_result_6 = ((((((! _zz_min_result_6) && _zz_min_result_6_1) && (! ((_zz_min_result_6_4 == _zz_min_result_6_5) && (_zz_min_result_6_6 == _zz_min_result_6_7)))) || (((! _zz_min_result_6) && (! _zz_min_result_6_1)) && (_zz_min_result_6_3 < _zz_min_result_6_2))) || ((_zz_min_result_6 && _zz_min_result_6_1) && (_zz_min_result_6_2 < _zz_min_result_6_3))) ? a_lanes_6 : b_lanes_6);
  assign _zz_max_result_7 = a_lanes_7[15];
  assign _zz_max_result_7_1 = b_lanes_7[15];
  assign _zz_max_result_7_2 = a_lanes_7[14 : 0];
  assign _zz_max_result_7_3 = b_lanes_7[14 : 0];
  assign max_result_7 = ((((((! _zz_max_result_7) && _zz_max_result_7_1) && (! ((_zz_max_result_7_4 == _zz_max_result_7_5) && (_zz_max_result_7_6 == _zz_max_result_7_7)))) || (((! _zz_max_result_7) && (! _zz_max_result_7_1)) && (_zz_max_result_7_3 < _zz_max_result_7_2))) || ((_zz_max_result_7 && _zz_max_result_7_1) && (_zz_max_result_7_2 < _zz_max_result_7_3))) ? a_lanes_7 : b_lanes_7);
  assign _zz_min_result_7 = b_lanes_7[15];
  assign _zz_min_result_7_1 = a_lanes_7[15];
  assign _zz_min_result_7_2 = b_lanes_7[14 : 0];
  assign _zz_min_result_7_3 = a_lanes_7[14 : 0];
  assign min_result_7 = ((((((! _zz_min_result_7) && _zz_min_result_7_1) && (! ((_zz_min_result_7_4 == _zz_min_result_7_5) && (_zz_min_result_7_6 == _zz_min_result_7_7)))) || (((! _zz_min_result_7) && (! _zz_min_result_7_1)) && (_zz_min_result_7_3 < _zz_min_result_7_2))) || ((_zz_min_result_7 && _zz_min_result_7_1) && (_zz_min_result_7_2 < _zz_min_result_7_3))) ? a_lanes_7 : b_lanes_7);
  always @(*) begin
    res_lanes_0 = 16'h0;
    if((io_opcode == OP_ADD)) begin
        res_lanes_0 = add_result_0;
    end else if((io_opcode == OP_SUB)) begin
        res_lanes_0 = sub_result_0;
    end else if((io_opcode == OP_MUL)) begin
        res_lanes_0 = mul_result_0;
    end else if((io_opcode == OP_MAX)) begin
        res_lanes_0 = max_result_0;
    end else if((io_opcode == OP_MIN)) begin
        res_lanes_0 = min_result_0;
    end else if((io_opcode == OP_ABS)) begin
        res_lanes_0 = {1'b0,a_lanes_0[14 : 0]};
    end else if((io_opcode == OP_NEG)) begin
        res_lanes_0 = {(! a_lanes_0[15]),a_lanes_0[14 : 0]};
    end else if((io_opcode == OP_SELECT)) begin
        res_lanes_0 = ((b_lanes_0 != 16'h0) ? a_lanes_0 : 16'h0);
    end else if((io_opcode == OP_GATHER)) begin
        res_lanes_0 = gather_result_0;
    end else if((io_opcode == OP_SCATTER)) begin
        res_lanes_0 = scatter_result_0;
    end else if((io_opcode == OP_CLAMP)) begin
        res_lanes_0 = clamp_result_0;
    end else if((io_opcode == OP_CAST_I4_F)) begin
        res_lanes_0 = cast_i4_f16_result_0;
    end else if((io_opcode == OP_CAST_F_I4)) begin
        res_lanes_0 = cast_f16_i4_result_0;
    end else if((io_opcode == OP_SCALE)) begin
        res_lanes_0 = scale_result_0;
    end
  end

  always @(*) begin
    res_lanes_1 = 16'h0;
    if((io_opcode == OP_ADD)) begin
        res_lanes_1 = add_result_1;
    end else if((io_opcode == OP_SUB)) begin
        res_lanes_1 = sub_result_1;
    end else if((io_opcode == OP_MUL)) begin
        res_lanes_1 = mul_result_1;
    end else if((io_opcode == OP_MAX)) begin
        res_lanes_1 = max_result_1;
    end else if((io_opcode == OP_MIN)) begin
        res_lanes_1 = min_result_1;
    end else if((io_opcode == OP_ABS)) begin
        res_lanes_1 = {1'b0,a_lanes_1[14 : 0]};
    end else if((io_opcode == OP_NEG)) begin
        res_lanes_1 = {(! a_lanes_1[15]),a_lanes_1[14 : 0]};
    end else if((io_opcode == OP_SELECT)) begin
        res_lanes_1 = ((b_lanes_1 != 16'h0) ? a_lanes_1 : 16'h0);
    end else if((io_opcode == OP_GATHER)) begin
        res_lanes_1 = gather_result_1;
    end else if((io_opcode == OP_SCATTER)) begin
        res_lanes_1 = scatter_result_1;
    end else if((io_opcode == OP_CLAMP)) begin
        res_lanes_1 = clamp_result_1;
    end else if((io_opcode == OP_CAST_I4_F)) begin
        res_lanes_1 = cast_i4_f16_result_1;
    end else if((io_opcode == OP_CAST_F_I4)) begin
        res_lanes_1 = cast_f16_i4_result_1;
    end else if((io_opcode == OP_SCALE)) begin
        res_lanes_1 = scale_result_1;
    end
  end

  always @(*) begin
    res_lanes_2 = 16'h0;
    if((io_opcode == OP_ADD)) begin
        res_lanes_2 = add_result_2;
    end else if((io_opcode == OP_SUB)) begin
        res_lanes_2 = sub_result_2;
    end else if((io_opcode == OP_MUL)) begin
        res_lanes_2 = mul_result_2;
    end else if((io_opcode == OP_MAX)) begin
        res_lanes_2 = max_result_2;
    end else if((io_opcode == OP_MIN)) begin
        res_lanes_2 = min_result_2;
    end else if((io_opcode == OP_ABS)) begin
        res_lanes_2 = {1'b0,a_lanes_2[14 : 0]};
    end else if((io_opcode == OP_NEG)) begin
        res_lanes_2 = {(! a_lanes_2[15]),a_lanes_2[14 : 0]};
    end else if((io_opcode == OP_SELECT)) begin
        res_lanes_2 = ((b_lanes_2 != 16'h0) ? a_lanes_2 : 16'h0);
    end else if((io_opcode == OP_GATHER)) begin
        res_lanes_2 = gather_result_2;
    end else if((io_opcode == OP_SCATTER)) begin
        res_lanes_2 = scatter_result_2;
    end else if((io_opcode == OP_CLAMP)) begin
        res_lanes_2 = clamp_result_2;
    end else if((io_opcode == OP_CAST_I4_F)) begin
        res_lanes_2 = cast_i4_f16_result_2;
    end else if((io_opcode == OP_CAST_F_I4)) begin
        res_lanes_2 = cast_f16_i4_result_2;
    end else if((io_opcode == OP_SCALE)) begin
        res_lanes_2 = scale_result_2;
    end
  end

  always @(*) begin
    res_lanes_3 = 16'h0;
    if((io_opcode == OP_ADD)) begin
        res_lanes_3 = add_result_3;
    end else if((io_opcode == OP_SUB)) begin
        res_lanes_3 = sub_result_3;
    end else if((io_opcode == OP_MUL)) begin
        res_lanes_3 = mul_result_3;
    end else if((io_opcode == OP_MAX)) begin
        res_lanes_3 = max_result_3;
    end else if((io_opcode == OP_MIN)) begin
        res_lanes_3 = min_result_3;
    end else if((io_opcode == OP_ABS)) begin
        res_lanes_3 = {1'b0,a_lanes_3[14 : 0]};
    end else if((io_opcode == OP_NEG)) begin
        res_lanes_3 = {(! a_lanes_3[15]),a_lanes_3[14 : 0]};
    end else if((io_opcode == OP_SELECT)) begin
        res_lanes_3 = ((b_lanes_3 != 16'h0) ? a_lanes_3 : 16'h0);
    end else if((io_opcode == OP_GATHER)) begin
        res_lanes_3 = gather_result_3;
    end else if((io_opcode == OP_SCATTER)) begin
        res_lanes_3 = scatter_result_3;
    end else if((io_opcode == OP_CLAMP)) begin
        res_lanes_3 = clamp_result_3;
    end else if((io_opcode == OP_CAST_I4_F)) begin
        res_lanes_3 = cast_i4_f16_result_3;
    end else if((io_opcode == OP_CAST_F_I4)) begin
        res_lanes_3 = cast_f16_i4_result_3;
    end else if((io_opcode == OP_SCALE)) begin
        res_lanes_3 = scale_result_3;
    end
  end

  always @(*) begin
    res_lanes_4 = 16'h0;
    if((io_opcode == OP_ADD)) begin
        res_lanes_4 = add_result_4;
    end else if((io_opcode == OP_SUB)) begin
        res_lanes_4 = sub_result_4;
    end else if((io_opcode == OP_MUL)) begin
        res_lanes_4 = mul_result_4;
    end else if((io_opcode == OP_MAX)) begin
        res_lanes_4 = max_result_4;
    end else if((io_opcode == OP_MIN)) begin
        res_lanes_4 = min_result_4;
    end else if((io_opcode == OP_ABS)) begin
        res_lanes_4 = {1'b0,a_lanes_4[14 : 0]};
    end else if((io_opcode == OP_NEG)) begin
        res_lanes_4 = {(! a_lanes_4[15]),a_lanes_4[14 : 0]};
    end else if((io_opcode == OP_SELECT)) begin
        res_lanes_4 = ((b_lanes_4 != 16'h0) ? a_lanes_4 : 16'h0);
    end else if((io_opcode == OP_GATHER)) begin
        res_lanes_4 = gather_result_4;
    end else if((io_opcode == OP_SCATTER)) begin
        res_lanes_4 = scatter_result_4;
    end else if((io_opcode == OP_CLAMP)) begin
        res_lanes_4 = clamp_result_4;
    end else if((io_opcode == OP_CAST_I4_F)) begin
        res_lanes_4 = cast_i4_f16_result_4;
    end else if((io_opcode == OP_CAST_F_I4)) begin
        res_lanes_4 = cast_f16_i4_result_4;
    end else if((io_opcode == OP_SCALE)) begin
        res_lanes_4 = scale_result_4;
    end
  end

  always @(*) begin
    res_lanes_5 = 16'h0;
    if((io_opcode == OP_ADD)) begin
        res_lanes_5 = add_result_5;
    end else if((io_opcode == OP_SUB)) begin
        res_lanes_5 = sub_result_5;
    end else if((io_opcode == OP_MUL)) begin
        res_lanes_5 = mul_result_5;
    end else if((io_opcode == OP_MAX)) begin
        res_lanes_5 = max_result_5;
    end else if((io_opcode == OP_MIN)) begin
        res_lanes_5 = min_result_5;
    end else if((io_opcode == OP_ABS)) begin
        res_lanes_5 = {1'b0,a_lanes_5[14 : 0]};
    end else if((io_opcode == OP_NEG)) begin
        res_lanes_5 = {(! a_lanes_5[15]),a_lanes_5[14 : 0]};
    end else if((io_opcode == OP_SELECT)) begin
        res_lanes_5 = ((b_lanes_5 != 16'h0) ? a_lanes_5 : 16'h0);
    end else if((io_opcode == OP_GATHER)) begin
        res_lanes_5 = gather_result_5;
    end else if((io_opcode == OP_SCATTER)) begin
        res_lanes_5 = scatter_result_5;
    end else if((io_opcode == OP_CLAMP)) begin
        res_lanes_5 = clamp_result_5;
    end else if((io_opcode == OP_CAST_I4_F)) begin
        res_lanes_5 = cast_i4_f16_result_5;
    end else if((io_opcode == OP_CAST_F_I4)) begin
        res_lanes_5 = cast_f16_i4_result_5;
    end else if((io_opcode == OP_SCALE)) begin
        res_lanes_5 = scale_result_5;
    end
  end

  always @(*) begin
    res_lanes_6 = 16'h0;
    if((io_opcode == OP_ADD)) begin
        res_lanes_6 = add_result_6;
    end else if((io_opcode == OP_SUB)) begin
        res_lanes_6 = sub_result_6;
    end else if((io_opcode == OP_MUL)) begin
        res_lanes_6 = mul_result_6;
    end else if((io_opcode == OP_MAX)) begin
        res_lanes_6 = max_result_6;
    end else if((io_opcode == OP_MIN)) begin
        res_lanes_6 = min_result_6;
    end else if((io_opcode == OP_ABS)) begin
        res_lanes_6 = {1'b0,a_lanes_6[14 : 0]};
    end else if((io_opcode == OP_NEG)) begin
        res_lanes_6 = {(! a_lanes_6[15]),a_lanes_6[14 : 0]};
    end else if((io_opcode == OP_SELECT)) begin
        res_lanes_6 = ((b_lanes_6 != 16'h0) ? a_lanes_6 : 16'h0);
    end else if((io_opcode == OP_GATHER)) begin
        res_lanes_6 = gather_result_6;
    end else if((io_opcode == OP_SCATTER)) begin
        res_lanes_6 = scatter_result_6;
    end else if((io_opcode == OP_CLAMP)) begin
        res_lanes_6 = clamp_result_6;
    end else if((io_opcode == OP_CAST_I4_F)) begin
        res_lanes_6 = cast_i4_f16_result_6;
    end else if((io_opcode == OP_CAST_F_I4)) begin
        res_lanes_6 = cast_f16_i4_result_6;
    end else if((io_opcode == OP_SCALE)) begin
        res_lanes_6 = scale_result_6;
    end
  end

  always @(*) begin
    res_lanes_7 = 16'h0;
    if((io_opcode == OP_ADD)) begin
        res_lanes_7 = add_result_7;
    end else if((io_opcode == OP_SUB)) begin
        res_lanes_7 = sub_result_7;
    end else if((io_opcode == OP_MUL)) begin
        res_lanes_7 = mul_result_7;
    end else if((io_opcode == OP_MAX)) begin
        res_lanes_7 = max_result_7;
    end else if((io_opcode == OP_MIN)) begin
        res_lanes_7 = min_result_7;
    end else if((io_opcode == OP_ABS)) begin
        res_lanes_7 = {1'b0,a_lanes_7[14 : 0]};
    end else if((io_opcode == OP_NEG)) begin
        res_lanes_7 = {(! a_lanes_7[15]),a_lanes_7[14 : 0]};
    end else if((io_opcode == OP_SELECT)) begin
        res_lanes_7 = ((b_lanes_7 != 16'h0) ? a_lanes_7 : 16'h0);
    end else if((io_opcode == OP_GATHER)) begin
        res_lanes_7 = gather_result_7;
    end else if((io_opcode == OP_SCATTER)) begin
        res_lanes_7 = scatter_result_7;
    end else if((io_opcode == OP_CLAMP)) begin
        res_lanes_7 = clamp_result_7;
    end else if((io_opcode == OP_CAST_I4_F)) begin
        res_lanes_7 = cast_i4_f16_result_7;
    end else if((io_opcode == OP_CAST_F_I4)) begin
        res_lanes_7 = cast_f16_i4_result_7;
    end else if((io_opcode == OP_SCALE)) begin
        res_lanes_7 = scale_result_7;
    end
  end

  assign masked_lanes_0 = (io_lane_mask[0] ? res_lanes_0 : 16'h0);
  assign masked_lanes_1 = (io_lane_mask[1] ? res_lanes_1 : 16'h0);
  assign masked_lanes_2 = (io_lane_mask[2] ? res_lanes_2 : 16'h0);
  assign masked_lanes_3 = (io_lane_mask[3] ? res_lanes_3 : 16'h0);
  assign masked_lanes_4 = (io_lane_mask[4] ? res_lanes_4 : 16'h0);
  assign masked_lanes_5 = (io_lane_mask[5] ? res_lanes_5 : 16'h0);
  assign masked_lanes_6 = (io_lane_mask[6] ? res_lanes_6 : 16'h0);
  assign masked_lanes_7 = (io_lane_mask[7] ? res_lanes_7 : 16'h0);
  assign io_result = {{{{{{{masked_lanes_7,masked_lanes_6},masked_lanes_5},masked_lanes_4},masked_lanes_3},masked_lanes_2},masked_lanes_1},masked_lanes_0};

endmodule
