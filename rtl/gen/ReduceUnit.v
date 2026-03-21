// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : ReduceUnit
// Git hash  : 9cfbc518144097384f803537f5ececbd9011be0c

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

  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_2_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_2_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_2_3;
  wire       [10:0]   _zz__zz_when_ReduceUnit_l90_3;
  wire       [3:0]    _zz__zz_when_ReduceUnit_l90_3_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_3_2;
  wire       [10:0]   _zz__zz_when_ReduceUnit_l90_2;
  wire       [3:0]    _zz__zz_when_ReduceUnit_l90_2_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_2_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_2_3;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_4;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_4_1;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_4_2;
  wire       [11:0]   _zz__zz_when_ReduceUnit_l90_4_3;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_4_4;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_4_5;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_4_6;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_4_7;
  wire       [11:0]   _zz__zz_when_ReduceUnit_l90_4_8;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_4_9;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_5;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_5;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_5_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_5_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_5_3;
  wire       [10:0]   _zz__zz_when_ReduceUnit_l90_9;
  wire       [3:0]    _zz__zz_when_ReduceUnit_l90_9_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_9_2;
  wire       [10:0]   _zz__zz_when_ReduceUnit_l90_8;
  wire       [3:0]    _zz__zz_when_ReduceUnit_l90_8_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_8_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_8_3;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_10;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_10_1;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_10_2;
  wire       [11:0]   _zz__zz_when_ReduceUnit_l90_10_3;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_10_4;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_10_5;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_10_6;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_10_7;
  wire       [11:0]   _zz__zz_when_ReduceUnit_l90_10_8;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_10_9;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_11;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_8;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_8_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_8_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_8_3;
  wire       [10:0]   _zz__zz_when_ReduceUnit_l90_15;
  wire       [3:0]    _zz__zz_when_ReduceUnit_l90_15_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_15_2;
  wire       [10:0]   _zz__zz_when_ReduceUnit_l90_14;
  wire       [3:0]    _zz__zz_when_ReduceUnit_l90_14_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_14_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_14_3;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_16;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_16_1;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_16_2;
  wire       [11:0]   _zz__zz_when_ReduceUnit_l90_16_3;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_16_4;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_16_5;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_16_6;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_16_7;
  wire       [11:0]   _zz__zz_when_ReduceUnit_l90_16_8;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_16_9;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_17;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_11;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_11_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_11_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_11_3;
  wire       [10:0]   _zz__zz_when_ReduceUnit_l90_21;
  wire       [3:0]    _zz__zz_when_ReduceUnit_l90_21_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_21_2;
  wire       [10:0]   _zz__zz_when_ReduceUnit_l90_20;
  wire       [3:0]    _zz__zz_when_ReduceUnit_l90_20_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_20_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_20_3;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_22;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_22_1;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_22_2;
  wire       [11:0]   _zz__zz_when_ReduceUnit_l90_22_3;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_22_4;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_22_5;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_22_6;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_22_7;
  wire       [11:0]   _zz__zz_when_ReduceUnit_l90_22_8;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_22_9;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_23;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_14;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_14_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_14_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_14_3;
  wire       [10:0]   _zz__zz_when_ReduceUnit_l90_27;
  wire       [3:0]    _zz__zz_when_ReduceUnit_l90_27_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_27_2;
  wire       [10:0]   _zz__zz_when_ReduceUnit_l90_26;
  wire       [3:0]    _zz__zz_when_ReduceUnit_l90_26_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_26_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_26_3;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_28;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_28_1;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_28_2;
  wire       [11:0]   _zz__zz_when_ReduceUnit_l90_28_3;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_28_4;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_28_5;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_28_6;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_28_7;
  wire       [11:0]   _zz__zz_when_ReduceUnit_l90_28_8;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_28_9;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_29;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_17;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_17_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_17_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_17_3;
  wire       [10:0]   _zz__zz_when_ReduceUnit_l90_33;
  wire       [3:0]    _zz__zz_when_ReduceUnit_l90_33_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_33_2;
  wire       [10:0]   _zz__zz_when_ReduceUnit_l90_32;
  wire       [3:0]    _zz__zz_when_ReduceUnit_l90_32_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_32_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_32_3;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_34;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_34_1;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_34_2;
  wire       [11:0]   _zz__zz_when_ReduceUnit_l90_34_3;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_34_4;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_34_5;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_34_6;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_34_7;
  wire       [11:0]   _zz__zz_when_ReduceUnit_l90_34_8;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_34_9;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_35;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_20;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_20_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_20_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_20_3;
  wire       [10:0]   _zz__zz_sumResult_3;
  wire       [3:0]    _zz__zz_sumResult_3_1;
  wire       [5:0]    _zz__zz_sumResult_3_2;
  wire       [10:0]   _zz__zz_sumResult_2;
  wire       [3:0]    _zz__zz_sumResult_2_1;
  wire       [5:0]    _zz__zz_sumResult_2_2;
  wire       [5:0]    _zz__zz_sumResult_2_3;
  wire       [12:0]   _zz__zz_sumResult_5;
  wire       [12:0]   _zz__zz_sumResult_5_1;
  wire       [12:0]   _zz__zz_sumResult_5_2;
  wire       [11:0]   _zz__zz_sumResult_5_3;
  wire       [12:0]   _zz__zz_sumResult_5_4;
  wire       [12:0]   _zz__zz_sumResult_5_5;
  wire       [12:0]   _zz__zz_sumResult_5_6;
  wire       [12:0]   _zz__zz_sumResult_5_7;
  wire       [11:0]   _zz__zz_sumResult_5_8;
  wire       [12:0]   _zz__zz_sumResult_5_9;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_36;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_23;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_23_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_23_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_23_3;
  wire       [10:0]   _zz__zz_when_ReduceUnit_l90_40;
  wire       [3:0]    _zz__zz_when_ReduceUnit_l90_40_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_40_2;
  wire       [10:0]   _zz__zz_when_ReduceUnit_l90_39;
  wire       [3:0]    _zz__zz_when_ReduceUnit_l90_39_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_39_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_39_3;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_41;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_41_1;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_41_2;
  wire       [11:0]   _zz__zz_when_ReduceUnit_l90_41_3;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_41_4;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_41_5;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_41_6;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_41_7;
  wire       [11:0]   _zz__zz_when_ReduceUnit_l90_41_8;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_41_9;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_42;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_26;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_26_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_26_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_26_3;
  wire       [10:0]   _zz__zz_when_ReduceUnit_l90_46;
  wire       [3:0]    _zz__zz_when_ReduceUnit_l90_46_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_46_2;
  wire       [10:0]   _zz__zz_when_ReduceUnit_l90_45;
  wire       [3:0]    _zz__zz_when_ReduceUnit_l90_45_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_45_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_45_3;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_47;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_47_1;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_47_2;
  wire       [11:0]   _zz__zz_when_ReduceUnit_l90_47_3;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_47_4;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_47_5;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_47_6;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_47_7;
  wire       [11:0]   _zz__zz_when_ReduceUnit_l90_47_8;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_47_9;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_48;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_29;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_29_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_29_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_29_3;
  wire       [10:0]   _zz__zz_when_ReduceUnit_l90_52;
  wire       [3:0]    _zz__zz_when_ReduceUnit_l90_52_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_52_2;
  wire       [10:0]   _zz__zz_when_ReduceUnit_l90_51;
  wire       [3:0]    _zz__zz_when_ReduceUnit_l90_51_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_51_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_51_3;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_53;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_53_1;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_53_2;
  wire       [11:0]   _zz__zz_when_ReduceUnit_l90_53_3;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_53_4;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_53_5;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_53_6;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_53_7;
  wire       [11:0]   _zz__zz_when_ReduceUnit_l90_53_8;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_53_9;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_54;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_32;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_32_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_32_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_32_3;
  wire       [10:0]   _zz__zz_when_ReduceUnit_l90_58;
  wire       [3:0]    _zz__zz_when_ReduceUnit_l90_58_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_58_2;
  wire       [10:0]   _zz__zz_when_ReduceUnit_l90_57;
  wire       [3:0]    _zz__zz_when_ReduceUnit_l90_57_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_57_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_57_3;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_59;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_59_1;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_59_2;
  wire       [11:0]   _zz__zz_when_ReduceUnit_l90_59_3;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_59_4;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_59_5;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_59_6;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_59_7;
  wire       [11:0]   _zz__zz_when_ReduceUnit_l90_59_8;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_59_9;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_60;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_35;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_35_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_35_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_35_3;
  wire       [10:0]   _zz__zz_when_ReduceUnit_l90_64;
  wire       [3:0]    _zz__zz_when_ReduceUnit_l90_64_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_64_2;
  wire       [10:0]   _zz__zz_when_ReduceUnit_l90_63;
  wire       [3:0]    _zz__zz_when_ReduceUnit_l90_63_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_63_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_63_3;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_65;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_65_1;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_65_2;
  wire       [11:0]   _zz__zz_when_ReduceUnit_l90_65_3;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_65_4;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_65_5;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_65_6;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_65_7;
  wire       [11:0]   _zz__zz_when_ReduceUnit_l90_65_8;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_65_9;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_66;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_38;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_38_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_38_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_38_3;
  wire       [10:0]   _zz__zz_when_ReduceUnit_l90_70;
  wire       [3:0]    _zz__zz_when_ReduceUnit_l90_70_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_70_2;
  wire       [10:0]   _zz__zz_when_ReduceUnit_l90_69;
  wire       [3:0]    _zz__zz_when_ReduceUnit_l90_69_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_69_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_69_3;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_71;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_71_1;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_71_2;
  wire       [11:0]   _zz__zz_when_ReduceUnit_l90_71_3;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_71_4;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_71_5;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_71_6;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_71_7;
  wire       [11:0]   _zz__zz_when_ReduceUnit_l90_71_8;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_71_9;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_72;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_41;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_41_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_41_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l65_41_3;
  wire       [10:0]   _zz__zz_when_ReduceUnit_l90_76;
  wire       [3:0]    _zz__zz_when_ReduceUnit_l90_76_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_76_2;
  wire       [10:0]   _zz__zz_when_ReduceUnit_l90_75;
  wire       [3:0]    _zz__zz_when_ReduceUnit_l90_75_1;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_75_2;
  wire       [5:0]    _zz__zz_when_ReduceUnit_l90_75_3;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_77;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_77_1;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_77_2;
  wire       [11:0]   _zz__zz_when_ReduceUnit_l90_77_3;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_77_4;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_77_5;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_77_6;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_77_7;
  wire       [11:0]   _zz__zz_when_ReduceUnit_l90_77_8;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_77_9;
  wire       [12:0]   _zz__zz_when_ReduceUnit_l90_78;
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
  wire                when_ReduceUnit_l47;
  wire                when_ReduceUnit_l49;
  reg        [15:0]   _zz_sumL0_0;
  wire       [4:0]    _zz_when_ReduceUnit_l65;
  wire       [4:0]    _zz_when_ReduceUnit_l65_1;
  wire       [10:0]   _zz_when_ReduceUnit_l90;
  wire       [10:0]   _zz_when_ReduceUnit_l90_1;
  wire       [5:0]    _zz_when_ReduceUnit_l65_2;
  reg        [11:0]   _zz_when_ReduceUnit_l90_2;
  reg        [11:0]   _zz_when_ReduceUnit_l90_3;
  reg        [4:0]    _zz_when_ReduceUnit_l115;
  wire                when_ReduceUnit_l65;
  wire       [12:0]   _zz_when_ReduceUnit_l90_4;
  wire                _zz_sumL0_0_1;
  wire       [12:0]   _zz_when_ReduceUnit_l90_5;
  reg        [4:0]    _zz_when_ReduceUnit_l115_1;
  reg        [9:0]    _zz_sumL0_0_2;
  wire                when_ReduceUnit_l90;
  wire                when_ReduceUnit_l94;
  wire                when_ReduceUnit_l97;
  wire                when_ReduceUnit_l100;
  wire                when_ReduceUnit_l103;
  wire                when_ReduceUnit_l106;
  wire                when_ReduceUnit_l115;
  wire                when_ReduceUnit_l47_1;
  wire                when_ReduceUnit_l49_1;
  reg        [15:0]   _zz_sumL0_1;
  wire       [4:0]    _zz_when_ReduceUnit_l65_3;
  wire       [4:0]    _zz_when_ReduceUnit_l65_4;
  wire       [10:0]   _zz_when_ReduceUnit_l90_6;
  wire       [10:0]   _zz_when_ReduceUnit_l90_7;
  wire       [5:0]    _zz_when_ReduceUnit_l65_5;
  reg        [11:0]   _zz_when_ReduceUnit_l90_8;
  reg        [11:0]   _zz_when_ReduceUnit_l90_9;
  reg        [4:0]    _zz_when_ReduceUnit_l115_2;
  wire                when_ReduceUnit_l65_1;
  wire       [12:0]   _zz_when_ReduceUnit_l90_10;
  wire                _zz_sumL0_1_1;
  wire       [12:0]   _zz_when_ReduceUnit_l90_11;
  reg        [4:0]    _zz_when_ReduceUnit_l115_3;
  reg        [9:0]    _zz_sumL0_1_2;
  wire                when_ReduceUnit_l90_1;
  wire                when_ReduceUnit_l94_1;
  wire                when_ReduceUnit_l97_1;
  wire                when_ReduceUnit_l100_1;
  wire                when_ReduceUnit_l103_1;
  wire                when_ReduceUnit_l106_1;
  wire                when_ReduceUnit_l115_1;
  wire                when_ReduceUnit_l47_2;
  wire                when_ReduceUnit_l49_2;
  reg        [15:0]   _zz_sumL0_2;
  wire       [4:0]    _zz_when_ReduceUnit_l65_6;
  wire       [4:0]    _zz_when_ReduceUnit_l65_7;
  wire       [10:0]   _zz_when_ReduceUnit_l90_12;
  wire       [10:0]   _zz_when_ReduceUnit_l90_13;
  wire       [5:0]    _zz_when_ReduceUnit_l65_8;
  reg        [11:0]   _zz_when_ReduceUnit_l90_14;
  reg        [11:0]   _zz_when_ReduceUnit_l90_15;
  reg        [4:0]    _zz_when_ReduceUnit_l115_4;
  wire                when_ReduceUnit_l65_2;
  wire       [12:0]   _zz_when_ReduceUnit_l90_16;
  wire                _zz_sumL0_2_1;
  wire       [12:0]   _zz_when_ReduceUnit_l90_17;
  reg        [4:0]    _zz_when_ReduceUnit_l115_5;
  reg        [9:0]    _zz_sumL0_2_2;
  wire                when_ReduceUnit_l90_2;
  wire                when_ReduceUnit_l94_2;
  wire                when_ReduceUnit_l97_2;
  wire                when_ReduceUnit_l100_2;
  wire                when_ReduceUnit_l103_2;
  wire                when_ReduceUnit_l106_2;
  wire                when_ReduceUnit_l115_2;
  wire                when_ReduceUnit_l47_3;
  wire                when_ReduceUnit_l49_3;
  reg        [15:0]   _zz_sumL0_3;
  wire       [4:0]    _zz_when_ReduceUnit_l65_9;
  wire       [4:0]    _zz_when_ReduceUnit_l65_10;
  wire       [10:0]   _zz_when_ReduceUnit_l90_18;
  wire       [10:0]   _zz_when_ReduceUnit_l90_19;
  wire       [5:0]    _zz_when_ReduceUnit_l65_11;
  reg        [11:0]   _zz_when_ReduceUnit_l90_20;
  reg        [11:0]   _zz_when_ReduceUnit_l90_21;
  reg        [4:0]    _zz_when_ReduceUnit_l115_6;
  wire                when_ReduceUnit_l65_3;
  wire       [12:0]   _zz_when_ReduceUnit_l90_22;
  wire                _zz_sumL0_3_1;
  wire       [12:0]   _zz_when_ReduceUnit_l90_23;
  reg        [4:0]    _zz_when_ReduceUnit_l115_7;
  reg        [9:0]    _zz_sumL0_3_2;
  wire                when_ReduceUnit_l90_3;
  wire                when_ReduceUnit_l94_3;
  wire                when_ReduceUnit_l97_3;
  wire                when_ReduceUnit_l100_3;
  wire                when_ReduceUnit_l103_3;
  wire                when_ReduceUnit_l106_3;
  wire                when_ReduceUnit_l115_3;
  wire       [15:0]   sumL1_0;
  wire       [15:0]   sumL1_1;
  wire                when_ReduceUnit_l47_4;
  wire                when_ReduceUnit_l49_4;
  reg        [15:0]   _zz_sumL1_0;
  wire       [4:0]    _zz_when_ReduceUnit_l65_12;
  wire       [4:0]    _zz_when_ReduceUnit_l65_13;
  wire       [10:0]   _zz_when_ReduceUnit_l90_24;
  wire       [10:0]   _zz_when_ReduceUnit_l90_25;
  wire       [5:0]    _zz_when_ReduceUnit_l65_14;
  reg        [11:0]   _zz_when_ReduceUnit_l90_26;
  reg        [11:0]   _zz_when_ReduceUnit_l90_27;
  reg        [4:0]    _zz_when_ReduceUnit_l115_8;
  wire                when_ReduceUnit_l65_4;
  wire       [12:0]   _zz_when_ReduceUnit_l90_28;
  wire                _zz_sumL1_0_1;
  wire       [12:0]   _zz_when_ReduceUnit_l90_29;
  reg        [4:0]    _zz_when_ReduceUnit_l115_9;
  reg        [9:0]    _zz_sumL1_0_2;
  wire                when_ReduceUnit_l90_4;
  wire                when_ReduceUnit_l94_4;
  wire                when_ReduceUnit_l97_4;
  wire                when_ReduceUnit_l100_4;
  wire                when_ReduceUnit_l103_4;
  wire                when_ReduceUnit_l106_4;
  wire                when_ReduceUnit_l115_4;
  wire                when_ReduceUnit_l47_5;
  wire                when_ReduceUnit_l49_5;
  reg        [15:0]   _zz_sumL1_1;
  wire       [4:0]    _zz_when_ReduceUnit_l65_15;
  wire       [4:0]    _zz_when_ReduceUnit_l65_16;
  wire       [10:0]   _zz_when_ReduceUnit_l90_30;
  wire       [10:0]   _zz_when_ReduceUnit_l90_31;
  wire       [5:0]    _zz_when_ReduceUnit_l65_17;
  reg        [11:0]   _zz_when_ReduceUnit_l90_32;
  reg        [11:0]   _zz_when_ReduceUnit_l90_33;
  reg        [4:0]    _zz_when_ReduceUnit_l115_10;
  wire                when_ReduceUnit_l65_5;
  wire       [12:0]   _zz_when_ReduceUnit_l90_34;
  wire                _zz_sumL1_1_1;
  wire       [12:0]   _zz_when_ReduceUnit_l90_35;
  reg        [4:0]    _zz_when_ReduceUnit_l115_11;
  reg        [9:0]    _zz_sumL1_1_2;
  wire                when_ReduceUnit_l90_5;
  wire                when_ReduceUnit_l94_5;
  wire                when_ReduceUnit_l97_5;
  wire                when_ReduceUnit_l100_5;
  wire                when_ReduceUnit_l103_5;
  wire                when_ReduceUnit_l106_5;
  wire                when_ReduceUnit_l115_5;
  wire                when_ReduceUnit_l47_6;
  wire                when_ReduceUnit_l49_6;
  reg        [15:0]   sumResult;
  wire       [4:0]    _zz_when_ReduceUnit_l65_18;
  wire       [4:0]    _zz_when_ReduceUnit_l65_19;
  wire       [10:0]   _zz_sumResult;
  wire       [10:0]   _zz_sumResult_1;
  wire       [5:0]    _zz_when_ReduceUnit_l65_20;
  reg        [11:0]   _zz_sumResult_2;
  reg        [11:0]   _zz_sumResult_3;
  reg        [4:0]    _zz_sumResult_4;
  wire                when_ReduceUnit_l65_6;
  wire       [12:0]   _zz_sumResult_5;
  wire                _zz_sumResult_6;
  wire       [12:0]   _zz_when_ReduceUnit_l90_36;
  reg        [4:0]    _zz_sumResult_7;
  reg        [9:0]    _zz_sumResult_8;
  wire                when_ReduceUnit_l90_6;
  wire                when_ReduceUnit_l94_6;
  wire                when_ReduceUnit_l97_6;
  wire                when_ReduceUnit_l100_6;
  wire                when_ReduceUnit_l103_6;
  wire                when_ReduceUnit_l106_6;
  wire                when_ReduceUnit_l115_6;
  wire       [15:0]   prefixVals_0;
  wire       [15:0]   prefixVals_1;
  wire       [15:0]   prefixVals_2;
  wire       [15:0]   prefixVals_3;
  wire       [15:0]   prefixVals_4;
  wire       [15:0]   prefixVals_5;
  wire       [15:0]   prefixVals_6;
  wire       [15:0]   prefixVals_7;
  wire                when_ReduceUnit_l47_7;
  wire                when_ReduceUnit_l49_7;
  reg        [15:0]   _zz_prefixVals_1;
  wire       [4:0]    _zz_when_ReduceUnit_l65_21;
  wire       [4:0]    _zz_when_ReduceUnit_l65_22;
  wire       [10:0]   _zz_when_ReduceUnit_l90_37;
  wire       [10:0]   _zz_when_ReduceUnit_l90_38;
  wire       [5:0]    _zz_when_ReduceUnit_l65_23;
  reg        [11:0]   _zz_when_ReduceUnit_l90_39;
  reg        [11:0]   _zz_when_ReduceUnit_l90_40;
  reg        [4:0]    _zz_when_ReduceUnit_l115_12;
  wire                when_ReduceUnit_l65_7;
  wire       [12:0]   _zz_when_ReduceUnit_l90_41;
  wire                _zz_prefixVals_1_1;
  wire       [12:0]   _zz_when_ReduceUnit_l90_42;
  reg        [4:0]    _zz_when_ReduceUnit_l115_13;
  reg        [9:0]    _zz_prefixVals_1_2;
  wire                when_ReduceUnit_l90_7;
  wire                when_ReduceUnit_l94_7;
  wire                when_ReduceUnit_l97_7;
  wire                when_ReduceUnit_l100_7;
  wire                when_ReduceUnit_l103_7;
  wire                when_ReduceUnit_l106_7;
  wire                when_ReduceUnit_l115_7;
  wire                when_ReduceUnit_l47_8;
  wire                when_ReduceUnit_l49_8;
  reg        [15:0]   _zz_prefixVals_2;
  wire       [4:0]    _zz_when_ReduceUnit_l65_24;
  wire       [4:0]    _zz_when_ReduceUnit_l65_25;
  wire       [10:0]   _zz_when_ReduceUnit_l90_43;
  wire       [10:0]   _zz_when_ReduceUnit_l90_44;
  wire       [5:0]    _zz_when_ReduceUnit_l65_26;
  reg        [11:0]   _zz_when_ReduceUnit_l90_45;
  reg        [11:0]   _zz_when_ReduceUnit_l90_46;
  reg        [4:0]    _zz_when_ReduceUnit_l115_14;
  wire                when_ReduceUnit_l65_8;
  wire       [12:0]   _zz_when_ReduceUnit_l90_47;
  wire                _zz_prefixVals_2_1;
  wire       [12:0]   _zz_when_ReduceUnit_l90_48;
  reg        [4:0]    _zz_when_ReduceUnit_l115_15;
  reg        [9:0]    _zz_prefixVals_2_2;
  wire                when_ReduceUnit_l90_8;
  wire                when_ReduceUnit_l94_8;
  wire                when_ReduceUnit_l97_8;
  wire                when_ReduceUnit_l100_8;
  wire                when_ReduceUnit_l103_8;
  wire                when_ReduceUnit_l106_8;
  wire                when_ReduceUnit_l115_8;
  wire                when_ReduceUnit_l47_9;
  wire                when_ReduceUnit_l49_9;
  reg        [15:0]   _zz_prefixVals_3;
  wire       [4:0]    _zz_when_ReduceUnit_l65_27;
  wire       [4:0]    _zz_when_ReduceUnit_l65_28;
  wire       [10:0]   _zz_when_ReduceUnit_l90_49;
  wire       [10:0]   _zz_when_ReduceUnit_l90_50;
  wire       [5:0]    _zz_when_ReduceUnit_l65_29;
  reg        [11:0]   _zz_when_ReduceUnit_l90_51;
  reg        [11:0]   _zz_when_ReduceUnit_l90_52;
  reg        [4:0]    _zz_when_ReduceUnit_l115_16;
  wire                when_ReduceUnit_l65_9;
  wire       [12:0]   _zz_when_ReduceUnit_l90_53;
  wire                _zz_prefixVals_3_1;
  wire       [12:0]   _zz_when_ReduceUnit_l90_54;
  reg        [4:0]    _zz_when_ReduceUnit_l115_17;
  reg        [9:0]    _zz_prefixVals_3_2;
  wire                when_ReduceUnit_l90_9;
  wire                when_ReduceUnit_l94_9;
  wire                when_ReduceUnit_l97_9;
  wire                when_ReduceUnit_l100_9;
  wire                when_ReduceUnit_l103_9;
  wire                when_ReduceUnit_l106_9;
  wire                when_ReduceUnit_l115_9;
  wire                when_ReduceUnit_l47_10;
  wire                when_ReduceUnit_l49_10;
  reg        [15:0]   _zz_prefixVals_4;
  wire       [4:0]    _zz_when_ReduceUnit_l65_30;
  wire       [4:0]    _zz_when_ReduceUnit_l65_31;
  wire       [10:0]   _zz_when_ReduceUnit_l90_55;
  wire       [10:0]   _zz_when_ReduceUnit_l90_56;
  wire       [5:0]    _zz_when_ReduceUnit_l65_32;
  reg        [11:0]   _zz_when_ReduceUnit_l90_57;
  reg        [11:0]   _zz_when_ReduceUnit_l90_58;
  reg        [4:0]    _zz_when_ReduceUnit_l115_18;
  wire                when_ReduceUnit_l65_10;
  wire       [12:0]   _zz_when_ReduceUnit_l90_59;
  wire                _zz_prefixVals_4_1;
  wire       [12:0]   _zz_when_ReduceUnit_l90_60;
  reg        [4:0]    _zz_when_ReduceUnit_l115_19;
  reg        [9:0]    _zz_prefixVals_4_2;
  wire                when_ReduceUnit_l90_10;
  wire                when_ReduceUnit_l94_10;
  wire                when_ReduceUnit_l97_10;
  wire                when_ReduceUnit_l100_10;
  wire                when_ReduceUnit_l103_10;
  wire                when_ReduceUnit_l106_10;
  wire                when_ReduceUnit_l115_10;
  wire                when_ReduceUnit_l47_11;
  wire                when_ReduceUnit_l49_11;
  reg        [15:0]   _zz_prefixVals_5;
  wire       [4:0]    _zz_when_ReduceUnit_l65_33;
  wire       [4:0]    _zz_when_ReduceUnit_l65_34;
  wire       [10:0]   _zz_when_ReduceUnit_l90_61;
  wire       [10:0]   _zz_when_ReduceUnit_l90_62;
  wire       [5:0]    _zz_when_ReduceUnit_l65_35;
  reg        [11:0]   _zz_when_ReduceUnit_l90_63;
  reg        [11:0]   _zz_when_ReduceUnit_l90_64;
  reg        [4:0]    _zz_when_ReduceUnit_l115_20;
  wire                when_ReduceUnit_l65_11;
  wire       [12:0]   _zz_when_ReduceUnit_l90_65;
  wire                _zz_prefixVals_5_1;
  wire       [12:0]   _zz_when_ReduceUnit_l90_66;
  reg        [4:0]    _zz_when_ReduceUnit_l115_21;
  reg        [9:0]    _zz_prefixVals_5_2;
  wire                when_ReduceUnit_l90_11;
  wire                when_ReduceUnit_l94_11;
  wire                when_ReduceUnit_l97_11;
  wire                when_ReduceUnit_l100_11;
  wire                when_ReduceUnit_l103_11;
  wire                when_ReduceUnit_l106_11;
  wire                when_ReduceUnit_l115_11;
  wire                when_ReduceUnit_l47_12;
  wire                when_ReduceUnit_l49_12;
  reg        [15:0]   _zz_prefixVals_6;
  wire       [4:0]    _zz_when_ReduceUnit_l65_36;
  wire       [4:0]    _zz_when_ReduceUnit_l65_37;
  wire       [10:0]   _zz_when_ReduceUnit_l90_67;
  wire       [10:0]   _zz_when_ReduceUnit_l90_68;
  wire       [5:0]    _zz_when_ReduceUnit_l65_38;
  reg        [11:0]   _zz_when_ReduceUnit_l90_69;
  reg        [11:0]   _zz_when_ReduceUnit_l90_70;
  reg        [4:0]    _zz_when_ReduceUnit_l115_22;
  wire                when_ReduceUnit_l65_12;
  wire       [12:0]   _zz_when_ReduceUnit_l90_71;
  wire                _zz_prefixVals_6_1;
  wire       [12:0]   _zz_when_ReduceUnit_l90_72;
  reg        [4:0]    _zz_when_ReduceUnit_l115_23;
  reg        [9:0]    _zz_prefixVals_6_2;
  wire                when_ReduceUnit_l90_12;
  wire                when_ReduceUnit_l94_12;
  wire                when_ReduceUnit_l97_12;
  wire                when_ReduceUnit_l100_12;
  wire                when_ReduceUnit_l103_12;
  wire                when_ReduceUnit_l106_12;
  wire                when_ReduceUnit_l115_12;
  wire                when_ReduceUnit_l47_13;
  wire                when_ReduceUnit_l49_13;
  reg        [15:0]   _zz_prefixVals_7;
  wire       [4:0]    _zz_when_ReduceUnit_l65_39;
  wire       [4:0]    _zz_when_ReduceUnit_l65_40;
  wire       [10:0]   _zz_when_ReduceUnit_l90_73;
  wire       [10:0]   _zz_when_ReduceUnit_l90_74;
  wire       [5:0]    _zz_when_ReduceUnit_l65_41;
  reg        [11:0]   _zz_when_ReduceUnit_l90_75;
  reg        [11:0]   _zz_when_ReduceUnit_l90_76;
  reg        [4:0]    _zz_when_ReduceUnit_l115_24;
  wire                when_ReduceUnit_l65_13;
  wire       [12:0]   _zz_when_ReduceUnit_l90_77;
  wire                _zz_prefixVals_7_1;
  wire       [12:0]   _zz_when_ReduceUnit_l90_78;
  reg        [4:0]    _zz_when_ReduceUnit_l115_25;
  reg        [9:0]    _zz_prefixVals_7_2;
  wire                when_ReduceUnit_l90_13;
  wire                when_ReduceUnit_l94_13;
  wire                when_ReduceUnit_l97_13;
  wire                when_ReduceUnit_l100_13;
  wire                when_ReduceUnit_l103_13;
  wire                when_ReduceUnit_l106_13;
  wire                when_ReduceUnit_l115_13;
  reg        [127:0]  prefixOut;
  reg        [15:0]   resultVal;
  reg        [2:0]    resultIdx;

  assign _zz__zz_when_ReduceUnit_l65_2 = _zz__zz_when_ReduceUnit_l65_2_1;
  assign _zz__zz_when_ReduceUnit_l65_2_1 = {1'd0, _zz_when_ReduceUnit_l65};
  assign _zz__zz_when_ReduceUnit_l65_2_2 = _zz__zz_when_ReduceUnit_l65_2_3;
  assign _zz__zz_when_ReduceUnit_l65_2_3 = {1'd0, _zz_when_ReduceUnit_l65_1};
  assign _zz__zz_when_ReduceUnit_l90_3 = (_zz_when_ReduceUnit_l90_1 >>> _zz__zz_when_ReduceUnit_l90_3_1);
  assign _zz__zz_when_ReduceUnit_l90_3_2 = _zz_when_ReduceUnit_l65_2;
  assign _zz__zz_when_ReduceUnit_l90_3_1 = _zz__zz_when_ReduceUnit_l90_3_2[3:0];
  assign _zz__zz_when_ReduceUnit_l90_2 = (_zz_when_ReduceUnit_l90 >>> _zz__zz_when_ReduceUnit_l90_2_1);
  assign _zz__zz_when_ReduceUnit_l90_2_2 = _zz__zz_when_ReduceUnit_l90_2_3;
  assign _zz__zz_when_ReduceUnit_l90_2_1 = _zz__zz_when_ReduceUnit_l90_2_2[3:0];
  assign _zz__zz_when_ReduceUnit_l90_2_3 = (- _zz_when_ReduceUnit_l65_2);
  assign _zz__zz_when_ReduceUnit_l90_4 = (sumElems_0[15] ? _zz__zz_when_ReduceUnit_l90_4_1 : _zz__zz_when_ReduceUnit_l90_4_4);
  assign _zz__zz_when_ReduceUnit_l90_4_1 = (_zz__zz_when_ReduceUnit_l90_4_2 + 13'h0001);
  assign _zz__zz_when_ReduceUnit_l90_4_3 = (~ _zz_when_ReduceUnit_l90_2);
  assign _zz__zz_when_ReduceUnit_l90_4_2 = {1'd0, _zz__zz_when_ReduceUnit_l90_4_3};
  assign _zz__zz_when_ReduceUnit_l90_4_4 = {1'd0, _zz_when_ReduceUnit_l90_2};
  assign _zz__zz_when_ReduceUnit_l90_4_5 = (sumElems_1[15] ? _zz__zz_when_ReduceUnit_l90_4_6 : _zz__zz_when_ReduceUnit_l90_4_9);
  assign _zz__zz_when_ReduceUnit_l90_4_6 = (_zz__zz_when_ReduceUnit_l90_4_7 + 13'h0001);
  assign _zz__zz_when_ReduceUnit_l90_4_8 = (~ _zz_when_ReduceUnit_l90_3);
  assign _zz__zz_when_ReduceUnit_l90_4_7 = {1'd0, _zz__zz_when_ReduceUnit_l90_4_8};
  assign _zz__zz_when_ReduceUnit_l90_4_9 = {1'd0, _zz_when_ReduceUnit_l90_3};
  assign _zz__zz_when_ReduceUnit_l90_5 = (- _zz_when_ReduceUnit_l90_4);
  assign _zz__zz_when_ReduceUnit_l65_5 = _zz__zz_when_ReduceUnit_l65_5_1;
  assign _zz__zz_when_ReduceUnit_l65_5_1 = {1'd0, _zz_when_ReduceUnit_l65_3};
  assign _zz__zz_when_ReduceUnit_l65_5_2 = _zz__zz_when_ReduceUnit_l65_5_3;
  assign _zz__zz_when_ReduceUnit_l65_5_3 = {1'd0, _zz_when_ReduceUnit_l65_4};
  assign _zz__zz_when_ReduceUnit_l90_9 = (_zz_when_ReduceUnit_l90_7 >>> _zz__zz_when_ReduceUnit_l90_9_1);
  assign _zz__zz_when_ReduceUnit_l90_9_2 = _zz_when_ReduceUnit_l65_5;
  assign _zz__zz_when_ReduceUnit_l90_9_1 = _zz__zz_when_ReduceUnit_l90_9_2[3:0];
  assign _zz__zz_when_ReduceUnit_l90_8 = (_zz_when_ReduceUnit_l90_6 >>> _zz__zz_when_ReduceUnit_l90_8_1);
  assign _zz__zz_when_ReduceUnit_l90_8_2 = _zz__zz_when_ReduceUnit_l90_8_3;
  assign _zz__zz_when_ReduceUnit_l90_8_1 = _zz__zz_when_ReduceUnit_l90_8_2[3:0];
  assign _zz__zz_when_ReduceUnit_l90_8_3 = (- _zz_when_ReduceUnit_l65_5);
  assign _zz__zz_when_ReduceUnit_l90_10 = (sumElems_2[15] ? _zz__zz_when_ReduceUnit_l90_10_1 : _zz__zz_when_ReduceUnit_l90_10_4);
  assign _zz__zz_when_ReduceUnit_l90_10_1 = (_zz__zz_when_ReduceUnit_l90_10_2 + 13'h0001);
  assign _zz__zz_when_ReduceUnit_l90_10_3 = (~ _zz_when_ReduceUnit_l90_8);
  assign _zz__zz_when_ReduceUnit_l90_10_2 = {1'd0, _zz__zz_when_ReduceUnit_l90_10_3};
  assign _zz__zz_when_ReduceUnit_l90_10_4 = {1'd0, _zz_when_ReduceUnit_l90_8};
  assign _zz__zz_when_ReduceUnit_l90_10_5 = (sumElems_3[15] ? _zz__zz_when_ReduceUnit_l90_10_6 : _zz__zz_when_ReduceUnit_l90_10_9);
  assign _zz__zz_when_ReduceUnit_l90_10_6 = (_zz__zz_when_ReduceUnit_l90_10_7 + 13'h0001);
  assign _zz__zz_when_ReduceUnit_l90_10_8 = (~ _zz_when_ReduceUnit_l90_9);
  assign _zz__zz_when_ReduceUnit_l90_10_7 = {1'd0, _zz__zz_when_ReduceUnit_l90_10_8};
  assign _zz__zz_when_ReduceUnit_l90_10_9 = {1'd0, _zz_when_ReduceUnit_l90_9};
  assign _zz__zz_when_ReduceUnit_l90_11 = (- _zz_when_ReduceUnit_l90_10);
  assign _zz__zz_when_ReduceUnit_l65_8 = _zz__zz_when_ReduceUnit_l65_8_1;
  assign _zz__zz_when_ReduceUnit_l65_8_1 = {1'd0, _zz_when_ReduceUnit_l65_6};
  assign _zz__zz_when_ReduceUnit_l65_8_2 = _zz__zz_when_ReduceUnit_l65_8_3;
  assign _zz__zz_when_ReduceUnit_l65_8_3 = {1'd0, _zz_when_ReduceUnit_l65_7};
  assign _zz__zz_when_ReduceUnit_l90_15 = (_zz_when_ReduceUnit_l90_13 >>> _zz__zz_when_ReduceUnit_l90_15_1);
  assign _zz__zz_when_ReduceUnit_l90_15_2 = _zz_when_ReduceUnit_l65_8;
  assign _zz__zz_when_ReduceUnit_l90_15_1 = _zz__zz_when_ReduceUnit_l90_15_2[3:0];
  assign _zz__zz_when_ReduceUnit_l90_14 = (_zz_when_ReduceUnit_l90_12 >>> _zz__zz_when_ReduceUnit_l90_14_1);
  assign _zz__zz_when_ReduceUnit_l90_14_2 = _zz__zz_when_ReduceUnit_l90_14_3;
  assign _zz__zz_when_ReduceUnit_l90_14_1 = _zz__zz_when_ReduceUnit_l90_14_2[3:0];
  assign _zz__zz_when_ReduceUnit_l90_14_3 = (- _zz_when_ReduceUnit_l65_8);
  assign _zz__zz_when_ReduceUnit_l90_16 = (sumElems_4[15] ? _zz__zz_when_ReduceUnit_l90_16_1 : _zz__zz_when_ReduceUnit_l90_16_4);
  assign _zz__zz_when_ReduceUnit_l90_16_1 = (_zz__zz_when_ReduceUnit_l90_16_2 + 13'h0001);
  assign _zz__zz_when_ReduceUnit_l90_16_3 = (~ _zz_when_ReduceUnit_l90_14);
  assign _zz__zz_when_ReduceUnit_l90_16_2 = {1'd0, _zz__zz_when_ReduceUnit_l90_16_3};
  assign _zz__zz_when_ReduceUnit_l90_16_4 = {1'd0, _zz_when_ReduceUnit_l90_14};
  assign _zz__zz_when_ReduceUnit_l90_16_5 = (sumElems_5[15] ? _zz__zz_when_ReduceUnit_l90_16_6 : _zz__zz_when_ReduceUnit_l90_16_9);
  assign _zz__zz_when_ReduceUnit_l90_16_6 = (_zz__zz_when_ReduceUnit_l90_16_7 + 13'h0001);
  assign _zz__zz_when_ReduceUnit_l90_16_8 = (~ _zz_when_ReduceUnit_l90_15);
  assign _zz__zz_when_ReduceUnit_l90_16_7 = {1'd0, _zz__zz_when_ReduceUnit_l90_16_8};
  assign _zz__zz_when_ReduceUnit_l90_16_9 = {1'd0, _zz_when_ReduceUnit_l90_15};
  assign _zz__zz_when_ReduceUnit_l90_17 = (- _zz_when_ReduceUnit_l90_16);
  assign _zz__zz_when_ReduceUnit_l65_11 = _zz__zz_when_ReduceUnit_l65_11_1;
  assign _zz__zz_when_ReduceUnit_l65_11_1 = {1'd0, _zz_when_ReduceUnit_l65_9};
  assign _zz__zz_when_ReduceUnit_l65_11_2 = _zz__zz_when_ReduceUnit_l65_11_3;
  assign _zz__zz_when_ReduceUnit_l65_11_3 = {1'd0, _zz_when_ReduceUnit_l65_10};
  assign _zz__zz_when_ReduceUnit_l90_21 = (_zz_when_ReduceUnit_l90_19 >>> _zz__zz_when_ReduceUnit_l90_21_1);
  assign _zz__zz_when_ReduceUnit_l90_21_2 = _zz_when_ReduceUnit_l65_11;
  assign _zz__zz_when_ReduceUnit_l90_21_1 = _zz__zz_when_ReduceUnit_l90_21_2[3:0];
  assign _zz__zz_when_ReduceUnit_l90_20 = (_zz_when_ReduceUnit_l90_18 >>> _zz__zz_when_ReduceUnit_l90_20_1);
  assign _zz__zz_when_ReduceUnit_l90_20_2 = _zz__zz_when_ReduceUnit_l90_20_3;
  assign _zz__zz_when_ReduceUnit_l90_20_1 = _zz__zz_when_ReduceUnit_l90_20_2[3:0];
  assign _zz__zz_when_ReduceUnit_l90_20_3 = (- _zz_when_ReduceUnit_l65_11);
  assign _zz__zz_when_ReduceUnit_l90_22 = (sumElems_6[15] ? _zz__zz_when_ReduceUnit_l90_22_1 : _zz__zz_when_ReduceUnit_l90_22_4);
  assign _zz__zz_when_ReduceUnit_l90_22_1 = (_zz__zz_when_ReduceUnit_l90_22_2 + 13'h0001);
  assign _zz__zz_when_ReduceUnit_l90_22_3 = (~ _zz_when_ReduceUnit_l90_20);
  assign _zz__zz_when_ReduceUnit_l90_22_2 = {1'd0, _zz__zz_when_ReduceUnit_l90_22_3};
  assign _zz__zz_when_ReduceUnit_l90_22_4 = {1'd0, _zz_when_ReduceUnit_l90_20};
  assign _zz__zz_when_ReduceUnit_l90_22_5 = (sumElems_7[15] ? _zz__zz_when_ReduceUnit_l90_22_6 : _zz__zz_when_ReduceUnit_l90_22_9);
  assign _zz__zz_when_ReduceUnit_l90_22_6 = (_zz__zz_when_ReduceUnit_l90_22_7 + 13'h0001);
  assign _zz__zz_when_ReduceUnit_l90_22_8 = (~ _zz_when_ReduceUnit_l90_21);
  assign _zz__zz_when_ReduceUnit_l90_22_7 = {1'd0, _zz__zz_when_ReduceUnit_l90_22_8};
  assign _zz__zz_when_ReduceUnit_l90_22_9 = {1'd0, _zz_when_ReduceUnit_l90_21};
  assign _zz__zz_when_ReduceUnit_l90_23 = (- _zz_when_ReduceUnit_l90_22);
  assign _zz__zz_when_ReduceUnit_l65_14 = _zz__zz_when_ReduceUnit_l65_14_1;
  assign _zz__zz_when_ReduceUnit_l65_14_1 = {1'd0, _zz_when_ReduceUnit_l65_12};
  assign _zz__zz_when_ReduceUnit_l65_14_2 = _zz__zz_when_ReduceUnit_l65_14_3;
  assign _zz__zz_when_ReduceUnit_l65_14_3 = {1'd0, _zz_when_ReduceUnit_l65_13};
  assign _zz__zz_when_ReduceUnit_l90_27 = (_zz_when_ReduceUnit_l90_25 >>> _zz__zz_when_ReduceUnit_l90_27_1);
  assign _zz__zz_when_ReduceUnit_l90_27_2 = _zz_when_ReduceUnit_l65_14;
  assign _zz__zz_when_ReduceUnit_l90_27_1 = _zz__zz_when_ReduceUnit_l90_27_2[3:0];
  assign _zz__zz_when_ReduceUnit_l90_26 = (_zz_when_ReduceUnit_l90_24 >>> _zz__zz_when_ReduceUnit_l90_26_1);
  assign _zz__zz_when_ReduceUnit_l90_26_2 = _zz__zz_when_ReduceUnit_l90_26_3;
  assign _zz__zz_when_ReduceUnit_l90_26_1 = _zz__zz_when_ReduceUnit_l90_26_2[3:0];
  assign _zz__zz_when_ReduceUnit_l90_26_3 = (- _zz_when_ReduceUnit_l65_14);
  assign _zz__zz_when_ReduceUnit_l90_28 = (sumL0_0[15] ? _zz__zz_when_ReduceUnit_l90_28_1 : _zz__zz_when_ReduceUnit_l90_28_4);
  assign _zz__zz_when_ReduceUnit_l90_28_1 = (_zz__zz_when_ReduceUnit_l90_28_2 + 13'h0001);
  assign _zz__zz_when_ReduceUnit_l90_28_3 = (~ _zz_when_ReduceUnit_l90_26);
  assign _zz__zz_when_ReduceUnit_l90_28_2 = {1'd0, _zz__zz_when_ReduceUnit_l90_28_3};
  assign _zz__zz_when_ReduceUnit_l90_28_4 = {1'd0, _zz_when_ReduceUnit_l90_26};
  assign _zz__zz_when_ReduceUnit_l90_28_5 = (sumL0_1[15] ? _zz__zz_when_ReduceUnit_l90_28_6 : _zz__zz_when_ReduceUnit_l90_28_9);
  assign _zz__zz_when_ReduceUnit_l90_28_6 = (_zz__zz_when_ReduceUnit_l90_28_7 + 13'h0001);
  assign _zz__zz_when_ReduceUnit_l90_28_8 = (~ _zz_when_ReduceUnit_l90_27);
  assign _zz__zz_when_ReduceUnit_l90_28_7 = {1'd0, _zz__zz_when_ReduceUnit_l90_28_8};
  assign _zz__zz_when_ReduceUnit_l90_28_9 = {1'd0, _zz_when_ReduceUnit_l90_27};
  assign _zz__zz_when_ReduceUnit_l90_29 = (- _zz_when_ReduceUnit_l90_28);
  assign _zz__zz_when_ReduceUnit_l65_17 = _zz__zz_when_ReduceUnit_l65_17_1;
  assign _zz__zz_when_ReduceUnit_l65_17_1 = {1'd0, _zz_when_ReduceUnit_l65_15};
  assign _zz__zz_when_ReduceUnit_l65_17_2 = _zz__zz_when_ReduceUnit_l65_17_3;
  assign _zz__zz_when_ReduceUnit_l65_17_3 = {1'd0, _zz_when_ReduceUnit_l65_16};
  assign _zz__zz_when_ReduceUnit_l90_33 = (_zz_when_ReduceUnit_l90_31 >>> _zz__zz_when_ReduceUnit_l90_33_1);
  assign _zz__zz_when_ReduceUnit_l90_33_2 = _zz_when_ReduceUnit_l65_17;
  assign _zz__zz_when_ReduceUnit_l90_33_1 = _zz__zz_when_ReduceUnit_l90_33_2[3:0];
  assign _zz__zz_when_ReduceUnit_l90_32 = (_zz_when_ReduceUnit_l90_30 >>> _zz__zz_when_ReduceUnit_l90_32_1);
  assign _zz__zz_when_ReduceUnit_l90_32_2 = _zz__zz_when_ReduceUnit_l90_32_3;
  assign _zz__zz_when_ReduceUnit_l90_32_1 = _zz__zz_when_ReduceUnit_l90_32_2[3:0];
  assign _zz__zz_when_ReduceUnit_l90_32_3 = (- _zz_when_ReduceUnit_l65_17);
  assign _zz__zz_when_ReduceUnit_l90_34 = (sumL0_2[15] ? _zz__zz_when_ReduceUnit_l90_34_1 : _zz__zz_when_ReduceUnit_l90_34_4);
  assign _zz__zz_when_ReduceUnit_l90_34_1 = (_zz__zz_when_ReduceUnit_l90_34_2 + 13'h0001);
  assign _zz__zz_when_ReduceUnit_l90_34_3 = (~ _zz_when_ReduceUnit_l90_32);
  assign _zz__zz_when_ReduceUnit_l90_34_2 = {1'd0, _zz__zz_when_ReduceUnit_l90_34_3};
  assign _zz__zz_when_ReduceUnit_l90_34_4 = {1'd0, _zz_when_ReduceUnit_l90_32};
  assign _zz__zz_when_ReduceUnit_l90_34_5 = (sumL0_3[15] ? _zz__zz_when_ReduceUnit_l90_34_6 : _zz__zz_when_ReduceUnit_l90_34_9);
  assign _zz__zz_when_ReduceUnit_l90_34_6 = (_zz__zz_when_ReduceUnit_l90_34_7 + 13'h0001);
  assign _zz__zz_when_ReduceUnit_l90_34_8 = (~ _zz_when_ReduceUnit_l90_33);
  assign _zz__zz_when_ReduceUnit_l90_34_7 = {1'd0, _zz__zz_when_ReduceUnit_l90_34_8};
  assign _zz__zz_when_ReduceUnit_l90_34_9 = {1'd0, _zz_when_ReduceUnit_l90_33};
  assign _zz__zz_when_ReduceUnit_l90_35 = (- _zz_when_ReduceUnit_l90_34);
  assign _zz__zz_when_ReduceUnit_l65_20 = _zz__zz_when_ReduceUnit_l65_20_1;
  assign _zz__zz_when_ReduceUnit_l65_20_1 = {1'd0, _zz_when_ReduceUnit_l65_18};
  assign _zz__zz_when_ReduceUnit_l65_20_2 = _zz__zz_when_ReduceUnit_l65_20_3;
  assign _zz__zz_when_ReduceUnit_l65_20_3 = {1'd0, _zz_when_ReduceUnit_l65_19};
  assign _zz__zz_sumResult_3 = (_zz_sumResult_1 >>> _zz__zz_sumResult_3_1);
  assign _zz__zz_sumResult_3_2 = _zz_when_ReduceUnit_l65_20;
  assign _zz__zz_sumResult_3_1 = _zz__zz_sumResult_3_2[3:0];
  assign _zz__zz_sumResult_2 = (_zz_sumResult >>> _zz__zz_sumResult_2_1);
  assign _zz__zz_sumResult_2_2 = _zz__zz_sumResult_2_3;
  assign _zz__zz_sumResult_2_1 = _zz__zz_sumResult_2_2[3:0];
  assign _zz__zz_sumResult_2_3 = (- _zz_when_ReduceUnit_l65_20);
  assign _zz__zz_sumResult_5 = (sumL1_0[15] ? _zz__zz_sumResult_5_1 : _zz__zz_sumResult_5_4);
  assign _zz__zz_sumResult_5_1 = (_zz__zz_sumResult_5_2 + 13'h0001);
  assign _zz__zz_sumResult_5_3 = (~ _zz_sumResult_2);
  assign _zz__zz_sumResult_5_2 = {1'd0, _zz__zz_sumResult_5_3};
  assign _zz__zz_sumResult_5_4 = {1'd0, _zz_sumResult_2};
  assign _zz__zz_sumResult_5_5 = (sumL1_1[15] ? _zz__zz_sumResult_5_6 : _zz__zz_sumResult_5_9);
  assign _zz__zz_sumResult_5_6 = (_zz__zz_sumResult_5_7 + 13'h0001);
  assign _zz__zz_sumResult_5_8 = (~ _zz_sumResult_3);
  assign _zz__zz_sumResult_5_7 = {1'd0, _zz__zz_sumResult_5_8};
  assign _zz__zz_sumResult_5_9 = {1'd0, _zz_sumResult_3};
  assign _zz__zz_when_ReduceUnit_l90_36 = (- _zz_sumResult_5);
  assign _zz__zz_when_ReduceUnit_l65_23 = _zz__zz_when_ReduceUnit_l65_23_1;
  assign _zz__zz_when_ReduceUnit_l65_23_1 = {1'd0, _zz_when_ReduceUnit_l65_21};
  assign _zz__zz_when_ReduceUnit_l65_23_2 = _zz__zz_when_ReduceUnit_l65_23_3;
  assign _zz__zz_when_ReduceUnit_l65_23_3 = {1'd0, _zz_when_ReduceUnit_l65_22};
  assign _zz__zz_when_ReduceUnit_l90_40 = (_zz_when_ReduceUnit_l90_38 >>> _zz__zz_when_ReduceUnit_l90_40_1);
  assign _zz__zz_when_ReduceUnit_l90_40_2 = _zz_when_ReduceUnit_l65_23;
  assign _zz__zz_when_ReduceUnit_l90_40_1 = _zz__zz_when_ReduceUnit_l90_40_2[3:0];
  assign _zz__zz_when_ReduceUnit_l90_39 = (_zz_when_ReduceUnit_l90_37 >>> _zz__zz_when_ReduceUnit_l90_39_1);
  assign _zz__zz_when_ReduceUnit_l90_39_2 = _zz__zz_when_ReduceUnit_l90_39_3;
  assign _zz__zz_when_ReduceUnit_l90_39_1 = _zz__zz_when_ReduceUnit_l90_39_2[3:0];
  assign _zz__zz_when_ReduceUnit_l90_39_3 = (- _zz_when_ReduceUnit_l65_23);
  assign _zz__zz_when_ReduceUnit_l90_41 = (prefixVals_0[15] ? _zz__zz_when_ReduceUnit_l90_41_1 : _zz__zz_when_ReduceUnit_l90_41_4);
  assign _zz__zz_when_ReduceUnit_l90_41_1 = (_zz__zz_when_ReduceUnit_l90_41_2 + 13'h0001);
  assign _zz__zz_when_ReduceUnit_l90_41_3 = (~ _zz_when_ReduceUnit_l90_39);
  assign _zz__zz_when_ReduceUnit_l90_41_2 = {1'd0, _zz__zz_when_ReduceUnit_l90_41_3};
  assign _zz__zz_when_ReduceUnit_l90_41_4 = {1'd0, _zz_when_ReduceUnit_l90_39};
  assign _zz__zz_when_ReduceUnit_l90_41_5 = (sumElems_1[15] ? _zz__zz_when_ReduceUnit_l90_41_6 : _zz__zz_when_ReduceUnit_l90_41_9);
  assign _zz__zz_when_ReduceUnit_l90_41_6 = (_zz__zz_when_ReduceUnit_l90_41_7 + 13'h0001);
  assign _zz__zz_when_ReduceUnit_l90_41_8 = (~ _zz_when_ReduceUnit_l90_40);
  assign _zz__zz_when_ReduceUnit_l90_41_7 = {1'd0, _zz__zz_when_ReduceUnit_l90_41_8};
  assign _zz__zz_when_ReduceUnit_l90_41_9 = {1'd0, _zz_when_ReduceUnit_l90_40};
  assign _zz__zz_when_ReduceUnit_l90_42 = (- _zz_when_ReduceUnit_l90_41);
  assign _zz__zz_when_ReduceUnit_l65_26 = _zz__zz_when_ReduceUnit_l65_26_1;
  assign _zz__zz_when_ReduceUnit_l65_26_1 = {1'd0, _zz_when_ReduceUnit_l65_24};
  assign _zz__zz_when_ReduceUnit_l65_26_2 = _zz__zz_when_ReduceUnit_l65_26_3;
  assign _zz__zz_when_ReduceUnit_l65_26_3 = {1'd0, _zz_when_ReduceUnit_l65_25};
  assign _zz__zz_when_ReduceUnit_l90_46 = (_zz_when_ReduceUnit_l90_44 >>> _zz__zz_when_ReduceUnit_l90_46_1);
  assign _zz__zz_when_ReduceUnit_l90_46_2 = _zz_when_ReduceUnit_l65_26;
  assign _zz__zz_when_ReduceUnit_l90_46_1 = _zz__zz_when_ReduceUnit_l90_46_2[3:0];
  assign _zz__zz_when_ReduceUnit_l90_45 = (_zz_when_ReduceUnit_l90_43 >>> _zz__zz_when_ReduceUnit_l90_45_1);
  assign _zz__zz_when_ReduceUnit_l90_45_2 = _zz__zz_when_ReduceUnit_l90_45_3;
  assign _zz__zz_when_ReduceUnit_l90_45_1 = _zz__zz_when_ReduceUnit_l90_45_2[3:0];
  assign _zz__zz_when_ReduceUnit_l90_45_3 = (- _zz_when_ReduceUnit_l65_26);
  assign _zz__zz_when_ReduceUnit_l90_47 = (prefixVals_1[15] ? _zz__zz_when_ReduceUnit_l90_47_1 : _zz__zz_when_ReduceUnit_l90_47_4);
  assign _zz__zz_when_ReduceUnit_l90_47_1 = (_zz__zz_when_ReduceUnit_l90_47_2 + 13'h0001);
  assign _zz__zz_when_ReduceUnit_l90_47_3 = (~ _zz_when_ReduceUnit_l90_45);
  assign _zz__zz_when_ReduceUnit_l90_47_2 = {1'd0, _zz__zz_when_ReduceUnit_l90_47_3};
  assign _zz__zz_when_ReduceUnit_l90_47_4 = {1'd0, _zz_when_ReduceUnit_l90_45};
  assign _zz__zz_when_ReduceUnit_l90_47_5 = (sumElems_2[15] ? _zz__zz_when_ReduceUnit_l90_47_6 : _zz__zz_when_ReduceUnit_l90_47_9);
  assign _zz__zz_when_ReduceUnit_l90_47_6 = (_zz__zz_when_ReduceUnit_l90_47_7 + 13'h0001);
  assign _zz__zz_when_ReduceUnit_l90_47_8 = (~ _zz_when_ReduceUnit_l90_46);
  assign _zz__zz_when_ReduceUnit_l90_47_7 = {1'd0, _zz__zz_when_ReduceUnit_l90_47_8};
  assign _zz__zz_when_ReduceUnit_l90_47_9 = {1'd0, _zz_when_ReduceUnit_l90_46};
  assign _zz__zz_when_ReduceUnit_l90_48 = (- _zz_when_ReduceUnit_l90_47);
  assign _zz__zz_when_ReduceUnit_l65_29 = _zz__zz_when_ReduceUnit_l65_29_1;
  assign _zz__zz_when_ReduceUnit_l65_29_1 = {1'd0, _zz_when_ReduceUnit_l65_27};
  assign _zz__zz_when_ReduceUnit_l65_29_2 = _zz__zz_when_ReduceUnit_l65_29_3;
  assign _zz__zz_when_ReduceUnit_l65_29_3 = {1'd0, _zz_when_ReduceUnit_l65_28};
  assign _zz__zz_when_ReduceUnit_l90_52 = (_zz_when_ReduceUnit_l90_50 >>> _zz__zz_when_ReduceUnit_l90_52_1);
  assign _zz__zz_when_ReduceUnit_l90_52_2 = _zz_when_ReduceUnit_l65_29;
  assign _zz__zz_when_ReduceUnit_l90_52_1 = _zz__zz_when_ReduceUnit_l90_52_2[3:0];
  assign _zz__zz_when_ReduceUnit_l90_51 = (_zz_when_ReduceUnit_l90_49 >>> _zz__zz_when_ReduceUnit_l90_51_1);
  assign _zz__zz_when_ReduceUnit_l90_51_2 = _zz__zz_when_ReduceUnit_l90_51_3;
  assign _zz__zz_when_ReduceUnit_l90_51_1 = _zz__zz_when_ReduceUnit_l90_51_2[3:0];
  assign _zz__zz_when_ReduceUnit_l90_51_3 = (- _zz_when_ReduceUnit_l65_29);
  assign _zz__zz_when_ReduceUnit_l90_53 = (prefixVals_2[15] ? _zz__zz_when_ReduceUnit_l90_53_1 : _zz__zz_when_ReduceUnit_l90_53_4);
  assign _zz__zz_when_ReduceUnit_l90_53_1 = (_zz__zz_when_ReduceUnit_l90_53_2 + 13'h0001);
  assign _zz__zz_when_ReduceUnit_l90_53_3 = (~ _zz_when_ReduceUnit_l90_51);
  assign _zz__zz_when_ReduceUnit_l90_53_2 = {1'd0, _zz__zz_when_ReduceUnit_l90_53_3};
  assign _zz__zz_when_ReduceUnit_l90_53_4 = {1'd0, _zz_when_ReduceUnit_l90_51};
  assign _zz__zz_when_ReduceUnit_l90_53_5 = (sumElems_3[15] ? _zz__zz_when_ReduceUnit_l90_53_6 : _zz__zz_when_ReduceUnit_l90_53_9);
  assign _zz__zz_when_ReduceUnit_l90_53_6 = (_zz__zz_when_ReduceUnit_l90_53_7 + 13'h0001);
  assign _zz__zz_when_ReduceUnit_l90_53_8 = (~ _zz_when_ReduceUnit_l90_52);
  assign _zz__zz_when_ReduceUnit_l90_53_7 = {1'd0, _zz__zz_when_ReduceUnit_l90_53_8};
  assign _zz__zz_when_ReduceUnit_l90_53_9 = {1'd0, _zz_when_ReduceUnit_l90_52};
  assign _zz__zz_when_ReduceUnit_l90_54 = (- _zz_when_ReduceUnit_l90_53);
  assign _zz__zz_when_ReduceUnit_l65_32 = _zz__zz_when_ReduceUnit_l65_32_1;
  assign _zz__zz_when_ReduceUnit_l65_32_1 = {1'd0, _zz_when_ReduceUnit_l65_30};
  assign _zz__zz_when_ReduceUnit_l65_32_2 = _zz__zz_when_ReduceUnit_l65_32_3;
  assign _zz__zz_when_ReduceUnit_l65_32_3 = {1'd0, _zz_when_ReduceUnit_l65_31};
  assign _zz__zz_when_ReduceUnit_l90_58 = (_zz_when_ReduceUnit_l90_56 >>> _zz__zz_when_ReduceUnit_l90_58_1);
  assign _zz__zz_when_ReduceUnit_l90_58_2 = _zz_when_ReduceUnit_l65_32;
  assign _zz__zz_when_ReduceUnit_l90_58_1 = _zz__zz_when_ReduceUnit_l90_58_2[3:0];
  assign _zz__zz_when_ReduceUnit_l90_57 = (_zz_when_ReduceUnit_l90_55 >>> _zz__zz_when_ReduceUnit_l90_57_1);
  assign _zz__zz_when_ReduceUnit_l90_57_2 = _zz__zz_when_ReduceUnit_l90_57_3;
  assign _zz__zz_when_ReduceUnit_l90_57_1 = _zz__zz_when_ReduceUnit_l90_57_2[3:0];
  assign _zz__zz_when_ReduceUnit_l90_57_3 = (- _zz_when_ReduceUnit_l65_32);
  assign _zz__zz_when_ReduceUnit_l90_59 = (prefixVals_3[15] ? _zz__zz_when_ReduceUnit_l90_59_1 : _zz__zz_when_ReduceUnit_l90_59_4);
  assign _zz__zz_when_ReduceUnit_l90_59_1 = (_zz__zz_when_ReduceUnit_l90_59_2 + 13'h0001);
  assign _zz__zz_when_ReduceUnit_l90_59_3 = (~ _zz_when_ReduceUnit_l90_57);
  assign _zz__zz_when_ReduceUnit_l90_59_2 = {1'd0, _zz__zz_when_ReduceUnit_l90_59_3};
  assign _zz__zz_when_ReduceUnit_l90_59_4 = {1'd0, _zz_when_ReduceUnit_l90_57};
  assign _zz__zz_when_ReduceUnit_l90_59_5 = (sumElems_4[15] ? _zz__zz_when_ReduceUnit_l90_59_6 : _zz__zz_when_ReduceUnit_l90_59_9);
  assign _zz__zz_when_ReduceUnit_l90_59_6 = (_zz__zz_when_ReduceUnit_l90_59_7 + 13'h0001);
  assign _zz__zz_when_ReduceUnit_l90_59_8 = (~ _zz_when_ReduceUnit_l90_58);
  assign _zz__zz_when_ReduceUnit_l90_59_7 = {1'd0, _zz__zz_when_ReduceUnit_l90_59_8};
  assign _zz__zz_when_ReduceUnit_l90_59_9 = {1'd0, _zz_when_ReduceUnit_l90_58};
  assign _zz__zz_when_ReduceUnit_l90_60 = (- _zz_when_ReduceUnit_l90_59);
  assign _zz__zz_when_ReduceUnit_l65_35 = _zz__zz_when_ReduceUnit_l65_35_1;
  assign _zz__zz_when_ReduceUnit_l65_35_1 = {1'd0, _zz_when_ReduceUnit_l65_33};
  assign _zz__zz_when_ReduceUnit_l65_35_2 = _zz__zz_when_ReduceUnit_l65_35_3;
  assign _zz__zz_when_ReduceUnit_l65_35_3 = {1'd0, _zz_when_ReduceUnit_l65_34};
  assign _zz__zz_when_ReduceUnit_l90_64 = (_zz_when_ReduceUnit_l90_62 >>> _zz__zz_when_ReduceUnit_l90_64_1);
  assign _zz__zz_when_ReduceUnit_l90_64_2 = _zz_when_ReduceUnit_l65_35;
  assign _zz__zz_when_ReduceUnit_l90_64_1 = _zz__zz_when_ReduceUnit_l90_64_2[3:0];
  assign _zz__zz_when_ReduceUnit_l90_63 = (_zz_when_ReduceUnit_l90_61 >>> _zz__zz_when_ReduceUnit_l90_63_1);
  assign _zz__zz_when_ReduceUnit_l90_63_2 = _zz__zz_when_ReduceUnit_l90_63_3;
  assign _zz__zz_when_ReduceUnit_l90_63_1 = _zz__zz_when_ReduceUnit_l90_63_2[3:0];
  assign _zz__zz_when_ReduceUnit_l90_63_3 = (- _zz_when_ReduceUnit_l65_35);
  assign _zz__zz_when_ReduceUnit_l90_65 = (prefixVals_4[15] ? _zz__zz_when_ReduceUnit_l90_65_1 : _zz__zz_when_ReduceUnit_l90_65_4);
  assign _zz__zz_when_ReduceUnit_l90_65_1 = (_zz__zz_when_ReduceUnit_l90_65_2 + 13'h0001);
  assign _zz__zz_when_ReduceUnit_l90_65_3 = (~ _zz_when_ReduceUnit_l90_63);
  assign _zz__zz_when_ReduceUnit_l90_65_2 = {1'd0, _zz__zz_when_ReduceUnit_l90_65_3};
  assign _zz__zz_when_ReduceUnit_l90_65_4 = {1'd0, _zz_when_ReduceUnit_l90_63};
  assign _zz__zz_when_ReduceUnit_l90_65_5 = (sumElems_5[15] ? _zz__zz_when_ReduceUnit_l90_65_6 : _zz__zz_when_ReduceUnit_l90_65_9);
  assign _zz__zz_when_ReduceUnit_l90_65_6 = (_zz__zz_when_ReduceUnit_l90_65_7 + 13'h0001);
  assign _zz__zz_when_ReduceUnit_l90_65_8 = (~ _zz_when_ReduceUnit_l90_64);
  assign _zz__zz_when_ReduceUnit_l90_65_7 = {1'd0, _zz__zz_when_ReduceUnit_l90_65_8};
  assign _zz__zz_when_ReduceUnit_l90_65_9 = {1'd0, _zz_when_ReduceUnit_l90_64};
  assign _zz__zz_when_ReduceUnit_l90_66 = (- _zz_when_ReduceUnit_l90_65);
  assign _zz__zz_when_ReduceUnit_l65_38 = _zz__zz_when_ReduceUnit_l65_38_1;
  assign _zz__zz_when_ReduceUnit_l65_38_1 = {1'd0, _zz_when_ReduceUnit_l65_36};
  assign _zz__zz_when_ReduceUnit_l65_38_2 = _zz__zz_when_ReduceUnit_l65_38_3;
  assign _zz__zz_when_ReduceUnit_l65_38_3 = {1'd0, _zz_when_ReduceUnit_l65_37};
  assign _zz__zz_when_ReduceUnit_l90_70 = (_zz_when_ReduceUnit_l90_68 >>> _zz__zz_when_ReduceUnit_l90_70_1);
  assign _zz__zz_when_ReduceUnit_l90_70_2 = _zz_when_ReduceUnit_l65_38;
  assign _zz__zz_when_ReduceUnit_l90_70_1 = _zz__zz_when_ReduceUnit_l90_70_2[3:0];
  assign _zz__zz_when_ReduceUnit_l90_69 = (_zz_when_ReduceUnit_l90_67 >>> _zz__zz_when_ReduceUnit_l90_69_1);
  assign _zz__zz_when_ReduceUnit_l90_69_2 = _zz__zz_when_ReduceUnit_l90_69_3;
  assign _zz__zz_when_ReduceUnit_l90_69_1 = _zz__zz_when_ReduceUnit_l90_69_2[3:0];
  assign _zz__zz_when_ReduceUnit_l90_69_3 = (- _zz_when_ReduceUnit_l65_38);
  assign _zz__zz_when_ReduceUnit_l90_71 = (prefixVals_5[15] ? _zz__zz_when_ReduceUnit_l90_71_1 : _zz__zz_when_ReduceUnit_l90_71_4);
  assign _zz__zz_when_ReduceUnit_l90_71_1 = (_zz__zz_when_ReduceUnit_l90_71_2 + 13'h0001);
  assign _zz__zz_when_ReduceUnit_l90_71_3 = (~ _zz_when_ReduceUnit_l90_69);
  assign _zz__zz_when_ReduceUnit_l90_71_2 = {1'd0, _zz__zz_when_ReduceUnit_l90_71_3};
  assign _zz__zz_when_ReduceUnit_l90_71_4 = {1'd0, _zz_when_ReduceUnit_l90_69};
  assign _zz__zz_when_ReduceUnit_l90_71_5 = (sumElems_6[15] ? _zz__zz_when_ReduceUnit_l90_71_6 : _zz__zz_when_ReduceUnit_l90_71_9);
  assign _zz__zz_when_ReduceUnit_l90_71_6 = (_zz__zz_when_ReduceUnit_l90_71_7 + 13'h0001);
  assign _zz__zz_when_ReduceUnit_l90_71_8 = (~ _zz_when_ReduceUnit_l90_70);
  assign _zz__zz_when_ReduceUnit_l90_71_7 = {1'd0, _zz__zz_when_ReduceUnit_l90_71_8};
  assign _zz__zz_when_ReduceUnit_l90_71_9 = {1'd0, _zz_when_ReduceUnit_l90_70};
  assign _zz__zz_when_ReduceUnit_l90_72 = (- _zz_when_ReduceUnit_l90_71);
  assign _zz__zz_when_ReduceUnit_l65_41 = _zz__zz_when_ReduceUnit_l65_41_1;
  assign _zz__zz_when_ReduceUnit_l65_41_1 = {1'd0, _zz_when_ReduceUnit_l65_39};
  assign _zz__zz_when_ReduceUnit_l65_41_2 = _zz__zz_when_ReduceUnit_l65_41_3;
  assign _zz__zz_when_ReduceUnit_l65_41_3 = {1'd0, _zz_when_ReduceUnit_l65_40};
  assign _zz__zz_when_ReduceUnit_l90_76 = (_zz_when_ReduceUnit_l90_74 >>> _zz__zz_when_ReduceUnit_l90_76_1);
  assign _zz__zz_when_ReduceUnit_l90_76_2 = _zz_when_ReduceUnit_l65_41;
  assign _zz__zz_when_ReduceUnit_l90_76_1 = _zz__zz_when_ReduceUnit_l90_76_2[3:0];
  assign _zz__zz_when_ReduceUnit_l90_75 = (_zz_when_ReduceUnit_l90_73 >>> _zz__zz_when_ReduceUnit_l90_75_1);
  assign _zz__zz_when_ReduceUnit_l90_75_2 = _zz__zz_when_ReduceUnit_l90_75_3;
  assign _zz__zz_when_ReduceUnit_l90_75_1 = _zz__zz_when_ReduceUnit_l90_75_2[3:0];
  assign _zz__zz_when_ReduceUnit_l90_75_3 = (- _zz_when_ReduceUnit_l65_41);
  assign _zz__zz_when_ReduceUnit_l90_77 = (prefixVals_6[15] ? _zz__zz_when_ReduceUnit_l90_77_1 : _zz__zz_when_ReduceUnit_l90_77_4);
  assign _zz__zz_when_ReduceUnit_l90_77_1 = (_zz__zz_when_ReduceUnit_l90_77_2 + 13'h0001);
  assign _zz__zz_when_ReduceUnit_l90_77_3 = (~ _zz_when_ReduceUnit_l90_75);
  assign _zz__zz_when_ReduceUnit_l90_77_2 = {1'd0, _zz__zz_when_ReduceUnit_l90_77_3};
  assign _zz__zz_when_ReduceUnit_l90_77_4 = {1'd0, _zz_when_ReduceUnit_l90_75};
  assign _zz__zz_when_ReduceUnit_l90_77_5 = (sumElems_7[15] ? _zz__zz_when_ReduceUnit_l90_77_6 : _zz__zz_when_ReduceUnit_l90_77_9);
  assign _zz__zz_when_ReduceUnit_l90_77_6 = (_zz__zz_when_ReduceUnit_l90_77_7 + 13'h0001);
  assign _zz__zz_when_ReduceUnit_l90_77_8 = (~ _zz_when_ReduceUnit_l90_76);
  assign _zz__zz_when_ReduceUnit_l90_77_7 = {1'd0, _zz__zz_when_ReduceUnit_l90_77_8};
  assign _zz__zz_when_ReduceUnit_l90_77_9 = {1'd0, _zz_when_ReduceUnit_l90_76};
  assign _zz__zz_when_ReduceUnit_l90_78 = (- _zz_when_ReduceUnit_l90_77);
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
  assign when_ReduceUnit_l47 = (sumElems_0[14 : 0] == 15'h0);
  assign when_ReduceUnit_l49 = (sumElems_1[14 : 0] == 15'h0);
  always @(*) begin
    _zz_sumL0_0 = sumElems_0;
    if(when_ReduceUnit_l47) begin
      _zz_sumL0_0 = sumElems_1;
    end else begin
      if(when_ReduceUnit_l49) begin
        _zz_sumL0_0 = sumElems_0;
      end else begin
        if(when_ReduceUnit_l90) begin
          _zz_sumL0_0 = 16'h0;
        end else begin
          if(!when_ReduceUnit_l94) begin
            if(!when_ReduceUnit_l97) begin
              if(!when_ReduceUnit_l100) begin
                if(!when_ReduceUnit_l103) begin
                  if(!when_ReduceUnit_l106) begin
                    _zz_sumL0_0 = 16'h0;
                  end
                end
              end
            end
          end
          if(when_ReduceUnit_l115) begin
            _zz_sumL0_0 = {{_zz_sumL0_0_1,5'h1f},10'h0};
          end else begin
            _zz_sumL0_0 = {{_zz_sumL0_0_1,_zz_when_ReduceUnit_l115_1},_zz_sumL0_0_2};
          end
        end
      end
    end
  end

  assign _zz_when_ReduceUnit_l65 = sumElems_0[14 : 10];
  assign _zz_when_ReduceUnit_l65_1 = sumElems_1[14 : 10];
  assign _zz_when_ReduceUnit_l90 = {1'b1,sumElems_0[9 : 0]};
  assign _zz_when_ReduceUnit_l90_1 = {1'b1,sumElems_1[9 : 0]};
  assign _zz_when_ReduceUnit_l65_2 = ($signed(_zz__zz_when_ReduceUnit_l65_2) - $signed(_zz__zz_when_ReduceUnit_l65_2_2));
  assign when_ReduceUnit_l65 = ($signed(6'h0) <= $signed(_zz_when_ReduceUnit_l65_2));
  always @(*) begin
    if(when_ReduceUnit_l65) begin
      _zz_when_ReduceUnit_l90_2 = {1'd0, _zz_when_ReduceUnit_l90};
    end else begin
      _zz_when_ReduceUnit_l90_2 = {1'd0, _zz__zz_when_ReduceUnit_l90_2};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65) begin
      _zz_when_ReduceUnit_l90_3 = {1'd0, _zz__zz_when_ReduceUnit_l90_3};
    end else begin
      _zz_when_ReduceUnit_l90_3 = {1'd0, _zz_when_ReduceUnit_l90_1};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65) begin
      _zz_when_ReduceUnit_l115 = _zz_when_ReduceUnit_l65;
    end else begin
      _zz_when_ReduceUnit_l115 = _zz_when_ReduceUnit_l65_1;
    end
  end

  assign _zz_when_ReduceUnit_l90_4 = ($signed(_zz__zz_when_ReduceUnit_l90_4) + $signed(_zz__zz_when_ReduceUnit_l90_4_5));
  assign _zz_sumL0_0_1 = _zz_when_ReduceUnit_l90_4[12];
  assign _zz_when_ReduceUnit_l90_5 = (_zz_sumL0_0_1 ? _zz__zz_when_ReduceUnit_l90_5 : _zz_when_ReduceUnit_l90_4);
  always @(*) begin
    _zz_when_ReduceUnit_l115_1 = _zz_when_ReduceUnit_l115;
    if(!when_ReduceUnit_l90) begin
      if(when_ReduceUnit_l94) begin
        _zz_when_ReduceUnit_l115_1 = (_zz_when_ReduceUnit_l115 + 5'h02);
      end else begin
        if(when_ReduceUnit_l97) begin
          _zz_when_ReduceUnit_l115_1 = (_zz_when_ReduceUnit_l115 + 5'h01);
        end else begin
          if(when_ReduceUnit_l100) begin
            _zz_when_ReduceUnit_l115_1 = _zz_when_ReduceUnit_l115;
          end else begin
            if(when_ReduceUnit_l103) begin
              _zz_when_ReduceUnit_l115_1 = (_zz_when_ReduceUnit_l115 - 5'h01);
            end else begin
              if(when_ReduceUnit_l106) begin
                _zz_when_ReduceUnit_l115_1 = (_zz_when_ReduceUnit_l115 - 5'h02);
              end
            end
          end
        end
      end
    end
  end

  always @(*) begin
    _zz_sumL0_0_2 = 10'h0;
    if(!when_ReduceUnit_l90) begin
      if(when_ReduceUnit_l94) begin
        _zz_sumL0_0_2 = _zz_when_ReduceUnit_l90_5[11 : 2];
      end else begin
        if(when_ReduceUnit_l97) begin
          _zz_sumL0_0_2 = _zz_when_ReduceUnit_l90_5[10 : 1];
        end else begin
          if(when_ReduceUnit_l100) begin
            _zz_sumL0_0_2 = _zz_when_ReduceUnit_l90_5[9 : 0];
          end else begin
            if(when_ReduceUnit_l103) begin
              _zz_sumL0_0_2 = {_zz_when_ReduceUnit_l90_5[8 : 0],1'b0};
            end else begin
              if(when_ReduceUnit_l106) begin
                _zz_sumL0_0_2 = {_zz_when_ReduceUnit_l90_5[7 : 0],2'b00};
              end
            end
          end
        end
      end
    end
  end

  assign when_ReduceUnit_l90 = (_zz_when_ReduceUnit_l90_5 == 13'h0);
  assign when_ReduceUnit_l94 = _zz_when_ReduceUnit_l90_5[12];
  assign when_ReduceUnit_l97 = _zz_when_ReduceUnit_l90_5[11];
  assign when_ReduceUnit_l100 = _zz_when_ReduceUnit_l90_5[10];
  assign when_ReduceUnit_l103 = _zz_when_ReduceUnit_l90_5[9];
  assign when_ReduceUnit_l106 = _zz_when_ReduceUnit_l90_5[8];
  assign when_ReduceUnit_l115 = (5'h1f <= _zz_when_ReduceUnit_l115_1);
  assign sumL0_0 = _zz_sumL0_0;
  assign when_ReduceUnit_l47_1 = (sumElems_2[14 : 0] == 15'h0);
  assign when_ReduceUnit_l49_1 = (sumElems_3[14 : 0] == 15'h0);
  always @(*) begin
    _zz_sumL0_1 = sumElems_2;
    if(when_ReduceUnit_l47_1) begin
      _zz_sumL0_1 = sumElems_3;
    end else begin
      if(when_ReduceUnit_l49_1) begin
        _zz_sumL0_1 = sumElems_2;
      end else begin
        if(when_ReduceUnit_l90_1) begin
          _zz_sumL0_1 = 16'h0;
        end else begin
          if(!when_ReduceUnit_l94_1) begin
            if(!when_ReduceUnit_l97_1) begin
              if(!when_ReduceUnit_l100_1) begin
                if(!when_ReduceUnit_l103_1) begin
                  if(!when_ReduceUnit_l106_1) begin
                    _zz_sumL0_1 = 16'h0;
                  end
                end
              end
            end
          end
          if(when_ReduceUnit_l115_1) begin
            _zz_sumL0_1 = {{_zz_sumL0_1_1,5'h1f},10'h0};
          end else begin
            _zz_sumL0_1 = {{_zz_sumL0_1_1,_zz_when_ReduceUnit_l115_3},_zz_sumL0_1_2};
          end
        end
      end
    end
  end

  assign _zz_when_ReduceUnit_l65_3 = sumElems_2[14 : 10];
  assign _zz_when_ReduceUnit_l65_4 = sumElems_3[14 : 10];
  assign _zz_when_ReduceUnit_l90_6 = {1'b1,sumElems_2[9 : 0]};
  assign _zz_when_ReduceUnit_l90_7 = {1'b1,sumElems_3[9 : 0]};
  assign _zz_when_ReduceUnit_l65_5 = ($signed(_zz__zz_when_ReduceUnit_l65_5) - $signed(_zz__zz_when_ReduceUnit_l65_5_2));
  assign when_ReduceUnit_l65_1 = ($signed(6'h0) <= $signed(_zz_when_ReduceUnit_l65_5));
  always @(*) begin
    if(when_ReduceUnit_l65_1) begin
      _zz_when_ReduceUnit_l90_8 = {1'd0, _zz_when_ReduceUnit_l90_6};
    end else begin
      _zz_when_ReduceUnit_l90_8 = {1'd0, _zz__zz_when_ReduceUnit_l90_8};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65_1) begin
      _zz_when_ReduceUnit_l90_9 = {1'd0, _zz__zz_when_ReduceUnit_l90_9};
    end else begin
      _zz_when_ReduceUnit_l90_9 = {1'd0, _zz_when_ReduceUnit_l90_7};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65_1) begin
      _zz_when_ReduceUnit_l115_2 = _zz_when_ReduceUnit_l65_3;
    end else begin
      _zz_when_ReduceUnit_l115_2 = _zz_when_ReduceUnit_l65_4;
    end
  end

  assign _zz_when_ReduceUnit_l90_10 = ($signed(_zz__zz_when_ReduceUnit_l90_10) + $signed(_zz__zz_when_ReduceUnit_l90_10_5));
  assign _zz_sumL0_1_1 = _zz_when_ReduceUnit_l90_10[12];
  assign _zz_when_ReduceUnit_l90_11 = (_zz_sumL0_1_1 ? _zz__zz_when_ReduceUnit_l90_11 : _zz_when_ReduceUnit_l90_10);
  always @(*) begin
    _zz_when_ReduceUnit_l115_3 = _zz_when_ReduceUnit_l115_2;
    if(!when_ReduceUnit_l90_1) begin
      if(when_ReduceUnit_l94_1) begin
        _zz_when_ReduceUnit_l115_3 = (_zz_when_ReduceUnit_l115_2 + 5'h02);
      end else begin
        if(when_ReduceUnit_l97_1) begin
          _zz_when_ReduceUnit_l115_3 = (_zz_when_ReduceUnit_l115_2 + 5'h01);
        end else begin
          if(when_ReduceUnit_l100_1) begin
            _zz_when_ReduceUnit_l115_3 = _zz_when_ReduceUnit_l115_2;
          end else begin
            if(when_ReduceUnit_l103_1) begin
              _zz_when_ReduceUnit_l115_3 = (_zz_when_ReduceUnit_l115_2 - 5'h01);
            end else begin
              if(when_ReduceUnit_l106_1) begin
                _zz_when_ReduceUnit_l115_3 = (_zz_when_ReduceUnit_l115_2 - 5'h02);
              end
            end
          end
        end
      end
    end
  end

  always @(*) begin
    _zz_sumL0_1_2 = 10'h0;
    if(!when_ReduceUnit_l90_1) begin
      if(when_ReduceUnit_l94_1) begin
        _zz_sumL0_1_2 = _zz_when_ReduceUnit_l90_11[11 : 2];
      end else begin
        if(when_ReduceUnit_l97_1) begin
          _zz_sumL0_1_2 = _zz_when_ReduceUnit_l90_11[10 : 1];
        end else begin
          if(when_ReduceUnit_l100_1) begin
            _zz_sumL0_1_2 = _zz_when_ReduceUnit_l90_11[9 : 0];
          end else begin
            if(when_ReduceUnit_l103_1) begin
              _zz_sumL0_1_2 = {_zz_when_ReduceUnit_l90_11[8 : 0],1'b0};
            end else begin
              if(when_ReduceUnit_l106_1) begin
                _zz_sumL0_1_2 = {_zz_when_ReduceUnit_l90_11[7 : 0],2'b00};
              end
            end
          end
        end
      end
    end
  end

  assign when_ReduceUnit_l90_1 = (_zz_when_ReduceUnit_l90_11 == 13'h0);
  assign when_ReduceUnit_l94_1 = _zz_when_ReduceUnit_l90_11[12];
  assign when_ReduceUnit_l97_1 = _zz_when_ReduceUnit_l90_11[11];
  assign when_ReduceUnit_l100_1 = _zz_when_ReduceUnit_l90_11[10];
  assign when_ReduceUnit_l103_1 = _zz_when_ReduceUnit_l90_11[9];
  assign when_ReduceUnit_l106_1 = _zz_when_ReduceUnit_l90_11[8];
  assign when_ReduceUnit_l115_1 = (5'h1f <= _zz_when_ReduceUnit_l115_3);
  assign sumL0_1 = _zz_sumL0_1;
  assign when_ReduceUnit_l47_2 = (sumElems_4[14 : 0] == 15'h0);
  assign when_ReduceUnit_l49_2 = (sumElems_5[14 : 0] == 15'h0);
  always @(*) begin
    _zz_sumL0_2 = sumElems_4;
    if(when_ReduceUnit_l47_2) begin
      _zz_sumL0_2 = sumElems_5;
    end else begin
      if(when_ReduceUnit_l49_2) begin
        _zz_sumL0_2 = sumElems_4;
      end else begin
        if(when_ReduceUnit_l90_2) begin
          _zz_sumL0_2 = 16'h0;
        end else begin
          if(!when_ReduceUnit_l94_2) begin
            if(!when_ReduceUnit_l97_2) begin
              if(!when_ReduceUnit_l100_2) begin
                if(!when_ReduceUnit_l103_2) begin
                  if(!when_ReduceUnit_l106_2) begin
                    _zz_sumL0_2 = 16'h0;
                  end
                end
              end
            end
          end
          if(when_ReduceUnit_l115_2) begin
            _zz_sumL0_2 = {{_zz_sumL0_2_1,5'h1f},10'h0};
          end else begin
            _zz_sumL0_2 = {{_zz_sumL0_2_1,_zz_when_ReduceUnit_l115_5},_zz_sumL0_2_2};
          end
        end
      end
    end
  end

  assign _zz_when_ReduceUnit_l65_6 = sumElems_4[14 : 10];
  assign _zz_when_ReduceUnit_l65_7 = sumElems_5[14 : 10];
  assign _zz_when_ReduceUnit_l90_12 = {1'b1,sumElems_4[9 : 0]};
  assign _zz_when_ReduceUnit_l90_13 = {1'b1,sumElems_5[9 : 0]};
  assign _zz_when_ReduceUnit_l65_8 = ($signed(_zz__zz_when_ReduceUnit_l65_8) - $signed(_zz__zz_when_ReduceUnit_l65_8_2));
  assign when_ReduceUnit_l65_2 = ($signed(6'h0) <= $signed(_zz_when_ReduceUnit_l65_8));
  always @(*) begin
    if(when_ReduceUnit_l65_2) begin
      _zz_when_ReduceUnit_l90_14 = {1'd0, _zz_when_ReduceUnit_l90_12};
    end else begin
      _zz_when_ReduceUnit_l90_14 = {1'd0, _zz__zz_when_ReduceUnit_l90_14};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65_2) begin
      _zz_when_ReduceUnit_l90_15 = {1'd0, _zz__zz_when_ReduceUnit_l90_15};
    end else begin
      _zz_when_ReduceUnit_l90_15 = {1'd0, _zz_when_ReduceUnit_l90_13};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65_2) begin
      _zz_when_ReduceUnit_l115_4 = _zz_when_ReduceUnit_l65_6;
    end else begin
      _zz_when_ReduceUnit_l115_4 = _zz_when_ReduceUnit_l65_7;
    end
  end

  assign _zz_when_ReduceUnit_l90_16 = ($signed(_zz__zz_when_ReduceUnit_l90_16) + $signed(_zz__zz_when_ReduceUnit_l90_16_5));
  assign _zz_sumL0_2_1 = _zz_when_ReduceUnit_l90_16[12];
  assign _zz_when_ReduceUnit_l90_17 = (_zz_sumL0_2_1 ? _zz__zz_when_ReduceUnit_l90_17 : _zz_when_ReduceUnit_l90_16);
  always @(*) begin
    _zz_when_ReduceUnit_l115_5 = _zz_when_ReduceUnit_l115_4;
    if(!when_ReduceUnit_l90_2) begin
      if(when_ReduceUnit_l94_2) begin
        _zz_when_ReduceUnit_l115_5 = (_zz_when_ReduceUnit_l115_4 + 5'h02);
      end else begin
        if(when_ReduceUnit_l97_2) begin
          _zz_when_ReduceUnit_l115_5 = (_zz_when_ReduceUnit_l115_4 + 5'h01);
        end else begin
          if(when_ReduceUnit_l100_2) begin
            _zz_when_ReduceUnit_l115_5 = _zz_when_ReduceUnit_l115_4;
          end else begin
            if(when_ReduceUnit_l103_2) begin
              _zz_when_ReduceUnit_l115_5 = (_zz_when_ReduceUnit_l115_4 - 5'h01);
            end else begin
              if(when_ReduceUnit_l106_2) begin
                _zz_when_ReduceUnit_l115_5 = (_zz_when_ReduceUnit_l115_4 - 5'h02);
              end
            end
          end
        end
      end
    end
  end

  always @(*) begin
    _zz_sumL0_2_2 = 10'h0;
    if(!when_ReduceUnit_l90_2) begin
      if(when_ReduceUnit_l94_2) begin
        _zz_sumL0_2_2 = _zz_when_ReduceUnit_l90_17[11 : 2];
      end else begin
        if(when_ReduceUnit_l97_2) begin
          _zz_sumL0_2_2 = _zz_when_ReduceUnit_l90_17[10 : 1];
        end else begin
          if(when_ReduceUnit_l100_2) begin
            _zz_sumL0_2_2 = _zz_when_ReduceUnit_l90_17[9 : 0];
          end else begin
            if(when_ReduceUnit_l103_2) begin
              _zz_sumL0_2_2 = {_zz_when_ReduceUnit_l90_17[8 : 0],1'b0};
            end else begin
              if(when_ReduceUnit_l106_2) begin
                _zz_sumL0_2_2 = {_zz_when_ReduceUnit_l90_17[7 : 0],2'b00};
              end
            end
          end
        end
      end
    end
  end

  assign when_ReduceUnit_l90_2 = (_zz_when_ReduceUnit_l90_17 == 13'h0);
  assign when_ReduceUnit_l94_2 = _zz_when_ReduceUnit_l90_17[12];
  assign when_ReduceUnit_l97_2 = _zz_when_ReduceUnit_l90_17[11];
  assign when_ReduceUnit_l100_2 = _zz_when_ReduceUnit_l90_17[10];
  assign when_ReduceUnit_l103_2 = _zz_when_ReduceUnit_l90_17[9];
  assign when_ReduceUnit_l106_2 = _zz_when_ReduceUnit_l90_17[8];
  assign when_ReduceUnit_l115_2 = (5'h1f <= _zz_when_ReduceUnit_l115_5);
  assign sumL0_2 = _zz_sumL0_2;
  assign when_ReduceUnit_l47_3 = (sumElems_6[14 : 0] == 15'h0);
  assign when_ReduceUnit_l49_3 = (sumElems_7[14 : 0] == 15'h0);
  always @(*) begin
    _zz_sumL0_3 = sumElems_6;
    if(when_ReduceUnit_l47_3) begin
      _zz_sumL0_3 = sumElems_7;
    end else begin
      if(when_ReduceUnit_l49_3) begin
        _zz_sumL0_3 = sumElems_6;
      end else begin
        if(when_ReduceUnit_l90_3) begin
          _zz_sumL0_3 = 16'h0;
        end else begin
          if(!when_ReduceUnit_l94_3) begin
            if(!when_ReduceUnit_l97_3) begin
              if(!when_ReduceUnit_l100_3) begin
                if(!when_ReduceUnit_l103_3) begin
                  if(!when_ReduceUnit_l106_3) begin
                    _zz_sumL0_3 = 16'h0;
                  end
                end
              end
            end
          end
          if(when_ReduceUnit_l115_3) begin
            _zz_sumL0_3 = {{_zz_sumL0_3_1,5'h1f},10'h0};
          end else begin
            _zz_sumL0_3 = {{_zz_sumL0_3_1,_zz_when_ReduceUnit_l115_7},_zz_sumL0_3_2};
          end
        end
      end
    end
  end

  assign _zz_when_ReduceUnit_l65_9 = sumElems_6[14 : 10];
  assign _zz_when_ReduceUnit_l65_10 = sumElems_7[14 : 10];
  assign _zz_when_ReduceUnit_l90_18 = {1'b1,sumElems_6[9 : 0]};
  assign _zz_when_ReduceUnit_l90_19 = {1'b1,sumElems_7[9 : 0]};
  assign _zz_when_ReduceUnit_l65_11 = ($signed(_zz__zz_when_ReduceUnit_l65_11) - $signed(_zz__zz_when_ReduceUnit_l65_11_2));
  assign when_ReduceUnit_l65_3 = ($signed(6'h0) <= $signed(_zz_when_ReduceUnit_l65_11));
  always @(*) begin
    if(when_ReduceUnit_l65_3) begin
      _zz_when_ReduceUnit_l90_20 = {1'd0, _zz_when_ReduceUnit_l90_18};
    end else begin
      _zz_when_ReduceUnit_l90_20 = {1'd0, _zz__zz_when_ReduceUnit_l90_20};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65_3) begin
      _zz_when_ReduceUnit_l90_21 = {1'd0, _zz__zz_when_ReduceUnit_l90_21};
    end else begin
      _zz_when_ReduceUnit_l90_21 = {1'd0, _zz_when_ReduceUnit_l90_19};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65_3) begin
      _zz_when_ReduceUnit_l115_6 = _zz_when_ReduceUnit_l65_9;
    end else begin
      _zz_when_ReduceUnit_l115_6 = _zz_when_ReduceUnit_l65_10;
    end
  end

  assign _zz_when_ReduceUnit_l90_22 = ($signed(_zz__zz_when_ReduceUnit_l90_22) + $signed(_zz__zz_when_ReduceUnit_l90_22_5));
  assign _zz_sumL0_3_1 = _zz_when_ReduceUnit_l90_22[12];
  assign _zz_when_ReduceUnit_l90_23 = (_zz_sumL0_3_1 ? _zz__zz_when_ReduceUnit_l90_23 : _zz_when_ReduceUnit_l90_22);
  always @(*) begin
    _zz_when_ReduceUnit_l115_7 = _zz_when_ReduceUnit_l115_6;
    if(!when_ReduceUnit_l90_3) begin
      if(when_ReduceUnit_l94_3) begin
        _zz_when_ReduceUnit_l115_7 = (_zz_when_ReduceUnit_l115_6 + 5'h02);
      end else begin
        if(when_ReduceUnit_l97_3) begin
          _zz_when_ReduceUnit_l115_7 = (_zz_when_ReduceUnit_l115_6 + 5'h01);
        end else begin
          if(when_ReduceUnit_l100_3) begin
            _zz_when_ReduceUnit_l115_7 = _zz_when_ReduceUnit_l115_6;
          end else begin
            if(when_ReduceUnit_l103_3) begin
              _zz_when_ReduceUnit_l115_7 = (_zz_when_ReduceUnit_l115_6 - 5'h01);
            end else begin
              if(when_ReduceUnit_l106_3) begin
                _zz_when_ReduceUnit_l115_7 = (_zz_when_ReduceUnit_l115_6 - 5'h02);
              end
            end
          end
        end
      end
    end
  end

  always @(*) begin
    _zz_sumL0_3_2 = 10'h0;
    if(!when_ReduceUnit_l90_3) begin
      if(when_ReduceUnit_l94_3) begin
        _zz_sumL0_3_2 = _zz_when_ReduceUnit_l90_23[11 : 2];
      end else begin
        if(when_ReduceUnit_l97_3) begin
          _zz_sumL0_3_2 = _zz_when_ReduceUnit_l90_23[10 : 1];
        end else begin
          if(when_ReduceUnit_l100_3) begin
            _zz_sumL0_3_2 = _zz_when_ReduceUnit_l90_23[9 : 0];
          end else begin
            if(when_ReduceUnit_l103_3) begin
              _zz_sumL0_3_2 = {_zz_when_ReduceUnit_l90_23[8 : 0],1'b0};
            end else begin
              if(when_ReduceUnit_l106_3) begin
                _zz_sumL0_3_2 = {_zz_when_ReduceUnit_l90_23[7 : 0],2'b00};
              end
            end
          end
        end
      end
    end
  end

  assign when_ReduceUnit_l90_3 = (_zz_when_ReduceUnit_l90_23 == 13'h0);
  assign when_ReduceUnit_l94_3 = _zz_when_ReduceUnit_l90_23[12];
  assign when_ReduceUnit_l97_3 = _zz_when_ReduceUnit_l90_23[11];
  assign when_ReduceUnit_l100_3 = _zz_when_ReduceUnit_l90_23[10];
  assign when_ReduceUnit_l103_3 = _zz_when_ReduceUnit_l90_23[9];
  assign when_ReduceUnit_l106_3 = _zz_when_ReduceUnit_l90_23[8];
  assign when_ReduceUnit_l115_3 = (5'h1f <= _zz_when_ReduceUnit_l115_7);
  assign sumL0_3 = _zz_sumL0_3;
  assign when_ReduceUnit_l47_4 = (sumL0_0[14 : 0] == 15'h0);
  assign when_ReduceUnit_l49_4 = (sumL0_1[14 : 0] == 15'h0);
  always @(*) begin
    _zz_sumL1_0 = sumL0_0;
    if(when_ReduceUnit_l47_4) begin
      _zz_sumL1_0 = sumL0_1;
    end else begin
      if(when_ReduceUnit_l49_4) begin
        _zz_sumL1_0 = sumL0_0;
      end else begin
        if(when_ReduceUnit_l90_4) begin
          _zz_sumL1_0 = 16'h0;
        end else begin
          if(!when_ReduceUnit_l94_4) begin
            if(!when_ReduceUnit_l97_4) begin
              if(!when_ReduceUnit_l100_4) begin
                if(!when_ReduceUnit_l103_4) begin
                  if(!when_ReduceUnit_l106_4) begin
                    _zz_sumL1_0 = 16'h0;
                  end
                end
              end
            end
          end
          if(when_ReduceUnit_l115_4) begin
            _zz_sumL1_0 = {{_zz_sumL1_0_1,5'h1f},10'h0};
          end else begin
            _zz_sumL1_0 = {{_zz_sumL1_0_1,_zz_when_ReduceUnit_l115_9},_zz_sumL1_0_2};
          end
        end
      end
    end
  end

  assign _zz_when_ReduceUnit_l65_12 = sumL0_0[14 : 10];
  assign _zz_when_ReduceUnit_l65_13 = sumL0_1[14 : 10];
  assign _zz_when_ReduceUnit_l90_24 = {1'b1,sumL0_0[9 : 0]};
  assign _zz_when_ReduceUnit_l90_25 = {1'b1,sumL0_1[9 : 0]};
  assign _zz_when_ReduceUnit_l65_14 = ($signed(_zz__zz_when_ReduceUnit_l65_14) - $signed(_zz__zz_when_ReduceUnit_l65_14_2));
  assign when_ReduceUnit_l65_4 = ($signed(6'h0) <= $signed(_zz_when_ReduceUnit_l65_14));
  always @(*) begin
    if(when_ReduceUnit_l65_4) begin
      _zz_when_ReduceUnit_l90_26 = {1'd0, _zz_when_ReduceUnit_l90_24};
    end else begin
      _zz_when_ReduceUnit_l90_26 = {1'd0, _zz__zz_when_ReduceUnit_l90_26};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65_4) begin
      _zz_when_ReduceUnit_l90_27 = {1'd0, _zz__zz_when_ReduceUnit_l90_27};
    end else begin
      _zz_when_ReduceUnit_l90_27 = {1'd0, _zz_when_ReduceUnit_l90_25};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65_4) begin
      _zz_when_ReduceUnit_l115_8 = _zz_when_ReduceUnit_l65_12;
    end else begin
      _zz_when_ReduceUnit_l115_8 = _zz_when_ReduceUnit_l65_13;
    end
  end

  assign _zz_when_ReduceUnit_l90_28 = ($signed(_zz__zz_when_ReduceUnit_l90_28) + $signed(_zz__zz_when_ReduceUnit_l90_28_5));
  assign _zz_sumL1_0_1 = _zz_when_ReduceUnit_l90_28[12];
  assign _zz_when_ReduceUnit_l90_29 = (_zz_sumL1_0_1 ? _zz__zz_when_ReduceUnit_l90_29 : _zz_when_ReduceUnit_l90_28);
  always @(*) begin
    _zz_when_ReduceUnit_l115_9 = _zz_when_ReduceUnit_l115_8;
    if(!when_ReduceUnit_l90_4) begin
      if(when_ReduceUnit_l94_4) begin
        _zz_when_ReduceUnit_l115_9 = (_zz_when_ReduceUnit_l115_8 + 5'h02);
      end else begin
        if(when_ReduceUnit_l97_4) begin
          _zz_when_ReduceUnit_l115_9 = (_zz_when_ReduceUnit_l115_8 + 5'h01);
        end else begin
          if(when_ReduceUnit_l100_4) begin
            _zz_when_ReduceUnit_l115_9 = _zz_when_ReduceUnit_l115_8;
          end else begin
            if(when_ReduceUnit_l103_4) begin
              _zz_when_ReduceUnit_l115_9 = (_zz_when_ReduceUnit_l115_8 - 5'h01);
            end else begin
              if(when_ReduceUnit_l106_4) begin
                _zz_when_ReduceUnit_l115_9 = (_zz_when_ReduceUnit_l115_8 - 5'h02);
              end
            end
          end
        end
      end
    end
  end

  always @(*) begin
    _zz_sumL1_0_2 = 10'h0;
    if(!when_ReduceUnit_l90_4) begin
      if(when_ReduceUnit_l94_4) begin
        _zz_sumL1_0_2 = _zz_when_ReduceUnit_l90_29[11 : 2];
      end else begin
        if(when_ReduceUnit_l97_4) begin
          _zz_sumL1_0_2 = _zz_when_ReduceUnit_l90_29[10 : 1];
        end else begin
          if(when_ReduceUnit_l100_4) begin
            _zz_sumL1_0_2 = _zz_when_ReduceUnit_l90_29[9 : 0];
          end else begin
            if(when_ReduceUnit_l103_4) begin
              _zz_sumL1_0_2 = {_zz_when_ReduceUnit_l90_29[8 : 0],1'b0};
            end else begin
              if(when_ReduceUnit_l106_4) begin
                _zz_sumL1_0_2 = {_zz_when_ReduceUnit_l90_29[7 : 0],2'b00};
              end
            end
          end
        end
      end
    end
  end

  assign when_ReduceUnit_l90_4 = (_zz_when_ReduceUnit_l90_29 == 13'h0);
  assign when_ReduceUnit_l94_4 = _zz_when_ReduceUnit_l90_29[12];
  assign when_ReduceUnit_l97_4 = _zz_when_ReduceUnit_l90_29[11];
  assign when_ReduceUnit_l100_4 = _zz_when_ReduceUnit_l90_29[10];
  assign when_ReduceUnit_l103_4 = _zz_when_ReduceUnit_l90_29[9];
  assign when_ReduceUnit_l106_4 = _zz_when_ReduceUnit_l90_29[8];
  assign when_ReduceUnit_l115_4 = (5'h1f <= _zz_when_ReduceUnit_l115_9);
  assign sumL1_0 = _zz_sumL1_0;
  assign when_ReduceUnit_l47_5 = (sumL0_2[14 : 0] == 15'h0);
  assign when_ReduceUnit_l49_5 = (sumL0_3[14 : 0] == 15'h0);
  always @(*) begin
    _zz_sumL1_1 = sumL0_2;
    if(when_ReduceUnit_l47_5) begin
      _zz_sumL1_1 = sumL0_3;
    end else begin
      if(when_ReduceUnit_l49_5) begin
        _zz_sumL1_1 = sumL0_2;
      end else begin
        if(when_ReduceUnit_l90_5) begin
          _zz_sumL1_1 = 16'h0;
        end else begin
          if(!when_ReduceUnit_l94_5) begin
            if(!when_ReduceUnit_l97_5) begin
              if(!when_ReduceUnit_l100_5) begin
                if(!when_ReduceUnit_l103_5) begin
                  if(!when_ReduceUnit_l106_5) begin
                    _zz_sumL1_1 = 16'h0;
                  end
                end
              end
            end
          end
          if(when_ReduceUnit_l115_5) begin
            _zz_sumL1_1 = {{_zz_sumL1_1_1,5'h1f},10'h0};
          end else begin
            _zz_sumL1_1 = {{_zz_sumL1_1_1,_zz_when_ReduceUnit_l115_11},_zz_sumL1_1_2};
          end
        end
      end
    end
  end

  assign _zz_when_ReduceUnit_l65_15 = sumL0_2[14 : 10];
  assign _zz_when_ReduceUnit_l65_16 = sumL0_3[14 : 10];
  assign _zz_when_ReduceUnit_l90_30 = {1'b1,sumL0_2[9 : 0]};
  assign _zz_when_ReduceUnit_l90_31 = {1'b1,sumL0_3[9 : 0]};
  assign _zz_when_ReduceUnit_l65_17 = ($signed(_zz__zz_when_ReduceUnit_l65_17) - $signed(_zz__zz_when_ReduceUnit_l65_17_2));
  assign when_ReduceUnit_l65_5 = ($signed(6'h0) <= $signed(_zz_when_ReduceUnit_l65_17));
  always @(*) begin
    if(when_ReduceUnit_l65_5) begin
      _zz_when_ReduceUnit_l90_32 = {1'd0, _zz_when_ReduceUnit_l90_30};
    end else begin
      _zz_when_ReduceUnit_l90_32 = {1'd0, _zz__zz_when_ReduceUnit_l90_32};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65_5) begin
      _zz_when_ReduceUnit_l90_33 = {1'd0, _zz__zz_when_ReduceUnit_l90_33};
    end else begin
      _zz_when_ReduceUnit_l90_33 = {1'd0, _zz_when_ReduceUnit_l90_31};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65_5) begin
      _zz_when_ReduceUnit_l115_10 = _zz_when_ReduceUnit_l65_15;
    end else begin
      _zz_when_ReduceUnit_l115_10 = _zz_when_ReduceUnit_l65_16;
    end
  end

  assign _zz_when_ReduceUnit_l90_34 = ($signed(_zz__zz_when_ReduceUnit_l90_34) + $signed(_zz__zz_when_ReduceUnit_l90_34_5));
  assign _zz_sumL1_1_1 = _zz_when_ReduceUnit_l90_34[12];
  assign _zz_when_ReduceUnit_l90_35 = (_zz_sumL1_1_1 ? _zz__zz_when_ReduceUnit_l90_35 : _zz_when_ReduceUnit_l90_34);
  always @(*) begin
    _zz_when_ReduceUnit_l115_11 = _zz_when_ReduceUnit_l115_10;
    if(!when_ReduceUnit_l90_5) begin
      if(when_ReduceUnit_l94_5) begin
        _zz_when_ReduceUnit_l115_11 = (_zz_when_ReduceUnit_l115_10 + 5'h02);
      end else begin
        if(when_ReduceUnit_l97_5) begin
          _zz_when_ReduceUnit_l115_11 = (_zz_when_ReduceUnit_l115_10 + 5'h01);
        end else begin
          if(when_ReduceUnit_l100_5) begin
            _zz_when_ReduceUnit_l115_11 = _zz_when_ReduceUnit_l115_10;
          end else begin
            if(when_ReduceUnit_l103_5) begin
              _zz_when_ReduceUnit_l115_11 = (_zz_when_ReduceUnit_l115_10 - 5'h01);
            end else begin
              if(when_ReduceUnit_l106_5) begin
                _zz_when_ReduceUnit_l115_11 = (_zz_when_ReduceUnit_l115_10 - 5'h02);
              end
            end
          end
        end
      end
    end
  end

  always @(*) begin
    _zz_sumL1_1_2 = 10'h0;
    if(!when_ReduceUnit_l90_5) begin
      if(when_ReduceUnit_l94_5) begin
        _zz_sumL1_1_2 = _zz_when_ReduceUnit_l90_35[11 : 2];
      end else begin
        if(when_ReduceUnit_l97_5) begin
          _zz_sumL1_1_2 = _zz_when_ReduceUnit_l90_35[10 : 1];
        end else begin
          if(when_ReduceUnit_l100_5) begin
            _zz_sumL1_1_2 = _zz_when_ReduceUnit_l90_35[9 : 0];
          end else begin
            if(when_ReduceUnit_l103_5) begin
              _zz_sumL1_1_2 = {_zz_when_ReduceUnit_l90_35[8 : 0],1'b0};
            end else begin
              if(when_ReduceUnit_l106_5) begin
                _zz_sumL1_1_2 = {_zz_when_ReduceUnit_l90_35[7 : 0],2'b00};
              end
            end
          end
        end
      end
    end
  end

  assign when_ReduceUnit_l90_5 = (_zz_when_ReduceUnit_l90_35 == 13'h0);
  assign when_ReduceUnit_l94_5 = _zz_when_ReduceUnit_l90_35[12];
  assign when_ReduceUnit_l97_5 = _zz_when_ReduceUnit_l90_35[11];
  assign when_ReduceUnit_l100_5 = _zz_when_ReduceUnit_l90_35[10];
  assign when_ReduceUnit_l103_5 = _zz_when_ReduceUnit_l90_35[9];
  assign when_ReduceUnit_l106_5 = _zz_when_ReduceUnit_l90_35[8];
  assign when_ReduceUnit_l115_5 = (5'h1f <= _zz_when_ReduceUnit_l115_11);
  assign sumL1_1 = _zz_sumL1_1;
  assign when_ReduceUnit_l47_6 = (sumL1_0[14 : 0] == 15'h0);
  assign when_ReduceUnit_l49_6 = (sumL1_1[14 : 0] == 15'h0);
  always @(*) begin
    sumResult = sumL1_0;
    if(when_ReduceUnit_l47_6) begin
      sumResult = sumL1_1;
    end else begin
      if(when_ReduceUnit_l49_6) begin
        sumResult = sumL1_0;
      end else begin
        if(when_ReduceUnit_l90_6) begin
          sumResult = 16'h0;
        end else begin
          if(!when_ReduceUnit_l94_6) begin
            if(!when_ReduceUnit_l97_6) begin
              if(!when_ReduceUnit_l100_6) begin
                if(!when_ReduceUnit_l103_6) begin
                  if(!when_ReduceUnit_l106_6) begin
                    sumResult = 16'h0;
                  end
                end
              end
            end
          end
          if(when_ReduceUnit_l115_6) begin
            sumResult = {{_zz_sumResult_6,5'h1f},10'h0};
          end else begin
            sumResult = {{_zz_sumResult_6,_zz_sumResult_7},_zz_sumResult_8};
          end
        end
      end
    end
  end

  assign _zz_when_ReduceUnit_l65_18 = sumL1_0[14 : 10];
  assign _zz_when_ReduceUnit_l65_19 = sumL1_1[14 : 10];
  assign _zz_sumResult = {1'b1,sumL1_0[9 : 0]};
  assign _zz_sumResult_1 = {1'b1,sumL1_1[9 : 0]};
  assign _zz_when_ReduceUnit_l65_20 = ($signed(_zz__zz_when_ReduceUnit_l65_20) - $signed(_zz__zz_when_ReduceUnit_l65_20_2));
  assign when_ReduceUnit_l65_6 = ($signed(6'h0) <= $signed(_zz_when_ReduceUnit_l65_20));
  always @(*) begin
    if(when_ReduceUnit_l65_6) begin
      _zz_sumResult_2 = {1'd0, _zz_sumResult};
    end else begin
      _zz_sumResult_2 = {1'd0, _zz__zz_sumResult_2};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65_6) begin
      _zz_sumResult_3 = {1'd0, _zz__zz_sumResult_3};
    end else begin
      _zz_sumResult_3 = {1'd0, _zz_sumResult_1};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65_6) begin
      _zz_sumResult_4 = _zz_when_ReduceUnit_l65_18;
    end else begin
      _zz_sumResult_4 = _zz_when_ReduceUnit_l65_19;
    end
  end

  assign _zz_sumResult_5 = ($signed(_zz__zz_sumResult_5) + $signed(_zz__zz_sumResult_5_5));
  assign _zz_sumResult_6 = _zz_sumResult_5[12];
  assign _zz_when_ReduceUnit_l90_36 = (_zz_sumResult_6 ? _zz__zz_when_ReduceUnit_l90_36 : _zz_sumResult_5);
  always @(*) begin
    _zz_sumResult_7 = _zz_sumResult_4;
    if(!when_ReduceUnit_l90_6) begin
      if(when_ReduceUnit_l94_6) begin
        _zz_sumResult_7 = (_zz_sumResult_4 + 5'h02);
      end else begin
        if(when_ReduceUnit_l97_6) begin
          _zz_sumResult_7 = (_zz_sumResult_4 + 5'h01);
        end else begin
          if(when_ReduceUnit_l100_6) begin
            _zz_sumResult_7 = _zz_sumResult_4;
          end else begin
            if(when_ReduceUnit_l103_6) begin
              _zz_sumResult_7 = (_zz_sumResult_4 - 5'h01);
            end else begin
              if(when_ReduceUnit_l106_6) begin
                _zz_sumResult_7 = (_zz_sumResult_4 - 5'h02);
              end
            end
          end
        end
      end
    end
  end

  always @(*) begin
    _zz_sumResult_8 = 10'h0;
    if(!when_ReduceUnit_l90_6) begin
      if(when_ReduceUnit_l94_6) begin
        _zz_sumResult_8 = _zz_when_ReduceUnit_l90_36[11 : 2];
      end else begin
        if(when_ReduceUnit_l97_6) begin
          _zz_sumResult_8 = _zz_when_ReduceUnit_l90_36[10 : 1];
        end else begin
          if(when_ReduceUnit_l100_6) begin
            _zz_sumResult_8 = _zz_when_ReduceUnit_l90_36[9 : 0];
          end else begin
            if(when_ReduceUnit_l103_6) begin
              _zz_sumResult_8 = {_zz_when_ReduceUnit_l90_36[8 : 0],1'b0};
            end else begin
              if(when_ReduceUnit_l106_6) begin
                _zz_sumResult_8 = {_zz_when_ReduceUnit_l90_36[7 : 0],2'b00};
              end
            end
          end
        end
      end
    end
  end

  assign when_ReduceUnit_l90_6 = (_zz_when_ReduceUnit_l90_36 == 13'h0);
  assign when_ReduceUnit_l94_6 = _zz_when_ReduceUnit_l90_36[12];
  assign when_ReduceUnit_l97_6 = _zz_when_ReduceUnit_l90_36[11];
  assign when_ReduceUnit_l100_6 = _zz_when_ReduceUnit_l90_36[10];
  assign when_ReduceUnit_l103_6 = _zz_when_ReduceUnit_l90_36[9];
  assign when_ReduceUnit_l106_6 = _zz_when_ReduceUnit_l90_36[8];
  assign when_ReduceUnit_l115_6 = (5'h1f <= _zz_sumResult_7);
  assign prefixVals_0 = (valid_0 ? sumElems_0 : 16'h0);
  assign when_ReduceUnit_l47_7 = (prefixVals_0[14 : 0] == 15'h0);
  assign when_ReduceUnit_l49_7 = (sumElems_1[14 : 0] == 15'h0);
  always @(*) begin
    _zz_prefixVals_1 = prefixVals_0;
    if(when_ReduceUnit_l47_7) begin
      _zz_prefixVals_1 = sumElems_1;
    end else begin
      if(when_ReduceUnit_l49_7) begin
        _zz_prefixVals_1 = prefixVals_0;
      end else begin
        if(when_ReduceUnit_l90_7) begin
          _zz_prefixVals_1 = 16'h0;
        end else begin
          if(!when_ReduceUnit_l94_7) begin
            if(!when_ReduceUnit_l97_7) begin
              if(!when_ReduceUnit_l100_7) begin
                if(!when_ReduceUnit_l103_7) begin
                  if(!when_ReduceUnit_l106_7) begin
                    _zz_prefixVals_1 = 16'h0;
                  end
                end
              end
            end
          end
          if(when_ReduceUnit_l115_7) begin
            _zz_prefixVals_1 = {{_zz_prefixVals_1_1,5'h1f},10'h0};
          end else begin
            _zz_prefixVals_1 = {{_zz_prefixVals_1_1,_zz_when_ReduceUnit_l115_13},_zz_prefixVals_1_2};
          end
        end
      end
    end
  end

  assign _zz_when_ReduceUnit_l65_21 = prefixVals_0[14 : 10];
  assign _zz_when_ReduceUnit_l65_22 = sumElems_1[14 : 10];
  assign _zz_when_ReduceUnit_l90_37 = {1'b1,prefixVals_0[9 : 0]};
  assign _zz_when_ReduceUnit_l90_38 = {1'b1,sumElems_1[9 : 0]};
  assign _zz_when_ReduceUnit_l65_23 = ($signed(_zz__zz_when_ReduceUnit_l65_23) - $signed(_zz__zz_when_ReduceUnit_l65_23_2));
  assign when_ReduceUnit_l65_7 = ($signed(6'h0) <= $signed(_zz_when_ReduceUnit_l65_23));
  always @(*) begin
    if(when_ReduceUnit_l65_7) begin
      _zz_when_ReduceUnit_l90_39 = {1'd0, _zz_when_ReduceUnit_l90_37};
    end else begin
      _zz_when_ReduceUnit_l90_39 = {1'd0, _zz__zz_when_ReduceUnit_l90_39};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65_7) begin
      _zz_when_ReduceUnit_l90_40 = {1'd0, _zz__zz_when_ReduceUnit_l90_40};
    end else begin
      _zz_when_ReduceUnit_l90_40 = {1'd0, _zz_when_ReduceUnit_l90_38};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65_7) begin
      _zz_when_ReduceUnit_l115_12 = _zz_when_ReduceUnit_l65_21;
    end else begin
      _zz_when_ReduceUnit_l115_12 = _zz_when_ReduceUnit_l65_22;
    end
  end

  assign _zz_when_ReduceUnit_l90_41 = ($signed(_zz__zz_when_ReduceUnit_l90_41) + $signed(_zz__zz_when_ReduceUnit_l90_41_5));
  assign _zz_prefixVals_1_1 = _zz_when_ReduceUnit_l90_41[12];
  assign _zz_when_ReduceUnit_l90_42 = (_zz_prefixVals_1_1 ? _zz__zz_when_ReduceUnit_l90_42 : _zz_when_ReduceUnit_l90_41);
  always @(*) begin
    _zz_when_ReduceUnit_l115_13 = _zz_when_ReduceUnit_l115_12;
    if(!when_ReduceUnit_l90_7) begin
      if(when_ReduceUnit_l94_7) begin
        _zz_when_ReduceUnit_l115_13 = (_zz_when_ReduceUnit_l115_12 + 5'h02);
      end else begin
        if(when_ReduceUnit_l97_7) begin
          _zz_when_ReduceUnit_l115_13 = (_zz_when_ReduceUnit_l115_12 + 5'h01);
        end else begin
          if(when_ReduceUnit_l100_7) begin
            _zz_when_ReduceUnit_l115_13 = _zz_when_ReduceUnit_l115_12;
          end else begin
            if(when_ReduceUnit_l103_7) begin
              _zz_when_ReduceUnit_l115_13 = (_zz_when_ReduceUnit_l115_12 - 5'h01);
            end else begin
              if(when_ReduceUnit_l106_7) begin
                _zz_when_ReduceUnit_l115_13 = (_zz_when_ReduceUnit_l115_12 - 5'h02);
              end
            end
          end
        end
      end
    end
  end

  always @(*) begin
    _zz_prefixVals_1_2 = 10'h0;
    if(!when_ReduceUnit_l90_7) begin
      if(when_ReduceUnit_l94_7) begin
        _zz_prefixVals_1_2 = _zz_when_ReduceUnit_l90_42[11 : 2];
      end else begin
        if(when_ReduceUnit_l97_7) begin
          _zz_prefixVals_1_2 = _zz_when_ReduceUnit_l90_42[10 : 1];
        end else begin
          if(when_ReduceUnit_l100_7) begin
            _zz_prefixVals_1_2 = _zz_when_ReduceUnit_l90_42[9 : 0];
          end else begin
            if(when_ReduceUnit_l103_7) begin
              _zz_prefixVals_1_2 = {_zz_when_ReduceUnit_l90_42[8 : 0],1'b0};
            end else begin
              if(when_ReduceUnit_l106_7) begin
                _zz_prefixVals_1_2 = {_zz_when_ReduceUnit_l90_42[7 : 0],2'b00};
              end
            end
          end
        end
      end
    end
  end

  assign when_ReduceUnit_l90_7 = (_zz_when_ReduceUnit_l90_42 == 13'h0);
  assign when_ReduceUnit_l94_7 = _zz_when_ReduceUnit_l90_42[12];
  assign when_ReduceUnit_l97_7 = _zz_when_ReduceUnit_l90_42[11];
  assign when_ReduceUnit_l100_7 = _zz_when_ReduceUnit_l90_42[10];
  assign when_ReduceUnit_l103_7 = _zz_when_ReduceUnit_l90_42[9];
  assign when_ReduceUnit_l106_7 = _zz_when_ReduceUnit_l90_42[8];
  assign when_ReduceUnit_l115_7 = (5'h1f <= _zz_when_ReduceUnit_l115_13);
  assign prefixVals_1 = (valid_1 ? _zz_prefixVals_1 : prefixVals_0);
  assign when_ReduceUnit_l47_8 = (prefixVals_1[14 : 0] == 15'h0);
  assign when_ReduceUnit_l49_8 = (sumElems_2[14 : 0] == 15'h0);
  always @(*) begin
    _zz_prefixVals_2 = prefixVals_1;
    if(when_ReduceUnit_l47_8) begin
      _zz_prefixVals_2 = sumElems_2;
    end else begin
      if(when_ReduceUnit_l49_8) begin
        _zz_prefixVals_2 = prefixVals_1;
      end else begin
        if(when_ReduceUnit_l90_8) begin
          _zz_prefixVals_2 = 16'h0;
        end else begin
          if(!when_ReduceUnit_l94_8) begin
            if(!when_ReduceUnit_l97_8) begin
              if(!when_ReduceUnit_l100_8) begin
                if(!when_ReduceUnit_l103_8) begin
                  if(!when_ReduceUnit_l106_8) begin
                    _zz_prefixVals_2 = 16'h0;
                  end
                end
              end
            end
          end
          if(when_ReduceUnit_l115_8) begin
            _zz_prefixVals_2 = {{_zz_prefixVals_2_1,5'h1f},10'h0};
          end else begin
            _zz_prefixVals_2 = {{_zz_prefixVals_2_1,_zz_when_ReduceUnit_l115_15},_zz_prefixVals_2_2};
          end
        end
      end
    end
  end

  assign _zz_when_ReduceUnit_l65_24 = prefixVals_1[14 : 10];
  assign _zz_when_ReduceUnit_l65_25 = sumElems_2[14 : 10];
  assign _zz_when_ReduceUnit_l90_43 = {1'b1,prefixVals_1[9 : 0]};
  assign _zz_when_ReduceUnit_l90_44 = {1'b1,sumElems_2[9 : 0]};
  assign _zz_when_ReduceUnit_l65_26 = ($signed(_zz__zz_when_ReduceUnit_l65_26) - $signed(_zz__zz_when_ReduceUnit_l65_26_2));
  assign when_ReduceUnit_l65_8 = ($signed(6'h0) <= $signed(_zz_when_ReduceUnit_l65_26));
  always @(*) begin
    if(when_ReduceUnit_l65_8) begin
      _zz_when_ReduceUnit_l90_45 = {1'd0, _zz_when_ReduceUnit_l90_43};
    end else begin
      _zz_when_ReduceUnit_l90_45 = {1'd0, _zz__zz_when_ReduceUnit_l90_45};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65_8) begin
      _zz_when_ReduceUnit_l90_46 = {1'd0, _zz__zz_when_ReduceUnit_l90_46};
    end else begin
      _zz_when_ReduceUnit_l90_46 = {1'd0, _zz_when_ReduceUnit_l90_44};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65_8) begin
      _zz_when_ReduceUnit_l115_14 = _zz_when_ReduceUnit_l65_24;
    end else begin
      _zz_when_ReduceUnit_l115_14 = _zz_when_ReduceUnit_l65_25;
    end
  end

  assign _zz_when_ReduceUnit_l90_47 = ($signed(_zz__zz_when_ReduceUnit_l90_47) + $signed(_zz__zz_when_ReduceUnit_l90_47_5));
  assign _zz_prefixVals_2_1 = _zz_when_ReduceUnit_l90_47[12];
  assign _zz_when_ReduceUnit_l90_48 = (_zz_prefixVals_2_1 ? _zz__zz_when_ReduceUnit_l90_48 : _zz_when_ReduceUnit_l90_47);
  always @(*) begin
    _zz_when_ReduceUnit_l115_15 = _zz_when_ReduceUnit_l115_14;
    if(!when_ReduceUnit_l90_8) begin
      if(when_ReduceUnit_l94_8) begin
        _zz_when_ReduceUnit_l115_15 = (_zz_when_ReduceUnit_l115_14 + 5'h02);
      end else begin
        if(when_ReduceUnit_l97_8) begin
          _zz_when_ReduceUnit_l115_15 = (_zz_when_ReduceUnit_l115_14 + 5'h01);
        end else begin
          if(when_ReduceUnit_l100_8) begin
            _zz_when_ReduceUnit_l115_15 = _zz_when_ReduceUnit_l115_14;
          end else begin
            if(when_ReduceUnit_l103_8) begin
              _zz_when_ReduceUnit_l115_15 = (_zz_when_ReduceUnit_l115_14 - 5'h01);
            end else begin
              if(when_ReduceUnit_l106_8) begin
                _zz_when_ReduceUnit_l115_15 = (_zz_when_ReduceUnit_l115_14 - 5'h02);
              end
            end
          end
        end
      end
    end
  end

  always @(*) begin
    _zz_prefixVals_2_2 = 10'h0;
    if(!when_ReduceUnit_l90_8) begin
      if(when_ReduceUnit_l94_8) begin
        _zz_prefixVals_2_2 = _zz_when_ReduceUnit_l90_48[11 : 2];
      end else begin
        if(when_ReduceUnit_l97_8) begin
          _zz_prefixVals_2_2 = _zz_when_ReduceUnit_l90_48[10 : 1];
        end else begin
          if(when_ReduceUnit_l100_8) begin
            _zz_prefixVals_2_2 = _zz_when_ReduceUnit_l90_48[9 : 0];
          end else begin
            if(when_ReduceUnit_l103_8) begin
              _zz_prefixVals_2_2 = {_zz_when_ReduceUnit_l90_48[8 : 0],1'b0};
            end else begin
              if(when_ReduceUnit_l106_8) begin
                _zz_prefixVals_2_2 = {_zz_when_ReduceUnit_l90_48[7 : 0],2'b00};
              end
            end
          end
        end
      end
    end
  end

  assign when_ReduceUnit_l90_8 = (_zz_when_ReduceUnit_l90_48 == 13'h0);
  assign when_ReduceUnit_l94_8 = _zz_when_ReduceUnit_l90_48[12];
  assign when_ReduceUnit_l97_8 = _zz_when_ReduceUnit_l90_48[11];
  assign when_ReduceUnit_l100_8 = _zz_when_ReduceUnit_l90_48[10];
  assign when_ReduceUnit_l103_8 = _zz_when_ReduceUnit_l90_48[9];
  assign when_ReduceUnit_l106_8 = _zz_when_ReduceUnit_l90_48[8];
  assign when_ReduceUnit_l115_8 = (5'h1f <= _zz_when_ReduceUnit_l115_15);
  assign prefixVals_2 = (valid_2 ? _zz_prefixVals_2 : prefixVals_1);
  assign when_ReduceUnit_l47_9 = (prefixVals_2[14 : 0] == 15'h0);
  assign when_ReduceUnit_l49_9 = (sumElems_3[14 : 0] == 15'h0);
  always @(*) begin
    _zz_prefixVals_3 = prefixVals_2;
    if(when_ReduceUnit_l47_9) begin
      _zz_prefixVals_3 = sumElems_3;
    end else begin
      if(when_ReduceUnit_l49_9) begin
        _zz_prefixVals_3 = prefixVals_2;
      end else begin
        if(when_ReduceUnit_l90_9) begin
          _zz_prefixVals_3 = 16'h0;
        end else begin
          if(!when_ReduceUnit_l94_9) begin
            if(!when_ReduceUnit_l97_9) begin
              if(!when_ReduceUnit_l100_9) begin
                if(!when_ReduceUnit_l103_9) begin
                  if(!when_ReduceUnit_l106_9) begin
                    _zz_prefixVals_3 = 16'h0;
                  end
                end
              end
            end
          end
          if(when_ReduceUnit_l115_9) begin
            _zz_prefixVals_3 = {{_zz_prefixVals_3_1,5'h1f},10'h0};
          end else begin
            _zz_prefixVals_3 = {{_zz_prefixVals_3_1,_zz_when_ReduceUnit_l115_17},_zz_prefixVals_3_2};
          end
        end
      end
    end
  end

  assign _zz_when_ReduceUnit_l65_27 = prefixVals_2[14 : 10];
  assign _zz_when_ReduceUnit_l65_28 = sumElems_3[14 : 10];
  assign _zz_when_ReduceUnit_l90_49 = {1'b1,prefixVals_2[9 : 0]};
  assign _zz_when_ReduceUnit_l90_50 = {1'b1,sumElems_3[9 : 0]};
  assign _zz_when_ReduceUnit_l65_29 = ($signed(_zz__zz_when_ReduceUnit_l65_29) - $signed(_zz__zz_when_ReduceUnit_l65_29_2));
  assign when_ReduceUnit_l65_9 = ($signed(6'h0) <= $signed(_zz_when_ReduceUnit_l65_29));
  always @(*) begin
    if(when_ReduceUnit_l65_9) begin
      _zz_when_ReduceUnit_l90_51 = {1'd0, _zz_when_ReduceUnit_l90_49};
    end else begin
      _zz_when_ReduceUnit_l90_51 = {1'd0, _zz__zz_when_ReduceUnit_l90_51};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65_9) begin
      _zz_when_ReduceUnit_l90_52 = {1'd0, _zz__zz_when_ReduceUnit_l90_52};
    end else begin
      _zz_when_ReduceUnit_l90_52 = {1'd0, _zz_when_ReduceUnit_l90_50};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65_9) begin
      _zz_when_ReduceUnit_l115_16 = _zz_when_ReduceUnit_l65_27;
    end else begin
      _zz_when_ReduceUnit_l115_16 = _zz_when_ReduceUnit_l65_28;
    end
  end

  assign _zz_when_ReduceUnit_l90_53 = ($signed(_zz__zz_when_ReduceUnit_l90_53) + $signed(_zz__zz_when_ReduceUnit_l90_53_5));
  assign _zz_prefixVals_3_1 = _zz_when_ReduceUnit_l90_53[12];
  assign _zz_when_ReduceUnit_l90_54 = (_zz_prefixVals_3_1 ? _zz__zz_when_ReduceUnit_l90_54 : _zz_when_ReduceUnit_l90_53);
  always @(*) begin
    _zz_when_ReduceUnit_l115_17 = _zz_when_ReduceUnit_l115_16;
    if(!when_ReduceUnit_l90_9) begin
      if(when_ReduceUnit_l94_9) begin
        _zz_when_ReduceUnit_l115_17 = (_zz_when_ReduceUnit_l115_16 + 5'h02);
      end else begin
        if(when_ReduceUnit_l97_9) begin
          _zz_when_ReduceUnit_l115_17 = (_zz_when_ReduceUnit_l115_16 + 5'h01);
        end else begin
          if(when_ReduceUnit_l100_9) begin
            _zz_when_ReduceUnit_l115_17 = _zz_when_ReduceUnit_l115_16;
          end else begin
            if(when_ReduceUnit_l103_9) begin
              _zz_when_ReduceUnit_l115_17 = (_zz_when_ReduceUnit_l115_16 - 5'h01);
            end else begin
              if(when_ReduceUnit_l106_9) begin
                _zz_when_ReduceUnit_l115_17 = (_zz_when_ReduceUnit_l115_16 - 5'h02);
              end
            end
          end
        end
      end
    end
  end

  always @(*) begin
    _zz_prefixVals_3_2 = 10'h0;
    if(!when_ReduceUnit_l90_9) begin
      if(when_ReduceUnit_l94_9) begin
        _zz_prefixVals_3_2 = _zz_when_ReduceUnit_l90_54[11 : 2];
      end else begin
        if(when_ReduceUnit_l97_9) begin
          _zz_prefixVals_3_2 = _zz_when_ReduceUnit_l90_54[10 : 1];
        end else begin
          if(when_ReduceUnit_l100_9) begin
            _zz_prefixVals_3_2 = _zz_when_ReduceUnit_l90_54[9 : 0];
          end else begin
            if(when_ReduceUnit_l103_9) begin
              _zz_prefixVals_3_2 = {_zz_when_ReduceUnit_l90_54[8 : 0],1'b0};
            end else begin
              if(when_ReduceUnit_l106_9) begin
                _zz_prefixVals_3_2 = {_zz_when_ReduceUnit_l90_54[7 : 0],2'b00};
              end
            end
          end
        end
      end
    end
  end

  assign when_ReduceUnit_l90_9 = (_zz_when_ReduceUnit_l90_54 == 13'h0);
  assign when_ReduceUnit_l94_9 = _zz_when_ReduceUnit_l90_54[12];
  assign when_ReduceUnit_l97_9 = _zz_when_ReduceUnit_l90_54[11];
  assign when_ReduceUnit_l100_9 = _zz_when_ReduceUnit_l90_54[10];
  assign when_ReduceUnit_l103_9 = _zz_when_ReduceUnit_l90_54[9];
  assign when_ReduceUnit_l106_9 = _zz_when_ReduceUnit_l90_54[8];
  assign when_ReduceUnit_l115_9 = (5'h1f <= _zz_when_ReduceUnit_l115_17);
  assign prefixVals_3 = (valid_3 ? _zz_prefixVals_3 : prefixVals_2);
  assign when_ReduceUnit_l47_10 = (prefixVals_3[14 : 0] == 15'h0);
  assign when_ReduceUnit_l49_10 = (sumElems_4[14 : 0] == 15'h0);
  always @(*) begin
    _zz_prefixVals_4 = prefixVals_3;
    if(when_ReduceUnit_l47_10) begin
      _zz_prefixVals_4 = sumElems_4;
    end else begin
      if(when_ReduceUnit_l49_10) begin
        _zz_prefixVals_4 = prefixVals_3;
      end else begin
        if(when_ReduceUnit_l90_10) begin
          _zz_prefixVals_4 = 16'h0;
        end else begin
          if(!when_ReduceUnit_l94_10) begin
            if(!when_ReduceUnit_l97_10) begin
              if(!when_ReduceUnit_l100_10) begin
                if(!when_ReduceUnit_l103_10) begin
                  if(!when_ReduceUnit_l106_10) begin
                    _zz_prefixVals_4 = 16'h0;
                  end
                end
              end
            end
          end
          if(when_ReduceUnit_l115_10) begin
            _zz_prefixVals_4 = {{_zz_prefixVals_4_1,5'h1f},10'h0};
          end else begin
            _zz_prefixVals_4 = {{_zz_prefixVals_4_1,_zz_when_ReduceUnit_l115_19},_zz_prefixVals_4_2};
          end
        end
      end
    end
  end

  assign _zz_when_ReduceUnit_l65_30 = prefixVals_3[14 : 10];
  assign _zz_when_ReduceUnit_l65_31 = sumElems_4[14 : 10];
  assign _zz_when_ReduceUnit_l90_55 = {1'b1,prefixVals_3[9 : 0]};
  assign _zz_when_ReduceUnit_l90_56 = {1'b1,sumElems_4[9 : 0]};
  assign _zz_when_ReduceUnit_l65_32 = ($signed(_zz__zz_when_ReduceUnit_l65_32) - $signed(_zz__zz_when_ReduceUnit_l65_32_2));
  assign when_ReduceUnit_l65_10 = ($signed(6'h0) <= $signed(_zz_when_ReduceUnit_l65_32));
  always @(*) begin
    if(when_ReduceUnit_l65_10) begin
      _zz_when_ReduceUnit_l90_57 = {1'd0, _zz_when_ReduceUnit_l90_55};
    end else begin
      _zz_when_ReduceUnit_l90_57 = {1'd0, _zz__zz_when_ReduceUnit_l90_57};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65_10) begin
      _zz_when_ReduceUnit_l90_58 = {1'd0, _zz__zz_when_ReduceUnit_l90_58};
    end else begin
      _zz_when_ReduceUnit_l90_58 = {1'd0, _zz_when_ReduceUnit_l90_56};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65_10) begin
      _zz_when_ReduceUnit_l115_18 = _zz_when_ReduceUnit_l65_30;
    end else begin
      _zz_when_ReduceUnit_l115_18 = _zz_when_ReduceUnit_l65_31;
    end
  end

  assign _zz_when_ReduceUnit_l90_59 = ($signed(_zz__zz_when_ReduceUnit_l90_59) + $signed(_zz__zz_when_ReduceUnit_l90_59_5));
  assign _zz_prefixVals_4_1 = _zz_when_ReduceUnit_l90_59[12];
  assign _zz_when_ReduceUnit_l90_60 = (_zz_prefixVals_4_1 ? _zz__zz_when_ReduceUnit_l90_60 : _zz_when_ReduceUnit_l90_59);
  always @(*) begin
    _zz_when_ReduceUnit_l115_19 = _zz_when_ReduceUnit_l115_18;
    if(!when_ReduceUnit_l90_10) begin
      if(when_ReduceUnit_l94_10) begin
        _zz_when_ReduceUnit_l115_19 = (_zz_when_ReduceUnit_l115_18 + 5'h02);
      end else begin
        if(when_ReduceUnit_l97_10) begin
          _zz_when_ReduceUnit_l115_19 = (_zz_when_ReduceUnit_l115_18 + 5'h01);
        end else begin
          if(when_ReduceUnit_l100_10) begin
            _zz_when_ReduceUnit_l115_19 = _zz_when_ReduceUnit_l115_18;
          end else begin
            if(when_ReduceUnit_l103_10) begin
              _zz_when_ReduceUnit_l115_19 = (_zz_when_ReduceUnit_l115_18 - 5'h01);
            end else begin
              if(when_ReduceUnit_l106_10) begin
                _zz_when_ReduceUnit_l115_19 = (_zz_when_ReduceUnit_l115_18 - 5'h02);
              end
            end
          end
        end
      end
    end
  end

  always @(*) begin
    _zz_prefixVals_4_2 = 10'h0;
    if(!when_ReduceUnit_l90_10) begin
      if(when_ReduceUnit_l94_10) begin
        _zz_prefixVals_4_2 = _zz_when_ReduceUnit_l90_60[11 : 2];
      end else begin
        if(when_ReduceUnit_l97_10) begin
          _zz_prefixVals_4_2 = _zz_when_ReduceUnit_l90_60[10 : 1];
        end else begin
          if(when_ReduceUnit_l100_10) begin
            _zz_prefixVals_4_2 = _zz_when_ReduceUnit_l90_60[9 : 0];
          end else begin
            if(when_ReduceUnit_l103_10) begin
              _zz_prefixVals_4_2 = {_zz_when_ReduceUnit_l90_60[8 : 0],1'b0};
            end else begin
              if(when_ReduceUnit_l106_10) begin
                _zz_prefixVals_4_2 = {_zz_when_ReduceUnit_l90_60[7 : 0],2'b00};
              end
            end
          end
        end
      end
    end
  end

  assign when_ReduceUnit_l90_10 = (_zz_when_ReduceUnit_l90_60 == 13'h0);
  assign when_ReduceUnit_l94_10 = _zz_when_ReduceUnit_l90_60[12];
  assign when_ReduceUnit_l97_10 = _zz_when_ReduceUnit_l90_60[11];
  assign when_ReduceUnit_l100_10 = _zz_when_ReduceUnit_l90_60[10];
  assign when_ReduceUnit_l103_10 = _zz_when_ReduceUnit_l90_60[9];
  assign when_ReduceUnit_l106_10 = _zz_when_ReduceUnit_l90_60[8];
  assign when_ReduceUnit_l115_10 = (5'h1f <= _zz_when_ReduceUnit_l115_19);
  assign prefixVals_4 = (valid_4 ? _zz_prefixVals_4 : prefixVals_3);
  assign when_ReduceUnit_l47_11 = (prefixVals_4[14 : 0] == 15'h0);
  assign when_ReduceUnit_l49_11 = (sumElems_5[14 : 0] == 15'h0);
  always @(*) begin
    _zz_prefixVals_5 = prefixVals_4;
    if(when_ReduceUnit_l47_11) begin
      _zz_prefixVals_5 = sumElems_5;
    end else begin
      if(when_ReduceUnit_l49_11) begin
        _zz_prefixVals_5 = prefixVals_4;
      end else begin
        if(when_ReduceUnit_l90_11) begin
          _zz_prefixVals_5 = 16'h0;
        end else begin
          if(!when_ReduceUnit_l94_11) begin
            if(!when_ReduceUnit_l97_11) begin
              if(!when_ReduceUnit_l100_11) begin
                if(!when_ReduceUnit_l103_11) begin
                  if(!when_ReduceUnit_l106_11) begin
                    _zz_prefixVals_5 = 16'h0;
                  end
                end
              end
            end
          end
          if(when_ReduceUnit_l115_11) begin
            _zz_prefixVals_5 = {{_zz_prefixVals_5_1,5'h1f},10'h0};
          end else begin
            _zz_prefixVals_5 = {{_zz_prefixVals_5_1,_zz_when_ReduceUnit_l115_21},_zz_prefixVals_5_2};
          end
        end
      end
    end
  end

  assign _zz_when_ReduceUnit_l65_33 = prefixVals_4[14 : 10];
  assign _zz_when_ReduceUnit_l65_34 = sumElems_5[14 : 10];
  assign _zz_when_ReduceUnit_l90_61 = {1'b1,prefixVals_4[9 : 0]};
  assign _zz_when_ReduceUnit_l90_62 = {1'b1,sumElems_5[9 : 0]};
  assign _zz_when_ReduceUnit_l65_35 = ($signed(_zz__zz_when_ReduceUnit_l65_35) - $signed(_zz__zz_when_ReduceUnit_l65_35_2));
  assign when_ReduceUnit_l65_11 = ($signed(6'h0) <= $signed(_zz_when_ReduceUnit_l65_35));
  always @(*) begin
    if(when_ReduceUnit_l65_11) begin
      _zz_when_ReduceUnit_l90_63 = {1'd0, _zz_when_ReduceUnit_l90_61};
    end else begin
      _zz_when_ReduceUnit_l90_63 = {1'd0, _zz__zz_when_ReduceUnit_l90_63};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65_11) begin
      _zz_when_ReduceUnit_l90_64 = {1'd0, _zz__zz_when_ReduceUnit_l90_64};
    end else begin
      _zz_when_ReduceUnit_l90_64 = {1'd0, _zz_when_ReduceUnit_l90_62};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65_11) begin
      _zz_when_ReduceUnit_l115_20 = _zz_when_ReduceUnit_l65_33;
    end else begin
      _zz_when_ReduceUnit_l115_20 = _zz_when_ReduceUnit_l65_34;
    end
  end

  assign _zz_when_ReduceUnit_l90_65 = ($signed(_zz__zz_when_ReduceUnit_l90_65) + $signed(_zz__zz_when_ReduceUnit_l90_65_5));
  assign _zz_prefixVals_5_1 = _zz_when_ReduceUnit_l90_65[12];
  assign _zz_when_ReduceUnit_l90_66 = (_zz_prefixVals_5_1 ? _zz__zz_when_ReduceUnit_l90_66 : _zz_when_ReduceUnit_l90_65);
  always @(*) begin
    _zz_when_ReduceUnit_l115_21 = _zz_when_ReduceUnit_l115_20;
    if(!when_ReduceUnit_l90_11) begin
      if(when_ReduceUnit_l94_11) begin
        _zz_when_ReduceUnit_l115_21 = (_zz_when_ReduceUnit_l115_20 + 5'h02);
      end else begin
        if(when_ReduceUnit_l97_11) begin
          _zz_when_ReduceUnit_l115_21 = (_zz_when_ReduceUnit_l115_20 + 5'h01);
        end else begin
          if(when_ReduceUnit_l100_11) begin
            _zz_when_ReduceUnit_l115_21 = _zz_when_ReduceUnit_l115_20;
          end else begin
            if(when_ReduceUnit_l103_11) begin
              _zz_when_ReduceUnit_l115_21 = (_zz_when_ReduceUnit_l115_20 - 5'h01);
            end else begin
              if(when_ReduceUnit_l106_11) begin
                _zz_when_ReduceUnit_l115_21 = (_zz_when_ReduceUnit_l115_20 - 5'h02);
              end
            end
          end
        end
      end
    end
  end

  always @(*) begin
    _zz_prefixVals_5_2 = 10'h0;
    if(!when_ReduceUnit_l90_11) begin
      if(when_ReduceUnit_l94_11) begin
        _zz_prefixVals_5_2 = _zz_when_ReduceUnit_l90_66[11 : 2];
      end else begin
        if(when_ReduceUnit_l97_11) begin
          _zz_prefixVals_5_2 = _zz_when_ReduceUnit_l90_66[10 : 1];
        end else begin
          if(when_ReduceUnit_l100_11) begin
            _zz_prefixVals_5_2 = _zz_when_ReduceUnit_l90_66[9 : 0];
          end else begin
            if(when_ReduceUnit_l103_11) begin
              _zz_prefixVals_5_2 = {_zz_when_ReduceUnit_l90_66[8 : 0],1'b0};
            end else begin
              if(when_ReduceUnit_l106_11) begin
                _zz_prefixVals_5_2 = {_zz_when_ReduceUnit_l90_66[7 : 0],2'b00};
              end
            end
          end
        end
      end
    end
  end

  assign when_ReduceUnit_l90_11 = (_zz_when_ReduceUnit_l90_66 == 13'h0);
  assign when_ReduceUnit_l94_11 = _zz_when_ReduceUnit_l90_66[12];
  assign when_ReduceUnit_l97_11 = _zz_when_ReduceUnit_l90_66[11];
  assign when_ReduceUnit_l100_11 = _zz_when_ReduceUnit_l90_66[10];
  assign when_ReduceUnit_l103_11 = _zz_when_ReduceUnit_l90_66[9];
  assign when_ReduceUnit_l106_11 = _zz_when_ReduceUnit_l90_66[8];
  assign when_ReduceUnit_l115_11 = (5'h1f <= _zz_when_ReduceUnit_l115_21);
  assign prefixVals_5 = (valid_5 ? _zz_prefixVals_5 : prefixVals_4);
  assign when_ReduceUnit_l47_12 = (prefixVals_5[14 : 0] == 15'h0);
  assign when_ReduceUnit_l49_12 = (sumElems_6[14 : 0] == 15'h0);
  always @(*) begin
    _zz_prefixVals_6 = prefixVals_5;
    if(when_ReduceUnit_l47_12) begin
      _zz_prefixVals_6 = sumElems_6;
    end else begin
      if(when_ReduceUnit_l49_12) begin
        _zz_prefixVals_6 = prefixVals_5;
      end else begin
        if(when_ReduceUnit_l90_12) begin
          _zz_prefixVals_6 = 16'h0;
        end else begin
          if(!when_ReduceUnit_l94_12) begin
            if(!when_ReduceUnit_l97_12) begin
              if(!when_ReduceUnit_l100_12) begin
                if(!when_ReduceUnit_l103_12) begin
                  if(!when_ReduceUnit_l106_12) begin
                    _zz_prefixVals_6 = 16'h0;
                  end
                end
              end
            end
          end
          if(when_ReduceUnit_l115_12) begin
            _zz_prefixVals_6 = {{_zz_prefixVals_6_1,5'h1f},10'h0};
          end else begin
            _zz_prefixVals_6 = {{_zz_prefixVals_6_1,_zz_when_ReduceUnit_l115_23},_zz_prefixVals_6_2};
          end
        end
      end
    end
  end

  assign _zz_when_ReduceUnit_l65_36 = prefixVals_5[14 : 10];
  assign _zz_when_ReduceUnit_l65_37 = sumElems_6[14 : 10];
  assign _zz_when_ReduceUnit_l90_67 = {1'b1,prefixVals_5[9 : 0]};
  assign _zz_when_ReduceUnit_l90_68 = {1'b1,sumElems_6[9 : 0]};
  assign _zz_when_ReduceUnit_l65_38 = ($signed(_zz__zz_when_ReduceUnit_l65_38) - $signed(_zz__zz_when_ReduceUnit_l65_38_2));
  assign when_ReduceUnit_l65_12 = ($signed(6'h0) <= $signed(_zz_when_ReduceUnit_l65_38));
  always @(*) begin
    if(when_ReduceUnit_l65_12) begin
      _zz_when_ReduceUnit_l90_69 = {1'd0, _zz_when_ReduceUnit_l90_67};
    end else begin
      _zz_when_ReduceUnit_l90_69 = {1'd0, _zz__zz_when_ReduceUnit_l90_69};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65_12) begin
      _zz_when_ReduceUnit_l90_70 = {1'd0, _zz__zz_when_ReduceUnit_l90_70};
    end else begin
      _zz_when_ReduceUnit_l90_70 = {1'd0, _zz_when_ReduceUnit_l90_68};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65_12) begin
      _zz_when_ReduceUnit_l115_22 = _zz_when_ReduceUnit_l65_36;
    end else begin
      _zz_when_ReduceUnit_l115_22 = _zz_when_ReduceUnit_l65_37;
    end
  end

  assign _zz_when_ReduceUnit_l90_71 = ($signed(_zz__zz_when_ReduceUnit_l90_71) + $signed(_zz__zz_when_ReduceUnit_l90_71_5));
  assign _zz_prefixVals_6_1 = _zz_when_ReduceUnit_l90_71[12];
  assign _zz_when_ReduceUnit_l90_72 = (_zz_prefixVals_6_1 ? _zz__zz_when_ReduceUnit_l90_72 : _zz_when_ReduceUnit_l90_71);
  always @(*) begin
    _zz_when_ReduceUnit_l115_23 = _zz_when_ReduceUnit_l115_22;
    if(!when_ReduceUnit_l90_12) begin
      if(when_ReduceUnit_l94_12) begin
        _zz_when_ReduceUnit_l115_23 = (_zz_when_ReduceUnit_l115_22 + 5'h02);
      end else begin
        if(when_ReduceUnit_l97_12) begin
          _zz_when_ReduceUnit_l115_23 = (_zz_when_ReduceUnit_l115_22 + 5'h01);
        end else begin
          if(when_ReduceUnit_l100_12) begin
            _zz_when_ReduceUnit_l115_23 = _zz_when_ReduceUnit_l115_22;
          end else begin
            if(when_ReduceUnit_l103_12) begin
              _zz_when_ReduceUnit_l115_23 = (_zz_when_ReduceUnit_l115_22 - 5'h01);
            end else begin
              if(when_ReduceUnit_l106_12) begin
                _zz_when_ReduceUnit_l115_23 = (_zz_when_ReduceUnit_l115_22 - 5'h02);
              end
            end
          end
        end
      end
    end
  end

  always @(*) begin
    _zz_prefixVals_6_2 = 10'h0;
    if(!when_ReduceUnit_l90_12) begin
      if(when_ReduceUnit_l94_12) begin
        _zz_prefixVals_6_2 = _zz_when_ReduceUnit_l90_72[11 : 2];
      end else begin
        if(when_ReduceUnit_l97_12) begin
          _zz_prefixVals_6_2 = _zz_when_ReduceUnit_l90_72[10 : 1];
        end else begin
          if(when_ReduceUnit_l100_12) begin
            _zz_prefixVals_6_2 = _zz_when_ReduceUnit_l90_72[9 : 0];
          end else begin
            if(when_ReduceUnit_l103_12) begin
              _zz_prefixVals_6_2 = {_zz_when_ReduceUnit_l90_72[8 : 0],1'b0};
            end else begin
              if(when_ReduceUnit_l106_12) begin
                _zz_prefixVals_6_2 = {_zz_when_ReduceUnit_l90_72[7 : 0],2'b00};
              end
            end
          end
        end
      end
    end
  end

  assign when_ReduceUnit_l90_12 = (_zz_when_ReduceUnit_l90_72 == 13'h0);
  assign when_ReduceUnit_l94_12 = _zz_when_ReduceUnit_l90_72[12];
  assign when_ReduceUnit_l97_12 = _zz_when_ReduceUnit_l90_72[11];
  assign when_ReduceUnit_l100_12 = _zz_when_ReduceUnit_l90_72[10];
  assign when_ReduceUnit_l103_12 = _zz_when_ReduceUnit_l90_72[9];
  assign when_ReduceUnit_l106_12 = _zz_when_ReduceUnit_l90_72[8];
  assign when_ReduceUnit_l115_12 = (5'h1f <= _zz_when_ReduceUnit_l115_23);
  assign prefixVals_6 = (valid_6 ? _zz_prefixVals_6 : prefixVals_5);
  assign when_ReduceUnit_l47_13 = (prefixVals_6[14 : 0] == 15'h0);
  assign when_ReduceUnit_l49_13 = (sumElems_7[14 : 0] == 15'h0);
  always @(*) begin
    _zz_prefixVals_7 = prefixVals_6;
    if(when_ReduceUnit_l47_13) begin
      _zz_prefixVals_7 = sumElems_7;
    end else begin
      if(when_ReduceUnit_l49_13) begin
        _zz_prefixVals_7 = prefixVals_6;
      end else begin
        if(when_ReduceUnit_l90_13) begin
          _zz_prefixVals_7 = 16'h0;
        end else begin
          if(!when_ReduceUnit_l94_13) begin
            if(!when_ReduceUnit_l97_13) begin
              if(!when_ReduceUnit_l100_13) begin
                if(!when_ReduceUnit_l103_13) begin
                  if(!when_ReduceUnit_l106_13) begin
                    _zz_prefixVals_7 = 16'h0;
                  end
                end
              end
            end
          end
          if(when_ReduceUnit_l115_13) begin
            _zz_prefixVals_7 = {{_zz_prefixVals_7_1,5'h1f},10'h0};
          end else begin
            _zz_prefixVals_7 = {{_zz_prefixVals_7_1,_zz_when_ReduceUnit_l115_25},_zz_prefixVals_7_2};
          end
        end
      end
    end
  end

  assign _zz_when_ReduceUnit_l65_39 = prefixVals_6[14 : 10];
  assign _zz_when_ReduceUnit_l65_40 = sumElems_7[14 : 10];
  assign _zz_when_ReduceUnit_l90_73 = {1'b1,prefixVals_6[9 : 0]};
  assign _zz_when_ReduceUnit_l90_74 = {1'b1,sumElems_7[9 : 0]};
  assign _zz_when_ReduceUnit_l65_41 = ($signed(_zz__zz_when_ReduceUnit_l65_41) - $signed(_zz__zz_when_ReduceUnit_l65_41_2));
  assign when_ReduceUnit_l65_13 = ($signed(6'h0) <= $signed(_zz_when_ReduceUnit_l65_41));
  always @(*) begin
    if(when_ReduceUnit_l65_13) begin
      _zz_when_ReduceUnit_l90_75 = {1'd0, _zz_when_ReduceUnit_l90_73};
    end else begin
      _zz_when_ReduceUnit_l90_75 = {1'd0, _zz__zz_when_ReduceUnit_l90_75};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65_13) begin
      _zz_when_ReduceUnit_l90_76 = {1'd0, _zz__zz_when_ReduceUnit_l90_76};
    end else begin
      _zz_when_ReduceUnit_l90_76 = {1'd0, _zz_when_ReduceUnit_l90_74};
    end
  end

  always @(*) begin
    if(when_ReduceUnit_l65_13) begin
      _zz_when_ReduceUnit_l115_24 = _zz_when_ReduceUnit_l65_39;
    end else begin
      _zz_when_ReduceUnit_l115_24 = _zz_when_ReduceUnit_l65_40;
    end
  end

  assign _zz_when_ReduceUnit_l90_77 = ($signed(_zz__zz_when_ReduceUnit_l90_77) + $signed(_zz__zz_when_ReduceUnit_l90_77_5));
  assign _zz_prefixVals_7_1 = _zz_when_ReduceUnit_l90_77[12];
  assign _zz_when_ReduceUnit_l90_78 = (_zz_prefixVals_7_1 ? _zz__zz_when_ReduceUnit_l90_78 : _zz_when_ReduceUnit_l90_77);
  always @(*) begin
    _zz_when_ReduceUnit_l115_25 = _zz_when_ReduceUnit_l115_24;
    if(!when_ReduceUnit_l90_13) begin
      if(when_ReduceUnit_l94_13) begin
        _zz_when_ReduceUnit_l115_25 = (_zz_when_ReduceUnit_l115_24 + 5'h02);
      end else begin
        if(when_ReduceUnit_l97_13) begin
          _zz_when_ReduceUnit_l115_25 = (_zz_when_ReduceUnit_l115_24 + 5'h01);
        end else begin
          if(when_ReduceUnit_l100_13) begin
            _zz_when_ReduceUnit_l115_25 = _zz_when_ReduceUnit_l115_24;
          end else begin
            if(when_ReduceUnit_l103_13) begin
              _zz_when_ReduceUnit_l115_25 = (_zz_when_ReduceUnit_l115_24 - 5'h01);
            end else begin
              if(when_ReduceUnit_l106_13) begin
                _zz_when_ReduceUnit_l115_25 = (_zz_when_ReduceUnit_l115_24 - 5'h02);
              end
            end
          end
        end
      end
    end
  end

  always @(*) begin
    _zz_prefixVals_7_2 = 10'h0;
    if(!when_ReduceUnit_l90_13) begin
      if(when_ReduceUnit_l94_13) begin
        _zz_prefixVals_7_2 = _zz_when_ReduceUnit_l90_78[11 : 2];
      end else begin
        if(when_ReduceUnit_l97_13) begin
          _zz_prefixVals_7_2 = _zz_when_ReduceUnit_l90_78[10 : 1];
        end else begin
          if(when_ReduceUnit_l100_13) begin
            _zz_prefixVals_7_2 = _zz_when_ReduceUnit_l90_78[9 : 0];
          end else begin
            if(when_ReduceUnit_l103_13) begin
              _zz_prefixVals_7_2 = {_zz_when_ReduceUnit_l90_78[8 : 0],1'b0};
            end else begin
              if(when_ReduceUnit_l106_13) begin
                _zz_prefixVals_7_2 = {_zz_when_ReduceUnit_l90_78[7 : 0],2'b00};
              end
            end
          end
        end
      end
    end
  end

  assign when_ReduceUnit_l90_13 = (_zz_when_ReduceUnit_l90_78 == 13'h0);
  assign when_ReduceUnit_l94_13 = _zz_when_ReduceUnit_l90_78[12];
  assign when_ReduceUnit_l97_13 = _zz_when_ReduceUnit_l90_78[11];
  assign when_ReduceUnit_l100_13 = _zz_when_ReduceUnit_l90_78[10];
  assign when_ReduceUnit_l103_13 = _zz_when_ReduceUnit_l90_78[9];
  assign when_ReduceUnit_l106_13 = _zz_when_ReduceUnit_l90_78[8];
  assign when_ReduceUnit_l115_13 = (5'h1f <= _zz_when_ReduceUnit_l115_25);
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
