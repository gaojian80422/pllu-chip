// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : ReduceUnit
// Git hash  : 9fc12ebb9825a41796d46ae8f0b59b80398afb2d

`timescale 1ns/1ps

module ReduceUnit (
  input  wire          io_start,
  input  wire [2:0]    io_op,
  input  wire [3:0]    io_length,
  input  wire [127:0]  io_in_data,
  output wire          io_done,
  output wire [31:0]   io_result,
  output wire [127:0]  io_prefix_out,
  input  wire          clk,
  input  wire          reset
);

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
  wire       [4:0]    _zz__zz_sumL0_0;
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
  wire       [4:0]    _zz__zz_sumL0_1;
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
  wire       [4:0]    _zz__zz_sumL0_2;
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
  wire       [4:0]    _zz__zz_sumL0_3;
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
  wire       [4:0]    _zz__zz_sumL1_0;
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
  wire       [4:0]    _zz__zz_sumL1_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_20;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_20_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_20_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_20_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l300_13_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_13_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l300_13_3;
  wire       [7:0]    _zz__zz_sumResult_4;
  wire       [7:0]    _zz__zz_sumResult_4_1;
  wire       [7:0]    _zz__zz_sumResult_4_2;
  wire       [7:0]    _zz__zz_sumResult_4_3;
  wire       [7:0]    _zz__zz_sumResult_4_4;
  wire       [7:0]    _zz__zz_sumResult_4_5;
  wire       [7:0]    _zz__zz_sumResult_4_6;
  wire       [7:0]    _zz__zz_sumResult_4_7;
  wire       [0:0]    _zz__zz_sumResult_4_8;
  wire       [4:0]    _zz_sumResult_6;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_23;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_23_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_23_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_23_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_15;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l300_15_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_15_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l300_15_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_6_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_6_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_6_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_6_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_6_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_6_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_6_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_6_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l306_6_9;
  wire       [4:0]    _zz__zz_prefixVals_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_26;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_26_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_26_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_26_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_17;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l300_17_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_17_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l300_17_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_7_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_7_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_7_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_7_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_7_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_7_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_7_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_7_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l306_7_9;
  wire       [4:0]    _zz__zz_prefixVals_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_29;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_29_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_29_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_29_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_19;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l300_19_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_19_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l300_19_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_8_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_8_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_8_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_8_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_8_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_8_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_8_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_8_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l306_8_9;
  wire       [4:0]    _zz__zz_prefixVals_3;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_32;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_32_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_32_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_32_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_21;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l300_21_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_21_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l300_21_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_9_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_9_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_9_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_9_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_9_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_9_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_9_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l306_9_8;
  wire       [4:0]    _zz__zz_prefixVals_4;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_35;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_35_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_35_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_35_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_23;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l300_23_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_23_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l300_23_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_10_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_10_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_10_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_10_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_10_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_10_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_10_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l306_10_8;
  wire       [4:0]    _zz__zz_prefixVals_5;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_38;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_38_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_38_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_38_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_25;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l300_25_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_25_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l300_25_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_11;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_11_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_11_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_11_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_11_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_11_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_11_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_11_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l306_11_8;
  wire       [4:0]    _zz__zz_prefixVals_6;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_41;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_41_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_41_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l234_41_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_27;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l300_27_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l300_27_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l300_27_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_12_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_12_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_12_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_12_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_12_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_12_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l306_12_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l306_12_8;
  wire       [4:0]    _zz__zz_prefixVals_7;
  wire       [15:0]   _zz_resultReg;
  wire       [15:0]   elems_0;
  wire       [15:0]   elems_1;
  wire       [15:0]   elems_2;
  wire       [15:0]   elems_3;
  wire       [15:0]   elems_4;
  wire       [15:0]   elems_5;
  wire       [15:0]   elems_6;
  wire       [15:0]   elems_7;
  wire                valid_0;
  wire                valid_1;
  wire                valid_2;
  wire                valid_3;
  wire                valid_4;
  wire                valid_5;
  wire                valid_6;
  wire                valid_7;
  wire       [15:0]   NEG_INF;
  wire       [15:0]   POS_INF;
  wire       [15:0]   maxElems_0;
  wire       [15:0]   maxElems_1;
  wire       [15:0]   maxElems_2;
  wire       [15:0]   maxElems_3;
  wire       [15:0]   maxElems_4;
  wire       [15:0]   maxElems_5;
  wire       [15:0]   maxElems_6;
  wire       [15:0]   maxElems_7;
  wire       [15:0]   minElems_0;
  wire       [15:0]   minElems_1;
  wire       [15:0]   minElems_2;
  wire       [15:0]   minElems_3;
  wire       [15:0]   minElems_4;
  wire       [15:0]   minElems_5;
  wire       [15:0]   minElems_6;
  wire       [15:0]   minElems_7;
  wire       [15:0]   maxVal0_0;
  wire       [15:0]   maxVal0_1;
  wire       [15:0]   maxVal0_2;
  wire       [15:0]   maxVal0_3;
  wire       [2:0]    maxIdx0_0;
  wire       [2:0]    maxIdx0_1;
  wire       [2:0]    maxIdx0_2;
  wire       [2:0]    maxIdx0_3;
  wire                _zz_maxVal0_0;
  wire                _zz_maxVal0_0_1;
  wire       [14:0]   _zz_maxVal0_0_2;
  wire       [14:0]   _zz_maxVal0_0_3;
  wire                _zz_maxVal0_0_4;
  wire                _zz_maxVal0_1;
  wire                _zz_maxVal0_1_1;
  wire       [14:0]   _zz_maxVal0_1_2;
  wire       [14:0]   _zz_maxVal0_1_3;
  wire                _zz_maxVal0_1_4;
  wire                _zz_maxVal0_2;
  wire                _zz_maxVal0_2_1;
  wire       [14:0]   _zz_maxVal0_2_2;
  wire       [14:0]   _zz_maxVal0_2_3;
  wire                _zz_maxVal0_2_4;
  wire                _zz_maxVal0_3;
  wire                _zz_maxVal0_3_1;
  wire       [14:0]   _zz_maxVal0_3_2;
  wire       [14:0]   _zz_maxVal0_3_3;
  wire                _zz_maxVal0_3_4;
  wire       [15:0]   maxVal1_0;
  wire       [15:0]   maxVal1_1;
  wire       [2:0]    maxIdx1_0;
  wire       [2:0]    maxIdx1_1;
  wire                _zz_maxVal1_0;
  wire                _zz_maxVal1_0_1;
  wire       [14:0]   _zz_maxVal1_0_2;
  wire       [14:0]   _zz_maxVal1_0_3;
  wire                _zz_maxVal1_0_4;
  wire                _zz_maxVal1_1;
  wire                _zz_maxVal1_1_1;
  wire       [14:0]   _zz_maxVal1_1_2;
  wire       [14:0]   _zz_maxVal1_1_3;
  wire                _zz_maxVal1_1_4;
  wire       [15:0]   maxValFinal;
  wire       [2:0]    maxIdxFinal;
  wire                _zz_maxAGtB;
  wire                _zz_maxAGtB_1;
  wire       [14:0]   _zz_maxAGtB_2;
  wire       [14:0]   _zz_maxAGtB_3;
  wire                maxAGtB;
  wire       [15:0]   minVal0_0;
  wire       [15:0]   minVal0_1;
  wire       [15:0]   minVal0_2;
  wire       [15:0]   minVal0_3;
  wire       [2:0]    minIdx0_0;
  wire       [2:0]    minIdx0_1;
  wire       [2:0]    minIdx0_2;
  wire       [2:0]    minIdx0_3;
  wire                _zz_minVal0_0;
  wire                _zz_minVal0_0_1;
  wire       [14:0]   _zz_minVal0_0_2;
  wire       [14:0]   _zz_minVal0_0_3;
  wire                _zz_minVal0_0_4;
  wire                _zz_minVal0_1;
  wire                _zz_minVal0_1_1;
  wire       [14:0]   _zz_minVal0_1_2;
  wire       [14:0]   _zz_minVal0_1_3;
  wire                _zz_minVal0_1_4;
  wire                _zz_minVal0_2;
  wire                _zz_minVal0_2_1;
  wire       [14:0]   _zz_minVal0_2_2;
  wire       [14:0]   _zz_minVal0_2_3;
  wire                _zz_minVal0_2_4;
  wire                _zz_minVal0_3;
  wire                _zz_minVal0_3_1;
  wire       [14:0]   _zz_minVal0_3_2;
  wire       [14:0]   _zz_minVal0_3_3;
  wire                _zz_minVal0_3_4;
  wire       [15:0]   minVal1_0;
  wire       [15:0]   minVal1_1;
  wire       [2:0]    minIdx1_0;
  wire       [2:0]    minIdx1_1;
  wire                _zz_minVal1_0;
  wire                _zz_minVal1_0_1;
  wire       [14:0]   _zz_minVal1_0_2;
  wire       [14:0]   _zz_minVal1_0_3;
  wire                _zz_minVal1_0_4;
  wire                _zz_minVal1_1;
  wire                _zz_minVal1_1_1;
  wire       [14:0]   _zz_minVal1_1_2;
  wire       [14:0]   _zz_minVal1_1_3;
  wire                _zz_minVal1_1_4;
  wire       [15:0]   minValFinal;
  wire       [2:0]    minIdxFinal;
  wire                _zz_minBGtA;
  wire                _zz_minBGtA_1;
  wire       [14:0]   _zz_minBGtA_2;
  wire       [14:0]   _zz_minBGtA_3;
  wire                minBGtA;
  wire       [15:0]   sumElems_0;
  wire       [15:0]   sumElems_1;
  wire       [15:0]   sumElems_2;
  wire       [15:0]   sumElems_3;
  wire       [15:0]   sumElems_4;
  wire       [15:0]   sumElems_5;
  wire       [15:0]   sumElems_6;
  wire       [15:0]   sumElems_7;
  wire       [15:0]   sumL0_0;
  wire       [15:0]   sumL0_1;
  wire       [15:0]   sumL0_2;
  wire       [15:0]   sumL0_3;
  wire       [15:0]   _zz_when_Fp16Ops_l186;
  wire       [15:0]   _zz_when_Fp16Ops_l188;
  reg        [15:0]   _zz_sumL0_0;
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
  reg        [9:0]    _zz_sumL0_0_1;
  wire                when_Fp16Ops_l306;
  wire                when_Fp16Ops_l308;
  wire                when_Fp16Ops_l174;
  wire                when_Fp16Ops_l184;
  wire       [15:0]   _zz_when_Fp16Ops_l186_1;
  wire       [15:0]   _zz_when_Fp16Ops_l188_1;
  reg        [15:0]   _zz_sumL0_1;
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
  reg        [9:0]    _zz_sumL0_1_1;
  wire                when_Fp16Ops_l306_1;
  wire                when_Fp16Ops_l308_1;
  wire                when_Fp16Ops_l174_1;
  wire                when_Fp16Ops_l184_1;
  wire       [15:0]   _zz_when_Fp16Ops_l186_2;
  wire       [15:0]   _zz_when_Fp16Ops_l188_2;
  reg        [15:0]   _zz_sumL0_2;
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
  reg        [9:0]    _zz_sumL0_2_1;
  wire                when_Fp16Ops_l306_2;
  wire                when_Fp16Ops_l308_2;
  wire                when_Fp16Ops_l174_2;
  wire                when_Fp16Ops_l184_2;
  wire       [15:0]   _zz_when_Fp16Ops_l186_3;
  wire       [15:0]   _zz_when_Fp16Ops_l188_3;
  reg        [15:0]   _zz_sumL0_3;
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
  reg        [9:0]    _zz_sumL0_3_1;
  wire                when_Fp16Ops_l306_3;
  wire                when_Fp16Ops_l308_3;
  wire                when_Fp16Ops_l174_3;
  wire                when_Fp16Ops_l184_3;
  wire       [15:0]   sumL1_0;
  wire       [15:0]   sumL1_1;
  wire       [15:0]   _zz_when_Fp16Ops_l186_4;
  wire       [15:0]   _zz_when_Fp16Ops_l188_4;
  reg        [15:0]   _zz_sumL1_0;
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
  reg        [9:0]    _zz_sumL1_0_1;
  wire                when_Fp16Ops_l306_4;
  wire                when_Fp16Ops_l308_4;
  wire                when_Fp16Ops_l174_4;
  wire                when_Fp16Ops_l184_4;
  wire       [15:0]   _zz_when_Fp16Ops_l186_5;
  wire       [15:0]   _zz_when_Fp16Ops_l188_5;
  reg        [15:0]   _zz_sumL1_1;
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
  reg        [9:0]    _zz_sumL1_1_1;
  wire                when_Fp16Ops_l306_5;
  wire                when_Fp16Ops_l308_5;
  wire                when_Fp16Ops_l174_5;
  wire                when_Fp16Ops_l184_5;
  wire       [15:0]   _zz_sumResult;
  wire       [15:0]   _zz_sumResult_1;
  reg        [15:0]   sumResult;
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
  wire                _zz_sumResult_2;
  wire       [4:0]    _zz_sumResult_3;
  wire       [4:0]    _zz_when_Fp16Ops_l215_26;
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
  wire       [7:0]    _zz_sumResult_4;
  reg        [9:0]    _zz_sumResult_5;
  wire                when_Fp16Ops_l306_6;
  wire                when_Fp16Ops_l308_6;
  wire                when_Fp16Ops_l174_6;
  wire                when_Fp16Ops_l184_6;
  wire       [15:0]   prefixVals_0;
  wire       [15:0]   prefixVals_1;
  wire       [15:0]   prefixVals_2;
  wire       [15:0]   prefixVals_3;
  wire       [15:0]   prefixVals_4;
  wire       [15:0]   prefixVals_5;
  wire       [15:0]   prefixVals_6;
  wire       [15:0]   prefixVals_7;
  wire       [15:0]   _zz_when_Fp16Ops_l186_6;
  wire       [15:0]   _zz_when_Fp16Ops_l188_6;
  reg        [15:0]   _zz_prefixVals_1;
  wire                _zz_when_Fp16Ops_l175_14;
  wire                _zz_when_Fp16Ops_l175_15;
  wire       [4:0]    _zz_when_Fp16Ops_l215_27;
  wire       [4:0]    _zz_when_Fp16Ops_l215_28;
  wire                when_Fp16Ops_l186_7;
  wire                when_Fp16Ops_l188_7;
  wire                when_Fp16Ops_l180_7;
  wire                when_Fp16Ops_l182_7;
  wire                when_Fp16Ops_l172_7;
  wire                when_Fp16Ops_l175_7;
  wire       [10:0]   _zz_when_Fp16Ops_l226_27;
  wire       [10:0]   _zz_when_Fp16Ops_l226_28;
  wire                _zz_when_Fp16Ops_l226_29;
  wire                _zz_when_Fp16Ops_l226_30;
  wire       [4:0]    _zz_when_Fp16Ops_l215_29;
  wire       [4:0]    _zz_when_Fp16Ops_l215_30;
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
  wire       [7:0]    _zz_when_Fp16Ops_l306_6;
  reg        [9:0]    _zz_prefixVals_1_1;
  wire                when_Fp16Ops_l306_7;
  wire                when_Fp16Ops_l308_7;
  wire                when_Fp16Ops_l174_7;
  wire                when_Fp16Ops_l184_7;
  wire       [15:0]   _zz_when_Fp16Ops_l186_7;
  wire       [15:0]   _zz_when_Fp16Ops_l188_7;
  reg        [15:0]   _zz_prefixVals_2;
  wire                _zz_when_Fp16Ops_l175_16;
  wire                _zz_when_Fp16Ops_l175_17;
  wire       [4:0]    _zz_when_Fp16Ops_l215_31;
  wire       [4:0]    _zz_when_Fp16Ops_l215_32;
  wire                when_Fp16Ops_l186_8;
  wire                when_Fp16Ops_l188_8;
  wire                when_Fp16Ops_l180_8;
  wire                when_Fp16Ops_l182_8;
  wire                when_Fp16Ops_l172_8;
  wire                when_Fp16Ops_l175_8;
  wire       [10:0]   _zz_when_Fp16Ops_l226_31;
  wire       [10:0]   _zz_when_Fp16Ops_l226_32;
  wire                _zz_when_Fp16Ops_l226_33;
  wire                _zz_when_Fp16Ops_l226_34;
  wire       [4:0]    _zz_when_Fp16Ops_l215_33;
  wire       [4:0]    _zz_when_Fp16Ops_l215_34;
  wire       [12:0]   _zz_when_Fp16Ops_l234_24;
  reg        [12:0]   _zz_when_Fp16Ops_l234_25;
  wire                when_Fp16Ops_l215_8;
  wire                when_Fp16Ops_l226_8;
  reg        [13:0]   _zz_when_Fp16Ops_l234_26;
  wire                when_Fp16Ops_l234_8;
  reg        [3:0]    switch_Fp16Ops_l274_8;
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
  wire                when_Fp16Ops_l257_8;
  wire                when_Fp16Ops_l258_8;
  reg        [13:0]   _zz_when_Fp16Ops_l300_16;
  wire       [10:0]   _zz_when_Fp16Ops_l300_17;
  wire                when_Fp16Ops_l300_8;
  wire       [7:0]    _zz_when_Fp16Ops_l306_7;
  reg        [9:0]    _zz_prefixVals_2_1;
  wire                when_Fp16Ops_l306_8;
  wire                when_Fp16Ops_l308_8;
  wire                when_Fp16Ops_l174_8;
  wire                when_Fp16Ops_l184_8;
  wire       [15:0]   _zz_when_Fp16Ops_l186_8;
  wire       [15:0]   _zz_when_Fp16Ops_l188_8;
  reg        [15:0]   _zz_prefixVals_3;
  wire                _zz_when_Fp16Ops_l175_18;
  wire                _zz_when_Fp16Ops_l175_19;
  wire       [4:0]    _zz_when_Fp16Ops_l215_35;
  wire       [4:0]    _zz_when_Fp16Ops_l215_36;
  wire                when_Fp16Ops_l186_9;
  wire                when_Fp16Ops_l188_9;
  wire                when_Fp16Ops_l180_9;
  wire                when_Fp16Ops_l182_9;
  wire                when_Fp16Ops_l172_9;
  wire                when_Fp16Ops_l175_9;
  wire       [10:0]   _zz_when_Fp16Ops_l226_35;
  wire       [10:0]   _zz_when_Fp16Ops_l226_36;
  wire                _zz_when_Fp16Ops_l226_37;
  wire                _zz_when_Fp16Ops_l226_38;
  wire       [4:0]    _zz_when_Fp16Ops_l215_37;
  wire       [4:0]    _zz_when_Fp16Ops_l215_38;
  wire       [12:0]   _zz_when_Fp16Ops_l234_27;
  reg        [12:0]   _zz_when_Fp16Ops_l234_28;
  wire                when_Fp16Ops_l215_9;
  wire                when_Fp16Ops_l226_9;
  reg        [13:0]   _zz_when_Fp16Ops_l234_29;
  wire                when_Fp16Ops_l234_9;
  reg        [3:0]    switch_Fp16Ops_l274_9;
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
  wire                when_Fp16Ops_l257_9;
  wire                when_Fp16Ops_l258_9;
  reg        [13:0]   _zz_when_Fp16Ops_l300_18;
  wire       [10:0]   _zz_when_Fp16Ops_l300_19;
  wire                when_Fp16Ops_l300_9;
  wire       [7:0]    _zz_when_Fp16Ops_l306_8;
  reg        [9:0]    _zz_prefixVals_3_1;
  wire                when_Fp16Ops_l306_9;
  wire                when_Fp16Ops_l308_9;
  wire                when_Fp16Ops_l174_9;
  wire                when_Fp16Ops_l184_9;
  wire       [15:0]   _zz_when_Fp16Ops_l186_9;
  wire       [15:0]   _zz_when_Fp16Ops_l188_9;
  reg        [15:0]   _zz_prefixVals_4;
  wire                _zz_when_Fp16Ops_l175_20;
  wire                _zz_when_Fp16Ops_l175_21;
  wire       [4:0]    _zz_when_Fp16Ops_l215_39;
  wire       [4:0]    _zz_when_Fp16Ops_l215_40;
  wire                when_Fp16Ops_l186_10;
  wire                when_Fp16Ops_l188_10;
  wire                when_Fp16Ops_l180_10;
  wire                when_Fp16Ops_l182_10;
  wire                when_Fp16Ops_l172_10;
  wire                when_Fp16Ops_l175_10;
  wire       [10:0]   _zz_when_Fp16Ops_l226_39;
  wire       [10:0]   _zz_when_Fp16Ops_l226_40;
  wire                _zz_when_Fp16Ops_l226_41;
  wire                _zz_when_Fp16Ops_l226_42;
  wire       [4:0]    _zz_when_Fp16Ops_l215_41;
  wire       [4:0]    _zz_when_Fp16Ops_l215_42;
  wire       [12:0]   _zz_when_Fp16Ops_l234_30;
  reg        [12:0]   _zz_when_Fp16Ops_l234_31;
  wire                when_Fp16Ops_l215_10;
  wire                when_Fp16Ops_l226_10;
  reg        [13:0]   _zz_when_Fp16Ops_l234_32;
  wire                when_Fp16Ops_l234_10;
  reg        [3:0]    switch_Fp16Ops_l274_10;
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
  wire                when_Fp16Ops_l257_10;
  wire                when_Fp16Ops_l258_10;
  reg        [13:0]   _zz_when_Fp16Ops_l300_20;
  wire       [10:0]   _zz_when_Fp16Ops_l300_21;
  wire                when_Fp16Ops_l300_10;
  wire       [7:0]    _zz_when_Fp16Ops_l306_9;
  reg        [9:0]    _zz_prefixVals_4_1;
  wire                when_Fp16Ops_l306_10;
  wire                when_Fp16Ops_l308_10;
  wire                when_Fp16Ops_l174_10;
  wire                when_Fp16Ops_l184_10;
  wire       [15:0]   _zz_when_Fp16Ops_l186_10;
  wire       [15:0]   _zz_when_Fp16Ops_l188_10;
  reg        [15:0]   _zz_prefixVals_5;
  wire                _zz_when_Fp16Ops_l175_22;
  wire                _zz_when_Fp16Ops_l175_23;
  wire       [4:0]    _zz_when_Fp16Ops_l215_43;
  wire       [4:0]    _zz_when_Fp16Ops_l215_44;
  wire                when_Fp16Ops_l186_11;
  wire                when_Fp16Ops_l188_11;
  wire                when_Fp16Ops_l180_11;
  wire                when_Fp16Ops_l182_11;
  wire                when_Fp16Ops_l172_11;
  wire                when_Fp16Ops_l175_11;
  wire       [10:0]   _zz_when_Fp16Ops_l226_43;
  wire       [10:0]   _zz_when_Fp16Ops_l226_44;
  wire                _zz_when_Fp16Ops_l226_45;
  wire                _zz_when_Fp16Ops_l226_46;
  wire       [4:0]    _zz_when_Fp16Ops_l215_45;
  wire       [4:0]    _zz_when_Fp16Ops_l215_46;
  wire       [12:0]   _zz_when_Fp16Ops_l234_33;
  reg        [12:0]   _zz_when_Fp16Ops_l234_34;
  wire                when_Fp16Ops_l215_11;
  wire                when_Fp16Ops_l226_11;
  reg        [13:0]   _zz_when_Fp16Ops_l234_35;
  wire                when_Fp16Ops_l234_11;
  reg        [3:0]    switch_Fp16Ops_l274_11;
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
  wire                when_Fp16Ops_l257_11;
  wire                when_Fp16Ops_l258_11;
  reg        [13:0]   _zz_when_Fp16Ops_l300_22;
  wire       [10:0]   _zz_when_Fp16Ops_l300_23;
  wire                when_Fp16Ops_l300_11;
  wire       [7:0]    _zz_when_Fp16Ops_l306_10;
  reg        [9:0]    _zz_prefixVals_5_1;
  wire                when_Fp16Ops_l306_11;
  wire                when_Fp16Ops_l308_11;
  wire                when_Fp16Ops_l174_11;
  wire                when_Fp16Ops_l184_11;
  wire       [15:0]   _zz_when_Fp16Ops_l186_11;
  wire       [15:0]   _zz_when_Fp16Ops_l188_11;
  reg        [15:0]   _zz_prefixVals_6;
  wire                _zz_when_Fp16Ops_l175_24;
  wire                _zz_when_Fp16Ops_l175_25;
  wire       [4:0]    _zz_when_Fp16Ops_l215_47;
  wire       [4:0]    _zz_when_Fp16Ops_l215_48;
  wire                when_Fp16Ops_l186_12;
  wire                when_Fp16Ops_l188_12;
  wire                when_Fp16Ops_l180_12;
  wire                when_Fp16Ops_l182_12;
  wire                when_Fp16Ops_l172_12;
  wire                when_Fp16Ops_l175_12;
  wire       [10:0]   _zz_when_Fp16Ops_l226_47;
  wire       [10:0]   _zz_when_Fp16Ops_l226_48;
  wire                _zz_when_Fp16Ops_l226_49;
  wire                _zz_when_Fp16Ops_l226_50;
  wire       [4:0]    _zz_when_Fp16Ops_l215_49;
  wire       [4:0]    _zz_when_Fp16Ops_l215_50;
  wire       [12:0]   _zz_when_Fp16Ops_l234_36;
  reg        [12:0]   _zz_when_Fp16Ops_l234_37;
  wire                when_Fp16Ops_l215_12;
  wire                when_Fp16Ops_l226_12;
  reg        [13:0]   _zz_when_Fp16Ops_l234_38;
  wire                when_Fp16Ops_l234_12;
  reg        [3:0]    switch_Fp16Ops_l274_12;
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
  wire                when_Fp16Ops_l257_12;
  wire                when_Fp16Ops_l258_12;
  reg        [13:0]   _zz_when_Fp16Ops_l300_24;
  wire       [10:0]   _zz_when_Fp16Ops_l300_25;
  wire                when_Fp16Ops_l300_12;
  wire       [7:0]    _zz_when_Fp16Ops_l306_11;
  reg        [9:0]    _zz_prefixVals_6_1;
  wire                when_Fp16Ops_l306_12;
  wire                when_Fp16Ops_l308_12;
  wire                when_Fp16Ops_l174_12;
  wire                when_Fp16Ops_l184_12;
  wire       [15:0]   _zz_when_Fp16Ops_l186_12;
  wire       [15:0]   _zz_when_Fp16Ops_l188_12;
  reg        [15:0]   _zz_prefixVals_7;
  wire                _zz_when_Fp16Ops_l175_26;
  wire                _zz_when_Fp16Ops_l175_27;
  wire       [4:0]    _zz_when_Fp16Ops_l215_51;
  wire       [4:0]    _zz_when_Fp16Ops_l215_52;
  wire                when_Fp16Ops_l186_13;
  wire                when_Fp16Ops_l188_13;
  wire                when_Fp16Ops_l180_13;
  wire                when_Fp16Ops_l182_13;
  wire                when_Fp16Ops_l172_13;
  wire                when_Fp16Ops_l175_13;
  wire       [10:0]   _zz_when_Fp16Ops_l226_51;
  wire       [10:0]   _zz_when_Fp16Ops_l226_52;
  wire                _zz_when_Fp16Ops_l226_53;
  wire                _zz_when_Fp16Ops_l226_54;
  wire       [4:0]    _zz_when_Fp16Ops_l215_53;
  wire       [4:0]    _zz_when_Fp16Ops_l215_54;
  wire       [12:0]   _zz_when_Fp16Ops_l234_39;
  reg        [12:0]   _zz_when_Fp16Ops_l234_40;
  wire                when_Fp16Ops_l215_13;
  wire                when_Fp16Ops_l226_13;
  reg        [13:0]   _zz_when_Fp16Ops_l234_41;
  wire                when_Fp16Ops_l234_13;
  reg        [3:0]    switch_Fp16Ops_l274_13;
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
  wire                when_Fp16Ops_l257_13;
  wire                when_Fp16Ops_l258_13;
  reg        [13:0]   _zz_when_Fp16Ops_l300_26;
  wire       [10:0]   _zz_when_Fp16Ops_l300_27;
  wire                when_Fp16Ops_l300_13;
  wire       [7:0]    _zz_when_Fp16Ops_l306_12;
  reg        [9:0]    _zz_prefixVals_7_1;
  wire                when_Fp16Ops_l306_13;
  wire                when_Fp16Ops_l308_13;
  wire                when_Fp16Ops_l174_13;
  wire                when_Fp16Ops_l184_13;
  reg        [127:0]  prefixOut;
  reg        [15:0]   resultVal;
  reg        [2:0]    resultIdx;
  reg                 doneReg;
  reg        [31:0]   resultReg;
  reg        [127:0]  prefixOutReg;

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
  assign _zz__zz_sumL0_0 = _zz_when_Fp16Ops_l306[4 : 0];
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
  assign _zz__zz_sumL0_1 = _zz_when_Fp16Ops_l306_1[4 : 0];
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
  assign _zz__zz_sumL0_2 = _zz_when_Fp16Ops_l306_2[4 : 0];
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
  assign _zz__zz_sumL0_3 = _zz_when_Fp16Ops_l306_3[4 : 0];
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
  assign _zz__zz_sumL1_0 = _zz_when_Fp16Ops_l306_4[4 : 0];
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
  assign _zz__zz_sumL1_1 = _zz_when_Fp16Ops_l306_5[4 : 0];
  assign _zz__zz_when_Fp16Ops_l234_20 = {1'd0, _zz_when_Fp16Ops_l234_18};
  assign _zz__zz_when_Fp16Ops_l234_20_1 = {1'd0, _zz_when_Fp16Ops_l234_19};
  assign _zz__zz_when_Fp16Ops_l234_20_2 = {1'd0, _zz_when_Fp16Ops_l234_18};
  assign _zz__zz_when_Fp16Ops_l234_20_3 = {1'd0, _zz_when_Fp16Ops_l234_19};
  assign _zz__zz_when_Fp16Ops_l300_13_1 = _zz_when_Fp16Ops_l300_12[11 : 2];
  assign _zz__zz_when_Fp16Ops_l300_13 = {1'd0, _zz__zz_when_Fp16Ops_l300_13_1};
  assign _zz__zz_when_Fp16Ops_l300_13_3 = _zz_when_Fp16Ops_l300_12[1];
  assign _zz__zz_when_Fp16Ops_l300_13_2 = {10'd0, _zz__zz_when_Fp16Ops_l300_13_3};
  assign _zz__zz_sumResult_4 = ($signed(_zz__zz_sumResult_4_1) - $signed(8'h0c));
  assign _zz__zz_sumResult_4_1 = ($signed(_zz__zz_sumResult_4_2) + $signed(_zz__zz_sumResult_4_4));
  assign _zz__zz_sumResult_4_2 = _zz__zz_sumResult_4_3;
  assign _zz__zz_sumResult_4_3 = {3'd0, _zz_sumResult_3};
  assign _zz__zz_sumResult_4_4 = _zz__zz_sumResult_4_5;
  assign _zz__zz_sumResult_4_5 = {4'd0, switch_Fp16Ops_l274_6};
  assign _zz__zz_sumResult_4_6 = _zz__zz_sumResult_4_7;
  assign _zz__zz_sumResult_4_8 = when_Fp16Ops_l300_6;
  assign _zz__zz_sumResult_4_7 = {7'd0, _zz__zz_sumResult_4_8};
  assign _zz_sumResult_6 = _zz_sumResult_4[4 : 0];
  assign _zz__zz_when_Fp16Ops_l234_23 = {1'd0, _zz_when_Fp16Ops_l234_21};
  assign _zz__zz_when_Fp16Ops_l234_23_1 = {1'd0, _zz_when_Fp16Ops_l234_22};
  assign _zz__zz_when_Fp16Ops_l234_23_2 = {1'd0, _zz_when_Fp16Ops_l234_21};
  assign _zz__zz_when_Fp16Ops_l234_23_3 = {1'd0, _zz_when_Fp16Ops_l234_22};
  assign _zz__zz_when_Fp16Ops_l300_15_1 = _zz_when_Fp16Ops_l300_14[11 : 2];
  assign _zz__zz_when_Fp16Ops_l300_15 = {1'd0, _zz__zz_when_Fp16Ops_l300_15_1};
  assign _zz__zz_when_Fp16Ops_l300_15_3 = _zz_when_Fp16Ops_l300_14[1];
  assign _zz__zz_when_Fp16Ops_l300_15_2 = {10'd0, _zz__zz_when_Fp16Ops_l300_15_3};
  assign _zz__zz_when_Fp16Ops_l306_6_1 = ($signed(_zz__zz_when_Fp16Ops_l306_6_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l306_6_2 = ($signed(_zz__zz_when_Fp16Ops_l306_6_3) + $signed(_zz__zz_when_Fp16Ops_l306_6_5));
  assign _zz__zz_when_Fp16Ops_l306_6_3 = _zz__zz_when_Fp16Ops_l306_6_4;
  assign _zz__zz_when_Fp16Ops_l306_6_4 = {3'd0, _zz_when_Fp16Ops_l215_29};
  assign _zz__zz_when_Fp16Ops_l306_6_5 = _zz__zz_when_Fp16Ops_l306_6_6;
  assign _zz__zz_when_Fp16Ops_l306_6_6 = {4'd0, switch_Fp16Ops_l274_7};
  assign _zz__zz_when_Fp16Ops_l306_6_7 = _zz__zz_when_Fp16Ops_l306_6_8;
  assign _zz__zz_when_Fp16Ops_l306_6_9 = when_Fp16Ops_l300_7;
  assign _zz__zz_when_Fp16Ops_l306_6_8 = {7'd0, _zz__zz_when_Fp16Ops_l306_6_9};
  assign _zz__zz_prefixVals_1 = _zz_when_Fp16Ops_l306_6[4 : 0];
  assign _zz__zz_when_Fp16Ops_l234_26 = {1'd0, _zz_when_Fp16Ops_l234_24};
  assign _zz__zz_when_Fp16Ops_l234_26_1 = {1'd0, _zz_when_Fp16Ops_l234_25};
  assign _zz__zz_when_Fp16Ops_l234_26_2 = {1'd0, _zz_when_Fp16Ops_l234_24};
  assign _zz__zz_when_Fp16Ops_l234_26_3 = {1'd0, _zz_when_Fp16Ops_l234_25};
  assign _zz__zz_when_Fp16Ops_l300_17_1 = _zz_when_Fp16Ops_l300_16[11 : 2];
  assign _zz__zz_when_Fp16Ops_l300_17 = {1'd0, _zz__zz_when_Fp16Ops_l300_17_1};
  assign _zz__zz_when_Fp16Ops_l300_17_3 = _zz_when_Fp16Ops_l300_16[1];
  assign _zz__zz_when_Fp16Ops_l300_17_2 = {10'd0, _zz__zz_when_Fp16Ops_l300_17_3};
  assign _zz__zz_when_Fp16Ops_l306_7_1 = ($signed(_zz__zz_when_Fp16Ops_l306_7_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l306_7_2 = ($signed(_zz__zz_when_Fp16Ops_l306_7_3) + $signed(_zz__zz_when_Fp16Ops_l306_7_5));
  assign _zz__zz_when_Fp16Ops_l306_7_3 = _zz__zz_when_Fp16Ops_l306_7_4;
  assign _zz__zz_when_Fp16Ops_l306_7_4 = {3'd0, _zz_when_Fp16Ops_l215_33};
  assign _zz__zz_when_Fp16Ops_l306_7_5 = _zz__zz_when_Fp16Ops_l306_7_6;
  assign _zz__zz_when_Fp16Ops_l306_7_6 = {4'd0, switch_Fp16Ops_l274_8};
  assign _zz__zz_when_Fp16Ops_l306_7_7 = _zz__zz_when_Fp16Ops_l306_7_8;
  assign _zz__zz_when_Fp16Ops_l306_7_9 = when_Fp16Ops_l300_8;
  assign _zz__zz_when_Fp16Ops_l306_7_8 = {7'd0, _zz__zz_when_Fp16Ops_l306_7_9};
  assign _zz__zz_prefixVals_2 = _zz_when_Fp16Ops_l306_7[4 : 0];
  assign _zz__zz_when_Fp16Ops_l234_29 = {1'd0, _zz_when_Fp16Ops_l234_27};
  assign _zz__zz_when_Fp16Ops_l234_29_1 = {1'd0, _zz_when_Fp16Ops_l234_28};
  assign _zz__zz_when_Fp16Ops_l234_29_2 = {1'd0, _zz_when_Fp16Ops_l234_27};
  assign _zz__zz_when_Fp16Ops_l234_29_3 = {1'd0, _zz_when_Fp16Ops_l234_28};
  assign _zz__zz_when_Fp16Ops_l300_19_1 = _zz_when_Fp16Ops_l300_18[11 : 2];
  assign _zz__zz_when_Fp16Ops_l300_19 = {1'd0, _zz__zz_when_Fp16Ops_l300_19_1};
  assign _zz__zz_when_Fp16Ops_l300_19_3 = _zz_when_Fp16Ops_l300_18[1];
  assign _zz__zz_when_Fp16Ops_l300_19_2 = {10'd0, _zz__zz_when_Fp16Ops_l300_19_3};
  assign _zz__zz_when_Fp16Ops_l306_8_1 = ($signed(_zz__zz_when_Fp16Ops_l306_8_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l306_8_2 = ($signed(_zz__zz_when_Fp16Ops_l306_8_3) + $signed(_zz__zz_when_Fp16Ops_l306_8_5));
  assign _zz__zz_when_Fp16Ops_l306_8_3 = _zz__zz_when_Fp16Ops_l306_8_4;
  assign _zz__zz_when_Fp16Ops_l306_8_4 = {3'd0, _zz_when_Fp16Ops_l215_37};
  assign _zz__zz_when_Fp16Ops_l306_8_5 = _zz__zz_when_Fp16Ops_l306_8_6;
  assign _zz__zz_when_Fp16Ops_l306_8_6 = {4'd0, switch_Fp16Ops_l274_9};
  assign _zz__zz_when_Fp16Ops_l306_8_7 = _zz__zz_when_Fp16Ops_l306_8_8;
  assign _zz__zz_when_Fp16Ops_l306_8_9 = when_Fp16Ops_l300_9;
  assign _zz__zz_when_Fp16Ops_l306_8_8 = {7'd0, _zz__zz_when_Fp16Ops_l306_8_9};
  assign _zz__zz_prefixVals_3 = _zz_when_Fp16Ops_l306_8[4 : 0];
  assign _zz__zz_when_Fp16Ops_l234_32 = {1'd0, _zz_when_Fp16Ops_l234_30};
  assign _zz__zz_when_Fp16Ops_l234_32_1 = {1'd0, _zz_when_Fp16Ops_l234_31};
  assign _zz__zz_when_Fp16Ops_l234_32_2 = {1'd0, _zz_when_Fp16Ops_l234_30};
  assign _zz__zz_when_Fp16Ops_l234_32_3 = {1'd0, _zz_when_Fp16Ops_l234_31};
  assign _zz__zz_when_Fp16Ops_l300_21_1 = _zz_when_Fp16Ops_l300_20[11 : 2];
  assign _zz__zz_when_Fp16Ops_l300_21 = {1'd0, _zz__zz_when_Fp16Ops_l300_21_1};
  assign _zz__zz_when_Fp16Ops_l300_21_3 = _zz_when_Fp16Ops_l300_20[1];
  assign _zz__zz_when_Fp16Ops_l300_21_2 = {10'd0, _zz__zz_when_Fp16Ops_l300_21_3};
  assign _zz__zz_when_Fp16Ops_l306_9 = ($signed(_zz__zz_when_Fp16Ops_l306_9_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l306_9_1 = ($signed(_zz__zz_when_Fp16Ops_l306_9_2) + $signed(_zz__zz_when_Fp16Ops_l306_9_4));
  assign _zz__zz_when_Fp16Ops_l306_9_2 = _zz__zz_when_Fp16Ops_l306_9_3;
  assign _zz__zz_when_Fp16Ops_l306_9_3 = {3'd0, _zz_when_Fp16Ops_l215_41};
  assign _zz__zz_when_Fp16Ops_l306_9_4 = _zz__zz_when_Fp16Ops_l306_9_5;
  assign _zz__zz_when_Fp16Ops_l306_9_5 = {4'd0, switch_Fp16Ops_l274_10};
  assign _zz__zz_when_Fp16Ops_l306_9_6 = _zz__zz_when_Fp16Ops_l306_9_7;
  assign _zz__zz_when_Fp16Ops_l306_9_8 = when_Fp16Ops_l300_10;
  assign _zz__zz_when_Fp16Ops_l306_9_7 = {7'd0, _zz__zz_when_Fp16Ops_l306_9_8};
  assign _zz__zz_prefixVals_4 = _zz_when_Fp16Ops_l306_9[4 : 0];
  assign _zz__zz_when_Fp16Ops_l234_35 = {1'd0, _zz_when_Fp16Ops_l234_33};
  assign _zz__zz_when_Fp16Ops_l234_35_1 = {1'd0, _zz_when_Fp16Ops_l234_34};
  assign _zz__zz_when_Fp16Ops_l234_35_2 = {1'd0, _zz_when_Fp16Ops_l234_33};
  assign _zz__zz_when_Fp16Ops_l234_35_3 = {1'd0, _zz_when_Fp16Ops_l234_34};
  assign _zz__zz_when_Fp16Ops_l300_23_1 = _zz_when_Fp16Ops_l300_22[11 : 2];
  assign _zz__zz_when_Fp16Ops_l300_23 = {1'd0, _zz__zz_when_Fp16Ops_l300_23_1};
  assign _zz__zz_when_Fp16Ops_l300_23_3 = _zz_when_Fp16Ops_l300_22[1];
  assign _zz__zz_when_Fp16Ops_l300_23_2 = {10'd0, _zz__zz_when_Fp16Ops_l300_23_3};
  assign _zz__zz_when_Fp16Ops_l306_10 = ($signed(_zz__zz_when_Fp16Ops_l306_10_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l306_10_1 = ($signed(_zz__zz_when_Fp16Ops_l306_10_2) + $signed(_zz__zz_when_Fp16Ops_l306_10_4));
  assign _zz__zz_when_Fp16Ops_l306_10_2 = _zz__zz_when_Fp16Ops_l306_10_3;
  assign _zz__zz_when_Fp16Ops_l306_10_3 = {3'd0, _zz_when_Fp16Ops_l215_45};
  assign _zz__zz_when_Fp16Ops_l306_10_4 = _zz__zz_when_Fp16Ops_l306_10_5;
  assign _zz__zz_when_Fp16Ops_l306_10_5 = {4'd0, switch_Fp16Ops_l274_11};
  assign _zz__zz_when_Fp16Ops_l306_10_6 = _zz__zz_when_Fp16Ops_l306_10_7;
  assign _zz__zz_when_Fp16Ops_l306_10_8 = when_Fp16Ops_l300_11;
  assign _zz__zz_when_Fp16Ops_l306_10_7 = {7'd0, _zz__zz_when_Fp16Ops_l306_10_8};
  assign _zz__zz_prefixVals_5 = _zz_when_Fp16Ops_l306_10[4 : 0];
  assign _zz__zz_when_Fp16Ops_l234_38 = {1'd0, _zz_when_Fp16Ops_l234_36};
  assign _zz__zz_when_Fp16Ops_l234_38_1 = {1'd0, _zz_when_Fp16Ops_l234_37};
  assign _zz__zz_when_Fp16Ops_l234_38_2 = {1'd0, _zz_when_Fp16Ops_l234_36};
  assign _zz__zz_when_Fp16Ops_l234_38_3 = {1'd0, _zz_when_Fp16Ops_l234_37};
  assign _zz__zz_when_Fp16Ops_l300_25_1 = _zz_when_Fp16Ops_l300_24[11 : 2];
  assign _zz__zz_when_Fp16Ops_l300_25 = {1'd0, _zz__zz_when_Fp16Ops_l300_25_1};
  assign _zz__zz_when_Fp16Ops_l300_25_3 = _zz_when_Fp16Ops_l300_24[1];
  assign _zz__zz_when_Fp16Ops_l300_25_2 = {10'd0, _zz__zz_when_Fp16Ops_l300_25_3};
  assign _zz__zz_when_Fp16Ops_l306_11 = ($signed(_zz__zz_when_Fp16Ops_l306_11_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l306_11_1 = ($signed(_zz__zz_when_Fp16Ops_l306_11_2) + $signed(_zz__zz_when_Fp16Ops_l306_11_4));
  assign _zz__zz_when_Fp16Ops_l306_11_2 = _zz__zz_when_Fp16Ops_l306_11_3;
  assign _zz__zz_when_Fp16Ops_l306_11_3 = {3'd0, _zz_when_Fp16Ops_l215_49};
  assign _zz__zz_when_Fp16Ops_l306_11_4 = _zz__zz_when_Fp16Ops_l306_11_5;
  assign _zz__zz_when_Fp16Ops_l306_11_5 = {4'd0, switch_Fp16Ops_l274_12};
  assign _zz__zz_when_Fp16Ops_l306_11_6 = _zz__zz_when_Fp16Ops_l306_11_7;
  assign _zz__zz_when_Fp16Ops_l306_11_8 = when_Fp16Ops_l300_12;
  assign _zz__zz_when_Fp16Ops_l306_11_7 = {7'd0, _zz__zz_when_Fp16Ops_l306_11_8};
  assign _zz__zz_prefixVals_6 = _zz_when_Fp16Ops_l306_11[4 : 0];
  assign _zz__zz_when_Fp16Ops_l234_41 = {1'd0, _zz_when_Fp16Ops_l234_39};
  assign _zz__zz_when_Fp16Ops_l234_41_1 = {1'd0, _zz_when_Fp16Ops_l234_40};
  assign _zz__zz_when_Fp16Ops_l234_41_2 = {1'd0, _zz_when_Fp16Ops_l234_39};
  assign _zz__zz_when_Fp16Ops_l234_41_3 = {1'd0, _zz_when_Fp16Ops_l234_40};
  assign _zz__zz_when_Fp16Ops_l300_27_1 = _zz_when_Fp16Ops_l300_26[11 : 2];
  assign _zz__zz_when_Fp16Ops_l300_27 = {1'd0, _zz__zz_when_Fp16Ops_l300_27_1};
  assign _zz__zz_when_Fp16Ops_l300_27_3 = _zz_when_Fp16Ops_l300_26[1];
  assign _zz__zz_when_Fp16Ops_l300_27_2 = {10'd0, _zz__zz_when_Fp16Ops_l300_27_3};
  assign _zz__zz_when_Fp16Ops_l306_12 = ($signed(_zz__zz_when_Fp16Ops_l306_12_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l306_12_1 = ($signed(_zz__zz_when_Fp16Ops_l306_12_2) + $signed(_zz__zz_when_Fp16Ops_l306_12_4));
  assign _zz__zz_when_Fp16Ops_l306_12_2 = _zz__zz_when_Fp16Ops_l306_12_3;
  assign _zz__zz_when_Fp16Ops_l306_12_3 = {3'd0, _zz_when_Fp16Ops_l215_53};
  assign _zz__zz_when_Fp16Ops_l306_12_4 = _zz__zz_when_Fp16Ops_l306_12_5;
  assign _zz__zz_when_Fp16Ops_l306_12_5 = {4'd0, switch_Fp16Ops_l274_13};
  assign _zz__zz_when_Fp16Ops_l306_12_6 = _zz__zz_when_Fp16Ops_l306_12_7;
  assign _zz__zz_when_Fp16Ops_l306_12_8 = when_Fp16Ops_l300_13;
  assign _zz__zz_when_Fp16Ops_l306_12_7 = {7'd0, _zz__zz_when_Fp16Ops_l306_12_8};
  assign _zz__zz_prefixVals_7 = _zz_when_Fp16Ops_l306_12[4 : 0];
  assign _zz_resultReg = {13'd0, resultIdx};
  assign elems_0 = io_in_data[15 : 0];
  assign elems_1 = io_in_data[31 : 16];
  assign elems_2 = io_in_data[47 : 32];
  assign elems_3 = io_in_data[63 : 48];
  assign elems_4 = io_in_data[79 : 64];
  assign elems_5 = io_in_data[95 : 80];
  assign elems_6 = io_in_data[111 : 96];
  assign elems_7 = io_in_data[127 : 112];
  assign valid_0 = (4'b0000 < io_length);
  assign valid_1 = (4'b0001 < io_length);
  assign valid_2 = (4'b0010 < io_length);
  assign valid_3 = (4'b0011 < io_length);
  assign valid_4 = (4'b0100 < io_length);
  assign valid_5 = (4'b0101 < io_length);
  assign valid_6 = (4'b0110 < io_length);
  assign valid_7 = (4'b0111 < io_length);
  assign NEG_INF = 16'hfc00;
  assign POS_INF = 16'h7c00;
  assign maxElems_0 = (valid_0 ? elems_0 : NEG_INF);
  assign minElems_0 = (valid_0 ? elems_0 : POS_INF);
  assign maxElems_1 = (valid_1 ? elems_1 : NEG_INF);
  assign minElems_1 = (valid_1 ? elems_1 : POS_INF);
  assign maxElems_2 = (valid_2 ? elems_2 : NEG_INF);
  assign minElems_2 = (valid_2 ? elems_2 : POS_INF);
  assign maxElems_3 = (valid_3 ? elems_3 : NEG_INF);
  assign minElems_3 = (valid_3 ? elems_3 : POS_INF);
  assign maxElems_4 = (valid_4 ? elems_4 : NEG_INF);
  assign minElems_4 = (valid_4 ? elems_4 : POS_INF);
  assign maxElems_5 = (valid_5 ? elems_5 : NEG_INF);
  assign minElems_5 = (valid_5 ? elems_5 : POS_INF);
  assign maxElems_6 = (valid_6 ? elems_6 : NEG_INF);
  assign minElems_6 = (valid_6 ? elems_6 : POS_INF);
  assign maxElems_7 = (valid_7 ? elems_7 : NEG_INF);
  assign minElems_7 = (valid_7 ? elems_7 : POS_INF);
  assign _zz_maxVal0_0 = maxElems_0[15];
  assign _zz_maxVal0_0_1 = maxElems_1[15];
  assign _zz_maxVal0_0_2 = maxElems_0[14 : 0];
  assign _zz_maxVal0_0_3 = maxElems_1[14 : 0];
  assign _zz_maxVal0_0_4 = (((((! _zz_maxVal0_0) && _zz_maxVal0_0_1) && (! ((maxElems_0[14 : 0] == 15'h0) && (maxElems_1[14 : 0] == 15'h0)))) || (((! _zz_maxVal0_0) && (! _zz_maxVal0_0_1)) && (_zz_maxVal0_0_3 < _zz_maxVal0_0_2))) || ((_zz_maxVal0_0 && _zz_maxVal0_0_1) && (_zz_maxVal0_0_2 < _zz_maxVal0_0_3)));
  assign maxVal0_0 = (_zz_maxVal0_0_4 ? maxElems_0 : maxElems_1);
  assign maxIdx0_0 = (_zz_maxVal0_0_4 ? 3'b000 : 3'b001);
  assign _zz_maxVal0_1 = maxElems_2[15];
  assign _zz_maxVal0_1_1 = maxElems_3[15];
  assign _zz_maxVal0_1_2 = maxElems_2[14 : 0];
  assign _zz_maxVal0_1_3 = maxElems_3[14 : 0];
  assign _zz_maxVal0_1_4 = (((((! _zz_maxVal0_1) && _zz_maxVal0_1_1) && (! ((maxElems_2[14 : 0] == 15'h0) && (maxElems_3[14 : 0] == 15'h0)))) || (((! _zz_maxVal0_1) && (! _zz_maxVal0_1_1)) && (_zz_maxVal0_1_3 < _zz_maxVal0_1_2))) || ((_zz_maxVal0_1 && _zz_maxVal0_1_1) && (_zz_maxVal0_1_2 < _zz_maxVal0_1_3)));
  assign maxVal0_1 = (_zz_maxVal0_1_4 ? maxElems_2 : maxElems_3);
  assign maxIdx0_1 = (_zz_maxVal0_1_4 ? 3'b010 : 3'b011);
  assign _zz_maxVal0_2 = maxElems_4[15];
  assign _zz_maxVal0_2_1 = maxElems_5[15];
  assign _zz_maxVal0_2_2 = maxElems_4[14 : 0];
  assign _zz_maxVal0_2_3 = maxElems_5[14 : 0];
  assign _zz_maxVal0_2_4 = (((((! _zz_maxVal0_2) && _zz_maxVal0_2_1) && (! ((maxElems_4[14 : 0] == 15'h0) && (maxElems_5[14 : 0] == 15'h0)))) || (((! _zz_maxVal0_2) && (! _zz_maxVal0_2_1)) && (_zz_maxVal0_2_3 < _zz_maxVal0_2_2))) || ((_zz_maxVal0_2 && _zz_maxVal0_2_1) && (_zz_maxVal0_2_2 < _zz_maxVal0_2_3)));
  assign maxVal0_2 = (_zz_maxVal0_2_4 ? maxElems_4 : maxElems_5);
  assign maxIdx0_2 = (_zz_maxVal0_2_4 ? 3'b100 : 3'b101);
  assign _zz_maxVal0_3 = maxElems_6[15];
  assign _zz_maxVal0_3_1 = maxElems_7[15];
  assign _zz_maxVal0_3_2 = maxElems_6[14 : 0];
  assign _zz_maxVal0_3_3 = maxElems_7[14 : 0];
  assign _zz_maxVal0_3_4 = (((((! _zz_maxVal0_3) && _zz_maxVal0_3_1) && (! ((maxElems_6[14 : 0] == 15'h0) && (maxElems_7[14 : 0] == 15'h0)))) || (((! _zz_maxVal0_3) && (! _zz_maxVal0_3_1)) && (_zz_maxVal0_3_3 < _zz_maxVal0_3_2))) || ((_zz_maxVal0_3 && _zz_maxVal0_3_1) && (_zz_maxVal0_3_2 < _zz_maxVal0_3_3)));
  assign maxVal0_3 = (_zz_maxVal0_3_4 ? maxElems_6 : maxElems_7);
  assign maxIdx0_3 = (_zz_maxVal0_3_4 ? 3'b110 : 3'b111);
  assign _zz_maxVal1_0 = maxVal0_0[15];
  assign _zz_maxVal1_0_1 = maxVal0_1[15];
  assign _zz_maxVal1_0_2 = maxVal0_0[14 : 0];
  assign _zz_maxVal1_0_3 = maxVal0_1[14 : 0];
  assign _zz_maxVal1_0_4 = (((((! _zz_maxVal1_0) && _zz_maxVal1_0_1) && (! ((maxVal0_0[14 : 0] == 15'h0) && (maxVal0_1[14 : 0] == 15'h0)))) || (((! _zz_maxVal1_0) && (! _zz_maxVal1_0_1)) && (_zz_maxVal1_0_3 < _zz_maxVal1_0_2))) || ((_zz_maxVal1_0 && _zz_maxVal1_0_1) && (_zz_maxVal1_0_2 < _zz_maxVal1_0_3)));
  assign maxVal1_0 = (_zz_maxVal1_0_4 ? maxVal0_0 : maxVal0_1);
  assign maxIdx1_0 = (_zz_maxVal1_0_4 ? maxIdx0_0 : maxIdx0_1);
  assign _zz_maxVal1_1 = maxVal0_2[15];
  assign _zz_maxVal1_1_1 = maxVal0_3[15];
  assign _zz_maxVal1_1_2 = maxVal0_2[14 : 0];
  assign _zz_maxVal1_1_3 = maxVal0_3[14 : 0];
  assign _zz_maxVal1_1_4 = (((((! _zz_maxVal1_1) && _zz_maxVal1_1_1) && (! ((maxVal0_2[14 : 0] == 15'h0) && (maxVal0_3[14 : 0] == 15'h0)))) || (((! _zz_maxVal1_1) && (! _zz_maxVal1_1_1)) && (_zz_maxVal1_1_3 < _zz_maxVal1_1_2))) || ((_zz_maxVal1_1 && _zz_maxVal1_1_1) && (_zz_maxVal1_1_2 < _zz_maxVal1_1_3)));
  assign maxVal1_1 = (_zz_maxVal1_1_4 ? maxVal0_2 : maxVal0_3);
  assign maxIdx1_1 = (_zz_maxVal1_1_4 ? maxIdx0_2 : maxIdx0_3);
  assign _zz_maxAGtB = maxVal1_0[15];
  assign _zz_maxAGtB_1 = maxVal1_1[15];
  assign _zz_maxAGtB_2 = maxVal1_0[14 : 0];
  assign _zz_maxAGtB_3 = maxVal1_1[14 : 0];
  assign maxAGtB = (((((! _zz_maxAGtB) && _zz_maxAGtB_1) && (! ((maxVal1_0[14 : 0] == 15'h0) && (maxVal1_1[14 : 0] == 15'h0)))) || (((! _zz_maxAGtB) && (! _zz_maxAGtB_1)) && (_zz_maxAGtB_3 < _zz_maxAGtB_2))) || ((_zz_maxAGtB && _zz_maxAGtB_1) && (_zz_maxAGtB_2 < _zz_maxAGtB_3)));
  assign maxValFinal = (maxAGtB ? maxVal1_0 : maxVal1_1);
  assign maxIdxFinal = (maxAGtB ? maxIdx1_0 : maxIdx1_1);
  assign _zz_minVal0_0 = minElems_1[15];
  assign _zz_minVal0_0_1 = minElems_0[15];
  assign _zz_minVal0_0_2 = minElems_1[14 : 0];
  assign _zz_minVal0_0_3 = minElems_0[14 : 0];
  assign _zz_minVal0_0_4 = (((((! _zz_minVal0_0) && _zz_minVal0_0_1) && (! ((minElems_1[14 : 0] == 15'h0) && (minElems_0[14 : 0] == 15'h0)))) || (((! _zz_minVal0_0) && (! _zz_minVal0_0_1)) && (_zz_minVal0_0_3 < _zz_minVal0_0_2))) || ((_zz_minVal0_0 && _zz_minVal0_0_1) && (_zz_minVal0_0_2 < _zz_minVal0_0_3)));
  assign minVal0_0 = (_zz_minVal0_0_4 ? minElems_0 : minElems_1);
  assign minIdx0_0 = (_zz_minVal0_0_4 ? 3'b000 : 3'b001);
  assign _zz_minVal0_1 = minElems_3[15];
  assign _zz_minVal0_1_1 = minElems_2[15];
  assign _zz_minVal0_1_2 = minElems_3[14 : 0];
  assign _zz_minVal0_1_3 = minElems_2[14 : 0];
  assign _zz_minVal0_1_4 = (((((! _zz_minVal0_1) && _zz_minVal0_1_1) && (! ((minElems_3[14 : 0] == 15'h0) && (minElems_2[14 : 0] == 15'h0)))) || (((! _zz_minVal0_1) && (! _zz_minVal0_1_1)) && (_zz_minVal0_1_3 < _zz_minVal0_1_2))) || ((_zz_minVal0_1 && _zz_minVal0_1_1) && (_zz_minVal0_1_2 < _zz_minVal0_1_3)));
  assign minVal0_1 = (_zz_minVal0_1_4 ? minElems_2 : minElems_3);
  assign minIdx0_1 = (_zz_minVal0_1_4 ? 3'b010 : 3'b011);
  assign _zz_minVal0_2 = minElems_5[15];
  assign _zz_minVal0_2_1 = minElems_4[15];
  assign _zz_minVal0_2_2 = minElems_5[14 : 0];
  assign _zz_minVal0_2_3 = minElems_4[14 : 0];
  assign _zz_minVal0_2_4 = (((((! _zz_minVal0_2) && _zz_minVal0_2_1) && (! ((minElems_5[14 : 0] == 15'h0) && (minElems_4[14 : 0] == 15'h0)))) || (((! _zz_minVal0_2) && (! _zz_minVal0_2_1)) && (_zz_minVal0_2_3 < _zz_minVal0_2_2))) || ((_zz_minVal0_2 && _zz_minVal0_2_1) && (_zz_minVal0_2_2 < _zz_minVal0_2_3)));
  assign minVal0_2 = (_zz_minVal0_2_4 ? minElems_4 : minElems_5);
  assign minIdx0_2 = (_zz_minVal0_2_4 ? 3'b100 : 3'b101);
  assign _zz_minVal0_3 = minElems_7[15];
  assign _zz_minVal0_3_1 = minElems_6[15];
  assign _zz_minVal0_3_2 = minElems_7[14 : 0];
  assign _zz_minVal0_3_3 = minElems_6[14 : 0];
  assign _zz_minVal0_3_4 = (((((! _zz_minVal0_3) && _zz_minVal0_3_1) && (! ((minElems_7[14 : 0] == 15'h0) && (minElems_6[14 : 0] == 15'h0)))) || (((! _zz_minVal0_3) && (! _zz_minVal0_3_1)) && (_zz_minVal0_3_3 < _zz_minVal0_3_2))) || ((_zz_minVal0_3 && _zz_minVal0_3_1) && (_zz_minVal0_3_2 < _zz_minVal0_3_3)));
  assign minVal0_3 = (_zz_minVal0_3_4 ? minElems_6 : minElems_7);
  assign minIdx0_3 = (_zz_minVal0_3_4 ? 3'b110 : 3'b111);
  assign _zz_minVal1_0 = minVal0_1[15];
  assign _zz_minVal1_0_1 = minVal0_0[15];
  assign _zz_minVal1_0_2 = minVal0_1[14 : 0];
  assign _zz_minVal1_0_3 = minVal0_0[14 : 0];
  assign _zz_minVal1_0_4 = (((((! _zz_minVal1_0) && _zz_minVal1_0_1) && (! ((minVal0_1[14 : 0] == 15'h0) && (minVal0_0[14 : 0] == 15'h0)))) || (((! _zz_minVal1_0) && (! _zz_minVal1_0_1)) && (_zz_minVal1_0_3 < _zz_minVal1_0_2))) || ((_zz_minVal1_0 && _zz_minVal1_0_1) && (_zz_minVal1_0_2 < _zz_minVal1_0_3)));
  assign minVal1_0 = (_zz_minVal1_0_4 ? minVal0_0 : minVal0_1);
  assign minIdx1_0 = (_zz_minVal1_0_4 ? minIdx0_0 : minIdx0_1);
  assign _zz_minVal1_1 = minVal0_3[15];
  assign _zz_minVal1_1_1 = minVal0_2[15];
  assign _zz_minVal1_1_2 = minVal0_3[14 : 0];
  assign _zz_minVal1_1_3 = minVal0_2[14 : 0];
  assign _zz_minVal1_1_4 = (((((! _zz_minVal1_1) && _zz_minVal1_1_1) && (! ((minVal0_3[14 : 0] == 15'h0) && (minVal0_2[14 : 0] == 15'h0)))) || (((! _zz_minVal1_1) && (! _zz_minVal1_1_1)) && (_zz_minVal1_1_3 < _zz_minVal1_1_2))) || ((_zz_minVal1_1 && _zz_minVal1_1_1) && (_zz_minVal1_1_2 < _zz_minVal1_1_3)));
  assign minVal1_1 = (_zz_minVal1_1_4 ? minVal0_2 : minVal0_3);
  assign minIdx1_1 = (_zz_minVal1_1_4 ? minIdx0_2 : minIdx0_3);
  assign _zz_minBGtA = minVal1_1[15];
  assign _zz_minBGtA_1 = minVal1_0[15];
  assign _zz_minBGtA_2 = minVal1_1[14 : 0];
  assign _zz_minBGtA_3 = minVal1_0[14 : 0];
  assign minBGtA = (((((! _zz_minBGtA) && _zz_minBGtA_1) && (! ((minVal1_1[14 : 0] == 15'h0) && (minVal1_0[14 : 0] == 15'h0)))) || (((! _zz_minBGtA) && (! _zz_minBGtA_1)) && (_zz_minBGtA_3 < _zz_minBGtA_2))) || ((_zz_minBGtA && _zz_minBGtA_1) && (_zz_minBGtA_2 < _zz_minBGtA_3)));
  assign minValFinal = (minBGtA ? minVal1_0 : minVal1_1);
  assign minIdxFinal = (minBGtA ? minIdx1_0 : minIdx1_1);
  assign sumElems_0 = (valid_0 ? elems_0 : 16'h0);
  assign sumElems_1 = (valid_1 ? elems_1 : 16'h0);
  assign sumElems_2 = (valid_2 ? elems_2 : 16'h0);
  assign sumElems_3 = (valid_3 ? elems_3 : 16'h0);
  assign sumElems_4 = (valid_4 ? elems_4 : 16'h0);
  assign sumElems_5 = (valid_5 ? elems_5 : 16'h0);
  assign sumElems_6 = (valid_6 ? elems_6 : 16'h0);
  assign sumElems_7 = (valid_7 ? elems_7 : 16'h0);
  assign _zz_when_Fp16Ops_l186 = (((sumElems_0[14 : 10] == 5'h0) && (sumElems_0[9 : 0] != 10'h0)) ? {sumElems_0[15],15'h0} : sumElems_0);
  assign _zz_when_Fp16Ops_l188 = (((sumElems_1[14 : 10] == 5'h0) && (sumElems_1[9 : 0] != 10'h0)) ? {sumElems_1[15],15'h0} : sumElems_1);
  assign _zz_when_Fp16Ops_l175 = _zz_when_Fp16Ops_l186[15];
  assign _zz_when_Fp16Ops_l175_1 = _zz_when_Fp16Ops_l188[15];
  assign _zz_when_Fp16Ops_l215 = _zz_when_Fp16Ops_l186[14 : 10];
  assign _zz_when_Fp16Ops_l215_1 = _zz_when_Fp16Ops_l188[14 : 10];
  assign when_Fp16Ops_l186 = (_zz_when_Fp16Ops_l186[14 : 0] == 15'h0);
  assign when_Fp16Ops_l188 = (_zz_when_Fp16Ops_l188[14 : 0] == 15'h0);
  assign when_Fp16Ops_l180 = ((_zz_when_Fp16Ops_l186[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186[9 : 0] == 10'h0));
  assign when_Fp16Ops_l182 = ((_zz_when_Fp16Ops_l188[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188[9 : 0] == 10'h0));
  assign when_Fp16Ops_l172 = (((_zz_when_Fp16Ops_l186[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l188[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l172) begin
      _zz_sumL0_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l174) begin
        if(when_Fp16Ops_l175) begin
          _zz_sumL0_0 = 16'h7e00;
        end else begin
          _zz_sumL0_0 = _zz_when_Fp16Ops_l186;
        end
      end else begin
        if(when_Fp16Ops_l180) begin
          _zz_sumL0_0 = _zz_when_Fp16Ops_l186;
        end else begin
          if(when_Fp16Ops_l182) begin
            _zz_sumL0_0 = _zz_when_Fp16Ops_l188;
          end else begin
            if(when_Fp16Ops_l184) begin
              _zz_sumL0_0 = 16'h0;
            end else begin
              if(when_Fp16Ops_l186) begin
                _zz_sumL0_0 = _zz_when_Fp16Ops_l188;
              end else begin
                if(when_Fp16Ops_l188) begin
                  _zz_sumL0_0 = _zz_when_Fp16Ops_l186;
                end else begin
                  if(when_Fp16Ops_l234) begin
                    _zz_sumL0_0 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l306) begin
                      _zz_sumL0_0 = {{_zz_when_Fp16Ops_l226_3,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l308) begin
                        _zz_sumL0_0 = {_zz_when_Fp16Ops_l226_3,15'h0};
                      end else begin
                        _zz_sumL0_0 = {{_zz_when_Fp16Ops_l226_3,_zz__zz_sumL0_0},_zz_sumL0_0_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l226_1 = {1'b1,_zz_when_Fp16Ops_l188[9 : 0]};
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
      _zz_sumL0_0_1 = 10'h0;
    end else begin
      _zz_sumL0_0_1 = _zz_when_Fp16Ops_l300_1[9 : 0];
    end
  end

  assign when_Fp16Ops_l306 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l306));
  assign when_Fp16Ops_l308 = ($signed(_zz_when_Fp16Ops_l306) <= $signed(8'h0));
  assign when_Fp16Ops_l174 = (when_Fp16Ops_l180 && when_Fp16Ops_l182);
  assign when_Fp16Ops_l184 = (when_Fp16Ops_l186 && when_Fp16Ops_l188);
  assign sumL0_0 = _zz_sumL0_0;
  assign _zz_when_Fp16Ops_l186_1 = (((sumElems_2[14 : 10] == 5'h0) && (sumElems_2[9 : 0] != 10'h0)) ? {sumElems_2[15],15'h0} : sumElems_2);
  assign _zz_when_Fp16Ops_l188_1 = (((sumElems_3[14 : 10] == 5'h0) && (sumElems_3[9 : 0] != 10'h0)) ? {sumElems_3[15],15'h0} : sumElems_3);
  assign _zz_when_Fp16Ops_l175_2 = _zz_when_Fp16Ops_l186_1[15];
  assign _zz_when_Fp16Ops_l175_3 = _zz_when_Fp16Ops_l188_1[15];
  assign _zz_when_Fp16Ops_l215_4 = _zz_when_Fp16Ops_l186_1[14 : 10];
  assign _zz_when_Fp16Ops_l215_5 = _zz_when_Fp16Ops_l188_1[14 : 10];
  assign when_Fp16Ops_l186_1 = (_zz_when_Fp16Ops_l186_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l188_1 = (_zz_when_Fp16Ops_l188_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l180_1 = ((_zz_when_Fp16Ops_l186_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l182_1 = ((_zz_when_Fp16Ops_l188_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l172_1 = (((_zz_when_Fp16Ops_l186_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_1[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l188_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_1[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l172_1) begin
      _zz_sumL0_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l174_1) begin
        if(when_Fp16Ops_l175_1) begin
          _zz_sumL0_1 = 16'h7e00;
        end else begin
          _zz_sumL0_1 = _zz_when_Fp16Ops_l186_1;
        end
      end else begin
        if(when_Fp16Ops_l180_1) begin
          _zz_sumL0_1 = _zz_when_Fp16Ops_l186_1;
        end else begin
          if(when_Fp16Ops_l182_1) begin
            _zz_sumL0_1 = _zz_when_Fp16Ops_l188_1;
          end else begin
            if(when_Fp16Ops_l184_1) begin
              _zz_sumL0_1 = 16'h0;
            end else begin
              if(when_Fp16Ops_l186_1) begin
                _zz_sumL0_1 = _zz_when_Fp16Ops_l188_1;
              end else begin
                if(when_Fp16Ops_l188_1) begin
                  _zz_sumL0_1 = _zz_when_Fp16Ops_l186_1;
                end else begin
                  if(when_Fp16Ops_l234_1) begin
                    _zz_sumL0_1 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l306_1) begin
                      _zz_sumL0_1 = {{_zz_when_Fp16Ops_l226_7,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l308_1) begin
                        _zz_sumL0_1 = {_zz_when_Fp16Ops_l226_7,15'h0};
                      end else begin
                        _zz_sumL0_1 = {{_zz_when_Fp16Ops_l226_7,_zz__zz_sumL0_1},_zz_sumL0_1_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l226_5 = {1'b1,_zz_when_Fp16Ops_l188_1[9 : 0]};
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
      _zz_sumL0_1_1 = 10'h0;
    end else begin
      _zz_sumL0_1_1 = _zz_when_Fp16Ops_l300_3[9 : 0];
    end
  end

  assign when_Fp16Ops_l306_1 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l306_1));
  assign when_Fp16Ops_l308_1 = ($signed(_zz_when_Fp16Ops_l306_1) <= $signed(8'h0));
  assign when_Fp16Ops_l174_1 = (when_Fp16Ops_l180_1 && when_Fp16Ops_l182_1);
  assign when_Fp16Ops_l184_1 = (when_Fp16Ops_l186_1 && when_Fp16Ops_l188_1);
  assign sumL0_1 = _zz_sumL0_1;
  assign _zz_when_Fp16Ops_l186_2 = (((sumElems_4[14 : 10] == 5'h0) && (sumElems_4[9 : 0] != 10'h0)) ? {sumElems_4[15],15'h0} : sumElems_4);
  assign _zz_when_Fp16Ops_l188_2 = (((sumElems_5[14 : 10] == 5'h0) && (sumElems_5[9 : 0] != 10'h0)) ? {sumElems_5[15],15'h0} : sumElems_5);
  assign _zz_when_Fp16Ops_l175_4 = _zz_when_Fp16Ops_l186_2[15];
  assign _zz_when_Fp16Ops_l175_5 = _zz_when_Fp16Ops_l188_2[15];
  assign _zz_when_Fp16Ops_l215_8 = _zz_when_Fp16Ops_l186_2[14 : 10];
  assign _zz_when_Fp16Ops_l215_9 = _zz_when_Fp16Ops_l188_2[14 : 10];
  assign when_Fp16Ops_l186_2 = (_zz_when_Fp16Ops_l186_2[14 : 0] == 15'h0);
  assign when_Fp16Ops_l188_2 = (_zz_when_Fp16Ops_l188_2[14 : 0] == 15'h0);
  assign when_Fp16Ops_l180_2 = ((_zz_when_Fp16Ops_l186_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l182_2 = ((_zz_when_Fp16Ops_l188_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l172_2 = (((_zz_when_Fp16Ops_l186_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_2[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l188_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_2[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l172_2) begin
      _zz_sumL0_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l174_2) begin
        if(when_Fp16Ops_l175_2) begin
          _zz_sumL0_2 = 16'h7e00;
        end else begin
          _zz_sumL0_2 = _zz_when_Fp16Ops_l186_2;
        end
      end else begin
        if(when_Fp16Ops_l180_2) begin
          _zz_sumL0_2 = _zz_when_Fp16Ops_l186_2;
        end else begin
          if(when_Fp16Ops_l182_2) begin
            _zz_sumL0_2 = _zz_when_Fp16Ops_l188_2;
          end else begin
            if(when_Fp16Ops_l184_2) begin
              _zz_sumL0_2 = 16'h0;
            end else begin
              if(when_Fp16Ops_l186_2) begin
                _zz_sumL0_2 = _zz_when_Fp16Ops_l188_2;
              end else begin
                if(when_Fp16Ops_l188_2) begin
                  _zz_sumL0_2 = _zz_when_Fp16Ops_l186_2;
                end else begin
                  if(when_Fp16Ops_l234_2) begin
                    _zz_sumL0_2 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l306_2) begin
                      _zz_sumL0_2 = {{_zz_when_Fp16Ops_l226_11,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l308_2) begin
                        _zz_sumL0_2 = {_zz_when_Fp16Ops_l226_11,15'h0};
                      end else begin
                        _zz_sumL0_2 = {{_zz_when_Fp16Ops_l226_11,_zz__zz_sumL0_2},_zz_sumL0_2_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l226_9 = {1'b1,_zz_when_Fp16Ops_l188_2[9 : 0]};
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
      _zz_sumL0_2_1 = 10'h0;
    end else begin
      _zz_sumL0_2_1 = _zz_when_Fp16Ops_l300_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l306_2 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l306_2));
  assign when_Fp16Ops_l308_2 = ($signed(_zz_when_Fp16Ops_l306_2) <= $signed(8'h0));
  assign when_Fp16Ops_l174_2 = (when_Fp16Ops_l180_2 && when_Fp16Ops_l182_2);
  assign when_Fp16Ops_l184_2 = (when_Fp16Ops_l186_2 && when_Fp16Ops_l188_2);
  assign sumL0_2 = _zz_sumL0_2;
  assign _zz_when_Fp16Ops_l186_3 = (((sumElems_6[14 : 10] == 5'h0) && (sumElems_6[9 : 0] != 10'h0)) ? {sumElems_6[15],15'h0} : sumElems_6);
  assign _zz_when_Fp16Ops_l188_3 = (((sumElems_7[14 : 10] == 5'h0) && (sumElems_7[9 : 0] != 10'h0)) ? {sumElems_7[15],15'h0} : sumElems_7);
  assign _zz_when_Fp16Ops_l175_6 = _zz_when_Fp16Ops_l186_3[15];
  assign _zz_when_Fp16Ops_l175_7 = _zz_when_Fp16Ops_l188_3[15];
  assign _zz_when_Fp16Ops_l215_12 = _zz_when_Fp16Ops_l186_3[14 : 10];
  assign _zz_when_Fp16Ops_l215_13 = _zz_when_Fp16Ops_l188_3[14 : 10];
  assign when_Fp16Ops_l186_3 = (_zz_when_Fp16Ops_l186_3[14 : 0] == 15'h0);
  assign when_Fp16Ops_l188_3 = (_zz_when_Fp16Ops_l188_3[14 : 0] == 15'h0);
  assign when_Fp16Ops_l180_3 = ((_zz_when_Fp16Ops_l186_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l182_3 = ((_zz_when_Fp16Ops_l188_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l172_3 = (((_zz_when_Fp16Ops_l186_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_3[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l188_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_3[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l172_3) begin
      _zz_sumL0_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l174_3) begin
        if(when_Fp16Ops_l175_3) begin
          _zz_sumL0_3 = 16'h7e00;
        end else begin
          _zz_sumL0_3 = _zz_when_Fp16Ops_l186_3;
        end
      end else begin
        if(when_Fp16Ops_l180_3) begin
          _zz_sumL0_3 = _zz_when_Fp16Ops_l186_3;
        end else begin
          if(when_Fp16Ops_l182_3) begin
            _zz_sumL0_3 = _zz_when_Fp16Ops_l188_3;
          end else begin
            if(when_Fp16Ops_l184_3) begin
              _zz_sumL0_3 = 16'h0;
            end else begin
              if(when_Fp16Ops_l186_3) begin
                _zz_sumL0_3 = _zz_when_Fp16Ops_l188_3;
              end else begin
                if(when_Fp16Ops_l188_3) begin
                  _zz_sumL0_3 = _zz_when_Fp16Ops_l186_3;
                end else begin
                  if(when_Fp16Ops_l234_3) begin
                    _zz_sumL0_3 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l306_3) begin
                      _zz_sumL0_3 = {{_zz_when_Fp16Ops_l226_15,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l308_3) begin
                        _zz_sumL0_3 = {_zz_when_Fp16Ops_l226_15,15'h0};
                      end else begin
                        _zz_sumL0_3 = {{_zz_when_Fp16Ops_l226_15,_zz__zz_sumL0_3},_zz_sumL0_3_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l226_13 = {1'b1,_zz_when_Fp16Ops_l188_3[9 : 0]};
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
      _zz_sumL0_3_1 = 10'h0;
    end else begin
      _zz_sumL0_3_1 = _zz_when_Fp16Ops_l300_7[9 : 0];
    end
  end

  assign when_Fp16Ops_l306_3 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l306_3));
  assign when_Fp16Ops_l308_3 = ($signed(_zz_when_Fp16Ops_l306_3) <= $signed(8'h0));
  assign when_Fp16Ops_l174_3 = (when_Fp16Ops_l180_3 && when_Fp16Ops_l182_3);
  assign when_Fp16Ops_l184_3 = (when_Fp16Ops_l186_3 && when_Fp16Ops_l188_3);
  assign sumL0_3 = _zz_sumL0_3;
  assign _zz_when_Fp16Ops_l186_4 = (((sumL0_0[14 : 10] == 5'h0) && (sumL0_0[9 : 0] != 10'h0)) ? {sumL0_0[15],15'h0} : sumL0_0);
  assign _zz_when_Fp16Ops_l188_4 = (((sumL0_1[14 : 10] == 5'h0) && (sumL0_1[9 : 0] != 10'h0)) ? {sumL0_1[15],15'h0} : sumL0_1);
  assign _zz_when_Fp16Ops_l175_8 = _zz_when_Fp16Ops_l186_4[15];
  assign _zz_when_Fp16Ops_l175_9 = _zz_when_Fp16Ops_l188_4[15];
  assign _zz_when_Fp16Ops_l215_16 = _zz_when_Fp16Ops_l186_4[14 : 10];
  assign _zz_when_Fp16Ops_l215_17 = _zz_when_Fp16Ops_l188_4[14 : 10];
  assign when_Fp16Ops_l186_4 = (_zz_when_Fp16Ops_l186_4[14 : 0] == 15'h0);
  assign when_Fp16Ops_l188_4 = (_zz_when_Fp16Ops_l188_4[14 : 0] == 15'h0);
  assign when_Fp16Ops_l180_4 = ((_zz_when_Fp16Ops_l186_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_4[9 : 0] == 10'h0));
  assign when_Fp16Ops_l182_4 = ((_zz_when_Fp16Ops_l188_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_4[9 : 0] == 10'h0));
  assign when_Fp16Ops_l172_4 = (((_zz_when_Fp16Ops_l186_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_4[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l188_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_4[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l172_4) begin
      _zz_sumL1_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l174_4) begin
        if(when_Fp16Ops_l175_4) begin
          _zz_sumL1_0 = 16'h7e00;
        end else begin
          _zz_sumL1_0 = _zz_when_Fp16Ops_l186_4;
        end
      end else begin
        if(when_Fp16Ops_l180_4) begin
          _zz_sumL1_0 = _zz_when_Fp16Ops_l186_4;
        end else begin
          if(when_Fp16Ops_l182_4) begin
            _zz_sumL1_0 = _zz_when_Fp16Ops_l188_4;
          end else begin
            if(when_Fp16Ops_l184_4) begin
              _zz_sumL1_0 = 16'h0;
            end else begin
              if(when_Fp16Ops_l186_4) begin
                _zz_sumL1_0 = _zz_when_Fp16Ops_l188_4;
              end else begin
                if(when_Fp16Ops_l188_4) begin
                  _zz_sumL1_0 = _zz_when_Fp16Ops_l186_4;
                end else begin
                  if(when_Fp16Ops_l234_4) begin
                    _zz_sumL1_0 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l306_4) begin
                      _zz_sumL1_0 = {{_zz_when_Fp16Ops_l226_19,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l308_4) begin
                        _zz_sumL1_0 = {_zz_when_Fp16Ops_l226_19,15'h0};
                      end else begin
                        _zz_sumL1_0 = {{_zz_when_Fp16Ops_l226_19,_zz__zz_sumL1_0},_zz_sumL1_0_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l226_17 = {1'b1,_zz_when_Fp16Ops_l188_4[9 : 0]};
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
      _zz_sumL1_0_1 = 10'h0;
    end else begin
      _zz_sumL1_0_1 = _zz_when_Fp16Ops_l300_9[9 : 0];
    end
  end

  assign when_Fp16Ops_l306_4 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l306_4));
  assign when_Fp16Ops_l308_4 = ($signed(_zz_when_Fp16Ops_l306_4) <= $signed(8'h0));
  assign when_Fp16Ops_l174_4 = (when_Fp16Ops_l180_4 && when_Fp16Ops_l182_4);
  assign when_Fp16Ops_l184_4 = (when_Fp16Ops_l186_4 && when_Fp16Ops_l188_4);
  assign sumL1_0 = _zz_sumL1_0;
  assign _zz_when_Fp16Ops_l186_5 = (((sumL0_2[14 : 10] == 5'h0) && (sumL0_2[9 : 0] != 10'h0)) ? {sumL0_2[15],15'h0} : sumL0_2);
  assign _zz_when_Fp16Ops_l188_5 = (((sumL0_3[14 : 10] == 5'h0) && (sumL0_3[9 : 0] != 10'h0)) ? {sumL0_3[15],15'h0} : sumL0_3);
  assign _zz_when_Fp16Ops_l175_10 = _zz_when_Fp16Ops_l186_5[15];
  assign _zz_when_Fp16Ops_l175_11 = _zz_when_Fp16Ops_l188_5[15];
  assign _zz_when_Fp16Ops_l215_20 = _zz_when_Fp16Ops_l186_5[14 : 10];
  assign _zz_when_Fp16Ops_l215_21 = _zz_when_Fp16Ops_l188_5[14 : 10];
  assign when_Fp16Ops_l186_5 = (_zz_when_Fp16Ops_l186_5[14 : 0] == 15'h0);
  assign when_Fp16Ops_l188_5 = (_zz_when_Fp16Ops_l188_5[14 : 0] == 15'h0);
  assign when_Fp16Ops_l180_5 = ((_zz_when_Fp16Ops_l186_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l182_5 = ((_zz_when_Fp16Ops_l188_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l172_5 = (((_zz_when_Fp16Ops_l186_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_5[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l188_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_5[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l172_5) begin
      _zz_sumL1_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l174_5) begin
        if(when_Fp16Ops_l175_5) begin
          _zz_sumL1_1 = 16'h7e00;
        end else begin
          _zz_sumL1_1 = _zz_when_Fp16Ops_l186_5;
        end
      end else begin
        if(when_Fp16Ops_l180_5) begin
          _zz_sumL1_1 = _zz_when_Fp16Ops_l186_5;
        end else begin
          if(when_Fp16Ops_l182_5) begin
            _zz_sumL1_1 = _zz_when_Fp16Ops_l188_5;
          end else begin
            if(when_Fp16Ops_l184_5) begin
              _zz_sumL1_1 = 16'h0;
            end else begin
              if(when_Fp16Ops_l186_5) begin
                _zz_sumL1_1 = _zz_when_Fp16Ops_l188_5;
              end else begin
                if(when_Fp16Ops_l188_5) begin
                  _zz_sumL1_1 = _zz_when_Fp16Ops_l186_5;
                end else begin
                  if(when_Fp16Ops_l234_5) begin
                    _zz_sumL1_1 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l306_5) begin
                      _zz_sumL1_1 = {{_zz_when_Fp16Ops_l226_23,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l308_5) begin
                        _zz_sumL1_1 = {_zz_when_Fp16Ops_l226_23,15'h0};
                      end else begin
                        _zz_sumL1_1 = {{_zz_when_Fp16Ops_l226_23,_zz__zz_sumL1_1},_zz_sumL1_1_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l226_21 = {1'b1,_zz_when_Fp16Ops_l188_5[9 : 0]};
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
      _zz_sumL1_1_1 = 10'h0;
    end else begin
      _zz_sumL1_1_1 = _zz_when_Fp16Ops_l300_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l306_5 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l306_5));
  assign when_Fp16Ops_l308_5 = ($signed(_zz_when_Fp16Ops_l306_5) <= $signed(8'h0));
  assign when_Fp16Ops_l174_5 = (when_Fp16Ops_l180_5 && when_Fp16Ops_l182_5);
  assign when_Fp16Ops_l184_5 = (when_Fp16Ops_l186_5 && when_Fp16Ops_l188_5);
  assign sumL1_1 = _zz_sumL1_1;
  assign _zz_sumResult = (((sumL1_0[14 : 10] == 5'h0) && (sumL1_0[9 : 0] != 10'h0)) ? {sumL1_0[15],15'h0} : sumL1_0);
  assign _zz_sumResult_1 = (((sumL1_1[14 : 10] == 5'h0) && (sumL1_1[9 : 0] != 10'h0)) ? {sumL1_1[15],15'h0} : sumL1_1);
  assign _zz_when_Fp16Ops_l175_12 = _zz_sumResult[15];
  assign _zz_when_Fp16Ops_l175_13 = _zz_sumResult_1[15];
  assign _zz_when_Fp16Ops_l215_24 = _zz_sumResult[14 : 10];
  assign _zz_when_Fp16Ops_l215_25 = _zz_sumResult_1[14 : 10];
  assign when_Fp16Ops_l186_6 = (_zz_sumResult[14 : 0] == 15'h0);
  assign when_Fp16Ops_l188_6 = (_zz_sumResult_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l180_6 = ((_zz_sumResult[14 : 10] == 5'h1f) && (_zz_sumResult[9 : 0] == 10'h0));
  assign when_Fp16Ops_l182_6 = ((_zz_sumResult_1[14 : 10] == 5'h1f) && (_zz_sumResult_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l172_6 = (((_zz_sumResult[14 : 10] == 5'h1f) && (_zz_sumResult[9 : 0] != 10'h0)) || ((_zz_sumResult_1[14 : 10] == 5'h1f) && (_zz_sumResult_1[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l172_6) begin
      sumResult = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l174_6) begin
        if(when_Fp16Ops_l175_6) begin
          sumResult = 16'h7e00;
        end else begin
          sumResult = _zz_sumResult;
        end
      end else begin
        if(when_Fp16Ops_l180_6) begin
          sumResult = _zz_sumResult;
        end else begin
          if(when_Fp16Ops_l182_6) begin
            sumResult = _zz_sumResult_1;
          end else begin
            if(when_Fp16Ops_l184_6) begin
              sumResult = 16'h0;
            end else begin
              if(when_Fp16Ops_l186_6) begin
                sumResult = _zz_sumResult_1;
              end else begin
                if(when_Fp16Ops_l188_6) begin
                  sumResult = _zz_sumResult;
                end else begin
                  if(when_Fp16Ops_l234_6) begin
                    sumResult = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l306_6) begin
                      sumResult = {{_zz_sumResult_2,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l308_6) begin
                        sumResult = {_zz_sumResult_2,15'h0};
                      end else begin
                        sumResult = {{_zz_sumResult_2,_zz_sumResult_6},_zz_sumResult_5};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l226_24 = {1'b1,_zz_sumResult[9 : 0]};
  assign _zz_when_Fp16Ops_l226_25 = {1'b1,_zz_sumResult_1[9 : 0]};
  assign _zz_when_Fp16Ops_l226_26 = ((_zz_when_Fp16Ops_l215_24 < _zz_when_Fp16Ops_l215_25) || ((_zz_when_Fp16Ops_l215_25 == _zz_when_Fp16Ops_l215_24) && (_zz_when_Fp16Ops_l226_24 < _zz_when_Fp16Ops_l226_25)));
  assign _zz_sumResult_2 = (_zz_when_Fp16Ops_l226_26 ? _zz_when_Fp16Ops_l175_13 : _zz_when_Fp16Ops_l175_12);
  assign _zz_sumResult_3 = (_zz_when_Fp16Ops_l226_26 ? _zz_when_Fp16Ops_l215_25 : _zz_when_Fp16Ops_l215_24);
  assign _zz_when_Fp16Ops_l215_26 = (_zz_sumResult_3 - (_zz_when_Fp16Ops_l226_26 ? _zz_when_Fp16Ops_l215_24 : _zz_when_Fp16Ops_l215_25));
  assign _zz_when_Fp16Ops_l234_18 = {(_zz_when_Fp16Ops_l226_26 ? _zz_when_Fp16Ops_l226_25 : _zz_when_Fp16Ops_l226_24),2'b00};
  assign when_Fp16Ops_l215_6 = (5'h0d <= _zz_when_Fp16Ops_l215_26);
  always @(*) begin
    if(when_Fp16Ops_l215_6) begin
      _zz_when_Fp16Ops_l234_19 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l234_19 = ({(_zz_when_Fp16Ops_l226_26 ? _zz_when_Fp16Ops_l226_24 : _zz_when_Fp16Ops_l226_25),2'b00} >>> _zz_when_Fp16Ops_l215_26);
    end
  end

  assign when_Fp16Ops_l226_6 = (_zz_sumResult_2 != (_zz_when_Fp16Ops_l226_26 ? _zz_when_Fp16Ops_l175_12 : _zz_when_Fp16Ops_l175_13));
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
  assign _zz_sumResult_4 = ($signed(_zz__zz_sumResult_4) + $signed(_zz__zz_sumResult_4_6));
  always @(*) begin
    if(when_Fp16Ops_l300_6) begin
      _zz_sumResult_5 = 10'h0;
    end else begin
      _zz_sumResult_5 = _zz_when_Fp16Ops_l300_13[9 : 0];
    end
  end

  assign when_Fp16Ops_l306_6 = ($signed(8'h1f) <= $signed(_zz_sumResult_4));
  assign when_Fp16Ops_l308_6 = ($signed(_zz_sumResult_4) <= $signed(8'h0));
  assign when_Fp16Ops_l174_6 = (when_Fp16Ops_l180_6 && when_Fp16Ops_l182_6);
  assign when_Fp16Ops_l184_6 = (when_Fp16Ops_l186_6 && when_Fp16Ops_l188_6);
  assign prefixVals_0 = (valid_0 ? sumElems_0 : 16'h0);
  assign _zz_when_Fp16Ops_l186_6 = (((prefixVals_0[14 : 10] == 5'h0) && (prefixVals_0[9 : 0] != 10'h0)) ? {prefixVals_0[15],15'h0} : prefixVals_0);
  assign _zz_when_Fp16Ops_l188_6 = (((sumElems_1[14 : 10] == 5'h0) && (sumElems_1[9 : 0] != 10'h0)) ? {sumElems_1[15],15'h0} : sumElems_1);
  assign _zz_when_Fp16Ops_l175_14 = _zz_when_Fp16Ops_l186_6[15];
  assign _zz_when_Fp16Ops_l175_15 = _zz_when_Fp16Ops_l188_6[15];
  assign _zz_when_Fp16Ops_l215_27 = _zz_when_Fp16Ops_l186_6[14 : 10];
  assign _zz_when_Fp16Ops_l215_28 = _zz_when_Fp16Ops_l188_6[14 : 10];
  assign when_Fp16Ops_l186_7 = (_zz_when_Fp16Ops_l186_6[14 : 0] == 15'h0);
  assign when_Fp16Ops_l188_7 = (_zz_when_Fp16Ops_l188_6[14 : 0] == 15'h0);
  assign when_Fp16Ops_l180_7 = ((_zz_when_Fp16Ops_l186_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_6[9 : 0] == 10'h0));
  assign when_Fp16Ops_l182_7 = ((_zz_when_Fp16Ops_l188_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_6[9 : 0] == 10'h0));
  assign when_Fp16Ops_l172_7 = (((_zz_when_Fp16Ops_l186_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_6[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l188_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_6[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l172_7) begin
      _zz_prefixVals_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l174_7) begin
        if(when_Fp16Ops_l175_7) begin
          _zz_prefixVals_1 = 16'h7e00;
        end else begin
          _zz_prefixVals_1 = _zz_when_Fp16Ops_l186_6;
        end
      end else begin
        if(when_Fp16Ops_l180_7) begin
          _zz_prefixVals_1 = _zz_when_Fp16Ops_l186_6;
        end else begin
          if(when_Fp16Ops_l182_7) begin
            _zz_prefixVals_1 = _zz_when_Fp16Ops_l188_6;
          end else begin
            if(when_Fp16Ops_l184_7) begin
              _zz_prefixVals_1 = 16'h0;
            end else begin
              if(when_Fp16Ops_l186_7) begin
                _zz_prefixVals_1 = _zz_when_Fp16Ops_l188_6;
              end else begin
                if(when_Fp16Ops_l188_7) begin
                  _zz_prefixVals_1 = _zz_when_Fp16Ops_l186_6;
                end else begin
                  if(when_Fp16Ops_l234_7) begin
                    _zz_prefixVals_1 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l306_7) begin
                      _zz_prefixVals_1 = {{_zz_when_Fp16Ops_l226_30,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l308_7) begin
                        _zz_prefixVals_1 = {_zz_when_Fp16Ops_l226_30,15'h0};
                      end else begin
                        _zz_prefixVals_1 = {{_zz_when_Fp16Ops_l226_30,_zz__zz_prefixVals_1},_zz_prefixVals_1_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l226_27 = {1'b1,_zz_when_Fp16Ops_l186_6[9 : 0]};
  assign _zz_when_Fp16Ops_l226_28 = {1'b1,_zz_when_Fp16Ops_l188_6[9 : 0]};
  assign _zz_when_Fp16Ops_l226_29 = ((_zz_when_Fp16Ops_l215_27 < _zz_when_Fp16Ops_l215_28) || ((_zz_when_Fp16Ops_l215_28 == _zz_when_Fp16Ops_l215_27) && (_zz_when_Fp16Ops_l226_27 < _zz_when_Fp16Ops_l226_28)));
  assign _zz_when_Fp16Ops_l226_30 = (_zz_when_Fp16Ops_l226_29 ? _zz_when_Fp16Ops_l175_15 : _zz_when_Fp16Ops_l175_14);
  assign _zz_when_Fp16Ops_l215_29 = (_zz_when_Fp16Ops_l226_29 ? _zz_when_Fp16Ops_l215_28 : _zz_when_Fp16Ops_l215_27);
  assign _zz_when_Fp16Ops_l215_30 = (_zz_when_Fp16Ops_l215_29 - (_zz_when_Fp16Ops_l226_29 ? _zz_when_Fp16Ops_l215_27 : _zz_when_Fp16Ops_l215_28));
  assign _zz_when_Fp16Ops_l234_21 = {(_zz_when_Fp16Ops_l226_29 ? _zz_when_Fp16Ops_l226_28 : _zz_when_Fp16Ops_l226_27),2'b00};
  assign when_Fp16Ops_l215_7 = (5'h0d <= _zz_when_Fp16Ops_l215_30);
  always @(*) begin
    if(when_Fp16Ops_l215_7) begin
      _zz_when_Fp16Ops_l234_22 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l234_22 = ({(_zz_when_Fp16Ops_l226_29 ? _zz_when_Fp16Ops_l226_27 : _zz_when_Fp16Ops_l226_28),2'b00} >>> _zz_when_Fp16Ops_l215_30);
    end
  end

  assign when_Fp16Ops_l226_7 = (_zz_when_Fp16Ops_l226_30 != (_zz_when_Fp16Ops_l226_29 ? _zz_when_Fp16Ops_l175_14 : _zz_when_Fp16Ops_l175_15));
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
  assign _zz_when_Fp16Ops_l306_6 = ($signed(_zz__zz_when_Fp16Ops_l306_6_1) + $signed(_zz__zz_when_Fp16Ops_l306_6_7));
  always @(*) begin
    if(when_Fp16Ops_l300_7) begin
      _zz_prefixVals_1_1 = 10'h0;
    end else begin
      _zz_prefixVals_1_1 = _zz_when_Fp16Ops_l300_15[9 : 0];
    end
  end

  assign when_Fp16Ops_l306_7 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l306_6));
  assign when_Fp16Ops_l308_7 = ($signed(_zz_when_Fp16Ops_l306_6) <= $signed(8'h0));
  assign when_Fp16Ops_l174_7 = (when_Fp16Ops_l180_7 && when_Fp16Ops_l182_7);
  assign when_Fp16Ops_l184_7 = (when_Fp16Ops_l186_7 && when_Fp16Ops_l188_7);
  assign prefixVals_1 = (valid_1 ? _zz_prefixVals_1 : prefixVals_0);
  assign _zz_when_Fp16Ops_l186_7 = (((prefixVals_1[14 : 10] == 5'h0) && (prefixVals_1[9 : 0] != 10'h0)) ? {prefixVals_1[15],15'h0} : prefixVals_1);
  assign _zz_when_Fp16Ops_l188_7 = (((sumElems_2[14 : 10] == 5'h0) && (sumElems_2[9 : 0] != 10'h0)) ? {sumElems_2[15],15'h0} : sumElems_2);
  assign _zz_when_Fp16Ops_l175_16 = _zz_when_Fp16Ops_l186_7[15];
  assign _zz_when_Fp16Ops_l175_17 = _zz_when_Fp16Ops_l188_7[15];
  assign _zz_when_Fp16Ops_l215_31 = _zz_when_Fp16Ops_l186_7[14 : 10];
  assign _zz_when_Fp16Ops_l215_32 = _zz_when_Fp16Ops_l188_7[14 : 10];
  assign when_Fp16Ops_l186_8 = (_zz_when_Fp16Ops_l186_7[14 : 0] == 15'h0);
  assign when_Fp16Ops_l188_8 = (_zz_when_Fp16Ops_l188_7[14 : 0] == 15'h0);
  assign when_Fp16Ops_l180_8 = ((_zz_when_Fp16Ops_l186_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l182_8 = ((_zz_when_Fp16Ops_l188_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l172_8 = (((_zz_when_Fp16Ops_l186_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_7[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l188_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_7[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l172_8) begin
      _zz_prefixVals_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l174_8) begin
        if(when_Fp16Ops_l175_8) begin
          _zz_prefixVals_2 = 16'h7e00;
        end else begin
          _zz_prefixVals_2 = _zz_when_Fp16Ops_l186_7;
        end
      end else begin
        if(when_Fp16Ops_l180_8) begin
          _zz_prefixVals_2 = _zz_when_Fp16Ops_l186_7;
        end else begin
          if(when_Fp16Ops_l182_8) begin
            _zz_prefixVals_2 = _zz_when_Fp16Ops_l188_7;
          end else begin
            if(when_Fp16Ops_l184_8) begin
              _zz_prefixVals_2 = 16'h0;
            end else begin
              if(when_Fp16Ops_l186_8) begin
                _zz_prefixVals_2 = _zz_when_Fp16Ops_l188_7;
              end else begin
                if(when_Fp16Ops_l188_8) begin
                  _zz_prefixVals_2 = _zz_when_Fp16Ops_l186_7;
                end else begin
                  if(when_Fp16Ops_l234_8) begin
                    _zz_prefixVals_2 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l306_8) begin
                      _zz_prefixVals_2 = {{_zz_when_Fp16Ops_l226_34,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l308_8) begin
                        _zz_prefixVals_2 = {_zz_when_Fp16Ops_l226_34,15'h0};
                      end else begin
                        _zz_prefixVals_2 = {{_zz_when_Fp16Ops_l226_34,_zz__zz_prefixVals_2},_zz_prefixVals_2_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l175_8 = (_zz_when_Fp16Ops_l175_16 != _zz_when_Fp16Ops_l175_17);
  assign _zz_when_Fp16Ops_l226_31 = {1'b1,_zz_when_Fp16Ops_l186_7[9 : 0]};
  assign _zz_when_Fp16Ops_l226_32 = {1'b1,_zz_when_Fp16Ops_l188_7[9 : 0]};
  assign _zz_when_Fp16Ops_l226_33 = ((_zz_when_Fp16Ops_l215_31 < _zz_when_Fp16Ops_l215_32) || ((_zz_when_Fp16Ops_l215_32 == _zz_when_Fp16Ops_l215_31) && (_zz_when_Fp16Ops_l226_31 < _zz_when_Fp16Ops_l226_32)));
  assign _zz_when_Fp16Ops_l226_34 = (_zz_when_Fp16Ops_l226_33 ? _zz_when_Fp16Ops_l175_17 : _zz_when_Fp16Ops_l175_16);
  assign _zz_when_Fp16Ops_l215_33 = (_zz_when_Fp16Ops_l226_33 ? _zz_when_Fp16Ops_l215_32 : _zz_when_Fp16Ops_l215_31);
  assign _zz_when_Fp16Ops_l215_34 = (_zz_when_Fp16Ops_l215_33 - (_zz_when_Fp16Ops_l226_33 ? _zz_when_Fp16Ops_l215_31 : _zz_when_Fp16Ops_l215_32));
  assign _zz_when_Fp16Ops_l234_24 = {(_zz_when_Fp16Ops_l226_33 ? _zz_when_Fp16Ops_l226_32 : _zz_when_Fp16Ops_l226_31),2'b00};
  assign when_Fp16Ops_l215_8 = (5'h0d <= _zz_when_Fp16Ops_l215_34);
  always @(*) begin
    if(when_Fp16Ops_l215_8) begin
      _zz_when_Fp16Ops_l234_25 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l234_25 = ({(_zz_when_Fp16Ops_l226_33 ? _zz_when_Fp16Ops_l226_31 : _zz_when_Fp16Ops_l226_32),2'b00} >>> _zz_when_Fp16Ops_l215_34);
    end
  end

  assign when_Fp16Ops_l226_8 = (_zz_when_Fp16Ops_l226_34 != (_zz_when_Fp16Ops_l226_33 ? _zz_when_Fp16Ops_l175_16 : _zz_when_Fp16Ops_l175_17));
  always @(*) begin
    if(when_Fp16Ops_l226_8) begin
      _zz_when_Fp16Ops_l234_26 = (_zz__zz_when_Fp16Ops_l234_26 - _zz__zz_when_Fp16Ops_l234_26_1);
    end else begin
      _zz_when_Fp16Ops_l234_26 = (_zz__zz_when_Fp16Ops_l234_26_2 + _zz__zz_when_Fp16Ops_l234_26_3);
    end
  end

  assign when_Fp16Ops_l234_8 = (_zz_when_Fp16Ops_l234_26 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l274_8 = 4'b0000;
    if(when_Fp16Ops_l246_8) begin
      switch_Fp16Ops_l274_8 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l247_8) begin
        switch_Fp16Ops_l274_8 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l248_8) begin
          switch_Fp16Ops_l274_8 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l249_8) begin
            switch_Fp16Ops_l274_8 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l250_8) begin
              switch_Fp16Ops_l274_8 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l251_8) begin
                switch_Fp16Ops_l274_8 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l252_8) begin
                  switch_Fp16Ops_l274_8 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l253_8) begin
                    switch_Fp16Ops_l274_8 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l254_8) begin
                      switch_Fp16Ops_l274_8 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l255_8) begin
                        switch_Fp16Ops_l274_8 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l256_8) begin
                          switch_Fp16Ops_l274_8 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l257_8) begin
                            switch_Fp16Ops_l274_8 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l258_8) begin
                              switch_Fp16Ops_l274_8 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l274_8 = 4'b0000;
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l246_8 = _zz_when_Fp16Ops_l234_26[13];
  assign when_Fp16Ops_l247_8 = _zz_when_Fp16Ops_l234_26[12];
  assign when_Fp16Ops_l248_8 = _zz_when_Fp16Ops_l234_26[11];
  assign when_Fp16Ops_l249_8 = _zz_when_Fp16Ops_l234_26[10];
  assign when_Fp16Ops_l250_8 = _zz_when_Fp16Ops_l234_26[9];
  assign when_Fp16Ops_l251_8 = _zz_when_Fp16Ops_l234_26[8];
  assign when_Fp16Ops_l252_8 = _zz_when_Fp16Ops_l234_26[7];
  assign when_Fp16Ops_l253_8 = _zz_when_Fp16Ops_l234_26[6];
  assign when_Fp16Ops_l254_8 = _zz_when_Fp16Ops_l234_26[5];
  assign when_Fp16Ops_l255_8 = _zz_when_Fp16Ops_l234_26[4];
  assign when_Fp16Ops_l256_8 = _zz_when_Fp16Ops_l234_26[3];
  assign when_Fp16Ops_l257_8 = _zz_when_Fp16Ops_l234_26[2];
  assign when_Fp16Ops_l258_8 = _zz_when_Fp16Ops_l234_26[1];
  always @(*) begin
    case(switch_Fp16Ops_l274_8)
      4'b1101 : begin
        _zz_when_Fp16Ops_l300_16 = (_zz_when_Fp16Ops_l234_26 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l300_16 = _zz_when_Fp16Ops_l234_26;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l300_16 = (_zz_when_Fp16Ops_l234_26 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l300_16 = (_zz_when_Fp16Ops_l234_26 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l300_16 = (_zz_when_Fp16Ops_l234_26 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l300_16 = (_zz_when_Fp16Ops_l234_26 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l300_16 = (_zz_when_Fp16Ops_l234_26 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l300_16 = (_zz_when_Fp16Ops_l234_26 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l300_16 = (_zz_when_Fp16Ops_l234_26 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l300_16 = (_zz_when_Fp16Ops_l234_26 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l300_16 = (_zz_when_Fp16Ops_l234_26 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l300_16 = (_zz_when_Fp16Ops_l234_26 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l300_16 = (_zz_when_Fp16Ops_l234_26 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l300_16 = (_zz_when_Fp16Ops_l234_26 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l300_17 = (_zz__zz_when_Fp16Ops_l300_17 + _zz__zz_when_Fp16Ops_l300_17_2);
  assign when_Fp16Ops_l300_8 = _zz_when_Fp16Ops_l300_17[10];
  assign _zz_when_Fp16Ops_l306_7 = ($signed(_zz__zz_when_Fp16Ops_l306_7_1) + $signed(_zz__zz_when_Fp16Ops_l306_7_7));
  always @(*) begin
    if(when_Fp16Ops_l300_8) begin
      _zz_prefixVals_2_1 = 10'h0;
    end else begin
      _zz_prefixVals_2_1 = _zz_when_Fp16Ops_l300_17[9 : 0];
    end
  end

  assign when_Fp16Ops_l306_8 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l306_7));
  assign when_Fp16Ops_l308_8 = ($signed(_zz_when_Fp16Ops_l306_7) <= $signed(8'h0));
  assign when_Fp16Ops_l174_8 = (when_Fp16Ops_l180_8 && when_Fp16Ops_l182_8);
  assign when_Fp16Ops_l184_8 = (when_Fp16Ops_l186_8 && when_Fp16Ops_l188_8);
  assign prefixVals_2 = (valid_2 ? _zz_prefixVals_2 : prefixVals_1);
  assign _zz_when_Fp16Ops_l186_8 = (((prefixVals_2[14 : 10] == 5'h0) && (prefixVals_2[9 : 0] != 10'h0)) ? {prefixVals_2[15],15'h0} : prefixVals_2);
  assign _zz_when_Fp16Ops_l188_8 = (((sumElems_3[14 : 10] == 5'h0) && (sumElems_3[9 : 0] != 10'h0)) ? {sumElems_3[15],15'h0} : sumElems_3);
  assign _zz_when_Fp16Ops_l175_18 = _zz_when_Fp16Ops_l186_8[15];
  assign _zz_when_Fp16Ops_l175_19 = _zz_when_Fp16Ops_l188_8[15];
  assign _zz_when_Fp16Ops_l215_35 = _zz_when_Fp16Ops_l186_8[14 : 10];
  assign _zz_when_Fp16Ops_l215_36 = _zz_when_Fp16Ops_l188_8[14 : 10];
  assign when_Fp16Ops_l186_9 = (_zz_when_Fp16Ops_l186_8[14 : 0] == 15'h0);
  assign when_Fp16Ops_l188_9 = (_zz_when_Fp16Ops_l188_8[14 : 0] == 15'h0);
  assign when_Fp16Ops_l180_9 = ((_zz_when_Fp16Ops_l186_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_8[9 : 0] == 10'h0));
  assign when_Fp16Ops_l182_9 = ((_zz_when_Fp16Ops_l188_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_8[9 : 0] == 10'h0));
  assign when_Fp16Ops_l172_9 = (((_zz_when_Fp16Ops_l186_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_8[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l188_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_8[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l172_9) begin
      _zz_prefixVals_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l174_9) begin
        if(when_Fp16Ops_l175_9) begin
          _zz_prefixVals_3 = 16'h7e00;
        end else begin
          _zz_prefixVals_3 = _zz_when_Fp16Ops_l186_8;
        end
      end else begin
        if(when_Fp16Ops_l180_9) begin
          _zz_prefixVals_3 = _zz_when_Fp16Ops_l186_8;
        end else begin
          if(when_Fp16Ops_l182_9) begin
            _zz_prefixVals_3 = _zz_when_Fp16Ops_l188_8;
          end else begin
            if(when_Fp16Ops_l184_9) begin
              _zz_prefixVals_3 = 16'h0;
            end else begin
              if(when_Fp16Ops_l186_9) begin
                _zz_prefixVals_3 = _zz_when_Fp16Ops_l188_8;
              end else begin
                if(when_Fp16Ops_l188_9) begin
                  _zz_prefixVals_3 = _zz_when_Fp16Ops_l186_8;
                end else begin
                  if(when_Fp16Ops_l234_9) begin
                    _zz_prefixVals_3 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l306_9) begin
                      _zz_prefixVals_3 = {{_zz_when_Fp16Ops_l226_38,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l308_9) begin
                        _zz_prefixVals_3 = {_zz_when_Fp16Ops_l226_38,15'h0};
                      end else begin
                        _zz_prefixVals_3 = {{_zz_when_Fp16Ops_l226_38,_zz__zz_prefixVals_3},_zz_prefixVals_3_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l175_9 = (_zz_when_Fp16Ops_l175_18 != _zz_when_Fp16Ops_l175_19);
  assign _zz_when_Fp16Ops_l226_35 = {1'b1,_zz_when_Fp16Ops_l186_8[9 : 0]};
  assign _zz_when_Fp16Ops_l226_36 = {1'b1,_zz_when_Fp16Ops_l188_8[9 : 0]};
  assign _zz_when_Fp16Ops_l226_37 = ((_zz_when_Fp16Ops_l215_35 < _zz_when_Fp16Ops_l215_36) || ((_zz_when_Fp16Ops_l215_36 == _zz_when_Fp16Ops_l215_35) && (_zz_when_Fp16Ops_l226_35 < _zz_when_Fp16Ops_l226_36)));
  assign _zz_when_Fp16Ops_l226_38 = (_zz_when_Fp16Ops_l226_37 ? _zz_when_Fp16Ops_l175_19 : _zz_when_Fp16Ops_l175_18);
  assign _zz_when_Fp16Ops_l215_37 = (_zz_when_Fp16Ops_l226_37 ? _zz_when_Fp16Ops_l215_36 : _zz_when_Fp16Ops_l215_35);
  assign _zz_when_Fp16Ops_l215_38 = (_zz_when_Fp16Ops_l215_37 - (_zz_when_Fp16Ops_l226_37 ? _zz_when_Fp16Ops_l215_35 : _zz_when_Fp16Ops_l215_36));
  assign _zz_when_Fp16Ops_l234_27 = {(_zz_when_Fp16Ops_l226_37 ? _zz_when_Fp16Ops_l226_36 : _zz_when_Fp16Ops_l226_35),2'b00};
  assign when_Fp16Ops_l215_9 = (5'h0d <= _zz_when_Fp16Ops_l215_38);
  always @(*) begin
    if(when_Fp16Ops_l215_9) begin
      _zz_when_Fp16Ops_l234_28 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l234_28 = ({(_zz_when_Fp16Ops_l226_37 ? _zz_when_Fp16Ops_l226_35 : _zz_when_Fp16Ops_l226_36),2'b00} >>> _zz_when_Fp16Ops_l215_38);
    end
  end

  assign when_Fp16Ops_l226_9 = (_zz_when_Fp16Ops_l226_38 != (_zz_when_Fp16Ops_l226_37 ? _zz_when_Fp16Ops_l175_18 : _zz_when_Fp16Ops_l175_19));
  always @(*) begin
    if(when_Fp16Ops_l226_9) begin
      _zz_when_Fp16Ops_l234_29 = (_zz__zz_when_Fp16Ops_l234_29 - _zz__zz_when_Fp16Ops_l234_29_1);
    end else begin
      _zz_when_Fp16Ops_l234_29 = (_zz__zz_when_Fp16Ops_l234_29_2 + _zz__zz_when_Fp16Ops_l234_29_3);
    end
  end

  assign when_Fp16Ops_l234_9 = (_zz_when_Fp16Ops_l234_29 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l274_9 = 4'b0000;
    if(when_Fp16Ops_l246_9) begin
      switch_Fp16Ops_l274_9 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l247_9) begin
        switch_Fp16Ops_l274_9 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l248_9) begin
          switch_Fp16Ops_l274_9 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l249_9) begin
            switch_Fp16Ops_l274_9 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l250_9) begin
              switch_Fp16Ops_l274_9 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l251_9) begin
                switch_Fp16Ops_l274_9 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l252_9) begin
                  switch_Fp16Ops_l274_9 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l253_9) begin
                    switch_Fp16Ops_l274_9 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l254_9) begin
                      switch_Fp16Ops_l274_9 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l255_9) begin
                        switch_Fp16Ops_l274_9 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l256_9) begin
                          switch_Fp16Ops_l274_9 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l257_9) begin
                            switch_Fp16Ops_l274_9 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l258_9) begin
                              switch_Fp16Ops_l274_9 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l274_9 = 4'b0000;
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l246_9 = _zz_when_Fp16Ops_l234_29[13];
  assign when_Fp16Ops_l247_9 = _zz_when_Fp16Ops_l234_29[12];
  assign when_Fp16Ops_l248_9 = _zz_when_Fp16Ops_l234_29[11];
  assign when_Fp16Ops_l249_9 = _zz_when_Fp16Ops_l234_29[10];
  assign when_Fp16Ops_l250_9 = _zz_when_Fp16Ops_l234_29[9];
  assign when_Fp16Ops_l251_9 = _zz_when_Fp16Ops_l234_29[8];
  assign when_Fp16Ops_l252_9 = _zz_when_Fp16Ops_l234_29[7];
  assign when_Fp16Ops_l253_9 = _zz_when_Fp16Ops_l234_29[6];
  assign when_Fp16Ops_l254_9 = _zz_when_Fp16Ops_l234_29[5];
  assign when_Fp16Ops_l255_9 = _zz_when_Fp16Ops_l234_29[4];
  assign when_Fp16Ops_l256_9 = _zz_when_Fp16Ops_l234_29[3];
  assign when_Fp16Ops_l257_9 = _zz_when_Fp16Ops_l234_29[2];
  assign when_Fp16Ops_l258_9 = _zz_when_Fp16Ops_l234_29[1];
  always @(*) begin
    case(switch_Fp16Ops_l274_9)
      4'b1101 : begin
        _zz_when_Fp16Ops_l300_18 = (_zz_when_Fp16Ops_l234_29 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l300_18 = _zz_when_Fp16Ops_l234_29;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l300_18 = (_zz_when_Fp16Ops_l234_29 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l300_18 = (_zz_when_Fp16Ops_l234_29 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l300_18 = (_zz_when_Fp16Ops_l234_29 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l300_18 = (_zz_when_Fp16Ops_l234_29 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l300_18 = (_zz_when_Fp16Ops_l234_29 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l300_18 = (_zz_when_Fp16Ops_l234_29 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l300_18 = (_zz_when_Fp16Ops_l234_29 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l300_18 = (_zz_when_Fp16Ops_l234_29 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l300_18 = (_zz_when_Fp16Ops_l234_29 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l300_18 = (_zz_when_Fp16Ops_l234_29 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l300_18 = (_zz_when_Fp16Ops_l234_29 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l300_18 = (_zz_when_Fp16Ops_l234_29 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l300_19 = (_zz__zz_when_Fp16Ops_l300_19 + _zz__zz_when_Fp16Ops_l300_19_2);
  assign when_Fp16Ops_l300_9 = _zz_when_Fp16Ops_l300_19[10];
  assign _zz_when_Fp16Ops_l306_8 = ($signed(_zz__zz_when_Fp16Ops_l306_8_1) + $signed(_zz__zz_when_Fp16Ops_l306_8_7));
  always @(*) begin
    if(when_Fp16Ops_l300_9) begin
      _zz_prefixVals_3_1 = 10'h0;
    end else begin
      _zz_prefixVals_3_1 = _zz_when_Fp16Ops_l300_19[9 : 0];
    end
  end

  assign when_Fp16Ops_l306_9 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l306_8));
  assign when_Fp16Ops_l308_9 = ($signed(_zz_when_Fp16Ops_l306_8) <= $signed(8'h0));
  assign when_Fp16Ops_l174_9 = (when_Fp16Ops_l180_9 && when_Fp16Ops_l182_9);
  assign when_Fp16Ops_l184_9 = (when_Fp16Ops_l186_9 && when_Fp16Ops_l188_9);
  assign prefixVals_3 = (valid_3 ? _zz_prefixVals_3 : prefixVals_2);
  assign _zz_when_Fp16Ops_l186_9 = (((prefixVals_3[14 : 10] == 5'h0) && (prefixVals_3[9 : 0] != 10'h0)) ? {prefixVals_3[15],15'h0} : prefixVals_3);
  assign _zz_when_Fp16Ops_l188_9 = (((sumElems_4[14 : 10] == 5'h0) && (sumElems_4[9 : 0] != 10'h0)) ? {sumElems_4[15],15'h0} : sumElems_4);
  assign _zz_when_Fp16Ops_l175_20 = _zz_when_Fp16Ops_l186_9[15];
  assign _zz_when_Fp16Ops_l175_21 = _zz_when_Fp16Ops_l188_9[15];
  assign _zz_when_Fp16Ops_l215_39 = _zz_when_Fp16Ops_l186_9[14 : 10];
  assign _zz_when_Fp16Ops_l215_40 = _zz_when_Fp16Ops_l188_9[14 : 10];
  assign when_Fp16Ops_l186_10 = (_zz_when_Fp16Ops_l186_9[14 : 0] == 15'h0);
  assign when_Fp16Ops_l188_10 = (_zz_when_Fp16Ops_l188_9[14 : 0] == 15'h0);
  assign when_Fp16Ops_l180_10 = ((_zz_when_Fp16Ops_l186_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_9[9 : 0] == 10'h0));
  assign when_Fp16Ops_l182_10 = ((_zz_when_Fp16Ops_l188_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_9[9 : 0] == 10'h0));
  assign when_Fp16Ops_l172_10 = (((_zz_when_Fp16Ops_l186_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_9[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l188_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_9[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l172_10) begin
      _zz_prefixVals_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l174_10) begin
        if(when_Fp16Ops_l175_10) begin
          _zz_prefixVals_4 = 16'h7e00;
        end else begin
          _zz_prefixVals_4 = _zz_when_Fp16Ops_l186_9;
        end
      end else begin
        if(when_Fp16Ops_l180_10) begin
          _zz_prefixVals_4 = _zz_when_Fp16Ops_l186_9;
        end else begin
          if(when_Fp16Ops_l182_10) begin
            _zz_prefixVals_4 = _zz_when_Fp16Ops_l188_9;
          end else begin
            if(when_Fp16Ops_l184_10) begin
              _zz_prefixVals_4 = 16'h0;
            end else begin
              if(when_Fp16Ops_l186_10) begin
                _zz_prefixVals_4 = _zz_when_Fp16Ops_l188_9;
              end else begin
                if(when_Fp16Ops_l188_10) begin
                  _zz_prefixVals_4 = _zz_when_Fp16Ops_l186_9;
                end else begin
                  if(when_Fp16Ops_l234_10) begin
                    _zz_prefixVals_4 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l306_10) begin
                      _zz_prefixVals_4 = {{_zz_when_Fp16Ops_l226_42,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l308_10) begin
                        _zz_prefixVals_4 = {_zz_when_Fp16Ops_l226_42,15'h0};
                      end else begin
                        _zz_prefixVals_4 = {{_zz_when_Fp16Ops_l226_42,_zz__zz_prefixVals_4},_zz_prefixVals_4_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l175_10 = (_zz_when_Fp16Ops_l175_20 != _zz_when_Fp16Ops_l175_21);
  assign _zz_when_Fp16Ops_l226_39 = {1'b1,_zz_when_Fp16Ops_l186_9[9 : 0]};
  assign _zz_when_Fp16Ops_l226_40 = {1'b1,_zz_when_Fp16Ops_l188_9[9 : 0]};
  assign _zz_when_Fp16Ops_l226_41 = ((_zz_when_Fp16Ops_l215_39 < _zz_when_Fp16Ops_l215_40) || ((_zz_when_Fp16Ops_l215_40 == _zz_when_Fp16Ops_l215_39) && (_zz_when_Fp16Ops_l226_39 < _zz_when_Fp16Ops_l226_40)));
  assign _zz_when_Fp16Ops_l226_42 = (_zz_when_Fp16Ops_l226_41 ? _zz_when_Fp16Ops_l175_21 : _zz_when_Fp16Ops_l175_20);
  assign _zz_when_Fp16Ops_l215_41 = (_zz_when_Fp16Ops_l226_41 ? _zz_when_Fp16Ops_l215_40 : _zz_when_Fp16Ops_l215_39);
  assign _zz_when_Fp16Ops_l215_42 = (_zz_when_Fp16Ops_l215_41 - (_zz_when_Fp16Ops_l226_41 ? _zz_when_Fp16Ops_l215_39 : _zz_when_Fp16Ops_l215_40));
  assign _zz_when_Fp16Ops_l234_30 = {(_zz_when_Fp16Ops_l226_41 ? _zz_when_Fp16Ops_l226_40 : _zz_when_Fp16Ops_l226_39),2'b00};
  assign when_Fp16Ops_l215_10 = (5'h0d <= _zz_when_Fp16Ops_l215_42);
  always @(*) begin
    if(when_Fp16Ops_l215_10) begin
      _zz_when_Fp16Ops_l234_31 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l234_31 = ({(_zz_when_Fp16Ops_l226_41 ? _zz_when_Fp16Ops_l226_39 : _zz_when_Fp16Ops_l226_40),2'b00} >>> _zz_when_Fp16Ops_l215_42);
    end
  end

  assign when_Fp16Ops_l226_10 = (_zz_when_Fp16Ops_l226_42 != (_zz_when_Fp16Ops_l226_41 ? _zz_when_Fp16Ops_l175_20 : _zz_when_Fp16Ops_l175_21));
  always @(*) begin
    if(when_Fp16Ops_l226_10) begin
      _zz_when_Fp16Ops_l234_32 = (_zz__zz_when_Fp16Ops_l234_32 - _zz__zz_when_Fp16Ops_l234_32_1);
    end else begin
      _zz_when_Fp16Ops_l234_32 = (_zz__zz_when_Fp16Ops_l234_32_2 + _zz__zz_when_Fp16Ops_l234_32_3);
    end
  end

  assign when_Fp16Ops_l234_10 = (_zz_when_Fp16Ops_l234_32 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l274_10 = 4'b0000;
    if(when_Fp16Ops_l246_10) begin
      switch_Fp16Ops_l274_10 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l247_10) begin
        switch_Fp16Ops_l274_10 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l248_10) begin
          switch_Fp16Ops_l274_10 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l249_10) begin
            switch_Fp16Ops_l274_10 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l250_10) begin
              switch_Fp16Ops_l274_10 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l251_10) begin
                switch_Fp16Ops_l274_10 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l252_10) begin
                  switch_Fp16Ops_l274_10 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l253_10) begin
                    switch_Fp16Ops_l274_10 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l254_10) begin
                      switch_Fp16Ops_l274_10 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l255_10) begin
                        switch_Fp16Ops_l274_10 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l256_10) begin
                          switch_Fp16Ops_l274_10 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l257_10) begin
                            switch_Fp16Ops_l274_10 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l258_10) begin
                              switch_Fp16Ops_l274_10 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l274_10 = 4'b0000;
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l246_10 = _zz_when_Fp16Ops_l234_32[13];
  assign when_Fp16Ops_l247_10 = _zz_when_Fp16Ops_l234_32[12];
  assign when_Fp16Ops_l248_10 = _zz_when_Fp16Ops_l234_32[11];
  assign when_Fp16Ops_l249_10 = _zz_when_Fp16Ops_l234_32[10];
  assign when_Fp16Ops_l250_10 = _zz_when_Fp16Ops_l234_32[9];
  assign when_Fp16Ops_l251_10 = _zz_when_Fp16Ops_l234_32[8];
  assign when_Fp16Ops_l252_10 = _zz_when_Fp16Ops_l234_32[7];
  assign when_Fp16Ops_l253_10 = _zz_when_Fp16Ops_l234_32[6];
  assign when_Fp16Ops_l254_10 = _zz_when_Fp16Ops_l234_32[5];
  assign when_Fp16Ops_l255_10 = _zz_when_Fp16Ops_l234_32[4];
  assign when_Fp16Ops_l256_10 = _zz_when_Fp16Ops_l234_32[3];
  assign when_Fp16Ops_l257_10 = _zz_when_Fp16Ops_l234_32[2];
  assign when_Fp16Ops_l258_10 = _zz_when_Fp16Ops_l234_32[1];
  always @(*) begin
    case(switch_Fp16Ops_l274_10)
      4'b1101 : begin
        _zz_when_Fp16Ops_l300_20 = (_zz_when_Fp16Ops_l234_32 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l300_20 = _zz_when_Fp16Ops_l234_32;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l300_20 = (_zz_when_Fp16Ops_l234_32 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l300_20 = (_zz_when_Fp16Ops_l234_32 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l300_20 = (_zz_when_Fp16Ops_l234_32 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l300_20 = (_zz_when_Fp16Ops_l234_32 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l300_20 = (_zz_when_Fp16Ops_l234_32 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l300_20 = (_zz_when_Fp16Ops_l234_32 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l300_20 = (_zz_when_Fp16Ops_l234_32 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l300_20 = (_zz_when_Fp16Ops_l234_32 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l300_20 = (_zz_when_Fp16Ops_l234_32 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l300_20 = (_zz_when_Fp16Ops_l234_32 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l300_20 = (_zz_when_Fp16Ops_l234_32 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l300_20 = (_zz_when_Fp16Ops_l234_32 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l300_21 = (_zz__zz_when_Fp16Ops_l300_21 + _zz__zz_when_Fp16Ops_l300_21_2);
  assign when_Fp16Ops_l300_10 = _zz_when_Fp16Ops_l300_21[10];
  assign _zz_when_Fp16Ops_l306_9 = ($signed(_zz__zz_when_Fp16Ops_l306_9) + $signed(_zz__zz_when_Fp16Ops_l306_9_6));
  always @(*) begin
    if(when_Fp16Ops_l300_10) begin
      _zz_prefixVals_4_1 = 10'h0;
    end else begin
      _zz_prefixVals_4_1 = _zz_when_Fp16Ops_l300_21[9 : 0];
    end
  end

  assign when_Fp16Ops_l306_10 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l306_9));
  assign when_Fp16Ops_l308_10 = ($signed(_zz_when_Fp16Ops_l306_9) <= $signed(8'h0));
  assign when_Fp16Ops_l174_10 = (when_Fp16Ops_l180_10 && when_Fp16Ops_l182_10);
  assign when_Fp16Ops_l184_10 = (when_Fp16Ops_l186_10 && when_Fp16Ops_l188_10);
  assign prefixVals_4 = (valid_4 ? _zz_prefixVals_4 : prefixVals_3);
  assign _zz_when_Fp16Ops_l186_10 = (((prefixVals_4[14 : 10] == 5'h0) && (prefixVals_4[9 : 0] != 10'h0)) ? {prefixVals_4[15],15'h0} : prefixVals_4);
  assign _zz_when_Fp16Ops_l188_10 = (((sumElems_5[14 : 10] == 5'h0) && (sumElems_5[9 : 0] != 10'h0)) ? {sumElems_5[15],15'h0} : sumElems_5);
  assign _zz_when_Fp16Ops_l175_22 = _zz_when_Fp16Ops_l186_10[15];
  assign _zz_when_Fp16Ops_l175_23 = _zz_when_Fp16Ops_l188_10[15];
  assign _zz_when_Fp16Ops_l215_43 = _zz_when_Fp16Ops_l186_10[14 : 10];
  assign _zz_when_Fp16Ops_l215_44 = _zz_when_Fp16Ops_l188_10[14 : 10];
  assign when_Fp16Ops_l186_11 = (_zz_when_Fp16Ops_l186_10[14 : 0] == 15'h0);
  assign when_Fp16Ops_l188_11 = (_zz_when_Fp16Ops_l188_10[14 : 0] == 15'h0);
  assign when_Fp16Ops_l180_11 = ((_zz_when_Fp16Ops_l186_10[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_10[9 : 0] == 10'h0));
  assign when_Fp16Ops_l182_11 = ((_zz_when_Fp16Ops_l188_10[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_10[9 : 0] == 10'h0));
  assign when_Fp16Ops_l172_11 = (((_zz_when_Fp16Ops_l186_10[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_10[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l188_10[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_10[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l172_11) begin
      _zz_prefixVals_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l174_11) begin
        if(when_Fp16Ops_l175_11) begin
          _zz_prefixVals_5 = 16'h7e00;
        end else begin
          _zz_prefixVals_5 = _zz_when_Fp16Ops_l186_10;
        end
      end else begin
        if(when_Fp16Ops_l180_11) begin
          _zz_prefixVals_5 = _zz_when_Fp16Ops_l186_10;
        end else begin
          if(when_Fp16Ops_l182_11) begin
            _zz_prefixVals_5 = _zz_when_Fp16Ops_l188_10;
          end else begin
            if(when_Fp16Ops_l184_11) begin
              _zz_prefixVals_5 = 16'h0;
            end else begin
              if(when_Fp16Ops_l186_11) begin
                _zz_prefixVals_5 = _zz_when_Fp16Ops_l188_10;
              end else begin
                if(when_Fp16Ops_l188_11) begin
                  _zz_prefixVals_5 = _zz_when_Fp16Ops_l186_10;
                end else begin
                  if(when_Fp16Ops_l234_11) begin
                    _zz_prefixVals_5 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l306_11) begin
                      _zz_prefixVals_5 = {{_zz_when_Fp16Ops_l226_46,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l308_11) begin
                        _zz_prefixVals_5 = {_zz_when_Fp16Ops_l226_46,15'h0};
                      end else begin
                        _zz_prefixVals_5 = {{_zz_when_Fp16Ops_l226_46,_zz__zz_prefixVals_5},_zz_prefixVals_5_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l175_11 = (_zz_when_Fp16Ops_l175_22 != _zz_when_Fp16Ops_l175_23);
  assign _zz_when_Fp16Ops_l226_43 = {1'b1,_zz_when_Fp16Ops_l186_10[9 : 0]};
  assign _zz_when_Fp16Ops_l226_44 = {1'b1,_zz_when_Fp16Ops_l188_10[9 : 0]};
  assign _zz_when_Fp16Ops_l226_45 = ((_zz_when_Fp16Ops_l215_43 < _zz_when_Fp16Ops_l215_44) || ((_zz_when_Fp16Ops_l215_44 == _zz_when_Fp16Ops_l215_43) && (_zz_when_Fp16Ops_l226_43 < _zz_when_Fp16Ops_l226_44)));
  assign _zz_when_Fp16Ops_l226_46 = (_zz_when_Fp16Ops_l226_45 ? _zz_when_Fp16Ops_l175_23 : _zz_when_Fp16Ops_l175_22);
  assign _zz_when_Fp16Ops_l215_45 = (_zz_when_Fp16Ops_l226_45 ? _zz_when_Fp16Ops_l215_44 : _zz_when_Fp16Ops_l215_43);
  assign _zz_when_Fp16Ops_l215_46 = (_zz_when_Fp16Ops_l215_45 - (_zz_when_Fp16Ops_l226_45 ? _zz_when_Fp16Ops_l215_43 : _zz_when_Fp16Ops_l215_44));
  assign _zz_when_Fp16Ops_l234_33 = {(_zz_when_Fp16Ops_l226_45 ? _zz_when_Fp16Ops_l226_44 : _zz_when_Fp16Ops_l226_43),2'b00};
  assign when_Fp16Ops_l215_11 = (5'h0d <= _zz_when_Fp16Ops_l215_46);
  always @(*) begin
    if(when_Fp16Ops_l215_11) begin
      _zz_when_Fp16Ops_l234_34 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l234_34 = ({(_zz_when_Fp16Ops_l226_45 ? _zz_when_Fp16Ops_l226_43 : _zz_when_Fp16Ops_l226_44),2'b00} >>> _zz_when_Fp16Ops_l215_46);
    end
  end

  assign when_Fp16Ops_l226_11 = (_zz_when_Fp16Ops_l226_46 != (_zz_when_Fp16Ops_l226_45 ? _zz_when_Fp16Ops_l175_22 : _zz_when_Fp16Ops_l175_23));
  always @(*) begin
    if(when_Fp16Ops_l226_11) begin
      _zz_when_Fp16Ops_l234_35 = (_zz__zz_when_Fp16Ops_l234_35 - _zz__zz_when_Fp16Ops_l234_35_1);
    end else begin
      _zz_when_Fp16Ops_l234_35 = (_zz__zz_when_Fp16Ops_l234_35_2 + _zz__zz_when_Fp16Ops_l234_35_3);
    end
  end

  assign when_Fp16Ops_l234_11 = (_zz_when_Fp16Ops_l234_35 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l274_11 = 4'b0000;
    if(when_Fp16Ops_l246_11) begin
      switch_Fp16Ops_l274_11 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l247_11) begin
        switch_Fp16Ops_l274_11 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l248_11) begin
          switch_Fp16Ops_l274_11 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l249_11) begin
            switch_Fp16Ops_l274_11 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l250_11) begin
              switch_Fp16Ops_l274_11 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l251_11) begin
                switch_Fp16Ops_l274_11 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l252_11) begin
                  switch_Fp16Ops_l274_11 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l253_11) begin
                    switch_Fp16Ops_l274_11 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l254_11) begin
                      switch_Fp16Ops_l274_11 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l255_11) begin
                        switch_Fp16Ops_l274_11 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l256_11) begin
                          switch_Fp16Ops_l274_11 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l257_11) begin
                            switch_Fp16Ops_l274_11 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l258_11) begin
                              switch_Fp16Ops_l274_11 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l274_11 = 4'b0000;
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l246_11 = _zz_when_Fp16Ops_l234_35[13];
  assign when_Fp16Ops_l247_11 = _zz_when_Fp16Ops_l234_35[12];
  assign when_Fp16Ops_l248_11 = _zz_when_Fp16Ops_l234_35[11];
  assign when_Fp16Ops_l249_11 = _zz_when_Fp16Ops_l234_35[10];
  assign when_Fp16Ops_l250_11 = _zz_when_Fp16Ops_l234_35[9];
  assign when_Fp16Ops_l251_11 = _zz_when_Fp16Ops_l234_35[8];
  assign when_Fp16Ops_l252_11 = _zz_when_Fp16Ops_l234_35[7];
  assign when_Fp16Ops_l253_11 = _zz_when_Fp16Ops_l234_35[6];
  assign when_Fp16Ops_l254_11 = _zz_when_Fp16Ops_l234_35[5];
  assign when_Fp16Ops_l255_11 = _zz_when_Fp16Ops_l234_35[4];
  assign when_Fp16Ops_l256_11 = _zz_when_Fp16Ops_l234_35[3];
  assign when_Fp16Ops_l257_11 = _zz_when_Fp16Ops_l234_35[2];
  assign when_Fp16Ops_l258_11 = _zz_when_Fp16Ops_l234_35[1];
  always @(*) begin
    case(switch_Fp16Ops_l274_11)
      4'b1101 : begin
        _zz_when_Fp16Ops_l300_22 = (_zz_when_Fp16Ops_l234_35 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l300_22 = _zz_when_Fp16Ops_l234_35;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l300_22 = (_zz_when_Fp16Ops_l234_35 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l300_22 = (_zz_when_Fp16Ops_l234_35 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l300_22 = (_zz_when_Fp16Ops_l234_35 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l300_22 = (_zz_when_Fp16Ops_l234_35 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l300_22 = (_zz_when_Fp16Ops_l234_35 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l300_22 = (_zz_when_Fp16Ops_l234_35 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l300_22 = (_zz_when_Fp16Ops_l234_35 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l300_22 = (_zz_when_Fp16Ops_l234_35 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l300_22 = (_zz_when_Fp16Ops_l234_35 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l300_22 = (_zz_when_Fp16Ops_l234_35 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l300_22 = (_zz_when_Fp16Ops_l234_35 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l300_22 = (_zz_when_Fp16Ops_l234_35 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l300_23 = (_zz__zz_when_Fp16Ops_l300_23 + _zz__zz_when_Fp16Ops_l300_23_2);
  assign when_Fp16Ops_l300_11 = _zz_when_Fp16Ops_l300_23[10];
  assign _zz_when_Fp16Ops_l306_10 = ($signed(_zz__zz_when_Fp16Ops_l306_10) + $signed(_zz__zz_when_Fp16Ops_l306_10_6));
  always @(*) begin
    if(when_Fp16Ops_l300_11) begin
      _zz_prefixVals_5_1 = 10'h0;
    end else begin
      _zz_prefixVals_5_1 = _zz_when_Fp16Ops_l300_23[9 : 0];
    end
  end

  assign when_Fp16Ops_l306_11 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l306_10));
  assign when_Fp16Ops_l308_11 = ($signed(_zz_when_Fp16Ops_l306_10) <= $signed(8'h0));
  assign when_Fp16Ops_l174_11 = (when_Fp16Ops_l180_11 && when_Fp16Ops_l182_11);
  assign when_Fp16Ops_l184_11 = (when_Fp16Ops_l186_11 && when_Fp16Ops_l188_11);
  assign prefixVals_5 = (valid_5 ? _zz_prefixVals_5 : prefixVals_4);
  assign _zz_when_Fp16Ops_l186_11 = (((prefixVals_5[14 : 10] == 5'h0) && (prefixVals_5[9 : 0] != 10'h0)) ? {prefixVals_5[15],15'h0} : prefixVals_5);
  assign _zz_when_Fp16Ops_l188_11 = (((sumElems_6[14 : 10] == 5'h0) && (sumElems_6[9 : 0] != 10'h0)) ? {sumElems_6[15],15'h0} : sumElems_6);
  assign _zz_when_Fp16Ops_l175_24 = _zz_when_Fp16Ops_l186_11[15];
  assign _zz_when_Fp16Ops_l175_25 = _zz_when_Fp16Ops_l188_11[15];
  assign _zz_when_Fp16Ops_l215_47 = _zz_when_Fp16Ops_l186_11[14 : 10];
  assign _zz_when_Fp16Ops_l215_48 = _zz_when_Fp16Ops_l188_11[14 : 10];
  assign when_Fp16Ops_l186_12 = (_zz_when_Fp16Ops_l186_11[14 : 0] == 15'h0);
  assign when_Fp16Ops_l188_12 = (_zz_when_Fp16Ops_l188_11[14 : 0] == 15'h0);
  assign when_Fp16Ops_l180_12 = ((_zz_when_Fp16Ops_l186_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_11[9 : 0] == 10'h0));
  assign when_Fp16Ops_l182_12 = ((_zz_when_Fp16Ops_l188_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_11[9 : 0] == 10'h0));
  assign when_Fp16Ops_l172_12 = (((_zz_when_Fp16Ops_l186_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_11[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l188_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_11[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l172_12) begin
      _zz_prefixVals_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l174_12) begin
        if(when_Fp16Ops_l175_12) begin
          _zz_prefixVals_6 = 16'h7e00;
        end else begin
          _zz_prefixVals_6 = _zz_when_Fp16Ops_l186_11;
        end
      end else begin
        if(when_Fp16Ops_l180_12) begin
          _zz_prefixVals_6 = _zz_when_Fp16Ops_l186_11;
        end else begin
          if(when_Fp16Ops_l182_12) begin
            _zz_prefixVals_6 = _zz_when_Fp16Ops_l188_11;
          end else begin
            if(when_Fp16Ops_l184_12) begin
              _zz_prefixVals_6 = 16'h0;
            end else begin
              if(when_Fp16Ops_l186_12) begin
                _zz_prefixVals_6 = _zz_when_Fp16Ops_l188_11;
              end else begin
                if(when_Fp16Ops_l188_12) begin
                  _zz_prefixVals_6 = _zz_when_Fp16Ops_l186_11;
                end else begin
                  if(when_Fp16Ops_l234_12) begin
                    _zz_prefixVals_6 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l306_12) begin
                      _zz_prefixVals_6 = {{_zz_when_Fp16Ops_l226_50,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l308_12) begin
                        _zz_prefixVals_6 = {_zz_when_Fp16Ops_l226_50,15'h0};
                      end else begin
                        _zz_prefixVals_6 = {{_zz_when_Fp16Ops_l226_50,_zz__zz_prefixVals_6},_zz_prefixVals_6_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l175_12 = (_zz_when_Fp16Ops_l175_24 != _zz_when_Fp16Ops_l175_25);
  assign _zz_when_Fp16Ops_l226_47 = {1'b1,_zz_when_Fp16Ops_l186_11[9 : 0]};
  assign _zz_when_Fp16Ops_l226_48 = {1'b1,_zz_when_Fp16Ops_l188_11[9 : 0]};
  assign _zz_when_Fp16Ops_l226_49 = ((_zz_when_Fp16Ops_l215_47 < _zz_when_Fp16Ops_l215_48) || ((_zz_when_Fp16Ops_l215_48 == _zz_when_Fp16Ops_l215_47) && (_zz_when_Fp16Ops_l226_47 < _zz_when_Fp16Ops_l226_48)));
  assign _zz_when_Fp16Ops_l226_50 = (_zz_when_Fp16Ops_l226_49 ? _zz_when_Fp16Ops_l175_25 : _zz_when_Fp16Ops_l175_24);
  assign _zz_when_Fp16Ops_l215_49 = (_zz_when_Fp16Ops_l226_49 ? _zz_when_Fp16Ops_l215_48 : _zz_when_Fp16Ops_l215_47);
  assign _zz_when_Fp16Ops_l215_50 = (_zz_when_Fp16Ops_l215_49 - (_zz_when_Fp16Ops_l226_49 ? _zz_when_Fp16Ops_l215_47 : _zz_when_Fp16Ops_l215_48));
  assign _zz_when_Fp16Ops_l234_36 = {(_zz_when_Fp16Ops_l226_49 ? _zz_when_Fp16Ops_l226_48 : _zz_when_Fp16Ops_l226_47),2'b00};
  assign when_Fp16Ops_l215_12 = (5'h0d <= _zz_when_Fp16Ops_l215_50);
  always @(*) begin
    if(when_Fp16Ops_l215_12) begin
      _zz_when_Fp16Ops_l234_37 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l234_37 = ({(_zz_when_Fp16Ops_l226_49 ? _zz_when_Fp16Ops_l226_47 : _zz_when_Fp16Ops_l226_48),2'b00} >>> _zz_when_Fp16Ops_l215_50);
    end
  end

  assign when_Fp16Ops_l226_12 = (_zz_when_Fp16Ops_l226_50 != (_zz_when_Fp16Ops_l226_49 ? _zz_when_Fp16Ops_l175_24 : _zz_when_Fp16Ops_l175_25));
  always @(*) begin
    if(when_Fp16Ops_l226_12) begin
      _zz_when_Fp16Ops_l234_38 = (_zz__zz_when_Fp16Ops_l234_38 - _zz__zz_when_Fp16Ops_l234_38_1);
    end else begin
      _zz_when_Fp16Ops_l234_38 = (_zz__zz_when_Fp16Ops_l234_38_2 + _zz__zz_when_Fp16Ops_l234_38_3);
    end
  end

  assign when_Fp16Ops_l234_12 = (_zz_when_Fp16Ops_l234_38 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l274_12 = 4'b0000;
    if(when_Fp16Ops_l246_12) begin
      switch_Fp16Ops_l274_12 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l247_12) begin
        switch_Fp16Ops_l274_12 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l248_12) begin
          switch_Fp16Ops_l274_12 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l249_12) begin
            switch_Fp16Ops_l274_12 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l250_12) begin
              switch_Fp16Ops_l274_12 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l251_12) begin
                switch_Fp16Ops_l274_12 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l252_12) begin
                  switch_Fp16Ops_l274_12 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l253_12) begin
                    switch_Fp16Ops_l274_12 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l254_12) begin
                      switch_Fp16Ops_l274_12 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l255_12) begin
                        switch_Fp16Ops_l274_12 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l256_12) begin
                          switch_Fp16Ops_l274_12 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l257_12) begin
                            switch_Fp16Ops_l274_12 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l258_12) begin
                              switch_Fp16Ops_l274_12 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l274_12 = 4'b0000;
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l246_12 = _zz_when_Fp16Ops_l234_38[13];
  assign when_Fp16Ops_l247_12 = _zz_when_Fp16Ops_l234_38[12];
  assign when_Fp16Ops_l248_12 = _zz_when_Fp16Ops_l234_38[11];
  assign when_Fp16Ops_l249_12 = _zz_when_Fp16Ops_l234_38[10];
  assign when_Fp16Ops_l250_12 = _zz_when_Fp16Ops_l234_38[9];
  assign when_Fp16Ops_l251_12 = _zz_when_Fp16Ops_l234_38[8];
  assign when_Fp16Ops_l252_12 = _zz_when_Fp16Ops_l234_38[7];
  assign when_Fp16Ops_l253_12 = _zz_when_Fp16Ops_l234_38[6];
  assign when_Fp16Ops_l254_12 = _zz_when_Fp16Ops_l234_38[5];
  assign when_Fp16Ops_l255_12 = _zz_when_Fp16Ops_l234_38[4];
  assign when_Fp16Ops_l256_12 = _zz_when_Fp16Ops_l234_38[3];
  assign when_Fp16Ops_l257_12 = _zz_when_Fp16Ops_l234_38[2];
  assign when_Fp16Ops_l258_12 = _zz_when_Fp16Ops_l234_38[1];
  always @(*) begin
    case(switch_Fp16Ops_l274_12)
      4'b1101 : begin
        _zz_when_Fp16Ops_l300_24 = (_zz_when_Fp16Ops_l234_38 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l300_24 = _zz_when_Fp16Ops_l234_38;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l300_24 = (_zz_when_Fp16Ops_l234_38 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l300_24 = (_zz_when_Fp16Ops_l234_38 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l300_24 = (_zz_when_Fp16Ops_l234_38 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l300_24 = (_zz_when_Fp16Ops_l234_38 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l300_24 = (_zz_when_Fp16Ops_l234_38 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l300_24 = (_zz_when_Fp16Ops_l234_38 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l300_24 = (_zz_when_Fp16Ops_l234_38 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l300_24 = (_zz_when_Fp16Ops_l234_38 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l300_24 = (_zz_when_Fp16Ops_l234_38 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l300_24 = (_zz_when_Fp16Ops_l234_38 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l300_24 = (_zz_when_Fp16Ops_l234_38 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l300_24 = (_zz_when_Fp16Ops_l234_38 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l300_25 = (_zz__zz_when_Fp16Ops_l300_25 + _zz__zz_when_Fp16Ops_l300_25_2);
  assign when_Fp16Ops_l300_12 = _zz_when_Fp16Ops_l300_25[10];
  assign _zz_when_Fp16Ops_l306_11 = ($signed(_zz__zz_when_Fp16Ops_l306_11) + $signed(_zz__zz_when_Fp16Ops_l306_11_6));
  always @(*) begin
    if(when_Fp16Ops_l300_12) begin
      _zz_prefixVals_6_1 = 10'h0;
    end else begin
      _zz_prefixVals_6_1 = _zz_when_Fp16Ops_l300_25[9 : 0];
    end
  end

  assign when_Fp16Ops_l306_12 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l306_11));
  assign when_Fp16Ops_l308_12 = ($signed(_zz_when_Fp16Ops_l306_11) <= $signed(8'h0));
  assign when_Fp16Ops_l174_12 = (when_Fp16Ops_l180_12 && when_Fp16Ops_l182_12);
  assign when_Fp16Ops_l184_12 = (when_Fp16Ops_l186_12 && when_Fp16Ops_l188_12);
  assign prefixVals_6 = (valid_6 ? _zz_prefixVals_6 : prefixVals_5);
  assign _zz_when_Fp16Ops_l186_12 = (((prefixVals_6[14 : 10] == 5'h0) && (prefixVals_6[9 : 0] != 10'h0)) ? {prefixVals_6[15],15'h0} : prefixVals_6);
  assign _zz_when_Fp16Ops_l188_12 = (((sumElems_7[14 : 10] == 5'h0) && (sumElems_7[9 : 0] != 10'h0)) ? {sumElems_7[15],15'h0} : sumElems_7);
  assign _zz_when_Fp16Ops_l175_26 = _zz_when_Fp16Ops_l186_12[15];
  assign _zz_when_Fp16Ops_l175_27 = _zz_when_Fp16Ops_l188_12[15];
  assign _zz_when_Fp16Ops_l215_51 = _zz_when_Fp16Ops_l186_12[14 : 10];
  assign _zz_when_Fp16Ops_l215_52 = _zz_when_Fp16Ops_l188_12[14 : 10];
  assign when_Fp16Ops_l186_13 = (_zz_when_Fp16Ops_l186_12[14 : 0] == 15'h0);
  assign when_Fp16Ops_l188_13 = (_zz_when_Fp16Ops_l188_12[14 : 0] == 15'h0);
  assign when_Fp16Ops_l180_13 = ((_zz_when_Fp16Ops_l186_12[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_12[9 : 0] == 10'h0));
  assign when_Fp16Ops_l182_13 = ((_zz_when_Fp16Ops_l188_12[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_12[9 : 0] == 10'h0));
  assign when_Fp16Ops_l172_13 = (((_zz_when_Fp16Ops_l186_12[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_12[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l188_12[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_12[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l172_13) begin
      _zz_prefixVals_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l174_13) begin
        if(when_Fp16Ops_l175_13) begin
          _zz_prefixVals_7 = 16'h7e00;
        end else begin
          _zz_prefixVals_7 = _zz_when_Fp16Ops_l186_12;
        end
      end else begin
        if(when_Fp16Ops_l180_13) begin
          _zz_prefixVals_7 = _zz_when_Fp16Ops_l186_12;
        end else begin
          if(when_Fp16Ops_l182_13) begin
            _zz_prefixVals_7 = _zz_when_Fp16Ops_l188_12;
          end else begin
            if(when_Fp16Ops_l184_13) begin
              _zz_prefixVals_7 = 16'h0;
            end else begin
              if(when_Fp16Ops_l186_13) begin
                _zz_prefixVals_7 = _zz_when_Fp16Ops_l188_12;
              end else begin
                if(when_Fp16Ops_l188_13) begin
                  _zz_prefixVals_7 = _zz_when_Fp16Ops_l186_12;
                end else begin
                  if(when_Fp16Ops_l234_13) begin
                    _zz_prefixVals_7 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l306_13) begin
                      _zz_prefixVals_7 = {{_zz_when_Fp16Ops_l226_54,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l308_13) begin
                        _zz_prefixVals_7 = {_zz_when_Fp16Ops_l226_54,15'h0};
                      end else begin
                        _zz_prefixVals_7 = {{_zz_when_Fp16Ops_l226_54,_zz__zz_prefixVals_7},_zz_prefixVals_7_1};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l175_13 = (_zz_when_Fp16Ops_l175_26 != _zz_when_Fp16Ops_l175_27);
  assign _zz_when_Fp16Ops_l226_51 = {1'b1,_zz_when_Fp16Ops_l186_12[9 : 0]};
  assign _zz_when_Fp16Ops_l226_52 = {1'b1,_zz_when_Fp16Ops_l188_12[9 : 0]};
  assign _zz_when_Fp16Ops_l226_53 = ((_zz_when_Fp16Ops_l215_51 < _zz_when_Fp16Ops_l215_52) || ((_zz_when_Fp16Ops_l215_52 == _zz_when_Fp16Ops_l215_51) && (_zz_when_Fp16Ops_l226_51 < _zz_when_Fp16Ops_l226_52)));
  assign _zz_when_Fp16Ops_l226_54 = (_zz_when_Fp16Ops_l226_53 ? _zz_when_Fp16Ops_l175_27 : _zz_when_Fp16Ops_l175_26);
  assign _zz_when_Fp16Ops_l215_53 = (_zz_when_Fp16Ops_l226_53 ? _zz_when_Fp16Ops_l215_52 : _zz_when_Fp16Ops_l215_51);
  assign _zz_when_Fp16Ops_l215_54 = (_zz_when_Fp16Ops_l215_53 - (_zz_when_Fp16Ops_l226_53 ? _zz_when_Fp16Ops_l215_51 : _zz_when_Fp16Ops_l215_52));
  assign _zz_when_Fp16Ops_l234_39 = {(_zz_when_Fp16Ops_l226_53 ? _zz_when_Fp16Ops_l226_52 : _zz_when_Fp16Ops_l226_51),2'b00};
  assign when_Fp16Ops_l215_13 = (5'h0d <= _zz_when_Fp16Ops_l215_54);
  always @(*) begin
    if(when_Fp16Ops_l215_13) begin
      _zz_when_Fp16Ops_l234_40 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l234_40 = ({(_zz_when_Fp16Ops_l226_53 ? _zz_when_Fp16Ops_l226_51 : _zz_when_Fp16Ops_l226_52),2'b00} >>> _zz_when_Fp16Ops_l215_54);
    end
  end

  assign when_Fp16Ops_l226_13 = (_zz_when_Fp16Ops_l226_54 != (_zz_when_Fp16Ops_l226_53 ? _zz_when_Fp16Ops_l175_26 : _zz_when_Fp16Ops_l175_27));
  always @(*) begin
    if(when_Fp16Ops_l226_13) begin
      _zz_when_Fp16Ops_l234_41 = (_zz__zz_when_Fp16Ops_l234_41 - _zz__zz_when_Fp16Ops_l234_41_1);
    end else begin
      _zz_when_Fp16Ops_l234_41 = (_zz__zz_when_Fp16Ops_l234_41_2 + _zz__zz_when_Fp16Ops_l234_41_3);
    end
  end

  assign when_Fp16Ops_l234_13 = (_zz_when_Fp16Ops_l234_41 == 14'h0);
  always @(*) begin
    switch_Fp16Ops_l274_13 = 4'b0000;
    if(when_Fp16Ops_l246_13) begin
      switch_Fp16Ops_l274_13 = 4'b1101;
    end else begin
      if(when_Fp16Ops_l247_13) begin
        switch_Fp16Ops_l274_13 = 4'b1100;
      end else begin
        if(when_Fp16Ops_l248_13) begin
          switch_Fp16Ops_l274_13 = 4'b1011;
        end else begin
          if(when_Fp16Ops_l249_13) begin
            switch_Fp16Ops_l274_13 = 4'b1010;
          end else begin
            if(when_Fp16Ops_l250_13) begin
              switch_Fp16Ops_l274_13 = 4'b1001;
            end else begin
              if(when_Fp16Ops_l251_13) begin
                switch_Fp16Ops_l274_13 = 4'b1000;
              end else begin
                if(when_Fp16Ops_l252_13) begin
                  switch_Fp16Ops_l274_13 = 4'b0111;
                end else begin
                  if(when_Fp16Ops_l253_13) begin
                    switch_Fp16Ops_l274_13 = 4'b0110;
                  end else begin
                    if(when_Fp16Ops_l254_13) begin
                      switch_Fp16Ops_l274_13 = 4'b0101;
                    end else begin
                      if(when_Fp16Ops_l255_13) begin
                        switch_Fp16Ops_l274_13 = 4'b0100;
                      end else begin
                        if(when_Fp16Ops_l256_13) begin
                          switch_Fp16Ops_l274_13 = 4'b0011;
                        end else begin
                          if(when_Fp16Ops_l257_13) begin
                            switch_Fp16Ops_l274_13 = 4'b0010;
                          end else begin
                            if(when_Fp16Ops_l258_13) begin
                              switch_Fp16Ops_l274_13 = 4'b0001;
                            end else begin
                              switch_Fp16Ops_l274_13 = 4'b0000;
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l246_13 = _zz_when_Fp16Ops_l234_41[13];
  assign when_Fp16Ops_l247_13 = _zz_when_Fp16Ops_l234_41[12];
  assign when_Fp16Ops_l248_13 = _zz_when_Fp16Ops_l234_41[11];
  assign when_Fp16Ops_l249_13 = _zz_when_Fp16Ops_l234_41[10];
  assign when_Fp16Ops_l250_13 = _zz_when_Fp16Ops_l234_41[9];
  assign when_Fp16Ops_l251_13 = _zz_when_Fp16Ops_l234_41[8];
  assign when_Fp16Ops_l252_13 = _zz_when_Fp16Ops_l234_41[7];
  assign when_Fp16Ops_l253_13 = _zz_when_Fp16Ops_l234_41[6];
  assign when_Fp16Ops_l254_13 = _zz_when_Fp16Ops_l234_41[5];
  assign when_Fp16Ops_l255_13 = _zz_when_Fp16Ops_l234_41[4];
  assign when_Fp16Ops_l256_13 = _zz_when_Fp16Ops_l234_41[3];
  assign when_Fp16Ops_l257_13 = _zz_when_Fp16Ops_l234_41[2];
  assign when_Fp16Ops_l258_13 = _zz_when_Fp16Ops_l234_41[1];
  always @(*) begin
    case(switch_Fp16Ops_l274_13)
      4'b1101 : begin
        _zz_when_Fp16Ops_l300_26 = (_zz_when_Fp16Ops_l234_41 >>> 1);
      end
      4'b1100 : begin
        _zz_when_Fp16Ops_l300_26 = _zz_when_Fp16Ops_l234_41;
      end
      4'b1011 : begin
        _zz_when_Fp16Ops_l300_26 = (_zz_when_Fp16Ops_l234_41 <<< 1);
      end
      4'b1010 : begin
        _zz_when_Fp16Ops_l300_26 = (_zz_when_Fp16Ops_l234_41 <<< 2);
      end
      4'b1001 : begin
        _zz_when_Fp16Ops_l300_26 = (_zz_when_Fp16Ops_l234_41 <<< 3);
      end
      4'b1000 : begin
        _zz_when_Fp16Ops_l300_26 = (_zz_when_Fp16Ops_l234_41 <<< 4);
      end
      4'b0111 : begin
        _zz_when_Fp16Ops_l300_26 = (_zz_when_Fp16Ops_l234_41 <<< 5);
      end
      4'b0110 : begin
        _zz_when_Fp16Ops_l300_26 = (_zz_when_Fp16Ops_l234_41 <<< 6);
      end
      4'b0101 : begin
        _zz_when_Fp16Ops_l300_26 = (_zz_when_Fp16Ops_l234_41 <<< 7);
      end
      4'b0100 : begin
        _zz_when_Fp16Ops_l300_26 = (_zz_when_Fp16Ops_l234_41 <<< 8);
      end
      4'b0011 : begin
        _zz_when_Fp16Ops_l300_26 = (_zz_when_Fp16Ops_l234_41 <<< 9);
      end
      4'b0010 : begin
        _zz_when_Fp16Ops_l300_26 = (_zz_when_Fp16Ops_l234_41 <<< 10);
      end
      4'b0001 : begin
        _zz_when_Fp16Ops_l300_26 = (_zz_when_Fp16Ops_l234_41 <<< 11);
      end
      default : begin
        _zz_when_Fp16Ops_l300_26 = (_zz_when_Fp16Ops_l234_41 <<< 12);
      end
    endcase
  end

  assign _zz_when_Fp16Ops_l300_27 = (_zz__zz_when_Fp16Ops_l300_27 + _zz__zz_when_Fp16Ops_l300_27_2);
  assign when_Fp16Ops_l300_13 = _zz_when_Fp16Ops_l300_27[10];
  assign _zz_when_Fp16Ops_l306_12 = ($signed(_zz__zz_when_Fp16Ops_l306_12) + $signed(_zz__zz_when_Fp16Ops_l306_12_6));
  always @(*) begin
    if(when_Fp16Ops_l300_13) begin
      _zz_prefixVals_7_1 = 10'h0;
    end else begin
      _zz_prefixVals_7_1 = _zz_when_Fp16Ops_l300_27[9 : 0];
    end
  end

  assign when_Fp16Ops_l306_13 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l306_12));
  assign when_Fp16Ops_l308_13 = ($signed(_zz_when_Fp16Ops_l306_12) <= $signed(8'h0));
  assign when_Fp16Ops_l174_13 = (when_Fp16Ops_l180_13 && when_Fp16Ops_l182_13);
  assign when_Fp16Ops_l184_13 = (when_Fp16Ops_l186_13 && when_Fp16Ops_l188_13);
  assign prefixVals_7 = (valid_7 ? _zz_prefixVals_7 : prefixVals_6);
  always @(*) begin
    prefixOut[15 : 0] = prefixVals_0;
    prefixOut[31 : 16] = prefixVals_1;
    prefixOut[47 : 32] = prefixVals_2;
    prefixOut[63 : 48] = prefixVals_3;
    prefixOut[79 : 64] = prefixVals_4;
    prefixOut[95 : 80] = prefixVals_5;
    prefixOut[111 : 96] = prefixVals_6;
    prefixOut[127 : 112] = prefixVals_7;
  end

  always @(*) begin
    resultVal = 16'h0;
    case(io_op)
      3'b000 : begin
        resultVal = sumResult;
      end
      3'b001 : begin
        resultVal = maxValFinal;
      end
      3'b010 : begin
        resultVal = minValFinal;
      end
      3'b011 : begin
        resultVal = maxValFinal;
      end
      3'b100 : begin
        resultVal = minValFinal;
      end
      3'b101 : begin
        resultVal = 16'h0;
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    resultIdx = 3'b000;
    case(io_op)
      3'b000 : begin
        resultIdx = 3'b000;
      end
      3'b001 : begin
        resultIdx = 3'b000;
      end
      3'b010 : begin
        resultIdx = 3'b000;
      end
      3'b011 : begin
        resultIdx = maxIdxFinal;
      end
      3'b100 : begin
        resultIdx = minIdxFinal;
      end
      3'b101 : begin
        resultIdx = 3'b000;
      end
      default : begin
      end
    endcase
  end

  assign io_done = doneReg;
  assign io_result = resultReg;
  assign io_prefix_out = prefixOutReg;
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      doneReg <= 1'b0;
      resultReg <= 32'h0;
      prefixOutReg <= 128'h0;
    end else begin
      doneReg <= io_start;
      if(io_start) begin
        resultReg <= {_zz_resultReg,resultVal};
        prefixOutReg <= prefixOut;
      end
    end
  end


endmodule
