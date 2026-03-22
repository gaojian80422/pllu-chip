// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : VecAlu
// Git hash  : 6764b6c0cfdde32d2ee12cdf7d0a255187965f2c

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
  wire       [4:0]    _zz_when_VecAlu_l166_32;
  wire       [4:0]    _zz_when_VecAlu_l166_33;
  wire       [9:0]    _zz_when_VecAlu_l166_34;
  wire       [9:0]    _zz_when_VecAlu_l166_35;
  wire       [4:0]    _zz_when_VecAlu_l166_36;
  wire       [4:0]    _zz_when_VecAlu_l166_37;
  wire       [9:0]    _zz_when_VecAlu_l166_38;
  wire       [9:0]    _zz_when_VecAlu_l166_39;
  wire                _zz_when_VecAlu_l166_40;
  wire                _zz_when_VecAlu_l166_41;
  wire                _zz_when_VecAlu_l166_42;
  wire                _zz_when_VecAlu_l166_43;
  wire       [4:0]    _zz_when_VecAlu_l168_32;
  wire       [4:0]    _zz_when_VecAlu_l168_33;
  wire       [9:0]    _zz_when_VecAlu_l168_34;
  wire       [9:0]    _zz_when_VecAlu_l168_35;
  wire       [4:0]    _zz_when_VecAlu_l168_36;
  wire       [4:0]    _zz_when_VecAlu_l168_37;
  wire       [9:0]    _zz_when_VecAlu_l168_38;
  wire       [9:0]    _zz_when_VecAlu_l168_39;
  wire                _zz_when_VecAlu_l168_40;
  wire                _zz_when_VecAlu_l168_41;
  wire                _zz_when_VecAlu_l168_42;
  wire                _zz_when_VecAlu_l168_43;
  wire       [4:0]    _zz_when_VecAlu_l166_1_1;
  wire       [4:0]    _zz_when_VecAlu_l166_1_2;
  wire       [9:0]    _zz_when_VecAlu_l166_1_3;
  wire       [9:0]    _zz_when_VecAlu_l166_1_4;
  wire       [4:0]    _zz_when_VecAlu_l166_1_5;
  wire       [4:0]    _zz_when_VecAlu_l166_1_6;
  wire       [9:0]    _zz_when_VecAlu_l166_1_7;
  wire       [9:0]    _zz_when_VecAlu_l166_1_8;
  wire                _zz_when_VecAlu_l166_1_9;
  wire                _zz_when_VecAlu_l166_1_10;
  wire                _zz_when_VecAlu_l166_1_11;
  wire                _zz_when_VecAlu_l166_1_12;
  wire       [4:0]    _zz_when_VecAlu_l168_1_1;
  wire       [4:0]    _zz_when_VecAlu_l168_1_2;
  wire       [9:0]    _zz_when_VecAlu_l168_1_3;
  wire       [9:0]    _zz_when_VecAlu_l168_1_4;
  wire       [4:0]    _zz_when_VecAlu_l168_1_5;
  wire       [4:0]    _zz_when_VecAlu_l168_1_6;
  wire       [9:0]    _zz_when_VecAlu_l168_1_7;
  wire       [9:0]    _zz_when_VecAlu_l168_1_8;
  wire                _zz_when_VecAlu_l168_1_9;
  wire                _zz_when_VecAlu_l168_1_10;
  wire                _zz_when_VecAlu_l168_1_11;
  wire                _zz_when_VecAlu_l168_1_12;
  wire       [4:0]    _zz_when_VecAlu_l166_2_1;
  wire       [4:0]    _zz_when_VecAlu_l166_2_2;
  wire       [9:0]    _zz_when_VecAlu_l166_2_3;
  wire       [9:0]    _zz_when_VecAlu_l166_2_4;
  wire       [4:0]    _zz_when_VecAlu_l166_2_5;
  wire       [4:0]    _zz_when_VecAlu_l166_2_6;
  wire       [9:0]    _zz_when_VecAlu_l166_2_7;
  wire       [9:0]    _zz_when_VecAlu_l166_2_8;
  wire                _zz_when_VecAlu_l166_2_9;
  wire                _zz_when_VecAlu_l166_2_10;
  wire                _zz_when_VecAlu_l166_2_11;
  wire                _zz_when_VecAlu_l166_2_12;
  wire       [4:0]    _zz_when_VecAlu_l168_2_1;
  wire       [4:0]    _zz_when_VecAlu_l168_2_2;
  wire       [9:0]    _zz_when_VecAlu_l168_2_3;
  wire       [9:0]    _zz_when_VecAlu_l168_2_4;
  wire       [4:0]    _zz_when_VecAlu_l168_2_5;
  wire       [4:0]    _zz_when_VecAlu_l168_2_6;
  wire       [9:0]    _zz_when_VecAlu_l168_2_7;
  wire       [9:0]    _zz_when_VecAlu_l168_2_8;
  wire                _zz_when_VecAlu_l168_2_9;
  wire                _zz_when_VecAlu_l168_2_10;
  wire                _zz_when_VecAlu_l168_2_11;
  wire                _zz_when_VecAlu_l168_2_12;
  wire       [4:0]    _zz_when_VecAlu_l166_3_1;
  wire       [4:0]    _zz_when_VecAlu_l166_3_2;
  wire       [9:0]    _zz_when_VecAlu_l166_3_3;
  wire       [9:0]    _zz_when_VecAlu_l166_3_4;
  wire       [4:0]    _zz_when_VecAlu_l166_3_5;
  wire       [4:0]    _zz_when_VecAlu_l166_3_6;
  wire       [9:0]    _zz_when_VecAlu_l166_3_7;
  wire       [9:0]    _zz_when_VecAlu_l166_3_8;
  wire                _zz_when_VecAlu_l166_3_9;
  wire                _zz_when_VecAlu_l166_3_10;
  wire                _zz_when_VecAlu_l166_3_11;
  wire                _zz_when_VecAlu_l166_3_12;
  wire       [4:0]    _zz_when_VecAlu_l168_3_1;
  wire       [4:0]    _zz_when_VecAlu_l168_3_2;
  wire       [9:0]    _zz_when_VecAlu_l168_3_3;
  wire       [9:0]    _zz_when_VecAlu_l168_3_4;
  wire       [4:0]    _zz_when_VecAlu_l168_3_5;
  wire       [4:0]    _zz_when_VecAlu_l168_3_6;
  wire       [9:0]    _zz_when_VecAlu_l168_3_7;
  wire       [9:0]    _zz_when_VecAlu_l168_3_8;
  wire                _zz_when_VecAlu_l168_3_9;
  wire                _zz_when_VecAlu_l168_3_10;
  wire                _zz_when_VecAlu_l168_3_11;
  wire                _zz_when_VecAlu_l168_3_12;
  wire       [4:0]    _zz_when_VecAlu_l166_4_1;
  wire       [4:0]    _zz_when_VecAlu_l166_4_2;
  wire       [9:0]    _zz_when_VecAlu_l166_4_3;
  wire       [9:0]    _zz_when_VecAlu_l166_4_4;
  wire       [4:0]    _zz_when_VecAlu_l166_4_5;
  wire       [4:0]    _zz_when_VecAlu_l166_4_6;
  wire       [9:0]    _zz_when_VecAlu_l166_4_7;
  wire       [9:0]    _zz_when_VecAlu_l166_4_8;
  wire                _zz_when_VecAlu_l166_4_9;
  wire                _zz_when_VecAlu_l166_4_10;
  wire                _zz_when_VecAlu_l166_4_11;
  wire                _zz_when_VecAlu_l166_4_12;
  wire       [4:0]    _zz_when_VecAlu_l168_4_1;
  wire       [4:0]    _zz_when_VecAlu_l168_4_2;
  wire       [9:0]    _zz_when_VecAlu_l168_4_3;
  wire       [9:0]    _zz_when_VecAlu_l168_4_4;
  wire       [4:0]    _zz_when_VecAlu_l168_4_5;
  wire       [4:0]    _zz_when_VecAlu_l168_4_6;
  wire       [9:0]    _zz_when_VecAlu_l168_4_7;
  wire       [9:0]    _zz_when_VecAlu_l168_4_8;
  wire                _zz_when_VecAlu_l168_4_9;
  wire                _zz_when_VecAlu_l168_4_10;
  wire                _zz_when_VecAlu_l168_4_11;
  wire                _zz_when_VecAlu_l168_4_12;
  wire       [4:0]    _zz_when_VecAlu_l166_5_1;
  wire       [4:0]    _zz_when_VecAlu_l166_5_2;
  wire       [9:0]    _zz_when_VecAlu_l166_5_3;
  wire       [9:0]    _zz_when_VecAlu_l166_5_4;
  wire       [4:0]    _zz_when_VecAlu_l166_5_5;
  wire       [4:0]    _zz_when_VecAlu_l166_5_6;
  wire       [9:0]    _zz_when_VecAlu_l166_5_7;
  wire       [9:0]    _zz_when_VecAlu_l166_5_8;
  wire                _zz_when_VecAlu_l166_5_9;
  wire                _zz_when_VecAlu_l166_5_10;
  wire                _zz_when_VecAlu_l166_5_11;
  wire                _zz_when_VecAlu_l166_5_12;
  wire       [4:0]    _zz_when_VecAlu_l168_5_1;
  wire       [4:0]    _zz_when_VecAlu_l168_5_2;
  wire       [9:0]    _zz_when_VecAlu_l168_5_3;
  wire       [9:0]    _zz_when_VecAlu_l168_5_4;
  wire       [4:0]    _zz_when_VecAlu_l168_5_5;
  wire       [4:0]    _zz_when_VecAlu_l168_5_6;
  wire       [9:0]    _zz_when_VecAlu_l168_5_7;
  wire       [9:0]    _zz_when_VecAlu_l168_5_8;
  wire                _zz_when_VecAlu_l168_5_9;
  wire                _zz_when_VecAlu_l168_5_10;
  wire                _zz_when_VecAlu_l168_5_11;
  wire                _zz_when_VecAlu_l168_5_12;
  wire       [4:0]    _zz_when_VecAlu_l166_6_1;
  wire       [4:0]    _zz_when_VecAlu_l166_6_2;
  wire       [9:0]    _zz_when_VecAlu_l166_6_3;
  wire       [9:0]    _zz_when_VecAlu_l166_6_4;
  wire       [4:0]    _zz_when_VecAlu_l166_6_5;
  wire       [4:0]    _zz_when_VecAlu_l166_6_6;
  wire       [9:0]    _zz_when_VecAlu_l166_6_7;
  wire       [9:0]    _zz_when_VecAlu_l166_6_8;
  wire                _zz_when_VecAlu_l166_6_9;
  wire                _zz_when_VecAlu_l166_6_10;
  wire                _zz_when_VecAlu_l166_6_11;
  wire                _zz_when_VecAlu_l166_6_12;
  wire       [4:0]    _zz_when_VecAlu_l168_6_1;
  wire       [4:0]    _zz_when_VecAlu_l168_6_2;
  wire       [9:0]    _zz_when_VecAlu_l168_6_3;
  wire       [9:0]    _zz_when_VecAlu_l168_6_4;
  wire       [4:0]    _zz_when_VecAlu_l168_6_5;
  wire       [4:0]    _zz_when_VecAlu_l168_6_6;
  wire       [9:0]    _zz_when_VecAlu_l168_6_7;
  wire       [9:0]    _zz_when_VecAlu_l168_6_8;
  wire                _zz_when_VecAlu_l168_6_9;
  wire                _zz_when_VecAlu_l168_6_10;
  wire                _zz_when_VecAlu_l168_6_11;
  wire                _zz_when_VecAlu_l168_6_12;
  wire       [4:0]    _zz_when_VecAlu_l166_7_1;
  wire       [4:0]    _zz_when_VecAlu_l166_7_2;
  wire       [9:0]    _zz_when_VecAlu_l166_7_3;
  wire       [9:0]    _zz_when_VecAlu_l166_7_4;
  wire       [4:0]    _zz_when_VecAlu_l166_7_5;
  wire       [4:0]    _zz_when_VecAlu_l166_7_6;
  wire       [9:0]    _zz_when_VecAlu_l166_7_7;
  wire       [9:0]    _zz_when_VecAlu_l166_7_8;
  wire                _zz_when_VecAlu_l166_7_9;
  wire                _zz_when_VecAlu_l166_7_10;
  wire                _zz_when_VecAlu_l166_7_11;
  wire                _zz_when_VecAlu_l166_7_12;
  wire       [4:0]    _zz_when_VecAlu_l168_7_1;
  wire       [4:0]    _zz_when_VecAlu_l168_7_2;
  wire       [9:0]    _zz_when_VecAlu_l168_7_3;
  wire       [9:0]    _zz_when_VecAlu_l168_7_4;
  wire       [4:0]    _zz_when_VecAlu_l168_7_5;
  wire       [4:0]    _zz_when_VecAlu_l168_7_6;
  wire       [9:0]    _zz_when_VecAlu_l168_7_7;
  wire       [9:0]    _zz_when_VecAlu_l168_7_8;
  wire                _zz_when_VecAlu_l168_7_9;
  wire                _zz_when_VecAlu_l168_7_10;
  wire                _zz_when_VecAlu_l168_7_11;
  wire                _zz_when_VecAlu_l168_7_12;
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
  `ifndef SYNTHESIS
  reg [31:0] state_1_string;
  `endif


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
  assign _zz_when_VecAlu_l166_32 = b_lanes_0[14 : 10];
  assign _zz_when_VecAlu_l166_33 = 5'h1f;
  assign _zz_when_VecAlu_l166_34 = b_lanes_0[9 : 0];
  assign _zz_when_VecAlu_l166_35 = 10'h0;
  assign _zz_when_VecAlu_l166_36 = a_lanes_0[14 : 10];
  assign _zz_when_VecAlu_l166_37 = 5'h1f;
  assign _zz_when_VecAlu_l166_38 = a_lanes_0[9 : 0];
  assign _zz_when_VecAlu_l166_39 = 10'h0;
  assign _zz_when_VecAlu_l166_40 = ((! _zz_when_VecAlu_l166) && _zz_when_VecAlu_l166_1);
  assign _zz_when_VecAlu_l166_41 = (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_0[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l166_42 = ((! _zz_when_VecAlu_l166) && (! _zz_when_VecAlu_l166_1));
  assign _zz_when_VecAlu_l166_43 = (_zz_when_VecAlu_l166_3 < _zz_when_VecAlu_l166_2);
  assign _zz_when_VecAlu_l168_32 = a_lanes_0[14 : 10];
  assign _zz_when_VecAlu_l168_33 = 5'h1f;
  assign _zz_when_VecAlu_l168_34 = a_lanes_0[9 : 0];
  assign _zz_when_VecAlu_l168_35 = 10'h0;
  assign _zz_when_VecAlu_l168_36 = b_lanes_1[14 : 10];
  assign _zz_when_VecAlu_l168_37 = 5'h1f;
  assign _zz_when_VecAlu_l168_38 = b_lanes_1[9 : 0];
  assign _zz_when_VecAlu_l168_39 = 10'h0;
  assign _zz_when_VecAlu_l168_40 = ((! _zz_when_VecAlu_l168) && _zz_when_VecAlu_l168_1);
  assign _zz_when_VecAlu_l168_41 = (! ((a_lanes_0[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l168_42 = ((! _zz_when_VecAlu_l168) && (! _zz_when_VecAlu_l168_1));
  assign _zz_when_VecAlu_l168_43 = (_zz_when_VecAlu_l168_3 < _zz_when_VecAlu_l168_2);
  assign _zz_when_VecAlu_l166_1_1 = b_lanes_0[14 : 10];
  assign _zz_when_VecAlu_l166_1_2 = 5'h1f;
  assign _zz_when_VecAlu_l166_1_3 = b_lanes_0[9 : 0];
  assign _zz_when_VecAlu_l166_1_4 = 10'h0;
  assign _zz_when_VecAlu_l166_1_5 = a_lanes_1[14 : 10];
  assign _zz_when_VecAlu_l166_1_6 = 5'h1f;
  assign _zz_when_VecAlu_l166_1_7 = a_lanes_1[9 : 0];
  assign _zz_when_VecAlu_l166_1_8 = 10'h0;
  assign _zz_when_VecAlu_l166_1_9 = ((! _zz_when_VecAlu_l166_4) && _zz_when_VecAlu_l166_5);
  assign _zz_when_VecAlu_l166_1_10 = (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_1[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l166_1_11 = ((! _zz_when_VecAlu_l166_4) && (! _zz_when_VecAlu_l166_5));
  assign _zz_when_VecAlu_l166_1_12 = (_zz_when_VecAlu_l166_7 < _zz_when_VecAlu_l166_6);
  assign _zz_when_VecAlu_l168_1_1 = a_lanes_1[14 : 10];
  assign _zz_when_VecAlu_l168_1_2 = 5'h1f;
  assign _zz_when_VecAlu_l168_1_3 = a_lanes_1[9 : 0];
  assign _zz_when_VecAlu_l168_1_4 = 10'h0;
  assign _zz_when_VecAlu_l168_1_5 = b_lanes_1[14 : 10];
  assign _zz_when_VecAlu_l168_1_6 = 5'h1f;
  assign _zz_when_VecAlu_l168_1_7 = b_lanes_1[9 : 0];
  assign _zz_when_VecAlu_l168_1_8 = 10'h0;
  assign _zz_when_VecAlu_l168_1_9 = ((! _zz_when_VecAlu_l168_4) && _zz_when_VecAlu_l168_5);
  assign _zz_when_VecAlu_l168_1_10 = (! ((a_lanes_1[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l168_1_11 = ((! _zz_when_VecAlu_l168_4) && (! _zz_when_VecAlu_l168_5));
  assign _zz_when_VecAlu_l168_1_12 = (_zz_when_VecAlu_l168_7 < _zz_when_VecAlu_l168_6);
  assign _zz_when_VecAlu_l166_2_1 = b_lanes_0[14 : 10];
  assign _zz_when_VecAlu_l166_2_2 = 5'h1f;
  assign _zz_when_VecAlu_l166_2_3 = b_lanes_0[9 : 0];
  assign _zz_when_VecAlu_l166_2_4 = 10'h0;
  assign _zz_when_VecAlu_l166_2_5 = a_lanes_2[14 : 10];
  assign _zz_when_VecAlu_l166_2_6 = 5'h1f;
  assign _zz_when_VecAlu_l166_2_7 = a_lanes_2[9 : 0];
  assign _zz_when_VecAlu_l166_2_8 = 10'h0;
  assign _zz_when_VecAlu_l166_2_9 = ((! _zz_when_VecAlu_l166_8) && _zz_when_VecAlu_l166_9);
  assign _zz_when_VecAlu_l166_2_10 = (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_2[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l166_2_11 = ((! _zz_when_VecAlu_l166_8) && (! _zz_when_VecAlu_l166_9));
  assign _zz_when_VecAlu_l166_2_12 = (_zz_when_VecAlu_l166_11 < _zz_when_VecAlu_l166_10);
  assign _zz_when_VecAlu_l168_2_1 = a_lanes_2[14 : 10];
  assign _zz_when_VecAlu_l168_2_2 = 5'h1f;
  assign _zz_when_VecAlu_l168_2_3 = a_lanes_2[9 : 0];
  assign _zz_when_VecAlu_l168_2_4 = 10'h0;
  assign _zz_when_VecAlu_l168_2_5 = b_lanes_1[14 : 10];
  assign _zz_when_VecAlu_l168_2_6 = 5'h1f;
  assign _zz_when_VecAlu_l168_2_7 = b_lanes_1[9 : 0];
  assign _zz_when_VecAlu_l168_2_8 = 10'h0;
  assign _zz_when_VecAlu_l168_2_9 = ((! _zz_when_VecAlu_l168_8) && _zz_when_VecAlu_l168_9);
  assign _zz_when_VecAlu_l168_2_10 = (! ((a_lanes_2[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l168_2_11 = ((! _zz_when_VecAlu_l168_8) && (! _zz_when_VecAlu_l168_9));
  assign _zz_when_VecAlu_l168_2_12 = (_zz_when_VecAlu_l168_11 < _zz_when_VecAlu_l168_10);
  assign _zz_when_VecAlu_l166_3_1 = b_lanes_0[14 : 10];
  assign _zz_when_VecAlu_l166_3_2 = 5'h1f;
  assign _zz_when_VecAlu_l166_3_3 = b_lanes_0[9 : 0];
  assign _zz_when_VecAlu_l166_3_4 = 10'h0;
  assign _zz_when_VecAlu_l166_3_5 = a_lanes_3[14 : 10];
  assign _zz_when_VecAlu_l166_3_6 = 5'h1f;
  assign _zz_when_VecAlu_l166_3_7 = a_lanes_3[9 : 0];
  assign _zz_when_VecAlu_l166_3_8 = 10'h0;
  assign _zz_when_VecAlu_l166_3_9 = ((! _zz_when_VecAlu_l166_12) && _zz_when_VecAlu_l166_13);
  assign _zz_when_VecAlu_l166_3_10 = (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_3[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l166_3_11 = ((! _zz_when_VecAlu_l166_12) && (! _zz_when_VecAlu_l166_13));
  assign _zz_when_VecAlu_l166_3_12 = (_zz_when_VecAlu_l166_15 < _zz_when_VecAlu_l166_14);
  assign _zz_when_VecAlu_l168_3_1 = a_lanes_3[14 : 10];
  assign _zz_when_VecAlu_l168_3_2 = 5'h1f;
  assign _zz_when_VecAlu_l168_3_3 = a_lanes_3[9 : 0];
  assign _zz_when_VecAlu_l168_3_4 = 10'h0;
  assign _zz_when_VecAlu_l168_3_5 = b_lanes_1[14 : 10];
  assign _zz_when_VecAlu_l168_3_6 = 5'h1f;
  assign _zz_when_VecAlu_l168_3_7 = b_lanes_1[9 : 0];
  assign _zz_when_VecAlu_l168_3_8 = 10'h0;
  assign _zz_when_VecAlu_l168_3_9 = ((! _zz_when_VecAlu_l168_12) && _zz_when_VecAlu_l168_13);
  assign _zz_when_VecAlu_l168_3_10 = (! ((a_lanes_3[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l168_3_11 = ((! _zz_when_VecAlu_l168_12) && (! _zz_when_VecAlu_l168_13));
  assign _zz_when_VecAlu_l168_3_12 = (_zz_when_VecAlu_l168_15 < _zz_when_VecAlu_l168_14);
  assign _zz_when_VecAlu_l166_4_1 = b_lanes_0[14 : 10];
  assign _zz_when_VecAlu_l166_4_2 = 5'h1f;
  assign _zz_when_VecAlu_l166_4_3 = b_lanes_0[9 : 0];
  assign _zz_when_VecAlu_l166_4_4 = 10'h0;
  assign _zz_when_VecAlu_l166_4_5 = a_lanes_4[14 : 10];
  assign _zz_when_VecAlu_l166_4_6 = 5'h1f;
  assign _zz_when_VecAlu_l166_4_7 = a_lanes_4[9 : 0];
  assign _zz_when_VecAlu_l166_4_8 = 10'h0;
  assign _zz_when_VecAlu_l166_4_9 = ((! _zz_when_VecAlu_l166_16) && _zz_when_VecAlu_l166_17);
  assign _zz_when_VecAlu_l166_4_10 = (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_4[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l166_4_11 = ((! _zz_when_VecAlu_l166_16) && (! _zz_when_VecAlu_l166_17));
  assign _zz_when_VecAlu_l166_4_12 = (_zz_when_VecAlu_l166_19 < _zz_when_VecAlu_l166_18);
  assign _zz_when_VecAlu_l168_4_1 = a_lanes_4[14 : 10];
  assign _zz_when_VecAlu_l168_4_2 = 5'h1f;
  assign _zz_when_VecAlu_l168_4_3 = a_lanes_4[9 : 0];
  assign _zz_when_VecAlu_l168_4_4 = 10'h0;
  assign _zz_when_VecAlu_l168_4_5 = b_lanes_1[14 : 10];
  assign _zz_when_VecAlu_l168_4_6 = 5'h1f;
  assign _zz_when_VecAlu_l168_4_7 = b_lanes_1[9 : 0];
  assign _zz_when_VecAlu_l168_4_8 = 10'h0;
  assign _zz_when_VecAlu_l168_4_9 = ((! _zz_when_VecAlu_l168_16) && _zz_when_VecAlu_l168_17);
  assign _zz_when_VecAlu_l168_4_10 = (! ((a_lanes_4[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l168_4_11 = ((! _zz_when_VecAlu_l168_16) && (! _zz_when_VecAlu_l168_17));
  assign _zz_when_VecAlu_l168_4_12 = (_zz_when_VecAlu_l168_19 < _zz_when_VecAlu_l168_18);
  assign _zz_when_VecAlu_l166_5_1 = b_lanes_0[14 : 10];
  assign _zz_when_VecAlu_l166_5_2 = 5'h1f;
  assign _zz_when_VecAlu_l166_5_3 = b_lanes_0[9 : 0];
  assign _zz_when_VecAlu_l166_5_4 = 10'h0;
  assign _zz_when_VecAlu_l166_5_5 = a_lanes_5[14 : 10];
  assign _zz_when_VecAlu_l166_5_6 = 5'h1f;
  assign _zz_when_VecAlu_l166_5_7 = a_lanes_5[9 : 0];
  assign _zz_when_VecAlu_l166_5_8 = 10'h0;
  assign _zz_when_VecAlu_l166_5_9 = ((! _zz_when_VecAlu_l166_20) && _zz_when_VecAlu_l166_21);
  assign _zz_when_VecAlu_l166_5_10 = (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_5[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l166_5_11 = ((! _zz_when_VecAlu_l166_20) && (! _zz_when_VecAlu_l166_21));
  assign _zz_when_VecAlu_l166_5_12 = (_zz_when_VecAlu_l166_23 < _zz_when_VecAlu_l166_22);
  assign _zz_when_VecAlu_l168_5_1 = a_lanes_5[14 : 10];
  assign _zz_when_VecAlu_l168_5_2 = 5'h1f;
  assign _zz_when_VecAlu_l168_5_3 = a_lanes_5[9 : 0];
  assign _zz_when_VecAlu_l168_5_4 = 10'h0;
  assign _zz_when_VecAlu_l168_5_5 = b_lanes_1[14 : 10];
  assign _zz_when_VecAlu_l168_5_6 = 5'h1f;
  assign _zz_when_VecAlu_l168_5_7 = b_lanes_1[9 : 0];
  assign _zz_when_VecAlu_l168_5_8 = 10'h0;
  assign _zz_when_VecAlu_l168_5_9 = ((! _zz_when_VecAlu_l168_20) && _zz_when_VecAlu_l168_21);
  assign _zz_when_VecAlu_l168_5_10 = (! ((a_lanes_5[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l168_5_11 = ((! _zz_when_VecAlu_l168_20) && (! _zz_when_VecAlu_l168_21));
  assign _zz_when_VecAlu_l168_5_12 = (_zz_when_VecAlu_l168_23 < _zz_when_VecAlu_l168_22);
  assign _zz_when_VecAlu_l166_6_1 = b_lanes_0[14 : 10];
  assign _zz_when_VecAlu_l166_6_2 = 5'h1f;
  assign _zz_when_VecAlu_l166_6_3 = b_lanes_0[9 : 0];
  assign _zz_when_VecAlu_l166_6_4 = 10'h0;
  assign _zz_when_VecAlu_l166_6_5 = a_lanes_6[14 : 10];
  assign _zz_when_VecAlu_l166_6_6 = 5'h1f;
  assign _zz_when_VecAlu_l166_6_7 = a_lanes_6[9 : 0];
  assign _zz_when_VecAlu_l166_6_8 = 10'h0;
  assign _zz_when_VecAlu_l166_6_9 = ((! _zz_when_VecAlu_l166_24) && _zz_when_VecAlu_l166_25);
  assign _zz_when_VecAlu_l166_6_10 = (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_6[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l166_6_11 = ((! _zz_when_VecAlu_l166_24) && (! _zz_when_VecAlu_l166_25));
  assign _zz_when_VecAlu_l166_6_12 = (_zz_when_VecAlu_l166_27 < _zz_when_VecAlu_l166_26);
  assign _zz_when_VecAlu_l168_6_1 = a_lanes_6[14 : 10];
  assign _zz_when_VecAlu_l168_6_2 = 5'h1f;
  assign _zz_when_VecAlu_l168_6_3 = a_lanes_6[9 : 0];
  assign _zz_when_VecAlu_l168_6_4 = 10'h0;
  assign _zz_when_VecAlu_l168_6_5 = b_lanes_1[14 : 10];
  assign _zz_when_VecAlu_l168_6_6 = 5'h1f;
  assign _zz_when_VecAlu_l168_6_7 = b_lanes_1[9 : 0];
  assign _zz_when_VecAlu_l168_6_8 = 10'h0;
  assign _zz_when_VecAlu_l168_6_9 = ((! _zz_when_VecAlu_l168_24) && _zz_when_VecAlu_l168_25);
  assign _zz_when_VecAlu_l168_6_10 = (! ((a_lanes_6[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l168_6_11 = ((! _zz_when_VecAlu_l168_24) && (! _zz_when_VecAlu_l168_25));
  assign _zz_when_VecAlu_l168_6_12 = (_zz_when_VecAlu_l168_27 < _zz_when_VecAlu_l168_26);
  assign _zz_when_VecAlu_l166_7_1 = b_lanes_0[14 : 10];
  assign _zz_when_VecAlu_l166_7_2 = 5'h1f;
  assign _zz_when_VecAlu_l166_7_3 = b_lanes_0[9 : 0];
  assign _zz_when_VecAlu_l166_7_4 = 10'h0;
  assign _zz_when_VecAlu_l166_7_5 = a_lanes_7[14 : 10];
  assign _zz_when_VecAlu_l166_7_6 = 5'h1f;
  assign _zz_when_VecAlu_l166_7_7 = a_lanes_7[9 : 0];
  assign _zz_when_VecAlu_l166_7_8 = 10'h0;
  assign _zz_when_VecAlu_l166_7_9 = ((! _zz_when_VecAlu_l166_28) && _zz_when_VecAlu_l166_29);
  assign _zz_when_VecAlu_l166_7_10 = (! ((b_lanes_0[14 : 0] == 15'h0) && (a_lanes_7[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l166_7_11 = ((! _zz_when_VecAlu_l166_28) && (! _zz_when_VecAlu_l166_29));
  assign _zz_when_VecAlu_l166_7_12 = (_zz_when_VecAlu_l166_31 < _zz_when_VecAlu_l166_30);
  assign _zz_when_VecAlu_l168_7_1 = a_lanes_7[14 : 10];
  assign _zz_when_VecAlu_l168_7_2 = 5'h1f;
  assign _zz_when_VecAlu_l168_7_3 = a_lanes_7[9 : 0];
  assign _zz_when_VecAlu_l168_7_4 = 10'h0;
  assign _zz_when_VecAlu_l168_7_5 = b_lanes_1[14 : 10];
  assign _zz_when_VecAlu_l168_7_6 = 5'h1f;
  assign _zz_when_VecAlu_l168_7_7 = b_lanes_1[9 : 0];
  assign _zz_when_VecAlu_l168_7_8 = 10'h0;
  assign _zz_when_VecAlu_l168_7_9 = ((! _zz_when_VecAlu_l168_28) && _zz_when_VecAlu_l168_29);
  assign _zz_when_VecAlu_l168_7_10 = (! ((a_lanes_7[14 : 0] == 15'h0) && (b_lanes_1[14 : 0] == 15'h0)));
  assign _zz_when_VecAlu_l168_7_11 = ((! _zz_when_VecAlu_l168_28) && (! _zz_when_VecAlu_l168_29));
  assign _zz_when_VecAlu_l168_7_12 = (_zz_when_VecAlu_l168_31 < _zz_when_VecAlu_l168_30);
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
  assign _zz_when_VecAlu_l166 = b_lanes_0[15];
  assign _zz_when_VecAlu_l166_1 = a_lanes_0[15];
  assign _zz_when_VecAlu_l166_2 = b_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l166_3 = a_lanes_0[14 : 0];
  assign when_VecAlu_l166 = ((((_zz_when_VecAlu_l166_32 == _zz_when_VecAlu_l166_33) && (_zz_when_VecAlu_l166_34 != _zz_when_VecAlu_l166_35)) || ((_zz_when_VecAlu_l166_36 == _zz_when_VecAlu_l166_37) && (_zz_when_VecAlu_l166_38 != _zz_when_VecAlu_l166_39))) ? 1'b0 : (((_zz_when_VecAlu_l166_40 && _zz_when_VecAlu_l166_41) || (_zz_when_VecAlu_l166_42 && _zz_when_VecAlu_l166_43)) || ((_zz_when_VecAlu_l166 && _zz_when_VecAlu_l166_1) && (_zz_when_VecAlu_l166_2 < _zz_when_VecAlu_l166_3))));
  assign _zz_when_VecAlu_l168 = a_lanes_0[15];
  assign _zz_when_VecAlu_l168_1 = b_lanes_1[15];
  assign _zz_when_VecAlu_l168_2 = a_lanes_0[14 : 0];
  assign _zz_when_VecAlu_l168_3 = b_lanes_1[14 : 0];
  assign when_VecAlu_l168 = ((((_zz_when_VecAlu_l168_32 == _zz_when_VecAlu_l168_33) && (_zz_when_VecAlu_l168_34 != _zz_when_VecAlu_l168_35)) || ((_zz_when_VecAlu_l168_36 == _zz_when_VecAlu_l168_37) && (_zz_when_VecAlu_l168_38 != _zz_when_VecAlu_l168_39))) ? 1'b0 : (((_zz_when_VecAlu_l168_40 && _zz_when_VecAlu_l168_41) || (_zz_when_VecAlu_l168_42 && _zz_when_VecAlu_l168_43)) || ((_zz_when_VecAlu_l168 && _zz_when_VecAlu_l168_1) && (_zz_when_VecAlu_l168_2 < _zz_when_VecAlu_l168_3))));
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
  assign when_VecAlu_l166_1 = ((((_zz_when_VecAlu_l166_1_1 == _zz_when_VecAlu_l166_1_2) && (_zz_when_VecAlu_l166_1_3 != _zz_when_VecAlu_l166_1_4)) || ((_zz_when_VecAlu_l166_1_5 == _zz_when_VecAlu_l166_1_6) && (_zz_when_VecAlu_l166_1_7 != _zz_when_VecAlu_l166_1_8))) ? 1'b0 : (((_zz_when_VecAlu_l166_1_9 && _zz_when_VecAlu_l166_1_10) || (_zz_when_VecAlu_l166_1_11 && _zz_when_VecAlu_l166_1_12)) || ((_zz_when_VecAlu_l166_4 && _zz_when_VecAlu_l166_5) && (_zz_when_VecAlu_l166_6 < _zz_when_VecAlu_l166_7))));
  assign _zz_when_VecAlu_l168_4 = a_lanes_1[15];
  assign _zz_when_VecAlu_l168_5 = b_lanes_1[15];
  assign _zz_when_VecAlu_l168_6 = a_lanes_1[14 : 0];
  assign _zz_when_VecAlu_l168_7 = b_lanes_1[14 : 0];
  assign when_VecAlu_l168_1 = ((((_zz_when_VecAlu_l168_1_1 == _zz_when_VecAlu_l168_1_2) && (_zz_when_VecAlu_l168_1_3 != _zz_when_VecAlu_l168_1_4)) || ((_zz_when_VecAlu_l168_1_5 == _zz_when_VecAlu_l168_1_6) && (_zz_when_VecAlu_l168_1_7 != _zz_when_VecAlu_l168_1_8))) ? 1'b0 : (((_zz_when_VecAlu_l168_1_9 && _zz_when_VecAlu_l168_1_10) || (_zz_when_VecAlu_l168_1_11 && _zz_when_VecAlu_l168_1_12)) || ((_zz_when_VecAlu_l168_4 && _zz_when_VecAlu_l168_5) && (_zz_when_VecAlu_l168_6 < _zz_when_VecAlu_l168_7))));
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
  assign when_VecAlu_l166_2 = ((((_zz_when_VecAlu_l166_2_1 == _zz_when_VecAlu_l166_2_2) && (_zz_when_VecAlu_l166_2_3 != _zz_when_VecAlu_l166_2_4)) || ((_zz_when_VecAlu_l166_2_5 == _zz_when_VecAlu_l166_2_6) && (_zz_when_VecAlu_l166_2_7 != _zz_when_VecAlu_l166_2_8))) ? 1'b0 : (((_zz_when_VecAlu_l166_2_9 && _zz_when_VecAlu_l166_2_10) || (_zz_when_VecAlu_l166_2_11 && _zz_when_VecAlu_l166_2_12)) || ((_zz_when_VecAlu_l166_8 && _zz_when_VecAlu_l166_9) && (_zz_when_VecAlu_l166_10 < _zz_when_VecAlu_l166_11))));
  assign _zz_when_VecAlu_l168_8 = a_lanes_2[15];
  assign _zz_when_VecAlu_l168_9 = b_lanes_1[15];
  assign _zz_when_VecAlu_l168_10 = a_lanes_2[14 : 0];
  assign _zz_when_VecAlu_l168_11 = b_lanes_1[14 : 0];
  assign when_VecAlu_l168_2 = ((((_zz_when_VecAlu_l168_2_1 == _zz_when_VecAlu_l168_2_2) && (_zz_when_VecAlu_l168_2_3 != _zz_when_VecAlu_l168_2_4)) || ((_zz_when_VecAlu_l168_2_5 == _zz_when_VecAlu_l168_2_6) && (_zz_when_VecAlu_l168_2_7 != _zz_when_VecAlu_l168_2_8))) ? 1'b0 : (((_zz_when_VecAlu_l168_2_9 && _zz_when_VecAlu_l168_2_10) || (_zz_when_VecAlu_l168_2_11 && _zz_when_VecAlu_l168_2_12)) || ((_zz_when_VecAlu_l168_8 && _zz_when_VecAlu_l168_9) && (_zz_when_VecAlu_l168_10 < _zz_when_VecAlu_l168_11))));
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
  assign when_VecAlu_l166_3 = ((((_zz_when_VecAlu_l166_3_1 == _zz_when_VecAlu_l166_3_2) && (_zz_when_VecAlu_l166_3_3 != _zz_when_VecAlu_l166_3_4)) || ((_zz_when_VecAlu_l166_3_5 == _zz_when_VecAlu_l166_3_6) && (_zz_when_VecAlu_l166_3_7 != _zz_when_VecAlu_l166_3_8))) ? 1'b0 : (((_zz_when_VecAlu_l166_3_9 && _zz_when_VecAlu_l166_3_10) || (_zz_when_VecAlu_l166_3_11 && _zz_when_VecAlu_l166_3_12)) || ((_zz_when_VecAlu_l166_12 && _zz_when_VecAlu_l166_13) && (_zz_when_VecAlu_l166_14 < _zz_when_VecAlu_l166_15))));
  assign _zz_when_VecAlu_l168_12 = a_lanes_3[15];
  assign _zz_when_VecAlu_l168_13 = b_lanes_1[15];
  assign _zz_when_VecAlu_l168_14 = a_lanes_3[14 : 0];
  assign _zz_when_VecAlu_l168_15 = b_lanes_1[14 : 0];
  assign when_VecAlu_l168_3 = ((((_zz_when_VecAlu_l168_3_1 == _zz_when_VecAlu_l168_3_2) && (_zz_when_VecAlu_l168_3_3 != _zz_when_VecAlu_l168_3_4)) || ((_zz_when_VecAlu_l168_3_5 == _zz_when_VecAlu_l168_3_6) && (_zz_when_VecAlu_l168_3_7 != _zz_when_VecAlu_l168_3_8))) ? 1'b0 : (((_zz_when_VecAlu_l168_3_9 && _zz_when_VecAlu_l168_3_10) || (_zz_when_VecAlu_l168_3_11 && _zz_when_VecAlu_l168_3_12)) || ((_zz_when_VecAlu_l168_12 && _zz_when_VecAlu_l168_13) && (_zz_when_VecAlu_l168_14 < _zz_when_VecAlu_l168_15))));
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
  assign when_VecAlu_l166_4 = ((((_zz_when_VecAlu_l166_4_1 == _zz_when_VecAlu_l166_4_2) && (_zz_when_VecAlu_l166_4_3 != _zz_when_VecAlu_l166_4_4)) || ((_zz_when_VecAlu_l166_4_5 == _zz_when_VecAlu_l166_4_6) && (_zz_when_VecAlu_l166_4_7 != _zz_when_VecAlu_l166_4_8))) ? 1'b0 : (((_zz_when_VecAlu_l166_4_9 && _zz_when_VecAlu_l166_4_10) || (_zz_when_VecAlu_l166_4_11 && _zz_when_VecAlu_l166_4_12)) || ((_zz_when_VecAlu_l166_16 && _zz_when_VecAlu_l166_17) && (_zz_when_VecAlu_l166_18 < _zz_when_VecAlu_l166_19))));
  assign _zz_when_VecAlu_l168_16 = a_lanes_4[15];
  assign _zz_when_VecAlu_l168_17 = b_lanes_1[15];
  assign _zz_when_VecAlu_l168_18 = a_lanes_4[14 : 0];
  assign _zz_when_VecAlu_l168_19 = b_lanes_1[14 : 0];
  assign when_VecAlu_l168_4 = ((((_zz_when_VecAlu_l168_4_1 == _zz_when_VecAlu_l168_4_2) && (_zz_when_VecAlu_l168_4_3 != _zz_when_VecAlu_l168_4_4)) || ((_zz_when_VecAlu_l168_4_5 == _zz_when_VecAlu_l168_4_6) && (_zz_when_VecAlu_l168_4_7 != _zz_when_VecAlu_l168_4_8))) ? 1'b0 : (((_zz_when_VecAlu_l168_4_9 && _zz_when_VecAlu_l168_4_10) || (_zz_when_VecAlu_l168_4_11 && _zz_when_VecAlu_l168_4_12)) || ((_zz_when_VecAlu_l168_16 && _zz_when_VecAlu_l168_17) && (_zz_when_VecAlu_l168_18 < _zz_when_VecAlu_l168_19))));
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
  assign when_VecAlu_l166_5 = ((((_zz_when_VecAlu_l166_5_1 == _zz_when_VecAlu_l166_5_2) && (_zz_when_VecAlu_l166_5_3 != _zz_when_VecAlu_l166_5_4)) || ((_zz_when_VecAlu_l166_5_5 == _zz_when_VecAlu_l166_5_6) && (_zz_when_VecAlu_l166_5_7 != _zz_when_VecAlu_l166_5_8))) ? 1'b0 : (((_zz_when_VecAlu_l166_5_9 && _zz_when_VecAlu_l166_5_10) || (_zz_when_VecAlu_l166_5_11 && _zz_when_VecAlu_l166_5_12)) || ((_zz_when_VecAlu_l166_20 && _zz_when_VecAlu_l166_21) && (_zz_when_VecAlu_l166_22 < _zz_when_VecAlu_l166_23))));
  assign _zz_when_VecAlu_l168_20 = a_lanes_5[15];
  assign _zz_when_VecAlu_l168_21 = b_lanes_1[15];
  assign _zz_when_VecAlu_l168_22 = a_lanes_5[14 : 0];
  assign _zz_when_VecAlu_l168_23 = b_lanes_1[14 : 0];
  assign when_VecAlu_l168_5 = ((((_zz_when_VecAlu_l168_5_1 == _zz_when_VecAlu_l168_5_2) && (_zz_when_VecAlu_l168_5_3 != _zz_when_VecAlu_l168_5_4)) || ((_zz_when_VecAlu_l168_5_5 == _zz_when_VecAlu_l168_5_6) && (_zz_when_VecAlu_l168_5_7 != _zz_when_VecAlu_l168_5_8))) ? 1'b0 : (((_zz_when_VecAlu_l168_5_9 && _zz_when_VecAlu_l168_5_10) || (_zz_when_VecAlu_l168_5_11 && _zz_when_VecAlu_l168_5_12)) || ((_zz_when_VecAlu_l168_20 && _zz_when_VecAlu_l168_21) && (_zz_when_VecAlu_l168_22 < _zz_when_VecAlu_l168_23))));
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
  assign when_VecAlu_l166_6 = ((((_zz_when_VecAlu_l166_6_1 == _zz_when_VecAlu_l166_6_2) && (_zz_when_VecAlu_l166_6_3 != _zz_when_VecAlu_l166_6_4)) || ((_zz_when_VecAlu_l166_6_5 == _zz_when_VecAlu_l166_6_6) && (_zz_when_VecAlu_l166_6_7 != _zz_when_VecAlu_l166_6_8))) ? 1'b0 : (((_zz_when_VecAlu_l166_6_9 && _zz_when_VecAlu_l166_6_10) || (_zz_when_VecAlu_l166_6_11 && _zz_when_VecAlu_l166_6_12)) || ((_zz_when_VecAlu_l166_24 && _zz_when_VecAlu_l166_25) && (_zz_when_VecAlu_l166_26 < _zz_when_VecAlu_l166_27))));
  assign _zz_when_VecAlu_l168_24 = a_lanes_6[15];
  assign _zz_when_VecAlu_l168_25 = b_lanes_1[15];
  assign _zz_when_VecAlu_l168_26 = a_lanes_6[14 : 0];
  assign _zz_when_VecAlu_l168_27 = b_lanes_1[14 : 0];
  assign when_VecAlu_l168_6 = ((((_zz_when_VecAlu_l168_6_1 == _zz_when_VecAlu_l168_6_2) && (_zz_when_VecAlu_l168_6_3 != _zz_when_VecAlu_l168_6_4)) || ((_zz_when_VecAlu_l168_6_5 == _zz_when_VecAlu_l168_6_6) && (_zz_when_VecAlu_l168_6_7 != _zz_when_VecAlu_l168_6_8))) ? 1'b0 : (((_zz_when_VecAlu_l168_6_9 && _zz_when_VecAlu_l168_6_10) || (_zz_when_VecAlu_l168_6_11 && _zz_when_VecAlu_l168_6_12)) || ((_zz_when_VecAlu_l168_24 && _zz_when_VecAlu_l168_25) && (_zz_when_VecAlu_l168_26 < _zz_when_VecAlu_l168_27))));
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
  assign when_VecAlu_l166_7 = ((((_zz_when_VecAlu_l166_7_1 == _zz_when_VecAlu_l166_7_2) && (_zz_when_VecAlu_l166_7_3 != _zz_when_VecAlu_l166_7_4)) || ((_zz_when_VecAlu_l166_7_5 == _zz_when_VecAlu_l166_7_6) && (_zz_when_VecAlu_l166_7_7 != _zz_when_VecAlu_l166_7_8))) ? 1'b0 : (((_zz_when_VecAlu_l166_7_9 && _zz_when_VecAlu_l166_7_10) || (_zz_when_VecAlu_l166_7_11 && _zz_when_VecAlu_l166_7_12)) || ((_zz_when_VecAlu_l166_28 && _zz_when_VecAlu_l166_29) && (_zz_when_VecAlu_l166_30 < _zz_when_VecAlu_l166_31))));
  assign _zz_when_VecAlu_l168_28 = a_lanes_7[15];
  assign _zz_when_VecAlu_l168_29 = b_lanes_1[15];
  assign _zz_when_VecAlu_l168_30 = a_lanes_7[14 : 0];
  assign _zz_when_VecAlu_l168_31 = b_lanes_1[14 : 0];
  assign when_VecAlu_l168_7 = ((((_zz_when_VecAlu_l168_7_1 == _zz_when_VecAlu_l168_7_2) && (_zz_when_VecAlu_l168_7_3 != _zz_when_VecAlu_l168_7_4)) || ((_zz_when_VecAlu_l168_7_5 == _zz_when_VecAlu_l168_7_6) && (_zz_when_VecAlu_l168_7_7 != _zz_when_VecAlu_l168_7_8))) ? 1'b0 : (((_zz_when_VecAlu_l168_7_9 && _zz_when_VecAlu_l168_7_10) || (_zz_when_VecAlu_l168_7_11 && _zz_when_VecAlu_l168_7_12)) || ((_zz_when_VecAlu_l168_28 && _zz_when_VecAlu_l168_29) && (_zz_when_VecAlu_l168_30 < _zz_when_VecAlu_l168_31))));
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
