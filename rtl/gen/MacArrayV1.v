// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : MacArrayV1
// Git hash  : 6764b6c0cfdde32d2ee12cdf7d0a255187965f2c

`timescale 1ns/1ps

module MacArrayV1 (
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
  input  wire          io_weightWrToShadow,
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
  wire       [4:0]    _zz__zz_fp_products_0;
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
  wire       [4:0]    _zz__zz_fp_products_1;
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
  wire       [4:0]    _zz__zz_fp_products_2;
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
  wire       [4:0]    _zz__zz_fp_products_3;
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
  wire       [4:0]    _zz__zz_fp_products_4;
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
  wire       [4:0]    _zz__zz_fp_products_5;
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
  wire       [4:0]    _zz__zz_fp_products_6;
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
  wire       [4:0]    _zz__zz_fp_products_7;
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
  wire       [4:0]    _zz__zz_fp_sum_l0_0;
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
  wire       [4:0]    _zz__zz_fp_sum_l0_1;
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
  wire       [4:0]    _zz__zz_fp_sum_l0_2;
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
  wire       [4:0]    _zz__zz_fp_sum_l0_3;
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
  wire       [4:0]    _zz__zz_fp_sum_l1_0;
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
  wire       [4:0]    _zz__zz_fp_sum_l1_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_20;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_20_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_20_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_20_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_13_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_13_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_13_3;
  wire       [7:0]    _zz__zz_fp_dot_result_4;
  wire       [7:0]    _zz__zz_fp_dot_result_4_1;
  wire       [7:0]    _zz__zz_fp_dot_result_4_2;
  wire       [7:0]    _zz__zz_fp_dot_result_4_3;
  wire       [7:0]    _zz__zz_fp_dot_result_4_4;
  wire       [7:0]    _zz__zz_fp_dot_result_4_5;
  wire       [7:0]    _zz__zz_fp_dot_result_4_6;
  wire       [7:0]    _zz__zz_fp_dot_result_4_7;
  wire       [0:0]    _zz__zz_fp_dot_result_4_8;
  wire       [4:0]    _zz_fp_dot_result_6;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l400;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_2_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_2_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_3_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_3_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_4;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_4_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_4_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l400_2_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_2_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l400_2_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_5;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_5_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_5_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_5_3;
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
  wire       [4:0]    _zz__zz_dequant_fp16_0;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l400_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_8;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_8_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_8_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_9;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_9_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_9_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_10;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_10_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_10_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l400_5_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_5_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l400_5_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_11;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_11_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_11_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_11_3;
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
  wire       [4:0]    _zz__zz_dequant_fp16_1;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l400_6;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_14;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_14_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_14_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_15;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_15_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_15_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_16;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_16_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_16_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_8;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l400_8_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_8_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l400_8_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_17;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_17_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_17_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_17_3;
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
  wire       [4:0]    _zz__zz_dequant_fp16_2;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l400_9;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_20;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_20_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_20_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_21;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_21_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_21_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_22;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_22_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_22_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_11;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l400_11_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_11_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l400_11_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_23;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_23_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_23_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_23_3;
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
  wire       [4:0]    _zz__zz_dequant_fp16_3;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l400_12;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_26;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_26_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_26_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_27;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_27_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_27_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_28;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_28_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_28_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_14;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l400_14_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_14_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l400_14_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_29;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_29_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_29_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_29_3;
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
  wire       [4:0]    _zz__zz_dequant_fp16_4;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l400_15;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_32;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_32_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_32_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_33;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_33_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_33_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_34;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_34_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_34_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_17;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l400_17_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_17_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l400_17_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_35;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_35_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_35_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_35_3;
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
  wire       [4:0]    _zz__zz_dequant_fp16_5;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l400_18;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_38;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_38_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_38_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_39;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_39_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_39_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_40;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_40_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_40_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_20;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l400_20_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_20_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l400_20_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_41;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_41_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_41_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_41_3;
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
  wire       [4:0]    _zz__zz_dequant_fp16_6;
  wire       [31:0]   _zz__zz_when_Fp16Ops_l400_21;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_44;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_44_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l406_44_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_45;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_45_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l406_45_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_46;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_46_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l406_46_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_23;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l400_23_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l400_23_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l400_23_3;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_47;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_47_1;
  wire       [6:0]    _zz__zz_when_Fp16Ops_l406_47_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l406_47_3;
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
  wire       [4:0]    _zz__zz_dequant_fp16_7;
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
  wire       [4:0]    _zz__zz_accum_fp_0;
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
  wire       [4:0]    _zz__zz_accum_fp_1;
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
  wire       [4:0]    _zz__zz_accum_fp_2;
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
  wire       [4:0]    _zz__zz_accum_fp_3;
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
  wire       [4:0]    _zz__zz_accum_fp_4;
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
  wire       [4:0]    _zz__zz_accum_fp_5;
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
  wire       [4:0]    _zz__zz_accum_fp_6;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_44;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_44_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_44_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_44_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_29;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_29_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_29_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_29_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_13_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_13_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_13_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_13_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_13_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_13_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l308_13_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l308_13_8;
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
  wire       [15:0]   _zz_when_Fp16Ops_l80;
  wire       [15:0]   _zz_when_Fp16Ops_l80_1;
  wire       [15:0]   _zz_when_Fp16Ops_l80_2;
  wire       [15:0]   _zz_when_Fp16Ops_l80_3;
  reg        [15:0]   _zz_fp_products_0;
  wire                _zz_fp_products_0_1;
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
  reg        [9:0]    _zz_fp_products_0_2;
  wire                when_Fp16Ops_l132;
  wire                when_Fp16Ops_l134;
  wire                when_Fp16Ops_l82;
  wire                when_Fp16Ops_l84;
  wire                when_Fp16Ops_l86;
  wire       [15:0]   _zz_when_Fp16Ops_l80_4;
  wire       [15:0]   _zz_when_Fp16Ops_l80_5;
  wire       [15:0]   _zz_when_Fp16Ops_l80_6;
  wire       [15:0]   _zz_when_Fp16Ops_l80_7;
  reg        [15:0]   _zz_fp_products_1;
  wire                _zz_fp_products_1_1;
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
  reg        [9:0]    _zz_fp_products_1_2;
  wire                when_Fp16Ops_l132_1;
  wire                when_Fp16Ops_l134_1;
  wire                when_Fp16Ops_l82_1;
  wire                when_Fp16Ops_l84_1;
  wire                when_Fp16Ops_l86_1;
  wire       [15:0]   _zz_when_Fp16Ops_l80_8;
  wire       [15:0]   _zz_when_Fp16Ops_l80_9;
  wire       [15:0]   _zz_when_Fp16Ops_l80_10;
  wire       [15:0]   _zz_when_Fp16Ops_l80_11;
  reg        [15:0]   _zz_fp_products_2;
  wire                _zz_fp_products_2_1;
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
  reg        [9:0]    _zz_fp_products_2_2;
  wire                when_Fp16Ops_l132_2;
  wire                when_Fp16Ops_l134_2;
  wire                when_Fp16Ops_l82_2;
  wire                when_Fp16Ops_l84_2;
  wire                when_Fp16Ops_l86_2;
  wire       [15:0]   _zz_when_Fp16Ops_l80_12;
  wire       [15:0]   _zz_when_Fp16Ops_l80_13;
  wire       [15:0]   _zz_when_Fp16Ops_l80_14;
  wire       [15:0]   _zz_when_Fp16Ops_l80_15;
  reg        [15:0]   _zz_fp_products_3;
  wire                _zz_fp_products_3_1;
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
  reg        [9:0]    _zz_fp_products_3_2;
  wire                when_Fp16Ops_l132_3;
  wire                when_Fp16Ops_l134_3;
  wire                when_Fp16Ops_l82_3;
  wire                when_Fp16Ops_l84_3;
  wire                when_Fp16Ops_l86_3;
  wire       [15:0]   _zz_when_Fp16Ops_l80_16;
  wire       [15:0]   _zz_when_Fp16Ops_l80_17;
  wire       [15:0]   _zz_when_Fp16Ops_l80_18;
  wire       [15:0]   _zz_when_Fp16Ops_l80_19;
  reg        [15:0]   _zz_fp_products_4;
  wire                _zz_fp_products_4_1;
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
  reg        [9:0]    _zz_fp_products_4_2;
  wire                when_Fp16Ops_l132_4;
  wire                when_Fp16Ops_l134_4;
  wire                when_Fp16Ops_l82_4;
  wire                when_Fp16Ops_l84_4;
  wire                when_Fp16Ops_l86_4;
  wire       [15:0]   _zz_when_Fp16Ops_l80_20;
  wire       [15:0]   _zz_when_Fp16Ops_l80_21;
  wire       [15:0]   _zz_when_Fp16Ops_l80_22;
  wire       [15:0]   _zz_when_Fp16Ops_l80_23;
  reg        [15:0]   _zz_fp_products_5;
  wire                _zz_fp_products_5_1;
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
  reg        [9:0]    _zz_fp_products_5_2;
  wire                when_Fp16Ops_l132_5;
  wire                when_Fp16Ops_l134_5;
  wire                when_Fp16Ops_l82_5;
  wire                when_Fp16Ops_l84_5;
  wire                when_Fp16Ops_l86_5;
  wire       [15:0]   _zz_when_Fp16Ops_l80_24;
  wire       [15:0]   _zz_when_Fp16Ops_l80_25;
  wire       [15:0]   _zz_when_Fp16Ops_l80_26;
  wire       [15:0]   _zz_when_Fp16Ops_l80_27;
  reg        [15:0]   _zz_fp_products_6;
  wire                _zz_fp_products_6_1;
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
  reg        [9:0]    _zz_fp_products_6_2;
  wire                when_Fp16Ops_l132_6;
  wire                when_Fp16Ops_l134_6;
  wire                when_Fp16Ops_l82_6;
  wire                when_Fp16Ops_l84_6;
  wire                when_Fp16Ops_l86_6;
  wire       [15:0]   _zz_when_Fp16Ops_l80_28;
  wire       [15:0]   _zz_when_Fp16Ops_l80_29;
  wire       [15:0]   _zz_when_Fp16Ops_l80_30;
  wire       [15:0]   _zz_when_Fp16Ops_l80_31;
  reg        [15:0]   _zz_fp_products_7;
  wire                _zz_fp_products_7_1;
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
  reg        [9:0]    _zz_fp_products_7_2;
  wire                when_Fp16Ops_l132_7;
  wire                when_Fp16Ops_l134_7;
  wire                when_Fp16Ops_l82_7;
  wire                when_Fp16Ops_l84_7;
  wire                when_Fp16Ops_l86_7;
  wire       [15:0]   fp_sum_l0_0;
  wire       [15:0]   fp_sum_l0_1;
  wire       [15:0]   fp_sum_l0_2;
  wire       [15:0]   fp_sum_l0_3;
  wire       [15:0]   _zz_when_Fp16Ops_l188;
  wire       [15:0]   _zz_when_Fp16Ops_l190;
  reg        [15:0]   _zz_fp_sum_l0_0;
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
  reg        [9:0]    _zz_fp_sum_l0_0_1;
  wire                when_Fp16Ops_l308;
  wire                when_Fp16Ops_l310;
  wire                when_Fp16Ops_l176;
  wire                when_Fp16Ops_l186;
  wire       [15:0]   _zz_when_Fp16Ops_l188_1;
  wire       [15:0]   _zz_when_Fp16Ops_l190_1;
  reg        [15:0]   _zz_fp_sum_l0_1;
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
  reg        [9:0]    _zz_fp_sum_l0_1_1;
  wire                when_Fp16Ops_l308_1;
  wire                when_Fp16Ops_l310_1;
  wire                when_Fp16Ops_l176_1;
  wire                when_Fp16Ops_l186_1;
  wire       [15:0]   _zz_when_Fp16Ops_l188_2;
  wire       [15:0]   _zz_when_Fp16Ops_l190_2;
  reg        [15:0]   _zz_fp_sum_l0_2;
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
  reg        [9:0]    _zz_fp_sum_l0_2_1;
  wire                when_Fp16Ops_l308_2;
  wire                when_Fp16Ops_l310_2;
  wire                when_Fp16Ops_l176_2;
  wire                when_Fp16Ops_l186_2;
  wire       [15:0]   _zz_when_Fp16Ops_l188_3;
  wire       [15:0]   _zz_when_Fp16Ops_l190_3;
  reg        [15:0]   _zz_fp_sum_l0_3;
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
  reg        [9:0]    _zz_fp_sum_l0_3_1;
  wire                when_Fp16Ops_l308_3;
  wire                when_Fp16Ops_l310_3;
  wire                when_Fp16Ops_l176_3;
  wire                when_Fp16Ops_l186_3;
  wire       [15:0]   fp_sum_l1_0;
  wire       [15:0]   fp_sum_l1_1;
  wire       [15:0]   _zz_when_Fp16Ops_l188_4;
  wire       [15:0]   _zz_when_Fp16Ops_l190_4;
  reg        [15:0]   _zz_fp_sum_l1_0;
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
  reg        [9:0]    _zz_fp_sum_l1_0_1;
  wire                when_Fp16Ops_l308_4;
  wire                when_Fp16Ops_l310_4;
  wire                when_Fp16Ops_l176_4;
  wire                when_Fp16Ops_l186_4;
  wire       [15:0]   _zz_when_Fp16Ops_l188_5;
  wire       [15:0]   _zz_when_Fp16Ops_l190_5;
  reg        [15:0]   _zz_fp_sum_l1_1;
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
  reg        [9:0]    _zz_fp_sum_l1_1_1;
  wire                when_Fp16Ops_l308_5;
  wire                when_Fp16Ops_l310_5;
  wire                when_Fp16Ops_l176_5;
  wire                when_Fp16Ops_l186_5;
  wire       [15:0]   _zz_fp_dot_result;
  wire       [15:0]   _zz_fp_dot_result_1;
  reg        [15:0]   fp_dot_result;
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
  wire                _zz_fp_dot_result_2;
  wire       [4:0]    _zz_fp_dot_result_3;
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
  wire       [7:0]    _zz_fp_dot_result_4;
  reg        [9:0]    _zz_fp_dot_result_5;
  wire                when_Fp16Ops_l308_6;
  wire                when_Fp16Ops_l310_6;
  wire                when_Fp16Ops_l176_6;
  wire                when_Fp16Ops_l186_6;
  wire       [2:0]    fp_row_idx;
  wire       [15:0]   dequant_fp16_0;
  wire       [15:0]   dequant_fp16_1;
  wire       [15:0]   dequant_fp16_2;
  wire       [15:0]   dequant_fp16_3;
  wire       [15:0]   dequant_fp16_4;
  wire       [15:0]   dequant_fp16_5;
  wire       [15:0]   dequant_fp16_6;
  wire       [15:0]   dequant_fp16_7;
  reg        [15:0]   _zz_when_Fp16Ops_l80_32;
  wire                _zz_when_Fp16Ops_l80_33;
  wire       [31:0]   _zz_when_Fp16Ops_l400;
  wire                when_Fp16Ops_l380;
  wire       [15:0]   _zz_when_Fp16Ops_l331;
  wire                _zz_when_Fp16Ops_l406;
  wire       [15:0]   _zz_when_Fp16Ops_l331_1;
  wire       [7:0]    _zz_when_Fp16Ops_l331_2;
  wire                _zz_when_Fp16Ops_l331_3;
  wire       [7:0]    _zz_when_Fp16Ops_l331_4;
  wire       [3:0]    _zz_when_Fp16Ops_l331_5;
  wire                _zz_when_Fp16Ops_l331_6;
  wire       [3:0]    _zz_when_Fp16Ops_l331_7;
  reg        [2:0]    _zz_when_Fp16Ops_l406_1;
  wire                when_Fp16Ops_l331;
  wire                when_Fp16Ops_l333;
  wire                when_Fp16Ops_l335;
  wire                when_Fp16Ops_l337;
  wire       [3:0]    _zz_when_Fp16Ops_l406_2;
  wire       [4:0]    _zz_when_Fp16Ops_l406_3;
  wire       [5:0]    _zz_when_Fp16Ops_l406_4;
  wire       [31:0]   _zz_when_Fp16Ops_l400_1;
  wire       [10:0]   _zz_when_Fp16Ops_l400_2;
  wire                when_Fp16Ops_l400;
  wire       [6:0]    _zz_when_Fp16Ops_l406_5;
  reg        [9:0]    _zz_when_Fp16Ops_l80_34;
  wire                when_Fp16Ops_l406;
  wire                when_Fp16Ops_l409;
  wire       [15:0]   _zz_when_Fp16Ops_l80_35;
  wire       [15:0]   _zz_when_Fp16Ops_l80_36;
  reg        [15:0]   _zz_dequant_fp16_0;
  wire                _zz_dequant_fp16_0_1;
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
  reg        [9:0]    _zz_dequant_fp16_0_2;
  wire                when_Fp16Ops_l132_8;
  wire                when_Fp16Ops_l134_8;
  wire                when_Fp16Ops_l82_8;
  wire                when_Fp16Ops_l84_8;
  wire                when_Fp16Ops_l86_8;
  reg        [15:0]   _zz_when_Fp16Ops_l80_37;
  wire                _zz_when_Fp16Ops_l80_38;
  wire       [31:0]   _zz_when_Fp16Ops_l400_3;
  wire                when_Fp16Ops_l380_1;
  wire       [15:0]   _zz_when_Fp16Ops_l331_8;
  wire                _zz_when_Fp16Ops_l406_6;
  wire       [15:0]   _zz_when_Fp16Ops_l331_9;
  wire       [7:0]    _zz_when_Fp16Ops_l331_10;
  wire                _zz_when_Fp16Ops_l331_11;
  wire       [7:0]    _zz_when_Fp16Ops_l331_12;
  wire       [3:0]    _zz_when_Fp16Ops_l331_13;
  wire                _zz_when_Fp16Ops_l331_14;
  wire       [3:0]    _zz_when_Fp16Ops_l331_15;
  reg        [2:0]    _zz_when_Fp16Ops_l406_7;
  wire                when_Fp16Ops_l331_1;
  wire                when_Fp16Ops_l333_1;
  wire                when_Fp16Ops_l335_1;
  wire                when_Fp16Ops_l337_1;
  wire       [3:0]    _zz_when_Fp16Ops_l406_8;
  wire       [4:0]    _zz_when_Fp16Ops_l406_9;
  wire       [5:0]    _zz_when_Fp16Ops_l406_10;
  wire       [31:0]   _zz_when_Fp16Ops_l400_4;
  wire       [10:0]   _zz_when_Fp16Ops_l400_5;
  wire                when_Fp16Ops_l400_1;
  wire       [6:0]    _zz_when_Fp16Ops_l406_11;
  reg        [9:0]    _zz_when_Fp16Ops_l80_39;
  wire                when_Fp16Ops_l406_1;
  wire                when_Fp16Ops_l409_1;
  wire       [15:0]   _zz_when_Fp16Ops_l80_40;
  wire       [15:0]   _zz_when_Fp16Ops_l80_41;
  reg        [15:0]   _zz_dequant_fp16_1;
  wire                _zz_dequant_fp16_1_1;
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
  reg        [9:0]    _zz_dequant_fp16_1_2;
  wire                when_Fp16Ops_l132_9;
  wire                when_Fp16Ops_l134_9;
  wire                when_Fp16Ops_l82_9;
  wire                when_Fp16Ops_l84_9;
  wire                when_Fp16Ops_l86_9;
  reg        [15:0]   _zz_when_Fp16Ops_l80_42;
  wire                _zz_when_Fp16Ops_l80_43;
  wire       [31:0]   _zz_when_Fp16Ops_l400_6;
  wire                when_Fp16Ops_l380_2;
  wire       [15:0]   _zz_when_Fp16Ops_l331_16;
  wire                _zz_when_Fp16Ops_l406_12;
  wire       [15:0]   _zz_when_Fp16Ops_l331_17;
  wire       [7:0]    _zz_when_Fp16Ops_l331_18;
  wire                _zz_when_Fp16Ops_l331_19;
  wire       [7:0]    _zz_when_Fp16Ops_l331_20;
  wire       [3:0]    _zz_when_Fp16Ops_l331_21;
  wire                _zz_when_Fp16Ops_l331_22;
  wire       [3:0]    _zz_when_Fp16Ops_l331_23;
  reg        [2:0]    _zz_when_Fp16Ops_l406_13;
  wire                when_Fp16Ops_l331_2;
  wire                when_Fp16Ops_l333_2;
  wire                when_Fp16Ops_l335_2;
  wire                when_Fp16Ops_l337_2;
  wire       [3:0]    _zz_when_Fp16Ops_l406_14;
  wire       [4:0]    _zz_when_Fp16Ops_l406_15;
  wire       [5:0]    _zz_when_Fp16Ops_l406_16;
  wire       [31:0]   _zz_when_Fp16Ops_l400_7;
  wire       [10:0]   _zz_when_Fp16Ops_l400_8;
  wire                when_Fp16Ops_l400_2;
  wire       [6:0]    _zz_when_Fp16Ops_l406_17;
  reg        [9:0]    _zz_when_Fp16Ops_l80_44;
  wire                when_Fp16Ops_l406_2;
  wire                when_Fp16Ops_l409_2;
  wire       [15:0]   _zz_when_Fp16Ops_l80_45;
  wire       [15:0]   _zz_when_Fp16Ops_l80_46;
  reg        [15:0]   _zz_dequant_fp16_2;
  wire                _zz_dequant_fp16_2_1;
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
  reg        [9:0]    _zz_dequant_fp16_2_2;
  wire                when_Fp16Ops_l132_10;
  wire                when_Fp16Ops_l134_10;
  wire                when_Fp16Ops_l82_10;
  wire                when_Fp16Ops_l84_10;
  wire                when_Fp16Ops_l86_10;
  reg        [15:0]   _zz_when_Fp16Ops_l80_47;
  wire                _zz_when_Fp16Ops_l80_48;
  wire       [31:0]   _zz_when_Fp16Ops_l400_9;
  wire                when_Fp16Ops_l380_3;
  wire       [15:0]   _zz_when_Fp16Ops_l331_24;
  wire                _zz_when_Fp16Ops_l406_18;
  wire       [15:0]   _zz_when_Fp16Ops_l331_25;
  wire       [7:0]    _zz_when_Fp16Ops_l331_26;
  wire                _zz_when_Fp16Ops_l331_27;
  wire       [7:0]    _zz_when_Fp16Ops_l331_28;
  wire       [3:0]    _zz_when_Fp16Ops_l331_29;
  wire                _zz_when_Fp16Ops_l331_30;
  wire       [3:0]    _zz_when_Fp16Ops_l331_31;
  reg        [2:0]    _zz_when_Fp16Ops_l406_19;
  wire                when_Fp16Ops_l331_3;
  wire                when_Fp16Ops_l333_3;
  wire                when_Fp16Ops_l335_3;
  wire                when_Fp16Ops_l337_3;
  wire       [3:0]    _zz_when_Fp16Ops_l406_20;
  wire       [4:0]    _zz_when_Fp16Ops_l406_21;
  wire       [5:0]    _zz_when_Fp16Ops_l406_22;
  wire       [31:0]   _zz_when_Fp16Ops_l400_10;
  wire       [10:0]   _zz_when_Fp16Ops_l400_11;
  wire                when_Fp16Ops_l400_3;
  wire       [6:0]    _zz_when_Fp16Ops_l406_23;
  reg        [9:0]    _zz_when_Fp16Ops_l80_49;
  wire                when_Fp16Ops_l406_3;
  wire                when_Fp16Ops_l409_3;
  wire       [15:0]   _zz_when_Fp16Ops_l80_50;
  wire       [15:0]   _zz_when_Fp16Ops_l80_51;
  reg        [15:0]   _zz_dequant_fp16_3;
  wire                _zz_dequant_fp16_3_1;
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
  reg        [9:0]    _zz_dequant_fp16_3_2;
  wire                when_Fp16Ops_l132_11;
  wire                when_Fp16Ops_l134_11;
  wire                when_Fp16Ops_l82_11;
  wire                when_Fp16Ops_l84_11;
  wire                when_Fp16Ops_l86_11;
  reg        [15:0]   _zz_when_Fp16Ops_l80_52;
  wire                _zz_when_Fp16Ops_l80_53;
  wire       [31:0]   _zz_when_Fp16Ops_l400_12;
  wire                when_Fp16Ops_l380_4;
  wire       [15:0]   _zz_when_Fp16Ops_l331_32;
  wire                _zz_when_Fp16Ops_l406_24;
  wire       [15:0]   _zz_when_Fp16Ops_l331_33;
  wire       [7:0]    _zz_when_Fp16Ops_l331_34;
  wire                _zz_when_Fp16Ops_l331_35;
  wire       [7:0]    _zz_when_Fp16Ops_l331_36;
  wire       [3:0]    _zz_when_Fp16Ops_l331_37;
  wire                _zz_when_Fp16Ops_l331_38;
  wire       [3:0]    _zz_when_Fp16Ops_l331_39;
  reg        [2:0]    _zz_when_Fp16Ops_l406_25;
  wire                when_Fp16Ops_l331_4;
  wire                when_Fp16Ops_l333_4;
  wire                when_Fp16Ops_l335_4;
  wire                when_Fp16Ops_l337_4;
  wire       [3:0]    _zz_when_Fp16Ops_l406_26;
  wire       [4:0]    _zz_when_Fp16Ops_l406_27;
  wire       [5:0]    _zz_when_Fp16Ops_l406_28;
  wire       [31:0]   _zz_when_Fp16Ops_l400_13;
  wire       [10:0]   _zz_when_Fp16Ops_l400_14;
  wire                when_Fp16Ops_l400_4;
  wire       [6:0]    _zz_when_Fp16Ops_l406_29;
  reg        [9:0]    _zz_when_Fp16Ops_l80_54;
  wire                when_Fp16Ops_l406_4;
  wire                when_Fp16Ops_l409_4;
  wire       [15:0]   _zz_when_Fp16Ops_l80_55;
  wire       [15:0]   _zz_when_Fp16Ops_l80_56;
  reg        [15:0]   _zz_dequant_fp16_4;
  wire                _zz_dequant_fp16_4_1;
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
  reg        [9:0]    _zz_dequant_fp16_4_2;
  wire                when_Fp16Ops_l132_12;
  wire                when_Fp16Ops_l134_12;
  wire                when_Fp16Ops_l82_12;
  wire                when_Fp16Ops_l84_12;
  wire                when_Fp16Ops_l86_12;
  reg        [15:0]   _zz_when_Fp16Ops_l80_57;
  wire                _zz_when_Fp16Ops_l80_58;
  wire       [31:0]   _zz_when_Fp16Ops_l400_15;
  wire                when_Fp16Ops_l380_5;
  wire       [15:0]   _zz_when_Fp16Ops_l331_40;
  wire                _zz_when_Fp16Ops_l406_30;
  wire       [15:0]   _zz_when_Fp16Ops_l331_41;
  wire       [7:0]    _zz_when_Fp16Ops_l331_42;
  wire                _zz_when_Fp16Ops_l331_43;
  wire       [7:0]    _zz_when_Fp16Ops_l331_44;
  wire       [3:0]    _zz_when_Fp16Ops_l331_45;
  wire                _zz_when_Fp16Ops_l331_46;
  wire       [3:0]    _zz_when_Fp16Ops_l331_47;
  reg        [2:0]    _zz_when_Fp16Ops_l406_31;
  wire                when_Fp16Ops_l331_5;
  wire                when_Fp16Ops_l333_5;
  wire                when_Fp16Ops_l335_5;
  wire                when_Fp16Ops_l337_5;
  wire       [3:0]    _zz_when_Fp16Ops_l406_32;
  wire       [4:0]    _zz_when_Fp16Ops_l406_33;
  wire       [5:0]    _zz_when_Fp16Ops_l406_34;
  wire       [31:0]   _zz_when_Fp16Ops_l400_16;
  wire       [10:0]   _zz_when_Fp16Ops_l400_17;
  wire                when_Fp16Ops_l400_5;
  wire       [6:0]    _zz_when_Fp16Ops_l406_35;
  reg        [9:0]    _zz_when_Fp16Ops_l80_59;
  wire                when_Fp16Ops_l406_5;
  wire                when_Fp16Ops_l409_5;
  wire       [15:0]   _zz_when_Fp16Ops_l80_60;
  wire       [15:0]   _zz_when_Fp16Ops_l80_61;
  reg        [15:0]   _zz_dequant_fp16_5;
  wire                _zz_dequant_fp16_5_1;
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
  reg        [9:0]    _zz_dequant_fp16_5_2;
  wire                when_Fp16Ops_l132_13;
  wire                when_Fp16Ops_l134_13;
  wire                when_Fp16Ops_l82_13;
  wire                when_Fp16Ops_l84_13;
  wire                when_Fp16Ops_l86_13;
  reg        [15:0]   _zz_when_Fp16Ops_l80_62;
  wire                _zz_when_Fp16Ops_l80_63;
  wire       [31:0]   _zz_when_Fp16Ops_l400_18;
  wire                when_Fp16Ops_l380_6;
  wire       [15:0]   _zz_when_Fp16Ops_l331_48;
  wire                _zz_when_Fp16Ops_l406_36;
  wire       [15:0]   _zz_when_Fp16Ops_l331_49;
  wire       [7:0]    _zz_when_Fp16Ops_l331_50;
  wire                _zz_when_Fp16Ops_l331_51;
  wire       [7:0]    _zz_when_Fp16Ops_l331_52;
  wire       [3:0]    _zz_when_Fp16Ops_l331_53;
  wire                _zz_when_Fp16Ops_l331_54;
  wire       [3:0]    _zz_when_Fp16Ops_l331_55;
  reg        [2:0]    _zz_when_Fp16Ops_l406_37;
  wire                when_Fp16Ops_l331_6;
  wire                when_Fp16Ops_l333_6;
  wire                when_Fp16Ops_l335_6;
  wire                when_Fp16Ops_l337_6;
  wire       [3:0]    _zz_when_Fp16Ops_l406_38;
  wire       [4:0]    _zz_when_Fp16Ops_l406_39;
  wire       [5:0]    _zz_when_Fp16Ops_l406_40;
  wire       [31:0]   _zz_when_Fp16Ops_l400_19;
  wire       [10:0]   _zz_when_Fp16Ops_l400_20;
  wire                when_Fp16Ops_l400_6;
  wire       [6:0]    _zz_when_Fp16Ops_l406_41;
  reg        [9:0]    _zz_when_Fp16Ops_l80_64;
  wire                when_Fp16Ops_l406_6;
  wire                when_Fp16Ops_l409_6;
  wire       [15:0]   _zz_when_Fp16Ops_l80_65;
  wire       [15:0]   _zz_when_Fp16Ops_l80_66;
  reg        [15:0]   _zz_dequant_fp16_6;
  wire                _zz_dequant_fp16_6_1;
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
  reg        [9:0]    _zz_dequant_fp16_6_2;
  wire                when_Fp16Ops_l132_14;
  wire                when_Fp16Ops_l134_14;
  wire                when_Fp16Ops_l82_14;
  wire                when_Fp16Ops_l84_14;
  wire                when_Fp16Ops_l86_14;
  reg        [15:0]   _zz_when_Fp16Ops_l80_67;
  wire                _zz_when_Fp16Ops_l80_68;
  wire       [31:0]   _zz_when_Fp16Ops_l400_21;
  wire                when_Fp16Ops_l380_7;
  wire       [15:0]   _zz_when_Fp16Ops_l331_56;
  wire                _zz_when_Fp16Ops_l406_42;
  wire       [15:0]   _zz_when_Fp16Ops_l331_57;
  wire       [7:0]    _zz_when_Fp16Ops_l331_58;
  wire                _zz_when_Fp16Ops_l331_59;
  wire       [7:0]    _zz_when_Fp16Ops_l331_60;
  wire       [3:0]    _zz_when_Fp16Ops_l331_61;
  wire                _zz_when_Fp16Ops_l331_62;
  wire       [3:0]    _zz_when_Fp16Ops_l331_63;
  reg        [2:0]    _zz_when_Fp16Ops_l406_43;
  wire                when_Fp16Ops_l331_7;
  wire                when_Fp16Ops_l333_7;
  wire                when_Fp16Ops_l335_7;
  wire                when_Fp16Ops_l337_7;
  wire       [3:0]    _zz_when_Fp16Ops_l406_44;
  wire       [4:0]    _zz_when_Fp16Ops_l406_45;
  wire       [5:0]    _zz_when_Fp16Ops_l406_46;
  wire       [31:0]   _zz_when_Fp16Ops_l400_22;
  wire       [10:0]   _zz_when_Fp16Ops_l400_23;
  wire                when_Fp16Ops_l400_7;
  wire       [6:0]    _zz_when_Fp16Ops_l406_47;
  reg        [9:0]    _zz_when_Fp16Ops_l80_69;
  wire                when_Fp16Ops_l406_7;
  wire                when_Fp16Ops_l409_7;
  wire       [15:0]   _zz_when_Fp16Ops_l80_70;
  wire       [15:0]   _zz_when_Fp16Ops_l80_71;
  reg        [15:0]   _zz_dequant_fp16_7;
  wire                _zz_dequant_fp16_7_1;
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
  reg        [9:0]    _zz_dequant_fp16_7_2;
  wire                when_Fp16Ops_l132_15;
  wire                when_Fp16Ops_l134_15;
  wire                when_Fp16Ops_l82_15;
  wire                when_Fp16Ops_l84_15;
  wire                when_Fp16Ops_l86_15;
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
  wire                when_MacArrayV1_l219;
  wire                when_MacArrayV1_l233;
  wire                when_MacArrayV1_l236;
  wire       [15:0]   _zz_when_Fp16Ops_l188_6;
  wire       [15:0]   _zz_when_Fp16Ops_l190_6;
  reg        [15:0]   _zz_accum_fp_0;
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
  reg        [9:0]    _zz_accum_fp_0_1;
  wire                when_Fp16Ops_l308_7;
  wire                when_Fp16Ops_l310_7;
  wire                when_Fp16Ops_l176_7;
  wire                when_Fp16Ops_l186_7;
  wire                when_MacArrayV1_l236_1;
  wire       [15:0]   _zz_when_Fp16Ops_l188_7;
  wire       [15:0]   _zz_when_Fp16Ops_l190_7;
  reg        [15:0]   _zz_accum_fp_1;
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
  reg        [9:0]    _zz_accum_fp_1_1;
  wire                when_Fp16Ops_l308_8;
  wire                when_Fp16Ops_l310_8;
  wire                when_Fp16Ops_l176_8;
  wire                when_Fp16Ops_l186_8;
  wire                when_MacArrayV1_l236_2;
  wire       [15:0]   _zz_when_Fp16Ops_l188_8;
  wire       [15:0]   _zz_when_Fp16Ops_l190_8;
  reg        [15:0]   _zz_accum_fp_2;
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
  reg        [9:0]    _zz_accum_fp_2_1;
  wire                when_Fp16Ops_l308_9;
  wire                when_Fp16Ops_l310_9;
  wire                when_Fp16Ops_l176_9;
  wire                when_Fp16Ops_l186_9;
  wire                when_MacArrayV1_l236_3;
  wire       [15:0]   _zz_when_Fp16Ops_l188_9;
  wire       [15:0]   _zz_when_Fp16Ops_l190_9;
  reg        [15:0]   _zz_accum_fp_3;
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
  reg        [9:0]    _zz_accum_fp_3_1;
  wire                when_Fp16Ops_l308_10;
  wire                when_Fp16Ops_l310_10;
  wire                when_Fp16Ops_l176_10;
  wire                when_Fp16Ops_l186_10;
  wire                when_MacArrayV1_l236_4;
  wire       [15:0]   _zz_when_Fp16Ops_l188_10;
  wire       [15:0]   _zz_when_Fp16Ops_l190_10;
  reg        [15:0]   _zz_accum_fp_4;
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
  reg        [9:0]    _zz_accum_fp_4_1;
  wire                when_Fp16Ops_l308_11;
  wire                when_Fp16Ops_l310_11;
  wire                when_Fp16Ops_l176_11;
  wire                when_Fp16Ops_l186_11;
  wire                when_MacArrayV1_l236_5;
  wire       [15:0]   _zz_when_Fp16Ops_l188_11;
  wire       [15:0]   _zz_when_Fp16Ops_l190_11;
  reg        [15:0]   _zz_accum_fp_5;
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
  reg        [9:0]    _zz_accum_fp_5_1;
  wire                when_Fp16Ops_l308_12;
  wire                when_Fp16Ops_l310_12;
  wire                when_Fp16Ops_l176_12;
  wire                when_Fp16Ops_l186_12;
  wire                when_MacArrayV1_l236_6;
  wire       [15:0]   _zz_when_Fp16Ops_l188_12;
  wire       [15:0]   _zz_when_Fp16Ops_l190_12;
  reg        [15:0]   _zz_accum_fp_6;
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
  reg        [9:0]    _zz_accum_fp_6_1;
  wire                when_Fp16Ops_l308_13;
  wire                when_Fp16Ops_l310_13;
  wire                when_Fp16Ops_l176_13;
  wire                when_Fp16Ops_l186_13;
  wire                when_MacArrayV1_l236_7;
  wire       [15:0]   _zz_when_Fp16Ops_l188_13;
  wire       [15:0]   _zz_when_Fp16Ops_l190_13;
  reg        [15:0]   _zz_accum_fp_7;
  wire                _zz_when_Fp16Ops_l177_28;
  wire                _zz_when_Fp16Ops_l177_29;
  wire       [4:0]    _zz_when_Fp16Ops_l217_55;
  wire       [4:0]    _zz_when_Fp16Ops_l217_56;
  wire                when_Fp16Ops_l188_14;
  wire                when_Fp16Ops_l190_14;
  wire                when_Fp16Ops_l182_14;
  wire                when_Fp16Ops_l184_14;
  wire                when_Fp16Ops_l174_14;
  wire                when_Fp16Ops_l177_14;
  wire       [10:0]   _zz_when_Fp16Ops_l228_55;
  wire       [10:0]   _zz_when_Fp16Ops_l228_56;
  wire                _zz_when_Fp16Ops_l228_57;
  wire                _zz_when_Fp16Ops_l228_58;
  wire       [4:0]    _zz_when_Fp16Ops_l217_57;
  wire       [4:0]    _zz_when_Fp16Ops_l217_58;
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
  wire       [7:0]    _zz_when_Fp16Ops_l308_13;
  reg        [9:0]    _zz_accum_fp_7_1;
  wire                when_Fp16Ops_l308_14;
  wire                when_Fp16Ops_l310_14;
  wire                when_Fp16Ops_l176_14;
  wire                when_Fp16Ops_l186_14;
  wire                when_MacArrayV1_l266;
  wire                when_MacArrayV1_l266_1;
  wire                when_MacArrayV1_l266_2;
  wire                when_MacArrayV1_l266_3;
  wire                when_MacArrayV1_l266_4;
  wire                when_MacArrayV1_l266_5;
  wire                when_MacArrayV1_l266_6;
  wire                when_MacArrayV1_l266_7;
  wire                when_MacArrayV1_l273;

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
  assign _zz__zz_when_Fp16Ops_l125_2 = {1'd0, _zz_when_Fp16Ops_l125};
  assign _zz__zz_when_Fp16Ops_l125_2_2 = _zz_when_Fp16Ops_l125_1;
  assign _zz__zz_when_Fp16Ops_l125_2_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_2_2};
  assign _zz__zz_when_Fp16Ops_l132 = ($signed(_zz__zz_when_Fp16Ops_l132_1) + $signed(_zz__zz_when_Fp16Ops_l132_9));
  assign _zz__zz_when_Fp16Ops_l132_1 = ($signed(_zz__zz_when_Fp16Ops_l132_2) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_2 = ($signed(_zz__zz_when_Fp16Ops_l132_3) + $signed(_zz__zz_when_Fp16Ops_l132_6));
  assign _zz__zz_when_Fp16Ops_l132_3 = _zz__zz_when_Fp16Ops_l132_4;
  assign _zz__zz_when_Fp16Ops_l132_5 = _zz_when_Fp16Ops_l80_2[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_4 = {3'd0, _zz__zz_when_Fp16Ops_l132_5};
  assign _zz__zz_when_Fp16Ops_l132_6 = _zz__zz_when_Fp16Ops_l132_7;
  assign _zz__zz_when_Fp16Ops_l132_8 = _zz_when_Fp16Ops_l80_3[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_7 = {3'd0, _zz__zz_when_Fp16Ops_l132_8};
  assign _zz__zz_when_Fp16Ops_l132_9 = _zz__zz_when_Fp16Ops_l132_10;
  assign _zz__zz_when_Fp16Ops_l132_11 = when_Fp16Ops_l112;
  assign _zz__zz_when_Fp16Ops_l132_10 = {7'd0, _zz__zz_when_Fp16Ops_l132_11};
  assign _zz__zz_when_Fp16Ops_l132_12 = _zz__zz_when_Fp16Ops_l132_13;
  assign _zz__zz_when_Fp16Ops_l132_14 = when_Fp16Ops_l125;
  assign _zz__zz_when_Fp16Ops_l132_13 = {7'd0, _zz__zz_when_Fp16Ops_l132_14};
  assign _zz__zz_fp_products_0 = _zz_when_Fp16Ops_l132[4 : 0];
  assign _zz__zz_when_Fp16Ops_l125_5 = {1'd0, _zz_when_Fp16Ops_l125_3};
  assign _zz__zz_when_Fp16Ops_l125_5_2 = _zz_when_Fp16Ops_l125_4;
  assign _zz__zz_when_Fp16Ops_l125_5_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_5_2};
  assign _zz__zz_when_Fp16Ops_l132_1_1 = ($signed(_zz__zz_when_Fp16Ops_l132_1_2) + $signed(_zz__zz_when_Fp16Ops_l132_1_10));
  assign _zz__zz_when_Fp16Ops_l132_1_2 = ($signed(_zz__zz_when_Fp16Ops_l132_1_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_1_3 = ($signed(_zz__zz_when_Fp16Ops_l132_1_4) + $signed(_zz__zz_when_Fp16Ops_l132_1_7));
  assign _zz__zz_when_Fp16Ops_l132_1_4 = _zz__zz_when_Fp16Ops_l132_1_5;
  assign _zz__zz_when_Fp16Ops_l132_1_6 = _zz_when_Fp16Ops_l80_6[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_1_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_1_6};
  assign _zz__zz_when_Fp16Ops_l132_1_7 = _zz__zz_when_Fp16Ops_l132_1_8;
  assign _zz__zz_when_Fp16Ops_l132_1_9 = _zz_when_Fp16Ops_l80_7[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_1_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_1_9};
  assign _zz__zz_when_Fp16Ops_l132_1_10 = _zz__zz_when_Fp16Ops_l132_1_11;
  assign _zz__zz_when_Fp16Ops_l132_1_12 = when_Fp16Ops_l112_1;
  assign _zz__zz_when_Fp16Ops_l132_1_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_1_12};
  assign _zz__zz_when_Fp16Ops_l132_1_13 = _zz__zz_when_Fp16Ops_l132_1_14;
  assign _zz__zz_when_Fp16Ops_l132_1_15 = when_Fp16Ops_l125_1;
  assign _zz__zz_when_Fp16Ops_l132_1_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_1_15};
  assign _zz__zz_fp_products_1 = _zz_when_Fp16Ops_l132_1[4 : 0];
  assign _zz__zz_when_Fp16Ops_l125_8 = {1'd0, _zz_when_Fp16Ops_l125_6};
  assign _zz__zz_when_Fp16Ops_l125_8_2 = _zz_when_Fp16Ops_l125_7;
  assign _zz__zz_when_Fp16Ops_l125_8_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_8_2};
  assign _zz__zz_when_Fp16Ops_l132_2_1 = ($signed(_zz__zz_when_Fp16Ops_l132_2_2) + $signed(_zz__zz_when_Fp16Ops_l132_2_10));
  assign _zz__zz_when_Fp16Ops_l132_2_2 = ($signed(_zz__zz_when_Fp16Ops_l132_2_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_2_3 = ($signed(_zz__zz_when_Fp16Ops_l132_2_4) + $signed(_zz__zz_when_Fp16Ops_l132_2_7));
  assign _zz__zz_when_Fp16Ops_l132_2_4 = _zz__zz_when_Fp16Ops_l132_2_5;
  assign _zz__zz_when_Fp16Ops_l132_2_6 = _zz_when_Fp16Ops_l80_10[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_2_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_2_6};
  assign _zz__zz_when_Fp16Ops_l132_2_7 = _zz__zz_when_Fp16Ops_l132_2_8;
  assign _zz__zz_when_Fp16Ops_l132_2_9 = _zz_when_Fp16Ops_l80_11[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_2_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_2_9};
  assign _zz__zz_when_Fp16Ops_l132_2_10 = _zz__zz_when_Fp16Ops_l132_2_11;
  assign _zz__zz_when_Fp16Ops_l132_2_12 = when_Fp16Ops_l112_2;
  assign _zz__zz_when_Fp16Ops_l132_2_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_2_12};
  assign _zz__zz_when_Fp16Ops_l132_2_13 = _zz__zz_when_Fp16Ops_l132_2_14;
  assign _zz__zz_when_Fp16Ops_l132_2_15 = when_Fp16Ops_l125_2;
  assign _zz__zz_when_Fp16Ops_l132_2_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_2_15};
  assign _zz__zz_fp_products_2 = _zz_when_Fp16Ops_l132_2[4 : 0];
  assign _zz__zz_when_Fp16Ops_l125_11 = {1'd0, _zz_when_Fp16Ops_l125_9};
  assign _zz__zz_when_Fp16Ops_l125_11_2 = _zz_when_Fp16Ops_l125_10;
  assign _zz__zz_when_Fp16Ops_l125_11_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_11_2};
  assign _zz__zz_when_Fp16Ops_l132_3_1 = ($signed(_zz__zz_when_Fp16Ops_l132_3_2) + $signed(_zz__zz_when_Fp16Ops_l132_3_10));
  assign _zz__zz_when_Fp16Ops_l132_3_2 = ($signed(_zz__zz_when_Fp16Ops_l132_3_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_3_3 = ($signed(_zz__zz_when_Fp16Ops_l132_3_4) + $signed(_zz__zz_when_Fp16Ops_l132_3_7));
  assign _zz__zz_when_Fp16Ops_l132_3_4 = _zz__zz_when_Fp16Ops_l132_3_5;
  assign _zz__zz_when_Fp16Ops_l132_3_6 = _zz_when_Fp16Ops_l80_14[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_3_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_3_6};
  assign _zz__zz_when_Fp16Ops_l132_3_7 = _zz__zz_when_Fp16Ops_l132_3_8;
  assign _zz__zz_when_Fp16Ops_l132_3_9 = _zz_when_Fp16Ops_l80_15[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_3_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_3_9};
  assign _zz__zz_when_Fp16Ops_l132_3_10 = _zz__zz_when_Fp16Ops_l132_3_11;
  assign _zz__zz_when_Fp16Ops_l132_3_12 = when_Fp16Ops_l112_3;
  assign _zz__zz_when_Fp16Ops_l132_3_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_3_12};
  assign _zz__zz_when_Fp16Ops_l132_3_13 = _zz__zz_when_Fp16Ops_l132_3_14;
  assign _zz__zz_when_Fp16Ops_l132_3_15 = when_Fp16Ops_l125_3;
  assign _zz__zz_when_Fp16Ops_l132_3_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_3_15};
  assign _zz__zz_fp_products_3 = _zz_when_Fp16Ops_l132_3[4 : 0];
  assign _zz__zz_when_Fp16Ops_l125_14 = {1'd0, _zz_when_Fp16Ops_l125_12};
  assign _zz__zz_when_Fp16Ops_l125_14_2 = _zz_when_Fp16Ops_l125_13;
  assign _zz__zz_when_Fp16Ops_l125_14_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_14_2};
  assign _zz__zz_when_Fp16Ops_l132_4_1 = ($signed(_zz__zz_when_Fp16Ops_l132_4_2) + $signed(_zz__zz_when_Fp16Ops_l132_4_10));
  assign _zz__zz_when_Fp16Ops_l132_4_2 = ($signed(_zz__zz_when_Fp16Ops_l132_4_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_4_3 = ($signed(_zz__zz_when_Fp16Ops_l132_4_4) + $signed(_zz__zz_when_Fp16Ops_l132_4_7));
  assign _zz__zz_when_Fp16Ops_l132_4_4 = _zz__zz_when_Fp16Ops_l132_4_5;
  assign _zz__zz_when_Fp16Ops_l132_4_6 = _zz_when_Fp16Ops_l80_18[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_4_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_4_6};
  assign _zz__zz_when_Fp16Ops_l132_4_7 = _zz__zz_when_Fp16Ops_l132_4_8;
  assign _zz__zz_when_Fp16Ops_l132_4_9 = _zz_when_Fp16Ops_l80_19[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_4_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_4_9};
  assign _zz__zz_when_Fp16Ops_l132_4_10 = _zz__zz_when_Fp16Ops_l132_4_11;
  assign _zz__zz_when_Fp16Ops_l132_4_12 = when_Fp16Ops_l112_4;
  assign _zz__zz_when_Fp16Ops_l132_4_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_4_12};
  assign _zz__zz_when_Fp16Ops_l132_4_13 = _zz__zz_when_Fp16Ops_l132_4_14;
  assign _zz__zz_when_Fp16Ops_l132_4_15 = when_Fp16Ops_l125_4;
  assign _zz__zz_when_Fp16Ops_l132_4_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_4_15};
  assign _zz__zz_fp_products_4 = _zz_when_Fp16Ops_l132_4[4 : 0];
  assign _zz__zz_when_Fp16Ops_l125_17 = {1'd0, _zz_when_Fp16Ops_l125_15};
  assign _zz__zz_when_Fp16Ops_l125_17_2 = _zz_when_Fp16Ops_l125_16;
  assign _zz__zz_when_Fp16Ops_l125_17_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_17_2};
  assign _zz__zz_when_Fp16Ops_l132_5_1 = ($signed(_zz__zz_when_Fp16Ops_l132_5_2) + $signed(_zz__zz_when_Fp16Ops_l132_5_10));
  assign _zz__zz_when_Fp16Ops_l132_5_2 = ($signed(_zz__zz_when_Fp16Ops_l132_5_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_5_3 = ($signed(_zz__zz_when_Fp16Ops_l132_5_4) + $signed(_zz__zz_when_Fp16Ops_l132_5_7));
  assign _zz__zz_when_Fp16Ops_l132_5_4 = _zz__zz_when_Fp16Ops_l132_5_5;
  assign _zz__zz_when_Fp16Ops_l132_5_6 = _zz_when_Fp16Ops_l80_22[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_5_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_5_6};
  assign _zz__zz_when_Fp16Ops_l132_5_7 = _zz__zz_when_Fp16Ops_l132_5_8;
  assign _zz__zz_when_Fp16Ops_l132_5_9 = _zz_when_Fp16Ops_l80_23[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_5_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_5_9};
  assign _zz__zz_when_Fp16Ops_l132_5_10 = _zz__zz_when_Fp16Ops_l132_5_11;
  assign _zz__zz_when_Fp16Ops_l132_5_12 = when_Fp16Ops_l112_5;
  assign _zz__zz_when_Fp16Ops_l132_5_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_5_12};
  assign _zz__zz_when_Fp16Ops_l132_5_13 = _zz__zz_when_Fp16Ops_l132_5_14;
  assign _zz__zz_when_Fp16Ops_l132_5_15 = when_Fp16Ops_l125_5;
  assign _zz__zz_when_Fp16Ops_l132_5_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_5_15};
  assign _zz__zz_fp_products_5 = _zz_when_Fp16Ops_l132_5[4 : 0];
  assign _zz__zz_when_Fp16Ops_l125_20 = {1'd0, _zz_when_Fp16Ops_l125_18};
  assign _zz__zz_when_Fp16Ops_l125_20_2 = _zz_when_Fp16Ops_l125_19;
  assign _zz__zz_when_Fp16Ops_l125_20_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_20_2};
  assign _zz__zz_when_Fp16Ops_l132_6_1 = ($signed(_zz__zz_when_Fp16Ops_l132_6_2) + $signed(_zz__zz_when_Fp16Ops_l132_6_10));
  assign _zz__zz_when_Fp16Ops_l132_6_2 = ($signed(_zz__zz_when_Fp16Ops_l132_6_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_6_3 = ($signed(_zz__zz_when_Fp16Ops_l132_6_4) + $signed(_zz__zz_when_Fp16Ops_l132_6_7));
  assign _zz__zz_when_Fp16Ops_l132_6_4 = _zz__zz_when_Fp16Ops_l132_6_5;
  assign _zz__zz_when_Fp16Ops_l132_6_6 = _zz_when_Fp16Ops_l80_26[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_6_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_6_6};
  assign _zz__zz_when_Fp16Ops_l132_6_7 = _zz__zz_when_Fp16Ops_l132_6_8;
  assign _zz__zz_when_Fp16Ops_l132_6_9 = _zz_when_Fp16Ops_l80_27[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_6_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_6_9};
  assign _zz__zz_when_Fp16Ops_l132_6_10 = _zz__zz_when_Fp16Ops_l132_6_11;
  assign _zz__zz_when_Fp16Ops_l132_6_12 = when_Fp16Ops_l112_6;
  assign _zz__zz_when_Fp16Ops_l132_6_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_6_12};
  assign _zz__zz_when_Fp16Ops_l132_6_13 = _zz__zz_when_Fp16Ops_l132_6_14;
  assign _zz__zz_when_Fp16Ops_l132_6_15 = when_Fp16Ops_l125_6;
  assign _zz__zz_when_Fp16Ops_l132_6_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_6_15};
  assign _zz__zz_fp_products_6 = _zz_when_Fp16Ops_l132_6[4 : 0];
  assign _zz__zz_when_Fp16Ops_l125_23 = {1'd0, _zz_when_Fp16Ops_l125_21};
  assign _zz__zz_when_Fp16Ops_l125_23_2 = _zz_when_Fp16Ops_l125_22;
  assign _zz__zz_when_Fp16Ops_l125_23_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_23_2};
  assign _zz__zz_when_Fp16Ops_l132_7_1 = ($signed(_zz__zz_when_Fp16Ops_l132_7_2) + $signed(_zz__zz_when_Fp16Ops_l132_7_10));
  assign _zz__zz_when_Fp16Ops_l132_7_2 = ($signed(_zz__zz_when_Fp16Ops_l132_7_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_7_3 = ($signed(_zz__zz_when_Fp16Ops_l132_7_4) + $signed(_zz__zz_when_Fp16Ops_l132_7_7));
  assign _zz__zz_when_Fp16Ops_l132_7_4 = _zz__zz_when_Fp16Ops_l132_7_5;
  assign _zz__zz_when_Fp16Ops_l132_7_6 = _zz_when_Fp16Ops_l80_30[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_7_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_7_6};
  assign _zz__zz_when_Fp16Ops_l132_7_7 = _zz__zz_when_Fp16Ops_l132_7_8;
  assign _zz__zz_when_Fp16Ops_l132_7_9 = _zz_when_Fp16Ops_l80_31[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_7_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_7_9};
  assign _zz__zz_when_Fp16Ops_l132_7_10 = _zz__zz_when_Fp16Ops_l132_7_11;
  assign _zz__zz_when_Fp16Ops_l132_7_12 = when_Fp16Ops_l112_7;
  assign _zz__zz_when_Fp16Ops_l132_7_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_7_12};
  assign _zz__zz_when_Fp16Ops_l132_7_13 = _zz__zz_when_Fp16Ops_l132_7_14;
  assign _zz__zz_when_Fp16Ops_l132_7_15 = when_Fp16Ops_l125_7;
  assign _zz__zz_when_Fp16Ops_l132_7_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_7_15};
  assign _zz__zz_fp_products_7 = _zz_when_Fp16Ops_l132_7[4 : 0];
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
  assign _zz__zz_fp_sum_l0_0 = _zz_when_Fp16Ops_l308[4 : 0];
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
  assign _zz__zz_fp_sum_l0_1 = _zz_when_Fp16Ops_l308_1[4 : 0];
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
  assign _zz__zz_fp_sum_l0_2 = _zz_when_Fp16Ops_l308_2[4 : 0];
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
  assign _zz__zz_fp_sum_l0_3 = _zz_when_Fp16Ops_l308_3[4 : 0];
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
  assign _zz__zz_fp_sum_l1_0 = _zz_when_Fp16Ops_l308_4[4 : 0];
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
  assign _zz__zz_fp_sum_l1_1 = _zz_when_Fp16Ops_l308_5[4 : 0];
  assign _zz__zz_when_Fp16Ops_l236_20 = {1'd0, _zz_when_Fp16Ops_l236_18};
  assign _zz__zz_when_Fp16Ops_l236_20_1 = {1'd0, _zz_when_Fp16Ops_l236_19};
  assign _zz__zz_when_Fp16Ops_l236_20_2 = {1'd0, _zz_when_Fp16Ops_l236_18};
  assign _zz__zz_when_Fp16Ops_l236_20_3 = {1'd0, _zz_when_Fp16Ops_l236_19};
  assign _zz__zz_when_Fp16Ops_l302_13_1 = _zz_when_Fp16Ops_l302_12[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_13 = {1'd0, _zz__zz_when_Fp16Ops_l302_13_1};
  assign _zz__zz_when_Fp16Ops_l302_13_3 = _zz_when_Fp16Ops_l302_12[1];
  assign _zz__zz_when_Fp16Ops_l302_13_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_13_3};
  assign _zz__zz_fp_dot_result_4 = ($signed(_zz__zz_fp_dot_result_4_1) - $signed(8'h0c));
  assign _zz__zz_fp_dot_result_4_1 = ($signed(_zz__zz_fp_dot_result_4_2) + $signed(_zz__zz_fp_dot_result_4_4));
  assign _zz__zz_fp_dot_result_4_2 = _zz__zz_fp_dot_result_4_3;
  assign _zz__zz_fp_dot_result_4_3 = {3'd0, _zz_fp_dot_result_3};
  assign _zz__zz_fp_dot_result_4_4 = _zz__zz_fp_dot_result_4_5;
  assign _zz__zz_fp_dot_result_4_5 = {4'd0, switch_Fp16Ops_l276_6};
  assign _zz__zz_fp_dot_result_4_6 = _zz__zz_fp_dot_result_4_7;
  assign _zz__zz_fp_dot_result_4_8 = when_Fp16Ops_l302_6;
  assign _zz__zz_fp_dot_result_4_7 = {7'd0, _zz__zz_fp_dot_result_4_8};
  assign _zz_fp_dot_result_6 = _zz_fp_dot_result_4[4 : 0];
  assign _zz__zz_when_Fp16Ops_l400 = (- accum_int_0);
  assign _zz__zz_when_Fp16Ops_l406_2 = (4'b0100 + _zz__zz_when_Fp16Ops_l406_2_1);
  assign _zz__zz_when_Fp16Ops_l406_2_1 = {1'd0, _zz_when_Fp16Ops_l406_1};
  assign _zz__zz_when_Fp16Ops_l406_2_2 = {1'd0, _zz_when_Fp16Ops_l406_1};
  assign _zz__zz_when_Fp16Ops_l406_3 = (5'h08 + _zz__zz_when_Fp16Ops_l406_3_1);
  assign _zz__zz_when_Fp16Ops_l406_3_1 = {1'd0, _zz_when_Fp16Ops_l406_2};
  assign _zz__zz_when_Fp16Ops_l406_3_2 = {1'd0, _zz_when_Fp16Ops_l406_2};
  assign _zz__zz_when_Fp16Ops_l406_4 = (6'h10 + _zz__zz_when_Fp16Ops_l406_4_1);
  assign _zz__zz_when_Fp16Ops_l406_4_1 = {1'd0, _zz_when_Fp16Ops_l406_3};
  assign _zz__zz_when_Fp16Ops_l406_4_2 = {1'd0, _zz_when_Fp16Ops_l406_3};
  assign _zz__zz_when_Fp16Ops_l400_2_1 = _zz_when_Fp16Ops_l400_1[30 : 21];
  assign _zz__zz_when_Fp16Ops_l400_2 = {1'd0, _zz__zz_when_Fp16Ops_l400_2_1};
  assign _zz__zz_when_Fp16Ops_l400_2_3 = _zz_when_Fp16Ops_l400_1[20];
  assign _zz__zz_when_Fp16Ops_l400_2_2 = {10'd0, _zz__zz_when_Fp16Ops_l400_2_3};
  assign _zz__zz_when_Fp16Ops_l406_5 = (7'h2e - _zz__zz_when_Fp16Ops_l406_5_1);
  assign _zz__zz_when_Fp16Ops_l406_5_1 = {1'd0, _zz_when_Fp16Ops_l406_4};
  assign _zz__zz_when_Fp16Ops_l406_5_3 = when_Fp16Ops_l400;
  assign _zz__zz_when_Fp16Ops_l406_5_2 = {6'd0, _zz__zz_when_Fp16Ops_l406_5_3};
  assign _zz__zz_when_Fp16Ops_l125_26 = {1'd0, _zz_when_Fp16Ops_l125_24};
  assign _zz__zz_when_Fp16Ops_l125_26_2 = _zz_when_Fp16Ops_l125_25;
  assign _zz__zz_when_Fp16Ops_l125_26_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_26_2};
  assign _zz__zz_when_Fp16Ops_l132_8_1 = ($signed(_zz__zz_when_Fp16Ops_l132_8_2) + $signed(_zz__zz_when_Fp16Ops_l132_8_10));
  assign _zz__zz_when_Fp16Ops_l132_8_2 = ($signed(_zz__zz_when_Fp16Ops_l132_8_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_8_3 = ($signed(_zz__zz_when_Fp16Ops_l132_8_4) + $signed(_zz__zz_when_Fp16Ops_l132_8_7));
  assign _zz__zz_when_Fp16Ops_l132_8_4 = _zz__zz_when_Fp16Ops_l132_8_5;
  assign _zz__zz_when_Fp16Ops_l132_8_6 = _zz_when_Fp16Ops_l80_35[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_8_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_8_6};
  assign _zz__zz_when_Fp16Ops_l132_8_7 = _zz__zz_when_Fp16Ops_l132_8_8;
  assign _zz__zz_when_Fp16Ops_l132_8_9 = _zz_when_Fp16Ops_l80_36[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_8_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_8_9};
  assign _zz__zz_when_Fp16Ops_l132_8_10 = _zz__zz_when_Fp16Ops_l132_8_11;
  assign _zz__zz_when_Fp16Ops_l132_8_12 = when_Fp16Ops_l112_8;
  assign _zz__zz_when_Fp16Ops_l132_8_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_8_12};
  assign _zz__zz_when_Fp16Ops_l132_8_13 = _zz__zz_when_Fp16Ops_l132_8_14;
  assign _zz__zz_when_Fp16Ops_l132_8_15 = when_Fp16Ops_l125_8;
  assign _zz__zz_when_Fp16Ops_l132_8_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_8_15};
  assign _zz__zz_dequant_fp16_0 = _zz_when_Fp16Ops_l132_8[4 : 0];
  assign _zz__zz_when_Fp16Ops_l400_3 = (- accum_int_1);
  assign _zz__zz_when_Fp16Ops_l406_8 = (4'b0100 + _zz__zz_when_Fp16Ops_l406_8_1);
  assign _zz__zz_when_Fp16Ops_l406_8_1 = {1'd0, _zz_when_Fp16Ops_l406_7};
  assign _zz__zz_when_Fp16Ops_l406_8_2 = {1'd0, _zz_when_Fp16Ops_l406_7};
  assign _zz__zz_when_Fp16Ops_l406_9 = (5'h08 + _zz__zz_when_Fp16Ops_l406_9_1);
  assign _zz__zz_when_Fp16Ops_l406_9_1 = {1'd0, _zz_when_Fp16Ops_l406_8};
  assign _zz__zz_when_Fp16Ops_l406_9_2 = {1'd0, _zz_when_Fp16Ops_l406_8};
  assign _zz__zz_when_Fp16Ops_l406_10 = (6'h10 + _zz__zz_when_Fp16Ops_l406_10_1);
  assign _zz__zz_when_Fp16Ops_l406_10_1 = {1'd0, _zz_when_Fp16Ops_l406_9};
  assign _zz__zz_when_Fp16Ops_l406_10_2 = {1'd0, _zz_when_Fp16Ops_l406_9};
  assign _zz__zz_when_Fp16Ops_l400_5_1 = _zz_when_Fp16Ops_l400_4[30 : 21];
  assign _zz__zz_when_Fp16Ops_l400_5 = {1'd0, _zz__zz_when_Fp16Ops_l400_5_1};
  assign _zz__zz_when_Fp16Ops_l400_5_3 = _zz_when_Fp16Ops_l400_4[20];
  assign _zz__zz_when_Fp16Ops_l400_5_2 = {10'd0, _zz__zz_when_Fp16Ops_l400_5_3};
  assign _zz__zz_when_Fp16Ops_l406_11 = (7'h2e - _zz__zz_when_Fp16Ops_l406_11_1);
  assign _zz__zz_when_Fp16Ops_l406_11_1 = {1'd0, _zz_when_Fp16Ops_l406_10};
  assign _zz__zz_when_Fp16Ops_l406_11_3 = when_Fp16Ops_l400_1;
  assign _zz__zz_when_Fp16Ops_l406_11_2 = {6'd0, _zz__zz_when_Fp16Ops_l406_11_3};
  assign _zz__zz_when_Fp16Ops_l125_29 = {1'd0, _zz_when_Fp16Ops_l125_27};
  assign _zz__zz_when_Fp16Ops_l125_29_2 = _zz_when_Fp16Ops_l125_28;
  assign _zz__zz_when_Fp16Ops_l125_29_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_29_2};
  assign _zz__zz_when_Fp16Ops_l132_9_1 = ($signed(_zz__zz_when_Fp16Ops_l132_9_2) + $signed(_zz__zz_when_Fp16Ops_l132_9_10));
  assign _zz__zz_when_Fp16Ops_l132_9_2 = ($signed(_zz__zz_when_Fp16Ops_l132_9_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_9_3 = ($signed(_zz__zz_when_Fp16Ops_l132_9_4) + $signed(_zz__zz_when_Fp16Ops_l132_9_7));
  assign _zz__zz_when_Fp16Ops_l132_9_4 = _zz__zz_when_Fp16Ops_l132_9_5;
  assign _zz__zz_when_Fp16Ops_l132_9_6 = _zz_when_Fp16Ops_l80_40[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_9_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_9_6};
  assign _zz__zz_when_Fp16Ops_l132_9_7 = _zz__zz_when_Fp16Ops_l132_9_8;
  assign _zz__zz_when_Fp16Ops_l132_9_9 = _zz_when_Fp16Ops_l80_41[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_9_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_9_9};
  assign _zz__zz_when_Fp16Ops_l132_9_10 = _zz__zz_when_Fp16Ops_l132_9_11;
  assign _zz__zz_when_Fp16Ops_l132_9_12 = when_Fp16Ops_l112_9;
  assign _zz__zz_when_Fp16Ops_l132_9_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_9_12};
  assign _zz__zz_when_Fp16Ops_l132_9_13 = _zz__zz_when_Fp16Ops_l132_9_14;
  assign _zz__zz_when_Fp16Ops_l132_9_15 = when_Fp16Ops_l125_9;
  assign _zz__zz_when_Fp16Ops_l132_9_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_9_15};
  assign _zz__zz_dequant_fp16_1 = _zz_when_Fp16Ops_l132_9[4 : 0];
  assign _zz__zz_when_Fp16Ops_l400_6 = (- accum_int_2);
  assign _zz__zz_when_Fp16Ops_l406_14 = (4'b0100 + _zz__zz_when_Fp16Ops_l406_14_1);
  assign _zz__zz_when_Fp16Ops_l406_14_1 = {1'd0, _zz_when_Fp16Ops_l406_13};
  assign _zz__zz_when_Fp16Ops_l406_14_2 = {1'd0, _zz_when_Fp16Ops_l406_13};
  assign _zz__zz_when_Fp16Ops_l406_15 = (5'h08 + _zz__zz_when_Fp16Ops_l406_15_1);
  assign _zz__zz_when_Fp16Ops_l406_15_1 = {1'd0, _zz_when_Fp16Ops_l406_14};
  assign _zz__zz_when_Fp16Ops_l406_15_2 = {1'd0, _zz_when_Fp16Ops_l406_14};
  assign _zz__zz_when_Fp16Ops_l406_16 = (6'h10 + _zz__zz_when_Fp16Ops_l406_16_1);
  assign _zz__zz_when_Fp16Ops_l406_16_1 = {1'd0, _zz_when_Fp16Ops_l406_15};
  assign _zz__zz_when_Fp16Ops_l406_16_2 = {1'd0, _zz_when_Fp16Ops_l406_15};
  assign _zz__zz_when_Fp16Ops_l400_8_1 = _zz_when_Fp16Ops_l400_7[30 : 21];
  assign _zz__zz_when_Fp16Ops_l400_8 = {1'd0, _zz__zz_when_Fp16Ops_l400_8_1};
  assign _zz__zz_when_Fp16Ops_l400_8_3 = _zz_when_Fp16Ops_l400_7[20];
  assign _zz__zz_when_Fp16Ops_l400_8_2 = {10'd0, _zz__zz_when_Fp16Ops_l400_8_3};
  assign _zz__zz_when_Fp16Ops_l406_17 = (7'h2e - _zz__zz_when_Fp16Ops_l406_17_1);
  assign _zz__zz_when_Fp16Ops_l406_17_1 = {1'd0, _zz_when_Fp16Ops_l406_16};
  assign _zz__zz_when_Fp16Ops_l406_17_3 = when_Fp16Ops_l400_2;
  assign _zz__zz_when_Fp16Ops_l406_17_2 = {6'd0, _zz__zz_when_Fp16Ops_l406_17_3};
  assign _zz__zz_when_Fp16Ops_l125_32 = {1'd0, _zz_when_Fp16Ops_l125_30};
  assign _zz__zz_when_Fp16Ops_l125_32_2 = _zz_when_Fp16Ops_l125_31;
  assign _zz__zz_when_Fp16Ops_l125_32_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_32_2};
  assign _zz__zz_when_Fp16Ops_l132_10_1 = ($signed(_zz__zz_when_Fp16Ops_l132_10_2) + $signed(_zz__zz_when_Fp16Ops_l132_10_10));
  assign _zz__zz_when_Fp16Ops_l132_10_2 = ($signed(_zz__zz_when_Fp16Ops_l132_10_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_10_3 = ($signed(_zz__zz_when_Fp16Ops_l132_10_4) + $signed(_zz__zz_when_Fp16Ops_l132_10_7));
  assign _zz__zz_when_Fp16Ops_l132_10_4 = _zz__zz_when_Fp16Ops_l132_10_5;
  assign _zz__zz_when_Fp16Ops_l132_10_6 = _zz_when_Fp16Ops_l80_45[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_10_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_10_6};
  assign _zz__zz_when_Fp16Ops_l132_10_7 = _zz__zz_when_Fp16Ops_l132_10_8;
  assign _zz__zz_when_Fp16Ops_l132_10_9 = _zz_when_Fp16Ops_l80_46[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_10_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_10_9};
  assign _zz__zz_when_Fp16Ops_l132_10_10 = _zz__zz_when_Fp16Ops_l132_10_11;
  assign _zz__zz_when_Fp16Ops_l132_10_12 = when_Fp16Ops_l112_10;
  assign _zz__zz_when_Fp16Ops_l132_10_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_10_12};
  assign _zz__zz_when_Fp16Ops_l132_10_13 = _zz__zz_when_Fp16Ops_l132_10_14;
  assign _zz__zz_when_Fp16Ops_l132_10_15 = when_Fp16Ops_l125_10;
  assign _zz__zz_when_Fp16Ops_l132_10_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_10_15};
  assign _zz__zz_dequant_fp16_2 = _zz_when_Fp16Ops_l132_10[4 : 0];
  assign _zz__zz_when_Fp16Ops_l400_9 = (- accum_int_3);
  assign _zz__zz_when_Fp16Ops_l406_20 = (4'b0100 + _zz__zz_when_Fp16Ops_l406_20_1);
  assign _zz__zz_when_Fp16Ops_l406_20_1 = {1'd0, _zz_when_Fp16Ops_l406_19};
  assign _zz__zz_when_Fp16Ops_l406_20_2 = {1'd0, _zz_when_Fp16Ops_l406_19};
  assign _zz__zz_when_Fp16Ops_l406_21 = (5'h08 + _zz__zz_when_Fp16Ops_l406_21_1);
  assign _zz__zz_when_Fp16Ops_l406_21_1 = {1'd0, _zz_when_Fp16Ops_l406_20};
  assign _zz__zz_when_Fp16Ops_l406_21_2 = {1'd0, _zz_when_Fp16Ops_l406_20};
  assign _zz__zz_when_Fp16Ops_l406_22 = (6'h10 + _zz__zz_when_Fp16Ops_l406_22_1);
  assign _zz__zz_when_Fp16Ops_l406_22_1 = {1'd0, _zz_when_Fp16Ops_l406_21};
  assign _zz__zz_when_Fp16Ops_l406_22_2 = {1'd0, _zz_when_Fp16Ops_l406_21};
  assign _zz__zz_when_Fp16Ops_l400_11_1 = _zz_when_Fp16Ops_l400_10[30 : 21];
  assign _zz__zz_when_Fp16Ops_l400_11 = {1'd0, _zz__zz_when_Fp16Ops_l400_11_1};
  assign _zz__zz_when_Fp16Ops_l400_11_3 = _zz_when_Fp16Ops_l400_10[20];
  assign _zz__zz_when_Fp16Ops_l400_11_2 = {10'd0, _zz__zz_when_Fp16Ops_l400_11_3};
  assign _zz__zz_when_Fp16Ops_l406_23 = (7'h2e - _zz__zz_when_Fp16Ops_l406_23_1);
  assign _zz__zz_when_Fp16Ops_l406_23_1 = {1'd0, _zz_when_Fp16Ops_l406_22};
  assign _zz__zz_when_Fp16Ops_l406_23_3 = when_Fp16Ops_l400_3;
  assign _zz__zz_when_Fp16Ops_l406_23_2 = {6'd0, _zz__zz_when_Fp16Ops_l406_23_3};
  assign _zz__zz_when_Fp16Ops_l125_35 = {1'd0, _zz_when_Fp16Ops_l125_33};
  assign _zz__zz_when_Fp16Ops_l125_35_2 = _zz_when_Fp16Ops_l125_34;
  assign _zz__zz_when_Fp16Ops_l125_35_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_35_2};
  assign _zz__zz_when_Fp16Ops_l132_11_1 = ($signed(_zz__zz_when_Fp16Ops_l132_11_2) + $signed(_zz__zz_when_Fp16Ops_l132_11_10));
  assign _zz__zz_when_Fp16Ops_l132_11_2 = ($signed(_zz__zz_when_Fp16Ops_l132_11_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_11_3 = ($signed(_zz__zz_when_Fp16Ops_l132_11_4) + $signed(_zz__zz_when_Fp16Ops_l132_11_7));
  assign _zz__zz_when_Fp16Ops_l132_11_4 = _zz__zz_when_Fp16Ops_l132_11_5;
  assign _zz__zz_when_Fp16Ops_l132_11_6 = _zz_when_Fp16Ops_l80_50[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_11_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_11_6};
  assign _zz__zz_when_Fp16Ops_l132_11_7 = _zz__zz_when_Fp16Ops_l132_11_8;
  assign _zz__zz_when_Fp16Ops_l132_11_9 = _zz_when_Fp16Ops_l80_51[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_11_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_11_9};
  assign _zz__zz_when_Fp16Ops_l132_11_10 = _zz__zz_when_Fp16Ops_l132_11_11;
  assign _zz__zz_when_Fp16Ops_l132_11_12 = when_Fp16Ops_l112_11;
  assign _zz__zz_when_Fp16Ops_l132_11_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_11_12};
  assign _zz__zz_when_Fp16Ops_l132_11_13 = _zz__zz_when_Fp16Ops_l132_11_14;
  assign _zz__zz_when_Fp16Ops_l132_11_15 = when_Fp16Ops_l125_11;
  assign _zz__zz_when_Fp16Ops_l132_11_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_11_15};
  assign _zz__zz_dequant_fp16_3 = _zz_when_Fp16Ops_l132_11[4 : 0];
  assign _zz__zz_when_Fp16Ops_l400_12 = (- accum_int_4);
  assign _zz__zz_when_Fp16Ops_l406_26 = (4'b0100 + _zz__zz_when_Fp16Ops_l406_26_1);
  assign _zz__zz_when_Fp16Ops_l406_26_1 = {1'd0, _zz_when_Fp16Ops_l406_25};
  assign _zz__zz_when_Fp16Ops_l406_26_2 = {1'd0, _zz_when_Fp16Ops_l406_25};
  assign _zz__zz_when_Fp16Ops_l406_27 = (5'h08 + _zz__zz_when_Fp16Ops_l406_27_1);
  assign _zz__zz_when_Fp16Ops_l406_27_1 = {1'd0, _zz_when_Fp16Ops_l406_26};
  assign _zz__zz_when_Fp16Ops_l406_27_2 = {1'd0, _zz_when_Fp16Ops_l406_26};
  assign _zz__zz_when_Fp16Ops_l406_28 = (6'h10 + _zz__zz_when_Fp16Ops_l406_28_1);
  assign _zz__zz_when_Fp16Ops_l406_28_1 = {1'd0, _zz_when_Fp16Ops_l406_27};
  assign _zz__zz_when_Fp16Ops_l406_28_2 = {1'd0, _zz_when_Fp16Ops_l406_27};
  assign _zz__zz_when_Fp16Ops_l400_14_1 = _zz_when_Fp16Ops_l400_13[30 : 21];
  assign _zz__zz_when_Fp16Ops_l400_14 = {1'd0, _zz__zz_when_Fp16Ops_l400_14_1};
  assign _zz__zz_when_Fp16Ops_l400_14_3 = _zz_when_Fp16Ops_l400_13[20];
  assign _zz__zz_when_Fp16Ops_l400_14_2 = {10'd0, _zz__zz_when_Fp16Ops_l400_14_3};
  assign _zz__zz_when_Fp16Ops_l406_29 = (7'h2e - _zz__zz_when_Fp16Ops_l406_29_1);
  assign _zz__zz_when_Fp16Ops_l406_29_1 = {1'd0, _zz_when_Fp16Ops_l406_28};
  assign _zz__zz_when_Fp16Ops_l406_29_3 = when_Fp16Ops_l400_4;
  assign _zz__zz_when_Fp16Ops_l406_29_2 = {6'd0, _zz__zz_when_Fp16Ops_l406_29_3};
  assign _zz__zz_when_Fp16Ops_l125_38 = {1'd0, _zz_when_Fp16Ops_l125_36};
  assign _zz__zz_when_Fp16Ops_l125_38_2 = _zz_when_Fp16Ops_l125_37;
  assign _zz__zz_when_Fp16Ops_l125_38_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_38_2};
  assign _zz__zz_when_Fp16Ops_l132_12_1 = ($signed(_zz__zz_when_Fp16Ops_l132_12_2) + $signed(_zz__zz_when_Fp16Ops_l132_12_10));
  assign _zz__zz_when_Fp16Ops_l132_12_2 = ($signed(_zz__zz_when_Fp16Ops_l132_12_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_12_3 = ($signed(_zz__zz_when_Fp16Ops_l132_12_4) + $signed(_zz__zz_when_Fp16Ops_l132_12_7));
  assign _zz__zz_when_Fp16Ops_l132_12_4 = _zz__zz_when_Fp16Ops_l132_12_5;
  assign _zz__zz_when_Fp16Ops_l132_12_6 = _zz_when_Fp16Ops_l80_55[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_12_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_12_6};
  assign _zz__zz_when_Fp16Ops_l132_12_7 = _zz__zz_when_Fp16Ops_l132_12_8;
  assign _zz__zz_when_Fp16Ops_l132_12_9 = _zz_when_Fp16Ops_l80_56[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_12_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_12_9};
  assign _zz__zz_when_Fp16Ops_l132_12_10 = _zz__zz_when_Fp16Ops_l132_12_11;
  assign _zz__zz_when_Fp16Ops_l132_12_12 = when_Fp16Ops_l112_12;
  assign _zz__zz_when_Fp16Ops_l132_12_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_12_12};
  assign _zz__zz_when_Fp16Ops_l132_12_13 = _zz__zz_when_Fp16Ops_l132_12_14;
  assign _zz__zz_when_Fp16Ops_l132_12_15 = when_Fp16Ops_l125_12;
  assign _zz__zz_when_Fp16Ops_l132_12_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_12_15};
  assign _zz__zz_dequant_fp16_4 = _zz_when_Fp16Ops_l132_12[4 : 0];
  assign _zz__zz_when_Fp16Ops_l400_15 = (- accum_int_5);
  assign _zz__zz_when_Fp16Ops_l406_32 = (4'b0100 + _zz__zz_when_Fp16Ops_l406_32_1);
  assign _zz__zz_when_Fp16Ops_l406_32_1 = {1'd0, _zz_when_Fp16Ops_l406_31};
  assign _zz__zz_when_Fp16Ops_l406_32_2 = {1'd0, _zz_when_Fp16Ops_l406_31};
  assign _zz__zz_when_Fp16Ops_l406_33 = (5'h08 + _zz__zz_when_Fp16Ops_l406_33_1);
  assign _zz__zz_when_Fp16Ops_l406_33_1 = {1'd0, _zz_when_Fp16Ops_l406_32};
  assign _zz__zz_when_Fp16Ops_l406_33_2 = {1'd0, _zz_when_Fp16Ops_l406_32};
  assign _zz__zz_when_Fp16Ops_l406_34 = (6'h10 + _zz__zz_when_Fp16Ops_l406_34_1);
  assign _zz__zz_when_Fp16Ops_l406_34_1 = {1'd0, _zz_when_Fp16Ops_l406_33};
  assign _zz__zz_when_Fp16Ops_l406_34_2 = {1'd0, _zz_when_Fp16Ops_l406_33};
  assign _zz__zz_when_Fp16Ops_l400_17_1 = _zz_when_Fp16Ops_l400_16[30 : 21];
  assign _zz__zz_when_Fp16Ops_l400_17 = {1'd0, _zz__zz_when_Fp16Ops_l400_17_1};
  assign _zz__zz_when_Fp16Ops_l400_17_3 = _zz_when_Fp16Ops_l400_16[20];
  assign _zz__zz_when_Fp16Ops_l400_17_2 = {10'd0, _zz__zz_when_Fp16Ops_l400_17_3};
  assign _zz__zz_when_Fp16Ops_l406_35 = (7'h2e - _zz__zz_when_Fp16Ops_l406_35_1);
  assign _zz__zz_when_Fp16Ops_l406_35_1 = {1'd0, _zz_when_Fp16Ops_l406_34};
  assign _zz__zz_when_Fp16Ops_l406_35_3 = when_Fp16Ops_l400_5;
  assign _zz__zz_when_Fp16Ops_l406_35_2 = {6'd0, _zz__zz_when_Fp16Ops_l406_35_3};
  assign _zz__zz_when_Fp16Ops_l125_41 = {1'd0, _zz_when_Fp16Ops_l125_39};
  assign _zz__zz_when_Fp16Ops_l125_41_2 = _zz_when_Fp16Ops_l125_40;
  assign _zz__zz_when_Fp16Ops_l125_41_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_41_2};
  assign _zz__zz_when_Fp16Ops_l132_13_1 = ($signed(_zz__zz_when_Fp16Ops_l132_13_2) + $signed(_zz__zz_when_Fp16Ops_l132_13_10));
  assign _zz__zz_when_Fp16Ops_l132_13_2 = ($signed(_zz__zz_when_Fp16Ops_l132_13_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_13_3 = ($signed(_zz__zz_when_Fp16Ops_l132_13_4) + $signed(_zz__zz_when_Fp16Ops_l132_13_7));
  assign _zz__zz_when_Fp16Ops_l132_13_4 = _zz__zz_when_Fp16Ops_l132_13_5;
  assign _zz__zz_when_Fp16Ops_l132_13_6 = _zz_when_Fp16Ops_l80_60[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_13_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_13_6};
  assign _zz__zz_when_Fp16Ops_l132_13_7 = _zz__zz_when_Fp16Ops_l132_13_8;
  assign _zz__zz_when_Fp16Ops_l132_13_9 = _zz_when_Fp16Ops_l80_61[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_13_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_13_9};
  assign _zz__zz_when_Fp16Ops_l132_13_10 = _zz__zz_when_Fp16Ops_l132_13_11;
  assign _zz__zz_when_Fp16Ops_l132_13_12 = when_Fp16Ops_l112_13;
  assign _zz__zz_when_Fp16Ops_l132_13_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_13_12};
  assign _zz__zz_when_Fp16Ops_l132_13_13 = _zz__zz_when_Fp16Ops_l132_13_14;
  assign _zz__zz_when_Fp16Ops_l132_13_15 = when_Fp16Ops_l125_13;
  assign _zz__zz_when_Fp16Ops_l132_13_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_13_15};
  assign _zz__zz_dequant_fp16_5 = _zz_when_Fp16Ops_l132_13[4 : 0];
  assign _zz__zz_when_Fp16Ops_l400_18 = (- accum_int_6);
  assign _zz__zz_when_Fp16Ops_l406_38 = (4'b0100 + _zz__zz_when_Fp16Ops_l406_38_1);
  assign _zz__zz_when_Fp16Ops_l406_38_1 = {1'd0, _zz_when_Fp16Ops_l406_37};
  assign _zz__zz_when_Fp16Ops_l406_38_2 = {1'd0, _zz_when_Fp16Ops_l406_37};
  assign _zz__zz_when_Fp16Ops_l406_39 = (5'h08 + _zz__zz_when_Fp16Ops_l406_39_1);
  assign _zz__zz_when_Fp16Ops_l406_39_1 = {1'd0, _zz_when_Fp16Ops_l406_38};
  assign _zz__zz_when_Fp16Ops_l406_39_2 = {1'd0, _zz_when_Fp16Ops_l406_38};
  assign _zz__zz_when_Fp16Ops_l406_40 = (6'h10 + _zz__zz_when_Fp16Ops_l406_40_1);
  assign _zz__zz_when_Fp16Ops_l406_40_1 = {1'd0, _zz_when_Fp16Ops_l406_39};
  assign _zz__zz_when_Fp16Ops_l406_40_2 = {1'd0, _zz_when_Fp16Ops_l406_39};
  assign _zz__zz_when_Fp16Ops_l400_20_1 = _zz_when_Fp16Ops_l400_19[30 : 21];
  assign _zz__zz_when_Fp16Ops_l400_20 = {1'd0, _zz__zz_when_Fp16Ops_l400_20_1};
  assign _zz__zz_when_Fp16Ops_l400_20_3 = _zz_when_Fp16Ops_l400_19[20];
  assign _zz__zz_when_Fp16Ops_l400_20_2 = {10'd0, _zz__zz_when_Fp16Ops_l400_20_3};
  assign _zz__zz_when_Fp16Ops_l406_41 = (7'h2e - _zz__zz_when_Fp16Ops_l406_41_1);
  assign _zz__zz_when_Fp16Ops_l406_41_1 = {1'd0, _zz_when_Fp16Ops_l406_40};
  assign _zz__zz_when_Fp16Ops_l406_41_3 = when_Fp16Ops_l400_6;
  assign _zz__zz_when_Fp16Ops_l406_41_2 = {6'd0, _zz__zz_when_Fp16Ops_l406_41_3};
  assign _zz__zz_when_Fp16Ops_l125_44 = {1'd0, _zz_when_Fp16Ops_l125_42};
  assign _zz__zz_when_Fp16Ops_l125_44_2 = _zz_when_Fp16Ops_l125_43;
  assign _zz__zz_when_Fp16Ops_l125_44_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_44_2};
  assign _zz__zz_when_Fp16Ops_l132_14_1 = ($signed(_zz__zz_when_Fp16Ops_l132_14_2) + $signed(_zz__zz_when_Fp16Ops_l132_14_10));
  assign _zz__zz_when_Fp16Ops_l132_14_2 = ($signed(_zz__zz_when_Fp16Ops_l132_14_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_14_3 = ($signed(_zz__zz_when_Fp16Ops_l132_14_4) + $signed(_zz__zz_when_Fp16Ops_l132_14_7));
  assign _zz__zz_when_Fp16Ops_l132_14_4 = _zz__zz_when_Fp16Ops_l132_14_5;
  assign _zz__zz_when_Fp16Ops_l132_14_6 = _zz_when_Fp16Ops_l80_65[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_14_5 = {3'd0, _zz__zz_when_Fp16Ops_l132_14_6};
  assign _zz__zz_when_Fp16Ops_l132_14_7 = _zz__zz_when_Fp16Ops_l132_14_8;
  assign _zz__zz_when_Fp16Ops_l132_14_9 = _zz_when_Fp16Ops_l80_66[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_14_8 = {3'd0, _zz__zz_when_Fp16Ops_l132_14_9};
  assign _zz__zz_when_Fp16Ops_l132_14_10 = _zz__zz_when_Fp16Ops_l132_14_11;
  assign _zz__zz_when_Fp16Ops_l132_14_12 = when_Fp16Ops_l112_14;
  assign _zz__zz_when_Fp16Ops_l132_14_11 = {7'd0, _zz__zz_when_Fp16Ops_l132_14_12};
  assign _zz__zz_when_Fp16Ops_l132_14_13 = _zz__zz_when_Fp16Ops_l132_14_14;
  assign _zz__zz_when_Fp16Ops_l132_14_15 = when_Fp16Ops_l125_14;
  assign _zz__zz_when_Fp16Ops_l132_14_14 = {7'd0, _zz__zz_when_Fp16Ops_l132_14_15};
  assign _zz__zz_dequant_fp16_6 = _zz_when_Fp16Ops_l132_14[4 : 0];
  assign _zz__zz_when_Fp16Ops_l400_21 = (- accum_int_7);
  assign _zz__zz_when_Fp16Ops_l406_44 = (4'b0100 + _zz__zz_when_Fp16Ops_l406_44_1);
  assign _zz__zz_when_Fp16Ops_l406_44_1 = {1'd0, _zz_when_Fp16Ops_l406_43};
  assign _zz__zz_when_Fp16Ops_l406_44_2 = {1'd0, _zz_when_Fp16Ops_l406_43};
  assign _zz__zz_when_Fp16Ops_l406_45 = (5'h08 + _zz__zz_when_Fp16Ops_l406_45_1);
  assign _zz__zz_when_Fp16Ops_l406_45_1 = {1'd0, _zz_when_Fp16Ops_l406_44};
  assign _zz__zz_when_Fp16Ops_l406_45_2 = {1'd0, _zz_when_Fp16Ops_l406_44};
  assign _zz__zz_when_Fp16Ops_l406_46 = (6'h10 + _zz__zz_when_Fp16Ops_l406_46_1);
  assign _zz__zz_when_Fp16Ops_l406_46_1 = {1'd0, _zz_when_Fp16Ops_l406_45};
  assign _zz__zz_when_Fp16Ops_l406_46_2 = {1'd0, _zz_when_Fp16Ops_l406_45};
  assign _zz__zz_when_Fp16Ops_l400_23_1 = _zz_when_Fp16Ops_l400_22[30 : 21];
  assign _zz__zz_when_Fp16Ops_l400_23 = {1'd0, _zz__zz_when_Fp16Ops_l400_23_1};
  assign _zz__zz_when_Fp16Ops_l400_23_3 = _zz_when_Fp16Ops_l400_22[20];
  assign _zz__zz_when_Fp16Ops_l400_23_2 = {10'd0, _zz__zz_when_Fp16Ops_l400_23_3};
  assign _zz__zz_when_Fp16Ops_l406_47 = (7'h2e - _zz__zz_when_Fp16Ops_l406_47_1);
  assign _zz__zz_when_Fp16Ops_l406_47_1 = {1'd0, _zz_when_Fp16Ops_l406_46};
  assign _zz__zz_when_Fp16Ops_l406_47_3 = when_Fp16Ops_l400_7;
  assign _zz__zz_when_Fp16Ops_l406_47_2 = {6'd0, _zz__zz_when_Fp16Ops_l406_47_3};
  assign _zz__zz_when_Fp16Ops_l125_47 = {1'd0, _zz_when_Fp16Ops_l125_45};
  assign _zz__zz_when_Fp16Ops_l125_47_2 = _zz_when_Fp16Ops_l125_46;
  assign _zz__zz_when_Fp16Ops_l125_47_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_47_2};
  assign _zz__zz_when_Fp16Ops_l132_15 = ($signed(_zz__zz_when_Fp16Ops_l132_15_1) + $signed(_zz__zz_when_Fp16Ops_l132_15_9));
  assign _zz__zz_when_Fp16Ops_l132_15_1 = ($signed(_zz__zz_when_Fp16Ops_l132_15_2) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l132_15_2 = ($signed(_zz__zz_when_Fp16Ops_l132_15_3) + $signed(_zz__zz_when_Fp16Ops_l132_15_6));
  assign _zz__zz_when_Fp16Ops_l132_15_3 = _zz__zz_when_Fp16Ops_l132_15_4;
  assign _zz__zz_when_Fp16Ops_l132_15_5 = _zz_when_Fp16Ops_l80_70[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_15_4 = {3'd0, _zz__zz_when_Fp16Ops_l132_15_5};
  assign _zz__zz_when_Fp16Ops_l132_15_6 = _zz__zz_when_Fp16Ops_l132_15_7;
  assign _zz__zz_when_Fp16Ops_l132_15_8 = _zz_when_Fp16Ops_l80_71[14 : 10];
  assign _zz__zz_when_Fp16Ops_l132_15_7 = {3'd0, _zz__zz_when_Fp16Ops_l132_15_8};
  assign _zz__zz_when_Fp16Ops_l132_15_9 = _zz__zz_when_Fp16Ops_l132_15_10;
  assign _zz__zz_when_Fp16Ops_l132_15_11 = when_Fp16Ops_l112_15;
  assign _zz__zz_when_Fp16Ops_l132_15_10 = {7'd0, _zz__zz_when_Fp16Ops_l132_15_11};
  assign _zz__zz_when_Fp16Ops_l132_15_12 = _zz__zz_when_Fp16Ops_l132_15_13;
  assign _zz__zz_when_Fp16Ops_l132_15_14 = when_Fp16Ops_l125_15;
  assign _zz__zz_when_Fp16Ops_l132_15_13 = {7'd0, _zz__zz_when_Fp16Ops_l132_15_14};
  assign _zz__zz_dequant_fp16_7 = _zz_when_Fp16Ops_l132_15[4 : 0];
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
  assign _zz__zz_accum_fp_0 = _zz_when_Fp16Ops_l308_6[4 : 0];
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
  assign _zz__zz_accum_fp_1 = _zz_when_Fp16Ops_l308_7[4 : 0];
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
  assign _zz__zz_accum_fp_2 = _zz_when_Fp16Ops_l308_8[4 : 0];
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
  assign _zz__zz_accum_fp_3 = _zz_when_Fp16Ops_l308_9[4 : 0];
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
  assign _zz__zz_accum_fp_4 = _zz_when_Fp16Ops_l308_10[4 : 0];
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
  assign _zz__zz_accum_fp_5 = _zz_when_Fp16Ops_l308_11[4 : 0];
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
  assign _zz__zz_accum_fp_6 = _zz_when_Fp16Ops_l308_12[4 : 0];
  assign _zz__zz_when_Fp16Ops_l236_44 = {1'd0, _zz_when_Fp16Ops_l236_42};
  assign _zz__zz_when_Fp16Ops_l236_44_1 = {1'd0, _zz_when_Fp16Ops_l236_43};
  assign _zz__zz_when_Fp16Ops_l236_44_2 = {1'd0, _zz_when_Fp16Ops_l236_42};
  assign _zz__zz_when_Fp16Ops_l236_44_3 = {1'd0, _zz_when_Fp16Ops_l236_43};
  assign _zz__zz_when_Fp16Ops_l302_29_1 = _zz_when_Fp16Ops_l302_28[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_29 = {1'd0, _zz__zz_when_Fp16Ops_l302_29_1};
  assign _zz__zz_when_Fp16Ops_l302_29_3 = _zz_when_Fp16Ops_l302_28[1];
  assign _zz__zz_when_Fp16Ops_l302_29_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_29_3};
  assign _zz__zz_when_Fp16Ops_l308_13 = ($signed(_zz__zz_when_Fp16Ops_l308_13_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l308_13_1 = ($signed(_zz__zz_when_Fp16Ops_l308_13_2) + $signed(_zz__zz_when_Fp16Ops_l308_13_4));
  assign _zz__zz_when_Fp16Ops_l308_13_2 = _zz__zz_when_Fp16Ops_l308_13_3;
  assign _zz__zz_when_Fp16Ops_l308_13_3 = {3'd0, _zz_when_Fp16Ops_l217_57};
  assign _zz__zz_when_Fp16Ops_l308_13_4 = _zz__zz_when_Fp16Ops_l308_13_5;
  assign _zz__zz_when_Fp16Ops_l308_13_5 = {4'd0, switch_Fp16Ops_l276_14};
  assign _zz__zz_when_Fp16Ops_l308_13_6 = _zz__zz_when_Fp16Ops_l308_13_7;
  assign _zz__zz_when_Fp16Ops_l308_13_8 = when_Fp16Ops_l302_14;
  assign _zz__zz_when_Fp16Ops_l308_13_7 = {7'd0, _zz__zz_when_Fp16Ops_l308_13_8};
  assign _zz__zz_accum_fp_7 = _zz_when_Fp16Ops_l308_13[4 : 0];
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
  assign _zz_when_Fp16Ops_l80 = lat_weights[15 : 0];
  assign _zz_when_Fp16Ops_l80_1 = lat_acts[15 : 0];
  assign _zz_when_Fp16Ops_l80_2 = (((_zz_when_Fp16Ops_l80[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80[15],15'h0} : _zz_when_Fp16Ops_l80);
  assign _zz_when_Fp16Ops_l80_3 = (((_zz_when_Fp16Ops_l80_1[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_1[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_1[15],15'h0} : _zz_when_Fp16Ops_l80_1);
  assign _zz_fp_products_0_1 = (_zz_when_Fp16Ops_l80_2[15] ^ _zz_when_Fp16Ops_l80_3[15]);
  assign _zz_when_Fp16Ops_l82 = (_zz_when_Fp16Ops_l80_2[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_1 = (_zz_when_Fp16Ops_l80_3[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_2 = ((_zz_when_Fp16Ops_l80_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_2[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_3 = ((_zz_when_Fp16Ops_l80_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80 = (((_zz_when_Fp16Ops_l80_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_2[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_3[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80) begin
      _zz_fp_products_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82) begin
        _zz_fp_products_0 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84) begin
          _zz_fp_products_0 = {{_zz_fp_products_0_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86) begin
            _zz_fp_products_0 = {_zz_fp_products_0_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132) begin
              _zz_fp_products_0 = {{_zz_fp_products_0_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134) begin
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

  assign _zz_when_Fp16Ops_l112 = ({1'b1,_zz_when_Fp16Ops_l80_2[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_3[9 : 0]});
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
      _zz_fp_products_0_2 = 10'h0;
    end else begin
      _zz_fp_products_0_2 = _zz_when_Fp16Ops_l125_2[9 : 0];
    end
  end

  assign when_Fp16Ops_l132 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132));
  assign when_Fp16Ops_l134 = ($signed(_zz_when_Fp16Ops_l132) <= $signed(8'h0));
  assign when_Fp16Ops_l82 = ((_zz_when_Fp16Ops_l82_2 && _zz_when_Fp16Ops_l82_1) || (_zz_when_Fp16Ops_l82 && _zz_when_Fp16Ops_l82_3));
  assign when_Fp16Ops_l84 = (_zz_when_Fp16Ops_l82_2 || _zz_when_Fp16Ops_l82_3);
  assign when_Fp16Ops_l86 = (_zz_when_Fp16Ops_l82 || _zz_when_Fp16Ops_l82_1);
  assign fp_products_0 = _zz_fp_products_0;
  assign _zz_when_Fp16Ops_l80_4 = lat_weights[31 : 16];
  assign _zz_when_Fp16Ops_l80_5 = lat_acts[31 : 16];
  assign _zz_when_Fp16Ops_l80_6 = (((_zz_when_Fp16Ops_l80_4[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_4[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_4[15],15'h0} : _zz_when_Fp16Ops_l80_4);
  assign _zz_when_Fp16Ops_l80_7 = (((_zz_when_Fp16Ops_l80_5[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_5[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_5[15],15'h0} : _zz_when_Fp16Ops_l80_5);
  assign _zz_fp_products_1_1 = (_zz_when_Fp16Ops_l80_6[15] ^ _zz_when_Fp16Ops_l80_7[15]);
  assign _zz_when_Fp16Ops_l82_4 = (_zz_when_Fp16Ops_l80_6[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_5 = (_zz_when_Fp16Ops_l80_7[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_6 = ((_zz_when_Fp16Ops_l80_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_6[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_7 = ((_zz_when_Fp16Ops_l80_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_1 = (((_zz_when_Fp16Ops_l80_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_6[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_7[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_1) begin
      _zz_fp_products_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_1) begin
        _zz_fp_products_1 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_1) begin
          _zz_fp_products_1 = {{_zz_fp_products_1_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_1) begin
            _zz_fp_products_1 = {_zz_fp_products_1_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_1) begin
              _zz_fp_products_1 = {{_zz_fp_products_1_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_1) begin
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

  assign _zz_when_Fp16Ops_l112_1 = ({1'b1,_zz_when_Fp16Ops_l80_6[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_7[9 : 0]});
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
      _zz_fp_products_1_2 = 10'h0;
    end else begin
      _zz_fp_products_1_2 = _zz_when_Fp16Ops_l125_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_1 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_1));
  assign when_Fp16Ops_l134_1 = ($signed(_zz_when_Fp16Ops_l132_1) <= $signed(8'h0));
  assign when_Fp16Ops_l82_1 = ((_zz_when_Fp16Ops_l82_6 && _zz_when_Fp16Ops_l82_5) || (_zz_when_Fp16Ops_l82_4 && _zz_when_Fp16Ops_l82_7));
  assign when_Fp16Ops_l84_1 = (_zz_when_Fp16Ops_l82_6 || _zz_when_Fp16Ops_l82_7);
  assign when_Fp16Ops_l86_1 = (_zz_when_Fp16Ops_l82_4 || _zz_when_Fp16Ops_l82_5);
  assign fp_products_1 = _zz_fp_products_1;
  assign _zz_when_Fp16Ops_l80_8 = lat_weights[47 : 32];
  assign _zz_when_Fp16Ops_l80_9 = lat_acts[47 : 32];
  assign _zz_when_Fp16Ops_l80_10 = (((_zz_when_Fp16Ops_l80_8[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_8[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_8[15],15'h0} : _zz_when_Fp16Ops_l80_8);
  assign _zz_when_Fp16Ops_l80_11 = (((_zz_when_Fp16Ops_l80_9[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_9[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_9[15],15'h0} : _zz_when_Fp16Ops_l80_9);
  assign _zz_fp_products_2_1 = (_zz_when_Fp16Ops_l80_10[15] ^ _zz_when_Fp16Ops_l80_11[15]);
  assign _zz_when_Fp16Ops_l82_8 = (_zz_when_Fp16Ops_l80_10[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_9 = (_zz_when_Fp16Ops_l80_11[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_10 = ((_zz_when_Fp16Ops_l80_10[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_10[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_11 = ((_zz_when_Fp16Ops_l80_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_11[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_2 = (((_zz_when_Fp16Ops_l80_10[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_10[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_11[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_2) begin
      _zz_fp_products_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_2) begin
        _zz_fp_products_2 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_2) begin
          _zz_fp_products_2 = {{_zz_fp_products_2_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_2) begin
            _zz_fp_products_2 = {_zz_fp_products_2_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_2) begin
              _zz_fp_products_2 = {{_zz_fp_products_2_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_2) begin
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

  assign _zz_when_Fp16Ops_l112_2 = ({1'b1,_zz_when_Fp16Ops_l80_10[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_11[9 : 0]});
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
      _zz_fp_products_2_2 = 10'h0;
    end else begin
      _zz_fp_products_2_2 = _zz_when_Fp16Ops_l125_8[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_2 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_2));
  assign when_Fp16Ops_l134_2 = ($signed(_zz_when_Fp16Ops_l132_2) <= $signed(8'h0));
  assign when_Fp16Ops_l82_2 = ((_zz_when_Fp16Ops_l82_10 && _zz_when_Fp16Ops_l82_9) || (_zz_when_Fp16Ops_l82_8 && _zz_when_Fp16Ops_l82_11));
  assign when_Fp16Ops_l84_2 = (_zz_when_Fp16Ops_l82_10 || _zz_when_Fp16Ops_l82_11);
  assign when_Fp16Ops_l86_2 = (_zz_when_Fp16Ops_l82_8 || _zz_when_Fp16Ops_l82_9);
  assign fp_products_2 = _zz_fp_products_2;
  assign _zz_when_Fp16Ops_l80_12 = lat_weights[63 : 48];
  assign _zz_when_Fp16Ops_l80_13 = lat_acts[63 : 48];
  assign _zz_when_Fp16Ops_l80_14 = (((_zz_when_Fp16Ops_l80_12[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_12[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_12[15],15'h0} : _zz_when_Fp16Ops_l80_12);
  assign _zz_when_Fp16Ops_l80_15 = (((_zz_when_Fp16Ops_l80_13[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_13[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_13[15],15'h0} : _zz_when_Fp16Ops_l80_13);
  assign _zz_fp_products_3_1 = (_zz_when_Fp16Ops_l80_14[15] ^ _zz_when_Fp16Ops_l80_15[15]);
  assign _zz_when_Fp16Ops_l82_12 = (_zz_when_Fp16Ops_l80_14[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_13 = (_zz_when_Fp16Ops_l80_15[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_14 = ((_zz_when_Fp16Ops_l80_14[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_14[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_15 = ((_zz_when_Fp16Ops_l80_15[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_15[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_3 = (((_zz_when_Fp16Ops_l80_14[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_14[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_15[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_15[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_3) begin
      _zz_fp_products_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_3) begin
        _zz_fp_products_3 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_3) begin
          _zz_fp_products_3 = {{_zz_fp_products_3_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_3) begin
            _zz_fp_products_3 = {_zz_fp_products_3_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_3) begin
              _zz_fp_products_3 = {{_zz_fp_products_3_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_3) begin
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

  assign _zz_when_Fp16Ops_l112_3 = ({1'b1,_zz_when_Fp16Ops_l80_14[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_15[9 : 0]});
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
      _zz_fp_products_3_2 = 10'h0;
    end else begin
      _zz_fp_products_3_2 = _zz_when_Fp16Ops_l125_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_3 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_3));
  assign when_Fp16Ops_l134_3 = ($signed(_zz_when_Fp16Ops_l132_3) <= $signed(8'h0));
  assign when_Fp16Ops_l82_3 = ((_zz_when_Fp16Ops_l82_14 && _zz_when_Fp16Ops_l82_13) || (_zz_when_Fp16Ops_l82_12 && _zz_when_Fp16Ops_l82_15));
  assign when_Fp16Ops_l84_3 = (_zz_when_Fp16Ops_l82_14 || _zz_when_Fp16Ops_l82_15);
  assign when_Fp16Ops_l86_3 = (_zz_when_Fp16Ops_l82_12 || _zz_when_Fp16Ops_l82_13);
  assign fp_products_3 = _zz_fp_products_3;
  assign _zz_when_Fp16Ops_l80_16 = lat_weights[79 : 64];
  assign _zz_when_Fp16Ops_l80_17 = lat_acts[79 : 64];
  assign _zz_when_Fp16Ops_l80_18 = (((_zz_when_Fp16Ops_l80_16[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_16[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_16[15],15'h0} : _zz_when_Fp16Ops_l80_16);
  assign _zz_when_Fp16Ops_l80_19 = (((_zz_when_Fp16Ops_l80_17[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_17[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_17[15],15'h0} : _zz_when_Fp16Ops_l80_17);
  assign _zz_fp_products_4_1 = (_zz_when_Fp16Ops_l80_18[15] ^ _zz_when_Fp16Ops_l80_19[15]);
  assign _zz_when_Fp16Ops_l82_16 = (_zz_when_Fp16Ops_l80_18[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_17 = (_zz_when_Fp16Ops_l80_19[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_18 = ((_zz_when_Fp16Ops_l80_18[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_18[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_19 = ((_zz_when_Fp16Ops_l80_19[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_19[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_4 = (((_zz_when_Fp16Ops_l80_18[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_18[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_19[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_19[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_4) begin
      _zz_fp_products_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_4) begin
        _zz_fp_products_4 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_4) begin
          _zz_fp_products_4 = {{_zz_fp_products_4_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_4) begin
            _zz_fp_products_4 = {_zz_fp_products_4_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_4) begin
              _zz_fp_products_4 = {{_zz_fp_products_4_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_4) begin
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

  assign _zz_when_Fp16Ops_l112_4 = ({1'b1,_zz_when_Fp16Ops_l80_18[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_19[9 : 0]});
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
      _zz_fp_products_4_2 = 10'h0;
    end else begin
      _zz_fp_products_4_2 = _zz_when_Fp16Ops_l125_14[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_4 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_4));
  assign when_Fp16Ops_l134_4 = ($signed(_zz_when_Fp16Ops_l132_4) <= $signed(8'h0));
  assign when_Fp16Ops_l82_4 = ((_zz_when_Fp16Ops_l82_18 && _zz_when_Fp16Ops_l82_17) || (_zz_when_Fp16Ops_l82_16 && _zz_when_Fp16Ops_l82_19));
  assign when_Fp16Ops_l84_4 = (_zz_when_Fp16Ops_l82_18 || _zz_when_Fp16Ops_l82_19);
  assign when_Fp16Ops_l86_4 = (_zz_when_Fp16Ops_l82_16 || _zz_when_Fp16Ops_l82_17);
  assign fp_products_4 = _zz_fp_products_4;
  assign _zz_when_Fp16Ops_l80_20 = lat_weights[95 : 80];
  assign _zz_when_Fp16Ops_l80_21 = lat_acts[95 : 80];
  assign _zz_when_Fp16Ops_l80_22 = (((_zz_when_Fp16Ops_l80_20[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_20[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_20[15],15'h0} : _zz_when_Fp16Ops_l80_20);
  assign _zz_when_Fp16Ops_l80_23 = (((_zz_when_Fp16Ops_l80_21[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_21[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_21[15],15'h0} : _zz_when_Fp16Ops_l80_21);
  assign _zz_fp_products_5_1 = (_zz_when_Fp16Ops_l80_22[15] ^ _zz_when_Fp16Ops_l80_23[15]);
  assign _zz_when_Fp16Ops_l82_20 = (_zz_when_Fp16Ops_l80_22[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_21 = (_zz_when_Fp16Ops_l80_23[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_22 = ((_zz_when_Fp16Ops_l80_22[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_22[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_23 = ((_zz_when_Fp16Ops_l80_23[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_23[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_5 = (((_zz_when_Fp16Ops_l80_22[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_22[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_23[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_23[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_5) begin
      _zz_fp_products_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_5) begin
        _zz_fp_products_5 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_5) begin
          _zz_fp_products_5 = {{_zz_fp_products_5_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_5) begin
            _zz_fp_products_5 = {_zz_fp_products_5_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_5) begin
              _zz_fp_products_5 = {{_zz_fp_products_5_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_5) begin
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

  assign _zz_when_Fp16Ops_l112_5 = ({1'b1,_zz_when_Fp16Ops_l80_22[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_23[9 : 0]});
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
      _zz_fp_products_5_2 = 10'h0;
    end else begin
      _zz_fp_products_5_2 = _zz_when_Fp16Ops_l125_17[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_5 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_5));
  assign when_Fp16Ops_l134_5 = ($signed(_zz_when_Fp16Ops_l132_5) <= $signed(8'h0));
  assign when_Fp16Ops_l82_5 = ((_zz_when_Fp16Ops_l82_22 && _zz_when_Fp16Ops_l82_21) || (_zz_when_Fp16Ops_l82_20 && _zz_when_Fp16Ops_l82_23));
  assign when_Fp16Ops_l84_5 = (_zz_when_Fp16Ops_l82_22 || _zz_when_Fp16Ops_l82_23);
  assign when_Fp16Ops_l86_5 = (_zz_when_Fp16Ops_l82_20 || _zz_when_Fp16Ops_l82_21);
  assign fp_products_5 = _zz_fp_products_5;
  assign _zz_when_Fp16Ops_l80_24 = lat_weights[111 : 96];
  assign _zz_when_Fp16Ops_l80_25 = lat_acts[111 : 96];
  assign _zz_when_Fp16Ops_l80_26 = (((_zz_when_Fp16Ops_l80_24[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_24[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_24[15],15'h0} : _zz_when_Fp16Ops_l80_24);
  assign _zz_when_Fp16Ops_l80_27 = (((_zz_when_Fp16Ops_l80_25[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_25[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_25[15],15'h0} : _zz_when_Fp16Ops_l80_25);
  assign _zz_fp_products_6_1 = (_zz_when_Fp16Ops_l80_26[15] ^ _zz_when_Fp16Ops_l80_27[15]);
  assign _zz_when_Fp16Ops_l82_24 = (_zz_when_Fp16Ops_l80_26[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_25 = (_zz_when_Fp16Ops_l80_27[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_26 = ((_zz_when_Fp16Ops_l80_26[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_26[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_27 = ((_zz_when_Fp16Ops_l80_27[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_27[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_6 = (((_zz_when_Fp16Ops_l80_26[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_26[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_27[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_27[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_6) begin
      _zz_fp_products_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_6) begin
        _zz_fp_products_6 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_6) begin
          _zz_fp_products_6 = {{_zz_fp_products_6_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_6) begin
            _zz_fp_products_6 = {_zz_fp_products_6_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_6) begin
              _zz_fp_products_6 = {{_zz_fp_products_6_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_6) begin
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

  assign _zz_when_Fp16Ops_l112_6 = ({1'b1,_zz_when_Fp16Ops_l80_26[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_27[9 : 0]});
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
      _zz_fp_products_6_2 = 10'h0;
    end else begin
      _zz_fp_products_6_2 = _zz_when_Fp16Ops_l125_20[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_6 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_6));
  assign when_Fp16Ops_l134_6 = ($signed(_zz_when_Fp16Ops_l132_6) <= $signed(8'h0));
  assign when_Fp16Ops_l82_6 = ((_zz_when_Fp16Ops_l82_26 && _zz_when_Fp16Ops_l82_25) || (_zz_when_Fp16Ops_l82_24 && _zz_when_Fp16Ops_l82_27));
  assign when_Fp16Ops_l84_6 = (_zz_when_Fp16Ops_l82_26 || _zz_when_Fp16Ops_l82_27);
  assign when_Fp16Ops_l86_6 = (_zz_when_Fp16Ops_l82_24 || _zz_when_Fp16Ops_l82_25);
  assign fp_products_6 = _zz_fp_products_6;
  assign _zz_when_Fp16Ops_l80_28 = lat_weights[127 : 112];
  assign _zz_when_Fp16Ops_l80_29 = lat_acts[127 : 112];
  assign _zz_when_Fp16Ops_l80_30 = (((_zz_when_Fp16Ops_l80_28[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_28[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_28[15],15'h0} : _zz_when_Fp16Ops_l80_28);
  assign _zz_when_Fp16Ops_l80_31 = (((_zz_when_Fp16Ops_l80_29[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_29[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_29[15],15'h0} : _zz_when_Fp16Ops_l80_29);
  assign _zz_fp_products_7_1 = (_zz_when_Fp16Ops_l80_30[15] ^ _zz_when_Fp16Ops_l80_31[15]);
  assign _zz_when_Fp16Ops_l82_28 = (_zz_when_Fp16Ops_l80_30[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_29 = (_zz_when_Fp16Ops_l80_31[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_30 = ((_zz_when_Fp16Ops_l80_30[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_30[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_31 = ((_zz_when_Fp16Ops_l80_31[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_31[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_7 = (((_zz_when_Fp16Ops_l80_30[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_30[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_31[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_31[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_7) begin
      _zz_fp_products_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_7) begin
        _zz_fp_products_7 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_7) begin
          _zz_fp_products_7 = {{_zz_fp_products_7_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_7) begin
            _zz_fp_products_7 = {_zz_fp_products_7_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_7) begin
              _zz_fp_products_7 = {{_zz_fp_products_7_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_7) begin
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

  assign _zz_when_Fp16Ops_l112_7 = ({1'b1,_zz_when_Fp16Ops_l80_30[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_31[9 : 0]});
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
      _zz_fp_products_7_2 = 10'h0;
    end else begin
      _zz_fp_products_7_2 = _zz_when_Fp16Ops_l125_23[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_7 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_7));
  assign when_Fp16Ops_l134_7 = ($signed(_zz_when_Fp16Ops_l132_7) <= $signed(8'h0));
  assign when_Fp16Ops_l82_7 = ((_zz_when_Fp16Ops_l82_30 && _zz_when_Fp16Ops_l82_29) || (_zz_when_Fp16Ops_l82_28 && _zz_when_Fp16Ops_l82_31));
  assign when_Fp16Ops_l84_7 = (_zz_when_Fp16Ops_l82_30 || _zz_when_Fp16Ops_l82_31);
  assign when_Fp16Ops_l86_7 = (_zz_when_Fp16Ops_l82_28 || _zz_when_Fp16Ops_l82_29);
  assign fp_products_7 = _zz_fp_products_7;
  assign _zz_when_Fp16Ops_l188 = (((fp_products_0[14 : 10] == 5'h0) && (fp_products_0[9 : 0] != 10'h0)) ? {fp_products_0[15],15'h0} : fp_products_0);
  assign _zz_when_Fp16Ops_l190 = (((fp_products_1[14 : 10] == 5'h0) && (fp_products_1[9 : 0] != 10'h0)) ? {fp_products_1[15],15'h0} : fp_products_1);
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
      _zz_fp_sum_l0_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176) begin
        if(when_Fp16Ops_l177) begin
          _zz_fp_sum_l0_0 = 16'h7e00;
        end else begin
          _zz_fp_sum_l0_0 = _zz_when_Fp16Ops_l188;
        end
      end else begin
        if(when_Fp16Ops_l182) begin
          _zz_fp_sum_l0_0 = _zz_when_Fp16Ops_l188;
        end else begin
          if(when_Fp16Ops_l184) begin
            _zz_fp_sum_l0_0 = _zz_when_Fp16Ops_l190;
          end else begin
            if(when_Fp16Ops_l186) begin
              _zz_fp_sum_l0_0 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188) begin
                _zz_fp_sum_l0_0 = _zz_when_Fp16Ops_l190;
              end else begin
                if(when_Fp16Ops_l190) begin
                  _zz_fp_sum_l0_0 = _zz_when_Fp16Ops_l188;
                end else begin
                  if(when_Fp16Ops_l236) begin
                    _zz_fp_sum_l0_0 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308) begin
                      _zz_fp_sum_l0_0 = {{_zz_when_Fp16Ops_l228_3,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310) begin
                        _zz_fp_sum_l0_0 = {_zz_when_Fp16Ops_l228_3,15'h0};
                      end else begin
                        _zz_fp_sum_l0_0 = {{_zz_when_Fp16Ops_l228_3,_zz__zz_fp_sum_l0_0},_zz_fp_sum_l0_0_1};
                      end
                    end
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
      _zz_fp_sum_l0_0_1 = 10'h0;
    end else begin
      _zz_fp_sum_l0_0_1 = _zz_when_Fp16Ops_l302_1[9 : 0];
    end
  end

  assign when_Fp16Ops_l308 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308));
  assign when_Fp16Ops_l310 = ($signed(_zz_when_Fp16Ops_l308) <= $signed(8'h0));
  assign when_Fp16Ops_l176 = (when_Fp16Ops_l182 && when_Fp16Ops_l184);
  assign when_Fp16Ops_l186 = (when_Fp16Ops_l188 && when_Fp16Ops_l190);
  assign fp_sum_l0_0 = _zz_fp_sum_l0_0;
  assign _zz_when_Fp16Ops_l188_1 = (((fp_products_2[14 : 10] == 5'h0) && (fp_products_2[9 : 0] != 10'h0)) ? {fp_products_2[15],15'h0} : fp_products_2);
  assign _zz_when_Fp16Ops_l190_1 = (((fp_products_3[14 : 10] == 5'h0) && (fp_products_3[9 : 0] != 10'h0)) ? {fp_products_3[15],15'h0} : fp_products_3);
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
      _zz_fp_sum_l0_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_1) begin
        if(when_Fp16Ops_l177_1) begin
          _zz_fp_sum_l0_1 = 16'h7e00;
        end else begin
          _zz_fp_sum_l0_1 = _zz_when_Fp16Ops_l188_1;
        end
      end else begin
        if(when_Fp16Ops_l182_1) begin
          _zz_fp_sum_l0_1 = _zz_when_Fp16Ops_l188_1;
        end else begin
          if(when_Fp16Ops_l184_1) begin
            _zz_fp_sum_l0_1 = _zz_when_Fp16Ops_l190_1;
          end else begin
            if(when_Fp16Ops_l186_1) begin
              _zz_fp_sum_l0_1 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_1) begin
                _zz_fp_sum_l0_1 = _zz_when_Fp16Ops_l190_1;
              end else begin
                if(when_Fp16Ops_l190_1) begin
                  _zz_fp_sum_l0_1 = _zz_when_Fp16Ops_l188_1;
                end else begin
                  if(when_Fp16Ops_l236_1) begin
                    _zz_fp_sum_l0_1 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_1) begin
                      _zz_fp_sum_l0_1 = {{_zz_when_Fp16Ops_l228_7,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_1) begin
                        _zz_fp_sum_l0_1 = {_zz_when_Fp16Ops_l228_7,15'h0};
                      end else begin
                        _zz_fp_sum_l0_1 = {{_zz_when_Fp16Ops_l228_7,_zz__zz_fp_sum_l0_1},_zz_fp_sum_l0_1_1};
                      end
                    end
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
      _zz_fp_sum_l0_1_1 = 10'h0;
    end else begin
      _zz_fp_sum_l0_1_1 = _zz_when_Fp16Ops_l302_3[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_1 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_1));
  assign when_Fp16Ops_l310_1 = ($signed(_zz_when_Fp16Ops_l308_1) <= $signed(8'h0));
  assign when_Fp16Ops_l176_1 = (when_Fp16Ops_l182_1 && when_Fp16Ops_l184_1);
  assign when_Fp16Ops_l186_1 = (when_Fp16Ops_l188_1 && when_Fp16Ops_l190_1);
  assign fp_sum_l0_1 = _zz_fp_sum_l0_1;
  assign _zz_when_Fp16Ops_l188_2 = (((fp_products_4[14 : 10] == 5'h0) && (fp_products_4[9 : 0] != 10'h0)) ? {fp_products_4[15],15'h0} : fp_products_4);
  assign _zz_when_Fp16Ops_l190_2 = (((fp_products_5[14 : 10] == 5'h0) && (fp_products_5[9 : 0] != 10'h0)) ? {fp_products_5[15],15'h0} : fp_products_5);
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
      _zz_fp_sum_l0_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_2) begin
        if(when_Fp16Ops_l177_2) begin
          _zz_fp_sum_l0_2 = 16'h7e00;
        end else begin
          _zz_fp_sum_l0_2 = _zz_when_Fp16Ops_l188_2;
        end
      end else begin
        if(when_Fp16Ops_l182_2) begin
          _zz_fp_sum_l0_2 = _zz_when_Fp16Ops_l188_2;
        end else begin
          if(when_Fp16Ops_l184_2) begin
            _zz_fp_sum_l0_2 = _zz_when_Fp16Ops_l190_2;
          end else begin
            if(when_Fp16Ops_l186_2) begin
              _zz_fp_sum_l0_2 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_2) begin
                _zz_fp_sum_l0_2 = _zz_when_Fp16Ops_l190_2;
              end else begin
                if(when_Fp16Ops_l190_2) begin
                  _zz_fp_sum_l0_2 = _zz_when_Fp16Ops_l188_2;
                end else begin
                  if(when_Fp16Ops_l236_2) begin
                    _zz_fp_sum_l0_2 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_2) begin
                      _zz_fp_sum_l0_2 = {{_zz_when_Fp16Ops_l228_11,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_2) begin
                        _zz_fp_sum_l0_2 = {_zz_when_Fp16Ops_l228_11,15'h0};
                      end else begin
                        _zz_fp_sum_l0_2 = {{_zz_when_Fp16Ops_l228_11,_zz__zz_fp_sum_l0_2},_zz_fp_sum_l0_2_1};
                      end
                    end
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
      _zz_fp_sum_l0_2_1 = 10'h0;
    end else begin
      _zz_fp_sum_l0_2_1 = _zz_when_Fp16Ops_l302_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_2 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_2));
  assign when_Fp16Ops_l310_2 = ($signed(_zz_when_Fp16Ops_l308_2) <= $signed(8'h0));
  assign when_Fp16Ops_l176_2 = (when_Fp16Ops_l182_2 && when_Fp16Ops_l184_2);
  assign when_Fp16Ops_l186_2 = (when_Fp16Ops_l188_2 && when_Fp16Ops_l190_2);
  assign fp_sum_l0_2 = _zz_fp_sum_l0_2;
  assign _zz_when_Fp16Ops_l188_3 = (((fp_products_6[14 : 10] == 5'h0) && (fp_products_6[9 : 0] != 10'h0)) ? {fp_products_6[15],15'h0} : fp_products_6);
  assign _zz_when_Fp16Ops_l190_3 = (((fp_products_7[14 : 10] == 5'h0) && (fp_products_7[9 : 0] != 10'h0)) ? {fp_products_7[15],15'h0} : fp_products_7);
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
      _zz_fp_sum_l0_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_3) begin
        if(when_Fp16Ops_l177_3) begin
          _zz_fp_sum_l0_3 = 16'h7e00;
        end else begin
          _zz_fp_sum_l0_3 = _zz_when_Fp16Ops_l188_3;
        end
      end else begin
        if(when_Fp16Ops_l182_3) begin
          _zz_fp_sum_l0_3 = _zz_when_Fp16Ops_l188_3;
        end else begin
          if(when_Fp16Ops_l184_3) begin
            _zz_fp_sum_l0_3 = _zz_when_Fp16Ops_l190_3;
          end else begin
            if(when_Fp16Ops_l186_3) begin
              _zz_fp_sum_l0_3 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_3) begin
                _zz_fp_sum_l0_3 = _zz_when_Fp16Ops_l190_3;
              end else begin
                if(when_Fp16Ops_l190_3) begin
                  _zz_fp_sum_l0_3 = _zz_when_Fp16Ops_l188_3;
                end else begin
                  if(when_Fp16Ops_l236_3) begin
                    _zz_fp_sum_l0_3 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_3) begin
                      _zz_fp_sum_l0_3 = {{_zz_when_Fp16Ops_l228_15,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_3) begin
                        _zz_fp_sum_l0_3 = {_zz_when_Fp16Ops_l228_15,15'h0};
                      end else begin
                        _zz_fp_sum_l0_3 = {{_zz_when_Fp16Ops_l228_15,_zz__zz_fp_sum_l0_3},_zz_fp_sum_l0_3_1};
                      end
                    end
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
      _zz_fp_sum_l0_3_1 = 10'h0;
    end else begin
      _zz_fp_sum_l0_3_1 = _zz_when_Fp16Ops_l302_7[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_3 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_3));
  assign when_Fp16Ops_l310_3 = ($signed(_zz_when_Fp16Ops_l308_3) <= $signed(8'h0));
  assign when_Fp16Ops_l176_3 = (when_Fp16Ops_l182_3 && when_Fp16Ops_l184_3);
  assign when_Fp16Ops_l186_3 = (when_Fp16Ops_l188_3 && when_Fp16Ops_l190_3);
  assign fp_sum_l0_3 = _zz_fp_sum_l0_3;
  assign _zz_when_Fp16Ops_l188_4 = (((fp_sum_l0_0[14 : 10] == 5'h0) && (fp_sum_l0_0[9 : 0] != 10'h0)) ? {fp_sum_l0_0[15],15'h0} : fp_sum_l0_0);
  assign _zz_when_Fp16Ops_l190_4 = (((fp_sum_l0_1[14 : 10] == 5'h0) && (fp_sum_l0_1[9 : 0] != 10'h0)) ? {fp_sum_l0_1[15],15'h0} : fp_sum_l0_1);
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
      _zz_fp_sum_l1_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_4) begin
        if(when_Fp16Ops_l177_4) begin
          _zz_fp_sum_l1_0 = 16'h7e00;
        end else begin
          _zz_fp_sum_l1_0 = _zz_when_Fp16Ops_l188_4;
        end
      end else begin
        if(when_Fp16Ops_l182_4) begin
          _zz_fp_sum_l1_0 = _zz_when_Fp16Ops_l188_4;
        end else begin
          if(when_Fp16Ops_l184_4) begin
            _zz_fp_sum_l1_0 = _zz_when_Fp16Ops_l190_4;
          end else begin
            if(when_Fp16Ops_l186_4) begin
              _zz_fp_sum_l1_0 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_4) begin
                _zz_fp_sum_l1_0 = _zz_when_Fp16Ops_l190_4;
              end else begin
                if(when_Fp16Ops_l190_4) begin
                  _zz_fp_sum_l1_0 = _zz_when_Fp16Ops_l188_4;
                end else begin
                  if(when_Fp16Ops_l236_4) begin
                    _zz_fp_sum_l1_0 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_4) begin
                      _zz_fp_sum_l1_0 = {{_zz_when_Fp16Ops_l228_19,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_4) begin
                        _zz_fp_sum_l1_0 = {_zz_when_Fp16Ops_l228_19,15'h0};
                      end else begin
                        _zz_fp_sum_l1_0 = {{_zz_when_Fp16Ops_l228_19,_zz__zz_fp_sum_l1_0},_zz_fp_sum_l1_0_1};
                      end
                    end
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
      _zz_fp_sum_l1_0_1 = 10'h0;
    end else begin
      _zz_fp_sum_l1_0_1 = _zz_when_Fp16Ops_l302_9[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_4 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_4));
  assign when_Fp16Ops_l310_4 = ($signed(_zz_when_Fp16Ops_l308_4) <= $signed(8'h0));
  assign when_Fp16Ops_l176_4 = (when_Fp16Ops_l182_4 && when_Fp16Ops_l184_4);
  assign when_Fp16Ops_l186_4 = (when_Fp16Ops_l188_4 && when_Fp16Ops_l190_4);
  assign fp_sum_l1_0 = _zz_fp_sum_l1_0;
  assign _zz_when_Fp16Ops_l188_5 = (((fp_sum_l0_2[14 : 10] == 5'h0) && (fp_sum_l0_2[9 : 0] != 10'h0)) ? {fp_sum_l0_2[15],15'h0} : fp_sum_l0_2);
  assign _zz_when_Fp16Ops_l190_5 = (((fp_sum_l0_3[14 : 10] == 5'h0) && (fp_sum_l0_3[9 : 0] != 10'h0)) ? {fp_sum_l0_3[15],15'h0} : fp_sum_l0_3);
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
      _zz_fp_sum_l1_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_5) begin
        if(when_Fp16Ops_l177_5) begin
          _zz_fp_sum_l1_1 = 16'h7e00;
        end else begin
          _zz_fp_sum_l1_1 = _zz_when_Fp16Ops_l188_5;
        end
      end else begin
        if(when_Fp16Ops_l182_5) begin
          _zz_fp_sum_l1_1 = _zz_when_Fp16Ops_l188_5;
        end else begin
          if(when_Fp16Ops_l184_5) begin
            _zz_fp_sum_l1_1 = _zz_when_Fp16Ops_l190_5;
          end else begin
            if(when_Fp16Ops_l186_5) begin
              _zz_fp_sum_l1_1 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_5) begin
                _zz_fp_sum_l1_1 = _zz_when_Fp16Ops_l190_5;
              end else begin
                if(when_Fp16Ops_l190_5) begin
                  _zz_fp_sum_l1_1 = _zz_when_Fp16Ops_l188_5;
                end else begin
                  if(when_Fp16Ops_l236_5) begin
                    _zz_fp_sum_l1_1 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_5) begin
                      _zz_fp_sum_l1_1 = {{_zz_when_Fp16Ops_l228_23,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_5) begin
                        _zz_fp_sum_l1_1 = {_zz_when_Fp16Ops_l228_23,15'h0};
                      end else begin
                        _zz_fp_sum_l1_1 = {{_zz_when_Fp16Ops_l228_23,_zz__zz_fp_sum_l1_1},_zz_fp_sum_l1_1_1};
                      end
                    end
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
      _zz_fp_sum_l1_1_1 = 10'h0;
    end else begin
      _zz_fp_sum_l1_1_1 = _zz_when_Fp16Ops_l302_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_5 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_5));
  assign when_Fp16Ops_l310_5 = ($signed(_zz_when_Fp16Ops_l308_5) <= $signed(8'h0));
  assign when_Fp16Ops_l176_5 = (when_Fp16Ops_l182_5 && when_Fp16Ops_l184_5);
  assign when_Fp16Ops_l186_5 = (when_Fp16Ops_l188_5 && when_Fp16Ops_l190_5);
  assign fp_sum_l1_1 = _zz_fp_sum_l1_1;
  assign _zz_fp_dot_result = (((fp_sum_l1_0[14 : 10] == 5'h0) && (fp_sum_l1_0[9 : 0] != 10'h0)) ? {fp_sum_l1_0[15],15'h0} : fp_sum_l1_0);
  assign _zz_fp_dot_result_1 = (((fp_sum_l1_1[14 : 10] == 5'h0) && (fp_sum_l1_1[9 : 0] != 10'h0)) ? {fp_sum_l1_1[15],15'h0} : fp_sum_l1_1);
  assign _zz_when_Fp16Ops_l177_12 = _zz_fp_dot_result[15];
  assign _zz_when_Fp16Ops_l177_13 = _zz_fp_dot_result_1[15];
  assign _zz_when_Fp16Ops_l217_24 = _zz_fp_dot_result[14 : 10];
  assign _zz_when_Fp16Ops_l217_25 = _zz_fp_dot_result_1[14 : 10];
  assign when_Fp16Ops_l188_6 = (_zz_fp_dot_result[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_6 = (_zz_fp_dot_result_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_6 = ((_zz_fp_dot_result[14 : 10] == 5'h1f) && (_zz_fp_dot_result[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_6 = ((_zz_fp_dot_result_1[14 : 10] == 5'h1f) && (_zz_fp_dot_result_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_6 = (((_zz_fp_dot_result[14 : 10] == 5'h1f) && (_zz_fp_dot_result[9 : 0] != 10'h0)) || ((_zz_fp_dot_result_1[14 : 10] == 5'h1f) && (_zz_fp_dot_result_1[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_6) begin
      fp_dot_result = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_6) begin
        if(when_Fp16Ops_l177_6) begin
          fp_dot_result = 16'h7e00;
        end else begin
          fp_dot_result = _zz_fp_dot_result;
        end
      end else begin
        if(when_Fp16Ops_l182_6) begin
          fp_dot_result = _zz_fp_dot_result;
        end else begin
          if(when_Fp16Ops_l184_6) begin
            fp_dot_result = _zz_fp_dot_result_1;
          end else begin
            if(when_Fp16Ops_l186_6) begin
              fp_dot_result = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_6) begin
                fp_dot_result = _zz_fp_dot_result_1;
              end else begin
                if(when_Fp16Ops_l190_6) begin
                  fp_dot_result = _zz_fp_dot_result;
                end else begin
                  if(when_Fp16Ops_l236_6) begin
                    fp_dot_result = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_6) begin
                      fp_dot_result = {{_zz_fp_dot_result_2,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_6) begin
                        fp_dot_result = {_zz_fp_dot_result_2,15'h0};
                      end else begin
                        fp_dot_result = {{_zz_fp_dot_result_2,_zz_fp_dot_result_6},_zz_fp_dot_result_5};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l228_24 = {1'b1,_zz_fp_dot_result[9 : 0]};
  assign _zz_when_Fp16Ops_l228_25 = {1'b1,_zz_fp_dot_result_1[9 : 0]};
  assign _zz_when_Fp16Ops_l228_26 = ((_zz_when_Fp16Ops_l217_24 < _zz_when_Fp16Ops_l217_25) || ((_zz_when_Fp16Ops_l217_25 == _zz_when_Fp16Ops_l217_24) && (_zz_when_Fp16Ops_l228_24 < _zz_when_Fp16Ops_l228_25)));
  assign _zz_fp_dot_result_2 = (_zz_when_Fp16Ops_l228_26 ? _zz_when_Fp16Ops_l177_13 : _zz_when_Fp16Ops_l177_12);
  assign _zz_fp_dot_result_3 = (_zz_when_Fp16Ops_l228_26 ? _zz_when_Fp16Ops_l217_25 : _zz_when_Fp16Ops_l217_24);
  assign _zz_when_Fp16Ops_l217_26 = (_zz_fp_dot_result_3 - (_zz_when_Fp16Ops_l228_26 ? _zz_when_Fp16Ops_l217_24 : _zz_when_Fp16Ops_l217_25));
  assign _zz_when_Fp16Ops_l236_18 = {(_zz_when_Fp16Ops_l228_26 ? _zz_when_Fp16Ops_l228_25 : _zz_when_Fp16Ops_l228_24),2'b00};
  assign when_Fp16Ops_l217_6 = (5'h0d <= _zz_when_Fp16Ops_l217_26);
  always @(*) begin
    if(when_Fp16Ops_l217_6) begin
      _zz_when_Fp16Ops_l236_19 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_19 = ({(_zz_when_Fp16Ops_l228_26 ? _zz_when_Fp16Ops_l228_24 : _zz_when_Fp16Ops_l228_25),2'b00} >>> _zz_when_Fp16Ops_l217_26);
    end
  end

  assign when_Fp16Ops_l228_6 = (_zz_fp_dot_result_2 != (_zz_when_Fp16Ops_l228_26 ? _zz_when_Fp16Ops_l177_12 : _zz_when_Fp16Ops_l177_13));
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
  assign _zz_fp_dot_result_4 = ($signed(_zz__zz_fp_dot_result_4) + $signed(_zz__zz_fp_dot_result_4_6));
  always @(*) begin
    if(when_Fp16Ops_l302_6) begin
      _zz_fp_dot_result_5 = 10'h0;
    end else begin
      _zz_fp_dot_result_5 = _zz_when_Fp16Ops_l302_13[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_6 = ($signed(8'h1f) <= $signed(_zz_fp_dot_result_4));
  assign when_Fp16Ops_l310_6 = ($signed(_zz_fp_dot_result_4) <= $signed(8'h0));
  assign when_Fp16Ops_l176_6 = (when_Fp16Ops_l182_6 && when_Fp16Ops_l184_6);
  assign when_Fp16Ops_l186_6 = (when_Fp16Ops_l188_6 && when_Fp16Ops_l190_6);
  assign fp_row_idx = lat_weights[130 : 128];
  assign _zz_when_Fp16Ops_l80_33 = accum_int_0[31];
  assign _zz_when_Fp16Ops_l400 = (_zz_when_Fp16Ops_l80_33 ? _zz__zz_when_Fp16Ops_l400 : accum_int_0);
  assign when_Fp16Ops_l380 = ($signed(accum_int_0) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l380) begin
      _zz_when_Fp16Ops_l80_32 = 16'h0;
    end else begin
      if(when_Fp16Ops_l406) begin
        _zz_when_Fp16Ops_l80_32 = {{_zz_when_Fp16Ops_l80_33,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l409) begin
          _zz_when_Fp16Ops_l80_32 = {_zz_when_Fp16Ops_l80_33,15'h0};
        end else begin
          _zz_when_Fp16Ops_l80_32 = {{_zz_when_Fp16Ops_l80_33,_zz_when_Fp16Ops_l406_5[4 : 0]},_zz_when_Fp16Ops_l80_34};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l331 = _zz_when_Fp16Ops_l400[31 : 16];
  assign _zz_when_Fp16Ops_l406 = (_zz_when_Fp16Ops_l331 == 16'h0);
  assign _zz_when_Fp16Ops_l331_1 = (_zz_when_Fp16Ops_l406 ? _zz_when_Fp16Ops_l400[15 : 0] : _zz_when_Fp16Ops_l331);
  assign _zz_when_Fp16Ops_l331_2 = _zz_when_Fp16Ops_l331_1[15 : 8];
  assign _zz_when_Fp16Ops_l331_3 = (_zz_when_Fp16Ops_l331_2 == 8'h0);
  assign _zz_when_Fp16Ops_l331_4 = (_zz_when_Fp16Ops_l331_3 ? _zz_when_Fp16Ops_l331_1[7 : 0] : _zz_when_Fp16Ops_l331_2);
  assign _zz_when_Fp16Ops_l331_5 = _zz_when_Fp16Ops_l331_4[7 : 4];
  assign _zz_when_Fp16Ops_l331_6 = (_zz_when_Fp16Ops_l331_5 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_7 = (_zz_when_Fp16Ops_l331_6 ? _zz_when_Fp16Ops_l331_4[3 : 0] : _zz_when_Fp16Ops_l331_5);
  assign when_Fp16Ops_l331 = _zz_when_Fp16Ops_l331_7[3];
  always @(*) begin
    if(when_Fp16Ops_l331) begin
      _zz_when_Fp16Ops_l406_1 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333) begin
        _zz_when_Fp16Ops_l406_1 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335) begin
          _zz_when_Fp16Ops_l406_1 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337) begin
            _zz_when_Fp16Ops_l406_1 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l406_1 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333 = _zz_when_Fp16Ops_l331_7[2];
  assign when_Fp16Ops_l335 = _zz_when_Fp16Ops_l331_7[1];
  assign when_Fp16Ops_l337 = _zz_when_Fp16Ops_l331_7[0];
  assign _zz_when_Fp16Ops_l406_2 = (_zz_when_Fp16Ops_l331_6 ? _zz__zz_when_Fp16Ops_l406_2 : _zz__zz_when_Fp16Ops_l406_2_2);
  assign _zz_when_Fp16Ops_l406_3 = (_zz_when_Fp16Ops_l331_3 ? _zz__zz_when_Fp16Ops_l406_3 : _zz__zz_when_Fp16Ops_l406_3_2);
  assign _zz_when_Fp16Ops_l406_4 = (_zz_when_Fp16Ops_l406 ? _zz__zz_when_Fp16Ops_l406_4 : _zz__zz_when_Fp16Ops_l406_4_2);
  assign _zz_when_Fp16Ops_l400_1 = (_zz_when_Fp16Ops_l400 <<< _zz_when_Fp16Ops_l406_4);
  assign _zz_when_Fp16Ops_l400_2 = (_zz__zz_when_Fp16Ops_l400_2 + _zz__zz_when_Fp16Ops_l400_2_2);
  assign when_Fp16Ops_l400 = _zz_when_Fp16Ops_l400_2[10];
  assign _zz_when_Fp16Ops_l406_5 = (_zz__zz_when_Fp16Ops_l406_5 + _zz__zz_when_Fp16Ops_l406_5_2);
  always @(*) begin
    if(when_Fp16Ops_l400) begin
      _zz_when_Fp16Ops_l80_34 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l80_34 = _zz_when_Fp16Ops_l400_2[9 : 0];
    end
  end

  assign when_Fp16Ops_l406 = (7'h1f <= _zz_when_Fp16Ops_l406_5);
  assign when_Fp16Ops_l409 = (_zz_when_Fp16Ops_l406_5 == 7'h0);
  assign _zz_when_Fp16Ops_l80_35 = (((_zz_when_Fp16Ops_l80_32[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_32[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_32[15],15'h0} : _zz_when_Fp16Ops_l80_32);
  assign _zz_when_Fp16Ops_l80_36 = (((scale_regs_0[14 : 10] == 5'h0) && (scale_regs_0[9 : 0] != 10'h0)) ? {scale_regs_0[15],15'h0} : scale_regs_0);
  assign _zz_dequant_fp16_0_1 = (_zz_when_Fp16Ops_l80_35[15] ^ _zz_when_Fp16Ops_l80_36[15]);
  assign _zz_when_Fp16Ops_l82_32 = (_zz_when_Fp16Ops_l80_35[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_33 = (_zz_when_Fp16Ops_l80_36[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_34 = ((_zz_when_Fp16Ops_l80_35[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_35[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_35 = ((_zz_when_Fp16Ops_l80_36[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_36[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_8 = (((_zz_when_Fp16Ops_l80_35[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_35[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_36[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_36[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_8) begin
      _zz_dequant_fp16_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_8) begin
        _zz_dequant_fp16_0 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_8) begin
          _zz_dequant_fp16_0 = {{_zz_dequant_fp16_0_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_8) begin
            _zz_dequant_fp16_0 = {_zz_dequant_fp16_0_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_8) begin
              _zz_dequant_fp16_0 = {{_zz_dequant_fp16_0_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_8) begin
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

  assign _zz_when_Fp16Ops_l112_8 = ({1'b1,_zz_when_Fp16Ops_l80_35[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_36[9 : 0]});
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
      _zz_dequant_fp16_0_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_0_2 = _zz_when_Fp16Ops_l125_26[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_8 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_8));
  assign when_Fp16Ops_l134_8 = ($signed(_zz_when_Fp16Ops_l132_8) <= $signed(8'h0));
  assign when_Fp16Ops_l82_8 = ((_zz_when_Fp16Ops_l82_34 && _zz_when_Fp16Ops_l82_33) || (_zz_when_Fp16Ops_l82_32 && _zz_when_Fp16Ops_l82_35));
  assign when_Fp16Ops_l84_8 = (_zz_when_Fp16Ops_l82_34 || _zz_when_Fp16Ops_l82_35);
  assign when_Fp16Ops_l86_8 = (_zz_when_Fp16Ops_l82_32 || _zz_when_Fp16Ops_l82_33);
  assign dequant_fp16_0 = _zz_dequant_fp16_0;
  assign _zz_when_Fp16Ops_l80_38 = accum_int_1[31];
  assign _zz_when_Fp16Ops_l400_3 = (_zz_when_Fp16Ops_l80_38 ? _zz__zz_when_Fp16Ops_l400_3 : accum_int_1);
  assign when_Fp16Ops_l380_1 = ($signed(accum_int_1) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l380_1) begin
      _zz_when_Fp16Ops_l80_37 = 16'h0;
    end else begin
      if(when_Fp16Ops_l406_1) begin
        _zz_when_Fp16Ops_l80_37 = {{_zz_when_Fp16Ops_l80_38,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l409_1) begin
          _zz_when_Fp16Ops_l80_37 = {_zz_when_Fp16Ops_l80_38,15'h0};
        end else begin
          _zz_when_Fp16Ops_l80_37 = {{_zz_when_Fp16Ops_l80_38,_zz_when_Fp16Ops_l406_11[4 : 0]},_zz_when_Fp16Ops_l80_39};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l331_8 = _zz_when_Fp16Ops_l400_3[31 : 16];
  assign _zz_when_Fp16Ops_l406_6 = (_zz_when_Fp16Ops_l331_8 == 16'h0);
  assign _zz_when_Fp16Ops_l331_9 = (_zz_when_Fp16Ops_l406_6 ? _zz_when_Fp16Ops_l400_3[15 : 0] : _zz_when_Fp16Ops_l331_8);
  assign _zz_when_Fp16Ops_l331_10 = _zz_when_Fp16Ops_l331_9[15 : 8];
  assign _zz_when_Fp16Ops_l331_11 = (_zz_when_Fp16Ops_l331_10 == 8'h0);
  assign _zz_when_Fp16Ops_l331_12 = (_zz_when_Fp16Ops_l331_11 ? _zz_when_Fp16Ops_l331_9[7 : 0] : _zz_when_Fp16Ops_l331_10);
  assign _zz_when_Fp16Ops_l331_13 = _zz_when_Fp16Ops_l331_12[7 : 4];
  assign _zz_when_Fp16Ops_l331_14 = (_zz_when_Fp16Ops_l331_13 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_15 = (_zz_when_Fp16Ops_l331_14 ? _zz_when_Fp16Ops_l331_12[3 : 0] : _zz_when_Fp16Ops_l331_13);
  assign when_Fp16Ops_l331_1 = _zz_when_Fp16Ops_l331_15[3];
  always @(*) begin
    if(when_Fp16Ops_l331_1) begin
      _zz_when_Fp16Ops_l406_7 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_1) begin
        _zz_when_Fp16Ops_l406_7 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_1) begin
          _zz_when_Fp16Ops_l406_7 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_1) begin
            _zz_when_Fp16Ops_l406_7 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l406_7 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_1 = _zz_when_Fp16Ops_l331_15[2];
  assign when_Fp16Ops_l335_1 = _zz_when_Fp16Ops_l331_15[1];
  assign when_Fp16Ops_l337_1 = _zz_when_Fp16Ops_l331_15[0];
  assign _zz_when_Fp16Ops_l406_8 = (_zz_when_Fp16Ops_l331_14 ? _zz__zz_when_Fp16Ops_l406_8 : _zz__zz_when_Fp16Ops_l406_8_2);
  assign _zz_when_Fp16Ops_l406_9 = (_zz_when_Fp16Ops_l331_11 ? _zz__zz_when_Fp16Ops_l406_9 : _zz__zz_when_Fp16Ops_l406_9_2);
  assign _zz_when_Fp16Ops_l406_10 = (_zz_when_Fp16Ops_l406_6 ? _zz__zz_when_Fp16Ops_l406_10 : _zz__zz_when_Fp16Ops_l406_10_2);
  assign _zz_when_Fp16Ops_l400_4 = (_zz_when_Fp16Ops_l400_3 <<< _zz_when_Fp16Ops_l406_10);
  assign _zz_when_Fp16Ops_l400_5 = (_zz__zz_when_Fp16Ops_l400_5 + _zz__zz_when_Fp16Ops_l400_5_2);
  assign when_Fp16Ops_l400_1 = _zz_when_Fp16Ops_l400_5[10];
  assign _zz_when_Fp16Ops_l406_11 = (_zz__zz_when_Fp16Ops_l406_11 + _zz__zz_when_Fp16Ops_l406_11_2);
  always @(*) begin
    if(when_Fp16Ops_l400_1) begin
      _zz_when_Fp16Ops_l80_39 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l80_39 = _zz_when_Fp16Ops_l400_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l406_1 = (7'h1f <= _zz_when_Fp16Ops_l406_11);
  assign when_Fp16Ops_l409_1 = (_zz_when_Fp16Ops_l406_11 == 7'h0);
  assign _zz_when_Fp16Ops_l80_40 = (((_zz_when_Fp16Ops_l80_37[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_37[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_37[15],15'h0} : _zz_when_Fp16Ops_l80_37);
  assign _zz_when_Fp16Ops_l80_41 = (((scale_regs_1[14 : 10] == 5'h0) && (scale_regs_1[9 : 0] != 10'h0)) ? {scale_regs_1[15],15'h0} : scale_regs_1);
  assign _zz_dequant_fp16_1_1 = (_zz_when_Fp16Ops_l80_40[15] ^ _zz_when_Fp16Ops_l80_41[15]);
  assign _zz_when_Fp16Ops_l82_36 = (_zz_when_Fp16Ops_l80_40[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_37 = (_zz_when_Fp16Ops_l80_41[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_38 = ((_zz_when_Fp16Ops_l80_40[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_40[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_39 = ((_zz_when_Fp16Ops_l80_41[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_41[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_9 = (((_zz_when_Fp16Ops_l80_40[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_40[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_41[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_41[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_9) begin
      _zz_dequant_fp16_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_9) begin
        _zz_dequant_fp16_1 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_9) begin
          _zz_dequant_fp16_1 = {{_zz_dequant_fp16_1_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_9) begin
            _zz_dequant_fp16_1 = {_zz_dequant_fp16_1_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_9) begin
              _zz_dequant_fp16_1 = {{_zz_dequant_fp16_1_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_9) begin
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

  assign _zz_when_Fp16Ops_l112_9 = ({1'b1,_zz_when_Fp16Ops_l80_40[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_41[9 : 0]});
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
      _zz_dequant_fp16_1_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_1_2 = _zz_when_Fp16Ops_l125_29[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_9 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_9));
  assign when_Fp16Ops_l134_9 = ($signed(_zz_when_Fp16Ops_l132_9) <= $signed(8'h0));
  assign when_Fp16Ops_l82_9 = ((_zz_when_Fp16Ops_l82_38 && _zz_when_Fp16Ops_l82_37) || (_zz_when_Fp16Ops_l82_36 && _zz_when_Fp16Ops_l82_39));
  assign when_Fp16Ops_l84_9 = (_zz_when_Fp16Ops_l82_38 || _zz_when_Fp16Ops_l82_39);
  assign when_Fp16Ops_l86_9 = (_zz_when_Fp16Ops_l82_36 || _zz_when_Fp16Ops_l82_37);
  assign dequant_fp16_1 = _zz_dequant_fp16_1;
  assign _zz_when_Fp16Ops_l80_43 = accum_int_2[31];
  assign _zz_when_Fp16Ops_l400_6 = (_zz_when_Fp16Ops_l80_43 ? _zz__zz_when_Fp16Ops_l400_6 : accum_int_2);
  assign when_Fp16Ops_l380_2 = ($signed(accum_int_2) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l380_2) begin
      _zz_when_Fp16Ops_l80_42 = 16'h0;
    end else begin
      if(when_Fp16Ops_l406_2) begin
        _zz_when_Fp16Ops_l80_42 = {{_zz_when_Fp16Ops_l80_43,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l409_2) begin
          _zz_when_Fp16Ops_l80_42 = {_zz_when_Fp16Ops_l80_43,15'h0};
        end else begin
          _zz_when_Fp16Ops_l80_42 = {{_zz_when_Fp16Ops_l80_43,_zz_when_Fp16Ops_l406_17[4 : 0]},_zz_when_Fp16Ops_l80_44};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l331_16 = _zz_when_Fp16Ops_l400_6[31 : 16];
  assign _zz_when_Fp16Ops_l406_12 = (_zz_when_Fp16Ops_l331_16 == 16'h0);
  assign _zz_when_Fp16Ops_l331_17 = (_zz_when_Fp16Ops_l406_12 ? _zz_when_Fp16Ops_l400_6[15 : 0] : _zz_when_Fp16Ops_l331_16);
  assign _zz_when_Fp16Ops_l331_18 = _zz_when_Fp16Ops_l331_17[15 : 8];
  assign _zz_when_Fp16Ops_l331_19 = (_zz_when_Fp16Ops_l331_18 == 8'h0);
  assign _zz_when_Fp16Ops_l331_20 = (_zz_when_Fp16Ops_l331_19 ? _zz_when_Fp16Ops_l331_17[7 : 0] : _zz_when_Fp16Ops_l331_18);
  assign _zz_when_Fp16Ops_l331_21 = _zz_when_Fp16Ops_l331_20[7 : 4];
  assign _zz_when_Fp16Ops_l331_22 = (_zz_when_Fp16Ops_l331_21 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_23 = (_zz_when_Fp16Ops_l331_22 ? _zz_when_Fp16Ops_l331_20[3 : 0] : _zz_when_Fp16Ops_l331_21);
  assign when_Fp16Ops_l331_2 = _zz_when_Fp16Ops_l331_23[3];
  always @(*) begin
    if(when_Fp16Ops_l331_2) begin
      _zz_when_Fp16Ops_l406_13 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_2) begin
        _zz_when_Fp16Ops_l406_13 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_2) begin
          _zz_when_Fp16Ops_l406_13 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_2) begin
            _zz_when_Fp16Ops_l406_13 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l406_13 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_2 = _zz_when_Fp16Ops_l331_23[2];
  assign when_Fp16Ops_l335_2 = _zz_when_Fp16Ops_l331_23[1];
  assign when_Fp16Ops_l337_2 = _zz_when_Fp16Ops_l331_23[0];
  assign _zz_when_Fp16Ops_l406_14 = (_zz_when_Fp16Ops_l331_22 ? _zz__zz_when_Fp16Ops_l406_14 : _zz__zz_when_Fp16Ops_l406_14_2);
  assign _zz_when_Fp16Ops_l406_15 = (_zz_when_Fp16Ops_l331_19 ? _zz__zz_when_Fp16Ops_l406_15 : _zz__zz_when_Fp16Ops_l406_15_2);
  assign _zz_when_Fp16Ops_l406_16 = (_zz_when_Fp16Ops_l406_12 ? _zz__zz_when_Fp16Ops_l406_16 : _zz__zz_when_Fp16Ops_l406_16_2);
  assign _zz_when_Fp16Ops_l400_7 = (_zz_when_Fp16Ops_l400_6 <<< _zz_when_Fp16Ops_l406_16);
  assign _zz_when_Fp16Ops_l400_8 = (_zz__zz_when_Fp16Ops_l400_8 + _zz__zz_when_Fp16Ops_l400_8_2);
  assign when_Fp16Ops_l400_2 = _zz_when_Fp16Ops_l400_8[10];
  assign _zz_when_Fp16Ops_l406_17 = (_zz__zz_when_Fp16Ops_l406_17 + _zz__zz_when_Fp16Ops_l406_17_2);
  always @(*) begin
    if(when_Fp16Ops_l400_2) begin
      _zz_when_Fp16Ops_l80_44 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l80_44 = _zz_when_Fp16Ops_l400_8[9 : 0];
    end
  end

  assign when_Fp16Ops_l406_2 = (7'h1f <= _zz_when_Fp16Ops_l406_17);
  assign when_Fp16Ops_l409_2 = (_zz_when_Fp16Ops_l406_17 == 7'h0);
  assign _zz_when_Fp16Ops_l80_45 = (((_zz_when_Fp16Ops_l80_42[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_42[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_42[15],15'h0} : _zz_when_Fp16Ops_l80_42);
  assign _zz_when_Fp16Ops_l80_46 = (((scale_regs_2[14 : 10] == 5'h0) && (scale_regs_2[9 : 0] != 10'h0)) ? {scale_regs_2[15],15'h0} : scale_regs_2);
  assign _zz_dequant_fp16_2_1 = (_zz_when_Fp16Ops_l80_45[15] ^ _zz_when_Fp16Ops_l80_46[15]);
  assign _zz_when_Fp16Ops_l82_40 = (_zz_when_Fp16Ops_l80_45[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_41 = (_zz_when_Fp16Ops_l80_46[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_42 = ((_zz_when_Fp16Ops_l80_45[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_45[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_43 = ((_zz_when_Fp16Ops_l80_46[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_46[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_10 = (((_zz_when_Fp16Ops_l80_45[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_45[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_46[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_46[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_10) begin
      _zz_dequant_fp16_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_10) begin
        _zz_dequant_fp16_2 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_10) begin
          _zz_dequant_fp16_2 = {{_zz_dequant_fp16_2_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_10) begin
            _zz_dequant_fp16_2 = {_zz_dequant_fp16_2_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_10) begin
              _zz_dequant_fp16_2 = {{_zz_dequant_fp16_2_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_10) begin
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

  assign _zz_when_Fp16Ops_l112_10 = ({1'b1,_zz_when_Fp16Ops_l80_45[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_46[9 : 0]});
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
      _zz_dequant_fp16_2_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_2_2 = _zz_when_Fp16Ops_l125_32[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_10 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_10));
  assign when_Fp16Ops_l134_10 = ($signed(_zz_when_Fp16Ops_l132_10) <= $signed(8'h0));
  assign when_Fp16Ops_l82_10 = ((_zz_when_Fp16Ops_l82_42 && _zz_when_Fp16Ops_l82_41) || (_zz_when_Fp16Ops_l82_40 && _zz_when_Fp16Ops_l82_43));
  assign when_Fp16Ops_l84_10 = (_zz_when_Fp16Ops_l82_42 || _zz_when_Fp16Ops_l82_43);
  assign when_Fp16Ops_l86_10 = (_zz_when_Fp16Ops_l82_40 || _zz_when_Fp16Ops_l82_41);
  assign dequant_fp16_2 = _zz_dequant_fp16_2;
  assign _zz_when_Fp16Ops_l80_48 = accum_int_3[31];
  assign _zz_when_Fp16Ops_l400_9 = (_zz_when_Fp16Ops_l80_48 ? _zz__zz_when_Fp16Ops_l400_9 : accum_int_3);
  assign when_Fp16Ops_l380_3 = ($signed(accum_int_3) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l380_3) begin
      _zz_when_Fp16Ops_l80_47 = 16'h0;
    end else begin
      if(when_Fp16Ops_l406_3) begin
        _zz_when_Fp16Ops_l80_47 = {{_zz_when_Fp16Ops_l80_48,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l409_3) begin
          _zz_when_Fp16Ops_l80_47 = {_zz_when_Fp16Ops_l80_48,15'h0};
        end else begin
          _zz_when_Fp16Ops_l80_47 = {{_zz_when_Fp16Ops_l80_48,_zz_when_Fp16Ops_l406_23[4 : 0]},_zz_when_Fp16Ops_l80_49};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l331_24 = _zz_when_Fp16Ops_l400_9[31 : 16];
  assign _zz_when_Fp16Ops_l406_18 = (_zz_when_Fp16Ops_l331_24 == 16'h0);
  assign _zz_when_Fp16Ops_l331_25 = (_zz_when_Fp16Ops_l406_18 ? _zz_when_Fp16Ops_l400_9[15 : 0] : _zz_when_Fp16Ops_l331_24);
  assign _zz_when_Fp16Ops_l331_26 = _zz_when_Fp16Ops_l331_25[15 : 8];
  assign _zz_when_Fp16Ops_l331_27 = (_zz_when_Fp16Ops_l331_26 == 8'h0);
  assign _zz_when_Fp16Ops_l331_28 = (_zz_when_Fp16Ops_l331_27 ? _zz_when_Fp16Ops_l331_25[7 : 0] : _zz_when_Fp16Ops_l331_26);
  assign _zz_when_Fp16Ops_l331_29 = _zz_when_Fp16Ops_l331_28[7 : 4];
  assign _zz_when_Fp16Ops_l331_30 = (_zz_when_Fp16Ops_l331_29 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_31 = (_zz_when_Fp16Ops_l331_30 ? _zz_when_Fp16Ops_l331_28[3 : 0] : _zz_when_Fp16Ops_l331_29);
  assign when_Fp16Ops_l331_3 = _zz_when_Fp16Ops_l331_31[3];
  always @(*) begin
    if(when_Fp16Ops_l331_3) begin
      _zz_when_Fp16Ops_l406_19 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_3) begin
        _zz_when_Fp16Ops_l406_19 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_3) begin
          _zz_when_Fp16Ops_l406_19 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_3) begin
            _zz_when_Fp16Ops_l406_19 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l406_19 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_3 = _zz_when_Fp16Ops_l331_31[2];
  assign when_Fp16Ops_l335_3 = _zz_when_Fp16Ops_l331_31[1];
  assign when_Fp16Ops_l337_3 = _zz_when_Fp16Ops_l331_31[0];
  assign _zz_when_Fp16Ops_l406_20 = (_zz_when_Fp16Ops_l331_30 ? _zz__zz_when_Fp16Ops_l406_20 : _zz__zz_when_Fp16Ops_l406_20_2);
  assign _zz_when_Fp16Ops_l406_21 = (_zz_when_Fp16Ops_l331_27 ? _zz__zz_when_Fp16Ops_l406_21 : _zz__zz_when_Fp16Ops_l406_21_2);
  assign _zz_when_Fp16Ops_l406_22 = (_zz_when_Fp16Ops_l406_18 ? _zz__zz_when_Fp16Ops_l406_22 : _zz__zz_when_Fp16Ops_l406_22_2);
  assign _zz_when_Fp16Ops_l400_10 = (_zz_when_Fp16Ops_l400_9 <<< _zz_when_Fp16Ops_l406_22);
  assign _zz_when_Fp16Ops_l400_11 = (_zz__zz_when_Fp16Ops_l400_11 + _zz__zz_when_Fp16Ops_l400_11_2);
  assign when_Fp16Ops_l400_3 = _zz_when_Fp16Ops_l400_11[10];
  assign _zz_when_Fp16Ops_l406_23 = (_zz__zz_when_Fp16Ops_l406_23 + _zz__zz_when_Fp16Ops_l406_23_2);
  always @(*) begin
    if(when_Fp16Ops_l400_3) begin
      _zz_when_Fp16Ops_l80_49 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l80_49 = _zz_when_Fp16Ops_l400_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l406_3 = (7'h1f <= _zz_when_Fp16Ops_l406_23);
  assign when_Fp16Ops_l409_3 = (_zz_when_Fp16Ops_l406_23 == 7'h0);
  assign _zz_when_Fp16Ops_l80_50 = (((_zz_when_Fp16Ops_l80_47[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_47[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_47[15],15'h0} : _zz_when_Fp16Ops_l80_47);
  assign _zz_when_Fp16Ops_l80_51 = (((scale_regs_3[14 : 10] == 5'h0) && (scale_regs_3[9 : 0] != 10'h0)) ? {scale_regs_3[15],15'h0} : scale_regs_3);
  assign _zz_dequant_fp16_3_1 = (_zz_when_Fp16Ops_l80_50[15] ^ _zz_when_Fp16Ops_l80_51[15]);
  assign _zz_when_Fp16Ops_l82_44 = (_zz_when_Fp16Ops_l80_50[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_45 = (_zz_when_Fp16Ops_l80_51[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_46 = ((_zz_when_Fp16Ops_l80_50[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_50[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_47 = ((_zz_when_Fp16Ops_l80_51[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_51[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_11 = (((_zz_when_Fp16Ops_l80_50[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_50[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_51[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_51[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_11) begin
      _zz_dequant_fp16_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_11) begin
        _zz_dequant_fp16_3 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_11) begin
          _zz_dequant_fp16_3 = {{_zz_dequant_fp16_3_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_11) begin
            _zz_dequant_fp16_3 = {_zz_dequant_fp16_3_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_11) begin
              _zz_dequant_fp16_3 = {{_zz_dequant_fp16_3_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_11) begin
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

  assign _zz_when_Fp16Ops_l112_11 = ({1'b1,_zz_when_Fp16Ops_l80_50[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_51[9 : 0]});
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
      _zz_dequant_fp16_3_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_3_2 = _zz_when_Fp16Ops_l125_35[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_11 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_11));
  assign when_Fp16Ops_l134_11 = ($signed(_zz_when_Fp16Ops_l132_11) <= $signed(8'h0));
  assign when_Fp16Ops_l82_11 = ((_zz_when_Fp16Ops_l82_46 && _zz_when_Fp16Ops_l82_45) || (_zz_when_Fp16Ops_l82_44 && _zz_when_Fp16Ops_l82_47));
  assign when_Fp16Ops_l84_11 = (_zz_when_Fp16Ops_l82_46 || _zz_when_Fp16Ops_l82_47);
  assign when_Fp16Ops_l86_11 = (_zz_when_Fp16Ops_l82_44 || _zz_when_Fp16Ops_l82_45);
  assign dequant_fp16_3 = _zz_dequant_fp16_3;
  assign _zz_when_Fp16Ops_l80_53 = accum_int_4[31];
  assign _zz_when_Fp16Ops_l400_12 = (_zz_when_Fp16Ops_l80_53 ? _zz__zz_when_Fp16Ops_l400_12 : accum_int_4);
  assign when_Fp16Ops_l380_4 = ($signed(accum_int_4) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l380_4) begin
      _zz_when_Fp16Ops_l80_52 = 16'h0;
    end else begin
      if(when_Fp16Ops_l406_4) begin
        _zz_when_Fp16Ops_l80_52 = {{_zz_when_Fp16Ops_l80_53,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l409_4) begin
          _zz_when_Fp16Ops_l80_52 = {_zz_when_Fp16Ops_l80_53,15'h0};
        end else begin
          _zz_when_Fp16Ops_l80_52 = {{_zz_when_Fp16Ops_l80_53,_zz_when_Fp16Ops_l406_29[4 : 0]},_zz_when_Fp16Ops_l80_54};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l331_32 = _zz_when_Fp16Ops_l400_12[31 : 16];
  assign _zz_when_Fp16Ops_l406_24 = (_zz_when_Fp16Ops_l331_32 == 16'h0);
  assign _zz_when_Fp16Ops_l331_33 = (_zz_when_Fp16Ops_l406_24 ? _zz_when_Fp16Ops_l400_12[15 : 0] : _zz_when_Fp16Ops_l331_32);
  assign _zz_when_Fp16Ops_l331_34 = _zz_when_Fp16Ops_l331_33[15 : 8];
  assign _zz_when_Fp16Ops_l331_35 = (_zz_when_Fp16Ops_l331_34 == 8'h0);
  assign _zz_when_Fp16Ops_l331_36 = (_zz_when_Fp16Ops_l331_35 ? _zz_when_Fp16Ops_l331_33[7 : 0] : _zz_when_Fp16Ops_l331_34);
  assign _zz_when_Fp16Ops_l331_37 = _zz_when_Fp16Ops_l331_36[7 : 4];
  assign _zz_when_Fp16Ops_l331_38 = (_zz_when_Fp16Ops_l331_37 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_39 = (_zz_when_Fp16Ops_l331_38 ? _zz_when_Fp16Ops_l331_36[3 : 0] : _zz_when_Fp16Ops_l331_37);
  assign when_Fp16Ops_l331_4 = _zz_when_Fp16Ops_l331_39[3];
  always @(*) begin
    if(when_Fp16Ops_l331_4) begin
      _zz_when_Fp16Ops_l406_25 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_4) begin
        _zz_when_Fp16Ops_l406_25 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_4) begin
          _zz_when_Fp16Ops_l406_25 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_4) begin
            _zz_when_Fp16Ops_l406_25 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l406_25 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_4 = _zz_when_Fp16Ops_l331_39[2];
  assign when_Fp16Ops_l335_4 = _zz_when_Fp16Ops_l331_39[1];
  assign when_Fp16Ops_l337_4 = _zz_when_Fp16Ops_l331_39[0];
  assign _zz_when_Fp16Ops_l406_26 = (_zz_when_Fp16Ops_l331_38 ? _zz__zz_when_Fp16Ops_l406_26 : _zz__zz_when_Fp16Ops_l406_26_2);
  assign _zz_when_Fp16Ops_l406_27 = (_zz_when_Fp16Ops_l331_35 ? _zz__zz_when_Fp16Ops_l406_27 : _zz__zz_when_Fp16Ops_l406_27_2);
  assign _zz_when_Fp16Ops_l406_28 = (_zz_when_Fp16Ops_l406_24 ? _zz__zz_when_Fp16Ops_l406_28 : _zz__zz_when_Fp16Ops_l406_28_2);
  assign _zz_when_Fp16Ops_l400_13 = (_zz_when_Fp16Ops_l400_12 <<< _zz_when_Fp16Ops_l406_28);
  assign _zz_when_Fp16Ops_l400_14 = (_zz__zz_when_Fp16Ops_l400_14 + _zz__zz_when_Fp16Ops_l400_14_2);
  assign when_Fp16Ops_l400_4 = _zz_when_Fp16Ops_l400_14[10];
  assign _zz_when_Fp16Ops_l406_29 = (_zz__zz_when_Fp16Ops_l406_29 + _zz__zz_when_Fp16Ops_l406_29_2);
  always @(*) begin
    if(when_Fp16Ops_l400_4) begin
      _zz_when_Fp16Ops_l80_54 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l80_54 = _zz_when_Fp16Ops_l400_14[9 : 0];
    end
  end

  assign when_Fp16Ops_l406_4 = (7'h1f <= _zz_when_Fp16Ops_l406_29);
  assign when_Fp16Ops_l409_4 = (_zz_when_Fp16Ops_l406_29 == 7'h0);
  assign _zz_when_Fp16Ops_l80_55 = (((_zz_when_Fp16Ops_l80_52[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_52[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_52[15],15'h0} : _zz_when_Fp16Ops_l80_52);
  assign _zz_when_Fp16Ops_l80_56 = (((scale_regs_4[14 : 10] == 5'h0) && (scale_regs_4[9 : 0] != 10'h0)) ? {scale_regs_4[15],15'h0} : scale_regs_4);
  assign _zz_dequant_fp16_4_1 = (_zz_when_Fp16Ops_l80_55[15] ^ _zz_when_Fp16Ops_l80_56[15]);
  assign _zz_when_Fp16Ops_l82_48 = (_zz_when_Fp16Ops_l80_55[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_49 = (_zz_when_Fp16Ops_l80_56[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_50 = ((_zz_when_Fp16Ops_l80_55[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_55[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_51 = ((_zz_when_Fp16Ops_l80_56[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_56[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_12 = (((_zz_when_Fp16Ops_l80_55[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_55[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_56[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_56[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_12) begin
      _zz_dequant_fp16_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_12) begin
        _zz_dequant_fp16_4 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_12) begin
          _zz_dequant_fp16_4 = {{_zz_dequant_fp16_4_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_12) begin
            _zz_dequant_fp16_4 = {_zz_dequant_fp16_4_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_12) begin
              _zz_dequant_fp16_4 = {{_zz_dequant_fp16_4_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_12) begin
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

  assign _zz_when_Fp16Ops_l112_12 = ({1'b1,_zz_when_Fp16Ops_l80_55[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_56[9 : 0]});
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
      _zz_dequant_fp16_4_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_4_2 = _zz_when_Fp16Ops_l125_38[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_12 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_12));
  assign when_Fp16Ops_l134_12 = ($signed(_zz_when_Fp16Ops_l132_12) <= $signed(8'h0));
  assign when_Fp16Ops_l82_12 = ((_zz_when_Fp16Ops_l82_50 && _zz_when_Fp16Ops_l82_49) || (_zz_when_Fp16Ops_l82_48 && _zz_when_Fp16Ops_l82_51));
  assign when_Fp16Ops_l84_12 = (_zz_when_Fp16Ops_l82_50 || _zz_when_Fp16Ops_l82_51);
  assign when_Fp16Ops_l86_12 = (_zz_when_Fp16Ops_l82_48 || _zz_when_Fp16Ops_l82_49);
  assign dequant_fp16_4 = _zz_dequant_fp16_4;
  assign _zz_when_Fp16Ops_l80_58 = accum_int_5[31];
  assign _zz_when_Fp16Ops_l400_15 = (_zz_when_Fp16Ops_l80_58 ? _zz__zz_when_Fp16Ops_l400_15 : accum_int_5);
  assign when_Fp16Ops_l380_5 = ($signed(accum_int_5) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l380_5) begin
      _zz_when_Fp16Ops_l80_57 = 16'h0;
    end else begin
      if(when_Fp16Ops_l406_5) begin
        _zz_when_Fp16Ops_l80_57 = {{_zz_when_Fp16Ops_l80_58,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l409_5) begin
          _zz_when_Fp16Ops_l80_57 = {_zz_when_Fp16Ops_l80_58,15'h0};
        end else begin
          _zz_when_Fp16Ops_l80_57 = {{_zz_when_Fp16Ops_l80_58,_zz_when_Fp16Ops_l406_35[4 : 0]},_zz_when_Fp16Ops_l80_59};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l331_40 = _zz_when_Fp16Ops_l400_15[31 : 16];
  assign _zz_when_Fp16Ops_l406_30 = (_zz_when_Fp16Ops_l331_40 == 16'h0);
  assign _zz_when_Fp16Ops_l331_41 = (_zz_when_Fp16Ops_l406_30 ? _zz_when_Fp16Ops_l400_15[15 : 0] : _zz_when_Fp16Ops_l331_40);
  assign _zz_when_Fp16Ops_l331_42 = _zz_when_Fp16Ops_l331_41[15 : 8];
  assign _zz_when_Fp16Ops_l331_43 = (_zz_when_Fp16Ops_l331_42 == 8'h0);
  assign _zz_when_Fp16Ops_l331_44 = (_zz_when_Fp16Ops_l331_43 ? _zz_when_Fp16Ops_l331_41[7 : 0] : _zz_when_Fp16Ops_l331_42);
  assign _zz_when_Fp16Ops_l331_45 = _zz_when_Fp16Ops_l331_44[7 : 4];
  assign _zz_when_Fp16Ops_l331_46 = (_zz_when_Fp16Ops_l331_45 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_47 = (_zz_when_Fp16Ops_l331_46 ? _zz_when_Fp16Ops_l331_44[3 : 0] : _zz_when_Fp16Ops_l331_45);
  assign when_Fp16Ops_l331_5 = _zz_when_Fp16Ops_l331_47[3];
  always @(*) begin
    if(when_Fp16Ops_l331_5) begin
      _zz_when_Fp16Ops_l406_31 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_5) begin
        _zz_when_Fp16Ops_l406_31 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_5) begin
          _zz_when_Fp16Ops_l406_31 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_5) begin
            _zz_when_Fp16Ops_l406_31 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l406_31 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_5 = _zz_when_Fp16Ops_l331_47[2];
  assign when_Fp16Ops_l335_5 = _zz_when_Fp16Ops_l331_47[1];
  assign when_Fp16Ops_l337_5 = _zz_when_Fp16Ops_l331_47[0];
  assign _zz_when_Fp16Ops_l406_32 = (_zz_when_Fp16Ops_l331_46 ? _zz__zz_when_Fp16Ops_l406_32 : _zz__zz_when_Fp16Ops_l406_32_2);
  assign _zz_when_Fp16Ops_l406_33 = (_zz_when_Fp16Ops_l331_43 ? _zz__zz_when_Fp16Ops_l406_33 : _zz__zz_when_Fp16Ops_l406_33_2);
  assign _zz_when_Fp16Ops_l406_34 = (_zz_when_Fp16Ops_l406_30 ? _zz__zz_when_Fp16Ops_l406_34 : _zz__zz_when_Fp16Ops_l406_34_2);
  assign _zz_when_Fp16Ops_l400_16 = (_zz_when_Fp16Ops_l400_15 <<< _zz_when_Fp16Ops_l406_34);
  assign _zz_when_Fp16Ops_l400_17 = (_zz__zz_when_Fp16Ops_l400_17 + _zz__zz_when_Fp16Ops_l400_17_2);
  assign when_Fp16Ops_l400_5 = _zz_when_Fp16Ops_l400_17[10];
  assign _zz_when_Fp16Ops_l406_35 = (_zz__zz_when_Fp16Ops_l406_35 + _zz__zz_when_Fp16Ops_l406_35_2);
  always @(*) begin
    if(when_Fp16Ops_l400_5) begin
      _zz_when_Fp16Ops_l80_59 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l80_59 = _zz_when_Fp16Ops_l400_17[9 : 0];
    end
  end

  assign when_Fp16Ops_l406_5 = (7'h1f <= _zz_when_Fp16Ops_l406_35);
  assign when_Fp16Ops_l409_5 = (_zz_when_Fp16Ops_l406_35 == 7'h0);
  assign _zz_when_Fp16Ops_l80_60 = (((_zz_when_Fp16Ops_l80_57[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_57[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_57[15],15'h0} : _zz_when_Fp16Ops_l80_57);
  assign _zz_when_Fp16Ops_l80_61 = (((scale_regs_5[14 : 10] == 5'h0) && (scale_regs_5[9 : 0] != 10'h0)) ? {scale_regs_5[15],15'h0} : scale_regs_5);
  assign _zz_dequant_fp16_5_1 = (_zz_when_Fp16Ops_l80_60[15] ^ _zz_when_Fp16Ops_l80_61[15]);
  assign _zz_when_Fp16Ops_l82_52 = (_zz_when_Fp16Ops_l80_60[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_53 = (_zz_when_Fp16Ops_l80_61[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_54 = ((_zz_when_Fp16Ops_l80_60[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_60[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_55 = ((_zz_when_Fp16Ops_l80_61[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_61[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_13 = (((_zz_when_Fp16Ops_l80_60[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_60[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_61[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_61[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_13) begin
      _zz_dequant_fp16_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_13) begin
        _zz_dequant_fp16_5 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_13) begin
          _zz_dequant_fp16_5 = {{_zz_dequant_fp16_5_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_13) begin
            _zz_dequant_fp16_5 = {_zz_dequant_fp16_5_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_13) begin
              _zz_dequant_fp16_5 = {{_zz_dequant_fp16_5_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_13) begin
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

  assign _zz_when_Fp16Ops_l112_13 = ({1'b1,_zz_when_Fp16Ops_l80_60[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_61[9 : 0]});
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
      _zz_dequant_fp16_5_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_5_2 = _zz_when_Fp16Ops_l125_41[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_13 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_13));
  assign when_Fp16Ops_l134_13 = ($signed(_zz_when_Fp16Ops_l132_13) <= $signed(8'h0));
  assign when_Fp16Ops_l82_13 = ((_zz_when_Fp16Ops_l82_54 && _zz_when_Fp16Ops_l82_53) || (_zz_when_Fp16Ops_l82_52 && _zz_when_Fp16Ops_l82_55));
  assign when_Fp16Ops_l84_13 = (_zz_when_Fp16Ops_l82_54 || _zz_when_Fp16Ops_l82_55);
  assign when_Fp16Ops_l86_13 = (_zz_when_Fp16Ops_l82_52 || _zz_when_Fp16Ops_l82_53);
  assign dequant_fp16_5 = _zz_dequant_fp16_5;
  assign _zz_when_Fp16Ops_l80_63 = accum_int_6[31];
  assign _zz_when_Fp16Ops_l400_18 = (_zz_when_Fp16Ops_l80_63 ? _zz__zz_when_Fp16Ops_l400_18 : accum_int_6);
  assign when_Fp16Ops_l380_6 = ($signed(accum_int_6) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l380_6) begin
      _zz_when_Fp16Ops_l80_62 = 16'h0;
    end else begin
      if(when_Fp16Ops_l406_6) begin
        _zz_when_Fp16Ops_l80_62 = {{_zz_when_Fp16Ops_l80_63,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l409_6) begin
          _zz_when_Fp16Ops_l80_62 = {_zz_when_Fp16Ops_l80_63,15'h0};
        end else begin
          _zz_when_Fp16Ops_l80_62 = {{_zz_when_Fp16Ops_l80_63,_zz_when_Fp16Ops_l406_41[4 : 0]},_zz_when_Fp16Ops_l80_64};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l331_48 = _zz_when_Fp16Ops_l400_18[31 : 16];
  assign _zz_when_Fp16Ops_l406_36 = (_zz_when_Fp16Ops_l331_48 == 16'h0);
  assign _zz_when_Fp16Ops_l331_49 = (_zz_when_Fp16Ops_l406_36 ? _zz_when_Fp16Ops_l400_18[15 : 0] : _zz_when_Fp16Ops_l331_48);
  assign _zz_when_Fp16Ops_l331_50 = _zz_when_Fp16Ops_l331_49[15 : 8];
  assign _zz_when_Fp16Ops_l331_51 = (_zz_when_Fp16Ops_l331_50 == 8'h0);
  assign _zz_when_Fp16Ops_l331_52 = (_zz_when_Fp16Ops_l331_51 ? _zz_when_Fp16Ops_l331_49[7 : 0] : _zz_when_Fp16Ops_l331_50);
  assign _zz_when_Fp16Ops_l331_53 = _zz_when_Fp16Ops_l331_52[7 : 4];
  assign _zz_when_Fp16Ops_l331_54 = (_zz_when_Fp16Ops_l331_53 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_55 = (_zz_when_Fp16Ops_l331_54 ? _zz_when_Fp16Ops_l331_52[3 : 0] : _zz_when_Fp16Ops_l331_53);
  assign when_Fp16Ops_l331_6 = _zz_when_Fp16Ops_l331_55[3];
  always @(*) begin
    if(when_Fp16Ops_l331_6) begin
      _zz_when_Fp16Ops_l406_37 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_6) begin
        _zz_when_Fp16Ops_l406_37 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_6) begin
          _zz_when_Fp16Ops_l406_37 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_6) begin
            _zz_when_Fp16Ops_l406_37 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l406_37 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_6 = _zz_when_Fp16Ops_l331_55[2];
  assign when_Fp16Ops_l335_6 = _zz_when_Fp16Ops_l331_55[1];
  assign when_Fp16Ops_l337_6 = _zz_when_Fp16Ops_l331_55[0];
  assign _zz_when_Fp16Ops_l406_38 = (_zz_when_Fp16Ops_l331_54 ? _zz__zz_when_Fp16Ops_l406_38 : _zz__zz_when_Fp16Ops_l406_38_2);
  assign _zz_when_Fp16Ops_l406_39 = (_zz_when_Fp16Ops_l331_51 ? _zz__zz_when_Fp16Ops_l406_39 : _zz__zz_when_Fp16Ops_l406_39_2);
  assign _zz_when_Fp16Ops_l406_40 = (_zz_when_Fp16Ops_l406_36 ? _zz__zz_when_Fp16Ops_l406_40 : _zz__zz_when_Fp16Ops_l406_40_2);
  assign _zz_when_Fp16Ops_l400_19 = (_zz_when_Fp16Ops_l400_18 <<< _zz_when_Fp16Ops_l406_40);
  assign _zz_when_Fp16Ops_l400_20 = (_zz__zz_when_Fp16Ops_l400_20 + _zz__zz_when_Fp16Ops_l400_20_2);
  assign when_Fp16Ops_l400_6 = _zz_when_Fp16Ops_l400_20[10];
  assign _zz_when_Fp16Ops_l406_41 = (_zz__zz_when_Fp16Ops_l406_41 + _zz__zz_when_Fp16Ops_l406_41_2);
  always @(*) begin
    if(when_Fp16Ops_l400_6) begin
      _zz_when_Fp16Ops_l80_64 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l80_64 = _zz_when_Fp16Ops_l400_20[9 : 0];
    end
  end

  assign when_Fp16Ops_l406_6 = (7'h1f <= _zz_when_Fp16Ops_l406_41);
  assign when_Fp16Ops_l409_6 = (_zz_when_Fp16Ops_l406_41 == 7'h0);
  assign _zz_when_Fp16Ops_l80_65 = (((_zz_when_Fp16Ops_l80_62[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_62[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_62[15],15'h0} : _zz_when_Fp16Ops_l80_62);
  assign _zz_when_Fp16Ops_l80_66 = (((scale_regs_6[14 : 10] == 5'h0) && (scale_regs_6[9 : 0] != 10'h0)) ? {scale_regs_6[15],15'h0} : scale_regs_6);
  assign _zz_dequant_fp16_6_1 = (_zz_when_Fp16Ops_l80_65[15] ^ _zz_when_Fp16Ops_l80_66[15]);
  assign _zz_when_Fp16Ops_l82_56 = (_zz_when_Fp16Ops_l80_65[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_57 = (_zz_when_Fp16Ops_l80_66[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_58 = ((_zz_when_Fp16Ops_l80_65[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_65[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_59 = ((_zz_when_Fp16Ops_l80_66[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_66[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_14 = (((_zz_when_Fp16Ops_l80_65[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_65[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_66[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_66[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_14) begin
      _zz_dequant_fp16_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_14) begin
        _zz_dequant_fp16_6 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_14) begin
          _zz_dequant_fp16_6 = {{_zz_dequant_fp16_6_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_14) begin
            _zz_dequant_fp16_6 = {_zz_dequant_fp16_6_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_14) begin
              _zz_dequant_fp16_6 = {{_zz_dequant_fp16_6_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_14) begin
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

  assign _zz_when_Fp16Ops_l112_14 = ({1'b1,_zz_when_Fp16Ops_l80_65[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_66[9 : 0]});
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
      _zz_dequant_fp16_6_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_6_2 = _zz_when_Fp16Ops_l125_44[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_14 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_14));
  assign when_Fp16Ops_l134_14 = ($signed(_zz_when_Fp16Ops_l132_14) <= $signed(8'h0));
  assign when_Fp16Ops_l82_14 = ((_zz_when_Fp16Ops_l82_58 && _zz_when_Fp16Ops_l82_57) || (_zz_when_Fp16Ops_l82_56 && _zz_when_Fp16Ops_l82_59));
  assign when_Fp16Ops_l84_14 = (_zz_when_Fp16Ops_l82_58 || _zz_when_Fp16Ops_l82_59);
  assign when_Fp16Ops_l86_14 = (_zz_when_Fp16Ops_l82_56 || _zz_when_Fp16Ops_l82_57);
  assign dequant_fp16_6 = _zz_dequant_fp16_6;
  assign _zz_when_Fp16Ops_l80_68 = accum_int_7[31];
  assign _zz_when_Fp16Ops_l400_21 = (_zz_when_Fp16Ops_l80_68 ? _zz__zz_when_Fp16Ops_l400_21 : accum_int_7);
  assign when_Fp16Ops_l380_7 = ($signed(accum_int_7) == $signed(32'h0));
  always @(*) begin
    if(when_Fp16Ops_l380_7) begin
      _zz_when_Fp16Ops_l80_67 = 16'h0;
    end else begin
      if(when_Fp16Ops_l406_7) begin
        _zz_when_Fp16Ops_l80_67 = {{_zz_when_Fp16Ops_l80_68,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l409_7) begin
          _zz_when_Fp16Ops_l80_67 = {_zz_when_Fp16Ops_l80_68,15'h0};
        end else begin
          _zz_when_Fp16Ops_l80_67 = {{_zz_when_Fp16Ops_l80_68,_zz_when_Fp16Ops_l406_47[4 : 0]},_zz_when_Fp16Ops_l80_69};
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l331_56 = _zz_when_Fp16Ops_l400_21[31 : 16];
  assign _zz_when_Fp16Ops_l406_42 = (_zz_when_Fp16Ops_l331_56 == 16'h0);
  assign _zz_when_Fp16Ops_l331_57 = (_zz_when_Fp16Ops_l406_42 ? _zz_when_Fp16Ops_l400_21[15 : 0] : _zz_when_Fp16Ops_l331_56);
  assign _zz_when_Fp16Ops_l331_58 = _zz_when_Fp16Ops_l331_57[15 : 8];
  assign _zz_when_Fp16Ops_l331_59 = (_zz_when_Fp16Ops_l331_58 == 8'h0);
  assign _zz_when_Fp16Ops_l331_60 = (_zz_when_Fp16Ops_l331_59 ? _zz_when_Fp16Ops_l331_57[7 : 0] : _zz_when_Fp16Ops_l331_58);
  assign _zz_when_Fp16Ops_l331_61 = _zz_when_Fp16Ops_l331_60[7 : 4];
  assign _zz_when_Fp16Ops_l331_62 = (_zz_when_Fp16Ops_l331_61 == 4'b0000);
  assign _zz_when_Fp16Ops_l331_63 = (_zz_when_Fp16Ops_l331_62 ? _zz_when_Fp16Ops_l331_60[3 : 0] : _zz_when_Fp16Ops_l331_61);
  assign when_Fp16Ops_l331_7 = _zz_when_Fp16Ops_l331_63[3];
  always @(*) begin
    if(when_Fp16Ops_l331_7) begin
      _zz_when_Fp16Ops_l406_43 = 3'b000;
    end else begin
      if(when_Fp16Ops_l333_7) begin
        _zz_when_Fp16Ops_l406_43 = 3'b001;
      end else begin
        if(when_Fp16Ops_l335_7) begin
          _zz_when_Fp16Ops_l406_43 = 3'b010;
        end else begin
          if(when_Fp16Ops_l337_7) begin
            _zz_when_Fp16Ops_l406_43 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l406_43 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l333_7 = _zz_when_Fp16Ops_l331_63[2];
  assign when_Fp16Ops_l335_7 = _zz_when_Fp16Ops_l331_63[1];
  assign when_Fp16Ops_l337_7 = _zz_when_Fp16Ops_l331_63[0];
  assign _zz_when_Fp16Ops_l406_44 = (_zz_when_Fp16Ops_l331_62 ? _zz__zz_when_Fp16Ops_l406_44 : _zz__zz_when_Fp16Ops_l406_44_2);
  assign _zz_when_Fp16Ops_l406_45 = (_zz_when_Fp16Ops_l331_59 ? _zz__zz_when_Fp16Ops_l406_45 : _zz__zz_when_Fp16Ops_l406_45_2);
  assign _zz_when_Fp16Ops_l406_46 = (_zz_when_Fp16Ops_l406_42 ? _zz__zz_when_Fp16Ops_l406_46 : _zz__zz_when_Fp16Ops_l406_46_2);
  assign _zz_when_Fp16Ops_l400_22 = (_zz_when_Fp16Ops_l400_21 <<< _zz_when_Fp16Ops_l406_46);
  assign _zz_when_Fp16Ops_l400_23 = (_zz__zz_when_Fp16Ops_l400_23 + _zz__zz_when_Fp16Ops_l400_23_2);
  assign when_Fp16Ops_l400_7 = _zz_when_Fp16Ops_l400_23[10];
  assign _zz_when_Fp16Ops_l406_47 = (_zz__zz_when_Fp16Ops_l406_47 + _zz__zz_when_Fp16Ops_l406_47_2);
  always @(*) begin
    if(when_Fp16Ops_l400_7) begin
      _zz_when_Fp16Ops_l80_69 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l80_69 = _zz_when_Fp16Ops_l400_23[9 : 0];
    end
  end

  assign when_Fp16Ops_l406_7 = (7'h1f <= _zz_when_Fp16Ops_l406_47);
  assign when_Fp16Ops_l409_7 = (_zz_when_Fp16Ops_l406_47 == 7'h0);
  assign _zz_when_Fp16Ops_l80_70 = (((_zz_when_Fp16Ops_l80_67[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l80_67[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l80_67[15],15'h0} : _zz_when_Fp16Ops_l80_67);
  assign _zz_when_Fp16Ops_l80_71 = (((scale_regs_7[14 : 10] == 5'h0) && (scale_regs_7[9 : 0] != 10'h0)) ? {scale_regs_7[15],15'h0} : scale_regs_7);
  assign _zz_dequant_fp16_7_1 = (_zz_when_Fp16Ops_l80_70[15] ^ _zz_when_Fp16Ops_l80_71[15]);
  assign _zz_when_Fp16Ops_l82_60 = (_zz_when_Fp16Ops_l80_70[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_61 = (_zz_when_Fp16Ops_l80_71[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_62 = ((_zz_when_Fp16Ops_l80_70[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_70[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_63 = ((_zz_when_Fp16Ops_l80_71[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_71[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_15 = (((_zz_when_Fp16Ops_l80_70[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_70[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_71[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_71[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_15) begin
      _zz_dequant_fp16_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_15) begin
        _zz_dequant_fp16_7 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_15) begin
          _zz_dequant_fp16_7 = {{_zz_dequant_fp16_7_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_15) begin
            _zz_dequant_fp16_7 = {_zz_dequant_fp16_7_1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_15) begin
              _zz_dequant_fp16_7 = {{_zz_dequant_fp16_7_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_15) begin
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

  assign _zz_when_Fp16Ops_l112_15 = ({1'b1,_zz_when_Fp16Ops_l80_70[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l80_71[9 : 0]});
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
      _zz_dequant_fp16_7_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_7_2 = _zz_when_Fp16Ops_l125_47[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_15 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l132_15));
  assign when_Fp16Ops_l134_15 = ($signed(_zz_when_Fp16Ops_l132_15) <= $signed(8'h0));
  assign when_Fp16Ops_l82_15 = ((_zz_when_Fp16Ops_l82_62 && _zz_when_Fp16Ops_l82_61) || (_zz_when_Fp16Ops_l82_60 && _zz_when_Fp16Ops_l82_63));
  assign when_Fp16Ops_l84_15 = (_zz_when_Fp16Ops_l82_62 || _zz_when_Fp16Ops_l82_63);
  assign when_Fp16Ops_l86_15 = (_zz_when_Fp16Ops_l82_60 || _zz_when_Fp16Ops_l82_61);
  assign dequant_fp16_7 = _zz_dequant_fp16_7;
  assign when_MacArrayV1_l219 = (! io_accum);
  assign when_MacArrayV1_l233 = (lat_mode == MODE_FP16);
  assign when_MacArrayV1_l236 = (fp_row_idx == 3'b000);
  assign _zz_when_Fp16Ops_l188_6 = (((accum_fp_0[14 : 10] == 5'h0) && (accum_fp_0[9 : 0] != 10'h0)) ? {accum_fp_0[15],15'h0} : accum_fp_0);
  assign _zz_when_Fp16Ops_l190_6 = (((fp_dot_result[14 : 10] == 5'h0) && (fp_dot_result[9 : 0] != 10'h0)) ? {fp_dot_result[15],15'h0} : fp_dot_result);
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
      _zz_accum_fp_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_7) begin
        if(when_Fp16Ops_l177_7) begin
          _zz_accum_fp_0 = 16'h7e00;
        end else begin
          _zz_accum_fp_0 = _zz_when_Fp16Ops_l188_6;
        end
      end else begin
        if(when_Fp16Ops_l182_7) begin
          _zz_accum_fp_0 = _zz_when_Fp16Ops_l188_6;
        end else begin
          if(when_Fp16Ops_l184_7) begin
            _zz_accum_fp_0 = _zz_when_Fp16Ops_l190_6;
          end else begin
            if(when_Fp16Ops_l186_7) begin
              _zz_accum_fp_0 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_7) begin
                _zz_accum_fp_0 = _zz_when_Fp16Ops_l190_6;
              end else begin
                if(when_Fp16Ops_l190_7) begin
                  _zz_accum_fp_0 = _zz_when_Fp16Ops_l188_6;
                end else begin
                  if(when_Fp16Ops_l236_7) begin
                    _zz_accum_fp_0 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_7) begin
                      _zz_accum_fp_0 = {{_zz_when_Fp16Ops_l228_30,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_7) begin
                        _zz_accum_fp_0 = {_zz_when_Fp16Ops_l228_30,15'h0};
                      end else begin
                        _zz_accum_fp_0 = {{_zz_when_Fp16Ops_l228_30,_zz__zz_accum_fp_0},_zz_accum_fp_0_1};
                      end
                    end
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
      _zz_accum_fp_0_1 = 10'h0;
    end else begin
      _zz_accum_fp_0_1 = _zz_when_Fp16Ops_l302_15[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_7 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_6));
  assign when_Fp16Ops_l310_7 = ($signed(_zz_when_Fp16Ops_l308_6) <= $signed(8'h0));
  assign when_Fp16Ops_l176_7 = (when_Fp16Ops_l182_7 && when_Fp16Ops_l184_7);
  assign when_Fp16Ops_l186_7 = (when_Fp16Ops_l188_7 && when_Fp16Ops_l190_7);
  assign when_MacArrayV1_l236_1 = (fp_row_idx == 3'b001);
  assign _zz_when_Fp16Ops_l188_7 = (((accum_fp_1[14 : 10] == 5'h0) && (accum_fp_1[9 : 0] != 10'h0)) ? {accum_fp_1[15],15'h0} : accum_fp_1);
  assign _zz_when_Fp16Ops_l190_7 = (((fp_dot_result[14 : 10] == 5'h0) && (fp_dot_result[9 : 0] != 10'h0)) ? {fp_dot_result[15],15'h0} : fp_dot_result);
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
      _zz_accum_fp_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_8) begin
        if(when_Fp16Ops_l177_8) begin
          _zz_accum_fp_1 = 16'h7e00;
        end else begin
          _zz_accum_fp_1 = _zz_when_Fp16Ops_l188_7;
        end
      end else begin
        if(when_Fp16Ops_l182_8) begin
          _zz_accum_fp_1 = _zz_when_Fp16Ops_l188_7;
        end else begin
          if(when_Fp16Ops_l184_8) begin
            _zz_accum_fp_1 = _zz_when_Fp16Ops_l190_7;
          end else begin
            if(when_Fp16Ops_l186_8) begin
              _zz_accum_fp_1 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_8) begin
                _zz_accum_fp_1 = _zz_when_Fp16Ops_l190_7;
              end else begin
                if(when_Fp16Ops_l190_8) begin
                  _zz_accum_fp_1 = _zz_when_Fp16Ops_l188_7;
                end else begin
                  if(when_Fp16Ops_l236_8) begin
                    _zz_accum_fp_1 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_8) begin
                      _zz_accum_fp_1 = {{_zz_when_Fp16Ops_l228_34,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_8) begin
                        _zz_accum_fp_1 = {_zz_when_Fp16Ops_l228_34,15'h0};
                      end else begin
                        _zz_accum_fp_1 = {{_zz_when_Fp16Ops_l228_34,_zz__zz_accum_fp_1},_zz_accum_fp_1_1};
                      end
                    end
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
      _zz_accum_fp_1_1 = 10'h0;
    end else begin
      _zz_accum_fp_1_1 = _zz_when_Fp16Ops_l302_17[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_8 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_7));
  assign when_Fp16Ops_l310_8 = ($signed(_zz_when_Fp16Ops_l308_7) <= $signed(8'h0));
  assign when_Fp16Ops_l176_8 = (when_Fp16Ops_l182_8 && when_Fp16Ops_l184_8);
  assign when_Fp16Ops_l186_8 = (when_Fp16Ops_l188_8 && when_Fp16Ops_l190_8);
  assign when_MacArrayV1_l236_2 = (fp_row_idx == 3'b010);
  assign _zz_when_Fp16Ops_l188_8 = (((accum_fp_2[14 : 10] == 5'h0) && (accum_fp_2[9 : 0] != 10'h0)) ? {accum_fp_2[15],15'h0} : accum_fp_2);
  assign _zz_when_Fp16Ops_l190_8 = (((fp_dot_result[14 : 10] == 5'h0) && (fp_dot_result[9 : 0] != 10'h0)) ? {fp_dot_result[15],15'h0} : fp_dot_result);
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
      _zz_accum_fp_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_9) begin
        if(when_Fp16Ops_l177_9) begin
          _zz_accum_fp_2 = 16'h7e00;
        end else begin
          _zz_accum_fp_2 = _zz_when_Fp16Ops_l188_8;
        end
      end else begin
        if(when_Fp16Ops_l182_9) begin
          _zz_accum_fp_2 = _zz_when_Fp16Ops_l188_8;
        end else begin
          if(when_Fp16Ops_l184_9) begin
            _zz_accum_fp_2 = _zz_when_Fp16Ops_l190_8;
          end else begin
            if(when_Fp16Ops_l186_9) begin
              _zz_accum_fp_2 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_9) begin
                _zz_accum_fp_2 = _zz_when_Fp16Ops_l190_8;
              end else begin
                if(when_Fp16Ops_l190_9) begin
                  _zz_accum_fp_2 = _zz_when_Fp16Ops_l188_8;
                end else begin
                  if(when_Fp16Ops_l236_9) begin
                    _zz_accum_fp_2 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_9) begin
                      _zz_accum_fp_2 = {{_zz_when_Fp16Ops_l228_38,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_9) begin
                        _zz_accum_fp_2 = {_zz_when_Fp16Ops_l228_38,15'h0};
                      end else begin
                        _zz_accum_fp_2 = {{_zz_when_Fp16Ops_l228_38,_zz__zz_accum_fp_2},_zz_accum_fp_2_1};
                      end
                    end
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
      _zz_accum_fp_2_1 = 10'h0;
    end else begin
      _zz_accum_fp_2_1 = _zz_when_Fp16Ops_l302_19[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_9 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_8));
  assign when_Fp16Ops_l310_9 = ($signed(_zz_when_Fp16Ops_l308_8) <= $signed(8'h0));
  assign when_Fp16Ops_l176_9 = (when_Fp16Ops_l182_9 && when_Fp16Ops_l184_9);
  assign when_Fp16Ops_l186_9 = (when_Fp16Ops_l188_9 && when_Fp16Ops_l190_9);
  assign when_MacArrayV1_l236_3 = (fp_row_idx == 3'b011);
  assign _zz_when_Fp16Ops_l188_9 = (((accum_fp_3[14 : 10] == 5'h0) && (accum_fp_3[9 : 0] != 10'h0)) ? {accum_fp_3[15],15'h0} : accum_fp_3);
  assign _zz_when_Fp16Ops_l190_9 = (((fp_dot_result[14 : 10] == 5'h0) && (fp_dot_result[9 : 0] != 10'h0)) ? {fp_dot_result[15],15'h0} : fp_dot_result);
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
      _zz_accum_fp_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_10) begin
        if(when_Fp16Ops_l177_10) begin
          _zz_accum_fp_3 = 16'h7e00;
        end else begin
          _zz_accum_fp_3 = _zz_when_Fp16Ops_l188_9;
        end
      end else begin
        if(when_Fp16Ops_l182_10) begin
          _zz_accum_fp_3 = _zz_when_Fp16Ops_l188_9;
        end else begin
          if(when_Fp16Ops_l184_10) begin
            _zz_accum_fp_3 = _zz_when_Fp16Ops_l190_9;
          end else begin
            if(when_Fp16Ops_l186_10) begin
              _zz_accum_fp_3 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_10) begin
                _zz_accum_fp_3 = _zz_when_Fp16Ops_l190_9;
              end else begin
                if(when_Fp16Ops_l190_10) begin
                  _zz_accum_fp_3 = _zz_when_Fp16Ops_l188_9;
                end else begin
                  if(when_Fp16Ops_l236_10) begin
                    _zz_accum_fp_3 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_10) begin
                      _zz_accum_fp_3 = {{_zz_when_Fp16Ops_l228_42,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_10) begin
                        _zz_accum_fp_3 = {_zz_when_Fp16Ops_l228_42,15'h0};
                      end else begin
                        _zz_accum_fp_3 = {{_zz_when_Fp16Ops_l228_42,_zz__zz_accum_fp_3},_zz_accum_fp_3_1};
                      end
                    end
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
      _zz_accum_fp_3_1 = 10'h0;
    end else begin
      _zz_accum_fp_3_1 = _zz_when_Fp16Ops_l302_21[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_10 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_9));
  assign when_Fp16Ops_l310_10 = ($signed(_zz_when_Fp16Ops_l308_9) <= $signed(8'h0));
  assign when_Fp16Ops_l176_10 = (when_Fp16Ops_l182_10 && when_Fp16Ops_l184_10);
  assign when_Fp16Ops_l186_10 = (when_Fp16Ops_l188_10 && when_Fp16Ops_l190_10);
  assign when_MacArrayV1_l236_4 = (fp_row_idx == 3'b100);
  assign _zz_when_Fp16Ops_l188_10 = (((accum_fp_4[14 : 10] == 5'h0) && (accum_fp_4[9 : 0] != 10'h0)) ? {accum_fp_4[15],15'h0} : accum_fp_4);
  assign _zz_when_Fp16Ops_l190_10 = (((fp_dot_result[14 : 10] == 5'h0) && (fp_dot_result[9 : 0] != 10'h0)) ? {fp_dot_result[15],15'h0} : fp_dot_result);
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
      _zz_accum_fp_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_11) begin
        if(when_Fp16Ops_l177_11) begin
          _zz_accum_fp_4 = 16'h7e00;
        end else begin
          _zz_accum_fp_4 = _zz_when_Fp16Ops_l188_10;
        end
      end else begin
        if(when_Fp16Ops_l182_11) begin
          _zz_accum_fp_4 = _zz_when_Fp16Ops_l188_10;
        end else begin
          if(when_Fp16Ops_l184_11) begin
            _zz_accum_fp_4 = _zz_when_Fp16Ops_l190_10;
          end else begin
            if(when_Fp16Ops_l186_11) begin
              _zz_accum_fp_4 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_11) begin
                _zz_accum_fp_4 = _zz_when_Fp16Ops_l190_10;
              end else begin
                if(when_Fp16Ops_l190_11) begin
                  _zz_accum_fp_4 = _zz_when_Fp16Ops_l188_10;
                end else begin
                  if(when_Fp16Ops_l236_11) begin
                    _zz_accum_fp_4 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_11) begin
                      _zz_accum_fp_4 = {{_zz_when_Fp16Ops_l228_46,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_11) begin
                        _zz_accum_fp_4 = {_zz_when_Fp16Ops_l228_46,15'h0};
                      end else begin
                        _zz_accum_fp_4 = {{_zz_when_Fp16Ops_l228_46,_zz__zz_accum_fp_4},_zz_accum_fp_4_1};
                      end
                    end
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
      _zz_accum_fp_4_1 = 10'h0;
    end else begin
      _zz_accum_fp_4_1 = _zz_when_Fp16Ops_l302_23[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_11 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_10));
  assign when_Fp16Ops_l310_11 = ($signed(_zz_when_Fp16Ops_l308_10) <= $signed(8'h0));
  assign when_Fp16Ops_l176_11 = (when_Fp16Ops_l182_11 && when_Fp16Ops_l184_11);
  assign when_Fp16Ops_l186_11 = (when_Fp16Ops_l188_11 && when_Fp16Ops_l190_11);
  assign when_MacArrayV1_l236_5 = (fp_row_idx == 3'b101);
  assign _zz_when_Fp16Ops_l188_11 = (((accum_fp_5[14 : 10] == 5'h0) && (accum_fp_5[9 : 0] != 10'h0)) ? {accum_fp_5[15],15'h0} : accum_fp_5);
  assign _zz_when_Fp16Ops_l190_11 = (((fp_dot_result[14 : 10] == 5'h0) && (fp_dot_result[9 : 0] != 10'h0)) ? {fp_dot_result[15],15'h0} : fp_dot_result);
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
      _zz_accum_fp_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_12) begin
        if(when_Fp16Ops_l177_12) begin
          _zz_accum_fp_5 = 16'h7e00;
        end else begin
          _zz_accum_fp_5 = _zz_when_Fp16Ops_l188_11;
        end
      end else begin
        if(when_Fp16Ops_l182_12) begin
          _zz_accum_fp_5 = _zz_when_Fp16Ops_l188_11;
        end else begin
          if(when_Fp16Ops_l184_12) begin
            _zz_accum_fp_5 = _zz_when_Fp16Ops_l190_11;
          end else begin
            if(when_Fp16Ops_l186_12) begin
              _zz_accum_fp_5 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_12) begin
                _zz_accum_fp_5 = _zz_when_Fp16Ops_l190_11;
              end else begin
                if(when_Fp16Ops_l190_12) begin
                  _zz_accum_fp_5 = _zz_when_Fp16Ops_l188_11;
                end else begin
                  if(when_Fp16Ops_l236_12) begin
                    _zz_accum_fp_5 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_12) begin
                      _zz_accum_fp_5 = {{_zz_when_Fp16Ops_l228_50,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_12) begin
                        _zz_accum_fp_5 = {_zz_when_Fp16Ops_l228_50,15'h0};
                      end else begin
                        _zz_accum_fp_5 = {{_zz_when_Fp16Ops_l228_50,_zz__zz_accum_fp_5},_zz_accum_fp_5_1};
                      end
                    end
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
      _zz_accum_fp_5_1 = 10'h0;
    end else begin
      _zz_accum_fp_5_1 = _zz_when_Fp16Ops_l302_25[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_12 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_11));
  assign when_Fp16Ops_l310_12 = ($signed(_zz_when_Fp16Ops_l308_11) <= $signed(8'h0));
  assign when_Fp16Ops_l176_12 = (when_Fp16Ops_l182_12 && when_Fp16Ops_l184_12);
  assign when_Fp16Ops_l186_12 = (when_Fp16Ops_l188_12 && when_Fp16Ops_l190_12);
  assign when_MacArrayV1_l236_6 = (fp_row_idx == 3'b110);
  assign _zz_when_Fp16Ops_l188_12 = (((accum_fp_6[14 : 10] == 5'h0) && (accum_fp_6[9 : 0] != 10'h0)) ? {accum_fp_6[15],15'h0} : accum_fp_6);
  assign _zz_when_Fp16Ops_l190_12 = (((fp_dot_result[14 : 10] == 5'h0) && (fp_dot_result[9 : 0] != 10'h0)) ? {fp_dot_result[15],15'h0} : fp_dot_result);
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
      _zz_accum_fp_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_13) begin
        if(when_Fp16Ops_l177_13) begin
          _zz_accum_fp_6 = 16'h7e00;
        end else begin
          _zz_accum_fp_6 = _zz_when_Fp16Ops_l188_12;
        end
      end else begin
        if(when_Fp16Ops_l182_13) begin
          _zz_accum_fp_6 = _zz_when_Fp16Ops_l188_12;
        end else begin
          if(when_Fp16Ops_l184_13) begin
            _zz_accum_fp_6 = _zz_when_Fp16Ops_l190_12;
          end else begin
            if(when_Fp16Ops_l186_13) begin
              _zz_accum_fp_6 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_13) begin
                _zz_accum_fp_6 = _zz_when_Fp16Ops_l190_12;
              end else begin
                if(when_Fp16Ops_l190_13) begin
                  _zz_accum_fp_6 = _zz_when_Fp16Ops_l188_12;
                end else begin
                  if(when_Fp16Ops_l236_13) begin
                    _zz_accum_fp_6 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_13) begin
                      _zz_accum_fp_6 = {{_zz_when_Fp16Ops_l228_54,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_13) begin
                        _zz_accum_fp_6 = {_zz_when_Fp16Ops_l228_54,15'h0};
                      end else begin
                        _zz_accum_fp_6 = {{_zz_when_Fp16Ops_l228_54,_zz__zz_accum_fp_6},_zz_accum_fp_6_1};
                      end
                    end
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
      _zz_accum_fp_6_1 = 10'h0;
    end else begin
      _zz_accum_fp_6_1 = _zz_when_Fp16Ops_l302_27[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_13 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_12));
  assign when_Fp16Ops_l310_13 = ($signed(_zz_when_Fp16Ops_l308_12) <= $signed(8'h0));
  assign when_Fp16Ops_l176_13 = (when_Fp16Ops_l182_13 && when_Fp16Ops_l184_13);
  assign when_Fp16Ops_l186_13 = (when_Fp16Ops_l188_13 && when_Fp16Ops_l190_13);
  assign when_MacArrayV1_l236_7 = (fp_row_idx == 3'b111);
  assign _zz_when_Fp16Ops_l188_13 = (((accum_fp_7[14 : 10] == 5'h0) && (accum_fp_7[9 : 0] != 10'h0)) ? {accum_fp_7[15],15'h0} : accum_fp_7);
  assign _zz_when_Fp16Ops_l190_13 = (((fp_dot_result[14 : 10] == 5'h0) && (fp_dot_result[9 : 0] != 10'h0)) ? {fp_dot_result[15],15'h0} : fp_dot_result);
  assign _zz_when_Fp16Ops_l177_28 = _zz_when_Fp16Ops_l188_13[15];
  assign _zz_when_Fp16Ops_l177_29 = _zz_when_Fp16Ops_l190_13[15];
  assign _zz_when_Fp16Ops_l217_55 = _zz_when_Fp16Ops_l188_13[14 : 10];
  assign _zz_when_Fp16Ops_l217_56 = _zz_when_Fp16Ops_l190_13[14 : 10];
  assign when_Fp16Ops_l188_14 = (_zz_when_Fp16Ops_l188_13[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_14 = (_zz_when_Fp16Ops_l190_13[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_14 = ((_zz_when_Fp16Ops_l188_13[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_13[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_14 = ((_zz_when_Fp16Ops_l190_13[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_13[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_14 = (((_zz_when_Fp16Ops_l188_13[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l188_13[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l190_13[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l190_13[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_14) begin
      _zz_accum_fp_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_14) begin
        if(when_Fp16Ops_l177_14) begin
          _zz_accum_fp_7 = 16'h7e00;
        end else begin
          _zz_accum_fp_7 = _zz_when_Fp16Ops_l188_13;
        end
      end else begin
        if(when_Fp16Ops_l182_14) begin
          _zz_accum_fp_7 = _zz_when_Fp16Ops_l188_13;
        end else begin
          if(when_Fp16Ops_l184_14) begin
            _zz_accum_fp_7 = _zz_when_Fp16Ops_l190_13;
          end else begin
            if(when_Fp16Ops_l186_14) begin
              _zz_accum_fp_7 = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_14) begin
                _zz_accum_fp_7 = _zz_when_Fp16Ops_l190_13;
              end else begin
                if(when_Fp16Ops_l190_14) begin
                  _zz_accum_fp_7 = _zz_when_Fp16Ops_l188_13;
                end else begin
                  if(when_Fp16Ops_l236_14) begin
                    _zz_accum_fp_7 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_14) begin
                      _zz_accum_fp_7 = {{_zz_when_Fp16Ops_l228_58,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_14) begin
                        _zz_accum_fp_7 = {_zz_when_Fp16Ops_l228_58,15'h0};
                      end else begin
                        _zz_accum_fp_7 = {{_zz_when_Fp16Ops_l228_58,_zz__zz_accum_fp_7},_zz_accum_fp_7_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l228_55 = {1'b1,_zz_when_Fp16Ops_l188_13[9 : 0]};
  assign _zz_when_Fp16Ops_l228_56 = {1'b1,_zz_when_Fp16Ops_l190_13[9 : 0]};
  assign _zz_when_Fp16Ops_l228_57 = ((_zz_when_Fp16Ops_l217_55 < _zz_when_Fp16Ops_l217_56) || ((_zz_when_Fp16Ops_l217_56 == _zz_when_Fp16Ops_l217_55) && (_zz_when_Fp16Ops_l228_55 < _zz_when_Fp16Ops_l228_56)));
  assign _zz_when_Fp16Ops_l228_58 = (_zz_when_Fp16Ops_l228_57 ? _zz_when_Fp16Ops_l177_29 : _zz_when_Fp16Ops_l177_28);
  assign _zz_when_Fp16Ops_l217_57 = (_zz_when_Fp16Ops_l228_57 ? _zz_when_Fp16Ops_l217_56 : _zz_when_Fp16Ops_l217_55);
  assign _zz_when_Fp16Ops_l217_58 = (_zz_when_Fp16Ops_l217_57 - (_zz_when_Fp16Ops_l228_57 ? _zz_when_Fp16Ops_l217_55 : _zz_when_Fp16Ops_l217_56));
  assign _zz_when_Fp16Ops_l236_42 = {(_zz_when_Fp16Ops_l228_57 ? _zz_when_Fp16Ops_l228_56 : _zz_when_Fp16Ops_l228_55),2'b00};
  assign when_Fp16Ops_l217_14 = (5'h0d <= _zz_when_Fp16Ops_l217_58);
  always @(*) begin
    if(when_Fp16Ops_l217_14) begin
      _zz_when_Fp16Ops_l236_43 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_43 = ({(_zz_when_Fp16Ops_l228_57 ? _zz_when_Fp16Ops_l228_55 : _zz_when_Fp16Ops_l228_56),2'b00} >>> _zz_when_Fp16Ops_l217_58);
    end
  end

  assign when_Fp16Ops_l228_14 = (_zz_when_Fp16Ops_l228_58 != (_zz_when_Fp16Ops_l228_57 ? _zz_when_Fp16Ops_l177_28 : _zz_when_Fp16Ops_l177_29));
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
  assign _zz_when_Fp16Ops_l308_13 = ($signed(_zz__zz_when_Fp16Ops_l308_13) + $signed(_zz__zz_when_Fp16Ops_l308_13_6));
  always @(*) begin
    if(when_Fp16Ops_l302_14) begin
      _zz_accum_fp_7_1 = 10'h0;
    end else begin
      _zz_accum_fp_7_1 = _zz_when_Fp16Ops_l302_29[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_14 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l308_13));
  assign when_Fp16Ops_l310_14 = ($signed(_zz_when_Fp16Ops_l308_13) <= $signed(8'h0));
  assign when_Fp16Ops_l176_14 = (when_Fp16Ops_l182_14 && when_Fp16Ops_l184_14);
  assign when_Fp16Ops_l186_14 = (when_Fp16Ops_l188_14 && when_Fp16Ops_l190_14);
  assign when_MacArrayV1_l266 = (lat_mode == MODE_FP16);
  assign when_MacArrayV1_l266_1 = (lat_mode == MODE_FP16);
  assign when_MacArrayV1_l266_2 = (lat_mode == MODE_FP16);
  assign when_MacArrayV1_l266_3 = (lat_mode == MODE_FP16);
  assign when_MacArrayV1_l266_4 = (lat_mode == MODE_FP16);
  assign when_MacArrayV1_l266_5 = (lat_mode == MODE_FP16);
  assign when_MacArrayV1_l266_6 = (lat_mode == MODE_FP16);
  assign when_MacArrayV1_l266_7 = (lat_mode == MODE_FP16);
  assign when_MacArrayV1_l273 = ((lat_mode == MODE_FP16) && (! lat_outmode));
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
            if(when_MacArrayV1_l219) begin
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
          if(when_MacArrayV1_l233) begin
            if(when_MacArrayV1_l236) begin
              accum_fp_0 <= _zz_accum_fp_0;
            end
            if(when_MacArrayV1_l236_1) begin
              accum_fp_1 <= _zz_accum_fp_1;
            end
            if(when_MacArrayV1_l236_2) begin
              accum_fp_2 <= _zz_accum_fp_2;
            end
            if(when_MacArrayV1_l236_3) begin
              accum_fp_3 <= _zz_accum_fp_3;
            end
            if(when_MacArrayV1_l236_4) begin
              accum_fp_4 <= _zz_accum_fp_4;
            end
            if(when_MacArrayV1_l236_5) begin
              accum_fp_5 <= _zz_accum_fp_5;
            end
            if(when_MacArrayV1_l236_6) begin
              accum_fp_6 <= _zz_accum_fp_6;
            end
            if(when_MacArrayV1_l236_7) begin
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
          if(when_MacArrayV1_l266) begin
            result_raw_reg_0 <= {16'h0,accum_fp_0};
          end else begin
            result_raw_reg_0 <= accum_int_0;
          end
          if(when_MacArrayV1_l266_1) begin
            result_raw_reg_1 <= {16'h0,accum_fp_1};
          end else begin
            result_raw_reg_1 <= accum_int_1;
          end
          if(when_MacArrayV1_l266_2) begin
            result_raw_reg_2 <= {16'h0,accum_fp_2};
          end else begin
            result_raw_reg_2 <= accum_int_2;
          end
          if(when_MacArrayV1_l266_3) begin
            result_raw_reg_3 <= {16'h0,accum_fp_3};
          end else begin
            result_raw_reg_3 <= accum_int_3;
          end
          if(when_MacArrayV1_l266_4) begin
            result_raw_reg_4 <= {16'h0,accum_fp_4};
          end else begin
            result_raw_reg_4 <= accum_int_4;
          end
          if(when_MacArrayV1_l266_5) begin
            result_raw_reg_5 <= {16'h0,accum_fp_5};
          end else begin
            result_raw_reg_5 <= accum_int_5;
          end
          if(when_MacArrayV1_l266_6) begin
            result_raw_reg_6 <= {16'h0,accum_fp_6};
          end else begin
            result_raw_reg_6 <= accum_int_6;
          end
          if(when_MacArrayV1_l266_7) begin
            result_raw_reg_7 <= {16'h0,accum_fp_7};
          end else begin
            result_raw_reg_7 <= accum_int_7;
          end
          if(when_MacArrayV1_l273) begin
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
