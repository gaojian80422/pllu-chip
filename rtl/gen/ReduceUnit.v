// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : ReduceUnit
// Git hash  : cd22535bf768266af2545b660eb5458f2bbb8f37

`timescale 1ns/1ps

module ReduceUnit (
  input  wire          io_start,
  input  wire [2:0]    io_op,
  input  wire [3:0]    io_length,
  input  wire          io_fp32_accum,
  input  wire [127:0]  io_in_data,
  output wire          io_done,
  output wire [31:0]   io_result,
  output wire [127:0]  io_prefix_out,
  input  wire          clk,
  input  wire          reset
);

  wire       [4:0]    _zz__zz_maxVal0_0_4;
  wire       [4:0]    _zz__zz_maxVal0_0_4_1;
  wire       [9:0]    _zz__zz_maxVal0_0_4_2;
  wire       [9:0]    _zz__zz_maxVal0_0_4_3;
  wire       [4:0]    _zz__zz_maxVal0_0_4_4;
  wire       [4:0]    _zz__zz_maxVal0_0_4_5;
  wire       [9:0]    _zz__zz_maxVal0_0_4_6;
  wire       [9:0]    _zz__zz_maxVal0_0_4_7;
  wire                _zz__zz_maxVal0_0_4_8;
  wire                _zz__zz_maxVal0_0_4_9;
  wire                _zz__zz_maxVal0_0_4_10;
  wire                _zz__zz_maxVal0_0_4_11;
  wire       [4:0]    _zz__zz_maxVal0_1_4;
  wire       [4:0]    _zz__zz_maxVal0_1_4_1;
  wire       [9:0]    _zz__zz_maxVal0_1_4_2;
  wire       [9:0]    _zz__zz_maxVal0_1_4_3;
  wire       [4:0]    _zz__zz_maxVal0_1_4_4;
  wire       [4:0]    _zz__zz_maxVal0_1_4_5;
  wire       [9:0]    _zz__zz_maxVal0_1_4_6;
  wire       [9:0]    _zz__zz_maxVal0_1_4_7;
  wire                _zz__zz_maxVal0_1_4_8;
  wire                _zz__zz_maxVal0_1_4_9;
  wire                _zz__zz_maxVal0_1_4_10;
  wire                _zz__zz_maxVal0_1_4_11;
  wire       [4:0]    _zz__zz_maxVal0_2_4;
  wire       [4:0]    _zz__zz_maxVal0_2_4_1;
  wire       [9:0]    _zz__zz_maxVal0_2_4_2;
  wire       [9:0]    _zz__zz_maxVal0_2_4_3;
  wire       [4:0]    _zz__zz_maxVal0_2_4_4;
  wire       [4:0]    _zz__zz_maxVal0_2_4_5;
  wire       [9:0]    _zz__zz_maxVal0_2_4_6;
  wire       [9:0]    _zz__zz_maxVal0_2_4_7;
  wire                _zz__zz_maxVal0_2_4_8;
  wire                _zz__zz_maxVal0_2_4_9;
  wire                _zz__zz_maxVal0_2_4_10;
  wire                _zz__zz_maxVal0_2_4_11;
  wire       [4:0]    _zz__zz_maxVal0_3_4;
  wire       [4:0]    _zz__zz_maxVal0_3_4_1;
  wire       [9:0]    _zz__zz_maxVal0_3_4_2;
  wire       [9:0]    _zz__zz_maxVal0_3_4_3;
  wire       [4:0]    _zz__zz_maxVal0_3_4_4;
  wire       [4:0]    _zz__zz_maxVal0_3_4_5;
  wire       [9:0]    _zz__zz_maxVal0_3_4_6;
  wire       [9:0]    _zz__zz_maxVal0_3_4_7;
  wire                _zz__zz_maxVal0_3_4_8;
  wire                _zz__zz_maxVal0_3_4_9;
  wire                _zz__zz_maxVal0_3_4_10;
  wire                _zz__zz_maxVal0_3_4_11;
  wire       [4:0]    _zz__zz_maxVal1_0_4;
  wire       [4:0]    _zz__zz_maxVal1_0_4_1;
  wire       [9:0]    _zz__zz_maxVal1_0_4_2;
  wire       [9:0]    _zz__zz_maxVal1_0_4_3;
  wire       [4:0]    _zz__zz_maxVal1_0_4_4;
  wire       [4:0]    _zz__zz_maxVal1_0_4_5;
  wire       [9:0]    _zz__zz_maxVal1_0_4_6;
  wire       [9:0]    _zz__zz_maxVal1_0_4_7;
  wire                _zz__zz_maxVal1_0_4_8;
  wire                _zz__zz_maxVal1_0_4_9;
  wire                _zz__zz_maxVal1_0_4_10;
  wire                _zz__zz_maxVal1_0_4_11;
  wire       [4:0]    _zz__zz_maxVal1_1_4;
  wire       [4:0]    _zz__zz_maxVal1_1_4_1;
  wire       [9:0]    _zz__zz_maxVal1_1_4_2;
  wire       [9:0]    _zz__zz_maxVal1_1_4_3;
  wire       [4:0]    _zz__zz_maxVal1_1_4_4;
  wire       [4:0]    _zz__zz_maxVal1_1_4_5;
  wire       [9:0]    _zz__zz_maxVal1_1_4_6;
  wire       [9:0]    _zz__zz_maxVal1_1_4_7;
  wire                _zz__zz_maxVal1_1_4_8;
  wire                _zz__zz_maxVal1_1_4_9;
  wire                _zz__zz_maxVal1_1_4_10;
  wire                _zz__zz_maxVal1_1_4_11;
  wire       [4:0]    _zz_maxAGtB_4;
  wire       [4:0]    _zz_maxAGtB_5;
  wire       [9:0]    _zz_maxAGtB_6;
  wire       [9:0]    _zz_maxAGtB_7;
  wire       [4:0]    _zz_maxAGtB_8;
  wire       [4:0]    _zz_maxAGtB_9;
  wire       [9:0]    _zz_maxAGtB_10;
  wire       [9:0]    _zz_maxAGtB_11;
  wire                _zz_maxAGtB_12;
  wire                _zz_maxAGtB_13;
  wire                _zz_maxAGtB_14;
  wire                _zz_maxAGtB_15;
  wire       [4:0]    _zz__zz_minVal0_0_4;
  wire       [4:0]    _zz__zz_minVal0_0_4_1;
  wire       [9:0]    _zz__zz_minVal0_0_4_2;
  wire       [9:0]    _zz__zz_minVal0_0_4_3;
  wire       [4:0]    _zz__zz_minVal0_0_4_4;
  wire       [4:0]    _zz__zz_minVal0_0_4_5;
  wire       [9:0]    _zz__zz_minVal0_0_4_6;
  wire       [9:0]    _zz__zz_minVal0_0_4_7;
  wire                _zz__zz_minVal0_0_4_8;
  wire                _zz__zz_minVal0_0_4_9;
  wire                _zz__zz_minVal0_0_4_10;
  wire                _zz__zz_minVal0_0_4_11;
  wire       [4:0]    _zz__zz_minVal0_1_4;
  wire       [4:0]    _zz__zz_minVal0_1_4_1;
  wire       [9:0]    _zz__zz_minVal0_1_4_2;
  wire       [9:0]    _zz__zz_minVal0_1_4_3;
  wire       [4:0]    _zz__zz_minVal0_1_4_4;
  wire       [4:0]    _zz__zz_minVal0_1_4_5;
  wire       [9:0]    _zz__zz_minVal0_1_4_6;
  wire       [9:0]    _zz__zz_minVal0_1_4_7;
  wire                _zz__zz_minVal0_1_4_8;
  wire                _zz__zz_minVal0_1_4_9;
  wire                _zz__zz_minVal0_1_4_10;
  wire                _zz__zz_minVal0_1_4_11;
  wire       [4:0]    _zz__zz_minVal0_2_4;
  wire       [4:0]    _zz__zz_minVal0_2_4_1;
  wire       [9:0]    _zz__zz_minVal0_2_4_2;
  wire       [9:0]    _zz__zz_minVal0_2_4_3;
  wire       [4:0]    _zz__zz_minVal0_2_4_4;
  wire       [4:0]    _zz__zz_minVal0_2_4_5;
  wire       [9:0]    _zz__zz_minVal0_2_4_6;
  wire       [9:0]    _zz__zz_minVal0_2_4_7;
  wire                _zz__zz_minVal0_2_4_8;
  wire                _zz__zz_minVal0_2_4_9;
  wire                _zz__zz_minVal0_2_4_10;
  wire                _zz__zz_minVal0_2_4_11;
  wire       [4:0]    _zz__zz_minVal0_3_4;
  wire       [4:0]    _zz__zz_minVal0_3_4_1;
  wire       [9:0]    _zz__zz_minVal0_3_4_2;
  wire       [9:0]    _zz__zz_minVal0_3_4_3;
  wire       [4:0]    _zz__zz_minVal0_3_4_4;
  wire       [4:0]    _zz__zz_minVal0_3_4_5;
  wire       [9:0]    _zz__zz_minVal0_3_4_6;
  wire       [9:0]    _zz__zz_minVal0_3_4_7;
  wire                _zz__zz_minVal0_3_4_8;
  wire                _zz__zz_minVal0_3_4_9;
  wire                _zz__zz_minVal0_3_4_10;
  wire                _zz__zz_minVal0_3_4_11;
  wire       [4:0]    _zz__zz_minVal1_0_4;
  wire       [4:0]    _zz__zz_minVal1_0_4_1;
  wire       [9:0]    _zz__zz_minVal1_0_4_2;
  wire       [9:0]    _zz__zz_minVal1_0_4_3;
  wire       [4:0]    _zz__zz_minVal1_0_4_4;
  wire       [4:0]    _zz__zz_minVal1_0_4_5;
  wire       [9:0]    _zz__zz_minVal1_0_4_6;
  wire       [9:0]    _zz__zz_minVal1_0_4_7;
  wire                _zz__zz_minVal1_0_4_8;
  wire                _zz__zz_minVal1_0_4_9;
  wire                _zz__zz_minVal1_0_4_10;
  wire                _zz__zz_minVal1_0_4_11;
  wire       [4:0]    _zz__zz_minVal1_1_4;
  wire       [4:0]    _zz__zz_minVal1_1_4_1;
  wire       [9:0]    _zz__zz_minVal1_1_4_2;
  wire       [9:0]    _zz__zz_minVal1_1_4_3;
  wire       [4:0]    _zz__zz_minVal1_1_4_4;
  wire       [4:0]    _zz__zz_minVal1_1_4_5;
  wire       [9:0]    _zz__zz_minVal1_1_4_6;
  wire       [9:0]    _zz__zz_minVal1_1_4_7;
  wire                _zz__zz_minVal1_1_4_8;
  wire                _zz__zz_minVal1_1_4_9;
  wire                _zz__zz_minVal1_1_4_10;
  wire                _zz__zz_minVal1_1_4_11;
  wire       [4:0]    _zz_minBGtA_4;
  wire       [4:0]    _zz_minBGtA_5;
  wire       [9:0]    _zz_minBGtA_6;
  wire       [9:0]    _zz_minBGtA_7;
  wire       [4:0]    _zz_minBGtA_8;
  wire       [4:0]    _zz_minBGtA_9;
  wire       [9:0]    _zz_minBGtA_10;
  wire       [9:0]    _zz_minBGtA_11;
  wire                _zz_minBGtA_12;
  wire                _zz_minBGtA_13;
  wire                _zz_minBGtA_14;
  wire                _zz_minBGtA_15;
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
  wire       [4:0]    _zz__zz_sumL0_fp16_0;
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
  wire       [4:0]    _zz__zz_sumL0_fp16_1;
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
  wire       [4:0]    _zz__zz_sumL0_fp16_2;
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
  wire       [4:0]    _zz__zz_sumL0_fp16_3;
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
  wire       [4:0]    _zz__zz_sumL1_fp16_0;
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
  wire       [4:0]    _zz__zz_sumL1_fp16_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_20;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_20_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_20_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_20_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_13_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_13_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_13_3;
  wire       [7:0]    _zz__zz_sumResult_fp16_4;
  wire       [7:0]    _zz__zz_sumResult_fp16_4_1;
  wire       [7:0]    _zz__zz_sumResult_fp16_4_2;
  wire       [7:0]    _zz__zz_sumResult_fp16_4_3;
  wire       [7:0]    _zz__zz_sumResult_fp16_4_4;
  wire       [7:0]    _zz__zz_sumResult_fp16_4_5;
  wire       [7:0]    _zz__zz_sumResult_fp16_4_6;
  wire       [7:0]    _zz__zz_sumResult_fp16_4_7;
  wire       [0:0]    _zz__zz_sumResult_fp16_4_8;
  wire       [4:0]    _zz_sumResult_fp16_6;
  wire       [7:0]    _zz__zz_sumElems32_0_1;
  wire       [7:0]    _zz__zz_sumElems32_1_1;
  wire       [7:0]    _zz__zz_sumElems32_2_1;
  wire       [7:0]    _zz__zz_sumElems32_3_1;
  wire       [7:0]    _zz__zz_sumElems32_4_1;
  wire       [7:0]    _zz__zz_sumElems32_5_1;
  wire       [7:0]    _zz__zz_sumElems32_6_1;
  wire       [7:0]    _zz__zz_sumElems32_7_1;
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
  wire       [7:0]    _zz__zz_sumL0_fp32_0;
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
  wire       [7:0]    _zz__zz_sumL0_fp32_1;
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
  wire       [7:0]    _zz__zz_sumL0_fp32_2;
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
  wire       [7:0]    _zz__zz_sumL0_fp32_3;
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
  wire       [7:0]    _zz__zz_sumL1_fp32_0;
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
  wire       [7:0]    _zz__zz_sumL1_fp32_1;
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
  wire       [9:0]    _zz__zz_sumResult_fp32_2;
  wire       [9:0]    _zz__zz_sumResult_fp32_2_1;
  wire       [9:0]    _zz__zz_sumResult_fp32_2_2;
  wire       [9:0]    _zz__zz_sumResult_fp32_2_3;
  wire       [9:0]    _zz__zz_sumResult_fp32_2_4;
  wire       [9:0]    _zz__zz_sumResult_fp32_2_5;
  wire       [9:0]    _zz__zz_sumResult_fp32_2_6;
  wire       [9:0]    _zz__zz_sumResult_fp32_2_7;
  wire       [0:0]    _zz__zz_sumResult_fp32_2_8;
  wire       [7:0]    _zz_sumResult_fp32_4;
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
  wire       [4:0]    _zz__zz_sumResult;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_23;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_23_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_23_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_23_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_15;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_15_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_15_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_15_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_6_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_6_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_6_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_6_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_6_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_6_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_6_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_6_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l308_6_9;
  wire       [4:0]    _zz__zz_prefixVals_fp16_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_26;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_26_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_26_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_26_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_17;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_17_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_17_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_17_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_7_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_7_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_7_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_7_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_7_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_7_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_7_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_7_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l308_7_9;
  wire       [4:0]    _zz__zz_prefixVals_fp16_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_29;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_29_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_29_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_29_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_19;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_19_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_19_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_19_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_8_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_8_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_8_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_8_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_8_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_8_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_8_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_8_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l308_8_9;
  wire       [4:0]    _zz__zz_prefixVals_fp16_3;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_32;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_32_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_32_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_32_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_21;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_21_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_21_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_21_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_9_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_9_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_9_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_9_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_9_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_9_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_9_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l308_9_8;
  wire       [4:0]    _zz__zz_prefixVals_fp16_4;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_35;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_35_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_35_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_35_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_23;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_23_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_23_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_23_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_10_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_10_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_10_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_10_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_10_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_10_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_10_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l308_10_8;
  wire       [4:0]    _zz__zz_prefixVals_fp16_5;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_38;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_38_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_38_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_38_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_25;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_25_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_25_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_25_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_11;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_11_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_11_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_11_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_11_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_11_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_11_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_11_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l308_11_8;
  wire       [4:0]    _zz__zz_prefixVals_fp16_6;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_41;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_41_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_41_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_41_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_27;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_27_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_27_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_27_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_12_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_12_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_12_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_12_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_12_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_12_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_12_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l308_12_8;
  wire       [4:0]    _zz__zz_prefixVals_fp16_7;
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
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_6_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_6_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_6_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_6_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_6_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_6_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_6_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_6_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l632_6_9;
  wire       [7:0]    _zz__zz_prefixVals_fp32_1;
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
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_7_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_7_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_7_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_7_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_7_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_7_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_7_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_7_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l632_7_9;
  wire       [7:0]    _zz__zz_prefixVals_fp32_2;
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
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_8_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_8_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_8_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_8_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_8_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_8_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_8_7;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_8_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l632_8_9;
  wire       [7:0]    _zz__zz_prefixVals_fp32_3;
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
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_9;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_9_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_9_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_9_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_9_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_9_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_9_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_9_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l632_9_8;
  wire       [7:0]    _zz__zz_prefixVals_fp32_4;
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
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_10;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_10_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_10_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_10_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_10_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_10_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_10_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l632_10_8;
  wire       [7:0]    _zz__zz_prefixVals_fp32_5;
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
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_11;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_11_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_11_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_11_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_11_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_11_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_11_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_11_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l632_11_8;
  wire       [7:0]    _zz__zz_prefixVals_fp32_6;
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
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_12;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_12_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_12_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_12_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_12_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_12_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_12_6;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l632_12_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l632_12_8;
  wire       [7:0]    _zz__zz_prefixVals_fp32_7;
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
  wire       [4:0]    _zz__zz_prefixOut;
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
  wire       [4:0]    _zz__zz_prefixOut_3;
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
  wire       [4:0]    _zz__zz_prefixOut_6;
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
  wire       [4:0]    _zz__zz_prefixOut_9;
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
  wire       [4:0]    _zz__zz_prefixOut_12;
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
  wire       [4:0]    _zz__zz_prefixOut_15;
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
  wire       [4:0]    _zz__zz_prefixOut_18;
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
  wire       [4:0]    _zz__zz_prefixOut_21;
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
  wire       [15:0]   sumL0_fp16_0;
  wire       [15:0]   sumL0_fp16_1;
  wire       [15:0]   sumL0_fp16_2;
  wire       [15:0]   sumL0_fp16_3;
  wire       [15:0]   _zz_when_Fp16Ops_l188;
  wire       [15:0]   _zz_when_Fp16Ops_l190;
  reg        [15:0]   _zz_sumL0_fp16_0;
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
  reg        [9:0]    _zz_sumL0_fp16_0_1;
  wire                when_Fp16Ops_l308;
  wire                when_Fp16Ops_l310;
  wire                when_Fp16Ops_l176;
  wire                when_Fp16Ops_l186;
  wire       [15:0]   _zz_when_Fp16Ops_l188_1;
  wire       [15:0]   _zz_when_Fp16Ops_l190_1;
  reg        [15:0]   _zz_sumL0_fp16_1;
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
  reg        [9:0]    _zz_sumL0_fp16_1_1;
  wire                when_Fp16Ops_l308_1;
  wire                when_Fp16Ops_l310_1;
  wire                when_Fp16Ops_l176_1;
  wire                when_Fp16Ops_l186_1;
  wire       [15:0]   _zz_when_Fp16Ops_l188_2;
  wire       [15:0]   _zz_when_Fp16Ops_l190_2;
  reg        [15:0]   _zz_sumL0_fp16_2;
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
  reg        [9:0]    _zz_sumL0_fp16_2_1;
  wire                when_Fp16Ops_l308_2;
  wire                when_Fp16Ops_l310_2;
  wire                when_Fp16Ops_l176_2;
  wire                when_Fp16Ops_l186_2;
  wire       [15:0]   _zz_when_Fp16Ops_l188_3;
  wire       [15:0]   _zz_when_Fp16Ops_l190_3;
  reg        [15:0]   _zz_sumL0_fp16_3;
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
  reg        [9:0]    _zz_sumL0_fp16_3_1;
  wire                when_Fp16Ops_l308_3;
  wire                when_Fp16Ops_l310_3;
  wire                when_Fp16Ops_l176_3;
  wire                when_Fp16Ops_l186_3;
  wire       [15:0]   sumL1_fp16_0;
  wire       [15:0]   sumL1_fp16_1;
  wire       [15:0]   _zz_when_Fp16Ops_l188_4;
  wire       [15:0]   _zz_when_Fp16Ops_l190_4;
  reg        [15:0]   _zz_sumL1_fp16_0;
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
  reg        [9:0]    _zz_sumL1_fp16_0_1;
  wire                when_Fp16Ops_l308_4;
  wire                when_Fp16Ops_l310_4;
  wire                when_Fp16Ops_l176_4;
  wire                when_Fp16Ops_l186_4;
  wire       [15:0]   _zz_when_Fp16Ops_l188_5;
  wire       [15:0]   _zz_when_Fp16Ops_l190_5;
  reg        [15:0]   _zz_sumL1_fp16_1;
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
  reg        [9:0]    _zz_sumL1_fp16_1_1;
  wire                when_Fp16Ops_l308_5;
  wire                when_Fp16Ops_l310_5;
  wire                when_Fp16Ops_l176_5;
  wire                when_Fp16Ops_l186_5;
  wire       [15:0]   _zz_sumResult_fp16;
  wire       [15:0]   _zz_sumResult_fp16_1;
  reg        [15:0]   sumResult_fp16;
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
  wire                _zz_sumResult_fp16_2;
  wire       [4:0]    _zz_sumResult_fp16_3;
  wire       [4:0]    _zz_when_Fp16Ops_l217_26;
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
  wire       [7:0]    _zz_sumResult_fp16_4;
  reg        [9:0]    _zz_sumResult_fp16_5;
  wire                when_Fp16Ops_l308_6;
  wire                when_Fp16Ops_l310_6;
  wire                when_Fp16Ops_l176_6;
  wire                when_Fp16Ops_l186_6;
  wire       [31:0]   sumElems32_0;
  wire       [31:0]   sumElems32_1;
  wire       [31:0]   sumElems32_2;
  wire       [31:0]   sumElems32_3;
  wire       [31:0]   sumElems32_4;
  wire       [31:0]   sumElems32_5;
  wire       [31:0]   sumElems32_6;
  wire       [31:0]   sumElems32_7;
  wire       [15:0]   _zz_sumElems32_0;
  wire       [4:0]    _zz_when_Fp16Ops_l473;
  reg        [7:0]    _zz_sumElems32_0_1;
  wire                when_Fp16Ops_l473;
  wire                when_Fp16Ops_l475;
  wire       [15:0]   _zz_sumElems32_1;
  wire       [4:0]    _zz_when_Fp16Ops_l473_1;
  reg        [7:0]    _zz_sumElems32_1_1;
  wire                when_Fp16Ops_l473_1;
  wire                when_Fp16Ops_l475_1;
  wire       [15:0]   _zz_sumElems32_2;
  wire       [4:0]    _zz_when_Fp16Ops_l473_2;
  reg        [7:0]    _zz_sumElems32_2_1;
  wire                when_Fp16Ops_l473_2;
  wire                when_Fp16Ops_l475_2;
  wire       [15:0]   _zz_sumElems32_3;
  wire       [4:0]    _zz_when_Fp16Ops_l473_3;
  reg        [7:0]    _zz_sumElems32_3_1;
  wire                when_Fp16Ops_l473_3;
  wire                when_Fp16Ops_l475_3;
  wire       [15:0]   _zz_sumElems32_4;
  wire       [4:0]    _zz_when_Fp16Ops_l473_4;
  reg        [7:0]    _zz_sumElems32_4_1;
  wire                when_Fp16Ops_l473_4;
  wire                when_Fp16Ops_l475_4;
  wire       [15:0]   _zz_sumElems32_5;
  wire       [4:0]    _zz_when_Fp16Ops_l473_5;
  reg        [7:0]    _zz_sumElems32_5_1;
  wire                when_Fp16Ops_l473_5;
  wire                when_Fp16Ops_l475_5;
  wire       [15:0]   _zz_sumElems32_6;
  wire       [4:0]    _zz_when_Fp16Ops_l473_6;
  reg        [7:0]    _zz_sumElems32_6_1;
  wire                when_Fp16Ops_l473_6;
  wire                when_Fp16Ops_l475_6;
  wire       [15:0]   _zz_sumElems32_7;
  wire       [4:0]    _zz_when_Fp16Ops_l473_7;
  reg        [7:0]    _zz_sumElems32_7_1;
  wire                when_Fp16Ops_l473_7;
  wire                when_Fp16Ops_l475_7;
  wire       [31:0]   sumL0_fp32_0;
  wire       [31:0]   sumL0_fp32_1;
  wire       [31:0]   sumL0_fp32_2;
  wire       [31:0]   sumL0_fp32_3;
  reg        [31:0]   _zz_sumL0_fp32_0;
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
  reg        [22:0]   _zz_sumL0_fp32_0_1;
  wire                when_Fp16Ops_l632;
  wire                when_Fp16Ops_l634;
  wire                when_Fp16Ops_l520;
  wire                when_Fp16Ops_l530;
  reg        [31:0]   _zz_sumL0_fp32_1;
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
  reg        [22:0]   _zz_sumL0_fp32_1_1;
  wire                when_Fp16Ops_l632_1;
  wire                when_Fp16Ops_l634_1;
  wire                when_Fp16Ops_l520_1;
  wire                when_Fp16Ops_l530_1;
  reg        [31:0]   _zz_sumL0_fp32_2;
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
  reg        [22:0]   _zz_sumL0_fp32_2_1;
  wire                when_Fp16Ops_l632_2;
  wire                when_Fp16Ops_l634_2;
  wire                when_Fp16Ops_l520_2;
  wire                when_Fp16Ops_l530_2;
  reg        [31:0]   _zz_sumL0_fp32_3;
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
  reg        [22:0]   _zz_sumL0_fp32_3_1;
  wire                when_Fp16Ops_l632_3;
  wire                when_Fp16Ops_l634_3;
  wire                when_Fp16Ops_l520_3;
  wire                when_Fp16Ops_l530_3;
  wire       [31:0]   sumL1_fp32_0;
  wire       [31:0]   sumL1_fp32_1;
  reg        [31:0]   _zz_sumL1_fp32_0;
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
  reg        [22:0]   _zz_sumL1_fp32_0_1;
  wire                when_Fp16Ops_l632_4;
  wire                when_Fp16Ops_l634_4;
  wire                when_Fp16Ops_l520_4;
  wire                when_Fp16Ops_l530_4;
  reg        [31:0]   _zz_sumL1_fp32_1;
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
  reg        [22:0]   _zz_sumL1_fp32_1_1;
  wire                when_Fp16Ops_l632_5;
  wire                when_Fp16Ops_l634_5;
  wire                when_Fp16Ops_l520_5;
  wire                when_Fp16Ops_l530_5;
  reg        [31:0]   sumResult_fp32;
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
  wire                _zz_sumResult_fp32;
  wire       [7:0]    _zz_sumResult_fp32_1;
  wire       [7:0]    _zz_when_Fp16Ops_l560_26;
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
  wire       [9:0]    _zz_sumResult_fp32_2;
  reg        [22:0]   _zz_sumResult_fp32_3;
  wire                when_Fp16Ops_l632_6;
  wire                when_Fp16Ops_l634_6;
  wire                when_Fp16Ops_l520_6;
  wire                when_Fp16Ops_l530_6;
  reg        [15:0]   _zz_sumResult;
  wire                _zz_sumResult_1;
  wire       [7:0]    _zz_when_Fp16Ops_l665;
  wire       [22:0]   _zz_when_Fp16Ops_l682;
  wire                when_Fp16Ops_l659;
  wire       [10:0]   _zz_when_Fp16Ops_l682_1;
  wire                when_Fp16Ops_l682;
  wire       [9:0]    _zz_when_Fp16Ops_l688;
  reg        [9:0]    _zz_sumResult_2;
  wire                when_Fp16Ops_l688;
  wire                when_Fp16Ops_l691;
  wire                when_Fp16Ops_l661;
  wire                when_Fp16Ops_l663;
  wire                when_Fp16Ops_l665;
  wire       [15:0]   sumResult;
  wire       [15:0]   prefixVals_fp16_0;
  wire       [15:0]   prefixVals_fp16_1;
  wire       [15:0]   prefixVals_fp16_2;
  wire       [15:0]   prefixVals_fp16_3;
  wire       [15:0]   prefixVals_fp16_4;
  wire       [15:0]   prefixVals_fp16_5;
  wire       [15:0]   prefixVals_fp16_6;
  wire       [15:0]   prefixVals_fp16_7;
  wire       [15:0]   _zz_when_Fp16Ops_l188_6;
  wire       [15:0]   _zz_when_Fp16Ops_l190_6;
  reg        [15:0]   _zz_prefixVals_fp16_1;
  wire                _zz_when_Fp16Ops_l177_14;
  wire                _zz_when_Fp16Ops_l177_15;
  wire       [4:0]    _zz_when_Fp16Ops_l217_27;
  wire       [4:0]    _zz_when_Fp16Ops_l217_28;
  wire                when_Fp16Ops_l188_7;
  wire                when_Fp16Ops_l190_7;
  wire                when_Fp16Ops_l182_7;
  wire                when_Fp16Ops_l184_7;
  wire                when_Fp16Ops_l174_7;
  wire                when_Fp16Ops_l177_7;
  wire       [10:0]   _zz_when_Fp16Ops_l228_27;
  wire       [10:0]   _zz_when_Fp16Ops_l228_28;
  wire                _zz_when_Fp16Ops_l228_29;
  wire                _zz_when_Fp16Ops_l228_30;
  wire       [4:0]    _zz_when_Fp16Ops_l217_29;
  wire       [4:0]    _zz_when_Fp16Ops_l217_30;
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
  wire       [7:0]    _zz_when_Fp16Ops_l308_6;
  reg        [9:0]    _zz_prefixVals_fp16_1_1;
  wire                when_Fp16Ops_l308_7;
  wire                when_Fp16Ops_l310_7;
  wire                when_Fp16Ops_l176_7;
  wire                when_Fp16Ops_l186_7;
  wire       [15:0]   _zz_when_Fp16Ops_l188_7;
  wire       [15:0]   _zz_when_Fp16Ops_l190_7;
  reg        [15:0]   _zz_prefixVals_fp16_2;
  wire                _zz_when_Fp16Ops_l177_16;
  wire                _zz_when_Fp16Ops_l177_17;
  wire       [4:0]    _zz_when_Fp16Ops_l217_31;
  wire       [4:0]    _zz_when_Fp16Ops_l217_32;
  wire                when_Fp16Ops_l188_8;
  wire                when_Fp16Ops_l190_8;
  wire                when_Fp16Ops_l182_8;
  wire                when_Fp16Ops_l184_8;
  wire                when_Fp16Ops_l174_8;
  wire                when_Fp16Ops_l177_8;
  wire       [10:0]   _zz_when_Fp16Ops_l228_31;
  wire       [10:0]   _zz_when_Fp16Ops_l228_32;
  wire                _zz_when_Fp16Ops_l228_33;
  wire                _zz_when_Fp16Ops_l228_34;
  wire       [4:0]    _zz_when_Fp16Ops_l217_33;
  wire       [4:0]    _zz_when_Fp16Ops_l217_34;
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
  wire       [7:0]    _zz_when_Fp16Ops_l308_7;
  reg        [9:0]    _zz_prefixVals_fp16_2_1;
  wire                when_Fp16Ops_l308_8;
  wire                when_Fp16Ops_l310_8;
  wire                when_Fp16Ops_l176_8;
  wire                when_Fp16Ops_l186_8;
  wire       [15:0]   _zz_when_Fp16Ops_l188_8;
  wire       [15:0]   _zz_when_Fp16Ops_l190_8;
  reg        [15:0]   _zz_prefixVals_fp16_3;
  wire                _zz_when_Fp16Ops_l177_18;
  wire                _zz_when_Fp16Ops_l177_19;
  wire       [4:0]    _zz_when_Fp16Ops_l217_35;
  wire       [4:0]    _zz_when_Fp16Ops_l217_36;
  wire                when_Fp16Ops_l188_9;
  wire                when_Fp16Ops_l190_9;
  wire                when_Fp16Ops_l182_9;
  wire                when_Fp16Ops_l184_9;
  wire                when_Fp16Ops_l174_9;
  wire                when_Fp16Ops_l177_9;
  wire       [10:0]   _zz_when_Fp16Ops_l228_35;
  wire       [10:0]   _zz_when_Fp16Ops_l228_36;
  wire                _zz_when_Fp16Ops_l228_37;
  wire                _zz_when_Fp16Ops_l228_38;
  wire       [4:0]    _zz_when_Fp16Ops_l217_37;
  wire       [4:0]    _zz_when_Fp16Ops_l217_38;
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
  wire       [7:0]    _zz_when_Fp16Ops_l308_8;
  reg        [9:0]    _zz_prefixVals_fp16_3_1;
  wire                when_Fp16Ops_l308_9;
  wire                when_Fp16Ops_l310_9;
  wire                when_Fp16Ops_l176_9;
  wire                when_Fp16Ops_l186_9;
  wire       [15:0]   _zz_when_Fp16Ops_l188_9;
  wire       [15:0]   _zz_when_Fp16Ops_l190_9;
  reg        [15:0]   _zz_prefixVals_fp16_4;
  wire                _zz_when_Fp16Ops_l177_20;
  wire                _zz_when_Fp16Ops_l177_21;
  wire       [4:0]    _zz_when_Fp16Ops_l217_39;
  wire       [4:0]    _zz_when_Fp16Ops_l217_40;
  wire                when_Fp16Ops_l188_10;
  wire                when_Fp16Ops_l190_10;
  wire                when_Fp16Ops_l182_10;
  wire                when_Fp16Ops_l184_10;
  wire                when_Fp16Ops_l174_10;
  wire                when_Fp16Ops_l177_10;
  wire       [10:0]   _zz_when_Fp16Ops_l228_39;
  wire       [10:0]   _zz_when_Fp16Ops_l228_40;
  wire                _zz_when_Fp16Ops_l228_41;
  wire                _zz_when_Fp16Ops_l228_42;
  wire       [4:0]    _zz_when_Fp16Ops_l217_41;
  wire       [4:0]    _zz_when_Fp16Ops_l217_42;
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
  wire       [7:0]    _zz_when_Fp16Ops_l308_9;
  reg        [9:0]    _zz_prefixVals_fp16_4_1;
  wire                when_Fp16Ops_l308_10;
  wire                when_Fp16Ops_l310_10;
  wire                when_Fp16Ops_l176_10;
  wire                when_Fp16Ops_l186_10;
  wire       [15:0]   _zz_when_Fp16Ops_l188_10;
  wire       [15:0]   _zz_when_Fp16Ops_l190_10;
  reg        [15:0]   _zz_prefixVals_fp16_5;
  wire                _zz_when_Fp16Ops_l177_22;
  wire                _zz_when_Fp16Ops_l177_23;
  wire       [4:0]    _zz_when_Fp16Ops_l217_43;
  wire       [4:0]    _zz_when_Fp16Ops_l217_44;
  wire                when_Fp16Ops_l188_11;
  wire                when_Fp16Ops_l190_11;
  wire                when_Fp16Ops_l182_11;
  wire                when_Fp16Ops_l184_11;
  wire                when_Fp16Ops_l174_11;
  wire                when_Fp16Ops_l177_11;
  wire       [10:0]   _zz_when_Fp16Ops_l228_43;
  wire       [10:0]   _zz_when_Fp16Ops_l228_44;
  wire                _zz_when_Fp16Ops_l228_45;
  wire                _zz_when_Fp16Ops_l228_46;
  wire       [4:0]    _zz_when_Fp16Ops_l217_45;
  wire       [4:0]    _zz_when_Fp16Ops_l217_46;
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
  wire       [7:0]    _zz_when_Fp16Ops_l308_10;
  reg        [9:0]    _zz_prefixVals_fp16_5_1;
  wire                when_Fp16Ops_l308_11;
  wire                when_Fp16Ops_l310_11;
  wire                when_Fp16Ops_l176_11;
  wire                when_Fp16Ops_l186_11;
  wire       [15:0]   _zz_when_Fp16Ops_l188_11;
  wire       [15:0]   _zz_when_Fp16Ops_l190_11;
  reg        [15:0]   _zz_prefixVals_fp16_6;
  wire                _zz_when_Fp16Ops_l177_24;
  wire                _zz_when_Fp16Ops_l177_25;
  wire       [4:0]    _zz_when_Fp16Ops_l217_47;
  wire       [4:0]    _zz_when_Fp16Ops_l217_48;
  wire                when_Fp16Ops_l188_12;
  wire                when_Fp16Ops_l190_12;
  wire                when_Fp16Ops_l182_12;
  wire                when_Fp16Ops_l184_12;
  wire                when_Fp16Ops_l174_12;
  wire                when_Fp16Ops_l177_12;
  wire       [10:0]   _zz_when_Fp16Ops_l228_47;
  wire       [10:0]   _zz_when_Fp16Ops_l228_48;
  wire                _zz_when_Fp16Ops_l228_49;
  wire                _zz_when_Fp16Ops_l228_50;
  wire       [4:0]    _zz_when_Fp16Ops_l217_49;
  wire       [4:0]    _zz_when_Fp16Ops_l217_50;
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
  wire       [7:0]    _zz_when_Fp16Ops_l308_11;
  reg        [9:0]    _zz_prefixVals_fp16_6_1;
  wire                when_Fp16Ops_l308_12;
  wire                when_Fp16Ops_l310_12;
  wire                when_Fp16Ops_l176_12;
  wire                when_Fp16Ops_l186_12;
  wire       [15:0]   _zz_when_Fp16Ops_l188_12;
  wire       [15:0]   _zz_when_Fp16Ops_l190_12;
  reg        [15:0]   _zz_prefixVals_fp16_7;
  wire                _zz_when_Fp16Ops_l177_26;
  wire                _zz_when_Fp16Ops_l177_27;
  wire       [4:0]    _zz_when_Fp16Ops_l217_51;
  wire       [4:0]    _zz_when_Fp16Ops_l217_52;
  wire                when_Fp16Ops_l188_13;
  wire                when_Fp16Ops_l190_13;
  wire                when_Fp16Ops_l182_13;
  wire                when_Fp16Ops_l184_13;
  wire                when_Fp16Ops_l174_13;
  wire                when_Fp16Ops_l177_13;
  wire       [10:0]   _zz_when_Fp16Ops_l228_51;
  wire       [10:0]   _zz_when_Fp16Ops_l228_52;
  wire                _zz_when_Fp16Ops_l228_53;
  wire                _zz_when_Fp16Ops_l228_54;
  wire       [4:0]    _zz_when_Fp16Ops_l217_53;
  wire       [4:0]    _zz_when_Fp16Ops_l217_54;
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
  wire       [7:0]    _zz_when_Fp16Ops_l308_12;
  reg        [9:0]    _zz_prefixVals_fp16_7_1;
  wire                when_Fp16Ops_l308_13;
  wire                when_Fp16Ops_l310_13;
  wire                when_Fp16Ops_l176_13;
  wire                when_Fp16Ops_l186_13;
  wire       [31:0]   prefixVals_fp32_0;
  wire       [31:0]   prefixVals_fp32_1;
  wire       [31:0]   prefixVals_fp32_2;
  wire       [31:0]   prefixVals_fp32_3;
  wire       [31:0]   prefixVals_fp32_4;
  wire       [31:0]   prefixVals_fp32_5;
  wire       [31:0]   prefixVals_fp32_6;
  wire       [31:0]   prefixVals_fp32_7;
  reg        [31:0]   _zz_prefixVals_fp32_1;
  wire                _zz_when_Fp16Ops_l521_14;
  wire                _zz_when_Fp16Ops_l521_15;
  wire       [7:0]    _zz_when_Fp16Ops_l560_27;
  wire       [7:0]    _zz_when_Fp16Ops_l560_28;
  wire                when_Fp16Ops_l532_7;
  wire                when_Fp16Ops_l534_7;
  wire                when_Fp16Ops_l526_7;
  wire                when_Fp16Ops_l528_7;
  wire                when_Fp16Ops_l517_7;
  wire                when_Fp16Ops_l521_7;
  wire       [23:0]   _zz_when_Fp16Ops_l571_27;
  wire       [23:0]   _zz_when_Fp16Ops_l571_28;
  wire                _zz_when_Fp16Ops_l571_29;
  wire                _zz_when_Fp16Ops_l571_30;
  wire       [7:0]    _zz_when_Fp16Ops_l560_29;
  wire       [7:0]    _zz_when_Fp16Ops_l560_30;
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
  wire       [9:0]    _zz_when_Fp16Ops_l632_6;
  reg        [22:0]   _zz_prefixVals_fp32_1_1;
  wire                when_Fp16Ops_l632_7;
  wire                when_Fp16Ops_l634_7;
  wire                when_Fp16Ops_l520_7;
  wire                when_Fp16Ops_l530_7;
  reg        [31:0]   _zz_prefixVals_fp32_2;
  wire                _zz_when_Fp16Ops_l521_16;
  wire                _zz_when_Fp16Ops_l521_17;
  wire       [7:0]    _zz_when_Fp16Ops_l560_31;
  wire       [7:0]    _zz_when_Fp16Ops_l560_32;
  wire                when_Fp16Ops_l532_8;
  wire                when_Fp16Ops_l534_8;
  wire                when_Fp16Ops_l526_8;
  wire                when_Fp16Ops_l528_8;
  wire                when_Fp16Ops_l517_8;
  wire                when_Fp16Ops_l521_8;
  wire       [23:0]   _zz_when_Fp16Ops_l571_31;
  wire       [23:0]   _zz_when_Fp16Ops_l571_32;
  wire                _zz_when_Fp16Ops_l571_33;
  wire                _zz_when_Fp16Ops_l571_34;
  wire       [7:0]    _zz_when_Fp16Ops_l560_33;
  wire       [7:0]    _zz_when_Fp16Ops_l560_34;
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
  wire       [9:0]    _zz_when_Fp16Ops_l632_7;
  reg        [22:0]   _zz_prefixVals_fp32_2_1;
  wire                when_Fp16Ops_l632_8;
  wire                when_Fp16Ops_l634_8;
  wire                when_Fp16Ops_l520_8;
  wire                when_Fp16Ops_l530_8;
  reg        [31:0]   _zz_prefixVals_fp32_3;
  wire                _zz_when_Fp16Ops_l521_18;
  wire                _zz_when_Fp16Ops_l521_19;
  wire       [7:0]    _zz_when_Fp16Ops_l560_35;
  wire       [7:0]    _zz_when_Fp16Ops_l560_36;
  wire                when_Fp16Ops_l532_9;
  wire                when_Fp16Ops_l534_9;
  wire                when_Fp16Ops_l526_9;
  wire                when_Fp16Ops_l528_9;
  wire                when_Fp16Ops_l517_9;
  wire                when_Fp16Ops_l521_9;
  wire       [23:0]   _zz_when_Fp16Ops_l571_35;
  wire       [23:0]   _zz_when_Fp16Ops_l571_36;
  wire                _zz_when_Fp16Ops_l571_37;
  wire                _zz_when_Fp16Ops_l571_38;
  wire       [7:0]    _zz_when_Fp16Ops_l560_37;
  wire       [7:0]    _zz_when_Fp16Ops_l560_38;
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
  wire       [9:0]    _zz_when_Fp16Ops_l632_8;
  reg        [22:0]   _zz_prefixVals_fp32_3_1;
  wire                when_Fp16Ops_l632_9;
  wire                when_Fp16Ops_l634_9;
  wire                when_Fp16Ops_l520_9;
  wire                when_Fp16Ops_l530_9;
  reg        [31:0]   _zz_prefixVals_fp32_4;
  wire                _zz_when_Fp16Ops_l521_20;
  wire                _zz_when_Fp16Ops_l521_21;
  wire       [7:0]    _zz_when_Fp16Ops_l560_39;
  wire       [7:0]    _zz_when_Fp16Ops_l560_40;
  wire                when_Fp16Ops_l532_10;
  wire                when_Fp16Ops_l534_10;
  wire                when_Fp16Ops_l526_10;
  wire                when_Fp16Ops_l528_10;
  wire                when_Fp16Ops_l517_10;
  wire                when_Fp16Ops_l521_10;
  wire       [23:0]   _zz_when_Fp16Ops_l571_39;
  wire       [23:0]   _zz_when_Fp16Ops_l571_40;
  wire                _zz_when_Fp16Ops_l571_41;
  wire                _zz_when_Fp16Ops_l571_42;
  wire       [7:0]    _zz_when_Fp16Ops_l560_41;
  wire       [7:0]    _zz_when_Fp16Ops_l560_42;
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
  wire       [9:0]    _zz_when_Fp16Ops_l632_9;
  reg        [22:0]   _zz_prefixVals_fp32_4_1;
  wire                when_Fp16Ops_l632_10;
  wire                when_Fp16Ops_l634_10;
  wire                when_Fp16Ops_l520_10;
  wire                when_Fp16Ops_l530_10;
  reg        [31:0]   _zz_prefixVals_fp32_5;
  wire                _zz_when_Fp16Ops_l521_22;
  wire                _zz_when_Fp16Ops_l521_23;
  wire       [7:0]    _zz_when_Fp16Ops_l560_43;
  wire       [7:0]    _zz_when_Fp16Ops_l560_44;
  wire                when_Fp16Ops_l532_11;
  wire                when_Fp16Ops_l534_11;
  wire                when_Fp16Ops_l526_11;
  wire                when_Fp16Ops_l528_11;
  wire                when_Fp16Ops_l517_11;
  wire                when_Fp16Ops_l521_11;
  wire       [23:0]   _zz_when_Fp16Ops_l571_43;
  wire       [23:0]   _zz_when_Fp16Ops_l571_44;
  wire                _zz_when_Fp16Ops_l571_45;
  wire                _zz_when_Fp16Ops_l571_46;
  wire       [7:0]    _zz_when_Fp16Ops_l560_45;
  wire       [7:0]    _zz_when_Fp16Ops_l560_46;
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
  wire       [9:0]    _zz_when_Fp16Ops_l632_10;
  reg        [22:0]   _zz_prefixVals_fp32_5_1;
  wire                when_Fp16Ops_l632_11;
  wire                when_Fp16Ops_l634_11;
  wire                when_Fp16Ops_l520_11;
  wire                when_Fp16Ops_l530_11;
  reg        [31:0]   _zz_prefixVals_fp32_6;
  wire                _zz_when_Fp16Ops_l521_24;
  wire                _zz_when_Fp16Ops_l521_25;
  wire       [7:0]    _zz_when_Fp16Ops_l560_47;
  wire       [7:0]    _zz_when_Fp16Ops_l560_48;
  wire                when_Fp16Ops_l532_12;
  wire                when_Fp16Ops_l534_12;
  wire                when_Fp16Ops_l526_12;
  wire                when_Fp16Ops_l528_12;
  wire                when_Fp16Ops_l517_12;
  wire                when_Fp16Ops_l521_12;
  wire       [23:0]   _zz_when_Fp16Ops_l571_47;
  wire       [23:0]   _zz_when_Fp16Ops_l571_48;
  wire                _zz_when_Fp16Ops_l571_49;
  wire                _zz_when_Fp16Ops_l571_50;
  wire       [7:0]    _zz_when_Fp16Ops_l560_49;
  wire       [7:0]    _zz_when_Fp16Ops_l560_50;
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
  wire       [9:0]    _zz_when_Fp16Ops_l632_11;
  reg        [22:0]   _zz_prefixVals_fp32_6_1;
  wire                when_Fp16Ops_l632_12;
  wire                when_Fp16Ops_l634_12;
  wire                when_Fp16Ops_l520_12;
  wire                when_Fp16Ops_l530_12;
  reg        [31:0]   _zz_prefixVals_fp32_7;
  wire                _zz_when_Fp16Ops_l521_26;
  wire                _zz_when_Fp16Ops_l521_27;
  wire       [7:0]    _zz_when_Fp16Ops_l560_51;
  wire       [7:0]    _zz_when_Fp16Ops_l560_52;
  wire                when_Fp16Ops_l532_13;
  wire                when_Fp16Ops_l534_13;
  wire                when_Fp16Ops_l526_13;
  wire                when_Fp16Ops_l528_13;
  wire                when_Fp16Ops_l517_13;
  wire                when_Fp16Ops_l521_13;
  wire       [23:0]   _zz_when_Fp16Ops_l571_51;
  wire       [23:0]   _zz_when_Fp16Ops_l571_52;
  wire                _zz_when_Fp16Ops_l571_53;
  wire                _zz_when_Fp16Ops_l571_54;
  wire       [7:0]    _zz_when_Fp16Ops_l560_53;
  wire       [7:0]    _zz_when_Fp16Ops_l560_54;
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
  wire       [9:0]    _zz_when_Fp16Ops_l632_12;
  reg        [22:0]   _zz_prefixVals_fp32_7_1;
  wire                when_Fp16Ops_l632_13;
  wire                when_Fp16Ops_l634_13;
  wire                when_Fp16Ops_l520_13;
  wire                when_Fp16Ops_l530_13;
  reg        [127:0]  prefixOut;
  reg        [15:0]   _zz_prefixOut;
  wire                _zz_prefixOut_1;
  wire       [7:0]    _zz_when_Fp16Ops_l665_1;
  wire       [22:0]   _zz_when_Fp16Ops_l682_2;
  wire                when_Fp16Ops_l659_1;
  wire       [10:0]   _zz_when_Fp16Ops_l682_3;
  wire                when_Fp16Ops_l682_1;
  wire       [9:0]    _zz_when_Fp16Ops_l688_1;
  reg        [9:0]    _zz_prefixOut_2;
  wire                when_Fp16Ops_l688_1;
  wire                when_Fp16Ops_l691_1;
  wire                when_Fp16Ops_l661_1;
  wire                when_Fp16Ops_l663_1;
  wire                when_Fp16Ops_l665_1;
  reg        [15:0]   _zz_prefixOut_3;
  wire                _zz_prefixOut_4;
  wire       [7:0]    _zz_when_Fp16Ops_l665_2;
  wire       [22:0]   _zz_when_Fp16Ops_l682_4;
  wire                when_Fp16Ops_l659_2;
  wire       [10:0]   _zz_when_Fp16Ops_l682_5;
  wire                when_Fp16Ops_l682_2;
  wire       [9:0]    _zz_when_Fp16Ops_l688_2;
  reg        [9:0]    _zz_prefixOut_5;
  wire                when_Fp16Ops_l688_2;
  wire                when_Fp16Ops_l691_2;
  wire                when_Fp16Ops_l661_2;
  wire                when_Fp16Ops_l663_2;
  wire                when_Fp16Ops_l665_2;
  reg        [15:0]   _zz_prefixOut_6;
  wire                _zz_prefixOut_7;
  wire       [7:0]    _zz_when_Fp16Ops_l665_3;
  wire       [22:0]   _zz_when_Fp16Ops_l682_6;
  wire                when_Fp16Ops_l659_3;
  wire       [10:0]   _zz_when_Fp16Ops_l682_7;
  wire                when_Fp16Ops_l682_3;
  wire       [9:0]    _zz_when_Fp16Ops_l688_3;
  reg        [9:0]    _zz_prefixOut_8;
  wire                when_Fp16Ops_l688_3;
  wire                when_Fp16Ops_l691_3;
  wire                when_Fp16Ops_l661_3;
  wire                when_Fp16Ops_l663_3;
  wire                when_Fp16Ops_l665_3;
  reg        [15:0]   _zz_prefixOut_9;
  wire                _zz_prefixOut_10;
  wire       [7:0]    _zz_when_Fp16Ops_l665_4;
  wire       [22:0]   _zz_when_Fp16Ops_l682_8;
  wire                when_Fp16Ops_l659_4;
  wire       [10:0]   _zz_when_Fp16Ops_l682_9;
  wire                when_Fp16Ops_l682_4;
  wire       [9:0]    _zz_when_Fp16Ops_l688_4;
  reg        [9:0]    _zz_prefixOut_11;
  wire                when_Fp16Ops_l688_4;
  wire                when_Fp16Ops_l691_4;
  wire                when_Fp16Ops_l661_4;
  wire                when_Fp16Ops_l663_4;
  wire                when_Fp16Ops_l665_4;
  reg        [15:0]   _zz_prefixOut_12;
  wire                _zz_prefixOut_13;
  wire       [7:0]    _zz_when_Fp16Ops_l665_5;
  wire       [22:0]   _zz_when_Fp16Ops_l682_10;
  wire                when_Fp16Ops_l659_5;
  wire       [10:0]   _zz_when_Fp16Ops_l682_11;
  wire                when_Fp16Ops_l682_5;
  wire       [9:0]    _zz_when_Fp16Ops_l688_5;
  reg        [9:0]    _zz_prefixOut_14;
  wire                when_Fp16Ops_l688_5;
  wire                when_Fp16Ops_l691_5;
  wire                when_Fp16Ops_l661_5;
  wire                when_Fp16Ops_l663_5;
  wire                when_Fp16Ops_l665_5;
  reg        [15:0]   _zz_prefixOut_15;
  wire                _zz_prefixOut_16;
  wire       [7:0]    _zz_when_Fp16Ops_l665_6;
  wire       [22:0]   _zz_when_Fp16Ops_l682_12;
  wire                when_Fp16Ops_l659_6;
  wire       [10:0]   _zz_when_Fp16Ops_l682_13;
  wire                when_Fp16Ops_l682_6;
  wire       [9:0]    _zz_when_Fp16Ops_l688_6;
  reg        [9:0]    _zz_prefixOut_17;
  wire                when_Fp16Ops_l688_6;
  wire                when_Fp16Ops_l691_6;
  wire                when_Fp16Ops_l661_6;
  wire                when_Fp16Ops_l663_6;
  wire                when_Fp16Ops_l665_6;
  reg        [15:0]   _zz_prefixOut_18;
  wire                _zz_prefixOut_19;
  wire       [7:0]    _zz_when_Fp16Ops_l665_7;
  wire       [22:0]   _zz_when_Fp16Ops_l682_14;
  wire                when_Fp16Ops_l659_7;
  wire       [10:0]   _zz_when_Fp16Ops_l682_15;
  wire                when_Fp16Ops_l682_7;
  wire       [9:0]    _zz_when_Fp16Ops_l688_7;
  reg        [9:0]    _zz_prefixOut_20;
  wire                when_Fp16Ops_l688_7;
  wire                when_Fp16Ops_l691_7;
  wire                when_Fp16Ops_l661_7;
  wire                when_Fp16Ops_l663_7;
  wire                when_Fp16Ops_l665_7;
  reg        [15:0]   _zz_prefixOut_21;
  wire                _zz_prefixOut_22;
  wire       [7:0]    _zz_when_Fp16Ops_l665_8;
  wire       [22:0]   _zz_when_Fp16Ops_l682_16;
  wire                when_Fp16Ops_l659_8;
  wire       [10:0]   _zz_when_Fp16Ops_l682_17;
  wire                when_Fp16Ops_l682_8;
  wire       [9:0]    _zz_when_Fp16Ops_l688_8;
  reg        [9:0]    _zz_prefixOut_23;
  wire                when_Fp16Ops_l688_8;
  wire                when_Fp16Ops_l691_8;
  wire                when_Fp16Ops_l661_8;
  wire                when_Fp16Ops_l663_8;
  wire                when_Fp16Ops_l665_8;
  reg        [15:0]   resultVal;
  reg        [2:0]    resultIdx;
  reg                 doneReg;
  reg        [31:0]   resultReg;
  reg        [127:0]  prefixOutReg;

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
  assign _zz__zz_sumL0_fp16_0 = _zz_when_Fp16Ops_l308[4 : 0];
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
  assign _zz__zz_sumL0_fp16_1 = _zz_when_Fp16Ops_l308_1[4 : 0];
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
  assign _zz__zz_sumL0_fp16_2 = _zz_when_Fp16Ops_l308_2[4 : 0];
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
  assign _zz__zz_sumL0_fp16_3 = _zz_when_Fp16Ops_l308_3[4 : 0];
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
  assign _zz__zz_sumL1_fp16_0 = _zz_when_Fp16Ops_l308_4[4 : 0];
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
  assign _zz__zz_sumL1_fp16_1 = _zz_when_Fp16Ops_l308_5[4 : 0];
  assign _zz__zz_when_Fp16Ops_l236_20 = {1'd0, _zz_when_Fp16Ops_l236_18};
  assign _zz__zz_when_Fp16Ops_l236_20_1 = {1'd0, _zz_when_Fp16Ops_l236_19};
  assign _zz__zz_when_Fp16Ops_l236_20_2 = {1'd0, _zz_when_Fp16Ops_l236_18};
  assign _zz__zz_when_Fp16Ops_l236_20_3 = {1'd0, _zz_when_Fp16Ops_l236_19};
  assign _zz__zz_when_Fp16Ops_l302_13_1 = _zz_when_Fp16Ops_l302_12[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_13 = {1'd0, _zz__zz_when_Fp16Ops_l302_13_1};
  assign _zz__zz_when_Fp16Ops_l302_13_3 = _zz_when_Fp16Ops_l302_12[1];
  assign _zz__zz_when_Fp16Ops_l302_13_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_13_3};
  assign _zz__zz_sumResult_fp16_4 = ($signed(_zz__zz_sumResult_fp16_4_1) - $signed(8'h0c));
  assign _zz__zz_sumResult_fp16_4_1 = ($signed(_zz__zz_sumResult_fp16_4_2) + $signed(_zz__zz_sumResult_fp16_4_4));
  assign _zz__zz_sumResult_fp16_4_2 = _zz__zz_sumResult_fp16_4_3;
  assign _zz__zz_sumResult_fp16_4_3 = {3'd0, _zz_sumResult_fp16_3};
  assign _zz__zz_sumResult_fp16_4_4 = _zz__zz_sumResult_fp16_4_5;
  assign _zz__zz_sumResult_fp16_4_5 = {4'd0, switch_Fp16Ops_l276_6};
  assign _zz__zz_sumResult_fp16_4_6 = _zz__zz_sumResult_fp16_4_7;
  assign _zz__zz_sumResult_fp16_4_8 = when_Fp16Ops_l302_6;
  assign _zz__zz_sumResult_fp16_4_7 = {7'd0, _zz__zz_sumResult_fp16_4_8};
  assign _zz_sumResult_fp16_6 = _zz_sumResult_fp16_4[4 : 0];
  assign _zz__zz_sumElems32_0_1 = {3'd0, _zz_when_Fp16Ops_l473};
  assign _zz__zz_sumElems32_1_1 = {3'd0, _zz_when_Fp16Ops_l473_1};
  assign _zz__zz_sumElems32_2_1 = {3'd0, _zz_when_Fp16Ops_l473_2};
  assign _zz__zz_sumElems32_3_1 = {3'd0, _zz_when_Fp16Ops_l473_3};
  assign _zz__zz_sumElems32_4_1 = {3'd0, _zz_when_Fp16Ops_l473_4};
  assign _zz__zz_sumElems32_5_1 = {3'd0, _zz_when_Fp16Ops_l473_5};
  assign _zz__zz_sumElems32_6_1 = {3'd0, _zz_when_Fp16Ops_l473_6};
  assign _zz__zz_sumElems32_7_1 = {3'd0, _zz_when_Fp16Ops_l473_7};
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
  assign _zz__zz_sumL0_fp32_0 = _zz_when_Fp16Ops_l632[7 : 0];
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
  assign _zz__zz_sumL0_fp32_1 = _zz_when_Fp16Ops_l632_1[7 : 0];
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
  assign _zz__zz_sumL0_fp32_2 = _zz_when_Fp16Ops_l632_2[7 : 0];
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
  assign _zz__zz_sumL0_fp32_3 = _zz_when_Fp16Ops_l632_3[7 : 0];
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
  assign _zz__zz_sumL1_fp32_0 = _zz_when_Fp16Ops_l632_4[7 : 0];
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
  assign _zz__zz_sumL1_fp32_1 = _zz_when_Fp16Ops_l632_5[7 : 0];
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
  assign _zz__zz_sumResult_fp32_2 = ($signed(_zz__zz_sumResult_fp32_2_1) - $signed(10'h019));
  assign _zz__zz_sumResult_fp32_2_1 = ($signed(_zz__zz_sumResult_fp32_2_2) + $signed(_zz__zz_sumResult_fp32_2_4));
  assign _zz__zz_sumResult_fp32_2_2 = _zz__zz_sumResult_fp32_2_3;
  assign _zz__zz_sumResult_fp32_2_3 = {2'd0, _zz_sumResult_fp32_1};
  assign _zz__zz_sumResult_fp32_2_4 = _zz__zz_sumResult_fp32_2_5;
  assign _zz__zz_sumResult_fp32_2_5 = {4'd0, _zz_when_Fp16Ops_l609_76};
  assign _zz__zz_sumResult_fp32_2_6 = _zz__zz_sumResult_fp32_2_7;
  assign _zz__zz_sumResult_fp32_2_8 = when_Fp16Ops_l626_6;
  assign _zz__zz_sumResult_fp32_2_7 = {9'd0, _zz__zz_sumResult_fp32_2_8};
  assign _zz_sumResult_fp32_4 = _zz_sumResult_fp32_2[7 : 0];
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
  assign _zz__zz_sumResult = _zz_when_Fp16Ops_l688[4 : 0];
  assign _zz__zz_when_Fp16Ops_l236_23 = {1'd0, _zz_when_Fp16Ops_l236_21};
  assign _zz__zz_when_Fp16Ops_l236_23_1 = {1'd0, _zz_when_Fp16Ops_l236_22};
  assign _zz__zz_when_Fp16Ops_l236_23_2 = {1'd0, _zz_when_Fp16Ops_l236_21};
  assign _zz__zz_when_Fp16Ops_l236_23_3 = {1'd0, _zz_when_Fp16Ops_l236_22};
  assign _zz__zz_when_Fp16Ops_l302_15_1 = _zz_when_Fp16Ops_l302_14[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_15 = {1'd0, _zz__zz_when_Fp16Ops_l302_15_1};
  assign _zz__zz_when_Fp16Ops_l302_15_3 = _zz_when_Fp16Ops_l302_14[1];
  assign _zz__zz_when_Fp16Ops_l302_15_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_15_3};
  assign _zz__zz_when_Fp16Ops_l308_6_1 = ($signed(_zz__zz_when_Fp16Ops_l308_6_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l308_6_2 = ($signed(_zz__zz_when_Fp16Ops_l308_6_3) + $signed(_zz__zz_when_Fp16Ops_l308_6_5));
  assign _zz__zz_when_Fp16Ops_l308_6_3 = _zz__zz_when_Fp16Ops_l308_6_4;
  assign _zz__zz_when_Fp16Ops_l308_6_4 = {3'd0, _zz_when_Fp16Ops_l217_29};
  assign _zz__zz_when_Fp16Ops_l308_6_5 = _zz__zz_when_Fp16Ops_l308_6_6;
  assign _zz__zz_when_Fp16Ops_l308_6_6 = {4'd0, switch_Fp16Ops_l276_7};
  assign _zz__zz_when_Fp16Ops_l308_6_7 = _zz__zz_when_Fp16Ops_l308_6_8;
  assign _zz__zz_when_Fp16Ops_l308_6_9 = when_Fp16Ops_l302_7;
  assign _zz__zz_when_Fp16Ops_l308_6_8 = {7'd0, _zz__zz_when_Fp16Ops_l308_6_9};
  assign _zz__zz_prefixVals_fp16_1 = _zz_when_Fp16Ops_l308_6[4 : 0];
  assign _zz__zz_when_Fp16Ops_l236_26 = {1'd0, _zz_when_Fp16Ops_l236_24};
  assign _zz__zz_when_Fp16Ops_l236_26_1 = {1'd0, _zz_when_Fp16Ops_l236_25};
  assign _zz__zz_when_Fp16Ops_l236_26_2 = {1'd0, _zz_when_Fp16Ops_l236_24};
  assign _zz__zz_when_Fp16Ops_l236_26_3 = {1'd0, _zz_when_Fp16Ops_l236_25};
  assign _zz__zz_when_Fp16Ops_l302_17_1 = _zz_when_Fp16Ops_l302_16[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_17 = {1'd0, _zz__zz_when_Fp16Ops_l302_17_1};
  assign _zz__zz_when_Fp16Ops_l302_17_3 = _zz_when_Fp16Ops_l302_16[1];
  assign _zz__zz_when_Fp16Ops_l302_17_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_17_3};
  assign _zz__zz_when_Fp16Ops_l308_7_1 = ($signed(_zz__zz_when_Fp16Ops_l308_7_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l308_7_2 = ($signed(_zz__zz_when_Fp16Ops_l308_7_3) + $signed(_zz__zz_when_Fp16Ops_l308_7_5));
  assign _zz__zz_when_Fp16Ops_l308_7_3 = _zz__zz_when_Fp16Ops_l308_7_4;
  assign _zz__zz_when_Fp16Ops_l308_7_4 = {3'd0, _zz_when_Fp16Ops_l217_33};
  assign _zz__zz_when_Fp16Ops_l308_7_5 = _zz__zz_when_Fp16Ops_l308_7_6;
  assign _zz__zz_when_Fp16Ops_l308_7_6 = {4'd0, switch_Fp16Ops_l276_8};
  assign _zz__zz_when_Fp16Ops_l308_7_7 = _zz__zz_when_Fp16Ops_l308_7_8;
  assign _zz__zz_when_Fp16Ops_l308_7_9 = when_Fp16Ops_l302_8;
  assign _zz__zz_when_Fp16Ops_l308_7_8 = {7'd0, _zz__zz_when_Fp16Ops_l308_7_9};
  assign _zz__zz_prefixVals_fp16_2 = _zz_when_Fp16Ops_l308_7[4 : 0];
  assign _zz__zz_when_Fp16Ops_l236_29 = {1'd0, _zz_when_Fp16Ops_l236_27};
  assign _zz__zz_when_Fp16Ops_l236_29_1 = {1'd0, _zz_when_Fp16Ops_l236_28};
  assign _zz__zz_when_Fp16Ops_l236_29_2 = {1'd0, _zz_when_Fp16Ops_l236_27};
  assign _zz__zz_when_Fp16Ops_l236_29_3 = {1'd0, _zz_when_Fp16Ops_l236_28};
  assign _zz__zz_when_Fp16Ops_l302_19_1 = _zz_when_Fp16Ops_l302_18[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_19 = {1'd0, _zz__zz_when_Fp16Ops_l302_19_1};
  assign _zz__zz_when_Fp16Ops_l302_19_3 = _zz_when_Fp16Ops_l302_18[1];
  assign _zz__zz_when_Fp16Ops_l302_19_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_19_3};
  assign _zz__zz_when_Fp16Ops_l308_8_1 = ($signed(_zz__zz_when_Fp16Ops_l308_8_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l308_8_2 = ($signed(_zz__zz_when_Fp16Ops_l308_8_3) + $signed(_zz__zz_when_Fp16Ops_l308_8_5));
  assign _zz__zz_when_Fp16Ops_l308_8_3 = _zz__zz_when_Fp16Ops_l308_8_4;
  assign _zz__zz_when_Fp16Ops_l308_8_4 = {3'd0, _zz_when_Fp16Ops_l217_37};
  assign _zz__zz_when_Fp16Ops_l308_8_5 = _zz__zz_when_Fp16Ops_l308_8_6;
  assign _zz__zz_when_Fp16Ops_l308_8_6 = {4'd0, switch_Fp16Ops_l276_9};
  assign _zz__zz_when_Fp16Ops_l308_8_7 = _zz__zz_when_Fp16Ops_l308_8_8;
  assign _zz__zz_when_Fp16Ops_l308_8_9 = when_Fp16Ops_l302_9;
  assign _zz__zz_when_Fp16Ops_l308_8_8 = {7'd0, _zz__zz_when_Fp16Ops_l308_8_9};
  assign _zz__zz_prefixVals_fp16_3 = _zz_when_Fp16Ops_l308_8[4 : 0];
  assign _zz__zz_when_Fp16Ops_l236_32 = {1'd0, _zz_when_Fp16Ops_l236_30};
  assign _zz__zz_when_Fp16Ops_l236_32_1 = {1'd0, _zz_when_Fp16Ops_l236_31};
  assign _zz__zz_when_Fp16Ops_l236_32_2 = {1'd0, _zz_when_Fp16Ops_l236_30};
  assign _zz__zz_when_Fp16Ops_l236_32_3 = {1'd0, _zz_when_Fp16Ops_l236_31};
  assign _zz__zz_when_Fp16Ops_l302_21_1 = _zz_when_Fp16Ops_l302_20[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_21 = {1'd0, _zz__zz_when_Fp16Ops_l302_21_1};
  assign _zz__zz_when_Fp16Ops_l302_21_3 = _zz_when_Fp16Ops_l302_20[1];
  assign _zz__zz_when_Fp16Ops_l302_21_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_21_3};
  assign _zz__zz_when_Fp16Ops_l308_9 = ($signed(_zz__zz_when_Fp16Ops_l308_9_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l308_9_1 = ($signed(_zz__zz_when_Fp16Ops_l308_9_2) + $signed(_zz__zz_when_Fp16Ops_l308_9_4));
  assign _zz__zz_when_Fp16Ops_l308_9_2 = _zz__zz_when_Fp16Ops_l308_9_3;
  assign _zz__zz_when_Fp16Ops_l308_9_3 = {3'd0, _zz_when_Fp16Ops_l217_41};
  assign _zz__zz_when_Fp16Ops_l308_9_4 = _zz__zz_when_Fp16Ops_l308_9_5;
  assign _zz__zz_when_Fp16Ops_l308_9_5 = {4'd0, switch_Fp16Ops_l276_10};
  assign _zz__zz_when_Fp16Ops_l308_9_6 = _zz__zz_when_Fp16Ops_l308_9_7;
  assign _zz__zz_when_Fp16Ops_l308_9_8 = when_Fp16Ops_l302_10;
  assign _zz__zz_when_Fp16Ops_l308_9_7 = {7'd0, _zz__zz_when_Fp16Ops_l308_9_8};
  assign _zz__zz_prefixVals_fp16_4 = _zz_when_Fp16Ops_l308_9[4 : 0];
  assign _zz__zz_when_Fp16Ops_l236_35 = {1'd0, _zz_when_Fp16Ops_l236_33};
  assign _zz__zz_when_Fp16Ops_l236_35_1 = {1'd0, _zz_when_Fp16Ops_l236_34};
  assign _zz__zz_when_Fp16Ops_l236_35_2 = {1'd0, _zz_when_Fp16Ops_l236_33};
  assign _zz__zz_when_Fp16Ops_l236_35_3 = {1'd0, _zz_when_Fp16Ops_l236_34};
  assign _zz__zz_when_Fp16Ops_l302_23_1 = _zz_when_Fp16Ops_l302_22[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_23 = {1'd0, _zz__zz_when_Fp16Ops_l302_23_1};
  assign _zz__zz_when_Fp16Ops_l302_23_3 = _zz_when_Fp16Ops_l302_22[1];
  assign _zz__zz_when_Fp16Ops_l302_23_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_23_3};
  assign _zz__zz_when_Fp16Ops_l308_10 = ($signed(_zz__zz_when_Fp16Ops_l308_10_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l308_10_1 = ($signed(_zz__zz_when_Fp16Ops_l308_10_2) + $signed(_zz__zz_when_Fp16Ops_l308_10_4));
  assign _zz__zz_when_Fp16Ops_l308_10_2 = _zz__zz_when_Fp16Ops_l308_10_3;
  assign _zz__zz_when_Fp16Ops_l308_10_3 = {3'd0, _zz_when_Fp16Ops_l217_45};
  assign _zz__zz_when_Fp16Ops_l308_10_4 = _zz__zz_when_Fp16Ops_l308_10_5;
  assign _zz__zz_when_Fp16Ops_l308_10_5 = {4'd0, switch_Fp16Ops_l276_11};
  assign _zz__zz_when_Fp16Ops_l308_10_6 = _zz__zz_when_Fp16Ops_l308_10_7;
  assign _zz__zz_when_Fp16Ops_l308_10_8 = when_Fp16Ops_l302_11;
  assign _zz__zz_when_Fp16Ops_l308_10_7 = {7'd0, _zz__zz_when_Fp16Ops_l308_10_8};
  assign _zz__zz_prefixVals_fp16_5 = _zz_when_Fp16Ops_l308_10[4 : 0];
  assign _zz__zz_when_Fp16Ops_l236_38 = {1'd0, _zz_when_Fp16Ops_l236_36};
  assign _zz__zz_when_Fp16Ops_l236_38_1 = {1'd0, _zz_when_Fp16Ops_l236_37};
  assign _zz__zz_when_Fp16Ops_l236_38_2 = {1'd0, _zz_when_Fp16Ops_l236_36};
  assign _zz__zz_when_Fp16Ops_l236_38_3 = {1'd0, _zz_when_Fp16Ops_l236_37};
  assign _zz__zz_when_Fp16Ops_l302_25_1 = _zz_when_Fp16Ops_l302_24[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_25 = {1'd0, _zz__zz_when_Fp16Ops_l302_25_1};
  assign _zz__zz_when_Fp16Ops_l302_25_3 = _zz_when_Fp16Ops_l302_24[1];
  assign _zz__zz_when_Fp16Ops_l302_25_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_25_3};
  assign _zz__zz_when_Fp16Ops_l308_11 = ($signed(_zz__zz_when_Fp16Ops_l308_11_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l308_11_1 = ($signed(_zz__zz_when_Fp16Ops_l308_11_2) + $signed(_zz__zz_when_Fp16Ops_l308_11_4));
  assign _zz__zz_when_Fp16Ops_l308_11_2 = _zz__zz_when_Fp16Ops_l308_11_3;
  assign _zz__zz_when_Fp16Ops_l308_11_3 = {3'd0, _zz_when_Fp16Ops_l217_49};
  assign _zz__zz_when_Fp16Ops_l308_11_4 = _zz__zz_when_Fp16Ops_l308_11_5;
  assign _zz__zz_when_Fp16Ops_l308_11_5 = {4'd0, switch_Fp16Ops_l276_12};
  assign _zz__zz_when_Fp16Ops_l308_11_6 = _zz__zz_when_Fp16Ops_l308_11_7;
  assign _zz__zz_when_Fp16Ops_l308_11_8 = when_Fp16Ops_l302_12;
  assign _zz__zz_when_Fp16Ops_l308_11_7 = {7'd0, _zz__zz_when_Fp16Ops_l308_11_8};
  assign _zz__zz_prefixVals_fp16_6 = _zz_when_Fp16Ops_l308_11[4 : 0];
  assign _zz__zz_when_Fp16Ops_l236_41 = {1'd0, _zz_when_Fp16Ops_l236_39};
  assign _zz__zz_when_Fp16Ops_l236_41_1 = {1'd0, _zz_when_Fp16Ops_l236_40};
  assign _zz__zz_when_Fp16Ops_l236_41_2 = {1'd0, _zz_when_Fp16Ops_l236_39};
  assign _zz__zz_when_Fp16Ops_l236_41_3 = {1'd0, _zz_when_Fp16Ops_l236_40};
  assign _zz__zz_when_Fp16Ops_l302_27_1 = _zz_when_Fp16Ops_l302_26[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_27 = {1'd0, _zz__zz_when_Fp16Ops_l302_27_1};
  assign _zz__zz_when_Fp16Ops_l302_27_3 = _zz_when_Fp16Ops_l302_26[1];
  assign _zz__zz_when_Fp16Ops_l302_27_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_27_3};
  assign _zz__zz_when_Fp16Ops_l308_12 = ($signed(_zz__zz_when_Fp16Ops_l308_12_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l308_12_1 = ($signed(_zz__zz_when_Fp16Ops_l308_12_2) + $signed(_zz__zz_when_Fp16Ops_l308_12_4));
  assign _zz__zz_when_Fp16Ops_l308_12_2 = _zz__zz_when_Fp16Ops_l308_12_3;
  assign _zz__zz_when_Fp16Ops_l308_12_3 = {3'd0, _zz_when_Fp16Ops_l217_53};
  assign _zz__zz_when_Fp16Ops_l308_12_4 = _zz__zz_when_Fp16Ops_l308_12_5;
  assign _zz__zz_when_Fp16Ops_l308_12_5 = {4'd0, switch_Fp16Ops_l276_13};
  assign _zz__zz_when_Fp16Ops_l308_12_6 = _zz__zz_when_Fp16Ops_l308_12_7;
  assign _zz__zz_when_Fp16Ops_l308_12_8 = when_Fp16Ops_l302_13;
  assign _zz__zz_when_Fp16Ops_l308_12_7 = {7'd0, _zz__zz_when_Fp16Ops_l308_12_8};
  assign _zz__zz_prefixVals_fp16_7 = _zz_when_Fp16Ops_l308_12[4 : 0];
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
  assign _zz__zz_when_Fp16Ops_l632_6_1 = ($signed(_zz__zz_when_Fp16Ops_l632_6_2) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l632_6_2 = ($signed(_zz__zz_when_Fp16Ops_l632_6_3) + $signed(_zz__zz_when_Fp16Ops_l632_6_5));
  assign _zz__zz_when_Fp16Ops_l632_6_3 = _zz__zz_when_Fp16Ops_l632_6_4;
  assign _zz__zz_when_Fp16Ops_l632_6_4 = {2'd0, _zz_when_Fp16Ops_l560_29};
  assign _zz__zz_when_Fp16Ops_l632_6_5 = _zz__zz_when_Fp16Ops_l632_6_6;
  assign _zz__zz_when_Fp16Ops_l632_6_6 = {4'd0, _zz_when_Fp16Ops_l609_87};
  assign _zz__zz_when_Fp16Ops_l632_6_7 = _zz__zz_when_Fp16Ops_l632_6_8;
  assign _zz__zz_when_Fp16Ops_l632_6_9 = when_Fp16Ops_l626_7;
  assign _zz__zz_when_Fp16Ops_l632_6_8 = {9'd0, _zz__zz_when_Fp16Ops_l632_6_9};
  assign _zz__zz_prefixVals_fp32_1 = _zz_when_Fp16Ops_l632_6[7 : 0];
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
  assign _zz__zz_when_Fp16Ops_l632_7_1 = ($signed(_zz__zz_when_Fp16Ops_l632_7_2) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l632_7_2 = ($signed(_zz__zz_when_Fp16Ops_l632_7_3) + $signed(_zz__zz_when_Fp16Ops_l632_7_5));
  assign _zz__zz_when_Fp16Ops_l632_7_3 = _zz__zz_when_Fp16Ops_l632_7_4;
  assign _zz__zz_when_Fp16Ops_l632_7_4 = {2'd0, _zz_when_Fp16Ops_l560_33};
  assign _zz__zz_when_Fp16Ops_l632_7_5 = _zz__zz_when_Fp16Ops_l632_7_6;
  assign _zz__zz_when_Fp16Ops_l632_7_6 = {4'd0, _zz_when_Fp16Ops_l609_98};
  assign _zz__zz_when_Fp16Ops_l632_7_7 = _zz__zz_when_Fp16Ops_l632_7_8;
  assign _zz__zz_when_Fp16Ops_l632_7_9 = when_Fp16Ops_l626_8;
  assign _zz__zz_when_Fp16Ops_l632_7_8 = {9'd0, _zz__zz_when_Fp16Ops_l632_7_9};
  assign _zz__zz_prefixVals_fp32_2 = _zz_when_Fp16Ops_l632_7[7 : 0];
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
  assign _zz__zz_when_Fp16Ops_l632_8_1 = ($signed(_zz__zz_when_Fp16Ops_l632_8_2) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l632_8_2 = ($signed(_zz__zz_when_Fp16Ops_l632_8_3) + $signed(_zz__zz_when_Fp16Ops_l632_8_5));
  assign _zz__zz_when_Fp16Ops_l632_8_3 = _zz__zz_when_Fp16Ops_l632_8_4;
  assign _zz__zz_when_Fp16Ops_l632_8_4 = {2'd0, _zz_when_Fp16Ops_l560_37};
  assign _zz__zz_when_Fp16Ops_l632_8_5 = _zz__zz_when_Fp16Ops_l632_8_6;
  assign _zz__zz_when_Fp16Ops_l632_8_6 = {4'd0, _zz_when_Fp16Ops_l609_109};
  assign _zz__zz_when_Fp16Ops_l632_8_7 = _zz__zz_when_Fp16Ops_l632_8_8;
  assign _zz__zz_when_Fp16Ops_l632_8_9 = when_Fp16Ops_l626_9;
  assign _zz__zz_when_Fp16Ops_l632_8_8 = {9'd0, _zz__zz_when_Fp16Ops_l632_8_9};
  assign _zz__zz_prefixVals_fp32_3 = _zz_when_Fp16Ops_l632_8[7 : 0];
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
  assign _zz__zz_when_Fp16Ops_l632_9 = ($signed(_zz__zz_when_Fp16Ops_l632_9_1) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l632_9_1 = ($signed(_zz__zz_when_Fp16Ops_l632_9_2) + $signed(_zz__zz_when_Fp16Ops_l632_9_4));
  assign _zz__zz_when_Fp16Ops_l632_9_2 = _zz__zz_when_Fp16Ops_l632_9_3;
  assign _zz__zz_when_Fp16Ops_l632_9_3 = {2'd0, _zz_when_Fp16Ops_l560_41};
  assign _zz__zz_when_Fp16Ops_l632_9_4 = _zz__zz_when_Fp16Ops_l632_9_5;
  assign _zz__zz_when_Fp16Ops_l632_9_5 = {4'd0, _zz_when_Fp16Ops_l609_120};
  assign _zz__zz_when_Fp16Ops_l632_9_6 = _zz__zz_when_Fp16Ops_l632_9_7;
  assign _zz__zz_when_Fp16Ops_l632_9_8 = when_Fp16Ops_l626_10;
  assign _zz__zz_when_Fp16Ops_l632_9_7 = {9'd0, _zz__zz_when_Fp16Ops_l632_9_8};
  assign _zz__zz_prefixVals_fp32_4 = _zz_when_Fp16Ops_l632_9[7 : 0];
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
  assign _zz__zz_when_Fp16Ops_l632_10 = ($signed(_zz__zz_when_Fp16Ops_l632_10_1) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l632_10_1 = ($signed(_zz__zz_when_Fp16Ops_l632_10_2) + $signed(_zz__zz_when_Fp16Ops_l632_10_4));
  assign _zz__zz_when_Fp16Ops_l632_10_2 = _zz__zz_when_Fp16Ops_l632_10_3;
  assign _zz__zz_when_Fp16Ops_l632_10_3 = {2'd0, _zz_when_Fp16Ops_l560_45};
  assign _zz__zz_when_Fp16Ops_l632_10_4 = _zz__zz_when_Fp16Ops_l632_10_5;
  assign _zz__zz_when_Fp16Ops_l632_10_5 = {4'd0, _zz_when_Fp16Ops_l609_131};
  assign _zz__zz_when_Fp16Ops_l632_10_6 = _zz__zz_when_Fp16Ops_l632_10_7;
  assign _zz__zz_when_Fp16Ops_l632_10_8 = when_Fp16Ops_l626_11;
  assign _zz__zz_when_Fp16Ops_l632_10_7 = {9'd0, _zz__zz_when_Fp16Ops_l632_10_8};
  assign _zz__zz_prefixVals_fp32_5 = _zz_when_Fp16Ops_l632_10[7 : 0];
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
  assign _zz__zz_when_Fp16Ops_l632_11 = ($signed(_zz__zz_when_Fp16Ops_l632_11_1) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l632_11_1 = ($signed(_zz__zz_when_Fp16Ops_l632_11_2) + $signed(_zz__zz_when_Fp16Ops_l632_11_4));
  assign _zz__zz_when_Fp16Ops_l632_11_2 = _zz__zz_when_Fp16Ops_l632_11_3;
  assign _zz__zz_when_Fp16Ops_l632_11_3 = {2'd0, _zz_when_Fp16Ops_l560_49};
  assign _zz__zz_when_Fp16Ops_l632_11_4 = _zz__zz_when_Fp16Ops_l632_11_5;
  assign _zz__zz_when_Fp16Ops_l632_11_5 = {4'd0, _zz_when_Fp16Ops_l609_142};
  assign _zz__zz_when_Fp16Ops_l632_11_6 = _zz__zz_when_Fp16Ops_l632_11_7;
  assign _zz__zz_when_Fp16Ops_l632_11_8 = when_Fp16Ops_l626_12;
  assign _zz__zz_when_Fp16Ops_l632_11_7 = {9'd0, _zz__zz_when_Fp16Ops_l632_11_8};
  assign _zz__zz_prefixVals_fp32_6 = _zz_when_Fp16Ops_l632_11[7 : 0];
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
  assign _zz__zz_when_Fp16Ops_l632_12 = ($signed(_zz__zz_when_Fp16Ops_l632_12_1) - $signed(10'h019));
  assign _zz__zz_when_Fp16Ops_l632_12_1 = ($signed(_zz__zz_when_Fp16Ops_l632_12_2) + $signed(_zz__zz_when_Fp16Ops_l632_12_4));
  assign _zz__zz_when_Fp16Ops_l632_12_2 = _zz__zz_when_Fp16Ops_l632_12_3;
  assign _zz__zz_when_Fp16Ops_l632_12_3 = {2'd0, _zz_when_Fp16Ops_l560_53};
  assign _zz__zz_when_Fp16Ops_l632_12_4 = _zz__zz_when_Fp16Ops_l632_12_5;
  assign _zz__zz_when_Fp16Ops_l632_12_5 = {4'd0, _zz_when_Fp16Ops_l609_153};
  assign _zz__zz_when_Fp16Ops_l632_12_6 = _zz__zz_when_Fp16Ops_l632_12_7;
  assign _zz__zz_when_Fp16Ops_l632_12_8 = when_Fp16Ops_l626_13;
  assign _zz__zz_when_Fp16Ops_l632_12_7 = {9'd0, _zz__zz_when_Fp16Ops_l632_12_8};
  assign _zz__zz_prefixVals_fp32_7 = _zz_when_Fp16Ops_l632_12[7 : 0];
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
  assign _zz__zz_prefixOut = _zz_when_Fp16Ops_l688_1[4 : 0];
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
  assign _zz__zz_prefixOut_3 = _zz_when_Fp16Ops_l688_2[4 : 0];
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
  assign _zz__zz_prefixOut_6 = _zz_when_Fp16Ops_l688_3[4 : 0];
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
  assign _zz__zz_prefixOut_9 = _zz_when_Fp16Ops_l688_4[4 : 0];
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
  assign _zz__zz_prefixOut_12 = _zz_when_Fp16Ops_l688_5[4 : 0];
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
  assign _zz__zz_prefixOut_15 = _zz_when_Fp16Ops_l688_6[4 : 0];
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
  assign _zz__zz_prefixOut_18 = _zz_when_Fp16Ops_l688_7[4 : 0];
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
  assign _zz__zz_prefixOut_21 = _zz_when_Fp16Ops_l688_8[4 : 0];
  assign _zz_resultReg = {13'd0, resultIdx};
  assign _zz__zz_maxVal0_0_4 = maxElems_0[14 : 10];
  assign _zz__zz_maxVal0_0_4_1 = 5'h1f;
  assign _zz__zz_maxVal0_0_4_2 = maxElems_0[9 : 0];
  assign _zz__zz_maxVal0_0_4_3 = 10'h0;
  assign _zz__zz_maxVal0_0_4_4 = maxElems_1[14 : 10];
  assign _zz__zz_maxVal0_0_4_5 = 5'h1f;
  assign _zz__zz_maxVal0_0_4_6 = maxElems_1[9 : 0];
  assign _zz__zz_maxVal0_0_4_7 = 10'h0;
  assign _zz__zz_maxVal0_0_4_8 = ((! _zz_maxVal0_0) && _zz_maxVal0_0_1);
  assign _zz__zz_maxVal0_0_4_9 = (! ((maxElems_0[14 : 0] == 15'h0) && (maxElems_1[14 : 0] == 15'h0)));
  assign _zz__zz_maxVal0_0_4_10 = ((! _zz_maxVal0_0) && (! _zz_maxVal0_0_1));
  assign _zz__zz_maxVal0_0_4_11 = (_zz_maxVal0_0_3 < _zz_maxVal0_0_2);
  assign _zz__zz_maxVal0_1_4 = maxElems_2[14 : 10];
  assign _zz__zz_maxVal0_1_4_1 = 5'h1f;
  assign _zz__zz_maxVal0_1_4_2 = maxElems_2[9 : 0];
  assign _zz__zz_maxVal0_1_4_3 = 10'h0;
  assign _zz__zz_maxVal0_1_4_4 = maxElems_3[14 : 10];
  assign _zz__zz_maxVal0_1_4_5 = 5'h1f;
  assign _zz__zz_maxVal0_1_4_6 = maxElems_3[9 : 0];
  assign _zz__zz_maxVal0_1_4_7 = 10'h0;
  assign _zz__zz_maxVal0_1_4_8 = ((! _zz_maxVal0_1) && _zz_maxVal0_1_1);
  assign _zz__zz_maxVal0_1_4_9 = (! ((maxElems_2[14 : 0] == 15'h0) && (maxElems_3[14 : 0] == 15'h0)));
  assign _zz__zz_maxVal0_1_4_10 = ((! _zz_maxVal0_1) && (! _zz_maxVal0_1_1));
  assign _zz__zz_maxVal0_1_4_11 = (_zz_maxVal0_1_3 < _zz_maxVal0_1_2);
  assign _zz__zz_maxVal0_2_4 = maxElems_4[14 : 10];
  assign _zz__zz_maxVal0_2_4_1 = 5'h1f;
  assign _zz__zz_maxVal0_2_4_2 = maxElems_4[9 : 0];
  assign _zz__zz_maxVal0_2_4_3 = 10'h0;
  assign _zz__zz_maxVal0_2_4_4 = maxElems_5[14 : 10];
  assign _zz__zz_maxVal0_2_4_5 = 5'h1f;
  assign _zz__zz_maxVal0_2_4_6 = maxElems_5[9 : 0];
  assign _zz__zz_maxVal0_2_4_7 = 10'h0;
  assign _zz__zz_maxVal0_2_4_8 = ((! _zz_maxVal0_2) && _zz_maxVal0_2_1);
  assign _zz__zz_maxVal0_2_4_9 = (! ((maxElems_4[14 : 0] == 15'h0) && (maxElems_5[14 : 0] == 15'h0)));
  assign _zz__zz_maxVal0_2_4_10 = ((! _zz_maxVal0_2) && (! _zz_maxVal0_2_1));
  assign _zz__zz_maxVal0_2_4_11 = (_zz_maxVal0_2_3 < _zz_maxVal0_2_2);
  assign _zz__zz_maxVal0_3_4 = maxElems_6[14 : 10];
  assign _zz__zz_maxVal0_3_4_1 = 5'h1f;
  assign _zz__zz_maxVal0_3_4_2 = maxElems_6[9 : 0];
  assign _zz__zz_maxVal0_3_4_3 = 10'h0;
  assign _zz__zz_maxVal0_3_4_4 = maxElems_7[14 : 10];
  assign _zz__zz_maxVal0_3_4_5 = 5'h1f;
  assign _zz__zz_maxVal0_3_4_6 = maxElems_7[9 : 0];
  assign _zz__zz_maxVal0_3_4_7 = 10'h0;
  assign _zz__zz_maxVal0_3_4_8 = ((! _zz_maxVal0_3) && _zz_maxVal0_3_1);
  assign _zz__zz_maxVal0_3_4_9 = (! ((maxElems_6[14 : 0] == 15'h0) && (maxElems_7[14 : 0] == 15'h0)));
  assign _zz__zz_maxVal0_3_4_10 = ((! _zz_maxVal0_3) && (! _zz_maxVal0_3_1));
  assign _zz__zz_maxVal0_3_4_11 = (_zz_maxVal0_3_3 < _zz_maxVal0_3_2);
  assign _zz__zz_maxVal1_0_4 = maxVal0_0[14 : 10];
  assign _zz__zz_maxVal1_0_4_1 = 5'h1f;
  assign _zz__zz_maxVal1_0_4_2 = maxVal0_0[9 : 0];
  assign _zz__zz_maxVal1_0_4_3 = 10'h0;
  assign _zz__zz_maxVal1_0_4_4 = maxVal0_1[14 : 10];
  assign _zz__zz_maxVal1_0_4_5 = 5'h1f;
  assign _zz__zz_maxVal1_0_4_6 = maxVal0_1[9 : 0];
  assign _zz__zz_maxVal1_0_4_7 = 10'h0;
  assign _zz__zz_maxVal1_0_4_8 = ((! _zz_maxVal1_0) && _zz_maxVal1_0_1);
  assign _zz__zz_maxVal1_0_4_9 = (! ((maxVal0_0[14 : 0] == 15'h0) && (maxVal0_1[14 : 0] == 15'h0)));
  assign _zz__zz_maxVal1_0_4_10 = ((! _zz_maxVal1_0) && (! _zz_maxVal1_0_1));
  assign _zz__zz_maxVal1_0_4_11 = (_zz_maxVal1_0_3 < _zz_maxVal1_0_2);
  assign _zz__zz_maxVal1_1_4 = maxVal0_2[14 : 10];
  assign _zz__zz_maxVal1_1_4_1 = 5'h1f;
  assign _zz__zz_maxVal1_1_4_2 = maxVal0_2[9 : 0];
  assign _zz__zz_maxVal1_1_4_3 = 10'h0;
  assign _zz__zz_maxVal1_1_4_4 = maxVal0_3[14 : 10];
  assign _zz__zz_maxVal1_1_4_5 = 5'h1f;
  assign _zz__zz_maxVal1_1_4_6 = maxVal0_3[9 : 0];
  assign _zz__zz_maxVal1_1_4_7 = 10'h0;
  assign _zz__zz_maxVal1_1_4_8 = ((! _zz_maxVal1_1) && _zz_maxVal1_1_1);
  assign _zz__zz_maxVal1_1_4_9 = (! ((maxVal0_2[14 : 0] == 15'h0) && (maxVal0_3[14 : 0] == 15'h0)));
  assign _zz__zz_maxVal1_1_4_10 = ((! _zz_maxVal1_1) && (! _zz_maxVal1_1_1));
  assign _zz__zz_maxVal1_1_4_11 = (_zz_maxVal1_1_3 < _zz_maxVal1_1_2);
  assign _zz_maxAGtB_4 = maxVal1_0[14 : 10];
  assign _zz_maxAGtB_5 = 5'h1f;
  assign _zz_maxAGtB_6 = maxVal1_0[9 : 0];
  assign _zz_maxAGtB_7 = 10'h0;
  assign _zz_maxAGtB_8 = maxVal1_1[14 : 10];
  assign _zz_maxAGtB_9 = 5'h1f;
  assign _zz_maxAGtB_10 = maxVal1_1[9 : 0];
  assign _zz_maxAGtB_11 = 10'h0;
  assign _zz_maxAGtB_12 = ((! _zz_maxAGtB) && _zz_maxAGtB_1);
  assign _zz_maxAGtB_13 = (! ((maxVal1_0[14 : 0] == 15'h0) && (maxVal1_1[14 : 0] == 15'h0)));
  assign _zz_maxAGtB_14 = ((! _zz_maxAGtB) && (! _zz_maxAGtB_1));
  assign _zz_maxAGtB_15 = (_zz_maxAGtB_3 < _zz_maxAGtB_2);
  assign _zz__zz_minVal0_0_4 = minElems_1[14 : 10];
  assign _zz__zz_minVal0_0_4_1 = 5'h1f;
  assign _zz__zz_minVal0_0_4_2 = minElems_1[9 : 0];
  assign _zz__zz_minVal0_0_4_3 = 10'h0;
  assign _zz__zz_minVal0_0_4_4 = minElems_0[14 : 10];
  assign _zz__zz_minVal0_0_4_5 = 5'h1f;
  assign _zz__zz_minVal0_0_4_6 = minElems_0[9 : 0];
  assign _zz__zz_minVal0_0_4_7 = 10'h0;
  assign _zz__zz_minVal0_0_4_8 = ((! _zz_minVal0_0) && _zz_minVal0_0_1);
  assign _zz__zz_minVal0_0_4_9 = (! ((minElems_1[14 : 0] == 15'h0) && (minElems_0[14 : 0] == 15'h0)));
  assign _zz__zz_minVal0_0_4_10 = ((! _zz_minVal0_0) && (! _zz_minVal0_0_1));
  assign _zz__zz_minVal0_0_4_11 = (_zz_minVal0_0_3 < _zz_minVal0_0_2);
  assign _zz__zz_minVal0_1_4 = minElems_3[14 : 10];
  assign _zz__zz_minVal0_1_4_1 = 5'h1f;
  assign _zz__zz_minVal0_1_4_2 = minElems_3[9 : 0];
  assign _zz__zz_minVal0_1_4_3 = 10'h0;
  assign _zz__zz_minVal0_1_4_4 = minElems_2[14 : 10];
  assign _zz__zz_minVal0_1_4_5 = 5'h1f;
  assign _zz__zz_minVal0_1_4_6 = minElems_2[9 : 0];
  assign _zz__zz_minVal0_1_4_7 = 10'h0;
  assign _zz__zz_minVal0_1_4_8 = ((! _zz_minVal0_1) && _zz_minVal0_1_1);
  assign _zz__zz_minVal0_1_4_9 = (! ((minElems_3[14 : 0] == 15'h0) && (minElems_2[14 : 0] == 15'h0)));
  assign _zz__zz_minVal0_1_4_10 = ((! _zz_minVal0_1) && (! _zz_minVal0_1_1));
  assign _zz__zz_minVal0_1_4_11 = (_zz_minVal0_1_3 < _zz_minVal0_1_2);
  assign _zz__zz_minVal0_2_4 = minElems_5[14 : 10];
  assign _zz__zz_minVal0_2_4_1 = 5'h1f;
  assign _zz__zz_minVal0_2_4_2 = minElems_5[9 : 0];
  assign _zz__zz_minVal0_2_4_3 = 10'h0;
  assign _zz__zz_minVal0_2_4_4 = minElems_4[14 : 10];
  assign _zz__zz_minVal0_2_4_5 = 5'h1f;
  assign _zz__zz_minVal0_2_4_6 = minElems_4[9 : 0];
  assign _zz__zz_minVal0_2_4_7 = 10'h0;
  assign _zz__zz_minVal0_2_4_8 = ((! _zz_minVal0_2) && _zz_minVal0_2_1);
  assign _zz__zz_minVal0_2_4_9 = (! ((minElems_5[14 : 0] == 15'h0) && (minElems_4[14 : 0] == 15'h0)));
  assign _zz__zz_minVal0_2_4_10 = ((! _zz_minVal0_2) && (! _zz_minVal0_2_1));
  assign _zz__zz_minVal0_2_4_11 = (_zz_minVal0_2_3 < _zz_minVal0_2_2);
  assign _zz__zz_minVal0_3_4 = minElems_7[14 : 10];
  assign _zz__zz_minVal0_3_4_1 = 5'h1f;
  assign _zz__zz_minVal0_3_4_2 = minElems_7[9 : 0];
  assign _zz__zz_minVal0_3_4_3 = 10'h0;
  assign _zz__zz_minVal0_3_4_4 = minElems_6[14 : 10];
  assign _zz__zz_minVal0_3_4_5 = 5'h1f;
  assign _zz__zz_minVal0_3_4_6 = minElems_6[9 : 0];
  assign _zz__zz_minVal0_3_4_7 = 10'h0;
  assign _zz__zz_minVal0_3_4_8 = ((! _zz_minVal0_3) && _zz_minVal0_3_1);
  assign _zz__zz_minVal0_3_4_9 = (! ((minElems_7[14 : 0] == 15'h0) && (minElems_6[14 : 0] == 15'h0)));
  assign _zz__zz_minVal0_3_4_10 = ((! _zz_minVal0_3) && (! _zz_minVal0_3_1));
  assign _zz__zz_minVal0_3_4_11 = (_zz_minVal0_3_3 < _zz_minVal0_3_2);
  assign _zz__zz_minVal1_0_4 = minVal0_1[14 : 10];
  assign _zz__zz_minVal1_0_4_1 = 5'h1f;
  assign _zz__zz_minVal1_0_4_2 = minVal0_1[9 : 0];
  assign _zz__zz_minVal1_0_4_3 = 10'h0;
  assign _zz__zz_minVal1_0_4_4 = minVal0_0[14 : 10];
  assign _zz__zz_minVal1_0_4_5 = 5'h1f;
  assign _zz__zz_minVal1_0_4_6 = minVal0_0[9 : 0];
  assign _zz__zz_minVal1_0_4_7 = 10'h0;
  assign _zz__zz_minVal1_0_4_8 = ((! _zz_minVal1_0) && _zz_minVal1_0_1);
  assign _zz__zz_minVal1_0_4_9 = (! ((minVal0_1[14 : 0] == 15'h0) && (minVal0_0[14 : 0] == 15'h0)));
  assign _zz__zz_minVal1_0_4_10 = ((! _zz_minVal1_0) && (! _zz_minVal1_0_1));
  assign _zz__zz_minVal1_0_4_11 = (_zz_minVal1_0_3 < _zz_minVal1_0_2);
  assign _zz__zz_minVal1_1_4 = minVal0_3[14 : 10];
  assign _zz__zz_minVal1_1_4_1 = 5'h1f;
  assign _zz__zz_minVal1_1_4_2 = minVal0_3[9 : 0];
  assign _zz__zz_minVal1_1_4_3 = 10'h0;
  assign _zz__zz_minVal1_1_4_4 = minVal0_2[14 : 10];
  assign _zz__zz_minVal1_1_4_5 = 5'h1f;
  assign _zz__zz_minVal1_1_4_6 = minVal0_2[9 : 0];
  assign _zz__zz_minVal1_1_4_7 = 10'h0;
  assign _zz__zz_minVal1_1_4_8 = ((! _zz_minVal1_1) && _zz_minVal1_1_1);
  assign _zz__zz_minVal1_1_4_9 = (! ((minVal0_3[14 : 0] == 15'h0) && (minVal0_2[14 : 0] == 15'h0)));
  assign _zz__zz_minVal1_1_4_10 = ((! _zz_minVal1_1) && (! _zz_minVal1_1_1));
  assign _zz__zz_minVal1_1_4_11 = (_zz_minVal1_1_3 < _zz_minVal1_1_2);
  assign _zz_minBGtA_4 = minVal1_1[14 : 10];
  assign _zz_minBGtA_5 = 5'h1f;
  assign _zz_minBGtA_6 = minVal1_1[9 : 0];
  assign _zz_minBGtA_7 = 10'h0;
  assign _zz_minBGtA_8 = minVal1_0[14 : 10];
  assign _zz_minBGtA_9 = 5'h1f;
  assign _zz_minBGtA_10 = minVal1_0[9 : 0];
  assign _zz_minBGtA_11 = 10'h0;
  assign _zz_minBGtA_12 = ((! _zz_minBGtA) && _zz_minBGtA_1);
  assign _zz_minBGtA_13 = (! ((minVal1_1[14 : 0] == 15'h0) && (minVal1_0[14 : 0] == 15'h0)));
  assign _zz_minBGtA_14 = ((! _zz_minBGtA) && (! _zz_minBGtA_1));
  assign _zz_minBGtA_15 = (_zz_minBGtA_3 < _zz_minBGtA_2);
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
  assign _zz_maxVal0_0_4 = ((((_zz__zz_maxVal0_0_4 == _zz__zz_maxVal0_0_4_1) && (_zz__zz_maxVal0_0_4_2 != _zz__zz_maxVal0_0_4_3)) || ((_zz__zz_maxVal0_0_4_4 == _zz__zz_maxVal0_0_4_5) && (_zz__zz_maxVal0_0_4_6 != _zz__zz_maxVal0_0_4_7))) ? 1'b0 : (((_zz__zz_maxVal0_0_4_8 && _zz__zz_maxVal0_0_4_9) || (_zz__zz_maxVal0_0_4_10 && _zz__zz_maxVal0_0_4_11)) || ((_zz_maxVal0_0 && _zz_maxVal0_0_1) && (_zz_maxVal0_0_2 < _zz_maxVal0_0_3))));
  assign maxVal0_0 = (_zz_maxVal0_0_4 ? maxElems_0 : maxElems_1);
  assign maxIdx0_0 = (_zz_maxVal0_0_4 ? 3'b000 : 3'b001);
  assign _zz_maxVal0_1 = maxElems_2[15];
  assign _zz_maxVal0_1_1 = maxElems_3[15];
  assign _zz_maxVal0_1_2 = maxElems_2[14 : 0];
  assign _zz_maxVal0_1_3 = maxElems_3[14 : 0];
  assign _zz_maxVal0_1_4 = ((((_zz__zz_maxVal0_1_4 == _zz__zz_maxVal0_1_4_1) && (_zz__zz_maxVal0_1_4_2 != _zz__zz_maxVal0_1_4_3)) || ((_zz__zz_maxVal0_1_4_4 == _zz__zz_maxVal0_1_4_5) && (_zz__zz_maxVal0_1_4_6 != _zz__zz_maxVal0_1_4_7))) ? 1'b0 : (((_zz__zz_maxVal0_1_4_8 && _zz__zz_maxVal0_1_4_9) || (_zz__zz_maxVal0_1_4_10 && _zz__zz_maxVal0_1_4_11)) || ((_zz_maxVal0_1 && _zz_maxVal0_1_1) && (_zz_maxVal0_1_2 < _zz_maxVal0_1_3))));
  assign maxVal0_1 = (_zz_maxVal0_1_4 ? maxElems_2 : maxElems_3);
  assign maxIdx0_1 = (_zz_maxVal0_1_4 ? 3'b010 : 3'b011);
  assign _zz_maxVal0_2 = maxElems_4[15];
  assign _zz_maxVal0_2_1 = maxElems_5[15];
  assign _zz_maxVal0_2_2 = maxElems_4[14 : 0];
  assign _zz_maxVal0_2_3 = maxElems_5[14 : 0];
  assign _zz_maxVal0_2_4 = ((((_zz__zz_maxVal0_2_4 == _zz__zz_maxVal0_2_4_1) && (_zz__zz_maxVal0_2_4_2 != _zz__zz_maxVal0_2_4_3)) || ((_zz__zz_maxVal0_2_4_4 == _zz__zz_maxVal0_2_4_5) && (_zz__zz_maxVal0_2_4_6 != _zz__zz_maxVal0_2_4_7))) ? 1'b0 : (((_zz__zz_maxVal0_2_4_8 && _zz__zz_maxVal0_2_4_9) || (_zz__zz_maxVal0_2_4_10 && _zz__zz_maxVal0_2_4_11)) || ((_zz_maxVal0_2 && _zz_maxVal0_2_1) && (_zz_maxVal0_2_2 < _zz_maxVal0_2_3))));
  assign maxVal0_2 = (_zz_maxVal0_2_4 ? maxElems_4 : maxElems_5);
  assign maxIdx0_2 = (_zz_maxVal0_2_4 ? 3'b100 : 3'b101);
  assign _zz_maxVal0_3 = maxElems_6[15];
  assign _zz_maxVal0_3_1 = maxElems_7[15];
  assign _zz_maxVal0_3_2 = maxElems_6[14 : 0];
  assign _zz_maxVal0_3_3 = maxElems_7[14 : 0];
  assign _zz_maxVal0_3_4 = ((((_zz__zz_maxVal0_3_4 == _zz__zz_maxVal0_3_4_1) && (_zz__zz_maxVal0_3_4_2 != _zz__zz_maxVal0_3_4_3)) || ((_zz__zz_maxVal0_3_4_4 == _zz__zz_maxVal0_3_4_5) && (_zz__zz_maxVal0_3_4_6 != _zz__zz_maxVal0_3_4_7))) ? 1'b0 : (((_zz__zz_maxVal0_3_4_8 && _zz__zz_maxVal0_3_4_9) || (_zz__zz_maxVal0_3_4_10 && _zz__zz_maxVal0_3_4_11)) || ((_zz_maxVal0_3 && _zz_maxVal0_3_1) && (_zz_maxVal0_3_2 < _zz_maxVal0_3_3))));
  assign maxVal0_3 = (_zz_maxVal0_3_4 ? maxElems_6 : maxElems_7);
  assign maxIdx0_3 = (_zz_maxVal0_3_4 ? 3'b110 : 3'b111);
  assign _zz_maxVal1_0 = maxVal0_0[15];
  assign _zz_maxVal1_0_1 = maxVal0_1[15];
  assign _zz_maxVal1_0_2 = maxVal0_0[14 : 0];
  assign _zz_maxVal1_0_3 = maxVal0_1[14 : 0];
  assign _zz_maxVal1_0_4 = ((((_zz__zz_maxVal1_0_4 == _zz__zz_maxVal1_0_4_1) && (_zz__zz_maxVal1_0_4_2 != _zz__zz_maxVal1_0_4_3)) || ((_zz__zz_maxVal1_0_4_4 == _zz__zz_maxVal1_0_4_5) && (_zz__zz_maxVal1_0_4_6 != _zz__zz_maxVal1_0_4_7))) ? 1'b0 : (((_zz__zz_maxVal1_0_4_8 && _zz__zz_maxVal1_0_4_9) || (_zz__zz_maxVal1_0_4_10 && _zz__zz_maxVal1_0_4_11)) || ((_zz_maxVal1_0 && _zz_maxVal1_0_1) && (_zz_maxVal1_0_2 < _zz_maxVal1_0_3))));
  assign maxVal1_0 = (_zz_maxVal1_0_4 ? maxVal0_0 : maxVal0_1);
  assign maxIdx1_0 = (_zz_maxVal1_0_4 ? maxIdx0_0 : maxIdx0_1);
  assign _zz_maxVal1_1 = maxVal0_2[15];
  assign _zz_maxVal1_1_1 = maxVal0_3[15];
  assign _zz_maxVal1_1_2 = maxVal0_2[14 : 0];
  assign _zz_maxVal1_1_3 = maxVal0_3[14 : 0];
  assign _zz_maxVal1_1_4 = ((((_zz__zz_maxVal1_1_4 == _zz__zz_maxVal1_1_4_1) && (_zz__zz_maxVal1_1_4_2 != _zz__zz_maxVal1_1_4_3)) || ((_zz__zz_maxVal1_1_4_4 == _zz__zz_maxVal1_1_4_5) && (_zz__zz_maxVal1_1_4_6 != _zz__zz_maxVal1_1_4_7))) ? 1'b0 : (((_zz__zz_maxVal1_1_4_8 && _zz__zz_maxVal1_1_4_9) || (_zz__zz_maxVal1_1_4_10 && _zz__zz_maxVal1_1_4_11)) || ((_zz_maxVal1_1 && _zz_maxVal1_1_1) && (_zz_maxVal1_1_2 < _zz_maxVal1_1_3))));
  assign maxVal1_1 = (_zz_maxVal1_1_4 ? maxVal0_2 : maxVal0_3);
  assign maxIdx1_1 = (_zz_maxVal1_1_4 ? maxIdx0_2 : maxIdx0_3);
  assign _zz_maxAGtB = maxVal1_0[15];
  assign _zz_maxAGtB_1 = maxVal1_1[15];
  assign _zz_maxAGtB_2 = maxVal1_0[14 : 0];
  assign _zz_maxAGtB_3 = maxVal1_1[14 : 0];
  assign maxAGtB = ((((_zz_maxAGtB_4 == _zz_maxAGtB_5) && (_zz_maxAGtB_6 != _zz_maxAGtB_7)) || ((_zz_maxAGtB_8 == _zz_maxAGtB_9) && (_zz_maxAGtB_10 != _zz_maxAGtB_11))) ? 1'b0 : (((_zz_maxAGtB_12 && _zz_maxAGtB_13) || (_zz_maxAGtB_14 && _zz_maxAGtB_15)) || ((_zz_maxAGtB && _zz_maxAGtB_1) && (_zz_maxAGtB_2 < _zz_maxAGtB_3))));
  assign maxValFinal = (maxAGtB ? maxVal1_0 : maxVal1_1);
  assign maxIdxFinal = (maxAGtB ? maxIdx1_0 : maxIdx1_1);
  assign _zz_minVal0_0 = minElems_1[15];
  assign _zz_minVal0_0_1 = minElems_0[15];
  assign _zz_minVal0_0_2 = minElems_1[14 : 0];
  assign _zz_minVal0_0_3 = minElems_0[14 : 0];
  assign _zz_minVal0_0_4 = ((((_zz__zz_minVal0_0_4 == _zz__zz_minVal0_0_4_1) && (_zz__zz_minVal0_0_4_2 != _zz__zz_minVal0_0_4_3)) || ((_zz__zz_minVal0_0_4_4 == _zz__zz_minVal0_0_4_5) && (_zz__zz_minVal0_0_4_6 != _zz__zz_minVal0_0_4_7))) ? 1'b0 : (((_zz__zz_minVal0_0_4_8 && _zz__zz_minVal0_0_4_9) || (_zz__zz_minVal0_0_4_10 && _zz__zz_minVal0_0_4_11)) || ((_zz_minVal0_0 && _zz_minVal0_0_1) && (_zz_minVal0_0_2 < _zz_minVal0_0_3))));
  assign minVal0_0 = (_zz_minVal0_0_4 ? minElems_0 : minElems_1);
  assign minIdx0_0 = (_zz_minVal0_0_4 ? 3'b000 : 3'b001);
  assign _zz_minVal0_1 = minElems_3[15];
  assign _zz_minVal0_1_1 = minElems_2[15];
  assign _zz_minVal0_1_2 = minElems_3[14 : 0];
  assign _zz_minVal0_1_3 = minElems_2[14 : 0];
  assign _zz_minVal0_1_4 = ((((_zz__zz_minVal0_1_4 == _zz__zz_minVal0_1_4_1) && (_zz__zz_minVal0_1_4_2 != _zz__zz_minVal0_1_4_3)) || ((_zz__zz_minVal0_1_4_4 == _zz__zz_minVal0_1_4_5) && (_zz__zz_minVal0_1_4_6 != _zz__zz_minVal0_1_4_7))) ? 1'b0 : (((_zz__zz_minVal0_1_4_8 && _zz__zz_minVal0_1_4_9) || (_zz__zz_minVal0_1_4_10 && _zz__zz_minVal0_1_4_11)) || ((_zz_minVal0_1 && _zz_minVal0_1_1) && (_zz_minVal0_1_2 < _zz_minVal0_1_3))));
  assign minVal0_1 = (_zz_minVal0_1_4 ? minElems_2 : minElems_3);
  assign minIdx0_1 = (_zz_minVal0_1_4 ? 3'b010 : 3'b011);
  assign _zz_minVal0_2 = minElems_5[15];
  assign _zz_minVal0_2_1 = minElems_4[15];
  assign _zz_minVal0_2_2 = minElems_5[14 : 0];
  assign _zz_minVal0_2_3 = minElems_4[14 : 0];
  assign _zz_minVal0_2_4 = ((((_zz__zz_minVal0_2_4 == _zz__zz_minVal0_2_4_1) && (_zz__zz_minVal0_2_4_2 != _zz__zz_minVal0_2_4_3)) || ((_zz__zz_minVal0_2_4_4 == _zz__zz_minVal0_2_4_5) && (_zz__zz_minVal0_2_4_6 != _zz__zz_minVal0_2_4_7))) ? 1'b0 : (((_zz__zz_minVal0_2_4_8 && _zz__zz_minVal0_2_4_9) || (_zz__zz_minVal0_2_4_10 && _zz__zz_minVal0_2_4_11)) || ((_zz_minVal0_2 && _zz_minVal0_2_1) && (_zz_minVal0_2_2 < _zz_minVal0_2_3))));
  assign minVal0_2 = (_zz_minVal0_2_4 ? minElems_4 : minElems_5);
  assign minIdx0_2 = (_zz_minVal0_2_4 ? 3'b100 : 3'b101);
  assign _zz_minVal0_3 = minElems_7[15];
  assign _zz_minVal0_3_1 = minElems_6[15];
  assign _zz_minVal0_3_2 = minElems_7[14 : 0];
  assign _zz_minVal0_3_3 = minElems_6[14 : 0];
  assign _zz_minVal0_3_4 = ((((_zz__zz_minVal0_3_4 == _zz__zz_minVal0_3_4_1) && (_zz__zz_minVal0_3_4_2 != _zz__zz_minVal0_3_4_3)) || ((_zz__zz_minVal0_3_4_4 == _zz__zz_minVal0_3_4_5) && (_zz__zz_minVal0_3_4_6 != _zz__zz_minVal0_3_4_7))) ? 1'b0 : (((_zz__zz_minVal0_3_4_8 && _zz__zz_minVal0_3_4_9) || (_zz__zz_minVal0_3_4_10 && _zz__zz_minVal0_3_4_11)) || ((_zz_minVal0_3 && _zz_minVal0_3_1) && (_zz_minVal0_3_2 < _zz_minVal0_3_3))));
  assign minVal0_3 = (_zz_minVal0_3_4 ? minElems_6 : minElems_7);
  assign minIdx0_3 = (_zz_minVal0_3_4 ? 3'b110 : 3'b111);
  assign _zz_minVal1_0 = minVal0_1[15];
  assign _zz_minVal1_0_1 = minVal0_0[15];
  assign _zz_minVal1_0_2 = minVal0_1[14 : 0];
  assign _zz_minVal1_0_3 = minVal0_0[14 : 0];
  assign _zz_minVal1_0_4 = ((((_zz__zz_minVal1_0_4 == _zz__zz_minVal1_0_4_1) && (_zz__zz_minVal1_0_4_2 != _zz__zz_minVal1_0_4_3)) || ((_zz__zz_minVal1_0_4_4 == _zz__zz_minVal1_0_4_5) && (_zz__zz_minVal1_0_4_6 != _zz__zz_minVal1_0_4_7))) ? 1'b0 : (((_zz__zz_minVal1_0_4_8 && _zz__zz_minVal1_0_4_9) || (_zz__zz_minVal1_0_4_10 && _zz__zz_minVal1_0_4_11)) || ((_zz_minVal1_0 && _zz_minVal1_0_1) && (_zz_minVal1_0_2 < _zz_minVal1_0_3))));
  assign minVal1_0 = (_zz_minVal1_0_4 ? minVal0_0 : minVal0_1);
  assign minIdx1_0 = (_zz_minVal1_0_4 ? minIdx0_0 : minIdx0_1);
  assign _zz_minVal1_1 = minVal0_3[15];
  assign _zz_minVal1_1_1 = minVal0_2[15];
  assign _zz_minVal1_1_2 = minVal0_3[14 : 0];
  assign _zz_minVal1_1_3 = minVal0_2[14 : 0];
  assign _zz_minVal1_1_4 = ((((_zz__zz_minVal1_1_4 == _zz__zz_minVal1_1_4_1) && (_zz__zz_minVal1_1_4_2 != _zz__zz_minVal1_1_4_3)) || ((_zz__zz_minVal1_1_4_4 == _zz__zz_minVal1_1_4_5) && (_zz__zz_minVal1_1_4_6 != _zz__zz_minVal1_1_4_7))) ? 1'b0 : (((_zz__zz_minVal1_1_4_8 && _zz__zz_minVal1_1_4_9) || (_zz__zz_minVal1_1_4_10 && _zz__zz_minVal1_1_4_11)) || ((_zz_minVal1_1 && _zz_minVal1_1_1) && (_zz_minVal1_1_2 < _zz_minVal1_1_3))));
  assign minVal1_1 = (_zz_minVal1_1_4 ? minVal0_2 : minVal0_3);
  assign minIdx1_1 = (_zz_minVal1_1_4 ? minIdx0_2 : minIdx0_3);
  assign _zz_minBGtA = minVal1_1[15];
  assign _zz_minBGtA_1 = minVal1_0[15];
  assign _zz_minBGtA_2 = minVal1_1[14 : 0];
  assign _zz_minBGtA_3 = minVal1_0[14 : 0];
  assign minBGtA = ((((_zz_minBGtA_4 == _zz_minBGtA_5) && (_zz_minBGtA_6 != _zz_minBGtA_7)) || ((_zz_minBGtA_8 == _zz_minBGtA_9) && (_zz_minBGtA_10 != _zz_minBGtA_11))) ? 1'b0 : (((_zz_minBGtA_12 && _zz_minBGtA_13) || (_zz_minBGtA_14 && _zz_minBGtA_15)) || ((_zz_minBGtA && _zz_minBGtA_1) && (_zz_minBGtA_2 < _zz_minBGtA_3))));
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
  assign _zz_when_Fp16Ops_l188 = (((sumElems_0[14 : 10] == 5'h0) && (sumElems_0[9 : 0] != 10'h0)) ? {sumElems_0[15],15'h0} : sumElems_0);
  assign _zz_when_Fp16Ops_l190 = (((sumElems_1[14 : 10] == 5'h0) && (sumElems_1[9 : 0] != 10'h0)) ? {sumElems_1[15],15'h0} : sumElems_1);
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
      _zz_sumL0_fp16_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176) begin
        if(when_Fp16Ops_l177) begin
          _zz_sumL0_fp16_0 = 16'h7e00;
        end else begin
          _zz_sumL0_fp16_0 = _zz_when_Fp16Ops_l188;
        end
      end else begin
        if(when_Fp16Ops_l182) begin
          _zz_sumL0_fp16_0 = _zz_when_Fp16Ops_l188;
        end else begin
          if(when_Fp16Ops_l184) begin
            _zz_sumL0_fp16_0 = _zz_when_Fp16Ops_l190;
          end else begin
            if(when_Fp16Ops_l186) begin
              _zz_sumL0_fp16_0 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188) begin
                _zz_sumL0_fp16_0 = _zz_when_Fp16Ops_l190;
              end else begin
                if(when_Fp16Ops_l190) begin
                  _zz_sumL0_fp16_0 = _zz_when_Fp16Ops_l188;
                end else begin
                  if(when_Fp16Ops_l236) begin
                    _zz_sumL0_fp16_0 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308) begin
                      _zz_sumL0_fp16_0 = {{_zz_when_Fp16Ops_l228_3,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310) begin
                        _zz_sumL0_fp16_0 = {_zz_when_Fp16Ops_l228_3,15'h0};
                      end else begin
                        _zz_sumL0_fp16_0 = {{_zz_when_Fp16Ops_l228_3,_zz__zz_sumL0_fp16_0},_zz_sumL0_fp16_0_1};
                      end
                    end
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
      _zz_sumL0_fp16_0_1 = 10'h0;
    end else begin
      _zz_sumL0_fp16_0_1 = _zz_when_Fp16Ops_l302_1[9 : 0];
    end
  end

  assign when_Fp16Ops_l308 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308));
  assign when_Fp16Ops_l310 = ($signed(_zz_when_Fp16Ops_l308) <= $signed(8'h0));
  assign when_Fp16Ops_l176 = (when_Fp16Ops_l182 && when_Fp16Ops_l184);
  assign when_Fp16Ops_l186 = (when_Fp16Ops_l188 && when_Fp16Ops_l190);
  assign sumL0_fp16_0 = _zz_sumL0_fp16_0;
  assign _zz_when_Fp16Ops_l188_1 = (((sumElems_2[14 : 10] == 5'h0) && (sumElems_2[9 : 0] != 10'h0)) ? {sumElems_2[15],15'h0} : sumElems_2);
  assign _zz_when_Fp16Ops_l190_1 = (((sumElems_3[14 : 10] == 5'h0) && (sumElems_3[9 : 0] != 10'h0)) ? {sumElems_3[15],15'h0} : sumElems_3);
  assign _zz_when_Fp16Ops_l177_2 = _zz_when_Fp16Ops_l188_1[15];
  assign _zz_when_Fp16Ops_l177_3 = _zz_when_Fp16Ops_l190_1[15];
  assign _zz_when_Fp16Ops_l217_4 = _zz_when_Fp16Ops_l188_1[14 : 10];
  assign _zz_when_Fp16Ops_l217_5 = _zz_when_Fp16Ops_l190_1[14 : 10];
  assign when_Fp16Ops_l188_1 = (_zz_when_Fp16Ops_l188_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_1 = (_zz_when_Fp16Ops_l190_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_1 = ((_zz_when_Fp16Ops_l188_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_1 = ((_zz_when_Fp16Ops_l190_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_1 = (((_zz_when_Fp16Ops_l188_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_1[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_1[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_1) begin
      _zz_sumL0_fp16_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_1) begin
        if(when_Fp16Ops_l177_1) begin
          _zz_sumL0_fp16_1 = 16'h7e00;
        end else begin
          _zz_sumL0_fp16_1 = _zz_when_Fp16Ops_l188_1;
        end
      end else begin
        if(when_Fp16Ops_l182_1) begin
          _zz_sumL0_fp16_1 = _zz_when_Fp16Ops_l188_1;
        end else begin
          if(when_Fp16Ops_l184_1) begin
            _zz_sumL0_fp16_1 = _zz_when_Fp16Ops_l190_1;
          end else begin
            if(when_Fp16Ops_l186_1) begin
              _zz_sumL0_fp16_1 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_1) begin
                _zz_sumL0_fp16_1 = _zz_when_Fp16Ops_l190_1;
              end else begin
                if(when_Fp16Ops_l190_1) begin
                  _zz_sumL0_fp16_1 = _zz_when_Fp16Ops_l188_1;
                end else begin
                  if(when_Fp16Ops_l236_1) begin
                    _zz_sumL0_fp16_1 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_1) begin
                      _zz_sumL0_fp16_1 = {{_zz_when_Fp16Ops_l228_7,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_1) begin
                        _zz_sumL0_fp16_1 = {_zz_when_Fp16Ops_l228_7,15'h0};
                      end else begin
                        _zz_sumL0_fp16_1 = {{_zz_when_Fp16Ops_l228_7,_zz__zz_sumL0_fp16_1},_zz_sumL0_fp16_1_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l228_5 = {1'b1,_zz_when_Fp16Ops_l190_1[9 : 0]};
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
      _zz_sumL0_fp16_1_1 = 10'h0;
    end else begin
      _zz_sumL0_fp16_1_1 = _zz_when_Fp16Ops_l302_3[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_1 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_1));
  assign when_Fp16Ops_l310_1 = ($signed(_zz_when_Fp16Ops_l308_1) <= $signed(8'h0));
  assign when_Fp16Ops_l176_1 = (when_Fp16Ops_l182_1 && when_Fp16Ops_l184_1);
  assign when_Fp16Ops_l186_1 = (when_Fp16Ops_l188_1 && when_Fp16Ops_l190_1);
  assign sumL0_fp16_1 = _zz_sumL0_fp16_1;
  assign _zz_when_Fp16Ops_l188_2 = (((sumElems_4[14 : 10] == 5'h0) && (sumElems_4[9 : 0] != 10'h0)) ? {sumElems_4[15],15'h0} : sumElems_4);
  assign _zz_when_Fp16Ops_l190_2 = (((sumElems_5[14 : 10] == 5'h0) && (sumElems_5[9 : 0] != 10'h0)) ? {sumElems_5[15],15'h0} : sumElems_5);
  assign _zz_when_Fp16Ops_l177_4 = _zz_when_Fp16Ops_l188_2[15];
  assign _zz_when_Fp16Ops_l177_5 = _zz_when_Fp16Ops_l190_2[15];
  assign _zz_when_Fp16Ops_l217_8 = _zz_when_Fp16Ops_l188_2[14 : 10];
  assign _zz_when_Fp16Ops_l217_9 = _zz_when_Fp16Ops_l190_2[14 : 10];
  assign when_Fp16Ops_l188_2 = (_zz_when_Fp16Ops_l188_2[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_2 = (_zz_when_Fp16Ops_l190_2[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_2 = ((_zz_when_Fp16Ops_l188_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_2 = ((_zz_when_Fp16Ops_l190_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_2 = (((_zz_when_Fp16Ops_l188_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_2[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_2[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_2) begin
      _zz_sumL0_fp16_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_2) begin
        if(when_Fp16Ops_l177_2) begin
          _zz_sumL0_fp16_2 = 16'h7e00;
        end else begin
          _zz_sumL0_fp16_2 = _zz_when_Fp16Ops_l188_2;
        end
      end else begin
        if(when_Fp16Ops_l182_2) begin
          _zz_sumL0_fp16_2 = _zz_when_Fp16Ops_l188_2;
        end else begin
          if(when_Fp16Ops_l184_2) begin
            _zz_sumL0_fp16_2 = _zz_when_Fp16Ops_l190_2;
          end else begin
            if(when_Fp16Ops_l186_2) begin
              _zz_sumL0_fp16_2 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_2) begin
                _zz_sumL0_fp16_2 = _zz_when_Fp16Ops_l190_2;
              end else begin
                if(when_Fp16Ops_l190_2) begin
                  _zz_sumL0_fp16_2 = _zz_when_Fp16Ops_l188_2;
                end else begin
                  if(when_Fp16Ops_l236_2) begin
                    _zz_sumL0_fp16_2 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_2) begin
                      _zz_sumL0_fp16_2 = {{_zz_when_Fp16Ops_l228_11,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_2) begin
                        _zz_sumL0_fp16_2 = {_zz_when_Fp16Ops_l228_11,15'h0};
                      end else begin
                        _zz_sumL0_fp16_2 = {{_zz_when_Fp16Ops_l228_11,_zz__zz_sumL0_fp16_2},_zz_sumL0_fp16_2_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l228_9 = {1'b1,_zz_when_Fp16Ops_l190_2[9 : 0]};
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
      _zz_sumL0_fp16_2_1 = 10'h0;
    end else begin
      _zz_sumL0_fp16_2_1 = _zz_when_Fp16Ops_l302_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_2 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_2));
  assign when_Fp16Ops_l310_2 = ($signed(_zz_when_Fp16Ops_l308_2) <= $signed(8'h0));
  assign when_Fp16Ops_l176_2 = (when_Fp16Ops_l182_2 && when_Fp16Ops_l184_2);
  assign when_Fp16Ops_l186_2 = (when_Fp16Ops_l188_2 && when_Fp16Ops_l190_2);
  assign sumL0_fp16_2 = _zz_sumL0_fp16_2;
  assign _zz_when_Fp16Ops_l188_3 = (((sumElems_6[14 : 10] == 5'h0) && (sumElems_6[9 : 0] != 10'h0)) ? {sumElems_6[15],15'h0} : sumElems_6);
  assign _zz_when_Fp16Ops_l190_3 = (((sumElems_7[14 : 10] == 5'h0) && (sumElems_7[9 : 0] != 10'h0)) ? {sumElems_7[15],15'h0} : sumElems_7);
  assign _zz_when_Fp16Ops_l177_6 = _zz_when_Fp16Ops_l188_3[15];
  assign _zz_when_Fp16Ops_l177_7 = _zz_when_Fp16Ops_l190_3[15];
  assign _zz_when_Fp16Ops_l217_12 = _zz_when_Fp16Ops_l188_3[14 : 10];
  assign _zz_when_Fp16Ops_l217_13 = _zz_when_Fp16Ops_l190_3[14 : 10];
  assign when_Fp16Ops_l188_3 = (_zz_when_Fp16Ops_l188_3[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_3 = (_zz_when_Fp16Ops_l190_3[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_3 = ((_zz_when_Fp16Ops_l188_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_3 = ((_zz_when_Fp16Ops_l190_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_3 = (((_zz_when_Fp16Ops_l188_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_3[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_3[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_3) begin
      _zz_sumL0_fp16_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_3) begin
        if(when_Fp16Ops_l177_3) begin
          _zz_sumL0_fp16_3 = 16'h7e00;
        end else begin
          _zz_sumL0_fp16_3 = _zz_when_Fp16Ops_l188_3;
        end
      end else begin
        if(when_Fp16Ops_l182_3) begin
          _zz_sumL0_fp16_3 = _zz_when_Fp16Ops_l188_3;
        end else begin
          if(when_Fp16Ops_l184_3) begin
            _zz_sumL0_fp16_3 = _zz_when_Fp16Ops_l190_3;
          end else begin
            if(when_Fp16Ops_l186_3) begin
              _zz_sumL0_fp16_3 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_3) begin
                _zz_sumL0_fp16_3 = _zz_when_Fp16Ops_l190_3;
              end else begin
                if(when_Fp16Ops_l190_3) begin
                  _zz_sumL0_fp16_3 = _zz_when_Fp16Ops_l188_3;
                end else begin
                  if(when_Fp16Ops_l236_3) begin
                    _zz_sumL0_fp16_3 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_3) begin
                      _zz_sumL0_fp16_3 = {{_zz_when_Fp16Ops_l228_15,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_3) begin
                        _zz_sumL0_fp16_3 = {_zz_when_Fp16Ops_l228_15,15'h0};
                      end else begin
                        _zz_sumL0_fp16_3 = {{_zz_when_Fp16Ops_l228_15,_zz__zz_sumL0_fp16_3},_zz_sumL0_fp16_3_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l228_13 = {1'b1,_zz_when_Fp16Ops_l190_3[9 : 0]};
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
      _zz_sumL0_fp16_3_1 = 10'h0;
    end else begin
      _zz_sumL0_fp16_3_1 = _zz_when_Fp16Ops_l302_7[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_3 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_3));
  assign when_Fp16Ops_l310_3 = ($signed(_zz_when_Fp16Ops_l308_3) <= $signed(8'h0));
  assign when_Fp16Ops_l176_3 = (when_Fp16Ops_l182_3 && when_Fp16Ops_l184_3);
  assign when_Fp16Ops_l186_3 = (when_Fp16Ops_l188_3 && when_Fp16Ops_l190_3);
  assign sumL0_fp16_3 = _zz_sumL0_fp16_3;
  assign _zz_when_Fp16Ops_l188_4 = (((sumL0_fp16_0[14 : 10] == 5'h0) && (sumL0_fp16_0[9 : 0] != 10'h0)) ? {sumL0_fp16_0[15],15'h0} : sumL0_fp16_0);
  assign _zz_when_Fp16Ops_l190_4 = (((sumL0_fp16_1[14 : 10] == 5'h0) && (sumL0_fp16_1[9 : 0] != 10'h0)) ? {sumL0_fp16_1[15],15'h0} : sumL0_fp16_1);
  assign _zz_when_Fp16Ops_l177_8 = _zz_when_Fp16Ops_l188_4[15];
  assign _zz_when_Fp16Ops_l177_9 = _zz_when_Fp16Ops_l190_4[15];
  assign _zz_when_Fp16Ops_l217_16 = _zz_when_Fp16Ops_l188_4[14 : 10];
  assign _zz_when_Fp16Ops_l217_17 = _zz_when_Fp16Ops_l190_4[14 : 10];
  assign when_Fp16Ops_l188_4 = (_zz_when_Fp16Ops_l188_4[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_4 = (_zz_when_Fp16Ops_l190_4[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_4 = ((_zz_when_Fp16Ops_l188_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_4[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_4 = ((_zz_when_Fp16Ops_l190_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_4[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_4 = (((_zz_when_Fp16Ops_l188_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_4[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_4[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_4) begin
      _zz_sumL1_fp16_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_4) begin
        if(when_Fp16Ops_l177_4) begin
          _zz_sumL1_fp16_0 = 16'h7e00;
        end else begin
          _zz_sumL1_fp16_0 = _zz_when_Fp16Ops_l188_4;
        end
      end else begin
        if(when_Fp16Ops_l182_4) begin
          _zz_sumL1_fp16_0 = _zz_when_Fp16Ops_l188_4;
        end else begin
          if(when_Fp16Ops_l184_4) begin
            _zz_sumL1_fp16_0 = _zz_when_Fp16Ops_l190_4;
          end else begin
            if(when_Fp16Ops_l186_4) begin
              _zz_sumL1_fp16_0 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_4) begin
                _zz_sumL1_fp16_0 = _zz_when_Fp16Ops_l190_4;
              end else begin
                if(when_Fp16Ops_l190_4) begin
                  _zz_sumL1_fp16_0 = _zz_when_Fp16Ops_l188_4;
                end else begin
                  if(when_Fp16Ops_l236_4) begin
                    _zz_sumL1_fp16_0 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_4) begin
                      _zz_sumL1_fp16_0 = {{_zz_when_Fp16Ops_l228_19,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_4) begin
                        _zz_sumL1_fp16_0 = {_zz_when_Fp16Ops_l228_19,15'h0};
                      end else begin
                        _zz_sumL1_fp16_0 = {{_zz_when_Fp16Ops_l228_19,_zz__zz_sumL1_fp16_0},_zz_sumL1_fp16_0_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l228_17 = {1'b1,_zz_when_Fp16Ops_l190_4[9 : 0]};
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
      _zz_sumL1_fp16_0_1 = 10'h0;
    end else begin
      _zz_sumL1_fp16_0_1 = _zz_when_Fp16Ops_l302_9[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_4 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_4));
  assign when_Fp16Ops_l310_4 = ($signed(_zz_when_Fp16Ops_l308_4) <= $signed(8'h0));
  assign when_Fp16Ops_l176_4 = (when_Fp16Ops_l182_4 && when_Fp16Ops_l184_4);
  assign when_Fp16Ops_l186_4 = (when_Fp16Ops_l188_4 && when_Fp16Ops_l190_4);
  assign sumL1_fp16_0 = _zz_sumL1_fp16_0;
  assign _zz_when_Fp16Ops_l188_5 = (((sumL0_fp16_2[14 : 10] == 5'h0) && (sumL0_fp16_2[9 : 0] != 10'h0)) ? {sumL0_fp16_2[15],15'h0} : sumL0_fp16_2);
  assign _zz_when_Fp16Ops_l190_5 = (((sumL0_fp16_3[14 : 10] == 5'h0) && (sumL0_fp16_3[9 : 0] != 10'h0)) ? {sumL0_fp16_3[15],15'h0} : sumL0_fp16_3);
  assign _zz_when_Fp16Ops_l177_10 = _zz_when_Fp16Ops_l188_5[15];
  assign _zz_when_Fp16Ops_l177_11 = _zz_when_Fp16Ops_l190_5[15];
  assign _zz_when_Fp16Ops_l217_20 = _zz_when_Fp16Ops_l188_5[14 : 10];
  assign _zz_when_Fp16Ops_l217_21 = _zz_when_Fp16Ops_l190_5[14 : 10];
  assign when_Fp16Ops_l188_5 = (_zz_when_Fp16Ops_l188_5[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_5 = (_zz_when_Fp16Ops_l190_5[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_5 = ((_zz_when_Fp16Ops_l188_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_5 = ((_zz_when_Fp16Ops_l190_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_5 = (((_zz_when_Fp16Ops_l188_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_5[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_5[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_5) begin
      _zz_sumL1_fp16_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_5) begin
        if(when_Fp16Ops_l177_5) begin
          _zz_sumL1_fp16_1 = 16'h7e00;
        end else begin
          _zz_sumL1_fp16_1 = _zz_when_Fp16Ops_l188_5;
        end
      end else begin
        if(when_Fp16Ops_l182_5) begin
          _zz_sumL1_fp16_1 = _zz_when_Fp16Ops_l188_5;
        end else begin
          if(when_Fp16Ops_l184_5) begin
            _zz_sumL1_fp16_1 = _zz_when_Fp16Ops_l190_5;
          end else begin
            if(when_Fp16Ops_l186_5) begin
              _zz_sumL1_fp16_1 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_5) begin
                _zz_sumL1_fp16_1 = _zz_when_Fp16Ops_l190_5;
              end else begin
                if(when_Fp16Ops_l190_5) begin
                  _zz_sumL1_fp16_1 = _zz_when_Fp16Ops_l188_5;
                end else begin
                  if(when_Fp16Ops_l236_5) begin
                    _zz_sumL1_fp16_1 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_5) begin
                      _zz_sumL1_fp16_1 = {{_zz_when_Fp16Ops_l228_23,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_5) begin
                        _zz_sumL1_fp16_1 = {_zz_when_Fp16Ops_l228_23,15'h0};
                      end else begin
                        _zz_sumL1_fp16_1 = {{_zz_when_Fp16Ops_l228_23,_zz__zz_sumL1_fp16_1},_zz_sumL1_fp16_1_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l228_21 = {1'b1,_zz_when_Fp16Ops_l190_5[9 : 0]};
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
      _zz_sumL1_fp16_1_1 = 10'h0;
    end else begin
      _zz_sumL1_fp16_1_1 = _zz_when_Fp16Ops_l302_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_5 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_5));
  assign when_Fp16Ops_l310_5 = ($signed(_zz_when_Fp16Ops_l308_5) <= $signed(8'h0));
  assign when_Fp16Ops_l176_5 = (when_Fp16Ops_l182_5 && when_Fp16Ops_l184_5);
  assign when_Fp16Ops_l186_5 = (when_Fp16Ops_l188_5 && when_Fp16Ops_l190_5);
  assign sumL1_fp16_1 = _zz_sumL1_fp16_1;
  assign _zz_sumResult_fp16 = (((sumL1_fp16_0[14 : 10] == 5'h0) && (sumL1_fp16_0[9 : 0] != 10'h0)) ? {sumL1_fp16_0[15],15'h0} : sumL1_fp16_0);
  assign _zz_sumResult_fp16_1 = (((sumL1_fp16_1[14 : 10] == 5'h0) && (sumL1_fp16_1[9 : 0] != 10'h0)) ? {sumL1_fp16_1[15],15'h0} : sumL1_fp16_1);
  assign _zz_when_Fp16Ops_l177_12 = _zz_sumResult_fp16[15];
  assign _zz_when_Fp16Ops_l177_13 = _zz_sumResult_fp16_1[15];
  assign _zz_when_Fp16Ops_l217_24 = _zz_sumResult_fp16[14 : 10];
  assign _zz_when_Fp16Ops_l217_25 = _zz_sumResult_fp16_1[14 : 10];
  assign when_Fp16Ops_l188_6 = (_zz_sumResult_fp16[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_6 = (_zz_sumResult_fp16_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_6 = ((_zz_sumResult_fp16[14 : 10] == 5'h1f) && (_zz_sumResult_fp16[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_6 = ((_zz_sumResult_fp16_1[14 : 10] == 5'h1f) && (_zz_sumResult_fp16_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_6 = (((_zz_sumResult_fp16[14 : 10] == 5'h1f) && (_zz_sumResult_fp16[9 : 0] != 10'h0)) || ((_zz_sumResult_fp16_1[14 : 10] == 5'h1f) && (_zz_sumResult_fp16_1[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_6) begin
      sumResult_fp16 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_6) begin
        if(when_Fp16Ops_l177_6) begin
          sumResult_fp16 = 16'h7e00;
        end else begin
          sumResult_fp16 = _zz_sumResult_fp16;
        end
      end else begin
        if(when_Fp16Ops_l182_6) begin
          sumResult_fp16 = _zz_sumResult_fp16;
        end else begin
          if(when_Fp16Ops_l184_6) begin
            sumResult_fp16 = _zz_sumResult_fp16_1;
          end else begin
            if(when_Fp16Ops_l186_6) begin
              sumResult_fp16 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_6) begin
                sumResult_fp16 = _zz_sumResult_fp16_1;
              end else begin
                if(when_Fp16Ops_l190_6) begin
                  sumResult_fp16 = _zz_sumResult_fp16;
                end else begin
                  if(when_Fp16Ops_l236_6) begin
                    sumResult_fp16 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_6) begin
                      sumResult_fp16 = {{_zz_sumResult_fp16_2,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_6) begin
                        sumResult_fp16 = {_zz_sumResult_fp16_2,15'h0};
                      end else begin
                        sumResult_fp16 = {{_zz_sumResult_fp16_2,_zz_sumResult_fp16_6},_zz_sumResult_fp16_5};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l228_24 = {1'b1,_zz_sumResult_fp16[9 : 0]};
  assign _zz_when_Fp16Ops_l228_25 = {1'b1,_zz_sumResult_fp16_1[9 : 0]};
  assign _zz_when_Fp16Ops_l228_26 = ((_zz_when_Fp16Ops_l217_24 < _zz_when_Fp16Ops_l217_25) || ((_zz_when_Fp16Ops_l217_25 == _zz_when_Fp16Ops_l217_24) && (_zz_when_Fp16Ops_l228_24 < _zz_when_Fp16Ops_l228_25)));
  assign _zz_sumResult_fp16_2 = (_zz_when_Fp16Ops_l228_26 ? _zz_when_Fp16Ops_l177_13 : _zz_when_Fp16Ops_l177_12);
  assign _zz_sumResult_fp16_3 = (_zz_when_Fp16Ops_l228_26 ? _zz_when_Fp16Ops_l217_25 : _zz_when_Fp16Ops_l217_24);
  assign _zz_when_Fp16Ops_l217_26 = (_zz_sumResult_fp16_3 - (_zz_when_Fp16Ops_l228_26 ? _zz_when_Fp16Ops_l217_24 : _zz_when_Fp16Ops_l217_25));
  assign _zz_when_Fp16Ops_l236_18 = {(_zz_when_Fp16Ops_l228_26 ? _zz_when_Fp16Ops_l228_25 : _zz_when_Fp16Ops_l228_24),2'b00};
  assign when_Fp16Ops_l217_6 = (5'h0d <= _zz_when_Fp16Ops_l217_26);
  always @(*) begin
    if(when_Fp16Ops_l217_6) begin
      _zz_when_Fp16Ops_l236_19 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_19 = ({(_zz_when_Fp16Ops_l228_26 ? _zz_when_Fp16Ops_l228_24 : _zz_when_Fp16Ops_l228_25),2'b00} >>> _zz_when_Fp16Ops_l217_26);
    end
  end

  assign when_Fp16Ops_l228_6 = (_zz_sumResult_fp16_2 != (_zz_when_Fp16Ops_l228_26 ? _zz_when_Fp16Ops_l177_12 : _zz_when_Fp16Ops_l177_13));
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
  assign _zz_sumResult_fp16_4 = ($signed(_zz__zz_sumResult_fp16_4) + $signed(_zz__zz_sumResult_fp16_4_6));
  always @(*) begin
    if(when_Fp16Ops_l302_6) begin
      _zz_sumResult_fp16_5 = 10'h0;
    end else begin
      _zz_sumResult_fp16_5 = _zz_when_Fp16Ops_l302_13[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_6 = ($signed(8'h1f) <= $signed(_zz_sumResult_fp16_4));
  assign when_Fp16Ops_l310_6 = ($signed(_zz_sumResult_fp16_4) <= $signed(8'h0));
  assign when_Fp16Ops_l176_6 = (when_Fp16Ops_l182_6 && when_Fp16Ops_l184_6);
  assign when_Fp16Ops_l186_6 = (when_Fp16Ops_l188_6 && when_Fp16Ops_l190_6);
  assign _zz_sumElems32_0 = (((sumElems_0[14 : 10] == 5'h0) && (sumElems_0[9 : 0] != 10'h0)) ? {sumElems_0[15],15'h0} : sumElems_0);
  assign _zz_when_Fp16Ops_l473 = _zz_sumElems32_0[14 : 10];
  assign when_Fp16Ops_l473 = (_zz_when_Fp16Ops_l473 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473) begin
      _zz_sumElems32_0_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475) begin
        _zz_sumElems32_0_1 = 8'hff;
      end else begin
        _zz_sumElems32_0_1 = (_zz__zz_sumElems32_0_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475 = (_zz_when_Fp16Ops_l473 == 5'h1f);
  assign sumElems32_0 = {{_zz_sumElems32_0[15],_zz_sumElems32_0_1},{_zz_sumElems32_0[9 : 0],13'h0}};
  assign _zz_sumElems32_1 = (((sumElems_1[14 : 10] == 5'h0) && (sumElems_1[9 : 0] != 10'h0)) ? {sumElems_1[15],15'h0} : sumElems_1);
  assign _zz_when_Fp16Ops_l473_1 = _zz_sumElems32_1[14 : 10];
  assign when_Fp16Ops_l473_1 = (_zz_when_Fp16Ops_l473_1 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_1) begin
      _zz_sumElems32_1_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_1) begin
        _zz_sumElems32_1_1 = 8'hff;
      end else begin
        _zz_sumElems32_1_1 = (_zz__zz_sumElems32_1_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_1 = (_zz_when_Fp16Ops_l473_1 == 5'h1f);
  assign sumElems32_1 = {{_zz_sumElems32_1[15],_zz_sumElems32_1_1},{_zz_sumElems32_1[9 : 0],13'h0}};
  assign _zz_sumElems32_2 = (((sumElems_2[14 : 10] == 5'h0) && (sumElems_2[9 : 0] != 10'h0)) ? {sumElems_2[15],15'h0} : sumElems_2);
  assign _zz_when_Fp16Ops_l473_2 = _zz_sumElems32_2[14 : 10];
  assign when_Fp16Ops_l473_2 = (_zz_when_Fp16Ops_l473_2 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_2) begin
      _zz_sumElems32_2_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_2) begin
        _zz_sumElems32_2_1 = 8'hff;
      end else begin
        _zz_sumElems32_2_1 = (_zz__zz_sumElems32_2_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_2 = (_zz_when_Fp16Ops_l473_2 == 5'h1f);
  assign sumElems32_2 = {{_zz_sumElems32_2[15],_zz_sumElems32_2_1},{_zz_sumElems32_2[9 : 0],13'h0}};
  assign _zz_sumElems32_3 = (((sumElems_3[14 : 10] == 5'h0) && (sumElems_3[9 : 0] != 10'h0)) ? {sumElems_3[15],15'h0} : sumElems_3);
  assign _zz_when_Fp16Ops_l473_3 = _zz_sumElems32_3[14 : 10];
  assign when_Fp16Ops_l473_3 = (_zz_when_Fp16Ops_l473_3 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_3) begin
      _zz_sumElems32_3_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_3) begin
        _zz_sumElems32_3_1 = 8'hff;
      end else begin
        _zz_sumElems32_3_1 = (_zz__zz_sumElems32_3_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_3 = (_zz_when_Fp16Ops_l473_3 == 5'h1f);
  assign sumElems32_3 = {{_zz_sumElems32_3[15],_zz_sumElems32_3_1},{_zz_sumElems32_3[9 : 0],13'h0}};
  assign _zz_sumElems32_4 = (((sumElems_4[14 : 10] == 5'h0) && (sumElems_4[9 : 0] != 10'h0)) ? {sumElems_4[15],15'h0} : sumElems_4);
  assign _zz_when_Fp16Ops_l473_4 = _zz_sumElems32_4[14 : 10];
  assign when_Fp16Ops_l473_4 = (_zz_when_Fp16Ops_l473_4 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_4) begin
      _zz_sumElems32_4_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_4) begin
        _zz_sumElems32_4_1 = 8'hff;
      end else begin
        _zz_sumElems32_4_1 = (_zz__zz_sumElems32_4_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_4 = (_zz_when_Fp16Ops_l473_4 == 5'h1f);
  assign sumElems32_4 = {{_zz_sumElems32_4[15],_zz_sumElems32_4_1},{_zz_sumElems32_4[9 : 0],13'h0}};
  assign _zz_sumElems32_5 = (((sumElems_5[14 : 10] == 5'h0) && (sumElems_5[9 : 0] != 10'h0)) ? {sumElems_5[15],15'h0} : sumElems_5);
  assign _zz_when_Fp16Ops_l473_5 = _zz_sumElems32_5[14 : 10];
  assign when_Fp16Ops_l473_5 = (_zz_when_Fp16Ops_l473_5 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_5) begin
      _zz_sumElems32_5_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_5) begin
        _zz_sumElems32_5_1 = 8'hff;
      end else begin
        _zz_sumElems32_5_1 = (_zz__zz_sumElems32_5_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_5 = (_zz_when_Fp16Ops_l473_5 == 5'h1f);
  assign sumElems32_5 = {{_zz_sumElems32_5[15],_zz_sumElems32_5_1},{_zz_sumElems32_5[9 : 0],13'h0}};
  assign _zz_sumElems32_6 = (((sumElems_6[14 : 10] == 5'h0) && (sumElems_6[9 : 0] != 10'h0)) ? {sumElems_6[15],15'h0} : sumElems_6);
  assign _zz_when_Fp16Ops_l473_6 = _zz_sumElems32_6[14 : 10];
  assign when_Fp16Ops_l473_6 = (_zz_when_Fp16Ops_l473_6 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_6) begin
      _zz_sumElems32_6_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_6) begin
        _zz_sumElems32_6_1 = 8'hff;
      end else begin
        _zz_sumElems32_6_1 = (_zz__zz_sumElems32_6_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_6 = (_zz_when_Fp16Ops_l473_6 == 5'h1f);
  assign sumElems32_6 = {{_zz_sumElems32_6[15],_zz_sumElems32_6_1},{_zz_sumElems32_6[9 : 0],13'h0}};
  assign _zz_sumElems32_7 = (((sumElems_7[14 : 10] == 5'h0) && (sumElems_7[9 : 0] != 10'h0)) ? {sumElems_7[15],15'h0} : sumElems_7);
  assign _zz_when_Fp16Ops_l473_7 = _zz_sumElems32_7[14 : 10];
  assign when_Fp16Ops_l473_7 = (_zz_when_Fp16Ops_l473_7 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_7) begin
      _zz_sumElems32_7_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_7) begin
        _zz_sumElems32_7_1 = 8'hff;
      end else begin
        _zz_sumElems32_7_1 = (_zz__zz_sumElems32_7_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_7 = (_zz_when_Fp16Ops_l473_7 == 5'h1f);
  assign sumElems32_7 = {{_zz_sumElems32_7[15],_zz_sumElems32_7_1},{_zz_sumElems32_7[9 : 0],13'h0}};
  assign _zz_when_Fp16Ops_l521 = sumElems32_0[31];
  assign _zz_when_Fp16Ops_l521_1 = sumElems32_1[31];
  assign _zz_when_Fp16Ops_l560 = sumElems32_0[30 : 23];
  assign _zz_when_Fp16Ops_l560_1 = sumElems32_1[30 : 23];
  assign when_Fp16Ops_l532 = (sumElems32_0[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534 = (sumElems32_1[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526 = ((sumElems32_0[30 : 23] == 8'hff) && (sumElems32_0[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528 = ((sumElems32_1[30 : 23] == 8'hff) && (sumElems32_1[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517 = (((sumElems32_0[30 : 23] == 8'hff) && (sumElems32_0[22 : 0] != 23'h0)) || ((sumElems32_1[30 : 23] == 8'hff) && (sumElems32_1[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517) begin
      _zz_sumL0_fp32_0 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520) begin
        if(when_Fp16Ops_l521) begin
          _zz_sumL0_fp32_0 = 32'h7fc00000;
        end else begin
          _zz_sumL0_fp32_0 = sumElems32_0;
        end
      end else begin
        if(when_Fp16Ops_l526) begin
          _zz_sumL0_fp32_0 = sumElems32_0;
        end else begin
          if(when_Fp16Ops_l528) begin
            _zz_sumL0_fp32_0 = sumElems32_1;
          end else begin
            if(when_Fp16Ops_l530) begin
              _zz_sumL0_fp32_0 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532) begin
                _zz_sumL0_fp32_0 = sumElems32_1;
              end else begin
                if(when_Fp16Ops_l534) begin
                  _zz_sumL0_fp32_0 = sumElems32_0;
                end else begin
                  if(when_Fp16Ops_l579) begin
                    _zz_sumL0_fp32_0 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632) begin
                      _zz_sumL0_fp32_0 = {{_zz_when_Fp16Ops_l571_3,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634) begin
                        _zz_sumL0_fp32_0 = {_zz_when_Fp16Ops_l571_3,31'h0};
                      end else begin
                        _zz_sumL0_fp32_0 = {{_zz_when_Fp16Ops_l571_3,_zz__zz_sumL0_fp32_0},_zz_sumL0_fp32_0_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l571 = {1'b1,sumElems32_0[22 : 0]};
  assign _zz_when_Fp16Ops_l571_1 = {1'b1,sumElems32_1[22 : 0]};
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
      _zz_sumL0_fp32_0_1 = 23'h0;
    end else begin
      _zz_sumL0_fp32_0_1 = _zz_when_Fp16Ops_l626_1[22 : 0];
    end
  end

  assign when_Fp16Ops_l632 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632));
  assign when_Fp16Ops_l634 = ($signed(_zz_when_Fp16Ops_l632) <= $signed(10'h0));
  assign when_Fp16Ops_l520 = (when_Fp16Ops_l526 && when_Fp16Ops_l528);
  assign when_Fp16Ops_l530 = (when_Fp16Ops_l532 && when_Fp16Ops_l534);
  assign sumL0_fp32_0 = _zz_sumL0_fp32_0;
  assign _zz_when_Fp16Ops_l521_2 = sumElems32_2[31];
  assign _zz_when_Fp16Ops_l521_3 = sumElems32_3[31];
  assign _zz_when_Fp16Ops_l560_4 = sumElems32_2[30 : 23];
  assign _zz_when_Fp16Ops_l560_5 = sumElems32_3[30 : 23];
  assign when_Fp16Ops_l532_1 = (sumElems32_2[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_1 = (sumElems32_3[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_1 = ((sumElems32_2[30 : 23] == 8'hff) && (sumElems32_2[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_1 = ((sumElems32_3[30 : 23] == 8'hff) && (sumElems32_3[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_1 = (((sumElems32_2[30 : 23] == 8'hff) && (sumElems32_2[22 : 0] != 23'h0)) || ((sumElems32_3[30 : 23] == 8'hff) && (sumElems32_3[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_1) begin
      _zz_sumL0_fp32_1 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_1) begin
        if(when_Fp16Ops_l521_1) begin
          _zz_sumL0_fp32_1 = 32'h7fc00000;
        end else begin
          _zz_sumL0_fp32_1 = sumElems32_2;
        end
      end else begin
        if(when_Fp16Ops_l526_1) begin
          _zz_sumL0_fp32_1 = sumElems32_2;
        end else begin
          if(when_Fp16Ops_l528_1) begin
            _zz_sumL0_fp32_1 = sumElems32_3;
          end else begin
            if(when_Fp16Ops_l530_1) begin
              _zz_sumL0_fp32_1 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_1) begin
                _zz_sumL0_fp32_1 = sumElems32_3;
              end else begin
                if(when_Fp16Ops_l534_1) begin
                  _zz_sumL0_fp32_1 = sumElems32_2;
                end else begin
                  if(when_Fp16Ops_l579_1) begin
                    _zz_sumL0_fp32_1 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_1) begin
                      _zz_sumL0_fp32_1 = {{_zz_when_Fp16Ops_l571_7,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_1) begin
                        _zz_sumL0_fp32_1 = {_zz_when_Fp16Ops_l571_7,31'h0};
                      end else begin
                        _zz_sumL0_fp32_1 = {{_zz_when_Fp16Ops_l571_7,_zz__zz_sumL0_fp32_1},_zz_sumL0_fp32_1_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l571_4 = {1'b1,sumElems32_2[22 : 0]};
  assign _zz_when_Fp16Ops_l571_5 = {1'b1,sumElems32_3[22 : 0]};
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
      _zz_sumL0_fp32_1_1 = 23'h0;
    end else begin
      _zz_sumL0_fp32_1_1 = _zz_when_Fp16Ops_l626_3[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_1 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_1));
  assign when_Fp16Ops_l634_1 = ($signed(_zz_when_Fp16Ops_l632_1) <= $signed(10'h0));
  assign when_Fp16Ops_l520_1 = (when_Fp16Ops_l526_1 && when_Fp16Ops_l528_1);
  assign when_Fp16Ops_l530_1 = (when_Fp16Ops_l532_1 && when_Fp16Ops_l534_1);
  assign sumL0_fp32_1 = _zz_sumL0_fp32_1;
  assign _zz_when_Fp16Ops_l521_4 = sumElems32_4[31];
  assign _zz_when_Fp16Ops_l521_5 = sumElems32_5[31];
  assign _zz_when_Fp16Ops_l560_8 = sumElems32_4[30 : 23];
  assign _zz_when_Fp16Ops_l560_9 = sumElems32_5[30 : 23];
  assign when_Fp16Ops_l532_2 = (sumElems32_4[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_2 = (sumElems32_5[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_2 = ((sumElems32_4[30 : 23] == 8'hff) && (sumElems32_4[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_2 = ((sumElems32_5[30 : 23] == 8'hff) && (sumElems32_5[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_2 = (((sumElems32_4[30 : 23] == 8'hff) && (sumElems32_4[22 : 0] != 23'h0)) || ((sumElems32_5[30 : 23] == 8'hff) && (sumElems32_5[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_2) begin
      _zz_sumL0_fp32_2 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_2) begin
        if(when_Fp16Ops_l521_2) begin
          _zz_sumL0_fp32_2 = 32'h7fc00000;
        end else begin
          _zz_sumL0_fp32_2 = sumElems32_4;
        end
      end else begin
        if(when_Fp16Ops_l526_2) begin
          _zz_sumL0_fp32_2 = sumElems32_4;
        end else begin
          if(when_Fp16Ops_l528_2) begin
            _zz_sumL0_fp32_2 = sumElems32_5;
          end else begin
            if(when_Fp16Ops_l530_2) begin
              _zz_sumL0_fp32_2 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_2) begin
                _zz_sumL0_fp32_2 = sumElems32_5;
              end else begin
                if(when_Fp16Ops_l534_2) begin
                  _zz_sumL0_fp32_2 = sumElems32_4;
                end else begin
                  if(when_Fp16Ops_l579_2) begin
                    _zz_sumL0_fp32_2 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_2) begin
                      _zz_sumL0_fp32_2 = {{_zz_when_Fp16Ops_l571_11,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_2) begin
                        _zz_sumL0_fp32_2 = {_zz_when_Fp16Ops_l571_11,31'h0};
                      end else begin
                        _zz_sumL0_fp32_2 = {{_zz_when_Fp16Ops_l571_11,_zz__zz_sumL0_fp32_2},_zz_sumL0_fp32_2_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l571_8 = {1'b1,sumElems32_4[22 : 0]};
  assign _zz_when_Fp16Ops_l571_9 = {1'b1,sumElems32_5[22 : 0]};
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
      _zz_sumL0_fp32_2_1 = 23'h0;
    end else begin
      _zz_sumL0_fp32_2_1 = _zz_when_Fp16Ops_l626_5[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_2 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_2));
  assign when_Fp16Ops_l634_2 = ($signed(_zz_when_Fp16Ops_l632_2) <= $signed(10'h0));
  assign when_Fp16Ops_l520_2 = (when_Fp16Ops_l526_2 && when_Fp16Ops_l528_2);
  assign when_Fp16Ops_l530_2 = (when_Fp16Ops_l532_2 && when_Fp16Ops_l534_2);
  assign sumL0_fp32_2 = _zz_sumL0_fp32_2;
  assign _zz_when_Fp16Ops_l521_6 = sumElems32_6[31];
  assign _zz_when_Fp16Ops_l521_7 = sumElems32_7[31];
  assign _zz_when_Fp16Ops_l560_12 = sumElems32_6[30 : 23];
  assign _zz_when_Fp16Ops_l560_13 = sumElems32_7[30 : 23];
  assign when_Fp16Ops_l532_3 = (sumElems32_6[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_3 = (sumElems32_7[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_3 = ((sumElems32_6[30 : 23] == 8'hff) && (sumElems32_6[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_3 = ((sumElems32_7[30 : 23] == 8'hff) && (sumElems32_7[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_3 = (((sumElems32_6[30 : 23] == 8'hff) && (sumElems32_6[22 : 0] != 23'h0)) || ((sumElems32_7[30 : 23] == 8'hff) && (sumElems32_7[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_3) begin
      _zz_sumL0_fp32_3 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_3) begin
        if(when_Fp16Ops_l521_3) begin
          _zz_sumL0_fp32_3 = 32'h7fc00000;
        end else begin
          _zz_sumL0_fp32_3 = sumElems32_6;
        end
      end else begin
        if(when_Fp16Ops_l526_3) begin
          _zz_sumL0_fp32_3 = sumElems32_6;
        end else begin
          if(when_Fp16Ops_l528_3) begin
            _zz_sumL0_fp32_3 = sumElems32_7;
          end else begin
            if(when_Fp16Ops_l530_3) begin
              _zz_sumL0_fp32_3 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_3) begin
                _zz_sumL0_fp32_3 = sumElems32_7;
              end else begin
                if(when_Fp16Ops_l534_3) begin
                  _zz_sumL0_fp32_3 = sumElems32_6;
                end else begin
                  if(when_Fp16Ops_l579_3) begin
                    _zz_sumL0_fp32_3 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_3) begin
                      _zz_sumL0_fp32_3 = {{_zz_when_Fp16Ops_l571_15,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_3) begin
                        _zz_sumL0_fp32_3 = {_zz_when_Fp16Ops_l571_15,31'h0};
                      end else begin
                        _zz_sumL0_fp32_3 = {{_zz_when_Fp16Ops_l571_15,_zz__zz_sumL0_fp32_3},_zz_sumL0_fp32_3_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l571_12 = {1'b1,sumElems32_6[22 : 0]};
  assign _zz_when_Fp16Ops_l571_13 = {1'b1,sumElems32_7[22 : 0]};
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
      _zz_sumL0_fp32_3_1 = 23'h0;
    end else begin
      _zz_sumL0_fp32_3_1 = _zz_when_Fp16Ops_l626_7[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_3 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_3));
  assign when_Fp16Ops_l634_3 = ($signed(_zz_when_Fp16Ops_l632_3) <= $signed(10'h0));
  assign when_Fp16Ops_l520_3 = (when_Fp16Ops_l526_3 && when_Fp16Ops_l528_3);
  assign when_Fp16Ops_l530_3 = (when_Fp16Ops_l532_3 && when_Fp16Ops_l534_3);
  assign sumL0_fp32_3 = _zz_sumL0_fp32_3;
  assign _zz_when_Fp16Ops_l521_8 = sumL0_fp32_0[31];
  assign _zz_when_Fp16Ops_l521_9 = sumL0_fp32_1[31];
  assign _zz_when_Fp16Ops_l560_16 = sumL0_fp32_0[30 : 23];
  assign _zz_when_Fp16Ops_l560_17 = sumL0_fp32_1[30 : 23];
  assign when_Fp16Ops_l532_4 = (sumL0_fp32_0[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_4 = (sumL0_fp32_1[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_4 = ((sumL0_fp32_0[30 : 23] == 8'hff) && (sumL0_fp32_0[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_4 = ((sumL0_fp32_1[30 : 23] == 8'hff) && (sumL0_fp32_1[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_4 = (((sumL0_fp32_0[30 : 23] == 8'hff) && (sumL0_fp32_0[22 : 0] != 23'h0)) || ((sumL0_fp32_1[30 : 23] == 8'hff) && (sumL0_fp32_1[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_4) begin
      _zz_sumL1_fp32_0 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_4) begin
        if(when_Fp16Ops_l521_4) begin
          _zz_sumL1_fp32_0 = 32'h7fc00000;
        end else begin
          _zz_sumL1_fp32_0 = sumL0_fp32_0;
        end
      end else begin
        if(when_Fp16Ops_l526_4) begin
          _zz_sumL1_fp32_0 = sumL0_fp32_0;
        end else begin
          if(when_Fp16Ops_l528_4) begin
            _zz_sumL1_fp32_0 = sumL0_fp32_1;
          end else begin
            if(when_Fp16Ops_l530_4) begin
              _zz_sumL1_fp32_0 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_4) begin
                _zz_sumL1_fp32_0 = sumL0_fp32_1;
              end else begin
                if(when_Fp16Ops_l534_4) begin
                  _zz_sumL1_fp32_0 = sumL0_fp32_0;
                end else begin
                  if(when_Fp16Ops_l579_4) begin
                    _zz_sumL1_fp32_0 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_4) begin
                      _zz_sumL1_fp32_0 = {{_zz_when_Fp16Ops_l571_19,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_4) begin
                        _zz_sumL1_fp32_0 = {_zz_when_Fp16Ops_l571_19,31'h0};
                      end else begin
                        _zz_sumL1_fp32_0 = {{_zz_when_Fp16Ops_l571_19,_zz__zz_sumL1_fp32_0},_zz_sumL1_fp32_0_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l571_16 = {1'b1,sumL0_fp32_0[22 : 0]};
  assign _zz_when_Fp16Ops_l571_17 = {1'b1,sumL0_fp32_1[22 : 0]};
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
      _zz_sumL1_fp32_0_1 = 23'h0;
    end else begin
      _zz_sumL1_fp32_0_1 = _zz_when_Fp16Ops_l626_9[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_4 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_4));
  assign when_Fp16Ops_l634_4 = ($signed(_zz_when_Fp16Ops_l632_4) <= $signed(10'h0));
  assign when_Fp16Ops_l520_4 = (when_Fp16Ops_l526_4 && when_Fp16Ops_l528_4);
  assign when_Fp16Ops_l530_4 = (when_Fp16Ops_l532_4 && when_Fp16Ops_l534_4);
  assign sumL1_fp32_0 = _zz_sumL1_fp32_0;
  assign _zz_when_Fp16Ops_l521_10 = sumL0_fp32_2[31];
  assign _zz_when_Fp16Ops_l521_11 = sumL0_fp32_3[31];
  assign _zz_when_Fp16Ops_l560_20 = sumL0_fp32_2[30 : 23];
  assign _zz_when_Fp16Ops_l560_21 = sumL0_fp32_3[30 : 23];
  assign when_Fp16Ops_l532_5 = (sumL0_fp32_2[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_5 = (sumL0_fp32_3[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_5 = ((sumL0_fp32_2[30 : 23] == 8'hff) && (sumL0_fp32_2[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_5 = ((sumL0_fp32_3[30 : 23] == 8'hff) && (sumL0_fp32_3[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_5 = (((sumL0_fp32_2[30 : 23] == 8'hff) && (sumL0_fp32_2[22 : 0] != 23'h0)) || ((sumL0_fp32_3[30 : 23] == 8'hff) && (sumL0_fp32_3[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_5) begin
      _zz_sumL1_fp32_1 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_5) begin
        if(when_Fp16Ops_l521_5) begin
          _zz_sumL1_fp32_1 = 32'h7fc00000;
        end else begin
          _zz_sumL1_fp32_1 = sumL0_fp32_2;
        end
      end else begin
        if(when_Fp16Ops_l526_5) begin
          _zz_sumL1_fp32_1 = sumL0_fp32_2;
        end else begin
          if(when_Fp16Ops_l528_5) begin
            _zz_sumL1_fp32_1 = sumL0_fp32_3;
          end else begin
            if(when_Fp16Ops_l530_5) begin
              _zz_sumL1_fp32_1 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_5) begin
                _zz_sumL1_fp32_1 = sumL0_fp32_3;
              end else begin
                if(when_Fp16Ops_l534_5) begin
                  _zz_sumL1_fp32_1 = sumL0_fp32_2;
                end else begin
                  if(when_Fp16Ops_l579_5) begin
                    _zz_sumL1_fp32_1 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_5) begin
                      _zz_sumL1_fp32_1 = {{_zz_when_Fp16Ops_l571_23,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_5) begin
                        _zz_sumL1_fp32_1 = {_zz_when_Fp16Ops_l571_23,31'h0};
                      end else begin
                        _zz_sumL1_fp32_1 = {{_zz_when_Fp16Ops_l571_23,_zz__zz_sumL1_fp32_1},_zz_sumL1_fp32_1_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l571_20 = {1'b1,sumL0_fp32_2[22 : 0]};
  assign _zz_when_Fp16Ops_l571_21 = {1'b1,sumL0_fp32_3[22 : 0]};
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
      _zz_sumL1_fp32_1_1 = 23'h0;
    end else begin
      _zz_sumL1_fp32_1_1 = _zz_when_Fp16Ops_l626_11[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_5 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_5));
  assign when_Fp16Ops_l634_5 = ($signed(_zz_when_Fp16Ops_l632_5) <= $signed(10'h0));
  assign when_Fp16Ops_l520_5 = (when_Fp16Ops_l526_5 && when_Fp16Ops_l528_5);
  assign when_Fp16Ops_l530_5 = (when_Fp16Ops_l532_5 && when_Fp16Ops_l534_5);
  assign sumL1_fp32_1 = _zz_sumL1_fp32_1;
  assign _zz_when_Fp16Ops_l521_12 = sumL1_fp32_0[31];
  assign _zz_when_Fp16Ops_l521_13 = sumL1_fp32_1[31];
  assign _zz_when_Fp16Ops_l560_24 = sumL1_fp32_0[30 : 23];
  assign _zz_when_Fp16Ops_l560_25 = sumL1_fp32_1[30 : 23];
  assign when_Fp16Ops_l532_6 = (sumL1_fp32_0[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_6 = (sumL1_fp32_1[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_6 = ((sumL1_fp32_0[30 : 23] == 8'hff) && (sumL1_fp32_0[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_6 = ((sumL1_fp32_1[30 : 23] == 8'hff) && (sumL1_fp32_1[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_6 = (((sumL1_fp32_0[30 : 23] == 8'hff) && (sumL1_fp32_0[22 : 0] != 23'h0)) || ((sumL1_fp32_1[30 : 23] == 8'hff) && (sumL1_fp32_1[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_6) begin
      sumResult_fp32 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_6) begin
        if(when_Fp16Ops_l521_6) begin
          sumResult_fp32 = 32'h7fc00000;
        end else begin
          sumResult_fp32 = sumL1_fp32_0;
        end
      end else begin
        if(when_Fp16Ops_l526_6) begin
          sumResult_fp32 = sumL1_fp32_0;
        end else begin
          if(when_Fp16Ops_l528_6) begin
            sumResult_fp32 = sumL1_fp32_1;
          end else begin
            if(when_Fp16Ops_l530_6) begin
              sumResult_fp32 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_6) begin
                sumResult_fp32 = sumL1_fp32_1;
              end else begin
                if(when_Fp16Ops_l534_6) begin
                  sumResult_fp32 = sumL1_fp32_0;
                end else begin
                  if(when_Fp16Ops_l579_6) begin
                    sumResult_fp32 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_6) begin
                      sumResult_fp32 = {{_zz_sumResult_fp32,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_6) begin
                        sumResult_fp32 = {_zz_sumResult_fp32,31'h0};
                      end else begin
                        sumResult_fp32 = {{_zz_sumResult_fp32,_zz_sumResult_fp32_4},_zz_sumResult_fp32_3};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l571_24 = {1'b1,sumL1_fp32_0[22 : 0]};
  assign _zz_when_Fp16Ops_l571_25 = {1'b1,sumL1_fp32_1[22 : 0]};
  assign _zz_when_Fp16Ops_l571_26 = ((_zz_when_Fp16Ops_l560_24 < _zz_when_Fp16Ops_l560_25) || ((_zz_when_Fp16Ops_l560_25 == _zz_when_Fp16Ops_l560_24) && (_zz_when_Fp16Ops_l571_24 < _zz_when_Fp16Ops_l571_25)));
  assign _zz_sumResult_fp32 = (_zz_when_Fp16Ops_l571_26 ? _zz_when_Fp16Ops_l521_13 : _zz_when_Fp16Ops_l521_12);
  assign _zz_sumResult_fp32_1 = (_zz_when_Fp16Ops_l571_26 ? _zz_when_Fp16Ops_l560_25 : _zz_when_Fp16Ops_l560_24);
  assign _zz_when_Fp16Ops_l560_26 = (_zz_sumResult_fp32_1 - (_zz_when_Fp16Ops_l571_26 ? _zz_when_Fp16Ops_l560_24 : _zz_when_Fp16Ops_l560_25));
  assign _zz_when_Fp16Ops_l579_18 = {(_zz_when_Fp16Ops_l571_26 ? _zz_when_Fp16Ops_l571_25 : _zz_when_Fp16Ops_l571_24),2'b00};
  assign when_Fp16Ops_l560_6 = (8'h1a <= _zz_when_Fp16Ops_l560_26);
  always @(*) begin
    if(when_Fp16Ops_l560_6) begin
      _zz_when_Fp16Ops_l579_19 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_19 = ({(_zz_when_Fp16Ops_l571_26 ? _zz_when_Fp16Ops_l571_24 : _zz_when_Fp16Ops_l571_25),2'b00} >>> _zz_when_Fp16Ops_l560_26);
    end
  end

  assign when_Fp16Ops_l571_6 = (_zz_sumResult_fp32 != (_zz_when_Fp16Ops_l571_26 ? _zz_when_Fp16Ops_l521_12 : _zz_when_Fp16Ops_l521_13));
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
  assign _zz_sumResult_fp32_2 = ($signed(_zz__zz_sumResult_fp32_2) + $signed(_zz__zz_sumResult_fp32_2_6));
  always @(*) begin
    if(when_Fp16Ops_l626_6) begin
      _zz_sumResult_fp32_3 = 23'h0;
    end else begin
      _zz_sumResult_fp32_3 = _zz_when_Fp16Ops_l626_13[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_6 = ($signed(10'h0ff) <= $signed(_zz_sumResult_fp32_2));
  assign when_Fp16Ops_l634_6 = ($signed(_zz_sumResult_fp32_2) <= $signed(10'h0));
  assign when_Fp16Ops_l520_6 = (when_Fp16Ops_l526_6 && when_Fp16Ops_l528_6);
  assign when_Fp16Ops_l530_6 = (when_Fp16Ops_l532_6 && when_Fp16Ops_l534_6);
  assign _zz_sumResult_1 = sumResult_fp32[31];
  assign _zz_when_Fp16Ops_l665 = sumResult_fp32[30 : 23];
  assign _zz_when_Fp16Ops_l682 = sumResult_fp32[22 : 0];
  assign when_Fp16Ops_l659 = ((sumResult_fp32[30 : 23] == 8'hff) && (sumResult_fp32[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659) begin
      _zz_sumResult = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661) begin
        _zz_sumResult = {{_zz_sumResult_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663) begin
          _zz_sumResult = {_zz_sumResult_1,15'h0};
        end else begin
          if(when_Fp16Ops_l665) begin
            _zz_sumResult = {_zz_sumResult_1,15'h0};
          end else begin
            if(when_Fp16Ops_l688) begin
              _zz_sumResult = {{_zz_sumResult_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691) begin
                _zz_sumResult = {_zz_sumResult_1,15'h0};
              end else begin
                _zz_sumResult = {{_zz_sumResult_1,_zz__zz_sumResult},_zz_sumResult_2};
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
      _zz_sumResult_2 = 10'h0;
    end else begin
      _zz_sumResult_2 = _zz_when_Fp16Ops_l682_1[9 : 0];
    end
  end

  assign when_Fp16Ops_l688 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688));
  assign when_Fp16Ops_l691 = ($signed(_zz_when_Fp16Ops_l688) <= $signed(10'h0));
  assign when_Fp16Ops_l661 = ((sumResult_fp32[30 : 23] == 8'hff) && (sumResult_fp32[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663 = (sumResult_fp32[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665 = (_zz_when_Fp16Ops_l665 == 8'h0);
  assign sumResult = (io_fp32_accum ? _zz_sumResult : sumResult_fp16);
  assign prefixVals_fp16_0 = (valid_0 ? sumElems_0 : 16'h0);
  assign _zz_when_Fp16Ops_l188_6 = (((prefixVals_fp16_0[14 : 10] == 5'h0) && (prefixVals_fp16_0[9 : 0] != 10'h0)) ? {prefixVals_fp16_0[15],15'h0} : prefixVals_fp16_0);
  assign _zz_when_Fp16Ops_l190_6 = (((sumElems_1[14 : 10] == 5'h0) && (sumElems_1[9 : 0] != 10'h0)) ? {sumElems_1[15],15'h0} : sumElems_1);
  assign _zz_when_Fp16Ops_l177_14 = _zz_when_Fp16Ops_l188_6[15];
  assign _zz_when_Fp16Ops_l177_15 = _zz_when_Fp16Ops_l190_6[15];
  assign _zz_when_Fp16Ops_l217_27 = _zz_when_Fp16Ops_l188_6[14 : 10];
  assign _zz_when_Fp16Ops_l217_28 = _zz_when_Fp16Ops_l190_6[14 : 10];
  assign when_Fp16Ops_l188_7 = (_zz_when_Fp16Ops_l188_6[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_7 = (_zz_when_Fp16Ops_l190_6[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_7 = ((_zz_when_Fp16Ops_l188_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_6[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_7 = ((_zz_when_Fp16Ops_l190_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_6[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_7 = (((_zz_when_Fp16Ops_l188_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_6[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_6[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_7) begin
      _zz_prefixVals_fp16_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_7) begin
        if(when_Fp16Ops_l177_7) begin
          _zz_prefixVals_fp16_1 = 16'h7e00;
        end else begin
          _zz_prefixVals_fp16_1 = _zz_when_Fp16Ops_l188_6;
        end
      end else begin
        if(when_Fp16Ops_l182_7) begin
          _zz_prefixVals_fp16_1 = _zz_when_Fp16Ops_l188_6;
        end else begin
          if(when_Fp16Ops_l184_7) begin
            _zz_prefixVals_fp16_1 = _zz_when_Fp16Ops_l190_6;
          end else begin
            if(when_Fp16Ops_l186_7) begin
              _zz_prefixVals_fp16_1 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_7) begin
                _zz_prefixVals_fp16_1 = _zz_when_Fp16Ops_l190_6;
              end else begin
                if(when_Fp16Ops_l190_7) begin
                  _zz_prefixVals_fp16_1 = _zz_when_Fp16Ops_l188_6;
                end else begin
                  if(when_Fp16Ops_l236_7) begin
                    _zz_prefixVals_fp16_1 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_7) begin
                      _zz_prefixVals_fp16_1 = {{_zz_when_Fp16Ops_l228_30,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_7) begin
                        _zz_prefixVals_fp16_1 = {_zz_when_Fp16Ops_l228_30,15'h0};
                      end else begin
                        _zz_prefixVals_fp16_1 = {{_zz_when_Fp16Ops_l228_30,_zz__zz_prefixVals_fp16_1},_zz_prefixVals_fp16_1_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l228_27 = {1'b1,_zz_when_Fp16Ops_l188_6[9 : 0]};
  assign _zz_when_Fp16Ops_l228_28 = {1'b1,_zz_when_Fp16Ops_l190_6[9 : 0]};
  assign _zz_when_Fp16Ops_l228_29 = ((_zz_when_Fp16Ops_l217_27 < _zz_when_Fp16Ops_l217_28) || ((_zz_when_Fp16Ops_l217_28 == _zz_when_Fp16Ops_l217_27) && (_zz_when_Fp16Ops_l228_27 < _zz_when_Fp16Ops_l228_28)));
  assign _zz_when_Fp16Ops_l228_30 = (_zz_when_Fp16Ops_l228_29 ? _zz_when_Fp16Ops_l177_15 : _zz_when_Fp16Ops_l177_14);
  assign _zz_when_Fp16Ops_l217_29 = (_zz_when_Fp16Ops_l228_29 ? _zz_when_Fp16Ops_l217_28 : _zz_when_Fp16Ops_l217_27);
  assign _zz_when_Fp16Ops_l217_30 = (_zz_when_Fp16Ops_l217_29 - (_zz_when_Fp16Ops_l228_29 ? _zz_when_Fp16Ops_l217_27 : _zz_when_Fp16Ops_l217_28));
  assign _zz_when_Fp16Ops_l236_21 = {(_zz_when_Fp16Ops_l228_29 ? _zz_when_Fp16Ops_l228_28 : _zz_when_Fp16Ops_l228_27),2'b00};
  assign when_Fp16Ops_l217_7 = (5'h0d <= _zz_when_Fp16Ops_l217_30);
  always @(*) begin
    if(when_Fp16Ops_l217_7) begin
      _zz_when_Fp16Ops_l236_22 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_22 = ({(_zz_when_Fp16Ops_l228_29 ? _zz_when_Fp16Ops_l228_27 : _zz_when_Fp16Ops_l228_28),2'b00} >>> _zz_when_Fp16Ops_l217_30);
    end
  end

  assign when_Fp16Ops_l228_7 = (_zz_when_Fp16Ops_l228_30 != (_zz_when_Fp16Ops_l228_29 ? _zz_when_Fp16Ops_l177_14 : _zz_when_Fp16Ops_l177_15));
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
  assign _zz_when_Fp16Ops_l308_6 = ($signed(_zz__zz_when_Fp16Ops_l308_6_1) + $signed(_zz__zz_when_Fp16Ops_l308_6_7));
  always @(*) begin
    if(when_Fp16Ops_l302_7) begin
      _zz_prefixVals_fp16_1_1 = 10'h0;
    end else begin
      _zz_prefixVals_fp16_1_1 = _zz_when_Fp16Ops_l302_15[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_7 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_6));
  assign when_Fp16Ops_l310_7 = ($signed(_zz_when_Fp16Ops_l308_6) <= $signed(8'h0));
  assign when_Fp16Ops_l176_7 = (when_Fp16Ops_l182_7 && when_Fp16Ops_l184_7);
  assign when_Fp16Ops_l186_7 = (when_Fp16Ops_l188_7 && when_Fp16Ops_l190_7);
  assign prefixVals_fp16_1 = (valid_1 ? _zz_prefixVals_fp16_1 : prefixVals_fp16_0);
  assign _zz_when_Fp16Ops_l188_7 = (((prefixVals_fp16_1[14 : 10] == 5'h0) && (prefixVals_fp16_1[9 : 0] != 10'h0)) ? {prefixVals_fp16_1[15],15'h0} : prefixVals_fp16_1);
  assign _zz_when_Fp16Ops_l190_7 = (((sumElems_2[14 : 10] == 5'h0) && (sumElems_2[9 : 0] != 10'h0)) ? {sumElems_2[15],15'h0} : sumElems_2);
  assign _zz_when_Fp16Ops_l177_16 = _zz_when_Fp16Ops_l188_7[15];
  assign _zz_when_Fp16Ops_l177_17 = _zz_when_Fp16Ops_l190_7[15];
  assign _zz_when_Fp16Ops_l217_31 = _zz_when_Fp16Ops_l188_7[14 : 10];
  assign _zz_when_Fp16Ops_l217_32 = _zz_when_Fp16Ops_l190_7[14 : 10];
  assign when_Fp16Ops_l188_8 = (_zz_when_Fp16Ops_l188_7[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_8 = (_zz_when_Fp16Ops_l190_7[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_8 = ((_zz_when_Fp16Ops_l188_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_8 = ((_zz_when_Fp16Ops_l190_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_8 = (((_zz_when_Fp16Ops_l188_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_7[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_7[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_8) begin
      _zz_prefixVals_fp16_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_8) begin
        if(when_Fp16Ops_l177_8) begin
          _zz_prefixVals_fp16_2 = 16'h7e00;
        end else begin
          _zz_prefixVals_fp16_2 = _zz_when_Fp16Ops_l188_7;
        end
      end else begin
        if(when_Fp16Ops_l182_8) begin
          _zz_prefixVals_fp16_2 = _zz_when_Fp16Ops_l188_7;
        end else begin
          if(when_Fp16Ops_l184_8) begin
            _zz_prefixVals_fp16_2 = _zz_when_Fp16Ops_l190_7;
          end else begin
            if(when_Fp16Ops_l186_8) begin
              _zz_prefixVals_fp16_2 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_8) begin
                _zz_prefixVals_fp16_2 = _zz_when_Fp16Ops_l190_7;
              end else begin
                if(when_Fp16Ops_l190_8) begin
                  _zz_prefixVals_fp16_2 = _zz_when_Fp16Ops_l188_7;
                end else begin
                  if(when_Fp16Ops_l236_8) begin
                    _zz_prefixVals_fp16_2 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_8) begin
                      _zz_prefixVals_fp16_2 = {{_zz_when_Fp16Ops_l228_34,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_8) begin
                        _zz_prefixVals_fp16_2 = {_zz_when_Fp16Ops_l228_34,15'h0};
                      end else begin
                        _zz_prefixVals_fp16_2 = {{_zz_when_Fp16Ops_l228_34,_zz__zz_prefixVals_fp16_2},_zz_prefixVals_fp16_2_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l228_31 = {1'b1,_zz_when_Fp16Ops_l188_7[9 : 0]};
  assign _zz_when_Fp16Ops_l228_32 = {1'b1,_zz_when_Fp16Ops_l190_7[9 : 0]};
  assign _zz_when_Fp16Ops_l228_33 = ((_zz_when_Fp16Ops_l217_31 < _zz_when_Fp16Ops_l217_32) || ((_zz_when_Fp16Ops_l217_32 == _zz_when_Fp16Ops_l217_31) && (_zz_when_Fp16Ops_l228_31 < _zz_when_Fp16Ops_l228_32)));
  assign _zz_when_Fp16Ops_l228_34 = (_zz_when_Fp16Ops_l228_33 ? _zz_when_Fp16Ops_l177_17 : _zz_when_Fp16Ops_l177_16);
  assign _zz_when_Fp16Ops_l217_33 = (_zz_when_Fp16Ops_l228_33 ? _zz_when_Fp16Ops_l217_32 : _zz_when_Fp16Ops_l217_31);
  assign _zz_when_Fp16Ops_l217_34 = (_zz_when_Fp16Ops_l217_33 - (_zz_when_Fp16Ops_l228_33 ? _zz_when_Fp16Ops_l217_31 : _zz_when_Fp16Ops_l217_32));
  assign _zz_when_Fp16Ops_l236_24 = {(_zz_when_Fp16Ops_l228_33 ? _zz_when_Fp16Ops_l228_32 : _zz_when_Fp16Ops_l228_31),2'b00};
  assign when_Fp16Ops_l217_8 = (5'h0d <= _zz_when_Fp16Ops_l217_34);
  always @(*) begin
    if(when_Fp16Ops_l217_8) begin
      _zz_when_Fp16Ops_l236_25 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_25 = ({(_zz_when_Fp16Ops_l228_33 ? _zz_when_Fp16Ops_l228_31 : _zz_when_Fp16Ops_l228_32),2'b00} >>> _zz_when_Fp16Ops_l217_34);
    end
  end

  assign when_Fp16Ops_l228_8 = (_zz_when_Fp16Ops_l228_34 != (_zz_when_Fp16Ops_l228_33 ? _zz_when_Fp16Ops_l177_16 : _zz_when_Fp16Ops_l177_17));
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
  assign _zz_when_Fp16Ops_l308_7 = ($signed(_zz__zz_when_Fp16Ops_l308_7_1) + $signed(_zz__zz_when_Fp16Ops_l308_7_7));
  always @(*) begin
    if(when_Fp16Ops_l302_8) begin
      _zz_prefixVals_fp16_2_1 = 10'h0;
    end else begin
      _zz_prefixVals_fp16_2_1 = _zz_when_Fp16Ops_l302_17[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_8 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_7));
  assign when_Fp16Ops_l310_8 = ($signed(_zz_when_Fp16Ops_l308_7) <= $signed(8'h0));
  assign when_Fp16Ops_l176_8 = (when_Fp16Ops_l182_8 && when_Fp16Ops_l184_8);
  assign when_Fp16Ops_l186_8 = (when_Fp16Ops_l188_8 && when_Fp16Ops_l190_8);
  assign prefixVals_fp16_2 = (valid_2 ? _zz_prefixVals_fp16_2 : prefixVals_fp16_1);
  assign _zz_when_Fp16Ops_l188_8 = (((prefixVals_fp16_2[14 : 10] == 5'h0) && (prefixVals_fp16_2[9 : 0] != 10'h0)) ? {prefixVals_fp16_2[15],15'h0} : prefixVals_fp16_2);
  assign _zz_when_Fp16Ops_l190_8 = (((sumElems_3[14 : 10] == 5'h0) && (sumElems_3[9 : 0] != 10'h0)) ? {sumElems_3[15],15'h0} : sumElems_3);
  assign _zz_when_Fp16Ops_l177_18 = _zz_when_Fp16Ops_l188_8[15];
  assign _zz_when_Fp16Ops_l177_19 = _zz_when_Fp16Ops_l190_8[15];
  assign _zz_when_Fp16Ops_l217_35 = _zz_when_Fp16Ops_l188_8[14 : 10];
  assign _zz_when_Fp16Ops_l217_36 = _zz_when_Fp16Ops_l190_8[14 : 10];
  assign when_Fp16Ops_l188_9 = (_zz_when_Fp16Ops_l188_8[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_9 = (_zz_when_Fp16Ops_l190_8[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_9 = ((_zz_when_Fp16Ops_l188_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_8[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_9 = ((_zz_when_Fp16Ops_l190_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_8[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_9 = (((_zz_when_Fp16Ops_l188_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_8[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_8[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_9) begin
      _zz_prefixVals_fp16_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_9) begin
        if(when_Fp16Ops_l177_9) begin
          _zz_prefixVals_fp16_3 = 16'h7e00;
        end else begin
          _zz_prefixVals_fp16_3 = _zz_when_Fp16Ops_l188_8;
        end
      end else begin
        if(when_Fp16Ops_l182_9) begin
          _zz_prefixVals_fp16_3 = _zz_when_Fp16Ops_l188_8;
        end else begin
          if(when_Fp16Ops_l184_9) begin
            _zz_prefixVals_fp16_3 = _zz_when_Fp16Ops_l190_8;
          end else begin
            if(when_Fp16Ops_l186_9) begin
              _zz_prefixVals_fp16_3 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_9) begin
                _zz_prefixVals_fp16_3 = _zz_when_Fp16Ops_l190_8;
              end else begin
                if(when_Fp16Ops_l190_9) begin
                  _zz_prefixVals_fp16_3 = _zz_when_Fp16Ops_l188_8;
                end else begin
                  if(when_Fp16Ops_l236_9) begin
                    _zz_prefixVals_fp16_3 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_9) begin
                      _zz_prefixVals_fp16_3 = {{_zz_when_Fp16Ops_l228_38,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_9) begin
                        _zz_prefixVals_fp16_3 = {_zz_when_Fp16Ops_l228_38,15'h0};
                      end else begin
                        _zz_prefixVals_fp16_3 = {{_zz_when_Fp16Ops_l228_38,_zz__zz_prefixVals_fp16_3},_zz_prefixVals_fp16_3_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l228_35 = {1'b1,_zz_when_Fp16Ops_l188_8[9 : 0]};
  assign _zz_when_Fp16Ops_l228_36 = {1'b1,_zz_when_Fp16Ops_l190_8[9 : 0]};
  assign _zz_when_Fp16Ops_l228_37 = ((_zz_when_Fp16Ops_l217_35 < _zz_when_Fp16Ops_l217_36) || ((_zz_when_Fp16Ops_l217_36 == _zz_when_Fp16Ops_l217_35) && (_zz_when_Fp16Ops_l228_35 < _zz_when_Fp16Ops_l228_36)));
  assign _zz_when_Fp16Ops_l228_38 = (_zz_when_Fp16Ops_l228_37 ? _zz_when_Fp16Ops_l177_19 : _zz_when_Fp16Ops_l177_18);
  assign _zz_when_Fp16Ops_l217_37 = (_zz_when_Fp16Ops_l228_37 ? _zz_when_Fp16Ops_l217_36 : _zz_when_Fp16Ops_l217_35);
  assign _zz_when_Fp16Ops_l217_38 = (_zz_when_Fp16Ops_l217_37 - (_zz_when_Fp16Ops_l228_37 ? _zz_when_Fp16Ops_l217_35 : _zz_when_Fp16Ops_l217_36));
  assign _zz_when_Fp16Ops_l236_27 = {(_zz_when_Fp16Ops_l228_37 ? _zz_when_Fp16Ops_l228_36 : _zz_when_Fp16Ops_l228_35),2'b00};
  assign when_Fp16Ops_l217_9 = (5'h0d <= _zz_when_Fp16Ops_l217_38);
  always @(*) begin
    if(when_Fp16Ops_l217_9) begin
      _zz_when_Fp16Ops_l236_28 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_28 = ({(_zz_when_Fp16Ops_l228_37 ? _zz_when_Fp16Ops_l228_35 : _zz_when_Fp16Ops_l228_36),2'b00} >>> _zz_when_Fp16Ops_l217_38);
    end
  end

  assign when_Fp16Ops_l228_9 = (_zz_when_Fp16Ops_l228_38 != (_zz_when_Fp16Ops_l228_37 ? _zz_when_Fp16Ops_l177_18 : _zz_when_Fp16Ops_l177_19));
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
  assign _zz_when_Fp16Ops_l308_8 = ($signed(_zz__zz_when_Fp16Ops_l308_8_1) + $signed(_zz__zz_when_Fp16Ops_l308_8_7));
  always @(*) begin
    if(when_Fp16Ops_l302_9) begin
      _zz_prefixVals_fp16_3_1 = 10'h0;
    end else begin
      _zz_prefixVals_fp16_3_1 = _zz_when_Fp16Ops_l302_19[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_9 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_8));
  assign when_Fp16Ops_l310_9 = ($signed(_zz_when_Fp16Ops_l308_8) <= $signed(8'h0));
  assign when_Fp16Ops_l176_9 = (when_Fp16Ops_l182_9 && when_Fp16Ops_l184_9);
  assign when_Fp16Ops_l186_9 = (when_Fp16Ops_l188_9 && when_Fp16Ops_l190_9);
  assign prefixVals_fp16_3 = (valid_3 ? _zz_prefixVals_fp16_3 : prefixVals_fp16_2);
  assign _zz_when_Fp16Ops_l188_9 = (((prefixVals_fp16_3[14 : 10] == 5'h0) && (prefixVals_fp16_3[9 : 0] != 10'h0)) ? {prefixVals_fp16_3[15],15'h0} : prefixVals_fp16_3);
  assign _zz_when_Fp16Ops_l190_9 = (((sumElems_4[14 : 10] == 5'h0) && (sumElems_4[9 : 0] != 10'h0)) ? {sumElems_4[15],15'h0} : sumElems_4);
  assign _zz_when_Fp16Ops_l177_20 = _zz_when_Fp16Ops_l188_9[15];
  assign _zz_when_Fp16Ops_l177_21 = _zz_when_Fp16Ops_l190_9[15];
  assign _zz_when_Fp16Ops_l217_39 = _zz_when_Fp16Ops_l188_9[14 : 10];
  assign _zz_when_Fp16Ops_l217_40 = _zz_when_Fp16Ops_l190_9[14 : 10];
  assign when_Fp16Ops_l188_10 = (_zz_when_Fp16Ops_l188_9[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_10 = (_zz_when_Fp16Ops_l190_9[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_10 = ((_zz_when_Fp16Ops_l188_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_9[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_10 = ((_zz_when_Fp16Ops_l190_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_9[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_10 = (((_zz_when_Fp16Ops_l188_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_9[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_9[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_10) begin
      _zz_prefixVals_fp16_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_10) begin
        if(when_Fp16Ops_l177_10) begin
          _zz_prefixVals_fp16_4 = 16'h7e00;
        end else begin
          _zz_prefixVals_fp16_4 = _zz_when_Fp16Ops_l188_9;
        end
      end else begin
        if(when_Fp16Ops_l182_10) begin
          _zz_prefixVals_fp16_4 = _zz_when_Fp16Ops_l188_9;
        end else begin
          if(when_Fp16Ops_l184_10) begin
            _zz_prefixVals_fp16_4 = _zz_when_Fp16Ops_l190_9;
          end else begin
            if(when_Fp16Ops_l186_10) begin
              _zz_prefixVals_fp16_4 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_10) begin
                _zz_prefixVals_fp16_4 = _zz_when_Fp16Ops_l190_9;
              end else begin
                if(when_Fp16Ops_l190_10) begin
                  _zz_prefixVals_fp16_4 = _zz_when_Fp16Ops_l188_9;
                end else begin
                  if(when_Fp16Ops_l236_10) begin
                    _zz_prefixVals_fp16_4 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_10) begin
                      _zz_prefixVals_fp16_4 = {{_zz_when_Fp16Ops_l228_42,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_10) begin
                        _zz_prefixVals_fp16_4 = {_zz_when_Fp16Ops_l228_42,15'h0};
                      end else begin
                        _zz_prefixVals_fp16_4 = {{_zz_when_Fp16Ops_l228_42,_zz__zz_prefixVals_fp16_4},_zz_prefixVals_fp16_4_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l228_39 = {1'b1,_zz_when_Fp16Ops_l188_9[9 : 0]};
  assign _zz_when_Fp16Ops_l228_40 = {1'b1,_zz_when_Fp16Ops_l190_9[9 : 0]};
  assign _zz_when_Fp16Ops_l228_41 = ((_zz_when_Fp16Ops_l217_39 < _zz_when_Fp16Ops_l217_40) || ((_zz_when_Fp16Ops_l217_40 == _zz_when_Fp16Ops_l217_39) && (_zz_when_Fp16Ops_l228_39 < _zz_when_Fp16Ops_l228_40)));
  assign _zz_when_Fp16Ops_l228_42 = (_zz_when_Fp16Ops_l228_41 ? _zz_when_Fp16Ops_l177_21 : _zz_when_Fp16Ops_l177_20);
  assign _zz_when_Fp16Ops_l217_41 = (_zz_when_Fp16Ops_l228_41 ? _zz_when_Fp16Ops_l217_40 : _zz_when_Fp16Ops_l217_39);
  assign _zz_when_Fp16Ops_l217_42 = (_zz_when_Fp16Ops_l217_41 - (_zz_when_Fp16Ops_l228_41 ? _zz_when_Fp16Ops_l217_39 : _zz_when_Fp16Ops_l217_40));
  assign _zz_when_Fp16Ops_l236_30 = {(_zz_when_Fp16Ops_l228_41 ? _zz_when_Fp16Ops_l228_40 : _zz_when_Fp16Ops_l228_39),2'b00};
  assign when_Fp16Ops_l217_10 = (5'h0d <= _zz_when_Fp16Ops_l217_42);
  always @(*) begin
    if(when_Fp16Ops_l217_10) begin
      _zz_when_Fp16Ops_l236_31 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_31 = ({(_zz_when_Fp16Ops_l228_41 ? _zz_when_Fp16Ops_l228_39 : _zz_when_Fp16Ops_l228_40),2'b00} >>> _zz_when_Fp16Ops_l217_42);
    end
  end

  assign when_Fp16Ops_l228_10 = (_zz_when_Fp16Ops_l228_42 != (_zz_when_Fp16Ops_l228_41 ? _zz_when_Fp16Ops_l177_20 : _zz_when_Fp16Ops_l177_21));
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
  assign _zz_when_Fp16Ops_l308_9 = ($signed(_zz__zz_when_Fp16Ops_l308_9) + $signed(_zz__zz_when_Fp16Ops_l308_9_6));
  always @(*) begin
    if(when_Fp16Ops_l302_10) begin
      _zz_prefixVals_fp16_4_1 = 10'h0;
    end else begin
      _zz_prefixVals_fp16_4_1 = _zz_when_Fp16Ops_l302_21[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_10 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_9));
  assign when_Fp16Ops_l310_10 = ($signed(_zz_when_Fp16Ops_l308_9) <= $signed(8'h0));
  assign when_Fp16Ops_l176_10 = (when_Fp16Ops_l182_10 && when_Fp16Ops_l184_10);
  assign when_Fp16Ops_l186_10 = (when_Fp16Ops_l188_10 && when_Fp16Ops_l190_10);
  assign prefixVals_fp16_4 = (valid_4 ? _zz_prefixVals_fp16_4 : prefixVals_fp16_3);
  assign _zz_when_Fp16Ops_l188_10 = (((prefixVals_fp16_4[14 : 10] == 5'h0) && (prefixVals_fp16_4[9 : 0] != 10'h0)) ? {prefixVals_fp16_4[15],15'h0} : prefixVals_fp16_4);
  assign _zz_when_Fp16Ops_l190_10 = (((sumElems_5[14 : 10] == 5'h0) && (sumElems_5[9 : 0] != 10'h0)) ? {sumElems_5[15],15'h0} : sumElems_5);
  assign _zz_when_Fp16Ops_l177_22 = _zz_when_Fp16Ops_l188_10[15];
  assign _zz_when_Fp16Ops_l177_23 = _zz_when_Fp16Ops_l190_10[15];
  assign _zz_when_Fp16Ops_l217_43 = _zz_when_Fp16Ops_l188_10[14 : 10];
  assign _zz_when_Fp16Ops_l217_44 = _zz_when_Fp16Ops_l190_10[14 : 10];
  assign when_Fp16Ops_l188_11 = (_zz_when_Fp16Ops_l188_10[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_11 = (_zz_when_Fp16Ops_l190_10[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_11 = ((_zz_when_Fp16Ops_l188_10[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_10[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_11 = ((_zz_when_Fp16Ops_l190_10[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_10[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_11 = (((_zz_when_Fp16Ops_l188_10[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_10[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_10[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_10[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_11) begin
      _zz_prefixVals_fp16_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_11) begin
        if(when_Fp16Ops_l177_11) begin
          _zz_prefixVals_fp16_5 = 16'h7e00;
        end else begin
          _zz_prefixVals_fp16_5 = _zz_when_Fp16Ops_l188_10;
        end
      end else begin
        if(when_Fp16Ops_l182_11) begin
          _zz_prefixVals_fp16_5 = _zz_when_Fp16Ops_l188_10;
        end else begin
          if(when_Fp16Ops_l184_11) begin
            _zz_prefixVals_fp16_5 = _zz_when_Fp16Ops_l190_10;
          end else begin
            if(when_Fp16Ops_l186_11) begin
              _zz_prefixVals_fp16_5 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_11) begin
                _zz_prefixVals_fp16_5 = _zz_when_Fp16Ops_l190_10;
              end else begin
                if(when_Fp16Ops_l190_11) begin
                  _zz_prefixVals_fp16_5 = _zz_when_Fp16Ops_l188_10;
                end else begin
                  if(when_Fp16Ops_l236_11) begin
                    _zz_prefixVals_fp16_5 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_11) begin
                      _zz_prefixVals_fp16_5 = {{_zz_when_Fp16Ops_l228_46,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_11) begin
                        _zz_prefixVals_fp16_5 = {_zz_when_Fp16Ops_l228_46,15'h0};
                      end else begin
                        _zz_prefixVals_fp16_5 = {{_zz_when_Fp16Ops_l228_46,_zz__zz_prefixVals_fp16_5},_zz_prefixVals_fp16_5_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l228_43 = {1'b1,_zz_when_Fp16Ops_l188_10[9 : 0]};
  assign _zz_when_Fp16Ops_l228_44 = {1'b1,_zz_when_Fp16Ops_l190_10[9 : 0]};
  assign _zz_when_Fp16Ops_l228_45 = ((_zz_when_Fp16Ops_l217_43 < _zz_when_Fp16Ops_l217_44) || ((_zz_when_Fp16Ops_l217_44 == _zz_when_Fp16Ops_l217_43) && (_zz_when_Fp16Ops_l228_43 < _zz_when_Fp16Ops_l228_44)));
  assign _zz_when_Fp16Ops_l228_46 = (_zz_when_Fp16Ops_l228_45 ? _zz_when_Fp16Ops_l177_23 : _zz_when_Fp16Ops_l177_22);
  assign _zz_when_Fp16Ops_l217_45 = (_zz_when_Fp16Ops_l228_45 ? _zz_when_Fp16Ops_l217_44 : _zz_when_Fp16Ops_l217_43);
  assign _zz_when_Fp16Ops_l217_46 = (_zz_when_Fp16Ops_l217_45 - (_zz_when_Fp16Ops_l228_45 ? _zz_when_Fp16Ops_l217_43 : _zz_when_Fp16Ops_l217_44));
  assign _zz_when_Fp16Ops_l236_33 = {(_zz_when_Fp16Ops_l228_45 ? _zz_when_Fp16Ops_l228_44 : _zz_when_Fp16Ops_l228_43),2'b00};
  assign when_Fp16Ops_l217_11 = (5'h0d <= _zz_when_Fp16Ops_l217_46);
  always @(*) begin
    if(when_Fp16Ops_l217_11) begin
      _zz_when_Fp16Ops_l236_34 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_34 = ({(_zz_when_Fp16Ops_l228_45 ? _zz_when_Fp16Ops_l228_43 : _zz_when_Fp16Ops_l228_44),2'b00} >>> _zz_when_Fp16Ops_l217_46);
    end
  end

  assign when_Fp16Ops_l228_11 = (_zz_when_Fp16Ops_l228_46 != (_zz_when_Fp16Ops_l228_45 ? _zz_when_Fp16Ops_l177_22 : _zz_when_Fp16Ops_l177_23));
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
  assign _zz_when_Fp16Ops_l308_10 = ($signed(_zz__zz_when_Fp16Ops_l308_10) + $signed(_zz__zz_when_Fp16Ops_l308_10_6));
  always @(*) begin
    if(when_Fp16Ops_l302_11) begin
      _zz_prefixVals_fp16_5_1 = 10'h0;
    end else begin
      _zz_prefixVals_fp16_5_1 = _zz_when_Fp16Ops_l302_23[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_11 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_10));
  assign when_Fp16Ops_l310_11 = ($signed(_zz_when_Fp16Ops_l308_10) <= $signed(8'h0));
  assign when_Fp16Ops_l176_11 = (when_Fp16Ops_l182_11 && when_Fp16Ops_l184_11);
  assign when_Fp16Ops_l186_11 = (when_Fp16Ops_l188_11 && when_Fp16Ops_l190_11);
  assign prefixVals_fp16_5 = (valid_5 ? _zz_prefixVals_fp16_5 : prefixVals_fp16_4);
  assign _zz_when_Fp16Ops_l188_11 = (((prefixVals_fp16_5[14 : 10] == 5'h0) && (prefixVals_fp16_5[9 : 0] != 10'h0)) ? {prefixVals_fp16_5[15],15'h0} : prefixVals_fp16_5);
  assign _zz_when_Fp16Ops_l190_11 = (((sumElems_6[14 : 10] == 5'h0) && (sumElems_6[9 : 0] != 10'h0)) ? {sumElems_6[15],15'h0} : sumElems_6);
  assign _zz_when_Fp16Ops_l177_24 = _zz_when_Fp16Ops_l188_11[15];
  assign _zz_when_Fp16Ops_l177_25 = _zz_when_Fp16Ops_l190_11[15];
  assign _zz_when_Fp16Ops_l217_47 = _zz_when_Fp16Ops_l188_11[14 : 10];
  assign _zz_when_Fp16Ops_l217_48 = _zz_when_Fp16Ops_l190_11[14 : 10];
  assign when_Fp16Ops_l188_12 = (_zz_when_Fp16Ops_l188_11[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_12 = (_zz_when_Fp16Ops_l190_11[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_12 = ((_zz_when_Fp16Ops_l188_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_11[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_12 = ((_zz_when_Fp16Ops_l190_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_11[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_12 = (((_zz_when_Fp16Ops_l188_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_11[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_11[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_12) begin
      _zz_prefixVals_fp16_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_12) begin
        if(when_Fp16Ops_l177_12) begin
          _zz_prefixVals_fp16_6 = 16'h7e00;
        end else begin
          _zz_prefixVals_fp16_6 = _zz_when_Fp16Ops_l188_11;
        end
      end else begin
        if(when_Fp16Ops_l182_12) begin
          _zz_prefixVals_fp16_6 = _zz_when_Fp16Ops_l188_11;
        end else begin
          if(when_Fp16Ops_l184_12) begin
            _zz_prefixVals_fp16_6 = _zz_when_Fp16Ops_l190_11;
          end else begin
            if(when_Fp16Ops_l186_12) begin
              _zz_prefixVals_fp16_6 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_12) begin
                _zz_prefixVals_fp16_6 = _zz_when_Fp16Ops_l190_11;
              end else begin
                if(when_Fp16Ops_l190_12) begin
                  _zz_prefixVals_fp16_6 = _zz_when_Fp16Ops_l188_11;
                end else begin
                  if(when_Fp16Ops_l236_12) begin
                    _zz_prefixVals_fp16_6 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_12) begin
                      _zz_prefixVals_fp16_6 = {{_zz_when_Fp16Ops_l228_50,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_12) begin
                        _zz_prefixVals_fp16_6 = {_zz_when_Fp16Ops_l228_50,15'h0};
                      end else begin
                        _zz_prefixVals_fp16_6 = {{_zz_when_Fp16Ops_l228_50,_zz__zz_prefixVals_fp16_6},_zz_prefixVals_fp16_6_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l228_47 = {1'b1,_zz_when_Fp16Ops_l188_11[9 : 0]};
  assign _zz_when_Fp16Ops_l228_48 = {1'b1,_zz_when_Fp16Ops_l190_11[9 : 0]};
  assign _zz_when_Fp16Ops_l228_49 = ((_zz_when_Fp16Ops_l217_47 < _zz_when_Fp16Ops_l217_48) || ((_zz_when_Fp16Ops_l217_48 == _zz_when_Fp16Ops_l217_47) && (_zz_when_Fp16Ops_l228_47 < _zz_when_Fp16Ops_l228_48)));
  assign _zz_when_Fp16Ops_l228_50 = (_zz_when_Fp16Ops_l228_49 ? _zz_when_Fp16Ops_l177_25 : _zz_when_Fp16Ops_l177_24);
  assign _zz_when_Fp16Ops_l217_49 = (_zz_when_Fp16Ops_l228_49 ? _zz_when_Fp16Ops_l217_48 : _zz_when_Fp16Ops_l217_47);
  assign _zz_when_Fp16Ops_l217_50 = (_zz_when_Fp16Ops_l217_49 - (_zz_when_Fp16Ops_l228_49 ? _zz_when_Fp16Ops_l217_47 : _zz_when_Fp16Ops_l217_48));
  assign _zz_when_Fp16Ops_l236_36 = {(_zz_when_Fp16Ops_l228_49 ? _zz_when_Fp16Ops_l228_48 : _zz_when_Fp16Ops_l228_47),2'b00};
  assign when_Fp16Ops_l217_12 = (5'h0d <= _zz_when_Fp16Ops_l217_50);
  always @(*) begin
    if(when_Fp16Ops_l217_12) begin
      _zz_when_Fp16Ops_l236_37 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_37 = ({(_zz_when_Fp16Ops_l228_49 ? _zz_when_Fp16Ops_l228_47 : _zz_when_Fp16Ops_l228_48),2'b00} >>> _zz_when_Fp16Ops_l217_50);
    end
  end

  assign when_Fp16Ops_l228_12 = (_zz_when_Fp16Ops_l228_50 != (_zz_when_Fp16Ops_l228_49 ? _zz_when_Fp16Ops_l177_24 : _zz_when_Fp16Ops_l177_25));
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
  assign _zz_when_Fp16Ops_l308_11 = ($signed(_zz__zz_when_Fp16Ops_l308_11) + $signed(_zz__zz_when_Fp16Ops_l308_11_6));
  always @(*) begin
    if(when_Fp16Ops_l302_12) begin
      _zz_prefixVals_fp16_6_1 = 10'h0;
    end else begin
      _zz_prefixVals_fp16_6_1 = _zz_when_Fp16Ops_l302_25[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_12 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_11));
  assign when_Fp16Ops_l310_12 = ($signed(_zz_when_Fp16Ops_l308_11) <= $signed(8'h0));
  assign when_Fp16Ops_l176_12 = (when_Fp16Ops_l182_12 && when_Fp16Ops_l184_12);
  assign when_Fp16Ops_l186_12 = (when_Fp16Ops_l188_12 && when_Fp16Ops_l190_12);
  assign prefixVals_fp16_6 = (valid_6 ? _zz_prefixVals_fp16_6 : prefixVals_fp16_5);
  assign _zz_when_Fp16Ops_l188_12 = (((prefixVals_fp16_6[14 : 10] == 5'h0) && (prefixVals_fp16_6[9 : 0] != 10'h0)) ? {prefixVals_fp16_6[15],15'h0} : prefixVals_fp16_6);
  assign _zz_when_Fp16Ops_l190_12 = (((sumElems_7[14 : 10] == 5'h0) && (sumElems_7[9 : 0] != 10'h0)) ? {sumElems_7[15],15'h0} : sumElems_7);
  assign _zz_when_Fp16Ops_l177_26 = _zz_when_Fp16Ops_l188_12[15];
  assign _zz_when_Fp16Ops_l177_27 = _zz_when_Fp16Ops_l190_12[15];
  assign _zz_when_Fp16Ops_l217_51 = _zz_when_Fp16Ops_l188_12[14 : 10];
  assign _zz_when_Fp16Ops_l217_52 = _zz_when_Fp16Ops_l190_12[14 : 10];
  assign when_Fp16Ops_l188_13 = (_zz_when_Fp16Ops_l188_12[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_13 = (_zz_when_Fp16Ops_l190_12[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_13 = ((_zz_when_Fp16Ops_l188_12[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_12[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_13 = ((_zz_when_Fp16Ops_l190_12[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_12[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_13 = (((_zz_when_Fp16Ops_l188_12[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_12[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_12[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_12[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_13) begin
      _zz_prefixVals_fp16_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_13) begin
        if(when_Fp16Ops_l177_13) begin
          _zz_prefixVals_fp16_7 = 16'h7e00;
        end else begin
          _zz_prefixVals_fp16_7 = _zz_when_Fp16Ops_l188_12;
        end
      end else begin
        if(when_Fp16Ops_l182_13) begin
          _zz_prefixVals_fp16_7 = _zz_when_Fp16Ops_l188_12;
        end else begin
          if(when_Fp16Ops_l184_13) begin
            _zz_prefixVals_fp16_7 = _zz_when_Fp16Ops_l190_12;
          end else begin
            if(when_Fp16Ops_l186_13) begin
              _zz_prefixVals_fp16_7 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_13) begin
                _zz_prefixVals_fp16_7 = _zz_when_Fp16Ops_l190_12;
              end else begin
                if(when_Fp16Ops_l190_13) begin
                  _zz_prefixVals_fp16_7 = _zz_when_Fp16Ops_l188_12;
                end else begin
                  if(when_Fp16Ops_l236_13) begin
                    _zz_prefixVals_fp16_7 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_13) begin
                      _zz_prefixVals_fp16_7 = {{_zz_when_Fp16Ops_l228_54,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_13) begin
                        _zz_prefixVals_fp16_7 = {_zz_when_Fp16Ops_l228_54,15'h0};
                      end else begin
                        _zz_prefixVals_fp16_7 = {{_zz_when_Fp16Ops_l228_54,_zz__zz_prefixVals_fp16_7},_zz_prefixVals_fp16_7_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l228_51 = {1'b1,_zz_when_Fp16Ops_l188_12[9 : 0]};
  assign _zz_when_Fp16Ops_l228_52 = {1'b1,_zz_when_Fp16Ops_l190_12[9 : 0]};
  assign _zz_when_Fp16Ops_l228_53 = ((_zz_when_Fp16Ops_l217_51 < _zz_when_Fp16Ops_l217_52) || ((_zz_when_Fp16Ops_l217_52 == _zz_when_Fp16Ops_l217_51) && (_zz_when_Fp16Ops_l228_51 < _zz_when_Fp16Ops_l228_52)));
  assign _zz_when_Fp16Ops_l228_54 = (_zz_when_Fp16Ops_l228_53 ? _zz_when_Fp16Ops_l177_27 : _zz_when_Fp16Ops_l177_26);
  assign _zz_when_Fp16Ops_l217_53 = (_zz_when_Fp16Ops_l228_53 ? _zz_when_Fp16Ops_l217_52 : _zz_when_Fp16Ops_l217_51);
  assign _zz_when_Fp16Ops_l217_54 = (_zz_when_Fp16Ops_l217_53 - (_zz_when_Fp16Ops_l228_53 ? _zz_when_Fp16Ops_l217_51 : _zz_when_Fp16Ops_l217_52));
  assign _zz_when_Fp16Ops_l236_39 = {(_zz_when_Fp16Ops_l228_53 ? _zz_when_Fp16Ops_l228_52 : _zz_when_Fp16Ops_l228_51),2'b00};
  assign when_Fp16Ops_l217_13 = (5'h0d <= _zz_when_Fp16Ops_l217_54);
  always @(*) begin
    if(when_Fp16Ops_l217_13) begin
      _zz_when_Fp16Ops_l236_40 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_40 = ({(_zz_when_Fp16Ops_l228_53 ? _zz_when_Fp16Ops_l228_51 : _zz_when_Fp16Ops_l228_52),2'b00} >>> _zz_when_Fp16Ops_l217_54);
    end
  end

  assign when_Fp16Ops_l228_13 = (_zz_when_Fp16Ops_l228_54 != (_zz_when_Fp16Ops_l228_53 ? _zz_when_Fp16Ops_l177_26 : _zz_when_Fp16Ops_l177_27));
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
  assign _zz_when_Fp16Ops_l308_12 = ($signed(_zz__zz_when_Fp16Ops_l308_12) + $signed(_zz__zz_when_Fp16Ops_l308_12_6));
  always @(*) begin
    if(when_Fp16Ops_l302_13) begin
      _zz_prefixVals_fp16_7_1 = 10'h0;
    end else begin
      _zz_prefixVals_fp16_7_1 = _zz_when_Fp16Ops_l302_27[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_13 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_12));
  assign when_Fp16Ops_l310_13 = ($signed(_zz_when_Fp16Ops_l308_12) <= $signed(8'h0));
  assign when_Fp16Ops_l176_13 = (when_Fp16Ops_l182_13 && when_Fp16Ops_l184_13);
  assign when_Fp16Ops_l186_13 = (when_Fp16Ops_l188_13 && when_Fp16Ops_l190_13);
  assign prefixVals_fp16_7 = (valid_7 ? _zz_prefixVals_fp16_7 : prefixVals_fp16_6);
  assign prefixVals_fp32_0 = (valid_0 ? sumElems32_0 : 32'h0);
  assign _zz_when_Fp16Ops_l521_14 = prefixVals_fp32_0[31];
  assign _zz_when_Fp16Ops_l521_15 = sumElems32_1[31];
  assign _zz_when_Fp16Ops_l560_27 = prefixVals_fp32_0[30 : 23];
  assign _zz_when_Fp16Ops_l560_28 = sumElems32_1[30 : 23];
  assign when_Fp16Ops_l532_7 = (prefixVals_fp32_0[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_7 = (sumElems32_1[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_7 = ((prefixVals_fp32_0[30 : 23] == 8'hff) && (prefixVals_fp32_0[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_7 = ((sumElems32_1[30 : 23] == 8'hff) && (sumElems32_1[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_7 = (((prefixVals_fp32_0[30 : 23] == 8'hff) && (prefixVals_fp32_0[22 : 0] != 23'h0)) || ((sumElems32_1[30 : 23] == 8'hff) && (sumElems32_1[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_7) begin
      _zz_prefixVals_fp32_1 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_7) begin
        if(when_Fp16Ops_l521_7) begin
          _zz_prefixVals_fp32_1 = 32'h7fc00000;
        end else begin
          _zz_prefixVals_fp32_1 = prefixVals_fp32_0;
        end
      end else begin
        if(when_Fp16Ops_l526_7) begin
          _zz_prefixVals_fp32_1 = prefixVals_fp32_0;
        end else begin
          if(when_Fp16Ops_l528_7) begin
            _zz_prefixVals_fp32_1 = sumElems32_1;
          end else begin
            if(when_Fp16Ops_l530_7) begin
              _zz_prefixVals_fp32_1 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_7) begin
                _zz_prefixVals_fp32_1 = sumElems32_1;
              end else begin
                if(when_Fp16Ops_l534_7) begin
                  _zz_prefixVals_fp32_1 = prefixVals_fp32_0;
                end else begin
                  if(when_Fp16Ops_l579_7) begin
                    _zz_prefixVals_fp32_1 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_7) begin
                      _zz_prefixVals_fp32_1 = {{_zz_when_Fp16Ops_l571_30,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_7) begin
                        _zz_prefixVals_fp32_1 = {_zz_when_Fp16Ops_l571_30,31'h0};
                      end else begin
                        _zz_prefixVals_fp32_1 = {{_zz_when_Fp16Ops_l571_30,_zz__zz_prefixVals_fp32_1},_zz_prefixVals_fp32_1_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l571_27 = {1'b1,prefixVals_fp32_0[22 : 0]};
  assign _zz_when_Fp16Ops_l571_28 = {1'b1,sumElems32_1[22 : 0]};
  assign _zz_when_Fp16Ops_l571_29 = ((_zz_when_Fp16Ops_l560_27 < _zz_when_Fp16Ops_l560_28) || ((_zz_when_Fp16Ops_l560_28 == _zz_when_Fp16Ops_l560_27) && (_zz_when_Fp16Ops_l571_27 < _zz_when_Fp16Ops_l571_28)));
  assign _zz_when_Fp16Ops_l571_30 = (_zz_when_Fp16Ops_l571_29 ? _zz_when_Fp16Ops_l521_15 : _zz_when_Fp16Ops_l521_14);
  assign _zz_when_Fp16Ops_l560_29 = (_zz_when_Fp16Ops_l571_29 ? _zz_when_Fp16Ops_l560_28 : _zz_when_Fp16Ops_l560_27);
  assign _zz_when_Fp16Ops_l560_30 = (_zz_when_Fp16Ops_l560_29 - (_zz_when_Fp16Ops_l571_29 ? _zz_when_Fp16Ops_l560_27 : _zz_when_Fp16Ops_l560_28));
  assign _zz_when_Fp16Ops_l579_21 = {(_zz_when_Fp16Ops_l571_29 ? _zz_when_Fp16Ops_l571_28 : _zz_when_Fp16Ops_l571_27),2'b00};
  assign when_Fp16Ops_l560_7 = (8'h1a <= _zz_when_Fp16Ops_l560_30);
  always @(*) begin
    if(when_Fp16Ops_l560_7) begin
      _zz_when_Fp16Ops_l579_22 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_22 = ({(_zz_when_Fp16Ops_l571_29 ? _zz_when_Fp16Ops_l571_27 : _zz_when_Fp16Ops_l571_28),2'b00} >>> _zz_when_Fp16Ops_l560_30);
    end
  end

  assign when_Fp16Ops_l571_7 = (_zz_when_Fp16Ops_l571_30 != (_zz_when_Fp16Ops_l571_29 ? _zz_when_Fp16Ops_l521_14 : _zz_when_Fp16Ops_l521_15));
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
  assign _zz_when_Fp16Ops_l632_6 = ($signed(_zz__zz_when_Fp16Ops_l632_6_1) + $signed(_zz__zz_when_Fp16Ops_l632_6_7));
  always @(*) begin
    if(when_Fp16Ops_l626_7) begin
      _zz_prefixVals_fp32_1_1 = 23'h0;
    end else begin
      _zz_prefixVals_fp32_1_1 = _zz_when_Fp16Ops_l626_15[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_7 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_6));
  assign when_Fp16Ops_l634_7 = ($signed(_zz_when_Fp16Ops_l632_6) <= $signed(10'h0));
  assign when_Fp16Ops_l520_7 = (when_Fp16Ops_l526_7 && when_Fp16Ops_l528_7);
  assign when_Fp16Ops_l530_7 = (when_Fp16Ops_l532_7 && when_Fp16Ops_l534_7);
  assign prefixVals_fp32_1 = (valid_1 ? _zz_prefixVals_fp32_1 : prefixVals_fp32_0);
  assign _zz_when_Fp16Ops_l521_16 = prefixVals_fp32_1[31];
  assign _zz_when_Fp16Ops_l521_17 = sumElems32_2[31];
  assign _zz_when_Fp16Ops_l560_31 = prefixVals_fp32_1[30 : 23];
  assign _zz_when_Fp16Ops_l560_32 = sumElems32_2[30 : 23];
  assign when_Fp16Ops_l532_8 = (prefixVals_fp32_1[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_8 = (sumElems32_2[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_8 = ((prefixVals_fp32_1[30 : 23] == 8'hff) && (prefixVals_fp32_1[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_8 = ((sumElems32_2[30 : 23] == 8'hff) && (sumElems32_2[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_8 = (((prefixVals_fp32_1[30 : 23] == 8'hff) && (prefixVals_fp32_1[22 : 0] != 23'h0)) || ((sumElems32_2[30 : 23] == 8'hff) && (sumElems32_2[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_8) begin
      _zz_prefixVals_fp32_2 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_8) begin
        if(when_Fp16Ops_l521_8) begin
          _zz_prefixVals_fp32_2 = 32'h7fc00000;
        end else begin
          _zz_prefixVals_fp32_2 = prefixVals_fp32_1;
        end
      end else begin
        if(when_Fp16Ops_l526_8) begin
          _zz_prefixVals_fp32_2 = prefixVals_fp32_1;
        end else begin
          if(when_Fp16Ops_l528_8) begin
            _zz_prefixVals_fp32_2 = sumElems32_2;
          end else begin
            if(when_Fp16Ops_l530_8) begin
              _zz_prefixVals_fp32_2 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_8) begin
                _zz_prefixVals_fp32_2 = sumElems32_2;
              end else begin
                if(when_Fp16Ops_l534_8) begin
                  _zz_prefixVals_fp32_2 = prefixVals_fp32_1;
                end else begin
                  if(when_Fp16Ops_l579_8) begin
                    _zz_prefixVals_fp32_2 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_8) begin
                      _zz_prefixVals_fp32_2 = {{_zz_when_Fp16Ops_l571_34,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_8) begin
                        _zz_prefixVals_fp32_2 = {_zz_when_Fp16Ops_l571_34,31'h0};
                      end else begin
                        _zz_prefixVals_fp32_2 = {{_zz_when_Fp16Ops_l571_34,_zz__zz_prefixVals_fp32_2},_zz_prefixVals_fp32_2_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l571_31 = {1'b1,prefixVals_fp32_1[22 : 0]};
  assign _zz_when_Fp16Ops_l571_32 = {1'b1,sumElems32_2[22 : 0]};
  assign _zz_when_Fp16Ops_l571_33 = ((_zz_when_Fp16Ops_l560_31 < _zz_when_Fp16Ops_l560_32) || ((_zz_when_Fp16Ops_l560_32 == _zz_when_Fp16Ops_l560_31) && (_zz_when_Fp16Ops_l571_31 < _zz_when_Fp16Ops_l571_32)));
  assign _zz_when_Fp16Ops_l571_34 = (_zz_when_Fp16Ops_l571_33 ? _zz_when_Fp16Ops_l521_17 : _zz_when_Fp16Ops_l521_16);
  assign _zz_when_Fp16Ops_l560_33 = (_zz_when_Fp16Ops_l571_33 ? _zz_when_Fp16Ops_l560_32 : _zz_when_Fp16Ops_l560_31);
  assign _zz_when_Fp16Ops_l560_34 = (_zz_when_Fp16Ops_l560_33 - (_zz_when_Fp16Ops_l571_33 ? _zz_when_Fp16Ops_l560_31 : _zz_when_Fp16Ops_l560_32));
  assign _zz_when_Fp16Ops_l579_24 = {(_zz_when_Fp16Ops_l571_33 ? _zz_when_Fp16Ops_l571_32 : _zz_when_Fp16Ops_l571_31),2'b00};
  assign when_Fp16Ops_l560_8 = (8'h1a <= _zz_when_Fp16Ops_l560_34);
  always @(*) begin
    if(when_Fp16Ops_l560_8) begin
      _zz_when_Fp16Ops_l579_25 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_25 = ({(_zz_when_Fp16Ops_l571_33 ? _zz_when_Fp16Ops_l571_31 : _zz_when_Fp16Ops_l571_32),2'b00} >>> _zz_when_Fp16Ops_l560_34);
    end
  end

  assign when_Fp16Ops_l571_8 = (_zz_when_Fp16Ops_l571_34 != (_zz_when_Fp16Ops_l571_33 ? _zz_when_Fp16Ops_l521_16 : _zz_when_Fp16Ops_l521_17));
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
  assign _zz_when_Fp16Ops_l632_7 = ($signed(_zz__zz_when_Fp16Ops_l632_7_1) + $signed(_zz__zz_when_Fp16Ops_l632_7_7));
  always @(*) begin
    if(when_Fp16Ops_l626_8) begin
      _zz_prefixVals_fp32_2_1 = 23'h0;
    end else begin
      _zz_prefixVals_fp32_2_1 = _zz_when_Fp16Ops_l626_17[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_8 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_7));
  assign when_Fp16Ops_l634_8 = ($signed(_zz_when_Fp16Ops_l632_7) <= $signed(10'h0));
  assign when_Fp16Ops_l520_8 = (when_Fp16Ops_l526_8 && when_Fp16Ops_l528_8);
  assign when_Fp16Ops_l530_8 = (when_Fp16Ops_l532_8 && when_Fp16Ops_l534_8);
  assign prefixVals_fp32_2 = (valid_2 ? _zz_prefixVals_fp32_2 : prefixVals_fp32_1);
  assign _zz_when_Fp16Ops_l521_18 = prefixVals_fp32_2[31];
  assign _zz_when_Fp16Ops_l521_19 = sumElems32_3[31];
  assign _zz_when_Fp16Ops_l560_35 = prefixVals_fp32_2[30 : 23];
  assign _zz_when_Fp16Ops_l560_36 = sumElems32_3[30 : 23];
  assign when_Fp16Ops_l532_9 = (prefixVals_fp32_2[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_9 = (sumElems32_3[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_9 = ((prefixVals_fp32_2[30 : 23] == 8'hff) && (prefixVals_fp32_2[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_9 = ((sumElems32_3[30 : 23] == 8'hff) && (sumElems32_3[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_9 = (((prefixVals_fp32_2[30 : 23] == 8'hff) && (prefixVals_fp32_2[22 : 0] != 23'h0)) || ((sumElems32_3[30 : 23] == 8'hff) && (sumElems32_3[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_9) begin
      _zz_prefixVals_fp32_3 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_9) begin
        if(when_Fp16Ops_l521_9) begin
          _zz_prefixVals_fp32_3 = 32'h7fc00000;
        end else begin
          _zz_prefixVals_fp32_3 = prefixVals_fp32_2;
        end
      end else begin
        if(when_Fp16Ops_l526_9) begin
          _zz_prefixVals_fp32_3 = prefixVals_fp32_2;
        end else begin
          if(when_Fp16Ops_l528_9) begin
            _zz_prefixVals_fp32_3 = sumElems32_3;
          end else begin
            if(when_Fp16Ops_l530_9) begin
              _zz_prefixVals_fp32_3 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_9) begin
                _zz_prefixVals_fp32_3 = sumElems32_3;
              end else begin
                if(when_Fp16Ops_l534_9) begin
                  _zz_prefixVals_fp32_3 = prefixVals_fp32_2;
                end else begin
                  if(when_Fp16Ops_l579_9) begin
                    _zz_prefixVals_fp32_3 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_9) begin
                      _zz_prefixVals_fp32_3 = {{_zz_when_Fp16Ops_l571_38,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_9) begin
                        _zz_prefixVals_fp32_3 = {_zz_when_Fp16Ops_l571_38,31'h0};
                      end else begin
                        _zz_prefixVals_fp32_3 = {{_zz_when_Fp16Ops_l571_38,_zz__zz_prefixVals_fp32_3},_zz_prefixVals_fp32_3_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l571_35 = {1'b1,prefixVals_fp32_2[22 : 0]};
  assign _zz_when_Fp16Ops_l571_36 = {1'b1,sumElems32_3[22 : 0]};
  assign _zz_when_Fp16Ops_l571_37 = ((_zz_when_Fp16Ops_l560_35 < _zz_when_Fp16Ops_l560_36) || ((_zz_when_Fp16Ops_l560_36 == _zz_when_Fp16Ops_l560_35) && (_zz_when_Fp16Ops_l571_35 < _zz_when_Fp16Ops_l571_36)));
  assign _zz_when_Fp16Ops_l571_38 = (_zz_when_Fp16Ops_l571_37 ? _zz_when_Fp16Ops_l521_19 : _zz_when_Fp16Ops_l521_18);
  assign _zz_when_Fp16Ops_l560_37 = (_zz_when_Fp16Ops_l571_37 ? _zz_when_Fp16Ops_l560_36 : _zz_when_Fp16Ops_l560_35);
  assign _zz_when_Fp16Ops_l560_38 = (_zz_when_Fp16Ops_l560_37 - (_zz_when_Fp16Ops_l571_37 ? _zz_when_Fp16Ops_l560_35 : _zz_when_Fp16Ops_l560_36));
  assign _zz_when_Fp16Ops_l579_27 = {(_zz_when_Fp16Ops_l571_37 ? _zz_when_Fp16Ops_l571_36 : _zz_when_Fp16Ops_l571_35),2'b00};
  assign when_Fp16Ops_l560_9 = (8'h1a <= _zz_when_Fp16Ops_l560_38);
  always @(*) begin
    if(when_Fp16Ops_l560_9) begin
      _zz_when_Fp16Ops_l579_28 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_28 = ({(_zz_when_Fp16Ops_l571_37 ? _zz_when_Fp16Ops_l571_35 : _zz_when_Fp16Ops_l571_36),2'b00} >>> _zz_when_Fp16Ops_l560_38);
    end
  end

  assign when_Fp16Ops_l571_9 = (_zz_when_Fp16Ops_l571_38 != (_zz_when_Fp16Ops_l571_37 ? _zz_when_Fp16Ops_l521_18 : _zz_when_Fp16Ops_l521_19));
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
  assign _zz_when_Fp16Ops_l632_8 = ($signed(_zz__zz_when_Fp16Ops_l632_8_1) + $signed(_zz__zz_when_Fp16Ops_l632_8_7));
  always @(*) begin
    if(when_Fp16Ops_l626_9) begin
      _zz_prefixVals_fp32_3_1 = 23'h0;
    end else begin
      _zz_prefixVals_fp32_3_1 = _zz_when_Fp16Ops_l626_19[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_9 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_8));
  assign when_Fp16Ops_l634_9 = ($signed(_zz_when_Fp16Ops_l632_8) <= $signed(10'h0));
  assign when_Fp16Ops_l520_9 = (when_Fp16Ops_l526_9 && when_Fp16Ops_l528_9);
  assign when_Fp16Ops_l530_9 = (when_Fp16Ops_l532_9 && when_Fp16Ops_l534_9);
  assign prefixVals_fp32_3 = (valid_3 ? _zz_prefixVals_fp32_3 : prefixVals_fp32_2);
  assign _zz_when_Fp16Ops_l521_20 = prefixVals_fp32_3[31];
  assign _zz_when_Fp16Ops_l521_21 = sumElems32_4[31];
  assign _zz_when_Fp16Ops_l560_39 = prefixVals_fp32_3[30 : 23];
  assign _zz_when_Fp16Ops_l560_40 = sumElems32_4[30 : 23];
  assign when_Fp16Ops_l532_10 = (prefixVals_fp32_3[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_10 = (sumElems32_4[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_10 = ((prefixVals_fp32_3[30 : 23] == 8'hff) && (prefixVals_fp32_3[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_10 = ((sumElems32_4[30 : 23] == 8'hff) && (sumElems32_4[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_10 = (((prefixVals_fp32_3[30 : 23] == 8'hff) && (prefixVals_fp32_3[22 : 0] != 23'h0)) || ((sumElems32_4[30 : 23] == 8'hff) && (sumElems32_4[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_10) begin
      _zz_prefixVals_fp32_4 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_10) begin
        if(when_Fp16Ops_l521_10) begin
          _zz_prefixVals_fp32_4 = 32'h7fc00000;
        end else begin
          _zz_prefixVals_fp32_4 = prefixVals_fp32_3;
        end
      end else begin
        if(when_Fp16Ops_l526_10) begin
          _zz_prefixVals_fp32_4 = prefixVals_fp32_3;
        end else begin
          if(when_Fp16Ops_l528_10) begin
            _zz_prefixVals_fp32_4 = sumElems32_4;
          end else begin
            if(when_Fp16Ops_l530_10) begin
              _zz_prefixVals_fp32_4 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_10) begin
                _zz_prefixVals_fp32_4 = sumElems32_4;
              end else begin
                if(when_Fp16Ops_l534_10) begin
                  _zz_prefixVals_fp32_4 = prefixVals_fp32_3;
                end else begin
                  if(when_Fp16Ops_l579_10) begin
                    _zz_prefixVals_fp32_4 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_10) begin
                      _zz_prefixVals_fp32_4 = {{_zz_when_Fp16Ops_l571_42,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_10) begin
                        _zz_prefixVals_fp32_4 = {_zz_when_Fp16Ops_l571_42,31'h0};
                      end else begin
                        _zz_prefixVals_fp32_4 = {{_zz_when_Fp16Ops_l571_42,_zz__zz_prefixVals_fp32_4},_zz_prefixVals_fp32_4_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l571_39 = {1'b1,prefixVals_fp32_3[22 : 0]};
  assign _zz_when_Fp16Ops_l571_40 = {1'b1,sumElems32_4[22 : 0]};
  assign _zz_when_Fp16Ops_l571_41 = ((_zz_when_Fp16Ops_l560_39 < _zz_when_Fp16Ops_l560_40) || ((_zz_when_Fp16Ops_l560_40 == _zz_when_Fp16Ops_l560_39) && (_zz_when_Fp16Ops_l571_39 < _zz_when_Fp16Ops_l571_40)));
  assign _zz_when_Fp16Ops_l571_42 = (_zz_when_Fp16Ops_l571_41 ? _zz_when_Fp16Ops_l521_21 : _zz_when_Fp16Ops_l521_20);
  assign _zz_when_Fp16Ops_l560_41 = (_zz_when_Fp16Ops_l571_41 ? _zz_when_Fp16Ops_l560_40 : _zz_when_Fp16Ops_l560_39);
  assign _zz_when_Fp16Ops_l560_42 = (_zz_when_Fp16Ops_l560_41 - (_zz_when_Fp16Ops_l571_41 ? _zz_when_Fp16Ops_l560_39 : _zz_when_Fp16Ops_l560_40));
  assign _zz_when_Fp16Ops_l579_30 = {(_zz_when_Fp16Ops_l571_41 ? _zz_when_Fp16Ops_l571_40 : _zz_when_Fp16Ops_l571_39),2'b00};
  assign when_Fp16Ops_l560_10 = (8'h1a <= _zz_when_Fp16Ops_l560_42);
  always @(*) begin
    if(when_Fp16Ops_l560_10) begin
      _zz_when_Fp16Ops_l579_31 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_31 = ({(_zz_when_Fp16Ops_l571_41 ? _zz_when_Fp16Ops_l571_39 : _zz_when_Fp16Ops_l571_40),2'b00} >>> _zz_when_Fp16Ops_l560_42);
    end
  end

  assign when_Fp16Ops_l571_10 = (_zz_when_Fp16Ops_l571_42 != (_zz_when_Fp16Ops_l571_41 ? _zz_when_Fp16Ops_l521_20 : _zz_when_Fp16Ops_l521_21));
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
  assign _zz_when_Fp16Ops_l632_9 = ($signed(_zz__zz_when_Fp16Ops_l632_9) + $signed(_zz__zz_when_Fp16Ops_l632_9_6));
  always @(*) begin
    if(when_Fp16Ops_l626_10) begin
      _zz_prefixVals_fp32_4_1 = 23'h0;
    end else begin
      _zz_prefixVals_fp32_4_1 = _zz_when_Fp16Ops_l626_21[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_10 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_9));
  assign when_Fp16Ops_l634_10 = ($signed(_zz_when_Fp16Ops_l632_9) <= $signed(10'h0));
  assign when_Fp16Ops_l520_10 = (when_Fp16Ops_l526_10 && when_Fp16Ops_l528_10);
  assign when_Fp16Ops_l530_10 = (when_Fp16Ops_l532_10 && when_Fp16Ops_l534_10);
  assign prefixVals_fp32_4 = (valid_4 ? _zz_prefixVals_fp32_4 : prefixVals_fp32_3);
  assign _zz_when_Fp16Ops_l521_22 = prefixVals_fp32_4[31];
  assign _zz_when_Fp16Ops_l521_23 = sumElems32_5[31];
  assign _zz_when_Fp16Ops_l560_43 = prefixVals_fp32_4[30 : 23];
  assign _zz_when_Fp16Ops_l560_44 = sumElems32_5[30 : 23];
  assign when_Fp16Ops_l532_11 = (prefixVals_fp32_4[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_11 = (sumElems32_5[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_11 = ((prefixVals_fp32_4[30 : 23] == 8'hff) && (prefixVals_fp32_4[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_11 = ((sumElems32_5[30 : 23] == 8'hff) && (sumElems32_5[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_11 = (((prefixVals_fp32_4[30 : 23] == 8'hff) && (prefixVals_fp32_4[22 : 0] != 23'h0)) || ((sumElems32_5[30 : 23] == 8'hff) && (sumElems32_5[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_11) begin
      _zz_prefixVals_fp32_5 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_11) begin
        if(when_Fp16Ops_l521_11) begin
          _zz_prefixVals_fp32_5 = 32'h7fc00000;
        end else begin
          _zz_prefixVals_fp32_5 = prefixVals_fp32_4;
        end
      end else begin
        if(when_Fp16Ops_l526_11) begin
          _zz_prefixVals_fp32_5 = prefixVals_fp32_4;
        end else begin
          if(when_Fp16Ops_l528_11) begin
            _zz_prefixVals_fp32_5 = sumElems32_5;
          end else begin
            if(when_Fp16Ops_l530_11) begin
              _zz_prefixVals_fp32_5 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_11) begin
                _zz_prefixVals_fp32_5 = sumElems32_5;
              end else begin
                if(when_Fp16Ops_l534_11) begin
                  _zz_prefixVals_fp32_5 = prefixVals_fp32_4;
                end else begin
                  if(when_Fp16Ops_l579_11) begin
                    _zz_prefixVals_fp32_5 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_11) begin
                      _zz_prefixVals_fp32_5 = {{_zz_when_Fp16Ops_l571_46,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_11) begin
                        _zz_prefixVals_fp32_5 = {_zz_when_Fp16Ops_l571_46,31'h0};
                      end else begin
                        _zz_prefixVals_fp32_5 = {{_zz_when_Fp16Ops_l571_46,_zz__zz_prefixVals_fp32_5},_zz_prefixVals_fp32_5_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l571_43 = {1'b1,prefixVals_fp32_4[22 : 0]};
  assign _zz_when_Fp16Ops_l571_44 = {1'b1,sumElems32_5[22 : 0]};
  assign _zz_when_Fp16Ops_l571_45 = ((_zz_when_Fp16Ops_l560_43 < _zz_when_Fp16Ops_l560_44) || ((_zz_when_Fp16Ops_l560_44 == _zz_when_Fp16Ops_l560_43) && (_zz_when_Fp16Ops_l571_43 < _zz_when_Fp16Ops_l571_44)));
  assign _zz_when_Fp16Ops_l571_46 = (_zz_when_Fp16Ops_l571_45 ? _zz_when_Fp16Ops_l521_23 : _zz_when_Fp16Ops_l521_22);
  assign _zz_when_Fp16Ops_l560_45 = (_zz_when_Fp16Ops_l571_45 ? _zz_when_Fp16Ops_l560_44 : _zz_when_Fp16Ops_l560_43);
  assign _zz_when_Fp16Ops_l560_46 = (_zz_when_Fp16Ops_l560_45 - (_zz_when_Fp16Ops_l571_45 ? _zz_when_Fp16Ops_l560_43 : _zz_when_Fp16Ops_l560_44));
  assign _zz_when_Fp16Ops_l579_33 = {(_zz_when_Fp16Ops_l571_45 ? _zz_when_Fp16Ops_l571_44 : _zz_when_Fp16Ops_l571_43),2'b00};
  assign when_Fp16Ops_l560_11 = (8'h1a <= _zz_when_Fp16Ops_l560_46);
  always @(*) begin
    if(when_Fp16Ops_l560_11) begin
      _zz_when_Fp16Ops_l579_34 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_34 = ({(_zz_when_Fp16Ops_l571_45 ? _zz_when_Fp16Ops_l571_43 : _zz_when_Fp16Ops_l571_44),2'b00} >>> _zz_when_Fp16Ops_l560_46);
    end
  end

  assign when_Fp16Ops_l571_11 = (_zz_when_Fp16Ops_l571_46 != (_zz_when_Fp16Ops_l571_45 ? _zz_when_Fp16Ops_l521_22 : _zz_when_Fp16Ops_l521_23));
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
  assign _zz_when_Fp16Ops_l632_10 = ($signed(_zz__zz_when_Fp16Ops_l632_10) + $signed(_zz__zz_when_Fp16Ops_l632_10_6));
  always @(*) begin
    if(when_Fp16Ops_l626_11) begin
      _zz_prefixVals_fp32_5_1 = 23'h0;
    end else begin
      _zz_prefixVals_fp32_5_1 = _zz_when_Fp16Ops_l626_23[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_11 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_10));
  assign when_Fp16Ops_l634_11 = ($signed(_zz_when_Fp16Ops_l632_10) <= $signed(10'h0));
  assign when_Fp16Ops_l520_11 = (when_Fp16Ops_l526_11 && when_Fp16Ops_l528_11);
  assign when_Fp16Ops_l530_11 = (when_Fp16Ops_l532_11 && when_Fp16Ops_l534_11);
  assign prefixVals_fp32_5 = (valid_5 ? _zz_prefixVals_fp32_5 : prefixVals_fp32_4);
  assign _zz_when_Fp16Ops_l521_24 = prefixVals_fp32_5[31];
  assign _zz_when_Fp16Ops_l521_25 = sumElems32_6[31];
  assign _zz_when_Fp16Ops_l560_47 = prefixVals_fp32_5[30 : 23];
  assign _zz_when_Fp16Ops_l560_48 = sumElems32_6[30 : 23];
  assign when_Fp16Ops_l532_12 = (prefixVals_fp32_5[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_12 = (sumElems32_6[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_12 = ((prefixVals_fp32_5[30 : 23] == 8'hff) && (prefixVals_fp32_5[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_12 = ((sumElems32_6[30 : 23] == 8'hff) && (sumElems32_6[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_12 = (((prefixVals_fp32_5[30 : 23] == 8'hff) && (prefixVals_fp32_5[22 : 0] != 23'h0)) || ((sumElems32_6[30 : 23] == 8'hff) && (sumElems32_6[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_12) begin
      _zz_prefixVals_fp32_6 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_12) begin
        if(when_Fp16Ops_l521_12) begin
          _zz_prefixVals_fp32_6 = 32'h7fc00000;
        end else begin
          _zz_prefixVals_fp32_6 = prefixVals_fp32_5;
        end
      end else begin
        if(when_Fp16Ops_l526_12) begin
          _zz_prefixVals_fp32_6 = prefixVals_fp32_5;
        end else begin
          if(when_Fp16Ops_l528_12) begin
            _zz_prefixVals_fp32_6 = sumElems32_6;
          end else begin
            if(when_Fp16Ops_l530_12) begin
              _zz_prefixVals_fp32_6 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_12) begin
                _zz_prefixVals_fp32_6 = sumElems32_6;
              end else begin
                if(when_Fp16Ops_l534_12) begin
                  _zz_prefixVals_fp32_6 = prefixVals_fp32_5;
                end else begin
                  if(when_Fp16Ops_l579_12) begin
                    _zz_prefixVals_fp32_6 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_12) begin
                      _zz_prefixVals_fp32_6 = {{_zz_when_Fp16Ops_l571_50,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_12) begin
                        _zz_prefixVals_fp32_6 = {_zz_when_Fp16Ops_l571_50,31'h0};
                      end else begin
                        _zz_prefixVals_fp32_6 = {{_zz_when_Fp16Ops_l571_50,_zz__zz_prefixVals_fp32_6},_zz_prefixVals_fp32_6_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l571_47 = {1'b1,prefixVals_fp32_5[22 : 0]};
  assign _zz_when_Fp16Ops_l571_48 = {1'b1,sumElems32_6[22 : 0]};
  assign _zz_when_Fp16Ops_l571_49 = ((_zz_when_Fp16Ops_l560_47 < _zz_when_Fp16Ops_l560_48) || ((_zz_when_Fp16Ops_l560_48 == _zz_when_Fp16Ops_l560_47) && (_zz_when_Fp16Ops_l571_47 < _zz_when_Fp16Ops_l571_48)));
  assign _zz_when_Fp16Ops_l571_50 = (_zz_when_Fp16Ops_l571_49 ? _zz_when_Fp16Ops_l521_25 : _zz_when_Fp16Ops_l521_24);
  assign _zz_when_Fp16Ops_l560_49 = (_zz_when_Fp16Ops_l571_49 ? _zz_when_Fp16Ops_l560_48 : _zz_when_Fp16Ops_l560_47);
  assign _zz_when_Fp16Ops_l560_50 = (_zz_when_Fp16Ops_l560_49 - (_zz_when_Fp16Ops_l571_49 ? _zz_when_Fp16Ops_l560_47 : _zz_when_Fp16Ops_l560_48));
  assign _zz_when_Fp16Ops_l579_36 = {(_zz_when_Fp16Ops_l571_49 ? _zz_when_Fp16Ops_l571_48 : _zz_when_Fp16Ops_l571_47),2'b00};
  assign when_Fp16Ops_l560_12 = (8'h1a <= _zz_when_Fp16Ops_l560_50);
  always @(*) begin
    if(when_Fp16Ops_l560_12) begin
      _zz_when_Fp16Ops_l579_37 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_37 = ({(_zz_when_Fp16Ops_l571_49 ? _zz_when_Fp16Ops_l571_47 : _zz_when_Fp16Ops_l571_48),2'b00} >>> _zz_when_Fp16Ops_l560_50);
    end
  end

  assign when_Fp16Ops_l571_12 = (_zz_when_Fp16Ops_l571_50 != (_zz_when_Fp16Ops_l571_49 ? _zz_when_Fp16Ops_l521_24 : _zz_when_Fp16Ops_l521_25));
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
  assign _zz_when_Fp16Ops_l632_11 = ($signed(_zz__zz_when_Fp16Ops_l632_11) + $signed(_zz__zz_when_Fp16Ops_l632_11_6));
  always @(*) begin
    if(when_Fp16Ops_l626_12) begin
      _zz_prefixVals_fp32_6_1 = 23'h0;
    end else begin
      _zz_prefixVals_fp32_6_1 = _zz_when_Fp16Ops_l626_25[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_12 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_11));
  assign when_Fp16Ops_l634_12 = ($signed(_zz_when_Fp16Ops_l632_11) <= $signed(10'h0));
  assign when_Fp16Ops_l520_12 = (when_Fp16Ops_l526_12 && when_Fp16Ops_l528_12);
  assign when_Fp16Ops_l530_12 = (when_Fp16Ops_l532_12 && when_Fp16Ops_l534_12);
  assign prefixVals_fp32_6 = (valid_6 ? _zz_prefixVals_fp32_6 : prefixVals_fp32_5);
  assign _zz_when_Fp16Ops_l521_26 = prefixVals_fp32_6[31];
  assign _zz_when_Fp16Ops_l521_27 = sumElems32_7[31];
  assign _zz_when_Fp16Ops_l560_51 = prefixVals_fp32_6[30 : 23];
  assign _zz_when_Fp16Ops_l560_52 = sumElems32_7[30 : 23];
  assign when_Fp16Ops_l532_13 = (prefixVals_fp32_6[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_13 = (sumElems32_7[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_13 = ((prefixVals_fp32_6[30 : 23] == 8'hff) && (prefixVals_fp32_6[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_13 = ((sumElems32_7[30 : 23] == 8'hff) && (sumElems32_7[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_13 = (((prefixVals_fp32_6[30 : 23] == 8'hff) && (prefixVals_fp32_6[22 : 0] != 23'h0)) || ((sumElems32_7[30 : 23] == 8'hff) && (sumElems32_7[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_13) begin
      _zz_prefixVals_fp32_7 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_13) begin
        if(when_Fp16Ops_l521_13) begin
          _zz_prefixVals_fp32_7 = 32'h7fc00000;
        end else begin
          _zz_prefixVals_fp32_7 = prefixVals_fp32_6;
        end
      end else begin
        if(when_Fp16Ops_l526_13) begin
          _zz_prefixVals_fp32_7 = prefixVals_fp32_6;
        end else begin
          if(when_Fp16Ops_l528_13) begin
            _zz_prefixVals_fp32_7 = sumElems32_7;
          end else begin
            if(when_Fp16Ops_l530_13) begin
              _zz_prefixVals_fp32_7 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_13) begin
                _zz_prefixVals_fp32_7 = sumElems32_7;
              end else begin
                if(when_Fp16Ops_l534_13) begin
                  _zz_prefixVals_fp32_7 = prefixVals_fp32_6;
                end else begin
                  if(when_Fp16Ops_l579_13) begin
                    _zz_prefixVals_fp32_7 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_13) begin
                      _zz_prefixVals_fp32_7 = {{_zz_when_Fp16Ops_l571_54,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_13) begin
                        _zz_prefixVals_fp32_7 = {_zz_when_Fp16Ops_l571_54,31'h0};
                      end else begin
                        _zz_prefixVals_fp32_7 = {{_zz_when_Fp16Ops_l571_54,_zz__zz_prefixVals_fp32_7},_zz_prefixVals_fp32_7_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l571_51 = {1'b1,prefixVals_fp32_6[22 : 0]};
  assign _zz_when_Fp16Ops_l571_52 = {1'b1,sumElems32_7[22 : 0]};
  assign _zz_when_Fp16Ops_l571_53 = ((_zz_when_Fp16Ops_l560_51 < _zz_when_Fp16Ops_l560_52) || ((_zz_when_Fp16Ops_l560_52 == _zz_when_Fp16Ops_l560_51) && (_zz_when_Fp16Ops_l571_51 < _zz_when_Fp16Ops_l571_52)));
  assign _zz_when_Fp16Ops_l571_54 = (_zz_when_Fp16Ops_l571_53 ? _zz_when_Fp16Ops_l521_27 : _zz_when_Fp16Ops_l521_26);
  assign _zz_when_Fp16Ops_l560_53 = (_zz_when_Fp16Ops_l571_53 ? _zz_when_Fp16Ops_l560_52 : _zz_when_Fp16Ops_l560_51);
  assign _zz_when_Fp16Ops_l560_54 = (_zz_when_Fp16Ops_l560_53 - (_zz_when_Fp16Ops_l571_53 ? _zz_when_Fp16Ops_l560_51 : _zz_when_Fp16Ops_l560_52));
  assign _zz_when_Fp16Ops_l579_39 = {(_zz_when_Fp16Ops_l571_53 ? _zz_when_Fp16Ops_l571_52 : _zz_when_Fp16Ops_l571_51),2'b00};
  assign when_Fp16Ops_l560_13 = (8'h1a <= _zz_when_Fp16Ops_l560_54);
  always @(*) begin
    if(when_Fp16Ops_l560_13) begin
      _zz_when_Fp16Ops_l579_40 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_40 = ({(_zz_when_Fp16Ops_l571_53 ? _zz_when_Fp16Ops_l571_51 : _zz_when_Fp16Ops_l571_52),2'b00} >>> _zz_when_Fp16Ops_l560_54);
    end
  end

  assign when_Fp16Ops_l571_13 = (_zz_when_Fp16Ops_l571_54 != (_zz_when_Fp16Ops_l571_53 ? _zz_when_Fp16Ops_l521_26 : _zz_when_Fp16Ops_l521_27));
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
  assign _zz_when_Fp16Ops_l632_12 = ($signed(_zz__zz_when_Fp16Ops_l632_12) + $signed(_zz__zz_when_Fp16Ops_l632_12_6));
  always @(*) begin
    if(when_Fp16Ops_l626_13) begin
      _zz_prefixVals_fp32_7_1 = 23'h0;
    end else begin
      _zz_prefixVals_fp32_7_1 = _zz_when_Fp16Ops_l626_27[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_13 = ($signed(10'h0ff) <= $signed(_zz_when_Fp16Ops_l632_12));
  assign when_Fp16Ops_l634_13 = ($signed(_zz_when_Fp16Ops_l632_12) <= $signed(10'h0));
  assign when_Fp16Ops_l520_13 = (when_Fp16Ops_l526_13 && when_Fp16Ops_l528_13);
  assign when_Fp16Ops_l530_13 = (when_Fp16Ops_l532_13 && when_Fp16Ops_l534_13);
  assign prefixVals_fp32_7 = (valid_7 ? _zz_prefixVals_fp32_7 : prefixVals_fp32_6);
  assign _zz_prefixOut_1 = prefixVals_fp32_0[31];
  assign _zz_when_Fp16Ops_l665_1 = prefixVals_fp32_0[30 : 23];
  assign _zz_when_Fp16Ops_l682_2 = prefixVals_fp32_0[22 : 0];
  assign when_Fp16Ops_l659_1 = ((prefixVals_fp32_0[30 : 23] == 8'hff) && (prefixVals_fp32_0[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_1) begin
      _zz_prefixOut = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_1) begin
        _zz_prefixOut = {{_zz_prefixOut_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_1) begin
          _zz_prefixOut = {_zz_prefixOut_1,15'h0};
        end else begin
          if(when_Fp16Ops_l665_1) begin
            _zz_prefixOut = {_zz_prefixOut_1,15'h0};
          end else begin
            if(when_Fp16Ops_l688_1) begin
              _zz_prefixOut = {{_zz_prefixOut_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_1) begin
                _zz_prefixOut = {_zz_prefixOut_1,15'h0};
              end else begin
                _zz_prefixOut = {{_zz_prefixOut_1,_zz__zz_prefixOut},_zz_prefixOut_2};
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
      _zz_prefixOut_2 = 10'h0;
    end else begin
      _zz_prefixOut_2 = _zz_when_Fp16Ops_l682_3[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_1 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_1));
  assign when_Fp16Ops_l691_1 = ($signed(_zz_when_Fp16Ops_l688_1) <= $signed(10'h0));
  assign when_Fp16Ops_l661_1 = ((prefixVals_fp32_0[30 : 23] == 8'hff) && (prefixVals_fp32_0[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_1 = (prefixVals_fp32_0[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_1 = (_zz_when_Fp16Ops_l665_1 == 8'h0);
  always @(*) begin
    prefixOut[15 : 0] = (io_fp32_accum ? _zz_prefixOut : prefixVals_fp16_0);
    prefixOut[31 : 16] = (io_fp32_accum ? _zz_prefixOut_3 : prefixVals_fp16_1);
    prefixOut[47 : 32] = (io_fp32_accum ? _zz_prefixOut_6 : prefixVals_fp16_2);
    prefixOut[63 : 48] = (io_fp32_accum ? _zz_prefixOut_9 : prefixVals_fp16_3);
    prefixOut[79 : 64] = (io_fp32_accum ? _zz_prefixOut_12 : prefixVals_fp16_4);
    prefixOut[95 : 80] = (io_fp32_accum ? _zz_prefixOut_15 : prefixVals_fp16_5);
    prefixOut[111 : 96] = (io_fp32_accum ? _zz_prefixOut_18 : prefixVals_fp16_6);
    prefixOut[127 : 112] = (io_fp32_accum ? _zz_prefixOut_21 : prefixVals_fp16_7);
  end

  assign _zz_prefixOut_4 = prefixVals_fp32_1[31];
  assign _zz_when_Fp16Ops_l665_2 = prefixVals_fp32_1[30 : 23];
  assign _zz_when_Fp16Ops_l682_4 = prefixVals_fp32_1[22 : 0];
  assign when_Fp16Ops_l659_2 = ((prefixVals_fp32_1[30 : 23] == 8'hff) && (prefixVals_fp32_1[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_2) begin
      _zz_prefixOut_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_2) begin
        _zz_prefixOut_3 = {{_zz_prefixOut_4,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_2) begin
          _zz_prefixOut_3 = {_zz_prefixOut_4,15'h0};
        end else begin
          if(when_Fp16Ops_l665_2) begin
            _zz_prefixOut_3 = {_zz_prefixOut_4,15'h0};
          end else begin
            if(when_Fp16Ops_l688_2) begin
              _zz_prefixOut_3 = {{_zz_prefixOut_4,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_2) begin
                _zz_prefixOut_3 = {_zz_prefixOut_4,15'h0};
              end else begin
                _zz_prefixOut_3 = {{_zz_prefixOut_4,_zz__zz_prefixOut_3},_zz_prefixOut_5};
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
      _zz_prefixOut_5 = 10'h0;
    end else begin
      _zz_prefixOut_5 = _zz_when_Fp16Ops_l682_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_2 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_2));
  assign when_Fp16Ops_l691_2 = ($signed(_zz_when_Fp16Ops_l688_2) <= $signed(10'h0));
  assign when_Fp16Ops_l661_2 = ((prefixVals_fp32_1[30 : 23] == 8'hff) && (prefixVals_fp32_1[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_2 = (prefixVals_fp32_1[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_2 = (_zz_when_Fp16Ops_l665_2 == 8'h0);
  assign _zz_prefixOut_7 = prefixVals_fp32_2[31];
  assign _zz_when_Fp16Ops_l665_3 = prefixVals_fp32_2[30 : 23];
  assign _zz_when_Fp16Ops_l682_6 = prefixVals_fp32_2[22 : 0];
  assign when_Fp16Ops_l659_3 = ((prefixVals_fp32_2[30 : 23] == 8'hff) && (prefixVals_fp32_2[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_3) begin
      _zz_prefixOut_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_3) begin
        _zz_prefixOut_6 = {{_zz_prefixOut_7,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_3) begin
          _zz_prefixOut_6 = {_zz_prefixOut_7,15'h0};
        end else begin
          if(when_Fp16Ops_l665_3) begin
            _zz_prefixOut_6 = {_zz_prefixOut_7,15'h0};
          end else begin
            if(when_Fp16Ops_l688_3) begin
              _zz_prefixOut_6 = {{_zz_prefixOut_7,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_3) begin
                _zz_prefixOut_6 = {_zz_prefixOut_7,15'h0};
              end else begin
                _zz_prefixOut_6 = {{_zz_prefixOut_7,_zz__zz_prefixOut_6},_zz_prefixOut_8};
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
      _zz_prefixOut_8 = 10'h0;
    end else begin
      _zz_prefixOut_8 = _zz_when_Fp16Ops_l682_7[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_3 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_3));
  assign when_Fp16Ops_l691_3 = ($signed(_zz_when_Fp16Ops_l688_3) <= $signed(10'h0));
  assign when_Fp16Ops_l661_3 = ((prefixVals_fp32_2[30 : 23] == 8'hff) && (prefixVals_fp32_2[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_3 = (prefixVals_fp32_2[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_3 = (_zz_when_Fp16Ops_l665_3 == 8'h0);
  assign _zz_prefixOut_10 = prefixVals_fp32_3[31];
  assign _zz_when_Fp16Ops_l665_4 = prefixVals_fp32_3[30 : 23];
  assign _zz_when_Fp16Ops_l682_8 = prefixVals_fp32_3[22 : 0];
  assign when_Fp16Ops_l659_4 = ((prefixVals_fp32_3[30 : 23] == 8'hff) && (prefixVals_fp32_3[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_4) begin
      _zz_prefixOut_9 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_4) begin
        _zz_prefixOut_9 = {{_zz_prefixOut_10,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_4) begin
          _zz_prefixOut_9 = {_zz_prefixOut_10,15'h0};
        end else begin
          if(when_Fp16Ops_l665_4) begin
            _zz_prefixOut_9 = {_zz_prefixOut_10,15'h0};
          end else begin
            if(when_Fp16Ops_l688_4) begin
              _zz_prefixOut_9 = {{_zz_prefixOut_10,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_4) begin
                _zz_prefixOut_9 = {_zz_prefixOut_10,15'h0};
              end else begin
                _zz_prefixOut_9 = {{_zz_prefixOut_10,_zz__zz_prefixOut_9},_zz_prefixOut_11};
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
      _zz_prefixOut_11 = 10'h0;
    end else begin
      _zz_prefixOut_11 = _zz_when_Fp16Ops_l682_9[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_4 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_4));
  assign when_Fp16Ops_l691_4 = ($signed(_zz_when_Fp16Ops_l688_4) <= $signed(10'h0));
  assign when_Fp16Ops_l661_4 = ((prefixVals_fp32_3[30 : 23] == 8'hff) && (prefixVals_fp32_3[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_4 = (prefixVals_fp32_3[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_4 = (_zz_when_Fp16Ops_l665_4 == 8'h0);
  assign _zz_prefixOut_13 = prefixVals_fp32_4[31];
  assign _zz_when_Fp16Ops_l665_5 = prefixVals_fp32_4[30 : 23];
  assign _zz_when_Fp16Ops_l682_10 = prefixVals_fp32_4[22 : 0];
  assign when_Fp16Ops_l659_5 = ((prefixVals_fp32_4[30 : 23] == 8'hff) && (prefixVals_fp32_4[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_5) begin
      _zz_prefixOut_12 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_5) begin
        _zz_prefixOut_12 = {{_zz_prefixOut_13,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_5) begin
          _zz_prefixOut_12 = {_zz_prefixOut_13,15'h0};
        end else begin
          if(when_Fp16Ops_l665_5) begin
            _zz_prefixOut_12 = {_zz_prefixOut_13,15'h0};
          end else begin
            if(when_Fp16Ops_l688_5) begin
              _zz_prefixOut_12 = {{_zz_prefixOut_13,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_5) begin
                _zz_prefixOut_12 = {_zz_prefixOut_13,15'h0};
              end else begin
                _zz_prefixOut_12 = {{_zz_prefixOut_13,_zz__zz_prefixOut_12},_zz_prefixOut_14};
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
      _zz_prefixOut_14 = 10'h0;
    end else begin
      _zz_prefixOut_14 = _zz_when_Fp16Ops_l682_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_5 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_5));
  assign when_Fp16Ops_l691_5 = ($signed(_zz_when_Fp16Ops_l688_5) <= $signed(10'h0));
  assign when_Fp16Ops_l661_5 = ((prefixVals_fp32_4[30 : 23] == 8'hff) && (prefixVals_fp32_4[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_5 = (prefixVals_fp32_4[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_5 = (_zz_when_Fp16Ops_l665_5 == 8'h0);
  assign _zz_prefixOut_16 = prefixVals_fp32_5[31];
  assign _zz_when_Fp16Ops_l665_6 = prefixVals_fp32_5[30 : 23];
  assign _zz_when_Fp16Ops_l682_12 = prefixVals_fp32_5[22 : 0];
  assign when_Fp16Ops_l659_6 = ((prefixVals_fp32_5[30 : 23] == 8'hff) && (prefixVals_fp32_5[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_6) begin
      _zz_prefixOut_15 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_6) begin
        _zz_prefixOut_15 = {{_zz_prefixOut_16,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_6) begin
          _zz_prefixOut_15 = {_zz_prefixOut_16,15'h0};
        end else begin
          if(when_Fp16Ops_l665_6) begin
            _zz_prefixOut_15 = {_zz_prefixOut_16,15'h0};
          end else begin
            if(when_Fp16Ops_l688_6) begin
              _zz_prefixOut_15 = {{_zz_prefixOut_16,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_6) begin
                _zz_prefixOut_15 = {_zz_prefixOut_16,15'h0};
              end else begin
                _zz_prefixOut_15 = {{_zz_prefixOut_16,_zz__zz_prefixOut_15},_zz_prefixOut_17};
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
      _zz_prefixOut_17 = 10'h0;
    end else begin
      _zz_prefixOut_17 = _zz_when_Fp16Ops_l682_13[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_6 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_6));
  assign when_Fp16Ops_l691_6 = ($signed(_zz_when_Fp16Ops_l688_6) <= $signed(10'h0));
  assign when_Fp16Ops_l661_6 = ((prefixVals_fp32_5[30 : 23] == 8'hff) && (prefixVals_fp32_5[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_6 = (prefixVals_fp32_5[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_6 = (_zz_when_Fp16Ops_l665_6 == 8'h0);
  assign _zz_prefixOut_19 = prefixVals_fp32_6[31];
  assign _zz_when_Fp16Ops_l665_7 = prefixVals_fp32_6[30 : 23];
  assign _zz_when_Fp16Ops_l682_14 = prefixVals_fp32_6[22 : 0];
  assign when_Fp16Ops_l659_7 = ((prefixVals_fp32_6[30 : 23] == 8'hff) && (prefixVals_fp32_6[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_7) begin
      _zz_prefixOut_18 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_7) begin
        _zz_prefixOut_18 = {{_zz_prefixOut_19,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_7) begin
          _zz_prefixOut_18 = {_zz_prefixOut_19,15'h0};
        end else begin
          if(when_Fp16Ops_l665_7) begin
            _zz_prefixOut_18 = {_zz_prefixOut_19,15'h0};
          end else begin
            if(when_Fp16Ops_l688_7) begin
              _zz_prefixOut_18 = {{_zz_prefixOut_19,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_7) begin
                _zz_prefixOut_18 = {_zz_prefixOut_19,15'h0};
              end else begin
                _zz_prefixOut_18 = {{_zz_prefixOut_19,_zz__zz_prefixOut_18},_zz_prefixOut_20};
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
      _zz_prefixOut_20 = 10'h0;
    end else begin
      _zz_prefixOut_20 = _zz_when_Fp16Ops_l682_15[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_7 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_7));
  assign when_Fp16Ops_l691_7 = ($signed(_zz_when_Fp16Ops_l688_7) <= $signed(10'h0));
  assign when_Fp16Ops_l661_7 = ((prefixVals_fp32_6[30 : 23] == 8'hff) && (prefixVals_fp32_6[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_7 = (prefixVals_fp32_6[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_7 = (_zz_when_Fp16Ops_l665_7 == 8'h0);
  assign _zz_prefixOut_22 = prefixVals_fp32_7[31];
  assign _zz_when_Fp16Ops_l665_8 = prefixVals_fp32_7[30 : 23];
  assign _zz_when_Fp16Ops_l682_16 = prefixVals_fp32_7[22 : 0];
  assign when_Fp16Ops_l659_8 = ((prefixVals_fp32_7[30 : 23] == 8'hff) && (prefixVals_fp32_7[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_8) begin
      _zz_prefixOut_21 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_8) begin
        _zz_prefixOut_21 = {{_zz_prefixOut_22,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_8) begin
          _zz_prefixOut_21 = {_zz_prefixOut_22,15'h0};
        end else begin
          if(when_Fp16Ops_l665_8) begin
            _zz_prefixOut_21 = {_zz_prefixOut_22,15'h0};
          end else begin
            if(when_Fp16Ops_l688_8) begin
              _zz_prefixOut_21 = {{_zz_prefixOut_22,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_8) begin
                _zz_prefixOut_21 = {_zz_prefixOut_22,15'h0};
              end else begin
                _zz_prefixOut_21 = {{_zz_prefixOut_22,_zz__zz_prefixOut_21},_zz_prefixOut_23};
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
      _zz_prefixOut_23 = 10'h0;
    end else begin
      _zz_prefixOut_23 = _zz_when_Fp16Ops_l682_17[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_8 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688_8));
  assign when_Fp16Ops_l691_8 = ($signed(_zz_when_Fp16Ops_l688_8) <= $signed(10'h0));
  assign when_Fp16Ops_l661_8 = ((prefixVals_fp32_7[30 : 23] == 8'hff) && (prefixVals_fp32_7[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_8 = (prefixVals_fp32_7[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_8 = (_zz_when_Fp16Ops_l665_8 == 8'h0);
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
