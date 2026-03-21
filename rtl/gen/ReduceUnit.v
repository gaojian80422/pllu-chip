// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : ReduceUnit
// Git hash  : 49e8476998eea0952f38646c8e495672a7c8cbe5

`timescale 1ns/1ps

module ReduceUnit (
  input  wire          io_start,
  input  wire [2:0]    io_op,
  input  wire [3:0]    io_length,
  input  wire [127:0]  io_in_data,
  output wire          io_done,
  output wire [31:0]   io_result,
  output wire [127:0]  io_prefix_out
);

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
  wire       [4:0]    _zz__zz_sumL0_0;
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
  wire       [4:0]    _zz__zz_sumL0_1;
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
  wire       [4:0]    _zz__zz_sumL0_2;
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
  wire       [4:0]    _zz__zz_sumL0_3;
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
  wire       [4:0]    _zz__zz_sumL1_0;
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
  wire       [4:0]    _zz__zz_sumL1_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_20;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_20_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_20_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_20_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_13_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_13_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_13_3;
  wire       [7:0]    _zz__zz_sumResult_2;
  wire       [7:0]    _zz__zz_sumResult_2_1;
  wire       [7:0]    _zz__zz_sumResult_2_2;
  wire       [7:0]    _zz__zz_sumResult_2_3;
  wire       [7:0]    _zz__zz_sumResult_2_4;
  wire       [7:0]    _zz__zz_sumResult_2_5;
  wire       [7:0]    _zz__zz_sumResult_2_6;
  wire       [7:0]    _zz__zz_sumResult_2_7;
  wire       [0:0]    _zz__zz_sumResult_2_8;
  wire       [4:0]    _zz_sumResult_4;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_23;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_23_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_23_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_23_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_15;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_15_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_15_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_15_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_6_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_6_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_6_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_6_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_6_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_6_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_6_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_6_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l294_6_9;
  wire       [4:0]    _zz__zz_prefixVals_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_26;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_26_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_26_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_26_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_17;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_17_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_17_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_17_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_7_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_7_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_7_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_7_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_7_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_7_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_7_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_7_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l294_7_9;
  wire       [4:0]    _zz__zz_prefixVals_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_29;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_29_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_29_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_29_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_19;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_19_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_19_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_19_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_8_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_8_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_8_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_8_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_8_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_8_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_8_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_8_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l294_8_9;
  wire       [4:0]    _zz__zz_prefixVals_3;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_32;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_32_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_32_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_32_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_21;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_21_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_21_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_21_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_9_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_9_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_9_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_9_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_9_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_9_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_9_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l294_9_8;
  wire       [4:0]    _zz__zz_prefixVals_4;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_35;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_35_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_35_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_35_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_23;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_23_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_23_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_23_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_10_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_10_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_10_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_10_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_10_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_10_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_10_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l294_10_8;
  wire       [4:0]    _zz__zz_prefixVals_5;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_38;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_38_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_38_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_38_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_25;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_25_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_25_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_25_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_11;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_11_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_11_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_11_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_11_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_11_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_11_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_11_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l294_11_8;
  wire       [4:0]    _zz__zz_prefixVals_6;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_41;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_41_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_41_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_41_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_27;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_27_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_27_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_27_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_12_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_12_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_12_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_12_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_12_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_12_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_12_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l294_12_8;
  wire       [4:0]    _zz__zz_prefixVals_7;
  wire       [15:0]   _zz_io_result;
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
  reg        [15:0]   _zz_sumL0_0;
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
  reg        [9:0]    _zz_sumL0_0_1;
  wire                when_Fp16Ops_l294;
  wire                when_Fp16Ops_l296;
  wire                when_Fp16Ops_l162;
  wire                when_Fp16Ops_l172;
  reg        [15:0]   _zz_sumL0_1;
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
  reg        [9:0]    _zz_sumL0_1_1;
  wire                when_Fp16Ops_l294_1;
  wire                when_Fp16Ops_l296_1;
  wire                when_Fp16Ops_l162_1;
  wire                when_Fp16Ops_l172_1;
  reg        [15:0]   _zz_sumL0_2;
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
  reg        [9:0]    _zz_sumL0_2_1;
  wire                when_Fp16Ops_l294_2;
  wire                when_Fp16Ops_l296_2;
  wire                when_Fp16Ops_l162_2;
  wire                when_Fp16Ops_l172_2;
  reg        [15:0]   _zz_sumL0_3;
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
  reg        [9:0]    _zz_sumL0_3_1;
  wire                when_Fp16Ops_l294_3;
  wire                when_Fp16Ops_l296_3;
  wire                when_Fp16Ops_l162_3;
  wire                when_Fp16Ops_l172_3;
  wire       [15:0]   sumL1_0;
  wire       [15:0]   sumL1_1;
  reg        [15:0]   _zz_sumL1_0;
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
  reg        [9:0]    _zz_sumL1_0_1;
  wire                when_Fp16Ops_l294_4;
  wire                when_Fp16Ops_l296_4;
  wire                when_Fp16Ops_l162_4;
  wire                when_Fp16Ops_l172_4;
  reg        [15:0]   _zz_sumL1_1;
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
  reg        [9:0]    _zz_sumL1_1_1;
  wire                when_Fp16Ops_l294_5;
  wire                when_Fp16Ops_l296_5;
  wire                when_Fp16Ops_l162_5;
  wire                when_Fp16Ops_l172_5;
  reg        [15:0]   sumResult;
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
  wire                _zz_sumResult;
  wire       [4:0]    _zz_sumResult_1;
  wire       [4:0]    _zz_when_Fp16Ops_l203_26;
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
  wire       [7:0]    _zz_sumResult_2;
  reg        [9:0]    _zz_sumResult_3;
  wire                when_Fp16Ops_l294_6;
  wire                when_Fp16Ops_l296_6;
  wire                when_Fp16Ops_l162_6;
  wire                when_Fp16Ops_l172_6;
  wire       [15:0]   prefixVals_0;
  wire       [15:0]   prefixVals_1;
  wire       [15:0]   prefixVals_2;
  wire       [15:0]   prefixVals_3;
  wire       [15:0]   prefixVals_4;
  wire       [15:0]   prefixVals_5;
  wire       [15:0]   prefixVals_6;
  wire       [15:0]   prefixVals_7;
  reg        [15:0]   _zz_prefixVals_1;
  wire                _zz_when_Fp16Ops_l163_14;
  wire                _zz_when_Fp16Ops_l163_15;
  wire       [4:0]    _zz_when_Fp16Ops_l203_27;
  wire       [4:0]    _zz_when_Fp16Ops_l203_28;
  wire                when_Fp16Ops_l174_7;
  wire                when_Fp16Ops_l176_7;
  wire                when_Fp16Ops_l168_7;
  wire                when_Fp16Ops_l170_7;
  wire                when_Fp16Ops_l160_7;
  wire                when_Fp16Ops_l163_7;
  wire       [10:0]   _zz_when_Fp16Ops_l214_27;
  wire       [10:0]   _zz_when_Fp16Ops_l214_28;
  wire                _zz_when_Fp16Ops_l214_29;
  wire                _zz_when_Fp16Ops_l214_30;
  wire       [4:0]    _zz_when_Fp16Ops_l203_29;
  wire       [4:0]    _zz_when_Fp16Ops_l203_30;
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
  wire       [7:0]    _zz_when_Fp16Ops_l294_6;
  reg        [9:0]    _zz_prefixVals_1_1;
  wire                when_Fp16Ops_l294_7;
  wire                when_Fp16Ops_l296_7;
  wire                when_Fp16Ops_l162_7;
  wire                when_Fp16Ops_l172_7;
  reg        [15:0]   _zz_prefixVals_2;
  wire                _zz_when_Fp16Ops_l163_16;
  wire                _zz_when_Fp16Ops_l163_17;
  wire       [4:0]    _zz_when_Fp16Ops_l203_31;
  wire       [4:0]    _zz_when_Fp16Ops_l203_32;
  wire                when_Fp16Ops_l174_8;
  wire                when_Fp16Ops_l176_8;
  wire                when_Fp16Ops_l168_8;
  wire                when_Fp16Ops_l170_8;
  wire                when_Fp16Ops_l160_8;
  wire                when_Fp16Ops_l163_8;
  wire       [10:0]   _zz_when_Fp16Ops_l214_31;
  wire       [10:0]   _zz_when_Fp16Ops_l214_32;
  wire                _zz_when_Fp16Ops_l214_33;
  wire                _zz_when_Fp16Ops_l214_34;
  wire       [4:0]    _zz_when_Fp16Ops_l203_33;
  wire       [4:0]    _zz_when_Fp16Ops_l203_34;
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
  wire       [7:0]    _zz_when_Fp16Ops_l294_7;
  reg        [9:0]    _zz_prefixVals_2_1;
  wire                when_Fp16Ops_l294_8;
  wire                when_Fp16Ops_l296_8;
  wire                when_Fp16Ops_l162_8;
  wire                when_Fp16Ops_l172_8;
  reg        [15:0]   _zz_prefixVals_3;
  wire                _zz_when_Fp16Ops_l163_18;
  wire                _zz_when_Fp16Ops_l163_19;
  wire       [4:0]    _zz_when_Fp16Ops_l203_35;
  wire       [4:0]    _zz_when_Fp16Ops_l203_36;
  wire                when_Fp16Ops_l174_9;
  wire                when_Fp16Ops_l176_9;
  wire                when_Fp16Ops_l168_9;
  wire                when_Fp16Ops_l170_9;
  wire                when_Fp16Ops_l160_9;
  wire                when_Fp16Ops_l163_9;
  wire       [10:0]   _zz_when_Fp16Ops_l214_35;
  wire       [10:0]   _zz_when_Fp16Ops_l214_36;
  wire                _zz_when_Fp16Ops_l214_37;
  wire                _zz_when_Fp16Ops_l214_38;
  wire       [4:0]    _zz_when_Fp16Ops_l203_37;
  wire       [4:0]    _zz_when_Fp16Ops_l203_38;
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
  wire       [7:0]    _zz_when_Fp16Ops_l294_8;
  reg        [9:0]    _zz_prefixVals_3_1;
  wire                when_Fp16Ops_l294_9;
  wire                when_Fp16Ops_l296_9;
  wire                when_Fp16Ops_l162_9;
  wire                when_Fp16Ops_l172_9;
  reg        [15:0]   _zz_prefixVals_4;
  wire                _zz_when_Fp16Ops_l163_20;
  wire                _zz_when_Fp16Ops_l163_21;
  wire       [4:0]    _zz_when_Fp16Ops_l203_39;
  wire       [4:0]    _zz_when_Fp16Ops_l203_40;
  wire                when_Fp16Ops_l174_10;
  wire                when_Fp16Ops_l176_10;
  wire                when_Fp16Ops_l168_10;
  wire                when_Fp16Ops_l170_10;
  wire                when_Fp16Ops_l160_10;
  wire                when_Fp16Ops_l163_10;
  wire       [10:0]   _zz_when_Fp16Ops_l214_39;
  wire       [10:0]   _zz_when_Fp16Ops_l214_40;
  wire                _zz_when_Fp16Ops_l214_41;
  wire                _zz_when_Fp16Ops_l214_42;
  wire       [4:0]    _zz_when_Fp16Ops_l203_41;
  wire       [4:0]    _zz_when_Fp16Ops_l203_42;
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
  wire       [7:0]    _zz_when_Fp16Ops_l294_9;
  reg        [9:0]    _zz_prefixVals_4_1;
  wire                when_Fp16Ops_l294_10;
  wire                when_Fp16Ops_l296_10;
  wire                when_Fp16Ops_l162_10;
  wire                when_Fp16Ops_l172_10;
  reg        [15:0]   _zz_prefixVals_5;
  wire                _zz_when_Fp16Ops_l163_22;
  wire                _zz_when_Fp16Ops_l163_23;
  wire       [4:0]    _zz_when_Fp16Ops_l203_43;
  wire       [4:0]    _zz_when_Fp16Ops_l203_44;
  wire                when_Fp16Ops_l174_11;
  wire                when_Fp16Ops_l176_11;
  wire                when_Fp16Ops_l168_11;
  wire                when_Fp16Ops_l170_11;
  wire                when_Fp16Ops_l160_11;
  wire                when_Fp16Ops_l163_11;
  wire       [10:0]   _zz_when_Fp16Ops_l214_43;
  wire       [10:0]   _zz_when_Fp16Ops_l214_44;
  wire                _zz_when_Fp16Ops_l214_45;
  wire                _zz_when_Fp16Ops_l214_46;
  wire       [4:0]    _zz_when_Fp16Ops_l203_45;
  wire       [4:0]    _zz_when_Fp16Ops_l203_46;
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
  wire       [7:0]    _zz_when_Fp16Ops_l294_10;
  reg        [9:0]    _zz_prefixVals_5_1;
  wire                when_Fp16Ops_l294_11;
  wire                when_Fp16Ops_l296_11;
  wire                when_Fp16Ops_l162_11;
  wire                when_Fp16Ops_l172_11;
  reg        [15:0]   _zz_prefixVals_6;
  wire                _zz_when_Fp16Ops_l163_24;
  wire                _zz_when_Fp16Ops_l163_25;
  wire       [4:0]    _zz_when_Fp16Ops_l203_47;
  wire       [4:0]    _zz_when_Fp16Ops_l203_48;
  wire                when_Fp16Ops_l174_12;
  wire                when_Fp16Ops_l176_12;
  wire                when_Fp16Ops_l168_12;
  wire                when_Fp16Ops_l170_12;
  wire                when_Fp16Ops_l160_12;
  wire                when_Fp16Ops_l163_12;
  wire       [10:0]   _zz_when_Fp16Ops_l214_47;
  wire       [10:0]   _zz_when_Fp16Ops_l214_48;
  wire                _zz_when_Fp16Ops_l214_49;
  wire                _zz_when_Fp16Ops_l214_50;
  wire       [4:0]    _zz_when_Fp16Ops_l203_49;
  wire       [4:0]    _zz_when_Fp16Ops_l203_50;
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
  wire       [7:0]    _zz_when_Fp16Ops_l294_11;
  reg        [9:0]    _zz_prefixVals_6_1;
  wire                when_Fp16Ops_l294_12;
  wire                when_Fp16Ops_l296_12;
  wire                when_Fp16Ops_l162_12;
  wire                when_Fp16Ops_l172_12;
  reg        [15:0]   _zz_prefixVals_7;
  wire                _zz_when_Fp16Ops_l163_26;
  wire                _zz_when_Fp16Ops_l163_27;
  wire       [4:0]    _zz_when_Fp16Ops_l203_51;
  wire       [4:0]    _zz_when_Fp16Ops_l203_52;
  wire                when_Fp16Ops_l174_13;
  wire                when_Fp16Ops_l176_13;
  wire                when_Fp16Ops_l168_13;
  wire                when_Fp16Ops_l170_13;
  wire                when_Fp16Ops_l160_13;
  wire                when_Fp16Ops_l163_13;
  wire       [10:0]   _zz_when_Fp16Ops_l214_51;
  wire       [10:0]   _zz_when_Fp16Ops_l214_52;
  wire                _zz_when_Fp16Ops_l214_53;
  wire                _zz_when_Fp16Ops_l214_54;
  wire       [4:0]    _zz_when_Fp16Ops_l203_53;
  wire       [4:0]    _zz_when_Fp16Ops_l203_54;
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
  wire       [7:0]    _zz_when_Fp16Ops_l294_12;
  reg        [9:0]    _zz_prefixVals_7_1;
  wire                when_Fp16Ops_l294_13;
  wire                when_Fp16Ops_l296_13;
  wire                when_Fp16Ops_l162_13;
  wire                when_Fp16Ops_l172_13;
  reg        [127:0]  prefixOut;
  reg        [15:0]   resultVal;
  reg        [2:0]    resultIdx;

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
  assign _zz__zz_sumL0_0 = _zz_when_Fp16Ops_l294[4 : 0];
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
  assign _zz__zz_sumL0_1 = _zz_when_Fp16Ops_l294_1[4 : 0];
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
  assign _zz__zz_sumL0_2 = _zz_when_Fp16Ops_l294_2[4 : 0];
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
  assign _zz__zz_sumL0_3 = _zz_when_Fp16Ops_l294_3[4 : 0];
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
  assign _zz__zz_sumL1_0 = _zz_when_Fp16Ops_l294_4[4 : 0];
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
  assign _zz__zz_sumL1_1 = _zz_when_Fp16Ops_l294_5[4 : 0];
  assign _zz__zz_when_Fp16Ops_l222_20 = {1'd0, _zz_when_Fp16Ops_l222_18};
  assign _zz__zz_when_Fp16Ops_l222_20_1 = {1'd0, _zz_when_Fp16Ops_l222_19};
  assign _zz__zz_when_Fp16Ops_l222_20_2 = {1'd0, _zz_when_Fp16Ops_l222_18};
  assign _zz__zz_when_Fp16Ops_l222_20_3 = {1'd0, _zz_when_Fp16Ops_l222_19};
  assign _zz__zz_when_Fp16Ops_l288_13_1 = _zz_when_Fp16Ops_l288_12[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_13 = {1'd0, _zz__zz_when_Fp16Ops_l288_13_1};
  assign _zz__zz_when_Fp16Ops_l288_13_3 = _zz_when_Fp16Ops_l288_12[1];
  assign _zz__zz_when_Fp16Ops_l288_13_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_13_3};
  assign _zz__zz_sumResult_2 = ($signed(_zz__zz_sumResult_2_1) - $signed(8'h0c));
  assign _zz__zz_sumResult_2_1 = ($signed(_zz__zz_sumResult_2_2) + $signed(_zz__zz_sumResult_2_4));
  assign _zz__zz_sumResult_2_2 = _zz__zz_sumResult_2_3;
  assign _zz__zz_sumResult_2_3 = {3'd0, _zz_sumResult_1};
  assign _zz__zz_sumResult_2_4 = _zz__zz_sumResult_2_5;
  assign _zz__zz_sumResult_2_5 = {4'd0, switch_Fp16Ops_l262_6};
  assign _zz__zz_sumResult_2_6 = _zz__zz_sumResult_2_7;
  assign _zz__zz_sumResult_2_8 = when_Fp16Ops_l288_6;
  assign _zz__zz_sumResult_2_7 = {7'd0, _zz__zz_sumResult_2_8};
  assign _zz_sumResult_4 = _zz_sumResult_2[4 : 0];
  assign _zz__zz_when_Fp16Ops_l222_23 = {1'd0, _zz_when_Fp16Ops_l222_21};
  assign _zz__zz_when_Fp16Ops_l222_23_1 = {1'd0, _zz_when_Fp16Ops_l222_22};
  assign _zz__zz_when_Fp16Ops_l222_23_2 = {1'd0, _zz_when_Fp16Ops_l222_21};
  assign _zz__zz_when_Fp16Ops_l222_23_3 = {1'd0, _zz_when_Fp16Ops_l222_22};
  assign _zz__zz_when_Fp16Ops_l288_15_1 = _zz_when_Fp16Ops_l288_14[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_15 = {1'd0, _zz__zz_when_Fp16Ops_l288_15_1};
  assign _zz__zz_when_Fp16Ops_l288_15_3 = _zz_when_Fp16Ops_l288_14[1];
  assign _zz__zz_when_Fp16Ops_l288_15_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_15_3};
  assign _zz__zz_when_Fp16Ops_l294_6_1 = ($signed(_zz__zz_when_Fp16Ops_l294_6_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l294_6_2 = ($signed(_zz__zz_when_Fp16Ops_l294_6_3) + $signed(_zz__zz_when_Fp16Ops_l294_6_5));
  assign _zz__zz_when_Fp16Ops_l294_6_3 = _zz__zz_when_Fp16Ops_l294_6_4;
  assign _zz__zz_when_Fp16Ops_l294_6_4 = {3'd0, _zz_when_Fp16Ops_l203_29};
  assign _zz__zz_when_Fp16Ops_l294_6_5 = _zz__zz_when_Fp16Ops_l294_6_6;
  assign _zz__zz_when_Fp16Ops_l294_6_6 = {4'd0, switch_Fp16Ops_l262_7};
  assign _zz__zz_when_Fp16Ops_l294_6_7 = _zz__zz_when_Fp16Ops_l294_6_8;
  assign _zz__zz_when_Fp16Ops_l294_6_9 = when_Fp16Ops_l288_7;
  assign _zz__zz_when_Fp16Ops_l294_6_8 = {7'd0, _zz__zz_when_Fp16Ops_l294_6_9};
  assign _zz__zz_prefixVals_1 = _zz_when_Fp16Ops_l294_6[4 : 0];
  assign _zz__zz_when_Fp16Ops_l222_26 = {1'd0, _zz_when_Fp16Ops_l222_24};
  assign _zz__zz_when_Fp16Ops_l222_26_1 = {1'd0, _zz_when_Fp16Ops_l222_25};
  assign _zz__zz_when_Fp16Ops_l222_26_2 = {1'd0, _zz_when_Fp16Ops_l222_24};
  assign _zz__zz_when_Fp16Ops_l222_26_3 = {1'd0, _zz_when_Fp16Ops_l222_25};
  assign _zz__zz_when_Fp16Ops_l288_17_1 = _zz_when_Fp16Ops_l288_16[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_17 = {1'd0, _zz__zz_when_Fp16Ops_l288_17_1};
  assign _zz__zz_when_Fp16Ops_l288_17_3 = _zz_when_Fp16Ops_l288_16[1];
  assign _zz__zz_when_Fp16Ops_l288_17_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_17_3};
  assign _zz__zz_when_Fp16Ops_l294_7_1 = ($signed(_zz__zz_when_Fp16Ops_l294_7_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l294_7_2 = ($signed(_zz__zz_when_Fp16Ops_l294_7_3) + $signed(_zz__zz_when_Fp16Ops_l294_7_5));
  assign _zz__zz_when_Fp16Ops_l294_7_3 = _zz__zz_when_Fp16Ops_l294_7_4;
  assign _zz__zz_when_Fp16Ops_l294_7_4 = {3'd0, _zz_when_Fp16Ops_l203_33};
  assign _zz__zz_when_Fp16Ops_l294_7_5 = _zz__zz_when_Fp16Ops_l294_7_6;
  assign _zz__zz_when_Fp16Ops_l294_7_6 = {4'd0, switch_Fp16Ops_l262_8};
  assign _zz__zz_when_Fp16Ops_l294_7_7 = _zz__zz_when_Fp16Ops_l294_7_8;
  assign _zz__zz_when_Fp16Ops_l294_7_9 = when_Fp16Ops_l288_8;
  assign _zz__zz_when_Fp16Ops_l294_7_8 = {7'd0, _zz__zz_when_Fp16Ops_l294_7_9};
  assign _zz__zz_prefixVals_2 = _zz_when_Fp16Ops_l294_7[4 : 0];
  assign _zz__zz_when_Fp16Ops_l222_29 = {1'd0, _zz_when_Fp16Ops_l222_27};
  assign _zz__zz_when_Fp16Ops_l222_29_1 = {1'd0, _zz_when_Fp16Ops_l222_28};
  assign _zz__zz_when_Fp16Ops_l222_29_2 = {1'd0, _zz_when_Fp16Ops_l222_27};
  assign _zz__zz_when_Fp16Ops_l222_29_3 = {1'd0, _zz_when_Fp16Ops_l222_28};
  assign _zz__zz_when_Fp16Ops_l288_19_1 = _zz_when_Fp16Ops_l288_18[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_19 = {1'd0, _zz__zz_when_Fp16Ops_l288_19_1};
  assign _zz__zz_when_Fp16Ops_l288_19_3 = _zz_when_Fp16Ops_l288_18[1];
  assign _zz__zz_when_Fp16Ops_l288_19_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_19_3};
  assign _zz__zz_when_Fp16Ops_l294_8_1 = ($signed(_zz__zz_when_Fp16Ops_l294_8_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l294_8_2 = ($signed(_zz__zz_when_Fp16Ops_l294_8_3) + $signed(_zz__zz_when_Fp16Ops_l294_8_5));
  assign _zz__zz_when_Fp16Ops_l294_8_3 = _zz__zz_when_Fp16Ops_l294_8_4;
  assign _zz__zz_when_Fp16Ops_l294_8_4 = {3'd0, _zz_when_Fp16Ops_l203_37};
  assign _zz__zz_when_Fp16Ops_l294_8_5 = _zz__zz_when_Fp16Ops_l294_8_6;
  assign _zz__zz_when_Fp16Ops_l294_8_6 = {4'd0, switch_Fp16Ops_l262_9};
  assign _zz__zz_when_Fp16Ops_l294_8_7 = _zz__zz_when_Fp16Ops_l294_8_8;
  assign _zz__zz_when_Fp16Ops_l294_8_9 = when_Fp16Ops_l288_9;
  assign _zz__zz_when_Fp16Ops_l294_8_8 = {7'd0, _zz__zz_when_Fp16Ops_l294_8_9};
  assign _zz__zz_prefixVals_3 = _zz_when_Fp16Ops_l294_8[4 : 0];
  assign _zz__zz_when_Fp16Ops_l222_32 = {1'd0, _zz_when_Fp16Ops_l222_30};
  assign _zz__zz_when_Fp16Ops_l222_32_1 = {1'd0, _zz_when_Fp16Ops_l222_31};
  assign _zz__zz_when_Fp16Ops_l222_32_2 = {1'd0, _zz_when_Fp16Ops_l222_30};
  assign _zz__zz_when_Fp16Ops_l222_32_3 = {1'd0, _zz_when_Fp16Ops_l222_31};
  assign _zz__zz_when_Fp16Ops_l288_21_1 = _zz_when_Fp16Ops_l288_20[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_21 = {1'd0, _zz__zz_when_Fp16Ops_l288_21_1};
  assign _zz__zz_when_Fp16Ops_l288_21_3 = _zz_when_Fp16Ops_l288_20[1];
  assign _zz__zz_when_Fp16Ops_l288_21_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_21_3};
  assign _zz__zz_when_Fp16Ops_l294_9 = ($signed(_zz__zz_when_Fp16Ops_l294_9_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l294_9_1 = ($signed(_zz__zz_when_Fp16Ops_l294_9_2) + $signed(_zz__zz_when_Fp16Ops_l294_9_4));
  assign _zz__zz_when_Fp16Ops_l294_9_2 = _zz__zz_when_Fp16Ops_l294_9_3;
  assign _zz__zz_when_Fp16Ops_l294_9_3 = {3'd0, _zz_when_Fp16Ops_l203_41};
  assign _zz__zz_when_Fp16Ops_l294_9_4 = _zz__zz_when_Fp16Ops_l294_9_5;
  assign _zz__zz_when_Fp16Ops_l294_9_5 = {4'd0, switch_Fp16Ops_l262_10};
  assign _zz__zz_when_Fp16Ops_l294_9_6 = _zz__zz_when_Fp16Ops_l294_9_7;
  assign _zz__zz_when_Fp16Ops_l294_9_8 = when_Fp16Ops_l288_10;
  assign _zz__zz_when_Fp16Ops_l294_9_7 = {7'd0, _zz__zz_when_Fp16Ops_l294_9_8};
  assign _zz__zz_prefixVals_4 = _zz_when_Fp16Ops_l294_9[4 : 0];
  assign _zz__zz_when_Fp16Ops_l222_35 = {1'd0, _zz_when_Fp16Ops_l222_33};
  assign _zz__zz_when_Fp16Ops_l222_35_1 = {1'd0, _zz_when_Fp16Ops_l222_34};
  assign _zz__zz_when_Fp16Ops_l222_35_2 = {1'd0, _zz_when_Fp16Ops_l222_33};
  assign _zz__zz_when_Fp16Ops_l222_35_3 = {1'd0, _zz_when_Fp16Ops_l222_34};
  assign _zz__zz_when_Fp16Ops_l288_23_1 = _zz_when_Fp16Ops_l288_22[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_23 = {1'd0, _zz__zz_when_Fp16Ops_l288_23_1};
  assign _zz__zz_when_Fp16Ops_l288_23_3 = _zz_when_Fp16Ops_l288_22[1];
  assign _zz__zz_when_Fp16Ops_l288_23_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_23_3};
  assign _zz__zz_when_Fp16Ops_l294_10 = ($signed(_zz__zz_when_Fp16Ops_l294_10_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l294_10_1 = ($signed(_zz__zz_when_Fp16Ops_l294_10_2) + $signed(_zz__zz_when_Fp16Ops_l294_10_4));
  assign _zz__zz_when_Fp16Ops_l294_10_2 = _zz__zz_when_Fp16Ops_l294_10_3;
  assign _zz__zz_when_Fp16Ops_l294_10_3 = {3'd0, _zz_when_Fp16Ops_l203_45};
  assign _zz__zz_when_Fp16Ops_l294_10_4 = _zz__zz_when_Fp16Ops_l294_10_5;
  assign _zz__zz_when_Fp16Ops_l294_10_5 = {4'd0, switch_Fp16Ops_l262_11};
  assign _zz__zz_when_Fp16Ops_l294_10_6 = _zz__zz_when_Fp16Ops_l294_10_7;
  assign _zz__zz_when_Fp16Ops_l294_10_8 = when_Fp16Ops_l288_11;
  assign _zz__zz_when_Fp16Ops_l294_10_7 = {7'd0, _zz__zz_when_Fp16Ops_l294_10_8};
  assign _zz__zz_prefixVals_5 = _zz_when_Fp16Ops_l294_10[4 : 0];
  assign _zz__zz_when_Fp16Ops_l222_38 = {1'd0, _zz_when_Fp16Ops_l222_36};
  assign _zz__zz_when_Fp16Ops_l222_38_1 = {1'd0, _zz_when_Fp16Ops_l222_37};
  assign _zz__zz_when_Fp16Ops_l222_38_2 = {1'd0, _zz_when_Fp16Ops_l222_36};
  assign _zz__zz_when_Fp16Ops_l222_38_3 = {1'd0, _zz_when_Fp16Ops_l222_37};
  assign _zz__zz_when_Fp16Ops_l288_25_1 = _zz_when_Fp16Ops_l288_24[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_25 = {1'd0, _zz__zz_when_Fp16Ops_l288_25_1};
  assign _zz__zz_when_Fp16Ops_l288_25_3 = _zz_when_Fp16Ops_l288_24[1];
  assign _zz__zz_when_Fp16Ops_l288_25_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_25_3};
  assign _zz__zz_when_Fp16Ops_l294_11 = ($signed(_zz__zz_when_Fp16Ops_l294_11_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l294_11_1 = ($signed(_zz__zz_when_Fp16Ops_l294_11_2) + $signed(_zz__zz_when_Fp16Ops_l294_11_4));
  assign _zz__zz_when_Fp16Ops_l294_11_2 = _zz__zz_when_Fp16Ops_l294_11_3;
  assign _zz__zz_when_Fp16Ops_l294_11_3 = {3'd0, _zz_when_Fp16Ops_l203_49};
  assign _zz__zz_when_Fp16Ops_l294_11_4 = _zz__zz_when_Fp16Ops_l294_11_5;
  assign _zz__zz_when_Fp16Ops_l294_11_5 = {4'd0, switch_Fp16Ops_l262_12};
  assign _zz__zz_when_Fp16Ops_l294_11_6 = _zz__zz_when_Fp16Ops_l294_11_7;
  assign _zz__zz_when_Fp16Ops_l294_11_8 = when_Fp16Ops_l288_12;
  assign _zz__zz_when_Fp16Ops_l294_11_7 = {7'd0, _zz__zz_when_Fp16Ops_l294_11_8};
  assign _zz__zz_prefixVals_6 = _zz_when_Fp16Ops_l294_11[4 : 0];
  assign _zz__zz_when_Fp16Ops_l222_41 = {1'd0, _zz_when_Fp16Ops_l222_39};
  assign _zz__zz_when_Fp16Ops_l222_41_1 = {1'd0, _zz_when_Fp16Ops_l222_40};
  assign _zz__zz_when_Fp16Ops_l222_41_2 = {1'd0, _zz_when_Fp16Ops_l222_39};
  assign _zz__zz_when_Fp16Ops_l222_41_3 = {1'd0, _zz_when_Fp16Ops_l222_40};
  assign _zz__zz_when_Fp16Ops_l288_27_1 = _zz_when_Fp16Ops_l288_26[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_27 = {1'd0, _zz__zz_when_Fp16Ops_l288_27_1};
  assign _zz__zz_when_Fp16Ops_l288_27_3 = _zz_when_Fp16Ops_l288_26[1];
  assign _zz__zz_when_Fp16Ops_l288_27_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_27_3};
  assign _zz__zz_when_Fp16Ops_l294_12 = ($signed(_zz__zz_when_Fp16Ops_l294_12_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l294_12_1 = ($signed(_zz__zz_when_Fp16Ops_l294_12_2) + $signed(_zz__zz_when_Fp16Ops_l294_12_4));
  assign _zz__zz_when_Fp16Ops_l294_12_2 = _zz__zz_when_Fp16Ops_l294_12_3;
  assign _zz__zz_when_Fp16Ops_l294_12_3 = {3'd0, _zz_when_Fp16Ops_l203_53};
  assign _zz__zz_when_Fp16Ops_l294_12_4 = _zz__zz_when_Fp16Ops_l294_12_5;
  assign _zz__zz_when_Fp16Ops_l294_12_5 = {4'd0, switch_Fp16Ops_l262_13};
  assign _zz__zz_when_Fp16Ops_l294_12_6 = _zz__zz_when_Fp16Ops_l294_12_7;
  assign _zz__zz_when_Fp16Ops_l294_12_8 = when_Fp16Ops_l288_13;
  assign _zz__zz_when_Fp16Ops_l294_12_7 = {7'd0, _zz__zz_when_Fp16Ops_l294_12_8};
  assign _zz__zz_prefixVals_7 = _zz_when_Fp16Ops_l294_12[4 : 0];
  assign _zz_io_result = {13'd0, resultIdx};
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
  assign _zz_maxVal0_0_4 = ((((! _zz_maxVal0_0) && _zz_maxVal0_0_1) || (((! _zz_maxVal0_0) && (! _zz_maxVal0_0_1)) && (_zz_maxVal0_0_3 < _zz_maxVal0_0_2))) || ((_zz_maxVal0_0 && _zz_maxVal0_0_1) && (_zz_maxVal0_0_2 < _zz_maxVal0_0_3)));
  assign maxVal0_0 = (_zz_maxVal0_0_4 ? maxElems_0 : maxElems_1);
  assign maxIdx0_0 = (_zz_maxVal0_0_4 ? 3'b000 : 3'b001);
  assign _zz_maxVal0_1 = maxElems_2[15];
  assign _zz_maxVal0_1_1 = maxElems_3[15];
  assign _zz_maxVal0_1_2 = maxElems_2[14 : 0];
  assign _zz_maxVal0_1_3 = maxElems_3[14 : 0];
  assign _zz_maxVal0_1_4 = ((((! _zz_maxVal0_1) && _zz_maxVal0_1_1) || (((! _zz_maxVal0_1) && (! _zz_maxVal0_1_1)) && (_zz_maxVal0_1_3 < _zz_maxVal0_1_2))) || ((_zz_maxVal0_1 && _zz_maxVal0_1_1) && (_zz_maxVal0_1_2 < _zz_maxVal0_1_3)));
  assign maxVal0_1 = (_zz_maxVal0_1_4 ? maxElems_2 : maxElems_3);
  assign maxIdx0_1 = (_zz_maxVal0_1_4 ? 3'b010 : 3'b011);
  assign _zz_maxVal0_2 = maxElems_4[15];
  assign _zz_maxVal0_2_1 = maxElems_5[15];
  assign _zz_maxVal0_2_2 = maxElems_4[14 : 0];
  assign _zz_maxVal0_2_3 = maxElems_5[14 : 0];
  assign _zz_maxVal0_2_4 = ((((! _zz_maxVal0_2) && _zz_maxVal0_2_1) || (((! _zz_maxVal0_2) && (! _zz_maxVal0_2_1)) && (_zz_maxVal0_2_3 < _zz_maxVal0_2_2))) || ((_zz_maxVal0_2 && _zz_maxVal0_2_1) && (_zz_maxVal0_2_2 < _zz_maxVal0_2_3)));
  assign maxVal0_2 = (_zz_maxVal0_2_4 ? maxElems_4 : maxElems_5);
  assign maxIdx0_2 = (_zz_maxVal0_2_4 ? 3'b100 : 3'b101);
  assign _zz_maxVal0_3 = maxElems_6[15];
  assign _zz_maxVal0_3_1 = maxElems_7[15];
  assign _zz_maxVal0_3_2 = maxElems_6[14 : 0];
  assign _zz_maxVal0_3_3 = maxElems_7[14 : 0];
  assign _zz_maxVal0_3_4 = ((((! _zz_maxVal0_3) && _zz_maxVal0_3_1) || (((! _zz_maxVal0_3) && (! _zz_maxVal0_3_1)) && (_zz_maxVal0_3_3 < _zz_maxVal0_3_2))) || ((_zz_maxVal0_3 && _zz_maxVal0_3_1) && (_zz_maxVal0_3_2 < _zz_maxVal0_3_3)));
  assign maxVal0_3 = (_zz_maxVal0_3_4 ? maxElems_6 : maxElems_7);
  assign maxIdx0_3 = (_zz_maxVal0_3_4 ? 3'b110 : 3'b111);
  assign _zz_maxVal1_0 = maxVal0_0[15];
  assign _zz_maxVal1_0_1 = maxVal0_1[15];
  assign _zz_maxVal1_0_2 = maxVal0_0[14 : 0];
  assign _zz_maxVal1_0_3 = maxVal0_1[14 : 0];
  assign _zz_maxVal1_0_4 = ((((! _zz_maxVal1_0) && _zz_maxVal1_0_1) || (((! _zz_maxVal1_0) && (! _zz_maxVal1_0_1)) && (_zz_maxVal1_0_3 < _zz_maxVal1_0_2))) || ((_zz_maxVal1_0 && _zz_maxVal1_0_1) && (_zz_maxVal1_0_2 < _zz_maxVal1_0_3)));
  assign maxVal1_0 = (_zz_maxVal1_0_4 ? maxVal0_0 : maxVal0_1);
  assign maxIdx1_0 = (_zz_maxVal1_0_4 ? maxIdx0_0 : maxIdx0_1);
  assign _zz_maxVal1_1 = maxVal0_2[15];
  assign _zz_maxVal1_1_1 = maxVal0_3[15];
  assign _zz_maxVal1_1_2 = maxVal0_2[14 : 0];
  assign _zz_maxVal1_1_3 = maxVal0_3[14 : 0];
  assign _zz_maxVal1_1_4 = ((((! _zz_maxVal1_1) && _zz_maxVal1_1_1) || (((! _zz_maxVal1_1) && (! _zz_maxVal1_1_1)) && (_zz_maxVal1_1_3 < _zz_maxVal1_1_2))) || ((_zz_maxVal1_1 && _zz_maxVal1_1_1) && (_zz_maxVal1_1_2 < _zz_maxVal1_1_3)));
  assign maxVal1_1 = (_zz_maxVal1_1_4 ? maxVal0_2 : maxVal0_3);
  assign maxIdx1_1 = (_zz_maxVal1_1_4 ? maxIdx0_2 : maxIdx0_3);
  assign _zz_maxAGtB = maxVal1_0[15];
  assign _zz_maxAGtB_1 = maxVal1_1[15];
  assign _zz_maxAGtB_2 = maxVal1_0[14 : 0];
  assign _zz_maxAGtB_3 = maxVal1_1[14 : 0];
  assign maxAGtB = ((((! _zz_maxAGtB) && _zz_maxAGtB_1) || (((! _zz_maxAGtB) && (! _zz_maxAGtB_1)) && (_zz_maxAGtB_3 < _zz_maxAGtB_2))) || ((_zz_maxAGtB && _zz_maxAGtB_1) && (_zz_maxAGtB_2 < _zz_maxAGtB_3)));
  assign maxValFinal = (maxAGtB ? maxVal1_0 : maxVal1_1);
  assign maxIdxFinal = (maxAGtB ? maxIdx1_0 : maxIdx1_1);
  assign _zz_minVal0_0 = minElems_1[15];
  assign _zz_minVal0_0_1 = minElems_0[15];
  assign _zz_minVal0_0_2 = minElems_1[14 : 0];
  assign _zz_minVal0_0_3 = minElems_0[14 : 0];
  assign _zz_minVal0_0_4 = ((((! _zz_minVal0_0) && _zz_minVal0_0_1) || (((! _zz_minVal0_0) && (! _zz_minVal0_0_1)) && (_zz_minVal0_0_3 < _zz_minVal0_0_2))) || ((_zz_minVal0_0 && _zz_minVal0_0_1) && (_zz_minVal0_0_2 < _zz_minVal0_0_3)));
  assign minVal0_0 = (_zz_minVal0_0_4 ? minElems_0 : minElems_1);
  assign minIdx0_0 = (_zz_minVal0_0_4 ? 3'b000 : 3'b001);
  assign _zz_minVal0_1 = minElems_3[15];
  assign _zz_minVal0_1_1 = minElems_2[15];
  assign _zz_minVal0_1_2 = minElems_3[14 : 0];
  assign _zz_minVal0_1_3 = minElems_2[14 : 0];
  assign _zz_minVal0_1_4 = ((((! _zz_minVal0_1) && _zz_minVal0_1_1) || (((! _zz_minVal0_1) && (! _zz_minVal0_1_1)) && (_zz_minVal0_1_3 < _zz_minVal0_1_2))) || ((_zz_minVal0_1 && _zz_minVal0_1_1) && (_zz_minVal0_1_2 < _zz_minVal0_1_3)));
  assign minVal0_1 = (_zz_minVal0_1_4 ? minElems_2 : minElems_3);
  assign minIdx0_1 = (_zz_minVal0_1_4 ? 3'b010 : 3'b011);
  assign _zz_minVal0_2 = minElems_5[15];
  assign _zz_minVal0_2_1 = minElems_4[15];
  assign _zz_minVal0_2_2 = minElems_5[14 : 0];
  assign _zz_minVal0_2_3 = minElems_4[14 : 0];
  assign _zz_minVal0_2_4 = ((((! _zz_minVal0_2) && _zz_minVal0_2_1) || (((! _zz_minVal0_2) && (! _zz_minVal0_2_1)) && (_zz_minVal0_2_3 < _zz_minVal0_2_2))) || ((_zz_minVal0_2 && _zz_minVal0_2_1) && (_zz_minVal0_2_2 < _zz_minVal0_2_3)));
  assign minVal0_2 = (_zz_minVal0_2_4 ? minElems_4 : minElems_5);
  assign minIdx0_2 = (_zz_minVal0_2_4 ? 3'b100 : 3'b101);
  assign _zz_minVal0_3 = minElems_7[15];
  assign _zz_minVal0_3_1 = minElems_6[15];
  assign _zz_minVal0_3_2 = minElems_7[14 : 0];
  assign _zz_minVal0_3_3 = minElems_6[14 : 0];
  assign _zz_minVal0_3_4 = ((((! _zz_minVal0_3) && _zz_minVal0_3_1) || (((! _zz_minVal0_3) && (! _zz_minVal0_3_1)) && (_zz_minVal0_3_3 < _zz_minVal0_3_2))) || ((_zz_minVal0_3 && _zz_minVal0_3_1) && (_zz_minVal0_3_2 < _zz_minVal0_3_3)));
  assign minVal0_3 = (_zz_minVal0_3_4 ? minElems_6 : minElems_7);
  assign minIdx0_3 = (_zz_minVal0_3_4 ? 3'b110 : 3'b111);
  assign _zz_minVal1_0 = minVal0_1[15];
  assign _zz_minVal1_0_1 = minVal0_0[15];
  assign _zz_minVal1_0_2 = minVal0_1[14 : 0];
  assign _zz_minVal1_0_3 = minVal0_0[14 : 0];
  assign _zz_minVal1_0_4 = ((((! _zz_minVal1_0) && _zz_minVal1_0_1) || (((! _zz_minVal1_0) && (! _zz_minVal1_0_1)) && (_zz_minVal1_0_3 < _zz_minVal1_0_2))) || ((_zz_minVal1_0 && _zz_minVal1_0_1) && (_zz_minVal1_0_2 < _zz_minVal1_0_3)));
  assign minVal1_0 = (_zz_minVal1_0_4 ? minVal0_0 : minVal0_1);
  assign minIdx1_0 = (_zz_minVal1_0_4 ? minIdx0_0 : minIdx0_1);
  assign _zz_minVal1_1 = minVal0_3[15];
  assign _zz_minVal1_1_1 = minVal0_2[15];
  assign _zz_minVal1_1_2 = minVal0_3[14 : 0];
  assign _zz_minVal1_1_3 = minVal0_2[14 : 0];
  assign _zz_minVal1_1_4 = ((((! _zz_minVal1_1) && _zz_minVal1_1_1) || (((! _zz_minVal1_1) && (! _zz_minVal1_1_1)) && (_zz_minVal1_1_3 < _zz_minVal1_1_2))) || ((_zz_minVal1_1 && _zz_minVal1_1_1) && (_zz_minVal1_1_2 < _zz_minVal1_1_3)));
  assign minVal1_1 = (_zz_minVal1_1_4 ? minVal0_2 : minVal0_3);
  assign minIdx1_1 = (_zz_minVal1_1_4 ? minIdx0_2 : minIdx0_3);
  assign _zz_minBGtA = minVal1_1[15];
  assign _zz_minBGtA_1 = minVal1_0[15];
  assign _zz_minBGtA_2 = minVal1_1[14 : 0];
  assign _zz_minBGtA_3 = minVal1_0[14 : 0];
  assign minBGtA = ((((! _zz_minBGtA) && _zz_minBGtA_1) || (((! _zz_minBGtA) && (! _zz_minBGtA_1)) && (_zz_minBGtA_3 < _zz_minBGtA_2))) || ((_zz_minBGtA && _zz_minBGtA_1) && (_zz_minBGtA_2 < _zz_minBGtA_3)));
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
  assign _zz_when_Fp16Ops_l163 = sumElems_0[15];
  assign _zz_when_Fp16Ops_l163_1 = sumElems_1[15];
  assign _zz_when_Fp16Ops_l203 = sumElems_0[14 : 10];
  assign _zz_when_Fp16Ops_l203_1 = sumElems_1[14 : 10];
  assign when_Fp16Ops_l174 = (sumElems_0[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176 = (sumElems_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168 = ((sumElems_0[14 : 10] == 5'h1f) && (sumElems_0[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170 = ((sumElems_1[14 : 10] == 5'h1f) && (sumElems_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160 = (((sumElems_0[14 : 10] == 5'h1f) && (sumElems_0[9 : 0] != 10'h0)) || ((sumElems_1[14 : 10] == 5'h1f) && (sumElems_1[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160) begin
      _zz_sumL0_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162) begin
        if(when_Fp16Ops_l163) begin
          _zz_sumL0_0 = 16'h7e00;
        end else begin
          _zz_sumL0_0 = sumElems_0;
        end
      end else begin
        if(when_Fp16Ops_l168) begin
          _zz_sumL0_0 = sumElems_0;
        end else begin
          if(when_Fp16Ops_l170) begin
            _zz_sumL0_0 = sumElems_1;
          end else begin
            if(when_Fp16Ops_l172) begin
              _zz_sumL0_0 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174) begin
                _zz_sumL0_0 = sumElems_1;
              end else begin
                if(when_Fp16Ops_l176) begin
                  _zz_sumL0_0 = sumElems_0;
                end else begin
                  if(when_Fp16Ops_l222) begin
                    _zz_sumL0_0 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294) begin
                      _zz_sumL0_0 = {{_zz_when_Fp16Ops_l214_3,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296) begin
                        _zz_sumL0_0 = {_zz_when_Fp16Ops_l214_3,15'h0};
                      end else begin
                        _zz_sumL0_0 = {{_zz_when_Fp16Ops_l214_3,_zz__zz_sumL0_0},_zz_sumL0_0_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214 = {1'b1,sumElems_0[9 : 0]};
  assign _zz_when_Fp16Ops_l214_1 = {1'b1,sumElems_1[9 : 0]};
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
      _zz_sumL0_0_1 = 10'h0;
    end else begin
      _zz_sumL0_0_1 = _zz_when_Fp16Ops_l288_1[9 : 0];
    end
  end

  assign when_Fp16Ops_l294 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294));
  assign when_Fp16Ops_l296 = ($signed(_zz_when_Fp16Ops_l294) <= $signed(8'h0));
  assign when_Fp16Ops_l162 = (when_Fp16Ops_l168 && when_Fp16Ops_l170);
  assign when_Fp16Ops_l172 = (when_Fp16Ops_l174 && when_Fp16Ops_l176);
  assign sumL0_0 = _zz_sumL0_0;
  assign _zz_when_Fp16Ops_l163_2 = sumElems_2[15];
  assign _zz_when_Fp16Ops_l163_3 = sumElems_3[15];
  assign _zz_when_Fp16Ops_l203_4 = sumElems_2[14 : 10];
  assign _zz_when_Fp16Ops_l203_5 = sumElems_3[14 : 10];
  assign when_Fp16Ops_l174_1 = (sumElems_2[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_1 = (sumElems_3[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_1 = ((sumElems_2[14 : 10] == 5'h1f) && (sumElems_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_1 = ((sumElems_3[14 : 10] == 5'h1f) && (sumElems_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_1 = (((sumElems_2[14 : 10] == 5'h1f) && (sumElems_2[9 : 0] != 10'h0)) || ((sumElems_3[14 : 10] == 5'h1f) && (sumElems_3[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_1) begin
      _zz_sumL0_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_1) begin
        if(when_Fp16Ops_l163_1) begin
          _zz_sumL0_1 = 16'h7e00;
        end else begin
          _zz_sumL0_1 = sumElems_2;
        end
      end else begin
        if(when_Fp16Ops_l168_1) begin
          _zz_sumL0_1 = sumElems_2;
        end else begin
          if(when_Fp16Ops_l170_1) begin
            _zz_sumL0_1 = sumElems_3;
          end else begin
            if(when_Fp16Ops_l172_1) begin
              _zz_sumL0_1 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_1) begin
                _zz_sumL0_1 = sumElems_3;
              end else begin
                if(when_Fp16Ops_l176_1) begin
                  _zz_sumL0_1 = sumElems_2;
                end else begin
                  if(when_Fp16Ops_l222_1) begin
                    _zz_sumL0_1 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_1) begin
                      _zz_sumL0_1 = {{_zz_when_Fp16Ops_l214_7,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_1) begin
                        _zz_sumL0_1 = {_zz_when_Fp16Ops_l214_7,15'h0};
                      end else begin
                        _zz_sumL0_1 = {{_zz_when_Fp16Ops_l214_7,_zz__zz_sumL0_1},_zz_sumL0_1_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_4 = {1'b1,sumElems_2[9 : 0]};
  assign _zz_when_Fp16Ops_l214_5 = {1'b1,sumElems_3[9 : 0]};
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
      _zz_sumL0_1_1 = 10'h0;
    end else begin
      _zz_sumL0_1_1 = _zz_when_Fp16Ops_l288_3[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_1 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_1));
  assign when_Fp16Ops_l296_1 = ($signed(_zz_when_Fp16Ops_l294_1) <= $signed(8'h0));
  assign when_Fp16Ops_l162_1 = (when_Fp16Ops_l168_1 && when_Fp16Ops_l170_1);
  assign when_Fp16Ops_l172_1 = (when_Fp16Ops_l174_1 && when_Fp16Ops_l176_1);
  assign sumL0_1 = _zz_sumL0_1;
  assign _zz_when_Fp16Ops_l163_4 = sumElems_4[15];
  assign _zz_when_Fp16Ops_l163_5 = sumElems_5[15];
  assign _zz_when_Fp16Ops_l203_8 = sumElems_4[14 : 10];
  assign _zz_when_Fp16Ops_l203_9 = sumElems_5[14 : 10];
  assign when_Fp16Ops_l174_2 = (sumElems_4[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_2 = (sumElems_5[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_2 = ((sumElems_4[14 : 10] == 5'h1f) && (sumElems_4[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_2 = ((sumElems_5[14 : 10] == 5'h1f) && (sumElems_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_2 = (((sumElems_4[14 : 10] == 5'h1f) && (sumElems_4[9 : 0] != 10'h0)) || ((sumElems_5[14 : 10] == 5'h1f) && (sumElems_5[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_2) begin
      _zz_sumL0_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_2) begin
        if(when_Fp16Ops_l163_2) begin
          _zz_sumL0_2 = 16'h7e00;
        end else begin
          _zz_sumL0_2 = sumElems_4;
        end
      end else begin
        if(when_Fp16Ops_l168_2) begin
          _zz_sumL0_2 = sumElems_4;
        end else begin
          if(when_Fp16Ops_l170_2) begin
            _zz_sumL0_2 = sumElems_5;
          end else begin
            if(when_Fp16Ops_l172_2) begin
              _zz_sumL0_2 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_2) begin
                _zz_sumL0_2 = sumElems_5;
              end else begin
                if(when_Fp16Ops_l176_2) begin
                  _zz_sumL0_2 = sumElems_4;
                end else begin
                  if(when_Fp16Ops_l222_2) begin
                    _zz_sumL0_2 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_2) begin
                      _zz_sumL0_2 = {{_zz_when_Fp16Ops_l214_11,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_2) begin
                        _zz_sumL0_2 = {_zz_when_Fp16Ops_l214_11,15'h0};
                      end else begin
                        _zz_sumL0_2 = {{_zz_when_Fp16Ops_l214_11,_zz__zz_sumL0_2},_zz_sumL0_2_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_8 = {1'b1,sumElems_4[9 : 0]};
  assign _zz_when_Fp16Ops_l214_9 = {1'b1,sumElems_5[9 : 0]};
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
      _zz_sumL0_2_1 = 10'h0;
    end else begin
      _zz_sumL0_2_1 = _zz_when_Fp16Ops_l288_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_2 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_2));
  assign when_Fp16Ops_l296_2 = ($signed(_zz_when_Fp16Ops_l294_2) <= $signed(8'h0));
  assign when_Fp16Ops_l162_2 = (when_Fp16Ops_l168_2 && when_Fp16Ops_l170_2);
  assign when_Fp16Ops_l172_2 = (when_Fp16Ops_l174_2 && when_Fp16Ops_l176_2);
  assign sumL0_2 = _zz_sumL0_2;
  assign _zz_when_Fp16Ops_l163_6 = sumElems_6[15];
  assign _zz_when_Fp16Ops_l163_7 = sumElems_7[15];
  assign _zz_when_Fp16Ops_l203_12 = sumElems_6[14 : 10];
  assign _zz_when_Fp16Ops_l203_13 = sumElems_7[14 : 10];
  assign when_Fp16Ops_l174_3 = (sumElems_6[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_3 = (sumElems_7[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_3 = ((sumElems_6[14 : 10] == 5'h1f) && (sumElems_6[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_3 = ((sumElems_7[14 : 10] == 5'h1f) && (sumElems_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_3 = (((sumElems_6[14 : 10] == 5'h1f) && (sumElems_6[9 : 0] != 10'h0)) || ((sumElems_7[14 : 10] == 5'h1f) && (sumElems_7[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_3) begin
      _zz_sumL0_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_3) begin
        if(when_Fp16Ops_l163_3) begin
          _zz_sumL0_3 = 16'h7e00;
        end else begin
          _zz_sumL0_3 = sumElems_6;
        end
      end else begin
        if(when_Fp16Ops_l168_3) begin
          _zz_sumL0_3 = sumElems_6;
        end else begin
          if(when_Fp16Ops_l170_3) begin
            _zz_sumL0_3 = sumElems_7;
          end else begin
            if(when_Fp16Ops_l172_3) begin
              _zz_sumL0_3 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_3) begin
                _zz_sumL0_3 = sumElems_7;
              end else begin
                if(when_Fp16Ops_l176_3) begin
                  _zz_sumL0_3 = sumElems_6;
                end else begin
                  if(when_Fp16Ops_l222_3) begin
                    _zz_sumL0_3 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_3) begin
                      _zz_sumL0_3 = {{_zz_when_Fp16Ops_l214_15,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_3) begin
                        _zz_sumL0_3 = {_zz_when_Fp16Ops_l214_15,15'h0};
                      end else begin
                        _zz_sumL0_3 = {{_zz_when_Fp16Ops_l214_15,_zz__zz_sumL0_3},_zz_sumL0_3_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_12 = {1'b1,sumElems_6[9 : 0]};
  assign _zz_when_Fp16Ops_l214_13 = {1'b1,sumElems_7[9 : 0]};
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
      _zz_sumL0_3_1 = 10'h0;
    end else begin
      _zz_sumL0_3_1 = _zz_when_Fp16Ops_l288_7[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_3 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_3));
  assign when_Fp16Ops_l296_3 = ($signed(_zz_when_Fp16Ops_l294_3) <= $signed(8'h0));
  assign when_Fp16Ops_l162_3 = (when_Fp16Ops_l168_3 && when_Fp16Ops_l170_3);
  assign when_Fp16Ops_l172_3 = (when_Fp16Ops_l174_3 && when_Fp16Ops_l176_3);
  assign sumL0_3 = _zz_sumL0_3;
  assign _zz_when_Fp16Ops_l163_8 = sumL0_0[15];
  assign _zz_when_Fp16Ops_l163_9 = sumL0_1[15];
  assign _zz_when_Fp16Ops_l203_16 = sumL0_0[14 : 10];
  assign _zz_when_Fp16Ops_l203_17 = sumL0_1[14 : 10];
  assign when_Fp16Ops_l174_4 = (sumL0_0[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_4 = (sumL0_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_4 = ((sumL0_0[14 : 10] == 5'h1f) && (sumL0_0[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_4 = ((sumL0_1[14 : 10] == 5'h1f) && (sumL0_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_4 = (((sumL0_0[14 : 10] == 5'h1f) && (sumL0_0[9 : 0] != 10'h0)) || ((sumL0_1[14 : 10] == 5'h1f) && (sumL0_1[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_4) begin
      _zz_sumL1_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_4) begin
        if(when_Fp16Ops_l163_4) begin
          _zz_sumL1_0 = 16'h7e00;
        end else begin
          _zz_sumL1_0 = sumL0_0;
        end
      end else begin
        if(when_Fp16Ops_l168_4) begin
          _zz_sumL1_0 = sumL0_0;
        end else begin
          if(when_Fp16Ops_l170_4) begin
            _zz_sumL1_0 = sumL0_1;
          end else begin
            if(when_Fp16Ops_l172_4) begin
              _zz_sumL1_0 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_4) begin
                _zz_sumL1_0 = sumL0_1;
              end else begin
                if(when_Fp16Ops_l176_4) begin
                  _zz_sumL1_0 = sumL0_0;
                end else begin
                  if(when_Fp16Ops_l222_4) begin
                    _zz_sumL1_0 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_4) begin
                      _zz_sumL1_0 = {{_zz_when_Fp16Ops_l214_19,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_4) begin
                        _zz_sumL1_0 = {_zz_when_Fp16Ops_l214_19,15'h0};
                      end else begin
                        _zz_sumL1_0 = {{_zz_when_Fp16Ops_l214_19,_zz__zz_sumL1_0},_zz_sumL1_0_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_16 = {1'b1,sumL0_0[9 : 0]};
  assign _zz_when_Fp16Ops_l214_17 = {1'b1,sumL0_1[9 : 0]};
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
      _zz_sumL1_0_1 = 10'h0;
    end else begin
      _zz_sumL1_0_1 = _zz_when_Fp16Ops_l288_9[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_4 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_4));
  assign when_Fp16Ops_l296_4 = ($signed(_zz_when_Fp16Ops_l294_4) <= $signed(8'h0));
  assign when_Fp16Ops_l162_4 = (when_Fp16Ops_l168_4 && when_Fp16Ops_l170_4);
  assign when_Fp16Ops_l172_4 = (when_Fp16Ops_l174_4 && when_Fp16Ops_l176_4);
  assign sumL1_0 = _zz_sumL1_0;
  assign _zz_when_Fp16Ops_l163_10 = sumL0_2[15];
  assign _zz_when_Fp16Ops_l163_11 = sumL0_3[15];
  assign _zz_when_Fp16Ops_l203_20 = sumL0_2[14 : 10];
  assign _zz_when_Fp16Ops_l203_21 = sumL0_3[14 : 10];
  assign when_Fp16Ops_l174_5 = (sumL0_2[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_5 = (sumL0_3[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_5 = ((sumL0_2[14 : 10] == 5'h1f) && (sumL0_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_5 = ((sumL0_3[14 : 10] == 5'h1f) && (sumL0_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_5 = (((sumL0_2[14 : 10] == 5'h1f) && (sumL0_2[9 : 0] != 10'h0)) || ((sumL0_3[14 : 10] == 5'h1f) && (sumL0_3[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_5) begin
      _zz_sumL1_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_5) begin
        if(when_Fp16Ops_l163_5) begin
          _zz_sumL1_1 = 16'h7e00;
        end else begin
          _zz_sumL1_1 = sumL0_2;
        end
      end else begin
        if(when_Fp16Ops_l168_5) begin
          _zz_sumL1_1 = sumL0_2;
        end else begin
          if(when_Fp16Ops_l170_5) begin
            _zz_sumL1_1 = sumL0_3;
          end else begin
            if(when_Fp16Ops_l172_5) begin
              _zz_sumL1_1 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_5) begin
                _zz_sumL1_1 = sumL0_3;
              end else begin
                if(when_Fp16Ops_l176_5) begin
                  _zz_sumL1_1 = sumL0_2;
                end else begin
                  if(when_Fp16Ops_l222_5) begin
                    _zz_sumL1_1 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_5) begin
                      _zz_sumL1_1 = {{_zz_when_Fp16Ops_l214_23,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_5) begin
                        _zz_sumL1_1 = {_zz_when_Fp16Ops_l214_23,15'h0};
                      end else begin
                        _zz_sumL1_1 = {{_zz_when_Fp16Ops_l214_23,_zz__zz_sumL1_1},_zz_sumL1_1_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_20 = {1'b1,sumL0_2[9 : 0]};
  assign _zz_when_Fp16Ops_l214_21 = {1'b1,sumL0_3[9 : 0]};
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
      _zz_sumL1_1_1 = 10'h0;
    end else begin
      _zz_sumL1_1_1 = _zz_when_Fp16Ops_l288_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_5 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_5));
  assign when_Fp16Ops_l296_5 = ($signed(_zz_when_Fp16Ops_l294_5) <= $signed(8'h0));
  assign when_Fp16Ops_l162_5 = (when_Fp16Ops_l168_5 && when_Fp16Ops_l170_5);
  assign when_Fp16Ops_l172_5 = (when_Fp16Ops_l174_5 && when_Fp16Ops_l176_5);
  assign sumL1_1 = _zz_sumL1_1;
  assign _zz_when_Fp16Ops_l163_12 = sumL1_0[15];
  assign _zz_when_Fp16Ops_l163_13 = sumL1_1[15];
  assign _zz_when_Fp16Ops_l203_24 = sumL1_0[14 : 10];
  assign _zz_when_Fp16Ops_l203_25 = sumL1_1[14 : 10];
  assign when_Fp16Ops_l174_6 = (sumL1_0[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_6 = (sumL1_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_6 = ((sumL1_0[14 : 10] == 5'h1f) && (sumL1_0[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_6 = ((sumL1_1[14 : 10] == 5'h1f) && (sumL1_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_6 = (((sumL1_0[14 : 10] == 5'h1f) && (sumL1_0[9 : 0] != 10'h0)) || ((sumL1_1[14 : 10] == 5'h1f) && (sumL1_1[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_6) begin
      sumResult = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_6) begin
        if(when_Fp16Ops_l163_6) begin
          sumResult = 16'h7e00;
        end else begin
          sumResult = sumL1_0;
        end
      end else begin
        if(when_Fp16Ops_l168_6) begin
          sumResult = sumL1_0;
        end else begin
          if(when_Fp16Ops_l170_6) begin
            sumResult = sumL1_1;
          end else begin
            if(when_Fp16Ops_l172_6) begin
              sumResult = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_6) begin
                sumResult = sumL1_1;
              end else begin
                if(when_Fp16Ops_l176_6) begin
                  sumResult = sumL1_0;
                end else begin
                  if(when_Fp16Ops_l222_6) begin
                    sumResult = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_6) begin
                      sumResult = {{_zz_sumResult,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_6) begin
                        sumResult = {_zz_sumResult,15'h0};
                      end else begin
                        sumResult = {{_zz_sumResult,_zz_sumResult_4},_zz_sumResult_3};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_24 = {1'b1,sumL1_0[9 : 0]};
  assign _zz_when_Fp16Ops_l214_25 = {1'b1,sumL1_1[9 : 0]};
  assign _zz_when_Fp16Ops_l214_26 = ((_zz_when_Fp16Ops_l203_24 < _zz_when_Fp16Ops_l203_25) || ((_zz_when_Fp16Ops_l203_25 == _zz_when_Fp16Ops_l203_24) && (_zz_when_Fp16Ops_l214_24 < _zz_when_Fp16Ops_l214_25)));
  assign _zz_sumResult = (_zz_when_Fp16Ops_l214_26 ? _zz_when_Fp16Ops_l163_13 : _zz_when_Fp16Ops_l163_12);
  assign _zz_sumResult_1 = (_zz_when_Fp16Ops_l214_26 ? _zz_when_Fp16Ops_l203_25 : _zz_when_Fp16Ops_l203_24);
  assign _zz_when_Fp16Ops_l203_26 = (_zz_sumResult_1 - (_zz_when_Fp16Ops_l214_26 ? _zz_when_Fp16Ops_l203_24 : _zz_when_Fp16Ops_l203_25));
  assign _zz_when_Fp16Ops_l222_18 = {(_zz_when_Fp16Ops_l214_26 ? _zz_when_Fp16Ops_l214_25 : _zz_when_Fp16Ops_l214_24),2'b00};
  assign when_Fp16Ops_l203_6 = (5'h0d <= _zz_when_Fp16Ops_l203_26);
  always @(*) begin
    if(when_Fp16Ops_l203_6) begin
      _zz_when_Fp16Ops_l222_19 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_19 = ({(_zz_when_Fp16Ops_l214_26 ? _zz_when_Fp16Ops_l214_24 : _zz_when_Fp16Ops_l214_25),2'b00} >>> _zz_when_Fp16Ops_l203_26);
    end
  end

  assign when_Fp16Ops_l214_6 = (_zz_sumResult != (_zz_when_Fp16Ops_l214_26 ? _zz_when_Fp16Ops_l163_12 : _zz_when_Fp16Ops_l163_13));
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
  assign _zz_sumResult_2 = ($signed(_zz__zz_sumResult_2) + $signed(_zz__zz_sumResult_2_6));
  always @(*) begin
    if(when_Fp16Ops_l288_6) begin
      _zz_sumResult_3 = 10'h0;
    end else begin
      _zz_sumResult_3 = _zz_when_Fp16Ops_l288_13[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_6 = ($signed(8'h1f) <= $signed(_zz_sumResult_2));
  assign when_Fp16Ops_l296_6 = ($signed(_zz_sumResult_2) <= $signed(8'h0));
  assign when_Fp16Ops_l162_6 = (when_Fp16Ops_l168_6 && when_Fp16Ops_l170_6);
  assign when_Fp16Ops_l172_6 = (when_Fp16Ops_l174_6 && when_Fp16Ops_l176_6);
  assign prefixVals_0 = (valid_0 ? sumElems_0 : 16'h0);
  assign _zz_when_Fp16Ops_l163_14 = prefixVals_0[15];
  assign _zz_when_Fp16Ops_l163_15 = sumElems_1[15];
  assign _zz_when_Fp16Ops_l203_27 = prefixVals_0[14 : 10];
  assign _zz_when_Fp16Ops_l203_28 = sumElems_1[14 : 10];
  assign when_Fp16Ops_l174_7 = (prefixVals_0[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_7 = (sumElems_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_7 = ((prefixVals_0[14 : 10] == 5'h1f) && (prefixVals_0[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_7 = ((sumElems_1[14 : 10] == 5'h1f) && (sumElems_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_7 = (((prefixVals_0[14 : 10] == 5'h1f) && (prefixVals_0[9 : 0] != 10'h0)) || ((sumElems_1[14 : 10] == 5'h1f) && (sumElems_1[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_7) begin
      _zz_prefixVals_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_7) begin
        if(when_Fp16Ops_l163_7) begin
          _zz_prefixVals_1 = 16'h7e00;
        end else begin
          _zz_prefixVals_1 = prefixVals_0;
        end
      end else begin
        if(when_Fp16Ops_l168_7) begin
          _zz_prefixVals_1 = prefixVals_0;
        end else begin
          if(when_Fp16Ops_l170_7) begin
            _zz_prefixVals_1 = sumElems_1;
          end else begin
            if(when_Fp16Ops_l172_7) begin
              _zz_prefixVals_1 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_7) begin
                _zz_prefixVals_1 = sumElems_1;
              end else begin
                if(when_Fp16Ops_l176_7) begin
                  _zz_prefixVals_1 = prefixVals_0;
                end else begin
                  if(when_Fp16Ops_l222_7) begin
                    _zz_prefixVals_1 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_7) begin
                      _zz_prefixVals_1 = {{_zz_when_Fp16Ops_l214_30,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_7) begin
                        _zz_prefixVals_1 = {_zz_when_Fp16Ops_l214_30,15'h0};
                      end else begin
                        _zz_prefixVals_1 = {{_zz_when_Fp16Ops_l214_30,_zz__zz_prefixVals_1},_zz_prefixVals_1_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_27 = {1'b1,prefixVals_0[9 : 0]};
  assign _zz_when_Fp16Ops_l214_28 = {1'b1,sumElems_1[9 : 0]};
  assign _zz_when_Fp16Ops_l214_29 = ((_zz_when_Fp16Ops_l203_27 < _zz_when_Fp16Ops_l203_28) || ((_zz_when_Fp16Ops_l203_28 == _zz_when_Fp16Ops_l203_27) && (_zz_when_Fp16Ops_l214_27 < _zz_when_Fp16Ops_l214_28)));
  assign _zz_when_Fp16Ops_l214_30 = (_zz_when_Fp16Ops_l214_29 ? _zz_when_Fp16Ops_l163_15 : _zz_when_Fp16Ops_l163_14);
  assign _zz_when_Fp16Ops_l203_29 = (_zz_when_Fp16Ops_l214_29 ? _zz_when_Fp16Ops_l203_28 : _zz_when_Fp16Ops_l203_27);
  assign _zz_when_Fp16Ops_l203_30 = (_zz_when_Fp16Ops_l203_29 - (_zz_when_Fp16Ops_l214_29 ? _zz_when_Fp16Ops_l203_27 : _zz_when_Fp16Ops_l203_28));
  assign _zz_when_Fp16Ops_l222_21 = {(_zz_when_Fp16Ops_l214_29 ? _zz_when_Fp16Ops_l214_28 : _zz_when_Fp16Ops_l214_27),2'b00};
  assign when_Fp16Ops_l203_7 = (5'h0d <= _zz_when_Fp16Ops_l203_30);
  always @(*) begin
    if(when_Fp16Ops_l203_7) begin
      _zz_when_Fp16Ops_l222_22 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_22 = ({(_zz_when_Fp16Ops_l214_29 ? _zz_when_Fp16Ops_l214_27 : _zz_when_Fp16Ops_l214_28),2'b00} >>> _zz_when_Fp16Ops_l203_30);
    end
  end

  assign when_Fp16Ops_l214_7 = (_zz_when_Fp16Ops_l214_30 != (_zz_when_Fp16Ops_l214_29 ? _zz_when_Fp16Ops_l163_14 : _zz_when_Fp16Ops_l163_15));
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
  assign _zz_when_Fp16Ops_l294_6 = ($signed(_zz__zz_when_Fp16Ops_l294_6_1) + $signed(_zz__zz_when_Fp16Ops_l294_6_7));
  always @(*) begin
    if(when_Fp16Ops_l288_7) begin
      _zz_prefixVals_1_1 = 10'h0;
    end else begin
      _zz_prefixVals_1_1 = _zz_when_Fp16Ops_l288_15[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_7 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_6));
  assign when_Fp16Ops_l296_7 = ($signed(_zz_when_Fp16Ops_l294_6) <= $signed(8'h0));
  assign when_Fp16Ops_l162_7 = (when_Fp16Ops_l168_7 && when_Fp16Ops_l170_7);
  assign when_Fp16Ops_l172_7 = (when_Fp16Ops_l174_7 && when_Fp16Ops_l176_7);
  assign prefixVals_1 = (valid_1 ? _zz_prefixVals_1 : prefixVals_0);
  assign _zz_when_Fp16Ops_l163_16 = prefixVals_1[15];
  assign _zz_when_Fp16Ops_l163_17 = sumElems_2[15];
  assign _zz_when_Fp16Ops_l203_31 = prefixVals_1[14 : 10];
  assign _zz_when_Fp16Ops_l203_32 = sumElems_2[14 : 10];
  assign when_Fp16Ops_l174_8 = (prefixVals_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_8 = (sumElems_2[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_8 = ((prefixVals_1[14 : 10] == 5'h1f) && (prefixVals_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_8 = ((sumElems_2[14 : 10] == 5'h1f) && (sumElems_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_8 = (((prefixVals_1[14 : 10] == 5'h1f) && (prefixVals_1[9 : 0] != 10'h0)) || ((sumElems_2[14 : 10] == 5'h1f) && (sumElems_2[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_8) begin
      _zz_prefixVals_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_8) begin
        if(when_Fp16Ops_l163_8) begin
          _zz_prefixVals_2 = 16'h7e00;
        end else begin
          _zz_prefixVals_2 = prefixVals_1;
        end
      end else begin
        if(when_Fp16Ops_l168_8) begin
          _zz_prefixVals_2 = prefixVals_1;
        end else begin
          if(when_Fp16Ops_l170_8) begin
            _zz_prefixVals_2 = sumElems_2;
          end else begin
            if(when_Fp16Ops_l172_8) begin
              _zz_prefixVals_2 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_8) begin
                _zz_prefixVals_2 = sumElems_2;
              end else begin
                if(when_Fp16Ops_l176_8) begin
                  _zz_prefixVals_2 = prefixVals_1;
                end else begin
                  if(when_Fp16Ops_l222_8) begin
                    _zz_prefixVals_2 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_8) begin
                      _zz_prefixVals_2 = {{_zz_when_Fp16Ops_l214_34,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_8) begin
                        _zz_prefixVals_2 = {_zz_when_Fp16Ops_l214_34,15'h0};
                      end else begin
                        _zz_prefixVals_2 = {{_zz_when_Fp16Ops_l214_34,_zz__zz_prefixVals_2},_zz_prefixVals_2_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_31 = {1'b1,prefixVals_1[9 : 0]};
  assign _zz_when_Fp16Ops_l214_32 = {1'b1,sumElems_2[9 : 0]};
  assign _zz_when_Fp16Ops_l214_33 = ((_zz_when_Fp16Ops_l203_31 < _zz_when_Fp16Ops_l203_32) || ((_zz_when_Fp16Ops_l203_32 == _zz_when_Fp16Ops_l203_31) && (_zz_when_Fp16Ops_l214_31 < _zz_when_Fp16Ops_l214_32)));
  assign _zz_when_Fp16Ops_l214_34 = (_zz_when_Fp16Ops_l214_33 ? _zz_when_Fp16Ops_l163_17 : _zz_when_Fp16Ops_l163_16);
  assign _zz_when_Fp16Ops_l203_33 = (_zz_when_Fp16Ops_l214_33 ? _zz_when_Fp16Ops_l203_32 : _zz_when_Fp16Ops_l203_31);
  assign _zz_when_Fp16Ops_l203_34 = (_zz_when_Fp16Ops_l203_33 - (_zz_when_Fp16Ops_l214_33 ? _zz_when_Fp16Ops_l203_31 : _zz_when_Fp16Ops_l203_32));
  assign _zz_when_Fp16Ops_l222_24 = {(_zz_when_Fp16Ops_l214_33 ? _zz_when_Fp16Ops_l214_32 : _zz_when_Fp16Ops_l214_31),2'b00};
  assign when_Fp16Ops_l203_8 = (5'h0d <= _zz_when_Fp16Ops_l203_34);
  always @(*) begin
    if(when_Fp16Ops_l203_8) begin
      _zz_when_Fp16Ops_l222_25 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_25 = ({(_zz_when_Fp16Ops_l214_33 ? _zz_when_Fp16Ops_l214_31 : _zz_when_Fp16Ops_l214_32),2'b00} >>> _zz_when_Fp16Ops_l203_34);
    end
  end

  assign when_Fp16Ops_l214_8 = (_zz_when_Fp16Ops_l214_34 != (_zz_when_Fp16Ops_l214_33 ? _zz_when_Fp16Ops_l163_16 : _zz_when_Fp16Ops_l163_17));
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
  assign _zz_when_Fp16Ops_l294_7 = ($signed(_zz__zz_when_Fp16Ops_l294_7_1) + $signed(_zz__zz_when_Fp16Ops_l294_7_7));
  always @(*) begin
    if(when_Fp16Ops_l288_8) begin
      _zz_prefixVals_2_1 = 10'h0;
    end else begin
      _zz_prefixVals_2_1 = _zz_when_Fp16Ops_l288_17[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_8 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_7));
  assign when_Fp16Ops_l296_8 = ($signed(_zz_when_Fp16Ops_l294_7) <= $signed(8'h0));
  assign when_Fp16Ops_l162_8 = (when_Fp16Ops_l168_8 && when_Fp16Ops_l170_8);
  assign when_Fp16Ops_l172_8 = (when_Fp16Ops_l174_8 && when_Fp16Ops_l176_8);
  assign prefixVals_2 = (valid_2 ? _zz_prefixVals_2 : prefixVals_1);
  assign _zz_when_Fp16Ops_l163_18 = prefixVals_2[15];
  assign _zz_when_Fp16Ops_l163_19 = sumElems_3[15];
  assign _zz_when_Fp16Ops_l203_35 = prefixVals_2[14 : 10];
  assign _zz_when_Fp16Ops_l203_36 = sumElems_3[14 : 10];
  assign when_Fp16Ops_l174_9 = (prefixVals_2[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_9 = (sumElems_3[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_9 = ((prefixVals_2[14 : 10] == 5'h1f) && (prefixVals_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_9 = ((sumElems_3[14 : 10] == 5'h1f) && (sumElems_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_9 = (((prefixVals_2[14 : 10] == 5'h1f) && (prefixVals_2[9 : 0] != 10'h0)) || ((sumElems_3[14 : 10] == 5'h1f) && (sumElems_3[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_9) begin
      _zz_prefixVals_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_9) begin
        if(when_Fp16Ops_l163_9) begin
          _zz_prefixVals_3 = 16'h7e00;
        end else begin
          _zz_prefixVals_3 = prefixVals_2;
        end
      end else begin
        if(when_Fp16Ops_l168_9) begin
          _zz_prefixVals_3 = prefixVals_2;
        end else begin
          if(when_Fp16Ops_l170_9) begin
            _zz_prefixVals_3 = sumElems_3;
          end else begin
            if(when_Fp16Ops_l172_9) begin
              _zz_prefixVals_3 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_9) begin
                _zz_prefixVals_3 = sumElems_3;
              end else begin
                if(when_Fp16Ops_l176_9) begin
                  _zz_prefixVals_3 = prefixVals_2;
                end else begin
                  if(when_Fp16Ops_l222_9) begin
                    _zz_prefixVals_3 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_9) begin
                      _zz_prefixVals_3 = {{_zz_when_Fp16Ops_l214_38,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_9) begin
                        _zz_prefixVals_3 = {_zz_when_Fp16Ops_l214_38,15'h0};
                      end else begin
                        _zz_prefixVals_3 = {{_zz_when_Fp16Ops_l214_38,_zz__zz_prefixVals_3},_zz_prefixVals_3_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_35 = {1'b1,prefixVals_2[9 : 0]};
  assign _zz_when_Fp16Ops_l214_36 = {1'b1,sumElems_3[9 : 0]};
  assign _zz_when_Fp16Ops_l214_37 = ((_zz_when_Fp16Ops_l203_35 < _zz_when_Fp16Ops_l203_36) || ((_zz_when_Fp16Ops_l203_36 == _zz_when_Fp16Ops_l203_35) && (_zz_when_Fp16Ops_l214_35 < _zz_when_Fp16Ops_l214_36)));
  assign _zz_when_Fp16Ops_l214_38 = (_zz_when_Fp16Ops_l214_37 ? _zz_when_Fp16Ops_l163_19 : _zz_when_Fp16Ops_l163_18);
  assign _zz_when_Fp16Ops_l203_37 = (_zz_when_Fp16Ops_l214_37 ? _zz_when_Fp16Ops_l203_36 : _zz_when_Fp16Ops_l203_35);
  assign _zz_when_Fp16Ops_l203_38 = (_zz_when_Fp16Ops_l203_37 - (_zz_when_Fp16Ops_l214_37 ? _zz_when_Fp16Ops_l203_35 : _zz_when_Fp16Ops_l203_36));
  assign _zz_when_Fp16Ops_l222_27 = {(_zz_when_Fp16Ops_l214_37 ? _zz_when_Fp16Ops_l214_36 : _zz_when_Fp16Ops_l214_35),2'b00};
  assign when_Fp16Ops_l203_9 = (5'h0d <= _zz_when_Fp16Ops_l203_38);
  always @(*) begin
    if(when_Fp16Ops_l203_9) begin
      _zz_when_Fp16Ops_l222_28 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_28 = ({(_zz_when_Fp16Ops_l214_37 ? _zz_when_Fp16Ops_l214_35 : _zz_when_Fp16Ops_l214_36),2'b00} >>> _zz_when_Fp16Ops_l203_38);
    end
  end

  assign when_Fp16Ops_l214_9 = (_zz_when_Fp16Ops_l214_38 != (_zz_when_Fp16Ops_l214_37 ? _zz_when_Fp16Ops_l163_18 : _zz_when_Fp16Ops_l163_19));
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
  assign _zz_when_Fp16Ops_l294_8 = ($signed(_zz__zz_when_Fp16Ops_l294_8_1) + $signed(_zz__zz_when_Fp16Ops_l294_8_7));
  always @(*) begin
    if(when_Fp16Ops_l288_9) begin
      _zz_prefixVals_3_1 = 10'h0;
    end else begin
      _zz_prefixVals_3_1 = _zz_when_Fp16Ops_l288_19[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_9 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_8));
  assign when_Fp16Ops_l296_9 = ($signed(_zz_when_Fp16Ops_l294_8) <= $signed(8'h0));
  assign when_Fp16Ops_l162_9 = (when_Fp16Ops_l168_9 && when_Fp16Ops_l170_9);
  assign when_Fp16Ops_l172_9 = (when_Fp16Ops_l174_9 && when_Fp16Ops_l176_9);
  assign prefixVals_3 = (valid_3 ? _zz_prefixVals_3 : prefixVals_2);
  assign _zz_when_Fp16Ops_l163_20 = prefixVals_3[15];
  assign _zz_when_Fp16Ops_l163_21 = sumElems_4[15];
  assign _zz_when_Fp16Ops_l203_39 = prefixVals_3[14 : 10];
  assign _zz_when_Fp16Ops_l203_40 = sumElems_4[14 : 10];
  assign when_Fp16Ops_l174_10 = (prefixVals_3[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_10 = (sumElems_4[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_10 = ((prefixVals_3[14 : 10] == 5'h1f) && (prefixVals_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_10 = ((sumElems_4[14 : 10] == 5'h1f) && (sumElems_4[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_10 = (((prefixVals_3[14 : 10] == 5'h1f) && (prefixVals_3[9 : 0] != 10'h0)) || ((sumElems_4[14 : 10] == 5'h1f) && (sumElems_4[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_10) begin
      _zz_prefixVals_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_10) begin
        if(when_Fp16Ops_l163_10) begin
          _zz_prefixVals_4 = 16'h7e00;
        end else begin
          _zz_prefixVals_4 = prefixVals_3;
        end
      end else begin
        if(when_Fp16Ops_l168_10) begin
          _zz_prefixVals_4 = prefixVals_3;
        end else begin
          if(when_Fp16Ops_l170_10) begin
            _zz_prefixVals_4 = sumElems_4;
          end else begin
            if(when_Fp16Ops_l172_10) begin
              _zz_prefixVals_4 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_10) begin
                _zz_prefixVals_4 = sumElems_4;
              end else begin
                if(when_Fp16Ops_l176_10) begin
                  _zz_prefixVals_4 = prefixVals_3;
                end else begin
                  if(when_Fp16Ops_l222_10) begin
                    _zz_prefixVals_4 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_10) begin
                      _zz_prefixVals_4 = {{_zz_when_Fp16Ops_l214_42,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_10) begin
                        _zz_prefixVals_4 = {_zz_when_Fp16Ops_l214_42,15'h0};
                      end else begin
                        _zz_prefixVals_4 = {{_zz_when_Fp16Ops_l214_42,_zz__zz_prefixVals_4},_zz_prefixVals_4_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_39 = {1'b1,prefixVals_3[9 : 0]};
  assign _zz_when_Fp16Ops_l214_40 = {1'b1,sumElems_4[9 : 0]};
  assign _zz_when_Fp16Ops_l214_41 = ((_zz_when_Fp16Ops_l203_39 < _zz_when_Fp16Ops_l203_40) || ((_zz_when_Fp16Ops_l203_40 == _zz_when_Fp16Ops_l203_39) && (_zz_when_Fp16Ops_l214_39 < _zz_when_Fp16Ops_l214_40)));
  assign _zz_when_Fp16Ops_l214_42 = (_zz_when_Fp16Ops_l214_41 ? _zz_when_Fp16Ops_l163_21 : _zz_when_Fp16Ops_l163_20);
  assign _zz_when_Fp16Ops_l203_41 = (_zz_when_Fp16Ops_l214_41 ? _zz_when_Fp16Ops_l203_40 : _zz_when_Fp16Ops_l203_39);
  assign _zz_when_Fp16Ops_l203_42 = (_zz_when_Fp16Ops_l203_41 - (_zz_when_Fp16Ops_l214_41 ? _zz_when_Fp16Ops_l203_39 : _zz_when_Fp16Ops_l203_40));
  assign _zz_when_Fp16Ops_l222_30 = {(_zz_when_Fp16Ops_l214_41 ? _zz_when_Fp16Ops_l214_40 : _zz_when_Fp16Ops_l214_39),2'b00};
  assign when_Fp16Ops_l203_10 = (5'h0d <= _zz_when_Fp16Ops_l203_42);
  always @(*) begin
    if(when_Fp16Ops_l203_10) begin
      _zz_when_Fp16Ops_l222_31 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_31 = ({(_zz_when_Fp16Ops_l214_41 ? _zz_when_Fp16Ops_l214_39 : _zz_when_Fp16Ops_l214_40),2'b00} >>> _zz_when_Fp16Ops_l203_42);
    end
  end

  assign when_Fp16Ops_l214_10 = (_zz_when_Fp16Ops_l214_42 != (_zz_when_Fp16Ops_l214_41 ? _zz_when_Fp16Ops_l163_20 : _zz_when_Fp16Ops_l163_21));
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
  assign _zz_when_Fp16Ops_l294_9 = ($signed(_zz__zz_when_Fp16Ops_l294_9) + $signed(_zz__zz_when_Fp16Ops_l294_9_6));
  always @(*) begin
    if(when_Fp16Ops_l288_10) begin
      _zz_prefixVals_4_1 = 10'h0;
    end else begin
      _zz_prefixVals_4_1 = _zz_when_Fp16Ops_l288_21[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_10 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_9));
  assign when_Fp16Ops_l296_10 = ($signed(_zz_when_Fp16Ops_l294_9) <= $signed(8'h0));
  assign when_Fp16Ops_l162_10 = (when_Fp16Ops_l168_10 && when_Fp16Ops_l170_10);
  assign when_Fp16Ops_l172_10 = (when_Fp16Ops_l174_10 && when_Fp16Ops_l176_10);
  assign prefixVals_4 = (valid_4 ? _zz_prefixVals_4 : prefixVals_3);
  assign _zz_when_Fp16Ops_l163_22 = prefixVals_4[15];
  assign _zz_when_Fp16Ops_l163_23 = sumElems_5[15];
  assign _zz_when_Fp16Ops_l203_43 = prefixVals_4[14 : 10];
  assign _zz_when_Fp16Ops_l203_44 = sumElems_5[14 : 10];
  assign when_Fp16Ops_l174_11 = (prefixVals_4[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_11 = (sumElems_5[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_11 = ((prefixVals_4[14 : 10] == 5'h1f) && (prefixVals_4[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_11 = ((sumElems_5[14 : 10] == 5'h1f) && (sumElems_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_11 = (((prefixVals_4[14 : 10] == 5'h1f) && (prefixVals_4[9 : 0] != 10'h0)) || ((sumElems_5[14 : 10] == 5'h1f) && (sumElems_5[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_11) begin
      _zz_prefixVals_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_11) begin
        if(when_Fp16Ops_l163_11) begin
          _zz_prefixVals_5 = 16'h7e00;
        end else begin
          _zz_prefixVals_5 = prefixVals_4;
        end
      end else begin
        if(when_Fp16Ops_l168_11) begin
          _zz_prefixVals_5 = prefixVals_4;
        end else begin
          if(when_Fp16Ops_l170_11) begin
            _zz_prefixVals_5 = sumElems_5;
          end else begin
            if(when_Fp16Ops_l172_11) begin
              _zz_prefixVals_5 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_11) begin
                _zz_prefixVals_5 = sumElems_5;
              end else begin
                if(when_Fp16Ops_l176_11) begin
                  _zz_prefixVals_5 = prefixVals_4;
                end else begin
                  if(when_Fp16Ops_l222_11) begin
                    _zz_prefixVals_5 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_11) begin
                      _zz_prefixVals_5 = {{_zz_when_Fp16Ops_l214_46,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_11) begin
                        _zz_prefixVals_5 = {_zz_when_Fp16Ops_l214_46,15'h0};
                      end else begin
                        _zz_prefixVals_5 = {{_zz_when_Fp16Ops_l214_46,_zz__zz_prefixVals_5},_zz_prefixVals_5_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_43 = {1'b1,prefixVals_4[9 : 0]};
  assign _zz_when_Fp16Ops_l214_44 = {1'b1,sumElems_5[9 : 0]};
  assign _zz_when_Fp16Ops_l214_45 = ((_zz_when_Fp16Ops_l203_43 < _zz_when_Fp16Ops_l203_44) || ((_zz_when_Fp16Ops_l203_44 == _zz_when_Fp16Ops_l203_43) && (_zz_when_Fp16Ops_l214_43 < _zz_when_Fp16Ops_l214_44)));
  assign _zz_when_Fp16Ops_l214_46 = (_zz_when_Fp16Ops_l214_45 ? _zz_when_Fp16Ops_l163_23 : _zz_when_Fp16Ops_l163_22);
  assign _zz_when_Fp16Ops_l203_45 = (_zz_when_Fp16Ops_l214_45 ? _zz_when_Fp16Ops_l203_44 : _zz_when_Fp16Ops_l203_43);
  assign _zz_when_Fp16Ops_l203_46 = (_zz_when_Fp16Ops_l203_45 - (_zz_when_Fp16Ops_l214_45 ? _zz_when_Fp16Ops_l203_43 : _zz_when_Fp16Ops_l203_44));
  assign _zz_when_Fp16Ops_l222_33 = {(_zz_when_Fp16Ops_l214_45 ? _zz_when_Fp16Ops_l214_44 : _zz_when_Fp16Ops_l214_43),2'b00};
  assign when_Fp16Ops_l203_11 = (5'h0d <= _zz_when_Fp16Ops_l203_46);
  always @(*) begin
    if(when_Fp16Ops_l203_11) begin
      _zz_when_Fp16Ops_l222_34 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_34 = ({(_zz_when_Fp16Ops_l214_45 ? _zz_when_Fp16Ops_l214_43 : _zz_when_Fp16Ops_l214_44),2'b00} >>> _zz_when_Fp16Ops_l203_46);
    end
  end

  assign when_Fp16Ops_l214_11 = (_zz_when_Fp16Ops_l214_46 != (_zz_when_Fp16Ops_l214_45 ? _zz_when_Fp16Ops_l163_22 : _zz_when_Fp16Ops_l163_23));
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
  assign _zz_when_Fp16Ops_l294_10 = ($signed(_zz__zz_when_Fp16Ops_l294_10) + $signed(_zz__zz_when_Fp16Ops_l294_10_6));
  always @(*) begin
    if(when_Fp16Ops_l288_11) begin
      _zz_prefixVals_5_1 = 10'h0;
    end else begin
      _zz_prefixVals_5_1 = _zz_when_Fp16Ops_l288_23[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_11 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_10));
  assign when_Fp16Ops_l296_11 = ($signed(_zz_when_Fp16Ops_l294_10) <= $signed(8'h0));
  assign when_Fp16Ops_l162_11 = (when_Fp16Ops_l168_11 && when_Fp16Ops_l170_11);
  assign when_Fp16Ops_l172_11 = (when_Fp16Ops_l174_11 && when_Fp16Ops_l176_11);
  assign prefixVals_5 = (valid_5 ? _zz_prefixVals_5 : prefixVals_4);
  assign _zz_when_Fp16Ops_l163_24 = prefixVals_5[15];
  assign _zz_when_Fp16Ops_l163_25 = sumElems_6[15];
  assign _zz_when_Fp16Ops_l203_47 = prefixVals_5[14 : 10];
  assign _zz_when_Fp16Ops_l203_48 = sumElems_6[14 : 10];
  assign when_Fp16Ops_l174_12 = (prefixVals_5[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_12 = (sumElems_6[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_12 = ((prefixVals_5[14 : 10] == 5'h1f) && (prefixVals_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_12 = ((sumElems_6[14 : 10] == 5'h1f) && (sumElems_6[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_12 = (((prefixVals_5[14 : 10] == 5'h1f) && (prefixVals_5[9 : 0] != 10'h0)) || ((sumElems_6[14 : 10] == 5'h1f) && (sumElems_6[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_12) begin
      _zz_prefixVals_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_12) begin
        if(when_Fp16Ops_l163_12) begin
          _zz_prefixVals_6 = 16'h7e00;
        end else begin
          _zz_prefixVals_6 = prefixVals_5;
        end
      end else begin
        if(when_Fp16Ops_l168_12) begin
          _zz_prefixVals_6 = prefixVals_5;
        end else begin
          if(when_Fp16Ops_l170_12) begin
            _zz_prefixVals_6 = sumElems_6;
          end else begin
            if(when_Fp16Ops_l172_12) begin
              _zz_prefixVals_6 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_12) begin
                _zz_prefixVals_6 = sumElems_6;
              end else begin
                if(when_Fp16Ops_l176_12) begin
                  _zz_prefixVals_6 = prefixVals_5;
                end else begin
                  if(when_Fp16Ops_l222_12) begin
                    _zz_prefixVals_6 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_12) begin
                      _zz_prefixVals_6 = {{_zz_when_Fp16Ops_l214_50,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_12) begin
                        _zz_prefixVals_6 = {_zz_when_Fp16Ops_l214_50,15'h0};
                      end else begin
                        _zz_prefixVals_6 = {{_zz_when_Fp16Ops_l214_50,_zz__zz_prefixVals_6},_zz_prefixVals_6_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_47 = {1'b1,prefixVals_5[9 : 0]};
  assign _zz_when_Fp16Ops_l214_48 = {1'b1,sumElems_6[9 : 0]};
  assign _zz_when_Fp16Ops_l214_49 = ((_zz_when_Fp16Ops_l203_47 < _zz_when_Fp16Ops_l203_48) || ((_zz_when_Fp16Ops_l203_48 == _zz_when_Fp16Ops_l203_47) && (_zz_when_Fp16Ops_l214_47 < _zz_when_Fp16Ops_l214_48)));
  assign _zz_when_Fp16Ops_l214_50 = (_zz_when_Fp16Ops_l214_49 ? _zz_when_Fp16Ops_l163_25 : _zz_when_Fp16Ops_l163_24);
  assign _zz_when_Fp16Ops_l203_49 = (_zz_when_Fp16Ops_l214_49 ? _zz_when_Fp16Ops_l203_48 : _zz_when_Fp16Ops_l203_47);
  assign _zz_when_Fp16Ops_l203_50 = (_zz_when_Fp16Ops_l203_49 - (_zz_when_Fp16Ops_l214_49 ? _zz_when_Fp16Ops_l203_47 : _zz_when_Fp16Ops_l203_48));
  assign _zz_when_Fp16Ops_l222_36 = {(_zz_when_Fp16Ops_l214_49 ? _zz_when_Fp16Ops_l214_48 : _zz_when_Fp16Ops_l214_47),2'b00};
  assign when_Fp16Ops_l203_12 = (5'h0d <= _zz_when_Fp16Ops_l203_50);
  always @(*) begin
    if(when_Fp16Ops_l203_12) begin
      _zz_when_Fp16Ops_l222_37 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_37 = ({(_zz_when_Fp16Ops_l214_49 ? _zz_when_Fp16Ops_l214_47 : _zz_when_Fp16Ops_l214_48),2'b00} >>> _zz_when_Fp16Ops_l203_50);
    end
  end

  assign when_Fp16Ops_l214_12 = (_zz_when_Fp16Ops_l214_50 != (_zz_when_Fp16Ops_l214_49 ? _zz_when_Fp16Ops_l163_24 : _zz_when_Fp16Ops_l163_25));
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
  assign _zz_when_Fp16Ops_l294_11 = ($signed(_zz__zz_when_Fp16Ops_l294_11) + $signed(_zz__zz_when_Fp16Ops_l294_11_6));
  always @(*) begin
    if(when_Fp16Ops_l288_12) begin
      _zz_prefixVals_6_1 = 10'h0;
    end else begin
      _zz_prefixVals_6_1 = _zz_when_Fp16Ops_l288_25[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_12 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_11));
  assign when_Fp16Ops_l296_12 = ($signed(_zz_when_Fp16Ops_l294_11) <= $signed(8'h0));
  assign when_Fp16Ops_l162_12 = (when_Fp16Ops_l168_12 && when_Fp16Ops_l170_12);
  assign when_Fp16Ops_l172_12 = (when_Fp16Ops_l174_12 && when_Fp16Ops_l176_12);
  assign prefixVals_6 = (valid_6 ? _zz_prefixVals_6 : prefixVals_5);
  assign _zz_when_Fp16Ops_l163_26 = prefixVals_6[15];
  assign _zz_when_Fp16Ops_l163_27 = sumElems_7[15];
  assign _zz_when_Fp16Ops_l203_51 = prefixVals_6[14 : 10];
  assign _zz_when_Fp16Ops_l203_52 = sumElems_7[14 : 10];
  assign when_Fp16Ops_l174_13 = (prefixVals_6[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_13 = (sumElems_7[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_13 = ((prefixVals_6[14 : 10] == 5'h1f) && (prefixVals_6[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_13 = ((sumElems_7[14 : 10] == 5'h1f) && (sumElems_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_13 = (((prefixVals_6[14 : 10] == 5'h1f) && (prefixVals_6[9 : 0] != 10'h0)) || ((sumElems_7[14 : 10] == 5'h1f) && (sumElems_7[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_13) begin
      _zz_prefixVals_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_13) begin
        if(when_Fp16Ops_l163_13) begin
          _zz_prefixVals_7 = 16'h7e00;
        end else begin
          _zz_prefixVals_7 = prefixVals_6;
        end
      end else begin
        if(when_Fp16Ops_l168_13) begin
          _zz_prefixVals_7 = prefixVals_6;
        end else begin
          if(when_Fp16Ops_l170_13) begin
            _zz_prefixVals_7 = sumElems_7;
          end else begin
            if(when_Fp16Ops_l172_13) begin
              _zz_prefixVals_7 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_13) begin
                _zz_prefixVals_7 = sumElems_7;
              end else begin
                if(when_Fp16Ops_l176_13) begin
                  _zz_prefixVals_7 = prefixVals_6;
                end else begin
                  if(when_Fp16Ops_l222_13) begin
                    _zz_prefixVals_7 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_13) begin
                      _zz_prefixVals_7 = {{_zz_when_Fp16Ops_l214_54,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_13) begin
                        _zz_prefixVals_7 = {_zz_when_Fp16Ops_l214_54,15'h0};
                      end else begin
                        _zz_prefixVals_7 = {{_zz_when_Fp16Ops_l214_54,_zz__zz_prefixVals_7},_zz_prefixVals_7_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_51 = {1'b1,prefixVals_6[9 : 0]};
  assign _zz_when_Fp16Ops_l214_52 = {1'b1,sumElems_7[9 : 0]};
  assign _zz_when_Fp16Ops_l214_53 = ((_zz_when_Fp16Ops_l203_51 < _zz_when_Fp16Ops_l203_52) || ((_zz_when_Fp16Ops_l203_52 == _zz_when_Fp16Ops_l203_51) && (_zz_when_Fp16Ops_l214_51 < _zz_when_Fp16Ops_l214_52)));
  assign _zz_when_Fp16Ops_l214_54 = (_zz_when_Fp16Ops_l214_53 ? _zz_when_Fp16Ops_l163_27 : _zz_when_Fp16Ops_l163_26);
  assign _zz_when_Fp16Ops_l203_53 = (_zz_when_Fp16Ops_l214_53 ? _zz_when_Fp16Ops_l203_52 : _zz_when_Fp16Ops_l203_51);
  assign _zz_when_Fp16Ops_l203_54 = (_zz_when_Fp16Ops_l203_53 - (_zz_when_Fp16Ops_l214_53 ? _zz_when_Fp16Ops_l203_51 : _zz_when_Fp16Ops_l203_52));
  assign _zz_when_Fp16Ops_l222_39 = {(_zz_when_Fp16Ops_l214_53 ? _zz_when_Fp16Ops_l214_52 : _zz_when_Fp16Ops_l214_51),2'b00};
  assign when_Fp16Ops_l203_13 = (5'h0d <= _zz_when_Fp16Ops_l203_54);
  always @(*) begin
    if(when_Fp16Ops_l203_13) begin
      _zz_when_Fp16Ops_l222_40 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_40 = ({(_zz_when_Fp16Ops_l214_53 ? _zz_when_Fp16Ops_l214_51 : _zz_when_Fp16Ops_l214_52),2'b00} >>> _zz_when_Fp16Ops_l203_54);
    end
  end

  assign when_Fp16Ops_l214_13 = (_zz_when_Fp16Ops_l214_54 != (_zz_when_Fp16Ops_l214_53 ? _zz_when_Fp16Ops_l163_26 : _zz_when_Fp16Ops_l163_27));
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
  assign _zz_when_Fp16Ops_l294_12 = ($signed(_zz__zz_when_Fp16Ops_l294_12) + $signed(_zz__zz_when_Fp16Ops_l294_12_6));
  always @(*) begin
    if(when_Fp16Ops_l288_13) begin
      _zz_prefixVals_7_1 = 10'h0;
    end else begin
      _zz_prefixVals_7_1 = _zz_when_Fp16Ops_l288_27[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_13 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_12));
  assign when_Fp16Ops_l296_13 = ($signed(_zz_when_Fp16Ops_l294_12) <= $signed(8'h0));
  assign when_Fp16Ops_l162_13 = (when_Fp16Ops_l168_13 && when_Fp16Ops_l170_13);
  assign when_Fp16Ops_l172_13 = (when_Fp16Ops_l174_13 && when_Fp16Ops_l176_13);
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

  assign io_done = io_start;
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

  assign io_result = {_zz_io_result,resultVal};
  assign io_prefix_out = prefixOut;

endmodule
