// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : MacArray
// Git hash  : 262401ba4d0b143e517336d5f8ffbd459711e8ec

`timescale 1ns/1ps

module MacArray (
  input  wire          io_start,
  input  wire [1:0]    io_mode,
  input  wire          io_accum,
  input  wire          io_output_mode,
  input  wire [255:0]  io_weights,
  input  wire [127:0]  io_activations,
  input  wire [127:0]  io_scale_data,
  input  wire          io_scale_load,
  output wire          io_done,
  output wire          io_busy,
  output wire [255:0]  io_result_raw,
  output wire [127:0]  io_result_fp16,
  input  wire          clk,
  input  wire          reset
);

  wire       [3:0]    _zz__zz_dot_int_0;
  wire       [3:0]    _zz__zz_dot_int_0_1;
  wire       [3:0]    _zz__zz_dot_int_0_2;
  wire       [3:0]    _zz__zz_dot_int_0_3;
  wire       [3:0]    _zz__zz_dot_int_0_4;
  wire       [3:0]    _zz__zz_dot_int_0_5;
  wire       [3:0]    _zz__zz_dot_int_0_6;
  wire       [3:0]    _zz__zz_dot_int_0_7;
  wire       [31:0]   _zz_dot_int_0_8;
  wire       [31:0]   _zz_dot_int_0_9;
  wire       [31:0]   _zz_dot_int_0_10;
  wire       [31:0]   _zz_dot_int_0_11;
  wire       [63:0]   _zz_dot_int_0_12;
  wire       [31:0]   _zz_dot_int_0_13;
  wire       [7:0]    _zz_dot_int_0_14;
  wire       [31:0]   _zz_dot_int_0_15;
  wire       [63:0]   _zz_dot_int_0_16;
  wire       [31:0]   _zz_dot_int_0_17;
  wire       [3:0]    _zz_dot_int_0_18;
  wire       [31:0]   _zz_dot_int_0_19;
  wire       [31:0]   _zz_dot_int_0_20;
  wire       [63:0]   _zz_dot_int_0_21;
  wire       [31:0]   _zz_dot_int_0_22;
  wire       [7:0]    _zz_dot_int_0_23;
  wire       [31:0]   _zz_dot_int_0_24;
  wire       [63:0]   _zz_dot_int_0_25;
  wire       [31:0]   _zz_dot_int_0_26;
  wire       [3:0]    _zz_dot_int_0_27;
  wire       [31:0]   _zz_dot_int_0_28;
  wire       [31:0]   _zz_dot_int_0_29;
  wire       [31:0]   _zz_dot_int_0_30;
  wire       [63:0]   _zz_dot_int_0_31;
  wire       [31:0]   _zz_dot_int_0_32;
  wire       [7:0]    _zz_dot_int_0_33;
  wire       [31:0]   _zz_dot_int_0_34;
  wire       [63:0]   _zz_dot_int_0_35;
  wire       [31:0]   _zz_dot_int_0_36;
  wire       [3:0]    _zz_dot_int_0_37;
  wire       [31:0]   _zz_dot_int_0_38;
  wire       [31:0]   _zz_dot_int_0_39;
  wire       [63:0]   _zz_dot_int_0_40;
  wire       [31:0]   _zz_dot_int_0_41;
  wire       [7:0]    _zz_dot_int_0_42;
  wire       [31:0]   _zz_dot_int_0_43;
  wire       [63:0]   _zz_dot_int_0_44;
  wire       [31:0]   _zz_dot_int_0_45;
  wire       [3:0]    _zz_dot_int_0_46;
  wire       [31:0]   _zz_dot_int_0_47;
  wire       [31:0]   _zz_dot_int_0_48;
  wire       [31:0]   _zz_dot_int_0_49;
  wire       [31:0]   _zz_dot_int_0_50;
  wire       [63:0]   _zz_dot_int_0_51;
  wire       [31:0]   _zz_dot_int_0_52;
  wire       [7:0]    _zz_dot_int_0_53;
  wire       [31:0]   _zz_dot_int_0_54;
  wire       [63:0]   _zz_dot_int_0_55;
  wire       [31:0]   _zz_dot_int_0_56;
  wire       [3:0]    _zz_dot_int_0_57;
  wire       [31:0]   _zz_dot_int_0_58;
  wire       [31:0]   _zz_dot_int_0_59;
  wire       [63:0]   _zz_dot_int_0_60;
  wire       [31:0]   _zz_dot_int_0_61;
  wire       [7:0]    _zz_dot_int_0_62;
  wire       [31:0]   _zz_dot_int_0_63;
  wire       [63:0]   _zz_dot_int_0_64;
  wire       [31:0]   _zz_dot_int_0_65;
  wire       [3:0]    _zz_dot_int_0_66;
  wire       [31:0]   _zz_dot_int_0_67;
  wire       [31:0]   _zz_dot_int_0_68;
  wire       [31:0]   _zz_dot_int_0_69;
  wire       [63:0]   _zz_dot_int_0_70;
  wire       [31:0]   _zz_dot_int_0_71;
  wire       [7:0]    _zz_dot_int_0_72;
  wire       [31:0]   _zz_dot_int_0_73;
  wire       [63:0]   _zz_dot_int_0_74;
  wire       [31:0]   _zz_dot_int_0_75;
  wire       [3:0]    _zz_dot_int_0_76;
  wire       [31:0]   _zz_dot_int_0_77;
  wire       [31:0]   _zz_dot_int_0_78;
  wire       [63:0]   _zz_dot_int_0_79;
  wire       [31:0]   _zz_dot_int_0_80;
  wire       [7:0]    _zz_dot_int_0_81;
  wire       [31:0]   _zz_dot_int_0_82;
  wire       [63:0]   _zz_dot_int_0_83;
  wire       [31:0]   _zz_dot_int_0_84;
  wire       [3:0]    _zz_dot_int_0_85;
  wire       [3:0]    _zz__zz_dot_int_1;
  wire       [3:0]    _zz__zz_dot_int_1_1;
  wire       [3:0]    _zz__zz_dot_int_1_2;
  wire       [3:0]    _zz__zz_dot_int_1_3;
  wire       [3:0]    _zz__zz_dot_int_1_4;
  wire       [3:0]    _zz__zz_dot_int_1_5;
  wire       [3:0]    _zz__zz_dot_int_1_6;
  wire       [3:0]    _zz__zz_dot_int_1_7;
  wire       [31:0]   _zz_dot_int_1_8;
  wire       [31:0]   _zz_dot_int_1_9;
  wire       [31:0]   _zz_dot_int_1_10;
  wire       [31:0]   _zz_dot_int_1_11;
  wire       [63:0]   _zz_dot_int_1_12;
  wire       [31:0]   _zz_dot_int_1_13;
  wire       [7:0]    _zz_dot_int_1_14;
  wire       [31:0]   _zz_dot_int_1_15;
  wire       [63:0]   _zz_dot_int_1_16;
  wire       [31:0]   _zz_dot_int_1_17;
  wire       [3:0]    _zz_dot_int_1_18;
  wire       [31:0]   _zz_dot_int_1_19;
  wire       [31:0]   _zz_dot_int_1_20;
  wire       [63:0]   _zz_dot_int_1_21;
  wire       [31:0]   _zz_dot_int_1_22;
  wire       [7:0]    _zz_dot_int_1_23;
  wire       [31:0]   _zz_dot_int_1_24;
  wire       [63:0]   _zz_dot_int_1_25;
  wire       [31:0]   _zz_dot_int_1_26;
  wire       [3:0]    _zz_dot_int_1_27;
  wire       [31:0]   _zz_dot_int_1_28;
  wire       [31:0]   _zz_dot_int_1_29;
  wire       [31:0]   _zz_dot_int_1_30;
  wire       [63:0]   _zz_dot_int_1_31;
  wire       [31:0]   _zz_dot_int_1_32;
  wire       [7:0]    _zz_dot_int_1_33;
  wire       [31:0]   _zz_dot_int_1_34;
  wire       [63:0]   _zz_dot_int_1_35;
  wire       [31:0]   _zz_dot_int_1_36;
  wire       [3:0]    _zz_dot_int_1_37;
  wire       [31:0]   _zz_dot_int_1_38;
  wire       [31:0]   _zz_dot_int_1_39;
  wire       [63:0]   _zz_dot_int_1_40;
  wire       [31:0]   _zz_dot_int_1_41;
  wire       [7:0]    _zz_dot_int_1_42;
  wire       [31:0]   _zz_dot_int_1_43;
  wire       [63:0]   _zz_dot_int_1_44;
  wire       [31:0]   _zz_dot_int_1_45;
  wire       [3:0]    _zz_dot_int_1_46;
  wire       [31:0]   _zz_dot_int_1_47;
  wire       [31:0]   _zz_dot_int_1_48;
  wire       [31:0]   _zz_dot_int_1_49;
  wire       [31:0]   _zz_dot_int_1_50;
  wire       [63:0]   _zz_dot_int_1_51;
  wire       [31:0]   _zz_dot_int_1_52;
  wire       [7:0]    _zz_dot_int_1_53;
  wire       [31:0]   _zz_dot_int_1_54;
  wire       [63:0]   _zz_dot_int_1_55;
  wire       [31:0]   _zz_dot_int_1_56;
  wire       [3:0]    _zz_dot_int_1_57;
  wire       [31:0]   _zz_dot_int_1_58;
  wire       [31:0]   _zz_dot_int_1_59;
  wire       [63:0]   _zz_dot_int_1_60;
  wire       [31:0]   _zz_dot_int_1_61;
  wire       [7:0]    _zz_dot_int_1_62;
  wire       [31:0]   _zz_dot_int_1_63;
  wire       [63:0]   _zz_dot_int_1_64;
  wire       [31:0]   _zz_dot_int_1_65;
  wire       [3:0]    _zz_dot_int_1_66;
  wire       [31:0]   _zz_dot_int_1_67;
  wire       [31:0]   _zz_dot_int_1_68;
  wire       [31:0]   _zz_dot_int_1_69;
  wire       [63:0]   _zz_dot_int_1_70;
  wire       [31:0]   _zz_dot_int_1_71;
  wire       [7:0]    _zz_dot_int_1_72;
  wire       [31:0]   _zz_dot_int_1_73;
  wire       [63:0]   _zz_dot_int_1_74;
  wire       [31:0]   _zz_dot_int_1_75;
  wire       [3:0]    _zz_dot_int_1_76;
  wire       [31:0]   _zz_dot_int_1_77;
  wire       [31:0]   _zz_dot_int_1_78;
  wire       [63:0]   _zz_dot_int_1_79;
  wire       [31:0]   _zz_dot_int_1_80;
  wire       [7:0]    _zz_dot_int_1_81;
  wire       [31:0]   _zz_dot_int_1_82;
  wire       [63:0]   _zz_dot_int_1_83;
  wire       [31:0]   _zz_dot_int_1_84;
  wire       [3:0]    _zz_dot_int_1_85;
  wire       [3:0]    _zz__zz_dot_int_2;
  wire       [3:0]    _zz__zz_dot_int_2_1;
  wire       [3:0]    _zz__zz_dot_int_2_2;
  wire       [3:0]    _zz__zz_dot_int_2_3;
  wire       [3:0]    _zz__zz_dot_int_2_4;
  wire       [3:0]    _zz__zz_dot_int_2_5;
  wire       [3:0]    _zz__zz_dot_int_2_6;
  wire       [3:0]    _zz__zz_dot_int_2_7;
  wire       [31:0]   _zz_dot_int_2_8;
  wire       [31:0]   _zz_dot_int_2_9;
  wire       [31:0]   _zz_dot_int_2_10;
  wire       [31:0]   _zz_dot_int_2_11;
  wire       [63:0]   _zz_dot_int_2_12;
  wire       [31:0]   _zz_dot_int_2_13;
  wire       [7:0]    _zz_dot_int_2_14;
  wire       [31:0]   _zz_dot_int_2_15;
  wire       [63:0]   _zz_dot_int_2_16;
  wire       [31:0]   _zz_dot_int_2_17;
  wire       [3:0]    _zz_dot_int_2_18;
  wire       [31:0]   _zz_dot_int_2_19;
  wire       [31:0]   _zz_dot_int_2_20;
  wire       [63:0]   _zz_dot_int_2_21;
  wire       [31:0]   _zz_dot_int_2_22;
  wire       [7:0]    _zz_dot_int_2_23;
  wire       [31:0]   _zz_dot_int_2_24;
  wire       [63:0]   _zz_dot_int_2_25;
  wire       [31:0]   _zz_dot_int_2_26;
  wire       [3:0]    _zz_dot_int_2_27;
  wire       [31:0]   _zz_dot_int_2_28;
  wire       [31:0]   _zz_dot_int_2_29;
  wire       [31:0]   _zz_dot_int_2_30;
  wire       [63:0]   _zz_dot_int_2_31;
  wire       [31:0]   _zz_dot_int_2_32;
  wire       [7:0]    _zz_dot_int_2_33;
  wire       [31:0]   _zz_dot_int_2_34;
  wire       [63:0]   _zz_dot_int_2_35;
  wire       [31:0]   _zz_dot_int_2_36;
  wire       [3:0]    _zz_dot_int_2_37;
  wire       [31:0]   _zz_dot_int_2_38;
  wire       [31:0]   _zz_dot_int_2_39;
  wire       [63:0]   _zz_dot_int_2_40;
  wire       [31:0]   _zz_dot_int_2_41;
  wire       [7:0]    _zz_dot_int_2_42;
  wire       [31:0]   _zz_dot_int_2_43;
  wire       [63:0]   _zz_dot_int_2_44;
  wire       [31:0]   _zz_dot_int_2_45;
  wire       [3:0]    _zz_dot_int_2_46;
  wire       [31:0]   _zz_dot_int_2_47;
  wire       [31:0]   _zz_dot_int_2_48;
  wire       [31:0]   _zz_dot_int_2_49;
  wire       [31:0]   _zz_dot_int_2_50;
  wire       [63:0]   _zz_dot_int_2_51;
  wire       [31:0]   _zz_dot_int_2_52;
  wire       [7:0]    _zz_dot_int_2_53;
  wire       [31:0]   _zz_dot_int_2_54;
  wire       [63:0]   _zz_dot_int_2_55;
  wire       [31:0]   _zz_dot_int_2_56;
  wire       [3:0]    _zz_dot_int_2_57;
  wire       [31:0]   _zz_dot_int_2_58;
  wire       [31:0]   _zz_dot_int_2_59;
  wire       [63:0]   _zz_dot_int_2_60;
  wire       [31:0]   _zz_dot_int_2_61;
  wire       [7:0]    _zz_dot_int_2_62;
  wire       [31:0]   _zz_dot_int_2_63;
  wire       [63:0]   _zz_dot_int_2_64;
  wire       [31:0]   _zz_dot_int_2_65;
  wire       [3:0]    _zz_dot_int_2_66;
  wire       [31:0]   _zz_dot_int_2_67;
  wire       [31:0]   _zz_dot_int_2_68;
  wire       [31:0]   _zz_dot_int_2_69;
  wire       [63:0]   _zz_dot_int_2_70;
  wire       [31:0]   _zz_dot_int_2_71;
  wire       [7:0]    _zz_dot_int_2_72;
  wire       [31:0]   _zz_dot_int_2_73;
  wire       [63:0]   _zz_dot_int_2_74;
  wire       [31:0]   _zz_dot_int_2_75;
  wire       [3:0]    _zz_dot_int_2_76;
  wire       [31:0]   _zz_dot_int_2_77;
  wire       [31:0]   _zz_dot_int_2_78;
  wire       [63:0]   _zz_dot_int_2_79;
  wire       [31:0]   _zz_dot_int_2_80;
  wire       [7:0]    _zz_dot_int_2_81;
  wire       [31:0]   _zz_dot_int_2_82;
  wire       [63:0]   _zz_dot_int_2_83;
  wire       [31:0]   _zz_dot_int_2_84;
  wire       [3:0]    _zz_dot_int_2_85;
  wire       [3:0]    _zz__zz_dot_int_3;
  wire       [3:0]    _zz__zz_dot_int_3_1;
  wire       [3:0]    _zz__zz_dot_int_3_2;
  wire       [3:0]    _zz__zz_dot_int_3_3;
  wire       [3:0]    _zz__zz_dot_int_3_4;
  wire       [3:0]    _zz__zz_dot_int_3_5;
  wire       [3:0]    _zz__zz_dot_int_3_6;
  wire       [3:0]    _zz__zz_dot_int_3_7;
  wire       [31:0]   _zz_dot_int_3_8;
  wire       [31:0]   _zz_dot_int_3_9;
  wire       [31:0]   _zz_dot_int_3_10;
  wire       [31:0]   _zz_dot_int_3_11;
  wire       [63:0]   _zz_dot_int_3_12;
  wire       [31:0]   _zz_dot_int_3_13;
  wire       [7:0]    _zz_dot_int_3_14;
  wire       [31:0]   _zz_dot_int_3_15;
  wire       [63:0]   _zz_dot_int_3_16;
  wire       [31:0]   _zz_dot_int_3_17;
  wire       [3:0]    _zz_dot_int_3_18;
  wire       [31:0]   _zz_dot_int_3_19;
  wire       [31:0]   _zz_dot_int_3_20;
  wire       [63:0]   _zz_dot_int_3_21;
  wire       [31:0]   _zz_dot_int_3_22;
  wire       [7:0]    _zz_dot_int_3_23;
  wire       [31:0]   _zz_dot_int_3_24;
  wire       [63:0]   _zz_dot_int_3_25;
  wire       [31:0]   _zz_dot_int_3_26;
  wire       [3:0]    _zz_dot_int_3_27;
  wire       [31:0]   _zz_dot_int_3_28;
  wire       [31:0]   _zz_dot_int_3_29;
  wire       [31:0]   _zz_dot_int_3_30;
  wire       [63:0]   _zz_dot_int_3_31;
  wire       [31:0]   _zz_dot_int_3_32;
  wire       [7:0]    _zz_dot_int_3_33;
  wire       [31:0]   _zz_dot_int_3_34;
  wire       [63:0]   _zz_dot_int_3_35;
  wire       [31:0]   _zz_dot_int_3_36;
  wire       [3:0]    _zz_dot_int_3_37;
  wire       [31:0]   _zz_dot_int_3_38;
  wire       [31:0]   _zz_dot_int_3_39;
  wire       [63:0]   _zz_dot_int_3_40;
  wire       [31:0]   _zz_dot_int_3_41;
  wire       [7:0]    _zz_dot_int_3_42;
  wire       [31:0]   _zz_dot_int_3_43;
  wire       [63:0]   _zz_dot_int_3_44;
  wire       [31:0]   _zz_dot_int_3_45;
  wire       [3:0]    _zz_dot_int_3_46;
  wire       [31:0]   _zz_dot_int_3_47;
  wire       [31:0]   _zz_dot_int_3_48;
  wire       [31:0]   _zz_dot_int_3_49;
  wire       [31:0]   _zz_dot_int_3_50;
  wire       [63:0]   _zz_dot_int_3_51;
  wire       [31:0]   _zz_dot_int_3_52;
  wire       [7:0]    _zz_dot_int_3_53;
  wire       [31:0]   _zz_dot_int_3_54;
  wire       [63:0]   _zz_dot_int_3_55;
  wire       [31:0]   _zz_dot_int_3_56;
  wire       [3:0]    _zz_dot_int_3_57;
  wire       [31:0]   _zz_dot_int_3_58;
  wire       [31:0]   _zz_dot_int_3_59;
  wire       [63:0]   _zz_dot_int_3_60;
  wire       [31:0]   _zz_dot_int_3_61;
  wire       [7:0]    _zz_dot_int_3_62;
  wire       [31:0]   _zz_dot_int_3_63;
  wire       [63:0]   _zz_dot_int_3_64;
  wire       [31:0]   _zz_dot_int_3_65;
  wire       [3:0]    _zz_dot_int_3_66;
  wire       [31:0]   _zz_dot_int_3_67;
  wire       [31:0]   _zz_dot_int_3_68;
  wire       [31:0]   _zz_dot_int_3_69;
  wire       [63:0]   _zz_dot_int_3_70;
  wire       [31:0]   _zz_dot_int_3_71;
  wire       [7:0]    _zz_dot_int_3_72;
  wire       [31:0]   _zz_dot_int_3_73;
  wire       [63:0]   _zz_dot_int_3_74;
  wire       [31:0]   _zz_dot_int_3_75;
  wire       [3:0]    _zz_dot_int_3_76;
  wire       [31:0]   _zz_dot_int_3_77;
  wire       [31:0]   _zz_dot_int_3_78;
  wire       [63:0]   _zz_dot_int_3_79;
  wire       [31:0]   _zz_dot_int_3_80;
  wire       [7:0]    _zz_dot_int_3_81;
  wire       [31:0]   _zz_dot_int_3_82;
  wire       [63:0]   _zz_dot_int_3_83;
  wire       [31:0]   _zz_dot_int_3_84;
  wire       [3:0]    _zz_dot_int_3_85;
  wire       [3:0]    _zz__zz_dot_int_4;
  wire       [3:0]    _zz__zz_dot_int_4_1;
  wire       [3:0]    _zz__zz_dot_int_4_2;
  wire       [3:0]    _zz__zz_dot_int_4_3;
  wire       [3:0]    _zz__zz_dot_int_4_4;
  wire       [3:0]    _zz__zz_dot_int_4_5;
  wire       [3:0]    _zz__zz_dot_int_4_6;
  wire       [3:0]    _zz__zz_dot_int_4_7;
  wire       [31:0]   _zz_dot_int_4_8;
  wire       [31:0]   _zz_dot_int_4_9;
  wire       [31:0]   _zz_dot_int_4_10;
  wire       [31:0]   _zz_dot_int_4_11;
  wire       [63:0]   _zz_dot_int_4_12;
  wire       [31:0]   _zz_dot_int_4_13;
  wire       [7:0]    _zz_dot_int_4_14;
  wire       [31:0]   _zz_dot_int_4_15;
  wire       [63:0]   _zz_dot_int_4_16;
  wire       [31:0]   _zz_dot_int_4_17;
  wire       [3:0]    _zz_dot_int_4_18;
  wire       [31:0]   _zz_dot_int_4_19;
  wire       [31:0]   _zz_dot_int_4_20;
  wire       [63:0]   _zz_dot_int_4_21;
  wire       [31:0]   _zz_dot_int_4_22;
  wire       [7:0]    _zz_dot_int_4_23;
  wire       [31:0]   _zz_dot_int_4_24;
  wire       [63:0]   _zz_dot_int_4_25;
  wire       [31:0]   _zz_dot_int_4_26;
  wire       [3:0]    _zz_dot_int_4_27;
  wire       [31:0]   _zz_dot_int_4_28;
  wire       [31:0]   _zz_dot_int_4_29;
  wire       [31:0]   _zz_dot_int_4_30;
  wire       [63:0]   _zz_dot_int_4_31;
  wire       [31:0]   _zz_dot_int_4_32;
  wire       [7:0]    _zz_dot_int_4_33;
  wire       [31:0]   _zz_dot_int_4_34;
  wire       [63:0]   _zz_dot_int_4_35;
  wire       [31:0]   _zz_dot_int_4_36;
  wire       [3:0]    _zz_dot_int_4_37;
  wire       [31:0]   _zz_dot_int_4_38;
  wire       [31:0]   _zz_dot_int_4_39;
  wire       [63:0]   _zz_dot_int_4_40;
  wire       [31:0]   _zz_dot_int_4_41;
  wire       [7:0]    _zz_dot_int_4_42;
  wire       [31:0]   _zz_dot_int_4_43;
  wire       [63:0]   _zz_dot_int_4_44;
  wire       [31:0]   _zz_dot_int_4_45;
  wire       [3:0]    _zz_dot_int_4_46;
  wire       [31:0]   _zz_dot_int_4_47;
  wire       [31:0]   _zz_dot_int_4_48;
  wire       [31:0]   _zz_dot_int_4_49;
  wire       [31:0]   _zz_dot_int_4_50;
  wire       [63:0]   _zz_dot_int_4_51;
  wire       [31:0]   _zz_dot_int_4_52;
  wire       [7:0]    _zz_dot_int_4_53;
  wire       [31:0]   _zz_dot_int_4_54;
  wire       [63:0]   _zz_dot_int_4_55;
  wire       [31:0]   _zz_dot_int_4_56;
  wire       [3:0]    _zz_dot_int_4_57;
  wire       [31:0]   _zz_dot_int_4_58;
  wire       [31:0]   _zz_dot_int_4_59;
  wire       [63:0]   _zz_dot_int_4_60;
  wire       [31:0]   _zz_dot_int_4_61;
  wire       [7:0]    _zz_dot_int_4_62;
  wire       [31:0]   _zz_dot_int_4_63;
  wire       [63:0]   _zz_dot_int_4_64;
  wire       [31:0]   _zz_dot_int_4_65;
  wire       [3:0]    _zz_dot_int_4_66;
  wire       [31:0]   _zz_dot_int_4_67;
  wire       [31:0]   _zz_dot_int_4_68;
  wire       [31:0]   _zz_dot_int_4_69;
  wire       [63:0]   _zz_dot_int_4_70;
  wire       [31:0]   _zz_dot_int_4_71;
  wire       [7:0]    _zz_dot_int_4_72;
  wire       [31:0]   _zz_dot_int_4_73;
  wire       [63:0]   _zz_dot_int_4_74;
  wire       [31:0]   _zz_dot_int_4_75;
  wire       [3:0]    _zz_dot_int_4_76;
  wire       [31:0]   _zz_dot_int_4_77;
  wire       [31:0]   _zz_dot_int_4_78;
  wire       [63:0]   _zz_dot_int_4_79;
  wire       [31:0]   _zz_dot_int_4_80;
  wire       [7:0]    _zz_dot_int_4_81;
  wire       [31:0]   _zz_dot_int_4_82;
  wire       [63:0]   _zz_dot_int_4_83;
  wire       [31:0]   _zz_dot_int_4_84;
  wire       [3:0]    _zz_dot_int_4_85;
  wire       [3:0]    _zz__zz_dot_int_5;
  wire       [3:0]    _zz__zz_dot_int_5_1;
  wire       [3:0]    _zz__zz_dot_int_5_2;
  wire       [3:0]    _zz__zz_dot_int_5_3;
  wire       [3:0]    _zz__zz_dot_int_5_4;
  wire       [3:0]    _zz__zz_dot_int_5_5;
  wire       [3:0]    _zz__zz_dot_int_5_6;
  wire       [3:0]    _zz__zz_dot_int_5_7;
  wire       [31:0]   _zz_dot_int_5_8;
  wire       [31:0]   _zz_dot_int_5_9;
  wire       [31:0]   _zz_dot_int_5_10;
  wire       [31:0]   _zz_dot_int_5_11;
  wire       [63:0]   _zz_dot_int_5_12;
  wire       [31:0]   _zz_dot_int_5_13;
  wire       [7:0]    _zz_dot_int_5_14;
  wire       [31:0]   _zz_dot_int_5_15;
  wire       [63:0]   _zz_dot_int_5_16;
  wire       [31:0]   _zz_dot_int_5_17;
  wire       [3:0]    _zz_dot_int_5_18;
  wire       [31:0]   _zz_dot_int_5_19;
  wire       [31:0]   _zz_dot_int_5_20;
  wire       [63:0]   _zz_dot_int_5_21;
  wire       [31:0]   _zz_dot_int_5_22;
  wire       [7:0]    _zz_dot_int_5_23;
  wire       [31:0]   _zz_dot_int_5_24;
  wire       [63:0]   _zz_dot_int_5_25;
  wire       [31:0]   _zz_dot_int_5_26;
  wire       [3:0]    _zz_dot_int_5_27;
  wire       [31:0]   _zz_dot_int_5_28;
  wire       [31:0]   _zz_dot_int_5_29;
  wire       [31:0]   _zz_dot_int_5_30;
  wire       [63:0]   _zz_dot_int_5_31;
  wire       [31:0]   _zz_dot_int_5_32;
  wire       [7:0]    _zz_dot_int_5_33;
  wire       [31:0]   _zz_dot_int_5_34;
  wire       [63:0]   _zz_dot_int_5_35;
  wire       [31:0]   _zz_dot_int_5_36;
  wire       [3:0]    _zz_dot_int_5_37;
  wire       [31:0]   _zz_dot_int_5_38;
  wire       [31:0]   _zz_dot_int_5_39;
  wire       [63:0]   _zz_dot_int_5_40;
  wire       [31:0]   _zz_dot_int_5_41;
  wire       [7:0]    _zz_dot_int_5_42;
  wire       [31:0]   _zz_dot_int_5_43;
  wire       [63:0]   _zz_dot_int_5_44;
  wire       [31:0]   _zz_dot_int_5_45;
  wire       [3:0]    _zz_dot_int_5_46;
  wire       [31:0]   _zz_dot_int_5_47;
  wire       [31:0]   _zz_dot_int_5_48;
  wire       [31:0]   _zz_dot_int_5_49;
  wire       [31:0]   _zz_dot_int_5_50;
  wire       [63:0]   _zz_dot_int_5_51;
  wire       [31:0]   _zz_dot_int_5_52;
  wire       [7:0]    _zz_dot_int_5_53;
  wire       [31:0]   _zz_dot_int_5_54;
  wire       [63:0]   _zz_dot_int_5_55;
  wire       [31:0]   _zz_dot_int_5_56;
  wire       [3:0]    _zz_dot_int_5_57;
  wire       [31:0]   _zz_dot_int_5_58;
  wire       [31:0]   _zz_dot_int_5_59;
  wire       [63:0]   _zz_dot_int_5_60;
  wire       [31:0]   _zz_dot_int_5_61;
  wire       [7:0]    _zz_dot_int_5_62;
  wire       [31:0]   _zz_dot_int_5_63;
  wire       [63:0]   _zz_dot_int_5_64;
  wire       [31:0]   _zz_dot_int_5_65;
  wire       [3:0]    _zz_dot_int_5_66;
  wire       [31:0]   _zz_dot_int_5_67;
  wire       [31:0]   _zz_dot_int_5_68;
  wire       [31:0]   _zz_dot_int_5_69;
  wire       [63:0]   _zz_dot_int_5_70;
  wire       [31:0]   _zz_dot_int_5_71;
  wire       [7:0]    _zz_dot_int_5_72;
  wire       [31:0]   _zz_dot_int_5_73;
  wire       [63:0]   _zz_dot_int_5_74;
  wire       [31:0]   _zz_dot_int_5_75;
  wire       [3:0]    _zz_dot_int_5_76;
  wire       [31:0]   _zz_dot_int_5_77;
  wire       [31:0]   _zz_dot_int_5_78;
  wire       [63:0]   _zz_dot_int_5_79;
  wire       [31:0]   _zz_dot_int_5_80;
  wire       [7:0]    _zz_dot_int_5_81;
  wire       [31:0]   _zz_dot_int_5_82;
  wire       [63:0]   _zz_dot_int_5_83;
  wire       [31:0]   _zz_dot_int_5_84;
  wire       [3:0]    _zz_dot_int_5_85;
  wire       [3:0]    _zz__zz_dot_int_6;
  wire       [3:0]    _zz__zz_dot_int_6_1;
  wire       [3:0]    _zz__zz_dot_int_6_2;
  wire       [3:0]    _zz__zz_dot_int_6_3;
  wire       [3:0]    _zz__zz_dot_int_6_4;
  wire       [3:0]    _zz__zz_dot_int_6_5;
  wire       [3:0]    _zz__zz_dot_int_6_6;
  wire       [3:0]    _zz__zz_dot_int_6_7;
  wire       [31:0]   _zz_dot_int_6_8;
  wire       [31:0]   _zz_dot_int_6_9;
  wire       [31:0]   _zz_dot_int_6_10;
  wire       [31:0]   _zz_dot_int_6_11;
  wire       [63:0]   _zz_dot_int_6_12;
  wire       [31:0]   _zz_dot_int_6_13;
  wire       [7:0]    _zz_dot_int_6_14;
  wire       [31:0]   _zz_dot_int_6_15;
  wire       [63:0]   _zz_dot_int_6_16;
  wire       [31:0]   _zz_dot_int_6_17;
  wire       [3:0]    _zz_dot_int_6_18;
  wire       [31:0]   _zz_dot_int_6_19;
  wire       [31:0]   _zz_dot_int_6_20;
  wire       [63:0]   _zz_dot_int_6_21;
  wire       [31:0]   _zz_dot_int_6_22;
  wire       [7:0]    _zz_dot_int_6_23;
  wire       [31:0]   _zz_dot_int_6_24;
  wire       [63:0]   _zz_dot_int_6_25;
  wire       [31:0]   _zz_dot_int_6_26;
  wire       [3:0]    _zz_dot_int_6_27;
  wire       [31:0]   _zz_dot_int_6_28;
  wire       [31:0]   _zz_dot_int_6_29;
  wire       [31:0]   _zz_dot_int_6_30;
  wire       [63:0]   _zz_dot_int_6_31;
  wire       [31:0]   _zz_dot_int_6_32;
  wire       [7:0]    _zz_dot_int_6_33;
  wire       [31:0]   _zz_dot_int_6_34;
  wire       [63:0]   _zz_dot_int_6_35;
  wire       [31:0]   _zz_dot_int_6_36;
  wire       [3:0]    _zz_dot_int_6_37;
  wire       [31:0]   _zz_dot_int_6_38;
  wire       [31:0]   _zz_dot_int_6_39;
  wire       [63:0]   _zz_dot_int_6_40;
  wire       [31:0]   _zz_dot_int_6_41;
  wire       [7:0]    _zz_dot_int_6_42;
  wire       [31:0]   _zz_dot_int_6_43;
  wire       [63:0]   _zz_dot_int_6_44;
  wire       [31:0]   _zz_dot_int_6_45;
  wire       [3:0]    _zz_dot_int_6_46;
  wire       [31:0]   _zz_dot_int_6_47;
  wire       [31:0]   _zz_dot_int_6_48;
  wire       [31:0]   _zz_dot_int_6_49;
  wire       [31:0]   _zz_dot_int_6_50;
  wire       [63:0]   _zz_dot_int_6_51;
  wire       [31:0]   _zz_dot_int_6_52;
  wire       [7:0]    _zz_dot_int_6_53;
  wire       [31:0]   _zz_dot_int_6_54;
  wire       [63:0]   _zz_dot_int_6_55;
  wire       [31:0]   _zz_dot_int_6_56;
  wire       [3:0]    _zz_dot_int_6_57;
  wire       [31:0]   _zz_dot_int_6_58;
  wire       [31:0]   _zz_dot_int_6_59;
  wire       [63:0]   _zz_dot_int_6_60;
  wire       [31:0]   _zz_dot_int_6_61;
  wire       [7:0]    _zz_dot_int_6_62;
  wire       [31:0]   _zz_dot_int_6_63;
  wire       [63:0]   _zz_dot_int_6_64;
  wire       [31:0]   _zz_dot_int_6_65;
  wire       [3:0]    _zz_dot_int_6_66;
  wire       [31:0]   _zz_dot_int_6_67;
  wire       [31:0]   _zz_dot_int_6_68;
  wire       [31:0]   _zz_dot_int_6_69;
  wire       [63:0]   _zz_dot_int_6_70;
  wire       [31:0]   _zz_dot_int_6_71;
  wire       [7:0]    _zz_dot_int_6_72;
  wire       [31:0]   _zz_dot_int_6_73;
  wire       [63:0]   _zz_dot_int_6_74;
  wire       [31:0]   _zz_dot_int_6_75;
  wire       [3:0]    _zz_dot_int_6_76;
  wire       [31:0]   _zz_dot_int_6_77;
  wire       [31:0]   _zz_dot_int_6_78;
  wire       [63:0]   _zz_dot_int_6_79;
  wire       [31:0]   _zz_dot_int_6_80;
  wire       [7:0]    _zz_dot_int_6_81;
  wire       [31:0]   _zz_dot_int_6_82;
  wire       [63:0]   _zz_dot_int_6_83;
  wire       [31:0]   _zz_dot_int_6_84;
  wire       [3:0]    _zz_dot_int_6_85;
  wire       [3:0]    _zz__zz_dot_int_7;
  wire       [3:0]    _zz__zz_dot_int_7_1;
  wire       [3:0]    _zz__zz_dot_int_7_2;
  wire       [3:0]    _zz__zz_dot_int_7_3;
  wire       [3:0]    _zz__zz_dot_int_7_4;
  wire       [3:0]    _zz__zz_dot_int_7_5;
  wire       [3:0]    _zz__zz_dot_int_7_6;
  wire       [3:0]    _zz__zz_dot_int_7_7;
  wire       [31:0]   _zz_dot_int_7_8;
  wire       [31:0]   _zz_dot_int_7_9;
  wire       [31:0]   _zz_dot_int_7_10;
  wire       [31:0]   _zz_dot_int_7_11;
  wire       [63:0]   _zz_dot_int_7_12;
  wire       [31:0]   _zz_dot_int_7_13;
  wire       [7:0]    _zz_dot_int_7_14;
  wire       [31:0]   _zz_dot_int_7_15;
  wire       [63:0]   _zz_dot_int_7_16;
  wire       [31:0]   _zz_dot_int_7_17;
  wire       [3:0]    _zz_dot_int_7_18;
  wire       [31:0]   _zz_dot_int_7_19;
  wire       [31:0]   _zz_dot_int_7_20;
  wire       [63:0]   _zz_dot_int_7_21;
  wire       [31:0]   _zz_dot_int_7_22;
  wire       [7:0]    _zz_dot_int_7_23;
  wire       [31:0]   _zz_dot_int_7_24;
  wire       [63:0]   _zz_dot_int_7_25;
  wire       [31:0]   _zz_dot_int_7_26;
  wire       [3:0]    _zz_dot_int_7_27;
  wire       [31:0]   _zz_dot_int_7_28;
  wire       [31:0]   _zz_dot_int_7_29;
  wire       [31:0]   _zz_dot_int_7_30;
  wire       [63:0]   _zz_dot_int_7_31;
  wire       [31:0]   _zz_dot_int_7_32;
  wire       [7:0]    _zz_dot_int_7_33;
  wire       [31:0]   _zz_dot_int_7_34;
  wire       [63:0]   _zz_dot_int_7_35;
  wire       [31:0]   _zz_dot_int_7_36;
  wire       [3:0]    _zz_dot_int_7_37;
  wire       [31:0]   _zz_dot_int_7_38;
  wire       [31:0]   _zz_dot_int_7_39;
  wire       [63:0]   _zz_dot_int_7_40;
  wire       [31:0]   _zz_dot_int_7_41;
  wire       [7:0]    _zz_dot_int_7_42;
  wire       [31:0]   _zz_dot_int_7_43;
  wire       [63:0]   _zz_dot_int_7_44;
  wire       [31:0]   _zz_dot_int_7_45;
  wire       [3:0]    _zz_dot_int_7_46;
  wire       [31:0]   _zz_dot_int_7_47;
  wire       [31:0]   _zz_dot_int_7_48;
  wire       [31:0]   _zz_dot_int_7_49;
  wire       [31:0]   _zz_dot_int_7_50;
  wire       [63:0]   _zz_dot_int_7_51;
  wire       [31:0]   _zz_dot_int_7_52;
  wire       [7:0]    _zz_dot_int_7_53;
  wire       [31:0]   _zz_dot_int_7_54;
  wire       [63:0]   _zz_dot_int_7_55;
  wire       [31:0]   _zz_dot_int_7_56;
  wire       [3:0]    _zz_dot_int_7_57;
  wire       [31:0]   _zz_dot_int_7_58;
  wire       [31:0]   _zz_dot_int_7_59;
  wire       [63:0]   _zz_dot_int_7_60;
  wire       [31:0]   _zz_dot_int_7_61;
  wire       [7:0]    _zz_dot_int_7_62;
  wire       [31:0]   _zz_dot_int_7_63;
  wire       [63:0]   _zz_dot_int_7_64;
  wire       [31:0]   _zz_dot_int_7_65;
  wire       [3:0]    _zz_dot_int_7_66;
  wire       [31:0]   _zz_dot_int_7_67;
  wire       [31:0]   _zz_dot_int_7_68;
  wire       [31:0]   _zz_dot_int_7_69;
  wire       [63:0]   _zz_dot_int_7_70;
  wire       [31:0]   _zz_dot_int_7_71;
  wire       [7:0]    _zz_dot_int_7_72;
  wire       [31:0]   _zz_dot_int_7_73;
  wire       [63:0]   _zz_dot_int_7_74;
  wire       [31:0]   _zz_dot_int_7_75;
  wire       [3:0]    _zz_dot_int_7_76;
  wire       [31:0]   _zz_dot_int_7_77;
  wire       [31:0]   _zz_dot_int_7_78;
  wire       [63:0]   _zz_dot_int_7_79;
  wire       [31:0]   _zz_dot_int_7_80;
  wire       [7:0]    _zz_dot_int_7_81;
  wire       [31:0]   _zz_dot_int_7_82;
  wire       [63:0]   _zz_dot_int_7_83;
  wire       [31:0]   _zz_dot_int_7_84;
  wire       [3:0]    _zz_dot_int_7_85;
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
  wire       [4:0]    _zz__zz_fp_products_0;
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
  wire       [4:0]    _zz__zz_fp_products_1;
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
  wire       [4:0]    _zz__zz_fp_products_2;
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
  wire       [4:0]    _zz__zz_fp_products_3;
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
  wire       [4:0]    _zz__zz_fp_products_4;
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
  wire       [4:0]    _zz__zz_fp_products_5;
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
  wire       [4:0]    _zz__zz_fp_products_6;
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
  wire       [4:0]    _zz__zz_fp_products_7;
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
  wire       [4:0]    _zz__zz_fp_sum_l0_0;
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
  wire       [4:0]    _zz__zz_fp_sum_l0_1;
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
  wire       [4:0]    _zz__zz_fp_sum_l0_2;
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
  wire       [4:0]    _zz__zz_fp_sum_l0_3;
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
  wire       [4:0]    _zz__zz_fp_sum_l1_0;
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
  wire       [4:0]    _zz__zz_fp_sum_l1_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_20;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_20_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_20_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_20_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_13_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_13_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_13_3;
  wire       [7:0]    _zz__zz_fp_dot_result_2;
  wire       [7:0]    _zz__zz_fp_dot_result_2_1;
  wire       [7:0]    _zz__zz_fp_dot_result_2_2;
  wire       [7:0]    _zz__zz_fp_dot_result_2_3;
  wire       [7:0]    _zz__zz_fp_dot_result_2_4;
  wire       [7:0]    _zz__zz_fp_dot_result_2_5;
  wire       [7:0]    _zz__zz_fp_dot_result_2_6;
  wire       [7:0]    _zz__zz_fp_dot_result_2_7;
  wire       [0:0]    _zz__zz_fp_dot_result_2_8;
  wire       [4:0]    _zz_fp_dot_result_4;
  wire       [31:0]   _zz__zz_when_MacArray_l199_1;
  wire       [10:0]   _zz__zz_when_MacArray_l249_2;
  wire       [10:0]   _zz__zz_when_MacArray_l249_2_1;
  wire       [0:0]    _zz__zz_when_MacArray_l249_2_2;
  wire       [6:0]    _zz__zz_when_MacArray_l255;
  wire       [6:0]    _zz__zz_when_MacArray_l255_1;
  wire       [6:0]    _zz__zz_when_MacArray_l255_2;
  wire       [0:0]    _zz__zz_when_MacArray_l255_3;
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
  wire       [4:0]    _zz__zz_dequant_fp16_0;
  wire       [31:0]   _zz__zz_when_MacArray_l199_3;
  wire       [10:0]   _zz__zz_when_MacArray_l249_5;
  wire       [10:0]   _zz__zz_when_MacArray_l249_5_1;
  wire       [0:0]    _zz__zz_when_MacArray_l249_5_2;
  wire       [6:0]    _zz__zz_when_MacArray_l255_1_1;
  wire       [6:0]    _zz__zz_when_MacArray_l255_1_2;
  wire       [6:0]    _zz__zz_when_MacArray_l255_1_3;
  wire       [0:0]    _zz__zz_when_MacArray_l255_1_4;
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
  wire       [4:0]    _zz__zz_dequant_fp16_1;
  wire       [31:0]   _zz__zz_when_MacArray_l199_5;
  wire       [10:0]   _zz__zz_when_MacArray_l249_8;
  wire       [10:0]   _zz__zz_when_MacArray_l249_8_1;
  wire       [0:0]    _zz__zz_when_MacArray_l249_8_2;
  wire       [6:0]    _zz__zz_when_MacArray_l255_2_1;
  wire       [6:0]    _zz__zz_when_MacArray_l255_2_2;
  wire       [6:0]    _zz__zz_when_MacArray_l255_2_3;
  wire       [0:0]    _zz__zz_when_MacArray_l255_2_4;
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
  wire       [4:0]    _zz__zz_dequant_fp16_2;
  wire       [31:0]   _zz__zz_when_MacArray_l199_7;
  wire       [10:0]   _zz__zz_when_MacArray_l249_11;
  wire       [10:0]   _zz__zz_when_MacArray_l249_11_1;
  wire       [0:0]    _zz__zz_when_MacArray_l249_11_2;
  wire       [6:0]    _zz__zz_when_MacArray_l255_3_1;
  wire       [6:0]    _zz__zz_when_MacArray_l255_3_2;
  wire       [6:0]    _zz__zz_when_MacArray_l255_3_3;
  wire       [0:0]    _zz__zz_when_MacArray_l255_3_4;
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
  wire       [4:0]    _zz__zz_dequant_fp16_3;
  wire       [31:0]   _zz__zz_when_MacArray_l199_9;
  wire       [10:0]   _zz__zz_when_MacArray_l249_14;
  wire       [10:0]   _zz__zz_when_MacArray_l249_14_1;
  wire       [0:0]    _zz__zz_when_MacArray_l249_14_2;
  wire       [6:0]    _zz__zz_when_MacArray_l255_4;
  wire       [6:0]    _zz__zz_when_MacArray_l255_4_1;
  wire       [6:0]    _zz__zz_when_MacArray_l255_4_2;
  wire       [0:0]    _zz__zz_when_MacArray_l255_4_3;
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
  wire       [4:0]    _zz__zz_dequant_fp16_4;
  wire       [31:0]   _zz__zz_when_MacArray_l199_11;
  wire       [10:0]   _zz__zz_when_MacArray_l249_17;
  wire       [10:0]   _zz__zz_when_MacArray_l249_17_1;
  wire       [0:0]    _zz__zz_when_MacArray_l249_17_2;
  wire       [6:0]    _zz__zz_when_MacArray_l255_5;
  wire       [6:0]    _zz__zz_when_MacArray_l255_5_1;
  wire       [6:0]    _zz__zz_when_MacArray_l255_5_2;
  wire       [0:0]    _zz__zz_when_MacArray_l255_5_3;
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
  wire       [4:0]    _zz__zz_dequant_fp16_5;
  wire       [31:0]   _zz__zz_when_MacArray_l199_13;
  wire       [10:0]   _zz__zz_when_MacArray_l249_20;
  wire       [10:0]   _zz__zz_when_MacArray_l249_20_1;
  wire       [0:0]    _zz__zz_when_MacArray_l249_20_2;
  wire       [6:0]    _zz__zz_when_MacArray_l255_6;
  wire       [6:0]    _zz__zz_when_MacArray_l255_6_1;
  wire       [6:0]    _zz__zz_when_MacArray_l255_6_2;
  wire       [0:0]    _zz__zz_when_MacArray_l255_6_3;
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
  wire       [4:0]    _zz__zz_dequant_fp16_6;
  wire       [31:0]   _zz__zz_when_MacArray_l199_15;
  wire       [10:0]   _zz__zz_when_MacArray_l249_23;
  wire       [10:0]   _zz__zz_when_MacArray_l249_23_1;
  wire       [0:0]    _zz__zz_when_MacArray_l249_23_2;
  wire       [6:0]    _zz__zz_when_MacArray_l255_7;
  wire       [6:0]    _zz__zz_when_MacArray_l255_7_1;
  wire       [6:0]    _zz__zz_when_MacArray_l255_7_2;
  wire       [0:0]    _zz__zz_when_MacArray_l255_7_3;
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
  wire       [4:0]    _zz__zz_dequant_fp16_7;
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
  wire       [4:0]    _zz__zz_accum_fp_0;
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
  wire       [4:0]    _zz__zz_accum_fp_1;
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
  wire       [4:0]    _zz__zz_accum_fp_2;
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
  wire       [4:0]    _zz__zz_accum_fp_3;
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
  wire       [4:0]    _zz__zz_accum_fp_4;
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
  wire       [4:0]    _zz__zz_accum_fp_5;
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
  wire       [4:0]    _zz__zz_accum_fp_6;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_44;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_44_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_44_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_44_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_29;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_29_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_29_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_29_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_13_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_13_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_13_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_13_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_13_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_13_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l294_13_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l294_13_8;
  wire       [4:0]    _zz__zz_accum_fp_7;
  wire       [1:0]    MODE_W4A4;
  wire       [1:0]    MODE_W4A8;
  wire       [1:0]    MODE_FP16;
  wire       [1:0]    ST_IDLE;
  wire       [1:0]    ST_COMPUTE;
  wire       [1:0]    ST_DEQUANT;
  wire       [1:0]    ST_DONE;
  reg        [1:0]    state;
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
  reg        [1:0]    lat_mode;
  reg                 lat_accum;
  reg                 lat_outmode;
  reg        [255:0]  lat_weights;
  reg        [127:0]  lat_acts;
  wire       [31:0]   dot_int_0;
  wire       [31:0]   dot_int_1;
  wire       [31:0]   dot_int_2;
  wire       [31:0]   dot_int_3;
  wire       [31:0]   dot_int_4;
  wire       [31:0]   dot_int_5;
  wire       [31:0]   dot_int_6;
  wire       [31:0]   dot_int_7;
  wire       [31:0]   _zz_dot_int_0;
  wire       [31:0]   _zz_dot_int_0_1;
  wire       [31:0]   _zz_dot_int_0_2;
  wire       [31:0]   _zz_dot_int_0_3;
  wire       [31:0]   _zz_dot_int_0_4;
  wire       [31:0]   _zz_dot_int_0_5;
  wire       [31:0]   _zz_dot_int_0_6;
  wire       [31:0]   _zz_dot_int_0_7;
  wire       [31:0]   _zz_dot_int_1;
  wire       [31:0]   _zz_dot_int_1_1;
  wire       [31:0]   _zz_dot_int_1_2;
  wire       [31:0]   _zz_dot_int_1_3;
  wire       [31:0]   _zz_dot_int_1_4;
  wire       [31:0]   _zz_dot_int_1_5;
  wire       [31:0]   _zz_dot_int_1_6;
  wire       [31:0]   _zz_dot_int_1_7;
  wire       [31:0]   _zz_dot_int_2;
  wire       [31:0]   _zz_dot_int_2_1;
  wire       [31:0]   _zz_dot_int_2_2;
  wire       [31:0]   _zz_dot_int_2_3;
  wire       [31:0]   _zz_dot_int_2_4;
  wire       [31:0]   _zz_dot_int_2_5;
  wire       [31:0]   _zz_dot_int_2_6;
  wire       [31:0]   _zz_dot_int_2_7;
  wire       [31:0]   _zz_dot_int_3;
  wire       [31:0]   _zz_dot_int_3_1;
  wire       [31:0]   _zz_dot_int_3_2;
  wire       [31:0]   _zz_dot_int_3_3;
  wire       [31:0]   _zz_dot_int_3_4;
  wire       [31:0]   _zz_dot_int_3_5;
  wire       [31:0]   _zz_dot_int_3_6;
  wire       [31:0]   _zz_dot_int_3_7;
  wire       [31:0]   _zz_dot_int_4;
  wire       [31:0]   _zz_dot_int_4_1;
  wire       [31:0]   _zz_dot_int_4_2;
  wire       [31:0]   _zz_dot_int_4_3;
  wire       [31:0]   _zz_dot_int_4_4;
  wire       [31:0]   _zz_dot_int_4_5;
  wire       [31:0]   _zz_dot_int_4_6;
  wire       [31:0]   _zz_dot_int_4_7;
  wire       [31:0]   _zz_dot_int_5;
  wire       [31:0]   _zz_dot_int_5_1;
  wire       [31:0]   _zz_dot_int_5_2;
  wire       [31:0]   _zz_dot_int_5_3;
  wire       [31:0]   _zz_dot_int_5_4;
  wire       [31:0]   _zz_dot_int_5_5;
  wire       [31:0]   _zz_dot_int_5_6;
  wire       [31:0]   _zz_dot_int_5_7;
  wire       [31:0]   _zz_dot_int_6;
  wire       [31:0]   _zz_dot_int_6_1;
  wire       [31:0]   _zz_dot_int_6_2;
  wire       [31:0]   _zz_dot_int_6_3;
  wire       [31:0]   _zz_dot_int_6_4;
  wire       [31:0]   _zz_dot_int_6_5;
  wire       [31:0]   _zz_dot_int_6_6;
  wire       [31:0]   _zz_dot_int_6_7;
  wire       [31:0]   _zz_dot_int_7;
  wire       [31:0]   _zz_dot_int_7_1;
  wire       [31:0]   _zz_dot_int_7_2;
  wire       [31:0]   _zz_dot_int_7_3;
  wire       [31:0]   _zz_dot_int_7_4;
  wire       [31:0]   _zz_dot_int_7_5;
  wire       [31:0]   _zz_dot_int_7_6;
  wire       [31:0]   _zz_dot_int_7_7;
  wire       [15:0]   fp_products_0;
  wire       [15:0]   fp_products_1;
  wire       [15:0]   fp_products_2;
  wire       [15:0]   fp_products_3;
  wire       [15:0]   fp_products_4;
  wire       [15:0]   fp_products_5;
  wire       [15:0]   fp_products_6;
  wire       [15:0]   fp_products_7;
  wire       [15:0]   _zz_when_Fp16Ops_l68;
  wire       [15:0]   _zz_when_Fp16Ops_l68_1;
  reg        [15:0]   _zz_fp_products_0;
  wire                _zz_fp_products_0_1;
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
  reg        [9:0]    _zz_fp_products_0_2;
  wire                when_Fp16Ops_l120;
  wire                when_Fp16Ops_l122;
  wire                when_Fp16Ops_l70;
  wire                when_Fp16Ops_l72;
  wire                when_Fp16Ops_l74;
  wire       [15:0]   _zz_when_Fp16Ops_l68_2;
  wire       [15:0]   _zz_when_Fp16Ops_l68_3;
  reg        [15:0]   _zz_fp_products_1;
  wire                _zz_fp_products_1_1;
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
  reg        [9:0]    _zz_fp_products_1_2;
  wire                when_Fp16Ops_l120_1;
  wire                when_Fp16Ops_l122_1;
  wire                when_Fp16Ops_l70_1;
  wire                when_Fp16Ops_l72_1;
  wire                when_Fp16Ops_l74_1;
  wire       [15:0]   _zz_when_Fp16Ops_l68_4;
  wire       [15:0]   _zz_when_Fp16Ops_l68_5;
  reg        [15:0]   _zz_fp_products_2;
  wire                _zz_fp_products_2_1;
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
  reg        [9:0]    _zz_fp_products_2_2;
  wire                when_Fp16Ops_l120_2;
  wire                when_Fp16Ops_l122_2;
  wire                when_Fp16Ops_l70_2;
  wire                when_Fp16Ops_l72_2;
  wire                when_Fp16Ops_l74_2;
  wire       [15:0]   _zz_when_Fp16Ops_l68_6;
  wire       [15:0]   _zz_when_Fp16Ops_l68_7;
  reg        [15:0]   _zz_fp_products_3;
  wire                _zz_fp_products_3_1;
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
  reg        [9:0]    _zz_fp_products_3_2;
  wire                when_Fp16Ops_l120_3;
  wire                when_Fp16Ops_l122_3;
  wire                when_Fp16Ops_l70_3;
  wire                when_Fp16Ops_l72_3;
  wire                when_Fp16Ops_l74_3;
  wire       [15:0]   _zz_when_Fp16Ops_l68_8;
  wire       [15:0]   _zz_when_Fp16Ops_l68_9;
  reg        [15:0]   _zz_fp_products_4;
  wire                _zz_fp_products_4_1;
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
  reg        [9:0]    _zz_fp_products_4_2;
  wire                when_Fp16Ops_l120_4;
  wire                when_Fp16Ops_l122_4;
  wire                when_Fp16Ops_l70_4;
  wire                when_Fp16Ops_l72_4;
  wire                when_Fp16Ops_l74_4;
  wire       [15:0]   _zz_when_Fp16Ops_l68_10;
  wire       [15:0]   _zz_when_Fp16Ops_l68_11;
  reg        [15:0]   _zz_fp_products_5;
  wire                _zz_fp_products_5_1;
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
  reg        [9:0]    _zz_fp_products_5_2;
  wire                when_Fp16Ops_l120_5;
  wire                when_Fp16Ops_l122_5;
  wire                when_Fp16Ops_l70_5;
  wire                when_Fp16Ops_l72_5;
  wire                when_Fp16Ops_l74_5;
  wire       [15:0]   _zz_when_Fp16Ops_l68_12;
  wire       [15:0]   _zz_when_Fp16Ops_l68_13;
  reg        [15:0]   _zz_fp_products_6;
  wire                _zz_fp_products_6_1;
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
  reg        [9:0]    _zz_fp_products_6_2;
  wire                when_Fp16Ops_l120_6;
  wire                when_Fp16Ops_l122_6;
  wire                when_Fp16Ops_l70_6;
  wire                when_Fp16Ops_l72_6;
  wire                when_Fp16Ops_l74_6;
  wire       [15:0]   _zz_when_Fp16Ops_l68_14;
  wire       [15:0]   _zz_when_Fp16Ops_l68_15;
  reg        [15:0]   _zz_fp_products_7;
  wire                _zz_fp_products_7_1;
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
  reg        [9:0]    _zz_fp_products_7_2;
  wire                when_Fp16Ops_l120_7;
  wire                when_Fp16Ops_l122_7;
  wire                when_Fp16Ops_l70_7;
  wire                when_Fp16Ops_l72_7;
  wire                when_Fp16Ops_l74_7;
  wire       [15:0]   fp_sum_l0_0;
  wire       [15:0]   fp_sum_l0_1;
  wire       [15:0]   fp_sum_l0_2;
  wire       [15:0]   fp_sum_l0_3;
  reg        [15:0]   _zz_fp_sum_l0_0;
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
  reg        [9:0]    _zz_fp_sum_l0_0_1;
  wire                when_Fp16Ops_l294;
  wire                when_Fp16Ops_l296;
  wire                when_Fp16Ops_l162;
  wire                when_Fp16Ops_l172;
  reg        [15:0]   _zz_fp_sum_l0_1;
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
  reg        [9:0]    _zz_fp_sum_l0_1_1;
  wire                when_Fp16Ops_l294_1;
  wire                when_Fp16Ops_l296_1;
  wire                when_Fp16Ops_l162_1;
  wire                when_Fp16Ops_l172_1;
  reg        [15:0]   _zz_fp_sum_l0_2;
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
  reg        [9:0]    _zz_fp_sum_l0_2_1;
  wire                when_Fp16Ops_l294_2;
  wire                when_Fp16Ops_l296_2;
  wire                when_Fp16Ops_l162_2;
  wire                when_Fp16Ops_l172_2;
  reg        [15:0]   _zz_fp_sum_l0_3;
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
  reg        [9:0]    _zz_fp_sum_l0_3_1;
  wire                when_Fp16Ops_l294_3;
  wire                when_Fp16Ops_l296_3;
  wire                when_Fp16Ops_l162_3;
  wire                when_Fp16Ops_l172_3;
  wire       [15:0]   fp_sum_l1_0;
  wire       [15:0]   fp_sum_l1_1;
  reg        [15:0]   _zz_fp_sum_l1_0;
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
  reg        [9:0]    _zz_fp_sum_l1_0_1;
  wire                when_Fp16Ops_l294_4;
  wire                when_Fp16Ops_l296_4;
  wire                when_Fp16Ops_l162_4;
  wire                when_Fp16Ops_l172_4;
  reg        [15:0]   _zz_fp_sum_l1_1;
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
  reg        [9:0]    _zz_fp_sum_l1_1_1;
  wire                when_Fp16Ops_l294_5;
  wire                when_Fp16Ops_l296_5;
  wire                when_Fp16Ops_l162_5;
  wire                when_Fp16Ops_l172_5;
  reg        [15:0]   fp_dot_result;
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
  wire                _zz_fp_dot_result;
  wire       [4:0]    _zz_fp_dot_result_1;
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
  wire       [7:0]    _zz_fp_dot_result_2;
  reg        [9:0]    _zz_fp_dot_result_3;
  wire                when_Fp16Ops_l294_6;
  wire                when_Fp16Ops_l296_6;
  wire                when_Fp16Ops_l162_6;
  wire                when_Fp16Ops_l172_6;
  wire       [2:0]    fp_row_idx;
  wire       [15:0]   dequant_fp16_0;
  wire       [15:0]   dequant_fp16_1;
  wire       [15:0]   dequant_fp16_2;
  wire       [15:0]   dequant_fp16_3;
  wire       [15:0]   dequant_fp16_4;
  wire       [15:0]   dequant_fp16_5;
  wire       [15:0]   dequant_fp16_6;
  wire       [15:0]   dequant_fp16_7;
  reg        [15:0]   _zz_when_Fp16Ops_l68_16;
  wire                _zz_when_MacArray_l199;
  wire       [31:0]   _zz_when_MacArray_l199_1;
  wire                when_MacArray_l192;
  reg        [4:0]    _zz_when_MacArray_l211;
  wire                when_MacArray_l199;
  wire                when_MacArray_l199_1;
  wire                when_MacArray_l199_2;
  wire                when_MacArray_l199_3;
  wire                when_MacArray_l199_4;
  wire                when_MacArray_l199_5;
  wire                when_MacArray_l199_6;
  wire                when_MacArray_l199_7;
  wire                when_MacArray_l199_8;
  wire                when_MacArray_l199_9;
  wire                when_MacArray_l199_10;
  wire                when_MacArray_l199_11;
  wire                when_MacArray_l199_12;
  wire                when_MacArray_l199_13;
  wire                when_MacArray_l199_14;
  wire                when_MacArray_l199_15;
  wire                when_MacArray_l199_16;
  wire                when_MacArray_l199_17;
  wire                when_MacArray_l199_18;
  wire                when_MacArray_l199_19;
  wire                when_MacArray_l199_20;
  wire                when_MacArray_l199_21;
  wire                when_MacArray_l199_22;
  wire                when_MacArray_l199_23;
  wire                when_MacArray_l199_24;
  wire                when_MacArray_l199_25;
  wire                when_MacArray_l199_26;
  wire                when_MacArray_l199_27;
  wire                when_MacArray_l199_28;
  wire                when_MacArray_l199_29;
  wire                when_MacArray_l199_30;
  reg        [9:0]    _zz_when_MacArray_l249;
  reg                 _zz_when_MacArray_l249_1;
  wire                when_MacArray_l211;
  wire                when_MacArray_l212;
  wire                when_MacArray_l213;
  wire                when_MacArray_l214;
  wire                when_MacArray_l215;
  wire                when_MacArray_l216;
  wire                when_MacArray_l217;
  wire                when_MacArray_l218;
  wire                when_MacArray_l219;
  wire                when_MacArray_l220;
  wire                when_MacArray_l221;
  wire                when_MacArray_l222;
  wire                when_MacArray_l223;
  wire                when_MacArray_l224;
  wire                when_MacArray_l225;
  wire                when_MacArray_l226;
  wire                when_MacArray_l227;
  wire                when_MacArray_l228;
  wire                when_MacArray_l229;
  wire                when_MacArray_l230;
  wire                when_MacArray_l231;
  wire                when_MacArray_l232;
  wire                when_MacArray_l233;
  wire                when_MacArray_l234;
  wire                when_MacArray_l235;
  wire                when_MacArray_l236;
  wire                when_MacArray_l237;
  wire                when_MacArray_l238;
  wire                when_MacArray_l239;
  wire                when_MacArray_l240;
  wire                when_MacArray_l241;
  wire       [10:0]   _zz_when_MacArray_l249_2;
  wire                when_MacArray_l249;
  wire       [6:0]    _zz_when_MacArray_l255;
  reg        [9:0]    _zz_when_Fp16Ops_l68_17;
  wire                when_MacArray_l255;
  wire                when_MacArray_l257;
  reg        [15:0]   _zz_dequant_fp16_0;
  wire                _zz_dequant_fp16_0_1;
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
  reg        [9:0]    _zz_dequant_fp16_0_2;
  wire                when_Fp16Ops_l120_8;
  wire                when_Fp16Ops_l122_8;
  wire                when_Fp16Ops_l70_8;
  wire                when_Fp16Ops_l72_8;
  wire                when_Fp16Ops_l74_8;
  reg        [15:0]   _zz_when_Fp16Ops_l68_18;
  wire                _zz_when_MacArray_l199_2;
  wire       [31:0]   _zz_when_MacArray_l199_3;
  wire                when_MacArray_l192_1;
  reg        [4:0]    _zz_when_MacArray_l211_1;
  wire                when_MacArray_l199_31;
  wire                when_MacArray_l199_32;
  wire                when_MacArray_l199_33;
  wire                when_MacArray_l199_34;
  wire                when_MacArray_l199_35;
  wire                when_MacArray_l199_36;
  wire                when_MacArray_l199_37;
  wire                when_MacArray_l199_38;
  wire                when_MacArray_l199_39;
  wire                when_MacArray_l199_40;
  wire                when_MacArray_l199_41;
  wire                when_MacArray_l199_42;
  wire                when_MacArray_l199_43;
  wire                when_MacArray_l199_44;
  wire                when_MacArray_l199_45;
  wire                when_MacArray_l199_46;
  wire                when_MacArray_l199_47;
  wire                when_MacArray_l199_48;
  wire                when_MacArray_l199_49;
  wire                when_MacArray_l199_50;
  wire                when_MacArray_l199_51;
  wire                when_MacArray_l199_52;
  wire                when_MacArray_l199_53;
  wire                when_MacArray_l199_54;
  wire                when_MacArray_l199_55;
  wire                when_MacArray_l199_56;
  wire                when_MacArray_l199_57;
  wire                when_MacArray_l199_58;
  wire                when_MacArray_l199_59;
  wire                when_MacArray_l199_60;
  wire                when_MacArray_l199_61;
  reg        [9:0]    _zz_when_MacArray_l249_3;
  reg                 _zz_when_MacArray_l249_4;
  wire                when_MacArray_l211_1;
  wire                when_MacArray_l212_1;
  wire                when_MacArray_l213_1;
  wire                when_MacArray_l214_1;
  wire                when_MacArray_l215_1;
  wire                when_MacArray_l216_1;
  wire                when_MacArray_l217_1;
  wire                when_MacArray_l218_1;
  wire                when_MacArray_l219_1;
  wire                when_MacArray_l220_1;
  wire                when_MacArray_l221_1;
  wire                when_MacArray_l222_1;
  wire                when_MacArray_l223_1;
  wire                when_MacArray_l224_1;
  wire                when_MacArray_l225_1;
  wire                when_MacArray_l226_1;
  wire                when_MacArray_l227_1;
  wire                when_MacArray_l228_1;
  wire                when_MacArray_l229_1;
  wire                when_MacArray_l230_1;
  wire                when_MacArray_l231_1;
  wire                when_MacArray_l232_1;
  wire                when_MacArray_l233_1;
  wire                when_MacArray_l234_1;
  wire                when_MacArray_l235_1;
  wire                when_MacArray_l236_1;
  wire                when_MacArray_l237_1;
  wire                when_MacArray_l238_1;
  wire                when_MacArray_l239_1;
  wire                when_MacArray_l240_1;
  wire                when_MacArray_l241_1;
  wire       [10:0]   _zz_when_MacArray_l249_5;
  wire                when_MacArray_l249_1;
  wire       [6:0]    _zz_when_MacArray_l255_1;
  reg        [9:0]    _zz_when_Fp16Ops_l68_19;
  wire                when_MacArray_l255_1;
  wire                when_MacArray_l257_1;
  reg        [15:0]   _zz_dequant_fp16_1;
  wire                _zz_dequant_fp16_1_1;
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
  reg        [9:0]    _zz_dequant_fp16_1_2;
  wire                when_Fp16Ops_l120_9;
  wire                when_Fp16Ops_l122_9;
  wire                when_Fp16Ops_l70_9;
  wire                when_Fp16Ops_l72_9;
  wire                when_Fp16Ops_l74_9;
  reg        [15:0]   _zz_when_Fp16Ops_l68_20;
  wire                _zz_when_MacArray_l199_4;
  wire       [31:0]   _zz_when_MacArray_l199_5;
  wire                when_MacArray_l192_2;
  reg        [4:0]    _zz_when_MacArray_l211_2;
  wire                when_MacArray_l199_62;
  wire                when_MacArray_l199_63;
  wire                when_MacArray_l199_64;
  wire                when_MacArray_l199_65;
  wire                when_MacArray_l199_66;
  wire                when_MacArray_l199_67;
  wire                when_MacArray_l199_68;
  wire                when_MacArray_l199_69;
  wire                when_MacArray_l199_70;
  wire                when_MacArray_l199_71;
  wire                when_MacArray_l199_72;
  wire                when_MacArray_l199_73;
  wire                when_MacArray_l199_74;
  wire                when_MacArray_l199_75;
  wire                when_MacArray_l199_76;
  wire                when_MacArray_l199_77;
  wire                when_MacArray_l199_78;
  wire                when_MacArray_l199_79;
  wire                when_MacArray_l199_80;
  wire                when_MacArray_l199_81;
  wire                when_MacArray_l199_82;
  wire                when_MacArray_l199_83;
  wire                when_MacArray_l199_84;
  wire                when_MacArray_l199_85;
  wire                when_MacArray_l199_86;
  wire                when_MacArray_l199_87;
  wire                when_MacArray_l199_88;
  wire                when_MacArray_l199_89;
  wire                when_MacArray_l199_90;
  wire                when_MacArray_l199_91;
  wire                when_MacArray_l199_92;
  reg        [9:0]    _zz_when_MacArray_l249_6;
  reg                 _zz_when_MacArray_l249_7;
  wire                when_MacArray_l211_2;
  wire                when_MacArray_l212_2;
  wire                when_MacArray_l213_2;
  wire                when_MacArray_l214_2;
  wire                when_MacArray_l215_2;
  wire                when_MacArray_l216_2;
  wire                when_MacArray_l217_2;
  wire                when_MacArray_l218_2;
  wire                when_MacArray_l219_2;
  wire                when_MacArray_l220_2;
  wire                when_MacArray_l221_2;
  wire                when_MacArray_l222_2;
  wire                when_MacArray_l223_2;
  wire                when_MacArray_l224_2;
  wire                when_MacArray_l225_2;
  wire                when_MacArray_l226_2;
  wire                when_MacArray_l227_2;
  wire                when_MacArray_l228_2;
  wire                when_MacArray_l229_2;
  wire                when_MacArray_l230_2;
  wire                when_MacArray_l231_2;
  wire                when_MacArray_l232_2;
  wire                when_MacArray_l233_2;
  wire                when_MacArray_l234_2;
  wire                when_MacArray_l235_2;
  wire                when_MacArray_l236_2;
  wire                when_MacArray_l237_2;
  wire                when_MacArray_l238_2;
  wire                when_MacArray_l239_2;
  wire                when_MacArray_l240_2;
  wire                when_MacArray_l241_2;
  wire       [10:0]   _zz_when_MacArray_l249_8;
  wire                when_MacArray_l249_2;
  wire       [6:0]    _zz_when_MacArray_l255_2;
  reg        [9:0]    _zz_when_Fp16Ops_l68_21;
  wire                when_MacArray_l255_2;
  wire                when_MacArray_l257_2;
  reg        [15:0]   _zz_dequant_fp16_2;
  wire                _zz_dequant_fp16_2_1;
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
  reg        [9:0]    _zz_dequant_fp16_2_2;
  wire                when_Fp16Ops_l120_10;
  wire                when_Fp16Ops_l122_10;
  wire                when_Fp16Ops_l70_10;
  wire                when_Fp16Ops_l72_10;
  wire                when_Fp16Ops_l74_10;
  reg        [15:0]   _zz_when_Fp16Ops_l68_22;
  wire                _zz_when_MacArray_l199_6;
  wire       [31:0]   _zz_when_MacArray_l199_7;
  wire                when_MacArray_l192_3;
  reg        [4:0]    _zz_when_MacArray_l211_3;
  wire                when_MacArray_l199_93;
  wire                when_MacArray_l199_94;
  wire                when_MacArray_l199_95;
  wire                when_MacArray_l199_96;
  wire                when_MacArray_l199_97;
  wire                when_MacArray_l199_98;
  wire                when_MacArray_l199_99;
  wire                when_MacArray_l199_100;
  wire                when_MacArray_l199_101;
  wire                when_MacArray_l199_102;
  wire                when_MacArray_l199_103;
  wire                when_MacArray_l199_104;
  wire                when_MacArray_l199_105;
  wire                when_MacArray_l199_106;
  wire                when_MacArray_l199_107;
  wire                when_MacArray_l199_108;
  wire                when_MacArray_l199_109;
  wire                when_MacArray_l199_110;
  wire                when_MacArray_l199_111;
  wire                when_MacArray_l199_112;
  wire                when_MacArray_l199_113;
  wire                when_MacArray_l199_114;
  wire                when_MacArray_l199_115;
  wire                when_MacArray_l199_116;
  wire                when_MacArray_l199_117;
  wire                when_MacArray_l199_118;
  wire                when_MacArray_l199_119;
  wire                when_MacArray_l199_120;
  wire                when_MacArray_l199_121;
  wire                when_MacArray_l199_122;
  wire                when_MacArray_l199_123;
  reg        [9:0]    _zz_when_MacArray_l249_9;
  reg                 _zz_when_MacArray_l249_10;
  wire                when_MacArray_l211_3;
  wire                when_MacArray_l212_3;
  wire                when_MacArray_l213_3;
  wire                when_MacArray_l214_3;
  wire                when_MacArray_l215_3;
  wire                when_MacArray_l216_3;
  wire                when_MacArray_l217_3;
  wire                when_MacArray_l218_3;
  wire                when_MacArray_l219_3;
  wire                when_MacArray_l220_3;
  wire                when_MacArray_l221_3;
  wire                when_MacArray_l222_3;
  wire                when_MacArray_l223_3;
  wire                when_MacArray_l224_3;
  wire                when_MacArray_l225_3;
  wire                when_MacArray_l226_3;
  wire                when_MacArray_l227_3;
  wire                when_MacArray_l228_3;
  wire                when_MacArray_l229_3;
  wire                when_MacArray_l230_3;
  wire                when_MacArray_l231_3;
  wire                when_MacArray_l232_3;
  wire                when_MacArray_l233_3;
  wire                when_MacArray_l234_3;
  wire                when_MacArray_l235_3;
  wire                when_MacArray_l236_3;
  wire                when_MacArray_l237_3;
  wire                when_MacArray_l238_3;
  wire                when_MacArray_l239_3;
  wire                when_MacArray_l240_3;
  wire                when_MacArray_l241_3;
  wire       [10:0]   _zz_when_MacArray_l249_11;
  wire                when_MacArray_l249_3;
  wire       [6:0]    _zz_when_MacArray_l255_3;
  reg        [9:0]    _zz_when_Fp16Ops_l68_23;
  wire                when_MacArray_l255_3;
  wire                when_MacArray_l257_3;
  reg        [15:0]   _zz_dequant_fp16_3;
  wire                _zz_dequant_fp16_3_1;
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
  reg        [9:0]    _zz_dequant_fp16_3_2;
  wire                when_Fp16Ops_l120_11;
  wire                when_Fp16Ops_l122_11;
  wire                when_Fp16Ops_l70_11;
  wire                when_Fp16Ops_l72_11;
  wire                when_Fp16Ops_l74_11;
  reg        [15:0]   _zz_when_Fp16Ops_l68_24;
  wire                _zz_when_MacArray_l199_8;
  wire       [31:0]   _zz_when_MacArray_l199_9;
  wire                when_MacArray_l192_4;
  reg        [4:0]    _zz_when_MacArray_l211_4;
  wire                when_MacArray_l199_124;
  wire                when_MacArray_l199_125;
  wire                when_MacArray_l199_126;
  wire                when_MacArray_l199_127;
  wire                when_MacArray_l199_128;
  wire                when_MacArray_l199_129;
  wire                when_MacArray_l199_130;
  wire                when_MacArray_l199_131;
  wire                when_MacArray_l199_132;
  wire                when_MacArray_l199_133;
  wire                when_MacArray_l199_134;
  wire                when_MacArray_l199_135;
  wire                when_MacArray_l199_136;
  wire                when_MacArray_l199_137;
  wire                when_MacArray_l199_138;
  wire                when_MacArray_l199_139;
  wire                when_MacArray_l199_140;
  wire                when_MacArray_l199_141;
  wire                when_MacArray_l199_142;
  wire                when_MacArray_l199_143;
  wire                when_MacArray_l199_144;
  wire                when_MacArray_l199_145;
  wire                when_MacArray_l199_146;
  wire                when_MacArray_l199_147;
  wire                when_MacArray_l199_148;
  wire                when_MacArray_l199_149;
  wire                when_MacArray_l199_150;
  wire                when_MacArray_l199_151;
  wire                when_MacArray_l199_152;
  wire                when_MacArray_l199_153;
  wire                when_MacArray_l199_154;
  reg        [9:0]    _zz_when_MacArray_l249_12;
  reg                 _zz_when_MacArray_l249_13;
  wire                when_MacArray_l211_4;
  wire                when_MacArray_l212_4;
  wire                when_MacArray_l213_4;
  wire                when_MacArray_l214_4;
  wire                when_MacArray_l215_4;
  wire                when_MacArray_l216_4;
  wire                when_MacArray_l217_4;
  wire                when_MacArray_l218_4;
  wire                when_MacArray_l219_4;
  wire                when_MacArray_l220_4;
  wire                when_MacArray_l221_4;
  wire                when_MacArray_l222_4;
  wire                when_MacArray_l223_4;
  wire                when_MacArray_l224_4;
  wire                when_MacArray_l225_4;
  wire                when_MacArray_l226_4;
  wire                when_MacArray_l227_4;
  wire                when_MacArray_l228_4;
  wire                when_MacArray_l229_4;
  wire                when_MacArray_l230_4;
  wire                when_MacArray_l231_4;
  wire                when_MacArray_l232_4;
  wire                when_MacArray_l233_4;
  wire                when_MacArray_l234_4;
  wire                when_MacArray_l235_4;
  wire                when_MacArray_l236_4;
  wire                when_MacArray_l237_4;
  wire                when_MacArray_l238_4;
  wire                when_MacArray_l239_4;
  wire                when_MacArray_l240_4;
  wire                when_MacArray_l241_4;
  wire       [10:0]   _zz_when_MacArray_l249_14;
  wire                when_MacArray_l249_4;
  wire       [6:0]    _zz_when_MacArray_l255_4;
  reg        [9:0]    _zz_when_Fp16Ops_l68_25;
  wire                when_MacArray_l255_4;
  wire                when_MacArray_l257_4;
  reg        [15:0]   _zz_dequant_fp16_4;
  wire                _zz_dequant_fp16_4_1;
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
  reg        [9:0]    _zz_dequant_fp16_4_2;
  wire                when_Fp16Ops_l120_12;
  wire                when_Fp16Ops_l122_12;
  wire                when_Fp16Ops_l70_12;
  wire                when_Fp16Ops_l72_12;
  wire                when_Fp16Ops_l74_12;
  reg        [15:0]   _zz_when_Fp16Ops_l68_26;
  wire                _zz_when_MacArray_l199_10;
  wire       [31:0]   _zz_when_MacArray_l199_11;
  wire                when_MacArray_l192_5;
  reg        [4:0]    _zz_when_MacArray_l211_5;
  wire                when_MacArray_l199_155;
  wire                when_MacArray_l199_156;
  wire                when_MacArray_l199_157;
  wire                when_MacArray_l199_158;
  wire                when_MacArray_l199_159;
  wire                when_MacArray_l199_160;
  wire                when_MacArray_l199_161;
  wire                when_MacArray_l199_162;
  wire                when_MacArray_l199_163;
  wire                when_MacArray_l199_164;
  wire                when_MacArray_l199_165;
  wire                when_MacArray_l199_166;
  wire                when_MacArray_l199_167;
  wire                when_MacArray_l199_168;
  wire                when_MacArray_l199_169;
  wire                when_MacArray_l199_170;
  wire                when_MacArray_l199_171;
  wire                when_MacArray_l199_172;
  wire                when_MacArray_l199_173;
  wire                when_MacArray_l199_174;
  wire                when_MacArray_l199_175;
  wire                when_MacArray_l199_176;
  wire                when_MacArray_l199_177;
  wire                when_MacArray_l199_178;
  wire                when_MacArray_l199_179;
  wire                when_MacArray_l199_180;
  wire                when_MacArray_l199_181;
  wire                when_MacArray_l199_182;
  wire                when_MacArray_l199_183;
  wire                when_MacArray_l199_184;
  wire                when_MacArray_l199_185;
  reg        [9:0]    _zz_when_MacArray_l249_15;
  reg                 _zz_when_MacArray_l249_16;
  wire                when_MacArray_l211_5;
  wire                when_MacArray_l212_5;
  wire                when_MacArray_l213_5;
  wire                when_MacArray_l214_5;
  wire                when_MacArray_l215_5;
  wire                when_MacArray_l216_5;
  wire                when_MacArray_l217_5;
  wire                when_MacArray_l218_5;
  wire                when_MacArray_l219_5;
  wire                when_MacArray_l220_5;
  wire                when_MacArray_l221_5;
  wire                when_MacArray_l222_5;
  wire                when_MacArray_l223_5;
  wire                when_MacArray_l224_5;
  wire                when_MacArray_l225_5;
  wire                when_MacArray_l226_5;
  wire                when_MacArray_l227_5;
  wire                when_MacArray_l228_5;
  wire                when_MacArray_l229_5;
  wire                when_MacArray_l230_5;
  wire                when_MacArray_l231_5;
  wire                when_MacArray_l232_5;
  wire                when_MacArray_l233_5;
  wire                when_MacArray_l234_5;
  wire                when_MacArray_l235_5;
  wire                when_MacArray_l236_5;
  wire                when_MacArray_l237_5;
  wire                when_MacArray_l238_5;
  wire                when_MacArray_l239_5;
  wire                when_MacArray_l240_5;
  wire                when_MacArray_l241_5;
  wire       [10:0]   _zz_when_MacArray_l249_17;
  wire                when_MacArray_l249_5;
  wire       [6:0]    _zz_when_MacArray_l255_5;
  reg        [9:0]    _zz_when_Fp16Ops_l68_27;
  wire                when_MacArray_l255_5;
  wire                when_MacArray_l257_5;
  reg        [15:0]   _zz_dequant_fp16_5;
  wire                _zz_dequant_fp16_5_1;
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
  reg        [9:0]    _zz_dequant_fp16_5_2;
  wire                when_Fp16Ops_l120_13;
  wire                when_Fp16Ops_l122_13;
  wire                when_Fp16Ops_l70_13;
  wire                when_Fp16Ops_l72_13;
  wire                when_Fp16Ops_l74_13;
  reg        [15:0]   _zz_when_Fp16Ops_l68_28;
  wire                _zz_when_MacArray_l199_12;
  wire       [31:0]   _zz_when_MacArray_l199_13;
  wire                when_MacArray_l192_6;
  reg        [4:0]    _zz_when_MacArray_l211_6;
  wire                when_MacArray_l199_186;
  wire                when_MacArray_l199_187;
  wire                when_MacArray_l199_188;
  wire                when_MacArray_l199_189;
  wire                when_MacArray_l199_190;
  wire                when_MacArray_l199_191;
  wire                when_MacArray_l199_192;
  wire                when_MacArray_l199_193;
  wire                when_MacArray_l199_194;
  wire                when_MacArray_l199_195;
  wire                when_MacArray_l199_196;
  wire                when_MacArray_l199_197;
  wire                when_MacArray_l199_198;
  wire                when_MacArray_l199_199;
  wire                when_MacArray_l199_200;
  wire                when_MacArray_l199_201;
  wire                when_MacArray_l199_202;
  wire                when_MacArray_l199_203;
  wire                when_MacArray_l199_204;
  wire                when_MacArray_l199_205;
  wire                when_MacArray_l199_206;
  wire                when_MacArray_l199_207;
  wire                when_MacArray_l199_208;
  wire                when_MacArray_l199_209;
  wire                when_MacArray_l199_210;
  wire                when_MacArray_l199_211;
  wire                when_MacArray_l199_212;
  wire                when_MacArray_l199_213;
  wire                when_MacArray_l199_214;
  wire                when_MacArray_l199_215;
  wire                when_MacArray_l199_216;
  reg        [9:0]    _zz_when_MacArray_l249_18;
  reg                 _zz_when_MacArray_l249_19;
  wire                when_MacArray_l211_6;
  wire                when_MacArray_l212_6;
  wire                when_MacArray_l213_6;
  wire                when_MacArray_l214_6;
  wire                when_MacArray_l215_6;
  wire                when_MacArray_l216_6;
  wire                when_MacArray_l217_6;
  wire                when_MacArray_l218_6;
  wire                when_MacArray_l219_6;
  wire                when_MacArray_l220_6;
  wire                when_MacArray_l221_6;
  wire                when_MacArray_l222_6;
  wire                when_MacArray_l223_6;
  wire                when_MacArray_l224_6;
  wire                when_MacArray_l225_6;
  wire                when_MacArray_l226_6;
  wire                when_MacArray_l227_6;
  wire                when_MacArray_l228_6;
  wire                when_MacArray_l229_6;
  wire                when_MacArray_l230_6;
  wire                when_MacArray_l231_6;
  wire                when_MacArray_l232_6;
  wire                when_MacArray_l233_6;
  wire                when_MacArray_l234_6;
  wire                when_MacArray_l235_6;
  wire                when_MacArray_l236_6;
  wire                when_MacArray_l237_6;
  wire                when_MacArray_l238_6;
  wire                when_MacArray_l239_6;
  wire                when_MacArray_l240_6;
  wire                when_MacArray_l241_6;
  wire       [10:0]   _zz_when_MacArray_l249_20;
  wire                when_MacArray_l249_6;
  wire       [6:0]    _zz_when_MacArray_l255_6;
  reg        [9:0]    _zz_when_Fp16Ops_l68_29;
  wire                when_MacArray_l255_6;
  wire                when_MacArray_l257_6;
  reg        [15:0]   _zz_dequant_fp16_6;
  wire                _zz_dequant_fp16_6_1;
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
  reg        [9:0]    _zz_dequant_fp16_6_2;
  wire                when_Fp16Ops_l120_14;
  wire                when_Fp16Ops_l122_14;
  wire                when_Fp16Ops_l70_14;
  wire                when_Fp16Ops_l72_14;
  wire                when_Fp16Ops_l74_14;
  reg        [15:0]   _zz_when_Fp16Ops_l68_30;
  wire                _zz_when_MacArray_l199_14;
  wire       [31:0]   _zz_when_MacArray_l199_15;
  wire                when_MacArray_l192_7;
  reg        [4:0]    _zz_when_MacArray_l211_7;
  wire                when_MacArray_l199_217;
  wire                when_MacArray_l199_218;
  wire                when_MacArray_l199_219;
  wire                when_MacArray_l199_220;
  wire                when_MacArray_l199_221;
  wire                when_MacArray_l199_222;
  wire                when_MacArray_l199_223;
  wire                when_MacArray_l199_224;
  wire                when_MacArray_l199_225;
  wire                when_MacArray_l199_226;
  wire                when_MacArray_l199_227;
  wire                when_MacArray_l199_228;
  wire                when_MacArray_l199_229;
  wire                when_MacArray_l199_230;
  wire                when_MacArray_l199_231;
  wire                when_MacArray_l199_232;
  wire                when_MacArray_l199_233;
  wire                when_MacArray_l199_234;
  wire                when_MacArray_l199_235;
  wire                when_MacArray_l199_236;
  wire                when_MacArray_l199_237;
  wire                when_MacArray_l199_238;
  wire                when_MacArray_l199_239;
  wire                when_MacArray_l199_240;
  wire                when_MacArray_l199_241;
  wire                when_MacArray_l199_242;
  wire                when_MacArray_l199_243;
  wire                when_MacArray_l199_244;
  wire                when_MacArray_l199_245;
  wire                when_MacArray_l199_246;
  wire                when_MacArray_l199_247;
  reg        [9:0]    _zz_when_MacArray_l249_21;
  reg                 _zz_when_MacArray_l249_22;
  wire                when_MacArray_l211_7;
  wire                when_MacArray_l212_7;
  wire                when_MacArray_l213_7;
  wire                when_MacArray_l214_7;
  wire                when_MacArray_l215_7;
  wire                when_MacArray_l216_7;
  wire                when_MacArray_l217_7;
  wire                when_MacArray_l218_7;
  wire                when_MacArray_l219_7;
  wire                when_MacArray_l220_7;
  wire                when_MacArray_l221_7;
  wire                when_MacArray_l222_7;
  wire                when_MacArray_l223_7;
  wire                when_MacArray_l224_7;
  wire                when_MacArray_l225_7;
  wire                when_MacArray_l226_7;
  wire                when_MacArray_l227_7;
  wire                when_MacArray_l228_7;
  wire                when_MacArray_l229_7;
  wire                when_MacArray_l230_7;
  wire                when_MacArray_l231_7;
  wire                when_MacArray_l232_7;
  wire                when_MacArray_l233_7;
  wire                when_MacArray_l234_7;
  wire                when_MacArray_l235_7;
  wire                when_MacArray_l236_7;
  wire                when_MacArray_l237_7;
  wire                when_MacArray_l238_7;
  wire                when_MacArray_l239_7;
  wire                when_MacArray_l240_7;
  wire                when_MacArray_l241_7;
  wire       [10:0]   _zz_when_MacArray_l249_23;
  wire                when_MacArray_l249_7;
  wire       [6:0]    _zz_when_MacArray_l255_7;
  reg        [9:0]    _zz_when_Fp16Ops_l68_31;
  wire                when_MacArray_l255_7;
  wire                when_MacArray_l257_7;
  reg        [15:0]   _zz_dequant_fp16_7;
  wire                _zz_dequant_fp16_7_1;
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
  reg        [9:0]    _zz_dequant_fp16_7_2;
  wire                when_Fp16Ops_l120_15;
  wire                when_Fp16Ops_l122_15;
  wire                when_Fp16Ops_l70_15;
  wire                when_Fp16Ops_l72_15;
  wire                when_Fp16Ops_l74_15;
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
  wire                when_MacArray_l299;
  wire                when_MacArray_l313;
  wire                when_MacArray_l316;
  reg        [15:0]   _zz_accum_fp_0;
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
  reg        [9:0]    _zz_accum_fp_0_1;
  wire                when_Fp16Ops_l294_7;
  wire                when_Fp16Ops_l296_7;
  wire                when_Fp16Ops_l162_7;
  wire                when_Fp16Ops_l172_7;
  wire                when_MacArray_l316_1;
  reg        [15:0]   _zz_accum_fp_1;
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
  reg        [9:0]    _zz_accum_fp_1_1;
  wire                when_Fp16Ops_l294_8;
  wire                when_Fp16Ops_l296_8;
  wire                when_Fp16Ops_l162_8;
  wire                when_Fp16Ops_l172_8;
  wire                when_MacArray_l316_2;
  reg        [15:0]   _zz_accum_fp_2;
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
  reg        [9:0]    _zz_accum_fp_2_1;
  wire                when_Fp16Ops_l294_9;
  wire                when_Fp16Ops_l296_9;
  wire                when_Fp16Ops_l162_9;
  wire                when_Fp16Ops_l172_9;
  wire                when_MacArray_l316_3;
  reg        [15:0]   _zz_accum_fp_3;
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
  reg        [9:0]    _zz_accum_fp_3_1;
  wire                when_Fp16Ops_l294_10;
  wire                when_Fp16Ops_l296_10;
  wire                when_Fp16Ops_l162_10;
  wire                when_Fp16Ops_l172_10;
  wire                when_MacArray_l316_4;
  reg        [15:0]   _zz_accum_fp_4;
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
  reg        [9:0]    _zz_accum_fp_4_1;
  wire                when_Fp16Ops_l294_11;
  wire                when_Fp16Ops_l296_11;
  wire                when_Fp16Ops_l162_11;
  wire                when_Fp16Ops_l172_11;
  wire                when_MacArray_l316_5;
  reg        [15:0]   _zz_accum_fp_5;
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
  reg        [9:0]    _zz_accum_fp_5_1;
  wire                when_Fp16Ops_l294_12;
  wire                when_Fp16Ops_l296_12;
  wire                when_Fp16Ops_l162_12;
  wire                when_Fp16Ops_l172_12;
  wire                when_MacArray_l316_6;
  reg        [15:0]   _zz_accum_fp_6;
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
  reg        [9:0]    _zz_accum_fp_6_1;
  wire                when_Fp16Ops_l294_13;
  wire                when_Fp16Ops_l296_13;
  wire                when_Fp16Ops_l162_13;
  wire                when_Fp16Ops_l172_13;
  wire                when_MacArray_l316_7;
  reg        [15:0]   _zz_accum_fp_7;
  wire                _zz_when_Fp16Ops_l163_28;
  wire                _zz_when_Fp16Ops_l163_29;
  wire       [4:0]    _zz_when_Fp16Ops_l203_55;
  wire       [4:0]    _zz_when_Fp16Ops_l203_56;
  wire                when_Fp16Ops_l174_14;
  wire                when_Fp16Ops_l176_14;
  wire                when_Fp16Ops_l168_14;
  wire                when_Fp16Ops_l170_14;
  wire                when_Fp16Ops_l160_14;
  wire                when_Fp16Ops_l163_14;
  wire       [10:0]   _zz_when_Fp16Ops_l214_55;
  wire       [10:0]   _zz_when_Fp16Ops_l214_56;
  wire                _zz_when_Fp16Ops_l214_57;
  wire                _zz_when_Fp16Ops_l214_58;
  wire       [4:0]    _zz_when_Fp16Ops_l203_57;
  wire       [4:0]    _zz_when_Fp16Ops_l203_58;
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
  wire       [7:0]    _zz_when_Fp16Ops_l294_13;
  reg        [9:0]    _zz_accum_fp_7_1;
  wire                when_Fp16Ops_l294_14;
  wire                when_Fp16Ops_l296_14;
  wire                when_Fp16Ops_l162_14;
  wire                when_Fp16Ops_l172_14;
  wire                when_MacArray_l346;
  wire                when_MacArray_l346_1;
  wire                when_MacArray_l346_2;
  wire                when_MacArray_l346_3;
  wire                when_MacArray_l346_4;
  wire                when_MacArray_l346_5;
  wire                when_MacArray_l346_6;
  wire                when_MacArray_l346_7;
  wire                when_MacArray_l353;

  assign _zz__zz_dot_int_0 = lat_weights[3 : 0];
  assign _zz__zz_dot_int_0_1 = lat_weights[7 : 4];
  assign _zz__zz_dot_int_0_2 = lat_weights[11 : 8];
  assign _zz__zz_dot_int_0_3 = lat_weights[15 : 12];
  assign _zz__zz_dot_int_0_4 = lat_weights[19 : 16];
  assign _zz__zz_dot_int_0_5 = lat_weights[23 : 20];
  assign _zz__zz_dot_int_0_6 = lat_weights[27 : 24];
  assign _zz__zz_dot_int_0_7 = lat_weights[31 : 28];
  assign _zz_dot_int_0_8 = ($signed(_zz_dot_int_0_9) + $signed(_zz_dot_int_0_28));
  assign _zz_dot_int_0_9 = ($signed(_zz_dot_int_0_10) + $signed(_zz_dot_int_0_19));
  assign _zz_dot_int_0_10 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_0_11 : _zz_dot_int_0_15);
  assign _zz_dot_int_0_12 = ($signed(_zz_dot_int_0) * $signed(_zz_dot_int_0_13));
  assign _zz_dot_int_0_11 = _zz_dot_int_0_12[31:0];
  assign _zz_dot_int_0_14 = lat_acts[7 : 0];
  assign _zz_dot_int_0_13 = {{24{_zz_dot_int_0_14[7]}}, _zz_dot_int_0_14};
  assign _zz_dot_int_0_16 = ($signed(_zz_dot_int_0) * $signed(_zz_dot_int_0_17));
  assign _zz_dot_int_0_15 = _zz_dot_int_0_16[31:0];
  assign _zz_dot_int_0_18 = lat_acts[3 : 0];
  assign _zz_dot_int_0_17 = {{28{_zz_dot_int_0_18[3]}}, _zz_dot_int_0_18};
  assign _zz_dot_int_0_19 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_0_20 : _zz_dot_int_0_24);
  assign _zz_dot_int_0_21 = ($signed(_zz_dot_int_0_1) * $signed(_zz_dot_int_0_22));
  assign _zz_dot_int_0_20 = _zz_dot_int_0_21[31:0];
  assign _zz_dot_int_0_23 = lat_acts[15 : 8];
  assign _zz_dot_int_0_22 = {{24{_zz_dot_int_0_23[7]}}, _zz_dot_int_0_23};
  assign _zz_dot_int_0_25 = ($signed(_zz_dot_int_0_1) * $signed(_zz_dot_int_0_26));
  assign _zz_dot_int_0_24 = _zz_dot_int_0_25[31:0];
  assign _zz_dot_int_0_27 = lat_acts[7 : 4];
  assign _zz_dot_int_0_26 = {{28{_zz_dot_int_0_27[3]}}, _zz_dot_int_0_27};
  assign _zz_dot_int_0_28 = ($signed(_zz_dot_int_0_29) + $signed(_zz_dot_int_0_38));
  assign _zz_dot_int_0_29 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_0_30 : _zz_dot_int_0_34);
  assign _zz_dot_int_0_31 = ($signed(_zz_dot_int_0_2) * $signed(_zz_dot_int_0_32));
  assign _zz_dot_int_0_30 = _zz_dot_int_0_31[31:0];
  assign _zz_dot_int_0_33 = lat_acts[23 : 16];
  assign _zz_dot_int_0_32 = {{24{_zz_dot_int_0_33[7]}}, _zz_dot_int_0_33};
  assign _zz_dot_int_0_35 = ($signed(_zz_dot_int_0_2) * $signed(_zz_dot_int_0_36));
  assign _zz_dot_int_0_34 = _zz_dot_int_0_35[31:0];
  assign _zz_dot_int_0_37 = lat_acts[11 : 8];
  assign _zz_dot_int_0_36 = {{28{_zz_dot_int_0_37[3]}}, _zz_dot_int_0_37};
  assign _zz_dot_int_0_38 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_0_39 : _zz_dot_int_0_43);
  assign _zz_dot_int_0_40 = ($signed(_zz_dot_int_0_3) * $signed(_zz_dot_int_0_41));
  assign _zz_dot_int_0_39 = _zz_dot_int_0_40[31:0];
  assign _zz_dot_int_0_42 = lat_acts[31 : 24];
  assign _zz_dot_int_0_41 = {{24{_zz_dot_int_0_42[7]}}, _zz_dot_int_0_42};
  assign _zz_dot_int_0_44 = ($signed(_zz_dot_int_0_3) * $signed(_zz_dot_int_0_45));
  assign _zz_dot_int_0_43 = _zz_dot_int_0_44[31:0];
  assign _zz_dot_int_0_46 = lat_acts[15 : 12];
  assign _zz_dot_int_0_45 = {{28{_zz_dot_int_0_46[3]}}, _zz_dot_int_0_46};
  assign _zz_dot_int_0_47 = ($signed(_zz_dot_int_0_48) + $signed(_zz_dot_int_0_67));
  assign _zz_dot_int_0_48 = ($signed(_zz_dot_int_0_49) + $signed(_zz_dot_int_0_58));
  assign _zz_dot_int_0_49 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_0_50 : _zz_dot_int_0_54);
  assign _zz_dot_int_0_51 = ($signed(_zz_dot_int_0_4) * $signed(_zz_dot_int_0_52));
  assign _zz_dot_int_0_50 = _zz_dot_int_0_51[31:0];
  assign _zz_dot_int_0_53 = lat_acts[39 : 32];
  assign _zz_dot_int_0_52 = {{24{_zz_dot_int_0_53[7]}}, _zz_dot_int_0_53};
  assign _zz_dot_int_0_55 = ($signed(_zz_dot_int_0_4) * $signed(_zz_dot_int_0_56));
  assign _zz_dot_int_0_54 = _zz_dot_int_0_55[31:0];
  assign _zz_dot_int_0_57 = lat_acts[19 : 16];
  assign _zz_dot_int_0_56 = {{28{_zz_dot_int_0_57[3]}}, _zz_dot_int_0_57};
  assign _zz_dot_int_0_58 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_0_59 : _zz_dot_int_0_63);
  assign _zz_dot_int_0_60 = ($signed(_zz_dot_int_0_5) * $signed(_zz_dot_int_0_61));
  assign _zz_dot_int_0_59 = _zz_dot_int_0_60[31:0];
  assign _zz_dot_int_0_62 = lat_acts[47 : 40];
  assign _zz_dot_int_0_61 = {{24{_zz_dot_int_0_62[7]}}, _zz_dot_int_0_62};
  assign _zz_dot_int_0_64 = ($signed(_zz_dot_int_0_5) * $signed(_zz_dot_int_0_65));
  assign _zz_dot_int_0_63 = _zz_dot_int_0_64[31:0];
  assign _zz_dot_int_0_66 = lat_acts[23 : 20];
  assign _zz_dot_int_0_65 = {{28{_zz_dot_int_0_66[3]}}, _zz_dot_int_0_66};
  assign _zz_dot_int_0_67 = ($signed(_zz_dot_int_0_68) + $signed(_zz_dot_int_0_77));
  assign _zz_dot_int_0_68 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_0_69 : _zz_dot_int_0_73);
  assign _zz_dot_int_0_70 = ($signed(_zz_dot_int_0_6) * $signed(_zz_dot_int_0_71));
  assign _zz_dot_int_0_69 = _zz_dot_int_0_70[31:0];
  assign _zz_dot_int_0_72 = lat_acts[55 : 48];
  assign _zz_dot_int_0_71 = {{24{_zz_dot_int_0_72[7]}}, _zz_dot_int_0_72};
  assign _zz_dot_int_0_74 = ($signed(_zz_dot_int_0_6) * $signed(_zz_dot_int_0_75));
  assign _zz_dot_int_0_73 = _zz_dot_int_0_74[31:0];
  assign _zz_dot_int_0_76 = lat_acts[27 : 24];
  assign _zz_dot_int_0_75 = {{28{_zz_dot_int_0_76[3]}}, _zz_dot_int_0_76};
  assign _zz_dot_int_0_77 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_0_78 : _zz_dot_int_0_82);
  assign _zz_dot_int_0_79 = ($signed(_zz_dot_int_0_7) * $signed(_zz_dot_int_0_80));
  assign _zz_dot_int_0_78 = _zz_dot_int_0_79[31:0];
  assign _zz_dot_int_0_81 = lat_acts[63 : 56];
  assign _zz_dot_int_0_80 = {{24{_zz_dot_int_0_81[7]}}, _zz_dot_int_0_81};
  assign _zz_dot_int_0_83 = ($signed(_zz_dot_int_0_7) * $signed(_zz_dot_int_0_84));
  assign _zz_dot_int_0_82 = _zz_dot_int_0_83[31:0];
  assign _zz_dot_int_0_85 = lat_acts[31 : 28];
  assign _zz_dot_int_0_84 = {{28{_zz_dot_int_0_85[3]}}, _zz_dot_int_0_85};
  assign _zz__zz_dot_int_1 = lat_weights[35 : 32];
  assign _zz__zz_dot_int_1_1 = lat_weights[39 : 36];
  assign _zz__zz_dot_int_1_2 = lat_weights[43 : 40];
  assign _zz__zz_dot_int_1_3 = lat_weights[47 : 44];
  assign _zz__zz_dot_int_1_4 = lat_weights[51 : 48];
  assign _zz__zz_dot_int_1_5 = lat_weights[55 : 52];
  assign _zz__zz_dot_int_1_6 = lat_weights[59 : 56];
  assign _zz__zz_dot_int_1_7 = lat_weights[63 : 60];
  assign _zz_dot_int_1_8 = ($signed(_zz_dot_int_1_9) + $signed(_zz_dot_int_1_28));
  assign _zz_dot_int_1_9 = ($signed(_zz_dot_int_1_10) + $signed(_zz_dot_int_1_19));
  assign _zz_dot_int_1_10 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_1_11 : _zz_dot_int_1_15);
  assign _zz_dot_int_1_12 = ($signed(_zz_dot_int_1) * $signed(_zz_dot_int_1_13));
  assign _zz_dot_int_1_11 = _zz_dot_int_1_12[31:0];
  assign _zz_dot_int_1_14 = lat_acts[7 : 0];
  assign _zz_dot_int_1_13 = {{24{_zz_dot_int_1_14[7]}}, _zz_dot_int_1_14};
  assign _zz_dot_int_1_16 = ($signed(_zz_dot_int_1) * $signed(_zz_dot_int_1_17));
  assign _zz_dot_int_1_15 = _zz_dot_int_1_16[31:0];
  assign _zz_dot_int_1_18 = lat_acts[3 : 0];
  assign _zz_dot_int_1_17 = {{28{_zz_dot_int_1_18[3]}}, _zz_dot_int_1_18};
  assign _zz_dot_int_1_19 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_1_20 : _zz_dot_int_1_24);
  assign _zz_dot_int_1_21 = ($signed(_zz_dot_int_1_1) * $signed(_zz_dot_int_1_22));
  assign _zz_dot_int_1_20 = _zz_dot_int_1_21[31:0];
  assign _zz_dot_int_1_23 = lat_acts[15 : 8];
  assign _zz_dot_int_1_22 = {{24{_zz_dot_int_1_23[7]}}, _zz_dot_int_1_23};
  assign _zz_dot_int_1_25 = ($signed(_zz_dot_int_1_1) * $signed(_zz_dot_int_1_26));
  assign _zz_dot_int_1_24 = _zz_dot_int_1_25[31:0];
  assign _zz_dot_int_1_27 = lat_acts[7 : 4];
  assign _zz_dot_int_1_26 = {{28{_zz_dot_int_1_27[3]}}, _zz_dot_int_1_27};
  assign _zz_dot_int_1_28 = ($signed(_zz_dot_int_1_29) + $signed(_zz_dot_int_1_38));
  assign _zz_dot_int_1_29 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_1_30 : _zz_dot_int_1_34);
  assign _zz_dot_int_1_31 = ($signed(_zz_dot_int_1_2) * $signed(_zz_dot_int_1_32));
  assign _zz_dot_int_1_30 = _zz_dot_int_1_31[31:0];
  assign _zz_dot_int_1_33 = lat_acts[23 : 16];
  assign _zz_dot_int_1_32 = {{24{_zz_dot_int_1_33[7]}}, _zz_dot_int_1_33};
  assign _zz_dot_int_1_35 = ($signed(_zz_dot_int_1_2) * $signed(_zz_dot_int_1_36));
  assign _zz_dot_int_1_34 = _zz_dot_int_1_35[31:0];
  assign _zz_dot_int_1_37 = lat_acts[11 : 8];
  assign _zz_dot_int_1_36 = {{28{_zz_dot_int_1_37[3]}}, _zz_dot_int_1_37};
  assign _zz_dot_int_1_38 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_1_39 : _zz_dot_int_1_43);
  assign _zz_dot_int_1_40 = ($signed(_zz_dot_int_1_3) * $signed(_zz_dot_int_1_41));
  assign _zz_dot_int_1_39 = _zz_dot_int_1_40[31:0];
  assign _zz_dot_int_1_42 = lat_acts[31 : 24];
  assign _zz_dot_int_1_41 = {{24{_zz_dot_int_1_42[7]}}, _zz_dot_int_1_42};
  assign _zz_dot_int_1_44 = ($signed(_zz_dot_int_1_3) * $signed(_zz_dot_int_1_45));
  assign _zz_dot_int_1_43 = _zz_dot_int_1_44[31:0];
  assign _zz_dot_int_1_46 = lat_acts[15 : 12];
  assign _zz_dot_int_1_45 = {{28{_zz_dot_int_1_46[3]}}, _zz_dot_int_1_46};
  assign _zz_dot_int_1_47 = ($signed(_zz_dot_int_1_48) + $signed(_zz_dot_int_1_67));
  assign _zz_dot_int_1_48 = ($signed(_zz_dot_int_1_49) + $signed(_zz_dot_int_1_58));
  assign _zz_dot_int_1_49 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_1_50 : _zz_dot_int_1_54);
  assign _zz_dot_int_1_51 = ($signed(_zz_dot_int_1_4) * $signed(_zz_dot_int_1_52));
  assign _zz_dot_int_1_50 = _zz_dot_int_1_51[31:0];
  assign _zz_dot_int_1_53 = lat_acts[39 : 32];
  assign _zz_dot_int_1_52 = {{24{_zz_dot_int_1_53[7]}}, _zz_dot_int_1_53};
  assign _zz_dot_int_1_55 = ($signed(_zz_dot_int_1_4) * $signed(_zz_dot_int_1_56));
  assign _zz_dot_int_1_54 = _zz_dot_int_1_55[31:0];
  assign _zz_dot_int_1_57 = lat_acts[19 : 16];
  assign _zz_dot_int_1_56 = {{28{_zz_dot_int_1_57[3]}}, _zz_dot_int_1_57};
  assign _zz_dot_int_1_58 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_1_59 : _zz_dot_int_1_63);
  assign _zz_dot_int_1_60 = ($signed(_zz_dot_int_1_5) * $signed(_zz_dot_int_1_61));
  assign _zz_dot_int_1_59 = _zz_dot_int_1_60[31:0];
  assign _zz_dot_int_1_62 = lat_acts[47 : 40];
  assign _zz_dot_int_1_61 = {{24{_zz_dot_int_1_62[7]}}, _zz_dot_int_1_62};
  assign _zz_dot_int_1_64 = ($signed(_zz_dot_int_1_5) * $signed(_zz_dot_int_1_65));
  assign _zz_dot_int_1_63 = _zz_dot_int_1_64[31:0];
  assign _zz_dot_int_1_66 = lat_acts[23 : 20];
  assign _zz_dot_int_1_65 = {{28{_zz_dot_int_1_66[3]}}, _zz_dot_int_1_66};
  assign _zz_dot_int_1_67 = ($signed(_zz_dot_int_1_68) + $signed(_zz_dot_int_1_77));
  assign _zz_dot_int_1_68 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_1_69 : _zz_dot_int_1_73);
  assign _zz_dot_int_1_70 = ($signed(_zz_dot_int_1_6) * $signed(_zz_dot_int_1_71));
  assign _zz_dot_int_1_69 = _zz_dot_int_1_70[31:0];
  assign _zz_dot_int_1_72 = lat_acts[55 : 48];
  assign _zz_dot_int_1_71 = {{24{_zz_dot_int_1_72[7]}}, _zz_dot_int_1_72};
  assign _zz_dot_int_1_74 = ($signed(_zz_dot_int_1_6) * $signed(_zz_dot_int_1_75));
  assign _zz_dot_int_1_73 = _zz_dot_int_1_74[31:0];
  assign _zz_dot_int_1_76 = lat_acts[27 : 24];
  assign _zz_dot_int_1_75 = {{28{_zz_dot_int_1_76[3]}}, _zz_dot_int_1_76};
  assign _zz_dot_int_1_77 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_1_78 : _zz_dot_int_1_82);
  assign _zz_dot_int_1_79 = ($signed(_zz_dot_int_1_7) * $signed(_zz_dot_int_1_80));
  assign _zz_dot_int_1_78 = _zz_dot_int_1_79[31:0];
  assign _zz_dot_int_1_81 = lat_acts[63 : 56];
  assign _zz_dot_int_1_80 = {{24{_zz_dot_int_1_81[7]}}, _zz_dot_int_1_81};
  assign _zz_dot_int_1_83 = ($signed(_zz_dot_int_1_7) * $signed(_zz_dot_int_1_84));
  assign _zz_dot_int_1_82 = _zz_dot_int_1_83[31:0];
  assign _zz_dot_int_1_85 = lat_acts[31 : 28];
  assign _zz_dot_int_1_84 = {{28{_zz_dot_int_1_85[3]}}, _zz_dot_int_1_85};
  assign _zz__zz_dot_int_2 = lat_weights[67 : 64];
  assign _zz__zz_dot_int_2_1 = lat_weights[71 : 68];
  assign _zz__zz_dot_int_2_2 = lat_weights[75 : 72];
  assign _zz__zz_dot_int_2_3 = lat_weights[79 : 76];
  assign _zz__zz_dot_int_2_4 = lat_weights[83 : 80];
  assign _zz__zz_dot_int_2_5 = lat_weights[87 : 84];
  assign _zz__zz_dot_int_2_6 = lat_weights[91 : 88];
  assign _zz__zz_dot_int_2_7 = lat_weights[95 : 92];
  assign _zz_dot_int_2_8 = ($signed(_zz_dot_int_2_9) + $signed(_zz_dot_int_2_28));
  assign _zz_dot_int_2_9 = ($signed(_zz_dot_int_2_10) + $signed(_zz_dot_int_2_19));
  assign _zz_dot_int_2_10 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_2_11 : _zz_dot_int_2_15);
  assign _zz_dot_int_2_12 = ($signed(_zz_dot_int_2) * $signed(_zz_dot_int_2_13));
  assign _zz_dot_int_2_11 = _zz_dot_int_2_12[31:0];
  assign _zz_dot_int_2_14 = lat_acts[7 : 0];
  assign _zz_dot_int_2_13 = {{24{_zz_dot_int_2_14[7]}}, _zz_dot_int_2_14};
  assign _zz_dot_int_2_16 = ($signed(_zz_dot_int_2) * $signed(_zz_dot_int_2_17));
  assign _zz_dot_int_2_15 = _zz_dot_int_2_16[31:0];
  assign _zz_dot_int_2_18 = lat_acts[3 : 0];
  assign _zz_dot_int_2_17 = {{28{_zz_dot_int_2_18[3]}}, _zz_dot_int_2_18};
  assign _zz_dot_int_2_19 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_2_20 : _zz_dot_int_2_24);
  assign _zz_dot_int_2_21 = ($signed(_zz_dot_int_2_1) * $signed(_zz_dot_int_2_22));
  assign _zz_dot_int_2_20 = _zz_dot_int_2_21[31:0];
  assign _zz_dot_int_2_23 = lat_acts[15 : 8];
  assign _zz_dot_int_2_22 = {{24{_zz_dot_int_2_23[7]}}, _zz_dot_int_2_23};
  assign _zz_dot_int_2_25 = ($signed(_zz_dot_int_2_1) * $signed(_zz_dot_int_2_26));
  assign _zz_dot_int_2_24 = _zz_dot_int_2_25[31:0];
  assign _zz_dot_int_2_27 = lat_acts[7 : 4];
  assign _zz_dot_int_2_26 = {{28{_zz_dot_int_2_27[3]}}, _zz_dot_int_2_27};
  assign _zz_dot_int_2_28 = ($signed(_zz_dot_int_2_29) + $signed(_zz_dot_int_2_38));
  assign _zz_dot_int_2_29 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_2_30 : _zz_dot_int_2_34);
  assign _zz_dot_int_2_31 = ($signed(_zz_dot_int_2_2) * $signed(_zz_dot_int_2_32));
  assign _zz_dot_int_2_30 = _zz_dot_int_2_31[31:0];
  assign _zz_dot_int_2_33 = lat_acts[23 : 16];
  assign _zz_dot_int_2_32 = {{24{_zz_dot_int_2_33[7]}}, _zz_dot_int_2_33};
  assign _zz_dot_int_2_35 = ($signed(_zz_dot_int_2_2) * $signed(_zz_dot_int_2_36));
  assign _zz_dot_int_2_34 = _zz_dot_int_2_35[31:0];
  assign _zz_dot_int_2_37 = lat_acts[11 : 8];
  assign _zz_dot_int_2_36 = {{28{_zz_dot_int_2_37[3]}}, _zz_dot_int_2_37};
  assign _zz_dot_int_2_38 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_2_39 : _zz_dot_int_2_43);
  assign _zz_dot_int_2_40 = ($signed(_zz_dot_int_2_3) * $signed(_zz_dot_int_2_41));
  assign _zz_dot_int_2_39 = _zz_dot_int_2_40[31:0];
  assign _zz_dot_int_2_42 = lat_acts[31 : 24];
  assign _zz_dot_int_2_41 = {{24{_zz_dot_int_2_42[7]}}, _zz_dot_int_2_42};
  assign _zz_dot_int_2_44 = ($signed(_zz_dot_int_2_3) * $signed(_zz_dot_int_2_45));
  assign _zz_dot_int_2_43 = _zz_dot_int_2_44[31:0];
  assign _zz_dot_int_2_46 = lat_acts[15 : 12];
  assign _zz_dot_int_2_45 = {{28{_zz_dot_int_2_46[3]}}, _zz_dot_int_2_46};
  assign _zz_dot_int_2_47 = ($signed(_zz_dot_int_2_48) + $signed(_zz_dot_int_2_67));
  assign _zz_dot_int_2_48 = ($signed(_zz_dot_int_2_49) + $signed(_zz_dot_int_2_58));
  assign _zz_dot_int_2_49 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_2_50 : _zz_dot_int_2_54);
  assign _zz_dot_int_2_51 = ($signed(_zz_dot_int_2_4) * $signed(_zz_dot_int_2_52));
  assign _zz_dot_int_2_50 = _zz_dot_int_2_51[31:0];
  assign _zz_dot_int_2_53 = lat_acts[39 : 32];
  assign _zz_dot_int_2_52 = {{24{_zz_dot_int_2_53[7]}}, _zz_dot_int_2_53};
  assign _zz_dot_int_2_55 = ($signed(_zz_dot_int_2_4) * $signed(_zz_dot_int_2_56));
  assign _zz_dot_int_2_54 = _zz_dot_int_2_55[31:0];
  assign _zz_dot_int_2_57 = lat_acts[19 : 16];
  assign _zz_dot_int_2_56 = {{28{_zz_dot_int_2_57[3]}}, _zz_dot_int_2_57};
  assign _zz_dot_int_2_58 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_2_59 : _zz_dot_int_2_63);
  assign _zz_dot_int_2_60 = ($signed(_zz_dot_int_2_5) * $signed(_zz_dot_int_2_61));
  assign _zz_dot_int_2_59 = _zz_dot_int_2_60[31:0];
  assign _zz_dot_int_2_62 = lat_acts[47 : 40];
  assign _zz_dot_int_2_61 = {{24{_zz_dot_int_2_62[7]}}, _zz_dot_int_2_62};
  assign _zz_dot_int_2_64 = ($signed(_zz_dot_int_2_5) * $signed(_zz_dot_int_2_65));
  assign _zz_dot_int_2_63 = _zz_dot_int_2_64[31:0];
  assign _zz_dot_int_2_66 = lat_acts[23 : 20];
  assign _zz_dot_int_2_65 = {{28{_zz_dot_int_2_66[3]}}, _zz_dot_int_2_66};
  assign _zz_dot_int_2_67 = ($signed(_zz_dot_int_2_68) + $signed(_zz_dot_int_2_77));
  assign _zz_dot_int_2_68 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_2_69 : _zz_dot_int_2_73);
  assign _zz_dot_int_2_70 = ($signed(_zz_dot_int_2_6) * $signed(_zz_dot_int_2_71));
  assign _zz_dot_int_2_69 = _zz_dot_int_2_70[31:0];
  assign _zz_dot_int_2_72 = lat_acts[55 : 48];
  assign _zz_dot_int_2_71 = {{24{_zz_dot_int_2_72[7]}}, _zz_dot_int_2_72};
  assign _zz_dot_int_2_74 = ($signed(_zz_dot_int_2_6) * $signed(_zz_dot_int_2_75));
  assign _zz_dot_int_2_73 = _zz_dot_int_2_74[31:0];
  assign _zz_dot_int_2_76 = lat_acts[27 : 24];
  assign _zz_dot_int_2_75 = {{28{_zz_dot_int_2_76[3]}}, _zz_dot_int_2_76};
  assign _zz_dot_int_2_77 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_2_78 : _zz_dot_int_2_82);
  assign _zz_dot_int_2_79 = ($signed(_zz_dot_int_2_7) * $signed(_zz_dot_int_2_80));
  assign _zz_dot_int_2_78 = _zz_dot_int_2_79[31:0];
  assign _zz_dot_int_2_81 = lat_acts[63 : 56];
  assign _zz_dot_int_2_80 = {{24{_zz_dot_int_2_81[7]}}, _zz_dot_int_2_81};
  assign _zz_dot_int_2_83 = ($signed(_zz_dot_int_2_7) * $signed(_zz_dot_int_2_84));
  assign _zz_dot_int_2_82 = _zz_dot_int_2_83[31:0];
  assign _zz_dot_int_2_85 = lat_acts[31 : 28];
  assign _zz_dot_int_2_84 = {{28{_zz_dot_int_2_85[3]}}, _zz_dot_int_2_85};
  assign _zz__zz_dot_int_3 = lat_weights[99 : 96];
  assign _zz__zz_dot_int_3_1 = lat_weights[103 : 100];
  assign _zz__zz_dot_int_3_2 = lat_weights[107 : 104];
  assign _zz__zz_dot_int_3_3 = lat_weights[111 : 108];
  assign _zz__zz_dot_int_3_4 = lat_weights[115 : 112];
  assign _zz__zz_dot_int_3_5 = lat_weights[119 : 116];
  assign _zz__zz_dot_int_3_6 = lat_weights[123 : 120];
  assign _zz__zz_dot_int_3_7 = lat_weights[127 : 124];
  assign _zz_dot_int_3_8 = ($signed(_zz_dot_int_3_9) + $signed(_zz_dot_int_3_28));
  assign _zz_dot_int_3_9 = ($signed(_zz_dot_int_3_10) + $signed(_zz_dot_int_3_19));
  assign _zz_dot_int_3_10 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_3_11 : _zz_dot_int_3_15);
  assign _zz_dot_int_3_12 = ($signed(_zz_dot_int_3) * $signed(_zz_dot_int_3_13));
  assign _zz_dot_int_3_11 = _zz_dot_int_3_12[31:0];
  assign _zz_dot_int_3_14 = lat_acts[7 : 0];
  assign _zz_dot_int_3_13 = {{24{_zz_dot_int_3_14[7]}}, _zz_dot_int_3_14};
  assign _zz_dot_int_3_16 = ($signed(_zz_dot_int_3) * $signed(_zz_dot_int_3_17));
  assign _zz_dot_int_3_15 = _zz_dot_int_3_16[31:0];
  assign _zz_dot_int_3_18 = lat_acts[3 : 0];
  assign _zz_dot_int_3_17 = {{28{_zz_dot_int_3_18[3]}}, _zz_dot_int_3_18};
  assign _zz_dot_int_3_19 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_3_20 : _zz_dot_int_3_24);
  assign _zz_dot_int_3_21 = ($signed(_zz_dot_int_3_1) * $signed(_zz_dot_int_3_22));
  assign _zz_dot_int_3_20 = _zz_dot_int_3_21[31:0];
  assign _zz_dot_int_3_23 = lat_acts[15 : 8];
  assign _zz_dot_int_3_22 = {{24{_zz_dot_int_3_23[7]}}, _zz_dot_int_3_23};
  assign _zz_dot_int_3_25 = ($signed(_zz_dot_int_3_1) * $signed(_zz_dot_int_3_26));
  assign _zz_dot_int_3_24 = _zz_dot_int_3_25[31:0];
  assign _zz_dot_int_3_27 = lat_acts[7 : 4];
  assign _zz_dot_int_3_26 = {{28{_zz_dot_int_3_27[3]}}, _zz_dot_int_3_27};
  assign _zz_dot_int_3_28 = ($signed(_zz_dot_int_3_29) + $signed(_zz_dot_int_3_38));
  assign _zz_dot_int_3_29 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_3_30 : _zz_dot_int_3_34);
  assign _zz_dot_int_3_31 = ($signed(_zz_dot_int_3_2) * $signed(_zz_dot_int_3_32));
  assign _zz_dot_int_3_30 = _zz_dot_int_3_31[31:0];
  assign _zz_dot_int_3_33 = lat_acts[23 : 16];
  assign _zz_dot_int_3_32 = {{24{_zz_dot_int_3_33[7]}}, _zz_dot_int_3_33};
  assign _zz_dot_int_3_35 = ($signed(_zz_dot_int_3_2) * $signed(_zz_dot_int_3_36));
  assign _zz_dot_int_3_34 = _zz_dot_int_3_35[31:0];
  assign _zz_dot_int_3_37 = lat_acts[11 : 8];
  assign _zz_dot_int_3_36 = {{28{_zz_dot_int_3_37[3]}}, _zz_dot_int_3_37};
  assign _zz_dot_int_3_38 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_3_39 : _zz_dot_int_3_43);
  assign _zz_dot_int_3_40 = ($signed(_zz_dot_int_3_3) * $signed(_zz_dot_int_3_41));
  assign _zz_dot_int_3_39 = _zz_dot_int_3_40[31:0];
  assign _zz_dot_int_3_42 = lat_acts[31 : 24];
  assign _zz_dot_int_3_41 = {{24{_zz_dot_int_3_42[7]}}, _zz_dot_int_3_42};
  assign _zz_dot_int_3_44 = ($signed(_zz_dot_int_3_3) * $signed(_zz_dot_int_3_45));
  assign _zz_dot_int_3_43 = _zz_dot_int_3_44[31:0];
  assign _zz_dot_int_3_46 = lat_acts[15 : 12];
  assign _zz_dot_int_3_45 = {{28{_zz_dot_int_3_46[3]}}, _zz_dot_int_3_46};
  assign _zz_dot_int_3_47 = ($signed(_zz_dot_int_3_48) + $signed(_zz_dot_int_3_67));
  assign _zz_dot_int_3_48 = ($signed(_zz_dot_int_3_49) + $signed(_zz_dot_int_3_58));
  assign _zz_dot_int_3_49 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_3_50 : _zz_dot_int_3_54);
  assign _zz_dot_int_3_51 = ($signed(_zz_dot_int_3_4) * $signed(_zz_dot_int_3_52));
  assign _zz_dot_int_3_50 = _zz_dot_int_3_51[31:0];
  assign _zz_dot_int_3_53 = lat_acts[39 : 32];
  assign _zz_dot_int_3_52 = {{24{_zz_dot_int_3_53[7]}}, _zz_dot_int_3_53};
  assign _zz_dot_int_3_55 = ($signed(_zz_dot_int_3_4) * $signed(_zz_dot_int_3_56));
  assign _zz_dot_int_3_54 = _zz_dot_int_3_55[31:0];
  assign _zz_dot_int_3_57 = lat_acts[19 : 16];
  assign _zz_dot_int_3_56 = {{28{_zz_dot_int_3_57[3]}}, _zz_dot_int_3_57};
  assign _zz_dot_int_3_58 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_3_59 : _zz_dot_int_3_63);
  assign _zz_dot_int_3_60 = ($signed(_zz_dot_int_3_5) * $signed(_zz_dot_int_3_61));
  assign _zz_dot_int_3_59 = _zz_dot_int_3_60[31:0];
  assign _zz_dot_int_3_62 = lat_acts[47 : 40];
  assign _zz_dot_int_3_61 = {{24{_zz_dot_int_3_62[7]}}, _zz_dot_int_3_62};
  assign _zz_dot_int_3_64 = ($signed(_zz_dot_int_3_5) * $signed(_zz_dot_int_3_65));
  assign _zz_dot_int_3_63 = _zz_dot_int_3_64[31:0];
  assign _zz_dot_int_3_66 = lat_acts[23 : 20];
  assign _zz_dot_int_3_65 = {{28{_zz_dot_int_3_66[3]}}, _zz_dot_int_3_66};
  assign _zz_dot_int_3_67 = ($signed(_zz_dot_int_3_68) + $signed(_zz_dot_int_3_77));
  assign _zz_dot_int_3_68 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_3_69 : _zz_dot_int_3_73);
  assign _zz_dot_int_3_70 = ($signed(_zz_dot_int_3_6) * $signed(_zz_dot_int_3_71));
  assign _zz_dot_int_3_69 = _zz_dot_int_3_70[31:0];
  assign _zz_dot_int_3_72 = lat_acts[55 : 48];
  assign _zz_dot_int_3_71 = {{24{_zz_dot_int_3_72[7]}}, _zz_dot_int_3_72};
  assign _zz_dot_int_3_74 = ($signed(_zz_dot_int_3_6) * $signed(_zz_dot_int_3_75));
  assign _zz_dot_int_3_73 = _zz_dot_int_3_74[31:0];
  assign _zz_dot_int_3_76 = lat_acts[27 : 24];
  assign _zz_dot_int_3_75 = {{28{_zz_dot_int_3_76[3]}}, _zz_dot_int_3_76};
  assign _zz_dot_int_3_77 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_3_78 : _zz_dot_int_3_82);
  assign _zz_dot_int_3_79 = ($signed(_zz_dot_int_3_7) * $signed(_zz_dot_int_3_80));
  assign _zz_dot_int_3_78 = _zz_dot_int_3_79[31:0];
  assign _zz_dot_int_3_81 = lat_acts[63 : 56];
  assign _zz_dot_int_3_80 = {{24{_zz_dot_int_3_81[7]}}, _zz_dot_int_3_81};
  assign _zz_dot_int_3_83 = ($signed(_zz_dot_int_3_7) * $signed(_zz_dot_int_3_84));
  assign _zz_dot_int_3_82 = _zz_dot_int_3_83[31:0];
  assign _zz_dot_int_3_85 = lat_acts[31 : 28];
  assign _zz_dot_int_3_84 = {{28{_zz_dot_int_3_85[3]}}, _zz_dot_int_3_85};
  assign _zz__zz_dot_int_4 = lat_weights[131 : 128];
  assign _zz__zz_dot_int_4_1 = lat_weights[135 : 132];
  assign _zz__zz_dot_int_4_2 = lat_weights[139 : 136];
  assign _zz__zz_dot_int_4_3 = lat_weights[143 : 140];
  assign _zz__zz_dot_int_4_4 = lat_weights[147 : 144];
  assign _zz__zz_dot_int_4_5 = lat_weights[151 : 148];
  assign _zz__zz_dot_int_4_6 = lat_weights[155 : 152];
  assign _zz__zz_dot_int_4_7 = lat_weights[159 : 156];
  assign _zz_dot_int_4_8 = ($signed(_zz_dot_int_4_9) + $signed(_zz_dot_int_4_28));
  assign _zz_dot_int_4_9 = ($signed(_zz_dot_int_4_10) + $signed(_zz_dot_int_4_19));
  assign _zz_dot_int_4_10 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_4_11 : _zz_dot_int_4_15);
  assign _zz_dot_int_4_12 = ($signed(_zz_dot_int_4) * $signed(_zz_dot_int_4_13));
  assign _zz_dot_int_4_11 = _zz_dot_int_4_12[31:0];
  assign _zz_dot_int_4_14 = lat_acts[7 : 0];
  assign _zz_dot_int_4_13 = {{24{_zz_dot_int_4_14[7]}}, _zz_dot_int_4_14};
  assign _zz_dot_int_4_16 = ($signed(_zz_dot_int_4) * $signed(_zz_dot_int_4_17));
  assign _zz_dot_int_4_15 = _zz_dot_int_4_16[31:0];
  assign _zz_dot_int_4_18 = lat_acts[3 : 0];
  assign _zz_dot_int_4_17 = {{28{_zz_dot_int_4_18[3]}}, _zz_dot_int_4_18};
  assign _zz_dot_int_4_19 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_4_20 : _zz_dot_int_4_24);
  assign _zz_dot_int_4_21 = ($signed(_zz_dot_int_4_1) * $signed(_zz_dot_int_4_22));
  assign _zz_dot_int_4_20 = _zz_dot_int_4_21[31:0];
  assign _zz_dot_int_4_23 = lat_acts[15 : 8];
  assign _zz_dot_int_4_22 = {{24{_zz_dot_int_4_23[7]}}, _zz_dot_int_4_23};
  assign _zz_dot_int_4_25 = ($signed(_zz_dot_int_4_1) * $signed(_zz_dot_int_4_26));
  assign _zz_dot_int_4_24 = _zz_dot_int_4_25[31:0];
  assign _zz_dot_int_4_27 = lat_acts[7 : 4];
  assign _zz_dot_int_4_26 = {{28{_zz_dot_int_4_27[3]}}, _zz_dot_int_4_27};
  assign _zz_dot_int_4_28 = ($signed(_zz_dot_int_4_29) + $signed(_zz_dot_int_4_38));
  assign _zz_dot_int_4_29 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_4_30 : _zz_dot_int_4_34);
  assign _zz_dot_int_4_31 = ($signed(_zz_dot_int_4_2) * $signed(_zz_dot_int_4_32));
  assign _zz_dot_int_4_30 = _zz_dot_int_4_31[31:0];
  assign _zz_dot_int_4_33 = lat_acts[23 : 16];
  assign _zz_dot_int_4_32 = {{24{_zz_dot_int_4_33[7]}}, _zz_dot_int_4_33};
  assign _zz_dot_int_4_35 = ($signed(_zz_dot_int_4_2) * $signed(_zz_dot_int_4_36));
  assign _zz_dot_int_4_34 = _zz_dot_int_4_35[31:0];
  assign _zz_dot_int_4_37 = lat_acts[11 : 8];
  assign _zz_dot_int_4_36 = {{28{_zz_dot_int_4_37[3]}}, _zz_dot_int_4_37};
  assign _zz_dot_int_4_38 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_4_39 : _zz_dot_int_4_43);
  assign _zz_dot_int_4_40 = ($signed(_zz_dot_int_4_3) * $signed(_zz_dot_int_4_41));
  assign _zz_dot_int_4_39 = _zz_dot_int_4_40[31:0];
  assign _zz_dot_int_4_42 = lat_acts[31 : 24];
  assign _zz_dot_int_4_41 = {{24{_zz_dot_int_4_42[7]}}, _zz_dot_int_4_42};
  assign _zz_dot_int_4_44 = ($signed(_zz_dot_int_4_3) * $signed(_zz_dot_int_4_45));
  assign _zz_dot_int_4_43 = _zz_dot_int_4_44[31:0];
  assign _zz_dot_int_4_46 = lat_acts[15 : 12];
  assign _zz_dot_int_4_45 = {{28{_zz_dot_int_4_46[3]}}, _zz_dot_int_4_46};
  assign _zz_dot_int_4_47 = ($signed(_zz_dot_int_4_48) + $signed(_zz_dot_int_4_67));
  assign _zz_dot_int_4_48 = ($signed(_zz_dot_int_4_49) + $signed(_zz_dot_int_4_58));
  assign _zz_dot_int_4_49 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_4_50 : _zz_dot_int_4_54);
  assign _zz_dot_int_4_51 = ($signed(_zz_dot_int_4_4) * $signed(_zz_dot_int_4_52));
  assign _zz_dot_int_4_50 = _zz_dot_int_4_51[31:0];
  assign _zz_dot_int_4_53 = lat_acts[39 : 32];
  assign _zz_dot_int_4_52 = {{24{_zz_dot_int_4_53[7]}}, _zz_dot_int_4_53};
  assign _zz_dot_int_4_55 = ($signed(_zz_dot_int_4_4) * $signed(_zz_dot_int_4_56));
  assign _zz_dot_int_4_54 = _zz_dot_int_4_55[31:0];
  assign _zz_dot_int_4_57 = lat_acts[19 : 16];
  assign _zz_dot_int_4_56 = {{28{_zz_dot_int_4_57[3]}}, _zz_dot_int_4_57};
  assign _zz_dot_int_4_58 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_4_59 : _zz_dot_int_4_63);
  assign _zz_dot_int_4_60 = ($signed(_zz_dot_int_4_5) * $signed(_zz_dot_int_4_61));
  assign _zz_dot_int_4_59 = _zz_dot_int_4_60[31:0];
  assign _zz_dot_int_4_62 = lat_acts[47 : 40];
  assign _zz_dot_int_4_61 = {{24{_zz_dot_int_4_62[7]}}, _zz_dot_int_4_62};
  assign _zz_dot_int_4_64 = ($signed(_zz_dot_int_4_5) * $signed(_zz_dot_int_4_65));
  assign _zz_dot_int_4_63 = _zz_dot_int_4_64[31:0];
  assign _zz_dot_int_4_66 = lat_acts[23 : 20];
  assign _zz_dot_int_4_65 = {{28{_zz_dot_int_4_66[3]}}, _zz_dot_int_4_66};
  assign _zz_dot_int_4_67 = ($signed(_zz_dot_int_4_68) + $signed(_zz_dot_int_4_77));
  assign _zz_dot_int_4_68 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_4_69 : _zz_dot_int_4_73);
  assign _zz_dot_int_4_70 = ($signed(_zz_dot_int_4_6) * $signed(_zz_dot_int_4_71));
  assign _zz_dot_int_4_69 = _zz_dot_int_4_70[31:0];
  assign _zz_dot_int_4_72 = lat_acts[55 : 48];
  assign _zz_dot_int_4_71 = {{24{_zz_dot_int_4_72[7]}}, _zz_dot_int_4_72};
  assign _zz_dot_int_4_74 = ($signed(_zz_dot_int_4_6) * $signed(_zz_dot_int_4_75));
  assign _zz_dot_int_4_73 = _zz_dot_int_4_74[31:0];
  assign _zz_dot_int_4_76 = lat_acts[27 : 24];
  assign _zz_dot_int_4_75 = {{28{_zz_dot_int_4_76[3]}}, _zz_dot_int_4_76};
  assign _zz_dot_int_4_77 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_4_78 : _zz_dot_int_4_82);
  assign _zz_dot_int_4_79 = ($signed(_zz_dot_int_4_7) * $signed(_zz_dot_int_4_80));
  assign _zz_dot_int_4_78 = _zz_dot_int_4_79[31:0];
  assign _zz_dot_int_4_81 = lat_acts[63 : 56];
  assign _zz_dot_int_4_80 = {{24{_zz_dot_int_4_81[7]}}, _zz_dot_int_4_81};
  assign _zz_dot_int_4_83 = ($signed(_zz_dot_int_4_7) * $signed(_zz_dot_int_4_84));
  assign _zz_dot_int_4_82 = _zz_dot_int_4_83[31:0];
  assign _zz_dot_int_4_85 = lat_acts[31 : 28];
  assign _zz_dot_int_4_84 = {{28{_zz_dot_int_4_85[3]}}, _zz_dot_int_4_85};
  assign _zz__zz_dot_int_5 = lat_weights[163 : 160];
  assign _zz__zz_dot_int_5_1 = lat_weights[167 : 164];
  assign _zz__zz_dot_int_5_2 = lat_weights[171 : 168];
  assign _zz__zz_dot_int_5_3 = lat_weights[175 : 172];
  assign _zz__zz_dot_int_5_4 = lat_weights[179 : 176];
  assign _zz__zz_dot_int_5_5 = lat_weights[183 : 180];
  assign _zz__zz_dot_int_5_6 = lat_weights[187 : 184];
  assign _zz__zz_dot_int_5_7 = lat_weights[191 : 188];
  assign _zz_dot_int_5_8 = ($signed(_zz_dot_int_5_9) + $signed(_zz_dot_int_5_28));
  assign _zz_dot_int_5_9 = ($signed(_zz_dot_int_5_10) + $signed(_zz_dot_int_5_19));
  assign _zz_dot_int_5_10 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_5_11 : _zz_dot_int_5_15);
  assign _zz_dot_int_5_12 = ($signed(_zz_dot_int_5) * $signed(_zz_dot_int_5_13));
  assign _zz_dot_int_5_11 = _zz_dot_int_5_12[31:0];
  assign _zz_dot_int_5_14 = lat_acts[7 : 0];
  assign _zz_dot_int_5_13 = {{24{_zz_dot_int_5_14[7]}}, _zz_dot_int_5_14};
  assign _zz_dot_int_5_16 = ($signed(_zz_dot_int_5) * $signed(_zz_dot_int_5_17));
  assign _zz_dot_int_5_15 = _zz_dot_int_5_16[31:0];
  assign _zz_dot_int_5_18 = lat_acts[3 : 0];
  assign _zz_dot_int_5_17 = {{28{_zz_dot_int_5_18[3]}}, _zz_dot_int_5_18};
  assign _zz_dot_int_5_19 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_5_20 : _zz_dot_int_5_24);
  assign _zz_dot_int_5_21 = ($signed(_zz_dot_int_5_1) * $signed(_zz_dot_int_5_22));
  assign _zz_dot_int_5_20 = _zz_dot_int_5_21[31:0];
  assign _zz_dot_int_5_23 = lat_acts[15 : 8];
  assign _zz_dot_int_5_22 = {{24{_zz_dot_int_5_23[7]}}, _zz_dot_int_5_23};
  assign _zz_dot_int_5_25 = ($signed(_zz_dot_int_5_1) * $signed(_zz_dot_int_5_26));
  assign _zz_dot_int_5_24 = _zz_dot_int_5_25[31:0];
  assign _zz_dot_int_5_27 = lat_acts[7 : 4];
  assign _zz_dot_int_5_26 = {{28{_zz_dot_int_5_27[3]}}, _zz_dot_int_5_27};
  assign _zz_dot_int_5_28 = ($signed(_zz_dot_int_5_29) + $signed(_zz_dot_int_5_38));
  assign _zz_dot_int_5_29 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_5_30 : _zz_dot_int_5_34);
  assign _zz_dot_int_5_31 = ($signed(_zz_dot_int_5_2) * $signed(_zz_dot_int_5_32));
  assign _zz_dot_int_5_30 = _zz_dot_int_5_31[31:0];
  assign _zz_dot_int_5_33 = lat_acts[23 : 16];
  assign _zz_dot_int_5_32 = {{24{_zz_dot_int_5_33[7]}}, _zz_dot_int_5_33};
  assign _zz_dot_int_5_35 = ($signed(_zz_dot_int_5_2) * $signed(_zz_dot_int_5_36));
  assign _zz_dot_int_5_34 = _zz_dot_int_5_35[31:0];
  assign _zz_dot_int_5_37 = lat_acts[11 : 8];
  assign _zz_dot_int_5_36 = {{28{_zz_dot_int_5_37[3]}}, _zz_dot_int_5_37};
  assign _zz_dot_int_5_38 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_5_39 : _zz_dot_int_5_43);
  assign _zz_dot_int_5_40 = ($signed(_zz_dot_int_5_3) * $signed(_zz_dot_int_5_41));
  assign _zz_dot_int_5_39 = _zz_dot_int_5_40[31:0];
  assign _zz_dot_int_5_42 = lat_acts[31 : 24];
  assign _zz_dot_int_5_41 = {{24{_zz_dot_int_5_42[7]}}, _zz_dot_int_5_42};
  assign _zz_dot_int_5_44 = ($signed(_zz_dot_int_5_3) * $signed(_zz_dot_int_5_45));
  assign _zz_dot_int_5_43 = _zz_dot_int_5_44[31:0];
  assign _zz_dot_int_5_46 = lat_acts[15 : 12];
  assign _zz_dot_int_5_45 = {{28{_zz_dot_int_5_46[3]}}, _zz_dot_int_5_46};
  assign _zz_dot_int_5_47 = ($signed(_zz_dot_int_5_48) + $signed(_zz_dot_int_5_67));
  assign _zz_dot_int_5_48 = ($signed(_zz_dot_int_5_49) + $signed(_zz_dot_int_5_58));
  assign _zz_dot_int_5_49 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_5_50 : _zz_dot_int_5_54);
  assign _zz_dot_int_5_51 = ($signed(_zz_dot_int_5_4) * $signed(_zz_dot_int_5_52));
  assign _zz_dot_int_5_50 = _zz_dot_int_5_51[31:0];
  assign _zz_dot_int_5_53 = lat_acts[39 : 32];
  assign _zz_dot_int_5_52 = {{24{_zz_dot_int_5_53[7]}}, _zz_dot_int_5_53};
  assign _zz_dot_int_5_55 = ($signed(_zz_dot_int_5_4) * $signed(_zz_dot_int_5_56));
  assign _zz_dot_int_5_54 = _zz_dot_int_5_55[31:0];
  assign _zz_dot_int_5_57 = lat_acts[19 : 16];
  assign _zz_dot_int_5_56 = {{28{_zz_dot_int_5_57[3]}}, _zz_dot_int_5_57};
  assign _zz_dot_int_5_58 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_5_59 : _zz_dot_int_5_63);
  assign _zz_dot_int_5_60 = ($signed(_zz_dot_int_5_5) * $signed(_zz_dot_int_5_61));
  assign _zz_dot_int_5_59 = _zz_dot_int_5_60[31:0];
  assign _zz_dot_int_5_62 = lat_acts[47 : 40];
  assign _zz_dot_int_5_61 = {{24{_zz_dot_int_5_62[7]}}, _zz_dot_int_5_62};
  assign _zz_dot_int_5_64 = ($signed(_zz_dot_int_5_5) * $signed(_zz_dot_int_5_65));
  assign _zz_dot_int_5_63 = _zz_dot_int_5_64[31:0];
  assign _zz_dot_int_5_66 = lat_acts[23 : 20];
  assign _zz_dot_int_5_65 = {{28{_zz_dot_int_5_66[3]}}, _zz_dot_int_5_66};
  assign _zz_dot_int_5_67 = ($signed(_zz_dot_int_5_68) + $signed(_zz_dot_int_5_77));
  assign _zz_dot_int_5_68 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_5_69 : _zz_dot_int_5_73);
  assign _zz_dot_int_5_70 = ($signed(_zz_dot_int_5_6) * $signed(_zz_dot_int_5_71));
  assign _zz_dot_int_5_69 = _zz_dot_int_5_70[31:0];
  assign _zz_dot_int_5_72 = lat_acts[55 : 48];
  assign _zz_dot_int_5_71 = {{24{_zz_dot_int_5_72[7]}}, _zz_dot_int_5_72};
  assign _zz_dot_int_5_74 = ($signed(_zz_dot_int_5_6) * $signed(_zz_dot_int_5_75));
  assign _zz_dot_int_5_73 = _zz_dot_int_5_74[31:0];
  assign _zz_dot_int_5_76 = lat_acts[27 : 24];
  assign _zz_dot_int_5_75 = {{28{_zz_dot_int_5_76[3]}}, _zz_dot_int_5_76};
  assign _zz_dot_int_5_77 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_5_78 : _zz_dot_int_5_82);
  assign _zz_dot_int_5_79 = ($signed(_zz_dot_int_5_7) * $signed(_zz_dot_int_5_80));
  assign _zz_dot_int_5_78 = _zz_dot_int_5_79[31:0];
  assign _zz_dot_int_5_81 = lat_acts[63 : 56];
  assign _zz_dot_int_5_80 = {{24{_zz_dot_int_5_81[7]}}, _zz_dot_int_5_81};
  assign _zz_dot_int_5_83 = ($signed(_zz_dot_int_5_7) * $signed(_zz_dot_int_5_84));
  assign _zz_dot_int_5_82 = _zz_dot_int_5_83[31:0];
  assign _zz_dot_int_5_85 = lat_acts[31 : 28];
  assign _zz_dot_int_5_84 = {{28{_zz_dot_int_5_85[3]}}, _zz_dot_int_5_85};
  assign _zz__zz_dot_int_6 = lat_weights[195 : 192];
  assign _zz__zz_dot_int_6_1 = lat_weights[199 : 196];
  assign _zz__zz_dot_int_6_2 = lat_weights[203 : 200];
  assign _zz__zz_dot_int_6_3 = lat_weights[207 : 204];
  assign _zz__zz_dot_int_6_4 = lat_weights[211 : 208];
  assign _zz__zz_dot_int_6_5 = lat_weights[215 : 212];
  assign _zz__zz_dot_int_6_6 = lat_weights[219 : 216];
  assign _zz__zz_dot_int_6_7 = lat_weights[223 : 220];
  assign _zz_dot_int_6_8 = ($signed(_zz_dot_int_6_9) + $signed(_zz_dot_int_6_28));
  assign _zz_dot_int_6_9 = ($signed(_zz_dot_int_6_10) + $signed(_zz_dot_int_6_19));
  assign _zz_dot_int_6_10 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_6_11 : _zz_dot_int_6_15);
  assign _zz_dot_int_6_12 = ($signed(_zz_dot_int_6) * $signed(_zz_dot_int_6_13));
  assign _zz_dot_int_6_11 = _zz_dot_int_6_12[31:0];
  assign _zz_dot_int_6_14 = lat_acts[7 : 0];
  assign _zz_dot_int_6_13 = {{24{_zz_dot_int_6_14[7]}}, _zz_dot_int_6_14};
  assign _zz_dot_int_6_16 = ($signed(_zz_dot_int_6) * $signed(_zz_dot_int_6_17));
  assign _zz_dot_int_6_15 = _zz_dot_int_6_16[31:0];
  assign _zz_dot_int_6_18 = lat_acts[3 : 0];
  assign _zz_dot_int_6_17 = {{28{_zz_dot_int_6_18[3]}}, _zz_dot_int_6_18};
  assign _zz_dot_int_6_19 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_6_20 : _zz_dot_int_6_24);
  assign _zz_dot_int_6_21 = ($signed(_zz_dot_int_6_1) * $signed(_zz_dot_int_6_22));
  assign _zz_dot_int_6_20 = _zz_dot_int_6_21[31:0];
  assign _zz_dot_int_6_23 = lat_acts[15 : 8];
  assign _zz_dot_int_6_22 = {{24{_zz_dot_int_6_23[7]}}, _zz_dot_int_6_23};
  assign _zz_dot_int_6_25 = ($signed(_zz_dot_int_6_1) * $signed(_zz_dot_int_6_26));
  assign _zz_dot_int_6_24 = _zz_dot_int_6_25[31:0];
  assign _zz_dot_int_6_27 = lat_acts[7 : 4];
  assign _zz_dot_int_6_26 = {{28{_zz_dot_int_6_27[3]}}, _zz_dot_int_6_27};
  assign _zz_dot_int_6_28 = ($signed(_zz_dot_int_6_29) + $signed(_zz_dot_int_6_38));
  assign _zz_dot_int_6_29 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_6_30 : _zz_dot_int_6_34);
  assign _zz_dot_int_6_31 = ($signed(_zz_dot_int_6_2) * $signed(_zz_dot_int_6_32));
  assign _zz_dot_int_6_30 = _zz_dot_int_6_31[31:0];
  assign _zz_dot_int_6_33 = lat_acts[23 : 16];
  assign _zz_dot_int_6_32 = {{24{_zz_dot_int_6_33[7]}}, _zz_dot_int_6_33};
  assign _zz_dot_int_6_35 = ($signed(_zz_dot_int_6_2) * $signed(_zz_dot_int_6_36));
  assign _zz_dot_int_6_34 = _zz_dot_int_6_35[31:0];
  assign _zz_dot_int_6_37 = lat_acts[11 : 8];
  assign _zz_dot_int_6_36 = {{28{_zz_dot_int_6_37[3]}}, _zz_dot_int_6_37};
  assign _zz_dot_int_6_38 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_6_39 : _zz_dot_int_6_43);
  assign _zz_dot_int_6_40 = ($signed(_zz_dot_int_6_3) * $signed(_zz_dot_int_6_41));
  assign _zz_dot_int_6_39 = _zz_dot_int_6_40[31:0];
  assign _zz_dot_int_6_42 = lat_acts[31 : 24];
  assign _zz_dot_int_6_41 = {{24{_zz_dot_int_6_42[7]}}, _zz_dot_int_6_42};
  assign _zz_dot_int_6_44 = ($signed(_zz_dot_int_6_3) * $signed(_zz_dot_int_6_45));
  assign _zz_dot_int_6_43 = _zz_dot_int_6_44[31:0];
  assign _zz_dot_int_6_46 = lat_acts[15 : 12];
  assign _zz_dot_int_6_45 = {{28{_zz_dot_int_6_46[3]}}, _zz_dot_int_6_46};
  assign _zz_dot_int_6_47 = ($signed(_zz_dot_int_6_48) + $signed(_zz_dot_int_6_67));
  assign _zz_dot_int_6_48 = ($signed(_zz_dot_int_6_49) + $signed(_zz_dot_int_6_58));
  assign _zz_dot_int_6_49 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_6_50 : _zz_dot_int_6_54);
  assign _zz_dot_int_6_51 = ($signed(_zz_dot_int_6_4) * $signed(_zz_dot_int_6_52));
  assign _zz_dot_int_6_50 = _zz_dot_int_6_51[31:0];
  assign _zz_dot_int_6_53 = lat_acts[39 : 32];
  assign _zz_dot_int_6_52 = {{24{_zz_dot_int_6_53[7]}}, _zz_dot_int_6_53};
  assign _zz_dot_int_6_55 = ($signed(_zz_dot_int_6_4) * $signed(_zz_dot_int_6_56));
  assign _zz_dot_int_6_54 = _zz_dot_int_6_55[31:0];
  assign _zz_dot_int_6_57 = lat_acts[19 : 16];
  assign _zz_dot_int_6_56 = {{28{_zz_dot_int_6_57[3]}}, _zz_dot_int_6_57};
  assign _zz_dot_int_6_58 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_6_59 : _zz_dot_int_6_63);
  assign _zz_dot_int_6_60 = ($signed(_zz_dot_int_6_5) * $signed(_zz_dot_int_6_61));
  assign _zz_dot_int_6_59 = _zz_dot_int_6_60[31:0];
  assign _zz_dot_int_6_62 = lat_acts[47 : 40];
  assign _zz_dot_int_6_61 = {{24{_zz_dot_int_6_62[7]}}, _zz_dot_int_6_62};
  assign _zz_dot_int_6_64 = ($signed(_zz_dot_int_6_5) * $signed(_zz_dot_int_6_65));
  assign _zz_dot_int_6_63 = _zz_dot_int_6_64[31:0];
  assign _zz_dot_int_6_66 = lat_acts[23 : 20];
  assign _zz_dot_int_6_65 = {{28{_zz_dot_int_6_66[3]}}, _zz_dot_int_6_66};
  assign _zz_dot_int_6_67 = ($signed(_zz_dot_int_6_68) + $signed(_zz_dot_int_6_77));
  assign _zz_dot_int_6_68 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_6_69 : _zz_dot_int_6_73);
  assign _zz_dot_int_6_70 = ($signed(_zz_dot_int_6_6) * $signed(_zz_dot_int_6_71));
  assign _zz_dot_int_6_69 = _zz_dot_int_6_70[31:0];
  assign _zz_dot_int_6_72 = lat_acts[55 : 48];
  assign _zz_dot_int_6_71 = {{24{_zz_dot_int_6_72[7]}}, _zz_dot_int_6_72};
  assign _zz_dot_int_6_74 = ($signed(_zz_dot_int_6_6) * $signed(_zz_dot_int_6_75));
  assign _zz_dot_int_6_73 = _zz_dot_int_6_74[31:0];
  assign _zz_dot_int_6_76 = lat_acts[27 : 24];
  assign _zz_dot_int_6_75 = {{28{_zz_dot_int_6_76[3]}}, _zz_dot_int_6_76};
  assign _zz_dot_int_6_77 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_6_78 : _zz_dot_int_6_82);
  assign _zz_dot_int_6_79 = ($signed(_zz_dot_int_6_7) * $signed(_zz_dot_int_6_80));
  assign _zz_dot_int_6_78 = _zz_dot_int_6_79[31:0];
  assign _zz_dot_int_6_81 = lat_acts[63 : 56];
  assign _zz_dot_int_6_80 = {{24{_zz_dot_int_6_81[7]}}, _zz_dot_int_6_81};
  assign _zz_dot_int_6_83 = ($signed(_zz_dot_int_6_7) * $signed(_zz_dot_int_6_84));
  assign _zz_dot_int_6_82 = _zz_dot_int_6_83[31:0];
  assign _zz_dot_int_6_85 = lat_acts[31 : 28];
  assign _zz_dot_int_6_84 = {{28{_zz_dot_int_6_85[3]}}, _zz_dot_int_6_85};
  assign _zz__zz_dot_int_7 = lat_weights[227 : 224];
  assign _zz__zz_dot_int_7_1 = lat_weights[231 : 228];
  assign _zz__zz_dot_int_7_2 = lat_weights[235 : 232];
  assign _zz__zz_dot_int_7_3 = lat_weights[239 : 236];
  assign _zz__zz_dot_int_7_4 = lat_weights[243 : 240];
  assign _zz__zz_dot_int_7_5 = lat_weights[247 : 244];
  assign _zz__zz_dot_int_7_6 = lat_weights[251 : 248];
  assign _zz__zz_dot_int_7_7 = lat_weights[255 : 252];
  assign _zz_dot_int_7_8 = ($signed(_zz_dot_int_7_9) + $signed(_zz_dot_int_7_28));
  assign _zz_dot_int_7_9 = ($signed(_zz_dot_int_7_10) + $signed(_zz_dot_int_7_19));
  assign _zz_dot_int_7_10 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_7_11 : _zz_dot_int_7_15);
  assign _zz_dot_int_7_12 = ($signed(_zz_dot_int_7) * $signed(_zz_dot_int_7_13));
  assign _zz_dot_int_7_11 = _zz_dot_int_7_12[31:0];
  assign _zz_dot_int_7_14 = lat_acts[7 : 0];
  assign _zz_dot_int_7_13 = {{24{_zz_dot_int_7_14[7]}}, _zz_dot_int_7_14};
  assign _zz_dot_int_7_16 = ($signed(_zz_dot_int_7) * $signed(_zz_dot_int_7_17));
  assign _zz_dot_int_7_15 = _zz_dot_int_7_16[31:0];
  assign _zz_dot_int_7_18 = lat_acts[3 : 0];
  assign _zz_dot_int_7_17 = {{28{_zz_dot_int_7_18[3]}}, _zz_dot_int_7_18};
  assign _zz_dot_int_7_19 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_7_20 : _zz_dot_int_7_24);
  assign _zz_dot_int_7_21 = ($signed(_zz_dot_int_7_1) * $signed(_zz_dot_int_7_22));
  assign _zz_dot_int_7_20 = _zz_dot_int_7_21[31:0];
  assign _zz_dot_int_7_23 = lat_acts[15 : 8];
  assign _zz_dot_int_7_22 = {{24{_zz_dot_int_7_23[7]}}, _zz_dot_int_7_23};
  assign _zz_dot_int_7_25 = ($signed(_zz_dot_int_7_1) * $signed(_zz_dot_int_7_26));
  assign _zz_dot_int_7_24 = _zz_dot_int_7_25[31:0];
  assign _zz_dot_int_7_27 = lat_acts[7 : 4];
  assign _zz_dot_int_7_26 = {{28{_zz_dot_int_7_27[3]}}, _zz_dot_int_7_27};
  assign _zz_dot_int_7_28 = ($signed(_zz_dot_int_7_29) + $signed(_zz_dot_int_7_38));
  assign _zz_dot_int_7_29 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_7_30 : _zz_dot_int_7_34);
  assign _zz_dot_int_7_31 = ($signed(_zz_dot_int_7_2) * $signed(_zz_dot_int_7_32));
  assign _zz_dot_int_7_30 = _zz_dot_int_7_31[31:0];
  assign _zz_dot_int_7_33 = lat_acts[23 : 16];
  assign _zz_dot_int_7_32 = {{24{_zz_dot_int_7_33[7]}}, _zz_dot_int_7_33};
  assign _zz_dot_int_7_35 = ($signed(_zz_dot_int_7_2) * $signed(_zz_dot_int_7_36));
  assign _zz_dot_int_7_34 = _zz_dot_int_7_35[31:0];
  assign _zz_dot_int_7_37 = lat_acts[11 : 8];
  assign _zz_dot_int_7_36 = {{28{_zz_dot_int_7_37[3]}}, _zz_dot_int_7_37};
  assign _zz_dot_int_7_38 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_7_39 : _zz_dot_int_7_43);
  assign _zz_dot_int_7_40 = ($signed(_zz_dot_int_7_3) * $signed(_zz_dot_int_7_41));
  assign _zz_dot_int_7_39 = _zz_dot_int_7_40[31:0];
  assign _zz_dot_int_7_42 = lat_acts[31 : 24];
  assign _zz_dot_int_7_41 = {{24{_zz_dot_int_7_42[7]}}, _zz_dot_int_7_42};
  assign _zz_dot_int_7_44 = ($signed(_zz_dot_int_7_3) * $signed(_zz_dot_int_7_45));
  assign _zz_dot_int_7_43 = _zz_dot_int_7_44[31:0];
  assign _zz_dot_int_7_46 = lat_acts[15 : 12];
  assign _zz_dot_int_7_45 = {{28{_zz_dot_int_7_46[3]}}, _zz_dot_int_7_46};
  assign _zz_dot_int_7_47 = ($signed(_zz_dot_int_7_48) + $signed(_zz_dot_int_7_67));
  assign _zz_dot_int_7_48 = ($signed(_zz_dot_int_7_49) + $signed(_zz_dot_int_7_58));
  assign _zz_dot_int_7_49 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_7_50 : _zz_dot_int_7_54);
  assign _zz_dot_int_7_51 = ($signed(_zz_dot_int_7_4) * $signed(_zz_dot_int_7_52));
  assign _zz_dot_int_7_50 = _zz_dot_int_7_51[31:0];
  assign _zz_dot_int_7_53 = lat_acts[39 : 32];
  assign _zz_dot_int_7_52 = {{24{_zz_dot_int_7_53[7]}}, _zz_dot_int_7_53};
  assign _zz_dot_int_7_55 = ($signed(_zz_dot_int_7_4) * $signed(_zz_dot_int_7_56));
  assign _zz_dot_int_7_54 = _zz_dot_int_7_55[31:0];
  assign _zz_dot_int_7_57 = lat_acts[19 : 16];
  assign _zz_dot_int_7_56 = {{28{_zz_dot_int_7_57[3]}}, _zz_dot_int_7_57};
  assign _zz_dot_int_7_58 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_7_59 : _zz_dot_int_7_63);
  assign _zz_dot_int_7_60 = ($signed(_zz_dot_int_7_5) * $signed(_zz_dot_int_7_61));
  assign _zz_dot_int_7_59 = _zz_dot_int_7_60[31:0];
  assign _zz_dot_int_7_62 = lat_acts[47 : 40];
  assign _zz_dot_int_7_61 = {{24{_zz_dot_int_7_62[7]}}, _zz_dot_int_7_62};
  assign _zz_dot_int_7_64 = ($signed(_zz_dot_int_7_5) * $signed(_zz_dot_int_7_65));
  assign _zz_dot_int_7_63 = _zz_dot_int_7_64[31:0];
  assign _zz_dot_int_7_66 = lat_acts[23 : 20];
  assign _zz_dot_int_7_65 = {{28{_zz_dot_int_7_66[3]}}, _zz_dot_int_7_66};
  assign _zz_dot_int_7_67 = ($signed(_zz_dot_int_7_68) + $signed(_zz_dot_int_7_77));
  assign _zz_dot_int_7_68 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_7_69 : _zz_dot_int_7_73);
  assign _zz_dot_int_7_70 = ($signed(_zz_dot_int_7_6) * $signed(_zz_dot_int_7_71));
  assign _zz_dot_int_7_69 = _zz_dot_int_7_70[31:0];
  assign _zz_dot_int_7_72 = lat_acts[55 : 48];
  assign _zz_dot_int_7_71 = {{24{_zz_dot_int_7_72[7]}}, _zz_dot_int_7_72};
  assign _zz_dot_int_7_74 = ($signed(_zz_dot_int_7_6) * $signed(_zz_dot_int_7_75));
  assign _zz_dot_int_7_73 = _zz_dot_int_7_74[31:0];
  assign _zz_dot_int_7_76 = lat_acts[27 : 24];
  assign _zz_dot_int_7_75 = {{28{_zz_dot_int_7_76[3]}}, _zz_dot_int_7_76};
  assign _zz_dot_int_7_77 = ((lat_mode == MODE_W4A8) ? _zz_dot_int_7_78 : _zz_dot_int_7_82);
  assign _zz_dot_int_7_79 = ($signed(_zz_dot_int_7_7) * $signed(_zz_dot_int_7_80));
  assign _zz_dot_int_7_78 = _zz_dot_int_7_79[31:0];
  assign _zz_dot_int_7_81 = lat_acts[63 : 56];
  assign _zz_dot_int_7_80 = {{24{_zz_dot_int_7_81[7]}}, _zz_dot_int_7_81};
  assign _zz_dot_int_7_83 = ($signed(_zz_dot_int_7_7) * $signed(_zz_dot_int_7_84));
  assign _zz_dot_int_7_82 = _zz_dot_int_7_83[31:0];
  assign _zz_dot_int_7_85 = lat_acts[31 : 28];
  assign _zz_dot_int_7_84 = {{28{_zz_dot_int_7_85[3]}}, _zz_dot_int_7_85};
  assign _zz__zz_when_Fp16Ops_l113_2 = {1'd0, _zz_when_Fp16Ops_l113};
  assign _zz__zz_when_Fp16Ops_l113_2_2 = _zz_when_Fp16Ops_l113_1;
  assign _zz__zz_when_Fp16Ops_l113_2_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_2_2};
  assign _zz__zz_when_Fp16Ops_l120 = ($signed(_zz__zz_when_Fp16Ops_l120_1) + $signed(_zz__zz_when_Fp16Ops_l120_9));
  assign _zz__zz_when_Fp16Ops_l120_1 = ($signed(_zz__zz_when_Fp16Ops_l120_2) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_2 = ($signed(_zz__zz_when_Fp16Ops_l120_3) + $signed(_zz__zz_when_Fp16Ops_l120_6));
  assign _zz__zz_when_Fp16Ops_l120_3 = _zz__zz_when_Fp16Ops_l120_4;
  assign _zz__zz_when_Fp16Ops_l120_5 = _zz_when_Fp16Ops_l68[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_4 = {3'd0, _zz__zz_when_Fp16Ops_l120_5};
  assign _zz__zz_when_Fp16Ops_l120_6 = _zz__zz_when_Fp16Ops_l120_7;
  assign _zz__zz_when_Fp16Ops_l120_8 = _zz_when_Fp16Ops_l68_1[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_7 = {3'd0, _zz__zz_when_Fp16Ops_l120_8};
  assign _zz__zz_when_Fp16Ops_l120_9 = _zz__zz_when_Fp16Ops_l120_10;
  assign _zz__zz_when_Fp16Ops_l120_11 = when_Fp16Ops_l100;
  assign _zz__zz_when_Fp16Ops_l120_10 = {7'd0, _zz__zz_when_Fp16Ops_l120_11};
  assign _zz__zz_when_Fp16Ops_l120_12 = _zz__zz_when_Fp16Ops_l120_13;
  assign _zz__zz_when_Fp16Ops_l120_14 = when_Fp16Ops_l113;
  assign _zz__zz_when_Fp16Ops_l120_13 = {7'd0, _zz__zz_when_Fp16Ops_l120_14};
  assign _zz__zz_fp_products_0 = _zz_when_Fp16Ops_l120[4 : 0];
  assign _zz__zz_when_Fp16Ops_l113_5 = {1'd0, _zz_when_Fp16Ops_l113_3};
  assign _zz__zz_when_Fp16Ops_l113_5_2 = _zz_when_Fp16Ops_l113_4;
  assign _zz__zz_when_Fp16Ops_l113_5_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_5_2};
  assign _zz__zz_when_Fp16Ops_l120_1_1 = ($signed(_zz__zz_when_Fp16Ops_l120_1_2) + $signed(_zz__zz_when_Fp16Ops_l120_1_10));
  assign _zz__zz_when_Fp16Ops_l120_1_2 = ($signed(_zz__zz_when_Fp16Ops_l120_1_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_1_3 = ($signed(_zz__zz_when_Fp16Ops_l120_1_4) + $signed(_zz__zz_when_Fp16Ops_l120_1_7));
  assign _zz__zz_when_Fp16Ops_l120_1_4 = _zz__zz_when_Fp16Ops_l120_1_5;
  assign _zz__zz_when_Fp16Ops_l120_1_6 = _zz_when_Fp16Ops_l68_2[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_1_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_1_6};
  assign _zz__zz_when_Fp16Ops_l120_1_7 = _zz__zz_when_Fp16Ops_l120_1_8;
  assign _zz__zz_when_Fp16Ops_l120_1_9 = _zz_when_Fp16Ops_l68_3[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_1_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_1_9};
  assign _zz__zz_when_Fp16Ops_l120_1_10 = _zz__zz_when_Fp16Ops_l120_1_11;
  assign _zz__zz_when_Fp16Ops_l120_1_12 = when_Fp16Ops_l100_1;
  assign _zz__zz_when_Fp16Ops_l120_1_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_1_12};
  assign _zz__zz_when_Fp16Ops_l120_1_13 = _zz__zz_when_Fp16Ops_l120_1_14;
  assign _zz__zz_when_Fp16Ops_l120_1_15 = when_Fp16Ops_l113_1;
  assign _zz__zz_when_Fp16Ops_l120_1_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_1_15};
  assign _zz__zz_fp_products_1 = _zz_when_Fp16Ops_l120_1[4 : 0];
  assign _zz__zz_when_Fp16Ops_l113_8 = {1'd0, _zz_when_Fp16Ops_l113_6};
  assign _zz__zz_when_Fp16Ops_l113_8_2 = _zz_when_Fp16Ops_l113_7;
  assign _zz__zz_when_Fp16Ops_l113_8_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_8_2};
  assign _zz__zz_when_Fp16Ops_l120_2_1 = ($signed(_zz__zz_when_Fp16Ops_l120_2_2) + $signed(_zz__zz_when_Fp16Ops_l120_2_10));
  assign _zz__zz_when_Fp16Ops_l120_2_2 = ($signed(_zz__zz_when_Fp16Ops_l120_2_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_2_3 = ($signed(_zz__zz_when_Fp16Ops_l120_2_4) + $signed(_zz__zz_when_Fp16Ops_l120_2_7));
  assign _zz__zz_when_Fp16Ops_l120_2_4 = _zz__zz_when_Fp16Ops_l120_2_5;
  assign _zz__zz_when_Fp16Ops_l120_2_6 = _zz_when_Fp16Ops_l68_4[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_2_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_2_6};
  assign _zz__zz_when_Fp16Ops_l120_2_7 = _zz__zz_when_Fp16Ops_l120_2_8;
  assign _zz__zz_when_Fp16Ops_l120_2_9 = _zz_when_Fp16Ops_l68_5[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_2_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_2_9};
  assign _zz__zz_when_Fp16Ops_l120_2_10 = _zz__zz_when_Fp16Ops_l120_2_11;
  assign _zz__zz_when_Fp16Ops_l120_2_12 = when_Fp16Ops_l100_2;
  assign _zz__zz_when_Fp16Ops_l120_2_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_2_12};
  assign _zz__zz_when_Fp16Ops_l120_2_13 = _zz__zz_when_Fp16Ops_l120_2_14;
  assign _zz__zz_when_Fp16Ops_l120_2_15 = when_Fp16Ops_l113_2;
  assign _zz__zz_when_Fp16Ops_l120_2_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_2_15};
  assign _zz__zz_fp_products_2 = _zz_when_Fp16Ops_l120_2[4 : 0];
  assign _zz__zz_when_Fp16Ops_l113_11 = {1'd0, _zz_when_Fp16Ops_l113_9};
  assign _zz__zz_when_Fp16Ops_l113_11_2 = _zz_when_Fp16Ops_l113_10;
  assign _zz__zz_when_Fp16Ops_l113_11_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_11_2};
  assign _zz__zz_when_Fp16Ops_l120_3_1 = ($signed(_zz__zz_when_Fp16Ops_l120_3_2) + $signed(_zz__zz_when_Fp16Ops_l120_3_10));
  assign _zz__zz_when_Fp16Ops_l120_3_2 = ($signed(_zz__zz_when_Fp16Ops_l120_3_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_3_3 = ($signed(_zz__zz_when_Fp16Ops_l120_3_4) + $signed(_zz__zz_when_Fp16Ops_l120_3_7));
  assign _zz__zz_when_Fp16Ops_l120_3_4 = _zz__zz_when_Fp16Ops_l120_3_5;
  assign _zz__zz_when_Fp16Ops_l120_3_6 = _zz_when_Fp16Ops_l68_6[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_3_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_3_6};
  assign _zz__zz_when_Fp16Ops_l120_3_7 = _zz__zz_when_Fp16Ops_l120_3_8;
  assign _zz__zz_when_Fp16Ops_l120_3_9 = _zz_when_Fp16Ops_l68_7[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_3_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_3_9};
  assign _zz__zz_when_Fp16Ops_l120_3_10 = _zz__zz_when_Fp16Ops_l120_3_11;
  assign _zz__zz_when_Fp16Ops_l120_3_12 = when_Fp16Ops_l100_3;
  assign _zz__zz_when_Fp16Ops_l120_3_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_3_12};
  assign _zz__zz_when_Fp16Ops_l120_3_13 = _zz__zz_when_Fp16Ops_l120_3_14;
  assign _zz__zz_when_Fp16Ops_l120_3_15 = when_Fp16Ops_l113_3;
  assign _zz__zz_when_Fp16Ops_l120_3_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_3_15};
  assign _zz__zz_fp_products_3 = _zz_when_Fp16Ops_l120_3[4 : 0];
  assign _zz__zz_when_Fp16Ops_l113_14 = {1'd0, _zz_when_Fp16Ops_l113_12};
  assign _zz__zz_when_Fp16Ops_l113_14_2 = _zz_when_Fp16Ops_l113_13;
  assign _zz__zz_when_Fp16Ops_l113_14_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_14_2};
  assign _zz__zz_when_Fp16Ops_l120_4_1 = ($signed(_zz__zz_when_Fp16Ops_l120_4_2) + $signed(_zz__zz_when_Fp16Ops_l120_4_10));
  assign _zz__zz_when_Fp16Ops_l120_4_2 = ($signed(_zz__zz_when_Fp16Ops_l120_4_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_4_3 = ($signed(_zz__zz_when_Fp16Ops_l120_4_4) + $signed(_zz__zz_when_Fp16Ops_l120_4_7));
  assign _zz__zz_when_Fp16Ops_l120_4_4 = _zz__zz_when_Fp16Ops_l120_4_5;
  assign _zz__zz_when_Fp16Ops_l120_4_6 = _zz_when_Fp16Ops_l68_8[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_4_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_4_6};
  assign _zz__zz_when_Fp16Ops_l120_4_7 = _zz__zz_when_Fp16Ops_l120_4_8;
  assign _zz__zz_when_Fp16Ops_l120_4_9 = _zz_when_Fp16Ops_l68_9[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_4_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_4_9};
  assign _zz__zz_when_Fp16Ops_l120_4_10 = _zz__zz_when_Fp16Ops_l120_4_11;
  assign _zz__zz_when_Fp16Ops_l120_4_12 = when_Fp16Ops_l100_4;
  assign _zz__zz_when_Fp16Ops_l120_4_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_4_12};
  assign _zz__zz_when_Fp16Ops_l120_4_13 = _zz__zz_when_Fp16Ops_l120_4_14;
  assign _zz__zz_when_Fp16Ops_l120_4_15 = when_Fp16Ops_l113_4;
  assign _zz__zz_when_Fp16Ops_l120_4_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_4_15};
  assign _zz__zz_fp_products_4 = _zz_when_Fp16Ops_l120_4[4 : 0];
  assign _zz__zz_when_Fp16Ops_l113_17 = {1'd0, _zz_when_Fp16Ops_l113_15};
  assign _zz__zz_when_Fp16Ops_l113_17_2 = _zz_when_Fp16Ops_l113_16;
  assign _zz__zz_when_Fp16Ops_l113_17_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_17_2};
  assign _zz__zz_when_Fp16Ops_l120_5_1 = ($signed(_zz__zz_when_Fp16Ops_l120_5_2) + $signed(_zz__zz_when_Fp16Ops_l120_5_10));
  assign _zz__zz_when_Fp16Ops_l120_5_2 = ($signed(_zz__zz_when_Fp16Ops_l120_5_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_5_3 = ($signed(_zz__zz_when_Fp16Ops_l120_5_4) + $signed(_zz__zz_when_Fp16Ops_l120_5_7));
  assign _zz__zz_when_Fp16Ops_l120_5_4 = _zz__zz_when_Fp16Ops_l120_5_5;
  assign _zz__zz_when_Fp16Ops_l120_5_6 = _zz_when_Fp16Ops_l68_10[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_5_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_5_6};
  assign _zz__zz_when_Fp16Ops_l120_5_7 = _zz__zz_when_Fp16Ops_l120_5_8;
  assign _zz__zz_when_Fp16Ops_l120_5_9 = _zz_when_Fp16Ops_l68_11[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_5_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_5_9};
  assign _zz__zz_when_Fp16Ops_l120_5_10 = _zz__zz_when_Fp16Ops_l120_5_11;
  assign _zz__zz_when_Fp16Ops_l120_5_12 = when_Fp16Ops_l100_5;
  assign _zz__zz_when_Fp16Ops_l120_5_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_5_12};
  assign _zz__zz_when_Fp16Ops_l120_5_13 = _zz__zz_when_Fp16Ops_l120_5_14;
  assign _zz__zz_when_Fp16Ops_l120_5_15 = when_Fp16Ops_l113_5;
  assign _zz__zz_when_Fp16Ops_l120_5_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_5_15};
  assign _zz__zz_fp_products_5 = _zz_when_Fp16Ops_l120_5[4 : 0];
  assign _zz__zz_when_Fp16Ops_l113_20 = {1'd0, _zz_when_Fp16Ops_l113_18};
  assign _zz__zz_when_Fp16Ops_l113_20_2 = _zz_when_Fp16Ops_l113_19;
  assign _zz__zz_when_Fp16Ops_l113_20_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_20_2};
  assign _zz__zz_when_Fp16Ops_l120_6_1 = ($signed(_zz__zz_when_Fp16Ops_l120_6_2) + $signed(_zz__zz_when_Fp16Ops_l120_6_10));
  assign _zz__zz_when_Fp16Ops_l120_6_2 = ($signed(_zz__zz_when_Fp16Ops_l120_6_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_6_3 = ($signed(_zz__zz_when_Fp16Ops_l120_6_4) + $signed(_zz__zz_when_Fp16Ops_l120_6_7));
  assign _zz__zz_when_Fp16Ops_l120_6_4 = _zz__zz_when_Fp16Ops_l120_6_5;
  assign _zz__zz_when_Fp16Ops_l120_6_6 = _zz_when_Fp16Ops_l68_12[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_6_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_6_6};
  assign _zz__zz_when_Fp16Ops_l120_6_7 = _zz__zz_when_Fp16Ops_l120_6_8;
  assign _zz__zz_when_Fp16Ops_l120_6_9 = _zz_when_Fp16Ops_l68_13[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_6_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_6_9};
  assign _zz__zz_when_Fp16Ops_l120_6_10 = _zz__zz_when_Fp16Ops_l120_6_11;
  assign _zz__zz_when_Fp16Ops_l120_6_12 = when_Fp16Ops_l100_6;
  assign _zz__zz_when_Fp16Ops_l120_6_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_6_12};
  assign _zz__zz_when_Fp16Ops_l120_6_13 = _zz__zz_when_Fp16Ops_l120_6_14;
  assign _zz__zz_when_Fp16Ops_l120_6_15 = when_Fp16Ops_l113_6;
  assign _zz__zz_when_Fp16Ops_l120_6_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_6_15};
  assign _zz__zz_fp_products_6 = _zz_when_Fp16Ops_l120_6[4 : 0];
  assign _zz__zz_when_Fp16Ops_l113_23 = {1'd0, _zz_when_Fp16Ops_l113_21};
  assign _zz__zz_when_Fp16Ops_l113_23_2 = _zz_when_Fp16Ops_l113_22;
  assign _zz__zz_when_Fp16Ops_l113_23_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_23_2};
  assign _zz__zz_when_Fp16Ops_l120_7_1 = ($signed(_zz__zz_when_Fp16Ops_l120_7_2) + $signed(_zz__zz_when_Fp16Ops_l120_7_10));
  assign _zz__zz_when_Fp16Ops_l120_7_2 = ($signed(_zz__zz_when_Fp16Ops_l120_7_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_7_3 = ($signed(_zz__zz_when_Fp16Ops_l120_7_4) + $signed(_zz__zz_when_Fp16Ops_l120_7_7));
  assign _zz__zz_when_Fp16Ops_l120_7_4 = _zz__zz_when_Fp16Ops_l120_7_5;
  assign _zz__zz_when_Fp16Ops_l120_7_6 = _zz_when_Fp16Ops_l68_14[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_7_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_7_6};
  assign _zz__zz_when_Fp16Ops_l120_7_7 = _zz__zz_when_Fp16Ops_l120_7_8;
  assign _zz__zz_when_Fp16Ops_l120_7_9 = _zz_when_Fp16Ops_l68_15[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_7_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_7_9};
  assign _zz__zz_when_Fp16Ops_l120_7_10 = _zz__zz_when_Fp16Ops_l120_7_11;
  assign _zz__zz_when_Fp16Ops_l120_7_12 = when_Fp16Ops_l100_7;
  assign _zz__zz_when_Fp16Ops_l120_7_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_7_12};
  assign _zz__zz_when_Fp16Ops_l120_7_13 = _zz__zz_when_Fp16Ops_l120_7_14;
  assign _zz__zz_when_Fp16Ops_l120_7_15 = when_Fp16Ops_l113_7;
  assign _zz__zz_when_Fp16Ops_l120_7_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_7_15};
  assign _zz__zz_fp_products_7 = _zz_when_Fp16Ops_l120_7[4 : 0];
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
  assign _zz__zz_fp_sum_l0_0 = _zz_when_Fp16Ops_l294[4 : 0];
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
  assign _zz__zz_fp_sum_l0_1 = _zz_when_Fp16Ops_l294_1[4 : 0];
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
  assign _zz__zz_fp_sum_l0_2 = _zz_when_Fp16Ops_l294_2[4 : 0];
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
  assign _zz__zz_fp_sum_l0_3 = _zz_when_Fp16Ops_l294_3[4 : 0];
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
  assign _zz__zz_fp_sum_l1_0 = _zz_when_Fp16Ops_l294_4[4 : 0];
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
  assign _zz__zz_fp_sum_l1_1 = _zz_when_Fp16Ops_l294_5[4 : 0];
  assign _zz__zz_when_Fp16Ops_l222_20 = {1'd0, _zz_when_Fp16Ops_l222_18};
  assign _zz__zz_when_Fp16Ops_l222_20_1 = {1'd0, _zz_when_Fp16Ops_l222_19};
  assign _zz__zz_when_Fp16Ops_l222_20_2 = {1'd0, _zz_when_Fp16Ops_l222_18};
  assign _zz__zz_when_Fp16Ops_l222_20_3 = {1'd0, _zz_when_Fp16Ops_l222_19};
  assign _zz__zz_when_Fp16Ops_l288_13_1 = _zz_when_Fp16Ops_l288_12[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_13 = {1'd0, _zz__zz_when_Fp16Ops_l288_13_1};
  assign _zz__zz_when_Fp16Ops_l288_13_3 = _zz_when_Fp16Ops_l288_12[1];
  assign _zz__zz_when_Fp16Ops_l288_13_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_13_3};
  assign _zz__zz_fp_dot_result_2 = ($signed(_zz__zz_fp_dot_result_2_1) - $signed(8'h0c));
  assign _zz__zz_fp_dot_result_2_1 = ($signed(_zz__zz_fp_dot_result_2_2) + $signed(_zz__zz_fp_dot_result_2_4));
  assign _zz__zz_fp_dot_result_2_2 = _zz__zz_fp_dot_result_2_3;
  assign _zz__zz_fp_dot_result_2_3 = {3'd0, _zz_fp_dot_result_1};
  assign _zz__zz_fp_dot_result_2_4 = _zz__zz_fp_dot_result_2_5;
  assign _zz__zz_fp_dot_result_2_5 = {4'd0, switch_Fp16Ops_l262_6};
  assign _zz__zz_fp_dot_result_2_6 = _zz__zz_fp_dot_result_2_7;
  assign _zz__zz_fp_dot_result_2_8 = when_Fp16Ops_l288_6;
  assign _zz__zz_fp_dot_result_2_7 = {7'd0, _zz__zz_fp_dot_result_2_8};
  assign _zz_fp_dot_result_4 = _zz_fp_dot_result_2[4 : 0];
  assign _zz__zz_when_MacArray_l199_1 = (- accum_int_0);
  assign _zz__zz_when_MacArray_l249_2 = {1'd0, _zz_when_MacArray_l249};
  assign _zz__zz_when_MacArray_l249_2_2 = _zz_when_MacArray_l249_1;
  assign _zz__zz_when_MacArray_l249_2_1 = {10'd0, _zz__zz_when_MacArray_l249_2_2};
  assign _zz__zz_when_MacArray_l255 = (_zz__zz_when_MacArray_l255_1 + 7'h0f);
  assign _zz__zz_when_MacArray_l255_1 = {2'd0, _zz_when_MacArray_l211};
  assign _zz__zz_when_MacArray_l255_3 = when_MacArray_l249;
  assign _zz__zz_when_MacArray_l255_2 = {6'd0, _zz__zz_when_MacArray_l255_3};
  assign _zz__zz_when_Fp16Ops_l113_26 = {1'd0, _zz_when_Fp16Ops_l113_24};
  assign _zz__zz_when_Fp16Ops_l113_26_2 = _zz_when_Fp16Ops_l113_25;
  assign _zz__zz_when_Fp16Ops_l113_26_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_26_2};
  assign _zz__zz_when_Fp16Ops_l120_8_1 = ($signed(_zz__zz_when_Fp16Ops_l120_8_2) + $signed(_zz__zz_when_Fp16Ops_l120_8_10));
  assign _zz__zz_when_Fp16Ops_l120_8_2 = ($signed(_zz__zz_when_Fp16Ops_l120_8_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_8_3 = ($signed(_zz__zz_when_Fp16Ops_l120_8_4) + $signed(_zz__zz_when_Fp16Ops_l120_8_7));
  assign _zz__zz_when_Fp16Ops_l120_8_4 = _zz__zz_when_Fp16Ops_l120_8_5;
  assign _zz__zz_when_Fp16Ops_l120_8_6 = _zz_when_Fp16Ops_l68_16[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_8_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_8_6};
  assign _zz__zz_when_Fp16Ops_l120_8_7 = _zz__zz_when_Fp16Ops_l120_8_8;
  assign _zz__zz_when_Fp16Ops_l120_8_9 = scale_regs_0[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_8_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_8_9};
  assign _zz__zz_when_Fp16Ops_l120_8_10 = _zz__zz_when_Fp16Ops_l120_8_11;
  assign _zz__zz_when_Fp16Ops_l120_8_12 = when_Fp16Ops_l100_8;
  assign _zz__zz_when_Fp16Ops_l120_8_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_8_12};
  assign _zz__zz_when_Fp16Ops_l120_8_13 = _zz__zz_when_Fp16Ops_l120_8_14;
  assign _zz__zz_when_Fp16Ops_l120_8_15 = when_Fp16Ops_l113_8;
  assign _zz__zz_when_Fp16Ops_l120_8_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_8_15};
  assign _zz__zz_dequant_fp16_0 = _zz_when_Fp16Ops_l120_8[4 : 0];
  assign _zz__zz_when_MacArray_l199_3 = (- accum_int_1);
  assign _zz__zz_when_MacArray_l249_5 = {1'd0, _zz_when_MacArray_l249_3};
  assign _zz__zz_when_MacArray_l249_5_2 = _zz_when_MacArray_l249_4;
  assign _zz__zz_when_MacArray_l249_5_1 = {10'd0, _zz__zz_when_MacArray_l249_5_2};
  assign _zz__zz_when_MacArray_l255_1_1 = (_zz__zz_when_MacArray_l255_1_2 + 7'h0f);
  assign _zz__zz_when_MacArray_l255_1_2 = {2'd0, _zz_when_MacArray_l211_1};
  assign _zz__zz_when_MacArray_l255_1_4 = when_MacArray_l249_1;
  assign _zz__zz_when_MacArray_l255_1_3 = {6'd0, _zz__zz_when_MacArray_l255_1_4};
  assign _zz__zz_when_Fp16Ops_l113_29 = {1'd0, _zz_when_Fp16Ops_l113_27};
  assign _zz__zz_when_Fp16Ops_l113_29_2 = _zz_when_Fp16Ops_l113_28;
  assign _zz__zz_when_Fp16Ops_l113_29_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_29_2};
  assign _zz__zz_when_Fp16Ops_l120_9_1 = ($signed(_zz__zz_when_Fp16Ops_l120_9_2) + $signed(_zz__zz_when_Fp16Ops_l120_9_10));
  assign _zz__zz_when_Fp16Ops_l120_9_2 = ($signed(_zz__zz_when_Fp16Ops_l120_9_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_9_3 = ($signed(_zz__zz_when_Fp16Ops_l120_9_4) + $signed(_zz__zz_when_Fp16Ops_l120_9_7));
  assign _zz__zz_when_Fp16Ops_l120_9_4 = _zz__zz_when_Fp16Ops_l120_9_5;
  assign _zz__zz_when_Fp16Ops_l120_9_6 = _zz_when_Fp16Ops_l68_18[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_9_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_9_6};
  assign _zz__zz_when_Fp16Ops_l120_9_7 = _zz__zz_when_Fp16Ops_l120_9_8;
  assign _zz__zz_when_Fp16Ops_l120_9_9 = scale_regs_1[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_9_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_9_9};
  assign _zz__zz_when_Fp16Ops_l120_9_10 = _zz__zz_when_Fp16Ops_l120_9_11;
  assign _zz__zz_when_Fp16Ops_l120_9_12 = when_Fp16Ops_l100_9;
  assign _zz__zz_when_Fp16Ops_l120_9_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_9_12};
  assign _zz__zz_when_Fp16Ops_l120_9_13 = _zz__zz_when_Fp16Ops_l120_9_14;
  assign _zz__zz_when_Fp16Ops_l120_9_15 = when_Fp16Ops_l113_9;
  assign _zz__zz_when_Fp16Ops_l120_9_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_9_15};
  assign _zz__zz_dequant_fp16_1 = _zz_when_Fp16Ops_l120_9[4 : 0];
  assign _zz__zz_when_MacArray_l199_5 = (- accum_int_2);
  assign _zz__zz_when_MacArray_l249_8 = {1'd0, _zz_when_MacArray_l249_6};
  assign _zz__zz_when_MacArray_l249_8_2 = _zz_when_MacArray_l249_7;
  assign _zz__zz_when_MacArray_l249_8_1 = {10'd0, _zz__zz_when_MacArray_l249_8_2};
  assign _zz__zz_when_MacArray_l255_2_1 = (_zz__zz_when_MacArray_l255_2_2 + 7'h0f);
  assign _zz__zz_when_MacArray_l255_2_2 = {2'd0, _zz_when_MacArray_l211_2};
  assign _zz__zz_when_MacArray_l255_2_4 = when_MacArray_l249_2;
  assign _zz__zz_when_MacArray_l255_2_3 = {6'd0, _zz__zz_when_MacArray_l255_2_4};
  assign _zz__zz_when_Fp16Ops_l113_32 = {1'd0, _zz_when_Fp16Ops_l113_30};
  assign _zz__zz_when_Fp16Ops_l113_32_2 = _zz_when_Fp16Ops_l113_31;
  assign _zz__zz_when_Fp16Ops_l113_32_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_32_2};
  assign _zz__zz_when_Fp16Ops_l120_10_1 = ($signed(_zz__zz_when_Fp16Ops_l120_10_2) + $signed(_zz__zz_when_Fp16Ops_l120_10_10));
  assign _zz__zz_when_Fp16Ops_l120_10_2 = ($signed(_zz__zz_when_Fp16Ops_l120_10_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_10_3 = ($signed(_zz__zz_when_Fp16Ops_l120_10_4) + $signed(_zz__zz_when_Fp16Ops_l120_10_7));
  assign _zz__zz_when_Fp16Ops_l120_10_4 = _zz__zz_when_Fp16Ops_l120_10_5;
  assign _zz__zz_when_Fp16Ops_l120_10_6 = _zz_when_Fp16Ops_l68_20[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_10_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_10_6};
  assign _zz__zz_when_Fp16Ops_l120_10_7 = _zz__zz_when_Fp16Ops_l120_10_8;
  assign _zz__zz_when_Fp16Ops_l120_10_9 = scale_regs_2[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_10_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_10_9};
  assign _zz__zz_when_Fp16Ops_l120_10_10 = _zz__zz_when_Fp16Ops_l120_10_11;
  assign _zz__zz_when_Fp16Ops_l120_10_12 = when_Fp16Ops_l100_10;
  assign _zz__zz_when_Fp16Ops_l120_10_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_10_12};
  assign _zz__zz_when_Fp16Ops_l120_10_13 = _zz__zz_when_Fp16Ops_l120_10_14;
  assign _zz__zz_when_Fp16Ops_l120_10_15 = when_Fp16Ops_l113_10;
  assign _zz__zz_when_Fp16Ops_l120_10_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_10_15};
  assign _zz__zz_dequant_fp16_2 = _zz_when_Fp16Ops_l120_10[4 : 0];
  assign _zz__zz_when_MacArray_l199_7 = (- accum_int_3);
  assign _zz__zz_when_MacArray_l249_11 = {1'd0, _zz_when_MacArray_l249_9};
  assign _zz__zz_when_MacArray_l249_11_2 = _zz_when_MacArray_l249_10;
  assign _zz__zz_when_MacArray_l249_11_1 = {10'd0, _zz__zz_when_MacArray_l249_11_2};
  assign _zz__zz_when_MacArray_l255_3_1 = (_zz__zz_when_MacArray_l255_3_2 + 7'h0f);
  assign _zz__zz_when_MacArray_l255_3_2 = {2'd0, _zz_when_MacArray_l211_3};
  assign _zz__zz_when_MacArray_l255_3_4 = when_MacArray_l249_3;
  assign _zz__zz_when_MacArray_l255_3_3 = {6'd0, _zz__zz_when_MacArray_l255_3_4};
  assign _zz__zz_when_Fp16Ops_l113_35 = {1'd0, _zz_when_Fp16Ops_l113_33};
  assign _zz__zz_when_Fp16Ops_l113_35_2 = _zz_when_Fp16Ops_l113_34;
  assign _zz__zz_when_Fp16Ops_l113_35_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_35_2};
  assign _zz__zz_when_Fp16Ops_l120_11_1 = ($signed(_zz__zz_when_Fp16Ops_l120_11_2) + $signed(_zz__zz_when_Fp16Ops_l120_11_10));
  assign _zz__zz_when_Fp16Ops_l120_11_2 = ($signed(_zz__zz_when_Fp16Ops_l120_11_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_11_3 = ($signed(_zz__zz_when_Fp16Ops_l120_11_4) + $signed(_zz__zz_when_Fp16Ops_l120_11_7));
  assign _zz__zz_when_Fp16Ops_l120_11_4 = _zz__zz_when_Fp16Ops_l120_11_5;
  assign _zz__zz_when_Fp16Ops_l120_11_6 = _zz_when_Fp16Ops_l68_22[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_11_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_11_6};
  assign _zz__zz_when_Fp16Ops_l120_11_7 = _zz__zz_when_Fp16Ops_l120_11_8;
  assign _zz__zz_when_Fp16Ops_l120_11_9 = scale_regs_3[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_11_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_11_9};
  assign _zz__zz_when_Fp16Ops_l120_11_10 = _zz__zz_when_Fp16Ops_l120_11_11;
  assign _zz__zz_when_Fp16Ops_l120_11_12 = when_Fp16Ops_l100_11;
  assign _zz__zz_when_Fp16Ops_l120_11_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_11_12};
  assign _zz__zz_when_Fp16Ops_l120_11_13 = _zz__zz_when_Fp16Ops_l120_11_14;
  assign _zz__zz_when_Fp16Ops_l120_11_15 = when_Fp16Ops_l113_11;
  assign _zz__zz_when_Fp16Ops_l120_11_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_11_15};
  assign _zz__zz_dequant_fp16_3 = _zz_when_Fp16Ops_l120_11[4 : 0];
  assign _zz__zz_when_MacArray_l199_9 = (- accum_int_4);
  assign _zz__zz_when_MacArray_l249_14 = {1'd0, _zz_when_MacArray_l249_12};
  assign _zz__zz_when_MacArray_l249_14_2 = _zz_when_MacArray_l249_13;
  assign _zz__zz_when_MacArray_l249_14_1 = {10'd0, _zz__zz_when_MacArray_l249_14_2};
  assign _zz__zz_when_MacArray_l255_4 = (_zz__zz_when_MacArray_l255_4_1 + 7'h0f);
  assign _zz__zz_when_MacArray_l255_4_1 = {2'd0, _zz_when_MacArray_l211_4};
  assign _zz__zz_when_MacArray_l255_4_3 = when_MacArray_l249_4;
  assign _zz__zz_when_MacArray_l255_4_2 = {6'd0, _zz__zz_when_MacArray_l255_4_3};
  assign _zz__zz_when_Fp16Ops_l113_38 = {1'd0, _zz_when_Fp16Ops_l113_36};
  assign _zz__zz_when_Fp16Ops_l113_38_2 = _zz_when_Fp16Ops_l113_37;
  assign _zz__zz_when_Fp16Ops_l113_38_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_38_2};
  assign _zz__zz_when_Fp16Ops_l120_12_1 = ($signed(_zz__zz_when_Fp16Ops_l120_12_2) + $signed(_zz__zz_when_Fp16Ops_l120_12_10));
  assign _zz__zz_when_Fp16Ops_l120_12_2 = ($signed(_zz__zz_when_Fp16Ops_l120_12_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_12_3 = ($signed(_zz__zz_when_Fp16Ops_l120_12_4) + $signed(_zz__zz_when_Fp16Ops_l120_12_7));
  assign _zz__zz_when_Fp16Ops_l120_12_4 = _zz__zz_when_Fp16Ops_l120_12_5;
  assign _zz__zz_when_Fp16Ops_l120_12_6 = _zz_when_Fp16Ops_l68_24[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_12_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_12_6};
  assign _zz__zz_when_Fp16Ops_l120_12_7 = _zz__zz_when_Fp16Ops_l120_12_8;
  assign _zz__zz_when_Fp16Ops_l120_12_9 = scale_regs_4[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_12_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_12_9};
  assign _zz__zz_when_Fp16Ops_l120_12_10 = _zz__zz_when_Fp16Ops_l120_12_11;
  assign _zz__zz_when_Fp16Ops_l120_12_12 = when_Fp16Ops_l100_12;
  assign _zz__zz_when_Fp16Ops_l120_12_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_12_12};
  assign _zz__zz_when_Fp16Ops_l120_12_13 = _zz__zz_when_Fp16Ops_l120_12_14;
  assign _zz__zz_when_Fp16Ops_l120_12_15 = when_Fp16Ops_l113_12;
  assign _zz__zz_when_Fp16Ops_l120_12_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_12_15};
  assign _zz__zz_dequant_fp16_4 = _zz_when_Fp16Ops_l120_12[4 : 0];
  assign _zz__zz_when_MacArray_l199_11 = (- accum_int_5);
  assign _zz__zz_when_MacArray_l249_17 = {1'd0, _zz_when_MacArray_l249_15};
  assign _zz__zz_when_MacArray_l249_17_2 = _zz_when_MacArray_l249_16;
  assign _zz__zz_when_MacArray_l249_17_1 = {10'd0, _zz__zz_when_MacArray_l249_17_2};
  assign _zz__zz_when_MacArray_l255_5 = (_zz__zz_when_MacArray_l255_5_1 + 7'h0f);
  assign _zz__zz_when_MacArray_l255_5_1 = {2'd0, _zz_when_MacArray_l211_5};
  assign _zz__zz_when_MacArray_l255_5_3 = when_MacArray_l249_5;
  assign _zz__zz_when_MacArray_l255_5_2 = {6'd0, _zz__zz_when_MacArray_l255_5_3};
  assign _zz__zz_when_Fp16Ops_l113_41 = {1'd0, _zz_when_Fp16Ops_l113_39};
  assign _zz__zz_when_Fp16Ops_l113_41_2 = _zz_when_Fp16Ops_l113_40;
  assign _zz__zz_when_Fp16Ops_l113_41_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_41_2};
  assign _zz__zz_when_Fp16Ops_l120_13_1 = ($signed(_zz__zz_when_Fp16Ops_l120_13_2) + $signed(_zz__zz_when_Fp16Ops_l120_13_10));
  assign _zz__zz_when_Fp16Ops_l120_13_2 = ($signed(_zz__zz_when_Fp16Ops_l120_13_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_13_3 = ($signed(_zz__zz_when_Fp16Ops_l120_13_4) + $signed(_zz__zz_when_Fp16Ops_l120_13_7));
  assign _zz__zz_when_Fp16Ops_l120_13_4 = _zz__zz_when_Fp16Ops_l120_13_5;
  assign _zz__zz_when_Fp16Ops_l120_13_6 = _zz_when_Fp16Ops_l68_26[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_13_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_13_6};
  assign _zz__zz_when_Fp16Ops_l120_13_7 = _zz__zz_when_Fp16Ops_l120_13_8;
  assign _zz__zz_when_Fp16Ops_l120_13_9 = scale_regs_5[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_13_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_13_9};
  assign _zz__zz_when_Fp16Ops_l120_13_10 = _zz__zz_when_Fp16Ops_l120_13_11;
  assign _zz__zz_when_Fp16Ops_l120_13_12 = when_Fp16Ops_l100_13;
  assign _zz__zz_when_Fp16Ops_l120_13_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_13_12};
  assign _zz__zz_when_Fp16Ops_l120_13_13 = _zz__zz_when_Fp16Ops_l120_13_14;
  assign _zz__zz_when_Fp16Ops_l120_13_15 = when_Fp16Ops_l113_13;
  assign _zz__zz_when_Fp16Ops_l120_13_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_13_15};
  assign _zz__zz_dequant_fp16_5 = _zz_when_Fp16Ops_l120_13[4 : 0];
  assign _zz__zz_when_MacArray_l199_13 = (- accum_int_6);
  assign _zz__zz_when_MacArray_l249_20 = {1'd0, _zz_when_MacArray_l249_18};
  assign _zz__zz_when_MacArray_l249_20_2 = _zz_when_MacArray_l249_19;
  assign _zz__zz_when_MacArray_l249_20_1 = {10'd0, _zz__zz_when_MacArray_l249_20_2};
  assign _zz__zz_when_MacArray_l255_6 = (_zz__zz_when_MacArray_l255_6_1 + 7'h0f);
  assign _zz__zz_when_MacArray_l255_6_1 = {2'd0, _zz_when_MacArray_l211_6};
  assign _zz__zz_when_MacArray_l255_6_3 = when_MacArray_l249_6;
  assign _zz__zz_when_MacArray_l255_6_2 = {6'd0, _zz__zz_when_MacArray_l255_6_3};
  assign _zz__zz_when_Fp16Ops_l113_44 = {1'd0, _zz_when_Fp16Ops_l113_42};
  assign _zz__zz_when_Fp16Ops_l113_44_2 = _zz_when_Fp16Ops_l113_43;
  assign _zz__zz_when_Fp16Ops_l113_44_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_44_2};
  assign _zz__zz_when_Fp16Ops_l120_14_1 = ($signed(_zz__zz_when_Fp16Ops_l120_14_2) + $signed(_zz__zz_when_Fp16Ops_l120_14_10));
  assign _zz__zz_when_Fp16Ops_l120_14_2 = ($signed(_zz__zz_when_Fp16Ops_l120_14_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_14_3 = ($signed(_zz__zz_when_Fp16Ops_l120_14_4) + $signed(_zz__zz_when_Fp16Ops_l120_14_7));
  assign _zz__zz_when_Fp16Ops_l120_14_4 = _zz__zz_when_Fp16Ops_l120_14_5;
  assign _zz__zz_when_Fp16Ops_l120_14_6 = _zz_when_Fp16Ops_l68_28[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_14_5 = {3'd0, _zz__zz_when_Fp16Ops_l120_14_6};
  assign _zz__zz_when_Fp16Ops_l120_14_7 = _zz__zz_when_Fp16Ops_l120_14_8;
  assign _zz__zz_when_Fp16Ops_l120_14_9 = scale_regs_6[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_14_8 = {3'd0, _zz__zz_when_Fp16Ops_l120_14_9};
  assign _zz__zz_when_Fp16Ops_l120_14_10 = _zz__zz_when_Fp16Ops_l120_14_11;
  assign _zz__zz_when_Fp16Ops_l120_14_12 = when_Fp16Ops_l100_14;
  assign _zz__zz_when_Fp16Ops_l120_14_11 = {7'd0, _zz__zz_when_Fp16Ops_l120_14_12};
  assign _zz__zz_when_Fp16Ops_l120_14_13 = _zz__zz_when_Fp16Ops_l120_14_14;
  assign _zz__zz_when_Fp16Ops_l120_14_15 = when_Fp16Ops_l113_14;
  assign _zz__zz_when_Fp16Ops_l120_14_14 = {7'd0, _zz__zz_when_Fp16Ops_l120_14_15};
  assign _zz__zz_dequant_fp16_6 = _zz_when_Fp16Ops_l120_14[4 : 0];
  assign _zz__zz_when_MacArray_l199_15 = (- accum_int_7);
  assign _zz__zz_when_MacArray_l249_23 = {1'd0, _zz_when_MacArray_l249_21};
  assign _zz__zz_when_MacArray_l249_23_2 = _zz_when_MacArray_l249_22;
  assign _zz__zz_when_MacArray_l249_23_1 = {10'd0, _zz__zz_when_MacArray_l249_23_2};
  assign _zz__zz_when_MacArray_l255_7 = (_zz__zz_when_MacArray_l255_7_1 + 7'h0f);
  assign _zz__zz_when_MacArray_l255_7_1 = {2'd0, _zz_when_MacArray_l211_7};
  assign _zz__zz_when_MacArray_l255_7_3 = when_MacArray_l249_7;
  assign _zz__zz_when_MacArray_l255_7_2 = {6'd0, _zz__zz_when_MacArray_l255_7_3};
  assign _zz__zz_when_Fp16Ops_l113_47 = {1'd0, _zz_when_Fp16Ops_l113_45};
  assign _zz__zz_when_Fp16Ops_l113_47_2 = _zz_when_Fp16Ops_l113_46;
  assign _zz__zz_when_Fp16Ops_l113_47_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_47_2};
  assign _zz__zz_when_Fp16Ops_l120_15 = ($signed(_zz__zz_when_Fp16Ops_l120_15_1) + $signed(_zz__zz_when_Fp16Ops_l120_15_9));
  assign _zz__zz_when_Fp16Ops_l120_15_1 = ($signed(_zz__zz_when_Fp16Ops_l120_15_2) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l120_15_2 = ($signed(_zz__zz_when_Fp16Ops_l120_15_3) + $signed(_zz__zz_when_Fp16Ops_l120_15_6));
  assign _zz__zz_when_Fp16Ops_l120_15_3 = _zz__zz_when_Fp16Ops_l120_15_4;
  assign _zz__zz_when_Fp16Ops_l120_15_5 = _zz_when_Fp16Ops_l68_30[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_15_4 = {3'd0, _zz__zz_when_Fp16Ops_l120_15_5};
  assign _zz__zz_when_Fp16Ops_l120_15_6 = _zz__zz_when_Fp16Ops_l120_15_7;
  assign _zz__zz_when_Fp16Ops_l120_15_8 = scale_regs_7[14 : 10];
  assign _zz__zz_when_Fp16Ops_l120_15_7 = {3'd0, _zz__zz_when_Fp16Ops_l120_15_8};
  assign _zz__zz_when_Fp16Ops_l120_15_9 = _zz__zz_when_Fp16Ops_l120_15_10;
  assign _zz__zz_when_Fp16Ops_l120_15_11 = when_Fp16Ops_l100_15;
  assign _zz__zz_when_Fp16Ops_l120_15_10 = {7'd0, _zz__zz_when_Fp16Ops_l120_15_11};
  assign _zz__zz_when_Fp16Ops_l120_15_12 = _zz__zz_when_Fp16Ops_l120_15_13;
  assign _zz__zz_when_Fp16Ops_l120_15_14 = when_Fp16Ops_l113_15;
  assign _zz__zz_when_Fp16Ops_l120_15_13 = {7'd0, _zz__zz_when_Fp16Ops_l120_15_14};
  assign _zz__zz_dequant_fp16_7 = _zz_when_Fp16Ops_l120_15[4 : 0];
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
  assign _zz__zz_accum_fp_0 = _zz_when_Fp16Ops_l294_6[4 : 0];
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
  assign _zz__zz_accum_fp_1 = _zz_when_Fp16Ops_l294_7[4 : 0];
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
  assign _zz__zz_accum_fp_2 = _zz_when_Fp16Ops_l294_8[4 : 0];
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
  assign _zz__zz_accum_fp_3 = _zz_when_Fp16Ops_l294_9[4 : 0];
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
  assign _zz__zz_accum_fp_4 = _zz_when_Fp16Ops_l294_10[4 : 0];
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
  assign _zz__zz_accum_fp_5 = _zz_when_Fp16Ops_l294_11[4 : 0];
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
  assign _zz__zz_accum_fp_6 = _zz_when_Fp16Ops_l294_12[4 : 0];
  assign _zz__zz_when_Fp16Ops_l222_44 = {1'd0, _zz_when_Fp16Ops_l222_42};
  assign _zz__zz_when_Fp16Ops_l222_44_1 = {1'd0, _zz_when_Fp16Ops_l222_43};
  assign _zz__zz_when_Fp16Ops_l222_44_2 = {1'd0, _zz_when_Fp16Ops_l222_42};
  assign _zz__zz_when_Fp16Ops_l222_44_3 = {1'd0, _zz_when_Fp16Ops_l222_43};
  assign _zz__zz_when_Fp16Ops_l288_29_1 = _zz_when_Fp16Ops_l288_28[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_29 = {1'd0, _zz__zz_when_Fp16Ops_l288_29_1};
  assign _zz__zz_when_Fp16Ops_l288_29_3 = _zz_when_Fp16Ops_l288_28[1];
  assign _zz__zz_when_Fp16Ops_l288_29_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_29_3};
  assign _zz__zz_when_Fp16Ops_l294_13 = ($signed(_zz__zz_when_Fp16Ops_l294_13_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l294_13_1 = ($signed(_zz__zz_when_Fp16Ops_l294_13_2) + $signed(_zz__zz_when_Fp16Ops_l294_13_4));
  assign _zz__zz_when_Fp16Ops_l294_13_2 = _zz__zz_when_Fp16Ops_l294_13_3;
  assign _zz__zz_when_Fp16Ops_l294_13_3 = {3'd0, _zz_when_Fp16Ops_l203_57};
  assign _zz__zz_when_Fp16Ops_l294_13_4 = _zz__zz_when_Fp16Ops_l294_13_5;
  assign _zz__zz_when_Fp16Ops_l294_13_5 = {4'd0, switch_Fp16Ops_l262_14};
  assign _zz__zz_when_Fp16Ops_l294_13_6 = _zz__zz_when_Fp16Ops_l294_13_7;
  assign _zz__zz_when_Fp16Ops_l294_13_8 = when_Fp16Ops_l288_14;
  assign _zz__zz_when_Fp16Ops_l294_13_7 = {7'd0, _zz__zz_when_Fp16Ops_l294_13_8};
  assign _zz__zz_accum_fp_7 = _zz_when_Fp16Ops_l294_13[4 : 0];
  assign MODE_W4A4 = 2'b00;
  assign MODE_W4A8 = 2'b01;
  assign MODE_FP16 = 2'b10;
  assign ST_IDLE = 2'b00;
  assign ST_COMPUTE = 2'b01;
  assign ST_DEQUANT = 2'b10;
  assign ST_DONE = 2'b11;
  assign _zz_dot_int_0 = {{28{_zz__zz_dot_int_0[3]}}, _zz__zz_dot_int_0};
  assign _zz_dot_int_0_1 = {{28{_zz__zz_dot_int_0_1[3]}}, _zz__zz_dot_int_0_1};
  assign _zz_dot_int_0_2 = {{28{_zz__zz_dot_int_0_2[3]}}, _zz__zz_dot_int_0_2};
  assign _zz_dot_int_0_3 = {{28{_zz__zz_dot_int_0_3[3]}}, _zz__zz_dot_int_0_3};
  assign _zz_dot_int_0_4 = {{28{_zz__zz_dot_int_0_4[3]}}, _zz__zz_dot_int_0_4};
  assign _zz_dot_int_0_5 = {{28{_zz__zz_dot_int_0_5[3]}}, _zz__zz_dot_int_0_5};
  assign _zz_dot_int_0_6 = {{28{_zz__zz_dot_int_0_6[3]}}, _zz__zz_dot_int_0_6};
  assign _zz_dot_int_0_7 = {{28{_zz__zz_dot_int_0_7[3]}}, _zz__zz_dot_int_0_7};
  assign dot_int_0 = ($signed(_zz_dot_int_0_8) + $signed(_zz_dot_int_0_47));
  assign _zz_dot_int_1 = {{28{_zz__zz_dot_int_1[3]}}, _zz__zz_dot_int_1};
  assign _zz_dot_int_1_1 = {{28{_zz__zz_dot_int_1_1[3]}}, _zz__zz_dot_int_1_1};
  assign _zz_dot_int_1_2 = {{28{_zz__zz_dot_int_1_2[3]}}, _zz__zz_dot_int_1_2};
  assign _zz_dot_int_1_3 = {{28{_zz__zz_dot_int_1_3[3]}}, _zz__zz_dot_int_1_3};
  assign _zz_dot_int_1_4 = {{28{_zz__zz_dot_int_1_4[3]}}, _zz__zz_dot_int_1_4};
  assign _zz_dot_int_1_5 = {{28{_zz__zz_dot_int_1_5[3]}}, _zz__zz_dot_int_1_5};
  assign _zz_dot_int_1_6 = {{28{_zz__zz_dot_int_1_6[3]}}, _zz__zz_dot_int_1_6};
  assign _zz_dot_int_1_7 = {{28{_zz__zz_dot_int_1_7[3]}}, _zz__zz_dot_int_1_7};
  assign dot_int_1 = ($signed(_zz_dot_int_1_8) + $signed(_zz_dot_int_1_47));
  assign _zz_dot_int_2 = {{28{_zz__zz_dot_int_2[3]}}, _zz__zz_dot_int_2};
  assign _zz_dot_int_2_1 = {{28{_zz__zz_dot_int_2_1[3]}}, _zz__zz_dot_int_2_1};
  assign _zz_dot_int_2_2 = {{28{_zz__zz_dot_int_2_2[3]}}, _zz__zz_dot_int_2_2};
  assign _zz_dot_int_2_3 = {{28{_zz__zz_dot_int_2_3[3]}}, _zz__zz_dot_int_2_3};
  assign _zz_dot_int_2_4 = {{28{_zz__zz_dot_int_2_4[3]}}, _zz__zz_dot_int_2_4};
  assign _zz_dot_int_2_5 = {{28{_zz__zz_dot_int_2_5[3]}}, _zz__zz_dot_int_2_5};
  assign _zz_dot_int_2_6 = {{28{_zz__zz_dot_int_2_6[3]}}, _zz__zz_dot_int_2_6};
  assign _zz_dot_int_2_7 = {{28{_zz__zz_dot_int_2_7[3]}}, _zz__zz_dot_int_2_7};
  assign dot_int_2 = ($signed(_zz_dot_int_2_8) + $signed(_zz_dot_int_2_47));
  assign _zz_dot_int_3 = {{28{_zz__zz_dot_int_3[3]}}, _zz__zz_dot_int_3};
  assign _zz_dot_int_3_1 = {{28{_zz__zz_dot_int_3_1[3]}}, _zz__zz_dot_int_3_1};
  assign _zz_dot_int_3_2 = {{28{_zz__zz_dot_int_3_2[3]}}, _zz__zz_dot_int_3_2};
  assign _zz_dot_int_3_3 = {{28{_zz__zz_dot_int_3_3[3]}}, _zz__zz_dot_int_3_3};
  assign _zz_dot_int_3_4 = {{28{_zz__zz_dot_int_3_4[3]}}, _zz__zz_dot_int_3_4};
  assign _zz_dot_int_3_5 = {{28{_zz__zz_dot_int_3_5[3]}}, _zz__zz_dot_int_3_5};
  assign _zz_dot_int_3_6 = {{28{_zz__zz_dot_int_3_6[3]}}, _zz__zz_dot_int_3_6};
  assign _zz_dot_int_3_7 = {{28{_zz__zz_dot_int_3_7[3]}}, _zz__zz_dot_int_3_7};
  assign dot_int_3 = ($signed(_zz_dot_int_3_8) + $signed(_zz_dot_int_3_47));
  assign _zz_dot_int_4 = {{28{_zz__zz_dot_int_4[3]}}, _zz__zz_dot_int_4};
  assign _zz_dot_int_4_1 = {{28{_zz__zz_dot_int_4_1[3]}}, _zz__zz_dot_int_4_1};
  assign _zz_dot_int_4_2 = {{28{_zz__zz_dot_int_4_2[3]}}, _zz__zz_dot_int_4_2};
  assign _zz_dot_int_4_3 = {{28{_zz__zz_dot_int_4_3[3]}}, _zz__zz_dot_int_4_3};
  assign _zz_dot_int_4_4 = {{28{_zz__zz_dot_int_4_4[3]}}, _zz__zz_dot_int_4_4};
  assign _zz_dot_int_4_5 = {{28{_zz__zz_dot_int_4_5[3]}}, _zz__zz_dot_int_4_5};
  assign _zz_dot_int_4_6 = {{28{_zz__zz_dot_int_4_6[3]}}, _zz__zz_dot_int_4_6};
  assign _zz_dot_int_4_7 = {{28{_zz__zz_dot_int_4_7[3]}}, _zz__zz_dot_int_4_7};
  assign dot_int_4 = ($signed(_zz_dot_int_4_8) + $signed(_zz_dot_int_4_47));
  assign _zz_dot_int_5 = {{28{_zz__zz_dot_int_5[3]}}, _zz__zz_dot_int_5};
  assign _zz_dot_int_5_1 = {{28{_zz__zz_dot_int_5_1[3]}}, _zz__zz_dot_int_5_1};
  assign _zz_dot_int_5_2 = {{28{_zz__zz_dot_int_5_2[3]}}, _zz__zz_dot_int_5_2};
  assign _zz_dot_int_5_3 = {{28{_zz__zz_dot_int_5_3[3]}}, _zz__zz_dot_int_5_3};
  assign _zz_dot_int_5_4 = {{28{_zz__zz_dot_int_5_4[3]}}, _zz__zz_dot_int_5_4};
  assign _zz_dot_int_5_5 = {{28{_zz__zz_dot_int_5_5[3]}}, _zz__zz_dot_int_5_5};
  assign _zz_dot_int_5_6 = {{28{_zz__zz_dot_int_5_6[3]}}, _zz__zz_dot_int_5_6};
  assign _zz_dot_int_5_7 = {{28{_zz__zz_dot_int_5_7[3]}}, _zz__zz_dot_int_5_7};
  assign dot_int_5 = ($signed(_zz_dot_int_5_8) + $signed(_zz_dot_int_5_47));
  assign _zz_dot_int_6 = {{28{_zz__zz_dot_int_6[3]}}, _zz__zz_dot_int_6};
  assign _zz_dot_int_6_1 = {{28{_zz__zz_dot_int_6_1[3]}}, _zz__zz_dot_int_6_1};
  assign _zz_dot_int_6_2 = {{28{_zz__zz_dot_int_6_2[3]}}, _zz__zz_dot_int_6_2};
  assign _zz_dot_int_6_3 = {{28{_zz__zz_dot_int_6_3[3]}}, _zz__zz_dot_int_6_3};
  assign _zz_dot_int_6_4 = {{28{_zz__zz_dot_int_6_4[3]}}, _zz__zz_dot_int_6_4};
  assign _zz_dot_int_6_5 = {{28{_zz__zz_dot_int_6_5[3]}}, _zz__zz_dot_int_6_5};
  assign _zz_dot_int_6_6 = {{28{_zz__zz_dot_int_6_6[3]}}, _zz__zz_dot_int_6_6};
  assign _zz_dot_int_6_7 = {{28{_zz__zz_dot_int_6_7[3]}}, _zz__zz_dot_int_6_7};
  assign dot_int_6 = ($signed(_zz_dot_int_6_8) + $signed(_zz_dot_int_6_47));
  assign _zz_dot_int_7 = {{28{_zz__zz_dot_int_7[3]}}, _zz__zz_dot_int_7};
  assign _zz_dot_int_7_1 = {{28{_zz__zz_dot_int_7_1[3]}}, _zz__zz_dot_int_7_1};
  assign _zz_dot_int_7_2 = {{28{_zz__zz_dot_int_7_2[3]}}, _zz__zz_dot_int_7_2};
  assign _zz_dot_int_7_3 = {{28{_zz__zz_dot_int_7_3[3]}}, _zz__zz_dot_int_7_3};
  assign _zz_dot_int_7_4 = {{28{_zz__zz_dot_int_7_4[3]}}, _zz__zz_dot_int_7_4};
  assign _zz_dot_int_7_5 = {{28{_zz__zz_dot_int_7_5[3]}}, _zz__zz_dot_int_7_5};
  assign _zz_dot_int_7_6 = {{28{_zz__zz_dot_int_7_6[3]}}, _zz__zz_dot_int_7_6};
  assign _zz_dot_int_7_7 = {{28{_zz__zz_dot_int_7_7[3]}}, _zz__zz_dot_int_7_7};
  assign dot_int_7 = ($signed(_zz_dot_int_7_8) + $signed(_zz_dot_int_7_47));
  assign _zz_when_Fp16Ops_l68 = lat_weights[15 : 0];
  assign _zz_when_Fp16Ops_l68_1 = lat_acts[15 : 0];
  assign _zz_fp_products_0_1 = (_zz_when_Fp16Ops_l68[15] ^ _zz_when_Fp16Ops_l68_1[15]);
  assign _zz_when_Fp16Ops_l70 = (_zz_when_Fp16Ops_l68[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_1 = (_zz_when_Fp16Ops_l68_1[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_2 = ((_zz_when_Fp16Ops_l68[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_3 = ((_zz_when_Fp16Ops_l68_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68 = (((_zz_when_Fp16Ops_l68[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l68_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_1[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68) begin
      _zz_fp_products_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70) begin
        _zz_fp_products_0 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72) begin
          _zz_fp_products_0 = {{_zz_fp_products_0_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74) begin
            _zz_fp_products_0 = {_zz_fp_products_0_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120) begin
              _zz_fp_products_0 = {{_zz_fp_products_0_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122) begin
                _zz_fp_products_0 = {_zz_fp_products_0_1,15'h0};
              end else begin
                _zz_fp_products_0 = {{_zz_fp_products_0_1,_zz__zz_fp_products_0},_zz_fp_products_0_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100 = ({1'b1,_zz_when_Fp16Ops_l68[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l68_1[9 : 0]});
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
      _zz_fp_products_0_2 = 10'h0;
    end else begin
      _zz_fp_products_0_2 = _zz_when_Fp16Ops_l113_2[9 : 0];
    end
  end

  assign when_Fp16Ops_l120 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120));
  assign when_Fp16Ops_l122 = ($signed(_zz_when_Fp16Ops_l120) <= $signed(8'h0));
  assign when_Fp16Ops_l70 = ((_zz_when_Fp16Ops_l70_2 && _zz_when_Fp16Ops_l70_1) || (_zz_when_Fp16Ops_l70 && _zz_when_Fp16Ops_l70_3));
  assign when_Fp16Ops_l72 = (_zz_when_Fp16Ops_l70_2 || _zz_when_Fp16Ops_l70_3);
  assign when_Fp16Ops_l74 = (_zz_when_Fp16Ops_l70 || _zz_when_Fp16Ops_l70_1);
  assign fp_products_0 = _zz_fp_products_0;
  assign _zz_when_Fp16Ops_l68_2 = lat_weights[31 : 16];
  assign _zz_when_Fp16Ops_l68_3 = lat_acts[31 : 16];
  assign _zz_fp_products_1_1 = (_zz_when_Fp16Ops_l68_2[15] ^ _zz_when_Fp16Ops_l68_3[15]);
  assign _zz_when_Fp16Ops_l70_4 = (_zz_when_Fp16Ops_l68_2[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_5 = (_zz_when_Fp16Ops_l68_3[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_6 = ((_zz_when_Fp16Ops_l68_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_2[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_7 = ((_zz_when_Fp16Ops_l68_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_1 = (((_zz_when_Fp16Ops_l68_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_2[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l68_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_3[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_1) begin
      _zz_fp_products_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_1) begin
        _zz_fp_products_1 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_1) begin
          _zz_fp_products_1 = {{_zz_fp_products_1_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_1) begin
            _zz_fp_products_1 = {_zz_fp_products_1_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_1) begin
              _zz_fp_products_1 = {{_zz_fp_products_1_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_1) begin
                _zz_fp_products_1 = {_zz_fp_products_1_1,15'h0};
              end else begin
                _zz_fp_products_1 = {{_zz_fp_products_1_1,_zz__zz_fp_products_1},_zz_fp_products_1_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100_1 = ({1'b1,_zz_when_Fp16Ops_l68_2[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l68_3[9 : 0]});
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
      _zz_fp_products_1_2 = 10'h0;
    end else begin
      _zz_fp_products_1_2 = _zz_when_Fp16Ops_l113_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_1 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_1));
  assign when_Fp16Ops_l122_1 = ($signed(_zz_when_Fp16Ops_l120_1) <= $signed(8'h0));
  assign when_Fp16Ops_l70_1 = ((_zz_when_Fp16Ops_l70_6 && _zz_when_Fp16Ops_l70_5) || (_zz_when_Fp16Ops_l70_4 && _zz_when_Fp16Ops_l70_7));
  assign when_Fp16Ops_l72_1 = (_zz_when_Fp16Ops_l70_6 || _zz_when_Fp16Ops_l70_7);
  assign when_Fp16Ops_l74_1 = (_zz_when_Fp16Ops_l70_4 || _zz_when_Fp16Ops_l70_5);
  assign fp_products_1 = _zz_fp_products_1;
  assign _zz_when_Fp16Ops_l68_4 = lat_weights[47 : 32];
  assign _zz_when_Fp16Ops_l68_5 = lat_acts[47 : 32];
  assign _zz_fp_products_2_1 = (_zz_when_Fp16Ops_l68_4[15] ^ _zz_when_Fp16Ops_l68_5[15]);
  assign _zz_when_Fp16Ops_l70_8 = (_zz_when_Fp16Ops_l68_4[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_9 = (_zz_when_Fp16Ops_l68_5[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_10 = ((_zz_when_Fp16Ops_l68_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_4[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_11 = ((_zz_when_Fp16Ops_l68_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_2 = (((_zz_when_Fp16Ops_l68_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_4[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l68_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_5[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_2) begin
      _zz_fp_products_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_2) begin
        _zz_fp_products_2 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_2) begin
          _zz_fp_products_2 = {{_zz_fp_products_2_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_2) begin
            _zz_fp_products_2 = {_zz_fp_products_2_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_2) begin
              _zz_fp_products_2 = {{_zz_fp_products_2_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_2) begin
                _zz_fp_products_2 = {_zz_fp_products_2_1,15'h0};
              end else begin
                _zz_fp_products_2 = {{_zz_fp_products_2_1,_zz__zz_fp_products_2},_zz_fp_products_2_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100_2 = ({1'b1,_zz_when_Fp16Ops_l68_4[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l68_5[9 : 0]});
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
      _zz_fp_products_2_2 = 10'h0;
    end else begin
      _zz_fp_products_2_2 = _zz_when_Fp16Ops_l113_8[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_2 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_2));
  assign when_Fp16Ops_l122_2 = ($signed(_zz_when_Fp16Ops_l120_2) <= $signed(8'h0));
  assign when_Fp16Ops_l70_2 = ((_zz_when_Fp16Ops_l70_10 && _zz_when_Fp16Ops_l70_9) || (_zz_when_Fp16Ops_l70_8 && _zz_when_Fp16Ops_l70_11));
  assign when_Fp16Ops_l72_2 = (_zz_when_Fp16Ops_l70_10 || _zz_when_Fp16Ops_l70_11);
  assign when_Fp16Ops_l74_2 = (_zz_when_Fp16Ops_l70_8 || _zz_when_Fp16Ops_l70_9);
  assign fp_products_2 = _zz_fp_products_2;
  assign _zz_when_Fp16Ops_l68_6 = lat_weights[63 : 48];
  assign _zz_when_Fp16Ops_l68_7 = lat_acts[63 : 48];
  assign _zz_fp_products_3_1 = (_zz_when_Fp16Ops_l68_6[15] ^ _zz_when_Fp16Ops_l68_7[15]);
  assign _zz_when_Fp16Ops_l70_12 = (_zz_when_Fp16Ops_l68_6[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_13 = (_zz_when_Fp16Ops_l68_7[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_14 = ((_zz_when_Fp16Ops_l68_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_6[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_15 = ((_zz_when_Fp16Ops_l68_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_3 = (((_zz_when_Fp16Ops_l68_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_6[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l68_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_7[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_3) begin
      _zz_fp_products_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_3) begin
        _zz_fp_products_3 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_3) begin
          _zz_fp_products_3 = {{_zz_fp_products_3_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_3) begin
            _zz_fp_products_3 = {_zz_fp_products_3_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_3) begin
              _zz_fp_products_3 = {{_zz_fp_products_3_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_3) begin
                _zz_fp_products_3 = {_zz_fp_products_3_1,15'h0};
              end else begin
                _zz_fp_products_3 = {{_zz_fp_products_3_1,_zz__zz_fp_products_3},_zz_fp_products_3_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100_3 = ({1'b1,_zz_when_Fp16Ops_l68_6[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l68_7[9 : 0]});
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
      _zz_fp_products_3_2 = 10'h0;
    end else begin
      _zz_fp_products_3_2 = _zz_when_Fp16Ops_l113_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_3 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_3));
  assign when_Fp16Ops_l122_3 = ($signed(_zz_when_Fp16Ops_l120_3) <= $signed(8'h0));
  assign when_Fp16Ops_l70_3 = ((_zz_when_Fp16Ops_l70_14 && _zz_when_Fp16Ops_l70_13) || (_zz_when_Fp16Ops_l70_12 && _zz_when_Fp16Ops_l70_15));
  assign when_Fp16Ops_l72_3 = (_zz_when_Fp16Ops_l70_14 || _zz_when_Fp16Ops_l70_15);
  assign when_Fp16Ops_l74_3 = (_zz_when_Fp16Ops_l70_12 || _zz_when_Fp16Ops_l70_13);
  assign fp_products_3 = _zz_fp_products_3;
  assign _zz_when_Fp16Ops_l68_8 = lat_weights[79 : 64];
  assign _zz_when_Fp16Ops_l68_9 = lat_acts[79 : 64];
  assign _zz_fp_products_4_1 = (_zz_when_Fp16Ops_l68_8[15] ^ _zz_when_Fp16Ops_l68_9[15]);
  assign _zz_when_Fp16Ops_l70_16 = (_zz_when_Fp16Ops_l68_8[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_17 = (_zz_when_Fp16Ops_l68_9[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_18 = ((_zz_when_Fp16Ops_l68_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_8[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_19 = ((_zz_when_Fp16Ops_l68_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_9[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_4 = (((_zz_when_Fp16Ops_l68_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_8[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l68_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_9[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_4) begin
      _zz_fp_products_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_4) begin
        _zz_fp_products_4 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_4) begin
          _zz_fp_products_4 = {{_zz_fp_products_4_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_4) begin
            _zz_fp_products_4 = {_zz_fp_products_4_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_4) begin
              _zz_fp_products_4 = {{_zz_fp_products_4_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_4) begin
                _zz_fp_products_4 = {_zz_fp_products_4_1,15'h0};
              end else begin
                _zz_fp_products_4 = {{_zz_fp_products_4_1,_zz__zz_fp_products_4},_zz_fp_products_4_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100_4 = ({1'b1,_zz_when_Fp16Ops_l68_8[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l68_9[9 : 0]});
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
      _zz_fp_products_4_2 = 10'h0;
    end else begin
      _zz_fp_products_4_2 = _zz_when_Fp16Ops_l113_14[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_4 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_4));
  assign when_Fp16Ops_l122_4 = ($signed(_zz_when_Fp16Ops_l120_4) <= $signed(8'h0));
  assign when_Fp16Ops_l70_4 = ((_zz_when_Fp16Ops_l70_18 && _zz_when_Fp16Ops_l70_17) || (_zz_when_Fp16Ops_l70_16 && _zz_when_Fp16Ops_l70_19));
  assign when_Fp16Ops_l72_4 = (_zz_when_Fp16Ops_l70_18 || _zz_when_Fp16Ops_l70_19);
  assign when_Fp16Ops_l74_4 = (_zz_when_Fp16Ops_l70_16 || _zz_when_Fp16Ops_l70_17);
  assign fp_products_4 = _zz_fp_products_4;
  assign _zz_when_Fp16Ops_l68_10 = lat_weights[95 : 80];
  assign _zz_when_Fp16Ops_l68_11 = lat_acts[95 : 80];
  assign _zz_fp_products_5_1 = (_zz_when_Fp16Ops_l68_10[15] ^ _zz_when_Fp16Ops_l68_11[15]);
  assign _zz_when_Fp16Ops_l70_20 = (_zz_when_Fp16Ops_l68_10[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_21 = (_zz_when_Fp16Ops_l68_11[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_22 = ((_zz_when_Fp16Ops_l68_10[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_10[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_23 = ((_zz_when_Fp16Ops_l68_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_11[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_5 = (((_zz_when_Fp16Ops_l68_10[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_10[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l68_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_11[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_5) begin
      _zz_fp_products_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_5) begin
        _zz_fp_products_5 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_5) begin
          _zz_fp_products_5 = {{_zz_fp_products_5_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_5) begin
            _zz_fp_products_5 = {_zz_fp_products_5_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_5) begin
              _zz_fp_products_5 = {{_zz_fp_products_5_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_5) begin
                _zz_fp_products_5 = {_zz_fp_products_5_1,15'h0};
              end else begin
                _zz_fp_products_5 = {{_zz_fp_products_5_1,_zz__zz_fp_products_5},_zz_fp_products_5_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100_5 = ({1'b1,_zz_when_Fp16Ops_l68_10[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l68_11[9 : 0]});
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
      _zz_fp_products_5_2 = 10'h0;
    end else begin
      _zz_fp_products_5_2 = _zz_when_Fp16Ops_l113_17[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_5 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_5));
  assign when_Fp16Ops_l122_5 = ($signed(_zz_when_Fp16Ops_l120_5) <= $signed(8'h0));
  assign when_Fp16Ops_l70_5 = ((_zz_when_Fp16Ops_l70_22 && _zz_when_Fp16Ops_l70_21) || (_zz_when_Fp16Ops_l70_20 && _zz_when_Fp16Ops_l70_23));
  assign when_Fp16Ops_l72_5 = (_zz_when_Fp16Ops_l70_22 || _zz_when_Fp16Ops_l70_23);
  assign when_Fp16Ops_l74_5 = (_zz_when_Fp16Ops_l70_20 || _zz_when_Fp16Ops_l70_21);
  assign fp_products_5 = _zz_fp_products_5;
  assign _zz_when_Fp16Ops_l68_12 = lat_weights[111 : 96];
  assign _zz_when_Fp16Ops_l68_13 = lat_acts[111 : 96];
  assign _zz_fp_products_6_1 = (_zz_when_Fp16Ops_l68_12[15] ^ _zz_when_Fp16Ops_l68_13[15]);
  assign _zz_when_Fp16Ops_l70_24 = (_zz_when_Fp16Ops_l68_12[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_25 = (_zz_when_Fp16Ops_l68_13[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_26 = ((_zz_when_Fp16Ops_l68_12[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_12[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_27 = ((_zz_when_Fp16Ops_l68_13[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_13[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_6 = (((_zz_when_Fp16Ops_l68_12[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_12[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l68_13[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_13[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_6) begin
      _zz_fp_products_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_6) begin
        _zz_fp_products_6 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_6) begin
          _zz_fp_products_6 = {{_zz_fp_products_6_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_6) begin
            _zz_fp_products_6 = {_zz_fp_products_6_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_6) begin
              _zz_fp_products_6 = {{_zz_fp_products_6_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_6) begin
                _zz_fp_products_6 = {_zz_fp_products_6_1,15'h0};
              end else begin
                _zz_fp_products_6 = {{_zz_fp_products_6_1,_zz__zz_fp_products_6},_zz_fp_products_6_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100_6 = ({1'b1,_zz_when_Fp16Ops_l68_12[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l68_13[9 : 0]});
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
      _zz_fp_products_6_2 = 10'h0;
    end else begin
      _zz_fp_products_6_2 = _zz_when_Fp16Ops_l113_20[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_6 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_6));
  assign when_Fp16Ops_l122_6 = ($signed(_zz_when_Fp16Ops_l120_6) <= $signed(8'h0));
  assign when_Fp16Ops_l70_6 = ((_zz_when_Fp16Ops_l70_26 && _zz_when_Fp16Ops_l70_25) || (_zz_when_Fp16Ops_l70_24 && _zz_when_Fp16Ops_l70_27));
  assign when_Fp16Ops_l72_6 = (_zz_when_Fp16Ops_l70_26 || _zz_when_Fp16Ops_l70_27);
  assign when_Fp16Ops_l74_6 = (_zz_when_Fp16Ops_l70_24 || _zz_when_Fp16Ops_l70_25);
  assign fp_products_6 = _zz_fp_products_6;
  assign _zz_when_Fp16Ops_l68_14 = lat_weights[127 : 112];
  assign _zz_when_Fp16Ops_l68_15 = lat_acts[127 : 112];
  assign _zz_fp_products_7_1 = (_zz_when_Fp16Ops_l68_14[15] ^ _zz_when_Fp16Ops_l68_15[15]);
  assign _zz_when_Fp16Ops_l70_28 = (_zz_when_Fp16Ops_l68_14[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_29 = (_zz_when_Fp16Ops_l68_15[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_30 = ((_zz_when_Fp16Ops_l68_14[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_14[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_31 = ((_zz_when_Fp16Ops_l68_15[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_15[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_7 = (((_zz_when_Fp16Ops_l68_14[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_14[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l68_15[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_15[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_7) begin
      _zz_fp_products_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_7) begin
        _zz_fp_products_7 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_7) begin
          _zz_fp_products_7 = {{_zz_fp_products_7_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_7) begin
            _zz_fp_products_7 = {_zz_fp_products_7_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_7) begin
              _zz_fp_products_7 = {{_zz_fp_products_7_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_7) begin
                _zz_fp_products_7 = {_zz_fp_products_7_1,15'h0};
              end else begin
                _zz_fp_products_7 = {{_zz_fp_products_7_1,_zz__zz_fp_products_7},_zz_fp_products_7_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100_7 = ({1'b1,_zz_when_Fp16Ops_l68_14[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l68_15[9 : 0]});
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
      _zz_fp_products_7_2 = 10'h0;
    end else begin
      _zz_fp_products_7_2 = _zz_when_Fp16Ops_l113_23[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_7 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_7));
  assign when_Fp16Ops_l122_7 = ($signed(_zz_when_Fp16Ops_l120_7) <= $signed(8'h0));
  assign when_Fp16Ops_l70_7 = ((_zz_when_Fp16Ops_l70_30 && _zz_when_Fp16Ops_l70_29) || (_zz_when_Fp16Ops_l70_28 && _zz_when_Fp16Ops_l70_31));
  assign when_Fp16Ops_l72_7 = (_zz_when_Fp16Ops_l70_30 || _zz_when_Fp16Ops_l70_31);
  assign when_Fp16Ops_l74_7 = (_zz_when_Fp16Ops_l70_28 || _zz_when_Fp16Ops_l70_29);
  assign fp_products_7 = _zz_fp_products_7;
  assign _zz_when_Fp16Ops_l163 = fp_products_0[15];
  assign _zz_when_Fp16Ops_l163_1 = fp_products_1[15];
  assign _zz_when_Fp16Ops_l203 = fp_products_0[14 : 10];
  assign _zz_when_Fp16Ops_l203_1 = fp_products_1[14 : 10];
  assign when_Fp16Ops_l174 = (fp_products_0[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176 = (fp_products_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168 = ((fp_products_0[14 : 10] == 5'h1f) && (fp_products_0[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170 = ((fp_products_1[14 : 10] == 5'h1f) && (fp_products_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160 = (((fp_products_0[14 : 10] == 5'h1f) && (fp_products_0[9 : 0] != 10'h0)) || ((fp_products_1[14 : 10] == 5'h1f) && (fp_products_1[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160) begin
      _zz_fp_sum_l0_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162) begin
        if(when_Fp16Ops_l163) begin
          _zz_fp_sum_l0_0 = 16'h7e00;
        end else begin
          _zz_fp_sum_l0_0 = fp_products_0;
        end
      end else begin
        if(when_Fp16Ops_l168) begin
          _zz_fp_sum_l0_0 = fp_products_0;
        end else begin
          if(when_Fp16Ops_l170) begin
            _zz_fp_sum_l0_0 = fp_products_1;
          end else begin
            if(when_Fp16Ops_l172) begin
              _zz_fp_sum_l0_0 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174) begin
                _zz_fp_sum_l0_0 = fp_products_1;
              end else begin
                if(when_Fp16Ops_l176) begin
                  _zz_fp_sum_l0_0 = fp_products_0;
                end else begin
                  if(when_Fp16Ops_l222) begin
                    _zz_fp_sum_l0_0 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294) begin
                      _zz_fp_sum_l0_0 = {{_zz_when_Fp16Ops_l214_3,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296) begin
                        _zz_fp_sum_l0_0 = {_zz_when_Fp16Ops_l214_3,15'h0};
                      end else begin
                        _zz_fp_sum_l0_0 = {{_zz_when_Fp16Ops_l214_3,_zz__zz_fp_sum_l0_0},_zz_fp_sum_l0_0_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214 = {1'b1,fp_products_0[9 : 0]};
  assign _zz_when_Fp16Ops_l214_1 = {1'b1,fp_products_1[9 : 0]};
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
      _zz_fp_sum_l0_0_1 = 10'h0;
    end else begin
      _zz_fp_sum_l0_0_1 = _zz_when_Fp16Ops_l288_1[9 : 0];
    end
  end

  assign when_Fp16Ops_l294 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294));
  assign when_Fp16Ops_l296 = ($signed(_zz_when_Fp16Ops_l294) <= $signed(8'h0));
  assign when_Fp16Ops_l162 = (when_Fp16Ops_l168 && when_Fp16Ops_l170);
  assign when_Fp16Ops_l172 = (when_Fp16Ops_l174 && when_Fp16Ops_l176);
  assign fp_sum_l0_0 = _zz_fp_sum_l0_0;
  assign _zz_when_Fp16Ops_l163_2 = fp_products_2[15];
  assign _zz_when_Fp16Ops_l163_3 = fp_products_3[15];
  assign _zz_when_Fp16Ops_l203_4 = fp_products_2[14 : 10];
  assign _zz_when_Fp16Ops_l203_5 = fp_products_3[14 : 10];
  assign when_Fp16Ops_l174_1 = (fp_products_2[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_1 = (fp_products_3[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_1 = ((fp_products_2[14 : 10] == 5'h1f) && (fp_products_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_1 = ((fp_products_3[14 : 10] == 5'h1f) && (fp_products_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_1 = (((fp_products_2[14 : 10] == 5'h1f) && (fp_products_2[9 : 0] != 10'h0)) || ((fp_products_3[14 : 10] == 5'h1f) && (fp_products_3[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_1) begin
      _zz_fp_sum_l0_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_1) begin
        if(when_Fp16Ops_l163_1) begin
          _zz_fp_sum_l0_1 = 16'h7e00;
        end else begin
          _zz_fp_sum_l0_1 = fp_products_2;
        end
      end else begin
        if(when_Fp16Ops_l168_1) begin
          _zz_fp_sum_l0_1 = fp_products_2;
        end else begin
          if(when_Fp16Ops_l170_1) begin
            _zz_fp_sum_l0_1 = fp_products_3;
          end else begin
            if(when_Fp16Ops_l172_1) begin
              _zz_fp_sum_l0_1 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_1) begin
                _zz_fp_sum_l0_1 = fp_products_3;
              end else begin
                if(when_Fp16Ops_l176_1) begin
                  _zz_fp_sum_l0_1 = fp_products_2;
                end else begin
                  if(when_Fp16Ops_l222_1) begin
                    _zz_fp_sum_l0_1 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_1) begin
                      _zz_fp_sum_l0_1 = {{_zz_when_Fp16Ops_l214_7,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_1) begin
                        _zz_fp_sum_l0_1 = {_zz_when_Fp16Ops_l214_7,15'h0};
                      end else begin
                        _zz_fp_sum_l0_1 = {{_zz_when_Fp16Ops_l214_7,_zz__zz_fp_sum_l0_1},_zz_fp_sum_l0_1_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_4 = {1'b1,fp_products_2[9 : 0]};
  assign _zz_when_Fp16Ops_l214_5 = {1'b1,fp_products_3[9 : 0]};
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
      _zz_fp_sum_l0_1_1 = 10'h0;
    end else begin
      _zz_fp_sum_l0_1_1 = _zz_when_Fp16Ops_l288_3[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_1 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_1));
  assign when_Fp16Ops_l296_1 = ($signed(_zz_when_Fp16Ops_l294_1) <= $signed(8'h0));
  assign when_Fp16Ops_l162_1 = (when_Fp16Ops_l168_1 && when_Fp16Ops_l170_1);
  assign when_Fp16Ops_l172_1 = (when_Fp16Ops_l174_1 && when_Fp16Ops_l176_1);
  assign fp_sum_l0_1 = _zz_fp_sum_l0_1;
  assign _zz_when_Fp16Ops_l163_4 = fp_products_4[15];
  assign _zz_when_Fp16Ops_l163_5 = fp_products_5[15];
  assign _zz_when_Fp16Ops_l203_8 = fp_products_4[14 : 10];
  assign _zz_when_Fp16Ops_l203_9 = fp_products_5[14 : 10];
  assign when_Fp16Ops_l174_2 = (fp_products_4[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_2 = (fp_products_5[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_2 = ((fp_products_4[14 : 10] == 5'h1f) && (fp_products_4[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_2 = ((fp_products_5[14 : 10] == 5'h1f) && (fp_products_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_2 = (((fp_products_4[14 : 10] == 5'h1f) && (fp_products_4[9 : 0] != 10'h0)) || ((fp_products_5[14 : 10] == 5'h1f) && (fp_products_5[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_2) begin
      _zz_fp_sum_l0_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_2) begin
        if(when_Fp16Ops_l163_2) begin
          _zz_fp_sum_l0_2 = 16'h7e00;
        end else begin
          _zz_fp_sum_l0_2 = fp_products_4;
        end
      end else begin
        if(when_Fp16Ops_l168_2) begin
          _zz_fp_sum_l0_2 = fp_products_4;
        end else begin
          if(when_Fp16Ops_l170_2) begin
            _zz_fp_sum_l0_2 = fp_products_5;
          end else begin
            if(when_Fp16Ops_l172_2) begin
              _zz_fp_sum_l0_2 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_2) begin
                _zz_fp_sum_l0_2 = fp_products_5;
              end else begin
                if(when_Fp16Ops_l176_2) begin
                  _zz_fp_sum_l0_2 = fp_products_4;
                end else begin
                  if(when_Fp16Ops_l222_2) begin
                    _zz_fp_sum_l0_2 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_2) begin
                      _zz_fp_sum_l0_2 = {{_zz_when_Fp16Ops_l214_11,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_2) begin
                        _zz_fp_sum_l0_2 = {_zz_when_Fp16Ops_l214_11,15'h0};
                      end else begin
                        _zz_fp_sum_l0_2 = {{_zz_when_Fp16Ops_l214_11,_zz__zz_fp_sum_l0_2},_zz_fp_sum_l0_2_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_8 = {1'b1,fp_products_4[9 : 0]};
  assign _zz_when_Fp16Ops_l214_9 = {1'b1,fp_products_5[9 : 0]};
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
      _zz_fp_sum_l0_2_1 = 10'h0;
    end else begin
      _zz_fp_sum_l0_2_1 = _zz_when_Fp16Ops_l288_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_2 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_2));
  assign when_Fp16Ops_l296_2 = ($signed(_zz_when_Fp16Ops_l294_2) <= $signed(8'h0));
  assign when_Fp16Ops_l162_2 = (when_Fp16Ops_l168_2 && when_Fp16Ops_l170_2);
  assign when_Fp16Ops_l172_2 = (when_Fp16Ops_l174_2 && when_Fp16Ops_l176_2);
  assign fp_sum_l0_2 = _zz_fp_sum_l0_2;
  assign _zz_when_Fp16Ops_l163_6 = fp_products_6[15];
  assign _zz_when_Fp16Ops_l163_7 = fp_products_7[15];
  assign _zz_when_Fp16Ops_l203_12 = fp_products_6[14 : 10];
  assign _zz_when_Fp16Ops_l203_13 = fp_products_7[14 : 10];
  assign when_Fp16Ops_l174_3 = (fp_products_6[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_3 = (fp_products_7[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_3 = ((fp_products_6[14 : 10] == 5'h1f) && (fp_products_6[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_3 = ((fp_products_7[14 : 10] == 5'h1f) && (fp_products_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_3 = (((fp_products_6[14 : 10] == 5'h1f) && (fp_products_6[9 : 0] != 10'h0)) || ((fp_products_7[14 : 10] == 5'h1f) && (fp_products_7[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_3) begin
      _zz_fp_sum_l0_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_3) begin
        if(when_Fp16Ops_l163_3) begin
          _zz_fp_sum_l0_3 = 16'h7e00;
        end else begin
          _zz_fp_sum_l0_3 = fp_products_6;
        end
      end else begin
        if(when_Fp16Ops_l168_3) begin
          _zz_fp_sum_l0_3 = fp_products_6;
        end else begin
          if(when_Fp16Ops_l170_3) begin
            _zz_fp_sum_l0_3 = fp_products_7;
          end else begin
            if(when_Fp16Ops_l172_3) begin
              _zz_fp_sum_l0_3 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_3) begin
                _zz_fp_sum_l0_3 = fp_products_7;
              end else begin
                if(when_Fp16Ops_l176_3) begin
                  _zz_fp_sum_l0_3 = fp_products_6;
                end else begin
                  if(when_Fp16Ops_l222_3) begin
                    _zz_fp_sum_l0_3 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_3) begin
                      _zz_fp_sum_l0_3 = {{_zz_when_Fp16Ops_l214_15,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_3) begin
                        _zz_fp_sum_l0_3 = {_zz_when_Fp16Ops_l214_15,15'h0};
                      end else begin
                        _zz_fp_sum_l0_3 = {{_zz_when_Fp16Ops_l214_15,_zz__zz_fp_sum_l0_3},_zz_fp_sum_l0_3_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_12 = {1'b1,fp_products_6[9 : 0]};
  assign _zz_when_Fp16Ops_l214_13 = {1'b1,fp_products_7[9 : 0]};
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
      _zz_fp_sum_l0_3_1 = 10'h0;
    end else begin
      _zz_fp_sum_l0_3_1 = _zz_when_Fp16Ops_l288_7[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_3 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_3));
  assign when_Fp16Ops_l296_3 = ($signed(_zz_when_Fp16Ops_l294_3) <= $signed(8'h0));
  assign when_Fp16Ops_l162_3 = (when_Fp16Ops_l168_3 && when_Fp16Ops_l170_3);
  assign when_Fp16Ops_l172_3 = (when_Fp16Ops_l174_3 && when_Fp16Ops_l176_3);
  assign fp_sum_l0_3 = _zz_fp_sum_l0_3;
  assign _zz_when_Fp16Ops_l163_8 = fp_sum_l0_0[15];
  assign _zz_when_Fp16Ops_l163_9 = fp_sum_l0_1[15];
  assign _zz_when_Fp16Ops_l203_16 = fp_sum_l0_0[14 : 10];
  assign _zz_when_Fp16Ops_l203_17 = fp_sum_l0_1[14 : 10];
  assign when_Fp16Ops_l174_4 = (fp_sum_l0_0[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_4 = (fp_sum_l0_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_4 = ((fp_sum_l0_0[14 : 10] == 5'h1f) && (fp_sum_l0_0[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_4 = ((fp_sum_l0_1[14 : 10] == 5'h1f) && (fp_sum_l0_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_4 = (((fp_sum_l0_0[14 : 10] == 5'h1f) && (fp_sum_l0_0[9 : 0] != 10'h0)) || ((fp_sum_l0_1[14 : 10] == 5'h1f) && (fp_sum_l0_1[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_4) begin
      _zz_fp_sum_l1_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_4) begin
        if(when_Fp16Ops_l163_4) begin
          _zz_fp_sum_l1_0 = 16'h7e00;
        end else begin
          _zz_fp_sum_l1_0 = fp_sum_l0_0;
        end
      end else begin
        if(when_Fp16Ops_l168_4) begin
          _zz_fp_sum_l1_0 = fp_sum_l0_0;
        end else begin
          if(when_Fp16Ops_l170_4) begin
            _zz_fp_sum_l1_0 = fp_sum_l0_1;
          end else begin
            if(when_Fp16Ops_l172_4) begin
              _zz_fp_sum_l1_0 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_4) begin
                _zz_fp_sum_l1_0 = fp_sum_l0_1;
              end else begin
                if(when_Fp16Ops_l176_4) begin
                  _zz_fp_sum_l1_0 = fp_sum_l0_0;
                end else begin
                  if(when_Fp16Ops_l222_4) begin
                    _zz_fp_sum_l1_0 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_4) begin
                      _zz_fp_sum_l1_0 = {{_zz_when_Fp16Ops_l214_19,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_4) begin
                        _zz_fp_sum_l1_0 = {_zz_when_Fp16Ops_l214_19,15'h0};
                      end else begin
                        _zz_fp_sum_l1_0 = {{_zz_when_Fp16Ops_l214_19,_zz__zz_fp_sum_l1_0},_zz_fp_sum_l1_0_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_16 = {1'b1,fp_sum_l0_0[9 : 0]};
  assign _zz_when_Fp16Ops_l214_17 = {1'b1,fp_sum_l0_1[9 : 0]};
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
      _zz_fp_sum_l1_0_1 = 10'h0;
    end else begin
      _zz_fp_sum_l1_0_1 = _zz_when_Fp16Ops_l288_9[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_4 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_4));
  assign when_Fp16Ops_l296_4 = ($signed(_zz_when_Fp16Ops_l294_4) <= $signed(8'h0));
  assign when_Fp16Ops_l162_4 = (when_Fp16Ops_l168_4 && when_Fp16Ops_l170_4);
  assign when_Fp16Ops_l172_4 = (when_Fp16Ops_l174_4 && when_Fp16Ops_l176_4);
  assign fp_sum_l1_0 = _zz_fp_sum_l1_0;
  assign _zz_when_Fp16Ops_l163_10 = fp_sum_l0_2[15];
  assign _zz_when_Fp16Ops_l163_11 = fp_sum_l0_3[15];
  assign _zz_when_Fp16Ops_l203_20 = fp_sum_l0_2[14 : 10];
  assign _zz_when_Fp16Ops_l203_21 = fp_sum_l0_3[14 : 10];
  assign when_Fp16Ops_l174_5 = (fp_sum_l0_2[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_5 = (fp_sum_l0_3[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_5 = ((fp_sum_l0_2[14 : 10] == 5'h1f) && (fp_sum_l0_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_5 = ((fp_sum_l0_3[14 : 10] == 5'h1f) && (fp_sum_l0_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_5 = (((fp_sum_l0_2[14 : 10] == 5'h1f) && (fp_sum_l0_2[9 : 0] != 10'h0)) || ((fp_sum_l0_3[14 : 10] == 5'h1f) && (fp_sum_l0_3[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_5) begin
      _zz_fp_sum_l1_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_5) begin
        if(when_Fp16Ops_l163_5) begin
          _zz_fp_sum_l1_1 = 16'h7e00;
        end else begin
          _zz_fp_sum_l1_1 = fp_sum_l0_2;
        end
      end else begin
        if(when_Fp16Ops_l168_5) begin
          _zz_fp_sum_l1_1 = fp_sum_l0_2;
        end else begin
          if(when_Fp16Ops_l170_5) begin
            _zz_fp_sum_l1_1 = fp_sum_l0_3;
          end else begin
            if(when_Fp16Ops_l172_5) begin
              _zz_fp_sum_l1_1 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_5) begin
                _zz_fp_sum_l1_1 = fp_sum_l0_3;
              end else begin
                if(when_Fp16Ops_l176_5) begin
                  _zz_fp_sum_l1_1 = fp_sum_l0_2;
                end else begin
                  if(when_Fp16Ops_l222_5) begin
                    _zz_fp_sum_l1_1 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_5) begin
                      _zz_fp_sum_l1_1 = {{_zz_when_Fp16Ops_l214_23,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_5) begin
                        _zz_fp_sum_l1_1 = {_zz_when_Fp16Ops_l214_23,15'h0};
                      end else begin
                        _zz_fp_sum_l1_1 = {{_zz_when_Fp16Ops_l214_23,_zz__zz_fp_sum_l1_1},_zz_fp_sum_l1_1_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_20 = {1'b1,fp_sum_l0_2[9 : 0]};
  assign _zz_when_Fp16Ops_l214_21 = {1'b1,fp_sum_l0_3[9 : 0]};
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
      _zz_fp_sum_l1_1_1 = 10'h0;
    end else begin
      _zz_fp_sum_l1_1_1 = _zz_when_Fp16Ops_l288_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_5 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_5));
  assign when_Fp16Ops_l296_5 = ($signed(_zz_when_Fp16Ops_l294_5) <= $signed(8'h0));
  assign when_Fp16Ops_l162_5 = (when_Fp16Ops_l168_5 && when_Fp16Ops_l170_5);
  assign when_Fp16Ops_l172_5 = (when_Fp16Ops_l174_5 && when_Fp16Ops_l176_5);
  assign fp_sum_l1_1 = _zz_fp_sum_l1_1;
  assign _zz_when_Fp16Ops_l163_12 = fp_sum_l1_0[15];
  assign _zz_when_Fp16Ops_l163_13 = fp_sum_l1_1[15];
  assign _zz_when_Fp16Ops_l203_24 = fp_sum_l1_0[14 : 10];
  assign _zz_when_Fp16Ops_l203_25 = fp_sum_l1_1[14 : 10];
  assign when_Fp16Ops_l174_6 = (fp_sum_l1_0[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_6 = (fp_sum_l1_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_6 = ((fp_sum_l1_0[14 : 10] == 5'h1f) && (fp_sum_l1_0[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_6 = ((fp_sum_l1_1[14 : 10] == 5'h1f) && (fp_sum_l1_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_6 = (((fp_sum_l1_0[14 : 10] == 5'h1f) && (fp_sum_l1_0[9 : 0] != 10'h0)) || ((fp_sum_l1_1[14 : 10] == 5'h1f) && (fp_sum_l1_1[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_6) begin
      fp_dot_result = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_6) begin
        if(when_Fp16Ops_l163_6) begin
          fp_dot_result = 16'h7e00;
        end else begin
          fp_dot_result = fp_sum_l1_0;
        end
      end else begin
        if(when_Fp16Ops_l168_6) begin
          fp_dot_result = fp_sum_l1_0;
        end else begin
          if(when_Fp16Ops_l170_6) begin
            fp_dot_result = fp_sum_l1_1;
          end else begin
            if(when_Fp16Ops_l172_6) begin
              fp_dot_result = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_6) begin
                fp_dot_result = fp_sum_l1_1;
              end else begin
                if(when_Fp16Ops_l176_6) begin
                  fp_dot_result = fp_sum_l1_0;
                end else begin
                  if(when_Fp16Ops_l222_6) begin
                    fp_dot_result = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_6) begin
                      fp_dot_result = {{_zz_fp_dot_result,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_6) begin
                        fp_dot_result = {_zz_fp_dot_result,15'h0};
                      end else begin
                        fp_dot_result = {{_zz_fp_dot_result,_zz_fp_dot_result_4},_zz_fp_dot_result_3};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_24 = {1'b1,fp_sum_l1_0[9 : 0]};
  assign _zz_when_Fp16Ops_l214_25 = {1'b1,fp_sum_l1_1[9 : 0]};
  assign _zz_when_Fp16Ops_l214_26 = ((_zz_when_Fp16Ops_l203_24 < _zz_when_Fp16Ops_l203_25) || ((_zz_when_Fp16Ops_l203_25 == _zz_when_Fp16Ops_l203_24) && (_zz_when_Fp16Ops_l214_24 < _zz_when_Fp16Ops_l214_25)));
  assign _zz_fp_dot_result = (_zz_when_Fp16Ops_l214_26 ? _zz_when_Fp16Ops_l163_13 : _zz_when_Fp16Ops_l163_12);
  assign _zz_fp_dot_result_1 = (_zz_when_Fp16Ops_l214_26 ? _zz_when_Fp16Ops_l203_25 : _zz_when_Fp16Ops_l203_24);
  assign _zz_when_Fp16Ops_l203_26 = (_zz_fp_dot_result_1 - (_zz_when_Fp16Ops_l214_26 ? _zz_when_Fp16Ops_l203_24 : _zz_when_Fp16Ops_l203_25));
  assign _zz_when_Fp16Ops_l222_18 = {(_zz_when_Fp16Ops_l214_26 ? _zz_when_Fp16Ops_l214_25 : _zz_when_Fp16Ops_l214_24),2'b00};
  assign when_Fp16Ops_l203_6 = (5'h0d <= _zz_when_Fp16Ops_l203_26);
  always @(*) begin
    if(when_Fp16Ops_l203_6) begin
      _zz_when_Fp16Ops_l222_19 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_19 = ({(_zz_when_Fp16Ops_l214_26 ? _zz_when_Fp16Ops_l214_24 : _zz_when_Fp16Ops_l214_25),2'b00} >>> _zz_when_Fp16Ops_l203_26);
    end
  end

  assign when_Fp16Ops_l214_6 = (_zz_fp_dot_result != (_zz_when_Fp16Ops_l214_26 ? _zz_when_Fp16Ops_l163_12 : _zz_when_Fp16Ops_l163_13));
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
  assign _zz_fp_dot_result_2 = ($signed(_zz__zz_fp_dot_result_2) + $signed(_zz__zz_fp_dot_result_2_6));
  always @(*) begin
    if(when_Fp16Ops_l288_6) begin
      _zz_fp_dot_result_3 = 10'h0;
    end else begin
      _zz_fp_dot_result_3 = _zz_when_Fp16Ops_l288_13[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_6 = ($signed(8'h1f) <= $signed(_zz_fp_dot_result_2));
  assign when_Fp16Ops_l296_6 = ($signed(_zz_fp_dot_result_2) <= $signed(8'h0));
  assign when_Fp16Ops_l162_6 = (when_Fp16Ops_l168_6 && when_Fp16Ops_l170_6);
  assign when_Fp16Ops_l172_6 = (when_Fp16Ops_l174_6 && when_Fp16Ops_l176_6);
  assign fp_row_idx = lat_weights[130 : 128];
  assign _zz_when_MacArray_l199 = accum_int_0[31];
  assign _zz_when_MacArray_l199_1 = (_zz_when_MacArray_l199 ? _zz__zz_when_MacArray_l199_1 : accum_int_0);
  assign when_MacArray_l192 = ($signed(accum_int_0) == $signed(32'h0));
  always @(*) begin
    if(when_MacArray_l192) begin
      _zz_when_Fp16Ops_l68_16 = 16'h0;
    end else begin
      if(when_MacArray_l255) begin
        _zz_when_Fp16Ops_l68_16 = {{_zz_when_MacArray_l199,5'h1f},10'h0};
      end else begin
        if(when_MacArray_l257) begin
          _zz_when_Fp16Ops_l68_16 = {_zz_when_MacArray_l199,15'h0};
        end else begin
          _zz_when_Fp16Ops_l68_16 = {{_zz_when_MacArray_l199,_zz_when_MacArray_l255[4 : 0]},_zz_when_Fp16Ops_l68_17};
        end
      end
    end
  end

  always @(*) begin
    _zz_when_MacArray_l211 = 5'h0;
    if(when_MacArray_l199) begin
      _zz_when_MacArray_l211 = 5'h01;
    end
    if(when_MacArray_l199_1) begin
      _zz_when_MacArray_l211 = 5'h02;
    end
    if(when_MacArray_l199_2) begin
      _zz_when_MacArray_l211 = 5'h03;
    end
    if(when_MacArray_l199_3) begin
      _zz_when_MacArray_l211 = 5'h04;
    end
    if(when_MacArray_l199_4) begin
      _zz_when_MacArray_l211 = 5'h05;
    end
    if(when_MacArray_l199_5) begin
      _zz_when_MacArray_l211 = 5'h06;
    end
    if(when_MacArray_l199_6) begin
      _zz_when_MacArray_l211 = 5'h07;
    end
    if(when_MacArray_l199_7) begin
      _zz_when_MacArray_l211 = 5'h08;
    end
    if(when_MacArray_l199_8) begin
      _zz_when_MacArray_l211 = 5'h09;
    end
    if(when_MacArray_l199_9) begin
      _zz_when_MacArray_l211 = 5'h0a;
    end
    if(when_MacArray_l199_10) begin
      _zz_when_MacArray_l211 = 5'h0b;
    end
    if(when_MacArray_l199_11) begin
      _zz_when_MacArray_l211 = 5'h0c;
    end
    if(when_MacArray_l199_12) begin
      _zz_when_MacArray_l211 = 5'h0d;
    end
    if(when_MacArray_l199_13) begin
      _zz_when_MacArray_l211 = 5'h0e;
    end
    if(when_MacArray_l199_14) begin
      _zz_when_MacArray_l211 = 5'h0f;
    end
    if(when_MacArray_l199_15) begin
      _zz_when_MacArray_l211 = 5'h10;
    end
    if(when_MacArray_l199_16) begin
      _zz_when_MacArray_l211 = 5'h11;
    end
    if(when_MacArray_l199_17) begin
      _zz_when_MacArray_l211 = 5'h12;
    end
    if(when_MacArray_l199_18) begin
      _zz_when_MacArray_l211 = 5'h13;
    end
    if(when_MacArray_l199_19) begin
      _zz_when_MacArray_l211 = 5'h14;
    end
    if(when_MacArray_l199_20) begin
      _zz_when_MacArray_l211 = 5'h15;
    end
    if(when_MacArray_l199_21) begin
      _zz_when_MacArray_l211 = 5'h16;
    end
    if(when_MacArray_l199_22) begin
      _zz_when_MacArray_l211 = 5'h17;
    end
    if(when_MacArray_l199_23) begin
      _zz_when_MacArray_l211 = 5'h18;
    end
    if(when_MacArray_l199_24) begin
      _zz_when_MacArray_l211 = 5'h19;
    end
    if(when_MacArray_l199_25) begin
      _zz_when_MacArray_l211 = 5'h1a;
    end
    if(when_MacArray_l199_26) begin
      _zz_when_MacArray_l211 = 5'h1b;
    end
    if(when_MacArray_l199_27) begin
      _zz_when_MacArray_l211 = 5'h1c;
    end
    if(when_MacArray_l199_28) begin
      _zz_when_MacArray_l211 = 5'h1d;
    end
    if(when_MacArray_l199_29) begin
      _zz_when_MacArray_l211 = 5'h1e;
    end
    if(when_MacArray_l199_30) begin
      _zz_when_MacArray_l211 = 5'h1f;
    end
  end

  assign when_MacArray_l199 = _zz_when_MacArray_l199_1[1];
  assign when_MacArray_l199_1 = _zz_when_MacArray_l199_1[2];
  assign when_MacArray_l199_2 = _zz_when_MacArray_l199_1[3];
  assign when_MacArray_l199_3 = _zz_when_MacArray_l199_1[4];
  assign when_MacArray_l199_4 = _zz_when_MacArray_l199_1[5];
  assign when_MacArray_l199_5 = _zz_when_MacArray_l199_1[6];
  assign when_MacArray_l199_6 = _zz_when_MacArray_l199_1[7];
  assign when_MacArray_l199_7 = _zz_when_MacArray_l199_1[8];
  assign when_MacArray_l199_8 = _zz_when_MacArray_l199_1[9];
  assign when_MacArray_l199_9 = _zz_when_MacArray_l199_1[10];
  assign when_MacArray_l199_10 = _zz_when_MacArray_l199_1[11];
  assign when_MacArray_l199_11 = _zz_when_MacArray_l199_1[12];
  assign when_MacArray_l199_12 = _zz_when_MacArray_l199_1[13];
  assign when_MacArray_l199_13 = _zz_when_MacArray_l199_1[14];
  assign when_MacArray_l199_14 = _zz_when_MacArray_l199_1[15];
  assign when_MacArray_l199_15 = _zz_when_MacArray_l199_1[16];
  assign when_MacArray_l199_16 = _zz_when_MacArray_l199_1[17];
  assign when_MacArray_l199_17 = _zz_when_MacArray_l199_1[18];
  assign when_MacArray_l199_18 = _zz_when_MacArray_l199_1[19];
  assign when_MacArray_l199_19 = _zz_when_MacArray_l199_1[20];
  assign when_MacArray_l199_20 = _zz_when_MacArray_l199_1[21];
  assign when_MacArray_l199_21 = _zz_when_MacArray_l199_1[22];
  assign when_MacArray_l199_22 = _zz_when_MacArray_l199_1[23];
  assign when_MacArray_l199_23 = _zz_when_MacArray_l199_1[24];
  assign when_MacArray_l199_24 = _zz_when_MacArray_l199_1[25];
  assign when_MacArray_l199_25 = _zz_when_MacArray_l199_1[26];
  assign when_MacArray_l199_26 = _zz_when_MacArray_l199_1[27];
  assign when_MacArray_l199_27 = _zz_when_MacArray_l199_1[28];
  assign when_MacArray_l199_28 = _zz_when_MacArray_l199_1[29];
  assign when_MacArray_l199_29 = _zz_when_MacArray_l199_1[30];
  assign when_MacArray_l199_30 = _zz_when_MacArray_l199_1[31];
  always @(*) begin
    _zz_when_MacArray_l249 = 10'h0;
    if(when_MacArray_l211) begin
      _zz_when_MacArray_l249 = 10'h0;
    end else begin
      if(when_MacArray_l212) begin
        _zz_when_MacArray_l249 = {_zz_when_MacArray_l199_1[0],9'h0};
      end else begin
        if(when_MacArray_l213) begin
          _zz_when_MacArray_l249 = {_zz_when_MacArray_l199_1[1 : 0],8'h0};
        end else begin
          if(when_MacArray_l214) begin
            _zz_when_MacArray_l249 = {_zz_when_MacArray_l199_1[2 : 0],7'h0};
          end else begin
            if(when_MacArray_l215) begin
              _zz_when_MacArray_l249 = {_zz_when_MacArray_l199_1[3 : 0],6'h0};
            end else begin
              if(when_MacArray_l216) begin
                _zz_when_MacArray_l249 = {_zz_when_MacArray_l199_1[4 : 0],5'h0};
              end else begin
                if(when_MacArray_l217) begin
                  _zz_when_MacArray_l249 = {_zz_when_MacArray_l199_1[5 : 0],4'b0000};
                end else begin
                  if(when_MacArray_l218) begin
                    _zz_when_MacArray_l249 = {_zz_when_MacArray_l199_1[6 : 0],3'b000};
                  end else begin
                    if(when_MacArray_l219) begin
                      _zz_when_MacArray_l249 = {_zz_when_MacArray_l199_1[7 : 0],2'b00};
                    end else begin
                      if(when_MacArray_l220) begin
                        _zz_when_MacArray_l249 = {_zz_when_MacArray_l199_1[8 : 0],1'b0};
                      end else begin
                        if(when_MacArray_l221) begin
                          _zz_when_MacArray_l249 = _zz_when_MacArray_l199_1[9 : 0];
                        end else begin
                          if(when_MacArray_l222) begin
                            _zz_when_MacArray_l249 = _zz_when_MacArray_l199_1[10 : 1];
                          end else begin
                            if(when_MacArray_l223) begin
                              _zz_when_MacArray_l249 = _zz_when_MacArray_l199_1[11 : 2];
                            end else begin
                              if(when_MacArray_l224) begin
                                _zz_when_MacArray_l249 = _zz_when_MacArray_l199_1[12 : 3];
                              end else begin
                                if(when_MacArray_l225) begin
                                  _zz_when_MacArray_l249 = _zz_when_MacArray_l199_1[13 : 4];
                                end else begin
                                  if(when_MacArray_l226) begin
                                    _zz_when_MacArray_l249 = _zz_when_MacArray_l199_1[14 : 5];
                                  end else begin
                                    if(when_MacArray_l227) begin
                                      _zz_when_MacArray_l249 = _zz_when_MacArray_l199_1[15 : 6];
                                    end else begin
                                      if(when_MacArray_l228) begin
                                        _zz_when_MacArray_l249 = _zz_when_MacArray_l199_1[16 : 7];
                                      end else begin
                                        if(when_MacArray_l229) begin
                                          _zz_when_MacArray_l249 = _zz_when_MacArray_l199_1[17 : 8];
                                        end else begin
                                          if(when_MacArray_l230) begin
                                            _zz_when_MacArray_l249 = _zz_when_MacArray_l199_1[18 : 9];
                                          end else begin
                                            if(when_MacArray_l231) begin
                                              _zz_when_MacArray_l249 = _zz_when_MacArray_l199_1[19 : 10];
                                            end else begin
                                              if(when_MacArray_l232) begin
                                                _zz_when_MacArray_l249 = _zz_when_MacArray_l199_1[20 : 11];
                                              end else begin
                                                if(when_MacArray_l233) begin
                                                  _zz_when_MacArray_l249 = _zz_when_MacArray_l199_1[21 : 12];
                                                end else begin
                                                  if(when_MacArray_l234) begin
                                                    _zz_when_MacArray_l249 = _zz_when_MacArray_l199_1[22 : 13];
                                                  end else begin
                                                    if(when_MacArray_l235) begin
                                                      _zz_when_MacArray_l249 = _zz_when_MacArray_l199_1[23 : 14];
                                                    end else begin
                                                      if(when_MacArray_l236) begin
                                                        _zz_when_MacArray_l249 = _zz_when_MacArray_l199_1[24 : 15];
                                                      end else begin
                                                        if(when_MacArray_l237) begin
                                                          _zz_when_MacArray_l249 = _zz_when_MacArray_l199_1[25 : 16];
                                                        end else begin
                                                          if(when_MacArray_l238) begin
                                                            _zz_when_MacArray_l249 = _zz_when_MacArray_l199_1[26 : 17];
                                                          end else begin
                                                            if(when_MacArray_l239) begin
                                                              _zz_when_MacArray_l249 = _zz_when_MacArray_l199_1[27 : 18];
                                                            end else begin
                                                              if(when_MacArray_l240) begin
                                                                _zz_when_MacArray_l249 = _zz_when_MacArray_l199_1[28 : 19];
                                                              end else begin
                                                                if(when_MacArray_l241) begin
                                                                  _zz_when_MacArray_l249 = _zz_when_MacArray_l199_1[29 : 20];
                                                                end else begin
                                                                  _zz_when_MacArray_l249 = _zz_when_MacArray_l199_1[30 : 21];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  always @(*) begin
    _zz_when_MacArray_l249_1 = 1'b0;
    if(when_MacArray_l211) begin
      _zz_when_MacArray_l249_1 = 1'b0;
    end else begin
      if(when_MacArray_l212) begin
        _zz_when_MacArray_l249_1 = 1'b0;
      end else begin
        if(when_MacArray_l213) begin
          _zz_when_MacArray_l249_1 = 1'b0;
        end else begin
          if(when_MacArray_l214) begin
            _zz_when_MacArray_l249_1 = 1'b0;
          end else begin
            if(when_MacArray_l215) begin
              _zz_when_MacArray_l249_1 = 1'b0;
            end else begin
              if(when_MacArray_l216) begin
                _zz_when_MacArray_l249_1 = 1'b0;
              end else begin
                if(when_MacArray_l217) begin
                  _zz_when_MacArray_l249_1 = 1'b0;
                end else begin
                  if(when_MacArray_l218) begin
                    _zz_when_MacArray_l249_1 = 1'b0;
                  end else begin
                    if(when_MacArray_l219) begin
                      _zz_when_MacArray_l249_1 = 1'b0;
                    end else begin
                      if(when_MacArray_l220) begin
                        _zz_when_MacArray_l249_1 = 1'b0;
                      end else begin
                        if(when_MacArray_l221) begin
                          _zz_when_MacArray_l249_1 = 1'b0;
                        end else begin
                          if(when_MacArray_l222) begin
                            _zz_when_MacArray_l249_1 = _zz_when_MacArray_l199_1[0];
                          end else begin
                            if(when_MacArray_l223) begin
                              _zz_when_MacArray_l249_1 = _zz_when_MacArray_l199_1[1];
                            end else begin
                              if(when_MacArray_l224) begin
                                _zz_when_MacArray_l249_1 = _zz_when_MacArray_l199_1[2];
                              end else begin
                                if(when_MacArray_l225) begin
                                  _zz_when_MacArray_l249_1 = _zz_when_MacArray_l199_1[3];
                                end else begin
                                  if(when_MacArray_l226) begin
                                    _zz_when_MacArray_l249_1 = _zz_when_MacArray_l199_1[4];
                                  end else begin
                                    if(when_MacArray_l227) begin
                                      _zz_when_MacArray_l249_1 = _zz_when_MacArray_l199_1[5];
                                    end else begin
                                      if(when_MacArray_l228) begin
                                        _zz_when_MacArray_l249_1 = _zz_when_MacArray_l199_1[6];
                                      end else begin
                                        if(when_MacArray_l229) begin
                                          _zz_when_MacArray_l249_1 = _zz_when_MacArray_l199_1[7];
                                        end else begin
                                          if(when_MacArray_l230) begin
                                            _zz_when_MacArray_l249_1 = _zz_when_MacArray_l199_1[8];
                                          end else begin
                                            if(when_MacArray_l231) begin
                                              _zz_when_MacArray_l249_1 = _zz_when_MacArray_l199_1[9];
                                            end else begin
                                              if(when_MacArray_l232) begin
                                                _zz_when_MacArray_l249_1 = _zz_when_MacArray_l199_1[10];
                                              end else begin
                                                if(when_MacArray_l233) begin
                                                  _zz_when_MacArray_l249_1 = _zz_when_MacArray_l199_1[11];
                                                end else begin
                                                  if(when_MacArray_l234) begin
                                                    _zz_when_MacArray_l249_1 = _zz_when_MacArray_l199_1[12];
                                                  end else begin
                                                    if(when_MacArray_l235) begin
                                                      _zz_when_MacArray_l249_1 = _zz_when_MacArray_l199_1[13];
                                                    end else begin
                                                      if(when_MacArray_l236) begin
                                                        _zz_when_MacArray_l249_1 = _zz_when_MacArray_l199_1[14];
                                                      end else begin
                                                        if(when_MacArray_l237) begin
                                                          _zz_when_MacArray_l249_1 = _zz_when_MacArray_l199_1[15];
                                                        end else begin
                                                          if(when_MacArray_l238) begin
                                                            _zz_when_MacArray_l249_1 = _zz_when_MacArray_l199_1[16];
                                                          end else begin
                                                            if(when_MacArray_l239) begin
                                                              _zz_when_MacArray_l249_1 = _zz_when_MacArray_l199_1[17];
                                                            end else begin
                                                              if(when_MacArray_l240) begin
                                                                _zz_when_MacArray_l249_1 = _zz_when_MacArray_l199_1[18];
                                                              end else begin
                                                                if(when_MacArray_l241) begin
                                                                  _zz_when_MacArray_l249_1 = _zz_when_MacArray_l199_1[19];
                                                                end else begin
                                                                  _zz_when_MacArray_l249_1 = _zz_when_MacArray_l199_1[20];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_MacArray_l211 = (_zz_when_MacArray_l211 == 5'h0);
  assign when_MacArray_l212 = (_zz_when_MacArray_l211 == 5'h01);
  assign when_MacArray_l213 = (_zz_when_MacArray_l211 == 5'h02);
  assign when_MacArray_l214 = (_zz_when_MacArray_l211 == 5'h03);
  assign when_MacArray_l215 = (_zz_when_MacArray_l211 == 5'h04);
  assign when_MacArray_l216 = (_zz_when_MacArray_l211 == 5'h05);
  assign when_MacArray_l217 = (_zz_when_MacArray_l211 == 5'h06);
  assign when_MacArray_l218 = (_zz_when_MacArray_l211 == 5'h07);
  assign when_MacArray_l219 = (_zz_when_MacArray_l211 == 5'h08);
  assign when_MacArray_l220 = (_zz_when_MacArray_l211 == 5'h09);
  assign when_MacArray_l221 = (_zz_when_MacArray_l211 == 5'h0a);
  assign when_MacArray_l222 = (_zz_when_MacArray_l211 == 5'h0b);
  assign when_MacArray_l223 = (_zz_when_MacArray_l211 == 5'h0c);
  assign when_MacArray_l224 = (_zz_when_MacArray_l211 == 5'h0d);
  assign when_MacArray_l225 = (_zz_when_MacArray_l211 == 5'h0e);
  assign when_MacArray_l226 = (_zz_when_MacArray_l211 == 5'h0f);
  assign when_MacArray_l227 = (_zz_when_MacArray_l211 == 5'h10);
  assign when_MacArray_l228 = (_zz_when_MacArray_l211 == 5'h11);
  assign when_MacArray_l229 = (_zz_when_MacArray_l211 == 5'h12);
  assign when_MacArray_l230 = (_zz_when_MacArray_l211 == 5'h13);
  assign when_MacArray_l231 = (_zz_when_MacArray_l211 == 5'h14);
  assign when_MacArray_l232 = (_zz_when_MacArray_l211 == 5'h15);
  assign when_MacArray_l233 = (_zz_when_MacArray_l211 == 5'h16);
  assign when_MacArray_l234 = (_zz_when_MacArray_l211 == 5'h17);
  assign when_MacArray_l235 = (_zz_when_MacArray_l211 == 5'h18);
  assign when_MacArray_l236 = (_zz_when_MacArray_l211 == 5'h19);
  assign when_MacArray_l237 = (_zz_when_MacArray_l211 == 5'h1a);
  assign when_MacArray_l238 = (_zz_when_MacArray_l211 == 5'h1b);
  assign when_MacArray_l239 = (_zz_when_MacArray_l211 == 5'h1c);
  assign when_MacArray_l240 = (_zz_when_MacArray_l211 == 5'h1d);
  assign when_MacArray_l241 = (_zz_when_MacArray_l211 == 5'h1e);
  assign _zz_when_MacArray_l249_2 = (_zz__zz_when_MacArray_l249_2 + _zz__zz_when_MacArray_l249_2_1);
  assign when_MacArray_l249 = _zz_when_MacArray_l249_2[10];
  assign _zz_when_MacArray_l255 = (_zz__zz_when_MacArray_l255 + _zz__zz_when_MacArray_l255_2);
  always @(*) begin
    if(when_MacArray_l249) begin
      _zz_when_Fp16Ops_l68_17 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l68_17 = _zz_when_MacArray_l249_2[9 : 0];
    end
  end

  assign when_MacArray_l255 = (7'h1f <= _zz_when_MacArray_l255);
  assign when_MacArray_l257 = (_zz_when_MacArray_l255 == 7'h0);
  assign _zz_dequant_fp16_0_1 = (_zz_when_Fp16Ops_l68_16[15] ^ scale_regs_0[15]);
  assign _zz_when_Fp16Ops_l70_32 = (_zz_when_Fp16Ops_l68_16[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_33 = (scale_regs_0[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_34 = ((_zz_when_Fp16Ops_l68_16[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_16[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_35 = ((scale_regs_0[14 : 10] == 5'h1f) && (scale_regs_0[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_8 = (((_zz_when_Fp16Ops_l68_16[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_16[9 : 0] != 10'h0)) || ((scale_regs_0[14 : 10] == 5'h1f) && (scale_regs_0[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_8) begin
      _zz_dequant_fp16_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_8) begin
        _zz_dequant_fp16_0 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_8) begin
          _zz_dequant_fp16_0 = {{_zz_dequant_fp16_0_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_8) begin
            _zz_dequant_fp16_0 = {_zz_dequant_fp16_0_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_8) begin
              _zz_dequant_fp16_0 = {{_zz_dequant_fp16_0_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_8) begin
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

  assign _zz_when_Fp16Ops_l100_8 = ({1'b1,_zz_when_Fp16Ops_l68_16[9 : 0]} * {1'b1,scale_regs_0[9 : 0]});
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
      _zz_dequant_fp16_0_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_0_2 = _zz_when_Fp16Ops_l113_26[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_8 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_8));
  assign when_Fp16Ops_l122_8 = ($signed(_zz_when_Fp16Ops_l120_8) <= $signed(8'h0));
  assign when_Fp16Ops_l70_8 = ((_zz_when_Fp16Ops_l70_34 && _zz_when_Fp16Ops_l70_33) || (_zz_when_Fp16Ops_l70_32 && _zz_when_Fp16Ops_l70_35));
  assign when_Fp16Ops_l72_8 = (_zz_when_Fp16Ops_l70_34 || _zz_when_Fp16Ops_l70_35);
  assign when_Fp16Ops_l74_8 = (_zz_when_Fp16Ops_l70_32 || _zz_when_Fp16Ops_l70_33);
  assign dequant_fp16_0 = _zz_dequant_fp16_0;
  assign _zz_when_MacArray_l199_2 = accum_int_1[31];
  assign _zz_when_MacArray_l199_3 = (_zz_when_MacArray_l199_2 ? _zz__zz_when_MacArray_l199_3 : accum_int_1);
  assign when_MacArray_l192_1 = ($signed(accum_int_1) == $signed(32'h0));
  always @(*) begin
    if(when_MacArray_l192_1) begin
      _zz_when_Fp16Ops_l68_18 = 16'h0;
    end else begin
      if(when_MacArray_l255_1) begin
        _zz_when_Fp16Ops_l68_18 = {{_zz_when_MacArray_l199_2,5'h1f},10'h0};
      end else begin
        if(when_MacArray_l257_1) begin
          _zz_when_Fp16Ops_l68_18 = {_zz_when_MacArray_l199_2,15'h0};
        end else begin
          _zz_when_Fp16Ops_l68_18 = {{_zz_when_MacArray_l199_2,_zz_when_MacArray_l255_1[4 : 0]},_zz_when_Fp16Ops_l68_19};
        end
      end
    end
  end

  always @(*) begin
    _zz_when_MacArray_l211_1 = 5'h0;
    if(when_MacArray_l199_31) begin
      _zz_when_MacArray_l211_1 = 5'h01;
    end
    if(when_MacArray_l199_32) begin
      _zz_when_MacArray_l211_1 = 5'h02;
    end
    if(when_MacArray_l199_33) begin
      _zz_when_MacArray_l211_1 = 5'h03;
    end
    if(when_MacArray_l199_34) begin
      _zz_when_MacArray_l211_1 = 5'h04;
    end
    if(when_MacArray_l199_35) begin
      _zz_when_MacArray_l211_1 = 5'h05;
    end
    if(when_MacArray_l199_36) begin
      _zz_when_MacArray_l211_1 = 5'h06;
    end
    if(when_MacArray_l199_37) begin
      _zz_when_MacArray_l211_1 = 5'h07;
    end
    if(when_MacArray_l199_38) begin
      _zz_when_MacArray_l211_1 = 5'h08;
    end
    if(when_MacArray_l199_39) begin
      _zz_when_MacArray_l211_1 = 5'h09;
    end
    if(when_MacArray_l199_40) begin
      _zz_when_MacArray_l211_1 = 5'h0a;
    end
    if(when_MacArray_l199_41) begin
      _zz_when_MacArray_l211_1 = 5'h0b;
    end
    if(when_MacArray_l199_42) begin
      _zz_when_MacArray_l211_1 = 5'h0c;
    end
    if(when_MacArray_l199_43) begin
      _zz_when_MacArray_l211_1 = 5'h0d;
    end
    if(when_MacArray_l199_44) begin
      _zz_when_MacArray_l211_1 = 5'h0e;
    end
    if(when_MacArray_l199_45) begin
      _zz_when_MacArray_l211_1 = 5'h0f;
    end
    if(when_MacArray_l199_46) begin
      _zz_when_MacArray_l211_1 = 5'h10;
    end
    if(when_MacArray_l199_47) begin
      _zz_when_MacArray_l211_1 = 5'h11;
    end
    if(when_MacArray_l199_48) begin
      _zz_when_MacArray_l211_1 = 5'h12;
    end
    if(when_MacArray_l199_49) begin
      _zz_when_MacArray_l211_1 = 5'h13;
    end
    if(when_MacArray_l199_50) begin
      _zz_when_MacArray_l211_1 = 5'h14;
    end
    if(when_MacArray_l199_51) begin
      _zz_when_MacArray_l211_1 = 5'h15;
    end
    if(when_MacArray_l199_52) begin
      _zz_when_MacArray_l211_1 = 5'h16;
    end
    if(when_MacArray_l199_53) begin
      _zz_when_MacArray_l211_1 = 5'h17;
    end
    if(when_MacArray_l199_54) begin
      _zz_when_MacArray_l211_1 = 5'h18;
    end
    if(when_MacArray_l199_55) begin
      _zz_when_MacArray_l211_1 = 5'h19;
    end
    if(when_MacArray_l199_56) begin
      _zz_when_MacArray_l211_1 = 5'h1a;
    end
    if(when_MacArray_l199_57) begin
      _zz_when_MacArray_l211_1 = 5'h1b;
    end
    if(when_MacArray_l199_58) begin
      _zz_when_MacArray_l211_1 = 5'h1c;
    end
    if(when_MacArray_l199_59) begin
      _zz_when_MacArray_l211_1 = 5'h1d;
    end
    if(when_MacArray_l199_60) begin
      _zz_when_MacArray_l211_1 = 5'h1e;
    end
    if(when_MacArray_l199_61) begin
      _zz_when_MacArray_l211_1 = 5'h1f;
    end
  end

  assign when_MacArray_l199_31 = _zz_when_MacArray_l199_3[1];
  assign when_MacArray_l199_32 = _zz_when_MacArray_l199_3[2];
  assign when_MacArray_l199_33 = _zz_when_MacArray_l199_3[3];
  assign when_MacArray_l199_34 = _zz_when_MacArray_l199_3[4];
  assign when_MacArray_l199_35 = _zz_when_MacArray_l199_3[5];
  assign when_MacArray_l199_36 = _zz_when_MacArray_l199_3[6];
  assign when_MacArray_l199_37 = _zz_when_MacArray_l199_3[7];
  assign when_MacArray_l199_38 = _zz_when_MacArray_l199_3[8];
  assign when_MacArray_l199_39 = _zz_when_MacArray_l199_3[9];
  assign when_MacArray_l199_40 = _zz_when_MacArray_l199_3[10];
  assign when_MacArray_l199_41 = _zz_when_MacArray_l199_3[11];
  assign when_MacArray_l199_42 = _zz_when_MacArray_l199_3[12];
  assign when_MacArray_l199_43 = _zz_when_MacArray_l199_3[13];
  assign when_MacArray_l199_44 = _zz_when_MacArray_l199_3[14];
  assign when_MacArray_l199_45 = _zz_when_MacArray_l199_3[15];
  assign when_MacArray_l199_46 = _zz_when_MacArray_l199_3[16];
  assign when_MacArray_l199_47 = _zz_when_MacArray_l199_3[17];
  assign when_MacArray_l199_48 = _zz_when_MacArray_l199_3[18];
  assign when_MacArray_l199_49 = _zz_when_MacArray_l199_3[19];
  assign when_MacArray_l199_50 = _zz_when_MacArray_l199_3[20];
  assign when_MacArray_l199_51 = _zz_when_MacArray_l199_3[21];
  assign when_MacArray_l199_52 = _zz_when_MacArray_l199_3[22];
  assign when_MacArray_l199_53 = _zz_when_MacArray_l199_3[23];
  assign when_MacArray_l199_54 = _zz_when_MacArray_l199_3[24];
  assign when_MacArray_l199_55 = _zz_when_MacArray_l199_3[25];
  assign when_MacArray_l199_56 = _zz_when_MacArray_l199_3[26];
  assign when_MacArray_l199_57 = _zz_when_MacArray_l199_3[27];
  assign when_MacArray_l199_58 = _zz_when_MacArray_l199_3[28];
  assign when_MacArray_l199_59 = _zz_when_MacArray_l199_3[29];
  assign when_MacArray_l199_60 = _zz_when_MacArray_l199_3[30];
  assign when_MacArray_l199_61 = _zz_when_MacArray_l199_3[31];
  always @(*) begin
    _zz_when_MacArray_l249_3 = 10'h0;
    if(when_MacArray_l211_1) begin
      _zz_when_MacArray_l249_3 = 10'h0;
    end else begin
      if(when_MacArray_l212_1) begin
        _zz_when_MacArray_l249_3 = {_zz_when_MacArray_l199_3[0],9'h0};
      end else begin
        if(when_MacArray_l213_1) begin
          _zz_when_MacArray_l249_3 = {_zz_when_MacArray_l199_3[1 : 0],8'h0};
        end else begin
          if(when_MacArray_l214_1) begin
            _zz_when_MacArray_l249_3 = {_zz_when_MacArray_l199_3[2 : 0],7'h0};
          end else begin
            if(when_MacArray_l215_1) begin
              _zz_when_MacArray_l249_3 = {_zz_when_MacArray_l199_3[3 : 0],6'h0};
            end else begin
              if(when_MacArray_l216_1) begin
                _zz_when_MacArray_l249_3 = {_zz_when_MacArray_l199_3[4 : 0],5'h0};
              end else begin
                if(when_MacArray_l217_1) begin
                  _zz_when_MacArray_l249_3 = {_zz_when_MacArray_l199_3[5 : 0],4'b0000};
                end else begin
                  if(when_MacArray_l218_1) begin
                    _zz_when_MacArray_l249_3 = {_zz_when_MacArray_l199_3[6 : 0],3'b000};
                  end else begin
                    if(when_MacArray_l219_1) begin
                      _zz_when_MacArray_l249_3 = {_zz_when_MacArray_l199_3[7 : 0],2'b00};
                    end else begin
                      if(when_MacArray_l220_1) begin
                        _zz_when_MacArray_l249_3 = {_zz_when_MacArray_l199_3[8 : 0],1'b0};
                      end else begin
                        if(when_MacArray_l221_1) begin
                          _zz_when_MacArray_l249_3 = _zz_when_MacArray_l199_3[9 : 0];
                        end else begin
                          if(when_MacArray_l222_1) begin
                            _zz_when_MacArray_l249_3 = _zz_when_MacArray_l199_3[10 : 1];
                          end else begin
                            if(when_MacArray_l223_1) begin
                              _zz_when_MacArray_l249_3 = _zz_when_MacArray_l199_3[11 : 2];
                            end else begin
                              if(when_MacArray_l224_1) begin
                                _zz_when_MacArray_l249_3 = _zz_when_MacArray_l199_3[12 : 3];
                              end else begin
                                if(when_MacArray_l225_1) begin
                                  _zz_when_MacArray_l249_3 = _zz_when_MacArray_l199_3[13 : 4];
                                end else begin
                                  if(when_MacArray_l226_1) begin
                                    _zz_when_MacArray_l249_3 = _zz_when_MacArray_l199_3[14 : 5];
                                  end else begin
                                    if(when_MacArray_l227_1) begin
                                      _zz_when_MacArray_l249_3 = _zz_when_MacArray_l199_3[15 : 6];
                                    end else begin
                                      if(when_MacArray_l228_1) begin
                                        _zz_when_MacArray_l249_3 = _zz_when_MacArray_l199_3[16 : 7];
                                      end else begin
                                        if(when_MacArray_l229_1) begin
                                          _zz_when_MacArray_l249_3 = _zz_when_MacArray_l199_3[17 : 8];
                                        end else begin
                                          if(when_MacArray_l230_1) begin
                                            _zz_when_MacArray_l249_3 = _zz_when_MacArray_l199_3[18 : 9];
                                          end else begin
                                            if(when_MacArray_l231_1) begin
                                              _zz_when_MacArray_l249_3 = _zz_when_MacArray_l199_3[19 : 10];
                                            end else begin
                                              if(when_MacArray_l232_1) begin
                                                _zz_when_MacArray_l249_3 = _zz_when_MacArray_l199_3[20 : 11];
                                              end else begin
                                                if(when_MacArray_l233_1) begin
                                                  _zz_when_MacArray_l249_3 = _zz_when_MacArray_l199_3[21 : 12];
                                                end else begin
                                                  if(when_MacArray_l234_1) begin
                                                    _zz_when_MacArray_l249_3 = _zz_when_MacArray_l199_3[22 : 13];
                                                  end else begin
                                                    if(when_MacArray_l235_1) begin
                                                      _zz_when_MacArray_l249_3 = _zz_when_MacArray_l199_3[23 : 14];
                                                    end else begin
                                                      if(when_MacArray_l236_1) begin
                                                        _zz_when_MacArray_l249_3 = _zz_when_MacArray_l199_3[24 : 15];
                                                      end else begin
                                                        if(when_MacArray_l237_1) begin
                                                          _zz_when_MacArray_l249_3 = _zz_when_MacArray_l199_3[25 : 16];
                                                        end else begin
                                                          if(when_MacArray_l238_1) begin
                                                            _zz_when_MacArray_l249_3 = _zz_when_MacArray_l199_3[26 : 17];
                                                          end else begin
                                                            if(when_MacArray_l239_1) begin
                                                              _zz_when_MacArray_l249_3 = _zz_when_MacArray_l199_3[27 : 18];
                                                            end else begin
                                                              if(when_MacArray_l240_1) begin
                                                                _zz_when_MacArray_l249_3 = _zz_when_MacArray_l199_3[28 : 19];
                                                              end else begin
                                                                if(when_MacArray_l241_1) begin
                                                                  _zz_when_MacArray_l249_3 = _zz_when_MacArray_l199_3[29 : 20];
                                                                end else begin
                                                                  _zz_when_MacArray_l249_3 = _zz_when_MacArray_l199_3[30 : 21];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  always @(*) begin
    _zz_when_MacArray_l249_4 = 1'b0;
    if(when_MacArray_l211_1) begin
      _zz_when_MacArray_l249_4 = 1'b0;
    end else begin
      if(when_MacArray_l212_1) begin
        _zz_when_MacArray_l249_4 = 1'b0;
      end else begin
        if(when_MacArray_l213_1) begin
          _zz_when_MacArray_l249_4 = 1'b0;
        end else begin
          if(when_MacArray_l214_1) begin
            _zz_when_MacArray_l249_4 = 1'b0;
          end else begin
            if(when_MacArray_l215_1) begin
              _zz_when_MacArray_l249_4 = 1'b0;
            end else begin
              if(when_MacArray_l216_1) begin
                _zz_when_MacArray_l249_4 = 1'b0;
              end else begin
                if(when_MacArray_l217_1) begin
                  _zz_when_MacArray_l249_4 = 1'b0;
                end else begin
                  if(when_MacArray_l218_1) begin
                    _zz_when_MacArray_l249_4 = 1'b0;
                  end else begin
                    if(when_MacArray_l219_1) begin
                      _zz_when_MacArray_l249_4 = 1'b0;
                    end else begin
                      if(when_MacArray_l220_1) begin
                        _zz_when_MacArray_l249_4 = 1'b0;
                      end else begin
                        if(when_MacArray_l221_1) begin
                          _zz_when_MacArray_l249_4 = 1'b0;
                        end else begin
                          if(when_MacArray_l222_1) begin
                            _zz_when_MacArray_l249_4 = _zz_when_MacArray_l199_3[0];
                          end else begin
                            if(when_MacArray_l223_1) begin
                              _zz_when_MacArray_l249_4 = _zz_when_MacArray_l199_3[1];
                            end else begin
                              if(when_MacArray_l224_1) begin
                                _zz_when_MacArray_l249_4 = _zz_when_MacArray_l199_3[2];
                              end else begin
                                if(when_MacArray_l225_1) begin
                                  _zz_when_MacArray_l249_4 = _zz_when_MacArray_l199_3[3];
                                end else begin
                                  if(when_MacArray_l226_1) begin
                                    _zz_when_MacArray_l249_4 = _zz_when_MacArray_l199_3[4];
                                  end else begin
                                    if(when_MacArray_l227_1) begin
                                      _zz_when_MacArray_l249_4 = _zz_when_MacArray_l199_3[5];
                                    end else begin
                                      if(when_MacArray_l228_1) begin
                                        _zz_when_MacArray_l249_4 = _zz_when_MacArray_l199_3[6];
                                      end else begin
                                        if(when_MacArray_l229_1) begin
                                          _zz_when_MacArray_l249_4 = _zz_when_MacArray_l199_3[7];
                                        end else begin
                                          if(when_MacArray_l230_1) begin
                                            _zz_when_MacArray_l249_4 = _zz_when_MacArray_l199_3[8];
                                          end else begin
                                            if(when_MacArray_l231_1) begin
                                              _zz_when_MacArray_l249_4 = _zz_when_MacArray_l199_3[9];
                                            end else begin
                                              if(when_MacArray_l232_1) begin
                                                _zz_when_MacArray_l249_4 = _zz_when_MacArray_l199_3[10];
                                              end else begin
                                                if(when_MacArray_l233_1) begin
                                                  _zz_when_MacArray_l249_4 = _zz_when_MacArray_l199_3[11];
                                                end else begin
                                                  if(when_MacArray_l234_1) begin
                                                    _zz_when_MacArray_l249_4 = _zz_when_MacArray_l199_3[12];
                                                  end else begin
                                                    if(when_MacArray_l235_1) begin
                                                      _zz_when_MacArray_l249_4 = _zz_when_MacArray_l199_3[13];
                                                    end else begin
                                                      if(when_MacArray_l236_1) begin
                                                        _zz_when_MacArray_l249_4 = _zz_when_MacArray_l199_3[14];
                                                      end else begin
                                                        if(when_MacArray_l237_1) begin
                                                          _zz_when_MacArray_l249_4 = _zz_when_MacArray_l199_3[15];
                                                        end else begin
                                                          if(when_MacArray_l238_1) begin
                                                            _zz_when_MacArray_l249_4 = _zz_when_MacArray_l199_3[16];
                                                          end else begin
                                                            if(when_MacArray_l239_1) begin
                                                              _zz_when_MacArray_l249_4 = _zz_when_MacArray_l199_3[17];
                                                            end else begin
                                                              if(when_MacArray_l240_1) begin
                                                                _zz_when_MacArray_l249_4 = _zz_when_MacArray_l199_3[18];
                                                              end else begin
                                                                if(when_MacArray_l241_1) begin
                                                                  _zz_when_MacArray_l249_4 = _zz_when_MacArray_l199_3[19];
                                                                end else begin
                                                                  _zz_when_MacArray_l249_4 = _zz_when_MacArray_l199_3[20];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_MacArray_l211_1 = (_zz_when_MacArray_l211_1 == 5'h0);
  assign when_MacArray_l212_1 = (_zz_when_MacArray_l211_1 == 5'h01);
  assign when_MacArray_l213_1 = (_zz_when_MacArray_l211_1 == 5'h02);
  assign when_MacArray_l214_1 = (_zz_when_MacArray_l211_1 == 5'h03);
  assign when_MacArray_l215_1 = (_zz_when_MacArray_l211_1 == 5'h04);
  assign when_MacArray_l216_1 = (_zz_when_MacArray_l211_1 == 5'h05);
  assign when_MacArray_l217_1 = (_zz_when_MacArray_l211_1 == 5'h06);
  assign when_MacArray_l218_1 = (_zz_when_MacArray_l211_1 == 5'h07);
  assign when_MacArray_l219_1 = (_zz_when_MacArray_l211_1 == 5'h08);
  assign when_MacArray_l220_1 = (_zz_when_MacArray_l211_1 == 5'h09);
  assign when_MacArray_l221_1 = (_zz_when_MacArray_l211_1 == 5'h0a);
  assign when_MacArray_l222_1 = (_zz_when_MacArray_l211_1 == 5'h0b);
  assign when_MacArray_l223_1 = (_zz_when_MacArray_l211_1 == 5'h0c);
  assign when_MacArray_l224_1 = (_zz_when_MacArray_l211_1 == 5'h0d);
  assign when_MacArray_l225_1 = (_zz_when_MacArray_l211_1 == 5'h0e);
  assign when_MacArray_l226_1 = (_zz_when_MacArray_l211_1 == 5'h0f);
  assign when_MacArray_l227_1 = (_zz_when_MacArray_l211_1 == 5'h10);
  assign when_MacArray_l228_1 = (_zz_when_MacArray_l211_1 == 5'h11);
  assign when_MacArray_l229_1 = (_zz_when_MacArray_l211_1 == 5'h12);
  assign when_MacArray_l230_1 = (_zz_when_MacArray_l211_1 == 5'h13);
  assign when_MacArray_l231_1 = (_zz_when_MacArray_l211_1 == 5'h14);
  assign when_MacArray_l232_1 = (_zz_when_MacArray_l211_1 == 5'h15);
  assign when_MacArray_l233_1 = (_zz_when_MacArray_l211_1 == 5'h16);
  assign when_MacArray_l234_1 = (_zz_when_MacArray_l211_1 == 5'h17);
  assign when_MacArray_l235_1 = (_zz_when_MacArray_l211_1 == 5'h18);
  assign when_MacArray_l236_1 = (_zz_when_MacArray_l211_1 == 5'h19);
  assign when_MacArray_l237_1 = (_zz_when_MacArray_l211_1 == 5'h1a);
  assign when_MacArray_l238_1 = (_zz_when_MacArray_l211_1 == 5'h1b);
  assign when_MacArray_l239_1 = (_zz_when_MacArray_l211_1 == 5'h1c);
  assign when_MacArray_l240_1 = (_zz_when_MacArray_l211_1 == 5'h1d);
  assign when_MacArray_l241_1 = (_zz_when_MacArray_l211_1 == 5'h1e);
  assign _zz_when_MacArray_l249_5 = (_zz__zz_when_MacArray_l249_5 + _zz__zz_when_MacArray_l249_5_1);
  assign when_MacArray_l249_1 = _zz_when_MacArray_l249_5[10];
  assign _zz_when_MacArray_l255_1 = (_zz__zz_when_MacArray_l255_1_1 + _zz__zz_when_MacArray_l255_1_3);
  always @(*) begin
    if(when_MacArray_l249_1) begin
      _zz_when_Fp16Ops_l68_19 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l68_19 = _zz_when_MacArray_l249_5[9 : 0];
    end
  end

  assign when_MacArray_l255_1 = (7'h1f <= _zz_when_MacArray_l255_1);
  assign when_MacArray_l257_1 = (_zz_when_MacArray_l255_1 == 7'h0);
  assign _zz_dequant_fp16_1_1 = (_zz_when_Fp16Ops_l68_18[15] ^ scale_regs_1[15]);
  assign _zz_when_Fp16Ops_l70_36 = (_zz_when_Fp16Ops_l68_18[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_37 = (scale_regs_1[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_38 = ((_zz_when_Fp16Ops_l68_18[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_18[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_39 = ((scale_regs_1[14 : 10] == 5'h1f) && (scale_regs_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_9 = (((_zz_when_Fp16Ops_l68_18[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_18[9 : 0] != 10'h0)) || ((scale_regs_1[14 : 10] == 5'h1f) && (scale_regs_1[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_9) begin
      _zz_dequant_fp16_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_9) begin
        _zz_dequant_fp16_1 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_9) begin
          _zz_dequant_fp16_1 = {{_zz_dequant_fp16_1_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_9) begin
            _zz_dequant_fp16_1 = {_zz_dequant_fp16_1_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_9) begin
              _zz_dequant_fp16_1 = {{_zz_dequant_fp16_1_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_9) begin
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

  assign _zz_when_Fp16Ops_l100_9 = ({1'b1,_zz_when_Fp16Ops_l68_18[9 : 0]} * {1'b1,scale_regs_1[9 : 0]});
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
      _zz_dequant_fp16_1_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_1_2 = _zz_when_Fp16Ops_l113_29[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_9 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_9));
  assign when_Fp16Ops_l122_9 = ($signed(_zz_when_Fp16Ops_l120_9) <= $signed(8'h0));
  assign when_Fp16Ops_l70_9 = ((_zz_when_Fp16Ops_l70_38 && _zz_when_Fp16Ops_l70_37) || (_zz_when_Fp16Ops_l70_36 && _zz_when_Fp16Ops_l70_39));
  assign when_Fp16Ops_l72_9 = (_zz_when_Fp16Ops_l70_38 || _zz_when_Fp16Ops_l70_39);
  assign when_Fp16Ops_l74_9 = (_zz_when_Fp16Ops_l70_36 || _zz_when_Fp16Ops_l70_37);
  assign dequant_fp16_1 = _zz_dequant_fp16_1;
  assign _zz_when_MacArray_l199_4 = accum_int_2[31];
  assign _zz_when_MacArray_l199_5 = (_zz_when_MacArray_l199_4 ? _zz__zz_when_MacArray_l199_5 : accum_int_2);
  assign when_MacArray_l192_2 = ($signed(accum_int_2) == $signed(32'h0));
  always @(*) begin
    if(when_MacArray_l192_2) begin
      _zz_when_Fp16Ops_l68_20 = 16'h0;
    end else begin
      if(when_MacArray_l255_2) begin
        _zz_when_Fp16Ops_l68_20 = {{_zz_when_MacArray_l199_4,5'h1f},10'h0};
      end else begin
        if(when_MacArray_l257_2) begin
          _zz_when_Fp16Ops_l68_20 = {_zz_when_MacArray_l199_4,15'h0};
        end else begin
          _zz_when_Fp16Ops_l68_20 = {{_zz_when_MacArray_l199_4,_zz_when_MacArray_l255_2[4 : 0]},_zz_when_Fp16Ops_l68_21};
        end
      end
    end
  end

  always @(*) begin
    _zz_when_MacArray_l211_2 = 5'h0;
    if(when_MacArray_l199_62) begin
      _zz_when_MacArray_l211_2 = 5'h01;
    end
    if(when_MacArray_l199_63) begin
      _zz_when_MacArray_l211_2 = 5'h02;
    end
    if(when_MacArray_l199_64) begin
      _zz_when_MacArray_l211_2 = 5'h03;
    end
    if(when_MacArray_l199_65) begin
      _zz_when_MacArray_l211_2 = 5'h04;
    end
    if(when_MacArray_l199_66) begin
      _zz_when_MacArray_l211_2 = 5'h05;
    end
    if(when_MacArray_l199_67) begin
      _zz_when_MacArray_l211_2 = 5'h06;
    end
    if(when_MacArray_l199_68) begin
      _zz_when_MacArray_l211_2 = 5'h07;
    end
    if(when_MacArray_l199_69) begin
      _zz_when_MacArray_l211_2 = 5'h08;
    end
    if(when_MacArray_l199_70) begin
      _zz_when_MacArray_l211_2 = 5'h09;
    end
    if(when_MacArray_l199_71) begin
      _zz_when_MacArray_l211_2 = 5'h0a;
    end
    if(when_MacArray_l199_72) begin
      _zz_when_MacArray_l211_2 = 5'h0b;
    end
    if(when_MacArray_l199_73) begin
      _zz_when_MacArray_l211_2 = 5'h0c;
    end
    if(when_MacArray_l199_74) begin
      _zz_when_MacArray_l211_2 = 5'h0d;
    end
    if(when_MacArray_l199_75) begin
      _zz_when_MacArray_l211_2 = 5'h0e;
    end
    if(when_MacArray_l199_76) begin
      _zz_when_MacArray_l211_2 = 5'h0f;
    end
    if(when_MacArray_l199_77) begin
      _zz_when_MacArray_l211_2 = 5'h10;
    end
    if(when_MacArray_l199_78) begin
      _zz_when_MacArray_l211_2 = 5'h11;
    end
    if(when_MacArray_l199_79) begin
      _zz_when_MacArray_l211_2 = 5'h12;
    end
    if(when_MacArray_l199_80) begin
      _zz_when_MacArray_l211_2 = 5'h13;
    end
    if(when_MacArray_l199_81) begin
      _zz_when_MacArray_l211_2 = 5'h14;
    end
    if(when_MacArray_l199_82) begin
      _zz_when_MacArray_l211_2 = 5'h15;
    end
    if(when_MacArray_l199_83) begin
      _zz_when_MacArray_l211_2 = 5'h16;
    end
    if(when_MacArray_l199_84) begin
      _zz_when_MacArray_l211_2 = 5'h17;
    end
    if(when_MacArray_l199_85) begin
      _zz_when_MacArray_l211_2 = 5'h18;
    end
    if(when_MacArray_l199_86) begin
      _zz_when_MacArray_l211_2 = 5'h19;
    end
    if(when_MacArray_l199_87) begin
      _zz_when_MacArray_l211_2 = 5'h1a;
    end
    if(when_MacArray_l199_88) begin
      _zz_when_MacArray_l211_2 = 5'h1b;
    end
    if(when_MacArray_l199_89) begin
      _zz_when_MacArray_l211_2 = 5'h1c;
    end
    if(when_MacArray_l199_90) begin
      _zz_when_MacArray_l211_2 = 5'h1d;
    end
    if(when_MacArray_l199_91) begin
      _zz_when_MacArray_l211_2 = 5'h1e;
    end
    if(when_MacArray_l199_92) begin
      _zz_when_MacArray_l211_2 = 5'h1f;
    end
  end

  assign when_MacArray_l199_62 = _zz_when_MacArray_l199_5[1];
  assign when_MacArray_l199_63 = _zz_when_MacArray_l199_5[2];
  assign when_MacArray_l199_64 = _zz_when_MacArray_l199_5[3];
  assign when_MacArray_l199_65 = _zz_when_MacArray_l199_5[4];
  assign when_MacArray_l199_66 = _zz_when_MacArray_l199_5[5];
  assign when_MacArray_l199_67 = _zz_when_MacArray_l199_5[6];
  assign when_MacArray_l199_68 = _zz_when_MacArray_l199_5[7];
  assign when_MacArray_l199_69 = _zz_when_MacArray_l199_5[8];
  assign when_MacArray_l199_70 = _zz_when_MacArray_l199_5[9];
  assign when_MacArray_l199_71 = _zz_when_MacArray_l199_5[10];
  assign when_MacArray_l199_72 = _zz_when_MacArray_l199_5[11];
  assign when_MacArray_l199_73 = _zz_when_MacArray_l199_5[12];
  assign when_MacArray_l199_74 = _zz_when_MacArray_l199_5[13];
  assign when_MacArray_l199_75 = _zz_when_MacArray_l199_5[14];
  assign when_MacArray_l199_76 = _zz_when_MacArray_l199_5[15];
  assign when_MacArray_l199_77 = _zz_when_MacArray_l199_5[16];
  assign when_MacArray_l199_78 = _zz_when_MacArray_l199_5[17];
  assign when_MacArray_l199_79 = _zz_when_MacArray_l199_5[18];
  assign when_MacArray_l199_80 = _zz_when_MacArray_l199_5[19];
  assign when_MacArray_l199_81 = _zz_when_MacArray_l199_5[20];
  assign when_MacArray_l199_82 = _zz_when_MacArray_l199_5[21];
  assign when_MacArray_l199_83 = _zz_when_MacArray_l199_5[22];
  assign when_MacArray_l199_84 = _zz_when_MacArray_l199_5[23];
  assign when_MacArray_l199_85 = _zz_when_MacArray_l199_5[24];
  assign when_MacArray_l199_86 = _zz_when_MacArray_l199_5[25];
  assign when_MacArray_l199_87 = _zz_when_MacArray_l199_5[26];
  assign when_MacArray_l199_88 = _zz_when_MacArray_l199_5[27];
  assign when_MacArray_l199_89 = _zz_when_MacArray_l199_5[28];
  assign when_MacArray_l199_90 = _zz_when_MacArray_l199_5[29];
  assign when_MacArray_l199_91 = _zz_when_MacArray_l199_5[30];
  assign when_MacArray_l199_92 = _zz_when_MacArray_l199_5[31];
  always @(*) begin
    _zz_when_MacArray_l249_6 = 10'h0;
    if(when_MacArray_l211_2) begin
      _zz_when_MacArray_l249_6 = 10'h0;
    end else begin
      if(when_MacArray_l212_2) begin
        _zz_when_MacArray_l249_6 = {_zz_when_MacArray_l199_5[0],9'h0};
      end else begin
        if(when_MacArray_l213_2) begin
          _zz_when_MacArray_l249_6 = {_zz_when_MacArray_l199_5[1 : 0],8'h0};
        end else begin
          if(when_MacArray_l214_2) begin
            _zz_when_MacArray_l249_6 = {_zz_when_MacArray_l199_5[2 : 0],7'h0};
          end else begin
            if(when_MacArray_l215_2) begin
              _zz_when_MacArray_l249_6 = {_zz_when_MacArray_l199_5[3 : 0],6'h0};
            end else begin
              if(when_MacArray_l216_2) begin
                _zz_when_MacArray_l249_6 = {_zz_when_MacArray_l199_5[4 : 0],5'h0};
              end else begin
                if(when_MacArray_l217_2) begin
                  _zz_when_MacArray_l249_6 = {_zz_when_MacArray_l199_5[5 : 0],4'b0000};
                end else begin
                  if(when_MacArray_l218_2) begin
                    _zz_when_MacArray_l249_6 = {_zz_when_MacArray_l199_5[6 : 0],3'b000};
                  end else begin
                    if(when_MacArray_l219_2) begin
                      _zz_when_MacArray_l249_6 = {_zz_when_MacArray_l199_5[7 : 0],2'b00};
                    end else begin
                      if(when_MacArray_l220_2) begin
                        _zz_when_MacArray_l249_6 = {_zz_when_MacArray_l199_5[8 : 0],1'b0};
                      end else begin
                        if(when_MacArray_l221_2) begin
                          _zz_when_MacArray_l249_6 = _zz_when_MacArray_l199_5[9 : 0];
                        end else begin
                          if(when_MacArray_l222_2) begin
                            _zz_when_MacArray_l249_6 = _zz_when_MacArray_l199_5[10 : 1];
                          end else begin
                            if(when_MacArray_l223_2) begin
                              _zz_when_MacArray_l249_6 = _zz_when_MacArray_l199_5[11 : 2];
                            end else begin
                              if(when_MacArray_l224_2) begin
                                _zz_when_MacArray_l249_6 = _zz_when_MacArray_l199_5[12 : 3];
                              end else begin
                                if(when_MacArray_l225_2) begin
                                  _zz_when_MacArray_l249_6 = _zz_when_MacArray_l199_5[13 : 4];
                                end else begin
                                  if(when_MacArray_l226_2) begin
                                    _zz_when_MacArray_l249_6 = _zz_when_MacArray_l199_5[14 : 5];
                                  end else begin
                                    if(when_MacArray_l227_2) begin
                                      _zz_when_MacArray_l249_6 = _zz_when_MacArray_l199_5[15 : 6];
                                    end else begin
                                      if(when_MacArray_l228_2) begin
                                        _zz_when_MacArray_l249_6 = _zz_when_MacArray_l199_5[16 : 7];
                                      end else begin
                                        if(when_MacArray_l229_2) begin
                                          _zz_when_MacArray_l249_6 = _zz_when_MacArray_l199_5[17 : 8];
                                        end else begin
                                          if(when_MacArray_l230_2) begin
                                            _zz_when_MacArray_l249_6 = _zz_when_MacArray_l199_5[18 : 9];
                                          end else begin
                                            if(when_MacArray_l231_2) begin
                                              _zz_when_MacArray_l249_6 = _zz_when_MacArray_l199_5[19 : 10];
                                            end else begin
                                              if(when_MacArray_l232_2) begin
                                                _zz_when_MacArray_l249_6 = _zz_when_MacArray_l199_5[20 : 11];
                                              end else begin
                                                if(when_MacArray_l233_2) begin
                                                  _zz_when_MacArray_l249_6 = _zz_when_MacArray_l199_5[21 : 12];
                                                end else begin
                                                  if(when_MacArray_l234_2) begin
                                                    _zz_when_MacArray_l249_6 = _zz_when_MacArray_l199_5[22 : 13];
                                                  end else begin
                                                    if(when_MacArray_l235_2) begin
                                                      _zz_when_MacArray_l249_6 = _zz_when_MacArray_l199_5[23 : 14];
                                                    end else begin
                                                      if(when_MacArray_l236_2) begin
                                                        _zz_when_MacArray_l249_6 = _zz_when_MacArray_l199_5[24 : 15];
                                                      end else begin
                                                        if(when_MacArray_l237_2) begin
                                                          _zz_when_MacArray_l249_6 = _zz_when_MacArray_l199_5[25 : 16];
                                                        end else begin
                                                          if(when_MacArray_l238_2) begin
                                                            _zz_when_MacArray_l249_6 = _zz_when_MacArray_l199_5[26 : 17];
                                                          end else begin
                                                            if(when_MacArray_l239_2) begin
                                                              _zz_when_MacArray_l249_6 = _zz_when_MacArray_l199_5[27 : 18];
                                                            end else begin
                                                              if(when_MacArray_l240_2) begin
                                                                _zz_when_MacArray_l249_6 = _zz_when_MacArray_l199_5[28 : 19];
                                                              end else begin
                                                                if(when_MacArray_l241_2) begin
                                                                  _zz_when_MacArray_l249_6 = _zz_when_MacArray_l199_5[29 : 20];
                                                                end else begin
                                                                  _zz_when_MacArray_l249_6 = _zz_when_MacArray_l199_5[30 : 21];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  always @(*) begin
    _zz_when_MacArray_l249_7 = 1'b0;
    if(when_MacArray_l211_2) begin
      _zz_when_MacArray_l249_7 = 1'b0;
    end else begin
      if(when_MacArray_l212_2) begin
        _zz_when_MacArray_l249_7 = 1'b0;
      end else begin
        if(when_MacArray_l213_2) begin
          _zz_when_MacArray_l249_7 = 1'b0;
        end else begin
          if(when_MacArray_l214_2) begin
            _zz_when_MacArray_l249_7 = 1'b0;
          end else begin
            if(when_MacArray_l215_2) begin
              _zz_when_MacArray_l249_7 = 1'b0;
            end else begin
              if(when_MacArray_l216_2) begin
                _zz_when_MacArray_l249_7 = 1'b0;
              end else begin
                if(when_MacArray_l217_2) begin
                  _zz_when_MacArray_l249_7 = 1'b0;
                end else begin
                  if(when_MacArray_l218_2) begin
                    _zz_when_MacArray_l249_7 = 1'b0;
                  end else begin
                    if(when_MacArray_l219_2) begin
                      _zz_when_MacArray_l249_7 = 1'b0;
                    end else begin
                      if(when_MacArray_l220_2) begin
                        _zz_when_MacArray_l249_7 = 1'b0;
                      end else begin
                        if(when_MacArray_l221_2) begin
                          _zz_when_MacArray_l249_7 = 1'b0;
                        end else begin
                          if(when_MacArray_l222_2) begin
                            _zz_when_MacArray_l249_7 = _zz_when_MacArray_l199_5[0];
                          end else begin
                            if(when_MacArray_l223_2) begin
                              _zz_when_MacArray_l249_7 = _zz_when_MacArray_l199_5[1];
                            end else begin
                              if(when_MacArray_l224_2) begin
                                _zz_when_MacArray_l249_7 = _zz_when_MacArray_l199_5[2];
                              end else begin
                                if(when_MacArray_l225_2) begin
                                  _zz_when_MacArray_l249_7 = _zz_when_MacArray_l199_5[3];
                                end else begin
                                  if(when_MacArray_l226_2) begin
                                    _zz_when_MacArray_l249_7 = _zz_when_MacArray_l199_5[4];
                                  end else begin
                                    if(when_MacArray_l227_2) begin
                                      _zz_when_MacArray_l249_7 = _zz_when_MacArray_l199_5[5];
                                    end else begin
                                      if(when_MacArray_l228_2) begin
                                        _zz_when_MacArray_l249_7 = _zz_when_MacArray_l199_5[6];
                                      end else begin
                                        if(when_MacArray_l229_2) begin
                                          _zz_when_MacArray_l249_7 = _zz_when_MacArray_l199_5[7];
                                        end else begin
                                          if(when_MacArray_l230_2) begin
                                            _zz_when_MacArray_l249_7 = _zz_when_MacArray_l199_5[8];
                                          end else begin
                                            if(when_MacArray_l231_2) begin
                                              _zz_when_MacArray_l249_7 = _zz_when_MacArray_l199_5[9];
                                            end else begin
                                              if(when_MacArray_l232_2) begin
                                                _zz_when_MacArray_l249_7 = _zz_when_MacArray_l199_5[10];
                                              end else begin
                                                if(when_MacArray_l233_2) begin
                                                  _zz_when_MacArray_l249_7 = _zz_when_MacArray_l199_5[11];
                                                end else begin
                                                  if(when_MacArray_l234_2) begin
                                                    _zz_when_MacArray_l249_7 = _zz_when_MacArray_l199_5[12];
                                                  end else begin
                                                    if(when_MacArray_l235_2) begin
                                                      _zz_when_MacArray_l249_7 = _zz_when_MacArray_l199_5[13];
                                                    end else begin
                                                      if(when_MacArray_l236_2) begin
                                                        _zz_when_MacArray_l249_7 = _zz_when_MacArray_l199_5[14];
                                                      end else begin
                                                        if(when_MacArray_l237_2) begin
                                                          _zz_when_MacArray_l249_7 = _zz_when_MacArray_l199_5[15];
                                                        end else begin
                                                          if(when_MacArray_l238_2) begin
                                                            _zz_when_MacArray_l249_7 = _zz_when_MacArray_l199_5[16];
                                                          end else begin
                                                            if(when_MacArray_l239_2) begin
                                                              _zz_when_MacArray_l249_7 = _zz_when_MacArray_l199_5[17];
                                                            end else begin
                                                              if(when_MacArray_l240_2) begin
                                                                _zz_when_MacArray_l249_7 = _zz_when_MacArray_l199_5[18];
                                                              end else begin
                                                                if(when_MacArray_l241_2) begin
                                                                  _zz_when_MacArray_l249_7 = _zz_when_MacArray_l199_5[19];
                                                                end else begin
                                                                  _zz_when_MacArray_l249_7 = _zz_when_MacArray_l199_5[20];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_MacArray_l211_2 = (_zz_when_MacArray_l211_2 == 5'h0);
  assign when_MacArray_l212_2 = (_zz_when_MacArray_l211_2 == 5'h01);
  assign when_MacArray_l213_2 = (_zz_when_MacArray_l211_2 == 5'h02);
  assign when_MacArray_l214_2 = (_zz_when_MacArray_l211_2 == 5'h03);
  assign when_MacArray_l215_2 = (_zz_when_MacArray_l211_2 == 5'h04);
  assign when_MacArray_l216_2 = (_zz_when_MacArray_l211_2 == 5'h05);
  assign when_MacArray_l217_2 = (_zz_when_MacArray_l211_2 == 5'h06);
  assign when_MacArray_l218_2 = (_zz_when_MacArray_l211_2 == 5'h07);
  assign when_MacArray_l219_2 = (_zz_when_MacArray_l211_2 == 5'h08);
  assign when_MacArray_l220_2 = (_zz_when_MacArray_l211_2 == 5'h09);
  assign when_MacArray_l221_2 = (_zz_when_MacArray_l211_2 == 5'h0a);
  assign when_MacArray_l222_2 = (_zz_when_MacArray_l211_2 == 5'h0b);
  assign when_MacArray_l223_2 = (_zz_when_MacArray_l211_2 == 5'h0c);
  assign when_MacArray_l224_2 = (_zz_when_MacArray_l211_2 == 5'h0d);
  assign when_MacArray_l225_2 = (_zz_when_MacArray_l211_2 == 5'h0e);
  assign when_MacArray_l226_2 = (_zz_when_MacArray_l211_2 == 5'h0f);
  assign when_MacArray_l227_2 = (_zz_when_MacArray_l211_2 == 5'h10);
  assign when_MacArray_l228_2 = (_zz_when_MacArray_l211_2 == 5'h11);
  assign when_MacArray_l229_2 = (_zz_when_MacArray_l211_2 == 5'h12);
  assign when_MacArray_l230_2 = (_zz_when_MacArray_l211_2 == 5'h13);
  assign when_MacArray_l231_2 = (_zz_when_MacArray_l211_2 == 5'h14);
  assign when_MacArray_l232_2 = (_zz_when_MacArray_l211_2 == 5'h15);
  assign when_MacArray_l233_2 = (_zz_when_MacArray_l211_2 == 5'h16);
  assign when_MacArray_l234_2 = (_zz_when_MacArray_l211_2 == 5'h17);
  assign when_MacArray_l235_2 = (_zz_when_MacArray_l211_2 == 5'h18);
  assign when_MacArray_l236_2 = (_zz_when_MacArray_l211_2 == 5'h19);
  assign when_MacArray_l237_2 = (_zz_when_MacArray_l211_2 == 5'h1a);
  assign when_MacArray_l238_2 = (_zz_when_MacArray_l211_2 == 5'h1b);
  assign when_MacArray_l239_2 = (_zz_when_MacArray_l211_2 == 5'h1c);
  assign when_MacArray_l240_2 = (_zz_when_MacArray_l211_2 == 5'h1d);
  assign when_MacArray_l241_2 = (_zz_when_MacArray_l211_2 == 5'h1e);
  assign _zz_when_MacArray_l249_8 = (_zz__zz_when_MacArray_l249_8 + _zz__zz_when_MacArray_l249_8_1);
  assign when_MacArray_l249_2 = _zz_when_MacArray_l249_8[10];
  assign _zz_when_MacArray_l255_2 = (_zz__zz_when_MacArray_l255_2_1 + _zz__zz_when_MacArray_l255_2_3);
  always @(*) begin
    if(when_MacArray_l249_2) begin
      _zz_when_Fp16Ops_l68_21 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l68_21 = _zz_when_MacArray_l249_8[9 : 0];
    end
  end

  assign when_MacArray_l255_2 = (7'h1f <= _zz_when_MacArray_l255_2);
  assign when_MacArray_l257_2 = (_zz_when_MacArray_l255_2 == 7'h0);
  assign _zz_dequant_fp16_2_1 = (_zz_when_Fp16Ops_l68_20[15] ^ scale_regs_2[15]);
  assign _zz_when_Fp16Ops_l70_40 = (_zz_when_Fp16Ops_l68_20[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_41 = (scale_regs_2[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_42 = ((_zz_when_Fp16Ops_l68_20[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_20[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_43 = ((scale_regs_2[14 : 10] == 5'h1f) && (scale_regs_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_10 = (((_zz_when_Fp16Ops_l68_20[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_20[9 : 0] != 10'h0)) || ((scale_regs_2[14 : 10] == 5'h1f) && (scale_regs_2[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_10) begin
      _zz_dequant_fp16_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_10) begin
        _zz_dequant_fp16_2 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_10) begin
          _zz_dequant_fp16_2 = {{_zz_dequant_fp16_2_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_10) begin
            _zz_dequant_fp16_2 = {_zz_dequant_fp16_2_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_10) begin
              _zz_dequant_fp16_2 = {{_zz_dequant_fp16_2_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_10) begin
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

  assign _zz_when_Fp16Ops_l100_10 = ({1'b1,_zz_when_Fp16Ops_l68_20[9 : 0]} * {1'b1,scale_regs_2[9 : 0]});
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
      _zz_dequant_fp16_2_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_2_2 = _zz_when_Fp16Ops_l113_32[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_10 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_10));
  assign when_Fp16Ops_l122_10 = ($signed(_zz_when_Fp16Ops_l120_10) <= $signed(8'h0));
  assign when_Fp16Ops_l70_10 = ((_zz_when_Fp16Ops_l70_42 && _zz_when_Fp16Ops_l70_41) || (_zz_when_Fp16Ops_l70_40 && _zz_when_Fp16Ops_l70_43));
  assign when_Fp16Ops_l72_10 = (_zz_when_Fp16Ops_l70_42 || _zz_when_Fp16Ops_l70_43);
  assign when_Fp16Ops_l74_10 = (_zz_when_Fp16Ops_l70_40 || _zz_when_Fp16Ops_l70_41);
  assign dequant_fp16_2 = _zz_dequant_fp16_2;
  assign _zz_when_MacArray_l199_6 = accum_int_3[31];
  assign _zz_when_MacArray_l199_7 = (_zz_when_MacArray_l199_6 ? _zz__zz_when_MacArray_l199_7 : accum_int_3);
  assign when_MacArray_l192_3 = ($signed(accum_int_3) == $signed(32'h0));
  always @(*) begin
    if(when_MacArray_l192_3) begin
      _zz_when_Fp16Ops_l68_22 = 16'h0;
    end else begin
      if(when_MacArray_l255_3) begin
        _zz_when_Fp16Ops_l68_22 = {{_zz_when_MacArray_l199_6,5'h1f},10'h0};
      end else begin
        if(when_MacArray_l257_3) begin
          _zz_when_Fp16Ops_l68_22 = {_zz_when_MacArray_l199_6,15'h0};
        end else begin
          _zz_when_Fp16Ops_l68_22 = {{_zz_when_MacArray_l199_6,_zz_when_MacArray_l255_3[4 : 0]},_zz_when_Fp16Ops_l68_23};
        end
      end
    end
  end

  always @(*) begin
    _zz_when_MacArray_l211_3 = 5'h0;
    if(when_MacArray_l199_93) begin
      _zz_when_MacArray_l211_3 = 5'h01;
    end
    if(when_MacArray_l199_94) begin
      _zz_when_MacArray_l211_3 = 5'h02;
    end
    if(when_MacArray_l199_95) begin
      _zz_when_MacArray_l211_3 = 5'h03;
    end
    if(when_MacArray_l199_96) begin
      _zz_when_MacArray_l211_3 = 5'h04;
    end
    if(when_MacArray_l199_97) begin
      _zz_when_MacArray_l211_3 = 5'h05;
    end
    if(when_MacArray_l199_98) begin
      _zz_when_MacArray_l211_3 = 5'h06;
    end
    if(when_MacArray_l199_99) begin
      _zz_when_MacArray_l211_3 = 5'h07;
    end
    if(when_MacArray_l199_100) begin
      _zz_when_MacArray_l211_3 = 5'h08;
    end
    if(when_MacArray_l199_101) begin
      _zz_when_MacArray_l211_3 = 5'h09;
    end
    if(when_MacArray_l199_102) begin
      _zz_when_MacArray_l211_3 = 5'h0a;
    end
    if(when_MacArray_l199_103) begin
      _zz_when_MacArray_l211_3 = 5'h0b;
    end
    if(when_MacArray_l199_104) begin
      _zz_when_MacArray_l211_3 = 5'h0c;
    end
    if(when_MacArray_l199_105) begin
      _zz_when_MacArray_l211_3 = 5'h0d;
    end
    if(when_MacArray_l199_106) begin
      _zz_when_MacArray_l211_3 = 5'h0e;
    end
    if(when_MacArray_l199_107) begin
      _zz_when_MacArray_l211_3 = 5'h0f;
    end
    if(when_MacArray_l199_108) begin
      _zz_when_MacArray_l211_3 = 5'h10;
    end
    if(when_MacArray_l199_109) begin
      _zz_when_MacArray_l211_3 = 5'h11;
    end
    if(when_MacArray_l199_110) begin
      _zz_when_MacArray_l211_3 = 5'h12;
    end
    if(when_MacArray_l199_111) begin
      _zz_when_MacArray_l211_3 = 5'h13;
    end
    if(when_MacArray_l199_112) begin
      _zz_when_MacArray_l211_3 = 5'h14;
    end
    if(when_MacArray_l199_113) begin
      _zz_when_MacArray_l211_3 = 5'h15;
    end
    if(when_MacArray_l199_114) begin
      _zz_when_MacArray_l211_3 = 5'h16;
    end
    if(when_MacArray_l199_115) begin
      _zz_when_MacArray_l211_3 = 5'h17;
    end
    if(when_MacArray_l199_116) begin
      _zz_when_MacArray_l211_3 = 5'h18;
    end
    if(when_MacArray_l199_117) begin
      _zz_when_MacArray_l211_3 = 5'h19;
    end
    if(when_MacArray_l199_118) begin
      _zz_when_MacArray_l211_3 = 5'h1a;
    end
    if(when_MacArray_l199_119) begin
      _zz_when_MacArray_l211_3 = 5'h1b;
    end
    if(when_MacArray_l199_120) begin
      _zz_when_MacArray_l211_3 = 5'h1c;
    end
    if(when_MacArray_l199_121) begin
      _zz_when_MacArray_l211_3 = 5'h1d;
    end
    if(when_MacArray_l199_122) begin
      _zz_when_MacArray_l211_3 = 5'h1e;
    end
    if(when_MacArray_l199_123) begin
      _zz_when_MacArray_l211_3 = 5'h1f;
    end
  end

  assign when_MacArray_l199_93 = _zz_when_MacArray_l199_7[1];
  assign when_MacArray_l199_94 = _zz_when_MacArray_l199_7[2];
  assign when_MacArray_l199_95 = _zz_when_MacArray_l199_7[3];
  assign when_MacArray_l199_96 = _zz_when_MacArray_l199_7[4];
  assign when_MacArray_l199_97 = _zz_when_MacArray_l199_7[5];
  assign when_MacArray_l199_98 = _zz_when_MacArray_l199_7[6];
  assign when_MacArray_l199_99 = _zz_when_MacArray_l199_7[7];
  assign when_MacArray_l199_100 = _zz_when_MacArray_l199_7[8];
  assign when_MacArray_l199_101 = _zz_when_MacArray_l199_7[9];
  assign when_MacArray_l199_102 = _zz_when_MacArray_l199_7[10];
  assign when_MacArray_l199_103 = _zz_when_MacArray_l199_7[11];
  assign when_MacArray_l199_104 = _zz_when_MacArray_l199_7[12];
  assign when_MacArray_l199_105 = _zz_when_MacArray_l199_7[13];
  assign when_MacArray_l199_106 = _zz_when_MacArray_l199_7[14];
  assign when_MacArray_l199_107 = _zz_when_MacArray_l199_7[15];
  assign when_MacArray_l199_108 = _zz_when_MacArray_l199_7[16];
  assign when_MacArray_l199_109 = _zz_when_MacArray_l199_7[17];
  assign when_MacArray_l199_110 = _zz_when_MacArray_l199_7[18];
  assign when_MacArray_l199_111 = _zz_when_MacArray_l199_7[19];
  assign when_MacArray_l199_112 = _zz_when_MacArray_l199_7[20];
  assign when_MacArray_l199_113 = _zz_when_MacArray_l199_7[21];
  assign when_MacArray_l199_114 = _zz_when_MacArray_l199_7[22];
  assign when_MacArray_l199_115 = _zz_when_MacArray_l199_7[23];
  assign when_MacArray_l199_116 = _zz_when_MacArray_l199_7[24];
  assign when_MacArray_l199_117 = _zz_when_MacArray_l199_7[25];
  assign when_MacArray_l199_118 = _zz_when_MacArray_l199_7[26];
  assign when_MacArray_l199_119 = _zz_when_MacArray_l199_7[27];
  assign when_MacArray_l199_120 = _zz_when_MacArray_l199_7[28];
  assign when_MacArray_l199_121 = _zz_when_MacArray_l199_7[29];
  assign when_MacArray_l199_122 = _zz_when_MacArray_l199_7[30];
  assign when_MacArray_l199_123 = _zz_when_MacArray_l199_7[31];
  always @(*) begin
    _zz_when_MacArray_l249_9 = 10'h0;
    if(when_MacArray_l211_3) begin
      _zz_when_MacArray_l249_9 = 10'h0;
    end else begin
      if(when_MacArray_l212_3) begin
        _zz_when_MacArray_l249_9 = {_zz_when_MacArray_l199_7[0],9'h0};
      end else begin
        if(when_MacArray_l213_3) begin
          _zz_when_MacArray_l249_9 = {_zz_when_MacArray_l199_7[1 : 0],8'h0};
        end else begin
          if(when_MacArray_l214_3) begin
            _zz_when_MacArray_l249_9 = {_zz_when_MacArray_l199_7[2 : 0],7'h0};
          end else begin
            if(when_MacArray_l215_3) begin
              _zz_when_MacArray_l249_9 = {_zz_when_MacArray_l199_7[3 : 0],6'h0};
            end else begin
              if(when_MacArray_l216_3) begin
                _zz_when_MacArray_l249_9 = {_zz_when_MacArray_l199_7[4 : 0],5'h0};
              end else begin
                if(when_MacArray_l217_3) begin
                  _zz_when_MacArray_l249_9 = {_zz_when_MacArray_l199_7[5 : 0],4'b0000};
                end else begin
                  if(when_MacArray_l218_3) begin
                    _zz_when_MacArray_l249_9 = {_zz_when_MacArray_l199_7[6 : 0],3'b000};
                  end else begin
                    if(when_MacArray_l219_3) begin
                      _zz_when_MacArray_l249_9 = {_zz_when_MacArray_l199_7[7 : 0],2'b00};
                    end else begin
                      if(when_MacArray_l220_3) begin
                        _zz_when_MacArray_l249_9 = {_zz_when_MacArray_l199_7[8 : 0],1'b0};
                      end else begin
                        if(when_MacArray_l221_3) begin
                          _zz_when_MacArray_l249_9 = _zz_when_MacArray_l199_7[9 : 0];
                        end else begin
                          if(when_MacArray_l222_3) begin
                            _zz_when_MacArray_l249_9 = _zz_when_MacArray_l199_7[10 : 1];
                          end else begin
                            if(when_MacArray_l223_3) begin
                              _zz_when_MacArray_l249_9 = _zz_when_MacArray_l199_7[11 : 2];
                            end else begin
                              if(when_MacArray_l224_3) begin
                                _zz_when_MacArray_l249_9 = _zz_when_MacArray_l199_7[12 : 3];
                              end else begin
                                if(when_MacArray_l225_3) begin
                                  _zz_when_MacArray_l249_9 = _zz_when_MacArray_l199_7[13 : 4];
                                end else begin
                                  if(when_MacArray_l226_3) begin
                                    _zz_when_MacArray_l249_9 = _zz_when_MacArray_l199_7[14 : 5];
                                  end else begin
                                    if(when_MacArray_l227_3) begin
                                      _zz_when_MacArray_l249_9 = _zz_when_MacArray_l199_7[15 : 6];
                                    end else begin
                                      if(when_MacArray_l228_3) begin
                                        _zz_when_MacArray_l249_9 = _zz_when_MacArray_l199_7[16 : 7];
                                      end else begin
                                        if(when_MacArray_l229_3) begin
                                          _zz_when_MacArray_l249_9 = _zz_when_MacArray_l199_7[17 : 8];
                                        end else begin
                                          if(when_MacArray_l230_3) begin
                                            _zz_when_MacArray_l249_9 = _zz_when_MacArray_l199_7[18 : 9];
                                          end else begin
                                            if(when_MacArray_l231_3) begin
                                              _zz_when_MacArray_l249_9 = _zz_when_MacArray_l199_7[19 : 10];
                                            end else begin
                                              if(when_MacArray_l232_3) begin
                                                _zz_when_MacArray_l249_9 = _zz_when_MacArray_l199_7[20 : 11];
                                              end else begin
                                                if(when_MacArray_l233_3) begin
                                                  _zz_when_MacArray_l249_9 = _zz_when_MacArray_l199_7[21 : 12];
                                                end else begin
                                                  if(when_MacArray_l234_3) begin
                                                    _zz_when_MacArray_l249_9 = _zz_when_MacArray_l199_7[22 : 13];
                                                  end else begin
                                                    if(when_MacArray_l235_3) begin
                                                      _zz_when_MacArray_l249_9 = _zz_when_MacArray_l199_7[23 : 14];
                                                    end else begin
                                                      if(when_MacArray_l236_3) begin
                                                        _zz_when_MacArray_l249_9 = _zz_when_MacArray_l199_7[24 : 15];
                                                      end else begin
                                                        if(when_MacArray_l237_3) begin
                                                          _zz_when_MacArray_l249_9 = _zz_when_MacArray_l199_7[25 : 16];
                                                        end else begin
                                                          if(when_MacArray_l238_3) begin
                                                            _zz_when_MacArray_l249_9 = _zz_when_MacArray_l199_7[26 : 17];
                                                          end else begin
                                                            if(when_MacArray_l239_3) begin
                                                              _zz_when_MacArray_l249_9 = _zz_when_MacArray_l199_7[27 : 18];
                                                            end else begin
                                                              if(when_MacArray_l240_3) begin
                                                                _zz_when_MacArray_l249_9 = _zz_when_MacArray_l199_7[28 : 19];
                                                              end else begin
                                                                if(when_MacArray_l241_3) begin
                                                                  _zz_when_MacArray_l249_9 = _zz_when_MacArray_l199_7[29 : 20];
                                                                end else begin
                                                                  _zz_when_MacArray_l249_9 = _zz_when_MacArray_l199_7[30 : 21];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  always @(*) begin
    _zz_when_MacArray_l249_10 = 1'b0;
    if(when_MacArray_l211_3) begin
      _zz_when_MacArray_l249_10 = 1'b0;
    end else begin
      if(when_MacArray_l212_3) begin
        _zz_when_MacArray_l249_10 = 1'b0;
      end else begin
        if(when_MacArray_l213_3) begin
          _zz_when_MacArray_l249_10 = 1'b0;
        end else begin
          if(when_MacArray_l214_3) begin
            _zz_when_MacArray_l249_10 = 1'b0;
          end else begin
            if(when_MacArray_l215_3) begin
              _zz_when_MacArray_l249_10 = 1'b0;
            end else begin
              if(when_MacArray_l216_3) begin
                _zz_when_MacArray_l249_10 = 1'b0;
              end else begin
                if(when_MacArray_l217_3) begin
                  _zz_when_MacArray_l249_10 = 1'b0;
                end else begin
                  if(when_MacArray_l218_3) begin
                    _zz_when_MacArray_l249_10 = 1'b0;
                  end else begin
                    if(when_MacArray_l219_3) begin
                      _zz_when_MacArray_l249_10 = 1'b0;
                    end else begin
                      if(when_MacArray_l220_3) begin
                        _zz_when_MacArray_l249_10 = 1'b0;
                      end else begin
                        if(when_MacArray_l221_3) begin
                          _zz_when_MacArray_l249_10 = 1'b0;
                        end else begin
                          if(when_MacArray_l222_3) begin
                            _zz_when_MacArray_l249_10 = _zz_when_MacArray_l199_7[0];
                          end else begin
                            if(when_MacArray_l223_3) begin
                              _zz_when_MacArray_l249_10 = _zz_when_MacArray_l199_7[1];
                            end else begin
                              if(when_MacArray_l224_3) begin
                                _zz_when_MacArray_l249_10 = _zz_when_MacArray_l199_7[2];
                              end else begin
                                if(when_MacArray_l225_3) begin
                                  _zz_when_MacArray_l249_10 = _zz_when_MacArray_l199_7[3];
                                end else begin
                                  if(when_MacArray_l226_3) begin
                                    _zz_when_MacArray_l249_10 = _zz_when_MacArray_l199_7[4];
                                  end else begin
                                    if(when_MacArray_l227_3) begin
                                      _zz_when_MacArray_l249_10 = _zz_when_MacArray_l199_7[5];
                                    end else begin
                                      if(when_MacArray_l228_3) begin
                                        _zz_when_MacArray_l249_10 = _zz_when_MacArray_l199_7[6];
                                      end else begin
                                        if(when_MacArray_l229_3) begin
                                          _zz_when_MacArray_l249_10 = _zz_when_MacArray_l199_7[7];
                                        end else begin
                                          if(when_MacArray_l230_3) begin
                                            _zz_when_MacArray_l249_10 = _zz_when_MacArray_l199_7[8];
                                          end else begin
                                            if(when_MacArray_l231_3) begin
                                              _zz_when_MacArray_l249_10 = _zz_when_MacArray_l199_7[9];
                                            end else begin
                                              if(when_MacArray_l232_3) begin
                                                _zz_when_MacArray_l249_10 = _zz_when_MacArray_l199_7[10];
                                              end else begin
                                                if(when_MacArray_l233_3) begin
                                                  _zz_when_MacArray_l249_10 = _zz_when_MacArray_l199_7[11];
                                                end else begin
                                                  if(when_MacArray_l234_3) begin
                                                    _zz_when_MacArray_l249_10 = _zz_when_MacArray_l199_7[12];
                                                  end else begin
                                                    if(when_MacArray_l235_3) begin
                                                      _zz_when_MacArray_l249_10 = _zz_when_MacArray_l199_7[13];
                                                    end else begin
                                                      if(when_MacArray_l236_3) begin
                                                        _zz_when_MacArray_l249_10 = _zz_when_MacArray_l199_7[14];
                                                      end else begin
                                                        if(when_MacArray_l237_3) begin
                                                          _zz_when_MacArray_l249_10 = _zz_when_MacArray_l199_7[15];
                                                        end else begin
                                                          if(when_MacArray_l238_3) begin
                                                            _zz_when_MacArray_l249_10 = _zz_when_MacArray_l199_7[16];
                                                          end else begin
                                                            if(when_MacArray_l239_3) begin
                                                              _zz_when_MacArray_l249_10 = _zz_when_MacArray_l199_7[17];
                                                            end else begin
                                                              if(when_MacArray_l240_3) begin
                                                                _zz_when_MacArray_l249_10 = _zz_when_MacArray_l199_7[18];
                                                              end else begin
                                                                if(when_MacArray_l241_3) begin
                                                                  _zz_when_MacArray_l249_10 = _zz_when_MacArray_l199_7[19];
                                                                end else begin
                                                                  _zz_when_MacArray_l249_10 = _zz_when_MacArray_l199_7[20];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_MacArray_l211_3 = (_zz_when_MacArray_l211_3 == 5'h0);
  assign when_MacArray_l212_3 = (_zz_when_MacArray_l211_3 == 5'h01);
  assign when_MacArray_l213_3 = (_zz_when_MacArray_l211_3 == 5'h02);
  assign when_MacArray_l214_3 = (_zz_when_MacArray_l211_3 == 5'h03);
  assign when_MacArray_l215_3 = (_zz_when_MacArray_l211_3 == 5'h04);
  assign when_MacArray_l216_3 = (_zz_when_MacArray_l211_3 == 5'h05);
  assign when_MacArray_l217_3 = (_zz_when_MacArray_l211_3 == 5'h06);
  assign when_MacArray_l218_3 = (_zz_when_MacArray_l211_3 == 5'h07);
  assign when_MacArray_l219_3 = (_zz_when_MacArray_l211_3 == 5'h08);
  assign when_MacArray_l220_3 = (_zz_when_MacArray_l211_3 == 5'h09);
  assign when_MacArray_l221_3 = (_zz_when_MacArray_l211_3 == 5'h0a);
  assign when_MacArray_l222_3 = (_zz_when_MacArray_l211_3 == 5'h0b);
  assign when_MacArray_l223_3 = (_zz_when_MacArray_l211_3 == 5'h0c);
  assign when_MacArray_l224_3 = (_zz_when_MacArray_l211_3 == 5'h0d);
  assign when_MacArray_l225_3 = (_zz_when_MacArray_l211_3 == 5'h0e);
  assign when_MacArray_l226_3 = (_zz_when_MacArray_l211_3 == 5'h0f);
  assign when_MacArray_l227_3 = (_zz_when_MacArray_l211_3 == 5'h10);
  assign when_MacArray_l228_3 = (_zz_when_MacArray_l211_3 == 5'h11);
  assign when_MacArray_l229_3 = (_zz_when_MacArray_l211_3 == 5'h12);
  assign when_MacArray_l230_3 = (_zz_when_MacArray_l211_3 == 5'h13);
  assign when_MacArray_l231_3 = (_zz_when_MacArray_l211_3 == 5'h14);
  assign when_MacArray_l232_3 = (_zz_when_MacArray_l211_3 == 5'h15);
  assign when_MacArray_l233_3 = (_zz_when_MacArray_l211_3 == 5'h16);
  assign when_MacArray_l234_3 = (_zz_when_MacArray_l211_3 == 5'h17);
  assign when_MacArray_l235_3 = (_zz_when_MacArray_l211_3 == 5'h18);
  assign when_MacArray_l236_3 = (_zz_when_MacArray_l211_3 == 5'h19);
  assign when_MacArray_l237_3 = (_zz_when_MacArray_l211_3 == 5'h1a);
  assign when_MacArray_l238_3 = (_zz_when_MacArray_l211_3 == 5'h1b);
  assign when_MacArray_l239_3 = (_zz_when_MacArray_l211_3 == 5'h1c);
  assign when_MacArray_l240_3 = (_zz_when_MacArray_l211_3 == 5'h1d);
  assign when_MacArray_l241_3 = (_zz_when_MacArray_l211_3 == 5'h1e);
  assign _zz_when_MacArray_l249_11 = (_zz__zz_when_MacArray_l249_11 + _zz__zz_when_MacArray_l249_11_1);
  assign when_MacArray_l249_3 = _zz_when_MacArray_l249_11[10];
  assign _zz_when_MacArray_l255_3 = (_zz__zz_when_MacArray_l255_3_1 + _zz__zz_when_MacArray_l255_3_3);
  always @(*) begin
    if(when_MacArray_l249_3) begin
      _zz_when_Fp16Ops_l68_23 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l68_23 = _zz_when_MacArray_l249_11[9 : 0];
    end
  end

  assign when_MacArray_l255_3 = (7'h1f <= _zz_when_MacArray_l255_3);
  assign when_MacArray_l257_3 = (_zz_when_MacArray_l255_3 == 7'h0);
  assign _zz_dequant_fp16_3_1 = (_zz_when_Fp16Ops_l68_22[15] ^ scale_regs_3[15]);
  assign _zz_when_Fp16Ops_l70_44 = (_zz_when_Fp16Ops_l68_22[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_45 = (scale_regs_3[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_46 = ((_zz_when_Fp16Ops_l68_22[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_22[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_47 = ((scale_regs_3[14 : 10] == 5'h1f) && (scale_regs_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_11 = (((_zz_when_Fp16Ops_l68_22[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_22[9 : 0] != 10'h0)) || ((scale_regs_3[14 : 10] == 5'h1f) && (scale_regs_3[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_11) begin
      _zz_dequant_fp16_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_11) begin
        _zz_dequant_fp16_3 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_11) begin
          _zz_dequant_fp16_3 = {{_zz_dequant_fp16_3_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_11) begin
            _zz_dequant_fp16_3 = {_zz_dequant_fp16_3_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_11) begin
              _zz_dequant_fp16_3 = {{_zz_dequant_fp16_3_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_11) begin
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

  assign _zz_when_Fp16Ops_l100_11 = ({1'b1,_zz_when_Fp16Ops_l68_22[9 : 0]} * {1'b1,scale_regs_3[9 : 0]});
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
      _zz_dequant_fp16_3_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_3_2 = _zz_when_Fp16Ops_l113_35[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_11 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_11));
  assign when_Fp16Ops_l122_11 = ($signed(_zz_when_Fp16Ops_l120_11) <= $signed(8'h0));
  assign when_Fp16Ops_l70_11 = ((_zz_when_Fp16Ops_l70_46 && _zz_when_Fp16Ops_l70_45) || (_zz_when_Fp16Ops_l70_44 && _zz_when_Fp16Ops_l70_47));
  assign when_Fp16Ops_l72_11 = (_zz_when_Fp16Ops_l70_46 || _zz_when_Fp16Ops_l70_47);
  assign when_Fp16Ops_l74_11 = (_zz_when_Fp16Ops_l70_44 || _zz_when_Fp16Ops_l70_45);
  assign dequant_fp16_3 = _zz_dequant_fp16_3;
  assign _zz_when_MacArray_l199_8 = accum_int_4[31];
  assign _zz_when_MacArray_l199_9 = (_zz_when_MacArray_l199_8 ? _zz__zz_when_MacArray_l199_9 : accum_int_4);
  assign when_MacArray_l192_4 = ($signed(accum_int_4) == $signed(32'h0));
  always @(*) begin
    if(when_MacArray_l192_4) begin
      _zz_when_Fp16Ops_l68_24 = 16'h0;
    end else begin
      if(when_MacArray_l255_4) begin
        _zz_when_Fp16Ops_l68_24 = {{_zz_when_MacArray_l199_8,5'h1f},10'h0};
      end else begin
        if(when_MacArray_l257_4) begin
          _zz_when_Fp16Ops_l68_24 = {_zz_when_MacArray_l199_8,15'h0};
        end else begin
          _zz_when_Fp16Ops_l68_24 = {{_zz_when_MacArray_l199_8,_zz_when_MacArray_l255_4[4 : 0]},_zz_when_Fp16Ops_l68_25};
        end
      end
    end
  end

  always @(*) begin
    _zz_when_MacArray_l211_4 = 5'h0;
    if(when_MacArray_l199_124) begin
      _zz_when_MacArray_l211_4 = 5'h01;
    end
    if(when_MacArray_l199_125) begin
      _zz_when_MacArray_l211_4 = 5'h02;
    end
    if(when_MacArray_l199_126) begin
      _zz_when_MacArray_l211_4 = 5'h03;
    end
    if(when_MacArray_l199_127) begin
      _zz_when_MacArray_l211_4 = 5'h04;
    end
    if(when_MacArray_l199_128) begin
      _zz_when_MacArray_l211_4 = 5'h05;
    end
    if(when_MacArray_l199_129) begin
      _zz_when_MacArray_l211_4 = 5'h06;
    end
    if(when_MacArray_l199_130) begin
      _zz_when_MacArray_l211_4 = 5'h07;
    end
    if(when_MacArray_l199_131) begin
      _zz_when_MacArray_l211_4 = 5'h08;
    end
    if(when_MacArray_l199_132) begin
      _zz_when_MacArray_l211_4 = 5'h09;
    end
    if(when_MacArray_l199_133) begin
      _zz_when_MacArray_l211_4 = 5'h0a;
    end
    if(when_MacArray_l199_134) begin
      _zz_when_MacArray_l211_4 = 5'h0b;
    end
    if(when_MacArray_l199_135) begin
      _zz_when_MacArray_l211_4 = 5'h0c;
    end
    if(when_MacArray_l199_136) begin
      _zz_when_MacArray_l211_4 = 5'h0d;
    end
    if(when_MacArray_l199_137) begin
      _zz_when_MacArray_l211_4 = 5'h0e;
    end
    if(when_MacArray_l199_138) begin
      _zz_when_MacArray_l211_4 = 5'h0f;
    end
    if(when_MacArray_l199_139) begin
      _zz_when_MacArray_l211_4 = 5'h10;
    end
    if(when_MacArray_l199_140) begin
      _zz_when_MacArray_l211_4 = 5'h11;
    end
    if(when_MacArray_l199_141) begin
      _zz_when_MacArray_l211_4 = 5'h12;
    end
    if(when_MacArray_l199_142) begin
      _zz_when_MacArray_l211_4 = 5'h13;
    end
    if(when_MacArray_l199_143) begin
      _zz_when_MacArray_l211_4 = 5'h14;
    end
    if(when_MacArray_l199_144) begin
      _zz_when_MacArray_l211_4 = 5'h15;
    end
    if(when_MacArray_l199_145) begin
      _zz_when_MacArray_l211_4 = 5'h16;
    end
    if(when_MacArray_l199_146) begin
      _zz_when_MacArray_l211_4 = 5'h17;
    end
    if(when_MacArray_l199_147) begin
      _zz_when_MacArray_l211_4 = 5'h18;
    end
    if(when_MacArray_l199_148) begin
      _zz_when_MacArray_l211_4 = 5'h19;
    end
    if(when_MacArray_l199_149) begin
      _zz_when_MacArray_l211_4 = 5'h1a;
    end
    if(when_MacArray_l199_150) begin
      _zz_when_MacArray_l211_4 = 5'h1b;
    end
    if(when_MacArray_l199_151) begin
      _zz_when_MacArray_l211_4 = 5'h1c;
    end
    if(when_MacArray_l199_152) begin
      _zz_when_MacArray_l211_4 = 5'h1d;
    end
    if(when_MacArray_l199_153) begin
      _zz_when_MacArray_l211_4 = 5'h1e;
    end
    if(when_MacArray_l199_154) begin
      _zz_when_MacArray_l211_4 = 5'h1f;
    end
  end

  assign when_MacArray_l199_124 = _zz_when_MacArray_l199_9[1];
  assign when_MacArray_l199_125 = _zz_when_MacArray_l199_9[2];
  assign when_MacArray_l199_126 = _zz_when_MacArray_l199_9[3];
  assign when_MacArray_l199_127 = _zz_when_MacArray_l199_9[4];
  assign when_MacArray_l199_128 = _zz_when_MacArray_l199_9[5];
  assign when_MacArray_l199_129 = _zz_when_MacArray_l199_9[6];
  assign when_MacArray_l199_130 = _zz_when_MacArray_l199_9[7];
  assign when_MacArray_l199_131 = _zz_when_MacArray_l199_9[8];
  assign when_MacArray_l199_132 = _zz_when_MacArray_l199_9[9];
  assign when_MacArray_l199_133 = _zz_when_MacArray_l199_9[10];
  assign when_MacArray_l199_134 = _zz_when_MacArray_l199_9[11];
  assign when_MacArray_l199_135 = _zz_when_MacArray_l199_9[12];
  assign when_MacArray_l199_136 = _zz_when_MacArray_l199_9[13];
  assign when_MacArray_l199_137 = _zz_when_MacArray_l199_9[14];
  assign when_MacArray_l199_138 = _zz_when_MacArray_l199_9[15];
  assign when_MacArray_l199_139 = _zz_when_MacArray_l199_9[16];
  assign when_MacArray_l199_140 = _zz_when_MacArray_l199_9[17];
  assign when_MacArray_l199_141 = _zz_when_MacArray_l199_9[18];
  assign when_MacArray_l199_142 = _zz_when_MacArray_l199_9[19];
  assign when_MacArray_l199_143 = _zz_when_MacArray_l199_9[20];
  assign when_MacArray_l199_144 = _zz_when_MacArray_l199_9[21];
  assign when_MacArray_l199_145 = _zz_when_MacArray_l199_9[22];
  assign when_MacArray_l199_146 = _zz_when_MacArray_l199_9[23];
  assign when_MacArray_l199_147 = _zz_when_MacArray_l199_9[24];
  assign when_MacArray_l199_148 = _zz_when_MacArray_l199_9[25];
  assign when_MacArray_l199_149 = _zz_when_MacArray_l199_9[26];
  assign when_MacArray_l199_150 = _zz_when_MacArray_l199_9[27];
  assign when_MacArray_l199_151 = _zz_when_MacArray_l199_9[28];
  assign when_MacArray_l199_152 = _zz_when_MacArray_l199_9[29];
  assign when_MacArray_l199_153 = _zz_when_MacArray_l199_9[30];
  assign when_MacArray_l199_154 = _zz_when_MacArray_l199_9[31];
  always @(*) begin
    _zz_when_MacArray_l249_12 = 10'h0;
    if(when_MacArray_l211_4) begin
      _zz_when_MacArray_l249_12 = 10'h0;
    end else begin
      if(when_MacArray_l212_4) begin
        _zz_when_MacArray_l249_12 = {_zz_when_MacArray_l199_9[0],9'h0};
      end else begin
        if(when_MacArray_l213_4) begin
          _zz_when_MacArray_l249_12 = {_zz_when_MacArray_l199_9[1 : 0],8'h0};
        end else begin
          if(when_MacArray_l214_4) begin
            _zz_when_MacArray_l249_12 = {_zz_when_MacArray_l199_9[2 : 0],7'h0};
          end else begin
            if(when_MacArray_l215_4) begin
              _zz_when_MacArray_l249_12 = {_zz_when_MacArray_l199_9[3 : 0],6'h0};
            end else begin
              if(when_MacArray_l216_4) begin
                _zz_when_MacArray_l249_12 = {_zz_when_MacArray_l199_9[4 : 0],5'h0};
              end else begin
                if(when_MacArray_l217_4) begin
                  _zz_when_MacArray_l249_12 = {_zz_when_MacArray_l199_9[5 : 0],4'b0000};
                end else begin
                  if(when_MacArray_l218_4) begin
                    _zz_when_MacArray_l249_12 = {_zz_when_MacArray_l199_9[6 : 0],3'b000};
                  end else begin
                    if(when_MacArray_l219_4) begin
                      _zz_when_MacArray_l249_12 = {_zz_when_MacArray_l199_9[7 : 0],2'b00};
                    end else begin
                      if(when_MacArray_l220_4) begin
                        _zz_when_MacArray_l249_12 = {_zz_when_MacArray_l199_9[8 : 0],1'b0};
                      end else begin
                        if(when_MacArray_l221_4) begin
                          _zz_when_MacArray_l249_12 = _zz_when_MacArray_l199_9[9 : 0];
                        end else begin
                          if(when_MacArray_l222_4) begin
                            _zz_when_MacArray_l249_12 = _zz_when_MacArray_l199_9[10 : 1];
                          end else begin
                            if(when_MacArray_l223_4) begin
                              _zz_when_MacArray_l249_12 = _zz_when_MacArray_l199_9[11 : 2];
                            end else begin
                              if(when_MacArray_l224_4) begin
                                _zz_when_MacArray_l249_12 = _zz_when_MacArray_l199_9[12 : 3];
                              end else begin
                                if(when_MacArray_l225_4) begin
                                  _zz_when_MacArray_l249_12 = _zz_when_MacArray_l199_9[13 : 4];
                                end else begin
                                  if(when_MacArray_l226_4) begin
                                    _zz_when_MacArray_l249_12 = _zz_when_MacArray_l199_9[14 : 5];
                                  end else begin
                                    if(when_MacArray_l227_4) begin
                                      _zz_when_MacArray_l249_12 = _zz_when_MacArray_l199_9[15 : 6];
                                    end else begin
                                      if(when_MacArray_l228_4) begin
                                        _zz_when_MacArray_l249_12 = _zz_when_MacArray_l199_9[16 : 7];
                                      end else begin
                                        if(when_MacArray_l229_4) begin
                                          _zz_when_MacArray_l249_12 = _zz_when_MacArray_l199_9[17 : 8];
                                        end else begin
                                          if(when_MacArray_l230_4) begin
                                            _zz_when_MacArray_l249_12 = _zz_when_MacArray_l199_9[18 : 9];
                                          end else begin
                                            if(when_MacArray_l231_4) begin
                                              _zz_when_MacArray_l249_12 = _zz_when_MacArray_l199_9[19 : 10];
                                            end else begin
                                              if(when_MacArray_l232_4) begin
                                                _zz_when_MacArray_l249_12 = _zz_when_MacArray_l199_9[20 : 11];
                                              end else begin
                                                if(when_MacArray_l233_4) begin
                                                  _zz_when_MacArray_l249_12 = _zz_when_MacArray_l199_9[21 : 12];
                                                end else begin
                                                  if(when_MacArray_l234_4) begin
                                                    _zz_when_MacArray_l249_12 = _zz_when_MacArray_l199_9[22 : 13];
                                                  end else begin
                                                    if(when_MacArray_l235_4) begin
                                                      _zz_when_MacArray_l249_12 = _zz_when_MacArray_l199_9[23 : 14];
                                                    end else begin
                                                      if(when_MacArray_l236_4) begin
                                                        _zz_when_MacArray_l249_12 = _zz_when_MacArray_l199_9[24 : 15];
                                                      end else begin
                                                        if(when_MacArray_l237_4) begin
                                                          _zz_when_MacArray_l249_12 = _zz_when_MacArray_l199_9[25 : 16];
                                                        end else begin
                                                          if(when_MacArray_l238_4) begin
                                                            _zz_when_MacArray_l249_12 = _zz_when_MacArray_l199_9[26 : 17];
                                                          end else begin
                                                            if(when_MacArray_l239_4) begin
                                                              _zz_when_MacArray_l249_12 = _zz_when_MacArray_l199_9[27 : 18];
                                                            end else begin
                                                              if(when_MacArray_l240_4) begin
                                                                _zz_when_MacArray_l249_12 = _zz_when_MacArray_l199_9[28 : 19];
                                                              end else begin
                                                                if(when_MacArray_l241_4) begin
                                                                  _zz_when_MacArray_l249_12 = _zz_when_MacArray_l199_9[29 : 20];
                                                                end else begin
                                                                  _zz_when_MacArray_l249_12 = _zz_when_MacArray_l199_9[30 : 21];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  always @(*) begin
    _zz_when_MacArray_l249_13 = 1'b0;
    if(when_MacArray_l211_4) begin
      _zz_when_MacArray_l249_13 = 1'b0;
    end else begin
      if(when_MacArray_l212_4) begin
        _zz_when_MacArray_l249_13 = 1'b0;
      end else begin
        if(when_MacArray_l213_4) begin
          _zz_when_MacArray_l249_13 = 1'b0;
        end else begin
          if(when_MacArray_l214_4) begin
            _zz_when_MacArray_l249_13 = 1'b0;
          end else begin
            if(when_MacArray_l215_4) begin
              _zz_when_MacArray_l249_13 = 1'b0;
            end else begin
              if(when_MacArray_l216_4) begin
                _zz_when_MacArray_l249_13 = 1'b0;
              end else begin
                if(when_MacArray_l217_4) begin
                  _zz_when_MacArray_l249_13 = 1'b0;
                end else begin
                  if(when_MacArray_l218_4) begin
                    _zz_when_MacArray_l249_13 = 1'b0;
                  end else begin
                    if(when_MacArray_l219_4) begin
                      _zz_when_MacArray_l249_13 = 1'b0;
                    end else begin
                      if(when_MacArray_l220_4) begin
                        _zz_when_MacArray_l249_13 = 1'b0;
                      end else begin
                        if(when_MacArray_l221_4) begin
                          _zz_when_MacArray_l249_13 = 1'b0;
                        end else begin
                          if(when_MacArray_l222_4) begin
                            _zz_when_MacArray_l249_13 = _zz_when_MacArray_l199_9[0];
                          end else begin
                            if(when_MacArray_l223_4) begin
                              _zz_when_MacArray_l249_13 = _zz_when_MacArray_l199_9[1];
                            end else begin
                              if(when_MacArray_l224_4) begin
                                _zz_when_MacArray_l249_13 = _zz_when_MacArray_l199_9[2];
                              end else begin
                                if(when_MacArray_l225_4) begin
                                  _zz_when_MacArray_l249_13 = _zz_when_MacArray_l199_9[3];
                                end else begin
                                  if(when_MacArray_l226_4) begin
                                    _zz_when_MacArray_l249_13 = _zz_when_MacArray_l199_9[4];
                                  end else begin
                                    if(when_MacArray_l227_4) begin
                                      _zz_when_MacArray_l249_13 = _zz_when_MacArray_l199_9[5];
                                    end else begin
                                      if(when_MacArray_l228_4) begin
                                        _zz_when_MacArray_l249_13 = _zz_when_MacArray_l199_9[6];
                                      end else begin
                                        if(when_MacArray_l229_4) begin
                                          _zz_when_MacArray_l249_13 = _zz_when_MacArray_l199_9[7];
                                        end else begin
                                          if(when_MacArray_l230_4) begin
                                            _zz_when_MacArray_l249_13 = _zz_when_MacArray_l199_9[8];
                                          end else begin
                                            if(when_MacArray_l231_4) begin
                                              _zz_when_MacArray_l249_13 = _zz_when_MacArray_l199_9[9];
                                            end else begin
                                              if(when_MacArray_l232_4) begin
                                                _zz_when_MacArray_l249_13 = _zz_when_MacArray_l199_9[10];
                                              end else begin
                                                if(when_MacArray_l233_4) begin
                                                  _zz_when_MacArray_l249_13 = _zz_when_MacArray_l199_9[11];
                                                end else begin
                                                  if(when_MacArray_l234_4) begin
                                                    _zz_when_MacArray_l249_13 = _zz_when_MacArray_l199_9[12];
                                                  end else begin
                                                    if(when_MacArray_l235_4) begin
                                                      _zz_when_MacArray_l249_13 = _zz_when_MacArray_l199_9[13];
                                                    end else begin
                                                      if(when_MacArray_l236_4) begin
                                                        _zz_when_MacArray_l249_13 = _zz_when_MacArray_l199_9[14];
                                                      end else begin
                                                        if(when_MacArray_l237_4) begin
                                                          _zz_when_MacArray_l249_13 = _zz_when_MacArray_l199_9[15];
                                                        end else begin
                                                          if(when_MacArray_l238_4) begin
                                                            _zz_when_MacArray_l249_13 = _zz_when_MacArray_l199_9[16];
                                                          end else begin
                                                            if(when_MacArray_l239_4) begin
                                                              _zz_when_MacArray_l249_13 = _zz_when_MacArray_l199_9[17];
                                                            end else begin
                                                              if(when_MacArray_l240_4) begin
                                                                _zz_when_MacArray_l249_13 = _zz_when_MacArray_l199_9[18];
                                                              end else begin
                                                                if(when_MacArray_l241_4) begin
                                                                  _zz_when_MacArray_l249_13 = _zz_when_MacArray_l199_9[19];
                                                                end else begin
                                                                  _zz_when_MacArray_l249_13 = _zz_when_MacArray_l199_9[20];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_MacArray_l211_4 = (_zz_when_MacArray_l211_4 == 5'h0);
  assign when_MacArray_l212_4 = (_zz_when_MacArray_l211_4 == 5'h01);
  assign when_MacArray_l213_4 = (_zz_when_MacArray_l211_4 == 5'h02);
  assign when_MacArray_l214_4 = (_zz_when_MacArray_l211_4 == 5'h03);
  assign when_MacArray_l215_4 = (_zz_when_MacArray_l211_4 == 5'h04);
  assign when_MacArray_l216_4 = (_zz_when_MacArray_l211_4 == 5'h05);
  assign when_MacArray_l217_4 = (_zz_when_MacArray_l211_4 == 5'h06);
  assign when_MacArray_l218_4 = (_zz_when_MacArray_l211_4 == 5'h07);
  assign when_MacArray_l219_4 = (_zz_when_MacArray_l211_4 == 5'h08);
  assign when_MacArray_l220_4 = (_zz_when_MacArray_l211_4 == 5'h09);
  assign when_MacArray_l221_4 = (_zz_when_MacArray_l211_4 == 5'h0a);
  assign when_MacArray_l222_4 = (_zz_when_MacArray_l211_4 == 5'h0b);
  assign when_MacArray_l223_4 = (_zz_when_MacArray_l211_4 == 5'h0c);
  assign when_MacArray_l224_4 = (_zz_when_MacArray_l211_4 == 5'h0d);
  assign when_MacArray_l225_4 = (_zz_when_MacArray_l211_4 == 5'h0e);
  assign when_MacArray_l226_4 = (_zz_when_MacArray_l211_4 == 5'h0f);
  assign when_MacArray_l227_4 = (_zz_when_MacArray_l211_4 == 5'h10);
  assign when_MacArray_l228_4 = (_zz_when_MacArray_l211_4 == 5'h11);
  assign when_MacArray_l229_4 = (_zz_when_MacArray_l211_4 == 5'h12);
  assign when_MacArray_l230_4 = (_zz_when_MacArray_l211_4 == 5'h13);
  assign when_MacArray_l231_4 = (_zz_when_MacArray_l211_4 == 5'h14);
  assign when_MacArray_l232_4 = (_zz_when_MacArray_l211_4 == 5'h15);
  assign when_MacArray_l233_4 = (_zz_when_MacArray_l211_4 == 5'h16);
  assign when_MacArray_l234_4 = (_zz_when_MacArray_l211_4 == 5'h17);
  assign when_MacArray_l235_4 = (_zz_when_MacArray_l211_4 == 5'h18);
  assign when_MacArray_l236_4 = (_zz_when_MacArray_l211_4 == 5'h19);
  assign when_MacArray_l237_4 = (_zz_when_MacArray_l211_4 == 5'h1a);
  assign when_MacArray_l238_4 = (_zz_when_MacArray_l211_4 == 5'h1b);
  assign when_MacArray_l239_4 = (_zz_when_MacArray_l211_4 == 5'h1c);
  assign when_MacArray_l240_4 = (_zz_when_MacArray_l211_4 == 5'h1d);
  assign when_MacArray_l241_4 = (_zz_when_MacArray_l211_4 == 5'h1e);
  assign _zz_when_MacArray_l249_14 = (_zz__zz_when_MacArray_l249_14 + _zz__zz_when_MacArray_l249_14_1);
  assign when_MacArray_l249_4 = _zz_when_MacArray_l249_14[10];
  assign _zz_when_MacArray_l255_4 = (_zz__zz_when_MacArray_l255_4 + _zz__zz_when_MacArray_l255_4_2);
  always @(*) begin
    if(when_MacArray_l249_4) begin
      _zz_when_Fp16Ops_l68_25 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l68_25 = _zz_when_MacArray_l249_14[9 : 0];
    end
  end

  assign when_MacArray_l255_4 = (7'h1f <= _zz_when_MacArray_l255_4);
  assign when_MacArray_l257_4 = (_zz_when_MacArray_l255_4 == 7'h0);
  assign _zz_dequant_fp16_4_1 = (_zz_when_Fp16Ops_l68_24[15] ^ scale_regs_4[15]);
  assign _zz_when_Fp16Ops_l70_48 = (_zz_when_Fp16Ops_l68_24[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_49 = (scale_regs_4[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_50 = ((_zz_when_Fp16Ops_l68_24[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_24[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_51 = ((scale_regs_4[14 : 10] == 5'h1f) && (scale_regs_4[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_12 = (((_zz_when_Fp16Ops_l68_24[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_24[9 : 0] != 10'h0)) || ((scale_regs_4[14 : 10] == 5'h1f) && (scale_regs_4[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_12) begin
      _zz_dequant_fp16_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_12) begin
        _zz_dequant_fp16_4 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_12) begin
          _zz_dequant_fp16_4 = {{_zz_dequant_fp16_4_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_12) begin
            _zz_dequant_fp16_4 = {_zz_dequant_fp16_4_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_12) begin
              _zz_dequant_fp16_4 = {{_zz_dequant_fp16_4_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_12) begin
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

  assign _zz_when_Fp16Ops_l100_12 = ({1'b1,_zz_when_Fp16Ops_l68_24[9 : 0]} * {1'b1,scale_regs_4[9 : 0]});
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
      _zz_dequant_fp16_4_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_4_2 = _zz_when_Fp16Ops_l113_38[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_12 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_12));
  assign when_Fp16Ops_l122_12 = ($signed(_zz_when_Fp16Ops_l120_12) <= $signed(8'h0));
  assign when_Fp16Ops_l70_12 = ((_zz_when_Fp16Ops_l70_50 && _zz_when_Fp16Ops_l70_49) || (_zz_when_Fp16Ops_l70_48 && _zz_when_Fp16Ops_l70_51));
  assign when_Fp16Ops_l72_12 = (_zz_when_Fp16Ops_l70_50 || _zz_when_Fp16Ops_l70_51);
  assign when_Fp16Ops_l74_12 = (_zz_when_Fp16Ops_l70_48 || _zz_when_Fp16Ops_l70_49);
  assign dequant_fp16_4 = _zz_dequant_fp16_4;
  assign _zz_when_MacArray_l199_10 = accum_int_5[31];
  assign _zz_when_MacArray_l199_11 = (_zz_when_MacArray_l199_10 ? _zz__zz_when_MacArray_l199_11 : accum_int_5);
  assign when_MacArray_l192_5 = ($signed(accum_int_5) == $signed(32'h0));
  always @(*) begin
    if(when_MacArray_l192_5) begin
      _zz_when_Fp16Ops_l68_26 = 16'h0;
    end else begin
      if(when_MacArray_l255_5) begin
        _zz_when_Fp16Ops_l68_26 = {{_zz_when_MacArray_l199_10,5'h1f},10'h0};
      end else begin
        if(when_MacArray_l257_5) begin
          _zz_when_Fp16Ops_l68_26 = {_zz_when_MacArray_l199_10,15'h0};
        end else begin
          _zz_when_Fp16Ops_l68_26 = {{_zz_when_MacArray_l199_10,_zz_when_MacArray_l255_5[4 : 0]},_zz_when_Fp16Ops_l68_27};
        end
      end
    end
  end

  always @(*) begin
    _zz_when_MacArray_l211_5 = 5'h0;
    if(when_MacArray_l199_155) begin
      _zz_when_MacArray_l211_5 = 5'h01;
    end
    if(when_MacArray_l199_156) begin
      _zz_when_MacArray_l211_5 = 5'h02;
    end
    if(when_MacArray_l199_157) begin
      _zz_when_MacArray_l211_5 = 5'h03;
    end
    if(when_MacArray_l199_158) begin
      _zz_when_MacArray_l211_5 = 5'h04;
    end
    if(when_MacArray_l199_159) begin
      _zz_when_MacArray_l211_5 = 5'h05;
    end
    if(when_MacArray_l199_160) begin
      _zz_when_MacArray_l211_5 = 5'h06;
    end
    if(when_MacArray_l199_161) begin
      _zz_when_MacArray_l211_5 = 5'h07;
    end
    if(when_MacArray_l199_162) begin
      _zz_when_MacArray_l211_5 = 5'h08;
    end
    if(when_MacArray_l199_163) begin
      _zz_when_MacArray_l211_5 = 5'h09;
    end
    if(when_MacArray_l199_164) begin
      _zz_when_MacArray_l211_5 = 5'h0a;
    end
    if(when_MacArray_l199_165) begin
      _zz_when_MacArray_l211_5 = 5'h0b;
    end
    if(when_MacArray_l199_166) begin
      _zz_when_MacArray_l211_5 = 5'h0c;
    end
    if(when_MacArray_l199_167) begin
      _zz_when_MacArray_l211_5 = 5'h0d;
    end
    if(when_MacArray_l199_168) begin
      _zz_when_MacArray_l211_5 = 5'h0e;
    end
    if(when_MacArray_l199_169) begin
      _zz_when_MacArray_l211_5 = 5'h0f;
    end
    if(when_MacArray_l199_170) begin
      _zz_when_MacArray_l211_5 = 5'h10;
    end
    if(when_MacArray_l199_171) begin
      _zz_when_MacArray_l211_5 = 5'h11;
    end
    if(when_MacArray_l199_172) begin
      _zz_when_MacArray_l211_5 = 5'h12;
    end
    if(when_MacArray_l199_173) begin
      _zz_when_MacArray_l211_5 = 5'h13;
    end
    if(when_MacArray_l199_174) begin
      _zz_when_MacArray_l211_5 = 5'h14;
    end
    if(when_MacArray_l199_175) begin
      _zz_when_MacArray_l211_5 = 5'h15;
    end
    if(when_MacArray_l199_176) begin
      _zz_when_MacArray_l211_5 = 5'h16;
    end
    if(when_MacArray_l199_177) begin
      _zz_when_MacArray_l211_5 = 5'h17;
    end
    if(when_MacArray_l199_178) begin
      _zz_when_MacArray_l211_5 = 5'h18;
    end
    if(when_MacArray_l199_179) begin
      _zz_when_MacArray_l211_5 = 5'h19;
    end
    if(when_MacArray_l199_180) begin
      _zz_when_MacArray_l211_5 = 5'h1a;
    end
    if(when_MacArray_l199_181) begin
      _zz_when_MacArray_l211_5 = 5'h1b;
    end
    if(when_MacArray_l199_182) begin
      _zz_when_MacArray_l211_5 = 5'h1c;
    end
    if(when_MacArray_l199_183) begin
      _zz_when_MacArray_l211_5 = 5'h1d;
    end
    if(when_MacArray_l199_184) begin
      _zz_when_MacArray_l211_5 = 5'h1e;
    end
    if(when_MacArray_l199_185) begin
      _zz_when_MacArray_l211_5 = 5'h1f;
    end
  end

  assign when_MacArray_l199_155 = _zz_when_MacArray_l199_11[1];
  assign when_MacArray_l199_156 = _zz_when_MacArray_l199_11[2];
  assign when_MacArray_l199_157 = _zz_when_MacArray_l199_11[3];
  assign when_MacArray_l199_158 = _zz_when_MacArray_l199_11[4];
  assign when_MacArray_l199_159 = _zz_when_MacArray_l199_11[5];
  assign when_MacArray_l199_160 = _zz_when_MacArray_l199_11[6];
  assign when_MacArray_l199_161 = _zz_when_MacArray_l199_11[7];
  assign when_MacArray_l199_162 = _zz_when_MacArray_l199_11[8];
  assign when_MacArray_l199_163 = _zz_when_MacArray_l199_11[9];
  assign when_MacArray_l199_164 = _zz_when_MacArray_l199_11[10];
  assign when_MacArray_l199_165 = _zz_when_MacArray_l199_11[11];
  assign when_MacArray_l199_166 = _zz_when_MacArray_l199_11[12];
  assign when_MacArray_l199_167 = _zz_when_MacArray_l199_11[13];
  assign when_MacArray_l199_168 = _zz_when_MacArray_l199_11[14];
  assign when_MacArray_l199_169 = _zz_when_MacArray_l199_11[15];
  assign when_MacArray_l199_170 = _zz_when_MacArray_l199_11[16];
  assign when_MacArray_l199_171 = _zz_when_MacArray_l199_11[17];
  assign when_MacArray_l199_172 = _zz_when_MacArray_l199_11[18];
  assign when_MacArray_l199_173 = _zz_when_MacArray_l199_11[19];
  assign when_MacArray_l199_174 = _zz_when_MacArray_l199_11[20];
  assign when_MacArray_l199_175 = _zz_when_MacArray_l199_11[21];
  assign when_MacArray_l199_176 = _zz_when_MacArray_l199_11[22];
  assign when_MacArray_l199_177 = _zz_when_MacArray_l199_11[23];
  assign when_MacArray_l199_178 = _zz_when_MacArray_l199_11[24];
  assign when_MacArray_l199_179 = _zz_when_MacArray_l199_11[25];
  assign when_MacArray_l199_180 = _zz_when_MacArray_l199_11[26];
  assign when_MacArray_l199_181 = _zz_when_MacArray_l199_11[27];
  assign when_MacArray_l199_182 = _zz_when_MacArray_l199_11[28];
  assign when_MacArray_l199_183 = _zz_when_MacArray_l199_11[29];
  assign when_MacArray_l199_184 = _zz_when_MacArray_l199_11[30];
  assign when_MacArray_l199_185 = _zz_when_MacArray_l199_11[31];
  always @(*) begin
    _zz_when_MacArray_l249_15 = 10'h0;
    if(when_MacArray_l211_5) begin
      _zz_when_MacArray_l249_15 = 10'h0;
    end else begin
      if(when_MacArray_l212_5) begin
        _zz_when_MacArray_l249_15 = {_zz_when_MacArray_l199_11[0],9'h0};
      end else begin
        if(when_MacArray_l213_5) begin
          _zz_when_MacArray_l249_15 = {_zz_when_MacArray_l199_11[1 : 0],8'h0};
        end else begin
          if(when_MacArray_l214_5) begin
            _zz_when_MacArray_l249_15 = {_zz_when_MacArray_l199_11[2 : 0],7'h0};
          end else begin
            if(when_MacArray_l215_5) begin
              _zz_when_MacArray_l249_15 = {_zz_when_MacArray_l199_11[3 : 0],6'h0};
            end else begin
              if(when_MacArray_l216_5) begin
                _zz_when_MacArray_l249_15 = {_zz_when_MacArray_l199_11[4 : 0],5'h0};
              end else begin
                if(when_MacArray_l217_5) begin
                  _zz_when_MacArray_l249_15 = {_zz_when_MacArray_l199_11[5 : 0],4'b0000};
                end else begin
                  if(when_MacArray_l218_5) begin
                    _zz_when_MacArray_l249_15 = {_zz_when_MacArray_l199_11[6 : 0],3'b000};
                  end else begin
                    if(when_MacArray_l219_5) begin
                      _zz_when_MacArray_l249_15 = {_zz_when_MacArray_l199_11[7 : 0],2'b00};
                    end else begin
                      if(when_MacArray_l220_5) begin
                        _zz_when_MacArray_l249_15 = {_zz_when_MacArray_l199_11[8 : 0],1'b0};
                      end else begin
                        if(when_MacArray_l221_5) begin
                          _zz_when_MacArray_l249_15 = _zz_when_MacArray_l199_11[9 : 0];
                        end else begin
                          if(when_MacArray_l222_5) begin
                            _zz_when_MacArray_l249_15 = _zz_when_MacArray_l199_11[10 : 1];
                          end else begin
                            if(when_MacArray_l223_5) begin
                              _zz_when_MacArray_l249_15 = _zz_when_MacArray_l199_11[11 : 2];
                            end else begin
                              if(when_MacArray_l224_5) begin
                                _zz_when_MacArray_l249_15 = _zz_when_MacArray_l199_11[12 : 3];
                              end else begin
                                if(when_MacArray_l225_5) begin
                                  _zz_when_MacArray_l249_15 = _zz_when_MacArray_l199_11[13 : 4];
                                end else begin
                                  if(when_MacArray_l226_5) begin
                                    _zz_when_MacArray_l249_15 = _zz_when_MacArray_l199_11[14 : 5];
                                  end else begin
                                    if(when_MacArray_l227_5) begin
                                      _zz_when_MacArray_l249_15 = _zz_when_MacArray_l199_11[15 : 6];
                                    end else begin
                                      if(when_MacArray_l228_5) begin
                                        _zz_when_MacArray_l249_15 = _zz_when_MacArray_l199_11[16 : 7];
                                      end else begin
                                        if(when_MacArray_l229_5) begin
                                          _zz_when_MacArray_l249_15 = _zz_when_MacArray_l199_11[17 : 8];
                                        end else begin
                                          if(when_MacArray_l230_5) begin
                                            _zz_when_MacArray_l249_15 = _zz_when_MacArray_l199_11[18 : 9];
                                          end else begin
                                            if(when_MacArray_l231_5) begin
                                              _zz_when_MacArray_l249_15 = _zz_when_MacArray_l199_11[19 : 10];
                                            end else begin
                                              if(when_MacArray_l232_5) begin
                                                _zz_when_MacArray_l249_15 = _zz_when_MacArray_l199_11[20 : 11];
                                              end else begin
                                                if(when_MacArray_l233_5) begin
                                                  _zz_when_MacArray_l249_15 = _zz_when_MacArray_l199_11[21 : 12];
                                                end else begin
                                                  if(when_MacArray_l234_5) begin
                                                    _zz_when_MacArray_l249_15 = _zz_when_MacArray_l199_11[22 : 13];
                                                  end else begin
                                                    if(when_MacArray_l235_5) begin
                                                      _zz_when_MacArray_l249_15 = _zz_when_MacArray_l199_11[23 : 14];
                                                    end else begin
                                                      if(when_MacArray_l236_5) begin
                                                        _zz_when_MacArray_l249_15 = _zz_when_MacArray_l199_11[24 : 15];
                                                      end else begin
                                                        if(when_MacArray_l237_5) begin
                                                          _zz_when_MacArray_l249_15 = _zz_when_MacArray_l199_11[25 : 16];
                                                        end else begin
                                                          if(when_MacArray_l238_5) begin
                                                            _zz_when_MacArray_l249_15 = _zz_when_MacArray_l199_11[26 : 17];
                                                          end else begin
                                                            if(when_MacArray_l239_5) begin
                                                              _zz_when_MacArray_l249_15 = _zz_when_MacArray_l199_11[27 : 18];
                                                            end else begin
                                                              if(when_MacArray_l240_5) begin
                                                                _zz_when_MacArray_l249_15 = _zz_when_MacArray_l199_11[28 : 19];
                                                              end else begin
                                                                if(when_MacArray_l241_5) begin
                                                                  _zz_when_MacArray_l249_15 = _zz_when_MacArray_l199_11[29 : 20];
                                                                end else begin
                                                                  _zz_when_MacArray_l249_15 = _zz_when_MacArray_l199_11[30 : 21];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  always @(*) begin
    _zz_when_MacArray_l249_16 = 1'b0;
    if(when_MacArray_l211_5) begin
      _zz_when_MacArray_l249_16 = 1'b0;
    end else begin
      if(when_MacArray_l212_5) begin
        _zz_when_MacArray_l249_16 = 1'b0;
      end else begin
        if(when_MacArray_l213_5) begin
          _zz_when_MacArray_l249_16 = 1'b0;
        end else begin
          if(when_MacArray_l214_5) begin
            _zz_when_MacArray_l249_16 = 1'b0;
          end else begin
            if(when_MacArray_l215_5) begin
              _zz_when_MacArray_l249_16 = 1'b0;
            end else begin
              if(when_MacArray_l216_5) begin
                _zz_when_MacArray_l249_16 = 1'b0;
              end else begin
                if(when_MacArray_l217_5) begin
                  _zz_when_MacArray_l249_16 = 1'b0;
                end else begin
                  if(when_MacArray_l218_5) begin
                    _zz_when_MacArray_l249_16 = 1'b0;
                  end else begin
                    if(when_MacArray_l219_5) begin
                      _zz_when_MacArray_l249_16 = 1'b0;
                    end else begin
                      if(when_MacArray_l220_5) begin
                        _zz_when_MacArray_l249_16 = 1'b0;
                      end else begin
                        if(when_MacArray_l221_5) begin
                          _zz_when_MacArray_l249_16 = 1'b0;
                        end else begin
                          if(when_MacArray_l222_5) begin
                            _zz_when_MacArray_l249_16 = _zz_when_MacArray_l199_11[0];
                          end else begin
                            if(when_MacArray_l223_5) begin
                              _zz_when_MacArray_l249_16 = _zz_when_MacArray_l199_11[1];
                            end else begin
                              if(when_MacArray_l224_5) begin
                                _zz_when_MacArray_l249_16 = _zz_when_MacArray_l199_11[2];
                              end else begin
                                if(when_MacArray_l225_5) begin
                                  _zz_when_MacArray_l249_16 = _zz_when_MacArray_l199_11[3];
                                end else begin
                                  if(when_MacArray_l226_5) begin
                                    _zz_when_MacArray_l249_16 = _zz_when_MacArray_l199_11[4];
                                  end else begin
                                    if(when_MacArray_l227_5) begin
                                      _zz_when_MacArray_l249_16 = _zz_when_MacArray_l199_11[5];
                                    end else begin
                                      if(when_MacArray_l228_5) begin
                                        _zz_when_MacArray_l249_16 = _zz_when_MacArray_l199_11[6];
                                      end else begin
                                        if(when_MacArray_l229_5) begin
                                          _zz_when_MacArray_l249_16 = _zz_when_MacArray_l199_11[7];
                                        end else begin
                                          if(when_MacArray_l230_5) begin
                                            _zz_when_MacArray_l249_16 = _zz_when_MacArray_l199_11[8];
                                          end else begin
                                            if(when_MacArray_l231_5) begin
                                              _zz_when_MacArray_l249_16 = _zz_when_MacArray_l199_11[9];
                                            end else begin
                                              if(when_MacArray_l232_5) begin
                                                _zz_when_MacArray_l249_16 = _zz_when_MacArray_l199_11[10];
                                              end else begin
                                                if(when_MacArray_l233_5) begin
                                                  _zz_when_MacArray_l249_16 = _zz_when_MacArray_l199_11[11];
                                                end else begin
                                                  if(when_MacArray_l234_5) begin
                                                    _zz_when_MacArray_l249_16 = _zz_when_MacArray_l199_11[12];
                                                  end else begin
                                                    if(when_MacArray_l235_5) begin
                                                      _zz_when_MacArray_l249_16 = _zz_when_MacArray_l199_11[13];
                                                    end else begin
                                                      if(when_MacArray_l236_5) begin
                                                        _zz_when_MacArray_l249_16 = _zz_when_MacArray_l199_11[14];
                                                      end else begin
                                                        if(when_MacArray_l237_5) begin
                                                          _zz_when_MacArray_l249_16 = _zz_when_MacArray_l199_11[15];
                                                        end else begin
                                                          if(when_MacArray_l238_5) begin
                                                            _zz_when_MacArray_l249_16 = _zz_when_MacArray_l199_11[16];
                                                          end else begin
                                                            if(when_MacArray_l239_5) begin
                                                              _zz_when_MacArray_l249_16 = _zz_when_MacArray_l199_11[17];
                                                            end else begin
                                                              if(when_MacArray_l240_5) begin
                                                                _zz_when_MacArray_l249_16 = _zz_when_MacArray_l199_11[18];
                                                              end else begin
                                                                if(when_MacArray_l241_5) begin
                                                                  _zz_when_MacArray_l249_16 = _zz_when_MacArray_l199_11[19];
                                                                end else begin
                                                                  _zz_when_MacArray_l249_16 = _zz_when_MacArray_l199_11[20];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_MacArray_l211_5 = (_zz_when_MacArray_l211_5 == 5'h0);
  assign when_MacArray_l212_5 = (_zz_when_MacArray_l211_5 == 5'h01);
  assign when_MacArray_l213_5 = (_zz_when_MacArray_l211_5 == 5'h02);
  assign when_MacArray_l214_5 = (_zz_when_MacArray_l211_5 == 5'h03);
  assign when_MacArray_l215_5 = (_zz_when_MacArray_l211_5 == 5'h04);
  assign when_MacArray_l216_5 = (_zz_when_MacArray_l211_5 == 5'h05);
  assign when_MacArray_l217_5 = (_zz_when_MacArray_l211_5 == 5'h06);
  assign when_MacArray_l218_5 = (_zz_when_MacArray_l211_5 == 5'h07);
  assign when_MacArray_l219_5 = (_zz_when_MacArray_l211_5 == 5'h08);
  assign when_MacArray_l220_5 = (_zz_when_MacArray_l211_5 == 5'h09);
  assign when_MacArray_l221_5 = (_zz_when_MacArray_l211_5 == 5'h0a);
  assign when_MacArray_l222_5 = (_zz_when_MacArray_l211_5 == 5'h0b);
  assign when_MacArray_l223_5 = (_zz_when_MacArray_l211_5 == 5'h0c);
  assign when_MacArray_l224_5 = (_zz_when_MacArray_l211_5 == 5'h0d);
  assign when_MacArray_l225_5 = (_zz_when_MacArray_l211_5 == 5'h0e);
  assign when_MacArray_l226_5 = (_zz_when_MacArray_l211_5 == 5'h0f);
  assign when_MacArray_l227_5 = (_zz_when_MacArray_l211_5 == 5'h10);
  assign when_MacArray_l228_5 = (_zz_when_MacArray_l211_5 == 5'h11);
  assign when_MacArray_l229_5 = (_zz_when_MacArray_l211_5 == 5'h12);
  assign when_MacArray_l230_5 = (_zz_when_MacArray_l211_5 == 5'h13);
  assign when_MacArray_l231_5 = (_zz_when_MacArray_l211_5 == 5'h14);
  assign when_MacArray_l232_5 = (_zz_when_MacArray_l211_5 == 5'h15);
  assign when_MacArray_l233_5 = (_zz_when_MacArray_l211_5 == 5'h16);
  assign when_MacArray_l234_5 = (_zz_when_MacArray_l211_5 == 5'h17);
  assign when_MacArray_l235_5 = (_zz_when_MacArray_l211_5 == 5'h18);
  assign when_MacArray_l236_5 = (_zz_when_MacArray_l211_5 == 5'h19);
  assign when_MacArray_l237_5 = (_zz_when_MacArray_l211_5 == 5'h1a);
  assign when_MacArray_l238_5 = (_zz_when_MacArray_l211_5 == 5'h1b);
  assign when_MacArray_l239_5 = (_zz_when_MacArray_l211_5 == 5'h1c);
  assign when_MacArray_l240_5 = (_zz_when_MacArray_l211_5 == 5'h1d);
  assign when_MacArray_l241_5 = (_zz_when_MacArray_l211_5 == 5'h1e);
  assign _zz_when_MacArray_l249_17 = (_zz__zz_when_MacArray_l249_17 + _zz__zz_when_MacArray_l249_17_1);
  assign when_MacArray_l249_5 = _zz_when_MacArray_l249_17[10];
  assign _zz_when_MacArray_l255_5 = (_zz__zz_when_MacArray_l255_5 + _zz__zz_when_MacArray_l255_5_2);
  always @(*) begin
    if(when_MacArray_l249_5) begin
      _zz_when_Fp16Ops_l68_27 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l68_27 = _zz_when_MacArray_l249_17[9 : 0];
    end
  end

  assign when_MacArray_l255_5 = (7'h1f <= _zz_when_MacArray_l255_5);
  assign when_MacArray_l257_5 = (_zz_when_MacArray_l255_5 == 7'h0);
  assign _zz_dequant_fp16_5_1 = (_zz_when_Fp16Ops_l68_26[15] ^ scale_regs_5[15]);
  assign _zz_when_Fp16Ops_l70_52 = (_zz_when_Fp16Ops_l68_26[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_53 = (scale_regs_5[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_54 = ((_zz_when_Fp16Ops_l68_26[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_26[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_55 = ((scale_regs_5[14 : 10] == 5'h1f) && (scale_regs_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_13 = (((_zz_when_Fp16Ops_l68_26[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_26[9 : 0] != 10'h0)) || ((scale_regs_5[14 : 10] == 5'h1f) && (scale_regs_5[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_13) begin
      _zz_dequant_fp16_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_13) begin
        _zz_dequant_fp16_5 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_13) begin
          _zz_dequant_fp16_5 = {{_zz_dequant_fp16_5_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_13) begin
            _zz_dequant_fp16_5 = {_zz_dequant_fp16_5_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_13) begin
              _zz_dequant_fp16_5 = {{_zz_dequant_fp16_5_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_13) begin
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

  assign _zz_when_Fp16Ops_l100_13 = ({1'b1,_zz_when_Fp16Ops_l68_26[9 : 0]} * {1'b1,scale_regs_5[9 : 0]});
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
      _zz_dequant_fp16_5_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_5_2 = _zz_when_Fp16Ops_l113_41[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_13 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_13));
  assign when_Fp16Ops_l122_13 = ($signed(_zz_when_Fp16Ops_l120_13) <= $signed(8'h0));
  assign when_Fp16Ops_l70_13 = ((_zz_when_Fp16Ops_l70_54 && _zz_when_Fp16Ops_l70_53) || (_zz_when_Fp16Ops_l70_52 && _zz_when_Fp16Ops_l70_55));
  assign when_Fp16Ops_l72_13 = (_zz_when_Fp16Ops_l70_54 || _zz_when_Fp16Ops_l70_55);
  assign when_Fp16Ops_l74_13 = (_zz_when_Fp16Ops_l70_52 || _zz_when_Fp16Ops_l70_53);
  assign dequant_fp16_5 = _zz_dequant_fp16_5;
  assign _zz_when_MacArray_l199_12 = accum_int_6[31];
  assign _zz_when_MacArray_l199_13 = (_zz_when_MacArray_l199_12 ? _zz__zz_when_MacArray_l199_13 : accum_int_6);
  assign when_MacArray_l192_6 = ($signed(accum_int_6) == $signed(32'h0));
  always @(*) begin
    if(when_MacArray_l192_6) begin
      _zz_when_Fp16Ops_l68_28 = 16'h0;
    end else begin
      if(when_MacArray_l255_6) begin
        _zz_when_Fp16Ops_l68_28 = {{_zz_when_MacArray_l199_12,5'h1f},10'h0};
      end else begin
        if(when_MacArray_l257_6) begin
          _zz_when_Fp16Ops_l68_28 = {_zz_when_MacArray_l199_12,15'h0};
        end else begin
          _zz_when_Fp16Ops_l68_28 = {{_zz_when_MacArray_l199_12,_zz_when_MacArray_l255_6[4 : 0]},_zz_when_Fp16Ops_l68_29};
        end
      end
    end
  end

  always @(*) begin
    _zz_when_MacArray_l211_6 = 5'h0;
    if(when_MacArray_l199_186) begin
      _zz_when_MacArray_l211_6 = 5'h01;
    end
    if(when_MacArray_l199_187) begin
      _zz_when_MacArray_l211_6 = 5'h02;
    end
    if(when_MacArray_l199_188) begin
      _zz_when_MacArray_l211_6 = 5'h03;
    end
    if(when_MacArray_l199_189) begin
      _zz_when_MacArray_l211_6 = 5'h04;
    end
    if(when_MacArray_l199_190) begin
      _zz_when_MacArray_l211_6 = 5'h05;
    end
    if(when_MacArray_l199_191) begin
      _zz_when_MacArray_l211_6 = 5'h06;
    end
    if(when_MacArray_l199_192) begin
      _zz_when_MacArray_l211_6 = 5'h07;
    end
    if(when_MacArray_l199_193) begin
      _zz_when_MacArray_l211_6 = 5'h08;
    end
    if(when_MacArray_l199_194) begin
      _zz_when_MacArray_l211_6 = 5'h09;
    end
    if(when_MacArray_l199_195) begin
      _zz_when_MacArray_l211_6 = 5'h0a;
    end
    if(when_MacArray_l199_196) begin
      _zz_when_MacArray_l211_6 = 5'h0b;
    end
    if(when_MacArray_l199_197) begin
      _zz_when_MacArray_l211_6 = 5'h0c;
    end
    if(when_MacArray_l199_198) begin
      _zz_when_MacArray_l211_6 = 5'h0d;
    end
    if(when_MacArray_l199_199) begin
      _zz_when_MacArray_l211_6 = 5'h0e;
    end
    if(when_MacArray_l199_200) begin
      _zz_when_MacArray_l211_6 = 5'h0f;
    end
    if(when_MacArray_l199_201) begin
      _zz_when_MacArray_l211_6 = 5'h10;
    end
    if(when_MacArray_l199_202) begin
      _zz_when_MacArray_l211_6 = 5'h11;
    end
    if(when_MacArray_l199_203) begin
      _zz_when_MacArray_l211_6 = 5'h12;
    end
    if(when_MacArray_l199_204) begin
      _zz_when_MacArray_l211_6 = 5'h13;
    end
    if(when_MacArray_l199_205) begin
      _zz_when_MacArray_l211_6 = 5'h14;
    end
    if(when_MacArray_l199_206) begin
      _zz_when_MacArray_l211_6 = 5'h15;
    end
    if(when_MacArray_l199_207) begin
      _zz_when_MacArray_l211_6 = 5'h16;
    end
    if(when_MacArray_l199_208) begin
      _zz_when_MacArray_l211_6 = 5'h17;
    end
    if(when_MacArray_l199_209) begin
      _zz_when_MacArray_l211_6 = 5'h18;
    end
    if(when_MacArray_l199_210) begin
      _zz_when_MacArray_l211_6 = 5'h19;
    end
    if(when_MacArray_l199_211) begin
      _zz_when_MacArray_l211_6 = 5'h1a;
    end
    if(when_MacArray_l199_212) begin
      _zz_when_MacArray_l211_6 = 5'h1b;
    end
    if(when_MacArray_l199_213) begin
      _zz_when_MacArray_l211_6 = 5'h1c;
    end
    if(when_MacArray_l199_214) begin
      _zz_when_MacArray_l211_6 = 5'h1d;
    end
    if(when_MacArray_l199_215) begin
      _zz_when_MacArray_l211_6 = 5'h1e;
    end
    if(when_MacArray_l199_216) begin
      _zz_when_MacArray_l211_6 = 5'h1f;
    end
  end

  assign when_MacArray_l199_186 = _zz_when_MacArray_l199_13[1];
  assign when_MacArray_l199_187 = _zz_when_MacArray_l199_13[2];
  assign when_MacArray_l199_188 = _zz_when_MacArray_l199_13[3];
  assign when_MacArray_l199_189 = _zz_when_MacArray_l199_13[4];
  assign when_MacArray_l199_190 = _zz_when_MacArray_l199_13[5];
  assign when_MacArray_l199_191 = _zz_when_MacArray_l199_13[6];
  assign when_MacArray_l199_192 = _zz_when_MacArray_l199_13[7];
  assign when_MacArray_l199_193 = _zz_when_MacArray_l199_13[8];
  assign when_MacArray_l199_194 = _zz_when_MacArray_l199_13[9];
  assign when_MacArray_l199_195 = _zz_when_MacArray_l199_13[10];
  assign when_MacArray_l199_196 = _zz_when_MacArray_l199_13[11];
  assign when_MacArray_l199_197 = _zz_when_MacArray_l199_13[12];
  assign when_MacArray_l199_198 = _zz_when_MacArray_l199_13[13];
  assign when_MacArray_l199_199 = _zz_when_MacArray_l199_13[14];
  assign when_MacArray_l199_200 = _zz_when_MacArray_l199_13[15];
  assign when_MacArray_l199_201 = _zz_when_MacArray_l199_13[16];
  assign when_MacArray_l199_202 = _zz_when_MacArray_l199_13[17];
  assign when_MacArray_l199_203 = _zz_when_MacArray_l199_13[18];
  assign when_MacArray_l199_204 = _zz_when_MacArray_l199_13[19];
  assign when_MacArray_l199_205 = _zz_when_MacArray_l199_13[20];
  assign when_MacArray_l199_206 = _zz_when_MacArray_l199_13[21];
  assign when_MacArray_l199_207 = _zz_when_MacArray_l199_13[22];
  assign when_MacArray_l199_208 = _zz_when_MacArray_l199_13[23];
  assign when_MacArray_l199_209 = _zz_when_MacArray_l199_13[24];
  assign when_MacArray_l199_210 = _zz_when_MacArray_l199_13[25];
  assign when_MacArray_l199_211 = _zz_when_MacArray_l199_13[26];
  assign when_MacArray_l199_212 = _zz_when_MacArray_l199_13[27];
  assign when_MacArray_l199_213 = _zz_when_MacArray_l199_13[28];
  assign when_MacArray_l199_214 = _zz_when_MacArray_l199_13[29];
  assign when_MacArray_l199_215 = _zz_when_MacArray_l199_13[30];
  assign when_MacArray_l199_216 = _zz_when_MacArray_l199_13[31];
  always @(*) begin
    _zz_when_MacArray_l249_18 = 10'h0;
    if(when_MacArray_l211_6) begin
      _zz_when_MacArray_l249_18 = 10'h0;
    end else begin
      if(when_MacArray_l212_6) begin
        _zz_when_MacArray_l249_18 = {_zz_when_MacArray_l199_13[0],9'h0};
      end else begin
        if(when_MacArray_l213_6) begin
          _zz_when_MacArray_l249_18 = {_zz_when_MacArray_l199_13[1 : 0],8'h0};
        end else begin
          if(when_MacArray_l214_6) begin
            _zz_when_MacArray_l249_18 = {_zz_when_MacArray_l199_13[2 : 0],7'h0};
          end else begin
            if(when_MacArray_l215_6) begin
              _zz_when_MacArray_l249_18 = {_zz_when_MacArray_l199_13[3 : 0],6'h0};
            end else begin
              if(when_MacArray_l216_6) begin
                _zz_when_MacArray_l249_18 = {_zz_when_MacArray_l199_13[4 : 0],5'h0};
              end else begin
                if(when_MacArray_l217_6) begin
                  _zz_when_MacArray_l249_18 = {_zz_when_MacArray_l199_13[5 : 0],4'b0000};
                end else begin
                  if(when_MacArray_l218_6) begin
                    _zz_when_MacArray_l249_18 = {_zz_when_MacArray_l199_13[6 : 0],3'b000};
                  end else begin
                    if(when_MacArray_l219_6) begin
                      _zz_when_MacArray_l249_18 = {_zz_when_MacArray_l199_13[7 : 0],2'b00};
                    end else begin
                      if(when_MacArray_l220_6) begin
                        _zz_when_MacArray_l249_18 = {_zz_when_MacArray_l199_13[8 : 0],1'b0};
                      end else begin
                        if(when_MacArray_l221_6) begin
                          _zz_when_MacArray_l249_18 = _zz_when_MacArray_l199_13[9 : 0];
                        end else begin
                          if(when_MacArray_l222_6) begin
                            _zz_when_MacArray_l249_18 = _zz_when_MacArray_l199_13[10 : 1];
                          end else begin
                            if(when_MacArray_l223_6) begin
                              _zz_when_MacArray_l249_18 = _zz_when_MacArray_l199_13[11 : 2];
                            end else begin
                              if(when_MacArray_l224_6) begin
                                _zz_when_MacArray_l249_18 = _zz_when_MacArray_l199_13[12 : 3];
                              end else begin
                                if(when_MacArray_l225_6) begin
                                  _zz_when_MacArray_l249_18 = _zz_when_MacArray_l199_13[13 : 4];
                                end else begin
                                  if(when_MacArray_l226_6) begin
                                    _zz_when_MacArray_l249_18 = _zz_when_MacArray_l199_13[14 : 5];
                                  end else begin
                                    if(when_MacArray_l227_6) begin
                                      _zz_when_MacArray_l249_18 = _zz_when_MacArray_l199_13[15 : 6];
                                    end else begin
                                      if(when_MacArray_l228_6) begin
                                        _zz_when_MacArray_l249_18 = _zz_when_MacArray_l199_13[16 : 7];
                                      end else begin
                                        if(when_MacArray_l229_6) begin
                                          _zz_when_MacArray_l249_18 = _zz_when_MacArray_l199_13[17 : 8];
                                        end else begin
                                          if(when_MacArray_l230_6) begin
                                            _zz_when_MacArray_l249_18 = _zz_when_MacArray_l199_13[18 : 9];
                                          end else begin
                                            if(when_MacArray_l231_6) begin
                                              _zz_when_MacArray_l249_18 = _zz_when_MacArray_l199_13[19 : 10];
                                            end else begin
                                              if(when_MacArray_l232_6) begin
                                                _zz_when_MacArray_l249_18 = _zz_when_MacArray_l199_13[20 : 11];
                                              end else begin
                                                if(when_MacArray_l233_6) begin
                                                  _zz_when_MacArray_l249_18 = _zz_when_MacArray_l199_13[21 : 12];
                                                end else begin
                                                  if(when_MacArray_l234_6) begin
                                                    _zz_when_MacArray_l249_18 = _zz_when_MacArray_l199_13[22 : 13];
                                                  end else begin
                                                    if(when_MacArray_l235_6) begin
                                                      _zz_when_MacArray_l249_18 = _zz_when_MacArray_l199_13[23 : 14];
                                                    end else begin
                                                      if(when_MacArray_l236_6) begin
                                                        _zz_when_MacArray_l249_18 = _zz_when_MacArray_l199_13[24 : 15];
                                                      end else begin
                                                        if(when_MacArray_l237_6) begin
                                                          _zz_when_MacArray_l249_18 = _zz_when_MacArray_l199_13[25 : 16];
                                                        end else begin
                                                          if(when_MacArray_l238_6) begin
                                                            _zz_when_MacArray_l249_18 = _zz_when_MacArray_l199_13[26 : 17];
                                                          end else begin
                                                            if(when_MacArray_l239_6) begin
                                                              _zz_when_MacArray_l249_18 = _zz_when_MacArray_l199_13[27 : 18];
                                                            end else begin
                                                              if(when_MacArray_l240_6) begin
                                                                _zz_when_MacArray_l249_18 = _zz_when_MacArray_l199_13[28 : 19];
                                                              end else begin
                                                                if(when_MacArray_l241_6) begin
                                                                  _zz_when_MacArray_l249_18 = _zz_when_MacArray_l199_13[29 : 20];
                                                                end else begin
                                                                  _zz_when_MacArray_l249_18 = _zz_when_MacArray_l199_13[30 : 21];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  always @(*) begin
    _zz_when_MacArray_l249_19 = 1'b0;
    if(when_MacArray_l211_6) begin
      _zz_when_MacArray_l249_19 = 1'b0;
    end else begin
      if(when_MacArray_l212_6) begin
        _zz_when_MacArray_l249_19 = 1'b0;
      end else begin
        if(when_MacArray_l213_6) begin
          _zz_when_MacArray_l249_19 = 1'b0;
        end else begin
          if(when_MacArray_l214_6) begin
            _zz_when_MacArray_l249_19 = 1'b0;
          end else begin
            if(when_MacArray_l215_6) begin
              _zz_when_MacArray_l249_19 = 1'b0;
            end else begin
              if(when_MacArray_l216_6) begin
                _zz_when_MacArray_l249_19 = 1'b0;
              end else begin
                if(when_MacArray_l217_6) begin
                  _zz_when_MacArray_l249_19 = 1'b0;
                end else begin
                  if(when_MacArray_l218_6) begin
                    _zz_when_MacArray_l249_19 = 1'b0;
                  end else begin
                    if(when_MacArray_l219_6) begin
                      _zz_when_MacArray_l249_19 = 1'b0;
                    end else begin
                      if(when_MacArray_l220_6) begin
                        _zz_when_MacArray_l249_19 = 1'b0;
                      end else begin
                        if(when_MacArray_l221_6) begin
                          _zz_when_MacArray_l249_19 = 1'b0;
                        end else begin
                          if(when_MacArray_l222_6) begin
                            _zz_when_MacArray_l249_19 = _zz_when_MacArray_l199_13[0];
                          end else begin
                            if(when_MacArray_l223_6) begin
                              _zz_when_MacArray_l249_19 = _zz_when_MacArray_l199_13[1];
                            end else begin
                              if(when_MacArray_l224_6) begin
                                _zz_when_MacArray_l249_19 = _zz_when_MacArray_l199_13[2];
                              end else begin
                                if(when_MacArray_l225_6) begin
                                  _zz_when_MacArray_l249_19 = _zz_when_MacArray_l199_13[3];
                                end else begin
                                  if(when_MacArray_l226_6) begin
                                    _zz_when_MacArray_l249_19 = _zz_when_MacArray_l199_13[4];
                                  end else begin
                                    if(when_MacArray_l227_6) begin
                                      _zz_when_MacArray_l249_19 = _zz_when_MacArray_l199_13[5];
                                    end else begin
                                      if(when_MacArray_l228_6) begin
                                        _zz_when_MacArray_l249_19 = _zz_when_MacArray_l199_13[6];
                                      end else begin
                                        if(when_MacArray_l229_6) begin
                                          _zz_when_MacArray_l249_19 = _zz_when_MacArray_l199_13[7];
                                        end else begin
                                          if(when_MacArray_l230_6) begin
                                            _zz_when_MacArray_l249_19 = _zz_when_MacArray_l199_13[8];
                                          end else begin
                                            if(when_MacArray_l231_6) begin
                                              _zz_when_MacArray_l249_19 = _zz_when_MacArray_l199_13[9];
                                            end else begin
                                              if(when_MacArray_l232_6) begin
                                                _zz_when_MacArray_l249_19 = _zz_when_MacArray_l199_13[10];
                                              end else begin
                                                if(when_MacArray_l233_6) begin
                                                  _zz_when_MacArray_l249_19 = _zz_when_MacArray_l199_13[11];
                                                end else begin
                                                  if(when_MacArray_l234_6) begin
                                                    _zz_when_MacArray_l249_19 = _zz_when_MacArray_l199_13[12];
                                                  end else begin
                                                    if(when_MacArray_l235_6) begin
                                                      _zz_when_MacArray_l249_19 = _zz_when_MacArray_l199_13[13];
                                                    end else begin
                                                      if(when_MacArray_l236_6) begin
                                                        _zz_when_MacArray_l249_19 = _zz_when_MacArray_l199_13[14];
                                                      end else begin
                                                        if(when_MacArray_l237_6) begin
                                                          _zz_when_MacArray_l249_19 = _zz_when_MacArray_l199_13[15];
                                                        end else begin
                                                          if(when_MacArray_l238_6) begin
                                                            _zz_when_MacArray_l249_19 = _zz_when_MacArray_l199_13[16];
                                                          end else begin
                                                            if(when_MacArray_l239_6) begin
                                                              _zz_when_MacArray_l249_19 = _zz_when_MacArray_l199_13[17];
                                                            end else begin
                                                              if(when_MacArray_l240_6) begin
                                                                _zz_when_MacArray_l249_19 = _zz_when_MacArray_l199_13[18];
                                                              end else begin
                                                                if(when_MacArray_l241_6) begin
                                                                  _zz_when_MacArray_l249_19 = _zz_when_MacArray_l199_13[19];
                                                                end else begin
                                                                  _zz_when_MacArray_l249_19 = _zz_when_MacArray_l199_13[20];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_MacArray_l211_6 = (_zz_when_MacArray_l211_6 == 5'h0);
  assign when_MacArray_l212_6 = (_zz_when_MacArray_l211_6 == 5'h01);
  assign when_MacArray_l213_6 = (_zz_when_MacArray_l211_6 == 5'h02);
  assign when_MacArray_l214_6 = (_zz_when_MacArray_l211_6 == 5'h03);
  assign when_MacArray_l215_6 = (_zz_when_MacArray_l211_6 == 5'h04);
  assign when_MacArray_l216_6 = (_zz_when_MacArray_l211_6 == 5'h05);
  assign when_MacArray_l217_6 = (_zz_when_MacArray_l211_6 == 5'h06);
  assign when_MacArray_l218_6 = (_zz_when_MacArray_l211_6 == 5'h07);
  assign when_MacArray_l219_6 = (_zz_when_MacArray_l211_6 == 5'h08);
  assign when_MacArray_l220_6 = (_zz_when_MacArray_l211_6 == 5'h09);
  assign when_MacArray_l221_6 = (_zz_when_MacArray_l211_6 == 5'h0a);
  assign when_MacArray_l222_6 = (_zz_when_MacArray_l211_6 == 5'h0b);
  assign when_MacArray_l223_6 = (_zz_when_MacArray_l211_6 == 5'h0c);
  assign when_MacArray_l224_6 = (_zz_when_MacArray_l211_6 == 5'h0d);
  assign when_MacArray_l225_6 = (_zz_when_MacArray_l211_6 == 5'h0e);
  assign when_MacArray_l226_6 = (_zz_when_MacArray_l211_6 == 5'h0f);
  assign when_MacArray_l227_6 = (_zz_when_MacArray_l211_6 == 5'h10);
  assign when_MacArray_l228_6 = (_zz_when_MacArray_l211_6 == 5'h11);
  assign when_MacArray_l229_6 = (_zz_when_MacArray_l211_6 == 5'h12);
  assign when_MacArray_l230_6 = (_zz_when_MacArray_l211_6 == 5'h13);
  assign when_MacArray_l231_6 = (_zz_when_MacArray_l211_6 == 5'h14);
  assign when_MacArray_l232_6 = (_zz_when_MacArray_l211_6 == 5'h15);
  assign when_MacArray_l233_6 = (_zz_when_MacArray_l211_6 == 5'h16);
  assign when_MacArray_l234_6 = (_zz_when_MacArray_l211_6 == 5'h17);
  assign when_MacArray_l235_6 = (_zz_when_MacArray_l211_6 == 5'h18);
  assign when_MacArray_l236_6 = (_zz_when_MacArray_l211_6 == 5'h19);
  assign when_MacArray_l237_6 = (_zz_when_MacArray_l211_6 == 5'h1a);
  assign when_MacArray_l238_6 = (_zz_when_MacArray_l211_6 == 5'h1b);
  assign when_MacArray_l239_6 = (_zz_when_MacArray_l211_6 == 5'h1c);
  assign when_MacArray_l240_6 = (_zz_when_MacArray_l211_6 == 5'h1d);
  assign when_MacArray_l241_6 = (_zz_when_MacArray_l211_6 == 5'h1e);
  assign _zz_when_MacArray_l249_20 = (_zz__zz_when_MacArray_l249_20 + _zz__zz_when_MacArray_l249_20_1);
  assign when_MacArray_l249_6 = _zz_when_MacArray_l249_20[10];
  assign _zz_when_MacArray_l255_6 = (_zz__zz_when_MacArray_l255_6 + _zz__zz_when_MacArray_l255_6_2);
  always @(*) begin
    if(when_MacArray_l249_6) begin
      _zz_when_Fp16Ops_l68_29 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l68_29 = _zz_when_MacArray_l249_20[9 : 0];
    end
  end

  assign when_MacArray_l255_6 = (7'h1f <= _zz_when_MacArray_l255_6);
  assign when_MacArray_l257_6 = (_zz_when_MacArray_l255_6 == 7'h0);
  assign _zz_dequant_fp16_6_1 = (_zz_when_Fp16Ops_l68_28[15] ^ scale_regs_6[15]);
  assign _zz_when_Fp16Ops_l70_56 = (_zz_when_Fp16Ops_l68_28[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_57 = (scale_regs_6[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_58 = ((_zz_when_Fp16Ops_l68_28[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_28[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_59 = ((scale_regs_6[14 : 10] == 5'h1f) && (scale_regs_6[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_14 = (((_zz_when_Fp16Ops_l68_28[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_28[9 : 0] != 10'h0)) || ((scale_regs_6[14 : 10] == 5'h1f) && (scale_regs_6[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_14) begin
      _zz_dequant_fp16_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_14) begin
        _zz_dequant_fp16_6 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_14) begin
          _zz_dequant_fp16_6 = {{_zz_dequant_fp16_6_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_14) begin
            _zz_dequant_fp16_6 = {_zz_dequant_fp16_6_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_14) begin
              _zz_dequant_fp16_6 = {{_zz_dequant_fp16_6_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_14) begin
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

  assign _zz_when_Fp16Ops_l100_14 = ({1'b1,_zz_when_Fp16Ops_l68_28[9 : 0]} * {1'b1,scale_regs_6[9 : 0]});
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
      _zz_dequant_fp16_6_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_6_2 = _zz_when_Fp16Ops_l113_44[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_14 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_14));
  assign when_Fp16Ops_l122_14 = ($signed(_zz_when_Fp16Ops_l120_14) <= $signed(8'h0));
  assign when_Fp16Ops_l70_14 = ((_zz_when_Fp16Ops_l70_58 && _zz_when_Fp16Ops_l70_57) || (_zz_when_Fp16Ops_l70_56 && _zz_when_Fp16Ops_l70_59));
  assign when_Fp16Ops_l72_14 = (_zz_when_Fp16Ops_l70_58 || _zz_when_Fp16Ops_l70_59);
  assign when_Fp16Ops_l74_14 = (_zz_when_Fp16Ops_l70_56 || _zz_when_Fp16Ops_l70_57);
  assign dequant_fp16_6 = _zz_dequant_fp16_6;
  assign _zz_when_MacArray_l199_14 = accum_int_7[31];
  assign _zz_when_MacArray_l199_15 = (_zz_when_MacArray_l199_14 ? _zz__zz_when_MacArray_l199_15 : accum_int_7);
  assign when_MacArray_l192_7 = ($signed(accum_int_7) == $signed(32'h0));
  always @(*) begin
    if(when_MacArray_l192_7) begin
      _zz_when_Fp16Ops_l68_30 = 16'h0;
    end else begin
      if(when_MacArray_l255_7) begin
        _zz_when_Fp16Ops_l68_30 = {{_zz_when_MacArray_l199_14,5'h1f},10'h0};
      end else begin
        if(when_MacArray_l257_7) begin
          _zz_when_Fp16Ops_l68_30 = {_zz_when_MacArray_l199_14,15'h0};
        end else begin
          _zz_when_Fp16Ops_l68_30 = {{_zz_when_MacArray_l199_14,_zz_when_MacArray_l255_7[4 : 0]},_zz_when_Fp16Ops_l68_31};
        end
      end
    end
  end

  always @(*) begin
    _zz_when_MacArray_l211_7 = 5'h0;
    if(when_MacArray_l199_217) begin
      _zz_when_MacArray_l211_7 = 5'h01;
    end
    if(when_MacArray_l199_218) begin
      _zz_when_MacArray_l211_7 = 5'h02;
    end
    if(when_MacArray_l199_219) begin
      _zz_when_MacArray_l211_7 = 5'h03;
    end
    if(when_MacArray_l199_220) begin
      _zz_when_MacArray_l211_7 = 5'h04;
    end
    if(when_MacArray_l199_221) begin
      _zz_when_MacArray_l211_7 = 5'h05;
    end
    if(when_MacArray_l199_222) begin
      _zz_when_MacArray_l211_7 = 5'h06;
    end
    if(when_MacArray_l199_223) begin
      _zz_when_MacArray_l211_7 = 5'h07;
    end
    if(when_MacArray_l199_224) begin
      _zz_when_MacArray_l211_7 = 5'h08;
    end
    if(when_MacArray_l199_225) begin
      _zz_when_MacArray_l211_7 = 5'h09;
    end
    if(when_MacArray_l199_226) begin
      _zz_when_MacArray_l211_7 = 5'h0a;
    end
    if(when_MacArray_l199_227) begin
      _zz_when_MacArray_l211_7 = 5'h0b;
    end
    if(when_MacArray_l199_228) begin
      _zz_when_MacArray_l211_7 = 5'h0c;
    end
    if(when_MacArray_l199_229) begin
      _zz_when_MacArray_l211_7 = 5'h0d;
    end
    if(when_MacArray_l199_230) begin
      _zz_when_MacArray_l211_7 = 5'h0e;
    end
    if(when_MacArray_l199_231) begin
      _zz_when_MacArray_l211_7 = 5'h0f;
    end
    if(when_MacArray_l199_232) begin
      _zz_when_MacArray_l211_7 = 5'h10;
    end
    if(when_MacArray_l199_233) begin
      _zz_when_MacArray_l211_7 = 5'h11;
    end
    if(when_MacArray_l199_234) begin
      _zz_when_MacArray_l211_7 = 5'h12;
    end
    if(when_MacArray_l199_235) begin
      _zz_when_MacArray_l211_7 = 5'h13;
    end
    if(when_MacArray_l199_236) begin
      _zz_when_MacArray_l211_7 = 5'h14;
    end
    if(when_MacArray_l199_237) begin
      _zz_when_MacArray_l211_7 = 5'h15;
    end
    if(when_MacArray_l199_238) begin
      _zz_when_MacArray_l211_7 = 5'h16;
    end
    if(when_MacArray_l199_239) begin
      _zz_when_MacArray_l211_7 = 5'h17;
    end
    if(when_MacArray_l199_240) begin
      _zz_when_MacArray_l211_7 = 5'h18;
    end
    if(when_MacArray_l199_241) begin
      _zz_when_MacArray_l211_7 = 5'h19;
    end
    if(when_MacArray_l199_242) begin
      _zz_when_MacArray_l211_7 = 5'h1a;
    end
    if(when_MacArray_l199_243) begin
      _zz_when_MacArray_l211_7 = 5'h1b;
    end
    if(when_MacArray_l199_244) begin
      _zz_when_MacArray_l211_7 = 5'h1c;
    end
    if(when_MacArray_l199_245) begin
      _zz_when_MacArray_l211_7 = 5'h1d;
    end
    if(when_MacArray_l199_246) begin
      _zz_when_MacArray_l211_7 = 5'h1e;
    end
    if(when_MacArray_l199_247) begin
      _zz_when_MacArray_l211_7 = 5'h1f;
    end
  end

  assign when_MacArray_l199_217 = _zz_when_MacArray_l199_15[1];
  assign when_MacArray_l199_218 = _zz_when_MacArray_l199_15[2];
  assign when_MacArray_l199_219 = _zz_when_MacArray_l199_15[3];
  assign when_MacArray_l199_220 = _zz_when_MacArray_l199_15[4];
  assign when_MacArray_l199_221 = _zz_when_MacArray_l199_15[5];
  assign when_MacArray_l199_222 = _zz_when_MacArray_l199_15[6];
  assign when_MacArray_l199_223 = _zz_when_MacArray_l199_15[7];
  assign when_MacArray_l199_224 = _zz_when_MacArray_l199_15[8];
  assign when_MacArray_l199_225 = _zz_when_MacArray_l199_15[9];
  assign when_MacArray_l199_226 = _zz_when_MacArray_l199_15[10];
  assign when_MacArray_l199_227 = _zz_when_MacArray_l199_15[11];
  assign when_MacArray_l199_228 = _zz_when_MacArray_l199_15[12];
  assign when_MacArray_l199_229 = _zz_when_MacArray_l199_15[13];
  assign when_MacArray_l199_230 = _zz_when_MacArray_l199_15[14];
  assign when_MacArray_l199_231 = _zz_when_MacArray_l199_15[15];
  assign when_MacArray_l199_232 = _zz_when_MacArray_l199_15[16];
  assign when_MacArray_l199_233 = _zz_when_MacArray_l199_15[17];
  assign when_MacArray_l199_234 = _zz_when_MacArray_l199_15[18];
  assign when_MacArray_l199_235 = _zz_when_MacArray_l199_15[19];
  assign when_MacArray_l199_236 = _zz_when_MacArray_l199_15[20];
  assign when_MacArray_l199_237 = _zz_when_MacArray_l199_15[21];
  assign when_MacArray_l199_238 = _zz_when_MacArray_l199_15[22];
  assign when_MacArray_l199_239 = _zz_when_MacArray_l199_15[23];
  assign when_MacArray_l199_240 = _zz_when_MacArray_l199_15[24];
  assign when_MacArray_l199_241 = _zz_when_MacArray_l199_15[25];
  assign when_MacArray_l199_242 = _zz_when_MacArray_l199_15[26];
  assign when_MacArray_l199_243 = _zz_when_MacArray_l199_15[27];
  assign when_MacArray_l199_244 = _zz_when_MacArray_l199_15[28];
  assign when_MacArray_l199_245 = _zz_when_MacArray_l199_15[29];
  assign when_MacArray_l199_246 = _zz_when_MacArray_l199_15[30];
  assign when_MacArray_l199_247 = _zz_when_MacArray_l199_15[31];
  always @(*) begin
    _zz_when_MacArray_l249_21 = 10'h0;
    if(when_MacArray_l211_7) begin
      _zz_when_MacArray_l249_21 = 10'h0;
    end else begin
      if(when_MacArray_l212_7) begin
        _zz_when_MacArray_l249_21 = {_zz_when_MacArray_l199_15[0],9'h0};
      end else begin
        if(when_MacArray_l213_7) begin
          _zz_when_MacArray_l249_21 = {_zz_when_MacArray_l199_15[1 : 0],8'h0};
        end else begin
          if(when_MacArray_l214_7) begin
            _zz_when_MacArray_l249_21 = {_zz_when_MacArray_l199_15[2 : 0],7'h0};
          end else begin
            if(when_MacArray_l215_7) begin
              _zz_when_MacArray_l249_21 = {_zz_when_MacArray_l199_15[3 : 0],6'h0};
            end else begin
              if(when_MacArray_l216_7) begin
                _zz_when_MacArray_l249_21 = {_zz_when_MacArray_l199_15[4 : 0],5'h0};
              end else begin
                if(when_MacArray_l217_7) begin
                  _zz_when_MacArray_l249_21 = {_zz_when_MacArray_l199_15[5 : 0],4'b0000};
                end else begin
                  if(when_MacArray_l218_7) begin
                    _zz_when_MacArray_l249_21 = {_zz_when_MacArray_l199_15[6 : 0],3'b000};
                  end else begin
                    if(when_MacArray_l219_7) begin
                      _zz_when_MacArray_l249_21 = {_zz_when_MacArray_l199_15[7 : 0],2'b00};
                    end else begin
                      if(when_MacArray_l220_7) begin
                        _zz_when_MacArray_l249_21 = {_zz_when_MacArray_l199_15[8 : 0],1'b0};
                      end else begin
                        if(when_MacArray_l221_7) begin
                          _zz_when_MacArray_l249_21 = _zz_when_MacArray_l199_15[9 : 0];
                        end else begin
                          if(when_MacArray_l222_7) begin
                            _zz_when_MacArray_l249_21 = _zz_when_MacArray_l199_15[10 : 1];
                          end else begin
                            if(when_MacArray_l223_7) begin
                              _zz_when_MacArray_l249_21 = _zz_when_MacArray_l199_15[11 : 2];
                            end else begin
                              if(when_MacArray_l224_7) begin
                                _zz_when_MacArray_l249_21 = _zz_when_MacArray_l199_15[12 : 3];
                              end else begin
                                if(when_MacArray_l225_7) begin
                                  _zz_when_MacArray_l249_21 = _zz_when_MacArray_l199_15[13 : 4];
                                end else begin
                                  if(when_MacArray_l226_7) begin
                                    _zz_when_MacArray_l249_21 = _zz_when_MacArray_l199_15[14 : 5];
                                  end else begin
                                    if(when_MacArray_l227_7) begin
                                      _zz_when_MacArray_l249_21 = _zz_when_MacArray_l199_15[15 : 6];
                                    end else begin
                                      if(when_MacArray_l228_7) begin
                                        _zz_when_MacArray_l249_21 = _zz_when_MacArray_l199_15[16 : 7];
                                      end else begin
                                        if(when_MacArray_l229_7) begin
                                          _zz_when_MacArray_l249_21 = _zz_when_MacArray_l199_15[17 : 8];
                                        end else begin
                                          if(when_MacArray_l230_7) begin
                                            _zz_when_MacArray_l249_21 = _zz_when_MacArray_l199_15[18 : 9];
                                          end else begin
                                            if(when_MacArray_l231_7) begin
                                              _zz_when_MacArray_l249_21 = _zz_when_MacArray_l199_15[19 : 10];
                                            end else begin
                                              if(when_MacArray_l232_7) begin
                                                _zz_when_MacArray_l249_21 = _zz_when_MacArray_l199_15[20 : 11];
                                              end else begin
                                                if(when_MacArray_l233_7) begin
                                                  _zz_when_MacArray_l249_21 = _zz_when_MacArray_l199_15[21 : 12];
                                                end else begin
                                                  if(when_MacArray_l234_7) begin
                                                    _zz_when_MacArray_l249_21 = _zz_when_MacArray_l199_15[22 : 13];
                                                  end else begin
                                                    if(when_MacArray_l235_7) begin
                                                      _zz_when_MacArray_l249_21 = _zz_when_MacArray_l199_15[23 : 14];
                                                    end else begin
                                                      if(when_MacArray_l236_7) begin
                                                        _zz_when_MacArray_l249_21 = _zz_when_MacArray_l199_15[24 : 15];
                                                      end else begin
                                                        if(when_MacArray_l237_7) begin
                                                          _zz_when_MacArray_l249_21 = _zz_when_MacArray_l199_15[25 : 16];
                                                        end else begin
                                                          if(when_MacArray_l238_7) begin
                                                            _zz_when_MacArray_l249_21 = _zz_when_MacArray_l199_15[26 : 17];
                                                          end else begin
                                                            if(when_MacArray_l239_7) begin
                                                              _zz_when_MacArray_l249_21 = _zz_when_MacArray_l199_15[27 : 18];
                                                            end else begin
                                                              if(when_MacArray_l240_7) begin
                                                                _zz_when_MacArray_l249_21 = _zz_when_MacArray_l199_15[28 : 19];
                                                              end else begin
                                                                if(when_MacArray_l241_7) begin
                                                                  _zz_when_MacArray_l249_21 = _zz_when_MacArray_l199_15[29 : 20];
                                                                end else begin
                                                                  _zz_when_MacArray_l249_21 = _zz_when_MacArray_l199_15[30 : 21];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  always @(*) begin
    _zz_when_MacArray_l249_22 = 1'b0;
    if(when_MacArray_l211_7) begin
      _zz_when_MacArray_l249_22 = 1'b0;
    end else begin
      if(when_MacArray_l212_7) begin
        _zz_when_MacArray_l249_22 = 1'b0;
      end else begin
        if(when_MacArray_l213_7) begin
          _zz_when_MacArray_l249_22 = 1'b0;
        end else begin
          if(when_MacArray_l214_7) begin
            _zz_when_MacArray_l249_22 = 1'b0;
          end else begin
            if(when_MacArray_l215_7) begin
              _zz_when_MacArray_l249_22 = 1'b0;
            end else begin
              if(when_MacArray_l216_7) begin
                _zz_when_MacArray_l249_22 = 1'b0;
              end else begin
                if(when_MacArray_l217_7) begin
                  _zz_when_MacArray_l249_22 = 1'b0;
                end else begin
                  if(when_MacArray_l218_7) begin
                    _zz_when_MacArray_l249_22 = 1'b0;
                  end else begin
                    if(when_MacArray_l219_7) begin
                      _zz_when_MacArray_l249_22 = 1'b0;
                    end else begin
                      if(when_MacArray_l220_7) begin
                        _zz_when_MacArray_l249_22 = 1'b0;
                      end else begin
                        if(when_MacArray_l221_7) begin
                          _zz_when_MacArray_l249_22 = 1'b0;
                        end else begin
                          if(when_MacArray_l222_7) begin
                            _zz_when_MacArray_l249_22 = _zz_when_MacArray_l199_15[0];
                          end else begin
                            if(when_MacArray_l223_7) begin
                              _zz_when_MacArray_l249_22 = _zz_when_MacArray_l199_15[1];
                            end else begin
                              if(when_MacArray_l224_7) begin
                                _zz_when_MacArray_l249_22 = _zz_when_MacArray_l199_15[2];
                              end else begin
                                if(when_MacArray_l225_7) begin
                                  _zz_when_MacArray_l249_22 = _zz_when_MacArray_l199_15[3];
                                end else begin
                                  if(when_MacArray_l226_7) begin
                                    _zz_when_MacArray_l249_22 = _zz_when_MacArray_l199_15[4];
                                  end else begin
                                    if(when_MacArray_l227_7) begin
                                      _zz_when_MacArray_l249_22 = _zz_when_MacArray_l199_15[5];
                                    end else begin
                                      if(when_MacArray_l228_7) begin
                                        _zz_when_MacArray_l249_22 = _zz_when_MacArray_l199_15[6];
                                      end else begin
                                        if(when_MacArray_l229_7) begin
                                          _zz_when_MacArray_l249_22 = _zz_when_MacArray_l199_15[7];
                                        end else begin
                                          if(when_MacArray_l230_7) begin
                                            _zz_when_MacArray_l249_22 = _zz_when_MacArray_l199_15[8];
                                          end else begin
                                            if(when_MacArray_l231_7) begin
                                              _zz_when_MacArray_l249_22 = _zz_when_MacArray_l199_15[9];
                                            end else begin
                                              if(when_MacArray_l232_7) begin
                                                _zz_when_MacArray_l249_22 = _zz_when_MacArray_l199_15[10];
                                              end else begin
                                                if(when_MacArray_l233_7) begin
                                                  _zz_when_MacArray_l249_22 = _zz_when_MacArray_l199_15[11];
                                                end else begin
                                                  if(when_MacArray_l234_7) begin
                                                    _zz_when_MacArray_l249_22 = _zz_when_MacArray_l199_15[12];
                                                  end else begin
                                                    if(when_MacArray_l235_7) begin
                                                      _zz_when_MacArray_l249_22 = _zz_when_MacArray_l199_15[13];
                                                    end else begin
                                                      if(when_MacArray_l236_7) begin
                                                        _zz_when_MacArray_l249_22 = _zz_when_MacArray_l199_15[14];
                                                      end else begin
                                                        if(when_MacArray_l237_7) begin
                                                          _zz_when_MacArray_l249_22 = _zz_when_MacArray_l199_15[15];
                                                        end else begin
                                                          if(when_MacArray_l238_7) begin
                                                            _zz_when_MacArray_l249_22 = _zz_when_MacArray_l199_15[16];
                                                          end else begin
                                                            if(when_MacArray_l239_7) begin
                                                              _zz_when_MacArray_l249_22 = _zz_when_MacArray_l199_15[17];
                                                            end else begin
                                                              if(when_MacArray_l240_7) begin
                                                                _zz_when_MacArray_l249_22 = _zz_when_MacArray_l199_15[18];
                                                              end else begin
                                                                if(when_MacArray_l241_7) begin
                                                                  _zz_when_MacArray_l249_22 = _zz_when_MacArray_l199_15[19];
                                                                end else begin
                                                                  _zz_when_MacArray_l249_22 = _zz_when_MacArray_l199_15[20];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_MacArray_l211_7 = (_zz_when_MacArray_l211_7 == 5'h0);
  assign when_MacArray_l212_7 = (_zz_when_MacArray_l211_7 == 5'h01);
  assign when_MacArray_l213_7 = (_zz_when_MacArray_l211_7 == 5'h02);
  assign when_MacArray_l214_7 = (_zz_when_MacArray_l211_7 == 5'h03);
  assign when_MacArray_l215_7 = (_zz_when_MacArray_l211_7 == 5'h04);
  assign when_MacArray_l216_7 = (_zz_when_MacArray_l211_7 == 5'h05);
  assign when_MacArray_l217_7 = (_zz_when_MacArray_l211_7 == 5'h06);
  assign when_MacArray_l218_7 = (_zz_when_MacArray_l211_7 == 5'h07);
  assign when_MacArray_l219_7 = (_zz_when_MacArray_l211_7 == 5'h08);
  assign when_MacArray_l220_7 = (_zz_when_MacArray_l211_7 == 5'h09);
  assign when_MacArray_l221_7 = (_zz_when_MacArray_l211_7 == 5'h0a);
  assign when_MacArray_l222_7 = (_zz_when_MacArray_l211_7 == 5'h0b);
  assign when_MacArray_l223_7 = (_zz_when_MacArray_l211_7 == 5'h0c);
  assign when_MacArray_l224_7 = (_zz_when_MacArray_l211_7 == 5'h0d);
  assign when_MacArray_l225_7 = (_zz_when_MacArray_l211_7 == 5'h0e);
  assign when_MacArray_l226_7 = (_zz_when_MacArray_l211_7 == 5'h0f);
  assign when_MacArray_l227_7 = (_zz_when_MacArray_l211_7 == 5'h10);
  assign when_MacArray_l228_7 = (_zz_when_MacArray_l211_7 == 5'h11);
  assign when_MacArray_l229_7 = (_zz_when_MacArray_l211_7 == 5'h12);
  assign when_MacArray_l230_7 = (_zz_when_MacArray_l211_7 == 5'h13);
  assign when_MacArray_l231_7 = (_zz_when_MacArray_l211_7 == 5'h14);
  assign when_MacArray_l232_7 = (_zz_when_MacArray_l211_7 == 5'h15);
  assign when_MacArray_l233_7 = (_zz_when_MacArray_l211_7 == 5'h16);
  assign when_MacArray_l234_7 = (_zz_when_MacArray_l211_7 == 5'h17);
  assign when_MacArray_l235_7 = (_zz_when_MacArray_l211_7 == 5'h18);
  assign when_MacArray_l236_7 = (_zz_when_MacArray_l211_7 == 5'h19);
  assign when_MacArray_l237_7 = (_zz_when_MacArray_l211_7 == 5'h1a);
  assign when_MacArray_l238_7 = (_zz_when_MacArray_l211_7 == 5'h1b);
  assign when_MacArray_l239_7 = (_zz_when_MacArray_l211_7 == 5'h1c);
  assign when_MacArray_l240_7 = (_zz_when_MacArray_l211_7 == 5'h1d);
  assign when_MacArray_l241_7 = (_zz_when_MacArray_l211_7 == 5'h1e);
  assign _zz_when_MacArray_l249_23 = (_zz__zz_when_MacArray_l249_23 + _zz__zz_when_MacArray_l249_23_1);
  assign when_MacArray_l249_7 = _zz_when_MacArray_l249_23[10];
  assign _zz_when_MacArray_l255_7 = (_zz__zz_when_MacArray_l255_7 + _zz__zz_when_MacArray_l255_7_2);
  always @(*) begin
    if(when_MacArray_l249_7) begin
      _zz_when_Fp16Ops_l68_31 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l68_31 = _zz_when_MacArray_l249_23[9 : 0];
    end
  end

  assign when_MacArray_l255_7 = (7'h1f <= _zz_when_MacArray_l255_7);
  assign when_MacArray_l257_7 = (_zz_when_MacArray_l255_7 == 7'h0);
  assign _zz_dequant_fp16_7_1 = (_zz_when_Fp16Ops_l68_30[15] ^ scale_regs_7[15]);
  assign _zz_when_Fp16Ops_l70_60 = (_zz_when_Fp16Ops_l68_30[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_61 = (scale_regs_7[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_62 = ((_zz_when_Fp16Ops_l68_30[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_30[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_63 = ((scale_regs_7[14 : 10] == 5'h1f) && (scale_regs_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_15 = (((_zz_when_Fp16Ops_l68_30[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l68_30[9 : 0] != 10'h0)) || ((scale_regs_7[14 : 10] == 5'h1f) && (scale_regs_7[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_15) begin
      _zz_dequant_fp16_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_15) begin
        _zz_dequant_fp16_7 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_15) begin
          _zz_dequant_fp16_7 = {{_zz_dequant_fp16_7_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_15) begin
            _zz_dequant_fp16_7 = {_zz_dequant_fp16_7_1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_15) begin
              _zz_dequant_fp16_7 = {{_zz_dequant_fp16_7_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_15) begin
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

  assign _zz_when_Fp16Ops_l100_15 = ({1'b1,_zz_when_Fp16Ops_l68_30[9 : 0]} * {1'b1,scale_regs_7[9 : 0]});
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
      _zz_dequant_fp16_7_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_7_2 = _zz_when_Fp16Ops_l113_47[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_15 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l120_15));
  assign when_Fp16Ops_l122_15 = ($signed(_zz_when_Fp16Ops_l120_15) <= $signed(8'h0));
  assign when_Fp16Ops_l70_15 = ((_zz_when_Fp16Ops_l70_62 && _zz_when_Fp16Ops_l70_61) || (_zz_when_Fp16Ops_l70_60 && _zz_when_Fp16Ops_l70_63));
  assign when_Fp16Ops_l72_15 = (_zz_when_Fp16Ops_l70_62 || _zz_when_Fp16Ops_l70_63);
  assign when_Fp16Ops_l74_15 = (_zz_when_Fp16Ops_l70_60 || _zz_when_Fp16Ops_l70_61);
  assign dequant_fp16_7 = _zz_dequant_fp16_7;
  assign when_MacArray_l299 = (! io_accum);
  assign when_MacArray_l313 = (lat_mode == MODE_FP16);
  assign when_MacArray_l316 = (fp_row_idx == 3'b000);
  assign _zz_when_Fp16Ops_l163_14 = accum_fp_0[15];
  assign _zz_when_Fp16Ops_l163_15 = fp_dot_result[15];
  assign _zz_when_Fp16Ops_l203_27 = accum_fp_0[14 : 10];
  assign _zz_when_Fp16Ops_l203_28 = fp_dot_result[14 : 10];
  assign when_Fp16Ops_l174_7 = (accum_fp_0[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_7 = (fp_dot_result[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_7 = ((accum_fp_0[14 : 10] == 5'h1f) && (accum_fp_0[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_7 = ((fp_dot_result[14 : 10] == 5'h1f) && (fp_dot_result[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_7 = (((accum_fp_0[14 : 10] == 5'h1f) && (accum_fp_0[9 : 0] != 10'h0)) || ((fp_dot_result[14 : 10] == 5'h1f) && (fp_dot_result[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_7) begin
      _zz_accum_fp_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_7) begin
        if(when_Fp16Ops_l163_7) begin
          _zz_accum_fp_0 = 16'h7e00;
        end else begin
          _zz_accum_fp_0 = accum_fp_0;
        end
      end else begin
        if(when_Fp16Ops_l168_7) begin
          _zz_accum_fp_0 = accum_fp_0;
        end else begin
          if(when_Fp16Ops_l170_7) begin
            _zz_accum_fp_0 = fp_dot_result;
          end else begin
            if(when_Fp16Ops_l172_7) begin
              _zz_accum_fp_0 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_7) begin
                _zz_accum_fp_0 = fp_dot_result;
              end else begin
                if(when_Fp16Ops_l176_7) begin
                  _zz_accum_fp_0 = accum_fp_0;
                end else begin
                  if(when_Fp16Ops_l222_7) begin
                    _zz_accum_fp_0 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_7) begin
                      _zz_accum_fp_0 = {{_zz_when_Fp16Ops_l214_30,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_7) begin
                        _zz_accum_fp_0 = {_zz_when_Fp16Ops_l214_30,15'h0};
                      end else begin
                        _zz_accum_fp_0 = {{_zz_when_Fp16Ops_l214_30,_zz__zz_accum_fp_0},_zz_accum_fp_0_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_27 = {1'b1,accum_fp_0[9 : 0]};
  assign _zz_when_Fp16Ops_l214_28 = {1'b1,fp_dot_result[9 : 0]};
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
      _zz_accum_fp_0_1 = 10'h0;
    end else begin
      _zz_accum_fp_0_1 = _zz_when_Fp16Ops_l288_15[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_7 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_6));
  assign when_Fp16Ops_l296_7 = ($signed(_zz_when_Fp16Ops_l294_6) <= $signed(8'h0));
  assign when_Fp16Ops_l162_7 = (when_Fp16Ops_l168_7 && when_Fp16Ops_l170_7);
  assign when_Fp16Ops_l172_7 = (when_Fp16Ops_l174_7 && when_Fp16Ops_l176_7);
  assign when_MacArray_l316_1 = (fp_row_idx == 3'b001);
  assign _zz_when_Fp16Ops_l163_16 = accum_fp_1[15];
  assign _zz_when_Fp16Ops_l163_17 = fp_dot_result[15];
  assign _zz_when_Fp16Ops_l203_31 = accum_fp_1[14 : 10];
  assign _zz_when_Fp16Ops_l203_32 = fp_dot_result[14 : 10];
  assign when_Fp16Ops_l174_8 = (accum_fp_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_8 = (fp_dot_result[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_8 = ((accum_fp_1[14 : 10] == 5'h1f) && (accum_fp_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_8 = ((fp_dot_result[14 : 10] == 5'h1f) && (fp_dot_result[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_8 = (((accum_fp_1[14 : 10] == 5'h1f) && (accum_fp_1[9 : 0] != 10'h0)) || ((fp_dot_result[14 : 10] == 5'h1f) && (fp_dot_result[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_8) begin
      _zz_accum_fp_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_8) begin
        if(when_Fp16Ops_l163_8) begin
          _zz_accum_fp_1 = 16'h7e00;
        end else begin
          _zz_accum_fp_1 = accum_fp_1;
        end
      end else begin
        if(when_Fp16Ops_l168_8) begin
          _zz_accum_fp_1 = accum_fp_1;
        end else begin
          if(when_Fp16Ops_l170_8) begin
            _zz_accum_fp_1 = fp_dot_result;
          end else begin
            if(when_Fp16Ops_l172_8) begin
              _zz_accum_fp_1 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_8) begin
                _zz_accum_fp_1 = fp_dot_result;
              end else begin
                if(when_Fp16Ops_l176_8) begin
                  _zz_accum_fp_1 = accum_fp_1;
                end else begin
                  if(when_Fp16Ops_l222_8) begin
                    _zz_accum_fp_1 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_8) begin
                      _zz_accum_fp_1 = {{_zz_when_Fp16Ops_l214_34,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_8) begin
                        _zz_accum_fp_1 = {_zz_when_Fp16Ops_l214_34,15'h0};
                      end else begin
                        _zz_accum_fp_1 = {{_zz_when_Fp16Ops_l214_34,_zz__zz_accum_fp_1},_zz_accum_fp_1_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_31 = {1'b1,accum_fp_1[9 : 0]};
  assign _zz_when_Fp16Ops_l214_32 = {1'b1,fp_dot_result[9 : 0]};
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
      _zz_accum_fp_1_1 = 10'h0;
    end else begin
      _zz_accum_fp_1_1 = _zz_when_Fp16Ops_l288_17[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_8 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_7));
  assign when_Fp16Ops_l296_8 = ($signed(_zz_when_Fp16Ops_l294_7) <= $signed(8'h0));
  assign when_Fp16Ops_l162_8 = (when_Fp16Ops_l168_8 && when_Fp16Ops_l170_8);
  assign when_Fp16Ops_l172_8 = (when_Fp16Ops_l174_8 && when_Fp16Ops_l176_8);
  assign when_MacArray_l316_2 = (fp_row_idx == 3'b010);
  assign _zz_when_Fp16Ops_l163_18 = accum_fp_2[15];
  assign _zz_when_Fp16Ops_l163_19 = fp_dot_result[15];
  assign _zz_when_Fp16Ops_l203_35 = accum_fp_2[14 : 10];
  assign _zz_when_Fp16Ops_l203_36 = fp_dot_result[14 : 10];
  assign when_Fp16Ops_l174_9 = (accum_fp_2[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_9 = (fp_dot_result[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_9 = ((accum_fp_2[14 : 10] == 5'h1f) && (accum_fp_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_9 = ((fp_dot_result[14 : 10] == 5'h1f) && (fp_dot_result[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_9 = (((accum_fp_2[14 : 10] == 5'h1f) && (accum_fp_2[9 : 0] != 10'h0)) || ((fp_dot_result[14 : 10] == 5'h1f) && (fp_dot_result[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_9) begin
      _zz_accum_fp_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_9) begin
        if(when_Fp16Ops_l163_9) begin
          _zz_accum_fp_2 = 16'h7e00;
        end else begin
          _zz_accum_fp_2 = accum_fp_2;
        end
      end else begin
        if(when_Fp16Ops_l168_9) begin
          _zz_accum_fp_2 = accum_fp_2;
        end else begin
          if(when_Fp16Ops_l170_9) begin
            _zz_accum_fp_2 = fp_dot_result;
          end else begin
            if(when_Fp16Ops_l172_9) begin
              _zz_accum_fp_2 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_9) begin
                _zz_accum_fp_2 = fp_dot_result;
              end else begin
                if(when_Fp16Ops_l176_9) begin
                  _zz_accum_fp_2 = accum_fp_2;
                end else begin
                  if(when_Fp16Ops_l222_9) begin
                    _zz_accum_fp_2 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_9) begin
                      _zz_accum_fp_2 = {{_zz_when_Fp16Ops_l214_38,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_9) begin
                        _zz_accum_fp_2 = {_zz_when_Fp16Ops_l214_38,15'h0};
                      end else begin
                        _zz_accum_fp_2 = {{_zz_when_Fp16Ops_l214_38,_zz__zz_accum_fp_2},_zz_accum_fp_2_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_35 = {1'b1,accum_fp_2[9 : 0]};
  assign _zz_when_Fp16Ops_l214_36 = {1'b1,fp_dot_result[9 : 0]};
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
      _zz_accum_fp_2_1 = 10'h0;
    end else begin
      _zz_accum_fp_2_1 = _zz_when_Fp16Ops_l288_19[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_9 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_8));
  assign when_Fp16Ops_l296_9 = ($signed(_zz_when_Fp16Ops_l294_8) <= $signed(8'h0));
  assign when_Fp16Ops_l162_9 = (when_Fp16Ops_l168_9 && when_Fp16Ops_l170_9);
  assign when_Fp16Ops_l172_9 = (when_Fp16Ops_l174_9 && when_Fp16Ops_l176_9);
  assign when_MacArray_l316_3 = (fp_row_idx == 3'b011);
  assign _zz_when_Fp16Ops_l163_20 = accum_fp_3[15];
  assign _zz_when_Fp16Ops_l163_21 = fp_dot_result[15];
  assign _zz_when_Fp16Ops_l203_39 = accum_fp_3[14 : 10];
  assign _zz_when_Fp16Ops_l203_40 = fp_dot_result[14 : 10];
  assign when_Fp16Ops_l174_10 = (accum_fp_3[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_10 = (fp_dot_result[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_10 = ((accum_fp_3[14 : 10] == 5'h1f) && (accum_fp_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_10 = ((fp_dot_result[14 : 10] == 5'h1f) && (fp_dot_result[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_10 = (((accum_fp_3[14 : 10] == 5'h1f) && (accum_fp_3[9 : 0] != 10'h0)) || ((fp_dot_result[14 : 10] == 5'h1f) && (fp_dot_result[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_10) begin
      _zz_accum_fp_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_10) begin
        if(when_Fp16Ops_l163_10) begin
          _zz_accum_fp_3 = 16'h7e00;
        end else begin
          _zz_accum_fp_3 = accum_fp_3;
        end
      end else begin
        if(when_Fp16Ops_l168_10) begin
          _zz_accum_fp_3 = accum_fp_3;
        end else begin
          if(when_Fp16Ops_l170_10) begin
            _zz_accum_fp_3 = fp_dot_result;
          end else begin
            if(when_Fp16Ops_l172_10) begin
              _zz_accum_fp_3 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_10) begin
                _zz_accum_fp_3 = fp_dot_result;
              end else begin
                if(when_Fp16Ops_l176_10) begin
                  _zz_accum_fp_3 = accum_fp_3;
                end else begin
                  if(when_Fp16Ops_l222_10) begin
                    _zz_accum_fp_3 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_10) begin
                      _zz_accum_fp_3 = {{_zz_when_Fp16Ops_l214_42,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_10) begin
                        _zz_accum_fp_3 = {_zz_when_Fp16Ops_l214_42,15'h0};
                      end else begin
                        _zz_accum_fp_3 = {{_zz_when_Fp16Ops_l214_42,_zz__zz_accum_fp_3},_zz_accum_fp_3_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_39 = {1'b1,accum_fp_3[9 : 0]};
  assign _zz_when_Fp16Ops_l214_40 = {1'b1,fp_dot_result[9 : 0]};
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
      _zz_accum_fp_3_1 = 10'h0;
    end else begin
      _zz_accum_fp_3_1 = _zz_when_Fp16Ops_l288_21[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_10 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_9));
  assign when_Fp16Ops_l296_10 = ($signed(_zz_when_Fp16Ops_l294_9) <= $signed(8'h0));
  assign when_Fp16Ops_l162_10 = (when_Fp16Ops_l168_10 && when_Fp16Ops_l170_10);
  assign when_Fp16Ops_l172_10 = (when_Fp16Ops_l174_10 && when_Fp16Ops_l176_10);
  assign when_MacArray_l316_4 = (fp_row_idx == 3'b100);
  assign _zz_when_Fp16Ops_l163_22 = accum_fp_4[15];
  assign _zz_when_Fp16Ops_l163_23 = fp_dot_result[15];
  assign _zz_when_Fp16Ops_l203_43 = accum_fp_4[14 : 10];
  assign _zz_when_Fp16Ops_l203_44 = fp_dot_result[14 : 10];
  assign when_Fp16Ops_l174_11 = (accum_fp_4[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_11 = (fp_dot_result[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_11 = ((accum_fp_4[14 : 10] == 5'h1f) && (accum_fp_4[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_11 = ((fp_dot_result[14 : 10] == 5'h1f) && (fp_dot_result[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_11 = (((accum_fp_4[14 : 10] == 5'h1f) && (accum_fp_4[9 : 0] != 10'h0)) || ((fp_dot_result[14 : 10] == 5'h1f) && (fp_dot_result[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_11) begin
      _zz_accum_fp_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_11) begin
        if(when_Fp16Ops_l163_11) begin
          _zz_accum_fp_4 = 16'h7e00;
        end else begin
          _zz_accum_fp_4 = accum_fp_4;
        end
      end else begin
        if(when_Fp16Ops_l168_11) begin
          _zz_accum_fp_4 = accum_fp_4;
        end else begin
          if(when_Fp16Ops_l170_11) begin
            _zz_accum_fp_4 = fp_dot_result;
          end else begin
            if(when_Fp16Ops_l172_11) begin
              _zz_accum_fp_4 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_11) begin
                _zz_accum_fp_4 = fp_dot_result;
              end else begin
                if(when_Fp16Ops_l176_11) begin
                  _zz_accum_fp_4 = accum_fp_4;
                end else begin
                  if(when_Fp16Ops_l222_11) begin
                    _zz_accum_fp_4 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_11) begin
                      _zz_accum_fp_4 = {{_zz_when_Fp16Ops_l214_46,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_11) begin
                        _zz_accum_fp_4 = {_zz_when_Fp16Ops_l214_46,15'h0};
                      end else begin
                        _zz_accum_fp_4 = {{_zz_when_Fp16Ops_l214_46,_zz__zz_accum_fp_4},_zz_accum_fp_4_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_43 = {1'b1,accum_fp_4[9 : 0]};
  assign _zz_when_Fp16Ops_l214_44 = {1'b1,fp_dot_result[9 : 0]};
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
      _zz_accum_fp_4_1 = 10'h0;
    end else begin
      _zz_accum_fp_4_1 = _zz_when_Fp16Ops_l288_23[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_11 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_10));
  assign when_Fp16Ops_l296_11 = ($signed(_zz_when_Fp16Ops_l294_10) <= $signed(8'h0));
  assign when_Fp16Ops_l162_11 = (when_Fp16Ops_l168_11 && when_Fp16Ops_l170_11);
  assign when_Fp16Ops_l172_11 = (when_Fp16Ops_l174_11 && when_Fp16Ops_l176_11);
  assign when_MacArray_l316_5 = (fp_row_idx == 3'b101);
  assign _zz_when_Fp16Ops_l163_24 = accum_fp_5[15];
  assign _zz_when_Fp16Ops_l163_25 = fp_dot_result[15];
  assign _zz_when_Fp16Ops_l203_47 = accum_fp_5[14 : 10];
  assign _zz_when_Fp16Ops_l203_48 = fp_dot_result[14 : 10];
  assign when_Fp16Ops_l174_12 = (accum_fp_5[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_12 = (fp_dot_result[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_12 = ((accum_fp_5[14 : 10] == 5'h1f) && (accum_fp_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_12 = ((fp_dot_result[14 : 10] == 5'h1f) && (fp_dot_result[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_12 = (((accum_fp_5[14 : 10] == 5'h1f) && (accum_fp_5[9 : 0] != 10'h0)) || ((fp_dot_result[14 : 10] == 5'h1f) && (fp_dot_result[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_12) begin
      _zz_accum_fp_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_12) begin
        if(when_Fp16Ops_l163_12) begin
          _zz_accum_fp_5 = 16'h7e00;
        end else begin
          _zz_accum_fp_5 = accum_fp_5;
        end
      end else begin
        if(when_Fp16Ops_l168_12) begin
          _zz_accum_fp_5 = accum_fp_5;
        end else begin
          if(when_Fp16Ops_l170_12) begin
            _zz_accum_fp_5 = fp_dot_result;
          end else begin
            if(when_Fp16Ops_l172_12) begin
              _zz_accum_fp_5 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_12) begin
                _zz_accum_fp_5 = fp_dot_result;
              end else begin
                if(when_Fp16Ops_l176_12) begin
                  _zz_accum_fp_5 = accum_fp_5;
                end else begin
                  if(when_Fp16Ops_l222_12) begin
                    _zz_accum_fp_5 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_12) begin
                      _zz_accum_fp_5 = {{_zz_when_Fp16Ops_l214_50,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_12) begin
                        _zz_accum_fp_5 = {_zz_when_Fp16Ops_l214_50,15'h0};
                      end else begin
                        _zz_accum_fp_5 = {{_zz_when_Fp16Ops_l214_50,_zz__zz_accum_fp_5},_zz_accum_fp_5_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_47 = {1'b1,accum_fp_5[9 : 0]};
  assign _zz_when_Fp16Ops_l214_48 = {1'b1,fp_dot_result[9 : 0]};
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
      _zz_accum_fp_5_1 = 10'h0;
    end else begin
      _zz_accum_fp_5_1 = _zz_when_Fp16Ops_l288_25[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_12 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_11));
  assign when_Fp16Ops_l296_12 = ($signed(_zz_when_Fp16Ops_l294_11) <= $signed(8'h0));
  assign when_Fp16Ops_l162_12 = (when_Fp16Ops_l168_12 && when_Fp16Ops_l170_12);
  assign when_Fp16Ops_l172_12 = (when_Fp16Ops_l174_12 && when_Fp16Ops_l176_12);
  assign when_MacArray_l316_6 = (fp_row_idx == 3'b110);
  assign _zz_when_Fp16Ops_l163_26 = accum_fp_6[15];
  assign _zz_when_Fp16Ops_l163_27 = fp_dot_result[15];
  assign _zz_when_Fp16Ops_l203_51 = accum_fp_6[14 : 10];
  assign _zz_when_Fp16Ops_l203_52 = fp_dot_result[14 : 10];
  assign when_Fp16Ops_l174_13 = (accum_fp_6[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_13 = (fp_dot_result[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_13 = ((accum_fp_6[14 : 10] == 5'h1f) && (accum_fp_6[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_13 = ((fp_dot_result[14 : 10] == 5'h1f) && (fp_dot_result[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_13 = (((accum_fp_6[14 : 10] == 5'h1f) && (accum_fp_6[9 : 0] != 10'h0)) || ((fp_dot_result[14 : 10] == 5'h1f) && (fp_dot_result[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_13) begin
      _zz_accum_fp_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_13) begin
        if(when_Fp16Ops_l163_13) begin
          _zz_accum_fp_6 = 16'h7e00;
        end else begin
          _zz_accum_fp_6 = accum_fp_6;
        end
      end else begin
        if(when_Fp16Ops_l168_13) begin
          _zz_accum_fp_6 = accum_fp_6;
        end else begin
          if(when_Fp16Ops_l170_13) begin
            _zz_accum_fp_6 = fp_dot_result;
          end else begin
            if(when_Fp16Ops_l172_13) begin
              _zz_accum_fp_6 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_13) begin
                _zz_accum_fp_6 = fp_dot_result;
              end else begin
                if(when_Fp16Ops_l176_13) begin
                  _zz_accum_fp_6 = accum_fp_6;
                end else begin
                  if(when_Fp16Ops_l222_13) begin
                    _zz_accum_fp_6 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_13) begin
                      _zz_accum_fp_6 = {{_zz_when_Fp16Ops_l214_54,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_13) begin
                        _zz_accum_fp_6 = {_zz_when_Fp16Ops_l214_54,15'h0};
                      end else begin
                        _zz_accum_fp_6 = {{_zz_when_Fp16Ops_l214_54,_zz__zz_accum_fp_6},_zz_accum_fp_6_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_51 = {1'b1,accum_fp_6[9 : 0]};
  assign _zz_when_Fp16Ops_l214_52 = {1'b1,fp_dot_result[9 : 0]};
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
      _zz_accum_fp_6_1 = 10'h0;
    end else begin
      _zz_accum_fp_6_1 = _zz_when_Fp16Ops_l288_27[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_13 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_12));
  assign when_Fp16Ops_l296_13 = ($signed(_zz_when_Fp16Ops_l294_12) <= $signed(8'h0));
  assign when_Fp16Ops_l162_13 = (when_Fp16Ops_l168_13 && when_Fp16Ops_l170_13);
  assign when_Fp16Ops_l172_13 = (when_Fp16Ops_l174_13 && when_Fp16Ops_l176_13);
  assign when_MacArray_l316_7 = (fp_row_idx == 3'b111);
  assign _zz_when_Fp16Ops_l163_28 = accum_fp_7[15];
  assign _zz_when_Fp16Ops_l163_29 = fp_dot_result[15];
  assign _zz_when_Fp16Ops_l203_55 = accum_fp_7[14 : 10];
  assign _zz_when_Fp16Ops_l203_56 = fp_dot_result[14 : 10];
  assign when_Fp16Ops_l174_14 = (accum_fp_7[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_14 = (fp_dot_result[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_14 = ((accum_fp_7[14 : 10] == 5'h1f) && (accum_fp_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_14 = ((fp_dot_result[14 : 10] == 5'h1f) && (fp_dot_result[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_14 = (((accum_fp_7[14 : 10] == 5'h1f) && (accum_fp_7[9 : 0] != 10'h0)) || ((fp_dot_result[14 : 10] == 5'h1f) && (fp_dot_result[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_14) begin
      _zz_accum_fp_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_14) begin
        if(when_Fp16Ops_l163_14) begin
          _zz_accum_fp_7 = 16'h7e00;
        end else begin
          _zz_accum_fp_7 = accum_fp_7;
        end
      end else begin
        if(when_Fp16Ops_l168_14) begin
          _zz_accum_fp_7 = accum_fp_7;
        end else begin
          if(when_Fp16Ops_l170_14) begin
            _zz_accum_fp_7 = fp_dot_result;
          end else begin
            if(when_Fp16Ops_l172_14) begin
              _zz_accum_fp_7 = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_14) begin
                _zz_accum_fp_7 = fp_dot_result;
              end else begin
                if(when_Fp16Ops_l176_14) begin
                  _zz_accum_fp_7 = accum_fp_7;
                end else begin
                  if(when_Fp16Ops_l222_14) begin
                    _zz_accum_fp_7 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_14) begin
                      _zz_accum_fp_7 = {{_zz_when_Fp16Ops_l214_58,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_14) begin
                        _zz_accum_fp_7 = {_zz_when_Fp16Ops_l214_58,15'h0};
                      end else begin
                        _zz_accum_fp_7 = {{_zz_when_Fp16Ops_l214_58,_zz__zz_accum_fp_7},_zz_accum_fp_7_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_55 = {1'b1,accum_fp_7[9 : 0]};
  assign _zz_when_Fp16Ops_l214_56 = {1'b1,fp_dot_result[9 : 0]};
  assign _zz_when_Fp16Ops_l214_57 = ((_zz_when_Fp16Ops_l203_55 < _zz_when_Fp16Ops_l203_56) || ((_zz_when_Fp16Ops_l203_56 == _zz_when_Fp16Ops_l203_55) && (_zz_when_Fp16Ops_l214_55 < _zz_when_Fp16Ops_l214_56)));
  assign _zz_when_Fp16Ops_l214_58 = (_zz_when_Fp16Ops_l214_57 ? _zz_when_Fp16Ops_l163_29 : _zz_when_Fp16Ops_l163_28);
  assign _zz_when_Fp16Ops_l203_57 = (_zz_when_Fp16Ops_l214_57 ? _zz_when_Fp16Ops_l203_56 : _zz_when_Fp16Ops_l203_55);
  assign _zz_when_Fp16Ops_l203_58 = (_zz_when_Fp16Ops_l203_57 - (_zz_when_Fp16Ops_l214_57 ? _zz_when_Fp16Ops_l203_55 : _zz_when_Fp16Ops_l203_56));
  assign _zz_when_Fp16Ops_l222_42 = {(_zz_when_Fp16Ops_l214_57 ? _zz_when_Fp16Ops_l214_56 : _zz_when_Fp16Ops_l214_55),2'b00};
  assign when_Fp16Ops_l203_14 = (5'h0d <= _zz_when_Fp16Ops_l203_58);
  always @(*) begin
    if(when_Fp16Ops_l203_14) begin
      _zz_when_Fp16Ops_l222_43 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_43 = ({(_zz_when_Fp16Ops_l214_57 ? _zz_when_Fp16Ops_l214_55 : _zz_when_Fp16Ops_l214_56),2'b00} >>> _zz_when_Fp16Ops_l203_58);
    end
  end

  assign when_Fp16Ops_l214_14 = (_zz_when_Fp16Ops_l214_58 != (_zz_when_Fp16Ops_l214_57 ? _zz_when_Fp16Ops_l163_28 : _zz_when_Fp16Ops_l163_29));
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
  assign _zz_when_Fp16Ops_l294_13 = ($signed(_zz__zz_when_Fp16Ops_l294_13) + $signed(_zz__zz_when_Fp16Ops_l294_13_6));
  always @(*) begin
    if(when_Fp16Ops_l288_14) begin
      _zz_accum_fp_7_1 = 10'h0;
    end else begin
      _zz_accum_fp_7_1 = _zz_when_Fp16Ops_l288_29[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_14 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l294_13));
  assign when_Fp16Ops_l296_14 = ($signed(_zz_when_Fp16Ops_l294_13) <= $signed(8'h0));
  assign when_Fp16Ops_l162_14 = (when_Fp16Ops_l168_14 && when_Fp16Ops_l170_14);
  assign when_Fp16Ops_l172_14 = (when_Fp16Ops_l174_14 && when_Fp16Ops_l176_14);
  assign when_MacArray_l346 = (lat_mode == MODE_FP16);
  assign when_MacArray_l346_1 = (lat_mode == MODE_FP16);
  assign when_MacArray_l346_2 = (lat_mode == MODE_FP16);
  assign when_MacArray_l346_3 = (lat_mode == MODE_FP16);
  assign when_MacArray_l346_4 = (lat_mode == MODE_FP16);
  assign when_MacArray_l346_5 = (lat_mode == MODE_FP16);
  assign when_MacArray_l346_6 = (lat_mode == MODE_FP16);
  assign when_MacArray_l346_7 = (lat_mode == MODE_FP16);
  assign when_MacArray_l353 = ((lat_mode == MODE_FP16) && (! lat_outmode));
  assign io_done = done_reg;
  assign io_busy = busy_reg;
  assign io_result_raw = {{{{{{{result_raw_reg_7,result_raw_reg_6},result_raw_reg_5},result_raw_reg_4},result_raw_reg_3},result_raw_reg_2},result_raw_reg_1},result_raw_reg_0};
  assign io_result_fp16 = {{{{{{{result_fp16_reg_7,result_fp16_reg_6},result_fp16_reg_5},result_fp16_reg_4},result_fp16_reg_3},result_fp16_reg_2},result_fp16_reg_1},result_fp16_reg_0};
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      state <= ST_IDLE;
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
      lat_mode <= 2'b00;
      lat_accum <= 1'b0;
      lat_outmode <= 1'b0;
      lat_weights <= 256'h0;
      lat_acts <= 128'h0;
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
      if((state == ST_IDLE)) begin
          busy_reg <= 1'b0;
          if(io_start) begin
            lat_mode <= io_mode;
            lat_accum <= io_accum;
            lat_outmode <= io_output_mode;
            lat_weights <= io_weights;
            lat_acts <= io_activations;
            if(when_MacArray_l299) begin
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
            state <= ST_COMPUTE;
            busy_reg <= 1'b1;
          end
      end else if((state == ST_COMPUTE)) begin
          busy_reg <= 1'b1;
          if(when_MacArray_l313) begin
            if(when_MacArray_l316) begin
              accum_fp_0 <= _zz_accum_fp_0;
            end
            if(when_MacArray_l316_1) begin
              accum_fp_1 <= _zz_accum_fp_1;
            end
            if(when_MacArray_l316_2) begin
              accum_fp_2 <= _zz_accum_fp_2;
            end
            if(when_MacArray_l316_3) begin
              accum_fp_3 <= _zz_accum_fp_3;
            end
            if(when_MacArray_l316_4) begin
              accum_fp_4 <= _zz_accum_fp_4;
            end
            if(when_MacArray_l316_5) begin
              accum_fp_5 <= _zz_accum_fp_5;
            end
            if(when_MacArray_l316_6) begin
              accum_fp_6 <= _zz_accum_fp_6;
            end
            if(when_MacArray_l316_7) begin
              accum_fp_7 <= _zz_accum_fp_7;
            end
          end else begin
            accum_int_0 <= ($signed(accum_int_0) + $signed(dot_int_0));
            accum_int_1 <= ($signed(accum_int_1) + $signed(dot_int_1));
            accum_int_2 <= ($signed(accum_int_2) + $signed(dot_int_2));
            accum_int_3 <= ($signed(accum_int_3) + $signed(dot_int_3));
            accum_int_4 <= ($signed(accum_int_4) + $signed(dot_int_4));
            accum_int_5 <= ($signed(accum_int_5) + $signed(dot_int_5));
            accum_int_6 <= ($signed(accum_int_6) + $signed(dot_int_6));
            accum_int_7 <= ($signed(accum_int_7) + $signed(dot_int_7));
          end
          if(lat_outmode) begin
            state <= ST_DEQUANT;
          end else begin
            state <= ST_DONE;
          end
      end else if((state == ST_DEQUANT)) begin
          busy_reg <= 1'b1;
          result_fp16_reg_0 <= dequant_fp16_0;
          result_fp16_reg_1 <= dequant_fp16_1;
          result_fp16_reg_2 <= dequant_fp16_2;
          result_fp16_reg_3 <= dequant_fp16_3;
          result_fp16_reg_4 <= dequant_fp16_4;
          result_fp16_reg_5 <= dequant_fp16_5;
          result_fp16_reg_6 <= dequant_fp16_6;
          result_fp16_reg_7 <= dequant_fp16_7;
          state <= ST_DONE;
      end else if((state == ST_DONE)) begin
          if(when_MacArray_l346) begin
            result_raw_reg_0 <= {16'h0,accum_fp_0};
          end else begin
            result_raw_reg_0 <= accum_int_0;
          end
          if(when_MacArray_l346_1) begin
            result_raw_reg_1 <= {16'h0,accum_fp_1};
          end else begin
            result_raw_reg_1 <= accum_int_1;
          end
          if(when_MacArray_l346_2) begin
            result_raw_reg_2 <= {16'h0,accum_fp_2};
          end else begin
            result_raw_reg_2 <= accum_int_2;
          end
          if(when_MacArray_l346_3) begin
            result_raw_reg_3 <= {16'h0,accum_fp_3};
          end else begin
            result_raw_reg_3 <= accum_int_3;
          end
          if(when_MacArray_l346_4) begin
            result_raw_reg_4 <= {16'h0,accum_fp_4};
          end else begin
            result_raw_reg_4 <= accum_int_4;
          end
          if(when_MacArray_l346_5) begin
            result_raw_reg_5 <= {16'h0,accum_fp_5};
          end else begin
            result_raw_reg_5 <= accum_int_5;
          end
          if(when_MacArray_l346_6) begin
            result_raw_reg_6 <= {16'h0,accum_fp_6};
          end else begin
            result_raw_reg_6 <= accum_int_6;
          end
          if(when_MacArray_l346_7) begin
            result_raw_reg_7 <= {16'h0,accum_fp_7};
          end else begin
            result_raw_reg_7 <= accum_int_7;
          end
          if(when_MacArray_l353) begin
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
          state <= ST_IDLE;
      end
    end
  end


endmodule
