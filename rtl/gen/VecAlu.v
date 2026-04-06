// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : VecAlu
// Git hash  : 8ca1c9ed2fc6fcd70ae582b32452ee872ad2a9a9

`timescale 1ns/1ps

module VecAlu (
  input  wire          io_start,
  input  wire [3:0]    io_opcode,
  input  wire [7:0]    io_lane_mask,
  input  wire          io_input_fp32,
  input  wire          io_output_fp32,
  input  wire [127:0]  io_a_data,
  input  wire [127:0]  io_b_data,
  input  wire [127:0]  io_a_data_hi,
  input  wire [127:0]  io_b_data_hi,
  output reg           io_done,
  output wire          io_busy,
  output reg  [127:0]  io_result,
  output reg  [127:0]  io_result_hi,
  input  wire          clk,
  input  wire          reset
);
  localparam State_IDLE = 2'd0;
  localparam State_S0 = 2'd1;
  localparam State_S1 = 2'd2;

  wire       [7:0]    _zz__zz_a_fp32_0_1;
  wire       [7:0]    _zz__zz_b_fp32_0_1;
  wire       [7:0]    _zz__zz_a_fp32_1_1;
  wire       [7:0]    _zz__zz_b_fp32_1_1;
  wire       [7:0]    _zz__zz_a_fp32_2_1;
  wire       [7:0]    _zz__zz_b_fp32_2_1;
  wire       [7:0]    _zz__zz_a_fp32_3_1;
  wire       [7:0]    _zz__zz_b_fp32_3_1;
  wire       [7:0]    _zz__zz_a_fp32_4_1;
  wire       [7:0]    _zz__zz_b_fp32_4_1;
  wire       [7:0]    _zz__zz_a_fp32_5_1;
  wire       [7:0]    _zz__zz_b_fp32_5_1;
  wire       [7:0]    _zz__zz_a_fp32_6_1;
  wire       [7:0]    _zz__zz_b_fp32_6_1;
  wire       [7:0]    _zz__zz_a_fp32_7_1;
  wire       [7:0]    _zz__zz_b_fp32_7_1;
  reg        [15:0]   _zz_gather_result_0;
  reg        [15:0]   _zz_gather_result_1;
  reg        [15:0]   _zz_gather_result_2;
  reg        [15:0]   _zz_gather_result_3;
  reg        [15:0]   _zz_gather_result_4;
  reg        [15:0]   _zz_gather_result_5;
  reg        [15:0]   _zz_gather_result_6;
  reg        [15:0]   _zz_gather_result_7;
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
  wire       [4:0]    _zz__zz_scale_result_0;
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
  wire       [4:0]    _zz__zz_scale_result_1;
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
  wire       [4:0]    _zz__zz_scale_result_2;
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
  wire       [4:0]    _zz__zz_scale_result_3;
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
  wire       [4:0]    _zz__zz_scale_result_4;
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
  wire       [4:0]    _zz__zz_scale_result_5;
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
  wire       [4:0]    _zz__zz_scale_result_6;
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
  wire       [4:0]    _zz__zz_scale_result_7;
  wire       [4:0]    _zz_when_VecAlu_l205_32;
  wire       [4:0]    _zz_when_VecAlu_l205_33;
  wire       [9:0]    _zz_when_VecAlu_l205_34;
  wire       [9:0]    _zz_when_VecAlu_l205_35;
  wire       [4:0]    _zz_when_VecAlu_l205_36;
  wire       [4:0]    _zz_when_VecAlu_l205_37;
  wire       [9:0]    _zz_when_VecAlu_l205_38;
  wire       [9:0]    _zz_when_VecAlu_l205_39;
  wire                _zz_when_VecAlu_l205_40;
  wire                _zz_when_VecAlu_l205_41;
  wire                _zz_when_VecAlu_l205_42;
  wire                _zz_when_VecAlu_l205_43;
  wire       [4:0]    _zz_when_VecAlu_l207_32;
  wire       [4:0]    _zz_when_VecAlu_l207_33;
  wire       [9:0]    _zz_when_VecAlu_l207_34;
  wire       [9:0]    _zz_when_VecAlu_l207_35;
  wire       [4:0]    _zz_when_VecAlu_l207_36;
  wire       [4:0]    _zz_when_VecAlu_l207_37;
  wire       [9:0]    _zz_when_VecAlu_l207_38;
  wire       [9:0]    _zz_when_VecAlu_l207_39;
  wire                _zz_when_VecAlu_l207_40;
  wire                _zz_when_VecAlu_l207_41;
  wire                _zz_when_VecAlu_l207_42;
  wire                _zz_when_VecAlu_l207_43;
  wire       [4:0]    _zz_when_VecAlu_l205_1_1;
  wire       [4:0]    _zz_when_VecAlu_l205_1_2;
  wire       [9:0]    _zz_when_VecAlu_l205_1_3;
  wire       [9:0]    _zz_when_VecAlu_l205_1_4;
  wire       [4:0]    _zz_when_VecAlu_l205_1_5;
  wire       [4:0]    _zz_when_VecAlu_l205_1_6;
  wire       [9:0]    _zz_when_VecAlu_l205_1_7;
  wire       [9:0]    _zz_when_VecAlu_l205_1_8;
  wire                _zz_when_VecAlu_l205_1_9;
  wire                _zz_when_VecAlu_l205_1_10;
  wire                _zz_when_VecAlu_l205_1_11;
  wire                _zz_when_VecAlu_l205_1_12;
  wire       [4:0]    _zz_when_VecAlu_l207_1_1;
  wire       [4:0]    _zz_when_VecAlu_l207_1_2;
  wire       [9:0]    _zz_when_VecAlu_l207_1_3;
  wire       [9:0]    _zz_when_VecAlu_l207_1_4;
  wire       [4:0]    _zz_when_VecAlu_l207_1_5;
  wire       [4:0]    _zz_when_VecAlu_l207_1_6;
  wire       [9:0]    _zz_when_VecAlu_l207_1_7;
  wire       [9:0]    _zz_when_VecAlu_l207_1_8;
  wire                _zz_when_VecAlu_l207_1_9;
  wire                _zz_when_VecAlu_l207_1_10;
  wire                _zz_when_VecAlu_l207_1_11;
  wire                _zz_when_VecAlu_l207_1_12;
  wire       [4:0]    _zz_when_VecAlu_l205_2_1;
  wire       [4:0]    _zz_when_VecAlu_l205_2_2;
  wire       [9:0]    _zz_when_VecAlu_l205_2_3;
  wire       [9:0]    _zz_when_VecAlu_l205_2_4;
  wire       [4:0]    _zz_when_VecAlu_l205_2_5;
  wire       [4:0]    _zz_when_VecAlu_l205_2_6;
  wire       [9:0]    _zz_when_VecAlu_l205_2_7;
  wire       [9:0]    _zz_when_VecAlu_l205_2_8;
  wire                _zz_when_VecAlu_l205_2_9;
  wire                _zz_when_VecAlu_l205_2_10;
  wire                _zz_when_VecAlu_l205_2_11;
  wire                _zz_when_VecAlu_l205_2_12;
  wire       [4:0]    _zz_when_VecAlu_l207_2_1;
  wire       [4:0]    _zz_when_VecAlu_l207_2_2;
  wire       [9:0]    _zz_when_VecAlu_l207_2_3;
  wire       [9:0]    _zz_when_VecAlu_l207_2_4;
  wire       [4:0]    _zz_when_VecAlu_l207_2_5;
  wire       [4:0]    _zz_when_VecAlu_l207_2_6;
  wire       [9:0]    _zz_when_VecAlu_l207_2_7;
  wire       [9:0]    _zz_when_VecAlu_l207_2_8;
  wire                _zz_when_VecAlu_l207_2_9;
  wire                _zz_when_VecAlu_l207_2_10;
  wire                _zz_when_VecAlu_l207_2_11;
  wire                _zz_when_VecAlu_l207_2_12;
  wire       [4:0]    _zz_when_VecAlu_l205_3_1;
  wire       [4:0]    _zz_when_VecAlu_l205_3_2;
  wire       [9:0]    _zz_when_VecAlu_l205_3_3;
  wire       [9:0]    _zz_when_VecAlu_l205_3_4;
  wire       [4:0]    _zz_when_VecAlu_l205_3_5;
  wire       [4:0]    _zz_when_VecAlu_l205_3_6;
  wire       [9:0]    _zz_when_VecAlu_l205_3_7;
  wire       [9:0]    _zz_when_VecAlu_l205_3_8;
  wire                _zz_when_VecAlu_l205_3_9;
  wire                _zz_when_VecAlu_l205_3_10;
  wire                _zz_when_VecAlu_l205_3_11;
  wire                _zz_when_VecAlu_l205_3_12;
  wire       [4:0]    _zz_when_VecAlu_l207_3_1;
  wire       [4:0]    _zz_when_VecAlu_l207_3_2;
  wire       [9:0]    _zz_when_VecAlu_l207_3_3;
  wire       [9:0]    _zz_when_VecAlu_l207_3_4;
  wire       [4:0]    _zz_when_VecAlu_l207_3_5;
  wire       [4:0]    _zz_when_VecAlu_l207_3_6;
  wire       [9:0]    _zz_when_VecAlu_l207_3_7;
  wire       [9:0]    _zz_when_VecAlu_l207_3_8;
  wire                _zz_when_VecAlu_l207_3_9;
  wire                _zz_when_VecAlu_l207_3_10;
  wire                _zz_when_VecAlu_l207_3_11;
  wire                _zz_when_VecAlu_l207_3_12;
  wire       [4:0]    _zz_when_VecAlu_l205_4_1;
  wire       [4:0]    _zz_when_VecAlu_l205_4_2;
  wire       [9:0]    _zz_when_VecAlu_l205_4_3;
  wire       [9:0]    _zz_when_VecAlu_l205_4_4;
  wire       [4:0]    _zz_when_VecAlu_l205_4_5;
  wire       [4:0]    _zz_when_VecAlu_l205_4_6;
  wire       [9:0]    _zz_when_VecAlu_l205_4_7;
  wire       [9:0]    _zz_when_VecAlu_l205_4_8;
  wire                _zz_when_VecAlu_l205_4_9;
  wire                _zz_when_VecAlu_l205_4_10;
  wire                _zz_when_VecAlu_l205_4_11;
  wire                _zz_when_VecAlu_l205_4_12;
  wire       [4:0]    _zz_when_VecAlu_l207_4_1;
  wire       [4:0]    _zz_when_VecAlu_l207_4_2;
  wire       [9:0]    _zz_when_VecAlu_l207_4_3;
  wire       [9:0]    _zz_when_VecAlu_l207_4_4;
  wire       [4:0]    _zz_when_VecAlu_l207_4_5;
  wire       [4:0]    _zz_when_VecAlu_l207_4_6;
  wire       [9:0]    _zz_when_VecAlu_l207_4_7;
  wire       [9:0]    _zz_when_VecAlu_l207_4_8;
  wire                _zz_when_VecAlu_l207_4_9;
  wire                _zz_when_VecAlu_l207_4_10;
  wire                _zz_when_VecAlu_l207_4_11;
  wire                _zz_when_VecAlu_l207_4_12;
  wire       [4:0]    _zz_when_VecAlu_l205_5_1;
  wire       [4:0]    _zz_when_VecAlu_l205_5_2;
  wire       [9:0]    _zz_when_VecAlu_l205_5_3;
  wire       [9:0]    _zz_when_VecAlu_l205_5_4;
  wire       [4:0]    _zz_when_VecAlu_l205_5_5;
  wire       [4:0]    _zz_when_VecAlu_l205_5_6;
  wire       [9:0]    _zz_when_VecAlu_l205_5_7;
  wire       [9:0]    _zz_when_VecAlu_l205_5_8;
  wire                _zz_when_VecAlu_l205_5_9;
  wire                _zz_when_VecAlu_l205_5_10;
  wire                _zz_when_VecAlu_l205_5_11;
  wire                _zz_when_VecAlu_l205_5_12;
  wire       [4:0]    _zz_when_VecAlu_l207_5_1;
  wire       [4:0]    _zz_when_VecAlu_l207_5_2;
  wire       [9:0]    _zz_when_VecAlu_l207_5_3;
  wire       [9:0]    _zz_when_VecAlu_l207_5_4;
  wire       [4:0]    _zz_when_VecAlu_l207_5_5;
  wire       [4:0]    _zz_when_VecAlu_l207_5_6;
  wire       [9:0]    _zz_when_VecAlu_l207_5_7;
  wire       [9:0]    _zz_when_VecAlu_l207_5_8;
  wire                _zz_when_VecAlu_l207_5_9;
  wire                _zz_when_VecAlu_l207_5_10;
  wire                _zz_when_VecAlu_l207_5_11;
  wire                _zz_when_VecAlu_l207_5_12;
  wire       [4:0]    _zz_when_VecAlu_l205_6_1;
  wire       [4:0]    _zz_when_VecAlu_l205_6_2;
  wire       [9:0]    _zz_when_VecAlu_l205_6_3;
  wire       [9:0]    _zz_when_VecAlu_l205_6_4;
  wire       [4:0]    _zz_when_VecAlu_l205_6_5;
  wire       [4:0]    _zz_when_VecAlu_l205_6_6;
  wire       [9:0]    _zz_when_VecAlu_l205_6_7;
  wire       [9:0]    _zz_when_VecAlu_l205_6_8;
  wire                _zz_when_VecAlu_l205_6_9;
  wire                _zz_when_VecAlu_l205_6_10;
  wire                _zz_when_VecAlu_l205_6_11;
  wire                _zz_when_VecAlu_l205_6_12;
  wire       [4:0]    _zz_when_VecAlu_l207_6_1;
  wire       [4:0]    _zz_when_VecAlu_l207_6_2;
  wire       [9:0]    _zz_when_VecAlu_l207_6_3;
  wire       [9:0]    _zz_when_VecAlu_l207_6_4;
  wire       [4:0]    _zz_when_VecAlu_l207_6_5;
  wire       [4:0]    _zz_when_VecAlu_l207_6_6;
  wire       [9:0]    _zz_when_VecAlu_l207_6_7;
  wire       [9:0]    _zz_when_VecAlu_l207_6_8;
  wire                _zz_when_VecAlu_l207_6_9;
  wire                _zz_when_VecAlu_l207_6_10;
  wire                _zz_when_VecAlu_l207_6_11;
  wire                _zz_when_VecAlu_l207_6_12;
  wire       [4:0]    _zz_when_VecAlu_l205_7_1;
  wire       [4:0]    _zz_when_VecAlu_l205_7_2;
  wire       [9:0]    _zz_when_VecAlu_l205_7_3;
  wire       [9:0]    _zz_when_VecAlu_l205_7_4;
  wire       [4:0]    _zz_when_VecAlu_l205_7_5;
  wire       [4:0]    _zz_when_VecAlu_l205_7_6;
  wire       [9:0]    _zz_when_VecAlu_l205_7_7;
  wire       [9:0]    _zz_when_VecAlu_l205_7_8;
  wire                _zz_when_VecAlu_l205_7_9;
  wire                _zz_when_VecAlu_l205_7_10;
  wire                _zz_when_VecAlu_l205_7_11;
  wire                _zz_when_VecAlu_l205_7_12;
  wire       [4:0]    _zz_when_VecAlu_l207_7_1;
  wire       [4:0]    _zz_when_VecAlu_l207_7_2;
  wire       [9:0]    _zz_when_VecAlu_l207_7_3;
  wire       [9:0]    _zz_when_VecAlu_l207_7_4;
  wire       [4:0]    _zz_when_VecAlu_l207_7_5;
  wire       [4:0]    _zz_when_VecAlu_l207_7_6;
  wire       [9:0]    _zz_when_VecAlu_l207_7_7;
  wire       [9:0]    _zz_when_VecAlu_l207_7_8;
  wire                _zz_when_VecAlu_l207_7_9;
  wire                _zz_when_VecAlu_l207_7_10;
  wire                _zz_when_VecAlu_l207_7_11;
  wire                _zz_when_VecAlu_l207_7_12;
  wire       [3:0]    _zz_switch_VecAlu_l247;
  wire       [3:0]    _zz_switch_VecAlu_l247_1;
  wire       [3:0]    _zz_switch_VecAlu_l247_2;
  wire       [3:0]    _zz_switch_VecAlu_l247_3;
  wire       [3:0]    _zz_switch_VecAlu_l247_4;
  wire       [3:0]    _zz_switch_VecAlu_l247_5;
  wire       [3:0]    _zz_switch_VecAlu_l247_6;
  wire       [3:0]    _zz_switch_VecAlu_l247_7;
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
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_2_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_2_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_2_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_1_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_1_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_1_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l308_8;
  wire       [4:0]    _zz__zz_add_result_0;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_5;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_5_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_5_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_5_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_3_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_3_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_3_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_1_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_1_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_1_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_1_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_1_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_1_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_1_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_1_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l308_1_9;
  wire       [4:0]    _zz__zz_sub_result_0;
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
  wire       [4:0]    _zz__zz_mul_result_0;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_8;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_8_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_8_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_8_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_5_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_5_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_5_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_2_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_2_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_2_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_2_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_2_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_2_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_2_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_2_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l308_2_9;
  wire       [4:0]    _zz__zz_add_result_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_11;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_11_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_11_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_11_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_7_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_7_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_7_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_3_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_3_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_3_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_3_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_3_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_3_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_3_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_3_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l308_3_9;
  wire       [4:0]    _zz__zz_sub_result_1;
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
  wire       [4:0]    _zz__zz_mul_result_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_14;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_14_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_14_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_14_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_9_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_9_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_9_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_4_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_4_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_4_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_4_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_4_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_4_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_4_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_4_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l308_4_9;
  wire       [4:0]    _zz__zz_add_result_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_17;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_17_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_17_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_17_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_11;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_11_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_11_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_11_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_5_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_5_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_5_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_5_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_5_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_5_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_5_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_5_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l308_5_9;
  wire       [4:0]    _zz__zz_sub_result_2;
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
  wire       [4:0]    _zz__zz_mul_result_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_20;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_20_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_20_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_20_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_13_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_13_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_13_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_6_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_6_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_6_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_6_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_6_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_6_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_6_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_6_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l308_6_9;
  wire       [4:0]    _zz__zz_add_result_3;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_23;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_23_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_23_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_23_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_15;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_15_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_15_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_15_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_7_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_7_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_7_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_7_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_7_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_7_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_7_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_7_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l308_7_9;
  wire       [4:0]    _zz__zz_sub_result_3;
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
  wire       [4:0]    _zz__zz_mul_result_3;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_26;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_26_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_26_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_26_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_17;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_17_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_17_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_17_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_8_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_8_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_8_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_8_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_8_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_8_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_8_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_8_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l308_8_9;
  wire       [4:0]    _zz__zz_add_result_4;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_29;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_29_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_29_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_29_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_19;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_19_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_19_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_19_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_9_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_9_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_9_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_9_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_9_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_9_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_9_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l308_9_8;
  wire       [4:0]    _zz__zz_sub_result_4;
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
  wire       [4:0]    _zz__zz_mul_result_4;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_32;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_32_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_32_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_32_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_21;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_21_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_21_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_21_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_10_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_10_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_10_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_10_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_10_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_10_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_10_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l308_10_8;
  wire       [4:0]    _zz__zz_add_result_5;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_35;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_35_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_35_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_35_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_23;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_23_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_23_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_23_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_11;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_11_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_11_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_11_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_11_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_11_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_11_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_11_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l308_11_8;
  wire       [4:0]    _zz__zz_sub_result_5;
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
  wire       [4:0]    _zz__zz_mul_result_5;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_38;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_38_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_38_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_38_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_25;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_25_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_25_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_25_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_12_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_12_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_12_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_12_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_12_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_12_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_12_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l308_12_8;
  wire       [4:0]    _zz__zz_add_result_6;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_41;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_41_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_41_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_41_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_27;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_27_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_27_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_27_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_13_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_13_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_13_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_13_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_13_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_13_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_13_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l308_13_8;
  wire       [4:0]    _zz__zz_sub_result_6;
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
  wire       [4:0]    _zz__zz_mul_result_6;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_44;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_44_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_44_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_44_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_29;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_29_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_29_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_29_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_14;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_14_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_14_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_14_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_14_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_14_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_14_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_14_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l308_14_8;
  wire       [4:0]    _zz__zz_add_result_7;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_47;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_47_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_47_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_47_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_31;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_31_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_31_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_31_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_15;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_15_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_15_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_15_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_15_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_15_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_15_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_15_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l308_15_8;
  wire       [4:0]    _zz__zz_sub_result_7;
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
  wire       [4:0]    _zz__zz_mul_result_7;
  wire       [4:0]    _zz_max_result_0_4;
  wire       [4:0]    _zz_max_result_0_5;
  wire       [9:0]    _zz_max_result_0_6;
  wire       [9:0]    _zz_max_result_0_7;
  wire       [4:0]    _zz_max_result_0_8;
  wire       [4:0]    _zz_max_result_0_9;
  wire       [9:0]    _zz_max_result_0_10;
  wire       [9:0]    _zz_max_result_0_11;
  wire                _zz_max_result_0_12;
  wire                _zz_max_result_0_13;
  wire                _zz_max_result_0_14;
  wire                _zz_max_result_0_15;
  wire       [4:0]    _zz_min_result_0_4;
  wire       [4:0]    _zz_min_result_0_5;
  wire       [9:0]    _zz_min_result_0_6;
  wire       [9:0]    _zz_min_result_0_7;
  wire       [4:0]    _zz_min_result_0_8;
  wire       [4:0]    _zz_min_result_0_9;
  wire       [9:0]    _zz_min_result_0_10;
  wire       [9:0]    _zz_min_result_0_11;
  wire                _zz_min_result_0_12;
  wire                _zz_min_result_0_13;
  wire                _zz_min_result_0_14;
  wire                _zz_min_result_0_15;
  wire       [4:0]    _zz_max_result_1_4;
  wire       [4:0]    _zz_max_result_1_5;
  wire       [9:0]    _zz_max_result_1_6;
  wire       [9:0]    _zz_max_result_1_7;
  wire       [4:0]    _zz_max_result_1_8;
  wire       [4:0]    _zz_max_result_1_9;
  wire       [9:0]    _zz_max_result_1_10;
  wire       [9:0]    _zz_max_result_1_11;
  wire                _zz_max_result_1_12;
  wire                _zz_max_result_1_13;
  wire                _zz_max_result_1_14;
  wire                _zz_max_result_1_15;
  wire       [4:0]    _zz_min_result_1_4;
  wire       [4:0]    _zz_min_result_1_5;
  wire       [9:0]    _zz_min_result_1_6;
  wire       [9:0]    _zz_min_result_1_7;
  wire       [4:0]    _zz_min_result_1_8;
  wire       [4:0]    _zz_min_result_1_9;
  wire       [9:0]    _zz_min_result_1_10;
  wire       [9:0]    _zz_min_result_1_11;
  wire                _zz_min_result_1_12;
  wire                _zz_min_result_1_13;
  wire                _zz_min_result_1_14;
  wire                _zz_min_result_1_15;
  wire       [4:0]    _zz_max_result_2_4;
  wire       [4:0]    _zz_max_result_2_5;
  wire       [9:0]    _zz_max_result_2_6;
  wire       [9:0]    _zz_max_result_2_7;
  wire       [4:0]    _zz_max_result_2_8;
  wire       [4:0]    _zz_max_result_2_9;
  wire       [9:0]    _zz_max_result_2_10;
  wire       [9:0]    _zz_max_result_2_11;
  wire                _zz_max_result_2_12;
  wire                _zz_max_result_2_13;
  wire                _zz_max_result_2_14;
  wire                _zz_max_result_2_15;
  wire       [4:0]    _zz_min_result_2_4;
  wire       [4:0]    _zz_min_result_2_5;
  wire       [9:0]    _zz_min_result_2_6;
  wire       [9:0]    _zz_min_result_2_7;
  wire       [4:0]    _zz_min_result_2_8;
  wire       [4:0]    _zz_min_result_2_9;
  wire       [9:0]    _zz_min_result_2_10;
  wire       [9:0]    _zz_min_result_2_11;
  wire                _zz_min_result_2_12;
  wire                _zz_min_result_2_13;
  wire                _zz_min_result_2_14;
  wire                _zz_min_result_2_15;
  wire       [4:0]    _zz_max_result_3_4;
  wire       [4:0]    _zz_max_result_3_5;
  wire       [9:0]    _zz_max_result_3_6;
  wire       [9:0]    _zz_max_result_3_7;
  wire       [4:0]    _zz_max_result_3_8;
  wire       [4:0]    _zz_max_result_3_9;
  wire       [9:0]    _zz_max_result_3_10;
  wire       [9:0]    _zz_max_result_3_11;
  wire                _zz_max_result_3_12;
  wire                _zz_max_result_3_13;
  wire                _zz_max_result_3_14;
  wire                _zz_max_result_3_15;
  wire       [4:0]    _zz_min_result_3_4;
  wire       [4:0]    _zz_min_result_3_5;
  wire       [9:0]    _zz_min_result_3_6;
  wire       [9:0]    _zz_min_result_3_7;
  wire       [4:0]    _zz_min_result_3_8;
  wire       [4:0]    _zz_min_result_3_9;
  wire       [9:0]    _zz_min_result_3_10;
  wire       [9:0]    _zz_min_result_3_11;
  wire                _zz_min_result_3_12;
  wire                _zz_min_result_3_13;
  wire                _zz_min_result_3_14;
  wire                _zz_min_result_3_15;
  wire       [4:0]    _zz_max_result_4_4;
  wire       [4:0]    _zz_max_result_4_5;
  wire       [9:0]    _zz_max_result_4_6;
  wire       [9:0]    _zz_max_result_4_7;
  wire       [4:0]    _zz_max_result_4_8;
  wire       [4:0]    _zz_max_result_4_9;
  wire       [9:0]    _zz_max_result_4_10;
  wire       [9:0]    _zz_max_result_4_11;
  wire                _zz_max_result_4_12;
  wire                _zz_max_result_4_13;
  wire                _zz_max_result_4_14;
  wire                _zz_max_result_4_15;
  wire       [4:0]    _zz_min_result_4_4;
  wire       [4:0]    _zz_min_result_4_5;
  wire       [9:0]    _zz_min_result_4_6;
  wire       [9:0]    _zz_min_result_4_7;
  wire       [4:0]    _zz_min_result_4_8;
  wire       [4:0]    _zz_min_result_4_9;
  wire       [9:0]    _zz_min_result_4_10;
  wire       [9:0]    _zz_min_result_4_11;
  wire                _zz_min_result_4_12;
  wire                _zz_min_result_4_13;
  wire                _zz_min_result_4_14;
  wire                _zz_min_result_4_15;
  wire       [4:0]    _zz_max_result_5_4;
  wire       [4:0]    _zz_max_result_5_5;
  wire       [9:0]    _zz_max_result_5_6;
  wire       [9:0]    _zz_max_result_5_7;
  wire       [4:0]    _zz_max_result_5_8;
  wire       [4:0]    _zz_max_result_5_9;
  wire       [9:0]    _zz_max_result_5_10;
  wire       [9:0]    _zz_max_result_5_11;
  wire                _zz_max_result_5_12;
  wire                _zz_max_result_5_13;
  wire                _zz_max_result_5_14;
  wire                _zz_max_result_5_15;
  wire       [4:0]    _zz_min_result_5_4;
  wire       [4:0]    _zz_min_result_5_5;
  wire       [9:0]    _zz_min_result_5_6;
  wire       [9:0]    _zz_min_result_5_7;
  wire       [4:0]    _zz_min_result_5_8;
  wire       [4:0]    _zz_min_result_5_9;
  wire       [9:0]    _zz_min_result_5_10;
  wire       [9:0]    _zz_min_result_5_11;
  wire                _zz_min_result_5_12;
  wire                _zz_min_result_5_13;
  wire                _zz_min_result_5_14;
  wire                _zz_min_result_5_15;
  wire       [4:0]    _zz_max_result_6_4;
  wire       [4:0]    _zz_max_result_6_5;
  wire       [9:0]    _zz_max_result_6_6;
  wire       [9:0]    _zz_max_result_6_7;
  wire       [4:0]    _zz_max_result_6_8;
  wire       [4:0]    _zz_max_result_6_9;
  wire       [9:0]    _zz_max_result_6_10;
  wire       [9:0]    _zz_max_result_6_11;
  wire                _zz_max_result_6_12;
  wire                _zz_max_result_6_13;
  wire                _zz_max_result_6_14;
  wire                _zz_max_result_6_15;
  wire       [4:0]    _zz_min_result_6_4;
  wire       [4:0]    _zz_min_result_6_5;
  wire       [9:0]    _zz_min_result_6_6;
  wire       [9:0]    _zz_min_result_6_7;
  wire       [4:0]    _zz_min_result_6_8;
  wire       [4:0]    _zz_min_result_6_9;
  wire       [9:0]    _zz_min_result_6_10;
  wire       [9:0]    _zz_min_result_6_11;
  wire                _zz_min_result_6_12;
  wire                _zz_min_result_6_13;
  wire                _zz_min_result_6_14;
  wire                _zz_min_result_6_15;
  wire       [4:0]    _zz_max_result_7_4;
  wire       [4:0]    _zz_max_result_7_5;
  wire       [9:0]    _zz_max_result_7_6;
  wire       [9:0]    _zz_max_result_7_7;
  wire       [4:0]    _zz_max_result_7_8;
  wire       [4:0]    _zz_max_result_7_9;
  wire       [9:0]    _zz_max_result_7_10;
  wire       [9:0]    _zz_max_result_7_11;
  wire                _zz_max_result_7_12;
  wire                _zz_max_result_7_13;
  wire                _zz_max_result_7_14;
  wire                _zz_max_result_7_15;
  wire       [4:0]    _zz_min_result_7_4;
  wire       [4:0]    _zz_min_result_7_5;
  wire       [9:0]    _zz_min_result_7_6;
  wire       [9:0]    _zz_min_result_7_7;
  wire       [4:0]    _zz_min_result_7_8;
  wire       [4:0]    _zz_min_result_7_9;
  wire       [9:0]    _zz_min_result_7_10;
  wire       [9:0]    _zz_min_result_7_11;
  wire                _zz_min_result_7_12;
  wire                _zz_min_result_7_13;
  wire                _zz_min_result_7_14;
  wire                _zz_min_result_7_15;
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
  wire       [7:0]    _zz__zz_fp32_add_r_0;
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
  wire       [7:0]    _zz__zz_fp32_sub_r_0;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_2;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_2_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l776_2_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_8;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_10;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_11;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_13;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_14;
  wire       [7:0]    _zz__zz_fp32_mul_r_0;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_5_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l776_5_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_1_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_1_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_1_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_1_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_1_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_1_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_1_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_1_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_1_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_1_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_1_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_1_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_1_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_1_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_1_15;
  wire       [7:0]    _zz__zz_fp32_scale_r_0;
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
  wire       [7:0]    _zz__zz_fp32_add_r_1;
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
  wire       [7:0]    _zz__zz_fp32_sub_r_1;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_8;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_8_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l776_8_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_2_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_2_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_2_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_2_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_2_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_2_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_2_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_2_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_2_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_2_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_2_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_2_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_2_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_2_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_2_15;
  wire       [7:0]    _zz__zz_fp32_mul_r_1;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_11;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_11_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l776_11_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_3_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_3_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_3_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_3_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_3_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_3_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_3_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_3_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_3_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_3_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_3_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_3_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_3_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_3_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_3_15;
  wire       [7:0]    _zz__zz_fp32_scale_r_1;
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
  wire       [7:0]    _zz__zz_fp32_add_r_2;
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
  wire       [7:0]    _zz__zz_fp32_sub_r_2;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_14;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_14_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l776_14_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_4_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_4_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_4_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_4_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_4_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_4_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_4_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_4_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_4_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_4_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_4_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_4_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_4_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_4_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_4_15;
  wire       [7:0]    _zz__zz_fp32_mul_r_2;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_17;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_17_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l776_17_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_5_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_5_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_5_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_5_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_5_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_5_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_5_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_5_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_5_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_5_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_5_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_5_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_5_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_5_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_5_15;
  wire       [7:0]    _zz__zz_fp32_scale_r_2;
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
  wire       [7:0]    _zz__zz_fp32_add_r_3;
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
  wire       [7:0]    _zz__zz_fp32_sub_r_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_20;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_20_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l776_20_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_6_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_6_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_6_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_6_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_6_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_6_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_6_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_6_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_6_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_6_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_6_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_6_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_6_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_6_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_6_15;
  wire       [7:0]    _zz__zz_fp32_mul_r_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_23;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_23_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l776_23_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_7_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_7_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_7_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_7_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_7_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_7_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_7_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_7_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_7_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_7_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_7_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_7_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_7_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_7_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_7_15;
  wire       [7:0]    _zz__zz_fp32_scale_r_3;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_26;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_26_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_26_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_26_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_93;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_93_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_93_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_94;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_94_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_94_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_97;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_97_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_97_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_98;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_98_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_98_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_98_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_98_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_98_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_98_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_98_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_98_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_16;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_16_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_16_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_16_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_17;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l626_17_1;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_17_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l626_17_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_8_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_8_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_8_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_8_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_8_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_8_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_8_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_8_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l632_8_9;
  wire       [7:0]    _zz__zz_fp32_add_r_4;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_29;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_29_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_29_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_29_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_104;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_104_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_104_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_105;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_105_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_105_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_108;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_108_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_108_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_109;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_109_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_109_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_109_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_109_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_109_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_109_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_109_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_109_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_18;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_18_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_18_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_18_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_19;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l626_19_1;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_19_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l626_19_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_9_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_9_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_9_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_9_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_9_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_9_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_9_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l632_9_8;
  wire       [7:0]    _zz__zz_fp32_sub_r_4;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_26;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_26_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l776_26_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_8_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_8_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_8_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_8_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_8_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_8_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_8_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_8_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_8_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_8_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_8_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_8_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_8_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_8_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_8_15;
  wire       [7:0]    _zz__zz_fp32_mul_r_4;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_29;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_29_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l776_29_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_9_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_9_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_9_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_9_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_9_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_9_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_9_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_9_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_9_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_9_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_9_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_9_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_9_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_9_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_9_15;
  wire       [7:0]    _zz__zz_fp32_scale_r_4;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_32;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_32_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_32_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_32_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_115;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_115_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_115_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_116;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_116_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_116_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_119;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_119_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_119_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_120;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_120_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_120_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_120_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_120_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_120_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_120_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_120_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_120_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_20;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_20_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_20_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_20_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_21;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l626_21_1;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_21_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l626_21_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_10_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_10_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_10_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_10_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_10_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_10_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l632_10_8;
  wire       [7:0]    _zz__zz_fp32_add_r_5;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_35;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_35_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_35_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_35_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_126;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_126_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_126_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_127;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_127_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_127_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_130;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_130_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_130_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_131;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_131_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_131_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_131_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_131_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_131_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_131_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_131_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_131_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_22;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_22_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_22_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_22_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_23;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l626_23_1;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_23_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l626_23_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_11;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_11_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_11_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_11_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_11_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_11_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_11_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_11_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l632_11_8;
  wire       [7:0]    _zz__zz_fp32_sub_r_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_32;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_32_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l776_32_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_10_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_10_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_10_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_10_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_10_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_10_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_10_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_10_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_10_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_10_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_10_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_10_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_10_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_10_15;
  wire       [7:0]    _zz__zz_fp32_mul_r_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_35;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_35_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l776_35_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_11_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_11_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_11_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_11_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_11_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_11_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_11_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_11_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_11_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_11_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_11_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_11_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_11_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_11_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_11_15;
  wire       [7:0]    _zz__zz_fp32_scale_r_5;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_38;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_38_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_38_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_38_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_137;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_137_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_137_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_138;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_138_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_138_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_141;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_141_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_141_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_142;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_142_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_142_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_142_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_142_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_142_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_142_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_142_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_142_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_24;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_24_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_24_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_24_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_25;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l626_25_1;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_25_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l626_25_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_12_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_12_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_12_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_12_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_12_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_12_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_12_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l632_12_8;
  wire       [7:0]    _zz__zz_fp32_add_r_6;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_41;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_41_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_41_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_41_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_148;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_148_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_148_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_149;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_149_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_149_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_152;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_152_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_152_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_153;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_153_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_153_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_153_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_153_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_153_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_153_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_153_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_153_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_26;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_26_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_26_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_26_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_27;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l626_27_1;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_27_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l626_27_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_13_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_13_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_13_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_13_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_13_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_13_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_13_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l632_13_8;
  wire       [7:0]    _zz__zz_fp32_sub_r_6;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_38;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_38_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l776_38_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_12_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_12_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_12_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_12_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_12_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_12_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_12_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_12_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_12_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_12_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_12_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_12_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_12_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_12_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_12_15;
  wire       [7:0]    _zz__zz_fp32_mul_r_6;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_41;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_41_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l776_41_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_13_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_13_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_13_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_13_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_13_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_13_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_13_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_13_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_13_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_13_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_13_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_13_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_13_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_13_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_13_15;
  wire       [7:0]    _zz__zz_fp32_scale_r_6;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_44;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_44_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_44_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_44_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_159;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_159_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_159_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_160;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_160_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_160_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_163;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_163_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_163_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_164;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_164_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_164_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_164_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_164_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_164_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_164_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_164_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_164_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_28;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_28_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_28_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_28_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_29;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l626_29_1;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_29_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l626_29_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_14;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_14_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_14_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_14_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_14_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_14_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_14_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_14_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l632_14_8;
  wire       [7:0]    _zz__zz_fp32_add_r_7;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_47;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_47_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_47_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l579_47_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_170;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_170_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_170_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_171;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_171_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_171_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_174;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_174_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l609_174_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_175;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_175_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_175_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_175_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_175_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l609_175_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_175_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_175_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l609_175_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_30;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_30_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l626_30_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l626_30_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_31;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l626_31_1;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l626_31_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l626_31_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_15;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_15_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_15_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_15_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_15_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_15_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_15_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_15_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l632_15_8;
  wire       [7:0]    _zz__zz_fp32_sub_r_7;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_44;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_44_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l776_44_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_14_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_14_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_14_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_14_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_14_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_14_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_14_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_14_8;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_14_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_14_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_14_11;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_14_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_14_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_14_14;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_14_15;
  wire       [7:0]    _zz__zz_fp32_mul_r_7;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_47;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_47_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l776_47_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_15;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_15_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_15_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_15_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_15_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_15_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_15_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_15_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l779_15_8;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_15_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_15_10;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_15_11;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_15_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l779_15_13;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l779_15_14;
  wire       [7:0]    _zz__zz_fp32_scale_r_7;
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
  wire       [4:0]    _zz__zz_io_result;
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
  wire       [4:0]    _zz__zz_io_result_3;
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
  wire       [4:0]    _zz__zz_io_result_6;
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
  wire       [4:0]    _zz__zz_io_result_9;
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
  wire       [4:0]    _zz__zz_io_result_12;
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
  wire       [4:0]    _zz__zz_io_result_15;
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
  wire       [4:0]    _zz__zz_io_result_18;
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
  wire       [4:0]    _zz__zz_io_result_21;
  wire       [31:0]   _zz_io_result_24;
  wire       [15:0]   _zz_io_result_25;
  wire                _zz_io_result_26;
  wire       [15:0]   _zz_io_result_27;
  wire       [15:0]   _zz_io_result_28;
  wire       [15:0]   _zz_io_result_29;
  wire                _zz_io_result_30;
  wire       [15:0]   _zz_io_result_31;
  reg        [1:0]    state_1;
  reg        [3:0]    opcodeReg;
  reg        [7:0]    laneMaskReg;
  reg        [127:0]  inputAReg;
  reg        [127:0]  inputBReg;
  reg                 inputFp32Reg;
  reg                 outputFp32Reg;
  reg        [127:0]  inputAHiReg;
  reg        [127:0]  inputBHiReg;
  reg        [15:0]   s1_result_0;
  reg        [15:0]   s1_result_1;
  reg        [15:0]   s1_result_2;
  reg        [15:0]   s1_result_3;
  reg        [15:0]   s1_result_4;
  reg        [15:0]   s1_result_5;
  reg        [15:0]   s1_result_6;
  reg        [15:0]   s1_result_7;
  reg        [31:0]   s1_fp32_result_0;
  reg        [31:0]   s1_fp32_result_1;
  reg        [31:0]   s1_fp32_result_2;
  reg        [31:0]   s1_fp32_result_3;
  reg        [31:0]   s1_fp32_result_4;
  reg        [31:0]   s1_fp32_result_5;
  reg        [31:0]   s1_fp32_result_6;
  reg        [31:0]   s1_fp32_result_7;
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
  reg        [31:0]   a_fp32_0;
  reg        [31:0]   a_fp32_1;
  reg        [31:0]   a_fp32_2;
  reg        [31:0]   a_fp32_3;
  reg        [31:0]   a_fp32_4;
  reg        [31:0]   a_fp32_5;
  reg        [31:0]   a_fp32_6;
  reg        [31:0]   a_fp32_7;
  reg        [31:0]   b_fp32_0;
  reg        [31:0]   b_fp32_1;
  reg        [31:0]   b_fp32_2;
  reg        [31:0]   b_fp32_3;
  reg        [31:0]   b_fp32_4;
  reg        [31:0]   b_fp32_5;
  reg        [31:0]   b_fp32_6;
  reg        [31:0]   b_fp32_7;
  wire       [15:0]   _zz_a_fp32_0;
  wire       [4:0]    _zz_when_Fp16Ops_l473;
  reg        [7:0]    _zz_a_fp32_0_1;
  wire                when_Fp16Ops_l473;
  wire                when_Fp16Ops_l475;
  wire       [15:0]   _zz_b_fp32_0;
  wire       [4:0]    _zz_when_Fp16Ops_l473_1;
  reg        [7:0]    _zz_b_fp32_0_1;
  wire                when_Fp16Ops_l473_1;
  wire                when_Fp16Ops_l475_1;
  wire       [15:0]   _zz_a_fp32_1;
  wire       [4:0]    _zz_when_Fp16Ops_l473_2;
  reg        [7:0]    _zz_a_fp32_1_1;
  wire                when_Fp16Ops_l473_2;
  wire                when_Fp16Ops_l475_2;
  wire       [15:0]   _zz_b_fp32_1;
  wire       [4:0]    _zz_when_Fp16Ops_l473_3;
  reg        [7:0]    _zz_b_fp32_1_1;
  wire                when_Fp16Ops_l473_3;
  wire                when_Fp16Ops_l475_3;
  wire       [15:0]   _zz_a_fp32_2;
  wire       [4:0]    _zz_when_Fp16Ops_l473_4;
  reg        [7:0]    _zz_a_fp32_2_1;
  wire                when_Fp16Ops_l473_4;
  wire                when_Fp16Ops_l475_4;
  wire       [15:0]   _zz_b_fp32_2;
  wire       [4:0]    _zz_when_Fp16Ops_l473_5;
  reg        [7:0]    _zz_b_fp32_2_1;
  wire                when_Fp16Ops_l473_5;
  wire                when_Fp16Ops_l475_5;
  wire       [15:0]   _zz_a_fp32_3;
  wire       [4:0]    _zz_when_Fp16Ops_l473_6;
  reg        [7:0]    _zz_a_fp32_3_1;
  wire                when_Fp16Ops_l473_6;
  wire                when_Fp16Ops_l475_6;
  wire       [15:0]   _zz_b_fp32_3;
  wire       [4:0]    _zz_when_Fp16Ops_l473_7;
  reg        [7:0]    _zz_b_fp32_3_1;
  wire                when_Fp16Ops_l473_7;
  wire                when_Fp16Ops_l475_7;
  wire       [15:0]   _zz_a_fp32_4;
  wire       [4:0]    _zz_when_Fp16Ops_l473_8;
  reg        [7:0]    _zz_a_fp32_4_1;
  wire                when_Fp16Ops_l473_8;
  wire                when_Fp16Ops_l475_8;
  wire       [15:0]   _zz_b_fp32_4;
  wire       [4:0]    _zz_when_Fp16Ops_l473_9;
  reg        [7:0]    _zz_b_fp32_4_1;
  wire                when_Fp16Ops_l473_9;
  wire                when_Fp16Ops_l475_9;
  wire       [15:0]   _zz_a_fp32_5;
  wire       [4:0]    _zz_when_Fp16Ops_l473_10;
  reg        [7:0]    _zz_a_fp32_5_1;
  wire                when_Fp16Ops_l473_10;
  wire                when_Fp16Ops_l475_10;
  wire       [15:0]   _zz_b_fp32_5;
  wire       [4:0]    _zz_when_Fp16Ops_l473_11;
  reg        [7:0]    _zz_b_fp32_5_1;
  wire                when_Fp16Ops_l473_11;
  wire                when_Fp16Ops_l475_11;
  wire       [15:0]   _zz_a_fp32_6;
  wire       [4:0]    _zz_when_Fp16Ops_l473_12;
  reg        [7:0]    _zz_a_fp32_6_1;
  wire                when_Fp16Ops_l473_12;
  wire                when_Fp16Ops_l475_12;
  wire       [15:0]   _zz_b_fp32_6;
  wire       [4:0]    _zz_when_Fp16Ops_l473_13;
  reg        [7:0]    _zz_b_fp32_6_1;
  wire                when_Fp16Ops_l473_13;
  wire                when_Fp16Ops_l475_13;
  wire       [15:0]   _zz_a_fp32_7;
  wire       [4:0]    _zz_when_Fp16Ops_l473_14;
  reg        [7:0]    _zz_a_fp32_7_1;
  wire                when_Fp16Ops_l473_14;
  wire                when_Fp16Ops_l475_14;
  wire       [15:0]   _zz_b_fp32_7;
  wire       [4:0]    _zz_when_Fp16Ops_l473_15;
  reg        [7:0]    _zz_b_fp32_7_1;
  wire                when_Fp16Ops_l473_15;
  wire                when_Fp16Ops_l475_15;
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
  wire       [14:0]   _zz_when_VecAlu_l147;
  wire                when_VecAlu_l145;
  wire                when_VecAlu_l147;
  wire                when_VecAlu_l148;
  wire                when_VecAlu_l149;
  wire                when_VecAlu_l150;
  wire                when_VecAlu_l151;
  wire                when_VecAlu_l152;
  wire                when_VecAlu_l153;
  reg        [2:0]    _zz_b_indices_1;
  wire       [14:0]   _zz_when_VecAlu_l147_1;
  wire                when_VecAlu_l145_1;
  wire                when_VecAlu_l147_1;
  wire                when_VecAlu_l148_1;
  wire                when_VecAlu_l149_1;
  wire                when_VecAlu_l150_1;
  wire                when_VecAlu_l151_1;
  wire                when_VecAlu_l152_1;
  wire                when_VecAlu_l153_1;
  reg        [2:0]    _zz_b_indices_2;
  wire       [14:0]   _zz_when_VecAlu_l147_2;
  wire                when_VecAlu_l145_2;
  wire                when_VecAlu_l147_2;
  wire                when_VecAlu_l148_2;
  wire                when_VecAlu_l149_2;
  wire                when_VecAlu_l150_2;
  wire                when_VecAlu_l151_2;
  wire                when_VecAlu_l152_2;
  wire                when_VecAlu_l153_2;
  reg        [2:0]    _zz_b_indices_3;
  wire       [14:0]   _zz_when_VecAlu_l147_3;
  wire                when_VecAlu_l145_3;
  wire                when_VecAlu_l147_3;
  wire                when_VecAlu_l148_3;
  wire                when_VecAlu_l149_3;
  wire                when_VecAlu_l150_3;
  wire                when_VecAlu_l151_3;
  wire                when_VecAlu_l152_3;
  wire                when_VecAlu_l153_3;
  reg        [2:0]    _zz_b_indices_4;
  wire       [14:0]   _zz_when_VecAlu_l147_4;
  wire                when_VecAlu_l145_4;
  wire                when_VecAlu_l147_4;
  wire                when_VecAlu_l148_4;
  wire                when_VecAlu_l149_4;
  wire                when_VecAlu_l150_4;
  wire                when_VecAlu_l151_4;
  wire                when_VecAlu_l152_4;
  wire                when_VecAlu_l153_4;
  reg        [2:0]    _zz_b_indices_5;
  wire       [14:0]   _zz_when_VecAlu_l147_5;
  wire                when_VecAlu_l145_5;
  wire                when_VecAlu_l147_5;
  wire                when_VecAlu_l148_5;
  wire                when_VecAlu_l149_5;
  wire                when_VecAlu_l150_5;
  wire                when_VecAlu_l151_5;
  wire                when_VecAlu_l152_5;
  wire                when_VecAlu_l153_5;
  reg        [2:0]    _zz_b_indices_6;
  wire       [14:0]   _zz_when_VecAlu_l147_6;
  wire                when_VecAlu_l145_6;
  wire                when_VecAlu_l147_6;
  wire                when_VecAlu_l148_6;
  wire                when_VecAlu_l149_6;
  wire                when_VecAlu_l150_6;
  wire                when_VecAlu_l151_6;
  wire                when_VecAlu_l152_6;
  wire                when_VecAlu_l153_6;
  reg        [2:0]    _zz_b_indices_7;
  wire       [14:0]   _zz_when_VecAlu_l147_7;
  wire                when_VecAlu_l145_7;
  wire                when_VecAlu_l147_7;
  wire                when_VecAlu_l148_7;
  wire                when_VecAlu_l149_7;
  wire                when_VecAlu_l150_7;
  wire                when_VecAlu_l151_7;
  wire                when_VecAlu_l152_7;
  wire                when_VecAlu_l153_7;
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
  wire                when_VecAlu_l178;
  wire                when_VecAlu_l178_1;
  wire                when_VecAlu_l178_2;
  wire                when_VecAlu_l178_3;
  wire                when_VecAlu_l178_4;
  wire                when_VecAlu_l178_5;
  wire                when_VecAlu_l178_6;
  wire                when_VecAlu_l178_7;
  wire                when_VecAlu_l178_8;
  wire                when_VecAlu_l178_9;
  wire                when_VecAlu_l178_10;
  wire                when_VecAlu_l178_11;
  wire                when_VecAlu_l178_12;
  wire                when_VecAlu_l178_13;
  wire                when_VecAlu_l178_14;
  wire                when_VecAlu_l178_15;
  wire                when_VecAlu_l178_16;
  wire                when_VecAlu_l178_17;
  wire                when_VecAlu_l178_18;
  wire                when_VecAlu_l178_19;
  wire                when_VecAlu_l178_20;
  wire                when_VecAlu_l178_21;
  wire                when_VecAlu_l178_22;
  wire                when_VecAlu_l178_23;
  wire                when_VecAlu_l178_24;
  wire                when_VecAlu_l178_25;
  wire                when_VecAlu_l178_26;
  wire                when_VecAlu_l178_27;
  wire                when_VecAlu_l178_28;
  wire                when_VecAlu_l178_29;
  wire                when_VecAlu_l178_30;
  wire                when_VecAlu_l178_31;
  wire                when_VecAlu_l178_32;
  wire                when_VecAlu_l178_33;
  wire                when_VecAlu_l178_34;
  wire                when_VecAlu_l178_35;
  wire                when_VecAlu_l178_36;
  wire                when_VecAlu_l178_37;
  wire                when_VecAlu_l178_38;
  wire                when_VecAlu_l178_39;
  wire                when_VecAlu_l178_40;
  wire                when_VecAlu_l178_41;
  wire                when_VecAlu_l178_42;
  wire                when_VecAlu_l178_43;
  wire                when_VecAlu_l178_44;
  wire                when_VecAlu_l178_45;
  wire                when_VecAlu_l178_46;
  wire                when_VecAlu_l178_47;
  wire                when_VecAlu_l178_48;
  wire                when_VecAlu_l178_49;
  wire                when_VecAlu_l178_50;
  wire                when_VecAlu_l178_51;
  wire                when_VecAlu_l178_52;
  wire                when_VecAlu_l178_53;
  wire                when_VecAlu_l178_54;
  wire                when_VecAlu_l178_55;
  wire                when_VecAlu_l178_56;
  wire                when_VecAlu_l178_57;
  wire                when_VecAlu_l178_58;
  wire                when_VecAlu_l178_59;
  wire                when_VecAlu_l178_60;
  wire                when_VecAlu_l178_61;
  wire                when_VecAlu_l178_62;
  wire                when_VecAlu_l178_63;
  wire       [15:0]   scale_result_0;
  wire       [15:0]   scale_result_1;
  wire       [15:0]   scale_result_2;
  wire       [15:0]   scale_result_3;
  wire       [15:0]   scale_result_4;
  wire       [15:0]   scale_result_5;
  wire       [15:0]   scale_result_6;
  wire       [15:0]   scale_result_7;
  wire       [15:0]   _zz_when_Fp16Ops_l80;
  wire       [15:0]   _zz_when_Fp16Ops_l80_1;
  reg        [15:0]   _zz_scale_result_0;
  wire                _zz_scale_result_0_1;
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
  reg        [9:0]    _zz_scale_result_0_2;
  wire                when_Fp16Ops_l132;
  wire                when_Fp16Ops_l134;
  wire                when_Fp16Ops_l82;
  wire                when_Fp16Ops_l84;
  wire                when_Fp16Ops_l86;
  wire       [15:0]   _zz_when_Fp16Ops_l80_2;
  wire       [15:0]   _zz_when_Fp16Ops_l80_3;
  reg        [15:0]   _zz_scale_result_1;
  wire                _zz_scale_result_1_1;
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
  reg        [9:0]    _zz_scale_result_1_2;
  wire                when_Fp16Ops_l132_1;
  wire                when_Fp16Ops_l134_1;
  wire                when_Fp16Ops_l82_1;
  wire                when_Fp16Ops_l84_1;
  wire                when_Fp16Ops_l86_1;
  wire       [15:0]   _zz_when_Fp16Ops_l80_4;
  wire       [15:0]   _zz_when_Fp16Ops_l80_5;
  reg        [15:0]   _zz_scale_result_2;
  wire                _zz_scale_result_2_1;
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
  reg        [9:0]    _zz_scale_result_2_2;
  wire                when_Fp16Ops_l132_2;
  wire                when_Fp16Ops_l134_2;
  wire                when_Fp16Ops_l82_2;
  wire                when_Fp16Ops_l84_2;
  wire                when_Fp16Ops_l86_2;
  wire       [15:0]   _zz_when_Fp16Ops_l80_6;
  wire       [15:0]   _zz_when_Fp16Ops_l80_7;
  reg        [15:0]   _zz_scale_result_3;
  wire                _zz_scale_result_3_1;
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
  reg        [9:0]    _zz_scale_result_3_2;
  wire                when_Fp16Ops_l132_3;
  wire                when_Fp16Ops_l134_3;
  wire                when_Fp16Ops_l82_3;
  wire                when_Fp16Ops_l84_3;
  wire                when_Fp16Ops_l86_3;
  wire       [15:0]   _zz_when_Fp16Ops_l80_8;
  wire       [15:0]   _zz_when_Fp16Ops_l80_9;
  reg        [15:0]   _zz_scale_result_4;
  wire                _zz_scale_result_4_1;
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
  reg        [9:0]    _zz_scale_result_4_2;
  wire                when_Fp16Ops_l132_4;
  wire                when_Fp16Ops_l134_4;
  wire                when_Fp16Ops_l82_4;
  wire                when_Fp16Ops_l84_4;
  wire                when_Fp16Ops_l86_4;
  wire       [15:0]   _zz_when_Fp16Ops_l80_10;
  wire       [15:0]   _zz_when_Fp16Ops_l80_11;
  reg        [15:0]   _zz_scale_result_5;
  wire                _zz_scale_result_5_1;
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
  reg        [9:0]    _zz_scale_result_5_2;
  wire                when_Fp16Ops_l132_5;
  wire                when_Fp16Ops_l134_5;
  wire                when_Fp16Ops_l82_5;
  wire                when_Fp16Ops_l84_5;
  wire                when_Fp16Ops_l86_5;
  wire       [15:0]   _zz_when_Fp16Ops_l80_12;
  wire       [15:0]   _zz_when_Fp16Ops_l80_13;
  reg        [15:0]   _zz_scale_result_6;
  wire                _zz_scale_result_6_1;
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
  reg        [9:0]    _zz_scale_result_6_2;
  wire                when_Fp16Ops_l132_6;
  wire                when_Fp16Ops_l134_6;
  wire                when_Fp16Ops_l82_6;
  wire                when_Fp16Ops_l84_6;
  wire                when_Fp16Ops_l86_6;
  wire       [15:0]   _zz_when_Fp16Ops_l80_14;
  wire       [15:0]   _zz_when_Fp16Ops_l80_15;
  reg        [15:0]   _zz_scale_result_7;
  wire                _zz_scale_result_7_1;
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
  reg        [9:0]    _zz_scale_result_7_2;
  wire                when_Fp16Ops_l132_7;
  wire                when_Fp16Ops_l134_7;
  wire                when_Fp16Ops_l82_7;
  wire                when_Fp16Ops_l84_7;
  wire                when_Fp16Ops_l86_7;
  reg        [15:0]   clamp_result_0;
  reg        [15:0]   clamp_result_1;
  reg        [15:0]   clamp_result_2;
  reg        [15:0]   clamp_result_3;
  reg        [15:0]   clamp_result_4;
  reg        [15:0]   clamp_result_5;
  reg        [15:0]   clamp_result_6;
  reg        [15:0]   clamp_result_7;
  wire                _zz_when_VecAlu_l205;
  wire                _zz_when_VecAlu_l205_1;
  wire       [14:0]   _zz_when_VecAlu_l205_2;
  wire       [14:0]   _zz_when_VecAlu_l205_3;
  wire                when_VecAlu_l205;
  wire                _zz_when_VecAlu_l207;
  wire                _zz_when_VecAlu_l207_1;
  wire       [14:0]   _zz_when_VecAlu_l207_2;
  wire       [14:0]   _zz_when_VecAlu_l207_3;
  wire                when_VecAlu_l207;
  wire                _zz_when_VecAlu_l205_4;
  wire                _zz_when_VecAlu_l205_5;
  wire       [14:0]   _zz_when_VecAlu_l205_6;
  wire       [14:0]   _zz_when_VecAlu_l205_7;
  wire                when_VecAlu_l205_1;
  wire                _zz_when_VecAlu_l207_4;
  wire                _zz_when_VecAlu_l207_5;
  wire       [14:0]   _zz_when_VecAlu_l207_6;
  wire       [14:0]   _zz_when_VecAlu_l207_7;
  wire                when_VecAlu_l207_1;
  wire                _zz_when_VecAlu_l205_8;
  wire                _zz_when_VecAlu_l205_9;
  wire       [14:0]   _zz_when_VecAlu_l205_10;
  wire       [14:0]   _zz_when_VecAlu_l205_11;
  wire                when_VecAlu_l205_2;
  wire                _zz_when_VecAlu_l207_8;
  wire                _zz_when_VecAlu_l207_9;
  wire       [14:0]   _zz_when_VecAlu_l207_10;
  wire       [14:0]   _zz_when_VecAlu_l207_11;
  wire                when_VecAlu_l207_2;
  wire                _zz_when_VecAlu_l205_12;
  wire                _zz_when_VecAlu_l205_13;
  wire       [14:0]   _zz_when_VecAlu_l205_14;
  wire       [14:0]   _zz_when_VecAlu_l205_15;
  wire                when_VecAlu_l205_3;
  wire                _zz_when_VecAlu_l207_12;
  wire                _zz_when_VecAlu_l207_13;
  wire       [14:0]   _zz_when_VecAlu_l207_14;
  wire       [14:0]   _zz_when_VecAlu_l207_15;
  wire                when_VecAlu_l207_3;
  wire                _zz_when_VecAlu_l205_16;
  wire                _zz_when_VecAlu_l205_17;
  wire       [14:0]   _zz_when_VecAlu_l205_18;
  wire       [14:0]   _zz_when_VecAlu_l205_19;
  wire                when_VecAlu_l205_4;
  wire                _zz_when_VecAlu_l207_16;
  wire                _zz_when_VecAlu_l207_17;
  wire       [14:0]   _zz_when_VecAlu_l207_18;
  wire       [14:0]   _zz_when_VecAlu_l207_19;
  wire                when_VecAlu_l207_4;
  wire                _zz_when_VecAlu_l205_20;
  wire                _zz_when_VecAlu_l205_21;
  wire       [14:0]   _zz_when_VecAlu_l205_22;
  wire       [14:0]   _zz_when_VecAlu_l205_23;
  wire                when_VecAlu_l205_5;
  wire                _zz_when_VecAlu_l207_20;
  wire                _zz_when_VecAlu_l207_21;
  wire       [14:0]   _zz_when_VecAlu_l207_22;
  wire       [14:0]   _zz_when_VecAlu_l207_23;
  wire                when_VecAlu_l207_5;
  wire                _zz_when_VecAlu_l205_24;
  wire                _zz_when_VecAlu_l205_25;
  wire       [14:0]   _zz_when_VecAlu_l205_26;
  wire       [14:0]   _zz_when_VecAlu_l205_27;
  wire                when_VecAlu_l205_6;
  wire                _zz_when_VecAlu_l207_24;
  wire                _zz_when_VecAlu_l207_25;
  wire       [14:0]   _zz_when_VecAlu_l207_26;
  wire       [14:0]   _zz_when_VecAlu_l207_27;
  wire                when_VecAlu_l207_6;
  wire                _zz_when_VecAlu_l205_28;
  wire                _zz_when_VecAlu_l205_29;
  wire       [14:0]   _zz_when_VecAlu_l205_30;
  wire       [14:0]   _zz_when_VecAlu_l205_31;
  wire                when_VecAlu_l205_7;
  wire                _zz_when_VecAlu_l207_28;
  wire                _zz_when_VecAlu_l207_29;
  wire       [14:0]   _zz_when_VecAlu_l207_30;
  wire       [14:0]   _zz_when_VecAlu_l207_31;
  wire                when_VecAlu_l207_7;
  wire       [15:0]   cast_i4_f16_result_0;
  wire       [15:0]   cast_i4_f16_result_1;
  wire       [15:0]   cast_i4_f16_result_2;
  wire       [15:0]   cast_i4_f16_result_3;
  wire       [15:0]   cast_i4_f16_result_4;
  wire       [15:0]   cast_i4_f16_result_5;
  wire       [15:0]   cast_i4_f16_result_6;
  wire       [15:0]   cast_i4_f16_result_7;
  wire       [3:0]    _zz_when_VecAlu_l228;
  wire                when_VecAlu_l228;
  reg        [3:0]    switch_VecAlu_l247;
  reg        [14:0]   _zz_cast_i4_f16_result_0;
  wire       [3:0]    _zz_when_VecAlu_l228_1;
  wire                when_VecAlu_l228_1;
  reg        [3:0]    switch_VecAlu_l247_1;
  reg        [14:0]   _zz_cast_i4_f16_result_1;
  wire       [3:0]    _zz_when_VecAlu_l228_2;
  wire                when_VecAlu_l228_2;
  reg        [3:0]    switch_VecAlu_l247_2;
  reg        [14:0]   _zz_cast_i4_f16_result_2;
  wire       [3:0]    _zz_when_VecAlu_l228_3;
  wire                when_VecAlu_l228_3;
  reg        [3:0]    switch_VecAlu_l247_3;
  reg        [14:0]   _zz_cast_i4_f16_result_3;
  wire       [3:0]    _zz_when_VecAlu_l228_4;
  wire                when_VecAlu_l228_4;
  reg        [3:0]    switch_VecAlu_l247_4;
  reg        [14:0]   _zz_cast_i4_f16_result_4;
  wire       [3:0]    _zz_when_VecAlu_l228_5;
  wire                when_VecAlu_l228_5;
  reg        [3:0]    switch_VecAlu_l247_5;
  reg        [14:0]   _zz_cast_i4_f16_result_5;
  wire       [3:0]    _zz_when_VecAlu_l228_6;
  wire                when_VecAlu_l228_6;
  reg        [3:0]    switch_VecAlu_l247_6;
  reg        [14:0]   _zz_cast_i4_f16_result_6;
  wire       [3:0]    _zz_when_VecAlu_l228_7;
  wire                when_VecAlu_l228_7;
  reg        [3:0]    switch_VecAlu_l247_7;
  reg        [14:0]   _zz_cast_i4_f16_result_7;
  wire       [15:0]   cast_f16_i4_result_0;
  wire       [15:0]   cast_f16_i4_result_1;
  wire       [15:0]   cast_f16_i4_result_2;
  wire       [15:0]   cast_f16_i4_result_3;
  wire       [15:0]   cast_f16_i4_result_4;
  wire       [15:0]   cast_f16_i4_result_5;
  wire       [15:0]   cast_f16_i4_result_6;
  wire       [15:0]   cast_f16_i4_result_7;
  wire                when_VecAlu_l317;
  wire                when_VecAlu_l329;
  wire       [15:0]   _zz_when_VecAlu_l305;
  reg        [3:0]    _zz_cast_f16_i4_result_0;
  wire                when_VecAlu_l305;
  wire                when_VecAlu_l306;
  wire                when_VecAlu_l307;
  wire                when_VecAlu_l308;
  wire                when_VecAlu_l309;
  wire                when_VecAlu_l310;
  wire                when_VecAlu_l311;
  wire                when_VecAlu_l312;
  reg        [3:0]    _zz_cast_f16_i4_result_0_1;
  wire       [3:0]    _zz_cast_f16_i4_result_0_2;
  wire       [3:0]    _zz_cast_f16_i4_result_0_3;
  reg        [15:0]   _zz_cast_f16_i4_result_0_4;
  wire                when_VecAlu_l317_1;
  wire                when_VecAlu_l329_1;
  wire       [15:0]   _zz_when_VecAlu_l305_1;
  reg        [3:0]    _zz_cast_f16_i4_result_1;
  wire                when_VecAlu_l305_1;
  wire                when_VecAlu_l306_1;
  wire                when_VecAlu_l307_1;
  wire                when_VecAlu_l308_1;
  wire                when_VecAlu_l309_1;
  wire                when_VecAlu_l310_1;
  wire                when_VecAlu_l311_1;
  wire                when_VecAlu_l312_1;
  reg        [3:0]    _zz_cast_f16_i4_result_1_1;
  wire       [3:0]    _zz_cast_f16_i4_result_1_2;
  wire       [3:0]    _zz_cast_f16_i4_result_1_3;
  reg        [15:0]   _zz_cast_f16_i4_result_1_4;
  wire                when_VecAlu_l317_2;
  wire                when_VecAlu_l329_2;
  wire       [15:0]   _zz_when_VecAlu_l305_2;
  reg        [3:0]    _zz_cast_f16_i4_result_2;
  wire                when_VecAlu_l305_2;
  wire                when_VecAlu_l306_2;
  wire                when_VecAlu_l307_2;
  wire                when_VecAlu_l308_2;
  wire                when_VecAlu_l309_2;
  wire                when_VecAlu_l310_2;
  wire                when_VecAlu_l311_2;
  wire                when_VecAlu_l312_2;
  reg        [3:0]    _zz_cast_f16_i4_result_2_1;
  wire       [3:0]    _zz_cast_f16_i4_result_2_2;
  wire       [3:0]    _zz_cast_f16_i4_result_2_3;
  reg        [15:0]   _zz_cast_f16_i4_result_2_4;
  wire                when_VecAlu_l317_3;
  wire                when_VecAlu_l329_3;
  wire       [15:0]   _zz_when_VecAlu_l305_3;
  reg        [3:0]    _zz_cast_f16_i4_result_3;
  wire                when_VecAlu_l305_3;
  wire                when_VecAlu_l306_3;
  wire                when_VecAlu_l307_3;
  wire                when_VecAlu_l308_3;
  wire                when_VecAlu_l309_3;
  wire                when_VecAlu_l310_3;
  wire                when_VecAlu_l311_3;
  wire                when_VecAlu_l312_3;
  reg        [3:0]    _zz_cast_f16_i4_result_3_1;
  wire       [3:0]    _zz_cast_f16_i4_result_3_2;
  wire       [3:0]    _zz_cast_f16_i4_result_3_3;
  reg        [15:0]   _zz_cast_f16_i4_result_3_4;
  wire                when_VecAlu_l317_4;
  wire                when_VecAlu_l329_4;
  wire       [15:0]   _zz_when_VecAlu_l305_4;
  reg        [3:0]    _zz_cast_f16_i4_result_4;
  wire                when_VecAlu_l305_4;
  wire                when_VecAlu_l306_4;
  wire                when_VecAlu_l307_4;
  wire                when_VecAlu_l308_4;
  wire                when_VecAlu_l309_4;
  wire                when_VecAlu_l310_4;
  wire                when_VecAlu_l311_4;
  wire                when_VecAlu_l312_4;
  reg        [3:0]    _zz_cast_f16_i4_result_4_1;
  wire       [3:0]    _zz_cast_f16_i4_result_4_2;
  wire       [3:0]    _zz_cast_f16_i4_result_4_3;
  reg        [15:0]   _zz_cast_f16_i4_result_4_4;
  wire                when_VecAlu_l317_5;
  wire                when_VecAlu_l329_5;
  wire       [15:0]   _zz_when_VecAlu_l305_5;
  reg        [3:0]    _zz_cast_f16_i4_result_5;
  wire                when_VecAlu_l305_5;
  wire                when_VecAlu_l306_5;
  wire                when_VecAlu_l307_5;
  wire                when_VecAlu_l308_5;
  wire                when_VecAlu_l309_5;
  wire                when_VecAlu_l310_5;
  wire                when_VecAlu_l311_5;
  wire                when_VecAlu_l312_5;
  reg        [3:0]    _zz_cast_f16_i4_result_5_1;
  wire       [3:0]    _zz_cast_f16_i4_result_5_2;
  wire       [3:0]    _zz_cast_f16_i4_result_5_3;
  reg        [15:0]   _zz_cast_f16_i4_result_5_4;
  wire                when_VecAlu_l317_6;
  wire                when_VecAlu_l329_6;
  wire       [15:0]   _zz_when_VecAlu_l305_6;
  reg        [3:0]    _zz_cast_f16_i4_result_6;
  wire                when_VecAlu_l305_6;
  wire                when_VecAlu_l306_6;
  wire                when_VecAlu_l307_6;
  wire                when_VecAlu_l308_6;
  wire                when_VecAlu_l309_6;
  wire                when_VecAlu_l310_6;
  wire                when_VecAlu_l311_6;
  wire                when_VecAlu_l312_6;
  reg        [3:0]    _zz_cast_f16_i4_result_6_1;
  wire       [3:0]    _zz_cast_f16_i4_result_6_2;
  wire       [3:0]    _zz_cast_f16_i4_result_6_3;
  reg        [15:0]   _zz_cast_f16_i4_result_6_4;
  wire                when_VecAlu_l317_7;
  wire                when_VecAlu_l329_7;
  wire       [15:0]   _zz_when_VecAlu_l305_7;
  reg        [3:0]    _zz_cast_f16_i4_result_7;
  wire                when_VecAlu_l305_7;
  wire                when_VecAlu_l306_7;
  wire                when_VecAlu_l307_7;
  wire                when_VecAlu_l308_7;
  wire                when_VecAlu_l309_7;
  wire                when_VecAlu_l310_7;
  wire                when_VecAlu_l311_7;
  wire                when_VecAlu_l312_7;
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
  wire       [15:0]   _zz_when_Fp16Ops_l188;
  wire       [15:0]   _zz_when_Fp16Ops_l190;
  reg        [15:0]   _zz_add_result_0;
  wire                _zz_when_Fp16Ops_l177;
  wire                _zz_when_Fp16Ops_l177_1;
  wire       [4:0]    _zz_when_Fp16Ops_l217;
  wire       [4:0]    _zz_when_Fp16Ops_l217_1;
  wire                when_Fp16Ops_l188;
  wire                when_Fp16Ops_l190;
  wire                when_Fp16Ops_l182;
  wire                when_Fp16Ops_l184;
  wire                when_Fp16Ops_l174;
  wire                when_Fp16Ops_l177;
  wire       [10:0]   _zz_when_Fp16Ops_l228;
  wire       [10:0]   _zz_when_Fp16Ops_l228_1;
  wire                _zz_when_Fp16Ops_l228_2;
  wire                _zz_when_Fp16Ops_l228_3;
  wire       [4:0]    _zz_when_Fp16Ops_l217_2;
  wire       [4:0]    _zz_when_Fp16Ops_l217_3;
  wire       [12:0]   _zz_when_Fp16Ops_l236;
  reg        [12:0]   _zz_when_Fp16Ops_l236_1;
  wire                when_Fp16Ops_l217;
  wire                when_Fp16Ops_l228;
  reg        [13:0]   _zz_when_Fp16Ops_l236_2;
  wire                when_Fp16Ops_l236;
  reg        [3:0]    switch_Fp16Ops_l276;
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
  wire                when_Fp16Ops_l259;
  wire                when_Fp16Ops_l260;
  reg        [13:0]   _zz_when_Fp16Ops_l302;
  wire       [10:0]   _zz_when_Fp16Ops_l302_1;
  wire                when_Fp16Ops_l302;
  wire       [7:0]    _zz_when_Fp16Ops_l308;
  reg        [9:0]    _zz_add_result_0_1;
  wire                when_Fp16Ops_l308;
  wire                when_Fp16Ops_l310;
  wire                when_Fp16Ops_l176;
  wire                when_Fp16Ops_l186;
  wire       [15:0]   _zz_when_Fp16Ops_l190_1;
  wire       [15:0]   _zz_when_Fp16Ops_l188_1;
  wire       [15:0]   _zz_when_Fp16Ops_l190_2;
  reg        [15:0]   _zz_sub_result_0;
  wire                _zz_when_Fp16Ops_l177_2;
  wire                _zz_when_Fp16Ops_l177_3;
  wire       [4:0]    _zz_when_Fp16Ops_l217_4;
  wire       [4:0]    _zz_when_Fp16Ops_l217_5;
  wire                when_Fp16Ops_l188_1;
  wire                when_Fp16Ops_l190_1;
  wire                when_Fp16Ops_l182_1;
  wire                when_Fp16Ops_l184_1;
  wire                when_Fp16Ops_l174_1;
  wire                when_Fp16Ops_l177_1;
  wire       [10:0]   _zz_when_Fp16Ops_l228_4;
  wire       [10:0]   _zz_when_Fp16Ops_l228_5;
  wire                _zz_when_Fp16Ops_l228_6;
  wire                _zz_when_Fp16Ops_l228_7;
  wire       [4:0]    _zz_when_Fp16Ops_l217_6;
  wire       [4:0]    _zz_when_Fp16Ops_l217_7;
  wire       [12:0]   _zz_when_Fp16Ops_l236_3;
  reg        [12:0]   _zz_when_Fp16Ops_l236_4;
  wire                when_Fp16Ops_l217_1;
  wire                when_Fp16Ops_l228_1;
  reg        [13:0]   _zz_when_Fp16Ops_l236_5;
  wire                when_Fp16Ops_l236_1;
  reg        [3:0]    switch_Fp16Ops_l276_1;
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
  wire                when_Fp16Ops_l259_1;
  wire                when_Fp16Ops_l260_1;
  reg        [13:0]   _zz_when_Fp16Ops_l302_2;
  wire       [10:0]   _zz_when_Fp16Ops_l302_3;
  wire                when_Fp16Ops_l302_1;
  wire       [7:0]    _zz_when_Fp16Ops_l308_1;
  reg        [9:0]    _zz_sub_result_0_1;
  wire                when_Fp16Ops_l308_1;
  wire                when_Fp16Ops_l310_1;
  wire                when_Fp16Ops_l176_1;
  wire                when_Fp16Ops_l186_1;
  wire       [15:0]   _zz_when_Fp16Ops_l80_16;
  wire       [15:0]   _zz_when_Fp16Ops_l80_17;
  reg        [15:0]   _zz_mul_result_0;
  wire                _zz_mul_result_0_1;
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
  reg        [9:0]    _zz_mul_result_0_2;
  wire                when_Fp16Ops_l132_8;
  wire                when_Fp16Ops_l134_8;
  wire                when_Fp16Ops_l82_8;
  wire                when_Fp16Ops_l84_8;
  wire                when_Fp16Ops_l86_8;
  wire       [15:0]   _zz_when_Fp16Ops_l188_2;
  wire       [15:0]   _zz_when_Fp16Ops_l190_3;
  reg        [15:0]   _zz_add_result_1;
  wire                _zz_when_Fp16Ops_l177_4;
  wire                _zz_when_Fp16Ops_l177_5;
  wire       [4:0]    _zz_when_Fp16Ops_l217_8;
  wire       [4:0]    _zz_when_Fp16Ops_l217_9;
  wire                when_Fp16Ops_l188_2;
  wire                when_Fp16Ops_l190_2;
  wire                when_Fp16Ops_l182_2;
  wire                when_Fp16Ops_l184_2;
  wire                when_Fp16Ops_l174_2;
  wire                when_Fp16Ops_l177_2;
  wire       [10:0]   _zz_when_Fp16Ops_l228_8;
  wire       [10:0]   _zz_when_Fp16Ops_l228_9;
  wire                _zz_when_Fp16Ops_l228_10;
  wire                _zz_when_Fp16Ops_l228_11;
  wire       [4:0]    _zz_when_Fp16Ops_l217_10;
  wire       [4:0]    _zz_when_Fp16Ops_l217_11;
  wire       [12:0]   _zz_when_Fp16Ops_l236_6;
  reg        [12:0]   _zz_when_Fp16Ops_l236_7;
  wire                when_Fp16Ops_l217_2;
  wire                when_Fp16Ops_l228_2;
  reg        [13:0]   _zz_when_Fp16Ops_l236_8;
  wire                when_Fp16Ops_l236_2;
  reg        [3:0]    switch_Fp16Ops_l276_2;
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
  wire                when_Fp16Ops_l259_2;
  wire                when_Fp16Ops_l260_2;
  reg        [13:0]   _zz_when_Fp16Ops_l302_4;
  wire       [10:0]   _zz_when_Fp16Ops_l302_5;
  wire                when_Fp16Ops_l302_2;
  wire       [7:0]    _zz_when_Fp16Ops_l308_2;
  reg        [9:0]    _zz_add_result_1_1;
  wire                when_Fp16Ops_l308_2;
  wire                when_Fp16Ops_l310_2;
  wire                when_Fp16Ops_l176_2;
  wire                when_Fp16Ops_l186_2;
  wire       [15:0]   _zz_when_Fp16Ops_l190_4;
  wire       [15:0]   _zz_when_Fp16Ops_l188_3;
  wire       [15:0]   _zz_when_Fp16Ops_l190_5;
  reg        [15:0]   _zz_sub_result_1;
  wire                _zz_when_Fp16Ops_l177_6;
  wire                _zz_when_Fp16Ops_l177_7;
  wire       [4:0]    _zz_when_Fp16Ops_l217_12;
  wire       [4:0]    _zz_when_Fp16Ops_l217_13;
  wire                when_Fp16Ops_l188_3;
  wire                when_Fp16Ops_l190_3;
  wire                when_Fp16Ops_l182_3;
  wire                when_Fp16Ops_l184_3;
  wire                when_Fp16Ops_l174_3;
  wire                when_Fp16Ops_l177_3;
  wire       [10:0]   _zz_when_Fp16Ops_l228_12;
  wire       [10:0]   _zz_when_Fp16Ops_l228_13;
  wire                _zz_when_Fp16Ops_l228_14;
  wire                _zz_when_Fp16Ops_l228_15;
  wire       [4:0]    _zz_when_Fp16Ops_l217_14;
  wire       [4:0]    _zz_when_Fp16Ops_l217_15;
  wire       [12:0]   _zz_when_Fp16Ops_l236_9;
  reg        [12:0]   _zz_when_Fp16Ops_l236_10;
  wire                when_Fp16Ops_l217_3;
  wire                when_Fp16Ops_l228_3;
  reg        [13:0]   _zz_when_Fp16Ops_l236_11;
  wire                when_Fp16Ops_l236_3;
  reg        [3:0]    switch_Fp16Ops_l276_3;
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
  wire                when_Fp16Ops_l259_3;
  wire                when_Fp16Ops_l260_3;
  reg        [13:0]   _zz_when_Fp16Ops_l302_6;
  wire       [10:0]   _zz_when_Fp16Ops_l302_7;
  wire                when_Fp16Ops_l302_3;
  wire       [7:0]    _zz_when_Fp16Ops_l308_3;
  reg        [9:0]    _zz_sub_result_1_1;
  wire                when_Fp16Ops_l308_3;
  wire                when_Fp16Ops_l310_3;
  wire                when_Fp16Ops_l176_3;
  wire                when_Fp16Ops_l186_3;
  wire       [15:0]   _zz_when_Fp16Ops_l80_18;
  wire       [15:0]   _zz_when_Fp16Ops_l80_19;
  reg        [15:0]   _zz_mul_result_1;
  wire                _zz_mul_result_1_1;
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
  reg        [9:0]    _zz_mul_result_1_2;
  wire                when_Fp16Ops_l132_9;
  wire                when_Fp16Ops_l134_9;
  wire                when_Fp16Ops_l82_9;
  wire                when_Fp16Ops_l84_9;
  wire                when_Fp16Ops_l86_9;
  wire       [15:0]   _zz_when_Fp16Ops_l188_4;
  wire       [15:0]   _zz_when_Fp16Ops_l190_6;
  reg        [15:0]   _zz_add_result_2;
  wire                _zz_when_Fp16Ops_l177_8;
  wire                _zz_when_Fp16Ops_l177_9;
  wire       [4:0]    _zz_when_Fp16Ops_l217_16;
  wire       [4:0]    _zz_when_Fp16Ops_l217_17;
  wire                when_Fp16Ops_l188_4;
  wire                when_Fp16Ops_l190_4;
  wire                when_Fp16Ops_l182_4;
  wire                when_Fp16Ops_l184_4;
  wire                when_Fp16Ops_l174_4;
  wire                when_Fp16Ops_l177_4;
  wire       [10:0]   _zz_when_Fp16Ops_l228_16;
  wire       [10:0]   _zz_when_Fp16Ops_l228_17;
  wire                _zz_when_Fp16Ops_l228_18;
  wire                _zz_when_Fp16Ops_l228_19;
  wire       [4:0]    _zz_when_Fp16Ops_l217_18;
  wire       [4:0]    _zz_when_Fp16Ops_l217_19;
  wire       [12:0]   _zz_when_Fp16Ops_l236_12;
  reg        [12:0]   _zz_when_Fp16Ops_l236_13;
  wire                when_Fp16Ops_l217_4;
  wire                when_Fp16Ops_l228_4;
  reg        [13:0]   _zz_when_Fp16Ops_l236_14;
  wire                when_Fp16Ops_l236_4;
  reg        [3:0]    switch_Fp16Ops_l276_4;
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
  wire                when_Fp16Ops_l259_4;
  wire                when_Fp16Ops_l260_4;
  reg        [13:0]   _zz_when_Fp16Ops_l302_8;
  wire       [10:0]   _zz_when_Fp16Ops_l302_9;
  wire                when_Fp16Ops_l302_4;
  wire       [7:0]    _zz_when_Fp16Ops_l308_4;
  reg        [9:0]    _zz_add_result_2_1;
  wire                when_Fp16Ops_l308_4;
  wire                when_Fp16Ops_l310_4;
  wire                when_Fp16Ops_l176_4;
  wire                when_Fp16Ops_l186_4;
  wire       [15:0]   _zz_when_Fp16Ops_l190_7;
  wire       [15:0]   _zz_when_Fp16Ops_l188_5;
  wire       [15:0]   _zz_when_Fp16Ops_l190_8;
  reg        [15:0]   _zz_sub_result_2;
  wire                _zz_when_Fp16Ops_l177_10;
  wire                _zz_when_Fp16Ops_l177_11;
  wire       [4:0]    _zz_when_Fp16Ops_l217_20;
  wire       [4:0]    _zz_when_Fp16Ops_l217_21;
  wire                when_Fp16Ops_l188_5;
  wire                when_Fp16Ops_l190_5;
  wire                when_Fp16Ops_l182_5;
  wire                when_Fp16Ops_l184_5;
  wire                when_Fp16Ops_l174_5;
  wire                when_Fp16Ops_l177_5;
  wire       [10:0]   _zz_when_Fp16Ops_l228_20;
  wire       [10:0]   _zz_when_Fp16Ops_l228_21;
  wire                _zz_when_Fp16Ops_l228_22;
  wire                _zz_when_Fp16Ops_l228_23;
  wire       [4:0]    _zz_when_Fp16Ops_l217_22;
  wire       [4:0]    _zz_when_Fp16Ops_l217_23;
  wire       [12:0]   _zz_when_Fp16Ops_l236_15;
  reg        [12:0]   _zz_when_Fp16Ops_l236_16;
  wire                when_Fp16Ops_l217_5;
  wire                when_Fp16Ops_l228_5;
  reg        [13:0]   _zz_when_Fp16Ops_l236_17;
  wire                when_Fp16Ops_l236_5;
  reg        [3:0]    switch_Fp16Ops_l276_5;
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
  wire                when_Fp16Ops_l259_5;
  wire                when_Fp16Ops_l260_5;
  reg        [13:0]   _zz_when_Fp16Ops_l302_10;
  wire       [10:0]   _zz_when_Fp16Ops_l302_11;
  wire                when_Fp16Ops_l302_5;
  wire       [7:0]    _zz_when_Fp16Ops_l308_5;
  reg        [9:0]    _zz_sub_result_2_1;
  wire                when_Fp16Ops_l308_5;
  wire                when_Fp16Ops_l310_5;
  wire                when_Fp16Ops_l176_5;
  wire                when_Fp16Ops_l186_5;
  wire       [15:0]   _zz_when_Fp16Ops_l80_20;
  wire       [15:0]   _zz_when_Fp16Ops_l80_21;
  reg        [15:0]   _zz_mul_result_2;
  wire                _zz_mul_result_2_1;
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
  reg        [9:0]    _zz_mul_result_2_2;
  wire                when_Fp16Ops_l132_10;
  wire                when_Fp16Ops_l134_10;
  wire                when_Fp16Ops_l82_10;
  wire                when_Fp16Ops_l84_10;
  wire                when_Fp16Ops_l86_10;
  wire       [15:0]   _zz_when_Fp16Ops_l188_6;
  wire       [15:0]   _zz_when_Fp16Ops_l190_9;
  reg        [15:0]   _zz_add_result_3;
  wire                _zz_when_Fp16Ops_l177_12;
  wire                _zz_when_Fp16Ops_l177_13;
  wire       [4:0]    _zz_when_Fp16Ops_l217_24;
  wire       [4:0]    _zz_when_Fp16Ops_l217_25;
  wire                when_Fp16Ops_l188_6;
  wire                when_Fp16Ops_l190_6;
  wire                when_Fp16Ops_l182_6;
  wire                when_Fp16Ops_l184_6;
  wire                when_Fp16Ops_l174_6;
  wire                when_Fp16Ops_l177_6;
  wire       [10:0]   _zz_when_Fp16Ops_l228_24;
  wire       [10:0]   _zz_when_Fp16Ops_l228_25;
  wire                _zz_when_Fp16Ops_l228_26;
  wire                _zz_when_Fp16Ops_l228_27;
  wire       [4:0]    _zz_when_Fp16Ops_l217_26;
  wire       [4:0]    _zz_when_Fp16Ops_l217_27;
  wire       [12:0]   _zz_when_Fp16Ops_l236_18;
  reg        [12:0]   _zz_when_Fp16Ops_l236_19;
  wire                when_Fp16Ops_l217_6;
  wire                when_Fp16Ops_l228_6;
  reg        [13:0]   _zz_when_Fp16Ops_l236_20;
  wire                when_Fp16Ops_l236_6;
  reg        [3:0]    switch_Fp16Ops_l276_6;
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
  wire                when_Fp16Ops_l259_6;
  wire                when_Fp16Ops_l260_6;
  reg        [13:0]   _zz_when_Fp16Ops_l302_12;
  wire       [10:0]   _zz_when_Fp16Ops_l302_13;
  wire                when_Fp16Ops_l302_6;
  wire       [7:0]    _zz_when_Fp16Ops_l308_6;
  reg        [9:0]    _zz_add_result_3_1;
  wire                when_Fp16Ops_l308_6;
  wire                when_Fp16Ops_l310_6;
  wire                when_Fp16Ops_l176_6;
  wire                when_Fp16Ops_l186_6;
  wire       [15:0]   _zz_when_Fp16Ops_l190_10;
  wire       [15:0]   _zz_when_Fp16Ops_l188_7;
  wire       [15:0]   _zz_when_Fp16Ops_l190_11;
  reg        [15:0]   _zz_sub_result_3;
  wire                _zz_when_Fp16Ops_l177_14;
  wire                _zz_when_Fp16Ops_l177_15;
  wire       [4:0]    _zz_when_Fp16Ops_l217_28;
  wire       [4:0]    _zz_when_Fp16Ops_l217_29;
  wire                when_Fp16Ops_l188_7;
  wire                when_Fp16Ops_l190_7;
  wire                when_Fp16Ops_l182_7;
  wire                when_Fp16Ops_l184_7;
  wire                when_Fp16Ops_l174_7;
  wire                when_Fp16Ops_l177_7;
  wire       [10:0]   _zz_when_Fp16Ops_l228_28;
  wire       [10:0]   _zz_when_Fp16Ops_l228_29;
  wire                _zz_when_Fp16Ops_l228_30;
  wire                _zz_when_Fp16Ops_l228_31;
  wire       [4:0]    _zz_when_Fp16Ops_l217_30;
  wire       [4:0]    _zz_when_Fp16Ops_l217_31;
  wire       [12:0]   _zz_when_Fp16Ops_l236_21;
  reg        [12:0]   _zz_when_Fp16Ops_l236_22;
  wire                when_Fp16Ops_l217_7;
  wire                when_Fp16Ops_l228_7;
  reg        [13:0]   _zz_when_Fp16Ops_l236_23;
  wire                when_Fp16Ops_l236_7;
  reg        [3:0]    switch_Fp16Ops_l276_7;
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
  wire                when_Fp16Ops_l259_7;
  wire                when_Fp16Ops_l260_7;
  reg        [13:0]   _zz_when_Fp16Ops_l302_14;
  wire       [10:0]   _zz_when_Fp16Ops_l302_15;
  wire                when_Fp16Ops_l302_7;
  wire       [7:0]    _zz_when_Fp16Ops_l308_7;
  reg        [9:0]    _zz_sub_result_3_1;
  wire                when_Fp16Ops_l308_7;
  wire                when_Fp16Ops_l310_7;
  wire                when_Fp16Ops_l176_7;
  wire                when_Fp16Ops_l186_7;
  wire       [15:0]   _zz_when_Fp16Ops_l80_22;
  wire       [15:0]   _zz_when_Fp16Ops_l80_23;
  reg        [15:0]   _zz_mul_result_3;
  wire                _zz_mul_result_3_1;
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
  reg        [9:0]    _zz_mul_result_3_2;
  wire                when_Fp16Ops_l132_11;
  wire                when_Fp16Ops_l134_11;
  wire                when_Fp16Ops_l82_11;
  wire                when_Fp16Ops_l84_11;
  wire                when_Fp16Ops_l86_11;
  wire       [15:0]   _zz_when_Fp16Ops_l188_8;
  wire       [15:0]   _zz_when_Fp16Ops_l190_12;
  reg        [15:0]   _zz_add_result_4;
  wire                _zz_when_Fp16Ops_l177_16;
  wire                _zz_when_Fp16Ops_l177_17;
  wire       [4:0]    _zz_when_Fp16Ops_l217_32;
  wire       [4:0]    _zz_when_Fp16Ops_l217_33;
  wire                when_Fp16Ops_l188_8;
  wire                when_Fp16Ops_l190_8;
  wire                when_Fp16Ops_l182_8;
  wire                when_Fp16Ops_l184_8;
  wire                when_Fp16Ops_l174_8;
  wire                when_Fp16Ops_l177_8;
  wire       [10:0]   _zz_when_Fp16Ops_l228_32;
  wire       [10:0]   _zz_when_Fp16Ops_l228_33;
  wire                _zz_when_Fp16Ops_l228_34;
  wire                _zz_when_Fp16Ops_l228_35;
  wire       [4:0]    _zz_when_Fp16Ops_l217_34;
  wire       [4:0]    _zz_when_Fp16Ops_l217_35;
  wire       [12:0]   _zz_when_Fp16Ops_l236_24;
  reg        [12:0]   _zz_when_Fp16Ops_l236_25;
  wire                when_Fp16Ops_l217_8;
  wire                when_Fp16Ops_l228_8;
  reg        [13:0]   _zz_when_Fp16Ops_l236_26;
  wire                when_Fp16Ops_l236_8;
  reg        [3:0]    switch_Fp16Ops_l276_8;
  wire                when_Fp16Ops_l248_8;
  wire                when_Fp16Ops_l249_8;
  wire                when_Fp16Ops_l250_8;
  wire                when_Fp16Ops_l251_8;
  wire                when_Fp16Ops_l252_8;
  wire                when_Fp16Ops_l253_8;
  wire                when_Fp16Ops_l254_8;
  wire                when_Fp16Ops_l255_8;
  wire                when_Fp16Ops_l256_8;
  wire                when_Fp16Ops_l257_8;
  wire                when_Fp16Ops_l258_8;
  wire                when_Fp16Ops_l259_8;
  wire                when_Fp16Ops_l260_8;
  reg        [13:0]   _zz_when_Fp16Ops_l302_16;
  wire       [10:0]   _zz_when_Fp16Ops_l302_17;
  wire                when_Fp16Ops_l302_8;
  wire       [7:0]    _zz_when_Fp16Ops_l308_8;
  reg        [9:0]    _zz_add_result_4_1;
  wire                when_Fp16Ops_l308_8;
  wire                when_Fp16Ops_l310_8;
  wire                when_Fp16Ops_l176_8;
  wire                when_Fp16Ops_l186_8;
  wire       [15:0]   _zz_when_Fp16Ops_l190_13;
  wire       [15:0]   _zz_when_Fp16Ops_l188_9;
  wire       [15:0]   _zz_when_Fp16Ops_l190_14;
  reg        [15:0]   _zz_sub_result_4;
  wire                _zz_when_Fp16Ops_l177_18;
  wire                _zz_when_Fp16Ops_l177_19;
  wire       [4:0]    _zz_when_Fp16Ops_l217_36;
  wire       [4:0]    _zz_when_Fp16Ops_l217_37;
  wire                when_Fp16Ops_l188_9;
  wire                when_Fp16Ops_l190_9;
  wire                when_Fp16Ops_l182_9;
  wire                when_Fp16Ops_l184_9;
  wire                when_Fp16Ops_l174_9;
  wire                when_Fp16Ops_l177_9;
  wire       [10:0]   _zz_when_Fp16Ops_l228_36;
  wire       [10:0]   _zz_when_Fp16Ops_l228_37;
  wire                _zz_when_Fp16Ops_l228_38;
  wire                _zz_when_Fp16Ops_l228_39;
  wire       [4:0]    _zz_when_Fp16Ops_l217_38;
  wire       [4:0]    _zz_when_Fp16Ops_l217_39;
  wire       [12:0]   _zz_when_Fp16Ops_l236_27;
  reg        [12:0]   _zz_when_Fp16Ops_l236_28;
  wire                when_Fp16Ops_l217_9;
  wire                when_Fp16Ops_l228_9;
  reg        [13:0]   _zz_when_Fp16Ops_l236_29;
  wire                when_Fp16Ops_l236_9;
  reg        [3:0]    switch_Fp16Ops_l276_9;
  wire                when_Fp16Ops_l248_9;
  wire                when_Fp16Ops_l249_9;
  wire                when_Fp16Ops_l250_9;
  wire                when_Fp16Ops_l251_9;
  wire                when_Fp16Ops_l252_9;
  wire                when_Fp16Ops_l253_9;
  wire                when_Fp16Ops_l254_9;
  wire                when_Fp16Ops_l255_9;
  wire                when_Fp16Ops_l256_9;
  wire                when_Fp16Ops_l257_9;
  wire                when_Fp16Ops_l258_9;
  wire                when_Fp16Ops_l259_9;
  wire                when_Fp16Ops_l260_9;
  reg        [13:0]   _zz_when_Fp16Ops_l302_18;
  wire       [10:0]   _zz_when_Fp16Ops_l302_19;
  wire                when_Fp16Ops_l302_9;
  wire       [7:0]    _zz_when_Fp16Ops_l308_9;
  reg        [9:0]    _zz_sub_result_4_1;
  wire                when_Fp16Ops_l308_9;
  wire                when_Fp16Ops_l310_9;
  wire                when_Fp16Ops_l176_9;
  wire                when_Fp16Ops_l186_9;
  wire       [15:0]   _zz_when_Fp16Ops_l80_24;
  wire       [15:0]   _zz_when_Fp16Ops_l80_25;
  reg        [15:0]   _zz_mul_result_4;
  wire                _zz_mul_result_4_1;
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
  reg        [9:0]    _zz_mul_result_4_2;
  wire                when_Fp16Ops_l132_12;
  wire                when_Fp16Ops_l134_12;
  wire                when_Fp16Ops_l82_12;
  wire                when_Fp16Ops_l84_12;
  wire                when_Fp16Ops_l86_12;
  wire       [15:0]   _zz_when_Fp16Ops_l188_10;
  wire       [15:0]   _zz_when_Fp16Ops_l190_15;
  reg        [15:0]   _zz_add_result_5;
  wire                _zz_when_Fp16Ops_l177_20;
  wire                _zz_when_Fp16Ops_l177_21;
  wire       [4:0]    _zz_when_Fp16Ops_l217_40;
  wire       [4:0]    _zz_when_Fp16Ops_l217_41;
  wire                when_Fp16Ops_l188_10;
  wire                when_Fp16Ops_l190_10;
  wire                when_Fp16Ops_l182_10;
  wire                when_Fp16Ops_l184_10;
  wire                when_Fp16Ops_l174_10;
  wire                when_Fp16Ops_l177_10;
  wire       [10:0]   _zz_when_Fp16Ops_l228_40;
  wire       [10:0]   _zz_when_Fp16Ops_l228_41;
  wire                _zz_when_Fp16Ops_l228_42;
  wire                _zz_when_Fp16Ops_l228_43;
  wire       [4:0]    _zz_when_Fp16Ops_l217_42;
  wire       [4:0]    _zz_when_Fp16Ops_l217_43;
  wire       [12:0]   _zz_when_Fp16Ops_l236_30;
  reg        [12:0]   _zz_when_Fp16Ops_l236_31;
  wire                when_Fp16Ops_l217_10;
  wire                when_Fp16Ops_l228_10;
  reg        [13:0]   _zz_when_Fp16Ops_l236_32;
  wire                when_Fp16Ops_l236_10;
  reg        [3:0]    switch_Fp16Ops_l276_10;
  wire                when_Fp16Ops_l248_10;
  wire                when_Fp16Ops_l249_10;
  wire                when_Fp16Ops_l250_10;
  wire                when_Fp16Ops_l251_10;
  wire                when_Fp16Ops_l252_10;
  wire                when_Fp16Ops_l253_10;
  wire                when_Fp16Ops_l254_10;
  wire                when_Fp16Ops_l255_10;
  wire                when_Fp16Ops_l256_10;
  wire                when_Fp16Ops_l257_10;
  wire                when_Fp16Ops_l258_10;
  wire                when_Fp16Ops_l259_10;
  wire                when_Fp16Ops_l260_10;
  reg        [13:0]   _zz_when_Fp16Ops_l302_20;
  wire       [10:0]   _zz_when_Fp16Ops_l302_21;
  wire                when_Fp16Ops_l302_10;
  wire       [7:0]    _zz_when_Fp16Ops_l308_10;
  reg        [9:0]    _zz_add_result_5_1;
  wire                when_Fp16Ops_l308_10;
  wire                when_Fp16Ops_l310_10;
  wire                when_Fp16Ops_l176_10;
  wire                when_Fp16Ops_l186_10;
  wire       [15:0]   _zz_when_Fp16Ops_l190_16;
  wire       [15:0]   _zz_when_Fp16Ops_l188_11;
  wire       [15:0]   _zz_when_Fp16Ops_l190_17;
  reg        [15:0]   _zz_sub_result_5;
  wire                _zz_when_Fp16Ops_l177_22;
  wire                _zz_when_Fp16Ops_l177_23;
  wire       [4:0]    _zz_when_Fp16Ops_l217_44;
  wire       [4:0]    _zz_when_Fp16Ops_l217_45;
  wire                when_Fp16Ops_l188_11;
  wire                when_Fp16Ops_l190_11;
  wire                when_Fp16Ops_l182_11;
  wire                when_Fp16Ops_l184_11;
  wire                when_Fp16Ops_l174_11;
  wire                when_Fp16Ops_l177_11;
  wire       [10:0]   _zz_when_Fp16Ops_l228_44;
  wire       [10:0]   _zz_when_Fp16Ops_l228_45;
  wire                _zz_when_Fp16Ops_l228_46;
  wire                _zz_when_Fp16Ops_l228_47;
  wire       [4:0]    _zz_when_Fp16Ops_l217_46;
  wire       [4:0]    _zz_when_Fp16Ops_l217_47;
  wire       [12:0]   _zz_when_Fp16Ops_l236_33;
  reg        [12:0]   _zz_when_Fp16Ops_l236_34;
  wire                when_Fp16Ops_l217_11;
  wire                when_Fp16Ops_l228_11;
  reg        [13:0]   _zz_when_Fp16Ops_l236_35;
  wire                when_Fp16Ops_l236_11;
  reg        [3:0]    switch_Fp16Ops_l276_11;
  wire                when_Fp16Ops_l248_11;
  wire                when_Fp16Ops_l249_11;
  wire                when_Fp16Ops_l250_11;
  wire                when_Fp16Ops_l251_11;
  wire                when_Fp16Ops_l252_11;
  wire                when_Fp16Ops_l253_11;
  wire                when_Fp16Ops_l254_11;
  wire                when_Fp16Ops_l255_11;
  wire                when_Fp16Ops_l256_11;
  wire                when_Fp16Ops_l257_11;
  wire                when_Fp16Ops_l258_11;
  wire                when_Fp16Ops_l259_11;
  wire                when_Fp16Ops_l260_11;
  reg        [13:0]   _zz_when_Fp16Ops_l302_22;
  wire       [10:0]   _zz_when_Fp16Ops_l302_23;
  wire                when_Fp16Ops_l302_11;
  wire       [7:0]    _zz_when_Fp16Ops_l308_11;
  reg        [9:0]    _zz_sub_result_5_1;
  wire                when_Fp16Ops_l308_11;
  wire                when_Fp16Ops_l310_11;
  wire                when_Fp16Ops_l176_11;
  wire                when_Fp16Ops_l186_11;
  wire       [15:0]   _zz_when_Fp16Ops_l80_26;
  wire       [15:0]   _zz_when_Fp16Ops_l80_27;
  reg        [15:0]   _zz_mul_result_5;
  wire                _zz_mul_result_5_1;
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
  reg        [9:0]    _zz_mul_result_5_2;
  wire                when_Fp16Ops_l132_13;
  wire                when_Fp16Ops_l134_13;
  wire                when_Fp16Ops_l82_13;
  wire                when_Fp16Ops_l84_13;
  wire                when_Fp16Ops_l86_13;
  wire       [15:0]   _zz_when_Fp16Ops_l188_12;
  wire       [15:0]   _zz_when_Fp16Ops_l190_18;
  reg        [15:0]   _zz_add_result_6;
  wire                _zz_when_Fp16Ops_l177_24;
  wire                _zz_when_Fp16Ops_l177_25;
  wire       [4:0]    _zz_when_Fp16Ops_l217_48;
  wire       [4:0]    _zz_when_Fp16Ops_l217_49;
  wire                when_Fp16Ops_l188_12;
  wire                when_Fp16Ops_l190_12;
  wire                when_Fp16Ops_l182_12;
  wire                when_Fp16Ops_l184_12;
  wire                when_Fp16Ops_l174_12;
  wire                when_Fp16Ops_l177_12;
  wire       [10:0]   _zz_when_Fp16Ops_l228_48;
  wire       [10:0]   _zz_when_Fp16Ops_l228_49;
  wire                _zz_when_Fp16Ops_l228_50;
  wire                _zz_when_Fp16Ops_l228_51;
  wire       [4:0]    _zz_when_Fp16Ops_l217_50;
  wire       [4:0]    _zz_when_Fp16Ops_l217_51;
  wire       [12:0]   _zz_when_Fp16Ops_l236_36;
  reg        [12:0]   _zz_when_Fp16Ops_l236_37;
  wire                when_Fp16Ops_l217_12;
  wire                when_Fp16Ops_l228_12;
  reg        [13:0]   _zz_when_Fp16Ops_l236_38;
  wire                when_Fp16Ops_l236_12;
  reg        [3:0]    switch_Fp16Ops_l276_12;
  wire                when_Fp16Ops_l248_12;
  wire                when_Fp16Ops_l249_12;
  wire                when_Fp16Ops_l250_12;
  wire                when_Fp16Ops_l251_12;
  wire                when_Fp16Ops_l252_12;
  wire                when_Fp16Ops_l253_12;
  wire                when_Fp16Ops_l254_12;
  wire                when_Fp16Ops_l255_12;
  wire                when_Fp16Ops_l256_12;
  wire                when_Fp16Ops_l257_12;
  wire                when_Fp16Ops_l258_12;
  wire                when_Fp16Ops_l259_12;
  wire                when_Fp16Ops_l260_12;
  reg        [13:0]   _zz_when_Fp16Ops_l302_24;
  wire       [10:0]   _zz_when_Fp16Ops_l302_25;
  wire                when_Fp16Ops_l302_12;
  wire       [7:0]    _zz_when_Fp16Ops_l308_12;
  reg        [9:0]    _zz_add_result_6_1;
  wire                when_Fp16Ops_l308_12;
  wire                when_Fp16Ops_l310_12;
  wire                when_Fp16Ops_l176_12;
  wire                when_Fp16Ops_l186_12;
  wire       [15:0]   _zz_when_Fp16Ops_l190_19;
  wire       [15:0]   _zz_when_Fp16Ops_l188_13;
  wire       [15:0]   _zz_when_Fp16Ops_l190_20;
  reg        [15:0]   _zz_sub_result_6;
  wire                _zz_when_Fp16Ops_l177_26;
  wire                _zz_when_Fp16Ops_l177_27;
  wire       [4:0]    _zz_when_Fp16Ops_l217_52;
  wire       [4:0]    _zz_when_Fp16Ops_l217_53;
  wire                when_Fp16Ops_l188_13;
  wire                when_Fp16Ops_l190_13;
  wire                when_Fp16Ops_l182_13;
  wire                when_Fp16Ops_l184_13;
  wire                when_Fp16Ops_l174_13;
  wire                when_Fp16Ops_l177_13;
  wire       [10:0]   _zz_when_Fp16Ops_l228_52;
  wire       [10:0]   _zz_when_Fp16Ops_l228_53;
  wire                _zz_when_Fp16Ops_l228_54;
  wire                _zz_when_Fp16Ops_l228_55;
  wire       [4:0]    _zz_when_Fp16Ops_l217_54;
  wire       [4:0]    _zz_when_Fp16Ops_l217_55;
  wire       [12:0]   _zz_when_Fp16Ops_l236_39;
  reg        [12:0]   _zz_when_Fp16Ops_l236_40;
  wire                when_Fp16Ops_l217_13;
  wire                when_Fp16Ops_l228_13;
  reg        [13:0]   _zz_when_Fp16Ops_l236_41;
  wire                when_Fp16Ops_l236_13;
  reg        [3:0]    switch_Fp16Ops_l276_13;
  wire                when_Fp16Ops_l248_13;
  wire                when_Fp16Ops_l249_13;
  wire                when_Fp16Ops_l250_13;
  wire                when_Fp16Ops_l251_13;
  wire                when_Fp16Ops_l252_13;
  wire                when_Fp16Ops_l253_13;
  wire                when_Fp16Ops_l254_13;
  wire                when_Fp16Ops_l255_13;
  wire                when_Fp16Ops_l256_13;
  wire                when_Fp16Ops_l257_13;
  wire                when_Fp16Ops_l258_13;
  wire                when_Fp16Ops_l259_13;
  wire                when_Fp16Ops_l260_13;
  reg        [13:0]   _zz_when_Fp16Ops_l302_26;
  wire       [10:0]   _zz_when_Fp16Ops_l302_27;
  wire                when_Fp16Ops_l302_13;
  wire       [7:0]    _zz_when_Fp16Ops_l308_13;
  reg        [9:0]    _zz_sub_result_6_1;
  wire                when_Fp16Ops_l308_13;
  wire                when_Fp16Ops_l310_13;
  wire                when_Fp16Ops_l176_13;
  wire                when_Fp16Ops_l186_13;
  wire       [15:0]   _zz_when_Fp16Ops_l80_28;
  wire       [15:0]   _zz_when_Fp16Ops_l80_29;
  reg        [15:0]   _zz_mul_result_6;
  wire                _zz_mul_result_6_1;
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
  reg        [9:0]    _zz_mul_result_6_2;
  wire                when_Fp16Ops_l132_14;
  wire                when_Fp16Ops_l134_14;
  wire                when_Fp16Ops_l82_14;
  wire                when_Fp16Ops_l84_14;
  wire                when_Fp16Ops_l86_14;
  wire       [15:0]   _zz_when_Fp16Ops_l188_14;
  wire       [15:0]   _zz_when_Fp16Ops_l190_21;
  reg        [15:0]   _zz_add_result_7;
  wire                _zz_when_Fp16Ops_l177_28;
  wire                _zz_when_Fp16Ops_l177_29;
  wire       [4:0]    _zz_when_Fp16Ops_l217_56;
  wire       [4:0]    _zz_when_Fp16Ops_l217_57;
  wire                when_Fp16Ops_l188_14;
  wire                when_Fp16Ops_l190_14;
  wire                when_Fp16Ops_l182_14;
  wire                when_Fp16Ops_l184_14;
  wire                when_Fp16Ops_l174_14;
  wire                when_Fp16Ops_l177_14;
  wire       [10:0]   _zz_when_Fp16Ops_l228_56;
  wire       [10:0]   _zz_when_Fp16Ops_l228_57;
  wire                _zz_when_Fp16Ops_l228_58;
  wire                _zz_when_Fp16Ops_l228_59;
  wire       [4:0]    _zz_when_Fp16Ops_l217_58;
  wire       [4:0]    _zz_when_Fp16Ops_l217_59;
  wire       [12:0]   _zz_when_Fp16Ops_l236_42;
  reg        [12:0]   _zz_when_Fp16Ops_l236_43;
  wire                when_Fp16Ops_l217_14;
  wire                when_Fp16Ops_l228_14;
  reg        [13:0]   _zz_when_Fp16Ops_l236_44;
  wire                when_Fp16Ops_l236_14;
  reg        [3:0]    switch_Fp16Ops_l276_14;
  wire                when_Fp16Ops_l248_14;
  wire                when_Fp16Ops_l249_14;
  wire                when_Fp16Ops_l250_14;
  wire                when_Fp16Ops_l251_14;
  wire                when_Fp16Ops_l252_14;
  wire                when_Fp16Ops_l253_14;
  wire                when_Fp16Ops_l254_14;
  wire                when_Fp16Ops_l255_14;
  wire                when_Fp16Ops_l256_14;
  wire                when_Fp16Ops_l257_14;
  wire                when_Fp16Ops_l258_14;
  wire                when_Fp16Ops_l259_14;
  wire                when_Fp16Ops_l260_14;
  reg        [13:0]   _zz_when_Fp16Ops_l302_28;
  wire       [10:0]   _zz_when_Fp16Ops_l302_29;
  wire                when_Fp16Ops_l302_14;
  wire       [7:0]    _zz_when_Fp16Ops_l308_14;
  reg        [9:0]    _zz_add_result_7_1;
  wire                when_Fp16Ops_l308_14;
  wire                when_Fp16Ops_l310_14;
  wire                when_Fp16Ops_l176_14;
  wire                when_Fp16Ops_l186_14;
  wire       [15:0]   _zz_when_Fp16Ops_l190_22;
  wire       [15:0]   _zz_when_Fp16Ops_l188_15;
  wire       [15:0]   _zz_when_Fp16Ops_l190_23;
  reg        [15:0]   _zz_sub_result_7;
  wire                _zz_when_Fp16Ops_l177_30;
  wire                _zz_when_Fp16Ops_l177_31;
  wire       [4:0]    _zz_when_Fp16Ops_l217_60;
  wire       [4:0]    _zz_when_Fp16Ops_l217_61;
  wire                when_Fp16Ops_l188_15;
  wire                when_Fp16Ops_l190_15;
  wire                when_Fp16Ops_l182_15;
  wire                when_Fp16Ops_l184_15;
  wire                when_Fp16Ops_l174_15;
  wire                when_Fp16Ops_l177_15;
  wire       [10:0]   _zz_when_Fp16Ops_l228_60;
  wire       [10:0]   _zz_when_Fp16Ops_l228_61;
  wire                _zz_when_Fp16Ops_l228_62;
  wire                _zz_when_Fp16Ops_l228_63;
  wire       [4:0]    _zz_when_Fp16Ops_l217_62;
  wire       [4:0]    _zz_when_Fp16Ops_l217_63;
  wire       [12:0]   _zz_when_Fp16Ops_l236_45;
  reg        [12:0]   _zz_when_Fp16Ops_l236_46;
  wire                when_Fp16Ops_l217_15;
  wire                when_Fp16Ops_l228_15;
  reg        [13:0]   _zz_when_Fp16Ops_l236_47;
  wire                when_Fp16Ops_l236_15;
  reg        [3:0]    switch_Fp16Ops_l276_15;
  wire                when_Fp16Ops_l248_15;
  wire                when_Fp16Ops_l249_15;
  wire                when_Fp16Ops_l250_15;
  wire                when_Fp16Ops_l251_15;
  wire                when_Fp16Ops_l252_15;
  wire                when_Fp16Ops_l253_15;
  wire                when_Fp16Ops_l254_15;
  wire                when_Fp16Ops_l255_15;
  wire                when_Fp16Ops_l256_15;
  wire                when_Fp16Ops_l257_15;
  wire                when_Fp16Ops_l258_15;
  wire                when_Fp16Ops_l259_15;
  wire                when_Fp16Ops_l260_15;
  reg        [13:0]   _zz_when_Fp16Ops_l302_30;
  wire       [10:0]   _zz_when_Fp16Ops_l302_31;
  wire                when_Fp16Ops_l302_15;
  wire       [7:0]    _zz_when_Fp16Ops_l308_15;
  reg        [9:0]    _zz_sub_result_7_1;
  wire                when_Fp16Ops_l308_15;
  wire                when_Fp16Ops_l310_15;
  wire                when_Fp16Ops_l176_15;
  wire                when_Fp16Ops_l186_15;
  wire       [15:0]   _zz_when_Fp16Ops_l80_30;
  wire       [15:0]   _zz_when_Fp16Ops_l80_31;
  reg        [15:0]   _zz_mul_result_7;
  wire                _zz_mul_result_7_1;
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
  reg        [9:0]    _zz_mul_result_7_2;
  wire                when_Fp16Ops_l132_15;
  wire                when_Fp16Ops_l134_15;
  wire                when_Fp16Ops_l82_15;
  wire                when_Fp16Ops_l84_15;
  wire                when_Fp16Ops_l86_15;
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
  reg        [31:0]   s0_fp32_result_0;
  reg        [31:0]   s0_fp32_result_1;
  reg        [31:0]   s0_fp32_result_2;
  reg        [31:0]   s0_fp32_result_3;
  reg        [31:0]   s0_fp32_result_4;
  reg        [31:0]   s0_fp32_result_5;
  reg        [31:0]   s0_fp32_result_6;
  reg        [31:0]   s0_fp32_result_7;
  wire       [31:0]   fp32_add_r_0;
  wire       [31:0]   fp32_add_r_1;
  wire       [31:0]   fp32_add_r_2;
  wire       [31:0]   fp32_add_r_3;
  wire       [31:0]   fp32_add_r_4;
  wire       [31:0]   fp32_add_r_5;
  wire       [31:0]   fp32_add_r_6;
  wire       [31:0]   fp32_add_r_7;
  wire       [31:0]   fp32_sub_r_0;
  wire       [31:0]   fp32_sub_r_1;
  wire       [31:0]   fp32_sub_r_2;
  wire       [31:0]   fp32_sub_r_3;
  wire       [31:0]   fp32_sub_r_4;
  wire       [31:0]   fp32_sub_r_5;
  wire       [31:0]   fp32_sub_r_6;
  wire       [31:0]   fp32_sub_r_7;
  wire       [31:0]   fp32_mul_r_0;
  wire       [31:0]   fp32_mul_r_1;
  wire       [31:0]   fp32_mul_r_2;
  wire       [31:0]   fp32_mul_r_3;
  wire       [31:0]   fp32_mul_r_4;
  wire       [31:0]   fp32_mul_r_5;
  wire       [31:0]   fp32_mul_r_6;
  wire       [31:0]   fp32_mul_r_7;
  wire       [31:0]   fp32_max_r_0;
  wire       [31:0]   fp32_max_r_1;
  wire       [31:0]   fp32_max_r_2;
  wire       [31:0]   fp32_max_r_3;
  wire       [31:0]   fp32_max_r_4;
  wire       [31:0]   fp32_max_r_5;
  wire       [31:0]   fp32_max_r_6;
  wire       [31:0]   fp32_max_r_7;
  wire       [31:0]   fp32_min_r_0;
  wire       [31:0]   fp32_min_r_1;
  wire       [31:0]   fp32_min_r_2;
  wire       [31:0]   fp32_min_r_3;
  wire       [31:0]   fp32_min_r_4;
  wire       [31:0]   fp32_min_r_5;
  wire       [31:0]   fp32_min_r_6;
  wire       [31:0]   fp32_min_r_7;
  wire       [31:0]   fp32_scale_r_0;
  wire       [31:0]   fp32_scale_r_1;
  wire       [31:0]   fp32_scale_r_2;
  wire       [31:0]   fp32_scale_r_3;
  wire       [31:0]   fp32_scale_r_4;
  wire       [31:0]   fp32_scale_r_5;
  wire       [31:0]   fp32_scale_r_6;
  wire       [31:0]   fp32_scale_r_7;
  reg        [31:0]   _zz_fp32_add_r_0;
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
  wire       [15:0]   _zz_when_Fp16Ops_l331;
  wire       [7:0]    _zz_when_Fp16Ops_l331_1;
  wire                _zz_when_Fp16Ops_l331_2;
  wire       [7:0]    _zz_when_Fp16Ops_l331_3;
  wire       [3:0]    _zz_when_Fp16Ops_l331_4;
  wire                _zz_when_Fp16Ops_l331_5;
  wire       [3:0]    _zz_when_Fp16Ops_l331_6;
  reg        [2:0]    _zz_when_Fp16Ops_l609_4;
  wire                when_Fp16Ops_l331;
  wire                when_Fp16Ops_l333;
  wire                when_Fp16Ops_l335;
  wire                when_Fp16Ops_l337;
  wire       [3:0]    _zz_when_Fp16Ops_l609_5;
  wire       [4:0]    _zz_when_Fp16Ops_l609_6;
  wire       [15:0]   _zz_when_Fp16Ops_l331_7;
  wire       [7:0]    _zz_when_Fp16Ops_l331_8;
  wire                _zz_when_Fp16Ops_l609_7;
  wire       [7:0]    _zz_when_Fp16Ops_l331_9;
  wire       [3:0]    _zz_when_Fp16Ops_l331_10;
  wire                _zz_when_Fp16Ops_l331_11;
  wire       [3:0]    _zz_when_Fp16Ops_l331_12;
  reg        [2:0]    _zz_when_Fp16Ops_l609_8;
  wire                when_Fp16Ops_l331_1;
  wire                when_Fp16Ops_l333_1;
  wire                when_Fp16Ops_l335_1;
  wire                when_Fp16Ops_l337_1;
  wire       [3:0]    _zz_when_Fp16Ops_l609_9;
  wire       [5:0]    _zz_when_Fp16Ops_l609_10;
  reg        [26:0]   _zz_when_Fp16Ops_l626;
  wire                when_Fp16Ops_l609;
  wire                when_Fp16Ops_l611;
  wire       [23:0]   _zz_when_Fp16Ops_l626_1;
  wire                when_Fp16Ops_l626;
  wire       [9:0]    _zz_when_Fp16Ops_l632;
  reg        [22:0]   _zz_fp32_add_r_0_1;
  wire                when_Fp16Ops_l632;
  wire                when_Fp16Ops_l634;
  wire                when_Fp16Ops_l520;
  wire                when_Fp16Ops_l530;
  wire       [31:0]   _zz_when_Fp16Ops_l534;
  reg        [31:0]   _zz_fp32_sub_r_0;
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
  wire       [15:0]   _zz_when_Fp16Ops_l331_13;
  wire       [7:0]    _zz_when_Fp16Ops_l331_14;
  wire                _zz_when_Fp16Ops_l331_15;
  wire       [7:0]    _zz_when_Fp16Ops_l331_16;
  wire       [3:0]    _zz_when_Fp16Ops_l331_17;
  wire                _zz_when_Fp16Ops_l331_18;
  wire       [3:0]    _zz_when_Fp16Ops_l331_19;
  reg        [2:0]    _zz_when_Fp16Ops_l609_15;
  wire                when_Fp16Ops_l331_2;
  wire                when_Fp16Ops_l333_2;
  wire                when_Fp16Ops_l335_2;
  wire                when_Fp16Ops_l337_2;
  wire       [3:0]    _zz_when_Fp16Ops_l609_16;
  wire       [4:0]    _zz_when_Fp16Ops_l609_17;
  wire       [15:0]   _zz_when_Fp16Ops_l331_20;
  wire       [7:0]    _zz_when_Fp16Ops_l331_21;
  wire                _zz_when_Fp16Ops_l609_18;
  wire       [7:0]    _zz_when_Fp16Ops_l331_22;
  wire       [3:0]    _zz_when_Fp16Ops_l331_23;
  wire                _zz_when_Fp16Ops_l331_24;
  wire       [3:0]    _zz_when_Fp16Ops_l331_25;
  reg        [2:0]    _zz_when_Fp16Ops_l609_19;
  wire                when_Fp16Ops_l331_3;
  wire                when_Fp16Ops_l333_3;
  wire                when_Fp16Ops_l335_3;
  wire                when_Fp16Ops_l337_3;
  wire       [3:0]    _zz_when_Fp16Ops_l609_20;
  wire       [5:0]    _zz_when_Fp16Ops_l609_21;
  reg        [26:0]   _zz_when_Fp16Ops_l626_2;
  wire                when_Fp16Ops_l609_1;
  wire                when_Fp16Ops_l611_1;
  wire       [23:0]   _zz_when_Fp16Ops_l626_3;
  wire                when_Fp16Ops_l626_1;
  wire       [9:0]    _zz_when_Fp16Ops_l632_1;
  reg        [22:0]   _zz_fp32_sub_r_0_1;
  wire                when_Fp16Ops_l632_1;
  wire                when_Fp16Ops_l634_1;
  wire                when_Fp16Ops_l520_1;
  wire                when_Fp16Ops_l530_1;
  reg        [31:0]   _zz_fp32_mul_r_0;
  wire                _zz_fp32_mul_r_0_1;
  wire                when_Fp16Ops_l741;
  wire       [47:0]   _zz_when_Fp16Ops_l763;
  wire                when_Fp16Ops_l763;
  reg        [22:0]   _zz_when_Fp16Ops_l776;
  reg                 _zz_when_Fp16Ops_l776_1;
  wire       [23:0]   _zz_when_Fp16Ops_l776_2;
  wire                when_Fp16Ops_l776;
  wire       [9:0]    _zz_when_Fp16Ops_l779;
  reg        [22:0]   _zz_fp32_mul_r_0_2;
  wire                when_Fp16Ops_l779;
  wire                when_Fp16Ops_l781;
  wire                when_Fp16Ops_l743;
  wire                when_Fp16Ops_l745;
  wire                when_Fp16Ops_l747;
  wire                _zz_when_Fp16Ops_l720;
  wire                _zz_when_Fp16Ops_l720_1;
  wire       [30:0]   _zz_fp32_max_r_0;
  wire       [30:0]   _zz_fp32_max_r_0_1;
  wire                _zz_when_Fp16Ops_l718;
  wire                _zz_when_Fp16Ops_l718_1;
  reg                 _zz_fp32_max_r_0_2;
  wire                when_Fp16Ops_l716;
  wire                when_Fp16Ops_l718;
  wire                when_Fp16Ops_l720;
  wire                when_Fp16Ops_l723;
  wire                when_Fp16Ops_l725;
  wire                _zz_when_Fp16Ops_l720_2;
  wire                _zz_when_Fp16Ops_l720_3;
  wire       [30:0]   _zz_fp32_min_r_0;
  wire       [30:0]   _zz_fp32_min_r_0_1;
  wire                _zz_when_Fp16Ops_l718_2;
  wire                _zz_when_Fp16Ops_l718_3;
  reg                 _zz_fp32_min_r_0_2;
  wire                when_Fp16Ops_l716_1;
  wire                when_Fp16Ops_l718_1;
  wire                when_Fp16Ops_l720_1;
  wire                when_Fp16Ops_l723_1;
  wire                when_Fp16Ops_l725_1;
  reg        [31:0]   _zz_fp32_scale_r_0;
  wire                _zz_fp32_scale_r_0_1;
  wire                when_Fp16Ops_l741_1;
  wire       [47:0]   _zz_when_Fp16Ops_l763_1;
  wire                when_Fp16Ops_l763_1;
  reg        [22:0]   _zz_when_Fp16Ops_l776_3;
  reg                 _zz_when_Fp16Ops_l776_4;
  wire       [23:0]   _zz_when_Fp16Ops_l776_5;
  wire                when_Fp16Ops_l776_1;
  wire       [9:0]    _zz_when_Fp16Ops_l779_1;
  reg        [22:0]   _zz_fp32_scale_r_0_2;
  wire                when_Fp16Ops_l779_1;
  wire                when_Fp16Ops_l781_1;
  wire                when_Fp16Ops_l743_1;
  wire                when_Fp16Ops_l745_1;
  wire                when_Fp16Ops_l747_1;
  reg        [31:0]   _zz_fp32_add_r_1;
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
  wire       [15:0]   _zz_when_Fp16Ops_l331_26;
  wire       [7:0]    _zz_when_Fp16Ops_l331_27;
  wire                _zz_when_Fp16Ops_l331_28;
  wire       [7:0]    _zz_when_Fp16Ops_l331_29;
  wire       [3:0]    _zz_when_Fp16Ops_l331_30;
  wire                _zz_when_Fp16Ops_l331_31;
  wire       [3:0]    _zz_when_Fp16Ops_l331_32;
  reg        [2:0]    _zz_when_Fp16Ops_l609_26;
  wire                when_Fp16Ops_l331_4;
  wire                when_Fp16Ops_l333_4;
  wire                when_Fp16Ops_l335_4;
  wire                when_Fp16Ops_l337_4;
  wire       [3:0]    _zz_when_Fp16Ops_l609_27;
  wire       [4:0]    _zz_when_Fp16Ops_l609_28;
  wire       [15:0]   _zz_when_Fp16Ops_l331_33;
  wire       [7:0]    _zz_when_Fp16Ops_l331_34;
  wire                _zz_when_Fp16Ops_l609_29;
  wire       [7:0]    _zz_when_Fp16Ops_l331_35;
  wire       [3:0]    _zz_when_Fp16Ops_l331_36;
  wire                _zz_when_Fp16Ops_l331_37;
  wire       [3:0]    _zz_when_Fp16Ops_l331_38;
  reg        [2:0]    _zz_when_Fp16Ops_l609_30;
  wire                when_Fp16Ops_l331_5;
  wire                when_Fp16Ops_l333_5;
  wire                when_Fp16Ops_l335_5;
  wire                when_Fp16Ops_l337_5;
  wire       [3:0]    _zz_when_Fp16Ops_l609_31;
  wire       [5:0]    _zz_when_Fp16Ops_l609_32;
  reg        [26:0]   _zz_when_Fp16Ops_l626_4;
  wire                when_Fp16Ops_l609_2;
  wire                when_Fp16Ops_l611_2;
  wire       [23:0]   _zz_when_Fp16Ops_l626_5;
  wire                when_Fp16Ops_l626_2;
  wire       [9:0]    _zz_when_Fp16Ops_l632_2;
  reg        [22:0]   _zz_fp32_add_r_1_1;
  wire                when_Fp16Ops_l632_2;
  wire                when_Fp16Ops_l634_2;
  wire                when_Fp16Ops_l520_2;
  wire                when_Fp16Ops_l530_2;
  wire       [31:0]   _zz_when_Fp16Ops_l534_1;
  reg        [31:0]   _zz_fp32_sub_r_1;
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
  wire       [15:0]   _zz_when_Fp16Ops_l331_39;
  wire       [7:0]    _zz_when_Fp16Ops_l331_40;
  wire                _zz_when_Fp16Ops_l331_41;
  wire       [7:0]    _zz_when_Fp16Ops_l331_42;
  wire       [3:0]    _zz_when_Fp16Ops_l331_43;
  wire                _zz_when_Fp16Ops_l331_44;
  wire       [3:0]    _zz_when_Fp16Ops_l331_45;
  reg        [2:0]    _zz_when_Fp16Ops_l609_37;
  wire                when_Fp16Ops_l331_6;
  wire                when_Fp16Ops_l333_6;
  wire                when_Fp16Ops_l335_6;
  wire                when_Fp16Ops_l337_6;
  wire       [3:0]    _zz_when_Fp16Ops_l609_38;
  wire       [4:0]    _zz_when_Fp16Ops_l609_39;
  wire       [15:0]   _zz_when_Fp16Ops_l331_46;
  wire       [7:0]    _zz_when_Fp16Ops_l331_47;
  wire                _zz_when_Fp16Ops_l609_40;
  wire       [7:0]    _zz_when_Fp16Ops_l331_48;
  wire       [3:0]    _zz_when_Fp16Ops_l331_49;
  wire                _zz_when_Fp16Ops_l331_50;
  wire       [3:0]    _zz_when_Fp16Ops_l331_51;
  reg        [2:0]    _zz_when_Fp16Ops_l609_41;
  wire                when_Fp16Ops_l331_7;
  wire                when_Fp16Ops_l333_7;
  wire                when_Fp16Ops_l335_7;
  wire                when_Fp16Ops_l337_7;
  wire       [3:0]    _zz_when_Fp16Ops_l609_42;
  wire       [5:0]    _zz_when_Fp16Ops_l609_43;
  reg        [26:0]   _zz_when_Fp16Ops_l626_6;
  wire                when_Fp16Ops_l609_3;
  wire                when_Fp16Ops_l611_3;
  wire       [23:0]   _zz_when_Fp16Ops_l626_7;
  wire                when_Fp16Ops_l626_3;
  wire       [9:0]    _zz_when_Fp16Ops_l632_3;
  reg        [22:0]   _zz_fp32_sub_r_1_1;
  wire                when_Fp16Ops_l632_3;
  wire                when_Fp16Ops_l634_3;
  wire                when_Fp16Ops_l520_3;
  wire                when_Fp16Ops_l530_3;
  reg        [31:0]   _zz_fp32_mul_r_1;
  wire                _zz_fp32_mul_r_1_1;
  wire                when_Fp16Ops_l741_2;
  wire       [47:0]   _zz_when_Fp16Ops_l763_2;
  wire                when_Fp16Ops_l763_2;
  reg        [22:0]   _zz_when_Fp16Ops_l776_6;
  reg                 _zz_when_Fp16Ops_l776_7;
  wire       [23:0]   _zz_when_Fp16Ops_l776_8;
  wire                when_Fp16Ops_l776_2;
  wire       [9:0]    _zz_when_Fp16Ops_l779_2;
  reg        [22:0]   _zz_fp32_mul_r_1_2;
  wire                when_Fp16Ops_l779_2;
  wire                when_Fp16Ops_l781_2;
  wire                when_Fp16Ops_l743_2;
  wire                when_Fp16Ops_l745_2;
  wire                when_Fp16Ops_l747_2;
  wire                _zz_when_Fp16Ops_l720_4;
  wire                _zz_when_Fp16Ops_l720_5;
  wire       [30:0]   _zz_fp32_max_r_1;
  wire       [30:0]   _zz_fp32_max_r_1_1;
  wire                _zz_when_Fp16Ops_l718_4;
  wire                _zz_when_Fp16Ops_l718_5;
  reg                 _zz_fp32_max_r_1_2;
  wire                when_Fp16Ops_l716_2;
  wire                when_Fp16Ops_l718_2;
  wire                when_Fp16Ops_l720_2;
  wire                when_Fp16Ops_l723_2;
  wire                when_Fp16Ops_l725_2;
  wire                _zz_when_Fp16Ops_l720_6;
  wire                _zz_when_Fp16Ops_l720_7;
  wire       [30:0]   _zz_fp32_min_r_1;
  wire       [30:0]   _zz_fp32_min_r_1_1;
  wire                _zz_when_Fp16Ops_l718_6;
  wire                _zz_when_Fp16Ops_l718_7;
  reg                 _zz_fp32_min_r_1_2;
  wire                when_Fp16Ops_l716_3;
  wire                when_Fp16Ops_l718_3;
  wire                when_Fp16Ops_l720_3;
  wire                when_Fp16Ops_l723_3;
  wire                when_Fp16Ops_l725_3;
  reg        [31:0]   _zz_fp32_scale_r_1;
  wire                _zz_fp32_scale_r_1_1;
  wire                when_Fp16Ops_l741_3;
  wire       [47:0]   _zz_when_Fp16Ops_l763_3;
  wire                when_Fp16Ops_l763_3;
  reg        [22:0]   _zz_when_Fp16Ops_l776_9;
  reg                 _zz_when_Fp16Ops_l776_10;
  wire       [23:0]   _zz_when_Fp16Ops_l776_11;
  wire                when_Fp16Ops_l776_3;
  wire       [9:0]    _zz_when_Fp16Ops_l779_3;
  reg        [22:0]   _zz_fp32_scale_r_1_2;
  wire                when_Fp16Ops_l779_3;
  wire                when_Fp16Ops_l781_3;
  wire                when_Fp16Ops_l743_3;
  wire                when_Fp16Ops_l745_3;
  wire                when_Fp16Ops_l747_3;
  reg        [31:0]   _zz_fp32_add_r_2;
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
  wire       [15:0]   _zz_when_Fp16Ops_l331_52;
  wire       [7:0]    _zz_when_Fp16Ops_l331_53;
  wire                _zz_when_Fp16Ops_l331_54;
  wire       [7:0]    _zz_when_Fp16Ops_l331_55;
  wire       [3:0]    _zz_when_Fp16Ops_l331_56;
  wire                _zz_when_Fp16Ops_l331_57;
  wire       [3:0]    _zz_when_Fp16Ops_l331_58;
  reg        [2:0]    _zz_when_Fp16Ops_l609_48;
  wire                when_Fp16Ops_l331_8;
  wire                when_Fp16Ops_l333_8;
  wire                when_Fp16Ops_l335_8;
  wire                when_Fp16Ops_l337_8;
  wire       [3:0]    _zz_when_Fp16Ops_l609_49;
  wire       [4:0]    _zz_when_Fp16Ops_l609_50;
  wire       [15:0]   _zz_when_Fp16Ops_l331_59;
  wire       [7:0]    _zz_when_Fp16Ops_l331_60;
  wire                _zz_when_Fp16Ops_l609_51;
  wire       [7:0]    _zz_when_Fp16Ops_l331_61;
  wire       [3:0]    _zz_when_Fp16Ops_l331_62;
  wire                _zz_when_Fp16Ops_l331_63;
  wire       [3:0]    _zz_when_Fp16Ops_l331_64;
  reg        [2:0]    _zz_when_Fp16Ops_l609_52;
  wire                when_Fp16Ops_l331_9;
  wire                when_Fp16Ops_l333_9;
  wire                when_Fp16Ops_l335_9;
  wire                when_Fp16Ops_l337_9;
  wire       [3:0]    _zz_when_Fp16Ops_l609_53;
  wire       [5:0]    _zz_when_Fp16Ops_l609_54;
  reg        [26:0]   _zz_when_Fp16Ops_l626_8;
  wire                when_Fp16Ops_l609_4;
  wire                when_Fp16Ops_l611_4;
  wire       [23:0]   _zz_when_Fp16Ops_l626_9;
  wire                when_Fp16Ops_l626_4;
  wire       [9:0]    _zz_when_Fp16Ops_l632_4;
  reg        [22:0]   _zz_fp32_add_r_2_1;
  wire                when_Fp16Ops_l632_4;
  wire                when_Fp16Ops_l634_4;
  wire                when_Fp16Ops_l520_4;
  wire                when_Fp16Ops_l530_4;
  wire       [31:0]   _zz_when_Fp16Ops_l534_2;
  reg        [31:0]   _zz_fp32_sub_r_2;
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
  wire       [15:0]   _zz_when_Fp16Ops_l331_65;
  wire       [7:0]    _zz_when_Fp16Ops_l331_66;
  wire                _zz_when_Fp16Ops_l331_67;
  wire       [7:0]    _zz_when_Fp16Ops_l331_68;
  wire       [3:0]    _zz_when_Fp16Ops_l331_69;
  wire                _zz_when_Fp16Ops_l331_70;
  wire       [3:0]    _zz_when_Fp16Ops_l331_71;
  reg        [2:0]    _zz_when_Fp16Ops_l609_59;
  wire                when_Fp16Ops_l331_10;
  wire                when_Fp16Ops_l333_10;
  wire                when_Fp16Ops_l335_10;
  wire                when_Fp16Ops_l337_10;
  wire       [3:0]    _zz_when_Fp16Ops_l609_60;
  wire       [4:0]    _zz_when_Fp16Ops_l609_61;
  wire       [15:0]   _zz_when_Fp16Ops_l331_72;
  wire       [7:0]    _zz_when_Fp16Ops_l331_73;
  wire                _zz_when_Fp16Ops_l609_62;
  wire       [7:0]    _zz_when_Fp16Ops_l331_74;
  wire       [3:0]    _zz_when_Fp16Ops_l331_75;
  wire                _zz_when_Fp16Ops_l331_76;
  wire       [3:0]    _zz_when_Fp16Ops_l331_77;
  reg        [2:0]    _zz_when_Fp16Ops_l609_63;
  wire                when_Fp16Ops_l331_11;
  wire                when_Fp16Ops_l333_11;
  wire                when_Fp16Ops_l335_11;
  wire                when_Fp16Ops_l337_11;
  wire       [3:0]    _zz_when_Fp16Ops_l609_64;
  wire       [5:0]    _zz_when_Fp16Ops_l609_65;
  reg        [26:0]   _zz_when_Fp16Ops_l626_10;
  wire                when_Fp16Ops_l609_5;
  wire                when_Fp16Ops_l611_5;
  wire       [23:0]   _zz_when_Fp16Ops_l626_11;
  wire                when_Fp16Ops_l626_5;
  wire       [9:0]    _zz_when_Fp16Ops_l632_5;
  reg        [22:0]   _zz_fp32_sub_r_2_1;
  wire                when_Fp16Ops_l632_5;
  wire                when_Fp16Ops_l634_5;
  wire                when_Fp16Ops_l520_5;
  wire                when_Fp16Ops_l530_5;
  reg        [31:0]   _zz_fp32_mul_r_2;
  wire                _zz_fp32_mul_r_2_1;
  wire                when_Fp16Ops_l741_4;
  wire       [47:0]   _zz_when_Fp16Ops_l763_4;
  wire                when_Fp16Ops_l763_4;
  reg        [22:0]   _zz_when_Fp16Ops_l776_12;
  reg                 _zz_when_Fp16Ops_l776_13;
  wire       [23:0]   _zz_when_Fp16Ops_l776_14;
  wire                when_Fp16Ops_l776_4;
  wire       [9:0]    _zz_when_Fp16Ops_l779_4;
  reg        [22:0]   _zz_fp32_mul_r_2_2;
  wire                when_Fp16Ops_l779_4;
  wire                when_Fp16Ops_l781_4;
  wire                when_Fp16Ops_l743_4;
  wire                when_Fp16Ops_l745_4;
  wire                when_Fp16Ops_l747_4;
  wire                _zz_when_Fp16Ops_l720_8;
  wire                _zz_when_Fp16Ops_l720_9;
  wire       [30:0]   _zz_fp32_max_r_2;
  wire       [30:0]   _zz_fp32_max_r_2_1;
  wire                _zz_when_Fp16Ops_l718_8;
  wire                _zz_when_Fp16Ops_l718_9;
  reg                 _zz_fp32_max_r_2_2;
  wire                when_Fp16Ops_l716_4;
  wire                when_Fp16Ops_l718_4;
  wire                when_Fp16Ops_l720_4;
  wire                when_Fp16Ops_l723_4;
  wire                when_Fp16Ops_l725_4;
  wire                _zz_when_Fp16Ops_l720_10;
  wire                _zz_when_Fp16Ops_l720_11;
  wire       [30:0]   _zz_fp32_min_r_2;
  wire       [30:0]   _zz_fp32_min_r_2_1;
  wire                _zz_when_Fp16Ops_l718_10;
  wire                _zz_when_Fp16Ops_l718_11;
  reg                 _zz_fp32_min_r_2_2;
  wire                when_Fp16Ops_l716_5;
  wire                when_Fp16Ops_l718_5;
  wire                when_Fp16Ops_l720_5;
  wire                when_Fp16Ops_l723_5;
  wire                when_Fp16Ops_l725_5;
  reg        [31:0]   _zz_fp32_scale_r_2;
  wire                _zz_fp32_scale_r_2_1;
  wire                when_Fp16Ops_l741_5;
  wire       [47:0]   _zz_when_Fp16Ops_l763_5;
  wire                when_Fp16Ops_l763_5;
  reg        [22:0]   _zz_when_Fp16Ops_l776_15;
  reg                 _zz_when_Fp16Ops_l776_16;
  wire       [23:0]   _zz_when_Fp16Ops_l776_17;
  wire                when_Fp16Ops_l776_5;
  wire       [9:0]    _zz_when_Fp16Ops_l779_5;
  reg        [22:0]   _zz_fp32_scale_r_2_2;
  wire                when_Fp16Ops_l779_5;
  wire                when_Fp16Ops_l781_5;
  wire                when_Fp16Ops_l743_5;
  wire                when_Fp16Ops_l745_5;
  wire                when_Fp16Ops_l747_5;
  reg        [31:0]   _zz_fp32_add_r_3;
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
  wire       [15:0]   _zz_when_Fp16Ops_l331_78;
  wire       [7:0]    _zz_when_Fp16Ops_l331_79;
  wire                _zz_when_Fp16Ops_l331_80;
  wire       [7:0]    _zz_when_Fp16Ops_l331_81;
  wire       [3:0]    _zz_when_Fp16Ops_l331_82;
  wire                _zz_when_Fp16Ops_l331_83;
  wire       [3:0]    _zz_when_Fp16Ops_l331_84;
  reg        [2:0]    _zz_when_Fp16Ops_l609_70;
  wire                when_Fp16Ops_l331_12;
  wire                when_Fp16Ops_l333_12;
  wire                when_Fp16Ops_l335_12;
  wire                when_Fp16Ops_l337_12;
  wire       [3:0]    _zz_when_Fp16Ops_l609_71;
  wire       [4:0]    _zz_when_Fp16Ops_l609_72;
  wire       [15:0]   _zz_when_Fp16Ops_l331_85;
  wire       [7:0]    _zz_when_Fp16Ops_l331_86;
  wire                _zz_when_Fp16Ops_l609_73;
  wire       [7:0]    _zz_when_Fp16Ops_l331_87;
  wire       [3:0]    _zz_when_Fp16Ops_l331_88;
  wire                _zz_when_Fp16Ops_l331_89;
  wire       [3:0]    _zz_when_Fp16Ops_l331_90;
  reg        [2:0]    _zz_when_Fp16Ops_l609_74;
  wire                when_Fp16Ops_l331_13;
  wire                when_Fp16Ops_l333_13;
  wire                when_Fp16Ops_l335_13;
  wire                when_Fp16Ops_l337_13;
  wire       [3:0]    _zz_when_Fp16Ops_l609_75;
  wire       [5:0]    _zz_when_Fp16Ops_l609_76;
  reg        [26:0]   _zz_when_Fp16Ops_l626_12;
  wire                when_Fp16Ops_l609_6;
  wire                when_Fp16Ops_l611_6;
  wire       [23:0]   _zz_when_Fp16Ops_l626_13;
  wire                when_Fp16Ops_l626_6;
  wire       [9:0]    _zz_when_Fp16Ops_l632_6;
  reg        [22:0]   _zz_fp32_add_r_3_1;
  wire                when_Fp16Ops_l632_6;
  wire                when_Fp16Ops_l634_6;
  wire                when_Fp16Ops_l520_6;
  wire                when_Fp16Ops_l530_6;
  wire       [31:0]   _zz_when_Fp16Ops_l534_3;
  reg        [31:0]   _zz_fp32_sub_r_3;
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
  wire       [15:0]   _zz_when_Fp16Ops_l331_91;
  wire       [7:0]    _zz_when_Fp16Ops_l331_92;
  wire                _zz_when_Fp16Ops_l331_93;
  wire       [7:0]    _zz_when_Fp16Ops_l331_94;
  wire       [3:0]    _zz_when_Fp16Ops_l331_95;
  wire                _zz_when_Fp16Ops_l331_96;
  wire       [3:0]    _zz_when_Fp16Ops_l331_97;
  reg        [2:0]    _zz_when_Fp16Ops_l609_81;
  wire                when_Fp16Ops_l331_14;
  wire                when_Fp16Ops_l333_14;
  wire                when_Fp16Ops_l335_14;
  wire                when_Fp16Ops_l337_14;
  wire       [3:0]    _zz_when_Fp16Ops_l609_82;
  wire       [4:0]    _zz_when_Fp16Ops_l609_83;
  wire       [15:0]   _zz_when_Fp16Ops_l331_98;
  wire       [7:0]    _zz_when_Fp16Ops_l331_99;
  wire                _zz_when_Fp16Ops_l609_84;
  wire       [7:0]    _zz_when_Fp16Ops_l331_100;
  wire       [3:0]    _zz_when_Fp16Ops_l331_101;
  wire                _zz_when_Fp16Ops_l331_102;
  wire       [3:0]    _zz_when_Fp16Ops_l331_103;
  reg        [2:0]    _zz_when_Fp16Ops_l609_85;
  wire                when_Fp16Ops_l331_15;
  wire                when_Fp16Ops_l333_15;
  wire                when_Fp16Ops_l335_15;
  wire                when_Fp16Ops_l337_15;
  wire       [3:0]    _zz_when_Fp16Ops_l609_86;
  wire       [5:0]    _zz_when_Fp16Ops_l609_87;
  reg        [26:0]   _zz_when_Fp16Ops_l626_14;
  wire                when_Fp16Ops_l609_7;
  wire                when_Fp16Ops_l611_7;
  wire       [23:0]   _zz_when_Fp16Ops_l626_15;
  wire                when_Fp16Ops_l626_7;
  wire       [9:0]    _zz_when_Fp16Ops_l632_7;
  reg        [22:0]   _zz_fp32_sub_r_3_1;
  wire                when_Fp16Ops_l632_7;
  wire                when_Fp16Ops_l634_7;
  wire                when_Fp16Ops_l520_7;
  wire                when_Fp16Ops_l530_7;
  reg        [31:0]   _zz_fp32_mul_r_3;
  wire                _zz_fp32_mul_r_3_1;
  wire                when_Fp16Ops_l741_6;
  wire       [47:0]   _zz_when_Fp16Ops_l763_6;
  wire                when_Fp16Ops_l763_6;
  reg        [22:0]   _zz_when_Fp16Ops_l776_18;
  reg                 _zz_when_Fp16Ops_l776_19;
  wire       [23:0]   _zz_when_Fp16Ops_l776_20;
  wire                when_Fp16Ops_l776_6;
  wire       [9:0]    _zz_when_Fp16Ops_l779_6;
  reg        [22:0]   _zz_fp32_mul_r_3_2;
  wire                when_Fp16Ops_l779_6;
  wire                when_Fp16Ops_l781_6;
  wire                when_Fp16Ops_l743_6;
  wire                when_Fp16Ops_l745_6;
  wire                when_Fp16Ops_l747_6;
  wire                _zz_when_Fp16Ops_l720_12;
  wire                _zz_when_Fp16Ops_l720_13;
  wire       [30:0]   _zz_fp32_max_r_3;
  wire       [30:0]   _zz_fp32_max_r_3_1;
  wire                _zz_when_Fp16Ops_l718_12;
  wire                _zz_when_Fp16Ops_l718_13;
  reg                 _zz_fp32_max_r_3_2;
  wire                when_Fp16Ops_l716_6;
  wire                when_Fp16Ops_l718_6;
  wire                when_Fp16Ops_l720_6;
  wire                when_Fp16Ops_l723_6;
  wire                when_Fp16Ops_l725_6;
  wire                _zz_when_Fp16Ops_l720_14;
  wire                _zz_when_Fp16Ops_l720_15;
  wire       [30:0]   _zz_fp32_min_r_3;
  wire       [30:0]   _zz_fp32_min_r_3_1;
  wire                _zz_when_Fp16Ops_l718_14;
  wire                _zz_when_Fp16Ops_l718_15;
  reg                 _zz_fp32_min_r_3_2;
  wire                when_Fp16Ops_l716_7;
  wire                when_Fp16Ops_l718_7;
  wire                when_Fp16Ops_l720_7;
  wire                when_Fp16Ops_l723_7;
  wire                when_Fp16Ops_l725_7;
  reg        [31:0]   _zz_fp32_scale_r_3;
  wire                _zz_fp32_scale_r_3_1;
  wire                when_Fp16Ops_l741_7;
  wire       [47:0]   _zz_when_Fp16Ops_l763_7;
  wire                when_Fp16Ops_l763_7;
  reg        [22:0]   _zz_when_Fp16Ops_l776_21;
  reg                 _zz_when_Fp16Ops_l776_22;
  wire       [23:0]   _zz_when_Fp16Ops_l776_23;
  wire                when_Fp16Ops_l776_7;
  wire       [9:0]    _zz_when_Fp16Ops_l779_7;
  reg        [22:0]   _zz_fp32_scale_r_3_2;
  wire                when_Fp16Ops_l779_7;
  wire                when_Fp16Ops_l781_7;
  wire                when_Fp16Ops_l743_7;
  wire                when_Fp16Ops_l745_7;
  wire                when_Fp16Ops_l747_7;
  reg        [31:0]   _zz_fp32_add_r_4;
  wire                _zz_when_Fp16Ops_l521_16;
  wire                _zz_when_Fp16Ops_l521_17;
  wire       [7:0]    _zz_when_Fp16Ops_l560_32;
  wire       [7:0]    _zz_when_Fp16Ops_l560_33;
  wire                when_Fp16Ops_l532_8;
  wire                when_Fp16Ops_l534_8;
  wire                when_Fp16Ops_l526_8;
  wire                when_Fp16Ops_l528_8;
  wire                when_Fp16Ops_l517_8;
  wire                when_Fp16Ops_l521_8;
  wire       [23:0]   _zz_when_Fp16Ops_l571_32;
  wire       [23:0]   _zz_when_Fp16Ops_l571_33;
  wire                _zz_when_Fp16Ops_l571_34;
  wire                _zz_when_Fp16Ops_l571_35;
  wire       [7:0]    _zz_when_Fp16Ops_l560_34;
  wire       [7:0]    _zz_when_Fp16Ops_l560_35;
  wire       [25:0]   _zz_when_Fp16Ops_l579_24;
  reg        [25:0]   _zz_when_Fp16Ops_l579_25;
  wire                when_Fp16Ops_l560_8;
  wire                when_Fp16Ops_l571_8;
  reg        [26:0]   _zz_when_Fp16Ops_l579_26;
  wire                when_Fp16Ops_l579_8;
  wire       [47:0]   _zz_when_Fp16Ops_l609_88;
  wire       [31:0]   _zz_when_Fp16Ops_l609_89;
  wire       [15:0]   _zz_when_Fp16Ops_l609_90;
  wire                _zz_when_Fp16Ops_l609_91;
  wire       [15:0]   _zz_when_Fp16Ops_l331_104;
  wire       [7:0]    _zz_when_Fp16Ops_l331_105;
  wire                _zz_when_Fp16Ops_l331_106;
  wire       [7:0]    _zz_when_Fp16Ops_l331_107;
  wire       [3:0]    _zz_when_Fp16Ops_l331_108;
  wire                _zz_when_Fp16Ops_l331_109;
  wire       [3:0]    _zz_when_Fp16Ops_l331_110;
  reg        [2:0]    _zz_when_Fp16Ops_l609_92;
  wire                when_Fp16Ops_l331_16;
  wire                when_Fp16Ops_l333_16;
  wire                when_Fp16Ops_l335_16;
  wire                when_Fp16Ops_l337_16;
  wire       [3:0]    _zz_when_Fp16Ops_l609_93;
  wire       [4:0]    _zz_when_Fp16Ops_l609_94;
  wire       [15:0]   _zz_when_Fp16Ops_l331_111;
  wire       [7:0]    _zz_when_Fp16Ops_l331_112;
  wire                _zz_when_Fp16Ops_l609_95;
  wire       [7:0]    _zz_when_Fp16Ops_l331_113;
  wire       [3:0]    _zz_when_Fp16Ops_l331_114;
  wire                _zz_when_Fp16Ops_l331_115;
  wire       [3:0]    _zz_when_Fp16Ops_l331_116;
  reg        [2:0]    _zz_when_Fp16Ops_l609_96;
  wire                when_Fp16Ops_l331_17;
  wire                when_Fp16Ops_l333_17;
  wire                when_Fp16Ops_l335_17;
  wire                when_Fp16Ops_l337_17;
  wire       [3:0]    _zz_when_Fp16Ops_l609_97;
  wire       [5:0]    _zz_when_Fp16Ops_l609_98;
  reg        [26:0]   _zz_when_Fp16Ops_l626_16;
  wire                when_Fp16Ops_l609_8;
  wire                when_Fp16Ops_l611_8;
  wire       [23:0]   _zz_when_Fp16Ops_l626_17;
  wire                when_Fp16Ops_l626_8;
  wire       [9:0]    _zz_when_Fp16Ops_l632_8;
  reg        [22:0]   _zz_fp32_add_r_4_1;
  wire                when_Fp16Ops_l632_8;
  wire                when_Fp16Ops_l634_8;
  wire                when_Fp16Ops_l520_8;
  wire                when_Fp16Ops_l530_8;
  wire       [31:0]   _zz_when_Fp16Ops_l534_4;
  reg        [31:0]   _zz_fp32_sub_r_4;
  wire                _zz_when_Fp16Ops_l521_18;
  wire                _zz_when_Fp16Ops_l521_19;
  wire       [7:0]    _zz_when_Fp16Ops_l560_36;
  wire       [7:0]    _zz_when_Fp16Ops_l560_37;
  wire                when_Fp16Ops_l532_9;
  wire                when_Fp16Ops_l534_9;
  wire                when_Fp16Ops_l526_9;
  wire                when_Fp16Ops_l528_9;
  wire                when_Fp16Ops_l517_9;
  wire                when_Fp16Ops_l521_9;
  wire       [23:0]   _zz_when_Fp16Ops_l571_36;
  wire       [23:0]   _zz_when_Fp16Ops_l571_37;
  wire                _zz_when_Fp16Ops_l571_38;
  wire                _zz_when_Fp16Ops_l571_39;
  wire       [7:0]    _zz_when_Fp16Ops_l560_38;
  wire       [7:0]    _zz_when_Fp16Ops_l560_39;
  wire       [25:0]   _zz_when_Fp16Ops_l579_27;
  reg        [25:0]   _zz_when_Fp16Ops_l579_28;
  wire                when_Fp16Ops_l560_9;
  wire                when_Fp16Ops_l571_9;
  reg        [26:0]   _zz_when_Fp16Ops_l579_29;
  wire                when_Fp16Ops_l579_9;
  wire       [47:0]   _zz_when_Fp16Ops_l609_99;
  wire       [31:0]   _zz_when_Fp16Ops_l609_100;
  wire       [15:0]   _zz_when_Fp16Ops_l609_101;
  wire                _zz_when_Fp16Ops_l609_102;
  wire       [15:0]   _zz_when_Fp16Ops_l331_117;
  wire       [7:0]    _zz_when_Fp16Ops_l331_118;
  wire                _zz_when_Fp16Ops_l331_119;
  wire       [7:0]    _zz_when_Fp16Ops_l331_120;
  wire       [3:0]    _zz_when_Fp16Ops_l331_121;
  wire                _zz_when_Fp16Ops_l331_122;
  wire       [3:0]    _zz_when_Fp16Ops_l331_123;
  reg        [2:0]    _zz_when_Fp16Ops_l609_103;
  wire                when_Fp16Ops_l331_18;
  wire                when_Fp16Ops_l333_18;
  wire                when_Fp16Ops_l335_18;
  wire                when_Fp16Ops_l337_18;
  wire       [3:0]    _zz_when_Fp16Ops_l609_104;
  wire       [4:0]    _zz_when_Fp16Ops_l609_105;
  wire       [15:0]   _zz_when_Fp16Ops_l331_124;
  wire       [7:0]    _zz_when_Fp16Ops_l331_125;
  wire                _zz_when_Fp16Ops_l609_106;
  wire       [7:0]    _zz_when_Fp16Ops_l331_126;
  wire       [3:0]    _zz_when_Fp16Ops_l331_127;
  wire                _zz_when_Fp16Ops_l331_128;
  wire       [3:0]    _zz_when_Fp16Ops_l331_129;
  reg        [2:0]    _zz_when_Fp16Ops_l609_107;
  wire                when_Fp16Ops_l331_19;
  wire                when_Fp16Ops_l333_19;
  wire                when_Fp16Ops_l335_19;
  wire                when_Fp16Ops_l337_19;
  wire       [3:0]    _zz_when_Fp16Ops_l609_108;
  wire       [5:0]    _zz_when_Fp16Ops_l609_109;
  reg        [26:0]   _zz_when_Fp16Ops_l626_18;
  wire                when_Fp16Ops_l609_9;
  wire                when_Fp16Ops_l611_9;
  wire       [23:0]   _zz_when_Fp16Ops_l626_19;
  wire                when_Fp16Ops_l626_9;
  wire       [9:0]    _zz_when_Fp16Ops_l632_9;
  reg        [22:0]   _zz_fp32_sub_r_4_1;
  wire                when_Fp16Ops_l632_9;
  wire                when_Fp16Ops_l634_9;
  wire                when_Fp16Ops_l520_9;
  wire                when_Fp16Ops_l530_9;
  reg        [31:0]   _zz_fp32_mul_r_4;
  wire                _zz_fp32_mul_r_4_1;
  wire                when_Fp16Ops_l741_8;
  wire       [47:0]   _zz_when_Fp16Ops_l763_8;
  wire                when_Fp16Ops_l763_8;
  reg        [22:0]   _zz_when_Fp16Ops_l776_24;
  reg                 _zz_when_Fp16Ops_l776_25;
  wire       [23:0]   _zz_when_Fp16Ops_l776_26;
  wire                when_Fp16Ops_l776_8;
  wire       [9:0]    _zz_when_Fp16Ops_l779_8;
  reg        [22:0]   _zz_fp32_mul_r_4_2;
  wire                when_Fp16Ops_l779_8;
  wire                when_Fp16Ops_l781_8;
  wire                when_Fp16Ops_l743_8;
  wire                when_Fp16Ops_l745_8;
  wire                when_Fp16Ops_l747_8;
  wire                _zz_when_Fp16Ops_l720_16;
  wire                _zz_when_Fp16Ops_l720_17;
  wire       [30:0]   _zz_fp32_max_r_4;
  wire       [30:0]   _zz_fp32_max_r_4_1;
  wire                _zz_when_Fp16Ops_l718_16;
  wire                _zz_when_Fp16Ops_l718_17;
  reg                 _zz_fp32_max_r_4_2;
  wire                when_Fp16Ops_l716_8;
  wire                when_Fp16Ops_l718_8;
  wire                when_Fp16Ops_l720_8;
  wire                when_Fp16Ops_l723_8;
  wire                when_Fp16Ops_l725_8;
  wire                _zz_when_Fp16Ops_l720_18;
  wire                _zz_when_Fp16Ops_l720_19;
  wire       [30:0]   _zz_fp32_min_r_4;
  wire       [30:0]   _zz_fp32_min_r_4_1;
  wire                _zz_when_Fp16Ops_l718_18;
  wire                _zz_when_Fp16Ops_l718_19;
  reg                 _zz_fp32_min_r_4_2;
  wire                when_Fp16Ops_l716_9;
  wire                when_Fp16Ops_l718_9;
  wire                when_Fp16Ops_l720_9;
  wire                when_Fp16Ops_l723_9;
  wire                when_Fp16Ops_l725_9;
  reg        [31:0]   _zz_fp32_scale_r_4;
  wire                _zz_fp32_scale_r_4_1;
  wire                when_Fp16Ops_l741_9;
  wire       [47:0]   _zz_when_Fp16Ops_l763_9;
  wire                when_Fp16Ops_l763_9;
  reg        [22:0]   _zz_when_Fp16Ops_l776_27;
  reg                 _zz_when_Fp16Ops_l776_28;
  wire       [23:0]   _zz_when_Fp16Ops_l776_29;
  wire                when_Fp16Ops_l776_9;
  wire       [9:0]    _zz_when_Fp16Ops_l779_9;
  reg        [22:0]   _zz_fp32_scale_r_4_2;
  wire                when_Fp16Ops_l779_9;
  wire                when_Fp16Ops_l781_9;
  wire                when_Fp16Ops_l743_9;
  wire                when_Fp16Ops_l745_9;
  wire                when_Fp16Ops_l747_9;
  reg        [31:0]   _zz_fp32_add_r_5;
  wire                _zz_when_Fp16Ops_l521_20;
  wire                _zz_when_Fp16Ops_l521_21;
  wire       [7:0]    _zz_when_Fp16Ops_l560_40;
  wire       [7:0]    _zz_when_Fp16Ops_l560_41;
  wire                when_Fp16Ops_l532_10;
  wire                when_Fp16Ops_l534_10;
  wire                when_Fp16Ops_l526_10;
  wire                when_Fp16Ops_l528_10;
  wire                when_Fp16Ops_l517_10;
  wire                when_Fp16Ops_l521_10;
  wire       [23:0]   _zz_when_Fp16Ops_l571_40;
  wire       [23:0]   _zz_when_Fp16Ops_l571_41;
  wire                _zz_when_Fp16Ops_l571_42;
  wire                _zz_when_Fp16Ops_l571_43;
  wire       [7:0]    _zz_when_Fp16Ops_l560_42;
  wire       [7:0]    _zz_when_Fp16Ops_l560_43;
  wire       [25:0]   _zz_when_Fp16Ops_l579_30;
  reg        [25:0]   _zz_when_Fp16Ops_l579_31;
  wire                when_Fp16Ops_l560_10;
  wire                when_Fp16Ops_l571_10;
  reg        [26:0]   _zz_when_Fp16Ops_l579_32;
  wire                when_Fp16Ops_l579_10;
  wire       [47:0]   _zz_when_Fp16Ops_l609_110;
  wire       [31:0]   _zz_when_Fp16Ops_l609_111;
  wire       [15:0]   _zz_when_Fp16Ops_l609_112;
  wire                _zz_when_Fp16Ops_l609_113;
  wire       [15:0]   _zz_when_Fp16Ops_l331_130;
  wire       [7:0]    _zz_when_Fp16Ops_l331_131;
  wire                _zz_when_Fp16Ops_l331_132;
  wire       [7:0]    _zz_when_Fp16Ops_l331_133;
  wire       [3:0]    _zz_when_Fp16Ops_l331_134;
  wire                _zz_when_Fp16Ops_l331_135;
  wire       [3:0]    _zz_when_Fp16Ops_l331_136;
  reg        [2:0]    _zz_when_Fp16Ops_l609_114;
  wire                when_Fp16Ops_l331_20;
  wire                when_Fp16Ops_l333_20;
  wire                when_Fp16Ops_l335_20;
  wire                when_Fp16Ops_l337_20;
  wire       [3:0]    _zz_when_Fp16Ops_l609_115;
  wire       [4:0]    _zz_when_Fp16Ops_l609_116;
  wire       [15:0]   _zz_when_Fp16Ops_l331_137;
  wire       [7:0]    _zz_when_Fp16Ops_l331_138;
  wire                _zz_when_Fp16Ops_l609_117;
  wire       [7:0]    _zz_when_Fp16Ops_l331_139;
  wire       [3:0]    _zz_when_Fp16Ops_l331_140;
  wire                _zz_when_Fp16Ops_l331_141;
  wire       [3:0]    _zz_when_Fp16Ops_l331_142;
  reg        [2:0]    _zz_when_Fp16Ops_l609_118;
  wire                when_Fp16Ops_l331_21;
  wire                when_Fp16Ops_l333_21;
  wire                when_Fp16Ops_l335_21;
  wire                when_Fp16Ops_l337_21;
  wire       [3:0]    _zz_when_Fp16Ops_l609_119;
  wire       [5:0]    _zz_when_Fp16Ops_l609_120;
  reg        [26:0]   _zz_when_Fp16Ops_l626_20;
  wire                when_Fp16Ops_l609_10;
  wire                when_Fp16Ops_l611_10;
  wire       [23:0]   _zz_when_Fp16Ops_l626_21;
  wire                when_Fp16Ops_l626_10;
  wire       [9:0]    _zz_when_Fp16Ops_l632_10;
  reg        [22:0]   _zz_fp32_add_r_5_1;
  wire                when_Fp16Ops_l632_10;
  wire                when_Fp16Ops_l634_10;
  wire                when_Fp16Ops_l520_10;
  wire                when_Fp16Ops_l530_10;
  wire       [31:0]   _zz_when_Fp16Ops_l534_5;
  reg        [31:0]   _zz_fp32_sub_r_5;
  wire                _zz_when_Fp16Ops_l521_22;
  wire                _zz_when_Fp16Ops_l521_23;
  wire       [7:0]    _zz_when_Fp16Ops_l560_44;
  wire       [7:0]    _zz_when_Fp16Ops_l560_45;
  wire                when_Fp16Ops_l532_11;
  wire                when_Fp16Ops_l534_11;
  wire                when_Fp16Ops_l526_11;
  wire                when_Fp16Ops_l528_11;
  wire                when_Fp16Ops_l517_11;
  wire                when_Fp16Ops_l521_11;
  wire       [23:0]   _zz_when_Fp16Ops_l571_44;
  wire       [23:0]   _zz_when_Fp16Ops_l571_45;
  wire                _zz_when_Fp16Ops_l571_46;
  wire                _zz_when_Fp16Ops_l571_47;
  wire       [7:0]    _zz_when_Fp16Ops_l560_46;
  wire       [7:0]    _zz_when_Fp16Ops_l560_47;
  wire       [25:0]   _zz_when_Fp16Ops_l579_33;
  reg        [25:0]   _zz_when_Fp16Ops_l579_34;
  wire                when_Fp16Ops_l560_11;
  wire                when_Fp16Ops_l571_11;
  reg        [26:0]   _zz_when_Fp16Ops_l579_35;
  wire                when_Fp16Ops_l579_11;
  wire       [47:0]   _zz_when_Fp16Ops_l609_121;
  wire       [31:0]   _zz_when_Fp16Ops_l609_122;
  wire       [15:0]   _zz_when_Fp16Ops_l609_123;
  wire                _zz_when_Fp16Ops_l609_124;
  wire       [15:0]   _zz_when_Fp16Ops_l331_143;
  wire       [7:0]    _zz_when_Fp16Ops_l331_144;
  wire                _zz_when_Fp16Ops_l331_145;
  wire       [7:0]    _zz_when_Fp16Ops_l331_146;
  wire       [3:0]    _zz_when_Fp16Ops_l331_147;
  wire                _zz_when_Fp16Ops_l331_148;
  wire       [3:0]    _zz_when_Fp16Ops_l331_149;
  reg        [2:0]    _zz_when_Fp16Ops_l609_125;
  wire                when_Fp16Ops_l331_22;
  wire                when_Fp16Ops_l333_22;
  wire                when_Fp16Ops_l335_22;
  wire                when_Fp16Ops_l337_22;
  wire       [3:0]    _zz_when_Fp16Ops_l609_126;
  wire       [4:0]    _zz_when_Fp16Ops_l609_127;
  wire       [15:0]   _zz_when_Fp16Ops_l331_150;
  wire       [7:0]    _zz_when_Fp16Ops_l331_151;
  wire                _zz_when_Fp16Ops_l609_128;
  wire       [7:0]    _zz_when_Fp16Ops_l331_152;
  wire       [3:0]    _zz_when_Fp16Ops_l331_153;
  wire                _zz_when_Fp16Ops_l331_154;
  wire       [3:0]    _zz_when_Fp16Ops_l331_155;
  reg        [2:0]    _zz_when_Fp16Ops_l609_129;
  wire                when_Fp16Ops_l331_23;
  wire                when_Fp16Ops_l333_23;
  wire                when_Fp16Ops_l335_23;
  wire                when_Fp16Ops_l337_23;
  wire       [3:0]    _zz_when_Fp16Ops_l609_130;
  wire       [5:0]    _zz_when_Fp16Ops_l609_131;
  reg        [26:0]   _zz_when_Fp16Ops_l626_22;
  wire                when_Fp16Ops_l609_11;
  wire                when_Fp16Ops_l611_11;
  wire       [23:0]   _zz_when_Fp16Ops_l626_23;
  wire                when_Fp16Ops_l626_11;
  wire       [9:0]    _zz_when_Fp16Ops_l632_11;
  reg        [22:0]   _zz_fp32_sub_r_5_1;
  wire                when_Fp16Ops_l632_11;
  wire                when_Fp16Ops_l634_11;
  wire                when_Fp16Ops_l520_11;
  wire                when_Fp16Ops_l530_11;
  reg        [31:0]   _zz_fp32_mul_r_5;
  wire                _zz_fp32_mul_r_5_1;
  wire                when_Fp16Ops_l741_10;
  wire       [47:0]   _zz_when_Fp16Ops_l763_10;
  wire                when_Fp16Ops_l763_10;
  reg        [22:0]   _zz_when_Fp16Ops_l776_30;
  reg                 _zz_when_Fp16Ops_l776_31;
  wire       [23:0]   _zz_when_Fp16Ops_l776_32;
  wire                when_Fp16Ops_l776_10;
  wire       [9:0]    _zz_when_Fp16Ops_l779_10;
  reg        [22:0]   _zz_fp32_mul_r_5_2;
  wire                when_Fp16Ops_l779_10;
  wire                when_Fp16Ops_l781_10;
  wire                when_Fp16Ops_l743_10;
  wire                when_Fp16Ops_l745_10;
  wire                when_Fp16Ops_l747_10;
  wire                _zz_when_Fp16Ops_l720_20;
  wire                _zz_when_Fp16Ops_l720_21;
  wire       [30:0]   _zz_fp32_max_r_5;
  wire       [30:0]   _zz_fp32_max_r_5_1;
  wire                _zz_when_Fp16Ops_l718_20;
  wire                _zz_when_Fp16Ops_l718_21;
  reg                 _zz_fp32_max_r_5_2;
  wire                when_Fp16Ops_l716_10;
  wire                when_Fp16Ops_l718_10;
  wire                when_Fp16Ops_l720_10;
  wire                when_Fp16Ops_l723_10;
  wire                when_Fp16Ops_l725_10;
  wire                _zz_when_Fp16Ops_l720_22;
  wire                _zz_when_Fp16Ops_l720_23;
  wire       [30:0]   _zz_fp32_min_r_5;
  wire       [30:0]   _zz_fp32_min_r_5_1;
  wire                _zz_when_Fp16Ops_l718_22;
  wire                _zz_when_Fp16Ops_l718_23;
  reg                 _zz_fp32_min_r_5_2;
  wire                when_Fp16Ops_l716_11;
  wire                when_Fp16Ops_l718_11;
  wire                when_Fp16Ops_l720_11;
  wire                when_Fp16Ops_l723_11;
  wire                when_Fp16Ops_l725_11;
  reg        [31:0]   _zz_fp32_scale_r_5;
  wire                _zz_fp32_scale_r_5_1;
  wire                when_Fp16Ops_l741_11;
  wire       [47:0]   _zz_when_Fp16Ops_l763_11;
  wire                when_Fp16Ops_l763_11;
  reg        [22:0]   _zz_when_Fp16Ops_l776_33;
  reg                 _zz_when_Fp16Ops_l776_34;
  wire       [23:0]   _zz_when_Fp16Ops_l776_35;
  wire                when_Fp16Ops_l776_11;
  wire       [9:0]    _zz_when_Fp16Ops_l779_11;
  reg        [22:0]   _zz_fp32_scale_r_5_2;
  wire                when_Fp16Ops_l779_11;
  wire                when_Fp16Ops_l781_11;
  wire                when_Fp16Ops_l743_11;
  wire                when_Fp16Ops_l745_11;
  wire                when_Fp16Ops_l747_11;
  reg        [31:0]   _zz_fp32_add_r_6;
  wire                _zz_when_Fp16Ops_l521_24;
  wire                _zz_when_Fp16Ops_l521_25;
  wire       [7:0]    _zz_when_Fp16Ops_l560_48;
  wire       [7:0]    _zz_when_Fp16Ops_l560_49;
  wire                when_Fp16Ops_l532_12;
  wire                when_Fp16Ops_l534_12;
  wire                when_Fp16Ops_l526_12;
  wire                when_Fp16Ops_l528_12;
  wire                when_Fp16Ops_l517_12;
  wire                when_Fp16Ops_l521_12;
  wire       [23:0]   _zz_when_Fp16Ops_l571_48;
  wire       [23:0]   _zz_when_Fp16Ops_l571_49;
  wire                _zz_when_Fp16Ops_l571_50;
  wire                _zz_when_Fp16Ops_l571_51;
  wire       [7:0]    _zz_when_Fp16Ops_l560_50;
  wire       [7:0]    _zz_when_Fp16Ops_l560_51;
  wire       [25:0]   _zz_when_Fp16Ops_l579_36;
  reg        [25:0]   _zz_when_Fp16Ops_l579_37;
  wire                when_Fp16Ops_l560_12;
  wire                when_Fp16Ops_l571_12;
  reg        [26:0]   _zz_when_Fp16Ops_l579_38;
  wire                when_Fp16Ops_l579_12;
  wire       [47:0]   _zz_when_Fp16Ops_l609_132;
  wire       [31:0]   _zz_when_Fp16Ops_l609_133;
  wire       [15:0]   _zz_when_Fp16Ops_l609_134;
  wire                _zz_when_Fp16Ops_l609_135;
  wire       [15:0]   _zz_when_Fp16Ops_l331_156;
  wire       [7:0]    _zz_when_Fp16Ops_l331_157;
  wire                _zz_when_Fp16Ops_l331_158;
  wire       [7:0]    _zz_when_Fp16Ops_l331_159;
  wire       [3:0]    _zz_when_Fp16Ops_l331_160;
  wire                _zz_when_Fp16Ops_l331_161;
  wire       [3:0]    _zz_when_Fp16Ops_l331_162;
  reg        [2:0]    _zz_when_Fp16Ops_l609_136;
  wire                when_Fp16Ops_l331_24;
  wire                when_Fp16Ops_l333_24;
  wire                when_Fp16Ops_l335_24;
  wire                when_Fp16Ops_l337_24;
  wire       [3:0]    _zz_when_Fp16Ops_l609_137;
  wire       [4:0]    _zz_when_Fp16Ops_l609_138;
  wire       [15:0]   _zz_when_Fp16Ops_l331_163;
  wire       [7:0]    _zz_when_Fp16Ops_l331_164;
  wire                _zz_when_Fp16Ops_l609_139;
  wire       [7:0]    _zz_when_Fp16Ops_l331_165;
  wire       [3:0]    _zz_when_Fp16Ops_l331_166;
  wire                _zz_when_Fp16Ops_l331_167;
  wire       [3:0]    _zz_when_Fp16Ops_l331_168;
  reg        [2:0]    _zz_when_Fp16Ops_l609_140;
  wire                when_Fp16Ops_l331_25;
  wire                when_Fp16Ops_l333_25;
  wire                when_Fp16Ops_l335_25;
  wire                when_Fp16Ops_l337_25;
  wire       [3:0]    _zz_when_Fp16Ops_l609_141;
  wire       [5:0]    _zz_when_Fp16Ops_l609_142;
  reg        [26:0]   _zz_when_Fp16Ops_l626_24;
  wire                when_Fp16Ops_l609_12;
  wire                when_Fp16Ops_l611_12;
  wire       [23:0]   _zz_when_Fp16Ops_l626_25;
  wire                when_Fp16Ops_l626_12;
  wire       [9:0]    _zz_when_Fp16Ops_l632_12;
  reg        [22:0]   _zz_fp32_add_r_6_1;
  wire                when_Fp16Ops_l632_12;
  wire                when_Fp16Ops_l634_12;
  wire                when_Fp16Ops_l520_12;
  wire                when_Fp16Ops_l530_12;
  wire       [31:0]   _zz_when_Fp16Ops_l534_6;
  reg        [31:0]   _zz_fp32_sub_r_6;
  wire                _zz_when_Fp16Ops_l521_26;
  wire                _zz_when_Fp16Ops_l521_27;
  wire       [7:0]    _zz_when_Fp16Ops_l560_52;
  wire       [7:0]    _zz_when_Fp16Ops_l560_53;
  wire                when_Fp16Ops_l532_13;
  wire                when_Fp16Ops_l534_13;
  wire                when_Fp16Ops_l526_13;
  wire                when_Fp16Ops_l528_13;
  wire                when_Fp16Ops_l517_13;
  wire                when_Fp16Ops_l521_13;
  wire       [23:0]   _zz_when_Fp16Ops_l571_52;
  wire       [23:0]   _zz_when_Fp16Ops_l571_53;
  wire                _zz_when_Fp16Ops_l571_54;
  wire                _zz_when_Fp16Ops_l571_55;
  wire       [7:0]    _zz_when_Fp16Ops_l560_54;
  wire       [7:0]    _zz_when_Fp16Ops_l560_55;
  wire       [25:0]   _zz_when_Fp16Ops_l579_39;
  reg        [25:0]   _zz_when_Fp16Ops_l579_40;
  wire                when_Fp16Ops_l560_13;
  wire                when_Fp16Ops_l571_13;
  reg        [26:0]   _zz_when_Fp16Ops_l579_41;
  wire                when_Fp16Ops_l579_13;
  wire       [47:0]   _zz_when_Fp16Ops_l609_143;
  wire       [31:0]   _zz_when_Fp16Ops_l609_144;
  wire       [15:0]   _zz_when_Fp16Ops_l609_145;
  wire                _zz_when_Fp16Ops_l609_146;
  wire       [15:0]   _zz_when_Fp16Ops_l331_169;
  wire       [7:0]    _zz_when_Fp16Ops_l331_170;
  wire                _zz_when_Fp16Ops_l331_171;
  wire       [7:0]    _zz_when_Fp16Ops_l331_172;
  wire       [3:0]    _zz_when_Fp16Ops_l331_173;
  wire                _zz_when_Fp16Ops_l331_174;
  wire       [3:0]    _zz_when_Fp16Ops_l331_175;
  reg        [2:0]    _zz_when_Fp16Ops_l609_147;
  wire                when_Fp16Ops_l331_26;
  wire                when_Fp16Ops_l333_26;
  wire                when_Fp16Ops_l335_26;
  wire                when_Fp16Ops_l337_26;
  wire       [3:0]    _zz_when_Fp16Ops_l609_148;
  wire       [4:0]    _zz_when_Fp16Ops_l609_149;
  wire       [15:0]   _zz_when_Fp16Ops_l331_176;
  wire       [7:0]    _zz_when_Fp16Ops_l331_177;
  wire                _zz_when_Fp16Ops_l609_150;
  wire       [7:0]    _zz_when_Fp16Ops_l331_178;
  wire       [3:0]    _zz_when_Fp16Ops_l331_179;
  wire                _zz_when_Fp16Ops_l331_180;
  wire       [3:0]    _zz_when_Fp16Ops_l331_181;
  reg        [2:0]    _zz_when_Fp16Ops_l609_151;
  wire                when_Fp16Ops_l331_27;
  wire                when_Fp16Ops_l333_27;
  wire                when_Fp16Ops_l335_27;
  wire                when_Fp16Ops_l337_27;
  wire       [3:0]    _zz_when_Fp16Ops_l609_152;
  wire       [5:0]    _zz_when_Fp16Ops_l609_153;
  reg        [26:0]   _zz_when_Fp16Ops_l626_26;
  wire                when_Fp16Ops_l609_13;
  wire                when_Fp16Ops_l611_13;
  wire       [23:0]   _zz_when_Fp16Ops_l626_27;
  wire                when_Fp16Ops_l626_13;
  wire       [9:0]    _zz_when_Fp16Ops_l632_13;
  reg        [22:0]   _zz_fp32_sub_r_6_1;
  wire                when_Fp16Ops_l632_13;
  wire                when_Fp16Ops_l634_13;
  wire                when_Fp16Ops_l520_13;
  wire                when_Fp16Ops_l530_13;
  reg        [31:0]   _zz_fp32_mul_r_6;
  wire                _zz_fp32_mul_r_6_1;
  wire                when_Fp16Ops_l741_12;
  wire       [47:0]   _zz_when_Fp16Ops_l763_12;
  wire                when_Fp16Ops_l763_12;
  reg        [22:0]   _zz_when_Fp16Ops_l776_36;
  reg                 _zz_when_Fp16Ops_l776_37;
  wire       [23:0]   _zz_when_Fp16Ops_l776_38;
  wire                when_Fp16Ops_l776_12;
  wire       [9:0]    _zz_when_Fp16Ops_l779_12;
  reg        [22:0]   _zz_fp32_mul_r_6_2;
  wire                when_Fp16Ops_l779_12;
  wire                when_Fp16Ops_l781_12;
  wire                when_Fp16Ops_l743_12;
  wire                when_Fp16Ops_l745_12;
  wire                when_Fp16Ops_l747_12;
  wire                _zz_when_Fp16Ops_l720_24;
  wire                _zz_when_Fp16Ops_l720_25;
  wire       [30:0]   _zz_fp32_max_r_6;
  wire       [30:0]   _zz_fp32_max_r_6_1;
  wire                _zz_when_Fp16Ops_l718_24;
  wire                _zz_when_Fp16Ops_l718_25;
  reg                 _zz_fp32_max_r_6_2;
  wire                when_Fp16Ops_l716_12;
  wire                when_Fp16Ops_l718_12;
  wire                when_Fp16Ops_l720_12;
  wire                when_Fp16Ops_l723_12;
  wire                when_Fp16Ops_l725_12;
  wire                _zz_when_Fp16Ops_l720_26;
  wire                _zz_when_Fp16Ops_l720_27;
  wire       [30:0]   _zz_fp32_min_r_6;
  wire       [30:0]   _zz_fp32_min_r_6_1;
  wire                _zz_when_Fp16Ops_l718_26;
  wire                _zz_when_Fp16Ops_l718_27;
  reg                 _zz_fp32_min_r_6_2;
  wire                when_Fp16Ops_l716_13;
  wire                when_Fp16Ops_l718_13;
  wire                when_Fp16Ops_l720_13;
  wire                when_Fp16Ops_l723_13;
  wire                when_Fp16Ops_l725_13;
  reg        [31:0]   _zz_fp32_scale_r_6;
  wire                _zz_fp32_scale_r_6_1;
  wire                when_Fp16Ops_l741_13;
  wire       [47:0]   _zz_when_Fp16Ops_l763_13;
  wire                when_Fp16Ops_l763_13;
  reg        [22:0]   _zz_when_Fp16Ops_l776_39;
  reg                 _zz_when_Fp16Ops_l776_40;
  wire       [23:0]   _zz_when_Fp16Ops_l776_41;
  wire                when_Fp16Ops_l776_13;
  wire       [9:0]    _zz_when_Fp16Ops_l779_13;
  reg        [22:0]   _zz_fp32_scale_r_6_2;
  wire                when_Fp16Ops_l779_13;
  wire                when_Fp16Ops_l781_13;
  wire                when_Fp16Ops_l743_13;
  wire                when_Fp16Ops_l745_13;
  wire                when_Fp16Ops_l747_13;
  reg        [31:0]   _zz_fp32_add_r_7;
  wire                _zz_when_Fp16Ops_l521_28;
  wire                _zz_when_Fp16Ops_l521_29;
  wire       [7:0]    _zz_when_Fp16Ops_l560_56;
  wire       [7:0]    _zz_when_Fp16Ops_l560_57;
  wire                when_Fp16Ops_l532_14;
  wire                when_Fp16Ops_l534_14;
  wire                when_Fp16Ops_l526_14;
  wire                when_Fp16Ops_l528_14;
  wire                when_Fp16Ops_l517_14;
  wire                when_Fp16Ops_l521_14;
  wire       [23:0]   _zz_when_Fp16Ops_l571_56;
  wire       [23:0]   _zz_when_Fp16Ops_l571_57;
  wire                _zz_when_Fp16Ops_l571_58;
  wire                _zz_when_Fp16Ops_l571_59;
  wire       [7:0]    _zz_when_Fp16Ops_l560_58;
  wire       [7:0]    _zz_when_Fp16Ops_l560_59;
  wire       [25:0]   _zz_when_Fp16Ops_l579_42;
  reg        [25:0]   _zz_when_Fp16Ops_l579_43;
  wire                when_Fp16Ops_l560_14;
  wire                when_Fp16Ops_l571_14;
  reg        [26:0]   _zz_when_Fp16Ops_l579_44;
  wire                when_Fp16Ops_l579_14;
  wire       [47:0]   _zz_when_Fp16Ops_l609_154;
  wire       [31:0]   _zz_when_Fp16Ops_l609_155;
  wire       [15:0]   _zz_when_Fp16Ops_l609_156;
  wire                _zz_when_Fp16Ops_l609_157;
  wire       [15:0]   _zz_when_Fp16Ops_l331_182;
  wire       [7:0]    _zz_when_Fp16Ops_l331_183;
  wire                _zz_when_Fp16Ops_l331_184;
  wire       [7:0]    _zz_when_Fp16Ops_l331_185;
  wire       [3:0]    _zz_when_Fp16Ops_l331_186;
  wire                _zz_when_Fp16Ops_l331_187;
  wire       [3:0]    _zz_when_Fp16Ops_l331_188;
  reg        [2:0]    _zz_when_Fp16Ops_l609_158;
  wire                when_Fp16Ops_l331_28;
  wire                when_Fp16Ops_l333_28;
  wire                when_Fp16Ops_l335_28;
  wire                when_Fp16Ops_l337_28;
  wire       [3:0]    _zz_when_Fp16Ops_l609_159;
  wire       [4:0]    _zz_when_Fp16Ops_l609_160;
  wire       [15:0]   _zz_when_Fp16Ops_l331_189;
  wire       [7:0]    _zz_when_Fp16Ops_l331_190;
  wire                _zz_when_Fp16Ops_l609_161;
  wire       [7:0]    _zz_when_Fp16Ops_l331_191;
  wire       [3:0]    _zz_when_Fp16Ops_l331_192;
  wire                _zz_when_Fp16Ops_l331_193;
  wire       [3:0]    _zz_when_Fp16Ops_l331_194;
  reg        [2:0]    _zz_when_Fp16Ops_l609_162;
  wire                when_Fp16Ops_l331_29;
  wire                when_Fp16Ops_l333_29;
  wire                when_Fp16Ops_l335_29;
  wire                when_Fp16Ops_l337_29;
  wire       [3:0]    _zz_when_Fp16Ops_l609_163;
  wire       [5:0]    _zz_when_Fp16Ops_l609_164;
  reg        [26:0]   _zz_when_Fp16Ops_l626_28;
  wire                when_Fp16Ops_l609_14;
  wire                when_Fp16Ops_l611_14;
  wire       [23:0]   _zz_when_Fp16Ops_l626_29;
  wire                when_Fp16Ops_l626_14;
  wire       [9:0]    _zz_when_Fp16Ops_l632_14;
  reg        [22:0]   _zz_fp32_add_r_7_1;
  wire                when_Fp16Ops_l632_14;
  wire                when_Fp16Ops_l634_14;
  wire                when_Fp16Ops_l520_14;
  wire                when_Fp16Ops_l530_14;
  wire       [31:0]   _zz_when_Fp16Ops_l534_7;
  reg        [31:0]   _zz_fp32_sub_r_7;
  wire                _zz_when_Fp16Ops_l521_30;
  wire                _zz_when_Fp16Ops_l521_31;
  wire       [7:0]    _zz_when_Fp16Ops_l560_60;
  wire       [7:0]    _zz_when_Fp16Ops_l560_61;
  wire                when_Fp16Ops_l532_15;
  wire                when_Fp16Ops_l534_15;
  wire                when_Fp16Ops_l526_15;
  wire                when_Fp16Ops_l528_15;
  wire                when_Fp16Ops_l517_15;
  wire                when_Fp16Ops_l521_15;
  wire       [23:0]   _zz_when_Fp16Ops_l571_60;
  wire       [23:0]   _zz_when_Fp16Ops_l571_61;
  wire                _zz_when_Fp16Ops_l571_62;
  wire                _zz_when_Fp16Ops_l571_63;
  wire       [7:0]    _zz_when_Fp16Ops_l560_62;
  wire       [7:0]    _zz_when_Fp16Ops_l560_63;
  wire       [25:0]   _zz_when_Fp16Ops_l579_45;
  reg        [25:0]   _zz_when_Fp16Ops_l579_46;
  wire                when_Fp16Ops_l560_15;
  wire                when_Fp16Ops_l571_15;
  reg        [26:0]   _zz_when_Fp16Ops_l579_47;
  wire                when_Fp16Ops_l579_15;
  wire       [47:0]   _zz_when_Fp16Ops_l609_165;
  wire       [31:0]   _zz_when_Fp16Ops_l609_166;
  wire       [15:0]   _zz_when_Fp16Ops_l609_167;
  wire                _zz_when_Fp16Ops_l609_168;
  wire       [15:0]   _zz_when_Fp16Ops_l331_195;
  wire       [7:0]    _zz_when_Fp16Ops_l331_196;
  wire                _zz_when_Fp16Ops_l331_197;
  wire       [7:0]    _zz_when_Fp16Ops_l331_198;
  wire       [3:0]    _zz_when_Fp16Ops_l331_199;
  wire                _zz_when_Fp16Ops_l331_200;
  wire       [3:0]    _zz_when_Fp16Ops_l331_201;
  reg        [2:0]    _zz_when_Fp16Ops_l609_169;
  wire                when_Fp16Ops_l331_30;
  wire                when_Fp16Ops_l333_30;
  wire                when_Fp16Ops_l335_30;
  wire                when_Fp16Ops_l337_30;
  wire       [3:0]    _zz_when_Fp16Ops_l609_170;
  wire       [4:0]    _zz_when_Fp16Ops_l609_171;
  wire       [15:0]   _zz_when_Fp16Ops_l331_202;
  wire       [7:0]    _zz_when_Fp16Ops_l331_203;
  wire                _zz_when_Fp16Ops_l609_172;
  wire       [7:0]    _zz_when_Fp16Ops_l331_204;
  wire       [3:0]    _zz_when_Fp16Ops_l331_205;
  wire                _zz_when_Fp16Ops_l331_206;
  wire       [3:0]    _zz_when_Fp16Ops_l331_207;
  reg        [2:0]    _zz_when_Fp16Ops_l609_173;
  wire                when_Fp16Ops_l331_31;
  wire                when_Fp16Ops_l333_31;
  wire                when_Fp16Ops_l335_31;
  wire                when_Fp16Ops_l337_31;
  wire       [3:0]    _zz_when_Fp16Ops_l609_174;
  wire       [5:0]    _zz_when_Fp16Ops_l609_175;
  reg        [26:0]   _zz_when_Fp16Ops_l626_30;
  wire                when_Fp16Ops_l609_15;
  wire                when_Fp16Ops_l611_15;
  wire       [23:0]   _zz_when_Fp16Ops_l626_31;
  wire                when_Fp16Ops_l626_15;
  wire       [9:0]    _zz_when_Fp16Ops_l632_15;
  reg        [22:0]   _zz_fp32_sub_r_7_1;
  wire                when_Fp16Ops_l632_15;
  wire                when_Fp16Ops_l634_15;
  wire                when_Fp16Ops_l520_15;
  wire                when_Fp16Ops_l530_15;
  reg        [31:0]   _zz_fp32_mul_r_7;
  wire                _zz_fp32_mul_r_7_1;
  wire                when_Fp16Ops_l741_14;
  wire       [47:0]   _zz_when_Fp16Ops_l763_14;
  wire                when_Fp16Ops_l763_14;
  reg        [22:0]   _zz_when_Fp16Ops_l776_42;
  reg                 _zz_when_Fp16Ops_l776_43;
  wire       [23:0]   _zz_when_Fp16Ops_l776_44;
  wire                when_Fp16Ops_l776_14;
  wire       [9:0]    _zz_when_Fp16Ops_l779_14;
  reg        [22:0]   _zz_fp32_mul_r_7_2;
  wire                when_Fp16Ops_l779_14;
  wire                when_Fp16Ops_l781_14;
  wire                when_Fp16Ops_l743_14;
  wire                when_Fp16Ops_l745_14;
  wire                when_Fp16Ops_l747_14;
  wire                _zz_when_Fp16Ops_l720_28;
  wire                _zz_when_Fp16Ops_l720_29;
  wire       [30:0]   _zz_fp32_max_r_7;
  wire       [30:0]   _zz_fp32_max_r_7_1;
  wire                _zz_when_Fp16Ops_l718_28;
  wire                _zz_when_Fp16Ops_l718_29;
  reg                 _zz_fp32_max_r_7_2;
  wire                when_Fp16Ops_l716_14;
  wire                when_Fp16Ops_l718_14;
  wire                when_Fp16Ops_l720_14;
  wire                when_Fp16Ops_l723_14;
  wire                when_Fp16Ops_l725_14;
  wire                _zz_when_Fp16Ops_l720_30;
  wire                _zz_when_Fp16Ops_l720_31;
  wire       [30:0]   _zz_fp32_min_r_7;
  wire       [30:0]   _zz_fp32_min_r_7_1;
  wire                _zz_when_Fp16Ops_l718_30;
  wire                _zz_when_Fp16Ops_l718_31;
  reg                 _zz_fp32_min_r_7_2;
  wire                when_Fp16Ops_l716_15;
  wire                when_Fp16Ops_l718_15;
  wire                when_Fp16Ops_l720_15;
  wire                when_Fp16Ops_l723_15;
  wire                when_Fp16Ops_l725_15;
  reg        [31:0]   _zz_fp32_scale_r_7;
  wire                _zz_fp32_scale_r_7_1;
  wire                when_Fp16Ops_l741_15;
  wire       [47:0]   _zz_when_Fp16Ops_l763_15;
  wire                when_Fp16Ops_l763_15;
  reg        [22:0]   _zz_when_Fp16Ops_l776_45;
  reg                 _zz_when_Fp16Ops_l776_46;
  wire       [23:0]   _zz_when_Fp16Ops_l776_47;
  wire                when_Fp16Ops_l776_15;
  wire       [9:0]    _zz_when_Fp16Ops_l779_15;
  reg        [22:0]   _zz_fp32_scale_r_7_2;
  wire                when_Fp16Ops_l779_15;
  wire                when_Fp16Ops_l781_15;
  wire                when_Fp16Ops_l743_15;
  wire                when_Fp16Ops_l745_15;
  wire                when_Fp16Ops_l747_15;
  wire                _zz_when_VecAlu_l497;
  wire                when_VecAlu_l497;
  reg        [15:0]   _zz_io_result;
  wire                _zz_io_result_1;
  wire       [7:0]    _zz_when_Fp16Ops_l665;
  wire       [22:0]   _zz_when_Fp16Ops_l682;
  wire                when_Fp16Ops_l659;
  wire       [10:0]   _zz_when_Fp16Ops_l682_1;
  wire                when_Fp16Ops_l682;
  wire       [9:0]    _zz_when_Fp16Ops_l688;
  reg        [9:0]    _zz_io_result_2;
  wire                when_Fp16Ops_l688;
  wire                when_Fp16Ops_l691;
  wire                when_Fp16Ops_l661;
  wire                when_Fp16Ops_l663;
  wire                when_Fp16Ops_l665;
  reg        [15:0]   _zz_io_result_3;
  wire                _zz_io_result_4;
  wire       [7:0]    _zz_when_Fp16Ops_l665_1;
  wire       [22:0]   _zz_when_Fp16Ops_l682_2;
  wire                when_Fp16Ops_l659_1;
  wire       [10:0]   _zz_when_Fp16Ops_l682_3;
  wire                when_Fp16Ops_l682_1;
  wire       [9:0]    _zz_when_Fp16Ops_l688_1;
  reg        [9:0]    _zz_io_result_5;
  wire                when_Fp16Ops_l688_1;
  wire                when_Fp16Ops_l691_1;
  wire                when_Fp16Ops_l661_1;
  wire                when_Fp16Ops_l663_1;
  wire                when_Fp16Ops_l665_1;
  reg        [15:0]   _zz_io_result_6;
  wire                _zz_io_result_7;
  wire       [7:0]    _zz_when_Fp16Ops_l665_2;
  wire       [22:0]   _zz_when_Fp16Ops_l682_4;
  wire                when_Fp16Ops_l659_2;
  wire       [10:0]   _zz_when_Fp16Ops_l682_5;
  wire                when_Fp16Ops_l682_2;
  wire       [9:0]    _zz_when_Fp16Ops_l688_2;
  reg        [9:0]    _zz_io_result_8;
  wire                when_Fp16Ops_l688_2;
  wire                when_Fp16Ops_l691_2;
  wire                when_Fp16Ops_l661_2;
  wire                when_Fp16Ops_l663_2;
  wire                when_Fp16Ops_l665_2;
  reg        [15:0]   _zz_io_result_9;
  wire                _zz_io_result_10;
  wire       [7:0]    _zz_when_Fp16Ops_l665_3;
  wire       [22:0]   _zz_when_Fp16Ops_l682_6;
  wire                when_Fp16Ops_l659_3;
  wire       [10:0]   _zz_when_Fp16Ops_l682_7;
  wire                when_Fp16Ops_l682_3;
  wire       [9:0]    _zz_when_Fp16Ops_l688_3;
  reg        [9:0]    _zz_io_result_11;
  wire                when_Fp16Ops_l688_3;
  wire                when_Fp16Ops_l691_3;
  wire                when_Fp16Ops_l661_3;
  wire                when_Fp16Ops_l663_3;
  wire                when_Fp16Ops_l665_3;
  reg        [15:0]   _zz_io_result_12;
  wire                _zz_io_result_13;
  wire       [7:0]    _zz_when_Fp16Ops_l665_4;
  wire       [22:0]   _zz_when_Fp16Ops_l682_8;
  wire                when_Fp16Ops_l659_4;
  wire       [10:0]   _zz_when_Fp16Ops_l682_9;
  wire                when_Fp16Ops_l682_4;
  wire       [9:0]    _zz_when_Fp16Ops_l688_4;
  reg        [9:0]    _zz_io_result_14;
  wire                when_Fp16Ops_l688_4;
  wire                when_Fp16Ops_l691_4;
  wire                when_Fp16Ops_l661_4;
  wire                when_Fp16Ops_l663_4;
  wire                when_Fp16Ops_l665_4;
  reg        [15:0]   _zz_io_result_15;
  wire                _zz_io_result_16;
  wire       [7:0]    _zz_when_Fp16Ops_l665_5;
  wire       [22:0]   _zz_when_Fp16Ops_l682_10;
  wire                when_Fp16Ops_l659_5;
  wire       [10:0]   _zz_when_Fp16Ops_l682_11;
  wire                when_Fp16Ops_l682_5;
  wire       [9:0]    _zz_when_Fp16Ops_l688_5;
  reg        [9:0]    _zz_io_result_17;
  wire                when_Fp16Ops_l688_5;
  wire                when_Fp16Ops_l691_5;
  wire                when_Fp16Ops_l661_5;
  wire                when_Fp16Ops_l663_5;
  wire                when_Fp16Ops_l665_5;
  reg        [15:0]   _zz_io_result_18;
  wire                _zz_io_result_19;
  wire       [7:0]    _zz_when_Fp16Ops_l665_6;
  wire       [22:0]   _zz_when_Fp16Ops_l682_12;
  wire                when_Fp16Ops_l659_6;
  wire       [10:0]   _zz_when_Fp16Ops_l682_13;
  wire                when_Fp16Ops_l682_6;
  wire       [9:0]    _zz_when_Fp16Ops_l688_6;
  reg        [9:0]    _zz_io_result_20;
  wire                when_Fp16Ops_l688_6;
  wire                when_Fp16Ops_l691_6;
  wire                when_Fp16Ops_l661_6;
  wire                when_Fp16Ops_l663_6;
  wire                when_Fp16Ops_l665_6;
  reg        [15:0]   _zz_io_result_21;
  wire                _zz_io_result_22;
  wire       [7:0]    _zz_when_Fp16Ops_l665_7;
  wire       [22:0]   _zz_when_Fp16Ops_l682_14;
  wire                when_Fp16Ops_l659_7;
  wire       [10:0]   _zz_when_Fp16Ops_l682_15;
  wire                when_Fp16Ops_l682_7;
  wire       [9:0]    _zz_when_Fp16Ops_l688_7;
  reg        [9:0]    _zz_io_result_23;
  wire                when_Fp16Ops_l688_7;
  wire                when_Fp16Ops_l691_7;
  wire                when_Fp16Ops_l661_7;
  wire                when_Fp16Ops_l663_7;
  wire                when_Fp16Ops_l665_7;
  wire                when_VecAlu_l505;
  `ifndef SYNTHESIS
  reg [31:0] state_1_string;
  `endif


  assign _zz__zz_a_fp32_0_1 = {3'd0, _zz_when_Fp16Ops_l473};
  assign _zz__zz_b_fp32_0_1 = {3'd0, _zz_when_Fp16Ops_l473_1};
  assign _zz__zz_a_fp32_1_1 = {3'd0, _zz_when_Fp16Ops_l473_2};
  assign _zz__zz_b_fp32_1_1 = {3'd0, _zz_when_Fp16Ops_l473_3};
  assign _zz__zz_a_fp32_2_1 = {3'd0, _zz_when_Fp16Ops_l473_4};
  assign _zz__zz_b_fp32_2_1 = {3'd0, _zz_when_Fp16Ops_l473_5};
  assign _zz__zz_a_fp32_3_1 = {3'd0, _zz_when_Fp16Ops_l473_6};
  assign _zz__zz_b_fp32_3_1 = {3'd0, _zz_when_Fp16Ops_l473_7};
  assign _zz__zz_a_fp32_4_1 = {3'd0, _zz_when_Fp16Ops_l473_8};
  assign _zz__zz_b_fp32_4_1 = {3'd0, _zz_when_Fp16Ops_l473_9};
  assign _zz__zz_a_fp32_5_1 = {3'd0, _zz_when_Fp16Ops_l473_10};
  assign _zz__zz_b_fp32_5_1 = {3'd0, _zz_when_Fp16Ops_l473_11};
  assign _zz__zz_a_fp32_6_1 = {3'd0, _zz_when_Fp16Ops_l473_12};
  assign _zz__zz_b_fp32_6_1 = {3'd0, _zz_when_Fp16Ops_l473_13};
  assign _zz__zz_a_fp32_7_1 = {3'd0, _zz_when_Fp16Ops_l473_14};
  assign _zz__zz_b_fp32_7_1 = {3'd0, _zz_when_Fp16Ops_l473_15};
  assign _zz__zz_when_Fp16Ops_l125_2 = {1'd0, _zz_when_Fp16Ops_l125};
  assign _zz__zz_when_Fp16Ops_l125_2_2 = _zz_when_Fp16Ops_l125_1;
  assign _zz__zz_when_Fp16Ops_l125_2_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_2_2};
  assign _zz__zz_when_Fp16Ops_l132 = ($signed(_zz__zz_when_Fp16Ops_l132_1) + $signed(_zz__zz_when_Fp16Ops_l132_9));
  assign _zz__zz_when_Fp16Ops_l132_1 = ($signed(_zz__zz_when_Fp16Ops_l132_2) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_2 = ($signed(_zz__zz_when_Fp16Ops_l132_3) + $signed(_zz__zz_when_Fp16Ops_l132_6));
  assign _zz__zz_when_Fp16Ops_l132_3 = _zz__zz_when_Fp16Ops_l132_4;
  assign _zz__zz_when_Fp16Ops_l132_5 = _zz_when_Fp16Ops_l80[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_4 = {3'd0, _zz__zz_when_Fp16Ops_l132_5};
  assign _zz__zz_when_Fp16Ops_l132_6 = _zz__zz_when_Fp16Ops_l132_7;
  assign _zz__zz_when_Fp16Ops_l132_8 = _zz_when_Fp16Ops_l80_1[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_7 = {3'd0, _zz__zz_when_Fp16Ops_l132_8};
  assign _zz__zz_when_Fp16Ops_l132_9 = _zz__zz_when_Fp16Ops_l132_10;
  assign _zz__zz_when_Fp16Ops_l132_11 = when_Fp16Ops_l112;
  assign _zz__zz_when_Fp16Ops_l132_10 = {7'd0, _zz__zz_when_Fp16Ops_l132_11};
  assign _zz__zz_when_Fp16Ops_l132_12 = _zz__zz_when_Fp16Ops_l132_13;
  assign _zz__zz_when_Fp16Ops_l132_14 = when_Fp16Ops_l125;
  assign _zz__zz_when_Fp16Ops_l132_13 = {7'd0, _zz__zz_when_Fp16Ops_l132_14};
  assign _zz__zz_scale_result_0 = _zz_when_Fp16Ops_l132[4 : 0];
  assign _zz__zz_when_Fp16Ops_l125_5 = {1'd0, _zz_when_Fp16Ops_l125_3};
  assign _zz__zz_when_Fp16Ops_l125_5_2 = _zz_when_Fp16Ops_l125_4;
  assign _zz__zz_when_Fp16Ops_l125_5_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_5_2};
  assign _zz__zz_when_Fp16Ops_l132_1_1 = ($signed(_zz__zz_when_Fp16Ops_l132_1_2) + $signed(_zz__zz_when_Fp16Ops_l132_1_10));
  assign _zz__zz_when_Fp16Ops_l132_1_2 = ($signed(_zz__zz_when_Fp16Ops_l132_1_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_1_3 = ($signed(_zz__zz_when_Fp16Ops_l132_1_4) + $signed(_zz__zz_when_Fp16Ops_l132_1_7));
  assign _zz__zz_when_Fp16Ops_l132_1_4 = _zz__zz_when_Fp16Ops_l132_1_5;
  assign _zz__zz_when_Fp16Ops_l132_1_6 = _zz_when_Fp16Ops_l80_2[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_1_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_1_6};
  assign _zz__zz_when_Fp16Ops_l132_1_7 = _zz__zz_when_Fp16Ops_l132_1_8;
  assign _zz__zz_when_Fp16Ops_l132_1_9 = _zz_when_Fp16Ops_l80_3[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_1_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_1_9};
  assign _zz__zz_when_Fp16Ops_l132_1_10 = _zz__zz_when_Fp16Ops_l132_1_11;
  assign _zz__zz_when_Fp16Ops_l132_1_12 = when_Fp16Ops_l112_1;
  assign _zz__zz_when_Fp16Ops_l132_1_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_1_12};
  assign _zz__zz_when_Fp16Ops_l132_1_13 = _zz__zz_when_Fp16Ops_l132_1_14;
  assign _zz__zz_when_Fp16Ops_l132_1_15 = when_Fp16Ops_l125_1;
  assign _zz__zz_when_Fp16Ops_l132_1_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_1_15};
  assign _zz__zz_scale_result_1 = _zz_when_Fp16Ops_l132_1[4 : 0];
  assign _zz__zz_when_Fp16Ops_l125_8 = {1'd0, _zz_when_Fp16Ops_l125_6};
  assign _zz__zz_when_Fp16Ops_l125_8_2 = _zz_when_Fp16Ops_l125_7;
  assign _zz__zz_when_Fp16Ops_l125_8_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_8_2};
  assign _zz__zz_when_Fp16Ops_l132_2_1 = ($signed(_zz__zz_when_Fp16Ops_l132_2_2) + $signed(_zz__zz_when_Fp16Ops_l132_2_10));
  assign _zz__zz_when_Fp16Ops_l132_2_2 = ($signed(_zz__zz_when_Fp16Ops_l132_2_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_2_3 = ($signed(_zz__zz_when_Fp16Ops_l132_2_4) + $signed(_zz__zz_when_Fp16Ops_l132_2_7));
  assign _zz__zz_when_Fp16Ops_l132_2_4 = _zz__zz_when_Fp16Ops_l132_2_5;
  assign _zz__zz_when_Fp16Ops_l132_2_6 = _zz_when_Fp16Ops_l80_4[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_2_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_2_6};
  assign _zz__zz_when_Fp16Ops_l132_2_7 = _zz__zz_when_Fp16Ops_l132_2_8;
  assign _zz__zz_when_Fp16Ops_l132_2_9 = _zz_when_Fp16Ops_l80_5[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_2_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_2_9};
  assign _zz__zz_when_Fp16Ops_l132_2_10 = _zz__zz_when_Fp16Ops_l132_2_11;
  assign _zz__zz_when_Fp16Ops_l132_2_12 = when_Fp16Ops_l112_2;
  assign _zz__zz_when_Fp16Ops_l132_2_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_2_12};
  assign _zz__zz_when_Fp16Ops_l132_2_13 = _zz__zz_when_Fp16Ops_l132_2_14;
  assign _zz__zz_when_Fp16Ops_l132_2_15 = when_Fp16Ops_l125_2;
  assign _zz__zz_when_Fp16Ops_l132_2_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_2_15};
  assign _zz__zz_scale_result_2 = _zz_when_Fp16Ops_l132_2[4 : 0];
  assign _zz__zz_when_Fp16Ops_l125_11 = {1'd0, _zz_when_Fp16Ops_l125_9};
  assign _zz__zz_when_Fp16Ops_l125_11_2 = _zz_when_Fp16Ops_l125_10;
  assign _zz__zz_when_Fp16Ops_l125_11_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_11_2};
  assign _zz__zz_when_Fp16Ops_l132_3_1 = ($signed(_zz__zz_when_Fp16Ops_l132_3_2) + $signed(_zz__zz_when_Fp16Ops_l132_3_10));
  assign _zz__zz_when_Fp16Ops_l132_3_2 = ($signed(_zz__zz_when_Fp16Ops_l132_3_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_3_3 = ($signed(_zz__zz_when_Fp16Ops_l132_3_4) + $signed(_zz__zz_when_Fp16Ops_l132_3_7));
  assign _zz__zz_when_Fp16Ops_l132_3_4 = _zz__zz_when_Fp16Ops_l132_3_5;
  assign _zz__zz_when_Fp16Ops_l132_3_6 = _zz_when_Fp16Ops_l80_6[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_3_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_3_6};
  assign _zz__zz_when_Fp16Ops_l132_3_7 = _zz__zz_when_Fp16Ops_l132_3_8;
  assign _zz__zz_when_Fp16Ops_l132_3_9 = _zz_when_Fp16Ops_l80_7[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_3_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_3_9};
  assign _zz__zz_when_Fp16Ops_l132_3_10 = _zz__zz_when_Fp16Ops_l132_3_11;
  assign _zz__zz_when_Fp16Ops_l132_3_12 = when_Fp16Ops_l112_3;
  assign _zz__zz_when_Fp16Ops_l132_3_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_3_12};
  assign _zz__zz_when_Fp16Ops_l132_3_13 = _zz__zz_when_Fp16Ops_l132_3_14;
  assign _zz__zz_when_Fp16Ops_l132_3_15 = when_Fp16Ops_l125_3;
  assign _zz__zz_when_Fp16Ops_l132_3_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_3_15};
  assign _zz__zz_scale_result_3 = _zz_when_Fp16Ops_l132_3[4 : 0];
  assign _zz__zz_when_Fp16Ops_l125_14 = {1'd0, _zz_when_Fp16Ops_l125_12};
  assign _zz__zz_when_Fp16Ops_l125_14_2 = _zz_when_Fp16Ops_l125_13;
  assign _zz__zz_when_Fp16Ops_l125_14_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_14_2};
  assign _zz__zz_when_Fp16Ops_l132_4_1 = ($signed(_zz__zz_when_Fp16Ops_l132_4_2) + $signed(_zz__zz_when_Fp16Ops_l132_4_10));
  assign _zz__zz_when_Fp16Ops_l132_4_2 = ($signed(_zz__zz_when_Fp16Ops_l132_4_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_4_3 = ($signed(_zz__zz_when_Fp16Ops_l132_4_4) + $signed(_zz__zz_when_Fp16Ops_l132_4_7));
  assign _zz__zz_when_Fp16Ops_l132_4_4 = _zz__zz_when_Fp16Ops_l132_4_5;
  assign _zz__zz_when_Fp16Ops_l132_4_6 = _zz_when_Fp16Ops_l80_8[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_4_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_4_6};
  assign _zz__zz_when_Fp16Ops_l132_4_7 = _zz__zz_when_Fp16Ops_l132_4_8;
  assign _zz__zz_when_Fp16Ops_l132_4_9 = _zz_when_Fp16Ops_l80_9[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_4_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_4_9};
  assign _zz__zz_when_Fp16Ops_l132_4_10 = _zz__zz_when_Fp16Ops_l132_4_11;
  assign _zz__zz_when_Fp16Ops_l132_4_12 = when_Fp16Ops_l112_4;
  assign _zz__zz_when_Fp16Ops_l132_4_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_4_12};
  assign _zz__zz_when_Fp16Ops_l132_4_13 = _zz__zz_when_Fp16Ops_l132_4_14;
  assign _zz__zz_when_Fp16Ops_l132_4_15 = when_Fp16Ops_l125_4;
  assign _zz__zz_when_Fp16Ops_l132_4_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_4_15};
  assign _zz__zz_scale_result_4 = _zz_when_Fp16Ops_l132_4[4 : 0];
  assign _zz__zz_when_Fp16Ops_l125_17 = {1'd0, _zz_when_Fp16Ops_l125_15};
  assign _zz__zz_when_Fp16Ops_l125_17_2 = _zz_when_Fp16Ops_l125_16;
  assign _zz__zz_when_Fp16Ops_l125_17_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_17_2};
  assign _zz__zz_when_Fp16Ops_l132_5_1 = ($signed(_zz__zz_when_Fp16Ops_l132_5_2) + $signed(_zz__zz_when_Fp16Ops_l132_5_10));
  assign _zz__zz_when_Fp16Ops_l132_5_2 = ($signed(_zz__zz_when_Fp16Ops_l132_5_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_5_3 = ($signed(_zz__zz_when_Fp16Ops_l132_5_4) + $signed(_zz__zz_when_Fp16Ops_l132_5_7));
  assign _zz__zz_when_Fp16Ops_l132_5_4 = _zz__zz_when_Fp16Ops_l132_5_5;
  assign _zz__zz_when_Fp16Ops_l132_5_6 = _zz_when_Fp16Ops_l80_10[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_5_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_5_6};
  assign _zz__zz_when_Fp16Ops_l132_5_7 = _zz__zz_when_Fp16Ops_l132_5_8;
  assign _zz__zz_when_Fp16Ops_l132_5_9 = _zz_when_Fp16Ops_l80_11[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_5_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_5_9};
  assign _zz__zz_when_Fp16Ops_l132_5_10 = _zz__zz_when_Fp16Ops_l132_5_11;
  assign _zz__zz_when_Fp16Ops_l132_5_12 = when_Fp16Ops_l112_5;
  assign _zz__zz_when_Fp16Ops_l132_5_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_5_12};
  assign _zz__zz_when_Fp16Ops_l132_5_13 = _zz__zz_when_Fp16Ops_l132_5_14;
  assign _zz__zz_when_Fp16Ops_l132_5_15 = when_Fp16Ops_l125_5;
  assign _zz__zz_when_Fp16Ops_l132_5_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_5_15};
  assign _zz__zz_scale_result_5 = _zz_when_Fp16Ops_l132_5[4 : 0];
  assign _zz__zz_when_Fp16Ops_l125_20 = {1'd0, _zz_when_Fp16Ops_l125_18};
  assign _zz__zz_when_Fp16Ops_l125_20_2 = _zz_when_Fp16Ops_l125_19;
  assign _zz__zz_when_Fp16Ops_l125_20_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_20_2};
  assign _zz__zz_when_Fp16Ops_l132_6_1 = ($signed(_zz__zz_when_Fp16Ops_l132_6_2) + $signed(_zz__zz_when_Fp16Ops_l132_6_10));
  assign _zz__zz_when_Fp16Ops_l132_6_2 = ($signed(_zz__zz_when_Fp16Ops_l132_6_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_6_3 = ($signed(_zz__zz_when_Fp16Ops_l132_6_4) + $signed(_zz__zz_when_Fp16Ops_l132_6_7));
  assign _zz__zz_when_Fp16Ops_l132_6_4 = _zz__zz_when_Fp16Ops_l132_6_5;
  assign _zz__zz_when_Fp16Ops_l132_6_6 = _zz_when_Fp16Ops_l80_12[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_6_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_6_6};
  assign _zz__zz_when_Fp16Ops_l132_6_7 = _zz__zz_when_Fp16Ops_l132_6_8;
  assign _zz__zz_when_Fp16Ops_l132_6_9 = _zz_when_Fp16Ops_l80_13[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_6_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_6_9};
  assign _zz__zz_when_Fp16Ops_l132_6_10 = _zz__zz_when_Fp16Ops_l132_6_11;
  assign _zz__zz_when_Fp16Ops_l132_6_12 = when_Fp16Ops_l112_6;
  assign _zz__zz_when_Fp16Ops_l132_6_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_6_12};
  assign _zz__zz_when_Fp16Ops_l132_6_13 = _zz__zz_when_Fp16Ops_l132_6_14;
  assign _zz__zz_when_Fp16Ops_l132_6_15 = when_Fp16Ops_l125_6;
  assign _zz__zz_when_Fp16Ops_l132_6_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_6_15};
  assign _zz__zz_scale_result_6 = _zz_when_Fp16Ops_l132_6[4 : 0];
  assign _zz__zz_when_Fp16Ops_l125_23 = {1'd0, _zz_when_Fp16Ops_l125_21};
  assign _zz__zz_when_Fp16Ops_l125_23_2 = _zz_when_Fp16Ops_l125_22;
  assign _zz__zz_when_Fp16Ops_l125_23_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_23_2};
  assign _zz__zz_when_Fp16Ops_l132_7_1 = ($signed(_zz__zz_when_Fp16Ops_l132_7_2) + $signed(_zz__zz_when_Fp16Ops_l132_7_10));
  assign _zz__zz_when_Fp16Ops_l132_7_2 = ($signed(_zz__zz_when_Fp16Ops_l132_7_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_7_3 = ($signed(_zz__zz_when_Fp16Ops_l132_7_4) + $signed(_zz__zz_when_Fp16Ops_l132_7_7));
  assign _zz__zz_when_Fp16Ops_l132_7_4 = _zz__zz_when_Fp16Ops_l132_7_5;
  assign _zz__zz_when_Fp16Ops_l132_7_6 = _zz_when_Fp16Ops_l80_14[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_7_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_7_6};
  assign _zz__zz_when_Fp16Ops_l132_7_7 = _zz__zz_when_Fp16Ops_l132_7_8;
  assign _zz__zz_when_Fp16Ops_l132_7_9 = _zz_when_Fp16Ops_l80_15[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_7_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_7_9};
  assign _zz__zz_when_Fp16Ops_l132_7_10 = _zz__zz_when_Fp16Ops_l132_7_11;
  assign _zz__zz_when_Fp16Ops_l132_7_12 = when_Fp16Ops_l112_7;
  assign _zz__zz_when_Fp16Ops_l132_7_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_7_12};
  assign _zz__zz_when_Fp16Ops_l132_7_13 = _zz__zz_when_Fp16Ops_l132_7_14;
  assign _zz__zz_when_Fp16Ops_l132_7_15 = when_Fp16Ops_l125_7;
  assign _zz__zz_when_Fp16Ops_l132_7_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_7_15};
  assign _zz__zz_scale_result_7 = _zz_when_Fp16Ops_l132_7[4 : 0];
  assign _zz_switch_VecAlu_l247 = ((~ _zz_when_VecAlu_l228) + 4'b0001);
  assign _zz_switch_VecAlu_l247_1 = ((~ _zz_when_VecAlu_l228_1) + 4'b0001);
  assign _zz_switch_VecAlu_l247_2 = ((~ _zz_when_VecAlu_l228_2) + 4'b0001);
  assign _zz_switch_VecAlu_l247_3 = ((~ _zz_when_VecAlu_l228_3) + 4'b0001);
  assign _zz_switch_VecAlu_l247_4 = ((~ _zz_when_VecAlu_l228_4) + 4'b0001);
  assign _zz_switch_VecAlu_l247_5 = ((~ _zz_when_VecAlu_l228_5) + 4'b0001);
  assign _zz_switch_VecAlu_l247_6 = ((~ _zz_when_VecAlu_l228_6) + 4'b0001);
  assign _zz_switch_VecAlu_l247_7 = ((~ _zz_when_VecAlu_l228_7) + 4'b0001);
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
  assign _zz__zz_when_Fp16Ops_l236_2 = {1'd0, _zz_when_Fp16Ops_l236};
  assign _zz__zz_when_Fp16Ops_l236_2_1 = {1'd0, _zz_when_Fp16Ops_l236_1};
  assign _zz__zz_when_Fp16Ops_l236_2_2 = {1'd0, _zz_when_Fp16Ops_l236};
  assign _zz__zz_when_Fp16Ops_l236_2_3 = {1'd0, _zz_when_Fp16Ops_l236_1};
  assign _zz__zz_when_Fp16Ops_l302_1_1 = _zz_when_Fp16Ops_l302[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_1 = {1'd0, _zz__zz_when_Fp16Ops_l302_1_1};
  assign _zz__zz_when_Fp16Ops_l302_1_3 = _zz_when_Fp16Ops_l302[1];
  assign _zz__zz_when_Fp16Ops_l302_1_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_1_3};
  assign _zz__zz_when_Fp16Ops_l308 = ($signed(_zz__zz_when_Fp16Ops_l308_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l308_1 = ($signed(_zz__zz_when_Fp16Ops_l308_2) + $signed(_zz__zz_when_Fp16Ops_l308_4));
  assign _zz__zz_when_Fp16Ops_l308_2 = _zz__zz_when_Fp16Ops_l308_3;
  assign _zz__zz_when_Fp16Ops_l308_3 = {3'd0, _zz_when_Fp16Ops_l217_2};
  assign _zz__zz_when_Fp16Ops_l308_4 = _zz__zz_when_Fp16Ops_l308_5;
  assign _zz__zz_when_Fp16Ops_l308_5 = {4'd0, switch_Fp16Ops_l276};
  assign _zz__zz_when_Fp16Ops_l308_6 = _zz__zz_when_Fp16Ops_l308_7;
  assign _zz__zz_when_Fp16Ops_l308_8 = when_Fp16Ops_l302;
  assign _zz__zz_when_Fp16Ops_l308_7 = {7'd0, _zz__zz_when_Fp16Ops_l308_8};
  assign _zz__zz_add_result_0 = _zz_when_Fp16Ops_l308[4 : 0];
  assign _zz__zz_when_Fp16Ops_l236_5 = {1'd0, _zz_when_Fp16Ops_l236_3};
  assign _zz__zz_when_Fp16Ops_l236_5_1 = {1'd0, _zz_when_Fp16Ops_l236_4};
  assign _zz__zz_when_Fp16Ops_l236_5_2 = {1'd0, _zz_when_Fp16Ops_l236_3};
  assign _zz__zz_when_Fp16Ops_l236_5_3 = {1'd0, _zz_when_Fp16Ops_l236_4};
  assign _zz__zz_when_Fp16Ops_l302_3_1 = _zz_when_Fp16Ops_l302_2[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_3 = {1'd0, _zz__zz_when_Fp16Ops_l302_3_1};
  assign _zz__zz_when_Fp16Ops_l302_3_3 = _zz_when_Fp16Ops_l302_2[1];
  assign _zz__zz_when_Fp16Ops_l302_3_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_3_3};
  assign _zz__zz_when_Fp16Ops_l308_1_1 = ($signed(_zz__zz_when_Fp16Ops_l308_1_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l308_1_2 = ($signed(_zz__zz_when_Fp16Ops_l308_1_3) + $signed(_zz__zz_when_Fp16Ops_l308_1_5));
  assign _zz__zz_when_Fp16Ops_l308_1_3 = _zz__zz_when_Fp16Ops_l308_1_4;
  assign _zz__zz_when_Fp16Ops_l308_1_4 = {3'd0, _zz_when_Fp16Ops_l217_6};
  assign _zz__zz_when_Fp16Ops_l308_1_5 = _zz__zz_when_Fp16Ops_l308_1_6;
  assign _zz__zz_when_Fp16Ops_l308_1_6 = {4'd0, switch_Fp16Ops_l276_1};
  assign _zz__zz_when_Fp16Ops_l308_1_7 = _zz__zz_when_Fp16Ops_l308_1_8;
  assign _zz__zz_when_Fp16Ops_l308_1_9 = when_Fp16Ops_l302_1;
  assign _zz__zz_when_Fp16Ops_l308_1_8 = {7'd0, _zz__zz_when_Fp16Ops_l308_1_9};
  assign _zz__zz_sub_result_0 = _zz_when_Fp16Ops_l308_1[4 : 0];
  assign _zz__zz_when_Fp16Ops_l125_26 = {1'd0, _zz_when_Fp16Ops_l125_24};
  assign _zz__zz_when_Fp16Ops_l125_26_2 = _zz_when_Fp16Ops_l125_25;
  assign _zz__zz_when_Fp16Ops_l125_26_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_26_2};
  assign _zz__zz_when_Fp16Ops_l132_8_1 = ($signed(_zz__zz_when_Fp16Ops_l132_8_2) + $signed(_zz__zz_when_Fp16Ops_l132_8_10));
  assign _zz__zz_when_Fp16Ops_l132_8_2 = ($signed(_zz__zz_when_Fp16Ops_l132_8_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_8_3 = ($signed(_zz__zz_when_Fp16Ops_l132_8_4) + $signed(_zz__zz_when_Fp16Ops_l132_8_7));
  assign _zz__zz_when_Fp16Ops_l132_8_4 = _zz__zz_when_Fp16Ops_l132_8_5;
  assign _zz__zz_when_Fp16Ops_l132_8_6 = _zz_when_Fp16Ops_l80_16[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_8_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_8_6};
  assign _zz__zz_when_Fp16Ops_l132_8_7 = _zz__zz_when_Fp16Ops_l132_8_8;
  assign _zz__zz_when_Fp16Ops_l132_8_9 = _zz_when_Fp16Ops_l80_17[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_8_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_8_9};
  assign _zz__zz_when_Fp16Ops_l132_8_10 = _zz__zz_when_Fp16Ops_l132_8_11;
  assign _zz__zz_when_Fp16Ops_l132_8_12 = when_Fp16Ops_l112_8;
  assign _zz__zz_when_Fp16Ops_l132_8_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_8_12};
  assign _zz__zz_when_Fp16Ops_l132_8_13 = _zz__zz_when_Fp16Ops_l132_8_14;
  assign _zz__zz_when_Fp16Ops_l132_8_15 = when_Fp16Ops_l125_8;
  assign _zz__zz_when_Fp16Ops_l132_8_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_8_15};
  assign _zz__zz_mul_result_0 = _zz_when_Fp16Ops_l132_8[4 : 0];
  assign _zz__zz_when_Fp16Ops_l236_8 = {1'd0, _zz_when_Fp16Ops_l236_6};
  assign _zz__zz_when_Fp16Ops_l236_8_1 = {1'd0, _zz_when_Fp16Ops_l236_7};
  assign _zz__zz_when_Fp16Ops_l236_8_2 = {1'd0, _zz_when_Fp16Ops_l236_6};
  assign _zz__zz_when_Fp16Ops_l236_8_3 = {1'd0, _zz_when_Fp16Ops_l236_7};
  assign _zz__zz_when_Fp16Ops_l302_5_1 = _zz_when_Fp16Ops_l302_4[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_5 = {1'd0, _zz__zz_when_Fp16Ops_l302_5_1};
  assign _zz__zz_when_Fp16Ops_l302_5_3 = _zz_when_Fp16Ops_l302_4[1];
  assign _zz__zz_when_Fp16Ops_l302_5_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_5_3};
  assign _zz__zz_when_Fp16Ops_l308_2_1 = ($signed(_zz__zz_when_Fp16Ops_l308_2_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l308_2_2 = ($signed(_zz__zz_when_Fp16Ops_l308_2_3) + $signed(_zz__zz_when_Fp16Ops_l308_2_5));
  assign _zz__zz_when_Fp16Ops_l308_2_3 = _zz__zz_when_Fp16Ops_l308_2_4;
  assign _zz__zz_when_Fp16Ops_l308_2_4 = {3'd0, _zz_when_Fp16Ops_l217_10};
  assign _zz__zz_when_Fp16Ops_l308_2_5 = _zz__zz_when_Fp16Ops_l308_2_6;
  assign _zz__zz_when_Fp16Ops_l308_2_6 = {4'd0, switch_Fp16Ops_l276_2};
  assign _zz__zz_when_Fp16Ops_l308_2_7 = _zz__zz_when_Fp16Ops_l308_2_8;
  assign _zz__zz_when_Fp16Ops_l308_2_9 = when_Fp16Ops_l302_2;
  assign _zz__zz_when_Fp16Ops_l308_2_8 = {7'd0, _zz__zz_when_Fp16Ops_l308_2_9};
  assign _zz__zz_add_result_1 = _zz_when_Fp16Ops_l308_2[4 : 0];
  assign _zz__zz_when_Fp16Ops_l236_11 = {1'd0, _zz_when_Fp16Ops_l236_9};
  assign _zz__zz_when_Fp16Ops_l236_11_1 = {1'd0, _zz_when_Fp16Ops_l236_10};
  assign _zz__zz_when_Fp16Ops_l236_11_2 = {1'd0, _zz_when_Fp16Ops_l236_9};
  assign _zz__zz_when_Fp16Ops_l236_11_3 = {1'd0, _zz_when_Fp16Ops_l236_10};
  assign _zz__zz_when_Fp16Ops_l302_7_1 = _zz_when_Fp16Ops_l302_6[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_7 = {1'd0, _zz__zz_when_Fp16Ops_l302_7_1};
  assign _zz__zz_when_Fp16Ops_l302_7_3 = _zz_when_Fp16Ops_l302_6[1];
  assign _zz__zz_when_Fp16Ops_l302_7_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_7_3};
  assign _zz__zz_when_Fp16Ops_l308_3_1 = ($signed(_zz__zz_when_Fp16Ops_l308_3_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l308_3_2 = ($signed(_zz__zz_when_Fp16Ops_l308_3_3) + $signed(_zz__zz_when_Fp16Ops_l308_3_5));
  assign _zz__zz_when_Fp16Ops_l308_3_3 = _zz__zz_when_Fp16Ops_l308_3_4;
  assign _zz__zz_when_Fp16Ops_l308_3_4 = {3'd0, _zz_when_Fp16Ops_l217_14};
  assign _zz__zz_when_Fp16Ops_l308_3_5 = _zz__zz_when_Fp16Ops_l308_3_6;
  assign _zz__zz_when_Fp16Ops_l308_3_6 = {4'd0, switch_Fp16Ops_l276_3};
  assign _zz__zz_when_Fp16Ops_l308_3_7 = _zz__zz_when_Fp16Ops_l308_3_8;
  assign _zz__zz_when_Fp16Ops_l308_3_9 = when_Fp16Ops_l302_3;
  assign _zz__zz_when_Fp16Ops_l308_3_8 = {7'd0, _zz__zz_when_Fp16Ops_l308_3_9};
  assign _zz__zz_sub_result_1 = _zz_when_Fp16Ops_l308_3[4 : 0];
  assign _zz__zz_when_Fp16Ops_l125_29 = {1'd0, _zz_when_Fp16Ops_l125_27};
  assign _zz__zz_when_Fp16Ops_l125_29_2 = _zz_when_Fp16Ops_l125_28;
  assign _zz__zz_when_Fp16Ops_l125_29_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_29_2};
  assign _zz__zz_when_Fp16Ops_l132_9_1 = ($signed(_zz__zz_when_Fp16Ops_l132_9_2) + $signed(_zz__zz_when_Fp16Ops_l132_9_10));
  assign _zz__zz_when_Fp16Ops_l132_9_2 = ($signed(_zz__zz_when_Fp16Ops_l132_9_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_9_3 = ($signed(_zz__zz_when_Fp16Ops_l132_9_4) + $signed(_zz__zz_when_Fp16Ops_l132_9_7));
  assign _zz__zz_when_Fp16Ops_l132_9_4 = _zz__zz_when_Fp16Ops_l132_9_5;
  assign _zz__zz_when_Fp16Ops_l132_9_6 = _zz_when_Fp16Ops_l80_18[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_9_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_9_6};
  assign _zz__zz_when_Fp16Ops_l132_9_7 = _zz__zz_when_Fp16Ops_l132_9_8;
  assign _zz__zz_when_Fp16Ops_l132_9_9 = _zz_when_Fp16Ops_l80_19[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_9_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_9_9};
  assign _zz__zz_when_Fp16Ops_l132_9_10 = _zz__zz_when_Fp16Ops_l132_9_11;
  assign _zz__zz_when_Fp16Ops_l132_9_12 = when_Fp16Ops_l112_9;
  assign _zz__zz_when_Fp16Ops_l132_9_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_9_12};
  assign _zz__zz_when_Fp16Ops_l132_9_13 = _zz__zz_when_Fp16Ops_l132_9_14;
  assign _zz__zz_when_Fp16Ops_l132_9_15 = when_Fp16Ops_l125_9;
  assign _zz__zz_when_Fp16Ops_l132_9_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_9_15};
  assign _zz__zz_mul_result_1 = _zz_when_Fp16Ops_l132_9[4 : 0];
  assign _zz__zz_when_Fp16Ops_l236_14 = {1'd0, _zz_when_Fp16Ops_l236_12};
  assign _zz__zz_when_Fp16Ops_l236_14_1 = {1'd0, _zz_when_Fp16Ops_l236_13};
  assign _zz__zz_when_Fp16Ops_l236_14_2 = {1'd0, _zz_when_Fp16Ops_l236_12};
  assign _zz__zz_when_Fp16Ops_l236_14_3 = {1'd0, _zz_when_Fp16Ops_l236_13};
  assign _zz__zz_when_Fp16Ops_l302_9_1 = _zz_when_Fp16Ops_l302_8[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_9 = {1'd0, _zz__zz_when_Fp16Ops_l302_9_1};
  assign _zz__zz_when_Fp16Ops_l302_9_3 = _zz_when_Fp16Ops_l302_8[1];
  assign _zz__zz_when_Fp16Ops_l302_9_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_9_3};
  assign _zz__zz_when_Fp16Ops_l308_4_1 = ($signed(_zz__zz_when_Fp16Ops_l308_4_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l308_4_2 = ($signed(_zz__zz_when_Fp16Ops_l308_4_3) + $signed(_zz__zz_when_Fp16Ops_l308_4_5));
  assign _zz__zz_when_Fp16Ops_l308_4_3 = _zz__zz_when_Fp16Ops_l308_4_4;
  assign _zz__zz_when_Fp16Ops_l308_4_4 = {3'd0, _zz_when_Fp16Ops_l217_18};
  assign _zz__zz_when_Fp16Ops_l308_4_5 = _zz__zz_when_Fp16Ops_l308_4_6;
  assign _zz__zz_when_Fp16Ops_l308_4_6 = {4'd0, switch_Fp16Ops_l276_4};
  assign _zz__zz_when_Fp16Ops_l308_4_7 = _zz__zz_when_Fp16Ops_l308_4_8;
  assign _zz__zz_when_Fp16Ops_l308_4_9 = when_Fp16Ops_l302_4;
  assign _zz__zz_when_Fp16Ops_l308_4_8 = {7'd0, _zz__zz_when_Fp16Ops_l308_4_9};
  assign _zz__zz_add_result_2 = _zz_when_Fp16Ops_l308_4[4 : 0];
  assign _zz__zz_when_Fp16Ops_l236_17 = {1'd0, _zz_when_Fp16Ops_l236_15};
  assign _zz__zz_when_Fp16Ops_l236_17_1 = {1'd0, _zz_when_Fp16Ops_l236_16};
  assign _zz__zz_when_Fp16Ops_l236_17_2 = {1'd0, _zz_when_Fp16Ops_l236_15};
  assign _zz__zz_when_Fp16Ops_l236_17_3 = {1'd0, _zz_when_Fp16Ops_l236_16};
  assign _zz__zz_when_Fp16Ops_l302_11_1 = _zz_when_Fp16Ops_l302_10[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_11 = {1'd0, _zz__zz_when_Fp16Ops_l302_11_1};
  assign _zz__zz_when_Fp16Ops_l302_11_3 = _zz_when_Fp16Ops_l302_10[1];
  assign _zz__zz_when_Fp16Ops_l302_11_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_11_3};
  assign _zz__zz_when_Fp16Ops_l308_5_1 = ($signed(_zz__zz_when_Fp16Ops_l308_5_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l308_5_2 = ($signed(_zz__zz_when_Fp16Ops_l308_5_3) + $signed(_zz__zz_when_Fp16Ops_l308_5_5));
  assign _zz__zz_when_Fp16Ops_l308_5_3 = _zz__zz_when_Fp16Ops_l308_5_4;
  assign _zz__zz_when_Fp16Ops_l308_5_4 = {3'd0, _zz_when_Fp16Ops_l217_22};
  assign _zz__zz_when_Fp16Ops_l308_5_5 = _zz__zz_when_Fp16Ops_l308_5_6;
  assign _zz__zz_when_Fp16Ops_l308_5_6 = {4'd0, switch_Fp16Ops_l276_5};
  assign _zz__zz_when_Fp16Ops_l308_5_7 = _zz__zz_when_Fp16Ops_l308_5_8;
  assign _zz__zz_when_Fp16Ops_l308_5_9 = when_Fp16Ops_l302_5;
  assign _zz__zz_when_Fp16Ops_l308_5_8 = {7'd0, _zz__zz_when_Fp16Ops_l308_5_9};
  assign _zz__zz_sub_result_2 = _zz_when_Fp16Ops_l308_5[4 : 0];
  assign _zz__zz_when_Fp16Ops_l125_32 = {1'd0, _zz_when_Fp16Ops_l125_30};
  assign _zz__zz_when_Fp16Ops_l125_32_2 = _zz_when_Fp16Ops_l125_31;
  assign _zz__zz_when_Fp16Ops_l125_32_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_32_2};
  assign _zz__zz_when_Fp16Ops_l132_10_1 = ($signed(_zz__zz_when_Fp16Ops_l132_10_2) + $signed(_zz__zz_when_Fp16Ops_l132_10_10));
  assign _zz__zz_when_Fp16Ops_l132_10_2 = ($signed(_zz__zz_when_Fp16Ops_l132_10_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_10_3 = ($signed(_zz__zz_when_Fp16Ops_l132_10_4) + $signed(_zz__zz_when_Fp16Ops_l132_10_7));
  assign _zz__zz_when_Fp16Ops_l132_10_4 = _zz__zz_when_Fp16Ops_l132_10_5;
  assign _zz__zz_when_Fp16Ops_l132_10_6 = _zz_when_Fp16Ops_l80_20[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_10_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_10_6};
  assign _zz__zz_when_Fp16Ops_l132_10_7 = _zz__zz_when_Fp16Ops_l132_10_8;
  assign _zz__zz_when_Fp16Ops_l132_10_9 = _zz_when_Fp16Ops_l80_21[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_10_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_10_9};
  assign _zz__zz_when_Fp16Ops_l132_10_10 = _zz__zz_when_Fp16Ops_l132_10_11;
  assign _zz__zz_when_Fp16Ops_l132_10_12 = when_Fp16Ops_l112_10;
  assign _zz__zz_when_Fp16Ops_l132_10_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_10_12};
  assign _zz__zz_when_Fp16Ops_l132_10_13 = _zz__zz_when_Fp16Ops_l132_10_14;
  assign _zz__zz_when_Fp16Ops_l132_10_15 = when_Fp16Ops_l125_10;
  assign _zz__zz_when_Fp16Ops_l132_10_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_10_15};
  assign _zz__zz_mul_result_2 = _zz_when_Fp16Ops_l132_10[4 : 0];
  assign _zz__zz_when_Fp16Ops_l236_20 = {1'd0, _zz_when_Fp16Ops_l236_18};
  assign _zz__zz_when_Fp16Ops_l236_20_1 = {1'd0, _zz_when_Fp16Ops_l236_19};
  assign _zz__zz_when_Fp16Ops_l236_20_2 = {1'd0, _zz_when_Fp16Ops_l236_18};
  assign _zz__zz_when_Fp16Ops_l236_20_3 = {1'd0, _zz_when_Fp16Ops_l236_19};
  assign _zz__zz_when_Fp16Ops_l302_13_1 = _zz_when_Fp16Ops_l302_12[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_13 = {1'd0, _zz__zz_when_Fp16Ops_l302_13_1};
  assign _zz__zz_when_Fp16Ops_l302_13_3 = _zz_when_Fp16Ops_l302_12[1];
  assign _zz__zz_when_Fp16Ops_l302_13_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_13_3};
  assign _zz__zz_when_Fp16Ops_l308_6_1 = ($signed(_zz__zz_when_Fp16Ops_l308_6_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l308_6_2 = ($signed(_zz__zz_when_Fp16Ops_l308_6_3) + $signed(_zz__zz_when_Fp16Ops_l308_6_5));
  assign _zz__zz_when_Fp16Ops_l308_6_3 = _zz__zz_when_Fp16Ops_l308_6_4;
  assign _zz__zz_when_Fp16Ops_l308_6_4 = {3'd0, _zz_when_Fp16Ops_l217_26};
  assign _zz__zz_when_Fp16Ops_l308_6_5 = _zz__zz_when_Fp16Ops_l308_6_6;
  assign _zz__zz_when_Fp16Ops_l308_6_6 = {4'd0, switch_Fp16Ops_l276_6};
  assign _zz__zz_when_Fp16Ops_l308_6_7 = _zz__zz_when_Fp16Ops_l308_6_8;
  assign _zz__zz_when_Fp16Ops_l308_6_9 = when_Fp16Ops_l302_6;
  assign _zz__zz_when_Fp16Ops_l308_6_8 = {7'd0, _zz__zz_when_Fp16Ops_l308_6_9};
  assign _zz__zz_add_result_3 = _zz_when_Fp16Ops_l308_6[4 : 0];
  assign _zz__zz_when_Fp16Ops_l236_23 = {1'd0, _zz_when_Fp16Ops_l236_21};
  assign _zz__zz_when_Fp16Ops_l236_23_1 = {1'd0, _zz_when_Fp16Ops_l236_22};
  assign _zz__zz_when_Fp16Ops_l236_23_2 = {1'd0, _zz_when_Fp16Ops_l236_21};
  assign _zz__zz_when_Fp16Ops_l236_23_3 = {1'd0, _zz_when_Fp16Ops_l236_22};
  assign _zz__zz_when_Fp16Ops_l302_15_1 = _zz_when_Fp16Ops_l302_14[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_15 = {1'd0, _zz__zz_when_Fp16Ops_l302_15_1};
  assign _zz__zz_when_Fp16Ops_l302_15_3 = _zz_when_Fp16Ops_l302_14[1];
  assign _zz__zz_when_Fp16Ops_l302_15_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_15_3};
  assign _zz__zz_when_Fp16Ops_l308_7_1 = ($signed(_zz__zz_when_Fp16Ops_l308_7_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l308_7_2 = ($signed(_zz__zz_when_Fp16Ops_l308_7_3) + $signed(_zz__zz_when_Fp16Ops_l308_7_5));
  assign _zz__zz_when_Fp16Ops_l308_7_3 = _zz__zz_when_Fp16Ops_l308_7_4;
  assign _zz__zz_when_Fp16Ops_l308_7_4 = {3'd0, _zz_when_Fp16Ops_l217_30};
  assign _zz__zz_when_Fp16Ops_l308_7_5 = _zz__zz_when_Fp16Ops_l308_7_6;
  assign _zz__zz_when_Fp16Ops_l308_7_6 = {4'd0, switch_Fp16Ops_l276_7};
  assign _zz__zz_when_Fp16Ops_l308_7_7 = _zz__zz_when_Fp16Ops_l308_7_8;
  assign _zz__zz_when_Fp16Ops_l308_7_9 = when_Fp16Ops_l302_7;
  assign _zz__zz_when_Fp16Ops_l308_7_8 = {7'd0, _zz__zz_when_Fp16Ops_l308_7_9};
  assign _zz__zz_sub_result_3 = _zz_when_Fp16Ops_l308_7[4 : 0];
  assign _zz__zz_when_Fp16Ops_l125_35 = {1'd0, _zz_when_Fp16Ops_l125_33};
  assign _zz__zz_when_Fp16Ops_l125_35_2 = _zz_when_Fp16Ops_l125_34;
  assign _zz__zz_when_Fp16Ops_l125_35_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_35_2};
  assign _zz__zz_when_Fp16Ops_l132_11_1 = ($signed(_zz__zz_when_Fp16Ops_l132_11_2) + $signed(_zz__zz_when_Fp16Ops_l132_11_10));
  assign _zz__zz_when_Fp16Ops_l132_11_2 = ($signed(_zz__zz_when_Fp16Ops_l132_11_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_11_3 = ($signed(_zz__zz_when_Fp16Ops_l132_11_4) + $signed(_zz__zz_when_Fp16Ops_l132_11_7));
  assign _zz__zz_when_Fp16Ops_l132_11_4 = _zz__zz_when_Fp16Ops_l132_11_5;
  assign _zz__zz_when_Fp16Ops_l132_11_6 = _zz_when_Fp16Ops_l80_22[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_11_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_11_6};
  assign _zz__zz_when_Fp16Ops_l132_11_7 = _zz__zz_when_Fp16Ops_l132_11_8;
  assign _zz__zz_when_Fp16Ops_l132_11_9 = _zz_when_Fp16Ops_l80_23[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_11_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_11_9};
  assign _zz__zz_when_Fp16Ops_l132_11_10 = _zz__zz_when_Fp16Ops_l132_11_11;
  assign _zz__zz_when_Fp16Ops_l132_11_12 = when_Fp16Ops_l112_11;
  assign _zz__zz_when_Fp16Ops_l132_11_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_11_12};
  assign _zz__zz_when_Fp16Ops_l132_11_13 = _zz__zz_when_Fp16Ops_l132_11_14;
  assign _zz__zz_when_Fp16Ops_l132_11_15 = when_Fp16Ops_l125_11;
  assign _zz__zz_when_Fp16Ops_l132_11_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_11_15};
  assign _zz__zz_mul_result_3 = _zz_when_Fp16Ops_l132_11[4 : 0];
  assign _zz__zz_when_Fp16Ops_l236_26 = {1'd0, _zz_when_Fp16Ops_l236_24};
  assign _zz__zz_when_Fp16Ops_l236_26_1 = {1'd0, _zz_when_Fp16Ops_l236_25};
  assign _zz__zz_when_Fp16Ops_l236_26_2 = {1'd0, _zz_when_Fp16Ops_l236_24};
  assign _zz__zz_when_Fp16Ops_l236_26_3 = {1'd0, _zz_when_Fp16Ops_l236_25};
  assign _zz__zz_when_Fp16Ops_l302_17_1 = _zz_when_Fp16Ops_l302_16[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_17 = {1'd0, _zz__zz_when_Fp16Ops_l302_17_1};
  assign _zz__zz_when_Fp16Ops_l302_17_3 = _zz_when_Fp16Ops_l302_16[1];
  assign _zz__zz_when_Fp16Ops_l302_17_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_17_3};
  assign _zz__zz_when_Fp16Ops_l308_8_1 = ($signed(_zz__zz_when_Fp16Ops_l308_8_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l308_8_2 = ($signed(_zz__zz_when_Fp16Ops_l308_8_3) + $signed(_zz__zz_when_Fp16Ops_l308_8_5));
  assign _zz__zz_when_Fp16Ops_l308_8_3 = _zz__zz_when_Fp16Ops_l308_8_4;
  assign _zz__zz_when_Fp16Ops_l308_8_4 = {3'd0, _zz_when_Fp16Ops_l217_34};
  assign _zz__zz_when_Fp16Ops_l308_8_5 = _zz__zz_when_Fp16Ops_l308_8_6;
  assign _zz__zz_when_Fp16Ops_l308_8_6 = {4'd0, switch_Fp16Ops_l276_8};
  assign _zz__zz_when_Fp16Ops_l308_8_7 = _zz__zz_when_Fp16Ops_l308_8_8;
  assign _zz__zz_when_Fp16Ops_l308_8_9 = when_Fp16Ops_l302_8;
  assign _zz__zz_when_Fp16Ops_l308_8_8 = {7'd0, _zz__zz_when_Fp16Ops_l308_8_9};
  assign _zz__zz_add_result_4 = _zz_when_Fp16Ops_l308_8[4 : 0];
  assign _zz__zz_when_Fp16Ops_l236_29 = {1'd0, _zz_when_Fp16Ops_l236_27};
  assign _zz__zz_when_Fp16Ops_l236_29_1 = {1'd0, _zz_when_Fp16Ops_l236_28};
  assign _zz__zz_when_Fp16Ops_l236_29_2 = {1'd0, _zz_when_Fp16Ops_l236_27};
  assign _zz__zz_when_Fp16Ops_l236_29_3 = {1'd0, _zz_when_Fp16Ops_l236_28};
  assign _zz__zz_when_Fp16Ops_l302_19_1 = _zz_when_Fp16Ops_l302_18[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_19 = {1'd0, _zz__zz_when_Fp16Ops_l302_19_1};
  assign _zz__zz_when_Fp16Ops_l302_19_3 = _zz_when_Fp16Ops_l302_18[1];
  assign _zz__zz_when_Fp16Ops_l302_19_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_19_3};
  assign _zz__zz_when_Fp16Ops_l308_9 = ($signed(_zz__zz_when_Fp16Ops_l308_9_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l308_9_1 = ($signed(_zz__zz_when_Fp16Ops_l308_9_2) + $signed(_zz__zz_when_Fp16Ops_l308_9_4));
  assign _zz__zz_when_Fp16Ops_l308_9_2 = _zz__zz_when_Fp16Ops_l308_9_3;
  assign _zz__zz_when_Fp16Ops_l308_9_3 = {3'd0, _zz_when_Fp16Ops_l217_38};
  assign _zz__zz_when_Fp16Ops_l308_9_4 = _zz__zz_when_Fp16Ops_l308_9_5;
  assign _zz__zz_when_Fp16Ops_l308_9_5 = {4'd0, switch_Fp16Ops_l276_9};
  assign _zz__zz_when_Fp16Ops_l308_9_6 = _zz__zz_when_Fp16Ops_l308_9_7;
  assign _zz__zz_when_Fp16Ops_l308_9_8 = when_Fp16Ops_l302_9;
  assign _zz__zz_when_Fp16Ops_l308_9_7 = {7'd0, _zz__zz_when_Fp16Ops_l308_9_8};
  assign _zz__zz_sub_result_4 = _zz_when_Fp16Ops_l308_9[4 : 0];
  assign _zz__zz_when_Fp16Ops_l125_38 = {1'd0, _zz_when_Fp16Ops_l125_36};
  assign _zz__zz_when_Fp16Ops_l125_38_2 = _zz_when_Fp16Ops_l125_37;
  assign _zz__zz_when_Fp16Ops_l125_38_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_38_2};
  assign _zz__zz_when_Fp16Ops_l132_12_1 = ($signed(_zz__zz_when_Fp16Ops_l132_12_2) + $signed(_zz__zz_when_Fp16Ops_l132_12_10));
  assign _zz__zz_when_Fp16Ops_l132_12_2 = ($signed(_zz__zz_when_Fp16Ops_l132_12_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_12_3 = ($signed(_zz__zz_when_Fp16Ops_l132_12_4) + $signed(_zz__zz_when_Fp16Ops_l132_12_7));
  assign _zz__zz_when_Fp16Ops_l132_12_4 = _zz__zz_when_Fp16Ops_l132_12_5;
  assign _zz__zz_when_Fp16Ops_l132_12_6 = _zz_when_Fp16Ops_l80_24[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_12_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_12_6};
  assign _zz__zz_when_Fp16Ops_l132_12_7 = _zz__zz_when_Fp16Ops_l132_12_8;
  assign _zz__zz_when_Fp16Ops_l132_12_9 = _zz_when_Fp16Ops_l80_25[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_12_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_12_9};
  assign _zz__zz_when_Fp16Ops_l132_12_10 = _zz__zz_when_Fp16Ops_l132_12_11;
  assign _zz__zz_when_Fp16Ops_l132_12_12 = when_Fp16Ops_l112_12;
  assign _zz__zz_when_Fp16Ops_l132_12_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_12_12};
  assign _zz__zz_when_Fp16Ops_l132_12_13 = _zz__zz_when_Fp16Ops_l132_12_14;
  assign _zz__zz_when_Fp16Ops_l132_12_15 = when_Fp16Ops_l125_12;
  assign _zz__zz_when_Fp16Ops_l132_12_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_12_15};
  assign _zz__zz_mul_result_4 = _zz_when_Fp16Ops_l132_12[4 : 0];
  assign _zz__zz_when_Fp16Ops_l236_32 = {1'd0, _zz_when_Fp16Ops_l236_30};
  assign _zz__zz_when_Fp16Ops_l236_32_1 = {1'd0, _zz_when_Fp16Ops_l236_31};
  assign _zz__zz_when_Fp16Ops_l236_32_2 = {1'd0, _zz_when_Fp16Ops_l236_30};
  assign _zz__zz_when_Fp16Ops_l236_32_3 = {1'd0, _zz_when_Fp16Ops_l236_31};
  assign _zz__zz_when_Fp16Ops_l302_21_1 = _zz_when_Fp16Ops_l302_20[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_21 = {1'd0, _zz__zz_when_Fp16Ops_l302_21_1};
  assign _zz__zz_when_Fp16Ops_l302_21_3 = _zz_when_Fp16Ops_l302_20[1];
  assign _zz__zz_when_Fp16Ops_l302_21_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_21_3};
  assign _zz__zz_when_Fp16Ops_l308_10 = ($signed(_zz__zz_when_Fp16Ops_l308_10_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l308_10_1 = ($signed(_zz__zz_when_Fp16Ops_l308_10_2) + $signed(_zz__zz_when_Fp16Ops_l308_10_4));
  assign _zz__zz_when_Fp16Ops_l308_10_2 = _zz__zz_when_Fp16Ops_l308_10_3;
  assign _zz__zz_when_Fp16Ops_l308_10_3 = {3'd0, _zz_when_Fp16Ops_l217_42};
  assign _zz__zz_when_Fp16Ops_l308_10_4 = _zz__zz_when_Fp16Ops_l308_10_5;
  assign _zz__zz_when_Fp16Ops_l308_10_5 = {4'd0, switch_Fp16Ops_l276_10};
  assign _zz__zz_when_Fp16Ops_l308_10_6 = _zz__zz_when_Fp16Ops_l308_10_7;
  assign _zz__zz_when_Fp16Ops_l308_10_8 = when_Fp16Ops_l302_10;
  assign _zz__zz_when_Fp16Ops_l308_10_7 = {7'd0, _zz__zz_when_Fp16Ops_l308_10_8};
  assign _zz__zz_add_result_5 = _zz_when_Fp16Ops_l308_10[4 : 0];
  assign _zz__zz_when_Fp16Ops_l236_35 = {1'd0, _zz_when_Fp16Ops_l236_33};
  assign _zz__zz_when_Fp16Ops_l236_35_1 = {1'd0, _zz_when_Fp16Ops_l236_34};
  assign _zz__zz_when_Fp16Ops_l236_35_2 = {1'd0, _zz_when_Fp16Ops_l236_33};
  assign _zz__zz_when_Fp16Ops_l236_35_3 = {1'd0, _zz_when_Fp16Ops_l236_34};
  assign _zz__zz_when_Fp16Ops_l302_23_1 = _zz_when_Fp16Ops_l302_22[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_23 = {1'd0, _zz__zz_when_Fp16Ops_l302_23_1};
  assign _zz__zz_when_Fp16Ops_l302_23_3 = _zz_when_Fp16Ops_l302_22[1];
  assign _zz__zz_when_Fp16Ops_l302_23_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_23_3};
  assign _zz__zz_when_Fp16Ops_l308_11 = ($signed(_zz__zz_when_Fp16Ops_l308_11_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l308_11_1 = ($signed(_zz__zz_when_Fp16Ops_l308_11_2) + $signed(_zz__zz_when_Fp16Ops_l308_11_4));
  assign _zz__zz_when_Fp16Ops_l308_11_2 = _zz__zz_when_Fp16Ops_l308_11_3;
  assign _zz__zz_when_Fp16Ops_l308_11_3 = {3'd0, _zz_when_Fp16Ops_l217_46};
  assign _zz__zz_when_Fp16Ops_l308_11_4 = _zz__zz_when_Fp16Ops_l308_11_5;
  assign _zz__zz_when_Fp16Ops_l308_11_5 = {4'd0, switch_Fp16Ops_l276_11};
  assign _zz__zz_when_Fp16Ops_l308_11_6 = _zz__zz_when_Fp16Ops_l308_11_7;
  assign _zz__zz_when_Fp16Ops_l308_11_8 = when_Fp16Ops_l302_11;
  assign _zz__zz_when_Fp16Ops_l308_11_7 = {7'd0, _zz__zz_when_Fp16Ops_l308_11_8};
  assign _zz__zz_sub_result_5 = _zz_when_Fp16Ops_l308_11[4 : 0];
  assign _zz__zz_when_Fp16Ops_l125_41 = {1'd0, _zz_when_Fp16Ops_l125_39};
  assign _zz__zz_when_Fp16Ops_l125_41_2 = _zz_when_Fp16Ops_l125_40;
  assign _zz__zz_when_Fp16Ops_l125_41_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_41_2};
  assign _zz__zz_when_Fp16Ops_l132_13_1 = ($signed(_zz__zz_when_Fp16Ops_l132_13_2) + $signed(_zz__zz_when_Fp16Ops_l132_13_10));
  assign _zz__zz_when_Fp16Ops_l132_13_2 = ($signed(_zz__zz_when_Fp16Ops_l132_13_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_13_3 = ($signed(_zz__zz_when_Fp16Ops_l132_13_4) + $signed(_zz__zz_when_Fp16Ops_l132_13_7));
  assign _zz__zz_when_Fp16Ops_l132_13_4 = _zz__zz_when_Fp16Ops_l132_13_5;
  assign _zz__zz_when_Fp16Ops_l132_13_6 = _zz_when_Fp16Ops_l80_26[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_13_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_13_6};
  assign _zz__zz_when_Fp16Ops_l132_13_7 = _zz__zz_when_Fp16Ops_l132_13_8;
  assign _zz__zz_when_Fp16Ops_l132_13_9 = _zz_when_Fp16Ops_l80_27[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_13_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_13_9};
  assign _zz__zz_when_Fp16Ops_l132_13_10 = _zz__zz_when_Fp16Ops_l132_13_11;
  assign _zz__zz_when_Fp16Ops_l132_13_12 = when_Fp16Ops_l112_13;
  assign _zz__zz_when_Fp16Ops_l132_13_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_13_12};
  assign _zz__zz_when_Fp16Ops_l132_13_13 = _zz__zz_when_Fp16Ops_l132_13_14;
  assign _zz__zz_when_Fp16Ops_l132_13_15 = when_Fp16Ops_l125_13;
  assign _zz__zz_when_Fp16Ops_l132_13_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_13_15};
  assign _zz__zz_mul_result_5 = _zz_when_Fp16Ops_l132_13[4 : 0];
  assign _zz__zz_when_Fp16Ops_l236_38 = {1'd0, _zz_when_Fp16Ops_l236_36};
  assign _zz__zz_when_Fp16Ops_l236_38_1 = {1'd0, _zz_when_Fp16Ops_l236_37};
  assign _zz__zz_when_Fp16Ops_l236_38_2 = {1'd0, _zz_when_Fp16Ops_l236_36};
  assign _zz__zz_when_Fp16Ops_l236_38_3 = {1'd0, _zz_when_Fp16Ops_l236_37};
  assign _zz__zz_when_Fp16Ops_l302_25_1 = _zz_when_Fp16Ops_l302_24[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_25 = {1'd0, _zz__zz_when_Fp16Ops_l302_25_1};
  assign _zz__zz_when_Fp16Ops_l302_25_3 = _zz_when_Fp16Ops_l302_24[1];
  assign _zz__zz_when_Fp16Ops_l302_25_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_25_3};
  assign _zz__zz_when_Fp16Ops_l308_12 = ($signed(_zz__zz_when_Fp16Ops_l308_12_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l308_12_1 = ($signed(_zz__zz_when_Fp16Ops_l308_12_2) + $signed(_zz__zz_when_Fp16Ops_l308_12_4));
  assign _zz__zz_when_Fp16Ops_l308_12_2 = _zz__zz_when_Fp16Ops_l308_12_3;
  assign _zz__zz_when_Fp16Ops_l308_12_3 = {3'd0, _zz_when_Fp16Ops_l217_50};
  assign _zz__zz_when_Fp16Ops_l308_12_4 = _zz__zz_when_Fp16Ops_l308_12_5;
  assign _zz__zz_when_Fp16Ops_l308_12_5 = {4'd0, switch_Fp16Ops_l276_12};
  assign _zz__zz_when_Fp16Ops_l308_12_6 = _zz__zz_when_Fp16Ops_l308_12_7;
  assign _zz__zz_when_Fp16Ops_l308_12_8 = when_Fp16Ops_l302_12;
  assign _zz__zz_when_Fp16Ops_l308_12_7 = {7'd0, _zz__zz_when_Fp16Ops_l308_12_8};
  assign _zz__zz_add_result_6 = _zz_when_Fp16Ops_l308_12[4 : 0];
  assign _zz__zz_when_Fp16Ops_l236_41 = {1'd0, _zz_when_Fp16Ops_l236_39};
  assign _zz__zz_when_Fp16Ops_l236_41_1 = {1'd0, _zz_when_Fp16Ops_l236_40};
  assign _zz__zz_when_Fp16Ops_l236_41_2 = {1'd0, _zz_when_Fp16Ops_l236_39};
  assign _zz__zz_when_Fp16Ops_l236_41_3 = {1'd0, _zz_when_Fp16Ops_l236_40};
  assign _zz__zz_when_Fp16Ops_l302_27_1 = _zz_when_Fp16Ops_l302_26[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_27 = {1'd0, _zz__zz_when_Fp16Ops_l302_27_1};
  assign _zz__zz_when_Fp16Ops_l302_27_3 = _zz_when_Fp16Ops_l302_26[1];
  assign _zz__zz_when_Fp16Ops_l302_27_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_27_3};
  assign _zz__zz_when_Fp16Ops_l308_13 = ($signed(_zz__zz_when_Fp16Ops_l308_13_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l308_13_1 = ($signed(_zz__zz_when_Fp16Ops_l308_13_2) + $signed(_zz__zz_when_Fp16Ops_l308_13_4));
  assign _zz__zz_when_Fp16Ops_l308_13_2 = _zz__zz_when_Fp16Ops_l308_13_3;
  assign _zz__zz_when_Fp16Ops_l308_13_3 = {3'd0, _zz_when_Fp16Ops_l217_54};
  assign _zz__zz_when_Fp16Ops_l308_13_4 = _zz__zz_when_Fp16Ops_l308_13_5;
  assign _zz__zz_when_Fp16Ops_l308_13_5 = {4'd0, switch_Fp16Ops_l276_13};
  assign _zz__zz_when_Fp16Ops_l308_13_6 = _zz__zz_when_Fp16Ops_l308_13_7;
  assign _zz__zz_when_Fp16Ops_l308_13_8 = when_Fp16Ops_l302_13;
  assign _zz__zz_when_Fp16Ops_l308_13_7 = {7'd0, _zz__zz_when_Fp16Ops_l308_13_8};
  assign _zz__zz_sub_result_6 = _zz_when_Fp16Ops_l308_13[4 : 0];
  assign _zz__zz_when_Fp16Ops_l125_44 = {1'd0, _zz_when_Fp16Ops_l125_42};
  assign _zz__zz_when_Fp16Ops_l125_44_2 = _zz_when_Fp16Ops_l125_43;
  assign _zz__zz_when_Fp16Ops_l125_44_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_44_2};
  assign _zz__zz_when_Fp16Ops_l132_14_1 = ($signed(_zz__zz_when_Fp16Ops_l132_14_2) + $signed(_zz__zz_when_Fp16Ops_l132_14_10));
  assign _zz__zz_when_Fp16Ops_l132_14_2 = ($signed(_zz__zz_when_Fp16Ops_l132_14_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_14_3 = ($signed(_zz__zz_when_Fp16Ops_l132_14_4) + $signed(_zz__zz_when_Fp16Ops_l132_14_7));
  assign _zz__zz_when_Fp16Ops_l132_14_4 = _zz__zz_when_Fp16Ops_l132_14_5;
  assign _zz__zz_when_Fp16Ops_l132_14_6 = _zz_when_Fp16Ops_l80_28[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_14_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_14_6};
  assign _zz__zz_when_Fp16Ops_l132_14_7 = _zz__zz_when_Fp16Ops_l132_14_8;
  assign _zz__zz_when_Fp16Ops_l132_14_9 = _zz_when_Fp16Ops_l80_29[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_14_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_14_9};
  assign _zz__zz_when_Fp16Ops_l132_14_10 = _zz__zz_when_Fp16Ops_l132_14_11;
  assign _zz__zz_when_Fp16Ops_l132_14_12 = when_Fp16Ops_l112_14;
  assign _zz__zz_when_Fp16Ops_l132_14_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_14_12};
  assign _zz__zz_when_Fp16Ops_l132_14_13 = _zz__zz_when_Fp16Ops_l132_14_14;
  assign _zz__zz_when_Fp16Ops_l132_14_15 = when_Fp16Ops_l125_14;
  assign _zz__zz_when_Fp16Ops_l132_14_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_14_15};
  assign _zz__zz_mul_result_6 = _zz_when_Fp16Ops_l132_14[4 : 0];
  assign _zz__zz_when_Fp16Ops_l236_44 = {1'd0, _zz_when_Fp16Ops_l236_42};
  assign _zz__zz_when_Fp16Ops_l236_44_1 = {1'd0, _zz_when_Fp16Ops_l236_43};
  assign _zz__zz_when_Fp16Ops_l236_44_2 = {1'd0, _zz_when_Fp16Ops_l236_42};
  assign _zz__zz_when_Fp16Ops_l236_44_3 = {1'd0, _zz_when_Fp16Ops_l236_43};
  assign _zz__zz_when_Fp16Ops_l302_29_1 = _zz_when_Fp16Ops_l302_28[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_29 = {1'd0, _zz__zz_when_Fp16Ops_l302_29_1};
  assign _zz__zz_when_Fp16Ops_l302_29_3 = _zz_when_Fp16Ops_l302_28[1];
  assign _zz__zz_when_Fp16Ops_l302_29_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_29_3};
  assign _zz__zz_when_Fp16Ops_l308_14 = ($signed(_zz__zz_when_Fp16Ops_l308_14_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l308_14_1 = ($signed(_zz__zz_when_Fp16Ops_l308_14_2) + $signed(_zz__zz_when_Fp16Ops_l308_14_4));
  assign _zz__zz_when_Fp16Ops_l308_14_2 = _zz__zz_when_Fp16Ops_l308_14_3;
  assign _zz__zz_when_Fp16Ops_l308_14_3 = {3'd0, _zz_when_Fp16Ops_l217_58};
  assign _zz__zz_when_Fp16Ops_l308_14_4 = _zz__zz_when_Fp16Ops_l308_14_5;
  assign _zz__zz_when_Fp16Ops_l308_14_5 = {4'd0, switch_Fp16Ops_l276_14};
  assign _zz__zz_when_Fp16Ops_l308_14_6 = _zz__zz_when_Fp16Ops_l308_14_7;
  assign _zz__zz_when_Fp16Ops_l308_14_8 = when_Fp16Ops_l302_14;
  assign _zz__zz_when_Fp16Ops_l308_14_7 = {7'd0, _zz__zz_when_Fp16Ops_l308_14_8};
  assign _zz__zz_add_result_7 = _zz_when_Fp16Ops_l308_14[4 : 0];
  assign _zz__zz_when_Fp16Ops_l236_47 = {1'd0, _zz_when_Fp16Ops_l236_45};
  assign _zz__zz_when_Fp16Ops_l236_47_1 = {1'd0, _zz_when_Fp16Ops_l236_46};
  assign _zz__zz_when_Fp16Ops_l236_47_2 = {1'd0, _zz_when_Fp16Ops_l236_45};
  assign _zz__zz_when_Fp16Ops_l236_47_3 = {1'd0, _zz_when_Fp16Ops_l236_46};
  assign _zz__zz_when_Fp16Ops_l302_31_1 = _zz_when_Fp16Ops_l302_30[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_31 = {1'd0, _zz__zz_when_Fp16Ops_l302_31_1};
  assign _zz__zz_when_Fp16Ops_l302_31_3 = _zz_when_Fp16Ops_l302_30[1];
  assign _zz__zz_when_Fp16Ops_l302_31_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_31_3};
  assign _zz__zz_when_Fp16Ops_l308_15 = ($signed(_zz__zz_when_Fp16Ops_l308_15_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l308_15_1 = ($signed(_zz__zz_when_Fp16Ops_l308_15_2) + $signed(_zz__zz_when_Fp16Ops_l308_15_4));
  assign _zz__zz_when_Fp16Ops_l308_15_2 = _zz__zz_when_Fp16Ops_l308_15_3;
  assign _zz__zz_when_Fp16Ops_l308_15_3 = {3'd0, _zz_when_Fp16Ops_l217_62};
  assign _zz__zz_when_Fp16Ops_l308_15_4 = _zz__zz_when_Fp16Ops_l308_15_5;
  assign _zz__zz_when_Fp16Ops_l308_15_5 = {4'd0, switch_Fp16Ops_l276_15};
  assign _zz__zz_when_Fp16Ops_l308_15_6 = _zz__zz_when_Fp16Ops_l308_15_7;
  assign _zz__zz_when_Fp16Ops_l308_15_8 = when_Fp16Ops_l302_15;
  assign _zz__zz_when_Fp16Ops_l308_15_7 = {7'd0, _zz__zz_when_Fp16Ops_l308_15_8};
  assign _zz__zz_sub_result_7 = _zz_when_Fp16Ops_l308_15[4 : 0];
  assign _zz__zz_when_Fp16Ops_l125_47 = {1'd0, _zz_when_Fp16Ops_l125_45};
  assign _zz__zz_when_Fp16Ops_l125_47_2 = _zz_when_Fp16Ops_l125_46;
  assign _zz__zz_when_Fp16Ops_l125_47_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_47_2};
  assign _zz__zz_when_Fp16Ops_l132_15 = ($signed(_zz__zz_when_Fp16Ops_l132_15_1) + $signed(_zz__zz_when_Fp16Ops_l132_15_9));
  assign _zz__zz_when_Fp16Ops_l132_15_1 = ($signed(_zz__zz_when_Fp16Ops_l132_15_2) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_15_2 = ($signed(_zz__zz_when_Fp16Ops_l132_15_3) + $signed(_zz__zz_when_Fp16Ops_l132_15_6));
  assign _zz__zz_when_Fp16Ops_l132_15_3 = _zz__zz_when_Fp16Ops_l132_15_4;
  assign _zz__zz_when_Fp16Ops_l132_15_5 = _zz_when_Fp16Ops_l80_30[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_15_4 = {3'd0, _zz__zz_when_Fp16Ops_l132_15_5};
  assign _zz__zz_when_Fp16Ops_l132_15_6 = _zz__zz_when_Fp16Ops_l132_15_7;
  assign _zz__zz_when_Fp16Ops_l132_15_8 = _zz_when_Fp16Ops_l80_31[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_15_7 = {3'd0, _zz__zz_when_Fp16Ops_l132_15_8};
  assign _zz__zz_when_Fp16Ops_l132_15_9 = _zz__zz_when_Fp16Ops_l132_15_10;
  assign _zz__zz_when_Fp16Ops_l132_15_11 = when_Fp16Ops_l112_15;
  assign _zz__zz_when_Fp16Ops_l132_15_10 = {7'd0, _zz__zz_when_Fp16Ops_l132_15_11};
  assign _zz__zz_when_Fp16Ops_l132_15_12 = _zz__zz_when_Fp16Ops_l132_15_13;
  assign _zz__zz_when_Fp16Ops_l132_15_14 = when_Fp16Ops_l125_15;
  assign _zz__zz_when_Fp16Ops_l132_15_13 = {7'd0, _zz__zz_when_Fp16Ops_l132_15_14};
  assign _zz__zz_mul_result_7 = _zz_when_Fp16Ops_l132_15[4 : 0];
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
  assign _zz__zz_fp32_add_r_0 = _zz_when_Fp16Ops_l632[7 : 0];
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
  assign _zz__zz_fp32_sub_r_0 = _zz_when_Fp16Ops_l632_1[7 : 0];
  assign _zz__zz_when_Fp16Ops_l776_2 = {1'd0, _zz_when_Fp16Ops_l776};
  assign _zz__zz_when_Fp16Ops_l776_2_2 = _zz_when_Fp16Ops_l776_1;
  assign _zz__zz_when_Fp16Ops_l776_2_1 = {23'd0, _zz__zz_when_Fp16Ops_l776_2_2};
  assign _zz__zz_when_Fp16Ops_l779 = ($signed(_zz__zz_when_Fp16Ops_l779_1) + $signed(_zz__zz_when_Fp16Ops_l779_9));
  assign _zz__zz_when_Fp16Ops_l779_1 = ($signed(_zz__zz_when_Fp16Ops_l779_2) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l779_2 = ($signed(_zz__zz_when_Fp16Ops_l779_3) + $signed(_zz__zz_when_Fp16Ops_l779_6));
  assign _zz__zz_when_Fp16Ops_l779_3 = _zz__zz_when_Fp16Ops_l779_4;
  assign _zz__zz_when_Fp16Ops_l779_5 = a_fp32_0[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_4 = {2'd0, _zz__zz_when_Fp16Ops_l779_5};
  assign _zz__zz_when_Fp16Ops_l779_6 = _zz__zz_when_Fp16Ops_l779_7;
  assign _zz__zz_when_Fp16Ops_l779_8 = b_fp32_0[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_7 = {2'd0, _zz__zz_when_Fp16Ops_l779_8};
  assign _zz__zz_when_Fp16Ops_l779_9 = _zz__zz_when_Fp16Ops_l779_10;
  assign _zz__zz_when_Fp16Ops_l779_11 = when_Fp16Ops_l763;
  assign _zz__zz_when_Fp16Ops_l779_10 = {9'd0, _zz__zz_when_Fp16Ops_l779_11};
  assign _zz__zz_when_Fp16Ops_l779_12 = _zz__zz_when_Fp16Ops_l779_13;
  assign _zz__zz_when_Fp16Ops_l779_14 = when_Fp16Ops_l776;
  assign _zz__zz_when_Fp16Ops_l779_13 = {9'd0, _zz__zz_when_Fp16Ops_l779_14};
  assign _zz__zz_fp32_mul_r_0 = _zz_when_Fp16Ops_l779[7 : 0];
  assign _zz__zz_when_Fp16Ops_l776_5 = {1'd0, _zz_when_Fp16Ops_l776_3};
  assign _zz__zz_when_Fp16Ops_l776_5_2 = _zz_when_Fp16Ops_l776_4;
  assign _zz__zz_when_Fp16Ops_l776_5_1 = {23'd0, _zz__zz_when_Fp16Ops_l776_5_2};
  assign _zz__zz_when_Fp16Ops_l779_1_1 = ($signed(_zz__zz_when_Fp16Ops_l779_1_2) + $signed(_zz__zz_when_Fp16Ops_l779_1_10));
  assign _zz__zz_when_Fp16Ops_l779_1_2 = ($signed(_zz__zz_when_Fp16Ops_l779_1_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l779_1_3 = ($signed(_zz__zz_when_Fp16Ops_l779_1_4) + $signed(_zz__zz_when_Fp16Ops_l779_1_7));
  assign _zz__zz_when_Fp16Ops_l779_1_4 = _zz__zz_when_Fp16Ops_l779_1_5;
  assign _zz__zz_when_Fp16Ops_l779_1_6 = a_fp32_0[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_1_5 = {2'd0, _zz__zz_when_Fp16Ops_l779_1_6};
  assign _zz__zz_when_Fp16Ops_l779_1_7 = _zz__zz_when_Fp16Ops_l779_1_8;
  assign _zz__zz_when_Fp16Ops_l779_1_9 = b_fp32_0[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_1_8 = {2'd0, _zz__zz_when_Fp16Ops_l779_1_9};
  assign _zz__zz_when_Fp16Ops_l779_1_10 = _zz__zz_when_Fp16Ops_l779_1_11;
  assign _zz__zz_when_Fp16Ops_l779_1_12 = when_Fp16Ops_l763_1;
  assign _zz__zz_when_Fp16Ops_l779_1_11 = {9'd0, _zz__zz_when_Fp16Ops_l779_1_12};
  assign _zz__zz_when_Fp16Ops_l779_1_13 = _zz__zz_when_Fp16Ops_l779_1_14;
  assign _zz__zz_when_Fp16Ops_l779_1_15 = when_Fp16Ops_l776_1;
  assign _zz__zz_when_Fp16Ops_l779_1_14 = {9'd0, _zz__zz_when_Fp16Ops_l779_1_15};
  assign _zz__zz_fp32_scale_r_0 = _zz_when_Fp16Ops_l779_1[7 : 0];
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
  assign _zz__zz_fp32_add_r_1 = _zz_when_Fp16Ops_l632_2[7 : 0];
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
  assign _zz__zz_fp32_sub_r_1 = _zz_when_Fp16Ops_l632_3[7 : 0];
  assign _zz__zz_when_Fp16Ops_l776_8 = {1'd0, _zz_when_Fp16Ops_l776_6};
  assign _zz__zz_when_Fp16Ops_l776_8_2 = _zz_when_Fp16Ops_l776_7;
  assign _zz__zz_when_Fp16Ops_l776_8_1 = {23'd0, _zz__zz_when_Fp16Ops_l776_8_2};
  assign _zz__zz_when_Fp16Ops_l779_2_1 = ($signed(_zz__zz_when_Fp16Ops_l779_2_2) + $signed(_zz__zz_when_Fp16Ops_l779_2_10));
  assign _zz__zz_when_Fp16Ops_l779_2_2 = ($signed(_zz__zz_when_Fp16Ops_l779_2_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l779_2_3 = ($signed(_zz__zz_when_Fp16Ops_l779_2_4) + $signed(_zz__zz_when_Fp16Ops_l779_2_7));
  assign _zz__zz_when_Fp16Ops_l779_2_4 = _zz__zz_when_Fp16Ops_l779_2_5;
  assign _zz__zz_when_Fp16Ops_l779_2_6 = a_fp32_1[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_2_5 = {2'd0, _zz__zz_when_Fp16Ops_l779_2_6};
  assign _zz__zz_when_Fp16Ops_l779_2_7 = _zz__zz_when_Fp16Ops_l779_2_8;
  assign _zz__zz_when_Fp16Ops_l779_2_9 = b_fp32_1[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_2_8 = {2'd0, _zz__zz_when_Fp16Ops_l779_2_9};
  assign _zz__zz_when_Fp16Ops_l779_2_10 = _zz__zz_when_Fp16Ops_l779_2_11;
  assign _zz__zz_when_Fp16Ops_l779_2_12 = when_Fp16Ops_l763_2;
  assign _zz__zz_when_Fp16Ops_l779_2_11 = {9'd0, _zz__zz_when_Fp16Ops_l779_2_12};
  assign _zz__zz_when_Fp16Ops_l779_2_13 = _zz__zz_when_Fp16Ops_l779_2_14;
  assign _zz__zz_when_Fp16Ops_l779_2_15 = when_Fp16Ops_l776_2;
  assign _zz__zz_when_Fp16Ops_l779_2_14 = {9'd0, _zz__zz_when_Fp16Ops_l779_2_15};
  assign _zz__zz_fp32_mul_r_1 = _zz_when_Fp16Ops_l779_2[7 : 0];
  assign _zz__zz_when_Fp16Ops_l776_11 = {1'd0, _zz_when_Fp16Ops_l776_9};
  assign _zz__zz_when_Fp16Ops_l776_11_2 = _zz_when_Fp16Ops_l776_10;
  assign _zz__zz_when_Fp16Ops_l776_11_1 = {23'd0, _zz__zz_when_Fp16Ops_l776_11_2};
  assign _zz__zz_when_Fp16Ops_l779_3_1 = ($signed(_zz__zz_when_Fp16Ops_l779_3_2) + $signed(_zz__zz_when_Fp16Ops_l779_3_10));
  assign _zz__zz_when_Fp16Ops_l779_3_2 = ($signed(_zz__zz_when_Fp16Ops_l779_3_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l779_3_3 = ($signed(_zz__zz_when_Fp16Ops_l779_3_4) + $signed(_zz__zz_when_Fp16Ops_l779_3_7));
  assign _zz__zz_when_Fp16Ops_l779_3_4 = _zz__zz_when_Fp16Ops_l779_3_5;
  assign _zz__zz_when_Fp16Ops_l779_3_6 = a_fp32_1[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_3_5 = {2'd0, _zz__zz_when_Fp16Ops_l779_3_6};
  assign _zz__zz_when_Fp16Ops_l779_3_7 = _zz__zz_when_Fp16Ops_l779_3_8;
  assign _zz__zz_when_Fp16Ops_l779_3_9 = b_fp32_0[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_3_8 = {2'd0, _zz__zz_when_Fp16Ops_l779_3_9};
  assign _zz__zz_when_Fp16Ops_l779_3_10 = _zz__zz_when_Fp16Ops_l779_3_11;
  assign _zz__zz_when_Fp16Ops_l779_3_12 = when_Fp16Ops_l763_3;
  assign _zz__zz_when_Fp16Ops_l779_3_11 = {9'd0, _zz__zz_when_Fp16Ops_l779_3_12};
  assign _zz__zz_when_Fp16Ops_l779_3_13 = _zz__zz_when_Fp16Ops_l779_3_14;
  assign _zz__zz_when_Fp16Ops_l779_3_15 = when_Fp16Ops_l776_3;
  assign _zz__zz_when_Fp16Ops_l779_3_14 = {9'd0, _zz__zz_when_Fp16Ops_l779_3_15};
  assign _zz__zz_fp32_scale_r_1 = _zz_when_Fp16Ops_l779_3[7 : 0];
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
  assign _zz__zz_fp32_add_r_2 = _zz_when_Fp16Ops_l632_4[7 : 0];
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
  assign _zz__zz_fp32_sub_r_2 = _zz_when_Fp16Ops_l632_5[7 : 0];
  assign _zz__zz_when_Fp16Ops_l776_14 = {1'd0, _zz_when_Fp16Ops_l776_12};
  assign _zz__zz_when_Fp16Ops_l776_14_2 = _zz_when_Fp16Ops_l776_13;
  assign _zz__zz_when_Fp16Ops_l776_14_1 = {23'd0, _zz__zz_when_Fp16Ops_l776_14_2};
  assign _zz__zz_when_Fp16Ops_l779_4_1 = ($signed(_zz__zz_when_Fp16Ops_l779_4_2) + $signed(_zz__zz_when_Fp16Ops_l779_4_10));
  assign _zz__zz_when_Fp16Ops_l779_4_2 = ($signed(_zz__zz_when_Fp16Ops_l779_4_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l779_4_3 = ($signed(_zz__zz_when_Fp16Ops_l779_4_4) + $signed(_zz__zz_when_Fp16Ops_l779_4_7));
  assign _zz__zz_when_Fp16Ops_l779_4_4 = _zz__zz_when_Fp16Ops_l779_4_5;
  assign _zz__zz_when_Fp16Ops_l779_4_6 = a_fp32_2[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_4_5 = {2'd0, _zz__zz_when_Fp16Ops_l779_4_6};
  assign _zz__zz_when_Fp16Ops_l779_4_7 = _zz__zz_when_Fp16Ops_l779_4_8;
  assign _zz__zz_when_Fp16Ops_l779_4_9 = b_fp32_2[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_4_8 = {2'd0, _zz__zz_when_Fp16Ops_l779_4_9};
  assign _zz__zz_when_Fp16Ops_l779_4_10 = _zz__zz_when_Fp16Ops_l779_4_11;
  assign _zz__zz_when_Fp16Ops_l779_4_12 = when_Fp16Ops_l763_4;
  assign _zz__zz_when_Fp16Ops_l779_4_11 = {9'd0, _zz__zz_when_Fp16Ops_l779_4_12};
  assign _zz__zz_when_Fp16Ops_l779_4_13 = _zz__zz_when_Fp16Ops_l779_4_14;
  assign _zz__zz_when_Fp16Ops_l779_4_15 = when_Fp16Ops_l776_4;
  assign _zz__zz_when_Fp16Ops_l779_4_14 = {9'd0, _zz__zz_when_Fp16Ops_l779_4_15};
  assign _zz__zz_fp32_mul_r_2 = _zz_when_Fp16Ops_l779_4[7 : 0];
  assign _zz__zz_when_Fp16Ops_l776_17 = {1'd0, _zz_when_Fp16Ops_l776_15};
  assign _zz__zz_when_Fp16Ops_l776_17_2 = _zz_when_Fp16Ops_l776_16;
  assign _zz__zz_when_Fp16Ops_l776_17_1 = {23'd0, _zz__zz_when_Fp16Ops_l776_17_2};
  assign _zz__zz_when_Fp16Ops_l779_5_1 = ($signed(_zz__zz_when_Fp16Ops_l779_5_2) + $signed(_zz__zz_when_Fp16Ops_l779_5_10));
  assign _zz__zz_when_Fp16Ops_l779_5_2 = ($signed(_zz__zz_when_Fp16Ops_l779_5_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l779_5_3 = ($signed(_zz__zz_when_Fp16Ops_l779_5_4) + $signed(_zz__zz_when_Fp16Ops_l779_5_7));
  assign _zz__zz_when_Fp16Ops_l779_5_4 = _zz__zz_when_Fp16Ops_l779_5_5;
  assign _zz__zz_when_Fp16Ops_l779_5_6 = a_fp32_2[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_5_5 = {2'd0, _zz__zz_when_Fp16Ops_l779_5_6};
  assign _zz__zz_when_Fp16Ops_l779_5_7 = _zz__zz_when_Fp16Ops_l779_5_8;
  assign _zz__zz_when_Fp16Ops_l779_5_9 = b_fp32_0[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_5_8 = {2'd0, _zz__zz_when_Fp16Ops_l779_5_9};
  assign _zz__zz_when_Fp16Ops_l779_5_10 = _zz__zz_when_Fp16Ops_l779_5_11;
  assign _zz__zz_when_Fp16Ops_l779_5_12 = when_Fp16Ops_l763_5;
  assign _zz__zz_when_Fp16Ops_l779_5_11 = {9'd0, _zz__zz_when_Fp16Ops_l779_5_12};
  assign _zz__zz_when_Fp16Ops_l779_5_13 = _zz__zz_when_Fp16Ops_l779_5_14;
  assign _zz__zz_when_Fp16Ops_l779_5_15 = when_Fp16Ops_l776_5;
  assign _zz__zz_when_Fp16Ops_l779_5_14 = {9'd0, _zz__zz_when_Fp16Ops_l779_5_15};
  assign _zz__zz_fp32_scale_r_2 = _zz_when_Fp16Ops_l779_5[7 : 0];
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
  assign _zz__zz_fp32_add_r_3 = _zz_when_Fp16Ops_l632_6[7 : 0];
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
  assign _zz__zz_fp32_sub_r_3 = _zz_when_Fp16Ops_l632_7[7 : 0];
  assign _zz__zz_when_Fp16Ops_l776_20 = {1'd0, _zz_when_Fp16Ops_l776_18};
  assign _zz__zz_when_Fp16Ops_l776_20_2 = _zz_when_Fp16Ops_l776_19;
  assign _zz__zz_when_Fp16Ops_l776_20_1 = {23'd0, _zz__zz_when_Fp16Ops_l776_20_2};
  assign _zz__zz_when_Fp16Ops_l779_6_1 = ($signed(_zz__zz_when_Fp16Ops_l779_6_2) + $signed(_zz__zz_when_Fp16Ops_l779_6_10));
  assign _zz__zz_when_Fp16Ops_l779_6_2 = ($signed(_zz__zz_when_Fp16Ops_l779_6_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l779_6_3 = ($signed(_zz__zz_when_Fp16Ops_l779_6_4) + $signed(_zz__zz_when_Fp16Ops_l779_6_7));
  assign _zz__zz_when_Fp16Ops_l779_6_4 = _zz__zz_when_Fp16Ops_l779_6_5;
  assign _zz__zz_when_Fp16Ops_l779_6_6 = a_fp32_3[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_6_5 = {2'd0, _zz__zz_when_Fp16Ops_l779_6_6};
  assign _zz__zz_when_Fp16Ops_l779_6_7 = _zz__zz_when_Fp16Ops_l779_6_8;
  assign _zz__zz_when_Fp16Ops_l779_6_9 = b_fp32_3[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_6_8 = {2'd0, _zz__zz_when_Fp16Ops_l779_6_9};
  assign _zz__zz_when_Fp16Ops_l779_6_10 = _zz__zz_when_Fp16Ops_l779_6_11;
  assign _zz__zz_when_Fp16Ops_l779_6_12 = when_Fp16Ops_l763_6;
  assign _zz__zz_when_Fp16Ops_l779_6_11 = {9'd0, _zz__zz_when_Fp16Ops_l779_6_12};
  assign _zz__zz_when_Fp16Ops_l779_6_13 = _zz__zz_when_Fp16Ops_l779_6_14;
  assign _zz__zz_when_Fp16Ops_l779_6_15 = when_Fp16Ops_l776_6;
  assign _zz__zz_when_Fp16Ops_l779_6_14 = {9'd0, _zz__zz_when_Fp16Ops_l779_6_15};
  assign _zz__zz_fp32_mul_r_3 = _zz_when_Fp16Ops_l779_6[7 : 0];
  assign _zz__zz_when_Fp16Ops_l776_23 = {1'd0, _zz_when_Fp16Ops_l776_21};
  assign _zz__zz_when_Fp16Ops_l776_23_2 = _zz_when_Fp16Ops_l776_22;
  assign _zz__zz_when_Fp16Ops_l776_23_1 = {23'd0, _zz__zz_when_Fp16Ops_l776_23_2};
  assign _zz__zz_when_Fp16Ops_l779_7_1 = ($signed(_zz__zz_when_Fp16Ops_l779_7_2) + $signed(_zz__zz_when_Fp16Ops_l779_7_10));
  assign _zz__zz_when_Fp16Ops_l779_7_2 = ($signed(_zz__zz_when_Fp16Ops_l779_7_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l779_7_3 = ($signed(_zz__zz_when_Fp16Ops_l779_7_4) + $signed(_zz__zz_when_Fp16Ops_l779_7_7));
  assign _zz__zz_when_Fp16Ops_l779_7_4 = _zz__zz_when_Fp16Ops_l779_7_5;
  assign _zz__zz_when_Fp16Ops_l779_7_6 = a_fp32_3[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_7_5 = {2'd0, _zz__zz_when_Fp16Ops_l779_7_6};
  assign _zz__zz_when_Fp16Ops_l779_7_7 = _zz__zz_when_Fp16Ops_l779_7_8;
  assign _zz__zz_when_Fp16Ops_l779_7_9 = b_fp32_0[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_7_8 = {2'd0, _zz__zz_when_Fp16Ops_l779_7_9};
  assign _zz__zz_when_Fp16Ops_l779_7_10 = _zz__zz_when_Fp16Ops_l779_7_11;
  assign _zz__zz_when_Fp16Ops_l779_7_12 = when_Fp16Ops_l763_7;
  assign _zz__zz_when_Fp16Ops_l779_7_11 = {9'd0, _zz__zz_when_Fp16Ops_l779_7_12};
  assign _zz__zz_when_Fp16Ops_l779_7_13 = _zz__zz_when_Fp16Ops_l779_7_14;
  assign _zz__zz_when_Fp16Ops_l779_7_15 = when_Fp16Ops_l776_7;
  assign _zz__zz_when_Fp16Ops_l779_7_14 = {9'd0, _zz__zz_when_Fp16Ops_l779_7_15};
  assign _zz__zz_fp32_scale_r_3 = _zz_when_Fp16Ops_l779_7[7 : 0];
  assign _zz__zz_when_Fp16Ops_l579_26 = {1'd0, _zz_when_Fp16Ops_l579_24};
  assign _zz__zz_when_Fp16Ops_l579_26_1 = {1'd0, _zz_when_Fp16Ops_l579_25};
  assign _zz__zz_when_Fp16Ops_l579_26_2 = {1'd0, _zz_when_Fp16Ops_l579_24};
  assign _zz__zz_when_Fp16Ops_l579_26_3 = {1'd0, _zz_when_Fp16Ops_l579_25};
  assign _zz__zz_when_Fp16Ops_l609_93 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_93_1);
  assign _zz__zz_when_Fp16Ops_l609_93_1 = {1'd0, _zz_when_Fp16Ops_l609_92};
  assign _zz__zz_when_Fp16Ops_l609_93_2 = {1'd0, _zz_when_Fp16Ops_l609_92};
  assign _zz__zz_when_Fp16Ops_l609_94 = (5'h08 + _zz__zz_when_Fp16Ops_l609_94_1);
  assign _zz__zz_when_Fp16Ops_l609_94_1 = {1'd0, _zz_when_Fp16Ops_l609_93};
  assign _zz__zz_when_Fp16Ops_l609_94_2 = {1'd0, _zz_when_Fp16Ops_l609_93};
  assign _zz__zz_when_Fp16Ops_l609_97 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_97_1);
  assign _zz__zz_when_Fp16Ops_l609_97_1 = {1'd0, _zz_when_Fp16Ops_l609_96};
  assign _zz__zz_when_Fp16Ops_l609_97_2 = {1'd0, _zz_when_Fp16Ops_l609_96};
  assign _zz__zz_when_Fp16Ops_l609_98 = (6'h20 + _zz__zz_when_Fp16Ops_l609_98_1);
  assign _zz__zz_when_Fp16Ops_l609_98_2 = (_zz_when_Fp16Ops_l609_95 ? _zz__zz_when_Fp16Ops_l609_98_3 : _zz__zz_when_Fp16Ops_l609_98_5);
  assign _zz__zz_when_Fp16Ops_l609_98_1 = {1'd0, _zz__zz_when_Fp16Ops_l609_98_2};
  assign _zz__zz_when_Fp16Ops_l609_98_3 = (5'h08 + _zz__zz_when_Fp16Ops_l609_98_4);
  assign _zz__zz_when_Fp16Ops_l609_98_4 = {1'd0, _zz_when_Fp16Ops_l609_97};
  assign _zz__zz_when_Fp16Ops_l609_98_5 = {1'd0, _zz_when_Fp16Ops_l609_97};
  assign _zz__zz_when_Fp16Ops_l609_98_6 = (6'h10 + _zz__zz_when_Fp16Ops_l609_98_7);
  assign _zz__zz_when_Fp16Ops_l609_98_7 = {1'd0, _zz_when_Fp16Ops_l609_94};
  assign _zz__zz_when_Fp16Ops_l609_98_8 = {1'd0, _zz_when_Fp16Ops_l609_94};
  assign _zz__zz_when_Fp16Ops_l626_16_1 = (_zz_when_Fp16Ops_l609_98 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l626_16 = _zz__zz_when_Fp16Ops_l626_16_1[4:0];
  assign _zz__zz_when_Fp16Ops_l626_16_3 = (6'h19 - _zz_when_Fp16Ops_l609_98);
  assign _zz__zz_when_Fp16Ops_l626_16_2 = _zz__zz_when_Fp16Ops_l626_16_3[4:0];
  assign _zz__zz_when_Fp16Ops_l626_17_1 = _zz_when_Fp16Ops_l626_16[24 : 2];
  assign _zz__zz_when_Fp16Ops_l626_17 = {1'd0, _zz__zz_when_Fp16Ops_l626_17_1};
  assign _zz__zz_when_Fp16Ops_l626_17_3 = _zz_when_Fp16Ops_l626_16[1];
  assign _zz__zz_when_Fp16Ops_l626_17_2 = {23'd0, _zz__zz_when_Fp16Ops_l626_17_3};
  assign _zz__zz_when_Fp16Ops_l632_8_1 = ($signed(_zz__zz_when_Fp16Ops_l632_8_2) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l632_8_2 = ($signed(_zz__zz_when_Fp16Ops_l632_8_3) + $signed(_zz__zz_when_Fp16Ops_l632_8_5));
  assign _zz__zz_when_Fp16Ops_l632_8_3 = _zz__zz_when_Fp16Ops_l632_8_4;
  assign _zz__zz_when_Fp16Ops_l632_8_4 = {2'd0, _zz_when_Fp16Ops_l560_34};
  assign _zz__zz_when_Fp16Ops_l632_8_5 = _zz__zz_when_Fp16Ops_l632_8_6;
  assign _zz__zz_when_Fp16Ops_l632_8_6 = {4'd0, _zz_when_Fp16Ops_l609_98};
  assign _zz__zz_when_Fp16Ops_l632_8_7 = _zz__zz_when_Fp16Ops_l632_8_8;
  assign _zz__zz_when_Fp16Ops_l632_8_9 = when_Fp16Ops_l626_8;
  assign _zz__zz_when_Fp16Ops_l632_8_8 = {9'd0, _zz__zz_when_Fp16Ops_l632_8_9};
  assign _zz__zz_fp32_add_r_4 = _zz_when_Fp16Ops_l632_8[7 : 0];
  assign _zz__zz_when_Fp16Ops_l579_29 = {1'd0, _zz_when_Fp16Ops_l579_27};
  assign _zz__zz_when_Fp16Ops_l579_29_1 = {1'd0, _zz_when_Fp16Ops_l579_28};
  assign _zz__zz_when_Fp16Ops_l579_29_2 = {1'd0, _zz_when_Fp16Ops_l579_27};
  assign _zz__zz_when_Fp16Ops_l579_29_3 = {1'd0, _zz_when_Fp16Ops_l579_28};
  assign _zz__zz_when_Fp16Ops_l609_104 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_104_1);
  assign _zz__zz_when_Fp16Ops_l609_104_1 = {1'd0, _zz_when_Fp16Ops_l609_103};
  assign _zz__zz_when_Fp16Ops_l609_104_2 = {1'd0, _zz_when_Fp16Ops_l609_103};
  assign _zz__zz_when_Fp16Ops_l609_105 = (5'h08 + _zz__zz_when_Fp16Ops_l609_105_1);
  assign _zz__zz_when_Fp16Ops_l609_105_1 = {1'd0, _zz_when_Fp16Ops_l609_104};
  assign _zz__zz_when_Fp16Ops_l609_105_2 = {1'd0, _zz_when_Fp16Ops_l609_104};
  assign _zz__zz_when_Fp16Ops_l609_108 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_108_1);
  assign _zz__zz_when_Fp16Ops_l609_108_1 = {1'd0, _zz_when_Fp16Ops_l609_107};
  assign _zz__zz_when_Fp16Ops_l609_108_2 = {1'd0, _zz_when_Fp16Ops_l609_107};
  assign _zz__zz_when_Fp16Ops_l609_109 = (6'h20 + _zz__zz_when_Fp16Ops_l609_109_1);
  assign _zz__zz_when_Fp16Ops_l609_109_2 = (_zz_when_Fp16Ops_l609_106 ? _zz__zz_when_Fp16Ops_l609_109_3 : _zz__zz_when_Fp16Ops_l609_109_5);
  assign _zz__zz_when_Fp16Ops_l609_109_1 = {1'd0, _zz__zz_when_Fp16Ops_l609_109_2};
  assign _zz__zz_when_Fp16Ops_l609_109_3 = (5'h08 + _zz__zz_when_Fp16Ops_l609_109_4);
  assign _zz__zz_when_Fp16Ops_l609_109_4 = {1'd0, _zz_when_Fp16Ops_l609_108};
  assign _zz__zz_when_Fp16Ops_l609_109_5 = {1'd0, _zz_when_Fp16Ops_l609_108};
  assign _zz__zz_when_Fp16Ops_l609_109_6 = (6'h10 + _zz__zz_when_Fp16Ops_l609_109_7);
  assign _zz__zz_when_Fp16Ops_l609_109_7 = {1'd0, _zz_when_Fp16Ops_l609_105};
  assign _zz__zz_when_Fp16Ops_l609_109_8 = {1'd0, _zz_when_Fp16Ops_l609_105};
  assign _zz__zz_when_Fp16Ops_l626_18_1 = (_zz_when_Fp16Ops_l609_109 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l626_18 = _zz__zz_when_Fp16Ops_l626_18_1[4:0];
  assign _zz__zz_when_Fp16Ops_l626_18_3 = (6'h19 - _zz_when_Fp16Ops_l609_109);
  assign _zz__zz_when_Fp16Ops_l626_18_2 = _zz__zz_when_Fp16Ops_l626_18_3[4:0];
  assign _zz__zz_when_Fp16Ops_l626_19_1 = _zz_when_Fp16Ops_l626_18[24 : 2];
  assign _zz__zz_when_Fp16Ops_l626_19 = {1'd0, _zz__zz_when_Fp16Ops_l626_19_1};
  assign _zz__zz_when_Fp16Ops_l626_19_3 = _zz_when_Fp16Ops_l626_18[1];
  assign _zz__zz_when_Fp16Ops_l626_19_2 = {23'd0, _zz__zz_when_Fp16Ops_l626_19_3};
  assign _zz__zz_when_Fp16Ops_l632_9 = ($signed(_zz__zz_when_Fp16Ops_l632_9_1) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l632_9_1 = ($signed(_zz__zz_when_Fp16Ops_l632_9_2) + $signed(_zz__zz_when_Fp16Ops_l632_9_4));
  assign _zz__zz_when_Fp16Ops_l632_9_2 = _zz__zz_when_Fp16Ops_l632_9_3;
  assign _zz__zz_when_Fp16Ops_l632_9_3 = {2'd0, _zz_when_Fp16Ops_l560_38};
  assign _zz__zz_when_Fp16Ops_l632_9_4 = _zz__zz_when_Fp16Ops_l632_9_5;
  assign _zz__zz_when_Fp16Ops_l632_9_5 = {4'd0, _zz_when_Fp16Ops_l609_109};
  assign _zz__zz_when_Fp16Ops_l632_9_6 = _zz__zz_when_Fp16Ops_l632_9_7;
  assign _zz__zz_when_Fp16Ops_l632_9_8 = when_Fp16Ops_l626_9;
  assign _zz__zz_when_Fp16Ops_l632_9_7 = {9'd0, _zz__zz_when_Fp16Ops_l632_9_8};
  assign _zz__zz_fp32_sub_r_4 = _zz_when_Fp16Ops_l632_9[7 : 0];
  assign _zz__zz_when_Fp16Ops_l776_26 = {1'd0, _zz_when_Fp16Ops_l776_24};
  assign _zz__zz_when_Fp16Ops_l776_26_2 = _zz_when_Fp16Ops_l776_25;
  assign _zz__zz_when_Fp16Ops_l776_26_1 = {23'd0, _zz__zz_when_Fp16Ops_l776_26_2};
  assign _zz__zz_when_Fp16Ops_l779_8_1 = ($signed(_zz__zz_when_Fp16Ops_l779_8_2) + $signed(_zz__zz_when_Fp16Ops_l779_8_10));
  assign _zz__zz_when_Fp16Ops_l779_8_2 = ($signed(_zz__zz_when_Fp16Ops_l779_8_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l779_8_3 = ($signed(_zz__zz_when_Fp16Ops_l779_8_4) + $signed(_zz__zz_when_Fp16Ops_l779_8_7));
  assign _zz__zz_when_Fp16Ops_l779_8_4 = _zz__zz_when_Fp16Ops_l779_8_5;
  assign _zz__zz_when_Fp16Ops_l779_8_6 = a_fp32_4[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_8_5 = {2'd0, _zz__zz_when_Fp16Ops_l779_8_6};
  assign _zz__zz_when_Fp16Ops_l779_8_7 = _zz__zz_when_Fp16Ops_l779_8_8;
  assign _zz__zz_when_Fp16Ops_l779_8_9 = b_fp32_4[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_8_8 = {2'd0, _zz__zz_when_Fp16Ops_l779_8_9};
  assign _zz__zz_when_Fp16Ops_l779_8_10 = _zz__zz_when_Fp16Ops_l779_8_11;
  assign _zz__zz_when_Fp16Ops_l779_8_12 = when_Fp16Ops_l763_8;
  assign _zz__zz_when_Fp16Ops_l779_8_11 = {9'd0, _zz__zz_when_Fp16Ops_l779_8_12};
  assign _zz__zz_when_Fp16Ops_l779_8_13 = _zz__zz_when_Fp16Ops_l779_8_14;
  assign _zz__zz_when_Fp16Ops_l779_8_15 = when_Fp16Ops_l776_8;
  assign _zz__zz_when_Fp16Ops_l779_8_14 = {9'd0, _zz__zz_when_Fp16Ops_l779_8_15};
  assign _zz__zz_fp32_mul_r_4 = _zz_when_Fp16Ops_l779_8[7 : 0];
  assign _zz__zz_when_Fp16Ops_l776_29 = {1'd0, _zz_when_Fp16Ops_l776_27};
  assign _zz__zz_when_Fp16Ops_l776_29_2 = _zz_when_Fp16Ops_l776_28;
  assign _zz__zz_when_Fp16Ops_l776_29_1 = {23'd0, _zz__zz_when_Fp16Ops_l776_29_2};
  assign _zz__zz_when_Fp16Ops_l779_9_1 = ($signed(_zz__zz_when_Fp16Ops_l779_9_2) + $signed(_zz__zz_when_Fp16Ops_l779_9_10));
  assign _zz__zz_when_Fp16Ops_l779_9_2 = ($signed(_zz__zz_when_Fp16Ops_l779_9_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l779_9_3 = ($signed(_zz__zz_when_Fp16Ops_l779_9_4) + $signed(_zz__zz_when_Fp16Ops_l779_9_7));
  assign _zz__zz_when_Fp16Ops_l779_9_4 = _zz__zz_when_Fp16Ops_l779_9_5;
  assign _zz__zz_when_Fp16Ops_l779_9_6 = a_fp32_4[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_9_5 = {2'd0, _zz__zz_when_Fp16Ops_l779_9_6};
  assign _zz__zz_when_Fp16Ops_l779_9_7 = _zz__zz_when_Fp16Ops_l779_9_8;
  assign _zz__zz_when_Fp16Ops_l779_9_9 = b_fp32_0[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_9_8 = {2'd0, _zz__zz_when_Fp16Ops_l779_9_9};
  assign _zz__zz_when_Fp16Ops_l779_9_10 = _zz__zz_when_Fp16Ops_l779_9_11;
  assign _zz__zz_when_Fp16Ops_l779_9_12 = when_Fp16Ops_l763_9;
  assign _zz__zz_when_Fp16Ops_l779_9_11 = {9'd0, _zz__zz_when_Fp16Ops_l779_9_12};
  assign _zz__zz_when_Fp16Ops_l779_9_13 = _zz__zz_when_Fp16Ops_l779_9_14;
  assign _zz__zz_when_Fp16Ops_l779_9_15 = when_Fp16Ops_l776_9;
  assign _zz__zz_when_Fp16Ops_l779_9_14 = {9'd0, _zz__zz_when_Fp16Ops_l779_9_15};
  assign _zz__zz_fp32_scale_r_4 = _zz_when_Fp16Ops_l779_9[7 : 0];
  assign _zz__zz_when_Fp16Ops_l579_32 = {1'd0, _zz_when_Fp16Ops_l579_30};
  assign _zz__zz_when_Fp16Ops_l579_32_1 = {1'd0, _zz_when_Fp16Ops_l579_31};
  assign _zz__zz_when_Fp16Ops_l579_32_2 = {1'd0, _zz_when_Fp16Ops_l579_30};
  assign _zz__zz_when_Fp16Ops_l579_32_3 = {1'd0, _zz_when_Fp16Ops_l579_31};
  assign _zz__zz_when_Fp16Ops_l609_115 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_115_1);
  assign _zz__zz_when_Fp16Ops_l609_115_1 = {1'd0, _zz_when_Fp16Ops_l609_114};
  assign _zz__zz_when_Fp16Ops_l609_115_2 = {1'd0, _zz_when_Fp16Ops_l609_114};
  assign _zz__zz_when_Fp16Ops_l609_116 = (5'h08 + _zz__zz_when_Fp16Ops_l609_116_1);
  assign _zz__zz_when_Fp16Ops_l609_116_1 = {1'd0, _zz_when_Fp16Ops_l609_115};
  assign _zz__zz_when_Fp16Ops_l609_116_2 = {1'd0, _zz_when_Fp16Ops_l609_115};
  assign _zz__zz_when_Fp16Ops_l609_119 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_119_1);
  assign _zz__zz_when_Fp16Ops_l609_119_1 = {1'd0, _zz_when_Fp16Ops_l609_118};
  assign _zz__zz_when_Fp16Ops_l609_119_2 = {1'd0, _zz_when_Fp16Ops_l609_118};
  assign _zz__zz_when_Fp16Ops_l609_120 = (6'h20 + _zz__zz_when_Fp16Ops_l609_120_1);
  assign _zz__zz_when_Fp16Ops_l609_120_2 = (_zz_when_Fp16Ops_l609_117 ? _zz__zz_when_Fp16Ops_l609_120_3 : _zz__zz_when_Fp16Ops_l609_120_5);
  assign _zz__zz_when_Fp16Ops_l609_120_1 = {1'd0, _zz__zz_when_Fp16Ops_l609_120_2};
  assign _zz__zz_when_Fp16Ops_l609_120_3 = (5'h08 + _zz__zz_when_Fp16Ops_l609_120_4);
  assign _zz__zz_when_Fp16Ops_l609_120_4 = {1'd0, _zz_when_Fp16Ops_l609_119};
  assign _zz__zz_when_Fp16Ops_l609_120_5 = {1'd0, _zz_when_Fp16Ops_l609_119};
  assign _zz__zz_when_Fp16Ops_l609_120_6 = (6'h10 + _zz__zz_when_Fp16Ops_l609_120_7);
  assign _zz__zz_when_Fp16Ops_l609_120_7 = {1'd0, _zz_when_Fp16Ops_l609_116};
  assign _zz__zz_when_Fp16Ops_l609_120_8 = {1'd0, _zz_when_Fp16Ops_l609_116};
  assign _zz__zz_when_Fp16Ops_l626_20_1 = (_zz_when_Fp16Ops_l609_120 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l626_20 = _zz__zz_when_Fp16Ops_l626_20_1[4:0];
  assign _zz__zz_when_Fp16Ops_l626_20_3 = (6'h19 - _zz_when_Fp16Ops_l609_120);
  assign _zz__zz_when_Fp16Ops_l626_20_2 = _zz__zz_when_Fp16Ops_l626_20_3[4:0];
  assign _zz__zz_when_Fp16Ops_l626_21_1 = _zz_when_Fp16Ops_l626_20[24 : 2];
  assign _zz__zz_when_Fp16Ops_l626_21 = {1'd0, _zz__zz_when_Fp16Ops_l626_21_1};
  assign _zz__zz_when_Fp16Ops_l626_21_3 = _zz_when_Fp16Ops_l626_20[1];
  assign _zz__zz_when_Fp16Ops_l626_21_2 = {23'd0, _zz__zz_when_Fp16Ops_l626_21_3};
  assign _zz__zz_when_Fp16Ops_l632_10 = ($signed(_zz__zz_when_Fp16Ops_l632_10_1) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l632_10_1 = ($signed(_zz__zz_when_Fp16Ops_l632_10_2) + $signed(_zz__zz_when_Fp16Ops_l632_10_4));
  assign _zz__zz_when_Fp16Ops_l632_10_2 = _zz__zz_when_Fp16Ops_l632_10_3;
  assign _zz__zz_when_Fp16Ops_l632_10_3 = {2'd0, _zz_when_Fp16Ops_l560_42};
  assign _zz__zz_when_Fp16Ops_l632_10_4 = _zz__zz_when_Fp16Ops_l632_10_5;
  assign _zz__zz_when_Fp16Ops_l632_10_5 = {4'd0, _zz_when_Fp16Ops_l609_120};
  assign _zz__zz_when_Fp16Ops_l632_10_6 = _zz__zz_when_Fp16Ops_l632_10_7;
  assign _zz__zz_when_Fp16Ops_l632_10_8 = when_Fp16Ops_l626_10;
  assign _zz__zz_when_Fp16Ops_l632_10_7 = {9'd0, _zz__zz_when_Fp16Ops_l632_10_8};
  assign _zz__zz_fp32_add_r_5 = _zz_when_Fp16Ops_l632_10[7 : 0];
  assign _zz__zz_when_Fp16Ops_l579_35 = {1'd0, _zz_when_Fp16Ops_l579_33};
  assign _zz__zz_when_Fp16Ops_l579_35_1 = {1'd0, _zz_when_Fp16Ops_l579_34};
  assign _zz__zz_when_Fp16Ops_l579_35_2 = {1'd0, _zz_when_Fp16Ops_l579_33};
  assign _zz__zz_when_Fp16Ops_l579_35_3 = {1'd0, _zz_when_Fp16Ops_l579_34};
  assign _zz__zz_when_Fp16Ops_l609_126 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_126_1);
  assign _zz__zz_when_Fp16Ops_l609_126_1 = {1'd0, _zz_when_Fp16Ops_l609_125};
  assign _zz__zz_when_Fp16Ops_l609_126_2 = {1'd0, _zz_when_Fp16Ops_l609_125};
  assign _zz__zz_when_Fp16Ops_l609_127 = (5'h08 + _zz__zz_when_Fp16Ops_l609_127_1);
  assign _zz__zz_when_Fp16Ops_l609_127_1 = {1'd0, _zz_when_Fp16Ops_l609_126};
  assign _zz__zz_when_Fp16Ops_l609_127_2 = {1'd0, _zz_when_Fp16Ops_l609_126};
  assign _zz__zz_when_Fp16Ops_l609_130 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_130_1);
  assign _zz__zz_when_Fp16Ops_l609_130_1 = {1'd0, _zz_when_Fp16Ops_l609_129};
  assign _zz__zz_when_Fp16Ops_l609_130_2 = {1'd0, _zz_when_Fp16Ops_l609_129};
  assign _zz__zz_when_Fp16Ops_l609_131 = (6'h20 + _zz__zz_when_Fp16Ops_l609_131_1);
  assign _zz__zz_when_Fp16Ops_l609_131_2 = (_zz_when_Fp16Ops_l609_128 ? _zz__zz_when_Fp16Ops_l609_131_3 : _zz__zz_when_Fp16Ops_l609_131_5);
  assign _zz__zz_when_Fp16Ops_l609_131_1 = {1'd0, _zz__zz_when_Fp16Ops_l609_131_2};
  assign _zz__zz_when_Fp16Ops_l609_131_3 = (5'h08 + _zz__zz_when_Fp16Ops_l609_131_4);
  assign _zz__zz_when_Fp16Ops_l609_131_4 = {1'd0, _zz_when_Fp16Ops_l609_130};
  assign _zz__zz_when_Fp16Ops_l609_131_5 = {1'd0, _zz_when_Fp16Ops_l609_130};
  assign _zz__zz_when_Fp16Ops_l609_131_6 = (6'h10 + _zz__zz_when_Fp16Ops_l609_131_7);
  assign _zz__zz_when_Fp16Ops_l609_131_7 = {1'd0, _zz_when_Fp16Ops_l609_127};
  assign _zz__zz_when_Fp16Ops_l609_131_8 = {1'd0, _zz_when_Fp16Ops_l609_127};
  assign _zz__zz_when_Fp16Ops_l626_22_1 = (_zz_when_Fp16Ops_l609_131 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l626_22 = _zz__zz_when_Fp16Ops_l626_22_1[4:0];
  assign _zz__zz_when_Fp16Ops_l626_22_3 = (6'h19 - _zz_when_Fp16Ops_l609_131);
  assign _zz__zz_when_Fp16Ops_l626_22_2 = _zz__zz_when_Fp16Ops_l626_22_3[4:0];
  assign _zz__zz_when_Fp16Ops_l626_23_1 = _zz_when_Fp16Ops_l626_22[24 : 2];
  assign _zz__zz_when_Fp16Ops_l626_23 = {1'd0, _zz__zz_when_Fp16Ops_l626_23_1};
  assign _zz__zz_when_Fp16Ops_l626_23_3 = _zz_when_Fp16Ops_l626_22[1];
  assign _zz__zz_when_Fp16Ops_l626_23_2 = {23'd0, _zz__zz_when_Fp16Ops_l626_23_3};
  assign _zz__zz_when_Fp16Ops_l632_11 = ($signed(_zz__zz_when_Fp16Ops_l632_11_1) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l632_11_1 = ($signed(_zz__zz_when_Fp16Ops_l632_11_2) + $signed(_zz__zz_when_Fp16Ops_l632_11_4));
  assign _zz__zz_when_Fp16Ops_l632_11_2 = _zz__zz_when_Fp16Ops_l632_11_3;
  assign _zz__zz_when_Fp16Ops_l632_11_3 = {2'd0, _zz_when_Fp16Ops_l560_46};
  assign _zz__zz_when_Fp16Ops_l632_11_4 = _zz__zz_when_Fp16Ops_l632_11_5;
  assign _zz__zz_when_Fp16Ops_l632_11_5 = {4'd0, _zz_when_Fp16Ops_l609_131};
  assign _zz__zz_when_Fp16Ops_l632_11_6 = _zz__zz_when_Fp16Ops_l632_11_7;
  assign _zz__zz_when_Fp16Ops_l632_11_8 = when_Fp16Ops_l626_11;
  assign _zz__zz_when_Fp16Ops_l632_11_7 = {9'd0, _zz__zz_when_Fp16Ops_l632_11_8};
  assign _zz__zz_fp32_sub_r_5 = _zz_when_Fp16Ops_l632_11[7 : 0];
  assign _zz__zz_when_Fp16Ops_l776_32 = {1'd0, _zz_when_Fp16Ops_l776_30};
  assign _zz__zz_when_Fp16Ops_l776_32_2 = _zz_when_Fp16Ops_l776_31;
  assign _zz__zz_when_Fp16Ops_l776_32_1 = {23'd0, _zz__zz_when_Fp16Ops_l776_32_2};
  assign _zz__zz_when_Fp16Ops_l779_10_1 = ($signed(_zz__zz_when_Fp16Ops_l779_10_2) + $signed(_zz__zz_when_Fp16Ops_l779_10_10));
  assign _zz__zz_when_Fp16Ops_l779_10_2 = ($signed(_zz__zz_when_Fp16Ops_l779_10_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l779_10_3 = ($signed(_zz__zz_when_Fp16Ops_l779_10_4) + $signed(_zz__zz_when_Fp16Ops_l779_10_7));
  assign _zz__zz_when_Fp16Ops_l779_10_4 = _zz__zz_when_Fp16Ops_l779_10_5;
  assign _zz__zz_when_Fp16Ops_l779_10_6 = a_fp32_5[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_10_5 = {2'd0, _zz__zz_when_Fp16Ops_l779_10_6};
  assign _zz__zz_when_Fp16Ops_l779_10_7 = _zz__zz_when_Fp16Ops_l779_10_8;
  assign _zz__zz_when_Fp16Ops_l779_10_9 = b_fp32_5[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_10_8 = {2'd0, _zz__zz_when_Fp16Ops_l779_10_9};
  assign _zz__zz_when_Fp16Ops_l779_10_10 = _zz__zz_when_Fp16Ops_l779_10_11;
  assign _zz__zz_when_Fp16Ops_l779_10_12 = when_Fp16Ops_l763_10;
  assign _zz__zz_when_Fp16Ops_l779_10_11 = {9'd0, _zz__zz_when_Fp16Ops_l779_10_12};
  assign _zz__zz_when_Fp16Ops_l779_10_13 = _zz__zz_when_Fp16Ops_l779_10_14;
  assign _zz__zz_when_Fp16Ops_l779_10_15 = when_Fp16Ops_l776_10;
  assign _zz__zz_when_Fp16Ops_l779_10_14 = {9'd0, _zz__zz_when_Fp16Ops_l779_10_15};
  assign _zz__zz_fp32_mul_r_5 = _zz_when_Fp16Ops_l779_10[7 : 0];
  assign _zz__zz_when_Fp16Ops_l776_35 = {1'd0, _zz_when_Fp16Ops_l776_33};
  assign _zz__zz_when_Fp16Ops_l776_35_2 = _zz_when_Fp16Ops_l776_34;
  assign _zz__zz_when_Fp16Ops_l776_35_1 = {23'd0, _zz__zz_when_Fp16Ops_l776_35_2};
  assign _zz__zz_when_Fp16Ops_l779_11_1 = ($signed(_zz__zz_when_Fp16Ops_l779_11_2) + $signed(_zz__zz_when_Fp16Ops_l779_11_10));
  assign _zz__zz_when_Fp16Ops_l779_11_2 = ($signed(_zz__zz_when_Fp16Ops_l779_11_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l779_11_3 = ($signed(_zz__zz_when_Fp16Ops_l779_11_4) + $signed(_zz__zz_when_Fp16Ops_l779_11_7));
  assign _zz__zz_when_Fp16Ops_l779_11_4 = _zz__zz_when_Fp16Ops_l779_11_5;
  assign _zz__zz_when_Fp16Ops_l779_11_6 = a_fp32_5[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_11_5 = {2'd0, _zz__zz_when_Fp16Ops_l779_11_6};
  assign _zz__zz_when_Fp16Ops_l779_11_7 = _zz__zz_when_Fp16Ops_l779_11_8;
  assign _zz__zz_when_Fp16Ops_l779_11_9 = b_fp32_0[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_11_8 = {2'd0, _zz__zz_when_Fp16Ops_l779_11_9};
  assign _zz__zz_when_Fp16Ops_l779_11_10 = _zz__zz_when_Fp16Ops_l779_11_11;
  assign _zz__zz_when_Fp16Ops_l779_11_12 = when_Fp16Ops_l763_11;
  assign _zz__zz_when_Fp16Ops_l779_11_11 = {9'd0, _zz__zz_when_Fp16Ops_l779_11_12};
  assign _zz__zz_when_Fp16Ops_l779_11_13 = _zz__zz_when_Fp16Ops_l779_11_14;
  assign _zz__zz_when_Fp16Ops_l779_11_15 = when_Fp16Ops_l776_11;
  assign _zz__zz_when_Fp16Ops_l779_11_14 = {9'd0, _zz__zz_when_Fp16Ops_l779_11_15};
  assign _zz__zz_fp32_scale_r_5 = _zz_when_Fp16Ops_l779_11[7 : 0];
  assign _zz__zz_when_Fp16Ops_l579_38 = {1'd0, _zz_when_Fp16Ops_l579_36};
  assign _zz__zz_when_Fp16Ops_l579_38_1 = {1'd0, _zz_when_Fp16Ops_l579_37};
  assign _zz__zz_when_Fp16Ops_l579_38_2 = {1'd0, _zz_when_Fp16Ops_l579_36};
  assign _zz__zz_when_Fp16Ops_l579_38_3 = {1'd0, _zz_when_Fp16Ops_l579_37};
  assign _zz__zz_when_Fp16Ops_l609_137 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_137_1);
  assign _zz__zz_when_Fp16Ops_l609_137_1 = {1'd0, _zz_when_Fp16Ops_l609_136};
  assign _zz__zz_when_Fp16Ops_l609_137_2 = {1'd0, _zz_when_Fp16Ops_l609_136};
  assign _zz__zz_when_Fp16Ops_l609_138 = (5'h08 + _zz__zz_when_Fp16Ops_l609_138_1);
  assign _zz__zz_when_Fp16Ops_l609_138_1 = {1'd0, _zz_when_Fp16Ops_l609_137};
  assign _zz__zz_when_Fp16Ops_l609_138_2 = {1'd0, _zz_when_Fp16Ops_l609_137};
  assign _zz__zz_when_Fp16Ops_l609_141 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_141_1);
  assign _zz__zz_when_Fp16Ops_l609_141_1 = {1'd0, _zz_when_Fp16Ops_l609_140};
  assign _zz__zz_when_Fp16Ops_l609_141_2 = {1'd0, _zz_when_Fp16Ops_l609_140};
  assign _zz__zz_when_Fp16Ops_l609_142 = (6'h20 + _zz__zz_when_Fp16Ops_l609_142_1);
  assign _zz__zz_when_Fp16Ops_l609_142_2 = (_zz_when_Fp16Ops_l609_139 ? _zz__zz_when_Fp16Ops_l609_142_3 : _zz__zz_when_Fp16Ops_l609_142_5);
  assign _zz__zz_when_Fp16Ops_l609_142_1 = {1'd0, _zz__zz_when_Fp16Ops_l609_142_2};
  assign _zz__zz_when_Fp16Ops_l609_142_3 = (5'h08 + _zz__zz_when_Fp16Ops_l609_142_4);
  assign _zz__zz_when_Fp16Ops_l609_142_4 = {1'd0, _zz_when_Fp16Ops_l609_141};
  assign _zz__zz_when_Fp16Ops_l609_142_5 = {1'd0, _zz_when_Fp16Ops_l609_141};
  assign _zz__zz_when_Fp16Ops_l609_142_6 = (6'h10 + _zz__zz_when_Fp16Ops_l609_142_7);
  assign _zz__zz_when_Fp16Ops_l609_142_7 = {1'd0, _zz_when_Fp16Ops_l609_138};
  assign _zz__zz_when_Fp16Ops_l609_142_8 = {1'd0, _zz_when_Fp16Ops_l609_138};
  assign _zz__zz_when_Fp16Ops_l626_24_1 = (_zz_when_Fp16Ops_l609_142 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l626_24 = _zz__zz_when_Fp16Ops_l626_24_1[4:0];
  assign _zz__zz_when_Fp16Ops_l626_24_3 = (6'h19 - _zz_when_Fp16Ops_l609_142);
  assign _zz__zz_when_Fp16Ops_l626_24_2 = _zz__zz_when_Fp16Ops_l626_24_3[4:0];
  assign _zz__zz_when_Fp16Ops_l626_25_1 = _zz_when_Fp16Ops_l626_24[24 : 2];
  assign _zz__zz_when_Fp16Ops_l626_25 = {1'd0, _zz__zz_when_Fp16Ops_l626_25_1};
  assign _zz__zz_when_Fp16Ops_l626_25_3 = _zz_when_Fp16Ops_l626_24[1];
  assign _zz__zz_when_Fp16Ops_l626_25_2 = {23'd0, _zz__zz_when_Fp16Ops_l626_25_3};
  assign _zz__zz_when_Fp16Ops_l632_12 = ($signed(_zz__zz_when_Fp16Ops_l632_12_1) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l632_12_1 = ($signed(_zz__zz_when_Fp16Ops_l632_12_2) + $signed(_zz__zz_when_Fp16Ops_l632_12_4));
  assign _zz__zz_when_Fp16Ops_l632_12_2 = _zz__zz_when_Fp16Ops_l632_12_3;
  assign _zz__zz_when_Fp16Ops_l632_12_3 = {2'd0, _zz_when_Fp16Ops_l560_50};
  assign _zz__zz_when_Fp16Ops_l632_12_4 = _zz__zz_when_Fp16Ops_l632_12_5;
  assign _zz__zz_when_Fp16Ops_l632_12_5 = {4'd0, _zz_when_Fp16Ops_l609_142};
  assign _zz__zz_when_Fp16Ops_l632_12_6 = _zz__zz_when_Fp16Ops_l632_12_7;
  assign _zz__zz_when_Fp16Ops_l632_12_8 = when_Fp16Ops_l626_12;
  assign _zz__zz_when_Fp16Ops_l632_12_7 = {9'd0, _zz__zz_when_Fp16Ops_l632_12_8};
  assign _zz__zz_fp32_add_r_6 = _zz_when_Fp16Ops_l632_12[7 : 0];
  assign _zz__zz_when_Fp16Ops_l579_41 = {1'd0, _zz_when_Fp16Ops_l579_39};
  assign _zz__zz_when_Fp16Ops_l579_41_1 = {1'd0, _zz_when_Fp16Ops_l579_40};
  assign _zz__zz_when_Fp16Ops_l579_41_2 = {1'd0, _zz_when_Fp16Ops_l579_39};
  assign _zz__zz_when_Fp16Ops_l579_41_3 = {1'd0, _zz_when_Fp16Ops_l579_40};
  assign _zz__zz_when_Fp16Ops_l609_148 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_148_1);
  assign _zz__zz_when_Fp16Ops_l609_148_1 = {1'd0, _zz_when_Fp16Ops_l609_147};
  assign _zz__zz_when_Fp16Ops_l609_148_2 = {1'd0, _zz_when_Fp16Ops_l609_147};
  assign _zz__zz_when_Fp16Ops_l609_149 = (5'h08 + _zz__zz_when_Fp16Ops_l609_149_1);
  assign _zz__zz_when_Fp16Ops_l609_149_1 = {1'd0, _zz_when_Fp16Ops_l609_148};
  assign _zz__zz_when_Fp16Ops_l609_149_2 = {1'd0, _zz_when_Fp16Ops_l609_148};
  assign _zz__zz_when_Fp16Ops_l609_152 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_152_1);
  assign _zz__zz_when_Fp16Ops_l609_152_1 = {1'd0, _zz_when_Fp16Ops_l609_151};
  assign _zz__zz_when_Fp16Ops_l609_152_2 = {1'd0, _zz_when_Fp16Ops_l609_151};
  assign _zz__zz_when_Fp16Ops_l609_153 = (6'h20 + _zz__zz_when_Fp16Ops_l609_153_1);
  assign _zz__zz_when_Fp16Ops_l609_153_2 = (_zz_when_Fp16Ops_l609_150 ? _zz__zz_when_Fp16Ops_l609_153_3 : _zz__zz_when_Fp16Ops_l609_153_5);
  assign _zz__zz_when_Fp16Ops_l609_153_1 = {1'd0, _zz__zz_when_Fp16Ops_l609_153_2};
  assign _zz__zz_when_Fp16Ops_l609_153_3 = (5'h08 + _zz__zz_when_Fp16Ops_l609_153_4);
  assign _zz__zz_when_Fp16Ops_l609_153_4 = {1'd0, _zz_when_Fp16Ops_l609_152};
  assign _zz__zz_when_Fp16Ops_l609_153_5 = {1'd0, _zz_when_Fp16Ops_l609_152};
  assign _zz__zz_when_Fp16Ops_l609_153_6 = (6'h10 + _zz__zz_when_Fp16Ops_l609_153_7);
  assign _zz__zz_when_Fp16Ops_l609_153_7 = {1'd0, _zz_when_Fp16Ops_l609_149};
  assign _zz__zz_when_Fp16Ops_l609_153_8 = {1'd0, _zz_when_Fp16Ops_l609_149};
  assign _zz__zz_when_Fp16Ops_l626_26_1 = (_zz_when_Fp16Ops_l609_153 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l626_26 = _zz__zz_when_Fp16Ops_l626_26_1[4:0];
  assign _zz__zz_when_Fp16Ops_l626_26_3 = (6'h19 - _zz_when_Fp16Ops_l609_153);
  assign _zz__zz_when_Fp16Ops_l626_26_2 = _zz__zz_when_Fp16Ops_l626_26_3[4:0];
  assign _zz__zz_when_Fp16Ops_l626_27_1 = _zz_when_Fp16Ops_l626_26[24 : 2];
  assign _zz__zz_when_Fp16Ops_l626_27 = {1'd0, _zz__zz_when_Fp16Ops_l626_27_1};
  assign _zz__zz_when_Fp16Ops_l626_27_3 = _zz_when_Fp16Ops_l626_26[1];
  assign _zz__zz_when_Fp16Ops_l626_27_2 = {23'd0, _zz__zz_when_Fp16Ops_l626_27_3};
  assign _zz__zz_when_Fp16Ops_l632_13 = ($signed(_zz__zz_when_Fp16Ops_l632_13_1) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l632_13_1 = ($signed(_zz__zz_when_Fp16Ops_l632_13_2) + $signed(_zz__zz_when_Fp16Ops_l632_13_4));
  assign _zz__zz_when_Fp16Ops_l632_13_2 = _zz__zz_when_Fp16Ops_l632_13_3;
  assign _zz__zz_when_Fp16Ops_l632_13_3 = {2'd0, _zz_when_Fp16Ops_l560_54};
  assign _zz__zz_when_Fp16Ops_l632_13_4 = _zz__zz_when_Fp16Ops_l632_13_5;
  assign _zz__zz_when_Fp16Ops_l632_13_5 = {4'd0, _zz_when_Fp16Ops_l609_153};
  assign _zz__zz_when_Fp16Ops_l632_13_6 = _zz__zz_when_Fp16Ops_l632_13_7;
  assign _zz__zz_when_Fp16Ops_l632_13_8 = when_Fp16Ops_l626_13;
  assign _zz__zz_when_Fp16Ops_l632_13_7 = {9'd0, _zz__zz_when_Fp16Ops_l632_13_8};
  assign _zz__zz_fp32_sub_r_6 = _zz_when_Fp16Ops_l632_13[7 : 0];
  assign _zz__zz_when_Fp16Ops_l776_38 = {1'd0, _zz_when_Fp16Ops_l776_36};
  assign _zz__zz_when_Fp16Ops_l776_38_2 = _zz_when_Fp16Ops_l776_37;
  assign _zz__zz_when_Fp16Ops_l776_38_1 = {23'd0, _zz__zz_when_Fp16Ops_l776_38_2};
  assign _zz__zz_when_Fp16Ops_l779_12_1 = ($signed(_zz__zz_when_Fp16Ops_l779_12_2) + $signed(_zz__zz_when_Fp16Ops_l779_12_10));
  assign _zz__zz_when_Fp16Ops_l779_12_2 = ($signed(_zz__zz_when_Fp16Ops_l779_12_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l779_12_3 = ($signed(_zz__zz_when_Fp16Ops_l779_12_4) + $signed(_zz__zz_when_Fp16Ops_l779_12_7));
  assign _zz__zz_when_Fp16Ops_l779_12_4 = _zz__zz_when_Fp16Ops_l779_12_5;
  assign _zz__zz_when_Fp16Ops_l779_12_6 = a_fp32_6[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_12_5 = {2'd0, _zz__zz_when_Fp16Ops_l779_12_6};
  assign _zz__zz_when_Fp16Ops_l779_12_7 = _zz__zz_when_Fp16Ops_l779_12_8;
  assign _zz__zz_when_Fp16Ops_l779_12_9 = b_fp32_6[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_12_8 = {2'd0, _zz__zz_when_Fp16Ops_l779_12_9};
  assign _zz__zz_when_Fp16Ops_l779_12_10 = _zz__zz_when_Fp16Ops_l779_12_11;
  assign _zz__zz_when_Fp16Ops_l779_12_12 = when_Fp16Ops_l763_12;
  assign _zz__zz_when_Fp16Ops_l779_12_11 = {9'd0, _zz__zz_when_Fp16Ops_l779_12_12};
  assign _zz__zz_when_Fp16Ops_l779_12_13 = _zz__zz_when_Fp16Ops_l779_12_14;
  assign _zz__zz_when_Fp16Ops_l779_12_15 = when_Fp16Ops_l776_12;
  assign _zz__zz_when_Fp16Ops_l779_12_14 = {9'd0, _zz__zz_when_Fp16Ops_l779_12_15};
  assign _zz__zz_fp32_mul_r_6 = _zz_when_Fp16Ops_l779_12[7 : 0];
  assign _zz__zz_when_Fp16Ops_l776_41 = {1'd0, _zz_when_Fp16Ops_l776_39};
  assign _zz__zz_when_Fp16Ops_l776_41_2 = _zz_when_Fp16Ops_l776_40;
  assign _zz__zz_when_Fp16Ops_l776_41_1 = {23'd0, _zz__zz_when_Fp16Ops_l776_41_2};
  assign _zz__zz_when_Fp16Ops_l779_13_1 = ($signed(_zz__zz_when_Fp16Ops_l779_13_2) + $signed(_zz__zz_when_Fp16Ops_l779_13_10));
  assign _zz__zz_when_Fp16Ops_l779_13_2 = ($signed(_zz__zz_when_Fp16Ops_l779_13_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l779_13_3 = ($signed(_zz__zz_when_Fp16Ops_l779_13_4) + $signed(_zz__zz_when_Fp16Ops_l779_13_7));
  assign _zz__zz_when_Fp16Ops_l779_13_4 = _zz__zz_when_Fp16Ops_l779_13_5;
  assign _zz__zz_when_Fp16Ops_l779_13_6 = a_fp32_6[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_13_5 = {2'd0, _zz__zz_when_Fp16Ops_l779_13_6};
  assign _zz__zz_when_Fp16Ops_l779_13_7 = _zz__zz_when_Fp16Ops_l779_13_8;
  assign _zz__zz_when_Fp16Ops_l779_13_9 = b_fp32_0[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_13_8 = {2'd0, _zz__zz_when_Fp16Ops_l779_13_9};
  assign _zz__zz_when_Fp16Ops_l779_13_10 = _zz__zz_when_Fp16Ops_l779_13_11;
  assign _zz__zz_when_Fp16Ops_l779_13_12 = when_Fp16Ops_l763_13;
  assign _zz__zz_when_Fp16Ops_l779_13_11 = {9'd0, _zz__zz_when_Fp16Ops_l779_13_12};
  assign _zz__zz_when_Fp16Ops_l779_13_13 = _zz__zz_when_Fp16Ops_l779_13_14;
  assign _zz__zz_when_Fp16Ops_l779_13_15 = when_Fp16Ops_l776_13;
  assign _zz__zz_when_Fp16Ops_l779_13_14 = {9'd0, _zz__zz_when_Fp16Ops_l779_13_15};
  assign _zz__zz_fp32_scale_r_6 = _zz_when_Fp16Ops_l779_13[7 : 0];
  assign _zz__zz_when_Fp16Ops_l579_44 = {1'd0, _zz_when_Fp16Ops_l579_42};
  assign _zz__zz_when_Fp16Ops_l579_44_1 = {1'd0, _zz_when_Fp16Ops_l579_43};
  assign _zz__zz_when_Fp16Ops_l579_44_2 = {1'd0, _zz_when_Fp16Ops_l579_42};
  assign _zz__zz_when_Fp16Ops_l579_44_3 = {1'd0, _zz_when_Fp16Ops_l579_43};
  assign _zz__zz_when_Fp16Ops_l609_159 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_159_1);
  assign _zz__zz_when_Fp16Ops_l609_159_1 = {1'd0, _zz_when_Fp16Ops_l609_158};
  assign _zz__zz_when_Fp16Ops_l609_159_2 = {1'd0, _zz_when_Fp16Ops_l609_158};
  assign _zz__zz_when_Fp16Ops_l609_160 = (5'h08 + _zz__zz_when_Fp16Ops_l609_160_1);
  assign _zz__zz_when_Fp16Ops_l609_160_1 = {1'd0, _zz_when_Fp16Ops_l609_159};
  assign _zz__zz_when_Fp16Ops_l609_160_2 = {1'd0, _zz_when_Fp16Ops_l609_159};
  assign _zz__zz_when_Fp16Ops_l609_163 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_163_1);
  assign _zz__zz_when_Fp16Ops_l609_163_1 = {1'd0, _zz_when_Fp16Ops_l609_162};
  assign _zz__zz_when_Fp16Ops_l609_163_2 = {1'd0, _zz_when_Fp16Ops_l609_162};
  assign _zz__zz_when_Fp16Ops_l609_164 = (6'h20 + _zz__zz_when_Fp16Ops_l609_164_1);
  assign _zz__zz_when_Fp16Ops_l609_164_2 = (_zz_when_Fp16Ops_l609_161 ? _zz__zz_when_Fp16Ops_l609_164_3 : _zz__zz_when_Fp16Ops_l609_164_5);
  assign _zz__zz_when_Fp16Ops_l609_164_1 = {1'd0, _zz__zz_when_Fp16Ops_l609_164_2};
  assign _zz__zz_when_Fp16Ops_l609_164_3 = (5'h08 + _zz__zz_when_Fp16Ops_l609_164_4);
  assign _zz__zz_when_Fp16Ops_l609_164_4 = {1'd0, _zz_when_Fp16Ops_l609_163};
  assign _zz__zz_when_Fp16Ops_l609_164_5 = {1'd0, _zz_when_Fp16Ops_l609_163};
  assign _zz__zz_when_Fp16Ops_l609_164_6 = (6'h10 + _zz__zz_when_Fp16Ops_l609_164_7);
  assign _zz__zz_when_Fp16Ops_l609_164_7 = {1'd0, _zz_when_Fp16Ops_l609_160};
  assign _zz__zz_when_Fp16Ops_l609_164_8 = {1'd0, _zz_when_Fp16Ops_l609_160};
  assign _zz__zz_when_Fp16Ops_l626_28_1 = (_zz_when_Fp16Ops_l609_164 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l626_28 = _zz__zz_when_Fp16Ops_l626_28_1[4:0];
  assign _zz__zz_when_Fp16Ops_l626_28_3 = (6'h19 - _zz_when_Fp16Ops_l609_164);
  assign _zz__zz_when_Fp16Ops_l626_28_2 = _zz__zz_when_Fp16Ops_l626_28_3[4:0];
  assign _zz__zz_when_Fp16Ops_l626_29_1 = _zz_when_Fp16Ops_l626_28[24 : 2];
  assign _zz__zz_when_Fp16Ops_l626_29 = {1'd0, _zz__zz_when_Fp16Ops_l626_29_1};
  assign _zz__zz_when_Fp16Ops_l626_29_3 = _zz_when_Fp16Ops_l626_28[1];
  assign _zz__zz_when_Fp16Ops_l626_29_2 = {23'd0, _zz__zz_when_Fp16Ops_l626_29_3};
  assign _zz__zz_when_Fp16Ops_l632_14 = ($signed(_zz__zz_when_Fp16Ops_l632_14_1) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l632_14_1 = ($signed(_zz__zz_when_Fp16Ops_l632_14_2) + $signed(_zz__zz_when_Fp16Ops_l632_14_4));
  assign _zz__zz_when_Fp16Ops_l632_14_2 = _zz__zz_when_Fp16Ops_l632_14_3;
  assign _zz__zz_when_Fp16Ops_l632_14_3 = {2'd0, _zz_when_Fp16Ops_l560_58};
  assign _zz__zz_when_Fp16Ops_l632_14_4 = _zz__zz_when_Fp16Ops_l632_14_5;
  assign _zz__zz_when_Fp16Ops_l632_14_5 = {4'd0, _zz_when_Fp16Ops_l609_164};
  assign _zz__zz_when_Fp16Ops_l632_14_6 = _zz__zz_when_Fp16Ops_l632_14_7;
  assign _zz__zz_when_Fp16Ops_l632_14_8 = when_Fp16Ops_l626_14;
  assign _zz__zz_when_Fp16Ops_l632_14_7 = {9'd0, _zz__zz_when_Fp16Ops_l632_14_8};
  assign _zz__zz_fp32_add_r_7 = _zz_when_Fp16Ops_l632_14[7 : 0];
  assign _zz__zz_when_Fp16Ops_l579_47 = {1'd0, _zz_when_Fp16Ops_l579_45};
  assign _zz__zz_when_Fp16Ops_l579_47_1 = {1'd0, _zz_when_Fp16Ops_l579_46};
  assign _zz__zz_when_Fp16Ops_l579_47_2 = {1'd0, _zz_when_Fp16Ops_l579_45};
  assign _zz__zz_when_Fp16Ops_l579_47_3 = {1'd0, _zz_when_Fp16Ops_l579_46};
  assign _zz__zz_when_Fp16Ops_l609_170 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_170_1);
  assign _zz__zz_when_Fp16Ops_l609_170_1 = {1'd0, _zz_when_Fp16Ops_l609_169};
  assign _zz__zz_when_Fp16Ops_l609_170_2 = {1'd0, _zz_when_Fp16Ops_l609_169};
  assign _zz__zz_when_Fp16Ops_l609_171 = (5'h08 + _zz__zz_when_Fp16Ops_l609_171_1);
  assign _zz__zz_when_Fp16Ops_l609_171_1 = {1'd0, _zz_when_Fp16Ops_l609_170};
  assign _zz__zz_when_Fp16Ops_l609_171_2 = {1'd0, _zz_when_Fp16Ops_l609_170};
  assign _zz__zz_when_Fp16Ops_l609_174 = (4'b0100 + _zz__zz_when_Fp16Ops_l609_174_1);
  assign _zz__zz_when_Fp16Ops_l609_174_1 = {1'd0, _zz_when_Fp16Ops_l609_173};
  assign _zz__zz_when_Fp16Ops_l609_174_2 = {1'd0, _zz_when_Fp16Ops_l609_173};
  assign _zz__zz_when_Fp16Ops_l609_175 = (6'h20 + _zz__zz_when_Fp16Ops_l609_175_1);
  assign _zz__zz_when_Fp16Ops_l609_175_2 = (_zz_when_Fp16Ops_l609_172 ? _zz__zz_when_Fp16Ops_l609_175_3 : _zz__zz_when_Fp16Ops_l609_175_5);
  assign _zz__zz_when_Fp16Ops_l609_175_1 = {1'd0, _zz__zz_when_Fp16Ops_l609_175_2};
  assign _zz__zz_when_Fp16Ops_l609_175_3 = (5'h08 + _zz__zz_when_Fp16Ops_l609_175_4);
  assign _zz__zz_when_Fp16Ops_l609_175_4 = {1'd0, _zz_when_Fp16Ops_l609_174};
  assign _zz__zz_when_Fp16Ops_l609_175_5 = {1'd0, _zz_when_Fp16Ops_l609_174};
  assign _zz__zz_when_Fp16Ops_l609_175_6 = (6'h10 + _zz__zz_when_Fp16Ops_l609_175_7);
  assign _zz__zz_when_Fp16Ops_l609_175_7 = {1'd0, _zz_when_Fp16Ops_l609_171};
  assign _zz__zz_when_Fp16Ops_l609_175_8 = {1'd0, _zz_when_Fp16Ops_l609_171};
  assign _zz__zz_when_Fp16Ops_l626_30_1 = (_zz_when_Fp16Ops_l609_175 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l626_30 = _zz__zz_when_Fp16Ops_l626_30_1[4:0];
  assign _zz__zz_when_Fp16Ops_l626_30_3 = (6'h19 - _zz_when_Fp16Ops_l609_175);
  assign _zz__zz_when_Fp16Ops_l626_30_2 = _zz__zz_when_Fp16Ops_l626_30_3[4:0];
  assign _zz__zz_when_Fp16Ops_l626_31_1 = _zz_when_Fp16Ops_l626_30[24 : 2];
  assign _zz__zz_when_Fp16Ops_l626_31 = {1'd0, _zz__zz_when_Fp16Ops_l626_31_1};
  assign _zz__zz_when_Fp16Ops_l626_31_3 = _zz_when_Fp16Ops_l626_30[1];
  assign _zz__zz_when_Fp16Ops_l626_31_2 = {23'd0, _zz__zz_when_Fp16Ops_l626_31_3};
  assign _zz__zz_when_Fp16Ops_l632_15 = ($signed(_zz__zz_when_Fp16Ops_l632_15_1) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l632_15_1 = ($signed(_zz__zz_when_Fp16Ops_l632_15_2) + $signed(_zz__zz_when_Fp16Ops_l632_15_4));
  assign _zz__zz_when_Fp16Ops_l632_15_2 = _zz__zz_when_Fp16Ops_l632_15_3;
  assign _zz__zz_when_Fp16Ops_l632_15_3 = {2'd0, _zz_when_Fp16Ops_l560_62};
  assign _zz__zz_when_Fp16Ops_l632_15_4 = _zz__zz_when_Fp16Ops_l632_15_5;
  assign _zz__zz_when_Fp16Ops_l632_15_5 = {4'd0, _zz_when_Fp16Ops_l609_175};
  assign _zz__zz_when_Fp16Ops_l632_15_6 = _zz__zz_when_Fp16Ops_l632_15_7;
  assign _zz__zz_when_Fp16Ops_l632_15_8 = when_Fp16Ops_l626_15;
  assign _zz__zz_when_Fp16Ops_l632_15_7 = {9'd0, _zz__zz_when_Fp16Ops_l632_15_8};
  assign _zz__zz_fp32_sub_r_7 = _zz_when_Fp16Ops_l632_15[7 : 0];
  assign _zz__zz_when_Fp16Ops_l776_44 = {1'd0, _zz_when_Fp16Ops_l776_42};
  assign _zz__zz_when_Fp16Ops_l776_44_2 = _zz_when_Fp16Ops_l776_43;
  assign _zz__zz_when_Fp16Ops_l776_44_1 = {23'd0, _zz__zz_when_Fp16Ops_l776_44_2};
  assign _zz__zz_when_Fp16Ops_l779_14_1 = ($signed(_zz__zz_when_Fp16Ops_l779_14_2) + $signed(_zz__zz_when_Fp16Ops_l779_14_10));
  assign _zz__zz_when_Fp16Ops_l779_14_2 = ($signed(_zz__zz_when_Fp16Ops_l779_14_3) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l779_14_3 = ($signed(_zz__zz_when_Fp16Ops_l779_14_4) + $signed(_zz__zz_when_Fp16Ops_l779_14_7));
  assign _zz__zz_when_Fp16Ops_l779_14_4 = _zz__zz_when_Fp16Ops_l779_14_5;
  assign _zz__zz_when_Fp16Ops_l779_14_6 = a_fp32_7[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_14_5 = {2'd0, _zz__zz_when_Fp16Ops_l779_14_6};
  assign _zz__zz_when_Fp16Ops_l779_14_7 = _zz__zz_when_Fp16Ops_l779_14_8;
  assign _zz__zz_when_Fp16Ops_l779_14_9 = b_fp32_7[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_14_8 = {2'd0, _zz__zz_when_Fp16Ops_l779_14_9};
  assign _zz__zz_when_Fp16Ops_l779_14_10 = _zz__zz_when_Fp16Ops_l779_14_11;
  assign _zz__zz_when_Fp16Ops_l779_14_12 = when_Fp16Ops_l763_14;
  assign _zz__zz_when_Fp16Ops_l779_14_11 = {9'd0, _zz__zz_when_Fp16Ops_l779_14_12};
  assign _zz__zz_when_Fp16Ops_l779_14_13 = _zz__zz_when_Fp16Ops_l779_14_14;
  assign _zz__zz_when_Fp16Ops_l779_14_15 = when_Fp16Ops_l776_14;
  assign _zz__zz_when_Fp16Ops_l779_14_14 = {9'd0, _zz__zz_when_Fp16Ops_l779_14_15};
  assign _zz__zz_fp32_mul_r_7 = _zz_when_Fp16Ops_l779_14[7 : 0];
  assign _zz__zz_when_Fp16Ops_l776_47 = {1'd0, _zz_when_Fp16Ops_l776_45};
  assign _zz__zz_when_Fp16Ops_l776_47_2 = _zz_when_Fp16Ops_l776_46;
  assign _zz__zz_when_Fp16Ops_l776_47_1 = {23'd0, _zz__zz_when_Fp16Ops_l776_47_2};
  assign _zz__zz_when_Fp16Ops_l779_15 = ($signed(_zz__zz_when_Fp16Ops_l779_15_1) + $signed(_zz__zz_when_Fp16Ops_l779_15_9));
  assign _zz__zz_when_Fp16Ops_l779_15_1 = ($signed(_zz__zz_when_Fp16Ops_l779_15_2) - $signed(10'h07f));
  assign _zz__zz_when_Fp16Ops_l779_15_2 = ($signed(_zz__zz_when_Fp16Ops_l779_15_3) + $signed(_zz__zz_when_Fp16Ops_l779_15_6));
  assign _zz__zz_when_Fp16Ops_l779_15_3 = _zz__zz_when_Fp16Ops_l779_15_4;
  assign _zz__zz_when_Fp16Ops_l779_15_5 = a_fp32_7[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_15_4 = {2'd0, _zz__zz_when_Fp16Ops_l779_15_5};
  assign _zz__zz_when_Fp16Ops_l779_15_6 = _zz__zz_when_Fp16Ops_l779_15_7;
  assign _zz__zz_when_Fp16Ops_l779_15_8 = b_fp32_0[30 : 23];
  assign _zz__zz_when_Fp16Ops_l779_15_7 = {2'd0, _zz__zz_when_Fp16Ops_l779_15_8};
  assign _zz__zz_when_Fp16Ops_l779_15_9 = _zz__zz_when_Fp16Ops_l779_15_10;
  assign _zz__zz_when_Fp16Ops_l779_15_11 = when_Fp16Ops_l763_15;
  assign _zz__zz_when_Fp16Ops_l779_15_10 = {9'd0, _zz__zz_when_Fp16Ops_l779_15_11};
  assign _zz__zz_when_Fp16Ops_l779_15_12 = _zz__zz_when_Fp16Ops_l779_15_13;
  assign _zz__zz_when_Fp16Ops_l779_15_14 = when_Fp16Ops_l776_15;
  assign _zz__zz_when_Fp16Ops_l779_15_13 = {9'd0, _zz__zz_when_Fp16Ops_l779_15_14};
  assign _zz__zz_fp32_scale_r_7 = _zz_when_Fp16Ops_l779_15[7 : 0];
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
  assign _zz__zz_io_result = _zz_when_Fp16Ops_l688[4 : 0];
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
  assign _zz__zz_io_result_3 = _zz_when_Fp16Ops_l688_1[4 : 0];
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
  assign _zz__zz_io_result_6 = _zz_when_Fp16Ops_l688_2[4 : 0];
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
  assign _zz__zz_io_result_9 = _zz_when_Fp16Ops_l688_3[4 : 0];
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
  assign _zz__zz_io_result_12 = _zz_when_Fp16Ops_l688_4[4 : 0];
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
  assign _zz__zz_io_result_15 = _zz_when_Fp16Ops_l688_5[4 : 0];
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
  assign _zz__zz_io_result_18 = _zz_when_Fp16Ops_l688_6[4 : 0];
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
  assign _zz__zz_io_result_21 = _zz_when_Fp16Ops_l688_7[4 : 0];
  assign _zz_when_VecAlu_l205_32 = b_lanes_0[14 : 10];
  assign _zz_when_VecAlu_l205_33 = 5'h1f;
  assign _zz_when_VecAlu_l205_34 = b_lanes_0[9 : 0];
  assign _zz_when_VecAlu_l205_35 = 10'h0;
  assign _zz_when_VecAlu_l205_36 = a_lanes_0[14 : 10];
  assign _zz_when_VecAlu_l205_37 = 5'h1f;
  assign _zz_when_VecAlu_l205_38 = a_lanes_0[9 : 0];
  assign _zz_when_VecAlu_l205_39 = 10'h0;
  assign _zz_when_VecAlu_l205_40 = ((! _zz_when_VecAlu_l205) && _zz_when_VecAlu_l205_1);
  assign _zz_when_VecAlu_l205_41 = (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_0[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l205_42 = ((! _zz_when_VecAlu_l205) && (! _zz_when_VecAlu_l205_1));
  assign _zz_when_VecAlu_l205_43 = (_zz_when_VecAlu_l205_3 < _zz_when_VecAlu_l205_2);
  assign _zz_when_VecAlu_l207_32 = a_lanes_0[14 : 10];
  assign _zz_when_VecAlu_l207_33 = 5'h1f;
  assign _zz_when_VecAlu_l207_34 = a_lanes_0[9 : 0];
  assign _zz_when_VecAlu_l207_35 = 10'h0;
  assign _zz_when_VecAlu_l207_36 = b_lanes_1[14 : 10];
  assign _zz_when_VecAlu_l207_37 = 5'h1f;
  assign _zz_when_VecAlu_l207_38 = b_lanes_1[9 : 0];
  assign _zz_when_VecAlu_l207_39 = 10'h0;
  assign _zz_when_VecAlu_l207_40 = ((! _zz_when_VecAlu_l207) && _zz_when_VecAlu_l207_1);
  assign _zz_when_VecAlu_l207_41 = (! ((a_lanes_0[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l207_42 = ((! _zz_when_VecAlu_l207) && (! _zz_when_VecAlu_l207_1));
  assign _zz_when_VecAlu_l207_43 = (_zz_when_VecAlu_l207_3 < _zz_when_VecAlu_l207_2);
  assign _zz_when_VecAlu_l205_1_1 = b_lanes_0[14 : 10];
  assign _zz_when_VecAlu_l205_1_2 = 5'h1f;
  assign _zz_when_VecAlu_l205_1_3 = b_lanes_0[9 : 0];
  assign _zz_when_VecAlu_l205_1_4 = 10'h0;
  assign _zz_when_VecAlu_l205_1_5 = a_lanes_1[14 : 10];
  assign _zz_when_VecAlu_l205_1_6 = 5'h1f;
  assign _zz_when_VecAlu_l205_1_7 = a_lanes_1[9 : 0];
  assign _zz_when_VecAlu_l205_1_8 = 10'h0;
  assign _zz_when_VecAlu_l205_1_9 = ((! _zz_when_VecAlu_l205_4) && _zz_when_VecAlu_l205_5);
  assign _zz_when_VecAlu_l205_1_10 = (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_1[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l205_1_11 = ((! _zz_when_VecAlu_l205_4) && (! _zz_when_VecAlu_l205_5));
  assign _zz_when_VecAlu_l205_1_12 = (_zz_when_VecAlu_l205_7 < _zz_when_VecAlu_l205_6);
  assign _zz_when_VecAlu_l207_1_1 = a_lanes_1[14 : 10];
  assign _zz_when_VecAlu_l207_1_2 = 5'h1f;
  assign _zz_when_VecAlu_l207_1_3 = a_lanes_1[9 : 0];
  assign _zz_when_VecAlu_l207_1_4 = 10'h0;
  assign _zz_when_VecAlu_l207_1_5 = b_lanes_1[14 : 10];
  assign _zz_when_VecAlu_l207_1_6 = 5'h1f;
  assign _zz_when_VecAlu_l207_1_7 = b_lanes_1[9 : 0];
  assign _zz_when_VecAlu_l207_1_8 = 10'h0;
  assign _zz_when_VecAlu_l207_1_9 = ((! _zz_when_VecAlu_l207_4) && _zz_when_VecAlu_l207_5);
  assign _zz_when_VecAlu_l207_1_10 = (! ((a_lanes_1[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l207_1_11 = ((! _zz_when_VecAlu_l207_4) && (! _zz_when_VecAlu_l207_5));
  assign _zz_when_VecAlu_l207_1_12 = (_zz_when_VecAlu_l207_7 < _zz_when_VecAlu_l207_6);
  assign _zz_when_VecAlu_l205_2_1 = b_lanes_0[14 : 10];
  assign _zz_when_VecAlu_l205_2_2 = 5'h1f;
  assign _zz_when_VecAlu_l205_2_3 = b_lanes_0[9 : 0];
  assign _zz_when_VecAlu_l205_2_4 = 10'h0;
  assign _zz_when_VecAlu_l205_2_5 = a_lanes_2[14 : 10];
  assign _zz_when_VecAlu_l205_2_6 = 5'h1f;
  assign _zz_when_VecAlu_l205_2_7 = a_lanes_2[9 : 0];
  assign _zz_when_VecAlu_l205_2_8 = 10'h0;
  assign _zz_when_VecAlu_l205_2_9 = ((! _zz_when_VecAlu_l205_8) && _zz_when_VecAlu_l205_9);
  assign _zz_when_VecAlu_l205_2_10 = (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_2[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l205_2_11 = ((! _zz_when_VecAlu_l205_8) && (! _zz_when_VecAlu_l205_9));
  assign _zz_when_VecAlu_l205_2_12 = (_zz_when_VecAlu_l205_11 < _zz_when_VecAlu_l205_10);
  assign _zz_when_VecAlu_l207_2_1 = a_lanes_2[14 : 10];
  assign _zz_when_VecAlu_l207_2_2 = 5'h1f;
  assign _zz_when_VecAlu_l207_2_3 = a_lanes_2[9 : 0];
  assign _zz_when_VecAlu_l207_2_4 = 10'h0;
  assign _zz_when_VecAlu_l207_2_5 = b_lanes_1[14 : 10];
  assign _zz_when_VecAlu_l207_2_6 = 5'h1f;
  assign _zz_when_VecAlu_l207_2_7 = b_lanes_1[9 : 0];
  assign _zz_when_VecAlu_l207_2_8 = 10'h0;
  assign _zz_when_VecAlu_l207_2_9 = ((! _zz_when_VecAlu_l207_8) && _zz_when_VecAlu_l207_9);
  assign _zz_when_VecAlu_l207_2_10 = (! ((a_lanes_2[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l207_2_11 = ((! _zz_when_VecAlu_l207_8) && (! _zz_when_VecAlu_l207_9));
  assign _zz_when_VecAlu_l207_2_12 = (_zz_when_VecAlu_l207_11 < _zz_when_VecAlu_l207_10);
  assign _zz_when_VecAlu_l205_3_1 = b_lanes_0[14 : 10];
  assign _zz_when_VecAlu_l205_3_2 = 5'h1f;
  assign _zz_when_VecAlu_l205_3_3 = b_lanes_0[9 : 0];
  assign _zz_when_VecAlu_l205_3_4 = 10'h0;
  assign _zz_when_VecAlu_l205_3_5 = a_lanes_3[14 : 10];
  assign _zz_when_VecAlu_l205_3_6 = 5'h1f;
  assign _zz_when_VecAlu_l205_3_7 = a_lanes_3[9 : 0];
  assign _zz_when_VecAlu_l205_3_8 = 10'h0;
  assign _zz_when_VecAlu_l205_3_9 = ((! _zz_when_VecAlu_l205_12) && _zz_when_VecAlu_l205_13);
  assign _zz_when_VecAlu_l205_3_10 = (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_3[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l205_3_11 = ((! _zz_when_VecAlu_l205_12) && (! _zz_when_VecAlu_l205_13));
  assign _zz_when_VecAlu_l205_3_12 = (_zz_when_VecAlu_l205_15 < _zz_when_VecAlu_l205_14);
  assign _zz_when_VecAlu_l207_3_1 = a_lanes_3[14 : 10];
  assign _zz_when_VecAlu_l207_3_2 = 5'h1f;
  assign _zz_when_VecAlu_l207_3_3 = a_lanes_3[9 : 0];
  assign _zz_when_VecAlu_l207_3_4 = 10'h0;
  assign _zz_when_VecAlu_l207_3_5 = b_lanes_1[14 : 10];
  assign _zz_when_VecAlu_l207_3_6 = 5'h1f;
  assign _zz_when_VecAlu_l207_3_7 = b_lanes_1[9 : 0];
  assign _zz_when_VecAlu_l207_3_8 = 10'h0;
  assign _zz_when_VecAlu_l207_3_9 = ((! _zz_when_VecAlu_l207_12) && _zz_when_VecAlu_l207_13);
  assign _zz_when_VecAlu_l207_3_10 = (! ((a_lanes_3[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l207_3_11 = ((! _zz_when_VecAlu_l207_12) && (! _zz_when_VecAlu_l207_13));
  assign _zz_when_VecAlu_l207_3_12 = (_zz_when_VecAlu_l207_15 < _zz_when_VecAlu_l207_14);
  assign _zz_when_VecAlu_l205_4_1 = b_lanes_0[14 : 10];
  assign _zz_when_VecAlu_l205_4_2 = 5'h1f;
  assign _zz_when_VecAlu_l205_4_3 = b_lanes_0[9 : 0];
  assign _zz_when_VecAlu_l205_4_4 = 10'h0;
  assign _zz_when_VecAlu_l205_4_5 = a_lanes_4[14 : 10];
  assign _zz_when_VecAlu_l205_4_6 = 5'h1f;
  assign _zz_when_VecAlu_l205_4_7 = a_lanes_4[9 : 0];
  assign _zz_when_VecAlu_l205_4_8 = 10'h0;
  assign _zz_when_VecAlu_l205_4_9 = ((! _zz_when_VecAlu_l205_16) && _zz_when_VecAlu_l205_17);
  assign _zz_when_VecAlu_l205_4_10 = (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_4[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l205_4_11 = ((! _zz_when_VecAlu_l205_16) && (! _zz_when_VecAlu_l205_17));
  assign _zz_when_VecAlu_l205_4_12 = (_zz_when_VecAlu_l205_19 < _zz_when_VecAlu_l205_18);
  assign _zz_when_VecAlu_l207_4_1 = a_lanes_4[14 : 10];
  assign _zz_when_VecAlu_l207_4_2 = 5'h1f;
  assign _zz_when_VecAlu_l207_4_3 = a_lanes_4[9 : 0];
  assign _zz_when_VecAlu_l207_4_4 = 10'h0;
  assign _zz_when_VecAlu_l207_4_5 = b_lanes_1[14 : 10];
  assign _zz_when_VecAlu_l207_4_6 = 5'h1f;
  assign _zz_when_VecAlu_l207_4_7 = b_lanes_1[9 : 0];
  assign _zz_when_VecAlu_l207_4_8 = 10'h0;
  assign _zz_when_VecAlu_l207_4_9 = ((! _zz_when_VecAlu_l207_16) && _zz_when_VecAlu_l207_17);
  assign _zz_when_VecAlu_l207_4_10 = (! ((a_lanes_4[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l207_4_11 = ((! _zz_when_VecAlu_l207_16) && (! _zz_when_VecAlu_l207_17));
  assign _zz_when_VecAlu_l207_4_12 = (_zz_when_VecAlu_l207_19 < _zz_when_VecAlu_l207_18);
  assign _zz_when_VecAlu_l205_5_1 = b_lanes_0[14 : 10];
  assign _zz_when_VecAlu_l205_5_2 = 5'h1f;
  assign _zz_when_VecAlu_l205_5_3 = b_lanes_0[9 : 0];
  assign _zz_when_VecAlu_l205_5_4 = 10'h0;
  assign _zz_when_VecAlu_l205_5_5 = a_lanes_5[14 : 10];
  assign _zz_when_VecAlu_l205_5_6 = 5'h1f;
  assign _zz_when_VecAlu_l205_5_7 = a_lanes_5[9 : 0];
  assign _zz_when_VecAlu_l205_5_8 = 10'h0;
  assign _zz_when_VecAlu_l205_5_9 = ((! _zz_when_VecAlu_l205_20) && _zz_when_VecAlu_l205_21);
  assign _zz_when_VecAlu_l205_5_10 = (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_5[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l205_5_11 = ((! _zz_when_VecAlu_l205_20) && (! _zz_when_VecAlu_l205_21));
  assign _zz_when_VecAlu_l205_5_12 = (_zz_when_VecAlu_l205_23 < _zz_when_VecAlu_l205_22);
  assign _zz_when_VecAlu_l207_5_1 = a_lanes_5[14 : 10];
  assign _zz_when_VecAlu_l207_5_2 = 5'h1f;
  assign _zz_when_VecAlu_l207_5_3 = a_lanes_5[9 : 0];
  assign _zz_when_VecAlu_l207_5_4 = 10'h0;
  assign _zz_when_VecAlu_l207_5_5 = b_lanes_1[14 : 10];
  assign _zz_when_VecAlu_l207_5_6 = 5'h1f;
  assign _zz_when_VecAlu_l207_5_7 = b_lanes_1[9 : 0];
  assign _zz_when_VecAlu_l207_5_8 = 10'h0;
  assign _zz_when_VecAlu_l207_5_9 = ((! _zz_when_VecAlu_l207_20) && _zz_when_VecAlu_l207_21);
  assign _zz_when_VecAlu_l207_5_10 = (! ((a_lanes_5[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l207_5_11 = ((! _zz_when_VecAlu_l207_20) && (! _zz_when_VecAlu_l207_21));
  assign _zz_when_VecAlu_l207_5_12 = (_zz_when_VecAlu_l207_23 < _zz_when_VecAlu_l207_22);
  assign _zz_when_VecAlu_l205_6_1 = b_lanes_0[14 : 10];
  assign _zz_when_VecAlu_l205_6_2 = 5'h1f;
  assign _zz_when_VecAlu_l205_6_3 = b_lanes_0[9 : 0];
  assign _zz_when_VecAlu_l205_6_4 = 10'h0;
  assign _zz_when_VecAlu_l205_6_5 = a_lanes_6[14 : 10];
  assign _zz_when_VecAlu_l205_6_6 = 5'h1f;
  assign _zz_when_VecAlu_l205_6_7 = a_lanes_6[9 : 0];
  assign _zz_when_VecAlu_l205_6_8 = 10'h0;
  assign _zz_when_VecAlu_l205_6_9 = ((! _zz_when_VecAlu_l205_24) && _zz_when_VecAlu_l205_25);
  assign _zz_when_VecAlu_l205_6_10 = (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_6[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l205_6_11 = ((! _zz_when_VecAlu_l205_24) && (! _zz_when_VecAlu_l205_25));
  assign _zz_when_VecAlu_l205_6_12 = (_zz_when_VecAlu_l205_27 < _zz_when_VecAlu_l205_26);
  assign _zz_when_VecAlu_l207_6_1 = a_lanes_6[14 : 10];
  assign _zz_when_VecAlu_l207_6_2 = 5'h1f;
  assign _zz_when_VecAlu_l207_6_3 = a_lanes_6[9 : 0];
  assign _zz_when_VecAlu_l207_6_4 = 10'h0;
  assign _zz_when_VecAlu_l207_6_5 = b_lanes_1[14 : 10];
  assign _zz_when_VecAlu_l207_6_6 = 5'h1f;
  assign _zz_when_VecAlu_l207_6_7 = b_lanes_1[9 : 0];
  assign _zz_when_VecAlu_l207_6_8 = 10'h0;
  assign _zz_when_VecAlu_l207_6_9 = ((! _zz_when_VecAlu_l207_24) && _zz_when_VecAlu_l207_25);
  assign _zz_when_VecAlu_l207_6_10 = (! ((a_lanes_6[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l207_6_11 = ((! _zz_when_VecAlu_l207_24) && (! _zz_when_VecAlu_l207_25));
  assign _zz_when_VecAlu_l207_6_12 = (_zz_when_VecAlu_l207_27 < _zz_when_VecAlu_l207_26);
  assign _zz_when_VecAlu_l205_7_1 = b_lanes_0[14 : 10];
  assign _zz_when_VecAlu_l205_7_2 = 5'h1f;
  assign _zz_when_VecAlu_l205_7_3 = b_lanes_0[9 : 0];
  assign _zz_when_VecAlu_l205_7_4 = 10'h0;
  assign _zz_when_VecAlu_l205_7_5 = a_lanes_7[14 : 10];
  assign _zz_when_VecAlu_l205_7_6 = 5'h1f;
  assign _zz_when_VecAlu_l205_7_7 = a_lanes_7[9 : 0];
  assign _zz_when_VecAlu_l205_7_8 = 10'h0;
  assign _zz_when_VecAlu_l205_7_9 = ((! _zz_when_VecAlu_l205_28) && _zz_when_VecAlu_l205_29);
  assign _zz_when_VecAlu_l205_7_10 = (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_7[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l205_7_11 = ((! _zz_when_VecAlu_l205_28) && (! _zz_when_VecAlu_l205_29));
  assign _zz_when_VecAlu_l205_7_12 = (_zz_when_VecAlu_l205_31 < _zz_when_VecAlu_l205_30);
  assign _zz_when_VecAlu_l207_7_1 = a_lanes_7[14 : 10];
  assign _zz_when_VecAlu_l207_7_2 = 5'h1f;
  assign _zz_when_VecAlu_l207_7_3 = a_lanes_7[9 : 0];
  assign _zz_when_VecAlu_l207_7_4 = 10'h0;
  assign _zz_when_VecAlu_l207_7_5 = b_lanes_1[14 : 10];
  assign _zz_when_VecAlu_l207_7_6 = 5'h1f;
  assign _zz_when_VecAlu_l207_7_7 = b_lanes_1[9 : 0];
  assign _zz_when_VecAlu_l207_7_8 = 10'h0;
  assign _zz_when_VecAlu_l207_7_9 = ((! _zz_when_VecAlu_l207_28) && _zz_when_VecAlu_l207_29);
  assign _zz_when_VecAlu_l207_7_10 = (! ((a_lanes_7[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l207_7_11 = ((! _zz_when_VecAlu_l207_28) && (! _zz_when_VecAlu_l207_29));
  assign _zz_when_VecAlu_l207_7_12 = (_zz_when_VecAlu_l207_31 < _zz_when_VecAlu_l207_30);
  assign _zz_max_result_0_4 = a_lanes_0[14 : 10];
  assign _zz_max_result_0_5 = 5'h1f;
  assign _zz_max_result_0_6 = a_lanes_0[9 : 0];
  assign _zz_max_result_0_7 = 10'h0;
  assign _zz_max_result_0_8 = b_lanes_0[14 : 10];
  assign _zz_max_result_0_9 = 5'h1f;
  assign _zz_max_result_0_10 = b_lanes_0[9 : 0];
  assign _zz_max_result_0_11 = 10'h0;
  assign _zz_max_result_0_12 = ((! _zz_max_result_0) && _zz_max_result_0_1);
  assign _zz_max_result_0_13 = (! ((a_lanes_0[14 : 0] == 15'h0) && (b_lanes_0[14 : 0] == 15'h0)));
  assign _zz_max_result_0_14 = ((! _zz_max_result_0) && (! _zz_max_result_0_1));
  assign _zz_max_result_0_15 = (_zz_max_result_0_3 < _zz_max_result_0_2);
  assign _zz_min_result_0_4 = b_lanes_0[14 : 10];
  assign _zz_min_result_0_5 = 5'h1f;
  assign _zz_min_result_0_6 = b_lanes_0[9 : 0];
  assign _zz_min_result_0_7 = 10'h0;
  assign _zz_min_result_0_8 = a_lanes_0[14 : 10];
  assign _zz_min_result_0_9 = 5'h1f;
  assign _zz_min_result_0_10 = a_lanes_0[9 : 0];
  assign _zz_min_result_0_11 = 10'h0;
  assign _zz_min_result_0_12 = ((! _zz_min_result_0) && _zz_min_result_0_1);
  assign _zz_min_result_0_13 = (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_0[14 : 0] == 15'h0)));
  assign _zz_min_result_0_14 = ((! _zz_min_result_0) && (! _zz_min_result_0_1));
  assign _zz_min_result_0_15 = (_zz_min_result_0_3 < _zz_min_result_0_2);
  assign _zz_max_result_1_4 = a_lanes_1[14 : 10];
  assign _zz_max_result_1_5 = 5'h1f;
  assign _zz_max_result_1_6 = a_lanes_1[9 : 0];
  assign _zz_max_result_1_7 = 10'h0;
  assign _zz_max_result_1_8 = b_lanes_1[14 : 10];
  assign _zz_max_result_1_9 = 5'h1f;
  assign _zz_max_result_1_10 = b_lanes_1[9 : 0];
  assign _zz_max_result_1_11 = 10'h0;
  assign _zz_max_result_1_12 = ((! _zz_max_result_1) && _zz_max_result_1_1);
  assign _zz_max_result_1_13 = (! ((a_lanes_1[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)));
  assign _zz_max_result_1_14 = ((! _zz_max_result_1) && (! _zz_max_result_1_1));
  assign _zz_max_result_1_15 = (_zz_max_result_1_3 < _zz_max_result_1_2);
  assign _zz_min_result_1_4 = b_lanes_1[14 : 10];
  assign _zz_min_result_1_5 = 5'h1f;
  assign _zz_min_result_1_6 = b_lanes_1[9 : 0];
  assign _zz_min_result_1_7 = 10'h0;
  assign _zz_min_result_1_8 = a_lanes_1[14 : 10];
  assign _zz_min_result_1_9 = 5'h1f;
  assign _zz_min_result_1_10 = a_lanes_1[9 : 0];
  assign _zz_min_result_1_11 = 10'h0;
  assign _zz_min_result_1_12 = ((! _zz_min_result_1) && _zz_min_result_1_1);
  assign _zz_min_result_1_13 = (! ((b_lanes_1[14 : 0] == 15'h0) && (a_lanes_1[14 : 0] == 15'h0)));
  assign _zz_min_result_1_14 = ((! _zz_min_result_1) && (! _zz_min_result_1_1));
  assign _zz_min_result_1_15 = (_zz_min_result_1_3 < _zz_min_result_1_2);
  assign _zz_max_result_2_4 = a_lanes_2[14 : 10];
  assign _zz_max_result_2_5 = 5'h1f;
  assign _zz_max_result_2_6 = a_lanes_2[9 : 0];
  assign _zz_max_result_2_7 = 10'h0;
  assign _zz_max_result_2_8 = b_lanes_2[14 : 10];
  assign _zz_max_result_2_9 = 5'h1f;
  assign _zz_max_result_2_10 = b_lanes_2[9 : 0];
  assign _zz_max_result_2_11 = 10'h0;
  assign _zz_max_result_2_12 = ((! _zz_max_result_2) && _zz_max_result_2_1);
  assign _zz_max_result_2_13 = (! ((a_lanes_2[14 : 0] == 15'h0) && (b_lanes_2[14 : 0] == 15'h0)));
  assign _zz_max_result_2_14 = ((! _zz_max_result_2) && (! _zz_max_result_2_1));
  assign _zz_max_result_2_15 = (_zz_max_result_2_3 < _zz_max_result_2_2);
  assign _zz_min_result_2_4 = b_lanes_2[14 : 10];
  assign _zz_min_result_2_5 = 5'h1f;
  assign _zz_min_result_2_6 = b_lanes_2[9 : 0];
  assign _zz_min_result_2_7 = 10'h0;
  assign _zz_min_result_2_8 = a_lanes_2[14 : 10];
  assign _zz_min_result_2_9 = 5'h1f;
  assign _zz_min_result_2_10 = a_lanes_2[9 : 0];
  assign _zz_min_result_2_11 = 10'h0;
  assign _zz_min_result_2_12 = ((! _zz_min_result_2) && _zz_min_result_2_1);
  assign _zz_min_result_2_13 = (! ((b_lanes_2[14 : 0] == 15'h0) && (a_lanes_2[14 : 0] == 15'h0)));
  assign _zz_min_result_2_14 = ((! _zz_min_result_2) && (! _zz_min_result_2_1));
  assign _zz_min_result_2_15 = (_zz_min_result_2_3 < _zz_min_result_2_2);
  assign _zz_max_result_3_4 = a_lanes_3[14 : 10];
  assign _zz_max_result_3_5 = 5'h1f;
  assign _zz_max_result_3_6 = a_lanes_3[9 : 0];
  assign _zz_max_result_3_7 = 10'h0;
  assign _zz_max_result_3_8 = b_lanes_3[14 : 10];
  assign _zz_max_result_3_9 = 5'h1f;
  assign _zz_max_result_3_10 = b_lanes_3[9 : 0];
  assign _zz_max_result_3_11 = 10'h0;
  assign _zz_max_result_3_12 = ((! _zz_max_result_3) && _zz_max_result_3_1);
  assign _zz_max_result_3_13 = (! ((a_lanes_3[14 : 0] == 15'h0) && (b_lanes_3[14 : 0] == 15'h0)));
  assign _zz_max_result_3_14 = ((! _zz_max_result_3) && (! _zz_max_result_3_1));
  assign _zz_max_result_3_15 = (_zz_max_result_3_3 < _zz_max_result_3_2);
  assign _zz_min_result_3_4 = b_lanes_3[14 : 10];
  assign _zz_min_result_3_5 = 5'h1f;
  assign _zz_min_result_3_6 = b_lanes_3[9 : 0];
  assign _zz_min_result_3_7 = 10'h0;
  assign _zz_min_result_3_8 = a_lanes_3[14 : 10];
  assign _zz_min_result_3_9 = 5'h1f;
  assign _zz_min_result_3_10 = a_lanes_3[9 : 0];
  assign _zz_min_result_3_11 = 10'h0;
  assign _zz_min_result_3_12 = ((! _zz_min_result_3) && _zz_min_result_3_1);
  assign _zz_min_result_3_13 = (! ((b_lanes_3[14 : 0] == 15'h0) && (a_lanes_3[14 : 0] == 15'h0)));
  assign _zz_min_result_3_14 = ((! _zz_min_result_3) && (! _zz_min_result_3_1));
  assign _zz_min_result_3_15 = (_zz_min_result_3_3 < _zz_min_result_3_2);
  assign _zz_max_result_4_4 = a_lanes_4[14 : 10];
  assign _zz_max_result_4_5 = 5'h1f;
  assign _zz_max_result_4_6 = a_lanes_4[9 : 0];
  assign _zz_max_result_4_7 = 10'h0;
  assign _zz_max_result_4_8 = b_lanes_4[14 : 10];
  assign _zz_max_result_4_9 = 5'h1f;
  assign _zz_max_result_4_10 = b_lanes_4[9 : 0];
  assign _zz_max_result_4_11 = 10'h0;
  assign _zz_max_result_4_12 = ((! _zz_max_result_4) && _zz_max_result_4_1);
  assign _zz_max_result_4_13 = (! ((a_lanes_4[14 : 0] == 15'h0) && (b_lanes_4[14 : 0] == 15'h0)));
  assign _zz_max_result_4_14 = ((! _zz_max_result_4) && (! _zz_max_result_4_1));
  assign _zz_max_result_4_15 = (_zz_max_result_4_3 < _zz_max_result_4_2);
  assign _zz_min_result_4_4 = b_lanes_4[14 : 10];
  assign _zz_min_result_4_5 = 5'h1f;
  assign _zz_min_result_4_6 = b_lanes_4[9 : 0];
  assign _zz_min_result_4_7 = 10'h0;
  assign _zz_min_result_4_8 = a_lanes_4[14 : 10];
  assign _zz_min_result_4_9 = 5'h1f;
  assign _zz_min_result_4_10 = a_lanes_4[9 : 0];
  assign _zz_min_result_4_11 = 10'h0;
  assign _zz_min_result_4_12 = ((! _zz_min_result_4) && _zz_min_result_4_1);
  assign _zz_min_result_4_13 = (! ((b_lanes_4[14 : 0] == 15'h0) && (a_lanes_4[14 : 0] == 15'h0)));
  assign _zz_min_result_4_14 = ((! _zz_min_result_4) && (! _zz_min_result_4_1));
  assign _zz_min_result_4_15 = (_zz_min_result_4_3 < _zz_min_result_4_2);
  assign _zz_max_result_5_4 = a_lanes_5[14 : 10];
  assign _zz_max_result_5_5 = 5'h1f;
  assign _zz_max_result_5_6 = a_lanes_5[9 : 0];
  assign _zz_max_result_5_7 = 10'h0;
  assign _zz_max_result_5_8 = b_lanes_5[14 : 10];
  assign _zz_max_result_5_9 = 5'h1f;
  assign _zz_max_result_5_10 = b_lanes_5[9 : 0];
  assign _zz_max_result_5_11 = 10'h0;
  assign _zz_max_result_5_12 = ((! _zz_max_result_5) && _zz_max_result_5_1);
  assign _zz_max_result_5_13 = (! ((a_lanes_5[14 : 0] == 15'h0) && (b_lanes_5[14 : 0] == 15'h0)));
  assign _zz_max_result_5_14 = ((! _zz_max_result_5) && (! _zz_max_result_5_1));
  assign _zz_max_result_5_15 = (_zz_max_result_5_3 < _zz_max_result_5_2);
  assign _zz_min_result_5_4 = b_lanes_5[14 : 10];
  assign _zz_min_result_5_5 = 5'h1f;
  assign _zz_min_result_5_6 = b_lanes_5[9 : 0];
  assign _zz_min_result_5_7 = 10'h0;
  assign _zz_min_result_5_8 = a_lanes_5[14 : 10];
  assign _zz_min_result_5_9 = 5'h1f;
  assign _zz_min_result_5_10 = a_lanes_5[9 : 0];
  assign _zz_min_result_5_11 = 10'h0;
  assign _zz_min_result_5_12 = ((! _zz_min_result_5) && _zz_min_result_5_1);
  assign _zz_min_result_5_13 = (! ((b_lanes_5[14 : 0] == 15'h0) && (a_lanes_5[14 : 0] == 15'h0)));
  assign _zz_min_result_5_14 = ((! _zz_min_result_5) && (! _zz_min_result_5_1));
  assign _zz_min_result_5_15 = (_zz_min_result_5_3 < _zz_min_result_5_2);
  assign _zz_max_result_6_4 = a_lanes_6[14 : 10];
  assign _zz_max_result_6_5 = 5'h1f;
  assign _zz_max_result_6_6 = a_lanes_6[9 : 0];
  assign _zz_max_result_6_7 = 10'h0;
  assign _zz_max_result_6_8 = b_lanes_6[14 : 10];
  assign _zz_max_result_6_9 = 5'h1f;
  assign _zz_max_result_6_10 = b_lanes_6[9 : 0];
  assign _zz_max_result_6_11 = 10'h0;
  assign _zz_max_result_6_12 = ((! _zz_max_result_6) && _zz_max_result_6_1);
  assign _zz_max_result_6_13 = (! ((a_lanes_6[14 : 0] == 15'h0) && (b_lanes_6[14 : 0] == 15'h0)));
  assign _zz_max_result_6_14 = ((! _zz_max_result_6) && (! _zz_max_result_6_1));
  assign _zz_max_result_6_15 = (_zz_max_result_6_3 < _zz_max_result_6_2);
  assign _zz_min_result_6_4 = b_lanes_6[14 : 10];
  assign _zz_min_result_6_5 = 5'h1f;
  assign _zz_min_result_6_6 = b_lanes_6[9 : 0];
  assign _zz_min_result_6_7 = 10'h0;
  assign _zz_min_result_6_8 = a_lanes_6[14 : 10];
  assign _zz_min_result_6_9 = 5'h1f;
  assign _zz_min_result_6_10 = a_lanes_6[9 : 0];
  assign _zz_min_result_6_11 = 10'h0;
  assign _zz_min_result_6_12 = ((! _zz_min_result_6) && _zz_min_result_6_1);
  assign _zz_min_result_6_13 = (! ((b_lanes_6[14 : 0] == 15'h0) && (a_lanes_6[14 : 0] == 15'h0)));
  assign _zz_min_result_6_14 = ((! _zz_min_result_6) && (! _zz_min_result_6_1));
  assign _zz_min_result_6_15 = (_zz_min_result_6_3 < _zz_min_result_6_2);
  assign _zz_max_result_7_4 = a_lanes_7[14 : 10];
  assign _zz_max_result_7_5 = 5'h1f;
  assign _zz_max_result_7_6 = a_lanes_7[9 : 0];
  assign _zz_max_result_7_7 = 10'h0;
  assign _zz_max_result_7_8 = b_lanes_7[14 : 10];
  assign _zz_max_result_7_9 = 5'h1f;
  assign _zz_max_result_7_10 = b_lanes_7[9 : 0];
  assign _zz_max_result_7_11 = 10'h0;
  assign _zz_max_result_7_12 = ((! _zz_max_result_7) && _zz_max_result_7_1);
  assign _zz_max_result_7_13 = (! ((a_lanes_7[14 : 0] == 15'h0) && (b_lanes_7[14 : 0] == 15'h0)));
  assign _zz_max_result_7_14 = ((! _zz_max_result_7) && (! _zz_max_result_7_1));
  assign _zz_max_result_7_15 = (_zz_max_result_7_3 < _zz_max_result_7_2);
  assign _zz_min_result_7_4 = b_lanes_7[14 : 10];
  assign _zz_min_result_7_5 = 5'h1f;
  assign _zz_min_result_7_6 = b_lanes_7[9 : 0];
  assign _zz_min_result_7_7 = 10'h0;
  assign _zz_min_result_7_8 = a_lanes_7[14 : 10];
  assign _zz_min_result_7_9 = 5'h1f;
  assign _zz_min_result_7_10 = a_lanes_7[9 : 0];
  assign _zz_min_result_7_11 = 10'h0;
  assign _zz_min_result_7_12 = ((! _zz_min_result_7) && _zz_min_result_7_1);
  assign _zz_min_result_7_13 = (! ((b_lanes_7[14 : 0] == 15'h0) && (a_lanes_7[14 : 0] == 15'h0)));
  assign _zz_min_result_7_14 = ((! _zz_min_result_7) && (! _zz_min_result_7_1));
  assign _zz_min_result_7_15 = (_zz_min_result_7_3 < _zz_min_result_7_2);
  assign _zz_io_result_24 = {(laneMaskReg[7] ? _zz_io_result_21 : 16'h0),(laneMaskReg[6] ? _zz_io_result_18 : 16'h0)};
  assign _zz_io_result_25 = (laneMaskReg[5] ? _zz_io_result_15 : 16'h0);
  assign _zz_io_result_26 = laneMaskReg[4];
  assign _zz_io_result_27 = 16'h0;
  assign _zz_io_result_28 = (laneMaskReg[7] ? s1_result_7 : 16'h0);
  assign _zz_io_result_29 = (laneMaskReg[6] ? s1_result_6 : 16'h0);
  assign _zz_io_result_30 = laneMaskReg[5];
  assign _zz_io_result_31 = 16'h0;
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
  always @(*) begin
    if(inputFp32Reg) begin
      a_fp32_0 = inputAReg[31 : 0];
    end else begin
      a_fp32_0 = {{_zz_a_fp32_0[15],_zz_a_fp32_0_1},{_zz_a_fp32_0[9 : 0],13'h0}};
    end
  end

  always @(*) begin
    if(inputFp32Reg) begin
      b_fp32_0 = inputBReg[31 : 0];
    end else begin
      b_fp32_0 = {{_zz_b_fp32_0[15],_zz_b_fp32_0_1},{_zz_b_fp32_0[9 : 0],13'h0}};
    end
  end

  assign _zz_a_fp32_0 = (((a_lanes_0[14 : 10] == 5'h0) && (a_lanes_0[9 : 0] != 10'h0)) ? {a_lanes_0[15],15'h0} : a_lanes_0);
  assign _zz_when_Fp16Ops_l473 = _zz_a_fp32_0[14 : 10];
  assign when_Fp16Ops_l473 = (_zz_when_Fp16Ops_l473 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473) begin
      _zz_a_fp32_0_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475) begin
        _zz_a_fp32_0_1 = 8'hff;
      end else begin
        _zz_a_fp32_0_1 = (_zz__zz_a_fp32_0_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475 = (_zz_when_Fp16Ops_l473 == 5'h1f);
  assign _zz_b_fp32_0 = (((b_lanes_0[14 : 10] == 5'h0) && (b_lanes_0[9 : 0] != 10'h0)) ? {b_lanes_0[15],15'h0} : b_lanes_0);
  assign _zz_when_Fp16Ops_l473_1 = _zz_b_fp32_0[14 : 10];
  assign when_Fp16Ops_l473_1 = (_zz_when_Fp16Ops_l473_1 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_1) begin
      _zz_b_fp32_0_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_1) begin
        _zz_b_fp32_0_1 = 8'hff;
      end else begin
        _zz_b_fp32_0_1 = (_zz__zz_b_fp32_0_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_1 = (_zz_when_Fp16Ops_l473_1 == 5'h1f);
  always @(*) begin
    if(inputFp32Reg) begin
      a_fp32_1 = inputAReg[63 : 32];
    end else begin
      a_fp32_1 = {{_zz_a_fp32_1[15],_zz_a_fp32_1_1},{_zz_a_fp32_1[9 : 0],13'h0}};
    end
  end

  always @(*) begin
    if(inputFp32Reg) begin
      b_fp32_1 = inputBReg[63 : 32];
    end else begin
      b_fp32_1 = {{_zz_b_fp32_1[15],_zz_b_fp32_1_1},{_zz_b_fp32_1[9 : 0],13'h0}};
    end
  end

  assign _zz_a_fp32_1 = (((a_lanes_1[14 : 10] == 5'h0) && (a_lanes_1[9 : 0] != 10'h0)) ? {a_lanes_1[15],15'h0} : a_lanes_1);
  assign _zz_when_Fp16Ops_l473_2 = _zz_a_fp32_1[14 : 10];
  assign when_Fp16Ops_l473_2 = (_zz_when_Fp16Ops_l473_2 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_2) begin
      _zz_a_fp32_1_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_2) begin
        _zz_a_fp32_1_1 = 8'hff;
      end else begin
        _zz_a_fp32_1_1 = (_zz__zz_a_fp32_1_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_2 = (_zz_when_Fp16Ops_l473_2 == 5'h1f);
  assign _zz_b_fp32_1 = (((b_lanes_1[14 : 10] == 5'h0) && (b_lanes_1[9 : 0] != 10'h0)) ? {b_lanes_1[15],15'h0} : b_lanes_1);
  assign _zz_when_Fp16Ops_l473_3 = _zz_b_fp32_1[14 : 10];
  assign when_Fp16Ops_l473_3 = (_zz_when_Fp16Ops_l473_3 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_3) begin
      _zz_b_fp32_1_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_3) begin
        _zz_b_fp32_1_1 = 8'hff;
      end else begin
        _zz_b_fp32_1_1 = (_zz__zz_b_fp32_1_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_3 = (_zz_when_Fp16Ops_l473_3 == 5'h1f);
  always @(*) begin
    if(inputFp32Reg) begin
      a_fp32_2 = inputAReg[95 : 64];
    end else begin
      a_fp32_2 = {{_zz_a_fp32_2[15],_zz_a_fp32_2_1},{_zz_a_fp32_2[9 : 0],13'h0}};
    end
  end

  always @(*) begin
    if(inputFp32Reg) begin
      b_fp32_2 = inputBReg[95 : 64];
    end else begin
      b_fp32_2 = {{_zz_b_fp32_2[15],_zz_b_fp32_2_1},{_zz_b_fp32_2[9 : 0],13'h0}};
    end
  end

  assign _zz_a_fp32_2 = (((a_lanes_2[14 : 10] == 5'h0) && (a_lanes_2[9 : 0] != 10'h0)) ? {a_lanes_2[15],15'h0} : a_lanes_2);
  assign _zz_when_Fp16Ops_l473_4 = _zz_a_fp32_2[14 : 10];
  assign when_Fp16Ops_l473_4 = (_zz_when_Fp16Ops_l473_4 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_4) begin
      _zz_a_fp32_2_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_4) begin
        _zz_a_fp32_2_1 = 8'hff;
      end else begin
        _zz_a_fp32_2_1 = (_zz__zz_a_fp32_2_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_4 = (_zz_when_Fp16Ops_l473_4 == 5'h1f);
  assign _zz_b_fp32_2 = (((b_lanes_2[14 : 10] == 5'h0) && (b_lanes_2[9 : 0] != 10'h0)) ? {b_lanes_2[15],15'h0} : b_lanes_2);
  assign _zz_when_Fp16Ops_l473_5 = _zz_b_fp32_2[14 : 10];
  assign when_Fp16Ops_l473_5 = (_zz_when_Fp16Ops_l473_5 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_5) begin
      _zz_b_fp32_2_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_5) begin
        _zz_b_fp32_2_1 = 8'hff;
      end else begin
        _zz_b_fp32_2_1 = (_zz__zz_b_fp32_2_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_5 = (_zz_when_Fp16Ops_l473_5 == 5'h1f);
  always @(*) begin
    if(inputFp32Reg) begin
      a_fp32_3 = inputAReg[127 : 96];
    end else begin
      a_fp32_3 = {{_zz_a_fp32_3[15],_zz_a_fp32_3_1},{_zz_a_fp32_3[9 : 0],13'h0}};
    end
  end

  always @(*) begin
    if(inputFp32Reg) begin
      b_fp32_3 = inputBReg[127 : 96];
    end else begin
      b_fp32_3 = {{_zz_b_fp32_3[15],_zz_b_fp32_3_1},{_zz_b_fp32_3[9 : 0],13'h0}};
    end
  end

  assign _zz_a_fp32_3 = (((a_lanes_3[14 : 10] == 5'h0) && (a_lanes_3[9 : 0] != 10'h0)) ? {a_lanes_3[15],15'h0} : a_lanes_3);
  assign _zz_when_Fp16Ops_l473_6 = _zz_a_fp32_3[14 : 10];
  assign when_Fp16Ops_l473_6 = (_zz_when_Fp16Ops_l473_6 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_6) begin
      _zz_a_fp32_3_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_6) begin
        _zz_a_fp32_3_1 = 8'hff;
      end else begin
        _zz_a_fp32_3_1 = (_zz__zz_a_fp32_3_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_6 = (_zz_when_Fp16Ops_l473_6 == 5'h1f);
  assign _zz_b_fp32_3 = (((b_lanes_3[14 : 10] == 5'h0) && (b_lanes_3[9 : 0] != 10'h0)) ? {b_lanes_3[15],15'h0} : b_lanes_3);
  assign _zz_when_Fp16Ops_l473_7 = _zz_b_fp32_3[14 : 10];
  assign when_Fp16Ops_l473_7 = (_zz_when_Fp16Ops_l473_7 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_7) begin
      _zz_b_fp32_3_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_7) begin
        _zz_b_fp32_3_1 = 8'hff;
      end else begin
        _zz_b_fp32_3_1 = (_zz__zz_b_fp32_3_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_7 = (_zz_when_Fp16Ops_l473_7 == 5'h1f);
  always @(*) begin
    if(inputFp32Reg) begin
      a_fp32_4 = inputAHiReg[31 : 0];
    end else begin
      a_fp32_4 = {{_zz_a_fp32_4[15],_zz_a_fp32_4_1},{_zz_a_fp32_4[9 : 0],13'h0}};
    end
  end

  always @(*) begin
    if(inputFp32Reg) begin
      b_fp32_4 = inputBHiReg[31 : 0];
    end else begin
      b_fp32_4 = {{_zz_b_fp32_4[15],_zz_b_fp32_4_1},{_zz_b_fp32_4[9 : 0],13'h0}};
    end
  end

  assign _zz_a_fp32_4 = (((a_lanes_4[14 : 10] == 5'h0) && (a_lanes_4[9 : 0] != 10'h0)) ? {a_lanes_4[15],15'h0} : a_lanes_4);
  assign _zz_when_Fp16Ops_l473_8 = _zz_a_fp32_4[14 : 10];
  assign when_Fp16Ops_l473_8 = (_zz_when_Fp16Ops_l473_8 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_8) begin
      _zz_a_fp32_4_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_8) begin
        _zz_a_fp32_4_1 = 8'hff;
      end else begin
        _zz_a_fp32_4_1 = (_zz__zz_a_fp32_4_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_8 = (_zz_when_Fp16Ops_l473_8 == 5'h1f);
  assign _zz_b_fp32_4 = (((b_lanes_4[14 : 10] == 5'h0) && (b_lanes_4[9 : 0] != 10'h0)) ? {b_lanes_4[15],15'h0} : b_lanes_4);
  assign _zz_when_Fp16Ops_l473_9 = _zz_b_fp32_4[14 : 10];
  assign when_Fp16Ops_l473_9 = (_zz_when_Fp16Ops_l473_9 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_9) begin
      _zz_b_fp32_4_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_9) begin
        _zz_b_fp32_4_1 = 8'hff;
      end else begin
        _zz_b_fp32_4_1 = (_zz__zz_b_fp32_4_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_9 = (_zz_when_Fp16Ops_l473_9 == 5'h1f);
  always @(*) begin
    if(inputFp32Reg) begin
      a_fp32_5 = inputAHiReg[63 : 32];
    end else begin
      a_fp32_5 = {{_zz_a_fp32_5[15],_zz_a_fp32_5_1},{_zz_a_fp32_5[9 : 0],13'h0}};
    end
  end

  always @(*) begin
    if(inputFp32Reg) begin
      b_fp32_5 = inputBHiReg[63 : 32];
    end else begin
      b_fp32_5 = {{_zz_b_fp32_5[15],_zz_b_fp32_5_1},{_zz_b_fp32_5[9 : 0],13'h0}};
    end
  end

  assign _zz_a_fp32_5 = (((a_lanes_5[14 : 10] == 5'h0) && (a_lanes_5[9 : 0] != 10'h0)) ? {a_lanes_5[15],15'h0} : a_lanes_5);
  assign _zz_when_Fp16Ops_l473_10 = _zz_a_fp32_5[14 : 10];
  assign when_Fp16Ops_l473_10 = (_zz_when_Fp16Ops_l473_10 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_10) begin
      _zz_a_fp32_5_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_10) begin
        _zz_a_fp32_5_1 = 8'hff;
      end else begin
        _zz_a_fp32_5_1 = (_zz__zz_a_fp32_5_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_10 = (_zz_when_Fp16Ops_l473_10 == 5'h1f);
  assign _zz_b_fp32_5 = (((b_lanes_5[14 : 10] == 5'h0) && (b_lanes_5[9 : 0] != 10'h0)) ? {b_lanes_5[15],15'h0} : b_lanes_5);
  assign _zz_when_Fp16Ops_l473_11 = _zz_b_fp32_5[14 : 10];
  assign when_Fp16Ops_l473_11 = (_zz_when_Fp16Ops_l473_11 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_11) begin
      _zz_b_fp32_5_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_11) begin
        _zz_b_fp32_5_1 = 8'hff;
      end else begin
        _zz_b_fp32_5_1 = (_zz__zz_b_fp32_5_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_11 = (_zz_when_Fp16Ops_l473_11 == 5'h1f);
  always @(*) begin
    if(inputFp32Reg) begin
      a_fp32_6 = inputAHiReg[95 : 64];
    end else begin
      a_fp32_6 = {{_zz_a_fp32_6[15],_zz_a_fp32_6_1},{_zz_a_fp32_6[9 : 0],13'h0}};
    end
  end

  always @(*) begin
    if(inputFp32Reg) begin
      b_fp32_6 = inputBHiReg[95 : 64];
    end else begin
      b_fp32_6 = {{_zz_b_fp32_6[15],_zz_b_fp32_6_1},{_zz_b_fp32_6[9 : 0],13'h0}};
    end
  end

  assign _zz_a_fp32_6 = (((a_lanes_6[14 : 10] == 5'h0) && (a_lanes_6[9 : 0] != 10'h0)) ? {a_lanes_6[15],15'h0} : a_lanes_6);
  assign _zz_when_Fp16Ops_l473_12 = _zz_a_fp32_6[14 : 10];
  assign when_Fp16Ops_l473_12 = (_zz_when_Fp16Ops_l473_12 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_12) begin
      _zz_a_fp32_6_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_12) begin
        _zz_a_fp32_6_1 = 8'hff;
      end else begin
        _zz_a_fp32_6_1 = (_zz__zz_a_fp32_6_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_12 = (_zz_when_Fp16Ops_l473_12 == 5'h1f);
  assign _zz_b_fp32_6 = (((b_lanes_6[14 : 10] == 5'h0) && (b_lanes_6[9 : 0] != 10'h0)) ? {b_lanes_6[15],15'h0} : b_lanes_6);
  assign _zz_when_Fp16Ops_l473_13 = _zz_b_fp32_6[14 : 10];
  assign when_Fp16Ops_l473_13 = (_zz_when_Fp16Ops_l473_13 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_13) begin
      _zz_b_fp32_6_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_13) begin
        _zz_b_fp32_6_1 = 8'hff;
      end else begin
        _zz_b_fp32_6_1 = (_zz__zz_b_fp32_6_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_13 = (_zz_when_Fp16Ops_l473_13 == 5'h1f);
  always @(*) begin
    if(inputFp32Reg) begin
      a_fp32_7 = inputAHiReg[127 : 96];
    end else begin
      a_fp32_7 = {{_zz_a_fp32_7[15],_zz_a_fp32_7_1},{_zz_a_fp32_7[9 : 0],13'h0}};
    end
  end

  always @(*) begin
    if(inputFp32Reg) begin
      b_fp32_7 = inputBHiReg[127 : 96];
    end else begin
      b_fp32_7 = {{_zz_b_fp32_7[15],_zz_b_fp32_7_1},{_zz_b_fp32_7[9 : 0],13'h0}};
    end
  end

  assign _zz_a_fp32_7 = (((a_lanes_7[14 : 10] == 5'h0) && (a_lanes_7[9 : 0] != 10'h0)) ? {a_lanes_7[15],15'h0} : a_lanes_7);
  assign _zz_when_Fp16Ops_l473_14 = _zz_a_fp32_7[14 : 10];
  assign when_Fp16Ops_l473_14 = (_zz_when_Fp16Ops_l473_14 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_14) begin
      _zz_a_fp32_7_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_14) begin
        _zz_a_fp32_7_1 = 8'hff;
      end else begin
        _zz_a_fp32_7_1 = (_zz__zz_a_fp32_7_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_14 = (_zz_when_Fp16Ops_l473_14 == 5'h1f);
  assign _zz_b_fp32_7 = (((b_lanes_7[14 : 10] == 5'h0) && (b_lanes_7[9 : 0] != 10'h0)) ? {b_lanes_7[15],15'h0} : b_lanes_7);
  assign _zz_when_Fp16Ops_l473_15 = _zz_b_fp32_7[14 : 10];
  assign when_Fp16Ops_l473_15 = (_zz_when_Fp16Ops_l473_15 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_15) begin
      _zz_b_fp32_7_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_15) begin
        _zz_b_fp32_7_1 = 8'hff;
      end else begin
        _zz_b_fp32_7_1 = (_zz__zz_b_fp32_7_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_15 = (_zz_when_Fp16Ops_l473_15 == 5'h1f);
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
  assign _zz_when_VecAlu_l147 = b_lanes_0[14 : 0];
  assign when_VecAlu_l145 = ((b_lanes_0[14 : 10] == 5'h1f) && (b_lanes_0[9 : 0] != 10'h0));
  always @(*) begin
    if(when_VecAlu_l145) begin
      _zz_b_indices_0 = 3'b000;
    end else begin
      if(when_VecAlu_l147) begin
        _zz_b_indices_0 = 3'b000;
      end else begin
        if(when_VecAlu_l148) begin
          _zz_b_indices_0 = 3'b001;
        end else begin
          if(when_VecAlu_l149) begin
            _zz_b_indices_0 = 3'b010;
          end else begin
            if(when_VecAlu_l150) begin
              _zz_b_indices_0 = 3'b011;
            end else begin
              if(when_VecAlu_l151) begin
                _zz_b_indices_0 = 3'b100;
              end else begin
                if(when_VecAlu_l152) begin
                  _zz_b_indices_0 = 3'b101;
                end else begin
                  if(when_VecAlu_l153) begin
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

  assign when_VecAlu_l147 = (_zz_when_VecAlu_l147 < 15'h3c00);
  assign when_VecAlu_l148 = (_zz_when_VecAlu_l147 < 15'h4000);
  assign when_VecAlu_l149 = (_zz_when_VecAlu_l147 < 15'h4200);
  assign when_VecAlu_l150 = (_zz_when_VecAlu_l147 < 15'h4400);
  assign when_VecAlu_l151 = (_zz_when_VecAlu_l147 < 15'h4500);
  assign when_VecAlu_l152 = (_zz_when_VecAlu_l147 < 15'h4600);
  assign when_VecAlu_l153 = (_zz_when_VecAlu_l147 < 15'h4700);
  assign b_indices_0 = _zz_b_indices_0;
  assign _zz_when_VecAlu_l147_1 = b_lanes_1[14 : 0];
  assign when_VecAlu_l145_1 = ((b_lanes_1[14 : 10] == 5'h1f) && (b_lanes_1[9 : 0] != 10'h0));
  always @(*) begin
    if(when_VecAlu_l145_1) begin
      _zz_b_indices_1 = 3'b000;
    end else begin
      if(when_VecAlu_l147_1) begin
        _zz_b_indices_1 = 3'b000;
      end else begin
        if(when_VecAlu_l148_1) begin
          _zz_b_indices_1 = 3'b001;
        end else begin
          if(when_VecAlu_l149_1) begin
            _zz_b_indices_1 = 3'b010;
          end else begin
            if(when_VecAlu_l150_1) begin
              _zz_b_indices_1 = 3'b011;
            end else begin
              if(when_VecAlu_l151_1) begin
                _zz_b_indices_1 = 3'b100;
              end else begin
                if(when_VecAlu_l152_1) begin
                  _zz_b_indices_1 = 3'b101;
                end else begin
                  if(when_VecAlu_l153_1) begin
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

  assign when_VecAlu_l147_1 = (_zz_when_VecAlu_l147_1 < 15'h3c00);
  assign when_VecAlu_l148_1 = (_zz_when_VecAlu_l147_1 < 15'h4000);
  assign when_VecAlu_l149_1 = (_zz_when_VecAlu_l147_1 < 15'h4200);
  assign when_VecAlu_l150_1 = (_zz_when_VecAlu_l147_1 < 15'h4400);
  assign when_VecAlu_l151_1 = (_zz_when_VecAlu_l147_1 < 15'h4500);
  assign when_VecAlu_l152_1 = (_zz_when_VecAlu_l147_1 < 15'h4600);
  assign when_VecAlu_l153_1 = (_zz_when_VecAlu_l147_1 < 15'h4700);
  assign b_indices_1 = _zz_b_indices_1;
  assign _zz_when_VecAlu_l147_2 = b_lanes_2[14 : 0];
  assign when_VecAlu_l145_2 = ((b_lanes_2[14 : 10] == 5'h1f) && (b_lanes_2[9 : 0] != 10'h0));
  always @(*) begin
    if(when_VecAlu_l145_2) begin
      _zz_b_indices_2 = 3'b000;
    end else begin
      if(when_VecAlu_l147_2) begin
        _zz_b_indices_2 = 3'b000;
      end else begin
        if(when_VecAlu_l148_2) begin
          _zz_b_indices_2 = 3'b001;
        end else begin
          if(when_VecAlu_l149_2) begin
            _zz_b_indices_2 = 3'b010;
          end else begin
            if(when_VecAlu_l150_2) begin
              _zz_b_indices_2 = 3'b011;
            end else begin
              if(when_VecAlu_l151_2) begin
                _zz_b_indices_2 = 3'b100;
              end else begin
                if(when_VecAlu_l152_2) begin
                  _zz_b_indices_2 = 3'b101;
                end else begin
                  if(when_VecAlu_l153_2) begin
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

  assign when_VecAlu_l147_2 = (_zz_when_VecAlu_l147_2 < 15'h3c00);
  assign when_VecAlu_l148_2 = (_zz_when_VecAlu_l147_2 < 15'h4000);
  assign when_VecAlu_l149_2 = (_zz_when_VecAlu_l147_2 < 15'h4200);
  assign when_VecAlu_l150_2 = (_zz_when_VecAlu_l147_2 < 15'h4400);
  assign when_VecAlu_l151_2 = (_zz_when_VecAlu_l147_2 < 15'h4500);
  assign when_VecAlu_l152_2 = (_zz_when_VecAlu_l147_2 < 15'h4600);
  assign when_VecAlu_l153_2 = (_zz_when_VecAlu_l147_2 < 15'h4700);
  assign b_indices_2 = _zz_b_indices_2;
  assign _zz_when_VecAlu_l147_3 = b_lanes_3[14 : 0];
  assign when_VecAlu_l145_3 = ((b_lanes_3[14 : 10] == 5'h1f) && (b_lanes_3[9 : 0] != 10'h0));
  always @(*) begin
    if(when_VecAlu_l145_3) begin
      _zz_b_indices_3 = 3'b000;
    end else begin
      if(when_VecAlu_l147_3) begin
        _zz_b_indices_3 = 3'b000;
      end else begin
        if(when_VecAlu_l148_3) begin
          _zz_b_indices_3 = 3'b001;
        end else begin
          if(when_VecAlu_l149_3) begin
            _zz_b_indices_3 = 3'b010;
          end else begin
            if(when_VecAlu_l150_3) begin
              _zz_b_indices_3 = 3'b011;
            end else begin
              if(when_VecAlu_l151_3) begin
                _zz_b_indices_3 = 3'b100;
              end else begin
                if(when_VecAlu_l152_3) begin
                  _zz_b_indices_3 = 3'b101;
                end else begin
                  if(when_VecAlu_l153_3) begin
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

  assign when_VecAlu_l147_3 = (_zz_when_VecAlu_l147_3 < 15'h3c00);
  assign when_VecAlu_l148_3 = (_zz_when_VecAlu_l147_3 < 15'h4000);
  assign when_VecAlu_l149_3 = (_zz_when_VecAlu_l147_3 < 15'h4200);
  assign when_VecAlu_l150_3 = (_zz_when_VecAlu_l147_3 < 15'h4400);
  assign when_VecAlu_l151_3 = (_zz_when_VecAlu_l147_3 < 15'h4500);
  assign when_VecAlu_l152_3 = (_zz_when_VecAlu_l147_3 < 15'h4600);
  assign when_VecAlu_l153_3 = (_zz_when_VecAlu_l147_3 < 15'h4700);
  assign b_indices_3 = _zz_b_indices_3;
  assign _zz_when_VecAlu_l147_4 = b_lanes_4[14 : 0];
  assign when_VecAlu_l145_4 = ((b_lanes_4[14 : 10] == 5'h1f) && (b_lanes_4[9 : 0] != 10'h0));
  always @(*) begin
    if(when_VecAlu_l145_4) begin
      _zz_b_indices_4 = 3'b000;
    end else begin
      if(when_VecAlu_l147_4) begin
        _zz_b_indices_4 = 3'b000;
      end else begin
        if(when_VecAlu_l148_4) begin
          _zz_b_indices_4 = 3'b001;
        end else begin
          if(when_VecAlu_l149_4) begin
            _zz_b_indices_4 = 3'b010;
          end else begin
            if(when_VecAlu_l150_4) begin
              _zz_b_indices_4 = 3'b011;
            end else begin
              if(when_VecAlu_l151_4) begin
                _zz_b_indices_4 = 3'b100;
              end else begin
                if(when_VecAlu_l152_4) begin
                  _zz_b_indices_4 = 3'b101;
                end else begin
                  if(when_VecAlu_l153_4) begin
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

  assign when_VecAlu_l147_4 = (_zz_when_VecAlu_l147_4 < 15'h3c00);
  assign when_VecAlu_l148_4 = (_zz_when_VecAlu_l147_4 < 15'h4000);
  assign when_VecAlu_l149_4 = (_zz_when_VecAlu_l147_4 < 15'h4200);
  assign when_VecAlu_l150_4 = (_zz_when_VecAlu_l147_4 < 15'h4400);
  assign when_VecAlu_l151_4 = (_zz_when_VecAlu_l147_4 < 15'h4500);
  assign when_VecAlu_l152_4 = (_zz_when_VecAlu_l147_4 < 15'h4600);
  assign when_VecAlu_l153_4 = (_zz_when_VecAlu_l147_4 < 15'h4700);
  assign b_indices_4 = _zz_b_indices_4;
  assign _zz_when_VecAlu_l147_5 = b_lanes_5[14 : 0];
  assign when_VecAlu_l145_5 = ((b_lanes_5[14 : 10] == 5'h1f) && (b_lanes_5[9 : 0] != 10'h0));
  always @(*) begin
    if(when_VecAlu_l145_5) begin
      _zz_b_indices_5 = 3'b000;
    end else begin
      if(when_VecAlu_l147_5) begin
        _zz_b_indices_5 = 3'b000;
      end else begin
        if(when_VecAlu_l148_5) begin
          _zz_b_indices_5 = 3'b001;
        end else begin
          if(when_VecAlu_l149_5) begin
            _zz_b_indices_5 = 3'b010;
          end else begin
            if(when_VecAlu_l150_5) begin
              _zz_b_indices_5 = 3'b011;
            end else begin
              if(when_VecAlu_l151_5) begin
                _zz_b_indices_5 = 3'b100;
              end else begin
                if(when_VecAlu_l152_5) begin
                  _zz_b_indices_5 = 3'b101;
                end else begin
                  if(when_VecAlu_l153_5) begin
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

  assign when_VecAlu_l147_5 = (_zz_when_VecAlu_l147_5 < 15'h3c00);
  assign when_VecAlu_l148_5 = (_zz_when_VecAlu_l147_5 < 15'h4000);
  assign when_VecAlu_l149_5 = (_zz_when_VecAlu_l147_5 < 15'h4200);
  assign when_VecAlu_l150_5 = (_zz_when_VecAlu_l147_5 < 15'h4400);
  assign when_VecAlu_l151_5 = (_zz_when_VecAlu_l147_5 < 15'h4500);
  assign when_VecAlu_l152_5 = (_zz_when_VecAlu_l147_5 < 15'h4600);
  assign when_VecAlu_l153_5 = (_zz_when_VecAlu_l147_5 < 15'h4700);
  assign b_indices_5 = _zz_b_indices_5;
  assign _zz_when_VecAlu_l147_6 = b_lanes_6[14 : 0];
  assign when_VecAlu_l145_6 = ((b_lanes_6[14 : 10] == 5'h1f) && (b_lanes_6[9 : 0] != 10'h0));
  always @(*) begin
    if(when_VecAlu_l145_6) begin
      _zz_b_indices_6 = 3'b000;
    end else begin
      if(when_VecAlu_l147_6) begin
        _zz_b_indices_6 = 3'b000;
      end else begin
        if(when_VecAlu_l148_6) begin
          _zz_b_indices_6 = 3'b001;
        end else begin
          if(when_VecAlu_l149_6) begin
            _zz_b_indices_6 = 3'b010;
          end else begin
            if(when_VecAlu_l150_6) begin
              _zz_b_indices_6 = 3'b011;
            end else begin
              if(when_VecAlu_l151_6) begin
                _zz_b_indices_6 = 3'b100;
              end else begin
                if(when_VecAlu_l152_6) begin
                  _zz_b_indices_6 = 3'b101;
                end else begin
                  if(when_VecAlu_l153_6) begin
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

  assign when_VecAlu_l147_6 = (_zz_when_VecAlu_l147_6 < 15'h3c00);
  assign when_VecAlu_l148_6 = (_zz_when_VecAlu_l147_6 < 15'h4000);
  assign when_VecAlu_l149_6 = (_zz_when_VecAlu_l147_6 < 15'h4200);
  assign when_VecAlu_l150_6 = (_zz_when_VecAlu_l147_6 < 15'h4400);
  assign when_VecAlu_l151_6 = (_zz_when_VecAlu_l147_6 < 15'h4500);
  assign when_VecAlu_l152_6 = (_zz_when_VecAlu_l147_6 < 15'h4600);
  assign when_VecAlu_l153_6 = (_zz_when_VecAlu_l147_6 < 15'h4700);
  assign b_indices_6 = _zz_b_indices_6;
  assign _zz_when_VecAlu_l147_7 = b_lanes_7[14 : 0];
  assign when_VecAlu_l145_7 = ((b_lanes_7[14 : 10] == 5'h1f) && (b_lanes_7[9 : 0] != 10'h0));
  always @(*) begin
    if(when_VecAlu_l145_7) begin
      _zz_b_indices_7 = 3'b000;
    end else begin
      if(when_VecAlu_l147_7) begin
        _zz_b_indices_7 = 3'b000;
      end else begin
        if(when_VecAlu_l148_7) begin
          _zz_b_indices_7 = 3'b001;
        end else begin
          if(when_VecAlu_l149_7) begin
            _zz_b_indices_7 = 3'b010;
          end else begin
            if(when_VecAlu_l150_7) begin
              _zz_b_indices_7 = 3'b011;
            end else begin
              if(when_VecAlu_l151_7) begin
                _zz_b_indices_7 = 3'b100;
              end else begin
                if(when_VecAlu_l152_7) begin
                  _zz_b_indices_7 = 3'b101;
                end else begin
                  if(when_VecAlu_l153_7) begin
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

  assign when_VecAlu_l147_7 = (_zz_when_VecAlu_l147_7 < 15'h3c00);
  assign when_VecAlu_l148_7 = (_zz_when_VecAlu_l147_7 < 15'h4000);
  assign when_VecAlu_l149_7 = (_zz_when_VecAlu_l147_7 < 15'h4200);
  assign when_VecAlu_l150_7 = (_zz_when_VecAlu_l147_7 < 15'h4400);
  assign when_VecAlu_l151_7 = (_zz_when_VecAlu_l147_7 < 15'h4500);
  assign when_VecAlu_l152_7 = (_zz_when_VecAlu_l147_7 < 15'h4600);
  assign when_VecAlu_l153_7 = (_zz_when_VecAlu_l147_7 < 15'h4700);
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
    if(when_VecAlu_l178) begin
      scatter_result_0 = a_lanes_0;
    end
    if(when_VecAlu_l178_1) begin
      scatter_result_0 = a_lanes_1;
    end
    if(when_VecAlu_l178_2) begin
      scatter_result_0 = a_lanes_2;
    end
    if(when_VecAlu_l178_3) begin
      scatter_result_0 = a_lanes_3;
    end
    if(when_VecAlu_l178_4) begin
      scatter_result_0 = a_lanes_4;
    end
    if(when_VecAlu_l178_5) begin
      scatter_result_0 = a_lanes_5;
    end
    if(when_VecAlu_l178_6) begin
      scatter_result_0 = a_lanes_6;
    end
    if(when_VecAlu_l178_7) begin
      scatter_result_0 = a_lanes_7;
    end
  end

  assign when_VecAlu_l178 = (b_indices_0 == 3'b000);
  assign when_VecAlu_l178_1 = (b_indices_1 == 3'b000);
  assign when_VecAlu_l178_2 = (b_indices_2 == 3'b000);
  assign when_VecAlu_l178_3 = (b_indices_3 == 3'b000);
  assign when_VecAlu_l178_4 = (b_indices_4 == 3'b000);
  assign when_VecAlu_l178_5 = (b_indices_5 == 3'b000);
  assign when_VecAlu_l178_6 = (b_indices_6 == 3'b000);
  assign when_VecAlu_l178_7 = (b_indices_7 == 3'b000);
  always @(*) begin
    scatter_result_1 = 16'h0;
    if(when_VecAlu_l178_8) begin
      scatter_result_1 = a_lanes_0;
    end
    if(when_VecAlu_l178_9) begin
      scatter_result_1 = a_lanes_1;
    end
    if(when_VecAlu_l178_10) begin
      scatter_result_1 = a_lanes_2;
    end
    if(when_VecAlu_l178_11) begin
      scatter_result_1 = a_lanes_3;
    end
    if(when_VecAlu_l178_12) begin
      scatter_result_1 = a_lanes_4;
    end
    if(when_VecAlu_l178_13) begin
      scatter_result_1 = a_lanes_5;
    end
    if(when_VecAlu_l178_14) begin
      scatter_result_1 = a_lanes_6;
    end
    if(when_VecAlu_l178_15) begin
      scatter_result_1 = a_lanes_7;
    end
  end

  assign when_VecAlu_l178_8 = (b_indices_0 == 3'b001);
  assign when_VecAlu_l178_9 = (b_indices_1 == 3'b001);
  assign when_VecAlu_l178_10 = (b_indices_2 == 3'b001);
  assign when_VecAlu_l178_11 = (b_indices_3 == 3'b001);
  assign when_VecAlu_l178_12 = (b_indices_4 == 3'b001);
  assign when_VecAlu_l178_13 = (b_indices_5 == 3'b001);
  assign when_VecAlu_l178_14 = (b_indices_6 == 3'b001);
  assign when_VecAlu_l178_15 = (b_indices_7 == 3'b001);
  always @(*) begin
    scatter_result_2 = 16'h0;
    if(when_VecAlu_l178_16) begin
      scatter_result_2 = a_lanes_0;
    end
    if(when_VecAlu_l178_17) begin
      scatter_result_2 = a_lanes_1;
    end
    if(when_VecAlu_l178_18) begin
      scatter_result_2 = a_lanes_2;
    end
    if(when_VecAlu_l178_19) begin
      scatter_result_2 = a_lanes_3;
    end
    if(when_VecAlu_l178_20) begin
      scatter_result_2 = a_lanes_4;
    end
    if(when_VecAlu_l178_21) begin
      scatter_result_2 = a_lanes_5;
    end
    if(when_VecAlu_l178_22) begin
      scatter_result_2 = a_lanes_6;
    end
    if(when_VecAlu_l178_23) begin
      scatter_result_2 = a_lanes_7;
    end
  end

  assign when_VecAlu_l178_16 = (b_indices_0 == 3'b010);
  assign when_VecAlu_l178_17 = (b_indices_1 == 3'b010);
  assign when_VecAlu_l178_18 = (b_indices_2 == 3'b010);
  assign when_VecAlu_l178_19 = (b_indices_3 == 3'b010);
  assign when_VecAlu_l178_20 = (b_indices_4 == 3'b010);
  assign when_VecAlu_l178_21 = (b_indices_5 == 3'b010);
  assign when_VecAlu_l178_22 = (b_indices_6 == 3'b010);
  assign when_VecAlu_l178_23 = (b_indices_7 == 3'b010);
  always @(*) begin
    scatter_result_3 = 16'h0;
    if(when_VecAlu_l178_24) begin
      scatter_result_3 = a_lanes_0;
    end
    if(when_VecAlu_l178_25) begin
      scatter_result_3 = a_lanes_1;
    end
    if(when_VecAlu_l178_26) begin
      scatter_result_3 = a_lanes_2;
    end
    if(when_VecAlu_l178_27) begin
      scatter_result_3 = a_lanes_3;
    end
    if(when_VecAlu_l178_28) begin
      scatter_result_3 = a_lanes_4;
    end
    if(when_VecAlu_l178_29) begin
      scatter_result_3 = a_lanes_5;
    end
    if(when_VecAlu_l178_30) begin
      scatter_result_3 = a_lanes_6;
    end
    if(when_VecAlu_l178_31) begin
      scatter_result_3 = a_lanes_7;
    end
  end

  assign when_VecAlu_l178_24 = (b_indices_0 == 3'b011);
  assign when_VecAlu_l178_25 = (b_indices_1 == 3'b011);
  assign when_VecAlu_l178_26 = (b_indices_2 == 3'b011);
  assign when_VecAlu_l178_27 = (b_indices_3 == 3'b011);
  assign when_VecAlu_l178_28 = (b_indices_4 == 3'b011);
  assign when_VecAlu_l178_29 = (b_indices_5 == 3'b011);
  assign when_VecAlu_l178_30 = (b_indices_6 == 3'b011);
  assign when_VecAlu_l178_31 = (b_indices_7 == 3'b011);
  always @(*) begin
    scatter_result_4 = 16'h0;
    if(when_VecAlu_l178_32) begin
      scatter_result_4 = a_lanes_0;
    end
    if(when_VecAlu_l178_33) begin
      scatter_result_4 = a_lanes_1;
    end
    if(when_VecAlu_l178_34) begin
      scatter_result_4 = a_lanes_2;
    end
    if(when_VecAlu_l178_35) begin
      scatter_result_4 = a_lanes_3;
    end
    if(when_VecAlu_l178_36) begin
      scatter_result_4 = a_lanes_4;
    end
    if(when_VecAlu_l178_37) begin
      scatter_result_4 = a_lanes_5;
    end
    if(when_VecAlu_l178_38) begin
      scatter_result_4 = a_lanes_6;
    end
    if(when_VecAlu_l178_39) begin
      scatter_result_4 = a_lanes_7;
    end
  end

  assign when_VecAlu_l178_32 = (b_indices_0 == 3'b100);
  assign when_VecAlu_l178_33 = (b_indices_1 == 3'b100);
  assign when_VecAlu_l178_34 = (b_indices_2 == 3'b100);
  assign when_VecAlu_l178_35 = (b_indices_3 == 3'b100);
  assign when_VecAlu_l178_36 = (b_indices_4 == 3'b100);
  assign when_VecAlu_l178_37 = (b_indices_5 == 3'b100);
  assign when_VecAlu_l178_38 = (b_indices_6 == 3'b100);
  assign when_VecAlu_l178_39 = (b_indices_7 == 3'b100);
  always @(*) begin
    scatter_result_5 = 16'h0;
    if(when_VecAlu_l178_40) begin
      scatter_result_5 = a_lanes_0;
    end
    if(when_VecAlu_l178_41) begin
      scatter_result_5 = a_lanes_1;
    end
    if(when_VecAlu_l178_42) begin
      scatter_result_5 = a_lanes_2;
    end
    if(when_VecAlu_l178_43) begin
      scatter_result_5 = a_lanes_3;
    end
    if(when_VecAlu_l178_44) begin
      scatter_result_5 = a_lanes_4;
    end
    if(when_VecAlu_l178_45) begin
      scatter_result_5 = a_lanes_5;
    end
    if(when_VecAlu_l178_46) begin
      scatter_result_5 = a_lanes_6;
    end
    if(when_VecAlu_l178_47) begin
      scatter_result_5 = a_lanes_7;
    end
  end

  assign when_VecAlu_l178_40 = (b_indices_0 == 3'b101);
  assign when_VecAlu_l178_41 = (b_indices_1 == 3'b101);
  assign when_VecAlu_l178_42 = (b_indices_2 == 3'b101);
  assign when_VecAlu_l178_43 = (b_indices_3 == 3'b101);
  assign when_VecAlu_l178_44 = (b_indices_4 == 3'b101);
  assign when_VecAlu_l178_45 = (b_indices_5 == 3'b101);
  assign when_VecAlu_l178_46 = (b_indices_6 == 3'b101);
  assign when_VecAlu_l178_47 = (b_indices_7 == 3'b101);
  always @(*) begin
    scatter_result_6 = 16'h0;
    if(when_VecAlu_l178_48) begin
      scatter_result_6 = a_lanes_0;
    end
    if(when_VecAlu_l178_49) begin
      scatter_result_6 = a_lanes_1;
    end
    if(when_VecAlu_l178_50) begin
      scatter_result_6 = a_lanes_2;
    end
    if(when_VecAlu_l178_51) begin
      scatter_result_6 = a_lanes_3;
    end
    if(when_VecAlu_l178_52) begin
      scatter_result_6 = a_lanes_4;
    end
    if(when_VecAlu_l178_53) begin
      scatter_result_6 = a_lanes_5;
    end
    if(when_VecAlu_l178_54) begin
      scatter_result_6 = a_lanes_6;
    end
    if(when_VecAlu_l178_55) begin
      scatter_result_6 = a_lanes_7;
    end
  end

  assign when_VecAlu_l178_48 = (b_indices_0 == 3'b110);
  assign when_VecAlu_l178_49 = (b_indices_1 == 3'b110);
  assign when_VecAlu_l178_50 = (b_indices_2 == 3'b110);
  assign when_VecAlu_l178_51 = (b_indices_3 == 3'b110);
  assign when_VecAlu_l178_52 = (b_indices_4 == 3'b110);
  assign when_VecAlu_l178_53 = (b_indices_5 == 3'b110);
  assign when_VecAlu_l178_54 = (b_indices_6 == 3'b110);
  assign when_VecAlu_l178_55 = (b_indices_7 == 3'b110);
  always @(*) begin
    scatter_result_7 = 16'h0;
    if(when_VecAlu_l178_56) begin
      scatter_result_7 = a_lanes_0;
    end
    if(when_VecAlu_l178_57) begin
      scatter_result_7 = a_lanes_1;
    end
    if(when_VecAlu_l178_58) begin
      scatter_result_7 = a_lanes_2;
    end
    if(when_VecAlu_l178_59) begin
      scatter_result_7 = a_lanes_3;
    end
    if(when_VecAlu_l178_60) begin
      scatter_result_7 = a_lanes_4;
    end
    if(when_VecAlu_l178_61) begin
      scatter_result_7 = a_lanes_5;
    end
    if(when_VecAlu_l178_62) begin
      scatter_result_7 = a_lanes_6;
    end
    if(when_VecAlu_l178_63) begin
      scatter_result_7 = a_lanes_7;
    end
  end

  assign when_VecAlu_l178_56 = (b_indices_0 == 3'b111);
  assign when_VecAlu_l178_57 = (b_indices_1 == 3'b111);
  assign when_VecAlu_l178_58 = (b_indices_2 == 3'b111);
  assign when_VecAlu_l178_59 = (b_indices_3 == 3'b111);
  assign when_VecAlu_l178_60 = (b_indices_4 == 3'b111);
  assign when_VecAlu_l178_61 = (b_indices_5 == 3'b111);
  assign when_VecAlu_l178_62 = (b_indices_6 == 3'b111);
  assign when_VecAlu_l178_63 = (b_indices_7 == 3'b111);
  assign _zz_when_Fp16Ops_l80 = (((a_lanes_0[14 : 10] == 5'h0) && (a_lanes_0[9 : 0] != 10'h0)) ? {a_lanes_0[15],15'h0} : a_lanes_0);
  assign _zz_when_Fp16Ops_l80_1 = (((b_lanes_0[14 : 10] == 5'h0) && (b_lanes_0[9 : 0] != 10'h0)) ? {b_lanes_0[15],15'h0} : b_lanes_0);
  assign _zz_scale_result_0_1 = (_zz_when_Fp16Ops_l80[15] ^ _zz_when_Fp16Ops_l80_1[15]);
  assign _zz_when_Fp16Ops_l82 = (_zz_when_Fp16Ops_l80[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_1 = (_zz_when_Fp16Ops_l80_1[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_2 = ((_zz_when_Fp16Ops_l80[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_3 = ((_zz_when_Fp16Ops_l80_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80 = (((_zz_when_Fp16Ops_l80[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_1[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80) begin
      _zz_scale_result_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82) begin
        _zz_scale_result_0 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84) begin
          _zz_scale_result_0 = {{_zz_scale_result_0_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86) begin
            _zz_scale_result_0 = {_zz_scale_result_0_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132) begin
              _zz_scale_result_0 = {{_zz_scale_result_0_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134) begin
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

  assign _zz_when_Fp16Ops_l112 = ({1'b1,_zz_when_Fp16Ops_l80[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_1[9 : 0]});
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
      _zz_scale_result_0_2 = 10'h0;
    end else begin
      _zz_scale_result_0_2 = _zz_when_Fp16Ops_l125_2[9 : 0];
    end
  end

  assign when_Fp16Ops_l132 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132));
  assign when_Fp16Ops_l134 = ($signed(_zz_when_Fp16Ops_l132) <= $signed(8'h0));
  assign when_Fp16Ops_l82 = ((_zz_when_Fp16Ops_l82_2 && _zz_when_Fp16Ops_l82_1) || (_zz_when_Fp16Ops_l82 && _zz_when_Fp16Ops_l82_3));
  assign when_Fp16Ops_l84 = (_zz_when_Fp16Ops_l82_2 || _zz_when_Fp16Ops_l82_3);
  assign when_Fp16Ops_l86 = (_zz_when_Fp16Ops_l82 || _zz_when_Fp16Ops_l82_1);
  assign scale_result_0 = _zz_scale_result_0;
  assign _zz_when_Fp16Ops_l80_2 = (((a_lanes_1[14 : 10] == 5'h0) && (a_lanes_1[9 : 0] != 10'h0)) ? {a_lanes_1[15],15'h0} : a_lanes_1);
  assign _zz_when_Fp16Ops_l80_3 = (((b_lanes_0[14 : 10] == 5'h0) && (b_lanes_0[9 : 0] != 10'h0)) ? {b_lanes_0[15],15'h0} : b_lanes_0);
  assign _zz_scale_result_1_1 = (_zz_when_Fp16Ops_l80_2[15] ^ _zz_when_Fp16Ops_l80_3[15]);
  assign _zz_when_Fp16Ops_l82_4 = (_zz_when_Fp16Ops_l80_2[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_5 = (_zz_when_Fp16Ops_l80_3[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_6 = ((_zz_when_Fp16Ops_l80_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_2[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_7 = ((_zz_when_Fp16Ops_l80_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_1 = (((_zz_when_Fp16Ops_l80_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_2[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_3[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_1) begin
      _zz_scale_result_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_1) begin
        _zz_scale_result_1 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_1) begin
          _zz_scale_result_1 = {{_zz_scale_result_1_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_1) begin
            _zz_scale_result_1 = {_zz_scale_result_1_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_1) begin
              _zz_scale_result_1 = {{_zz_scale_result_1_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_1) begin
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

  assign _zz_when_Fp16Ops_l112_1 = ({1'b1,_zz_when_Fp16Ops_l80_2[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_3[9 : 0]});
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
      _zz_scale_result_1_2 = 10'h0;
    end else begin
      _zz_scale_result_1_2 = _zz_when_Fp16Ops_l125_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_1 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_1));
  assign when_Fp16Ops_l134_1 = ($signed(_zz_when_Fp16Ops_l132_1) <= $signed(8'h0));
  assign when_Fp16Ops_l82_1 = ((_zz_when_Fp16Ops_l82_6 && _zz_when_Fp16Ops_l82_5) || (_zz_when_Fp16Ops_l82_4 && _zz_when_Fp16Ops_l82_7));
  assign when_Fp16Ops_l84_1 = (_zz_when_Fp16Ops_l82_6 || _zz_when_Fp16Ops_l82_7);
  assign when_Fp16Ops_l86_1 = (_zz_when_Fp16Ops_l82_4 || _zz_when_Fp16Ops_l82_5);
  assign scale_result_1 = _zz_scale_result_1;
  assign _zz_when_Fp16Ops_l80_4 = (((a_lanes_2[14 : 10] == 5'h0) && (a_lanes_2[9 : 0] != 10'h0)) ? {a_lanes_2[15],15'h0} : a_lanes_2);
  assign _zz_when_Fp16Ops_l80_5 = (((b_lanes_0[14 : 10] == 5'h0) && (b_lanes_0[9 : 0] != 10'h0)) ? {b_lanes_0[15],15'h0} : b_lanes_0);
  assign _zz_scale_result_2_1 = (_zz_when_Fp16Ops_l80_4[15] ^ _zz_when_Fp16Ops_l80_5[15]);
  assign _zz_when_Fp16Ops_l82_8 = (_zz_when_Fp16Ops_l80_4[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_9 = (_zz_when_Fp16Ops_l80_5[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_10 = ((_zz_when_Fp16Ops_l80_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_4[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_11 = ((_zz_when_Fp16Ops_l80_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_2 = (((_zz_when_Fp16Ops_l80_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_4[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_5[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_2) begin
      _zz_scale_result_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_2) begin
        _zz_scale_result_2 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_2) begin
          _zz_scale_result_2 = {{_zz_scale_result_2_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_2) begin
            _zz_scale_result_2 = {_zz_scale_result_2_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_2) begin
              _zz_scale_result_2 = {{_zz_scale_result_2_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_2) begin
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

  assign _zz_when_Fp16Ops_l112_2 = ({1'b1,_zz_when_Fp16Ops_l80_4[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_5[9 : 0]});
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
      _zz_scale_result_2_2 = 10'h0;
    end else begin
      _zz_scale_result_2_2 = _zz_when_Fp16Ops_l125_8[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_2 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_2));
  assign when_Fp16Ops_l134_2 = ($signed(_zz_when_Fp16Ops_l132_2) <= $signed(8'h0));
  assign when_Fp16Ops_l82_2 = ((_zz_when_Fp16Ops_l82_10 && _zz_when_Fp16Ops_l82_9) || (_zz_when_Fp16Ops_l82_8 && _zz_when_Fp16Ops_l82_11));
  assign when_Fp16Ops_l84_2 = (_zz_when_Fp16Ops_l82_10 || _zz_when_Fp16Ops_l82_11);
  assign when_Fp16Ops_l86_2 = (_zz_when_Fp16Ops_l82_8 || _zz_when_Fp16Ops_l82_9);
  assign scale_result_2 = _zz_scale_result_2;
  assign _zz_when_Fp16Ops_l80_6 = (((a_lanes_3[14 : 10] == 5'h0) && (a_lanes_3[9 : 0] != 10'h0)) ? {a_lanes_3[15],15'h0} : a_lanes_3);
  assign _zz_when_Fp16Ops_l80_7 = (((b_lanes_0[14 : 10] == 5'h0) && (b_lanes_0[9 : 0] != 10'h0)) ? {b_lanes_0[15],15'h0} : b_lanes_0);
  assign _zz_scale_result_3_1 = (_zz_when_Fp16Ops_l80_6[15] ^ _zz_when_Fp16Ops_l80_7[15]);
  assign _zz_when_Fp16Ops_l82_12 = (_zz_when_Fp16Ops_l80_6[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_13 = (_zz_when_Fp16Ops_l80_7[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_14 = ((_zz_when_Fp16Ops_l80_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_6[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_15 = ((_zz_when_Fp16Ops_l80_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_3 = (((_zz_when_Fp16Ops_l80_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_6[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_7[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_3) begin
      _zz_scale_result_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_3) begin
        _zz_scale_result_3 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_3) begin
          _zz_scale_result_3 = {{_zz_scale_result_3_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_3) begin
            _zz_scale_result_3 = {_zz_scale_result_3_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_3) begin
              _zz_scale_result_3 = {{_zz_scale_result_3_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_3) begin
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

  assign _zz_when_Fp16Ops_l112_3 = ({1'b1,_zz_when_Fp16Ops_l80_6[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_7[9 : 0]});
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
      _zz_scale_result_3_2 = 10'h0;
    end else begin
      _zz_scale_result_3_2 = _zz_when_Fp16Ops_l125_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_3 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_3));
  assign when_Fp16Ops_l134_3 = ($signed(_zz_when_Fp16Ops_l132_3) <= $signed(8'h0));
  assign when_Fp16Ops_l82_3 = ((_zz_when_Fp16Ops_l82_14 && _zz_when_Fp16Ops_l82_13) || (_zz_when_Fp16Ops_l82_12 && _zz_when_Fp16Ops_l82_15));
  assign when_Fp16Ops_l84_3 = (_zz_when_Fp16Ops_l82_14 || _zz_when_Fp16Ops_l82_15);
  assign when_Fp16Ops_l86_3 = (_zz_when_Fp16Ops_l82_12 || _zz_when_Fp16Ops_l82_13);
  assign scale_result_3 = _zz_scale_result_3;
  assign _zz_when_Fp16Ops_l80_8 = (((a_lanes_4[14 : 10] == 5'h0) && (a_lanes_4[9 : 0] != 10'h0)) ? {a_lanes_4[15],15'h0} : a_lanes_4);
  assign _zz_when_Fp16Ops_l80_9 = (((b_lanes_0[14 : 10] == 5'h0) && (b_lanes_0[9 : 0] != 10'h0)) ? {b_lanes_0[15],15'h0} : b_lanes_0);
  assign _zz_scale_result_4_1 = (_zz_when_Fp16Ops_l80_8[15] ^ _zz_when_Fp16Ops_l80_9[15]);
  assign _zz_when_Fp16Ops_l82_16 = (_zz_when_Fp16Ops_l80_8[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_17 = (_zz_when_Fp16Ops_l80_9[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_18 = ((_zz_when_Fp16Ops_l80_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_8[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_19 = ((_zz_when_Fp16Ops_l80_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_9[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_4 = (((_zz_when_Fp16Ops_l80_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_8[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_9[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_4) begin
      _zz_scale_result_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_4) begin
        _zz_scale_result_4 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_4) begin
          _zz_scale_result_4 = {{_zz_scale_result_4_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_4) begin
            _zz_scale_result_4 = {_zz_scale_result_4_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_4) begin
              _zz_scale_result_4 = {{_zz_scale_result_4_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_4) begin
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

  assign _zz_when_Fp16Ops_l112_4 = ({1'b1,_zz_when_Fp16Ops_l80_8[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_9[9 : 0]});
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
      _zz_scale_result_4_2 = 10'h0;
    end else begin
      _zz_scale_result_4_2 = _zz_when_Fp16Ops_l125_14[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_4 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_4));
  assign when_Fp16Ops_l134_4 = ($signed(_zz_when_Fp16Ops_l132_4) <= $signed(8'h0));
  assign when_Fp16Ops_l82_4 = ((_zz_when_Fp16Ops_l82_18 && _zz_when_Fp16Ops_l82_17) || (_zz_when_Fp16Ops_l82_16 && _zz_when_Fp16Ops_l82_19));
  assign when_Fp16Ops_l84_4 = (_zz_when_Fp16Ops_l82_18 || _zz_when_Fp16Ops_l82_19);
  assign when_Fp16Ops_l86_4 = (_zz_when_Fp16Ops_l82_16 || _zz_when_Fp16Ops_l82_17);
  assign scale_result_4 = _zz_scale_result_4;
  assign _zz_when_Fp16Ops_l80_10 = (((a_lanes_5[14 : 10] == 5'h0) && (a_lanes_5[9 : 0] != 10'h0)) ? {a_lanes_5[15],15'h0} : a_lanes_5);
  assign _zz_when_Fp16Ops_l80_11 = (((b_lanes_0[14 : 10] == 5'h0) && (b_lanes_0[9 : 0] != 10'h0)) ? {b_lanes_0[15],15'h0} : b_lanes_0);
  assign _zz_scale_result_5_1 = (_zz_when_Fp16Ops_l80_10[15] ^ _zz_when_Fp16Ops_l80_11[15]);
  assign _zz_when_Fp16Ops_l82_20 = (_zz_when_Fp16Ops_l80_10[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_21 = (_zz_when_Fp16Ops_l80_11[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_22 = ((_zz_when_Fp16Ops_l80_10[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_10[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_23 = ((_zz_when_Fp16Ops_l80_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_11[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_5 = (((_zz_when_Fp16Ops_l80_10[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_10[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_11[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_5) begin
      _zz_scale_result_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_5) begin
        _zz_scale_result_5 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_5) begin
          _zz_scale_result_5 = {{_zz_scale_result_5_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_5) begin
            _zz_scale_result_5 = {_zz_scale_result_5_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_5) begin
              _zz_scale_result_5 = {{_zz_scale_result_5_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_5) begin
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

  assign _zz_when_Fp16Ops_l112_5 = ({1'b1,_zz_when_Fp16Ops_l80_10[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_11[9 : 0]});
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
      _zz_scale_result_5_2 = 10'h0;
    end else begin
      _zz_scale_result_5_2 = _zz_when_Fp16Ops_l125_17[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_5 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_5));
  assign when_Fp16Ops_l134_5 = ($signed(_zz_when_Fp16Ops_l132_5) <= $signed(8'h0));
  assign when_Fp16Ops_l82_5 = ((_zz_when_Fp16Ops_l82_22 && _zz_when_Fp16Ops_l82_21) || (_zz_when_Fp16Ops_l82_20 && _zz_when_Fp16Ops_l82_23));
  assign when_Fp16Ops_l84_5 = (_zz_when_Fp16Ops_l82_22 || _zz_when_Fp16Ops_l82_23);
  assign when_Fp16Ops_l86_5 = (_zz_when_Fp16Ops_l82_20 || _zz_when_Fp16Ops_l82_21);
  assign scale_result_5 = _zz_scale_result_5;
  assign _zz_when_Fp16Ops_l80_12 = (((a_lanes_6[14 : 10] == 5'h0) && (a_lanes_6[9 : 0] != 10'h0)) ? {a_lanes_6[15],15'h0} : a_lanes_6);
  assign _zz_when_Fp16Ops_l80_13 = (((b_lanes_0[14 : 10] == 5'h0) && (b_lanes_0[9 : 0] != 10'h0)) ? {b_lanes_0[15],15'h0} : b_lanes_0);
  assign _zz_scale_result_6_1 = (_zz_when_Fp16Ops_l80_12[15] ^ _zz_when_Fp16Ops_l80_13[15]);
  assign _zz_when_Fp16Ops_l82_24 = (_zz_when_Fp16Ops_l80_12[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_25 = (_zz_when_Fp16Ops_l80_13[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_26 = ((_zz_when_Fp16Ops_l80_12[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_12[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_27 = ((_zz_when_Fp16Ops_l80_13[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_13[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_6 = (((_zz_when_Fp16Ops_l80_12[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_12[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_13[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_13[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_6) begin
      _zz_scale_result_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_6) begin
        _zz_scale_result_6 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_6) begin
          _zz_scale_result_6 = {{_zz_scale_result_6_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_6) begin
            _zz_scale_result_6 = {_zz_scale_result_6_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_6) begin
              _zz_scale_result_6 = {{_zz_scale_result_6_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_6) begin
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

  assign _zz_when_Fp16Ops_l112_6 = ({1'b1,_zz_when_Fp16Ops_l80_12[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_13[9 : 0]});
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
      _zz_scale_result_6_2 = 10'h0;
    end else begin
      _zz_scale_result_6_2 = _zz_when_Fp16Ops_l125_20[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_6 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_6));
  assign when_Fp16Ops_l134_6 = ($signed(_zz_when_Fp16Ops_l132_6) <= $signed(8'h0));
  assign when_Fp16Ops_l82_6 = ((_zz_when_Fp16Ops_l82_26 && _zz_when_Fp16Ops_l82_25) || (_zz_when_Fp16Ops_l82_24 && _zz_when_Fp16Ops_l82_27));
  assign when_Fp16Ops_l84_6 = (_zz_when_Fp16Ops_l82_26 || _zz_when_Fp16Ops_l82_27);
  assign when_Fp16Ops_l86_6 = (_zz_when_Fp16Ops_l82_24 || _zz_when_Fp16Ops_l82_25);
  assign scale_result_6 = _zz_scale_result_6;
  assign _zz_when_Fp16Ops_l80_14 = (((a_lanes_7[14 : 10] == 5'h0) && (a_lanes_7[9 : 0] != 10'h0)) ? {a_lanes_7[15],15'h0} : a_lanes_7);
  assign _zz_when_Fp16Ops_l80_15 = (((b_lanes_0[14 : 10] == 5'h0) && (b_lanes_0[9 : 0] != 10'h0)) ? {b_lanes_0[15],15'h0} : b_lanes_0);
  assign _zz_scale_result_7_1 = (_zz_when_Fp16Ops_l80_14[15] ^ _zz_when_Fp16Ops_l80_15[15]);
  assign _zz_when_Fp16Ops_l82_28 = (_zz_when_Fp16Ops_l80_14[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_29 = (_zz_when_Fp16Ops_l80_15[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_30 = ((_zz_when_Fp16Ops_l80_14[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_14[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_31 = ((_zz_when_Fp16Ops_l80_15[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_15[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_7 = (((_zz_when_Fp16Ops_l80_14[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_14[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_15[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_15[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_7) begin
      _zz_scale_result_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_7) begin
        _zz_scale_result_7 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_7) begin
          _zz_scale_result_7 = {{_zz_scale_result_7_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_7) begin
            _zz_scale_result_7 = {_zz_scale_result_7_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_7) begin
              _zz_scale_result_7 = {{_zz_scale_result_7_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_7) begin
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

  assign _zz_when_Fp16Ops_l112_7 = ({1'b1,_zz_when_Fp16Ops_l80_14[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_15[9 : 0]});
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
      _zz_scale_result_7_2 = 10'h0;
    end else begin
      _zz_scale_result_7_2 = _zz_when_Fp16Ops_l125_23[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_7 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_7));
  assign when_Fp16Ops_l134_7 = ($signed(_zz_when_Fp16Ops_l132_7) <= $signed(8'h0));
  assign when_Fp16Ops_l82_7 = ((_zz_when_Fp16Ops_l82_30 && _zz_when_Fp16Ops_l82_29) || (_zz_when_Fp16Ops_l82_28 && _zz_when_Fp16Ops_l82_31));
  assign when_Fp16Ops_l84_7 = (_zz_when_Fp16Ops_l82_30 || _zz_when_Fp16Ops_l82_31);
  assign when_Fp16Ops_l86_7 = (_zz_when_Fp16Ops_l82_28 || _zz_when_Fp16Ops_l82_29);
  assign scale_result_7 = _zz_scale_result_7;
  assign _zz_when_VecAlu_l205 = b_lanes_0[15];
  assign _zz_when_VecAlu_l205_1 = a_lanes_0[15];
  assign _zz_when_VecAlu_l205_2 = b_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l205_3 = a_lanes_0[14 : 0];
  assign when_VecAlu_l205 = ((((_zz_when_VecAlu_l205_32 == _zz_when_VecAlu_l205_33) && (_zz_when_VecAlu_l205_34 != _zz_when_VecAlu_l205_35)) || ((_zz_when_VecAlu_l205_36 == _zz_when_VecAlu_l205_37) && (_zz_when_VecAlu_l205_38 != _zz_when_VecAlu_l205_39))) ? 1'b0 : (((_zz_when_VecAlu_l205_40 && _zz_when_VecAlu_l205_41) || (_zz_when_VecAlu_l205_42 && _zz_when_VecAlu_l205_43)) || ((_zz_when_VecAlu_l205 && _zz_when_VecAlu_l205_1) && (_zz_when_VecAlu_l205_2 < _zz_when_VecAlu_l205_3))));
  assign _zz_when_VecAlu_l207 = a_lanes_0[15];
  assign _zz_when_VecAlu_l207_1 = b_lanes_1[15];
  assign _zz_when_VecAlu_l207_2 = a_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l207_3 = b_lanes_1[14 : 0];
  assign when_VecAlu_l207 = ((((_zz_when_VecAlu_l207_32 == _zz_when_VecAlu_l207_33) && (_zz_when_VecAlu_l207_34 != _zz_when_VecAlu_l207_35)) || ((_zz_when_VecAlu_l207_36 == _zz_when_VecAlu_l207_37) && (_zz_when_VecAlu_l207_38 != _zz_when_VecAlu_l207_39))) ? 1'b0 : (((_zz_when_VecAlu_l207_40 && _zz_when_VecAlu_l207_41) || (_zz_when_VecAlu_l207_42 && _zz_when_VecAlu_l207_43)) || ((_zz_when_VecAlu_l207 && _zz_when_VecAlu_l207_1) && (_zz_when_VecAlu_l207_2 < _zz_when_VecAlu_l207_3))));
  always @(*) begin
    if(when_VecAlu_l205) begin
      clamp_result_0 = b_lanes_0;
    end else begin
      if(when_VecAlu_l207) begin
        clamp_result_0 = b_lanes_1;
      end else begin
        clamp_result_0 = a_lanes_0;
      end
    end
  end

  assign _zz_when_VecAlu_l205_4 = b_lanes_0[15];
  assign _zz_when_VecAlu_l205_5 = a_lanes_1[15];
  assign _zz_when_VecAlu_l205_6 = b_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l205_7 = a_lanes_1[14 : 0];
  assign when_VecAlu_l205_1 = ((((_zz_when_VecAlu_l205_1_1 == _zz_when_VecAlu_l205_1_2) && (_zz_when_VecAlu_l205_1_3 != _zz_when_VecAlu_l205_1_4)) || ((_zz_when_VecAlu_l205_1_5 == _zz_when_VecAlu_l205_1_6) && (_zz_when_VecAlu_l205_1_7 != _zz_when_VecAlu_l205_1_8))) ? 1'b0 : (((_zz_when_VecAlu_l205_1_9 && _zz_when_VecAlu_l205_1_10) || (_zz_when_VecAlu_l205_1_11 && _zz_when_VecAlu_l205_1_12)) || ((_zz_when_VecAlu_l205_4 && _zz_when_VecAlu_l205_5) && (_zz_when_VecAlu_l205_6 < _zz_when_VecAlu_l205_7))));
  assign _zz_when_VecAlu_l207_4 = a_lanes_1[15];
  assign _zz_when_VecAlu_l207_5 = b_lanes_1[15];
  assign _zz_when_VecAlu_l207_6 = a_lanes_1[14 : 0];
  assign _zz_when_VecAlu_l207_7 = b_lanes_1[14 : 0];
  assign when_VecAlu_l207_1 = ((((_zz_when_VecAlu_l207_1_1 == _zz_when_VecAlu_l207_1_2) && (_zz_when_VecAlu_l207_1_3 != _zz_when_VecAlu_l207_1_4)) || ((_zz_when_VecAlu_l207_1_5 == _zz_when_VecAlu_l207_1_6) && (_zz_when_VecAlu_l207_1_7 != _zz_when_VecAlu_l207_1_8))) ? 1'b0 : (((_zz_when_VecAlu_l207_1_9 && _zz_when_VecAlu_l207_1_10) || (_zz_when_VecAlu_l207_1_11 && _zz_when_VecAlu_l207_1_12)) || ((_zz_when_VecAlu_l207_4 && _zz_when_VecAlu_l207_5) && (_zz_when_VecAlu_l207_6 < _zz_when_VecAlu_l207_7))));
  always @(*) begin
    if(when_VecAlu_l205_1) begin
      clamp_result_1 = b_lanes_0;
    end else begin
      if(when_VecAlu_l207_1) begin
        clamp_result_1 = b_lanes_1;
      end else begin
        clamp_result_1 = a_lanes_1;
      end
    end
  end

  assign _zz_when_VecAlu_l205_8 = b_lanes_0[15];
  assign _zz_when_VecAlu_l205_9 = a_lanes_2[15];
  assign _zz_when_VecAlu_l205_10 = b_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l205_11 = a_lanes_2[14 : 0];
  assign when_VecAlu_l205_2 = ((((_zz_when_VecAlu_l205_2_1 == _zz_when_VecAlu_l205_2_2) && (_zz_when_VecAlu_l205_2_3 != _zz_when_VecAlu_l205_2_4)) || ((_zz_when_VecAlu_l205_2_5 == _zz_when_VecAlu_l205_2_6) && (_zz_when_VecAlu_l205_2_7 != _zz_when_VecAlu_l205_2_8))) ? 1'b0 : (((_zz_when_VecAlu_l205_2_9 && _zz_when_VecAlu_l205_2_10) || (_zz_when_VecAlu_l205_2_11 && _zz_when_VecAlu_l205_2_12)) || ((_zz_when_VecAlu_l205_8 && _zz_when_VecAlu_l205_9) && (_zz_when_VecAlu_l205_10 < _zz_when_VecAlu_l205_11))));
  assign _zz_when_VecAlu_l207_8 = a_lanes_2[15];
  assign _zz_when_VecAlu_l207_9 = b_lanes_1[15];
  assign _zz_when_VecAlu_l207_10 = a_lanes_2[14 : 0];
  assign _zz_when_VecAlu_l207_11 = b_lanes_1[14 : 0];
  assign when_VecAlu_l207_2 = ((((_zz_when_VecAlu_l207_2_1 == _zz_when_VecAlu_l207_2_2) && (_zz_when_VecAlu_l207_2_3 != _zz_when_VecAlu_l207_2_4)) || ((_zz_when_VecAlu_l207_2_5 == _zz_when_VecAlu_l207_2_6) && (_zz_when_VecAlu_l207_2_7 != _zz_when_VecAlu_l207_2_8))) ? 1'b0 : (((_zz_when_VecAlu_l207_2_9 && _zz_when_VecAlu_l207_2_10) || (_zz_when_VecAlu_l207_2_11 && _zz_when_VecAlu_l207_2_12)) || ((_zz_when_VecAlu_l207_8 && _zz_when_VecAlu_l207_9) && (_zz_when_VecAlu_l207_10 < _zz_when_VecAlu_l207_11))));
  always @(*) begin
    if(when_VecAlu_l205_2) begin
      clamp_result_2 = b_lanes_0;
    end else begin
      if(when_VecAlu_l207_2) begin
        clamp_result_2 = b_lanes_1;
      end else begin
        clamp_result_2 = a_lanes_2;
      end
    end
  end

  assign _zz_when_VecAlu_l205_12 = b_lanes_0[15];
  assign _zz_when_VecAlu_l205_13 = a_lanes_3[15];
  assign _zz_when_VecAlu_l205_14 = b_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l205_15 = a_lanes_3[14 : 0];
  assign when_VecAlu_l205_3 = ((((_zz_when_VecAlu_l205_3_1 == _zz_when_VecAlu_l205_3_2) && (_zz_when_VecAlu_l205_3_3 != _zz_when_VecAlu_l205_3_4)) || ((_zz_when_VecAlu_l205_3_5 == _zz_when_VecAlu_l205_3_6) && (_zz_when_VecAlu_l205_3_7 != _zz_when_VecAlu_l205_3_8))) ? 1'b0 : (((_zz_when_VecAlu_l205_3_9 && _zz_when_VecAlu_l205_3_10) || (_zz_when_VecAlu_l205_3_11 && _zz_when_VecAlu_l205_3_12)) || ((_zz_when_VecAlu_l205_12 && _zz_when_VecAlu_l205_13) && (_zz_when_VecAlu_l205_14 < _zz_when_VecAlu_l205_15))));
  assign _zz_when_VecAlu_l207_12 = a_lanes_3[15];
  assign _zz_when_VecAlu_l207_13 = b_lanes_1[15];
  assign _zz_when_VecAlu_l207_14 = a_lanes_3[14 : 0];
  assign _zz_when_VecAlu_l207_15 = b_lanes_1[14 : 0];
  assign when_VecAlu_l207_3 = ((((_zz_when_VecAlu_l207_3_1 == _zz_when_VecAlu_l207_3_2) && (_zz_when_VecAlu_l207_3_3 != _zz_when_VecAlu_l207_3_4)) || ((_zz_when_VecAlu_l207_3_5 == _zz_when_VecAlu_l207_3_6) && (_zz_when_VecAlu_l207_3_7 != _zz_when_VecAlu_l207_3_8))) ? 1'b0 : (((_zz_when_VecAlu_l207_3_9 && _zz_when_VecAlu_l207_3_10) || (_zz_when_VecAlu_l207_3_11 && _zz_when_VecAlu_l207_3_12)) || ((_zz_when_VecAlu_l207_12 && _zz_when_VecAlu_l207_13) && (_zz_when_VecAlu_l207_14 < _zz_when_VecAlu_l207_15))));
  always @(*) begin
    if(when_VecAlu_l205_3) begin
      clamp_result_3 = b_lanes_0;
    end else begin
      if(when_VecAlu_l207_3) begin
        clamp_result_3 = b_lanes_1;
      end else begin
        clamp_result_3 = a_lanes_3;
      end
    end
  end

  assign _zz_when_VecAlu_l205_16 = b_lanes_0[15];
  assign _zz_when_VecAlu_l205_17 = a_lanes_4[15];
  assign _zz_when_VecAlu_l205_18 = b_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l205_19 = a_lanes_4[14 : 0];
  assign when_VecAlu_l205_4 = ((((_zz_when_VecAlu_l205_4_1 == _zz_when_VecAlu_l205_4_2) && (_zz_when_VecAlu_l205_4_3 != _zz_when_VecAlu_l205_4_4)) || ((_zz_when_VecAlu_l205_4_5 == _zz_when_VecAlu_l205_4_6) && (_zz_when_VecAlu_l205_4_7 != _zz_when_VecAlu_l205_4_8))) ? 1'b0 : (((_zz_when_VecAlu_l205_4_9 && _zz_when_VecAlu_l205_4_10) || (_zz_when_VecAlu_l205_4_11 && _zz_when_VecAlu_l205_4_12)) || ((_zz_when_VecAlu_l205_16 && _zz_when_VecAlu_l205_17) && (_zz_when_VecAlu_l205_18 < _zz_when_VecAlu_l205_19))));
  assign _zz_when_VecAlu_l207_16 = a_lanes_4[15];
  assign _zz_when_VecAlu_l207_17 = b_lanes_1[15];
  assign _zz_when_VecAlu_l207_18 = a_lanes_4[14 : 0];
  assign _zz_when_VecAlu_l207_19 = b_lanes_1[14 : 0];
  assign when_VecAlu_l207_4 = ((((_zz_when_VecAlu_l207_4_1 == _zz_when_VecAlu_l207_4_2) && (_zz_when_VecAlu_l207_4_3 != _zz_when_VecAlu_l207_4_4)) || ((_zz_when_VecAlu_l207_4_5 == _zz_when_VecAlu_l207_4_6) && (_zz_when_VecAlu_l207_4_7 != _zz_when_VecAlu_l207_4_8))) ? 1'b0 : (((_zz_when_VecAlu_l207_4_9 && _zz_when_VecAlu_l207_4_10) || (_zz_when_VecAlu_l207_4_11 && _zz_when_VecAlu_l207_4_12)) || ((_zz_when_VecAlu_l207_16 && _zz_when_VecAlu_l207_17) && (_zz_when_VecAlu_l207_18 < _zz_when_VecAlu_l207_19))));
  always @(*) begin
    if(when_VecAlu_l205_4) begin
      clamp_result_4 = b_lanes_0;
    end else begin
      if(when_VecAlu_l207_4) begin
        clamp_result_4 = b_lanes_1;
      end else begin
        clamp_result_4 = a_lanes_4;
      end
    end
  end

  assign _zz_when_VecAlu_l205_20 = b_lanes_0[15];
  assign _zz_when_VecAlu_l205_21 = a_lanes_5[15];
  assign _zz_when_VecAlu_l205_22 = b_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l205_23 = a_lanes_5[14 : 0];
  assign when_VecAlu_l205_5 = ((((_zz_when_VecAlu_l205_5_1 == _zz_when_VecAlu_l205_5_2) && (_zz_when_VecAlu_l205_5_3 != _zz_when_VecAlu_l205_5_4)) || ((_zz_when_VecAlu_l205_5_5 == _zz_when_VecAlu_l205_5_6) && (_zz_when_VecAlu_l205_5_7 != _zz_when_VecAlu_l205_5_8))) ? 1'b0 : (((_zz_when_VecAlu_l205_5_9 && _zz_when_VecAlu_l205_5_10) || (_zz_when_VecAlu_l205_5_11 && _zz_when_VecAlu_l205_5_12)) || ((_zz_when_VecAlu_l205_20 && _zz_when_VecAlu_l205_21) && (_zz_when_VecAlu_l205_22 < _zz_when_VecAlu_l205_23))));
  assign _zz_when_VecAlu_l207_20 = a_lanes_5[15];
  assign _zz_when_VecAlu_l207_21 = b_lanes_1[15];
  assign _zz_when_VecAlu_l207_22 = a_lanes_5[14 : 0];
  assign _zz_when_VecAlu_l207_23 = b_lanes_1[14 : 0];
  assign when_VecAlu_l207_5 = ((((_zz_when_VecAlu_l207_5_1 == _zz_when_VecAlu_l207_5_2) && (_zz_when_VecAlu_l207_5_3 != _zz_when_VecAlu_l207_5_4)) || ((_zz_when_VecAlu_l207_5_5 == _zz_when_VecAlu_l207_5_6) && (_zz_when_VecAlu_l207_5_7 != _zz_when_VecAlu_l207_5_8))) ? 1'b0 : (((_zz_when_VecAlu_l207_5_9 && _zz_when_VecAlu_l207_5_10) || (_zz_when_VecAlu_l207_5_11 && _zz_when_VecAlu_l207_5_12)) || ((_zz_when_VecAlu_l207_20 && _zz_when_VecAlu_l207_21) && (_zz_when_VecAlu_l207_22 < _zz_when_VecAlu_l207_23))));
  always @(*) begin
    if(when_VecAlu_l205_5) begin
      clamp_result_5 = b_lanes_0;
    end else begin
      if(when_VecAlu_l207_5) begin
        clamp_result_5 = b_lanes_1;
      end else begin
        clamp_result_5 = a_lanes_5;
      end
    end
  end

  assign _zz_when_VecAlu_l205_24 = b_lanes_0[15];
  assign _zz_when_VecAlu_l205_25 = a_lanes_6[15];
  assign _zz_when_VecAlu_l205_26 = b_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l205_27 = a_lanes_6[14 : 0];
  assign when_VecAlu_l205_6 = ((((_zz_when_VecAlu_l205_6_1 == _zz_when_VecAlu_l205_6_2) && (_zz_when_VecAlu_l205_6_3 != _zz_when_VecAlu_l205_6_4)) || ((_zz_when_VecAlu_l205_6_5 == _zz_when_VecAlu_l205_6_6) && (_zz_when_VecAlu_l205_6_7 != _zz_when_VecAlu_l205_6_8))) ? 1'b0 : (((_zz_when_VecAlu_l205_6_9 && _zz_when_VecAlu_l205_6_10) || (_zz_when_VecAlu_l205_6_11 && _zz_when_VecAlu_l205_6_12)) || ((_zz_when_VecAlu_l205_24 && _zz_when_VecAlu_l205_25) && (_zz_when_VecAlu_l205_26 < _zz_when_VecAlu_l205_27))));
  assign _zz_when_VecAlu_l207_24 = a_lanes_6[15];
  assign _zz_when_VecAlu_l207_25 = b_lanes_1[15];
  assign _zz_when_VecAlu_l207_26 = a_lanes_6[14 : 0];
  assign _zz_when_VecAlu_l207_27 = b_lanes_1[14 : 0];
  assign when_VecAlu_l207_6 = ((((_zz_when_VecAlu_l207_6_1 == _zz_when_VecAlu_l207_6_2) && (_zz_when_VecAlu_l207_6_3 != _zz_when_VecAlu_l207_6_4)) || ((_zz_when_VecAlu_l207_6_5 == _zz_when_VecAlu_l207_6_6) && (_zz_when_VecAlu_l207_6_7 != _zz_when_VecAlu_l207_6_8))) ? 1'b0 : (((_zz_when_VecAlu_l207_6_9 && _zz_when_VecAlu_l207_6_10) || (_zz_when_VecAlu_l207_6_11 && _zz_when_VecAlu_l207_6_12)) || ((_zz_when_VecAlu_l207_24 && _zz_when_VecAlu_l207_25) && (_zz_when_VecAlu_l207_26 < _zz_when_VecAlu_l207_27))));
  always @(*) begin
    if(when_VecAlu_l205_6) begin
      clamp_result_6 = b_lanes_0;
    end else begin
      if(when_VecAlu_l207_6) begin
        clamp_result_6 = b_lanes_1;
      end else begin
        clamp_result_6 = a_lanes_6;
      end
    end
  end

  assign _zz_when_VecAlu_l205_28 = b_lanes_0[15];
  assign _zz_when_VecAlu_l205_29 = a_lanes_7[15];
  assign _zz_when_VecAlu_l205_30 = b_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l205_31 = a_lanes_7[14 : 0];
  assign when_VecAlu_l205_7 = ((((_zz_when_VecAlu_l205_7_1 == _zz_when_VecAlu_l205_7_2) && (_zz_when_VecAlu_l205_7_3 != _zz_when_VecAlu_l205_7_4)) || ((_zz_when_VecAlu_l205_7_5 == _zz_when_VecAlu_l205_7_6) && (_zz_when_VecAlu_l205_7_7 != _zz_when_VecAlu_l205_7_8))) ? 1'b0 : (((_zz_when_VecAlu_l205_7_9 && _zz_when_VecAlu_l205_7_10) || (_zz_when_VecAlu_l205_7_11 && _zz_when_VecAlu_l205_7_12)) || ((_zz_when_VecAlu_l205_28 && _zz_when_VecAlu_l205_29) && (_zz_when_VecAlu_l205_30 < _zz_when_VecAlu_l205_31))));
  assign _zz_when_VecAlu_l207_28 = a_lanes_7[15];
  assign _zz_when_VecAlu_l207_29 = b_lanes_1[15];
  assign _zz_when_VecAlu_l207_30 = a_lanes_7[14 : 0];
  assign _zz_when_VecAlu_l207_31 = b_lanes_1[14 : 0];
  assign when_VecAlu_l207_7 = ((((_zz_when_VecAlu_l207_7_1 == _zz_when_VecAlu_l207_7_2) && (_zz_when_VecAlu_l207_7_3 != _zz_when_VecAlu_l207_7_4)) || ((_zz_when_VecAlu_l207_7_5 == _zz_when_VecAlu_l207_7_6) && (_zz_when_VecAlu_l207_7_7 != _zz_when_VecAlu_l207_7_8))) ? 1'b0 : (((_zz_when_VecAlu_l207_7_9 && _zz_when_VecAlu_l207_7_10) || (_zz_when_VecAlu_l207_7_11 && _zz_when_VecAlu_l207_7_12)) || ((_zz_when_VecAlu_l207_28 && _zz_when_VecAlu_l207_29) && (_zz_when_VecAlu_l207_30 < _zz_when_VecAlu_l207_31))));
  always @(*) begin
    if(when_VecAlu_l205_7) begin
      clamp_result_7 = b_lanes_0;
    end else begin
      if(when_VecAlu_l207_7) begin
        clamp_result_7 = b_lanes_1;
      end else begin
        clamp_result_7 = a_lanes_7;
      end
    end
  end

  assign _zz_when_VecAlu_l228 = a_lanes_0[3 : 0];
  assign when_VecAlu_l228 = _zz_when_VecAlu_l228[3];
  always @(*) begin
    if(when_VecAlu_l228) begin
      switch_VecAlu_l247 = _zz_switch_VecAlu_l247[3 : 0];
    end else begin
      switch_VecAlu_l247 = _zz_when_VecAlu_l228;
    end
  end

  always @(*) begin
    case(switch_VecAlu_l247)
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

  assign cast_i4_f16_result_0 = {when_VecAlu_l228,_zz_cast_i4_f16_result_0};
  assign _zz_when_VecAlu_l228_1 = a_lanes_1[3 : 0];
  assign when_VecAlu_l228_1 = _zz_when_VecAlu_l228_1[3];
  always @(*) begin
    if(when_VecAlu_l228_1) begin
      switch_VecAlu_l247_1 = _zz_switch_VecAlu_l247_1[3 : 0];
    end else begin
      switch_VecAlu_l247_1 = _zz_when_VecAlu_l228_1;
    end
  end

  always @(*) begin
    case(switch_VecAlu_l247_1)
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

  assign cast_i4_f16_result_1 = {when_VecAlu_l228_1,_zz_cast_i4_f16_result_1};
  assign _zz_when_VecAlu_l228_2 = a_lanes_2[3 : 0];
  assign when_VecAlu_l228_2 = _zz_when_VecAlu_l228_2[3];
  always @(*) begin
    if(when_VecAlu_l228_2) begin
      switch_VecAlu_l247_2 = _zz_switch_VecAlu_l247_2[3 : 0];
    end else begin
      switch_VecAlu_l247_2 = _zz_when_VecAlu_l228_2;
    end
  end

  always @(*) begin
    case(switch_VecAlu_l247_2)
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

  assign cast_i4_f16_result_2 = {when_VecAlu_l228_2,_zz_cast_i4_f16_result_2};
  assign _zz_when_VecAlu_l228_3 = a_lanes_3[3 : 0];
  assign when_VecAlu_l228_3 = _zz_when_VecAlu_l228_3[3];
  always @(*) begin
    if(when_VecAlu_l228_3) begin
      switch_VecAlu_l247_3 = _zz_switch_VecAlu_l247_3[3 : 0];
    end else begin
      switch_VecAlu_l247_3 = _zz_when_VecAlu_l228_3;
    end
  end

  always @(*) begin
    case(switch_VecAlu_l247_3)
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

  assign cast_i4_f16_result_3 = {when_VecAlu_l228_3,_zz_cast_i4_f16_result_3};
  assign _zz_when_VecAlu_l228_4 = a_lanes_4[3 : 0];
  assign when_VecAlu_l228_4 = _zz_when_VecAlu_l228_4[3];
  always @(*) begin
    if(when_VecAlu_l228_4) begin
      switch_VecAlu_l247_4 = _zz_switch_VecAlu_l247_4[3 : 0];
    end else begin
      switch_VecAlu_l247_4 = _zz_when_VecAlu_l228_4;
    end
  end

  always @(*) begin
    case(switch_VecAlu_l247_4)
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

  assign cast_i4_f16_result_4 = {when_VecAlu_l228_4,_zz_cast_i4_f16_result_4};
  assign _zz_when_VecAlu_l228_5 = a_lanes_5[3 : 0];
  assign when_VecAlu_l228_5 = _zz_when_VecAlu_l228_5[3];
  always @(*) begin
    if(when_VecAlu_l228_5) begin
      switch_VecAlu_l247_5 = _zz_switch_VecAlu_l247_5[3 : 0];
    end else begin
      switch_VecAlu_l247_5 = _zz_when_VecAlu_l228_5;
    end
  end

  always @(*) begin
    case(switch_VecAlu_l247_5)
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

  assign cast_i4_f16_result_5 = {when_VecAlu_l228_5,_zz_cast_i4_f16_result_5};
  assign _zz_when_VecAlu_l228_6 = a_lanes_6[3 : 0];
  assign when_VecAlu_l228_6 = _zz_when_VecAlu_l228_6[3];
  always @(*) begin
    if(when_VecAlu_l228_6) begin
      switch_VecAlu_l247_6 = _zz_switch_VecAlu_l247_6[3 : 0];
    end else begin
      switch_VecAlu_l247_6 = _zz_when_VecAlu_l228_6;
    end
  end

  always @(*) begin
    case(switch_VecAlu_l247_6)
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

  assign cast_i4_f16_result_6 = {when_VecAlu_l228_6,_zz_cast_i4_f16_result_6};
  assign _zz_when_VecAlu_l228_7 = a_lanes_7[3 : 0];
  assign when_VecAlu_l228_7 = _zz_when_VecAlu_l228_7[3];
  always @(*) begin
    if(when_VecAlu_l228_7) begin
      switch_VecAlu_l247_7 = _zz_switch_VecAlu_l247_7[3 : 0];
    end else begin
      switch_VecAlu_l247_7 = _zz_when_VecAlu_l228_7;
    end
  end

  always @(*) begin
    case(switch_VecAlu_l247_7)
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

  assign cast_i4_f16_result_7 = {when_VecAlu_l228_7,_zz_cast_i4_f16_result_7};
  assign when_VecAlu_l317 = a_lanes_0[15];
  assign when_VecAlu_l329 = (a_lanes_0[14 : 0] == 15'h0);
  assign _zz_when_VecAlu_l305 = {1'b0,a_lanes_0[14 : 0]};
  always @(*) begin
    _zz_cast_f16_i4_result_0 = 4'b1000;
    if(when_VecAlu_l305) begin
      _zz_cast_f16_i4_result_0 = 4'b0000;
    end else begin
      if(when_VecAlu_l306) begin
        _zz_cast_f16_i4_result_0 = 4'b0001;
      end else begin
        if(when_VecAlu_l307) begin
          _zz_cast_f16_i4_result_0 = 4'b0010;
        end else begin
          if(when_VecAlu_l308) begin
            _zz_cast_f16_i4_result_0 = 4'b0011;
          end else begin
            if(when_VecAlu_l309) begin
              _zz_cast_f16_i4_result_0 = 4'b0100;
            end else begin
              if(when_VecAlu_l310) begin
                _zz_cast_f16_i4_result_0 = 4'b0101;
              end else begin
                if(when_VecAlu_l311) begin
                  _zz_cast_f16_i4_result_0 = 4'b0110;
                end else begin
                  if(when_VecAlu_l312) begin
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

  assign when_VecAlu_l305 = (_zz_when_VecAlu_l305[14 : 0] < 15'h3800);
  assign when_VecAlu_l306 = (_zz_when_VecAlu_l305[14 : 0] < 15'h3e00);
  assign when_VecAlu_l307 = (_zz_when_VecAlu_l305[14 : 0] < 15'h4100);
  assign when_VecAlu_l308 = (_zz_when_VecAlu_l305[14 : 0] < 15'h4300);
  assign when_VecAlu_l309 = (_zz_when_VecAlu_l305[14 : 0] < 15'h4480);
  assign when_VecAlu_l310 = (_zz_when_VecAlu_l305[14 : 0] < 15'h4580);
  assign when_VecAlu_l311 = (_zz_when_VecAlu_l305[14 : 0] < 15'h4680);
  assign when_VecAlu_l312 = (_zz_when_VecAlu_l305[14 : 0] < 15'h4780);
  assign _zz_cast_f16_i4_result_0_2 = 4'b1000;
  always @(*) begin
    if(when_VecAlu_l317) begin
      _zz_cast_f16_i4_result_0_1 = ((_zz_cast_f16_i4_result_0 < _zz_cast_f16_i4_result_0_2) ? _zz_cast_f16_i4_result_0 : _zz_cast_f16_i4_result_0_2);
    end else begin
      _zz_cast_f16_i4_result_0_1 = ((_zz_cast_f16_i4_result_0 < _zz_cast_f16_i4_result_0_3) ? _zz_cast_f16_i4_result_0 : _zz_cast_f16_i4_result_0_3);
    end
  end

  assign _zz_cast_f16_i4_result_0_3 = 4'b0111;
  always @(*) begin
    if(when_VecAlu_l329) begin
      _zz_cast_f16_i4_result_0_4 = 16'h0;
    end else begin
      if(when_VecAlu_l317) begin
        _zz_cast_f16_i4_result_0_4 = (- _zz__zz_cast_f16_i4_result_0_4);
      end else begin
        _zz_cast_f16_i4_result_0_4 = _zz__zz_cast_f16_i4_result_0_4_2;
      end
    end
  end

  assign cast_f16_i4_result_0 = _zz_cast_f16_i4_result_0_4;
  assign when_VecAlu_l317_1 = a_lanes_1[15];
  assign when_VecAlu_l329_1 = (a_lanes_1[14 : 0] == 15'h0);
  assign _zz_when_VecAlu_l305_1 = {1'b0,a_lanes_1[14 : 0]};
  always @(*) begin
    _zz_cast_f16_i4_result_1 = 4'b1000;
    if(when_VecAlu_l305_1) begin
      _zz_cast_f16_i4_result_1 = 4'b0000;
    end else begin
      if(when_VecAlu_l306_1) begin
        _zz_cast_f16_i4_result_1 = 4'b0001;
      end else begin
        if(when_VecAlu_l307_1) begin
          _zz_cast_f16_i4_result_1 = 4'b0010;
        end else begin
          if(when_VecAlu_l308_1) begin
            _zz_cast_f16_i4_result_1 = 4'b0011;
          end else begin
            if(when_VecAlu_l309_1) begin
              _zz_cast_f16_i4_result_1 = 4'b0100;
            end else begin
              if(when_VecAlu_l310_1) begin
                _zz_cast_f16_i4_result_1 = 4'b0101;
              end else begin
                if(when_VecAlu_l311_1) begin
                  _zz_cast_f16_i4_result_1 = 4'b0110;
                end else begin
                  if(when_VecAlu_l312_1) begin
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

  assign when_VecAlu_l305_1 = (_zz_when_VecAlu_l305_1[14 : 0] < 15'h3800);
  assign when_VecAlu_l306_1 = (_zz_when_VecAlu_l305_1[14 : 0] < 15'h3e00);
  assign when_VecAlu_l307_1 = (_zz_when_VecAlu_l305_1[14 : 0] < 15'h4100);
  assign when_VecAlu_l308_1 = (_zz_when_VecAlu_l305_1[14 : 0] < 15'h4300);
  assign when_VecAlu_l309_1 = (_zz_when_VecAlu_l305_1[14 : 0] < 15'h4480);
  assign when_VecAlu_l310_1 = (_zz_when_VecAlu_l305_1[14 : 0] < 15'h4580);
  assign when_VecAlu_l311_1 = (_zz_when_VecAlu_l305_1[14 : 0] < 15'h4680);
  assign when_VecAlu_l312_1 = (_zz_when_VecAlu_l305_1[14 : 0] < 15'h4780);
  assign _zz_cast_f16_i4_result_1_2 = 4'b1000;
  always @(*) begin
    if(when_VecAlu_l317_1) begin
      _zz_cast_f16_i4_result_1_1 = ((_zz_cast_f16_i4_result_1 < _zz_cast_f16_i4_result_1_2) ? _zz_cast_f16_i4_result_1 : _zz_cast_f16_i4_result_1_2);
    end else begin
      _zz_cast_f16_i4_result_1_1 = ((_zz_cast_f16_i4_result_1 < _zz_cast_f16_i4_result_1_3) ? _zz_cast_f16_i4_result_1 : _zz_cast_f16_i4_result_1_3);
    end
  end

  assign _zz_cast_f16_i4_result_1_3 = 4'b0111;
  always @(*) begin
    if(when_VecAlu_l329_1) begin
      _zz_cast_f16_i4_result_1_4 = 16'h0;
    end else begin
      if(when_VecAlu_l317_1) begin
        _zz_cast_f16_i4_result_1_4 = (- _zz__zz_cast_f16_i4_result_1_4);
      end else begin
        _zz_cast_f16_i4_result_1_4 = _zz__zz_cast_f16_i4_result_1_4_2;
      end
    end
  end

  assign cast_f16_i4_result_1 = _zz_cast_f16_i4_result_1_4;
  assign when_VecAlu_l317_2 = a_lanes_2[15];
  assign when_VecAlu_l329_2 = (a_lanes_2[14 : 0] == 15'h0);
  assign _zz_when_VecAlu_l305_2 = {1'b0,a_lanes_2[14 : 0]};
  always @(*) begin
    _zz_cast_f16_i4_result_2 = 4'b1000;
    if(when_VecAlu_l305_2) begin
      _zz_cast_f16_i4_result_2 = 4'b0000;
    end else begin
      if(when_VecAlu_l306_2) begin
        _zz_cast_f16_i4_result_2 = 4'b0001;
      end else begin
        if(when_VecAlu_l307_2) begin
          _zz_cast_f16_i4_result_2 = 4'b0010;
        end else begin
          if(when_VecAlu_l308_2) begin
            _zz_cast_f16_i4_result_2 = 4'b0011;
          end else begin
            if(when_VecAlu_l309_2) begin
              _zz_cast_f16_i4_result_2 = 4'b0100;
            end else begin
              if(when_VecAlu_l310_2) begin
                _zz_cast_f16_i4_result_2 = 4'b0101;
              end else begin
                if(when_VecAlu_l311_2) begin
                  _zz_cast_f16_i4_result_2 = 4'b0110;
                end else begin
                  if(when_VecAlu_l312_2) begin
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

  assign when_VecAlu_l305_2 = (_zz_when_VecAlu_l305_2[14 : 0] < 15'h3800);
  assign when_VecAlu_l306_2 = (_zz_when_VecAlu_l305_2[14 : 0] < 15'h3e00);
  assign when_VecAlu_l307_2 = (_zz_when_VecAlu_l305_2[14 : 0] < 15'h4100);
  assign when_VecAlu_l308_2 = (_zz_when_VecAlu_l305_2[14 : 0] < 15'h4300);
  assign when_VecAlu_l309_2 = (_zz_when_VecAlu_l305_2[14 : 0] < 15'h4480);
  assign when_VecAlu_l310_2 = (_zz_when_VecAlu_l305_2[14 : 0] < 15'h4580);
  assign when_VecAlu_l311_2 = (_zz_when_VecAlu_l305_2[14 : 0] < 15'h4680);
  assign when_VecAlu_l312_2 = (_zz_when_VecAlu_l305_2[14 : 0] < 15'h4780);
  assign _zz_cast_f16_i4_result_2_2 = 4'b1000;
  always @(*) begin
    if(when_VecAlu_l317_2) begin
      _zz_cast_f16_i4_result_2_1 = ((_zz_cast_f16_i4_result_2 < _zz_cast_f16_i4_result_2_2) ? _zz_cast_f16_i4_result_2 : _zz_cast_f16_i4_result_2_2);
    end else begin
      _zz_cast_f16_i4_result_2_1 = ((_zz_cast_f16_i4_result_2 < _zz_cast_f16_i4_result_2_3) ? _zz_cast_f16_i4_result_2 : _zz_cast_f16_i4_result_2_3);
    end
  end

  assign _zz_cast_f16_i4_result_2_3 = 4'b0111;
  always @(*) begin
    if(when_VecAlu_l329_2) begin
      _zz_cast_f16_i4_result_2_4 = 16'h0;
    end else begin
      if(when_VecAlu_l317_2) begin
        _zz_cast_f16_i4_result_2_4 = (- _zz__zz_cast_f16_i4_result_2_4);
      end else begin
        _zz_cast_f16_i4_result_2_4 = _zz__zz_cast_f16_i4_result_2_4_2;
      end
    end
  end

  assign cast_f16_i4_result_2 = _zz_cast_f16_i4_result_2_4;
  assign when_VecAlu_l317_3 = a_lanes_3[15];
  assign when_VecAlu_l329_3 = (a_lanes_3[14 : 0] == 15'h0);
  assign _zz_when_VecAlu_l305_3 = {1'b0,a_lanes_3[14 : 0]};
  always @(*) begin
    _zz_cast_f16_i4_result_3 = 4'b1000;
    if(when_VecAlu_l305_3) begin
      _zz_cast_f16_i4_result_3 = 4'b0000;
    end else begin
      if(when_VecAlu_l306_3) begin
        _zz_cast_f16_i4_result_3 = 4'b0001;
      end else begin
        if(when_VecAlu_l307_3) begin
          _zz_cast_f16_i4_result_3 = 4'b0010;
        end else begin
          if(when_VecAlu_l308_3) begin
            _zz_cast_f16_i4_result_3 = 4'b0011;
          end else begin
            if(when_VecAlu_l309_3) begin
              _zz_cast_f16_i4_result_3 = 4'b0100;
            end else begin
              if(when_VecAlu_l310_3) begin
                _zz_cast_f16_i4_result_3 = 4'b0101;
              end else begin
                if(when_VecAlu_l311_3) begin
                  _zz_cast_f16_i4_result_3 = 4'b0110;
                end else begin
                  if(when_VecAlu_l312_3) begin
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

  assign when_VecAlu_l305_3 = (_zz_when_VecAlu_l305_3[14 : 0] < 15'h3800);
  assign when_VecAlu_l306_3 = (_zz_when_VecAlu_l305_3[14 : 0] < 15'h3e00);
  assign when_VecAlu_l307_3 = (_zz_when_VecAlu_l305_3[14 : 0] < 15'h4100);
  assign when_VecAlu_l308_3 = (_zz_when_VecAlu_l305_3[14 : 0] < 15'h4300);
  assign when_VecAlu_l309_3 = (_zz_when_VecAlu_l305_3[14 : 0] < 15'h4480);
  assign when_VecAlu_l310_3 = (_zz_when_VecAlu_l305_3[14 : 0] < 15'h4580);
  assign when_VecAlu_l311_3 = (_zz_when_VecAlu_l305_3[14 : 0] < 15'h4680);
  assign when_VecAlu_l312_3 = (_zz_when_VecAlu_l305_3[14 : 0] < 15'h4780);
  assign _zz_cast_f16_i4_result_3_2 = 4'b1000;
  always @(*) begin
    if(when_VecAlu_l317_3) begin
      _zz_cast_f16_i4_result_3_1 = ((_zz_cast_f16_i4_result_3 < _zz_cast_f16_i4_result_3_2) ? _zz_cast_f16_i4_result_3 : _zz_cast_f16_i4_result_3_2);
    end else begin
      _zz_cast_f16_i4_result_3_1 = ((_zz_cast_f16_i4_result_3 < _zz_cast_f16_i4_result_3_3) ? _zz_cast_f16_i4_result_3 : _zz_cast_f16_i4_result_3_3);
    end
  end

  assign _zz_cast_f16_i4_result_3_3 = 4'b0111;
  always @(*) begin
    if(when_VecAlu_l329_3) begin
      _zz_cast_f16_i4_result_3_4 = 16'h0;
    end else begin
      if(when_VecAlu_l317_3) begin
        _zz_cast_f16_i4_result_3_4 = (- _zz__zz_cast_f16_i4_result_3_4);
      end else begin
        _zz_cast_f16_i4_result_3_4 = _zz__zz_cast_f16_i4_result_3_4_2;
      end
    end
  end

  assign cast_f16_i4_result_3 = _zz_cast_f16_i4_result_3_4;
  assign when_VecAlu_l317_4 = a_lanes_4[15];
  assign when_VecAlu_l329_4 = (a_lanes_4[14 : 0] == 15'h0);
  assign _zz_when_VecAlu_l305_4 = {1'b0,a_lanes_4[14 : 0]};
  always @(*) begin
    _zz_cast_f16_i4_result_4 = 4'b1000;
    if(when_VecAlu_l305_4) begin
      _zz_cast_f16_i4_result_4 = 4'b0000;
    end else begin
      if(when_VecAlu_l306_4) begin
        _zz_cast_f16_i4_result_4 = 4'b0001;
      end else begin
        if(when_VecAlu_l307_4) begin
          _zz_cast_f16_i4_result_4 = 4'b0010;
        end else begin
          if(when_VecAlu_l308_4) begin
            _zz_cast_f16_i4_result_4 = 4'b0011;
          end else begin
            if(when_VecAlu_l309_4) begin
              _zz_cast_f16_i4_result_4 = 4'b0100;
            end else begin
              if(when_VecAlu_l310_4) begin
                _zz_cast_f16_i4_result_4 = 4'b0101;
              end else begin
                if(when_VecAlu_l311_4) begin
                  _zz_cast_f16_i4_result_4 = 4'b0110;
                end else begin
                  if(when_VecAlu_l312_4) begin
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

  assign when_VecAlu_l305_4 = (_zz_when_VecAlu_l305_4[14 : 0] < 15'h3800);
  assign when_VecAlu_l306_4 = (_zz_when_VecAlu_l305_4[14 : 0] < 15'h3e00);
  assign when_VecAlu_l307_4 = (_zz_when_VecAlu_l305_4[14 : 0] < 15'h4100);
  assign when_VecAlu_l308_4 = (_zz_when_VecAlu_l305_4[14 : 0] < 15'h4300);
  assign when_VecAlu_l309_4 = (_zz_when_VecAlu_l305_4[14 : 0] < 15'h4480);
  assign when_VecAlu_l310_4 = (_zz_when_VecAlu_l305_4[14 : 0] < 15'h4580);
  assign when_VecAlu_l311_4 = (_zz_when_VecAlu_l305_4[14 : 0] < 15'h4680);
  assign when_VecAlu_l312_4 = (_zz_when_VecAlu_l305_4[14 : 0] < 15'h4780);
  assign _zz_cast_f16_i4_result_4_2 = 4'b1000;
  always @(*) begin
    if(when_VecAlu_l317_4) begin
      _zz_cast_f16_i4_result_4_1 = ((_zz_cast_f16_i4_result_4 < _zz_cast_f16_i4_result_4_2) ? _zz_cast_f16_i4_result_4 : _zz_cast_f16_i4_result_4_2);
    end else begin
      _zz_cast_f16_i4_result_4_1 = ((_zz_cast_f16_i4_result_4 < _zz_cast_f16_i4_result_4_3) ? _zz_cast_f16_i4_result_4 : _zz_cast_f16_i4_result_4_3);
    end
  end

  assign _zz_cast_f16_i4_result_4_3 = 4'b0111;
  always @(*) begin
    if(when_VecAlu_l329_4) begin
      _zz_cast_f16_i4_result_4_4 = 16'h0;
    end else begin
      if(when_VecAlu_l317_4) begin
        _zz_cast_f16_i4_result_4_4 = (- _zz__zz_cast_f16_i4_result_4_4);
      end else begin
        _zz_cast_f16_i4_result_4_4 = _zz__zz_cast_f16_i4_result_4_4_2;
      end
    end
  end

  assign cast_f16_i4_result_4 = _zz_cast_f16_i4_result_4_4;
  assign when_VecAlu_l317_5 = a_lanes_5[15];
  assign when_VecAlu_l329_5 = (a_lanes_5[14 : 0] == 15'h0);
  assign _zz_when_VecAlu_l305_5 = {1'b0,a_lanes_5[14 : 0]};
  always @(*) begin
    _zz_cast_f16_i4_result_5 = 4'b1000;
    if(when_VecAlu_l305_5) begin
      _zz_cast_f16_i4_result_5 = 4'b0000;
    end else begin
      if(when_VecAlu_l306_5) begin
        _zz_cast_f16_i4_result_5 = 4'b0001;
      end else begin
        if(when_VecAlu_l307_5) begin
          _zz_cast_f16_i4_result_5 = 4'b0010;
        end else begin
          if(when_VecAlu_l308_5) begin
            _zz_cast_f16_i4_result_5 = 4'b0011;
          end else begin
            if(when_VecAlu_l309_5) begin
              _zz_cast_f16_i4_result_5 = 4'b0100;
            end else begin
              if(when_VecAlu_l310_5) begin
                _zz_cast_f16_i4_result_5 = 4'b0101;
              end else begin
                if(when_VecAlu_l311_5) begin
                  _zz_cast_f16_i4_result_5 = 4'b0110;
                end else begin
                  if(when_VecAlu_l312_5) begin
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

  assign when_VecAlu_l305_5 = (_zz_when_VecAlu_l305_5[14 : 0] < 15'h3800);
  assign when_VecAlu_l306_5 = (_zz_when_VecAlu_l305_5[14 : 0] < 15'h3e00);
  assign when_VecAlu_l307_5 = (_zz_when_VecAlu_l305_5[14 : 0] < 15'h4100);
  assign when_VecAlu_l308_5 = (_zz_when_VecAlu_l305_5[14 : 0] < 15'h4300);
  assign when_VecAlu_l309_5 = (_zz_when_VecAlu_l305_5[14 : 0] < 15'h4480);
  assign when_VecAlu_l310_5 = (_zz_when_VecAlu_l305_5[14 : 0] < 15'h4580);
  assign when_VecAlu_l311_5 = (_zz_when_VecAlu_l305_5[14 : 0] < 15'h4680);
  assign when_VecAlu_l312_5 = (_zz_when_VecAlu_l305_5[14 : 0] < 15'h4780);
  assign _zz_cast_f16_i4_result_5_2 = 4'b1000;
  always @(*) begin
    if(when_VecAlu_l317_5) begin
      _zz_cast_f16_i4_result_5_1 = ((_zz_cast_f16_i4_result_5 < _zz_cast_f16_i4_result_5_2) ? _zz_cast_f16_i4_result_5 : _zz_cast_f16_i4_result_5_2);
    end else begin
      _zz_cast_f16_i4_result_5_1 = ((_zz_cast_f16_i4_result_5 < _zz_cast_f16_i4_result_5_3) ? _zz_cast_f16_i4_result_5 : _zz_cast_f16_i4_result_5_3);
    end
  end

  assign _zz_cast_f16_i4_result_5_3 = 4'b0111;
  always @(*) begin
    if(when_VecAlu_l329_5) begin
      _zz_cast_f16_i4_result_5_4 = 16'h0;
    end else begin
      if(when_VecAlu_l317_5) begin
        _zz_cast_f16_i4_result_5_4 = (- _zz__zz_cast_f16_i4_result_5_4);
      end else begin
        _zz_cast_f16_i4_result_5_4 = _zz__zz_cast_f16_i4_result_5_4_2;
      end
    end
  end

  assign cast_f16_i4_result_5 = _zz_cast_f16_i4_result_5_4;
  assign when_VecAlu_l317_6 = a_lanes_6[15];
  assign when_VecAlu_l329_6 = (a_lanes_6[14 : 0] == 15'h0);
  assign _zz_when_VecAlu_l305_6 = {1'b0,a_lanes_6[14 : 0]};
  always @(*) begin
    _zz_cast_f16_i4_result_6 = 4'b1000;
    if(when_VecAlu_l305_6) begin
      _zz_cast_f16_i4_result_6 = 4'b0000;
    end else begin
      if(when_VecAlu_l306_6) begin
        _zz_cast_f16_i4_result_6 = 4'b0001;
      end else begin
        if(when_VecAlu_l307_6) begin
          _zz_cast_f16_i4_result_6 = 4'b0010;
        end else begin
          if(when_VecAlu_l308_6) begin
            _zz_cast_f16_i4_result_6 = 4'b0011;
          end else begin
            if(when_VecAlu_l309_6) begin
              _zz_cast_f16_i4_result_6 = 4'b0100;
            end else begin
              if(when_VecAlu_l310_6) begin
                _zz_cast_f16_i4_result_6 = 4'b0101;
              end else begin
                if(when_VecAlu_l311_6) begin
                  _zz_cast_f16_i4_result_6 = 4'b0110;
                end else begin
                  if(when_VecAlu_l312_6) begin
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

  assign when_VecAlu_l305_6 = (_zz_when_VecAlu_l305_6[14 : 0] < 15'h3800);
  assign when_VecAlu_l306_6 = (_zz_when_VecAlu_l305_6[14 : 0] < 15'h3e00);
  assign when_VecAlu_l307_6 = (_zz_when_VecAlu_l305_6[14 : 0] < 15'h4100);
  assign when_VecAlu_l308_6 = (_zz_when_VecAlu_l305_6[14 : 0] < 15'h4300);
  assign when_VecAlu_l309_6 = (_zz_when_VecAlu_l305_6[14 : 0] < 15'h4480);
  assign when_VecAlu_l310_6 = (_zz_when_VecAlu_l305_6[14 : 0] < 15'h4580);
  assign when_VecAlu_l311_6 = (_zz_when_VecAlu_l305_6[14 : 0] < 15'h4680);
  assign when_VecAlu_l312_6 = (_zz_when_VecAlu_l305_6[14 : 0] < 15'h4780);
  assign _zz_cast_f16_i4_result_6_2 = 4'b1000;
  always @(*) begin
    if(when_VecAlu_l317_6) begin
      _zz_cast_f16_i4_result_6_1 = ((_zz_cast_f16_i4_result_6 < _zz_cast_f16_i4_result_6_2) ? _zz_cast_f16_i4_result_6 : _zz_cast_f16_i4_result_6_2);
    end else begin
      _zz_cast_f16_i4_result_6_1 = ((_zz_cast_f16_i4_result_6 < _zz_cast_f16_i4_result_6_3) ? _zz_cast_f16_i4_result_6 : _zz_cast_f16_i4_result_6_3);
    end
  end

  assign _zz_cast_f16_i4_result_6_3 = 4'b0111;
  always @(*) begin
    if(when_VecAlu_l329_6) begin
      _zz_cast_f16_i4_result_6_4 = 16'h0;
    end else begin
      if(when_VecAlu_l317_6) begin
        _zz_cast_f16_i4_result_6_4 = (- _zz__zz_cast_f16_i4_result_6_4);
      end else begin
        _zz_cast_f16_i4_result_6_4 = _zz__zz_cast_f16_i4_result_6_4_2;
      end
    end
  end

  assign cast_f16_i4_result_6 = _zz_cast_f16_i4_result_6_4;
  assign when_VecAlu_l317_7 = a_lanes_7[15];
  assign when_VecAlu_l329_7 = (a_lanes_7[14 : 0] == 15'h0);
  assign _zz_when_VecAlu_l305_7 = {1'b0,a_lanes_7[14 : 0]};
  always @(*) begin
    _zz_cast_f16_i4_result_7 = 4'b1000;
    if(when_VecAlu_l305_7) begin
      _zz_cast_f16_i4_result_7 = 4'b0000;
    end else begin
      if(when_VecAlu_l306_7) begin
        _zz_cast_f16_i4_result_7 = 4'b0001;
      end else begin
        if(when_VecAlu_l307_7) begin
          _zz_cast_f16_i4_result_7 = 4'b0010;
        end else begin
          if(when_VecAlu_l308_7) begin
            _zz_cast_f16_i4_result_7 = 4'b0011;
          end else begin
            if(when_VecAlu_l309_7) begin
              _zz_cast_f16_i4_result_7 = 4'b0100;
            end else begin
              if(when_VecAlu_l310_7) begin
                _zz_cast_f16_i4_result_7 = 4'b0101;
              end else begin
                if(when_VecAlu_l311_7) begin
                  _zz_cast_f16_i4_result_7 = 4'b0110;
                end else begin
                  if(when_VecAlu_l312_7) begin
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

  assign when_VecAlu_l305_7 = (_zz_when_VecAlu_l305_7[14 : 0] < 15'h3800);
  assign when_VecAlu_l306_7 = (_zz_when_VecAlu_l305_7[14 : 0] < 15'h3e00);
  assign when_VecAlu_l307_7 = (_zz_when_VecAlu_l305_7[14 : 0] < 15'h4100);
  assign when_VecAlu_l308_7 = (_zz_when_VecAlu_l305_7[14 : 0] < 15'h4300);
  assign when_VecAlu_l309_7 = (_zz_when_VecAlu_l305_7[14 : 0] < 15'h4480);
  assign when_VecAlu_l310_7 = (_zz_when_VecAlu_l305_7[14 : 0] < 15'h4580);
  assign when_VecAlu_l311_7 = (_zz_when_VecAlu_l305_7[14 : 0] < 15'h4680);
  assign when_VecAlu_l312_7 = (_zz_when_VecAlu_l305_7[14 : 0] < 15'h4780);
  assign _zz_cast_f16_i4_result_7_2 = 4'b1000;
  always @(*) begin
    if(when_VecAlu_l317_7) begin
      _zz_cast_f16_i4_result_7_1 = ((_zz_cast_f16_i4_result_7 < _zz_cast_f16_i4_result_7_2) ? _zz_cast_f16_i4_result_7 : _zz_cast_f16_i4_result_7_2);
    end else begin
      _zz_cast_f16_i4_result_7_1 = ((_zz_cast_f16_i4_result_7 < _zz_cast_f16_i4_result_7_3) ? _zz_cast_f16_i4_result_7 : _zz_cast_f16_i4_result_7_3);
    end
  end

  assign _zz_cast_f16_i4_result_7_3 = 4'b0111;
  always @(*) begin
    if(when_VecAlu_l329_7) begin
      _zz_cast_f16_i4_result_7_4 = 16'h0;
    end else begin
      if(when_VecAlu_l317_7) begin
        _zz_cast_f16_i4_result_7_4 = (- _zz__zz_cast_f16_i4_result_7_4);
      end else begin
        _zz_cast_f16_i4_result_7_4 = _zz__zz_cast_f16_i4_result_7_4_2;
      end
    end
  end

  assign cast_f16_i4_result_7 = _zz_cast_f16_i4_result_7_4;
  assign _zz_when_Fp16Ops_l188 = (((a_lanes_0[14 : 10] == 5'h0) && (a_lanes_0[9 : 0] != 10'h0)) ? {a_lanes_0[15],15'h0} : a_lanes_0);
  assign _zz_when_Fp16Ops_l190 = (((b_lanes_0[14 : 10] == 5'h0) && (b_lanes_0[9 : 0] != 10'h0)) ? {b_lanes_0[15],15'h0} : b_lanes_0);
  assign _zz_when_Fp16Ops_l177 = _zz_when_Fp16Ops_l188[15];
  assign _zz_when_Fp16Ops_l177_1 = _zz_when_Fp16Ops_l190[15];
  assign _zz_when_Fp16Ops_l217 = _zz_when_Fp16Ops_l188[14 : 10];
  assign _zz_when_Fp16Ops_l217_1 = _zz_when_Fp16Ops_l190[14 : 10];
  assign when_Fp16Ops_l188 = (_zz_when_Fp16Ops_l188[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190 = (_zz_when_Fp16Ops_l190[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182 = ((_zz_when_Fp16Ops_l188[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184 = ((_zz_when_Fp16Ops_l190[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174 = (((_zz_when_Fp16Ops_l188[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174) begin
      _zz_add_result_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176) begin
        if(when_Fp16Ops_l177) begin
          _zz_add_result_0 = 16'h7e00;
        end else begin
          _zz_add_result_0 = _zz_when_Fp16Ops_l188;
        end
      end else begin
        if(when_Fp16Ops_l182) begin
          _zz_add_result_0 = _zz_when_Fp16Ops_l188;
        end else begin
          if(when_Fp16Ops_l184) begin
            _zz_add_result_0 = _zz_when_Fp16Ops_l190;
          end else begin
            if(when_Fp16Ops_l186) begin
              _zz_add_result_0 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188) begin
                _zz_add_result_0 = _zz_when_Fp16Ops_l190;
              end else begin
                if(when_Fp16Ops_l190) begin
                  _zz_add_result_0 = _zz_when_Fp16Ops_l188;
                end else begin
                  if(when_Fp16Ops_l236) begin
                    _zz_add_result_0 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308) begin
                      _zz_add_result_0 = {{_zz_when_Fp16Ops_l228_3,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310) begin
                        _zz_add_result_0 = {_zz_when_Fp16Ops_l228_3,15'h0};
                      end else begin
                        _zz_add_result_0 = {{_zz_when_Fp16Ops_l228_3,_zz__zz_add_result_0},_zz_add_result_0_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l177 = (_zz_when_Fp16Ops_l177 != _zz_when_Fp16Ops_l177_1);
  assign _zz_when_Fp16Ops_l228 = {1'b1,_zz_when_Fp16Ops_l188[9 : 0]};
  assign _zz_when_Fp16Ops_l228_1 = {1'b1,_zz_when_Fp16Ops_l190[9 : 0]};
  assign _zz_when_Fp16Ops_l228_2 = ((_zz_when_Fp16Ops_l217 < _zz_when_Fp16Ops_l217_1) || ((_zz_when_Fp16Ops_l217_1 == _zz_when_Fp16Ops_l217) && (_zz_when_Fp16Ops_l228 < _zz_when_Fp16Ops_l228_1)));
  assign _zz_when_Fp16Ops_l228_3 = (_zz_when_Fp16Ops_l228_2 ? _zz_when_Fp16Ops_l177_1 : _zz_when_Fp16Ops_l177);
  assign _zz_when_Fp16Ops_l217_2 = (_zz_when_Fp16Ops_l228_2 ? _zz_when_Fp16Ops_l217_1 : _zz_when_Fp16Ops_l217);
  assign _zz_when_Fp16Ops_l217_3 = (_zz_when_Fp16Ops_l217_2 - (_zz_when_Fp16Ops_l228_2 ? _zz_when_Fp16Ops_l217 : _zz_when_Fp16Ops_l217_1));
  assign _zz_when_Fp16Ops_l236 = {(_zz_when_Fp16Ops_l228_2 ? _zz_when_Fp16Ops_l228_1 : _zz_when_Fp16Ops_l228),2'b00};
  assign when_Fp16Ops_l217 = (5'h0d <= _zz_when_Fp16Ops_l217_3);
  always @(*) begin
    if(when_Fp16Ops_l217) begin
      _zz_when_Fp16Ops_l236_1 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_1 = ({(_zz_when_Fp16Ops_l228_2 ? _zz_when_Fp16Ops_l228 : _zz_when_Fp16Ops_l228_1),2'b00} >>> _zz_when_Fp16Ops_l217_3);
    end
  end

  assign when_Fp16Ops_l228 = (_zz_when_Fp16Ops_l228_3 != (_zz_when_Fp16Ops_l228_2 ? _zz_when_Fp16Ops_l177 : _zz_when_Fp16Ops_l177_1));
  always @(*) begin
    if(when_Fp16Ops_l228) begin
      _zz_when_Fp16Ops_l236_2 = (_zz__zz_when_Fp16Ops_l236_2 - _zz__zz_when_Fp16Ops_l236_2_1);
    end else begin
      _zz_when_Fp16Ops_l236_2 = (_zz__zz_when_Fp16Ops_l236_2_2 + _zz__zz_when_Fp16Ops_l236_2_3);
    end
  end

  assign when_Fp16Ops_l236 = (_zz_when_Fp16Ops_l236_2 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l276 = 4'b0000;
    if(when_Fp16Ops_l248) begin
      switch_Fp16Ops_l276 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l249) begin
        switch_Fp16Ops_l276 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l250) begin
          switch_Fp16Ops_l276 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l251) begin
            switch_Fp16Ops_l276 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l252) begin
              switch_Fp16Ops_l276 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l253) begin
                switch_Fp16Ops_l276 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l254) begin
                  switch_Fp16Ops_l276 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l255) begin
                    switch_Fp16Ops_l276 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l256) begin
                      switch_Fp16Ops_l276 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l257) begin
                        switch_Fp16Ops_l276 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l258) begin
                          switch_Fp16Ops_l276 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l259) begin
                            switch_Fp16Ops_l276 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l260) begin
                              switch_Fp16Ops_l276 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l276 = 4'b0000;
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l248 = _zz_when_Fp16Ops_l236_2[13];
  assign when_Fp16Ops_l249 = _zz_when_Fp16Ops_l236_2[12];
  assign when_Fp16Ops_l250 = _zz_when_Fp16Ops_l236_2[11];
  assign when_Fp16Ops_l251 = _zz_when_Fp16Ops_l236_2[10];
  assign when_Fp16Ops_l252 = _zz_when_Fp16Ops_l236_2[9];
  assign when_Fp16Ops_l253 = _zz_when_Fp16Ops_l236_2[8];
  assign when_Fp16Ops_l254 = _zz_when_Fp16Ops_l236_2[7];
  assign when_Fp16Ops_l255 = _zz_when_Fp16Ops_l236_2[6];
  assign when_Fp16Ops_l256 = _zz_when_Fp16Ops_l236_2[5];
  assign when_Fp16Ops_l257 = _zz_when_Fp16Ops_l236_2[4];
  assign when_Fp16Ops_l258 = _zz_when_Fp16Ops_l236_2[3];
  assign when_Fp16Ops_l259 = _zz_when_Fp16Ops_l236_2[2];
  assign when_Fp16Ops_l260 = _zz_when_Fp16Ops_l236_2[1];
  always @(*) begin
    case(switch_Fp16Ops_l276)
      4'b1101 : begin
        _zz_when_Fp16Ops_l302 = (_zz_when_Fp16Ops_l236_2 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l302 = _zz_when_Fp16Ops_l236_2;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l302 = (_zz_when_Fp16Ops_l236_2 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l302 = (_zz_when_Fp16Ops_l236_2 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l302 = (_zz_when_Fp16Ops_l236_2 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l302 = (_zz_when_Fp16Ops_l236_2 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l302 = (_zz_when_Fp16Ops_l236_2 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l302 = (_zz_when_Fp16Ops_l236_2 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l302 = (_zz_when_Fp16Ops_l236_2 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l302 = (_zz_when_Fp16Ops_l236_2 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l302 = (_zz_when_Fp16Ops_l236_2 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l302 = (_zz_when_Fp16Ops_l236_2 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l302 = (_zz_when_Fp16Ops_l236_2 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l302 = (_zz_when_Fp16Ops_l236_2 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l302_1 = (_zz__zz_when_Fp16Ops_l302_1 + _zz__zz_when_Fp16Ops_l302_1_2);
  assign when_Fp16Ops_l302 = _zz_when_Fp16Ops_l302_1[10];
  assign _zz_when_Fp16Ops_l308 = ($signed(_zz__zz_when_Fp16Ops_l308) + $signed(_zz__zz_when_Fp16Ops_l308_6));
  always @(*) begin
    if(when_Fp16Ops_l302) begin
      _zz_add_result_0_1 = 10'h0;
    end else begin
      _zz_add_result_0_1 = _zz_when_Fp16Ops_l302_1[9 : 0];
    end
  end

  assign when_Fp16Ops_l308 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308));
  assign when_Fp16Ops_l310 = ($signed(_zz_when_Fp16Ops_l308) <= $signed(8'h0));
  assign when_Fp16Ops_l176 = (when_Fp16Ops_l182 && when_Fp16Ops_l184);
  assign when_Fp16Ops_l186 = (when_Fp16Ops_l188 && when_Fp16Ops_l190);
  assign add_result_0 = _zz_add_result_0;
  assign _zz_when_Fp16Ops_l190_1 = {(! b_lanes_0[15]),b_lanes_0[14 : 0]};
  assign _zz_when_Fp16Ops_l188_1 = (((a_lanes_0[14 : 10] == 5'h0) && (a_lanes_0[9 : 0] != 10'h0)) ? {a_lanes_0[15],15'h0} : a_lanes_0);
  assign _zz_when_Fp16Ops_l190_2 = (((_zz_when_Fp16Ops_l190_1[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l190_1[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l190_1[15],15'h0} : _zz_when_Fp16Ops_l190_1);
  assign _zz_when_Fp16Ops_l177_2 = _zz_when_Fp16Ops_l188_1[15];
  assign _zz_when_Fp16Ops_l177_3 = _zz_when_Fp16Ops_l190_2[15];
  assign _zz_when_Fp16Ops_l217_4 = _zz_when_Fp16Ops_l188_1[14 : 10];
  assign _zz_when_Fp16Ops_l217_5 = _zz_when_Fp16Ops_l190_2[14 : 10];
  assign when_Fp16Ops_l188_1 = (_zz_when_Fp16Ops_l188_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_1 = (_zz_when_Fp16Ops_l190_2[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_1 = ((_zz_when_Fp16Ops_l188_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_1 = ((_zz_when_Fp16Ops_l190_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_1 = (((_zz_when_Fp16Ops_l188_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_1[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_2[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_1) begin
      _zz_sub_result_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_1) begin
        if(when_Fp16Ops_l177_1) begin
          _zz_sub_result_0 = 16'h7e00;
        end else begin
          _zz_sub_result_0 = _zz_when_Fp16Ops_l188_1;
        end
      end else begin
        if(when_Fp16Ops_l182_1) begin
          _zz_sub_result_0 = _zz_when_Fp16Ops_l188_1;
        end else begin
          if(when_Fp16Ops_l184_1) begin
            _zz_sub_result_0 = _zz_when_Fp16Ops_l190_2;
          end else begin
            if(when_Fp16Ops_l186_1) begin
              _zz_sub_result_0 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_1) begin
                _zz_sub_result_0 = _zz_when_Fp16Ops_l190_2;
              end else begin
                if(when_Fp16Ops_l190_1) begin
                  _zz_sub_result_0 = _zz_when_Fp16Ops_l188_1;
                end else begin
                  if(when_Fp16Ops_l236_1) begin
                    _zz_sub_result_0 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_1) begin
                      _zz_sub_result_0 = {{_zz_when_Fp16Ops_l228_7,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_1) begin
                        _zz_sub_result_0 = {_zz_when_Fp16Ops_l228_7,15'h0};
                      end else begin
                        _zz_sub_result_0 = {{_zz_when_Fp16Ops_l228_7,_zz__zz_sub_result_0},_zz_sub_result_0_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l177_1 = (_zz_when_Fp16Ops_l177_2 != _zz_when_Fp16Ops_l177_3);
  assign _zz_when_Fp16Ops_l228_4 = {1'b1,_zz_when_Fp16Ops_l188_1[9 : 0]};
  assign _zz_when_Fp16Ops_l228_5 = {1'b1,_zz_when_Fp16Ops_l190_2[9 : 0]};
  assign _zz_when_Fp16Ops_l228_6 = ((_zz_when_Fp16Ops_l217_4 < _zz_when_Fp16Ops_l217_5) || ((_zz_when_Fp16Ops_l217_5 == _zz_when_Fp16Ops_l217_4) && (_zz_when_Fp16Ops_l228_4 < _zz_when_Fp16Ops_l228_5)));
  assign _zz_when_Fp16Ops_l228_7 = (_zz_when_Fp16Ops_l228_6 ? _zz_when_Fp16Ops_l177_3 : _zz_when_Fp16Ops_l177_2);
  assign _zz_when_Fp16Ops_l217_6 = (_zz_when_Fp16Ops_l228_6 ? _zz_when_Fp16Ops_l217_5 : _zz_when_Fp16Ops_l217_4);
  assign _zz_when_Fp16Ops_l217_7 = (_zz_when_Fp16Ops_l217_6 - (_zz_when_Fp16Ops_l228_6 ? _zz_when_Fp16Ops_l217_4 : _zz_when_Fp16Ops_l217_5));
  assign _zz_when_Fp16Ops_l236_3 = {(_zz_when_Fp16Ops_l228_6 ? _zz_when_Fp16Ops_l228_5 : _zz_when_Fp16Ops_l228_4),2'b00};
  assign when_Fp16Ops_l217_1 = (5'h0d <= _zz_when_Fp16Ops_l217_7);
  always @(*) begin
    if(when_Fp16Ops_l217_1) begin
      _zz_when_Fp16Ops_l236_4 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_4 = ({(_zz_when_Fp16Ops_l228_6 ? _zz_when_Fp16Ops_l228_4 : _zz_when_Fp16Ops_l228_5),2'b00} >>> _zz_when_Fp16Ops_l217_7);
    end
  end

  assign when_Fp16Ops_l228_1 = (_zz_when_Fp16Ops_l228_7 != (_zz_when_Fp16Ops_l228_6 ? _zz_when_Fp16Ops_l177_2 : _zz_when_Fp16Ops_l177_3));
  always @(*) begin
    if(when_Fp16Ops_l228_1) begin
      _zz_when_Fp16Ops_l236_5 = (_zz__zz_when_Fp16Ops_l236_5 - _zz__zz_when_Fp16Ops_l236_5_1);
    end else begin
      _zz_when_Fp16Ops_l236_5 = (_zz__zz_when_Fp16Ops_l236_5_2 + _zz__zz_when_Fp16Ops_l236_5_3);
    end
  end

  assign when_Fp16Ops_l236_1 = (_zz_when_Fp16Ops_l236_5 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l276_1 = 4'b0000;
    if(when_Fp16Ops_l248_1) begin
      switch_Fp16Ops_l276_1 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l249_1) begin
        switch_Fp16Ops_l276_1 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l250_1) begin
          switch_Fp16Ops_l276_1 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l251_1) begin
            switch_Fp16Ops_l276_1 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l252_1) begin
              switch_Fp16Ops_l276_1 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l253_1) begin
                switch_Fp16Ops_l276_1 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l254_1) begin
                  switch_Fp16Ops_l276_1 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l255_1) begin
                    switch_Fp16Ops_l276_1 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l256_1) begin
                      switch_Fp16Ops_l276_1 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l257_1) begin
                        switch_Fp16Ops_l276_1 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l258_1) begin
                          switch_Fp16Ops_l276_1 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l259_1) begin
                            switch_Fp16Ops_l276_1 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l260_1) begin
                              switch_Fp16Ops_l276_1 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l276_1 = 4'b0000;
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l248_1 = _zz_when_Fp16Ops_l236_5[13];
  assign when_Fp16Ops_l249_1 = _zz_when_Fp16Ops_l236_5[12];
  assign when_Fp16Ops_l250_1 = _zz_when_Fp16Ops_l236_5[11];
  assign when_Fp16Ops_l251_1 = _zz_when_Fp16Ops_l236_5[10];
  assign when_Fp16Ops_l252_1 = _zz_when_Fp16Ops_l236_5[9];
  assign when_Fp16Ops_l253_1 = _zz_when_Fp16Ops_l236_5[8];
  assign when_Fp16Ops_l254_1 = _zz_when_Fp16Ops_l236_5[7];
  assign when_Fp16Ops_l255_1 = _zz_when_Fp16Ops_l236_5[6];
  assign when_Fp16Ops_l256_1 = _zz_when_Fp16Ops_l236_5[5];
  assign when_Fp16Ops_l257_1 = _zz_when_Fp16Ops_l236_5[4];
  assign when_Fp16Ops_l258_1 = _zz_when_Fp16Ops_l236_5[3];
  assign when_Fp16Ops_l259_1 = _zz_when_Fp16Ops_l236_5[2];
  assign when_Fp16Ops_l260_1 = _zz_when_Fp16Ops_l236_5[1];
  always @(*) begin
    case(switch_Fp16Ops_l276_1)
      4'b1101 : begin
        _zz_when_Fp16Ops_l302_2 = (_zz_when_Fp16Ops_l236_5 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l302_2 = _zz_when_Fp16Ops_l236_5;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l302_2 = (_zz_when_Fp16Ops_l236_5 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l302_2 = (_zz_when_Fp16Ops_l236_5 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l302_2 = (_zz_when_Fp16Ops_l236_5 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l302_2 = (_zz_when_Fp16Ops_l236_5 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l302_2 = (_zz_when_Fp16Ops_l236_5 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l302_2 = (_zz_when_Fp16Ops_l236_5 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l302_2 = (_zz_when_Fp16Ops_l236_5 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l302_2 = (_zz_when_Fp16Ops_l236_5 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l302_2 = (_zz_when_Fp16Ops_l236_5 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l302_2 = (_zz_when_Fp16Ops_l236_5 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l302_2 = (_zz_when_Fp16Ops_l236_5 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l302_2 = (_zz_when_Fp16Ops_l236_5 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l302_3 = (_zz__zz_when_Fp16Ops_l302_3 + _zz__zz_when_Fp16Ops_l302_3_2);
  assign when_Fp16Ops_l302_1 = _zz_when_Fp16Ops_l302_3[10];
  assign _zz_when_Fp16Ops_l308_1 = ($signed(_zz__zz_when_Fp16Ops_l308_1_1) + $signed(_zz__zz_when_Fp16Ops_l308_1_7));
  always @(*) begin
    if(when_Fp16Ops_l302_1) begin
      _zz_sub_result_0_1 = 10'h0;
    end else begin
      _zz_sub_result_0_1 = _zz_when_Fp16Ops_l302_3[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_1 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_1));
  assign when_Fp16Ops_l310_1 = ($signed(_zz_when_Fp16Ops_l308_1) <= $signed(8'h0));
  assign when_Fp16Ops_l176_1 = (when_Fp16Ops_l182_1 && when_Fp16Ops_l184_1);
  assign when_Fp16Ops_l186_1 = (when_Fp16Ops_l188_1 && when_Fp16Ops_l190_1);
  assign sub_result_0 = _zz_sub_result_0;
  assign _zz_when_Fp16Ops_l80_16 = (((a_lanes_0[14 : 10] == 5'h0) && (a_lanes_0[9 : 0] != 10'h0)) ? {a_lanes_0[15],15'h0} : a_lanes_0);
  assign _zz_when_Fp16Ops_l80_17 = (((b_lanes_0[14 : 10] == 5'h0) && (b_lanes_0[9 : 0] != 10'h0)) ? {b_lanes_0[15],15'h0} : b_lanes_0);
  assign _zz_mul_result_0_1 = (_zz_when_Fp16Ops_l80_16[15] ^ _zz_when_Fp16Ops_l80_17[15]);
  assign _zz_when_Fp16Ops_l82_32 = (_zz_when_Fp16Ops_l80_16[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_33 = (_zz_when_Fp16Ops_l80_17[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_34 = ((_zz_when_Fp16Ops_l80_16[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_16[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_35 = ((_zz_when_Fp16Ops_l80_17[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_17[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_8 = (((_zz_when_Fp16Ops_l80_16[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_16[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_17[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_17[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_8) begin
      _zz_mul_result_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_8) begin
        _zz_mul_result_0 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_8) begin
          _zz_mul_result_0 = {{_zz_mul_result_0_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_8) begin
            _zz_mul_result_0 = {_zz_mul_result_0_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_8) begin
              _zz_mul_result_0 = {{_zz_mul_result_0_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_8) begin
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

  assign _zz_when_Fp16Ops_l112_8 = ({1'b1,_zz_when_Fp16Ops_l80_16[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_17[9 : 0]});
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
      _zz_mul_result_0_2 = 10'h0;
    end else begin
      _zz_mul_result_0_2 = _zz_when_Fp16Ops_l125_26[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_8 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_8));
  assign when_Fp16Ops_l134_8 = ($signed(_zz_when_Fp16Ops_l132_8) <= $signed(8'h0));
  assign when_Fp16Ops_l82_8 = ((_zz_when_Fp16Ops_l82_34 && _zz_when_Fp16Ops_l82_33) || (_zz_when_Fp16Ops_l82_32 && _zz_when_Fp16Ops_l82_35));
  assign when_Fp16Ops_l84_8 = (_zz_when_Fp16Ops_l82_34 || _zz_when_Fp16Ops_l82_35);
  assign when_Fp16Ops_l86_8 = (_zz_when_Fp16Ops_l82_32 || _zz_when_Fp16Ops_l82_33);
  assign mul_result_0 = _zz_mul_result_0;
  assign _zz_when_Fp16Ops_l188_2 = (((a_lanes_1[14 : 10] == 5'h0) && (a_lanes_1[9 : 0] != 10'h0)) ? {a_lanes_1[15],15'h0} : a_lanes_1);
  assign _zz_when_Fp16Ops_l190_3 = (((b_lanes_1[14 : 10] == 5'h0) && (b_lanes_1[9 : 0] != 10'h0)) ? {b_lanes_1[15],15'h0} : b_lanes_1);
  assign _zz_when_Fp16Ops_l177_4 = _zz_when_Fp16Ops_l188_2[15];
  assign _zz_when_Fp16Ops_l177_5 = _zz_when_Fp16Ops_l190_3[15];
  assign _zz_when_Fp16Ops_l217_8 = _zz_when_Fp16Ops_l188_2[14 : 10];
  assign _zz_when_Fp16Ops_l217_9 = _zz_when_Fp16Ops_l190_3[14 : 10];
  assign when_Fp16Ops_l188_2 = (_zz_when_Fp16Ops_l188_2[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_2 = (_zz_when_Fp16Ops_l190_3[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_2 = ((_zz_when_Fp16Ops_l188_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_2 = ((_zz_when_Fp16Ops_l190_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_2 = (((_zz_when_Fp16Ops_l188_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_2[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_3[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_2) begin
      _zz_add_result_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_2) begin
        if(when_Fp16Ops_l177_2) begin
          _zz_add_result_1 = 16'h7e00;
        end else begin
          _zz_add_result_1 = _zz_when_Fp16Ops_l188_2;
        end
      end else begin
        if(when_Fp16Ops_l182_2) begin
          _zz_add_result_1 = _zz_when_Fp16Ops_l188_2;
        end else begin
          if(when_Fp16Ops_l184_2) begin
            _zz_add_result_1 = _zz_when_Fp16Ops_l190_3;
          end else begin
            if(when_Fp16Ops_l186_2) begin
              _zz_add_result_1 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_2) begin
                _zz_add_result_1 = _zz_when_Fp16Ops_l190_3;
              end else begin
                if(when_Fp16Ops_l190_2) begin
                  _zz_add_result_1 = _zz_when_Fp16Ops_l188_2;
                end else begin
                  if(when_Fp16Ops_l236_2) begin
                    _zz_add_result_1 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_2) begin
                      _zz_add_result_1 = {{_zz_when_Fp16Ops_l228_11,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_2) begin
                        _zz_add_result_1 = {_zz_when_Fp16Ops_l228_11,15'h0};
                      end else begin
                        _zz_add_result_1 = {{_zz_when_Fp16Ops_l228_11,_zz__zz_add_result_1},_zz_add_result_1_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l177_2 = (_zz_when_Fp16Ops_l177_4 != _zz_when_Fp16Ops_l177_5);
  assign _zz_when_Fp16Ops_l228_8 = {1'b1,_zz_when_Fp16Ops_l188_2[9 : 0]};
  assign _zz_when_Fp16Ops_l228_9 = {1'b1,_zz_when_Fp16Ops_l190_3[9 : 0]};
  assign _zz_when_Fp16Ops_l228_10 = ((_zz_when_Fp16Ops_l217_8 < _zz_when_Fp16Ops_l217_9) || ((_zz_when_Fp16Ops_l217_9 == _zz_when_Fp16Ops_l217_8) && (_zz_when_Fp16Ops_l228_8 < _zz_when_Fp16Ops_l228_9)));
  assign _zz_when_Fp16Ops_l228_11 = (_zz_when_Fp16Ops_l228_10 ? _zz_when_Fp16Ops_l177_5 : _zz_when_Fp16Ops_l177_4);
  assign _zz_when_Fp16Ops_l217_10 = (_zz_when_Fp16Ops_l228_10 ? _zz_when_Fp16Ops_l217_9 : _zz_when_Fp16Ops_l217_8);
  assign _zz_when_Fp16Ops_l217_11 = (_zz_when_Fp16Ops_l217_10 - (_zz_when_Fp16Ops_l228_10 ? _zz_when_Fp16Ops_l217_8 : _zz_when_Fp16Ops_l217_9));
  assign _zz_when_Fp16Ops_l236_6 = {(_zz_when_Fp16Ops_l228_10 ? _zz_when_Fp16Ops_l228_9 : _zz_when_Fp16Ops_l228_8),2'b00};
  assign when_Fp16Ops_l217_2 = (5'h0d <= _zz_when_Fp16Ops_l217_11);
  always @(*) begin
    if(when_Fp16Ops_l217_2) begin
      _zz_when_Fp16Ops_l236_7 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_7 = ({(_zz_when_Fp16Ops_l228_10 ? _zz_when_Fp16Ops_l228_8 : _zz_when_Fp16Ops_l228_9),2'b00} >>> _zz_when_Fp16Ops_l217_11);
    end
  end

  assign when_Fp16Ops_l228_2 = (_zz_when_Fp16Ops_l228_11 != (_zz_when_Fp16Ops_l228_10 ? _zz_when_Fp16Ops_l177_4 : _zz_when_Fp16Ops_l177_5));
  always @(*) begin
    if(when_Fp16Ops_l228_2) begin
      _zz_when_Fp16Ops_l236_8 = (_zz__zz_when_Fp16Ops_l236_8 - _zz__zz_when_Fp16Ops_l236_8_1);
    end else begin
      _zz_when_Fp16Ops_l236_8 = (_zz__zz_when_Fp16Ops_l236_8_2 + _zz__zz_when_Fp16Ops_l236_8_3);
    end
  end

  assign when_Fp16Ops_l236_2 = (_zz_when_Fp16Ops_l236_8 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l276_2 = 4'b0000;
    if(when_Fp16Ops_l248_2) begin
      switch_Fp16Ops_l276_2 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l249_2) begin
        switch_Fp16Ops_l276_2 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l250_2) begin
          switch_Fp16Ops_l276_2 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l251_2) begin
            switch_Fp16Ops_l276_2 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l252_2) begin
              switch_Fp16Ops_l276_2 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l253_2) begin
                switch_Fp16Ops_l276_2 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l254_2) begin
                  switch_Fp16Ops_l276_2 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l255_2) begin
                    switch_Fp16Ops_l276_2 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l256_2) begin
                      switch_Fp16Ops_l276_2 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l257_2) begin
                        switch_Fp16Ops_l276_2 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l258_2) begin
                          switch_Fp16Ops_l276_2 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l259_2) begin
                            switch_Fp16Ops_l276_2 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l260_2) begin
                              switch_Fp16Ops_l276_2 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l276_2 = 4'b0000;
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l248_2 = _zz_when_Fp16Ops_l236_8[13];
  assign when_Fp16Ops_l249_2 = _zz_when_Fp16Ops_l236_8[12];
  assign when_Fp16Ops_l250_2 = _zz_when_Fp16Ops_l236_8[11];
  assign when_Fp16Ops_l251_2 = _zz_when_Fp16Ops_l236_8[10];
  assign when_Fp16Ops_l252_2 = _zz_when_Fp16Ops_l236_8[9];
  assign when_Fp16Ops_l253_2 = _zz_when_Fp16Ops_l236_8[8];
  assign when_Fp16Ops_l254_2 = _zz_when_Fp16Ops_l236_8[7];
  assign when_Fp16Ops_l255_2 = _zz_when_Fp16Ops_l236_8[6];
  assign when_Fp16Ops_l256_2 = _zz_when_Fp16Ops_l236_8[5];
  assign when_Fp16Ops_l257_2 = _zz_when_Fp16Ops_l236_8[4];
  assign when_Fp16Ops_l258_2 = _zz_when_Fp16Ops_l236_8[3];
  assign when_Fp16Ops_l259_2 = _zz_when_Fp16Ops_l236_8[2];
  assign when_Fp16Ops_l260_2 = _zz_when_Fp16Ops_l236_8[1];
  always @(*) begin
    case(switch_Fp16Ops_l276_2)
      4'b1101 : begin
        _zz_when_Fp16Ops_l302_4 = (_zz_when_Fp16Ops_l236_8 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l302_4 = _zz_when_Fp16Ops_l236_8;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l302_4 = (_zz_when_Fp16Ops_l236_8 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l302_4 = (_zz_when_Fp16Ops_l236_8 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l302_4 = (_zz_when_Fp16Ops_l236_8 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l302_4 = (_zz_when_Fp16Ops_l236_8 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l302_4 = (_zz_when_Fp16Ops_l236_8 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l302_4 = (_zz_when_Fp16Ops_l236_8 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l302_4 = (_zz_when_Fp16Ops_l236_8 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l302_4 = (_zz_when_Fp16Ops_l236_8 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l302_4 = (_zz_when_Fp16Ops_l236_8 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l302_4 = (_zz_when_Fp16Ops_l236_8 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l302_4 = (_zz_when_Fp16Ops_l236_8 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l302_4 = (_zz_when_Fp16Ops_l236_8 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l302_5 = (_zz__zz_when_Fp16Ops_l302_5 + _zz__zz_when_Fp16Ops_l302_5_2);
  assign when_Fp16Ops_l302_2 = _zz_when_Fp16Ops_l302_5[10];
  assign _zz_when_Fp16Ops_l308_2 = ($signed(_zz__zz_when_Fp16Ops_l308_2_1) + $signed(_zz__zz_when_Fp16Ops_l308_2_7));
  always @(*) begin
    if(when_Fp16Ops_l302_2) begin
      _zz_add_result_1_1 = 10'h0;
    end else begin
      _zz_add_result_1_1 = _zz_when_Fp16Ops_l302_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_2 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_2));
  assign when_Fp16Ops_l310_2 = ($signed(_zz_when_Fp16Ops_l308_2) <= $signed(8'h0));
  assign when_Fp16Ops_l176_2 = (when_Fp16Ops_l182_2 && when_Fp16Ops_l184_2);
  assign when_Fp16Ops_l186_2 = (when_Fp16Ops_l188_2 && when_Fp16Ops_l190_2);
  assign add_result_1 = _zz_add_result_1;
  assign _zz_when_Fp16Ops_l190_4 = {(! b_lanes_1[15]),b_lanes_1[14 : 0]};
  assign _zz_when_Fp16Ops_l188_3 = (((a_lanes_1[14 : 10] == 5'h0) && (a_lanes_1[9 : 0] != 10'h0)) ? {a_lanes_1[15],15'h0} : a_lanes_1);
  assign _zz_when_Fp16Ops_l190_5 = (((_zz_when_Fp16Ops_l190_4[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l190_4[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l190_4[15],15'h0} : _zz_when_Fp16Ops_l190_4);
  assign _zz_when_Fp16Ops_l177_6 = _zz_when_Fp16Ops_l188_3[15];
  assign _zz_when_Fp16Ops_l177_7 = _zz_when_Fp16Ops_l190_5[15];
  assign _zz_when_Fp16Ops_l217_12 = _zz_when_Fp16Ops_l188_3[14 : 10];
  assign _zz_when_Fp16Ops_l217_13 = _zz_when_Fp16Ops_l190_5[14 : 10];
  assign when_Fp16Ops_l188_3 = (_zz_when_Fp16Ops_l188_3[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_3 = (_zz_when_Fp16Ops_l190_5[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_3 = ((_zz_when_Fp16Ops_l188_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_3 = ((_zz_when_Fp16Ops_l190_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_3 = (((_zz_when_Fp16Ops_l188_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_3[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_5[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_3) begin
      _zz_sub_result_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_3) begin
        if(when_Fp16Ops_l177_3) begin
          _zz_sub_result_1 = 16'h7e00;
        end else begin
          _zz_sub_result_1 = _zz_when_Fp16Ops_l188_3;
        end
      end else begin
        if(when_Fp16Ops_l182_3) begin
          _zz_sub_result_1 = _zz_when_Fp16Ops_l188_3;
        end else begin
          if(when_Fp16Ops_l184_3) begin
            _zz_sub_result_1 = _zz_when_Fp16Ops_l190_5;
          end else begin
            if(when_Fp16Ops_l186_3) begin
              _zz_sub_result_1 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_3) begin
                _zz_sub_result_1 = _zz_when_Fp16Ops_l190_5;
              end else begin
                if(when_Fp16Ops_l190_3) begin
                  _zz_sub_result_1 = _zz_when_Fp16Ops_l188_3;
                end else begin
                  if(when_Fp16Ops_l236_3) begin
                    _zz_sub_result_1 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_3) begin
                      _zz_sub_result_1 = {{_zz_when_Fp16Ops_l228_15,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_3) begin
                        _zz_sub_result_1 = {_zz_when_Fp16Ops_l228_15,15'h0};
                      end else begin
                        _zz_sub_result_1 = {{_zz_when_Fp16Ops_l228_15,_zz__zz_sub_result_1},_zz_sub_result_1_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l177_3 = (_zz_when_Fp16Ops_l177_6 != _zz_when_Fp16Ops_l177_7);
  assign _zz_when_Fp16Ops_l228_12 = {1'b1,_zz_when_Fp16Ops_l188_3[9 : 0]};
  assign _zz_when_Fp16Ops_l228_13 = {1'b1,_zz_when_Fp16Ops_l190_5[9 : 0]};
  assign _zz_when_Fp16Ops_l228_14 = ((_zz_when_Fp16Ops_l217_12 < _zz_when_Fp16Ops_l217_13) || ((_zz_when_Fp16Ops_l217_13 == _zz_when_Fp16Ops_l217_12) && (_zz_when_Fp16Ops_l228_12 < _zz_when_Fp16Ops_l228_13)));
  assign _zz_when_Fp16Ops_l228_15 = (_zz_when_Fp16Ops_l228_14 ? _zz_when_Fp16Ops_l177_7 : _zz_when_Fp16Ops_l177_6);
  assign _zz_when_Fp16Ops_l217_14 = (_zz_when_Fp16Ops_l228_14 ? _zz_when_Fp16Ops_l217_13 : _zz_when_Fp16Ops_l217_12);
  assign _zz_when_Fp16Ops_l217_15 = (_zz_when_Fp16Ops_l217_14 - (_zz_when_Fp16Ops_l228_14 ? _zz_when_Fp16Ops_l217_12 : _zz_when_Fp16Ops_l217_13));
  assign _zz_when_Fp16Ops_l236_9 = {(_zz_when_Fp16Ops_l228_14 ? _zz_when_Fp16Ops_l228_13 : _zz_when_Fp16Ops_l228_12),2'b00};
  assign when_Fp16Ops_l217_3 = (5'h0d <= _zz_when_Fp16Ops_l217_15);
  always @(*) begin
    if(when_Fp16Ops_l217_3) begin
      _zz_when_Fp16Ops_l236_10 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_10 = ({(_zz_when_Fp16Ops_l228_14 ? _zz_when_Fp16Ops_l228_12 : _zz_when_Fp16Ops_l228_13),2'b00} >>> _zz_when_Fp16Ops_l217_15);
    end
  end

  assign when_Fp16Ops_l228_3 = (_zz_when_Fp16Ops_l228_15 != (_zz_when_Fp16Ops_l228_14 ? _zz_when_Fp16Ops_l177_6 : _zz_when_Fp16Ops_l177_7));
  always @(*) begin
    if(when_Fp16Ops_l228_3) begin
      _zz_when_Fp16Ops_l236_11 = (_zz__zz_when_Fp16Ops_l236_11 - _zz__zz_when_Fp16Ops_l236_11_1);
    end else begin
      _zz_when_Fp16Ops_l236_11 = (_zz__zz_when_Fp16Ops_l236_11_2 + _zz__zz_when_Fp16Ops_l236_11_3);
    end
  end

  assign when_Fp16Ops_l236_3 = (_zz_when_Fp16Ops_l236_11 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l276_3 = 4'b0000;
    if(when_Fp16Ops_l248_3) begin
      switch_Fp16Ops_l276_3 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l249_3) begin
        switch_Fp16Ops_l276_3 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l250_3) begin
          switch_Fp16Ops_l276_3 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l251_3) begin
            switch_Fp16Ops_l276_3 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l252_3) begin
              switch_Fp16Ops_l276_3 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l253_3) begin
                switch_Fp16Ops_l276_3 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l254_3) begin
                  switch_Fp16Ops_l276_3 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l255_3) begin
                    switch_Fp16Ops_l276_3 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l256_3) begin
                      switch_Fp16Ops_l276_3 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l257_3) begin
                        switch_Fp16Ops_l276_3 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l258_3) begin
                          switch_Fp16Ops_l276_3 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l259_3) begin
                            switch_Fp16Ops_l276_3 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l260_3) begin
                              switch_Fp16Ops_l276_3 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l276_3 = 4'b0000;
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l248_3 = _zz_when_Fp16Ops_l236_11[13];
  assign when_Fp16Ops_l249_3 = _zz_when_Fp16Ops_l236_11[12];
  assign when_Fp16Ops_l250_3 = _zz_when_Fp16Ops_l236_11[11];
  assign when_Fp16Ops_l251_3 = _zz_when_Fp16Ops_l236_11[10];
  assign when_Fp16Ops_l252_3 = _zz_when_Fp16Ops_l236_11[9];
  assign when_Fp16Ops_l253_3 = _zz_when_Fp16Ops_l236_11[8];
  assign when_Fp16Ops_l254_3 = _zz_when_Fp16Ops_l236_11[7];
  assign when_Fp16Ops_l255_3 = _zz_when_Fp16Ops_l236_11[6];
  assign when_Fp16Ops_l256_3 = _zz_when_Fp16Ops_l236_11[5];
  assign when_Fp16Ops_l257_3 = _zz_when_Fp16Ops_l236_11[4];
  assign when_Fp16Ops_l258_3 = _zz_when_Fp16Ops_l236_11[3];
  assign when_Fp16Ops_l259_3 = _zz_when_Fp16Ops_l236_11[2];
  assign when_Fp16Ops_l260_3 = _zz_when_Fp16Ops_l236_11[1];
  always @(*) begin
    case(switch_Fp16Ops_l276_3)
      4'b1101 : begin
        _zz_when_Fp16Ops_l302_6 = (_zz_when_Fp16Ops_l236_11 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l302_6 = _zz_when_Fp16Ops_l236_11;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l302_6 = (_zz_when_Fp16Ops_l236_11 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l302_6 = (_zz_when_Fp16Ops_l236_11 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l302_6 = (_zz_when_Fp16Ops_l236_11 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l302_6 = (_zz_when_Fp16Ops_l236_11 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l302_6 = (_zz_when_Fp16Ops_l236_11 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l302_6 = (_zz_when_Fp16Ops_l236_11 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l302_6 = (_zz_when_Fp16Ops_l236_11 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l302_6 = (_zz_when_Fp16Ops_l236_11 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l302_6 = (_zz_when_Fp16Ops_l236_11 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l302_6 = (_zz_when_Fp16Ops_l236_11 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l302_6 = (_zz_when_Fp16Ops_l236_11 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l302_6 = (_zz_when_Fp16Ops_l236_11 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l302_7 = (_zz__zz_when_Fp16Ops_l302_7 + _zz__zz_when_Fp16Ops_l302_7_2);
  assign when_Fp16Ops_l302_3 = _zz_when_Fp16Ops_l302_7[10];
  assign _zz_when_Fp16Ops_l308_3 = ($signed(_zz__zz_when_Fp16Ops_l308_3_1) + $signed(_zz__zz_when_Fp16Ops_l308_3_7));
  always @(*) begin
    if(when_Fp16Ops_l302_3) begin
      _zz_sub_result_1_1 = 10'h0;
    end else begin
      _zz_sub_result_1_1 = _zz_when_Fp16Ops_l302_7[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_3 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_3));
  assign when_Fp16Ops_l310_3 = ($signed(_zz_when_Fp16Ops_l308_3) <= $signed(8'h0));
  assign when_Fp16Ops_l176_3 = (when_Fp16Ops_l182_3 && when_Fp16Ops_l184_3);
  assign when_Fp16Ops_l186_3 = (when_Fp16Ops_l188_3 && when_Fp16Ops_l190_3);
  assign sub_result_1 = _zz_sub_result_1;
  assign _zz_when_Fp16Ops_l80_18 = (((a_lanes_1[14 : 10] == 5'h0) && (a_lanes_1[9 : 0] != 10'h0)) ? {a_lanes_1[15],15'h0} : a_lanes_1);
  assign _zz_when_Fp16Ops_l80_19 = (((b_lanes_1[14 : 10] == 5'h0) && (b_lanes_1[9 : 0] != 10'h0)) ? {b_lanes_1[15],15'h0} : b_lanes_1);
  assign _zz_mul_result_1_1 = (_zz_when_Fp16Ops_l80_18[15] ^ _zz_when_Fp16Ops_l80_19[15]);
  assign _zz_when_Fp16Ops_l82_36 = (_zz_when_Fp16Ops_l80_18[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_37 = (_zz_when_Fp16Ops_l80_19[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_38 = ((_zz_when_Fp16Ops_l80_18[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_18[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_39 = ((_zz_when_Fp16Ops_l80_19[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_19[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_9 = (((_zz_when_Fp16Ops_l80_18[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_18[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_19[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_19[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_9) begin
      _zz_mul_result_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_9) begin
        _zz_mul_result_1 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_9) begin
          _zz_mul_result_1 = {{_zz_mul_result_1_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_9) begin
            _zz_mul_result_1 = {_zz_mul_result_1_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_9) begin
              _zz_mul_result_1 = {{_zz_mul_result_1_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_9) begin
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

  assign _zz_when_Fp16Ops_l112_9 = ({1'b1,_zz_when_Fp16Ops_l80_18[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_19[9 : 0]});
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
      _zz_mul_result_1_2 = 10'h0;
    end else begin
      _zz_mul_result_1_2 = _zz_when_Fp16Ops_l125_29[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_9 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_9));
  assign when_Fp16Ops_l134_9 = ($signed(_zz_when_Fp16Ops_l132_9) <= $signed(8'h0));
  assign when_Fp16Ops_l82_9 = ((_zz_when_Fp16Ops_l82_38 && _zz_when_Fp16Ops_l82_37) || (_zz_when_Fp16Ops_l82_36 && _zz_when_Fp16Ops_l82_39));
  assign when_Fp16Ops_l84_9 = (_zz_when_Fp16Ops_l82_38 || _zz_when_Fp16Ops_l82_39);
  assign when_Fp16Ops_l86_9 = (_zz_when_Fp16Ops_l82_36 || _zz_when_Fp16Ops_l82_37);
  assign mul_result_1 = _zz_mul_result_1;
  assign _zz_when_Fp16Ops_l188_4 = (((a_lanes_2[14 : 10] == 5'h0) && (a_lanes_2[9 : 0] != 10'h0)) ? {a_lanes_2[15],15'h0} : a_lanes_2);
  assign _zz_when_Fp16Ops_l190_6 = (((b_lanes_2[14 : 10] == 5'h0) && (b_lanes_2[9 : 0] != 10'h0)) ? {b_lanes_2[15],15'h0} : b_lanes_2);
  assign _zz_when_Fp16Ops_l177_8 = _zz_when_Fp16Ops_l188_4[15];
  assign _zz_when_Fp16Ops_l177_9 = _zz_when_Fp16Ops_l190_6[15];
  assign _zz_when_Fp16Ops_l217_16 = _zz_when_Fp16Ops_l188_4[14 : 10];
  assign _zz_when_Fp16Ops_l217_17 = _zz_when_Fp16Ops_l190_6[14 : 10];
  assign when_Fp16Ops_l188_4 = (_zz_when_Fp16Ops_l188_4[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_4 = (_zz_when_Fp16Ops_l190_6[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_4 = ((_zz_when_Fp16Ops_l188_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_4[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_4 = ((_zz_when_Fp16Ops_l190_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_6[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_4 = (((_zz_when_Fp16Ops_l188_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_4[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_6[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_4) begin
      _zz_add_result_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_4) begin
        if(when_Fp16Ops_l177_4) begin
          _zz_add_result_2 = 16'h7e00;
        end else begin
          _zz_add_result_2 = _zz_when_Fp16Ops_l188_4;
        end
      end else begin
        if(when_Fp16Ops_l182_4) begin
          _zz_add_result_2 = _zz_when_Fp16Ops_l188_4;
        end else begin
          if(when_Fp16Ops_l184_4) begin
            _zz_add_result_2 = _zz_when_Fp16Ops_l190_6;
          end else begin
            if(when_Fp16Ops_l186_4) begin
              _zz_add_result_2 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_4) begin
                _zz_add_result_2 = _zz_when_Fp16Ops_l190_6;
              end else begin
                if(when_Fp16Ops_l190_4) begin
                  _zz_add_result_2 = _zz_when_Fp16Ops_l188_4;
                end else begin
                  if(when_Fp16Ops_l236_4) begin
                    _zz_add_result_2 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_4) begin
                      _zz_add_result_2 = {{_zz_when_Fp16Ops_l228_19,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_4) begin
                        _zz_add_result_2 = {_zz_when_Fp16Ops_l228_19,15'h0};
                      end else begin
                        _zz_add_result_2 = {{_zz_when_Fp16Ops_l228_19,_zz__zz_add_result_2},_zz_add_result_2_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l177_4 = (_zz_when_Fp16Ops_l177_8 != _zz_when_Fp16Ops_l177_9);
  assign _zz_when_Fp16Ops_l228_16 = {1'b1,_zz_when_Fp16Ops_l188_4[9 : 0]};
  assign _zz_when_Fp16Ops_l228_17 = {1'b1,_zz_when_Fp16Ops_l190_6[9 : 0]};
  assign _zz_when_Fp16Ops_l228_18 = ((_zz_when_Fp16Ops_l217_16 < _zz_when_Fp16Ops_l217_17) || ((_zz_when_Fp16Ops_l217_17 == _zz_when_Fp16Ops_l217_16) && (_zz_when_Fp16Ops_l228_16 < _zz_when_Fp16Ops_l228_17)));
  assign _zz_when_Fp16Ops_l228_19 = (_zz_when_Fp16Ops_l228_18 ? _zz_when_Fp16Ops_l177_9 : _zz_when_Fp16Ops_l177_8);
  assign _zz_when_Fp16Ops_l217_18 = (_zz_when_Fp16Ops_l228_18 ? _zz_when_Fp16Ops_l217_17 : _zz_when_Fp16Ops_l217_16);
  assign _zz_when_Fp16Ops_l217_19 = (_zz_when_Fp16Ops_l217_18 - (_zz_when_Fp16Ops_l228_18 ? _zz_when_Fp16Ops_l217_16 : _zz_when_Fp16Ops_l217_17));
  assign _zz_when_Fp16Ops_l236_12 = {(_zz_when_Fp16Ops_l228_18 ? _zz_when_Fp16Ops_l228_17 : _zz_when_Fp16Ops_l228_16),2'b00};
  assign when_Fp16Ops_l217_4 = (5'h0d <= _zz_when_Fp16Ops_l217_19);
  always @(*) begin
    if(when_Fp16Ops_l217_4) begin
      _zz_when_Fp16Ops_l236_13 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_13 = ({(_zz_when_Fp16Ops_l228_18 ? _zz_when_Fp16Ops_l228_16 : _zz_when_Fp16Ops_l228_17),2'b00} >>> _zz_when_Fp16Ops_l217_19);
    end
  end

  assign when_Fp16Ops_l228_4 = (_zz_when_Fp16Ops_l228_19 != (_zz_when_Fp16Ops_l228_18 ? _zz_when_Fp16Ops_l177_8 : _zz_when_Fp16Ops_l177_9));
  always @(*) begin
    if(when_Fp16Ops_l228_4) begin
      _zz_when_Fp16Ops_l236_14 = (_zz__zz_when_Fp16Ops_l236_14 - _zz__zz_when_Fp16Ops_l236_14_1);
    end else begin
      _zz_when_Fp16Ops_l236_14 = (_zz__zz_when_Fp16Ops_l236_14_2 + _zz__zz_when_Fp16Ops_l236_14_3);
    end
  end

  assign when_Fp16Ops_l236_4 = (_zz_when_Fp16Ops_l236_14 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l276_4 = 4'b0000;
    if(when_Fp16Ops_l248_4) begin
      switch_Fp16Ops_l276_4 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l249_4) begin
        switch_Fp16Ops_l276_4 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l250_4) begin
          switch_Fp16Ops_l276_4 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l251_4) begin
            switch_Fp16Ops_l276_4 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l252_4) begin
              switch_Fp16Ops_l276_4 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l253_4) begin
                switch_Fp16Ops_l276_4 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l254_4) begin
                  switch_Fp16Ops_l276_4 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l255_4) begin
                    switch_Fp16Ops_l276_4 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l256_4) begin
                      switch_Fp16Ops_l276_4 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l257_4) begin
                        switch_Fp16Ops_l276_4 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l258_4) begin
                          switch_Fp16Ops_l276_4 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l259_4) begin
                            switch_Fp16Ops_l276_4 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l260_4) begin
                              switch_Fp16Ops_l276_4 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l276_4 = 4'b0000;
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l248_4 = _zz_when_Fp16Ops_l236_14[13];
  assign when_Fp16Ops_l249_4 = _zz_when_Fp16Ops_l236_14[12];
  assign when_Fp16Ops_l250_4 = _zz_when_Fp16Ops_l236_14[11];
  assign when_Fp16Ops_l251_4 = _zz_when_Fp16Ops_l236_14[10];
  assign when_Fp16Ops_l252_4 = _zz_when_Fp16Ops_l236_14[9];
  assign when_Fp16Ops_l253_4 = _zz_when_Fp16Ops_l236_14[8];
  assign when_Fp16Ops_l254_4 = _zz_when_Fp16Ops_l236_14[7];
  assign when_Fp16Ops_l255_4 = _zz_when_Fp16Ops_l236_14[6];
  assign when_Fp16Ops_l256_4 = _zz_when_Fp16Ops_l236_14[5];
  assign when_Fp16Ops_l257_4 = _zz_when_Fp16Ops_l236_14[4];
  assign when_Fp16Ops_l258_4 = _zz_when_Fp16Ops_l236_14[3];
  assign when_Fp16Ops_l259_4 = _zz_when_Fp16Ops_l236_14[2];
  assign when_Fp16Ops_l260_4 = _zz_when_Fp16Ops_l236_14[1];
  always @(*) begin
    case(switch_Fp16Ops_l276_4)
      4'b1101 : begin
        _zz_when_Fp16Ops_l302_8 = (_zz_when_Fp16Ops_l236_14 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l302_8 = _zz_when_Fp16Ops_l236_14;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l302_8 = (_zz_when_Fp16Ops_l236_14 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l302_8 = (_zz_when_Fp16Ops_l236_14 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l302_8 = (_zz_when_Fp16Ops_l236_14 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l302_8 = (_zz_when_Fp16Ops_l236_14 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l302_8 = (_zz_when_Fp16Ops_l236_14 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l302_8 = (_zz_when_Fp16Ops_l236_14 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l302_8 = (_zz_when_Fp16Ops_l236_14 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l302_8 = (_zz_when_Fp16Ops_l236_14 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l302_8 = (_zz_when_Fp16Ops_l236_14 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l302_8 = (_zz_when_Fp16Ops_l236_14 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l302_8 = (_zz_when_Fp16Ops_l236_14 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l302_8 = (_zz_when_Fp16Ops_l236_14 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l302_9 = (_zz__zz_when_Fp16Ops_l302_9 + _zz__zz_when_Fp16Ops_l302_9_2);
  assign when_Fp16Ops_l302_4 = _zz_when_Fp16Ops_l302_9[10];
  assign _zz_when_Fp16Ops_l308_4 = ($signed(_zz__zz_when_Fp16Ops_l308_4_1) + $signed(_zz__zz_when_Fp16Ops_l308_4_7));
  always @(*) begin
    if(when_Fp16Ops_l302_4) begin
      _zz_add_result_2_1 = 10'h0;
    end else begin
      _zz_add_result_2_1 = _zz_when_Fp16Ops_l302_9[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_4 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_4));
  assign when_Fp16Ops_l310_4 = ($signed(_zz_when_Fp16Ops_l308_4) <= $signed(8'h0));
  assign when_Fp16Ops_l176_4 = (when_Fp16Ops_l182_4 && when_Fp16Ops_l184_4);
  assign when_Fp16Ops_l186_4 = (when_Fp16Ops_l188_4 && when_Fp16Ops_l190_4);
  assign add_result_2 = _zz_add_result_2;
  assign _zz_when_Fp16Ops_l190_7 = {(! b_lanes_2[15]),b_lanes_2[14 : 0]};
  assign _zz_when_Fp16Ops_l188_5 = (((a_lanes_2[14 : 10] == 5'h0) && (a_lanes_2[9 : 0] != 10'h0)) ? {a_lanes_2[15],15'h0} : a_lanes_2);
  assign _zz_when_Fp16Ops_l190_8 = (((_zz_when_Fp16Ops_l190_7[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l190_7[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l190_7[15],15'h0} : _zz_when_Fp16Ops_l190_7);
  assign _zz_when_Fp16Ops_l177_10 = _zz_when_Fp16Ops_l188_5[15];
  assign _zz_when_Fp16Ops_l177_11 = _zz_when_Fp16Ops_l190_8[15];
  assign _zz_when_Fp16Ops_l217_20 = _zz_when_Fp16Ops_l188_5[14 : 10];
  assign _zz_when_Fp16Ops_l217_21 = _zz_when_Fp16Ops_l190_8[14 : 10];
  assign when_Fp16Ops_l188_5 = (_zz_when_Fp16Ops_l188_5[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_5 = (_zz_when_Fp16Ops_l190_8[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_5 = ((_zz_when_Fp16Ops_l188_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_5 = ((_zz_when_Fp16Ops_l190_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_8[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_5 = (((_zz_when_Fp16Ops_l188_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_5[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_8[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_5) begin
      _zz_sub_result_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_5) begin
        if(when_Fp16Ops_l177_5) begin
          _zz_sub_result_2 = 16'h7e00;
        end else begin
          _zz_sub_result_2 = _zz_when_Fp16Ops_l188_5;
        end
      end else begin
        if(when_Fp16Ops_l182_5) begin
          _zz_sub_result_2 = _zz_when_Fp16Ops_l188_5;
        end else begin
          if(when_Fp16Ops_l184_5) begin
            _zz_sub_result_2 = _zz_when_Fp16Ops_l190_8;
          end else begin
            if(when_Fp16Ops_l186_5) begin
              _zz_sub_result_2 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_5) begin
                _zz_sub_result_2 = _zz_when_Fp16Ops_l190_8;
              end else begin
                if(when_Fp16Ops_l190_5) begin
                  _zz_sub_result_2 = _zz_when_Fp16Ops_l188_5;
                end else begin
                  if(when_Fp16Ops_l236_5) begin
                    _zz_sub_result_2 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_5) begin
                      _zz_sub_result_2 = {{_zz_when_Fp16Ops_l228_23,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_5) begin
                        _zz_sub_result_2 = {_zz_when_Fp16Ops_l228_23,15'h0};
                      end else begin
                        _zz_sub_result_2 = {{_zz_when_Fp16Ops_l228_23,_zz__zz_sub_result_2},_zz_sub_result_2_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l177_5 = (_zz_when_Fp16Ops_l177_10 != _zz_when_Fp16Ops_l177_11);
  assign _zz_when_Fp16Ops_l228_20 = {1'b1,_zz_when_Fp16Ops_l188_5[9 : 0]};
  assign _zz_when_Fp16Ops_l228_21 = {1'b1,_zz_when_Fp16Ops_l190_8[9 : 0]};
  assign _zz_when_Fp16Ops_l228_22 = ((_zz_when_Fp16Ops_l217_20 < _zz_when_Fp16Ops_l217_21) || ((_zz_when_Fp16Ops_l217_21 == _zz_when_Fp16Ops_l217_20) && (_zz_when_Fp16Ops_l228_20 < _zz_when_Fp16Ops_l228_21)));
  assign _zz_when_Fp16Ops_l228_23 = (_zz_when_Fp16Ops_l228_22 ? _zz_when_Fp16Ops_l177_11 : _zz_when_Fp16Ops_l177_10);
  assign _zz_when_Fp16Ops_l217_22 = (_zz_when_Fp16Ops_l228_22 ? _zz_when_Fp16Ops_l217_21 : _zz_when_Fp16Ops_l217_20);
  assign _zz_when_Fp16Ops_l217_23 = (_zz_when_Fp16Ops_l217_22 - (_zz_when_Fp16Ops_l228_22 ? _zz_when_Fp16Ops_l217_20 : _zz_when_Fp16Ops_l217_21));
  assign _zz_when_Fp16Ops_l236_15 = {(_zz_when_Fp16Ops_l228_22 ? _zz_when_Fp16Ops_l228_21 : _zz_when_Fp16Ops_l228_20),2'b00};
  assign when_Fp16Ops_l217_5 = (5'h0d <= _zz_when_Fp16Ops_l217_23);
  always @(*) begin
    if(when_Fp16Ops_l217_5) begin
      _zz_when_Fp16Ops_l236_16 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_16 = ({(_zz_when_Fp16Ops_l228_22 ? _zz_when_Fp16Ops_l228_20 : _zz_when_Fp16Ops_l228_21),2'b00} >>> _zz_when_Fp16Ops_l217_23);
    end
  end

  assign when_Fp16Ops_l228_5 = (_zz_when_Fp16Ops_l228_23 != (_zz_when_Fp16Ops_l228_22 ? _zz_when_Fp16Ops_l177_10 : _zz_when_Fp16Ops_l177_11));
  always @(*) begin
    if(when_Fp16Ops_l228_5) begin
      _zz_when_Fp16Ops_l236_17 = (_zz__zz_when_Fp16Ops_l236_17 - _zz__zz_when_Fp16Ops_l236_17_1);
    end else begin
      _zz_when_Fp16Ops_l236_17 = (_zz__zz_when_Fp16Ops_l236_17_2 + _zz__zz_when_Fp16Ops_l236_17_3);
    end
  end

  assign when_Fp16Ops_l236_5 = (_zz_when_Fp16Ops_l236_17 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l276_5 = 4'b0000;
    if(when_Fp16Ops_l248_5) begin
      switch_Fp16Ops_l276_5 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l249_5) begin
        switch_Fp16Ops_l276_5 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l250_5) begin
          switch_Fp16Ops_l276_5 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l251_5) begin
            switch_Fp16Ops_l276_5 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l252_5) begin
              switch_Fp16Ops_l276_5 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l253_5) begin
                switch_Fp16Ops_l276_5 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l254_5) begin
                  switch_Fp16Ops_l276_5 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l255_5) begin
                    switch_Fp16Ops_l276_5 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l256_5) begin
                      switch_Fp16Ops_l276_5 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l257_5) begin
                        switch_Fp16Ops_l276_5 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l258_5) begin
                          switch_Fp16Ops_l276_5 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l259_5) begin
                            switch_Fp16Ops_l276_5 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l260_5) begin
                              switch_Fp16Ops_l276_5 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l276_5 = 4'b0000;
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l248_5 = _zz_when_Fp16Ops_l236_17[13];
  assign when_Fp16Ops_l249_5 = _zz_when_Fp16Ops_l236_17[12];
  assign when_Fp16Ops_l250_5 = _zz_when_Fp16Ops_l236_17[11];
  assign when_Fp16Ops_l251_5 = _zz_when_Fp16Ops_l236_17[10];
  assign when_Fp16Ops_l252_5 = _zz_when_Fp16Ops_l236_17[9];
  assign when_Fp16Ops_l253_5 = _zz_when_Fp16Ops_l236_17[8];
  assign when_Fp16Ops_l254_5 = _zz_when_Fp16Ops_l236_17[7];
  assign when_Fp16Ops_l255_5 = _zz_when_Fp16Ops_l236_17[6];
  assign when_Fp16Ops_l256_5 = _zz_when_Fp16Ops_l236_17[5];
  assign when_Fp16Ops_l257_5 = _zz_when_Fp16Ops_l236_17[4];
  assign when_Fp16Ops_l258_5 = _zz_when_Fp16Ops_l236_17[3];
  assign when_Fp16Ops_l259_5 = _zz_when_Fp16Ops_l236_17[2];
  assign when_Fp16Ops_l260_5 = _zz_when_Fp16Ops_l236_17[1];
  always @(*) begin
    case(switch_Fp16Ops_l276_5)
      4'b1101 : begin
        _zz_when_Fp16Ops_l302_10 = (_zz_when_Fp16Ops_l236_17 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l302_10 = _zz_when_Fp16Ops_l236_17;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l302_10 = (_zz_when_Fp16Ops_l236_17 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l302_10 = (_zz_when_Fp16Ops_l236_17 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l302_10 = (_zz_when_Fp16Ops_l236_17 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l302_10 = (_zz_when_Fp16Ops_l236_17 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l302_10 = (_zz_when_Fp16Ops_l236_17 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l302_10 = (_zz_when_Fp16Ops_l236_17 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l302_10 = (_zz_when_Fp16Ops_l236_17 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l302_10 = (_zz_when_Fp16Ops_l236_17 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l302_10 = (_zz_when_Fp16Ops_l236_17 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l302_10 = (_zz_when_Fp16Ops_l236_17 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l302_10 = (_zz_when_Fp16Ops_l236_17 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l302_10 = (_zz_when_Fp16Ops_l236_17 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l302_11 = (_zz__zz_when_Fp16Ops_l302_11 + _zz__zz_when_Fp16Ops_l302_11_2);
  assign when_Fp16Ops_l302_5 = _zz_when_Fp16Ops_l302_11[10];
  assign _zz_when_Fp16Ops_l308_5 = ($signed(_zz__zz_when_Fp16Ops_l308_5_1) + $signed(_zz__zz_when_Fp16Ops_l308_5_7));
  always @(*) begin
    if(when_Fp16Ops_l302_5) begin
      _zz_sub_result_2_1 = 10'h0;
    end else begin
      _zz_sub_result_2_1 = _zz_when_Fp16Ops_l302_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_5 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_5));
  assign when_Fp16Ops_l310_5 = ($signed(_zz_when_Fp16Ops_l308_5) <= $signed(8'h0));
  assign when_Fp16Ops_l176_5 = (when_Fp16Ops_l182_5 && when_Fp16Ops_l184_5);
  assign when_Fp16Ops_l186_5 = (when_Fp16Ops_l188_5 && when_Fp16Ops_l190_5);
  assign sub_result_2 = _zz_sub_result_2;
  assign _zz_when_Fp16Ops_l80_20 = (((a_lanes_2[14 : 10] == 5'h0) && (a_lanes_2[9 : 0] != 10'h0)) ? {a_lanes_2[15],15'h0} : a_lanes_2);
  assign _zz_when_Fp16Ops_l80_21 = (((b_lanes_2[14 : 10] == 5'h0) && (b_lanes_2[9 : 0] != 10'h0)) ? {b_lanes_2[15],15'h0} : b_lanes_2);
  assign _zz_mul_result_2_1 = (_zz_when_Fp16Ops_l80_20[15] ^ _zz_when_Fp16Ops_l80_21[15]);
  assign _zz_when_Fp16Ops_l82_40 = (_zz_when_Fp16Ops_l80_20[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_41 = (_zz_when_Fp16Ops_l80_21[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_42 = ((_zz_when_Fp16Ops_l80_20[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_20[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_43 = ((_zz_when_Fp16Ops_l80_21[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_21[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_10 = (((_zz_when_Fp16Ops_l80_20[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_20[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_21[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_21[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_10) begin
      _zz_mul_result_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_10) begin
        _zz_mul_result_2 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_10) begin
          _zz_mul_result_2 = {{_zz_mul_result_2_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_10) begin
            _zz_mul_result_2 = {_zz_mul_result_2_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_10) begin
              _zz_mul_result_2 = {{_zz_mul_result_2_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_10) begin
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

  assign _zz_when_Fp16Ops_l112_10 = ({1'b1,_zz_when_Fp16Ops_l80_20[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_21[9 : 0]});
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
      _zz_mul_result_2_2 = 10'h0;
    end else begin
      _zz_mul_result_2_2 = _zz_when_Fp16Ops_l125_32[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_10 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_10));
  assign when_Fp16Ops_l134_10 = ($signed(_zz_when_Fp16Ops_l132_10) <= $signed(8'h0));
  assign when_Fp16Ops_l82_10 = ((_zz_when_Fp16Ops_l82_42 && _zz_when_Fp16Ops_l82_41) || (_zz_when_Fp16Ops_l82_40 && _zz_when_Fp16Ops_l82_43));
  assign when_Fp16Ops_l84_10 = (_zz_when_Fp16Ops_l82_42 || _zz_when_Fp16Ops_l82_43);
  assign when_Fp16Ops_l86_10 = (_zz_when_Fp16Ops_l82_40 || _zz_when_Fp16Ops_l82_41);
  assign mul_result_2 = _zz_mul_result_2;
  assign _zz_when_Fp16Ops_l188_6 = (((a_lanes_3[14 : 10] == 5'h0) && (a_lanes_3[9 : 0] != 10'h0)) ? {a_lanes_3[15],15'h0} : a_lanes_3);
  assign _zz_when_Fp16Ops_l190_9 = (((b_lanes_3[14 : 10] == 5'h0) && (b_lanes_3[9 : 0] != 10'h0)) ? {b_lanes_3[15],15'h0} : b_lanes_3);
  assign _zz_when_Fp16Ops_l177_12 = _zz_when_Fp16Ops_l188_6[15];
  assign _zz_when_Fp16Ops_l177_13 = _zz_when_Fp16Ops_l190_9[15];
  assign _zz_when_Fp16Ops_l217_24 = _zz_when_Fp16Ops_l188_6[14 : 10];
  assign _zz_when_Fp16Ops_l217_25 = _zz_when_Fp16Ops_l190_9[14 : 10];
  assign when_Fp16Ops_l188_6 = (_zz_when_Fp16Ops_l188_6[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_6 = (_zz_when_Fp16Ops_l190_9[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_6 = ((_zz_when_Fp16Ops_l188_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_6[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_6 = ((_zz_when_Fp16Ops_l190_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_9[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_6 = (((_zz_when_Fp16Ops_l188_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_6[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_9[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_6) begin
      _zz_add_result_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_6) begin
        if(when_Fp16Ops_l177_6) begin
          _zz_add_result_3 = 16'h7e00;
        end else begin
          _zz_add_result_3 = _zz_when_Fp16Ops_l188_6;
        end
      end else begin
        if(when_Fp16Ops_l182_6) begin
          _zz_add_result_3 = _zz_when_Fp16Ops_l188_6;
        end else begin
          if(when_Fp16Ops_l184_6) begin
            _zz_add_result_3 = _zz_when_Fp16Ops_l190_9;
          end else begin
            if(when_Fp16Ops_l186_6) begin
              _zz_add_result_3 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_6) begin
                _zz_add_result_3 = _zz_when_Fp16Ops_l190_9;
              end else begin
                if(when_Fp16Ops_l190_6) begin
                  _zz_add_result_3 = _zz_when_Fp16Ops_l188_6;
                end else begin
                  if(when_Fp16Ops_l236_6) begin
                    _zz_add_result_3 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_6) begin
                      _zz_add_result_3 = {{_zz_when_Fp16Ops_l228_27,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_6) begin
                        _zz_add_result_3 = {_zz_when_Fp16Ops_l228_27,15'h0};
                      end else begin
                        _zz_add_result_3 = {{_zz_when_Fp16Ops_l228_27,_zz__zz_add_result_3},_zz_add_result_3_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l177_6 = (_zz_when_Fp16Ops_l177_12 != _zz_when_Fp16Ops_l177_13);
  assign _zz_when_Fp16Ops_l228_24 = {1'b1,_zz_when_Fp16Ops_l188_6[9 : 0]};
  assign _zz_when_Fp16Ops_l228_25 = {1'b1,_zz_when_Fp16Ops_l190_9[9 : 0]};
  assign _zz_when_Fp16Ops_l228_26 = ((_zz_when_Fp16Ops_l217_24 < _zz_when_Fp16Ops_l217_25) || ((_zz_when_Fp16Ops_l217_25 == _zz_when_Fp16Ops_l217_24) && (_zz_when_Fp16Ops_l228_24 < _zz_when_Fp16Ops_l228_25)));
  assign _zz_when_Fp16Ops_l228_27 = (_zz_when_Fp16Ops_l228_26 ? _zz_when_Fp16Ops_l177_13 : _zz_when_Fp16Ops_l177_12);
  assign _zz_when_Fp16Ops_l217_26 = (_zz_when_Fp16Ops_l228_26 ? _zz_when_Fp16Ops_l217_25 : _zz_when_Fp16Ops_l217_24);
  assign _zz_when_Fp16Ops_l217_27 = (_zz_when_Fp16Ops_l217_26 - (_zz_when_Fp16Ops_l228_26 ? _zz_when_Fp16Ops_l217_24 : _zz_when_Fp16Ops_l217_25));
  assign _zz_when_Fp16Ops_l236_18 = {(_zz_when_Fp16Ops_l228_26 ? _zz_when_Fp16Ops_l228_25 : _zz_when_Fp16Ops_l228_24),2'b00};
  assign when_Fp16Ops_l217_6 = (5'h0d <= _zz_when_Fp16Ops_l217_27);
  always @(*) begin
    if(when_Fp16Ops_l217_6) begin
      _zz_when_Fp16Ops_l236_19 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_19 = ({(_zz_when_Fp16Ops_l228_26 ? _zz_when_Fp16Ops_l228_24 : _zz_when_Fp16Ops_l228_25),2'b00} >>> _zz_when_Fp16Ops_l217_27);
    end
  end

  assign when_Fp16Ops_l228_6 = (_zz_when_Fp16Ops_l228_27 != (_zz_when_Fp16Ops_l228_26 ? _zz_when_Fp16Ops_l177_12 : _zz_when_Fp16Ops_l177_13));
  always @(*) begin
    if(when_Fp16Ops_l228_6) begin
      _zz_when_Fp16Ops_l236_20 = (_zz__zz_when_Fp16Ops_l236_20 - _zz__zz_when_Fp16Ops_l236_20_1);
    end else begin
      _zz_when_Fp16Ops_l236_20 = (_zz__zz_when_Fp16Ops_l236_20_2 + _zz__zz_when_Fp16Ops_l236_20_3);
    end
  end

  assign when_Fp16Ops_l236_6 = (_zz_when_Fp16Ops_l236_20 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l276_6 = 4'b0000;
    if(when_Fp16Ops_l248_6) begin
      switch_Fp16Ops_l276_6 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l249_6) begin
        switch_Fp16Ops_l276_6 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l250_6) begin
          switch_Fp16Ops_l276_6 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l251_6) begin
            switch_Fp16Ops_l276_6 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l252_6) begin
              switch_Fp16Ops_l276_6 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l253_6) begin
                switch_Fp16Ops_l276_6 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l254_6) begin
                  switch_Fp16Ops_l276_6 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l255_6) begin
                    switch_Fp16Ops_l276_6 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l256_6) begin
                      switch_Fp16Ops_l276_6 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l257_6) begin
                        switch_Fp16Ops_l276_6 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l258_6) begin
                          switch_Fp16Ops_l276_6 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l259_6) begin
                            switch_Fp16Ops_l276_6 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l260_6) begin
                              switch_Fp16Ops_l276_6 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l276_6 = 4'b0000;
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l248_6 = _zz_when_Fp16Ops_l236_20[13];
  assign when_Fp16Ops_l249_6 = _zz_when_Fp16Ops_l236_20[12];
  assign when_Fp16Ops_l250_6 = _zz_when_Fp16Ops_l236_20[11];
  assign when_Fp16Ops_l251_6 = _zz_when_Fp16Ops_l236_20[10];
  assign when_Fp16Ops_l252_6 = _zz_when_Fp16Ops_l236_20[9];
  assign when_Fp16Ops_l253_6 = _zz_when_Fp16Ops_l236_20[8];
  assign when_Fp16Ops_l254_6 = _zz_when_Fp16Ops_l236_20[7];
  assign when_Fp16Ops_l255_6 = _zz_when_Fp16Ops_l236_20[6];
  assign when_Fp16Ops_l256_6 = _zz_when_Fp16Ops_l236_20[5];
  assign when_Fp16Ops_l257_6 = _zz_when_Fp16Ops_l236_20[4];
  assign when_Fp16Ops_l258_6 = _zz_when_Fp16Ops_l236_20[3];
  assign when_Fp16Ops_l259_6 = _zz_when_Fp16Ops_l236_20[2];
  assign when_Fp16Ops_l260_6 = _zz_when_Fp16Ops_l236_20[1];
  always @(*) begin
    case(switch_Fp16Ops_l276_6)
      4'b1101 : begin
        _zz_when_Fp16Ops_l302_12 = (_zz_when_Fp16Ops_l236_20 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l302_12 = _zz_when_Fp16Ops_l236_20;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l302_12 = (_zz_when_Fp16Ops_l236_20 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l302_12 = (_zz_when_Fp16Ops_l236_20 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l302_12 = (_zz_when_Fp16Ops_l236_20 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l302_12 = (_zz_when_Fp16Ops_l236_20 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l302_12 = (_zz_when_Fp16Ops_l236_20 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l302_12 = (_zz_when_Fp16Ops_l236_20 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l302_12 = (_zz_when_Fp16Ops_l236_20 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l302_12 = (_zz_when_Fp16Ops_l236_20 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l302_12 = (_zz_when_Fp16Ops_l236_20 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l302_12 = (_zz_when_Fp16Ops_l236_20 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l302_12 = (_zz_when_Fp16Ops_l236_20 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l302_12 = (_zz_when_Fp16Ops_l236_20 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l302_13 = (_zz__zz_when_Fp16Ops_l302_13 + _zz__zz_when_Fp16Ops_l302_13_2);
  assign when_Fp16Ops_l302_6 = _zz_when_Fp16Ops_l302_13[10];
  assign _zz_when_Fp16Ops_l308_6 = ($signed(_zz__zz_when_Fp16Ops_l308_6_1) + $signed(_zz__zz_when_Fp16Ops_l308_6_7));
  always @(*) begin
    if(when_Fp16Ops_l302_6) begin
      _zz_add_result_3_1 = 10'h0;
    end else begin
      _zz_add_result_3_1 = _zz_when_Fp16Ops_l302_13[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_6 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_6));
  assign when_Fp16Ops_l310_6 = ($signed(_zz_when_Fp16Ops_l308_6) <= $signed(8'h0));
  assign when_Fp16Ops_l176_6 = (when_Fp16Ops_l182_6 && when_Fp16Ops_l184_6);
  assign when_Fp16Ops_l186_6 = (when_Fp16Ops_l188_6 && when_Fp16Ops_l190_6);
  assign add_result_3 = _zz_add_result_3;
  assign _zz_when_Fp16Ops_l190_10 = {(! b_lanes_3[15]),b_lanes_3[14 : 0]};
  assign _zz_when_Fp16Ops_l188_7 = (((a_lanes_3[14 : 10] == 5'h0) && (a_lanes_3[9 : 0] != 10'h0)) ? {a_lanes_3[15],15'h0} : a_lanes_3);
  assign _zz_when_Fp16Ops_l190_11 = (((_zz_when_Fp16Ops_l190_10[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l190_10[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l190_10[15],15'h0} : _zz_when_Fp16Ops_l190_10);
  assign _zz_when_Fp16Ops_l177_14 = _zz_when_Fp16Ops_l188_7[15];
  assign _zz_when_Fp16Ops_l177_15 = _zz_when_Fp16Ops_l190_11[15];
  assign _zz_when_Fp16Ops_l217_28 = _zz_when_Fp16Ops_l188_7[14 : 10];
  assign _zz_when_Fp16Ops_l217_29 = _zz_when_Fp16Ops_l190_11[14 : 10];
  assign when_Fp16Ops_l188_7 = (_zz_when_Fp16Ops_l188_7[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_7 = (_zz_when_Fp16Ops_l190_11[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_7 = ((_zz_when_Fp16Ops_l188_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_7 = ((_zz_when_Fp16Ops_l190_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_11[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_7 = (((_zz_when_Fp16Ops_l188_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_7[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_11[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_7) begin
      _zz_sub_result_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_7) begin
        if(when_Fp16Ops_l177_7) begin
          _zz_sub_result_3 = 16'h7e00;
        end else begin
          _zz_sub_result_3 = _zz_when_Fp16Ops_l188_7;
        end
      end else begin
        if(when_Fp16Ops_l182_7) begin
          _zz_sub_result_3 = _zz_when_Fp16Ops_l188_7;
        end else begin
          if(when_Fp16Ops_l184_7) begin
            _zz_sub_result_3 = _zz_when_Fp16Ops_l190_11;
          end else begin
            if(when_Fp16Ops_l186_7) begin
              _zz_sub_result_3 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_7) begin
                _zz_sub_result_3 = _zz_when_Fp16Ops_l190_11;
              end else begin
                if(when_Fp16Ops_l190_7) begin
                  _zz_sub_result_3 = _zz_when_Fp16Ops_l188_7;
                end else begin
                  if(when_Fp16Ops_l236_7) begin
                    _zz_sub_result_3 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_7) begin
                      _zz_sub_result_3 = {{_zz_when_Fp16Ops_l228_31,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_7) begin
                        _zz_sub_result_3 = {_zz_when_Fp16Ops_l228_31,15'h0};
                      end else begin
                        _zz_sub_result_3 = {{_zz_when_Fp16Ops_l228_31,_zz__zz_sub_result_3},_zz_sub_result_3_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l177_7 = (_zz_when_Fp16Ops_l177_14 != _zz_when_Fp16Ops_l177_15);
  assign _zz_when_Fp16Ops_l228_28 = {1'b1,_zz_when_Fp16Ops_l188_7[9 : 0]};
  assign _zz_when_Fp16Ops_l228_29 = {1'b1,_zz_when_Fp16Ops_l190_11[9 : 0]};
  assign _zz_when_Fp16Ops_l228_30 = ((_zz_when_Fp16Ops_l217_28 < _zz_when_Fp16Ops_l217_29) || ((_zz_when_Fp16Ops_l217_29 == _zz_when_Fp16Ops_l217_28) && (_zz_when_Fp16Ops_l228_28 < _zz_when_Fp16Ops_l228_29)));
  assign _zz_when_Fp16Ops_l228_31 = (_zz_when_Fp16Ops_l228_30 ? _zz_when_Fp16Ops_l177_15 : _zz_when_Fp16Ops_l177_14);
  assign _zz_when_Fp16Ops_l217_30 = (_zz_when_Fp16Ops_l228_30 ? _zz_when_Fp16Ops_l217_29 : _zz_when_Fp16Ops_l217_28);
  assign _zz_when_Fp16Ops_l217_31 = (_zz_when_Fp16Ops_l217_30 - (_zz_when_Fp16Ops_l228_30 ? _zz_when_Fp16Ops_l217_28 : _zz_when_Fp16Ops_l217_29));
  assign _zz_when_Fp16Ops_l236_21 = {(_zz_when_Fp16Ops_l228_30 ? _zz_when_Fp16Ops_l228_29 : _zz_when_Fp16Ops_l228_28),2'b00};
  assign when_Fp16Ops_l217_7 = (5'h0d <= _zz_when_Fp16Ops_l217_31);
  always @(*) begin
    if(when_Fp16Ops_l217_7) begin
      _zz_when_Fp16Ops_l236_22 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_22 = ({(_zz_when_Fp16Ops_l228_30 ? _zz_when_Fp16Ops_l228_28 : _zz_when_Fp16Ops_l228_29),2'b00} >>> _zz_when_Fp16Ops_l217_31);
    end
  end

  assign when_Fp16Ops_l228_7 = (_zz_when_Fp16Ops_l228_31 != (_zz_when_Fp16Ops_l228_30 ? _zz_when_Fp16Ops_l177_14 : _zz_when_Fp16Ops_l177_15));
  always @(*) begin
    if(when_Fp16Ops_l228_7) begin
      _zz_when_Fp16Ops_l236_23 = (_zz__zz_when_Fp16Ops_l236_23 - _zz__zz_when_Fp16Ops_l236_23_1);
    end else begin
      _zz_when_Fp16Ops_l236_23 = (_zz__zz_when_Fp16Ops_l236_23_2 + _zz__zz_when_Fp16Ops_l236_23_3);
    end
  end

  assign when_Fp16Ops_l236_7 = (_zz_when_Fp16Ops_l236_23 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l276_7 = 4'b0000;
    if(when_Fp16Ops_l248_7) begin
      switch_Fp16Ops_l276_7 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l249_7) begin
        switch_Fp16Ops_l276_7 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l250_7) begin
          switch_Fp16Ops_l276_7 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l251_7) begin
            switch_Fp16Ops_l276_7 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l252_7) begin
              switch_Fp16Ops_l276_7 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l253_7) begin
                switch_Fp16Ops_l276_7 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l254_7) begin
                  switch_Fp16Ops_l276_7 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l255_7) begin
                    switch_Fp16Ops_l276_7 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l256_7) begin
                      switch_Fp16Ops_l276_7 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l257_7) begin
                        switch_Fp16Ops_l276_7 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l258_7) begin
                          switch_Fp16Ops_l276_7 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l259_7) begin
                            switch_Fp16Ops_l276_7 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l260_7) begin
                              switch_Fp16Ops_l276_7 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l276_7 = 4'b0000;
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l248_7 = _zz_when_Fp16Ops_l236_23[13];
  assign when_Fp16Ops_l249_7 = _zz_when_Fp16Ops_l236_23[12];
  assign when_Fp16Ops_l250_7 = _zz_when_Fp16Ops_l236_23[11];
  assign when_Fp16Ops_l251_7 = _zz_when_Fp16Ops_l236_23[10];
  assign when_Fp16Ops_l252_7 = _zz_when_Fp16Ops_l236_23[9];
  assign when_Fp16Ops_l253_7 = _zz_when_Fp16Ops_l236_23[8];
  assign when_Fp16Ops_l254_7 = _zz_when_Fp16Ops_l236_23[7];
  assign when_Fp16Ops_l255_7 = _zz_when_Fp16Ops_l236_23[6];
  assign when_Fp16Ops_l256_7 = _zz_when_Fp16Ops_l236_23[5];
  assign when_Fp16Ops_l257_7 = _zz_when_Fp16Ops_l236_23[4];
  assign when_Fp16Ops_l258_7 = _zz_when_Fp16Ops_l236_23[3];
  assign when_Fp16Ops_l259_7 = _zz_when_Fp16Ops_l236_23[2];
  assign when_Fp16Ops_l260_7 = _zz_when_Fp16Ops_l236_23[1];
  always @(*) begin
    case(switch_Fp16Ops_l276_7)
      4'b1101 : begin
        _zz_when_Fp16Ops_l302_14 = (_zz_when_Fp16Ops_l236_23 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l302_14 = _zz_when_Fp16Ops_l236_23;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l302_14 = (_zz_when_Fp16Ops_l236_23 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l302_14 = (_zz_when_Fp16Ops_l236_23 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l302_14 = (_zz_when_Fp16Ops_l236_23 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l302_14 = (_zz_when_Fp16Ops_l236_23 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l302_14 = (_zz_when_Fp16Ops_l236_23 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l302_14 = (_zz_when_Fp16Ops_l236_23 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l302_14 = (_zz_when_Fp16Ops_l236_23 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l302_14 = (_zz_when_Fp16Ops_l236_23 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l302_14 = (_zz_when_Fp16Ops_l236_23 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l302_14 = (_zz_when_Fp16Ops_l236_23 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l302_14 = (_zz_when_Fp16Ops_l236_23 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l302_14 = (_zz_when_Fp16Ops_l236_23 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l302_15 = (_zz__zz_when_Fp16Ops_l302_15 + _zz__zz_when_Fp16Ops_l302_15_2);
  assign when_Fp16Ops_l302_7 = _zz_when_Fp16Ops_l302_15[10];
  assign _zz_when_Fp16Ops_l308_7 = ($signed(_zz__zz_when_Fp16Ops_l308_7_1) + $signed(_zz__zz_when_Fp16Ops_l308_7_7));
  always @(*) begin
    if(when_Fp16Ops_l302_7) begin
      _zz_sub_result_3_1 = 10'h0;
    end else begin
      _zz_sub_result_3_1 = _zz_when_Fp16Ops_l302_15[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_7 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_7));
  assign when_Fp16Ops_l310_7 = ($signed(_zz_when_Fp16Ops_l308_7) <= $signed(8'h0));
  assign when_Fp16Ops_l176_7 = (when_Fp16Ops_l182_7 && when_Fp16Ops_l184_7);
  assign when_Fp16Ops_l186_7 = (when_Fp16Ops_l188_7 && when_Fp16Ops_l190_7);
  assign sub_result_3 = _zz_sub_result_3;
  assign _zz_when_Fp16Ops_l80_22 = (((a_lanes_3[14 : 10] == 5'h0) && (a_lanes_3[9 : 0] != 10'h0)) ? {a_lanes_3[15],15'h0} : a_lanes_3);
  assign _zz_when_Fp16Ops_l80_23 = (((b_lanes_3[14 : 10] == 5'h0) && (b_lanes_3[9 : 0] != 10'h0)) ? {b_lanes_3[15],15'h0} : b_lanes_3);
  assign _zz_mul_result_3_1 = (_zz_when_Fp16Ops_l80_22[15] ^ _zz_when_Fp16Ops_l80_23[15]);
  assign _zz_when_Fp16Ops_l82_44 = (_zz_when_Fp16Ops_l80_22[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_45 = (_zz_when_Fp16Ops_l80_23[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_46 = ((_zz_when_Fp16Ops_l80_22[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_22[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_47 = ((_zz_when_Fp16Ops_l80_23[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_23[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_11 = (((_zz_when_Fp16Ops_l80_22[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_22[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_23[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_23[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_11) begin
      _zz_mul_result_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_11) begin
        _zz_mul_result_3 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_11) begin
          _zz_mul_result_3 = {{_zz_mul_result_3_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_11) begin
            _zz_mul_result_3 = {_zz_mul_result_3_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_11) begin
              _zz_mul_result_3 = {{_zz_mul_result_3_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_11) begin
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

  assign _zz_when_Fp16Ops_l112_11 = ({1'b1,_zz_when_Fp16Ops_l80_22[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_23[9 : 0]});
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
      _zz_mul_result_3_2 = 10'h0;
    end else begin
      _zz_mul_result_3_2 = _zz_when_Fp16Ops_l125_35[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_11 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_11));
  assign when_Fp16Ops_l134_11 = ($signed(_zz_when_Fp16Ops_l132_11) <= $signed(8'h0));
  assign when_Fp16Ops_l82_11 = ((_zz_when_Fp16Ops_l82_46 && _zz_when_Fp16Ops_l82_45) || (_zz_when_Fp16Ops_l82_44 && _zz_when_Fp16Ops_l82_47));
  assign when_Fp16Ops_l84_11 = (_zz_when_Fp16Ops_l82_46 || _zz_when_Fp16Ops_l82_47);
  assign when_Fp16Ops_l86_11 = (_zz_when_Fp16Ops_l82_44 || _zz_when_Fp16Ops_l82_45);
  assign mul_result_3 = _zz_mul_result_3;
  assign _zz_when_Fp16Ops_l188_8 = (((a_lanes_4[14 : 10] == 5'h0) && (a_lanes_4[9 : 0] != 10'h0)) ? {a_lanes_4[15],15'h0} : a_lanes_4);
  assign _zz_when_Fp16Ops_l190_12 = (((b_lanes_4[14 : 10] == 5'h0) && (b_lanes_4[9 : 0] != 10'h0)) ? {b_lanes_4[15],15'h0} : b_lanes_4);
  assign _zz_when_Fp16Ops_l177_16 = _zz_when_Fp16Ops_l188_8[15];
  assign _zz_when_Fp16Ops_l177_17 = _zz_when_Fp16Ops_l190_12[15];
  assign _zz_when_Fp16Ops_l217_32 = _zz_when_Fp16Ops_l188_8[14 : 10];
  assign _zz_when_Fp16Ops_l217_33 = _zz_when_Fp16Ops_l190_12[14 : 10];
  assign when_Fp16Ops_l188_8 = (_zz_when_Fp16Ops_l188_8[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_8 = (_zz_when_Fp16Ops_l190_12[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_8 = ((_zz_when_Fp16Ops_l188_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_8[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_8 = ((_zz_when_Fp16Ops_l190_12[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_12[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_8 = (((_zz_when_Fp16Ops_l188_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_8[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_12[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_12[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_8) begin
      _zz_add_result_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_8) begin
        if(when_Fp16Ops_l177_8) begin
          _zz_add_result_4 = 16'h7e00;
        end else begin
          _zz_add_result_4 = _zz_when_Fp16Ops_l188_8;
        end
      end else begin
        if(when_Fp16Ops_l182_8) begin
          _zz_add_result_4 = _zz_when_Fp16Ops_l188_8;
        end else begin
          if(when_Fp16Ops_l184_8) begin
            _zz_add_result_4 = _zz_when_Fp16Ops_l190_12;
          end else begin
            if(when_Fp16Ops_l186_8) begin
              _zz_add_result_4 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_8) begin
                _zz_add_result_4 = _zz_when_Fp16Ops_l190_12;
              end else begin
                if(when_Fp16Ops_l190_8) begin
                  _zz_add_result_4 = _zz_when_Fp16Ops_l188_8;
                end else begin
                  if(when_Fp16Ops_l236_8) begin
                    _zz_add_result_4 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_8) begin
                      _zz_add_result_4 = {{_zz_when_Fp16Ops_l228_35,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_8) begin
                        _zz_add_result_4 = {_zz_when_Fp16Ops_l228_35,15'h0};
                      end else begin
                        _zz_add_result_4 = {{_zz_when_Fp16Ops_l228_35,_zz__zz_add_result_4},_zz_add_result_4_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l177_8 = (_zz_when_Fp16Ops_l177_16 != _zz_when_Fp16Ops_l177_17);
  assign _zz_when_Fp16Ops_l228_32 = {1'b1,_zz_when_Fp16Ops_l188_8[9 : 0]};
  assign _zz_when_Fp16Ops_l228_33 = {1'b1,_zz_when_Fp16Ops_l190_12[9 : 0]};
  assign _zz_when_Fp16Ops_l228_34 = ((_zz_when_Fp16Ops_l217_32 < _zz_when_Fp16Ops_l217_33) || ((_zz_when_Fp16Ops_l217_33 == _zz_when_Fp16Ops_l217_32) && (_zz_when_Fp16Ops_l228_32 < _zz_when_Fp16Ops_l228_33)));
  assign _zz_when_Fp16Ops_l228_35 = (_zz_when_Fp16Ops_l228_34 ? _zz_when_Fp16Ops_l177_17 : _zz_when_Fp16Ops_l177_16);
  assign _zz_when_Fp16Ops_l217_34 = (_zz_when_Fp16Ops_l228_34 ? _zz_when_Fp16Ops_l217_33 : _zz_when_Fp16Ops_l217_32);
  assign _zz_when_Fp16Ops_l217_35 = (_zz_when_Fp16Ops_l217_34 - (_zz_when_Fp16Ops_l228_34 ? _zz_when_Fp16Ops_l217_32 : _zz_when_Fp16Ops_l217_33));
  assign _zz_when_Fp16Ops_l236_24 = {(_zz_when_Fp16Ops_l228_34 ? _zz_when_Fp16Ops_l228_33 : _zz_when_Fp16Ops_l228_32),2'b00};
  assign when_Fp16Ops_l217_8 = (5'h0d <= _zz_when_Fp16Ops_l217_35);
  always @(*) begin
    if(when_Fp16Ops_l217_8) begin
      _zz_when_Fp16Ops_l236_25 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_25 = ({(_zz_when_Fp16Ops_l228_34 ? _zz_when_Fp16Ops_l228_32 : _zz_when_Fp16Ops_l228_33),2'b00} >>> _zz_when_Fp16Ops_l217_35);
    end
  end

  assign when_Fp16Ops_l228_8 = (_zz_when_Fp16Ops_l228_35 != (_zz_when_Fp16Ops_l228_34 ? _zz_when_Fp16Ops_l177_16 : _zz_when_Fp16Ops_l177_17));
  always @(*) begin
    if(when_Fp16Ops_l228_8) begin
      _zz_when_Fp16Ops_l236_26 = (_zz__zz_when_Fp16Ops_l236_26 - _zz__zz_when_Fp16Ops_l236_26_1);
    end else begin
      _zz_when_Fp16Ops_l236_26 = (_zz__zz_when_Fp16Ops_l236_26_2 + _zz__zz_when_Fp16Ops_l236_26_3);
    end
  end

  assign when_Fp16Ops_l236_8 = (_zz_when_Fp16Ops_l236_26 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l276_8 = 4'b0000;
    if(when_Fp16Ops_l248_8) begin
      switch_Fp16Ops_l276_8 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l249_8) begin
        switch_Fp16Ops_l276_8 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l250_8) begin
          switch_Fp16Ops_l276_8 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l251_8) begin
            switch_Fp16Ops_l276_8 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l252_8) begin
              switch_Fp16Ops_l276_8 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l253_8) begin
                switch_Fp16Ops_l276_8 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l254_8) begin
                  switch_Fp16Ops_l276_8 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l255_8) begin
                    switch_Fp16Ops_l276_8 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l256_8) begin
                      switch_Fp16Ops_l276_8 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l257_8) begin
                        switch_Fp16Ops_l276_8 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l258_8) begin
                          switch_Fp16Ops_l276_8 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l259_8) begin
                            switch_Fp16Ops_l276_8 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l260_8) begin
                              switch_Fp16Ops_l276_8 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l276_8 = 4'b0000;
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l248_8 = _zz_when_Fp16Ops_l236_26[13];
  assign when_Fp16Ops_l249_8 = _zz_when_Fp16Ops_l236_26[12];
  assign when_Fp16Ops_l250_8 = _zz_when_Fp16Ops_l236_26[11];
  assign when_Fp16Ops_l251_8 = _zz_when_Fp16Ops_l236_26[10];
  assign when_Fp16Ops_l252_8 = _zz_when_Fp16Ops_l236_26[9];
  assign when_Fp16Ops_l253_8 = _zz_when_Fp16Ops_l236_26[8];
  assign when_Fp16Ops_l254_8 = _zz_when_Fp16Ops_l236_26[7];
  assign when_Fp16Ops_l255_8 = _zz_when_Fp16Ops_l236_26[6];
  assign when_Fp16Ops_l256_8 = _zz_when_Fp16Ops_l236_26[5];
  assign when_Fp16Ops_l257_8 = _zz_when_Fp16Ops_l236_26[4];
  assign when_Fp16Ops_l258_8 = _zz_when_Fp16Ops_l236_26[3];
  assign when_Fp16Ops_l259_8 = _zz_when_Fp16Ops_l236_26[2];
  assign when_Fp16Ops_l260_8 = _zz_when_Fp16Ops_l236_26[1];
  always @(*) begin
    case(switch_Fp16Ops_l276_8)
      4'b1101 : begin
        _zz_when_Fp16Ops_l302_16 = (_zz_when_Fp16Ops_l236_26 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l302_16 = _zz_when_Fp16Ops_l236_26;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l302_16 = (_zz_when_Fp16Ops_l236_26 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l302_16 = (_zz_when_Fp16Ops_l236_26 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l302_16 = (_zz_when_Fp16Ops_l236_26 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l302_16 = (_zz_when_Fp16Ops_l236_26 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l302_16 = (_zz_when_Fp16Ops_l236_26 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l302_16 = (_zz_when_Fp16Ops_l236_26 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l302_16 = (_zz_when_Fp16Ops_l236_26 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l302_16 = (_zz_when_Fp16Ops_l236_26 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l302_16 = (_zz_when_Fp16Ops_l236_26 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l302_16 = (_zz_when_Fp16Ops_l236_26 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l302_16 = (_zz_when_Fp16Ops_l236_26 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l302_16 = (_zz_when_Fp16Ops_l236_26 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l302_17 = (_zz__zz_when_Fp16Ops_l302_17 + _zz__zz_when_Fp16Ops_l302_17_2);
  assign when_Fp16Ops_l302_8 = _zz_when_Fp16Ops_l302_17[10];
  assign _zz_when_Fp16Ops_l308_8 = ($signed(_zz__zz_when_Fp16Ops_l308_8_1) + $signed(_zz__zz_when_Fp16Ops_l308_8_7));
  always @(*) begin
    if(when_Fp16Ops_l302_8) begin
      _zz_add_result_4_1 = 10'h0;
    end else begin
      _zz_add_result_4_1 = _zz_when_Fp16Ops_l302_17[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_8 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_8));
  assign when_Fp16Ops_l310_8 = ($signed(_zz_when_Fp16Ops_l308_8) <= $signed(8'h0));
  assign when_Fp16Ops_l176_8 = (when_Fp16Ops_l182_8 && when_Fp16Ops_l184_8);
  assign when_Fp16Ops_l186_8 = (when_Fp16Ops_l188_8 && when_Fp16Ops_l190_8);
  assign add_result_4 = _zz_add_result_4;
  assign _zz_when_Fp16Ops_l190_13 = {(! b_lanes_4[15]),b_lanes_4[14 : 0]};
  assign _zz_when_Fp16Ops_l188_9 = (((a_lanes_4[14 : 10] == 5'h0) && (a_lanes_4[9 : 0] != 10'h0)) ? {a_lanes_4[15],15'h0} : a_lanes_4);
  assign _zz_when_Fp16Ops_l190_14 = (((_zz_when_Fp16Ops_l190_13[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l190_13[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l190_13[15],15'h0} : _zz_when_Fp16Ops_l190_13);
  assign _zz_when_Fp16Ops_l177_18 = _zz_when_Fp16Ops_l188_9[15];
  assign _zz_when_Fp16Ops_l177_19 = _zz_when_Fp16Ops_l190_14[15];
  assign _zz_when_Fp16Ops_l217_36 = _zz_when_Fp16Ops_l188_9[14 : 10];
  assign _zz_when_Fp16Ops_l217_37 = _zz_when_Fp16Ops_l190_14[14 : 10];
  assign when_Fp16Ops_l188_9 = (_zz_when_Fp16Ops_l188_9[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_9 = (_zz_when_Fp16Ops_l190_14[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_9 = ((_zz_when_Fp16Ops_l188_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_9[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_9 = ((_zz_when_Fp16Ops_l190_14[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_14[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_9 = (((_zz_when_Fp16Ops_l188_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_9[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_14[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_14[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_9) begin
      _zz_sub_result_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_9) begin
        if(when_Fp16Ops_l177_9) begin
          _zz_sub_result_4 = 16'h7e00;
        end else begin
          _zz_sub_result_4 = _zz_when_Fp16Ops_l188_9;
        end
      end else begin
        if(when_Fp16Ops_l182_9) begin
          _zz_sub_result_4 = _zz_when_Fp16Ops_l188_9;
        end else begin
          if(when_Fp16Ops_l184_9) begin
            _zz_sub_result_4 = _zz_when_Fp16Ops_l190_14;
          end else begin
            if(when_Fp16Ops_l186_9) begin
              _zz_sub_result_4 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_9) begin
                _zz_sub_result_4 = _zz_when_Fp16Ops_l190_14;
              end else begin
                if(when_Fp16Ops_l190_9) begin
                  _zz_sub_result_4 = _zz_when_Fp16Ops_l188_9;
                end else begin
                  if(when_Fp16Ops_l236_9) begin
                    _zz_sub_result_4 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_9) begin
                      _zz_sub_result_4 = {{_zz_when_Fp16Ops_l228_39,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_9) begin
                        _zz_sub_result_4 = {_zz_when_Fp16Ops_l228_39,15'h0};
                      end else begin
                        _zz_sub_result_4 = {{_zz_when_Fp16Ops_l228_39,_zz__zz_sub_result_4},_zz_sub_result_4_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l177_9 = (_zz_when_Fp16Ops_l177_18 != _zz_when_Fp16Ops_l177_19);
  assign _zz_when_Fp16Ops_l228_36 = {1'b1,_zz_when_Fp16Ops_l188_9[9 : 0]};
  assign _zz_when_Fp16Ops_l228_37 = {1'b1,_zz_when_Fp16Ops_l190_14[9 : 0]};
  assign _zz_when_Fp16Ops_l228_38 = ((_zz_when_Fp16Ops_l217_36 < _zz_when_Fp16Ops_l217_37) || ((_zz_when_Fp16Ops_l217_37 == _zz_when_Fp16Ops_l217_36) && (_zz_when_Fp16Ops_l228_36 < _zz_when_Fp16Ops_l228_37)));
  assign _zz_when_Fp16Ops_l228_39 = (_zz_when_Fp16Ops_l228_38 ? _zz_when_Fp16Ops_l177_19 : _zz_when_Fp16Ops_l177_18);
  assign _zz_when_Fp16Ops_l217_38 = (_zz_when_Fp16Ops_l228_38 ? _zz_when_Fp16Ops_l217_37 : _zz_when_Fp16Ops_l217_36);
  assign _zz_when_Fp16Ops_l217_39 = (_zz_when_Fp16Ops_l217_38 - (_zz_when_Fp16Ops_l228_38 ? _zz_when_Fp16Ops_l217_36 : _zz_when_Fp16Ops_l217_37));
  assign _zz_when_Fp16Ops_l236_27 = {(_zz_when_Fp16Ops_l228_38 ? _zz_when_Fp16Ops_l228_37 : _zz_when_Fp16Ops_l228_36),2'b00};
  assign when_Fp16Ops_l217_9 = (5'h0d <= _zz_when_Fp16Ops_l217_39);
  always @(*) begin
    if(when_Fp16Ops_l217_9) begin
      _zz_when_Fp16Ops_l236_28 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_28 = ({(_zz_when_Fp16Ops_l228_38 ? _zz_when_Fp16Ops_l228_36 : _zz_when_Fp16Ops_l228_37),2'b00} >>> _zz_when_Fp16Ops_l217_39);
    end
  end

  assign when_Fp16Ops_l228_9 = (_zz_when_Fp16Ops_l228_39 != (_zz_when_Fp16Ops_l228_38 ? _zz_when_Fp16Ops_l177_18 : _zz_when_Fp16Ops_l177_19));
  always @(*) begin
    if(when_Fp16Ops_l228_9) begin
      _zz_when_Fp16Ops_l236_29 = (_zz__zz_when_Fp16Ops_l236_29 - _zz__zz_when_Fp16Ops_l236_29_1);
    end else begin
      _zz_when_Fp16Ops_l236_29 = (_zz__zz_when_Fp16Ops_l236_29_2 + _zz__zz_when_Fp16Ops_l236_29_3);
    end
  end

  assign when_Fp16Ops_l236_9 = (_zz_when_Fp16Ops_l236_29 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l276_9 = 4'b0000;
    if(when_Fp16Ops_l248_9) begin
      switch_Fp16Ops_l276_9 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l249_9) begin
        switch_Fp16Ops_l276_9 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l250_9) begin
          switch_Fp16Ops_l276_9 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l251_9) begin
            switch_Fp16Ops_l276_9 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l252_9) begin
              switch_Fp16Ops_l276_9 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l253_9) begin
                switch_Fp16Ops_l276_9 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l254_9) begin
                  switch_Fp16Ops_l276_9 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l255_9) begin
                    switch_Fp16Ops_l276_9 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l256_9) begin
                      switch_Fp16Ops_l276_9 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l257_9) begin
                        switch_Fp16Ops_l276_9 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l258_9) begin
                          switch_Fp16Ops_l276_9 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l259_9) begin
                            switch_Fp16Ops_l276_9 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l260_9) begin
                              switch_Fp16Ops_l276_9 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l276_9 = 4'b0000;
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l248_9 = _zz_when_Fp16Ops_l236_29[13];
  assign when_Fp16Ops_l249_9 = _zz_when_Fp16Ops_l236_29[12];
  assign when_Fp16Ops_l250_9 = _zz_when_Fp16Ops_l236_29[11];
  assign when_Fp16Ops_l251_9 = _zz_when_Fp16Ops_l236_29[10];
  assign when_Fp16Ops_l252_9 = _zz_when_Fp16Ops_l236_29[9];
  assign when_Fp16Ops_l253_9 = _zz_when_Fp16Ops_l236_29[8];
  assign when_Fp16Ops_l254_9 = _zz_when_Fp16Ops_l236_29[7];
  assign when_Fp16Ops_l255_9 = _zz_when_Fp16Ops_l236_29[6];
  assign when_Fp16Ops_l256_9 = _zz_when_Fp16Ops_l236_29[5];
  assign when_Fp16Ops_l257_9 = _zz_when_Fp16Ops_l236_29[4];
  assign when_Fp16Ops_l258_9 = _zz_when_Fp16Ops_l236_29[3];
  assign when_Fp16Ops_l259_9 = _zz_when_Fp16Ops_l236_29[2];
  assign when_Fp16Ops_l260_9 = _zz_when_Fp16Ops_l236_29[1];
  always @(*) begin
    case(switch_Fp16Ops_l276_9)
      4'b1101 : begin
        _zz_when_Fp16Ops_l302_18 = (_zz_when_Fp16Ops_l236_29 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l302_18 = _zz_when_Fp16Ops_l236_29;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l302_18 = (_zz_when_Fp16Ops_l236_29 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l302_18 = (_zz_when_Fp16Ops_l236_29 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l302_18 = (_zz_when_Fp16Ops_l236_29 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l302_18 = (_zz_when_Fp16Ops_l236_29 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l302_18 = (_zz_when_Fp16Ops_l236_29 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l302_18 = (_zz_when_Fp16Ops_l236_29 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l302_18 = (_zz_when_Fp16Ops_l236_29 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l302_18 = (_zz_when_Fp16Ops_l236_29 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l302_18 = (_zz_when_Fp16Ops_l236_29 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l302_18 = (_zz_when_Fp16Ops_l236_29 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l302_18 = (_zz_when_Fp16Ops_l236_29 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l302_18 = (_zz_when_Fp16Ops_l236_29 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l302_19 = (_zz__zz_when_Fp16Ops_l302_19 + _zz__zz_when_Fp16Ops_l302_19_2);
  assign when_Fp16Ops_l302_9 = _zz_when_Fp16Ops_l302_19[10];
  assign _zz_when_Fp16Ops_l308_9 = ($signed(_zz__zz_when_Fp16Ops_l308_9) + $signed(_zz__zz_when_Fp16Ops_l308_9_6));
  always @(*) begin
    if(when_Fp16Ops_l302_9) begin
      _zz_sub_result_4_1 = 10'h0;
    end else begin
      _zz_sub_result_4_1 = _zz_when_Fp16Ops_l302_19[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_9 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_9));
  assign when_Fp16Ops_l310_9 = ($signed(_zz_when_Fp16Ops_l308_9) <= $signed(8'h0));
  assign when_Fp16Ops_l176_9 = (when_Fp16Ops_l182_9 && when_Fp16Ops_l184_9);
  assign when_Fp16Ops_l186_9 = (when_Fp16Ops_l188_9 && when_Fp16Ops_l190_9);
  assign sub_result_4 = _zz_sub_result_4;
  assign _zz_when_Fp16Ops_l80_24 = (((a_lanes_4[14 : 10] == 5'h0) && (a_lanes_4[9 : 0] != 10'h0)) ? {a_lanes_4[15],15'h0} : a_lanes_4);
  assign _zz_when_Fp16Ops_l80_25 = (((b_lanes_4[14 : 10] == 5'h0) && (b_lanes_4[9 : 0] != 10'h0)) ? {b_lanes_4[15],15'h0} : b_lanes_4);
  assign _zz_mul_result_4_1 = (_zz_when_Fp16Ops_l80_24[15] ^ _zz_when_Fp16Ops_l80_25[15]);
  assign _zz_when_Fp16Ops_l82_48 = (_zz_when_Fp16Ops_l80_24[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_49 = (_zz_when_Fp16Ops_l80_25[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_50 = ((_zz_when_Fp16Ops_l80_24[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_24[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_51 = ((_zz_when_Fp16Ops_l80_25[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_25[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_12 = (((_zz_when_Fp16Ops_l80_24[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_24[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_25[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_25[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_12) begin
      _zz_mul_result_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_12) begin
        _zz_mul_result_4 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_12) begin
          _zz_mul_result_4 = {{_zz_mul_result_4_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_12) begin
            _zz_mul_result_4 = {_zz_mul_result_4_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_12) begin
              _zz_mul_result_4 = {{_zz_mul_result_4_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_12) begin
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

  assign _zz_when_Fp16Ops_l112_12 = ({1'b1,_zz_when_Fp16Ops_l80_24[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_25[9 : 0]});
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
      _zz_mul_result_4_2 = 10'h0;
    end else begin
      _zz_mul_result_4_2 = _zz_when_Fp16Ops_l125_38[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_12 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_12));
  assign when_Fp16Ops_l134_12 = ($signed(_zz_when_Fp16Ops_l132_12) <= $signed(8'h0));
  assign when_Fp16Ops_l82_12 = ((_zz_when_Fp16Ops_l82_50 && _zz_when_Fp16Ops_l82_49) || (_zz_when_Fp16Ops_l82_48 && _zz_when_Fp16Ops_l82_51));
  assign when_Fp16Ops_l84_12 = (_zz_when_Fp16Ops_l82_50 || _zz_when_Fp16Ops_l82_51);
  assign when_Fp16Ops_l86_12 = (_zz_when_Fp16Ops_l82_48 || _zz_when_Fp16Ops_l82_49);
  assign mul_result_4 = _zz_mul_result_4;
  assign _zz_when_Fp16Ops_l188_10 = (((a_lanes_5[14 : 10] == 5'h0) && (a_lanes_5[9 : 0] != 10'h0)) ? {a_lanes_5[15],15'h0} : a_lanes_5);
  assign _zz_when_Fp16Ops_l190_15 = (((b_lanes_5[14 : 10] == 5'h0) && (b_lanes_5[9 : 0] != 10'h0)) ? {b_lanes_5[15],15'h0} : b_lanes_5);
  assign _zz_when_Fp16Ops_l177_20 = _zz_when_Fp16Ops_l188_10[15];
  assign _zz_when_Fp16Ops_l177_21 = _zz_when_Fp16Ops_l190_15[15];
  assign _zz_when_Fp16Ops_l217_40 = _zz_when_Fp16Ops_l188_10[14 : 10];
  assign _zz_when_Fp16Ops_l217_41 = _zz_when_Fp16Ops_l190_15[14 : 10];
  assign when_Fp16Ops_l188_10 = (_zz_when_Fp16Ops_l188_10[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_10 = (_zz_when_Fp16Ops_l190_15[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_10 = ((_zz_when_Fp16Ops_l188_10[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_10[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_10 = ((_zz_when_Fp16Ops_l190_15[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_15[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_10 = (((_zz_when_Fp16Ops_l188_10[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_10[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_15[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_15[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_10) begin
      _zz_add_result_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_10) begin
        if(when_Fp16Ops_l177_10) begin
          _zz_add_result_5 = 16'h7e00;
        end else begin
          _zz_add_result_5 = _zz_when_Fp16Ops_l188_10;
        end
      end else begin
        if(when_Fp16Ops_l182_10) begin
          _zz_add_result_5 = _zz_when_Fp16Ops_l188_10;
        end else begin
          if(when_Fp16Ops_l184_10) begin
            _zz_add_result_5 = _zz_when_Fp16Ops_l190_15;
          end else begin
            if(when_Fp16Ops_l186_10) begin
              _zz_add_result_5 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_10) begin
                _zz_add_result_5 = _zz_when_Fp16Ops_l190_15;
              end else begin
                if(when_Fp16Ops_l190_10) begin
                  _zz_add_result_5 = _zz_when_Fp16Ops_l188_10;
                end else begin
                  if(when_Fp16Ops_l236_10) begin
                    _zz_add_result_5 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_10) begin
                      _zz_add_result_5 = {{_zz_when_Fp16Ops_l228_43,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_10) begin
                        _zz_add_result_5 = {_zz_when_Fp16Ops_l228_43,15'h0};
                      end else begin
                        _zz_add_result_5 = {{_zz_when_Fp16Ops_l228_43,_zz__zz_add_result_5},_zz_add_result_5_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l177_10 = (_zz_when_Fp16Ops_l177_20 != _zz_when_Fp16Ops_l177_21);
  assign _zz_when_Fp16Ops_l228_40 = {1'b1,_zz_when_Fp16Ops_l188_10[9 : 0]};
  assign _zz_when_Fp16Ops_l228_41 = {1'b1,_zz_when_Fp16Ops_l190_15[9 : 0]};
  assign _zz_when_Fp16Ops_l228_42 = ((_zz_when_Fp16Ops_l217_40 < _zz_when_Fp16Ops_l217_41) || ((_zz_when_Fp16Ops_l217_41 == _zz_when_Fp16Ops_l217_40) && (_zz_when_Fp16Ops_l228_40 < _zz_when_Fp16Ops_l228_41)));
  assign _zz_when_Fp16Ops_l228_43 = (_zz_when_Fp16Ops_l228_42 ? _zz_when_Fp16Ops_l177_21 : _zz_when_Fp16Ops_l177_20);
  assign _zz_when_Fp16Ops_l217_42 = (_zz_when_Fp16Ops_l228_42 ? _zz_when_Fp16Ops_l217_41 : _zz_when_Fp16Ops_l217_40);
  assign _zz_when_Fp16Ops_l217_43 = (_zz_when_Fp16Ops_l217_42 - (_zz_when_Fp16Ops_l228_42 ? _zz_when_Fp16Ops_l217_40 : _zz_when_Fp16Ops_l217_41));
  assign _zz_when_Fp16Ops_l236_30 = {(_zz_when_Fp16Ops_l228_42 ? _zz_when_Fp16Ops_l228_41 : _zz_when_Fp16Ops_l228_40),2'b00};
  assign when_Fp16Ops_l217_10 = (5'h0d <= _zz_when_Fp16Ops_l217_43);
  always @(*) begin
    if(when_Fp16Ops_l217_10) begin
      _zz_when_Fp16Ops_l236_31 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_31 = ({(_zz_when_Fp16Ops_l228_42 ? _zz_when_Fp16Ops_l228_40 : _zz_when_Fp16Ops_l228_41),2'b00} >>> _zz_when_Fp16Ops_l217_43);
    end
  end

  assign when_Fp16Ops_l228_10 = (_zz_when_Fp16Ops_l228_43 != (_zz_when_Fp16Ops_l228_42 ? _zz_when_Fp16Ops_l177_20 : _zz_when_Fp16Ops_l177_21));
  always @(*) begin
    if(when_Fp16Ops_l228_10) begin
      _zz_when_Fp16Ops_l236_32 = (_zz__zz_when_Fp16Ops_l236_32 - _zz__zz_when_Fp16Ops_l236_32_1);
    end else begin
      _zz_when_Fp16Ops_l236_32 = (_zz__zz_when_Fp16Ops_l236_32_2 + _zz__zz_when_Fp16Ops_l236_32_3);
    end
  end

  assign when_Fp16Ops_l236_10 = (_zz_when_Fp16Ops_l236_32 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l276_10 = 4'b0000;
    if(when_Fp16Ops_l248_10) begin
      switch_Fp16Ops_l276_10 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l249_10) begin
        switch_Fp16Ops_l276_10 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l250_10) begin
          switch_Fp16Ops_l276_10 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l251_10) begin
            switch_Fp16Ops_l276_10 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l252_10) begin
              switch_Fp16Ops_l276_10 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l253_10) begin
                switch_Fp16Ops_l276_10 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l254_10) begin
                  switch_Fp16Ops_l276_10 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l255_10) begin
                    switch_Fp16Ops_l276_10 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l256_10) begin
                      switch_Fp16Ops_l276_10 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l257_10) begin
                        switch_Fp16Ops_l276_10 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l258_10) begin
                          switch_Fp16Ops_l276_10 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l259_10) begin
                            switch_Fp16Ops_l276_10 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l260_10) begin
                              switch_Fp16Ops_l276_10 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l276_10 = 4'b0000;
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l248_10 = _zz_when_Fp16Ops_l236_32[13];
  assign when_Fp16Ops_l249_10 = _zz_when_Fp16Ops_l236_32[12];
  assign when_Fp16Ops_l250_10 = _zz_when_Fp16Ops_l236_32[11];
  assign when_Fp16Ops_l251_10 = _zz_when_Fp16Ops_l236_32[10];
  assign when_Fp16Ops_l252_10 = _zz_when_Fp16Ops_l236_32[9];
  assign when_Fp16Ops_l253_10 = _zz_when_Fp16Ops_l236_32[8];
  assign when_Fp16Ops_l254_10 = _zz_when_Fp16Ops_l236_32[7];
  assign when_Fp16Ops_l255_10 = _zz_when_Fp16Ops_l236_32[6];
  assign when_Fp16Ops_l256_10 = _zz_when_Fp16Ops_l236_32[5];
  assign when_Fp16Ops_l257_10 = _zz_when_Fp16Ops_l236_32[4];
  assign when_Fp16Ops_l258_10 = _zz_when_Fp16Ops_l236_32[3];
  assign when_Fp16Ops_l259_10 = _zz_when_Fp16Ops_l236_32[2];
  assign when_Fp16Ops_l260_10 = _zz_when_Fp16Ops_l236_32[1];
  always @(*) begin
    case(switch_Fp16Ops_l276_10)
      4'b1101 : begin
        _zz_when_Fp16Ops_l302_20 = (_zz_when_Fp16Ops_l236_32 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l302_20 = _zz_when_Fp16Ops_l236_32;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l302_20 = (_zz_when_Fp16Ops_l236_32 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l302_20 = (_zz_when_Fp16Ops_l236_32 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l302_20 = (_zz_when_Fp16Ops_l236_32 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l302_20 = (_zz_when_Fp16Ops_l236_32 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l302_20 = (_zz_when_Fp16Ops_l236_32 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l302_20 = (_zz_when_Fp16Ops_l236_32 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l302_20 = (_zz_when_Fp16Ops_l236_32 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l302_20 = (_zz_when_Fp16Ops_l236_32 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l302_20 = (_zz_when_Fp16Ops_l236_32 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l302_20 = (_zz_when_Fp16Ops_l236_32 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l302_20 = (_zz_when_Fp16Ops_l236_32 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l302_20 = (_zz_when_Fp16Ops_l236_32 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l302_21 = (_zz__zz_when_Fp16Ops_l302_21 + _zz__zz_when_Fp16Ops_l302_21_2);
  assign when_Fp16Ops_l302_10 = _zz_when_Fp16Ops_l302_21[10];
  assign _zz_when_Fp16Ops_l308_10 = ($signed(_zz__zz_when_Fp16Ops_l308_10) + $signed(_zz__zz_when_Fp16Ops_l308_10_6));
  always @(*) begin
    if(when_Fp16Ops_l302_10) begin
      _zz_add_result_5_1 = 10'h0;
    end else begin
      _zz_add_result_5_1 = _zz_when_Fp16Ops_l302_21[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_10 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_10));
  assign when_Fp16Ops_l310_10 = ($signed(_zz_when_Fp16Ops_l308_10) <= $signed(8'h0));
  assign when_Fp16Ops_l176_10 = (when_Fp16Ops_l182_10 && when_Fp16Ops_l184_10);
  assign when_Fp16Ops_l186_10 = (when_Fp16Ops_l188_10 && when_Fp16Ops_l190_10);
  assign add_result_5 = _zz_add_result_5;
  assign _zz_when_Fp16Ops_l190_16 = {(! b_lanes_5[15]),b_lanes_5[14 : 0]};
  assign _zz_when_Fp16Ops_l188_11 = (((a_lanes_5[14 : 10] == 5'h0) && (a_lanes_5[9 : 0] != 10'h0)) ? {a_lanes_5[15],15'h0} : a_lanes_5);
  assign _zz_when_Fp16Ops_l190_17 = (((_zz_when_Fp16Ops_l190_16[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l190_16[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l190_16[15],15'h0} : _zz_when_Fp16Ops_l190_16);
  assign _zz_when_Fp16Ops_l177_22 = _zz_when_Fp16Ops_l188_11[15];
  assign _zz_when_Fp16Ops_l177_23 = _zz_when_Fp16Ops_l190_17[15];
  assign _zz_when_Fp16Ops_l217_44 = _zz_when_Fp16Ops_l188_11[14 : 10];
  assign _zz_when_Fp16Ops_l217_45 = _zz_when_Fp16Ops_l190_17[14 : 10];
  assign when_Fp16Ops_l188_11 = (_zz_when_Fp16Ops_l188_11[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_11 = (_zz_when_Fp16Ops_l190_17[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_11 = ((_zz_when_Fp16Ops_l188_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_11[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_11 = ((_zz_when_Fp16Ops_l190_17[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_17[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_11 = (((_zz_when_Fp16Ops_l188_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_11[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_17[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_17[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_11) begin
      _zz_sub_result_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_11) begin
        if(when_Fp16Ops_l177_11) begin
          _zz_sub_result_5 = 16'h7e00;
        end else begin
          _zz_sub_result_5 = _zz_when_Fp16Ops_l188_11;
        end
      end else begin
        if(when_Fp16Ops_l182_11) begin
          _zz_sub_result_5 = _zz_when_Fp16Ops_l188_11;
        end else begin
          if(when_Fp16Ops_l184_11) begin
            _zz_sub_result_5 = _zz_when_Fp16Ops_l190_17;
          end else begin
            if(when_Fp16Ops_l186_11) begin
              _zz_sub_result_5 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_11) begin
                _zz_sub_result_5 = _zz_when_Fp16Ops_l190_17;
              end else begin
                if(when_Fp16Ops_l190_11) begin
                  _zz_sub_result_5 = _zz_when_Fp16Ops_l188_11;
                end else begin
                  if(when_Fp16Ops_l236_11) begin
                    _zz_sub_result_5 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_11) begin
                      _zz_sub_result_5 = {{_zz_when_Fp16Ops_l228_47,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_11) begin
                        _zz_sub_result_5 = {_zz_when_Fp16Ops_l228_47,15'h0};
                      end else begin
                        _zz_sub_result_5 = {{_zz_when_Fp16Ops_l228_47,_zz__zz_sub_result_5},_zz_sub_result_5_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l177_11 = (_zz_when_Fp16Ops_l177_22 != _zz_when_Fp16Ops_l177_23);
  assign _zz_when_Fp16Ops_l228_44 = {1'b1,_zz_when_Fp16Ops_l188_11[9 : 0]};
  assign _zz_when_Fp16Ops_l228_45 = {1'b1,_zz_when_Fp16Ops_l190_17[9 : 0]};
  assign _zz_when_Fp16Ops_l228_46 = ((_zz_when_Fp16Ops_l217_44 < _zz_when_Fp16Ops_l217_45) || ((_zz_when_Fp16Ops_l217_45 == _zz_when_Fp16Ops_l217_44) && (_zz_when_Fp16Ops_l228_44 < _zz_when_Fp16Ops_l228_45)));
  assign _zz_when_Fp16Ops_l228_47 = (_zz_when_Fp16Ops_l228_46 ? _zz_when_Fp16Ops_l177_23 : _zz_when_Fp16Ops_l177_22);
  assign _zz_when_Fp16Ops_l217_46 = (_zz_when_Fp16Ops_l228_46 ? _zz_when_Fp16Ops_l217_45 : _zz_when_Fp16Ops_l217_44);
  assign _zz_when_Fp16Ops_l217_47 = (_zz_when_Fp16Ops_l217_46 - (_zz_when_Fp16Ops_l228_46 ? _zz_when_Fp16Ops_l217_44 : _zz_when_Fp16Ops_l217_45));
  assign _zz_when_Fp16Ops_l236_33 = {(_zz_when_Fp16Ops_l228_46 ? _zz_when_Fp16Ops_l228_45 : _zz_when_Fp16Ops_l228_44),2'b00};
  assign when_Fp16Ops_l217_11 = (5'h0d <= _zz_when_Fp16Ops_l217_47);
  always @(*) begin
    if(when_Fp16Ops_l217_11) begin
      _zz_when_Fp16Ops_l236_34 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_34 = ({(_zz_when_Fp16Ops_l228_46 ? _zz_when_Fp16Ops_l228_44 : _zz_when_Fp16Ops_l228_45),2'b00} >>> _zz_when_Fp16Ops_l217_47);
    end
  end

  assign when_Fp16Ops_l228_11 = (_zz_when_Fp16Ops_l228_47 != (_zz_when_Fp16Ops_l228_46 ? _zz_when_Fp16Ops_l177_22 : _zz_when_Fp16Ops_l177_23));
  always @(*) begin
    if(when_Fp16Ops_l228_11) begin
      _zz_when_Fp16Ops_l236_35 = (_zz__zz_when_Fp16Ops_l236_35 - _zz__zz_when_Fp16Ops_l236_35_1);
    end else begin
      _zz_when_Fp16Ops_l236_35 = (_zz__zz_when_Fp16Ops_l236_35_2 + _zz__zz_when_Fp16Ops_l236_35_3);
    end
  end

  assign when_Fp16Ops_l236_11 = (_zz_when_Fp16Ops_l236_35 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l276_11 = 4'b0000;
    if(when_Fp16Ops_l248_11) begin
      switch_Fp16Ops_l276_11 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l249_11) begin
        switch_Fp16Ops_l276_11 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l250_11) begin
          switch_Fp16Ops_l276_11 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l251_11) begin
            switch_Fp16Ops_l276_11 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l252_11) begin
              switch_Fp16Ops_l276_11 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l253_11) begin
                switch_Fp16Ops_l276_11 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l254_11) begin
                  switch_Fp16Ops_l276_11 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l255_11) begin
                    switch_Fp16Ops_l276_11 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l256_11) begin
                      switch_Fp16Ops_l276_11 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l257_11) begin
                        switch_Fp16Ops_l276_11 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l258_11) begin
                          switch_Fp16Ops_l276_11 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l259_11) begin
                            switch_Fp16Ops_l276_11 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l260_11) begin
                              switch_Fp16Ops_l276_11 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l276_11 = 4'b0000;
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l248_11 = _zz_when_Fp16Ops_l236_35[13];
  assign when_Fp16Ops_l249_11 = _zz_when_Fp16Ops_l236_35[12];
  assign when_Fp16Ops_l250_11 = _zz_when_Fp16Ops_l236_35[11];
  assign when_Fp16Ops_l251_11 = _zz_when_Fp16Ops_l236_35[10];
  assign when_Fp16Ops_l252_11 = _zz_when_Fp16Ops_l236_35[9];
  assign when_Fp16Ops_l253_11 = _zz_when_Fp16Ops_l236_35[8];
  assign when_Fp16Ops_l254_11 = _zz_when_Fp16Ops_l236_35[7];
  assign when_Fp16Ops_l255_11 = _zz_when_Fp16Ops_l236_35[6];
  assign when_Fp16Ops_l256_11 = _zz_when_Fp16Ops_l236_35[5];
  assign when_Fp16Ops_l257_11 = _zz_when_Fp16Ops_l236_35[4];
  assign when_Fp16Ops_l258_11 = _zz_when_Fp16Ops_l236_35[3];
  assign when_Fp16Ops_l259_11 = _zz_when_Fp16Ops_l236_35[2];
  assign when_Fp16Ops_l260_11 = _zz_when_Fp16Ops_l236_35[1];
  always @(*) begin
    case(switch_Fp16Ops_l276_11)
      4'b1101 : begin
        _zz_when_Fp16Ops_l302_22 = (_zz_when_Fp16Ops_l236_35 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l302_22 = _zz_when_Fp16Ops_l236_35;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l302_22 = (_zz_when_Fp16Ops_l236_35 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l302_22 = (_zz_when_Fp16Ops_l236_35 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l302_22 = (_zz_when_Fp16Ops_l236_35 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l302_22 = (_zz_when_Fp16Ops_l236_35 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l302_22 = (_zz_when_Fp16Ops_l236_35 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l302_22 = (_zz_when_Fp16Ops_l236_35 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l302_22 = (_zz_when_Fp16Ops_l236_35 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l302_22 = (_zz_when_Fp16Ops_l236_35 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l302_22 = (_zz_when_Fp16Ops_l236_35 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l302_22 = (_zz_when_Fp16Ops_l236_35 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l302_22 = (_zz_when_Fp16Ops_l236_35 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l302_22 = (_zz_when_Fp16Ops_l236_35 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l302_23 = (_zz__zz_when_Fp16Ops_l302_23 + _zz__zz_when_Fp16Ops_l302_23_2);
  assign when_Fp16Ops_l302_11 = _zz_when_Fp16Ops_l302_23[10];
  assign _zz_when_Fp16Ops_l308_11 = ($signed(_zz__zz_when_Fp16Ops_l308_11) + $signed(_zz__zz_when_Fp16Ops_l308_11_6));
  always @(*) begin
    if(when_Fp16Ops_l302_11) begin
      _zz_sub_result_5_1 = 10'h0;
    end else begin
      _zz_sub_result_5_1 = _zz_when_Fp16Ops_l302_23[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_11 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_11));
  assign when_Fp16Ops_l310_11 = ($signed(_zz_when_Fp16Ops_l308_11) <= $signed(8'h0));
  assign when_Fp16Ops_l176_11 = (when_Fp16Ops_l182_11 && when_Fp16Ops_l184_11);
  assign when_Fp16Ops_l186_11 = (when_Fp16Ops_l188_11 && when_Fp16Ops_l190_11);
  assign sub_result_5 = _zz_sub_result_5;
  assign _zz_when_Fp16Ops_l80_26 = (((a_lanes_5[14 : 10] == 5'h0) && (a_lanes_5[9 : 0] != 10'h0)) ? {a_lanes_5[15],15'h0} : a_lanes_5);
  assign _zz_when_Fp16Ops_l80_27 = (((b_lanes_5[14 : 10] == 5'h0) && (b_lanes_5[9 : 0] != 10'h0)) ? {b_lanes_5[15],15'h0} : b_lanes_5);
  assign _zz_mul_result_5_1 = (_zz_when_Fp16Ops_l80_26[15] ^ _zz_when_Fp16Ops_l80_27[15]);
  assign _zz_when_Fp16Ops_l82_52 = (_zz_when_Fp16Ops_l80_26[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_53 = (_zz_when_Fp16Ops_l80_27[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_54 = ((_zz_when_Fp16Ops_l80_26[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_26[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_55 = ((_zz_when_Fp16Ops_l80_27[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_27[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_13 = (((_zz_when_Fp16Ops_l80_26[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_26[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_27[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_27[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_13) begin
      _zz_mul_result_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_13) begin
        _zz_mul_result_5 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_13) begin
          _zz_mul_result_5 = {{_zz_mul_result_5_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_13) begin
            _zz_mul_result_5 = {_zz_mul_result_5_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_13) begin
              _zz_mul_result_5 = {{_zz_mul_result_5_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_13) begin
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

  assign _zz_when_Fp16Ops_l112_13 = ({1'b1,_zz_when_Fp16Ops_l80_26[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_27[9 : 0]});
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
      _zz_mul_result_5_2 = 10'h0;
    end else begin
      _zz_mul_result_5_2 = _zz_when_Fp16Ops_l125_41[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_13 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_13));
  assign when_Fp16Ops_l134_13 = ($signed(_zz_when_Fp16Ops_l132_13) <= $signed(8'h0));
  assign when_Fp16Ops_l82_13 = ((_zz_when_Fp16Ops_l82_54 && _zz_when_Fp16Ops_l82_53) || (_zz_when_Fp16Ops_l82_52 && _zz_when_Fp16Ops_l82_55));
  assign when_Fp16Ops_l84_13 = (_zz_when_Fp16Ops_l82_54 || _zz_when_Fp16Ops_l82_55);
  assign when_Fp16Ops_l86_13 = (_zz_when_Fp16Ops_l82_52 || _zz_when_Fp16Ops_l82_53);
  assign mul_result_5 = _zz_mul_result_5;
  assign _zz_when_Fp16Ops_l188_12 = (((a_lanes_6[14 : 10] == 5'h0) && (a_lanes_6[9 : 0] != 10'h0)) ? {a_lanes_6[15],15'h0} : a_lanes_6);
  assign _zz_when_Fp16Ops_l190_18 = (((b_lanes_6[14 : 10] == 5'h0) && (b_lanes_6[9 : 0] != 10'h0)) ? {b_lanes_6[15],15'h0} : b_lanes_6);
  assign _zz_when_Fp16Ops_l177_24 = _zz_when_Fp16Ops_l188_12[15];
  assign _zz_when_Fp16Ops_l177_25 = _zz_when_Fp16Ops_l190_18[15];
  assign _zz_when_Fp16Ops_l217_48 = _zz_when_Fp16Ops_l188_12[14 : 10];
  assign _zz_when_Fp16Ops_l217_49 = _zz_when_Fp16Ops_l190_18[14 : 10];
  assign when_Fp16Ops_l188_12 = (_zz_when_Fp16Ops_l188_12[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_12 = (_zz_when_Fp16Ops_l190_18[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_12 = ((_zz_when_Fp16Ops_l188_12[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_12[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_12 = ((_zz_when_Fp16Ops_l190_18[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_18[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_12 = (((_zz_when_Fp16Ops_l188_12[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_12[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_18[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_18[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_12) begin
      _zz_add_result_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_12) begin
        if(when_Fp16Ops_l177_12) begin
          _zz_add_result_6 = 16'h7e00;
        end else begin
          _zz_add_result_6 = _zz_when_Fp16Ops_l188_12;
        end
      end else begin
        if(when_Fp16Ops_l182_12) begin
          _zz_add_result_6 = _zz_when_Fp16Ops_l188_12;
        end else begin
          if(when_Fp16Ops_l184_12) begin
            _zz_add_result_6 = _zz_when_Fp16Ops_l190_18;
          end else begin
            if(when_Fp16Ops_l186_12) begin
              _zz_add_result_6 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_12) begin
                _zz_add_result_6 = _zz_when_Fp16Ops_l190_18;
              end else begin
                if(when_Fp16Ops_l190_12) begin
                  _zz_add_result_6 = _zz_when_Fp16Ops_l188_12;
                end else begin
                  if(when_Fp16Ops_l236_12) begin
                    _zz_add_result_6 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_12) begin
                      _zz_add_result_6 = {{_zz_when_Fp16Ops_l228_51,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_12) begin
                        _zz_add_result_6 = {_zz_when_Fp16Ops_l228_51,15'h0};
                      end else begin
                        _zz_add_result_6 = {{_zz_when_Fp16Ops_l228_51,_zz__zz_add_result_6},_zz_add_result_6_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l177_12 = (_zz_when_Fp16Ops_l177_24 != _zz_when_Fp16Ops_l177_25);
  assign _zz_when_Fp16Ops_l228_48 = {1'b1,_zz_when_Fp16Ops_l188_12[9 : 0]};
  assign _zz_when_Fp16Ops_l228_49 = {1'b1,_zz_when_Fp16Ops_l190_18[9 : 0]};
  assign _zz_when_Fp16Ops_l228_50 = ((_zz_when_Fp16Ops_l217_48 < _zz_when_Fp16Ops_l217_49) || ((_zz_when_Fp16Ops_l217_49 == _zz_when_Fp16Ops_l217_48) && (_zz_when_Fp16Ops_l228_48 < _zz_when_Fp16Ops_l228_49)));
  assign _zz_when_Fp16Ops_l228_51 = (_zz_when_Fp16Ops_l228_50 ? _zz_when_Fp16Ops_l177_25 : _zz_when_Fp16Ops_l177_24);
  assign _zz_when_Fp16Ops_l217_50 = (_zz_when_Fp16Ops_l228_50 ? _zz_when_Fp16Ops_l217_49 : _zz_when_Fp16Ops_l217_48);
  assign _zz_when_Fp16Ops_l217_51 = (_zz_when_Fp16Ops_l217_50 - (_zz_when_Fp16Ops_l228_50 ? _zz_when_Fp16Ops_l217_48 : _zz_when_Fp16Ops_l217_49));
  assign _zz_when_Fp16Ops_l236_36 = {(_zz_when_Fp16Ops_l228_50 ? _zz_when_Fp16Ops_l228_49 : _zz_when_Fp16Ops_l228_48),2'b00};
  assign when_Fp16Ops_l217_12 = (5'h0d <= _zz_when_Fp16Ops_l217_51);
  always @(*) begin
    if(when_Fp16Ops_l217_12) begin
      _zz_when_Fp16Ops_l236_37 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_37 = ({(_zz_when_Fp16Ops_l228_50 ? _zz_when_Fp16Ops_l228_48 : _zz_when_Fp16Ops_l228_49),2'b00} >>> _zz_when_Fp16Ops_l217_51);
    end
  end

  assign when_Fp16Ops_l228_12 = (_zz_when_Fp16Ops_l228_51 != (_zz_when_Fp16Ops_l228_50 ? _zz_when_Fp16Ops_l177_24 : _zz_when_Fp16Ops_l177_25));
  always @(*) begin
    if(when_Fp16Ops_l228_12) begin
      _zz_when_Fp16Ops_l236_38 = (_zz__zz_when_Fp16Ops_l236_38 - _zz__zz_when_Fp16Ops_l236_38_1);
    end else begin
      _zz_when_Fp16Ops_l236_38 = (_zz__zz_when_Fp16Ops_l236_38_2 + _zz__zz_when_Fp16Ops_l236_38_3);
    end
  end

  assign when_Fp16Ops_l236_12 = (_zz_when_Fp16Ops_l236_38 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l276_12 = 4'b0000;
    if(when_Fp16Ops_l248_12) begin
      switch_Fp16Ops_l276_12 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l249_12) begin
        switch_Fp16Ops_l276_12 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l250_12) begin
          switch_Fp16Ops_l276_12 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l251_12) begin
            switch_Fp16Ops_l276_12 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l252_12) begin
              switch_Fp16Ops_l276_12 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l253_12) begin
                switch_Fp16Ops_l276_12 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l254_12) begin
                  switch_Fp16Ops_l276_12 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l255_12) begin
                    switch_Fp16Ops_l276_12 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l256_12) begin
                      switch_Fp16Ops_l276_12 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l257_12) begin
                        switch_Fp16Ops_l276_12 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l258_12) begin
                          switch_Fp16Ops_l276_12 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l259_12) begin
                            switch_Fp16Ops_l276_12 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l260_12) begin
                              switch_Fp16Ops_l276_12 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l276_12 = 4'b0000;
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l248_12 = _zz_when_Fp16Ops_l236_38[13];
  assign when_Fp16Ops_l249_12 = _zz_when_Fp16Ops_l236_38[12];
  assign when_Fp16Ops_l250_12 = _zz_when_Fp16Ops_l236_38[11];
  assign when_Fp16Ops_l251_12 = _zz_when_Fp16Ops_l236_38[10];
  assign when_Fp16Ops_l252_12 = _zz_when_Fp16Ops_l236_38[9];
  assign when_Fp16Ops_l253_12 = _zz_when_Fp16Ops_l236_38[8];
  assign when_Fp16Ops_l254_12 = _zz_when_Fp16Ops_l236_38[7];
  assign when_Fp16Ops_l255_12 = _zz_when_Fp16Ops_l236_38[6];
  assign when_Fp16Ops_l256_12 = _zz_when_Fp16Ops_l236_38[5];
  assign when_Fp16Ops_l257_12 = _zz_when_Fp16Ops_l236_38[4];
  assign when_Fp16Ops_l258_12 = _zz_when_Fp16Ops_l236_38[3];
  assign when_Fp16Ops_l259_12 = _zz_when_Fp16Ops_l236_38[2];
  assign when_Fp16Ops_l260_12 = _zz_when_Fp16Ops_l236_38[1];
  always @(*) begin
    case(switch_Fp16Ops_l276_12)
      4'b1101 : begin
        _zz_when_Fp16Ops_l302_24 = (_zz_when_Fp16Ops_l236_38 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l302_24 = _zz_when_Fp16Ops_l236_38;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l302_24 = (_zz_when_Fp16Ops_l236_38 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l302_24 = (_zz_when_Fp16Ops_l236_38 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l302_24 = (_zz_when_Fp16Ops_l236_38 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l302_24 = (_zz_when_Fp16Ops_l236_38 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l302_24 = (_zz_when_Fp16Ops_l236_38 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l302_24 = (_zz_when_Fp16Ops_l236_38 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l302_24 = (_zz_when_Fp16Ops_l236_38 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l302_24 = (_zz_when_Fp16Ops_l236_38 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l302_24 = (_zz_when_Fp16Ops_l236_38 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l302_24 = (_zz_when_Fp16Ops_l236_38 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l302_24 = (_zz_when_Fp16Ops_l236_38 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l302_24 = (_zz_when_Fp16Ops_l236_38 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l302_25 = (_zz__zz_when_Fp16Ops_l302_25 + _zz__zz_when_Fp16Ops_l302_25_2);
  assign when_Fp16Ops_l302_12 = _zz_when_Fp16Ops_l302_25[10];
  assign _zz_when_Fp16Ops_l308_12 = ($signed(_zz__zz_when_Fp16Ops_l308_12) + $signed(_zz__zz_when_Fp16Ops_l308_12_6));
  always @(*) begin
    if(when_Fp16Ops_l302_12) begin
      _zz_add_result_6_1 = 10'h0;
    end else begin
      _zz_add_result_6_1 = _zz_when_Fp16Ops_l302_25[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_12 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_12));
  assign when_Fp16Ops_l310_12 = ($signed(_zz_when_Fp16Ops_l308_12) <= $signed(8'h0));
  assign when_Fp16Ops_l176_12 = (when_Fp16Ops_l182_12 && when_Fp16Ops_l184_12);
  assign when_Fp16Ops_l186_12 = (when_Fp16Ops_l188_12 && when_Fp16Ops_l190_12);
  assign add_result_6 = _zz_add_result_6;
  assign _zz_when_Fp16Ops_l190_19 = {(! b_lanes_6[15]),b_lanes_6[14 : 0]};
  assign _zz_when_Fp16Ops_l188_13 = (((a_lanes_6[14 : 10] == 5'h0) && (a_lanes_6[9 : 0] != 10'h0)) ? {a_lanes_6[15],15'h0} : a_lanes_6);
  assign _zz_when_Fp16Ops_l190_20 = (((_zz_when_Fp16Ops_l190_19[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l190_19[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l190_19[15],15'h0} : _zz_when_Fp16Ops_l190_19);
  assign _zz_when_Fp16Ops_l177_26 = _zz_when_Fp16Ops_l188_13[15];
  assign _zz_when_Fp16Ops_l177_27 = _zz_when_Fp16Ops_l190_20[15];
  assign _zz_when_Fp16Ops_l217_52 = _zz_when_Fp16Ops_l188_13[14 : 10];
  assign _zz_when_Fp16Ops_l217_53 = _zz_when_Fp16Ops_l190_20[14 : 10];
  assign when_Fp16Ops_l188_13 = (_zz_when_Fp16Ops_l188_13[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_13 = (_zz_when_Fp16Ops_l190_20[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_13 = ((_zz_when_Fp16Ops_l188_13[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_13[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_13 = ((_zz_when_Fp16Ops_l190_20[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_20[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_13 = (((_zz_when_Fp16Ops_l188_13[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_13[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_20[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_20[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_13) begin
      _zz_sub_result_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_13) begin
        if(when_Fp16Ops_l177_13) begin
          _zz_sub_result_6 = 16'h7e00;
        end else begin
          _zz_sub_result_6 = _zz_when_Fp16Ops_l188_13;
        end
      end else begin
        if(when_Fp16Ops_l182_13) begin
          _zz_sub_result_6 = _zz_when_Fp16Ops_l188_13;
        end else begin
          if(when_Fp16Ops_l184_13) begin
            _zz_sub_result_6 = _zz_when_Fp16Ops_l190_20;
          end else begin
            if(when_Fp16Ops_l186_13) begin
              _zz_sub_result_6 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_13) begin
                _zz_sub_result_6 = _zz_when_Fp16Ops_l190_20;
              end else begin
                if(when_Fp16Ops_l190_13) begin
                  _zz_sub_result_6 = _zz_when_Fp16Ops_l188_13;
                end else begin
                  if(when_Fp16Ops_l236_13) begin
                    _zz_sub_result_6 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_13) begin
                      _zz_sub_result_6 = {{_zz_when_Fp16Ops_l228_55,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_13) begin
                        _zz_sub_result_6 = {_zz_when_Fp16Ops_l228_55,15'h0};
                      end else begin
                        _zz_sub_result_6 = {{_zz_when_Fp16Ops_l228_55,_zz__zz_sub_result_6},_zz_sub_result_6_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l177_13 = (_zz_when_Fp16Ops_l177_26 != _zz_when_Fp16Ops_l177_27);
  assign _zz_when_Fp16Ops_l228_52 = {1'b1,_zz_when_Fp16Ops_l188_13[9 : 0]};
  assign _zz_when_Fp16Ops_l228_53 = {1'b1,_zz_when_Fp16Ops_l190_20[9 : 0]};
  assign _zz_when_Fp16Ops_l228_54 = ((_zz_when_Fp16Ops_l217_52 < _zz_when_Fp16Ops_l217_53) || ((_zz_when_Fp16Ops_l217_53 == _zz_when_Fp16Ops_l217_52) && (_zz_when_Fp16Ops_l228_52 < _zz_when_Fp16Ops_l228_53)));
  assign _zz_when_Fp16Ops_l228_55 = (_zz_when_Fp16Ops_l228_54 ? _zz_when_Fp16Ops_l177_27 : _zz_when_Fp16Ops_l177_26);
  assign _zz_when_Fp16Ops_l217_54 = (_zz_when_Fp16Ops_l228_54 ? _zz_when_Fp16Ops_l217_53 : _zz_when_Fp16Ops_l217_52);
  assign _zz_when_Fp16Ops_l217_55 = (_zz_when_Fp16Ops_l217_54 - (_zz_when_Fp16Ops_l228_54 ? _zz_when_Fp16Ops_l217_52 : _zz_when_Fp16Ops_l217_53));
  assign _zz_when_Fp16Ops_l236_39 = {(_zz_when_Fp16Ops_l228_54 ? _zz_when_Fp16Ops_l228_53 : _zz_when_Fp16Ops_l228_52),2'b00};
  assign when_Fp16Ops_l217_13 = (5'h0d <= _zz_when_Fp16Ops_l217_55);
  always @(*) begin
    if(when_Fp16Ops_l217_13) begin
      _zz_when_Fp16Ops_l236_40 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_40 = ({(_zz_when_Fp16Ops_l228_54 ? _zz_when_Fp16Ops_l228_52 : _zz_when_Fp16Ops_l228_53),2'b00} >>> _zz_when_Fp16Ops_l217_55);
    end
  end

  assign when_Fp16Ops_l228_13 = (_zz_when_Fp16Ops_l228_55 != (_zz_when_Fp16Ops_l228_54 ? _zz_when_Fp16Ops_l177_26 : _zz_when_Fp16Ops_l177_27));
  always @(*) begin
    if(when_Fp16Ops_l228_13) begin
      _zz_when_Fp16Ops_l236_41 = (_zz__zz_when_Fp16Ops_l236_41 - _zz__zz_when_Fp16Ops_l236_41_1);
    end else begin
      _zz_when_Fp16Ops_l236_41 = (_zz__zz_when_Fp16Ops_l236_41_2 + _zz__zz_when_Fp16Ops_l236_41_3);
    end
  end

  assign when_Fp16Ops_l236_13 = (_zz_when_Fp16Ops_l236_41 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l276_13 = 4'b0000;
    if(when_Fp16Ops_l248_13) begin
      switch_Fp16Ops_l276_13 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l249_13) begin
        switch_Fp16Ops_l276_13 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l250_13) begin
          switch_Fp16Ops_l276_13 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l251_13) begin
            switch_Fp16Ops_l276_13 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l252_13) begin
              switch_Fp16Ops_l276_13 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l253_13) begin
                switch_Fp16Ops_l276_13 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l254_13) begin
                  switch_Fp16Ops_l276_13 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l255_13) begin
                    switch_Fp16Ops_l276_13 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l256_13) begin
                      switch_Fp16Ops_l276_13 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l257_13) begin
                        switch_Fp16Ops_l276_13 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l258_13) begin
                          switch_Fp16Ops_l276_13 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l259_13) begin
                            switch_Fp16Ops_l276_13 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l260_13) begin
                              switch_Fp16Ops_l276_13 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l276_13 = 4'b0000;
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l248_13 = _zz_when_Fp16Ops_l236_41[13];
  assign when_Fp16Ops_l249_13 = _zz_when_Fp16Ops_l236_41[12];
  assign when_Fp16Ops_l250_13 = _zz_when_Fp16Ops_l236_41[11];
  assign when_Fp16Ops_l251_13 = _zz_when_Fp16Ops_l236_41[10];
  assign when_Fp16Ops_l252_13 = _zz_when_Fp16Ops_l236_41[9];
  assign when_Fp16Ops_l253_13 = _zz_when_Fp16Ops_l236_41[8];
  assign when_Fp16Ops_l254_13 = _zz_when_Fp16Ops_l236_41[7];
  assign when_Fp16Ops_l255_13 = _zz_when_Fp16Ops_l236_41[6];
  assign when_Fp16Ops_l256_13 = _zz_when_Fp16Ops_l236_41[5];
  assign when_Fp16Ops_l257_13 = _zz_when_Fp16Ops_l236_41[4];
  assign when_Fp16Ops_l258_13 = _zz_when_Fp16Ops_l236_41[3];
  assign when_Fp16Ops_l259_13 = _zz_when_Fp16Ops_l236_41[2];
  assign when_Fp16Ops_l260_13 = _zz_when_Fp16Ops_l236_41[1];
  always @(*) begin
    case(switch_Fp16Ops_l276_13)
      4'b1101 : begin
        _zz_when_Fp16Ops_l302_26 = (_zz_when_Fp16Ops_l236_41 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l302_26 = _zz_when_Fp16Ops_l236_41;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l302_26 = (_zz_when_Fp16Ops_l236_41 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l302_26 = (_zz_when_Fp16Ops_l236_41 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l302_26 = (_zz_when_Fp16Ops_l236_41 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l302_26 = (_zz_when_Fp16Ops_l236_41 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l302_26 = (_zz_when_Fp16Ops_l236_41 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l302_26 = (_zz_when_Fp16Ops_l236_41 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l302_26 = (_zz_when_Fp16Ops_l236_41 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l302_26 = (_zz_when_Fp16Ops_l236_41 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l302_26 = (_zz_when_Fp16Ops_l236_41 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l302_26 = (_zz_when_Fp16Ops_l236_41 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l302_26 = (_zz_when_Fp16Ops_l236_41 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l302_26 = (_zz_when_Fp16Ops_l236_41 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l302_27 = (_zz__zz_when_Fp16Ops_l302_27 + _zz__zz_when_Fp16Ops_l302_27_2);
  assign when_Fp16Ops_l302_13 = _zz_when_Fp16Ops_l302_27[10];
  assign _zz_when_Fp16Ops_l308_13 = ($signed(_zz__zz_when_Fp16Ops_l308_13) + $signed(_zz__zz_when_Fp16Ops_l308_13_6));
  always @(*) begin
    if(when_Fp16Ops_l302_13) begin
      _zz_sub_result_6_1 = 10'h0;
    end else begin
      _zz_sub_result_6_1 = _zz_when_Fp16Ops_l302_27[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_13 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_13));
  assign when_Fp16Ops_l310_13 = ($signed(_zz_when_Fp16Ops_l308_13) <= $signed(8'h0));
  assign when_Fp16Ops_l176_13 = (when_Fp16Ops_l182_13 && when_Fp16Ops_l184_13);
  assign when_Fp16Ops_l186_13 = (when_Fp16Ops_l188_13 && when_Fp16Ops_l190_13);
  assign sub_result_6 = _zz_sub_result_6;
  assign _zz_when_Fp16Ops_l80_28 = (((a_lanes_6[14 : 10] == 5'h0) && (a_lanes_6[9 : 0] != 10'h0)) ? {a_lanes_6[15],15'h0} : a_lanes_6);
  assign _zz_when_Fp16Ops_l80_29 = (((b_lanes_6[14 : 10] == 5'h0) && (b_lanes_6[9 : 0] != 10'h0)) ? {b_lanes_6[15],15'h0} : b_lanes_6);
  assign _zz_mul_result_6_1 = (_zz_when_Fp16Ops_l80_28[15] ^ _zz_when_Fp16Ops_l80_29[15]);
  assign _zz_when_Fp16Ops_l82_56 = (_zz_when_Fp16Ops_l80_28[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_57 = (_zz_when_Fp16Ops_l80_29[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_58 = ((_zz_when_Fp16Ops_l80_28[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_28[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_59 = ((_zz_when_Fp16Ops_l80_29[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_29[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_14 = (((_zz_when_Fp16Ops_l80_28[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_28[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_29[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_29[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_14) begin
      _zz_mul_result_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_14) begin
        _zz_mul_result_6 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_14) begin
          _zz_mul_result_6 = {{_zz_mul_result_6_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_14) begin
            _zz_mul_result_6 = {_zz_mul_result_6_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_14) begin
              _zz_mul_result_6 = {{_zz_mul_result_6_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_14) begin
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

  assign _zz_when_Fp16Ops_l112_14 = ({1'b1,_zz_when_Fp16Ops_l80_28[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_29[9 : 0]});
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
      _zz_mul_result_6_2 = 10'h0;
    end else begin
      _zz_mul_result_6_2 = _zz_when_Fp16Ops_l125_44[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_14 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_14));
  assign when_Fp16Ops_l134_14 = ($signed(_zz_when_Fp16Ops_l132_14) <= $signed(8'h0));
  assign when_Fp16Ops_l82_14 = ((_zz_when_Fp16Ops_l82_58 && _zz_when_Fp16Ops_l82_57) || (_zz_when_Fp16Ops_l82_56 && _zz_when_Fp16Ops_l82_59));
  assign when_Fp16Ops_l84_14 = (_zz_when_Fp16Ops_l82_58 || _zz_when_Fp16Ops_l82_59);
  assign when_Fp16Ops_l86_14 = (_zz_when_Fp16Ops_l82_56 || _zz_when_Fp16Ops_l82_57);
  assign mul_result_6 = _zz_mul_result_6;
  assign _zz_when_Fp16Ops_l188_14 = (((a_lanes_7[14 : 10] == 5'h0) && (a_lanes_7[9 : 0] != 10'h0)) ? {a_lanes_7[15],15'h0} : a_lanes_7);
  assign _zz_when_Fp16Ops_l190_21 = (((b_lanes_7[14 : 10] == 5'h0) && (b_lanes_7[9 : 0] != 10'h0)) ? {b_lanes_7[15],15'h0} : b_lanes_7);
  assign _zz_when_Fp16Ops_l177_28 = _zz_when_Fp16Ops_l188_14[15];
  assign _zz_when_Fp16Ops_l177_29 = _zz_when_Fp16Ops_l190_21[15];
  assign _zz_when_Fp16Ops_l217_56 = _zz_when_Fp16Ops_l188_14[14 : 10];
  assign _zz_when_Fp16Ops_l217_57 = _zz_when_Fp16Ops_l190_21[14 : 10];
  assign when_Fp16Ops_l188_14 = (_zz_when_Fp16Ops_l188_14[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_14 = (_zz_when_Fp16Ops_l190_21[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_14 = ((_zz_when_Fp16Ops_l188_14[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_14[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_14 = ((_zz_when_Fp16Ops_l190_21[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_21[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_14 = (((_zz_when_Fp16Ops_l188_14[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_14[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_21[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_21[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_14) begin
      _zz_add_result_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_14) begin
        if(when_Fp16Ops_l177_14) begin
          _zz_add_result_7 = 16'h7e00;
        end else begin
          _zz_add_result_7 = _zz_when_Fp16Ops_l188_14;
        end
      end else begin
        if(when_Fp16Ops_l182_14) begin
          _zz_add_result_7 = _zz_when_Fp16Ops_l188_14;
        end else begin
          if(when_Fp16Ops_l184_14) begin
            _zz_add_result_7 = _zz_when_Fp16Ops_l190_21;
          end else begin
            if(when_Fp16Ops_l186_14) begin
              _zz_add_result_7 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_14) begin
                _zz_add_result_7 = _zz_when_Fp16Ops_l190_21;
              end else begin
                if(when_Fp16Ops_l190_14) begin
                  _zz_add_result_7 = _zz_when_Fp16Ops_l188_14;
                end else begin
                  if(when_Fp16Ops_l236_14) begin
                    _zz_add_result_7 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_14) begin
                      _zz_add_result_7 = {{_zz_when_Fp16Ops_l228_59,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_14) begin
                        _zz_add_result_7 = {_zz_when_Fp16Ops_l228_59,15'h0};
                      end else begin
                        _zz_add_result_7 = {{_zz_when_Fp16Ops_l228_59,_zz__zz_add_result_7},_zz_add_result_7_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l177_14 = (_zz_when_Fp16Ops_l177_28 != _zz_when_Fp16Ops_l177_29);
  assign _zz_when_Fp16Ops_l228_56 = {1'b1,_zz_when_Fp16Ops_l188_14[9 : 0]};
  assign _zz_when_Fp16Ops_l228_57 = {1'b1,_zz_when_Fp16Ops_l190_21[9 : 0]};
  assign _zz_when_Fp16Ops_l228_58 = ((_zz_when_Fp16Ops_l217_56 < _zz_when_Fp16Ops_l217_57) || ((_zz_when_Fp16Ops_l217_57 == _zz_when_Fp16Ops_l217_56) && (_zz_when_Fp16Ops_l228_56 < _zz_when_Fp16Ops_l228_57)));
  assign _zz_when_Fp16Ops_l228_59 = (_zz_when_Fp16Ops_l228_58 ? _zz_when_Fp16Ops_l177_29 : _zz_when_Fp16Ops_l177_28);
  assign _zz_when_Fp16Ops_l217_58 = (_zz_when_Fp16Ops_l228_58 ? _zz_when_Fp16Ops_l217_57 : _zz_when_Fp16Ops_l217_56);
  assign _zz_when_Fp16Ops_l217_59 = (_zz_when_Fp16Ops_l217_58 - (_zz_when_Fp16Ops_l228_58 ? _zz_when_Fp16Ops_l217_56 : _zz_when_Fp16Ops_l217_57));
  assign _zz_when_Fp16Ops_l236_42 = {(_zz_when_Fp16Ops_l228_58 ? _zz_when_Fp16Ops_l228_57 : _zz_when_Fp16Ops_l228_56),2'b00};
  assign when_Fp16Ops_l217_14 = (5'h0d <= _zz_when_Fp16Ops_l217_59);
  always @(*) begin
    if(when_Fp16Ops_l217_14) begin
      _zz_when_Fp16Ops_l236_43 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_43 = ({(_zz_when_Fp16Ops_l228_58 ? _zz_when_Fp16Ops_l228_56 : _zz_when_Fp16Ops_l228_57),2'b00} >>> _zz_when_Fp16Ops_l217_59);
    end
  end

  assign when_Fp16Ops_l228_14 = (_zz_when_Fp16Ops_l228_59 != (_zz_when_Fp16Ops_l228_58 ? _zz_when_Fp16Ops_l177_28 : _zz_when_Fp16Ops_l177_29));
  always @(*) begin
    if(when_Fp16Ops_l228_14) begin
      _zz_when_Fp16Ops_l236_44 = (_zz__zz_when_Fp16Ops_l236_44 - _zz__zz_when_Fp16Ops_l236_44_1);
    end else begin
      _zz_when_Fp16Ops_l236_44 = (_zz__zz_when_Fp16Ops_l236_44_2 + _zz__zz_when_Fp16Ops_l236_44_3);
    end
  end

  assign when_Fp16Ops_l236_14 = (_zz_when_Fp16Ops_l236_44 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l276_14 = 4'b0000;
    if(when_Fp16Ops_l248_14) begin
      switch_Fp16Ops_l276_14 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l249_14) begin
        switch_Fp16Ops_l276_14 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l250_14) begin
          switch_Fp16Ops_l276_14 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l251_14) begin
            switch_Fp16Ops_l276_14 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l252_14) begin
              switch_Fp16Ops_l276_14 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l253_14) begin
                switch_Fp16Ops_l276_14 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l254_14) begin
                  switch_Fp16Ops_l276_14 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l255_14) begin
                    switch_Fp16Ops_l276_14 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l256_14) begin
                      switch_Fp16Ops_l276_14 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l257_14) begin
                        switch_Fp16Ops_l276_14 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l258_14) begin
                          switch_Fp16Ops_l276_14 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l259_14) begin
                            switch_Fp16Ops_l276_14 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l260_14) begin
                              switch_Fp16Ops_l276_14 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l276_14 = 4'b0000;
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l248_14 = _zz_when_Fp16Ops_l236_44[13];
  assign when_Fp16Ops_l249_14 = _zz_when_Fp16Ops_l236_44[12];
  assign when_Fp16Ops_l250_14 = _zz_when_Fp16Ops_l236_44[11];
  assign when_Fp16Ops_l251_14 = _zz_when_Fp16Ops_l236_44[10];
  assign when_Fp16Ops_l252_14 = _zz_when_Fp16Ops_l236_44[9];
  assign when_Fp16Ops_l253_14 = _zz_when_Fp16Ops_l236_44[8];
  assign when_Fp16Ops_l254_14 = _zz_when_Fp16Ops_l236_44[7];
  assign when_Fp16Ops_l255_14 = _zz_when_Fp16Ops_l236_44[6];
  assign when_Fp16Ops_l256_14 = _zz_when_Fp16Ops_l236_44[5];
  assign when_Fp16Ops_l257_14 = _zz_when_Fp16Ops_l236_44[4];
  assign when_Fp16Ops_l258_14 = _zz_when_Fp16Ops_l236_44[3];
  assign when_Fp16Ops_l259_14 = _zz_when_Fp16Ops_l236_44[2];
  assign when_Fp16Ops_l260_14 = _zz_when_Fp16Ops_l236_44[1];
  always @(*) begin
    case(switch_Fp16Ops_l276_14)
      4'b1101 : begin
        _zz_when_Fp16Ops_l302_28 = (_zz_when_Fp16Ops_l236_44 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l302_28 = _zz_when_Fp16Ops_l236_44;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l302_28 = (_zz_when_Fp16Ops_l236_44 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l302_28 = (_zz_when_Fp16Ops_l236_44 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l302_28 = (_zz_when_Fp16Ops_l236_44 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l302_28 = (_zz_when_Fp16Ops_l236_44 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l302_28 = (_zz_when_Fp16Ops_l236_44 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l302_28 = (_zz_when_Fp16Ops_l236_44 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l302_28 = (_zz_when_Fp16Ops_l236_44 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l302_28 = (_zz_when_Fp16Ops_l236_44 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l302_28 = (_zz_when_Fp16Ops_l236_44 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l302_28 = (_zz_when_Fp16Ops_l236_44 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l302_28 = (_zz_when_Fp16Ops_l236_44 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l302_28 = (_zz_when_Fp16Ops_l236_44 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l302_29 = (_zz__zz_when_Fp16Ops_l302_29 + _zz__zz_when_Fp16Ops_l302_29_2);
  assign when_Fp16Ops_l302_14 = _zz_when_Fp16Ops_l302_29[10];
  assign _zz_when_Fp16Ops_l308_14 = ($signed(_zz__zz_when_Fp16Ops_l308_14) + $signed(_zz__zz_when_Fp16Ops_l308_14_6));
  always @(*) begin
    if(when_Fp16Ops_l302_14) begin
      _zz_add_result_7_1 = 10'h0;
    end else begin
      _zz_add_result_7_1 = _zz_when_Fp16Ops_l302_29[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_14 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_14));
  assign when_Fp16Ops_l310_14 = ($signed(_zz_when_Fp16Ops_l308_14) <= $signed(8'h0));
  assign when_Fp16Ops_l176_14 = (when_Fp16Ops_l182_14 && when_Fp16Ops_l184_14);
  assign when_Fp16Ops_l186_14 = (when_Fp16Ops_l188_14 && when_Fp16Ops_l190_14);
  assign add_result_7 = _zz_add_result_7;
  assign _zz_when_Fp16Ops_l190_22 = {(! b_lanes_7[15]),b_lanes_7[14 : 0]};
  assign _zz_when_Fp16Ops_l188_15 = (((a_lanes_7[14 : 10] == 5'h0) && (a_lanes_7[9 : 0] != 10'h0)) ? {a_lanes_7[15],15'h0} : a_lanes_7);
  assign _zz_when_Fp16Ops_l190_23 = (((_zz_when_Fp16Ops_l190_22[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l190_22[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l190_22[15],15'h0} : _zz_when_Fp16Ops_l190_22);
  assign _zz_when_Fp16Ops_l177_30 = _zz_when_Fp16Ops_l188_15[15];
  assign _zz_when_Fp16Ops_l177_31 = _zz_when_Fp16Ops_l190_23[15];
  assign _zz_when_Fp16Ops_l217_60 = _zz_when_Fp16Ops_l188_15[14 : 10];
  assign _zz_when_Fp16Ops_l217_61 = _zz_when_Fp16Ops_l190_23[14 : 10];
  assign when_Fp16Ops_l188_15 = (_zz_when_Fp16Ops_l188_15[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_15 = (_zz_when_Fp16Ops_l190_23[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_15 = ((_zz_when_Fp16Ops_l188_15[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_15[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_15 = ((_zz_when_Fp16Ops_l190_23[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_23[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_15 = (((_zz_when_Fp16Ops_l188_15[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_15[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_23[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_23[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_15) begin
      _zz_sub_result_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_15) begin
        if(when_Fp16Ops_l177_15) begin
          _zz_sub_result_7 = 16'h7e00;
        end else begin
          _zz_sub_result_7 = _zz_when_Fp16Ops_l188_15;
        end
      end else begin
        if(when_Fp16Ops_l182_15) begin
          _zz_sub_result_7 = _zz_when_Fp16Ops_l188_15;
        end else begin
          if(when_Fp16Ops_l184_15) begin
            _zz_sub_result_7 = _zz_when_Fp16Ops_l190_23;
          end else begin
            if(when_Fp16Ops_l186_15) begin
              _zz_sub_result_7 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_15) begin
                _zz_sub_result_7 = _zz_when_Fp16Ops_l190_23;
              end else begin
                if(when_Fp16Ops_l190_15) begin
                  _zz_sub_result_7 = _zz_when_Fp16Ops_l188_15;
                end else begin
                  if(when_Fp16Ops_l236_15) begin
                    _zz_sub_result_7 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_15) begin
                      _zz_sub_result_7 = {{_zz_when_Fp16Ops_l228_63,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_15) begin
                        _zz_sub_result_7 = {_zz_when_Fp16Ops_l228_63,15'h0};
                      end else begin
                        _zz_sub_result_7 = {{_zz_when_Fp16Ops_l228_63,_zz__zz_sub_result_7},_zz_sub_result_7_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l177_15 = (_zz_when_Fp16Ops_l177_30 != _zz_when_Fp16Ops_l177_31);
  assign _zz_when_Fp16Ops_l228_60 = {1'b1,_zz_when_Fp16Ops_l188_15[9 : 0]};
  assign _zz_when_Fp16Ops_l228_61 = {1'b1,_zz_when_Fp16Ops_l190_23[9 : 0]};
  assign _zz_when_Fp16Ops_l228_62 = ((_zz_when_Fp16Ops_l217_60 < _zz_when_Fp16Ops_l217_61) || ((_zz_when_Fp16Ops_l217_61 == _zz_when_Fp16Ops_l217_60) && (_zz_when_Fp16Ops_l228_60 < _zz_when_Fp16Ops_l228_61)));
  assign _zz_when_Fp16Ops_l228_63 = (_zz_when_Fp16Ops_l228_62 ? _zz_when_Fp16Ops_l177_31 : _zz_when_Fp16Ops_l177_30);
  assign _zz_when_Fp16Ops_l217_62 = (_zz_when_Fp16Ops_l228_62 ? _zz_when_Fp16Ops_l217_61 : _zz_when_Fp16Ops_l217_60);
  assign _zz_when_Fp16Ops_l217_63 = (_zz_when_Fp16Ops_l217_62 - (_zz_when_Fp16Ops_l228_62 ? _zz_when_Fp16Ops_l217_60 : _zz_when_Fp16Ops_l217_61));
  assign _zz_when_Fp16Ops_l236_45 = {(_zz_when_Fp16Ops_l228_62 ? _zz_when_Fp16Ops_l228_61 : _zz_when_Fp16Ops_l228_60),2'b00};
  assign when_Fp16Ops_l217_15 = (5'h0d <= _zz_when_Fp16Ops_l217_63);
  always @(*) begin
    if(when_Fp16Ops_l217_15) begin
      _zz_when_Fp16Ops_l236_46 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_46 = ({(_zz_when_Fp16Ops_l228_62 ? _zz_when_Fp16Ops_l228_60 : _zz_when_Fp16Ops_l228_61),2'b00} >>> _zz_when_Fp16Ops_l217_63);
    end
  end

  assign when_Fp16Ops_l228_15 = (_zz_when_Fp16Ops_l228_63 != (_zz_when_Fp16Ops_l228_62 ? _zz_when_Fp16Ops_l177_30 : _zz_when_Fp16Ops_l177_31));
  always @(*) begin
    if(when_Fp16Ops_l228_15) begin
      _zz_when_Fp16Ops_l236_47 = (_zz__zz_when_Fp16Ops_l236_47 - _zz__zz_when_Fp16Ops_l236_47_1);
    end else begin
      _zz_when_Fp16Ops_l236_47 = (_zz__zz_when_Fp16Ops_l236_47_2 + _zz__zz_when_Fp16Ops_l236_47_3);
    end
  end

  assign when_Fp16Ops_l236_15 = (_zz_when_Fp16Ops_l236_47 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l276_15 = 4'b0000;
    if(when_Fp16Ops_l248_15) begin
      switch_Fp16Ops_l276_15 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l249_15) begin
        switch_Fp16Ops_l276_15 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l250_15) begin
          switch_Fp16Ops_l276_15 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l251_15) begin
            switch_Fp16Ops_l276_15 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l252_15) begin
              switch_Fp16Ops_l276_15 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l253_15) begin
                switch_Fp16Ops_l276_15 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l254_15) begin
                  switch_Fp16Ops_l276_15 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l255_15) begin
                    switch_Fp16Ops_l276_15 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l256_15) begin
                      switch_Fp16Ops_l276_15 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l257_15) begin
                        switch_Fp16Ops_l276_15 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l258_15) begin
                          switch_Fp16Ops_l276_15 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l259_15) begin
                            switch_Fp16Ops_l276_15 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l260_15) begin
                              switch_Fp16Ops_l276_15 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l276_15 = 4'b0000;
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l248_15 = _zz_when_Fp16Ops_l236_47[13];
  assign when_Fp16Ops_l249_15 = _zz_when_Fp16Ops_l236_47[12];
  assign when_Fp16Ops_l250_15 = _zz_when_Fp16Ops_l236_47[11];
  assign when_Fp16Ops_l251_15 = _zz_when_Fp16Ops_l236_47[10];
  assign when_Fp16Ops_l252_15 = _zz_when_Fp16Ops_l236_47[9];
  assign when_Fp16Ops_l253_15 = _zz_when_Fp16Ops_l236_47[8];
  assign when_Fp16Ops_l254_15 = _zz_when_Fp16Ops_l236_47[7];
  assign when_Fp16Ops_l255_15 = _zz_when_Fp16Ops_l236_47[6];
  assign when_Fp16Ops_l256_15 = _zz_when_Fp16Ops_l236_47[5];
  assign when_Fp16Ops_l257_15 = _zz_when_Fp16Ops_l236_47[4];
  assign when_Fp16Ops_l258_15 = _zz_when_Fp16Ops_l236_47[3];
  assign when_Fp16Ops_l259_15 = _zz_when_Fp16Ops_l236_47[2];
  assign when_Fp16Ops_l260_15 = _zz_when_Fp16Ops_l236_47[1];
  always @(*) begin
    case(switch_Fp16Ops_l276_15)
      4'b1101 : begin
        _zz_when_Fp16Ops_l302_30 = (_zz_when_Fp16Ops_l236_47 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l302_30 = _zz_when_Fp16Ops_l236_47;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l302_30 = (_zz_when_Fp16Ops_l236_47 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l302_30 = (_zz_when_Fp16Ops_l236_47 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l302_30 = (_zz_when_Fp16Ops_l236_47 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l302_30 = (_zz_when_Fp16Ops_l236_47 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l302_30 = (_zz_when_Fp16Ops_l236_47 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l302_30 = (_zz_when_Fp16Ops_l236_47 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l302_30 = (_zz_when_Fp16Ops_l236_47 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l302_30 = (_zz_when_Fp16Ops_l236_47 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l302_30 = (_zz_when_Fp16Ops_l236_47 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l302_30 = (_zz_when_Fp16Ops_l236_47 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l302_30 = (_zz_when_Fp16Ops_l236_47 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l302_30 = (_zz_when_Fp16Ops_l236_47 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l302_31 = (_zz__zz_when_Fp16Ops_l302_31 + _zz__zz_when_Fp16Ops_l302_31_2);
  assign when_Fp16Ops_l302_15 = _zz_when_Fp16Ops_l302_31[10];
  assign _zz_when_Fp16Ops_l308_15 = ($signed(_zz__zz_when_Fp16Ops_l308_15) + $signed(_zz__zz_when_Fp16Ops_l308_15_6));
  always @(*) begin
    if(when_Fp16Ops_l302_15) begin
      _zz_sub_result_7_1 = 10'h0;
    end else begin
      _zz_sub_result_7_1 = _zz_when_Fp16Ops_l302_31[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_15 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_15));
  assign when_Fp16Ops_l310_15 = ($signed(_zz_when_Fp16Ops_l308_15) <= $signed(8'h0));
  assign when_Fp16Ops_l176_15 = (when_Fp16Ops_l182_15 && when_Fp16Ops_l184_15);
  assign when_Fp16Ops_l186_15 = (when_Fp16Ops_l188_15 && when_Fp16Ops_l190_15);
  assign sub_result_7 = _zz_sub_result_7;
  assign _zz_when_Fp16Ops_l80_30 = (((a_lanes_7[14 : 10] == 5'h0) && (a_lanes_7[9 : 0] != 10'h0)) ? {a_lanes_7[15],15'h0} : a_lanes_7);
  assign _zz_when_Fp16Ops_l80_31 = (((b_lanes_7[14 : 10] == 5'h0) && (b_lanes_7[9 : 0] != 10'h0)) ? {b_lanes_7[15],15'h0} : b_lanes_7);
  assign _zz_mul_result_7_1 = (_zz_when_Fp16Ops_l80_30[15] ^ _zz_when_Fp16Ops_l80_31[15]);
  assign _zz_when_Fp16Ops_l82_60 = (_zz_when_Fp16Ops_l80_30[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_61 = (_zz_when_Fp16Ops_l80_31[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_62 = ((_zz_when_Fp16Ops_l80_30[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_30[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_63 = ((_zz_when_Fp16Ops_l80_31[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_31[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_15 = (((_zz_when_Fp16Ops_l80_30[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_30[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_31[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_31[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_15) begin
      _zz_mul_result_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_15) begin
        _zz_mul_result_7 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_15) begin
          _zz_mul_result_7 = {{_zz_mul_result_7_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_15) begin
            _zz_mul_result_7 = {_zz_mul_result_7_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_15) begin
              _zz_mul_result_7 = {{_zz_mul_result_7_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_15) begin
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

  assign _zz_when_Fp16Ops_l112_15 = ({1'b1,_zz_when_Fp16Ops_l80_30[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_31[9 : 0]});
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
      _zz_mul_result_7_2 = 10'h0;
    end else begin
      _zz_mul_result_7_2 = _zz_when_Fp16Ops_l125_47[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_15 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_15));
  assign when_Fp16Ops_l134_15 = ($signed(_zz_when_Fp16Ops_l132_15) <= $signed(8'h0));
  assign when_Fp16Ops_l82_15 = ((_zz_when_Fp16Ops_l82_62 && _zz_when_Fp16Ops_l82_61) || (_zz_when_Fp16Ops_l82_60 && _zz_when_Fp16Ops_l82_63));
  assign when_Fp16Ops_l84_15 = (_zz_when_Fp16Ops_l82_62 || _zz_when_Fp16Ops_l82_63);
  assign when_Fp16Ops_l86_15 = (_zz_when_Fp16Ops_l82_60 || _zz_when_Fp16Ops_l82_61);
  assign mul_result_7 = _zz_mul_result_7;
  assign _zz_max_result_0 = a_lanes_0[15];
  assign _zz_max_result_0_1 = b_lanes_0[15];
  assign _zz_max_result_0_2 = a_lanes_0[14 : 0];
  assign _zz_max_result_0_3 = b_lanes_0[14 : 0];
  assign max_result_0 = (((((_zz_max_result_0_4 == _zz_max_result_0_5) && (_zz_max_result_0_6 != _zz_max_result_0_7)) || ((_zz_max_result_0_8 == _zz_max_result_0_9) && (_zz_max_result_0_10 != _zz_max_result_0_11))) ? 1'b0 : (((_zz_max_result_0_12 && _zz_max_result_0_13) || (_zz_max_result_0_14 && _zz_max_result_0_15)) || ((_zz_max_result_0 && _zz_max_result_0_1) && (_zz_max_result_0_2 < _zz_max_result_0_3)))) ? a_lanes_0 : b_lanes_0);
  assign _zz_min_result_0 = b_lanes_0[15];
  assign _zz_min_result_0_1 = a_lanes_0[15];
  assign _zz_min_result_0_2 = b_lanes_0[14 : 0];
  assign _zz_min_result_0_3 = a_lanes_0[14 : 0];
  assign min_result_0 = (((((_zz_min_result_0_4 == _zz_min_result_0_5) && (_zz_min_result_0_6 != _zz_min_result_0_7)) || ((_zz_min_result_0_8 == _zz_min_result_0_9) && (_zz_min_result_0_10 != _zz_min_result_0_11))) ? 1'b0 : (((_zz_min_result_0_12 && _zz_min_result_0_13) || (_zz_min_result_0_14 && _zz_min_result_0_15)) || ((_zz_min_result_0 && _zz_min_result_0_1) && (_zz_min_result_0_2 < _zz_min_result_0_3)))) ? a_lanes_0 : b_lanes_0);
  assign _zz_max_result_1 = a_lanes_1[15];
  assign _zz_max_result_1_1 = b_lanes_1[15];
  assign _zz_max_result_1_2 = a_lanes_1[14 : 0];
  assign _zz_max_result_1_3 = b_lanes_1[14 : 0];
  assign max_result_1 = (((((_zz_max_result_1_4 == _zz_max_result_1_5) && (_zz_max_result_1_6 != _zz_max_result_1_7)) || ((_zz_max_result_1_8 == _zz_max_result_1_9) && (_zz_max_result_1_10 != _zz_max_result_1_11))) ? 1'b0 : (((_zz_max_result_1_12 && _zz_max_result_1_13) || (_zz_max_result_1_14 && _zz_max_result_1_15)) || ((_zz_max_result_1 && _zz_max_result_1_1) && (_zz_max_result_1_2 < _zz_max_result_1_3)))) ? a_lanes_1 : b_lanes_1);
  assign _zz_min_result_1 = b_lanes_1[15];
  assign _zz_min_result_1_1 = a_lanes_1[15];
  assign _zz_min_result_1_2 = b_lanes_1[14 : 0];
  assign _zz_min_result_1_3 = a_lanes_1[14 : 0];
  assign min_result_1 = (((((_zz_min_result_1_4 == _zz_min_result_1_5) && (_zz_min_result_1_6 != _zz_min_result_1_7)) || ((_zz_min_result_1_8 == _zz_min_result_1_9) && (_zz_min_result_1_10 != _zz_min_result_1_11))) ? 1'b0 : (((_zz_min_result_1_12 && _zz_min_result_1_13) || (_zz_min_result_1_14 && _zz_min_result_1_15)) || ((_zz_min_result_1 && _zz_min_result_1_1) && (_zz_min_result_1_2 < _zz_min_result_1_3)))) ? a_lanes_1 : b_lanes_1);
  assign _zz_max_result_2 = a_lanes_2[15];
  assign _zz_max_result_2_1 = b_lanes_2[15];
  assign _zz_max_result_2_2 = a_lanes_2[14 : 0];
  assign _zz_max_result_2_3 = b_lanes_2[14 : 0];
  assign max_result_2 = (((((_zz_max_result_2_4 == _zz_max_result_2_5) && (_zz_max_result_2_6 != _zz_max_result_2_7)) || ((_zz_max_result_2_8 == _zz_max_result_2_9) && (_zz_max_result_2_10 != _zz_max_result_2_11))) ? 1'b0 : (((_zz_max_result_2_12 && _zz_max_result_2_13) || (_zz_max_result_2_14 && _zz_max_result_2_15)) || ((_zz_max_result_2 && _zz_max_result_2_1) && (_zz_max_result_2_2 < _zz_max_result_2_3)))) ? a_lanes_2 : b_lanes_2);
  assign _zz_min_result_2 = b_lanes_2[15];
  assign _zz_min_result_2_1 = a_lanes_2[15];
  assign _zz_min_result_2_2 = b_lanes_2[14 : 0];
  assign _zz_min_result_2_3 = a_lanes_2[14 : 0];
  assign min_result_2 = (((((_zz_min_result_2_4 == _zz_min_result_2_5) && (_zz_min_result_2_6 != _zz_min_result_2_7)) || ((_zz_min_result_2_8 == _zz_min_result_2_9) && (_zz_min_result_2_10 != _zz_min_result_2_11))) ? 1'b0 : (((_zz_min_result_2_12 && _zz_min_result_2_13) || (_zz_min_result_2_14 && _zz_min_result_2_15)) || ((_zz_min_result_2 && _zz_min_result_2_1) && (_zz_min_result_2_2 < _zz_min_result_2_3)))) ? a_lanes_2 : b_lanes_2);
  assign _zz_max_result_3 = a_lanes_3[15];
  assign _zz_max_result_3_1 = b_lanes_3[15];
  assign _zz_max_result_3_2 = a_lanes_3[14 : 0];
  assign _zz_max_result_3_3 = b_lanes_3[14 : 0];
  assign max_result_3 = (((((_zz_max_result_3_4 == _zz_max_result_3_5) && (_zz_max_result_3_6 != _zz_max_result_3_7)) || ((_zz_max_result_3_8 == _zz_max_result_3_9) && (_zz_max_result_3_10 != _zz_max_result_3_11))) ? 1'b0 : (((_zz_max_result_3_12 && _zz_max_result_3_13) || (_zz_max_result_3_14 && _zz_max_result_3_15)) || ((_zz_max_result_3 && _zz_max_result_3_1) && (_zz_max_result_3_2 < _zz_max_result_3_3)))) ? a_lanes_3 : b_lanes_3);
  assign _zz_min_result_3 = b_lanes_3[15];
  assign _zz_min_result_3_1 = a_lanes_3[15];
  assign _zz_min_result_3_2 = b_lanes_3[14 : 0];
  assign _zz_min_result_3_3 = a_lanes_3[14 : 0];
  assign min_result_3 = (((((_zz_min_result_3_4 == _zz_min_result_3_5) && (_zz_min_result_3_6 != _zz_min_result_3_7)) || ((_zz_min_result_3_8 == _zz_min_result_3_9) && (_zz_min_result_3_10 != _zz_min_result_3_11))) ? 1'b0 : (((_zz_min_result_3_12 && _zz_min_result_3_13) || (_zz_min_result_3_14 && _zz_min_result_3_15)) || ((_zz_min_result_3 && _zz_min_result_3_1) && (_zz_min_result_3_2 < _zz_min_result_3_3)))) ? a_lanes_3 : b_lanes_3);
  assign _zz_max_result_4 = a_lanes_4[15];
  assign _zz_max_result_4_1 = b_lanes_4[15];
  assign _zz_max_result_4_2 = a_lanes_4[14 : 0];
  assign _zz_max_result_4_3 = b_lanes_4[14 : 0];
  assign max_result_4 = (((((_zz_max_result_4_4 == _zz_max_result_4_5) && (_zz_max_result_4_6 != _zz_max_result_4_7)) || ((_zz_max_result_4_8 == _zz_max_result_4_9) && (_zz_max_result_4_10 != _zz_max_result_4_11))) ? 1'b0 : (((_zz_max_result_4_12 && _zz_max_result_4_13) || (_zz_max_result_4_14 && _zz_max_result_4_15)) || ((_zz_max_result_4 && _zz_max_result_4_1) && (_zz_max_result_4_2 < _zz_max_result_4_3)))) ? a_lanes_4 : b_lanes_4);
  assign _zz_min_result_4 = b_lanes_4[15];
  assign _zz_min_result_4_1 = a_lanes_4[15];
  assign _zz_min_result_4_2 = b_lanes_4[14 : 0];
  assign _zz_min_result_4_3 = a_lanes_4[14 : 0];
  assign min_result_4 = (((((_zz_min_result_4_4 == _zz_min_result_4_5) && (_zz_min_result_4_6 != _zz_min_result_4_7)) || ((_zz_min_result_4_8 == _zz_min_result_4_9) && (_zz_min_result_4_10 != _zz_min_result_4_11))) ? 1'b0 : (((_zz_min_result_4_12 && _zz_min_result_4_13) || (_zz_min_result_4_14 && _zz_min_result_4_15)) || ((_zz_min_result_4 && _zz_min_result_4_1) && (_zz_min_result_4_2 < _zz_min_result_4_3)))) ? a_lanes_4 : b_lanes_4);
  assign _zz_max_result_5 = a_lanes_5[15];
  assign _zz_max_result_5_1 = b_lanes_5[15];
  assign _zz_max_result_5_2 = a_lanes_5[14 : 0];
  assign _zz_max_result_5_3 = b_lanes_5[14 : 0];
  assign max_result_5 = (((((_zz_max_result_5_4 == _zz_max_result_5_5) && (_zz_max_result_5_6 != _zz_max_result_5_7)) || ((_zz_max_result_5_8 == _zz_max_result_5_9) && (_zz_max_result_5_10 != _zz_max_result_5_11))) ? 1'b0 : (((_zz_max_result_5_12 && _zz_max_result_5_13) || (_zz_max_result_5_14 && _zz_max_result_5_15)) || ((_zz_max_result_5 && _zz_max_result_5_1) && (_zz_max_result_5_2 < _zz_max_result_5_3)))) ? a_lanes_5 : b_lanes_5);
  assign _zz_min_result_5 = b_lanes_5[15];
  assign _zz_min_result_5_1 = a_lanes_5[15];
  assign _zz_min_result_5_2 = b_lanes_5[14 : 0];
  assign _zz_min_result_5_3 = a_lanes_5[14 : 0];
  assign min_result_5 = (((((_zz_min_result_5_4 == _zz_min_result_5_5) && (_zz_min_result_5_6 != _zz_min_result_5_7)) || ((_zz_min_result_5_8 == _zz_min_result_5_9) && (_zz_min_result_5_10 != _zz_min_result_5_11))) ? 1'b0 : (((_zz_min_result_5_12 && _zz_min_result_5_13) || (_zz_min_result_5_14 && _zz_min_result_5_15)) || ((_zz_min_result_5 && _zz_min_result_5_1) && (_zz_min_result_5_2 < _zz_min_result_5_3)))) ? a_lanes_5 : b_lanes_5);
  assign _zz_max_result_6 = a_lanes_6[15];
  assign _zz_max_result_6_1 = b_lanes_6[15];
  assign _zz_max_result_6_2 = a_lanes_6[14 : 0];
  assign _zz_max_result_6_3 = b_lanes_6[14 : 0];
  assign max_result_6 = (((((_zz_max_result_6_4 == _zz_max_result_6_5) && (_zz_max_result_6_6 != _zz_max_result_6_7)) || ((_zz_max_result_6_8 == _zz_max_result_6_9) && (_zz_max_result_6_10 != _zz_max_result_6_11))) ? 1'b0 : (((_zz_max_result_6_12 && _zz_max_result_6_13) || (_zz_max_result_6_14 && _zz_max_result_6_15)) || ((_zz_max_result_6 && _zz_max_result_6_1) && (_zz_max_result_6_2 < _zz_max_result_6_3)))) ? a_lanes_6 : b_lanes_6);
  assign _zz_min_result_6 = b_lanes_6[15];
  assign _zz_min_result_6_1 = a_lanes_6[15];
  assign _zz_min_result_6_2 = b_lanes_6[14 : 0];
  assign _zz_min_result_6_3 = a_lanes_6[14 : 0];
  assign min_result_6 = (((((_zz_min_result_6_4 == _zz_min_result_6_5) && (_zz_min_result_6_6 != _zz_min_result_6_7)) || ((_zz_min_result_6_8 == _zz_min_result_6_9) && (_zz_min_result_6_10 != _zz_min_result_6_11))) ? 1'b0 : (((_zz_min_result_6_12 && _zz_min_result_6_13) || (_zz_min_result_6_14 && _zz_min_result_6_15)) || ((_zz_min_result_6 && _zz_min_result_6_1) && (_zz_min_result_6_2 < _zz_min_result_6_3)))) ? a_lanes_6 : b_lanes_6);
  assign _zz_max_result_7 = a_lanes_7[15];
  assign _zz_max_result_7_1 = b_lanes_7[15];
  assign _zz_max_result_7_2 = a_lanes_7[14 : 0];
  assign _zz_max_result_7_3 = b_lanes_7[14 : 0];
  assign max_result_7 = (((((_zz_max_result_7_4 == _zz_max_result_7_5) && (_zz_max_result_7_6 != _zz_max_result_7_7)) || ((_zz_max_result_7_8 == _zz_max_result_7_9) && (_zz_max_result_7_10 != _zz_max_result_7_11))) ? 1'b0 : (((_zz_max_result_7_12 && _zz_max_result_7_13) || (_zz_max_result_7_14 && _zz_max_result_7_15)) || ((_zz_max_result_7 && _zz_max_result_7_1) && (_zz_max_result_7_2 < _zz_max_result_7_3)))) ? a_lanes_7 : b_lanes_7);
  assign _zz_min_result_7 = b_lanes_7[15];
  assign _zz_min_result_7_1 = a_lanes_7[15];
  assign _zz_min_result_7_2 = b_lanes_7[14 : 0];
  assign _zz_min_result_7_3 = a_lanes_7[14 : 0];
  assign min_result_7 = (((((_zz_min_result_7_4 == _zz_min_result_7_5) && (_zz_min_result_7_6 != _zz_min_result_7_7)) || ((_zz_min_result_7_8 == _zz_min_result_7_9) && (_zz_min_result_7_10 != _zz_min_result_7_11))) ? 1'b0 : (((_zz_min_result_7_12 && _zz_min_result_7_13) || (_zz_min_result_7_14 && _zz_min_result_7_15)) || ((_zz_min_result_7 && _zz_min_result_7_1) && (_zz_min_result_7_2 < _zz_min_result_7_3)))) ? a_lanes_7 : b_lanes_7);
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

  assign _zz_when_Fp16Ops_l521 = a_fp32_0[31];
  assign _zz_when_Fp16Ops_l521_1 = b_fp32_0[31];
  assign _zz_when_Fp16Ops_l560 = a_fp32_0[30 : 23];
  assign _zz_when_Fp16Ops_l560_1 = b_fp32_0[30 : 23];
  assign when_Fp16Ops_l532 = (a_fp32_0[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534 = (b_fp32_0[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526 = ((a_fp32_0[30 : 23] == 8'hff) && (a_fp32_0[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528 = ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517 = (((a_fp32_0[30 : 23] == 8'hff) && (a_fp32_0[22 : 0] != 23'h0)) || ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517) begin
      _zz_fp32_add_r_0 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520) begin
        if(when_Fp16Ops_l521) begin
          _zz_fp32_add_r_0 = 32'h7fc00000;
        end else begin
          _zz_fp32_add_r_0 = a_fp32_0;
        end
      end else begin
        if(when_Fp16Ops_l526) begin
          _zz_fp32_add_r_0 = a_fp32_0;
        end else begin
          if(when_Fp16Ops_l528) begin
            _zz_fp32_add_r_0 = b_fp32_0;
          end else begin
            if(when_Fp16Ops_l530) begin
              _zz_fp32_add_r_0 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532) begin
                _zz_fp32_add_r_0 = b_fp32_0;
              end else begin
                if(when_Fp16Ops_l534) begin
                  _zz_fp32_add_r_0 = a_fp32_0;
                end else begin
                  if(when_Fp16Ops_l579) begin
                    _zz_fp32_add_r_0 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632) begin
                      _zz_fp32_add_r_0 = {{_zz_when_Fp16Ops_l571_3,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634) begin
                        _zz_fp32_add_r_0 = {_zz_when_Fp16Ops_l571_3,31'h0};
                      end else begin
                        _zz_fp32_add_r_0 = {{_zz_when_Fp16Ops_l571_3,_zz__zz_fp32_add_r_0},_zz_fp32_add_r_0_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l571 = {1'b1,a_fp32_0[22 : 0]};
  assign _zz_when_Fp16Ops_l571_1 = {1'b1,b_fp32_0[22 : 0]};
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
  assign _zz_when_Fp16Ops_l331 = (_zz_when_Fp16Ops_l609_3 ? _zz_when_Fp16Ops_l609_1[15 : 0] : _zz_when_Fp16Ops_l609_2);
  assign _zz_when_Fp16Ops_l331_1 = _zz_when_Fp16Ops_l331[15 : 8];
  assign _zz_when_Fp16Ops_l331_2 = (_zz_when_Fp16Ops_l331_1 == 8'h0);
  assign _zz_when_Fp16Ops_l331_3 = (_zz_when_Fp16Ops_l331_2 ? _zz_when_Fp16Ops_l331[7 : 0] : _zz_when_Fp16Ops_l331_1);
  assign _zz_when_Fp16Ops_l331_4 = _zz_when_Fp16Ops_l331_3[7 : 4];
  assign _zz_when_Fp16Ops_l331_5 = (_zz_when_Fp16Ops_l331_4 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_6 = (_zz_when_Fp16Ops_l331_5 ? _zz_when_Fp16Ops_l331_3[3 : 0] : _zz_when_Fp16Ops_l331_4);
  assign when_Fp16Ops_l331 = _zz_when_Fp16Ops_l331_6[3];
  always @(*) begin
    if(when_Fp16Ops_l331) begin
      _zz_when_Fp16Ops_l609_4 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333) begin
        _zz_when_Fp16Ops_l609_4 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335) begin
          _zz_when_Fp16Ops_l609_4 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337) begin
            _zz_when_Fp16Ops_l609_4 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_4 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333 = _zz_when_Fp16Ops_l331_6[2];
  assign when_Fp16Ops_l335 = _zz_when_Fp16Ops_l331_6[1];
  assign when_Fp16Ops_l337 = _zz_when_Fp16Ops_l331_6[0];
  assign _zz_when_Fp16Ops_l609_5 = (_zz_when_Fp16Ops_l331_5 ? _zz__zz_when_Fp16Ops_l609_5 : _zz__zz_when_Fp16Ops_l609_5_2);
  assign _zz_when_Fp16Ops_l609_6 = (_zz_when_Fp16Ops_l331_2 ? _zz__zz_when_Fp16Ops_l609_6 : _zz__zz_when_Fp16Ops_l609_6_2);
  assign _zz_when_Fp16Ops_l331_7 = _zz_when_Fp16Ops_l609[15 : 0];
  assign _zz_when_Fp16Ops_l331_8 = _zz_when_Fp16Ops_l331_7[15 : 8];
  assign _zz_when_Fp16Ops_l609_7 = (_zz_when_Fp16Ops_l331_8 == 8'h0);
  assign _zz_when_Fp16Ops_l331_9 = (_zz_when_Fp16Ops_l609_7 ? _zz_when_Fp16Ops_l331_7[7 : 0] : _zz_when_Fp16Ops_l331_8);
  assign _zz_when_Fp16Ops_l331_10 = _zz_when_Fp16Ops_l331_9[7 : 4];
  assign _zz_when_Fp16Ops_l331_11 = (_zz_when_Fp16Ops_l331_10 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_12 = (_zz_when_Fp16Ops_l331_11 ? _zz_when_Fp16Ops_l331_9[3 : 0] : _zz_when_Fp16Ops_l331_10);
  assign when_Fp16Ops_l331_1 = _zz_when_Fp16Ops_l331_12[3];
  always @(*) begin
    if(when_Fp16Ops_l331_1) begin
      _zz_when_Fp16Ops_l609_8 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_1) begin
        _zz_when_Fp16Ops_l609_8 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_1) begin
          _zz_when_Fp16Ops_l609_8 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_1) begin
            _zz_when_Fp16Ops_l609_8 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_8 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_1 = _zz_when_Fp16Ops_l331_12[2];
  assign when_Fp16Ops_l335_1 = _zz_when_Fp16Ops_l331_12[1];
  assign when_Fp16Ops_l337_1 = _zz_when_Fp16Ops_l331_12[0];
  assign _zz_when_Fp16Ops_l609_9 = (_zz_when_Fp16Ops_l331_11 ? _zz__zz_when_Fp16Ops_l609_9 : _zz__zz_when_Fp16Ops_l609_9_2);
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
      _zz_fp32_add_r_0_1 = 23'h0;
    end else begin
      _zz_fp32_add_r_0_1 = _zz_when_Fp16Ops_l626_1[22 : 0];
    end
  end

  assign when_Fp16Ops_l632 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632));
  assign when_Fp16Ops_l634 = ($signed(_zz_when_Fp16Ops_l632) <= $signed(10'h0));
  assign when_Fp16Ops_l520 = (when_Fp16Ops_l526 && when_Fp16Ops_l528);
  assign when_Fp16Ops_l530 = (when_Fp16Ops_l532 && when_Fp16Ops_l534);
  assign fp32_add_r_0 = _zz_fp32_add_r_0;
  assign _zz_when_Fp16Ops_l534 = {(! b_fp32_0[31]),b_fp32_0[30 : 0]};
  assign _zz_when_Fp16Ops_l521_2 = a_fp32_0[31];
  assign _zz_when_Fp16Ops_l521_3 = _zz_when_Fp16Ops_l534[31];
  assign _zz_when_Fp16Ops_l560_4 = a_fp32_0[30 : 23];
  assign _zz_when_Fp16Ops_l560_5 = _zz_when_Fp16Ops_l534[30 : 23];
  assign when_Fp16Ops_l532_1 = (a_fp32_0[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_1 = (_zz_when_Fp16Ops_l534[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_1 = ((a_fp32_0[30 : 23] == 8'hff) && (a_fp32_0[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_1 = ((_zz_when_Fp16Ops_l534[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_1 = (((a_fp32_0[30 : 23] == 8'hff) && (a_fp32_0[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l534[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_1) begin
      _zz_fp32_sub_r_0 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_1) begin
        if(when_Fp16Ops_l521_1) begin
          _zz_fp32_sub_r_0 = 32'h7fc00000;
        end else begin
          _zz_fp32_sub_r_0 = a_fp32_0;
        end
      end else begin
        if(when_Fp16Ops_l526_1) begin
          _zz_fp32_sub_r_0 = a_fp32_0;
        end else begin
          if(when_Fp16Ops_l528_1) begin
            _zz_fp32_sub_r_0 = _zz_when_Fp16Ops_l534;
          end else begin
            if(when_Fp16Ops_l530_1) begin
              _zz_fp32_sub_r_0 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_1) begin
                _zz_fp32_sub_r_0 = _zz_when_Fp16Ops_l534;
              end else begin
                if(when_Fp16Ops_l534_1) begin
                  _zz_fp32_sub_r_0 = a_fp32_0;
                end else begin
                  if(when_Fp16Ops_l579_1) begin
                    _zz_fp32_sub_r_0 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_1) begin
                      _zz_fp32_sub_r_0 = {{_zz_when_Fp16Ops_l571_7,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_1) begin
                        _zz_fp32_sub_r_0 = {_zz_when_Fp16Ops_l571_7,31'h0};
                      end else begin
                        _zz_fp32_sub_r_0 = {{_zz_when_Fp16Ops_l571_7,_zz__zz_fp32_sub_r_0},_zz_fp32_sub_r_0_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l571_4 = {1'b1,a_fp32_0[22 : 0]};
  assign _zz_when_Fp16Ops_l571_5 = {1'b1,_zz_when_Fp16Ops_l534[22 : 0]};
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
  assign _zz_when_Fp16Ops_l331_13 = (_zz_when_Fp16Ops_l609_14 ? _zz_when_Fp16Ops_l609_12[15 : 0] : _zz_when_Fp16Ops_l609_13);
  assign _zz_when_Fp16Ops_l331_14 = _zz_when_Fp16Ops_l331_13[15 : 8];
  assign _zz_when_Fp16Ops_l331_15 = (_zz_when_Fp16Ops_l331_14 == 8'h0);
  assign _zz_when_Fp16Ops_l331_16 = (_zz_when_Fp16Ops_l331_15 ? _zz_when_Fp16Ops_l331_13[7 : 0] : _zz_when_Fp16Ops_l331_14);
  assign _zz_when_Fp16Ops_l331_17 = _zz_when_Fp16Ops_l331_16[7 : 4];
  assign _zz_when_Fp16Ops_l331_18 = (_zz_when_Fp16Ops_l331_17 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_19 = (_zz_when_Fp16Ops_l331_18 ? _zz_when_Fp16Ops_l331_16[3 : 0] : _zz_when_Fp16Ops_l331_17);
  assign when_Fp16Ops_l331_2 = _zz_when_Fp16Ops_l331_19[3];
  always @(*) begin
    if(when_Fp16Ops_l331_2) begin
      _zz_when_Fp16Ops_l609_15 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_2) begin
        _zz_when_Fp16Ops_l609_15 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_2) begin
          _zz_when_Fp16Ops_l609_15 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_2) begin
            _zz_when_Fp16Ops_l609_15 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_15 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_2 = _zz_when_Fp16Ops_l331_19[2];
  assign when_Fp16Ops_l335_2 = _zz_when_Fp16Ops_l331_19[1];
  assign when_Fp16Ops_l337_2 = _zz_when_Fp16Ops_l331_19[0];
  assign _zz_when_Fp16Ops_l609_16 = (_zz_when_Fp16Ops_l331_18 ? _zz__zz_when_Fp16Ops_l609_16 : _zz__zz_when_Fp16Ops_l609_16_2);
  assign _zz_when_Fp16Ops_l609_17 = (_zz_when_Fp16Ops_l331_15 ? _zz__zz_when_Fp16Ops_l609_17 : _zz__zz_when_Fp16Ops_l609_17_2);
  assign _zz_when_Fp16Ops_l331_20 = _zz_when_Fp16Ops_l609_11[15 : 0];
  assign _zz_when_Fp16Ops_l331_21 = _zz_when_Fp16Ops_l331_20[15 : 8];
  assign _zz_when_Fp16Ops_l609_18 = (_zz_when_Fp16Ops_l331_21 == 8'h0);
  assign _zz_when_Fp16Ops_l331_22 = (_zz_when_Fp16Ops_l609_18 ? _zz_when_Fp16Ops_l331_20[7 : 0] : _zz_when_Fp16Ops_l331_21);
  assign _zz_when_Fp16Ops_l331_23 = _zz_when_Fp16Ops_l331_22[7 : 4];
  assign _zz_when_Fp16Ops_l331_24 = (_zz_when_Fp16Ops_l331_23 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_25 = (_zz_when_Fp16Ops_l331_24 ? _zz_when_Fp16Ops_l331_22[3 : 0] : _zz_when_Fp16Ops_l331_23);
  assign when_Fp16Ops_l331_3 = _zz_when_Fp16Ops_l331_25[3];
  always @(*) begin
    if(when_Fp16Ops_l331_3) begin
      _zz_when_Fp16Ops_l609_19 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_3) begin
        _zz_when_Fp16Ops_l609_19 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_3) begin
          _zz_when_Fp16Ops_l609_19 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_3) begin
            _zz_when_Fp16Ops_l609_19 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_19 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_3 = _zz_when_Fp16Ops_l331_25[2];
  assign when_Fp16Ops_l335_3 = _zz_when_Fp16Ops_l331_25[1];
  assign when_Fp16Ops_l337_3 = _zz_when_Fp16Ops_l331_25[0];
  assign _zz_when_Fp16Ops_l609_20 = (_zz_when_Fp16Ops_l331_24 ? _zz__zz_when_Fp16Ops_l609_20 : _zz__zz_when_Fp16Ops_l609_20_2);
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
      _zz_fp32_sub_r_0_1 = 23'h0;
    end else begin
      _zz_fp32_sub_r_0_1 = _zz_when_Fp16Ops_l626_3[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_1 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_1));
  assign when_Fp16Ops_l634_1 = ($signed(_zz_when_Fp16Ops_l632_1) <= $signed(10'h0));
  assign when_Fp16Ops_l520_1 = (when_Fp16Ops_l526_1 && when_Fp16Ops_l528_1);
  assign when_Fp16Ops_l530_1 = (when_Fp16Ops_l532_1 && when_Fp16Ops_l534_1);
  assign fp32_sub_r_0 = _zz_fp32_sub_r_0;
  assign _zz_fp32_mul_r_0_1 = (a_fp32_0[31] ^ b_fp32_0[31]);
  assign when_Fp16Ops_l741 = (((a_fp32_0[30 : 23] == 8'hff) && (a_fp32_0[22 : 0] != 23'h0)) || ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l741) begin
      _zz_fp32_mul_r_0 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l743) begin
        _zz_fp32_mul_r_0 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l745) begin
          _zz_fp32_mul_r_0 = {{_zz_fp32_mul_r_0_1,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l747) begin
            _zz_fp32_mul_r_0 = {_zz_fp32_mul_r_0_1,31'h0};
          end else begin
            if(when_Fp16Ops_l779) begin
              _zz_fp32_mul_r_0 = {{_zz_fp32_mul_r_0_1,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l781) begin
                _zz_fp32_mul_r_0 = {_zz_fp32_mul_r_0_1,31'h0};
              end else begin
                _zz_fp32_mul_r_0 = {{_zz_fp32_mul_r_0_1,_zz__zz_fp32_mul_r_0},_zz_fp32_mul_r_0_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l763 = ({1'b1,a_fp32_0[22 : 0]} * {1'b1,b_fp32_0[22 : 0]});
  assign when_Fp16Ops_l763 = _zz_when_Fp16Ops_l763[47];
  always @(*) begin
    if(when_Fp16Ops_l763) begin
      _zz_when_Fp16Ops_l776 = _zz_when_Fp16Ops_l763[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l776 = _zz_when_Fp16Ops_l763[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l763) begin
      _zz_when_Fp16Ops_l776_1 = _zz_when_Fp16Ops_l763[23];
    end else begin
      _zz_when_Fp16Ops_l776_1 = _zz_when_Fp16Ops_l763[22];
    end
  end

  assign _zz_when_Fp16Ops_l776_2 = (_zz__zz_when_Fp16Ops_l776_2 + _zz__zz_when_Fp16Ops_l776_2_1);
  assign when_Fp16Ops_l776 = _zz_when_Fp16Ops_l776_2[23];
  assign _zz_when_Fp16Ops_l779 = ($signed(_zz__zz_when_Fp16Ops_l779) + $signed(_zz__zz_when_Fp16Ops_l779_12));
  always @(*) begin
    if(when_Fp16Ops_l776) begin
      _zz_fp32_mul_r_0_2 = 23'h0;
    end else begin
      _zz_fp32_mul_r_0_2 = _zz_when_Fp16Ops_l776_2[22 : 0];
    end
  end

  assign when_Fp16Ops_l779 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l779));
  assign when_Fp16Ops_l781 = ($signed(_zz_when_Fp16Ops_l779) <= $signed(10'h0));
  assign when_Fp16Ops_l743 = ((((a_fp32_0[30 : 23] == 8'hff) && (a_fp32_0[22 : 0] == 23'h0)) && (b_fp32_0[30 : 0] == 31'h0)) || ((a_fp32_0[30 : 0] == 31'h0) && ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l745 = (((a_fp32_0[30 : 23] == 8'hff) && (a_fp32_0[22 : 0] == 23'h0)) || ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l747 = ((a_fp32_0[30 : 0] == 31'h0) || (b_fp32_0[30 : 0] == 31'h0));
  assign fp32_mul_r_0 = _zz_fp32_mul_r_0;
  assign _zz_when_Fp16Ops_l720 = a_fp32_0[31];
  assign _zz_when_Fp16Ops_l720_1 = b_fp32_0[31];
  assign _zz_fp32_max_r_0 = a_fp32_0[30 : 0];
  assign _zz_fp32_max_r_0_1 = b_fp32_0[30 : 0];
  assign _zz_when_Fp16Ops_l718 = (a_fp32_0[30 : 0] == 31'h0);
  assign _zz_when_Fp16Ops_l718_1 = (b_fp32_0[30 : 0] == 31'h0);
  assign when_Fp16Ops_l716 = (((a_fp32_0[30 : 23] == 8'hff) && (a_fp32_0[22 : 0] != 23'h0)) || ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l716) begin
      _zz_fp32_max_r_0_2 = 1'b0;
    end else begin
      if(when_Fp16Ops_l718) begin
        _zz_fp32_max_r_0_2 = 1'b0;
      end else begin
        if(when_Fp16Ops_l720) begin
          _zz_fp32_max_r_0_2 = (! (_zz_when_Fp16Ops_l718 && _zz_when_Fp16Ops_l718_1));
        end else begin
          if(when_Fp16Ops_l723) begin
            _zz_fp32_max_r_0_2 = 1'b0;
          end else begin
            if(when_Fp16Ops_l725) begin
              _zz_fp32_max_r_0_2 = (_zz_fp32_max_r_0_1 < _zz_fp32_max_r_0);
            end else begin
              _zz_fp32_max_r_0_2 = (_zz_fp32_max_r_0 < _zz_fp32_max_r_0_1);
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l718 = (_zz_when_Fp16Ops_l718 && _zz_when_Fp16Ops_l718_1);
  assign when_Fp16Ops_l720 = ((! _zz_when_Fp16Ops_l720) && _zz_when_Fp16Ops_l720_1);
  assign when_Fp16Ops_l723 = (_zz_when_Fp16Ops_l720 && (! _zz_when_Fp16Ops_l720_1));
  assign when_Fp16Ops_l725 = (! _zz_when_Fp16Ops_l720);
  assign fp32_max_r_0 = (_zz_fp32_max_r_0_2 ? a_fp32_0 : b_fp32_0);
  assign _zz_when_Fp16Ops_l720_2 = b_fp32_0[31];
  assign _zz_when_Fp16Ops_l720_3 = a_fp32_0[31];
  assign _zz_fp32_min_r_0 = b_fp32_0[30 : 0];
  assign _zz_fp32_min_r_0_1 = a_fp32_0[30 : 0];
  assign _zz_when_Fp16Ops_l718_2 = (b_fp32_0[30 : 0] == 31'h0);
  assign _zz_when_Fp16Ops_l718_3 = (a_fp32_0[30 : 0] == 31'h0);
  assign when_Fp16Ops_l716_1 = (((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] != 23'h0)) || ((a_fp32_0[30 : 23] == 8'hff) && (a_fp32_0[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l716_1) begin
      _zz_fp32_min_r_0_2 = 1'b0;
    end else begin
      if(when_Fp16Ops_l718_1) begin
        _zz_fp32_min_r_0_2 = 1'b0;
      end else begin
        if(when_Fp16Ops_l720_1) begin
          _zz_fp32_min_r_0_2 = (! (_zz_when_Fp16Ops_l718_2 && _zz_when_Fp16Ops_l718_3));
        end else begin
          if(when_Fp16Ops_l723_1) begin
            _zz_fp32_min_r_0_2 = 1'b0;
          end else begin
            if(when_Fp16Ops_l725_1) begin
              _zz_fp32_min_r_0_2 = (_zz_fp32_min_r_0_1 < _zz_fp32_min_r_0);
            end else begin
              _zz_fp32_min_r_0_2 = (_zz_fp32_min_r_0 < _zz_fp32_min_r_0_1);
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l718_1 = (_zz_when_Fp16Ops_l718_2 && _zz_when_Fp16Ops_l718_3);
  assign when_Fp16Ops_l720_1 = ((! _zz_when_Fp16Ops_l720_2) && _zz_when_Fp16Ops_l720_3);
  assign when_Fp16Ops_l723_1 = (_zz_when_Fp16Ops_l720_2 && (! _zz_when_Fp16Ops_l720_3));
  assign when_Fp16Ops_l725_1 = (! _zz_when_Fp16Ops_l720_2);
  assign fp32_min_r_0 = (_zz_fp32_min_r_0_2 ? a_fp32_0 : b_fp32_0);
  assign _zz_fp32_scale_r_0_1 = (a_fp32_0[31] ^ b_fp32_0[31]);
  assign when_Fp16Ops_l741_1 = (((a_fp32_0[30 : 23] == 8'hff) && (a_fp32_0[22 : 0] != 23'h0)) || ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l741_1) begin
      _zz_fp32_scale_r_0 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l743_1) begin
        _zz_fp32_scale_r_0 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l745_1) begin
          _zz_fp32_scale_r_0 = {{_zz_fp32_scale_r_0_1,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l747_1) begin
            _zz_fp32_scale_r_0 = {_zz_fp32_scale_r_0_1,31'h0};
          end else begin
            if(when_Fp16Ops_l779_1) begin
              _zz_fp32_scale_r_0 = {{_zz_fp32_scale_r_0_1,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l781_1) begin
                _zz_fp32_scale_r_0 = {_zz_fp32_scale_r_0_1,31'h0};
              end else begin
                _zz_fp32_scale_r_0 = {{_zz_fp32_scale_r_0_1,_zz__zz_fp32_scale_r_0},_zz_fp32_scale_r_0_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l763_1 = ({1'b1,a_fp32_0[22 : 0]} * {1'b1,b_fp32_0[22 : 0]});
  assign when_Fp16Ops_l763_1 = _zz_when_Fp16Ops_l763_1[47];
  always @(*) begin
    if(when_Fp16Ops_l763_1) begin
      _zz_when_Fp16Ops_l776_3 = _zz_when_Fp16Ops_l763_1[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l776_3 = _zz_when_Fp16Ops_l763_1[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l763_1) begin
      _zz_when_Fp16Ops_l776_4 = _zz_when_Fp16Ops_l763_1[23];
    end else begin
      _zz_when_Fp16Ops_l776_4 = _zz_when_Fp16Ops_l763_1[22];
    end
  end

  assign _zz_when_Fp16Ops_l776_5 = (_zz__zz_when_Fp16Ops_l776_5 + _zz__zz_when_Fp16Ops_l776_5_1);
  assign when_Fp16Ops_l776_1 = _zz_when_Fp16Ops_l776_5[23];
  assign _zz_when_Fp16Ops_l779_1 = ($signed(_zz__zz_when_Fp16Ops_l779_1_1) + $signed(_zz__zz_when_Fp16Ops_l779_1_13));
  always @(*) begin
    if(when_Fp16Ops_l776_1) begin
      _zz_fp32_scale_r_0_2 = 23'h0;
    end else begin
      _zz_fp32_scale_r_0_2 = _zz_when_Fp16Ops_l776_5[22 : 0];
    end
  end

  assign when_Fp16Ops_l779_1 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l779_1));
  assign when_Fp16Ops_l781_1 = ($signed(_zz_when_Fp16Ops_l779_1) <= $signed(10'h0));
  assign when_Fp16Ops_l743_1 = ((((a_fp32_0[30 : 23] == 8'hff) && (a_fp32_0[22 : 0] == 23'h0)) && (b_fp32_0[30 : 0] == 31'h0)) || ((a_fp32_0[30 : 0] == 31'h0) && ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l745_1 = (((a_fp32_0[30 : 23] == 8'hff) && (a_fp32_0[22 : 0] == 23'h0)) || ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l747_1 = ((a_fp32_0[30 : 0] == 31'h0) || (b_fp32_0[30 : 0] == 31'h0));
  assign fp32_scale_r_0 = _zz_fp32_scale_r_0;
  assign _zz_when_Fp16Ops_l521_4 = a_fp32_1[31];
  assign _zz_when_Fp16Ops_l521_5 = b_fp32_1[31];
  assign _zz_when_Fp16Ops_l560_8 = a_fp32_1[30 : 23];
  assign _zz_when_Fp16Ops_l560_9 = b_fp32_1[30 : 23];
  assign when_Fp16Ops_l532_2 = (a_fp32_1[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_2 = (b_fp32_1[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_2 = ((a_fp32_1[30 : 23] == 8'hff) && (a_fp32_1[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_2 = ((b_fp32_1[30 : 23] == 8'hff) && (b_fp32_1[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_2 = (((a_fp32_1[30 : 23] == 8'hff) && (a_fp32_1[22 : 0] != 23'h0)) || ((b_fp32_1[30 : 23] == 8'hff) && (b_fp32_1[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_2) begin
      _zz_fp32_add_r_1 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_2) begin
        if(when_Fp16Ops_l521_2) begin
          _zz_fp32_add_r_1 = 32'h7fc00000;
        end else begin
          _zz_fp32_add_r_1 = a_fp32_1;
        end
      end else begin
        if(when_Fp16Ops_l526_2) begin
          _zz_fp32_add_r_1 = a_fp32_1;
        end else begin
          if(when_Fp16Ops_l528_2) begin
            _zz_fp32_add_r_1 = b_fp32_1;
          end else begin
            if(when_Fp16Ops_l530_2) begin
              _zz_fp32_add_r_1 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_2) begin
                _zz_fp32_add_r_1 = b_fp32_1;
              end else begin
                if(when_Fp16Ops_l534_2) begin
                  _zz_fp32_add_r_1 = a_fp32_1;
                end else begin
                  if(when_Fp16Ops_l579_2) begin
                    _zz_fp32_add_r_1 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_2) begin
                      _zz_fp32_add_r_1 = {{_zz_when_Fp16Ops_l571_11,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_2) begin
                        _zz_fp32_add_r_1 = {_zz_when_Fp16Ops_l571_11,31'h0};
                      end else begin
                        _zz_fp32_add_r_1 = {{_zz_when_Fp16Ops_l571_11,_zz__zz_fp32_add_r_1},_zz_fp32_add_r_1_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l571_8 = {1'b1,a_fp32_1[22 : 0]};
  assign _zz_when_Fp16Ops_l571_9 = {1'b1,b_fp32_1[22 : 0]};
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
  assign _zz_when_Fp16Ops_l331_26 = (_zz_when_Fp16Ops_l609_25 ? _zz_when_Fp16Ops_l609_23[15 : 0] : _zz_when_Fp16Ops_l609_24);
  assign _zz_when_Fp16Ops_l331_27 = _zz_when_Fp16Ops_l331_26[15 : 8];
  assign _zz_when_Fp16Ops_l331_28 = (_zz_when_Fp16Ops_l331_27 == 8'h0);
  assign _zz_when_Fp16Ops_l331_29 = (_zz_when_Fp16Ops_l331_28 ? _zz_when_Fp16Ops_l331_26[7 : 0] : _zz_when_Fp16Ops_l331_27);
  assign _zz_when_Fp16Ops_l331_30 = _zz_when_Fp16Ops_l331_29[7 : 4];
  assign _zz_when_Fp16Ops_l331_31 = (_zz_when_Fp16Ops_l331_30 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_32 = (_zz_when_Fp16Ops_l331_31 ? _zz_when_Fp16Ops_l331_29[3 : 0] : _zz_when_Fp16Ops_l331_30);
  assign when_Fp16Ops_l331_4 = _zz_when_Fp16Ops_l331_32[3];
  always @(*) begin
    if(when_Fp16Ops_l331_4) begin
      _zz_when_Fp16Ops_l609_26 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_4) begin
        _zz_when_Fp16Ops_l609_26 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_4) begin
          _zz_when_Fp16Ops_l609_26 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_4) begin
            _zz_when_Fp16Ops_l609_26 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_26 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_4 = _zz_when_Fp16Ops_l331_32[2];
  assign when_Fp16Ops_l335_4 = _zz_when_Fp16Ops_l331_32[1];
  assign when_Fp16Ops_l337_4 = _zz_when_Fp16Ops_l331_32[0];
  assign _zz_when_Fp16Ops_l609_27 = (_zz_when_Fp16Ops_l331_31 ? _zz__zz_when_Fp16Ops_l609_27 : _zz__zz_when_Fp16Ops_l609_27_2);
  assign _zz_when_Fp16Ops_l609_28 = (_zz_when_Fp16Ops_l331_28 ? _zz__zz_when_Fp16Ops_l609_28 : _zz__zz_when_Fp16Ops_l609_28_2);
  assign _zz_when_Fp16Ops_l331_33 = _zz_when_Fp16Ops_l609_22[15 : 0];
  assign _zz_when_Fp16Ops_l331_34 = _zz_when_Fp16Ops_l331_33[15 : 8];
  assign _zz_when_Fp16Ops_l609_29 = (_zz_when_Fp16Ops_l331_34 == 8'h0);
  assign _zz_when_Fp16Ops_l331_35 = (_zz_when_Fp16Ops_l609_29 ? _zz_when_Fp16Ops_l331_33[7 : 0] : _zz_when_Fp16Ops_l331_34);
  assign _zz_when_Fp16Ops_l331_36 = _zz_when_Fp16Ops_l331_35[7 : 4];
  assign _zz_when_Fp16Ops_l331_37 = (_zz_when_Fp16Ops_l331_36 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_38 = (_zz_when_Fp16Ops_l331_37 ? _zz_when_Fp16Ops_l331_35[3 : 0] : _zz_when_Fp16Ops_l331_36);
  assign when_Fp16Ops_l331_5 = _zz_when_Fp16Ops_l331_38[3];
  always @(*) begin
    if(when_Fp16Ops_l331_5) begin
      _zz_when_Fp16Ops_l609_30 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_5) begin
        _zz_when_Fp16Ops_l609_30 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_5) begin
          _zz_when_Fp16Ops_l609_30 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_5) begin
            _zz_when_Fp16Ops_l609_30 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_30 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_5 = _zz_when_Fp16Ops_l331_38[2];
  assign when_Fp16Ops_l335_5 = _zz_when_Fp16Ops_l331_38[1];
  assign when_Fp16Ops_l337_5 = _zz_when_Fp16Ops_l331_38[0];
  assign _zz_when_Fp16Ops_l609_31 = (_zz_when_Fp16Ops_l331_37 ? _zz__zz_when_Fp16Ops_l609_31 : _zz__zz_when_Fp16Ops_l609_31_2);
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
      _zz_fp32_add_r_1_1 = 23'h0;
    end else begin
      _zz_fp32_add_r_1_1 = _zz_when_Fp16Ops_l626_5[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_2 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_2));
  assign when_Fp16Ops_l634_2 = ($signed(_zz_when_Fp16Ops_l632_2) <= $signed(10'h0));
  assign when_Fp16Ops_l520_2 = (when_Fp16Ops_l526_2 && when_Fp16Ops_l528_2);
  assign when_Fp16Ops_l530_2 = (when_Fp16Ops_l532_2 && when_Fp16Ops_l534_2);
  assign fp32_add_r_1 = _zz_fp32_add_r_1;
  assign _zz_when_Fp16Ops_l534_1 = {(! b_fp32_1[31]),b_fp32_1[30 : 0]};
  assign _zz_when_Fp16Ops_l521_6 = a_fp32_1[31];
  assign _zz_when_Fp16Ops_l521_7 = _zz_when_Fp16Ops_l534_1[31];
  assign _zz_when_Fp16Ops_l560_12 = a_fp32_1[30 : 23];
  assign _zz_when_Fp16Ops_l560_13 = _zz_when_Fp16Ops_l534_1[30 : 23];
  assign when_Fp16Ops_l532_3 = (a_fp32_1[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_3 = (_zz_when_Fp16Ops_l534_1[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_3 = ((a_fp32_1[30 : 23] == 8'hff) && (a_fp32_1[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_3 = ((_zz_when_Fp16Ops_l534_1[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_1[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_3 = (((a_fp32_1[30 : 23] == 8'hff) && (a_fp32_1[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l534_1[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_1[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_3) begin
      _zz_fp32_sub_r_1 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_3) begin
        if(when_Fp16Ops_l521_3) begin
          _zz_fp32_sub_r_1 = 32'h7fc00000;
        end else begin
          _zz_fp32_sub_r_1 = a_fp32_1;
        end
      end else begin
        if(when_Fp16Ops_l526_3) begin
          _zz_fp32_sub_r_1 = a_fp32_1;
        end else begin
          if(when_Fp16Ops_l528_3) begin
            _zz_fp32_sub_r_1 = _zz_when_Fp16Ops_l534_1;
          end else begin
            if(when_Fp16Ops_l530_3) begin
              _zz_fp32_sub_r_1 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_3) begin
                _zz_fp32_sub_r_1 = _zz_when_Fp16Ops_l534_1;
              end else begin
                if(when_Fp16Ops_l534_3) begin
                  _zz_fp32_sub_r_1 = a_fp32_1;
                end else begin
                  if(when_Fp16Ops_l579_3) begin
                    _zz_fp32_sub_r_1 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_3) begin
                      _zz_fp32_sub_r_1 = {{_zz_when_Fp16Ops_l571_15,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_3) begin
                        _zz_fp32_sub_r_1 = {_zz_when_Fp16Ops_l571_15,31'h0};
                      end else begin
                        _zz_fp32_sub_r_1 = {{_zz_when_Fp16Ops_l571_15,_zz__zz_fp32_sub_r_1},_zz_fp32_sub_r_1_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l571_12 = {1'b1,a_fp32_1[22 : 0]};
  assign _zz_when_Fp16Ops_l571_13 = {1'b1,_zz_when_Fp16Ops_l534_1[22 : 0]};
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
  assign _zz_when_Fp16Ops_l331_39 = (_zz_when_Fp16Ops_l609_36 ? _zz_when_Fp16Ops_l609_34[15 : 0] : _zz_when_Fp16Ops_l609_35);
  assign _zz_when_Fp16Ops_l331_40 = _zz_when_Fp16Ops_l331_39[15 : 8];
  assign _zz_when_Fp16Ops_l331_41 = (_zz_when_Fp16Ops_l331_40 == 8'h0);
  assign _zz_when_Fp16Ops_l331_42 = (_zz_when_Fp16Ops_l331_41 ? _zz_when_Fp16Ops_l331_39[7 : 0] : _zz_when_Fp16Ops_l331_40);
  assign _zz_when_Fp16Ops_l331_43 = _zz_when_Fp16Ops_l331_42[7 : 4];
  assign _zz_when_Fp16Ops_l331_44 = (_zz_when_Fp16Ops_l331_43 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_45 = (_zz_when_Fp16Ops_l331_44 ? _zz_when_Fp16Ops_l331_42[3 : 0] : _zz_when_Fp16Ops_l331_43);
  assign when_Fp16Ops_l331_6 = _zz_when_Fp16Ops_l331_45[3];
  always @(*) begin
    if(when_Fp16Ops_l331_6) begin
      _zz_when_Fp16Ops_l609_37 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_6) begin
        _zz_when_Fp16Ops_l609_37 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_6) begin
          _zz_when_Fp16Ops_l609_37 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_6) begin
            _zz_when_Fp16Ops_l609_37 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_37 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_6 = _zz_when_Fp16Ops_l331_45[2];
  assign when_Fp16Ops_l335_6 = _zz_when_Fp16Ops_l331_45[1];
  assign when_Fp16Ops_l337_6 = _zz_when_Fp16Ops_l331_45[0];
  assign _zz_when_Fp16Ops_l609_38 = (_zz_when_Fp16Ops_l331_44 ? _zz__zz_when_Fp16Ops_l609_38 : _zz__zz_when_Fp16Ops_l609_38_2);
  assign _zz_when_Fp16Ops_l609_39 = (_zz_when_Fp16Ops_l331_41 ? _zz__zz_when_Fp16Ops_l609_39 : _zz__zz_when_Fp16Ops_l609_39_2);
  assign _zz_when_Fp16Ops_l331_46 = _zz_when_Fp16Ops_l609_33[15 : 0];
  assign _zz_when_Fp16Ops_l331_47 = _zz_when_Fp16Ops_l331_46[15 : 8];
  assign _zz_when_Fp16Ops_l609_40 = (_zz_when_Fp16Ops_l331_47 == 8'h0);
  assign _zz_when_Fp16Ops_l331_48 = (_zz_when_Fp16Ops_l609_40 ? _zz_when_Fp16Ops_l331_46[7 : 0] : _zz_when_Fp16Ops_l331_47);
  assign _zz_when_Fp16Ops_l331_49 = _zz_when_Fp16Ops_l331_48[7 : 4];
  assign _zz_when_Fp16Ops_l331_50 = (_zz_when_Fp16Ops_l331_49 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_51 = (_zz_when_Fp16Ops_l331_50 ? _zz_when_Fp16Ops_l331_48[3 : 0] : _zz_when_Fp16Ops_l331_49);
  assign when_Fp16Ops_l331_7 = _zz_when_Fp16Ops_l331_51[3];
  always @(*) begin
    if(when_Fp16Ops_l331_7) begin
      _zz_when_Fp16Ops_l609_41 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_7) begin
        _zz_when_Fp16Ops_l609_41 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_7) begin
          _zz_when_Fp16Ops_l609_41 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_7) begin
            _zz_when_Fp16Ops_l609_41 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_41 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_7 = _zz_when_Fp16Ops_l331_51[2];
  assign when_Fp16Ops_l335_7 = _zz_when_Fp16Ops_l331_51[1];
  assign when_Fp16Ops_l337_7 = _zz_when_Fp16Ops_l331_51[0];
  assign _zz_when_Fp16Ops_l609_42 = (_zz_when_Fp16Ops_l331_50 ? _zz__zz_when_Fp16Ops_l609_42 : _zz__zz_when_Fp16Ops_l609_42_2);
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
      _zz_fp32_sub_r_1_1 = 23'h0;
    end else begin
      _zz_fp32_sub_r_1_1 = _zz_when_Fp16Ops_l626_7[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_3 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_3));
  assign when_Fp16Ops_l634_3 = ($signed(_zz_when_Fp16Ops_l632_3) <= $signed(10'h0));
  assign when_Fp16Ops_l520_3 = (when_Fp16Ops_l526_3 && when_Fp16Ops_l528_3);
  assign when_Fp16Ops_l530_3 = (when_Fp16Ops_l532_3 && when_Fp16Ops_l534_3);
  assign fp32_sub_r_1 = _zz_fp32_sub_r_1;
  assign _zz_fp32_mul_r_1_1 = (a_fp32_1[31] ^ b_fp32_1[31]);
  assign when_Fp16Ops_l741_2 = (((a_fp32_1[30 : 23] == 8'hff) && (a_fp32_1[22 : 0] != 23'h0)) || ((b_fp32_1[30 : 23] == 8'hff) && (b_fp32_1[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l741_2) begin
      _zz_fp32_mul_r_1 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l743_2) begin
        _zz_fp32_mul_r_1 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l745_2) begin
          _zz_fp32_mul_r_1 = {{_zz_fp32_mul_r_1_1,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l747_2) begin
            _zz_fp32_mul_r_1 = {_zz_fp32_mul_r_1_1,31'h0};
          end else begin
            if(when_Fp16Ops_l779_2) begin
              _zz_fp32_mul_r_1 = {{_zz_fp32_mul_r_1_1,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l781_2) begin
                _zz_fp32_mul_r_1 = {_zz_fp32_mul_r_1_1,31'h0};
              end else begin
                _zz_fp32_mul_r_1 = {{_zz_fp32_mul_r_1_1,_zz__zz_fp32_mul_r_1},_zz_fp32_mul_r_1_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l763_2 = ({1'b1,a_fp32_1[22 : 0]} * {1'b1,b_fp32_1[22 : 0]});
  assign when_Fp16Ops_l763_2 = _zz_when_Fp16Ops_l763_2[47];
  always @(*) begin
    if(when_Fp16Ops_l763_2) begin
      _zz_when_Fp16Ops_l776_6 = _zz_when_Fp16Ops_l763_2[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l776_6 = _zz_when_Fp16Ops_l763_2[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l763_2) begin
      _zz_when_Fp16Ops_l776_7 = _zz_when_Fp16Ops_l763_2[23];
    end else begin
      _zz_when_Fp16Ops_l776_7 = _zz_when_Fp16Ops_l763_2[22];
    end
  end

  assign _zz_when_Fp16Ops_l776_8 = (_zz__zz_when_Fp16Ops_l776_8 + _zz__zz_when_Fp16Ops_l776_8_1);
  assign when_Fp16Ops_l776_2 = _zz_when_Fp16Ops_l776_8[23];
  assign _zz_when_Fp16Ops_l779_2 = ($signed(_zz__zz_when_Fp16Ops_l779_2_1) + $signed(_zz__zz_when_Fp16Ops_l779_2_13));
  always @(*) begin
    if(when_Fp16Ops_l776_2) begin
      _zz_fp32_mul_r_1_2 = 23'h0;
    end else begin
      _zz_fp32_mul_r_1_2 = _zz_when_Fp16Ops_l776_8[22 : 0];
    end
  end

  assign when_Fp16Ops_l779_2 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l779_2));
  assign when_Fp16Ops_l781_2 = ($signed(_zz_when_Fp16Ops_l779_2) <= $signed(10'h0));
  assign when_Fp16Ops_l743_2 = ((((a_fp32_1[30 : 23] == 8'hff) && (a_fp32_1[22 : 0] == 23'h0)) && (b_fp32_1[30 : 0] == 31'h0)) || ((a_fp32_1[30 : 0] == 31'h0) && ((b_fp32_1[30 : 23] == 8'hff) && (b_fp32_1[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l745_2 = (((a_fp32_1[30 : 23] == 8'hff) && (a_fp32_1[22 : 0] == 23'h0)) || ((b_fp32_1[30 : 23] == 8'hff) && (b_fp32_1[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l747_2 = ((a_fp32_1[30 : 0] == 31'h0) || (b_fp32_1[30 : 0] == 31'h0));
  assign fp32_mul_r_1 = _zz_fp32_mul_r_1;
  assign _zz_when_Fp16Ops_l720_4 = a_fp32_1[31];
  assign _zz_when_Fp16Ops_l720_5 = b_fp32_1[31];
  assign _zz_fp32_max_r_1 = a_fp32_1[30 : 0];
  assign _zz_fp32_max_r_1_1 = b_fp32_1[30 : 0];
  assign _zz_when_Fp16Ops_l718_4 = (a_fp32_1[30 : 0] == 31'h0);
  assign _zz_when_Fp16Ops_l718_5 = (b_fp32_1[30 : 0] == 31'h0);
  assign when_Fp16Ops_l716_2 = (((a_fp32_1[30 : 23] == 8'hff) && (a_fp32_1[22 : 0] != 23'h0)) || ((b_fp32_1[30 : 23] == 8'hff) && (b_fp32_1[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l716_2) begin
      _zz_fp32_max_r_1_2 = 1'b0;
    end else begin
      if(when_Fp16Ops_l718_2) begin
        _zz_fp32_max_r_1_2 = 1'b0;
      end else begin
        if(when_Fp16Ops_l720_2) begin
          _zz_fp32_max_r_1_2 = (! (_zz_when_Fp16Ops_l718_4 && _zz_when_Fp16Ops_l718_5));
        end else begin
          if(when_Fp16Ops_l723_2) begin
            _zz_fp32_max_r_1_2 = 1'b0;
          end else begin
            if(when_Fp16Ops_l725_2) begin
              _zz_fp32_max_r_1_2 = (_zz_fp32_max_r_1_1 < _zz_fp32_max_r_1);
            end else begin
              _zz_fp32_max_r_1_2 = (_zz_fp32_max_r_1 < _zz_fp32_max_r_1_1);
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l718_2 = (_zz_when_Fp16Ops_l718_4 && _zz_when_Fp16Ops_l718_5);
  assign when_Fp16Ops_l720_2 = ((! _zz_when_Fp16Ops_l720_4) && _zz_when_Fp16Ops_l720_5);
  assign when_Fp16Ops_l723_2 = (_zz_when_Fp16Ops_l720_4 && (! _zz_when_Fp16Ops_l720_5));
  assign when_Fp16Ops_l725_2 = (! _zz_when_Fp16Ops_l720_4);
  assign fp32_max_r_1 = (_zz_fp32_max_r_1_2 ? a_fp32_1 : b_fp32_1);
  assign _zz_when_Fp16Ops_l720_6 = b_fp32_1[31];
  assign _zz_when_Fp16Ops_l720_7 = a_fp32_1[31];
  assign _zz_fp32_min_r_1 = b_fp32_1[30 : 0];
  assign _zz_fp32_min_r_1_1 = a_fp32_1[30 : 0];
  assign _zz_when_Fp16Ops_l718_6 = (b_fp32_1[30 : 0] == 31'h0);
  assign _zz_when_Fp16Ops_l718_7 = (a_fp32_1[30 : 0] == 31'h0);
  assign when_Fp16Ops_l716_3 = (((b_fp32_1[30 : 23] == 8'hff) && (b_fp32_1[22 : 0] != 23'h0)) || ((a_fp32_1[30 : 23] == 8'hff) && (a_fp32_1[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l716_3) begin
      _zz_fp32_min_r_1_2 = 1'b0;
    end else begin
      if(when_Fp16Ops_l718_3) begin
        _zz_fp32_min_r_1_2 = 1'b0;
      end else begin
        if(when_Fp16Ops_l720_3) begin
          _zz_fp32_min_r_1_2 = (! (_zz_when_Fp16Ops_l718_6 && _zz_when_Fp16Ops_l718_7));
        end else begin
          if(when_Fp16Ops_l723_3) begin
            _zz_fp32_min_r_1_2 = 1'b0;
          end else begin
            if(when_Fp16Ops_l725_3) begin
              _zz_fp32_min_r_1_2 = (_zz_fp32_min_r_1_1 < _zz_fp32_min_r_1);
            end else begin
              _zz_fp32_min_r_1_2 = (_zz_fp32_min_r_1 < _zz_fp32_min_r_1_1);
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l718_3 = (_zz_when_Fp16Ops_l718_6 && _zz_when_Fp16Ops_l718_7);
  assign when_Fp16Ops_l720_3 = ((! _zz_when_Fp16Ops_l720_6) && _zz_when_Fp16Ops_l720_7);
  assign when_Fp16Ops_l723_3 = (_zz_when_Fp16Ops_l720_6 && (! _zz_when_Fp16Ops_l720_7));
  assign when_Fp16Ops_l725_3 = (! _zz_when_Fp16Ops_l720_6);
  assign fp32_min_r_1 = (_zz_fp32_min_r_1_2 ? a_fp32_1 : b_fp32_1);
  assign _zz_fp32_scale_r_1_1 = (a_fp32_1[31] ^ b_fp32_0[31]);
  assign when_Fp16Ops_l741_3 = (((a_fp32_1[30 : 23] == 8'hff) && (a_fp32_1[22 : 0] != 23'h0)) || ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l741_3) begin
      _zz_fp32_scale_r_1 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l743_3) begin
        _zz_fp32_scale_r_1 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l745_3) begin
          _zz_fp32_scale_r_1 = {{_zz_fp32_scale_r_1_1,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l747_3) begin
            _zz_fp32_scale_r_1 = {_zz_fp32_scale_r_1_1,31'h0};
          end else begin
            if(when_Fp16Ops_l779_3) begin
              _zz_fp32_scale_r_1 = {{_zz_fp32_scale_r_1_1,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l781_3) begin
                _zz_fp32_scale_r_1 = {_zz_fp32_scale_r_1_1,31'h0};
              end else begin
                _zz_fp32_scale_r_1 = {{_zz_fp32_scale_r_1_1,_zz__zz_fp32_scale_r_1},_zz_fp32_scale_r_1_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l763_3 = ({1'b1,a_fp32_1[22 : 0]} * {1'b1,b_fp32_0[22 : 0]});
  assign when_Fp16Ops_l763_3 = _zz_when_Fp16Ops_l763_3[47];
  always @(*) begin
    if(when_Fp16Ops_l763_3) begin
      _zz_when_Fp16Ops_l776_9 = _zz_when_Fp16Ops_l763_3[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l776_9 = _zz_when_Fp16Ops_l763_3[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l763_3) begin
      _zz_when_Fp16Ops_l776_10 = _zz_when_Fp16Ops_l763_3[23];
    end else begin
      _zz_when_Fp16Ops_l776_10 = _zz_when_Fp16Ops_l763_3[22];
    end
  end

  assign _zz_when_Fp16Ops_l776_11 = (_zz__zz_when_Fp16Ops_l776_11 + _zz__zz_when_Fp16Ops_l776_11_1);
  assign when_Fp16Ops_l776_3 = _zz_when_Fp16Ops_l776_11[23];
  assign _zz_when_Fp16Ops_l779_3 = ($signed(_zz__zz_when_Fp16Ops_l779_3_1) + $signed(_zz__zz_when_Fp16Ops_l779_3_13));
  always @(*) begin
    if(when_Fp16Ops_l776_3) begin
      _zz_fp32_scale_r_1_2 = 23'h0;
    end else begin
      _zz_fp32_scale_r_1_2 = _zz_when_Fp16Ops_l776_11[22 : 0];
    end
  end

  assign when_Fp16Ops_l779_3 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l779_3));
  assign when_Fp16Ops_l781_3 = ($signed(_zz_when_Fp16Ops_l779_3) <= $signed(10'h0));
  assign when_Fp16Ops_l743_3 = ((((a_fp32_1[30 : 23] == 8'hff) && (a_fp32_1[22 : 0] == 23'h0)) && (b_fp32_0[30 : 0] == 31'h0)) || ((a_fp32_1[30 : 0] == 31'h0) && ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l745_3 = (((a_fp32_1[30 : 23] == 8'hff) && (a_fp32_1[22 : 0] == 23'h0)) || ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l747_3 = ((a_fp32_1[30 : 0] == 31'h0) || (b_fp32_0[30 : 0] == 31'h0));
  assign fp32_scale_r_1 = _zz_fp32_scale_r_1;
  assign _zz_when_Fp16Ops_l521_8 = a_fp32_2[31];
  assign _zz_when_Fp16Ops_l521_9 = b_fp32_2[31];
  assign _zz_when_Fp16Ops_l560_16 = a_fp32_2[30 : 23];
  assign _zz_when_Fp16Ops_l560_17 = b_fp32_2[30 : 23];
  assign when_Fp16Ops_l532_4 = (a_fp32_2[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_4 = (b_fp32_2[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_4 = ((a_fp32_2[30 : 23] == 8'hff) && (a_fp32_2[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_4 = ((b_fp32_2[30 : 23] == 8'hff) && (b_fp32_2[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_4 = (((a_fp32_2[30 : 23] == 8'hff) && (a_fp32_2[22 : 0] != 23'h0)) || ((b_fp32_2[30 : 23] == 8'hff) && (b_fp32_2[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_4) begin
      _zz_fp32_add_r_2 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_4) begin
        if(when_Fp16Ops_l521_4) begin
          _zz_fp32_add_r_2 = 32'h7fc00000;
        end else begin
          _zz_fp32_add_r_2 = a_fp32_2;
        end
      end else begin
        if(when_Fp16Ops_l526_4) begin
          _zz_fp32_add_r_2 = a_fp32_2;
        end else begin
          if(when_Fp16Ops_l528_4) begin
            _zz_fp32_add_r_2 = b_fp32_2;
          end else begin
            if(when_Fp16Ops_l530_4) begin
              _zz_fp32_add_r_2 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_4) begin
                _zz_fp32_add_r_2 = b_fp32_2;
              end else begin
                if(when_Fp16Ops_l534_4) begin
                  _zz_fp32_add_r_2 = a_fp32_2;
                end else begin
                  if(when_Fp16Ops_l579_4) begin
                    _zz_fp32_add_r_2 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_4) begin
                      _zz_fp32_add_r_2 = {{_zz_when_Fp16Ops_l571_19,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_4) begin
                        _zz_fp32_add_r_2 = {_zz_when_Fp16Ops_l571_19,31'h0};
                      end else begin
                        _zz_fp32_add_r_2 = {{_zz_when_Fp16Ops_l571_19,_zz__zz_fp32_add_r_2},_zz_fp32_add_r_2_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l571_16 = {1'b1,a_fp32_2[22 : 0]};
  assign _zz_when_Fp16Ops_l571_17 = {1'b1,b_fp32_2[22 : 0]};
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
  assign _zz_when_Fp16Ops_l331_52 = (_zz_when_Fp16Ops_l609_47 ? _zz_when_Fp16Ops_l609_45[15 : 0] : _zz_when_Fp16Ops_l609_46);
  assign _zz_when_Fp16Ops_l331_53 = _zz_when_Fp16Ops_l331_52[15 : 8];
  assign _zz_when_Fp16Ops_l331_54 = (_zz_when_Fp16Ops_l331_53 == 8'h0);
  assign _zz_when_Fp16Ops_l331_55 = (_zz_when_Fp16Ops_l331_54 ? _zz_when_Fp16Ops_l331_52[7 : 0] : _zz_when_Fp16Ops_l331_53);
  assign _zz_when_Fp16Ops_l331_56 = _zz_when_Fp16Ops_l331_55[7 : 4];
  assign _zz_when_Fp16Ops_l331_57 = (_zz_when_Fp16Ops_l331_56 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_58 = (_zz_when_Fp16Ops_l331_57 ? _zz_when_Fp16Ops_l331_55[3 : 0] : _zz_when_Fp16Ops_l331_56);
  assign when_Fp16Ops_l331_8 = _zz_when_Fp16Ops_l331_58[3];
  always @(*) begin
    if(when_Fp16Ops_l331_8) begin
      _zz_when_Fp16Ops_l609_48 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_8) begin
        _zz_when_Fp16Ops_l609_48 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_8) begin
          _zz_when_Fp16Ops_l609_48 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_8) begin
            _zz_when_Fp16Ops_l609_48 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_48 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_8 = _zz_when_Fp16Ops_l331_58[2];
  assign when_Fp16Ops_l335_8 = _zz_when_Fp16Ops_l331_58[1];
  assign when_Fp16Ops_l337_8 = _zz_when_Fp16Ops_l331_58[0];
  assign _zz_when_Fp16Ops_l609_49 = (_zz_when_Fp16Ops_l331_57 ? _zz__zz_when_Fp16Ops_l609_49 : _zz__zz_when_Fp16Ops_l609_49_2);
  assign _zz_when_Fp16Ops_l609_50 = (_zz_when_Fp16Ops_l331_54 ? _zz__zz_when_Fp16Ops_l609_50 : _zz__zz_when_Fp16Ops_l609_50_2);
  assign _zz_when_Fp16Ops_l331_59 = _zz_when_Fp16Ops_l609_44[15 : 0];
  assign _zz_when_Fp16Ops_l331_60 = _zz_when_Fp16Ops_l331_59[15 : 8];
  assign _zz_when_Fp16Ops_l609_51 = (_zz_when_Fp16Ops_l331_60 == 8'h0);
  assign _zz_when_Fp16Ops_l331_61 = (_zz_when_Fp16Ops_l609_51 ? _zz_when_Fp16Ops_l331_59[7 : 0] : _zz_when_Fp16Ops_l331_60);
  assign _zz_when_Fp16Ops_l331_62 = _zz_when_Fp16Ops_l331_61[7 : 4];
  assign _zz_when_Fp16Ops_l331_63 = (_zz_when_Fp16Ops_l331_62 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_64 = (_zz_when_Fp16Ops_l331_63 ? _zz_when_Fp16Ops_l331_61[3 : 0] : _zz_when_Fp16Ops_l331_62);
  assign when_Fp16Ops_l331_9 = _zz_when_Fp16Ops_l331_64[3];
  always @(*) begin
    if(when_Fp16Ops_l331_9) begin
      _zz_when_Fp16Ops_l609_52 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_9) begin
        _zz_when_Fp16Ops_l609_52 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_9) begin
          _zz_when_Fp16Ops_l609_52 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_9) begin
            _zz_when_Fp16Ops_l609_52 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_52 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_9 = _zz_when_Fp16Ops_l331_64[2];
  assign when_Fp16Ops_l335_9 = _zz_when_Fp16Ops_l331_64[1];
  assign when_Fp16Ops_l337_9 = _zz_when_Fp16Ops_l331_64[0];
  assign _zz_when_Fp16Ops_l609_53 = (_zz_when_Fp16Ops_l331_63 ? _zz__zz_when_Fp16Ops_l609_53 : _zz__zz_when_Fp16Ops_l609_53_2);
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
      _zz_fp32_add_r_2_1 = 23'h0;
    end else begin
      _zz_fp32_add_r_2_1 = _zz_when_Fp16Ops_l626_9[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_4 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_4));
  assign when_Fp16Ops_l634_4 = ($signed(_zz_when_Fp16Ops_l632_4) <= $signed(10'h0));
  assign when_Fp16Ops_l520_4 = (when_Fp16Ops_l526_4 && when_Fp16Ops_l528_4);
  assign when_Fp16Ops_l530_4 = (when_Fp16Ops_l532_4 && when_Fp16Ops_l534_4);
  assign fp32_add_r_2 = _zz_fp32_add_r_2;
  assign _zz_when_Fp16Ops_l534_2 = {(! b_fp32_2[31]),b_fp32_2[30 : 0]};
  assign _zz_when_Fp16Ops_l521_10 = a_fp32_2[31];
  assign _zz_when_Fp16Ops_l521_11 = _zz_when_Fp16Ops_l534_2[31];
  assign _zz_when_Fp16Ops_l560_20 = a_fp32_2[30 : 23];
  assign _zz_when_Fp16Ops_l560_21 = _zz_when_Fp16Ops_l534_2[30 : 23];
  assign when_Fp16Ops_l532_5 = (a_fp32_2[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_5 = (_zz_when_Fp16Ops_l534_2[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_5 = ((a_fp32_2[30 : 23] == 8'hff) && (a_fp32_2[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_5 = ((_zz_when_Fp16Ops_l534_2[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_2[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_5 = (((a_fp32_2[30 : 23] == 8'hff) && (a_fp32_2[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l534_2[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_2[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_5) begin
      _zz_fp32_sub_r_2 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_5) begin
        if(when_Fp16Ops_l521_5) begin
          _zz_fp32_sub_r_2 = 32'h7fc00000;
        end else begin
          _zz_fp32_sub_r_2 = a_fp32_2;
        end
      end else begin
        if(when_Fp16Ops_l526_5) begin
          _zz_fp32_sub_r_2 = a_fp32_2;
        end else begin
          if(when_Fp16Ops_l528_5) begin
            _zz_fp32_sub_r_2 = _zz_when_Fp16Ops_l534_2;
          end else begin
            if(when_Fp16Ops_l530_5) begin
              _zz_fp32_sub_r_2 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_5) begin
                _zz_fp32_sub_r_2 = _zz_when_Fp16Ops_l534_2;
              end else begin
                if(when_Fp16Ops_l534_5) begin
                  _zz_fp32_sub_r_2 = a_fp32_2;
                end else begin
                  if(when_Fp16Ops_l579_5) begin
                    _zz_fp32_sub_r_2 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_5) begin
                      _zz_fp32_sub_r_2 = {{_zz_when_Fp16Ops_l571_23,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_5) begin
                        _zz_fp32_sub_r_2 = {_zz_when_Fp16Ops_l571_23,31'h0};
                      end else begin
                        _zz_fp32_sub_r_2 = {{_zz_when_Fp16Ops_l571_23,_zz__zz_fp32_sub_r_2},_zz_fp32_sub_r_2_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l571_20 = {1'b1,a_fp32_2[22 : 0]};
  assign _zz_when_Fp16Ops_l571_21 = {1'b1,_zz_when_Fp16Ops_l534_2[22 : 0]};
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
  assign _zz_when_Fp16Ops_l331_65 = (_zz_when_Fp16Ops_l609_58 ? _zz_when_Fp16Ops_l609_56[15 : 0] : _zz_when_Fp16Ops_l609_57);
  assign _zz_when_Fp16Ops_l331_66 = _zz_when_Fp16Ops_l331_65[15 : 8];
  assign _zz_when_Fp16Ops_l331_67 = (_zz_when_Fp16Ops_l331_66 == 8'h0);
  assign _zz_when_Fp16Ops_l331_68 = (_zz_when_Fp16Ops_l331_67 ? _zz_when_Fp16Ops_l331_65[7 : 0] : _zz_when_Fp16Ops_l331_66);
  assign _zz_when_Fp16Ops_l331_69 = _zz_when_Fp16Ops_l331_68[7 : 4];
  assign _zz_when_Fp16Ops_l331_70 = (_zz_when_Fp16Ops_l331_69 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_71 = (_zz_when_Fp16Ops_l331_70 ? _zz_when_Fp16Ops_l331_68[3 : 0] : _zz_when_Fp16Ops_l331_69);
  assign when_Fp16Ops_l331_10 = _zz_when_Fp16Ops_l331_71[3];
  always @(*) begin
    if(when_Fp16Ops_l331_10) begin
      _zz_when_Fp16Ops_l609_59 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_10) begin
        _zz_when_Fp16Ops_l609_59 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_10) begin
          _zz_when_Fp16Ops_l609_59 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_10) begin
            _zz_when_Fp16Ops_l609_59 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_59 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_10 = _zz_when_Fp16Ops_l331_71[2];
  assign when_Fp16Ops_l335_10 = _zz_when_Fp16Ops_l331_71[1];
  assign when_Fp16Ops_l337_10 = _zz_when_Fp16Ops_l331_71[0];
  assign _zz_when_Fp16Ops_l609_60 = (_zz_when_Fp16Ops_l331_70 ? _zz__zz_when_Fp16Ops_l609_60 : _zz__zz_when_Fp16Ops_l609_60_2);
  assign _zz_when_Fp16Ops_l609_61 = (_zz_when_Fp16Ops_l331_67 ? _zz__zz_when_Fp16Ops_l609_61 : _zz__zz_when_Fp16Ops_l609_61_2);
  assign _zz_when_Fp16Ops_l331_72 = _zz_when_Fp16Ops_l609_55[15 : 0];
  assign _zz_when_Fp16Ops_l331_73 = _zz_when_Fp16Ops_l331_72[15 : 8];
  assign _zz_when_Fp16Ops_l609_62 = (_zz_when_Fp16Ops_l331_73 == 8'h0);
  assign _zz_when_Fp16Ops_l331_74 = (_zz_when_Fp16Ops_l609_62 ? _zz_when_Fp16Ops_l331_72[7 : 0] : _zz_when_Fp16Ops_l331_73);
  assign _zz_when_Fp16Ops_l331_75 = _zz_when_Fp16Ops_l331_74[7 : 4];
  assign _zz_when_Fp16Ops_l331_76 = (_zz_when_Fp16Ops_l331_75 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_77 = (_zz_when_Fp16Ops_l331_76 ? _zz_when_Fp16Ops_l331_74[3 : 0] : _zz_when_Fp16Ops_l331_75);
  assign when_Fp16Ops_l331_11 = _zz_when_Fp16Ops_l331_77[3];
  always @(*) begin
    if(when_Fp16Ops_l331_11) begin
      _zz_when_Fp16Ops_l609_63 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_11) begin
        _zz_when_Fp16Ops_l609_63 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_11) begin
          _zz_when_Fp16Ops_l609_63 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_11) begin
            _zz_when_Fp16Ops_l609_63 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_63 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_11 = _zz_when_Fp16Ops_l331_77[2];
  assign when_Fp16Ops_l335_11 = _zz_when_Fp16Ops_l331_77[1];
  assign when_Fp16Ops_l337_11 = _zz_when_Fp16Ops_l331_77[0];
  assign _zz_when_Fp16Ops_l609_64 = (_zz_when_Fp16Ops_l331_76 ? _zz__zz_when_Fp16Ops_l609_64 : _zz__zz_when_Fp16Ops_l609_64_2);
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
      _zz_fp32_sub_r_2_1 = 23'h0;
    end else begin
      _zz_fp32_sub_r_2_1 = _zz_when_Fp16Ops_l626_11[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_5 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_5));
  assign when_Fp16Ops_l634_5 = ($signed(_zz_when_Fp16Ops_l632_5) <= $signed(10'h0));
  assign when_Fp16Ops_l520_5 = (when_Fp16Ops_l526_5 && when_Fp16Ops_l528_5);
  assign when_Fp16Ops_l530_5 = (when_Fp16Ops_l532_5 && when_Fp16Ops_l534_5);
  assign fp32_sub_r_2 = _zz_fp32_sub_r_2;
  assign _zz_fp32_mul_r_2_1 = (a_fp32_2[31] ^ b_fp32_2[31]);
  assign when_Fp16Ops_l741_4 = (((a_fp32_2[30 : 23] == 8'hff) && (a_fp32_2[22 : 0] != 23'h0)) || ((b_fp32_2[30 : 23] == 8'hff) && (b_fp32_2[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l741_4) begin
      _zz_fp32_mul_r_2 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l743_4) begin
        _zz_fp32_mul_r_2 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l745_4) begin
          _zz_fp32_mul_r_2 = {{_zz_fp32_mul_r_2_1,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l747_4) begin
            _zz_fp32_mul_r_2 = {_zz_fp32_mul_r_2_1,31'h0};
          end else begin
            if(when_Fp16Ops_l779_4) begin
              _zz_fp32_mul_r_2 = {{_zz_fp32_mul_r_2_1,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l781_4) begin
                _zz_fp32_mul_r_2 = {_zz_fp32_mul_r_2_1,31'h0};
              end else begin
                _zz_fp32_mul_r_2 = {{_zz_fp32_mul_r_2_1,_zz__zz_fp32_mul_r_2},_zz_fp32_mul_r_2_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l763_4 = ({1'b1,a_fp32_2[22 : 0]} * {1'b1,b_fp32_2[22 : 0]});
  assign when_Fp16Ops_l763_4 = _zz_when_Fp16Ops_l763_4[47];
  always @(*) begin
    if(when_Fp16Ops_l763_4) begin
      _zz_when_Fp16Ops_l776_12 = _zz_when_Fp16Ops_l763_4[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l776_12 = _zz_when_Fp16Ops_l763_4[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l763_4) begin
      _zz_when_Fp16Ops_l776_13 = _zz_when_Fp16Ops_l763_4[23];
    end else begin
      _zz_when_Fp16Ops_l776_13 = _zz_when_Fp16Ops_l763_4[22];
    end
  end

  assign _zz_when_Fp16Ops_l776_14 = (_zz__zz_when_Fp16Ops_l776_14 + _zz__zz_when_Fp16Ops_l776_14_1);
  assign when_Fp16Ops_l776_4 = _zz_when_Fp16Ops_l776_14[23];
  assign _zz_when_Fp16Ops_l779_4 = ($signed(_zz__zz_when_Fp16Ops_l779_4_1) + $signed(_zz__zz_when_Fp16Ops_l779_4_13));
  always @(*) begin
    if(when_Fp16Ops_l776_4) begin
      _zz_fp32_mul_r_2_2 = 23'h0;
    end else begin
      _zz_fp32_mul_r_2_2 = _zz_when_Fp16Ops_l776_14[22 : 0];
    end
  end

  assign when_Fp16Ops_l779_4 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l779_4));
  assign when_Fp16Ops_l781_4 = ($signed(_zz_when_Fp16Ops_l779_4) <= $signed(10'h0));
  assign when_Fp16Ops_l743_4 = ((((a_fp32_2[30 : 23] == 8'hff) && (a_fp32_2[22 : 0] == 23'h0)) && (b_fp32_2[30 : 0] == 31'h0)) || ((a_fp32_2[30 : 0] == 31'h0) && ((b_fp32_2[30 : 23] == 8'hff) && (b_fp32_2[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l745_4 = (((a_fp32_2[30 : 23] == 8'hff) && (a_fp32_2[22 : 0] == 23'h0)) || ((b_fp32_2[30 : 23] == 8'hff) && (b_fp32_2[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l747_4 = ((a_fp32_2[30 : 0] == 31'h0) || (b_fp32_2[30 : 0] == 31'h0));
  assign fp32_mul_r_2 = _zz_fp32_mul_r_2;
  assign _zz_when_Fp16Ops_l720_8 = a_fp32_2[31];
  assign _zz_when_Fp16Ops_l720_9 = b_fp32_2[31];
  assign _zz_fp32_max_r_2 = a_fp32_2[30 : 0];
  assign _zz_fp32_max_r_2_1 = b_fp32_2[30 : 0];
  assign _zz_when_Fp16Ops_l718_8 = (a_fp32_2[30 : 0] == 31'h0);
  assign _zz_when_Fp16Ops_l718_9 = (b_fp32_2[30 : 0] == 31'h0);
  assign when_Fp16Ops_l716_4 = (((a_fp32_2[30 : 23] == 8'hff) && (a_fp32_2[22 : 0] != 23'h0)) || ((b_fp32_2[30 : 23] == 8'hff) && (b_fp32_2[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l716_4) begin
      _zz_fp32_max_r_2_2 = 1'b0;
    end else begin
      if(when_Fp16Ops_l718_4) begin
        _zz_fp32_max_r_2_2 = 1'b0;
      end else begin
        if(when_Fp16Ops_l720_4) begin
          _zz_fp32_max_r_2_2 = (! (_zz_when_Fp16Ops_l718_8 && _zz_when_Fp16Ops_l718_9));
        end else begin
          if(when_Fp16Ops_l723_4) begin
            _zz_fp32_max_r_2_2 = 1'b0;
          end else begin
            if(when_Fp16Ops_l725_4) begin
              _zz_fp32_max_r_2_2 = (_zz_fp32_max_r_2_1 < _zz_fp32_max_r_2);
            end else begin
              _zz_fp32_max_r_2_2 = (_zz_fp32_max_r_2 < _zz_fp32_max_r_2_1);
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l718_4 = (_zz_when_Fp16Ops_l718_8 && _zz_when_Fp16Ops_l718_9);
  assign when_Fp16Ops_l720_4 = ((! _zz_when_Fp16Ops_l720_8) && _zz_when_Fp16Ops_l720_9);
  assign when_Fp16Ops_l723_4 = (_zz_when_Fp16Ops_l720_8 && (! _zz_when_Fp16Ops_l720_9));
  assign when_Fp16Ops_l725_4 = (! _zz_when_Fp16Ops_l720_8);
  assign fp32_max_r_2 = (_zz_fp32_max_r_2_2 ? a_fp32_2 : b_fp32_2);
  assign _zz_when_Fp16Ops_l720_10 = b_fp32_2[31];
  assign _zz_when_Fp16Ops_l720_11 = a_fp32_2[31];
  assign _zz_fp32_min_r_2 = b_fp32_2[30 : 0];
  assign _zz_fp32_min_r_2_1 = a_fp32_2[30 : 0];
  assign _zz_when_Fp16Ops_l718_10 = (b_fp32_2[30 : 0] == 31'h0);
  assign _zz_when_Fp16Ops_l718_11 = (a_fp32_2[30 : 0] == 31'h0);
  assign when_Fp16Ops_l716_5 = (((b_fp32_2[30 : 23] == 8'hff) && (b_fp32_2[22 : 0] != 23'h0)) || ((a_fp32_2[30 : 23] == 8'hff) && (a_fp32_2[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l716_5) begin
      _zz_fp32_min_r_2_2 = 1'b0;
    end else begin
      if(when_Fp16Ops_l718_5) begin
        _zz_fp32_min_r_2_2 = 1'b0;
      end else begin
        if(when_Fp16Ops_l720_5) begin
          _zz_fp32_min_r_2_2 = (! (_zz_when_Fp16Ops_l718_10 && _zz_when_Fp16Ops_l718_11));
        end else begin
          if(when_Fp16Ops_l723_5) begin
            _zz_fp32_min_r_2_2 = 1'b0;
          end else begin
            if(when_Fp16Ops_l725_5) begin
              _zz_fp32_min_r_2_2 = (_zz_fp32_min_r_2_1 < _zz_fp32_min_r_2);
            end else begin
              _zz_fp32_min_r_2_2 = (_zz_fp32_min_r_2 < _zz_fp32_min_r_2_1);
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l718_5 = (_zz_when_Fp16Ops_l718_10 && _zz_when_Fp16Ops_l718_11);
  assign when_Fp16Ops_l720_5 = ((! _zz_when_Fp16Ops_l720_10) && _zz_when_Fp16Ops_l720_11);
  assign when_Fp16Ops_l723_5 = (_zz_when_Fp16Ops_l720_10 && (! _zz_when_Fp16Ops_l720_11));
  assign when_Fp16Ops_l725_5 = (! _zz_when_Fp16Ops_l720_10);
  assign fp32_min_r_2 = (_zz_fp32_min_r_2_2 ? a_fp32_2 : b_fp32_2);
  assign _zz_fp32_scale_r_2_1 = (a_fp32_2[31] ^ b_fp32_0[31]);
  assign when_Fp16Ops_l741_5 = (((a_fp32_2[30 : 23] == 8'hff) && (a_fp32_2[22 : 0] != 23'h0)) || ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l741_5) begin
      _zz_fp32_scale_r_2 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l743_5) begin
        _zz_fp32_scale_r_2 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l745_5) begin
          _zz_fp32_scale_r_2 = {{_zz_fp32_scale_r_2_1,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l747_5) begin
            _zz_fp32_scale_r_2 = {_zz_fp32_scale_r_2_1,31'h0};
          end else begin
            if(when_Fp16Ops_l779_5) begin
              _zz_fp32_scale_r_2 = {{_zz_fp32_scale_r_2_1,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l781_5) begin
                _zz_fp32_scale_r_2 = {_zz_fp32_scale_r_2_1,31'h0};
              end else begin
                _zz_fp32_scale_r_2 = {{_zz_fp32_scale_r_2_1,_zz__zz_fp32_scale_r_2},_zz_fp32_scale_r_2_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l763_5 = ({1'b1,a_fp32_2[22 : 0]} * {1'b1,b_fp32_0[22 : 0]});
  assign when_Fp16Ops_l763_5 = _zz_when_Fp16Ops_l763_5[47];
  always @(*) begin
    if(when_Fp16Ops_l763_5) begin
      _zz_when_Fp16Ops_l776_15 = _zz_when_Fp16Ops_l763_5[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l776_15 = _zz_when_Fp16Ops_l763_5[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l763_5) begin
      _zz_when_Fp16Ops_l776_16 = _zz_when_Fp16Ops_l763_5[23];
    end else begin
      _zz_when_Fp16Ops_l776_16 = _zz_when_Fp16Ops_l763_5[22];
    end
  end

  assign _zz_when_Fp16Ops_l776_17 = (_zz__zz_when_Fp16Ops_l776_17 + _zz__zz_when_Fp16Ops_l776_17_1);
  assign when_Fp16Ops_l776_5 = _zz_when_Fp16Ops_l776_17[23];
  assign _zz_when_Fp16Ops_l779_5 = ($signed(_zz__zz_when_Fp16Ops_l779_5_1) + $signed(_zz__zz_when_Fp16Ops_l779_5_13));
  always @(*) begin
    if(when_Fp16Ops_l776_5) begin
      _zz_fp32_scale_r_2_2 = 23'h0;
    end else begin
      _zz_fp32_scale_r_2_2 = _zz_when_Fp16Ops_l776_17[22 : 0];
    end
  end

  assign when_Fp16Ops_l779_5 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l779_5));
  assign when_Fp16Ops_l781_5 = ($signed(_zz_when_Fp16Ops_l779_5) <= $signed(10'h0));
  assign when_Fp16Ops_l743_5 = ((((a_fp32_2[30 : 23] == 8'hff) && (a_fp32_2[22 : 0] == 23'h0)) && (b_fp32_0[30 : 0] == 31'h0)) || ((a_fp32_2[30 : 0] == 31'h0) && ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l745_5 = (((a_fp32_2[30 : 23] == 8'hff) && (a_fp32_2[22 : 0] == 23'h0)) || ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l747_5 = ((a_fp32_2[30 : 0] == 31'h0) || (b_fp32_0[30 : 0] == 31'h0));
  assign fp32_scale_r_2 = _zz_fp32_scale_r_2;
  assign _zz_when_Fp16Ops_l521_12 = a_fp32_3[31];
  assign _zz_when_Fp16Ops_l521_13 = b_fp32_3[31];
  assign _zz_when_Fp16Ops_l560_24 = a_fp32_3[30 : 23];
  assign _zz_when_Fp16Ops_l560_25 = b_fp32_3[30 : 23];
  assign when_Fp16Ops_l532_6 = (a_fp32_3[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_6 = (b_fp32_3[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_6 = ((a_fp32_3[30 : 23] == 8'hff) && (a_fp32_3[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_6 = ((b_fp32_3[30 : 23] == 8'hff) && (b_fp32_3[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_6 = (((a_fp32_3[30 : 23] == 8'hff) && (a_fp32_3[22 : 0] != 23'h0)) || ((b_fp32_3[30 : 23] == 8'hff) && (b_fp32_3[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_6) begin
      _zz_fp32_add_r_3 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_6) begin
        if(when_Fp16Ops_l521_6) begin
          _zz_fp32_add_r_3 = 32'h7fc00000;
        end else begin
          _zz_fp32_add_r_3 = a_fp32_3;
        end
      end else begin
        if(when_Fp16Ops_l526_6) begin
          _zz_fp32_add_r_3 = a_fp32_3;
        end else begin
          if(when_Fp16Ops_l528_6) begin
            _zz_fp32_add_r_3 = b_fp32_3;
          end else begin
            if(when_Fp16Ops_l530_6) begin
              _zz_fp32_add_r_3 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_6) begin
                _zz_fp32_add_r_3 = b_fp32_3;
              end else begin
                if(when_Fp16Ops_l534_6) begin
                  _zz_fp32_add_r_3 = a_fp32_3;
                end else begin
                  if(when_Fp16Ops_l579_6) begin
                    _zz_fp32_add_r_3 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_6) begin
                      _zz_fp32_add_r_3 = {{_zz_when_Fp16Ops_l571_27,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_6) begin
                        _zz_fp32_add_r_3 = {_zz_when_Fp16Ops_l571_27,31'h0};
                      end else begin
                        _zz_fp32_add_r_3 = {{_zz_when_Fp16Ops_l571_27,_zz__zz_fp32_add_r_3},_zz_fp32_add_r_3_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l571_24 = {1'b1,a_fp32_3[22 : 0]};
  assign _zz_when_Fp16Ops_l571_25 = {1'b1,b_fp32_3[22 : 0]};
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
  assign _zz_when_Fp16Ops_l331_78 = (_zz_when_Fp16Ops_l609_69 ? _zz_when_Fp16Ops_l609_67[15 : 0] : _zz_when_Fp16Ops_l609_68);
  assign _zz_when_Fp16Ops_l331_79 = _zz_when_Fp16Ops_l331_78[15 : 8];
  assign _zz_when_Fp16Ops_l331_80 = (_zz_when_Fp16Ops_l331_79 == 8'h0);
  assign _zz_when_Fp16Ops_l331_81 = (_zz_when_Fp16Ops_l331_80 ? _zz_when_Fp16Ops_l331_78[7 : 0] : _zz_when_Fp16Ops_l331_79);
  assign _zz_when_Fp16Ops_l331_82 = _zz_when_Fp16Ops_l331_81[7 : 4];
  assign _zz_when_Fp16Ops_l331_83 = (_zz_when_Fp16Ops_l331_82 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_84 = (_zz_when_Fp16Ops_l331_83 ? _zz_when_Fp16Ops_l331_81[3 : 0] : _zz_when_Fp16Ops_l331_82);
  assign when_Fp16Ops_l331_12 = _zz_when_Fp16Ops_l331_84[3];
  always @(*) begin
    if(when_Fp16Ops_l331_12) begin
      _zz_when_Fp16Ops_l609_70 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_12) begin
        _zz_when_Fp16Ops_l609_70 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_12) begin
          _zz_when_Fp16Ops_l609_70 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_12) begin
            _zz_when_Fp16Ops_l609_70 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_70 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_12 = _zz_when_Fp16Ops_l331_84[2];
  assign when_Fp16Ops_l335_12 = _zz_when_Fp16Ops_l331_84[1];
  assign when_Fp16Ops_l337_12 = _zz_when_Fp16Ops_l331_84[0];
  assign _zz_when_Fp16Ops_l609_71 = (_zz_when_Fp16Ops_l331_83 ? _zz__zz_when_Fp16Ops_l609_71 : _zz__zz_when_Fp16Ops_l609_71_2);
  assign _zz_when_Fp16Ops_l609_72 = (_zz_when_Fp16Ops_l331_80 ? _zz__zz_when_Fp16Ops_l609_72 : _zz__zz_when_Fp16Ops_l609_72_2);
  assign _zz_when_Fp16Ops_l331_85 = _zz_when_Fp16Ops_l609_66[15 : 0];
  assign _zz_when_Fp16Ops_l331_86 = _zz_when_Fp16Ops_l331_85[15 : 8];
  assign _zz_when_Fp16Ops_l609_73 = (_zz_when_Fp16Ops_l331_86 == 8'h0);
  assign _zz_when_Fp16Ops_l331_87 = (_zz_when_Fp16Ops_l609_73 ? _zz_when_Fp16Ops_l331_85[7 : 0] : _zz_when_Fp16Ops_l331_86);
  assign _zz_when_Fp16Ops_l331_88 = _zz_when_Fp16Ops_l331_87[7 : 4];
  assign _zz_when_Fp16Ops_l331_89 = (_zz_when_Fp16Ops_l331_88 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_90 = (_zz_when_Fp16Ops_l331_89 ? _zz_when_Fp16Ops_l331_87[3 : 0] : _zz_when_Fp16Ops_l331_88);
  assign when_Fp16Ops_l331_13 = _zz_when_Fp16Ops_l331_90[3];
  always @(*) begin
    if(when_Fp16Ops_l331_13) begin
      _zz_when_Fp16Ops_l609_74 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_13) begin
        _zz_when_Fp16Ops_l609_74 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_13) begin
          _zz_when_Fp16Ops_l609_74 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_13) begin
            _zz_when_Fp16Ops_l609_74 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_74 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_13 = _zz_when_Fp16Ops_l331_90[2];
  assign when_Fp16Ops_l335_13 = _zz_when_Fp16Ops_l331_90[1];
  assign when_Fp16Ops_l337_13 = _zz_when_Fp16Ops_l331_90[0];
  assign _zz_when_Fp16Ops_l609_75 = (_zz_when_Fp16Ops_l331_89 ? _zz__zz_when_Fp16Ops_l609_75 : _zz__zz_when_Fp16Ops_l609_75_2);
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
      _zz_fp32_add_r_3_1 = 23'h0;
    end else begin
      _zz_fp32_add_r_3_1 = _zz_when_Fp16Ops_l626_13[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_6 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_6));
  assign when_Fp16Ops_l634_6 = ($signed(_zz_when_Fp16Ops_l632_6) <= $signed(10'h0));
  assign when_Fp16Ops_l520_6 = (when_Fp16Ops_l526_6 && when_Fp16Ops_l528_6);
  assign when_Fp16Ops_l530_6 = (when_Fp16Ops_l532_6 && when_Fp16Ops_l534_6);
  assign fp32_add_r_3 = _zz_fp32_add_r_3;
  assign _zz_when_Fp16Ops_l534_3 = {(! b_fp32_3[31]),b_fp32_3[30 : 0]};
  assign _zz_when_Fp16Ops_l521_14 = a_fp32_3[31];
  assign _zz_when_Fp16Ops_l521_15 = _zz_when_Fp16Ops_l534_3[31];
  assign _zz_when_Fp16Ops_l560_28 = a_fp32_3[30 : 23];
  assign _zz_when_Fp16Ops_l560_29 = _zz_when_Fp16Ops_l534_3[30 : 23];
  assign when_Fp16Ops_l532_7 = (a_fp32_3[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_7 = (_zz_when_Fp16Ops_l534_3[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_7 = ((a_fp32_3[30 : 23] == 8'hff) && (a_fp32_3[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_7 = ((_zz_when_Fp16Ops_l534_3[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_3[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_7 = (((a_fp32_3[30 : 23] == 8'hff) && (a_fp32_3[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l534_3[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_3[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_7) begin
      _zz_fp32_sub_r_3 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_7) begin
        if(when_Fp16Ops_l521_7) begin
          _zz_fp32_sub_r_3 = 32'h7fc00000;
        end else begin
          _zz_fp32_sub_r_3 = a_fp32_3;
        end
      end else begin
        if(when_Fp16Ops_l526_7) begin
          _zz_fp32_sub_r_3 = a_fp32_3;
        end else begin
          if(when_Fp16Ops_l528_7) begin
            _zz_fp32_sub_r_3 = _zz_when_Fp16Ops_l534_3;
          end else begin
            if(when_Fp16Ops_l530_7) begin
              _zz_fp32_sub_r_3 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_7) begin
                _zz_fp32_sub_r_3 = _zz_when_Fp16Ops_l534_3;
              end else begin
                if(when_Fp16Ops_l534_7) begin
                  _zz_fp32_sub_r_3 = a_fp32_3;
                end else begin
                  if(when_Fp16Ops_l579_7) begin
                    _zz_fp32_sub_r_3 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_7) begin
                      _zz_fp32_sub_r_3 = {{_zz_when_Fp16Ops_l571_31,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_7) begin
                        _zz_fp32_sub_r_3 = {_zz_when_Fp16Ops_l571_31,31'h0};
                      end else begin
                        _zz_fp32_sub_r_3 = {{_zz_when_Fp16Ops_l571_31,_zz__zz_fp32_sub_r_3},_zz_fp32_sub_r_3_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l571_28 = {1'b1,a_fp32_3[22 : 0]};
  assign _zz_when_Fp16Ops_l571_29 = {1'b1,_zz_when_Fp16Ops_l534_3[22 : 0]};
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
  assign _zz_when_Fp16Ops_l331_91 = (_zz_when_Fp16Ops_l609_80 ? _zz_when_Fp16Ops_l609_78[15 : 0] : _zz_when_Fp16Ops_l609_79);
  assign _zz_when_Fp16Ops_l331_92 = _zz_when_Fp16Ops_l331_91[15 : 8];
  assign _zz_when_Fp16Ops_l331_93 = (_zz_when_Fp16Ops_l331_92 == 8'h0);
  assign _zz_when_Fp16Ops_l331_94 = (_zz_when_Fp16Ops_l331_93 ? _zz_when_Fp16Ops_l331_91[7 : 0] : _zz_when_Fp16Ops_l331_92);
  assign _zz_when_Fp16Ops_l331_95 = _zz_when_Fp16Ops_l331_94[7 : 4];
  assign _zz_when_Fp16Ops_l331_96 = (_zz_when_Fp16Ops_l331_95 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_97 = (_zz_when_Fp16Ops_l331_96 ? _zz_when_Fp16Ops_l331_94[3 : 0] : _zz_when_Fp16Ops_l331_95);
  assign when_Fp16Ops_l331_14 = _zz_when_Fp16Ops_l331_97[3];
  always @(*) begin
    if(when_Fp16Ops_l331_14) begin
      _zz_when_Fp16Ops_l609_81 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_14) begin
        _zz_when_Fp16Ops_l609_81 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_14) begin
          _zz_when_Fp16Ops_l609_81 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_14) begin
            _zz_when_Fp16Ops_l609_81 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_81 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_14 = _zz_when_Fp16Ops_l331_97[2];
  assign when_Fp16Ops_l335_14 = _zz_when_Fp16Ops_l331_97[1];
  assign when_Fp16Ops_l337_14 = _zz_when_Fp16Ops_l331_97[0];
  assign _zz_when_Fp16Ops_l609_82 = (_zz_when_Fp16Ops_l331_96 ? _zz__zz_when_Fp16Ops_l609_82 : _zz__zz_when_Fp16Ops_l609_82_2);
  assign _zz_when_Fp16Ops_l609_83 = (_zz_when_Fp16Ops_l331_93 ? _zz__zz_when_Fp16Ops_l609_83 : _zz__zz_when_Fp16Ops_l609_83_2);
  assign _zz_when_Fp16Ops_l331_98 = _zz_when_Fp16Ops_l609_77[15 : 0];
  assign _zz_when_Fp16Ops_l331_99 = _zz_when_Fp16Ops_l331_98[15 : 8];
  assign _zz_when_Fp16Ops_l609_84 = (_zz_when_Fp16Ops_l331_99 == 8'h0);
  assign _zz_when_Fp16Ops_l331_100 = (_zz_when_Fp16Ops_l609_84 ? _zz_when_Fp16Ops_l331_98[7 : 0] : _zz_when_Fp16Ops_l331_99);
  assign _zz_when_Fp16Ops_l331_101 = _zz_when_Fp16Ops_l331_100[7 : 4];
  assign _zz_when_Fp16Ops_l331_102 = (_zz_when_Fp16Ops_l331_101 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_103 = (_zz_when_Fp16Ops_l331_102 ? _zz_when_Fp16Ops_l331_100[3 : 0] : _zz_when_Fp16Ops_l331_101);
  assign when_Fp16Ops_l331_15 = _zz_when_Fp16Ops_l331_103[3];
  always @(*) begin
    if(when_Fp16Ops_l331_15) begin
      _zz_when_Fp16Ops_l609_85 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_15) begin
        _zz_when_Fp16Ops_l609_85 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_15) begin
          _zz_when_Fp16Ops_l609_85 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_15) begin
            _zz_when_Fp16Ops_l609_85 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_85 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_15 = _zz_when_Fp16Ops_l331_103[2];
  assign when_Fp16Ops_l335_15 = _zz_when_Fp16Ops_l331_103[1];
  assign when_Fp16Ops_l337_15 = _zz_when_Fp16Ops_l331_103[0];
  assign _zz_when_Fp16Ops_l609_86 = (_zz_when_Fp16Ops_l331_102 ? _zz__zz_when_Fp16Ops_l609_86 : _zz__zz_when_Fp16Ops_l609_86_2);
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
      _zz_fp32_sub_r_3_1 = 23'h0;
    end else begin
      _zz_fp32_sub_r_3_1 = _zz_when_Fp16Ops_l626_15[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_7 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_7));
  assign when_Fp16Ops_l634_7 = ($signed(_zz_when_Fp16Ops_l632_7) <= $signed(10'h0));
  assign when_Fp16Ops_l520_7 = (when_Fp16Ops_l526_7 && when_Fp16Ops_l528_7);
  assign when_Fp16Ops_l530_7 = (when_Fp16Ops_l532_7 && when_Fp16Ops_l534_7);
  assign fp32_sub_r_3 = _zz_fp32_sub_r_3;
  assign _zz_fp32_mul_r_3_1 = (a_fp32_3[31] ^ b_fp32_3[31]);
  assign when_Fp16Ops_l741_6 = (((a_fp32_3[30 : 23] == 8'hff) && (a_fp32_3[22 : 0] != 23'h0)) || ((b_fp32_3[30 : 23] == 8'hff) && (b_fp32_3[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l741_6) begin
      _zz_fp32_mul_r_3 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l743_6) begin
        _zz_fp32_mul_r_3 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l745_6) begin
          _zz_fp32_mul_r_3 = {{_zz_fp32_mul_r_3_1,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l747_6) begin
            _zz_fp32_mul_r_3 = {_zz_fp32_mul_r_3_1,31'h0};
          end else begin
            if(when_Fp16Ops_l779_6) begin
              _zz_fp32_mul_r_3 = {{_zz_fp32_mul_r_3_1,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l781_6) begin
                _zz_fp32_mul_r_3 = {_zz_fp32_mul_r_3_1,31'h0};
              end else begin
                _zz_fp32_mul_r_3 = {{_zz_fp32_mul_r_3_1,_zz__zz_fp32_mul_r_3},_zz_fp32_mul_r_3_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l763_6 = ({1'b1,a_fp32_3[22 : 0]} * {1'b1,b_fp32_3[22 : 0]});
  assign when_Fp16Ops_l763_6 = _zz_when_Fp16Ops_l763_6[47];
  always @(*) begin
    if(when_Fp16Ops_l763_6) begin
      _zz_when_Fp16Ops_l776_18 = _zz_when_Fp16Ops_l763_6[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l776_18 = _zz_when_Fp16Ops_l763_6[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l763_6) begin
      _zz_when_Fp16Ops_l776_19 = _zz_when_Fp16Ops_l763_6[23];
    end else begin
      _zz_when_Fp16Ops_l776_19 = _zz_when_Fp16Ops_l763_6[22];
    end
  end

  assign _zz_when_Fp16Ops_l776_20 = (_zz__zz_when_Fp16Ops_l776_20 + _zz__zz_when_Fp16Ops_l776_20_1);
  assign when_Fp16Ops_l776_6 = _zz_when_Fp16Ops_l776_20[23];
  assign _zz_when_Fp16Ops_l779_6 = ($signed(_zz__zz_when_Fp16Ops_l779_6_1) + $signed(_zz__zz_when_Fp16Ops_l779_6_13));
  always @(*) begin
    if(when_Fp16Ops_l776_6) begin
      _zz_fp32_mul_r_3_2 = 23'h0;
    end else begin
      _zz_fp32_mul_r_3_2 = _zz_when_Fp16Ops_l776_20[22 : 0];
    end
  end

  assign when_Fp16Ops_l779_6 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l779_6));
  assign when_Fp16Ops_l781_6 = ($signed(_zz_when_Fp16Ops_l779_6) <= $signed(10'h0));
  assign when_Fp16Ops_l743_6 = ((((a_fp32_3[30 : 23] == 8'hff) && (a_fp32_3[22 : 0] == 23'h0)) && (b_fp32_3[30 : 0] == 31'h0)) || ((a_fp32_3[30 : 0] == 31'h0) && ((b_fp32_3[30 : 23] == 8'hff) && (b_fp32_3[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l745_6 = (((a_fp32_3[30 : 23] == 8'hff) && (a_fp32_3[22 : 0] == 23'h0)) || ((b_fp32_3[30 : 23] == 8'hff) && (b_fp32_3[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l747_6 = ((a_fp32_3[30 : 0] == 31'h0) || (b_fp32_3[30 : 0] == 31'h0));
  assign fp32_mul_r_3 = _zz_fp32_mul_r_3;
  assign _zz_when_Fp16Ops_l720_12 = a_fp32_3[31];
  assign _zz_when_Fp16Ops_l720_13 = b_fp32_3[31];
  assign _zz_fp32_max_r_3 = a_fp32_3[30 : 0];
  assign _zz_fp32_max_r_3_1 = b_fp32_3[30 : 0];
  assign _zz_when_Fp16Ops_l718_12 = (a_fp32_3[30 : 0] == 31'h0);
  assign _zz_when_Fp16Ops_l718_13 = (b_fp32_3[30 : 0] == 31'h0);
  assign when_Fp16Ops_l716_6 = (((a_fp32_3[30 : 23] == 8'hff) && (a_fp32_3[22 : 0] != 23'h0)) || ((b_fp32_3[30 : 23] == 8'hff) && (b_fp32_3[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l716_6) begin
      _zz_fp32_max_r_3_2 = 1'b0;
    end else begin
      if(when_Fp16Ops_l718_6) begin
        _zz_fp32_max_r_3_2 = 1'b0;
      end else begin
        if(when_Fp16Ops_l720_6) begin
          _zz_fp32_max_r_3_2 = (! (_zz_when_Fp16Ops_l718_12 && _zz_when_Fp16Ops_l718_13));
        end else begin
          if(when_Fp16Ops_l723_6) begin
            _zz_fp32_max_r_3_2 = 1'b0;
          end else begin
            if(when_Fp16Ops_l725_6) begin
              _zz_fp32_max_r_3_2 = (_zz_fp32_max_r_3_1 < _zz_fp32_max_r_3);
            end else begin
              _zz_fp32_max_r_3_2 = (_zz_fp32_max_r_3 < _zz_fp32_max_r_3_1);
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l718_6 = (_zz_when_Fp16Ops_l718_12 && _zz_when_Fp16Ops_l718_13);
  assign when_Fp16Ops_l720_6 = ((! _zz_when_Fp16Ops_l720_12) && _zz_when_Fp16Ops_l720_13);
  assign when_Fp16Ops_l723_6 = (_zz_when_Fp16Ops_l720_12 && (! _zz_when_Fp16Ops_l720_13));
  assign when_Fp16Ops_l725_6 = (! _zz_when_Fp16Ops_l720_12);
  assign fp32_max_r_3 = (_zz_fp32_max_r_3_2 ? a_fp32_3 : b_fp32_3);
  assign _zz_when_Fp16Ops_l720_14 = b_fp32_3[31];
  assign _zz_when_Fp16Ops_l720_15 = a_fp32_3[31];
  assign _zz_fp32_min_r_3 = b_fp32_3[30 : 0];
  assign _zz_fp32_min_r_3_1 = a_fp32_3[30 : 0];
  assign _zz_when_Fp16Ops_l718_14 = (b_fp32_3[30 : 0] == 31'h0);
  assign _zz_when_Fp16Ops_l718_15 = (a_fp32_3[30 : 0] == 31'h0);
  assign when_Fp16Ops_l716_7 = (((b_fp32_3[30 : 23] == 8'hff) && (b_fp32_3[22 : 0] != 23'h0)) || ((a_fp32_3[30 : 23] == 8'hff) && (a_fp32_3[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l716_7) begin
      _zz_fp32_min_r_3_2 = 1'b0;
    end else begin
      if(when_Fp16Ops_l718_7) begin
        _zz_fp32_min_r_3_2 = 1'b0;
      end else begin
        if(when_Fp16Ops_l720_7) begin
          _zz_fp32_min_r_3_2 = (! (_zz_when_Fp16Ops_l718_14 && _zz_when_Fp16Ops_l718_15));
        end else begin
          if(when_Fp16Ops_l723_7) begin
            _zz_fp32_min_r_3_2 = 1'b0;
          end else begin
            if(when_Fp16Ops_l725_7) begin
              _zz_fp32_min_r_3_2 = (_zz_fp32_min_r_3_1 < _zz_fp32_min_r_3);
            end else begin
              _zz_fp32_min_r_3_2 = (_zz_fp32_min_r_3 < _zz_fp32_min_r_3_1);
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l718_7 = (_zz_when_Fp16Ops_l718_14 && _zz_when_Fp16Ops_l718_15);
  assign when_Fp16Ops_l720_7 = ((! _zz_when_Fp16Ops_l720_14) && _zz_when_Fp16Ops_l720_15);
  assign when_Fp16Ops_l723_7 = (_zz_when_Fp16Ops_l720_14 && (! _zz_when_Fp16Ops_l720_15));
  assign when_Fp16Ops_l725_7 = (! _zz_when_Fp16Ops_l720_14);
  assign fp32_min_r_3 = (_zz_fp32_min_r_3_2 ? a_fp32_3 : b_fp32_3);
  assign _zz_fp32_scale_r_3_1 = (a_fp32_3[31] ^ b_fp32_0[31]);
  assign when_Fp16Ops_l741_7 = (((a_fp32_3[30 : 23] == 8'hff) && (a_fp32_3[22 : 0] != 23'h0)) || ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l741_7) begin
      _zz_fp32_scale_r_3 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l743_7) begin
        _zz_fp32_scale_r_3 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l745_7) begin
          _zz_fp32_scale_r_3 = {{_zz_fp32_scale_r_3_1,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l747_7) begin
            _zz_fp32_scale_r_3 = {_zz_fp32_scale_r_3_1,31'h0};
          end else begin
            if(when_Fp16Ops_l779_7) begin
              _zz_fp32_scale_r_3 = {{_zz_fp32_scale_r_3_1,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l781_7) begin
                _zz_fp32_scale_r_3 = {_zz_fp32_scale_r_3_1,31'h0};
              end else begin
                _zz_fp32_scale_r_3 = {{_zz_fp32_scale_r_3_1,_zz__zz_fp32_scale_r_3},_zz_fp32_scale_r_3_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l763_7 = ({1'b1,a_fp32_3[22 : 0]} * {1'b1,b_fp32_0[22 : 0]});
  assign when_Fp16Ops_l763_7 = _zz_when_Fp16Ops_l763_7[47];
  always @(*) begin
    if(when_Fp16Ops_l763_7) begin
      _zz_when_Fp16Ops_l776_21 = _zz_when_Fp16Ops_l763_7[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l776_21 = _zz_when_Fp16Ops_l763_7[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l763_7) begin
      _zz_when_Fp16Ops_l776_22 = _zz_when_Fp16Ops_l763_7[23];
    end else begin
      _zz_when_Fp16Ops_l776_22 = _zz_when_Fp16Ops_l763_7[22];
    end
  end

  assign _zz_when_Fp16Ops_l776_23 = (_zz__zz_when_Fp16Ops_l776_23 + _zz__zz_when_Fp16Ops_l776_23_1);
  assign when_Fp16Ops_l776_7 = _zz_when_Fp16Ops_l776_23[23];
  assign _zz_when_Fp16Ops_l779_7 = ($signed(_zz__zz_when_Fp16Ops_l779_7_1) + $signed(_zz__zz_when_Fp16Ops_l779_7_13));
  always @(*) begin
    if(when_Fp16Ops_l776_7) begin
      _zz_fp32_scale_r_3_2 = 23'h0;
    end else begin
      _zz_fp32_scale_r_3_2 = _zz_when_Fp16Ops_l776_23[22 : 0];
    end
  end

  assign when_Fp16Ops_l779_7 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l779_7));
  assign when_Fp16Ops_l781_7 = ($signed(_zz_when_Fp16Ops_l779_7) <= $signed(10'h0));
  assign when_Fp16Ops_l743_7 = ((((a_fp32_3[30 : 23] == 8'hff) && (a_fp32_3[22 : 0] == 23'h0)) && (b_fp32_0[30 : 0] == 31'h0)) || ((a_fp32_3[30 : 0] == 31'h0) && ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l745_7 = (((a_fp32_3[30 : 23] == 8'hff) && (a_fp32_3[22 : 0] == 23'h0)) || ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l747_7 = ((a_fp32_3[30 : 0] == 31'h0) || (b_fp32_0[30 : 0] == 31'h0));
  assign fp32_scale_r_3 = _zz_fp32_scale_r_3;
  assign _zz_when_Fp16Ops_l521_16 = a_fp32_4[31];
  assign _zz_when_Fp16Ops_l521_17 = b_fp32_4[31];
  assign _zz_when_Fp16Ops_l560_32 = a_fp32_4[30 : 23];
  assign _zz_when_Fp16Ops_l560_33 = b_fp32_4[30 : 23];
  assign when_Fp16Ops_l532_8 = (a_fp32_4[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_8 = (b_fp32_4[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_8 = ((a_fp32_4[30 : 23] == 8'hff) && (a_fp32_4[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_8 = ((b_fp32_4[30 : 23] == 8'hff) && (b_fp32_4[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_8 = (((a_fp32_4[30 : 23] == 8'hff) && (a_fp32_4[22 : 0] != 23'h0)) || ((b_fp32_4[30 : 23] == 8'hff) && (b_fp32_4[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_8) begin
      _zz_fp32_add_r_4 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_8) begin
        if(when_Fp16Ops_l521_8) begin
          _zz_fp32_add_r_4 = 32'h7fc00000;
        end else begin
          _zz_fp32_add_r_4 = a_fp32_4;
        end
      end else begin
        if(when_Fp16Ops_l526_8) begin
          _zz_fp32_add_r_4 = a_fp32_4;
        end else begin
          if(when_Fp16Ops_l528_8) begin
            _zz_fp32_add_r_4 = b_fp32_4;
          end else begin
            if(when_Fp16Ops_l530_8) begin
              _zz_fp32_add_r_4 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_8) begin
                _zz_fp32_add_r_4 = b_fp32_4;
              end else begin
                if(when_Fp16Ops_l534_8) begin
                  _zz_fp32_add_r_4 = a_fp32_4;
                end else begin
                  if(when_Fp16Ops_l579_8) begin
                    _zz_fp32_add_r_4 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_8) begin
                      _zz_fp32_add_r_4 = {{_zz_when_Fp16Ops_l571_35,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_8) begin
                        _zz_fp32_add_r_4 = {_zz_when_Fp16Ops_l571_35,31'h0};
                      end else begin
                        _zz_fp32_add_r_4 = {{_zz_when_Fp16Ops_l571_35,_zz__zz_fp32_add_r_4},_zz_fp32_add_r_4_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l521_8 = (_zz_when_Fp16Ops_l521_16 != _zz_when_Fp16Ops_l521_17);
  assign _zz_when_Fp16Ops_l571_32 = {1'b1,a_fp32_4[22 : 0]};
  assign _zz_when_Fp16Ops_l571_33 = {1'b1,b_fp32_4[22 : 0]};
  assign _zz_when_Fp16Ops_l571_34 = ((_zz_when_Fp16Ops_l560_32 < _zz_when_Fp16Ops_l560_33) || ((_zz_when_Fp16Ops_l560_33 == _zz_when_Fp16Ops_l560_32) && (_zz_when_Fp16Ops_l571_32 < _zz_when_Fp16Ops_l571_33)));
  assign _zz_when_Fp16Ops_l571_35 = (_zz_when_Fp16Ops_l571_34 ? _zz_when_Fp16Ops_l521_17 : _zz_when_Fp16Ops_l521_16);
  assign _zz_when_Fp16Ops_l560_34 = (_zz_when_Fp16Ops_l571_34 ? _zz_when_Fp16Ops_l560_33 : _zz_when_Fp16Ops_l560_32);
  assign _zz_when_Fp16Ops_l560_35 = (_zz_when_Fp16Ops_l560_34 - (_zz_when_Fp16Ops_l571_34 ? _zz_when_Fp16Ops_l560_32 : _zz_when_Fp16Ops_l560_33));
  assign _zz_when_Fp16Ops_l579_24 = {(_zz_when_Fp16Ops_l571_34 ? _zz_when_Fp16Ops_l571_33 : _zz_when_Fp16Ops_l571_32),2'b00};
  assign when_Fp16Ops_l560_8 = (8'h1a <= _zz_when_Fp16Ops_l560_35);
  always @(*) begin
    if(when_Fp16Ops_l560_8) begin
      _zz_when_Fp16Ops_l579_25 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_25 = ({(_zz_when_Fp16Ops_l571_34 ? _zz_when_Fp16Ops_l571_32 : _zz_when_Fp16Ops_l571_33),2'b00} >>> _zz_when_Fp16Ops_l560_35);
    end
  end

  assign when_Fp16Ops_l571_8 = (_zz_when_Fp16Ops_l571_35 != (_zz_when_Fp16Ops_l571_34 ? _zz_when_Fp16Ops_l521_16 : _zz_when_Fp16Ops_l521_17));
  always @(*) begin
    if(when_Fp16Ops_l571_8) begin
      _zz_when_Fp16Ops_l579_26 = (_zz__zz_when_Fp16Ops_l579_26 - _zz__zz_when_Fp16Ops_l579_26_1);
    end else begin
      _zz_when_Fp16Ops_l579_26 = (_zz__zz_when_Fp16Ops_l579_26_2 + _zz__zz_when_Fp16Ops_l579_26_3);
    end
  end

  assign when_Fp16Ops_l579_8 = (_zz_when_Fp16Ops_l579_26 == 27'h0);
  assign _zz_when_Fp16Ops_l609_88 = {21'd0, _zz_when_Fp16Ops_l579_26};
  assign _zz_when_Fp16Ops_l609_89 = _zz_when_Fp16Ops_l609_88[47 : 16];
  assign _zz_when_Fp16Ops_l609_90 = _zz_when_Fp16Ops_l609_89[31 : 16];
  assign _zz_when_Fp16Ops_l609_91 = (_zz_when_Fp16Ops_l609_90 == 16'h0);
  assign _zz_when_Fp16Ops_l331_104 = (_zz_when_Fp16Ops_l609_91 ? _zz_when_Fp16Ops_l609_89[15 : 0] : _zz_when_Fp16Ops_l609_90);
  assign _zz_when_Fp16Ops_l331_105 = _zz_when_Fp16Ops_l331_104[15 : 8];
  assign _zz_when_Fp16Ops_l331_106 = (_zz_when_Fp16Ops_l331_105 == 8'h0);
  assign _zz_when_Fp16Ops_l331_107 = (_zz_when_Fp16Ops_l331_106 ? _zz_when_Fp16Ops_l331_104[7 : 0] : _zz_when_Fp16Ops_l331_105);
  assign _zz_when_Fp16Ops_l331_108 = _zz_when_Fp16Ops_l331_107[7 : 4];
  assign _zz_when_Fp16Ops_l331_109 = (_zz_when_Fp16Ops_l331_108 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_110 = (_zz_when_Fp16Ops_l331_109 ? _zz_when_Fp16Ops_l331_107[3 : 0] : _zz_when_Fp16Ops_l331_108);
  assign when_Fp16Ops_l331_16 = _zz_when_Fp16Ops_l331_110[3];
  always @(*) begin
    if(when_Fp16Ops_l331_16) begin
      _zz_when_Fp16Ops_l609_92 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_16) begin
        _zz_when_Fp16Ops_l609_92 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_16) begin
          _zz_when_Fp16Ops_l609_92 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_16) begin
            _zz_when_Fp16Ops_l609_92 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_92 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_16 = _zz_when_Fp16Ops_l331_110[2];
  assign when_Fp16Ops_l335_16 = _zz_when_Fp16Ops_l331_110[1];
  assign when_Fp16Ops_l337_16 = _zz_when_Fp16Ops_l331_110[0];
  assign _zz_when_Fp16Ops_l609_93 = (_zz_when_Fp16Ops_l331_109 ? _zz__zz_when_Fp16Ops_l609_93 : _zz__zz_when_Fp16Ops_l609_93_2);
  assign _zz_when_Fp16Ops_l609_94 = (_zz_when_Fp16Ops_l331_106 ? _zz__zz_when_Fp16Ops_l609_94 : _zz__zz_when_Fp16Ops_l609_94_2);
  assign _zz_when_Fp16Ops_l331_111 = _zz_when_Fp16Ops_l609_88[15 : 0];
  assign _zz_when_Fp16Ops_l331_112 = _zz_when_Fp16Ops_l331_111[15 : 8];
  assign _zz_when_Fp16Ops_l609_95 = (_zz_when_Fp16Ops_l331_112 == 8'h0);
  assign _zz_when_Fp16Ops_l331_113 = (_zz_when_Fp16Ops_l609_95 ? _zz_when_Fp16Ops_l331_111[7 : 0] : _zz_when_Fp16Ops_l331_112);
  assign _zz_when_Fp16Ops_l331_114 = _zz_when_Fp16Ops_l331_113[7 : 4];
  assign _zz_when_Fp16Ops_l331_115 = (_zz_when_Fp16Ops_l331_114 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_116 = (_zz_when_Fp16Ops_l331_115 ? _zz_when_Fp16Ops_l331_113[3 : 0] : _zz_when_Fp16Ops_l331_114);
  assign when_Fp16Ops_l331_17 = _zz_when_Fp16Ops_l331_116[3];
  always @(*) begin
    if(when_Fp16Ops_l331_17) begin
      _zz_when_Fp16Ops_l609_96 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_17) begin
        _zz_when_Fp16Ops_l609_96 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_17) begin
          _zz_when_Fp16Ops_l609_96 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_17) begin
            _zz_when_Fp16Ops_l609_96 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_96 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_17 = _zz_when_Fp16Ops_l331_116[2];
  assign when_Fp16Ops_l335_17 = _zz_when_Fp16Ops_l331_116[1];
  assign when_Fp16Ops_l337_17 = _zz_when_Fp16Ops_l331_116[0];
  assign _zz_when_Fp16Ops_l609_97 = (_zz_when_Fp16Ops_l331_115 ? _zz__zz_when_Fp16Ops_l609_97 : _zz__zz_when_Fp16Ops_l609_97_2);
  assign _zz_when_Fp16Ops_l609_98 = (6'h2f - ((_zz_when_Fp16Ops_l609_89 == 32'h0) ? _zz__zz_when_Fp16Ops_l609_98 : (_zz_when_Fp16Ops_l609_91 ? _zz__zz_when_Fp16Ops_l609_98_6 : _zz__zz_when_Fp16Ops_l609_98_8)));
  assign when_Fp16Ops_l609_8 = (6'h19 < _zz_when_Fp16Ops_l609_98);
  always @(*) begin
    if(when_Fp16Ops_l609_8) begin
      _zz_when_Fp16Ops_l626_16 = (_zz_when_Fp16Ops_l579_26 >>> _zz__zz_when_Fp16Ops_l626_16);
    end else begin
      if(when_Fp16Ops_l611_8) begin
        _zz_when_Fp16Ops_l626_16 = (_zz_when_Fp16Ops_l579_26 <<< _zz__zz_when_Fp16Ops_l626_16_2);
      end else begin
        _zz_when_Fp16Ops_l626_16 = _zz_when_Fp16Ops_l579_26;
      end
    end
  end

  assign when_Fp16Ops_l611_8 = (_zz_when_Fp16Ops_l609_98 < 6'h19);
  assign _zz_when_Fp16Ops_l626_17 = (_zz__zz_when_Fp16Ops_l626_17 + _zz__zz_when_Fp16Ops_l626_17_2);
  assign when_Fp16Ops_l626_8 = _zz_when_Fp16Ops_l626_17[23];
  assign _zz_when_Fp16Ops_l632_8 = ($signed(_zz__zz_when_Fp16Ops_l632_8_1) + $signed(_zz__zz_when_Fp16Ops_l632_8_7));
  always @(*) begin
    if(when_Fp16Ops_l626_8) begin
      _zz_fp32_add_r_4_1 = 23'h0;
    end else begin
      _zz_fp32_add_r_4_1 = _zz_when_Fp16Ops_l626_17[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_8 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_8));
  assign when_Fp16Ops_l634_8 = ($signed(_zz_when_Fp16Ops_l632_8) <= $signed(10'h0));
  assign when_Fp16Ops_l520_8 = (when_Fp16Ops_l526_8 && when_Fp16Ops_l528_8);
  assign when_Fp16Ops_l530_8 = (when_Fp16Ops_l532_8 && when_Fp16Ops_l534_8);
  assign fp32_add_r_4 = _zz_fp32_add_r_4;
  assign _zz_when_Fp16Ops_l534_4 = {(! b_fp32_4[31]),b_fp32_4[30 : 0]};
  assign _zz_when_Fp16Ops_l521_18 = a_fp32_4[31];
  assign _zz_when_Fp16Ops_l521_19 = _zz_when_Fp16Ops_l534_4[31];
  assign _zz_when_Fp16Ops_l560_36 = a_fp32_4[30 : 23];
  assign _zz_when_Fp16Ops_l560_37 = _zz_when_Fp16Ops_l534_4[30 : 23];
  assign when_Fp16Ops_l532_9 = (a_fp32_4[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_9 = (_zz_when_Fp16Ops_l534_4[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_9 = ((a_fp32_4[30 : 23] == 8'hff) && (a_fp32_4[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_9 = ((_zz_when_Fp16Ops_l534_4[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_4[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_9 = (((a_fp32_4[30 : 23] == 8'hff) && (a_fp32_4[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l534_4[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_4[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_9) begin
      _zz_fp32_sub_r_4 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_9) begin
        if(when_Fp16Ops_l521_9) begin
          _zz_fp32_sub_r_4 = 32'h7fc00000;
        end else begin
          _zz_fp32_sub_r_4 = a_fp32_4;
        end
      end else begin
        if(when_Fp16Ops_l526_9) begin
          _zz_fp32_sub_r_4 = a_fp32_4;
        end else begin
          if(when_Fp16Ops_l528_9) begin
            _zz_fp32_sub_r_4 = _zz_when_Fp16Ops_l534_4;
          end else begin
            if(when_Fp16Ops_l530_9) begin
              _zz_fp32_sub_r_4 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_9) begin
                _zz_fp32_sub_r_4 = _zz_when_Fp16Ops_l534_4;
              end else begin
                if(when_Fp16Ops_l534_9) begin
                  _zz_fp32_sub_r_4 = a_fp32_4;
                end else begin
                  if(when_Fp16Ops_l579_9) begin
                    _zz_fp32_sub_r_4 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_9) begin
                      _zz_fp32_sub_r_4 = {{_zz_when_Fp16Ops_l571_39,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_9) begin
                        _zz_fp32_sub_r_4 = {_zz_when_Fp16Ops_l571_39,31'h0};
                      end else begin
                        _zz_fp32_sub_r_4 = {{_zz_when_Fp16Ops_l571_39,_zz__zz_fp32_sub_r_4},_zz_fp32_sub_r_4_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l521_9 = (_zz_when_Fp16Ops_l521_18 != _zz_when_Fp16Ops_l521_19);
  assign _zz_when_Fp16Ops_l571_36 = {1'b1,a_fp32_4[22 : 0]};
  assign _zz_when_Fp16Ops_l571_37 = {1'b1,_zz_when_Fp16Ops_l534_4[22 : 0]};
  assign _zz_when_Fp16Ops_l571_38 = ((_zz_when_Fp16Ops_l560_36 < _zz_when_Fp16Ops_l560_37) || ((_zz_when_Fp16Ops_l560_37 == _zz_when_Fp16Ops_l560_36) && (_zz_when_Fp16Ops_l571_36 < _zz_when_Fp16Ops_l571_37)));
  assign _zz_when_Fp16Ops_l571_39 = (_zz_when_Fp16Ops_l571_38 ? _zz_when_Fp16Ops_l521_19 : _zz_when_Fp16Ops_l521_18);
  assign _zz_when_Fp16Ops_l560_38 = (_zz_when_Fp16Ops_l571_38 ? _zz_when_Fp16Ops_l560_37 : _zz_when_Fp16Ops_l560_36);
  assign _zz_when_Fp16Ops_l560_39 = (_zz_when_Fp16Ops_l560_38 - (_zz_when_Fp16Ops_l571_38 ? _zz_when_Fp16Ops_l560_36 : _zz_when_Fp16Ops_l560_37));
  assign _zz_when_Fp16Ops_l579_27 = {(_zz_when_Fp16Ops_l571_38 ? _zz_when_Fp16Ops_l571_37 : _zz_when_Fp16Ops_l571_36),2'b00};
  assign when_Fp16Ops_l560_9 = (8'h1a <= _zz_when_Fp16Ops_l560_39);
  always @(*) begin
    if(when_Fp16Ops_l560_9) begin
      _zz_when_Fp16Ops_l579_28 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_28 = ({(_zz_when_Fp16Ops_l571_38 ? _zz_when_Fp16Ops_l571_36 : _zz_when_Fp16Ops_l571_37),2'b00} >>> _zz_when_Fp16Ops_l560_39);
    end
  end

  assign when_Fp16Ops_l571_9 = (_zz_when_Fp16Ops_l571_39 != (_zz_when_Fp16Ops_l571_38 ? _zz_when_Fp16Ops_l521_18 : _zz_when_Fp16Ops_l521_19));
  always @(*) begin
    if(when_Fp16Ops_l571_9) begin
      _zz_when_Fp16Ops_l579_29 = (_zz__zz_when_Fp16Ops_l579_29 - _zz__zz_when_Fp16Ops_l579_29_1);
    end else begin
      _zz_when_Fp16Ops_l579_29 = (_zz__zz_when_Fp16Ops_l579_29_2 + _zz__zz_when_Fp16Ops_l579_29_3);
    end
  end

  assign when_Fp16Ops_l579_9 = (_zz_when_Fp16Ops_l579_29 == 27'h0);
  assign _zz_when_Fp16Ops_l609_99 = {21'd0, _zz_when_Fp16Ops_l579_29};
  assign _zz_when_Fp16Ops_l609_100 = _zz_when_Fp16Ops_l609_99[47 : 16];
  assign _zz_when_Fp16Ops_l609_101 = _zz_when_Fp16Ops_l609_100[31 : 16];
  assign _zz_when_Fp16Ops_l609_102 = (_zz_when_Fp16Ops_l609_101 == 16'h0);
  assign _zz_when_Fp16Ops_l331_117 = (_zz_when_Fp16Ops_l609_102 ? _zz_when_Fp16Ops_l609_100[15 : 0] : _zz_when_Fp16Ops_l609_101);
  assign _zz_when_Fp16Ops_l331_118 = _zz_when_Fp16Ops_l331_117[15 : 8];
  assign _zz_when_Fp16Ops_l331_119 = (_zz_when_Fp16Ops_l331_118 == 8'h0);
  assign _zz_when_Fp16Ops_l331_120 = (_zz_when_Fp16Ops_l331_119 ? _zz_when_Fp16Ops_l331_117[7 : 0] : _zz_when_Fp16Ops_l331_118);
  assign _zz_when_Fp16Ops_l331_121 = _zz_when_Fp16Ops_l331_120[7 : 4];
  assign _zz_when_Fp16Ops_l331_122 = (_zz_when_Fp16Ops_l331_121 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_123 = (_zz_when_Fp16Ops_l331_122 ? _zz_when_Fp16Ops_l331_120[3 : 0] : _zz_when_Fp16Ops_l331_121);
  assign when_Fp16Ops_l331_18 = _zz_when_Fp16Ops_l331_123[3];
  always @(*) begin
    if(when_Fp16Ops_l331_18) begin
      _zz_when_Fp16Ops_l609_103 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_18) begin
        _zz_when_Fp16Ops_l609_103 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_18) begin
          _zz_when_Fp16Ops_l609_103 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_18) begin
            _zz_when_Fp16Ops_l609_103 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_103 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_18 = _zz_when_Fp16Ops_l331_123[2];
  assign when_Fp16Ops_l335_18 = _zz_when_Fp16Ops_l331_123[1];
  assign when_Fp16Ops_l337_18 = _zz_when_Fp16Ops_l331_123[0];
  assign _zz_when_Fp16Ops_l609_104 = (_zz_when_Fp16Ops_l331_122 ? _zz__zz_when_Fp16Ops_l609_104 : _zz__zz_when_Fp16Ops_l609_104_2);
  assign _zz_when_Fp16Ops_l609_105 = (_zz_when_Fp16Ops_l331_119 ? _zz__zz_when_Fp16Ops_l609_105 : _zz__zz_when_Fp16Ops_l609_105_2);
  assign _zz_when_Fp16Ops_l331_124 = _zz_when_Fp16Ops_l609_99[15 : 0];
  assign _zz_when_Fp16Ops_l331_125 = _zz_when_Fp16Ops_l331_124[15 : 8];
  assign _zz_when_Fp16Ops_l609_106 = (_zz_when_Fp16Ops_l331_125 == 8'h0);
  assign _zz_when_Fp16Ops_l331_126 = (_zz_when_Fp16Ops_l609_106 ? _zz_when_Fp16Ops_l331_124[7 : 0] : _zz_when_Fp16Ops_l331_125);
  assign _zz_when_Fp16Ops_l331_127 = _zz_when_Fp16Ops_l331_126[7 : 4];
  assign _zz_when_Fp16Ops_l331_128 = (_zz_when_Fp16Ops_l331_127 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_129 = (_zz_when_Fp16Ops_l331_128 ? _zz_when_Fp16Ops_l331_126[3 : 0] : _zz_when_Fp16Ops_l331_127);
  assign when_Fp16Ops_l331_19 = _zz_when_Fp16Ops_l331_129[3];
  always @(*) begin
    if(when_Fp16Ops_l331_19) begin
      _zz_when_Fp16Ops_l609_107 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_19) begin
        _zz_when_Fp16Ops_l609_107 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_19) begin
          _zz_when_Fp16Ops_l609_107 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_19) begin
            _zz_when_Fp16Ops_l609_107 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_107 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_19 = _zz_when_Fp16Ops_l331_129[2];
  assign when_Fp16Ops_l335_19 = _zz_when_Fp16Ops_l331_129[1];
  assign when_Fp16Ops_l337_19 = _zz_when_Fp16Ops_l331_129[0];
  assign _zz_when_Fp16Ops_l609_108 = (_zz_when_Fp16Ops_l331_128 ? _zz__zz_when_Fp16Ops_l609_108 : _zz__zz_when_Fp16Ops_l609_108_2);
  assign _zz_when_Fp16Ops_l609_109 = (6'h2f - ((_zz_when_Fp16Ops_l609_100 == 32'h0) ? _zz__zz_when_Fp16Ops_l609_109 : (_zz_when_Fp16Ops_l609_102 ? _zz__zz_when_Fp16Ops_l609_109_6 : _zz__zz_when_Fp16Ops_l609_109_8)));
  assign when_Fp16Ops_l609_9 = (6'h19 < _zz_when_Fp16Ops_l609_109);
  always @(*) begin
    if(when_Fp16Ops_l609_9) begin
      _zz_when_Fp16Ops_l626_18 = (_zz_when_Fp16Ops_l579_29 >>> _zz__zz_when_Fp16Ops_l626_18);
    end else begin
      if(when_Fp16Ops_l611_9) begin
        _zz_when_Fp16Ops_l626_18 = (_zz_when_Fp16Ops_l579_29 <<< _zz__zz_when_Fp16Ops_l626_18_2);
      end else begin
        _zz_when_Fp16Ops_l626_18 = _zz_when_Fp16Ops_l579_29;
      end
    end
  end

  assign when_Fp16Ops_l611_9 = (_zz_when_Fp16Ops_l609_109 < 6'h19);
  assign _zz_when_Fp16Ops_l626_19 = (_zz__zz_when_Fp16Ops_l626_19 + _zz__zz_when_Fp16Ops_l626_19_2);
  assign when_Fp16Ops_l626_9 = _zz_when_Fp16Ops_l626_19[23];
  assign _zz_when_Fp16Ops_l632_9 = ($signed(_zz__zz_when_Fp16Ops_l632_9) + $signed(_zz__zz_when_Fp16Ops_l632_9_6));
  always @(*) begin
    if(when_Fp16Ops_l626_9) begin
      _zz_fp32_sub_r_4_1 = 23'h0;
    end else begin
      _zz_fp32_sub_r_4_1 = _zz_when_Fp16Ops_l626_19[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_9 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_9));
  assign when_Fp16Ops_l634_9 = ($signed(_zz_when_Fp16Ops_l632_9) <= $signed(10'h0));
  assign when_Fp16Ops_l520_9 = (when_Fp16Ops_l526_9 && when_Fp16Ops_l528_9);
  assign when_Fp16Ops_l530_9 = (when_Fp16Ops_l532_9 && when_Fp16Ops_l534_9);
  assign fp32_sub_r_4 = _zz_fp32_sub_r_4;
  assign _zz_fp32_mul_r_4_1 = (a_fp32_4[31] ^ b_fp32_4[31]);
  assign when_Fp16Ops_l741_8 = (((a_fp32_4[30 : 23] == 8'hff) && (a_fp32_4[22 : 0] != 23'h0)) || ((b_fp32_4[30 : 23] == 8'hff) && (b_fp32_4[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l741_8) begin
      _zz_fp32_mul_r_4 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l743_8) begin
        _zz_fp32_mul_r_4 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l745_8) begin
          _zz_fp32_mul_r_4 = {{_zz_fp32_mul_r_4_1,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l747_8) begin
            _zz_fp32_mul_r_4 = {_zz_fp32_mul_r_4_1,31'h0};
          end else begin
            if(when_Fp16Ops_l779_8) begin
              _zz_fp32_mul_r_4 = {{_zz_fp32_mul_r_4_1,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l781_8) begin
                _zz_fp32_mul_r_4 = {_zz_fp32_mul_r_4_1,31'h0};
              end else begin
                _zz_fp32_mul_r_4 = {{_zz_fp32_mul_r_4_1,_zz__zz_fp32_mul_r_4},_zz_fp32_mul_r_4_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l763_8 = ({1'b1,a_fp32_4[22 : 0]} * {1'b1,b_fp32_4[22 : 0]});
  assign when_Fp16Ops_l763_8 = _zz_when_Fp16Ops_l763_8[47];
  always @(*) begin
    if(when_Fp16Ops_l763_8) begin
      _zz_when_Fp16Ops_l776_24 = _zz_when_Fp16Ops_l763_8[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l776_24 = _zz_when_Fp16Ops_l763_8[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l763_8) begin
      _zz_when_Fp16Ops_l776_25 = _zz_when_Fp16Ops_l763_8[23];
    end else begin
      _zz_when_Fp16Ops_l776_25 = _zz_when_Fp16Ops_l763_8[22];
    end
  end

  assign _zz_when_Fp16Ops_l776_26 = (_zz__zz_when_Fp16Ops_l776_26 + _zz__zz_when_Fp16Ops_l776_26_1);
  assign when_Fp16Ops_l776_8 = _zz_when_Fp16Ops_l776_26[23];
  assign _zz_when_Fp16Ops_l779_8 = ($signed(_zz__zz_when_Fp16Ops_l779_8_1) + $signed(_zz__zz_when_Fp16Ops_l779_8_13));
  always @(*) begin
    if(when_Fp16Ops_l776_8) begin
      _zz_fp32_mul_r_4_2 = 23'h0;
    end else begin
      _zz_fp32_mul_r_4_2 = _zz_when_Fp16Ops_l776_26[22 : 0];
    end
  end

  assign when_Fp16Ops_l779_8 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l779_8));
  assign when_Fp16Ops_l781_8 = ($signed(_zz_when_Fp16Ops_l779_8) <= $signed(10'h0));
  assign when_Fp16Ops_l743_8 = ((((a_fp32_4[30 : 23] == 8'hff) && (a_fp32_4[22 : 0] == 23'h0)) && (b_fp32_4[30 : 0] == 31'h0)) || ((a_fp32_4[30 : 0] == 31'h0) && ((b_fp32_4[30 : 23] == 8'hff) && (b_fp32_4[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l745_8 = (((a_fp32_4[30 : 23] == 8'hff) && (a_fp32_4[22 : 0] == 23'h0)) || ((b_fp32_4[30 : 23] == 8'hff) && (b_fp32_4[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l747_8 = ((a_fp32_4[30 : 0] == 31'h0) || (b_fp32_4[30 : 0] == 31'h0));
  assign fp32_mul_r_4 = _zz_fp32_mul_r_4;
  assign _zz_when_Fp16Ops_l720_16 = a_fp32_4[31];
  assign _zz_when_Fp16Ops_l720_17 = b_fp32_4[31];
  assign _zz_fp32_max_r_4 = a_fp32_4[30 : 0];
  assign _zz_fp32_max_r_4_1 = b_fp32_4[30 : 0];
  assign _zz_when_Fp16Ops_l718_16 = (a_fp32_4[30 : 0] == 31'h0);
  assign _zz_when_Fp16Ops_l718_17 = (b_fp32_4[30 : 0] == 31'h0);
  assign when_Fp16Ops_l716_8 = (((a_fp32_4[30 : 23] == 8'hff) && (a_fp32_4[22 : 0] != 23'h0)) || ((b_fp32_4[30 : 23] == 8'hff) && (b_fp32_4[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l716_8) begin
      _zz_fp32_max_r_4_2 = 1'b0;
    end else begin
      if(when_Fp16Ops_l718_8) begin
        _zz_fp32_max_r_4_2 = 1'b0;
      end else begin
        if(when_Fp16Ops_l720_8) begin
          _zz_fp32_max_r_4_2 = (! (_zz_when_Fp16Ops_l718_16 && _zz_when_Fp16Ops_l718_17));
        end else begin
          if(when_Fp16Ops_l723_8) begin
            _zz_fp32_max_r_4_2 = 1'b0;
          end else begin
            if(when_Fp16Ops_l725_8) begin
              _zz_fp32_max_r_4_2 = (_zz_fp32_max_r_4_1 < _zz_fp32_max_r_4);
            end else begin
              _zz_fp32_max_r_4_2 = (_zz_fp32_max_r_4 < _zz_fp32_max_r_4_1);
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l718_8 = (_zz_when_Fp16Ops_l718_16 && _zz_when_Fp16Ops_l718_17);
  assign when_Fp16Ops_l720_8 = ((! _zz_when_Fp16Ops_l720_16) && _zz_when_Fp16Ops_l720_17);
  assign when_Fp16Ops_l723_8 = (_zz_when_Fp16Ops_l720_16 && (! _zz_when_Fp16Ops_l720_17));
  assign when_Fp16Ops_l725_8 = (! _zz_when_Fp16Ops_l720_16);
  assign fp32_max_r_4 = (_zz_fp32_max_r_4_2 ? a_fp32_4 : b_fp32_4);
  assign _zz_when_Fp16Ops_l720_18 = b_fp32_4[31];
  assign _zz_when_Fp16Ops_l720_19 = a_fp32_4[31];
  assign _zz_fp32_min_r_4 = b_fp32_4[30 : 0];
  assign _zz_fp32_min_r_4_1 = a_fp32_4[30 : 0];
  assign _zz_when_Fp16Ops_l718_18 = (b_fp32_4[30 : 0] == 31'h0);
  assign _zz_when_Fp16Ops_l718_19 = (a_fp32_4[30 : 0] == 31'h0);
  assign when_Fp16Ops_l716_9 = (((b_fp32_4[30 : 23] == 8'hff) && (b_fp32_4[22 : 0] != 23'h0)) || ((a_fp32_4[30 : 23] == 8'hff) && (a_fp32_4[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l716_9) begin
      _zz_fp32_min_r_4_2 = 1'b0;
    end else begin
      if(when_Fp16Ops_l718_9) begin
        _zz_fp32_min_r_4_2 = 1'b0;
      end else begin
        if(when_Fp16Ops_l720_9) begin
          _zz_fp32_min_r_4_2 = (! (_zz_when_Fp16Ops_l718_18 && _zz_when_Fp16Ops_l718_19));
        end else begin
          if(when_Fp16Ops_l723_9) begin
            _zz_fp32_min_r_4_2 = 1'b0;
          end else begin
            if(when_Fp16Ops_l725_9) begin
              _zz_fp32_min_r_4_2 = (_zz_fp32_min_r_4_1 < _zz_fp32_min_r_4);
            end else begin
              _zz_fp32_min_r_4_2 = (_zz_fp32_min_r_4 < _zz_fp32_min_r_4_1);
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l718_9 = (_zz_when_Fp16Ops_l718_18 && _zz_when_Fp16Ops_l718_19);
  assign when_Fp16Ops_l720_9 = ((! _zz_when_Fp16Ops_l720_18) && _zz_when_Fp16Ops_l720_19);
  assign when_Fp16Ops_l723_9 = (_zz_when_Fp16Ops_l720_18 && (! _zz_when_Fp16Ops_l720_19));
  assign when_Fp16Ops_l725_9 = (! _zz_when_Fp16Ops_l720_18);
  assign fp32_min_r_4 = (_zz_fp32_min_r_4_2 ? a_fp32_4 : b_fp32_4);
  assign _zz_fp32_scale_r_4_1 = (a_fp32_4[31] ^ b_fp32_0[31]);
  assign when_Fp16Ops_l741_9 = (((a_fp32_4[30 : 23] == 8'hff) && (a_fp32_4[22 : 0] != 23'h0)) || ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l741_9) begin
      _zz_fp32_scale_r_4 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l743_9) begin
        _zz_fp32_scale_r_4 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l745_9) begin
          _zz_fp32_scale_r_4 = {{_zz_fp32_scale_r_4_1,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l747_9) begin
            _zz_fp32_scale_r_4 = {_zz_fp32_scale_r_4_1,31'h0};
          end else begin
            if(when_Fp16Ops_l779_9) begin
              _zz_fp32_scale_r_4 = {{_zz_fp32_scale_r_4_1,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l781_9) begin
                _zz_fp32_scale_r_4 = {_zz_fp32_scale_r_4_1,31'h0};
              end else begin
                _zz_fp32_scale_r_4 = {{_zz_fp32_scale_r_4_1,_zz__zz_fp32_scale_r_4},_zz_fp32_scale_r_4_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l763_9 = ({1'b1,a_fp32_4[22 : 0]} * {1'b1,b_fp32_0[22 : 0]});
  assign when_Fp16Ops_l763_9 = _zz_when_Fp16Ops_l763_9[47];
  always @(*) begin
    if(when_Fp16Ops_l763_9) begin
      _zz_when_Fp16Ops_l776_27 = _zz_when_Fp16Ops_l763_9[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l776_27 = _zz_when_Fp16Ops_l763_9[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l763_9) begin
      _zz_when_Fp16Ops_l776_28 = _zz_when_Fp16Ops_l763_9[23];
    end else begin
      _zz_when_Fp16Ops_l776_28 = _zz_when_Fp16Ops_l763_9[22];
    end
  end

  assign _zz_when_Fp16Ops_l776_29 = (_zz__zz_when_Fp16Ops_l776_29 + _zz__zz_when_Fp16Ops_l776_29_1);
  assign when_Fp16Ops_l776_9 = _zz_when_Fp16Ops_l776_29[23];
  assign _zz_when_Fp16Ops_l779_9 = ($signed(_zz__zz_when_Fp16Ops_l779_9_1) + $signed(_zz__zz_when_Fp16Ops_l779_9_13));
  always @(*) begin
    if(when_Fp16Ops_l776_9) begin
      _zz_fp32_scale_r_4_2 = 23'h0;
    end else begin
      _zz_fp32_scale_r_4_2 = _zz_when_Fp16Ops_l776_29[22 : 0];
    end
  end

  assign when_Fp16Ops_l779_9 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l779_9));
  assign when_Fp16Ops_l781_9 = ($signed(_zz_when_Fp16Ops_l779_9) <= $signed(10'h0));
  assign when_Fp16Ops_l743_9 = ((((a_fp32_4[30 : 23] == 8'hff) && (a_fp32_4[22 : 0] == 23'h0)) && (b_fp32_0[30 : 0] == 31'h0)) || ((a_fp32_4[30 : 0] == 31'h0) && ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l745_9 = (((a_fp32_4[30 : 23] == 8'hff) && (a_fp32_4[22 : 0] == 23'h0)) || ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l747_9 = ((a_fp32_4[30 : 0] == 31'h0) || (b_fp32_0[30 : 0] == 31'h0));
  assign fp32_scale_r_4 = _zz_fp32_scale_r_4;
  assign _zz_when_Fp16Ops_l521_20 = a_fp32_5[31];
  assign _zz_when_Fp16Ops_l521_21 = b_fp32_5[31];
  assign _zz_when_Fp16Ops_l560_40 = a_fp32_5[30 : 23];
  assign _zz_when_Fp16Ops_l560_41 = b_fp32_5[30 : 23];
  assign when_Fp16Ops_l532_10 = (a_fp32_5[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_10 = (b_fp32_5[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_10 = ((a_fp32_5[30 : 23] == 8'hff) && (a_fp32_5[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_10 = ((b_fp32_5[30 : 23] == 8'hff) && (b_fp32_5[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_10 = (((a_fp32_5[30 : 23] == 8'hff) && (a_fp32_5[22 : 0] != 23'h0)) || ((b_fp32_5[30 : 23] == 8'hff) && (b_fp32_5[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_10) begin
      _zz_fp32_add_r_5 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_10) begin
        if(when_Fp16Ops_l521_10) begin
          _zz_fp32_add_r_5 = 32'h7fc00000;
        end else begin
          _zz_fp32_add_r_5 = a_fp32_5;
        end
      end else begin
        if(when_Fp16Ops_l526_10) begin
          _zz_fp32_add_r_5 = a_fp32_5;
        end else begin
          if(when_Fp16Ops_l528_10) begin
            _zz_fp32_add_r_5 = b_fp32_5;
          end else begin
            if(when_Fp16Ops_l530_10) begin
              _zz_fp32_add_r_5 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_10) begin
                _zz_fp32_add_r_5 = b_fp32_5;
              end else begin
                if(when_Fp16Ops_l534_10) begin
                  _zz_fp32_add_r_5 = a_fp32_5;
                end else begin
                  if(when_Fp16Ops_l579_10) begin
                    _zz_fp32_add_r_5 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_10) begin
                      _zz_fp32_add_r_5 = {{_zz_when_Fp16Ops_l571_43,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_10) begin
                        _zz_fp32_add_r_5 = {_zz_when_Fp16Ops_l571_43,31'h0};
                      end else begin
                        _zz_fp32_add_r_5 = {{_zz_when_Fp16Ops_l571_43,_zz__zz_fp32_add_r_5},_zz_fp32_add_r_5_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l521_10 = (_zz_when_Fp16Ops_l521_20 != _zz_when_Fp16Ops_l521_21);
  assign _zz_when_Fp16Ops_l571_40 = {1'b1,a_fp32_5[22 : 0]};
  assign _zz_when_Fp16Ops_l571_41 = {1'b1,b_fp32_5[22 : 0]};
  assign _zz_when_Fp16Ops_l571_42 = ((_zz_when_Fp16Ops_l560_40 < _zz_when_Fp16Ops_l560_41) || ((_zz_when_Fp16Ops_l560_41 == _zz_when_Fp16Ops_l560_40) && (_zz_when_Fp16Ops_l571_40 < _zz_when_Fp16Ops_l571_41)));
  assign _zz_when_Fp16Ops_l571_43 = (_zz_when_Fp16Ops_l571_42 ? _zz_when_Fp16Ops_l521_21 : _zz_when_Fp16Ops_l521_20);
  assign _zz_when_Fp16Ops_l560_42 = (_zz_when_Fp16Ops_l571_42 ? _zz_when_Fp16Ops_l560_41 : _zz_when_Fp16Ops_l560_40);
  assign _zz_when_Fp16Ops_l560_43 = (_zz_when_Fp16Ops_l560_42 - (_zz_when_Fp16Ops_l571_42 ? _zz_when_Fp16Ops_l560_40 : _zz_when_Fp16Ops_l560_41));
  assign _zz_when_Fp16Ops_l579_30 = {(_zz_when_Fp16Ops_l571_42 ? _zz_when_Fp16Ops_l571_41 : _zz_when_Fp16Ops_l571_40),2'b00};
  assign when_Fp16Ops_l560_10 = (8'h1a <= _zz_when_Fp16Ops_l560_43);
  always @(*) begin
    if(when_Fp16Ops_l560_10) begin
      _zz_when_Fp16Ops_l579_31 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_31 = ({(_zz_when_Fp16Ops_l571_42 ? _zz_when_Fp16Ops_l571_40 : _zz_when_Fp16Ops_l571_41),2'b00} >>> _zz_when_Fp16Ops_l560_43);
    end
  end

  assign when_Fp16Ops_l571_10 = (_zz_when_Fp16Ops_l571_43 != (_zz_when_Fp16Ops_l571_42 ? _zz_when_Fp16Ops_l521_20 : _zz_when_Fp16Ops_l521_21));
  always @(*) begin
    if(when_Fp16Ops_l571_10) begin
      _zz_when_Fp16Ops_l579_32 = (_zz__zz_when_Fp16Ops_l579_32 - _zz__zz_when_Fp16Ops_l579_32_1);
    end else begin
      _zz_when_Fp16Ops_l579_32 = (_zz__zz_when_Fp16Ops_l579_32_2 + _zz__zz_when_Fp16Ops_l579_32_3);
    end
  end

  assign when_Fp16Ops_l579_10 = (_zz_when_Fp16Ops_l579_32 == 27'h0);
  assign _zz_when_Fp16Ops_l609_110 = {21'd0, _zz_when_Fp16Ops_l579_32};
  assign _zz_when_Fp16Ops_l609_111 = _zz_when_Fp16Ops_l609_110[47 : 16];
  assign _zz_when_Fp16Ops_l609_112 = _zz_when_Fp16Ops_l609_111[31 : 16];
  assign _zz_when_Fp16Ops_l609_113 = (_zz_when_Fp16Ops_l609_112 == 16'h0);
  assign _zz_when_Fp16Ops_l331_130 = (_zz_when_Fp16Ops_l609_113 ? _zz_when_Fp16Ops_l609_111[15 : 0] : _zz_when_Fp16Ops_l609_112);
  assign _zz_when_Fp16Ops_l331_131 = _zz_when_Fp16Ops_l331_130[15 : 8];
  assign _zz_when_Fp16Ops_l331_132 = (_zz_when_Fp16Ops_l331_131 == 8'h0);
  assign _zz_when_Fp16Ops_l331_133 = (_zz_when_Fp16Ops_l331_132 ? _zz_when_Fp16Ops_l331_130[7 : 0] : _zz_when_Fp16Ops_l331_131);
  assign _zz_when_Fp16Ops_l331_134 = _zz_when_Fp16Ops_l331_133[7 : 4];
  assign _zz_when_Fp16Ops_l331_135 = (_zz_when_Fp16Ops_l331_134 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_136 = (_zz_when_Fp16Ops_l331_135 ? _zz_when_Fp16Ops_l331_133[3 : 0] : _zz_when_Fp16Ops_l331_134);
  assign when_Fp16Ops_l331_20 = _zz_when_Fp16Ops_l331_136[3];
  always @(*) begin
    if(when_Fp16Ops_l331_20) begin
      _zz_when_Fp16Ops_l609_114 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_20) begin
        _zz_when_Fp16Ops_l609_114 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_20) begin
          _zz_when_Fp16Ops_l609_114 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_20) begin
            _zz_when_Fp16Ops_l609_114 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_114 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_20 = _zz_when_Fp16Ops_l331_136[2];
  assign when_Fp16Ops_l335_20 = _zz_when_Fp16Ops_l331_136[1];
  assign when_Fp16Ops_l337_20 = _zz_when_Fp16Ops_l331_136[0];
  assign _zz_when_Fp16Ops_l609_115 = (_zz_when_Fp16Ops_l331_135 ? _zz__zz_when_Fp16Ops_l609_115 : _zz__zz_when_Fp16Ops_l609_115_2);
  assign _zz_when_Fp16Ops_l609_116 = (_zz_when_Fp16Ops_l331_132 ? _zz__zz_when_Fp16Ops_l609_116 : _zz__zz_when_Fp16Ops_l609_116_2);
  assign _zz_when_Fp16Ops_l331_137 = _zz_when_Fp16Ops_l609_110[15 : 0];
  assign _zz_when_Fp16Ops_l331_138 = _zz_when_Fp16Ops_l331_137[15 : 8];
  assign _zz_when_Fp16Ops_l609_117 = (_zz_when_Fp16Ops_l331_138 == 8'h0);
  assign _zz_when_Fp16Ops_l331_139 = (_zz_when_Fp16Ops_l609_117 ? _zz_when_Fp16Ops_l331_137[7 : 0] : _zz_when_Fp16Ops_l331_138);
  assign _zz_when_Fp16Ops_l331_140 = _zz_when_Fp16Ops_l331_139[7 : 4];
  assign _zz_when_Fp16Ops_l331_141 = (_zz_when_Fp16Ops_l331_140 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_142 = (_zz_when_Fp16Ops_l331_141 ? _zz_when_Fp16Ops_l331_139[3 : 0] : _zz_when_Fp16Ops_l331_140);
  assign when_Fp16Ops_l331_21 = _zz_when_Fp16Ops_l331_142[3];
  always @(*) begin
    if(when_Fp16Ops_l331_21) begin
      _zz_when_Fp16Ops_l609_118 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_21) begin
        _zz_when_Fp16Ops_l609_118 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_21) begin
          _zz_when_Fp16Ops_l609_118 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_21) begin
            _zz_when_Fp16Ops_l609_118 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_118 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_21 = _zz_when_Fp16Ops_l331_142[2];
  assign when_Fp16Ops_l335_21 = _zz_when_Fp16Ops_l331_142[1];
  assign when_Fp16Ops_l337_21 = _zz_when_Fp16Ops_l331_142[0];
  assign _zz_when_Fp16Ops_l609_119 = (_zz_when_Fp16Ops_l331_141 ? _zz__zz_when_Fp16Ops_l609_119 : _zz__zz_when_Fp16Ops_l609_119_2);
  assign _zz_when_Fp16Ops_l609_120 = (6'h2f - ((_zz_when_Fp16Ops_l609_111 == 32'h0) ? _zz__zz_when_Fp16Ops_l609_120 : (_zz_when_Fp16Ops_l609_113 ? _zz__zz_when_Fp16Ops_l609_120_6 : _zz__zz_when_Fp16Ops_l609_120_8)));
  assign when_Fp16Ops_l609_10 = (6'h19 < _zz_when_Fp16Ops_l609_120);
  always @(*) begin
    if(when_Fp16Ops_l609_10) begin
      _zz_when_Fp16Ops_l626_20 = (_zz_when_Fp16Ops_l579_32 >>> _zz__zz_when_Fp16Ops_l626_20);
    end else begin
      if(when_Fp16Ops_l611_10) begin
        _zz_when_Fp16Ops_l626_20 = (_zz_when_Fp16Ops_l579_32 <<< _zz__zz_when_Fp16Ops_l626_20_2);
      end else begin
        _zz_when_Fp16Ops_l626_20 = _zz_when_Fp16Ops_l579_32;
      end
    end
  end

  assign when_Fp16Ops_l611_10 = (_zz_when_Fp16Ops_l609_120 < 6'h19);
  assign _zz_when_Fp16Ops_l626_21 = (_zz__zz_when_Fp16Ops_l626_21 + _zz__zz_when_Fp16Ops_l626_21_2);
  assign when_Fp16Ops_l626_10 = _zz_when_Fp16Ops_l626_21[23];
  assign _zz_when_Fp16Ops_l632_10 = ($signed(_zz__zz_when_Fp16Ops_l632_10) + $signed(_zz__zz_when_Fp16Ops_l632_10_6));
  always @(*) begin
    if(when_Fp16Ops_l626_10) begin
      _zz_fp32_add_r_5_1 = 23'h0;
    end else begin
      _zz_fp32_add_r_5_1 = _zz_when_Fp16Ops_l626_21[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_10 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_10));
  assign when_Fp16Ops_l634_10 = ($signed(_zz_when_Fp16Ops_l632_10) <= $signed(10'h0));
  assign when_Fp16Ops_l520_10 = (when_Fp16Ops_l526_10 && when_Fp16Ops_l528_10);
  assign when_Fp16Ops_l530_10 = (when_Fp16Ops_l532_10 && when_Fp16Ops_l534_10);
  assign fp32_add_r_5 = _zz_fp32_add_r_5;
  assign _zz_when_Fp16Ops_l534_5 = {(! b_fp32_5[31]),b_fp32_5[30 : 0]};
  assign _zz_when_Fp16Ops_l521_22 = a_fp32_5[31];
  assign _zz_when_Fp16Ops_l521_23 = _zz_when_Fp16Ops_l534_5[31];
  assign _zz_when_Fp16Ops_l560_44 = a_fp32_5[30 : 23];
  assign _zz_when_Fp16Ops_l560_45 = _zz_when_Fp16Ops_l534_5[30 : 23];
  assign when_Fp16Ops_l532_11 = (a_fp32_5[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_11 = (_zz_when_Fp16Ops_l534_5[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_11 = ((a_fp32_5[30 : 23] == 8'hff) && (a_fp32_5[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_11 = ((_zz_when_Fp16Ops_l534_5[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_5[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_11 = (((a_fp32_5[30 : 23] == 8'hff) && (a_fp32_5[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l534_5[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_5[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_11) begin
      _zz_fp32_sub_r_5 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_11) begin
        if(when_Fp16Ops_l521_11) begin
          _zz_fp32_sub_r_5 = 32'h7fc00000;
        end else begin
          _zz_fp32_sub_r_5 = a_fp32_5;
        end
      end else begin
        if(when_Fp16Ops_l526_11) begin
          _zz_fp32_sub_r_5 = a_fp32_5;
        end else begin
          if(when_Fp16Ops_l528_11) begin
            _zz_fp32_sub_r_5 = _zz_when_Fp16Ops_l534_5;
          end else begin
            if(when_Fp16Ops_l530_11) begin
              _zz_fp32_sub_r_5 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_11) begin
                _zz_fp32_sub_r_5 = _zz_when_Fp16Ops_l534_5;
              end else begin
                if(when_Fp16Ops_l534_11) begin
                  _zz_fp32_sub_r_5 = a_fp32_5;
                end else begin
                  if(when_Fp16Ops_l579_11) begin
                    _zz_fp32_sub_r_5 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_11) begin
                      _zz_fp32_sub_r_5 = {{_zz_when_Fp16Ops_l571_47,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_11) begin
                        _zz_fp32_sub_r_5 = {_zz_when_Fp16Ops_l571_47,31'h0};
                      end else begin
                        _zz_fp32_sub_r_5 = {{_zz_when_Fp16Ops_l571_47,_zz__zz_fp32_sub_r_5},_zz_fp32_sub_r_5_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l521_11 = (_zz_when_Fp16Ops_l521_22 != _zz_when_Fp16Ops_l521_23);
  assign _zz_when_Fp16Ops_l571_44 = {1'b1,a_fp32_5[22 : 0]};
  assign _zz_when_Fp16Ops_l571_45 = {1'b1,_zz_when_Fp16Ops_l534_5[22 : 0]};
  assign _zz_when_Fp16Ops_l571_46 = ((_zz_when_Fp16Ops_l560_44 < _zz_when_Fp16Ops_l560_45) || ((_zz_when_Fp16Ops_l560_45 == _zz_when_Fp16Ops_l560_44) && (_zz_when_Fp16Ops_l571_44 < _zz_when_Fp16Ops_l571_45)));
  assign _zz_when_Fp16Ops_l571_47 = (_zz_when_Fp16Ops_l571_46 ? _zz_when_Fp16Ops_l521_23 : _zz_when_Fp16Ops_l521_22);
  assign _zz_when_Fp16Ops_l560_46 = (_zz_when_Fp16Ops_l571_46 ? _zz_when_Fp16Ops_l560_45 : _zz_when_Fp16Ops_l560_44);
  assign _zz_when_Fp16Ops_l560_47 = (_zz_when_Fp16Ops_l560_46 - (_zz_when_Fp16Ops_l571_46 ? _zz_when_Fp16Ops_l560_44 : _zz_when_Fp16Ops_l560_45));
  assign _zz_when_Fp16Ops_l579_33 = {(_zz_when_Fp16Ops_l571_46 ? _zz_when_Fp16Ops_l571_45 : _zz_when_Fp16Ops_l571_44),2'b00};
  assign when_Fp16Ops_l560_11 = (8'h1a <= _zz_when_Fp16Ops_l560_47);
  always @(*) begin
    if(when_Fp16Ops_l560_11) begin
      _zz_when_Fp16Ops_l579_34 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_34 = ({(_zz_when_Fp16Ops_l571_46 ? _zz_when_Fp16Ops_l571_44 : _zz_when_Fp16Ops_l571_45),2'b00} >>> _zz_when_Fp16Ops_l560_47);
    end
  end

  assign when_Fp16Ops_l571_11 = (_zz_when_Fp16Ops_l571_47 != (_zz_when_Fp16Ops_l571_46 ? _zz_when_Fp16Ops_l521_22 : _zz_when_Fp16Ops_l521_23));
  always @(*) begin
    if(when_Fp16Ops_l571_11) begin
      _zz_when_Fp16Ops_l579_35 = (_zz__zz_when_Fp16Ops_l579_35 - _zz__zz_when_Fp16Ops_l579_35_1);
    end else begin
      _zz_when_Fp16Ops_l579_35 = (_zz__zz_when_Fp16Ops_l579_35_2 + _zz__zz_when_Fp16Ops_l579_35_3);
    end
  end

  assign when_Fp16Ops_l579_11 = (_zz_when_Fp16Ops_l579_35 == 27'h0);
  assign _zz_when_Fp16Ops_l609_121 = {21'd0, _zz_when_Fp16Ops_l579_35};
  assign _zz_when_Fp16Ops_l609_122 = _zz_when_Fp16Ops_l609_121[47 : 16];
  assign _zz_when_Fp16Ops_l609_123 = _zz_when_Fp16Ops_l609_122[31 : 16];
  assign _zz_when_Fp16Ops_l609_124 = (_zz_when_Fp16Ops_l609_123 == 16'h0);
  assign _zz_when_Fp16Ops_l331_143 = (_zz_when_Fp16Ops_l609_124 ? _zz_when_Fp16Ops_l609_122[15 : 0] : _zz_when_Fp16Ops_l609_123);
  assign _zz_when_Fp16Ops_l331_144 = _zz_when_Fp16Ops_l331_143[15 : 8];
  assign _zz_when_Fp16Ops_l331_145 = (_zz_when_Fp16Ops_l331_144 == 8'h0);
  assign _zz_when_Fp16Ops_l331_146 = (_zz_when_Fp16Ops_l331_145 ? _zz_when_Fp16Ops_l331_143[7 : 0] : _zz_when_Fp16Ops_l331_144);
  assign _zz_when_Fp16Ops_l331_147 = _zz_when_Fp16Ops_l331_146[7 : 4];
  assign _zz_when_Fp16Ops_l331_148 = (_zz_when_Fp16Ops_l331_147 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_149 = (_zz_when_Fp16Ops_l331_148 ? _zz_when_Fp16Ops_l331_146[3 : 0] : _zz_when_Fp16Ops_l331_147);
  assign when_Fp16Ops_l331_22 = _zz_when_Fp16Ops_l331_149[3];
  always @(*) begin
    if(when_Fp16Ops_l331_22) begin
      _zz_when_Fp16Ops_l609_125 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_22) begin
        _zz_when_Fp16Ops_l609_125 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_22) begin
          _zz_when_Fp16Ops_l609_125 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_22) begin
            _zz_when_Fp16Ops_l609_125 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_125 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_22 = _zz_when_Fp16Ops_l331_149[2];
  assign when_Fp16Ops_l335_22 = _zz_when_Fp16Ops_l331_149[1];
  assign when_Fp16Ops_l337_22 = _zz_when_Fp16Ops_l331_149[0];
  assign _zz_when_Fp16Ops_l609_126 = (_zz_when_Fp16Ops_l331_148 ? _zz__zz_when_Fp16Ops_l609_126 : _zz__zz_when_Fp16Ops_l609_126_2);
  assign _zz_when_Fp16Ops_l609_127 = (_zz_when_Fp16Ops_l331_145 ? _zz__zz_when_Fp16Ops_l609_127 : _zz__zz_when_Fp16Ops_l609_127_2);
  assign _zz_when_Fp16Ops_l331_150 = _zz_when_Fp16Ops_l609_121[15 : 0];
  assign _zz_when_Fp16Ops_l331_151 = _zz_when_Fp16Ops_l331_150[15 : 8];
  assign _zz_when_Fp16Ops_l609_128 = (_zz_when_Fp16Ops_l331_151 == 8'h0);
  assign _zz_when_Fp16Ops_l331_152 = (_zz_when_Fp16Ops_l609_128 ? _zz_when_Fp16Ops_l331_150[7 : 0] : _zz_when_Fp16Ops_l331_151);
  assign _zz_when_Fp16Ops_l331_153 = _zz_when_Fp16Ops_l331_152[7 : 4];
  assign _zz_when_Fp16Ops_l331_154 = (_zz_when_Fp16Ops_l331_153 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_155 = (_zz_when_Fp16Ops_l331_154 ? _zz_when_Fp16Ops_l331_152[3 : 0] : _zz_when_Fp16Ops_l331_153);
  assign when_Fp16Ops_l331_23 = _zz_when_Fp16Ops_l331_155[3];
  always @(*) begin
    if(when_Fp16Ops_l331_23) begin
      _zz_when_Fp16Ops_l609_129 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_23) begin
        _zz_when_Fp16Ops_l609_129 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_23) begin
          _zz_when_Fp16Ops_l609_129 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_23) begin
            _zz_when_Fp16Ops_l609_129 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_129 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_23 = _zz_when_Fp16Ops_l331_155[2];
  assign when_Fp16Ops_l335_23 = _zz_when_Fp16Ops_l331_155[1];
  assign when_Fp16Ops_l337_23 = _zz_when_Fp16Ops_l331_155[0];
  assign _zz_when_Fp16Ops_l609_130 = (_zz_when_Fp16Ops_l331_154 ? _zz__zz_when_Fp16Ops_l609_130 : _zz__zz_when_Fp16Ops_l609_130_2);
  assign _zz_when_Fp16Ops_l609_131 = (6'h2f - ((_zz_when_Fp16Ops_l609_122 == 32'h0) ? _zz__zz_when_Fp16Ops_l609_131 : (_zz_when_Fp16Ops_l609_124 ? _zz__zz_when_Fp16Ops_l609_131_6 : _zz__zz_when_Fp16Ops_l609_131_8)));
  assign when_Fp16Ops_l609_11 = (6'h19 < _zz_when_Fp16Ops_l609_131);
  always @(*) begin
    if(when_Fp16Ops_l609_11) begin
      _zz_when_Fp16Ops_l626_22 = (_zz_when_Fp16Ops_l579_35 >>> _zz__zz_when_Fp16Ops_l626_22);
    end else begin
      if(when_Fp16Ops_l611_11) begin
        _zz_when_Fp16Ops_l626_22 = (_zz_when_Fp16Ops_l579_35 <<< _zz__zz_when_Fp16Ops_l626_22_2);
      end else begin
        _zz_when_Fp16Ops_l626_22 = _zz_when_Fp16Ops_l579_35;
      end
    end
  end

  assign when_Fp16Ops_l611_11 = (_zz_when_Fp16Ops_l609_131 < 6'h19);
  assign _zz_when_Fp16Ops_l626_23 = (_zz__zz_when_Fp16Ops_l626_23 + _zz__zz_when_Fp16Ops_l626_23_2);
  assign when_Fp16Ops_l626_11 = _zz_when_Fp16Ops_l626_23[23];
  assign _zz_when_Fp16Ops_l632_11 = ($signed(_zz__zz_when_Fp16Ops_l632_11) + $signed(_zz__zz_when_Fp16Ops_l632_11_6));
  always @(*) begin
    if(when_Fp16Ops_l626_11) begin
      _zz_fp32_sub_r_5_1 = 23'h0;
    end else begin
      _zz_fp32_sub_r_5_1 = _zz_when_Fp16Ops_l626_23[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_11 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_11));
  assign when_Fp16Ops_l634_11 = ($signed(_zz_when_Fp16Ops_l632_11) <= $signed(10'h0));
  assign when_Fp16Ops_l520_11 = (when_Fp16Ops_l526_11 && when_Fp16Ops_l528_11);
  assign when_Fp16Ops_l530_11 = (when_Fp16Ops_l532_11 && when_Fp16Ops_l534_11);
  assign fp32_sub_r_5 = _zz_fp32_sub_r_5;
  assign _zz_fp32_mul_r_5_1 = (a_fp32_5[31] ^ b_fp32_5[31]);
  assign when_Fp16Ops_l741_10 = (((a_fp32_5[30 : 23] == 8'hff) && (a_fp32_5[22 : 0] != 23'h0)) || ((b_fp32_5[30 : 23] == 8'hff) && (b_fp32_5[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l741_10) begin
      _zz_fp32_mul_r_5 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l743_10) begin
        _zz_fp32_mul_r_5 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l745_10) begin
          _zz_fp32_mul_r_5 = {{_zz_fp32_mul_r_5_1,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l747_10) begin
            _zz_fp32_mul_r_5 = {_zz_fp32_mul_r_5_1,31'h0};
          end else begin
            if(when_Fp16Ops_l779_10) begin
              _zz_fp32_mul_r_5 = {{_zz_fp32_mul_r_5_1,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l781_10) begin
                _zz_fp32_mul_r_5 = {_zz_fp32_mul_r_5_1,31'h0};
              end else begin
                _zz_fp32_mul_r_5 = {{_zz_fp32_mul_r_5_1,_zz__zz_fp32_mul_r_5},_zz_fp32_mul_r_5_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l763_10 = ({1'b1,a_fp32_5[22 : 0]} * {1'b1,b_fp32_5[22 : 0]});
  assign when_Fp16Ops_l763_10 = _zz_when_Fp16Ops_l763_10[47];
  always @(*) begin
    if(when_Fp16Ops_l763_10) begin
      _zz_when_Fp16Ops_l776_30 = _zz_when_Fp16Ops_l763_10[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l776_30 = _zz_when_Fp16Ops_l763_10[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l763_10) begin
      _zz_when_Fp16Ops_l776_31 = _zz_when_Fp16Ops_l763_10[23];
    end else begin
      _zz_when_Fp16Ops_l776_31 = _zz_when_Fp16Ops_l763_10[22];
    end
  end

  assign _zz_when_Fp16Ops_l776_32 = (_zz__zz_when_Fp16Ops_l776_32 + _zz__zz_when_Fp16Ops_l776_32_1);
  assign when_Fp16Ops_l776_10 = _zz_when_Fp16Ops_l776_32[23];
  assign _zz_when_Fp16Ops_l779_10 = ($signed(_zz__zz_when_Fp16Ops_l779_10_1) + $signed(_zz__zz_when_Fp16Ops_l779_10_13));
  always @(*) begin
    if(when_Fp16Ops_l776_10) begin
      _zz_fp32_mul_r_5_2 = 23'h0;
    end else begin
      _zz_fp32_mul_r_5_2 = _zz_when_Fp16Ops_l776_32[22 : 0];
    end
  end

  assign when_Fp16Ops_l779_10 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l779_10));
  assign when_Fp16Ops_l781_10 = ($signed(_zz_when_Fp16Ops_l779_10) <= $signed(10'h0));
  assign when_Fp16Ops_l743_10 = ((((a_fp32_5[30 : 23] == 8'hff) && (a_fp32_5[22 : 0] == 23'h0)) && (b_fp32_5[30 : 0] == 31'h0)) || ((a_fp32_5[30 : 0] == 31'h0) && ((b_fp32_5[30 : 23] == 8'hff) && (b_fp32_5[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l745_10 = (((a_fp32_5[30 : 23] == 8'hff) && (a_fp32_5[22 : 0] == 23'h0)) || ((b_fp32_5[30 : 23] == 8'hff) && (b_fp32_5[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l747_10 = ((a_fp32_5[30 : 0] == 31'h0) || (b_fp32_5[30 : 0] == 31'h0));
  assign fp32_mul_r_5 = _zz_fp32_mul_r_5;
  assign _zz_when_Fp16Ops_l720_20 = a_fp32_5[31];
  assign _zz_when_Fp16Ops_l720_21 = b_fp32_5[31];
  assign _zz_fp32_max_r_5 = a_fp32_5[30 : 0];
  assign _zz_fp32_max_r_5_1 = b_fp32_5[30 : 0];
  assign _zz_when_Fp16Ops_l718_20 = (a_fp32_5[30 : 0] == 31'h0);
  assign _zz_when_Fp16Ops_l718_21 = (b_fp32_5[30 : 0] == 31'h0);
  assign when_Fp16Ops_l716_10 = (((a_fp32_5[30 : 23] == 8'hff) && (a_fp32_5[22 : 0] != 23'h0)) || ((b_fp32_5[30 : 23] == 8'hff) && (b_fp32_5[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l716_10) begin
      _zz_fp32_max_r_5_2 = 1'b0;
    end else begin
      if(when_Fp16Ops_l718_10) begin
        _zz_fp32_max_r_5_2 = 1'b0;
      end else begin
        if(when_Fp16Ops_l720_10) begin
          _zz_fp32_max_r_5_2 = (! (_zz_when_Fp16Ops_l718_20 && _zz_when_Fp16Ops_l718_21));
        end else begin
          if(when_Fp16Ops_l723_10) begin
            _zz_fp32_max_r_5_2 = 1'b0;
          end else begin
            if(when_Fp16Ops_l725_10) begin
              _zz_fp32_max_r_5_2 = (_zz_fp32_max_r_5_1 < _zz_fp32_max_r_5);
            end else begin
              _zz_fp32_max_r_5_2 = (_zz_fp32_max_r_5 < _zz_fp32_max_r_5_1);
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l718_10 = (_zz_when_Fp16Ops_l718_20 && _zz_when_Fp16Ops_l718_21);
  assign when_Fp16Ops_l720_10 = ((! _zz_when_Fp16Ops_l720_20) && _zz_when_Fp16Ops_l720_21);
  assign when_Fp16Ops_l723_10 = (_zz_when_Fp16Ops_l720_20 && (! _zz_when_Fp16Ops_l720_21));
  assign when_Fp16Ops_l725_10 = (! _zz_when_Fp16Ops_l720_20);
  assign fp32_max_r_5 = (_zz_fp32_max_r_5_2 ? a_fp32_5 : b_fp32_5);
  assign _zz_when_Fp16Ops_l720_22 = b_fp32_5[31];
  assign _zz_when_Fp16Ops_l720_23 = a_fp32_5[31];
  assign _zz_fp32_min_r_5 = b_fp32_5[30 : 0];
  assign _zz_fp32_min_r_5_1 = a_fp32_5[30 : 0];
  assign _zz_when_Fp16Ops_l718_22 = (b_fp32_5[30 : 0] == 31'h0);
  assign _zz_when_Fp16Ops_l718_23 = (a_fp32_5[30 : 0] == 31'h0);
  assign when_Fp16Ops_l716_11 = (((b_fp32_5[30 : 23] == 8'hff) && (b_fp32_5[22 : 0] != 23'h0)) || ((a_fp32_5[30 : 23] == 8'hff) && (a_fp32_5[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l716_11) begin
      _zz_fp32_min_r_5_2 = 1'b0;
    end else begin
      if(when_Fp16Ops_l718_11) begin
        _zz_fp32_min_r_5_2 = 1'b0;
      end else begin
        if(when_Fp16Ops_l720_11) begin
          _zz_fp32_min_r_5_2 = (! (_zz_when_Fp16Ops_l718_22 && _zz_when_Fp16Ops_l718_23));
        end else begin
          if(when_Fp16Ops_l723_11) begin
            _zz_fp32_min_r_5_2 = 1'b0;
          end else begin
            if(when_Fp16Ops_l725_11) begin
              _zz_fp32_min_r_5_2 = (_zz_fp32_min_r_5_1 < _zz_fp32_min_r_5);
            end else begin
              _zz_fp32_min_r_5_2 = (_zz_fp32_min_r_5 < _zz_fp32_min_r_5_1);
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l718_11 = (_zz_when_Fp16Ops_l718_22 && _zz_when_Fp16Ops_l718_23);
  assign when_Fp16Ops_l720_11 = ((! _zz_when_Fp16Ops_l720_22) && _zz_when_Fp16Ops_l720_23);
  assign when_Fp16Ops_l723_11 = (_zz_when_Fp16Ops_l720_22 && (! _zz_when_Fp16Ops_l720_23));
  assign when_Fp16Ops_l725_11 = (! _zz_when_Fp16Ops_l720_22);
  assign fp32_min_r_5 = (_zz_fp32_min_r_5_2 ? a_fp32_5 : b_fp32_5);
  assign _zz_fp32_scale_r_5_1 = (a_fp32_5[31] ^ b_fp32_0[31]);
  assign when_Fp16Ops_l741_11 = (((a_fp32_5[30 : 23] == 8'hff) && (a_fp32_5[22 : 0] != 23'h0)) || ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l741_11) begin
      _zz_fp32_scale_r_5 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l743_11) begin
        _zz_fp32_scale_r_5 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l745_11) begin
          _zz_fp32_scale_r_5 = {{_zz_fp32_scale_r_5_1,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l747_11) begin
            _zz_fp32_scale_r_5 = {_zz_fp32_scale_r_5_1,31'h0};
          end else begin
            if(when_Fp16Ops_l779_11) begin
              _zz_fp32_scale_r_5 = {{_zz_fp32_scale_r_5_1,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l781_11) begin
                _zz_fp32_scale_r_5 = {_zz_fp32_scale_r_5_1,31'h0};
              end else begin
                _zz_fp32_scale_r_5 = {{_zz_fp32_scale_r_5_1,_zz__zz_fp32_scale_r_5},_zz_fp32_scale_r_5_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l763_11 = ({1'b1,a_fp32_5[22 : 0]} * {1'b1,b_fp32_0[22 : 0]});
  assign when_Fp16Ops_l763_11 = _zz_when_Fp16Ops_l763_11[47];
  always @(*) begin
    if(when_Fp16Ops_l763_11) begin
      _zz_when_Fp16Ops_l776_33 = _zz_when_Fp16Ops_l763_11[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l776_33 = _zz_when_Fp16Ops_l763_11[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l763_11) begin
      _zz_when_Fp16Ops_l776_34 = _zz_when_Fp16Ops_l763_11[23];
    end else begin
      _zz_when_Fp16Ops_l776_34 = _zz_when_Fp16Ops_l763_11[22];
    end
  end

  assign _zz_when_Fp16Ops_l776_35 = (_zz__zz_when_Fp16Ops_l776_35 + _zz__zz_when_Fp16Ops_l776_35_1);
  assign when_Fp16Ops_l776_11 = _zz_when_Fp16Ops_l776_35[23];
  assign _zz_when_Fp16Ops_l779_11 = ($signed(_zz__zz_when_Fp16Ops_l779_11_1) + $signed(_zz__zz_when_Fp16Ops_l779_11_13));
  always @(*) begin
    if(when_Fp16Ops_l776_11) begin
      _zz_fp32_scale_r_5_2 = 23'h0;
    end else begin
      _zz_fp32_scale_r_5_2 = _zz_when_Fp16Ops_l776_35[22 : 0];
    end
  end

  assign when_Fp16Ops_l779_11 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l779_11));
  assign when_Fp16Ops_l781_11 = ($signed(_zz_when_Fp16Ops_l779_11) <= $signed(10'h0));
  assign when_Fp16Ops_l743_11 = ((((a_fp32_5[30 : 23] == 8'hff) && (a_fp32_5[22 : 0] == 23'h0)) && (b_fp32_0[30 : 0] == 31'h0)) || ((a_fp32_5[30 : 0] == 31'h0) && ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l745_11 = (((a_fp32_5[30 : 23] == 8'hff) && (a_fp32_5[22 : 0] == 23'h0)) || ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l747_11 = ((a_fp32_5[30 : 0] == 31'h0) || (b_fp32_0[30 : 0] == 31'h0));
  assign fp32_scale_r_5 = _zz_fp32_scale_r_5;
  assign _zz_when_Fp16Ops_l521_24 = a_fp32_6[31];
  assign _zz_when_Fp16Ops_l521_25 = b_fp32_6[31];
  assign _zz_when_Fp16Ops_l560_48 = a_fp32_6[30 : 23];
  assign _zz_when_Fp16Ops_l560_49 = b_fp32_6[30 : 23];
  assign when_Fp16Ops_l532_12 = (a_fp32_6[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_12 = (b_fp32_6[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_12 = ((a_fp32_6[30 : 23] == 8'hff) && (a_fp32_6[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_12 = ((b_fp32_6[30 : 23] == 8'hff) && (b_fp32_6[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_12 = (((a_fp32_6[30 : 23] == 8'hff) && (a_fp32_6[22 : 0] != 23'h0)) || ((b_fp32_6[30 : 23] == 8'hff) && (b_fp32_6[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_12) begin
      _zz_fp32_add_r_6 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_12) begin
        if(when_Fp16Ops_l521_12) begin
          _zz_fp32_add_r_6 = 32'h7fc00000;
        end else begin
          _zz_fp32_add_r_6 = a_fp32_6;
        end
      end else begin
        if(when_Fp16Ops_l526_12) begin
          _zz_fp32_add_r_6 = a_fp32_6;
        end else begin
          if(when_Fp16Ops_l528_12) begin
            _zz_fp32_add_r_6 = b_fp32_6;
          end else begin
            if(when_Fp16Ops_l530_12) begin
              _zz_fp32_add_r_6 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_12) begin
                _zz_fp32_add_r_6 = b_fp32_6;
              end else begin
                if(when_Fp16Ops_l534_12) begin
                  _zz_fp32_add_r_6 = a_fp32_6;
                end else begin
                  if(when_Fp16Ops_l579_12) begin
                    _zz_fp32_add_r_6 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_12) begin
                      _zz_fp32_add_r_6 = {{_zz_when_Fp16Ops_l571_51,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_12) begin
                        _zz_fp32_add_r_6 = {_zz_when_Fp16Ops_l571_51,31'h0};
                      end else begin
                        _zz_fp32_add_r_6 = {{_zz_when_Fp16Ops_l571_51,_zz__zz_fp32_add_r_6},_zz_fp32_add_r_6_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l521_12 = (_zz_when_Fp16Ops_l521_24 != _zz_when_Fp16Ops_l521_25);
  assign _zz_when_Fp16Ops_l571_48 = {1'b1,a_fp32_6[22 : 0]};
  assign _zz_when_Fp16Ops_l571_49 = {1'b1,b_fp32_6[22 : 0]};
  assign _zz_when_Fp16Ops_l571_50 = ((_zz_when_Fp16Ops_l560_48 < _zz_when_Fp16Ops_l560_49) || ((_zz_when_Fp16Ops_l560_49 == _zz_when_Fp16Ops_l560_48) && (_zz_when_Fp16Ops_l571_48 < _zz_when_Fp16Ops_l571_49)));
  assign _zz_when_Fp16Ops_l571_51 = (_zz_when_Fp16Ops_l571_50 ? _zz_when_Fp16Ops_l521_25 : _zz_when_Fp16Ops_l521_24);
  assign _zz_when_Fp16Ops_l560_50 = (_zz_when_Fp16Ops_l571_50 ? _zz_when_Fp16Ops_l560_49 : _zz_when_Fp16Ops_l560_48);
  assign _zz_when_Fp16Ops_l560_51 = (_zz_when_Fp16Ops_l560_50 - (_zz_when_Fp16Ops_l571_50 ? _zz_when_Fp16Ops_l560_48 : _zz_when_Fp16Ops_l560_49));
  assign _zz_when_Fp16Ops_l579_36 = {(_zz_when_Fp16Ops_l571_50 ? _zz_when_Fp16Ops_l571_49 : _zz_when_Fp16Ops_l571_48),2'b00};
  assign when_Fp16Ops_l560_12 = (8'h1a <= _zz_when_Fp16Ops_l560_51);
  always @(*) begin
    if(when_Fp16Ops_l560_12) begin
      _zz_when_Fp16Ops_l579_37 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_37 = ({(_zz_when_Fp16Ops_l571_50 ? _zz_when_Fp16Ops_l571_48 : _zz_when_Fp16Ops_l571_49),2'b00} >>> _zz_when_Fp16Ops_l560_51);
    end
  end

  assign when_Fp16Ops_l571_12 = (_zz_when_Fp16Ops_l571_51 != (_zz_when_Fp16Ops_l571_50 ? _zz_when_Fp16Ops_l521_24 : _zz_when_Fp16Ops_l521_25));
  always @(*) begin
    if(when_Fp16Ops_l571_12) begin
      _zz_when_Fp16Ops_l579_38 = (_zz__zz_when_Fp16Ops_l579_38 - _zz__zz_when_Fp16Ops_l579_38_1);
    end else begin
      _zz_when_Fp16Ops_l579_38 = (_zz__zz_when_Fp16Ops_l579_38_2 + _zz__zz_when_Fp16Ops_l579_38_3);
    end
  end

  assign when_Fp16Ops_l579_12 = (_zz_when_Fp16Ops_l579_38 == 27'h0);
  assign _zz_when_Fp16Ops_l609_132 = {21'd0, _zz_when_Fp16Ops_l579_38};
  assign _zz_when_Fp16Ops_l609_133 = _zz_when_Fp16Ops_l609_132[47 : 16];
  assign _zz_when_Fp16Ops_l609_134 = _zz_when_Fp16Ops_l609_133[31 : 16];
  assign _zz_when_Fp16Ops_l609_135 = (_zz_when_Fp16Ops_l609_134 == 16'h0);
  assign _zz_when_Fp16Ops_l331_156 = (_zz_when_Fp16Ops_l609_135 ? _zz_when_Fp16Ops_l609_133[15 : 0] : _zz_when_Fp16Ops_l609_134);
  assign _zz_when_Fp16Ops_l331_157 = _zz_when_Fp16Ops_l331_156[15 : 8];
  assign _zz_when_Fp16Ops_l331_158 = (_zz_when_Fp16Ops_l331_157 == 8'h0);
  assign _zz_when_Fp16Ops_l331_159 = (_zz_when_Fp16Ops_l331_158 ? _zz_when_Fp16Ops_l331_156[7 : 0] : _zz_when_Fp16Ops_l331_157);
  assign _zz_when_Fp16Ops_l331_160 = _zz_when_Fp16Ops_l331_159[7 : 4];
  assign _zz_when_Fp16Ops_l331_161 = (_zz_when_Fp16Ops_l331_160 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_162 = (_zz_when_Fp16Ops_l331_161 ? _zz_when_Fp16Ops_l331_159[3 : 0] : _zz_when_Fp16Ops_l331_160);
  assign when_Fp16Ops_l331_24 = _zz_when_Fp16Ops_l331_162[3];
  always @(*) begin
    if(when_Fp16Ops_l331_24) begin
      _zz_when_Fp16Ops_l609_136 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_24) begin
        _zz_when_Fp16Ops_l609_136 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_24) begin
          _zz_when_Fp16Ops_l609_136 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_24) begin
            _zz_when_Fp16Ops_l609_136 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_136 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_24 = _zz_when_Fp16Ops_l331_162[2];
  assign when_Fp16Ops_l335_24 = _zz_when_Fp16Ops_l331_162[1];
  assign when_Fp16Ops_l337_24 = _zz_when_Fp16Ops_l331_162[0];
  assign _zz_when_Fp16Ops_l609_137 = (_zz_when_Fp16Ops_l331_161 ? _zz__zz_when_Fp16Ops_l609_137 : _zz__zz_when_Fp16Ops_l609_137_2);
  assign _zz_when_Fp16Ops_l609_138 = (_zz_when_Fp16Ops_l331_158 ? _zz__zz_when_Fp16Ops_l609_138 : _zz__zz_when_Fp16Ops_l609_138_2);
  assign _zz_when_Fp16Ops_l331_163 = _zz_when_Fp16Ops_l609_132[15 : 0];
  assign _zz_when_Fp16Ops_l331_164 = _zz_when_Fp16Ops_l331_163[15 : 8];
  assign _zz_when_Fp16Ops_l609_139 = (_zz_when_Fp16Ops_l331_164 == 8'h0);
  assign _zz_when_Fp16Ops_l331_165 = (_zz_when_Fp16Ops_l609_139 ? _zz_when_Fp16Ops_l331_163[7 : 0] : _zz_when_Fp16Ops_l331_164);
  assign _zz_when_Fp16Ops_l331_166 = _zz_when_Fp16Ops_l331_165[7 : 4];
  assign _zz_when_Fp16Ops_l331_167 = (_zz_when_Fp16Ops_l331_166 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_168 = (_zz_when_Fp16Ops_l331_167 ? _zz_when_Fp16Ops_l331_165[3 : 0] : _zz_when_Fp16Ops_l331_166);
  assign when_Fp16Ops_l331_25 = _zz_when_Fp16Ops_l331_168[3];
  always @(*) begin
    if(when_Fp16Ops_l331_25) begin
      _zz_when_Fp16Ops_l609_140 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_25) begin
        _zz_when_Fp16Ops_l609_140 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_25) begin
          _zz_when_Fp16Ops_l609_140 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_25) begin
            _zz_when_Fp16Ops_l609_140 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_140 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_25 = _zz_when_Fp16Ops_l331_168[2];
  assign when_Fp16Ops_l335_25 = _zz_when_Fp16Ops_l331_168[1];
  assign when_Fp16Ops_l337_25 = _zz_when_Fp16Ops_l331_168[0];
  assign _zz_when_Fp16Ops_l609_141 = (_zz_when_Fp16Ops_l331_167 ? _zz__zz_when_Fp16Ops_l609_141 : _zz__zz_when_Fp16Ops_l609_141_2);
  assign _zz_when_Fp16Ops_l609_142 = (6'h2f - ((_zz_when_Fp16Ops_l609_133 == 32'h0) ? _zz__zz_when_Fp16Ops_l609_142 : (_zz_when_Fp16Ops_l609_135 ? _zz__zz_when_Fp16Ops_l609_142_6 : _zz__zz_when_Fp16Ops_l609_142_8)));
  assign when_Fp16Ops_l609_12 = (6'h19 < _zz_when_Fp16Ops_l609_142);
  always @(*) begin
    if(when_Fp16Ops_l609_12) begin
      _zz_when_Fp16Ops_l626_24 = (_zz_when_Fp16Ops_l579_38 >>> _zz__zz_when_Fp16Ops_l626_24);
    end else begin
      if(when_Fp16Ops_l611_12) begin
        _zz_when_Fp16Ops_l626_24 = (_zz_when_Fp16Ops_l579_38 <<< _zz__zz_when_Fp16Ops_l626_24_2);
      end else begin
        _zz_when_Fp16Ops_l626_24 = _zz_when_Fp16Ops_l579_38;
      end
    end
  end

  assign when_Fp16Ops_l611_12 = (_zz_when_Fp16Ops_l609_142 < 6'h19);
  assign _zz_when_Fp16Ops_l626_25 = (_zz__zz_when_Fp16Ops_l626_25 + _zz__zz_when_Fp16Ops_l626_25_2);
  assign when_Fp16Ops_l626_12 = _zz_when_Fp16Ops_l626_25[23];
  assign _zz_when_Fp16Ops_l632_12 = ($signed(_zz__zz_when_Fp16Ops_l632_12) + $signed(_zz__zz_when_Fp16Ops_l632_12_6));
  always @(*) begin
    if(when_Fp16Ops_l626_12) begin
      _zz_fp32_add_r_6_1 = 23'h0;
    end else begin
      _zz_fp32_add_r_6_1 = _zz_when_Fp16Ops_l626_25[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_12 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_12));
  assign when_Fp16Ops_l634_12 = ($signed(_zz_when_Fp16Ops_l632_12) <= $signed(10'h0));
  assign when_Fp16Ops_l520_12 = (when_Fp16Ops_l526_12 && when_Fp16Ops_l528_12);
  assign when_Fp16Ops_l530_12 = (when_Fp16Ops_l532_12 && when_Fp16Ops_l534_12);
  assign fp32_add_r_6 = _zz_fp32_add_r_6;
  assign _zz_when_Fp16Ops_l534_6 = {(! b_fp32_6[31]),b_fp32_6[30 : 0]};
  assign _zz_when_Fp16Ops_l521_26 = a_fp32_6[31];
  assign _zz_when_Fp16Ops_l521_27 = _zz_when_Fp16Ops_l534_6[31];
  assign _zz_when_Fp16Ops_l560_52 = a_fp32_6[30 : 23];
  assign _zz_when_Fp16Ops_l560_53 = _zz_when_Fp16Ops_l534_6[30 : 23];
  assign when_Fp16Ops_l532_13 = (a_fp32_6[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_13 = (_zz_when_Fp16Ops_l534_6[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_13 = ((a_fp32_6[30 : 23] == 8'hff) && (a_fp32_6[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_13 = ((_zz_when_Fp16Ops_l534_6[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_6[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_13 = (((a_fp32_6[30 : 23] == 8'hff) && (a_fp32_6[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l534_6[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_6[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_13) begin
      _zz_fp32_sub_r_6 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_13) begin
        if(when_Fp16Ops_l521_13) begin
          _zz_fp32_sub_r_6 = 32'h7fc00000;
        end else begin
          _zz_fp32_sub_r_6 = a_fp32_6;
        end
      end else begin
        if(when_Fp16Ops_l526_13) begin
          _zz_fp32_sub_r_6 = a_fp32_6;
        end else begin
          if(when_Fp16Ops_l528_13) begin
            _zz_fp32_sub_r_6 = _zz_when_Fp16Ops_l534_6;
          end else begin
            if(when_Fp16Ops_l530_13) begin
              _zz_fp32_sub_r_6 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_13) begin
                _zz_fp32_sub_r_6 = _zz_when_Fp16Ops_l534_6;
              end else begin
                if(when_Fp16Ops_l534_13) begin
                  _zz_fp32_sub_r_6 = a_fp32_6;
                end else begin
                  if(when_Fp16Ops_l579_13) begin
                    _zz_fp32_sub_r_6 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_13) begin
                      _zz_fp32_sub_r_6 = {{_zz_when_Fp16Ops_l571_55,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_13) begin
                        _zz_fp32_sub_r_6 = {_zz_when_Fp16Ops_l571_55,31'h0};
                      end else begin
                        _zz_fp32_sub_r_6 = {{_zz_when_Fp16Ops_l571_55,_zz__zz_fp32_sub_r_6},_zz_fp32_sub_r_6_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l521_13 = (_zz_when_Fp16Ops_l521_26 != _zz_when_Fp16Ops_l521_27);
  assign _zz_when_Fp16Ops_l571_52 = {1'b1,a_fp32_6[22 : 0]};
  assign _zz_when_Fp16Ops_l571_53 = {1'b1,_zz_when_Fp16Ops_l534_6[22 : 0]};
  assign _zz_when_Fp16Ops_l571_54 = ((_zz_when_Fp16Ops_l560_52 < _zz_when_Fp16Ops_l560_53) || ((_zz_when_Fp16Ops_l560_53 == _zz_when_Fp16Ops_l560_52) && (_zz_when_Fp16Ops_l571_52 < _zz_when_Fp16Ops_l571_53)));
  assign _zz_when_Fp16Ops_l571_55 = (_zz_when_Fp16Ops_l571_54 ? _zz_when_Fp16Ops_l521_27 : _zz_when_Fp16Ops_l521_26);
  assign _zz_when_Fp16Ops_l560_54 = (_zz_when_Fp16Ops_l571_54 ? _zz_when_Fp16Ops_l560_53 : _zz_when_Fp16Ops_l560_52);
  assign _zz_when_Fp16Ops_l560_55 = (_zz_when_Fp16Ops_l560_54 - (_zz_when_Fp16Ops_l571_54 ? _zz_when_Fp16Ops_l560_52 : _zz_when_Fp16Ops_l560_53));
  assign _zz_when_Fp16Ops_l579_39 = {(_zz_when_Fp16Ops_l571_54 ? _zz_when_Fp16Ops_l571_53 : _zz_when_Fp16Ops_l571_52),2'b00};
  assign when_Fp16Ops_l560_13 = (8'h1a <= _zz_when_Fp16Ops_l560_55);
  always @(*) begin
    if(when_Fp16Ops_l560_13) begin
      _zz_when_Fp16Ops_l579_40 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_40 = ({(_zz_when_Fp16Ops_l571_54 ? _zz_when_Fp16Ops_l571_52 : _zz_when_Fp16Ops_l571_53),2'b00} >>> _zz_when_Fp16Ops_l560_55);
    end
  end

  assign when_Fp16Ops_l571_13 = (_zz_when_Fp16Ops_l571_55 != (_zz_when_Fp16Ops_l571_54 ? _zz_when_Fp16Ops_l521_26 : _zz_when_Fp16Ops_l521_27));
  always @(*) begin
    if(when_Fp16Ops_l571_13) begin
      _zz_when_Fp16Ops_l579_41 = (_zz__zz_when_Fp16Ops_l579_41 - _zz__zz_when_Fp16Ops_l579_41_1);
    end else begin
      _zz_when_Fp16Ops_l579_41 = (_zz__zz_when_Fp16Ops_l579_41_2 + _zz__zz_when_Fp16Ops_l579_41_3);
    end
  end

  assign when_Fp16Ops_l579_13 = (_zz_when_Fp16Ops_l579_41 == 27'h0);
  assign _zz_when_Fp16Ops_l609_143 = {21'd0, _zz_when_Fp16Ops_l579_41};
  assign _zz_when_Fp16Ops_l609_144 = _zz_when_Fp16Ops_l609_143[47 : 16];
  assign _zz_when_Fp16Ops_l609_145 = _zz_when_Fp16Ops_l609_144[31 : 16];
  assign _zz_when_Fp16Ops_l609_146 = (_zz_when_Fp16Ops_l609_145 == 16'h0);
  assign _zz_when_Fp16Ops_l331_169 = (_zz_when_Fp16Ops_l609_146 ? _zz_when_Fp16Ops_l609_144[15 : 0] : _zz_when_Fp16Ops_l609_145);
  assign _zz_when_Fp16Ops_l331_170 = _zz_when_Fp16Ops_l331_169[15 : 8];
  assign _zz_when_Fp16Ops_l331_171 = (_zz_when_Fp16Ops_l331_170 == 8'h0);
  assign _zz_when_Fp16Ops_l331_172 = (_zz_when_Fp16Ops_l331_171 ? _zz_when_Fp16Ops_l331_169[7 : 0] : _zz_when_Fp16Ops_l331_170);
  assign _zz_when_Fp16Ops_l331_173 = _zz_when_Fp16Ops_l331_172[7 : 4];
  assign _zz_when_Fp16Ops_l331_174 = (_zz_when_Fp16Ops_l331_173 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_175 = (_zz_when_Fp16Ops_l331_174 ? _zz_when_Fp16Ops_l331_172[3 : 0] : _zz_when_Fp16Ops_l331_173);
  assign when_Fp16Ops_l331_26 = _zz_when_Fp16Ops_l331_175[3];
  always @(*) begin
    if(when_Fp16Ops_l331_26) begin
      _zz_when_Fp16Ops_l609_147 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_26) begin
        _zz_when_Fp16Ops_l609_147 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_26) begin
          _zz_when_Fp16Ops_l609_147 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_26) begin
            _zz_when_Fp16Ops_l609_147 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_147 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_26 = _zz_when_Fp16Ops_l331_175[2];
  assign when_Fp16Ops_l335_26 = _zz_when_Fp16Ops_l331_175[1];
  assign when_Fp16Ops_l337_26 = _zz_when_Fp16Ops_l331_175[0];
  assign _zz_when_Fp16Ops_l609_148 = (_zz_when_Fp16Ops_l331_174 ? _zz__zz_when_Fp16Ops_l609_148 : _zz__zz_when_Fp16Ops_l609_148_2);
  assign _zz_when_Fp16Ops_l609_149 = (_zz_when_Fp16Ops_l331_171 ? _zz__zz_when_Fp16Ops_l609_149 : _zz__zz_when_Fp16Ops_l609_149_2);
  assign _zz_when_Fp16Ops_l331_176 = _zz_when_Fp16Ops_l609_143[15 : 0];
  assign _zz_when_Fp16Ops_l331_177 = _zz_when_Fp16Ops_l331_176[15 : 8];
  assign _zz_when_Fp16Ops_l609_150 = (_zz_when_Fp16Ops_l331_177 == 8'h0);
  assign _zz_when_Fp16Ops_l331_178 = (_zz_when_Fp16Ops_l609_150 ? _zz_when_Fp16Ops_l331_176[7 : 0] : _zz_when_Fp16Ops_l331_177);
  assign _zz_when_Fp16Ops_l331_179 = _zz_when_Fp16Ops_l331_178[7 : 4];
  assign _zz_when_Fp16Ops_l331_180 = (_zz_when_Fp16Ops_l331_179 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_181 = (_zz_when_Fp16Ops_l331_180 ? _zz_when_Fp16Ops_l331_178[3 : 0] : _zz_when_Fp16Ops_l331_179);
  assign when_Fp16Ops_l331_27 = _zz_when_Fp16Ops_l331_181[3];
  always @(*) begin
    if(when_Fp16Ops_l331_27) begin
      _zz_when_Fp16Ops_l609_151 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_27) begin
        _zz_when_Fp16Ops_l609_151 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_27) begin
          _zz_when_Fp16Ops_l609_151 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_27) begin
            _zz_when_Fp16Ops_l609_151 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_151 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_27 = _zz_when_Fp16Ops_l331_181[2];
  assign when_Fp16Ops_l335_27 = _zz_when_Fp16Ops_l331_181[1];
  assign when_Fp16Ops_l337_27 = _zz_when_Fp16Ops_l331_181[0];
  assign _zz_when_Fp16Ops_l609_152 = (_zz_when_Fp16Ops_l331_180 ? _zz__zz_when_Fp16Ops_l609_152 : _zz__zz_when_Fp16Ops_l609_152_2);
  assign _zz_when_Fp16Ops_l609_153 = (6'h2f - ((_zz_when_Fp16Ops_l609_144 == 32'h0) ? _zz__zz_when_Fp16Ops_l609_153 : (_zz_when_Fp16Ops_l609_146 ? _zz__zz_when_Fp16Ops_l609_153_6 : _zz__zz_when_Fp16Ops_l609_153_8)));
  assign when_Fp16Ops_l609_13 = (6'h19 < _zz_when_Fp16Ops_l609_153);
  always @(*) begin
    if(when_Fp16Ops_l609_13) begin
      _zz_when_Fp16Ops_l626_26 = (_zz_when_Fp16Ops_l579_41 >>> _zz__zz_when_Fp16Ops_l626_26);
    end else begin
      if(when_Fp16Ops_l611_13) begin
        _zz_when_Fp16Ops_l626_26 = (_zz_when_Fp16Ops_l579_41 <<< _zz__zz_when_Fp16Ops_l626_26_2);
      end else begin
        _zz_when_Fp16Ops_l626_26 = _zz_when_Fp16Ops_l579_41;
      end
    end
  end

  assign when_Fp16Ops_l611_13 = (_zz_when_Fp16Ops_l609_153 < 6'h19);
  assign _zz_when_Fp16Ops_l626_27 = (_zz__zz_when_Fp16Ops_l626_27 + _zz__zz_when_Fp16Ops_l626_27_2);
  assign when_Fp16Ops_l626_13 = _zz_when_Fp16Ops_l626_27[23];
  assign _zz_when_Fp16Ops_l632_13 = ($signed(_zz__zz_when_Fp16Ops_l632_13) + $signed(_zz__zz_when_Fp16Ops_l632_13_6));
  always @(*) begin
    if(when_Fp16Ops_l626_13) begin
      _zz_fp32_sub_r_6_1 = 23'h0;
    end else begin
      _zz_fp32_sub_r_6_1 = _zz_when_Fp16Ops_l626_27[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_13 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_13));
  assign when_Fp16Ops_l634_13 = ($signed(_zz_when_Fp16Ops_l632_13) <= $signed(10'h0));
  assign when_Fp16Ops_l520_13 = (when_Fp16Ops_l526_13 && when_Fp16Ops_l528_13);
  assign when_Fp16Ops_l530_13 = (when_Fp16Ops_l532_13 && when_Fp16Ops_l534_13);
  assign fp32_sub_r_6 = _zz_fp32_sub_r_6;
  assign _zz_fp32_mul_r_6_1 = (a_fp32_6[31] ^ b_fp32_6[31]);
  assign when_Fp16Ops_l741_12 = (((a_fp32_6[30 : 23] == 8'hff) && (a_fp32_6[22 : 0] != 23'h0)) || ((b_fp32_6[30 : 23] == 8'hff) && (b_fp32_6[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l741_12) begin
      _zz_fp32_mul_r_6 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l743_12) begin
        _zz_fp32_mul_r_6 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l745_12) begin
          _zz_fp32_mul_r_6 = {{_zz_fp32_mul_r_6_1,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l747_12) begin
            _zz_fp32_mul_r_6 = {_zz_fp32_mul_r_6_1,31'h0};
          end else begin
            if(when_Fp16Ops_l779_12) begin
              _zz_fp32_mul_r_6 = {{_zz_fp32_mul_r_6_1,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l781_12) begin
                _zz_fp32_mul_r_6 = {_zz_fp32_mul_r_6_1,31'h0};
              end else begin
                _zz_fp32_mul_r_6 = {{_zz_fp32_mul_r_6_1,_zz__zz_fp32_mul_r_6},_zz_fp32_mul_r_6_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l763_12 = ({1'b1,a_fp32_6[22 : 0]} * {1'b1,b_fp32_6[22 : 0]});
  assign when_Fp16Ops_l763_12 = _zz_when_Fp16Ops_l763_12[47];
  always @(*) begin
    if(when_Fp16Ops_l763_12) begin
      _zz_when_Fp16Ops_l776_36 = _zz_when_Fp16Ops_l763_12[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l776_36 = _zz_when_Fp16Ops_l763_12[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l763_12) begin
      _zz_when_Fp16Ops_l776_37 = _zz_when_Fp16Ops_l763_12[23];
    end else begin
      _zz_when_Fp16Ops_l776_37 = _zz_when_Fp16Ops_l763_12[22];
    end
  end

  assign _zz_when_Fp16Ops_l776_38 = (_zz__zz_when_Fp16Ops_l776_38 + _zz__zz_when_Fp16Ops_l776_38_1);
  assign when_Fp16Ops_l776_12 = _zz_when_Fp16Ops_l776_38[23];
  assign _zz_when_Fp16Ops_l779_12 = ($signed(_zz__zz_when_Fp16Ops_l779_12_1) + $signed(_zz__zz_when_Fp16Ops_l779_12_13));
  always @(*) begin
    if(when_Fp16Ops_l776_12) begin
      _zz_fp32_mul_r_6_2 = 23'h0;
    end else begin
      _zz_fp32_mul_r_6_2 = _zz_when_Fp16Ops_l776_38[22 : 0];
    end
  end

  assign when_Fp16Ops_l779_12 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l779_12));
  assign when_Fp16Ops_l781_12 = ($signed(_zz_when_Fp16Ops_l779_12) <= $signed(10'h0));
  assign when_Fp16Ops_l743_12 = ((((a_fp32_6[30 : 23] == 8'hff) && (a_fp32_6[22 : 0] == 23'h0)) && (b_fp32_6[30 : 0] == 31'h0)) || ((a_fp32_6[30 : 0] == 31'h0) && ((b_fp32_6[30 : 23] == 8'hff) && (b_fp32_6[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l745_12 = (((a_fp32_6[30 : 23] == 8'hff) && (a_fp32_6[22 : 0] == 23'h0)) || ((b_fp32_6[30 : 23] == 8'hff) && (b_fp32_6[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l747_12 = ((a_fp32_6[30 : 0] == 31'h0) || (b_fp32_6[30 : 0] == 31'h0));
  assign fp32_mul_r_6 = _zz_fp32_mul_r_6;
  assign _zz_when_Fp16Ops_l720_24 = a_fp32_6[31];
  assign _zz_when_Fp16Ops_l720_25 = b_fp32_6[31];
  assign _zz_fp32_max_r_6 = a_fp32_6[30 : 0];
  assign _zz_fp32_max_r_6_1 = b_fp32_6[30 : 0];
  assign _zz_when_Fp16Ops_l718_24 = (a_fp32_6[30 : 0] == 31'h0);
  assign _zz_when_Fp16Ops_l718_25 = (b_fp32_6[30 : 0] == 31'h0);
  assign when_Fp16Ops_l716_12 = (((a_fp32_6[30 : 23] == 8'hff) && (a_fp32_6[22 : 0] != 23'h0)) || ((b_fp32_6[30 : 23] == 8'hff) && (b_fp32_6[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l716_12) begin
      _zz_fp32_max_r_6_2 = 1'b0;
    end else begin
      if(when_Fp16Ops_l718_12) begin
        _zz_fp32_max_r_6_2 = 1'b0;
      end else begin
        if(when_Fp16Ops_l720_12) begin
          _zz_fp32_max_r_6_2 = (! (_zz_when_Fp16Ops_l718_24 && _zz_when_Fp16Ops_l718_25));
        end else begin
          if(when_Fp16Ops_l723_12) begin
            _zz_fp32_max_r_6_2 = 1'b0;
          end else begin
            if(when_Fp16Ops_l725_12) begin
              _zz_fp32_max_r_6_2 = (_zz_fp32_max_r_6_1 < _zz_fp32_max_r_6);
            end else begin
              _zz_fp32_max_r_6_2 = (_zz_fp32_max_r_6 < _zz_fp32_max_r_6_1);
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l718_12 = (_zz_when_Fp16Ops_l718_24 && _zz_when_Fp16Ops_l718_25);
  assign when_Fp16Ops_l720_12 = ((! _zz_when_Fp16Ops_l720_24) && _zz_when_Fp16Ops_l720_25);
  assign when_Fp16Ops_l723_12 = (_zz_when_Fp16Ops_l720_24 && (! _zz_when_Fp16Ops_l720_25));
  assign when_Fp16Ops_l725_12 = (! _zz_when_Fp16Ops_l720_24);
  assign fp32_max_r_6 = (_zz_fp32_max_r_6_2 ? a_fp32_6 : b_fp32_6);
  assign _zz_when_Fp16Ops_l720_26 = b_fp32_6[31];
  assign _zz_when_Fp16Ops_l720_27 = a_fp32_6[31];
  assign _zz_fp32_min_r_6 = b_fp32_6[30 : 0];
  assign _zz_fp32_min_r_6_1 = a_fp32_6[30 : 0];
  assign _zz_when_Fp16Ops_l718_26 = (b_fp32_6[30 : 0] == 31'h0);
  assign _zz_when_Fp16Ops_l718_27 = (a_fp32_6[30 : 0] == 31'h0);
  assign when_Fp16Ops_l716_13 = (((b_fp32_6[30 : 23] == 8'hff) && (b_fp32_6[22 : 0] != 23'h0)) || ((a_fp32_6[30 : 23] == 8'hff) && (a_fp32_6[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l716_13) begin
      _zz_fp32_min_r_6_2 = 1'b0;
    end else begin
      if(when_Fp16Ops_l718_13) begin
        _zz_fp32_min_r_6_2 = 1'b0;
      end else begin
        if(when_Fp16Ops_l720_13) begin
          _zz_fp32_min_r_6_2 = (! (_zz_when_Fp16Ops_l718_26 && _zz_when_Fp16Ops_l718_27));
        end else begin
          if(when_Fp16Ops_l723_13) begin
            _zz_fp32_min_r_6_2 = 1'b0;
          end else begin
            if(when_Fp16Ops_l725_13) begin
              _zz_fp32_min_r_6_2 = (_zz_fp32_min_r_6_1 < _zz_fp32_min_r_6);
            end else begin
              _zz_fp32_min_r_6_2 = (_zz_fp32_min_r_6 < _zz_fp32_min_r_6_1);
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l718_13 = (_zz_when_Fp16Ops_l718_26 && _zz_when_Fp16Ops_l718_27);
  assign when_Fp16Ops_l720_13 = ((! _zz_when_Fp16Ops_l720_26) && _zz_when_Fp16Ops_l720_27);
  assign when_Fp16Ops_l723_13 = (_zz_when_Fp16Ops_l720_26 && (! _zz_when_Fp16Ops_l720_27));
  assign when_Fp16Ops_l725_13 = (! _zz_when_Fp16Ops_l720_26);
  assign fp32_min_r_6 = (_zz_fp32_min_r_6_2 ? a_fp32_6 : b_fp32_6);
  assign _zz_fp32_scale_r_6_1 = (a_fp32_6[31] ^ b_fp32_0[31]);
  assign when_Fp16Ops_l741_13 = (((a_fp32_6[30 : 23] == 8'hff) && (a_fp32_6[22 : 0] != 23'h0)) || ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l741_13) begin
      _zz_fp32_scale_r_6 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l743_13) begin
        _zz_fp32_scale_r_6 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l745_13) begin
          _zz_fp32_scale_r_6 = {{_zz_fp32_scale_r_6_1,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l747_13) begin
            _zz_fp32_scale_r_6 = {_zz_fp32_scale_r_6_1,31'h0};
          end else begin
            if(when_Fp16Ops_l779_13) begin
              _zz_fp32_scale_r_6 = {{_zz_fp32_scale_r_6_1,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l781_13) begin
                _zz_fp32_scale_r_6 = {_zz_fp32_scale_r_6_1,31'h0};
              end else begin
                _zz_fp32_scale_r_6 = {{_zz_fp32_scale_r_6_1,_zz__zz_fp32_scale_r_6},_zz_fp32_scale_r_6_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l763_13 = ({1'b1,a_fp32_6[22 : 0]} * {1'b1,b_fp32_0[22 : 0]});
  assign when_Fp16Ops_l763_13 = _zz_when_Fp16Ops_l763_13[47];
  always @(*) begin
    if(when_Fp16Ops_l763_13) begin
      _zz_when_Fp16Ops_l776_39 = _zz_when_Fp16Ops_l763_13[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l776_39 = _zz_when_Fp16Ops_l763_13[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l763_13) begin
      _zz_when_Fp16Ops_l776_40 = _zz_when_Fp16Ops_l763_13[23];
    end else begin
      _zz_when_Fp16Ops_l776_40 = _zz_when_Fp16Ops_l763_13[22];
    end
  end

  assign _zz_when_Fp16Ops_l776_41 = (_zz__zz_when_Fp16Ops_l776_41 + _zz__zz_when_Fp16Ops_l776_41_1);
  assign when_Fp16Ops_l776_13 = _zz_when_Fp16Ops_l776_41[23];
  assign _zz_when_Fp16Ops_l779_13 = ($signed(_zz__zz_when_Fp16Ops_l779_13_1) + $signed(_zz__zz_when_Fp16Ops_l779_13_13));
  always @(*) begin
    if(when_Fp16Ops_l776_13) begin
      _zz_fp32_scale_r_6_2 = 23'h0;
    end else begin
      _zz_fp32_scale_r_6_2 = _zz_when_Fp16Ops_l776_41[22 : 0];
    end
  end

  assign when_Fp16Ops_l779_13 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l779_13));
  assign when_Fp16Ops_l781_13 = ($signed(_zz_when_Fp16Ops_l779_13) <= $signed(10'h0));
  assign when_Fp16Ops_l743_13 = ((((a_fp32_6[30 : 23] == 8'hff) && (a_fp32_6[22 : 0] == 23'h0)) && (b_fp32_0[30 : 0] == 31'h0)) || ((a_fp32_6[30 : 0] == 31'h0) && ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l745_13 = (((a_fp32_6[30 : 23] == 8'hff) && (a_fp32_6[22 : 0] == 23'h0)) || ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l747_13 = ((a_fp32_6[30 : 0] == 31'h0) || (b_fp32_0[30 : 0] == 31'h0));
  assign fp32_scale_r_6 = _zz_fp32_scale_r_6;
  assign _zz_when_Fp16Ops_l521_28 = a_fp32_7[31];
  assign _zz_when_Fp16Ops_l521_29 = b_fp32_7[31];
  assign _zz_when_Fp16Ops_l560_56 = a_fp32_7[30 : 23];
  assign _zz_when_Fp16Ops_l560_57 = b_fp32_7[30 : 23];
  assign when_Fp16Ops_l532_14 = (a_fp32_7[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_14 = (b_fp32_7[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_14 = ((a_fp32_7[30 : 23] == 8'hff) && (a_fp32_7[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_14 = ((b_fp32_7[30 : 23] == 8'hff) && (b_fp32_7[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_14 = (((a_fp32_7[30 : 23] == 8'hff) && (a_fp32_7[22 : 0] != 23'h0)) || ((b_fp32_7[30 : 23] == 8'hff) && (b_fp32_7[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_14) begin
      _zz_fp32_add_r_7 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_14) begin
        if(when_Fp16Ops_l521_14) begin
          _zz_fp32_add_r_7 = 32'h7fc00000;
        end else begin
          _zz_fp32_add_r_7 = a_fp32_7;
        end
      end else begin
        if(when_Fp16Ops_l526_14) begin
          _zz_fp32_add_r_7 = a_fp32_7;
        end else begin
          if(when_Fp16Ops_l528_14) begin
            _zz_fp32_add_r_7 = b_fp32_7;
          end else begin
            if(when_Fp16Ops_l530_14) begin
              _zz_fp32_add_r_7 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_14) begin
                _zz_fp32_add_r_7 = b_fp32_7;
              end else begin
                if(when_Fp16Ops_l534_14) begin
                  _zz_fp32_add_r_7 = a_fp32_7;
                end else begin
                  if(when_Fp16Ops_l579_14) begin
                    _zz_fp32_add_r_7 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_14) begin
                      _zz_fp32_add_r_7 = {{_zz_when_Fp16Ops_l571_59,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_14) begin
                        _zz_fp32_add_r_7 = {_zz_when_Fp16Ops_l571_59,31'h0};
                      end else begin
                        _zz_fp32_add_r_7 = {{_zz_when_Fp16Ops_l571_59,_zz__zz_fp32_add_r_7},_zz_fp32_add_r_7_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l521_14 = (_zz_when_Fp16Ops_l521_28 != _zz_when_Fp16Ops_l521_29);
  assign _zz_when_Fp16Ops_l571_56 = {1'b1,a_fp32_7[22 : 0]};
  assign _zz_when_Fp16Ops_l571_57 = {1'b1,b_fp32_7[22 : 0]};
  assign _zz_when_Fp16Ops_l571_58 = ((_zz_when_Fp16Ops_l560_56 < _zz_when_Fp16Ops_l560_57) || ((_zz_when_Fp16Ops_l560_57 == _zz_when_Fp16Ops_l560_56) && (_zz_when_Fp16Ops_l571_56 < _zz_when_Fp16Ops_l571_57)));
  assign _zz_when_Fp16Ops_l571_59 = (_zz_when_Fp16Ops_l571_58 ? _zz_when_Fp16Ops_l521_29 : _zz_when_Fp16Ops_l521_28);
  assign _zz_when_Fp16Ops_l560_58 = (_zz_when_Fp16Ops_l571_58 ? _zz_when_Fp16Ops_l560_57 : _zz_when_Fp16Ops_l560_56);
  assign _zz_when_Fp16Ops_l560_59 = (_zz_when_Fp16Ops_l560_58 - (_zz_when_Fp16Ops_l571_58 ? _zz_when_Fp16Ops_l560_56 : _zz_when_Fp16Ops_l560_57));
  assign _zz_when_Fp16Ops_l579_42 = {(_zz_when_Fp16Ops_l571_58 ? _zz_when_Fp16Ops_l571_57 : _zz_when_Fp16Ops_l571_56),2'b00};
  assign when_Fp16Ops_l560_14 = (8'h1a <= _zz_when_Fp16Ops_l560_59);
  always @(*) begin
    if(when_Fp16Ops_l560_14) begin
      _zz_when_Fp16Ops_l579_43 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_43 = ({(_zz_when_Fp16Ops_l571_58 ? _zz_when_Fp16Ops_l571_56 : _zz_when_Fp16Ops_l571_57),2'b00} >>> _zz_when_Fp16Ops_l560_59);
    end
  end

  assign when_Fp16Ops_l571_14 = (_zz_when_Fp16Ops_l571_59 != (_zz_when_Fp16Ops_l571_58 ? _zz_when_Fp16Ops_l521_28 : _zz_when_Fp16Ops_l521_29));
  always @(*) begin
    if(when_Fp16Ops_l571_14) begin
      _zz_when_Fp16Ops_l579_44 = (_zz__zz_when_Fp16Ops_l579_44 - _zz__zz_when_Fp16Ops_l579_44_1);
    end else begin
      _zz_when_Fp16Ops_l579_44 = (_zz__zz_when_Fp16Ops_l579_44_2 + _zz__zz_when_Fp16Ops_l579_44_3);
    end
  end

  assign when_Fp16Ops_l579_14 = (_zz_when_Fp16Ops_l579_44 == 27'h0);
  assign _zz_when_Fp16Ops_l609_154 = {21'd0, _zz_when_Fp16Ops_l579_44};
  assign _zz_when_Fp16Ops_l609_155 = _zz_when_Fp16Ops_l609_154[47 : 16];
  assign _zz_when_Fp16Ops_l609_156 = _zz_when_Fp16Ops_l609_155[31 : 16];
  assign _zz_when_Fp16Ops_l609_157 = (_zz_when_Fp16Ops_l609_156 == 16'h0);
  assign _zz_when_Fp16Ops_l331_182 = (_zz_when_Fp16Ops_l609_157 ? _zz_when_Fp16Ops_l609_155[15 : 0] : _zz_when_Fp16Ops_l609_156);
  assign _zz_when_Fp16Ops_l331_183 = _zz_when_Fp16Ops_l331_182[15 : 8];
  assign _zz_when_Fp16Ops_l331_184 = (_zz_when_Fp16Ops_l331_183 == 8'h0);
  assign _zz_when_Fp16Ops_l331_185 = (_zz_when_Fp16Ops_l331_184 ? _zz_when_Fp16Ops_l331_182[7 : 0] : _zz_when_Fp16Ops_l331_183);
  assign _zz_when_Fp16Ops_l331_186 = _zz_when_Fp16Ops_l331_185[7 : 4];
  assign _zz_when_Fp16Ops_l331_187 = (_zz_when_Fp16Ops_l331_186 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_188 = (_zz_when_Fp16Ops_l331_187 ? _zz_when_Fp16Ops_l331_185[3 : 0] : _zz_when_Fp16Ops_l331_186);
  assign when_Fp16Ops_l331_28 = _zz_when_Fp16Ops_l331_188[3];
  always @(*) begin
    if(when_Fp16Ops_l331_28) begin
      _zz_when_Fp16Ops_l609_158 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_28) begin
        _zz_when_Fp16Ops_l609_158 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_28) begin
          _zz_when_Fp16Ops_l609_158 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_28) begin
            _zz_when_Fp16Ops_l609_158 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_158 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_28 = _zz_when_Fp16Ops_l331_188[2];
  assign when_Fp16Ops_l335_28 = _zz_when_Fp16Ops_l331_188[1];
  assign when_Fp16Ops_l337_28 = _zz_when_Fp16Ops_l331_188[0];
  assign _zz_when_Fp16Ops_l609_159 = (_zz_when_Fp16Ops_l331_187 ? _zz__zz_when_Fp16Ops_l609_159 : _zz__zz_when_Fp16Ops_l609_159_2);
  assign _zz_when_Fp16Ops_l609_160 = (_zz_when_Fp16Ops_l331_184 ? _zz__zz_when_Fp16Ops_l609_160 : _zz__zz_when_Fp16Ops_l609_160_2);
  assign _zz_when_Fp16Ops_l331_189 = _zz_when_Fp16Ops_l609_154[15 : 0];
  assign _zz_when_Fp16Ops_l331_190 = _zz_when_Fp16Ops_l331_189[15 : 8];
  assign _zz_when_Fp16Ops_l609_161 = (_zz_when_Fp16Ops_l331_190 == 8'h0);
  assign _zz_when_Fp16Ops_l331_191 = (_zz_when_Fp16Ops_l609_161 ? _zz_when_Fp16Ops_l331_189[7 : 0] : _zz_when_Fp16Ops_l331_190);
  assign _zz_when_Fp16Ops_l331_192 = _zz_when_Fp16Ops_l331_191[7 : 4];
  assign _zz_when_Fp16Ops_l331_193 = (_zz_when_Fp16Ops_l331_192 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_194 = (_zz_when_Fp16Ops_l331_193 ? _zz_when_Fp16Ops_l331_191[3 : 0] : _zz_when_Fp16Ops_l331_192);
  assign when_Fp16Ops_l331_29 = _zz_when_Fp16Ops_l331_194[3];
  always @(*) begin
    if(when_Fp16Ops_l331_29) begin
      _zz_when_Fp16Ops_l609_162 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_29) begin
        _zz_when_Fp16Ops_l609_162 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_29) begin
          _zz_when_Fp16Ops_l609_162 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_29) begin
            _zz_when_Fp16Ops_l609_162 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_162 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_29 = _zz_when_Fp16Ops_l331_194[2];
  assign when_Fp16Ops_l335_29 = _zz_when_Fp16Ops_l331_194[1];
  assign when_Fp16Ops_l337_29 = _zz_when_Fp16Ops_l331_194[0];
  assign _zz_when_Fp16Ops_l609_163 = (_zz_when_Fp16Ops_l331_193 ? _zz__zz_when_Fp16Ops_l609_163 : _zz__zz_when_Fp16Ops_l609_163_2);
  assign _zz_when_Fp16Ops_l609_164 = (6'h2f - ((_zz_when_Fp16Ops_l609_155 == 32'h0) ? _zz__zz_when_Fp16Ops_l609_164 : (_zz_when_Fp16Ops_l609_157 ? _zz__zz_when_Fp16Ops_l609_164_6 : _zz__zz_when_Fp16Ops_l609_164_8)));
  assign when_Fp16Ops_l609_14 = (6'h19 < _zz_when_Fp16Ops_l609_164);
  always @(*) begin
    if(when_Fp16Ops_l609_14) begin
      _zz_when_Fp16Ops_l626_28 = (_zz_when_Fp16Ops_l579_44 >>> _zz__zz_when_Fp16Ops_l626_28);
    end else begin
      if(when_Fp16Ops_l611_14) begin
        _zz_when_Fp16Ops_l626_28 = (_zz_when_Fp16Ops_l579_44 <<< _zz__zz_when_Fp16Ops_l626_28_2);
      end else begin
        _zz_when_Fp16Ops_l626_28 = _zz_when_Fp16Ops_l579_44;
      end
    end
  end

  assign when_Fp16Ops_l611_14 = (_zz_when_Fp16Ops_l609_164 < 6'h19);
  assign _zz_when_Fp16Ops_l626_29 = (_zz__zz_when_Fp16Ops_l626_29 + _zz__zz_when_Fp16Ops_l626_29_2);
  assign when_Fp16Ops_l626_14 = _zz_when_Fp16Ops_l626_29[23];
  assign _zz_when_Fp16Ops_l632_14 = ($signed(_zz__zz_when_Fp16Ops_l632_14) + $signed(_zz__zz_when_Fp16Ops_l632_14_6));
  always @(*) begin
    if(when_Fp16Ops_l626_14) begin
      _zz_fp32_add_r_7_1 = 23'h0;
    end else begin
      _zz_fp32_add_r_7_1 = _zz_when_Fp16Ops_l626_29[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_14 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_14));
  assign when_Fp16Ops_l634_14 = ($signed(_zz_when_Fp16Ops_l632_14) <= $signed(10'h0));
  assign when_Fp16Ops_l520_14 = (when_Fp16Ops_l526_14 && when_Fp16Ops_l528_14);
  assign when_Fp16Ops_l530_14 = (when_Fp16Ops_l532_14 && when_Fp16Ops_l534_14);
  assign fp32_add_r_7 = _zz_fp32_add_r_7;
  assign _zz_when_Fp16Ops_l534_7 = {(! b_fp32_7[31]),b_fp32_7[30 : 0]};
  assign _zz_when_Fp16Ops_l521_30 = a_fp32_7[31];
  assign _zz_when_Fp16Ops_l521_31 = _zz_when_Fp16Ops_l534_7[31];
  assign _zz_when_Fp16Ops_l560_60 = a_fp32_7[30 : 23];
  assign _zz_when_Fp16Ops_l560_61 = _zz_when_Fp16Ops_l534_7[30 : 23];
  assign when_Fp16Ops_l532_15 = (a_fp32_7[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_15 = (_zz_when_Fp16Ops_l534_7[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_15 = ((a_fp32_7[30 : 23] == 8'hff) && (a_fp32_7[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_15 = ((_zz_when_Fp16Ops_l534_7[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_7[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_15 = (((a_fp32_7[30 : 23] == 8'hff) && (a_fp32_7[22 : 0] != 23'h0)) || ((_zz_when_Fp16Ops_l534_7[30 : 23] == 8'hff) && (_zz_when_Fp16Ops_l534_7[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_15) begin
      _zz_fp32_sub_r_7 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_15) begin
        if(when_Fp16Ops_l521_15) begin
          _zz_fp32_sub_r_7 = 32'h7fc00000;
        end else begin
          _zz_fp32_sub_r_7 = a_fp32_7;
        end
      end else begin
        if(when_Fp16Ops_l526_15) begin
          _zz_fp32_sub_r_7 = a_fp32_7;
        end else begin
          if(when_Fp16Ops_l528_15) begin
            _zz_fp32_sub_r_7 = _zz_when_Fp16Ops_l534_7;
          end else begin
            if(when_Fp16Ops_l530_15) begin
              _zz_fp32_sub_r_7 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_15) begin
                _zz_fp32_sub_r_7 = _zz_when_Fp16Ops_l534_7;
              end else begin
                if(when_Fp16Ops_l534_15) begin
                  _zz_fp32_sub_r_7 = a_fp32_7;
                end else begin
                  if(when_Fp16Ops_l579_15) begin
                    _zz_fp32_sub_r_7 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_15) begin
                      _zz_fp32_sub_r_7 = {{_zz_when_Fp16Ops_l571_63,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_15) begin
                        _zz_fp32_sub_r_7 = {_zz_when_Fp16Ops_l571_63,31'h0};
                      end else begin
                        _zz_fp32_sub_r_7 = {{_zz_when_Fp16Ops_l571_63,_zz__zz_fp32_sub_r_7},_zz_fp32_sub_r_7_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l521_15 = (_zz_when_Fp16Ops_l521_30 != _zz_when_Fp16Ops_l521_31);
  assign _zz_when_Fp16Ops_l571_60 = {1'b1,a_fp32_7[22 : 0]};
  assign _zz_when_Fp16Ops_l571_61 = {1'b1,_zz_when_Fp16Ops_l534_7[22 : 0]};
  assign _zz_when_Fp16Ops_l571_62 = ((_zz_when_Fp16Ops_l560_60 < _zz_when_Fp16Ops_l560_61) || ((_zz_when_Fp16Ops_l560_61 == _zz_when_Fp16Ops_l560_60) && (_zz_when_Fp16Ops_l571_60 < _zz_when_Fp16Ops_l571_61)));
  assign _zz_when_Fp16Ops_l571_63 = (_zz_when_Fp16Ops_l571_62 ? _zz_when_Fp16Ops_l521_31 : _zz_when_Fp16Ops_l521_30);
  assign _zz_when_Fp16Ops_l560_62 = (_zz_when_Fp16Ops_l571_62 ? _zz_when_Fp16Ops_l560_61 : _zz_when_Fp16Ops_l560_60);
  assign _zz_when_Fp16Ops_l560_63 = (_zz_when_Fp16Ops_l560_62 - (_zz_when_Fp16Ops_l571_62 ? _zz_when_Fp16Ops_l560_60 : _zz_when_Fp16Ops_l560_61));
  assign _zz_when_Fp16Ops_l579_45 = {(_zz_when_Fp16Ops_l571_62 ? _zz_when_Fp16Ops_l571_61 : _zz_when_Fp16Ops_l571_60),2'b00};
  assign when_Fp16Ops_l560_15 = (8'h1a <= _zz_when_Fp16Ops_l560_63);
  always @(*) begin
    if(when_Fp16Ops_l560_15) begin
      _zz_when_Fp16Ops_l579_46 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_46 = ({(_zz_when_Fp16Ops_l571_62 ? _zz_when_Fp16Ops_l571_60 : _zz_when_Fp16Ops_l571_61),2'b00} >>> _zz_when_Fp16Ops_l560_63);
    end
  end

  assign when_Fp16Ops_l571_15 = (_zz_when_Fp16Ops_l571_63 != (_zz_when_Fp16Ops_l571_62 ? _zz_when_Fp16Ops_l521_30 : _zz_when_Fp16Ops_l521_31));
  always @(*) begin
    if(when_Fp16Ops_l571_15) begin
      _zz_when_Fp16Ops_l579_47 = (_zz__zz_when_Fp16Ops_l579_47 - _zz__zz_when_Fp16Ops_l579_47_1);
    end else begin
      _zz_when_Fp16Ops_l579_47 = (_zz__zz_when_Fp16Ops_l579_47_2 + _zz__zz_when_Fp16Ops_l579_47_3);
    end
  end

  assign when_Fp16Ops_l579_15 = (_zz_when_Fp16Ops_l579_47 == 27'h0);
  assign _zz_when_Fp16Ops_l609_165 = {21'd0, _zz_when_Fp16Ops_l579_47};
  assign _zz_when_Fp16Ops_l609_166 = _zz_when_Fp16Ops_l609_165[47 : 16];
  assign _zz_when_Fp16Ops_l609_167 = _zz_when_Fp16Ops_l609_166[31 : 16];
  assign _zz_when_Fp16Ops_l609_168 = (_zz_when_Fp16Ops_l609_167 == 16'h0);
  assign _zz_when_Fp16Ops_l331_195 = (_zz_when_Fp16Ops_l609_168 ? _zz_when_Fp16Ops_l609_166[15 : 0] : _zz_when_Fp16Ops_l609_167);
  assign _zz_when_Fp16Ops_l331_196 = _zz_when_Fp16Ops_l331_195[15 : 8];
  assign _zz_when_Fp16Ops_l331_197 = (_zz_when_Fp16Ops_l331_196 == 8'h0);
  assign _zz_when_Fp16Ops_l331_198 = (_zz_when_Fp16Ops_l331_197 ? _zz_when_Fp16Ops_l331_195[7 : 0] : _zz_when_Fp16Ops_l331_196);
  assign _zz_when_Fp16Ops_l331_199 = _zz_when_Fp16Ops_l331_198[7 : 4];
  assign _zz_when_Fp16Ops_l331_200 = (_zz_when_Fp16Ops_l331_199 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_201 = (_zz_when_Fp16Ops_l331_200 ? _zz_when_Fp16Ops_l331_198[3 : 0] : _zz_when_Fp16Ops_l331_199);
  assign when_Fp16Ops_l331_30 = _zz_when_Fp16Ops_l331_201[3];
  always @(*) begin
    if(when_Fp16Ops_l331_30) begin
      _zz_when_Fp16Ops_l609_169 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_30) begin
        _zz_when_Fp16Ops_l609_169 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_30) begin
          _zz_when_Fp16Ops_l609_169 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_30) begin
            _zz_when_Fp16Ops_l609_169 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_169 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_30 = _zz_when_Fp16Ops_l331_201[2];
  assign when_Fp16Ops_l335_30 = _zz_when_Fp16Ops_l331_201[1];
  assign when_Fp16Ops_l337_30 = _zz_when_Fp16Ops_l331_201[0];
  assign _zz_when_Fp16Ops_l609_170 = (_zz_when_Fp16Ops_l331_200 ? _zz__zz_when_Fp16Ops_l609_170 : _zz__zz_when_Fp16Ops_l609_170_2);
  assign _zz_when_Fp16Ops_l609_171 = (_zz_when_Fp16Ops_l331_197 ? _zz__zz_when_Fp16Ops_l609_171 : _zz__zz_when_Fp16Ops_l609_171_2);
  assign _zz_when_Fp16Ops_l331_202 = _zz_when_Fp16Ops_l609_165[15 : 0];
  assign _zz_when_Fp16Ops_l331_203 = _zz_when_Fp16Ops_l331_202[15 : 8];
  assign _zz_when_Fp16Ops_l609_172 = (_zz_when_Fp16Ops_l331_203 == 8'h0);
  assign _zz_when_Fp16Ops_l331_204 = (_zz_when_Fp16Ops_l609_172 ? _zz_when_Fp16Ops_l331_202[7 : 0] : _zz_when_Fp16Ops_l331_203);
  assign _zz_when_Fp16Ops_l331_205 = _zz_when_Fp16Ops_l331_204[7 : 4];
  assign _zz_when_Fp16Ops_l331_206 = (_zz_when_Fp16Ops_l331_205 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_207 = (_zz_when_Fp16Ops_l331_206 ? _zz_when_Fp16Ops_l331_204[3 : 0] : _zz_when_Fp16Ops_l331_205);
  assign when_Fp16Ops_l331_31 = _zz_when_Fp16Ops_l331_207[3];
  always @(*) begin
    if(when_Fp16Ops_l331_31) begin
      _zz_when_Fp16Ops_l609_173 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_31) begin
        _zz_when_Fp16Ops_l609_173 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_31) begin
          _zz_when_Fp16Ops_l609_173 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_31) begin
            _zz_when_Fp16Ops_l609_173 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l609_173 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_31 = _zz_when_Fp16Ops_l331_207[2];
  assign when_Fp16Ops_l335_31 = _zz_when_Fp16Ops_l331_207[1];
  assign when_Fp16Ops_l337_31 = _zz_when_Fp16Ops_l331_207[0];
  assign _zz_when_Fp16Ops_l609_174 = (_zz_when_Fp16Ops_l331_206 ? _zz__zz_when_Fp16Ops_l609_174 : _zz__zz_when_Fp16Ops_l609_174_2);
  assign _zz_when_Fp16Ops_l609_175 = (6'h2f - ((_zz_when_Fp16Ops_l609_166 == 32'h0) ? _zz__zz_when_Fp16Ops_l609_175 : (_zz_when_Fp16Ops_l609_168 ? _zz__zz_when_Fp16Ops_l609_175_6 : _zz__zz_when_Fp16Ops_l609_175_8)));
  assign when_Fp16Ops_l609_15 = (6'h19 < _zz_when_Fp16Ops_l609_175);
  always @(*) begin
    if(when_Fp16Ops_l609_15) begin
      _zz_when_Fp16Ops_l626_30 = (_zz_when_Fp16Ops_l579_47 >>> _zz__zz_when_Fp16Ops_l626_30);
    end else begin
      if(when_Fp16Ops_l611_15) begin
        _zz_when_Fp16Ops_l626_30 = (_zz_when_Fp16Ops_l579_47 <<< _zz__zz_when_Fp16Ops_l626_30_2);
      end else begin
        _zz_when_Fp16Ops_l626_30 = _zz_when_Fp16Ops_l579_47;
      end
    end
  end

  assign when_Fp16Ops_l611_15 = (_zz_when_Fp16Ops_l609_175 < 6'h19);
  assign _zz_when_Fp16Ops_l626_31 = (_zz__zz_when_Fp16Ops_l626_31 + _zz__zz_when_Fp16Ops_l626_31_2);
  assign when_Fp16Ops_l626_15 = _zz_when_Fp16Ops_l626_31[23];
  assign _zz_when_Fp16Ops_l632_15 = ($signed(_zz__zz_when_Fp16Ops_l632_15) + $signed(_zz__zz_when_Fp16Ops_l632_15_6));
  always @(*) begin
    if(when_Fp16Ops_l626_15) begin
      _zz_fp32_sub_r_7_1 = 23'h0;
    end else begin
      _zz_fp32_sub_r_7_1 = _zz_when_Fp16Ops_l626_31[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_15 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_15));
  assign when_Fp16Ops_l634_15 = ($signed(_zz_when_Fp16Ops_l632_15) <= $signed(10'h0));
  assign when_Fp16Ops_l520_15 = (when_Fp16Ops_l526_15 && when_Fp16Ops_l528_15);
  assign when_Fp16Ops_l530_15 = (when_Fp16Ops_l532_15 && when_Fp16Ops_l534_15);
  assign fp32_sub_r_7 = _zz_fp32_sub_r_7;
  assign _zz_fp32_mul_r_7_1 = (a_fp32_7[31] ^ b_fp32_7[31]);
  assign when_Fp16Ops_l741_14 = (((a_fp32_7[30 : 23] == 8'hff) && (a_fp32_7[22 : 0] != 23'h0)) || ((b_fp32_7[30 : 23] == 8'hff) && (b_fp32_7[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l741_14) begin
      _zz_fp32_mul_r_7 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l743_14) begin
        _zz_fp32_mul_r_7 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l745_14) begin
          _zz_fp32_mul_r_7 = {{_zz_fp32_mul_r_7_1,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l747_14) begin
            _zz_fp32_mul_r_7 = {_zz_fp32_mul_r_7_1,31'h0};
          end else begin
            if(when_Fp16Ops_l779_14) begin
              _zz_fp32_mul_r_7 = {{_zz_fp32_mul_r_7_1,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l781_14) begin
                _zz_fp32_mul_r_7 = {_zz_fp32_mul_r_7_1,31'h0};
              end else begin
                _zz_fp32_mul_r_7 = {{_zz_fp32_mul_r_7_1,_zz__zz_fp32_mul_r_7},_zz_fp32_mul_r_7_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l763_14 = ({1'b1,a_fp32_7[22 : 0]} * {1'b1,b_fp32_7[22 : 0]});
  assign when_Fp16Ops_l763_14 = _zz_when_Fp16Ops_l763_14[47];
  always @(*) begin
    if(when_Fp16Ops_l763_14) begin
      _zz_when_Fp16Ops_l776_42 = _zz_when_Fp16Ops_l763_14[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l776_42 = _zz_when_Fp16Ops_l763_14[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l763_14) begin
      _zz_when_Fp16Ops_l776_43 = _zz_when_Fp16Ops_l763_14[23];
    end else begin
      _zz_when_Fp16Ops_l776_43 = _zz_when_Fp16Ops_l763_14[22];
    end
  end

  assign _zz_when_Fp16Ops_l776_44 = (_zz__zz_when_Fp16Ops_l776_44 + _zz__zz_when_Fp16Ops_l776_44_1);
  assign when_Fp16Ops_l776_14 = _zz_when_Fp16Ops_l776_44[23];
  assign _zz_when_Fp16Ops_l779_14 = ($signed(_zz__zz_when_Fp16Ops_l779_14_1) + $signed(_zz__zz_when_Fp16Ops_l779_14_13));
  always @(*) begin
    if(when_Fp16Ops_l776_14) begin
      _zz_fp32_mul_r_7_2 = 23'h0;
    end else begin
      _zz_fp32_mul_r_7_2 = _zz_when_Fp16Ops_l776_44[22 : 0];
    end
  end

  assign when_Fp16Ops_l779_14 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l779_14));
  assign when_Fp16Ops_l781_14 = ($signed(_zz_when_Fp16Ops_l779_14) <= $signed(10'h0));
  assign when_Fp16Ops_l743_14 = ((((a_fp32_7[30 : 23] == 8'hff) && (a_fp32_7[22 : 0] == 23'h0)) && (b_fp32_7[30 : 0] == 31'h0)) || ((a_fp32_7[30 : 0] == 31'h0) && ((b_fp32_7[30 : 23] == 8'hff) && (b_fp32_7[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l745_14 = (((a_fp32_7[30 : 23] == 8'hff) && (a_fp32_7[22 : 0] == 23'h0)) || ((b_fp32_7[30 : 23] == 8'hff) && (b_fp32_7[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l747_14 = ((a_fp32_7[30 : 0] == 31'h0) || (b_fp32_7[30 : 0] == 31'h0));
  assign fp32_mul_r_7 = _zz_fp32_mul_r_7;
  assign _zz_when_Fp16Ops_l720_28 = a_fp32_7[31];
  assign _zz_when_Fp16Ops_l720_29 = b_fp32_7[31];
  assign _zz_fp32_max_r_7 = a_fp32_7[30 : 0];
  assign _zz_fp32_max_r_7_1 = b_fp32_7[30 : 0];
  assign _zz_when_Fp16Ops_l718_28 = (a_fp32_7[30 : 0] == 31'h0);
  assign _zz_when_Fp16Ops_l718_29 = (b_fp32_7[30 : 0] == 31'h0);
  assign when_Fp16Ops_l716_14 = (((a_fp32_7[30 : 23] == 8'hff) && (a_fp32_7[22 : 0] != 23'h0)) || ((b_fp32_7[30 : 23] == 8'hff) && (b_fp32_7[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l716_14) begin
      _zz_fp32_max_r_7_2 = 1'b0;
    end else begin
      if(when_Fp16Ops_l718_14) begin
        _zz_fp32_max_r_7_2 = 1'b0;
      end else begin
        if(when_Fp16Ops_l720_14) begin
          _zz_fp32_max_r_7_2 = (! (_zz_when_Fp16Ops_l718_28 && _zz_when_Fp16Ops_l718_29));
        end else begin
          if(when_Fp16Ops_l723_14) begin
            _zz_fp32_max_r_7_2 = 1'b0;
          end else begin
            if(when_Fp16Ops_l725_14) begin
              _zz_fp32_max_r_7_2 = (_zz_fp32_max_r_7_1 < _zz_fp32_max_r_7);
            end else begin
              _zz_fp32_max_r_7_2 = (_zz_fp32_max_r_7 < _zz_fp32_max_r_7_1);
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l718_14 = (_zz_when_Fp16Ops_l718_28 && _zz_when_Fp16Ops_l718_29);
  assign when_Fp16Ops_l720_14 = ((! _zz_when_Fp16Ops_l720_28) && _zz_when_Fp16Ops_l720_29);
  assign when_Fp16Ops_l723_14 = (_zz_when_Fp16Ops_l720_28 && (! _zz_when_Fp16Ops_l720_29));
  assign when_Fp16Ops_l725_14 = (! _zz_when_Fp16Ops_l720_28);
  assign fp32_max_r_7 = (_zz_fp32_max_r_7_2 ? a_fp32_7 : b_fp32_7);
  assign _zz_when_Fp16Ops_l720_30 = b_fp32_7[31];
  assign _zz_when_Fp16Ops_l720_31 = a_fp32_7[31];
  assign _zz_fp32_min_r_7 = b_fp32_7[30 : 0];
  assign _zz_fp32_min_r_7_1 = a_fp32_7[30 : 0];
  assign _zz_when_Fp16Ops_l718_30 = (b_fp32_7[30 : 0] == 31'h0);
  assign _zz_when_Fp16Ops_l718_31 = (a_fp32_7[30 : 0] == 31'h0);
  assign when_Fp16Ops_l716_15 = (((b_fp32_7[30 : 23] == 8'hff) && (b_fp32_7[22 : 0] != 23'h0)) || ((a_fp32_7[30 : 23] == 8'hff) && (a_fp32_7[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l716_15) begin
      _zz_fp32_min_r_7_2 = 1'b0;
    end else begin
      if(when_Fp16Ops_l718_15) begin
        _zz_fp32_min_r_7_2 = 1'b0;
      end else begin
        if(when_Fp16Ops_l720_15) begin
          _zz_fp32_min_r_7_2 = (! (_zz_when_Fp16Ops_l718_30 && _zz_when_Fp16Ops_l718_31));
        end else begin
          if(when_Fp16Ops_l723_15) begin
            _zz_fp32_min_r_7_2 = 1'b0;
          end else begin
            if(when_Fp16Ops_l725_15) begin
              _zz_fp32_min_r_7_2 = (_zz_fp32_min_r_7_1 < _zz_fp32_min_r_7);
            end else begin
              _zz_fp32_min_r_7_2 = (_zz_fp32_min_r_7 < _zz_fp32_min_r_7_1);
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l718_15 = (_zz_when_Fp16Ops_l718_30 && _zz_when_Fp16Ops_l718_31);
  assign when_Fp16Ops_l720_15 = ((! _zz_when_Fp16Ops_l720_30) && _zz_when_Fp16Ops_l720_31);
  assign when_Fp16Ops_l723_15 = (_zz_when_Fp16Ops_l720_30 && (! _zz_when_Fp16Ops_l720_31));
  assign when_Fp16Ops_l725_15 = (! _zz_when_Fp16Ops_l720_30);
  assign fp32_min_r_7 = (_zz_fp32_min_r_7_2 ? a_fp32_7 : b_fp32_7);
  assign _zz_fp32_scale_r_7_1 = (a_fp32_7[31] ^ b_fp32_0[31]);
  assign when_Fp16Ops_l741_15 = (((a_fp32_7[30 : 23] == 8'hff) && (a_fp32_7[22 : 0] != 23'h0)) || ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l741_15) begin
      _zz_fp32_scale_r_7 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l743_15) begin
        _zz_fp32_scale_r_7 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l745_15) begin
          _zz_fp32_scale_r_7 = {{_zz_fp32_scale_r_7_1,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l747_15) begin
            _zz_fp32_scale_r_7 = {_zz_fp32_scale_r_7_1,31'h0};
          end else begin
            if(when_Fp16Ops_l779_15) begin
              _zz_fp32_scale_r_7 = {{_zz_fp32_scale_r_7_1,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l781_15) begin
                _zz_fp32_scale_r_7 = {_zz_fp32_scale_r_7_1,31'h0};
              end else begin
                _zz_fp32_scale_r_7 = {{_zz_fp32_scale_r_7_1,_zz__zz_fp32_scale_r_7},_zz_fp32_scale_r_7_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l763_15 = ({1'b1,a_fp32_7[22 : 0]} * {1'b1,b_fp32_0[22 : 0]});
  assign when_Fp16Ops_l763_15 = _zz_when_Fp16Ops_l763_15[47];
  always @(*) begin
    if(when_Fp16Ops_l763_15) begin
      _zz_when_Fp16Ops_l776_45 = _zz_when_Fp16Ops_l763_15[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l776_45 = _zz_when_Fp16Ops_l763_15[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l763_15) begin
      _zz_when_Fp16Ops_l776_46 = _zz_when_Fp16Ops_l763_15[23];
    end else begin
      _zz_when_Fp16Ops_l776_46 = _zz_when_Fp16Ops_l763_15[22];
    end
  end

  assign _zz_when_Fp16Ops_l776_47 = (_zz__zz_when_Fp16Ops_l776_47 + _zz__zz_when_Fp16Ops_l776_47_1);
  assign when_Fp16Ops_l776_15 = _zz_when_Fp16Ops_l776_47[23];
  assign _zz_when_Fp16Ops_l779_15 = ($signed(_zz__zz_when_Fp16Ops_l779_15) + $signed(_zz__zz_when_Fp16Ops_l779_15_12));
  always @(*) begin
    if(when_Fp16Ops_l776_15) begin
      _zz_fp32_scale_r_7_2 = 23'h0;
    end else begin
      _zz_fp32_scale_r_7_2 = _zz_when_Fp16Ops_l776_47[22 : 0];
    end
  end

  assign when_Fp16Ops_l779_15 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l779_15));
  assign when_Fp16Ops_l781_15 = ($signed(_zz_when_Fp16Ops_l779_15) <= $signed(10'h0));
  assign when_Fp16Ops_l743_15 = ((((a_fp32_7[30 : 23] == 8'hff) && (a_fp32_7[22 : 0] == 23'h0)) && (b_fp32_0[30 : 0] == 31'h0)) || ((a_fp32_7[30 : 0] == 31'h0) && ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l745_15 = (((a_fp32_7[30 : 23] == 8'hff) && (a_fp32_7[22 : 0] == 23'h0)) || ((b_fp32_0[30 : 23] == 8'hff) && (b_fp32_0[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l747_15 = ((a_fp32_7[30 : 0] == 31'h0) || (b_fp32_0[30 : 0] == 31'h0));
  assign fp32_scale_r_7 = _zz_fp32_scale_r_7;
  always @(*) begin
    s0_fp32_result_0 = 32'h0;
    if((opcodeReg == OP_ADD)) begin
        s0_fp32_result_0 = fp32_add_r_0;
    end else if((opcodeReg == OP_SUB)) begin
        s0_fp32_result_0 = fp32_sub_r_0;
    end else if((opcodeReg == OP_MUL)) begin
        s0_fp32_result_0 = fp32_mul_r_0;
    end else if((opcodeReg == OP_MAX)) begin
        s0_fp32_result_0 = fp32_max_r_0;
    end else if((opcodeReg == OP_MIN)) begin
        s0_fp32_result_0 = fp32_min_r_0;
    end else if((opcodeReg == OP_ABS)) begin
        s0_fp32_result_0 = {1'b0,a_fp32_0[30 : 0]};
    end else if((opcodeReg == OP_NEG)) begin
        s0_fp32_result_0 = {(! a_fp32_0[31]),a_fp32_0[30 : 0]};
    end else if((opcodeReg == OP_SCALE)) begin
        s0_fp32_result_0 = fp32_scale_r_0;
    end
  end

  always @(*) begin
    s0_fp32_result_1 = 32'h0;
    if((opcodeReg == OP_ADD)) begin
        s0_fp32_result_1 = fp32_add_r_1;
    end else if((opcodeReg == OP_SUB)) begin
        s0_fp32_result_1 = fp32_sub_r_1;
    end else if((opcodeReg == OP_MUL)) begin
        s0_fp32_result_1 = fp32_mul_r_1;
    end else if((opcodeReg == OP_MAX)) begin
        s0_fp32_result_1 = fp32_max_r_1;
    end else if((opcodeReg == OP_MIN)) begin
        s0_fp32_result_1 = fp32_min_r_1;
    end else if((opcodeReg == OP_ABS)) begin
        s0_fp32_result_1 = {1'b0,a_fp32_1[30 : 0]};
    end else if((opcodeReg == OP_NEG)) begin
        s0_fp32_result_1 = {(! a_fp32_1[31]),a_fp32_1[30 : 0]};
    end else if((opcodeReg == OP_SCALE)) begin
        s0_fp32_result_1 = fp32_scale_r_1;
    end
  end

  always @(*) begin
    s0_fp32_result_2 = 32'h0;
    if((opcodeReg == OP_ADD)) begin
        s0_fp32_result_2 = fp32_add_r_2;
    end else if((opcodeReg == OP_SUB)) begin
        s0_fp32_result_2 = fp32_sub_r_2;
    end else if((opcodeReg == OP_MUL)) begin
        s0_fp32_result_2 = fp32_mul_r_2;
    end else if((opcodeReg == OP_MAX)) begin
        s0_fp32_result_2 = fp32_max_r_2;
    end else if((opcodeReg == OP_MIN)) begin
        s0_fp32_result_2 = fp32_min_r_2;
    end else if((opcodeReg == OP_ABS)) begin
        s0_fp32_result_2 = {1'b0,a_fp32_2[30 : 0]};
    end else if((opcodeReg == OP_NEG)) begin
        s0_fp32_result_2 = {(! a_fp32_2[31]),a_fp32_2[30 : 0]};
    end else if((opcodeReg == OP_SCALE)) begin
        s0_fp32_result_2 = fp32_scale_r_2;
    end
  end

  always @(*) begin
    s0_fp32_result_3 = 32'h0;
    if((opcodeReg == OP_ADD)) begin
        s0_fp32_result_3 = fp32_add_r_3;
    end else if((opcodeReg == OP_SUB)) begin
        s0_fp32_result_3 = fp32_sub_r_3;
    end else if((opcodeReg == OP_MUL)) begin
        s0_fp32_result_3 = fp32_mul_r_3;
    end else if((opcodeReg == OP_MAX)) begin
        s0_fp32_result_3 = fp32_max_r_3;
    end else if((opcodeReg == OP_MIN)) begin
        s0_fp32_result_3 = fp32_min_r_3;
    end else if((opcodeReg == OP_ABS)) begin
        s0_fp32_result_3 = {1'b0,a_fp32_3[30 : 0]};
    end else if((opcodeReg == OP_NEG)) begin
        s0_fp32_result_3 = {(! a_fp32_3[31]),a_fp32_3[30 : 0]};
    end else if((opcodeReg == OP_SCALE)) begin
        s0_fp32_result_3 = fp32_scale_r_3;
    end
  end

  always @(*) begin
    s0_fp32_result_4 = 32'h0;
    if((opcodeReg == OP_ADD)) begin
        s0_fp32_result_4 = fp32_add_r_4;
    end else if((opcodeReg == OP_SUB)) begin
        s0_fp32_result_4 = fp32_sub_r_4;
    end else if((opcodeReg == OP_MUL)) begin
        s0_fp32_result_4 = fp32_mul_r_4;
    end else if((opcodeReg == OP_MAX)) begin
        s0_fp32_result_4 = fp32_max_r_4;
    end else if((opcodeReg == OP_MIN)) begin
        s0_fp32_result_4 = fp32_min_r_4;
    end else if((opcodeReg == OP_ABS)) begin
        s0_fp32_result_4 = {1'b0,a_fp32_4[30 : 0]};
    end else if((opcodeReg == OP_NEG)) begin
        s0_fp32_result_4 = {(! a_fp32_4[31]),a_fp32_4[30 : 0]};
    end else if((opcodeReg == OP_SCALE)) begin
        s0_fp32_result_4 = fp32_scale_r_4;
    end
  end

  always @(*) begin
    s0_fp32_result_5 = 32'h0;
    if((opcodeReg == OP_ADD)) begin
        s0_fp32_result_5 = fp32_add_r_5;
    end else if((opcodeReg == OP_SUB)) begin
        s0_fp32_result_5 = fp32_sub_r_5;
    end else if((opcodeReg == OP_MUL)) begin
        s0_fp32_result_5 = fp32_mul_r_5;
    end else if((opcodeReg == OP_MAX)) begin
        s0_fp32_result_5 = fp32_max_r_5;
    end else if((opcodeReg == OP_MIN)) begin
        s0_fp32_result_5 = fp32_min_r_5;
    end else if((opcodeReg == OP_ABS)) begin
        s0_fp32_result_5 = {1'b0,a_fp32_5[30 : 0]};
    end else if((opcodeReg == OP_NEG)) begin
        s0_fp32_result_5 = {(! a_fp32_5[31]),a_fp32_5[30 : 0]};
    end else if((opcodeReg == OP_SCALE)) begin
        s0_fp32_result_5 = fp32_scale_r_5;
    end
  end

  always @(*) begin
    s0_fp32_result_6 = 32'h0;
    if((opcodeReg == OP_ADD)) begin
        s0_fp32_result_6 = fp32_add_r_6;
    end else if((opcodeReg == OP_SUB)) begin
        s0_fp32_result_6 = fp32_sub_r_6;
    end else if((opcodeReg == OP_MUL)) begin
        s0_fp32_result_6 = fp32_mul_r_6;
    end else if((opcodeReg == OP_MAX)) begin
        s0_fp32_result_6 = fp32_max_r_6;
    end else if((opcodeReg == OP_MIN)) begin
        s0_fp32_result_6 = fp32_min_r_6;
    end else if((opcodeReg == OP_ABS)) begin
        s0_fp32_result_6 = {1'b0,a_fp32_6[30 : 0]};
    end else if((opcodeReg == OP_NEG)) begin
        s0_fp32_result_6 = {(! a_fp32_6[31]),a_fp32_6[30 : 0]};
    end else if((opcodeReg == OP_SCALE)) begin
        s0_fp32_result_6 = fp32_scale_r_6;
    end
  end

  always @(*) begin
    s0_fp32_result_7 = 32'h0;
    if((opcodeReg == OP_ADD)) begin
        s0_fp32_result_7 = fp32_add_r_7;
    end else if((opcodeReg == OP_SUB)) begin
        s0_fp32_result_7 = fp32_sub_r_7;
    end else if((opcodeReg == OP_MUL)) begin
        s0_fp32_result_7 = fp32_mul_r_7;
    end else if((opcodeReg == OP_MAX)) begin
        s0_fp32_result_7 = fp32_max_r_7;
    end else if((opcodeReg == OP_MIN)) begin
        s0_fp32_result_7 = fp32_min_r_7;
    end else if((opcodeReg == OP_ABS)) begin
        s0_fp32_result_7 = {1'b0,a_fp32_7[30 : 0]};
    end else if((opcodeReg == OP_NEG)) begin
        s0_fp32_result_7 = {(! a_fp32_7[31]),a_fp32_7[30 : 0]};
    end else if((opcodeReg == OP_SCALE)) begin
        s0_fp32_result_7 = fp32_scale_r_7;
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
        if(when_VecAlu_l497) begin
          io_result = {{{(laneMaskReg[3] ? s1_fp32_result_3 : 32'h0),(laneMaskReg[2] ? s1_fp32_result_2 : 32'h0)},(laneMaskReg[1] ? s1_fp32_result_1 : 32'h0)},(laneMaskReg[0] ? s1_fp32_result_0 : 32'h0)};
        end else begin
          if(when_VecAlu_l505) begin
            io_result = {{{{{{_zz_io_result_24,_zz_io_result_25},(_zz_io_result_26 ? _zz_io_result_12 : _zz_io_result_27)},(laneMaskReg[3] ? _zz_io_result_9 : 16'h0)},(laneMaskReg[2] ? _zz_io_result_6 : 16'h0)},(laneMaskReg[1] ? _zz_io_result_3 : 16'h0)},(laneMaskReg[0] ? _zz_io_result : 16'h0)};
          end else begin
            io_result = {{{{{{{_zz_io_result_28,_zz_io_result_29},(_zz_io_result_30 ? s1_result_5 : _zz_io_result_31)},(laneMaskReg[4] ? s1_result_4 : 16'h0)},(laneMaskReg[3] ? s1_result_3 : 16'h0)},(laneMaskReg[2] ? s1_result_2 : 16'h0)},(laneMaskReg[1] ? s1_result_1 : 16'h0)},(laneMaskReg[0] ? s1_result_0 : 16'h0)};
          end
        end
      end
    endcase
  end

  always @(*) begin
    io_result_hi = 128'h0;
    case(state_1)
      State_IDLE : begin
      end
      State_S0 : begin
      end
      default : begin
        if(when_VecAlu_l497) begin
          io_result_hi = {{{(laneMaskReg[7] ? s1_fp32_result_7 : 32'h0),(laneMaskReg[6] ? s1_fp32_result_6 : 32'h0)},(laneMaskReg[5] ? s1_fp32_result_5 : 32'h0)},(laneMaskReg[4] ? s1_fp32_result_4 : 32'h0)};
        end else begin
          if(when_VecAlu_l505) begin
            io_result_hi = 128'h0;
          end else begin
            io_result_hi = 128'h0;
          end
        end
      end
    endcase
  end

  assign _zz_when_VecAlu_l497 = (inputFp32Reg || outputFp32Reg);
  assign when_VecAlu_l497 = (_zz_when_VecAlu_l497 && outputFp32Reg);
  assign _zz_io_result_1 = s1_fp32_result_0[31];
  assign _zz_when_Fp16Ops_l665 = s1_fp32_result_0[30 : 23];
  assign _zz_when_Fp16Ops_l682 = s1_fp32_result_0[22 : 0];
  assign when_Fp16Ops_l659 = ((s1_fp32_result_0[30 : 23] == 8'hff) && (s1_fp32_result_0[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659) begin
      _zz_io_result = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661) begin
        _zz_io_result = {{_zz_io_result_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663) begin
          _zz_io_result = {_zz_io_result_1,15'h0};
        end else begin
          if(when_Fp16Ops_l665) begin
            _zz_io_result = {_zz_io_result_1,15'h0};
          end else begin
            if(when_Fp16Ops_l688) begin
              _zz_io_result = {{_zz_io_result_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691) begin
                _zz_io_result = {_zz_io_result_1,15'h0};
              end else begin
                _zz_io_result = {{_zz_io_result_1,_zz__zz_io_result},_zz_io_result_2};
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
      _zz_io_result_2 = 10'h0;
    end else begin
      _zz_io_result_2 = _zz_when_Fp16Ops_l682_1[9 : 0];
    end
  end

  assign when_Fp16Ops_l688 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688));
  assign when_Fp16Ops_l691 = ($signed(_zz_when_Fp16Ops_l688) <= $signed(10'h0));
  assign when_Fp16Ops_l661 = ((s1_fp32_result_0[30 : 23] == 8'hff) && (s1_fp32_result_0[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663 = (s1_fp32_result_0[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665 = (_zz_when_Fp16Ops_l665 == 8'h0);
  assign _zz_io_result_4 = s1_fp32_result_1[31];
  assign _zz_when_Fp16Ops_l665_1 = s1_fp32_result_1[30 : 23];
  assign _zz_when_Fp16Ops_l682_2 = s1_fp32_result_1[22 : 0];
  assign when_Fp16Ops_l659_1 = ((s1_fp32_result_1[30 : 23] == 8'hff) && (s1_fp32_result_1[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_1) begin
      _zz_io_result_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_1) begin
        _zz_io_result_3 = {{_zz_io_result_4,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_1) begin
          _zz_io_result_3 = {_zz_io_result_4,15'h0};
        end else begin
          if(when_Fp16Ops_l665_1) begin
            _zz_io_result_3 = {_zz_io_result_4,15'h0};
          end else begin
            if(when_Fp16Ops_l688_1) begin
              _zz_io_result_3 = {{_zz_io_result_4,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_1) begin
                _zz_io_result_3 = {_zz_io_result_4,15'h0};
              end else begin
                _zz_io_result_3 = {{_zz_io_result_4,_zz__zz_io_result_3},_zz_io_result_5};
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
      _zz_io_result_5 = 10'h0;
    end else begin
      _zz_io_result_5 = _zz_when_Fp16Ops_l682_3[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_1 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_1));
  assign when_Fp16Ops_l691_1 = ($signed(_zz_when_Fp16Ops_l688_1) <= $signed(10'h0));
  assign when_Fp16Ops_l661_1 = ((s1_fp32_result_1[30 : 23] == 8'hff) && (s1_fp32_result_1[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_1 = (s1_fp32_result_1[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_1 = (_zz_when_Fp16Ops_l665_1 == 8'h0);
  assign _zz_io_result_7 = s1_fp32_result_2[31];
  assign _zz_when_Fp16Ops_l665_2 = s1_fp32_result_2[30 : 23];
  assign _zz_when_Fp16Ops_l682_4 = s1_fp32_result_2[22 : 0];
  assign when_Fp16Ops_l659_2 = ((s1_fp32_result_2[30 : 23] == 8'hff) && (s1_fp32_result_2[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_2) begin
      _zz_io_result_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_2) begin
        _zz_io_result_6 = {{_zz_io_result_7,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_2) begin
          _zz_io_result_6 = {_zz_io_result_7,15'h0};
        end else begin
          if(when_Fp16Ops_l665_2) begin
            _zz_io_result_6 = {_zz_io_result_7,15'h0};
          end else begin
            if(when_Fp16Ops_l688_2) begin
              _zz_io_result_6 = {{_zz_io_result_7,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_2) begin
                _zz_io_result_6 = {_zz_io_result_7,15'h0};
              end else begin
                _zz_io_result_6 = {{_zz_io_result_7,_zz__zz_io_result_6},_zz_io_result_8};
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
      _zz_io_result_8 = 10'h0;
    end else begin
      _zz_io_result_8 = _zz_when_Fp16Ops_l682_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_2 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_2));
  assign when_Fp16Ops_l691_2 = ($signed(_zz_when_Fp16Ops_l688_2) <= $signed(10'h0));
  assign when_Fp16Ops_l661_2 = ((s1_fp32_result_2[30 : 23] == 8'hff) && (s1_fp32_result_2[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_2 = (s1_fp32_result_2[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_2 = (_zz_when_Fp16Ops_l665_2 == 8'h0);
  assign _zz_io_result_10 = s1_fp32_result_3[31];
  assign _zz_when_Fp16Ops_l665_3 = s1_fp32_result_3[30 : 23];
  assign _zz_when_Fp16Ops_l682_6 = s1_fp32_result_3[22 : 0];
  assign when_Fp16Ops_l659_3 = ((s1_fp32_result_3[30 : 23] == 8'hff) && (s1_fp32_result_3[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_3) begin
      _zz_io_result_9 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_3) begin
        _zz_io_result_9 = {{_zz_io_result_10,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_3) begin
          _zz_io_result_9 = {_zz_io_result_10,15'h0};
        end else begin
          if(when_Fp16Ops_l665_3) begin
            _zz_io_result_9 = {_zz_io_result_10,15'h0};
          end else begin
            if(when_Fp16Ops_l688_3) begin
              _zz_io_result_9 = {{_zz_io_result_10,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_3) begin
                _zz_io_result_9 = {_zz_io_result_10,15'h0};
              end else begin
                _zz_io_result_9 = {{_zz_io_result_10,_zz__zz_io_result_9},_zz_io_result_11};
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
      _zz_io_result_11 = 10'h0;
    end else begin
      _zz_io_result_11 = _zz_when_Fp16Ops_l682_7[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_3 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_3));
  assign when_Fp16Ops_l691_3 = ($signed(_zz_when_Fp16Ops_l688_3) <= $signed(10'h0));
  assign when_Fp16Ops_l661_3 = ((s1_fp32_result_3[30 : 23] == 8'hff) && (s1_fp32_result_3[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_3 = (s1_fp32_result_3[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_3 = (_zz_when_Fp16Ops_l665_3 == 8'h0);
  assign _zz_io_result_13 = s1_fp32_result_4[31];
  assign _zz_when_Fp16Ops_l665_4 = s1_fp32_result_4[30 : 23];
  assign _zz_when_Fp16Ops_l682_8 = s1_fp32_result_4[22 : 0];
  assign when_Fp16Ops_l659_4 = ((s1_fp32_result_4[30 : 23] == 8'hff) && (s1_fp32_result_4[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_4) begin
      _zz_io_result_12 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_4) begin
        _zz_io_result_12 = {{_zz_io_result_13,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_4) begin
          _zz_io_result_12 = {_zz_io_result_13,15'h0};
        end else begin
          if(when_Fp16Ops_l665_4) begin
            _zz_io_result_12 = {_zz_io_result_13,15'h0};
          end else begin
            if(when_Fp16Ops_l688_4) begin
              _zz_io_result_12 = {{_zz_io_result_13,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_4) begin
                _zz_io_result_12 = {_zz_io_result_13,15'h0};
              end else begin
                _zz_io_result_12 = {{_zz_io_result_13,_zz__zz_io_result_12},_zz_io_result_14};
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
      _zz_io_result_14 = 10'h0;
    end else begin
      _zz_io_result_14 = _zz_when_Fp16Ops_l682_9[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_4 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_4));
  assign when_Fp16Ops_l691_4 = ($signed(_zz_when_Fp16Ops_l688_4) <= $signed(10'h0));
  assign when_Fp16Ops_l661_4 = ((s1_fp32_result_4[30 : 23] == 8'hff) && (s1_fp32_result_4[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_4 = (s1_fp32_result_4[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_4 = (_zz_when_Fp16Ops_l665_4 == 8'h0);
  assign _zz_io_result_16 = s1_fp32_result_5[31];
  assign _zz_when_Fp16Ops_l665_5 = s1_fp32_result_5[30 : 23];
  assign _zz_when_Fp16Ops_l682_10 = s1_fp32_result_5[22 : 0];
  assign when_Fp16Ops_l659_5 = ((s1_fp32_result_5[30 : 23] == 8'hff) && (s1_fp32_result_5[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_5) begin
      _zz_io_result_15 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_5) begin
        _zz_io_result_15 = {{_zz_io_result_16,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_5) begin
          _zz_io_result_15 = {_zz_io_result_16,15'h0};
        end else begin
          if(when_Fp16Ops_l665_5) begin
            _zz_io_result_15 = {_zz_io_result_16,15'h0};
          end else begin
            if(when_Fp16Ops_l688_5) begin
              _zz_io_result_15 = {{_zz_io_result_16,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_5) begin
                _zz_io_result_15 = {_zz_io_result_16,15'h0};
              end else begin
                _zz_io_result_15 = {{_zz_io_result_16,_zz__zz_io_result_15},_zz_io_result_17};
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
      _zz_io_result_17 = 10'h0;
    end else begin
      _zz_io_result_17 = _zz_when_Fp16Ops_l682_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_5 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_5));
  assign when_Fp16Ops_l691_5 = ($signed(_zz_when_Fp16Ops_l688_5) <= $signed(10'h0));
  assign when_Fp16Ops_l661_5 = ((s1_fp32_result_5[30 : 23] == 8'hff) && (s1_fp32_result_5[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_5 = (s1_fp32_result_5[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_5 = (_zz_when_Fp16Ops_l665_5 == 8'h0);
  assign _zz_io_result_19 = s1_fp32_result_6[31];
  assign _zz_when_Fp16Ops_l665_6 = s1_fp32_result_6[30 : 23];
  assign _zz_when_Fp16Ops_l682_12 = s1_fp32_result_6[22 : 0];
  assign when_Fp16Ops_l659_6 = ((s1_fp32_result_6[30 : 23] == 8'hff) && (s1_fp32_result_6[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_6) begin
      _zz_io_result_18 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_6) begin
        _zz_io_result_18 = {{_zz_io_result_19,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_6) begin
          _zz_io_result_18 = {_zz_io_result_19,15'h0};
        end else begin
          if(when_Fp16Ops_l665_6) begin
            _zz_io_result_18 = {_zz_io_result_19,15'h0};
          end else begin
            if(when_Fp16Ops_l688_6) begin
              _zz_io_result_18 = {{_zz_io_result_19,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_6) begin
                _zz_io_result_18 = {_zz_io_result_19,15'h0};
              end else begin
                _zz_io_result_18 = {{_zz_io_result_19,_zz__zz_io_result_18},_zz_io_result_20};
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
      _zz_io_result_20 = 10'h0;
    end else begin
      _zz_io_result_20 = _zz_when_Fp16Ops_l682_13[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_6 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_6));
  assign when_Fp16Ops_l691_6 = ($signed(_zz_when_Fp16Ops_l688_6) <= $signed(10'h0));
  assign when_Fp16Ops_l661_6 = ((s1_fp32_result_6[30 : 23] == 8'hff) && (s1_fp32_result_6[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_6 = (s1_fp32_result_6[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_6 = (_zz_when_Fp16Ops_l665_6 == 8'h0);
  assign _zz_io_result_22 = s1_fp32_result_7[31];
  assign _zz_when_Fp16Ops_l665_7 = s1_fp32_result_7[30 : 23];
  assign _zz_when_Fp16Ops_l682_14 = s1_fp32_result_7[22 : 0];
  assign when_Fp16Ops_l659_7 = ((s1_fp32_result_7[30 : 23] == 8'hff) && (s1_fp32_result_7[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_7) begin
      _zz_io_result_21 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_7) begin
        _zz_io_result_21 = {{_zz_io_result_22,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_7) begin
          _zz_io_result_21 = {_zz_io_result_22,15'h0};
        end else begin
          if(when_Fp16Ops_l665_7) begin
            _zz_io_result_21 = {_zz_io_result_22,15'h0};
          end else begin
            if(when_Fp16Ops_l688_7) begin
              _zz_io_result_21 = {{_zz_io_result_22,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_7) begin
                _zz_io_result_21 = {_zz_io_result_22,15'h0};
              end else begin
                _zz_io_result_21 = {{_zz_io_result_22,_zz__zz_io_result_21},_zz_io_result_23};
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
      _zz_io_result_23 = 10'h0;
    end else begin
      _zz_io_result_23 = _zz_when_Fp16Ops_l682_15[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_7 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_7));
  assign when_Fp16Ops_l691_7 = ($signed(_zz_when_Fp16Ops_l688_7) <= $signed(10'h0));
  assign when_Fp16Ops_l661_7 = ((s1_fp32_result_7[30 : 23] == 8'hff) && (s1_fp32_result_7[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_7 = (s1_fp32_result_7[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_7 = (_zz_when_Fp16Ops_l665_7 == 8'h0);
  assign when_VecAlu_l505 = (_zz_when_VecAlu_l497 && (! outputFp32Reg));
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      state_1 <= State_IDLE;
      opcodeReg <= 4'b0000;
      laneMaskReg <= 8'h0;
      inputAReg <= 128'h0;
      inputBReg <= 128'h0;
      inputFp32Reg <= 1'b0;
      outputFp32Reg <= 1'b0;
      inputAHiReg <= 128'h0;
      inputBHiReg <= 128'h0;
      s1_result_0 <= 16'h0;
      s1_result_1 <= 16'h0;
      s1_result_2 <= 16'h0;
      s1_result_3 <= 16'h0;
      s1_result_4 <= 16'h0;
      s1_result_5 <= 16'h0;
      s1_result_6 <= 16'h0;
      s1_result_7 <= 16'h0;
      s1_fp32_result_0 <= 32'h0;
      s1_fp32_result_1 <= 32'h0;
      s1_fp32_result_2 <= 32'h0;
      s1_fp32_result_3 <= 32'h0;
      s1_fp32_result_4 <= 32'h0;
      s1_fp32_result_5 <= 32'h0;
      s1_fp32_result_6 <= 32'h0;
      s1_fp32_result_7 <= 32'h0;
    end else begin
      case(state_1)
        State_IDLE : begin
          if(io_start) begin
            opcodeReg <= io_opcode;
            laneMaskReg <= io_lane_mask;
            inputAReg <= io_a_data;
            inputBReg <= io_b_data;
            inputFp32Reg <= io_input_fp32;
            outputFp32Reg <= io_output_fp32;
            inputAHiReg <= io_a_data_hi;
            inputBHiReg <= io_b_data_hi;
            state_1 <= State_S0;
          end
        end
        State_S0 : begin
          s1_result_0 <= s0_result_0;
          s1_fp32_result_0 <= s0_fp32_result_0;
          s1_result_1 <= s0_result_1;
          s1_fp32_result_1 <= s0_fp32_result_1;
          s1_result_2 <= s0_result_2;
          s1_fp32_result_2 <= s0_fp32_result_2;
          s1_result_3 <= s0_result_3;
          s1_fp32_result_3 <= s0_fp32_result_3;
          s1_result_4 <= s0_result_4;
          s1_fp32_result_4 <= s0_fp32_result_4;
          s1_result_5 <= s0_result_5;
          s1_fp32_result_5 <= s0_fp32_result_5;
          s1_result_6 <= s0_result_6;
          s1_fp32_result_6 <= s0_fp32_result_6;
          s1_result_7 <= s0_result_7;
          s1_fp32_result_7 <= s0_fp32_result_7;
          state_1 <= State_S1;
        end
        default : begin
          state_1 <= State_IDLE;
        end
      endcase
    end
  end


endmodule
