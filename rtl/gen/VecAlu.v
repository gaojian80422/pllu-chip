// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : VecAlu
// Git hash  : 4b09737f55d0297224ee7a1acc145ea4cf9b7411

`timescale 1ns/1ps

module VecAlu (
  input  wire          io_start,
  input  wire [3:0]    io_opcode,
  input  wire [7:0]    io_lane_mask,
  input  wire [127:0]  io_a_data,
  input  wire [127:0]  io_b_data,
  output reg           io_done,
  output wire          io_busy,
  output reg  [127:0]  io_result,
  input  wire          clk,
  input  wire          reset
);
  localparam State_IDLE = 2'd0;
  localparam State_S0 = 2'd1;
  localparam State_S1 = 2'd2;

  reg        [15:0]   _zz_gather_result_0;
  reg        [15:0]   _zz_gather_result_1;
  reg        [15:0]   _zz_gather_result_2;
  reg        [15:0]   _zz_gather_result_3;
  reg        [15:0]   _zz_gather_result_4;
  reg        [15:0]   _zz_gather_result_5;
  reg        [15:0]   _zz_gather_result_6;
  reg        [15:0]   _zz_gather_result_7;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_2_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l121_2_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_7;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_10;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_11;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_13;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_14;
  wire       [4:0]    _zz__zz_scale_result_0;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_5;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_5_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l121_5_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_1_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_1_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_1_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_1_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_1_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_1_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_1_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_1_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_1_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_1_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_1_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_1_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_1_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_1_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_1_15;
  wire       [4:0]    _zz__zz_scale_result_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_8;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_8_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l121_8_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_2_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_2_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_2_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_2_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_2_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_2_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_2_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_2_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_2_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_2_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_2_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_2_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_2_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_2_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_2_15;
  wire       [4:0]    _zz__zz_scale_result_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_11;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_11_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l121_11_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_3_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_3_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_3_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_3_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_3_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_3_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_3_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_3_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_3_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_3_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_3_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_3_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_3_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_3_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_3_15;
  wire       [4:0]    _zz__zz_scale_result_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_14;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_14_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l121_14_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_4_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_4_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_4_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_4_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_4_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_4_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_4_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_4_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_4_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_4_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_4_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_4_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_4_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_4_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_4_15;
  wire       [4:0]    _zz__zz_scale_result_4;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_17;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_17_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l121_17_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_5_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_5_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_5_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_5_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_5_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_5_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_5_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_5_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_5_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_5_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_5_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_5_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_5_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_5_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_5_15;
  wire       [4:0]    _zz__zz_scale_result_5;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_20;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_20_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l121_20_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_6_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_6_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_6_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_6_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_6_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_6_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_6_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_6_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_6_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_6_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_6_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_6_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_6_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_6_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_6_15;
  wire       [4:0]    _zz__zz_scale_result_6;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_23;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_23_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l121_23_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_7_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_7_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_7_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_7_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_7_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_7_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_7_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_7_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_7_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_7_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_7_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_7_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_7_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_7_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_7_15;
  wire       [4:0]    _zz__zz_scale_result_7;
  wire       [3:0]    _zz_switch_VecAlu_l208;
  wire       [3:0]    _zz_switch_VecAlu_l208_1;
  wire       [3:0]    _zz_switch_VecAlu_l208_2;
  wire       [3:0]    _zz_switch_VecAlu_l208_3;
  wire       [3:0]    _zz_switch_VecAlu_l208_4;
  wire       [3:0]    _zz_switch_VecAlu_l208_5;
  wire       [3:0]    _zz_switch_VecAlu_l208_6;
  wire       [3:0]    _zz_switch_VecAlu_l208_7;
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
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_2_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_2_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_2_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l298_1_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_1_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l298_1_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l304_8;
  wire       [4:0]    _zz__zz_add_result_0;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_5;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_5_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_5_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_5_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l298_3_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_3_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l298_3_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_1_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_1_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_1_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_1_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_1_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_1_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_1_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_1_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l304_1_9;
  wire       [4:0]    _zz__zz_sub_result_0;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_26;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_26_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l121_26_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_8_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_8_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_8_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_8_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_8_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_8_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_8_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_8_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_8_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_8_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_8_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_8_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_8_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_8_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_8_15;
  wire       [4:0]    _zz__zz_mul_result_0;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_8;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_8_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_8_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_8_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l298_5_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_5_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l298_5_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_2_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_2_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_2_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_2_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_2_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_2_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_2_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_2_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l304_2_9;
  wire       [4:0]    _zz__zz_add_result_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_11;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_11_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_11_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_11_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l298_7_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_7_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l298_7_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_3_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_3_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_3_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_3_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_3_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_3_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_3_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_3_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l304_3_9;
  wire       [4:0]    _zz__zz_sub_result_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_29;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_29_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l121_29_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_9_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_9_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_9_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_9_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_9_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_9_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_9_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_9_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_9_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_9_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_9_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_9_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_9_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_9_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_9_15;
  wire       [4:0]    _zz__zz_mul_result_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_14;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_14_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_14_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_14_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l298_9_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_9_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l298_9_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_4_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_4_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_4_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_4_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_4_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_4_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_4_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_4_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l304_4_9;
  wire       [4:0]    _zz__zz_add_result_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_17;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_17_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_17_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_17_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_11;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l298_11_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_11_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l298_11_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_5_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_5_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_5_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_5_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_5_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_5_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_5_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_5_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l304_5_9;
  wire       [4:0]    _zz__zz_sub_result_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_32;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_32_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l121_32_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_10_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_10_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_10_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_10_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_10_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_10_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_10_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_10_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_10_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_10_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_10_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_10_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_10_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_10_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_10_15;
  wire       [4:0]    _zz__zz_mul_result_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_20;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_20_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_20_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_20_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l298_13_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_13_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l298_13_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_6_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_6_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_6_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_6_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_6_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_6_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_6_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_6_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l304_6_9;
  wire       [4:0]    _zz__zz_add_result_3;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_23;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_23_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_23_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_23_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_15;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l298_15_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_15_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l298_15_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_7_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_7_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_7_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_7_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_7_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_7_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_7_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_7_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l304_7_9;
  wire       [4:0]    _zz__zz_sub_result_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_35;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_35_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l121_35_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_11_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_11_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_11_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_11_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_11_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_11_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_11_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_11_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_11_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_11_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_11_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_11_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_11_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_11_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_11_15;
  wire       [4:0]    _zz__zz_mul_result_3;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_26;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_26_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_26_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_26_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_17;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l298_17_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_17_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l298_17_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_8_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_8_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_8_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_8_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_8_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_8_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_8_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_8_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l304_8_9;
  wire       [4:0]    _zz__zz_add_result_4;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_29;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_29_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_29_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_29_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_19;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l298_19_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_19_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l298_19_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_9_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_9_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_9_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_9_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_9_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_9_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_9_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l304_9_8;
  wire       [4:0]    _zz__zz_sub_result_4;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_38;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_38_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l121_38_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_12_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_12_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_12_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_12_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_12_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_12_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_12_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_12_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_12_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_12_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_12_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_12_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_12_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_12_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_12_15;
  wire       [4:0]    _zz__zz_mul_result_4;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_32;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_32_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_32_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_32_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_21;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l298_21_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_21_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l298_21_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_10_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_10_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_10_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_10_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_10_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_10_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_10_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l304_10_8;
  wire       [4:0]    _zz__zz_add_result_5;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_35;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_35_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_35_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_35_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_23;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l298_23_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_23_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l298_23_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_11;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_11_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_11_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_11_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_11_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_11_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_11_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_11_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l304_11_8;
  wire       [4:0]    _zz__zz_sub_result_5;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_41;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_41_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l121_41_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_13_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_13_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_13_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_13_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_13_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_13_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_13_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_13_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_13_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_13_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_13_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_13_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_13_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_13_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_13_15;
  wire       [4:0]    _zz__zz_mul_result_5;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_38;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_38_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_38_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_38_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_25;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l298_25_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_25_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l298_25_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_12_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_12_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_12_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_12_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_12_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_12_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_12_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l304_12_8;
  wire       [4:0]    _zz__zz_add_result_6;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_41;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_41_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_41_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_41_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_27;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l298_27_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_27_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l298_27_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_13_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_13_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_13_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_13_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_13_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_13_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_13_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l304_13_8;
  wire       [4:0]    _zz__zz_sub_result_6;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_44;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_44_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l121_44_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_14_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_14_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_14_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_14_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_14_5;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_14_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_14_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_14_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_14_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_14_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_14_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_14_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_14_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_14_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_14_15;
  wire       [4:0]    _zz__zz_mul_result_6;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_44;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_44_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_44_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_44_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_29;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l298_29_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_29_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l298_29_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_14;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_14_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_14_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_14_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_14_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_14_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_14_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_14_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l304_14_8;
  wire       [4:0]    _zz__zz_add_result_7;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_47;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_47_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_47_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_47_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_31;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l298_31_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_31_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l298_31_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_15_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_15_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_15_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_15_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_15_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_15_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_15_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l304_15_8;
  wire       [4:0]    _zz__zz_sub_result_7;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_47;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l121_47_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l121_47_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_15_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_15_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_15_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_15_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_15_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_15_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_15_7;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l128_15_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_15_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_15_10;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_15_11;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_15_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l128_15_13;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l128_15_14;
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
  wire       [31:0]   _zz_io_result;
  wire       [15:0]   _zz_io_result_1;
  wire                _zz_io_result_2;
  wire       [15:0]   _zz_io_result_3;
  reg        [1:0]    state_1;
  reg        [3:0]    opcodeReg;
  reg        [7:0]    laneMaskReg;
  reg        [127:0]  inputAReg;
  reg        [127:0]  inputBReg;
  reg        [15:0]   s1_result_0;
  reg        [15:0]   s1_result_1;
  reg        [15:0]   s1_result_2;
  reg        [15:0]   s1_result_3;
  reg        [15:0]   s1_result_4;
  reg        [15:0]   s1_result_5;
  reg        [15:0]   s1_result_6;
  reg        [15:0]   s1_result_7;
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
  reg        [15:0]   s0_result_0;
  reg        [15:0]   s0_result_1;
  reg        [15:0]   s0_result_2;
  reg        [15:0]   s0_result_3;
  reg        [15:0]   s0_result_4;
  reg        [15:0]   s0_result_5;
  reg        [15:0]   s0_result_6;
  reg        [15:0]   s0_result_7;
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
  wire       [14:0]   _zz_when_VecAlu_l108;
  wire                when_VecAlu_l106;
  wire                when_VecAlu_l108;
  wire                when_VecAlu_l109;
  wire                when_VecAlu_l110;
  wire                when_VecAlu_l111;
  wire                when_VecAlu_l112;
  wire                when_VecAlu_l113;
  wire                when_VecAlu_l114;
  reg        [2:0]    _zz_b_indices_1;
  wire       [14:0]   _zz_when_VecAlu_l108_1;
  wire                when_VecAlu_l106_1;
  wire                when_VecAlu_l108_1;
  wire                when_VecAlu_l109_1;
  wire                when_VecAlu_l110_1;
  wire                when_VecAlu_l111_1;
  wire                when_VecAlu_l112_1;
  wire                when_VecAlu_l113_1;
  wire                when_VecAlu_l114_1;
  reg        [2:0]    _zz_b_indices_2;
  wire       [14:0]   _zz_when_VecAlu_l108_2;
  wire                when_VecAlu_l106_2;
  wire                when_VecAlu_l108_2;
  wire                when_VecAlu_l109_2;
  wire                when_VecAlu_l110_2;
  wire                when_VecAlu_l111_2;
  wire                when_VecAlu_l112_2;
  wire                when_VecAlu_l113_2;
  wire                when_VecAlu_l114_2;
  reg        [2:0]    _zz_b_indices_3;
  wire       [14:0]   _zz_when_VecAlu_l108_3;
  wire                when_VecAlu_l106_3;
  wire                when_VecAlu_l108_3;
  wire                when_VecAlu_l109_3;
  wire                when_VecAlu_l110_3;
  wire                when_VecAlu_l111_3;
  wire                when_VecAlu_l112_3;
  wire                when_VecAlu_l113_3;
  wire                when_VecAlu_l114_3;
  reg        [2:0]    _zz_b_indices_4;
  wire       [14:0]   _zz_when_VecAlu_l108_4;
  wire                when_VecAlu_l106_4;
  wire                when_VecAlu_l108_4;
  wire                when_VecAlu_l109_4;
  wire                when_VecAlu_l110_4;
  wire                when_VecAlu_l111_4;
  wire                when_VecAlu_l112_4;
  wire                when_VecAlu_l113_4;
  wire                when_VecAlu_l114_4;
  reg        [2:0]    _zz_b_indices_5;
  wire       [14:0]   _zz_when_VecAlu_l108_5;
  wire                when_VecAlu_l106_5;
  wire                when_VecAlu_l108_5;
  wire                when_VecAlu_l109_5;
  wire                when_VecAlu_l110_5;
  wire                when_VecAlu_l111_5;
  wire                when_VecAlu_l112_5;
  wire                when_VecAlu_l113_5;
  wire                when_VecAlu_l114_5;
  reg        [2:0]    _zz_b_indices_6;
  wire       [14:0]   _zz_when_VecAlu_l108_6;
  wire                when_VecAlu_l106_6;
  wire                when_VecAlu_l108_6;
  wire                when_VecAlu_l109_6;
  wire                when_VecAlu_l110_6;
  wire                when_VecAlu_l111_6;
  wire                when_VecAlu_l112_6;
  wire                when_VecAlu_l113_6;
  wire                when_VecAlu_l114_6;
  reg        [2:0]    _zz_b_indices_7;
  wire       [14:0]   _zz_when_VecAlu_l108_7;
  wire                when_VecAlu_l106_7;
  wire                when_VecAlu_l108_7;
  wire                when_VecAlu_l109_7;
  wire                when_VecAlu_l110_7;
  wire                when_VecAlu_l111_7;
  wire                when_VecAlu_l112_7;
  wire                when_VecAlu_l113_7;
  wire                when_VecAlu_l114_7;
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
  wire                when_VecAlu_l139;
  wire                when_VecAlu_l139_1;
  wire                when_VecAlu_l139_2;
  wire                when_VecAlu_l139_3;
  wire                when_VecAlu_l139_4;
  wire                when_VecAlu_l139_5;
  wire                when_VecAlu_l139_6;
  wire                when_VecAlu_l139_7;
  wire                when_VecAlu_l139_8;
  wire                when_VecAlu_l139_9;
  wire                when_VecAlu_l139_10;
  wire                when_VecAlu_l139_11;
  wire                when_VecAlu_l139_12;
  wire                when_VecAlu_l139_13;
  wire                when_VecAlu_l139_14;
  wire                when_VecAlu_l139_15;
  wire                when_VecAlu_l139_16;
  wire                when_VecAlu_l139_17;
  wire                when_VecAlu_l139_18;
  wire                when_VecAlu_l139_19;
  wire                when_VecAlu_l139_20;
  wire                when_VecAlu_l139_21;
  wire                when_VecAlu_l139_22;
  wire                when_VecAlu_l139_23;
  wire                when_VecAlu_l139_24;
  wire                when_VecAlu_l139_25;
  wire                when_VecAlu_l139_26;
  wire                when_VecAlu_l139_27;
  wire                when_VecAlu_l139_28;
  wire                when_VecAlu_l139_29;
  wire                when_VecAlu_l139_30;
  wire                when_VecAlu_l139_31;
  wire                when_VecAlu_l139_32;
  wire                when_VecAlu_l139_33;
  wire                when_VecAlu_l139_34;
  wire                when_VecAlu_l139_35;
  wire                when_VecAlu_l139_36;
  wire                when_VecAlu_l139_37;
  wire                when_VecAlu_l139_38;
  wire                when_VecAlu_l139_39;
  wire                when_VecAlu_l139_40;
  wire                when_VecAlu_l139_41;
  wire                when_VecAlu_l139_42;
  wire                when_VecAlu_l139_43;
  wire                when_VecAlu_l139_44;
  wire                when_VecAlu_l139_45;
  wire                when_VecAlu_l139_46;
  wire                when_VecAlu_l139_47;
  wire                when_VecAlu_l139_48;
  wire                when_VecAlu_l139_49;
  wire                when_VecAlu_l139_50;
  wire                when_VecAlu_l139_51;
  wire                when_VecAlu_l139_52;
  wire                when_VecAlu_l139_53;
  wire                when_VecAlu_l139_54;
  wire                when_VecAlu_l139_55;
  wire                when_VecAlu_l139_56;
  wire                when_VecAlu_l139_57;
  wire                when_VecAlu_l139_58;
  wire                when_VecAlu_l139_59;
  wire                when_VecAlu_l139_60;
  wire                when_VecAlu_l139_61;
  wire                when_VecAlu_l139_62;
  wire                when_VecAlu_l139_63;
  wire       [15:0]   scale_result_0;
  wire       [15:0]   scale_result_1;
  wire       [15:0]   scale_result_2;
  wire       [15:0]   scale_result_3;
  wire       [15:0]   scale_result_4;
  wire       [15:0]   scale_result_5;
  wire       [15:0]   scale_result_6;
  wire       [15:0]   scale_result_7;
  wire       [15:0]   _zz_when_Fp16Ops_l76;
  wire       [15:0]   _zz_when_Fp16Ops_l76_1;
  reg        [15:0]   _zz_scale_result_0;
  wire                _zz_scale_result_0_1;
  wire                _zz_when_Fp16Ops_l78;
  wire                _zz_when_Fp16Ops_l78_1;
  wire                _zz_when_Fp16Ops_l78_2;
  wire                _zz_when_Fp16Ops_l78_3;
  wire                when_Fp16Ops_l76;
  wire       [21:0]   _zz_when_Fp16Ops_l108;
  wire                when_Fp16Ops_l108;
  reg        [9:0]    _zz_when_Fp16Ops_l121;
  reg                 _zz_when_Fp16Ops_l121_1;
  wire       [10:0]   _zz_when_Fp16Ops_l121_2;
  wire                when_Fp16Ops_l121;
  wire       [7:0]    _zz_when_Fp16Ops_l128;
  reg        [9:0]    _zz_scale_result_0_2;
  wire                when_Fp16Ops_l128;
  wire                when_Fp16Ops_l130;
  wire                when_Fp16Ops_l78;
  wire                when_Fp16Ops_l80;
  wire                when_Fp16Ops_l82;
  wire       [15:0]   _zz_when_Fp16Ops_l76_2;
  wire       [15:0]   _zz_when_Fp16Ops_l76_3;
  reg        [15:0]   _zz_scale_result_1;
  wire                _zz_scale_result_1_1;
  wire                _zz_when_Fp16Ops_l78_4;
  wire                _zz_when_Fp16Ops_l78_5;
  wire                _zz_when_Fp16Ops_l78_6;
  wire                _zz_when_Fp16Ops_l78_7;
  wire                when_Fp16Ops_l76_1;
  wire       [21:0]   _zz_when_Fp16Ops_l108_1;
  wire                when_Fp16Ops_l108_1;
  reg        [9:0]    _zz_when_Fp16Ops_l121_3;
  reg                 _zz_when_Fp16Ops_l121_4;
  wire       [10:0]   _zz_when_Fp16Ops_l121_5;
  wire                when_Fp16Ops_l121_1;
  wire       [7:0]    _zz_when_Fp16Ops_l128_1;
  reg        [9:0]    _zz_scale_result_1_2;
  wire                when_Fp16Ops_l128_1;
  wire                when_Fp16Ops_l130_1;
  wire                when_Fp16Ops_l78_1;
  wire                when_Fp16Ops_l80_1;
  wire                when_Fp16Ops_l82_1;
  wire       [15:0]   _zz_when_Fp16Ops_l76_4;
  wire       [15:0]   _zz_when_Fp16Ops_l76_5;
  reg        [15:0]   _zz_scale_result_2;
  wire                _zz_scale_result_2_1;
  wire                _zz_when_Fp16Ops_l78_8;
  wire                _zz_when_Fp16Ops_l78_9;
  wire                _zz_when_Fp16Ops_l78_10;
  wire                _zz_when_Fp16Ops_l78_11;
  wire                when_Fp16Ops_l76_2;
  wire       [21:0]   _zz_when_Fp16Ops_l108_2;
  wire                when_Fp16Ops_l108_2;
  reg        [9:0]    _zz_when_Fp16Ops_l121_6;
  reg                 _zz_when_Fp16Ops_l121_7;
  wire       [10:0]   _zz_when_Fp16Ops_l121_8;
  wire                when_Fp16Ops_l121_2;
  wire       [7:0]    _zz_when_Fp16Ops_l128_2;
  reg        [9:0]    _zz_scale_result_2_2;
  wire                when_Fp16Ops_l128_2;
  wire                when_Fp16Ops_l130_2;
  wire                when_Fp16Ops_l78_2;
  wire                when_Fp16Ops_l80_2;
  wire                when_Fp16Ops_l82_2;
  wire       [15:0]   _zz_when_Fp16Ops_l76_6;
  wire       [15:0]   _zz_when_Fp16Ops_l76_7;
  reg        [15:0]   _zz_scale_result_3;
  wire                _zz_scale_result_3_1;
  wire                _zz_when_Fp16Ops_l78_12;
  wire                _zz_when_Fp16Ops_l78_13;
  wire                _zz_when_Fp16Ops_l78_14;
  wire                _zz_when_Fp16Ops_l78_15;
  wire                when_Fp16Ops_l76_3;
  wire       [21:0]   _zz_when_Fp16Ops_l108_3;
  wire                when_Fp16Ops_l108_3;
  reg        [9:0]    _zz_when_Fp16Ops_l121_9;
  reg                 _zz_when_Fp16Ops_l121_10;
  wire       [10:0]   _zz_when_Fp16Ops_l121_11;
  wire                when_Fp16Ops_l121_3;
  wire       [7:0]    _zz_when_Fp16Ops_l128_3;
  reg        [9:0]    _zz_scale_result_3_2;
  wire                when_Fp16Ops_l128_3;
  wire                when_Fp16Ops_l130_3;
  wire                when_Fp16Ops_l78_3;
  wire                when_Fp16Ops_l80_3;
  wire                when_Fp16Ops_l82_3;
  wire       [15:0]   _zz_when_Fp16Ops_l76_8;
  wire       [15:0]   _zz_when_Fp16Ops_l76_9;
  reg        [15:0]   _zz_scale_result_4;
  wire                _zz_scale_result_4_1;
  wire                _zz_when_Fp16Ops_l78_16;
  wire                _zz_when_Fp16Ops_l78_17;
  wire                _zz_when_Fp16Ops_l78_18;
  wire                _zz_when_Fp16Ops_l78_19;
  wire                when_Fp16Ops_l76_4;
  wire       [21:0]   _zz_when_Fp16Ops_l108_4;
  wire                when_Fp16Ops_l108_4;
  reg        [9:0]    _zz_when_Fp16Ops_l121_12;
  reg                 _zz_when_Fp16Ops_l121_13;
  wire       [10:0]   _zz_when_Fp16Ops_l121_14;
  wire                when_Fp16Ops_l121_4;
  wire       [7:0]    _zz_when_Fp16Ops_l128_4;
  reg        [9:0]    _zz_scale_result_4_2;
  wire                when_Fp16Ops_l128_4;
  wire                when_Fp16Ops_l130_4;
  wire                when_Fp16Ops_l78_4;
  wire                when_Fp16Ops_l80_4;
  wire                when_Fp16Ops_l82_4;
  wire       [15:0]   _zz_when_Fp16Ops_l76_10;
  wire       [15:0]   _zz_when_Fp16Ops_l76_11;
  reg        [15:0]   _zz_scale_result_5;
  wire                _zz_scale_result_5_1;
  wire                _zz_when_Fp16Ops_l78_20;
  wire                _zz_when_Fp16Ops_l78_21;
  wire                _zz_when_Fp16Ops_l78_22;
  wire                _zz_when_Fp16Ops_l78_23;
  wire                when_Fp16Ops_l76_5;
  wire       [21:0]   _zz_when_Fp16Ops_l108_5;
  wire                when_Fp16Ops_l108_5;
  reg        [9:0]    _zz_when_Fp16Ops_l121_15;
  reg                 _zz_when_Fp16Ops_l121_16;
  wire       [10:0]   _zz_when_Fp16Ops_l121_17;
  wire                when_Fp16Ops_l121_5;
  wire       [7:0]    _zz_when_Fp16Ops_l128_5;
  reg        [9:0]    _zz_scale_result_5_2;
  wire                when_Fp16Ops_l128_5;
  wire                when_Fp16Ops_l130_5;
  wire                when_Fp16Ops_l78_5;
  wire                when_Fp16Ops_l80_5;
  wire                when_Fp16Ops_l82_5;
  wire       [15:0]   _zz_when_Fp16Ops_l76_12;
  wire       [15:0]   _zz_when_Fp16Ops_l76_13;
  reg        [15:0]   _zz_scale_result_6;
  wire                _zz_scale_result_6_1;
  wire                _zz_when_Fp16Ops_l78_24;
  wire                _zz_when_Fp16Ops_l78_25;
  wire                _zz_when_Fp16Ops_l78_26;
  wire                _zz_when_Fp16Ops_l78_27;
  wire                when_Fp16Ops_l76_6;
  wire       [21:0]   _zz_when_Fp16Ops_l108_6;
  wire                when_Fp16Ops_l108_6;
  reg        [9:0]    _zz_when_Fp16Ops_l121_18;
  reg                 _zz_when_Fp16Ops_l121_19;
  wire       [10:0]   _zz_when_Fp16Ops_l121_20;
  wire                when_Fp16Ops_l121_6;
  wire       [7:0]    _zz_when_Fp16Ops_l128_6;
  reg        [9:0]    _zz_scale_result_6_2;
  wire                when_Fp16Ops_l128_6;
  wire                when_Fp16Ops_l130_6;
  wire                when_Fp16Ops_l78_6;
  wire                when_Fp16Ops_l80_6;
  wire                when_Fp16Ops_l82_6;
  wire       [15:0]   _zz_when_Fp16Ops_l76_14;
  wire       [15:0]   _zz_when_Fp16Ops_l76_15;
  reg        [15:0]   _zz_scale_result_7;
  wire                _zz_scale_result_7_1;
  wire                _zz_when_Fp16Ops_l78_28;
  wire                _zz_when_Fp16Ops_l78_29;
  wire                _zz_when_Fp16Ops_l78_30;
  wire                _zz_when_Fp16Ops_l78_31;
  wire                when_Fp16Ops_l76_7;
  wire       [21:0]   _zz_when_Fp16Ops_l108_7;
  wire                when_Fp16Ops_l108_7;
  reg        [9:0]    _zz_when_Fp16Ops_l121_21;
  reg                 _zz_when_Fp16Ops_l121_22;
  wire       [10:0]   _zz_when_Fp16Ops_l121_23;
  wire                when_Fp16Ops_l121_7;
  wire       [7:0]    _zz_when_Fp16Ops_l128_7;
  reg        [9:0]    _zz_scale_result_7_2;
  wire                when_Fp16Ops_l128_7;
  wire                when_Fp16Ops_l130_7;
  wire                when_Fp16Ops_l78_7;
  wire                when_Fp16Ops_l80_7;
  wire                when_Fp16Ops_l82_7;
  reg        [15:0]   clamp_result_0;
  reg        [15:0]   clamp_result_1;
  reg        [15:0]   clamp_result_2;
  reg        [15:0]   clamp_result_3;
  reg        [15:0]   clamp_result_4;
  reg        [15:0]   clamp_result_5;
  reg        [15:0]   clamp_result_6;
  reg        [15:0]   clamp_result_7;
  wire                _zz_when_VecAlu_l166;
  wire                _zz_when_VecAlu_l166_1;
  wire       [14:0]   _zz_when_VecAlu_l166_2;
  wire       [14:0]   _zz_when_VecAlu_l166_3;
  wire                when_VecAlu_l166;
  wire                _zz_when_VecAlu_l168;
  wire                _zz_when_VecAlu_l168_1;
  wire       [14:0]   _zz_when_VecAlu_l168_2;
  wire       [14:0]   _zz_when_VecAlu_l168_3;
  wire                when_VecAlu_l168;
  wire                _zz_when_VecAlu_l166_4;
  wire                _zz_when_VecAlu_l166_5;
  wire       [14:0]   _zz_when_VecAlu_l166_6;
  wire       [14:0]   _zz_when_VecAlu_l166_7;
  wire                when_VecAlu_l166_1;
  wire                _zz_when_VecAlu_l168_4;
  wire                _zz_when_VecAlu_l168_5;
  wire       [14:0]   _zz_when_VecAlu_l168_6;
  wire       [14:0]   _zz_when_VecAlu_l168_7;
  wire                when_VecAlu_l168_1;
  wire                _zz_when_VecAlu_l166_8;
  wire                _zz_when_VecAlu_l166_9;
  wire       [14:0]   _zz_when_VecAlu_l166_10;
  wire       [14:0]   _zz_when_VecAlu_l166_11;
  wire                when_VecAlu_l166_2;
  wire                _zz_when_VecAlu_l168_8;
  wire                _zz_when_VecAlu_l168_9;
  wire       [14:0]   _zz_when_VecAlu_l168_10;
  wire       [14:0]   _zz_when_VecAlu_l168_11;
  wire                when_VecAlu_l168_2;
  wire                _zz_when_VecAlu_l166_12;
  wire                _zz_when_VecAlu_l166_13;
  wire       [14:0]   _zz_when_VecAlu_l166_14;
  wire       [14:0]   _zz_when_VecAlu_l166_15;
  wire                when_VecAlu_l166_3;
  wire                _zz_when_VecAlu_l168_12;
  wire                _zz_when_VecAlu_l168_13;
  wire       [14:0]   _zz_when_VecAlu_l168_14;
  wire       [14:0]   _zz_when_VecAlu_l168_15;
  wire                when_VecAlu_l168_3;
  wire                _zz_when_VecAlu_l166_16;
  wire                _zz_when_VecAlu_l166_17;
  wire       [14:0]   _zz_when_VecAlu_l166_18;
  wire       [14:0]   _zz_when_VecAlu_l166_19;
  wire                when_VecAlu_l166_4;
  wire                _zz_when_VecAlu_l168_16;
  wire                _zz_when_VecAlu_l168_17;
  wire       [14:0]   _zz_when_VecAlu_l168_18;
  wire       [14:0]   _zz_when_VecAlu_l168_19;
  wire                when_VecAlu_l168_4;
  wire                _zz_when_VecAlu_l166_20;
  wire                _zz_when_VecAlu_l166_21;
  wire       [14:0]   _zz_when_VecAlu_l166_22;
  wire       [14:0]   _zz_when_VecAlu_l166_23;
  wire                when_VecAlu_l166_5;
  wire                _zz_when_VecAlu_l168_20;
  wire                _zz_when_VecAlu_l168_21;
  wire       [14:0]   _zz_when_VecAlu_l168_22;
  wire       [14:0]   _zz_when_VecAlu_l168_23;
  wire                when_VecAlu_l168_5;
  wire                _zz_when_VecAlu_l166_24;
  wire                _zz_when_VecAlu_l166_25;
  wire       [14:0]   _zz_when_VecAlu_l166_26;
  wire       [14:0]   _zz_when_VecAlu_l166_27;
  wire                when_VecAlu_l166_6;
  wire                _zz_when_VecAlu_l168_24;
  wire                _zz_when_VecAlu_l168_25;
  wire       [14:0]   _zz_when_VecAlu_l168_26;
  wire       [14:0]   _zz_when_VecAlu_l168_27;
  wire                when_VecAlu_l168_6;
  wire                _zz_when_VecAlu_l166_28;
  wire                _zz_when_VecAlu_l166_29;
  wire       [14:0]   _zz_when_VecAlu_l166_30;
  wire       [14:0]   _zz_when_VecAlu_l166_31;
  wire                when_VecAlu_l166_7;
  wire                _zz_when_VecAlu_l168_28;
  wire                _zz_when_VecAlu_l168_29;
  wire       [14:0]   _zz_when_VecAlu_l168_30;
  wire       [14:0]   _zz_when_VecAlu_l168_31;
  wire                when_VecAlu_l168_7;
  wire       [15:0]   cast_i4_f16_result_0;
  wire       [15:0]   cast_i4_f16_result_1;
  wire       [15:0]   cast_i4_f16_result_2;
  wire       [15:0]   cast_i4_f16_result_3;
  wire       [15:0]   cast_i4_f16_result_4;
  wire       [15:0]   cast_i4_f16_result_5;
  wire       [15:0]   cast_i4_f16_result_6;
  wire       [15:0]   cast_i4_f16_result_7;
  wire       [3:0]    _zz_when_VecAlu_l189;
  wire                when_VecAlu_l189;
  reg        [3:0]    switch_VecAlu_l208;
  reg        [14:0]   _zz_cast_i4_f16_result_0;
  wire       [3:0]    _zz_when_VecAlu_l189_1;
  wire                when_VecAlu_l189_1;
  reg        [3:0]    switch_VecAlu_l208_1;
  reg        [14:0]   _zz_cast_i4_f16_result_1;
  wire       [3:0]    _zz_when_VecAlu_l189_2;
  wire                when_VecAlu_l189_2;
  reg        [3:0]    switch_VecAlu_l208_2;
  reg        [14:0]   _zz_cast_i4_f16_result_2;
  wire       [3:0]    _zz_when_VecAlu_l189_3;
  wire                when_VecAlu_l189_3;
  reg        [3:0]    switch_VecAlu_l208_3;
  reg        [14:0]   _zz_cast_i4_f16_result_3;
  wire       [3:0]    _zz_when_VecAlu_l189_4;
  wire                when_VecAlu_l189_4;
  reg        [3:0]    switch_VecAlu_l208_4;
  reg        [14:0]   _zz_cast_i4_f16_result_4;
  wire       [3:0]    _zz_when_VecAlu_l189_5;
  wire                when_VecAlu_l189_5;
  reg        [3:0]    switch_VecAlu_l208_5;
  reg        [14:0]   _zz_cast_i4_f16_result_5;
  wire       [3:0]    _zz_when_VecAlu_l189_6;
  wire                when_VecAlu_l189_6;
  reg        [3:0]    switch_VecAlu_l208_6;
  reg        [14:0]   _zz_cast_i4_f16_result_6;
  wire       [3:0]    _zz_when_VecAlu_l189_7;
  wire                when_VecAlu_l189_7;
  reg        [3:0]    switch_VecAlu_l208_7;
  reg        [14:0]   _zz_cast_i4_f16_result_7;
  wire       [15:0]   cast_f16_i4_result_0;
  wire       [15:0]   cast_f16_i4_result_1;
  wire       [15:0]   cast_f16_i4_result_2;
  wire       [15:0]   cast_f16_i4_result_3;
  wire       [15:0]   cast_f16_i4_result_4;
  wire       [15:0]   cast_f16_i4_result_5;
  wire       [15:0]   cast_f16_i4_result_6;
  wire       [15:0]   cast_f16_i4_result_7;
  wire                when_VecAlu_l278;
  wire                when_VecAlu_l290;
  wire       [15:0]   _zz_when_VecAlu_l266;
  reg        [3:0]    _zz_cast_f16_i4_result_0;
  wire                when_VecAlu_l266;
  wire                when_VecAlu_l267;
  wire                when_VecAlu_l268;
  wire                when_VecAlu_l269;
  wire                when_VecAlu_l270;
  wire                when_VecAlu_l271;
  wire                when_VecAlu_l272;
  wire                when_VecAlu_l273;
  reg        [3:0]    _zz_cast_f16_i4_result_0_1;
  wire       [3:0]    _zz_cast_f16_i4_result_0_2;
  wire       [3:0]    _zz_cast_f16_i4_result_0_3;
  reg        [15:0]   _zz_cast_f16_i4_result_0_4;
  wire                when_VecAlu_l278_1;
  wire                when_VecAlu_l290_1;
  wire       [15:0]   _zz_when_VecAlu_l266_1;
  reg        [3:0]    _zz_cast_f16_i4_result_1;
  wire                when_VecAlu_l266_1;
  wire                when_VecAlu_l267_1;
  wire                when_VecAlu_l268_1;
  wire                when_VecAlu_l269_1;
  wire                when_VecAlu_l270_1;
  wire                when_VecAlu_l271_1;
  wire                when_VecAlu_l272_1;
  wire                when_VecAlu_l273_1;
  reg        [3:0]    _zz_cast_f16_i4_result_1_1;
  wire       [3:0]    _zz_cast_f16_i4_result_1_2;
  wire       [3:0]    _zz_cast_f16_i4_result_1_3;
  reg        [15:0]   _zz_cast_f16_i4_result_1_4;
  wire                when_VecAlu_l278_2;
  wire                when_VecAlu_l290_2;
  wire       [15:0]   _zz_when_VecAlu_l266_2;
  reg        [3:0]    _zz_cast_f16_i4_result_2;
  wire                when_VecAlu_l266_2;
  wire                when_VecAlu_l267_2;
  wire                when_VecAlu_l268_2;
  wire                when_VecAlu_l269_2;
  wire                when_VecAlu_l270_2;
  wire                when_VecAlu_l271_2;
  wire                when_VecAlu_l272_2;
  wire                when_VecAlu_l273_2;
  reg        [3:0]    _zz_cast_f16_i4_result_2_1;
  wire       [3:0]    _zz_cast_f16_i4_result_2_2;
  wire       [3:0]    _zz_cast_f16_i4_result_2_3;
  reg        [15:0]   _zz_cast_f16_i4_result_2_4;
  wire                when_VecAlu_l278_3;
  wire                when_VecAlu_l290_3;
  wire       [15:0]   _zz_when_VecAlu_l266_3;
  reg        [3:0]    _zz_cast_f16_i4_result_3;
  wire                when_VecAlu_l266_3;
  wire                when_VecAlu_l267_3;
  wire                when_VecAlu_l268_3;
  wire                when_VecAlu_l269_3;
  wire                when_VecAlu_l270_3;
  wire                when_VecAlu_l271_3;
  wire                when_VecAlu_l272_3;
  wire                when_VecAlu_l273_3;
  reg        [3:0]    _zz_cast_f16_i4_result_3_1;
  wire       [3:0]    _zz_cast_f16_i4_result_3_2;
  wire       [3:0]    _zz_cast_f16_i4_result_3_3;
  reg        [15:0]   _zz_cast_f16_i4_result_3_4;
  wire                when_VecAlu_l278_4;
  wire                when_VecAlu_l290_4;
  wire       [15:0]   _zz_when_VecAlu_l266_4;
  reg        [3:0]    _zz_cast_f16_i4_result_4;
  wire                when_VecAlu_l266_4;
  wire                when_VecAlu_l267_4;
  wire                when_VecAlu_l268_4;
  wire                when_VecAlu_l269_4;
  wire                when_VecAlu_l270_4;
  wire                when_VecAlu_l271_4;
  wire                when_VecAlu_l272_4;
  wire                when_VecAlu_l273_4;
  reg        [3:0]    _zz_cast_f16_i4_result_4_1;
  wire       [3:0]    _zz_cast_f16_i4_result_4_2;
  wire       [3:0]    _zz_cast_f16_i4_result_4_3;
  reg        [15:0]   _zz_cast_f16_i4_result_4_4;
  wire                when_VecAlu_l278_5;
  wire                when_VecAlu_l290_5;
  wire       [15:0]   _zz_when_VecAlu_l266_5;
  reg        [3:0]    _zz_cast_f16_i4_result_5;
  wire                when_VecAlu_l266_5;
  wire                when_VecAlu_l267_5;
  wire                when_VecAlu_l268_5;
  wire                when_VecAlu_l269_5;
  wire                when_VecAlu_l270_5;
  wire                when_VecAlu_l271_5;
  wire                when_VecAlu_l272_5;
  wire                when_VecAlu_l273_5;
  reg        [3:0]    _zz_cast_f16_i4_result_5_1;
  wire       [3:0]    _zz_cast_f16_i4_result_5_2;
  wire       [3:0]    _zz_cast_f16_i4_result_5_3;
  reg        [15:0]   _zz_cast_f16_i4_result_5_4;
  wire                when_VecAlu_l278_6;
  wire                when_VecAlu_l290_6;
  wire       [15:0]   _zz_when_VecAlu_l266_6;
  reg        [3:0]    _zz_cast_f16_i4_result_6;
  wire                when_VecAlu_l266_6;
  wire                when_VecAlu_l267_6;
  wire                when_VecAlu_l268_6;
  wire                when_VecAlu_l269_6;
  wire                when_VecAlu_l270_6;
  wire                when_VecAlu_l271_6;
  wire                when_VecAlu_l272_6;
  wire                when_VecAlu_l273_6;
  reg        [3:0]    _zz_cast_f16_i4_result_6_1;
  wire       [3:0]    _zz_cast_f16_i4_result_6_2;
  wire       [3:0]    _zz_cast_f16_i4_result_6_3;
  reg        [15:0]   _zz_cast_f16_i4_result_6_4;
  wire                when_VecAlu_l278_7;
  wire                when_VecAlu_l290_7;
  wire       [15:0]   _zz_when_VecAlu_l266_7;
  reg        [3:0]    _zz_cast_f16_i4_result_7;
  wire                when_VecAlu_l266_7;
  wire                when_VecAlu_l267_7;
  wire                when_VecAlu_l268_7;
  wire                when_VecAlu_l269_7;
  wire                when_VecAlu_l270_7;
  wire                when_VecAlu_l271_7;
  wire                when_VecAlu_l272_7;
  wire                when_VecAlu_l273_7;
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
  wire       [15:0]   _zz_when_Fp16Ops_l184;
  wire       [15:0]   _zz_when_Fp16Ops_l186;
  reg        [15:0]   _zz_add_result_0;
  wire                _zz_when_Fp16Ops_l173;
  wire                _zz_when_Fp16Ops_l173_1;
  wire       [4:0]    _zz_when_Fp16Ops_l213;
  wire       [4:0]    _zz_when_Fp16Ops_l213_1;
  wire                when_Fp16Ops_l184;
  wire                when_Fp16Ops_l186;
  wire                when_Fp16Ops_l178;
  wire                when_Fp16Ops_l180;
  wire                when_Fp16Ops_l170;
  wire                when_Fp16Ops_l173;
  wire       [10:0]   _zz_when_Fp16Ops_l224;
  wire       [10:0]   _zz_when_Fp16Ops_l224_1;
  wire                _zz_when_Fp16Ops_l224_2;
  wire                _zz_when_Fp16Ops_l224_3;
  wire       [4:0]    _zz_when_Fp16Ops_l213_2;
  wire       [4:0]    _zz_when_Fp16Ops_l213_3;
  wire       [12:0]   _zz_when_Fp16Ops_l232;
  reg        [12:0]   _zz_when_Fp16Ops_l232_1;
  wire                when_Fp16Ops_l213;
  wire                when_Fp16Ops_l224;
  reg        [13:0]   _zz_when_Fp16Ops_l232_2;
  wire                when_Fp16Ops_l232;
  reg        [3:0]    switch_Fp16Ops_l272;
  wire                when_Fp16Ops_l244;
  wire                when_Fp16Ops_l245;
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
  reg        [13:0]   _zz_when_Fp16Ops_l298;
  wire       [10:0]   _zz_when_Fp16Ops_l298_1;
  wire                when_Fp16Ops_l298;
  wire       [7:0]    _zz_when_Fp16Ops_l304;
  reg        [9:0]    _zz_add_result_0_1;
  wire                when_Fp16Ops_l304;
  wire                when_Fp16Ops_l306;
  wire                when_Fp16Ops_l172;
  wire                when_Fp16Ops_l182;
  wire       [15:0]   _zz_when_Fp16Ops_l186_1;
  wire       [15:0]   _zz_when_Fp16Ops_l184_1;
  wire       [15:0]   _zz_when_Fp16Ops_l186_2;
  reg        [15:0]   _zz_sub_result_0;
  wire                _zz_when_Fp16Ops_l173_2;
  wire                _zz_when_Fp16Ops_l173_3;
  wire       [4:0]    _zz_when_Fp16Ops_l213_4;
  wire       [4:0]    _zz_when_Fp16Ops_l213_5;
  wire                when_Fp16Ops_l184_1;
  wire                when_Fp16Ops_l186_1;
  wire                when_Fp16Ops_l178_1;
  wire                when_Fp16Ops_l180_1;
  wire                when_Fp16Ops_l170_1;
  wire                when_Fp16Ops_l173_1;
  wire       [10:0]   _zz_when_Fp16Ops_l224_4;
  wire       [10:0]   _zz_when_Fp16Ops_l224_5;
  wire                _zz_when_Fp16Ops_l224_6;
  wire                _zz_when_Fp16Ops_l224_7;
  wire       [4:0]    _zz_when_Fp16Ops_l213_6;
  wire       [4:0]    _zz_when_Fp16Ops_l213_7;
  wire       [12:0]   _zz_when_Fp16Ops_l232_3;
  reg        [12:0]   _zz_when_Fp16Ops_l232_4;
  wire                when_Fp16Ops_l213_1;
  wire                when_Fp16Ops_l224_1;
  reg        [13:0]   _zz_when_Fp16Ops_l232_5;
  wire                when_Fp16Ops_l232_1;
  reg        [3:0]    switch_Fp16Ops_l272_1;
  wire                when_Fp16Ops_l244_1;
  wire                when_Fp16Ops_l245_1;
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
  reg        [13:0]   _zz_when_Fp16Ops_l298_2;
  wire       [10:0]   _zz_when_Fp16Ops_l298_3;
  wire                when_Fp16Ops_l298_1;
  wire       [7:0]    _zz_when_Fp16Ops_l304_1;
  reg        [9:0]    _zz_sub_result_0_1;
  wire                when_Fp16Ops_l304_1;
  wire                when_Fp16Ops_l306_1;
  wire                when_Fp16Ops_l172_1;
  wire                when_Fp16Ops_l182_1;
  wire       [15:0]   _zz_when_Fp16Ops_l76_16;
  wire       [15:0]   _zz_when_Fp16Ops_l76_17;
  reg        [15:0]   _zz_mul_result_0;
  wire                _zz_mul_result_0_1;
  wire                _zz_when_Fp16Ops_l78_32;
  wire                _zz_when_Fp16Ops_l78_33;
  wire                _zz_when_Fp16Ops_l78_34;
  wire                _zz_when_Fp16Ops_l78_35;
  wire                when_Fp16Ops_l76_8;
  wire       [21:0]   _zz_when_Fp16Ops_l108_8;
  wire                when_Fp16Ops_l108_8;
  reg        [9:0]    _zz_when_Fp16Ops_l121_24;
  reg                 _zz_when_Fp16Ops_l121_25;
  wire       [10:0]   _zz_when_Fp16Ops_l121_26;
  wire                when_Fp16Ops_l121_8;
  wire       [7:0]    _zz_when_Fp16Ops_l128_8;
  reg        [9:0]    _zz_mul_result_0_2;
  wire                when_Fp16Ops_l128_8;
  wire                when_Fp16Ops_l130_8;
  wire                when_Fp16Ops_l78_8;
  wire                when_Fp16Ops_l80_8;
  wire                when_Fp16Ops_l82_8;
  wire       [15:0]   _zz_when_Fp16Ops_l184_2;
  wire       [15:0]   _zz_when_Fp16Ops_l186_3;
  reg        [15:0]   _zz_add_result_1;
  wire                _zz_when_Fp16Ops_l173_4;
  wire                _zz_when_Fp16Ops_l173_5;
  wire       [4:0]    _zz_when_Fp16Ops_l213_8;
  wire       [4:0]    _zz_when_Fp16Ops_l213_9;
  wire                when_Fp16Ops_l184_2;
  wire                when_Fp16Ops_l186_2;
  wire                when_Fp16Ops_l178_2;
  wire                when_Fp16Ops_l180_2;
  wire                when_Fp16Ops_l170_2;
  wire                when_Fp16Ops_l173_2;
  wire       [10:0]   _zz_when_Fp16Ops_l224_8;
  wire       [10:0]   _zz_when_Fp16Ops_l224_9;
  wire                _zz_when_Fp16Ops_l224_10;
  wire                _zz_when_Fp16Ops_l224_11;
  wire       [4:0]    _zz_when_Fp16Ops_l213_10;
  wire       [4:0]    _zz_when_Fp16Ops_l213_11;
  wire       [12:0]   _zz_when_Fp16Ops_l232_6;
  reg        [12:0]   _zz_when_Fp16Ops_l232_7;
  wire                when_Fp16Ops_l213_2;
  wire                when_Fp16Ops_l224_2;
  reg        [13:0]   _zz_when_Fp16Ops_l232_8;
  wire                when_Fp16Ops_l232_2;
  reg        [3:0]    switch_Fp16Ops_l272_2;
  wire                when_Fp16Ops_l244_2;
  wire                when_Fp16Ops_l245_2;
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
  reg        [13:0]   _zz_when_Fp16Ops_l298_4;
  wire       [10:0]   _zz_when_Fp16Ops_l298_5;
  wire                when_Fp16Ops_l298_2;
  wire       [7:0]    _zz_when_Fp16Ops_l304_2;
  reg        [9:0]    _zz_add_result_1_1;
  wire                when_Fp16Ops_l304_2;
  wire                when_Fp16Ops_l306_2;
  wire                when_Fp16Ops_l172_2;
  wire                when_Fp16Ops_l182_2;
  wire       [15:0]   _zz_when_Fp16Ops_l186_4;
  wire       [15:0]   _zz_when_Fp16Ops_l184_3;
  wire       [15:0]   _zz_when_Fp16Ops_l186_5;
  reg        [15:0]   _zz_sub_result_1;
  wire                _zz_when_Fp16Ops_l173_6;
  wire                _zz_when_Fp16Ops_l173_7;
  wire       [4:0]    _zz_when_Fp16Ops_l213_12;
  wire       [4:0]    _zz_when_Fp16Ops_l213_13;
  wire                when_Fp16Ops_l184_3;
  wire                when_Fp16Ops_l186_3;
  wire                when_Fp16Ops_l178_3;
  wire                when_Fp16Ops_l180_3;
  wire                when_Fp16Ops_l170_3;
  wire                when_Fp16Ops_l173_3;
  wire       [10:0]   _zz_when_Fp16Ops_l224_12;
  wire       [10:0]   _zz_when_Fp16Ops_l224_13;
  wire                _zz_when_Fp16Ops_l224_14;
  wire                _zz_when_Fp16Ops_l224_15;
  wire       [4:0]    _zz_when_Fp16Ops_l213_14;
  wire       [4:0]    _zz_when_Fp16Ops_l213_15;
  wire       [12:0]   _zz_when_Fp16Ops_l232_9;
  reg        [12:0]   _zz_when_Fp16Ops_l232_10;
  wire                when_Fp16Ops_l213_3;
  wire                when_Fp16Ops_l224_3;
  reg        [13:0]   _zz_when_Fp16Ops_l232_11;
  wire                when_Fp16Ops_l232_3;
  reg        [3:0]    switch_Fp16Ops_l272_3;
  wire                when_Fp16Ops_l244_3;
  wire                when_Fp16Ops_l245_3;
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
  reg        [13:0]   _zz_when_Fp16Ops_l298_6;
  wire       [10:0]   _zz_when_Fp16Ops_l298_7;
  wire                when_Fp16Ops_l298_3;
  wire       [7:0]    _zz_when_Fp16Ops_l304_3;
  reg        [9:0]    _zz_sub_result_1_1;
  wire                when_Fp16Ops_l304_3;
  wire                when_Fp16Ops_l306_3;
  wire                when_Fp16Ops_l172_3;
  wire                when_Fp16Ops_l182_3;
  wire       [15:0]   _zz_when_Fp16Ops_l76_18;
  wire       [15:0]   _zz_when_Fp16Ops_l76_19;
  reg        [15:0]   _zz_mul_result_1;
  wire                _zz_mul_result_1_1;
  wire                _zz_when_Fp16Ops_l78_36;
  wire                _zz_when_Fp16Ops_l78_37;
  wire                _zz_when_Fp16Ops_l78_38;
  wire                _zz_when_Fp16Ops_l78_39;
  wire                when_Fp16Ops_l76_9;
  wire       [21:0]   _zz_when_Fp16Ops_l108_9;
  wire                when_Fp16Ops_l108_9;
  reg        [9:0]    _zz_when_Fp16Ops_l121_27;
  reg                 _zz_when_Fp16Ops_l121_28;
  wire       [10:0]   _zz_when_Fp16Ops_l121_29;
  wire                when_Fp16Ops_l121_9;
  wire       [7:0]    _zz_when_Fp16Ops_l128_9;
  reg        [9:0]    _zz_mul_result_1_2;
  wire                when_Fp16Ops_l128_9;
  wire                when_Fp16Ops_l130_9;
  wire                when_Fp16Ops_l78_9;
  wire                when_Fp16Ops_l80_9;
  wire                when_Fp16Ops_l82_9;
  wire       [15:0]   _zz_when_Fp16Ops_l184_4;
  wire       [15:0]   _zz_when_Fp16Ops_l186_6;
  reg        [15:0]   _zz_add_result_2;
  wire                _zz_when_Fp16Ops_l173_8;
  wire                _zz_when_Fp16Ops_l173_9;
  wire       [4:0]    _zz_when_Fp16Ops_l213_16;
  wire       [4:0]    _zz_when_Fp16Ops_l213_17;
  wire                when_Fp16Ops_l184_4;
  wire                when_Fp16Ops_l186_4;
  wire                when_Fp16Ops_l178_4;
  wire                when_Fp16Ops_l180_4;
  wire                when_Fp16Ops_l170_4;
  wire                when_Fp16Ops_l173_4;
  wire       [10:0]   _zz_when_Fp16Ops_l224_16;
  wire       [10:0]   _zz_when_Fp16Ops_l224_17;
  wire                _zz_when_Fp16Ops_l224_18;
  wire                _zz_when_Fp16Ops_l224_19;
  wire       [4:0]    _zz_when_Fp16Ops_l213_18;
  wire       [4:0]    _zz_when_Fp16Ops_l213_19;
  wire       [12:0]   _zz_when_Fp16Ops_l232_12;
  reg        [12:0]   _zz_when_Fp16Ops_l232_13;
  wire                when_Fp16Ops_l213_4;
  wire                when_Fp16Ops_l224_4;
  reg        [13:0]   _zz_when_Fp16Ops_l232_14;
  wire                when_Fp16Ops_l232_4;
  reg        [3:0]    switch_Fp16Ops_l272_4;
  wire                when_Fp16Ops_l244_4;
  wire                when_Fp16Ops_l245_4;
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
  reg        [13:0]   _zz_when_Fp16Ops_l298_8;
  wire       [10:0]   _zz_when_Fp16Ops_l298_9;
  wire                when_Fp16Ops_l298_4;
  wire       [7:0]    _zz_when_Fp16Ops_l304_4;
  reg        [9:0]    _zz_add_result_2_1;
  wire                when_Fp16Ops_l304_4;
  wire                when_Fp16Ops_l306_4;
  wire                when_Fp16Ops_l172_4;
  wire                when_Fp16Ops_l182_4;
  wire       [15:0]   _zz_when_Fp16Ops_l186_7;
  wire       [15:0]   _zz_when_Fp16Ops_l184_5;
  wire       [15:0]   _zz_when_Fp16Ops_l186_8;
  reg        [15:0]   _zz_sub_result_2;
  wire                _zz_when_Fp16Ops_l173_10;
  wire                _zz_when_Fp16Ops_l173_11;
  wire       [4:0]    _zz_when_Fp16Ops_l213_20;
  wire       [4:0]    _zz_when_Fp16Ops_l213_21;
  wire                when_Fp16Ops_l184_5;
  wire                when_Fp16Ops_l186_5;
  wire                when_Fp16Ops_l178_5;
  wire                when_Fp16Ops_l180_5;
  wire                when_Fp16Ops_l170_5;
  wire                when_Fp16Ops_l173_5;
  wire       [10:0]   _zz_when_Fp16Ops_l224_20;
  wire       [10:0]   _zz_when_Fp16Ops_l224_21;
  wire                _zz_when_Fp16Ops_l224_22;
  wire                _zz_when_Fp16Ops_l224_23;
  wire       [4:0]    _zz_when_Fp16Ops_l213_22;
  wire       [4:0]    _zz_when_Fp16Ops_l213_23;
  wire       [12:0]   _zz_when_Fp16Ops_l232_15;
  reg        [12:0]   _zz_when_Fp16Ops_l232_16;
  wire                when_Fp16Ops_l213_5;
  wire                when_Fp16Ops_l224_5;
  reg        [13:0]   _zz_when_Fp16Ops_l232_17;
  wire                when_Fp16Ops_l232_5;
  reg        [3:0]    switch_Fp16Ops_l272_5;
  wire                when_Fp16Ops_l244_5;
  wire                when_Fp16Ops_l245_5;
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
  reg        [13:0]   _zz_when_Fp16Ops_l298_10;
  wire       [10:0]   _zz_when_Fp16Ops_l298_11;
  wire                when_Fp16Ops_l298_5;
  wire       [7:0]    _zz_when_Fp16Ops_l304_5;
  reg        [9:0]    _zz_sub_result_2_1;
  wire                when_Fp16Ops_l304_5;
  wire                when_Fp16Ops_l306_5;
  wire                when_Fp16Ops_l172_5;
  wire                when_Fp16Ops_l182_5;
  wire       [15:0]   _zz_when_Fp16Ops_l76_20;
  wire       [15:0]   _zz_when_Fp16Ops_l76_21;
  reg        [15:0]   _zz_mul_result_2;
  wire                _zz_mul_result_2_1;
  wire                _zz_when_Fp16Ops_l78_40;
  wire                _zz_when_Fp16Ops_l78_41;
  wire                _zz_when_Fp16Ops_l78_42;
  wire                _zz_when_Fp16Ops_l78_43;
  wire                when_Fp16Ops_l76_10;
  wire       [21:0]   _zz_when_Fp16Ops_l108_10;
  wire                when_Fp16Ops_l108_10;
  reg        [9:0]    _zz_when_Fp16Ops_l121_30;
  reg                 _zz_when_Fp16Ops_l121_31;
  wire       [10:0]   _zz_when_Fp16Ops_l121_32;
  wire                when_Fp16Ops_l121_10;
  wire       [7:0]    _zz_when_Fp16Ops_l128_10;
  reg        [9:0]    _zz_mul_result_2_2;
  wire                when_Fp16Ops_l128_10;
  wire                when_Fp16Ops_l130_10;
  wire                when_Fp16Ops_l78_10;
  wire                when_Fp16Ops_l80_10;
  wire                when_Fp16Ops_l82_10;
  wire       [15:0]   _zz_when_Fp16Ops_l184_6;
  wire       [15:0]   _zz_when_Fp16Ops_l186_9;
  reg        [15:0]   _zz_add_result_3;
  wire                _zz_when_Fp16Ops_l173_12;
  wire                _zz_when_Fp16Ops_l173_13;
  wire       [4:0]    _zz_when_Fp16Ops_l213_24;
  wire       [4:0]    _zz_when_Fp16Ops_l213_25;
  wire                when_Fp16Ops_l184_6;
  wire                when_Fp16Ops_l186_6;
  wire                when_Fp16Ops_l178_6;
  wire                when_Fp16Ops_l180_6;
  wire                when_Fp16Ops_l170_6;
  wire                when_Fp16Ops_l173_6;
  wire       [10:0]   _zz_when_Fp16Ops_l224_24;
  wire       [10:0]   _zz_when_Fp16Ops_l224_25;
  wire                _zz_when_Fp16Ops_l224_26;
  wire                _zz_when_Fp16Ops_l224_27;
  wire       [4:0]    _zz_when_Fp16Ops_l213_26;
  wire       [4:0]    _zz_when_Fp16Ops_l213_27;
  wire       [12:0]   _zz_when_Fp16Ops_l232_18;
  reg        [12:0]   _zz_when_Fp16Ops_l232_19;
  wire                when_Fp16Ops_l213_6;
  wire                when_Fp16Ops_l224_6;
  reg        [13:0]   _zz_when_Fp16Ops_l232_20;
  wire                when_Fp16Ops_l232_6;
  reg        [3:0]    switch_Fp16Ops_l272_6;
  wire                when_Fp16Ops_l244_6;
  wire                when_Fp16Ops_l245_6;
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
  reg        [13:0]   _zz_when_Fp16Ops_l298_12;
  wire       [10:0]   _zz_when_Fp16Ops_l298_13;
  wire                when_Fp16Ops_l298_6;
  wire       [7:0]    _zz_when_Fp16Ops_l304_6;
  reg        [9:0]    _zz_add_result_3_1;
  wire                when_Fp16Ops_l304_6;
  wire                when_Fp16Ops_l306_6;
  wire                when_Fp16Ops_l172_6;
  wire                when_Fp16Ops_l182_6;
  wire       [15:0]   _zz_when_Fp16Ops_l186_10;
  wire       [15:0]   _zz_when_Fp16Ops_l184_7;
  wire       [15:0]   _zz_when_Fp16Ops_l186_11;
  reg        [15:0]   _zz_sub_result_3;
  wire                _zz_when_Fp16Ops_l173_14;
  wire                _zz_when_Fp16Ops_l173_15;
  wire       [4:0]    _zz_when_Fp16Ops_l213_28;
  wire       [4:0]    _zz_when_Fp16Ops_l213_29;
  wire                when_Fp16Ops_l184_7;
  wire                when_Fp16Ops_l186_7;
  wire                when_Fp16Ops_l178_7;
  wire                when_Fp16Ops_l180_7;
  wire                when_Fp16Ops_l170_7;
  wire                when_Fp16Ops_l173_7;
  wire       [10:0]   _zz_when_Fp16Ops_l224_28;
  wire       [10:0]   _zz_when_Fp16Ops_l224_29;
  wire                _zz_when_Fp16Ops_l224_30;
  wire                _zz_when_Fp16Ops_l224_31;
  wire       [4:0]    _zz_when_Fp16Ops_l213_30;
  wire       [4:0]    _zz_when_Fp16Ops_l213_31;
  wire       [12:0]   _zz_when_Fp16Ops_l232_21;
  reg        [12:0]   _zz_when_Fp16Ops_l232_22;
  wire                when_Fp16Ops_l213_7;
  wire                when_Fp16Ops_l224_7;
  reg        [13:0]   _zz_when_Fp16Ops_l232_23;
  wire                when_Fp16Ops_l232_7;
  reg        [3:0]    switch_Fp16Ops_l272_7;
  wire                when_Fp16Ops_l244_7;
  wire                when_Fp16Ops_l245_7;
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
  reg        [13:0]   _zz_when_Fp16Ops_l298_14;
  wire       [10:0]   _zz_when_Fp16Ops_l298_15;
  wire                when_Fp16Ops_l298_7;
  wire       [7:0]    _zz_when_Fp16Ops_l304_7;
  reg        [9:0]    _zz_sub_result_3_1;
  wire                when_Fp16Ops_l304_7;
  wire                when_Fp16Ops_l306_7;
  wire                when_Fp16Ops_l172_7;
  wire                when_Fp16Ops_l182_7;
  wire       [15:0]   _zz_when_Fp16Ops_l76_22;
  wire       [15:0]   _zz_when_Fp16Ops_l76_23;
  reg        [15:0]   _zz_mul_result_3;
  wire                _zz_mul_result_3_1;
  wire                _zz_when_Fp16Ops_l78_44;
  wire                _zz_when_Fp16Ops_l78_45;
  wire                _zz_when_Fp16Ops_l78_46;
  wire                _zz_when_Fp16Ops_l78_47;
  wire                when_Fp16Ops_l76_11;
  wire       [21:0]   _zz_when_Fp16Ops_l108_11;
  wire                when_Fp16Ops_l108_11;
  reg        [9:0]    _zz_when_Fp16Ops_l121_33;
  reg                 _zz_when_Fp16Ops_l121_34;
  wire       [10:0]   _zz_when_Fp16Ops_l121_35;
  wire                when_Fp16Ops_l121_11;
  wire       [7:0]    _zz_when_Fp16Ops_l128_11;
  reg        [9:0]    _zz_mul_result_3_2;
  wire                when_Fp16Ops_l128_11;
  wire                when_Fp16Ops_l130_11;
  wire                when_Fp16Ops_l78_11;
  wire                when_Fp16Ops_l80_11;
  wire                when_Fp16Ops_l82_11;
  wire       [15:0]   _zz_when_Fp16Ops_l184_8;
  wire       [15:0]   _zz_when_Fp16Ops_l186_12;
  reg        [15:0]   _zz_add_result_4;
  wire                _zz_when_Fp16Ops_l173_16;
  wire                _zz_when_Fp16Ops_l173_17;
  wire       [4:0]    _zz_when_Fp16Ops_l213_32;
  wire       [4:0]    _zz_when_Fp16Ops_l213_33;
  wire                when_Fp16Ops_l184_8;
  wire                when_Fp16Ops_l186_8;
  wire                when_Fp16Ops_l178_8;
  wire                when_Fp16Ops_l180_8;
  wire                when_Fp16Ops_l170_8;
  wire                when_Fp16Ops_l173_8;
  wire       [10:0]   _zz_when_Fp16Ops_l224_32;
  wire       [10:0]   _zz_when_Fp16Ops_l224_33;
  wire                _zz_when_Fp16Ops_l224_34;
  wire                _zz_when_Fp16Ops_l224_35;
  wire       [4:0]    _zz_when_Fp16Ops_l213_34;
  wire       [4:0]    _zz_when_Fp16Ops_l213_35;
  wire       [12:0]   _zz_when_Fp16Ops_l232_24;
  reg        [12:0]   _zz_when_Fp16Ops_l232_25;
  wire                when_Fp16Ops_l213_8;
  wire                when_Fp16Ops_l224_8;
  reg        [13:0]   _zz_when_Fp16Ops_l232_26;
  wire                when_Fp16Ops_l232_8;
  reg        [3:0]    switch_Fp16Ops_l272_8;
  wire                when_Fp16Ops_l244_8;
  wire                when_Fp16Ops_l245_8;
  wire                when_Fp16Ops_l246_8;
  wire                when_Fp16Ops_l247_8;
  wire                when_Fp16Ops_l248_8;
  wire                when_Fp16Ops_l249_8;
  wire                when_Fp16Ops_l250_8;
  wire                when_Fp16Ops_l251_8;
  wire                when_Fp16Ops_l252_8;
  wire                when_Fp16Ops_l253_8;
  wire                when_Fp16Ops_l254_8;
  wire                when_Fp16Ops_l255_8;
  wire                when_Fp16Ops_l256_8;
  reg        [13:0]   _zz_when_Fp16Ops_l298_16;
  wire       [10:0]   _zz_when_Fp16Ops_l298_17;
  wire                when_Fp16Ops_l298_8;
  wire       [7:0]    _zz_when_Fp16Ops_l304_8;
  reg        [9:0]    _zz_add_result_4_1;
  wire                when_Fp16Ops_l304_8;
  wire                when_Fp16Ops_l306_8;
  wire                when_Fp16Ops_l172_8;
  wire                when_Fp16Ops_l182_8;
  wire       [15:0]   _zz_when_Fp16Ops_l186_13;
  wire       [15:0]   _zz_when_Fp16Ops_l184_9;
  wire       [15:0]   _zz_when_Fp16Ops_l186_14;
  reg        [15:0]   _zz_sub_result_4;
  wire                _zz_when_Fp16Ops_l173_18;
  wire                _zz_when_Fp16Ops_l173_19;
  wire       [4:0]    _zz_when_Fp16Ops_l213_36;
  wire       [4:0]    _zz_when_Fp16Ops_l213_37;
  wire                when_Fp16Ops_l184_9;
  wire                when_Fp16Ops_l186_9;
  wire                when_Fp16Ops_l178_9;
  wire                when_Fp16Ops_l180_9;
  wire                when_Fp16Ops_l170_9;
  wire                when_Fp16Ops_l173_9;
  wire       [10:0]   _zz_when_Fp16Ops_l224_36;
  wire       [10:0]   _zz_when_Fp16Ops_l224_37;
  wire                _zz_when_Fp16Ops_l224_38;
  wire                _zz_when_Fp16Ops_l224_39;
  wire       [4:0]    _zz_when_Fp16Ops_l213_38;
  wire       [4:0]    _zz_when_Fp16Ops_l213_39;
  wire       [12:0]   _zz_when_Fp16Ops_l232_27;
  reg        [12:0]   _zz_when_Fp16Ops_l232_28;
  wire                when_Fp16Ops_l213_9;
  wire                when_Fp16Ops_l224_9;
  reg        [13:0]   _zz_when_Fp16Ops_l232_29;
  wire                when_Fp16Ops_l232_9;
  reg        [3:0]    switch_Fp16Ops_l272_9;
  wire                when_Fp16Ops_l244_9;
  wire                when_Fp16Ops_l245_9;
  wire                when_Fp16Ops_l246_9;
  wire                when_Fp16Ops_l247_9;
  wire                when_Fp16Ops_l248_9;
  wire                when_Fp16Ops_l249_9;
  wire                when_Fp16Ops_l250_9;
  wire                when_Fp16Ops_l251_9;
  wire                when_Fp16Ops_l252_9;
  wire                when_Fp16Ops_l253_9;
  wire                when_Fp16Ops_l254_9;
  wire                when_Fp16Ops_l255_9;
  wire                when_Fp16Ops_l256_9;
  reg        [13:0]   _zz_when_Fp16Ops_l298_18;
  wire       [10:0]   _zz_when_Fp16Ops_l298_19;
  wire                when_Fp16Ops_l298_9;
  wire       [7:0]    _zz_when_Fp16Ops_l304_9;
  reg        [9:0]    _zz_sub_result_4_1;
  wire                when_Fp16Ops_l304_9;
  wire                when_Fp16Ops_l306_9;
  wire                when_Fp16Ops_l172_9;
  wire                when_Fp16Ops_l182_9;
  wire       [15:0]   _zz_when_Fp16Ops_l76_24;
  wire       [15:0]   _zz_when_Fp16Ops_l76_25;
  reg        [15:0]   _zz_mul_result_4;
  wire                _zz_mul_result_4_1;
  wire                _zz_when_Fp16Ops_l78_48;
  wire                _zz_when_Fp16Ops_l78_49;
  wire                _zz_when_Fp16Ops_l78_50;
  wire                _zz_when_Fp16Ops_l78_51;
  wire                when_Fp16Ops_l76_12;
  wire       [21:0]   _zz_when_Fp16Ops_l108_12;
  wire                when_Fp16Ops_l108_12;
  reg        [9:0]    _zz_when_Fp16Ops_l121_36;
  reg                 _zz_when_Fp16Ops_l121_37;
  wire       [10:0]   _zz_when_Fp16Ops_l121_38;
  wire                when_Fp16Ops_l121_12;
  wire       [7:0]    _zz_when_Fp16Ops_l128_12;
  reg        [9:0]    _zz_mul_result_4_2;
  wire                when_Fp16Ops_l128_12;
  wire                when_Fp16Ops_l130_12;
  wire                when_Fp16Ops_l78_12;
  wire                when_Fp16Ops_l80_12;
  wire                when_Fp16Ops_l82_12;
  wire       [15:0]   _zz_when_Fp16Ops_l184_10;
  wire       [15:0]   _zz_when_Fp16Ops_l186_15;
  reg        [15:0]   _zz_add_result_5;
  wire                _zz_when_Fp16Ops_l173_20;
  wire                _zz_when_Fp16Ops_l173_21;
  wire       [4:0]    _zz_when_Fp16Ops_l213_40;
  wire       [4:0]    _zz_when_Fp16Ops_l213_41;
  wire                when_Fp16Ops_l184_10;
  wire                when_Fp16Ops_l186_10;
  wire                when_Fp16Ops_l178_10;
  wire                when_Fp16Ops_l180_10;
  wire                when_Fp16Ops_l170_10;
  wire                when_Fp16Ops_l173_10;
  wire       [10:0]   _zz_when_Fp16Ops_l224_40;
  wire       [10:0]   _zz_when_Fp16Ops_l224_41;
  wire                _zz_when_Fp16Ops_l224_42;
  wire                _zz_when_Fp16Ops_l224_43;
  wire       [4:0]    _zz_when_Fp16Ops_l213_42;
  wire       [4:0]    _zz_when_Fp16Ops_l213_43;
  wire       [12:0]   _zz_when_Fp16Ops_l232_30;
  reg        [12:0]   _zz_when_Fp16Ops_l232_31;
  wire                when_Fp16Ops_l213_10;
  wire                when_Fp16Ops_l224_10;
  reg        [13:0]   _zz_when_Fp16Ops_l232_32;
  wire                when_Fp16Ops_l232_10;
  reg        [3:0]    switch_Fp16Ops_l272_10;
  wire                when_Fp16Ops_l244_10;
  wire                when_Fp16Ops_l245_10;
  wire                when_Fp16Ops_l246_10;
  wire                when_Fp16Ops_l247_10;
  wire                when_Fp16Ops_l248_10;
  wire                when_Fp16Ops_l249_10;
  wire                when_Fp16Ops_l250_10;
  wire                when_Fp16Ops_l251_10;
  wire                when_Fp16Ops_l252_10;
  wire                when_Fp16Ops_l253_10;
  wire                when_Fp16Ops_l254_10;
  wire                when_Fp16Ops_l255_10;
  wire                when_Fp16Ops_l256_10;
  reg        [13:0]   _zz_when_Fp16Ops_l298_20;
  wire       [10:0]   _zz_when_Fp16Ops_l298_21;
  wire                when_Fp16Ops_l298_10;
  wire       [7:0]    _zz_when_Fp16Ops_l304_10;
  reg        [9:0]    _zz_add_result_5_1;
  wire                when_Fp16Ops_l304_10;
  wire                when_Fp16Ops_l306_10;
  wire                when_Fp16Ops_l172_10;
  wire                when_Fp16Ops_l182_10;
  wire       [15:0]   _zz_when_Fp16Ops_l186_16;
  wire       [15:0]   _zz_when_Fp16Ops_l184_11;
  wire       [15:0]   _zz_when_Fp16Ops_l186_17;
  reg        [15:0]   _zz_sub_result_5;
  wire                _zz_when_Fp16Ops_l173_22;
  wire                _zz_when_Fp16Ops_l173_23;
  wire       [4:0]    _zz_when_Fp16Ops_l213_44;
  wire       [4:0]    _zz_when_Fp16Ops_l213_45;
  wire                when_Fp16Ops_l184_11;
  wire                when_Fp16Ops_l186_11;
  wire                when_Fp16Ops_l178_11;
  wire                when_Fp16Ops_l180_11;
  wire                when_Fp16Ops_l170_11;
  wire                when_Fp16Ops_l173_11;
  wire       [10:0]   _zz_when_Fp16Ops_l224_44;
  wire       [10:0]   _zz_when_Fp16Ops_l224_45;
  wire                _zz_when_Fp16Ops_l224_46;
  wire                _zz_when_Fp16Ops_l224_47;
  wire       [4:0]    _zz_when_Fp16Ops_l213_46;
  wire       [4:0]    _zz_when_Fp16Ops_l213_47;
  wire       [12:0]   _zz_when_Fp16Ops_l232_33;
  reg        [12:0]   _zz_when_Fp16Ops_l232_34;
  wire                when_Fp16Ops_l213_11;
  wire                when_Fp16Ops_l224_11;
  reg        [13:0]   _zz_when_Fp16Ops_l232_35;
  wire                when_Fp16Ops_l232_11;
  reg        [3:0]    switch_Fp16Ops_l272_11;
  wire                when_Fp16Ops_l244_11;
  wire                when_Fp16Ops_l245_11;
  wire                when_Fp16Ops_l246_11;
  wire                when_Fp16Ops_l247_11;
  wire                when_Fp16Ops_l248_11;
  wire                when_Fp16Ops_l249_11;
  wire                when_Fp16Ops_l250_11;
  wire                when_Fp16Ops_l251_11;
  wire                when_Fp16Ops_l252_11;
  wire                when_Fp16Ops_l253_11;
  wire                when_Fp16Ops_l254_11;
  wire                when_Fp16Ops_l255_11;
  wire                when_Fp16Ops_l256_11;
  reg        [13:0]   _zz_when_Fp16Ops_l298_22;
  wire       [10:0]   _zz_when_Fp16Ops_l298_23;
  wire                when_Fp16Ops_l298_11;
  wire       [7:0]    _zz_when_Fp16Ops_l304_11;
  reg        [9:0]    _zz_sub_result_5_1;
  wire                when_Fp16Ops_l304_11;
  wire                when_Fp16Ops_l306_11;
  wire                when_Fp16Ops_l172_11;
  wire                when_Fp16Ops_l182_11;
  wire       [15:0]   _zz_when_Fp16Ops_l76_26;
  wire       [15:0]   _zz_when_Fp16Ops_l76_27;
  reg        [15:0]   _zz_mul_result_5;
  wire                _zz_mul_result_5_1;
  wire                _zz_when_Fp16Ops_l78_52;
  wire                _zz_when_Fp16Ops_l78_53;
  wire                _zz_when_Fp16Ops_l78_54;
  wire                _zz_when_Fp16Ops_l78_55;
  wire                when_Fp16Ops_l76_13;
  wire       [21:0]   _zz_when_Fp16Ops_l108_13;
  wire                when_Fp16Ops_l108_13;
  reg        [9:0]    _zz_when_Fp16Ops_l121_39;
  reg                 _zz_when_Fp16Ops_l121_40;
  wire       [10:0]   _zz_when_Fp16Ops_l121_41;
  wire                when_Fp16Ops_l121_13;
  wire       [7:0]    _zz_when_Fp16Ops_l128_13;
  reg        [9:0]    _zz_mul_result_5_2;
  wire                when_Fp16Ops_l128_13;
  wire                when_Fp16Ops_l130_13;
  wire                when_Fp16Ops_l78_13;
  wire                when_Fp16Ops_l80_13;
  wire                when_Fp16Ops_l82_13;
  wire       [15:0]   _zz_when_Fp16Ops_l184_12;
  wire       [15:0]   _zz_when_Fp16Ops_l186_18;
  reg        [15:0]   _zz_add_result_6;
  wire                _zz_when_Fp16Ops_l173_24;
  wire                _zz_when_Fp16Ops_l173_25;
  wire       [4:0]    _zz_when_Fp16Ops_l213_48;
  wire       [4:0]    _zz_when_Fp16Ops_l213_49;
  wire                when_Fp16Ops_l184_12;
  wire                when_Fp16Ops_l186_12;
  wire                when_Fp16Ops_l178_12;
  wire                when_Fp16Ops_l180_12;
  wire                when_Fp16Ops_l170_12;
  wire                when_Fp16Ops_l173_12;
  wire       [10:0]   _zz_when_Fp16Ops_l224_48;
  wire       [10:0]   _zz_when_Fp16Ops_l224_49;
  wire                _zz_when_Fp16Ops_l224_50;
  wire                _zz_when_Fp16Ops_l224_51;
  wire       [4:0]    _zz_when_Fp16Ops_l213_50;
  wire       [4:0]    _zz_when_Fp16Ops_l213_51;
  wire       [12:0]   _zz_when_Fp16Ops_l232_36;
  reg        [12:0]   _zz_when_Fp16Ops_l232_37;
  wire                when_Fp16Ops_l213_12;
  wire                when_Fp16Ops_l224_12;
  reg        [13:0]   _zz_when_Fp16Ops_l232_38;
  wire                when_Fp16Ops_l232_12;
  reg        [3:0]    switch_Fp16Ops_l272_12;
  wire                when_Fp16Ops_l244_12;
  wire                when_Fp16Ops_l245_12;
  wire                when_Fp16Ops_l246_12;
  wire                when_Fp16Ops_l247_12;
  wire                when_Fp16Ops_l248_12;
  wire                when_Fp16Ops_l249_12;
  wire                when_Fp16Ops_l250_12;
  wire                when_Fp16Ops_l251_12;
  wire                when_Fp16Ops_l252_12;
  wire                when_Fp16Ops_l253_12;
  wire                when_Fp16Ops_l254_12;
  wire                when_Fp16Ops_l255_12;
  wire                when_Fp16Ops_l256_12;
  reg        [13:0]   _zz_when_Fp16Ops_l298_24;
  wire       [10:0]   _zz_when_Fp16Ops_l298_25;
  wire                when_Fp16Ops_l298_12;
  wire       [7:0]    _zz_when_Fp16Ops_l304_12;
  reg        [9:0]    _zz_add_result_6_1;
  wire                when_Fp16Ops_l304_12;
  wire                when_Fp16Ops_l306_12;
  wire                when_Fp16Ops_l172_12;
  wire                when_Fp16Ops_l182_12;
  wire       [15:0]   _zz_when_Fp16Ops_l186_19;
  wire       [15:0]   _zz_when_Fp16Ops_l184_13;
  wire       [15:0]   _zz_when_Fp16Ops_l186_20;
  reg        [15:0]   _zz_sub_result_6;
  wire                _zz_when_Fp16Ops_l173_26;
  wire                _zz_when_Fp16Ops_l173_27;
  wire       [4:0]    _zz_when_Fp16Ops_l213_52;
  wire       [4:0]    _zz_when_Fp16Ops_l213_53;
  wire                when_Fp16Ops_l184_13;
  wire                when_Fp16Ops_l186_13;
  wire                when_Fp16Ops_l178_13;
  wire                when_Fp16Ops_l180_13;
  wire                when_Fp16Ops_l170_13;
  wire                when_Fp16Ops_l173_13;
  wire       [10:0]   _zz_when_Fp16Ops_l224_52;
  wire       [10:0]   _zz_when_Fp16Ops_l224_53;
  wire                _zz_when_Fp16Ops_l224_54;
  wire                _zz_when_Fp16Ops_l224_55;
  wire       [4:0]    _zz_when_Fp16Ops_l213_54;
  wire       [4:0]    _zz_when_Fp16Ops_l213_55;
  wire       [12:0]   _zz_when_Fp16Ops_l232_39;
  reg        [12:0]   _zz_when_Fp16Ops_l232_40;
  wire                when_Fp16Ops_l213_13;
  wire                when_Fp16Ops_l224_13;
  reg        [13:0]   _zz_when_Fp16Ops_l232_41;
  wire                when_Fp16Ops_l232_13;
  reg        [3:0]    switch_Fp16Ops_l272_13;
  wire                when_Fp16Ops_l244_13;
  wire                when_Fp16Ops_l245_13;
  wire                when_Fp16Ops_l246_13;
  wire                when_Fp16Ops_l247_13;
  wire                when_Fp16Ops_l248_13;
  wire                when_Fp16Ops_l249_13;
  wire                when_Fp16Ops_l250_13;
  wire                when_Fp16Ops_l251_13;
  wire                when_Fp16Ops_l252_13;
  wire                when_Fp16Ops_l253_13;
  wire                when_Fp16Ops_l254_13;
  wire                when_Fp16Ops_l255_13;
  wire                when_Fp16Ops_l256_13;
  reg        [13:0]   _zz_when_Fp16Ops_l298_26;
  wire       [10:0]   _zz_when_Fp16Ops_l298_27;
  wire                when_Fp16Ops_l298_13;
  wire       [7:0]    _zz_when_Fp16Ops_l304_13;
  reg        [9:0]    _zz_sub_result_6_1;
  wire                when_Fp16Ops_l304_13;
  wire                when_Fp16Ops_l306_13;
  wire                when_Fp16Ops_l172_13;
  wire                when_Fp16Ops_l182_13;
  wire       [15:0]   _zz_when_Fp16Ops_l76_28;
  wire       [15:0]   _zz_when_Fp16Ops_l76_29;
  reg        [15:0]   _zz_mul_result_6;
  wire                _zz_mul_result_6_1;
  wire                _zz_when_Fp16Ops_l78_56;
  wire                _zz_when_Fp16Ops_l78_57;
  wire                _zz_when_Fp16Ops_l78_58;
  wire                _zz_when_Fp16Ops_l78_59;
  wire                when_Fp16Ops_l76_14;
  wire       [21:0]   _zz_when_Fp16Ops_l108_14;
  wire                when_Fp16Ops_l108_14;
  reg        [9:0]    _zz_when_Fp16Ops_l121_42;
  reg                 _zz_when_Fp16Ops_l121_43;
  wire       [10:0]   _zz_when_Fp16Ops_l121_44;
  wire                when_Fp16Ops_l121_14;
  wire       [7:0]    _zz_when_Fp16Ops_l128_14;
  reg        [9:0]    _zz_mul_result_6_2;
  wire                when_Fp16Ops_l128_14;
  wire                when_Fp16Ops_l130_14;
  wire                when_Fp16Ops_l78_14;
  wire                when_Fp16Ops_l80_14;
  wire                when_Fp16Ops_l82_14;
  wire       [15:0]   _zz_when_Fp16Ops_l184_14;
  wire       [15:0]   _zz_when_Fp16Ops_l186_21;
  reg        [15:0]   _zz_add_result_7;
  wire                _zz_when_Fp16Ops_l173_28;
  wire                _zz_when_Fp16Ops_l173_29;
  wire       [4:0]    _zz_when_Fp16Ops_l213_56;
  wire       [4:0]    _zz_when_Fp16Ops_l213_57;
  wire                when_Fp16Ops_l184_14;
  wire                when_Fp16Ops_l186_14;
  wire                when_Fp16Ops_l178_14;
  wire                when_Fp16Ops_l180_14;
  wire                when_Fp16Ops_l170_14;
  wire                when_Fp16Ops_l173_14;
  wire       [10:0]   _zz_when_Fp16Ops_l224_56;
  wire       [10:0]   _zz_when_Fp16Ops_l224_57;
  wire                _zz_when_Fp16Ops_l224_58;
  wire                _zz_when_Fp16Ops_l224_59;
  wire       [4:0]    _zz_when_Fp16Ops_l213_58;
  wire       [4:0]    _zz_when_Fp16Ops_l213_59;
  wire       [12:0]   _zz_when_Fp16Ops_l232_42;
  reg        [12:0]   _zz_when_Fp16Ops_l232_43;
  wire                when_Fp16Ops_l213_14;
  wire                when_Fp16Ops_l224_14;
  reg        [13:0]   _zz_when_Fp16Ops_l232_44;
  wire                when_Fp16Ops_l232_14;
  reg        [3:0]    switch_Fp16Ops_l272_14;
  wire                when_Fp16Ops_l244_14;
  wire                when_Fp16Ops_l245_14;
  wire                when_Fp16Ops_l246_14;
  wire                when_Fp16Ops_l247_14;
  wire                when_Fp16Ops_l248_14;
  wire                when_Fp16Ops_l249_14;
  wire                when_Fp16Ops_l250_14;
  wire                when_Fp16Ops_l251_14;
  wire                when_Fp16Ops_l252_14;
  wire                when_Fp16Ops_l253_14;
  wire                when_Fp16Ops_l254_14;
  wire                when_Fp16Ops_l255_14;
  wire                when_Fp16Ops_l256_14;
  reg        [13:0]   _zz_when_Fp16Ops_l298_28;
  wire       [10:0]   _zz_when_Fp16Ops_l298_29;
  wire                when_Fp16Ops_l298_14;
  wire       [7:0]    _zz_when_Fp16Ops_l304_14;
  reg        [9:0]    _zz_add_result_7_1;
  wire                when_Fp16Ops_l304_14;
  wire                when_Fp16Ops_l306_14;
  wire                when_Fp16Ops_l172_14;
  wire                when_Fp16Ops_l182_14;
  wire       [15:0]   _zz_when_Fp16Ops_l186_22;
  wire       [15:0]   _zz_when_Fp16Ops_l184_15;
  wire       [15:0]   _zz_when_Fp16Ops_l186_23;
  reg        [15:0]   _zz_sub_result_7;
  wire                _zz_when_Fp16Ops_l173_30;
  wire                _zz_when_Fp16Ops_l173_31;
  wire       [4:0]    _zz_when_Fp16Ops_l213_60;
  wire       [4:0]    _zz_when_Fp16Ops_l213_61;
  wire                when_Fp16Ops_l184_15;
  wire                when_Fp16Ops_l186_15;
  wire                when_Fp16Ops_l178_15;
  wire                when_Fp16Ops_l180_15;
  wire                when_Fp16Ops_l170_15;
  wire                when_Fp16Ops_l173_15;
  wire       [10:0]   _zz_when_Fp16Ops_l224_60;
  wire       [10:0]   _zz_when_Fp16Ops_l224_61;
  wire                _zz_when_Fp16Ops_l224_62;
  wire                _zz_when_Fp16Ops_l224_63;
  wire       [4:0]    _zz_when_Fp16Ops_l213_62;
  wire       [4:0]    _zz_when_Fp16Ops_l213_63;
  wire       [12:0]   _zz_when_Fp16Ops_l232_45;
  reg        [12:0]   _zz_when_Fp16Ops_l232_46;
  wire                when_Fp16Ops_l213_15;
  wire                when_Fp16Ops_l224_15;
  reg        [13:0]   _zz_when_Fp16Ops_l232_47;
  wire                when_Fp16Ops_l232_15;
  reg        [3:0]    switch_Fp16Ops_l272_15;
  wire                when_Fp16Ops_l244_15;
  wire                when_Fp16Ops_l245_15;
  wire                when_Fp16Ops_l246_15;
  wire                when_Fp16Ops_l247_15;
  wire                when_Fp16Ops_l248_15;
  wire                when_Fp16Ops_l249_15;
  wire                when_Fp16Ops_l250_15;
  wire                when_Fp16Ops_l251_15;
  wire                when_Fp16Ops_l252_15;
  wire                when_Fp16Ops_l253_15;
  wire                when_Fp16Ops_l254_15;
  wire                when_Fp16Ops_l255_15;
  wire                when_Fp16Ops_l256_15;
  reg        [13:0]   _zz_when_Fp16Ops_l298_30;
  wire       [10:0]   _zz_when_Fp16Ops_l298_31;
  wire                when_Fp16Ops_l298_15;
  wire       [7:0]    _zz_when_Fp16Ops_l304_15;
  reg        [9:0]    _zz_sub_result_7_1;
  wire                when_Fp16Ops_l304_15;
  wire                when_Fp16Ops_l306_15;
  wire                when_Fp16Ops_l172_15;
  wire                when_Fp16Ops_l182_15;
  wire       [15:0]   _zz_when_Fp16Ops_l76_30;
  wire       [15:0]   _zz_when_Fp16Ops_l76_31;
  reg        [15:0]   _zz_mul_result_7;
  wire                _zz_mul_result_7_1;
  wire                _zz_when_Fp16Ops_l78_60;
  wire                _zz_when_Fp16Ops_l78_61;
  wire                _zz_when_Fp16Ops_l78_62;
  wire                _zz_when_Fp16Ops_l78_63;
  wire                when_Fp16Ops_l76_15;
  wire       [21:0]   _zz_when_Fp16Ops_l108_15;
  wire                when_Fp16Ops_l108_15;
  reg        [9:0]    _zz_when_Fp16Ops_l121_45;
  reg                 _zz_when_Fp16Ops_l121_46;
  wire       [10:0]   _zz_when_Fp16Ops_l121_47;
  wire                when_Fp16Ops_l121_15;
  wire       [7:0]    _zz_when_Fp16Ops_l128_15;
  reg        [9:0]    _zz_mul_result_7_2;
  wire                when_Fp16Ops_l128_15;
  wire                when_Fp16Ops_l130_15;
  wire                when_Fp16Ops_l78_15;
  wire                when_Fp16Ops_l80_15;
  wire                when_Fp16Ops_l82_15;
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
  `ifndef SYNTHESIS
  reg [31:0] state_1_string;
  `endif


  assign _zz__zz_when_Fp16Ops_l121_2 = {1'd0, _zz_when_Fp16Ops_l121};
  assign _zz__zz_when_Fp16Ops_l121_2_2 = _zz_when_Fp16Ops_l121_1;
  assign _zz__zz_when_Fp16Ops_l121_2_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_2_2};
  assign _zz__zz_when_Fp16Ops_l128 = ($signed(_zz__zz_when_Fp16Ops_l128_1) + $signed(_zz__zz_when_Fp16Ops_l128_9));
  assign _zz__zz_when_Fp16Ops_l128_1 = ($signed(_zz__zz_when_Fp16Ops_l128_2) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_2 = ($signed(_zz__zz_when_Fp16Ops_l128_3) + $signed(_zz__zz_when_Fp16Ops_l128_6));
  assign _zz__zz_when_Fp16Ops_l128_3 = _zz__zz_when_Fp16Ops_l128_4;
  assign _zz__zz_when_Fp16Ops_l128_5 = _zz_when_Fp16Ops_l76[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_4 = {3'd0, _zz__zz_when_Fp16Ops_l128_5};
  assign _zz__zz_when_Fp16Ops_l128_6 = _zz__zz_when_Fp16Ops_l128_7;
  assign _zz__zz_when_Fp16Ops_l128_8 = _zz_when_Fp16Ops_l76_1[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_7 = {3'd0, _zz__zz_when_Fp16Ops_l128_8};
  assign _zz__zz_when_Fp16Ops_l128_9 = _zz__zz_when_Fp16Ops_l128_10;
  assign _zz__zz_when_Fp16Ops_l128_11 = when_Fp16Ops_l108;
  assign _zz__zz_when_Fp16Ops_l128_10 = {7'd0, _zz__zz_when_Fp16Ops_l128_11};
  assign _zz__zz_when_Fp16Ops_l128_12 = _zz__zz_when_Fp16Ops_l128_13;
  assign _zz__zz_when_Fp16Ops_l128_14 = when_Fp16Ops_l121;
  assign _zz__zz_when_Fp16Ops_l128_13 = {7'd0, _zz__zz_when_Fp16Ops_l128_14};
  assign _zz__zz_scale_result_0 = _zz_when_Fp16Ops_l128[4 : 0];
  assign _zz__zz_when_Fp16Ops_l121_5 = {1'd0, _zz_when_Fp16Ops_l121_3};
  assign _zz__zz_when_Fp16Ops_l121_5_2 = _zz_when_Fp16Ops_l121_4;
  assign _zz__zz_when_Fp16Ops_l121_5_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_5_2};
  assign _zz__zz_when_Fp16Ops_l128_1_1 = ($signed(_zz__zz_when_Fp16Ops_l128_1_2) + $signed(_zz__zz_when_Fp16Ops_l128_1_10));
  assign _zz__zz_when_Fp16Ops_l128_1_2 = ($signed(_zz__zz_when_Fp16Ops_l128_1_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_1_3 = ($signed(_zz__zz_when_Fp16Ops_l128_1_4) + $signed(_zz__zz_when_Fp16Ops_l128_1_7));
  assign _zz__zz_when_Fp16Ops_l128_1_4 = _zz__zz_when_Fp16Ops_l128_1_5;
  assign _zz__zz_when_Fp16Ops_l128_1_6 = _zz_when_Fp16Ops_l76_2[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_1_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_1_6};
  assign _zz__zz_when_Fp16Ops_l128_1_7 = _zz__zz_when_Fp16Ops_l128_1_8;
  assign _zz__zz_when_Fp16Ops_l128_1_9 = _zz_when_Fp16Ops_l76_3[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_1_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_1_9};
  assign _zz__zz_when_Fp16Ops_l128_1_10 = _zz__zz_when_Fp16Ops_l128_1_11;
  assign _zz__zz_when_Fp16Ops_l128_1_12 = when_Fp16Ops_l108_1;
  assign _zz__zz_when_Fp16Ops_l128_1_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_1_12};
  assign _zz__zz_when_Fp16Ops_l128_1_13 = _zz__zz_when_Fp16Ops_l128_1_14;
  assign _zz__zz_when_Fp16Ops_l128_1_15 = when_Fp16Ops_l121_1;
  assign _zz__zz_when_Fp16Ops_l128_1_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_1_15};
  assign _zz__zz_scale_result_1 = _zz_when_Fp16Ops_l128_1[4 : 0];
  assign _zz__zz_when_Fp16Ops_l121_8 = {1'd0, _zz_when_Fp16Ops_l121_6};
  assign _zz__zz_when_Fp16Ops_l121_8_2 = _zz_when_Fp16Ops_l121_7;
  assign _zz__zz_when_Fp16Ops_l121_8_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_8_2};
  assign _zz__zz_when_Fp16Ops_l128_2_1 = ($signed(_zz__zz_when_Fp16Ops_l128_2_2) + $signed(_zz__zz_when_Fp16Ops_l128_2_10));
  assign _zz__zz_when_Fp16Ops_l128_2_2 = ($signed(_zz__zz_when_Fp16Ops_l128_2_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_2_3 = ($signed(_zz__zz_when_Fp16Ops_l128_2_4) + $signed(_zz__zz_when_Fp16Ops_l128_2_7));
  assign _zz__zz_when_Fp16Ops_l128_2_4 = _zz__zz_when_Fp16Ops_l128_2_5;
  assign _zz__zz_when_Fp16Ops_l128_2_6 = _zz_when_Fp16Ops_l76_4[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_2_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_2_6};
  assign _zz__zz_when_Fp16Ops_l128_2_7 = _zz__zz_when_Fp16Ops_l128_2_8;
  assign _zz__zz_when_Fp16Ops_l128_2_9 = _zz_when_Fp16Ops_l76_5[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_2_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_2_9};
  assign _zz__zz_when_Fp16Ops_l128_2_10 = _zz__zz_when_Fp16Ops_l128_2_11;
  assign _zz__zz_when_Fp16Ops_l128_2_12 = when_Fp16Ops_l108_2;
  assign _zz__zz_when_Fp16Ops_l128_2_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_2_12};
  assign _zz__zz_when_Fp16Ops_l128_2_13 = _zz__zz_when_Fp16Ops_l128_2_14;
  assign _zz__zz_when_Fp16Ops_l128_2_15 = when_Fp16Ops_l121_2;
  assign _zz__zz_when_Fp16Ops_l128_2_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_2_15};
  assign _zz__zz_scale_result_2 = _zz_when_Fp16Ops_l128_2[4 : 0];
  assign _zz__zz_when_Fp16Ops_l121_11 = {1'd0, _zz_when_Fp16Ops_l121_9};
  assign _zz__zz_when_Fp16Ops_l121_11_2 = _zz_when_Fp16Ops_l121_10;
  assign _zz__zz_when_Fp16Ops_l121_11_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_11_2};
  assign _zz__zz_when_Fp16Ops_l128_3_1 = ($signed(_zz__zz_when_Fp16Ops_l128_3_2) + $signed(_zz__zz_when_Fp16Ops_l128_3_10));
  assign _zz__zz_when_Fp16Ops_l128_3_2 = ($signed(_zz__zz_when_Fp16Ops_l128_3_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_3_3 = ($signed(_zz__zz_when_Fp16Ops_l128_3_4) + $signed(_zz__zz_when_Fp16Ops_l128_3_7));
  assign _zz__zz_when_Fp16Ops_l128_3_4 = _zz__zz_when_Fp16Ops_l128_3_5;
  assign _zz__zz_when_Fp16Ops_l128_3_6 = _zz_when_Fp16Ops_l76_6[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_3_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_3_6};
  assign _zz__zz_when_Fp16Ops_l128_3_7 = _zz__zz_when_Fp16Ops_l128_3_8;
  assign _zz__zz_when_Fp16Ops_l128_3_9 = _zz_when_Fp16Ops_l76_7[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_3_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_3_9};
  assign _zz__zz_when_Fp16Ops_l128_3_10 = _zz__zz_when_Fp16Ops_l128_3_11;
  assign _zz__zz_when_Fp16Ops_l128_3_12 = when_Fp16Ops_l108_3;
  assign _zz__zz_when_Fp16Ops_l128_3_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_3_12};
  assign _zz__zz_when_Fp16Ops_l128_3_13 = _zz__zz_when_Fp16Ops_l128_3_14;
  assign _zz__zz_when_Fp16Ops_l128_3_15 = when_Fp16Ops_l121_3;
  assign _zz__zz_when_Fp16Ops_l128_3_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_3_15};
  assign _zz__zz_scale_result_3 = _zz_when_Fp16Ops_l128_3[4 : 0];
  assign _zz__zz_when_Fp16Ops_l121_14 = {1'd0, _zz_when_Fp16Ops_l121_12};
  assign _zz__zz_when_Fp16Ops_l121_14_2 = _zz_when_Fp16Ops_l121_13;
  assign _zz__zz_when_Fp16Ops_l121_14_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_14_2};
  assign _zz__zz_when_Fp16Ops_l128_4_1 = ($signed(_zz__zz_when_Fp16Ops_l128_4_2) + $signed(_zz__zz_when_Fp16Ops_l128_4_10));
  assign _zz__zz_when_Fp16Ops_l128_4_2 = ($signed(_zz__zz_when_Fp16Ops_l128_4_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_4_3 = ($signed(_zz__zz_when_Fp16Ops_l128_4_4) + $signed(_zz__zz_when_Fp16Ops_l128_4_7));
  assign _zz__zz_when_Fp16Ops_l128_4_4 = _zz__zz_when_Fp16Ops_l128_4_5;
  assign _zz__zz_when_Fp16Ops_l128_4_6 = _zz_when_Fp16Ops_l76_8[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_4_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_4_6};
  assign _zz__zz_when_Fp16Ops_l128_4_7 = _zz__zz_when_Fp16Ops_l128_4_8;
  assign _zz__zz_when_Fp16Ops_l128_4_9 = _zz_when_Fp16Ops_l76_9[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_4_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_4_9};
  assign _zz__zz_when_Fp16Ops_l128_4_10 = _zz__zz_when_Fp16Ops_l128_4_11;
  assign _zz__zz_when_Fp16Ops_l128_4_12 = when_Fp16Ops_l108_4;
  assign _zz__zz_when_Fp16Ops_l128_4_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_4_12};
  assign _zz__zz_when_Fp16Ops_l128_4_13 = _zz__zz_when_Fp16Ops_l128_4_14;
  assign _zz__zz_when_Fp16Ops_l128_4_15 = when_Fp16Ops_l121_4;
  assign _zz__zz_when_Fp16Ops_l128_4_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_4_15};
  assign _zz__zz_scale_result_4 = _zz_when_Fp16Ops_l128_4[4 : 0];
  assign _zz__zz_when_Fp16Ops_l121_17 = {1'd0, _zz_when_Fp16Ops_l121_15};
  assign _zz__zz_when_Fp16Ops_l121_17_2 = _zz_when_Fp16Ops_l121_16;
  assign _zz__zz_when_Fp16Ops_l121_17_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_17_2};
  assign _zz__zz_when_Fp16Ops_l128_5_1 = ($signed(_zz__zz_when_Fp16Ops_l128_5_2) + $signed(_zz__zz_when_Fp16Ops_l128_5_10));
  assign _zz__zz_when_Fp16Ops_l128_5_2 = ($signed(_zz__zz_when_Fp16Ops_l128_5_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_5_3 = ($signed(_zz__zz_when_Fp16Ops_l128_5_4) + $signed(_zz__zz_when_Fp16Ops_l128_5_7));
  assign _zz__zz_when_Fp16Ops_l128_5_4 = _zz__zz_when_Fp16Ops_l128_5_5;
  assign _zz__zz_when_Fp16Ops_l128_5_6 = _zz_when_Fp16Ops_l76_10[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_5_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_5_6};
  assign _zz__zz_when_Fp16Ops_l128_5_7 = _zz__zz_when_Fp16Ops_l128_5_8;
  assign _zz__zz_when_Fp16Ops_l128_5_9 = _zz_when_Fp16Ops_l76_11[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_5_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_5_9};
  assign _zz__zz_when_Fp16Ops_l128_5_10 = _zz__zz_when_Fp16Ops_l128_5_11;
  assign _zz__zz_when_Fp16Ops_l128_5_12 = when_Fp16Ops_l108_5;
  assign _zz__zz_when_Fp16Ops_l128_5_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_5_12};
  assign _zz__zz_when_Fp16Ops_l128_5_13 = _zz__zz_when_Fp16Ops_l128_5_14;
  assign _zz__zz_when_Fp16Ops_l128_5_15 = when_Fp16Ops_l121_5;
  assign _zz__zz_when_Fp16Ops_l128_5_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_5_15};
  assign _zz__zz_scale_result_5 = _zz_when_Fp16Ops_l128_5[4 : 0];
  assign _zz__zz_when_Fp16Ops_l121_20 = {1'd0, _zz_when_Fp16Ops_l121_18};
  assign _zz__zz_when_Fp16Ops_l121_20_2 = _zz_when_Fp16Ops_l121_19;
  assign _zz__zz_when_Fp16Ops_l121_20_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_20_2};
  assign _zz__zz_when_Fp16Ops_l128_6_1 = ($signed(_zz__zz_when_Fp16Ops_l128_6_2) + $signed(_zz__zz_when_Fp16Ops_l128_6_10));
  assign _zz__zz_when_Fp16Ops_l128_6_2 = ($signed(_zz__zz_when_Fp16Ops_l128_6_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_6_3 = ($signed(_zz__zz_when_Fp16Ops_l128_6_4) + $signed(_zz__zz_when_Fp16Ops_l128_6_7));
  assign _zz__zz_when_Fp16Ops_l128_6_4 = _zz__zz_when_Fp16Ops_l128_6_5;
  assign _zz__zz_when_Fp16Ops_l128_6_6 = _zz_when_Fp16Ops_l76_12[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_6_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_6_6};
  assign _zz__zz_when_Fp16Ops_l128_6_7 = _zz__zz_when_Fp16Ops_l128_6_8;
  assign _zz__zz_when_Fp16Ops_l128_6_9 = _zz_when_Fp16Ops_l76_13[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_6_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_6_9};
  assign _zz__zz_when_Fp16Ops_l128_6_10 = _zz__zz_when_Fp16Ops_l128_6_11;
  assign _zz__zz_when_Fp16Ops_l128_6_12 = when_Fp16Ops_l108_6;
  assign _zz__zz_when_Fp16Ops_l128_6_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_6_12};
  assign _zz__zz_when_Fp16Ops_l128_6_13 = _zz__zz_when_Fp16Ops_l128_6_14;
  assign _zz__zz_when_Fp16Ops_l128_6_15 = when_Fp16Ops_l121_6;
  assign _zz__zz_when_Fp16Ops_l128_6_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_6_15};
  assign _zz__zz_scale_result_6 = _zz_when_Fp16Ops_l128_6[4 : 0];
  assign _zz__zz_when_Fp16Ops_l121_23 = {1'd0, _zz_when_Fp16Ops_l121_21};
  assign _zz__zz_when_Fp16Ops_l121_23_2 = _zz_when_Fp16Ops_l121_22;
  assign _zz__zz_when_Fp16Ops_l121_23_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_23_2};
  assign _zz__zz_when_Fp16Ops_l128_7_1 = ($signed(_zz__zz_when_Fp16Ops_l128_7_2) + $signed(_zz__zz_when_Fp16Ops_l128_7_10));
  assign _zz__zz_when_Fp16Ops_l128_7_2 = ($signed(_zz__zz_when_Fp16Ops_l128_7_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_7_3 = ($signed(_zz__zz_when_Fp16Ops_l128_7_4) + $signed(_zz__zz_when_Fp16Ops_l128_7_7));
  assign _zz__zz_when_Fp16Ops_l128_7_4 = _zz__zz_when_Fp16Ops_l128_7_5;
  assign _zz__zz_when_Fp16Ops_l128_7_6 = _zz_when_Fp16Ops_l76_14[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_7_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_7_6};
  assign _zz__zz_when_Fp16Ops_l128_7_7 = _zz__zz_when_Fp16Ops_l128_7_8;
  assign _zz__zz_when_Fp16Ops_l128_7_9 = _zz_when_Fp16Ops_l76_15[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_7_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_7_9};
  assign _zz__zz_when_Fp16Ops_l128_7_10 = _zz__zz_when_Fp16Ops_l128_7_11;
  assign _zz__zz_when_Fp16Ops_l128_7_12 = when_Fp16Ops_l108_7;
  assign _zz__zz_when_Fp16Ops_l128_7_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_7_12};
  assign _zz__zz_when_Fp16Ops_l128_7_13 = _zz__zz_when_Fp16Ops_l128_7_14;
  assign _zz__zz_when_Fp16Ops_l128_7_15 = when_Fp16Ops_l121_7;
  assign _zz__zz_when_Fp16Ops_l128_7_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_7_15};
  assign _zz__zz_scale_result_7 = _zz_when_Fp16Ops_l128_7[4 : 0];
  assign _zz_switch_VecAlu_l208 = ((~ _zz_when_VecAlu_l189) + 4'b0001);
  assign _zz_switch_VecAlu_l208_1 = ((~ _zz_when_VecAlu_l189_1) + 4'b0001);
  assign _zz_switch_VecAlu_l208_2 = ((~ _zz_when_VecAlu_l189_2) + 4'b0001);
  assign _zz_switch_VecAlu_l208_3 = ((~ _zz_when_VecAlu_l189_3) + 4'b0001);
  assign _zz_switch_VecAlu_l208_4 = ((~ _zz_when_VecAlu_l189_4) + 4'b0001);
  assign _zz_switch_VecAlu_l208_5 = ((~ _zz_when_VecAlu_l189_5) + 4'b0001);
  assign _zz_switch_VecAlu_l208_6 = ((~ _zz_when_VecAlu_l189_6) + 4'b0001);
  assign _zz_switch_VecAlu_l208_7 = ((~ _zz_when_VecAlu_l189_7) + 4'b0001);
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
  assign _zz__zz_when_Fp16Ops_l232_2 = {1'd0, _zz_when_Fp16Ops_l232};
  assign _zz__zz_when_Fp16Ops_l232_2_1 = {1'd0, _zz_when_Fp16Ops_l232_1};
  assign _zz__zz_when_Fp16Ops_l232_2_2 = {1'd0, _zz_when_Fp16Ops_l232};
  assign _zz__zz_when_Fp16Ops_l232_2_3 = {1'd0, _zz_when_Fp16Ops_l232_1};
  assign _zz__zz_when_Fp16Ops_l298_1_1 = _zz_when_Fp16Ops_l298[11 : 2];
  assign _zz__zz_when_Fp16Ops_l298_1 = {1'd0, _zz__zz_when_Fp16Ops_l298_1_1};
  assign _zz__zz_when_Fp16Ops_l298_1_3 = _zz_when_Fp16Ops_l298[1];
  assign _zz__zz_when_Fp16Ops_l298_1_2 = {10'd0, _zz__zz_when_Fp16Ops_l298_1_3};
  assign _zz__zz_when_Fp16Ops_l304 = ($signed(_zz__zz_when_Fp16Ops_l304_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l304_1 = ($signed(_zz__zz_when_Fp16Ops_l304_2) + $signed(_zz__zz_when_Fp16Ops_l304_4));
  assign _zz__zz_when_Fp16Ops_l304_2 = _zz__zz_when_Fp16Ops_l304_3;
  assign _zz__zz_when_Fp16Ops_l304_3 = {3'd0, _zz_when_Fp16Ops_l213_2};
  assign _zz__zz_when_Fp16Ops_l304_4 = _zz__zz_when_Fp16Ops_l304_5;
  assign _zz__zz_when_Fp16Ops_l304_5 = {4'd0, switch_Fp16Ops_l272};
  assign _zz__zz_when_Fp16Ops_l304_6 = _zz__zz_when_Fp16Ops_l304_7;
  assign _zz__zz_when_Fp16Ops_l304_8 = when_Fp16Ops_l298;
  assign _zz__zz_when_Fp16Ops_l304_7 = {7'd0, _zz__zz_when_Fp16Ops_l304_8};
  assign _zz__zz_add_result_0 = _zz_when_Fp16Ops_l304[4 : 0];
  assign _zz__zz_when_Fp16Ops_l232_5 = {1'd0, _zz_when_Fp16Ops_l232_3};
  assign _zz__zz_when_Fp16Ops_l232_5_1 = {1'd0, _zz_when_Fp16Ops_l232_4};
  assign _zz__zz_when_Fp16Ops_l232_5_2 = {1'd0, _zz_when_Fp16Ops_l232_3};
  assign _zz__zz_when_Fp16Ops_l232_5_3 = {1'd0, _zz_when_Fp16Ops_l232_4};
  assign _zz__zz_when_Fp16Ops_l298_3_1 = _zz_when_Fp16Ops_l298_2[11 : 2];
  assign _zz__zz_when_Fp16Ops_l298_3 = {1'd0, _zz__zz_when_Fp16Ops_l298_3_1};
  assign _zz__zz_when_Fp16Ops_l298_3_3 = _zz_when_Fp16Ops_l298_2[1];
  assign _zz__zz_when_Fp16Ops_l298_3_2 = {10'd0, _zz__zz_when_Fp16Ops_l298_3_3};
  assign _zz__zz_when_Fp16Ops_l304_1_1 = ($signed(_zz__zz_when_Fp16Ops_l304_1_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l304_1_2 = ($signed(_zz__zz_when_Fp16Ops_l304_1_3) + $signed(_zz__zz_when_Fp16Ops_l304_1_5));
  assign _zz__zz_when_Fp16Ops_l304_1_3 = _zz__zz_when_Fp16Ops_l304_1_4;
  assign _zz__zz_when_Fp16Ops_l304_1_4 = {3'd0, _zz_when_Fp16Ops_l213_6};
  assign _zz__zz_when_Fp16Ops_l304_1_5 = _zz__zz_when_Fp16Ops_l304_1_6;
  assign _zz__zz_when_Fp16Ops_l304_1_6 = {4'd0, switch_Fp16Ops_l272_1};
  assign _zz__zz_when_Fp16Ops_l304_1_7 = _zz__zz_when_Fp16Ops_l304_1_8;
  assign _zz__zz_when_Fp16Ops_l304_1_9 = when_Fp16Ops_l298_1;
  assign _zz__zz_when_Fp16Ops_l304_1_8 = {7'd0, _zz__zz_when_Fp16Ops_l304_1_9};
  assign _zz__zz_sub_result_0 = _zz_when_Fp16Ops_l304_1[4 : 0];
  assign _zz__zz_when_Fp16Ops_l121_26 = {1'd0, _zz_when_Fp16Ops_l121_24};
  assign _zz__zz_when_Fp16Ops_l121_26_2 = _zz_when_Fp16Ops_l121_25;
  assign _zz__zz_when_Fp16Ops_l121_26_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_26_2};
  assign _zz__zz_when_Fp16Ops_l128_8_1 = ($signed(_zz__zz_when_Fp16Ops_l128_8_2) + $signed(_zz__zz_when_Fp16Ops_l128_8_10));
  assign _zz__zz_when_Fp16Ops_l128_8_2 = ($signed(_zz__zz_when_Fp16Ops_l128_8_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_8_3 = ($signed(_zz__zz_when_Fp16Ops_l128_8_4) + $signed(_zz__zz_when_Fp16Ops_l128_8_7));
  assign _zz__zz_when_Fp16Ops_l128_8_4 = _zz__zz_when_Fp16Ops_l128_8_5;
  assign _zz__zz_when_Fp16Ops_l128_8_6 = _zz_when_Fp16Ops_l76_16[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_8_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_8_6};
  assign _zz__zz_when_Fp16Ops_l128_8_7 = _zz__zz_when_Fp16Ops_l128_8_8;
  assign _zz__zz_when_Fp16Ops_l128_8_9 = _zz_when_Fp16Ops_l76_17[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_8_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_8_9};
  assign _zz__zz_when_Fp16Ops_l128_8_10 = _zz__zz_when_Fp16Ops_l128_8_11;
  assign _zz__zz_when_Fp16Ops_l128_8_12 = when_Fp16Ops_l108_8;
  assign _zz__zz_when_Fp16Ops_l128_8_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_8_12};
  assign _zz__zz_when_Fp16Ops_l128_8_13 = _zz__zz_when_Fp16Ops_l128_8_14;
  assign _zz__zz_when_Fp16Ops_l128_8_15 = when_Fp16Ops_l121_8;
  assign _zz__zz_when_Fp16Ops_l128_8_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_8_15};
  assign _zz__zz_mul_result_0 = _zz_when_Fp16Ops_l128_8[4 : 0];
  assign _zz__zz_when_Fp16Ops_l232_8 = {1'd0, _zz_when_Fp16Ops_l232_6};
  assign _zz__zz_when_Fp16Ops_l232_8_1 = {1'd0, _zz_when_Fp16Ops_l232_7};
  assign _zz__zz_when_Fp16Ops_l232_8_2 = {1'd0, _zz_when_Fp16Ops_l232_6};
  assign _zz__zz_when_Fp16Ops_l232_8_3 = {1'd0, _zz_when_Fp16Ops_l232_7};
  assign _zz__zz_when_Fp16Ops_l298_5_1 = _zz_when_Fp16Ops_l298_4[11 : 2];
  assign _zz__zz_when_Fp16Ops_l298_5 = {1'd0, _zz__zz_when_Fp16Ops_l298_5_1};
  assign _zz__zz_when_Fp16Ops_l298_5_3 = _zz_when_Fp16Ops_l298_4[1];
  assign _zz__zz_when_Fp16Ops_l298_5_2 = {10'd0, _zz__zz_when_Fp16Ops_l298_5_3};
  assign _zz__zz_when_Fp16Ops_l304_2_1 = ($signed(_zz__zz_when_Fp16Ops_l304_2_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l304_2_2 = ($signed(_zz__zz_when_Fp16Ops_l304_2_3) + $signed(_zz__zz_when_Fp16Ops_l304_2_5));
  assign _zz__zz_when_Fp16Ops_l304_2_3 = _zz__zz_when_Fp16Ops_l304_2_4;
  assign _zz__zz_when_Fp16Ops_l304_2_4 = {3'd0, _zz_when_Fp16Ops_l213_10};
  assign _zz__zz_when_Fp16Ops_l304_2_5 = _zz__zz_when_Fp16Ops_l304_2_6;
  assign _zz__zz_when_Fp16Ops_l304_2_6 = {4'd0, switch_Fp16Ops_l272_2};
  assign _zz__zz_when_Fp16Ops_l304_2_7 = _zz__zz_when_Fp16Ops_l304_2_8;
  assign _zz__zz_when_Fp16Ops_l304_2_9 = when_Fp16Ops_l298_2;
  assign _zz__zz_when_Fp16Ops_l304_2_8 = {7'd0, _zz__zz_when_Fp16Ops_l304_2_9};
  assign _zz__zz_add_result_1 = _zz_when_Fp16Ops_l304_2[4 : 0];
  assign _zz__zz_when_Fp16Ops_l232_11 = {1'd0, _zz_when_Fp16Ops_l232_9};
  assign _zz__zz_when_Fp16Ops_l232_11_1 = {1'd0, _zz_when_Fp16Ops_l232_10};
  assign _zz__zz_when_Fp16Ops_l232_11_2 = {1'd0, _zz_when_Fp16Ops_l232_9};
  assign _zz__zz_when_Fp16Ops_l232_11_3 = {1'd0, _zz_when_Fp16Ops_l232_10};
  assign _zz__zz_when_Fp16Ops_l298_7_1 = _zz_when_Fp16Ops_l298_6[11 : 2];
  assign _zz__zz_when_Fp16Ops_l298_7 = {1'd0, _zz__zz_when_Fp16Ops_l298_7_1};
  assign _zz__zz_when_Fp16Ops_l298_7_3 = _zz_when_Fp16Ops_l298_6[1];
  assign _zz__zz_when_Fp16Ops_l298_7_2 = {10'd0, _zz__zz_when_Fp16Ops_l298_7_3};
  assign _zz__zz_when_Fp16Ops_l304_3_1 = ($signed(_zz__zz_when_Fp16Ops_l304_3_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l304_3_2 = ($signed(_zz__zz_when_Fp16Ops_l304_3_3) + $signed(_zz__zz_when_Fp16Ops_l304_3_5));
  assign _zz__zz_when_Fp16Ops_l304_3_3 = _zz__zz_when_Fp16Ops_l304_3_4;
  assign _zz__zz_when_Fp16Ops_l304_3_4 = {3'd0, _zz_when_Fp16Ops_l213_14};
  assign _zz__zz_when_Fp16Ops_l304_3_5 = _zz__zz_when_Fp16Ops_l304_3_6;
  assign _zz__zz_when_Fp16Ops_l304_3_6 = {4'd0, switch_Fp16Ops_l272_3};
  assign _zz__zz_when_Fp16Ops_l304_3_7 = _zz__zz_when_Fp16Ops_l304_3_8;
  assign _zz__zz_when_Fp16Ops_l304_3_9 = when_Fp16Ops_l298_3;
  assign _zz__zz_when_Fp16Ops_l304_3_8 = {7'd0, _zz__zz_when_Fp16Ops_l304_3_9};
  assign _zz__zz_sub_result_1 = _zz_when_Fp16Ops_l304_3[4 : 0];
  assign _zz__zz_when_Fp16Ops_l121_29 = {1'd0, _zz_when_Fp16Ops_l121_27};
  assign _zz__zz_when_Fp16Ops_l121_29_2 = _zz_when_Fp16Ops_l121_28;
  assign _zz__zz_when_Fp16Ops_l121_29_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_29_2};
  assign _zz__zz_when_Fp16Ops_l128_9_1 = ($signed(_zz__zz_when_Fp16Ops_l128_9_2) + $signed(_zz__zz_when_Fp16Ops_l128_9_10));
  assign _zz__zz_when_Fp16Ops_l128_9_2 = ($signed(_zz__zz_when_Fp16Ops_l128_9_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_9_3 = ($signed(_zz__zz_when_Fp16Ops_l128_9_4) + $signed(_zz__zz_when_Fp16Ops_l128_9_7));
  assign _zz__zz_when_Fp16Ops_l128_9_4 = _zz__zz_when_Fp16Ops_l128_9_5;
  assign _zz__zz_when_Fp16Ops_l128_9_6 = _zz_when_Fp16Ops_l76_18[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_9_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_9_6};
  assign _zz__zz_when_Fp16Ops_l128_9_7 = _zz__zz_when_Fp16Ops_l128_9_8;
  assign _zz__zz_when_Fp16Ops_l128_9_9 = _zz_when_Fp16Ops_l76_19[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_9_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_9_9};
  assign _zz__zz_when_Fp16Ops_l128_9_10 = _zz__zz_when_Fp16Ops_l128_9_11;
  assign _zz__zz_when_Fp16Ops_l128_9_12 = when_Fp16Ops_l108_9;
  assign _zz__zz_when_Fp16Ops_l128_9_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_9_12};
  assign _zz__zz_when_Fp16Ops_l128_9_13 = _zz__zz_when_Fp16Ops_l128_9_14;
  assign _zz__zz_when_Fp16Ops_l128_9_15 = when_Fp16Ops_l121_9;
  assign _zz__zz_when_Fp16Ops_l128_9_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_9_15};
  assign _zz__zz_mul_result_1 = _zz_when_Fp16Ops_l128_9[4 : 0];
  assign _zz__zz_when_Fp16Ops_l232_14 = {1'd0, _zz_when_Fp16Ops_l232_12};
  assign _zz__zz_when_Fp16Ops_l232_14_1 = {1'd0, _zz_when_Fp16Ops_l232_13};
  assign _zz__zz_when_Fp16Ops_l232_14_2 = {1'd0, _zz_when_Fp16Ops_l232_12};
  assign _zz__zz_when_Fp16Ops_l232_14_3 = {1'd0, _zz_when_Fp16Ops_l232_13};
  assign _zz__zz_when_Fp16Ops_l298_9_1 = _zz_when_Fp16Ops_l298_8[11 : 2];
  assign _zz__zz_when_Fp16Ops_l298_9 = {1'd0, _zz__zz_when_Fp16Ops_l298_9_1};
  assign _zz__zz_when_Fp16Ops_l298_9_3 = _zz_when_Fp16Ops_l298_8[1];
  assign _zz__zz_when_Fp16Ops_l298_9_2 = {10'd0, _zz__zz_when_Fp16Ops_l298_9_3};
  assign _zz__zz_when_Fp16Ops_l304_4_1 = ($signed(_zz__zz_when_Fp16Ops_l304_4_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l304_4_2 = ($signed(_zz__zz_when_Fp16Ops_l304_4_3) + $signed(_zz__zz_when_Fp16Ops_l304_4_5));
  assign _zz__zz_when_Fp16Ops_l304_4_3 = _zz__zz_when_Fp16Ops_l304_4_4;
  assign _zz__zz_when_Fp16Ops_l304_4_4 = {3'd0, _zz_when_Fp16Ops_l213_18};
  assign _zz__zz_when_Fp16Ops_l304_4_5 = _zz__zz_when_Fp16Ops_l304_4_6;
  assign _zz__zz_when_Fp16Ops_l304_4_6 = {4'd0, switch_Fp16Ops_l272_4};
  assign _zz__zz_when_Fp16Ops_l304_4_7 = _zz__zz_when_Fp16Ops_l304_4_8;
  assign _zz__zz_when_Fp16Ops_l304_4_9 = when_Fp16Ops_l298_4;
  assign _zz__zz_when_Fp16Ops_l304_4_8 = {7'd0, _zz__zz_when_Fp16Ops_l304_4_9};
  assign _zz__zz_add_result_2 = _zz_when_Fp16Ops_l304_4[4 : 0];
  assign _zz__zz_when_Fp16Ops_l232_17 = {1'd0, _zz_when_Fp16Ops_l232_15};
  assign _zz__zz_when_Fp16Ops_l232_17_1 = {1'd0, _zz_when_Fp16Ops_l232_16};
  assign _zz__zz_when_Fp16Ops_l232_17_2 = {1'd0, _zz_when_Fp16Ops_l232_15};
  assign _zz__zz_when_Fp16Ops_l232_17_3 = {1'd0, _zz_when_Fp16Ops_l232_16};
  assign _zz__zz_when_Fp16Ops_l298_11_1 = _zz_when_Fp16Ops_l298_10[11 : 2];
  assign _zz__zz_when_Fp16Ops_l298_11 = {1'd0, _zz__zz_when_Fp16Ops_l298_11_1};
  assign _zz__zz_when_Fp16Ops_l298_11_3 = _zz_when_Fp16Ops_l298_10[1];
  assign _zz__zz_when_Fp16Ops_l298_11_2 = {10'd0, _zz__zz_when_Fp16Ops_l298_11_3};
  assign _zz__zz_when_Fp16Ops_l304_5_1 = ($signed(_zz__zz_when_Fp16Ops_l304_5_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l304_5_2 = ($signed(_zz__zz_when_Fp16Ops_l304_5_3) + $signed(_zz__zz_when_Fp16Ops_l304_5_5));
  assign _zz__zz_when_Fp16Ops_l304_5_3 = _zz__zz_when_Fp16Ops_l304_5_4;
  assign _zz__zz_when_Fp16Ops_l304_5_4 = {3'd0, _zz_when_Fp16Ops_l213_22};
  assign _zz__zz_when_Fp16Ops_l304_5_5 = _zz__zz_when_Fp16Ops_l304_5_6;
  assign _zz__zz_when_Fp16Ops_l304_5_6 = {4'd0, switch_Fp16Ops_l272_5};
  assign _zz__zz_when_Fp16Ops_l304_5_7 = _zz__zz_when_Fp16Ops_l304_5_8;
  assign _zz__zz_when_Fp16Ops_l304_5_9 = when_Fp16Ops_l298_5;
  assign _zz__zz_when_Fp16Ops_l304_5_8 = {7'd0, _zz__zz_when_Fp16Ops_l304_5_9};
  assign _zz__zz_sub_result_2 = _zz_when_Fp16Ops_l304_5[4 : 0];
  assign _zz__zz_when_Fp16Ops_l121_32 = {1'd0, _zz_when_Fp16Ops_l121_30};
  assign _zz__zz_when_Fp16Ops_l121_32_2 = _zz_when_Fp16Ops_l121_31;
  assign _zz__zz_when_Fp16Ops_l121_32_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_32_2};
  assign _zz__zz_when_Fp16Ops_l128_10_1 = ($signed(_zz__zz_when_Fp16Ops_l128_10_2) + $signed(_zz__zz_when_Fp16Ops_l128_10_10));
  assign _zz__zz_when_Fp16Ops_l128_10_2 = ($signed(_zz__zz_when_Fp16Ops_l128_10_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_10_3 = ($signed(_zz__zz_when_Fp16Ops_l128_10_4) + $signed(_zz__zz_when_Fp16Ops_l128_10_7));
  assign _zz__zz_when_Fp16Ops_l128_10_4 = _zz__zz_when_Fp16Ops_l128_10_5;
  assign _zz__zz_when_Fp16Ops_l128_10_6 = _zz_when_Fp16Ops_l76_20[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_10_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_10_6};
  assign _zz__zz_when_Fp16Ops_l128_10_7 = _zz__zz_when_Fp16Ops_l128_10_8;
  assign _zz__zz_when_Fp16Ops_l128_10_9 = _zz_when_Fp16Ops_l76_21[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_10_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_10_9};
  assign _zz__zz_when_Fp16Ops_l128_10_10 = _zz__zz_when_Fp16Ops_l128_10_11;
  assign _zz__zz_when_Fp16Ops_l128_10_12 = when_Fp16Ops_l108_10;
  assign _zz__zz_when_Fp16Ops_l128_10_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_10_12};
  assign _zz__zz_when_Fp16Ops_l128_10_13 = _zz__zz_when_Fp16Ops_l128_10_14;
  assign _zz__zz_when_Fp16Ops_l128_10_15 = when_Fp16Ops_l121_10;
  assign _zz__zz_when_Fp16Ops_l128_10_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_10_15};
  assign _zz__zz_mul_result_2 = _zz_when_Fp16Ops_l128_10[4 : 0];
  assign _zz__zz_when_Fp16Ops_l232_20 = {1'd0, _zz_when_Fp16Ops_l232_18};
  assign _zz__zz_when_Fp16Ops_l232_20_1 = {1'd0, _zz_when_Fp16Ops_l232_19};
  assign _zz__zz_when_Fp16Ops_l232_20_2 = {1'd0, _zz_when_Fp16Ops_l232_18};
  assign _zz__zz_when_Fp16Ops_l232_20_3 = {1'd0, _zz_when_Fp16Ops_l232_19};
  assign _zz__zz_when_Fp16Ops_l298_13_1 = _zz_when_Fp16Ops_l298_12[11 : 2];
  assign _zz__zz_when_Fp16Ops_l298_13 = {1'd0, _zz__zz_when_Fp16Ops_l298_13_1};
  assign _zz__zz_when_Fp16Ops_l298_13_3 = _zz_when_Fp16Ops_l298_12[1];
  assign _zz__zz_when_Fp16Ops_l298_13_2 = {10'd0, _zz__zz_when_Fp16Ops_l298_13_3};
  assign _zz__zz_when_Fp16Ops_l304_6_1 = ($signed(_zz__zz_when_Fp16Ops_l304_6_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l304_6_2 = ($signed(_zz__zz_when_Fp16Ops_l304_6_3) + $signed(_zz__zz_when_Fp16Ops_l304_6_5));
  assign _zz__zz_when_Fp16Ops_l304_6_3 = _zz__zz_when_Fp16Ops_l304_6_4;
  assign _zz__zz_when_Fp16Ops_l304_6_4 = {3'd0, _zz_when_Fp16Ops_l213_26};
  assign _zz__zz_when_Fp16Ops_l304_6_5 = _zz__zz_when_Fp16Ops_l304_6_6;
  assign _zz__zz_when_Fp16Ops_l304_6_6 = {4'd0, switch_Fp16Ops_l272_6};
  assign _zz__zz_when_Fp16Ops_l304_6_7 = _zz__zz_when_Fp16Ops_l304_6_8;
  assign _zz__zz_when_Fp16Ops_l304_6_9 = when_Fp16Ops_l298_6;
  assign _zz__zz_when_Fp16Ops_l304_6_8 = {7'd0, _zz__zz_when_Fp16Ops_l304_6_9};
  assign _zz__zz_add_result_3 = _zz_when_Fp16Ops_l304_6[4 : 0];
  assign _zz__zz_when_Fp16Ops_l232_23 = {1'd0, _zz_when_Fp16Ops_l232_21};
  assign _zz__zz_when_Fp16Ops_l232_23_1 = {1'd0, _zz_when_Fp16Ops_l232_22};
  assign _zz__zz_when_Fp16Ops_l232_23_2 = {1'd0, _zz_when_Fp16Ops_l232_21};
  assign _zz__zz_when_Fp16Ops_l232_23_3 = {1'd0, _zz_when_Fp16Ops_l232_22};
  assign _zz__zz_when_Fp16Ops_l298_15_1 = _zz_when_Fp16Ops_l298_14[11 : 2];
  assign _zz__zz_when_Fp16Ops_l298_15 = {1'd0, _zz__zz_when_Fp16Ops_l298_15_1};
  assign _zz__zz_when_Fp16Ops_l298_15_3 = _zz_when_Fp16Ops_l298_14[1];
  assign _zz__zz_when_Fp16Ops_l298_15_2 = {10'd0, _zz__zz_when_Fp16Ops_l298_15_3};
  assign _zz__zz_when_Fp16Ops_l304_7_1 = ($signed(_zz__zz_when_Fp16Ops_l304_7_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l304_7_2 = ($signed(_zz__zz_when_Fp16Ops_l304_7_3) + $signed(_zz__zz_when_Fp16Ops_l304_7_5));
  assign _zz__zz_when_Fp16Ops_l304_7_3 = _zz__zz_when_Fp16Ops_l304_7_4;
  assign _zz__zz_when_Fp16Ops_l304_7_4 = {3'd0, _zz_when_Fp16Ops_l213_30};
  assign _zz__zz_when_Fp16Ops_l304_7_5 = _zz__zz_when_Fp16Ops_l304_7_6;
  assign _zz__zz_when_Fp16Ops_l304_7_6 = {4'd0, switch_Fp16Ops_l272_7};
  assign _zz__zz_when_Fp16Ops_l304_7_7 = _zz__zz_when_Fp16Ops_l304_7_8;
  assign _zz__zz_when_Fp16Ops_l304_7_9 = when_Fp16Ops_l298_7;
  assign _zz__zz_when_Fp16Ops_l304_7_8 = {7'd0, _zz__zz_when_Fp16Ops_l304_7_9};
  assign _zz__zz_sub_result_3 = _zz_when_Fp16Ops_l304_7[4 : 0];
  assign _zz__zz_when_Fp16Ops_l121_35 = {1'd0, _zz_when_Fp16Ops_l121_33};
  assign _zz__zz_when_Fp16Ops_l121_35_2 = _zz_when_Fp16Ops_l121_34;
  assign _zz__zz_when_Fp16Ops_l121_35_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_35_2};
  assign _zz__zz_when_Fp16Ops_l128_11_1 = ($signed(_zz__zz_when_Fp16Ops_l128_11_2) + $signed(_zz__zz_when_Fp16Ops_l128_11_10));
  assign _zz__zz_when_Fp16Ops_l128_11_2 = ($signed(_zz__zz_when_Fp16Ops_l128_11_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_11_3 = ($signed(_zz__zz_when_Fp16Ops_l128_11_4) + $signed(_zz__zz_when_Fp16Ops_l128_11_7));
  assign _zz__zz_when_Fp16Ops_l128_11_4 = _zz__zz_when_Fp16Ops_l128_11_5;
  assign _zz__zz_when_Fp16Ops_l128_11_6 = _zz_when_Fp16Ops_l76_22[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_11_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_11_6};
  assign _zz__zz_when_Fp16Ops_l128_11_7 = _zz__zz_when_Fp16Ops_l128_11_8;
  assign _zz__zz_when_Fp16Ops_l128_11_9 = _zz_when_Fp16Ops_l76_23[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_11_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_11_9};
  assign _zz__zz_when_Fp16Ops_l128_11_10 = _zz__zz_when_Fp16Ops_l128_11_11;
  assign _zz__zz_when_Fp16Ops_l128_11_12 = when_Fp16Ops_l108_11;
  assign _zz__zz_when_Fp16Ops_l128_11_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_11_12};
  assign _zz__zz_when_Fp16Ops_l128_11_13 = _zz__zz_when_Fp16Ops_l128_11_14;
  assign _zz__zz_when_Fp16Ops_l128_11_15 = when_Fp16Ops_l121_11;
  assign _zz__zz_when_Fp16Ops_l128_11_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_11_15};
  assign _zz__zz_mul_result_3 = _zz_when_Fp16Ops_l128_11[4 : 0];
  assign _zz__zz_when_Fp16Ops_l232_26 = {1'd0, _zz_when_Fp16Ops_l232_24};
  assign _zz__zz_when_Fp16Ops_l232_26_1 = {1'd0, _zz_when_Fp16Ops_l232_25};
  assign _zz__zz_when_Fp16Ops_l232_26_2 = {1'd0, _zz_when_Fp16Ops_l232_24};
  assign _zz__zz_when_Fp16Ops_l232_26_3 = {1'd0, _zz_when_Fp16Ops_l232_25};
  assign _zz__zz_when_Fp16Ops_l298_17_1 = _zz_when_Fp16Ops_l298_16[11 : 2];
  assign _zz__zz_when_Fp16Ops_l298_17 = {1'd0, _zz__zz_when_Fp16Ops_l298_17_1};
  assign _zz__zz_when_Fp16Ops_l298_17_3 = _zz_when_Fp16Ops_l298_16[1];
  assign _zz__zz_when_Fp16Ops_l298_17_2 = {10'd0, _zz__zz_when_Fp16Ops_l298_17_3};
  assign _zz__zz_when_Fp16Ops_l304_8_1 = ($signed(_zz__zz_when_Fp16Ops_l304_8_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l304_8_2 = ($signed(_zz__zz_when_Fp16Ops_l304_8_3) + $signed(_zz__zz_when_Fp16Ops_l304_8_5));
  assign _zz__zz_when_Fp16Ops_l304_8_3 = _zz__zz_when_Fp16Ops_l304_8_4;
  assign _zz__zz_when_Fp16Ops_l304_8_4 = {3'd0, _zz_when_Fp16Ops_l213_34};
  assign _zz__zz_when_Fp16Ops_l304_8_5 = _zz__zz_when_Fp16Ops_l304_8_6;
  assign _zz__zz_when_Fp16Ops_l304_8_6 = {4'd0, switch_Fp16Ops_l272_8};
  assign _zz__zz_when_Fp16Ops_l304_8_7 = _zz__zz_when_Fp16Ops_l304_8_8;
  assign _zz__zz_when_Fp16Ops_l304_8_9 = when_Fp16Ops_l298_8;
  assign _zz__zz_when_Fp16Ops_l304_8_8 = {7'd0, _zz__zz_when_Fp16Ops_l304_8_9};
  assign _zz__zz_add_result_4 = _zz_when_Fp16Ops_l304_8[4 : 0];
  assign _zz__zz_when_Fp16Ops_l232_29 = {1'd0, _zz_when_Fp16Ops_l232_27};
  assign _zz__zz_when_Fp16Ops_l232_29_1 = {1'd0, _zz_when_Fp16Ops_l232_28};
  assign _zz__zz_when_Fp16Ops_l232_29_2 = {1'd0, _zz_when_Fp16Ops_l232_27};
  assign _zz__zz_when_Fp16Ops_l232_29_3 = {1'd0, _zz_when_Fp16Ops_l232_28};
  assign _zz__zz_when_Fp16Ops_l298_19_1 = _zz_when_Fp16Ops_l298_18[11 : 2];
  assign _zz__zz_when_Fp16Ops_l298_19 = {1'd0, _zz__zz_when_Fp16Ops_l298_19_1};
  assign _zz__zz_when_Fp16Ops_l298_19_3 = _zz_when_Fp16Ops_l298_18[1];
  assign _zz__zz_when_Fp16Ops_l298_19_2 = {10'd0, _zz__zz_when_Fp16Ops_l298_19_3};
  assign _zz__zz_when_Fp16Ops_l304_9 = ($signed(_zz__zz_when_Fp16Ops_l304_9_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l304_9_1 = ($signed(_zz__zz_when_Fp16Ops_l304_9_2) + $signed(_zz__zz_when_Fp16Ops_l304_9_4));
  assign _zz__zz_when_Fp16Ops_l304_9_2 = _zz__zz_when_Fp16Ops_l304_9_3;
  assign _zz__zz_when_Fp16Ops_l304_9_3 = {3'd0, _zz_when_Fp16Ops_l213_38};
  assign _zz__zz_when_Fp16Ops_l304_9_4 = _zz__zz_when_Fp16Ops_l304_9_5;
  assign _zz__zz_when_Fp16Ops_l304_9_5 = {4'd0, switch_Fp16Ops_l272_9};
  assign _zz__zz_when_Fp16Ops_l304_9_6 = _zz__zz_when_Fp16Ops_l304_9_7;
  assign _zz__zz_when_Fp16Ops_l304_9_8 = when_Fp16Ops_l298_9;
  assign _zz__zz_when_Fp16Ops_l304_9_7 = {7'd0, _zz__zz_when_Fp16Ops_l304_9_8};
  assign _zz__zz_sub_result_4 = _zz_when_Fp16Ops_l304_9[4 : 0];
  assign _zz__zz_when_Fp16Ops_l121_38 = {1'd0, _zz_when_Fp16Ops_l121_36};
  assign _zz__zz_when_Fp16Ops_l121_38_2 = _zz_when_Fp16Ops_l121_37;
  assign _zz__zz_when_Fp16Ops_l121_38_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_38_2};
  assign _zz__zz_when_Fp16Ops_l128_12_1 = ($signed(_zz__zz_when_Fp16Ops_l128_12_2) + $signed(_zz__zz_when_Fp16Ops_l128_12_10));
  assign _zz__zz_when_Fp16Ops_l128_12_2 = ($signed(_zz__zz_when_Fp16Ops_l128_12_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_12_3 = ($signed(_zz__zz_when_Fp16Ops_l128_12_4) + $signed(_zz__zz_when_Fp16Ops_l128_12_7));
  assign _zz__zz_when_Fp16Ops_l128_12_4 = _zz__zz_when_Fp16Ops_l128_12_5;
  assign _zz__zz_when_Fp16Ops_l128_12_6 = _zz_when_Fp16Ops_l76_24[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_12_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_12_6};
  assign _zz__zz_when_Fp16Ops_l128_12_7 = _zz__zz_when_Fp16Ops_l128_12_8;
  assign _zz__zz_when_Fp16Ops_l128_12_9 = _zz_when_Fp16Ops_l76_25[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_12_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_12_9};
  assign _zz__zz_when_Fp16Ops_l128_12_10 = _zz__zz_when_Fp16Ops_l128_12_11;
  assign _zz__zz_when_Fp16Ops_l128_12_12 = when_Fp16Ops_l108_12;
  assign _zz__zz_when_Fp16Ops_l128_12_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_12_12};
  assign _zz__zz_when_Fp16Ops_l128_12_13 = _zz__zz_when_Fp16Ops_l128_12_14;
  assign _zz__zz_when_Fp16Ops_l128_12_15 = when_Fp16Ops_l121_12;
  assign _zz__zz_when_Fp16Ops_l128_12_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_12_15};
  assign _zz__zz_mul_result_4 = _zz_when_Fp16Ops_l128_12[4 : 0];
  assign _zz__zz_when_Fp16Ops_l232_32 = {1'd0, _zz_when_Fp16Ops_l232_30};
  assign _zz__zz_when_Fp16Ops_l232_32_1 = {1'd0, _zz_when_Fp16Ops_l232_31};
  assign _zz__zz_when_Fp16Ops_l232_32_2 = {1'd0, _zz_when_Fp16Ops_l232_30};
  assign _zz__zz_when_Fp16Ops_l232_32_3 = {1'd0, _zz_when_Fp16Ops_l232_31};
  assign _zz__zz_when_Fp16Ops_l298_21_1 = _zz_when_Fp16Ops_l298_20[11 : 2];
  assign _zz__zz_when_Fp16Ops_l298_21 = {1'd0, _zz__zz_when_Fp16Ops_l298_21_1};
  assign _zz__zz_when_Fp16Ops_l298_21_3 = _zz_when_Fp16Ops_l298_20[1];
  assign _zz__zz_when_Fp16Ops_l298_21_2 = {10'd0, _zz__zz_when_Fp16Ops_l298_21_3};
  assign _zz__zz_when_Fp16Ops_l304_10 = ($signed(_zz__zz_when_Fp16Ops_l304_10_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l304_10_1 = ($signed(_zz__zz_when_Fp16Ops_l304_10_2) + $signed(_zz__zz_when_Fp16Ops_l304_10_4));
  assign _zz__zz_when_Fp16Ops_l304_10_2 = _zz__zz_when_Fp16Ops_l304_10_3;
  assign _zz__zz_when_Fp16Ops_l304_10_3 = {3'd0, _zz_when_Fp16Ops_l213_42};
  assign _zz__zz_when_Fp16Ops_l304_10_4 = _zz__zz_when_Fp16Ops_l304_10_5;
  assign _zz__zz_when_Fp16Ops_l304_10_5 = {4'd0, switch_Fp16Ops_l272_10};
  assign _zz__zz_when_Fp16Ops_l304_10_6 = _zz__zz_when_Fp16Ops_l304_10_7;
  assign _zz__zz_when_Fp16Ops_l304_10_8 = when_Fp16Ops_l298_10;
  assign _zz__zz_when_Fp16Ops_l304_10_7 = {7'd0, _zz__zz_when_Fp16Ops_l304_10_8};
  assign _zz__zz_add_result_5 = _zz_when_Fp16Ops_l304_10[4 : 0];
  assign _zz__zz_when_Fp16Ops_l232_35 = {1'd0, _zz_when_Fp16Ops_l232_33};
  assign _zz__zz_when_Fp16Ops_l232_35_1 = {1'd0, _zz_when_Fp16Ops_l232_34};
  assign _zz__zz_when_Fp16Ops_l232_35_2 = {1'd0, _zz_when_Fp16Ops_l232_33};
  assign _zz__zz_when_Fp16Ops_l232_35_3 = {1'd0, _zz_when_Fp16Ops_l232_34};
  assign _zz__zz_when_Fp16Ops_l298_23_1 = _zz_when_Fp16Ops_l298_22[11 : 2];
  assign _zz__zz_when_Fp16Ops_l298_23 = {1'd0, _zz__zz_when_Fp16Ops_l298_23_1};
  assign _zz__zz_when_Fp16Ops_l298_23_3 = _zz_when_Fp16Ops_l298_22[1];
  assign _zz__zz_when_Fp16Ops_l298_23_2 = {10'd0, _zz__zz_when_Fp16Ops_l298_23_3};
  assign _zz__zz_when_Fp16Ops_l304_11 = ($signed(_zz__zz_when_Fp16Ops_l304_11_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l304_11_1 = ($signed(_zz__zz_when_Fp16Ops_l304_11_2) + $signed(_zz__zz_when_Fp16Ops_l304_11_4));
  assign _zz__zz_when_Fp16Ops_l304_11_2 = _zz__zz_when_Fp16Ops_l304_11_3;
  assign _zz__zz_when_Fp16Ops_l304_11_3 = {3'd0, _zz_when_Fp16Ops_l213_46};
  assign _zz__zz_when_Fp16Ops_l304_11_4 = _zz__zz_when_Fp16Ops_l304_11_5;
  assign _zz__zz_when_Fp16Ops_l304_11_5 = {4'd0, switch_Fp16Ops_l272_11};
  assign _zz__zz_when_Fp16Ops_l304_11_6 = _zz__zz_when_Fp16Ops_l304_11_7;
  assign _zz__zz_when_Fp16Ops_l304_11_8 = when_Fp16Ops_l298_11;
  assign _zz__zz_when_Fp16Ops_l304_11_7 = {7'd0, _zz__zz_when_Fp16Ops_l304_11_8};
  assign _zz__zz_sub_result_5 = _zz_when_Fp16Ops_l304_11[4 : 0];
  assign _zz__zz_when_Fp16Ops_l121_41 = {1'd0, _zz_when_Fp16Ops_l121_39};
  assign _zz__zz_when_Fp16Ops_l121_41_2 = _zz_when_Fp16Ops_l121_40;
  assign _zz__zz_when_Fp16Ops_l121_41_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_41_2};
  assign _zz__zz_when_Fp16Ops_l128_13_1 = ($signed(_zz__zz_when_Fp16Ops_l128_13_2) + $signed(_zz__zz_when_Fp16Ops_l128_13_10));
  assign _zz__zz_when_Fp16Ops_l128_13_2 = ($signed(_zz__zz_when_Fp16Ops_l128_13_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_13_3 = ($signed(_zz__zz_when_Fp16Ops_l128_13_4) + $signed(_zz__zz_when_Fp16Ops_l128_13_7));
  assign _zz__zz_when_Fp16Ops_l128_13_4 = _zz__zz_when_Fp16Ops_l128_13_5;
  assign _zz__zz_when_Fp16Ops_l128_13_6 = _zz_when_Fp16Ops_l76_26[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_13_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_13_6};
  assign _zz__zz_when_Fp16Ops_l128_13_7 = _zz__zz_when_Fp16Ops_l128_13_8;
  assign _zz__zz_when_Fp16Ops_l128_13_9 = _zz_when_Fp16Ops_l76_27[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_13_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_13_9};
  assign _zz__zz_when_Fp16Ops_l128_13_10 = _zz__zz_when_Fp16Ops_l128_13_11;
  assign _zz__zz_when_Fp16Ops_l128_13_12 = when_Fp16Ops_l108_13;
  assign _zz__zz_when_Fp16Ops_l128_13_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_13_12};
  assign _zz__zz_when_Fp16Ops_l128_13_13 = _zz__zz_when_Fp16Ops_l128_13_14;
  assign _zz__zz_when_Fp16Ops_l128_13_15 = when_Fp16Ops_l121_13;
  assign _zz__zz_when_Fp16Ops_l128_13_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_13_15};
  assign _zz__zz_mul_result_5 = _zz_when_Fp16Ops_l128_13[4 : 0];
  assign _zz__zz_when_Fp16Ops_l232_38 = {1'd0, _zz_when_Fp16Ops_l232_36};
  assign _zz__zz_when_Fp16Ops_l232_38_1 = {1'd0, _zz_when_Fp16Ops_l232_37};
  assign _zz__zz_when_Fp16Ops_l232_38_2 = {1'd0, _zz_when_Fp16Ops_l232_36};
  assign _zz__zz_when_Fp16Ops_l232_38_3 = {1'd0, _zz_when_Fp16Ops_l232_37};
  assign _zz__zz_when_Fp16Ops_l298_25_1 = _zz_when_Fp16Ops_l298_24[11 : 2];
  assign _zz__zz_when_Fp16Ops_l298_25 = {1'd0, _zz__zz_when_Fp16Ops_l298_25_1};
  assign _zz__zz_when_Fp16Ops_l298_25_3 = _zz_when_Fp16Ops_l298_24[1];
  assign _zz__zz_when_Fp16Ops_l298_25_2 = {10'd0, _zz__zz_when_Fp16Ops_l298_25_3};
  assign _zz__zz_when_Fp16Ops_l304_12 = ($signed(_zz__zz_when_Fp16Ops_l304_12_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l304_12_1 = ($signed(_zz__zz_when_Fp16Ops_l304_12_2) + $signed(_zz__zz_when_Fp16Ops_l304_12_4));
  assign _zz__zz_when_Fp16Ops_l304_12_2 = _zz__zz_when_Fp16Ops_l304_12_3;
  assign _zz__zz_when_Fp16Ops_l304_12_3 = {3'd0, _zz_when_Fp16Ops_l213_50};
  assign _zz__zz_when_Fp16Ops_l304_12_4 = _zz__zz_when_Fp16Ops_l304_12_5;
  assign _zz__zz_when_Fp16Ops_l304_12_5 = {4'd0, switch_Fp16Ops_l272_12};
  assign _zz__zz_when_Fp16Ops_l304_12_6 = _zz__zz_when_Fp16Ops_l304_12_7;
  assign _zz__zz_when_Fp16Ops_l304_12_8 = when_Fp16Ops_l298_12;
  assign _zz__zz_when_Fp16Ops_l304_12_7 = {7'd0, _zz__zz_when_Fp16Ops_l304_12_8};
  assign _zz__zz_add_result_6 = _zz_when_Fp16Ops_l304_12[4 : 0];
  assign _zz__zz_when_Fp16Ops_l232_41 = {1'd0, _zz_when_Fp16Ops_l232_39};
  assign _zz__zz_when_Fp16Ops_l232_41_1 = {1'd0, _zz_when_Fp16Ops_l232_40};
  assign _zz__zz_when_Fp16Ops_l232_41_2 = {1'd0, _zz_when_Fp16Ops_l232_39};
  assign _zz__zz_when_Fp16Ops_l232_41_3 = {1'd0, _zz_when_Fp16Ops_l232_40};
  assign _zz__zz_when_Fp16Ops_l298_27_1 = _zz_when_Fp16Ops_l298_26[11 : 2];
  assign _zz__zz_when_Fp16Ops_l298_27 = {1'd0, _zz__zz_when_Fp16Ops_l298_27_1};
  assign _zz__zz_when_Fp16Ops_l298_27_3 = _zz_when_Fp16Ops_l298_26[1];
  assign _zz__zz_when_Fp16Ops_l298_27_2 = {10'd0, _zz__zz_when_Fp16Ops_l298_27_3};
  assign _zz__zz_when_Fp16Ops_l304_13 = ($signed(_zz__zz_when_Fp16Ops_l304_13_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l304_13_1 = ($signed(_zz__zz_when_Fp16Ops_l304_13_2) + $signed(_zz__zz_when_Fp16Ops_l304_13_4));
  assign _zz__zz_when_Fp16Ops_l304_13_2 = _zz__zz_when_Fp16Ops_l304_13_3;
  assign _zz__zz_when_Fp16Ops_l304_13_3 = {3'd0, _zz_when_Fp16Ops_l213_54};
  assign _zz__zz_when_Fp16Ops_l304_13_4 = _zz__zz_when_Fp16Ops_l304_13_5;
  assign _zz__zz_when_Fp16Ops_l304_13_5 = {4'd0, switch_Fp16Ops_l272_13};
  assign _zz__zz_when_Fp16Ops_l304_13_6 = _zz__zz_when_Fp16Ops_l304_13_7;
  assign _zz__zz_when_Fp16Ops_l304_13_8 = when_Fp16Ops_l298_13;
  assign _zz__zz_when_Fp16Ops_l304_13_7 = {7'd0, _zz__zz_when_Fp16Ops_l304_13_8};
  assign _zz__zz_sub_result_6 = _zz_when_Fp16Ops_l304_13[4 : 0];
  assign _zz__zz_when_Fp16Ops_l121_44 = {1'd0, _zz_when_Fp16Ops_l121_42};
  assign _zz__zz_when_Fp16Ops_l121_44_2 = _zz_when_Fp16Ops_l121_43;
  assign _zz__zz_when_Fp16Ops_l121_44_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_44_2};
  assign _zz__zz_when_Fp16Ops_l128_14_1 = ($signed(_zz__zz_when_Fp16Ops_l128_14_2) + $signed(_zz__zz_when_Fp16Ops_l128_14_10));
  assign _zz__zz_when_Fp16Ops_l128_14_2 = ($signed(_zz__zz_when_Fp16Ops_l128_14_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_14_3 = ($signed(_zz__zz_when_Fp16Ops_l128_14_4) + $signed(_zz__zz_when_Fp16Ops_l128_14_7));
  assign _zz__zz_when_Fp16Ops_l128_14_4 = _zz__zz_when_Fp16Ops_l128_14_5;
  assign _zz__zz_when_Fp16Ops_l128_14_6 = _zz_when_Fp16Ops_l76_28[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_14_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_14_6};
  assign _zz__zz_when_Fp16Ops_l128_14_7 = _zz__zz_when_Fp16Ops_l128_14_8;
  assign _zz__zz_when_Fp16Ops_l128_14_9 = _zz_when_Fp16Ops_l76_29[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_14_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_14_9};
  assign _zz__zz_when_Fp16Ops_l128_14_10 = _zz__zz_when_Fp16Ops_l128_14_11;
  assign _zz__zz_when_Fp16Ops_l128_14_12 = when_Fp16Ops_l108_14;
  assign _zz__zz_when_Fp16Ops_l128_14_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_14_12};
  assign _zz__zz_when_Fp16Ops_l128_14_13 = _zz__zz_when_Fp16Ops_l128_14_14;
  assign _zz__zz_when_Fp16Ops_l128_14_15 = when_Fp16Ops_l121_14;
  assign _zz__zz_when_Fp16Ops_l128_14_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_14_15};
  assign _zz__zz_mul_result_6 = _zz_when_Fp16Ops_l128_14[4 : 0];
  assign _zz__zz_when_Fp16Ops_l232_44 = {1'd0, _zz_when_Fp16Ops_l232_42};
  assign _zz__zz_when_Fp16Ops_l232_44_1 = {1'd0, _zz_when_Fp16Ops_l232_43};
  assign _zz__zz_when_Fp16Ops_l232_44_2 = {1'd0, _zz_when_Fp16Ops_l232_42};
  assign _zz__zz_when_Fp16Ops_l232_44_3 = {1'd0, _zz_when_Fp16Ops_l232_43};
  assign _zz__zz_when_Fp16Ops_l298_29_1 = _zz_when_Fp16Ops_l298_28[11 : 2];
  assign _zz__zz_when_Fp16Ops_l298_29 = {1'd0, _zz__zz_when_Fp16Ops_l298_29_1};
  assign _zz__zz_when_Fp16Ops_l298_29_3 = _zz_when_Fp16Ops_l298_28[1];
  assign _zz__zz_when_Fp16Ops_l298_29_2 = {10'd0, _zz__zz_when_Fp16Ops_l298_29_3};
  assign _zz__zz_when_Fp16Ops_l304_14 = ($signed(_zz__zz_when_Fp16Ops_l304_14_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l304_14_1 = ($signed(_zz__zz_when_Fp16Ops_l304_14_2) + $signed(_zz__zz_when_Fp16Ops_l304_14_4));
  assign _zz__zz_when_Fp16Ops_l304_14_2 = _zz__zz_when_Fp16Ops_l304_14_3;
  assign _zz__zz_when_Fp16Ops_l304_14_3 = {3'd0, _zz_when_Fp16Ops_l213_58};
  assign _zz__zz_when_Fp16Ops_l304_14_4 = _zz__zz_when_Fp16Ops_l304_14_5;
  assign _zz__zz_when_Fp16Ops_l304_14_5 = {4'd0, switch_Fp16Ops_l272_14};
  assign _zz__zz_when_Fp16Ops_l304_14_6 = _zz__zz_when_Fp16Ops_l304_14_7;
  assign _zz__zz_when_Fp16Ops_l304_14_8 = when_Fp16Ops_l298_14;
  assign _zz__zz_when_Fp16Ops_l304_14_7 = {7'd0, _zz__zz_when_Fp16Ops_l304_14_8};
  assign _zz__zz_add_result_7 = _zz_when_Fp16Ops_l304_14[4 : 0];
  assign _zz__zz_when_Fp16Ops_l232_47 = {1'd0, _zz_when_Fp16Ops_l232_45};
  assign _zz__zz_when_Fp16Ops_l232_47_1 = {1'd0, _zz_when_Fp16Ops_l232_46};
  assign _zz__zz_when_Fp16Ops_l232_47_2 = {1'd0, _zz_when_Fp16Ops_l232_45};
  assign _zz__zz_when_Fp16Ops_l232_47_3 = {1'd0, _zz_when_Fp16Ops_l232_46};
  assign _zz__zz_when_Fp16Ops_l298_31_1 = _zz_when_Fp16Ops_l298_30[11 : 2];
  assign _zz__zz_when_Fp16Ops_l298_31 = {1'd0, _zz__zz_when_Fp16Ops_l298_31_1};
  assign _zz__zz_when_Fp16Ops_l298_31_3 = _zz_when_Fp16Ops_l298_30[1];
  assign _zz__zz_when_Fp16Ops_l298_31_2 = {10'd0, _zz__zz_when_Fp16Ops_l298_31_3};
  assign _zz__zz_when_Fp16Ops_l304_15 = ($signed(_zz__zz_when_Fp16Ops_l304_15_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l304_15_1 = ($signed(_zz__zz_when_Fp16Ops_l304_15_2) + $signed(_zz__zz_when_Fp16Ops_l304_15_4));
  assign _zz__zz_when_Fp16Ops_l304_15_2 = _zz__zz_when_Fp16Ops_l304_15_3;
  assign _zz__zz_when_Fp16Ops_l304_15_3 = {3'd0, _zz_when_Fp16Ops_l213_62};
  assign _zz__zz_when_Fp16Ops_l304_15_4 = _zz__zz_when_Fp16Ops_l304_15_5;
  assign _zz__zz_when_Fp16Ops_l304_15_5 = {4'd0, switch_Fp16Ops_l272_15};
  assign _zz__zz_when_Fp16Ops_l304_15_6 = _zz__zz_when_Fp16Ops_l304_15_7;
  assign _zz__zz_when_Fp16Ops_l304_15_8 = when_Fp16Ops_l298_15;
  assign _zz__zz_when_Fp16Ops_l304_15_7 = {7'd0, _zz__zz_when_Fp16Ops_l304_15_8};
  assign _zz__zz_sub_result_7 = _zz_when_Fp16Ops_l304_15[4 : 0];
  assign _zz__zz_when_Fp16Ops_l121_47 = {1'd0, _zz_when_Fp16Ops_l121_45};
  assign _zz__zz_when_Fp16Ops_l121_47_2 = _zz_when_Fp16Ops_l121_46;
  assign _zz__zz_when_Fp16Ops_l121_47_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_47_2};
  assign _zz__zz_when_Fp16Ops_l128_15 = ($signed(_zz__zz_when_Fp16Ops_l128_15_1) + $signed(_zz__zz_when_Fp16Ops_l128_15_9));
  assign _zz__zz_when_Fp16Ops_l128_15_1 = ($signed(_zz__zz_when_Fp16Ops_l128_15_2) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_15_2 = ($signed(_zz__zz_when_Fp16Ops_l128_15_3) + $signed(_zz__zz_when_Fp16Ops_l128_15_6));
  assign _zz__zz_when_Fp16Ops_l128_15_3 = _zz__zz_when_Fp16Ops_l128_15_4;
  assign _zz__zz_when_Fp16Ops_l128_15_5 = _zz_when_Fp16Ops_l76_30[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_15_4 = {3'd0, _zz__zz_when_Fp16Ops_l128_15_5};
  assign _zz__zz_when_Fp16Ops_l128_15_6 = _zz__zz_when_Fp16Ops_l128_15_7;
  assign _zz__zz_when_Fp16Ops_l128_15_8 = _zz_when_Fp16Ops_l76_31[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_15_7 = {3'd0, _zz__zz_when_Fp16Ops_l128_15_8};
  assign _zz__zz_when_Fp16Ops_l128_15_9 = _zz__zz_when_Fp16Ops_l128_15_10;
  assign _zz__zz_when_Fp16Ops_l128_15_11 = when_Fp16Ops_l108_15;
  assign _zz__zz_when_Fp16Ops_l128_15_10 = {7'd0, _zz__zz_when_Fp16Ops_l128_15_11};
  assign _zz__zz_when_Fp16Ops_l128_15_12 = _zz__zz_when_Fp16Ops_l128_15_13;
  assign _zz__zz_when_Fp16Ops_l128_15_14 = when_Fp16Ops_l121_15;
  assign _zz__zz_when_Fp16Ops_l128_15_13 = {7'd0, _zz__zz_when_Fp16Ops_l128_15_14};
  assign _zz__zz_mul_result_7 = _zz_when_Fp16Ops_l128_15[4 : 0];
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
  assign _zz_io_result = {(laneMaskReg[7] ? s1_result_7 : 16'h0),(laneMaskReg[6] ? s1_result_6 : 16'h0)};
  assign _zz_io_result_1 = (laneMaskReg[5] ? s1_result_5 : 16'h0);
  assign _zz_io_result_2 = laneMaskReg[4];
  assign _zz_io_result_3 = 16'h0;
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

  `ifndef SYNTHESIS
  always @(*) begin
    case(state_1)
      State_IDLE : state_1_string = "IDLE";
      State_S0 : state_1_string = "S0  ";
      State_S1 : state_1_string = "S1  ";
      default : state_1_string = "????";
    endcase
  end
  `endif

  assign a_lanes_0 = inputAReg[15 : 0];
  assign b_lanes_0 = inputBReg[15 : 0];
  assign a_lanes_1 = inputAReg[31 : 16];
  assign b_lanes_1 = inputBReg[31 : 16];
  assign a_lanes_2 = inputAReg[47 : 32];
  assign b_lanes_2 = inputBReg[47 : 32];
  assign a_lanes_3 = inputAReg[63 : 48];
  assign b_lanes_3 = inputBReg[63 : 48];
  assign a_lanes_4 = inputAReg[79 : 64];
  assign b_lanes_4 = inputBReg[79 : 64];
  assign a_lanes_5 = inputAReg[95 : 80];
  assign b_lanes_5 = inputBReg[95 : 80];
  assign a_lanes_6 = inputAReg[111 : 96];
  assign b_lanes_6 = inputBReg[111 : 96];
  assign a_lanes_7 = inputAReg[127 : 112];
  assign b_lanes_7 = inputBReg[127 : 112];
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
  assign _zz_when_VecAlu_l108 = b_lanes_0[14 : 0];
  assign when_VecAlu_l106 = ((b_lanes_0[14 : 10] == 5'h1f) && (b_lanes_0[9 : 0] != 10'h0));
  always @(*) begin
    if(when_VecAlu_l106) begin
      _zz_b_indices_0 = 3'b000;
    end else begin
      if(when_VecAlu_l108) begin
        _zz_b_indices_0 = 3'b000;
      end else begin
        if(when_VecAlu_l109) begin
          _zz_b_indices_0 = 3'b001;
        end else begin
          if(when_VecAlu_l110) begin
            _zz_b_indices_0 = 3'b010;
          end else begin
            if(when_VecAlu_l111) begin
              _zz_b_indices_0 = 3'b011;
            end else begin
              if(when_VecAlu_l112) begin
                _zz_b_indices_0 = 3'b100;
              end else begin
                if(when_VecAlu_l113) begin
                  _zz_b_indices_0 = 3'b101;
                end else begin
                  if(when_VecAlu_l114) begin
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

  assign when_VecAlu_l108 = (_zz_when_VecAlu_l108 < 15'h3c00);
  assign when_VecAlu_l109 = (_zz_when_VecAlu_l108 < 15'h4000);
  assign when_VecAlu_l110 = (_zz_when_VecAlu_l108 < 15'h4200);
  assign when_VecAlu_l111 = (_zz_when_VecAlu_l108 < 15'h4400);
  assign when_VecAlu_l112 = (_zz_when_VecAlu_l108 < 15'h4500);
  assign when_VecAlu_l113 = (_zz_when_VecAlu_l108 < 15'h4600);
  assign when_VecAlu_l114 = (_zz_when_VecAlu_l108 < 15'h4700);
  assign b_indices_0 = _zz_b_indices_0;
  assign _zz_when_VecAlu_l108_1 = b_lanes_1[14 : 0];
  assign when_VecAlu_l106_1 = ((b_lanes_1[14 : 10] == 5'h1f) && (b_lanes_1[9 : 0] != 10'h0));
  always @(*) begin
    if(when_VecAlu_l106_1) begin
      _zz_b_indices_1 = 3'b000;
    end else begin
      if(when_VecAlu_l108_1) begin
        _zz_b_indices_1 = 3'b000;
      end else begin
        if(when_VecAlu_l109_1) begin
          _zz_b_indices_1 = 3'b001;
        end else begin
          if(when_VecAlu_l110_1) begin
            _zz_b_indices_1 = 3'b010;
          end else begin
            if(when_VecAlu_l111_1) begin
              _zz_b_indices_1 = 3'b011;
            end else begin
              if(when_VecAlu_l112_1) begin
                _zz_b_indices_1 = 3'b100;
              end else begin
                if(when_VecAlu_l113_1) begin
                  _zz_b_indices_1 = 3'b101;
                end else begin
                  if(when_VecAlu_l114_1) begin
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

  assign when_VecAlu_l108_1 = (_zz_when_VecAlu_l108_1 < 15'h3c00);
  assign when_VecAlu_l109_1 = (_zz_when_VecAlu_l108_1 < 15'h4000);
  assign when_VecAlu_l110_1 = (_zz_when_VecAlu_l108_1 < 15'h4200);
  assign when_VecAlu_l111_1 = (_zz_when_VecAlu_l108_1 < 15'h4400);
  assign when_VecAlu_l112_1 = (_zz_when_VecAlu_l108_1 < 15'h4500);
  assign when_VecAlu_l113_1 = (_zz_when_VecAlu_l108_1 < 15'h4600);
  assign when_VecAlu_l114_1 = (_zz_when_VecAlu_l108_1 < 15'h4700);
  assign b_indices_1 = _zz_b_indices_1;
  assign _zz_when_VecAlu_l108_2 = b_lanes_2[14 : 0];
  assign when_VecAlu_l106_2 = ((b_lanes_2[14 : 10] == 5'h1f) && (b_lanes_2[9 : 0] != 10'h0));
  always @(*) begin
    if(when_VecAlu_l106_2) begin
      _zz_b_indices_2 = 3'b000;
    end else begin
      if(when_VecAlu_l108_2) begin
        _zz_b_indices_2 = 3'b000;
      end else begin
        if(when_VecAlu_l109_2) begin
          _zz_b_indices_2 = 3'b001;
        end else begin
          if(when_VecAlu_l110_2) begin
            _zz_b_indices_2 = 3'b010;
          end else begin
            if(when_VecAlu_l111_2) begin
              _zz_b_indices_2 = 3'b011;
            end else begin
              if(when_VecAlu_l112_2) begin
                _zz_b_indices_2 = 3'b100;
              end else begin
                if(when_VecAlu_l113_2) begin
                  _zz_b_indices_2 = 3'b101;
                end else begin
                  if(when_VecAlu_l114_2) begin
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

  assign when_VecAlu_l108_2 = (_zz_when_VecAlu_l108_2 < 15'h3c00);
  assign when_VecAlu_l109_2 = (_zz_when_VecAlu_l108_2 < 15'h4000);
  assign when_VecAlu_l110_2 = (_zz_when_VecAlu_l108_2 < 15'h4200);
  assign when_VecAlu_l111_2 = (_zz_when_VecAlu_l108_2 < 15'h4400);
  assign when_VecAlu_l112_2 = (_zz_when_VecAlu_l108_2 < 15'h4500);
  assign when_VecAlu_l113_2 = (_zz_when_VecAlu_l108_2 < 15'h4600);
  assign when_VecAlu_l114_2 = (_zz_when_VecAlu_l108_2 < 15'h4700);
  assign b_indices_2 = _zz_b_indices_2;
  assign _zz_when_VecAlu_l108_3 = b_lanes_3[14 : 0];
  assign when_VecAlu_l106_3 = ((b_lanes_3[14 : 10] == 5'h1f) && (b_lanes_3[9 : 0] != 10'h0));
  always @(*) begin
    if(when_VecAlu_l106_3) begin
      _zz_b_indices_3 = 3'b000;
    end else begin
      if(when_VecAlu_l108_3) begin
        _zz_b_indices_3 = 3'b000;
      end else begin
        if(when_VecAlu_l109_3) begin
          _zz_b_indices_3 = 3'b001;
        end else begin
          if(when_VecAlu_l110_3) begin
            _zz_b_indices_3 = 3'b010;
          end else begin
            if(when_VecAlu_l111_3) begin
              _zz_b_indices_3 = 3'b011;
            end else begin
              if(when_VecAlu_l112_3) begin
                _zz_b_indices_3 = 3'b100;
              end else begin
                if(when_VecAlu_l113_3) begin
                  _zz_b_indices_3 = 3'b101;
                end else begin
                  if(when_VecAlu_l114_3) begin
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

  assign when_VecAlu_l108_3 = (_zz_when_VecAlu_l108_3 < 15'h3c00);
  assign when_VecAlu_l109_3 = (_zz_when_VecAlu_l108_3 < 15'h4000);
  assign when_VecAlu_l110_3 = (_zz_when_VecAlu_l108_3 < 15'h4200);
  assign when_VecAlu_l111_3 = (_zz_when_VecAlu_l108_3 < 15'h4400);
  assign when_VecAlu_l112_3 = (_zz_when_VecAlu_l108_3 < 15'h4500);
  assign when_VecAlu_l113_3 = (_zz_when_VecAlu_l108_3 < 15'h4600);
  assign when_VecAlu_l114_3 = (_zz_when_VecAlu_l108_3 < 15'h4700);
  assign b_indices_3 = _zz_b_indices_3;
  assign _zz_when_VecAlu_l108_4 = b_lanes_4[14 : 0];
  assign when_VecAlu_l106_4 = ((b_lanes_4[14 : 10] == 5'h1f) && (b_lanes_4[9 : 0] != 10'h0));
  always @(*) begin
    if(when_VecAlu_l106_4) begin
      _zz_b_indices_4 = 3'b000;
    end else begin
      if(when_VecAlu_l108_4) begin
        _zz_b_indices_4 = 3'b000;
      end else begin
        if(when_VecAlu_l109_4) begin
          _zz_b_indices_4 = 3'b001;
        end else begin
          if(when_VecAlu_l110_4) begin
            _zz_b_indices_4 = 3'b010;
          end else begin
            if(when_VecAlu_l111_4) begin
              _zz_b_indices_4 = 3'b011;
            end else begin
              if(when_VecAlu_l112_4) begin
                _zz_b_indices_4 = 3'b100;
              end else begin
                if(when_VecAlu_l113_4) begin
                  _zz_b_indices_4 = 3'b101;
                end else begin
                  if(when_VecAlu_l114_4) begin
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

  assign when_VecAlu_l108_4 = (_zz_when_VecAlu_l108_4 < 15'h3c00);
  assign when_VecAlu_l109_4 = (_zz_when_VecAlu_l108_4 < 15'h4000);
  assign when_VecAlu_l110_4 = (_zz_when_VecAlu_l108_4 < 15'h4200);
  assign when_VecAlu_l111_4 = (_zz_when_VecAlu_l108_4 < 15'h4400);
  assign when_VecAlu_l112_4 = (_zz_when_VecAlu_l108_4 < 15'h4500);
  assign when_VecAlu_l113_4 = (_zz_when_VecAlu_l108_4 < 15'h4600);
  assign when_VecAlu_l114_4 = (_zz_when_VecAlu_l108_4 < 15'h4700);
  assign b_indices_4 = _zz_b_indices_4;
  assign _zz_when_VecAlu_l108_5 = b_lanes_5[14 : 0];
  assign when_VecAlu_l106_5 = ((b_lanes_5[14 : 10] == 5'h1f) && (b_lanes_5[9 : 0] != 10'h0));
  always @(*) begin
    if(when_VecAlu_l106_5) begin
      _zz_b_indices_5 = 3'b000;
    end else begin
      if(when_VecAlu_l108_5) begin
        _zz_b_indices_5 = 3'b000;
      end else begin
        if(when_VecAlu_l109_5) begin
          _zz_b_indices_5 = 3'b001;
        end else begin
          if(when_VecAlu_l110_5) begin
            _zz_b_indices_5 = 3'b010;
          end else begin
            if(when_VecAlu_l111_5) begin
              _zz_b_indices_5 = 3'b011;
            end else begin
              if(when_VecAlu_l112_5) begin
                _zz_b_indices_5 = 3'b100;
              end else begin
                if(when_VecAlu_l113_5) begin
                  _zz_b_indices_5 = 3'b101;
                end else begin
                  if(when_VecAlu_l114_5) begin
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

  assign when_VecAlu_l108_5 = (_zz_when_VecAlu_l108_5 < 15'h3c00);
  assign when_VecAlu_l109_5 = (_zz_when_VecAlu_l108_5 < 15'h4000);
  assign when_VecAlu_l110_5 = (_zz_when_VecAlu_l108_5 < 15'h4200);
  assign when_VecAlu_l111_5 = (_zz_when_VecAlu_l108_5 < 15'h4400);
  assign when_VecAlu_l112_5 = (_zz_when_VecAlu_l108_5 < 15'h4500);
  assign when_VecAlu_l113_5 = (_zz_when_VecAlu_l108_5 < 15'h4600);
  assign when_VecAlu_l114_5 = (_zz_when_VecAlu_l108_5 < 15'h4700);
  assign b_indices_5 = _zz_b_indices_5;
  assign _zz_when_VecAlu_l108_6 = b_lanes_6[14 : 0];
  assign when_VecAlu_l106_6 = ((b_lanes_6[14 : 10] == 5'h1f) && (b_lanes_6[9 : 0] != 10'h0));
  always @(*) begin
    if(when_VecAlu_l106_6) begin
      _zz_b_indices_6 = 3'b000;
    end else begin
      if(when_VecAlu_l108_6) begin
        _zz_b_indices_6 = 3'b000;
      end else begin
        if(when_VecAlu_l109_6) begin
          _zz_b_indices_6 = 3'b001;
        end else begin
          if(when_VecAlu_l110_6) begin
            _zz_b_indices_6 = 3'b010;
          end else begin
            if(when_VecAlu_l111_6) begin
              _zz_b_indices_6 = 3'b011;
            end else begin
              if(when_VecAlu_l112_6) begin
                _zz_b_indices_6 = 3'b100;
              end else begin
                if(when_VecAlu_l113_6) begin
                  _zz_b_indices_6 = 3'b101;
                end else begin
                  if(when_VecAlu_l114_6) begin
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

  assign when_VecAlu_l108_6 = (_zz_when_VecAlu_l108_6 < 15'h3c00);
  assign when_VecAlu_l109_6 = (_zz_when_VecAlu_l108_6 < 15'h4000);
  assign when_VecAlu_l110_6 = (_zz_when_VecAlu_l108_6 < 15'h4200);
  assign when_VecAlu_l111_6 = (_zz_when_VecAlu_l108_6 < 15'h4400);
  assign when_VecAlu_l112_6 = (_zz_when_VecAlu_l108_6 < 15'h4500);
  assign when_VecAlu_l113_6 = (_zz_when_VecAlu_l108_6 < 15'h4600);
  assign when_VecAlu_l114_6 = (_zz_when_VecAlu_l108_6 < 15'h4700);
  assign b_indices_6 = _zz_b_indices_6;
  assign _zz_when_VecAlu_l108_7 = b_lanes_7[14 : 0];
  assign when_VecAlu_l106_7 = ((b_lanes_7[14 : 10] == 5'h1f) && (b_lanes_7[9 : 0] != 10'h0));
  always @(*) begin
    if(when_VecAlu_l106_7) begin
      _zz_b_indices_7 = 3'b000;
    end else begin
      if(when_VecAlu_l108_7) begin
        _zz_b_indices_7 = 3'b000;
      end else begin
        if(when_VecAlu_l109_7) begin
          _zz_b_indices_7 = 3'b001;
        end else begin
          if(when_VecAlu_l110_7) begin
            _zz_b_indices_7 = 3'b010;
          end else begin
            if(when_VecAlu_l111_7) begin
              _zz_b_indices_7 = 3'b011;
            end else begin
              if(when_VecAlu_l112_7) begin
                _zz_b_indices_7 = 3'b100;
              end else begin
                if(when_VecAlu_l113_7) begin
                  _zz_b_indices_7 = 3'b101;
                end else begin
                  if(when_VecAlu_l114_7) begin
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

  assign when_VecAlu_l108_7 = (_zz_when_VecAlu_l108_7 < 15'h3c00);
  assign when_VecAlu_l109_7 = (_zz_when_VecAlu_l108_7 < 15'h4000);
  assign when_VecAlu_l110_7 = (_zz_when_VecAlu_l108_7 < 15'h4200);
  assign when_VecAlu_l111_7 = (_zz_when_VecAlu_l108_7 < 15'h4400);
  assign when_VecAlu_l112_7 = (_zz_when_VecAlu_l108_7 < 15'h4500);
  assign when_VecAlu_l113_7 = (_zz_when_VecAlu_l108_7 < 15'h4600);
  assign when_VecAlu_l114_7 = (_zz_when_VecAlu_l108_7 < 15'h4700);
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
    if(when_VecAlu_l139) begin
      scatter_result_0 = a_lanes_0;
    end
    if(when_VecAlu_l139_1) begin
      scatter_result_0 = a_lanes_1;
    end
    if(when_VecAlu_l139_2) begin
      scatter_result_0 = a_lanes_2;
    end
    if(when_VecAlu_l139_3) begin
      scatter_result_0 = a_lanes_3;
    end
    if(when_VecAlu_l139_4) begin
      scatter_result_0 = a_lanes_4;
    end
    if(when_VecAlu_l139_5) begin
      scatter_result_0 = a_lanes_5;
    end
    if(when_VecAlu_l139_6) begin
      scatter_result_0 = a_lanes_6;
    end
    if(when_VecAlu_l139_7) begin
      scatter_result_0 = a_lanes_7;
    end
  end

  assign when_VecAlu_l139 = (b_indices_0 == 3'b000);
  assign when_VecAlu_l139_1 = (b_indices_1 == 3'b000);
  assign when_VecAlu_l139_2 = (b_indices_2 == 3'b000);
  assign when_VecAlu_l139_3 = (b_indices_3 == 3'b000);
  assign when_VecAlu_l139_4 = (b_indices_4 == 3'b000);
  assign when_VecAlu_l139_5 = (b_indices_5 == 3'b000);
  assign when_VecAlu_l139_6 = (b_indices_6 == 3'b000);
  assign when_VecAlu_l139_7 = (b_indices_7 == 3'b000);
  always @(*) begin
    scatter_result_1 = 16'h0;
    if(when_VecAlu_l139_8) begin
      scatter_result_1 = a_lanes_0;
    end
    if(when_VecAlu_l139_9) begin
      scatter_result_1 = a_lanes_1;
    end
    if(when_VecAlu_l139_10) begin
      scatter_result_1 = a_lanes_2;
    end
    if(when_VecAlu_l139_11) begin
      scatter_result_1 = a_lanes_3;
    end
    if(when_VecAlu_l139_12) begin
      scatter_result_1 = a_lanes_4;
    end
    if(when_VecAlu_l139_13) begin
      scatter_result_1 = a_lanes_5;
    end
    if(when_VecAlu_l139_14) begin
      scatter_result_1 = a_lanes_6;
    end
    if(when_VecAlu_l139_15) begin
      scatter_result_1 = a_lanes_7;
    end
  end

  assign when_VecAlu_l139_8 = (b_indices_0 == 3'b001);
  assign when_VecAlu_l139_9 = (b_indices_1 == 3'b001);
  assign when_VecAlu_l139_10 = (b_indices_2 == 3'b001);
  assign when_VecAlu_l139_11 = (b_indices_3 == 3'b001);
  assign when_VecAlu_l139_12 = (b_indices_4 == 3'b001);
  assign when_VecAlu_l139_13 = (b_indices_5 == 3'b001);
  assign when_VecAlu_l139_14 = (b_indices_6 == 3'b001);
  assign when_VecAlu_l139_15 = (b_indices_7 == 3'b001);
  always @(*) begin
    scatter_result_2 = 16'h0;
    if(when_VecAlu_l139_16) begin
      scatter_result_2 = a_lanes_0;
    end
    if(when_VecAlu_l139_17) begin
      scatter_result_2 = a_lanes_1;
    end
    if(when_VecAlu_l139_18) begin
      scatter_result_2 = a_lanes_2;
    end
    if(when_VecAlu_l139_19) begin
      scatter_result_2 = a_lanes_3;
    end
    if(when_VecAlu_l139_20) begin
      scatter_result_2 = a_lanes_4;
    end
    if(when_VecAlu_l139_21) begin
      scatter_result_2 = a_lanes_5;
    end
    if(when_VecAlu_l139_22) begin
      scatter_result_2 = a_lanes_6;
    end
    if(when_VecAlu_l139_23) begin
      scatter_result_2 = a_lanes_7;
    end
  end

  assign when_VecAlu_l139_16 = (b_indices_0 == 3'b010);
  assign when_VecAlu_l139_17 = (b_indices_1 == 3'b010);
  assign when_VecAlu_l139_18 = (b_indices_2 == 3'b010);
  assign when_VecAlu_l139_19 = (b_indices_3 == 3'b010);
  assign when_VecAlu_l139_20 = (b_indices_4 == 3'b010);
  assign when_VecAlu_l139_21 = (b_indices_5 == 3'b010);
  assign when_VecAlu_l139_22 = (b_indices_6 == 3'b010);
  assign when_VecAlu_l139_23 = (b_indices_7 == 3'b010);
  always @(*) begin
    scatter_result_3 = 16'h0;
    if(when_VecAlu_l139_24) begin
      scatter_result_3 = a_lanes_0;
    end
    if(when_VecAlu_l139_25) begin
      scatter_result_3 = a_lanes_1;
    end
    if(when_VecAlu_l139_26) begin
      scatter_result_3 = a_lanes_2;
    end
    if(when_VecAlu_l139_27) begin
      scatter_result_3 = a_lanes_3;
    end
    if(when_VecAlu_l139_28) begin
      scatter_result_3 = a_lanes_4;
    end
    if(when_VecAlu_l139_29) begin
      scatter_result_3 = a_lanes_5;
    end
    if(when_VecAlu_l139_30) begin
      scatter_result_3 = a_lanes_6;
    end
    if(when_VecAlu_l139_31) begin
      scatter_result_3 = a_lanes_7;
    end
  end

  assign when_VecAlu_l139_24 = (b_indices_0 == 3'b011);
  assign when_VecAlu_l139_25 = (b_indices_1 == 3'b011);
  assign when_VecAlu_l139_26 = (b_indices_2 == 3'b011);
  assign when_VecAlu_l139_27 = (b_indices_3 == 3'b011);
  assign when_VecAlu_l139_28 = (b_indices_4 == 3'b011);
  assign when_VecAlu_l139_29 = (b_indices_5 == 3'b011);
  assign when_VecAlu_l139_30 = (b_indices_6 == 3'b011);
  assign when_VecAlu_l139_31 = (b_indices_7 == 3'b011);
  always @(*) begin
    scatter_result_4 = 16'h0;
    if(when_VecAlu_l139_32) begin
      scatter_result_4 = a_lanes_0;
    end
    if(when_VecAlu_l139_33) begin
      scatter_result_4 = a_lanes_1;
    end
    if(when_VecAlu_l139_34) begin
      scatter_result_4 = a_lanes_2;
    end
    if(when_VecAlu_l139_35) begin
      scatter_result_4 = a_lanes_3;
    end
    if(when_VecAlu_l139_36) begin
      scatter_result_4 = a_lanes_4;
    end
    if(when_VecAlu_l139_37) begin
      scatter_result_4 = a_lanes_5;
    end
    if(when_VecAlu_l139_38) begin
      scatter_result_4 = a_lanes_6;
    end
    if(when_VecAlu_l139_39) begin
      scatter_result_4 = a_lanes_7;
    end
  end

  assign when_VecAlu_l139_32 = (b_indices_0 == 3'b100);
  assign when_VecAlu_l139_33 = (b_indices_1 == 3'b100);
  assign when_VecAlu_l139_34 = (b_indices_2 == 3'b100);
  assign when_VecAlu_l139_35 = (b_indices_3 == 3'b100);
  assign when_VecAlu_l139_36 = (b_indices_4 == 3'b100);
  assign when_VecAlu_l139_37 = (b_indices_5 == 3'b100);
  assign when_VecAlu_l139_38 = (b_indices_6 == 3'b100);
  assign when_VecAlu_l139_39 = (b_indices_7 == 3'b100);
  always @(*) begin
    scatter_result_5 = 16'h0;
    if(when_VecAlu_l139_40) begin
      scatter_result_5 = a_lanes_0;
    end
    if(when_VecAlu_l139_41) begin
      scatter_result_5 = a_lanes_1;
    end
    if(when_VecAlu_l139_42) begin
      scatter_result_5 = a_lanes_2;
    end
    if(when_VecAlu_l139_43) begin
      scatter_result_5 = a_lanes_3;
    end
    if(when_VecAlu_l139_44) begin
      scatter_result_5 = a_lanes_4;
    end
    if(when_VecAlu_l139_45) begin
      scatter_result_5 = a_lanes_5;
    end
    if(when_VecAlu_l139_46) begin
      scatter_result_5 = a_lanes_6;
    end
    if(when_VecAlu_l139_47) begin
      scatter_result_5 = a_lanes_7;
    end
  end

  assign when_VecAlu_l139_40 = (b_indices_0 == 3'b101);
  assign when_VecAlu_l139_41 = (b_indices_1 == 3'b101);
  assign when_VecAlu_l139_42 = (b_indices_2 == 3'b101);
  assign when_VecAlu_l139_43 = (b_indices_3 == 3'b101);
  assign when_VecAlu_l139_44 = (b_indices_4 == 3'b101);
  assign when_VecAlu_l139_45 = (b_indices_5 == 3'b101);
  assign when_VecAlu_l139_46 = (b_indices_6 == 3'b101);
  assign when_VecAlu_l139_47 = (b_indices_7 == 3'b101);
  always @(*) begin
    scatter_result_6 = 16'h0;
    if(when_VecAlu_l139_48) begin
      scatter_result_6 = a_lanes_0;
    end
    if(when_VecAlu_l139_49) begin
      scatter_result_6 = a_lanes_1;
    end
    if(when_VecAlu_l139_50) begin
      scatter_result_6 = a_lanes_2;
    end
    if(when_VecAlu_l139_51) begin
      scatter_result_6 = a_lanes_3;
    end
    if(when_VecAlu_l139_52) begin
      scatter_result_6 = a_lanes_4;
    end
    if(when_VecAlu_l139_53) begin
      scatter_result_6 = a_lanes_5;
    end
    if(when_VecAlu_l139_54) begin
      scatter_result_6 = a_lanes_6;
    end
    if(when_VecAlu_l139_55) begin
      scatter_result_6 = a_lanes_7;
    end
  end

  assign when_VecAlu_l139_48 = (b_indices_0 == 3'b110);
  assign when_VecAlu_l139_49 = (b_indices_1 == 3'b110);
  assign when_VecAlu_l139_50 = (b_indices_2 == 3'b110);
  assign when_VecAlu_l139_51 = (b_indices_3 == 3'b110);
  assign when_VecAlu_l139_52 = (b_indices_4 == 3'b110);
  assign when_VecAlu_l139_53 = (b_indices_5 == 3'b110);
  assign when_VecAlu_l139_54 = (b_indices_6 == 3'b110);
  assign when_VecAlu_l139_55 = (b_indices_7 == 3'b110);
  always @(*) begin
    scatter_result_7 = 16'h0;
    if(when_VecAlu_l139_56) begin
      scatter_result_7 = a_lanes_0;
    end
    if(when_VecAlu_l139_57) begin
      scatter_result_7 = a_lanes_1;
    end
    if(when_VecAlu_l139_58) begin
      scatter_result_7 = a_lanes_2;
    end
    if(when_VecAlu_l139_59) begin
      scatter_result_7 = a_lanes_3;
    end
    if(when_VecAlu_l139_60) begin
      scatter_result_7 = a_lanes_4;
    end
    if(when_VecAlu_l139_61) begin
      scatter_result_7 = a_lanes_5;
    end
    if(when_VecAlu_l139_62) begin
      scatter_result_7 = a_lanes_6;
    end
    if(when_VecAlu_l139_63) begin
      scatter_result_7 = a_lanes_7;
    end
  end

  assign when_VecAlu_l139_56 = (b_indices_0 == 3'b111);
  assign when_VecAlu_l139_57 = (b_indices_1 == 3'b111);
  assign when_VecAlu_l139_58 = (b_indices_2 == 3'b111);
  assign when_VecAlu_l139_59 = (b_indices_3 == 3'b111);
  assign when_VecAlu_l139_60 = (b_indices_4 == 3'b111);
  assign when_VecAlu_l139_61 = (b_indices_5 == 3'b111);
  assign when_VecAlu_l139_62 = (b_indices_6 == 3'b111);
  assign when_VecAlu_l139_63 = (b_indices_7 == 3'b111);
  assign _zz_when_Fp16Ops_l76 = (((a_lanes_0[14 : 10] == 5'h0) && (a_lanes_0[9 : 0] != 10'h0)) ? {a_lanes_0[15],15'h0} : a_lanes_0);
  assign _zz_when_Fp16Ops_l76_1 = (((b_lanes_0[14 : 10] == 5'h0) && (b_lanes_0[9 : 0] != 10'h0)) ? {b_lanes_0[15],15'h0} : b_lanes_0);
  assign _zz_scale_result_0_1 = (_zz_when_Fp16Ops_l76[15] ^ _zz_when_Fp16Ops_l76_1[15]);
  assign _zz_when_Fp16Ops_l78 = (_zz_when_Fp16Ops_l76[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_1 = (_zz_when_Fp16Ops_l76_1[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_2 = ((_zz_when_Fp16Ops_l76[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_3 = ((_zz_when_Fp16Ops_l76_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76 = (((_zz_when_Fp16Ops_l76[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_1[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76) begin
      _zz_scale_result_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78) begin
        _zz_scale_result_0 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80) begin
          _zz_scale_result_0 = {{_zz_scale_result_0_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82) begin
            _zz_scale_result_0 = {_zz_scale_result_0_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128) begin
              _zz_scale_result_0 = {{_zz_scale_result_0_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130) begin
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

  assign _zz_when_Fp16Ops_l108 = ({1'b1,_zz_when_Fp16Ops_l76[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_1[9 : 0]});
  assign when_Fp16Ops_l108 = _zz_when_Fp16Ops_l108[21];
  always @(*) begin
    if(when_Fp16Ops_l108) begin
      _zz_when_Fp16Ops_l121 = _zz_when_Fp16Ops_l108[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l121 = _zz_when_Fp16Ops_l108[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l108) begin
      _zz_when_Fp16Ops_l121_1 = _zz_when_Fp16Ops_l108[10];
    end else begin
      _zz_when_Fp16Ops_l121_1 = _zz_when_Fp16Ops_l108[9];
    end
  end

  assign _zz_when_Fp16Ops_l121_2 = (_zz__zz_when_Fp16Ops_l121_2 + _zz__zz_when_Fp16Ops_l121_2_1);
  assign when_Fp16Ops_l121 = _zz_when_Fp16Ops_l121_2[10];
  assign _zz_when_Fp16Ops_l128 = ($signed(_zz__zz_when_Fp16Ops_l128) + $signed(_zz__zz_when_Fp16Ops_l128_12));
  always @(*) begin
    if(when_Fp16Ops_l121) begin
      _zz_scale_result_0_2 = 10'h0;
    end else begin
      _zz_scale_result_0_2 = _zz_when_Fp16Ops_l121_2[9 : 0];
    end
  end

  assign when_Fp16Ops_l128 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128));
  assign when_Fp16Ops_l130 = ($signed(_zz_when_Fp16Ops_l128) <= $signed(8'h0));
  assign when_Fp16Ops_l78 = ((_zz_when_Fp16Ops_l78_2 && _zz_when_Fp16Ops_l78_1) || (_zz_when_Fp16Ops_l78 && _zz_when_Fp16Ops_l78_3));
  assign when_Fp16Ops_l80 = (_zz_when_Fp16Ops_l78_2 || _zz_when_Fp16Ops_l78_3);
  assign when_Fp16Ops_l82 = (_zz_when_Fp16Ops_l78 || _zz_when_Fp16Ops_l78_1);
  assign scale_result_0 = _zz_scale_result_0;
  assign _zz_when_Fp16Ops_l76_2 = (((a_lanes_1[14 : 10] == 5'h0) && (a_lanes_1[9 : 0] != 10'h0)) ? {a_lanes_1[15],15'h0} : a_lanes_1);
  assign _zz_when_Fp16Ops_l76_3 = (((b_lanes_0[14 : 10] == 5'h0) && (b_lanes_0[9 : 0] != 10'h0)) ? {b_lanes_0[15],15'h0} : b_lanes_0);
  assign _zz_scale_result_1_1 = (_zz_when_Fp16Ops_l76_2[15] ^ _zz_when_Fp16Ops_l76_3[15]);
  assign _zz_when_Fp16Ops_l78_4 = (_zz_when_Fp16Ops_l76_2[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_5 = (_zz_when_Fp16Ops_l76_3[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_6 = ((_zz_when_Fp16Ops_l76_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_2[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_7 = ((_zz_when_Fp16Ops_l76_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_1 = (((_zz_when_Fp16Ops_l76_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_2[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_3[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_1) begin
      _zz_scale_result_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_1) begin
        _zz_scale_result_1 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_1) begin
          _zz_scale_result_1 = {{_zz_scale_result_1_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_1) begin
            _zz_scale_result_1 = {_zz_scale_result_1_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_1) begin
              _zz_scale_result_1 = {{_zz_scale_result_1_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_1) begin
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

  assign _zz_when_Fp16Ops_l108_1 = ({1'b1,_zz_when_Fp16Ops_l76_2[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_3[9 : 0]});
  assign when_Fp16Ops_l108_1 = _zz_when_Fp16Ops_l108_1[21];
  always @(*) begin
    if(when_Fp16Ops_l108_1) begin
      _zz_when_Fp16Ops_l121_3 = _zz_when_Fp16Ops_l108_1[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l121_3 = _zz_when_Fp16Ops_l108_1[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l108_1) begin
      _zz_when_Fp16Ops_l121_4 = _zz_when_Fp16Ops_l108_1[10];
    end else begin
      _zz_when_Fp16Ops_l121_4 = _zz_when_Fp16Ops_l108_1[9];
    end
  end

  assign _zz_when_Fp16Ops_l121_5 = (_zz__zz_when_Fp16Ops_l121_5 + _zz__zz_when_Fp16Ops_l121_5_1);
  assign when_Fp16Ops_l121_1 = _zz_when_Fp16Ops_l121_5[10];
  assign _zz_when_Fp16Ops_l128_1 = ($signed(_zz__zz_when_Fp16Ops_l128_1_1) + $signed(_zz__zz_when_Fp16Ops_l128_1_13));
  always @(*) begin
    if(when_Fp16Ops_l121_1) begin
      _zz_scale_result_1_2 = 10'h0;
    end else begin
      _zz_scale_result_1_2 = _zz_when_Fp16Ops_l121_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_1 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_1));
  assign when_Fp16Ops_l130_1 = ($signed(_zz_when_Fp16Ops_l128_1) <= $signed(8'h0));
  assign when_Fp16Ops_l78_1 = ((_zz_when_Fp16Ops_l78_6 && _zz_when_Fp16Ops_l78_5) || (_zz_when_Fp16Ops_l78_4 && _zz_when_Fp16Ops_l78_7));
  assign when_Fp16Ops_l80_1 = (_zz_when_Fp16Ops_l78_6 || _zz_when_Fp16Ops_l78_7);
  assign when_Fp16Ops_l82_1 = (_zz_when_Fp16Ops_l78_4 || _zz_when_Fp16Ops_l78_5);
  assign scale_result_1 = _zz_scale_result_1;
  assign _zz_when_Fp16Ops_l76_4 = (((a_lanes_2[14 : 10] == 5'h0) && (a_lanes_2[9 : 0] != 10'h0)) ? {a_lanes_2[15],15'h0} : a_lanes_2);
  assign _zz_when_Fp16Ops_l76_5 = (((b_lanes_0[14 : 10] == 5'h0) && (b_lanes_0[9 : 0] != 10'h0)) ? {b_lanes_0[15],15'h0} : b_lanes_0);
  assign _zz_scale_result_2_1 = (_zz_when_Fp16Ops_l76_4[15] ^ _zz_when_Fp16Ops_l76_5[15]);
  assign _zz_when_Fp16Ops_l78_8 = (_zz_when_Fp16Ops_l76_4[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_9 = (_zz_when_Fp16Ops_l76_5[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_10 = ((_zz_when_Fp16Ops_l76_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_4[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_11 = ((_zz_when_Fp16Ops_l76_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_2 = (((_zz_when_Fp16Ops_l76_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_4[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_5[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_2) begin
      _zz_scale_result_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_2) begin
        _zz_scale_result_2 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_2) begin
          _zz_scale_result_2 = {{_zz_scale_result_2_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_2) begin
            _zz_scale_result_2 = {_zz_scale_result_2_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_2) begin
              _zz_scale_result_2 = {{_zz_scale_result_2_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_2) begin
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

  assign _zz_when_Fp16Ops_l108_2 = ({1'b1,_zz_when_Fp16Ops_l76_4[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_5[9 : 0]});
  assign when_Fp16Ops_l108_2 = _zz_when_Fp16Ops_l108_2[21];
  always @(*) begin
    if(when_Fp16Ops_l108_2) begin
      _zz_when_Fp16Ops_l121_6 = _zz_when_Fp16Ops_l108_2[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l121_6 = _zz_when_Fp16Ops_l108_2[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l108_2) begin
      _zz_when_Fp16Ops_l121_7 = _zz_when_Fp16Ops_l108_2[10];
    end else begin
      _zz_when_Fp16Ops_l121_7 = _zz_when_Fp16Ops_l108_2[9];
    end
  end

  assign _zz_when_Fp16Ops_l121_8 = (_zz__zz_when_Fp16Ops_l121_8 + _zz__zz_when_Fp16Ops_l121_8_1);
  assign when_Fp16Ops_l121_2 = _zz_when_Fp16Ops_l121_8[10];
  assign _zz_when_Fp16Ops_l128_2 = ($signed(_zz__zz_when_Fp16Ops_l128_2_1) + $signed(_zz__zz_when_Fp16Ops_l128_2_13));
  always @(*) begin
    if(when_Fp16Ops_l121_2) begin
      _zz_scale_result_2_2 = 10'h0;
    end else begin
      _zz_scale_result_2_2 = _zz_when_Fp16Ops_l121_8[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_2 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_2));
  assign when_Fp16Ops_l130_2 = ($signed(_zz_when_Fp16Ops_l128_2) <= $signed(8'h0));
  assign when_Fp16Ops_l78_2 = ((_zz_when_Fp16Ops_l78_10 && _zz_when_Fp16Ops_l78_9) || (_zz_when_Fp16Ops_l78_8 && _zz_when_Fp16Ops_l78_11));
  assign when_Fp16Ops_l80_2 = (_zz_when_Fp16Ops_l78_10 || _zz_when_Fp16Ops_l78_11);
  assign when_Fp16Ops_l82_2 = (_zz_when_Fp16Ops_l78_8 || _zz_when_Fp16Ops_l78_9);
  assign scale_result_2 = _zz_scale_result_2;
  assign _zz_when_Fp16Ops_l76_6 = (((a_lanes_3[14 : 10] == 5'h0) && (a_lanes_3[9 : 0] != 10'h0)) ? {a_lanes_3[15],15'h0} : a_lanes_3);
  assign _zz_when_Fp16Ops_l76_7 = (((b_lanes_0[14 : 10] == 5'h0) && (b_lanes_0[9 : 0] != 10'h0)) ? {b_lanes_0[15],15'h0} : b_lanes_0);
  assign _zz_scale_result_3_1 = (_zz_when_Fp16Ops_l76_6[15] ^ _zz_when_Fp16Ops_l76_7[15]);
  assign _zz_when_Fp16Ops_l78_12 = (_zz_when_Fp16Ops_l76_6[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_13 = (_zz_when_Fp16Ops_l76_7[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_14 = ((_zz_when_Fp16Ops_l76_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_6[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_15 = ((_zz_when_Fp16Ops_l76_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_3 = (((_zz_when_Fp16Ops_l76_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_6[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_7[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_3) begin
      _zz_scale_result_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_3) begin
        _zz_scale_result_3 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_3) begin
          _zz_scale_result_3 = {{_zz_scale_result_3_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_3) begin
            _zz_scale_result_3 = {_zz_scale_result_3_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_3) begin
              _zz_scale_result_3 = {{_zz_scale_result_3_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_3) begin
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

  assign _zz_when_Fp16Ops_l108_3 = ({1'b1,_zz_when_Fp16Ops_l76_6[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_7[9 : 0]});
  assign when_Fp16Ops_l108_3 = _zz_when_Fp16Ops_l108_3[21];
  always @(*) begin
    if(when_Fp16Ops_l108_3) begin
      _zz_when_Fp16Ops_l121_9 = _zz_when_Fp16Ops_l108_3[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l121_9 = _zz_when_Fp16Ops_l108_3[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l108_3) begin
      _zz_when_Fp16Ops_l121_10 = _zz_when_Fp16Ops_l108_3[10];
    end else begin
      _zz_when_Fp16Ops_l121_10 = _zz_when_Fp16Ops_l108_3[9];
    end
  end

  assign _zz_when_Fp16Ops_l121_11 = (_zz__zz_when_Fp16Ops_l121_11 + _zz__zz_when_Fp16Ops_l121_11_1);
  assign when_Fp16Ops_l121_3 = _zz_when_Fp16Ops_l121_11[10];
  assign _zz_when_Fp16Ops_l128_3 = ($signed(_zz__zz_when_Fp16Ops_l128_3_1) + $signed(_zz__zz_when_Fp16Ops_l128_3_13));
  always @(*) begin
    if(when_Fp16Ops_l121_3) begin
      _zz_scale_result_3_2 = 10'h0;
    end else begin
      _zz_scale_result_3_2 = _zz_when_Fp16Ops_l121_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_3 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_3));
  assign when_Fp16Ops_l130_3 = ($signed(_zz_when_Fp16Ops_l128_3) <= $signed(8'h0));
  assign when_Fp16Ops_l78_3 = ((_zz_when_Fp16Ops_l78_14 && _zz_when_Fp16Ops_l78_13) || (_zz_when_Fp16Ops_l78_12 && _zz_when_Fp16Ops_l78_15));
  assign when_Fp16Ops_l80_3 = (_zz_when_Fp16Ops_l78_14 || _zz_when_Fp16Ops_l78_15);
  assign when_Fp16Ops_l82_3 = (_zz_when_Fp16Ops_l78_12 || _zz_when_Fp16Ops_l78_13);
  assign scale_result_3 = _zz_scale_result_3;
  assign _zz_when_Fp16Ops_l76_8 = (((a_lanes_4[14 : 10] == 5'h0) && (a_lanes_4[9 : 0] != 10'h0)) ? {a_lanes_4[15],15'h0} : a_lanes_4);
  assign _zz_when_Fp16Ops_l76_9 = (((b_lanes_0[14 : 10] == 5'h0) && (b_lanes_0[9 : 0] != 10'h0)) ? {b_lanes_0[15],15'h0} : b_lanes_0);
  assign _zz_scale_result_4_1 = (_zz_when_Fp16Ops_l76_8[15] ^ _zz_when_Fp16Ops_l76_9[15]);
  assign _zz_when_Fp16Ops_l78_16 = (_zz_when_Fp16Ops_l76_8[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_17 = (_zz_when_Fp16Ops_l76_9[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_18 = ((_zz_when_Fp16Ops_l76_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_8[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_19 = ((_zz_when_Fp16Ops_l76_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_9[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_4 = (((_zz_when_Fp16Ops_l76_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_8[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_9[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_4) begin
      _zz_scale_result_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_4) begin
        _zz_scale_result_4 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_4) begin
          _zz_scale_result_4 = {{_zz_scale_result_4_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_4) begin
            _zz_scale_result_4 = {_zz_scale_result_4_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_4) begin
              _zz_scale_result_4 = {{_zz_scale_result_4_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_4) begin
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

  assign _zz_when_Fp16Ops_l108_4 = ({1'b1,_zz_when_Fp16Ops_l76_8[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_9[9 : 0]});
  assign when_Fp16Ops_l108_4 = _zz_when_Fp16Ops_l108_4[21];
  always @(*) begin
    if(when_Fp16Ops_l108_4) begin
      _zz_when_Fp16Ops_l121_12 = _zz_when_Fp16Ops_l108_4[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l121_12 = _zz_when_Fp16Ops_l108_4[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l108_4) begin
      _zz_when_Fp16Ops_l121_13 = _zz_when_Fp16Ops_l108_4[10];
    end else begin
      _zz_when_Fp16Ops_l121_13 = _zz_when_Fp16Ops_l108_4[9];
    end
  end

  assign _zz_when_Fp16Ops_l121_14 = (_zz__zz_when_Fp16Ops_l121_14 + _zz__zz_when_Fp16Ops_l121_14_1);
  assign when_Fp16Ops_l121_4 = _zz_when_Fp16Ops_l121_14[10];
  assign _zz_when_Fp16Ops_l128_4 = ($signed(_zz__zz_when_Fp16Ops_l128_4_1) + $signed(_zz__zz_when_Fp16Ops_l128_4_13));
  always @(*) begin
    if(when_Fp16Ops_l121_4) begin
      _zz_scale_result_4_2 = 10'h0;
    end else begin
      _zz_scale_result_4_2 = _zz_when_Fp16Ops_l121_14[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_4 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_4));
  assign when_Fp16Ops_l130_4 = ($signed(_zz_when_Fp16Ops_l128_4) <= $signed(8'h0));
  assign when_Fp16Ops_l78_4 = ((_zz_when_Fp16Ops_l78_18 && _zz_when_Fp16Ops_l78_17) || (_zz_when_Fp16Ops_l78_16 && _zz_when_Fp16Ops_l78_19));
  assign when_Fp16Ops_l80_4 = (_zz_when_Fp16Ops_l78_18 || _zz_when_Fp16Ops_l78_19);
  assign when_Fp16Ops_l82_4 = (_zz_when_Fp16Ops_l78_16 || _zz_when_Fp16Ops_l78_17);
  assign scale_result_4 = _zz_scale_result_4;
  assign _zz_when_Fp16Ops_l76_10 = (((a_lanes_5[14 : 10] == 5'h0) && (a_lanes_5[9 : 0] != 10'h0)) ? {a_lanes_5[15],15'h0} : a_lanes_5);
  assign _zz_when_Fp16Ops_l76_11 = (((b_lanes_0[14 : 10] == 5'h0) && (b_lanes_0[9 : 0] != 10'h0)) ? {b_lanes_0[15],15'h0} : b_lanes_0);
  assign _zz_scale_result_5_1 = (_zz_when_Fp16Ops_l76_10[15] ^ _zz_when_Fp16Ops_l76_11[15]);
  assign _zz_when_Fp16Ops_l78_20 = (_zz_when_Fp16Ops_l76_10[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_21 = (_zz_when_Fp16Ops_l76_11[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_22 = ((_zz_when_Fp16Ops_l76_10[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_10[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_23 = ((_zz_when_Fp16Ops_l76_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_11[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_5 = (((_zz_when_Fp16Ops_l76_10[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_10[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_11[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_5) begin
      _zz_scale_result_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_5) begin
        _zz_scale_result_5 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_5) begin
          _zz_scale_result_5 = {{_zz_scale_result_5_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_5) begin
            _zz_scale_result_5 = {_zz_scale_result_5_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_5) begin
              _zz_scale_result_5 = {{_zz_scale_result_5_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_5) begin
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

  assign _zz_when_Fp16Ops_l108_5 = ({1'b1,_zz_when_Fp16Ops_l76_10[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_11[9 : 0]});
  assign when_Fp16Ops_l108_5 = _zz_when_Fp16Ops_l108_5[21];
  always @(*) begin
    if(when_Fp16Ops_l108_5) begin
      _zz_when_Fp16Ops_l121_15 = _zz_when_Fp16Ops_l108_5[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l121_15 = _zz_when_Fp16Ops_l108_5[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l108_5) begin
      _zz_when_Fp16Ops_l121_16 = _zz_when_Fp16Ops_l108_5[10];
    end else begin
      _zz_when_Fp16Ops_l121_16 = _zz_when_Fp16Ops_l108_5[9];
    end
  end

  assign _zz_when_Fp16Ops_l121_17 = (_zz__zz_when_Fp16Ops_l121_17 + _zz__zz_when_Fp16Ops_l121_17_1);
  assign when_Fp16Ops_l121_5 = _zz_when_Fp16Ops_l121_17[10];
  assign _zz_when_Fp16Ops_l128_5 = ($signed(_zz__zz_when_Fp16Ops_l128_5_1) + $signed(_zz__zz_when_Fp16Ops_l128_5_13));
  always @(*) begin
    if(when_Fp16Ops_l121_5) begin
      _zz_scale_result_5_2 = 10'h0;
    end else begin
      _zz_scale_result_5_2 = _zz_when_Fp16Ops_l121_17[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_5 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_5));
  assign when_Fp16Ops_l130_5 = ($signed(_zz_when_Fp16Ops_l128_5) <= $signed(8'h0));
  assign when_Fp16Ops_l78_5 = ((_zz_when_Fp16Ops_l78_22 && _zz_when_Fp16Ops_l78_21) || (_zz_when_Fp16Ops_l78_20 && _zz_when_Fp16Ops_l78_23));
  assign when_Fp16Ops_l80_5 = (_zz_when_Fp16Ops_l78_22 || _zz_when_Fp16Ops_l78_23);
  assign when_Fp16Ops_l82_5 = (_zz_when_Fp16Ops_l78_20 || _zz_when_Fp16Ops_l78_21);
  assign scale_result_5 = _zz_scale_result_5;
  assign _zz_when_Fp16Ops_l76_12 = (((a_lanes_6[14 : 10] == 5'h0) && (a_lanes_6[9 : 0] != 10'h0)) ? {a_lanes_6[15],15'h0} : a_lanes_6);
  assign _zz_when_Fp16Ops_l76_13 = (((b_lanes_0[14 : 10] == 5'h0) && (b_lanes_0[9 : 0] != 10'h0)) ? {b_lanes_0[15],15'h0} : b_lanes_0);
  assign _zz_scale_result_6_1 = (_zz_when_Fp16Ops_l76_12[15] ^ _zz_when_Fp16Ops_l76_13[15]);
  assign _zz_when_Fp16Ops_l78_24 = (_zz_when_Fp16Ops_l76_12[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_25 = (_zz_when_Fp16Ops_l76_13[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_26 = ((_zz_when_Fp16Ops_l76_12[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_12[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_27 = ((_zz_when_Fp16Ops_l76_13[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_13[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_6 = (((_zz_when_Fp16Ops_l76_12[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_12[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_13[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_13[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_6) begin
      _zz_scale_result_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_6) begin
        _zz_scale_result_6 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_6) begin
          _zz_scale_result_6 = {{_zz_scale_result_6_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_6) begin
            _zz_scale_result_6 = {_zz_scale_result_6_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_6) begin
              _zz_scale_result_6 = {{_zz_scale_result_6_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_6) begin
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

  assign _zz_when_Fp16Ops_l108_6 = ({1'b1,_zz_when_Fp16Ops_l76_12[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_13[9 : 0]});
  assign when_Fp16Ops_l108_6 = _zz_when_Fp16Ops_l108_6[21];
  always @(*) begin
    if(when_Fp16Ops_l108_6) begin
      _zz_when_Fp16Ops_l121_18 = _zz_when_Fp16Ops_l108_6[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l121_18 = _zz_when_Fp16Ops_l108_6[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l108_6) begin
      _zz_when_Fp16Ops_l121_19 = _zz_when_Fp16Ops_l108_6[10];
    end else begin
      _zz_when_Fp16Ops_l121_19 = _zz_when_Fp16Ops_l108_6[9];
    end
  end

  assign _zz_when_Fp16Ops_l121_20 = (_zz__zz_when_Fp16Ops_l121_20 + _zz__zz_when_Fp16Ops_l121_20_1);
  assign when_Fp16Ops_l121_6 = _zz_when_Fp16Ops_l121_20[10];
  assign _zz_when_Fp16Ops_l128_6 = ($signed(_zz__zz_when_Fp16Ops_l128_6_1) + $signed(_zz__zz_when_Fp16Ops_l128_6_13));
  always @(*) begin
    if(when_Fp16Ops_l121_6) begin
      _zz_scale_result_6_2 = 10'h0;
    end else begin
      _zz_scale_result_6_2 = _zz_when_Fp16Ops_l121_20[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_6 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_6));
  assign when_Fp16Ops_l130_6 = ($signed(_zz_when_Fp16Ops_l128_6) <= $signed(8'h0));
  assign when_Fp16Ops_l78_6 = ((_zz_when_Fp16Ops_l78_26 && _zz_when_Fp16Ops_l78_25) || (_zz_when_Fp16Ops_l78_24 && _zz_when_Fp16Ops_l78_27));
  assign when_Fp16Ops_l80_6 = (_zz_when_Fp16Ops_l78_26 || _zz_when_Fp16Ops_l78_27);
  assign when_Fp16Ops_l82_6 = (_zz_when_Fp16Ops_l78_24 || _zz_when_Fp16Ops_l78_25);
  assign scale_result_6 = _zz_scale_result_6;
  assign _zz_when_Fp16Ops_l76_14 = (((a_lanes_7[14 : 10] == 5'h0) && (a_lanes_7[9 : 0] != 10'h0)) ? {a_lanes_7[15],15'h0} : a_lanes_7);
  assign _zz_when_Fp16Ops_l76_15 = (((b_lanes_0[14 : 10] == 5'h0) && (b_lanes_0[9 : 0] != 10'h0)) ? {b_lanes_0[15],15'h0} : b_lanes_0);
  assign _zz_scale_result_7_1 = (_zz_when_Fp16Ops_l76_14[15] ^ _zz_when_Fp16Ops_l76_15[15]);
  assign _zz_when_Fp16Ops_l78_28 = (_zz_when_Fp16Ops_l76_14[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_29 = (_zz_when_Fp16Ops_l76_15[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_30 = ((_zz_when_Fp16Ops_l76_14[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_14[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_31 = ((_zz_when_Fp16Ops_l76_15[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_15[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_7 = (((_zz_when_Fp16Ops_l76_14[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_14[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_15[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_15[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_7) begin
      _zz_scale_result_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_7) begin
        _zz_scale_result_7 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_7) begin
          _zz_scale_result_7 = {{_zz_scale_result_7_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_7) begin
            _zz_scale_result_7 = {_zz_scale_result_7_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_7) begin
              _zz_scale_result_7 = {{_zz_scale_result_7_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_7) begin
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

  assign _zz_when_Fp16Ops_l108_7 = ({1'b1,_zz_when_Fp16Ops_l76_14[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_15[9 : 0]});
  assign when_Fp16Ops_l108_7 = _zz_when_Fp16Ops_l108_7[21];
  always @(*) begin
    if(when_Fp16Ops_l108_7) begin
      _zz_when_Fp16Ops_l121_21 = _zz_when_Fp16Ops_l108_7[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l121_21 = _zz_when_Fp16Ops_l108_7[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l108_7) begin
      _zz_when_Fp16Ops_l121_22 = _zz_when_Fp16Ops_l108_7[10];
    end else begin
      _zz_when_Fp16Ops_l121_22 = _zz_when_Fp16Ops_l108_7[9];
    end
  end

  assign _zz_when_Fp16Ops_l121_23 = (_zz__zz_when_Fp16Ops_l121_23 + _zz__zz_when_Fp16Ops_l121_23_1);
  assign when_Fp16Ops_l121_7 = _zz_when_Fp16Ops_l121_23[10];
  assign _zz_when_Fp16Ops_l128_7 = ($signed(_zz__zz_when_Fp16Ops_l128_7_1) + $signed(_zz__zz_when_Fp16Ops_l128_7_13));
  always @(*) begin
    if(when_Fp16Ops_l121_7) begin
      _zz_scale_result_7_2 = 10'h0;
    end else begin
      _zz_scale_result_7_2 = _zz_when_Fp16Ops_l121_23[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_7 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_7));
  assign when_Fp16Ops_l130_7 = ($signed(_zz_when_Fp16Ops_l128_7) <= $signed(8'h0));
  assign when_Fp16Ops_l78_7 = ((_zz_when_Fp16Ops_l78_30 && _zz_when_Fp16Ops_l78_29) || (_zz_when_Fp16Ops_l78_28 && _zz_when_Fp16Ops_l78_31));
  assign when_Fp16Ops_l80_7 = (_zz_when_Fp16Ops_l78_30 || _zz_when_Fp16Ops_l78_31);
  assign when_Fp16Ops_l82_7 = (_zz_when_Fp16Ops_l78_28 || _zz_when_Fp16Ops_l78_29);
  assign scale_result_7 = _zz_scale_result_7;
  assign _zz_when_VecAlu_l166 = b_lanes_0[15];
  assign _zz_when_VecAlu_l166_1 = a_lanes_0[15];
  assign _zz_when_VecAlu_l166_2 = b_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l166_3 = a_lanes_0[14 : 0];
  assign when_VecAlu_l166 = (((((! _zz_when_VecAlu_l166) && _zz_when_VecAlu_l166_1) && (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_0[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l166) && (! _zz_when_VecAlu_l166_1)) && (_zz_when_VecAlu_l166_3 < _zz_when_VecAlu_l166_2))) || ((_zz_when_VecAlu_l166 && _zz_when_VecAlu_l166_1) && (_zz_when_VecAlu_l166_2 < _zz_when_VecAlu_l166_3)));
  assign _zz_when_VecAlu_l168 = a_lanes_0[15];
  assign _zz_when_VecAlu_l168_1 = b_lanes_1[15];
  assign _zz_when_VecAlu_l168_2 = a_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l168_3 = b_lanes_1[14 : 0];
  assign when_VecAlu_l168 = (((((! _zz_when_VecAlu_l168) && _zz_when_VecAlu_l168_1) && (! ((a_lanes_0[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l168) && (! _zz_when_VecAlu_l168_1)) && (_zz_when_VecAlu_l168_3 < _zz_when_VecAlu_l168_2))) || ((_zz_when_VecAlu_l168 && _zz_when_VecAlu_l168_1) && (_zz_when_VecAlu_l168_2 < _zz_when_VecAlu_l168_3)));
  always @(*) begin
    if(when_VecAlu_l166) begin
      clamp_result_0 = b_lanes_0;
    end else begin
      if(when_VecAlu_l168) begin
        clamp_result_0 = b_lanes_1;
      end else begin
        clamp_result_0 = a_lanes_0;
      end
    end
  end

  assign _zz_when_VecAlu_l166_4 = b_lanes_0[15];
  assign _zz_when_VecAlu_l166_5 = a_lanes_1[15];
  assign _zz_when_VecAlu_l166_6 = b_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l166_7 = a_lanes_1[14 : 0];
  assign when_VecAlu_l166_1 = (((((! _zz_when_VecAlu_l166_4) && _zz_when_VecAlu_l166_5) && (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_1[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l166_4) && (! _zz_when_VecAlu_l166_5)) && (_zz_when_VecAlu_l166_7 < _zz_when_VecAlu_l166_6))) || ((_zz_when_VecAlu_l166_4 && _zz_when_VecAlu_l166_5) && (_zz_when_VecAlu_l166_6 < _zz_when_VecAlu_l166_7)));
  assign _zz_when_VecAlu_l168_4 = a_lanes_1[15];
  assign _zz_when_VecAlu_l168_5 = b_lanes_1[15];
  assign _zz_when_VecAlu_l168_6 = a_lanes_1[14 : 0];
  assign _zz_when_VecAlu_l168_7 = b_lanes_1[14 : 0];
  assign when_VecAlu_l168_1 = (((((! _zz_when_VecAlu_l168_4) && _zz_when_VecAlu_l168_5) && (! ((a_lanes_1[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l168_4) && (! _zz_when_VecAlu_l168_5)) && (_zz_when_VecAlu_l168_7 < _zz_when_VecAlu_l168_6))) || ((_zz_when_VecAlu_l168_4 && _zz_when_VecAlu_l168_5) && (_zz_when_VecAlu_l168_6 < _zz_when_VecAlu_l168_7)));
  always @(*) begin
    if(when_VecAlu_l166_1) begin
      clamp_result_1 = b_lanes_0;
    end else begin
      if(when_VecAlu_l168_1) begin
        clamp_result_1 = b_lanes_1;
      end else begin
        clamp_result_1 = a_lanes_1;
      end
    end
  end

  assign _zz_when_VecAlu_l166_8 = b_lanes_0[15];
  assign _zz_when_VecAlu_l166_9 = a_lanes_2[15];
  assign _zz_when_VecAlu_l166_10 = b_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l166_11 = a_lanes_2[14 : 0];
  assign when_VecAlu_l166_2 = (((((! _zz_when_VecAlu_l166_8) && _zz_when_VecAlu_l166_9) && (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_2[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l166_8) && (! _zz_when_VecAlu_l166_9)) && (_zz_when_VecAlu_l166_11 < _zz_when_VecAlu_l166_10))) || ((_zz_when_VecAlu_l166_8 && _zz_when_VecAlu_l166_9) && (_zz_when_VecAlu_l166_10 < _zz_when_VecAlu_l166_11)));
  assign _zz_when_VecAlu_l168_8 = a_lanes_2[15];
  assign _zz_when_VecAlu_l168_9 = b_lanes_1[15];
  assign _zz_when_VecAlu_l168_10 = a_lanes_2[14 : 0];
  assign _zz_when_VecAlu_l168_11 = b_lanes_1[14 : 0];
  assign when_VecAlu_l168_2 = (((((! _zz_when_VecAlu_l168_8) && _zz_when_VecAlu_l168_9) && (! ((a_lanes_2[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l168_8) && (! _zz_when_VecAlu_l168_9)) && (_zz_when_VecAlu_l168_11 < _zz_when_VecAlu_l168_10))) || ((_zz_when_VecAlu_l168_8 && _zz_when_VecAlu_l168_9) && (_zz_when_VecAlu_l168_10 < _zz_when_VecAlu_l168_11)));
  always @(*) begin
    if(when_VecAlu_l166_2) begin
      clamp_result_2 = b_lanes_0;
    end else begin
      if(when_VecAlu_l168_2) begin
        clamp_result_2 = b_lanes_1;
      end else begin
        clamp_result_2 = a_lanes_2;
      end
    end
  end

  assign _zz_when_VecAlu_l166_12 = b_lanes_0[15];
  assign _zz_when_VecAlu_l166_13 = a_lanes_3[15];
  assign _zz_when_VecAlu_l166_14 = b_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l166_15 = a_lanes_3[14 : 0];
  assign when_VecAlu_l166_3 = (((((! _zz_when_VecAlu_l166_12) && _zz_when_VecAlu_l166_13) && (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_3[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l166_12) && (! _zz_when_VecAlu_l166_13)) && (_zz_when_VecAlu_l166_15 < _zz_when_VecAlu_l166_14))) || ((_zz_when_VecAlu_l166_12 && _zz_when_VecAlu_l166_13) && (_zz_when_VecAlu_l166_14 < _zz_when_VecAlu_l166_15)));
  assign _zz_when_VecAlu_l168_12 = a_lanes_3[15];
  assign _zz_when_VecAlu_l168_13 = b_lanes_1[15];
  assign _zz_when_VecAlu_l168_14 = a_lanes_3[14 : 0];
  assign _zz_when_VecAlu_l168_15 = b_lanes_1[14 : 0];
  assign when_VecAlu_l168_3 = (((((! _zz_when_VecAlu_l168_12) && _zz_when_VecAlu_l168_13) && (! ((a_lanes_3[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l168_12) && (! _zz_when_VecAlu_l168_13)) && (_zz_when_VecAlu_l168_15 < _zz_when_VecAlu_l168_14))) || ((_zz_when_VecAlu_l168_12 && _zz_when_VecAlu_l168_13) && (_zz_when_VecAlu_l168_14 < _zz_when_VecAlu_l168_15)));
  always @(*) begin
    if(when_VecAlu_l166_3) begin
      clamp_result_3 = b_lanes_0;
    end else begin
      if(when_VecAlu_l168_3) begin
        clamp_result_3 = b_lanes_1;
      end else begin
        clamp_result_3 = a_lanes_3;
      end
    end
  end

  assign _zz_when_VecAlu_l166_16 = b_lanes_0[15];
  assign _zz_when_VecAlu_l166_17 = a_lanes_4[15];
  assign _zz_when_VecAlu_l166_18 = b_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l166_19 = a_lanes_4[14 : 0];
  assign when_VecAlu_l166_4 = (((((! _zz_when_VecAlu_l166_16) && _zz_when_VecAlu_l166_17) && (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_4[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l166_16) && (! _zz_when_VecAlu_l166_17)) && (_zz_when_VecAlu_l166_19 < _zz_when_VecAlu_l166_18))) || ((_zz_when_VecAlu_l166_16 && _zz_when_VecAlu_l166_17) && (_zz_when_VecAlu_l166_18 < _zz_when_VecAlu_l166_19)));
  assign _zz_when_VecAlu_l168_16 = a_lanes_4[15];
  assign _zz_when_VecAlu_l168_17 = b_lanes_1[15];
  assign _zz_when_VecAlu_l168_18 = a_lanes_4[14 : 0];
  assign _zz_when_VecAlu_l168_19 = b_lanes_1[14 : 0];
  assign when_VecAlu_l168_4 = (((((! _zz_when_VecAlu_l168_16) && _zz_when_VecAlu_l168_17) && (! ((a_lanes_4[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l168_16) && (! _zz_when_VecAlu_l168_17)) && (_zz_when_VecAlu_l168_19 < _zz_when_VecAlu_l168_18))) || ((_zz_when_VecAlu_l168_16 && _zz_when_VecAlu_l168_17) && (_zz_when_VecAlu_l168_18 < _zz_when_VecAlu_l168_19)));
  always @(*) begin
    if(when_VecAlu_l166_4) begin
      clamp_result_4 = b_lanes_0;
    end else begin
      if(when_VecAlu_l168_4) begin
        clamp_result_4 = b_lanes_1;
      end else begin
        clamp_result_4 = a_lanes_4;
      end
    end
  end

  assign _zz_when_VecAlu_l166_20 = b_lanes_0[15];
  assign _zz_when_VecAlu_l166_21 = a_lanes_5[15];
  assign _zz_when_VecAlu_l166_22 = b_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l166_23 = a_lanes_5[14 : 0];
  assign when_VecAlu_l166_5 = (((((! _zz_when_VecAlu_l166_20) && _zz_when_VecAlu_l166_21) && (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_5[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l166_20) && (! _zz_when_VecAlu_l166_21)) && (_zz_when_VecAlu_l166_23 < _zz_when_VecAlu_l166_22))) || ((_zz_when_VecAlu_l166_20 && _zz_when_VecAlu_l166_21) && (_zz_when_VecAlu_l166_22 < _zz_when_VecAlu_l166_23)));
  assign _zz_when_VecAlu_l168_20 = a_lanes_5[15];
  assign _zz_when_VecAlu_l168_21 = b_lanes_1[15];
  assign _zz_when_VecAlu_l168_22 = a_lanes_5[14 : 0];
  assign _zz_when_VecAlu_l168_23 = b_lanes_1[14 : 0];
  assign when_VecAlu_l168_5 = (((((! _zz_when_VecAlu_l168_20) && _zz_when_VecAlu_l168_21) && (! ((a_lanes_5[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l168_20) && (! _zz_when_VecAlu_l168_21)) && (_zz_when_VecAlu_l168_23 < _zz_when_VecAlu_l168_22))) || ((_zz_when_VecAlu_l168_20 && _zz_when_VecAlu_l168_21) && (_zz_when_VecAlu_l168_22 < _zz_when_VecAlu_l168_23)));
  always @(*) begin
    if(when_VecAlu_l166_5) begin
      clamp_result_5 = b_lanes_0;
    end else begin
      if(when_VecAlu_l168_5) begin
        clamp_result_5 = b_lanes_1;
      end else begin
        clamp_result_5 = a_lanes_5;
      end
    end
  end

  assign _zz_when_VecAlu_l166_24 = b_lanes_0[15];
  assign _zz_when_VecAlu_l166_25 = a_lanes_6[15];
  assign _zz_when_VecAlu_l166_26 = b_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l166_27 = a_lanes_6[14 : 0];
  assign when_VecAlu_l166_6 = (((((! _zz_when_VecAlu_l166_24) && _zz_when_VecAlu_l166_25) && (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_6[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l166_24) && (! _zz_when_VecAlu_l166_25)) && (_zz_when_VecAlu_l166_27 < _zz_when_VecAlu_l166_26))) || ((_zz_when_VecAlu_l166_24 && _zz_when_VecAlu_l166_25) && (_zz_when_VecAlu_l166_26 < _zz_when_VecAlu_l166_27)));
  assign _zz_when_VecAlu_l168_24 = a_lanes_6[15];
  assign _zz_when_VecAlu_l168_25 = b_lanes_1[15];
  assign _zz_when_VecAlu_l168_26 = a_lanes_6[14 : 0];
  assign _zz_when_VecAlu_l168_27 = b_lanes_1[14 : 0];
  assign when_VecAlu_l168_6 = (((((! _zz_when_VecAlu_l168_24) && _zz_when_VecAlu_l168_25) && (! ((a_lanes_6[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l168_24) && (! _zz_when_VecAlu_l168_25)) && (_zz_when_VecAlu_l168_27 < _zz_when_VecAlu_l168_26))) || ((_zz_when_VecAlu_l168_24 && _zz_when_VecAlu_l168_25) && (_zz_when_VecAlu_l168_26 < _zz_when_VecAlu_l168_27)));
  always @(*) begin
    if(when_VecAlu_l166_6) begin
      clamp_result_6 = b_lanes_0;
    end else begin
      if(when_VecAlu_l168_6) begin
        clamp_result_6 = b_lanes_1;
      end else begin
        clamp_result_6 = a_lanes_6;
      end
    end
  end

  assign _zz_when_VecAlu_l166_28 = b_lanes_0[15];
  assign _zz_when_VecAlu_l166_29 = a_lanes_7[15];
  assign _zz_when_VecAlu_l166_30 = b_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l166_31 = a_lanes_7[14 : 0];
  assign when_VecAlu_l166_7 = (((((! _zz_when_VecAlu_l166_28) && _zz_when_VecAlu_l166_29) && (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_7[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l166_28) && (! _zz_when_VecAlu_l166_29)) && (_zz_when_VecAlu_l166_31 < _zz_when_VecAlu_l166_30))) || ((_zz_when_VecAlu_l166_28 && _zz_when_VecAlu_l166_29) && (_zz_when_VecAlu_l166_30 < _zz_when_VecAlu_l166_31)));
  assign _zz_when_VecAlu_l168_28 = a_lanes_7[15];
  assign _zz_when_VecAlu_l168_29 = b_lanes_1[15];
  assign _zz_when_VecAlu_l168_30 = a_lanes_7[14 : 0];
  assign _zz_when_VecAlu_l168_31 = b_lanes_1[14 : 0];
  assign when_VecAlu_l168_7 = (((((! _zz_when_VecAlu_l168_28) && _zz_when_VecAlu_l168_29) && (! ((a_lanes_7[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)))) || (((! _zz_when_VecAlu_l168_28) && (! _zz_when_VecAlu_l168_29)) && (_zz_when_VecAlu_l168_31 < _zz_when_VecAlu_l168_30))) || ((_zz_when_VecAlu_l168_28 && _zz_when_VecAlu_l168_29) && (_zz_when_VecAlu_l168_30 < _zz_when_VecAlu_l168_31)));
  always @(*) begin
    if(when_VecAlu_l166_7) begin
      clamp_result_7 = b_lanes_0;
    end else begin
      if(when_VecAlu_l168_7) begin
        clamp_result_7 = b_lanes_1;
      end else begin
        clamp_result_7 = a_lanes_7;
      end
    end
  end

  assign _zz_when_VecAlu_l189 = a_lanes_0[3 : 0];
  assign when_VecAlu_l189 = _zz_when_VecAlu_l189[3];
  always @(*) begin
    if(when_VecAlu_l189) begin
      switch_VecAlu_l208 = _zz_switch_VecAlu_l208[3 : 0];
    end else begin
      switch_VecAlu_l208 = _zz_when_VecAlu_l189;
    end
  end

  always @(*) begin
    case(switch_VecAlu_l208)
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

  assign cast_i4_f16_result_0 = {when_VecAlu_l189,_zz_cast_i4_f16_result_0};
  assign _zz_when_VecAlu_l189_1 = a_lanes_1[3 : 0];
  assign when_VecAlu_l189_1 = _zz_when_VecAlu_l189_1[3];
  always @(*) begin
    if(when_VecAlu_l189_1) begin
      switch_VecAlu_l208_1 = _zz_switch_VecAlu_l208_1[3 : 0];
    end else begin
      switch_VecAlu_l208_1 = _zz_when_VecAlu_l189_1;
    end
  end

  always @(*) begin
    case(switch_VecAlu_l208_1)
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

  assign cast_i4_f16_result_1 = {when_VecAlu_l189_1,_zz_cast_i4_f16_result_1};
  assign _zz_when_VecAlu_l189_2 = a_lanes_2[3 : 0];
  assign when_VecAlu_l189_2 = _zz_when_VecAlu_l189_2[3];
  always @(*) begin
    if(when_VecAlu_l189_2) begin
      switch_VecAlu_l208_2 = _zz_switch_VecAlu_l208_2[3 : 0];
    end else begin
      switch_VecAlu_l208_2 = _zz_when_VecAlu_l189_2;
    end
  end

  always @(*) begin
    case(switch_VecAlu_l208_2)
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

  assign cast_i4_f16_result_2 = {when_VecAlu_l189_2,_zz_cast_i4_f16_result_2};
  assign _zz_when_VecAlu_l189_3 = a_lanes_3[3 : 0];
  assign when_VecAlu_l189_3 = _zz_when_VecAlu_l189_3[3];
  always @(*) begin
    if(when_VecAlu_l189_3) begin
      switch_VecAlu_l208_3 = _zz_switch_VecAlu_l208_3[3 : 0];
    end else begin
      switch_VecAlu_l208_3 = _zz_when_VecAlu_l189_3;
    end
  end

  always @(*) begin
    case(switch_VecAlu_l208_3)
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

  assign cast_i4_f16_result_3 = {when_VecAlu_l189_3,_zz_cast_i4_f16_result_3};
  assign _zz_when_VecAlu_l189_4 = a_lanes_4[3 : 0];
  assign when_VecAlu_l189_4 = _zz_when_VecAlu_l189_4[3];
  always @(*) begin
    if(when_VecAlu_l189_4) begin
      switch_VecAlu_l208_4 = _zz_switch_VecAlu_l208_4[3 : 0];
    end else begin
      switch_VecAlu_l208_4 = _zz_when_VecAlu_l189_4;
    end
  end

  always @(*) begin
    case(switch_VecAlu_l208_4)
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

  assign cast_i4_f16_result_4 = {when_VecAlu_l189_4,_zz_cast_i4_f16_result_4};
  assign _zz_when_VecAlu_l189_5 = a_lanes_5[3 : 0];
  assign when_VecAlu_l189_5 = _zz_when_VecAlu_l189_5[3];
  always @(*) begin
    if(when_VecAlu_l189_5) begin
      switch_VecAlu_l208_5 = _zz_switch_VecAlu_l208_5[3 : 0];
    end else begin
      switch_VecAlu_l208_5 = _zz_when_VecAlu_l189_5;
    end
  end

  always @(*) begin
    case(switch_VecAlu_l208_5)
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

  assign cast_i4_f16_result_5 = {when_VecAlu_l189_5,_zz_cast_i4_f16_result_5};
  assign _zz_when_VecAlu_l189_6 = a_lanes_6[3 : 0];
  assign when_VecAlu_l189_6 = _zz_when_VecAlu_l189_6[3];
  always @(*) begin
    if(when_VecAlu_l189_6) begin
      switch_VecAlu_l208_6 = _zz_switch_VecAlu_l208_6[3 : 0];
    end else begin
      switch_VecAlu_l208_6 = _zz_when_VecAlu_l189_6;
    end
  end

  always @(*) begin
    case(switch_VecAlu_l208_6)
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

  assign cast_i4_f16_result_6 = {when_VecAlu_l189_6,_zz_cast_i4_f16_result_6};
  assign _zz_when_VecAlu_l189_7 = a_lanes_7[3 : 0];
  assign when_VecAlu_l189_7 = _zz_when_VecAlu_l189_7[3];
  always @(*) begin
    if(when_VecAlu_l189_7) begin
      switch_VecAlu_l208_7 = _zz_switch_VecAlu_l208_7[3 : 0];
    end else begin
      switch_VecAlu_l208_7 = _zz_when_VecAlu_l189_7;
    end
  end

  always @(*) begin
    case(switch_VecAlu_l208_7)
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

  assign cast_i4_f16_result_7 = {when_VecAlu_l189_7,_zz_cast_i4_f16_result_7};
  assign when_VecAlu_l278 = a_lanes_0[15];
  assign when_VecAlu_l290 = (a_lanes_0[14 : 0] == 15'h0);
  assign _zz_when_VecAlu_l266 = {1'b0,a_lanes_0[14 : 0]};
  always @(*) begin
    _zz_cast_f16_i4_result_0 = 4'b1000;
    if(when_VecAlu_l266) begin
      _zz_cast_f16_i4_result_0 = 4'b0000;
    end else begin
      if(when_VecAlu_l267) begin
        _zz_cast_f16_i4_result_0 = 4'b0001;
      end else begin
        if(when_VecAlu_l268) begin
          _zz_cast_f16_i4_result_0 = 4'b0010;
        end else begin
          if(when_VecAlu_l269) begin
            _zz_cast_f16_i4_result_0 = 4'b0011;
          end else begin
            if(when_VecAlu_l270) begin
              _zz_cast_f16_i4_result_0 = 4'b0100;
            end else begin
              if(when_VecAlu_l271) begin
                _zz_cast_f16_i4_result_0 = 4'b0101;
              end else begin
                if(when_VecAlu_l272) begin
                  _zz_cast_f16_i4_result_0 = 4'b0110;
                end else begin
                  if(when_VecAlu_l273) begin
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

  assign when_VecAlu_l266 = (_zz_when_VecAlu_l266[14 : 0] < 15'h3800);
  assign when_VecAlu_l267 = (_zz_when_VecAlu_l266[14 : 0] < 15'h3e00);
  assign when_VecAlu_l268 = (_zz_when_VecAlu_l266[14 : 0] < 15'h4100);
  assign when_VecAlu_l269 = (_zz_when_VecAlu_l266[14 : 0] < 15'h4300);
  assign when_VecAlu_l270 = (_zz_when_VecAlu_l266[14 : 0] < 15'h4480);
  assign when_VecAlu_l271 = (_zz_when_VecAlu_l266[14 : 0] < 15'h4580);
  assign when_VecAlu_l272 = (_zz_when_VecAlu_l266[14 : 0] < 15'h4680);
  assign when_VecAlu_l273 = (_zz_when_VecAlu_l266[14 : 0] < 15'h4780);
  assign _zz_cast_f16_i4_result_0_2 = 4'b1000;
  always @(*) begin
    if(when_VecAlu_l278) begin
      _zz_cast_f16_i4_result_0_1 = ((_zz_cast_f16_i4_result_0 < _zz_cast_f16_i4_result_0_2) ? _zz_cast_f16_i4_result_0 : _zz_cast_f16_i4_result_0_2);
    end else begin
      _zz_cast_f16_i4_result_0_1 = ((_zz_cast_f16_i4_result_0 < _zz_cast_f16_i4_result_0_3) ? _zz_cast_f16_i4_result_0 : _zz_cast_f16_i4_result_0_3);
    end
  end

  assign _zz_cast_f16_i4_result_0_3 = 4'b0111;
  always @(*) begin
    if(when_VecAlu_l290) begin
      _zz_cast_f16_i4_result_0_4 = 16'h0;
    end else begin
      if(when_VecAlu_l278) begin
        _zz_cast_f16_i4_result_0_4 = (- _zz__zz_cast_f16_i4_result_0_4);
      end else begin
        _zz_cast_f16_i4_result_0_4 = _zz__zz_cast_f16_i4_result_0_4_2;
      end
    end
  end

  assign cast_f16_i4_result_0 = _zz_cast_f16_i4_result_0_4;
  assign when_VecAlu_l278_1 = a_lanes_1[15];
  assign when_VecAlu_l290_1 = (a_lanes_1[14 : 0] == 15'h0);
  assign _zz_when_VecAlu_l266_1 = {1'b0,a_lanes_1[14 : 0]};
  always @(*) begin
    _zz_cast_f16_i4_result_1 = 4'b1000;
    if(when_VecAlu_l266_1) begin
      _zz_cast_f16_i4_result_1 = 4'b0000;
    end else begin
      if(when_VecAlu_l267_1) begin
        _zz_cast_f16_i4_result_1 = 4'b0001;
      end else begin
        if(when_VecAlu_l268_1) begin
          _zz_cast_f16_i4_result_1 = 4'b0010;
        end else begin
          if(when_VecAlu_l269_1) begin
            _zz_cast_f16_i4_result_1 = 4'b0011;
          end else begin
            if(when_VecAlu_l270_1) begin
              _zz_cast_f16_i4_result_1 = 4'b0100;
            end else begin
              if(when_VecAlu_l271_1) begin
                _zz_cast_f16_i4_result_1 = 4'b0101;
              end else begin
                if(when_VecAlu_l272_1) begin
                  _zz_cast_f16_i4_result_1 = 4'b0110;
                end else begin
                  if(when_VecAlu_l273_1) begin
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

  assign when_VecAlu_l266_1 = (_zz_when_VecAlu_l266_1[14 : 0] < 15'h3800);
  assign when_VecAlu_l267_1 = (_zz_when_VecAlu_l266_1[14 : 0] < 15'h3e00);
  assign when_VecAlu_l268_1 = (_zz_when_VecAlu_l266_1[14 : 0] < 15'h4100);
  assign when_VecAlu_l269_1 = (_zz_when_VecAlu_l266_1[14 : 0] < 15'h4300);
  assign when_VecAlu_l270_1 = (_zz_when_VecAlu_l266_1[14 : 0] < 15'h4480);
  assign when_VecAlu_l271_1 = (_zz_when_VecAlu_l266_1[14 : 0] < 15'h4580);
  assign when_VecAlu_l272_1 = (_zz_when_VecAlu_l266_1[14 : 0] < 15'h4680);
  assign when_VecAlu_l273_1 = (_zz_when_VecAlu_l266_1[14 : 0] < 15'h4780);
  assign _zz_cast_f16_i4_result_1_2 = 4'b1000;
  always @(*) begin
    if(when_VecAlu_l278_1) begin
      _zz_cast_f16_i4_result_1_1 = ((_zz_cast_f16_i4_result_1 < _zz_cast_f16_i4_result_1_2) ? _zz_cast_f16_i4_result_1 : _zz_cast_f16_i4_result_1_2);
    end else begin
      _zz_cast_f16_i4_result_1_1 = ((_zz_cast_f16_i4_result_1 < _zz_cast_f16_i4_result_1_3) ? _zz_cast_f16_i4_result_1 : _zz_cast_f16_i4_result_1_3);
    end
  end

  assign _zz_cast_f16_i4_result_1_3 = 4'b0111;
  always @(*) begin
    if(when_VecAlu_l290_1) begin
      _zz_cast_f16_i4_result_1_4 = 16'h0;
    end else begin
      if(when_VecAlu_l278_1) begin
        _zz_cast_f16_i4_result_1_4 = (- _zz__zz_cast_f16_i4_result_1_4);
      end else begin
        _zz_cast_f16_i4_result_1_4 = _zz__zz_cast_f16_i4_result_1_4_2;
      end
    end
  end

  assign cast_f16_i4_result_1 = _zz_cast_f16_i4_result_1_4;
  assign when_VecAlu_l278_2 = a_lanes_2[15];
  assign when_VecAlu_l290_2 = (a_lanes_2[14 : 0] == 15'h0);
  assign _zz_when_VecAlu_l266_2 = {1'b0,a_lanes_2[14 : 0]};
  always @(*) begin
    _zz_cast_f16_i4_result_2 = 4'b1000;
    if(when_VecAlu_l266_2) begin
      _zz_cast_f16_i4_result_2 = 4'b0000;
    end else begin
      if(when_VecAlu_l267_2) begin
        _zz_cast_f16_i4_result_2 = 4'b0001;
      end else begin
        if(when_VecAlu_l268_2) begin
          _zz_cast_f16_i4_result_2 = 4'b0010;
        end else begin
          if(when_VecAlu_l269_2) begin
            _zz_cast_f16_i4_result_2 = 4'b0011;
          end else begin
            if(when_VecAlu_l270_2) begin
              _zz_cast_f16_i4_result_2 = 4'b0100;
            end else begin
              if(when_VecAlu_l271_2) begin
                _zz_cast_f16_i4_result_2 = 4'b0101;
              end else begin
                if(when_VecAlu_l272_2) begin
                  _zz_cast_f16_i4_result_2 = 4'b0110;
                end else begin
                  if(when_VecAlu_l273_2) begin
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

  assign when_VecAlu_l266_2 = (_zz_when_VecAlu_l266_2[14 : 0] < 15'h3800);
  assign when_VecAlu_l267_2 = (_zz_when_VecAlu_l266_2[14 : 0] < 15'h3e00);
  assign when_VecAlu_l268_2 = (_zz_when_VecAlu_l266_2[14 : 0] < 15'h4100);
  assign when_VecAlu_l269_2 = (_zz_when_VecAlu_l266_2[14 : 0] < 15'h4300);
  assign when_VecAlu_l270_2 = (_zz_when_VecAlu_l266_2[14 : 0] < 15'h4480);
  assign when_VecAlu_l271_2 = (_zz_when_VecAlu_l266_2[14 : 0] < 15'h4580);
  assign when_VecAlu_l272_2 = (_zz_when_VecAlu_l266_2[14 : 0] < 15'h4680);
  assign when_VecAlu_l273_2 = (_zz_when_VecAlu_l266_2[14 : 0] < 15'h4780);
  assign _zz_cast_f16_i4_result_2_2 = 4'b1000;
  always @(*) begin
    if(when_VecAlu_l278_2) begin
      _zz_cast_f16_i4_result_2_1 = ((_zz_cast_f16_i4_result_2 < _zz_cast_f16_i4_result_2_2) ? _zz_cast_f16_i4_result_2 : _zz_cast_f16_i4_result_2_2);
    end else begin
      _zz_cast_f16_i4_result_2_1 = ((_zz_cast_f16_i4_result_2 < _zz_cast_f16_i4_result_2_3) ? _zz_cast_f16_i4_result_2 : _zz_cast_f16_i4_result_2_3);
    end
  end

  assign _zz_cast_f16_i4_result_2_3 = 4'b0111;
  always @(*) begin
    if(when_VecAlu_l290_2) begin
      _zz_cast_f16_i4_result_2_4 = 16'h0;
    end else begin
      if(when_VecAlu_l278_2) begin
        _zz_cast_f16_i4_result_2_4 = (- _zz__zz_cast_f16_i4_result_2_4);
      end else begin
        _zz_cast_f16_i4_result_2_4 = _zz__zz_cast_f16_i4_result_2_4_2;
      end
    end
  end

  assign cast_f16_i4_result_2 = _zz_cast_f16_i4_result_2_4;
  assign when_VecAlu_l278_3 = a_lanes_3[15];
  assign when_VecAlu_l290_3 = (a_lanes_3[14 : 0] == 15'h0);
  assign _zz_when_VecAlu_l266_3 = {1'b0,a_lanes_3[14 : 0]};
  always @(*) begin
    _zz_cast_f16_i4_result_3 = 4'b1000;
    if(when_VecAlu_l266_3) begin
      _zz_cast_f16_i4_result_3 = 4'b0000;
    end else begin
      if(when_VecAlu_l267_3) begin
        _zz_cast_f16_i4_result_3 = 4'b0001;
      end else begin
        if(when_VecAlu_l268_3) begin
          _zz_cast_f16_i4_result_3 = 4'b0010;
        end else begin
          if(when_VecAlu_l269_3) begin
            _zz_cast_f16_i4_result_3 = 4'b0011;
          end else begin
            if(when_VecAlu_l270_3) begin
              _zz_cast_f16_i4_result_3 = 4'b0100;
            end else begin
              if(when_VecAlu_l271_3) begin
                _zz_cast_f16_i4_result_3 = 4'b0101;
              end else begin
                if(when_VecAlu_l272_3) begin
                  _zz_cast_f16_i4_result_3 = 4'b0110;
                end else begin
                  if(when_VecAlu_l273_3) begin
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

  assign when_VecAlu_l266_3 = (_zz_when_VecAlu_l266_3[14 : 0] < 15'h3800);
  assign when_VecAlu_l267_3 = (_zz_when_VecAlu_l266_3[14 : 0] < 15'h3e00);
  assign when_VecAlu_l268_3 = (_zz_when_VecAlu_l266_3[14 : 0] < 15'h4100);
  assign when_VecAlu_l269_3 = (_zz_when_VecAlu_l266_3[14 : 0] < 15'h4300);
  assign when_VecAlu_l270_3 = (_zz_when_VecAlu_l266_3[14 : 0] < 15'h4480);
  assign when_VecAlu_l271_3 = (_zz_when_VecAlu_l266_3[14 : 0] < 15'h4580);
  assign when_VecAlu_l272_3 = (_zz_when_VecAlu_l266_3[14 : 0] < 15'h4680);
  assign when_VecAlu_l273_3 = (_zz_when_VecAlu_l266_3[14 : 0] < 15'h4780);
  assign _zz_cast_f16_i4_result_3_2 = 4'b1000;
  always @(*) begin
    if(when_VecAlu_l278_3) begin
      _zz_cast_f16_i4_result_3_1 = ((_zz_cast_f16_i4_result_3 < _zz_cast_f16_i4_result_3_2) ? _zz_cast_f16_i4_result_3 : _zz_cast_f16_i4_result_3_2);
    end else begin
      _zz_cast_f16_i4_result_3_1 = ((_zz_cast_f16_i4_result_3 < _zz_cast_f16_i4_result_3_3) ? _zz_cast_f16_i4_result_3 : _zz_cast_f16_i4_result_3_3);
    end
  end

  assign _zz_cast_f16_i4_result_3_3 = 4'b0111;
  always @(*) begin
    if(when_VecAlu_l290_3) begin
      _zz_cast_f16_i4_result_3_4 = 16'h0;
    end else begin
      if(when_VecAlu_l278_3) begin
        _zz_cast_f16_i4_result_3_4 = (- _zz__zz_cast_f16_i4_result_3_4);
      end else begin
        _zz_cast_f16_i4_result_3_4 = _zz__zz_cast_f16_i4_result_3_4_2;
      end
    end
  end

  assign cast_f16_i4_result_3 = _zz_cast_f16_i4_result_3_4;
  assign when_VecAlu_l278_4 = a_lanes_4[15];
  assign when_VecAlu_l290_4 = (a_lanes_4[14 : 0] == 15'h0);
  assign _zz_when_VecAlu_l266_4 = {1'b0,a_lanes_4[14 : 0]};
  always @(*) begin
    _zz_cast_f16_i4_result_4 = 4'b1000;
    if(when_VecAlu_l266_4) begin
      _zz_cast_f16_i4_result_4 = 4'b0000;
    end else begin
      if(when_VecAlu_l267_4) begin
        _zz_cast_f16_i4_result_4 = 4'b0001;
      end else begin
        if(when_VecAlu_l268_4) begin
          _zz_cast_f16_i4_result_4 = 4'b0010;
        end else begin
          if(when_VecAlu_l269_4) begin
            _zz_cast_f16_i4_result_4 = 4'b0011;
          end else begin
            if(when_VecAlu_l270_4) begin
              _zz_cast_f16_i4_result_4 = 4'b0100;
            end else begin
              if(when_VecAlu_l271_4) begin
                _zz_cast_f16_i4_result_4 = 4'b0101;
              end else begin
                if(when_VecAlu_l272_4) begin
                  _zz_cast_f16_i4_result_4 = 4'b0110;
                end else begin
                  if(when_VecAlu_l273_4) begin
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

  assign when_VecAlu_l266_4 = (_zz_when_VecAlu_l266_4[14 : 0] < 15'h3800);
  assign when_VecAlu_l267_4 = (_zz_when_VecAlu_l266_4[14 : 0] < 15'h3e00);
  assign when_VecAlu_l268_4 = (_zz_when_VecAlu_l266_4[14 : 0] < 15'h4100);
  assign when_VecAlu_l269_4 = (_zz_when_VecAlu_l266_4[14 : 0] < 15'h4300);
  assign when_VecAlu_l270_4 = (_zz_when_VecAlu_l266_4[14 : 0] < 15'h4480);
  assign when_VecAlu_l271_4 = (_zz_when_VecAlu_l266_4[14 : 0] < 15'h4580);
  assign when_VecAlu_l272_4 = (_zz_when_VecAlu_l266_4[14 : 0] < 15'h4680);
  assign when_VecAlu_l273_4 = (_zz_when_VecAlu_l266_4[14 : 0] < 15'h4780);
  assign _zz_cast_f16_i4_result_4_2 = 4'b1000;
  always @(*) begin
    if(when_VecAlu_l278_4) begin
      _zz_cast_f16_i4_result_4_1 = ((_zz_cast_f16_i4_result_4 < _zz_cast_f16_i4_result_4_2) ? _zz_cast_f16_i4_result_4 : _zz_cast_f16_i4_result_4_2);
    end else begin
      _zz_cast_f16_i4_result_4_1 = ((_zz_cast_f16_i4_result_4 < _zz_cast_f16_i4_result_4_3) ? _zz_cast_f16_i4_result_4 : _zz_cast_f16_i4_result_4_3);
    end
  end

  assign _zz_cast_f16_i4_result_4_3 = 4'b0111;
  always @(*) begin
    if(when_VecAlu_l290_4) begin
      _zz_cast_f16_i4_result_4_4 = 16'h0;
    end else begin
      if(when_VecAlu_l278_4) begin
        _zz_cast_f16_i4_result_4_4 = (- _zz__zz_cast_f16_i4_result_4_4);
      end else begin
        _zz_cast_f16_i4_result_4_4 = _zz__zz_cast_f16_i4_result_4_4_2;
      end
    end
  end

  assign cast_f16_i4_result_4 = _zz_cast_f16_i4_result_4_4;
  assign when_VecAlu_l278_5 = a_lanes_5[15];
  assign when_VecAlu_l290_5 = (a_lanes_5[14 : 0] == 15'h0);
  assign _zz_when_VecAlu_l266_5 = {1'b0,a_lanes_5[14 : 0]};
  always @(*) begin
    _zz_cast_f16_i4_result_5 = 4'b1000;
    if(when_VecAlu_l266_5) begin
      _zz_cast_f16_i4_result_5 = 4'b0000;
    end else begin
      if(when_VecAlu_l267_5) begin
        _zz_cast_f16_i4_result_5 = 4'b0001;
      end else begin
        if(when_VecAlu_l268_5) begin
          _zz_cast_f16_i4_result_5 = 4'b0010;
        end else begin
          if(when_VecAlu_l269_5) begin
            _zz_cast_f16_i4_result_5 = 4'b0011;
          end else begin
            if(when_VecAlu_l270_5) begin
              _zz_cast_f16_i4_result_5 = 4'b0100;
            end else begin
              if(when_VecAlu_l271_5) begin
                _zz_cast_f16_i4_result_5 = 4'b0101;
              end else begin
                if(when_VecAlu_l272_5) begin
                  _zz_cast_f16_i4_result_5 = 4'b0110;
                end else begin
                  if(when_VecAlu_l273_5) begin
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

  assign when_VecAlu_l266_5 = (_zz_when_VecAlu_l266_5[14 : 0] < 15'h3800);
  assign when_VecAlu_l267_5 = (_zz_when_VecAlu_l266_5[14 : 0] < 15'h3e00);
  assign when_VecAlu_l268_5 = (_zz_when_VecAlu_l266_5[14 : 0] < 15'h4100);
  assign when_VecAlu_l269_5 = (_zz_when_VecAlu_l266_5[14 : 0] < 15'h4300);
  assign when_VecAlu_l270_5 = (_zz_when_VecAlu_l266_5[14 : 0] < 15'h4480);
  assign when_VecAlu_l271_5 = (_zz_when_VecAlu_l266_5[14 : 0] < 15'h4580);
  assign when_VecAlu_l272_5 = (_zz_when_VecAlu_l266_5[14 : 0] < 15'h4680);
  assign when_VecAlu_l273_5 = (_zz_when_VecAlu_l266_5[14 : 0] < 15'h4780);
  assign _zz_cast_f16_i4_result_5_2 = 4'b1000;
  always @(*) begin
    if(when_VecAlu_l278_5) begin
      _zz_cast_f16_i4_result_5_1 = ((_zz_cast_f16_i4_result_5 < _zz_cast_f16_i4_result_5_2) ? _zz_cast_f16_i4_result_5 : _zz_cast_f16_i4_result_5_2);
    end else begin
      _zz_cast_f16_i4_result_5_1 = ((_zz_cast_f16_i4_result_5 < _zz_cast_f16_i4_result_5_3) ? _zz_cast_f16_i4_result_5 : _zz_cast_f16_i4_result_5_3);
    end
  end

  assign _zz_cast_f16_i4_result_5_3 = 4'b0111;
  always @(*) begin
    if(when_VecAlu_l290_5) begin
      _zz_cast_f16_i4_result_5_4 = 16'h0;
    end else begin
      if(when_VecAlu_l278_5) begin
        _zz_cast_f16_i4_result_5_4 = (- _zz__zz_cast_f16_i4_result_5_4);
      end else begin
        _zz_cast_f16_i4_result_5_4 = _zz__zz_cast_f16_i4_result_5_4_2;
      end
    end
  end

  assign cast_f16_i4_result_5 = _zz_cast_f16_i4_result_5_4;
  assign when_VecAlu_l278_6 = a_lanes_6[15];
  assign when_VecAlu_l290_6 = (a_lanes_6[14 : 0] == 15'h0);
  assign _zz_when_VecAlu_l266_6 = {1'b0,a_lanes_6[14 : 0]};
  always @(*) begin
    _zz_cast_f16_i4_result_6 = 4'b1000;
    if(when_VecAlu_l266_6) begin
      _zz_cast_f16_i4_result_6 = 4'b0000;
    end else begin
      if(when_VecAlu_l267_6) begin
        _zz_cast_f16_i4_result_6 = 4'b0001;
      end else begin
        if(when_VecAlu_l268_6) begin
          _zz_cast_f16_i4_result_6 = 4'b0010;
        end else begin
          if(when_VecAlu_l269_6) begin
            _zz_cast_f16_i4_result_6 = 4'b0011;
          end else begin
            if(when_VecAlu_l270_6) begin
              _zz_cast_f16_i4_result_6 = 4'b0100;
            end else begin
              if(when_VecAlu_l271_6) begin
                _zz_cast_f16_i4_result_6 = 4'b0101;
              end else begin
                if(when_VecAlu_l272_6) begin
                  _zz_cast_f16_i4_result_6 = 4'b0110;
                end else begin
                  if(when_VecAlu_l273_6) begin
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

  assign when_VecAlu_l266_6 = (_zz_when_VecAlu_l266_6[14 : 0] < 15'h3800);
  assign when_VecAlu_l267_6 = (_zz_when_VecAlu_l266_6[14 : 0] < 15'h3e00);
  assign when_VecAlu_l268_6 = (_zz_when_VecAlu_l266_6[14 : 0] < 15'h4100);
  assign when_VecAlu_l269_6 = (_zz_when_VecAlu_l266_6[14 : 0] < 15'h4300);
  assign when_VecAlu_l270_6 = (_zz_when_VecAlu_l266_6[14 : 0] < 15'h4480);
  assign when_VecAlu_l271_6 = (_zz_when_VecAlu_l266_6[14 : 0] < 15'h4580);
  assign when_VecAlu_l272_6 = (_zz_when_VecAlu_l266_6[14 : 0] < 15'h4680);
  assign when_VecAlu_l273_6 = (_zz_when_VecAlu_l266_6[14 : 0] < 15'h4780);
  assign _zz_cast_f16_i4_result_6_2 = 4'b1000;
  always @(*) begin
    if(when_VecAlu_l278_6) begin
      _zz_cast_f16_i4_result_6_1 = ((_zz_cast_f16_i4_result_6 < _zz_cast_f16_i4_result_6_2) ? _zz_cast_f16_i4_result_6 : _zz_cast_f16_i4_result_6_2);
    end else begin
      _zz_cast_f16_i4_result_6_1 = ((_zz_cast_f16_i4_result_6 < _zz_cast_f16_i4_result_6_3) ? _zz_cast_f16_i4_result_6 : _zz_cast_f16_i4_result_6_3);
    end
  end

  assign _zz_cast_f16_i4_result_6_3 = 4'b0111;
  always @(*) begin
    if(when_VecAlu_l290_6) begin
      _zz_cast_f16_i4_result_6_4 = 16'h0;
    end else begin
      if(when_VecAlu_l278_6) begin
        _zz_cast_f16_i4_result_6_4 = (- _zz__zz_cast_f16_i4_result_6_4);
      end else begin
        _zz_cast_f16_i4_result_6_4 = _zz__zz_cast_f16_i4_result_6_4_2;
      end
    end
  end

  assign cast_f16_i4_result_6 = _zz_cast_f16_i4_result_6_4;
  assign when_VecAlu_l278_7 = a_lanes_7[15];
  assign when_VecAlu_l290_7 = (a_lanes_7[14 : 0] == 15'h0);
  assign _zz_when_VecAlu_l266_7 = {1'b0,a_lanes_7[14 : 0]};
  always @(*) begin
    _zz_cast_f16_i4_result_7 = 4'b1000;
    if(when_VecAlu_l266_7) begin
      _zz_cast_f16_i4_result_7 = 4'b0000;
    end else begin
      if(when_VecAlu_l267_7) begin
        _zz_cast_f16_i4_result_7 = 4'b0001;
      end else begin
        if(when_VecAlu_l268_7) begin
          _zz_cast_f16_i4_result_7 = 4'b0010;
        end else begin
          if(when_VecAlu_l269_7) begin
            _zz_cast_f16_i4_result_7 = 4'b0011;
          end else begin
            if(when_VecAlu_l270_7) begin
              _zz_cast_f16_i4_result_7 = 4'b0100;
            end else begin
              if(when_VecAlu_l271_7) begin
                _zz_cast_f16_i4_result_7 = 4'b0101;
              end else begin
                if(when_VecAlu_l272_7) begin
                  _zz_cast_f16_i4_result_7 = 4'b0110;
                end else begin
                  if(when_VecAlu_l273_7) begin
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

  assign when_VecAlu_l266_7 = (_zz_when_VecAlu_l266_7[14 : 0] < 15'h3800);
  assign when_VecAlu_l267_7 = (_zz_when_VecAlu_l266_7[14 : 0] < 15'h3e00);
  assign when_VecAlu_l268_7 = (_zz_when_VecAlu_l266_7[14 : 0] < 15'h4100);
  assign when_VecAlu_l269_7 = (_zz_when_VecAlu_l266_7[14 : 0] < 15'h4300);
  assign when_VecAlu_l270_7 = (_zz_when_VecAlu_l266_7[14 : 0] < 15'h4480);
  assign when_VecAlu_l271_7 = (_zz_when_VecAlu_l266_7[14 : 0] < 15'h4580);
  assign when_VecAlu_l272_7 = (_zz_when_VecAlu_l266_7[14 : 0] < 15'h4680);
  assign when_VecAlu_l273_7 = (_zz_when_VecAlu_l266_7[14 : 0] < 15'h4780);
  assign _zz_cast_f16_i4_result_7_2 = 4'b1000;
  always @(*) begin
    if(when_VecAlu_l278_7) begin
      _zz_cast_f16_i4_result_7_1 = ((_zz_cast_f16_i4_result_7 < _zz_cast_f16_i4_result_7_2) ? _zz_cast_f16_i4_result_7 : _zz_cast_f16_i4_result_7_2);
    end else begin
      _zz_cast_f16_i4_result_7_1 = ((_zz_cast_f16_i4_result_7 < _zz_cast_f16_i4_result_7_3) ? _zz_cast_f16_i4_result_7 : _zz_cast_f16_i4_result_7_3);
    end
  end

  assign _zz_cast_f16_i4_result_7_3 = 4'b0111;
  always @(*) begin
    if(when_VecAlu_l290_7) begin
      _zz_cast_f16_i4_result_7_4 = 16'h0;
    end else begin
      if(when_VecAlu_l278_7) begin
        _zz_cast_f16_i4_result_7_4 = (- _zz__zz_cast_f16_i4_result_7_4);
      end else begin
        _zz_cast_f16_i4_result_7_4 = _zz__zz_cast_f16_i4_result_7_4_2;
      end
    end
  end

  assign cast_f16_i4_result_7 = _zz_cast_f16_i4_result_7_4;
  assign _zz_when_Fp16Ops_l184 = (((a_lanes_0[14 : 10] == 5'h0) && (a_lanes_0[9 : 0] != 10'h0)) ? {a_lanes_0[15],15'h0} : a_lanes_0);
  assign _zz_when_Fp16Ops_l186 = (((b_lanes_0[14 : 10] == 5'h0) && (b_lanes_0[9 : 0] != 10'h0)) ? {b_lanes_0[15],15'h0} : b_lanes_0);
  assign _zz_when_Fp16Ops_l173 = _zz_when_Fp16Ops_l184[15];
  assign _zz_when_Fp16Ops_l173_1 = _zz_when_Fp16Ops_l186[15];
  assign _zz_when_Fp16Ops_l213 = _zz_when_Fp16Ops_l184[14 : 10];
  assign _zz_when_Fp16Ops_l213_1 = _zz_when_Fp16Ops_l186[14 : 10];
  assign when_Fp16Ops_l184 = (_zz_when_Fp16Ops_l184[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186 = (_zz_when_Fp16Ops_l186[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178 = ((_zz_when_Fp16Ops_l184[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180 = ((_zz_when_Fp16Ops_l186[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170 = (((_zz_when_Fp16Ops_l184[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170) begin
      _zz_add_result_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172) begin
        if(when_Fp16Ops_l173) begin
          _zz_add_result_0 = 16'h7e00;
        end else begin
          _zz_add_result_0 = _zz_when_Fp16Ops_l184;
        end
      end else begin
        if(when_Fp16Ops_l178) begin
          _zz_add_result_0 = _zz_when_Fp16Ops_l184;
        end else begin
          if(when_Fp16Ops_l180) begin
            _zz_add_result_0 = _zz_when_Fp16Ops_l186;
          end else begin
            if(when_Fp16Ops_l182) begin
              _zz_add_result_0 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184) begin
                _zz_add_result_0 = _zz_when_Fp16Ops_l186;
              end else begin
                if(when_Fp16Ops_l186) begin
                  _zz_add_result_0 = _zz_when_Fp16Ops_l184;
                end else begin
                  if(when_Fp16Ops_l232) begin
                    _zz_add_result_0 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304) begin
                      _zz_add_result_0 = {{_zz_when_Fp16Ops_l224_3,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306) begin
                        _zz_add_result_0 = {_zz_when_Fp16Ops_l224_3,15'h0};
                      end else begin
                        _zz_add_result_0 = {{_zz_when_Fp16Ops_l224_3,_zz__zz_add_result_0},_zz_add_result_0_1};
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

  assign when_Fp16Ops_l173 = (_zz_when_Fp16Ops_l173 != _zz_when_Fp16Ops_l173_1);
  assign _zz_when_Fp16Ops_l224 = {1'b1,_zz_when_Fp16Ops_l184[9 : 0]};
  assign _zz_when_Fp16Ops_l224_1 = {1'b1,_zz_when_Fp16Ops_l186[9 : 0]};
  assign _zz_when_Fp16Ops_l224_2 = ((_zz_when_Fp16Ops_l213 < _zz_when_Fp16Ops_l213_1) || ((_zz_when_Fp16Ops_l213_1 == _zz_when_Fp16Ops_l213) && (_zz_when_Fp16Ops_l224 < _zz_when_Fp16Ops_l224_1)));
  assign _zz_when_Fp16Ops_l224_3 = (_zz_when_Fp16Ops_l224_2 ? _zz_when_Fp16Ops_l173_1 : _zz_when_Fp16Ops_l173);
  assign _zz_when_Fp16Ops_l213_2 = (_zz_when_Fp16Ops_l224_2 ? _zz_when_Fp16Ops_l213_1 : _zz_when_Fp16Ops_l213);
  assign _zz_when_Fp16Ops_l213_3 = (_zz_when_Fp16Ops_l213_2 - (_zz_when_Fp16Ops_l224_2 ? _zz_when_Fp16Ops_l213 : _zz_when_Fp16Ops_l213_1));
  assign _zz_when_Fp16Ops_l232 = {(_zz_when_Fp16Ops_l224_2 ? _zz_when_Fp16Ops_l224_1 : _zz_when_Fp16Ops_l224),2'b00};
  assign when_Fp16Ops_l213 = (5'h0d <= _zz_when_Fp16Ops_l213_3);
  always @(*) begin
    if(when_Fp16Ops_l213) begin
      _zz_when_Fp16Ops_l232_1 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l232_1 = ({(_zz_when_Fp16Ops_l224_2 ? _zz_when_Fp16Ops_l224 : _zz_when_Fp16Ops_l224_1),2'b00} >>> _zz_when_Fp16Ops_l213_3);
    end
  end

  assign when_Fp16Ops_l224 = (_zz_when_Fp16Ops_l224_3 != (_zz_when_Fp16Ops_l224_2 ? _zz_when_Fp16Ops_l173 : _zz_when_Fp16Ops_l173_1));
  always @(*) begin
    if(when_Fp16Ops_l224) begin
      _zz_when_Fp16Ops_l232_2 = (_zz__zz_when_Fp16Ops_l232_2 - _zz__zz_when_Fp16Ops_l232_2_1);
    end else begin
      _zz_when_Fp16Ops_l232_2 = (_zz__zz_when_Fp16Ops_l232_2_2 + _zz__zz_when_Fp16Ops_l232_2_3);
    end
  end

  assign when_Fp16Ops_l232 = (_zz_when_Fp16Ops_l232_2 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l272 = 4'b0000;
    if(when_Fp16Ops_l244) begin
      switch_Fp16Ops_l272 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l245) begin
        switch_Fp16Ops_l272 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l246) begin
          switch_Fp16Ops_l272 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l247) begin
            switch_Fp16Ops_l272 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l248) begin
              switch_Fp16Ops_l272 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l249) begin
                switch_Fp16Ops_l272 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l250) begin
                  switch_Fp16Ops_l272 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l251) begin
                    switch_Fp16Ops_l272 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l252) begin
                      switch_Fp16Ops_l272 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l253) begin
                        switch_Fp16Ops_l272 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l254) begin
                          switch_Fp16Ops_l272 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l255) begin
                            switch_Fp16Ops_l272 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l256) begin
                              switch_Fp16Ops_l272 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l272 = 4'b0000;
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

  assign when_Fp16Ops_l244 = _zz_when_Fp16Ops_l232_2[13];
  assign when_Fp16Ops_l245 = _zz_when_Fp16Ops_l232_2[12];
  assign when_Fp16Ops_l246 = _zz_when_Fp16Ops_l232_2[11];
  assign when_Fp16Ops_l247 = _zz_when_Fp16Ops_l232_2[10];
  assign when_Fp16Ops_l248 = _zz_when_Fp16Ops_l232_2[9];
  assign when_Fp16Ops_l249 = _zz_when_Fp16Ops_l232_2[8];
  assign when_Fp16Ops_l250 = _zz_when_Fp16Ops_l232_2[7];
  assign when_Fp16Ops_l251 = _zz_when_Fp16Ops_l232_2[6];
  assign when_Fp16Ops_l252 = _zz_when_Fp16Ops_l232_2[5];
  assign when_Fp16Ops_l253 = _zz_when_Fp16Ops_l232_2[4];
  assign when_Fp16Ops_l254 = _zz_when_Fp16Ops_l232_2[3];
  assign when_Fp16Ops_l255 = _zz_when_Fp16Ops_l232_2[2];
  assign when_Fp16Ops_l256 = _zz_when_Fp16Ops_l232_2[1];
  always @(*) begin
    case(switch_Fp16Ops_l272)
      4'b1101 : begin
        _zz_when_Fp16Ops_l298 = (_zz_when_Fp16Ops_l232_2 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l298 = _zz_when_Fp16Ops_l232_2;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l298 = (_zz_when_Fp16Ops_l232_2 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l298 = (_zz_when_Fp16Ops_l232_2 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l298 = (_zz_when_Fp16Ops_l232_2 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l298 = (_zz_when_Fp16Ops_l232_2 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l298 = (_zz_when_Fp16Ops_l232_2 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l298 = (_zz_when_Fp16Ops_l232_2 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l298 = (_zz_when_Fp16Ops_l232_2 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l298 = (_zz_when_Fp16Ops_l232_2 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l298 = (_zz_when_Fp16Ops_l232_2 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l298 = (_zz_when_Fp16Ops_l232_2 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l298 = (_zz_when_Fp16Ops_l232_2 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l298 = (_zz_when_Fp16Ops_l232_2 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l298_1 = (_zz__zz_when_Fp16Ops_l298_1 + _zz__zz_when_Fp16Ops_l298_1_2);
  assign when_Fp16Ops_l298 = _zz_when_Fp16Ops_l298_1[10];
  assign _zz_when_Fp16Ops_l304 = ($signed(_zz__zz_when_Fp16Ops_l304) + $signed(_zz__zz_when_Fp16Ops_l304_6));
  always @(*) begin
    if(when_Fp16Ops_l298) begin
      _zz_add_result_0_1 = 10'h0;
    end else begin
      _zz_add_result_0_1 = _zz_when_Fp16Ops_l298_1[9 : 0];
    end
  end

  assign when_Fp16Ops_l304 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304));
  assign when_Fp16Ops_l306 = ($signed(_zz_when_Fp16Ops_l304) <= $signed(8'h0));
  assign when_Fp16Ops_l172 = (when_Fp16Ops_l178 && when_Fp16Ops_l180);
  assign when_Fp16Ops_l182 = (when_Fp16Ops_l184 && when_Fp16Ops_l186);
  assign add_result_0 = _zz_add_result_0;
  assign _zz_when_Fp16Ops_l186_1 = {(! b_lanes_0[15]),b_lanes_0[14 : 0]};
  assign _zz_when_Fp16Ops_l184_1 = (((a_lanes_0[14 : 10] == 5'h0) && (a_lanes_0[9 : 0] != 10'h0)) ? {a_lanes_0[15],15'h0} : a_lanes_0);
  assign _zz_when_Fp16Ops_l186_2 = (((_zz_when_Fp16Ops_l186_1[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l186_1[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l186_1[15],15'h0} : _zz_when_Fp16Ops_l186_1);
  assign _zz_when_Fp16Ops_l173_2 = _zz_when_Fp16Ops_l184_1[15];
  assign _zz_when_Fp16Ops_l173_3 = _zz_when_Fp16Ops_l186_2[15];
  assign _zz_when_Fp16Ops_l213_4 = _zz_when_Fp16Ops_l184_1[14 : 10];
  assign _zz_when_Fp16Ops_l213_5 = _zz_when_Fp16Ops_l186_2[14 : 10];
  assign when_Fp16Ops_l184_1 = (_zz_when_Fp16Ops_l184_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_1 = (_zz_when_Fp16Ops_l186_2[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_1 = ((_zz_when_Fp16Ops_l184_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_1 = ((_zz_when_Fp16Ops_l186_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_1 = (((_zz_when_Fp16Ops_l184_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_1[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_2[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_1) begin
      _zz_sub_result_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_1) begin
        if(when_Fp16Ops_l173_1) begin
          _zz_sub_result_0 = 16'h7e00;
        end else begin
          _zz_sub_result_0 = _zz_when_Fp16Ops_l184_1;
        end
      end else begin
        if(when_Fp16Ops_l178_1) begin
          _zz_sub_result_0 = _zz_when_Fp16Ops_l184_1;
        end else begin
          if(when_Fp16Ops_l180_1) begin
            _zz_sub_result_0 = _zz_when_Fp16Ops_l186_2;
          end else begin
            if(when_Fp16Ops_l182_1) begin
              _zz_sub_result_0 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_1) begin
                _zz_sub_result_0 = _zz_when_Fp16Ops_l186_2;
              end else begin
                if(when_Fp16Ops_l186_1) begin
                  _zz_sub_result_0 = _zz_when_Fp16Ops_l184_1;
                end else begin
                  if(when_Fp16Ops_l232_1) begin
                    _zz_sub_result_0 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_1) begin
                      _zz_sub_result_0 = {{_zz_when_Fp16Ops_l224_7,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_1) begin
                        _zz_sub_result_0 = {_zz_when_Fp16Ops_l224_7,15'h0};
                      end else begin
                        _zz_sub_result_0 = {{_zz_when_Fp16Ops_l224_7,_zz__zz_sub_result_0},_zz_sub_result_0_1};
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

  assign when_Fp16Ops_l173_1 = (_zz_when_Fp16Ops_l173_2 != _zz_when_Fp16Ops_l173_3);
  assign _zz_when_Fp16Ops_l224_4 = {1'b1,_zz_when_Fp16Ops_l184_1[9 : 0]};
  assign _zz_when_Fp16Ops_l224_5 = {1'b1,_zz_when_Fp16Ops_l186_2[9 : 0]};
  assign _zz_when_Fp16Ops_l224_6 = ((_zz_when_Fp16Ops_l213_4 < _zz_when_Fp16Ops_l213_5) || ((_zz_when_Fp16Ops_l213_5 == _zz_when_Fp16Ops_l213_4) && (_zz_when_Fp16Ops_l224_4 < _zz_when_Fp16Ops_l224_5)));
  assign _zz_when_Fp16Ops_l224_7 = (_zz_when_Fp16Ops_l224_6 ? _zz_when_Fp16Ops_l173_3 : _zz_when_Fp16Ops_l173_2);
  assign _zz_when_Fp16Ops_l213_6 = (_zz_when_Fp16Ops_l224_6 ? _zz_when_Fp16Ops_l213_5 : _zz_when_Fp16Ops_l213_4);
  assign _zz_when_Fp16Ops_l213_7 = (_zz_when_Fp16Ops_l213_6 - (_zz_when_Fp16Ops_l224_6 ? _zz_when_Fp16Ops_l213_4 : _zz_when_Fp16Ops_l213_5));
  assign _zz_when_Fp16Ops_l232_3 = {(_zz_when_Fp16Ops_l224_6 ? _zz_when_Fp16Ops_l224_5 : _zz_when_Fp16Ops_l224_4),2'b00};
  assign when_Fp16Ops_l213_1 = (5'h0d <= _zz_when_Fp16Ops_l213_7);
  always @(*) begin
    if(when_Fp16Ops_l213_1) begin
      _zz_when_Fp16Ops_l232_4 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l232_4 = ({(_zz_when_Fp16Ops_l224_6 ? _zz_when_Fp16Ops_l224_4 : _zz_when_Fp16Ops_l224_5),2'b00} >>> _zz_when_Fp16Ops_l213_7);
    end
  end

  assign when_Fp16Ops_l224_1 = (_zz_when_Fp16Ops_l224_7 != (_zz_when_Fp16Ops_l224_6 ? _zz_when_Fp16Ops_l173_2 : _zz_when_Fp16Ops_l173_3));
  always @(*) begin
    if(when_Fp16Ops_l224_1) begin
      _zz_when_Fp16Ops_l232_5 = (_zz__zz_when_Fp16Ops_l232_5 - _zz__zz_when_Fp16Ops_l232_5_1);
    end else begin
      _zz_when_Fp16Ops_l232_5 = (_zz__zz_when_Fp16Ops_l232_5_2 + _zz__zz_when_Fp16Ops_l232_5_3);
    end
  end

  assign when_Fp16Ops_l232_1 = (_zz_when_Fp16Ops_l232_5 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l272_1 = 4'b0000;
    if(when_Fp16Ops_l244_1) begin
      switch_Fp16Ops_l272_1 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l245_1) begin
        switch_Fp16Ops_l272_1 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l246_1) begin
          switch_Fp16Ops_l272_1 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l247_1) begin
            switch_Fp16Ops_l272_1 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l248_1) begin
              switch_Fp16Ops_l272_1 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l249_1) begin
                switch_Fp16Ops_l272_1 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l250_1) begin
                  switch_Fp16Ops_l272_1 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l251_1) begin
                    switch_Fp16Ops_l272_1 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l252_1) begin
                      switch_Fp16Ops_l272_1 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l253_1) begin
                        switch_Fp16Ops_l272_1 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l254_1) begin
                          switch_Fp16Ops_l272_1 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l255_1) begin
                            switch_Fp16Ops_l272_1 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l256_1) begin
                              switch_Fp16Ops_l272_1 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l272_1 = 4'b0000;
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

  assign when_Fp16Ops_l244_1 = _zz_when_Fp16Ops_l232_5[13];
  assign when_Fp16Ops_l245_1 = _zz_when_Fp16Ops_l232_5[12];
  assign when_Fp16Ops_l246_1 = _zz_when_Fp16Ops_l232_5[11];
  assign when_Fp16Ops_l247_1 = _zz_when_Fp16Ops_l232_5[10];
  assign when_Fp16Ops_l248_1 = _zz_when_Fp16Ops_l232_5[9];
  assign when_Fp16Ops_l249_1 = _zz_when_Fp16Ops_l232_5[8];
  assign when_Fp16Ops_l250_1 = _zz_when_Fp16Ops_l232_5[7];
  assign when_Fp16Ops_l251_1 = _zz_when_Fp16Ops_l232_5[6];
  assign when_Fp16Ops_l252_1 = _zz_when_Fp16Ops_l232_5[5];
  assign when_Fp16Ops_l253_1 = _zz_when_Fp16Ops_l232_5[4];
  assign when_Fp16Ops_l254_1 = _zz_when_Fp16Ops_l232_5[3];
  assign when_Fp16Ops_l255_1 = _zz_when_Fp16Ops_l232_5[2];
  assign when_Fp16Ops_l256_1 = _zz_when_Fp16Ops_l232_5[1];
  always @(*) begin
    case(switch_Fp16Ops_l272_1)
      4'b1101 : begin
        _zz_when_Fp16Ops_l298_2 = (_zz_when_Fp16Ops_l232_5 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l298_2 = _zz_when_Fp16Ops_l232_5;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l298_2 = (_zz_when_Fp16Ops_l232_5 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l298_2 = (_zz_when_Fp16Ops_l232_5 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l298_2 = (_zz_when_Fp16Ops_l232_5 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l298_2 = (_zz_when_Fp16Ops_l232_5 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l298_2 = (_zz_when_Fp16Ops_l232_5 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l298_2 = (_zz_when_Fp16Ops_l232_5 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l298_2 = (_zz_when_Fp16Ops_l232_5 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l298_2 = (_zz_when_Fp16Ops_l232_5 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l298_2 = (_zz_when_Fp16Ops_l232_5 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l298_2 = (_zz_when_Fp16Ops_l232_5 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l298_2 = (_zz_when_Fp16Ops_l232_5 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l298_2 = (_zz_when_Fp16Ops_l232_5 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l298_3 = (_zz__zz_when_Fp16Ops_l298_3 + _zz__zz_when_Fp16Ops_l298_3_2);
  assign when_Fp16Ops_l298_1 = _zz_when_Fp16Ops_l298_3[10];
  assign _zz_when_Fp16Ops_l304_1 = ($signed(_zz__zz_when_Fp16Ops_l304_1_1) + $signed(_zz__zz_when_Fp16Ops_l304_1_7));
  always @(*) begin
    if(when_Fp16Ops_l298_1) begin
      _zz_sub_result_0_1 = 10'h0;
    end else begin
      _zz_sub_result_0_1 = _zz_when_Fp16Ops_l298_3[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_1 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_1));
  assign when_Fp16Ops_l306_1 = ($signed(_zz_when_Fp16Ops_l304_1) <= $signed(8'h0));
  assign when_Fp16Ops_l172_1 = (when_Fp16Ops_l178_1 && when_Fp16Ops_l180_1);
  assign when_Fp16Ops_l182_1 = (when_Fp16Ops_l184_1 && when_Fp16Ops_l186_1);
  assign sub_result_0 = _zz_sub_result_0;
  assign _zz_when_Fp16Ops_l76_16 = (((a_lanes_0[14 : 10] == 5'h0) && (a_lanes_0[9 : 0] != 10'h0)) ? {a_lanes_0[15],15'h0} : a_lanes_0);
  assign _zz_when_Fp16Ops_l76_17 = (((b_lanes_0[14 : 10] == 5'h0) && (b_lanes_0[9 : 0] != 10'h0)) ? {b_lanes_0[15],15'h0} : b_lanes_0);
  assign _zz_mul_result_0_1 = (_zz_when_Fp16Ops_l76_16[15] ^ _zz_when_Fp16Ops_l76_17[15]);
  assign _zz_when_Fp16Ops_l78_32 = (_zz_when_Fp16Ops_l76_16[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_33 = (_zz_when_Fp16Ops_l76_17[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_34 = ((_zz_when_Fp16Ops_l76_16[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_16[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_35 = ((_zz_when_Fp16Ops_l76_17[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_17[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_8 = (((_zz_when_Fp16Ops_l76_16[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_16[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_17[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_17[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_8) begin
      _zz_mul_result_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_8) begin
        _zz_mul_result_0 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_8) begin
          _zz_mul_result_0 = {{_zz_mul_result_0_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_8) begin
            _zz_mul_result_0 = {_zz_mul_result_0_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_8) begin
              _zz_mul_result_0 = {{_zz_mul_result_0_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_8) begin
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

  assign _zz_when_Fp16Ops_l108_8 = ({1'b1,_zz_when_Fp16Ops_l76_16[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_17[9 : 0]});
  assign when_Fp16Ops_l108_8 = _zz_when_Fp16Ops_l108_8[21];
  always @(*) begin
    if(when_Fp16Ops_l108_8) begin
      _zz_when_Fp16Ops_l121_24 = _zz_when_Fp16Ops_l108_8[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l121_24 = _zz_when_Fp16Ops_l108_8[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l108_8) begin
      _zz_when_Fp16Ops_l121_25 = _zz_when_Fp16Ops_l108_8[10];
    end else begin
      _zz_when_Fp16Ops_l121_25 = _zz_when_Fp16Ops_l108_8[9];
    end
  end

  assign _zz_when_Fp16Ops_l121_26 = (_zz__zz_when_Fp16Ops_l121_26 + _zz__zz_when_Fp16Ops_l121_26_1);
  assign when_Fp16Ops_l121_8 = _zz_when_Fp16Ops_l121_26[10];
  assign _zz_when_Fp16Ops_l128_8 = ($signed(_zz__zz_when_Fp16Ops_l128_8_1) + $signed(_zz__zz_when_Fp16Ops_l128_8_13));
  always @(*) begin
    if(when_Fp16Ops_l121_8) begin
      _zz_mul_result_0_2 = 10'h0;
    end else begin
      _zz_mul_result_0_2 = _zz_when_Fp16Ops_l121_26[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_8 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_8));
  assign when_Fp16Ops_l130_8 = ($signed(_zz_when_Fp16Ops_l128_8) <= $signed(8'h0));
  assign when_Fp16Ops_l78_8 = ((_zz_when_Fp16Ops_l78_34 && _zz_when_Fp16Ops_l78_33) || (_zz_when_Fp16Ops_l78_32 && _zz_when_Fp16Ops_l78_35));
  assign when_Fp16Ops_l80_8 = (_zz_when_Fp16Ops_l78_34 || _zz_when_Fp16Ops_l78_35);
  assign when_Fp16Ops_l82_8 = (_zz_when_Fp16Ops_l78_32 || _zz_when_Fp16Ops_l78_33);
  assign mul_result_0 = _zz_mul_result_0;
  assign _zz_when_Fp16Ops_l184_2 = (((a_lanes_1[14 : 10] == 5'h0) && (a_lanes_1[9 : 0] != 10'h0)) ? {a_lanes_1[15],15'h0} : a_lanes_1);
  assign _zz_when_Fp16Ops_l186_3 = (((b_lanes_1[14 : 10] == 5'h0) && (b_lanes_1[9 : 0] != 10'h0)) ? {b_lanes_1[15],15'h0} : b_lanes_1);
  assign _zz_when_Fp16Ops_l173_4 = _zz_when_Fp16Ops_l184_2[15];
  assign _zz_when_Fp16Ops_l173_5 = _zz_when_Fp16Ops_l186_3[15];
  assign _zz_when_Fp16Ops_l213_8 = _zz_when_Fp16Ops_l184_2[14 : 10];
  assign _zz_when_Fp16Ops_l213_9 = _zz_when_Fp16Ops_l186_3[14 : 10];
  assign when_Fp16Ops_l184_2 = (_zz_when_Fp16Ops_l184_2[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_2 = (_zz_when_Fp16Ops_l186_3[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_2 = ((_zz_when_Fp16Ops_l184_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_2 = ((_zz_when_Fp16Ops_l186_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_2 = (((_zz_when_Fp16Ops_l184_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_2[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_3[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_2) begin
      _zz_add_result_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_2) begin
        if(when_Fp16Ops_l173_2) begin
          _zz_add_result_1 = 16'h7e00;
        end else begin
          _zz_add_result_1 = _zz_when_Fp16Ops_l184_2;
        end
      end else begin
        if(when_Fp16Ops_l178_2) begin
          _zz_add_result_1 = _zz_when_Fp16Ops_l184_2;
        end else begin
          if(when_Fp16Ops_l180_2) begin
            _zz_add_result_1 = _zz_when_Fp16Ops_l186_3;
          end else begin
            if(when_Fp16Ops_l182_2) begin
              _zz_add_result_1 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_2) begin
                _zz_add_result_1 = _zz_when_Fp16Ops_l186_3;
              end else begin
                if(when_Fp16Ops_l186_2) begin
                  _zz_add_result_1 = _zz_when_Fp16Ops_l184_2;
                end else begin
                  if(when_Fp16Ops_l232_2) begin
                    _zz_add_result_1 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_2) begin
                      _zz_add_result_1 = {{_zz_when_Fp16Ops_l224_11,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_2) begin
                        _zz_add_result_1 = {_zz_when_Fp16Ops_l224_11,15'h0};
                      end else begin
                        _zz_add_result_1 = {{_zz_when_Fp16Ops_l224_11,_zz__zz_add_result_1},_zz_add_result_1_1};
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

  assign when_Fp16Ops_l173_2 = (_zz_when_Fp16Ops_l173_4 != _zz_when_Fp16Ops_l173_5);
  assign _zz_when_Fp16Ops_l224_8 = {1'b1,_zz_when_Fp16Ops_l184_2[9 : 0]};
  assign _zz_when_Fp16Ops_l224_9 = {1'b1,_zz_when_Fp16Ops_l186_3[9 : 0]};
  assign _zz_when_Fp16Ops_l224_10 = ((_zz_when_Fp16Ops_l213_8 < _zz_when_Fp16Ops_l213_9) || ((_zz_when_Fp16Ops_l213_9 == _zz_when_Fp16Ops_l213_8) && (_zz_when_Fp16Ops_l224_8 < _zz_when_Fp16Ops_l224_9)));
  assign _zz_when_Fp16Ops_l224_11 = (_zz_when_Fp16Ops_l224_10 ? _zz_when_Fp16Ops_l173_5 : _zz_when_Fp16Ops_l173_4);
  assign _zz_when_Fp16Ops_l213_10 = (_zz_when_Fp16Ops_l224_10 ? _zz_when_Fp16Ops_l213_9 : _zz_when_Fp16Ops_l213_8);
  assign _zz_when_Fp16Ops_l213_11 = (_zz_when_Fp16Ops_l213_10 - (_zz_when_Fp16Ops_l224_10 ? _zz_when_Fp16Ops_l213_8 : _zz_when_Fp16Ops_l213_9));
  assign _zz_when_Fp16Ops_l232_6 = {(_zz_when_Fp16Ops_l224_10 ? _zz_when_Fp16Ops_l224_9 : _zz_when_Fp16Ops_l224_8),2'b00};
  assign when_Fp16Ops_l213_2 = (5'h0d <= _zz_when_Fp16Ops_l213_11);
  always @(*) begin
    if(when_Fp16Ops_l213_2) begin
      _zz_when_Fp16Ops_l232_7 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l232_7 = ({(_zz_when_Fp16Ops_l224_10 ? _zz_when_Fp16Ops_l224_8 : _zz_when_Fp16Ops_l224_9),2'b00} >>> _zz_when_Fp16Ops_l213_11);
    end
  end

  assign when_Fp16Ops_l224_2 = (_zz_when_Fp16Ops_l224_11 != (_zz_when_Fp16Ops_l224_10 ? _zz_when_Fp16Ops_l173_4 : _zz_when_Fp16Ops_l173_5));
  always @(*) begin
    if(when_Fp16Ops_l224_2) begin
      _zz_when_Fp16Ops_l232_8 = (_zz__zz_when_Fp16Ops_l232_8 - _zz__zz_when_Fp16Ops_l232_8_1);
    end else begin
      _zz_when_Fp16Ops_l232_8 = (_zz__zz_when_Fp16Ops_l232_8_2 + _zz__zz_when_Fp16Ops_l232_8_3);
    end
  end

  assign when_Fp16Ops_l232_2 = (_zz_when_Fp16Ops_l232_8 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l272_2 = 4'b0000;
    if(when_Fp16Ops_l244_2) begin
      switch_Fp16Ops_l272_2 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l245_2) begin
        switch_Fp16Ops_l272_2 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l246_2) begin
          switch_Fp16Ops_l272_2 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l247_2) begin
            switch_Fp16Ops_l272_2 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l248_2) begin
              switch_Fp16Ops_l272_2 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l249_2) begin
                switch_Fp16Ops_l272_2 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l250_2) begin
                  switch_Fp16Ops_l272_2 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l251_2) begin
                    switch_Fp16Ops_l272_2 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l252_2) begin
                      switch_Fp16Ops_l272_2 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l253_2) begin
                        switch_Fp16Ops_l272_2 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l254_2) begin
                          switch_Fp16Ops_l272_2 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l255_2) begin
                            switch_Fp16Ops_l272_2 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l256_2) begin
                              switch_Fp16Ops_l272_2 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l272_2 = 4'b0000;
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

  assign when_Fp16Ops_l244_2 = _zz_when_Fp16Ops_l232_8[13];
  assign when_Fp16Ops_l245_2 = _zz_when_Fp16Ops_l232_8[12];
  assign when_Fp16Ops_l246_2 = _zz_when_Fp16Ops_l232_8[11];
  assign when_Fp16Ops_l247_2 = _zz_when_Fp16Ops_l232_8[10];
  assign when_Fp16Ops_l248_2 = _zz_when_Fp16Ops_l232_8[9];
  assign when_Fp16Ops_l249_2 = _zz_when_Fp16Ops_l232_8[8];
  assign when_Fp16Ops_l250_2 = _zz_when_Fp16Ops_l232_8[7];
  assign when_Fp16Ops_l251_2 = _zz_when_Fp16Ops_l232_8[6];
  assign when_Fp16Ops_l252_2 = _zz_when_Fp16Ops_l232_8[5];
  assign when_Fp16Ops_l253_2 = _zz_when_Fp16Ops_l232_8[4];
  assign when_Fp16Ops_l254_2 = _zz_when_Fp16Ops_l232_8[3];
  assign when_Fp16Ops_l255_2 = _zz_when_Fp16Ops_l232_8[2];
  assign when_Fp16Ops_l256_2 = _zz_when_Fp16Ops_l232_8[1];
  always @(*) begin
    case(switch_Fp16Ops_l272_2)
      4'b1101 : begin
        _zz_when_Fp16Ops_l298_4 = (_zz_when_Fp16Ops_l232_8 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l298_4 = _zz_when_Fp16Ops_l232_8;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l298_4 = (_zz_when_Fp16Ops_l232_8 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l298_4 = (_zz_when_Fp16Ops_l232_8 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l298_4 = (_zz_when_Fp16Ops_l232_8 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l298_4 = (_zz_when_Fp16Ops_l232_8 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l298_4 = (_zz_when_Fp16Ops_l232_8 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l298_4 = (_zz_when_Fp16Ops_l232_8 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l298_4 = (_zz_when_Fp16Ops_l232_8 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l298_4 = (_zz_when_Fp16Ops_l232_8 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l298_4 = (_zz_when_Fp16Ops_l232_8 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l298_4 = (_zz_when_Fp16Ops_l232_8 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l298_4 = (_zz_when_Fp16Ops_l232_8 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l298_4 = (_zz_when_Fp16Ops_l232_8 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l298_5 = (_zz__zz_when_Fp16Ops_l298_5 + _zz__zz_when_Fp16Ops_l298_5_2);
  assign when_Fp16Ops_l298_2 = _zz_when_Fp16Ops_l298_5[10];
  assign _zz_when_Fp16Ops_l304_2 = ($signed(_zz__zz_when_Fp16Ops_l304_2_1) + $signed(_zz__zz_when_Fp16Ops_l304_2_7));
  always @(*) begin
    if(when_Fp16Ops_l298_2) begin
      _zz_add_result_1_1 = 10'h0;
    end else begin
      _zz_add_result_1_1 = _zz_when_Fp16Ops_l298_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_2 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_2));
  assign when_Fp16Ops_l306_2 = ($signed(_zz_when_Fp16Ops_l304_2) <= $signed(8'h0));
  assign when_Fp16Ops_l172_2 = (when_Fp16Ops_l178_2 && when_Fp16Ops_l180_2);
  assign when_Fp16Ops_l182_2 = (when_Fp16Ops_l184_2 && when_Fp16Ops_l186_2);
  assign add_result_1 = _zz_add_result_1;
  assign _zz_when_Fp16Ops_l186_4 = {(! b_lanes_1[15]),b_lanes_1[14 : 0]};
  assign _zz_when_Fp16Ops_l184_3 = (((a_lanes_1[14 : 10] == 5'h0) && (a_lanes_1[9 : 0] != 10'h0)) ? {a_lanes_1[15],15'h0} : a_lanes_1);
  assign _zz_when_Fp16Ops_l186_5 = (((_zz_when_Fp16Ops_l186_4[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l186_4[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l186_4[15],15'h0} : _zz_when_Fp16Ops_l186_4);
  assign _zz_when_Fp16Ops_l173_6 = _zz_when_Fp16Ops_l184_3[15];
  assign _zz_when_Fp16Ops_l173_7 = _zz_when_Fp16Ops_l186_5[15];
  assign _zz_when_Fp16Ops_l213_12 = _zz_when_Fp16Ops_l184_3[14 : 10];
  assign _zz_when_Fp16Ops_l213_13 = _zz_when_Fp16Ops_l186_5[14 : 10];
  assign when_Fp16Ops_l184_3 = (_zz_when_Fp16Ops_l184_3[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_3 = (_zz_when_Fp16Ops_l186_5[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_3 = ((_zz_when_Fp16Ops_l184_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_3 = ((_zz_when_Fp16Ops_l186_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_3 = (((_zz_when_Fp16Ops_l184_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_3[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_5[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_3) begin
      _zz_sub_result_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_3) begin
        if(when_Fp16Ops_l173_3) begin
          _zz_sub_result_1 = 16'h7e00;
        end else begin
          _zz_sub_result_1 = _zz_when_Fp16Ops_l184_3;
        end
      end else begin
        if(when_Fp16Ops_l178_3) begin
          _zz_sub_result_1 = _zz_when_Fp16Ops_l184_3;
        end else begin
          if(when_Fp16Ops_l180_3) begin
            _zz_sub_result_1 = _zz_when_Fp16Ops_l186_5;
          end else begin
            if(when_Fp16Ops_l182_3) begin
              _zz_sub_result_1 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_3) begin
                _zz_sub_result_1 = _zz_when_Fp16Ops_l186_5;
              end else begin
                if(when_Fp16Ops_l186_3) begin
                  _zz_sub_result_1 = _zz_when_Fp16Ops_l184_3;
                end else begin
                  if(when_Fp16Ops_l232_3) begin
                    _zz_sub_result_1 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_3) begin
                      _zz_sub_result_1 = {{_zz_when_Fp16Ops_l224_15,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_3) begin
                        _zz_sub_result_1 = {_zz_when_Fp16Ops_l224_15,15'h0};
                      end else begin
                        _zz_sub_result_1 = {{_zz_when_Fp16Ops_l224_15,_zz__zz_sub_result_1},_zz_sub_result_1_1};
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

  assign when_Fp16Ops_l173_3 = (_zz_when_Fp16Ops_l173_6 != _zz_when_Fp16Ops_l173_7);
  assign _zz_when_Fp16Ops_l224_12 = {1'b1,_zz_when_Fp16Ops_l184_3[9 : 0]};
  assign _zz_when_Fp16Ops_l224_13 = {1'b1,_zz_when_Fp16Ops_l186_5[9 : 0]};
  assign _zz_when_Fp16Ops_l224_14 = ((_zz_when_Fp16Ops_l213_12 < _zz_when_Fp16Ops_l213_13) || ((_zz_when_Fp16Ops_l213_13 == _zz_when_Fp16Ops_l213_12) && (_zz_when_Fp16Ops_l224_12 < _zz_when_Fp16Ops_l224_13)));
  assign _zz_when_Fp16Ops_l224_15 = (_zz_when_Fp16Ops_l224_14 ? _zz_when_Fp16Ops_l173_7 : _zz_when_Fp16Ops_l173_6);
  assign _zz_when_Fp16Ops_l213_14 = (_zz_when_Fp16Ops_l224_14 ? _zz_when_Fp16Ops_l213_13 : _zz_when_Fp16Ops_l213_12);
  assign _zz_when_Fp16Ops_l213_15 = (_zz_when_Fp16Ops_l213_14 - (_zz_when_Fp16Ops_l224_14 ? _zz_when_Fp16Ops_l213_12 : _zz_when_Fp16Ops_l213_13));
  assign _zz_when_Fp16Ops_l232_9 = {(_zz_when_Fp16Ops_l224_14 ? _zz_when_Fp16Ops_l224_13 : _zz_when_Fp16Ops_l224_12),2'b00};
  assign when_Fp16Ops_l213_3 = (5'h0d <= _zz_when_Fp16Ops_l213_15);
  always @(*) begin
    if(when_Fp16Ops_l213_3) begin
      _zz_when_Fp16Ops_l232_10 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l232_10 = ({(_zz_when_Fp16Ops_l224_14 ? _zz_when_Fp16Ops_l224_12 : _zz_when_Fp16Ops_l224_13),2'b00} >>> _zz_when_Fp16Ops_l213_15);
    end
  end

  assign when_Fp16Ops_l224_3 = (_zz_when_Fp16Ops_l224_15 != (_zz_when_Fp16Ops_l224_14 ? _zz_when_Fp16Ops_l173_6 : _zz_when_Fp16Ops_l173_7));
  always @(*) begin
    if(when_Fp16Ops_l224_3) begin
      _zz_when_Fp16Ops_l232_11 = (_zz__zz_when_Fp16Ops_l232_11 - _zz__zz_when_Fp16Ops_l232_11_1);
    end else begin
      _zz_when_Fp16Ops_l232_11 = (_zz__zz_when_Fp16Ops_l232_11_2 + _zz__zz_when_Fp16Ops_l232_11_3);
    end
  end

  assign when_Fp16Ops_l232_3 = (_zz_when_Fp16Ops_l232_11 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l272_3 = 4'b0000;
    if(when_Fp16Ops_l244_3) begin
      switch_Fp16Ops_l272_3 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l245_3) begin
        switch_Fp16Ops_l272_3 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l246_3) begin
          switch_Fp16Ops_l272_3 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l247_3) begin
            switch_Fp16Ops_l272_3 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l248_3) begin
              switch_Fp16Ops_l272_3 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l249_3) begin
                switch_Fp16Ops_l272_3 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l250_3) begin
                  switch_Fp16Ops_l272_3 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l251_3) begin
                    switch_Fp16Ops_l272_3 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l252_3) begin
                      switch_Fp16Ops_l272_3 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l253_3) begin
                        switch_Fp16Ops_l272_3 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l254_3) begin
                          switch_Fp16Ops_l272_3 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l255_3) begin
                            switch_Fp16Ops_l272_3 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l256_3) begin
                              switch_Fp16Ops_l272_3 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l272_3 = 4'b0000;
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

  assign when_Fp16Ops_l244_3 = _zz_when_Fp16Ops_l232_11[13];
  assign when_Fp16Ops_l245_3 = _zz_when_Fp16Ops_l232_11[12];
  assign when_Fp16Ops_l246_3 = _zz_when_Fp16Ops_l232_11[11];
  assign when_Fp16Ops_l247_3 = _zz_when_Fp16Ops_l232_11[10];
  assign when_Fp16Ops_l248_3 = _zz_when_Fp16Ops_l232_11[9];
  assign when_Fp16Ops_l249_3 = _zz_when_Fp16Ops_l232_11[8];
  assign when_Fp16Ops_l250_3 = _zz_when_Fp16Ops_l232_11[7];
  assign when_Fp16Ops_l251_3 = _zz_when_Fp16Ops_l232_11[6];
  assign when_Fp16Ops_l252_3 = _zz_when_Fp16Ops_l232_11[5];
  assign when_Fp16Ops_l253_3 = _zz_when_Fp16Ops_l232_11[4];
  assign when_Fp16Ops_l254_3 = _zz_when_Fp16Ops_l232_11[3];
  assign when_Fp16Ops_l255_3 = _zz_when_Fp16Ops_l232_11[2];
  assign when_Fp16Ops_l256_3 = _zz_when_Fp16Ops_l232_11[1];
  always @(*) begin
    case(switch_Fp16Ops_l272_3)
      4'b1101 : begin
        _zz_when_Fp16Ops_l298_6 = (_zz_when_Fp16Ops_l232_11 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l298_6 = _zz_when_Fp16Ops_l232_11;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l298_6 = (_zz_when_Fp16Ops_l232_11 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l298_6 = (_zz_when_Fp16Ops_l232_11 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l298_6 = (_zz_when_Fp16Ops_l232_11 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l298_6 = (_zz_when_Fp16Ops_l232_11 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l298_6 = (_zz_when_Fp16Ops_l232_11 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l298_6 = (_zz_when_Fp16Ops_l232_11 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l298_6 = (_zz_when_Fp16Ops_l232_11 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l298_6 = (_zz_when_Fp16Ops_l232_11 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l298_6 = (_zz_when_Fp16Ops_l232_11 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l298_6 = (_zz_when_Fp16Ops_l232_11 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l298_6 = (_zz_when_Fp16Ops_l232_11 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l298_6 = (_zz_when_Fp16Ops_l232_11 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l298_7 = (_zz__zz_when_Fp16Ops_l298_7 + _zz__zz_when_Fp16Ops_l298_7_2);
  assign when_Fp16Ops_l298_3 = _zz_when_Fp16Ops_l298_7[10];
  assign _zz_when_Fp16Ops_l304_3 = ($signed(_zz__zz_when_Fp16Ops_l304_3_1) + $signed(_zz__zz_when_Fp16Ops_l304_3_7));
  always @(*) begin
    if(when_Fp16Ops_l298_3) begin
      _zz_sub_result_1_1 = 10'h0;
    end else begin
      _zz_sub_result_1_1 = _zz_when_Fp16Ops_l298_7[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_3 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_3));
  assign when_Fp16Ops_l306_3 = ($signed(_zz_when_Fp16Ops_l304_3) <= $signed(8'h0));
  assign when_Fp16Ops_l172_3 = (when_Fp16Ops_l178_3 && when_Fp16Ops_l180_3);
  assign when_Fp16Ops_l182_3 = (when_Fp16Ops_l184_3 && when_Fp16Ops_l186_3);
  assign sub_result_1 = _zz_sub_result_1;
  assign _zz_when_Fp16Ops_l76_18 = (((a_lanes_1[14 : 10] == 5'h0) && (a_lanes_1[9 : 0] != 10'h0)) ? {a_lanes_1[15],15'h0} : a_lanes_1);
  assign _zz_when_Fp16Ops_l76_19 = (((b_lanes_1[14 : 10] == 5'h0) && (b_lanes_1[9 : 0] != 10'h0)) ? {b_lanes_1[15],15'h0} : b_lanes_1);
  assign _zz_mul_result_1_1 = (_zz_when_Fp16Ops_l76_18[15] ^ _zz_when_Fp16Ops_l76_19[15]);
  assign _zz_when_Fp16Ops_l78_36 = (_zz_when_Fp16Ops_l76_18[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_37 = (_zz_when_Fp16Ops_l76_19[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_38 = ((_zz_when_Fp16Ops_l76_18[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_18[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_39 = ((_zz_when_Fp16Ops_l76_19[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_19[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_9 = (((_zz_when_Fp16Ops_l76_18[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_18[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_19[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_19[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_9) begin
      _zz_mul_result_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_9) begin
        _zz_mul_result_1 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_9) begin
          _zz_mul_result_1 = {{_zz_mul_result_1_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_9) begin
            _zz_mul_result_1 = {_zz_mul_result_1_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_9) begin
              _zz_mul_result_1 = {{_zz_mul_result_1_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_9) begin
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

  assign _zz_when_Fp16Ops_l108_9 = ({1'b1,_zz_when_Fp16Ops_l76_18[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_19[9 : 0]});
  assign when_Fp16Ops_l108_9 = _zz_when_Fp16Ops_l108_9[21];
  always @(*) begin
    if(when_Fp16Ops_l108_9) begin
      _zz_when_Fp16Ops_l121_27 = _zz_when_Fp16Ops_l108_9[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l121_27 = _zz_when_Fp16Ops_l108_9[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l108_9) begin
      _zz_when_Fp16Ops_l121_28 = _zz_when_Fp16Ops_l108_9[10];
    end else begin
      _zz_when_Fp16Ops_l121_28 = _zz_when_Fp16Ops_l108_9[9];
    end
  end

  assign _zz_when_Fp16Ops_l121_29 = (_zz__zz_when_Fp16Ops_l121_29 + _zz__zz_when_Fp16Ops_l121_29_1);
  assign when_Fp16Ops_l121_9 = _zz_when_Fp16Ops_l121_29[10];
  assign _zz_when_Fp16Ops_l128_9 = ($signed(_zz__zz_when_Fp16Ops_l128_9_1) + $signed(_zz__zz_when_Fp16Ops_l128_9_13));
  always @(*) begin
    if(when_Fp16Ops_l121_9) begin
      _zz_mul_result_1_2 = 10'h0;
    end else begin
      _zz_mul_result_1_2 = _zz_when_Fp16Ops_l121_29[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_9 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_9));
  assign when_Fp16Ops_l130_9 = ($signed(_zz_when_Fp16Ops_l128_9) <= $signed(8'h0));
  assign when_Fp16Ops_l78_9 = ((_zz_when_Fp16Ops_l78_38 && _zz_when_Fp16Ops_l78_37) || (_zz_when_Fp16Ops_l78_36 && _zz_when_Fp16Ops_l78_39));
  assign when_Fp16Ops_l80_9 = (_zz_when_Fp16Ops_l78_38 || _zz_when_Fp16Ops_l78_39);
  assign when_Fp16Ops_l82_9 = (_zz_when_Fp16Ops_l78_36 || _zz_when_Fp16Ops_l78_37);
  assign mul_result_1 = _zz_mul_result_1;
  assign _zz_when_Fp16Ops_l184_4 = (((a_lanes_2[14 : 10] == 5'h0) && (a_lanes_2[9 : 0] != 10'h0)) ? {a_lanes_2[15],15'h0} : a_lanes_2);
  assign _zz_when_Fp16Ops_l186_6 = (((b_lanes_2[14 : 10] == 5'h0) && (b_lanes_2[9 : 0] != 10'h0)) ? {b_lanes_2[15],15'h0} : b_lanes_2);
  assign _zz_when_Fp16Ops_l173_8 = _zz_when_Fp16Ops_l184_4[15];
  assign _zz_when_Fp16Ops_l173_9 = _zz_when_Fp16Ops_l186_6[15];
  assign _zz_when_Fp16Ops_l213_16 = _zz_when_Fp16Ops_l184_4[14 : 10];
  assign _zz_when_Fp16Ops_l213_17 = _zz_when_Fp16Ops_l186_6[14 : 10];
  assign when_Fp16Ops_l184_4 = (_zz_when_Fp16Ops_l184_4[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_4 = (_zz_when_Fp16Ops_l186_6[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_4 = ((_zz_when_Fp16Ops_l184_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_4[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_4 = ((_zz_when_Fp16Ops_l186_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_6[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_4 = (((_zz_when_Fp16Ops_l184_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_4[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_6[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_4) begin
      _zz_add_result_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_4) begin
        if(when_Fp16Ops_l173_4) begin
          _zz_add_result_2 = 16'h7e00;
        end else begin
          _zz_add_result_2 = _zz_when_Fp16Ops_l184_4;
        end
      end else begin
        if(when_Fp16Ops_l178_4) begin
          _zz_add_result_2 = _zz_when_Fp16Ops_l184_4;
        end else begin
          if(when_Fp16Ops_l180_4) begin
            _zz_add_result_2 = _zz_when_Fp16Ops_l186_6;
          end else begin
            if(when_Fp16Ops_l182_4) begin
              _zz_add_result_2 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_4) begin
                _zz_add_result_2 = _zz_when_Fp16Ops_l186_6;
              end else begin
                if(when_Fp16Ops_l186_4) begin
                  _zz_add_result_2 = _zz_when_Fp16Ops_l184_4;
                end else begin
                  if(when_Fp16Ops_l232_4) begin
                    _zz_add_result_2 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_4) begin
                      _zz_add_result_2 = {{_zz_when_Fp16Ops_l224_19,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_4) begin
                        _zz_add_result_2 = {_zz_when_Fp16Ops_l224_19,15'h0};
                      end else begin
                        _zz_add_result_2 = {{_zz_when_Fp16Ops_l224_19,_zz__zz_add_result_2},_zz_add_result_2_1};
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

  assign when_Fp16Ops_l173_4 = (_zz_when_Fp16Ops_l173_8 != _zz_when_Fp16Ops_l173_9);
  assign _zz_when_Fp16Ops_l224_16 = {1'b1,_zz_when_Fp16Ops_l184_4[9 : 0]};
  assign _zz_when_Fp16Ops_l224_17 = {1'b1,_zz_when_Fp16Ops_l186_6[9 : 0]};
  assign _zz_when_Fp16Ops_l224_18 = ((_zz_when_Fp16Ops_l213_16 < _zz_when_Fp16Ops_l213_17) || ((_zz_when_Fp16Ops_l213_17 == _zz_when_Fp16Ops_l213_16) && (_zz_when_Fp16Ops_l224_16 < _zz_when_Fp16Ops_l224_17)));
  assign _zz_when_Fp16Ops_l224_19 = (_zz_when_Fp16Ops_l224_18 ? _zz_when_Fp16Ops_l173_9 : _zz_when_Fp16Ops_l173_8);
  assign _zz_when_Fp16Ops_l213_18 = (_zz_when_Fp16Ops_l224_18 ? _zz_when_Fp16Ops_l213_17 : _zz_when_Fp16Ops_l213_16);
  assign _zz_when_Fp16Ops_l213_19 = (_zz_when_Fp16Ops_l213_18 - (_zz_when_Fp16Ops_l224_18 ? _zz_when_Fp16Ops_l213_16 : _zz_when_Fp16Ops_l213_17));
  assign _zz_when_Fp16Ops_l232_12 = {(_zz_when_Fp16Ops_l224_18 ? _zz_when_Fp16Ops_l224_17 : _zz_when_Fp16Ops_l224_16),2'b00};
  assign when_Fp16Ops_l213_4 = (5'h0d <= _zz_when_Fp16Ops_l213_19);
  always @(*) begin
    if(when_Fp16Ops_l213_4) begin
      _zz_when_Fp16Ops_l232_13 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l232_13 = ({(_zz_when_Fp16Ops_l224_18 ? _zz_when_Fp16Ops_l224_16 : _zz_when_Fp16Ops_l224_17),2'b00} >>> _zz_when_Fp16Ops_l213_19);
    end
  end

  assign when_Fp16Ops_l224_4 = (_zz_when_Fp16Ops_l224_19 != (_zz_when_Fp16Ops_l224_18 ? _zz_when_Fp16Ops_l173_8 : _zz_when_Fp16Ops_l173_9));
  always @(*) begin
    if(when_Fp16Ops_l224_4) begin
      _zz_when_Fp16Ops_l232_14 = (_zz__zz_when_Fp16Ops_l232_14 - _zz__zz_when_Fp16Ops_l232_14_1);
    end else begin
      _zz_when_Fp16Ops_l232_14 = (_zz__zz_when_Fp16Ops_l232_14_2 + _zz__zz_when_Fp16Ops_l232_14_3);
    end
  end

  assign when_Fp16Ops_l232_4 = (_zz_when_Fp16Ops_l232_14 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l272_4 = 4'b0000;
    if(when_Fp16Ops_l244_4) begin
      switch_Fp16Ops_l272_4 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l245_4) begin
        switch_Fp16Ops_l272_4 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l246_4) begin
          switch_Fp16Ops_l272_4 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l247_4) begin
            switch_Fp16Ops_l272_4 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l248_4) begin
              switch_Fp16Ops_l272_4 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l249_4) begin
                switch_Fp16Ops_l272_4 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l250_4) begin
                  switch_Fp16Ops_l272_4 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l251_4) begin
                    switch_Fp16Ops_l272_4 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l252_4) begin
                      switch_Fp16Ops_l272_4 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l253_4) begin
                        switch_Fp16Ops_l272_4 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l254_4) begin
                          switch_Fp16Ops_l272_4 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l255_4) begin
                            switch_Fp16Ops_l272_4 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l256_4) begin
                              switch_Fp16Ops_l272_4 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l272_4 = 4'b0000;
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

  assign when_Fp16Ops_l244_4 = _zz_when_Fp16Ops_l232_14[13];
  assign when_Fp16Ops_l245_4 = _zz_when_Fp16Ops_l232_14[12];
  assign when_Fp16Ops_l246_4 = _zz_when_Fp16Ops_l232_14[11];
  assign when_Fp16Ops_l247_4 = _zz_when_Fp16Ops_l232_14[10];
  assign when_Fp16Ops_l248_4 = _zz_when_Fp16Ops_l232_14[9];
  assign when_Fp16Ops_l249_4 = _zz_when_Fp16Ops_l232_14[8];
  assign when_Fp16Ops_l250_4 = _zz_when_Fp16Ops_l232_14[7];
  assign when_Fp16Ops_l251_4 = _zz_when_Fp16Ops_l232_14[6];
  assign when_Fp16Ops_l252_4 = _zz_when_Fp16Ops_l232_14[5];
  assign when_Fp16Ops_l253_4 = _zz_when_Fp16Ops_l232_14[4];
  assign when_Fp16Ops_l254_4 = _zz_when_Fp16Ops_l232_14[3];
  assign when_Fp16Ops_l255_4 = _zz_when_Fp16Ops_l232_14[2];
  assign when_Fp16Ops_l256_4 = _zz_when_Fp16Ops_l232_14[1];
  always @(*) begin
    case(switch_Fp16Ops_l272_4)
      4'b1101 : begin
        _zz_when_Fp16Ops_l298_8 = (_zz_when_Fp16Ops_l232_14 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l298_8 = _zz_when_Fp16Ops_l232_14;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l298_8 = (_zz_when_Fp16Ops_l232_14 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l298_8 = (_zz_when_Fp16Ops_l232_14 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l298_8 = (_zz_when_Fp16Ops_l232_14 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l298_8 = (_zz_when_Fp16Ops_l232_14 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l298_8 = (_zz_when_Fp16Ops_l232_14 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l298_8 = (_zz_when_Fp16Ops_l232_14 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l298_8 = (_zz_when_Fp16Ops_l232_14 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l298_8 = (_zz_when_Fp16Ops_l232_14 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l298_8 = (_zz_when_Fp16Ops_l232_14 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l298_8 = (_zz_when_Fp16Ops_l232_14 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l298_8 = (_zz_when_Fp16Ops_l232_14 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l298_8 = (_zz_when_Fp16Ops_l232_14 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l298_9 = (_zz__zz_when_Fp16Ops_l298_9 + _zz__zz_when_Fp16Ops_l298_9_2);
  assign when_Fp16Ops_l298_4 = _zz_when_Fp16Ops_l298_9[10];
  assign _zz_when_Fp16Ops_l304_4 = ($signed(_zz__zz_when_Fp16Ops_l304_4_1) + $signed(_zz__zz_when_Fp16Ops_l304_4_7));
  always @(*) begin
    if(when_Fp16Ops_l298_4) begin
      _zz_add_result_2_1 = 10'h0;
    end else begin
      _zz_add_result_2_1 = _zz_when_Fp16Ops_l298_9[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_4 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_4));
  assign when_Fp16Ops_l306_4 = ($signed(_zz_when_Fp16Ops_l304_4) <= $signed(8'h0));
  assign when_Fp16Ops_l172_4 = (when_Fp16Ops_l178_4 && when_Fp16Ops_l180_4);
  assign when_Fp16Ops_l182_4 = (when_Fp16Ops_l184_4 && when_Fp16Ops_l186_4);
  assign add_result_2 = _zz_add_result_2;
  assign _zz_when_Fp16Ops_l186_7 = {(! b_lanes_2[15]),b_lanes_2[14 : 0]};
  assign _zz_when_Fp16Ops_l184_5 = (((a_lanes_2[14 : 10] == 5'h0) && (a_lanes_2[9 : 0] != 10'h0)) ? {a_lanes_2[15],15'h0} : a_lanes_2);
  assign _zz_when_Fp16Ops_l186_8 = (((_zz_when_Fp16Ops_l186_7[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l186_7[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l186_7[15],15'h0} : _zz_when_Fp16Ops_l186_7);
  assign _zz_when_Fp16Ops_l173_10 = _zz_when_Fp16Ops_l184_5[15];
  assign _zz_when_Fp16Ops_l173_11 = _zz_when_Fp16Ops_l186_8[15];
  assign _zz_when_Fp16Ops_l213_20 = _zz_when_Fp16Ops_l184_5[14 : 10];
  assign _zz_when_Fp16Ops_l213_21 = _zz_when_Fp16Ops_l186_8[14 : 10];
  assign when_Fp16Ops_l184_5 = (_zz_when_Fp16Ops_l184_5[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_5 = (_zz_when_Fp16Ops_l186_8[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_5 = ((_zz_when_Fp16Ops_l184_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_5 = ((_zz_when_Fp16Ops_l186_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_8[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_5 = (((_zz_when_Fp16Ops_l184_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_5[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_8[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_5) begin
      _zz_sub_result_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_5) begin
        if(when_Fp16Ops_l173_5) begin
          _zz_sub_result_2 = 16'h7e00;
        end else begin
          _zz_sub_result_2 = _zz_when_Fp16Ops_l184_5;
        end
      end else begin
        if(when_Fp16Ops_l178_5) begin
          _zz_sub_result_2 = _zz_when_Fp16Ops_l184_5;
        end else begin
          if(when_Fp16Ops_l180_5) begin
            _zz_sub_result_2 = _zz_when_Fp16Ops_l186_8;
          end else begin
            if(when_Fp16Ops_l182_5) begin
              _zz_sub_result_2 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_5) begin
                _zz_sub_result_2 = _zz_when_Fp16Ops_l186_8;
              end else begin
                if(when_Fp16Ops_l186_5) begin
                  _zz_sub_result_2 = _zz_when_Fp16Ops_l184_5;
                end else begin
                  if(when_Fp16Ops_l232_5) begin
                    _zz_sub_result_2 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_5) begin
                      _zz_sub_result_2 = {{_zz_when_Fp16Ops_l224_23,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_5) begin
                        _zz_sub_result_2 = {_zz_when_Fp16Ops_l224_23,15'h0};
                      end else begin
                        _zz_sub_result_2 = {{_zz_when_Fp16Ops_l224_23,_zz__zz_sub_result_2},_zz_sub_result_2_1};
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

  assign when_Fp16Ops_l173_5 = (_zz_when_Fp16Ops_l173_10 != _zz_when_Fp16Ops_l173_11);
  assign _zz_when_Fp16Ops_l224_20 = {1'b1,_zz_when_Fp16Ops_l184_5[9 : 0]};
  assign _zz_when_Fp16Ops_l224_21 = {1'b1,_zz_when_Fp16Ops_l186_8[9 : 0]};
  assign _zz_when_Fp16Ops_l224_22 = ((_zz_when_Fp16Ops_l213_20 < _zz_when_Fp16Ops_l213_21) || ((_zz_when_Fp16Ops_l213_21 == _zz_when_Fp16Ops_l213_20) && (_zz_when_Fp16Ops_l224_20 < _zz_when_Fp16Ops_l224_21)));
  assign _zz_when_Fp16Ops_l224_23 = (_zz_when_Fp16Ops_l224_22 ? _zz_when_Fp16Ops_l173_11 : _zz_when_Fp16Ops_l173_10);
  assign _zz_when_Fp16Ops_l213_22 = (_zz_when_Fp16Ops_l224_22 ? _zz_when_Fp16Ops_l213_21 : _zz_when_Fp16Ops_l213_20);
  assign _zz_when_Fp16Ops_l213_23 = (_zz_when_Fp16Ops_l213_22 - (_zz_when_Fp16Ops_l224_22 ? _zz_when_Fp16Ops_l213_20 : _zz_when_Fp16Ops_l213_21));
  assign _zz_when_Fp16Ops_l232_15 = {(_zz_when_Fp16Ops_l224_22 ? _zz_when_Fp16Ops_l224_21 : _zz_when_Fp16Ops_l224_20),2'b00};
  assign when_Fp16Ops_l213_5 = (5'h0d <= _zz_when_Fp16Ops_l213_23);
  always @(*) begin
    if(when_Fp16Ops_l213_5) begin
      _zz_when_Fp16Ops_l232_16 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l232_16 = ({(_zz_when_Fp16Ops_l224_22 ? _zz_when_Fp16Ops_l224_20 : _zz_when_Fp16Ops_l224_21),2'b00} >>> _zz_when_Fp16Ops_l213_23);
    end
  end

  assign when_Fp16Ops_l224_5 = (_zz_when_Fp16Ops_l224_23 != (_zz_when_Fp16Ops_l224_22 ? _zz_when_Fp16Ops_l173_10 : _zz_when_Fp16Ops_l173_11));
  always @(*) begin
    if(when_Fp16Ops_l224_5) begin
      _zz_when_Fp16Ops_l232_17 = (_zz__zz_when_Fp16Ops_l232_17 - _zz__zz_when_Fp16Ops_l232_17_1);
    end else begin
      _zz_when_Fp16Ops_l232_17 = (_zz__zz_when_Fp16Ops_l232_17_2 + _zz__zz_when_Fp16Ops_l232_17_3);
    end
  end

  assign when_Fp16Ops_l232_5 = (_zz_when_Fp16Ops_l232_17 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l272_5 = 4'b0000;
    if(when_Fp16Ops_l244_5) begin
      switch_Fp16Ops_l272_5 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l245_5) begin
        switch_Fp16Ops_l272_5 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l246_5) begin
          switch_Fp16Ops_l272_5 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l247_5) begin
            switch_Fp16Ops_l272_5 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l248_5) begin
              switch_Fp16Ops_l272_5 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l249_5) begin
                switch_Fp16Ops_l272_5 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l250_5) begin
                  switch_Fp16Ops_l272_5 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l251_5) begin
                    switch_Fp16Ops_l272_5 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l252_5) begin
                      switch_Fp16Ops_l272_5 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l253_5) begin
                        switch_Fp16Ops_l272_5 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l254_5) begin
                          switch_Fp16Ops_l272_5 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l255_5) begin
                            switch_Fp16Ops_l272_5 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l256_5) begin
                              switch_Fp16Ops_l272_5 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l272_5 = 4'b0000;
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

  assign when_Fp16Ops_l244_5 = _zz_when_Fp16Ops_l232_17[13];
  assign when_Fp16Ops_l245_5 = _zz_when_Fp16Ops_l232_17[12];
  assign when_Fp16Ops_l246_5 = _zz_when_Fp16Ops_l232_17[11];
  assign when_Fp16Ops_l247_5 = _zz_when_Fp16Ops_l232_17[10];
  assign when_Fp16Ops_l248_5 = _zz_when_Fp16Ops_l232_17[9];
  assign when_Fp16Ops_l249_5 = _zz_when_Fp16Ops_l232_17[8];
  assign when_Fp16Ops_l250_5 = _zz_when_Fp16Ops_l232_17[7];
  assign when_Fp16Ops_l251_5 = _zz_when_Fp16Ops_l232_17[6];
  assign when_Fp16Ops_l252_5 = _zz_when_Fp16Ops_l232_17[5];
  assign when_Fp16Ops_l253_5 = _zz_when_Fp16Ops_l232_17[4];
  assign when_Fp16Ops_l254_5 = _zz_when_Fp16Ops_l232_17[3];
  assign when_Fp16Ops_l255_5 = _zz_when_Fp16Ops_l232_17[2];
  assign when_Fp16Ops_l256_5 = _zz_when_Fp16Ops_l232_17[1];
  always @(*) begin
    case(switch_Fp16Ops_l272_5)
      4'b1101 : begin
        _zz_when_Fp16Ops_l298_10 = (_zz_when_Fp16Ops_l232_17 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l298_10 = _zz_when_Fp16Ops_l232_17;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l298_10 = (_zz_when_Fp16Ops_l232_17 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l298_10 = (_zz_when_Fp16Ops_l232_17 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l298_10 = (_zz_when_Fp16Ops_l232_17 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l298_10 = (_zz_when_Fp16Ops_l232_17 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l298_10 = (_zz_when_Fp16Ops_l232_17 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l298_10 = (_zz_when_Fp16Ops_l232_17 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l298_10 = (_zz_when_Fp16Ops_l232_17 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l298_10 = (_zz_when_Fp16Ops_l232_17 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l298_10 = (_zz_when_Fp16Ops_l232_17 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l298_10 = (_zz_when_Fp16Ops_l232_17 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l298_10 = (_zz_when_Fp16Ops_l232_17 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l298_10 = (_zz_when_Fp16Ops_l232_17 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l298_11 = (_zz__zz_when_Fp16Ops_l298_11 + _zz__zz_when_Fp16Ops_l298_11_2);
  assign when_Fp16Ops_l298_5 = _zz_when_Fp16Ops_l298_11[10];
  assign _zz_when_Fp16Ops_l304_5 = ($signed(_zz__zz_when_Fp16Ops_l304_5_1) + $signed(_zz__zz_when_Fp16Ops_l304_5_7));
  always @(*) begin
    if(when_Fp16Ops_l298_5) begin
      _zz_sub_result_2_1 = 10'h0;
    end else begin
      _zz_sub_result_2_1 = _zz_when_Fp16Ops_l298_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_5 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_5));
  assign when_Fp16Ops_l306_5 = ($signed(_zz_when_Fp16Ops_l304_5) <= $signed(8'h0));
  assign when_Fp16Ops_l172_5 = (when_Fp16Ops_l178_5 && when_Fp16Ops_l180_5);
  assign when_Fp16Ops_l182_5 = (when_Fp16Ops_l184_5 && when_Fp16Ops_l186_5);
  assign sub_result_2 = _zz_sub_result_2;
  assign _zz_when_Fp16Ops_l76_20 = (((a_lanes_2[14 : 10] == 5'h0) && (a_lanes_2[9 : 0] != 10'h0)) ? {a_lanes_2[15],15'h0} : a_lanes_2);
  assign _zz_when_Fp16Ops_l76_21 = (((b_lanes_2[14 : 10] == 5'h0) && (b_lanes_2[9 : 0] != 10'h0)) ? {b_lanes_2[15],15'h0} : b_lanes_2);
  assign _zz_mul_result_2_1 = (_zz_when_Fp16Ops_l76_20[15] ^ _zz_when_Fp16Ops_l76_21[15]);
  assign _zz_when_Fp16Ops_l78_40 = (_zz_when_Fp16Ops_l76_20[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_41 = (_zz_when_Fp16Ops_l76_21[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_42 = ((_zz_when_Fp16Ops_l76_20[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_20[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_43 = ((_zz_when_Fp16Ops_l76_21[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_21[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_10 = (((_zz_when_Fp16Ops_l76_20[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_20[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_21[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_21[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_10) begin
      _zz_mul_result_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_10) begin
        _zz_mul_result_2 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_10) begin
          _zz_mul_result_2 = {{_zz_mul_result_2_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_10) begin
            _zz_mul_result_2 = {_zz_mul_result_2_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_10) begin
              _zz_mul_result_2 = {{_zz_mul_result_2_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_10) begin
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

  assign _zz_when_Fp16Ops_l108_10 = ({1'b1,_zz_when_Fp16Ops_l76_20[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_21[9 : 0]});
  assign when_Fp16Ops_l108_10 = _zz_when_Fp16Ops_l108_10[21];
  always @(*) begin
    if(when_Fp16Ops_l108_10) begin
      _zz_when_Fp16Ops_l121_30 = _zz_when_Fp16Ops_l108_10[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l121_30 = _zz_when_Fp16Ops_l108_10[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l108_10) begin
      _zz_when_Fp16Ops_l121_31 = _zz_when_Fp16Ops_l108_10[10];
    end else begin
      _zz_when_Fp16Ops_l121_31 = _zz_when_Fp16Ops_l108_10[9];
    end
  end

  assign _zz_when_Fp16Ops_l121_32 = (_zz__zz_when_Fp16Ops_l121_32 + _zz__zz_when_Fp16Ops_l121_32_1);
  assign when_Fp16Ops_l121_10 = _zz_when_Fp16Ops_l121_32[10];
  assign _zz_when_Fp16Ops_l128_10 = ($signed(_zz__zz_when_Fp16Ops_l128_10_1) + $signed(_zz__zz_when_Fp16Ops_l128_10_13));
  always @(*) begin
    if(when_Fp16Ops_l121_10) begin
      _zz_mul_result_2_2 = 10'h0;
    end else begin
      _zz_mul_result_2_2 = _zz_when_Fp16Ops_l121_32[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_10 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_10));
  assign when_Fp16Ops_l130_10 = ($signed(_zz_when_Fp16Ops_l128_10) <= $signed(8'h0));
  assign when_Fp16Ops_l78_10 = ((_zz_when_Fp16Ops_l78_42 && _zz_when_Fp16Ops_l78_41) || (_zz_when_Fp16Ops_l78_40 && _zz_when_Fp16Ops_l78_43));
  assign when_Fp16Ops_l80_10 = (_zz_when_Fp16Ops_l78_42 || _zz_when_Fp16Ops_l78_43);
  assign when_Fp16Ops_l82_10 = (_zz_when_Fp16Ops_l78_40 || _zz_when_Fp16Ops_l78_41);
  assign mul_result_2 = _zz_mul_result_2;
  assign _zz_when_Fp16Ops_l184_6 = (((a_lanes_3[14 : 10] == 5'h0) && (a_lanes_3[9 : 0] != 10'h0)) ? {a_lanes_3[15],15'h0} : a_lanes_3);
  assign _zz_when_Fp16Ops_l186_9 = (((b_lanes_3[14 : 10] == 5'h0) && (b_lanes_3[9 : 0] != 10'h0)) ? {b_lanes_3[15],15'h0} : b_lanes_3);
  assign _zz_when_Fp16Ops_l173_12 = _zz_when_Fp16Ops_l184_6[15];
  assign _zz_when_Fp16Ops_l173_13 = _zz_when_Fp16Ops_l186_9[15];
  assign _zz_when_Fp16Ops_l213_24 = _zz_when_Fp16Ops_l184_6[14 : 10];
  assign _zz_when_Fp16Ops_l213_25 = _zz_when_Fp16Ops_l186_9[14 : 10];
  assign when_Fp16Ops_l184_6 = (_zz_when_Fp16Ops_l184_6[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_6 = (_zz_when_Fp16Ops_l186_9[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_6 = ((_zz_when_Fp16Ops_l184_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_6[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_6 = ((_zz_when_Fp16Ops_l186_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_9[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_6 = (((_zz_when_Fp16Ops_l184_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_6[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_9[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_6) begin
      _zz_add_result_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_6) begin
        if(when_Fp16Ops_l173_6) begin
          _zz_add_result_3 = 16'h7e00;
        end else begin
          _zz_add_result_3 = _zz_when_Fp16Ops_l184_6;
        end
      end else begin
        if(when_Fp16Ops_l178_6) begin
          _zz_add_result_3 = _zz_when_Fp16Ops_l184_6;
        end else begin
          if(when_Fp16Ops_l180_6) begin
            _zz_add_result_3 = _zz_when_Fp16Ops_l186_9;
          end else begin
            if(when_Fp16Ops_l182_6) begin
              _zz_add_result_3 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_6) begin
                _zz_add_result_3 = _zz_when_Fp16Ops_l186_9;
              end else begin
                if(when_Fp16Ops_l186_6) begin
                  _zz_add_result_3 = _zz_when_Fp16Ops_l184_6;
                end else begin
                  if(when_Fp16Ops_l232_6) begin
                    _zz_add_result_3 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_6) begin
                      _zz_add_result_3 = {{_zz_when_Fp16Ops_l224_27,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_6) begin
                        _zz_add_result_3 = {_zz_when_Fp16Ops_l224_27,15'h0};
                      end else begin
                        _zz_add_result_3 = {{_zz_when_Fp16Ops_l224_27,_zz__zz_add_result_3},_zz_add_result_3_1};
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

  assign when_Fp16Ops_l173_6 = (_zz_when_Fp16Ops_l173_12 != _zz_when_Fp16Ops_l173_13);
  assign _zz_when_Fp16Ops_l224_24 = {1'b1,_zz_when_Fp16Ops_l184_6[9 : 0]};
  assign _zz_when_Fp16Ops_l224_25 = {1'b1,_zz_when_Fp16Ops_l186_9[9 : 0]};
  assign _zz_when_Fp16Ops_l224_26 = ((_zz_when_Fp16Ops_l213_24 < _zz_when_Fp16Ops_l213_25) || ((_zz_when_Fp16Ops_l213_25 == _zz_when_Fp16Ops_l213_24) && (_zz_when_Fp16Ops_l224_24 < _zz_when_Fp16Ops_l224_25)));
  assign _zz_when_Fp16Ops_l224_27 = (_zz_when_Fp16Ops_l224_26 ? _zz_when_Fp16Ops_l173_13 : _zz_when_Fp16Ops_l173_12);
  assign _zz_when_Fp16Ops_l213_26 = (_zz_when_Fp16Ops_l224_26 ? _zz_when_Fp16Ops_l213_25 : _zz_when_Fp16Ops_l213_24);
  assign _zz_when_Fp16Ops_l213_27 = (_zz_when_Fp16Ops_l213_26 - (_zz_when_Fp16Ops_l224_26 ? _zz_when_Fp16Ops_l213_24 : _zz_when_Fp16Ops_l213_25));
  assign _zz_when_Fp16Ops_l232_18 = {(_zz_when_Fp16Ops_l224_26 ? _zz_when_Fp16Ops_l224_25 : _zz_when_Fp16Ops_l224_24),2'b00};
  assign when_Fp16Ops_l213_6 = (5'h0d <= _zz_when_Fp16Ops_l213_27);
  always @(*) begin
    if(when_Fp16Ops_l213_6) begin
      _zz_when_Fp16Ops_l232_19 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l232_19 = ({(_zz_when_Fp16Ops_l224_26 ? _zz_when_Fp16Ops_l224_24 : _zz_when_Fp16Ops_l224_25),2'b00} >>> _zz_when_Fp16Ops_l213_27);
    end
  end

  assign when_Fp16Ops_l224_6 = (_zz_when_Fp16Ops_l224_27 != (_zz_when_Fp16Ops_l224_26 ? _zz_when_Fp16Ops_l173_12 : _zz_when_Fp16Ops_l173_13));
  always @(*) begin
    if(when_Fp16Ops_l224_6) begin
      _zz_when_Fp16Ops_l232_20 = (_zz__zz_when_Fp16Ops_l232_20 - _zz__zz_when_Fp16Ops_l232_20_1);
    end else begin
      _zz_when_Fp16Ops_l232_20 = (_zz__zz_when_Fp16Ops_l232_20_2 + _zz__zz_when_Fp16Ops_l232_20_3);
    end
  end

  assign when_Fp16Ops_l232_6 = (_zz_when_Fp16Ops_l232_20 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l272_6 = 4'b0000;
    if(when_Fp16Ops_l244_6) begin
      switch_Fp16Ops_l272_6 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l245_6) begin
        switch_Fp16Ops_l272_6 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l246_6) begin
          switch_Fp16Ops_l272_6 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l247_6) begin
            switch_Fp16Ops_l272_6 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l248_6) begin
              switch_Fp16Ops_l272_6 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l249_6) begin
                switch_Fp16Ops_l272_6 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l250_6) begin
                  switch_Fp16Ops_l272_6 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l251_6) begin
                    switch_Fp16Ops_l272_6 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l252_6) begin
                      switch_Fp16Ops_l272_6 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l253_6) begin
                        switch_Fp16Ops_l272_6 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l254_6) begin
                          switch_Fp16Ops_l272_6 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l255_6) begin
                            switch_Fp16Ops_l272_6 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l256_6) begin
                              switch_Fp16Ops_l272_6 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l272_6 = 4'b0000;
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

  assign when_Fp16Ops_l244_6 = _zz_when_Fp16Ops_l232_20[13];
  assign when_Fp16Ops_l245_6 = _zz_when_Fp16Ops_l232_20[12];
  assign when_Fp16Ops_l246_6 = _zz_when_Fp16Ops_l232_20[11];
  assign when_Fp16Ops_l247_6 = _zz_when_Fp16Ops_l232_20[10];
  assign when_Fp16Ops_l248_6 = _zz_when_Fp16Ops_l232_20[9];
  assign when_Fp16Ops_l249_6 = _zz_when_Fp16Ops_l232_20[8];
  assign when_Fp16Ops_l250_6 = _zz_when_Fp16Ops_l232_20[7];
  assign when_Fp16Ops_l251_6 = _zz_when_Fp16Ops_l232_20[6];
  assign when_Fp16Ops_l252_6 = _zz_when_Fp16Ops_l232_20[5];
  assign when_Fp16Ops_l253_6 = _zz_when_Fp16Ops_l232_20[4];
  assign when_Fp16Ops_l254_6 = _zz_when_Fp16Ops_l232_20[3];
  assign when_Fp16Ops_l255_6 = _zz_when_Fp16Ops_l232_20[2];
  assign when_Fp16Ops_l256_6 = _zz_when_Fp16Ops_l232_20[1];
  always @(*) begin
    case(switch_Fp16Ops_l272_6)
      4'b1101 : begin
        _zz_when_Fp16Ops_l298_12 = (_zz_when_Fp16Ops_l232_20 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l298_12 = _zz_when_Fp16Ops_l232_20;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l298_12 = (_zz_when_Fp16Ops_l232_20 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l298_12 = (_zz_when_Fp16Ops_l232_20 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l298_12 = (_zz_when_Fp16Ops_l232_20 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l298_12 = (_zz_when_Fp16Ops_l232_20 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l298_12 = (_zz_when_Fp16Ops_l232_20 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l298_12 = (_zz_when_Fp16Ops_l232_20 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l298_12 = (_zz_when_Fp16Ops_l232_20 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l298_12 = (_zz_when_Fp16Ops_l232_20 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l298_12 = (_zz_when_Fp16Ops_l232_20 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l298_12 = (_zz_when_Fp16Ops_l232_20 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l298_12 = (_zz_when_Fp16Ops_l232_20 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l298_12 = (_zz_when_Fp16Ops_l232_20 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l298_13 = (_zz__zz_when_Fp16Ops_l298_13 + _zz__zz_when_Fp16Ops_l298_13_2);
  assign when_Fp16Ops_l298_6 = _zz_when_Fp16Ops_l298_13[10];
  assign _zz_when_Fp16Ops_l304_6 = ($signed(_zz__zz_when_Fp16Ops_l304_6_1) + $signed(_zz__zz_when_Fp16Ops_l304_6_7));
  always @(*) begin
    if(when_Fp16Ops_l298_6) begin
      _zz_add_result_3_1 = 10'h0;
    end else begin
      _zz_add_result_3_1 = _zz_when_Fp16Ops_l298_13[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_6 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_6));
  assign when_Fp16Ops_l306_6 = ($signed(_zz_when_Fp16Ops_l304_6) <= $signed(8'h0));
  assign when_Fp16Ops_l172_6 = (when_Fp16Ops_l178_6 && when_Fp16Ops_l180_6);
  assign when_Fp16Ops_l182_6 = (when_Fp16Ops_l184_6 && when_Fp16Ops_l186_6);
  assign add_result_3 = _zz_add_result_3;
  assign _zz_when_Fp16Ops_l186_10 = {(! b_lanes_3[15]),b_lanes_3[14 : 0]};
  assign _zz_when_Fp16Ops_l184_7 = (((a_lanes_3[14 : 10] == 5'h0) && (a_lanes_3[9 : 0] != 10'h0)) ? {a_lanes_3[15],15'h0} : a_lanes_3);
  assign _zz_when_Fp16Ops_l186_11 = (((_zz_when_Fp16Ops_l186_10[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l186_10[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l186_10[15],15'h0} : _zz_when_Fp16Ops_l186_10);
  assign _zz_when_Fp16Ops_l173_14 = _zz_when_Fp16Ops_l184_7[15];
  assign _zz_when_Fp16Ops_l173_15 = _zz_when_Fp16Ops_l186_11[15];
  assign _zz_when_Fp16Ops_l213_28 = _zz_when_Fp16Ops_l184_7[14 : 10];
  assign _zz_when_Fp16Ops_l213_29 = _zz_when_Fp16Ops_l186_11[14 : 10];
  assign when_Fp16Ops_l184_7 = (_zz_when_Fp16Ops_l184_7[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_7 = (_zz_when_Fp16Ops_l186_11[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_7 = ((_zz_when_Fp16Ops_l184_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_7 = ((_zz_when_Fp16Ops_l186_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_11[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_7 = (((_zz_when_Fp16Ops_l184_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_7[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_11[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_7) begin
      _zz_sub_result_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_7) begin
        if(when_Fp16Ops_l173_7) begin
          _zz_sub_result_3 = 16'h7e00;
        end else begin
          _zz_sub_result_3 = _zz_when_Fp16Ops_l184_7;
        end
      end else begin
        if(when_Fp16Ops_l178_7) begin
          _zz_sub_result_3 = _zz_when_Fp16Ops_l184_7;
        end else begin
          if(when_Fp16Ops_l180_7) begin
            _zz_sub_result_3 = _zz_when_Fp16Ops_l186_11;
          end else begin
            if(when_Fp16Ops_l182_7) begin
              _zz_sub_result_3 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_7) begin
                _zz_sub_result_3 = _zz_when_Fp16Ops_l186_11;
              end else begin
                if(when_Fp16Ops_l186_7) begin
                  _zz_sub_result_3 = _zz_when_Fp16Ops_l184_7;
                end else begin
                  if(when_Fp16Ops_l232_7) begin
                    _zz_sub_result_3 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_7) begin
                      _zz_sub_result_3 = {{_zz_when_Fp16Ops_l224_31,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_7) begin
                        _zz_sub_result_3 = {_zz_when_Fp16Ops_l224_31,15'h0};
                      end else begin
                        _zz_sub_result_3 = {{_zz_when_Fp16Ops_l224_31,_zz__zz_sub_result_3},_zz_sub_result_3_1};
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

  assign when_Fp16Ops_l173_7 = (_zz_when_Fp16Ops_l173_14 != _zz_when_Fp16Ops_l173_15);
  assign _zz_when_Fp16Ops_l224_28 = {1'b1,_zz_when_Fp16Ops_l184_7[9 : 0]};
  assign _zz_when_Fp16Ops_l224_29 = {1'b1,_zz_when_Fp16Ops_l186_11[9 : 0]};
  assign _zz_when_Fp16Ops_l224_30 = ((_zz_when_Fp16Ops_l213_28 < _zz_when_Fp16Ops_l213_29) || ((_zz_when_Fp16Ops_l213_29 == _zz_when_Fp16Ops_l213_28) && (_zz_when_Fp16Ops_l224_28 < _zz_when_Fp16Ops_l224_29)));
  assign _zz_when_Fp16Ops_l224_31 = (_zz_when_Fp16Ops_l224_30 ? _zz_when_Fp16Ops_l173_15 : _zz_when_Fp16Ops_l173_14);
  assign _zz_when_Fp16Ops_l213_30 = (_zz_when_Fp16Ops_l224_30 ? _zz_when_Fp16Ops_l213_29 : _zz_when_Fp16Ops_l213_28);
  assign _zz_when_Fp16Ops_l213_31 = (_zz_when_Fp16Ops_l213_30 - (_zz_when_Fp16Ops_l224_30 ? _zz_when_Fp16Ops_l213_28 : _zz_when_Fp16Ops_l213_29));
  assign _zz_when_Fp16Ops_l232_21 = {(_zz_when_Fp16Ops_l224_30 ? _zz_when_Fp16Ops_l224_29 : _zz_when_Fp16Ops_l224_28),2'b00};
  assign when_Fp16Ops_l213_7 = (5'h0d <= _zz_when_Fp16Ops_l213_31);
  always @(*) begin
    if(when_Fp16Ops_l213_7) begin
      _zz_when_Fp16Ops_l232_22 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l232_22 = ({(_zz_when_Fp16Ops_l224_30 ? _zz_when_Fp16Ops_l224_28 : _zz_when_Fp16Ops_l224_29),2'b00} >>> _zz_when_Fp16Ops_l213_31);
    end
  end

  assign when_Fp16Ops_l224_7 = (_zz_when_Fp16Ops_l224_31 != (_zz_when_Fp16Ops_l224_30 ? _zz_when_Fp16Ops_l173_14 : _zz_when_Fp16Ops_l173_15));
  always @(*) begin
    if(when_Fp16Ops_l224_7) begin
      _zz_when_Fp16Ops_l232_23 = (_zz__zz_when_Fp16Ops_l232_23 - _zz__zz_when_Fp16Ops_l232_23_1);
    end else begin
      _zz_when_Fp16Ops_l232_23 = (_zz__zz_when_Fp16Ops_l232_23_2 + _zz__zz_when_Fp16Ops_l232_23_3);
    end
  end

  assign when_Fp16Ops_l232_7 = (_zz_when_Fp16Ops_l232_23 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l272_7 = 4'b0000;
    if(when_Fp16Ops_l244_7) begin
      switch_Fp16Ops_l272_7 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l245_7) begin
        switch_Fp16Ops_l272_7 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l246_7) begin
          switch_Fp16Ops_l272_7 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l247_7) begin
            switch_Fp16Ops_l272_7 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l248_7) begin
              switch_Fp16Ops_l272_7 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l249_7) begin
                switch_Fp16Ops_l272_7 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l250_7) begin
                  switch_Fp16Ops_l272_7 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l251_7) begin
                    switch_Fp16Ops_l272_7 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l252_7) begin
                      switch_Fp16Ops_l272_7 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l253_7) begin
                        switch_Fp16Ops_l272_7 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l254_7) begin
                          switch_Fp16Ops_l272_7 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l255_7) begin
                            switch_Fp16Ops_l272_7 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l256_7) begin
                              switch_Fp16Ops_l272_7 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l272_7 = 4'b0000;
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

  assign when_Fp16Ops_l244_7 = _zz_when_Fp16Ops_l232_23[13];
  assign when_Fp16Ops_l245_7 = _zz_when_Fp16Ops_l232_23[12];
  assign when_Fp16Ops_l246_7 = _zz_when_Fp16Ops_l232_23[11];
  assign when_Fp16Ops_l247_7 = _zz_when_Fp16Ops_l232_23[10];
  assign when_Fp16Ops_l248_7 = _zz_when_Fp16Ops_l232_23[9];
  assign when_Fp16Ops_l249_7 = _zz_when_Fp16Ops_l232_23[8];
  assign when_Fp16Ops_l250_7 = _zz_when_Fp16Ops_l232_23[7];
  assign when_Fp16Ops_l251_7 = _zz_when_Fp16Ops_l232_23[6];
  assign when_Fp16Ops_l252_7 = _zz_when_Fp16Ops_l232_23[5];
  assign when_Fp16Ops_l253_7 = _zz_when_Fp16Ops_l232_23[4];
  assign when_Fp16Ops_l254_7 = _zz_when_Fp16Ops_l232_23[3];
  assign when_Fp16Ops_l255_7 = _zz_when_Fp16Ops_l232_23[2];
  assign when_Fp16Ops_l256_7 = _zz_when_Fp16Ops_l232_23[1];
  always @(*) begin
    case(switch_Fp16Ops_l272_7)
      4'b1101 : begin
        _zz_when_Fp16Ops_l298_14 = (_zz_when_Fp16Ops_l232_23 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l298_14 = _zz_when_Fp16Ops_l232_23;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l298_14 = (_zz_when_Fp16Ops_l232_23 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l298_14 = (_zz_when_Fp16Ops_l232_23 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l298_14 = (_zz_when_Fp16Ops_l232_23 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l298_14 = (_zz_when_Fp16Ops_l232_23 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l298_14 = (_zz_when_Fp16Ops_l232_23 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l298_14 = (_zz_when_Fp16Ops_l232_23 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l298_14 = (_zz_when_Fp16Ops_l232_23 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l298_14 = (_zz_when_Fp16Ops_l232_23 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l298_14 = (_zz_when_Fp16Ops_l232_23 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l298_14 = (_zz_when_Fp16Ops_l232_23 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l298_14 = (_zz_when_Fp16Ops_l232_23 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l298_14 = (_zz_when_Fp16Ops_l232_23 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l298_15 = (_zz__zz_when_Fp16Ops_l298_15 + _zz__zz_when_Fp16Ops_l298_15_2);
  assign when_Fp16Ops_l298_7 = _zz_when_Fp16Ops_l298_15[10];
  assign _zz_when_Fp16Ops_l304_7 = ($signed(_zz__zz_when_Fp16Ops_l304_7_1) + $signed(_zz__zz_when_Fp16Ops_l304_7_7));
  always @(*) begin
    if(when_Fp16Ops_l298_7) begin
      _zz_sub_result_3_1 = 10'h0;
    end else begin
      _zz_sub_result_3_1 = _zz_when_Fp16Ops_l298_15[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_7 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_7));
  assign when_Fp16Ops_l306_7 = ($signed(_zz_when_Fp16Ops_l304_7) <= $signed(8'h0));
  assign when_Fp16Ops_l172_7 = (when_Fp16Ops_l178_7 && when_Fp16Ops_l180_7);
  assign when_Fp16Ops_l182_7 = (when_Fp16Ops_l184_7 && when_Fp16Ops_l186_7);
  assign sub_result_3 = _zz_sub_result_3;
  assign _zz_when_Fp16Ops_l76_22 = (((a_lanes_3[14 : 10] == 5'h0) && (a_lanes_3[9 : 0] != 10'h0)) ? {a_lanes_3[15],15'h0} : a_lanes_3);
  assign _zz_when_Fp16Ops_l76_23 = (((b_lanes_3[14 : 10] == 5'h0) && (b_lanes_3[9 : 0] != 10'h0)) ? {b_lanes_3[15],15'h0} : b_lanes_3);
  assign _zz_mul_result_3_1 = (_zz_when_Fp16Ops_l76_22[15] ^ _zz_when_Fp16Ops_l76_23[15]);
  assign _zz_when_Fp16Ops_l78_44 = (_zz_when_Fp16Ops_l76_22[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_45 = (_zz_when_Fp16Ops_l76_23[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_46 = ((_zz_when_Fp16Ops_l76_22[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_22[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_47 = ((_zz_when_Fp16Ops_l76_23[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_23[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_11 = (((_zz_when_Fp16Ops_l76_22[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_22[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_23[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_23[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_11) begin
      _zz_mul_result_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_11) begin
        _zz_mul_result_3 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_11) begin
          _zz_mul_result_3 = {{_zz_mul_result_3_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_11) begin
            _zz_mul_result_3 = {_zz_mul_result_3_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_11) begin
              _zz_mul_result_3 = {{_zz_mul_result_3_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_11) begin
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

  assign _zz_when_Fp16Ops_l108_11 = ({1'b1,_zz_when_Fp16Ops_l76_22[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_23[9 : 0]});
  assign when_Fp16Ops_l108_11 = _zz_when_Fp16Ops_l108_11[21];
  always @(*) begin
    if(when_Fp16Ops_l108_11) begin
      _zz_when_Fp16Ops_l121_33 = _zz_when_Fp16Ops_l108_11[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l121_33 = _zz_when_Fp16Ops_l108_11[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l108_11) begin
      _zz_when_Fp16Ops_l121_34 = _zz_when_Fp16Ops_l108_11[10];
    end else begin
      _zz_when_Fp16Ops_l121_34 = _zz_when_Fp16Ops_l108_11[9];
    end
  end

  assign _zz_when_Fp16Ops_l121_35 = (_zz__zz_when_Fp16Ops_l121_35 + _zz__zz_when_Fp16Ops_l121_35_1);
  assign when_Fp16Ops_l121_11 = _zz_when_Fp16Ops_l121_35[10];
  assign _zz_when_Fp16Ops_l128_11 = ($signed(_zz__zz_when_Fp16Ops_l128_11_1) + $signed(_zz__zz_when_Fp16Ops_l128_11_13));
  always @(*) begin
    if(when_Fp16Ops_l121_11) begin
      _zz_mul_result_3_2 = 10'h0;
    end else begin
      _zz_mul_result_3_2 = _zz_when_Fp16Ops_l121_35[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_11 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_11));
  assign when_Fp16Ops_l130_11 = ($signed(_zz_when_Fp16Ops_l128_11) <= $signed(8'h0));
  assign when_Fp16Ops_l78_11 = ((_zz_when_Fp16Ops_l78_46 && _zz_when_Fp16Ops_l78_45) || (_zz_when_Fp16Ops_l78_44 && _zz_when_Fp16Ops_l78_47));
  assign when_Fp16Ops_l80_11 = (_zz_when_Fp16Ops_l78_46 || _zz_when_Fp16Ops_l78_47);
  assign when_Fp16Ops_l82_11 = (_zz_when_Fp16Ops_l78_44 || _zz_when_Fp16Ops_l78_45);
  assign mul_result_3 = _zz_mul_result_3;
  assign _zz_when_Fp16Ops_l184_8 = (((a_lanes_4[14 : 10] == 5'h0) && (a_lanes_4[9 : 0] != 10'h0)) ? {a_lanes_4[15],15'h0} : a_lanes_4);
  assign _zz_when_Fp16Ops_l186_12 = (((b_lanes_4[14 : 10] == 5'h0) && (b_lanes_4[9 : 0] != 10'h0)) ? {b_lanes_4[15],15'h0} : b_lanes_4);
  assign _zz_when_Fp16Ops_l173_16 = _zz_when_Fp16Ops_l184_8[15];
  assign _zz_when_Fp16Ops_l173_17 = _zz_when_Fp16Ops_l186_12[15];
  assign _zz_when_Fp16Ops_l213_32 = _zz_when_Fp16Ops_l184_8[14 : 10];
  assign _zz_when_Fp16Ops_l213_33 = _zz_when_Fp16Ops_l186_12[14 : 10];
  assign when_Fp16Ops_l184_8 = (_zz_when_Fp16Ops_l184_8[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_8 = (_zz_when_Fp16Ops_l186_12[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_8 = ((_zz_when_Fp16Ops_l184_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_8[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_8 = ((_zz_when_Fp16Ops_l186_12[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_12[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_8 = (((_zz_when_Fp16Ops_l184_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_8[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_12[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_12[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_8) begin
      _zz_add_result_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_8) begin
        if(when_Fp16Ops_l173_8) begin
          _zz_add_result_4 = 16'h7e00;
        end else begin
          _zz_add_result_4 = _zz_when_Fp16Ops_l184_8;
        end
      end else begin
        if(when_Fp16Ops_l178_8) begin
          _zz_add_result_4 = _zz_when_Fp16Ops_l184_8;
        end else begin
          if(when_Fp16Ops_l180_8) begin
            _zz_add_result_4 = _zz_when_Fp16Ops_l186_12;
          end else begin
            if(when_Fp16Ops_l182_8) begin
              _zz_add_result_4 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_8) begin
                _zz_add_result_4 = _zz_when_Fp16Ops_l186_12;
              end else begin
                if(when_Fp16Ops_l186_8) begin
                  _zz_add_result_4 = _zz_when_Fp16Ops_l184_8;
                end else begin
                  if(when_Fp16Ops_l232_8) begin
                    _zz_add_result_4 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_8) begin
                      _zz_add_result_4 = {{_zz_when_Fp16Ops_l224_35,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_8) begin
                        _zz_add_result_4 = {_zz_when_Fp16Ops_l224_35,15'h0};
                      end else begin
                        _zz_add_result_4 = {{_zz_when_Fp16Ops_l224_35,_zz__zz_add_result_4},_zz_add_result_4_1};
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

  assign when_Fp16Ops_l173_8 = (_zz_when_Fp16Ops_l173_16 != _zz_when_Fp16Ops_l173_17);
  assign _zz_when_Fp16Ops_l224_32 = {1'b1,_zz_when_Fp16Ops_l184_8[9 : 0]};
  assign _zz_when_Fp16Ops_l224_33 = {1'b1,_zz_when_Fp16Ops_l186_12[9 : 0]};
  assign _zz_when_Fp16Ops_l224_34 = ((_zz_when_Fp16Ops_l213_32 < _zz_when_Fp16Ops_l213_33) || ((_zz_when_Fp16Ops_l213_33 == _zz_when_Fp16Ops_l213_32) && (_zz_when_Fp16Ops_l224_32 < _zz_when_Fp16Ops_l224_33)));
  assign _zz_when_Fp16Ops_l224_35 = (_zz_when_Fp16Ops_l224_34 ? _zz_when_Fp16Ops_l173_17 : _zz_when_Fp16Ops_l173_16);
  assign _zz_when_Fp16Ops_l213_34 = (_zz_when_Fp16Ops_l224_34 ? _zz_when_Fp16Ops_l213_33 : _zz_when_Fp16Ops_l213_32);
  assign _zz_when_Fp16Ops_l213_35 = (_zz_when_Fp16Ops_l213_34 - (_zz_when_Fp16Ops_l224_34 ? _zz_when_Fp16Ops_l213_32 : _zz_when_Fp16Ops_l213_33));
  assign _zz_when_Fp16Ops_l232_24 = {(_zz_when_Fp16Ops_l224_34 ? _zz_when_Fp16Ops_l224_33 : _zz_when_Fp16Ops_l224_32),2'b00};
  assign when_Fp16Ops_l213_8 = (5'h0d <= _zz_when_Fp16Ops_l213_35);
  always @(*) begin
    if(when_Fp16Ops_l213_8) begin
      _zz_when_Fp16Ops_l232_25 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l232_25 = ({(_zz_when_Fp16Ops_l224_34 ? _zz_when_Fp16Ops_l224_32 : _zz_when_Fp16Ops_l224_33),2'b00} >>> _zz_when_Fp16Ops_l213_35);
    end
  end

  assign when_Fp16Ops_l224_8 = (_zz_when_Fp16Ops_l224_35 != (_zz_when_Fp16Ops_l224_34 ? _zz_when_Fp16Ops_l173_16 : _zz_when_Fp16Ops_l173_17));
  always @(*) begin
    if(when_Fp16Ops_l224_8) begin
      _zz_when_Fp16Ops_l232_26 = (_zz__zz_when_Fp16Ops_l232_26 - _zz__zz_when_Fp16Ops_l232_26_1);
    end else begin
      _zz_when_Fp16Ops_l232_26 = (_zz__zz_when_Fp16Ops_l232_26_2 + _zz__zz_when_Fp16Ops_l232_26_3);
    end
  end

  assign when_Fp16Ops_l232_8 = (_zz_when_Fp16Ops_l232_26 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l272_8 = 4'b0000;
    if(when_Fp16Ops_l244_8) begin
      switch_Fp16Ops_l272_8 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l245_8) begin
        switch_Fp16Ops_l272_8 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l246_8) begin
          switch_Fp16Ops_l272_8 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l247_8) begin
            switch_Fp16Ops_l272_8 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l248_8) begin
              switch_Fp16Ops_l272_8 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l249_8) begin
                switch_Fp16Ops_l272_8 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l250_8) begin
                  switch_Fp16Ops_l272_8 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l251_8) begin
                    switch_Fp16Ops_l272_8 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l252_8) begin
                      switch_Fp16Ops_l272_8 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l253_8) begin
                        switch_Fp16Ops_l272_8 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l254_8) begin
                          switch_Fp16Ops_l272_8 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l255_8) begin
                            switch_Fp16Ops_l272_8 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l256_8) begin
                              switch_Fp16Ops_l272_8 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l272_8 = 4'b0000;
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

  assign when_Fp16Ops_l244_8 = _zz_when_Fp16Ops_l232_26[13];
  assign when_Fp16Ops_l245_8 = _zz_when_Fp16Ops_l232_26[12];
  assign when_Fp16Ops_l246_8 = _zz_when_Fp16Ops_l232_26[11];
  assign when_Fp16Ops_l247_8 = _zz_when_Fp16Ops_l232_26[10];
  assign when_Fp16Ops_l248_8 = _zz_when_Fp16Ops_l232_26[9];
  assign when_Fp16Ops_l249_8 = _zz_when_Fp16Ops_l232_26[8];
  assign when_Fp16Ops_l250_8 = _zz_when_Fp16Ops_l232_26[7];
  assign when_Fp16Ops_l251_8 = _zz_when_Fp16Ops_l232_26[6];
  assign when_Fp16Ops_l252_8 = _zz_when_Fp16Ops_l232_26[5];
  assign when_Fp16Ops_l253_8 = _zz_when_Fp16Ops_l232_26[4];
  assign when_Fp16Ops_l254_8 = _zz_when_Fp16Ops_l232_26[3];
  assign when_Fp16Ops_l255_8 = _zz_when_Fp16Ops_l232_26[2];
  assign when_Fp16Ops_l256_8 = _zz_when_Fp16Ops_l232_26[1];
  always @(*) begin
    case(switch_Fp16Ops_l272_8)
      4'b1101 : begin
        _zz_when_Fp16Ops_l298_16 = (_zz_when_Fp16Ops_l232_26 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l298_16 = _zz_when_Fp16Ops_l232_26;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l298_16 = (_zz_when_Fp16Ops_l232_26 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l298_16 = (_zz_when_Fp16Ops_l232_26 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l298_16 = (_zz_when_Fp16Ops_l232_26 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l298_16 = (_zz_when_Fp16Ops_l232_26 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l298_16 = (_zz_when_Fp16Ops_l232_26 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l298_16 = (_zz_when_Fp16Ops_l232_26 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l298_16 = (_zz_when_Fp16Ops_l232_26 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l298_16 = (_zz_when_Fp16Ops_l232_26 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l298_16 = (_zz_when_Fp16Ops_l232_26 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l298_16 = (_zz_when_Fp16Ops_l232_26 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l298_16 = (_zz_when_Fp16Ops_l232_26 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l298_16 = (_zz_when_Fp16Ops_l232_26 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l298_17 = (_zz__zz_when_Fp16Ops_l298_17 + _zz__zz_when_Fp16Ops_l298_17_2);
  assign when_Fp16Ops_l298_8 = _zz_when_Fp16Ops_l298_17[10];
  assign _zz_when_Fp16Ops_l304_8 = ($signed(_zz__zz_when_Fp16Ops_l304_8_1) + $signed(_zz__zz_when_Fp16Ops_l304_8_7));
  always @(*) begin
    if(when_Fp16Ops_l298_8) begin
      _zz_add_result_4_1 = 10'h0;
    end else begin
      _zz_add_result_4_1 = _zz_when_Fp16Ops_l298_17[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_8 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_8));
  assign when_Fp16Ops_l306_8 = ($signed(_zz_when_Fp16Ops_l304_8) <= $signed(8'h0));
  assign when_Fp16Ops_l172_8 = (when_Fp16Ops_l178_8 && when_Fp16Ops_l180_8);
  assign when_Fp16Ops_l182_8 = (when_Fp16Ops_l184_8 && when_Fp16Ops_l186_8);
  assign add_result_4 = _zz_add_result_4;
  assign _zz_when_Fp16Ops_l186_13 = {(! b_lanes_4[15]),b_lanes_4[14 : 0]};
  assign _zz_when_Fp16Ops_l184_9 = (((a_lanes_4[14 : 10] == 5'h0) && (a_lanes_4[9 : 0] != 10'h0)) ? {a_lanes_4[15],15'h0} : a_lanes_4);
  assign _zz_when_Fp16Ops_l186_14 = (((_zz_when_Fp16Ops_l186_13[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l186_13[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l186_13[15],15'h0} : _zz_when_Fp16Ops_l186_13);
  assign _zz_when_Fp16Ops_l173_18 = _zz_when_Fp16Ops_l184_9[15];
  assign _zz_when_Fp16Ops_l173_19 = _zz_when_Fp16Ops_l186_14[15];
  assign _zz_when_Fp16Ops_l213_36 = _zz_when_Fp16Ops_l184_9[14 : 10];
  assign _zz_when_Fp16Ops_l213_37 = _zz_when_Fp16Ops_l186_14[14 : 10];
  assign when_Fp16Ops_l184_9 = (_zz_when_Fp16Ops_l184_9[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_9 = (_zz_when_Fp16Ops_l186_14[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_9 = ((_zz_when_Fp16Ops_l184_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_9[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_9 = ((_zz_when_Fp16Ops_l186_14[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_14[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_9 = (((_zz_when_Fp16Ops_l184_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_9[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_14[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_14[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_9) begin
      _zz_sub_result_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_9) begin
        if(when_Fp16Ops_l173_9) begin
          _zz_sub_result_4 = 16'h7e00;
        end else begin
          _zz_sub_result_4 = _zz_when_Fp16Ops_l184_9;
        end
      end else begin
        if(when_Fp16Ops_l178_9) begin
          _zz_sub_result_4 = _zz_when_Fp16Ops_l184_9;
        end else begin
          if(when_Fp16Ops_l180_9) begin
            _zz_sub_result_4 = _zz_when_Fp16Ops_l186_14;
          end else begin
            if(when_Fp16Ops_l182_9) begin
              _zz_sub_result_4 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_9) begin
                _zz_sub_result_4 = _zz_when_Fp16Ops_l186_14;
              end else begin
                if(when_Fp16Ops_l186_9) begin
                  _zz_sub_result_4 = _zz_when_Fp16Ops_l184_9;
                end else begin
                  if(when_Fp16Ops_l232_9) begin
                    _zz_sub_result_4 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_9) begin
                      _zz_sub_result_4 = {{_zz_when_Fp16Ops_l224_39,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_9) begin
                        _zz_sub_result_4 = {_zz_when_Fp16Ops_l224_39,15'h0};
                      end else begin
                        _zz_sub_result_4 = {{_zz_when_Fp16Ops_l224_39,_zz__zz_sub_result_4},_zz_sub_result_4_1};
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

  assign when_Fp16Ops_l173_9 = (_zz_when_Fp16Ops_l173_18 != _zz_when_Fp16Ops_l173_19);
  assign _zz_when_Fp16Ops_l224_36 = {1'b1,_zz_when_Fp16Ops_l184_9[9 : 0]};
  assign _zz_when_Fp16Ops_l224_37 = {1'b1,_zz_when_Fp16Ops_l186_14[9 : 0]};
  assign _zz_when_Fp16Ops_l224_38 = ((_zz_when_Fp16Ops_l213_36 < _zz_when_Fp16Ops_l213_37) || ((_zz_when_Fp16Ops_l213_37 == _zz_when_Fp16Ops_l213_36) && (_zz_when_Fp16Ops_l224_36 < _zz_when_Fp16Ops_l224_37)));
  assign _zz_when_Fp16Ops_l224_39 = (_zz_when_Fp16Ops_l224_38 ? _zz_when_Fp16Ops_l173_19 : _zz_when_Fp16Ops_l173_18);
  assign _zz_when_Fp16Ops_l213_38 = (_zz_when_Fp16Ops_l224_38 ? _zz_when_Fp16Ops_l213_37 : _zz_when_Fp16Ops_l213_36);
  assign _zz_when_Fp16Ops_l213_39 = (_zz_when_Fp16Ops_l213_38 - (_zz_when_Fp16Ops_l224_38 ? _zz_when_Fp16Ops_l213_36 : _zz_when_Fp16Ops_l213_37));
  assign _zz_when_Fp16Ops_l232_27 = {(_zz_when_Fp16Ops_l224_38 ? _zz_when_Fp16Ops_l224_37 : _zz_when_Fp16Ops_l224_36),2'b00};
  assign when_Fp16Ops_l213_9 = (5'h0d <= _zz_when_Fp16Ops_l213_39);
  always @(*) begin
    if(when_Fp16Ops_l213_9) begin
      _zz_when_Fp16Ops_l232_28 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l232_28 = ({(_zz_when_Fp16Ops_l224_38 ? _zz_when_Fp16Ops_l224_36 : _zz_when_Fp16Ops_l224_37),2'b00} >>> _zz_when_Fp16Ops_l213_39);
    end
  end

  assign when_Fp16Ops_l224_9 = (_zz_when_Fp16Ops_l224_39 != (_zz_when_Fp16Ops_l224_38 ? _zz_when_Fp16Ops_l173_18 : _zz_when_Fp16Ops_l173_19));
  always @(*) begin
    if(when_Fp16Ops_l224_9) begin
      _zz_when_Fp16Ops_l232_29 = (_zz__zz_when_Fp16Ops_l232_29 - _zz__zz_when_Fp16Ops_l232_29_1);
    end else begin
      _zz_when_Fp16Ops_l232_29 = (_zz__zz_when_Fp16Ops_l232_29_2 + _zz__zz_when_Fp16Ops_l232_29_3);
    end
  end

  assign when_Fp16Ops_l232_9 = (_zz_when_Fp16Ops_l232_29 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l272_9 = 4'b0000;
    if(when_Fp16Ops_l244_9) begin
      switch_Fp16Ops_l272_9 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l245_9) begin
        switch_Fp16Ops_l272_9 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l246_9) begin
          switch_Fp16Ops_l272_9 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l247_9) begin
            switch_Fp16Ops_l272_9 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l248_9) begin
              switch_Fp16Ops_l272_9 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l249_9) begin
                switch_Fp16Ops_l272_9 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l250_9) begin
                  switch_Fp16Ops_l272_9 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l251_9) begin
                    switch_Fp16Ops_l272_9 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l252_9) begin
                      switch_Fp16Ops_l272_9 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l253_9) begin
                        switch_Fp16Ops_l272_9 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l254_9) begin
                          switch_Fp16Ops_l272_9 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l255_9) begin
                            switch_Fp16Ops_l272_9 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l256_9) begin
                              switch_Fp16Ops_l272_9 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l272_9 = 4'b0000;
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

  assign when_Fp16Ops_l244_9 = _zz_when_Fp16Ops_l232_29[13];
  assign when_Fp16Ops_l245_9 = _zz_when_Fp16Ops_l232_29[12];
  assign when_Fp16Ops_l246_9 = _zz_when_Fp16Ops_l232_29[11];
  assign when_Fp16Ops_l247_9 = _zz_when_Fp16Ops_l232_29[10];
  assign when_Fp16Ops_l248_9 = _zz_when_Fp16Ops_l232_29[9];
  assign when_Fp16Ops_l249_9 = _zz_when_Fp16Ops_l232_29[8];
  assign when_Fp16Ops_l250_9 = _zz_when_Fp16Ops_l232_29[7];
  assign when_Fp16Ops_l251_9 = _zz_when_Fp16Ops_l232_29[6];
  assign when_Fp16Ops_l252_9 = _zz_when_Fp16Ops_l232_29[5];
  assign when_Fp16Ops_l253_9 = _zz_when_Fp16Ops_l232_29[4];
  assign when_Fp16Ops_l254_9 = _zz_when_Fp16Ops_l232_29[3];
  assign when_Fp16Ops_l255_9 = _zz_when_Fp16Ops_l232_29[2];
  assign when_Fp16Ops_l256_9 = _zz_when_Fp16Ops_l232_29[1];
  always @(*) begin
    case(switch_Fp16Ops_l272_9)
      4'b1101 : begin
        _zz_when_Fp16Ops_l298_18 = (_zz_when_Fp16Ops_l232_29 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l298_18 = _zz_when_Fp16Ops_l232_29;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l298_18 = (_zz_when_Fp16Ops_l232_29 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l298_18 = (_zz_when_Fp16Ops_l232_29 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l298_18 = (_zz_when_Fp16Ops_l232_29 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l298_18 = (_zz_when_Fp16Ops_l232_29 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l298_18 = (_zz_when_Fp16Ops_l232_29 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l298_18 = (_zz_when_Fp16Ops_l232_29 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l298_18 = (_zz_when_Fp16Ops_l232_29 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l298_18 = (_zz_when_Fp16Ops_l232_29 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l298_18 = (_zz_when_Fp16Ops_l232_29 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l298_18 = (_zz_when_Fp16Ops_l232_29 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l298_18 = (_zz_when_Fp16Ops_l232_29 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l298_18 = (_zz_when_Fp16Ops_l232_29 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l298_19 = (_zz__zz_when_Fp16Ops_l298_19 + _zz__zz_when_Fp16Ops_l298_19_2);
  assign when_Fp16Ops_l298_9 = _zz_when_Fp16Ops_l298_19[10];
  assign _zz_when_Fp16Ops_l304_9 = ($signed(_zz__zz_when_Fp16Ops_l304_9) + $signed(_zz__zz_when_Fp16Ops_l304_9_6));
  always @(*) begin
    if(when_Fp16Ops_l298_9) begin
      _zz_sub_result_4_1 = 10'h0;
    end else begin
      _zz_sub_result_4_1 = _zz_when_Fp16Ops_l298_19[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_9 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_9));
  assign when_Fp16Ops_l306_9 = ($signed(_zz_when_Fp16Ops_l304_9) <= $signed(8'h0));
  assign when_Fp16Ops_l172_9 = (when_Fp16Ops_l178_9 && when_Fp16Ops_l180_9);
  assign when_Fp16Ops_l182_9 = (when_Fp16Ops_l184_9 && when_Fp16Ops_l186_9);
  assign sub_result_4 = _zz_sub_result_4;
  assign _zz_when_Fp16Ops_l76_24 = (((a_lanes_4[14 : 10] == 5'h0) && (a_lanes_4[9 : 0] != 10'h0)) ? {a_lanes_4[15],15'h0} : a_lanes_4);
  assign _zz_when_Fp16Ops_l76_25 = (((b_lanes_4[14 : 10] == 5'h0) && (b_lanes_4[9 : 0] != 10'h0)) ? {b_lanes_4[15],15'h0} : b_lanes_4);
  assign _zz_mul_result_4_1 = (_zz_when_Fp16Ops_l76_24[15] ^ _zz_when_Fp16Ops_l76_25[15]);
  assign _zz_when_Fp16Ops_l78_48 = (_zz_when_Fp16Ops_l76_24[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_49 = (_zz_when_Fp16Ops_l76_25[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_50 = ((_zz_when_Fp16Ops_l76_24[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_24[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_51 = ((_zz_when_Fp16Ops_l76_25[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_25[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_12 = (((_zz_when_Fp16Ops_l76_24[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_24[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_25[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_25[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_12) begin
      _zz_mul_result_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_12) begin
        _zz_mul_result_4 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_12) begin
          _zz_mul_result_4 = {{_zz_mul_result_4_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_12) begin
            _zz_mul_result_4 = {_zz_mul_result_4_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_12) begin
              _zz_mul_result_4 = {{_zz_mul_result_4_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_12) begin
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

  assign _zz_when_Fp16Ops_l108_12 = ({1'b1,_zz_when_Fp16Ops_l76_24[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_25[9 : 0]});
  assign when_Fp16Ops_l108_12 = _zz_when_Fp16Ops_l108_12[21];
  always @(*) begin
    if(when_Fp16Ops_l108_12) begin
      _zz_when_Fp16Ops_l121_36 = _zz_when_Fp16Ops_l108_12[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l121_36 = _zz_when_Fp16Ops_l108_12[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l108_12) begin
      _zz_when_Fp16Ops_l121_37 = _zz_when_Fp16Ops_l108_12[10];
    end else begin
      _zz_when_Fp16Ops_l121_37 = _zz_when_Fp16Ops_l108_12[9];
    end
  end

  assign _zz_when_Fp16Ops_l121_38 = (_zz__zz_when_Fp16Ops_l121_38 + _zz__zz_when_Fp16Ops_l121_38_1);
  assign when_Fp16Ops_l121_12 = _zz_when_Fp16Ops_l121_38[10];
  assign _zz_when_Fp16Ops_l128_12 = ($signed(_zz__zz_when_Fp16Ops_l128_12_1) + $signed(_zz__zz_when_Fp16Ops_l128_12_13));
  always @(*) begin
    if(when_Fp16Ops_l121_12) begin
      _zz_mul_result_4_2 = 10'h0;
    end else begin
      _zz_mul_result_4_2 = _zz_when_Fp16Ops_l121_38[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_12 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_12));
  assign when_Fp16Ops_l130_12 = ($signed(_zz_when_Fp16Ops_l128_12) <= $signed(8'h0));
  assign when_Fp16Ops_l78_12 = ((_zz_when_Fp16Ops_l78_50 && _zz_when_Fp16Ops_l78_49) || (_zz_when_Fp16Ops_l78_48 && _zz_when_Fp16Ops_l78_51));
  assign when_Fp16Ops_l80_12 = (_zz_when_Fp16Ops_l78_50 || _zz_when_Fp16Ops_l78_51);
  assign when_Fp16Ops_l82_12 = (_zz_when_Fp16Ops_l78_48 || _zz_when_Fp16Ops_l78_49);
  assign mul_result_4 = _zz_mul_result_4;
  assign _zz_when_Fp16Ops_l184_10 = (((a_lanes_5[14 : 10] == 5'h0) && (a_lanes_5[9 : 0] != 10'h0)) ? {a_lanes_5[15],15'h0} : a_lanes_5);
  assign _zz_when_Fp16Ops_l186_15 = (((b_lanes_5[14 : 10] == 5'h0) && (b_lanes_5[9 : 0] != 10'h0)) ? {b_lanes_5[15],15'h0} : b_lanes_5);
  assign _zz_when_Fp16Ops_l173_20 = _zz_when_Fp16Ops_l184_10[15];
  assign _zz_when_Fp16Ops_l173_21 = _zz_when_Fp16Ops_l186_15[15];
  assign _zz_when_Fp16Ops_l213_40 = _zz_when_Fp16Ops_l184_10[14 : 10];
  assign _zz_when_Fp16Ops_l213_41 = _zz_when_Fp16Ops_l186_15[14 : 10];
  assign when_Fp16Ops_l184_10 = (_zz_when_Fp16Ops_l184_10[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_10 = (_zz_when_Fp16Ops_l186_15[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_10 = ((_zz_when_Fp16Ops_l184_10[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_10[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_10 = ((_zz_when_Fp16Ops_l186_15[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_15[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_10 = (((_zz_when_Fp16Ops_l184_10[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_10[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_15[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_15[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_10) begin
      _zz_add_result_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_10) begin
        if(when_Fp16Ops_l173_10) begin
          _zz_add_result_5 = 16'h7e00;
        end else begin
          _zz_add_result_5 = _zz_when_Fp16Ops_l184_10;
        end
      end else begin
        if(when_Fp16Ops_l178_10) begin
          _zz_add_result_5 = _zz_when_Fp16Ops_l184_10;
        end else begin
          if(when_Fp16Ops_l180_10) begin
            _zz_add_result_5 = _zz_when_Fp16Ops_l186_15;
          end else begin
            if(when_Fp16Ops_l182_10) begin
              _zz_add_result_5 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_10) begin
                _zz_add_result_5 = _zz_when_Fp16Ops_l186_15;
              end else begin
                if(when_Fp16Ops_l186_10) begin
                  _zz_add_result_5 = _zz_when_Fp16Ops_l184_10;
                end else begin
                  if(when_Fp16Ops_l232_10) begin
                    _zz_add_result_5 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_10) begin
                      _zz_add_result_5 = {{_zz_when_Fp16Ops_l224_43,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_10) begin
                        _zz_add_result_5 = {_zz_when_Fp16Ops_l224_43,15'h0};
                      end else begin
                        _zz_add_result_5 = {{_zz_when_Fp16Ops_l224_43,_zz__zz_add_result_5},_zz_add_result_5_1};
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

  assign when_Fp16Ops_l173_10 = (_zz_when_Fp16Ops_l173_20 != _zz_when_Fp16Ops_l173_21);
  assign _zz_when_Fp16Ops_l224_40 = {1'b1,_zz_when_Fp16Ops_l184_10[9 : 0]};
  assign _zz_when_Fp16Ops_l224_41 = {1'b1,_zz_when_Fp16Ops_l186_15[9 : 0]};
  assign _zz_when_Fp16Ops_l224_42 = ((_zz_when_Fp16Ops_l213_40 < _zz_when_Fp16Ops_l213_41) || ((_zz_when_Fp16Ops_l213_41 == _zz_when_Fp16Ops_l213_40) && (_zz_when_Fp16Ops_l224_40 < _zz_when_Fp16Ops_l224_41)));
  assign _zz_when_Fp16Ops_l224_43 = (_zz_when_Fp16Ops_l224_42 ? _zz_when_Fp16Ops_l173_21 : _zz_when_Fp16Ops_l173_20);
  assign _zz_when_Fp16Ops_l213_42 = (_zz_when_Fp16Ops_l224_42 ? _zz_when_Fp16Ops_l213_41 : _zz_when_Fp16Ops_l213_40);
  assign _zz_when_Fp16Ops_l213_43 = (_zz_when_Fp16Ops_l213_42 - (_zz_when_Fp16Ops_l224_42 ? _zz_when_Fp16Ops_l213_40 : _zz_when_Fp16Ops_l213_41));
  assign _zz_when_Fp16Ops_l232_30 = {(_zz_when_Fp16Ops_l224_42 ? _zz_when_Fp16Ops_l224_41 : _zz_when_Fp16Ops_l224_40),2'b00};
  assign when_Fp16Ops_l213_10 = (5'h0d <= _zz_when_Fp16Ops_l213_43);
  always @(*) begin
    if(when_Fp16Ops_l213_10) begin
      _zz_when_Fp16Ops_l232_31 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l232_31 = ({(_zz_when_Fp16Ops_l224_42 ? _zz_when_Fp16Ops_l224_40 : _zz_when_Fp16Ops_l224_41),2'b00} >>> _zz_when_Fp16Ops_l213_43);
    end
  end

  assign when_Fp16Ops_l224_10 = (_zz_when_Fp16Ops_l224_43 != (_zz_when_Fp16Ops_l224_42 ? _zz_when_Fp16Ops_l173_20 : _zz_when_Fp16Ops_l173_21));
  always @(*) begin
    if(when_Fp16Ops_l224_10) begin
      _zz_when_Fp16Ops_l232_32 = (_zz__zz_when_Fp16Ops_l232_32 - _zz__zz_when_Fp16Ops_l232_32_1);
    end else begin
      _zz_when_Fp16Ops_l232_32 = (_zz__zz_when_Fp16Ops_l232_32_2 + _zz__zz_when_Fp16Ops_l232_32_3);
    end
  end

  assign when_Fp16Ops_l232_10 = (_zz_when_Fp16Ops_l232_32 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l272_10 = 4'b0000;
    if(when_Fp16Ops_l244_10) begin
      switch_Fp16Ops_l272_10 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l245_10) begin
        switch_Fp16Ops_l272_10 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l246_10) begin
          switch_Fp16Ops_l272_10 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l247_10) begin
            switch_Fp16Ops_l272_10 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l248_10) begin
              switch_Fp16Ops_l272_10 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l249_10) begin
                switch_Fp16Ops_l272_10 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l250_10) begin
                  switch_Fp16Ops_l272_10 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l251_10) begin
                    switch_Fp16Ops_l272_10 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l252_10) begin
                      switch_Fp16Ops_l272_10 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l253_10) begin
                        switch_Fp16Ops_l272_10 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l254_10) begin
                          switch_Fp16Ops_l272_10 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l255_10) begin
                            switch_Fp16Ops_l272_10 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l256_10) begin
                              switch_Fp16Ops_l272_10 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l272_10 = 4'b0000;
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

  assign when_Fp16Ops_l244_10 = _zz_when_Fp16Ops_l232_32[13];
  assign when_Fp16Ops_l245_10 = _zz_when_Fp16Ops_l232_32[12];
  assign when_Fp16Ops_l246_10 = _zz_when_Fp16Ops_l232_32[11];
  assign when_Fp16Ops_l247_10 = _zz_when_Fp16Ops_l232_32[10];
  assign when_Fp16Ops_l248_10 = _zz_when_Fp16Ops_l232_32[9];
  assign when_Fp16Ops_l249_10 = _zz_when_Fp16Ops_l232_32[8];
  assign when_Fp16Ops_l250_10 = _zz_when_Fp16Ops_l232_32[7];
  assign when_Fp16Ops_l251_10 = _zz_when_Fp16Ops_l232_32[6];
  assign when_Fp16Ops_l252_10 = _zz_when_Fp16Ops_l232_32[5];
  assign when_Fp16Ops_l253_10 = _zz_when_Fp16Ops_l232_32[4];
  assign when_Fp16Ops_l254_10 = _zz_when_Fp16Ops_l232_32[3];
  assign when_Fp16Ops_l255_10 = _zz_when_Fp16Ops_l232_32[2];
  assign when_Fp16Ops_l256_10 = _zz_when_Fp16Ops_l232_32[1];
  always @(*) begin
    case(switch_Fp16Ops_l272_10)
      4'b1101 : begin
        _zz_when_Fp16Ops_l298_20 = (_zz_when_Fp16Ops_l232_32 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l298_20 = _zz_when_Fp16Ops_l232_32;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l298_20 = (_zz_when_Fp16Ops_l232_32 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l298_20 = (_zz_when_Fp16Ops_l232_32 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l298_20 = (_zz_when_Fp16Ops_l232_32 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l298_20 = (_zz_when_Fp16Ops_l232_32 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l298_20 = (_zz_when_Fp16Ops_l232_32 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l298_20 = (_zz_when_Fp16Ops_l232_32 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l298_20 = (_zz_when_Fp16Ops_l232_32 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l298_20 = (_zz_when_Fp16Ops_l232_32 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l298_20 = (_zz_when_Fp16Ops_l232_32 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l298_20 = (_zz_when_Fp16Ops_l232_32 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l298_20 = (_zz_when_Fp16Ops_l232_32 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l298_20 = (_zz_when_Fp16Ops_l232_32 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l298_21 = (_zz__zz_when_Fp16Ops_l298_21 + _zz__zz_when_Fp16Ops_l298_21_2);
  assign when_Fp16Ops_l298_10 = _zz_when_Fp16Ops_l298_21[10];
  assign _zz_when_Fp16Ops_l304_10 = ($signed(_zz__zz_when_Fp16Ops_l304_10) + $signed(_zz__zz_when_Fp16Ops_l304_10_6));
  always @(*) begin
    if(when_Fp16Ops_l298_10) begin
      _zz_add_result_5_1 = 10'h0;
    end else begin
      _zz_add_result_5_1 = _zz_when_Fp16Ops_l298_21[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_10 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_10));
  assign when_Fp16Ops_l306_10 = ($signed(_zz_when_Fp16Ops_l304_10) <= $signed(8'h0));
  assign when_Fp16Ops_l172_10 = (when_Fp16Ops_l178_10 && when_Fp16Ops_l180_10);
  assign when_Fp16Ops_l182_10 = (when_Fp16Ops_l184_10 && when_Fp16Ops_l186_10);
  assign add_result_5 = _zz_add_result_5;
  assign _zz_when_Fp16Ops_l186_16 = {(! b_lanes_5[15]),b_lanes_5[14 : 0]};
  assign _zz_when_Fp16Ops_l184_11 = (((a_lanes_5[14 : 10] == 5'h0) && (a_lanes_5[9 : 0] != 10'h0)) ? {a_lanes_5[15],15'h0} : a_lanes_5);
  assign _zz_when_Fp16Ops_l186_17 = (((_zz_when_Fp16Ops_l186_16[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l186_16[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l186_16[15],15'h0} : _zz_when_Fp16Ops_l186_16);
  assign _zz_when_Fp16Ops_l173_22 = _zz_when_Fp16Ops_l184_11[15];
  assign _zz_when_Fp16Ops_l173_23 = _zz_when_Fp16Ops_l186_17[15];
  assign _zz_when_Fp16Ops_l213_44 = _zz_when_Fp16Ops_l184_11[14 : 10];
  assign _zz_when_Fp16Ops_l213_45 = _zz_when_Fp16Ops_l186_17[14 : 10];
  assign when_Fp16Ops_l184_11 = (_zz_when_Fp16Ops_l184_11[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_11 = (_zz_when_Fp16Ops_l186_17[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_11 = ((_zz_when_Fp16Ops_l184_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_11[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_11 = ((_zz_when_Fp16Ops_l186_17[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_17[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_11 = (((_zz_when_Fp16Ops_l184_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_11[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_17[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_17[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_11) begin
      _zz_sub_result_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_11) begin
        if(when_Fp16Ops_l173_11) begin
          _zz_sub_result_5 = 16'h7e00;
        end else begin
          _zz_sub_result_5 = _zz_when_Fp16Ops_l184_11;
        end
      end else begin
        if(when_Fp16Ops_l178_11) begin
          _zz_sub_result_5 = _zz_when_Fp16Ops_l184_11;
        end else begin
          if(when_Fp16Ops_l180_11) begin
            _zz_sub_result_5 = _zz_when_Fp16Ops_l186_17;
          end else begin
            if(when_Fp16Ops_l182_11) begin
              _zz_sub_result_5 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_11) begin
                _zz_sub_result_5 = _zz_when_Fp16Ops_l186_17;
              end else begin
                if(when_Fp16Ops_l186_11) begin
                  _zz_sub_result_5 = _zz_when_Fp16Ops_l184_11;
                end else begin
                  if(when_Fp16Ops_l232_11) begin
                    _zz_sub_result_5 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_11) begin
                      _zz_sub_result_5 = {{_zz_when_Fp16Ops_l224_47,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_11) begin
                        _zz_sub_result_5 = {_zz_when_Fp16Ops_l224_47,15'h0};
                      end else begin
                        _zz_sub_result_5 = {{_zz_when_Fp16Ops_l224_47,_zz__zz_sub_result_5},_zz_sub_result_5_1};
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

  assign when_Fp16Ops_l173_11 = (_zz_when_Fp16Ops_l173_22 != _zz_when_Fp16Ops_l173_23);
  assign _zz_when_Fp16Ops_l224_44 = {1'b1,_zz_when_Fp16Ops_l184_11[9 : 0]};
  assign _zz_when_Fp16Ops_l224_45 = {1'b1,_zz_when_Fp16Ops_l186_17[9 : 0]};
  assign _zz_when_Fp16Ops_l224_46 = ((_zz_when_Fp16Ops_l213_44 < _zz_when_Fp16Ops_l213_45) || ((_zz_when_Fp16Ops_l213_45 == _zz_when_Fp16Ops_l213_44) && (_zz_when_Fp16Ops_l224_44 < _zz_when_Fp16Ops_l224_45)));
  assign _zz_when_Fp16Ops_l224_47 = (_zz_when_Fp16Ops_l224_46 ? _zz_when_Fp16Ops_l173_23 : _zz_when_Fp16Ops_l173_22);
  assign _zz_when_Fp16Ops_l213_46 = (_zz_when_Fp16Ops_l224_46 ? _zz_when_Fp16Ops_l213_45 : _zz_when_Fp16Ops_l213_44);
  assign _zz_when_Fp16Ops_l213_47 = (_zz_when_Fp16Ops_l213_46 - (_zz_when_Fp16Ops_l224_46 ? _zz_when_Fp16Ops_l213_44 : _zz_when_Fp16Ops_l213_45));
  assign _zz_when_Fp16Ops_l232_33 = {(_zz_when_Fp16Ops_l224_46 ? _zz_when_Fp16Ops_l224_45 : _zz_when_Fp16Ops_l224_44),2'b00};
  assign when_Fp16Ops_l213_11 = (5'h0d <= _zz_when_Fp16Ops_l213_47);
  always @(*) begin
    if(when_Fp16Ops_l213_11) begin
      _zz_when_Fp16Ops_l232_34 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l232_34 = ({(_zz_when_Fp16Ops_l224_46 ? _zz_when_Fp16Ops_l224_44 : _zz_when_Fp16Ops_l224_45),2'b00} >>> _zz_when_Fp16Ops_l213_47);
    end
  end

  assign when_Fp16Ops_l224_11 = (_zz_when_Fp16Ops_l224_47 != (_zz_when_Fp16Ops_l224_46 ? _zz_when_Fp16Ops_l173_22 : _zz_when_Fp16Ops_l173_23));
  always @(*) begin
    if(when_Fp16Ops_l224_11) begin
      _zz_when_Fp16Ops_l232_35 = (_zz__zz_when_Fp16Ops_l232_35 - _zz__zz_when_Fp16Ops_l232_35_1);
    end else begin
      _zz_when_Fp16Ops_l232_35 = (_zz__zz_when_Fp16Ops_l232_35_2 + _zz__zz_when_Fp16Ops_l232_35_3);
    end
  end

  assign when_Fp16Ops_l232_11 = (_zz_when_Fp16Ops_l232_35 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l272_11 = 4'b0000;
    if(when_Fp16Ops_l244_11) begin
      switch_Fp16Ops_l272_11 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l245_11) begin
        switch_Fp16Ops_l272_11 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l246_11) begin
          switch_Fp16Ops_l272_11 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l247_11) begin
            switch_Fp16Ops_l272_11 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l248_11) begin
              switch_Fp16Ops_l272_11 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l249_11) begin
                switch_Fp16Ops_l272_11 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l250_11) begin
                  switch_Fp16Ops_l272_11 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l251_11) begin
                    switch_Fp16Ops_l272_11 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l252_11) begin
                      switch_Fp16Ops_l272_11 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l253_11) begin
                        switch_Fp16Ops_l272_11 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l254_11) begin
                          switch_Fp16Ops_l272_11 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l255_11) begin
                            switch_Fp16Ops_l272_11 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l256_11) begin
                              switch_Fp16Ops_l272_11 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l272_11 = 4'b0000;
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

  assign when_Fp16Ops_l244_11 = _zz_when_Fp16Ops_l232_35[13];
  assign when_Fp16Ops_l245_11 = _zz_when_Fp16Ops_l232_35[12];
  assign when_Fp16Ops_l246_11 = _zz_when_Fp16Ops_l232_35[11];
  assign when_Fp16Ops_l247_11 = _zz_when_Fp16Ops_l232_35[10];
  assign when_Fp16Ops_l248_11 = _zz_when_Fp16Ops_l232_35[9];
  assign when_Fp16Ops_l249_11 = _zz_when_Fp16Ops_l232_35[8];
  assign when_Fp16Ops_l250_11 = _zz_when_Fp16Ops_l232_35[7];
  assign when_Fp16Ops_l251_11 = _zz_when_Fp16Ops_l232_35[6];
  assign when_Fp16Ops_l252_11 = _zz_when_Fp16Ops_l232_35[5];
  assign when_Fp16Ops_l253_11 = _zz_when_Fp16Ops_l232_35[4];
  assign when_Fp16Ops_l254_11 = _zz_when_Fp16Ops_l232_35[3];
  assign when_Fp16Ops_l255_11 = _zz_when_Fp16Ops_l232_35[2];
  assign when_Fp16Ops_l256_11 = _zz_when_Fp16Ops_l232_35[1];
  always @(*) begin
    case(switch_Fp16Ops_l272_11)
      4'b1101 : begin
        _zz_when_Fp16Ops_l298_22 = (_zz_when_Fp16Ops_l232_35 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l298_22 = _zz_when_Fp16Ops_l232_35;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l298_22 = (_zz_when_Fp16Ops_l232_35 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l298_22 = (_zz_when_Fp16Ops_l232_35 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l298_22 = (_zz_when_Fp16Ops_l232_35 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l298_22 = (_zz_when_Fp16Ops_l232_35 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l298_22 = (_zz_when_Fp16Ops_l232_35 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l298_22 = (_zz_when_Fp16Ops_l232_35 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l298_22 = (_zz_when_Fp16Ops_l232_35 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l298_22 = (_zz_when_Fp16Ops_l232_35 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l298_22 = (_zz_when_Fp16Ops_l232_35 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l298_22 = (_zz_when_Fp16Ops_l232_35 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l298_22 = (_zz_when_Fp16Ops_l232_35 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l298_22 = (_zz_when_Fp16Ops_l232_35 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l298_23 = (_zz__zz_when_Fp16Ops_l298_23 + _zz__zz_when_Fp16Ops_l298_23_2);
  assign when_Fp16Ops_l298_11 = _zz_when_Fp16Ops_l298_23[10];
  assign _zz_when_Fp16Ops_l304_11 = ($signed(_zz__zz_when_Fp16Ops_l304_11) + $signed(_zz__zz_when_Fp16Ops_l304_11_6));
  always @(*) begin
    if(when_Fp16Ops_l298_11) begin
      _zz_sub_result_5_1 = 10'h0;
    end else begin
      _zz_sub_result_5_1 = _zz_when_Fp16Ops_l298_23[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_11 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_11));
  assign when_Fp16Ops_l306_11 = ($signed(_zz_when_Fp16Ops_l304_11) <= $signed(8'h0));
  assign when_Fp16Ops_l172_11 = (when_Fp16Ops_l178_11 && when_Fp16Ops_l180_11);
  assign when_Fp16Ops_l182_11 = (when_Fp16Ops_l184_11 && when_Fp16Ops_l186_11);
  assign sub_result_5 = _zz_sub_result_5;
  assign _zz_when_Fp16Ops_l76_26 = (((a_lanes_5[14 : 10] == 5'h0) && (a_lanes_5[9 : 0] != 10'h0)) ? {a_lanes_5[15],15'h0} : a_lanes_5);
  assign _zz_when_Fp16Ops_l76_27 = (((b_lanes_5[14 : 10] == 5'h0) && (b_lanes_5[9 : 0] != 10'h0)) ? {b_lanes_5[15],15'h0} : b_lanes_5);
  assign _zz_mul_result_5_1 = (_zz_when_Fp16Ops_l76_26[15] ^ _zz_when_Fp16Ops_l76_27[15]);
  assign _zz_when_Fp16Ops_l78_52 = (_zz_when_Fp16Ops_l76_26[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_53 = (_zz_when_Fp16Ops_l76_27[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_54 = ((_zz_when_Fp16Ops_l76_26[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_26[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_55 = ((_zz_when_Fp16Ops_l76_27[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_27[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_13 = (((_zz_when_Fp16Ops_l76_26[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_26[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_27[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_27[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_13) begin
      _zz_mul_result_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_13) begin
        _zz_mul_result_5 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_13) begin
          _zz_mul_result_5 = {{_zz_mul_result_5_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_13) begin
            _zz_mul_result_5 = {_zz_mul_result_5_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_13) begin
              _zz_mul_result_5 = {{_zz_mul_result_5_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_13) begin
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

  assign _zz_when_Fp16Ops_l108_13 = ({1'b1,_zz_when_Fp16Ops_l76_26[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_27[9 : 0]});
  assign when_Fp16Ops_l108_13 = _zz_when_Fp16Ops_l108_13[21];
  always @(*) begin
    if(when_Fp16Ops_l108_13) begin
      _zz_when_Fp16Ops_l121_39 = _zz_when_Fp16Ops_l108_13[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l121_39 = _zz_when_Fp16Ops_l108_13[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l108_13) begin
      _zz_when_Fp16Ops_l121_40 = _zz_when_Fp16Ops_l108_13[10];
    end else begin
      _zz_when_Fp16Ops_l121_40 = _zz_when_Fp16Ops_l108_13[9];
    end
  end

  assign _zz_when_Fp16Ops_l121_41 = (_zz__zz_when_Fp16Ops_l121_41 + _zz__zz_when_Fp16Ops_l121_41_1);
  assign when_Fp16Ops_l121_13 = _zz_when_Fp16Ops_l121_41[10];
  assign _zz_when_Fp16Ops_l128_13 = ($signed(_zz__zz_when_Fp16Ops_l128_13_1) + $signed(_zz__zz_when_Fp16Ops_l128_13_13));
  always @(*) begin
    if(when_Fp16Ops_l121_13) begin
      _zz_mul_result_5_2 = 10'h0;
    end else begin
      _zz_mul_result_5_2 = _zz_when_Fp16Ops_l121_41[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_13 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_13));
  assign when_Fp16Ops_l130_13 = ($signed(_zz_when_Fp16Ops_l128_13) <= $signed(8'h0));
  assign when_Fp16Ops_l78_13 = ((_zz_when_Fp16Ops_l78_54 && _zz_when_Fp16Ops_l78_53) || (_zz_when_Fp16Ops_l78_52 && _zz_when_Fp16Ops_l78_55));
  assign when_Fp16Ops_l80_13 = (_zz_when_Fp16Ops_l78_54 || _zz_when_Fp16Ops_l78_55);
  assign when_Fp16Ops_l82_13 = (_zz_when_Fp16Ops_l78_52 || _zz_when_Fp16Ops_l78_53);
  assign mul_result_5 = _zz_mul_result_5;
  assign _zz_when_Fp16Ops_l184_12 = (((a_lanes_6[14 : 10] == 5'h0) && (a_lanes_6[9 : 0] != 10'h0)) ? {a_lanes_6[15],15'h0} : a_lanes_6);
  assign _zz_when_Fp16Ops_l186_18 = (((b_lanes_6[14 : 10] == 5'h0) && (b_lanes_6[9 : 0] != 10'h0)) ? {b_lanes_6[15],15'h0} : b_lanes_6);
  assign _zz_when_Fp16Ops_l173_24 = _zz_when_Fp16Ops_l184_12[15];
  assign _zz_when_Fp16Ops_l173_25 = _zz_when_Fp16Ops_l186_18[15];
  assign _zz_when_Fp16Ops_l213_48 = _zz_when_Fp16Ops_l184_12[14 : 10];
  assign _zz_when_Fp16Ops_l213_49 = _zz_when_Fp16Ops_l186_18[14 : 10];
  assign when_Fp16Ops_l184_12 = (_zz_when_Fp16Ops_l184_12[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_12 = (_zz_when_Fp16Ops_l186_18[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_12 = ((_zz_when_Fp16Ops_l184_12[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_12[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_12 = ((_zz_when_Fp16Ops_l186_18[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_18[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_12 = (((_zz_when_Fp16Ops_l184_12[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_12[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_18[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_18[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_12) begin
      _zz_add_result_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_12) begin
        if(when_Fp16Ops_l173_12) begin
          _zz_add_result_6 = 16'h7e00;
        end else begin
          _zz_add_result_6 = _zz_when_Fp16Ops_l184_12;
        end
      end else begin
        if(when_Fp16Ops_l178_12) begin
          _zz_add_result_6 = _zz_when_Fp16Ops_l184_12;
        end else begin
          if(when_Fp16Ops_l180_12) begin
            _zz_add_result_6 = _zz_when_Fp16Ops_l186_18;
          end else begin
            if(when_Fp16Ops_l182_12) begin
              _zz_add_result_6 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_12) begin
                _zz_add_result_6 = _zz_when_Fp16Ops_l186_18;
              end else begin
                if(when_Fp16Ops_l186_12) begin
                  _zz_add_result_6 = _zz_when_Fp16Ops_l184_12;
                end else begin
                  if(when_Fp16Ops_l232_12) begin
                    _zz_add_result_6 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_12) begin
                      _zz_add_result_6 = {{_zz_when_Fp16Ops_l224_51,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_12) begin
                        _zz_add_result_6 = {_zz_when_Fp16Ops_l224_51,15'h0};
                      end else begin
                        _zz_add_result_6 = {{_zz_when_Fp16Ops_l224_51,_zz__zz_add_result_6},_zz_add_result_6_1};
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

  assign when_Fp16Ops_l173_12 = (_zz_when_Fp16Ops_l173_24 != _zz_when_Fp16Ops_l173_25);
  assign _zz_when_Fp16Ops_l224_48 = {1'b1,_zz_when_Fp16Ops_l184_12[9 : 0]};
  assign _zz_when_Fp16Ops_l224_49 = {1'b1,_zz_when_Fp16Ops_l186_18[9 : 0]};
  assign _zz_when_Fp16Ops_l224_50 = ((_zz_when_Fp16Ops_l213_48 < _zz_when_Fp16Ops_l213_49) || ((_zz_when_Fp16Ops_l213_49 == _zz_when_Fp16Ops_l213_48) && (_zz_when_Fp16Ops_l224_48 < _zz_when_Fp16Ops_l224_49)));
  assign _zz_when_Fp16Ops_l224_51 = (_zz_when_Fp16Ops_l224_50 ? _zz_when_Fp16Ops_l173_25 : _zz_when_Fp16Ops_l173_24);
  assign _zz_when_Fp16Ops_l213_50 = (_zz_when_Fp16Ops_l224_50 ? _zz_when_Fp16Ops_l213_49 : _zz_when_Fp16Ops_l213_48);
  assign _zz_when_Fp16Ops_l213_51 = (_zz_when_Fp16Ops_l213_50 - (_zz_when_Fp16Ops_l224_50 ? _zz_when_Fp16Ops_l213_48 : _zz_when_Fp16Ops_l213_49));
  assign _zz_when_Fp16Ops_l232_36 = {(_zz_when_Fp16Ops_l224_50 ? _zz_when_Fp16Ops_l224_49 : _zz_when_Fp16Ops_l224_48),2'b00};
  assign when_Fp16Ops_l213_12 = (5'h0d <= _zz_when_Fp16Ops_l213_51);
  always @(*) begin
    if(when_Fp16Ops_l213_12) begin
      _zz_when_Fp16Ops_l232_37 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l232_37 = ({(_zz_when_Fp16Ops_l224_50 ? _zz_when_Fp16Ops_l224_48 : _zz_when_Fp16Ops_l224_49),2'b00} >>> _zz_when_Fp16Ops_l213_51);
    end
  end

  assign when_Fp16Ops_l224_12 = (_zz_when_Fp16Ops_l224_51 != (_zz_when_Fp16Ops_l224_50 ? _zz_when_Fp16Ops_l173_24 : _zz_when_Fp16Ops_l173_25));
  always @(*) begin
    if(when_Fp16Ops_l224_12) begin
      _zz_when_Fp16Ops_l232_38 = (_zz__zz_when_Fp16Ops_l232_38 - _zz__zz_when_Fp16Ops_l232_38_1);
    end else begin
      _zz_when_Fp16Ops_l232_38 = (_zz__zz_when_Fp16Ops_l232_38_2 + _zz__zz_when_Fp16Ops_l232_38_3);
    end
  end

  assign when_Fp16Ops_l232_12 = (_zz_when_Fp16Ops_l232_38 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l272_12 = 4'b0000;
    if(when_Fp16Ops_l244_12) begin
      switch_Fp16Ops_l272_12 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l245_12) begin
        switch_Fp16Ops_l272_12 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l246_12) begin
          switch_Fp16Ops_l272_12 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l247_12) begin
            switch_Fp16Ops_l272_12 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l248_12) begin
              switch_Fp16Ops_l272_12 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l249_12) begin
                switch_Fp16Ops_l272_12 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l250_12) begin
                  switch_Fp16Ops_l272_12 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l251_12) begin
                    switch_Fp16Ops_l272_12 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l252_12) begin
                      switch_Fp16Ops_l272_12 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l253_12) begin
                        switch_Fp16Ops_l272_12 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l254_12) begin
                          switch_Fp16Ops_l272_12 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l255_12) begin
                            switch_Fp16Ops_l272_12 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l256_12) begin
                              switch_Fp16Ops_l272_12 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l272_12 = 4'b0000;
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

  assign when_Fp16Ops_l244_12 = _zz_when_Fp16Ops_l232_38[13];
  assign when_Fp16Ops_l245_12 = _zz_when_Fp16Ops_l232_38[12];
  assign when_Fp16Ops_l246_12 = _zz_when_Fp16Ops_l232_38[11];
  assign when_Fp16Ops_l247_12 = _zz_when_Fp16Ops_l232_38[10];
  assign when_Fp16Ops_l248_12 = _zz_when_Fp16Ops_l232_38[9];
  assign when_Fp16Ops_l249_12 = _zz_when_Fp16Ops_l232_38[8];
  assign when_Fp16Ops_l250_12 = _zz_when_Fp16Ops_l232_38[7];
  assign when_Fp16Ops_l251_12 = _zz_when_Fp16Ops_l232_38[6];
  assign when_Fp16Ops_l252_12 = _zz_when_Fp16Ops_l232_38[5];
  assign when_Fp16Ops_l253_12 = _zz_when_Fp16Ops_l232_38[4];
  assign when_Fp16Ops_l254_12 = _zz_when_Fp16Ops_l232_38[3];
  assign when_Fp16Ops_l255_12 = _zz_when_Fp16Ops_l232_38[2];
  assign when_Fp16Ops_l256_12 = _zz_when_Fp16Ops_l232_38[1];
  always @(*) begin
    case(switch_Fp16Ops_l272_12)
      4'b1101 : begin
        _zz_when_Fp16Ops_l298_24 = (_zz_when_Fp16Ops_l232_38 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l298_24 = _zz_when_Fp16Ops_l232_38;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l298_24 = (_zz_when_Fp16Ops_l232_38 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l298_24 = (_zz_when_Fp16Ops_l232_38 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l298_24 = (_zz_when_Fp16Ops_l232_38 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l298_24 = (_zz_when_Fp16Ops_l232_38 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l298_24 = (_zz_when_Fp16Ops_l232_38 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l298_24 = (_zz_when_Fp16Ops_l232_38 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l298_24 = (_zz_when_Fp16Ops_l232_38 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l298_24 = (_zz_when_Fp16Ops_l232_38 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l298_24 = (_zz_when_Fp16Ops_l232_38 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l298_24 = (_zz_when_Fp16Ops_l232_38 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l298_24 = (_zz_when_Fp16Ops_l232_38 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l298_24 = (_zz_when_Fp16Ops_l232_38 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l298_25 = (_zz__zz_when_Fp16Ops_l298_25 + _zz__zz_when_Fp16Ops_l298_25_2);
  assign when_Fp16Ops_l298_12 = _zz_when_Fp16Ops_l298_25[10];
  assign _zz_when_Fp16Ops_l304_12 = ($signed(_zz__zz_when_Fp16Ops_l304_12) + $signed(_zz__zz_when_Fp16Ops_l304_12_6));
  always @(*) begin
    if(when_Fp16Ops_l298_12) begin
      _zz_add_result_6_1 = 10'h0;
    end else begin
      _zz_add_result_6_1 = _zz_when_Fp16Ops_l298_25[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_12 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_12));
  assign when_Fp16Ops_l306_12 = ($signed(_zz_when_Fp16Ops_l304_12) <= $signed(8'h0));
  assign when_Fp16Ops_l172_12 = (when_Fp16Ops_l178_12 && when_Fp16Ops_l180_12);
  assign when_Fp16Ops_l182_12 = (when_Fp16Ops_l184_12 && when_Fp16Ops_l186_12);
  assign add_result_6 = _zz_add_result_6;
  assign _zz_when_Fp16Ops_l186_19 = {(! b_lanes_6[15]),b_lanes_6[14 : 0]};
  assign _zz_when_Fp16Ops_l184_13 = (((a_lanes_6[14 : 10] == 5'h0) && (a_lanes_6[9 : 0] != 10'h0)) ? {a_lanes_6[15],15'h0} : a_lanes_6);
  assign _zz_when_Fp16Ops_l186_20 = (((_zz_when_Fp16Ops_l186_19[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l186_19[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l186_19[15],15'h0} : _zz_when_Fp16Ops_l186_19);
  assign _zz_when_Fp16Ops_l173_26 = _zz_when_Fp16Ops_l184_13[15];
  assign _zz_when_Fp16Ops_l173_27 = _zz_when_Fp16Ops_l186_20[15];
  assign _zz_when_Fp16Ops_l213_52 = _zz_when_Fp16Ops_l184_13[14 : 10];
  assign _zz_when_Fp16Ops_l213_53 = _zz_when_Fp16Ops_l186_20[14 : 10];
  assign when_Fp16Ops_l184_13 = (_zz_when_Fp16Ops_l184_13[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_13 = (_zz_when_Fp16Ops_l186_20[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_13 = ((_zz_when_Fp16Ops_l184_13[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_13[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_13 = ((_zz_when_Fp16Ops_l186_20[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_20[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_13 = (((_zz_when_Fp16Ops_l184_13[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_13[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_20[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_20[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_13) begin
      _zz_sub_result_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_13) begin
        if(when_Fp16Ops_l173_13) begin
          _zz_sub_result_6 = 16'h7e00;
        end else begin
          _zz_sub_result_6 = _zz_when_Fp16Ops_l184_13;
        end
      end else begin
        if(when_Fp16Ops_l178_13) begin
          _zz_sub_result_6 = _zz_when_Fp16Ops_l184_13;
        end else begin
          if(when_Fp16Ops_l180_13) begin
            _zz_sub_result_6 = _zz_when_Fp16Ops_l186_20;
          end else begin
            if(when_Fp16Ops_l182_13) begin
              _zz_sub_result_6 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_13) begin
                _zz_sub_result_6 = _zz_when_Fp16Ops_l186_20;
              end else begin
                if(when_Fp16Ops_l186_13) begin
                  _zz_sub_result_6 = _zz_when_Fp16Ops_l184_13;
                end else begin
                  if(when_Fp16Ops_l232_13) begin
                    _zz_sub_result_6 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_13) begin
                      _zz_sub_result_6 = {{_zz_when_Fp16Ops_l224_55,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_13) begin
                        _zz_sub_result_6 = {_zz_when_Fp16Ops_l224_55,15'h0};
                      end else begin
                        _zz_sub_result_6 = {{_zz_when_Fp16Ops_l224_55,_zz__zz_sub_result_6},_zz_sub_result_6_1};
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

  assign when_Fp16Ops_l173_13 = (_zz_when_Fp16Ops_l173_26 != _zz_when_Fp16Ops_l173_27);
  assign _zz_when_Fp16Ops_l224_52 = {1'b1,_zz_when_Fp16Ops_l184_13[9 : 0]};
  assign _zz_when_Fp16Ops_l224_53 = {1'b1,_zz_when_Fp16Ops_l186_20[9 : 0]};
  assign _zz_when_Fp16Ops_l224_54 = ((_zz_when_Fp16Ops_l213_52 < _zz_when_Fp16Ops_l213_53) || ((_zz_when_Fp16Ops_l213_53 == _zz_when_Fp16Ops_l213_52) && (_zz_when_Fp16Ops_l224_52 < _zz_when_Fp16Ops_l224_53)));
  assign _zz_when_Fp16Ops_l224_55 = (_zz_when_Fp16Ops_l224_54 ? _zz_when_Fp16Ops_l173_27 : _zz_when_Fp16Ops_l173_26);
  assign _zz_when_Fp16Ops_l213_54 = (_zz_when_Fp16Ops_l224_54 ? _zz_when_Fp16Ops_l213_53 : _zz_when_Fp16Ops_l213_52);
  assign _zz_when_Fp16Ops_l213_55 = (_zz_when_Fp16Ops_l213_54 - (_zz_when_Fp16Ops_l224_54 ? _zz_when_Fp16Ops_l213_52 : _zz_when_Fp16Ops_l213_53));
  assign _zz_when_Fp16Ops_l232_39 = {(_zz_when_Fp16Ops_l224_54 ? _zz_when_Fp16Ops_l224_53 : _zz_when_Fp16Ops_l224_52),2'b00};
  assign when_Fp16Ops_l213_13 = (5'h0d <= _zz_when_Fp16Ops_l213_55);
  always @(*) begin
    if(when_Fp16Ops_l213_13) begin
      _zz_when_Fp16Ops_l232_40 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l232_40 = ({(_zz_when_Fp16Ops_l224_54 ? _zz_when_Fp16Ops_l224_52 : _zz_when_Fp16Ops_l224_53),2'b00} >>> _zz_when_Fp16Ops_l213_55);
    end
  end

  assign when_Fp16Ops_l224_13 = (_zz_when_Fp16Ops_l224_55 != (_zz_when_Fp16Ops_l224_54 ? _zz_when_Fp16Ops_l173_26 : _zz_when_Fp16Ops_l173_27));
  always @(*) begin
    if(when_Fp16Ops_l224_13) begin
      _zz_when_Fp16Ops_l232_41 = (_zz__zz_when_Fp16Ops_l232_41 - _zz__zz_when_Fp16Ops_l232_41_1);
    end else begin
      _zz_when_Fp16Ops_l232_41 = (_zz__zz_when_Fp16Ops_l232_41_2 + _zz__zz_when_Fp16Ops_l232_41_3);
    end
  end

  assign when_Fp16Ops_l232_13 = (_zz_when_Fp16Ops_l232_41 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l272_13 = 4'b0000;
    if(when_Fp16Ops_l244_13) begin
      switch_Fp16Ops_l272_13 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l245_13) begin
        switch_Fp16Ops_l272_13 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l246_13) begin
          switch_Fp16Ops_l272_13 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l247_13) begin
            switch_Fp16Ops_l272_13 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l248_13) begin
              switch_Fp16Ops_l272_13 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l249_13) begin
                switch_Fp16Ops_l272_13 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l250_13) begin
                  switch_Fp16Ops_l272_13 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l251_13) begin
                    switch_Fp16Ops_l272_13 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l252_13) begin
                      switch_Fp16Ops_l272_13 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l253_13) begin
                        switch_Fp16Ops_l272_13 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l254_13) begin
                          switch_Fp16Ops_l272_13 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l255_13) begin
                            switch_Fp16Ops_l272_13 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l256_13) begin
                              switch_Fp16Ops_l272_13 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l272_13 = 4'b0000;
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

  assign when_Fp16Ops_l244_13 = _zz_when_Fp16Ops_l232_41[13];
  assign when_Fp16Ops_l245_13 = _zz_when_Fp16Ops_l232_41[12];
  assign when_Fp16Ops_l246_13 = _zz_when_Fp16Ops_l232_41[11];
  assign when_Fp16Ops_l247_13 = _zz_when_Fp16Ops_l232_41[10];
  assign when_Fp16Ops_l248_13 = _zz_when_Fp16Ops_l232_41[9];
  assign when_Fp16Ops_l249_13 = _zz_when_Fp16Ops_l232_41[8];
  assign when_Fp16Ops_l250_13 = _zz_when_Fp16Ops_l232_41[7];
  assign when_Fp16Ops_l251_13 = _zz_when_Fp16Ops_l232_41[6];
  assign when_Fp16Ops_l252_13 = _zz_when_Fp16Ops_l232_41[5];
  assign when_Fp16Ops_l253_13 = _zz_when_Fp16Ops_l232_41[4];
  assign when_Fp16Ops_l254_13 = _zz_when_Fp16Ops_l232_41[3];
  assign when_Fp16Ops_l255_13 = _zz_when_Fp16Ops_l232_41[2];
  assign when_Fp16Ops_l256_13 = _zz_when_Fp16Ops_l232_41[1];
  always @(*) begin
    case(switch_Fp16Ops_l272_13)
      4'b1101 : begin
        _zz_when_Fp16Ops_l298_26 = (_zz_when_Fp16Ops_l232_41 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l298_26 = _zz_when_Fp16Ops_l232_41;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l298_26 = (_zz_when_Fp16Ops_l232_41 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l298_26 = (_zz_when_Fp16Ops_l232_41 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l298_26 = (_zz_when_Fp16Ops_l232_41 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l298_26 = (_zz_when_Fp16Ops_l232_41 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l298_26 = (_zz_when_Fp16Ops_l232_41 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l298_26 = (_zz_when_Fp16Ops_l232_41 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l298_26 = (_zz_when_Fp16Ops_l232_41 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l298_26 = (_zz_when_Fp16Ops_l232_41 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l298_26 = (_zz_when_Fp16Ops_l232_41 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l298_26 = (_zz_when_Fp16Ops_l232_41 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l298_26 = (_zz_when_Fp16Ops_l232_41 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l298_26 = (_zz_when_Fp16Ops_l232_41 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l298_27 = (_zz__zz_when_Fp16Ops_l298_27 + _zz__zz_when_Fp16Ops_l298_27_2);
  assign when_Fp16Ops_l298_13 = _zz_when_Fp16Ops_l298_27[10];
  assign _zz_when_Fp16Ops_l304_13 = ($signed(_zz__zz_when_Fp16Ops_l304_13) + $signed(_zz__zz_when_Fp16Ops_l304_13_6));
  always @(*) begin
    if(when_Fp16Ops_l298_13) begin
      _zz_sub_result_6_1 = 10'h0;
    end else begin
      _zz_sub_result_6_1 = _zz_when_Fp16Ops_l298_27[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_13 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_13));
  assign when_Fp16Ops_l306_13 = ($signed(_zz_when_Fp16Ops_l304_13) <= $signed(8'h0));
  assign when_Fp16Ops_l172_13 = (when_Fp16Ops_l178_13 && when_Fp16Ops_l180_13);
  assign when_Fp16Ops_l182_13 = (when_Fp16Ops_l184_13 && when_Fp16Ops_l186_13);
  assign sub_result_6 = _zz_sub_result_6;
  assign _zz_when_Fp16Ops_l76_28 = (((a_lanes_6[14 : 10] == 5'h0) && (a_lanes_6[9 : 0] != 10'h0)) ? {a_lanes_6[15],15'h0} : a_lanes_6);
  assign _zz_when_Fp16Ops_l76_29 = (((b_lanes_6[14 : 10] == 5'h0) && (b_lanes_6[9 : 0] != 10'h0)) ? {b_lanes_6[15],15'h0} : b_lanes_6);
  assign _zz_mul_result_6_1 = (_zz_when_Fp16Ops_l76_28[15] ^ _zz_when_Fp16Ops_l76_29[15]);
  assign _zz_when_Fp16Ops_l78_56 = (_zz_when_Fp16Ops_l76_28[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_57 = (_zz_when_Fp16Ops_l76_29[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_58 = ((_zz_when_Fp16Ops_l76_28[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_28[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_59 = ((_zz_when_Fp16Ops_l76_29[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_29[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_14 = (((_zz_when_Fp16Ops_l76_28[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_28[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_29[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_29[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_14) begin
      _zz_mul_result_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_14) begin
        _zz_mul_result_6 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_14) begin
          _zz_mul_result_6 = {{_zz_mul_result_6_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_14) begin
            _zz_mul_result_6 = {_zz_mul_result_6_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_14) begin
              _zz_mul_result_6 = {{_zz_mul_result_6_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_14) begin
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

  assign _zz_when_Fp16Ops_l108_14 = ({1'b1,_zz_when_Fp16Ops_l76_28[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_29[9 : 0]});
  assign when_Fp16Ops_l108_14 = _zz_when_Fp16Ops_l108_14[21];
  always @(*) begin
    if(when_Fp16Ops_l108_14) begin
      _zz_when_Fp16Ops_l121_42 = _zz_when_Fp16Ops_l108_14[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l121_42 = _zz_when_Fp16Ops_l108_14[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l108_14) begin
      _zz_when_Fp16Ops_l121_43 = _zz_when_Fp16Ops_l108_14[10];
    end else begin
      _zz_when_Fp16Ops_l121_43 = _zz_when_Fp16Ops_l108_14[9];
    end
  end

  assign _zz_when_Fp16Ops_l121_44 = (_zz__zz_when_Fp16Ops_l121_44 + _zz__zz_when_Fp16Ops_l121_44_1);
  assign when_Fp16Ops_l121_14 = _zz_when_Fp16Ops_l121_44[10];
  assign _zz_when_Fp16Ops_l128_14 = ($signed(_zz__zz_when_Fp16Ops_l128_14_1) + $signed(_zz__zz_when_Fp16Ops_l128_14_13));
  always @(*) begin
    if(when_Fp16Ops_l121_14) begin
      _zz_mul_result_6_2 = 10'h0;
    end else begin
      _zz_mul_result_6_2 = _zz_when_Fp16Ops_l121_44[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_14 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_14));
  assign when_Fp16Ops_l130_14 = ($signed(_zz_when_Fp16Ops_l128_14) <= $signed(8'h0));
  assign when_Fp16Ops_l78_14 = ((_zz_when_Fp16Ops_l78_58 && _zz_when_Fp16Ops_l78_57) || (_zz_when_Fp16Ops_l78_56 && _zz_when_Fp16Ops_l78_59));
  assign when_Fp16Ops_l80_14 = (_zz_when_Fp16Ops_l78_58 || _zz_when_Fp16Ops_l78_59);
  assign when_Fp16Ops_l82_14 = (_zz_when_Fp16Ops_l78_56 || _zz_when_Fp16Ops_l78_57);
  assign mul_result_6 = _zz_mul_result_6;
  assign _zz_when_Fp16Ops_l184_14 = (((a_lanes_7[14 : 10] == 5'h0) && (a_lanes_7[9 : 0] != 10'h0)) ? {a_lanes_7[15],15'h0} : a_lanes_7);
  assign _zz_when_Fp16Ops_l186_21 = (((b_lanes_7[14 : 10] == 5'h0) && (b_lanes_7[9 : 0] != 10'h0)) ? {b_lanes_7[15],15'h0} : b_lanes_7);
  assign _zz_when_Fp16Ops_l173_28 = _zz_when_Fp16Ops_l184_14[15];
  assign _zz_when_Fp16Ops_l173_29 = _zz_when_Fp16Ops_l186_21[15];
  assign _zz_when_Fp16Ops_l213_56 = _zz_when_Fp16Ops_l184_14[14 : 10];
  assign _zz_when_Fp16Ops_l213_57 = _zz_when_Fp16Ops_l186_21[14 : 10];
  assign when_Fp16Ops_l184_14 = (_zz_when_Fp16Ops_l184_14[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_14 = (_zz_when_Fp16Ops_l186_21[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_14 = ((_zz_when_Fp16Ops_l184_14[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_14[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_14 = ((_zz_when_Fp16Ops_l186_21[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_21[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_14 = (((_zz_when_Fp16Ops_l184_14[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_14[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_21[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_21[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_14) begin
      _zz_add_result_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_14) begin
        if(when_Fp16Ops_l173_14) begin
          _zz_add_result_7 = 16'h7e00;
        end else begin
          _zz_add_result_7 = _zz_when_Fp16Ops_l184_14;
        end
      end else begin
        if(when_Fp16Ops_l178_14) begin
          _zz_add_result_7 = _zz_when_Fp16Ops_l184_14;
        end else begin
          if(when_Fp16Ops_l180_14) begin
            _zz_add_result_7 = _zz_when_Fp16Ops_l186_21;
          end else begin
            if(when_Fp16Ops_l182_14) begin
              _zz_add_result_7 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_14) begin
                _zz_add_result_7 = _zz_when_Fp16Ops_l186_21;
              end else begin
                if(when_Fp16Ops_l186_14) begin
                  _zz_add_result_7 = _zz_when_Fp16Ops_l184_14;
                end else begin
                  if(when_Fp16Ops_l232_14) begin
                    _zz_add_result_7 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_14) begin
                      _zz_add_result_7 = {{_zz_when_Fp16Ops_l224_59,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_14) begin
                        _zz_add_result_7 = {_zz_when_Fp16Ops_l224_59,15'h0};
                      end else begin
                        _zz_add_result_7 = {{_zz_when_Fp16Ops_l224_59,_zz__zz_add_result_7},_zz_add_result_7_1};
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

  assign when_Fp16Ops_l173_14 = (_zz_when_Fp16Ops_l173_28 != _zz_when_Fp16Ops_l173_29);
  assign _zz_when_Fp16Ops_l224_56 = {1'b1,_zz_when_Fp16Ops_l184_14[9 : 0]};
  assign _zz_when_Fp16Ops_l224_57 = {1'b1,_zz_when_Fp16Ops_l186_21[9 : 0]};
  assign _zz_when_Fp16Ops_l224_58 = ((_zz_when_Fp16Ops_l213_56 < _zz_when_Fp16Ops_l213_57) || ((_zz_when_Fp16Ops_l213_57 == _zz_when_Fp16Ops_l213_56) && (_zz_when_Fp16Ops_l224_56 < _zz_when_Fp16Ops_l224_57)));
  assign _zz_when_Fp16Ops_l224_59 = (_zz_when_Fp16Ops_l224_58 ? _zz_when_Fp16Ops_l173_29 : _zz_when_Fp16Ops_l173_28);
  assign _zz_when_Fp16Ops_l213_58 = (_zz_when_Fp16Ops_l224_58 ? _zz_when_Fp16Ops_l213_57 : _zz_when_Fp16Ops_l213_56);
  assign _zz_when_Fp16Ops_l213_59 = (_zz_when_Fp16Ops_l213_58 - (_zz_when_Fp16Ops_l224_58 ? _zz_when_Fp16Ops_l213_56 : _zz_when_Fp16Ops_l213_57));
  assign _zz_when_Fp16Ops_l232_42 = {(_zz_when_Fp16Ops_l224_58 ? _zz_when_Fp16Ops_l224_57 : _zz_when_Fp16Ops_l224_56),2'b00};
  assign when_Fp16Ops_l213_14 = (5'h0d <= _zz_when_Fp16Ops_l213_59);
  always @(*) begin
    if(when_Fp16Ops_l213_14) begin
      _zz_when_Fp16Ops_l232_43 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l232_43 = ({(_zz_when_Fp16Ops_l224_58 ? _zz_when_Fp16Ops_l224_56 : _zz_when_Fp16Ops_l224_57),2'b00} >>> _zz_when_Fp16Ops_l213_59);
    end
  end

  assign when_Fp16Ops_l224_14 = (_zz_when_Fp16Ops_l224_59 != (_zz_when_Fp16Ops_l224_58 ? _zz_when_Fp16Ops_l173_28 : _zz_when_Fp16Ops_l173_29));
  always @(*) begin
    if(when_Fp16Ops_l224_14) begin
      _zz_when_Fp16Ops_l232_44 = (_zz__zz_when_Fp16Ops_l232_44 - _zz__zz_when_Fp16Ops_l232_44_1);
    end else begin
      _zz_when_Fp16Ops_l232_44 = (_zz__zz_when_Fp16Ops_l232_44_2 + _zz__zz_when_Fp16Ops_l232_44_3);
    end
  end

  assign when_Fp16Ops_l232_14 = (_zz_when_Fp16Ops_l232_44 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l272_14 = 4'b0000;
    if(when_Fp16Ops_l244_14) begin
      switch_Fp16Ops_l272_14 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l245_14) begin
        switch_Fp16Ops_l272_14 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l246_14) begin
          switch_Fp16Ops_l272_14 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l247_14) begin
            switch_Fp16Ops_l272_14 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l248_14) begin
              switch_Fp16Ops_l272_14 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l249_14) begin
                switch_Fp16Ops_l272_14 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l250_14) begin
                  switch_Fp16Ops_l272_14 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l251_14) begin
                    switch_Fp16Ops_l272_14 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l252_14) begin
                      switch_Fp16Ops_l272_14 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l253_14) begin
                        switch_Fp16Ops_l272_14 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l254_14) begin
                          switch_Fp16Ops_l272_14 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l255_14) begin
                            switch_Fp16Ops_l272_14 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l256_14) begin
                              switch_Fp16Ops_l272_14 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l272_14 = 4'b0000;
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

  assign when_Fp16Ops_l244_14 = _zz_when_Fp16Ops_l232_44[13];
  assign when_Fp16Ops_l245_14 = _zz_when_Fp16Ops_l232_44[12];
  assign when_Fp16Ops_l246_14 = _zz_when_Fp16Ops_l232_44[11];
  assign when_Fp16Ops_l247_14 = _zz_when_Fp16Ops_l232_44[10];
  assign when_Fp16Ops_l248_14 = _zz_when_Fp16Ops_l232_44[9];
  assign when_Fp16Ops_l249_14 = _zz_when_Fp16Ops_l232_44[8];
  assign when_Fp16Ops_l250_14 = _zz_when_Fp16Ops_l232_44[7];
  assign when_Fp16Ops_l251_14 = _zz_when_Fp16Ops_l232_44[6];
  assign when_Fp16Ops_l252_14 = _zz_when_Fp16Ops_l232_44[5];
  assign when_Fp16Ops_l253_14 = _zz_when_Fp16Ops_l232_44[4];
  assign when_Fp16Ops_l254_14 = _zz_when_Fp16Ops_l232_44[3];
  assign when_Fp16Ops_l255_14 = _zz_when_Fp16Ops_l232_44[2];
  assign when_Fp16Ops_l256_14 = _zz_when_Fp16Ops_l232_44[1];
  always @(*) begin
    case(switch_Fp16Ops_l272_14)
      4'b1101 : begin
        _zz_when_Fp16Ops_l298_28 = (_zz_when_Fp16Ops_l232_44 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l298_28 = _zz_when_Fp16Ops_l232_44;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l298_28 = (_zz_when_Fp16Ops_l232_44 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l298_28 = (_zz_when_Fp16Ops_l232_44 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l298_28 = (_zz_when_Fp16Ops_l232_44 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l298_28 = (_zz_when_Fp16Ops_l232_44 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l298_28 = (_zz_when_Fp16Ops_l232_44 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l298_28 = (_zz_when_Fp16Ops_l232_44 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l298_28 = (_zz_when_Fp16Ops_l232_44 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l298_28 = (_zz_when_Fp16Ops_l232_44 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l298_28 = (_zz_when_Fp16Ops_l232_44 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l298_28 = (_zz_when_Fp16Ops_l232_44 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l298_28 = (_zz_when_Fp16Ops_l232_44 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l298_28 = (_zz_when_Fp16Ops_l232_44 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l298_29 = (_zz__zz_when_Fp16Ops_l298_29 + _zz__zz_when_Fp16Ops_l298_29_2);
  assign when_Fp16Ops_l298_14 = _zz_when_Fp16Ops_l298_29[10];
  assign _zz_when_Fp16Ops_l304_14 = ($signed(_zz__zz_when_Fp16Ops_l304_14) + $signed(_zz__zz_when_Fp16Ops_l304_14_6));
  always @(*) begin
    if(when_Fp16Ops_l298_14) begin
      _zz_add_result_7_1 = 10'h0;
    end else begin
      _zz_add_result_7_1 = _zz_when_Fp16Ops_l298_29[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_14 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_14));
  assign when_Fp16Ops_l306_14 = ($signed(_zz_when_Fp16Ops_l304_14) <= $signed(8'h0));
  assign when_Fp16Ops_l172_14 = (when_Fp16Ops_l178_14 && when_Fp16Ops_l180_14);
  assign when_Fp16Ops_l182_14 = (when_Fp16Ops_l184_14 && when_Fp16Ops_l186_14);
  assign add_result_7 = _zz_add_result_7;
  assign _zz_when_Fp16Ops_l186_22 = {(! b_lanes_7[15]),b_lanes_7[14 : 0]};
  assign _zz_when_Fp16Ops_l184_15 = (((a_lanes_7[14 : 10] == 5'h0) && (a_lanes_7[9 : 0] != 10'h0)) ? {a_lanes_7[15],15'h0} : a_lanes_7);
  assign _zz_when_Fp16Ops_l186_23 = (((_zz_when_Fp16Ops_l186_22[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l186_22[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l186_22[15],15'h0} : _zz_when_Fp16Ops_l186_22);
  assign _zz_when_Fp16Ops_l173_30 = _zz_when_Fp16Ops_l184_15[15];
  assign _zz_when_Fp16Ops_l173_31 = _zz_when_Fp16Ops_l186_23[15];
  assign _zz_when_Fp16Ops_l213_60 = _zz_when_Fp16Ops_l184_15[14 : 10];
  assign _zz_when_Fp16Ops_l213_61 = _zz_when_Fp16Ops_l186_23[14 : 10];
  assign when_Fp16Ops_l184_15 = (_zz_when_Fp16Ops_l184_15[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_15 = (_zz_when_Fp16Ops_l186_23[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_15 = ((_zz_when_Fp16Ops_l184_15[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_15[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_15 = ((_zz_when_Fp16Ops_l186_23[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_23[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_15 = (((_zz_when_Fp16Ops_l184_15[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_15[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_23[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_23[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_15) begin
      _zz_sub_result_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_15) begin
        if(when_Fp16Ops_l173_15) begin
          _zz_sub_result_7 = 16'h7e00;
        end else begin
          _zz_sub_result_7 = _zz_when_Fp16Ops_l184_15;
        end
      end else begin
        if(when_Fp16Ops_l178_15) begin
          _zz_sub_result_7 = _zz_when_Fp16Ops_l184_15;
        end else begin
          if(when_Fp16Ops_l180_15) begin
            _zz_sub_result_7 = _zz_when_Fp16Ops_l186_23;
          end else begin
            if(when_Fp16Ops_l182_15) begin
              _zz_sub_result_7 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_15) begin
                _zz_sub_result_7 = _zz_when_Fp16Ops_l186_23;
              end else begin
                if(when_Fp16Ops_l186_15) begin
                  _zz_sub_result_7 = _zz_when_Fp16Ops_l184_15;
                end else begin
                  if(when_Fp16Ops_l232_15) begin
                    _zz_sub_result_7 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_15) begin
                      _zz_sub_result_7 = {{_zz_when_Fp16Ops_l224_63,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_15) begin
                        _zz_sub_result_7 = {_zz_when_Fp16Ops_l224_63,15'h0};
                      end else begin
                        _zz_sub_result_7 = {{_zz_when_Fp16Ops_l224_63,_zz__zz_sub_result_7},_zz_sub_result_7_1};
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

  assign when_Fp16Ops_l173_15 = (_zz_when_Fp16Ops_l173_30 != _zz_when_Fp16Ops_l173_31);
  assign _zz_when_Fp16Ops_l224_60 = {1'b1,_zz_when_Fp16Ops_l184_15[9 : 0]};
  assign _zz_when_Fp16Ops_l224_61 = {1'b1,_zz_when_Fp16Ops_l186_23[9 : 0]};
  assign _zz_when_Fp16Ops_l224_62 = ((_zz_when_Fp16Ops_l213_60 < _zz_when_Fp16Ops_l213_61) || ((_zz_when_Fp16Ops_l213_61 == _zz_when_Fp16Ops_l213_60) && (_zz_when_Fp16Ops_l224_60 < _zz_when_Fp16Ops_l224_61)));
  assign _zz_when_Fp16Ops_l224_63 = (_zz_when_Fp16Ops_l224_62 ? _zz_when_Fp16Ops_l173_31 : _zz_when_Fp16Ops_l173_30);
  assign _zz_when_Fp16Ops_l213_62 = (_zz_when_Fp16Ops_l224_62 ? _zz_when_Fp16Ops_l213_61 : _zz_when_Fp16Ops_l213_60);
  assign _zz_when_Fp16Ops_l213_63 = (_zz_when_Fp16Ops_l213_62 - (_zz_when_Fp16Ops_l224_62 ? _zz_when_Fp16Ops_l213_60 : _zz_when_Fp16Ops_l213_61));
  assign _zz_when_Fp16Ops_l232_45 = {(_zz_when_Fp16Ops_l224_62 ? _zz_when_Fp16Ops_l224_61 : _zz_when_Fp16Ops_l224_60),2'b00};
  assign when_Fp16Ops_l213_15 = (5'h0d <= _zz_when_Fp16Ops_l213_63);
  always @(*) begin
    if(when_Fp16Ops_l213_15) begin
      _zz_when_Fp16Ops_l232_46 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l232_46 = ({(_zz_when_Fp16Ops_l224_62 ? _zz_when_Fp16Ops_l224_60 : _zz_when_Fp16Ops_l224_61),2'b00} >>> _zz_when_Fp16Ops_l213_63);
    end
  end

  assign when_Fp16Ops_l224_15 = (_zz_when_Fp16Ops_l224_63 != (_zz_when_Fp16Ops_l224_62 ? _zz_when_Fp16Ops_l173_30 : _zz_when_Fp16Ops_l173_31));
  always @(*) begin
    if(when_Fp16Ops_l224_15) begin
      _zz_when_Fp16Ops_l232_47 = (_zz__zz_when_Fp16Ops_l232_47 - _zz__zz_when_Fp16Ops_l232_47_1);
    end else begin
      _zz_when_Fp16Ops_l232_47 = (_zz__zz_when_Fp16Ops_l232_47_2 + _zz__zz_when_Fp16Ops_l232_47_3);
    end
  end

  assign when_Fp16Ops_l232_15 = (_zz_when_Fp16Ops_l232_47 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l272_15 = 4'b0000;
    if(when_Fp16Ops_l244_15) begin
      switch_Fp16Ops_l272_15 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l245_15) begin
        switch_Fp16Ops_l272_15 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l246_15) begin
          switch_Fp16Ops_l272_15 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l247_15) begin
            switch_Fp16Ops_l272_15 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l248_15) begin
              switch_Fp16Ops_l272_15 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l249_15) begin
                switch_Fp16Ops_l272_15 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l250_15) begin
                  switch_Fp16Ops_l272_15 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l251_15) begin
                    switch_Fp16Ops_l272_15 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l252_15) begin
                      switch_Fp16Ops_l272_15 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l253_15) begin
                        switch_Fp16Ops_l272_15 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l254_15) begin
                          switch_Fp16Ops_l272_15 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l255_15) begin
                            switch_Fp16Ops_l272_15 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l256_15) begin
                              switch_Fp16Ops_l272_15 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l272_15 = 4'b0000;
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

  assign when_Fp16Ops_l244_15 = _zz_when_Fp16Ops_l232_47[13];
  assign when_Fp16Ops_l245_15 = _zz_when_Fp16Ops_l232_47[12];
  assign when_Fp16Ops_l246_15 = _zz_when_Fp16Ops_l232_47[11];
  assign when_Fp16Ops_l247_15 = _zz_when_Fp16Ops_l232_47[10];
  assign when_Fp16Ops_l248_15 = _zz_when_Fp16Ops_l232_47[9];
  assign when_Fp16Ops_l249_15 = _zz_when_Fp16Ops_l232_47[8];
  assign when_Fp16Ops_l250_15 = _zz_when_Fp16Ops_l232_47[7];
  assign when_Fp16Ops_l251_15 = _zz_when_Fp16Ops_l232_47[6];
  assign when_Fp16Ops_l252_15 = _zz_when_Fp16Ops_l232_47[5];
  assign when_Fp16Ops_l253_15 = _zz_when_Fp16Ops_l232_47[4];
  assign when_Fp16Ops_l254_15 = _zz_when_Fp16Ops_l232_47[3];
  assign when_Fp16Ops_l255_15 = _zz_when_Fp16Ops_l232_47[2];
  assign when_Fp16Ops_l256_15 = _zz_when_Fp16Ops_l232_47[1];
  always @(*) begin
    case(switch_Fp16Ops_l272_15)
      4'b1101 : begin
        _zz_when_Fp16Ops_l298_30 = (_zz_when_Fp16Ops_l232_47 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l298_30 = _zz_when_Fp16Ops_l232_47;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l298_30 = (_zz_when_Fp16Ops_l232_47 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l298_30 = (_zz_when_Fp16Ops_l232_47 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l298_30 = (_zz_when_Fp16Ops_l232_47 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l298_30 = (_zz_when_Fp16Ops_l232_47 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l298_30 = (_zz_when_Fp16Ops_l232_47 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l298_30 = (_zz_when_Fp16Ops_l232_47 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l298_30 = (_zz_when_Fp16Ops_l232_47 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l298_30 = (_zz_when_Fp16Ops_l232_47 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l298_30 = (_zz_when_Fp16Ops_l232_47 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l298_30 = (_zz_when_Fp16Ops_l232_47 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l298_30 = (_zz_when_Fp16Ops_l232_47 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l298_30 = (_zz_when_Fp16Ops_l232_47 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l298_31 = (_zz__zz_when_Fp16Ops_l298_31 + _zz__zz_when_Fp16Ops_l298_31_2);
  assign when_Fp16Ops_l298_15 = _zz_when_Fp16Ops_l298_31[10];
  assign _zz_when_Fp16Ops_l304_15 = ($signed(_zz__zz_when_Fp16Ops_l304_15) + $signed(_zz__zz_when_Fp16Ops_l304_15_6));
  always @(*) begin
    if(when_Fp16Ops_l298_15) begin
      _zz_sub_result_7_1 = 10'h0;
    end else begin
      _zz_sub_result_7_1 = _zz_when_Fp16Ops_l298_31[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_15 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_15));
  assign when_Fp16Ops_l306_15 = ($signed(_zz_when_Fp16Ops_l304_15) <= $signed(8'h0));
  assign when_Fp16Ops_l172_15 = (when_Fp16Ops_l178_15 && when_Fp16Ops_l180_15);
  assign when_Fp16Ops_l182_15 = (when_Fp16Ops_l184_15 && when_Fp16Ops_l186_15);
  assign sub_result_7 = _zz_sub_result_7;
  assign _zz_when_Fp16Ops_l76_30 = (((a_lanes_7[14 : 10] == 5'h0) && (a_lanes_7[9 : 0] != 10'h0)) ? {a_lanes_7[15],15'h0} : a_lanes_7);
  assign _zz_when_Fp16Ops_l76_31 = (((b_lanes_7[14 : 10] == 5'h0) && (b_lanes_7[9 : 0] != 10'h0)) ? {b_lanes_7[15],15'h0} : b_lanes_7);
  assign _zz_mul_result_7_1 = (_zz_when_Fp16Ops_l76_30[15] ^ _zz_when_Fp16Ops_l76_31[15]);
  assign _zz_when_Fp16Ops_l78_60 = (_zz_when_Fp16Ops_l76_30[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_61 = (_zz_when_Fp16Ops_l76_31[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_62 = ((_zz_when_Fp16Ops_l76_30[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_30[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_63 = ((_zz_when_Fp16Ops_l76_31[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_31[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_15 = (((_zz_when_Fp16Ops_l76_30[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_30[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_31[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_31[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_15) begin
      _zz_mul_result_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_15) begin
        _zz_mul_result_7 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_15) begin
          _zz_mul_result_7 = {{_zz_mul_result_7_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_15) begin
            _zz_mul_result_7 = {_zz_mul_result_7_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_15) begin
              _zz_mul_result_7 = {{_zz_mul_result_7_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_15) begin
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

  assign _zz_when_Fp16Ops_l108_15 = ({1'b1,_zz_when_Fp16Ops_l76_30[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_31[9 : 0]});
  assign when_Fp16Ops_l108_15 = _zz_when_Fp16Ops_l108_15[21];
  always @(*) begin
    if(when_Fp16Ops_l108_15) begin
      _zz_when_Fp16Ops_l121_45 = _zz_when_Fp16Ops_l108_15[20 : 11];
    end else begin
      _zz_when_Fp16Ops_l121_45 = _zz_when_Fp16Ops_l108_15[19 : 10];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l108_15) begin
      _zz_when_Fp16Ops_l121_46 = _zz_when_Fp16Ops_l108_15[10];
    end else begin
      _zz_when_Fp16Ops_l121_46 = _zz_when_Fp16Ops_l108_15[9];
    end
  end

  assign _zz_when_Fp16Ops_l121_47 = (_zz__zz_when_Fp16Ops_l121_47 + _zz__zz_when_Fp16Ops_l121_47_1);
  assign when_Fp16Ops_l121_15 = _zz_when_Fp16Ops_l121_47[10];
  assign _zz_when_Fp16Ops_l128_15 = ($signed(_zz__zz_when_Fp16Ops_l128_15) + $signed(_zz__zz_when_Fp16Ops_l128_15_12));
  always @(*) begin
    if(when_Fp16Ops_l121_15) begin
      _zz_mul_result_7_2 = 10'h0;
    end else begin
      _zz_mul_result_7_2 = _zz_when_Fp16Ops_l121_47[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_15 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_15));
  assign when_Fp16Ops_l130_15 = ($signed(_zz_when_Fp16Ops_l128_15) <= $signed(8'h0));
  assign when_Fp16Ops_l78_15 = ((_zz_when_Fp16Ops_l78_62 && _zz_when_Fp16Ops_l78_61) || (_zz_when_Fp16Ops_l78_60 && _zz_when_Fp16Ops_l78_63));
  assign when_Fp16Ops_l80_15 = (_zz_when_Fp16Ops_l78_62 || _zz_when_Fp16Ops_l78_63);
  assign when_Fp16Ops_l82_15 = (_zz_when_Fp16Ops_l78_60 || _zz_when_Fp16Ops_l78_61);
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
    s0_result_0 = 16'h0;
    if((opcodeReg == OP_ADD)) begin
        s0_result_0 = add_result_0;
    end else if((opcodeReg == OP_SUB)) begin
        s0_result_0 = sub_result_0;
    end else if((opcodeReg == OP_MUL)) begin
        s0_result_0 = mul_result_0;
    end else if((opcodeReg == OP_MAX)) begin
        s0_result_0 = max_result_0;
    end else if((opcodeReg == OP_MIN)) begin
        s0_result_0 = min_result_0;
    end else if((opcodeReg == OP_ABS)) begin
        s0_result_0 = {1'b0,a_lanes_0[14 : 0]};
    end else if((opcodeReg == OP_NEG)) begin
        s0_result_0 = {(! a_lanes_0[15]),a_lanes_0[14 : 0]};
    end else if((opcodeReg == OP_SELECT)) begin
        s0_result_0 = ((b_lanes_0 != 16'h0) ? a_lanes_0 : 16'h0);
    end else if((opcodeReg == OP_GATHER)) begin
        s0_result_0 = gather_result_0;
    end else if((opcodeReg == OP_SCATTER)) begin
        s0_result_0 = scatter_result_0;
    end else if((opcodeReg == OP_CLAMP)) begin
        s0_result_0 = clamp_result_0;
    end else if((opcodeReg == OP_CAST_I4_F)) begin
        s0_result_0 = cast_i4_f16_result_0;
    end else if((opcodeReg == OP_CAST_F_I4)) begin
        s0_result_0 = cast_f16_i4_result_0;
    end else if((opcodeReg == OP_SCALE)) begin
        s0_result_0 = scale_result_0;
    end
  end

  always @(*) begin
    s0_result_1 = 16'h0;
    if((opcodeReg == OP_ADD)) begin
        s0_result_1 = add_result_1;
    end else if((opcodeReg == OP_SUB)) begin
        s0_result_1 = sub_result_1;
    end else if((opcodeReg == OP_MUL)) begin
        s0_result_1 = mul_result_1;
    end else if((opcodeReg == OP_MAX)) begin
        s0_result_1 = max_result_1;
    end else if((opcodeReg == OP_MIN)) begin
        s0_result_1 = min_result_1;
    end else if((opcodeReg == OP_ABS)) begin
        s0_result_1 = {1'b0,a_lanes_1[14 : 0]};
    end else if((opcodeReg == OP_NEG)) begin
        s0_result_1 = {(! a_lanes_1[15]),a_lanes_1[14 : 0]};
    end else if((opcodeReg == OP_SELECT)) begin
        s0_result_1 = ((b_lanes_1 != 16'h0) ? a_lanes_1 : 16'h0);
    end else if((opcodeReg == OP_GATHER)) begin
        s0_result_1 = gather_result_1;
    end else if((opcodeReg == OP_SCATTER)) begin
        s0_result_1 = scatter_result_1;
    end else if((opcodeReg == OP_CLAMP)) begin
        s0_result_1 = clamp_result_1;
    end else if((opcodeReg == OP_CAST_I4_F)) begin
        s0_result_1 = cast_i4_f16_result_1;
    end else if((opcodeReg == OP_CAST_F_I4)) begin
        s0_result_1 = cast_f16_i4_result_1;
    end else if((opcodeReg == OP_SCALE)) begin
        s0_result_1 = scale_result_1;
    end
  end

  always @(*) begin
    s0_result_2 = 16'h0;
    if((opcodeReg == OP_ADD)) begin
        s0_result_2 = add_result_2;
    end else if((opcodeReg == OP_SUB)) begin
        s0_result_2 = sub_result_2;
    end else if((opcodeReg == OP_MUL)) begin
        s0_result_2 = mul_result_2;
    end else if((opcodeReg == OP_MAX)) begin
        s0_result_2 = max_result_2;
    end else if((opcodeReg == OP_MIN)) begin
        s0_result_2 = min_result_2;
    end else if((opcodeReg == OP_ABS)) begin
        s0_result_2 = {1'b0,a_lanes_2[14 : 0]};
    end else if((opcodeReg == OP_NEG)) begin
        s0_result_2 = {(! a_lanes_2[15]),a_lanes_2[14 : 0]};
    end else if((opcodeReg == OP_SELECT)) begin
        s0_result_2 = ((b_lanes_2 != 16'h0) ? a_lanes_2 : 16'h0);
    end else if((opcodeReg == OP_GATHER)) begin
        s0_result_2 = gather_result_2;
    end else if((opcodeReg == OP_SCATTER)) begin
        s0_result_2 = scatter_result_2;
    end else if((opcodeReg == OP_CLAMP)) begin
        s0_result_2 = clamp_result_2;
    end else if((opcodeReg == OP_CAST_I4_F)) begin
        s0_result_2 = cast_i4_f16_result_2;
    end else if((opcodeReg == OP_CAST_F_I4)) begin
        s0_result_2 = cast_f16_i4_result_2;
    end else if((opcodeReg == OP_SCALE)) begin
        s0_result_2 = scale_result_2;
    end
  end

  always @(*) begin
    s0_result_3 = 16'h0;
    if((opcodeReg == OP_ADD)) begin
        s0_result_3 = add_result_3;
    end else if((opcodeReg == OP_SUB)) begin
        s0_result_3 = sub_result_3;
    end else if((opcodeReg == OP_MUL)) begin
        s0_result_3 = mul_result_3;
    end else if((opcodeReg == OP_MAX)) begin
        s0_result_3 = max_result_3;
    end else if((opcodeReg == OP_MIN)) begin
        s0_result_3 = min_result_3;
    end else if((opcodeReg == OP_ABS)) begin
        s0_result_3 = {1'b0,a_lanes_3[14 : 0]};
    end else if((opcodeReg == OP_NEG)) begin
        s0_result_3 = {(! a_lanes_3[15]),a_lanes_3[14 : 0]};
    end else if((opcodeReg == OP_SELECT)) begin
        s0_result_3 = ((b_lanes_3 != 16'h0) ? a_lanes_3 : 16'h0);
    end else if((opcodeReg == OP_GATHER)) begin
        s0_result_3 = gather_result_3;
    end else if((opcodeReg == OP_SCATTER)) begin
        s0_result_3 = scatter_result_3;
    end else if((opcodeReg == OP_CLAMP)) begin
        s0_result_3 = clamp_result_3;
    end else if((opcodeReg == OP_CAST_I4_F)) begin
        s0_result_3 = cast_i4_f16_result_3;
    end else if((opcodeReg == OP_CAST_F_I4)) begin
        s0_result_3 = cast_f16_i4_result_3;
    end else if((opcodeReg == OP_SCALE)) begin
        s0_result_3 = scale_result_3;
    end
  end

  always @(*) begin
    s0_result_4 = 16'h0;
    if((opcodeReg == OP_ADD)) begin
        s0_result_4 = add_result_4;
    end else if((opcodeReg == OP_SUB)) begin
        s0_result_4 = sub_result_4;
    end else if((opcodeReg == OP_MUL)) begin
        s0_result_4 = mul_result_4;
    end else if((opcodeReg == OP_MAX)) begin
        s0_result_4 = max_result_4;
    end else if((opcodeReg == OP_MIN)) begin
        s0_result_4 = min_result_4;
    end else if((opcodeReg == OP_ABS)) begin
        s0_result_4 = {1'b0,a_lanes_4[14 : 0]};
    end else if((opcodeReg == OP_NEG)) begin
        s0_result_4 = {(! a_lanes_4[15]),a_lanes_4[14 : 0]};
    end else if((opcodeReg == OP_SELECT)) begin
        s0_result_4 = ((b_lanes_4 != 16'h0) ? a_lanes_4 : 16'h0);
    end else if((opcodeReg == OP_GATHER)) begin
        s0_result_4 = gather_result_4;
    end else if((opcodeReg == OP_SCATTER)) begin
        s0_result_4 = scatter_result_4;
    end else if((opcodeReg == OP_CLAMP)) begin
        s0_result_4 = clamp_result_4;
    end else if((opcodeReg == OP_CAST_I4_F)) begin
        s0_result_4 = cast_i4_f16_result_4;
    end else if((opcodeReg == OP_CAST_F_I4)) begin
        s0_result_4 = cast_f16_i4_result_4;
    end else if((opcodeReg == OP_SCALE)) begin
        s0_result_4 = scale_result_4;
    end
  end

  always @(*) begin
    s0_result_5 = 16'h0;
    if((opcodeReg == OP_ADD)) begin
        s0_result_5 = add_result_5;
    end else if((opcodeReg == OP_SUB)) begin
        s0_result_5 = sub_result_5;
    end else if((opcodeReg == OP_MUL)) begin
        s0_result_5 = mul_result_5;
    end else if((opcodeReg == OP_MAX)) begin
        s0_result_5 = max_result_5;
    end else if((opcodeReg == OP_MIN)) begin
        s0_result_5 = min_result_5;
    end else if((opcodeReg == OP_ABS)) begin
        s0_result_5 = {1'b0,a_lanes_5[14 : 0]};
    end else if((opcodeReg == OP_NEG)) begin
        s0_result_5 = {(! a_lanes_5[15]),a_lanes_5[14 : 0]};
    end else if((opcodeReg == OP_SELECT)) begin
        s0_result_5 = ((b_lanes_5 != 16'h0) ? a_lanes_5 : 16'h0);
    end else if((opcodeReg == OP_GATHER)) begin
        s0_result_5 = gather_result_5;
    end else if((opcodeReg == OP_SCATTER)) begin
        s0_result_5 = scatter_result_5;
    end else if((opcodeReg == OP_CLAMP)) begin
        s0_result_5 = clamp_result_5;
    end else if((opcodeReg == OP_CAST_I4_F)) begin
        s0_result_5 = cast_i4_f16_result_5;
    end else if((opcodeReg == OP_CAST_F_I4)) begin
        s0_result_5 = cast_f16_i4_result_5;
    end else if((opcodeReg == OP_SCALE)) begin
        s0_result_5 = scale_result_5;
    end
  end

  always @(*) begin
    s0_result_6 = 16'h0;
    if((opcodeReg == OP_ADD)) begin
        s0_result_6 = add_result_6;
    end else if((opcodeReg == OP_SUB)) begin
        s0_result_6 = sub_result_6;
    end else if((opcodeReg == OP_MUL)) begin
        s0_result_6 = mul_result_6;
    end else if((opcodeReg == OP_MAX)) begin
        s0_result_6 = max_result_6;
    end else if((opcodeReg == OP_MIN)) begin
        s0_result_6 = min_result_6;
    end else if((opcodeReg == OP_ABS)) begin
        s0_result_6 = {1'b0,a_lanes_6[14 : 0]};
    end else if((opcodeReg == OP_NEG)) begin
        s0_result_6 = {(! a_lanes_6[15]),a_lanes_6[14 : 0]};
    end else if((opcodeReg == OP_SELECT)) begin
        s0_result_6 = ((b_lanes_6 != 16'h0) ? a_lanes_6 : 16'h0);
    end else if((opcodeReg == OP_GATHER)) begin
        s0_result_6 = gather_result_6;
    end else if((opcodeReg == OP_SCATTER)) begin
        s0_result_6 = scatter_result_6;
    end else if((opcodeReg == OP_CLAMP)) begin
        s0_result_6 = clamp_result_6;
    end else if((opcodeReg == OP_CAST_I4_F)) begin
        s0_result_6 = cast_i4_f16_result_6;
    end else if((opcodeReg == OP_CAST_F_I4)) begin
        s0_result_6 = cast_f16_i4_result_6;
    end else if((opcodeReg == OP_SCALE)) begin
        s0_result_6 = scale_result_6;
    end
  end

  always @(*) begin
    s0_result_7 = 16'h0;
    if((opcodeReg == OP_ADD)) begin
        s0_result_7 = add_result_7;
    end else if((opcodeReg == OP_SUB)) begin
        s0_result_7 = sub_result_7;
    end else if((opcodeReg == OP_MUL)) begin
        s0_result_7 = mul_result_7;
    end else if((opcodeReg == OP_MAX)) begin
        s0_result_7 = max_result_7;
    end else if((opcodeReg == OP_MIN)) begin
        s0_result_7 = min_result_7;
    end else if((opcodeReg == OP_ABS)) begin
        s0_result_7 = {1'b0,a_lanes_7[14 : 0]};
    end else if((opcodeReg == OP_NEG)) begin
        s0_result_7 = {(! a_lanes_7[15]),a_lanes_7[14 : 0]};
    end else if((opcodeReg == OP_SELECT)) begin
        s0_result_7 = ((b_lanes_7 != 16'h0) ? a_lanes_7 : 16'h0);
    end else if((opcodeReg == OP_GATHER)) begin
        s0_result_7 = gather_result_7;
    end else if((opcodeReg == OP_SCATTER)) begin
        s0_result_7 = scatter_result_7;
    end else if((opcodeReg == OP_CLAMP)) begin
        s0_result_7 = clamp_result_7;
    end else if((opcodeReg == OP_CAST_I4_F)) begin
        s0_result_7 = cast_i4_f16_result_7;
    end else if((opcodeReg == OP_CAST_F_I4)) begin
        s0_result_7 = cast_f16_i4_result_7;
    end else if((opcodeReg == OP_SCALE)) begin
        s0_result_7 = scale_result_7;
    end
  end

  always @(*) begin
    io_done = 1'b0;
    case(state_1)
      State_IDLE : begin
      end
      State_S0 : begin
      end
      default : begin
        io_done = 1'b1;
      end
    endcase
  end

  assign io_busy = (state_1 != State_IDLE);
  always @(*) begin
    io_result = 128'h0;
    case(state_1)
      State_IDLE : begin
      end
      State_S0 : begin
      end
      default : begin
        io_result = {{{{{{_zz_io_result,_zz_io_result_1},(_zz_io_result_2 ? s1_result_4 : _zz_io_result_3)},(laneMaskReg[3] ? s1_result_3 : 16'h0)},(laneMaskReg[2] ? s1_result_2 : 16'h0)},(laneMaskReg[1] ? s1_result_1 : 16'h0)},(laneMaskReg[0] ? s1_result_0 : 16'h0)};
      end
    endcase
  end

  always @(posedge clk or posedge reset) begin
    if(reset) begin
      state_1 <= State_IDLE;
      opcodeReg <= 4'b0000;
      laneMaskReg <= 8'h0;
      inputAReg <= 128'h0;
      inputBReg <= 128'h0;
      s1_result_0 <= 16'h0;
      s1_result_1 <= 16'h0;
      s1_result_2 <= 16'h0;
      s1_result_3 <= 16'h0;
      s1_result_4 <= 16'h0;
      s1_result_5 <= 16'h0;
      s1_result_6 <= 16'h0;
      s1_result_7 <= 16'h0;
    end else begin
      case(state_1)
        State_IDLE : begin
          if(io_start) begin
            opcodeReg <= io_opcode;
            laneMaskReg <= io_lane_mask;
            inputAReg <= io_a_data;
            inputBReg <= io_b_data;
            state_1 <= State_S0;
          end
        end
        State_S0 : begin
          s1_result_0 <= s0_result_0;
          s1_result_1 <= s0_result_1;
          s1_result_2 <= s0_result_2;
          s1_result_3 <= s0_result_3;
          s1_result_4 <= s0_result_4;
          s1_result_5 <= s0_result_5;
          s1_result_6 <= s0_result_6;
          s1_result_7 <= s0_result_7;
          state_1 <= State_S1;
        end
        default : begin
          state_1 <= State_IDLE;
        end
      endcase
    end
  end


endmodule
