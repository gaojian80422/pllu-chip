// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : MacArrayV2
// Git hash  : 0907a8a58c3d22c903765dde4b6fa0ce2849e5f4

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
  wire       [31:0]   _zz__zz_when_MacArrayV2_l224;
  wire       [3:0]    _zz__zz_when_MacArrayV2_l230_2;
  wire       [3:0]    _zz__zz_when_MacArrayV2_l230_2_1;
  wire       [3:0]    _zz__zz_when_MacArrayV2_l230_2_2;
  wire       [4:0]    _zz__zz_when_MacArrayV2_l230_3;
  wire       [4:0]    _zz__zz_when_MacArrayV2_l230_3_1;
  wire       [4:0]    _zz__zz_when_MacArrayV2_l230_3_2;
  wire       [5:0]    _zz__zz_when_MacArrayV2_l230_4;
  wire       [5:0]    _zz__zz_when_MacArrayV2_l230_4_1;
  wire       [5:0]    _zz__zz_when_MacArrayV2_l230_4_2;
  wire       [10:0]   _zz__zz_when_MacArrayV2_l224_2;
  wire       [9:0]    _zz__zz_when_MacArrayV2_l224_2_1;
  wire       [10:0]   _zz__zz_when_MacArrayV2_l224_2_2;
  wire       [0:0]    _zz__zz_when_MacArrayV2_l224_2_3;
  wire       [6:0]    _zz__zz_when_MacArrayV2_l230_5;
  wire       [6:0]    _zz__zz_when_MacArrayV2_l230_5_1;
  wire       [6:0]    _zz__zz_when_MacArrayV2_l230_5_2;
  wire       [0:0]    _zz__zz_when_MacArrayV2_l230_5_3;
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
  wire       [4:0]    _zz__zz_dequant_fp16_0;
  wire       [31:0]   _zz__zz_when_MacArrayV2_l224_3;
  wire       [3:0]    _zz__zz_when_MacArrayV2_l230_8;
  wire       [3:0]    _zz__zz_when_MacArrayV2_l230_8_1;
  wire       [3:0]    _zz__zz_when_MacArrayV2_l230_8_2;
  wire       [4:0]    _zz__zz_when_MacArrayV2_l230_9;
  wire       [4:0]    _zz__zz_when_MacArrayV2_l230_9_1;
  wire       [4:0]    _zz__zz_when_MacArrayV2_l230_9_2;
  wire       [5:0]    _zz__zz_when_MacArrayV2_l230_10;
  wire       [5:0]    _zz__zz_when_MacArrayV2_l230_10_1;
  wire       [5:0]    _zz__zz_when_MacArrayV2_l230_10_2;
  wire       [10:0]   _zz__zz_when_MacArrayV2_l224_5;
  wire       [9:0]    _zz__zz_when_MacArrayV2_l224_5_1;
  wire       [10:0]   _zz__zz_when_MacArrayV2_l224_5_2;
  wire       [0:0]    _zz__zz_when_MacArrayV2_l224_5_3;
  wire       [6:0]    _zz__zz_when_MacArrayV2_l230_11;
  wire       [6:0]    _zz__zz_when_MacArrayV2_l230_11_1;
  wire       [6:0]    _zz__zz_when_MacArrayV2_l230_11_2;
  wire       [0:0]    _zz__zz_when_MacArrayV2_l230_11_3;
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
  wire       [4:0]    _zz__zz_dequant_fp16_1;
  wire       [31:0]   _zz__zz_when_MacArrayV2_l224_6;
  wire       [3:0]    _zz__zz_when_MacArrayV2_l230_14;
  wire       [3:0]    _zz__zz_when_MacArrayV2_l230_14_1;
  wire       [3:0]    _zz__zz_when_MacArrayV2_l230_14_2;
  wire       [4:0]    _zz__zz_when_MacArrayV2_l230_15;
  wire       [4:0]    _zz__zz_when_MacArrayV2_l230_15_1;
  wire       [4:0]    _zz__zz_when_MacArrayV2_l230_15_2;
  wire       [5:0]    _zz__zz_when_MacArrayV2_l230_16;
  wire       [5:0]    _zz__zz_when_MacArrayV2_l230_16_1;
  wire       [5:0]    _zz__zz_when_MacArrayV2_l230_16_2;
  wire       [10:0]   _zz__zz_when_MacArrayV2_l224_8;
  wire       [9:0]    _zz__zz_when_MacArrayV2_l224_8_1;
  wire       [10:0]   _zz__zz_when_MacArrayV2_l224_8_2;
  wire       [0:0]    _zz__zz_when_MacArrayV2_l224_8_3;
  wire       [6:0]    _zz__zz_when_MacArrayV2_l230_17;
  wire       [6:0]    _zz__zz_when_MacArrayV2_l230_17_1;
  wire       [6:0]    _zz__zz_when_MacArrayV2_l230_17_2;
  wire       [0:0]    _zz__zz_when_MacArrayV2_l230_17_3;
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
  wire       [4:0]    _zz__zz_dequant_fp16_2;
  wire       [31:0]   _zz__zz_when_MacArrayV2_l224_9;
  wire       [3:0]    _zz__zz_when_MacArrayV2_l230_20;
  wire       [3:0]    _zz__zz_when_MacArrayV2_l230_20_1;
  wire       [3:0]    _zz__zz_when_MacArrayV2_l230_20_2;
  wire       [4:0]    _zz__zz_when_MacArrayV2_l230_21;
  wire       [4:0]    _zz__zz_when_MacArrayV2_l230_21_1;
  wire       [4:0]    _zz__zz_when_MacArrayV2_l230_21_2;
  wire       [5:0]    _zz__zz_when_MacArrayV2_l230_22;
  wire       [5:0]    _zz__zz_when_MacArrayV2_l230_22_1;
  wire       [5:0]    _zz__zz_when_MacArrayV2_l230_22_2;
  wire       [10:0]   _zz__zz_when_MacArrayV2_l224_11;
  wire       [9:0]    _zz__zz_when_MacArrayV2_l224_11_1;
  wire       [10:0]   _zz__zz_when_MacArrayV2_l224_11_2;
  wire       [0:0]    _zz__zz_when_MacArrayV2_l224_11_3;
  wire       [6:0]    _zz__zz_when_MacArrayV2_l230_23;
  wire       [6:0]    _zz__zz_when_MacArrayV2_l230_23_1;
  wire       [6:0]    _zz__zz_when_MacArrayV2_l230_23_2;
  wire       [0:0]    _zz__zz_when_MacArrayV2_l230_23_3;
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
  wire       [4:0]    _zz__zz_dequant_fp16_3;
  wire       [31:0]   _zz__zz_when_MacArrayV2_l224_12;
  wire       [3:0]    _zz__zz_when_MacArrayV2_l230_26;
  wire       [3:0]    _zz__zz_when_MacArrayV2_l230_26_1;
  wire       [3:0]    _zz__zz_when_MacArrayV2_l230_26_2;
  wire       [4:0]    _zz__zz_when_MacArrayV2_l230_27;
  wire       [4:0]    _zz__zz_when_MacArrayV2_l230_27_1;
  wire       [4:0]    _zz__zz_when_MacArrayV2_l230_27_2;
  wire       [5:0]    _zz__zz_when_MacArrayV2_l230_28;
  wire       [5:0]    _zz__zz_when_MacArrayV2_l230_28_1;
  wire       [5:0]    _zz__zz_when_MacArrayV2_l230_28_2;
  wire       [10:0]   _zz__zz_when_MacArrayV2_l224_14;
  wire       [9:0]    _zz__zz_when_MacArrayV2_l224_14_1;
  wire       [10:0]   _zz__zz_when_MacArrayV2_l224_14_2;
  wire       [0:0]    _zz__zz_when_MacArrayV2_l224_14_3;
  wire       [6:0]    _zz__zz_when_MacArrayV2_l230_29;
  wire       [6:0]    _zz__zz_when_MacArrayV2_l230_29_1;
  wire       [6:0]    _zz__zz_when_MacArrayV2_l230_29_2;
  wire       [0:0]    _zz__zz_when_MacArrayV2_l230_29_3;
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
  wire       [4:0]    _zz__zz_dequant_fp16_4;
  wire       [31:0]   _zz__zz_when_MacArrayV2_l224_15;
  wire       [3:0]    _zz__zz_when_MacArrayV2_l230_32;
  wire       [3:0]    _zz__zz_when_MacArrayV2_l230_32_1;
  wire       [3:0]    _zz__zz_when_MacArrayV2_l230_32_2;
  wire       [4:0]    _zz__zz_when_MacArrayV2_l230_33;
  wire       [4:0]    _zz__zz_when_MacArrayV2_l230_33_1;
  wire       [4:0]    _zz__zz_when_MacArrayV2_l230_33_2;
  wire       [5:0]    _zz__zz_when_MacArrayV2_l230_34;
  wire       [5:0]    _zz__zz_when_MacArrayV2_l230_34_1;
  wire       [5:0]    _zz__zz_when_MacArrayV2_l230_34_2;
  wire       [10:0]   _zz__zz_when_MacArrayV2_l224_17;
  wire       [9:0]    _zz__zz_when_MacArrayV2_l224_17_1;
  wire       [10:0]   _zz__zz_when_MacArrayV2_l224_17_2;
  wire       [0:0]    _zz__zz_when_MacArrayV2_l224_17_3;
  wire       [6:0]    _zz__zz_when_MacArrayV2_l230_35;
  wire       [6:0]    _zz__zz_when_MacArrayV2_l230_35_1;
  wire       [6:0]    _zz__zz_when_MacArrayV2_l230_35_2;
  wire       [0:0]    _zz__zz_when_MacArrayV2_l230_35_3;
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
  wire       [4:0]    _zz__zz_dequant_fp16_5;
  wire       [31:0]   _zz__zz_when_MacArrayV2_l224_18;
  wire       [3:0]    _zz__zz_when_MacArrayV2_l230_38;
  wire       [3:0]    _zz__zz_when_MacArrayV2_l230_38_1;
  wire       [3:0]    _zz__zz_when_MacArrayV2_l230_38_2;
  wire       [4:0]    _zz__zz_when_MacArrayV2_l230_39;
  wire       [4:0]    _zz__zz_when_MacArrayV2_l230_39_1;
  wire       [4:0]    _zz__zz_when_MacArrayV2_l230_39_2;
  wire       [5:0]    _zz__zz_when_MacArrayV2_l230_40;
  wire       [5:0]    _zz__zz_when_MacArrayV2_l230_40_1;
  wire       [5:0]    _zz__zz_when_MacArrayV2_l230_40_2;
  wire       [10:0]   _zz__zz_when_MacArrayV2_l224_20;
  wire       [9:0]    _zz__zz_when_MacArrayV2_l224_20_1;
  wire       [10:0]   _zz__zz_when_MacArrayV2_l224_20_2;
  wire       [0:0]    _zz__zz_when_MacArrayV2_l224_20_3;
  wire       [6:0]    _zz__zz_when_MacArrayV2_l230_41;
  wire       [6:0]    _zz__zz_when_MacArrayV2_l230_41_1;
  wire       [6:0]    _zz__zz_when_MacArrayV2_l230_41_2;
  wire       [0:0]    _zz__zz_when_MacArrayV2_l230_41_3;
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
  wire       [4:0]    _zz__zz_dequant_fp16_6;
  wire       [31:0]   _zz__zz_when_MacArrayV2_l224_21;
  wire       [3:0]    _zz__zz_when_MacArrayV2_l230_44;
  wire       [3:0]    _zz__zz_when_MacArrayV2_l230_44_1;
  wire       [3:0]    _zz__zz_when_MacArrayV2_l230_44_2;
  wire       [4:0]    _zz__zz_when_MacArrayV2_l230_45;
  wire       [4:0]    _zz__zz_when_MacArrayV2_l230_45_1;
  wire       [4:0]    _zz__zz_when_MacArrayV2_l230_45_2;
  wire       [5:0]    _zz__zz_when_MacArrayV2_l230_46;
  wire       [5:0]    _zz__zz_when_MacArrayV2_l230_46_1;
  wire       [5:0]    _zz__zz_when_MacArrayV2_l230_46_2;
  wire       [10:0]   _zz__zz_when_MacArrayV2_l224_23;
  wire       [9:0]    _zz__zz_when_MacArrayV2_l224_23_1;
  wire       [10:0]   _zz__zz_when_MacArrayV2_l224_23_2;
  wire       [0:0]    _zz__zz_when_MacArrayV2_l224_23_3;
  wire       [6:0]    _zz__zz_when_MacArrayV2_l230_47;
  wire       [6:0]    _zz__zz_when_MacArrayV2_l230_47_1;
  wire       [6:0]    _zz__zz_when_MacArrayV2_l230_47_2;
  wire       [0:0]    _zz__zz_when_MacArrayV2_l230_47_3;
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
  wire       [4:0]    _zz__zz_dequant_fp16_7;
  wire       [3:0]    _zz__zz_pe_weight_int_0_0;
  wire       [3:0]    _zz__zz_pe_weight_int_0_1;
  wire       [3:0]    _zz__zz_pe_weight_int_0_2;
  wire       [3:0]    _zz__zz_pe_weight_int_0_3;
  wire       [3:0]    _zz__zz_pe_weight_int_0_4;
  wire       [3:0]    _zz__zz_pe_weight_int_0_5;
  wire       [3:0]    _zz__zz_pe_weight_int_0_6;
  wire       [3:0]    _zz__zz_pe_weight_int_0_7;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l76_40;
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
  wire       [4:0]    _zz__zz_when_Fp16Ops_l186;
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
  wire       [4:0]    _zz__zz_accum_fp_0;
  wire       [31:0]   _zz_accum_int_0;
  wire       [63:0]   _zz_accum_int_0_1;
  wire       [31:0]   _zz_accum_int_0_2;
  reg        [7:0]    _zz_accum_int_0_3;
  wire       [31:0]   _zz_accum_int_0_4;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l76_43;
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
  wire       [4:0]    _zz__zz_when_Fp16Ops_l186_4;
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
  wire       [4:0]    _zz__zz_accum_fp_1;
  wire       [31:0]   _zz_accum_int_1;
  wire       [63:0]   _zz_accum_int_1_1;
  wire       [31:0]   _zz_accum_int_1_2;
  reg        [7:0]    _zz_accum_int_1_3;
  wire       [31:0]   _zz_accum_int_1_4;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l76_46;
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
  wire       [4:0]    _zz__zz_when_Fp16Ops_l186_8;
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
  wire       [4:0]    _zz__zz_accum_fp_2;
  wire       [31:0]   _zz_accum_int_2;
  wire       [63:0]   _zz_accum_int_2_1;
  wire       [31:0]   _zz_accum_int_2_2;
  reg        [7:0]    _zz_accum_int_2_3;
  wire       [31:0]   _zz_accum_int_2_4;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l76_49;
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
  wire       [4:0]    _zz__zz_when_Fp16Ops_l186_12;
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
  wire       [4:0]    _zz__zz_accum_fp_3;
  wire       [31:0]   _zz_accum_int_3;
  wire       [63:0]   _zz_accum_int_3_1;
  wire       [31:0]   _zz_accum_int_3_2;
  reg        [7:0]    _zz_accum_int_3_3;
  wire       [31:0]   _zz_accum_int_3_4;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l76_52;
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
  wire       [4:0]    _zz__zz_when_Fp16Ops_l186_16;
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
  wire       [4:0]    _zz__zz_accum_fp_4;
  wire       [31:0]   _zz_accum_int_4;
  wire       [63:0]   _zz_accum_int_4_1;
  wire       [31:0]   _zz_accum_int_4_2;
  reg        [7:0]    _zz_accum_int_4_3;
  wire       [31:0]   _zz_accum_int_4_4;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l76_55;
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
  wire       [4:0]    _zz__zz_when_Fp16Ops_l186_20;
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
  wire       [4:0]    _zz__zz_accum_fp_5;
  wire       [31:0]   _zz_accum_int_5;
  wire       [63:0]   _zz_accum_int_5_1;
  wire       [31:0]   _zz_accum_int_5_2;
  reg        [7:0]    _zz_accum_int_5_3;
  wire       [31:0]   _zz_accum_int_5_4;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l76_58;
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
  wire       [4:0]    _zz__zz_when_Fp16Ops_l186_24;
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
  wire       [4:0]    _zz__zz_accum_fp_6;
  wire       [31:0]   _zz_accum_int_6;
  wire       [63:0]   _zz_accum_int_6_1;
  wire       [31:0]   _zz_accum_int_6_2;
  reg        [7:0]    _zz_accum_int_6_3;
  wire       [31:0]   _zz_accum_int_6_4;
  reg        [15:0]   _zz__zz_when_Fp16Ops_l76_61;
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
  wire       [4:0]    _zz__zz_when_Fp16Ops_l186_28;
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
  wire       [4:0]    _zz__zz_accum_fp_7;
  wire       [31:0]   _zz_accum_int_7;
  wire       [63:0]   _zz_accum_int_7_1;
  wire       [31:0]   _zz_accum_int_7_2;
  reg        [7:0]    _zz_accum_int_7_3;
  wire       [31:0]   _zz_accum_int_7_4;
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
  reg        [31:0]   accum_int_0;
  reg        [31:0]   accum_int_1;
  reg        [31:0]   accum_int_2;
  reg        [31:0]   accum_int_3;
  reg        [31:0]   accum_int_4;
  reg        [31:0]   accum_int_5;
  reg        [31:0]   accum_int_6;
  reg        [31:0]   accum_int_7;
  reg        [15:0]   accum_fp_0;
  reg        [15:0]   accum_fp_1;
  reg        [15:0]   accum_fp_2;
  reg        [15:0]   accum_fp_3;
  reg        [15:0]   accum_fp_4;
  reg        [15:0]   accum_fp_5;
  reg        [15:0]   accum_fp_6;
  reg        [15:0]   accum_fp_7;
  reg        [15:0]   scale_regs_0;
  reg        [15:0]   scale_regs_1;
  reg        [15:0]   scale_regs_2;
  reg        [15:0]   scale_regs_3;
  reg        [15:0]   scale_regs_4;
  reg        [15:0]   scale_regs_5;
  reg        [15:0]   scale_regs_6;
  reg        [15:0]   scale_regs_7;
  reg        [7:0]    act_int4;
  wire                when_MacArrayV2_l116;
  wire                when_MacArrayV2_l116_1;
  wire                when_MacArrayV2_l116_2;
  wire                when_MacArrayV2_l116_3;
  wire                when_MacArrayV2_l116_4;
  wire                when_MacArrayV2_l116_5;
  wire                when_MacArrayV2_l116_6;
  wire                when_MacArrayV2_l116_7;
  reg        [7:0]    act_int8;
  wire                when_MacArrayV2_l132;
  wire                when_MacArrayV2_l132_1;
  wire                when_MacArrayV2_l132_2;
  wire                when_MacArrayV2_l132_3;
  wire                when_MacArrayV2_l132_4;
  wire                when_MacArrayV2_l132_5;
  wire                when_MacArrayV2_l132_6;
  wire                when_MacArrayV2_l132_7;
  reg        [15:0]   act_fp16;
  wire                when_MacArrayV2_l141;
  wire                when_MacArrayV2_l141_1;
  wire                when_MacArrayV2_l141_2;
  wire                when_MacArrayV2_l141_3;
  wire                when_MacArrayV2_l141_4;
  wire                when_MacArrayV2_l141_5;
  wire                when_MacArrayV2_l141_6;
  wire                when_MacArrayV2_l141_7;
  wire       [7:0]    act_int;
  wire       [15:0]   dequant_fp16_0;
  wire       [15:0]   dequant_fp16_1;
  wire       [15:0]   dequant_fp16_2;
  wire       [15:0]   dequant_fp16_3;
  wire       [15:0]   dequant_fp16_4;
  wire       [15:0]   dequant_fp16_5;
  wire       [15:0]   dequant_fp16_6;
  wire       [15:0]   dequant_fp16_7;
  reg        [15:0]   _zz_when_Fp16Ops_l76;
  wire                _zz_when_Fp16Ops_l76_1;
  wire       [31:0]   _zz_when_MacArrayV2_l224;
  wire                when_MacArrayV2_l203;
  wire       [15:0]   _zz_when_MacArrayV2_l157;
  wire                _zz_when_MacArrayV2_l230;
  wire       [15:0]   _zz_when_MacArrayV2_l157_1;
  wire       [7:0]    _zz_when_MacArrayV2_l157_2;
  wire                _zz_when_MacArrayV2_l157_3;
  wire       [7:0]    _zz_when_MacArrayV2_l157_4;
  wire       [3:0]    _zz_when_MacArrayV2_l157_5;
  wire                _zz_when_MacArrayV2_l157_6;
  wire       [3:0]    _zz_when_MacArrayV2_l157_7;
  reg        [2:0]    _zz_when_MacArrayV2_l230_1;
  wire                when_MacArrayV2_l157;
  wire                when_MacArrayV2_l159;
  wire                when_MacArrayV2_l161;
  wire                when_MacArrayV2_l163;
  wire       [3:0]    _zz_when_MacArrayV2_l230_2;
  wire       [4:0]    _zz_when_MacArrayV2_l230_3;
  wire       [5:0]    _zz_when_MacArrayV2_l230_4;
  wire       [31:0]   _zz_when_MacArrayV2_l224_1;
  wire       [10:0]   _zz_when_MacArrayV2_l224_2;
  wire                when_MacArrayV2_l224;
  wire       [6:0]    _zz_when_MacArrayV2_l230_5;
  reg        [9:0]    _zz_when_Fp16Ops_l76_2;
  wire                when_MacArrayV2_l230;
  wire                when_MacArrayV2_l233;
  wire       [15:0]   _zz_when_Fp16Ops_l76_3;
  wire       [15:0]   _zz_when_Fp16Ops_l76_4;
  reg        [15:0]   _zz_dequant_fp16_0;
  wire                _zz_dequant_fp16_0_1;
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
  reg        [9:0]    _zz_dequant_fp16_0_2;
  wire                when_Fp16Ops_l128;
  wire                when_Fp16Ops_l130;
  wire                when_Fp16Ops_l78;
  wire                when_Fp16Ops_l80;
  wire                when_Fp16Ops_l82;
  reg        [15:0]   _zz_when_Fp16Ops_l76_5;
  wire                _zz_when_Fp16Ops_l76_6;
  wire       [31:0]   _zz_when_MacArrayV2_l224_3;
  wire                when_MacArrayV2_l203_1;
  wire       [15:0]   _zz_when_MacArrayV2_l157_8;
  wire                _zz_when_MacArrayV2_l230_6;
  wire       [15:0]   _zz_when_MacArrayV2_l157_9;
  wire       [7:0]    _zz_when_MacArrayV2_l157_10;
  wire                _zz_when_MacArrayV2_l157_11;
  wire       [7:0]    _zz_when_MacArrayV2_l157_12;
  wire       [3:0]    _zz_when_MacArrayV2_l157_13;
  wire                _zz_when_MacArrayV2_l157_14;
  wire       [3:0]    _zz_when_MacArrayV2_l157_15;
  reg        [2:0]    _zz_when_MacArrayV2_l230_7;
  wire                when_MacArrayV2_l157_1;
  wire                when_MacArrayV2_l159_1;
  wire                when_MacArrayV2_l161_1;
  wire                when_MacArrayV2_l163_1;
  wire       [3:0]    _zz_when_MacArrayV2_l230_8;
  wire       [4:0]    _zz_when_MacArrayV2_l230_9;
  wire       [5:0]    _zz_when_MacArrayV2_l230_10;
  wire       [31:0]   _zz_when_MacArrayV2_l224_4;
  wire       [10:0]   _zz_when_MacArrayV2_l224_5;
  wire                when_MacArrayV2_l224_1;
  wire       [6:0]    _zz_when_MacArrayV2_l230_11;
  reg        [9:0]    _zz_when_Fp16Ops_l76_7;
  wire                when_MacArrayV2_l230_1;
  wire                when_MacArrayV2_l233_1;
  wire       [15:0]   _zz_when_Fp16Ops_l76_8;
  wire       [15:0]   _zz_when_Fp16Ops_l76_9;
  reg        [15:0]   _zz_dequant_fp16_1;
  wire                _zz_dequant_fp16_1_1;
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
  reg        [9:0]    _zz_dequant_fp16_1_2;
  wire                when_Fp16Ops_l128_1;
  wire                when_Fp16Ops_l130_1;
  wire                when_Fp16Ops_l78_1;
  wire                when_Fp16Ops_l80_1;
  wire                when_Fp16Ops_l82_1;
  reg        [15:0]   _zz_when_Fp16Ops_l76_10;
  wire                _zz_when_Fp16Ops_l76_11;
  wire       [31:0]   _zz_when_MacArrayV2_l224_6;
  wire                when_MacArrayV2_l203_2;
  wire       [15:0]   _zz_when_MacArrayV2_l157_16;
  wire                _zz_when_MacArrayV2_l230_12;
  wire       [15:0]   _zz_when_MacArrayV2_l157_17;
  wire       [7:0]    _zz_when_MacArrayV2_l157_18;
  wire                _zz_when_MacArrayV2_l157_19;
  wire       [7:0]    _zz_when_MacArrayV2_l157_20;
  wire       [3:0]    _zz_when_MacArrayV2_l157_21;
  wire                _zz_when_MacArrayV2_l157_22;
  wire       [3:0]    _zz_when_MacArrayV2_l157_23;
  reg        [2:0]    _zz_when_MacArrayV2_l230_13;
  wire                when_MacArrayV2_l157_2;
  wire                when_MacArrayV2_l159_2;
  wire                when_MacArrayV2_l161_2;
  wire                when_MacArrayV2_l163_2;
  wire       [3:0]    _zz_when_MacArrayV2_l230_14;
  wire       [4:0]    _zz_when_MacArrayV2_l230_15;
  wire       [5:0]    _zz_when_MacArrayV2_l230_16;
  wire       [31:0]   _zz_when_MacArrayV2_l224_7;
  wire       [10:0]   _zz_when_MacArrayV2_l224_8;
  wire                when_MacArrayV2_l224_2;
  wire       [6:0]    _zz_when_MacArrayV2_l230_17;
  reg        [9:0]    _zz_when_Fp16Ops_l76_12;
  wire                when_MacArrayV2_l230_2;
  wire                when_MacArrayV2_l233_2;
  wire       [15:0]   _zz_when_Fp16Ops_l76_13;
  wire       [15:0]   _zz_when_Fp16Ops_l76_14;
  reg        [15:0]   _zz_dequant_fp16_2;
  wire                _zz_dequant_fp16_2_1;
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
  reg        [9:0]    _zz_dequant_fp16_2_2;
  wire                when_Fp16Ops_l128_2;
  wire                when_Fp16Ops_l130_2;
  wire                when_Fp16Ops_l78_2;
  wire                when_Fp16Ops_l80_2;
  wire                when_Fp16Ops_l82_2;
  reg        [15:0]   _zz_when_Fp16Ops_l76_15;
  wire                _zz_when_Fp16Ops_l76_16;
  wire       [31:0]   _zz_when_MacArrayV2_l224_9;
  wire                when_MacArrayV2_l203_3;
  wire       [15:0]   _zz_when_MacArrayV2_l157_24;
  wire                _zz_when_MacArrayV2_l230_18;
  wire       [15:0]   _zz_when_MacArrayV2_l157_25;
  wire       [7:0]    _zz_when_MacArrayV2_l157_26;
  wire                _zz_when_MacArrayV2_l157_27;
  wire       [7:0]    _zz_when_MacArrayV2_l157_28;
  wire       [3:0]    _zz_when_MacArrayV2_l157_29;
  wire                _zz_when_MacArrayV2_l157_30;
  wire       [3:0]    _zz_when_MacArrayV2_l157_31;
  reg        [2:0]    _zz_when_MacArrayV2_l230_19;
  wire                when_MacArrayV2_l157_3;
  wire                when_MacArrayV2_l159_3;
  wire                when_MacArrayV2_l161_3;
  wire                when_MacArrayV2_l163_3;
  wire       [3:0]    _zz_when_MacArrayV2_l230_20;
  wire       [4:0]    _zz_when_MacArrayV2_l230_21;
  wire       [5:0]    _zz_when_MacArrayV2_l230_22;
  wire       [31:0]   _zz_when_MacArrayV2_l224_10;
  wire       [10:0]   _zz_when_MacArrayV2_l224_11;
  wire                when_MacArrayV2_l224_3;
  wire       [6:0]    _zz_when_MacArrayV2_l230_23;
  reg        [9:0]    _zz_when_Fp16Ops_l76_17;
  wire                when_MacArrayV2_l230_3;
  wire                when_MacArrayV2_l233_3;
  wire       [15:0]   _zz_when_Fp16Ops_l76_18;
  wire       [15:0]   _zz_when_Fp16Ops_l76_19;
  reg        [15:0]   _zz_dequant_fp16_3;
  wire                _zz_dequant_fp16_3_1;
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
  reg        [9:0]    _zz_dequant_fp16_3_2;
  wire                when_Fp16Ops_l128_3;
  wire                when_Fp16Ops_l130_3;
  wire                when_Fp16Ops_l78_3;
  wire                when_Fp16Ops_l80_3;
  wire                when_Fp16Ops_l82_3;
  reg        [15:0]   _zz_when_Fp16Ops_l76_20;
  wire                _zz_when_Fp16Ops_l76_21;
  wire       [31:0]   _zz_when_MacArrayV2_l224_12;
  wire                when_MacArrayV2_l203_4;
  wire       [15:0]   _zz_when_MacArrayV2_l157_32;
  wire                _zz_when_MacArrayV2_l230_24;
  wire       [15:0]   _zz_when_MacArrayV2_l157_33;
  wire       [7:0]    _zz_when_MacArrayV2_l157_34;
  wire                _zz_when_MacArrayV2_l157_35;
  wire       [7:0]    _zz_when_MacArrayV2_l157_36;
  wire       [3:0]    _zz_when_MacArrayV2_l157_37;
  wire                _zz_when_MacArrayV2_l157_38;
  wire       [3:0]    _zz_when_MacArrayV2_l157_39;
  reg        [2:0]    _zz_when_MacArrayV2_l230_25;
  wire                when_MacArrayV2_l157_4;
  wire                when_MacArrayV2_l159_4;
  wire                when_MacArrayV2_l161_4;
  wire                when_MacArrayV2_l163_4;
  wire       [3:0]    _zz_when_MacArrayV2_l230_26;
  wire       [4:0]    _zz_when_MacArrayV2_l230_27;
  wire       [5:0]    _zz_when_MacArrayV2_l230_28;
  wire       [31:0]   _zz_when_MacArrayV2_l224_13;
  wire       [10:0]   _zz_when_MacArrayV2_l224_14;
  wire                when_MacArrayV2_l224_4;
  wire       [6:0]    _zz_when_MacArrayV2_l230_29;
  reg        [9:0]    _zz_when_Fp16Ops_l76_22;
  wire                when_MacArrayV2_l230_4;
  wire                when_MacArrayV2_l233_4;
  wire       [15:0]   _zz_when_Fp16Ops_l76_23;
  wire       [15:0]   _zz_when_Fp16Ops_l76_24;
  reg        [15:0]   _zz_dequant_fp16_4;
  wire                _zz_dequant_fp16_4_1;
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
  reg        [9:0]    _zz_dequant_fp16_4_2;
  wire                when_Fp16Ops_l128_4;
  wire                when_Fp16Ops_l130_4;
  wire                when_Fp16Ops_l78_4;
  wire                when_Fp16Ops_l80_4;
  wire                when_Fp16Ops_l82_4;
  reg        [15:0]   _zz_when_Fp16Ops_l76_25;
  wire                _zz_when_Fp16Ops_l76_26;
  wire       [31:0]   _zz_when_MacArrayV2_l224_15;
  wire                when_MacArrayV2_l203_5;
  wire       [15:0]   _zz_when_MacArrayV2_l157_40;
  wire                _zz_when_MacArrayV2_l230_30;
  wire       [15:0]   _zz_when_MacArrayV2_l157_41;
  wire       [7:0]    _zz_when_MacArrayV2_l157_42;
  wire                _zz_when_MacArrayV2_l157_43;
  wire       [7:0]    _zz_when_MacArrayV2_l157_44;
  wire       [3:0]    _zz_when_MacArrayV2_l157_45;
  wire                _zz_when_MacArrayV2_l157_46;
  wire       [3:0]    _zz_when_MacArrayV2_l157_47;
  reg        [2:0]    _zz_when_MacArrayV2_l230_31;
  wire                when_MacArrayV2_l157_5;
  wire                when_MacArrayV2_l159_5;
  wire                when_MacArrayV2_l161_5;
  wire                when_MacArrayV2_l163_5;
  wire       [3:0]    _zz_when_MacArrayV2_l230_32;
  wire       [4:0]    _zz_when_MacArrayV2_l230_33;
  wire       [5:0]    _zz_when_MacArrayV2_l230_34;
  wire       [31:0]   _zz_when_MacArrayV2_l224_16;
  wire       [10:0]   _zz_when_MacArrayV2_l224_17;
  wire                when_MacArrayV2_l224_5;
  wire       [6:0]    _zz_when_MacArrayV2_l230_35;
  reg        [9:0]    _zz_when_Fp16Ops_l76_27;
  wire                when_MacArrayV2_l230_5;
  wire                when_MacArrayV2_l233_5;
  wire       [15:0]   _zz_when_Fp16Ops_l76_28;
  wire       [15:0]   _zz_when_Fp16Ops_l76_29;
  reg        [15:0]   _zz_dequant_fp16_5;
  wire                _zz_dequant_fp16_5_1;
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
  reg        [9:0]    _zz_dequant_fp16_5_2;
  wire                when_Fp16Ops_l128_5;
  wire                when_Fp16Ops_l130_5;
  wire                when_Fp16Ops_l78_5;
  wire                when_Fp16Ops_l80_5;
  wire                when_Fp16Ops_l82_5;
  reg        [15:0]   _zz_when_Fp16Ops_l76_30;
  wire                _zz_when_Fp16Ops_l76_31;
  wire       [31:0]   _zz_when_MacArrayV2_l224_18;
  wire                when_MacArrayV2_l203_6;
  wire       [15:0]   _zz_when_MacArrayV2_l157_48;
  wire                _zz_when_MacArrayV2_l230_36;
  wire       [15:0]   _zz_when_MacArrayV2_l157_49;
  wire       [7:0]    _zz_when_MacArrayV2_l157_50;
  wire                _zz_when_MacArrayV2_l157_51;
  wire       [7:0]    _zz_when_MacArrayV2_l157_52;
  wire       [3:0]    _zz_when_MacArrayV2_l157_53;
  wire                _zz_when_MacArrayV2_l157_54;
  wire       [3:0]    _zz_when_MacArrayV2_l157_55;
  reg        [2:0]    _zz_when_MacArrayV2_l230_37;
  wire                when_MacArrayV2_l157_6;
  wire                when_MacArrayV2_l159_6;
  wire                when_MacArrayV2_l161_6;
  wire                when_MacArrayV2_l163_6;
  wire       [3:0]    _zz_when_MacArrayV2_l230_38;
  wire       [4:0]    _zz_when_MacArrayV2_l230_39;
  wire       [5:0]    _zz_when_MacArrayV2_l230_40;
  wire       [31:0]   _zz_when_MacArrayV2_l224_19;
  wire       [10:0]   _zz_when_MacArrayV2_l224_20;
  wire                when_MacArrayV2_l224_6;
  wire       [6:0]    _zz_when_MacArrayV2_l230_41;
  reg        [9:0]    _zz_when_Fp16Ops_l76_32;
  wire                when_MacArrayV2_l230_6;
  wire                when_MacArrayV2_l233_6;
  wire       [15:0]   _zz_when_Fp16Ops_l76_33;
  wire       [15:0]   _zz_when_Fp16Ops_l76_34;
  reg        [15:0]   _zz_dequant_fp16_6;
  wire                _zz_dequant_fp16_6_1;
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
  reg        [9:0]    _zz_dequant_fp16_6_2;
  wire                when_Fp16Ops_l128_6;
  wire                when_Fp16Ops_l130_6;
  wire                when_Fp16Ops_l78_6;
  wire                when_Fp16Ops_l80_6;
  wire                when_Fp16Ops_l82_6;
  reg        [15:0]   _zz_when_Fp16Ops_l76_35;
  wire                _zz_when_Fp16Ops_l76_36;
  wire       [31:0]   _zz_when_MacArrayV2_l224_21;
  wire                when_MacArrayV2_l203_7;
  wire       [15:0]   _zz_when_MacArrayV2_l157_56;
  wire                _zz_when_MacArrayV2_l230_42;
  wire       [15:0]   _zz_when_MacArrayV2_l157_57;
  wire       [7:0]    _zz_when_MacArrayV2_l157_58;
  wire                _zz_when_MacArrayV2_l157_59;
  wire       [7:0]    _zz_when_MacArrayV2_l157_60;
  wire       [3:0]    _zz_when_MacArrayV2_l157_61;
  wire                _zz_when_MacArrayV2_l157_62;
  wire       [3:0]    _zz_when_MacArrayV2_l157_63;
  reg        [2:0]    _zz_when_MacArrayV2_l230_43;
  wire                when_MacArrayV2_l157_7;
  wire                when_MacArrayV2_l159_7;
  wire                when_MacArrayV2_l161_7;
  wire                when_MacArrayV2_l163_7;
  wire       [3:0]    _zz_when_MacArrayV2_l230_44;
  wire       [4:0]    _zz_when_MacArrayV2_l230_45;
  wire       [5:0]    _zz_when_MacArrayV2_l230_46;
  wire       [31:0]   _zz_when_MacArrayV2_l224_22;
  wire       [10:0]   _zz_when_MacArrayV2_l224_23;
  wire                when_MacArrayV2_l224_7;
  wire       [6:0]    _zz_when_MacArrayV2_l230_47;
  reg        [9:0]    _zz_when_Fp16Ops_l76_37;
  wire                when_MacArrayV2_l230_7;
  wire                when_MacArrayV2_l233_7;
  wire       [15:0]   _zz_when_Fp16Ops_l76_38;
  wire       [15:0]   _zz_when_Fp16Ops_l76_39;
  reg        [15:0]   _zz_dequant_fp16_7;
  wire                _zz_dequant_fp16_7_1;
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
  reg        [9:0]    _zz_dequant_fp16_7_2;
  wire                when_Fp16Ops_l128_7;
  wire                when_Fp16Ops_l130_7;
  wire                when_Fp16Ops_l78_7;
  wire                when_Fp16Ops_l80_7;
  wire                when_Fp16Ops_l82_7;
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
  wire                when_MacArrayV2_l276;
  wire                when_MacArrayV2_l294;
  wire       [7:0]    _zz_1;
  wire                _zz_2;
  wire                _zz_3;
  wire                _zz_4;
  wire                _zz_5;
  wire                _zz_6;
  wire                _zz_7;
  wire                _zz_8;
  wire                _zz_9;
  wire       [15:0]   _zz_pe_weight_fp_0_0;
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
  wire                when_MacArrayV2_l294_1;
  wire       [15:0]   _zz_pe_weight_fp_0_1;
  wire       [7:0]    _zz_pe_weight_int_0_1;
  wire                when_MacArrayV2_l294_2;
  wire       [15:0]   _zz_pe_weight_fp_0_2;
  wire       [7:0]    _zz_pe_weight_int_0_2;
  wire                when_MacArrayV2_l294_3;
  wire       [15:0]   _zz_pe_weight_fp_0_3;
  wire       [7:0]    _zz_pe_weight_int_0_3;
  wire                when_MacArrayV2_l294_4;
  wire       [15:0]   _zz_pe_weight_fp_0_4;
  wire       [7:0]    _zz_pe_weight_int_0_4;
  wire                when_MacArrayV2_l294_5;
  wire       [15:0]   _zz_pe_weight_fp_0_5;
  wire       [7:0]    _zz_pe_weight_int_0_5;
  wire                when_MacArrayV2_l294_6;
  wire       [15:0]   _zz_pe_weight_fp_0_6;
  wire       [7:0]    _zz_pe_weight_int_0_6;
  wire                when_MacArrayV2_l294_7;
  wire       [15:0]   _zz_pe_weight_fp_0_7;
  wire       [7:0]    _zz_pe_weight_int_0_7;
  wire                when_MacArrayV2_l303;
  wire                when_MacArrayV2_l316;
  wire       [15:0]   _zz_when_Fp16Ops_l76_40;
  wire       [15:0]   _zz_when_Fp16Ops_l76_41;
  wire       [15:0]   _zz_when_Fp16Ops_l76_42;
  reg        [15:0]   _zz_when_Fp16Ops_l186;
  wire                _zz_when_Fp16Ops_l186_1;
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
  reg        [9:0]    _zz_when_Fp16Ops_l186_2;
  wire                when_Fp16Ops_l128_8;
  wire                when_Fp16Ops_l130_8;
  wire                when_Fp16Ops_l78_8;
  wire                when_Fp16Ops_l80_8;
  wire                when_Fp16Ops_l82_8;
  wire       [15:0]   _zz_when_Fp16Ops_l184;
  wire       [15:0]   _zz_when_Fp16Ops_l186_3;
  reg        [15:0]   _zz_accum_fp_0;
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
  reg        [9:0]    _zz_accum_fp_0_1;
  wire                when_Fp16Ops_l304;
  wire                when_Fp16Ops_l306;
  wire                when_Fp16Ops_l172;
  wire                when_Fp16Ops_l182;
  wire                when_MacArrayV2_l316_1;
  wire       [15:0]   _zz_when_Fp16Ops_l76_43;
  wire       [15:0]   _zz_when_Fp16Ops_l76_44;
  wire       [15:0]   _zz_when_Fp16Ops_l76_45;
  reg        [15:0]   _zz_when_Fp16Ops_l186_4;
  wire                _zz_when_Fp16Ops_l186_5;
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
  reg        [9:0]    _zz_when_Fp16Ops_l186_6;
  wire                when_Fp16Ops_l128_9;
  wire                when_Fp16Ops_l130_9;
  wire                when_Fp16Ops_l78_9;
  wire                when_Fp16Ops_l80_9;
  wire                when_Fp16Ops_l82_9;
  wire       [15:0]   _zz_when_Fp16Ops_l184_1;
  wire       [15:0]   _zz_when_Fp16Ops_l186_7;
  reg        [15:0]   _zz_accum_fp_1;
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
  reg        [9:0]    _zz_accum_fp_1_1;
  wire                when_Fp16Ops_l304_1;
  wire                when_Fp16Ops_l306_1;
  wire                when_Fp16Ops_l172_1;
  wire                when_Fp16Ops_l182_1;
  wire                when_MacArrayV2_l316_2;
  wire       [15:0]   _zz_when_Fp16Ops_l76_46;
  wire       [15:0]   _zz_when_Fp16Ops_l76_47;
  wire       [15:0]   _zz_when_Fp16Ops_l76_48;
  reg        [15:0]   _zz_when_Fp16Ops_l186_8;
  wire                _zz_when_Fp16Ops_l186_9;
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
  reg        [9:0]    _zz_when_Fp16Ops_l186_10;
  wire                when_Fp16Ops_l128_10;
  wire                when_Fp16Ops_l130_10;
  wire                when_Fp16Ops_l78_10;
  wire                when_Fp16Ops_l80_10;
  wire                when_Fp16Ops_l82_10;
  wire       [15:0]   _zz_when_Fp16Ops_l184_2;
  wire       [15:0]   _zz_when_Fp16Ops_l186_11;
  reg        [15:0]   _zz_accum_fp_2;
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
  reg        [9:0]    _zz_accum_fp_2_1;
  wire                when_Fp16Ops_l304_2;
  wire                when_Fp16Ops_l306_2;
  wire                when_Fp16Ops_l172_2;
  wire                when_Fp16Ops_l182_2;
  wire                when_MacArrayV2_l316_3;
  wire       [15:0]   _zz_when_Fp16Ops_l76_49;
  wire       [15:0]   _zz_when_Fp16Ops_l76_50;
  wire       [15:0]   _zz_when_Fp16Ops_l76_51;
  reg        [15:0]   _zz_when_Fp16Ops_l186_12;
  wire                _zz_when_Fp16Ops_l186_13;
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
  reg        [9:0]    _zz_when_Fp16Ops_l186_14;
  wire                when_Fp16Ops_l128_11;
  wire                when_Fp16Ops_l130_11;
  wire                when_Fp16Ops_l78_11;
  wire                when_Fp16Ops_l80_11;
  wire                when_Fp16Ops_l82_11;
  wire       [15:0]   _zz_when_Fp16Ops_l184_3;
  wire       [15:0]   _zz_when_Fp16Ops_l186_15;
  reg        [15:0]   _zz_accum_fp_3;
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
  reg        [9:0]    _zz_accum_fp_3_1;
  wire                when_Fp16Ops_l304_3;
  wire                when_Fp16Ops_l306_3;
  wire                when_Fp16Ops_l172_3;
  wire                when_Fp16Ops_l182_3;
  wire                when_MacArrayV2_l316_4;
  wire       [15:0]   _zz_when_Fp16Ops_l76_52;
  wire       [15:0]   _zz_when_Fp16Ops_l76_53;
  wire       [15:0]   _zz_when_Fp16Ops_l76_54;
  reg        [15:0]   _zz_when_Fp16Ops_l186_16;
  wire                _zz_when_Fp16Ops_l186_17;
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
  reg        [9:0]    _zz_when_Fp16Ops_l186_18;
  wire                when_Fp16Ops_l128_12;
  wire                when_Fp16Ops_l130_12;
  wire                when_Fp16Ops_l78_12;
  wire                when_Fp16Ops_l80_12;
  wire                when_Fp16Ops_l82_12;
  wire       [15:0]   _zz_when_Fp16Ops_l184_4;
  wire       [15:0]   _zz_when_Fp16Ops_l186_19;
  reg        [15:0]   _zz_accum_fp_4;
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
  reg        [9:0]    _zz_accum_fp_4_1;
  wire                when_Fp16Ops_l304_4;
  wire                when_Fp16Ops_l306_4;
  wire                when_Fp16Ops_l172_4;
  wire                when_Fp16Ops_l182_4;
  wire                when_MacArrayV2_l316_5;
  wire       [15:0]   _zz_when_Fp16Ops_l76_55;
  wire       [15:0]   _zz_when_Fp16Ops_l76_56;
  wire       [15:0]   _zz_when_Fp16Ops_l76_57;
  reg        [15:0]   _zz_when_Fp16Ops_l186_20;
  wire                _zz_when_Fp16Ops_l186_21;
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
  reg        [9:0]    _zz_when_Fp16Ops_l186_22;
  wire                when_Fp16Ops_l128_13;
  wire                when_Fp16Ops_l130_13;
  wire                when_Fp16Ops_l78_13;
  wire                when_Fp16Ops_l80_13;
  wire                when_Fp16Ops_l82_13;
  wire       [15:0]   _zz_when_Fp16Ops_l184_5;
  wire       [15:0]   _zz_when_Fp16Ops_l186_23;
  reg        [15:0]   _zz_accum_fp_5;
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
  reg        [9:0]    _zz_accum_fp_5_1;
  wire                when_Fp16Ops_l304_5;
  wire                when_Fp16Ops_l306_5;
  wire                when_Fp16Ops_l172_5;
  wire                when_Fp16Ops_l182_5;
  wire                when_MacArrayV2_l316_6;
  wire       [15:0]   _zz_when_Fp16Ops_l76_58;
  wire       [15:0]   _zz_when_Fp16Ops_l76_59;
  wire       [15:0]   _zz_when_Fp16Ops_l76_60;
  reg        [15:0]   _zz_when_Fp16Ops_l186_24;
  wire                _zz_when_Fp16Ops_l186_25;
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
  reg        [9:0]    _zz_when_Fp16Ops_l186_26;
  wire                when_Fp16Ops_l128_14;
  wire                when_Fp16Ops_l130_14;
  wire                when_Fp16Ops_l78_14;
  wire                when_Fp16Ops_l80_14;
  wire                when_Fp16Ops_l82_14;
  wire       [15:0]   _zz_when_Fp16Ops_l184_6;
  wire       [15:0]   _zz_when_Fp16Ops_l186_27;
  reg        [15:0]   _zz_accum_fp_6;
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
  reg        [9:0]    _zz_accum_fp_6_1;
  wire                when_Fp16Ops_l304_6;
  wire                when_Fp16Ops_l306_6;
  wire                when_Fp16Ops_l172_6;
  wire                when_Fp16Ops_l182_6;
  wire                when_MacArrayV2_l316_7;
  wire       [15:0]   _zz_when_Fp16Ops_l76_61;
  wire       [15:0]   _zz_when_Fp16Ops_l76_62;
  wire       [15:0]   _zz_when_Fp16Ops_l76_63;
  reg        [15:0]   _zz_when_Fp16Ops_l186_28;
  wire                _zz_when_Fp16Ops_l186_29;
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
  reg        [9:0]    _zz_when_Fp16Ops_l186_30;
  wire                when_Fp16Ops_l128_15;
  wire                when_Fp16Ops_l130_15;
  wire                when_Fp16Ops_l78_15;
  wire                when_Fp16Ops_l80_15;
  wire                when_Fp16Ops_l82_15;
  wire       [15:0]   _zz_when_Fp16Ops_l184_7;
  wire       [15:0]   _zz_when_Fp16Ops_l186_31;
  reg        [15:0]   _zz_accum_fp_7;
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
  reg        [9:0]    _zz_accum_fp_7_1;
  wire                when_Fp16Ops_l304_7;
  wire                when_Fp16Ops_l306_7;
  wire                when_Fp16Ops_l172_7;
  wire                when_Fp16Ops_l182_7;
  wire                when_MacArrayV2_l328;
  wire                when_MacArrayV2_l331;
  wire                when_MacArrayV2_l359;
  wire                when_MacArrayV2_l359_1;
  wire                when_MacArrayV2_l359_2;
  wire                when_MacArrayV2_l359_3;
  wire                when_MacArrayV2_l359_4;
  wire                when_MacArrayV2_l359_5;
  wire                when_MacArrayV2_l359_6;
  wire                when_MacArrayV2_l359_7;
  wire                when_MacArrayV2_l366;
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
  assign _zz__zz_when_MacArrayV2_l224 = (- accum_int_0);
  assign _zz__zz_when_MacArrayV2_l230_2 = (4'b0100 + _zz__zz_when_MacArrayV2_l230_2_1);
  assign _zz__zz_when_MacArrayV2_l230_2_1 = {1'd0, _zz_when_MacArrayV2_l230_1};
  assign _zz__zz_when_MacArrayV2_l230_2_2 = {1'd0, _zz_when_MacArrayV2_l230_1};
  assign _zz__zz_when_MacArrayV2_l230_3 = (5'h08 + _zz__zz_when_MacArrayV2_l230_3_1);
  assign _zz__zz_when_MacArrayV2_l230_3_1 = {1'd0, _zz_when_MacArrayV2_l230_2};
  assign _zz__zz_when_MacArrayV2_l230_3_2 = {1'd0, _zz_when_MacArrayV2_l230_2};
  assign _zz__zz_when_MacArrayV2_l230_4 = (6'h10 + _zz__zz_when_MacArrayV2_l230_4_1);
  assign _zz__zz_when_MacArrayV2_l230_4_1 = {1'd0, _zz_when_MacArrayV2_l230_3};
  assign _zz__zz_when_MacArrayV2_l230_4_2 = {1'd0, _zz_when_MacArrayV2_l230_3};
  assign _zz__zz_when_MacArrayV2_l224_2_1 = _zz_when_MacArrayV2_l224_1[30 : 21];
  assign _zz__zz_when_MacArrayV2_l224_2 = {1'd0, _zz__zz_when_MacArrayV2_l224_2_1};
  assign _zz__zz_when_MacArrayV2_l224_2_3 = _zz_when_MacArrayV2_l224_1[20];
  assign _zz__zz_when_MacArrayV2_l224_2_2 = {10'd0, _zz__zz_when_MacArrayV2_l224_2_3};
  assign _zz__zz_when_MacArrayV2_l230_5 = (7'h2e - _zz__zz_when_MacArrayV2_l230_5_1);
  assign _zz__zz_when_MacArrayV2_l230_5_1 = {1'd0, _zz_when_MacArrayV2_l230_4};
  assign _zz__zz_when_MacArrayV2_l230_5_3 = when_MacArrayV2_l224;
  assign _zz__zz_when_MacArrayV2_l230_5_2 = {6'd0, _zz__zz_when_MacArrayV2_l230_5_3};
  assign _zz__zz_when_Fp16Ops_l121_2 = {1'd0, _zz_when_Fp16Ops_l121};
  assign _zz__zz_when_Fp16Ops_l121_2_2 = _zz_when_Fp16Ops_l121_1;
  assign _zz__zz_when_Fp16Ops_l121_2_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_2_2};
  assign _zz__zz_when_Fp16Ops_l128 = ($signed(_zz__zz_when_Fp16Ops_l128_1) + $signed(_zz__zz_when_Fp16Ops_l128_9));
  assign _zz__zz_when_Fp16Ops_l128_1 = ($signed(_zz__zz_when_Fp16Ops_l128_2) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_2 = ($signed(_zz__zz_when_Fp16Ops_l128_3) + $signed(_zz__zz_when_Fp16Ops_l128_6));
  assign _zz__zz_when_Fp16Ops_l128_3 = _zz__zz_when_Fp16Ops_l128_4;
  assign _zz__zz_when_Fp16Ops_l128_5 = _zz_when_Fp16Ops_l76_3[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_4 = {3'd0, _zz__zz_when_Fp16Ops_l128_5};
  assign _zz__zz_when_Fp16Ops_l128_6 = _zz__zz_when_Fp16Ops_l128_7;
  assign _zz__zz_when_Fp16Ops_l128_8 = _zz_when_Fp16Ops_l76_4[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_7 = {3'd0, _zz__zz_when_Fp16Ops_l128_8};
  assign _zz__zz_when_Fp16Ops_l128_9 = _zz__zz_when_Fp16Ops_l128_10;
  assign _zz__zz_when_Fp16Ops_l128_11 = when_Fp16Ops_l108;
  assign _zz__zz_when_Fp16Ops_l128_10 = {7'd0, _zz__zz_when_Fp16Ops_l128_11};
  assign _zz__zz_when_Fp16Ops_l128_12 = _zz__zz_when_Fp16Ops_l128_13;
  assign _zz__zz_when_Fp16Ops_l128_14 = when_Fp16Ops_l121;
  assign _zz__zz_when_Fp16Ops_l128_13 = {7'd0, _zz__zz_when_Fp16Ops_l128_14};
  assign _zz__zz_dequant_fp16_0 = _zz_when_Fp16Ops_l128[4 : 0];
  assign _zz__zz_when_MacArrayV2_l224_3 = (- accum_int_1);
  assign _zz__zz_when_MacArrayV2_l230_8 = (4'b0100 + _zz__zz_when_MacArrayV2_l230_8_1);
  assign _zz__zz_when_MacArrayV2_l230_8_1 = {1'd0, _zz_when_MacArrayV2_l230_7};
  assign _zz__zz_when_MacArrayV2_l230_8_2 = {1'd0, _zz_when_MacArrayV2_l230_7};
  assign _zz__zz_when_MacArrayV2_l230_9 = (5'h08 + _zz__zz_when_MacArrayV2_l230_9_1);
  assign _zz__zz_when_MacArrayV2_l230_9_1 = {1'd0, _zz_when_MacArrayV2_l230_8};
  assign _zz__zz_when_MacArrayV2_l230_9_2 = {1'd0, _zz_when_MacArrayV2_l230_8};
  assign _zz__zz_when_MacArrayV2_l230_10 = (6'h10 + _zz__zz_when_MacArrayV2_l230_10_1);
  assign _zz__zz_when_MacArrayV2_l230_10_1 = {1'd0, _zz_when_MacArrayV2_l230_9};
  assign _zz__zz_when_MacArrayV2_l230_10_2 = {1'd0, _zz_when_MacArrayV2_l230_9};
  assign _zz__zz_when_MacArrayV2_l224_5_1 = _zz_when_MacArrayV2_l224_4[30 : 21];
  assign _zz__zz_when_MacArrayV2_l224_5 = {1'd0, _zz__zz_when_MacArrayV2_l224_5_1};
  assign _zz__zz_when_MacArrayV2_l224_5_3 = _zz_when_MacArrayV2_l224_4[20];
  assign _zz__zz_when_MacArrayV2_l224_5_2 = {10'd0, _zz__zz_when_MacArrayV2_l224_5_3};
  assign _zz__zz_when_MacArrayV2_l230_11 = (7'h2e - _zz__zz_when_MacArrayV2_l230_11_1);
  assign _zz__zz_when_MacArrayV2_l230_11_1 = {1'd0, _zz_when_MacArrayV2_l230_10};
  assign _zz__zz_when_MacArrayV2_l230_11_3 = when_MacArrayV2_l224_1;
  assign _zz__zz_when_MacArrayV2_l230_11_2 = {6'd0, _zz__zz_when_MacArrayV2_l230_11_3};
  assign _zz__zz_when_Fp16Ops_l121_5 = {1'd0, _zz_when_Fp16Ops_l121_3};
  assign _zz__zz_when_Fp16Ops_l121_5_2 = _zz_when_Fp16Ops_l121_4;
  assign _zz__zz_when_Fp16Ops_l121_5_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_5_2};
  assign _zz__zz_when_Fp16Ops_l128_1_1 = ($signed(_zz__zz_when_Fp16Ops_l128_1_2) + $signed(_zz__zz_when_Fp16Ops_l128_1_10));
  assign _zz__zz_when_Fp16Ops_l128_1_2 = ($signed(_zz__zz_when_Fp16Ops_l128_1_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_1_3 = ($signed(_zz__zz_when_Fp16Ops_l128_1_4) + $signed(_zz__zz_when_Fp16Ops_l128_1_7));
  assign _zz__zz_when_Fp16Ops_l128_1_4 = _zz__zz_when_Fp16Ops_l128_1_5;
  assign _zz__zz_when_Fp16Ops_l128_1_6 = _zz_when_Fp16Ops_l76_8[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_1_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_1_6};
  assign _zz__zz_when_Fp16Ops_l128_1_7 = _zz__zz_when_Fp16Ops_l128_1_8;
  assign _zz__zz_when_Fp16Ops_l128_1_9 = _zz_when_Fp16Ops_l76_9[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_1_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_1_9};
  assign _zz__zz_when_Fp16Ops_l128_1_10 = _zz__zz_when_Fp16Ops_l128_1_11;
  assign _zz__zz_when_Fp16Ops_l128_1_12 = when_Fp16Ops_l108_1;
  assign _zz__zz_when_Fp16Ops_l128_1_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_1_12};
  assign _zz__zz_when_Fp16Ops_l128_1_13 = _zz__zz_when_Fp16Ops_l128_1_14;
  assign _zz__zz_when_Fp16Ops_l128_1_15 = when_Fp16Ops_l121_1;
  assign _zz__zz_when_Fp16Ops_l128_1_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_1_15};
  assign _zz__zz_dequant_fp16_1 = _zz_when_Fp16Ops_l128_1[4 : 0];
  assign _zz__zz_when_MacArrayV2_l224_6 = (- accum_int_2);
  assign _zz__zz_when_MacArrayV2_l230_14 = (4'b0100 + _zz__zz_when_MacArrayV2_l230_14_1);
  assign _zz__zz_when_MacArrayV2_l230_14_1 = {1'd0, _zz_when_MacArrayV2_l230_13};
  assign _zz__zz_when_MacArrayV2_l230_14_2 = {1'd0, _zz_when_MacArrayV2_l230_13};
  assign _zz__zz_when_MacArrayV2_l230_15 = (5'h08 + _zz__zz_when_MacArrayV2_l230_15_1);
  assign _zz__zz_when_MacArrayV2_l230_15_1 = {1'd0, _zz_when_MacArrayV2_l230_14};
  assign _zz__zz_when_MacArrayV2_l230_15_2 = {1'd0, _zz_when_MacArrayV2_l230_14};
  assign _zz__zz_when_MacArrayV2_l230_16 = (6'h10 + _zz__zz_when_MacArrayV2_l230_16_1);
  assign _zz__zz_when_MacArrayV2_l230_16_1 = {1'd0, _zz_when_MacArrayV2_l230_15};
  assign _zz__zz_when_MacArrayV2_l230_16_2 = {1'd0, _zz_when_MacArrayV2_l230_15};
  assign _zz__zz_when_MacArrayV2_l224_8_1 = _zz_when_MacArrayV2_l224_7[30 : 21];
  assign _zz__zz_when_MacArrayV2_l224_8 = {1'd0, _zz__zz_when_MacArrayV2_l224_8_1};
  assign _zz__zz_when_MacArrayV2_l224_8_3 = _zz_when_MacArrayV2_l224_7[20];
  assign _zz__zz_when_MacArrayV2_l224_8_2 = {10'd0, _zz__zz_when_MacArrayV2_l224_8_3};
  assign _zz__zz_when_MacArrayV2_l230_17 = (7'h2e - _zz__zz_when_MacArrayV2_l230_17_1);
  assign _zz__zz_when_MacArrayV2_l230_17_1 = {1'd0, _zz_when_MacArrayV2_l230_16};
  assign _zz__zz_when_MacArrayV2_l230_17_3 = when_MacArrayV2_l224_2;
  assign _zz__zz_when_MacArrayV2_l230_17_2 = {6'd0, _zz__zz_when_MacArrayV2_l230_17_3};
  assign _zz__zz_when_Fp16Ops_l121_8 = {1'd0, _zz_when_Fp16Ops_l121_6};
  assign _zz__zz_when_Fp16Ops_l121_8_2 = _zz_when_Fp16Ops_l121_7;
  assign _zz__zz_when_Fp16Ops_l121_8_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_8_2};
  assign _zz__zz_when_Fp16Ops_l128_2_1 = ($signed(_zz__zz_when_Fp16Ops_l128_2_2) + $signed(_zz__zz_when_Fp16Ops_l128_2_10));
  assign _zz__zz_when_Fp16Ops_l128_2_2 = ($signed(_zz__zz_when_Fp16Ops_l128_2_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_2_3 = ($signed(_zz__zz_when_Fp16Ops_l128_2_4) + $signed(_zz__zz_when_Fp16Ops_l128_2_7));
  assign _zz__zz_when_Fp16Ops_l128_2_4 = _zz__zz_when_Fp16Ops_l128_2_5;
  assign _zz__zz_when_Fp16Ops_l128_2_6 = _zz_when_Fp16Ops_l76_13[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_2_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_2_6};
  assign _zz__zz_when_Fp16Ops_l128_2_7 = _zz__zz_when_Fp16Ops_l128_2_8;
  assign _zz__zz_when_Fp16Ops_l128_2_9 = _zz_when_Fp16Ops_l76_14[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_2_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_2_9};
  assign _zz__zz_when_Fp16Ops_l128_2_10 = _zz__zz_when_Fp16Ops_l128_2_11;
  assign _zz__zz_when_Fp16Ops_l128_2_12 = when_Fp16Ops_l108_2;
  assign _zz__zz_when_Fp16Ops_l128_2_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_2_12};
  assign _zz__zz_when_Fp16Ops_l128_2_13 = _zz__zz_when_Fp16Ops_l128_2_14;
  assign _zz__zz_when_Fp16Ops_l128_2_15 = when_Fp16Ops_l121_2;
  assign _zz__zz_when_Fp16Ops_l128_2_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_2_15};
  assign _zz__zz_dequant_fp16_2 = _zz_when_Fp16Ops_l128_2[4 : 0];
  assign _zz__zz_when_MacArrayV2_l224_9 = (- accum_int_3);
  assign _zz__zz_when_MacArrayV2_l230_20 = (4'b0100 + _zz__zz_when_MacArrayV2_l230_20_1);
  assign _zz__zz_when_MacArrayV2_l230_20_1 = {1'd0, _zz_when_MacArrayV2_l230_19};
  assign _zz__zz_when_MacArrayV2_l230_20_2 = {1'd0, _zz_when_MacArrayV2_l230_19};
  assign _zz__zz_when_MacArrayV2_l230_21 = (5'h08 + _zz__zz_when_MacArrayV2_l230_21_1);
  assign _zz__zz_when_MacArrayV2_l230_21_1 = {1'd0, _zz_when_MacArrayV2_l230_20};
  assign _zz__zz_when_MacArrayV2_l230_21_2 = {1'd0, _zz_when_MacArrayV2_l230_20};
  assign _zz__zz_when_MacArrayV2_l230_22 = (6'h10 + _zz__zz_when_MacArrayV2_l230_22_1);
  assign _zz__zz_when_MacArrayV2_l230_22_1 = {1'd0, _zz_when_MacArrayV2_l230_21};
  assign _zz__zz_when_MacArrayV2_l230_22_2 = {1'd0, _zz_when_MacArrayV2_l230_21};
  assign _zz__zz_when_MacArrayV2_l224_11_1 = _zz_when_MacArrayV2_l224_10[30 : 21];
  assign _zz__zz_when_MacArrayV2_l224_11 = {1'd0, _zz__zz_when_MacArrayV2_l224_11_1};
  assign _zz__zz_when_MacArrayV2_l224_11_3 = _zz_when_MacArrayV2_l224_10[20];
  assign _zz__zz_when_MacArrayV2_l224_11_2 = {10'd0, _zz__zz_when_MacArrayV2_l224_11_3};
  assign _zz__zz_when_MacArrayV2_l230_23 = (7'h2e - _zz__zz_when_MacArrayV2_l230_23_1);
  assign _zz__zz_when_MacArrayV2_l230_23_1 = {1'd0, _zz_when_MacArrayV2_l230_22};
  assign _zz__zz_when_MacArrayV2_l230_23_3 = when_MacArrayV2_l224_3;
  assign _zz__zz_when_MacArrayV2_l230_23_2 = {6'd0, _zz__zz_when_MacArrayV2_l230_23_3};
  assign _zz__zz_when_Fp16Ops_l121_11 = {1'd0, _zz_when_Fp16Ops_l121_9};
  assign _zz__zz_when_Fp16Ops_l121_11_2 = _zz_when_Fp16Ops_l121_10;
  assign _zz__zz_when_Fp16Ops_l121_11_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_11_2};
  assign _zz__zz_when_Fp16Ops_l128_3_1 = ($signed(_zz__zz_when_Fp16Ops_l128_3_2) + $signed(_zz__zz_when_Fp16Ops_l128_3_10));
  assign _zz__zz_when_Fp16Ops_l128_3_2 = ($signed(_zz__zz_when_Fp16Ops_l128_3_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_3_3 = ($signed(_zz__zz_when_Fp16Ops_l128_3_4) + $signed(_zz__zz_when_Fp16Ops_l128_3_7));
  assign _zz__zz_when_Fp16Ops_l128_3_4 = _zz__zz_when_Fp16Ops_l128_3_5;
  assign _zz__zz_when_Fp16Ops_l128_3_6 = _zz_when_Fp16Ops_l76_18[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_3_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_3_6};
  assign _zz__zz_when_Fp16Ops_l128_3_7 = _zz__zz_when_Fp16Ops_l128_3_8;
  assign _zz__zz_when_Fp16Ops_l128_3_9 = _zz_when_Fp16Ops_l76_19[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_3_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_3_9};
  assign _zz__zz_when_Fp16Ops_l128_3_10 = _zz__zz_when_Fp16Ops_l128_3_11;
  assign _zz__zz_when_Fp16Ops_l128_3_12 = when_Fp16Ops_l108_3;
  assign _zz__zz_when_Fp16Ops_l128_3_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_3_12};
  assign _zz__zz_when_Fp16Ops_l128_3_13 = _zz__zz_when_Fp16Ops_l128_3_14;
  assign _zz__zz_when_Fp16Ops_l128_3_15 = when_Fp16Ops_l121_3;
  assign _zz__zz_when_Fp16Ops_l128_3_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_3_15};
  assign _zz__zz_dequant_fp16_3 = _zz_when_Fp16Ops_l128_3[4 : 0];
  assign _zz__zz_when_MacArrayV2_l224_12 = (- accum_int_4);
  assign _zz__zz_when_MacArrayV2_l230_26 = (4'b0100 + _zz__zz_when_MacArrayV2_l230_26_1);
  assign _zz__zz_when_MacArrayV2_l230_26_1 = {1'd0, _zz_when_MacArrayV2_l230_25};
  assign _zz__zz_when_MacArrayV2_l230_26_2 = {1'd0, _zz_when_MacArrayV2_l230_25};
  assign _zz__zz_when_MacArrayV2_l230_27 = (5'h08 + _zz__zz_when_MacArrayV2_l230_27_1);
  assign _zz__zz_when_MacArrayV2_l230_27_1 = {1'd0, _zz_when_MacArrayV2_l230_26};
  assign _zz__zz_when_MacArrayV2_l230_27_2 = {1'd0, _zz_when_MacArrayV2_l230_26};
  assign _zz__zz_when_MacArrayV2_l230_28 = (6'h10 + _zz__zz_when_MacArrayV2_l230_28_1);
  assign _zz__zz_when_MacArrayV2_l230_28_1 = {1'd0, _zz_when_MacArrayV2_l230_27};
  assign _zz__zz_when_MacArrayV2_l230_28_2 = {1'd0, _zz_when_MacArrayV2_l230_27};
  assign _zz__zz_when_MacArrayV2_l224_14_1 = _zz_when_MacArrayV2_l224_13[30 : 21];
  assign _zz__zz_when_MacArrayV2_l224_14 = {1'd0, _zz__zz_when_MacArrayV2_l224_14_1};
  assign _zz__zz_when_MacArrayV2_l224_14_3 = _zz_when_MacArrayV2_l224_13[20];
  assign _zz__zz_when_MacArrayV2_l224_14_2 = {10'd0, _zz__zz_when_MacArrayV2_l224_14_3};
  assign _zz__zz_when_MacArrayV2_l230_29 = (7'h2e - _zz__zz_when_MacArrayV2_l230_29_1);
  assign _zz__zz_when_MacArrayV2_l230_29_1 = {1'd0, _zz_when_MacArrayV2_l230_28};
  assign _zz__zz_when_MacArrayV2_l230_29_3 = when_MacArrayV2_l224_4;
  assign _zz__zz_when_MacArrayV2_l230_29_2 = {6'd0, _zz__zz_when_MacArrayV2_l230_29_3};
  assign _zz__zz_when_Fp16Ops_l121_14 = {1'd0, _zz_when_Fp16Ops_l121_12};
  assign _zz__zz_when_Fp16Ops_l121_14_2 = _zz_when_Fp16Ops_l121_13;
  assign _zz__zz_when_Fp16Ops_l121_14_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_14_2};
  assign _zz__zz_when_Fp16Ops_l128_4_1 = ($signed(_zz__zz_when_Fp16Ops_l128_4_2) + $signed(_zz__zz_when_Fp16Ops_l128_4_10));
  assign _zz__zz_when_Fp16Ops_l128_4_2 = ($signed(_zz__zz_when_Fp16Ops_l128_4_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_4_3 = ($signed(_zz__zz_when_Fp16Ops_l128_4_4) + $signed(_zz__zz_when_Fp16Ops_l128_4_7));
  assign _zz__zz_when_Fp16Ops_l128_4_4 = _zz__zz_when_Fp16Ops_l128_4_5;
  assign _zz__zz_when_Fp16Ops_l128_4_6 = _zz_when_Fp16Ops_l76_23[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_4_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_4_6};
  assign _zz__zz_when_Fp16Ops_l128_4_7 = _zz__zz_when_Fp16Ops_l128_4_8;
  assign _zz__zz_when_Fp16Ops_l128_4_9 = _zz_when_Fp16Ops_l76_24[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_4_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_4_9};
  assign _zz__zz_when_Fp16Ops_l128_4_10 = _zz__zz_when_Fp16Ops_l128_4_11;
  assign _zz__zz_when_Fp16Ops_l128_4_12 = when_Fp16Ops_l108_4;
  assign _zz__zz_when_Fp16Ops_l128_4_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_4_12};
  assign _zz__zz_when_Fp16Ops_l128_4_13 = _zz__zz_when_Fp16Ops_l128_4_14;
  assign _zz__zz_when_Fp16Ops_l128_4_15 = when_Fp16Ops_l121_4;
  assign _zz__zz_when_Fp16Ops_l128_4_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_4_15};
  assign _zz__zz_dequant_fp16_4 = _zz_when_Fp16Ops_l128_4[4 : 0];
  assign _zz__zz_when_MacArrayV2_l224_15 = (- accum_int_5);
  assign _zz__zz_when_MacArrayV2_l230_32 = (4'b0100 + _zz__zz_when_MacArrayV2_l230_32_1);
  assign _zz__zz_when_MacArrayV2_l230_32_1 = {1'd0, _zz_when_MacArrayV2_l230_31};
  assign _zz__zz_when_MacArrayV2_l230_32_2 = {1'd0, _zz_when_MacArrayV2_l230_31};
  assign _zz__zz_when_MacArrayV2_l230_33 = (5'h08 + _zz__zz_when_MacArrayV2_l230_33_1);
  assign _zz__zz_when_MacArrayV2_l230_33_1 = {1'd0, _zz_when_MacArrayV2_l230_32};
  assign _zz__zz_when_MacArrayV2_l230_33_2 = {1'd0, _zz_when_MacArrayV2_l230_32};
  assign _zz__zz_when_MacArrayV2_l230_34 = (6'h10 + _zz__zz_when_MacArrayV2_l230_34_1);
  assign _zz__zz_when_MacArrayV2_l230_34_1 = {1'd0, _zz_when_MacArrayV2_l230_33};
  assign _zz__zz_when_MacArrayV2_l230_34_2 = {1'd0, _zz_when_MacArrayV2_l230_33};
  assign _zz__zz_when_MacArrayV2_l224_17_1 = _zz_when_MacArrayV2_l224_16[30 : 21];
  assign _zz__zz_when_MacArrayV2_l224_17 = {1'd0, _zz__zz_when_MacArrayV2_l224_17_1};
  assign _zz__zz_when_MacArrayV2_l224_17_3 = _zz_when_MacArrayV2_l224_16[20];
  assign _zz__zz_when_MacArrayV2_l224_17_2 = {10'd0, _zz__zz_when_MacArrayV2_l224_17_3};
  assign _zz__zz_when_MacArrayV2_l230_35 = (7'h2e - _zz__zz_when_MacArrayV2_l230_35_1);
  assign _zz__zz_when_MacArrayV2_l230_35_1 = {1'd0, _zz_when_MacArrayV2_l230_34};
  assign _zz__zz_when_MacArrayV2_l230_35_3 = when_MacArrayV2_l224_5;
  assign _zz__zz_when_MacArrayV2_l230_35_2 = {6'd0, _zz__zz_when_MacArrayV2_l230_35_3};
  assign _zz__zz_when_Fp16Ops_l121_17 = {1'd0, _zz_when_Fp16Ops_l121_15};
  assign _zz__zz_when_Fp16Ops_l121_17_2 = _zz_when_Fp16Ops_l121_16;
  assign _zz__zz_when_Fp16Ops_l121_17_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_17_2};
  assign _zz__zz_when_Fp16Ops_l128_5_1 = ($signed(_zz__zz_when_Fp16Ops_l128_5_2) + $signed(_zz__zz_when_Fp16Ops_l128_5_10));
  assign _zz__zz_when_Fp16Ops_l128_5_2 = ($signed(_zz__zz_when_Fp16Ops_l128_5_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_5_3 = ($signed(_zz__zz_when_Fp16Ops_l128_5_4) + $signed(_zz__zz_when_Fp16Ops_l128_5_7));
  assign _zz__zz_when_Fp16Ops_l128_5_4 = _zz__zz_when_Fp16Ops_l128_5_5;
  assign _zz__zz_when_Fp16Ops_l128_5_6 = _zz_when_Fp16Ops_l76_28[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_5_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_5_6};
  assign _zz__zz_when_Fp16Ops_l128_5_7 = _zz__zz_when_Fp16Ops_l128_5_8;
  assign _zz__zz_when_Fp16Ops_l128_5_9 = _zz_when_Fp16Ops_l76_29[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_5_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_5_9};
  assign _zz__zz_when_Fp16Ops_l128_5_10 = _zz__zz_when_Fp16Ops_l128_5_11;
  assign _zz__zz_when_Fp16Ops_l128_5_12 = when_Fp16Ops_l108_5;
  assign _zz__zz_when_Fp16Ops_l128_5_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_5_12};
  assign _zz__zz_when_Fp16Ops_l128_5_13 = _zz__zz_when_Fp16Ops_l128_5_14;
  assign _zz__zz_when_Fp16Ops_l128_5_15 = when_Fp16Ops_l121_5;
  assign _zz__zz_when_Fp16Ops_l128_5_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_5_15};
  assign _zz__zz_dequant_fp16_5 = _zz_when_Fp16Ops_l128_5[4 : 0];
  assign _zz__zz_when_MacArrayV2_l224_18 = (- accum_int_6);
  assign _zz__zz_when_MacArrayV2_l230_38 = (4'b0100 + _zz__zz_when_MacArrayV2_l230_38_1);
  assign _zz__zz_when_MacArrayV2_l230_38_1 = {1'd0, _zz_when_MacArrayV2_l230_37};
  assign _zz__zz_when_MacArrayV2_l230_38_2 = {1'd0, _zz_when_MacArrayV2_l230_37};
  assign _zz__zz_when_MacArrayV2_l230_39 = (5'h08 + _zz__zz_when_MacArrayV2_l230_39_1);
  assign _zz__zz_when_MacArrayV2_l230_39_1 = {1'd0, _zz_when_MacArrayV2_l230_38};
  assign _zz__zz_when_MacArrayV2_l230_39_2 = {1'd0, _zz_when_MacArrayV2_l230_38};
  assign _zz__zz_when_MacArrayV2_l230_40 = (6'h10 + _zz__zz_when_MacArrayV2_l230_40_1);
  assign _zz__zz_when_MacArrayV2_l230_40_1 = {1'd0, _zz_when_MacArrayV2_l230_39};
  assign _zz__zz_when_MacArrayV2_l230_40_2 = {1'd0, _zz_when_MacArrayV2_l230_39};
  assign _zz__zz_when_MacArrayV2_l224_20_1 = _zz_when_MacArrayV2_l224_19[30 : 21];
  assign _zz__zz_when_MacArrayV2_l224_20 = {1'd0, _zz__zz_when_MacArrayV2_l224_20_1};
  assign _zz__zz_when_MacArrayV2_l224_20_3 = _zz_when_MacArrayV2_l224_19[20];
  assign _zz__zz_when_MacArrayV2_l224_20_2 = {10'd0, _zz__zz_when_MacArrayV2_l224_20_3};
  assign _zz__zz_when_MacArrayV2_l230_41 = (7'h2e - _zz__zz_when_MacArrayV2_l230_41_1);
  assign _zz__zz_when_MacArrayV2_l230_41_1 = {1'd0, _zz_when_MacArrayV2_l230_40};
  assign _zz__zz_when_MacArrayV2_l230_41_3 = when_MacArrayV2_l224_6;
  assign _zz__zz_when_MacArrayV2_l230_41_2 = {6'd0, _zz__zz_when_MacArrayV2_l230_41_3};
  assign _zz__zz_when_Fp16Ops_l121_20 = {1'd0, _zz_when_Fp16Ops_l121_18};
  assign _zz__zz_when_Fp16Ops_l121_20_2 = _zz_when_Fp16Ops_l121_19;
  assign _zz__zz_when_Fp16Ops_l121_20_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_20_2};
  assign _zz__zz_when_Fp16Ops_l128_6_1 = ($signed(_zz__zz_when_Fp16Ops_l128_6_2) + $signed(_zz__zz_when_Fp16Ops_l128_6_10));
  assign _zz__zz_when_Fp16Ops_l128_6_2 = ($signed(_zz__zz_when_Fp16Ops_l128_6_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_6_3 = ($signed(_zz__zz_when_Fp16Ops_l128_6_4) + $signed(_zz__zz_when_Fp16Ops_l128_6_7));
  assign _zz__zz_when_Fp16Ops_l128_6_4 = _zz__zz_when_Fp16Ops_l128_6_5;
  assign _zz__zz_when_Fp16Ops_l128_6_6 = _zz_when_Fp16Ops_l76_33[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_6_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_6_6};
  assign _zz__zz_when_Fp16Ops_l128_6_7 = _zz__zz_when_Fp16Ops_l128_6_8;
  assign _zz__zz_when_Fp16Ops_l128_6_9 = _zz_when_Fp16Ops_l76_34[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_6_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_6_9};
  assign _zz__zz_when_Fp16Ops_l128_6_10 = _zz__zz_when_Fp16Ops_l128_6_11;
  assign _zz__zz_when_Fp16Ops_l128_6_12 = when_Fp16Ops_l108_6;
  assign _zz__zz_when_Fp16Ops_l128_6_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_6_12};
  assign _zz__zz_when_Fp16Ops_l128_6_13 = _zz__zz_when_Fp16Ops_l128_6_14;
  assign _zz__zz_when_Fp16Ops_l128_6_15 = when_Fp16Ops_l121_6;
  assign _zz__zz_when_Fp16Ops_l128_6_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_6_15};
  assign _zz__zz_dequant_fp16_6 = _zz_when_Fp16Ops_l128_6[4 : 0];
  assign _zz__zz_when_MacArrayV2_l224_21 = (- accum_int_7);
  assign _zz__zz_when_MacArrayV2_l230_44 = (4'b0100 + _zz__zz_when_MacArrayV2_l230_44_1);
  assign _zz__zz_when_MacArrayV2_l230_44_1 = {1'd0, _zz_when_MacArrayV2_l230_43};
  assign _zz__zz_when_MacArrayV2_l230_44_2 = {1'd0, _zz_when_MacArrayV2_l230_43};
  assign _zz__zz_when_MacArrayV2_l230_45 = (5'h08 + _zz__zz_when_MacArrayV2_l230_45_1);
  assign _zz__zz_when_MacArrayV2_l230_45_1 = {1'd0, _zz_when_MacArrayV2_l230_44};
  assign _zz__zz_when_MacArrayV2_l230_45_2 = {1'd0, _zz_when_MacArrayV2_l230_44};
  assign _zz__zz_when_MacArrayV2_l230_46 = (6'h10 + _zz__zz_when_MacArrayV2_l230_46_1);
  assign _zz__zz_when_MacArrayV2_l230_46_1 = {1'd0, _zz_when_MacArrayV2_l230_45};
  assign _zz__zz_when_MacArrayV2_l230_46_2 = {1'd0, _zz_when_MacArrayV2_l230_45};
  assign _zz__zz_when_MacArrayV2_l224_23_1 = _zz_when_MacArrayV2_l224_22[30 : 21];
  assign _zz__zz_when_MacArrayV2_l224_23 = {1'd0, _zz__zz_when_MacArrayV2_l224_23_1};
  assign _zz__zz_when_MacArrayV2_l224_23_3 = _zz_when_MacArrayV2_l224_22[20];
  assign _zz__zz_when_MacArrayV2_l224_23_2 = {10'd0, _zz__zz_when_MacArrayV2_l224_23_3};
  assign _zz__zz_when_MacArrayV2_l230_47 = (7'h2e - _zz__zz_when_MacArrayV2_l230_47_1);
  assign _zz__zz_when_MacArrayV2_l230_47_1 = {1'd0, _zz_when_MacArrayV2_l230_46};
  assign _zz__zz_when_MacArrayV2_l230_47_3 = when_MacArrayV2_l224_7;
  assign _zz__zz_when_MacArrayV2_l230_47_2 = {6'd0, _zz__zz_when_MacArrayV2_l230_47_3};
  assign _zz__zz_when_Fp16Ops_l121_23 = {1'd0, _zz_when_Fp16Ops_l121_21};
  assign _zz__zz_when_Fp16Ops_l121_23_2 = _zz_when_Fp16Ops_l121_22;
  assign _zz__zz_when_Fp16Ops_l121_23_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_23_2};
  assign _zz__zz_when_Fp16Ops_l128_7_1 = ($signed(_zz__zz_when_Fp16Ops_l128_7_2) + $signed(_zz__zz_when_Fp16Ops_l128_7_10));
  assign _zz__zz_when_Fp16Ops_l128_7_2 = ($signed(_zz__zz_when_Fp16Ops_l128_7_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_7_3 = ($signed(_zz__zz_when_Fp16Ops_l128_7_4) + $signed(_zz__zz_when_Fp16Ops_l128_7_7));
  assign _zz__zz_when_Fp16Ops_l128_7_4 = _zz__zz_when_Fp16Ops_l128_7_5;
  assign _zz__zz_when_Fp16Ops_l128_7_6 = _zz_when_Fp16Ops_l76_38[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_7_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_7_6};
  assign _zz__zz_when_Fp16Ops_l128_7_7 = _zz__zz_when_Fp16Ops_l128_7_8;
  assign _zz__zz_when_Fp16Ops_l128_7_9 = _zz_when_Fp16Ops_l76_39[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_7_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_7_9};
  assign _zz__zz_when_Fp16Ops_l128_7_10 = _zz__zz_when_Fp16Ops_l128_7_11;
  assign _zz__zz_when_Fp16Ops_l128_7_12 = when_Fp16Ops_l108_7;
  assign _zz__zz_when_Fp16Ops_l128_7_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_7_12};
  assign _zz__zz_when_Fp16Ops_l128_7_13 = _zz__zz_when_Fp16Ops_l128_7_14;
  assign _zz__zz_when_Fp16Ops_l128_7_15 = when_Fp16Ops_l121_7;
  assign _zz__zz_when_Fp16Ops_l128_7_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_7_15};
  assign _zz__zz_dequant_fp16_7 = _zz_when_Fp16Ops_l128_7[4 : 0];
  assign _zz__zz_pe_weight_int_0_0 = io_weights[3 : 0];
  assign _zz__zz_pe_weight_int_0_1 = io_weights[7 : 4];
  assign _zz__zz_pe_weight_int_0_2 = io_weights[11 : 8];
  assign _zz__zz_pe_weight_int_0_3 = io_weights[15 : 12];
  assign _zz__zz_pe_weight_int_0_4 = io_weights[19 : 16];
  assign _zz__zz_pe_weight_int_0_5 = io_weights[23 : 20];
  assign _zz__zz_pe_weight_int_0_6 = io_weights[27 : 24];
  assign _zz__zz_pe_weight_int_0_7 = io_weights[31 : 28];
  assign _zz__zz_when_Fp16Ops_l121_26 = {1'd0, _zz_when_Fp16Ops_l121_24};
  assign _zz__zz_when_Fp16Ops_l121_26_2 = _zz_when_Fp16Ops_l121_25;
  assign _zz__zz_when_Fp16Ops_l121_26_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_26_2};
  assign _zz__zz_when_Fp16Ops_l128_8_1 = ($signed(_zz__zz_when_Fp16Ops_l128_8_2) + $signed(_zz__zz_when_Fp16Ops_l128_8_10));
  assign _zz__zz_when_Fp16Ops_l128_8_2 = ($signed(_zz__zz_when_Fp16Ops_l128_8_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_8_3 = ($signed(_zz__zz_when_Fp16Ops_l128_8_4) + $signed(_zz__zz_when_Fp16Ops_l128_8_7));
  assign _zz__zz_when_Fp16Ops_l128_8_4 = _zz__zz_when_Fp16Ops_l128_8_5;
  assign _zz__zz_when_Fp16Ops_l128_8_6 = _zz_when_Fp16Ops_l76_41[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_8_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_8_6};
  assign _zz__zz_when_Fp16Ops_l128_8_7 = _zz__zz_when_Fp16Ops_l128_8_8;
  assign _zz__zz_when_Fp16Ops_l128_8_9 = _zz_when_Fp16Ops_l76_42[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_8_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_8_9};
  assign _zz__zz_when_Fp16Ops_l128_8_10 = _zz__zz_when_Fp16Ops_l128_8_11;
  assign _zz__zz_when_Fp16Ops_l128_8_12 = when_Fp16Ops_l108_8;
  assign _zz__zz_when_Fp16Ops_l128_8_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_8_12};
  assign _zz__zz_when_Fp16Ops_l128_8_13 = _zz__zz_when_Fp16Ops_l128_8_14;
  assign _zz__zz_when_Fp16Ops_l128_8_15 = when_Fp16Ops_l121_8;
  assign _zz__zz_when_Fp16Ops_l128_8_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_8_15};
  assign _zz__zz_when_Fp16Ops_l186 = _zz_when_Fp16Ops_l128_8[4 : 0];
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
  assign _zz__zz_accum_fp_0 = _zz_when_Fp16Ops_l304[4 : 0];
  assign _zz_accum_int_0_1 = ($signed(_zz_accum_int_0_2) * $signed(_zz_accum_int_0_4));
  assign _zz_accum_int_0 = _zz_accum_int_0_1[31:0];
  assign _zz_accum_int_0_2 = {{24{_zz_accum_int_0_3[7]}}, _zz_accum_int_0_3};
  assign _zz_accum_int_0_4 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l121_29 = {1'd0, _zz_when_Fp16Ops_l121_27};
  assign _zz__zz_when_Fp16Ops_l121_29_2 = _zz_when_Fp16Ops_l121_28;
  assign _zz__zz_when_Fp16Ops_l121_29_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_29_2};
  assign _zz__zz_when_Fp16Ops_l128_9_1 = ($signed(_zz__zz_when_Fp16Ops_l128_9_2) + $signed(_zz__zz_when_Fp16Ops_l128_9_10));
  assign _zz__zz_when_Fp16Ops_l128_9_2 = ($signed(_zz__zz_when_Fp16Ops_l128_9_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_9_3 = ($signed(_zz__zz_when_Fp16Ops_l128_9_4) + $signed(_zz__zz_when_Fp16Ops_l128_9_7));
  assign _zz__zz_when_Fp16Ops_l128_9_4 = _zz__zz_when_Fp16Ops_l128_9_5;
  assign _zz__zz_when_Fp16Ops_l128_9_6 = _zz_when_Fp16Ops_l76_44[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_9_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_9_6};
  assign _zz__zz_when_Fp16Ops_l128_9_7 = _zz__zz_when_Fp16Ops_l128_9_8;
  assign _zz__zz_when_Fp16Ops_l128_9_9 = _zz_when_Fp16Ops_l76_45[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_9_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_9_9};
  assign _zz__zz_when_Fp16Ops_l128_9_10 = _zz__zz_when_Fp16Ops_l128_9_11;
  assign _zz__zz_when_Fp16Ops_l128_9_12 = when_Fp16Ops_l108_9;
  assign _zz__zz_when_Fp16Ops_l128_9_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_9_12};
  assign _zz__zz_when_Fp16Ops_l128_9_13 = _zz__zz_when_Fp16Ops_l128_9_14;
  assign _zz__zz_when_Fp16Ops_l128_9_15 = when_Fp16Ops_l121_9;
  assign _zz__zz_when_Fp16Ops_l128_9_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_9_15};
  assign _zz__zz_when_Fp16Ops_l186_4 = _zz_when_Fp16Ops_l128_9[4 : 0];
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
  assign _zz__zz_accum_fp_1 = _zz_when_Fp16Ops_l304_1[4 : 0];
  assign _zz_accum_int_1_1 = ($signed(_zz_accum_int_1_2) * $signed(_zz_accum_int_1_4));
  assign _zz_accum_int_1 = _zz_accum_int_1_1[31:0];
  assign _zz_accum_int_1_2 = {{24{_zz_accum_int_1_3[7]}}, _zz_accum_int_1_3};
  assign _zz_accum_int_1_4 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l121_32 = {1'd0, _zz_when_Fp16Ops_l121_30};
  assign _zz__zz_when_Fp16Ops_l121_32_2 = _zz_when_Fp16Ops_l121_31;
  assign _zz__zz_when_Fp16Ops_l121_32_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_32_2};
  assign _zz__zz_when_Fp16Ops_l128_10_1 = ($signed(_zz__zz_when_Fp16Ops_l128_10_2) + $signed(_zz__zz_when_Fp16Ops_l128_10_10));
  assign _zz__zz_when_Fp16Ops_l128_10_2 = ($signed(_zz__zz_when_Fp16Ops_l128_10_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_10_3 = ($signed(_zz__zz_when_Fp16Ops_l128_10_4) + $signed(_zz__zz_when_Fp16Ops_l128_10_7));
  assign _zz__zz_when_Fp16Ops_l128_10_4 = _zz__zz_when_Fp16Ops_l128_10_5;
  assign _zz__zz_when_Fp16Ops_l128_10_6 = _zz_when_Fp16Ops_l76_47[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_10_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_10_6};
  assign _zz__zz_when_Fp16Ops_l128_10_7 = _zz__zz_when_Fp16Ops_l128_10_8;
  assign _zz__zz_when_Fp16Ops_l128_10_9 = _zz_when_Fp16Ops_l76_48[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_10_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_10_9};
  assign _zz__zz_when_Fp16Ops_l128_10_10 = _zz__zz_when_Fp16Ops_l128_10_11;
  assign _zz__zz_when_Fp16Ops_l128_10_12 = when_Fp16Ops_l108_10;
  assign _zz__zz_when_Fp16Ops_l128_10_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_10_12};
  assign _zz__zz_when_Fp16Ops_l128_10_13 = _zz__zz_when_Fp16Ops_l128_10_14;
  assign _zz__zz_when_Fp16Ops_l128_10_15 = when_Fp16Ops_l121_10;
  assign _zz__zz_when_Fp16Ops_l128_10_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_10_15};
  assign _zz__zz_when_Fp16Ops_l186_8 = _zz_when_Fp16Ops_l128_10[4 : 0];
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
  assign _zz__zz_accum_fp_2 = _zz_when_Fp16Ops_l304_2[4 : 0];
  assign _zz_accum_int_2_1 = ($signed(_zz_accum_int_2_2) * $signed(_zz_accum_int_2_4));
  assign _zz_accum_int_2 = _zz_accum_int_2_1[31:0];
  assign _zz_accum_int_2_2 = {{24{_zz_accum_int_2_3[7]}}, _zz_accum_int_2_3};
  assign _zz_accum_int_2_4 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l121_35 = {1'd0, _zz_when_Fp16Ops_l121_33};
  assign _zz__zz_when_Fp16Ops_l121_35_2 = _zz_when_Fp16Ops_l121_34;
  assign _zz__zz_when_Fp16Ops_l121_35_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_35_2};
  assign _zz__zz_when_Fp16Ops_l128_11_1 = ($signed(_zz__zz_when_Fp16Ops_l128_11_2) + $signed(_zz__zz_when_Fp16Ops_l128_11_10));
  assign _zz__zz_when_Fp16Ops_l128_11_2 = ($signed(_zz__zz_when_Fp16Ops_l128_11_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_11_3 = ($signed(_zz__zz_when_Fp16Ops_l128_11_4) + $signed(_zz__zz_when_Fp16Ops_l128_11_7));
  assign _zz__zz_when_Fp16Ops_l128_11_4 = _zz__zz_when_Fp16Ops_l128_11_5;
  assign _zz__zz_when_Fp16Ops_l128_11_6 = _zz_when_Fp16Ops_l76_50[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_11_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_11_6};
  assign _zz__zz_when_Fp16Ops_l128_11_7 = _zz__zz_when_Fp16Ops_l128_11_8;
  assign _zz__zz_when_Fp16Ops_l128_11_9 = _zz_when_Fp16Ops_l76_51[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_11_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_11_9};
  assign _zz__zz_when_Fp16Ops_l128_11_10 = _zz__zz_when_Fp16Ops_l128_11_11;
  assign _zz__zz_when_Fp16Ops_l128_11_12 = when_Fp16Ops_l108_11;
  assign _zz__zz_when_Fp16Ops_l128_11_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_11_12};
  assign _zz__zz_when_Fp16Ops_l128_11_13 = _zz__zz_when_Fp16Ops_l128_11_14;
  assign _zz__zz_when_Fp16Ops_l128_11_15 = when_Fp16Ops_l121_11;
  assign _zz__zz_when_Fp16Ops_l128_11_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_11_15};
  assign _zz__zz_when_Fp16Ops_l186_12 = _zz_when_Fp16Ops_l128_11[4 : 0];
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
  assign _zz__zz_accum_fp_3 = _zz_when_Fp16Ops_l304_3[4 : 0];
  assign _zz_accum_int_3_1 = ($signed(_zz_accum_int_3_2) * $signed(_zz_accum_int_3_4));
  assign _zz_accum_int_3 = _zz_accum_int_3_1[31:0];
  assign _zz_accum_int_3_2 = {{24{_zz_accum_int_3_3[7]}}, _zz_accum_int_3_3};
  assign _zz_accum_int_3_4 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l121_38 = {1'd0, _zz_when_Fp16Ops_l121_36};
  assign _zz__zz_when_Fp16Ops_l121_38_2 = _zz_when_Fp16Ops_l121_37;
  assign _zz__zz_when_Fp16Ops_l121_38_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_38_2};
  assign _zz__zz_when_Fp16Ops_l128_12_1 = ($signed(_zz__zz_when_Fp16Ops_l128_12_2) + $signed(_zz__zz_when_Fp16Ops_l128_12_10));
  assign _zz__zz_when_Fp16Ops_l128_12_2 = ($signed(_zz__zz_when_Fp16Ops_l128_12_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_12_3 = ($signed(_zz__zz_when_Fp16Ops_l128_12_4) + $signed(_zz__zz_when_Fp16Ops_l128_12_7));
  assign _zz__zz_when_Fp16Ops_l128_12_4 = _zz__zz_when_Fp16Ops_l128_12_5;
  assign _zz__zz_when_Fp16Ops_l128_12_6 = _zz_when_Fp16Ops_l76_53[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_12_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_12_6};
  assign _zz__zz_when_Fp16Ops_l128_12_7 = _zz__zz_when_Fp16Ops_l128_12_8;
  assign _zz__zz_when_Fp16Ops_l128_12_9 = _zz_when_Fp16Ops_l76_54[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_12_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_12_9};
  assign _zz__zz_when_Fp16Ops_l128_12_10 = _zz__zz_when_Fp16Ops_l128_12_11;
  assign _zz__zz_when_Fp16Ops_l128_12_12 = when_Fp16Ops_l108_12;
  assign _zz__zz_when_Fp16Ops_l128_12_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_12_12};
  assign _zz__zz_when_Fp16Ops_l128_12_13 = _zz__zz_when_Fp16Ops_l128_12_14;
  assign _zz__zz_when_Fp16Ops_l128_12_15 = when_Fp16Ops_l121_12;
  assign _zz__zz_when_Fp16Ops_l128_12_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_12_15};
  assign _zz__zz_when_Fp16Ops_l186_16 = _zz_when_Fp16Ops_l128_12[4 : 0];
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
  assign _zz__zz_accum_fp_4 = _zz_when_Fp16Ops_l304_4[4 : 0];
  assign _zz_accum_int_4_1 = ($signed(_zz_accum_int_4_2) * $signed(_zz_accum_int_4_4));
  assign _zz_accum_int_4 = _zz_accum_int_4_1[31:0];
  assign _zz_accum_int_4_2 = {{24{_zz_accum_int_4_3[7]}}, _zz_accum_int_4_3};
  assign _zz_accum_int_4_4 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l121_41 = {1'd0, _zz_when_Fp16Ops_l121_39};
  assign _zz__zz_when_Fp16Ops_l121_41_2 = _zz_when_Fp16Ops_l121_40;
  assign _zz__zz_when_Fp16Ops_l121_41_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_41_2};
  assign _zz__zz_when_Fp16Ops_l128_13_1 = ($signed(_zz__zz_when_Fp16Ops_l128_13_2) + $signed(_zz__zz_when_Fp16Ops_l128_13_10));
  assign _zz__zz_when_Fp16Ops_l128_13_2 = ($signed(_zz__zz_when_Fp16Ops_l128_13_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_13_3 = ($signed(_zz__zz_when_Fp16Ops_l128_13_4) + $signed(_zz__zz_when_Fp16Ops_l128_13_7));
  assign _zz__zz_when_Fp16Ops_l128_13_4 = _zz__zz_when_Fp16Ops_l128_13_5;
  assign _zz__zz_when_Fp16Ops_l128_13_6 = _zz_when_Fp16Ops_l76_56[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_13_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_13_6};
  assign _zz__zz_when_Fp16Ops_l128_13_7 = _zz__zz_when_Fp16Ops_l128_13_8;
  assign _zz__zz_when_Fp16Ops_l128_13_9 = _zz_when_Fp16Ops_l76_57[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_13_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_13_9};
  assign _zz__zz_when_Fp16Ops_l128_13_10 = _zz__zz_when_Fp16Ops_l128_13_11;
  assign _zz__zz_when_Fp16Ops_l128_13_12 = when_Fp16Ops_l108_13;
  assign _zz__zz_when_Fp16Ops_l128_13_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_13_12};
  assign _zz__zz_when_Fp16Ops_l128_13_13 = _zz__zz_when_Fp16Ops_l128_13_14;
  assign _zz__zz_when_Fp16Ops_l128_13_15 = when_Fp16Ops_l121_13;
  assign _zz__zz_when_Fp16Ops_l128_13_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_13_15};
  assign _zz__zz_when_Fp16Ops_l186_20 = _zz_when_Fp16Ops_l128_13[4 : 0];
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
  assign _zz__zz_accum_fp_5 = _zz_when_Fp16Ops_l304_5[4 : 0];
  assign _zz_accum_int_5_1 = ($signed(_zz_accum_int_5_2) * $signed(_zz_accum_int_5_4));
  assign _zz_accum_int_5 = _zz_accum_int_5_1[31:0];
  assign _zz_accum_int_5_2 = {{24{_zz_accum_int_5_3[7]}}, _zz_accum_int_5_3};
  assign _zz_accum_int_5_4 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l121_44 = {1'd0, _zz_when_Fp16Ops_l121_42};
  assign _zz__zz_when_Fp16Ops_l121_44_2 = _zz_when_Fp16Ops_l121_43;
  assign _zz__zz_when_Fp16Ops_l121_44_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_44_2};
  assign _zz__zz_when_Fp16Ops_l128_14_1 = ($signed(_zz__zz_when_Fp16Ops_l128_14_2) + $signed(_zz__zz_when_Fp16Ops_l128_14_10));
  assign _zz__zz_when_Fp16Ops_l128_14_2 = ($signed(_zz__zz_when_Fp16Ops_l128_14_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_14_3 = ($signed(_zz__zz_when_Fp16Ops_l128_14_4) + $signed(_zz__zz_when_Fp16Ops_l128_14_7));
  assign _zz__zz_when_Fp16Ops_l128_14_4 = _zz__zz_when_Fp16Ops_l128_14_5;
  assign _zz__zz_when_Fp16Ops_l128_14_6 = _zz_when_Fp16Ops_l76_59[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_14_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_14_6};
  assign _zz__zz_when_Fp16Ops_l128_14_7 = _zz__zz_when_Fp16Ops_l128_14_8;
  assign _zz__zz_when_Fp16Ops_l128_14_9 = _zz_when_Fp16Ops_l76_60[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_14_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_14_9};
  assign _zz__zz_when_Fp16Ops_l128_14_10 = _zz__zz_when_Fp16Ops_l128_14_11;
  assign _zz__zz_when_Fp16Ops_l128_14_12 = when_Fp16Ops_l108_14;
  assign _zz__zz_when_Fp16Ops_l128_14_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_14_12};
  assign _zz__zz_when_Fp16Ops_l128_14_13 = _zz__zz_when_Fp16Ops_l128_14_14;
  assign _zz__zz_when_Fp16Ops_l128_14_15 = when_Fp16Ops_l121_14;
  assign _zz__zz_when_Fp16Ops_l128_14_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_14_15};
  assign _zz__zz_when_Fp16Ops_l186_24 = _zz_when_Fp16Ops_l128_14[4 : 0];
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
  assign _zz__zz_accum_fp_6 = _zz_when_Fp16Ops_l304_6[4 : 0];
  assign _zz_accum_int_6_1 = ($signed(_zz_accum_int_6_2) * $signed(_zz_accum_int_6_4));
  assign _zz_accum_int_6 = _zz_accum_int_6_1[31:0];
  assign _zz_accum_int_6_2 = {{24{_zz_accum_int_6_3[7]}}, _zz_accum_int_6_3};
  assign _zz_accum_int_6_4 = {{24{act_int[7]}}, act_int};
  assign _zz__zz_when_Fp16Ops_l121_47 = {1'd0, _zz_when_Fp16Ops_l121_45};
  assign _zz__zz_when_Fp16Ops_l121_47_2 = _zz_when_Fp16Ops_l121_46;
  assign _zz__zz_when_Fp16Ops_l121_47_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_47_2};
  assign _zz__zz_when_Fp16Ops_l128_15 = ($signed(_zz__zz_when_Fp16Ops_l128_15_1) + $signed(_zz__zz_when_Fp16Ops_l128_15_9));
  assign _zz__zz_when_Fp16Ops_l128_15_1 = ($signed(_zz__zz_when_Fp16Ops_l128_15_2) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_15_2 = ($signed(_zz__zz_when_Fp16Ops_l128_15_3) + $signed(_zz__zz_when_Fp16Ops_l128_15_6));
  assign _zz__zz_when_Fp16Ops_l128_15_3 = _zz__zz_when_Fp16Ops_l128_15_4;
  assign _zz__zz_when_Fp16Ops_l128_15_5 = _zz_when_Fp16Ops_l76_62[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_15_4 = {3'd0, _zz__zz_when_Fp16Ops_l128_15_5};
  assign _zz__zz_when_Fp16Ops_l128_15_6 = _zz__zz_when_Fp16Ops_l128_15_7;
  assign _zz__zz_when_Fp16Ops_l128_15_8 = _zz_when_Fp16Ops_l76_63[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_15_7 = {3'd0, _zz__zz_when_Fp16Ops_l128_15_8};
  assign _zz__zz_when_Fp16Ops_l128_15_9 = _zz__zz_when_Fp16Ops_l128_15_10;
  assign _zz__zz_when_Fp16Ops_l128_15_11 = when_Fp16Ops_l108_15;
  assign _zz__zz_when_Fp16Ops_l128_15_10 = {7'd0, _zz__zz_when_Fp16Ops_l128_15_11};
  assign _zz__zz_when_Fp16Ops_l128_15_12 = _zz__zz_when_Fp16Ops_l128_15_13;
  assign _zz__zz_when_Fp16Ops_l128_15_14 = when_Fp16Ops_l121_15;
  assign _zz__zz_when_Fp16Ops_l128_15_13 = {7'd0, _zz__zz_when_Fp16Ops_l128_15_14};
  assign _zz__zz_when_Fp16Ops_l186_28 = _zz_when_Fp16Ops_l128_15[4 : 0];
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
  assign _zz__zz_accum_fp_7 = _zz_when_Fp16Ops_l304_7[4 : 0];
  assign _zz_accum_int_7_1 = ($signed(_zz_accum_int_7_2) * $signed(_zz_accum_int_7_4));
  assign _zz_accum_int_7 = _zz_accum_int_7_1[31:0];
  assign _zz_accum_int_7_2 = {{24{_zz_accum_int_7_3[7]}}, _zz_accum_int_7_3};
  assign _zz_accum_int_7_4 = {{24{act_int[7]}}, act_int};
  always @(*) begin
    case(colCnt)
      3'b000 : begin
        _zz__zz_when_Fp16Ops_l76_40 = pe_weight_fp_0_0;
        _zz_accum_int_0_3 = pe_weight_int_0_0;
        _zz__zz_when_Fp16Ops_l76_43 = pe_weight_fp_1_0;
        _zz_accum_int_1_3 = pe_weight_int_1_0;
        _zz__zz_when_Fp16Ops_l76_46 = pe_weight_fp_2_0;
        _zz_accum_int_2_3 = pe_weight_int_2_0;
        _zz__zz_when_Fp16Ops_l76_49 = pe_weight_fp_3_0;
        _zz_accum_int_3_3 = pe_weight_int_3_0;
        _zz__zz_when_Fp16Ops_l76_52 = pe_weight_fp_4_0;
        _zz_accum_int_4_3 = pe_weight_int_4_0;
        _zz__zz_when_Fp16Ops_l76_55 = pe_weight_fp_5_0;
        _zz_accum_int_5_3 = pe_weight_int_5_0;
        _zz__zz_when_Fp16Ops_l76_58 = pe_weight_fp_6_0;
        _zz_accum_int_6_3 = pe_weight_int_6_0;
        _zz__zz_when_Fp16Ops_l76_61 = pe_weight_fp_7_0;
        _zz_accum_int_7_3 = pe_weight_int_7_0;
      end
      3'b001 : begin
        _zz__zz_when_Fp16Ops_l76_40 = pe_weight_fp_0_1;
        _zz_accum_int_0_3 = pe_weight_int_0_1;
        _zz__zz_when_Fp16Ops_l76_43 = pe_weight_fp_1_1;
        _zz_accum_int_1_3 = pe_weight_int_1_1;
        _zz__zz_when_Fp16Ops_l76_46 = pe_weight_fp_2_1;
        _zz_accum_int_2_3 = pe_weight_int_2_1;
        _zz__zz_when_Fp16Ops_l76_49 = pe_weight_fp_3_1;
        _zz_accum_int_3_3 = pe_weight_int_3_1;
        _zz__zz_when_Fp16Ops_l76_52 = pe_weight_fp_4_1;
        _zz_accum_int_4_3 = pe_weight_int_4_1;
        _zz__zz_when_Fp16Ops_l76_55 = pe_weight_fp_5_1;
        _zz_accum_int_5_3 = pe_weight_int_5_1;
        _zz__zz_when_Fp16Ops_l76_58 = pe_weight_fp_6_1;
        _zz_accum_int_6_3 = pe_weight_int_6_1;
        _zz__zz_when_Fp16Ops_l76_61 = pe_weight_fp_7_1;
        _zz_accum_int_7_3 = pe_weight_int_7_1;
      end
      3'b010 : begin
        _zz__zz_when_Fp16Ops_l76_40 = pe_weight_fp_0_2;
        _zz_accum_int_0_3 = pe_weight_int_0_2;
        _zz__zz_when_Fp16Ops_l76_43 = pe_weight_fp_1_2;
        _zz_accum_int_1_3 = pe_weight_int_1_2;
        _zz__zz_when_Fp16Ops_l76_46 = pe_weight_fp_2_2;
        _zz_accum_int_2_3 = pe_weight_int_2_2;
        _zz__zz_when_Fp16Ops_l76_49 = pe_weight_fp_3_2;
        _zz_accum_int_3_3 = pe_weight_int_3_2;
        _zz__zz_when_Fp16Ops_l76_52 = pe_weight_fp_4_2;
        _zz_accum_int_4_3 = pe_weight_int_4_2;
        _zz__zz_when_Fp16Ops_l76_55 = pe_weight_fp_5_2;
        _zz_accum_int_5_3 = pe_weight_int_5_2;
        _zz__zz_when_Fp16Ops_l76_58 = pe_weight_fp_6_2;
        _zz_accum_int_6_3 = pe_weight_int_6_2;
        _zz__zz_when_Fp16Ops_l76_61 = pe_weight_fp_7_2;
        _zz_accum_int_7_3 = pe_weight_int_7_2;
      end
      3'b011 : begin
        _zz__zz_when_Fp16Ops_l76_40 = pe_weight_fp_0_3;
        _zz_accum_int_0_3 = pe_weight_int_0_3;
        _zz__zz_when_Fp16Ops_l76_43 = pe_weight_fp_1_3;
        _zz_accum_int_1_3 = pe_weight_int_1_3;
        _zz__zz_when_Fp16Ops_l76_46 = pe_weight_fp_2_3;
        _zz_accum_int_2_3 = pe_weight_int_2_3;
        _zz__zz_when_Fp16Ops_l76_49 = pe_weight_fp_3_3;
        _zz_accum_int_3_3 = pe_weight_int_3_3;
        _zz__zz_when_Fp16Ops_l76_52 = pe_weight_fp_4_3;
        _zz_accum_int_4_3 = pe_weight_int_4_3;
        _zz__zz_when_Fp16Ops_l76_55 = pe_weight_fp_5_3;
        _zz_accum_int_5_3 = pe_weight_int_5_3;
        _zz__zz_when_Fp16Ops_l76_58 = pe_weight_fp_6_3;
        _zz_accum_int_6_3 = pe_weight_int_6_3;
        _zz__zz_when_Fp16Ops_l76_61 = pe_weight_fp_7_3;
        _zz_accum_int_7_3 = pe_weight_int_7_3;
      end
      3'b100 : begin
        _zz__zz_when_Fp16Ops_l76_40 = pe_weight_fp_0_4;
        _zz_accum_int_0_3 = pe_weight_int_0_4;
        _zz__zz_when_Fp16Ops_l76_43 = pe_weight_fp_1_4;
        _zz_accum_int_1_3 = pe_weight_int_1_4;
        _zz__zz_when_Fp16Ops_l76_46 = pe_weight_fp_2_4;
        _zz_accum_int_2_3 = pe_weight_int_2_4;
        _zz__zz_when_Fp16Ops_l76_49 = pe_weight_fp_3_4;
        _zz_accum_int_3_3 = pe_weight_int_3_4;
        _zz__zz_when_Fp16Ops_l76_52 = pe_weight_fp_4_4;
        _zz_accum_int_4_3 = pe_weight_int_4_4;
        _zz__zz_when_Fp16Ops_l76_55 = pe_weight_fp_5_4;
        _zz_accum_int_5_3 = pe_weight_int_5_4;
        _zz__zz_when_Fp16Ops_l76_58 = pe_weight_fp_6_4;
        _zz_accum_int_6_3 = pe_weight_int_6_4;
        _zz__zz_when_Fp16Ops_l76_61 = pe_weight_fp_7_4;
        _zz_accum_int_7_3 = pe_weight_int_7_4;
      end
      3'b101 : begin
        _zz__zz_when_Fp16Ops_l76_40 = pe_weight_fp_0_5;
        _zz_accum_int_0_3 = pe_weight_int_0_5;
        _zz__zz_when_Fp16Ops_l76_43 = pe_weight_fp_1_5;
        _zz_accum_int_1_3 = pe_weight_int_1_5;
        _zz__zz_when_Fp16Ops_l76_46 = pe_weight_fp_2_5;
        _zz_accum_int_2_3 = pe_weight_int_2_5;
        _zz__zz_when_Fp16Ops_l76_49 = pe_weight_fp_3_5;
        _zz_accum_int_3_3 = pe_weight_int_3_5;
        _zz__zz_when_Fp16Ops_l76_52 = pe_weight_fp_4_5;
        _zz_accum_int_4_3 = pe_weight_int_4_5;
        _zz__zz_when_Fp16Ops_l76_55 = pe_weight_fp_5_5;
        _zz_accum_int_5_3 = pe_weight_int_5_5;
        _zz__zz_when_Fp16Ops_l76_58 = pe_weight_fp_6_5;
        _zz_accum_int_6_3 = pe_weight_int_6_5;
        _zz__zz_when_Fp16Ops_l76_61 = pe_weight_fp_7_5;
        _zz_accum_int_7_3 = pe_weight_int_7_5;
      end
      3'b110 : begin
        _zz__zz_when_Fp16Ops_l76_40 = pe_weight_fp_0_6;
        _zz_accum_int_0_3 = pe_weight_int_0_6;
        _zz__zz_when_Fp16Ops_l76_43 = pe_weight_fp_1_6;
        _zz_accum_int_1_3 = pe_weight_int_1_6;
        _zz__zz_when_Fp16Ops_l76_46 = pe_weight_fp_2_6;
        _zz_accum_int_2_3 = pe_weight_int_2_6;
        _zz__zz_when_Fp16Ops_l76_49 = pe_weight_fp_3_6;
        _zz_accum_int_3_3 = pe_weight_int_3_6;
        _zz__zz_when_Fp16Ops_l76_52 = pe_weight_fp_4_6;
        _zz_accum_int_4_3 = pe_weight_int_4_6;
        _zz__zz_when_Fp16Ops_l76_55 = pe_weight_fp_5_6;
        _zz_accum_int_5_3 = pe_weight_int_5_6;
        _zz__zz_when_Fp16Ops_l76_58 = pe_weight_fp_6_6;
        _zz_accum_int_6_3 = pe_weight_int_6_6;
        _zz__zz_when_Fp16Ops_l76_61 = pe_weight_fp_7_6;
        _zz_accum_int_7_3 = pe_weight_int_7_6;
      end
      default : begin
        _zz__zz_when_Fp16Ops_l76_40 = pe_weight_fp_0_7;
        _zz_accum_int_0_3 = pe_weight_int_0_7;
        _zz__zz_when_Fp16Ops_l76_43 = pe_weight_fp_1_7;
        _zz_accum_int_1_3 = pe_weight_int_1_7;
        _zz__zz_when_Fp16Ops_l76_46 = pe_weight_fp_2_7;
        _zz_accum_int_2_3 = pe_weight_int_2_7;
        _zz__zz_when_Fp16Ops_l76_49 = pe_weight_fp_3_7;
        _zz_accum_int_3_3 = pe_weight_int_3_7;
        _zz__zz_when_Fp16Ops_l76_52 = pe_weight_fp_4_7;
        _zz_accum_int_4_3 = pe_weight_int_4_7;
        _zz__zz_when_Fp16Ops_l76_55 = pe_weight_fp_5_7;
        _zz_accum_int_5_3 = pe_weight_int_5_7;
        _zz__zz_when_Fp16Ops_l76_58 = pe_weight_fp_6_7;
        _zz_accum_int_6_3 = pe_weight_int_6_7;
        _zz__zz_when_Fp16Ops_l76_61 = pe_weight_fp_7_7;
        _zz_accum_int_7_3 = pe_weight_int_7_7;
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
    if(when_MacArrayV2_l116) begin
      act_int4 = {{4{_zz_act_int4[3]}}, _zz_act_int4};
    end
    if(when_MacArrayV2_l116_1) begin
      act_int4 = {{4{_zz_act_int4_1[3]}}, _zz_act_int4_1};
    end
    if(when_MacArrayV2_l116_2) begin
      act_int4 = {{4{_zz_act_int4_2[3]}}, _zz_act_int4_2};
    end
    if(when_MacArrayV2_l116_3) begin
      act_int4 = {{4{_zz_act_int4_3[3]}}, _zz_act_int4_3};
    end
    if(when_MacArrayV2_l116_4) begin
      act_int4 = {{4{_zz_act_int4_4[3]}}, _zz_act_int4_4};
    end
    if(when_MacArrayV2_l116_5) begin
      act_int4 = {{4{_zz_act_int4_5[3]}}, _zz_act_int4_5};
    end
    if(when_MacArrayV2_l116_6) begin
      act_int4 = {{4{_zz_act_int4_6[3]}}, _zz_act_int4_6};
    end
    if(when_MacArrayV2_l116_7) begin
      act_int4 = {{4{_zz_act_int4_7[3]}}, _zz_act_int4_7};
    end
  end

  assign when_MacArrayV2_l116 = (colCnt == 3'b000);
  assign when_MacArrayV2_l116_1 = (colCnt == 3'b001);
  assign when_MacArrayV2_l116_2 = (colCnt == 3'b010);
  assign when_MacArrayV2_l116_3 = (colCnt == 3'b011);
  assign when_MacArrayV2_l116_4 = (colCnt == 3'b100);
  assign when_MacArrayV2_l116_5 = (colCnt == 3'b101);
  assign when_MacArrayV2_l116_6 = (colCnt == 3'b110);
  assign when_MacArrayV2_l116_7 = (colCnt == 3'b111);
  always @(*) begin
    act_int8 = 8'h0;
    if(when_MacArrayV2_l132) begin
      act_int8 = io_activations[7 : 0];
    end
    if(when_MacArrayV2_l132_1) begin
      act_int8 = io_activations[15 : 8];
    end
    if(when_MacArrayV2_l132_2) begin
      act_int8 = io_activations[23 : 16];
    end
    if(when_MacArrayV2_l132_3) begin
      act_int8 = io_activations[31 : 24];
    end
    if(when_MacArrayV2_l132_4) begin
      act_int8 = io_activations[39 : 32];
    end
    if(when_MacArrayV2_l132_5) begin
      act_int8 = io_activations[47 : 40];
    end
    if(when_MacArrayV2_l132_6) begin
      act_int8 = io_activations[55 : 48];
    end
    if(when_MacArrayV2_l132_7) begin
      act_int8 = io_activations[63 : 56];
    end
  end

  assign when_MacArrayV2_l132 = (colCnt == 3'b000);
  assign when_MacArrayV2_l132_1 = (colCnt == 3'b001);
  assign when_MacArrayV2_l132_2 = (colCnt == 3'b010);
  assign when_MacArrayV2_l132_3 = (colCnt == 3'b011);
  assign when_MacArrayV2_l132_4 = (colCnt == 3'b100);
  assign when_MacArrayV2_l132_5 = (colCnt == 3'b101);
  assign when_MacArrayV2_l132_6 = (colCnt == 3'b110);
  assign when_MacArrayV2_l132_7 = (colCnt == 3'b111);
  always @(*) begin
    act_fp16 = 16'h0;
    if(when_MacArrayV2_l141) begin
      act_fp16 = io_activations[15 : 0];
    end
    if(when_MacArrayV2_l141_1) begin
      act_fp16 = io_activations[31 : 16];
    end
    if(when_MacArrayV2_l141_2) begin
      act_fp16 = io_activations[47 : 32];
    end
    if(when_MacArrayV2_l141_3) begin
      act_fp16 = io_activations[63 : 48];
    end
    if(when_MacArrayV2_l141_4) begin
      act_fp16 = io_activations[79 : 64];
    end
    if(when_MacArrayV2_l141_5) begin
      act_fp16 = io_activations[95 : 80];
    end
    if(when_MacArrayV2_l141_6) begin
      act_fp16 = io_activations[111 : 96];
    end
    if(when_MacArrayV2_l141_7) begin
      act_fp16 = io_activations[127 : 112];
    end
  end

  assign when_MacArrayV2_l141 = (colCnt == 3'b000);
  assign when_MacArrayV2_l141_1 = (colCnt == 3'b001);
  assign when_MacArrayV2_l141_2 = (colCnt == 3'b010);
  assign when_MacArrayV2_l141_3 = (colCnt == 3'b011);
  assign when_MacArrayV2_l141_4 = (colCnt == 3'b100);
  assign when_MacArrayV2_l141_5 = (colCnt == 3'b101);
  assign when_MacArrayV2_l141_6 = (colCnt == 3'b110);
  assign when_MacArrayV2_l141_7 = (colCnt == 3'b111);
  assign act_int = ((lat_mode == MODE_W4A8) ? act_int8 : act_int4);
  assign _zz_when_Fp16Ops_l76_1 = accum_int_0[31];
  assign _zz_when_MacArrayV2_l224 = (_zz_when_Fp16Ops_l76_1 ? _zz__zz_when_MacArrayV2_l224 : accum_int_0);
  assign when_MacArrayV2_l203 = ($signed(accum_int_0) == $signed(32'h0));
  always @(*) begin
    if(when_MacArrayV2_l203) begin
      _zz_when_Fp16Ops_l76 = 16'h0;
    end else begin
      if(when_MacArrayV2_l230) begin
        _zz_when_Fp16Ops_l76 = {{_zz_when_Fp16Ops_l76_1,5'h1f},10'h0};
      end else begin
        if(when_MacArrayV2_l233) begin
          _zz_when_Fp16Ops_l76 = {_zz_when_Fp16Ops_l76_1,15'h0};
        end else begin
          _zz_when_Fp16Ops_l76 = {{_zz_when_Fp16Ops_l76_1,_zz_when_MacArrayV2_l230_5[4 : 0]},_zz_when_Fp16Ops_l76_2};
        end
      end
    end
  end

  assign _zz_when_MacArrayV2_l157 = _zz_when_MacArrayV2_l224[31 : 16];
  assign _zz_when_MacArrayV2_l230 = (_zz_when_MacArrayV2_l157 == 16'h0);
  assign _zz_when_MacArrayV2_l157_1 = (_zz_when_MacArrayV2_l230 ? _zz_when_MacArrayV2_l224[15 : 0] : _zz_when_MacArrayV2_l157);
  assign _zz_when_MacArrayV2_l157_2 = _zz_when_MacArrayV2_l157_1[15 : 8];
  assign _zz_when_MacArrayV2_l157_3 = (_zz_when_MacArrayV2_l157_2 == 8'h0);
  assign _zz_when_MacArrayV2_l157_4 = (_zz_when_MacArrayV2_l157_3 ? _zz_when_MacArrayV2_l157_1[7 : 0] : _zz_when_MacArrayV2_l157_2);
  assign _zz_when_MacArrayV2_l157_5 = _zz_when_MacArrayV2_l157_4[7 : 4];
  assign _zz_when_MacArrayV2_l157_6 = (_zz_when_MacArrayV2_l157_5 == 4'b0000);
  assign _zz_when_MacArrayV2_l157_7 = (_zz_when_MacArrayV2_l157_6 ? _zz_when_MacArrayV2_l157_4[3 : 0] : _zz_when_MacArrayV2_l157_5);
  assign when_MacArrayV2_l157 = _zz_when_MacArrayV2_l157_7[3];
  always @(*) begin
    if(when_MacArrayV2_l157) begin
      _zz_when_MacArrayV2_l230_1 = 3'b000;
    end else begin
      if(when_MacArrayV2_l159) begin
        _zz_when_MacArrayV2_l230_1 = 3'b001;
      end else begin
        if(when_MacArrayV2_l161) begin
          _zz_when_MacArrayV2_l230_1 = 3'b010;
        end else begin
          if(when_MacArrayV2_l163) begin
            _zz_when_MacArrayV2_l230_1 = 3'b011;
          end else begin
            _zz_when_MacArrayV2_l230_1 = 3'b100;
          end
        end
      end
    end
  end

  assign when_MacArrayV2_l159 = _zz_when_MacArrayV2_l157_7[2];
  assign when_MacArrayV2_l161 = _zz_when_MacArrayV2_l157_7[1];
  assign when_MacArrayV2_l163 = _zz_when_MacArrayV2_l157_7[0];
  assign _zz_when_MacArrayV2_l230_2 = (_zz_when_MacArrayV2_l157_6 ? _zz__zz_when_MacArrayV2_l230_2 : _zz__zz_when_MacArrayV2_l230_2_2);
  assign _zz_when_MacArrayV2_l230_3 = (_zz_when_MacArrayV2_l157_3 ? _zz__zz_when_MacArrayV2_l230_3 : _zz__zz_when_MacArrayV2_l230_3_2);
  assign _zz_when_MacArrayV2_l230_4 = (_zz_when_MacArrayV2_l230 ? _zz__zz_when_MacArrayV2_l230_4 : _zz__zz_when_MacArrayV2_l230_4_2);
  assign _zz_when_MacArrayV2_l224_1 = (_zz_when_MacArrayV2_l224 <<< _zz_when_MacArrayV2_l230_4);
  assign _zz_when_MacArrayV2_l224_2 = (_zz__zz_when_MacArrayV2_l224_2 + _zz__zz_when_MacArrayV2_l224_2_2);
  assign when_MacArrayV2_l224 = _zz_when_MacArrayV2_l224_2[10];
  assign _zz_when_MacArrayV2_l230_5 = (_zz__zz_when_MacArrayV2_l230_5 + _zz__zz_when_MacArrayV2_l230_5_2);
  always @(*) begin
    if(when_MacArrayV2_l224) begin
      _zz_when_Fp16Ops_l76_2 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l76_2 = _zz_when_MacArrayV2_l224_2[9 : 0];
    end
  end

  assign when_MacArrayV2_l230 = (7'h1f <= _zz_when_MacArrayV2_l230_5);
  assign when_MacArrayV2_l233 = (_zz_when_MacArrayV2_l230_5 == 7'h0);
  assign _zz_when_Fp16Ops_l76_3 = (((_zz_when_Fp16Ops_l76[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76[15],15'h0} : _zz_when_Fp16Ops_l76);
  assign _zz_when_Fp16Ops_l76_4 = (((scale_regs_0[14 : 10] == 5'h0) && (scale_regs_0[9 : 0] != 10'h0)) ? {scale_regs_0[15],15'h0} : scale_regs_0);
  assign _zz_dequant_fp16_0_1 = (_zz_when_Fp16Ops_l76_3[15] ^ _zz_when_Fp16Ops_l76_4[15]);
  assign _zz_when_Fp16Ops_l78 = (_zz_when_Fp16Ops_l76_3[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_1 = (_zz_when_Fp16Ops_l76_4[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_2 = ((_zz_when_Fp16Ops_l76_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_3[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_3 = ((_zz_when_Fp16Ops_l76_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_4[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76 = (((_zz_when_Fp16Ops_l76_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_3[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_4[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76) begin
      _zz_dequant_fp16_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78) begin
        _zz_dequant_fp16_0 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80) begin
          _zz_dequant_fp16_0 = {{_zz_dequant_fp16_0_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82) begin
            _zz_dequant_fp16_0 = {_zz_dequant_fp16_0_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128) begin
              _zz_dequant_fp16_0 = {{_zz_dequant_fp16_0_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130) begin
                _zz_dequant_fp16_0 = {_zz_dequant_fp16_0_1,15'h0};
              end else begin
                _zz_dequant_fp16_0 = {{_zz_dequant_fp16_0_1,_zz__zz_dequant_fp16_0},_zz_dequant_fp16_0_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l108 = ({1'b1,_zz_when_Fp16Ops_l76_3[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_4[9 : 0]});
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
      _zz_dequant_fp16_0_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_0_2 = _zz_when_Fp16Ops_l121_2[9 : 0];
    end
  end

  assign when_Fp16Ops_l128 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128));
  assign when_Fp16Ops_l130 = ($signed(_zz_when_Fp16Ops_l128) <= $signed(8'h0));
  assign when_Fp16Ops_l78 = ((_zz_when_Fp16Ops_l78_2 && _zz_when_Fp16Ops_l78_1) || (_zz_when_Fp16Ops_l78 && _zz_when_Fp16Ops_l78_3));
  assign when_Fp16Ops_l80 = (_zz_when_Fp16Ops_l78_2 || _zz_when_Fp16Ops_l78_3);
  assign when_Fp16Ops_l82 = (_zz_when_Fp16Ops_l78 || _zz_when_Fp16Ops_l78_1);
  assign dequant_fp16_0 = _zz_dequant_fp16_0;
  assign _zz_when_Fp16Ops_l76_6 = accum_int_1[31];
  assign _zz_when_MacArrayV2_l224_3 = (_zz_when_Fp16Ops_l76_6 ? _zz__zz_when_MacArrayV2_l224_3 : accum_int_1);
  assign when_MacArrayV2_l203_1 = ($signed(accum_int_1) == $signed(32'h0));
  always @(*) begin
    if(when_MacArrayV2_l203_1) begin
      _zz_when_Fp16Ops_l76_5 = 16'h0;
    end else begin
      if(when_MacArrayV2_l230_1) begin
        _zz_when_Fp16Ops_l76_5 = {{_zz_when_Fp16Ops_l76_6,5'h1f},10'h0};
      end else begin
        if(when_MacArrayV2_l233_1) begin
          _zz_when_Fp16Ops_l76_5 = {_zz_when_Fp16Ops_l76_6,15'h0};
        end else begin
          _zz_when_Fp16Ops_l76_5 = {{_zz_when_Fp16Ops_l76_6,_zz_when_MacArrayV2_l230_11[4 : 0]},_zz_when_Fp16Ops_l76_7};
        end
      end
    end
  end

  assign _zz_when_MacArrayV2_l157_8 = _zz_when_MacArrayV2_l224_3[31 : 16];
  assign _zz_when_MacArrayV2_l230_6 = (_zz_when_MacArrayV2_l157_8 == 16'h0);
  assign _zz_when_MacArrayV2_l157_9 = (_zz_when_MacArrayV2_l230_6 ? _zz_when_MacArrayV2_l224_3[15 : 0] : _zz_when_MacArrayV2_l157_8);
  assign _zz_when_MacArrayV2_l157_10 = _zz_when_MacArrayV2_l157_9[15 : 8];
  assign _zz_when_MacArrayV2_l157_11 = (_zz_when_MacArrayV2_l157_10 == 8'h0);
  assign _zz_when_MacArrayV2_l157_12 = (_zz_when_MacArrayV2_l157_11 ? _zz_when_MacArrayV2_l157_9[7 : 0] : _zz_when_MacArrayV2_l157_10);
  assign _zz_when_MacArrayV2_l157_13 = _zz_when_MacArrayV2_l157_12[7 : 4];
  assign _zz_when_MacArrayV2_l157_14 = (_zz_when_MacArrayV2_l157_13 == 4'b0000);
  assign _zz_when_MacArrayV2_l157_15 = (_zz_when_MacArrayV2_l157_14 ? _zz_when_MacArrayV2_l157_12[3 : 0] : _zz_when_MacArrayV2_l157_13);
  assign when_MacArrayV2_l157_1 = _zz_when_MacArrayV2_l157_15[3];
  always @(*) begin
    if(when_MacArrayV2_l157_1) begin
      _zz_when_MacArrayV2_l230_7 = 3'b000;
    end else begin
      if(when_MacArrayV2_l159_1) begin
        _zz_when_MacArrayV2_l230_7 = 3'b001;
      end else begin
        if(when_MacArrayV2_l161_1) begin
          _zz_when_MacArrayV2_l230_7 = 3'b010;
        end else begin
          if(when_MacArrayV2_l163_1) begin
            _zz_when_MacArrayV2_l230_7 = 3'b011;
          end else begin
            _zz_when_MacArrayV2_l230_7 = 3'b100;
          end
        end
      end
    end
  end

  assign when_MacArrayV2_l159_1 = _zz_when_MacArrayV2_l157_15[2];
  assign when_MacArrayV2_l161_1 = _zz_when_MacArrayV2_l157_15[1];
  assign when_MacArrayV2_l163_1 = _zz_when_MacArrayV2_l157_15[0];
  assign _zz_when_MacArrayV2_l230_8 = (_zz_when_MacArrayV2_l157_14 ? _zz__zz_when_MacArrayV2_l230_8 : _zz__zz_when_MacArrayV2_l230_8_2);
  assign _zz_when_MacArrayV2_l230_9 = (_zz_when_MacArrayV2_l157_11 ? _zz__zz_when_MacArrayV2_l230_9 : _zz__zz_when_MacArrayV2_l230_9_2);
  assign _zz_when_MacArrayV2_l230_10 = (_zz_when_MacArrayV2_l230_6 ? _zz__zz_when_MacArrayV2_l230_10 : _zz__zz_when_MacArrayV2_l230_10_2);
  assign _zz_when_MacArrayV2_l224_4 = (_zz_when_MacArrayV2_l224_3 <<< _zz_when_MacArrayV2_l230_10);
  assign _zz_when_MacArrayV2_l224_5 = (_zz__zz_when_MacArrayV2_l224_5 + _zz__zz_when_MacArrayV2_l224_5_2);
  assign when_MacArrayV2_l224_1 = _zz_when_MacArrayV2_l224_5[10];
  assign _zz_when_MacArrayV2_l230_11 = (_zz__zz_when_MacArrayV2_l230_11 + _zz__zz_when_MacArrayV2_l230_11_2);
  always @(*) begin
    if(when_MacArrayV2_l224_1) begin
      _zz_when_Fp16Ops_l76_7 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l76_7 = _zz_when_MacArrayV2_l224_5[9 : 0];
    end
  end

  assign when_MacArrayV2_l230_1 = (7'h1f <= _zz_when_MacArrayV2_l230_11);
  assign when_MacArrayV2_l233_1 = (_zz_when_MacArrayV2_l230_11 == 7'h0);
  assign _zz_when_Fp16Ops_l76_8 = (((_zz_when_Fp16Ops_l76_5[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_5[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_5[15],15'h0} : _zz_when_Fp16Ops_l76_5);
  assign _zz_when_Fp16Ops_l76_9 = (((scale_regs_1[14 : 10] == 5'h0) && (scale_regs_1[9 : 0] != 10'h0)) ? {scale_regs_1[15],15'h0} : scale_regs_1);
  assign _zz_dequant_fp16_1_1 = (_zz_when_Fp16Ops_l76_8[15] ^ _zz_when_Fp16Ops_l76_9[15]);
  assign _zz_when_Fp16Ops_l78_4 = (_zz_when_Fp16Ops_l76_8[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_5 = (_zz_when_Fp16Ops_l76_9[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_6 = ((_zz_when_Fp16Ops_l76_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_8[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_7 = ((_zz_when_Fp16Ops_l76_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_9[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_1 = (((_zz_when_Fp16Ops_l76_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_8[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_9[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_1) begin
      _zz_dequant_fp16_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_1) begin
        _zz_dequant_fp16_1 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_1) begin
          _zz_dequant_fp16_1 = {{_zz_dequant_fp16_1_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_1) begin
            _zz_dequant_fp16_1 = {_zz_dequant_fp16_1_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_1) begin
              _zz_dequant_fp16_1 = {{_zz_dequant_fp16_1_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_1) begin
                _zz_dequant_fp16_1 = {_zz_dequant_fp16_1_1,15'h0};
              end else begin
                _zz_dequant_fp16_1 = {{_zz_dequant_fp16_1_1,_zz__zz_dequant_fp16_1},_zz_dequant_fp16_1_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l108_1 = ({1'b1,_zz_when_Fp16Ops_l76_8[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_9[9 : 0]});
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
      _zz_dequant_fp16_1_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_1_2 = _zz_when_Fp16Ops_l121_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_1 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_1));
  assign when_Fp16Ops_l130_1 = ($signed(_zz_when_Fp16Ops_l128_1) <= $signed(8'h0));
  assign when_Fp16Ops_l78_1 = ((_zz_when_Fp16Ops_l78_6 && _zz_when_Fp16Ops_l78_5) || (_zz_when_Fp16Ops_l78_4 && _zz_when_Fp16Ops_l78_7));
  assign when_Fp16Ops_l80_1 = (_zz_when_Fp16Ops_l78_6 || _zz_when_Fp16Ops_l78_7);
  assign when_Fp16Ops_l82_1 = (_zz_when_Fp16Ops_l78_4 || _zz_when_Fp16Ops_l78_5);
  assign dequant_fp16_1 = _zz_dequant_fp16_1;
  assign _zz_when_Fp16Ops_l76_11 = accum_int_2[31];
  assign _zz_when_MacArrayV2_l224_6 = (_zz_when_Fp16Ops_l76_11 ? _zz__zz_when_MacArrayV2_l224_6 : accum_int_2);
  assign when_MacArrayV2_l203_2 = ($signed(accum_int_2) == $signed(32'h0));
  always @(*) begin
    if(when_MacArrayV2_l203_2) begin
      _zz_when_Fp16Ops_l76_10 = 16'h0;
    end else begin
      if(when_MacArrayV2_l230_2) begin
        _zz_when_Fp16Ops_l76_10 = {{_zz_when_Fp16Ops_l76_11,5'h1f},10'h0};
      end else begin
        if(when_MacArrayV2_l233_2) begin
          _zz_when_Fp16Ops_l76_10 = {_zz_when_Fp16Ops_l76_11,15'h0};
        end else begin
          _zz_when_Fp16Ops_l76_10 = {{_zz_when_Fp16Ops_l76_11,_zz_when_MacArrayV2_l230_17[4 : 0]},_zz_when_Fp16Ops_l76_12};
        end
      end
    end
  end

  assign _zz_when_MacArrayV2_l157_16 = _zz_when_MacArrayV2_l224_6[31 : 16];
  assign _zz_when_MacArrayV2_l230_12 = (_zz_when_MacArrayV2_l157_16 == 16'h0);
  assign _zz_when_MacArrayV2_l157_17 = (_zz_when_MacArrayV2_l230_12 ? _zz_when_MacArrayV2_l224_6[15 : 0] : _zz_when_MacArrayV2_l157_16);
  assign _zz_when_MacArrayV2_l157_18 = _zz_when_MacArrayV2_l157_17[15 : 8];
  assign _zz_when_MacArrayV2_l157_19 = (_zz_when_MacArrayV2_l157_18 == 8'h0);
  assign _zz_when_MacArrayV2_l157_20 = (_zz_when_MacArrayV2_l157_19 ? _zz_when_MacArrayV2_l157_17[7 : 0] : _zz_when_MacArrayV2_l157_18);
  assign _zz_when_MacArrayV2_l157_21 = _zz_when_MacArrayV2_l157_20[7 : 4];
  assign _zz_when_MacArrayV2_l157_22 = (_zz_when_MacArrayV2_l157_21 == 4'b0000);
  assign _zz_when_MacArrayV2_l157_23 = (_zz_when_MacArrayV2_l157_22 ? _zz_when_MacArrayV2_l157_20[3 : 0] : _zz_when_MacArrayV2_l157_21);
  assign when_MacArrayV2_l157_2 = _zz_when_MacArrayV2_l157_23[3];
  always @(*) begin
    if(when_MacArrayV2_l157_2) begin
      _zz_when_MacArrayV2_l230_13 = 3'b000;
    end else begin
      if(when_MacArrayV2_l159_2) begin
        _zz_when_MacArrayV2_l230_13 = 3'b001;
      end else begin
        if(when_MacArrayV2_l161_2) begin
          _zz_when_MacArrayV2_l230_13 = 3'b010;
        end else begin
          if(when_MacArrayV2_l163_2) begin
            _zz_when_MacArrayV2_l230_13 = 3'b011;
          end else begin
            _zz_when_MacArrayV2_l230_13 = 3'b100;
          end
        end
      end
    end
  end

  assign when_MacArrayV2_l159_2 = _zz_when_MacArrayV2_l157_23[2];
  assign when_MacArrayV2_l161_2 = _zz_when_MacArrayV2_l157_23[1];
  assign when_MacArrayV2_l163_2 = _zz_when_MacArrayV2_l157_23[0];
  assign _zz_when_MacArrayV2_l230_14 = (_zz_when_MacArrayV2_l157_22 ? _zz__zz_when_MacArrayV2_l230_14 : _zz__zz_when_MacArrayV2_l230_14_2);
  assign _zz_when_MacArrayV2_l230_15 = (_zz_when_MacArrayV2_l157_19 ? _zz__zz_when_MacArrayV2_l230_15 : _zz__zz_when_MacArrayV2_l230_15_2);
  assign _zz_when_MacArrayV2_l230_16 = (_zz_when_MacArrayV2_l230_12 ? _zz__zz_when_MacArrayV2_l230_16 : _zz__zz_when_MacArrayV2_l230_16_2);
  assign _zz_when_MacArrayV2_l224_7 = (_zz_when_MacArrayV2_l224_6 <<< _zz_when_MacArrayV2_l230_16);
  assign _zz_when_MacArrayV2_l224_8 = (_zz__zz_when_MacArrayV2_l224_8 + _zz__zz_when_MacArrayV2_l224_8_2);
  assign when_MacArrayV2_l224_2 = _zz_when_MacArrayV2_l224_8[10];
  assign _zz_when_MacArrayV2_l230_17 = (_zz__zz_when_MacArrayV2_l230_17 + _zz__zz_when_MacArrayV2_l230_17_2);
  always @(*) begin
    if(when_MacArrayV2_l224_2) begin
      _zz_when_Fp16Ops_l76_12 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l76_12 = _zz_when_MacArrayV2_l224_8[9 : 0];
    end
  end

  assign when_MacArrayV2_l230_2 = (7'h1f <= _zz_when_MacArrayV2_l230_17);
  assign when_MacArrayV2_l233_2 = (_zz_when_MacArrayV2_l230_17 == 7'h0);
  assign _zz_when_Fp16Ops_l76_13 = (((_zz_when_Fp16Ops_l76_10[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_10[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_10[15],15'h0} : _zz_when_Fp16Ops_l76_10);
  assign _zz_when_Fp16Ops_l76_14 = (((scale_regs_2[14 : 10] == 5'h0) && (scale_regs_2[9 : 0] != 10'h0)) ? {scale_regs_2[15],15'h0} : scale_regs_2);
  assign _zz_dequant_fp16_2_1 = (_zz_when_Fp16Ops_l76_13[15] ^ _zz_when_Fp16Ops_l76_14[15]);
  assign _zz_when_Fp16Ops_l78_8 = (_zz_when_Fp16Ops_l76_13[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_9 = (_zz_when_Fp16Ops_l76_14[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_10 = ((_zz_when_Fp16Ops_l76_13[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_13[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_11 = ((_zz_when_Fp16Ops_l76_14[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_14[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_2 = (((_zz_when_Fp16Ops_l76_13[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_13[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_14[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_14[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_2) begin
      _zz_dequant_fp16_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_2) begin
        _zz_dequant_fp16_2 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_2) begin
          _zz_dequant_fp16_2 = {{_zz_dequant_fp16_2_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_2) begin
            _zz_dequant_fp16_2 = {_zz_dequant_fp16_2_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_2) begin
              _zz_dequant_fp16_2 = {{_zz_dequant_fp16_2_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_2) begin
                _zz_dequant_fp16_2 = {_zz_dequant_fp16_2_1,15'h0};
              end else begin
                _zz_dequant_fp16_2 = {{_zz_dequant_fp16_2_1,_zz__zz_dequant_fp16_2},_zz_dequant_fp16_2_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l108_2 = ({1'b1,_zz_when_Fp16Ops_l76_13[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_14[9 : 0]});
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
      _zz_dequant_fp16_2_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_2_2 = _zz_when_Fp16Ops_l121_8[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_2 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_2));
  assign when_Fp16Ops_l130_2 = ($signed(_zz_when_Fp16Ops_l128_2) <= $signed(8'h0));
  assign when_Fp16Ops_l78_2 = ((_zz_when_Fp16Ops_l78_10 && _zz_when_Fp16Ops_l78_9) || (_zz_when_Fp16Ops_l78_8 && _zz_when_Fp16Ops_l78_11));
  assign when_Fp16Ops_l80_2 = (_zz_when_Fp16Ops_l78_10 || _zz_when_Fp16Ops_l78_11);
  assign when_Fp16Ops_l82_2 = (_zz_when_Fp16Ops_l78_8 || _zz_when_Fp16Ops_l78_9);
  assign dequant_fp16_2 = _zz_dequant_fp16_2;
  assign _zz_when_Fp16Ops_l76_16 = accum_int_3[31];
  assign _zz_when_MacArrayV2_l224_9 = (_zz_when_Fp16Ops_l76_16 ? _zz__zz_when_MacArrayV2_l224_9 : accum_int_3);
  assign when_MacArrayV2_l203_3 = ($signed(accum_int_3) == $signed(32'h0));
  always @(*) begin
    if(when_MacArrayV2_l203_3) begin
      _zz_when_Fp16Ops_l76_15 = 16'h0;
    end else begin
      if(when_MacArrayV2_l230_3) begin
        _zz_when_Fp16Ops_l76_15 = {{_zz_when_Fp16Ops_l76_16,5'h1f},10'h0};
      end else begin
        if(when_MacArrayV2_l233_3) begin
          _zz_when_Fp16Ops_l76_15 = {_zz_when_Fp16Ops_l76_16,15'h0};
        end else begin
          _zz_when_Fp16Ops_l76_15 = {{_zz_when_Fp16Ops_l76_16,_zz_when_MacArrayV2_l230_23[4 : 0]},_zz_when_Fp16Ops_l76_17};
        end
      end
    end
  end

  assign _zz_when_MacArrayV2_l157_24 = _zz_when_MacArrayV2_l224_9[31 : 16];
  assign _zz_when_MacArrayV2_l230_18 = (_zz_when_MacArrayV2_l157_24 == 16'h0);
  assign _zz_when_MacArrayV2_l157_25 = (_zz_when_MacArrayV2_l230_18 ? _zz_when_MacArrayV2_l224_9[15 : 0] : _zz_when_MacArrayV2_l157_24);
  assign _zz_when_MacArrayV2_l157_26 = _zz_when_MacArrayV2_l157_25[15 : 8];
  assign _zz_when_MacArrayV2_l157_27 = (_zz_when_MacArrayV2_l157_26 == 8'h0);
  assign _zz_when_MacArrayV2_l157_28 = (_zz_when_MacArrayV2_l157_27 ? _zz_when_MacArrayV2_l157_25[7 : 0] : _zz_when_MacArrayV2_l157_26);
  assign _zz_when_MacArrayV2_l157_29 = _zz_when_MacArrayV2_l157_28[7 : 4];
  assign _zz_when_MacArrayV2_l157_30 = (_zz_when_MacArrayV2_l157_29 == 4'b0000);
  assign _zz_when_MacArrayV2_l157_31 = (_zz_when_MacArrayV2_l157_30 ? _zz_when_MacArrayV2_l157_28[3 : 0] : _zz_when_MacArrayV2_l157_29);
  assign when_MacArrayV2_l157_3 = _zz_when_MacArrayV2_l157_31[3];
  always @(*) begin
    if(when_MacArrayV2_l157_3) begin
      _zz_when_MacArrayV2_l230_19 = 3'b000;
    end else begin
      if(when_MacArrayV2_l159_3) begin
        _zz_when_MacArrayV2_l230_19 = 3'b001;
      end else begin
        if(when_MacArrayV2_l161_3) begin
          _zz_when_MacArrayV2_l230_19 = 3'b010;
        end else begin
          if(when_MacArrayV2_l163_3) begin
            _zz_when_MacArrayV2_l230_19 = 3'b011;
          end else begin
            _zz_when_MacArrayV2_l230_19 = 3'b100;
          end
        end
      end
    end
  end

  assign when_MacArrayV2_l159_3 = _zz_when_MacArrayV2_l157_31[2];
  assign when_MacArrayV2_l161_3 = _zz_when_MacArrayV2_l157_31[1];
  assign when_MacArrayV2_l163_3 = _zz_when_MacArrayV2_l157_31[0];
  assign _zz_when_MacArrayV2_l230_20 = (_zz_when_MacArrayV2_l157_30 ? _zz__zz_when_MacArrayV2_l230_20 : _zz__zz_when_MacArrayV2_l230_20_2);
  assign _zz_when_MacArrayV2_l230_21 = (_zz_when_MacArrayV2_l157_27 ? _zz__zz_when_MacArrayV2_l230_21 : _zz__zz_when_MacArrayV2_l230_21_2);
  assign _zz_when_MacArrayV2_l230_22 = (_zz_when_MacArrayV2_l230_18 ? _zz__zz_when_MacArrayV2_l230_22 : _zz__zz_when_MacArrayV2_l230_22_2);
  assign _zz_when_MacArrayV2_l224_10 = (_zz_when_MacArrayV2_l224_9 <<< _zz_when_MacArrayV2_l230_22);
  assign _zz_when_MacArrayV2_l224_11 = (_zz__zz_when_MacArrayV2_l224_11 + _zz__zz_when_MacArrayV2_l224_11_2);
  assign when_MacArrayV2_l224_3 = _zz_when_MacArrayV2_l224_11[10];
  assign _zz_when_MacArrayV2_l230_23 = (_zz__zz_when_MacArrayV2_l230_23 + _zz__zz_when_MacArrayV2_l230_23_2);
  always @(*) begin
    if(when_MacArrayV2_l224_3) begin
      _zz_when_Fp16Ops_l76_17 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l76_17 = _zz_when_MacArrayV2_l224_11[9 : 0];
    end
  end

  assign when_MacArrayV2_l230_3 = (7'h1f <= _zz_when_MacArrayV2_l230_23);
  assign when_MacArrayV2_l233_3 = (_zz_when_MacArrayV2_l230_23 == 7'h0);
  assign _zz_when_Fp16Ops_l76_18 = (((_zz_when_Fp16Ops_l76_15[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_15[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_15[15],15'h0} : _zz_when_Fp16Ops_l76_15);
  assign _zz_when_Fp16Ops_l76_19 = (((scale_regs_3[14 : 10] == 5'h0) && (scale_regs_3[9 : 0] != 10'h0)) ? {scale_regs_3[15],15'h0} : scale_regs_3);
  assign _zz_dequant_fp16_3_1 = (_zz_when_Fp16Ops_l76_18[15] ^ _zz_when_Fp16Ops_l76_19[15]);
  assign _zz_when_Fp16Ops_l78_12 = (_zz_when_Fp16Ops_l76_18[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_13 = (_zz_when_Fp16Ops_l76_19[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_14 = ((_zz_when_Fp16Ops_l76_18[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_18[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_15 = ((_zz_when_Fp16Ops_l76_19[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_19[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_3 = (((_zz_when_Fp16Ops_l76_18[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_18[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_19[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_19[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_3) begin
      _zz_dequant_fp16_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_3) begin
        _zz_dequant_fp16_3 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_3) begin
          _zz_dequant_fp16_3 = {{_zz_dequant_fp16_3_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_3) begin
            _zz_dequant_fp16_3 = {_zz_dequant_fp16_3_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_3) begin
              _zz_dequant_fp16_3 = {{_zz_dequant_fp16_3_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_3) begin
                _zz_dequant_fp16_3 = {_zz_dequant_fp16_3_1,15'h0};
              end else begin
                _zz_dequant_fp16_3 = {{_zz_dequant_fp16_3_1,_zz__zz_dequant_fp16_3},_zz_dequant_fp16_3_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l108_3 = ({1'b1,_zz_when_Fp16Ops_l76_18[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_19[9 : 0]});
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
      _zz_dequant_fp16_3_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_3_2 = _zz_when_Fp16Ops_l121_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_3 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_3));
  assign when_Fp16Ops_l130_3 = ($signed(_zz_when_Fp16Ops_l128_3) <= $signed(8'h0));
  assign when_Fp16Ops_l78_3 = ((_zz_when_Fp16Ops_l78_14 && _zz_when_Fp16Ops_l78_13) || (_zz_when_Fp16Ops_l78_12 && _zz_when_Fp16Ops_l78_15));
  assign when_Fp16Ops_l80_3 = (_zz_when_Fp16Ops_l78_14 || _zz_when_Fp16Ops_l78_15);
  assign when_Fp16Ops_l82_3 = (_zz_when_Fp16Ops_l78_12 || _zz_when_Fp16Ops_l78_13);
  assign dequant_fp16_3 = _zz_dequant_fp16_3;
  assign _zz_when_Fp16Ops_l76_21 = accum_int_4[31];
  assign _zz_when_MacArrayV2_l224_12 = (_zz_when_Fp16Ops_l76_21 ? _zz__zz_when_MacArrayV2_l224_12 : accum_int_4);
  assign when_MacArrayV2_l203_4 = ($signed(accum_int_4) == $signed(32'h0));
  always @(*) begin
    if(when_MacArrayV2_l203_4) begin
      _zz_when_Fp16Ops_l76_20 = 16'h0;
    end else begin
      if(when_MacArrayV2_l230_4) begin
        _zz_when_Fp16Ops_l76_20 = {{_zz_when_Fp16Ops_l76_21,5'h1f},10'h0};
      end else begin
        if(when_MacArrayV2_l233_4) begin
          _zz_when_Fp16Ops_l76_20 = {_zz_when_Fp16Ops_l76_21,15'h0};
        end else begin
          _zz_when_Fp16Ops_l76_20 = {{_zz_when_Fp16Ops_l76_21,_zz_when_MacArrayV2_l230_29[4 : 0]},_zz_when_Fp16Ops_l76_22};
        end
      end
    end
  end

  assign _zz_when_MacArrayV2_l157_32 = _zz_when_MacArrayV2_l224_12[31 : 16];
  assign _zz_when_MacArrayV2_l230_24 = (_zz_when_MacArrayV2_l157_32 == 16'h0);
  assign _zz_when_MacArrayV2_l157_33 = (_zz_when_MacArrayV2_l230_24 ? _zz_when_MacArrayV2_l224_12[15 : 0] : _zz_when_MacArrayV2_l157_32);
  assign _zz_when_MacArrayV2_l157_34 = _zz_when_MacArrayV2_l157_33[15 : 8];
  assign _zz_when_MacArrayV2_l157_35 = (_zz_when_MacArrayV2_l157_34 == 8'h0);
  assign _zz_when_MacArrayV2_l157_36 = (_zz_when_MacArrayV2_l157_35 ? _zz_when_MacArrayV2_l157_33[7 : 0] : _zz_when_MacArrayV2_l157_34);
  assign _zz_when_MacArrayV2_l157_37 = _zz_when_MacArrayV2_l157_36[7 : 4];
  assign _zz_when_MacArrayV2_l157_38 = (_zz_when_MacArrayV2_l157_37 == 4'b0000);
  assign _zz_when_MacArrayV2_l157_39 = (_zz_when_MacArrayV2_l157_38 ? _zz_when_MacArrayV2_l157_36[3 : 0] : _zz_when_MacArrayV2_l157_37);
  assign when_MacArrayV2_l157_4 = _zz_when_MacArrayV2_l157_39[3];
  always @(*) begin
    if(when_MacArrayV2_l157_4) begin
      _zz_when_MacArrayV2_l230_25 = 3'b000;
    end else begin
      if(when_MacArrayV2_l159_4) begin
        _zz_when_MacArrayV2_l230_25 = 3'b001;
      end else begin
        if(when_MacArrayV2_l161_4) begin
          _zz_when_MacArrayV2_l230_25 = 3'b010;
        end else begin
          if(when_MacArrayV2_l163_4) begin
            _zz_when_MacArrayV2_l230_25 = 3'b011;
          end else begin
            _zz_when_MacArrayV2_l230_25 = 3'b100;
          end
        end
      end
    end
  end

  assign when_MacArrayV2_l159_4 = _zz_when_MacArrayV2_l157_39[2];
  assign when_MacArrayV2_l161_4 = _zz_when_MacArrayV2_l157_39[1];
  assign when_MacArrayV2_l163_4 = _zz_when_MacArrayV2_l157_39[0];
  assign _zz_when_MacArrayV2_l230_26 = (_zz_when_MacArrayV2_l157_38 ? _zz__zz_when_MacArrayV2_l230_26 : _zz__zz_when_MacArrayV2_l230_26_2);
  assign _zz_when_MacArrayV2_l230_27 = (_zz_when_MacArrayV2_l157_35 ? _zz__zz_when_MacArrayV2_l230_27 : _zz__zz_when_MacArrayV2_l230_27_2);
  assign _zz_when_MacArrayV2_l230_28 = (_zz_when_MacArrayV2_l230_24 ? _zz__zz_when_MacArrayV2_l230_28 : _zz__zz_when_MacArrayV2_l230_28_2);
  assign _zz_when_MacArrayV2_l224_13 = (_zz_when_MacArrayV2_l224_12 <<< _zz_when_MacArrayV2_l230_28);
  assign _zz_when_MacArrayV2_l224_14 = (_zz__zz_when_MacArrayV2_l224_14 + _zz__zz_when_MacArrayV2_l224_14_2);
  assign when_MacArrayV2_l224_4 = _zz_when_MacArrayV2_l224_14[10];
  assign _zz_when_MacArrayV2_l230_29 = (_zz__zz_when_MacArrayV2_l230_29 + _zz__zz_when_MacArrayV2_l230_29_2);
  always @(*) begin
    if(when_MacArrayV2_l224_4) begin
      _zz_when_Fp16Ops_l76_22 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l76_22 = _zz_when_MacArrayV2_l224_14[9 : 0];
    end
  end

  assign when_MacArrayV2_l230_4 = (7'h1f <= _zz_when_MacArrayV2_l230_29);
  assign when_MacArrayV2_l233_4 = (_zz_when_MacArrayV2_l230_29 == 7'h0);
  assign _zz_when_Fp16Ops_l76_23 = (((_zz_when_Fp16Ops_l76_20[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_20[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_20[15],15'h0} : _zz_when_Fp16Ops_l76_20);
  assign _zz_when_Fp16Ops_l76_24 = (((scale_regs_4[14 : 10] == 5'h0) && (scale_regs_4[9 : 0] != 10'h0)) ? {scale_regs_4[15],15'h0} : scale_regs_4);
  assign _zz_dequant_fp16_4_1 = (_zz_when_Fp16Ops_l76_23[15] ^ _zz_when_Fp16Ops_l76_24[15]);
  assign _zz_when_Fp16Ops_l78_16 = (_zz_when_Fp16Ops_l76_23[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_17 = (_zz_when_Fp16Ops_l76_24[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_18 = ((_zz_when_Fp16Ops_l76_23[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_23[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_19 = ((_zz_when_Fp16Ops_l76_24[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_24[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_4 = (((_zz_when_Fp16Ops_l76_23[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_23[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_24[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_24[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_4) begin
      _zz_dequant_fp16_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_4) begin
        _zz_dequant_fp16_4 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_4) begin
          _zz_dequant_fp16_4 = {{_zz_dequant_fp16_4_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_4) begin
            _zz_dequant_fp16_4 = {_zz_dequant_fp16_4_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_4) begin
              _zz_dequant_fp16_4 = {{_zz_dequant_fp16_4_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_4) begin
                _zz_dequant_fp16_4 = {_zz_dequant_fp16_4_1,15'h0};
              end else begin
                _zz_dequant_fp16_4 = {{_zz_dequant_fp16_4_1,_zz__zz_dequant_fp16_4},_zz_dequant_fp16_4_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l108_4 = ({1'b1,_zz_when_Fp16Ops_l76_23[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_24[9 : 0]});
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
      _zz_dequant_fp16_4_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_4_2 = _zz_when_Fp16Ops_l121_14[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_4 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_4));
  assign when_Fp16Ops_l130_4 = ($signed(_zz_when_Fp16Ops_l128_4) <= $signed(8'h0));
  assign when_Fp16Ops_l78_4 = ((_zz_when_Fp16Ops_l78_18 && _zz_when_Fp16Ops_l78_17) || (_zz_when_Fp16Ops_l78_16 && _zz_when_Fp16Ops_l78_19));
  assign when_Fp16Ops_l80_4 = (_zz_when_Fp16Ops_l78_18 || _zz_when_Fp16Ops_l78_19);
  assign when_Fp16Ops_l82_4 = (_zz_when_Fp16Ops_l78_16 || _zz_when_Fp16Ops_l78_17);
  assign dequant_fp16_4 = _zz_dequant_fp16_4;
  assign _zz_when_Fp16Ops_l76_26 = accum_int_5[31];
  assign _zz_when_MacArrayV2_l224_15 = (_zz_when_Fp16Ops_l76_26 ? _zz__zz_when_MacArrayV2_l224_15 : accum_int_5);
  assign when_MacArrayV2_l203_5 = ($signed(accum_int_5) == $signed(32'h0));
  always @(*) begin
    if(when_MacArrayV2_l203_5) begin
      _zz_when_Fp16Ops_l76_25 = 16'h0;
    end else begin
      if(when_MacArrayV2_l230_5) begin
        _zz_when_Fp16Ops_l76_25 = {{_zz_when_Fp16Ops_l76_26,5'h1f},10'h0};
      end else begin
        if(when_MacArrayV2_l233_5) begin
          _zz_when_Fp16Ops_l76_25 = {_zz_when_Fp16Ops_l76_26,15'h0};
        end else begin
          _zz_when_Fp16Ops_l76_25 = {{_zz_when_Fp16Ops_l76_26,_zz_when_MacArrayV2_l230_35[4 : 0]},_zz_when_Fp16Ops_l76_27};
        end
      end
    end
  end

  assign _zz_when_MacArrayV2_l157_40 = _zz_when_MacArrayV2_l224_15[31 : 16];
  assign _zz_when_MacArrayV2_l230_30 = (_zz_when_MacArrayV2_l157_40 == 16'h0);
  assign _zz_when_MacArrayV2_l157_41 = (_zz_when_MacArrayV2_l230_30 ? _zz_when_MacArrayV2_l224_15[15 : 0] : _zz_when_MacArrayV2_l157_40);
  assign _zz_when_MacArrayV2_l157_42 = _zz_when_MacArrayV2_l157_41[15 : 8];
  assign _zz_when_MacArrayV2_l157_43 = (_zz_when_MacArrayV2_l157_42 == 8'h0);
  assign _zz_when_MacArrayV2_l157_44 = (_zz_when_MacArrayV2_l157_43 ? _zz_when_MacArrayV2_l157_41[7 : 0] : _zz_when_MacArrayV2_l157_42);
  assign _zz_when_MacArrayV2_l157_45 = _zz_when_MacArrayV2_l157_44[7 : 4];
  assign _zz_when_MacArrayV2_l157_46 = (_zz_when_MacArrayV2_l157_45 == 4'b0000);
  assign _zz_when_MacArrayV2_l157_47 = (_zz_when_MacArrayV2_l157_46 ? _zz_when_MacArrayV2_l157_44[3 : 0] : _zz_when_MacArrayV2_l157_45);
  assign when_MacArrayV2_l157_5 = _zz_when_MacArrayV2_l157_47[3];
  always @(*) begin
    if(when_MacArrayV2_l157_5) begin
      _zz_when_MacArrayV2_l230_31 = 3'b000;
    end else begin
      if(when_MacArrayV2_l159_5) begin
        _zz_when_MacArrayV2_l230_31 = 3'b001;
      end else begin
        if(when_MacArrayV2_l161_5) begin
          _zz_when_MacArrayV2_l230_31 = 3'b010;
        end else begin
          if(when_MacArrayV2_l163_5) begin
            _zz_when_MacArrayV2_l230_31 = 3'b011;
          end else begin
            _zz_when_MacArrayV2_l230_31 = 3'b100;
          end
        end
      end
    end
  end

  assign when_MacArrayV2_l159_5 = _zz_when_MacArrayV2_l157_47[2];
  assign when_MacArrayV2_l161_5 = _zz_when_MacArrayV2_l157_47[1];
  assign when_MacArrayV2_l163_5 = _zz_when_MacArrayV2_l157_47[0];
  assign _zz_when_MacArrayV2_l230_32 = (_zz_when_MacArrayV2_l157_46 ? _zz__zz_when_MacArrayV2_l230_32 : _zz__zz_when_MacArrayV2_l230_32_2);
  assign _zz_when_MacArrayV2_l230_33 = (_zz_when_MacArrayV2_l157_43 ? _zz__zz_when_MacArrayV2_l230_33 : _zz__zz_when_MacArrayV2_l230_33_2);
  assign _zz_when_MacArrayV2_l230_34 = (_zz_when_MacArrayV2_l230_30 ? _zz__zz_when_MacArrayV2_l230_34 : _zz__zz_when_MacArrayV2_l230_34_2);
  assign _zz_when_MacArrayV2_l224_16 = (_zz_when_MacArrayV2_l224_15 <<< _zz_when_MacArrayV2_l230_34);
  assign _zz_when_MacArrayV2_l224_17 = (_zz__zz_when_MacArrayV2_l224_17 + _zz__zz_when_MacArrayV2_l224_17_2);
  assign when_MacArrayV2_l224_5 = _zz_when_MacArrayV2_l224_17[10];
  assign _zz_when_MacArrayV2_l230_35 = (_zz__zz_when_MacArrayV2_l230_35 + _zz__zz_when_MacArrayV2_l230_35_2);
  always @(*) begin
    if(when_MacArrayV2_l224_5) begin
      _zz_when_Fp16Ops_l76_27 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l76_27 = _zz_when_MacArrayV2_l224_17[9 : 0];
    end
  end

  assign when_MacArrayV2_l230_5 = (7'h1f <= _zz_when_MacArrayV2_l230_35);
  assign when_MacArrayV2_l233_5 = (_zz_when_MacArrayV2_l230_35 == 7'h0);
  assign _zz_when_Fp16Ops_l76_28 = (((_zz_when_Fp16Ops_l76_25[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_25[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_25[15],15'h0} : _zz_when_Fp16Ops_l76_25);
  assign _zz_when_Fp16Ops_l76_29 = (((scale_regs_5[14 : 10] == 5'h0) && (scale_regs_5[9 : 0] != 10'h0)) ? {scale_regs_5[15],15'h0} : scale_regs_5);
  assign _zz_dequant_fp16_5_1 = (_zz_when_Fp16Ops_l76_28[15] ^ _zz_when_Fp16Ops_l76_29[15]);
  assign _zz_when_Fp16Ops_l78_20 = (_zz_when_Fp16Ops_l76_28[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_21 = (_zz_when_Fp16Ops_l76_29[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_22 = ((_zz_when_Fp16Ops_l76_28[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_28[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_23 = ((_zz_when_Fp16Ops_l76_29[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_29[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_5 = (((_zz_when_Fp16Ops_l76_28[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_28[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_29[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_29[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_5) begin
      _zz_dequant_fp16_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_5) begin
        _zz_dequant_fp16_5 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_5) begin
          _zz_dequant_fp16_5 = {{_zz_dequant_fp16_5_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_5) begin
            _zz_dequant_fp16_5 = {_zz_dequant_fp16_5_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_5) begin
              _zz_dequant_fp16_5 = {{_zz_dequant_fp16_5_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_5) begin
                _zz_dequant_fp16_5 = {_zz_dequant_fp16_5_1,15'h0};
              end else begin
                _zz_dequant_fp16_5 = {{_zz_dequant_fp16_5_1,_zz__zz_dequant_fp16_5},_zz_dequant_fp16_5_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l108_5 = ({1'b1,_zz_when_Fp16Ops_l76_28[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_29[9 : 0]});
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
      _zz_dequant_fp16_5_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_5_2 = _zz_when_Fp16Ops_l121_17[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_5 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_5));
  assign when_Fp16Ops_l130_5 = ($signed(_zz_when_Fp16Ops_l128_5) <= $signed(8'h0));
  assign when_Fp16Ops_l78_5 = ((_zz_when_Fp16Ops_l78_22 && _zz_when_Fp16Ops_l78_21) || (_zz_when_Fp16Ops_l78_20 && _zz_when_Fp16Ops_l78_23));
  assign when_Fp16Ops_l80_5 = (_zz_when_Fp16Ops_l78_22 || _zz_when_Fp16Ops_l78_23);
  assign when_Fp16Ops_l82_5 = (_zz_when_Fp16Ops_l78_20 || _zz_when_Fp16Ops_l78_21);
  assign dequant_fp16_5 = _zz_dequant_fp16_5;
  assign _zz_when_Fp16Ops_l76_31 = accum_int_6[31];
  assign _zz_when_MacArrayV2_l224_18 = (_zz_when_Fp16Ops_l76_31 ? _zz__zz_when_MacArrayV2_l224_18 : accum_int_6);
  assign when_MacArrayV2_l203_6 = ($signed(accum_int_6) == $signed(32'h0));
  always @(*) begin
    if(when_MacArrayV2_l203_6) begin
      _zz_when_Fp16Ops_l76_30 = 16'h0;
    end else begin
      if(when_MacArrayV2_l230_6) begin
        _zz_when_Fp16Ops_l76_30 = {{_zz_when_Fp16Ops_l76_31,5'h1f},10'h0};
      end else begin
        if(when_MacArrayV2_l233_6) begin
          _zz_when_Fp16Ops_l76_30 = {_zz_when_Fp16Ops_l76_31,15'h0};
        end else begin
          _zz_when_Fp16Ops_l76_30 = {{_zz_when_Fp16Ops_l76_31,_zz_when_MacArrayV2_l230_41[4 : 0]},_zz_when_Fp16Ops_l76_32};
        end
      end
    end
  end

  assign _zz_when_MacArrayV2_l157_48 = _zz_when_MacArrayV2_l224_18[31 : 16];
  assign _zz_when_MacArrayV2_l230_36 = (_zz_when_MacArrayV2_l157_48 == 16'h0);
  assign _zz_when_MacArrayV2_l157_49 = (_zz_when_MacArrayV2_l230_36 ? _zz_when_MacArrayV2_l224_18[15 : 0] : _zz_when_MacArrayV2_l157_48);
  assign _zz_when_MacArrayV2_l157_50 = _zz_when_MacArrayV2_l157_49[15 : 8];
  assign _zz_when_MacArrayV2_l157_51 = (_zz_when_MacArrayV2_l157_50 == 8'h0);
  assign _zz_when_MacArrayV2_l157_52 = (_zz_when_MacArrayV2_l157_51 ? _zz_when_MacArrayV2_l157_49[7 : 0] : _zz_when_MacArrayV2_l157_50);
  assign _zz_when_MacArrayV2_l157_53 = _zz_when_MacArrayV2_l157_52[7 : 4];
  assign _zz_when_MacArrayV2_l157_54 = (_zz_when_MacArrayV2_l157_53 == 4'b0000);
  assign _zz_when_MacArrayV2_l157_55 = (_zz_when_MacArrayV2_l157_54 ? _zz_when_MacArrayV2_l157_52[3 : 0] : _zz_when_MacArrayV2_l157_53);
  assign when_MacArrayV2_l157_6 = _zz_when_MacArrayV2_l157_55[3];
  always @(*) begin
    if(when_MacArrayV2_l157_6) begin
      _zz_when_MacArrayV2_l230_37 = 3'b000;
    end else begin
      if(when_MacArrayV2_l159_6) begin
        _zz_when_MacArrayV2_l230_37 = 3'b001;
      end else begin
        if(when_MacArrayV2_l161_6) begin
          _zz_when_MacArrayV2_l230_37 = 3'b010;
        end else begin
          if(when_MacArrayV2_l163_6) begin
            _zz_when_MacArrayV2_l230_37 = 3'b011;
          end else begin
            _zz_when_MacArrayV2_l230_37 = 3'b100;
          end
        end
      end
    end
  end

  assign when_MacArrayV2_l159_6 = _zz_when_MacArrayV2_l157_55[2];
  assign when_MacArrayV2_l161_6 = _zz_when_MacArrayV2_l157_55[1];
  assign when_MacArrayV2_l163_6 = _zz_when_MacArrayV2_l157_55[0];
  assign _zz_when_MacArrayV2_l230_38 = (_zz_when_MacArrayV2_l157_54 ? _zz__zz_when_MacArrayV2_l230_38 : _zz__zz_when_MacArrayV2_l230_38_2);
  assign _zz_when_MacArrayV2_l230_39 = (_zz_when_MacArrayV2_l157_51 ? _zz__zz_when_MacArrayV2_l230_39 : _zz__zz_when_MacArrayV2_l230_39_2);
  assign _zz_when_MacArrayV2_l230_40 = (_zz_when_MacArrayV2_l230_36 ? _zz__zz_when_MacArrayV2_l230_40 : _zz__zz_when_MacArrayV2_l230_40_2);
  assign _zz_when_MacArrayV2_l224_19 = (_zz_when_MacArrayV2_l224_18 <<< _zz_when_MacArrayV2_l230_40);
  assign _zz_when_MacArrayV2_l224_20 = (_zz__zz_when_MacArrayV2_l224_20 + _zz__zz_when_MacArrayV2_l224_20_2);
  assign when_MacArrayV2_l224_6 = _zz_when_MacArrayV2_l224_20[10];
  assign _zz_when_MacArrayV2_l230_41 = (_zz__zz_when_MacArrayV2_l230_41 + _zz__zz_when_MacArrayV2_l230_41_2);
  always @(*) begin
    if(when_MacArrayV2_l224_6) begin
      _zz_when_Fp16Ops_l76_32 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l76_32 = _zz_when_MacArrayV2_l224_20[9 : 0];
    end
  end

  assign when_MacArrayV2_l230_6 = (7'h1f <= _zz_when_MacArrayV2_l230_41);
  assign when_MacArrayV2_l233_6 = (_zz_when_MacArrayV2_l230_41 == 7'h0);
  assign _zz_when_Fp16Ops_l76_33 = (((_zz_when_Fp16Ops_l76_30[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_30[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_30[15],15'h0} : _zz_when_Fp16Ops_l76_30);
  assign _zz_when_Fp16Ops_l76_34 = (((scale_regs_6[14 : 10] == 5'h0) && (scale_regs_6[9 : 0] != 10'h0)) ? {scale_regs_6[15],15'h0} : scale_regs_6);
  assign _zz_dequant_fp16_6_1 = (_zz_when_Fp16Ops_l76_33[15] ^ _zz_when_Fp16Ops_l76_34[15]);
  assign _zz_when_Fp16Ops_l78_24 = (_zz_when_Fp16Ops_l76_33[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_25 = (_zz_when_Fp16Ops_l76_34[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_26 = ((_zz_when_Fp16Ops_l76_33[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_33[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_27 = ((_zz_when_Fp16Ops_l76_34[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_34[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_6 = (((_zz_when_Fp16Ops_l76_33[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_33[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_34[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_34[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_6) begin
      _zz_dequant_fp16_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_6) begin
        _zz_dequant_fp16_6 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_6) begin
          _zz_dequant_fp16_6 = {{_zz_dequant_fp16_6_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_6) begin
            _zz_dequant_fp16_6 = {_zz_dequant_fp16_6_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_6) begin
              _zz_dequant_fp16_6 = {{_zz_dequant_fp16_6_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_6) begin
                _zz_dequant_fp16_6 = {_zz_dequant_fp16_6_1,15'h0};
              end else begin
                _zz_dequant_fp16_6 = {{_zz_dequant_fp16_6_1,_zz__zz_dequant_fp16_6},_zz_dequant_fp16_6_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l108_6 = ({1'b1,_zz_when_Fp16Ops_l76_33[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_34[9 : 0]});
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
      _zz_dequant_fp16_6_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_6_2 = _zz_when_Fp16Ops_l121_20[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_6 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_6));
  assign when_Fp16Ops_l130_6 = ($signed(_zz_when_Fp16Ops_l128_6) <= $signed(8'h0));
  assign when_Fp16Ops_l78_6 = ((_zz_when_Fp16Ops_l78_26 && _zz_when_Fp16Ops_l78_25) || (_zz_when_Fp16Ops_l78_24 && _zz_when_Fp16Ops_l78_27));
  assign when_Fp16Ops_l80_6 = (_zz_when_Fp16Ops_l78_26 || _zz_when_Fp16Ops_l78_27);
  assign when_Fp16Ops_l82_6 = (_zz_when_Fp16Ops_l78_24 || _zz_when_Fp16Ops_l78_25);
  assign dequant_fp16_6 = _zz_dequant_fp16_6;
  assign _zz_when_Fp16Ops_l76_36 = accum_int_7[31];
  assign _zz_when_MacArrayV2_l224_21 = (_zz_when_Fp16Ops_l76_36 ? _zz__zz_when_MacArrayV2_l224_21 : accum_int_7);
  assign when_MacArrayV2_l203_7 = ($signed(accum_int_7) == $signed(32'h0));
  always @(*) begin
    if(when_MacArrayV2_l203_7) begin
      _zz_when_Fp16Ops_l76_35 = 16'h0;
    end else begin
      if(when_MacArrayV2_l230_7) begin
        _zz_when_Fp16Ops_l76_35 = {{_zz_when_Fp16Ops_l76_36,5'h1f},10'h0};
      end else begin
        if(when_MacArrayV2_l233_7) begin
          _zz_when_Fp16Ops_l76_35 = {_zz_when_Fp16Ops_l76_36,15'h0};
        end else begin
          _zz_when_Fp16Ops_l76_35 = {{_zz_when_Fp16Ops_l76_36,_zz_when_MacArrayV2_l230_47[4 : 0]},_zz_when_Fp16Ops_l76_37};
        end
      end
    end
  end

  assign _zz_when_MacArrayV2_l157_56 = _zz_when_MacArrayV2_l224_21[31 : 16];
  assign _zz_when_MacArrayV2_l230_42 = (_zz_when_MacArrayV2_l157_56 == 16'h0);
  assign _zz_when_MacArrayV2_l157_57 = (_zz_when_MacArrayV2_l230_42 ? _zz_when_MacArrayV2_l224_21[15 : 0] : _zz_when_MacArrayV2_l157_56);
  assign _zz_when_MacArrayV2_l157_58 = _zz_when_MacArrayV2_l157_57[15 : 8];
  assign _zz_when_MacArrayV2_l157_59 = (_zz_when_MacArrayV2_l157_58 == 8'h0);
  assign _zz_when_MacArrayV2_l157_60 = (_zz_when_MacArrayV2_l157_59 ? _zz_when_MacArrayV2_l157_57[7 : 0] : _zz_when_MacArrayV2_l157_58);
  assign _zz_when_MacArrayV2_l157_61 = _zz_when_MacArrayV2_l157_60[7 : 4];
  assign _zz_when_MacArrayV2_l157_62 = (_zz_when_MacArrayV2_l157_61 == 4'b0000);
  assign _zz_when_MacArrayV2_l157_63 = (_zz_when_MacArrayV2_l157_62 ? _zz_when_MacArrayV2_l157_60[3 : 0] : _zz_when_MacArrayV2_l157_61);
  assign when_MacArrayV2_l157_7 = _zz_when_MacArrayV2_l157_63[3];
  always @(*) begin
    if(when_MacArrayV2_l157_7) begin
      _zz_when_MacArrayV2_l230_43 = 3'b000;
    end else begin
      if(when_MacArrayV2_l159_7) begin
        _zz_when_MacArrayV2_l230_43 = 3'b001;
      end else begin
        if(when_MacArrayV2_l161_7) begin
          _zz_when_MacArrayV2_l230_43 = 3'b010;
        end else begin
          if(when_MacArrayV2_l163_7) begin
            _zz_when_MacArrayV2_l230_43 = 3'b011;
          end else begin
            _zz_when_MacArrayV2_l230_43 = 3'b100;
          end
        end
      end
    end
  end

  assign when_MacArrayV2_l159_7 = _zz_when_MacArrayV2_l157_63[2];
  assign when_MacArrayV2_l161_7 = _zz_when_MacArrayV2_l157_63[1];
  assign when_MacArrayV2_l163_7 = _zz_when_MacArrayV2_l157_63[0];
  assign _zz_when_MacArrayV2_l230_44 = (_zz_when_MacArrayV2_l157_62 ? _zz__zz_when_MacArrayV2_l230_44 : _zz__zz_when_MacArrayV2_l230_44_2);
  assign _zz_when_MacArrayV2_l230_45 = (_zz_when_MacArrayV2_l157_59 ? _zz__zz_when_MacArrayV2_l230_45 : _zz__zz_when_MacArrayV2_l230_45_2);
  assign _zz_when_MacArrayV2_l230_46 = (_zz_when_MacArrayV2_l230_42 ? _zz__zz_when_MacArrayV2_l230_46 : _zz__zz_when_MacArrayV2_l230_46_2);
  assign _zz_when_MacArrayV2_l224_22 = (_zz_when_MacArrayV2_l224_21 <<< _zz_when_MacArrayV2_l230_46);
  assign _zz_when_MacArrayV2_l224_23 = (_zz__zz_when_MacArrayV2_l224_23 + _zz__zz_when_MacArrayV2_l224_23_2);
  assign when_MacArrayV2_l224_7 = _zz_when_MacArrayV2_l224_23[10];
  assign _zz_when_MacArrayV2_l230_47 = (_zz__zz_when_MacArrayV2_l230_47 + _zz__zz_when_MacArrayV2_l230_47_2);
  always @(*) begin
    if(when_MacArrayV2_l224_7) begin
      _zz_when_Fp16Ops_l76_37 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l76_37 = _zz_when_MacArrayV2_l224_23[9 : 0];
    end
  end

  assign when_MacArrayV2_l230_7 = (7'h1f <= _zz_when_MacArrayV2_l230_47);
  assign when_MacArrayV2_l233_7 = (_zz_when_MacArrayV2_l230_47 == 7'h0);
  assign _zz_when_Fp16Ops_l76_38 = (((_zz_when_Fp16Ops_l76_35[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_35[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_35[15],15'h0} : _zz_when_Fp16Ops_l76_35);
  assign _zz_when_Fp16Ops_l76_39 = (((scale_regs_7[14 : 10] == 5'h0) && (scale_regs_7[9 : 0] != 10'h0)) ? {scale_regs_7[15],15'h0} : scale_regs_7);
  assign _zz_dequant_fp16_7_1 = (_zz_when_Fp16Ops_l76_38[15] ^ _zz_when_Fp16Ops_l76_39[15]);
  assign _zz_when_Fp16Ops_l78_28 = (_zz_when_Fp16Ops_l76_38[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_29 = (_zz_when_Fp16Ops_l76_39[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_30 = ((_zz_when_Fp16Ops_l76_38[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_38[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_31 = ((_zz_when_Fp16Ops_l76_39[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_39[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_7 = (((_zz_when_Fp16Ops_l76_38[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_38[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_39[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_39[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_7) begin
      _zz_dequant_fp16_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_7) begin
        _zz_dequant_fp16_7 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_7) begin
          _zz_dequant_fp16_7 = {{_zz_dequant_fp16_7_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_7) begin
            _zz_dequant_fp16_7 = {_zz_dequant_fp16_7_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_7) begin
              _zz_dequant_fp16_7 = {{_zz_dequant_fp16_7_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_7) begin
                _zz_dequant_fp16_7 = {_zz_dequant_fp16_7_1,15'h0};
              end else begin
                _zz_dequant_fp16_7 = {{_zz_dequant_fp16_7_1,_zz__zz_dequant_fp16_7},_zz_dequant_fp16_7_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l108_7 = ({1'b1,_zz_when_Fp16Ops_l76_38[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_39[9 : 0]});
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
      _zz_dequant_fp16_7_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_7_2 = _zz_when_Fp16Ops_l121_23[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_7 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_7));
  assign when_Fp16Ops_l130_7 = ($signed(_zz_when_Fp16Ops_l128_7) <= $signed(8'h0));
  assign when_Fp16Ops_l78_7 = ((_zz_when_Fp16Ops_l78_30 && _zz_when_Fp16Ops_l78_29) || (_zz_when_Fp16Ops_l78_28 && _zz_when_Fp16Ops_l78_31));
  assign when_Fp16Ops_l80_7 = (_zz_when_Fp16Ops_l78_30 || _zz_when_Fp16Ops_l78_31);
  assign when_Fp16Ops_l82_7 = (_zz_when_Fp16Ops_l78_28 || _zz_when_Fp16Ops_l78_29);
  assign dequant_fp16_7 = _zz_dequant_fp16_7;
  assign when_MacArrayV2_l276 = (! io_accum);
  assign when_MacArrayV2_l294 = (lat_mode == MODE_FP16);
  assign _zz_1 = ({7'd0,1'b1} <<< rowCnt);
  assign _zz_2 = _zz_1[0];
  assign _zz_3 = _zz_1[1];
  assign _zz_4 = _zz_1[2];
  assign _zz_5 = _zz_1[3];
  assign _zz_6 = _zz_1[4];
  assign _zz_7 = _zz_1[5];
  assign _zz_8 = _zz_1[6];
  assign _zz_9 = _zz_1[7];
  assign _zz_pe_weight_fp_0_0 = io_weights[15 : 0];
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
  assign when_MacArrayV2_l294_1 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_1 = io_weights[31 : 16];
  assign _zz_pe_weight_int_0_1 = {{4{_zz__zz_pe_weight_int_0_1[3]}}, _zz__zz_pe_weight_int_0_1};
  assign when_MacArrayV2_l294_2 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_2 = io_weights[47 : 32];
  assign _zz_pe_weight_int_0_2 = {{4{_zz__zz_pe_weight_int_0_2[3]}}, _zz__zz_pe_weight_int_0_2};
  assign when_MacArrayV2_l294_3 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_3 = io_weights[63 : 48];
  assign _zz_pe_weight_int_0_3 = {{4{_zz__zz_pe_weight_int_0_3[3]}}, _zz__zz_pe_weight_int_0_3};
  assign when_MacArrayV2_l294_4 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_4 = io_weights[79 : 64];
  assign _zz_pe_weight_int_0_4 = {{4{_zz__zz_pe_weight_int_0_4[3]}}, _zz__zz_pe_weight_int_0_4};
  assign when_MacArrayV2_l294_5 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_5 = io_weights[95 : 80];
  assign _zz_pe_weight_int_0_5 = {{4{_zz__zz_pe_weight_int_0_5[3]}}, _zz__zz_pe_weight_int_0_5};
  assign when_MacArrayV2_l294_6 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_6 = io_weights[111 : 96];
  assign _zz_pe_weight_int_0_6 = {{4{_zz__zz_pe_weight_int_0_6[3]}}, _zz__zz_pe_weight_int_0_6};
  assign when_MacArrayV2_l294_7 = (lat_mode == MODE_FP16);
  assign _zz_pe_weight_fp_0_7 = io_weights[127 : 112];
  assign _zz_pe_weight_int_0_7 = {{4{_zz__zz_pe_weight_int_0_7[3]}}, _zz__zz_pe_weight_int_0_7};
  assign when_MacArrayV2_l303 = (rowCnt == 3'b111);
  assign when_MacArrayV2_l316 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l76_40 = _zz__zz_when_Fp16Ops_l76_40;
  assign _zz_when_Fp16Ops_l76_41 = (((_zz_when_Fp16Ops_l76_40[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_40[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_40[15],15'h0} : _zz_when_Fp16Ops_l76_40);
  assign _zz_when_Fp16Ops_l76_42 = (((act_fp16[14 : 10] == 5'h0) && (act_fp16[9 : 0] != 10'h0)) ? {act_fp16[15],15'h0} : act_fp16);
  assign _zz_when_Fp16Ops_l186_1 = (_zz_when_Fp16Ops_l76_41[15] ^ _zz_when_Fp16Ops_l76_42[15]);
  assign _zz_when_Fp16Ops_l78_32 = (_zz_when_Fp16Ops_l76_41[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_33 = (_zz_when_Fp16Ops_l76_42[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_34 = ((_zz_when_Fp16Ops_l76_41[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_41[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_35 = ((_zz_when_Fp16Ops_l76_42[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_42[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_8 = (((_zz_when_Fp16Ops_l76_41[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_41[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_42[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_42[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_8) begin
      _zz_when_Fp16Ops_l186 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_8) begin
        _zz_when_Fp16Ops_l186 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_8) begin
          _zz_when_Fp16Ops_l186 = {{_zz_when_Fp16Ops_l186_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_8) begin
            _zz_when_Fp16Ops_l186 = {_zz_when_Fp16Ops_l186_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_8) begin
              _zz_when_Fp16Ops_l186 = {{_zz_when_Fp16Ops_l186_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_8) begin
                _zz_when_Fp16Ops_l186 = {_zz_when_Fp16Ops_l186_1,15'h0};
              end else begin
                _zz_when_Fp16Ops_l186 = {{_zz_when_Fp16Ops_l186_1,_zz__zz_when_Fp16Ops_l186},_zz_when_Fp16Ops_l186_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l108_8 = ({1'b1,_zz_when_Fp16Ops_l76_41[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_42[9 : 0]});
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
      _zz_when_Fp16Ops_l186_2 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l186_2 = _zz_when_Fp16Ops_l121_26[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_8 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_8));
  assign when_Fp16Ops_l130_8 = ($signed(_zz_when_Fp16Ops_l128_8) <= $signed(8'h0));
  assign when_Fp16Ops_l78_8 = ((_zz_when_Fp16Ops_l78_34 && _zz_when_Fp16Ops_l78_33) || (_zz_when_Fp16Ops_l78_32 && _zz_when_Fp16Ops_l78_35));
  assign when_Fp16Ops_l80_8 = (_zz_when_Fp16Ops_l78_34 || _zz_when_Fp16Ops_l78_35);
  assign when_Fp16Ops_l82_8 = (_zz_when_Fp16Ops_l78_32 || _zz_when_Fp16Ops_l78_33);
  assign _zz_when_Fp16Ops_l184 = (((accum_fp_0[14 : 10] == 5'h0) && (accum_fp_0[9 : 0] != 10'h0)) ? {accum_fp_0[15],15'h0} : accum_fp_0);
  assign _zz_when_Fp16Ops_l186_3 = (((_zz_when_Fp16Ops_l186[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l186[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l186[15],15'h0} : _zz_when_Fp16Ops_l186);
  assign _zz_when_Fp16Ops_l173 = _zz_when_Fp16Ops_l184[15];
  assign _zz_when_Fp16Ops_l173_1 = _zz_when_Fp16Ops_l186_3[15];
  assign _zz_when_Fp16Ops_l213 = _zz_when_Fp16Ops_l184[14 : 10];
  assign _zz_when_Fp16Ops_l213_1 = _zz_when_Fp16Ops_l186_3[14 : 10];
  assign when_Fp16Ops_l184 = (_zz_when_Fp16Ops_l184[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186 = (_zz_when_Fp16Ops_l186_3[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178 = ((_zz_when_Fp16Ops_l184[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180 = ((_zz_when_Fp16Ops_l186_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170 = (((_zz_when_Fp16Ops_l184[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_3[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170) begin
      _zz_accum_fp_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172) begin
        if(when_Fp16Ops_l173) begin
          _zz_accum_fp_0 = 16'h7e00;
        end else begin
          _zz_accum_fp_0 = _zz_when_Fp16Ops_l184;
        end
      end else begin
        if(when_Fp16Ops_l178) begin
          _zz_accum_fp_0 = _zz_when_Fp16Ops_l184;
        end else begin
          if(when_Fp16Ops_l180) begin
            _zz_accum_fp_0 = _zz_when_Fp16Ops_l186_3;
          end else begin
            if(when_Fp16Ops_l182) begin
              _zz_accum_fp_0 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184) begin
                _zz_accum_fp_0 = _zz_when_Fp16Ops_l186_3;
              end else begin
                if(when_Fp16Ops_l186) begin
                  _zz_accum_fp_0 = _zz_when_Fp16Ops_l184;
                end else begin
                  if(when_Fp16Ops_l232) begin
                    _zz_accum_fp_0 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304) begin
                      _zz_accum_fp_0 = {{_zz_when_Fp16Ops_l224_3,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306) begin
                        _zz_accum_fp_0 = {_zz_when_Fp16Ops_l224_3,15'h0};
                      end else begin
                        _zz_accum_fp_0 = {{_zz_when_Fp16Ops_l224_3,_zz__zz_accum_fp_0},_zz_accum_fp_0_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l224_1 = {1'b1,_zz_when_Fp16Ops_l186_3[9 : 0]};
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
      _zz_accum_fp_0_1 = 10'h0;
    end else begin
      _zz_accum_fp_0_1 = _zz_when_Fp16Ops_l298_1[9 : 0];
    end
  end

  assign when_Fp16Ops_l304 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304));
  assign when_Fp16Ops_l306 = ($signed(_zz_when_Fp16Ops_l304) <= $signed(8'h0));
  assign when_Fp16Ops_l172 = (when_Fp16Ops_l178 && when_Fp16Ops_l180);
  assign when_Fp16Ops_l182 = (when_Fp16Ops_l184 && when_Fp16Ops_l186);
  assign when_MacArrayV2_l316_1 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l76_43 = _zz__zz_when_Fp16Ops_l76_43;
  assign _zz_when_Fp16Ops_l76_44 = (((_zz_when_Fp16Ops_l76_43[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_43[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_43[15],15'h0} : _zz_when_Fp16Ops_l76_43);
  assign _zz_when_Fp16Ops_l76_45 = (((act_fp16[14 : 10] == 5'h0) && (act_fp16[9 : 0] != 10'h0)) ? {act_fp16[15],15'h0} : act_fp16);
  assign _zz_when_Fp16Ops_l186_5 = (_zz_when_Fp16Ops_l76_44[15] ^ _zz_when_Fp16Ops_l76_45[15]);
  assign _zz_when_Fp16Ops_l78_36 = (_zz_when_Fp16Ops_l76_44[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_37 = (_zz_when_Fp16Ops_l76_45[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_38 = ((_zz_when_Fp16Ops_l76_44[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_44[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_39 = ((_zz_when_Fp16Ops_l76_45[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_45[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_9 = (((_zz_when_Fp16Ops_l76_44[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_44[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_45[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_45[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_9) begin
      _zz_when_Fp16Ops_l186_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_9) begin
        _zz_when_Fp16Ops_l186_4 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_9) begin
          _zz_when_Fp16Ops_l186_4 = {{_zz_when_Fp16Ops_l186_5,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_9) begin
            _zz_when_Fp16Ops_l186_4 = {_zz_when_Fp16Ops_l186_5,15'h0};
          end else begin
            if(when_Fp16Ops_l128_9) begin
              _zz_when_Fp16Ops_l186_4 = {{_zz_when_Fp16Ops_l186_5,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_9) begin
                _zz_when_Fp16Ops_l186_4 = {_zz_when_Fp16Ops_l186_5,15'h0};
              end else begin
                _zz_when_Fp16Ops_l186_4 = {{_zz_when_Fp16Ops_l186_5,_zz__zz_when_Fp16Ops_l186_4},_zz_when_Fp16Ops_l186_6};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l108_9 = ({1'b1,_zz_when_Fp16Ops_l76_44[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_45[9 : 0]});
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
      _zz_when_Fp16Ops_l186_6 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l186_6 = _zz_when_Fp16Ops_l121_29[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_9 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_9));
  assign when_Fp16Ops_l130_9 = ($signed(_zz_when_Fp16Ops_l128_9) <= $signed(8'h0));
  assign when_Fp16Ops_l78_9 = ((_zz_when_Fp16Ops_l78_38 && _zz_when_Fp16Ops_l78_37) || (_zz_when_Fp16Ops_l78_36 && _zz_when_Fp16Ops_l78_39));
  assign when_Fp16Ops_l80_9 = (_zz_when_Fp16Ops_l78_38 || _zz_when_Fp16Ops_l78_39);
  assign when_Fp16Ops_l82_9 = (_zz_when_Fp16Ops_l78_36 || _zz_when_Fp16Ops_l78_37);
  assign _zz_when_Fp16Ops_l184_1 = (((accum_fp_1[14 : 10] == 5'h0) && (accum_fp_1[9 : 0] != 10'h0)) ? {accum_fp_1[15],15'h0} : accum_fp_1);
  assign _zz_when_Fp16Ops_l186_7 = (((_zz_when_Fp16Ops_l186_4[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l186_4[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l186_4[15],15'h0} : _zz_when_Fp16Ops_l186_4);
  assign _zz_when_Fp16Ops_l173_2 = _zz_when_Fp16Ops_l184_1[15];
  assign _zz_when_Fp16Ops_l173_3 = _zz_when_Fp16Ops_l186_7[15];
  assign _zz_when_Fp16Ops_l213_4 = _zz_when_Fp16Ops_l184_1[14 : 10];
  assign _zz_when_Fp16Ops_l213_5 = _zz_when_Fp16Ops_l186_7[14 : 10];
  assign when_Fp16Ops_l184_1 = (_zz_when_Fp16Ops_l184_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_1 = (_zz_when_Fp16Ops_l186_7[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_1 = ((_zz_when_Fp16Ops_l184_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_1 = ((_zz_when_Fp16Ops_l186_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_1 = (((_zz_when_Fp16Ops_l184_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_1[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_7[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_1) begin
      _zz_accum_fp_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_1) begin
        if(when_Fp16Ops_l173_1) begin
          _zz_accum_fp_1 = 16'h7e00;
        end else begin
          _zz_accum_fp_1 = _zz_when_Fp16Ops_l184_1;
        end
      end else begin
        if(when_Fp16Ops_l178_1) begin
          _zz_accum_fp_1 = _zz_when_Fp16Ops_l184_1;
        end else begin
          if(when_Fp16Ops_l180_1) begin
            _zz_accum_fp_1 = _zz_when_Fp16Ops_l186_7;
          end else begin
            if(when_Fp16Ops_l182_1) begin
              _zz_accum_fp_1 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_1) begin
                _zz_accum_fp_1 = _zz_when_Fp16Ops_l186_7;
              end else begin
                if(when_Fp16Ops_l186_1) begin
                  _zz_accum_fp_1 = _zz_when_Fp16Ops_l184_1;
                end else begin
                  if(when_Fp16Ops_l232_1) begin
                    _zz_accum_fp_1 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_1) begin
                      _zz_accum_fp_1 = {{_zz_when_Fp16Ops_l224_7,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_1) begin
                        _zz_accum_fp_1 = {_zz_when_Fp16Ops_l224_7,15'h0};
                      end else begin
                        _zz_accum_fp_1 = {{_zz_when_Fp16Ops_l224_7,_zz__zz_accum_fp_1},_zz_accum_fp_1_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l224_5 = {1'b1,_zz_when_Fp16Ops_l186_7[9 : 0]};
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
      _zz_accum_fp_1_1 = 10'h0;
    end else begin
      _zz_accum_fp_1_1 = _zz_when_Fp16Ops_l298_3[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_1 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_1));
  assign when_Fp16Ops_l306_1 = ($signed(_zz_when_Fp16Ops_l304_1) <= $signed(8'h0));
  assign when_Fp16Ops_l172_1 = (when_Fp16Ops_l178_1 && when_Fp16Ops_l180_1);
  assign when_Fp16Ops_l182_1 = (when_Fp16Ops_l184_1 && when_Fp16Ops_l186_1);
  assign when_MacArrayV2_l316_2 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l76_46 = _zz__zz_when_Fp16Ops_l76_46;
  assign _zz_when_Fp16Ops_l76_47 = (((_zz_when_Fp16Ops_l76_46[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_46[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_46[15],15'h0} : _zz_when_Fp16Ops_l76_46);
  assign _zz_when_Fp16Ops_l76_48 = (((act_fp16[14 : 10] == 5'h0) && (act_fp16[9 : 0] != 10'h0)) ? {act_fp16[15],15'h0} : act_fp16);
  assign _zz_when_Fp16Ops_l186_9 = (_zz_when_Fp16Ops_l76_47[15] ^ _zz_when_Fp16Ops_l76_48[15]);
  assign _zz_when_Fp16Ops_l78_40 = (_zz_when_Fp16Ops_l76_47[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_41 = (_zz_when_Fp16Ops_l76_48[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_42 = ((_zz_when_Fp16Ops_l76_47[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_47[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_43 = ((_zz_when_Fp16Ops_l76_48[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_48[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_10 = (((_zz_when_Fp16Ops_l76_47[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_47[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_48[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_48[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_10) begin
      _zz_when_Fp16Ops_l186_8 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_10) begin
        _zz_when_Fp16Ops_l186_8 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_10) begin
          _zz_when_Fp16Ops_l186_8 = {{_zz_when_Fp16Ops_l186_9,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_10) begin
            _zz_when_Fp16Ops_l186_8 = {_zz_when_Fp16Ops_l186_9,15'h0};
          end else begin
            if(when_Fp16Ops_l128_10) begin
              _zz_when_Fp16Ops_l186_8 = {{_zz_when_Fp16Ops_l186_9,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_10) begin
                _zz_when_Fp16Ops_l186_8 = {_zz_when_Fp16Ops_l186_9,15'h0};
              end else begin
                _zz_when_Fp16Ops_l186_8 = {{_zz_when_Fp16Ops_l186_9,_zz__zz_when_Fp16Ops_l186_8},_zz_when_Fp16Ops_l186_10};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l108_10 = ({1'b1,_zz_when_Fp16Ops_l76_47[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_48[9 : 0]});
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
      _zz_when_Fp16Ops_l186_10 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l186_10 = _zz_when_Fp16Ops_l121_32[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_10 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_10));
  assign when_Fp16Ops_l130_10 = ($signed(_zz_when_Fp16Ops_l128_10) <= $signed(8'h0));
  assign when_Fp16Ops_l78_10 = ((_zz_when_Fp16Ops_l78_42 && _zz_when_Fp16Ops_l78_41) || (_zz_when_Fp16Ops_l78_40 && _zz_when_Fp16Ops_l78_43));
  assign when_Fp16Ops_l80_10 = (_zz_when_Fp16Ops_l78_42 || _zz_when_Fp16Ops_l78_43);
  assign when_Fp16Ops_l82_10 = (_zz_when_Fp16Ops_l78_40 || _zz_when_Fp16Ops_l78_41);
  assign _zz_when_Fp16Ops_l184_2 = (((accum_fp_2[14 : 10] == 5'h0) && (accum_fp_2[9 : 0] != 10'h0)) ? {accum_fp_2[15],15'h0} : accum_fp_2);
  assign _zz_when_Fp16Ops_l186_11 = (((_zz_when_Fp16Ops_l186_8[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l186_8[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l186_8[15],15'h0} : _zz_when_Fp16Ops_l186_8);
  assign _zz_when_Fp16Ops_l173_4 = _zz_when_Fp16Ops_l184_2[15];
  assign _zz_when_Fp16Ops_l173_5 = _zz_when_Fp16Ops_l186_11[15];
  assign _zz_when_Fp16Ops_l213_8 = _zz_when_Fp16Ops_l184_2[14 : 10];
  assign _zz_when_Fp16Ops_l213_9 = _zz_when_Fp16Ops_l186_11[14 : 10];
  assign when_Fp16Ops_l184_2 = (_zz_when_Fp16Ops_l184_2[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_2 = (_zz_when_Fp16Ops_l186_11[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_2 = ((_zz_when_Fp16Ops_l184_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_2 = ((_zz_when_Fp16Ops_l186_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_11[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_2 = (((_zz_when_Fp16Ops_l184_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_2[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_11[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_2) begin
      _zz_accum_fp_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_2) begin
        if(when_Fp16Ops_l173_2) begin
          _zz_accum_fp_2 = 16'h7e00;
        end else begin
          _zz_accum_fp_2 = _zz_when_Fp16Ops_l184_2;
        end
      end else begin
        if(when_Fp16Ops_l178_2) begin
          _zz_accum_fp_2 = _zz_when_Fp16Ops_l184_2;
        end else begin
          if(when_Fp16Ops_l180_2) begin
            _zz_accum_fp_2 = _zz_when_Fp16Ops_l186_11;
          end else begin
            if(when_Fp16Ops_l182_2) begin
              _zz_accum_fp_2 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_2) begin
                _zz_accum_fp_2 = _zz_when_Fp16Ops_l186_11;
              end else begin
                if(when_Fp16Ops_l186_2) begin
                  _zz_accum_fp_2 = _zz_when_Fp16Ops_l184_2;
                end else begin
                  if(when_Fp16Ops_l232_2) begin
                    _zz_accum_fp_2 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_2) begin
                      _zz_accum_fp_2 = {{_zz_when_Fp16Ops_l224_11,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_2) begin
                        _zz_accum_fp_2 = {_zz_when_Fp16Ops_l224_11,15'h0};
                      end else begin
                        _zz_accum_fp_2 = {{_zz_when_Fp16Ops_l224_11,_zz__zz_accum_fp_2},_zz_accum_fp_2_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l224_9 = {1'b1,_zz_when_Fp16Ops_l186_11[9 : 0]};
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
      _zz_accum_fp_2_1 = 10'h0;
    end else begin
      _zz_accum_fp_2_1 = _zz_when_Fp16Ops_l298_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_2 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_2));
  assign when_Fp16Ops_l306_2 = ($signed(_zz_when_Fp16Ops_l304_2) <= $signed(8'h0));
  assign when_Fp16Ops_l172_2 = (when_Fp16Ops_l178_2 && when_Fp16Ops_l180_2);
  assign when_Fp16Ops_l182_2 = (when_Fp16Ops_l184_2 && when_Fp16Ops_l186_2);
  assign when_MacArrayV2_l316_3 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l76_49 = _zz__zz_when_Fp16Ops_l76_49;
  assign _zz_when_Fp16Ops_l76_50 = (((_zz_when_Fp16Ops_l76_49[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_49[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_49[15],15'h0} : _zz_when_Fp16Ops_l76_49);
  assign _zz_when_Fp16Ops_l76_51 = (((act_fp16[14 : 10] == 5'h0) && (act_fp16[9 : 0] != 10'h0)) ? {act_fp16[15],15'h0} : act_fp16);
  assign _zz_when_Fp16Ops_l186_13 = (_zz_when_Fp16Ops_l76_50[15] ^ _zz_when_Fp16Ops_l76_51[15]);
  assign _zz_when_Fp16Ops_l78_44 = (_zz_when_Fp16Ops_l76_50[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_45 = (_zz_when_Fp16Ops_l76_51[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_46 = ((_zz_when_Fp16Ops_l76_50[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_50[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_47 = ((_zz_when_Fp16Ops_l76_51[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_51[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_11 = (((_zz_when_Fp16Ops_l76_50[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_50[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_51[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_51[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_11) begin
      _zz_when_Fp16Ops_l186_12 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_11) begin
        _zz_when_Fp16Ops_l186_12 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_11) begin
          _zz_when_Fp16Ops_l186_12 = {{_zz_when_Fp16Ops_l186_13,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_11) begin
            _zz_when_Fp16Ops_l186_12 = {_zz_when_Fp16Ops_l186_13,15'h0};
          end else begin
            if(when_Fp16Ops_l128_11) begin
              _zz_when_Fp16Ops_l186_12 = {{_zz_when_Fp16Ops_l186_13,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_11) begin
                _zz_when_Fp16Ops_l186_12 = {_zz_when_Fp16Ops_l186_13,15'h0};
              end else begin
                _zz_when_Fp16Ops_l186_12 = {{_zz_when_Fp16Ops_l186_13,_zz__zz_when_Fp16Ops_l186_12},_zz_when_Fp16Ops_l186_14};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l108_11 = ({1'b1,_zz_when_Fp16Ops_l76_50[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_51[9 : 0]});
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
      _zz_when_Fp16Ops_l186_14 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l186_14 = _zz_when_Fp16Ops_l121_35[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_11 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_11));
  assign when_Fp16Ops_l130_11 = ($signed(_zz_when_Fp16Ops_l128_11) <= $signed(8'h0));
  assign when_Fp16Ops_l78_11 = ((_zz_when_Fp16Ops_l78_46 && _zz_when_Fp16Ops_l78_45) || (_zz_when_Fp16Ops_l78_44 && _zz_when_Fp16Ops_l78_47));
  assign when_Fp16Ops_l80_11 = (_zz_when_Fp16Ops_l78_46 || _zz_when_Fp16Ops_l78_47);
  assign when_Fp16Ops_l82_11 = (_zz_when_Fp16Ops_l78_44 || _zz_when_Fp16Ops_l78_45);
  assign _zz_when_Fp16Ops_l184_3 = (((accum_fp_3[14 : 10] == 5'h0) && (accum_fp_3[9 : 0] != 10'h0)) ? {accum_fp_3[15],15'h0} : accum_fp_3);
  assign _zz_when_Fp16Ops_l186_15 = (((_zz_when_Fp16Ops_l186_12[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l186_12[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l186_12[15],15'h0} : _zz_when_Fp16Ops_l186_12);
  assign _zz_when_Fp16Ops_l173_6 = _zz_when_Fp16Ops_l184_3[15];
  assign _zz_when_Fp16Ops_l173_7 = _zz_when_Fp16Ops_l186_15[15];
  assign _zz_when_Fp16Ops_l213_12 = _zz_when_Fp16Ops_l184_3[14 : 10];
  assign _zz_when_Fp16Ops_l213_13 = _zz_when_Fp16Ops_l186_15[14 : 10];
  assign when_Fp16Ops_l184_3 = (_zz_when_Fp16Ops_l184_3[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_3 = (_zz_when_Fp16Ops_l186_15[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_3 = ((_zz_when_Fp16Ops_l184_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_3 = ((_zz_when_Fp16Ops_l186_15[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_15[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_3 = (((_zz_when_Fp16Ops_l184_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_3[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_15[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_15[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_3) begin
      _zz_accum_fp_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_3) begin
        if(when_Fp16Ops_l173_3) begin
          _zz_accum_fp_3 = 16'h7e00;
        end else begin
          _zz_accum_fp_3 = _zz_when_Fp16Ops_l184_3;
        end
      end else begin
        if(when_Fp16Ops_l178_3) begin
          _zz_accum_fp_3 = _zz_when_Fp16Ops_l184_3;
        end else begin
          if(when_Fp16Ops_l180_3) begin
            _zz_accum_fp_3 = _zz_when_Fp16Ops_l186_15;
          end else begin
            if(when_Fp16Ops_l182_3) begin
              _zz_accum_fp_3 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_3) begin
                _zz_accum_fp_3 = _zz_when_Fp16Ops_l186_15;
              end else begin
                if(when_Fp16Ops_l186_3) begin
                  _zz_accum_fp_3 = _zz_when_Fp16Ops_l184_3;
                end else begin
                  if(when_Fp16Ops_l232_3) begin
                    _zz_accum_fp_3 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_3) begin
                      _zz_accum_fp_3 = {{_zz_when_Fp16Ops_l224_15,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_3) begin
                        _zz_accum_fp_3 = {_zz_when_Fp16Ops_l224_15,15'h0};
                      end else begin
                        _zz_accum_fp_3 = {{_zz_when_Fp16Ops_l224_15,_zz__zz_accum_fp_3},_zz_accum_fp_3_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l224_13 = {1'b1,_zz_when_Fp16Ops_l186_15[9 : 0]};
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
      _zz_accum_fp_3_1 = 10'h0;
    end else begin
      _zz_accum_fp_3_1 = _zz_when_Fp16Ops_l298_7[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_3 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_3));
  assign when_Fp16Ops_l306_3 = ($signed(_zz_when_Fp16Ops_l304_3) <= $signed(8'h0));
  assign when_Fp16Ops_l172_3 = (when_Fp16Ops_l178_3 && when_Fp16Ops_l180_3);
  assign when_Fp16Ops_l182_3 = (when_Fp16Ops_l184_3 && when_Fp16Ops_l186_3);
  assign when_MacArrayV2_l316_4 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l76_52 = _zz__zz_when_Fp16Ops_l76_52;
  assign _zz_when_Fp16Ops_l76_53 = (((_zz_when_Fp16Ops_l76_52[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_52[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_52[15],15'h0} : _zz_when_Fp16Ops_l76_52);
  assign _zz_when_Fp16Ops_l76_54 = (((act_fp16[14 : 10] == 5'h0) && (act_fp16[9 : 0] != 10'h0)) ? {act_fp16[15],15'h0} : act_fp16);
  assign _zz_when_Fp16Ops_l186_17 = (_zz_when_Fp16Ops_l76_53[15] ^ _zz_when_Fp16Ops_l76_54[15]);
  assign _zz_when_Fp16Ops_l78_48 = (_zz_when_Fp16Ops_l76_53[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_49 = (_zz_when_Fp16Ops_l76_54[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_50 = ((_zz_when_Fp16Ops_l76_53[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_53[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_51 = ((_zz_when_Fp16Ops_l76_54[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_54[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_12 = (((_zz_when_Fp16Ops_l76_53[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_53[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_54[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_54[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_12) begin
      _zz_when_Fp16Ops_l186_16 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_12) begin
        _zz_when_Fp16Ops_l186_16 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_12) begin
          _zz_when_Fp16Ops_l186_16 = {{_zz_when_Fp16Ops_l186_17,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_12) begin
            _zz_when_Fp16Ops_l186_16 = {_zz_when_Fp16Ops_l186_17,15'h0};
          end else begin
            if(when_Fp16Ops_l128_12) begin
              _zz_when_Fp16Ops_l186_16 = {{_zz_when_Fp16Ops_l186_17,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_12) begin
                _zz_when_Fp16Ops_l186_16 = {_zz_when_Fp16Ops_l186_17,15'h0};
              end else begin
                _zz_when_Fp16Ops_l186_16 = {{_zz_when_Fp16Ops_l186_17,_zz__zz_when_Fp16Ops_l186_16},_zz_when_Fp16Ops_l186_18};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l108_12 = ({1'b1,_zz_when_Fp16Ops_l76_53[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_54[9 : 0]});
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
      _zz_when_Fp16Ops_l186_18 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l186_18 = _zz_when_Fp16Ops_l121_38[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_12 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_12));
  assign when_Fp16Ops_l130_12 = ($signed(_zz_when_Fp16Ops_l128_12) <= $signed(8'h0));
  assign when_Fp16Ops_l78_12 = ((_zz_when_Fp16Ops_l78_50 && _zz_when_Fp16Ops_l78_49) || (_zz_when_Fp16Ops_l78_48 && _zz_when_Fp16Ops_l78_51));
  assign when_Fp16Ops_l80_12 = (_zz_when_Fp16Ops_l78_50 || _zz_when_Fp16Ops_l78_51);
  assign when_Fp16Ops_l82_12 = (_zz_when_Fp16Ops_l78_48 || _zz_when_Fp16Ops_l78_49);
  assign _zz_when_Fp16Ops_l184_4 = (((accum_fp_4[14 : 10] == 5'h0) && (accum_fp_4[9 : 0] != 10'h0)) ? {accum_fp_4[15],15'h0} : accum_fp_4);
  assign _zz_when_Fp16Ops_l186_19 = (((_zz_when_Fp16Ops_l186_16[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l186_16[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l186_16[15],15'h0} : _zz_when_Fp16Ops_l186_16);
  assign _zz_when_Fp16Ops_l173_8 = _zz_when_Fp16Ops_l184_4[15];
  assign _zz_when_Fp16Ops_l173_9 = _zz_when_Fp16Ops_l186_19[15];
  assign _zz_when_Fp16Ops_l213_16 = _zz_when_Fp16Ops_l184_4[14 : 10];
  assign _zz_when_Fp16Ops_l213_17 = _zz_when_Fp16Ops_l186_19[14 : 10];
  assign when_Fp16Ops_l184_4 = (_zz_when_Fp16Ops_l184_4[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_4 = (_zz_when_Fp16Ops_l186_19[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_4 = ((_zz_when_Fp16Ops_l184_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_4[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_4 = ((_zz_when_Fp16Ops_l186_19[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_19[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_4 = (((_zz_when_Fp16Ops_l184_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_4[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_19[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_19[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_4) begin
      _zz_accum_fp_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_4) begin
        if(when_Fp16Ops_l173_4) begin
          _zz_accum_fp_4 = 16'h7e00;
        end else begin
          _zz_accum_fp_4 = _zz_when_Fp16Ops_l184_4;
        end
      end else begin
        if(when_Fp16Ops_l178_4) begin
          _zz_accum_fp_4 = _zz_when_Fp16Ops_l184_4;
        end else begin
          if(when_Fp16Ops_l180_4) begin
            _zz_accum_fp_4 = _zz_when_Fp16Ops_l186_19;
          end else begin
            if(when_Fp16Ops_l182_4) begin
              _zz_accum_fp_4 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_4) begin
                _zz_accum_fp_4 = _zz_when_Fp16Ops_l186_19;
              end else begin
                if(when_Fp16Ops_l186_4) begin
                  _zz_accum_fp_4 = _zz_when_Fp16Ops_l184_4;
                end else begin
                  if(when_Fp16Ops_l232_4) begin
                    _zz_accum_fp_4 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_4) begin
                      _zz_accum_fp_4 = {{_zz_when_Fp16Ops_l224_19,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_4) begin
                        _zz_accum_fp_4 = {_zz_when_Fp16Ops_l224_19,15'h0};
                      end else begin
                        _zz_accum_fp_4 = {{_zz_when_Fp16Ops_l224_19,_zz__zz_accum_fp_4},_zz_accum_fp_4_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l224_17 = {1'b1,_zz_when_Fp16Ops_l186_19[9 : 0]};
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
      _zz_accum_fp_4_1 = 10'h0;
    end else begin
      _zz_accum_fp_4_1 = _zz_when_Fp16Ops_l298_9[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_4 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_4));
  assign when_Fp16Ops_l306_4 = ($signed(_zz_when_Fp16Ops_l304_4) <= $signed(8'h0));
  assign when_Fp16Ops_l172_4 = (when_Fp16Ops_l178_4 && when_Fp16Ops_l180_4);
  assign when_Fp16Ops_l182_4 = (when_Fp16Ops_l184_4 && when_Fp16Ops_l186_4);
  assign when_MacArrayV2_l316_5 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l76_55 = _zz__zz_when_Fp16Ops_l76_55;
  assign _zz_when_Fp16Ops_l76_56 = (((_zz_when_Fp16Ops_l76_55[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_55[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_55[15],15'h0} : _zz_when_Fp16Ops_l76_55);
  assign _zz_when_Fp16Ops_l76_57 = (((act_fp16[14 : 10] == 5'h0) && (act_fp16[9 : 0] != 10'h0)) ? {act_fp16[15],15'h0} : act_fp16);
  assign _zz_when_Fp16Ops_l186_21 = (_zz_when_Fp16Ops_l76_56[15] ^ _zz_when_Fp16Ops_l76_57[15]);
  assign _zz_when_Fp16Ops_l78_52 = (_zz_when_Fp16Ops_l76_56[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_53 = (_zz_when_Fp16Ops_l76_57[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_54 = ((_zz_when_Fp16Ops_l76_56[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_56[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_55 = ((_zz_when_Fp16Ops_l76_57[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_57[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_13 = (((_zz_when_Fp16Ops_l76_56[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_56[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_57[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_57[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_13) begin
      _zz_when_Fp16Ops_l186_20 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_13) begin
        _zz_when_Fp16Ops_l186_20 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_13) begin
          _zz_when_Fp16Ops_l186_20 = {{_zz_when_Fp16Ops_l186_21,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_13) begin
            _zz_when_Fp16Ops_l186_20 = {_zz_when_Fp16Ops_l186_21,15'h0};
          end else begin
            if(when_Fp16Ops_l128_13) begin
              _zz_when_Fp16Ops_l186_20 = {{_zz_when_Fp16Ops_l186_21,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_13) begin
                _zz_when_Fp16Ops_l186_20 = {_zz_when_Fp16Ops_l186_21,15'h0};
              end else begin
                _zz_when_Fp16Ops_l186_20 = {{_zz_when_Fp16Ops_l186_21,_zz__zz_when_Fp16Ops_l186_20},_zz_when_Fp16Ops_l186_22};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l108_13 = ({1'b1,_zz_when_Fp16Ops_l76_56[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_57[9 : 0]});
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
      _zz_when_Fp16Ops_l186_22 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l186_22 = _zz_when_Fp16Ops_l121_41[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_13 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_13));
  assign when_Fp16Ops_l130_13 = ($signed(_zz_when_Fp16Ops_l128_13) <= $signed(8'h0));
  assign when_Fp16Ops_l78_13 = ((_zz_when_Fp16Ops_l78_54 && _zz_when_Fp16Ops_l78_53) || (_zz_when_Fp16Ops_l78_52 && _zz_when_Fp16Ops_l78_55));
  assign when_Fp16Ops_l80_13 = (_zz_when_Fp16Ops_l78_54 || _zz_when_Fp16Ops_l78_55);
  assign when_Fp16Ops_l82_13 = (_zz_when_Fp16Ops_l78_52 || _zz_when_Fp16Ops_l78_53);
  assign _zz_when_Fp16Ops_l184_5 = (((accum_fp_5[14 : 10] == 5'h0) && (accum_fp_5[9 : 0] != 10'h0)) ? {accum_fp_5[15],15'h0} : accum_fp_5);
  assign _zz_when_Fp16Ops_l186_23 = (((_zz_when_Fp16Ops_l186_20[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l186_20[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l186_20[15],15'h0} : _zz_when_Fp16Ops_l186_20);
  assign _zz_when_Fp16Ops_l173_10 = _zz_when_Fp16Ops_l184_5[15];
  assign _zz_when_Fp16Ops_l173_11 = _zz_when_Fp16Ops_l186_23[15];
  assign _zz_when_Fp16Ops_l213_20 = _zz_when_Fp16Ops_l184_5[14 : 10];
  assign _zz_when_Fp16Ops_l213_21 = _zz_when_Fp16Ops_l186_23[14 : 10];
  assign when_Fp16Ops_l184_5 = (_zz_when_Fp16Ops_l184_5[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_5 = (_zz_when_Fp16Ops_l186_23[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_5 = ((_zz_when_Fp16Ops_l184_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_5 = ((_zz_when_Fp16Ops_l186_23[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_23[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_5 = (((_zz_when_Fp16Ops_l184_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_5[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_23[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_23[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_5) begin
      _zz_accum_fp_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_5) begin
        if(when_Fp16Ops_l173_5) begin
          _zz_accum_fp_5 = 16'h7e00;
        end else begin
          _zz_accum_fp_5 = _zz_when_Fp16Ops_l184_5;
        end
      end else begin
        if(when_Fp16Ops_l178_5) begin
          _zz_accum_fp_5 = _zz_when_Fp16Ops_l184_5;
        end else begin
          if(when_Fp16Ops_l180_5) begin
            _zz_accum_fp_5 = _zz_when_Fp16Ops_l186_23;
          end else begin
            if(when_Fp16Ops_l182_5) begin
              _zz_accum_fp_5 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_5) begin
                _zz_accum_fp_5 = _zz_when_Fp16Ops_l186_23;
              end else begin
                if(when_Fp16Ops_l186_5) begin
                  _zz_accum_fp_5 = _zz_when_Fp16Ops_l184_5;
                end else begin
                  if(when_Fp16Ops_l232_5) begin
                    _zz_accum_fp_5 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_5) begin
                      _zz_accum_fp_5 = {{_zz_when_Fp16Ops_l224_23,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_5) begin
                        _zz_accum_fp_5 = {_zz_when_Fp16Ops_l224_23,15'h0};
                      end else begin
                        _zz_accum_fp_5 = {{_zz_when_Fp16Ops_l224_23,_zz__zz_accum_fp_5},_zz_accum_fp_5_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l224_21 = {1'b1,_zz_when_Fp16Ops_l186_23[9 : 0]};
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
      _zz_accum_fp_5_1 = 10'h0;
    end else begin
      _zz_accum_fp_5_1 = _zz_when_Fp16Ops_l298_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_5 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_5));
  assign when_Fp16Ops_l306_5 = ($signed(_zz_when_Fp16Ops_l304_5) <= $signed(8'h0));
  assign when_Fp16Ops_l172_5 = (when_Fp16Ops_l178_5 && when_Fp16Ops_l180_5);
  assign when_Fp16Ops_l182_5 = (when_Fp16Ops_l184_5 && when_Fp16Ops_l186_5);
  assign when_MacArrayV2_l316_6 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l76_58 = _zz__zz_when_Fp16Ops_l76_58;
  assign _zz_when_Fp16Ops_l76_59 = (((_zz_when_Fp16Ops_l76_58[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_58[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_58[15],15'h0} : _zz_when_Fp16Ops_l76_58);
  assign _zz_when_Fp16Ops_l76_60 = (((act_fp16[14 : 10] == 5'h0) && (act_fp16[9 : 0] != 10'h0)) ? {act_fp16[15],15'h0} : act_fp16);
  assign _zz_when_Fp16Ops_l186_25 = (_zz_when_Fp16Ops_l76_59[15] ^ _zz_when_Fp16Ops_l76_60[15]);
  assign _zz_when_Fp16Ops_l78_56 = (_zz_when_Fp16Ops_l76_59[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_57 = (_zz_when_Fp16Ops_l76_60[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_58 = ((_zz_when_Fp16Ops_l76_59[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_59[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_59 = ((_zz_when_Fp16Ops_l76_60[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_60[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_14 = (((_zz_when_Fp16Ops_l76_59[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_59[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_60[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_60[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_14) begin
      _zz_when_Fp16Ops_l186_24 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_14) begin
        _zz_when_Fp16Ops_l186_24 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_14) begin
          _zz_when_Fp16Ops_l186_24 = {{_zz_when_Fp16Ops_l186_25,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_14) begin
            _zz_when_Fp16Ops_l186_24 = {_zz_when_Fp16Ops_l186_25,15'h0};
          end else begin
            if(when_Fp16Ops_l128_14) begin
              _zz_when_Fp16Ops_l186_24 = {{_zz_when_Fp16Ops_l186_25,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_14) begin
                _zz_when_Fp16Ops_l186_24 = {_zz_when_Fp16Ops_l186_25,15'h0};
              end else begin
                _zz_when_Fp16Ops_l186_24 = {{_zz_when_Fp16Ops_l186_25,_zz__zz_when_Fp16Ops_l186_24},_zz_when_Fp16Ops_l186_26};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l108_14 = ({1'b1,_zz_when_Fp16Ops_l76_59[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_60[9 : 0]});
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
      _zz_when_Fp16Ops_l186_26 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l186_26 = _zz_when_Fp16Ops_l121_44[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_14 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_14));
  assign when_Fp16Ops_l130_14 = ($signed(_zz_when_Fp16Ops_l128_14) <= $signed(8'h0));
  assign when_Fp16Ops_l78_14 = ((_zz_when_Fp16Ops_l78_58 && _zz_when_Fp16Ops_l78_57) || (_zz_when_Fp16Ops_l78_56 && _zz_when_Fp16Ops_l78_59));
  assign when_Fp16Ops_l80_14 = (_zz_when_Fp16Ops_l78_58 || _zz_when_Fp16Ops_l78_59);
  assign when_Fp16Ops_l82_14 = (_zz_when_Fp16Ops_l78_56 || _zz_when_Fp16Ops_l78_57);
  assign _zz_when_Fp16Ops_l184_6 = (((accum_fp_6[14 : 10] == 5'h0) && (accum_fp_6[9 : 0] != 10'h0)) ? {accum_fp_6[15],15'h0} : accum_fp_6);
  assign _zz_when_Fp16Ops_l186_27 = (((_zz_when_Fp16Ops_l186_24[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l186_24[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l186_24[15],15'h0} : _zz_when_Fp16Ops_l186_24);
  assign _zz_when_Fp16Ops_l173_12 = _zz_when_Fp16Ops_l184_6[15];
  assign _zz_when_Fp16Ops_l173_13 = _zz_when_Fp16Ops_l186_27[15];
  assign _zz_when_Fp16Ops_l213_24 = _zz_when_Fp16Ops_l184_6[14 : 10];
  assign _zz_when_Fp16Ops_l213_25 = _zz_when_Fp16Ops_l186_27[14 : 10];
  assign when_Fp16Ops_l184_6 = (_zz_when_Fp16Ops_l184_6[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_6 = (_zz_when_Fp16Ops_l186_27[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_6 = ((_zz_when_Fp16Ops_l184_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_6[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_6 = ((_zz_when_Fp16Ops_l186_27[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_27[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_6 = (((_zz_when_Fp16Ops_l184_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_6[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_27[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_27[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_6) begin
      _zz_accum_fp_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_6) begin
        if(when_Fp16Ops_l173_6) begin
          _zz_accum_fp_6 = 16'h7e00;
        end else begin
          _zz_accum_fp_6 = _zz_when_Fp16Ops_l184_6;
        end
      end else begin
        if(when_Fp16Ops_l178_6) begin
          _zz_accum_fp_6 = _zz_when_Fp16Ops_l184_6;
        end else begin
          if(when_Fp16Ops_l180_6) begin
            _zz_accum_fp_6 = _zz_when_Fp16Ops_l186_27;
          end else begin
            if(when_Fp16Ops_l182_6) begin
              _zz_accum_fp_6 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_6) begin
                _zz_accum_fp_6 = _zz_when_Fp16Ops_l186_27;
              end else begin
                if(when_Fp16Ops_l186_6) begin
                  _zz_accum_fp_6 = _zz_when_Fp16Ops_l184_6;
                end else begin
                  if(when_Fp16Ops_l232_6) begin
                    _zz_accum_fp_6 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_6) begin
                      _zz_accum_fp_6 = {{_zz_when_Fp16Ops_l224_27,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_6) begin
                        _zz_accum_fp_6 = {_zz_when_Fp16Ops_l224_27,15'h0};
                      end else begin
                        _zz_accum_fp_6 = {{_zz_when_Fp16Ops_l224_27,_zz__zz_accum_fp_6},_zz_accum_fp_6_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l224_25 = {1'b1,_zz_when_Fp16Ops_l186_27[9 : 0]};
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
      _zz_accum_fp_6_1 = 10'h0;
    end else begin
      _zz_accum_fp_6_1 = _zz_when_Fp16Ops_l298_13[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_6 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_6));
  assign when_Fp16Ops_l306_6 = ($signed(_zz_when_Fp16Ops_l304_6) <= $signed(8'h0));
  assign when_Fp16Ops_l172_6 = (when_Fp16Ops_l178_6 && when_Fp16Ops_l180_6);
  assign when_Fp16Ops_l182_6 = (when_Fp16Ops_l184_6 && when_Fp16Ops_l186_6);
  assign when_MacArrayV2_l316_7 = (lat_mode == MODE_FP16);
  assign _zz_when_Fp16Ops_l76_61 = _zz__zz_when_Fp16Ops_l76_61;
  assign _zz_when_Fp16Ops_l76_62 = (((_zz_when_Fp16Ops_l76_61[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_61[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_61[15],15'h0} : _zz_when_Fp16Ops_l76_61);
  assign _zz_when_Fp16Ops_l76_63 = (((act_fp16[14 : 10] == 5'h0) && (act_fp16[9 : 0] != 10'h0)) ? {act_fp16[15],15'h0} : act_fp16);
  assign _zz_when_Fp16Ops_l186_29 = (_zz_when_Fp16Ops_l76_62[15] ^ _zz_when_Fp16Ops_l76_63[15]);
  assign _zz_when_Fp16Ops_l78_60 = (_zz_when_Fp16Ops_l76_62[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_61 = (_zz_when_Fp16Ops_l76_63[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_62 = ((_zz_when_Fp16Ops_l76_62[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_62[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_63 = ((_zz_when_Fp16Ops_l76_63[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_63[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_15 = (((_zz_when_Fp16Ops_l76_62[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_62[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_63[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_63[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_15) begin
      _zz_when_Fp16Ops_l186_28 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_15) begin
        _zz_when_Fp16Ops_l186_28 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_15) begin
          _zz_when_Fp16Ops_l186_28 = {{_zz_when_Fp16Ops_l186_29,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_15) begin
            _zz_when_Fp16Ops_l186_28 = {_zz_when_Fp16Ops_l186_29,15'h0};
          end else begin
            if(when_Fp16Ops_l128_15) begin
              _zz_when_Fp16Ops_l186_28 = {{_zz_when_Fp16Ops_l186_29,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_15) begin
                _zz_when_Fp16Ops_l186_28 = {_zz_when_Fp16Ops_l186_29,15'h0};
              end else begin
                _zz_when_Fp16Ops_l186_28 = {{_zz_when_Fp16Ops_l186_29,_zz__zz_when_Fp16Ops_l186_28},_zz_when_Fp16Ops_l186_30};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l108_15 = ({1'b1,_zz_when_Fp16Ops_l76_62[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_63[9 : 0]});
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
      _zz_when_Fp16Ops_l186_30 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l186_30 = _zz_when_Fp16Ops_l121_47[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_15 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_15));
  assign when_Fp16Ops_l130_15 = ($signed(_zz_when_Fp16Ops_l128_15) <= $signed(8'h0));
  assign when_Fp16Ops_l78_15 = ((_zz_when_Fp16Ops_l78_62 && _zz_when_Fp16Ops_l78_61) || (_zz_when_Fp16Ops_l78_60 && _zz_when_Fp16Ops_l78_63));
  assign when_Fp16Ops_l80_15 = (_zz_when_Fp16Ops_l78_62 || _zz_when_Fp16Ops_l78_63);
  assign when_Fp16Ops_l82_15 = (_zz_when_Fp16Ops_l78_60 || _zz_when_Fp16Ops_l78_61);
  assign _zz_when_Fp16Ops_l184_7 = (((accum_fp_7[14 : 10] == 5'h0) && (accum_fp_7[9 : 0] != 10'h0)) ? {accum_fp_7[15],15'h0} : accum_fp_7);
  assign _zz_when_Fp16Ops_l186_31 = (((_zz_when_Fp16Ops_l186_28[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l186_28[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l186_28[15],15'h0} : _zz_when_Fp16Ops_l186_28);
  assign _zz_when_Fp16Ops_l173_14 = _zz_when_Fp16Ops_l184_7[15];
  assign _zz_when_Fp16Ops_l173_15 = _zz_when_Fp16Ops_l186_31[15];
  assign _zz_when_Fp16Ops_l213_28 = _zz_when_Fp16Ops_l184_7[14 : 10];
  assign _zz_when_Fp16Ops_l213_29 = _zz_when_Fp16Ops_l186_31[14 : 10];
  assign when_Fp16Ops_l184_7 = (_zz_when_Fp16Ops_l184_7[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_7 = (_zz_when_Fp16Ops_l186_31[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_7 = ((_zz_when_Fp16Ops_l184_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_7 = ((_zz_when_Fp16Ops_l186_31[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_31[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_7 = (((_zz_when_Fp16Ops_l184_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_7[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_31[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_31[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_7) begin
      _zz_accum_fp_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_7) begin
        if(when_Fp16Ops_l173_7) begin
          _zz_accum_fp_7 = 16'h7e00;
        end else begin
          _zz_accum_fp_7 = _zz_when_Fp16Ops_l184_7;
        end
      end else begin
        if(when_Fp16Ops_l178_7) begin
          _zz_accum_fp_7 = _zz_when_Fp16Ops_l184_7;
        end else begin
          if(when_Fp16Ops_l180_7) begin
            _zz_accum_fp_7 = _zz_when_Fp16Ops_l186_31;
          end else begin
            if(when_Fp16Ops_l182_7) begin
              _zz_accum_fp_7 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_7) begin
                _zz_accum_fp_7 = _zz_when_Fp16Ops_l186_31;
              end else begin
                if(when_Fp16Ops_l186_7) begin
                  _zz_accum_fp_7 = _zz_when_Fp16Ops_l184_7;
                end else begin
                  if(when_Fp16Ops_l232_7) begin
                    _zz_accum_fp_7 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_7) begin
                      _zz_accum_fp_7 = {{_zz_when_Fp16Ops_l224_31,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_7) begin
                        _zz_accum_fp_7 = {_zz_when_Fp16Ops_l224_31,15'h0};
                      end else begin
                        _zz_accum_fp_7 = {{_zz_when_Fp16Ops_l224_31,_zz__zz_accum_fp_7},_zz_accum_fp_7_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l224_29 = {1'b1,_zz_when_Fp16Ops_l186_31[9 : 0]};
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
      _zz_accum_fp_7_1 = 10'h0;
    end else begin
      _zz_accum_fp_7_1 = _zz_when_Fp16Ops_l298_15[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_7 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_7));
  assign when_Fp16Ops_l306_7 = ($signed(_zz_when_Fp16Ops_l304_7) <= $signed(8'h0));
  assign when_Fp16Ops_l172_7 = (when_Fp16Ops_l178_7 && when_Fp16Ops_l180_7);
  assign when_Fp16Ops_l182_7 = (when_Fp16Ops_l184_7 && when_Fp16Ops_l186_7);
  assign when_MacArrayV2_l328 = (colCnt == 3'b111);
  assign when_MacArrayV2_l331 = (14'h0 < kRemain);
  assign when_MacArrayV2_l359 = (lat_mode == MODE_FP16);
  assign when_MacArrayV2_l359_1 = (lat_mode == MODE_FP16);
  assign when_MacArrayV2_l359_2 = (lat_mode == MODE_FP16);
  assign when_MacArrayV2_l359_3 = (lat_mode == MODE_FP16);
  assign when_MacArrayV2_l359_4 = (lat_mode == MODE_FP16);
  assign when_MacArrayV2_l359_5 = (lat_mode == MODE_FP16);
  assign when_MacArrayV2_l359_6 = (lat_mode == MODE_FP16);
  assign when_MacArrayV2_l359_7 = (lat_mode == MODE_FP16);
  assign when_MacArrayV2_l366 = ((lat_mode == MODE_FP16) && (! lat_outmode));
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
      accum_int_0 <= 32'h0;
      accum_int_1 <= 32'h0;
      accum_int_2 <= 32'h0;
      accum_int_3 <= 32'h0;
      accum_int_4 <= 32'h0;
      accum_int_5 <= 32'h0;
      accum_int_6 <= 32'h0;
      accum_int_7 <= 32'h0;
      accum_fp_0 <= 16'h0;
      accum_fp_1 <= 16'h0;
      accum_fp_2 <= 16'h0;
      accum_fp_3 <= 16'h0;
      accum_fp_4 <= 16'h0;
      accum_fp_5 <= 16'h0;
      accum_fp_6 <= 16'h0;
      accum_fp_7 <= 16'h0;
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
            if(when_MacArrayV2_l276) begin
              accum_int_0 <= 32'h0;
              accum_fp_0 <= 16'h0;
              accum_int_1 <= 32'h0;
              accum_fp_1 <= 16'h0;
              accum_int_2 <= 32'h0;
              accum_fp_2 <= 16'h0;
              accum_int_3 <= 32'h0;
              accum_fp_3 <= 16'h0;
              accum_int_4 <= 32'h0;
              accum_fp_4 <= 16'h0;
              accum_int_5 <= 32'h0;
              accum_fp_5 <= 16'h0;
              accum_int_6 <= 32'h0;
              accum_fp_6 <= 16'h0;
              accum_int_7 <= 32'h0;
              accum_fp_7 <= 16'h0;
            end
            rowCnt <= 3'b000;
            state_1 <= State_LOAD_WEIGHT;
            busy_reg <= 1'b1;
          end
        end
        State_LOAD_WEIGHT : begin
          busy_reg <= 1'b1;
          if(when_MacArrayV2_l294) begin
            if(_zz_2) begin
              pe_weight_fp_0_0 <= _zz_pe_weight_fp_0_0;
            end
            if(_zz_3) begin
              pe_weight_fp_1_0 <= _zz_pe_weight_fp_0_0;
            end
            if(_zz_4) begin
              pe_weight_fp_2_0 <= _zz_pe_weight_fp_0_0;
            end
            if(_zz_5) begin
              pe_weight_fp_3_0 <= _zz_pe_weight_fp_0_0;
            end
            if(_zz_6) begin
              pe_weight_fp_4_0 <= _zz_pe_weight_fp_0_0;
            end
            if(_zz_7) begin
              pe_weight_fp_5_0 <= _zz_pe_weight_fp_0_0;
            end
            if(_zz_8) begin
              pe_weight_fp_6_0 <= _zz_pe_weight_fp_0_0;
            end
            if(_zz_9) begin
              pe_weight_fp_7_0 <= _zz_pe_weight_fp_0_0;
            end
          end else begin
            if(_zz_11) begin
              pe_weight_int_0_0 <= _zz_pe_weight_int_0_0;
            end
            if(_zz_12) begin
              pe_weight_int_1_0 <= _zz_pe_weight_int_0_0;
            end
            if(_zz_13) begin
              pe_weight_int_2_0 <= _zz_pe_weight_int_0_0;
            end
            if(_zz_14) begin
              pe_weight_int_3_0 <= _zz_pe_weight_int_0_0;
            end
            if(_zz_15) begin
              pe_weight_int_4_0 <= _zz_pe_weight_int_0_0;
            end
            if(_zz_16) begin
              pe_weight_int_5_0 <= _zz_pe_weight_int_0_0;
            end
            if(_zz_17) begin
              pe_weight_int_6_0 <= _zz_pe_weight_int_0_0;
            end
            if(_zz_18) begin
              pe_weight_int_7_0 <= _zz_pe_weight_int_0_0;
            end
          end
          if(when_MacArrayV2_l294_1) begin
            if(_zz_2) begin
              pe_weight_fp_0_1 <= _zz_pe_weight_fp_0_1;
            end
            if(_zz_3) begin
              pe_weight_fp_1_1 <= _zz_pe_weight_fp_0_1;
            end
            if(_zz_4) begin
              pe_weight_fp_2_1 <= _zz_pe_weight_fp_0_1;
            end
            if(_zz_5) begin
              pe_weight_fp_3_1 <= _zz_pe_weight_fp_0_1;
            end
            if(_zz_6) begin
              pe_weight_fp_4_1 <= _zz_pe_weight_fp_0_1;
            end
            if(_zz_7) begin
              pe_weight_fp_5_1 <= _zz_pe_weight_fp_0_1;
            end
            if(_zz_8) begin
              pe_weight_fp_6_1 <= _zz_pe_weight_fp_0_1;
            end
            if(_zz_9) begin
              pe_weight_fp_7_1 <= _zz_pe_weight_fp_0_1;
            end
          end else begin
            if(_zz_11) begin
              pe_weight_int_0_1 <= _zz_pe_weight_int_0_1;
            end
            if(_zz_12) begin
              pe_weight_int_1_1 <= _zz_pe_weight_int_0_1;
            end
            if(_zz_13) begin
              pe_weight_int_2_1 <= _zz_pe_weight_int_0_1;
            end
            if(_zz_14) begin
              pe_weight_int_3_1 <= _zz_pe_weight_int_0_1;
            end
            if(_zz_15) begin
              pe_weight_int_4_1 <= _zz_pe_weight_int_0_1;
            end
            if(_zz_16) begin
              pe_weight_int_5_1 <= _zz_pe_weight_int_0_1;
            end
            if(_zz_17) begin
              pe_weight_int_6_1 <= _zz_pe_weight_int_0_1;
            end
            if(_zz_18) begin
              pe_weight_int_7_1 <= _zz_pe_weight_int_0_1;
            end
          end
          if(when_MacArrayV2_l294_2) begin
            if(_zz_2) begin
              pe_weight_fp_0_2 <= _zz_pe_weight_fp_0_2;
            end
            if(_zz_3) begin
              pe_weight_fp_1_2 <= _zz_pe_weight_fp_0_2;
            end
            if(_zz_4) begin
              pe_weight_fp_2_2 <= _zz_pe_weight_fp_0_2;
            end
            if(_zz_5) begin
              pe_weight_fp_3_2 <= _zz_pe_weight_fp_0_2;
            end
            if(_zz_6) begin
              pe_weight_fp_4_2 <= _zz_pe_weight_fp_0_2;
            end
            if(_zz_7) begin
              pe_weight_fp_5_2 <= _zz_pe_weight_fp_0_2;
            end
            if(_zz_8) begin
              pe_weight_fp_6_2 <= _zz_pe_weight_fp_0_2;
            end
            if(_zz_9) begin
              pe_weight_fp_7_2 <= _zz_pe_weight_fp_0_2;
            end
          end else begin
            if(_zz_11) begin
              pe_weight_int_0_2 <= _zz_pe_weight_int_0_2;
            end
            if(_zz_12) begin
              pe_weight_int_1_2 <= _zz_pe_weight_int_0_2;
            end
            if(_zz_13) begin
              pe_weight_int_2_2 <= _zz_pe_weight_int_0_2;
            end
            if(_zz_14) begin
              pe_weight_int_3_2 <= _zz_pe_weight_int_0_2;
            end
            if(_zz_15) begin
              pe_weight_int_4_2 <= _zz_pe_weight_int_0_2;
            end
            if(_zz_16) begin
              pe_weight_int_5_2 <= _zz_pe_weight_int_0_2;
            end
            if(_zz_17) begin
              pe_weight_int_6_2 <= _zz_pe_weight_int_0_2;
            end
            if(_zz_18) begin
              pe_weight_int_7_2 <= _zz_pe_weight_int_0_2;
            end
          end
          if(when_MacArrayV2_l294_3) begin
            if(_zz_2) begin
              pe_weight_fp_0_3 <= _zz_pe_weight_fp_0_3;
            end
            if(_zz_3) begin
              pe_weight_fp_1_3 <= _zz_pe_weight_fp_0_3;
            end
            if(_zz_4) begin
              pe_weight_fp_2_3 <= _zz_pe_weight_fp_0_3;
            end
            if(_zz_5) begin
              pe_weight_fp_3_3 <= _zz_pe_weight_fp_0_3;
            end
            if(_zz_6) begin
              pe_weight_fp_4_3 <= _zz_pe_weight_fp_0_3;
            end
            if(_zz_7) begin
              pe_weight_fp_5_3 <= _zz_pe_weight_fp_0_3;
            end
            if(_zz_8) begin
              pe_weight_fp_6_3 <= _zz_pe_weight_fp_0_3;
            end
            if(_zz_9) begin
              pe_weight_fp_7_3 <= _zz_pe_weight_fp_0_3;
            end
          end else begin
            if(_zz_11) begin
              pe_weight_int_0_3 <= _zz_pe_weight_int_0_3;
            end
            if(_zz_12) begin
              pe_weight_int_1_3 <= _zz_pe_weight_int_0_3;
            end
            if(_zz_13) begin
              pe_weight_int_2_3 <= _zz_pe_weight_int_0_3;
            end
            if(_zz_14) begin
              pe_weight_int_3_3 <= _zz_pe_weight_int_0_3;
            end
            if(_zz_15) begin
              pe_weight_int_4_3 <= _zz_pe_weight_int_0_3;
            end
            if(_zz_16) begin
              pe_weight_int_5_3 <= _zz_pe_weight_int_0_3;
            end
            if(_zz_17) begin
              pe_weight_int_6_3 <= _zz_pe_weight_int_0_3;
            end
            if(_zz_18) begin
              pe_weight_int_7_3 <= _zz_pe_weight_int_0_3;
            end
          end
          if(when_MacArrayV2_l294_4) begin
            if(_zz_2) begin
              pe_weight_fp_0_4 <= _zz_pe_weight_fp_0_4;
            end
            if(_zz_3) begin
              pe_weight_fp_1_4 <= _zz_pe_weight_fp_0_4;
            end
            if(_zz_4) begin
              pe_weight_fp_2_4 <= _zz_pe_weight_fp_0_4;
            end
            if(_zz_5) begin
              pe_weight_fp_3_4 <= _zz_pe_weight_fp_0_4;
            end
            if(_zz_6) begin
              pe_weight_fp_4_4 <= _zz_pe_weight_fp_0_4;
            end
            if(_zz_7) begin
              pe_weight_fp_5_4 <= _zz_pe_weight_fp_0_4;
            end
            if(_zz_8) begin
              pe_weight_fp_6_4 <= _zz_pe_weight_fp_0_4;
            end
            if(_zz_9) begin
              pe_weight_fp_7_4 <= _zz_pe_weight_fp_0_4;
            end
          end else begin
            if(_zz_11) begin
              pe_weight_int_0_4 <= _zz_pe_weight_int_0_4;
            end
            if(_zz_12) begin
              pe_weight_int_1_4 <= _zz_pe_weight_int_0_4;
            end
            if(_zz_13) begin
              pe_weight_int_2_4 <= _zz_pe_weight_int_0_4;
            end
            if(_zz_14) begin
              pe_weight_int_3_4 <= _zz_pe_weight_int_0_4;
            end
            if(_zz_15) begin
              pe_weight_int_4_4 <= _zz_pe_weight_int_0_4;
            end
            if(_zz_16) begin
              pe_weight_int_5_4 <= _zz_pe_weight_int_0_4;
            end
            if(_zz_17) begin
              pe_weight_int_6_4 <= _zz_pe_weight_int_0_4;
            end
            if(_zz_18) begin
              pe_weight_int_7_4 <= _zz_pe_weight_int_0_4;
            end
          end
          if(when_MacArrayV2_l294_5) begin
            if(_zz_2) begin
              pe_weight_fp_0_5 <= _zz_pe_weight_fp_0_5;
            end
            if(_zz_3) begin
              pe_weight_fp_1_5 <= _zz_pe_weight_fp_0_5;
            end
            if(_zz_4) begin
              pe_weight_fp_2_5 <= _zz_pe_weight_fp_0_5;
            end
            if(_zz_5) begin
              pe_weight_fp_3_5 <= _zz_pe_weight_fp_0_5;
            end
            if(_zz_6) begin
              pe_weight_fp_4_5 <= _zz_pe_weight_fp_0_5;
            end
            if(_zz_7) begin
              pe_weight_fp_5_5 <= _zz_pe_weight_fp_0_5;
            end
            if(_zz_8) begin
              pe_weight_fp_6_5 <= _zz_pe_weight_fp_0_5;
            end
            if(_zz_9) begin
              pe_weight_fp_7_5 <= _zz_pe_weight_fp_0_5;
            end
          end else begin
            if(_zz_11) begin
              pe_weight_int_0_5 <= _zz_pe_weight_int_0_5;
            end
            if(_zz_12) begin
              pe_weight_int_1_5 <= _zz_pe_weight_int_0_5;
            end
            if(_zz_13) begin
              pe_weight_int_2_5 <= _zz_pe_weight_int_0_5;
            end
            if(_zz_14) begin
              pe_weight_int_3_5 <= _zz_pe_weight_int_0_5;
            end
            if(_zz_15) begin
              pe_weight_int_4_5 <= _zz_pe_weight_int_0_5;
            end
            if(_zz_16) begin
              pe_weight_int_5_5 <= _zz_pe_weight_int_0_5;
            end
            if(_zz_17) begin
              pe_weight_int_6_5 <= _zz_pe_weight_int_0_5;
            end
            if(_zz_18) begin
              pe_weight_int_7_5 <= _zz_pe_weight_int_0_5;
            end
          end
          if(when_MacArrayV2_l294_6) begin
            if(_zz_2) begin
              pe_weight_fp_0_6 <= _zz_pe_weight_fp_0_6;
            end
            if(_zz_3) begin
              pe_weight_fp_1_6 <= _zz_pe_weight_fp_0_6;
            end
            if(_zz_4) begin
              pe_weight_fp_2_6 <= _zz_pe_weight_fp_0_6;
            end
            if(_zz_5) begin
              pe_weight_fp_3_6 <= _zz_pe_weight_fp_0_6;
            end
            if(_zz_6) begin
              pe_weight_fp_4_6 <= _zz_pe_weight_fp_0_6;
            end
            if(_zz_7) begin
              pe_weight_fp_5_6 <= _zz_pe_weight_fp_0_6;
            end
            if(_zz_8) begin
              pe_weight_fp_6_6 <= _zz_pe_weight_fp_0_6;
            end
            if(_zz_9) begin
              pe_weight_fp_7_6 <= _zz_pe_weight_fp_0_6;
            end
          end else begin
            if(_zz_11) begin
              pe_weight_int_0_6 <= _zz_pe_weight_int_0_6;
            end
            if(_zz_12) begin
              pe_weight_int_1_6 <= _zz_pe_weight_int_0_6;
            end
            if(_zz_13) begin
              pe_weight_int_2_6 <= _zz_pe_weight_int_0_6;
            end
            if(_zz_14) begin
              pe_weight_int_3_6 <= _zz_pe_weight_int_0_6;
            end
            if(_zz_15) begin
              pe_weight_int_4_6 <= _zz_pe_weight_int_0_6;
            end
            if(_zz_16) begin
              pe_weight_int_5_6 <= _zz_pe_weight_int_0_6;
            end
            if(_zz_17) begin
              pe_weight_int_6_6 <= _zz_pe_weight_int_0_6;
            end
            if(_zz_18) begin
              pe_weight_int_7_6 <= _zz_pe_weight_int_0_6;
            end
          end
          if(when_MacArrayV2_l294_7) begin
            if(_zz_2) begin
              pe_weight_fp_0_7 <= _zz_pe_weight_fp_0_7;
            end
            if(_zz_3) begin
              pe_weight_fp_1_7 <= _zz_pe_weight_fp_0_7;
            end
            if(_zz_4) begin
              pe_weight_fp_2_7 <= _zz_pe_weight_fp_0_7;
            end
            if(_zz_5) begin
              pe_weight_fp_3_7 <= _zz_pe_weight_fp_0_7;
            end
            if(_zz_6) begin
              pe_weight_fp_4_7 <= _zz_pe_weight_fp_0_7;
            end
            if(_zz_7) begin
              pe_weight_fp_5_7 <= _zz_pe_weight_fp_0_7;
            end
            if(_zz_8) begin
              pe_weight_fp_6_7 <= _zz_pe_weight_fp_0_7;
            end
            if(_zz_9) begin
              pe_weight_fp_7_7 <= _zz_pe_weight_fp_0_7;
            end
          end else begin
            if(_zz_11) begin
              pe_weight_int_0_7 <= _zz_pe_weight_int_0_7;
            end
            if(_zz_12) begin
              pe_weight_int_1_7 <= _zz_pe_weight_int_0_7;
            end
            if(_zz_13) begin
              pe_weight_int_2_7 <= _zz_pe_weight_int_0_7;
            end
            if(_zz_14) begin
              pe_weight_int_3_7 <= _zz_pe_weight_int_0_7;
            end
            if(_zz_15) begin
              pe_weight_int_4_7 <= _zz_pe_weight_int_0_7;
            end
            if(_zz_16) begin
              pe_weight_int_5_7 <= _zz_pe_weight_int_0_7;
            end
            if(_zz_17) begin
              pe_weight_int_6_7 <= _zz_pe_weight_int_0_7;
            end
            if(_zz_18) begin
              pe_weight_int_7_7 <= _zz_pe_weight_int_0_7;
            end
          end
          if(when_MacArrayV2_l303) begin
            rowCnt <= 3'b000;
            colCnt <= 3'b000;
            state_1 <= State_COMPUTE;
          end else begin
            rowCnt <= (rowCnt + 3'b001);
          end
        end
        State_COMPUTE : begin
          busy_reg <= 1'b1;
          if(when_MacArrayV2_l316) begin
            accum_fp_0 <= _zz_accum_fp_0;
          end else begin
            accum_int_0 <= ($signed(accum_int_0) + $signed(_zz_accum_int_0));
          end
          if(when_MacArrayV2_l316_1) begin
            accum_fp_1 <= _zz_accum_fp_1;
          end else begin
            accum_int_1 <= ($signed(accum_int_1) + $signed(_zz_accum_int_1));
          end
          if(when_MacArrayV2_l316_2) begin
            accum_fp_2 <= _zz_accum_fp_2;
          end else begin
            accum_int_2 <= ($signed(accum_int_2) + $signed(_zz_accum_int_2));
          end
          if(when_MacArrayV2_l316_3) begin
            accum_fp_3 <= _zz_accum_fp_3;
          end else begin
            accum_int_3 <= ($signed(accum_int_3) + $signed(_zz_accum_int_3));
          end
          if(when_MacArrayV2_l316_4) begin
            accum_fp_4 <= _zz_accum_fp_4;
          end else begin
            accum_int_4 <= ($signed(accum_int_4) + $signed(_zz_accum_int_4));
          end
          if(when_MacArrayV2_l316_5) begin
            accum_fp_5 <= _zz_accum_fp_5;
          end else begin
            accum_int_5 <= ($signed(accum_int_5) + $signed(_zz_accum_int_5));
          end
          if(when_MacArrayV2_l316_6) begin
            accum_fp_6 <= _zz_accum_fp_6;
          end else begin
            accum_int_6 <= ($signed(accum_int_6) + $signed(_zz_accum_int_6));
          end
          if(when_MacArrayV2_l316_7) begin
            accum_fp_7 <= _zz_accum_fp_7;
          end else begin
            accum_int_7 <= ($signed(accum_int_7) + $signed(_zz_accum_int_7));
          end
          if(when_MacArrayV2_l328) begin
            colCnt <= 3'b000;
            if(when_MacArrayV2_l331) begin
              kRemain <= (kRemain - 14'h0001);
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
          if(when_MacArrayV2_l359) begin
            result_raw_reg_0 <= {16'h0,accum_fp_0};
          end else begin
            result_raw_reg_0 <= accum_int_0;
          end
          if(when_MacArrayV2_l359_1) begin
            result_raw_reg_1 <= {16'h0,accum_fp_1};
          end else begin
            result_raw_reg_1 <= accum_int_1;
          end
          if(when_MacArrayV2_l359_2) begin
            result_raw_reg_2 <= {16'h0,accum_fp_2};
          end else begin
            result_raw_reg_2 <= accum_int_2;
          end
          if(when_MacArrayV2_l359_3) begin
            result_raw_reg_3 <= {16'h0,accum_fp_3};
          end else begin
            result_raw_reg_3 <= accum_int_3;
          end
          if(when_MacArrayV2_l359_4) begin
            result_raw_reg_4 <= {16'h0,accum_fp_4};
          end else begin
            result_raw_reg_4 <= accum_int_4;
          end
          if(when_MacArrayV2_l359_5) begin
            result_raw_reg_5 <= {16'h0,accum_fp_5};
          end else begin
            result_raw_reg_5 <= accum_int_5;
          end
          if(when_MacArrayV2_l359_6) begin
            result_raw_reg_6 <= {16'h0,accum_fp_6};
          end else begin
            result_raw_reg_6 <= accum_int_6;
          end
          if(when_MacArrayV2_l359_7) begin
            result_raw_reg_7 <= {16'h0,accum_fp_7};
          end else begin
            result_raw_reg_7 <= accum_int_7;
          end
          if(when_MacArrayV2_l366) begin
            result_fp16_reg_0 <= accum_fp_0;
            result_fp16_reg_1 <= accum_fp_1;
            result_fp16_reg_2 <= accum_fp_2;
            result_fp16_reg_3 <= accum_fp_3;
            result_fp16_reg_4 <= accum_fp_4;
            result_fp16_reg_5 <= accum_fp_5;
            result_fp16_reg_6 <= accum_fp_6;
            result_fp16_reg_7 <= accum_fp_7;
          end
          done_reg <= 1'b1;
          state_1 <= State_IDLE;
        end
      endcase
    end
  end


endmodule
